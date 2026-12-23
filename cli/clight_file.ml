(* Reads the .v files that CompCert's clightgen writes.

   This part is trusted: a mistake here would have the checker look at another program.
   So it accepts exactly the form that clightgen writes, and stops at anything else.
   tests/cli/ compares what it reads with what Rocq reads. *)

open Core

exception Error of int * string            (* line, message *)

let fail line fmt = Printf.ksprintf (fun s -> raise (Error (line, s))) fmt

(* ---- Tokens ---- *)

type token =
  | Name of string                         (* may be qualified: Int.repr *)
  | Number of string
  | String of string
  | Symbol of string
  | End                                    (* the period that ends a sentence *)
  | Eof

let describe = function
  | Name s | Number s | Symbol s -> "`" ^ s ^ "`"
  | String s -> "\"" ^ s ^ "\""
  | End -> "`.`"
  | Eof -> "the end of the file"

let is_letter c = (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c = '_'
let is_digit c = c >= '0' && c <= '9'
let is_space c = c = ' ' || c = '\n' || c = '\t' || c = '\r'

let tokens (s : string) : (token * int) array =
  let n = String.length s in
  let out = ref [] and line = ref 1 in
  let add t = out := (t, !line) :: !out in
  let at i = if i < n then s.[i] else '\000' in
  let rec skip_while p i = if i < n && p s.[i] then skip_while p (i + 1) else i in
  let rec name i =
    let j = skip_while (fun c -> is_letter c || is_digit c || c = '\'') i in
    if at j = '.' && is_letter (at (j + 1)) then name (j + 1) else j in
  let rec string b start i =
    if i >= n then fail start "unfinished string"
    else if s.[i] = '"' then
      if at (i + 1) = '"' then (Buffer.add_char b '"'; string b start (i + 2)) else i + 1
    else (if s.[i] = '\n' then incr line; Buffer.add_char b s.[i]; string b start (i + 1)) in
  let rec go i =
    if i >= n then add Eof
    else
      let c = s.[i] in
      if c = '\n' then (incr line; go (i + 1))
      else if is_space c then go (i + 1)
      else if is_letter c then
        let j = name i in add (Name (String.sub s i (j - i))); go j
      else if is_digit c then begin
        let j = skip_while is_digit i in
        if is_letter (at j) then fail !line "badly formed number";
        add (Number (String.sub s i (j - i))); go j
      end
      else if c = '"' then begin
        let b = Buffer.create 16 in
        let start = !line in
        let j = string b start (i + 1) in
        out := (String (Buffer.contents b), start) :: !out; go j
      end
      else if c = '.' && (i + 1 >= n || is_space s.[i + 1]) then (add End; go (i + 1))
      else
        let two = if i + 1 < n then String.sub s i 2 else "" in
        if List.mem two ["::"; ":="; "{|"; "|}"] then (add (Symbol two); go (i + 2))
        else if String.contains "():;,$%*-" c && two <> "(*" then
          (add (Symbol (String.make 1 c)); go (i + 1))
        else fail !line "unexpected character %C" c in
  go 0;
  Array.of_list (List.rev !out)

(* ---- Terms ---- *)

type term = { line : int; node : node }
and node =
  | Atom of string
  | Num of string * string                 (* digits, scope: "", "positive" or "N" *)
  | Neg of string
  | Text of string
  | Quoted of string                       (* $"name" *)
  | App of term * term list
  | Cons of term * term
  | Tuple of term list
  | Record of (string * term) list

type stream = { toks : (token * int) array; mutable pos : int }

let peek st = fst st.toks.(st.pos)
let line st = snd st.toks.(st.pos)
let advance st = if st.pos < Array.length st.toks - 1 then st.pos <- st.pos + 1

let expect st t =
  if peek st = t then advance st
  else fail (line st) "expected %s, found %s" (describe t) (describe (peek st))

let symbol st s = expect st (Symbol s)

let name st = match peek st with
  | Name s -> advance st; s
  | t -> fail (line st) "expected a name, found %s" (describe t)

let rec term st =
  let l = line st in
  let hd = application st in
  if peek st = Symbol "::" then begin
    advance st; let tl = term st in { line = l; node = Cons (hd, tl) }
  end else hd

and application st =
  let l = line st in
  match atom st with
  | None -> fail l "expected a term, found %s" (describe (peek st))
  | Some f ->
      let rec args acc = match atom st with Some a -> args (a :: acc) | None -> List.rev acc in
      (match args [] with [] -> f | al -> { line = l; node = App (f, al) })

and atom st =
  let l = line st in
  let node n = Some { line = l; node = n } in
  match peek st with
  | Name s -> advance st; node (Atom s)
  | String s -> advance st; node (Text s)
  | Number d ->
      advance st;
      if peek st = Symbol "%" then begin
        advance st;
        match name st with
        | "positive" | "N" as s -> node (Num (d, s))
        | s -> fail l "unknown scope %%%s" s
      end else node (Num (d, ""))
  | Symbol "$" ->
      advance st;
      (match peek st with
       | String s -> advance st; node (Quoted s)
       | t -> fail l "expected a string after $, found %s" (describe t))
  | Symbol "(" ->
      advance st;
      if peek st = Symbol "-" then begin
        advance st;
        match peek st with
        | Number d -> advance st; symbol st ")"; node (Neg d)
        | t -> fail l "expected a number, found %s" (describe t)
      end else begin
        let first = term st in
        let rec more acc =
          if peek st = Symbol "," then (advance st; more (term st :: acc)) else List.rev acc in
        let l' = more [first] in
        symbol st ")";
        match l' with [t] -> Some t | _ -> node (Tuple l')
      end
  | Symbol "{|" ->
      advance st;
      let rec fields acc =
        let f = name st in
        symbol st ":=";
        let acc = (f, term st) :: acc in
        if peek st = Symbol ";" then (advance st; fields acc) else List.rev acc in
      let fl = fields [] in
      symbol st "|}"; node (Record fl)
  | _ -> None

