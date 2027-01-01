(* Which functions get a container from their caller: `fill(vec *v, int n)` that calls `push(v, ..)`, or
   `sum(const vec *v)` that is called with `&v`. Their claims go to [judge_containers] in theories/Tool.v,
   the others to [judge_claims]. A wrong choice here can only cause a rejection. *)

open Core

let rec int_of_nat = function O -> 0 | S n -> 1 + int_of_nat n

(* What a place is a part of: `d` for `d.body.data`, and `*d` for `d->body.data`. *)
let rec root a = match a with
  | Evar _ | Ederef (Etempvar _, _) -> Some a
  | Efield (a, _, _) -> root a
  | _ -> None

(* All calls by name in a statement. *)
let rec calls s acc = match s with
  | Scall (_, Evar (f, Tfunction _), al) -> (f, al) :: acc
  | Ssequence (a, b) | Sifthenelse (_, a, b) | Sloop (a, b) -> calls a (calls b acc)
  | Slabel (_, a) -> calls a acc
  | Sswitch (_, l) -> cases l acc
  | _ -> acc
and cases l acc = match l with
  | LSnil -> acc
  | LScons (_, s, l) -> calls s (cases l acc)

(* The variables that get a pointer in one of their fields: `d.body.data = malloc(n)`. *)
let rec filled ?(value = fun _ -> true) s acc = match s with
  | Sassign (a, b) when value b -> (match a, typeof a with Efield _, Tpointer _ -> (match root a with Some (Evar (x, _)) -> x :: acc | _ -> acc) | _ -> acc)
  | Ssequence (a, b) | Sifthenelse (_, a, b) | Sloop (a, b) -> filled ~value a (filled ~value b acc)
  | Slabel (_, a) -> filled ~value a acc
  | Sswitch (_, l) -> filled_in ~value l acc
  | _ -> acc
and filled_in ~value l acc = match l with
  | LSnil -> acc | LScons (_, s, l) -> filled ~value s (filled_in ~value l acc)

let rec bare = function Ecast (a, _) -> bare a | a -> a

(* The variables that get a pointer in one of their fields that may have to be released: the result of a function that
   returns new memory, or something read from another structure. [fresh g]: what [g] returns may have to be released. *)
let owning fresh s =
  let sets = ref [] in
  let rec look s = match s with
    | Scall (Some t, Evar (g, _), _) when fresh g -> sets := `Is t :: !sets
    | Scall (Some t, Evar _, _) -> ignore t
    | Scall (Some t, _, _) -> sets := `Is t :: !sets
    | Sset (t, a) -> (match bare a with
        | Etempvar (u, _) -> sets := `If (t, u) :: !sets
        | Efield (_, _, Tpointer _) -> sets := `Is t :: !sets
        | _ -> ())
    | Ssequence (a, b) | Sifthenelse (_, a, b) | Sloop (a, b) -> look a; look b
    | Slabel (_, a) -> look a
    | Sswitch (_, l) -> look_in l
    | _ -> ()
  and look_in = function LSnil -> () | LScons (_, s, l) -> look s; look_in l in
  look s;
  let rec close known =
    let more = List.filter_map (function
        | `Is t when not (List.mem t known) -> Some t
        | `If (t, u) when List.mem u known && not (List.mem t known) -> Some t
        | _ -> None) !sets in
    if more = [] then known else close (List.sort_uniq compare (more @ known)) in
  let known = close [] in
  filled ~value:(fun a -> match bare a with Etempvar (t, _) -> List.mem t known | Efield (_, _, Tpointer _) -> true | _ -> false) s []

type roles = {
  writes : (ident * int, unit) Hashtbl.t;    (* the function and the parameter that it passes on to be written *)
  reads : (ident * int, unit) Hashtbl.t      (* it gets the address of a container, and is not in [writes] *)
}

(* The function changes the only pointer of a structure that it gets the address of: `b->data = t`. *)
let rec stores h s = match s with
  | Sassign (a, _) -> a = h
  | Ssequence (s, t) | Sifthenelse (_, s, t) | Sloop (s, t) -> stores h s || stores h t
  | Slabel (_, s) -> stores h s
  | Sswitch (_, l) -> stores_in h l
  | _ -> false
and stores_in h l = match l with
  | LSnil -> false | LScons (_, s, l) -> stores h s || stores_in h l

let stored types (f : function0) =
  let rec nat k = if k = 0 then O else S (nat (k - 1)) in
  List.concat (List.mapi (fun j _ -> match container_field types f (nat j) with
      | Some h when stores h f.fn_body -> [j] | _ -> []) f.fn_params)

(* [sp]: the signatures of the functions that are known to write to a variable of their caller.
   With [fresh], only variables count that may hold something that has to be released: see [owning]. *)
