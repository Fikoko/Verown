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