(* ---- Numbers ---- *)

let chars s = List.init (String.length s) (String.get s)

let small k =                              (* 0 <= k <= 9 *)
  let rec pos k = if k = 1 then XH else if k land 1 = 1 then XI (pos (k / 2)) else XO (pos (k / 2)) in
  if k = 0 then Z0 else Zpos (pos k)

let natural d =
  List.fold_left (fun z c -> add_digit z (small (Char.code c - Char.code '0'))) Z0 (chars d)

let positive line d =
  match natural d with Zpos p -> p | _ -> fail line "expected a positive number"

(* ---- Definitions ---- *)

type env = {
  idents : (string, ident) Hashtbl.t;
  functions : (string, function0) Hashtbl.t;
  variables : (string, type0 globvar) Hashtbl.t;
}

let bad t what = fail t.line "this is not %s as clightgen writes it" what

let find t what table s =
  match Hashtbl.find_opt table s with Some x -> x | None -> fail t.line "unknown %s %s" what s

let ident env t = match t.node with
  | Atom s -> find t "identifier" env.idents s
  | Num (d, "positive") -> positive t.line d
  | _ -> bad t "an identifier"

let z t = match t.node with
  | Num (d, "") -> natural d
  | Neg d -> z_opp (natural d)
  | _ -> bad t "a number"

let n t = match t.node with Num (d, "N") -> z_to_n (natural d) | _ -> bad t "a number"

let pos t = match t.node with Num (d, "positive") -> positive t.line d | _ -> bad t "a number"

let bool t = match t.node with
  | Atom "true" -> true | Atom "false" -> false | _ -> bad t "a boolean"

let text t = match t.node with Text s -> chars s | _ -> bad t "a string"

let list f t =
  let rec go acc t = match t.node with
    | Atom "nil" -> List.rev acc
    | Cons (a, tl) -> go (f a :: acc) tl
    | _ -> bad t "a list" in
  go [] t

let option f t = match t.node with
  | Atom "None" -> None
  | App ({ node = Atom "Some"; _ }, [a]) -> Some (f a)
  | _ -> bad t "an option"

