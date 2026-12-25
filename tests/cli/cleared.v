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
  Definition source_file := "cleared.c".
  Definition normalized := false.
End Info.

Definition __214 : ident := $"_214".
Definition __227 : ident := $"_227".
Definition __248 : ident := $"_248".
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
Definition _any_take : ident := $"any_take".
Definition _calloc : ident := $"calloc".
Definition _cap : ident := $"cap".
Definition _f : ident := $"f".
Definition _free : ident := $"free".
Definition _fresh : ident := $"fresh".
Definition _from : ident := $"from".
Definition _items : ident := $"items".
Definition _leak_any : ident := $"leak_any".
Definition _leak_calloc : ident := $"leak_calloc".
Definition _leak_mentioned : ident := $"leak_mentioned".
Definition _leak_one : ident := $"leak_one".
Definition _leak_option : ident := $"leak_option".
Definition _leak_other : ident := $"leak_other".
Definition _leak_part : ident := $"leak_part".
Definition _leak_pool : ident := $"leak_pool".
Definition _leak_pool_too : ident := $"leak_pool_too".
Definition _leak_realloc : ident := $"leak_realloc".
Definition _leak_some : ident := $"leak_some".
Definition _leak_store : ident := $"leak_store".
Definition _leak_twice : ident := $"leak_twice".
Definition _leak_unknown : ident := $"leak_unknown".
Definition _len : ident := $"len".
Definition _main : ident := $"main".
Definition _make_option : ident := $"make_option".
Definition _malloc : ident := $"malloc".
Definition _n : ident := $"n".
Definition _numbers : ident := $"numbers".
Definition _o : ident := $"o".
Definition _ok_all : ident := $"ok_all".
Definition _ok_empty : ident := $"ok_empty".
Definition _ok_length : ident := $"ok_length".
Definition _ok_no_option : ident := $"ok_no_option".
Definition _ok_none : ident := $"ok_none".
Definition _ok_null : ident := $"ok_null".
Definition _ok_some : ident := $"ok_some".
Definition _ok_zero : ident := $"ok_zero".
Definition _p : ident := $"p".
Definition _pool : ident := $"pool".
Definition _pool_give : ident := $"pool_give".
Definition _pool_take : ident := $"pool_take".
Definition _realloc : ident := $"realloc".
Definition _s : ident := $"s".
Definition _some : ident := $"some".
Definition _store_take : ident := $"store_take".
Definition _taken : ident := $"taken".
Definition _v : ident := $"v".
Definition _value : ident := $"value".
Definition _vec_empty : ident := $"vec_empty".
Definition _vec_free : ident := $"vec_free".
Definition _vec_make : ident := $"vec_make".
Definition _w : ident := $"w".
Definition _wrong_failed : ident := $"wrong_failed".
Definition _x : ident := $"x".
Definition _t'1 : ident := 128%positive.
Definition _t'10 : ident := 137%positive.
Definition _t'11 : ident := 138%positive.
Definition _t'12 : ident := 139%positive.
Definition _t'13 : ident := 140%positive.
Definition _t'14 : ident := 141%positive.
Definition _t'15 : ident := 142%positive.
Definition _t'16 : ident := 143%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.
Definition _t'4 : ident := 131%positive.
Definition _t'5 : ident := 132%positive.
Definition _t'6 : ident := 133%positive.
Definition _t'7 : ident := 134%positive.
Definition _t'8 : ident := 135%positive.
Definition _t'9 : ident := 136%positive.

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
        (Sassign
          (Ederef (Etempvar __res (tptr (Tstruct __214 noattr)))
            (Tstruct __214 noattr)) (Evar _v (Tstruct __214 noattr)))
        (Sreturn None)))))
|}.

Definition f_vec_make := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: (_n, tlong) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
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
          (Tstruct __214 noattr)) _len tlong) (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
            (Tstruct __214 noattr)) _cap tlong)
        (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Sifthenelse (Ebinop Oeq (Etempvar _n tlong)
                       (Econst_int (Int.repr 0) tint) tint)
          (Sreturn (Some (Econst_int (Int.repr 1) tint)))
          Sskip)
        (Ssequence
          (Ssequence
            (Scall (Some _t'1)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default))
              ((Ebinop Omul (Etempvar _n tlong) (Esizeof tint tulong) tulong) ::
               nil))
            (Sassign
              (Efield
                (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                  (Tstruct __214 noattr)) _items (tptr tint))
              (Etempvar _t'1 (tptr tvoid))))
          (Ssequence
            (Sifthenelse (Eunop Onotbool
                           (Efield
                             (Ederef
                               (Etempvar _v (tptr (Tstruct __214 noattr)))
                               (Tstruct __214 noattr)) _items (tptr tint))
                           tint)
              (Sreturn (Some (Econst_int (Int.repr 0) tint)))
              Sskip)
            (Ssequence
              (Sassign
                (Efield
                  (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                    (Tstruct __214 noattr)) _cap tlong) (Etempvar _n tlong))
              (Sreturn (Some (Econst_int (Int.repr 1) tint))))))))))
