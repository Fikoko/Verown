From Coq Require Import String List ZArith.
From compcert Require Import Coqlib Integers Floats AST Ctypes Cop Clight Clightdefs.
Import Clightdefs.ClightNotations.
Local Open Scope Z_scope.
Local Open Scope string_scope.
Local Open Scope clight_scope.

Module Info.
  Definition version := "3.17".
  Definition build_number := "".
  Definition build_tag := "".
  Definition build_branch := "".
  Definition arch := "x86".
  Definition model := "64".
  Definition abi := "standard".
  Definition bitsize := 64.
  Definition big_endian := false.
  Definition source_file := "containers.c".
  Definition normalized := false.
End Info.

Definition __214 : ident := $"_214".
Definition __216 : ident := $"_216".
Definition ___builtin_ais_annot : ident := $"__builtin_ais_annot".
Definition ___builtin_annot : ident := $"__builtin_annot".
Definition ___builtin_annot_intval : ident := $"__builtin_annot_intval".
Definition ___builtin_bswap : ident := $"__builtin_bswap".
Definition ___builtin_bswap16 : ident := $"__builtin_bswap16".
Definition ___builtin_bswap32 : ident := $"__builtin_bswap32".
Definition ___builtin_bswap64 : ident := $"__builtin_bswap64".
Definition ___builtin_clz : ident := $"__builtin_clz".
Definition ___builtin_clzl : ident := $"__builtin_clzl".
Definition ___builtin_clzll : ident := $"__builtin_clzll".
Definition ___builtin_ctz : ident := $"__builtin_ctz".
Definition ___builtin_ctzl : ident := $"__builtin_ctzl".
Definition ___builtin_ctzll : ident := $"__builtin_ctzll".
Definition ___builtin_debug : ident := $"__builtin_debug".
Definition ___builtin_expect : ident := $"__builtin_expect".
Definition ___builtin_fabs : ident := $"__builtin_fabs".
Definition ___builtin_fabsf : ident := $"__builtin_fabsf".
Definition ___builtin_fmadd : ident := $"__builtin_fmadd".
Definition ___builtin_fmax : ident := $"__builtin_fmax".
Definition ___builtin_fmin : ident := $"__builtin_fmin".
Definition ___builtin_fmsub : ident := $"__builtin_fmsub".
Definition ___builtin_fnmadd : ident := $"__builtin_fnmadd".
Definition ___builtin_fnmsub : ident := $"__builtin_fnmsub".
Definition ___builtin_fsqrt : ident := $"__builtin_fsqrt".
Definition ___builtin_membar : ident := $"__builtin_membar".
Definition ___builtin_memcpy_aligned : ident := $"__builtin_memcpy_aligned".
Definition ___builtin_read16_reversed : ident := $"__builtin_read16_reversed".
Definition ___builtin_read32_reversed : ident := $"__builtin_read32_reversed".
Definition ___builtin_sel : ident := $"__builtin_sel".
Definition ___builtin_sqrt : ident := $"__builtin_sqrt".
Definition ___builtin_unreachable : ident := $"__builtin_unreachable".
Definition ___builtin_va_arg : ident := $"__builtin_va_arg".
Definition ___builtin_va_copy : ident := $"__builtin_va_copy".
Definition ___builtin_va_end : ident := $"__builtin_va_end".
Definition ___builtin_va_start : ident := $"__builtin_va_start".
Definition ___builtin_write16_reversed : ident := $"__builtin_write16_reversed".
Definition ___builtin_write32_reversed : ident := $"__builtin_write32_reversed".
Definition ___compcert_i64_dtos : ident := $"__compcert_i64_dtos".
Definition ___compcert_i64_dtou : ident := $"__compcert_i64_dtou".
Definition ___compcert_i64_sar : ident := $"__compcert_i64_sar".
Definition ___compcert_i64_sdiv : ident := $"__compcert_i64_sdiv".
Definition ___compcert_i64_shl : ident := $"__compcert_i64_shl".
Definition ___compcert_i64_shr : ident := $"__compcert_i64_shr".
Definition ___compcert_i64_smod : ident := $"__compcert_i64_smod".
Definition ___compcert_i64_smulh : ident := $"__compcert_i64_smulh".
Definition ___compcert_i64_stod : ident := $"__compcert_i64_stod".
Definition ___compcert_i64_stof : ident := $"__compcert_i64_stof".
Definition ___compcert_i64_udiv : ident := $"__compcert_i64_udiv".
Definition ___compcert_i64_umod : ident := $"__compcert_i64_umod".
Definition ___compcert_i64_umulh : ident := $"__compcert_i64_umulh".
Definition ___compcert_i64_utod : ident := $"__compcert_i64_utod".
Definition ___compcert_i64_utof : ident := $"__compcert_i64_utof".
Definition ___compcert_va_composite : ident := $"__compcert_va_composite".
Definition ___compcert_va_float64 : ident := $"__compcert_va_float64".
Definition ___compcert_va_int32 : ident := $"__compcert_va_int32".
Definition ___compcert_va_int64 : ident := $"__compcert_va_int64".
Definition __res : ident := $"_res".
Definition __res__1 : ident := $"_res__1".
Definition _a : ident := $"a".
Definition _add : ident := $"add".
Definition _b : ident := $"b".
Definition _bad_free_forgets : ident := $"bad_free_forgets".
Definition _bad_free_loop : ident := $"bad_free_loop".
Definition _bad_free_next : ident := $"bad_free_next".
Definition _bad_free_padded : ident := $"bad_free_padded".
Definition _bad_free_reads : ident := $"bad_free_reads".
Definition _bad_free_sometimes : ident := $"bad_free_sometimes".
Definition _bad_get_frees : ident := $"bad_get_frees".
Definition _bad_get_keeps : ident := $"bad_get_keeps".
Definition _cap : ident := $"cap".
Definition _free : ident := $"free".
Definition _i : ident := $"i".
Definition _items : ident := $"items".
Definition _kept : ident := $"kept".
Definition _len : ident := $"len".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _next : ident := $"next".
Definition _out : ident := $"out".
Definition _p : ident := $"p".
Definition _sum : ident := $"sum".
Definition _trace : ident := $"trace".
Definition _v : ident := $"v".
Definition _vec_at : ident := $"vec_at".
Definition _vec_empty : ident := $"vec_empty".
Definition _vec_fill : ident := $"vec_fill".
Definition _vec_four : ident := $"vec_four".
Definition _vec_free : ident := $"vec_free".
Definition _vec_get : ident := $"vec_get".
Definition _vec_push : ident := $"vec_push".
Definition _vec_reset : ident := $"vec_reset".
Definition _x : ident := $"x".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.