let pair f g t = match t.node with
  | Tuple [a; b] -> let x = f a in (x, g b)
  | _ -> bad t "a pair"

(* The fields must be those listed, in this order. *)
let record t names = match t.node with
  | Record fl when List.map fst fl = names -> List.map snd fl
  | _ -> bad t "a record"

let head t = match t.node with
  | Atom s -> (s, [])
  | App ({ node = Atom s; _ }, al) -> (s, al)
  | _ -> ("", [])

let constant what table t =
  match t.node with
  | Atom s when List.mem_assoc s table -> List.assoc s table
  | _ -> bad t what

let int t = match head t with "Int.repr", [a] -> Int.repr (z a) | _ -> bad t "an integer"
let long t = match head t with "Int64.repr", [a] -> Int64.repr (z a) | _ -> bad t "an integer"
let ptrofs t = match head t with "Ptrofs.repr", [a] -> Ptrofs.repr (z a) | _ -> bad t "an offset"
let double t = match head t with "Float.of_bits", [a] -> Float.of_bits (long a) | _ -> bad t "a float"
let single t = match head t with "Float32.of_bits", [a] -> Float32.of_bits (int a) | _ -> bad t "a float"

(* Types *)

let attr t = match t.node with
  | Atom "noattr" -> noattr
  | _ -> (match record t ["attr_volatile"; "attr_alignas"] with
          | [v; a] -> let attr_volatile = bool v in { attr_volatile; attr_alignas = option n a }
          | _ -> assert false)

let callconv t = match t.node with
  | Atom "cc_default" -> cc_default
  | _ -> (match record t ["cc_vararg"; "cc_unproto"; "cc_structret"] with
          | [v; u; s] ->
              { cc_vararg = option z v; cc_unproto = bool u; cc_structret = bool s }
          | _ -> assert false)

let noattr_only t = if attr t <> noattr then bad t "a type"

let rec ty env t = match head t with
  | "tvoid", [] -> tvoid
  | "tschar", [] -> tschar
  | "tuchar", [] -> tuchar
  | "tshort", [] -> tshort
  | "tushort", [] -> tushort
  | "tint", [] -> tint
  | "tuint", [] -> tuint
  | "tbool", [] -> tbool
  | "tlong", [] -> tlong
  | "tulong", [] -> tulong
  | "tfloat", [] -> tfloat
  | "tdouble", [] -> tdouble
  | "tptr", [a] -> tptr (ty env a)
  | "tarray", [a; k] -> tarray (ty env a) (z k)
  | "tvolatile", [a] -> tvolatile (ty env a)
  | "talignas", [k; a] -> talignas (n k) (ty env a)
  | "tvolatile_alignas", [k; a] -> tvolatile_alignas (n k) (ty env a)
  | "Tfunction", [l; r; c] -> Tfunction (list (ty env) l, ty env r, callconv c)
  | "Tstruct", [i; a] -> noattr_only a; Tstruct (ident env i, noattr)
  | "Tunion", [i; a] -> noattr_only a; Tunion (ident env i, noattr)
  | _ -> bad t "a type"

let intsize = constant "a size" ["I8", I8; "I16", I16; "I32", I32; "IBool", IBool]
let signedness = constant "a signedness" ["Signed", Signed; "Unsigned", Unsigned]

let member env t = match head t with
  | "Member_plain", [i; a] -> Member_plain (ident env i, ty env a)
  | "Member_bitfield", [i; sz; sg; a; w; pad] ->
      Member_bitfield (ident env i, intsize sz, signedness sg, attr a, z w, bool pad)
  | _ -> bad t "a structure member"

let composite env t = match head t with
  | "Composite", [i; su; m; a] ->
      Composite (ident env i,
                 constant "a kind of structure" ["Struct", Struct; "Union", Union] su,
                 list (member env) m, attr a)
  | _ -> bad t "a structure"

(* External functions *)

