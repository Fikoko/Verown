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
  Definition source_file := "renewing.c".
  Definition normalized := false.
End Info.

Definition __295 : ident := $"_295".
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
Definition _bad_detach : ident := $"bad_detach".
Definition _bad_loop : ident := $"bad_loop".
Definition _bad_push_leaks : ident := $"bad_push_leaks".
Definition _bad_push_sometimes : ident := $"bad_push_sometimes".
Definition _bad_realloc : ident := $"bad_realloc".
Definition _bad_replace_forgets : ident := $"bad_replace_forgets".
Definition _bad_replace_misled : ident := $"bad_replace_misled".
Definition _bad_replace_returns : ident := $"bad_replace_returns".
Definition _cap : ident := $"cap".
Definition _data : ident := $"data".
Definition _detach : ident := $"detach".
Definition _free : ident := $"free".
Definition _i : ident := $"i".
Definition _items : ident := $"items".
Definition _len : ident := $"len".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _memcpy : ident := $"memcpy".
Definition _n : ident := $"n".
Definition _ok_main : ident := $"ok_main".
Definition _old : ident := $"old".
Definition _push : ident := $"push".
Definition _push_all : ident := $"push_all".
Definition _realloc : ident := $"realloc".
Definition _replace : ident := $"replace".
Definition _reserve : ident := $"reserve".
Definition _resize : ident := $"resize".
Definition _size : ident := $"size".
Definition _v : ident := $"v".
Definition _vec_free : ident := $"vec_free".
Definition _vec_init : ident := $"vec_init".
Definition _x : ident := $"x".
Definition _t'1 : ident := 128%positive.

Definition f_push := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __295 noattr))) :: (_x, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_data, (tptr tint)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Oeq
                 (Efield
                   (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                     (Tstruct __295 noattr)) _len tulong)
                 (Efield
                   (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                     (Tstruct __295 noattr)) _cap tulong) tint)
    (Ssequence
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Ebinop Omul
             (Ebinop Omul (Econst_int (Int.repr 2) tint)
               (Efield
                 (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                   (Tstruct __295 noattr)) _cap tulong) tulong)
             (Esizeof tint tulong) tulong) :: nil))
        (Sset _data (Etempvar _t'1 (tptr tvoid))))
      (Ssequence
        (Sifthenelse (Eunop Onotbool (Etempvar _data (tptr tint)) tint)
          (Sreturn (Some (Econst_int (Int.repr 0) tint)))
          Sskip)
        (Ssequence
          (Scall None
            (Evar _memcpy (Tfunction
                            ((tptr tvoid) :: (tptr tvoid) :: tulong :: nil)
                            (tptr tvoid) cc_default))
            ((Etempvar _data (tptr tint)) ::
             (Efield
               (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                 (Tstruct __295 noattr)) _data (tptr tint)) ::
             (Ebinop Omul
               (Efield
                 (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                   (Tstruct __295 noattr)) _len tulong) (Esizeof tint tulong)
               tulong) :: nil))
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Efield
                 (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                   (Tstruct __295 noattr)) _data (tptr tint)) :: nil))
            (Ssequence
              (Sassign
                (Efield
                  (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                    (Tstruct __295 noattr)) _data (tptr tint))
                (Etempvar _data (tptr tint)))
              (Sassign
                (Efield
                  (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                    (Tstruct __295 noattr)) _cap tulong)
                (Ebinop Omul (Econst_int (Int.repr 2) tint)
                  (Efield
                    (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                      (Tstruct __295 noattr)) _cap tulong) tulong)))))))
    Sskip)
  (Ssequence
    (Sassign
      (Ederef
        (Ebinop Oadd
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
              (Tstruct __295 noattr)) _data (tptr tint))
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
              (Tstruct __295 noattr)) _len tulong) (tptr tint)) tint)
      (Etempvar _x tint))
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
            (Tstruct __295 noattr)) _len tulong)
        (Ebinop Oadd
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
              (Tstruct __295 noattr)) _len tulong)
          (Econst_int (Int.repr 1) tint) tulong))
      (Sreturn (Some (Econst_int (Int.repr 1) tint))))))