Definition v_kept := {|
  gvar_info := (tptr tint);
  gvar_init := (Init_space 8 :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition f_trace := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
Sskip
|}.

Definition f_add := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_a, tlong) :: (_b, tlong) :: (_sum, (tptr tlong)) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Ederef (Etempvar _sum (tptr tlong)) tlong)
    (Ebinop Oadd (Etempvar _a tlong) (Etempvar _b tlong) tlong))
  (Ssequence
    (Sifthenelse (Ebinop Ole (Etempvar _a tlong)
                   (Econst_int (Int.repr 1000) tint) tint)
      (Sset _t'1
        (Ecast
          (Ebinop Ole (Etempvar _b tlong) (Econst_int (Int.repr 1000) tint)
            tint) tbool))
      (Sset _t'1 (Econst_int (Int.repr 0) tint)))
    (Sreturn (Some (Etempvar _t'1 tint)))))
|}.

Definition f_vec_empty := {|
  fn_return := tvoid;
  fn_callconv := {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|};
  fn_params := ((__res, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := ((_v, (Tstruct __214 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _v (Tstruct __214 noattr)) _items (tptr tint))
    (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Sassign (Efield (Evar _v (Tstruct __214 noattr)) _len tlong)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sassign (Efield (Evar _v (Tstruct __214 noattr)) _cap tlong)
        (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Scall None
          (Evar _trace (Tfunction ((tptr (Tstruct __214 noattr)) :: nil)
                         tvoid cc_default))
          ((Eaddrof (Evar _v (Tstruct __214 noattr))
             (tptr (Tstruct __214 noattr))) :: nil))
        (Ssequence
          (Sassign
            (Ederef (Etempvar __res (tptr (Tstruct __214 noattr)))
              (Tstruct __214 noattr)) (Evar _v (Tstruct __214 noattr)))
          (Sreturn None))))))
|}.

Definition f_vec_four := {|
  fn_return := tvoid;
  fn_callconv := {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|};
  fn_params := ((__res, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := ((_v, (Tstruct __214 noattr)) ::
              (__res__1, (Tstruct __214 noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Ebinop Omul (Econst_int (Int.repr 4) tint) (Esizeof tint tulong)
         tulong) :: nil))
    (Sassign (Efield (Evar _v (Tstruct __214 noattr)) _items (tptr tint))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool
                   (Efield (Evar _v (Tstruct __214 noattr)) _items
                     (tptr tint)) tint)
      (Ssequence
        (Ssequence
          (Scall None
            (Evar _vec_empty (Tfunction
                               ((tptr (Tstruct __214 noattr)) :: nil) tvoid
                               {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
            ((Eaddrof (Evar __res__1 (Tstruct __214 noattr))
               (tptr (Tstruct __214 noattr))) :: nil))
          (Sassign
            (Ederef (Etempvar __res (tptr (Tstruct __214 noattr)))
              (Tstruct __214 noattr)) (Evar __res__1 (Tstruct __214 noattr))))
        (Sreturn None))
      Sskip)
    (Ssequence
      (Sassign (Efield (Evar _v (Tstruct __214 noattr)) _len tlong)
        (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Sassign (Efield (Evar _v (Tstruct __214 noattr)) _cap tlong)
          (Econst_int (Int.repr 4) tint))
        (Ssequence
          (Sassign
            (Ederef (Etempvar __res (tptr (Tstruct __214 noattr)))
              (Tstruct __214 noattr)) (Evar _v (Tstruct __214 noattr)))
          (Sreturn None))))))
|}.

Definition f_vec_at := {|
  fn_return := (tptr tint);
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: (_i, tlong) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'2, (tptr tvoid)) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Sifthenelse (Etempvar _v (tptr (Tstruct __214 noattr)))
      (Sset _t'1
        (Ecast
          (Ebinop Olt (Etempvar _i tlong)
            (Efield
              (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                (Tstruct __214 noattr)) _len tlong) tint) tbool))
      (Sset _t'1 (Econst_int (Int.repr 0) tint)))
    (Sifthenelse (Etempvar _t'1 tint)
      (Sset _t'2
        (Ecast
          (Ebinop Oadd
            (Efield
              (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                (Tstruct __214 noattr)) _items (tptr tint))
            (Etempvar _i tlong) (tptr tint)) (tptr tvoid)))
      (Sset _t'2
        (Ecast (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
          (tptr tvoid)))))
  (Sreturn (Some (Etempvar _t'2 (tptr tvoid)))))
|}.

Definition f_vec_get := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: (_i, tlong) ::
                (_out, (tptr tint)) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _v (tptr (Tstruct __214 noattr)))
                   tint)
      (Sset _t'1 (Econst_int (Int.repr 1) tint))
      (Sset _t'1
        (Ecast
          (Ebinop Oge (Etempvar _i tlong)
            (Efield
              (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                (Tstruct __214 noattr)) _len tlong) tint) tbool)))
    (Sifthenelse (Etempvar _t'1 tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip))
  (Ssequence
    (Sassign (Ederef (Etempvar _out (tptr tint)) tint)
      (Ederef
        (Ebinop Oadd
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
              (Tstruct __214 noattr)) _items (tptr tint)) (Etempvar _i tlong)
          (tptr tint)) tint))
    (Sreturn (Some (Econst_int (Int.repr 1) tint)))))
|}.

Definition f_vec_push := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: (_x, tint) :: nil);
  fn_vars := ((_next, tlong) :: nil);
  fn_temps := ((_t'3, tint) :: (_t'2, tint) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Ssequence
      (Sifthenelse (Eunop Onotbool
                     (Etempvar _v (tptr (Tstruct __214 noattr))) tint)
        (Sset _t'1 (Econst_int (Int.repr 1) tint))
        (Ssequence
          (Scall (Some _t'2)
            (Evar _add (Tfunction (tlong :: tlong :: (tptr tlong) :: nil)
                         tint cc_default))
            ((Efield
               (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                 (Tstruct __214 noattr)) _len tlong) ::
             (Econst_int (Int.repr 1) tint) ::
             (Eaddrof (Evar _next tlong) (tptr tlong)) :: nil))
          (Sset _t'1
            (Ecast (Eunop Onotbool (Etempvar _t'2 tint) tint) tbool))))
      (Sifthenelse (Etempvar _t'1 tint)
        (Sset _t'3 (Econst_int (Int.repr 1) tint))
        (Sset _t'3
          (Ecast
            (Ebinop Ogt (Evar _next tlong)
              (Efield
                (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                  (Tstruct __214 noattr)) _cap tlong) tint) tbool))))
    (Sifthenelse (Etempvar _t'3 tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip))
  (Ssequence
    (Sassign
      (Ederef
        (Ebinop Oadd
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
              (Tstruct __214 noattr)) _items (tptr tint))
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
              (Tstruct __214 noattr)) _len tlong) (tptr tint)) tint)
      (Etempvar _x tint))
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
            (Tstruct __214 noattr)) _len tlong)
        (Ebinop Oadd
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
              (Tstruct __214 noattr)) _len tlong)
          (Econst_int (Int.repr 1) tint) tlong))
      (Sreturn (Some (Econst_int (Int.repr 1) tint))))))
|}.

Definition f_vec_fill := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: (_x, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_i, tlong) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Eunop Onotbool (Etempvar _v (tptr (Tstruct __214 noattr)))
                 tint)
    (Sreturn None)
    Sskip)
  (Ssequence
    (Sset _i (Ecast (Econst_int (Int.repr 0) tint) tlong))
    (Sloop
      (Ssequence
        (Sifthenelse (Ebinop Olt (Etempvar _i tlong)
                       (Efield
                         (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                           (Tstruct __214 noattr)) _len tlong) tint)
          Sskip
          Sbreak)
        (Sassign
          (Ederef
            (Ebinop Oadd
              (Efield
                (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                  (Tstruct __214 noattr)) _items (tptr tint))
              (Etempvar _i tlong) (tptr tint)) tint) (Etempvar _x tint)))
      (Sset _i
        (Ebinop Oadd (Etempvar _i tlong) (Econst_int (Int.repr 1) tint)
          tlong)))))
|}.

Definition f_vec_free := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sifthenelse (Eunop Onotbool (Etempvar _v (tptr (Tstruct __214 noattr)))
                 tint)
    (Sreturn None)
    Sskip)
  (Ssequence
    (Sifthenelse (Efield
                   (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                     (Tstruct __214 noattr)) _items (tptr tint))
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield
           (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
             (Tstruct __214 noattr)) _items (tptr tint)) :: nil))
      Sskip)
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
            (Tstruct __214 noattr)) _items (tptr tint))
        (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
              (Tstruct __214 noattr)) _len tlong)
          (Econst_int (Int.repr 0) tint))
        (Ssequence
          (Sassign
            (Efield
              (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                (Tstruct __214 noattr)) _cap tlong)
            (Econst_int (Int.repr 0) tint))
          (Scall None
            (Evar _trace (Tfunction ((tptr (Tstruct __214 noattr)) :: nil)
                           tvoid cc_default))
            ((Etempvar _v (tptr (Tstruct __214 noattr))) :: nil)))))))
