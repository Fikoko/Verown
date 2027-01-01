(* The functions without a body that signatures call `readonly`, as [Fields.saved] in theories/Fields.v needs them.

   That they change no memory is an assumption about the calls in the program. `printf` does change it with `%n`. So a function
   with a variable number of arguments only counts if no call in the file can do that, as far as one can see. *)

open Core

(* All calls and all other expressions in a statement. *)
let rec parts s acc = match s with
  | Scall (_, f, al) -> `Call (f, al) :: acc
  | Sassign (a, b) -> `Use a :: `Use b :: acc
  | Sset (_, a) | Sreturn (Some a) -> `Use a :: acc
  | Sbuiltin (_, _, _, al) -> List.map (fun a -> `Use a) al @ acc
  | Ssequence (a, b) | Sloop (a, b) -> parts a (parts b acc)
  | Sifthenelse (a, b, c) -> `Use a :: parts b (parts c acc)
  | Slabel (_, a) -> parts a acc
  | Sswitch (a, l) -> `Use a :: cases l acc
  | _ -> acc
and cases l acc = match l with
  | LSnil -> acc
  | LScons (_, s, l) -> parts s (cases l acc)

let rec names id = function
  | Evar (x, _) -> x = id
  | Ederef (a, _) | Eaddrof (a, _) | Eunop (_, a, _) | Ecast (a, _) | Efield (a, _, _) -> names id a
  | Ebinop (_, a, b, _) -> names id a || names id b
  | _ -> false

(* Whether a format has a conversion that writes: `%n`, `%ln`, `%2$n` and so on. *)
let counts format =
  let rec text = function
    | '%' :: rest -> conversion rest
    | _ :: rest -> text rest
    | [] -> false
  and conversion = function
    | ('0' .. '9' | '-' | '+' | ' ' | '#' | '\'' | 'I' | '*' | '.' | '$' | 'h' | 'l' | 'L' | 'q' | 'j' | 'z' | 'Z' | 't' | 'w') :: rest -> conversion rest
    | 'n' :: _ -> true
    | _ :: rest -> text rest
    | [] -> false in
  text format

let rec small = function Zpos p -> positive p | _ -> 0
and positive = function XI p -> 2 * positive p + 1 | XO p -> 2 * positive p | XH -> 1

(* The string literal that [a] is, if it is one. *)
let rec literal defs = function
  | Ecast (a, _) -> literal defs a
  | Evar (x, _) -> (match List.assoc_opt x defs with
      | Some (Gvar { gvar_readonly = true; gvar_init; _ }) ->
          let char = function Init_int8 k -> Some (Char.chr (small (Int.unsigned k) land 255)) | _ -> None in
          let l = List.map char gvar_init in
          if List.mem None l then None else Some (List.filter_map Fun.id l)
      | _ -> None)
  | _ -> None

(* `%n` needs a pointer to a number. For those to `char`, only a format that is a literal can tell. *)
let rec to_number a = match typeof a, a with
  | Tpointer (Tint0 (I8, _, _), _), Ecast (a, _) | Tpointer (Tvoid, _), Ecast (a, _) -> to_number a
  | Tpointer ((Tint0 ((I16 | I32), _, _) | Tlong0 _), _), _ -> true
  | _ -> false

let may_count defs fixed al = match List.nth_opt al (fixed - 1) with
  | None -> true
  | Some format -> (match literal defs format with
      | Some l -> counts l
      | None -> List.exists to_number (List.filteri (fun i _ -> i >= fixed) al))

(* Whether it has a variable number of arguments, and a call may write something. *)
let writes defs id = match List.assoc_opt id defs with
  | Some (Gfun (External (_, tys, _, { cc_vararg = Some _; _ }))) ->
      let fixed = List.length tys in
      List.exists (fun (_, d) -> match d with
          | Gfun (Internal f) ->
              List.exists (function
                  | `Call (Evar (x, _), al) when x = id -> may_count defs fixed al || List.exists (names id) al
                  | `Call (f, al) -> List.exists (names id) (f :: al)
                  | `Use a -> names id a) (parts f.fn_body [])
          | Gvar v -> List.exists (function Init_addrof (x, _) -> x = id | _ -> false) v.gvar_init
          | _ -> false) defs
  | _ -> false

