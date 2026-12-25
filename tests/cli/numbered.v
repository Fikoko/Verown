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
  Definition source_file := "numbered.c".
  Definition normalized := false.
End Info.

Definition __295 : ident := $"_295".
Definition __318 : ident := $"_318".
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
Definition _bytes : ident := $"bytes".
Definition _cap : ident := $"cap".
Definition _first : ident := $"first".
Definition _free : ident := $"free".
Definition _from_pool : ident := $"from_pool".
Definition _i : ident := $"i".
Definition _items : ident := $"items".
Definition _leak_after_remove : ident := $"leak_after_remove".
Definition _leak_from_pool : ident := $"leak_from_pool".
Definition _leak_loop : ident := $"leak_loop".
Definition _leak_one_more : ident := $"leak_one_more".
Definition _leak_own_store : ident := $"leak_own_store".
Definition _leak_pool : ident := $"leak_pool".
Definition _leak_realloc : ident := $"leak_realloc".
Definition _leak_shared : ident := $"leak_shared".
Definition _leak_unknown : ident := $"leak_unknown".
Definition _len : ident := $"len".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _memcpy : ident := $"memcpy".
Definition _memmove : ident := $"memmove".
Definition _n : ident := $"n".
Definition _ok_condition : ident := $"ok_condition".
Definition _ok_copied : ident := $"ok_copied".
Definition _ok_empty : ident := $"ok_empty".
Definition _ok_full : ident := $"ok_full".
Definition _ok_loop : ident := $"ok_loop".
Definition _ok_removed : ident := $"ok_removed".
Definition _p : ident := $"p".
Definition _pool : ident := $"pool".
Definition _pool_push : ident := $"pool_push".
Definition _r : ident := $"r".
Definition _rand : ident := $"rand".
Definition _realloc : ident := $"realloc".
Definition _realloc_push : ident := $"realloc_push".
Definition _s : ident := $"s".
Definition _shared : ident := $"shared".
Definition _small_free : ident := $"small_free".
Definition _small_init : ident := $"small_init".
Definition _small_push : ident := $"small_push".
Definition _small_remove : ident := $"small_remove".
Definition _store_push : ident := $"store_push".
Definition _taken : ident := $"taken".
Definition _used : ident := $"used".
Definition _v : ident := $"v".
Definition _w : ident := $"w".
Definition _wrong_long : ident := $"wrong_long".
Definition _wrong_moved_back : ident := $"wrong_moved_back".
Definition _x : ident := $"x".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.

Definition f_small_init := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __295 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign
    (Efield
      (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
        (Tstruct __295 noattr)) _items (tptr tint))
    (Efield
      (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
        (Tstruct __295 noattr)) _first (tarray tint 3)))
  (Ssequence
    (Sassign
      (Efield
        (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
          (Tstruct __295 noattr)) _len tlong) (Econst_int (Int.repr 0) tint))
    (Sassign
      (Efield
        (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
          (Tstruct __295 noattr)) _cap tlong) (Econst_int (Int.repr 3) tint))))
|}.

Definition f_small_push := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __295 noattr))) :: (_x, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tint)) :: (_t'2, tlong) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Oeq
                 (Efield
                   (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                     (Tstruct __295 noattr)) _len tlong)
                 (Efield
                   (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                     (Tstruct __295 noattr)) _cap tlong) tint)
    (Ssequence
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Ebinop Omul
             (Ebinop Omul (Econst_int (Int.repr 2) tint)
               (Efield
                 (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                   (Tstruct __295 noattr)) _cap tlong) tlong)
             (Esizeof tint tulong) tulong) :: nil))
        (Sset _p (Etempvar _t'1 (tptr tvoid))))
      (Ssequence
        (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tint)) tint)
          (Sreturn (Some (Econst_int (Int.repr 0) tint)))
          Sskip)
        (Ssequence
          (Scall None
            (Evar _memcpy (Tfunction
                            ((tptr tvoid) :: (tptr tvoid) :: tulong :: nil)
                            (tptr tvoid) cc_default))
            ((Etempvar _p (tptr tint)) ::
             (Efield
               (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                 (Tstruct __295 noattr)) _items (tptr tint)) ::
             (Ebinop Omul
               (Efield
                 (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                   (Tstruct __295 noattr)) _len tlong) (Esizeof tint tulong)
               tulong) :: nil))
          (Ssequence
            (Sifthenelse (Ebinop One
                           (Efield
                             (Ederef
                               (Etempvar _v (tptr (Tstruct __295 noattr)))
                               (Tstruct __295 noattr)) _items (tptr tint))
                           (Efield
                             (Ederef
                               (Etempvar _v (tptr (Tstruct __295 noattr)))
                               (Tstruct __295 noattr)) _first
                             (tarray tint 3)) tint)
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Efield
                   (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                     (Tstruct __295 noattr)) _items (tptr tint)) :: nil))
              Sskip)
            (Ssequence
              (Sassign
                (Efield
                  (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                    (Tstruct __295 noattr)) _items (tptr tint))
                (Etempvar _p (tptr tint)))
              (Sassign
                (Efield
                  (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                    (Tstruct __295 noattr)) _cap tlong)
                (Ebinop Omul
                  (Efield
                    (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                      (Tstruct __295 noattr)) _cap tlong)
                  (Econst_int (Int.repr 2) tint) tlong)))))))
    Sskip)
  (Ssequence
    (Ssequence
      (Ssequence
        (Sset _t'2
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
              (Tstruct __295 noattr)) _len tlong))
        (Sassign
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
              (Tstruct __295 noattr)) _len tlong)
          (Ebinop Oadd (Etempvar _t'2 tlong) (Econst_int (Int.repr 1) tint)
            tlong)))
      (Sassign
        (Ederef
          (Ebinop Oadd
            (Efield
              (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                (Tstruct __295 noattr)) _items (tptr tint))
            (Etempvar _t'2 tlong) (tptr tint)) tint) (Etempvar _x tint)))
    (Sreturn (Some (Econst_int (Int.repr 1) tint)))))
|}.

Definition f_small_remove := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __295 noattr))) :: (_i, tlong) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _memmove (Tfunction ((tptr tvoid) :: (tptr tvoid) :: tulong :: nil)
                     (tptr tvoid) cc_default))
    ((Ebinop Oadd
       (Efield
         (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
           (Tstruct __295 noattr)) _items (tptr tint)) (Etempvar _i tlong)
       (tptr tint)) ::
     (Ebinop Oadd
       (Ebinop Oadd
         (Efield
           (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
             (Tstruct __295 noattr)) _items (tptr tint)) (Etempvar _i tlong)
         (tptr tint)) (Econst_int (Int.repr 1) tint) (tptr tint)) ::
     (Ebinop Omul
       (Ebinop Osub
         (Ebinop Osub
           (Efield
             (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
               (Tstruct __295 noattr)) _len tlong) (Etempvar _i tlong) tlong)
         (Econst_int (Int.repr 1) tint) tlong) (Esizeof tint tulong) tulong) ::
     nil))
  (Sassign
    (Efield
      (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
        (Tstruct __295 noattr)) _len tlong)
    (Ebinop Osub
      (Efield
        (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
          (Tstruct __295 noattr)) _len tlong) (Econst_int (Int.repr 1) tint)
      tlong)))
