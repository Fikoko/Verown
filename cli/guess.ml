(* Guesses claims for functions without a signature.

   Nothing here needs to be right. The guesses go to the checker as claims, and
   [report_sound] holds for any claims: a wrong one can only cause a rejection. *)

open Core

exception Too_slow

(* Stops [f] after some time: the number of paths through a function can be exponential. *)
let within seconds f =
  let old = Sys.signal Sys.sigalrm (Sys.Signal_handle (fun _ -> raise Too_slow)) in
  let stop () =
    ignore (Unix.setitimer Unix.ITIMER_REAL { Unix.it_interval = 0.; it_value = 0. });
    Sys.set_signal Sys.sigalrm old in
  ignore (Unix.setitimer Unix.ITIMER_REAL { Unix.it_interval = 0.; it_value = seconds });
  match f () with
  | x -> stop (); Some x
  | exception Too_slow -> stop (); None
  | exception Stack_overflow -> stop (); None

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
   pass a tracked pointer there. *)
let candidates (f : function0) =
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
    if not (pointer f.fn_return) then [RNone] else
      let at m mk = List.concat (List.mapi (fun i x -> if x = m then [mk (nat i)] else []) l) in
      RNone :: at PBorrow (fun i -> RBorrowOf i) @ [ROwned] in
  List.init (pointers + 1) (fun n ->
      List.init (min (pointers - n) 3 + 1) (modes params n) |> List.concat
      |> List.concat_map (fun l -> List.map (fun r -> mk_fsig l r) (results l)))

(* The claim that asks for least, to say why no claim fits. *)
let weakest (f : function0) = mk_fsig (List.map (fun _ -> PIgnore) f.fn_params) RNone

type failure = Slow | Because of error

(* Guesses claims for the functions that [roots] call, directly or not, and for [roots] unless
   [only_called]. Callees come first, as a claim is checked with the claims of what it calls. *)
let guess sp cl p defs ~only_called roots =
  let body = Hashtbl.create 97 in
  List.iter (function (i, Gfun (Internal f)) -> Hashtbl.replace body i f | _ -> ()) defs;
  let with_type ty = List.filter_map (function
      | (i, Gfun (Internal f)) when type_of_function f = ty -> Some i
      | _ -> None) defs in
  let known = ref cl and found = ref [] and failed = ref [] in
  let try_one id f =
    let judge sg = judge_claim sp (PTree.set id sg !known) p (id, sg) in
    let leaks sg = match leaks_of_claim sp (PTree.set id sg !known) p (id, sg) with
      | Fine -> false | _ -> true in
    (* The first that is right and leaks nothing, or else the first that is right. *)
    let rec first n l leaky = match l with
      | sg :: r when n > 0 ->
          if not (is_good (judge sg)) then first (n - 1) r leaky
          else if not (leaks sg) then Some sg
          else first (n - 1) r (if leaky = None then Some sg else leaky)
      | _ -> leaky in
    let rec best = function
      | [] -> None
      | l :: r -> (match first 200 l None with Some sg -> Some sg | None -> best r) in
    match within 1.0 (fun () ->
        match best (candidates f), judge (weakest f) with
        | Some sg, _ -> Either.Left sg
        | None, Rejected e -> Either.Right (Because e)
        | None, _ -> Either.Right Slow) with
    | Some (Either.Left sg) -> known := PTree.set id sg !known; found := (id, f, sg) :: !found
    | Some (Either.Right e) -> failed := (id, e) :: !failed
    | None -> failed := (id, Slow) :: !failed in
  let seen = Hashtbl.create 97 in
  let rec visit is_root id =
    match Hashtbl.find_opt body id with
    | Some f when not (Hashtbl.mem seen id) && PTree.get id sp = None ->
        Hashtbl.add seen id ();
        List.rev (calls f.fn_body []) |> List.iter (function
            | Either.Left g -> visit false g
            | Either.Right ty -> List.iter (visit false) (with_type ty));
        if not (is_root && only_called) && PTree.get id cl = None then try_one id f
    | _ -> () in
  List.iter (visit true) roots;
  (!known, List.rev !found, List.rev !failed)
