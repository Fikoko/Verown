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
  Definition source_file := "resizing.c".
  Definition normalized := false.
End Info.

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
Definition ___stringlit_1 : ident := $"__stringlit_1".
Definition _a : ident := $"a".
Definition _abort : ident := $"abort".
Definition _b : ident := $"b".
Definition _bad_after_free : ident := $"bad_after_free".
Definition _bad_forget : ident := $"bad_forget".
Definition _bad_free_both : ident := $"bad_free_both".
Definition _bad_inside : ident := $"bad_inside".
Definition _bad_lose_new : ident := $"bad_lose_new".
Definition _bad_overwrite : ident := $"bad_overwrite".
Definition _bad_use_old : ident := $"bad_use_old".
Definition _buffer : ident := $"buffer".
Definition _cap : ident := $"cap".
Definition _collect : ident := $"collect".
Definition _data : ident := $"data".
Definition _doubled : ident := $"doubled".
Definition _fail : ident := $"fail".
Definition _free : ident := $"free".
Definition _from_nothing : ident := $"from_nothing".
Definition _grow : ident := $"grow".
Definition _i : ident := $"i".
Definition _in_both : ident := $"in_both".
Definition _in_condition : ident := $"in_condition".
Definition _in_field : ident := $"in_field".
Definition _keep_old : ident := $"keep_old".
Definition _len : ident := $"len".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _memcpy : ident := $"memcpy".
Definition _more : ident := $"more".
Definition _must_resize : ident := $"must_resize".
Definition _n : ident := $"n".
Definition _no_result : ident := $"no_result".
Definition _out : ident := $"out".
Definition _p : ident := $"p".
Definition _put_back : ident := $"put_back".
Definition _q : ident := $"q".
Definition _realloc : ident := $"realloc".
Definition _resize_or_free : ident := $"resize_or_free".
Definition _s : ident := $"s".
Definition _strlen : ident := $"strlen".
Definition _t : ident := $"t".
Definition _twice : ident := $"twice".
Definition _use : ident := $"use".
Definition _with_helpers : ident := $"with_helpers".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.

Definition v___stringlit_1 := {|
  gvar_info := (tarray tschar 3);
  gvar_init := (Init_int8 (Int.repr 97) :: Init_int8 (Int.repr 98) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition f_keep_old := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t, (tptr tschar)) ::
               (_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tschar)) tint)
      (Sreturn None)
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _realloc (Tfunction ((tptr tvoid) :: tulong :: nil)
                           (tptr tvoid) cc_default))
          ((Etempvar _p (tptr tschar)) :: (Etempvar _n tulong) :: nil))
        (Sset _t (Etempvar _t'2 (tptr tvoid))))
      (Ssequence
        (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _p (tptr tschar)) :: nil))
            (Sreturn None))
          Sskip)
        (Ssequence
          (Scall None
            (Evar _use (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _t (tptr tschar)) :: nil))
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _t (tptr tschar)) :: nil)))))))
|}.

Definition f_put_back := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t, (tptr tschar)) ::
               (_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr tschar))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
      (Sreturn None)
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _realloc (Tfunction ((tptr tvoid) :: tulong :: nil)
                           (tptr tvoid) cc_default))
          ((Etempvar _p (tptr tschar)) :: (Etempvar _n tulong) :: nil))
        (Sset _t (Etempvar _t'2 (tptr tvoid))))
      (Ssequence
        (Sifthenelse (Ebinop One (Etempvar _t (tptr tschar))
                       (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                       tint)
          (Sset _p (Etempvar _t (tptr tschar)))
          Sskip)
        (Ssequence
          (Scall None
            (Evar _use (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _p (tptr tschar)) :: nil))
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _p (tptr tschar)) :: nil)))))))
|}.