|}.

Definition f_small_free := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __295 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop One
                 (Efield
                   (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                     (Tstruct __295 noattr)) _items (tptr tint))
                 (Efield
                   (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                     (Tstruct __295 noattr)) _first (tarray tint 3)) tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield
         (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
           (Tstruct __295 noattr)) _items (tptr tint)) :: nil))
    Sskip)
  (Scall None
    (Evar _small_init (Tfunction ((tptr (Tstruct __295 noattr)) :: nil) tvoid
                        cc_default))
    ((Etempvar _v (tptr (Tstruct __295 noattr))) :: nil)))
|}.

Definition v_pool := {|
  gvar_info := (tarray (tarray tint 6) 2);
  gvar_init := (Init_space 48 :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition v_taken := {|
  gvar_info := tint;
  gvar_init := (Init_space 4 :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition f_pool_push := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __295 noattr))) :: (_x, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'2, tlong) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Oeq
                 (Efield
                   (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                     (Tstruct __295 noattr)) _len tlong)
                 (Efield
                   (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                     (Tstruct __295 noattr)) _cap tlong) tint)
    (Ssequence
      (Sifthenelse (Ebinop Oeq (Evar _taken tint)
                     (Econst_int (Int.repr 2) tint) tint)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))
        Sskip)
      (Ssequence
        (Scall None
          (Evar _memcpy (Tfunction
                          ((tptr tvoid) :: (tptr tvoid) :: tulong :: nil)
                          (tptr tvoid) cc_default))
          ((Ederef
             (Ebinop Oadd (Evar _pool (tarray (tarray tint 6) 2))
               (Evar _taken tint) (tptr (tarray tint 6))) (tarray tint 6)) ::
           (Efield
             (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
               (Tstruct __295 noattr)) _items (tptr tint)) ::
           (Ebinop Omul
             (Efield
               (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                 (Tstruct __295 noattr)) _len tlong) (Esizeof tint tulong)
             tulong) :: nil))
        (Ssequence
          (Ssequence
            (Ssequence
              (Sset _t'1 (Evar _taken tint))
              (Sassign (Evar _taken tint)
                (Ebinop Oadd (Etempvar _t'1 tint)
                  (Econst_int (Int.repr 1) tint) tint)))
            (Sassign
              (Efield
                (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                  (Tstruct __295 noattr)) _items (tptr tint))
              (Ederef
                (Ebinop Oadd (Evar _pool (tarray (tarray tint 6) 2))
                  (Etempvar _t'1 tint) (tptr (tarray tint 6)))
                (tarray tint 6))))
          (Sassign
            (Efield
              (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                (Tstruct __295 noattr)) _cap tlong)
            (Econst_int (Int.repr 6) tint)))))
    Sskip)
  (Ssequence
    (Ssequence
      (Ssequence
        (Sset _t'2
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
              (Tstruct __295 noattr)) _len tlong))
        (Sassign
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
              (Tstruct __295 noattr)) _len tlong)
          (Ebinop Oadd (Etempvar _t'2 tlong) (Econst_int (Int.repr 1) tint)
            tlong)))
      (Sassign
        (Ederef
          (Ebinop Oadd
            (Efield
              (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                (Tstruct __295 noattr)) _items (tptr tint))
            (Etempvar _t'2 tlong) (tptr tint)) tint) (Etempvar _x tint)))
    (Sreturn (Some (Econst_int (Int.repr 1) tint)))))
|}.

Definition v_shared := {|
  gvar_info := (Tstruct __318 noattr);
  gvar_init := (Init_space 28 :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition f_store_push := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __295 noattr))) ::
                (_s, (tptr (Tstruct __318 noattr))) :: (_x, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'2, tlong) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Sifthenelse (Ebinop Oeq
                   (Efield
                     (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                       (Tstruct __295 noattr)) _len tlong)
                   (Efield
                     (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                       (Tstruct __295 noattr)) _cap tlong) tint)
      (Sset _t'1
        (Ecast
          (Eunop Onotbool
            (Efield
              (Ederef (Etempvar _s (tptr (Tstruct __318 noattr)))
                (Tstruct __318 noattr)) _used tint) tint) tbool))
      (Sset _t'1 (Econst_int (Int.repr 0) tint)))
    (Sifthenelse (Etempvar _t'1 tint)
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _s (tptr (Tstruct __318 noattr)))
              (Tstruct __318 noattr)) _used tint)
          (Econst_int (Int.repr 1) tint))
        (Ssequence
          (Sassign
            (Efield
              (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                (Tstruct __295 noattr)) _items (tptr tint))
            (Efield
              (Ederef (Etempvar _s (tptr (Tstruct __318 noattr)))
                (Tstruct __318 noattr)) _free (tarray tint 6)))
          (Sassign
            (Efield
              (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                (Tstruct __295 noattr)) _cap tlong)
            (Econst_int (Int.repr 6) tint))))
      Sskip))
  (Ssequence
    (Sifthenelse (Ebinop Oeq
                   (Efield
                     (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                       (Tstruct __295 noattr)) _len tlong)
                   (Efield
                     (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                       (Tstruct __295 noattr)) _cap tlong) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Ssequence
          (Sset _t'2
            (Efield
              (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                (Tstruct __295 noattr)) _len tlong))
          (Sassign
            (Efield
              (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                (Tstruct __295 noattr)) _len tlong)
            (Ebinop Oadd (Etempvar _t'2 tlong) (Econst_int (Int.repr 1) tint)
              tlong)))
        (Sassign
          (Ederef
            (Ebinop Oadd
              (Efield
                (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                  (Tstruct __295 noattr)) _items (tptr tint))
              (Etempvar _t'2 tlong) (tptr tint)) tint) (Etempvar _x tint)))
      (Sreturn (Some (Econst_int (Int.repr 1) tint))))))
|}.

Definition f_ok_empty := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __295 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _small_init (Tfunction ((tptr (Tstruct __295 noattr)) :: nil) tvoid
                        cc_default))
    ((Eaddrof (Evar _v (Tstruct __295 noattr)) (tptr (Tstruct __295 noattr))) ::
     nil))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition f_ok_full := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __295 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _small_init (Tfunction ((tptr (Tstruct __295 noattr)) :: nil) tvoid
                        cc_default))
    ((Eaddrof (Evar _v (Tstruct __295 noattr)) (tptr (Tstruct __295 noattr))) ::
     nil))
  (Ssequence
    (Scall None
      (Evar _small_push (Tfunction
                          ((tptr (Tstruct __295 noattr)) :: tint :: nil) tint
                          cc_default))
      ((Eaddrof (Evar _v (Tstruct __295 noattr))
         (tptr (Tstruct __295 noattr))) :: (Econst_int (Int.repr 1) tint) ::
       nil))
    (Ssequence
      (Scall None
        (Evar _small_push (Tfunction
                            ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                            tint cc_default))
        ((Eaddrof (Evar _v (Tstruct __295 noattr))
           (tptr (Tstruct __295 noattr))) ::
         (Econst_int (Int.repr 2) tint) :: nil))
      (Ssequence
        (Scall None
          (Evar _small_push (Tfunction
                              ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                              tint cc_default))
          ((Eaddrof (Evar _v (Tstruct __295 noattr))
             (tptr (Tstruct __295 noattr))) ::
           (Econst_int (Int.repr 3) tint) :: nil))
        (Sreturn (Some (Ebinop Oadd
                         (Ederef
                           (Ebinop Oadd
                             (Efield (Evar _v (Tstruct __295 noattr)) _items
                               (tptr tint)) (Econst_int (Int.repr 0) tint)
                             (tptr tint)) tint)
                         (Ederef
                           (Ebinop Oadd
                             (Efield (Evar _v (Tstruct __295 noattr)) _items
                               (tptr tint)) (Econst_int (Int.repr 2) tint)
                             (tptr tint)) tint) tint)))))))
