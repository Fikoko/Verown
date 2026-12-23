(* Prints what was read as Rocq definitions, so that Rocq can compare them with the
   original file. Used by tests/cli/run.sh. *)

open Core

let sp = Printf.sprintf
let pos p = Show.positive p ^ "%positive"
let z k = "(" ^ Show.z k ^ ")%Z"
let n = function N0 -> "0%N" | Npos p -> Show.positive p ^ "%N"
let bool b = if b then "true" else "false"
let list f l = "[" ^ String.concat "; " (List.map f l) ^ "]"
let option f = function None -> "None" | Some x -> "(Some " ^ f x ^ ")"
let int k = sp "(Int.repr %s)" (z (Int.signed k))
let long k = sp "(Int64.repr %s)" (z (Int64.signed k))
let double k = sp "(Float.of_bits %s)" (long (Float.to_bits k))
let single k = sp "(Float32.of_bits %s)" (int (Float32.to_bits k))

let text l =
  let b = Buffer.create 16 in
  List.iter (fun c -> if c = '"' then Buffer.add_string b "\"\"" else Buffer.add_char b c) l;
  "\"" ^ Buffer.contents b ^ "\"%string"

let attr a = sp "(mk_attr %s %s)" (bool a.attr_volatile) (option n a.attr_alignas)
let signedness = function Signed -> "Signed" | Unsigned -> "Unsigned"
let intsize = function I8 -> "I8" | I16 -> "I16" | I32 -> "I32" | IBool -> "IBool"
let callconv c =
  sp "(mkcallconv %s %s %s)" (option z c.cc_vararg) (bool c.cc_unproto) (bool c.cc_structret)

let rec ty = function
  | Tvoid -> "Ctypes.Tvoid"
  | Tint0 (sz, sg, a) -> sp "(Ctypes.Tint %s %s %s)" (intsize sz) (signedness sg) (attr a)
  | Tlong0 (sg, a) -> sp "(Ctypes.Tlong %s %s)" (signedness sg) (attr a)
  | Tfloat0 (F32, a) -> sp "(Ctypes.Tfloat F32 %s)" (attr a)
  | Tfloat0 (F64, a) -> sp "(Ctypes.Tfloat F64 %s)" (attr a)
  | Tpointer (t, a) -> sp "(Tpointer %s %s)" (ty t) (attr a)
  | Tarray (t, k, a) -> sp "(Tarray %s %s %s)" (ty t) (z k) (attr a)
  | Tfunction (l, r, c) -> sp "(Tfunction %s %s %s)" (list ty l) (ty r) (callconv c)
  | Tstruct (i, a) -> sp "(Tstruct %s %s)" (pos i) (attr a)
  | Tunion (i, a) -> sp "(Tunion %s %s)" (pos i) (attr a)

let member = function
  | Member_plain (i, t) -> sp "(Member_plain %s %s)" (pos i) (ty t)
  | Member_bitfield (i, sz, sg, a, w, p) ->
      sp "(Member_bitfield %s %s %s %s %s %s)" (pos i) (intsize sz) (signedness sg) (attr a)
        (z w) (bool p)

let composite (Composite (i, su, m, a)) =
  sp "Composite %s %s %s %s" (pos i) (match su with Struct -> "Struct" | Union -> "Union")
    (list member m) (attr a)

let xtype = function
  | Xbool -> "Xbool" | Xint8signed -> "Xint8signed" | Xint8unsigned -> "Xint8unsigned"
  | Xint16signed -> "Xint16signed" | Xint16unsigned -> "Xint16unsigned" | Xint -> "Xint"
  | Xfloat -> "Xfloat" | Xlong -> "Xlong" | Xsingle -> "Xsingle" | Xptr -> "Xptr"
  | Xany32 -> "Xany32" | Xany64 -> "Xany64" | Xvoid -> "Xvoid"