(* Those of [ids] without a body, with their names in C, and those that may write. *)
let select defs ids =
  let without_body id = match List.assoc_opt id defs with
    | Some (Gfun (External (EF_external (n, _), _, _, _))) -> Some (id, n)
    | _ -> None in
  List.partition (fun (id, _) -> not (writes defs id)) (List.filter_map without_body (List.sort_uniq compare ids))

(* Whether the program uses [id], other than in its own body. *)
let mentions defs id = List.exists (fun (i, d) -> i <> id && match d with
    | Gfun (Internal f) ->
        List.exists (function
            | `Call (f, al) -> List.exists (names id) (f :: al)
            | `Use a -> names id a) (parts f.fn_body [])
    | Gvar v -> List.exists (function Init_addrof (x, _) -> x = id | _ -> false) v.gvar_init
    | _ -> false) defs

(* The functions of the program that [ids] are or may call, by their names or through a pointer that they make themselves. *)
let reached defs ids =
  let rec used a acc = match a with
    | Evar (x, _) -> x :: acc
    | Ederef (a, _) | Eaddrof (a, _) | Eunop (_, a, _) | Ecast (a, _) | Efield (a, _, _) -> used a acc
    | Ebinop (_, a, b, _) -> used a (used b acc)
    | _ -> acc in
  let rec go seen = function
    | [] -> seen
    | id :: rest when List.mem id seen -> go seen rest
    | id :: rest -> (match List.assoc_opt id defs with
        | Some (Gfun (Internal f)) ->
            go (id :: seen) (List.fold_left (fun acc p -> match p with
                | `Call (f, al) -> List.fold_right used (f :: al) acc
                | `Use a -> used a acc) rest (parts f.fn_body []))
        | _ -> go seen rest) in
  go [] ids

(* Whether [id] calls [f] by its name and keeps the result. *)
let assigns defs id f =
  let rec find = function
    | Scall (Some _, Evar (x, _), _) -> x = f
    | Ssequence (a, b) | Sloop (a, b) | Sifthenelse (_, a, b) -> find a || find b
    | Slabel (_, a) -> find a
    | Sswitch (_, l) -> cases l
    | _ -> false
  and cases = function LSnil -> false | LScons (_, s, l) -> find s || cases l in
  match List.assoc_opt id defs with Some (Gfun (Internal f)) -> find f.fn_body | _ -> false

(* How many statements [s] has, but for those that do nothing. *)
let rec size = function
  | Sskip -> 0
  | Ssequence (a, b) | Sloop (a, b) -> size a + size b
  | Sifthenelse (_, a, b) -> 1 + size a + size b
  | Slabel (_, a) -> 1 + size a
  | Sswitch (_, l) -> let rec cases = function LSnil -> 1 | LScons (_, s, l) -> size s + cases l in cases l
  | _ -> 1