|}.

Definition f_ok_loop := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __295 noattr)) :: nil);
  fn_temps := ((_i, tint) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _small_init (Tfunction ((tptr (Tstruct __295 noattr)) :: nil) tvoid
                        cc_default))
    ((Eaddrof (Evar _v (Tstruct __295 noattr)) (tptr (Tstruct __295 noattr))) ::
     nil))
  (Ssequence
    (Ssequence
      (Sset _i (Econst_int (Int.repr 0) tint))
      (Sloop
        (Ssequence
          (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                         (Econst_int (Int.repr 3) tint) tint)
            Sskip
            Sbreak)
          (Ssequence
            (Scall (Some _t'1)
              (Evar _small_push (Tfunction
                                  ((tptr (Tstruct __295 noattr)) :: tint ::
                                   nil) tint cc_default))
              ((Eaddrof (Evar _v (Tstruct __295 noattr))
                 (tptr (Tstruct __295 noattr))) :: (Etempvar _i tint) :: nil))
            (Sifthenelse (Eunop Onotbool (Etempvar _t'1 tint) tint)
              (Sreturn (Some (Econst_int (Int.repr 1) tint)))
              Sskip)))
        (Sset _i
          (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
            tint))))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_ok_copied := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __295 noattr)) :: (_w, (Tstruct __295 noattr)) ::
              nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _small_init (Tfunction ((tptr (Tstruct __295 noattr)) :: nil) tvoid
                        cc_default))
    ((Eaddrof (Evar _v (Tstruct __295 noattr)) (tptr (Tstruct __295 noattr))) ::
     nil))
  (Ssequence
    (Scall None
      (Evar _small_push (Tfunction
                          ((tptr (Tstruct __295 noattr)) :: tint :: nil) tint
                          cc_default))
      ((Eaddrof (Evar _v (Tstruct __295 noattr))
         (tptr (Tstruct __295 noattr))) :: (Econst_int (Int.repr 1) tint) ::
       nil))
    (Ssequence
      (Sassign (Evar _w (Tstruct __295 noattr))
        (Evar _v (Tstruct __295 noattr)))
      (Ssequence
        (Sassign (Efield (Evar _w (Tstruct __295 noattr)) _items (tptr tint))
          (Efield (Evar _w (Tstruct __295 noattr)) _first (tarray tint 3)))
        (Ssequence
          (Scall None
            (Evar _small_push (Tfunction
                                ((tptr (Tstruct __295 noattr)) :: tint ::
                                 nil) tint cc_default))
            ((Eaddrof (Evar _w (Tstruct __295 noattr))
               (tptr (Tstruct __295 noattr))) ::
             (Econst_int (Int.repr 2) tint) :: nil))
          (Ssequence
            (Scall None
              (Evar _small_push (Tfunction
                                  ((tptr (Tstruct __295 noattr)) :: tint ::
                                   nil) tint cc_default))
              ((Eaddrof (Evar _w (Tstruct __295 noattr))
                 (tptr (Tstruct __295 noattr))) ::
               (Econst_int (Int.repr 3) tint) :: nil))
            (Sreturn (Some (Ecast
                             (Efield (Evar _w (Tstruct __295 noattr)) _len
                               tlong) tint)))))))))