|}.

Definition f_vec_reset := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := ((__res, (Tstruct __214 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Sifthenelse (Etempvar _v (tptr (Tstruct __214 noattr)))
  (Ssequence
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield
         (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
           (Tstruct __214 noattr)) _items (tptr tint)) :: nil))
    (Ssequence
      (Scall None
        (Evar _vec_empty (Tfunction ((tptr (Tstruct __214 noattr)) :: nil)
                           tvoid
                           {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
        ((Eaddrof (Evar __res (Tstruct __214 noattr))
           (tptr (Tstruct __214 noattr))) :: nil))
      (Sassign
        (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
          (Tstruct __214 noattr)) (Evar __res (Tstruct __214 noattr)))))
  Sskip)
|}.

Definition f_bad_free_forgets := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sifthenelse (Eunop Onotbool (Etempvar _v (tptr (Tstruct __214 noattr)))
                 tint)
    (Sreturn None)
    Sskip)
  (Ssequence
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield
         (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
           (Tstruct __214 noattr)) _items (tptr tint)) :: nil))
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
            (Tstruct __214 noattr)) _len tlong)
        (Econst_int (Int.repr 0) tint))
      (Sassign
        (Efield
          (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
            (Tstruct __214 noattr)) _cap tlong)
        (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_bad_free_sometimes := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sifthenelse (Eunop Onotbool (Etempvar _v (tptr (Tstruct __214 noattr)))
                 tint)
    (Sreturn None)
    Sskip)
  (Ssequence
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield
         (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
           (Tstruct __214 noattr)) _items (tptr tint)) :: nil))
    (Ssequence
      (Sifthenelse (Ebinop Ogt
                     (Efield
                       (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                         (Tstruct __214 noattr)) _len tlong)
                     (Econst_int (Int.repr 0) tint) tint)
        (Sassign
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
              (Tstruct __214 noattr)) _items (tptr tint))
          (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
        Sskip)
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
              (Tstruct __214 noattr)) _len tlong)
          (Econst_int (Int.repr 0) tint))
        (Sassign
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
              (Tstruct __214 noattr)) _cap tlong)
          (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_bad_free_loop := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_i, tint) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Eunop Onotbool (Etempvar _v (tptr (Tstruct __214 noattr)))
                 tint)
    (Sreturn None)
    Sskip)
  (Ssequence
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield
         (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
           (Tstruct __214 noattr)) _items (tptr tint)) :: nil))
    (Ssequence
      (Sset _i (Econst_int (Int.repr 0) tint))
      (Sloop
        (Ssequence
          (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                         (Econst_int (Int.repr 2) tint) tint)
            Sskip
            Sbreak)
          (Ssequence
            (Sifthenelse (Ebinop Oeq (Etempvar _i tint)
                           (Econst_int (Int.repr 0) tint) tint)
              Sbreak
              Sskip)
            (Ssequence
              (Sassign
                (Efield
                  (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                    (Tstruct __214 noattr)) _items (tptr tint))
                (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
              (Ssequence
                (Sassign
                  (Efield
                    (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                      (Tstruct __214 noattr)) _len tlong)
                  (Econst_int (Int.repr 0) tint))
                (Sassign
                  (Efield
                    (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                      (Tstruct __214 noattr)) _cap tlong)
                  (Econst_int (Int.repr 0) tint))))))
        (Sset _i
          (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
            tint))))))