Definition f_from_nothing := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_a, (tptr tint)) :: (_i, tint) :: (_t, (tptr tint)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _a (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Ssequence
      (Sset _i (Econst_int (Int.repr 1) tint))
      (Sloop
        (Ssequence
          (Sifthenelse (Ebinop Ole (Etempvar _i tint) (Etempvar _n tint)
                         tint)
            Sskip
            Sbreak)
          (Ssequence
            (Ssequence
              (Scall (Some _t'1)
                (Evar _realloc (Tfunction ((tptr tvoid) :: tulong :: nil)
                                 (tptr tvoid) cc_default))
                ((Etempvar _a (tptr tint)) ::
                 (Ebinop Omul (Etempvar _i tint) (Esizeof tint tulong)
                   tulong) :: nil))
              (Sset _t (Etempvar _t'1 (tptr tvoid))))
            (Ssequence
              (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tint)) tint)
                Sbreak
                Sskip)
              (Ssequence
                (Sset _a (Etempvar _t (tptr tint)))
                (Sassign
                  (Ederef
                    (Ebinop Oadd (Etempvar _a (tptr tint))
                      (Ebinop Osub (Etempvar _i tint)
                        (Econst_int (Int.repr 1) tint) tint) (tptr tint))
                    tint) (Etempvar _i tint))))))
        (Sset _i
          (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
            tint))))
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _a (tptr tint)) :: nil))))
|}.

Definition f_resize_or_free := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr tschar)) :: (_n, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _realloc (Tfunction ((tptr tvoid) :: tulong :: nil) (tptr tvoid)
                       cc_default))
      ((Etempvar _p (tptr tschar)) :: (Etempvar _n tulong) :: nil))
    (Sset _t (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)
    (Sreturn (Some (Etempvar _t (tptr tschar))))))
|}.

Definition f_must_resize := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr tschar)) :: (_n, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _realloc (Tfunction ((tptr tvoid) :: tulong :: nil) (tptr tvoid)
                       cc_default))
      ((Etempvar _p (tptr tschar)) :: (Etempvar _n tulong) :: nil))
    (Sset _t (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
      (Scall None (Evar _abort (Tfunction nil tvoid cc_default)) nil)
      Sskip)
    (Sreturn (Some (Etempvar _t (tptr tschar))))))
|}.

Definition f_with_helpers := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'3, (tptr tschar)) ::
               (_t'2, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 4) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tschar)) tint)
      (Sreturn None)
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _must_resize (Tfunction ((tptr tschar) :: tulong :: nil)
                               (tptr tschar) cc_default))
          ((Etempvar _p (tptr tschar)) :: (Etempvar _n tulong) :: nil))
        (Sset _p (Etempvar _t'2 (tptr tschar))))
      (Ssequence
        (Ssequence
          (Scall (Some _t'3)
            (Evar _resize_or_free (Tfunction ((tptr tschar) :: tulong :: nil)
                                    (tptr tschar) cc_default))
            ((Etempvar _p (tptr tschar)) ::
             (Ebinop Omul (Econst_int (Int.repr 2) tint) (Etempvar _n tulong)
               tulong) :: nil))
          (Sset _p (Etempvar _t'3 (tptr tschar))))
        (Ssequence
          (Sifthenelse (Etempvar _p (tptr tschar))
            (Scall None
              (Evar _use (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _p (tptr tschar)) :: nil))
            Sskip)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _p (tptr tschar)) :: nil)))))))
|}.