|}.

Definition f_ok_condition := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __295 noattr)) :: nil);
  fn_temps := ((_r, tint) :: (_t'2, tint) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Sset _r (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Scall None
      (Evar _small_init (Tfunction ((tptr (Tstruct __295 noattr)) :: nil)
                          tvoid cc_default))
      ((Eaddrof (Evar _v (Tstruct __295 noattr))
         (tptr (Tstruct __295 noattr))) :: nil))
    (Ssequence
      (Scall None
        (Evar _small_push (Tfunction
                            ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                            tint cc_default))
        ((Eaddrof (Evar _v (Tstruct __295 noattr))
           (tptr (Tstruct __295 noattr))) ::
         (Econst_int (Int.repr 5) tint) :: nil))
      (Ssequence
        (Scall None
          (Evar _small_push (Tfunction
                              ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                              tint cc_default))
          ((Eaddrof (Evar _v (Tstruct __295 noattr))
             (tptr (Tstruct __295 noattr))) ::
           (Econst_int (Int.repr 6) tint) :: nil))
        (Ssequence
          (Sswitch (Ederef
                     (Ebinop Oadd
                       (Efield (Evar _v (Tstruct __295 noattr)) _items
                         (tptr tint)) (Econst_int (Int.repr 1) tint)
                       (tptr tint)) tint)
            (LScons (Some 6)
              (Ssequence
                (Ssequence
                  (Scall (Some _t'1)
                    (Evar _small_push (Tfunction
                                        ((tptr (Tstruct __295 noattr)) ::
                                         tint :: nil) tint cc_default))
                    ((Eaddrof (Evar _v (Tstruct __295 noattr))
                       (tptr (Tstruct __295 noattr))) ::
                     (Econst_int (Int.repr 7) tint) :: nil))
                  (Sset _r (Etempvar _t'1 tint)))
                Sbreak)
              (LScons None
                (Sloop
                  (Ssequence
                    (Ssequence
                      (Scall (Some _t'2)
                        (Evar _small_push (Tfunction
                                            ((tptr (Tstruct __295 noattr)) ::
                                             tint :: nil) tint cc_default))
                        ((Eaddrof (Evar _v (Tstruct __295 noattr))
                           (tptr (Tstruct __295 noattr))) ::
                         (Econst_int (Int.repr 8) tint) :: nil))
                      (Sifthenelse (Etempvar _t'2 tint) Sskip Sbreak))
                    (Sset _r
                      (Ebinop Oadd (Etempvar _r tint)
                        (Econst_int (Int.repr 1) tint) tint)))
                  Sskip)
                LSnil)))
          (Sreturn (Some (Etempvar _r tint))))))))
|}.

Definition f_ok_removed := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __295 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _small_init (Tfunction ((tptr (Tstruct __295 noattr)) :: nil) tvoid
                        cc_default))
    ((Eaddrof (Evar _v (Tstruct __295 noattr)) (tptr (Tstruct __295 noattr))) ::
     nil))
  (Ssequence
    (Scall None
      (Evar _small_push (Tfunction
                          ((tptr (Tstruct __295 noattr)) :: tint :: nil) tint
                          cc_default))
      ((Eaddrof (Evar _v (Tstruct __295 noattr))
         (tptr (Tstruct __295 noattr))) :: (Econst_int (Int.repr 1) tint) ::
       nil))
    (Ssequence
      (Scall None
        (Evar _small_push (Tfunction
                            ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                            tint cc_default))
        ((Eaddrof (Evar _v (Tstruct __295 noattr))
           (tptr (Tstruct __295 noattr))) ::
         (Econst_int (Int.repr 2) tint) :: nil))
      (Ssequence
        (Scall None
          (Evar _small_remove (Tfunction
                                ((tptr (Tstruct __295 noattr)) :: tlong ::
                                 nil) tvoid cc_default))
          ((Eaddrof (Evar _v (Tstruct __295 noattr))
             (tptr (Tstruct __295 noattr))) ::
           (Econst_int (Int.repr 0) tint) :: nil))
        (Sreturn (Some (Ederef
                         (Ebinop Oadd
                           (Efield (Evar _v (Tstruct __295 noattr)) _items
                             (tptr tint)) (Econst_int (Int.repr 0) tint)
                           (tptr tint)) tint)))))))
|}.

Definition f_leak_own_store := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __295 noattr)) :: (_s, (Tstruct __318 noattr)) ::
              nil);
  fn_temps := ((_i, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _small_init (Tfunction ((tptr (Tstruct __295 noattr)) :: nil) tvoid
                        cc_default))
    ((Eaddrof (Evar _v (Tstruct __295 noattr)) (tptr (Tstruct __295 noattr))) ::
     nil))
  (Ssequence
    (Sassign (Efield (Evar _s (Tstruct __318 noattr)) _used tint)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Ssequence
        (Sset _i (Econst_int (Int.repr 0) tint))
        (Sloop
          (Ssequence
            (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                           (Econst_int (Int.repr 4) tint) tint)
              Sskip
              Sbreak)
            (Scall None
              (Evar _store_push (Tfunction
                                  ((tptr (Tstruct __295 noattr)) ::
                                   (tptr (Tstruct __318 noattr)) :: tint ::
                                   nil) tint cc_default))
              ((Eaddrof (Evar _v (Tstruct __295 noattr))
                 (tptr (Tstruct __295 noattr))) ::
               (Eaddrof (Evar _s (Tstruct __318 noattr))
                 (tptr (Tstruct __318 noattr))) :: (Etempvar _i tint) :: nil)))
          (Sset _i
            (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
              tint))))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_leak_one_more := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __295 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _small_init (Tfunction ((tptr (Tstruct __295 noattr)) :: nil) tvoid
                        cc_default))
    ((Eaddrof (Evar _v (Tstruct __295 noattr)) (tptr (Tstruct __295 noattr))) ::
     nil))
  (Ssequence
    (Scall None
      (Evar _small_push (Tfunction
                          ((tptr (Tstruct __295 noattr)) :: tint :: nil) tint
                          cc_default))
      ((Eaddrof (Evar _v (Tstruct __295 noattr))
         (tptr (Tstruct __295 noattr))) :: (Econst_int (Int.repr 1) tint) ::
       nil))
    (Ssequence
      (Scall None
        (Evar _small_push (Tfunction
                            ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                            tint cc_default))
        ((Eaddrof (Evar _v (Tstruct __295 noattr))
           (tptr (Tstruct __295 noattr))) ::
         (Econst_int (Int.repr 2) tint) :: nil))
      (Ssequence
        (Scall None
          (Evar _small_push (Tfunction
                              ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                              tint cc_default))
          ((Eaddrof (Evar _v (Tstruct __295 noattr))
             (tptr (Tstruct __295 noattr))) ::
           (Econst_int (Int.repr 3) tint) :: nil))
        (Ssequence
          (Scall None
            (Evar _small_push (Tfunction
                                ((tptr (Tstruct __295 noattr)) :: tint ::
                                 nil) tint cc_default))
            ((Eaddrof (Evar _v (Tstruct __295 noattr))
               (tptr (Tstruct __295 noattr))) ::
             (Econst_int (Int.repr 4) tint) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_leak_loop := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __295 noattr)) :: nil);
  fn_temps := ((_i, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _small_init (Tfunction ((tptr (Tstruct __295 noattr)) :: nil) tvoid
                        cc_default))
    ((Eaddrof (Evar _v (Tstruct __295 noattr)) (tptr (Tstruct __295 noattr))) ::
     nil))
  (Ssequence
    (Ssequence
      (Sset _i (Econst_int (Int.repr 0) tint))
      (Sloop
        (Ssequence
          (Sifthenelse (Ebinop Ole (Etempvar _i tint)
                         (Econst_int (Int.repr 3) tint) tint)
            Sskip
            Sbreak)
          (Scall None
            (Evar _small_push (Tfunction
                                ((tptr (Tstruct __295 noattr)) :: tint ::
                                 nil) tint cc_default))
            ((Eaddrof (Evar _v (Tstruct __295 noattr))
               (tptr (Tstruct __295 noattr))) :: (Etempvar _i tint) :: nil)))
        (Sset _i
          (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
            tint))))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_leak_unknown := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __295 noattr)) :: nil);
  fn_temps := ((_n, tint) :: (_i, tint) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1) (Evar _rand (Tfunction nil tint cc_default)) nil)
    (Sset _n (Etempvar _t'1 tint)))
  (Ssequence
    (Scall None
      (Evar _small_init (Tfunction ((tptr (Tstruct __295 noattr)) :: nil)
                          tvoid cc_default))
      ((Eaddrof (Evar _v (Tstruct __295 noattr))
         (tptr (Tstruct __295 noattr))) :: nil))
    (Ssequence
      (Ssequence
        (Sset _i (Econst_int (Int.repr 0) tint))
        (Sloop
          (Ssequence
            (Sifthenelse (Ebinop Olt (Etempvar _i tint) (Etempvar _n tint)
                           tint)
              Sskip
              Sbreak)
            (Scall None
              (Evar _small_push (Tfunction
                                  ((tptr (Tstruct __295 noattr)) :: tint ::
                                   nil) tint cc_default))
              ((Eaddrof (Evar _v (Tstruct __295 noattr))
                 (tptr (Tstruct __295 noattr))) :: (Etempvar _i tint) :: nil)))
          (Sset _i
            (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
              tint))))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_leak_after_remove := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __295 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _small_init (Tfunction ((tptr (Tstruct __295 noattr)) :: nil) tvoid
                        cc_default))
    ((Eaddrof (Evar _v (Tstruct __295 noattr)) (tptr (Tstruct __295 noattr))) ::
     nil))
  (Ssequence
    (Scall None
      (Evar _small_push (Tfunction
                          ((tptr (Tstruct __295 noattr)) :: tint :: nil) tint
                          cc_default))
      ((Eaddrof (Evar _v (Tstruct __295 noattr))
         (tptr (Tstruct __295 noattr))) :: (Econst_int (Int.repr 1) tint) ::
       nil))
    (Ssequence
      (Scall None
        (Evar _small_push (Tfunction
                            ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                            tint cc_default))
        ((Eaddrof (Evar _v (Tstruct __295 noattr))
           (tptr (Tstruct __295 noattr))) ::
         (Econst_int (Int.repr 2) tint) :: nil))
      (Ssequence
        (Scall None
          (Evar _small_push (Tfunction
                              ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                              tint cc_default))
          ((Eaddrof (Evar _v (Tstruct __295 noattr))
             (tptr (Tstruct __295 noattr))) ::
           (Econst_int (Int.repr 3) tint) :: nil))
        (Ssequence
          (Scall None
            (Evar _small_remove (Tfunction
                                  ((tptr (Tstruct __295 noattr)) :: tlong ::
                                   nil) tvoid cc_default))
            ((Eaddrof (Evar _v (Tstruct __295 noattr))
               (tptr (Tstruct __295 noattr))) ::
             (Econst_int (Int.repr 0) tint) :: nil))
          (Ssequence
            (Scall None
              (Evar _small_push (Tfunction
                                  ((tptr (Tstruct __295 noattr)) :: tint ::
                                   nil) tint cc_default))
              ((Eaddrof (Evar _v (Tstruct __295 noattr))
                 (tptr (Tstruct __295 noattr))) ::
               (Econst_int (Int.repr 4) tint) :: nil))
            (Ssequence
              (Scall None
                (Evar _small_push (Tfunction
                                    ((tptr (Tstruct __295 noattr)) :: tint ::
                                     nil) tint cc_default))
                ((Eaddrof (Evar _v (Tstruct __295 noattr))
                   (tptr (Tstruct __295 noattr))) ::
                 (Econst_int (Int.repr 5) tint) :: nil))
              (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))))
|}.

Definition f_leak_pool := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __295 noattr)) :: nil);
  fn_temps := ((_i, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _small_init (Tfunction ((tptr (Tstruct __295 noattr)) :: nil) tvoid
                        cc_default))
    ((Eaddrof (Evar _v (Tstruct __295 noattr)) (tptr (Tstruct __295 noattr))) ::
     nil))
  (Ssequence
    (Ssequence
      (Sset _i (Econst_int (Int.repr 0) tint))
      (Sloop
        (Ssequence
          (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                         (Econst_int (Int.repr 4) tint) tint)
            Sskip
            Sbreak)
          (Scall None
            (Evar _pool_push (Tfunction
                               ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                               tint cc_default))
            ((Eaddrof (Evar _v (Tstruct __295 noattr))
               (tptr (Tstruct __295 noattr))) :: (Etempvar _i tint) :: nil)))
        (Sset _i
          (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
            tint))))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_leak_shared := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __295 noattr)) :: nil);
  fn_temps := ((_i, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _small_init (Tfunction ((tptr (Tstruct __295 noattr)) :: nil) tvoid
                        cc_default))
    ((Eaddrof (Evar _v (Tstruct __295 noattr)) (tptr (Tstruct __295 noattr))) ::
     nil))
  (Ssequence
    (Ssequence
      (Sset _i (Econst_int (Int.repr 0) tint))
      (Sloop
        (Ssequence
          (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                         (Econst_int (Int.repr 4) tint) tint)
            Sskip
            Sbreak)
          (Scall None
            (Evar _store_push (Tfunction
                                ((tptr (Tstruct __295 noattr)) ::
                                 (tptr (Tstruct __318 noattr)) :: tint ::
                                 nil) tint cc_default))
            ((Eaddrof (Evar _v (Tstruct __295 noattr))
               (tptr (Tstruct __295 noattr))) ::
             (Eaddrof (Evar _shared (Tstruct __318 noattr))
               (tptr (Tstruct __318 noattr))) :: (Etempvar _i tint) :: nil)))
        (Sset _i
          (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
            tint))))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_realloc_push := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __295 noattr))) :: (_x, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tint)) :: (_t'3, tlong) :: (_t'2, (tptr tvoid)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Oeq
                 (Efield
                   (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                     (Tstruct __295 noattr)) _len tlong)
                 (Efield
                   (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                     (Tstruct __295 noattr)) _cap tlong) tint)
    (Ssequence
      (Ssequence
        (Ssequence
          (Sifthenelse (Ebinop Oeq
                         (Efield
                           (Ederef
                             (Etempvar _v (tptr (Tstruct __295 noattr)))
                             (Tstruct __295 noattr)) _items (tptr tint))
                         (Efield
                           (Ederef
                             (Etempvar _v (tptr (Tstruct __295 noattr)))
                             (Tstruct __295 noattr)) _first (tarray tint 3))
                         tint)
            (Sset _t'1
              (Ecast (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                (tptr tvoid)))
            (Sset _t'1
              (Ecast
                (Efield
                  (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                    (Tstruct __295 noattr)) _items (tptr tint)) (tptr tvoid))))
          (Scall (Some _t'2)
            (Evar _realloc (Tfunction ((tptr tvoid) :: tulong :: nil)
                             (tptr tvoid) cc_default))
            ((Etempvar _t'1 (tptr tvoid)) ::
             (Ebinop Omul
               (Ebinop Omul (Econst_int (Int.repr 2) tint)
                 (Efield
                   (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                     (Tstruct __295 noattr)) _cap tlong) tlong)
               (Esizeof tint tulong) tulong) :: nil)))
        (Sset _p (Etempvar _t'2 (tptr tvoid))))
      (Ssequence
        (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tint)) tint)
          (Sreturn (Some (Econst_int (Int.repr 0) tint)))
          Sskip)
        (Ssequence
          (Sassign
            (Efield
              (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                (Tstruct __295 noattr)) _items (tptr tint))
            (Etempvar _p (tptr tint)))
          (Sassign
            (Efield
              (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                (Tstruct __295 noattr)) _cap tlong)
            (Ebinop Omul
              (Efield
                (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                  (Tstruct __295 noattr)) _cap tlong)
              (Econst_int (Int.repr 2) tint) tlong)))))
    Sskip)
  (Ssequence
    (Ssequence
      (Ssequence
        (Sset _t'3
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
              (Tstruct __295 noattr)) _len tlong))
        (Sassign
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
              (Tstruct __295 noattr)) _len tlong)
          (Ebinop Oadd (Etempvar _t'3 tlong) (Econst_int (Int.repr 1) tint)
            tlong)))
      (Sassign
        (Ederef
          (Ebinop Oadd
            (Efield
              (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                (Tstruct __295 noattr)) _items (tptr tint))
            (Etempvar _t'3 tlong) (tptr tint)) tint) (Etempvar _x tint)))
    (Sreturn (Some (Econst_int (Int.repr 1) tint)))))
|}.

Definition f_leak_realloc := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __295 noattr)) :: nil);
  fn_temps := ((_i, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _small_init (Tfunction ((tptr (Tstruct __295 noattr)) :: nil) tvoid
                        cc_default))
    ((Eaddrof (Evar _v (Tstruct __295 noattr)) (tptr (Tstruct __295 noattr))) ::
     nil))
  (Ssequence
    (Ssequence
      (Sset _i (Econst_int (Int.repr 0) tint))
      (Sloop
        (Ssequence
          (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                         (Econst_int (Int.repr 4) tint) tint)
            Sskip
            Sbreak)
          (Scall None
            (Evar _realloc_push (Tfunction
                                  ((tptr (Tstruct __295 noattr)) :: tint ::
                                   nil) tint cc_default))
            ((Eaddrof (Evar _v (Tstruct __295 noattr))
               (tptr (Tstruct __295 noattr))) :: (Etempvar _i tint) :: nil)))
        (Sset _i
          (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
            tint))))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_wrong_long := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __295 noattr)) :: nil);
  fn_temps := ((_s, tint) :: (_i, tint) :: nil);
  fn_body :=