|}.

Definition f_bad_free_next := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Efield
       (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
         (Tstruct __214 noattr)) _items (tptr tint)) :: nil))
  (Ssequence
    (Sset _v (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
    (Ssequence
      (Sifthenelse (Eunop Onotbool
                     (Etempvar _v (tptr (Tstruct __214 noattr))) tint)
        (Sreturn None)
        Sskip)
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
              (Tstruct __214 noattr)) _items (tptr tint))
          (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
        (Ssequence
          (Sassign
            (Efield
              (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                (Tstruct __214 noattr)) _len tlong)
            (Econst_int (Int.repr 0) tint))
          (Sassign
            (Efield
              (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                (Tstruct __214 noattr)) _cap tlong)
            (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_bad_free_padded := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __216 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sifthenelse (Eunop Onotbool (Etempvar _v (tptr (Tstruct __216 noattr)))
                 tint)
    (Sreturn None)
    Sskip)
  (Ssequence
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield
         (Ederef (Etempvar _v (tptr (Tstruct __216 noattr)))
           (Tstruct __216 noattr)) _items (tptr tint)) :: nil))
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _v (tptr (Tstruct __216 noattr)))
            (Tstruct __216 noattr)) _items (tptr tint))
        (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
      (Sassign
        (Efield
          (Ederef (Etempvar _v (tptr (Tstruct __216 noattr)))
            (Tstruct __216 noattr)) _len tint)
        (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_bad_get_keeps := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Evar _kept (tptr tint))
    (Efield
      (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
        (Tstruct __214 noattr)) _items (tptr tint)))
  (Sreturn (Some (Ederef
                   (Ebinop Oadd
                     (Efield
                       (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                         (Tstruct __214 noattr)) _items (tptr tint))
                     (Econst_int (Int.repr 0) tint) (tptr tint)) tint))))
|}.

Definition f_bad_get_frees := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_x, tint) :: nil);
  fn_body :=
(Ssequence
  (Sset _x
    (Ederef
      (Ebinop Oadd
        (Efield
          (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
            (Tstruct __214 noattr)) _items (tptr tint))
        (Econst_int (Int.repr 0) tint) (tptr tint)) tint))
  (Ssequence
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield
         (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
           (Tstruct __214 noattr)) _items (tptr tint)) :: nil))
    (Sreturn (Some (Etempvar _x tint)))))
|}.