Definition f_twice := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t, (tptr tschar)) ::
               (_t'3, (tptr tvoid)) :: (_t'2, (tptr tvoid)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tschar)) tint)
      (Sreturn (Some (Eunop Oneg (Econst_int (Int.repr 1) tint) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _realloc (Tfunction ((tptr tvoid) :: tulong :: nil)
                           (tptr tvoid) cc_default))
          ((Etempvar _p (tptr tschar)) :: (Etempvar _n tulong) :: nil))
        (Sset _t (Etempvar _t'2 (tptr tvoid))))
      (Ssequence
        (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
          (Sgoto _fail)
          Sskip)
        (Ssequence
          (Sset _p (Etempvar _t (tptr tschar)))
          (Ssequence
            (Ssequence
              (Scall (Some _t'3)
                (Evar _realloc (Tfunction ((tptr tvoid) :: tulong :: nil)
                                 (tptr tvoid) cc_default))
                ((Etempvar _p (tptr tschar)) ::
                 (Ebinop Omul (Econst_int (Int.repr 2) tint)
                   (Etempvar _n tulong) tulong) :: nil))
              (Sset _t (Etempvar _t'3 (tptr tvoid))))
            (Ssequence
              (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
                (Sgoto _fail)
                Sskip)
              (Ssequence
                (Sset _p (Etempvar _t (tptr tschar)))
                (Ssequence
                  (Scall None
                    (Evar _use (Tfunction ((tptr tvoid) :: nil) tvoid
                                 cc_default))
                    ((Etempvar _p (tptr tschar)) :: nil))
                  (Ssequence
                    (Scall None
                      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                    cc_default))
                      ((Etempvar _p (tptr tschar)) :: nil))
                    (Ssequence
                      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
                      (Ssequence
                        (Slabel _fail
                          (Scall None
                            (Evar _free (Tfunction ((tptr tvoid) :: nil)
                                          tvoid cc_default))
                            ((Etempvar _p (tptr tschar)) :: nil)))
                        (Sreturn (Some (Eunop Oneg
                                         (Econst_int (Int.repr 1) tint) tint)))))))))))))))
|}.

Definition f_in_condition := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t, (tptr tschar)) ::
               (_t'3, (tptr tschar)) :: (_t'2, (tptr tvoid)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tschar)) tint)
      (Sreturn None)
      Sskip)
    (Ssequence
      (Ssequence
        (Ssequence
          (Ssequence
            (Scall (Some _t'2)
              (Evar _realloc (Tfunction ((tptr tvoid) :: tulong :: nil)
                               (tptr tvoid) cc_default))
              ((Etempvar _p (tptr tschar)) :: (Etempvar _n tulong) :: nil))
            (Sset _t'3 (Ecast (Etempvar _t'2 (tptr tvoid)) (tptr tschar))))
          (Sset _t (Etempvar _t'3 (tptr tschar))))
        (Sifthenelse (Ebinop Oeq (Etempvar _t'3 (tptr tschar))
                       (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                       tint)
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _p (tptr tschar)) :: nil))
            (Sreturn None))
          Sskip))
      (Ssequence
        (Sset _p (Etempvar _t (tptr tschar)))
        (Ssequence
          (Scall None
            (Evar _use (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _p (tptr tschar)) :: nil))
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _p (tptr tschar)) :: nil)))))))
|}.

Definition f_in_both := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t, (tptr tschar)) ::
               (_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _realloc (Tfunction ((tptr tvoid) :: tulong :: nil)
                         (tptr tvoid) cc_default))
        ((Etempvar _p (tptr tschar)) :: (Etempvar _n tulong) :: nil))
      (Sset _t (Etempvar _t'2 (tptr tvoid))))
    (Sifthenelse (Etempvar _t (tptr tschar))
      (Ssequence
        (Scall None
          (Evar _use (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _t (tptr tschar)) :: nil))
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _t (tptr tschar)) :: nil)))
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil)))))
|}.