|}.

Definition f_vec_free := {|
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
        (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_make_option := {|
  fn_return := tvoid;
  fn_callconv := {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|};
  fn_params := ((__res, (tptr (Tstruct __227 noattr))) ::
                (_from, (tptr tint)) :: (_n, tlong) :: nil);
  fn_vars := ((_o, (Tstruct __227 noattr)) :: nil);
  fn_temps := ((_p, (tptr tint)) :: (_t'2, (tptr tvoid)) :: (_t'1, tint) ::
               nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _o (Tstruct __227 noattr)) _some tbool)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sassign (Efield (Evar _o (Tstruct __227 noattr)) _value (tptr tint))
      (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
    (Ssequence
      (Ssequence
        (Sifthenelse (Eunop Onotbool (Etempvar _from (tptr tint)) tint)
          (Sset _t'1 (Econst_int (Int.repr 1) tint))
          (Sset _t'1
            (Ecast
              (Ebinop Oeq (Etempvar _n tlong) (Econst_int (Int.repr 0) tint)
                tint) tbool)))
        (Sifthenelse (Etempvar _t'1 tint)
          (Ssequence
            (Sassign
              (Ederef (Etempvar __res (tptr (Tstruct __227 noattr)))
                (Tstruct __227 noattr)) (Evar _o (Tstruct __227 noattr)))
            (Sreturn None))
          Sskip))
      (Ssequence
        (Ssequence
          (Scall (Some _t'2)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Ebinop Omul (Etempvar _n tlong) (Esizeof tint tulong) tulong) ::
             nil))
          (Sset _p (Etempvar _t'2 (tptr tvoid))))
        (Ssequence
          (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tint)) tint)
            (Ssequence
              (Sassign
                (Ederef (Etempvar __res (tptr (Tstruct __227 noattr)))
                  (Tstruct __227 noattr)) (Evar _o (Tstruct __227 noattr)))
              (Sreturn None))
            Sskip)
          (Ssequence
            (Sassign
              (Ederef
                (Ebinop Oadd (Etempvar _p (tptr tint))
                  (Econst_int (Int.repr 0) tint) (tptr tint)) tint)
              (Econst_int (Int.repr 0) tint))
            (Ssequence
              (Sassign (Efield (Evar _o (Tstruct __227 noattr)) _some tbool)
                (Econst_int (Int.repr 1) tint))
              (Ssequence
                (Sassign
                  (Efield (Evar _o (Tstruct __227 noattr)) _value
                    (tptr tint)) (Etempvar _p (tptr tint)))
                (Ssequence
                  (Sassign
                    (Ederef (Etempvar __res (tptr (Tstruct __227 noattr)))
                      (Tstruct __227 noattr))
                    (Evar _o (Tstruct __227 noattr)))
                  (Sreturn None))))))))))
|}.

Definition f_numbers := {|
  fn_return := (tptr tint);
  fn_callconv := cc_default;
  fn_params := ((_from, (tptr tint)) :: (_n, tlong) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tint)) :: (_t'2, (tptr tvoid)) :: (_t'1, tint) ::
               nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _from (tptr tint)) tint)
      (Sset _t'1 (Econst_int (Int.repr 1) tint))
      (Sset _t'1
        (Ecast
          (Ebinop Oeq (Etempvar _n tlong) (Econst_int (Int.repr 0) tint)
            tint) tbool)))
    (Sifthenelse (Etempvar _t'1 tint)
      (Sreturn (Some (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))))
      Sskip))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Ebinop Omul (Etempvar _n tlong) (Esizeof tint tulong) tulong) ::
         nil))
      (Sset _p (Etempvar _t'2 (tptr tvoid))))
    (Ssequence
      (Sifthenelse (Etempvar _p (tptr tint))
        (Sassign
          (Ederef
            (Ebinop Oadd (Etempvar _p (tptr tint))
              (Econst_int (Int.repr 0) tint) (tptr tint)) tint)
          (Ederef
            (Ebinop Oadd (Etempvar _from (tptr tint))
              (Econst_int (Int.repr 0) tint) (tptr tint)) tint))
        Sskip)
      (Sreturn (Some (Etempvar _p (tptr tint)))))))
|}.