|}.

Definition f_push_all := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __295 noattr))) ::
                (_items, (tptr tint)) :: (_n, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_i, tulong) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Sset _i (Ecast (Econst_int (Int.repr 0) tint) tulong))
    (Sloop
      (Ssequence
        (Sifthenelse (Ebinop Olt (Etempvar _i tulong) (Etempvar _n tulong)
                       tint)
          Sskip
          Sbreak)
        (Ssequence
          (Scall (Some _t'1)
            (Evar _push (Tfunction
                          ((tptr (Tstruct __295 noattr)) :: tint :: nil) tint
                          cc_default))
            ((Etempvar _v (tptr (Tstruct __295 noattr))) ::
             (Ederef
               (Ebinop Oadd (Etempvar _items (tptr tint))
                 (Etempvar _i tulong) (tptr tint)) tint) :: nil))
          (Sifthenelse (Eunop Onotbool (Etempvar _t'1 tint) tint)
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))
            Sskip)))
      (Sset _i
        (Ebinop Oadd (Etempvar _i tulong) (Econst_int (Int.repr 1) tint)
          tulong))))
  (Sreturn (Some (Econst_int (Int.repr 1) tint))))
|}.

Definition f_resize := {|
  fn_return := (tptr tvoid);
  fn_callconv := cc_default;
  fn_params := ((_old, (tptr tvoid)) :: (_n, tulong) :: (_size, tulong) ::
                nil);
  fn_vars := nil;
  fn_temps := ((_data, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Etempvar _size tulong) :: nil))
    (Sset _data (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _data (tptr tvoid)) tint)
      (Sreturn (Some (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))))
      Sskip)
    (Ssequence
      (Sifthenelse (Etempvar _old (tptr tvoid))
        (Scall None
          (Evar _memcpy (Tfunction
                          ((tptr tvoid) :: (tptr tvoid) :: tulong :: nil)
                          (tptr tvoid) cc_default))
          ((Etempvar _data (tptr tvoid)) :: (Etempvar _old (tptr tvoid)) ::
           (Etempvar _n tulong) :: nil))
        Sskip)
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _old (tptr tvoid)) :: nil))
        (Sreturn (Some (Etempvar _data (tptr tvoid))))))))
|}.

Definition f_reserve := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __295 noattr))) :: (_cap, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_data, (tptr tint)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _resize (Tfunction ((tptr tvoid) :: tulong :: tulong :: nil)
                      (tptr tvoid) cc_default))
      ((Efield
         (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
           (Tstruct __295 noattr)) _data (tptr tint)) ::
       (Ebinop Omul
         (Efield
           (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
             (Tstruct __295 noattr)) _len tulong) (Esizeof tint tulong)
         tulong) ::
       (Ebinop Omul (Etempvar _cap tulong) (Esizeof tint tulong) tulong) ::
       nil))
    (Sset _data (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _data (tptr tint)) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
            (Tstruct __295 noattr)) _data (tptr tint))
        (Etempvar _data (tptr tint)))
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
              (Tstruct __295 noattr)) _cap tulong) (Etempvar _cap tulong))
        (Sreturn (Some (Econst_int (Int.repr 1) tint)))))))
|}.

Definition f_detach := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __295 noattr))) :: (_cap, tulong) ::
                (_old, (tptr (tptr tint))) :: nil);
  fn_vars := nil;
  fn_temps := ((_data, (tptr tint)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Ederef (Etempvar _old (tptr (tptr tint))) (tptr tint))
    (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Ebinop Omul (Etempvar _cap tulong) (Esizeof tint tulong) tulong) ::
         nil))
      (Sset _data (Etempvar _t'1 (tptr tvoid))))
    (Ssequence
      (Sifthenelse (Eunop Onotbool (Etempvar _data (tptr tint)) tint)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))
        Sskip)
      (Ssequence
        (Sassign (Ederef (Etempvar _old (tptr (tptr tint))) (tptr tint))
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
              (Tstruct __295 noattr)) _data (tptr tint)))
        (Ssequence
          (Sassign
            (Efield
              (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                (Tstruct __295 noattr)) _data (tptr tint))
            (Etempvar _data (tptr tint)))
          (Ssequence
            (Sassign
              (Efield
                (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                  (Tstruct __295 noattr)) _cap tulong)
              (Etempvar _cap tulong))
            (Sreturn (Some (Econst_int (Int.repr 1) tint)))))))))
