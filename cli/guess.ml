(* Guesses claims for functions without a signature.

   Nothing here needs to be right. The guesses go to the checker as claims, and
   [report_sound] holds for any claims: a wrong one can only cause a rejection. *)

open Core

exception Too_slow

(* Stops [f] when it has done too much work: the number of paths through a function can be exponential. Work is
   counted in the words of memory that [f] allocates, in millions, and not in time. So the outcome does not
   depend on how fast or how busy the computer is. The timer only says when to look at this number. If [f]
   finishes between two looks, it still counts as too slow. *)
let within millions f =
  let start = Gc.minor_words () and running = ref true in
  let too_much () = Gc.minor_words () -. start > millions *. 1e6 in
  let old = Sys.signal Sys.sigvtalrm (Sys.Signal_handle (fun _ -> if !running && too_much () then raise Too_slow)) in
  let timer t = ignore (Unix.setitimer Unix.ITIMER_VIRTUAL { Unix.it_interval = t; it_value = t }) in
  let stop () = running := false; timer 0.; Sys.set_signal Sys.sigvtalrm old in
  timer 0.02;
  match f () with
  | x -> stop (); if too_much () then None else Some x
  | exception (Too_slow | Stack_overflow) -> stop (); None
  | exception e -> stop (); raise e

(* The limit for a function. This takes about two seconds. *)
let work = 500.

let rec nat k = if k = 0 then O else S (nat (k - 1))

let pointer = function Tpointer _ -> true | _ -> false

(* A structure that is passed as a whole can be in memory that belongs to a resource. *)
let tracks = function Tstruct _ | Tunion _ -> true | ty -> pointer ty

(* The functions that [s] calls by name, and the types of those that it calls through a pointer. *)
let rec calls s acc = match s with
  | Scall (_, Evar (f, Tfunction _), _) -> Either.Left f :: acc
  | Scall (_, a, _) -> (match through a with Some ty -> Either.Right ty :: acc | None -> acc)
  | Ssequence (a, b) | Sifthenelse (_, a, b) | Sloop (a, b) -> calls a (calls b acc)
  | Slabel (_, a) -> calls a acc
  | Sswitch (_, l) -> cases l acc
  | _ -> acc
and cases l acc = match l with
  | LSnil -> acc
  | LScons (_, s, l) -> calls s (cases l acc)

(* What the function may do, the likeliest first: lists of claims, each worse than the ones
   before it. A parameter is only called untracked if there is no other way, as callers cannot
   pass a tracked pointer there. If it [prunes], each claim is followed by those that say so for one parameter. *)
let candidates ~prunes (f : function0) =
  let params = List.map (fun (_, ty) -> tracks ty) f.fn_params in
  let pointers = List.length (List.filter Fun.id params) in
  (* [modes n k]: with [n] pointers untracked, and [k] released or given away *)
  let rec modes params n k = match params with
    | [] -> if n = 0 && k = 0 then [[]] else []
    | false :: r -> List.map (fun l -> PIgnore :: l) (modes r n k)
    | true :: r ->
        List.map (fun l -> PBorrow :: l) (modes r n k)
        @ (if k = 0 then [] else List.map (fun l -> PDrop :: l) (modes r n (k - 1)))
        @ (if n = 0 then [] else List.map (fun l -> PIgnore :: l) (modes r (n - 1) k)) in
  let results l =
    let at m mk = List.concat (List.mapi (fun i x -> if x = m then [mk (nat i)] else []) l) in
    match f.fn_return with
    | Tpointer _ -> RNone :: at PBorrow (fun i -> RBorrowOf i) @ [ROwned]
    (* A number computed from an address can be an address. *)
    | Tlong0 _ -> RNone :: at PBorrow (fun i -> RBorrowOf i)
    | _ -> [RNone] in
  let pruning sg =
    List.mapi (fun i m -> if m = PBorrow then
        [{ sg with sig_params = List.mapi (fun j m -> if i = j then PPrune else m) sg.sig_params }] else [])
      sg.sig_params |> List.concat in
  List.init (pointers + 1) (fun n ->
      List.init (min (pointers - n) 3 + 1) (modes params n) |> List.concat
      |> List.concat_map (fun l -> List.map (fun r -> mk_fsig l r) (results l))
      |> List.concat_map (fun sg -> if prunes then sg :: pruning sg else [sg]))