Definition v_pool := {|
  gvar_info := (tarray tint 4);
  gvar_init := (Init_space 16 :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition v_taken := {|
  gvar_info := tint;
  gvar_init := (Init_space 4 :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition f_pool_take := {|
  fn_return := (tptr tint);
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_t'2, tint) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Olt (Evar _taken tint) (Econst_int (Int.repr 4) tint)
                 tint)
    (Ssequence
      (Ssequence
        (Sset _t'2 (Evar _taken tint))
        (Sassign (Evar _taken tint)
          (Ebinop Oadd (Etempvar _t'2 tint) (Econst_int (Int.repr 1) tint)
            tint)))
      (Sset _t'1
        (Ecast
          (Ebinop Oadd (Evar _pool (tarray tint 4)) (Etempvar _t'2 tint)
            (tptr tint)) (tptr tvoid))))
    (Sset _t'1
      (Ecast (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
        (tptr tvoid))))
  (Sreturn (Some (Etempvar _t'1 (tptr tvoid)))))
|}.

Definition f_pool_give := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr tint)) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sassign (Evar _taken tint)
  (Ebinop Osub (Evar _taken tint) (Econst_int (Int.repr 1) tint) tint))
|}.

Definition f_store_take := {|
  fn_return := (tptr tint);
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct __248 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'2, tint) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Olt
                 (Efield
                   (Ederef (Etempvar _s (tptr (Tstruct __248 noattr)))
                     (Tstruct __248 noattr)) _taken tint)
                 (Econst_int (Int.repr 4) tint) tint)
    (Ssequence
      (Ssequence
        (Sset _t'2
          (Efield
            (Ederef (Etempvar _s (tptr (Tstruct __248 noattr)))
              (Tstruct __248 noattr)) _taken tint))
        (Sassign
          (Efield
            (Ederef (Etempvar _s (tptr (Tstruct __248 noattr)))
              (Tstruct __248 noattr)) _taken tint)
          (Ebinop Oadd (Etempvar _t'2 tint) (Econst_int (Int.repr 1) tint)
            tint)))
      (Sset _t'1
        (Ecast
          (Ebinop Oadd
            (Efield
              (Ederef (Etempvar _s (tptr (Tstruct __248 noattr)))
                (Tstruct __248 noattr)) _items (tarray tint 4))
            (Etempvar _t'2 tint) (tptr tint)) (tptr tvoid))))
    (Sset _t'1
      (Ecast (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
        (tptr tvoid))))
  (Sreturn (Some (Etempvar _t'1 (tptr tvoid)))))
|}.

Definition f_any_take := {|
  fn_return := (tptr tint);
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_t'3, (tptr tvoid)) :: (_t'2, tint) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Olt (Evar _taken tint) (Econst_int (Int.repr 4) tint)
                 tint)
    (Ssequence
      (Ssequence
        (Sset _t'2 (Evar _taken tint))
        (Sassign (Evar _taken tint)
          (Ebinop Oadd (Etempvar _t'2 tint) (Econst_int (Int.repr 1) tint)
            tint)))
      (Sset _t'1
        (Ecast
          (Ebinop Oadd (Evar _pool (tarray tint 4)) (Etempvar _t'2 tint)
            (tptr tint)) (tptr tvoid))))
    (Ssequence
      (Scall (Some _t'3)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Esizeof tint tulong) :: nil))
      (Sset _t'1 (Ecast (Etempvar _t'3 (tptr tvoid)) (tptr tvoid)))))
  (Sreturn (Some (Etempvar _t'1 (tptr tvoid)))))
|}.

Definition f_ok_empty := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __214 noattr)) ::
              (__res, (Tstruct __214 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _vec_empty (Tfunction ((tptr (Tstruct __214 noattr)) :: nil)
                         tvoid
                         {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: nil))
    (Sassign (Evar _v (Tstruct __214 noattr))
      (Evar __res (Tstruct __214 noattr))))
  (Sreturn (Some (Ebinop Oeq
                   (Efield (Evar _v (Tstruct __214 noattr)) _len tlong)
                   (Econst_int (Int.repr 0) tint) tint))))
|}.

Definition f_ok_none := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __214 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _vec_make (Tfunction
                      ((tptr (Tstruct __214 noattr)) :: tlong :: nil) tint
                      cc_default))
    ((Eaddrof (Evar _v (Tstruct __214 noattr)) (tptr (Tstruct __214 noattr))) ::
     (Econst_int (Int.repr 0) tint) :: nil))
  (Sreturn (Some (Ebinop Oeq
                   (Efield (Evar _v (Tstruct __214 noattr)) _len tlong)
                   (Econst_int (Int.repr 0) tint) tint))))
|}.

Definition f_ok_some := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __214 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _vec_make (Tfunction
                      ((tptr (Tstruct __214 noattr)) :: tlong :: nil) tint
                      cc_default))
    ((Eaddrof (Evar _v (Tstruct __214 noattr)) (tptr (Tstruct __214 noattr))) ::
     (Econst_int (Int.repr 4) tint) :: nil))
  (Ssequence
    (Scall None
      (Evar _vec_free (Tfunction ((tptr (Tstruct __214 noattr)) :: nil) tvoid
                        cc_default))
      ((Eaddrof (Evar _v (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: nil))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_ok_null := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tint)) :: (_t'1, (tptr tint)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _numbers (Tfunction ((tptr tint) :: tlong :: nil) (tptr tint)
                       cc_default))
      ((Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) ::
       (Econst_int (Int.repr 3) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tint))))
  (Sreturn (Some (Ebinop One (Etempvar _p (tptr tint))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint))))
|}.

Definition f_ok_zero := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_x, tint) :: nil);
  fn_temps := ((_p, (tptr tint)) :: (_t'1, (tptr tint)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Evar _x tint) (Econst_int (Int.repr 7) tint))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _numbers (Tfunction ((tptr tint) :: tlong :: nil) (tptr tint)
                         cc_default))
        ((Eaddrof (Evar _x tint) (tptr tint)) ::
         (Econst_int (Int.repr 0) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tint))))
    (Sreturn (Some (Ebinop One (Etempvar _p (tptr tint))
                     (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                     tint)))))