(* The functions among [ids] that are small enough to be read as a part of their callers, and do not call themselves. *)
let small_functions defs ids =
  List.filter (fun id -> match List.assoc_opt id defs with
      | Some (Gfun (Internal f)) ->
          f.fn_vars = [] && f.fn_callconv.cc_vararg = None && size f.fn_body <= 40
          && (let next = List.concat_map (function
                | `Call (Evar (x, _), al) -> x :: List.filter (fun i -> List.exists (names i) al) ids
                | `Call (a, al) -> List.filter (fun i -> List.exists (names i) (a :: al)) ids
                | `Use a -> List.filter (fun i -> names i a) ids) (parts f.fn_body []) in
              not (List.mem id (reached defs next)))
      | _ -> false) ids

(* The structures that [ids] get a pointer to. *)
let structures defs ids = List.sort_uniq compare (List.concat_map (fun id -> match List.assoc_opt id defs with
    | Some (Gfun (Internal f)) ->
        List.filter_map (function (_, Tpointer (Tstruct (s, _), _)) -> Some s | _ -> None) f.fn_params
    | _ -> []) ids)

(* The structures in the variables of [ids]. *)
let local_structures defs ids = List.concat_map (fun id -> match List.assoc_opt id defs with
    | Some (Gfun (Internal f)) -> List.filter_map (function (_, Tstruct (s, _)) -> Some s | _ -> None) f.fn_vars
    | _ -> []) ids

(* What the variables of [s] are set to. *)
let rec settings s acc = match s with
  | Sset (x, a) -> (x, a) :: acc
  | Ssequence (a, b) | Sloop (a, b) | Sifthenelse (_, a, b) -> settings a (settings b acc)
  | Slabel (_, a) -> settings a acc
  | Sswitch (_, l) -> let rec cases = function LSnil -> acc | LScons (_, s, l) -> settings s (cases l) in cases l
  | _ -> acc

(* The variables that [is] holds for, or that are set to such a variable. [is vars a]: about [a], if [vars] are some of these. *)
let variables is s =
  let l = settings s [] in
  let rec go vars =
    let next = List.sort_uniq compare (List.filter_map (fun (x, a) -> if is vars a then Some x else None) l) in
    if List.length next > List.length vars then go next else vars in
  go []

(* Whether [a] says what number is in a field, as in `h->owns` or `h->owns != 0`, or what was in it, as in `w` after `w = h->owns`. *)
let rec number vars = function
  | Efield (_, _, (Tint0 _ | Tlong0 _)) -> true
  | Etempvar (x, _) -> List.mem x vars
  | Eunop (_, a, _) | Ecast (a, _) -> number vars a
  | Ebinop (_, a, (Econst_int _ | Econst_long _), _) -> number vars a
  | _ -> false

(* Whether [a] is a pointer from a field. *)
let rec field vars = function
  | Efield (_, _, Tpointer _) -> true
  | Etempvar (x, _) -> List.mem x vars
  | Ecast (a, _) -> field vars a
  | _ -> false

(* Whether [id] returns a number that is in a field, as in `return h->owns;`, or what it says, as in `if (h->owns) return 1; return 0;`. *)
let tells_flag defs id = match List.assoc_opt id defs with Some (Gfun (Internal f)) ->
  let number = number (variables number f.fn_body) in
  let rec returns = function
    | Sreturn (Some (Econst_int _)) -> true
    | Ssequence (a, b) | Sifthenelse (_, a, b) -> returns a || returns b
    | _ -> false in
  let rec look = function
    | Sreturn (Some a) -> number a
    | Sifthenelse (a, b, c) -> number a && (returns b || returns c)
    | Ssequence (a, b) -> look a || look b
    | _ -> false in
  look f.fn_body
  | _ -> false

(* Whether [a] says if two pointers are equal, as in `h->data != p`. This is not about [NULL]. The answer can be in one of [vars]. *)
let rec compares vars = function
  | Etempvar (x, _) -> List.mem x vars
  | Eunop (_, a, _) | Ecast (a, _) -> compares vars a
  | Ebinop ((Oeq | One), a, b, _) ->
      let rec pointer = function
        | Etempvar (_, Tpointer _) | (Evar (_, (Tpointer _ | Tarray _)) | Efield (_, _, (Tpointer _ | Tarray _))) | Eaddrof _ -> true
        | Ecast (a, _) -> pointer a
        | _ -> false in
      pointer a && pointer b
  | _ -> false

let is_memset defs id = match List.assoc_opt id defs with Some (Gfun (External (EF_external (n, _), _, _, _))) -> n = ['m'; 'e'; 'm'; 's'; 'e'; 't'] | _ -> false

(* Whether [id] clears a structure that it gets, as in `memset(s, 0, sizeof *s)`. *)
let clears_parameter defs id = match List.assoc_opt id defs with Some (Gfun (Internal f)) ->
  let rec given = function
    | Etempvar (x, Tpointer (Tstruct _, _)) -> List.mem_assoc x f.fn_params
    | Ecast (a, _) -> given a
    | _ -> false in
  List.exists (function `Call (Evar (g, _), a :: _ :: Esizeof (Tstruct _, _) :: _) -> is_memset defs g && given a | _ -> false) (parts f.fn_body [])
  | _ -> false

(* The functions that get the address of a local structure that is cleared, by [memset] or by one of them, as in `init(&h); ... drop(&h);`. *)
let helpers_of_cleared defs = List.sort_uniq compare (List.concat_map (fun (_, d) -> match d with
  | Gfun (Internal f) ->
      let local = List.filter_map (function (x, Tstruct _) -> Some x | _ -> None) f.fn_vars in
      let rec address = function
        | Eaddrof (Evar (x, _), _) when List.mem x local -> Some x
        | Ecast (a, _) -> address a
        | _ -> None in
      let calls = if local = [] then [] else List.filter_map (function
          | `Call (Evar (g, _), al) -> (match List.filter_map address al with [] -> None | l -> Some (g, l))
          | _ -> None) (parts f.fn_body []) in
      let cleared = List.concat_map (fun (g, l) -> if is_memset defs g || clears_parameter defs g then l else []) calls in
      List.filter_map (fun (g, l) -> if List.exists (fun x -> List.mem x cleared) l then Some g else None) calls
  | _ -> []) defs)

(* Whether [id] releases a field because of a number in another field, as in `if (h->owns) free(h->data);`
   or `if (!h->owns) return; free(h->data);`, or because it is another pointer than one that the caller gives, as in `if (h->data != p) free(h->data);`.
   All of these may be read into variables first. [drops]: what releases.
   With [params], this is about releasing a parameter, as in `if (q != p) free(q);` or `if (owns) free(q);`. *)
let releases_by_flag ?(params = false) defs drops id = match List.assoc_opt id defs with Some (Gfun (Internal f)) ->
  let field = if params then (function Etempvar (x, _) | Ecast (Etempvar (x, _), _) -> List.mem_assoc x f.fn_params | _ -> false) else field (variables field f.fn_body) in
  let number = let number = number (variables number f.fn_body) in
    let given vars = function Etempvar (x, (Tint0 _ | Tlong0 _)) -> List.mem x vars | _ -> false in
    let rec told = function
      | Eunop (_, a, _) | Ecast (a, _) | Ebinop (_, a, (Econst_int _ | Econst_long _), _) -> told a
      | a -> given (List.map fst f.fn_params) a in
    (* In `p != a && n > 2`, the second answer is stored where the first one is known. *)
    let rec answers vars = function
      | Sifthenelse (a, b, c) ->
          (if compares vars a then List.filter_map (function (x, (Econst_int _ | Ecast (_, Tint0 (IBool, _, _)))) -> Some x | _ -> None) (settings b (settings c [])) else [])
          @ answers vars b @ answers vars c
      | Ssequence (a, b) | Sloop (a, b) -> answers vars a @ answers vars b
      | _ -> [] in
    let rec all vars = let next = List.sort_uniq compare (vars @ answers vars f.fn_body) in if List.length next > List.length vars then all next else vars in
    let compares = compares (all (variables compares f.fn_body)) in
    fun a -> (if params then told a else number a) || compares a in
  let releases s = List.exists (function `Call (Evar (g, _), al) -> drops g && List.exists field al | _ -> false) (parts s []) in
  let rec returns = function
    | Sreturn _ -> true
    | Ssequence (a, b) | Sifthenelse (_, a, b) -> returns a || returns b
    | _ -> false in
  let rec leaves = function
    | Sifthenelse (a, b, c) -> number a && (returns b || returns c)
    | Ssequence (a, b) -> leaves a || leaves b
    | _ -> false in
  let rec look = function
    | Ssequence (a, b) when leaves a && releases b -> true
    | Sifthenelse (a, b, c) -> (number a && (releases b || releases c)) || look b || look c
    | Ssequence (a, b) | Sloop (a, b) -> look a || look b
    | _ -> false in
  look f.fn_body
  | _ -> false

(* The rounds of theories/Inlined.v for [ids], and the new names with those that they stand for.
   Each round writes the functions into all others, so the next one finds what they call themselves. *)
let rounds taken ids p =
  let rec free n = if taken n then free (Coq_Pos.succ n) else n in
  let rec go k next p acc news =
    if k = 0 then (List.rev acc, news) else
      let ids = small_functions p.prog_defs0 ids in
      let (next, news', round) = List.fold_left (fun (n, news, round) id -> match List.assoc_opt id p.prog_defs0 with
          | Some (Gfun (Internal f)) ->
              let (n, l) = List.fold_left (fun (n, l) (x, _) -> let n = free n in (Coq_Pos.succ n, (x, n) :: l)) (n, []) (f.fn_params @ f.fn_temps) in
              (n, l @ news, (id, List.rev l) :: round)
          | _ -> (n, news, round)) (next, news, []) ids in
      if round = [] then (List.rev acc, news) else
        let p' = inlined round p in
        if p'.prog_defs0 = p.prog_defs0 then (List.rev acc, news) else go (k - 1) next p' (round :: acc) news' in
  go 4 (next_name p) p [] []