|}.

Definition f_replace := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __295 noattr))) :: (_cap, tulong) :: nil);
  fn_vars := ((_old, (tptr tint)) :: nil);
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _detach (Tfunction
                      ((tptr (Tstruct __295 noattr)) :: tulong ::
                       (tptr (tptr tint)) :: nil) tint cc_default))
      ((Etempvar _v (tptr (Tstruct __295 noattr))) ::
       (Etempvar _cap tulong) ::
       (Eaddrof (Evar _old (tptr tint)) (tptr (tptr tint))) :: nil))
    (Sifthenelse (Eunop Onotbool (Etempvar _t'1 tint) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip))
  (Ssequence
    (Scall None
      (Evar _memcpy (Tfunction
                      ((tptr tvoid) :: (tptr tvoid) :: tulong :: nil)
                      (tptr tvoid) cc_default))
      ((Efield
         (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
           (Tstruct __295 noattr)) _data (tptr tint)) ::
       (Evar _old (tptr tint)) ::
       (Ebinop Omul
         (Efield
           (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
             (Tstruct __295 noattr)) _len tulong) (Esizeof tint tulong)
         tulong) :: nil))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Evar _old (tptr tint)) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 1) tint))))))
|}.

Definition f_bad_push_leaks := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __295 noattr))) :: (_x, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_data, (tptr tint)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Oeq
                 (Efield
                   (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                     (Tstruct __295 noattr)) _len tulong)
                 (Efield
                   (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                     (Tstruct __295 noattr)) _cap tulong) tint)
    (Ssequence
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Ebinop Omul
             (Ebinop Omul (Econst_int (Int.repr 2) tint)
               (Efield
                 (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                   (Tstruct __295 noattr)) _cap tulong) tulong)
             (Esizeof tint tulong) tulong) :: nil))
        (Sset _data (Etempvar _t'1 (tptr tvoid))))
      (Ssequence
        (Sifthenelse (Eunop Onotbool (Etempvar _data (tptr tint)) tint)
          (Sreturn (Some (Econst_int (Int.repr 0) tint)))
          Sskip)
        (Ssequence
          (Scall None
            (Evar _memcpy (Tfunction
                            ((tptr tvoid) :: (tptr tvoid) :: tulong :: nil)
                            (tptr tvoid) cc_default))
            ((Etempvar _data (tptr tint)) ::
             (Efield
               (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                 (Tstruct __295 noattr)) _data (tptr tint)) ::
             (Ebinop Omul
               (Efield
                 (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                   (Tstruct __295 noattr)) _len tulong) (Esizeof tint tulong)
               tulong) :: nil))
          (Ssequence
            (Sassign
              (Efield
                (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                  (Tstruct __295 noattr)) _data (tptr tint))
              (Etempvar _data (tptr tint)))
            (Sassign
              (Efield
                (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                  (Tstruct __295 noattr)) _cap tulong)
              (Ebinop Omul (Econst_int (Int.repr 2) tint)
                (Efield
                  (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                    (Tstruct __295 noattr)) _cap tulong) tulong))))))
    Sskip)
  (Ssequence
    (Sassign
      (Ederef
        (Ebinop Oadd
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
              (Tstruct __295 noattr)) _data (tptr tint))
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
              (Tstruct __295 noattr)) _len tulong) (tptr tint)) tint)
      (Etempvar _x tint))
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
            (Tstruct __295 noattr)) _len tulong)
        (Ebinop Oadd
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
              (Tstruct __295 noattr)) _len tulong)
          (Econst_int (Int.repr 1) tint) tulong))
      (Sreturn (Some (Econst_int (Int.repr 1) tint))))))