|}.

Definition f_ok_no_option := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_o, (Tstruct __227 noattr)) ::
              (__res, (Tstruct __227 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _make_option (Tfunction
                           ((tptr (Tstruct __227 noattr)) :: (tptr tint) ::
                            tlong :: nil) tvoid
                           {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __227 noattr))
         (tptr (Tstruct __227 noattr))) ::
       (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) ::
       (Econst_int (Int.repr 3) tint) :: nil))
    (Sassign (Evar _o (Tstruct __227 noattr))
      (Evar __res (Tstruct __227 noattr))))
  (Sreturn (Some (Eunop Onotbool
                   (Efield (Evar _o (Tstruct __227 noattr)) _some tbool)
                   tint))))
|}.

Definition f_leak_option := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_x, tint) :: (_o, (Tstruct __227 noattr)) ::
              (__res, (Tstruct __227 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Evar _x tint) (Econst_int (Int.repr 7) tint))
  (Ssequence
    (Ssequence
      (Scall None
        (Evar _make_option (Tfunction
                             ((tptr (Tstruct __227 noattr)) :: (tptr tint) ::
                              tlong :: nil) tvoid
                             {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
        ((Eaddrof (Evar __res (Tstruct __227 noattr))
           (tptr (Tstruct __227 noattr))) ::
         (Eaddrof (Evar _x tint) (tptr tint)) ::
         (Econst_int (Int.repr 3) tint) :: nil))
      (Sassign (Evar _o (Tstruct __227 noattr))
        (Evar __res (Tstruct __227 noattr))))
    (Sreturn (Some (Ebinop One
                     (Efield (Evar _o (Tstruct __227 noattr)) _some tbool)
                     (Econst_int (Int.repr 0) tint) tint)))))
|}.

Definition f_wrong_failed := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __214 noattr)) :: nil);
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _vec_make (Tfunction
                        ((tptr (Tstruct __214 noattr)) :: tlong :: nil) tint
                        cc_default))
      ((Eaddrof (Evar _v (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: (Econst_int (Int.repr 4) tint) ::
       nil))
    (Sifthenelse (Eunop Onotbool (Etempvar _t'1 tint) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip))
  (Ssequence
    (Sifthenelse (Eunop Onotbool
                   (Efield (Evar _v (Tstruct __214 noattr)) _items
                     (tptr tint)) tint)
      (Sreturn (Some (Econst_int (Int.repr 2) tint)))
      Sskip)
    (Ssequence
      (Sassign
        (Ederef
          (Ebinop Oadd
            (Efield (Evar _v (Tstruct __214 noattr)) _items (tptr tint))
            (Econst_int (Int.repr 0) tint) (tptr tint)) tint)
        (Econst_int (Int.repr 1) tint))
      (Ssequence
        (Scall None
          (Evar _vec_free (Tfunction ((tptr (Tstruct __214 noattr)) :: nil)
                            tvoid cc_default))
          ((Eaddrof (Evar _v (Tstruct __214 noattr))
             (tptr (Tstruct __214 noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_ok_length := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __214 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _vec_make (Tfunction
                      ((tptr (Tstruct __214 noattr)) :: tlong :: nil) tint
                      cc_default))
    ((Eaddrof (Evar _v (Tstruct __214 noattr)) (tptr (Tstruct __214 noattr))) ::
     (Econst_int (Int.repr 2) tint) :: nil))
  (Ssequence
    (Sassign (Efield (Evar _v (Tstruct __214 noattr)) _len tlong)
      (Econst_int (Int.repr 1) tint))
    (Ssequence
      (Scall None
        (Evar _vec_free (Tfunction ((tptr (Tstruct __214 noattr)) :: nil)
                          tvoid cc_default))
        ((Eaddrof (Evar _v (Tstruct __214 noattr))
           (tptr (Tstruct __214 noattr))) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_leak_some := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __214 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _vec_make (Tfunction
                      ((tptr (Tstruct __214 noattr)) :: tlong :: nil) tint
                      cc_default))
    ((Eaddrof (Evar _v (Tstruct __214 noattr)) (tptr (Tstruct __214 noattr))) ::
     (Econst_int (Int.repr 4) tint) :: nil))
  (Sreturn (Some (Ebinop Oeq
                   (Efield (Evar _v (Tstruct __214 noattr)) _len tlong)
                   (Econst_int (Int.repr 0) tint) tint))))
|}.

Definition f_leak_one := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_x, tint) :: nil);
  fn_temps := ((_p, (tptr tint)) :: (_t'1, (tptr tint)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Evar _x tint) (Econst_int (Int.repr 7) tint))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _numbers (Tfunction ((tptr tint) :: tlong :: nil) (tptr tint)
                         cc_default))
        ((Eaddrof (Evar _x tint) (tptr tint)) ::
         (Econst_int (Int.repr 1) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tint))))
    (Sreturn (Some (Ebinop One (Etempvar _p (tptr tint))
                     (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                     tint)))))
|}.

Definition f_leak_twice := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __214 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _vec_make (Tfunction
                      ((tptr (Tstruct __214 noattr)) :: tlong :: nil) tint
                      cc_default))
    ((Eaddrof (Evar _v (Tstruct __214 noattr)) (tptr (Tstruct __214 noattr))) ::
     (Econst_int (Int.repr 4) tint) :: nil))
  (Ssequence
    (Scall None
      (Evar _vec_make (Tfunction
                        ((tptr (Tstruct __214 noattr)) :: tlong :: nil) tint
                        cc_default))
      ((Eaddrof (Evar _v (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: (Econst_int (Int.repr 0) tint) ::
       nil))
    (Ssequence
      (Scall None
        (Evar _vec_free (Tfunction ((tptr (Tstruct __214 noattr)) :: nil)
                          tvoid cc_default))
        ((Eaddrof (Evar _v (Tstruct __214 noattr))
           (tptr (Tstruct __214 noattr))) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_leak_other := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __214 noattr)) :: (_w, (Tstruct __214 noattr)) ::
              nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _vec_make (Tfunction
                      ((tptr (Tstruct __214 noattr)) :: tlong :: nil) tint
                      cc_default))
    ((Eaddrof (Evar _v (Tstruct __214 noattr)) (tptr (Tstruct __214 noattr))) ::
     (Econst_int (Int.repr 4) tint) :: nil))
  (Ssequence
    (Scall None
      (Evar _vec_make (Tfunction
                        ((tptr (Tstruct __214 noattr)) :: tlong :: nil) tint
                        cc_default))
      ((Eaddrof (Evar _w (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: (Econst_int (Int.repr 0) tint) ::
       nil))
    (Ssequence
      (Scall None
        (Evar _vec_free (Tfunction ((tptr (Tstruct __214 noattr)) :: nil)
                          tvoid cc_default))
        ((Eaddrof (Evar _w (Tstruct __214 noattr))
           (tptr (Tstruct __214 noattr))) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_leak_unknown := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tlong) :: nil);
  fn_vars := ((_v, (Tstruct __214 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _vec_make (Tfunction
                      ((tptr (Tstruct __214 noattr)) :: tlong :: nil) tint
                      cc_default))
    ((Eaddrof (Evar _v (Tstruct __214 noattr)) (tptr (Tstruct __214 noattr))) ::
     (Etempvar _n tlong) :: nil))
  (Sreturn (Some (Ebinop Oeq
                   (Efield (Evar _v (Tstruct __214 noattr)) _len tlong)
                   (Econst_int (Int.repr 0) tint) tint))))
|}.

Definition f_leak_pool := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tint)) :: (_t'1, (tptr tint)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _pool_take (Tfunction nil (tptr tint) cc_default)) nil)
    (Sset _p (Etempvar _t'1 (tptr tint))))
  (Sreturn (Some (Ebinop One (Etempvar _p (tptr tint))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint))))
|}.

Definition f_leak_pool_too := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __214 noattr)) ::
              (__res, (Tstruct __214 noattr)) :: nil);
  fn_temps := ((_p, (tptr tint)) :: (_t'1, (tptr tint)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _vec_empty (Tfunction ((tptr (Tstruct __214 noattr)) :: nil)
                         tvoid
                         {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: nil))
    (Sassign (Evar _v (Tstruct __214 noattr))
      (Evar __res (Tstruct __214 noattr))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _pool_take (Tfunction nil (tptr tint) cc_default)) nil)
      (Sset _p (Etempvar _t'1 (tptr tint))))
    (Sreturn (Some (Ebinop One (Etempvar _p (tptr tint))
                     (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                     tint)))))
|}.

Definition f_leak_store := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_s, (Tstruct __248 noattr)) :: nil);
  fn_temps := ((_p, (tptr tint)) :: (_t'1, (tptr tint)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _s (Tstruct __248 noattr)) _taken tint)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _store_take (Tfunction ((tptr (Tstruct __248 noattr)) :: nil)
                            (tptr tint) cc_default))
        ((Eaddrof (Evar _s (Tstruct __248 noattr))
           (tptr (Tstruct __248 noattr))) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tint))))
    (Sreturn (Some (Ebinop One (Etempvar _p (tptr tint))
                     (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                     tint)))))