Definition f_collect := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_cap, tulong) :: (_len, tulong) ::
               (_more, tulong) :: (_t, (tptr tschar)) :: (_t'3, tulong) ::
               (_t'2, (tptr tvoid)) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Sset _p (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Sset _cap (Ecast (Econst_int (Int.repr 0) tint) tulong))
    (Ssequence
      (Sset _len (Ecast (Econst_int (Int.repr 0) tint) tulong))
      (Ssequence
        (Sloop
          (Ssequence
            (Ssequence
              (Ssequence
                (Sset _t'1 (Etempvar _n tint))
                (Sset _n
                  (Ebinop Osub (Etempvar _t'1 tint)
                    (Econst_int (Int.repr 1) tint) tint)))
              (Sifthenelse (Ebinop Ogt (Etempvar _t'1 tint)
                             (Econst_int (Int.repr 0) tint) tint)
                Sskip
                Sbreak))
            (Ssequence
              (Sifthenelse (Ebinop Ogt
                             (Ebinop Oadd (Etempvar _len tulong)
                               (Econst_int (Int.repr 1) tint) tulong)
                             (Etempvar _cap tulong) tint)
                (Ssequence
                  (Sset _more
                    (Ebinop Oadd
                      (Ebinop Omul (Etempvar _cap tulong)
                        (Econst_int (Int.repr 2) tint) tulong)
                      (Econst_int (Int.repr 1) tint) tulong))
                  (Ssequence
                    (Ssequence
                      (Scall (Some _t'2)
                        (Evar _realloc (Tfunction
                                         ((tptr tvoid) :: tulong :: nil)
                                         (tptr tvoid) cc_default))
                        ((Etempvar _p (tptr tschar)) ::
                         (Etempvar _more tulong) :: nil))
                      (Sset _t (Etempvar _t'2 (tptr tvoid))))
                    (Ssequence
                      (Sifthenelse (Ebinop Oeq (Etempvar _t (tptr tschar))
                                     (Ecast (Econst_int (Int.repr 0) tint)
                                       (tptr tvoid)) tint)
                        (Sgoto _out)
                        Sskip)
                      (Ssequence
                        (Sset _p (Etempvar _t (tptr tschar)))
                        (Sset _cap (Etempvar _more tulong))))))
                Sskip)
              (Ssequence
                (Ssequence
                  (Sset _t'3 (Etempvar _len tulong))
                  (Sset _len
                    (Ebinop Oadd (Etempvar _t'3 tulong)
                      (Econst_int (Int.repr 1) tint) tulong)))
                (Sassign
                  (Ederef
                    (Ebinop Oadd (Etempvar _p (tptr tschar))
                      (Etempvar _t'3 tulong) (tptr tschar)) tschar)
                  (Econst_int (Int.repr 97) tint)))))
          Sskip)
        (Ssequence
          (Scall None
            (Evar _use (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _p (tptr tschar)) :: nil))
          (Slabel _out
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _p (tptr tschar)) :: nil))))))))
|}.

Definition f_doubled := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := ((_n, tulong) :: (_p, (tptr tschar)) :: (_t, (tptr tschar)) ::
               (_t'3, (tptr tvoid)) :: (_t'2, (tptr tvoid)) ::
               (_t'1, tulong) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _strlen (Tfunction ((tptr tschar) :: nil) tulong cc_default))
      ((Etempvar _s (tptr tschar)) :: nil))
    (Sset _n (Etempvar _t'1 tulong)))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Ebinop Oadd (Etempvar _n tulong) (Econst_int (Int.repr 1) tint)
           tulong) :: nil))
      (Sset _p (Etempvar _t'2 (tptr tvoid))))
    (Ssequence
      (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tschar)) tint)
        (Sreturn (Some (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))))
        Sskip)
      (Ssequence
        (Scall None
          (Evar _memcpy (Tfunction
                          ((tptr tvoid) :: (tptr tvoid) :: tulong :: nil)
                          (tptr tvoid) cc_default))
          ((Etempvar _p (tptr tschar)) :: (Etempvar _s (tptr tschar)) ::
           (Ebinop Oadd (Etempvar _n tulong) (Econst_int (Int.repr 1) tint)
             tulong) :: nil))
        (Ssequence
          (Ssequence
            (Scall (Some _t'3)
              (Evar _realloc (Tfunction ((tptr tvoid) :: tulong :: nil)
                               (tptr tvoid) cc_default))
              ((Etempvar _p (tptr tschar)) ::
               (Ebinop Oadd
                 (Ebinop Omul (Econst_int (Int.repr 2) tint)
                   (Etempvar _n tulong) tulong)
                 (Econst_int (Int.repr 1) tint) tulong) :: nil))
            (Sset _t (Etempvar _t'3 (tptr tvoid))))
          (Ssequence
            (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
              (Ssequence
                (Scall None
                  (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                cc_default))
                  ((Etempvar _p (tptr tschar)) :: nil))
                (Sreturn (Some (Ecast (Econst_int (Int.repr 0) tint)
                                 (tptr tvoid)))))
              Sskip)
            (Ssequence
              (Scall None
                (Evar _memcpy (Tfunction
                                ((tptr tvoid) :: (tptr tvoid) :: tulong ::
                                 nil) (tptr tvoid) cc_default))
                ((Ebinop Oadd (Etempvar _t (tptr tschar))
                   (Etempvar _n tulong) (tptr tschar)) ::
                 (Etempvar _s (tptr tschar)) ::
                 (Ebinop Oadd (Etempvar _n tulong)
                   (Econst_int (Int.repr 1) tint) tulong) :: nil))
              (Sreturn (Some (Etempvar _t (tptr tschar)))))))))))
|}.

Definition f_in_field := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := ((_t, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar))
    (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _len tulong)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _cap tulong)
        (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _realloc (Tfunction ((tptr tvoid) :: tulong :: nil)
                             (tptr tvoid) cc_default))
            ((Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar)) ::
             (Econst_int (Int.repr 8) tint) :: nil))
          (Sset _t (Etempvar _t'1 (tptr tvoid))))
        (Ssequence
          (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
            (Ssequence
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Efield (Evar _b (Tstruct _buffer noattr)) _data
                   (tptr tschar)) :: nil))
              (Sreturn (Some (Eunop Oneg (Econst_int (Int.repr 1) tint) tint))))
            Sskip)
          (Ssequence
            (Sassign
              (Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar))
              (Etempvar _t (tptr tschar)))
            (Ssequence
              (Sassign
                (Efield (Evar _b (Tstruct _buffer noattr)) _cap tulong)
                (Econst_int (Int.repr 8) tint))
              (Ssequence
                (Sassign
                  (Ederef
                    (Ebinop Oadd
                      (Efield (Evar _b (Tstruct _buffer noattr)) _data
                        (tptr tschar)) (Econst_int (Int.repr 0) tint)
                      (tptr tschar)) tschar)
                  (Econst_int (Int.repr 120) tint))
                (Ssequence
                  (Scall None
                    (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                  cc_default))
                    ((Efield (Evar _b (Tstruct _buffer noattr)) _data
                       (tptr tschar)) :: nil))
                  (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))))))