|}.

Definition f_bad_push_sometimes := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __295 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_data, (tptr tint)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _data (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _data (tptr tint)) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Sifthenelse (Efield
                     (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                       (Tstruct __295 noattr)) _len tulong)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield
             (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
               (Tstruct __295 noattr)) _data (tptr tint)) :: nil))
        Sskip)
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
              (Tstruct __295 noattr)) _data (tptr tint))
          (Etempvar _data (tptr tint)))
        (Ssequence
          (Sassign
            (Efield
              (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                (Tstruct __295 noattr)) _cap tulong)
            (Econst_int (Int.repr 2) tint))
          (Sreturn (Some (Econst_int (Int.repr 1) tint))))))))
|}.

Definition f_bad_realloc := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __295 noattr))) :: (_cap, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _realloc (Tfunction ((tptr tvoid) :: tulong :: nil) (tptr tvoid)
                       cc_default))
      ((Efield
         (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
           (Tstruct __295 noattr)) _data (tptr tint)) ::
       (Ebinop Omul (Etempvar _cap tulong) (Esizeof tint tulong) tulong) ::
       nil))
    (Sassign
      (Efield
        (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
          (Tstruct __295 noattr)) _data (tptr tint))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool
                   (Efield
                     (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                       (Tstruct __295 noattr)) _data (tptr tint)) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
            (Tstruct __295 noattr)) _cap tulong) (Etempvar _cap tulong))
      (Sreturn (Some (Econst_int (Int.repr 1) tint))))))
|}.

Definition f_bad_replace_forgets := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __295 noattr))) :: (_cap, tulong) :: nil);
  fn_vars := ((_old, (tptr tint)) :: nil);
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _detach (Tfunction
                      ((tptr (Tstruct __295 noattr)) :: tulong ::
                       (tptr (tptr tint)) :: nil) tint cc_default))
      ((Etempvar _v (tptr (Tstruct __295 noattr))) ::
       (Etempvar _cap tulong) ::
       (Eaddrof (Evar _old (tptr tint)) (tptr (tptr tint))) :: nil))
    (Sifthenelse (Eunop Onotbool (Etempvar _t'1 tint) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip))
  (Ssequence
    (Scall None
      (Evar _memcpy (Tfunction
                      ((tptr tvoid) :: (tptr tvoid) :: tulong :: nil)
                      (tptr tvoid) cc_default))
      ((Efield
         (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
           (Tstruct __295 noattr)) _data (tptr tint)) ::
       (Evar _old (tptr tint)) ::
       (Ebinop Omul
         (Efield
           (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
             (Tstruct __295 noattr)) _len tulong) (Esizeof tint tulong)
         tulong) :: nil))
    (Sreturn (Some (Econst_int (Int.repr 1) tint)))))
|}.

Definition f_bad_replace_returns := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __295 noattr))) :: (_cap, tulong) :: nil);
  fn_vars := ((_old, (tptr tint)) :: nil);
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _detach (Tfunction
                      ((tptr (Tstruct __295 noattr)) :: tulong ::
                       (tptr (tptr tint)) :: nil) tint cc_default))
      ((Etempvar _v (tptr (Tstruct __295 noattr))) ::
       (Etempvar _cap tulong) ::
       (Eaddrof (Evar _old (tptr tint)) (tptr (tptr tint))) :: nil))
    (Sifthenelse (Eunop Onotbool (Etempvar _t'1 tint) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip))
  (Ssequence
    (Sifthenelse (Ebinop Ogt
                   (Efield
                     (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                       (Tstruct __295 noattr)) _len tulong)
                   (Etempvar _cap tulong) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Evar _old (tptr tint)) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 1) tint))))))
|}.