|}.

Definition f_leak_any := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tint)) :: (_t'1, (tptr tint)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _any_take (Tfunction nil (tptr tint) cc_default)) nil)
    (Sset _p (Etempvar _t'1 (tptr tint))))
  (Sreturn (Some (Ebinop One (Etempvar _p (tptr tint))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint))))
|}.

Definition f_leak_calloc := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __214 noattr)) ::
              (__res, (Tstruct __214 noattr)) :: nil);
  fn_temps := ((_p, (tptr tint)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _vec_empty (Tfunction ((tptr (Tstruct __214 noattr)) :: nil)
                         tvoid
                         {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: nil))
    (Sassign (Evar _v (Tstruct __214 noattr))
      (Evar __res (Tstruct __214 noattr))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _calloc (Tfunction (tulong :: tulong :: nil) (tptr tvoid)
                        cc_default))
        ((Econst_int (Int.repr 4) tint) :: (Esizeof tint tulong) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    (Sreturn (Some (Ebinop One (Etempvar _p (tptr tint))
                     (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                     tint)))))
|}.

Definition f_fresh := {|
  fn_return := (tptr tint);
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall (Some _t'1)
    (Evar _realloc (Tfunction ((tptr tvoid) :: tulong :: nil) (tptr tvoid)
                     cc_default))
    ((Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) ::
     (Esizeof tint tulong) :: nil))
  (Sreturn (Some (Etempvar _t'1 (tptr tvoid)))))
|}.

Definition f_leak_realloc := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __214 noattr)) ::
              (__res, (Tstruct __214 noattr)) :: nil);
  fn_temps := ((_p, (tptr tint)) :: (_t'1, (tptr tint)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _vec_empty (Tfunction ((tptr (Tstruct __214 noattr)) :: nil)
                         tvoid
                         {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: nil))
    (Sassign (Evar _v (Tstruct __214 noattr))
      (Evar __res (Tstruct __214 noattr))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1) (Evar _fresh (Tfunction nil (tptr tint) cc_default))
        nil)
      (Sset _p (Etempvar _t'1 (tptr tint))))
    (Sreturn (Some (Ebinop One (Etempvar _p (tptr tint))
                     (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                     tint)))))
|}.

Definition f_ok_all := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_t'5, tint) :: (_t'4, tint) :: (_t'3, tint) ::
               (_t'2, tint) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Ssequence
      (Ssequence
        (Ssequence
          (Scall (Some _t'1) (Evar _ok_empty (Tfunction nil tint cc_default))
            nil)
          (Scall (Some _t'2) (Evar _ok_none (Tfunction nil tint cc_default))
            nil))
        (Scall (Some _t'3) (Evar _ok_null (Tfunction nil tint cc_default))
          nil))
      (Scall (Some _t'4) (Evar _ok_zero (Tfunction nil tint cc_default)) nil))
    (Scall (Some _t'5) (Evar _ok_no_option (Tfunction nil tint cc_default))
      nil))
  (Sreturn (Some (Ebinop Oadd
                   (Ebinop Oadd
                     (Ebinop Oadd
                       (Ebinop Oadd (Etempvar _t'1 tint) (Etempvar _t'2 tint)
                         tint) (Etempvar _t'3 tint) tint)
                     (Etempvar _t'4 tint) tint) (Etempvar _t'5 tint) tint))))
|}.

Definition f_leak_part := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_t'3, tint) :: (_t'2, tint) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Ssequence
      (Scall (Some _t'1) (Evar _ok_empty (Tfunction nil tint cc_default))
        nil)
      (Scall (Some _t'2) (Evar _leak_some (Tfunction nil tint cc_default))
        nil))
    (Scall (Some _t'3) (Evar _ok_null (Tfunction nil tint cc_default)) nil))
  (Sreturn (Some (Ebinop Oadd
                   (Ebinop Oadd (Etempvar _t'1 tint) (Etempvar _t'2 tint)
                     tint) (Etempvar _t'3 tint) tint))))
|}.

Definition f_leak_mentioned := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_f, (tptr (Tfunction nil tint cc_default))) ::
               (_t'2, tint) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Sset _f (Evar _leak_pool (Tfunction nil tint cc_default)))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1) (Evar _ok_empty (Tfunction nil tint cc_default))
        nil)
      (Scall (Some _t'2) (Etempvar _f (tptr (Tfunction nil tint cc_default)))
        nil))
    (Sreturn (Some (Ebinop Oadd (Etempvar _t'1 tint) (Etempvar _t'2 tint)
                     tint)))))
|}.

Definition f_main := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_t'16, tint) :: (_t'15, tint) :: (_t'14, tint) ::
               (_t'13, tint) :: (_t'12, tint) :: (_t'11, tint) ::
               (_t'10, tint) :: (_t'9, tint) :: (_t'8, tint) ::
               (_t'7, tint) :: (_t'6, tint) :: (_t'5, tint) ::
               (_t'4, tint) :: (_t'3, tint) :: (_t'2, tint) ::
               (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Ssequence
      (Ssequence
        (Ssequence
          (Ssequence
            (Ssequence
              (Ssequence
                (Ssequence
                  (Ssequence
                    (Ssequence
                      (Ssequence
                        (Ssequence
                          (Ssequence
                            (Ssequence
                              (Ssequence
                                (Ssequence
                                  (Scall (Some _t'1)
                                    (Evar _ok_all (Tfunction nil tint
                                                    cc_default)) nil)
                                  (Scall (Some _t'2)
                                    (Evar _ok_some (Tfunction nil tint
                                                     cc_default)) nil))
                                (Scall (Some _t'3)
                                  (Evar _wrong_failed (Tfunction nil tint
                                                        cc_default)) nil))
                              (Scall (Some _t'4)
                                (Evar _ok_length (Tfunction nil tint
                                                   cc_default)) nil))
                            (Scall (Some _t'5)
                              (Evar _leak_twice (Tfunction nil tint
                                                  cc_default)) nil))
                          (Scall (Some _t'6)
                            (Evar _leak_other (Tfunction nil tint cc_default))
                            nil))
                        (Scall (Some _t'7)
                          (Evar _leak_one (Tfunction nil tint cc_default))
                          nil))
                      (Scall (Some _t'8)
                        (Evar _leak_unknown (Tfunction (tlong :: nil) tint
                                              cc_default))
                        ((Evar _taken tint) :: nil)))
                    (Scall (Some _t'9)
                      (Evar _leak_pool_too (Tfunction nil tint cc_default))
                      nil))
                  (Scall (Some _t'10)
                    (Evar _leak_any (Tfunction nil tint cc_default)) nil))
                (Scall (Some _t'11)
                  (Evar _leak_store (Tfunction nil tint cc_default)) nil))
              (Scall (Some _t'12)
                (Evar _leak_option (Tfunction nil tint cc_default)) nil))
            (Scall (Some _t'13)
              (Evar _leak_calloc (Tfunction nil tint cc_default)) nil))
          (Scall (Some _t'14)
            (Evar _leak_realloc (Tfunction nil tint cc_default)) nil))
        (Scall (Some _t'15) (Evar _leak_part (Tfunction nil tint cc_default))
          nil))
      (Scall (Some _t'16)
        (Evar _leak_mentioned (Tfunction nil tint cc_default)) nil))
    (Sreturn (Some (Ebinop Oadd
                     (Ebinop Oadd
                       (Ebinop Oadd
                         (Ebinop Oadd
                           (Ebinop Oadd
                             (Ebinop Oadd
                               (Ebinop Oadd
                                 (Ebinop Oadd
                                   (Ebinop Oadd
                                     (Ebinop Oadd
                                       (Ebinop Oadd
                                         (Ebinop Oadd
                                           (Ebinop Oadd
                                             (Ebinop Oadd
                                               (Ebinop Oadd
                                                 (Etempvar _t'1 tint)
                                                 (Etempvar _t'2 tint) tint)
                                               (Etempvar _t'3 tint) tint)
                                             (Etempvar _t'4 tint) tint)
                                           (Etempvar _t'5 tint) tint)
                                         (Etempvar _t'6 tint) tint)
                                       (Etempvar _t'7 tint) tint)
                                     (Etempvar _t'8 tint) tint)
                                   (Etempvar _t'9 tint) tint)
                                 (Etempvar _t'10 tint) tint)
                               (Etempvar _t'11 tint) tint)
                             (Etempvar _t'12 tint) tint)
                           (Etempvar _t'13 tint) tint) (Etempvar _t'14 tint)
                         tint) (Etempvar _t'15 tint) tint)
                     (Etempvar _t'16 tint) tint))))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition composites : list composite_definition :=
(Composite __214 Struct
   (Member_plain _items (tptr tint) :: Member_plain _len tlong ::
    Member_plain _cap tlong :: nil)
   noattr ::
 Composite __227 Struct
   (Member_plain _some tbool :: Member_plain _value (tptr tint) :: nil)
   noattr ::
 Composite __248 Struct
   (Member_plain _items (tarray tint 4) :: Member_plain _taken tint :: nil)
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
 (_calloc,
   Gfun(External (EF_external "calloc"
                   (mksignature (AST.Xlong :: AST.Xlong :: nil) AST.Xptr
                     cc_default)) (tulong :: tulong :: nil) (tptr tvoid)
     cc_default)) ::
 (_realloc,
   Gfun(External (EF_external "realloc"
                   (mksignature (AST.Xptr :: AST.Xlong :: nil) AST.Xptr
                     cc_default)) ((tptr tvoid) :: tulong :: nil)
     (tptr tvoid) cc_default)) ::
 (_free, Gfun(External EF_free ((tptr tvoid) :: nil) tvoid cc_default)) ::
 (_vec_empty, Gfun(Internal f_vec_empty)) ::
 (_vec_make, Gfun(Internal f_vec_make)) ::
 (_vec_free, Gfun(Internal f_vec_free)) ::
 (_make_option, Gfun(Internal f_make_option)) ::
 (_numbers, Gfun(Internal f_numbers)) :: (_pool, Gvar v_pool) ::
 (_taken, Gvar v_taken) :: (_pool_take, Gfun(Internal f_pool_take)) ::
 (_pool_give, Gfun(Internal f_pool_give)) ::
 (_store_take, Gfun(Internal f_store_take)) ::
 (_any_take, Gfun(Internal f_any_take)) ::
 (_ok_empty, Gfun(Internal f_ok_empty)) ::
 (_ok_none, Gfun(Internal f_ok_none)) ::
 (_ok_some, Gfun(Internal f_ok_some)) ::
 (_ok_null, Gfun(Internal f_ok_null)) ::
 (_ok_zero, Gfun(Internal f_ok_zero)) ::
 (_ok_no_option, Gfun(Internal f_ok_no_option)) ::
 (_leak_option, Gfun(Internal f_leak_option)) ::
 (_wrong_failed, Gfun(Internal f_wrong_failed)) ::
 (_ok_length, Gfun(Internal f_ok_length)) ::
 (_leak_some, Gfun(Internal f_leak_some)) ::
 (_leak_one, Gfun(Internal f_leak_one)) ::
 (_leak_twice, Gfun(Internal f_leak_twice)) ::
 (_leak_other, Gfun(Internal f_leak_other)) ::
 (_leak_unknown, Gfun(Internal f_leak_unknown)) ::
 (_leak_pool, Gfun(Internal f_leak_pool)) ::
 (_leak_pool_too, Gfun(Internal f_leak_pool_too)) ::
 (_leak_store, Gfun(Internal f_leak_store)) ::
 (_leak_any, Gfun(Internal f_leak_any)) ::
 (_leak_calloc, Gfun(Internal f_leak_calloc)) ::
 (_fresh, Gfun(Internal f_fresh)) ::
 (_leak_realloc, Gfun(Internal f_leak_realloc)) ::
 (_ok_all, Gfun(Internal f_ok_all)) ::
 (_leak_part, Gfun(Internal f_leak_part)) ::
 (_leak_mentioned, Gfun(Internal f_leak_mentioned)) ::
 (_main, Gfun(Internal f_main)) :: nil).

Definition public_idents : list ident :=
(_main :: _leak_mentioned :: _leak_part :: _ok_all :: _leak_realloc ::
 _fresh :: _leak_calloc :: _leak_any :: _leak_store :: _leak_pool_too ::
 _leak_pool :: _leak_unknown :: _leak_other :: _leak_twice :: _leak_one ::
 _leak_some :: _ok_length :: _wrong_failed :: _leak_option ::
 _ok_no_option :: _ok_zero :: _ok_null :: _ok_some :: _ok_none ::
 _ok_empty :: _any_take :: _store_take :: _pool_give :: _pool_take ::
 _numbers :: _make_option :: _vec_free :: _vec_make :: _vec_empty :: _free ::
 _realloc :: _calloc :: _malloc :: ___builtin_debug ::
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


