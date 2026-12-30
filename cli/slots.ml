(* Structures with several pointers.

   A function that releases two pointers of a structure is only right if they are different. [report_touches_only_live] in theories/Tool.v says so, and the
   functions that get the structure from their caller are checked for it. The others are not, so this searches the program for stores that could make two of
   the pointers the same. It is only a search: nothing is proved of it, and so what it looks for is still listed as assumed. *)

open Core

let int_of_z x = int_of_string (Show.z x)

type fresh = positive * positive          (* the function, and the variable that the new pointer was put in first *)

type store = {
  slot : int;                             (* where in the structure *)
  origin : fresh list option;             (* [None]: this can be any pointer *)
  where : positive * statement
}

let is_struct = function Tstruct _ -> true | _ -> false

let rec bare = function Ecast (a, _) -> bare a | a -> a

let is_null a = match bare a with
  | Econst_int (n, _) -> Show.z n = "0" | Econst_long (n, _) -> Show.z n = "0" | _ -> false

(* Where structures of type [s] are in one of type [t]. *)
let rec places ce depth t s : int list =
  if t = s then [0]
  else match t with
    | Tstruct (i, _) when depth > 0 ->
        (match PTree.get i ce with
         | Some co -> List.concat_map (fun m ->
             match field_offset ce (name_member m) co.co_members, field_type (name_member m) co.co_members with
             | OK (d, _), OK ty -> List.map (fun x -> int_of_z d + x) (places ce (depth - 1) ty s)
             | _ -> []) co.co_members
         | None -> [])
    | _ -> []

let slots_of ce t = match pointer_slots ce t with Some l -> List.map int_of_z l | None -> []

(* The pointer at [x] in a structure of type [t], such as `at.name`. *)
let rec field_name ce names t x = match t with
  | Tstruct (i, _) ->
      (match PTree.get i ce with
       | Some co ->
           (match List.find_map (fun m ->
              let id = name_member m in
              match field_offset ce id co.co_members, field_type id co.co_members with
              | OK (d, _), OK ty when List.mem (x - int_of_z d) (slots_of ce ty) ->
                  let rest = field_name ce names ty (x - int_of_z d) in
                  Some (Show.ident names id ^ (if rest = "" then "" else "." ^ rest))
              | _ -> None) co.co_members with Some s -> s | None -> "")
       | None -> "")
  | _ -> ""

(* What a pointer in a local variable is: the results of these calls, which return new memory, or unknown.

   A function like `realloc` returns new memory, or its argument: [gives_back] says which one that is. If the argument was read from the field at [x], then the result
   is only known if it is stored in this field again. [field] says where in the structure a field is. *)