Definition f_bad_detach := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __295 noattr))) ::
                (_old, (tptr (tptr tint))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Ederef (Etempvar _old (tptr (tptr tint))) (tptr tint))
    (Efield
      (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
        (Tstruct __295 noattr)) _data (tptr tint)))
  (Ssequence
    (Sassign
      (Efield
        (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
          (Tstruct __295 noattr)) _data (tptr tint))
      (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_bad_replace_misled := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __295 noattr))) :: nil);
  fn_vars := ((_old, (tptr tint)) :: nil);
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _bad_detach (Tfunction
                          ((tptr (Tstruct __295 noattr)) ::
                           (tptr (tptr tint)) :: nil) tint cc_default))
      ((Etempvar _v (tptr (Tstruct __295 noattr))) ::
       (Eaddrof (Evar _old (tptr tint)) (tptr (tptr tint))) :: nil))
    (Sifthenelse (Eunop Onotbool (Etempvar _t'1 tint) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip))
  (Ssequence
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Evar _old (tptr tint)) :: nil))
    (Sreturn (Some (Econst_int (Int.repr 1) tint)))))
|}.

Definition f_bad_loop := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __295 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_i, tint) :: (_data, (tptr tint)) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Sset _i (Econst_int (Int.repr 0) tint))
    (Sloop
      (Ssequence
        (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                       (Econst_int (Int.repr 2) tint) tint)
          Sskip
          Sbreak)
        (Ssequence
          (Ssequence
            (Scall (Some _t'1)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default))
              ((Econst_int (Int.repr 8) tint) :: nil))
            (Sset _data (Etempvar _t'1 (tptr tvoid))))
          (Ssequence
            (Sifthenelse (Eunop Onotbool (Etempvar _data (tptr tint)) tint)
              (Sreturn (Some (Econst_int (Int.repr 0) tint)))
              Sskip)
            (Ssequence
              (Sifthenelse (Ebinop Oeq (Etempvar _i tint)
                             (Econst_int (Int.repr 0) tint) tint)
                (Scall None
                  (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                cc_default))
                  ((Efield
                     (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                       (Tstruct __295 noattr)) _data (tptr tint)) :: nil))
                Sskip)
              (Sassign
                (Efield
                  (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                    (Tstruct __295 noattr)) _data (tptr tint))
                (Etempvar _data (tptr tint)))))))
      (Sset _i
        (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint) tint))))
  (Sreturn (Some (Econst_int (Int.repr 1) tint))))
|}.

Definition f_vec_init := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __295 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 4) tint) :: nil))
    (Sassign
      (Efield
        (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
          (Tstruct __295 noattr)) _data (tptr tint))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sassign
      (Efield
        (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
          (Tstruct __295 noattr)) _len tulong)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
            (Tstruct __295 noattr)) _cap tulong)
        (Econst_int (Int.repr 1) tint))
      (Sreturn (Some (Ebinop One
                       (Efield
                         (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
                           (Tstruct __295 noattr)) _data (tptr tint))
                       (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                       tint))))))
|}.

Definition f_vec_free := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __295 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Efield
       (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
         (Tstruct __295 noattr)) _data (tptr tint)) :: nil))
  (Ssequence
    (Sassign
      (Efield
        (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
          (Tstruct __295 noattr)) _data (tptr tint))
      (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
            (Tstruct __295 noattr)) _len tulong)
        (Econst_int (Int.repr 0) tint))
      (Sassign
        (Efield
          (Ederef (Etempvar _v (tptr (Tstruct __295 noattr)))
            (Tstruct __295 noattr)) _cap tulong)
        (Econst_int (Int.repr 0) tint)))))
|}.