let xtype = constant "a type"
  ["AST.Xbool", Xbool; "AST.Xint8signed", Xint8signed; "AST.Xint8unsigned", Xint8unsigned;
   "AST.Xint16signed", Xint16signed; "AST.Xint16unsigned", Xint16unsigned; "AST.Xint", Xint;
   "AST.Xfloat", Xfloat; "AST.Xlong", Xlong; "AST.Xsingle", Xsingle; "AST.Xptr", Xptr;
   "AST.Xany32", Xany32; "AST.Xany64", Xany64; "AST.Xvoid", Xvoid]

let typ = constant "a type"
  ["AST.Tint", Tint; "AST.Tfloat", Tfloat; "AST.Tlong", Tlong; "AST.Tsingle", Tsingle;
   "AST.Tany32", Tany32; "AST.Tany64", Tany64]

let chunk = constant "a memory access"
  ["Mbool", Mbool; "Mint8signed", Mint8signed; "Mint8unsigned", Mint8unsigned;
   "Mint16signed", Mint16signed; "Mint16unsigned", Mint16unsigned; "Mint32", Mint32;
   "Mint64", Mint64; "Mfloat32", Mfloat32; "Mfloat64", Mfloat64; "Many32", Many32;
   "Many64", Many64]

let signature t = match head t with
  | "mksignature", [a; r; c] ->
      { sig_args = list xtype a; sig_res = xtype r; sig_cc = callconv c }
  | _ -> bad t "a signature"

let external_function t = match head t with
  | "EF_external", [s; g] -> EF_external (text s, signature g)
  | "EF_builtin", [s; g] -> EF_builtin (text s, signature g)
  | "EF_runtime", [s; g] -> EF_runtime (text s, signature g)
  | "EF_vload", [c] -> EF_vload (chunk c)
  | "EF_vstore", [c] -> EF_vstore (chunk c)
  | "EF_malloc", [] -> EF_malloc
  | "EF_free", [] -> EF_free
  | "EF_memcpy", [a; b] -> EF_memcpy (z a, z b)
  | "EF_annot", [k; s; l] -> EF_annot (pos k, text s, list typ l)
  | "EF_annot_val", [k; s; a] -> EF_annot_val (pos k, text s, typ a)
  | "EF_debug", [k; s; l] -> EF_debug (pos k, pos s, list typ l)
  | "EF_inline_asm", [s; g; l] -> EF_inline_asm (text s, signature g, list text l)
  | _ -> bad t "an external function"

(* Expressions and statements *)

let unary = constant "an operator"
  ["Onotbool", Onotbool; "Onotint", Onotint; "Oneg", Oneg; "Oabsfloat", Oabsfloat]

let binary = constant "an operator"
  ["Oadd", Oadd; "Osub", Osub; "Omul", Omul; "Odiv", Odiv; "Omod", Omod; "Oand", Oand;
   "Oor", Oor; "Oxor", Oxor; "Oshl", Oshl; "Oshr", Oshr; "Oeq", Oeq; "One", One;
   "Olt", Olt; "Ogt", Ogt; "Ole", Ole; "Oge", Oge]

let rec expr env t =
  let e = expr env and ty = ty env in
  match head t with
  | "Evar", [i; a] -> Evar (ident env i, ty a)
  | "Etempvar", [i; a] -> Etempvar (ident env i, ty a)
  | "Ederef", [x; a] -> Ederef (e x, ty a)
  | "Efield", [x; f; a] -> Efield (e x, ident env f, ty a)
  | "Econst_int", [k; a] -> Econst_int (int k, ty a)
  | "Econst_long", [k; a] -> Econst_long (long k, ty a)
  | "Econst_float", [k; a] -> Econst_float (double k, ty a)
  | "Econst_single", [k; a] -> Econst_single (single k, ty a)
  | "Eunop", [op; x; a] -> Eunop (unary op, e x, ty a)
  | "Eaddrof", [x; a] -> Eaddrof (e x, ty a)
  | "Ebinop", [op; x; y; a] -> Ebinop (binary op, e x, e y, ty a)
  | "Ecast", [x; a] -> Ecast (e x, ty a)
  | "Esizeof", [x; a] -> Esizeof (ty x, ty a)
  | "Ealignof", [x; a] -> Ealignof (ty x, ty a)
  | _ -> bad t "an expression"

