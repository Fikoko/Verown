(* Prints numbers, Clight statements as C, and the checker's reasons. *)

open Core

(* ---- Numbers, in decimal, whatever their size ---- *)

let positive (p : positive) : string =
  (* digits, least significant first *)
  let rec double carry = function
    | [] -> if carry = 0 then [] else [carry]
    | d :: r -> let x = 2 * d + carry in (x mod 10) :: double (x / 10) r in
  let rec go = function XH -> [1] | XO p -> double 0 (go p) | XI p -> double 1 (go p) in
  String.concat "" (List.rev_map string_of_int (go p))

let z = function Z0 -> "0" | Zpos p -> positive p | Zneg p -> "-" ^ positive p

(* ---- Clight, as C. Casts are left out. ---- *)

(* The variables that Fields.v adds, with what they are read from. *)
let saved : (positive * string) list ref = ref []

(* The fields that Inplace.v reads as variables of their own, in the function that is shown. *)
let pieces : (positive * string) list ref = ref []

(* The fields that Rooms.v puts into variables of their own: the function, the variable, and the field. *)
let rooms : (positive * (positive * string)) list ref = ref []

(* The numbers that `memset` leaves 0, with the functions. *)
let zero : (positive * string) list ref = ref []

(* Those of the function that is shown. *)
let fields : (positive * string) list ref = ref []

let ident names id = match PTree.get id names with
  | _ when List.mem_assoc id !fields -> List.assoc id !fields
  | Some s -> s
  | None when List.mem_assoc id !pieces -> List.assoc id !pieces
  | None when List.mem_assoc id !saved -> List.assoc id !saved
  | None -> (* The two variables that Once.v adds. *)
      if id = stale then "<no value>" else if id = kept then "result'" else
      match List.assoc_opt id (List.map snd !rooms) with Some s -> s | None -> "x" ^ positive id

(* A field. A new variable can have the same number as a field: they do not get in each other's way. *)
let field_name names id = match PTree.get id names with Some s -> s | None -> ident names id

let binary = function
  | Oadd -> "+" | Osub -> "-" | Omul -> "*" | Odiv -> "/" | Omod -> "%" | Oand -> "&"
  | Oor -> "|" | Oxor -> "^" | Oshl -> "<<" | Oshr -> ">>" | Oeq -> "==" | One -> "!="
  | Olt -> "<" | Ogt -> ">" | Ole -> "<=" | Oge -> ">="

let rec expr names a =
  let e = expr names and x = ident names in
  match a with
  | Evar (i, _) | Etempvar (i, _) -> x i
  | Econst_int (k, _) -> z (Int.signed k)
  | Econst_long (k, _) -> z (Int64.signed k)
  | Econst_float _ | Econst_single _ -> "<float>"
  | Efield (Ederef (a, _), f, _) -> inner names a ^ "->" ^ field_name names f
  | Efield (a, f, _) -> inner names a ^ "." ^ field_name names f
  | Ederef (Econst_long (Z0, _), _) -> "<any value>"
  | Ederef (Ebinop (Oadd, a, b, _), _) -> inner names a ^ "[" ^ e b ^ "]"
  | Ederef (a, _) -> "*" ^ inner names a
  | Eaddrof (a, _) -> "&" ^ inner names a
  | Eunop (Onotbool, a, _) -> "!" ^ inner names a
  | Eunop (Onotint, a, _) -> "~" ^ inner names a
  | Eunop (Oneg, a, _) -> "-" ^ inner names a
  | Eunop (Oabsfloat, a, _) -> "fabs(" ^ e a ^ ")"
  | Ebinop (op, a, b, _) -> inner names a ^ " " ^ binary op ^ " " ^ inner names b
  | Ecast (a, _) -> e a
  | Esizeof _ -> "sizeof(...)"
  | Ealignof _ -> "_Alignof(...)"

and inner names a = match a with
  | Ebinop _ -> "(" ^ expr names a ^ ")"
  | Ecast (a, _) -> inner names a
  | _ -> expr names a

(* Functions that stand for "it has succeeded", with the names of the real ones. *)
let takers : (positive * string) list ref = ref []

let stmt names s =
  let e = expr names and x = ident names in
  match s with
  | Sskip -> ";"
  | Sassign (a, b) -> e a ^ " = " ^ e b ^ ";"
  | Sset (i, a) when List.mem_assoc i !saved -> e a ^ " (read for a condition)"
  | Sset (i, a) -> x i ^ " = " ^ e a ^ ";"
  | Scall (None, Evar (f, _), al) when List.mem_assoc f !takers ->
      List.assoc f !takers ^ "(...) if it takes " ^ String.concat ", " (List.map e (List.tl al))
  | Scall (o, f, al) ->
      (match o with Some i -> x i ^ " = " | None -> "")
      ^ inner names f ^ "(" ^ String.concat ", " (List.map e al) ^ ");"
  | Sbuiltin (_, _, _, al) -> "<builtin>(" ^ String.concat ", " (List.map e al) ^ ");"
  | Ssequence _ -> "{ ... }"
  | Sifthenelse (a, _, _) -> "if (" ^ e a ^ ") ..."
  | Sloop _ -> "<loop>"
  | Sbreak -> "break;"
  | Scontinue -> "continue;"
  | Sreturn None -> "return;"
  | Sreturn (Some a) -> "return " ^ e a ^ ";"
  | Sswitch (a, _) -> "switch (" ^ e a ^ ") ..."
  | Slabel (l, _) -> x l ^ ": ..."
  | Sgoto l -> "goto " ^ x l ^ ";"

(* A statement of a function that was read as if `*b` was the variable `b`, or that Inplace.v has added: see there. *)
let placed_stmt names b s =
  let is_piece i = List.mem_assoc i !pieces in
  let same i = i = b in
  let rec back a = match a with
    | Evar (i, t) when same i -> Ederef (Etempvar (i, Tpointer (t, { attr_volatile = false; attr_alignas = None })), t)
    | Eaddrof (Evar (i, _), t) when same i -> Etempvar (i, t)
    | Ederef (a, t) -> Ederef (back a, t)
    | Eaddrof (a, t) -> Eaddrof (back a, t)
    | Eunop (o, a, t) -> Eunop (o, back a, t)
    | Ebinop (o, a, c, t) -> Ebinop (o, back a, back c, t)
    | Ecast (a, t) -> Ecast (back a, t)
    | Efield (a, f, t) -> Efield (back a, f, t)
    | _ -> a in
  let known f = PTree.get f names <> None in
  let field = function Efield (Evar (i, _), x, _) when is_piece i -> ident names i ^ "." ^ ident names x | Efield (_, x, _) -> ident names b ^ "->" ^ ident names x | a -> expr names a in
  let rec inside = function Efield (Evar (i, _), _, _) -> same i | Efield (a, _, _) -> inside a | _ -> false in
  let held = function Efield (Evar _, _, _) as a -> field a | a -> expr names (back a) in
  match s with
  | Sifthenelse (Ederef ((Efield _ as a), _), Sskip, Sskip) when inside a ->
      "the end of the function, where `" ^ held a ^ "` still holds it"
  | Sifthenelse (Ederef (((Evar (i, _) | Efield (Evar (i, _), _, _)) as a), _), Sskip, Sskip) when is_piece i ->
      "the end of the function, where `" ^ field a ^ "` still holds it"
  | Scall (None, Evar (f, _), [a]) when not (known f) -> "`" ^ expr names (back a) ^ "`, which is stored in `" ^ ident names b ^ "`"
  | Scall (Some _, Evar (f, _), []) when not (known f) -> "the start of the function"
  | Sassign (a, c) -> stmt names (Sassign (back a, back c))
  | Sset (i, a) -> stmt names (Sset (i, back a))
  | Scall (o, f, al) -> stmt names (Scall (o, back f, List.map back al))
  | Sreturn (Some a) -> stmt names (Sreturn (Some (back a)))
  | Sifthenelse (a, t, e) -> stmt names (Sifthenelse (back a, t, e))
  | _ -> stmt names s

(* ---- Reasons ---- *)

(* The variables that hold a handle; those that clightgen made only if there are no others. *)
let holders names err h =
  let ids t = List.filter_map (fun (i, h') -> if h = h' && not (List.mem_assoc i !saved) then Some (ident names i) else None)
      (PTree.elements t) in
  let l = List.sort_uniq compare (ids err.at_env.pvars @ ids err.at_env.ptemps) in
  let own = List.filter (fun s -> s <> "_res" && not (String.contains s '\'')) l in
  match (if own = [] then l else own) with
  | [] -> "a pointer"
  | l -> "`" ^ String.concat "` or `" l ^ "`"

let violation names err v =
  let who = holders names err in
  let status h = PTree.get h err.at_ledger.own.handles in
  let gone h = match status h with
    | Some s -> not (is_live err.at_ledger.own (status_resource s))
    | None -> false in
  let borrowed h = match status h with Some (Borrower _) -> true | _ -> false in
  (* The checker gives this status to variables that a loop invariant, or one for the code after an `if`, has to forget. *)
  let forgotten h = match status h with Some (Moved _) -> true | _ -> false in
  (* A borrower also gets it when a part of what it was borrowed from may have been released. *)
  let pruned h = match status h with
    | Some (Moved r) -> List.exists (function EPrune (_, r') -> r = r' | _ -> false) err.at_ledger.history
    | _ -> false in
  let describe h ~borrow ~gone:text ~call =
    if pruned h then who h ^ " may point to a part that an earlier call has released"
    else if forgotten h then who h ^ " may be in different states here, depending on how the program got here"
    else if not (gone h) && status h <> None then
      Printf.sprintf "%s is given to this call, which also %s it" (who h) call
    else if borrowed h then borrow (who h)
    else who h ^ text in
  match v with
  | UseAfterMove h | UseAfterDrop h ->
      describe h ~call:"uses" ~gone:" is used after it was released or given away"
        ~borrow:(fun w ->
          w ^ " is used, but what it was borrowed from has been released or given away")
  | MoveAfterMove h | MoveAfterDrop h | DropAfterMove h | DoubleDrop h ->
      describe h ~call:"releases or takes" ~gone:" is released or given away a second time"
        ~borrow:(fun w -> w ^ " is only borrowed, and cannot be released or given away")
  | MoveOfBorrow h | DropOfBorrow h ->
      who h ^ " is only borrowed, and cannot be released or given away"
  | PruneOfBorrow h when (match status h with Some (Owner _ | Lent _) -> true | _ -> false) ->
      "this call may release a part of " ^ who h ^ ", and another argument may be such a part"
  | PruneOfBorrow h ->
      who h ^ " is only borrowed, and this call may release a part of it that the owner still uses"
  | Malformed ->
      "a tracked pointer is passed as an `untracked` argument, or a signature asks for \
       something impossible"

(* [either f]: the signature of [f] says that it releases its argument or gives it back. *)
let reason names either err = match err.why with
  | Leaks when (match err.at_stmt with Some (Scall (_, Evar (f, _), _)) -> either f | _ -> false) ->
      "this function releases its argument or gives it back. Outside of trusted functions and those that they \
       call, this is only followed if it has no body, such as `realloc`, and its result goes into a variable"
  | Violation v -> violation names err v
  | LoadsPointer ->
      "a pointer is read from the memory of a tracked resource, and may not outlive it"
  | UnknownPointer ->
      "a pointer is released or given away that was read from memory, made from an integer, \
       passed as `untracked`, or returned without a signature that says what it is"
  | StrayPointer ->
      "this may release something that was never allocated, such as a variable, a string literal, or a pointer that was never set"
  | NeverSet a -> Printf.sprintf "`%s` is used here, but it may never have been set" (expr names a)
  | ReadsUnset a -> Printf.sprintf "this call may read a part of `%s` that was never set" (expr names a)
  | UnsureStore ->
      "whoever has the container releases what is stored here. It could not be proved that this can be released"
  | MovedPointer ->
      "this may release a pointer that is not at the start of what was allocated, because something was added to it"
  | SeveralPointers -> "this could be one of several tracked pointers"
  | StoresPointer -> "a tracked pointer is stored outside a local variable"
  | Leaks ->
      "a tracked pointer could be reached without being seen, for example because the \
       address of its variable leaks"
  | WrongArguments ->
      (match err.at_stmt with
       | Some (Scall (_, Evar (_, Tfunction (_, _, { cc_vararg = Some _; _ })), _)) ->
           "the arguments do not fit the function's signature. It has a variable number of them, \
            and those that the signature does not list must not be tracked pointers. A trusted \
            signature that ends with `...` lets the function borrow them"
       | _ -> "the arguments do not fit the function's signature")
  | NoSignature ->
      (match err.at_stmt with
       | Some (Scall (_, Evar (f, Tfunction _), _)) ->
           Printf.sprintf "`%s` has no signature" (ident names f)
       | _ -> "a call through a pointer has no signature")
  | MayCall f ->
      Printf.sprintf "a call through a pointer could reach `%s`, which has the same type and no claim"
        (ident names f)
  | Unsupported ->
      (match err.at_stmt with
       | Some (Sgoto _ | Slabel _) -> "a function with a `goto` is only supported if each goes to a later label, outside of loops and `switch`"
       | Some (Sbuiltin (_, (EF_vload _ | EF_vstore _), _, _)) -> "this access to a `volatile` variable is not supported"
       | Some (Sbuiltin (_, EF_inline_asm _, _, _)) -> "inline assembly is not supported"
       | Some (Sbuiltin (_, EF_memcpy _, _, _)) ->
           "`__builtin_memcpy_aligned` is not supported"
       | Some (Sbuiltin _) -> "this compiler builtin is not supported"
       | _ -> "this statement is not supported")
  | NoInvariant -> "no invariant was found for a loop"
  | StrayJump -> "`break` or `continue` where it is not supported"
  | WrongResult -> "what is returned does not fit the claim"

(* ---- Claims ---- *)

(* The second functions for those that return one of several arguments, and which: see Twins.v. *)
let one_of : (positive * int list) list ref = ref []

(* As in a signature file. *)
let claim names id (f : function0) sg =
  let param (i, _) = ident names i in
  let rec int = function O -> 0 | S n -> 1 + int n in
  let out = Option.map int sg.sig_out in
  let update = out <> None && List.nth_opt sg.sig_params (Option.get out) = Some PDrop in
  let mode i m = if out = Some i then
      (if not update then "out" else if sg.sig_result = ROwned then "update" else "clear")
    else match m with
    | PIgnore -> "untracked" | PBorrow -> "borrow" | POverlap -> "overlap" | PPrune -> "prune" | PMove -> "move" | PDrop -> "drop" in
  let rec nth l n = match l, n with
    | x :: _, O -> param x | _ :: r, S n -> nth r n | [], _ -> "?" in
  Printf.sprintf "claim %s(%s)%s" (ident names id)
    (String.concat ", " (List.mapi (fun i (m, x) -> mode i m ^ " " ^ param x)
                          (List.combine sg.sig_params f.fn_params)))
    (match sg.sig_result with
     | RNone when List.mem_assoc id !one_of ->
         " -> borrow " ^ String.concat " or " (List.map (fun i -> param (List.nth f.fn_params i)) (List.assoc id !one_of))
     | RNone -> "" | ROwned when update -> "" | ROwned -> " -> owned"
     | RMoveOf n -> " -> move " ^ nth f.fn_params n
     | RBorrowOf n -> " -> borrow " ^ nth f.fn_params n)

(* ---- Leaks ---- *)

(* [container]: the function stores in a container itself, and is read as if this was a variable. *)

let leak ?(container = false) names l =
  let what = match l.source_of with
    | Some (From (Scall (_, f, al))) ->
        "the resource from `" ^ expr names f ^ "(" ^ String.concat ", " (List.map (expr names) al) ^ ")`"
    | Some (From s) -> "the resource from `" ^ stmt names s ^ "`"
    | Some (Param i) when container -> "what `" ^ ident names i ^ "` holds when the function is called"
    | Some (Param i) -> "`" ^ ident names i ^ "`, which the function owns,"
    | None -> "a resource" in
  match l.kind with
  | StillOwned -> what ^ " may never be released"
  | Overwritten -> what ^ " may be lost: the last variable that holds it gets another value"
  | Ignored -> "the result of this call owns a resource, and is not used"
  | NotFollowed -> "leaks could not be checked beyond this point"