(* Claims like [sg] that also let callers pass an address in a parameter that is a 64-bit number, as in
   [align_up((uintptr_t) p, 16)]. The result may then be an address, too. *)
let wider (f : function0) sg =
  List.concat (List.mapi (fun i (_, ty) -> match ty, List.nth sg.sig_params i with
      | Tlong0 _, PIgnore ->
          let l = List.mapi (fun j m -> if i = j then PBorrow else m) sg.sig_params in
          mk_fsig l sg.sig_result
          :: (match sg.sig_result, f.fn_return with
              | RNone, (Tlong0 _ | Tpointer _) -> [mk_fsig l (RBorrowOf (nat i))]
              | _ -> [])
      | _ -> []) f.fn_params)

(* The claim that asks for least, to say why no claim fits. *)
let weakest (f : function0) = mk_fsig (List.map (fun _ -> PIgnore) f.fn_params) RNone

(* [Unproved]: a claim fits, but not all that is needed for a function that gets a container could be proved. *)
type failure = Slow | Because of error | Unproved of container_verdict

(* Guesses claims for the functions that [roots] call, directly or not, and for [roots] unless
   [only_called]. Callees come first, as a claim is checked with the claims of what it calls.
   With [addresses], numbers are taken for possible addresses. Those in [strict] get the address of a container,
   so their claims also have to be proved as such. [before]: what an earlier search has found out about
   functions that the new ones in [strict] make no difference to. *)