let rec stmt env t =
  let s = stmt env and e = expr env and i = ident env in
  match head t with
  | "Sskip", [] -> Sskip
  | "Sbreak", [] -> Sbreak
  | "Scontinue", [] -> Scontinue
  | "Sassign", [a; b] -> Sassign (e a, e b)
  | "Sset", [x; a] -> Sset (i x, e a)
  | "Scall", [o; f; al] -> Scall (option i o, e f, list e al)
  | "Sbuiltin", [o; f; tl; al] ->
      Sbuiltin (option i o, external_function f, list (ty env) tl, list e al)
  | "Ssequence", [a; b] -> let a = s a in Ssequence (a, s b)
  | "Sifthenelse", [c; a; b] -> Sifthenelse (e c, s a, s b)
  | "Swhile", [c; a] -> swhile (e c) (s a)
  | "Sloop", [a; b] -> Sloop (s a, s b)
  | "Sswitch", [a; l] -> Sswitch (e a, cases env l)
  | "Sreturn", [o] -> Sreturn (option e o)
  | "Slabel", [l; a] -> Slabel (i l, s a)
  | "Sgoto", [l] -> Sgoto (i l)
  | _ -> bad t "a statement"

and cases env t = match head t with
  | "LSnil", [] -> LSnil
  | "LScons", [l; s; r] -> LScons (option z l, stmt env s, cases env r)
  | _ -> bad t "a list of cases"

(* Functions and variables *)

let func env t =
  let vars = list (pair (ident env) (ty env)) in
  match record t ["fn_return"; "fn_callconv"; "fn_params"; "fn_vars"; "fn_temps"; "fn_body"] with
  | [r; c; p; v; tl; b] ->
      { fn_return = ty env r; fn_callconv = callconv c; fn_params = vars p; fn_vars = vars v;
        fn_temps = vars tl; fn_body = stmt env b }
  | _ -> assert false

let init_data env t = match head t with
  | "Init_int8", [a] -> Init_int8 (int a)
  | "Init_int16", [a] -> Init_int16 (int a)
  | "Init_int32", [a] -> Init_int32 (int a)
  | "Init_int64", [a] -> Init_int64 (long a)
  | "Init_float32", [a] -> Init_float32 (single a)
  | "Init_float64", [a] -> Init_float64 (double a)
  | "Init_space", [a] -> Init_space (z a)
  | "Init_addrof", [i; o] -> Init_addrof (ident env i, ptrofs o)
  | _ -> bad t "initial data"

let globvar env t =
  match record t ["gvar_info"; "gvar_init"; "gvar_readonly"; "gvar_volatile"] with
  | [i; d; r; v] ->
      { gvar_info = ty env i; gvar_init = list (init_data env) d;
        gvar_readonly = bool r; gvar_volatile = bool v }
  | _ -> assert false

let globdef env t = match head t with
  | "Gfun", [f] -> (match head f with
      | "Internal", [{ node = Atom s; _ }] -> Gfun (Internal (find t "function" env.functions s))
      | "External", [e; l; r; c] ->
          Gfun (External (external_function e, list (ty env) l, ty env r, callconv c))
      | _ -> bad t "a function")
  | "Gvar", [{ node = Atom s; _ }] -> Gvar (find t "variable" env.variables s)
  | _ -> bad t "a definition"

(* ---- Files ---- *)

type file = {
  types : composite_definition list;
  defs : (ident * (function0 fundef, type0) globdef) list;
  public : ident list;
  main : ident;
  names : string PTree.t;                  (* how to print identifiers *)
  lookup : string -> ident option;         (* the identifier for a C name *)
}

let prologue =
  "From Coq Require Import String List ZArith.\n\
   From compcert Require Import Coqlib Integers Floats AST Ctypes Cop Clight Clightdefs.\n\
   Import Clightdefs.ClightNotations.\n\
   Local Open Scope Z_scope.\n\
   Local Open Scope string_scope.\n\
   Local Open Scope clight_scope.\n\
   Module Info.\n"