let typ = function
  | Tint -> "AST.Tint" | Tfloat -> "AST.Tfloat" | Tlong -> "AST.Tlong"
  | Tsingle -> "AST.Tsingle" | Tany32 -> "AST.Tany32" | Tany64 -> "AST.Tany64"

let chunk = function
  | Mbool -> "Mbool" | Mint8signed -> "Mint8signed" | Mint8unsigned -> "Mint8unsigned"
  | Mint16signed -> "Mint16signed" | Mint16unsigned -> "Mint16unsigned" | Mint32 -> "Mint32"
  | Mint64 -> "Mint64" | Mfloat32 -> "Mfloat32" | Mfloat64 -> "Mfloat64"
  | Many32 -> "Many32" | Many64 -> "Many64"

let signature s =
  sp "(mksignature %s %s %s)" (list xtype s.sig_args) (xtype s.sig_res) (callconv s.sig_cc)

let ext = function
  | EF_external (s, g) -> sp "(EF_external %s %s)" (text s) (signature g)
  | EF_builtin (s, g) -> sp "(EF_builtin %s %s)" (text s) (signature g)
  | EF_runtime (s, g) -> sp "(EF_runtime %s %s)" (text s) (signature g)
  | EF_vload c -> sp "(EF_vload %s)" (chunk c)
  | EF_vstore c -> sp "(EF_vstore %s)" (chunk c)
  | EF_malloc -> "EF_malloc"
  | EF_free -> "EF_free"
  | EF_memcpy (a, b) -> sp "(EF_memcpy %s %s)" (z a) (z b)
  | EF_annot (k, s, l) -> sp "(EF_annot %s %s %s)" (pos k) (text s) (list typ l)
  | EF_annot_val (k, s, t) -> sp "(EF_annot_val %s %s %s)" (pos k) (text s) (typ t)
  | EF_inline_asm (s, g, l) -> sp "(EF_inline_asm %s %s %s)" (text s) (signature g) (list text l)
  | EF_debug (k, s, l) -> sp "(EF_debug %s %s %s)" (pos k) (pos s) (list typ l)

let unary = function
  | Onotbool -> "Onotbool" | Onotint -> "Onotint" | Oneg -> "Oneg" | Oabsfloat -> "Oabsfloat"

let binary = function
  | Oadd -> "Oadd" | Osub -> "Osub" | Omul -> "Omul" | Odiv -> "Odiv" | Omod -> "Omod"
  | Oand -> "Oand" | Oor -> "Oor" | Oxor -> "Oxor" | Oshl -> "Oshl" | Oshr -> "Oshr"
  | Oeq -> "Oeq" | One -> "Cop.One" | Olt -> "Olt" | Ogt -> "Ogt" | Ole -> "Ole" | Oge -> "Oge"

let rec expr = function
  | Econst_int (k, t) -> sp "(Econst_int %s %s)" (int k) (ty t)
  | Econst_float (k, t) -> sp "(Econst_float %s %s)" (double k) (ty t)
  | Econst_single (k, t) -> sp "(Econst_single %s %s)" (single k) (ty t)
  | Econst_long (k, t) -> sp "(Econst_long %s %s)" (long k) (ty t)
  | Evar (i, t) -> sp "(Evar %s %s)" (pos i) (ty t)
  | Etempvar (i, t) -> sp "(Etempvar %s %s)" (pos i) (ty t)
  | Ederef (a, t) -> sp "(Ederef %s %s)" (expr a) (ty t)
  | Eaddrof (a, t) -> sp "(Eaddrof %s %s)" (expr a) (ty t)
  | Eunop (o, a, t) -> sp "(Eunop %s %s %s)" (unary o) (expr a) (ty t)
  | Ebinop (o, a, b, t) -> sp "(Ebinop %s %s %s %s)" (binary o) (expr a) (expr b) (ty t)
  | Ecast (a, t) -> sp "(Ecast %s %s)" (expr a) (ty t)
  | Efield (a, f, t) -> sp "(Efield %s %s %s)" (expr a) (pos f) (ty t)
  | Esizeof (a, t) -> sp "(Esizeof %s %s)" (ty a) (ty t)
  | Ealignof (a, t) -> sp "(Ealignof %s %s)" (ty a) (ty t)