(Ssequence
  (Sset _s (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Scall None
      (Evar _small_init (Tfunction ((tptr (Tstruct __295 noattr)) :: nil)
                          tvoid cc_default))
      ((Eaddrof (Evar _v (Tstruct __295 noattr))
         (tptr (Tstruct __295 noattr))) :: nil))
    (Ssequence
      (Ssequence
        (Sset _i (Econst_int (Int.repr 0) tint))
        (Sloop
          (Ssequence
            (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                           (Econst_int (Int.repr 2000) tint) tint)
              Sskip
              Sbreak)
            (Sset _s
              (Ebinop Oadd (Etempvar _s tint)
                (Ebinop Oand (Etempvar _i tint)
                  (Econst_int (Int.repr 1) tint) tint) tint)))
          (Sset _i
            (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
              tint))))
      (Ssequence
        (Scall None
          (Evar _small_push (Tfunction
                              ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                              tint cc_default))
          ((Eaddrof (Evar _v (Tstruct __295 noattr))
             (tptr (Tstruct __295 noattr))) :: (Etempvar _s tint) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_wrong_moved_back := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __295 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _small_init (Tfunction ((tptr (Tstruct __295 noattr)) :: nil) tvoid
                        cc_default))
    ((Eaddrof (Evar _v (Tstruct __295 noattr)) (tptr (Tstruct __295 noattr))) ::
     nil))
  (Ssequence
    (Scall None
      (Evar _small_push (Tfunction
                          ((tptr (Tstruct __295 noattr)) :: tint :: nil) tint
                          cc_default))
      ((Eaddrof (Evar _v (Tstruct __295 noattr))
         (tptr (Tstruct __295 noattr))) :: (Econst_int (Int.repr 1) tint) ::
       nil))
    (Ssequence
      (Scall None
        (Evar _small_push (Tfunction
                            ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                            tint cc_default))
        ((Eaddrof (Evar _v (Tstruct __295 noattr))
           (tptr (Tstruct __295 noattr))) ::
         (Econst_int (Int.repr 2) tint) :: nil))
      (Ssequence
        (Scall None
          (Evar _small_push (Tfunction
                              ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                              tint cc_default))
          ((Eaddrof (Evar _v (Tstruct __295 noattr))
             (tptr (Tstruct __295 noattr))) ::
           (Econst_int (Int.repr 3) tint) :: nil))
        (Ssequence
          (Scall None
            (Evar _small_push (Tfunction
                                ((tptr (Tstruct __295 noattr)) :: tint ::
                                 nil) tint cc_default))
            ((Eaddrof (Evar _v (Tstruct __295 noattr))
               (tptr (Tstruct __295 noattr))) ::
             (Econst_int (Int.repr 4) tint) :: nil))
          (Ssequence
            (Scall None
              (Evar _small_free (Tfunction
                                  ((tptr (Tstruct __295 noattr)) :: nil)
                                  tvoid cc_default))
              ((Eaddrof (Evar _v (Tstruct __295 noattr))
                 (tptr (Tstruct __295 noattr))) :: nil))
            (Ssequence
              (Scall None
                (Evar _small_push (Tfunction
                                    ((tptr (Tstruct __295 noattr)) :: tint ::
                                     nil) tint cc_default))
                ((Eaddrof (Evar _v (Tstruct __295 noattr))
                   (tptr (Tstruct __295 noattr))) ::
                 (Econst_int (Int.repr 5) tint) :: nil))
              (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))))
|}.

Definition v_bytes := {|
  gvar_info := (tarray tschar 8);
  gvar_init := (Init_space 8 :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition f_from_pool := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Oeq (Etempvar _n tint) (Econst_int (Int.repr 0) tint)
                 tint)
    (Sset _t'1
      (Ecast
        (Ebinop Oadd (Evar _bytes (tarray tschar 8))
          (Econst_int (Int.repr 0) tint) (tptr tschar)) (tptr tvoid)))
    (Ssequence
      (Scall (Some _t'2)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Etempvar _n tint) :: nil))
      (Sset _t'1 (Ecast (Etempvar _t'2 (tptr tvoid)) (tptr tvoid)))))
  (Sreturn (Some (Etempvar _t'1 (tptr tvoid)))))
|}.

Definition f_leak_from_pool := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _from_pool (Tfunction (tint :: nil) (tptr tschar) cc_default))
      ((Econst_int (Int.repr 0) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tschar))))
  (Sreturn (Some (Ebinop One (Etempvar _p (tptr tschar))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint))))
|}.

Definition f_main := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1) (Evar _ok_empty (Tfunction nil tint cc_default)) nil)
    (Sreturn (Some (Etempvar _t'1 tint))))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition composites : list composite_definition :=
(Composite __295 Struct
   (Member_plain _items (tptr tint) :: Member_plain _len tlong ::
    Member_plain _cap tlong :: Member_plain _first (tarray tint 3) :: nil)
   noattr ::
 Composite __318 Struct
   (Member_plain _free (tarray tint 6) :: Member_plain _used tint :: nil)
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
 (_rand,
   Gfun(External (EF_external "rand" (mksignature nil AST.Xint cc_default))
     nil tint cc_default)) ::
 (_malloc, Gfun(External EF_malloc (tulong :: nil) (tptr tvoid) cc_default)) ::
 (_realloc,
   Gfun(External (EF_external "realloc"
                   (mksignature (AST.Xptr :: AST.Xlong :: nil) AST.Xptr
                     cc_default)) ((tptr tvoid) :: tulong :: nil)
     (tptr tvoid) cc_default)) ::
 (_free, Gfun(External EF_free ((tptr tvoid) :: nil) tvoid cc_default)) ::
 (_memcpy,
   Gfun(External (EF_external "memcpy"
                   (mksignature (AST.Xptr :: AST.Xptr :: AST.Xlong :: nil)
                     AST.Xptr cc_default))
     ((tptr tvoid) :: (tptr tvoid) :: tulong :: nil) (tptr tvoid)
     cc_default)) ::
 (_memmove,
   Gfun(External (EF_external "memmove"
                   (mksignature (AST.Xptr :: AST.Xptr :: AST.Xlong :: nil)
                     AST.Xptr cc_default))
     ((tptr tvoid) :: (tptr tvoid) :: tulong :: nil) (tptr tvoid)
     cc_default)) :: (_small_init, Gfun(Internal f_small_init)) ::
 (_small_push, Gfun(Internal f_small_push)) ::
 (_small_remove, Gfun(Internal f_small_remove)) ::
 (_small_free, Gfun(Internal f_small_free)) :: (_pool, Gvar v_pool) ::
 (_taken, Gvar v_taken) :: (_pool_push, Gfun(Internal f_pool_push)) ::
 (_shared, Gvar v_shared) :: (_store_push, Gfun(Internal f_store_push)) ::
 (_ok_empty, Gfun(Internal f_ok_empty)) ::
 (_ok_full, Gfun(Internal f_ok_full)) ::
 (_ok_loop, Gfun(Internal f_ok_loop)) ::
 (_ok_copied, Gfun(Internal f_ok_copied)) ::
 (_ok_condition, Gfun(Internal f_ok_condition)) ::
 (_ok_removed, Gfun(Internal f_ok_removed)) ::
 (_leak_own_store, Gfun(Internal f_leak_own_store)) ::
 (_leak_one_more, Gfun(Internal f_leak_one_more)) ::
 (_leak_loop, Gfun(Internal f_leak_loop)) ::
 (_leak_unknown, Gfun(Internal f_leak_unknown)) ::
 (_leak_after_remove, Gfun(Internal f_leak_after_remove)) ::
 (_leak_pool, Gfun(Internal f_leak_pool)) ::
 (_leak_shared, Gfun(Internal f_leak_shared)) ::
 (_realloc_push, Gfun(Internal f_realloc_push)) ::
 (_leak_realloc, Gfun(Internal f_leak_realloc)) ::
 (_wrong_long, Gfun(Internal f_wrong_long)) ::
 (_wrong_moved_back, Gfun(Internal f_wrong_moved_back)) ::
 (_bytes, Gvar v_bytes) :: (_from_pool, Gfun(Internal f_from_pool)) ::
 (_leak_from_pool, Gfun(Internal f_leak_from_pool)) ::
 (_main, Gfun(Internal f_main)) :: nil).

Definition public_idents : list ident :=
(_main :: _leak_from_pool :: _from_pool :: _wrong_moved_back ::
 _wrong_long :: _leak_realloc :: _realloc_push :: _leak_shared ::
 _leak_pool :: _leak_after_remove :: _leak_unknown :: _leak_loop ::
 _leak_one_more :: _leak_own_store :: _ok_removed :: _ok_condition ::
 _ok_copied :: _ok_loop :: _ok_full :: _ok_empty :: _store_push ::
 _pool_push :: _small_free :: _small_remove :: _small_push :: _small_init ::
 _memmove :: _memcpy :: _free :: _realloc :: _malloc :: _rand ::
 ___builtin_debug :: ___builtin_write32_reversed ::
 ___builtin_write16_reversed :: ___builtin_read32_reversed ::
 ___builtin_read16_reversed :: ___builtin_fnmsub :: ___builtin_fnmadd ::
 ___builtin_fmsub :: ___builtin_fmadd :: ___builtin_fmin ::
 ___builtin_fmax :: ___builtin_expect :: ___builtin_unreachable ::
 ___builtin_va_end :: ___builtin_va_copy :: ___builtin_va_arg ::
 ___builtin_va_start :: ___builtin_membar :: ___builtin_annot_intval ::
 ___builtin_annot :: ___builtin_sel :: ___builtin_memcpy_aligned ::
 ___builtin_sqrt :: ___builtin_fsqrt :: ___builtin_fabsf ::
 ___builtin_fabs :: ___builtin_ctzll :: ___builtin_ctzl :: ___builtin_ctz ::
 ___builtin_clzll :: ___builtin_clzl :: ___builtin_clz ::
 ___builtin_bswap16 :: ___builtin_bswap32 :: ___builtin_bswap ::
 ___builtin_bswap64 :: ___builtin_ais_annot :: ___compcert_i64_umulh ::
 ___compcert_i64_smulh :: ___compcert_i64_sar :: ___compcert_i64_shr ::
 ___compcert_i64_shl :: ___compcert_i64_umod :: ___compcert_i64_smod ::
 ___compcert_i64_udiv :: ___compcert_i64_sdiv :: ___compcert_i64_utof ::
 ___compcert_i64_stof :: ___compcert_i64_utod :: ___compcert_i64_stod ::
 ___compcert_i64_dtou :: ___compcert_i64_dtos :: ___compcert_va_composite ::
 ___compcert_va_float64 :: ___compcert_va_int64 :: ___compcert_va_int32 ::
 nil).

Definition prog : Clight.program := 
  mkprogram composites global_definitions public_idents _main Logic.I.