|}.

Definition f_grow := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: (_n, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _realloc (Tfunction ((tptr tvoid) :: tulong :: nil) (tptr tvoid)
                       cc_default))
      ((Efield
         (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
           (Tstruct _buffer noattr)) _data (tptr tschar)) ::
       (Etempvar _n tulong) :: nil))
    (Sset _t (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
            (Tstruct _buffer noattr)) _data (tptr tschar))
        (Etempvar _t (tptr tschar)))
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
              (Tstruct _buffer noattr)) _cap tulong) (Etempvar _n tulong))
        (Sreturn (Some (Econst_int (Int.repr 1) tint)))))))
|}.

Definition f_no_result := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tschar)) tint)
      (Sreturn None)
      Sskip)
    (Ssequence
      (Scall None
        (Evar _realloc (Tfunction ((tptr tvoid) :: tulong :: nil)
                         (tptr tvoid) cc_default))
        ((Etempvar _p (tptr tschar)) :: (Etempvar _n tulong) :: nil))
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil)))))
|}.

Definition f_bad_overwrite := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'2, (tptr tvoid)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tschar)) tint)
      (Sreturn None)
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _realloc (Tfunction ((tptr tvoid) :: tulong :: nil)
                           (tptr tvoid) cc_default))
          ((Etempvar _p (tptr tschar)) :: (Etempvar _n tulong) :: nil))
        (Sset _p (Etempvar _t'2 (tptr tvoid))))
      (Ssequence
        (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tschar)) tint)
          (Sreturn None)
          Sskip)
        (Ssequence
          (Scall None
            (Evar _use (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _p (tptr tschar)) :: nil))
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _p (tptr tschar)) :: nil)))))))
|}.

Definition f_bad_forget := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t, (tptr tschar)) ::
               (_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tschar)) tint)
      (Sreturn None)
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _realloc (Tfunction ((tptr tvoid) :: tulong :: nil)
                           (tptr tvoid) cc_default))
          ((Etempvar _p (tptr tschar)) :: (Etempvar _n tulong) :: nil))
        (Sset _t (Etempvar _t'2 (tptr tvoid))))
      (Ssequence
        (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
          (Sreturn None)
          Sskip)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _t (tptr tschar)) :: nil))))))
|}.

Definition f_bad_use_old := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t, (tptr tschar)) ::
               (_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tschar)) tint)
      (Sreturn None)
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _realloc (Tfunction ((tptr tvoid) :: tulong :: nil)
                           (tptr tvoid) cc_default))
          ((Etempvar _p (tptr tschar)) :: (Etempvar _n tulong) :: nil))
        (Sset _t (Etempvar _t'2 (tptr tvoid))))
      (Ssequence
        (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _p (tptr tschar)) :: nil))
            (Sreturn None))
          Sskip)
        (Ssequence
          (Scall None
            (Evar _use (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _p (tptr tschar)) :: nil))
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _t (tptr tschar)) :: nil)))))))
|}.