let rec stmt = function
  | Sskip -> "Sskip"
  | Sassign (a, b) -> sp "(Sassign %s %s)" (expr a) (expr b)
  | Sset (i, a) -> sp "(Sset %s %s)" (pos i) (expr a)
  | Scall (o, f, l) -> sp "(Scall %s %s %s)" (option pos o) (expr f) (list expr l)
  | Sbuiltin (o, f, tl, l) ->
      sp "(Sbuiltin %s %s %s %s)" (option pos o) (ext f) (list ty tl) (list expr l)
  | Ssequence (a, b) -> sp "(Ssequence %s\n %s)" (stmt a) (stmt b)
  | Sifthenelse (c, a, b) -> sp "(Sifthenelse %s\n %s\n %s)" (expr c) (stmt a) (stmt b)
  | Sloop (a, b) -> sp "(Sloop %s\n %s)" (stmt a) (stmt b)
  | Sbreak -> "Sbreak"
  | Scontinue -> "Scontinue"
  | Sreturn o -> sp "(Sreturn %s)" (option expr o)
  | Sswitch (a, l) -> sp "(Sswitch %s %s)" (expr a) (cases l)
  | Slabel (l, s) -> sp "(Slabel %s %s)" (pos l) (stmt s)
  | Sgoto l -> sp "(Sgoto %s)" (pos l)

and cases = function
  | LSnil -> "LSnil"
  | LScons (l, s, r) -> sp "(LScons %s %s\n %s)" (option z l) (stmt s) (cases r)

let var (i, t) = sp "(%s, %s)" (pos i) (ty t)

let func f =
  sp "(mkfunction %s %s %s %s %s\n %s)" (ty f.fn_return) (callconv f.fn_callconv)
    (list var f.fn_params) (list var f.fn_vars) (list var f.fn_temps) (stmt f.fn_body)

let init = function
  | Init_int8 k -> "Init_int8 " ^ int k
  | Init_int16 k -> "Init_int16 " ^ int k
  | Init_int32 k -> "Init_int32 " ^ int k
  | Init_int64 k -> "Init_int64 " ^ long k
  | Init_float32 k -> "Init_float32 " ^ single k
  | Init_float64 k -> "Init_float64 " ^ double k
  | Init_space k -> "Init_space " ^ z k
  | Init_addrof (i, o) -> sp "Init_addrof %s (Ptrofs.repr %s)" (pos i) (z (Ptrofs.signed o))

let globdef = function
  | Gfun (Internal f) -> sp "Gfun (Internal %s)" (func f)
  | Gfun (External (e, l, r, c)) ->
      sp "Gfun (External %s %s %s %s)" (ext e) (list ty l) (ty r) (callconv c)
  | Gvar v ->
      sp "Gvar (mkglobvar %s %s %s %s)" (ty v.gvar_info) (list init v.gvar_init)
        (bool v.gvar_readonly) (bool v.gvar_volatile)

let print (f : Clight_file.file) =
  print_string
    "From Stdlib Require Import String List ZArith.\n\
     From compcert Require Import Coqlib Integers Floats AST Ctypes Cop Clight.\n\
     Import ListNotations.\n\n";
  Printf.printf "Definition types : list composite_definition :=\n %s.\n\n" (list composite f.types);
  Printf.printf "Definition defs : list (ident * globdef fundef type) := [\n%s].\n\n"
    (String.concat ";\n" (List.map (fun (i, d) -> sp "(%s, %s)" (pos i) (globdef d)) f.defs));
  Printf.printf "Definition public : list ident := %s.\n\n" (list pos f.public);
  Printf.printf "Definition main : ident := %s.\n" (pos f.main)