(* CompCert 3.18 calls itself 3.17. *)
let versions = ["3.17"; "3.18"]

let expect_all st s =
  Array.iter (fun (t, _) -> if t <> Eof then expect st t) (tokens s)

(* Structure layouts, and so the meaning of the program, depend on the target. *)
let read_info st =
  let info = Hashtbl.create 11 in
  while peek st = Name "Definition" do
    advance st;
    let x = name st in
    symbol st ":=";
    Hashtbl.replace info x (term st);
    expect st End
  done;
  let l = line st in
  expect_all st "End Info. ";
  let need x ok what = match Hashtbl.find_opt info x with
    | Some t when ok t.node -> ()
    | _ -> fail l "%s" what in
  need "version" (function Text v -> List.mem v versions | _ -> false)
    "this is not from clightgen 3.17 or 3.18, the versions this tool knows";
  let target = "this was generated for another target: only x86, 64 bits, is supported" in
  need "arch" ((=) (Text "x86")) target;
  need "model" ((=) (Text "64")) target;
  need "bitsize" ((=) (Num ("64", ""))) target;
  need "big_endian" ((=) (Atom "false")) target

let strip s = if String.length s > 1 && s.[0] = '_' then String.sub s 1 (String.length s - 1) else s

let read (s : string) : file =
  let st = { toks = tokens s; pos = 0 } in
  (try expect_all st prologue
   with Error (l, _) -> fail l "this is not a file written by clightgen");
  read_info st;
  let env = { idents = Hashtbl.create 997; functions = Hashtbl.create 97;
              variables = Hashtbl.create 97 } in
  let names = ref PTree.empty and c_names = Hashtbl.create 997 in
  let seen = Hashtbl.create 997 in
  let start () =
    expect st (Name "Definition");
    let l = line st in
    let x = name st in
    if Hashtbl.mem seen x then fail l "%s is defined twice" x;
    Hashtbl.add seen x (); x in
  let finish () = expect st End in
  let body () = symbol st ":="; let t = term st in finish (); t in
  let rec definitions () =
    let x = start () in
    if peek st = Symbol ":=" then begin
      (* Definition f_main := {| ... |}. *)
      let t = body () in
      (match t.node with
       | Record (("fn_return", _) :: _) -> Hashtbl.add env.functions x (func env t)
       | Record (("gvar_info", _) :: _) -> Hashtbl.add env.variables x (globvar env t)
       | _ -> bad t "a definition");
      definitions ()
    end else begin
      symbol st ":";
      if peek st = Name "ident" then begin
        advance st;
        let t = body () in
        let (c_name, id) = match t.node with
          | Quoted s -> (s, ident_of_string (chars s))
          | Num (d, "positive") -> (strip x, positive t.line d)
          | _ -> bad t "an identifier" in
        Hashtbl.add env.idents x id;
        names := PTree.set id c_name !names;
        Hashtbl.replace c_names c_name id;
        definitions ()
      end else x
    end in
  let expect_name x y = if x <> y then fail (line st) "expected the definition of %s, found %s" y x in
  expect_name (definitions ()) "composites";
  expect_all st "list composite_definition";
  let types = list (composite env) (body ()) in
  expect_name (start ()) "global_definitions";
  expect_all st ": list (ident * globdef fundef type)";
  let defs = list (pair (ident env) (globdef env)) (body ()) in
  expect_name (start ()) "public_idents";
  expect_all st ": list ident";
  let public = list (ident env) (body ()) in
  expect_name (start ()) "prog";
  expect_all st ": Clight.program";
  let t = body () in
  expect st Eof;
  let main = match head t with
    | "mkprogram", [{ node = Atom "composites"; _ }; { node = Atom "global_definitions"; _ };
                    { node = Atom "public_idents"; _ }; m; { node = Atom "Logic.I"; _ }] ->
        ident env m
    | _ -> bad t "a program" in
  let lookup = Hashtbl.find_opt c_names in
  { types; defs; public; main; names = !names; lookup }