Definition f_bad_free_both := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t, (tptr tschar)) ::
               (_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tschar)) tint)
      (Sreturn None)
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _realloc (Tfunction ((tptr tvoid) :: tulong :: nil)
                           (tptr tvoid) cc_default))
          ((Etempvar _p (tptr tschar)) :: (Etempvar _n tulong) :: nil))
        (Sset _t (Etempvar _t'2 (tptr tvoid))))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _t (tptr tschar)) :: nil))))))
|}.

Definition f_bad_inside := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_q, (tptr tschar)) ::
               (_t, (tptr tschar)) :: (_t'2, (tptr tvoid)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tschar)) tint)
      (Sreturn None)
      Sskip)
    (Ssequence
      (Sset _q
        (Ebinop Oadd (Etempvar _p (tptr tschar))
          (Econst_int (Int.repr 1) tint) (tptr tschar)))
      (Ssequence
        (Ssequence
          (Scall (Some _t'2)
            (Evar _realloc (Tfunction ((tptr tvoid) :: tulong :: nil)
                             (tptr tvoid) cc_default))
            ((Etempvar _p (tptr tschar)) :: (Etempvar _n tulong) :: nil))
          (Sset _t (Etempvar _t'2 (tptr tvoid))))
        (Ssequence
          (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
            (Ssequence
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Etempvar _p (tptr tschar)) :: nil))
              (Sreturn None))
            Sskip)
          (Ssequence
            (Scall None
              (Evar _use (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _q (tptr tschar)) :: nil))
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _t (tptr tschar)) :: nil))))))))
|}.

Definition f_bad_after_free := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t, (tptr tschar)) ::
               (_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tschar)) tint)
      (Sreturn None)
      Sskip)
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      (Ssequence
        (Ssequence
          (Scall (Some _t'2)
            (Evar _realloc (Tfunction ((tptr tvoid) :: tulong :: nil)
                             (tptr tvoid) cc_default))
            ((Etempvar _p (tptr tschar)) :: (Etempvar _n tulong) :: nil))
          (Sset _t (Etempvar _t'2 (tptr tvoid))))
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _t (tptr tschar)) :: nil))))))
|}.

Definition f_bad_lose_new := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t, (tptr tschar)) ::
               (_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tschar)) tint)
      (Sreturn None)
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _realloc (Tfunction ((tptr tvoid) :: tulong :: nil)
                           (tptr tvoid) cc_default))
          ((Etempvar _p (tptr tschar)) :: (Etempvar _n tulong) :: nil))
        (Sset _t (Etempvar _t'2 (tptr tvoid))))
      (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))
        Sskip))))
|}.