Definition f_bad_free_reads := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tint)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Eunop Onotbool (Etempvar _v (tptr (Tstruct __214 noattr)))
                 tint)
    (Sreturn None)
    Sskip)
  (Ssequence
    (Sset _p
      (Efield
        (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
          (Tstruct __214 noattr)) _items (tptr tint)))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tint)) :: nil))
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
              (Tstruct __214 noattr)) _len tlong)
          (Ederef (Etempvar _p (tptr tint)) tint))
        (Ssequence
          (Sassign
            (Efield
              (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                (Tstruct __214 noattr)) _items (tptr tint))
            (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
          (Sassign
            (Efield
              (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                (Tstruct __214 noattr)) _cap tlong)
            (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_main := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __214 noattr)) :: (_x, tint) ::
              (__res, (Tstruct __214 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Ssequence
      (Scall None
        (Evar _vec_four (Tfunction ((tptr (Tstruct __214 noattr)) :: nil)
                          tvoid
                          {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
        ((Eaddrof (Evar __res (Tstruct __214 noattr))
           (tptr (Tstruct __214 noattr))) :: nil))
      (Sassign (Evar _v (Tstruct __214 noattr))
        (Evar __res (Tstruct __214 noattr))))
    (Ssequence
      (Sassign (Evar _x tint) (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Scall None
          (Evar _vec_push (Tfunction
                            ((tptr (Tstruct __214 noattr)) :: tint :: nil)
                            tint cc_default))
          ((Eaddrof (Evar _v (Tstruct __214 noattr))
             (tptr (Tstruct __214 noattr))) ::
           (Econst_int (Int.repr 5) tint) :: nil))
        (Ssequence
          (Scall None
            (Evar _vec_fill (Tfunction
                              ((tptr (Tstruct __214 noattr)) :: tint :: nil)
                              tvoid cc_default))
            ((Eaddrof (Evar _v (Tstruct __214 noattr))
               (tptr (Tstruct __214 noattr))) ::
             (Econst_int (Int.repr 6) tint) :: nil))
          (Ssequence
            (Scall None
              (Evar _vec_get (Tfunction
                               ((tptr (Tstruct __214 noattr)) :: tlong ::
                                (tptr tint) :: nil) tint cc_default))
              ((Eaddrof (Evar _v (Tstruct __214 noattr))
                 (tptr (Tstruct __214 noattr))) ::
               (Econst_int (Int.repr 0) tint) ::
               (Eaddrof (Evar _x tint) (tptr tint)) :: nil))
            (Ssequence
              (Scall None
                (Evar _vec_free (Tfunction
                                  ((tptr (Tstruct __214 noattr)) :: nil)
                                  tvoid cc_default))
                ((Eaddrof (Evar _v (Tstruct __214 noattr))
                   (tptr (Tstruct __214 noattr))) :: nil))
              (Sreturn (Some (Evar _x tint)))))))))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition composites : list composite_definition :=
(Composite __214 Struct
   (Member_plain _items (tptr tint) :: Member_plain _len tlong ::
    Member_plain _cap tlong :: nil)
   noattr ::
 Composite __216 Struct
   (Member_plain _items (tptr tint) :: Member_plain _len tint :: nil)
   noattr :: nil).

Definition global_definitions : list (ident * globdef fundef type) :=
((___compcert_va_int32,
   Gfun(External (EF_runtime "__compcert_va_int32"
                   (mksignature (AST.Xptr :: nil) AST.Xint cc_default))
     ((tptr tvoid) :: nil) tuint cc_default)) ::
 (___compcert_va_int64,
   Gfun(External (EF_runtime "__compcert_va_int64"
                   (mksignature (AST.Xptr :: nil) AST.Xlong cc_default))
     ((tptr tvoid) :: nil) tulong cc_default)) ::
 (___compcert_va_float64,
   Gfun(External (EF_runtime "__compcert_va_float64"
                   (mksignature (AST.Xptr :: nil) AST.Xfloat cc_default))
     ((tptr tvoid) :: nil) tdouble cc_default)) ::
 (___compcert_va_composite,
   Gfun(External (EF_runtime "__compcert_va_composite"
                   (mksignature (AST.Xptr :: AST.Xlong :: nil) AST.Xptr
                     cc_default)) ((tptr tvoid) :: tulong :: nil)
     (tptr tvoid) cc_default)) ::
 (___compcert_i64_dtos,
   Gfun(External (EF_runtime "__compcert_i64_dtos"
                   (mksignature (AST.Xfloat :: nil) AST.Xlong cc_default))
     (tdouble :: nil) tlong cc_default)) ::
 (___compcert_i64_dtou,
   Gfun(External (EF_runtime "__compcert_i64_dtou"
                   (mksignature (AST.Xfloat :: nil) AST.Xlong cc_default))
     (tdouble :: nil) tulong cc_default)) ::
 (___compcert_i64_stod,
   Gfun(External (EF_runtime "__compcert_i64_stod"
                   (mksignature (AST.Xlong :: nil) AST.Xfloat cc_default))
     (tlong :: nil) tdouble cc_default)) ::
 (___compcert_i64_utod,
   Gfun(External (EF_runtime "__compcert_i64_utod"
                   (mksignature (AST.Xlong :: nil) AST.Xfloat cc_default))
     (tulong :: nil) tdouble cc_default)) ::
 (___compcert_i64_stof,
   Gfun(External (EF_runtime "__compcert_i64_stof"
                   (mksignature (AST.Xlong :: nil) AST.Xsingle cc_default))
     (tlong :: nil) tfloat cc_default)) ::
 (___compcert_i64_utof,
   Gfun(External (EF_runtime "__compcert_i64_utof"
                   (mksignature (AST.Xlong :: nil) AST.Xsingle cc_default))
     (tulong :: nil) tfloat cc_default)) ::
 (___compcert_i64_sdiv,
   Gfun(External (EF_runtime "__compcert_i64_sdiv"
                   (mksignature (AST.Xlong :: AST.Xlong :: nil) AST.Xlong
                     cc_default)) (tlong :: tlong :: nil) tlong cc_default)) ::
 (___compcert_i64_udiv,
   Gfun(External (EF_runtime "__compcert_i64_udiv"
                   (mksignature (AST.Xlong :: AST.Xlong :: nil) AST.Xlong
                     cc_default)) (tulong :: tulong :: nil) tulong
     cc_default)) ::
 (___compcert_i64_smod,
   Gfun(External (EF_runtime "__compcert_i64_smod"
                   (mksignature (AST.Xlong :: AST.Xlong :: nil) AST.Xlong
                     cc_default)) (tlong :: tlong :: nil) tlong cc_default)) ::
 (___compcert_i64_umod,
   Gfun(External (EF_runtime "__compcert_i64_umod"
                   (mksignature (AST.Xlong :: AST.Xlong :: nil) AST.Xlong
                     cc_default)) (tulong :: tulong :: nil) tulong
     cc_default)) ::
 (___compcert_i64_shl,
   Gfun(External (EF_runtime "__compcert_i64_shl"
                   (mksignature (AST.Xlong :: AST.Xint :: nil) AST.Xlong
                     cc_default)) (tlong :: tint :: nil) tlong cc_default)) ::
 (___compcert_i64_shr,
   Gfun(External (EF_runtime "__compcert_i64_shr"
                   (mksignature (AST.Xlong :: AST.Xint :: nil) AST.Xlong
                     cc_default)) (tulong :: tint :: nil) tulong cc_default)) ::
 (___compcert_i64_sar,
   Gfun(External (EF_runtime "__compcert_i64_sar"
                   (mksignature (AST.Xlong :: AST.Xint :: nil) AST.Xlong
                     cc_default)) (tlong :: tint :: nil) tlong cc_default)) ::
 (___compcert_i64_smulh,
   Gfun(External (EF_runtime "__compcert_i64_smulh"
                   (mksignature (AST.Xlong :: AST.Xlong :: nil) AST.Xlong
                     cc_default)) (tlong :: tlong :: nil) tlong cc_default)) ::
 (___compcert_i64_umulh,
   Gfun(External (EF_runtime "__compcert_i64_umulh"
                   (mksignature (AST.Xlong :: AST.Xlong :: nil) AST.Xlong
                     cc_default)) (tulong :: tulong :: nil) tulong
     cc_default)) ::
 (___builtin_ais_annot,
   Gfun(External (EF_builtin "__builtin_ais_annot"
                   (mksignature (AST.Xptr :: nil) AST.Xvoid
                     {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|}))
     ((tptr tschar) :: nil) tvoid
     {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|})) ::
 (___builtin_bswap64,
   Gfun(External (EF_builtin "__builtin_bswap64"
                   (mksignature (AST.Xlong :: nil) AST.Xlong cc_default))
     (tulong :: nil) tulong cc_default)) ::
 (___builtin_bswap,
   Gfun(External (EF_builtin "__builtin_bswap"
                   (mksignature (AST.Xint :: nil) AST.Xint cc_default))
     (tuint :: nil) tuint cc_default)) ::
 (___builtin_bswap32,
   Gfun(External (EF_builtin "__builtin_bswap32"
                   (mksignature (AST.Xint :: nil) AST.Xint cc_default))
     (tuint :: nil) tuint cc_default)) ::
 (___builtin_bswap16,
   Gfun(External (EF_builtin "__builtin_bswap16"
                   (mksignature (AST.Xint16unsigned :: nil)
                     AST.Xint16unsigned cc_default)) (tushort :: nil) tushort
     cc_default)) ::
 (___builtin_clz,
   Gfun(External (EF_builtin "__builtin_clz"
                   (mksignature (AST.Xint :: nil) AST.Xint cc_default))
     (tuint :: nil) tint cc_default)) ::
 (___builtin_clzl,
   Gfun(External (EF_builtin "__builtin_clzl"
                   (mksignature (AST.Xlong :: nil) AST.Xint cc_default))
     (tulong :: nil) tint cc_default)) ::
 (___builtin_clzll,
   Gfun(External (EF_builtin "__builtin_clzll"
                   (mksignature (AST.Xlong :: nil) AST.Xint cc_default))
     (tulong :: nil) tint cc_default)) ::
 (___builtin_ctz,
   Gfun(External (EF_builtin "__builtin_ctz"
                   (mksignature (AST.Xint :: nil) AST.Xint cc_default))
     (tuint :: nil) tint cc_default)) ::
 (___builtin_ctzl,
   Gfun(External (EF_builtin "__builtin_ctzl"
                   (mksignature (AST.Xlong :: nil) AST.Xint cc_default))
     (tulong :: nil) tint cc_default)) ::
 (___builtin_ctzll,
   Gfun(External (EF_builtin "__builtin_ctzll"
                   (mksignature (AST.Xlong :: nil) AST.Xint cc_default))
     (tulong :: nil) tint cc_default)) ::
 (___builtin_fabs,
   Gfun(External (EF_builtin "__builtin_fabs"
                   (mksignature (AST.Xfloat :: nil) AST.Xfloat cc_default))
     (tdouble :: nil) tdouble cc_default)) ::
 (___builtin_fabsf,
   Gfun(External (EF_builtin "__builtin_fabsf"
                   (mksignature (AST.Xsingle :: nil) AST.Xsingle cc_default))
     (tfloat :: nil) tfloat cc_default)) ::
 (___builtin_fsqrt,
   Gfun(External (EF_builtin "__builtin_fsqrt"
                   (mksignature (AST.Xfloat :: nil) AST.Xfloat cc_default))
     (tdouble :: nil) tdouble cc_default)) ::
 (___builtin_sqrt,
   Gfun(External (EF_builtin "__builtin_sqrt"
                   (mksignature (AST.Xfloat :: nil) AST.Xfloat cc_default))
     (tdouble :: nil) tdouble cc_default)) ::
 (___builtin_memcpy_aligned,
   Gfun(External (EF_builtin "__builtin_memcpy_aligned"
                   (mksignature
                     (AST.Xptr :: AST.Xptr :: AST.Xlong :: AST.Xlong :: nil)
                     AST.Xvoid cc_default))
     ((tptr tvoid) :: (tptr tvoid) :: tulong :: tulong :: nil) tvoid
     cc_default)) ::
 (___builtin_sel,
   Gfun(External (EF_builtin "__builtin_sel"
                   (mksignature (AST.Xbool :: nil) AST.Xvoid
                     {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|}))
     (tbool :: nil) tvoid
     {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|})) ::
 (___builtin_annot,
   Gfun(External (EF_builtin "__builtin_annot"
                   (mksignature (AST.Xptr :: nil) AST.Xvoid
                     {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|}))
     ((tptr tschar) :: nil) tvoid
     {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|})) ::
 (___builtin_annot_intval,
   Gfun(External (EF_builtin "__builtin_annot_intval"
                   (mksignature (AST.Xptr :: AST.Xint :: nil) AST.Xint
                     cc_default)) ((tptr tschar) :: tint :: nil) tint
     cc_default)) ::
 (___builtin_membar,
   Gfun(External (EF_builtin "__builtin_membar"
                   (mksignature nil AST.Xvoid cc_default)) nil tvoid
     cc_default)) ::
 (___builtin_va_start,
   Gfun(External (EF_builtin "__builtin_va_start"
                   (mksignature (AST.Xptr :: nil) AST.Xvoid cc_default))
     ((tptr tvoid) :: nil) tvoid cc_default)) ::
 (___builtin_va_arg,
   Gfun(External (EF_builtin "__builtin_va_arg"
                   (mksignature (AST.Xptr :: AST.Xint :: nil) AST.Xvoid
                     cc_default)) ((tptr tvoid) :: tuint :: nil) tvoid
     cc_default)) ::
 (___builtin_va_copy,
   Gfun(External (EF_builtin "__builtin_va_copy"
                   (mksignature (AST.Xptr :: AST.Xptr :: nil) AST.Xvoid
                     cc_default)) ((tptr tvoid) :: (tptr tvoid) :: nil) tvoid
     cc_default)) ::
 (___builtin_va_end,
   Gfun(External (EF_builtin "__builtin_va_end"
                   (mksignature (AST.Xptr :: nil) AST.Xvoid cc_default))
     ((tptr tvoid) :: nil) tvoid cc_default)) ::
 (___builtin_unreachable,
   Gfun(External (EF_builtin "__builtin_unreachable"
                   (mksignature nil AST.Xvoid cc_default)) nil tvoid
     cc_default)) ::
 (___builtin_expect,
   Gfun(External (EF_builtin "__builtin_expect"
                   (mksignature (AST.Xlong :: AST.Xlong :: nil) AST.Xlong
                     cc_default)) (tlong :: tlong :: nil) tlong cc_default)) ::
 (___builtin_fmax,
   Gfun(External (EF_builtin "__builtin_fmax"
                   (mksignature (AST.Xfloat :: AST.Xfloat :: nil) AST.Xfloat
                     cc_default)) (tdouble :: tdouble :: nil) tdouble
     cc_default)) ::
 (___builtin_fmin,
   Gfun(External (EF_builtin "__builtin_fmin"
                   (mksignature (AST.Xfloat :: AST.Xfloat :: nil) AST.Xfloat
                     cc_default)) (tdouble :: tdouble :: nil) tdouble
     cc_default)) ::
 (___builtin_fmadd,
   Gfun(External (EF_builtin "__builtin_fmadd"
                   (mksignature
                     (AST.Xfloat :: AST.Xfloat :: AST.Xfloat :: nil)
                     AST.Xfloat cc_default))
     (tdouble :: tdouble :: tdouble :: nil) tdouble cc_default)) ::
 (___builtin_fmsub,
   Gfun(External (EF_builtin "__builtin_fmsub"
                   (mksignature
                     (AST.Xfloat :: AST.Xfloat :: AST.Xfloat :: nil)
                     AST.Xfloat cc_default))
     (tdouble :: tdouble :: tdouble :: nil) tdouble cc_default)) ::
 (___builtin_fnmadd,
   Gfun(External (EF_builtin "__builtin_fnmadd"
                   (mksignature
                     (AST.Xfloat :: AST.Xfloat :: AST.Xfloat :: nil)
                     AST.Xfloat cc_default))
     (tdouble :: tdouble :: tdouble :: nil) tdouble cc_default)) ::
 (___builtin_fnmsub,
   Gfun(External (EF_builtin "__builtin_fnmsub"
                   (mksignature
                     (AST.Xfloat :: AST.Xfloat :: AST.Xfloat :: nil)
                     AST.Xfloat cc_default))
     (tdouble :: tdouble :: tdouble :: nil) tdouble cc_default)) ::
 (___builtin_read16_reversed,
   Gfun(External (EF_builtin "__builtin_read16_reversed"
                   (mksignature (AST.Xptr :: nil) AST.Xint16unsigned
                     cc_default)) ((tptr tushort) :: nil) tushort
     cc_default)) ::
 (___builtin_read32_reversed,
   Gfun(External (EF_builtin "__builtin_read32_reversed"
                   (mksignature (AST.Xptr :: nil) AST.Xint cc_default))
     ((tptr tuint) :: nil) tuint cc_default)) ::
 (___builtin_write16_reversed,
   Gfun(External (EF_builtin "__builtin_write16_reversed"
                   (mksignature (AST.Xptr :: AST.Xint16unsigned :: nil)
                     AST.Xvoid cc_default))
     ((tptr tushort) :: tushort :: nil) tvoid cc_default)) ::
 (___builtin_write32_reversed,
   Gfun(External (EF_builtin "__builtin_write32_reversed"
                   (mksignature (AST.Xptr :: AST.Xint :: nil) AST.Xvoid
                     cc_default)) ((tptr tuint) :: tuint :: nil) tvoid
     cc_default)) ::
 (___builtin_debug,
   Gfun(External (EF_external "__builtin_debug"
                   (mksignature (AST.Xint :: nil) AST.Xvoid
                     {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|}))
     (tint :: nil) tvoid
     {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|})) ::
 (_malloc, Gfun(External EF_malloc (tulong :: nil) (tptr tvoid) cc_default)) ::
 (_free, Gfun(External EF_free ((tptr tvoid) :: nil) tvoid cc_default)) ::
 (_kept, Gvar v_kept) :: (_trace, Gfun(Internal f_trace)) ::
 (_add, Gfun(Internal f_add)) :: (_vec_empty, Gfun(Internal f_vec_empty)) ::
 (_vec_four, Gfun(Internal f_vec_four)) ::
 (_vec_at, Gfun(Internal f_vec_at)) ::
 (_vec_get, Gfun(Internal f_vec_get)) ::
 (_vec_push, Gfun(Internal f_vec_push)) ::
 (_vec_fill, Gfun(Internal f_vec_fill)) ::
 (_vec_free, Gfun(Internal f_vec_free)) ::
 (_vec_reset, Gfun(Internal f_vec_reset)) ::
 (_bad_free_forgets, Gfun(Internal f_bad_free_forgets)) ::
 (_bad_free_sometimes, Gfun(Internal f_bad_free_sometimes)) ::
 (_bad_free_loop, Gfun(Internal f_bad_free_loop)) ::
 (_bad_free_next, Gfun(Internal f_bad_free_next)) ::
 (_bad_free_padded, Gfun(Internal f_bad_free_padded)) ::
 (_bad_get_keeps, Gfun(Internal f_bad_get_keeps)) ::
 (_bad_get_frees, Gfun(Internal f_bad_get_frees)) ::
 (_bad_free_reads, Gfun(Internal f_bad_free_reads)) ::
 (_main, Gfun(Internal f_main)) :: nil).

Definition public_idents : list ident :=
(_main :: _bad_free_reads :: _bad_get_frees :: _bad_get_keeps ::
 _bad_free_padded :: _bad_free_next :: _bad_free_loop ::
 _bad_free_sometimes :: _bad_free_forgets :: _vec_reset :: _vec_free ::
 _vec_fill :: _vec_push :: _vec_get :: _vec_at :: _vec_four :: _vec_empty ::
 _kept :: _free :: _malloc :: ___builtin_debug ::
 ___builtin_write32_reversed :: ___builtin_write16_reversed ::
 ___builtin_read32_reversed :: ___builtin_read16_reversed ::
 ___builtin_fnmsub :: ___builtin_fnmadd :: ___builtin_fmsub ::
 ___builtin_fmadd :: ___builtin_fmin :: ___builtin_fmax ::
 ___builtin_expect :: ___builtin_unreachable :: ___builtin_va_end ::
 ___builtin_va_copy :: ___builtin_va_arg :: ___builtin_va_start ::
 ___builtin_membar :: ___builtin_annot_intval :: ___builtin_annot ::
 ___builtin_sel :: ___builtin_memcpy_aligned :: ___builtin_sqrt ::
 ___builtin_fsqrt :: ___builtin_fabsf :: ___builtin_fabs ::
 ___builtin_ctzll :: ___builtin_ctzl :: ___builtin_ctz :: ___builtin_clzll ::
 ___builtin_clzl :: ___builtin_clz :: ___builtin_bswap16 ::
 ___builtin_bswap32 :: ___builtin_bswap :: ___builtin_bswap64 ::
 ___builtin_ais_annot :: ___compcert_i64_umulh :: ___compcert_i64_smulh ::
 ___compcert_i64_sar :: ___compcert_i64_shr :: ___compcert_i64_shl ::
 ___compcert_i64_umod :: ___compcert_i64_smod :: ___compcert_i64_udiv ::
 ___compcert_i64_sdiv :: ___compcert_i64_utof :: ___compcert_i64_stof ::
 ___compcert_i64_utod :: ___compcert_i64_stod :: ___compcert_i64_dtou ::
 ___compcert_i64_dtos :: ___compcert_va_composite ::
 ___compcert_va_float64 :: ___compcert_va_int64 :: ___compcert_va_int32 ::
 nil).

Definition prog : Clight.program := 
  mkprogram composites global_definitions public_idents _main Logic.I.