Definition v_items := {|
  gvar_info := (tarray tint 3);
  gvar_init := (Init_int32 (Int.repr 1) :: Init_int32 (Int.repr 2) ::
                Init_int32 (Int.repr 3) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition f_ok_main := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __295 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _vec_init (Tfunction ((tptr (Tstruct __295 noattr)) :: nil) tint
                      cc_default))
    ((Eaddrof (Evar _v (Tstruct __295 noattr)) (tptr (Tstruct __295 noattr))) ::
     nil))
  (Ssequence
    (Sifthenelse (Efield (Evar _v (Tstruct __295 noattr)) _data (tptr tint))
      (Ssequence
        (Scall None
          (Evar _push (Tfunction
                        ((tptr (Tstruct __295 noattr)) :: tint :: nil) tint
                        cc_default))
          ((Eaddrof (Evar _v (Tstruct __295 noattr))
             (tptr (Tstruct __295 noattr))) ::
           (Econst_int (Int.repr 1) tint) :: nil))
        (Ssequence
          (Scall None
            (Evar _push_all (Tfunction
                              ((tptr (Tstruct __295 noattr)) ::
                               (tptr tint) :: tulong :: nil) tint cc_default))
            ((Eaddrof (Evar _v (Tstruct __295 noattr))
               (tptr (Tstruct __295 noattr))) ::
             (Evar _items (tarray tint 3)) ::
             (Econst_int (Int.repr 3) tint) :: nil))
          (Ssequence
            (Scall None
              (Evar _reserve (Tfunction
                               ((tptr (Tstruct __295 noattr)) :: tulong ::
                                nil) tint cc_default))
              ((Eaddrof (Evar _v (Tstruct __295 noattr))
                 (tptr (Tstruct __295 noattr))) ::
               (Econst_int (Int.repr 8) tint) :: nil))
            (Scall None
              (Evar _replace (Tfunction
                               ((tptr (Tstruct __295 noattr)) :: tulong ::
                                nil) tint cc_default))
              ((Eaddrof (Evar _v (Tstruct __295 noattr))
                 (tptr (Tstruct __295 noattr))) ::
               (Econst_int (Int.repr 16) tint) :: nil)))))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _vec_free (Tfunction ((tptr (Tstruct __295 noattr)) :: nil)
                          tvoid cc_default))
        ((Eaddrof (Evar _v (Tstruct __295 noattr))
           (tptr (Tstruct __295 noattr))) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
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
    (Scall (Some _t'1) (Evar _ok_main (Tfunction nil tint cc_default)) nil)
    (Sreturn (Some (Etempvar _t'1 tint))))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition composites : list composite_definition :=
(Composite __295 Struct
   (Member_plain _data (tptr tint) :: Member_plain _len tulong ::
    Member_plain _cap tulong :: nil)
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
     cc_default)) :: (_push, Gfun(Internal f_push)) ::
 (_push_all, Gfun(Internal f_push_all)) ::
 (_resize, Gfun(Internal f_resize)) ::
 (_reserve, Gfun(Internal f_reserve)) ::
 (_detach, Gfun(Internal f_detach)) ::
 (_replace, Gfun(Internal f_replace)) ::
 (_bad_push_leaks, Gfun(Internal f_bad_push_leaks)) ::
 (_bad_push_sometimes, Gfun(Internal f_bad_push_sometimes)) ::
 (_bad_realloc, Gfun(Internal f_bad_realloc)) ::
 (_bad_replace_forgets, Gfun(Internal f_bad_replace_forgets)) ::
 (_bad_replace_returns, Gfun(Internal f_bad_replace_returns)) ::
 (_bad_detach, Gfun(Internal f_bad_detach)) ::
 (_bad_replace_misled, Gfun(Internal f_bad_replace_misled)) ::
 (_bad_loop, Gfun(Internal f_bad_loop)) ::
 (_vec_init, Gfun(Internal f_vec_init)) ::
 (_vec_free, Gfun(Internal f_vec_free)) :: (_items, Gvar v_items) ::
 (_ok_main, Gfun(Internal f_ok_main)) :: (_main, Gfun(Internal f_main)) ::
 nil).

Definition public_idents : list ident :=
(_main :: _ok_main :: _vec_free :: _vec_init :: _bad_loop ::
 _bad_replace_misled :: _bad_replace_returns :: _bad_replace_forgets ::
 _bad_realloc :: _bad_push_sometimes :: _bad_push_leaks :: _replace ::
 _reserve :: _push_all :: _push :: _memcpy :: _free :: _realloc :: _malloc ::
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