Definition f_main := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_t'2, tint) :: (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None (Evar _keep_old (Tfunction (tulong :: nil) tvoid cc_default))
      ((Econst_int (Int.repr 16) tint) :: nil))
    (Ssequence
      (Scall None
        (Evar _put_back (Tfunction (tulong :: nil) tvoid cc_default))
        ((Econst_int (Int.repr 16) tint) :: nil))
      (Ssequence
        (Scall None
          (Evar _from_nothing (Tfunction (tint :: nil) tvoid cc_default))
          ((Econst_int (Int.repr 5) tint) :: nil))
        (Ssequence
          (Scall None
            (Evar _with_helpers (Tfunction (tulong :: nil) tvoid cc_default))
            ((Econst_int (Int.repr 8) tint) :: nil))
          (Ssequence
            (Scall None
              (Evar _in_condition (Tfunction (tulong :: nil) tvoid
                                    cc_default))
              ((Econst_int (Int.repr 9) tint) :: nil))
            (Ssequence
              (Scall None
                (Evar _in_both (Tfunction (tulong :: nil) tvoid cc_default))
                ((Econst_int (Int.repr 9) tint) :: nil))
              (Ssequence
                (Scall None
                  (Evar _collect (Tfunction (tint :: nil) tvoid cc_default))
                  ((Econst_int (Int.repr 20) tint) :: nil))
                (Ssequence
                  (Ssequence
                    (Scall (Some _t'1)
                      (Evar _doubled (Tfunction ((tptr tschar) :: nil)
                                       (tptr tschar) cc_default))
                      ((Evar ___stringlit_1 (tarray tschar 3)) :: nil))
                    (Scall None
                      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                    cc_default))
                      ((Etempvar _t'1 (tptr tschar)) :: nil)))
                  (Ssequence
                    (Scall None
                      (Evar _in_field (Tfunction nil tint cc_default)) nil)
                    (Ssequence
                      (Scall (Some _t'2)
                        (Evar _twice (Tfunction (tulong :: nil) tint
                                       cc_default))
                        ((Econst_int (Int.repr 12) tint) :: nil))
                      (Sreturn (Some (Etempvar _t'2 tint)))))))))))))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition composites : list composite_definition :=
(Composite _buffer Struct
   (Member_plain _data (tptr tschar) :: Member_plain _len tulong ::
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
     cc_default)) :: (___stringlit_1, Gvar v___stringlit_1) ::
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
 (_abort,
   Gfun(External (EF_external "abort" (mksignature nil AST.Xvoid cc_default))
     nil tvoid cc_default)) ::
 (_memcpy,
   Gfun(External (EF_external "memcpy"
                   (mksignature (AST.Xptr :: AST.Xptr :: AST.Xlong :: nil)
                     AST.Xptr cc_default))
     ((tptr tvoid) :: (tptr tvoid) :: tulong :: nil) (tptr tvoid)
     cc_default)) ::
 (_strlen,
   Gfun(External (EF_external "strlen"
                   (mksignature (AST.Xptr :: nil) AST.Xlong cc_default))
     ((tptr tschar) :: nil) tulong cc_default)) ::
 (_use,
   Gfun(External (EF_external "use"
                   (mksignature (AST.Xptr :: nil) AST.Xvoid cc_default))
     ((tptr tvoid) :: nil) tvoid cc_default)) ::
 (_keep_old, Gfun(Internal f_keep_old)) ::
 (_put_back, Gfun(Internal f_put_back)) ::
 (_from_nothing, Gfun(Internal f_from_nothing)) ::
 (_resize_or_free, Gfun(Internal f_resize_or_free)) ::
 (_must_resize, Gfun(Internal f_must_resize)) ::
 (_with_helpers, Gfun(Internal f_with_helpers)) ::
 (_twice, Gfun(Internal f_twice)) ::
 (_in_condition, Gfun(Internal f_in_condition)) ::
 (_in_both, Gfun(Internal f_in_both)) ::
 (_collect, Gfun(Internal f_collect)) ::
 (_doubled, Gfun(Internal f_doubled)) ::
 (_in_field, Gfun(Internal f_in_field)) :: (_grow, Gfun(Internal f_grow)) ::
 (_no_result, Gfun(Internal f_no_result)) ::
 (_bad_overwrite, Gfun(Internal f_bad_overwrite)) ::
 (_bad_forget, Gfun(Internal f_bad_forget)) ::
 (_bad_use_old, Gfun(Internal f_bad_use_old)) ::
 (_bad_free_both, Gfun(Internal f_bad_free_both)) ::
 (_bad_inside, Gfun(Internal f_bad_inside)) ::
 (_bad_after_free, Gfun(Internal f_bad_after_free)) ::
 (_bad_lose_new, Gfun(Internal f_bad_lose_new)) ::
 (_main, Gfun(Internal f_main)) :: nil).

Definition public_idents : list ident :=
(_main :: _bad_lose_new :: _bad_after_free :: _bad_inside ::
 _bad_free_both :: _bad_use_old :: _bad_forget :: _bad_overwrite ::
 _no_result :: _grow :: _in_field :: _doubled :: _collect :: _in_both ::
 _in_condition :: _twice :: _with_helpers :: _must_resize ::
 _resize_or_free :: _from_nothing :: _put_back :: _keep_old :: _use ::
 _strlen :: _memcpy :: _abort :: _free :: _realloc :: _malloc ::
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