let guess_with ~addresses ~containers ~strict ~before sp cl p defs ~only_called roots =
  let body = Hashtbl.create 97 in
  List.iter (function (i, Gfun (Internal f)) -> Hashtbl.replace body i f | _ -> ()) defs;
  let with_type ty = List.filter_map (function
      | (i, Gfun (Internal f)) when type_of_function f = ty -> Some i
      | _ -> None) defs in
  let known = ref cl and found = ref [] and failed = ref [] in
  let sp = ref sp and given = ref [] in
  let roles = if containers then Some (Containers.roles p.prog_comp_env !sp defs) else None in
  (* First as a function that gets a container, if it looks like one. *)
  let try_container id f = match roles with
    | Some r when Containers.concerns r id ->
        let in_place = ref false in
        let proved sg = match judge_containers (PTree.set id sg !sp) !known p [id] with
          | [(_, Proved)] -> in_place := false; true
          | [(_, ProvedInPlace)] -> in_place := true; true
          | _ -> false in
        let leaks sg = (if !in_place then leaks_of_place else leaks_of_container) (PTree.set id sg !sp) !known p id <> Fine in
        (* As below: the first that leaks nothing, or else the first. *)
        let rec first l leaky = match l with
          | sg :: r ->
              if not (proved sg) then first r leaky
              else if not (leaks sg) then Some sg
              else first r (if leaky = None then Some sg else leaky)
          | [] -> leaky in
        Option.join (within (2. *. work) (fun () -> first (Containers.candidates p.prog_comp_env r !sp defs id f) None))
    | _ -> None in
  let accept id f sg = sp := PTree.set id sg !sp; given := id :: !given; found := (id, f, sg) :: !found in
  let search_one id f =
    match try_container id f with
    | Some sg -> accept id f sg
    | None ->
    let sp = !sp in
    let judge sg = judge_claim sp (PTree.set id sg !known) p (id, sg) in
    let insight = Some (insight_of sp p) in
    let leaks sg = match leaks_of_claim insight sp (PTree.set id sg !known) p (id, sg) with
      | Fine -> false | _ -> true in
    (* If a claim fits but for this mistake, then the mistake is what to report. *)
    let mistake = ref None in
    let is_strict = List.mem id strict in
    let unproved = ref None in
    let holds sg = not is_strict || match judge_containers (PTree.set id sg sp) !known p [id] with
      | [(_, (Proved | ProvedInPlace))] -> true
      | (_, v) :: _ -> if !unproved = None then unproved := Some v; false
      | [] -> false in
    let fits sg = match judge sg with
      | Rejected ({ why = StrayPointer | MovedPointer | NeverSet _ | ReadsUnset _; _ } as e) -> if !mistake = None then mistake := Some e; false
      | v -> is_good v && holds sg in
    (* The first that is right and leaks nothing, or else the first that is right. *)
    let rec first n l leaky = match l with
      | sg :: r when n > 0 ->
          if not (fits sg) then first (n - 1) r leaky
          else if not (leaks sg) then Some sg
          else first (n - 1) r (if leaky = None then Some sg else leaky)
      | _ -> leaky in
    let rec best = function
      | [] -> None
      | l :: r -> (match first 200 l None with Some sg -> Some sg | None -> best r) in
    (* Changes one parameter at a time, as long as the claim stays right. *)
    let rec widen sg =
      match List.find_opt (fun sg' -> is_good (judge sg') && not (leaks sg') && holds sg') (wider f sg) with
      | Some sg' -> widen sg'
      | None -> sg in
    let prunes = List.exists (function
        | Either.Left g ->
            List.exists (function Some sg -> List.mem PPrune sg.sig_params | None -> false) [PTree.get g sp; PTree.get g !known]
        | Either.Right _ -> false) (calls f.fn_body []) in
    match within work (fun () ->
        match best (candidates ~prunes f), judge (weakest f) with
        | Some sg, _ -> Either.Left (if addresses && not (leaks sg) then widen sg else sg)
        | None, v -> Either.Right (match !mistake, !unproved, v with
            | Some e, _, _ -> Because e
            | None, Some v, _ -> Unproved v
            | None, None, Rejected e -> Because e
            | _ -> Slow)) with
    | Some (Either.Left sg) when is_strict -> accept id f sg
    | Some (Either.Left sg) -> known := PTree.set id sg !known; found := (id, f, sg) :: !found
    | Some (Either.Right e) -> failed := (id, e) :: !failed
    | None -> failed := (id, Slow) :: !failed in
  let try_one id f =
    let (given', found', failed') = before in
    match List.find_opt (fun (i, _, _) -> i = id) found', List.assoc_opt id failed' with
    | Some (_, _, sg), _ when List.mem id given' -> accept id f sg
    | Some (_, _, sg), _ -> known := PTree.set id sg !known; found := (id, f, sg) :: !found
    | None, Some e -> failed := (id, e) :: !failed
    | None, None -> search_one id f in
  let seen = Hashtbl.create 97 in
  let rec visit is_root id =
    match Hashtbl.find_opt body id with
    | Some f when not (Hashtbl.mem seen id) && PTree.get id !sp = None ->
        Hashtbl.add seen id ();
        List.rev (calls f.fn_body []) |> List.iter (function
            | Either.Left g -> visit false g
            | Either.Right ty -> List.iter (visit false) (with_type ty));
        if not (is_root && only_called) && PTree.get id cl = None then try_one id f
    | _ -> () in
  List.iter (visit true) roots;
  (!sp, !known, !given, List.rev !found, List.rev !failed)

(* The functions that these may call, and these. *)
let reached_from defs start =
  let seen = Hashtbl.create 97 in
  let rec visit id = if not (Hashtbl.mem seen id) then begin
      Hashtbl.add seen id ();
      match List.assoc_opt id defs with
      | Some (Gfun (Internal f)) -> List.iter (function
          | Either.Left g -> visit g
          | Either.Right ty -> List.iter (function
              | (i, Gfun (Internal f)) when type_of_function f = ty -> visit i | _ -> ()) defs) (calls f.fn_body [])
      | _ -> () end in
  List.iter visit start;
  Hashtbl.fold (fun id () l -> id :: l) seen []

(* Only the claims for the other functions show which of them get the address of a container, as in [set(&h, p)]
   between [own(&h)] and [drop(&h)]. So this repeats the search until each of them is proved as such. Claims in [cl]
   that are about such functions go to the same list as the guessed ones, to be judged like them. *)
let guess_all ~addresses ~containers sp cl p defs ~only_called roots =
  let rec go strict before =
    let (sp', known, given, found, failed) = guess_with ~addresses ~containers ~strict ~before sp cl p defs ~only_called roots in
    let claimed = List.filter_map (fun (id, _) -> match PTree.get id known with
        | Some sg -> Some (id, sg) | _ -> None) defs in
    let fresh g = match PTree.get g sp', PTree.get g known with
      | None, None -> true
      | a, b -> List.exists (function Some sg -> sg.sig_result = ROwned || (match sg.sig_result with RMoveOf _ -> true | _ -> false) | None -> false) [a; b] in
    let (written, more) = List.partition (fun (id, _) -> PTree.get id cl <> None) (Containers.select ~fresh sp' claimed defs) in
    match List.filter (fun id -> not (List.mem id strict)) (List.map fst more) with
    | [] ->
        let move (sp, known) (id, sg) = (PTree.set id sg sp, PTree.remove id known) in
        let (sp', known) = List.fold_left move (sp', known) written in
        (sp', known, given @ List.map fst written, found, failed)
    | more ->
        let same id = not (List.exists (fun i -> List.mem i more) (reached_from defs [id])) in
        go (more @ strict) (given, List.filter (fun (id, _, _) -> same id) found, List.filter (fun (id, _) -> same id) failed) in
  go [] ([], [], [])

(* Most numbers are no addresses. So this only takes them for some if that helps. The same goes for functions
   that get a container, as it takes much longer to prove something about them. The result also has the
   signatures of these functions, added to [sp], and their list. The functions in [unproved] get a container, and
   at least one of the searches could not prove their claims for this reason. *)
let guess sp cl p defs ~only_called roots =
  let unproved = ref [] in
  let go addresses containers =
    let (sp, known, _, _, failed) as r = guess_all ~addresses ~containers sp cl p defs ~only_called roots in
    let fails id = match List.assoc_opt id defs with
      | Some (Gfun (Internal f)) -> not (is_good (judge_claim sp known p (id, weakest f)))
      | _ -> false in
    List.iter (function (id, Unproved _) -> unproved := id :: !unproved | _ -> ()) failed;
    (List.length failed + (if only_called then List.length (List.filter fails roots) else 0), r) in
  let (n, first) = go false false in
  let best = if n = 0 then first else
    let (n', second) = go true false in
    (* If the entry point fails both times, the second reason says more. *)
    let (n, best) = if n' < n || n' = n && only_called then (n', second) else (n, first) in
    if n = 0 then best else
      let r = Containers.roles p.prog_comp_env sp defs in
      (* It can only help a function that failed if it is one of these, or calls one. *)
      let (_, _, _, _, failed) = best in
      let start = List.map fst failed @ (if only_called then roots else []) in
      if not (List.exists (Containers.concerns r) (reached_from defs start)) then best else
        (* If both are as good, the one that could not prove something about a container says more. *)
        let says_more (_, _, _, _, failed) = List.exists (function (_, Unproved _) -> true | _ -> false) failed in
        let better (n, r) (n', r') = if n' < n || n' = n && says_more r' && not (says_more r) then (n', r') else (n, r) in
        let (n, best) = better (n, best) (go false true) in
        if n = 0 then best else snd (better (n, best) (go true true)) in
  (best, List.sort_uniq compare !unproved)