let origin is_new gives_back field (f : function0) fid =
  let from = Hashtbl.create 3 in
  let defs = Hashtbl.create 17 in
  let rec go = function
    | Sset (x, a) -> Hashtbl.add defs x (`Copy a)
    | Scall (Some x, Evar (g, _), _) when is_new g -> Hashtbl.add defs x `New
    | Scall (Some x, Evar (g, _), al) when gives_back g <> None ->
        Hashtbl.add defs x (match Option.bind (gives_back g) (List.nth_opt al) with Some a -> `Again a | None -> `Other)
    | Scall (Some x, _, _) | Sbuiltin (Some x, _, _, _) -> Hashtbl.add defs x `Other
    | Ssequence (a, b) | Sifthenelse (_, a, b) | Sloop (a, b) -> go a; go b
    | Slabel (_, a) -> go a
    | Sswitch (_, l) -> cases l
    | _ -> ()
  and cases = function LSnil -> () | LScons (_, s, l) -> go s; cases l in
  go f.fn_body;
  List.iter (fun (x, _) -> Hashtbl.add defs x `Other) f.fn_params;
  let both a b = match a, b with Some a, Some b -> Some (a @ b) | _ -> None in
  let rec value depth a = if is_null a then Some [] else match bare a with
    | Etempvar (x, _) when depth > 0 ->
        List.fold_left (fun l d -> both l (match d with
            | `New -> Some [(fid, x)] | `Other -> None
            | `Again a -> (match value (depth - 1) a, read depth a with
                | Some l, _ -> Some ((fid, x) :: l)
                | None, Some at -> Hashtbl.replace from (fid, x) at; Some [(fid, x)]
                | None, None -> None) | `Copy a -> value (depth - 1) a)) (Some []) (Hashtbl.find_all defs x)
    | _ -> None
  (* The field that the value was read from. *)
  and read depth a = match bare a with
    | Efield (b, i, _) -> (match field b i with [] -> None | l -> Some l)
    | Etempvar (x, _) when depth > 0 -> (match Hashtbl.find_all defs x with [`Copy a] -> read (depth - 1) a | _ -> None)
    | _ -> None in
  fun at a -> match value 10 a with
    | Some l when List.exists (fun y -> match Hashtbl.find_opt from y with Some l -> l <> [at] | None -> false) l -> None
    | o -> o

(* Everything in the program that may store a pointer other than NULL in a structure of type [t]. *)
let stores is_new gives_back ce defs t : store list =
  let slots = slots_of ce t in
  let found = ref [] in
  let body fid (f : function0) =
    let add at x o = if List.mem x slots then found := { slot = x; origin = o; where = (fid, at) } :: !found in
    let field b i = match typeof b with
      | Tstruct (s, _) as ty ->
          (match PTree.get s ce with
           | Some co -> (match field_offset ce i co.co_members with
               | OK (d, _) -> List.map (fun x -> x + int_of_z d) (places ce 20 t ty) | _ -> [])
           | None -> [])
      | _ -> [] in
    let origin = origin is_new gives_back field f fid in
    (* The address of such a field: anything can be stored there. *)
    let rec address at = function
      | Eaddrof ((Efield (b, i, ty)), _) ->
          if not (is_struct ty) then List.iter (fun x -> add at x None) (field b i); address at b
      | Ecast (a, Tpointer (ty, _)) ->
          (match typeof a, ty with
           | Tpointer (s, _), (Tpointer _ | Tstruct _ | Tunion _) when is_struct s && s <> ty ->
               List.iter (fun d -> List.iter (fun x -> add at (d + x) None) (slots_of ce s)) (places ce 20 t s)
           | _ -> ());
          address at a
      | Ederef (a, _) | Eaddrof (a, _) | Eunop (_, a, _) | Ecast (a, _) | Efield (a, _, _) -> address at a
      | Ebinop (_, a, b, _) -> address at a; address at b
      | _ -> () in
    let rec go s = match s with
      | Sassign (a, e) ->
          address s a; address s e;
          (match typeof a with
           | Tstruct _ as ty when ty <> t ->
               List.iter (fun d -> List.iter (fun x -> add s (d + x) None) (slots_of ce ty)) (places ce 20 t ty)
           | Tstruct _ -> ()
           | _ -> (match a with
               | Efield (b, i, _) when not (is_null e) -> List.iter (fun x -> add s x (origin x e)) (field b i)
               | _ -> ()))
      | Sset (_, e) | Sreturn (Some e) -> address s e
      | Scall (_, a, al) -> List.iter (address s) (a :: al)
      | Sbuiltin (_, _, _, al) -> List.iter (address s) al
      | Ssequence (a, b) | Sloop (a, b) -> go a; go b
      | Sifthenelse (e, a, b) -> address s e; go a; go b
      | Slabel (_, a) -> go a
      | Sswitch (e, l) -> address s e; cases l
      | _ -> ()
    and cases = function LSnil -> () | LScons (_, s, l) -> go s; cases l in
    go f.fn_body in
  List.iter (function (fid, Gfun (Internal f)) -> body fid f | _ -> ()) defs;
  List.rev !found

let shared a b = match a.origin, b.origin with
  | Some a, Some b -> List.exists (fun x -> List.mem x b) a
  | _ -> true

(* Two stores that could make two of the pointers in [among] the same. A pointer that is unknown could be any of the others. *)
let same among found =
  let found = List.filter (fun s -> List.mem s.slot among) found in
  List.find_map (fun a -> Option.map (fun b -> (a, b)) (List.find_opt (fun b -> a.slot <> b.slot && shared a b) found)) found

(* A store of new memory in the field [x], which is not released, and that is not also put in one of the fields in [released]. *)
let lost released x found =
  List.find_opt (fun a -> a.slot = x && (match a.origin with Some (_ :: _) -> true | _ -> false)
    && not (List.exists (fun b -> List.mem b.slot released && b.origin <> None && shared a b) found)) found