let roles ?fresh types sp defs =
  let bodies = List.filter_map (function
      | (i, Gfun (Internal f)) -> Some (i, f, calls f.fn_body []) | _ -> None) defs in
  let writes = Hashtbl.create 17 and reads = Hashtbl.create 17 in
  let out g = match PTree.get g sp with
    | Some { sig_out = Some n; _ } -> Some (int_of_nat n) | _ -> None in
  let is_write g i = out g = Some i || Hashtbl.mem writes (g, i) in
  let add t x changed = if not (Hashtbl.mem t x) then (Hashtbl.add t x (); changed := true) in
  let rec repeat step = let changed = ref false in step changed; if !changed then repeat step in
  bodies |> List.iter (fun (id, f, _) ->
      if PTree.get id sp = None then List.iter (fun j -> Hashtbl.replace writes (id, j) ()) (stored types f));
  repeat (fun changed ->
      bodies |> List.iter (fun (id, (f : function0), cs) ->
          if PTree.get id sp = None then
            cs |> List.iter (fun (g, al) -> al |> List.iteri (fun i a -> match bare a with
                | Etempvar (x, _) when is_write g i ->
                    List.iteri (fun j (y, _) -> if x = y then add writes (id, j) changed) f.fn_params
                | _ -> ()))));
  let borrows g i = match PTree.get g sp with
    | Some sg -> List.nth_opt sg.sig_params i = Some PBorrow | None -> false in
  bodies |> List.iter (fun (id, (f : function0), cs) ->
      (* The place [at] is in the variable [x], or in what the parameter [x] points to. An array field is an address without `&`. *)
      let taken p at = List.concat_map (fun (g, al) ->
          List.mapi (fun i a -> match bare a with
              | Eaddrof (q, _) | (Efield (_, _, Tarray _) as q) when p g i ->
                  (match root q with Some r -> (match at r with Some x -> [(x, g, i)] | None -> []) | None -> [])
              | _ -> []) al |> List.concat) cs in
      let var = function Evar (x, _) -> Some x | _ -> None
      and behind = function Ederef (Etempvar (x, _), _) -> Some x | _ -> None in
      let vars = (match fresh with Some fresh -> owning fresh f.fn_body | None -> filled f.fn_body [])
                 @ List.map (fun (x, _, _) -> x) (taken (fun g i -> is_write g i || fresh = None && borrows g i) var)
      and params = List.concat (List.mapi (fun j (x, _) -> if is_write id j then [x] else []) f.fn_params) in
      let read g i = PTree.get g sp = None && not (is_write g i) in
      let add among = List.iter (fun (x, g, i) -> if List.mem x among then Hashtbl.replace reads (g, i) ()) in
      add vars (taken read var);
      add params (taken read behind));
  { writes; reads }

let concerns r id =
  let mem t = Hashtbl.fold (fun (g, _) () b -> b || g = id) t false in
  mem r.writes || mem r.reads

(* The claims in [claimed] that are about functions that get a container. *)
let select ?fresh sp claimed defs =
  let direct = List.filter (fun (_, sg) -> sg.sig_out <> None) claimed in
  let sp = List.fold_left (fun t (id, sg) -> PTree.set id sg t) sp direct in
  let r = roles ?fresh PTree.empty sp defs in
  List.filter (fun (id, sg) ->
      sg.sig_out <> None
      || List.exists Fun.id (List.mapi (fun i m -> m = PBorrow && Hashtbl.mem r.reads (id, i)) sg.sig_params)) claimed

(* What such a function may do, the likeliest first. *)
let candidates types r sp defs id (f : function0) =
  let params = List.mapi (fun i (_, ty) -> (i, ty)) f.fn_params in
  let written = List.filter (fun (i, _) -> Hashtbl.mem r.writes (id, i)) params in
  let rest = List.map (fun (i, ty) -> (i, match ty with Tpointer _ -> [PBorrow; PIgnore] | _ -> [PIgnore])) params in
  let rec all = function
    | [] -> [[]]
    | (_, l) :: r -> let r = all r in List.concat_map (fun m -> List.map (fun x -> m :: x) r) l in
  let rec nat k = if k = 0 then O else S (nat (k - 1)) in
  match written with
  | [] ->
      let results l = match f.fn_return with
        | Tpointer _ -> RNone :: List.concat (List.mapi (fun i m -> if m = PBorrow then [RBorrowOf (nat i)] else []) l) @ [ROwned]
        | _ -> [RNone] in
      List.concat_map (fun l -> List.concat_map (fun r ->
          let sg = { sig_params = l; sig_result = r; sig_out = None; sig_echo = false; sig_into = None } in
          match r with
          | RBorrowOf _ -> [sg; { sg with sig_echo = true }]
          | _ -> [sg]) (results l)) (all rest)
  | [(n, _)] ->
      (* [out] only makes sense if this or something that it calls creates the container. *)
      let creates = stored types f <> [] || List.exists (function
          | (i, Gfun (Internal f)) when i = id ->
              List.exists (fun (g, _) -> match PTree.get g sp with
                  | Some { sig_out = Some k; sig_params; _ } -> List.nth_opt sig_params (int_of_nat k) = Some PIgnore
                  | _ -> false) (calls f.fn_body [])
          | _ -> false) defs in
      let ways = [(PDrop, RNone)] @ (if creates then [(PIgnore, ROwned)] else []) @ [(PDrop, ROwned)] in
      List.concat_map (fun (m, r) ->
          all (List.map (fun (i, l) -> (i, if i = n then [m] else l)) rest)
          |> List.map (fun l -> { sig_params = l; sig_result = r; sig_out = Some (nat n); sig_echo = false; sig_into = None })) ways
  | _ -> []
