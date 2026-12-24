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
  Definition source_file := "paths.c".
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
Definition _a : ident := $"a".
Definition _abort : ident := $"abort".
Definition _b : ident := $"b".
Definition _bad_after_many_tests : ident := $"bad_after_many_tests".
Definition _bad_borrow_of_released : ident := $"bad_borrow_of_released".
Definition _bad_chain : ident := $"bad_chain".
Definition _bad_exit : ident := $"bad_exit".
Definition _bad_leak_in_one_branch : ident := $"bad_leak_in_one_branch".
Definition _bad_one_branch : ident := $"bad_one_branch".
Definition _bad_other_branch : ident := $"bad_other_branch".
Definition _failures : ident := $"failures".
Definition _free : ident := $"free".
Definition _i : ident := $"i".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _n : ident := $"n".
Definition _ok_chain : ident := $"ok_chain".
Definition _ok_different : ident := $"ok_different".
Definition _ok_exits : ident := $"ok_exits".
Definition _ok_many_tests : ident := $"ok_many_tests".
Definition _ok_nested : ident := $"ok_nested".
Definition _ok_same_in_both : ident := $"ok_same_in_both".
Definition _p : ident := $"p".
Definition _q : ident := $"q".
Definition _t'1 : ident := 128%positive.
Definition _t'10 : ident := 137%positive.
Definition _t'11 : ident := 138%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.
Definition _t'4 : ident := 131%positive.
Definition _t'5 : ident := 132%positive.
Definition _t'6 : ident := 133%positive.
Definition _t'7 : ident := 134%positive.
Definition _t'8 : ident := 135%positive.
Definition _t'9 : ident := 136%positive.

Definition v_failures := {|
  gvar_info := tint;
  gvar_init := (Init_space 4 :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition f_ok_many_tests := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tint)) :: (_t'11, tint) :: (_t'10, tint) ::
               (_t'9, tint) :: (_t'8, tint) :: (_t'7, tint) ::
               (_t'6, tint) :: (_t'5, tint) :: (_t'4, tint) ::
               (_t'3, tint) :: (_t'2, tint) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Esizeof tint tulong) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr tint))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
        (Econst_int (Int.repr 1) tint))
      (Ssequence
        (Sloop
          (Sifthenelse (Eunop Onotbool
                         (Ebinop Oeq (Ederef (Etempvar _p (tptr tint)) tint)
                           (Econst_int (Int.repr 1) tint) tint) tint)
            (Sassign (Evar _failures tint)
              (Ebinop Oadd (Evar _failures tint)
                (Econst_int (Int.repr 1) tint) tint))
            Sskip)
          Sbreak)
        (Ssequence
          (Sloop
            (Ssequence
              (Sifthenelse (Ebinop One
                             (Ederef (Etempvar _p (tptr tint)) tint)
                             (Econst_int (Int.repr 2) tint) tint)
                (Sset _t'2
                  (Ecast
                    (Ebinop One (Ederef (Etempvar _p (tptr tint)) tint)
                      (Econst_int (Int.repr 3) tint) tint) tbool))
                (Sset _t'2 (Econst_int (Int.repr 0) tint)))
              (Sifthenelse (Eunop Onotbool (Etempvar _t'2 tint) tint)
                (Sassign (Evar _failures tint)
                  (Ebinop Oadd (Evar _failures tint)
                    (Econst_int (Int.repr 1) tint) tint))
                Sskip))
            Sbreak)
          (Ssequence
            (Sloop
              (Sifthenelse (Eunop Onotbool
                             (Ebinop Oeq
                               (Ederef (Etempvar _p (tptr tint)) tint)
                               (Econst_int (Int.repr 1) tint) tint) tint)
                (Sassign (Evar _failures tint)
                  (Ebinop Oadd (Evar _failures tint)
                    (Econst_int (Int.repr 1) tint) tint))
                Sskip)
              Sbreak)
            (Ssequence
              (Sloop
                (Ssequence
                  (Sifthenelse (Ebinop One
                                 (Ederef (Etempvar _p (tptr tint)) tint)
                                 (Econst_int (Int.repr 2) tint) tint)
                    (Sset _t'3
                      (Ecast
                        (Ebinop One (Ederef (Etempvar _p (tptr tint)) tint)
                          (Econst_int (Int.repr 3) tint) tint) tbool))
                    (Sset _t'3 (Econst_int (Int.repr 0) tint)))
                  (Sifthenelse (Eunop Onotbool (Etempvar _t'3 tint) tint)
                    (Sassign (Evar _failures tint)
                      (Ebinop Oadd (Evar _failures tint)
                        (Econst_int (Int.repr 1) tint) tint))
                    Sskip))
                Sbreak)
              (Ssequence
                (Sloop
                  (Sifthenelse (Eunop Onotbool
                                 (Ebinop Oeq
                                   (Ederef (Etempvar _p (tptr tint)) tint)
                                   (Econst_int (Int.repr 1) tint) tint) tint)
                    (Sassign (Evar _failures tint)
                      (Ebinop Oadd (Evar _failures tint)
                        (Econst_int (Int.repr 1) tint) tint))
                    Sskip)
                  Sbreak)
                (Ssequence
                  (Sloop
                    (Ssequence
                      (Sifthenelse (Ebinop One
                                     (Ederef (Etempvar _p (tptr tint)) tint)
                                     (Econst_int (Int.repr 2) tint) tint)
                        (Sset _t'4
                          (Ecast
                            (Ebinop One
                              (Ederef (Etempvar _p (tptr tint)) tint)
                              (Econst_int (Int.repr 3) tint) tint) tbool))
                        (Sset _t'4 (Econst_int (Int.repr 0) tint)))
                      (Sifthenelse (Eunop Onotbool (Etempvar _t'4 tint) tint)
                        (Sassign (Evar _failures tint)
                          (Ebinop Oadd (Evar _failures tint)
                            (Econst_int (Int.repr 1) tint) tint))
                        Sskip))
                    Sbreak)
                  (Ssequence
                    (Sloop
                      (Sifthenelse (Eunop Onotbool
                                     (Ebinop Oeq
                                       (Ederef (Etempvar _p (tptr tint))
                                         tint) (Econst_int (Int.repr 1) tint)
                                       tint) tint)
                        (Sassign (Evar _failures tint)
                          (Ebinop Oadd (Evar _failures tint)
                            (Econst_int (Int.repr 1) tint) tint))
                        Sskip)
                      Sbreak)
                    (Ssequence
                      (Sloop
                        (Ssequence
                          (Sifthenelse (Ebinop One
                                         (Ederef (Etempvar _p (tptr tint))
                                           tint)
                                         (Econst_int (Int.repr 2) tint) tint)
                            (Sset _t'5
                              (Ecast
                                (Ebinop One
                                  (Ederef (Etempvar _p (tptr tint)) tint)
                                  (Econst_int (Int.repr 3) tint) tint) tbool))
                            (Sset _t'5 (Econst_int (Int.repr 0) tint)))
                          (Sifthenelse (Eunop Onotbool (Etempvar _t'5 tint)
                                         tint)
                            (Sassign (Evar _failures tint)
                              (Ebinop Oadd (Evar _failures tint)
                                (Econst_int (Int.repr 1) tint) tint))
                            Sskip))
                        Sbreak)
                      (Ssequence
                        (Sloop
                          (Sifthenelse (Eunop Onotbool
                                         (Ebinop Oeq
                                           (Ederef (Etempvar _p (tptr tint))
                                             tint)
                                           (Econst_int (Int.repr 1) tint)
                                           tint) tint)
                            (Sassign (Evar _failures tint)
                              (Ebinop Oadd (Evar _failures tint)
                                (Econst_int (Int.repr 1) tint) tint))
                            Sskip)
                          Sbreak)
                        (Ssequence
                          (Sloop
                            (Ssequence
                              (Sifthenelse (Ebinop One
                                             (Ederef
                                               (Etempvar _p (tptr tint))
                                               tint)
                                             (Econst_int (Int.repr 2) tint)
                                             tint)
                                (Sset _t'6
                                  (Ecast
                                    (Ebinop One
                                      (Ederef (Etempvar _p (tptr tint)) tint)
                                      (Econst_int (Int.repr 3) tint) tint)
                                    tbool))
                                (Sset _t'6 (Econst_int (Int.repr 0) tint)))
                              (Sifthenelse (Eunop Onotbool
                                             (Etempvar _t'6 tint) tint)
                                (Sassign (Evar _failures tint)
                                  (Ebinop Oadd (Evar _failures tint)
                                    (Econst_int (Int.repr 1) tint) tint))
                                Sskip))
                            Sbreak)
                          (Ssequence
                            (Sloop
                              (Sifthenelse (Eunop Onotbool
                                             (Ebinop Oeq
                                               (Ederef
                                                 (Etempvar _p (tptr tint))
                                                 tint)
                                               (Econst_int (Int.repr 1) tint)
                                               tint) tint)
                                (Sassign (Evar _failures tint)
                                  (Ebinop Oadd (Evar _failures tint)
                                    (Econst_int (Int.repr 1) tint) tint))
                                Sskip)
                              Sbreak)
                            (Ssequence
                              (Sloop
                                (Ssequence
                                  (Sifthenelse (Ebinop One
                                                 (Ederef
                                                   (Etempvar _p (tptr tint))
                                                   tint)
                                                 (Econst_int (Int.repr 2) tint)
                                                 tint)
                                    (Sset _t'7
                                      (Ecast
                                        (Ebinop One
                                          (Ederef (Etempvar _p (tptr tint))
                                            tint)
                                          (Econst_int (Int.repr 3) tint)
                                          tint) tbool))
                                    (Sset _t'7
                                      (Econst_int (Int.repr 0) tint)))
                                  (Sifthenelse (Eunop Onotbool
                                                 (Etempvar _t'7 tint) tint)
                                    (Sassign (Evar _failures tint)
                                      (Ebinop Oadd (Evar _failures tint)
                                        (Econst_int (Int.repr 1) tint) tint))
                                    Sskip))
                                Sbreak)
                              (Ssequence
                                (Sloop
                                  (Sifthenelse (Eunop Onotbool
                                                 (Ebinop Oeq
                                                   (Ederef
                                                     (Etempvar _p (tptr tint))
                                                     tint)
                                                   (Econst_int (Int.repr 1) tint)
                                                   tint) tint)
                                    (Sassign (Evar _failures tint)
                                      (Ebinop Oadd (Evar _failures tint)
                                        (Econst_int (Int.repr 1) tint) tint))
                                    Sskip)
                                  Sbreak)
                                (Ssequence
                                  (Sloop
                                    (Ssequence
                                      (Sifthenelse (Ebinop One
                                                     (Ederef
                                                       (Etempvar _p (tptr tint))
                                                       tint)
                                                     (Econst_int (Int.repr 2) tint)
                                                     tint)
                                        (Sset _t'8
                                          (Ecast
                                            (Ebinop One
                                              (Ederef
                                                (Etempvar _p (tptr tint))
                                                tint)
                                              (Econst_int (Int.repr 3) tint)
                                              tint) tbool))
                                        (Sset _t'8
                                          (Econst_int (Int.repr 0) tint)))
                                      (Sifthenelse (Eunop Onotbool
                                                     (Etempvar _t'8 tint)
                                                     tint)
                                        (Sassign (Evar _failures tint)
                                          (Ebinop Oadd (Evar _failures tint)
                                            (Econst_int (Int.repr 1) tint)
                                            tint))
                                        Sskip))
                                    Sbreak)
                                  (Ssequence
                                    (Sloop
                                      (Sifthenelse (Eunop Onotbool
                                                     (Ebinop Oeq
                                                       (Ederef
                                                         (Etempvar _p (tptr tint))
                                                         tint)
                                                       (Econst_int (Int.repr 1) tint)
                                                       tint) tint)
                                        (Sassign (Evar _failures tint)
                                          (Ebinop Oadd (Evar _failures tint)
                                            (Econst_int (Int.repr 1) tint)
                                            tint))
                                        Sskip)
                                      Sbreak)
                                    (Ssequence
                                      (Sloop
                                        (Ssequence
                                          (Sifthenelse (Ebinop One
                                                         (Ederef
                                                           (Etempvar _p (tptr tint))
                                                           tint)
                                                         (Econst_int (Int.repr 2) tint)
                                                         tint)
                                            (Sset _t'9
                                              (Ecast
                                                (Ebinop One
                                                  (Ederef
                                                    (Etempvar _p (tptr tint))
                                                    tint)
                                                  (Econst_int (Int.repr 3) tint)
                                                  tint) tbool))
                                            (Sset _t'9
                                              (Econst_int (Int.repr 0) tint)))
                                          (Sifthenelse (Eunop Onotbool
                                                         (Etempvar _t'9 tint)
                                                         tint)
                                            (Sassign (Evar _failures tint)
                                              (Ebinop Oadd
                                                (Evar _failures tint)
                                                (Econst_int (Int.repr 1) tint)
                                                tint))
                                            Sskip))
                                        Sbreak)
                                      (Ssequence
                                        (Sloop
                                          (Sifthenelse (Eunop Onotbool
                                                         (Ebinop Oeq
                                                           (Ederef
                                                             (Etempvar _p (tptr tint))
                                                             tint)
                                                           (Econst_int (Int.repr 1) tint)
                                                           tint) tint)
                                            (Sassign (Evar _failures tint)
                                              (Ebinop Oadd
                                                (Evar _failures tint)
                                                (Econst_int (Int.repr 1) tint)
                                                tint))
                                            Sskip)
                                          Sbreak)
                                        (Ssequence
                                          (Sloop
                                            (Ssequence
                                              (Sifthenelse (Ebinop One
                                                             (Ederef
                                                               (Etempvar _p (tptr tint))
                                                               tint)
                                                             (Econst_int (Int.repr 2) tint)
                                                             tint)
                                                (Sset _t'10
                                                  (Ecast
                                                    (Ebinop One
                                                      (Ederef
                                                        (Etempvar _p (tptr tint))
                                                        tint)
                                                      (Econst_int (Int.repr 3) tint)
                                                      tint) tbool))
                                                (Sset _t'10
                                                  (Econst_int (Int.repr 0) tint)))
                                              (Sifthenelse (Eunop Onotbool
                                                             (Etempvar _t'10 tint)
                                                             tint)
                                                (Sassign
                                                  (Evar _failures tint)
                                                  (Ebinop Oadd
                                                    (Evar _failures tint)
                                                    (Econst_int (Int.repr 1) tint)
                                                    tint))
                                                Sskip))
                                            Sbreak)
                                          (Ssequence
                                            (Sloop
                                              (Sifthenelse (Eunop Onotbool
                                                             (Ebinop Oeq
                                                               (Ederef
                                                                 (Etempvar _p (tptr tint))
                                                                 tint)
                                                               (Econst_int (Int.repr 1) tint)
                                                               tint) tint)
                                                (Sassign
                                                  (Evar _failures tint)
                                                  (Ebinop Oadd
                                                    (Evar _failures tint)
                                                    (Econst_int (Int.repr 1) tint)
                                                    tint))
                                                Sskip)
                                              Sbreak)
                                            (Ssequence
                                              (Sloop
                                                (Ssequence
                                                  (Sifthenelse (Ebinop One
                                                                 (Ederef
                                                                   (Etempvar _p (tptr tint))
                                                                   tint)
                                                                 (Econst_int (Int.repr 2) tint)
                                                                 tint)
                                                    (Sset _t'11
                                                      (Ecast
                                                        (Ebinop One
                                                          (Ederef
                                                            (Etempvar _p (tptr tint))
                                                            tint)
                                                          (Econst_int (Int.repr 3) tint)
                                                          tint) tbool))
                                                    (Sset _t'11
                                                      (Econst_int (Int.repr 0) tint)))
                                                  (Sifthenelse (Eunop Onotbool
                                                                 (Etempvar _t'11 tint)
                                                                 tint)
                                                    (Sassign
                                                      (Evar _failures tint)
                                                      (Ebinop Oadd
                                                        (Evar _failures tint)
                                                        (Econst_int (Int.repr 1) tint)
                                                        tint))
                                                    Sskip))
                                                Sbreak)
                                              (Ssequence
                                                (Scall None
                                                  (Evar _free (Tfunction
                                                                ((tptr tvoid) ::
                                                                 nil) tvoid
                                                                cc_default))
                                                  ((Etempvar _p (tptr tint)) ::
                                                   nil))
                                                (Sreturn (Some (Evar _failures tint)))))))))))))))))))))))))))
|}.

Definition f_bad_after_many_tests := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tint)) :: (_t'11, tint) :: (_t'10, tint) ::
               (_t'9, tint) :: (_t'8, tint) :: (_t'7, tint) ::
               (_t'6, tint) :: (_t'5, tint) :: (_t'4, tint) ::
               (_t'3, tint) :: (_t'2, tint) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Esizeof tint tulong) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr tint))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
        (Econst_int (Int.repr 1) tint))
      (Ssequence
        (Sloop
          (Sifthenelse (Eunop Onotbool
                         (Ebinop Oeq (Ederef (Etempvar _p (tptr tint)) tint)
                           (Econst_int (Int.repr 1) tint) tint) tint)
            (Sassign (Evar _failures tint)
              (Ebinop Oadd (Evar _failures tint)
                (Econst_int (Int.repr 1) tint) tint))
            Sskip)
          Sbreak)
        (Ssequence
          (Sloop
            (Ssequence
              (Sifthenelse (Ebinop One
                             (Ederef (Etempvar _p (tptr tint)) tint)
                             (Econst_int (Int.repr 2) tint) tint)
                (Sset _t'2
                  (Ecast
                    (Ebinop One (Ederef (Etempvar _p (tptr tint)) tint)
                      (Econst_int (Int.repr 3) tint) tint) tbool))
                (Sset _t'2 (Econst_int (Int.repr 0) tint)))
              (Sifthenelse (Eunop Onotbool (Etempvar _t'2 tint) tint)
                (Sassign (Evar _failures tint)
                  (Ebinop Oadd (Evar _failures tint)
                    (Econst_int (Int.repr 1) tint) tint))
                Sskip))
            Sbreak)
          (Ssequence
            (Sloop
              (Sifthenelse (Eunop Onotbool
                             (Ebinop Oeq
                               (Ederef (Etempvar _p (tptr tint)) tint)
                               (Econst_int (Int.repr 1) tint) tint) tint)
                (Sassign (Evar _failures tint)
                  (Ebinop Oadd (Evar _failures tint)
                    (Econst_int (Int.repr 1) tint) tint))
                Sskip)
              Sbreak)
            (Ssequence
              (Sloop
                (Ssequence
                  (Sifthenelse (Ebinop One
                                 (Ederef (Etempvar _p (tptr tint)) tint)
                                 (Econst_int (Int.repr 2) tint) tint)
                    (Sset _t'3
                      (Ecast
                        (Ebinop One (Ederef (Etempvar _p (tptr tint)) tint)
                          (Econst_int (Int.repr 3) tint) tint) tbool))
                    (Sset _t'3 (Econst_int (Int.repr 0) tint)))
                  (Sifthenelse (Eunop Onotbool (Etempvar _t'3 tint) tint)
                    (Sassign (Evar _failures tint)
                      (Ebinop Oadd (Evar _failures tint)
                        (Econst_int (Int.repr 1) tint) tint))
                    Sskip))
                Sbreak)
              (Ssequence
                (Sloop
                  (Sifthenelse (Eunop Onotbool
                                 (Ebinop Oeq
                                   (Ederef (Etempvar _p (tptr tint)) tint)
                                   (Econst_int (Int.repr 1) tint) tint) tint)
                    (Sassign (Evar _failures tint)
                      (Ebinop Oadd (Evar _failures tint)
                        (Econst_int (Int.repr 1) tint) tint))
                    Sskip)
                  Sbreak)
                (Ssequence
                  (Sloop
                    (Ssequence
                      (Sifthenelse (Ebinop One
                                     (Ederef (Etempvar _p (tptr tint)) tint)
                                     (Econst_int (Int.repr 2) tint) tint)
                        (Sset _t'4
                          (Ecast
                            (Ebinop One
                              (Ederef (Etempvar _p (tptr tint)) tint)
                              (Econst_int (Int.repr 3) tint) tint) tbool))
                        (Sset _t'4 (Econst_int (Int.repr 0) tint)))
                      (Sifthenelse (Eunop Onotbool (Etempvar _t'4 tint) tint)
                        (Sassign (Evar _failures tint)
                          (Ebinop Oadd (Evar _failures tint)
                            (Econst_int (Int.repr 1) tint) tint))
                        Sskip))
                    Sbreak)
                  (Ssequence
                    (Sloop
                      (Sifthenelse (Eunop Onotbool
                                     (Ebinop Oeq
                                       (Ederef (Etempvar _p (tptr tint))
                                         tint) (Econst_int (Int.repr 1) tint)
                                       tint) tint)
                        (Sassign (Evar _failures tint)
                          (Ebinop Oadd (Evar _failures tint)
                            (Econst_int (Int.repr 1) tint) tint))
                        Sskip)
                      Sbreak)
                    (Ssequence
                      (Sloop
                        (Ssequence
                          (Sifthenelse (Ebinop One
                                         (Ederef (Etempvar _p (tptr tint))
                                           tint)
                                         (Econst_int (Int.repr 2) tint) tint)
                            (Sset _t'5
                              (Ecast
                                (Ebinop One
                                  (Ederef (Etempvar _p (tptr tint)) tint)
                                  (Econst_int (Int.repr 3) tint) tint) tbool))
                            (Sset _t'5 (Econst_int (Int.repr 0) tint)))
                          (Sifthenelse (Eunop Onotbool (Etempvar _t'5 tint)
                                         tint)
                            (Sassign (Evar _failures tint)
                              (Ebinop Oadd (Evar _failures tint)
                                (Econst_int (Int.repr 1) tint) tint))
                            Sskip))
                        Sbreak)
                      (Ssequence
                        (Sloop
                          (Sifthenelse (Eunop Onotbool
                                         (Ebinop Oeq
                                           (Ederef (Etempvar _p (tptr tint))
                                             tint)
                                           (Econst_int (Int.repr 1) tint)
                                           tint) tint)
                            (Sassign (Evar _failures tint)
                              (Ebinop Oadd (Evar _failures tint)
                                (Econst_int (Int.repr 1) tint) tint))
                            Sskip)
                          Sbreak)
                        (Ssequence
                          (Sloop
                            (Ssequence
                              (Sifthenelse (Ebinop One
                                             (Ederef
                                               (Etempvar _p (tptr tint))
                                               tint)
                                             (Econst_int (Int.repr 2) tint)
                                             tint)
                                (Sset _t'6
                                  (Ecast
                                    (Ebinop One
                                      (Ederef (Etempvar _p (tptr tint)) tint)
                                      (Econst_int (Int.repr 3) tint) tint)
                                    tbool))
                                (Sset _t'6 (Econst_int (Int.repr 0) tint)))
                              (Sifthenelse (Eunop Onotbool
                                             (Etempvar _t'6 tint) tint)
                                (Sassign (Evar _failures tint)
                                  (Ebinop Oadd (Evar _failures tint)
                                    (Econst_int (Int.repr 1) tint) tint))
                                Sskip))
                            Sbreak)
                          (Ssequence
                            (Sloop
                              (Sifthenelse (Eunop Onotbool
                                             (Ebinop Oeq
                                               (Ederef
                                                 (Etempvar _p (tptr tint))
                                                 tint)
                                               (Econst_int (Int.repr 1) tint)
                                               tint) tint)
                                (Sassign (Evar _failures tint)
                                  (Ebinop Oadd (Evar _failures tint)
                                    (Econst_int (Int.repr 1) tint) tint))
                                Sskip)
                              Sbreak)
                            (Ssequence
                              (Sloop
                                (Ssequence
                                  (Sifthenelse (Ebinop One
                                                 (Ederef
                                                   (Etempvar _p (tptr tint))
                                                   tint)
                                                 (Econst_int (Int.repr 2) tint)
                                                 tint)
                                    (Sset _t'7
                                      (Ecast
                                        (Ebinop One
                                          (Ederef (Etempvar _p (tptr tint))
                                            tint)
                                          (Econst_int (Int.repr 3) tint)
                                          tint) tbool))
                                    (Sset _t'7
                                      (Econst_int (Int.repr 0) tint)))
                                  (Sifthenelse (Eunop Onotbool
                                                 (Etempvar _t'7 tint) tint)
                                    (Sassign (Evar _failures tint)
                                      (Ebinop Oadd (Evar _failures tint)
                                        (Econst_int (Int.repr 1) tint) tint))
                                    Sskip))
                                Sbreak)
                              (Ssequence
                                (Sloop
                                  (Sifthenelse (Eunop Onotbool
                                                 (Ebinop Oeq
                                                   (Ederef
                                                     (Etempvar _p (tptr tint))
                                                     tint)
                                                   (Econst_int (Int.repr 1) tint)
                                                   tint) tint)
                                    (Sassign (Evar _failures tint)
                                      (Ebinop Oadd (Evar _failures tint)
                                        (Econst_int (Int.repr 1) tint) tint))
                                    Sskip)
                                  Sbreak)
                                (Ssequence
                                  (Sloop
                                    (Ssequence
                                      (Sifthenelse (Ebinop One
                                                     (Ederef
                                                       (Etempvar _p (tptr tint))
                                                       tint)
                                                     (Econst_int (Int.repr 2) tint)
                                                     tint)
                                        (Sset _t'8
                                          (Ecast
                                            (Ebinop One
                                              (Ederef
                                                (Etempvar _p (tptr tint))
                                                tint)
                                              (Econst_int (Int.repr 3) tint)
                                              tint) tbool))
                                        (Sset _t'8
                                          (Econst_int (Int.repr 0) tint)))
                                      (Sifthenelse (Eunop Onotbool
                                                     (Etempvar _t'8 tint)
                                                     tint)
                                        (Sassign (Evar _failures tint)
                                          (Ebinop Oadd (Evar _failures tint)
                                            (Econst_int (Int.repr 1) tint)
                                            tint))
                                        Sskip))
                                    Sbreak)
                                  (Ssequence
                                    (Sloop
                                      (Sifthenelse (Eunop Onotbool
                                                     (Ebinop Oeq
                                                       (Ederef
                                                         (Etempvar _p (tptr tint))
                                                         tint)
                                                       (Econst_int (Int.repr 1) tint)
                                                       tint) tint)
                                        (Sassign (Evar _failures tint)
                                          (Ebinop Oadd (Evar _failures tint)
                                            (Econst_int (Int.repr 1) tint)
                                            tint))
                                        Sskip)
                                      Sbreak)
                                    (Ssequence
                                      (Sloop
                                        (Ssequence
                                          (Sifthenelse (Ebinop One
                                                         (Ederef
                                                           (Etempvar _p (tptr tint))
                                                           tint)
                                                         (Econst_int (Int.repr 2) tint)
                                                         tint)
                                            (Sset _t'9
                                              (Ecast
                                                (Ebinop One
                                                  (Ederef
                                                    (Etempvar _p (tptr tint))
                                                    tint)
                                                  (Econst_int (Int.repr 3) tint)
                                                  tint) tbool))
                                            (Sset _t'9
                                              (Econst_int (Int.repr 0) tint)))
                                          (Sifthenelse (Eunop Onotbool
                                                         (Etempvar _t'9 tint)
                                                         tint)
                                            (Sassign (Evar _failures tint)
                                              (Ebinop Oadd
                                                (Evar _failures tint)
                                                (Econst_int (Int.repr 1) tint)
                                                tint))
                                            Sskip))
                                        Sbreak)
                                      (Ssequence
                                        (Sloop
                                          (Sifthenelse (Eunop Onotbool
                                                         (Ebinop Oeq
                                                           (Ederef
                                                             (Etempvar _p (tptr tint))
                                                             tint)
                                                           (Econst_int (Int.repr 1) tint)
                                                           tint) tint)
                                            (Sassign (Evar _failures tint)
                                              (Ebinop Oadd
                                                (Evar _failures tint)
                                                (Econst_int (Int.repr 1) tint)
                                                tint))
                                            Sskip)
                                          Sbreak)
                                        (Ssequence
                                          (Sloop
                                            (Ssequence
                                              (Sifthenelse (Ebinop One
                                                             (Ederef
                                                               (Etempvar _p (tptr tint))
                                                               tint)
                                                             (Econst_int (Int.repr 2) tint)
                                                             tint)
                                                (Sset _t'10
                                                  (Ecast
                                                    (Ebinop One
                                                      (Ederef
                                                        (Etempvar _p (tptr tint))
                                                        tint)
                                                      (Econst_int (Int.repr 3) tint)
                                                      tint) tbool))
                                                (Sset _t'10
                                                  (Econst_int (Int.repr 0) tint)))
                                              (Sifthenelse (Eunop Onotbool
                                                             (Etempvar _t'10 tint)
                                                             tint)
                                                (Sassign
                                                  (Evar _failures tint)
                                                  (Ebinop Oadd
                                                    (Evar _failures tint)
                                                    (Econst_int (Int.repr 1) tint)
                                                    tint))
                                                Sskip))
                                            Sbreak)
                                          (Ssequence
                                            (Sloop
                                              (Sifthenelse (Eunop Onotbool
                                                             (Ebinop Oeq
                                                               (Ederef
                                                                 (Etempvar _p (tptr tint))
                                                                 tint)
                                                               (Econst_int (Int.repr 1) tint)
                                                               tint) tint)
                                                (Sassign
                                                  (Evar _failures tint)
                                                  (Ebinop Oadd
                                                    (Evar _failures tint)
                                                    (Econst_int (Int.repr 1) tint)
                                                    tint))
                                                Sskip)
                                              Sbreak)
                                            (Ssequence
                                              (Sloop
                                                (Ssequence
                                                  (Sifthenelse (Ebinop One
                                                                 (Ederef
                                                                   (Etempvar _p (tptr tint))
                                                                   tint)
                                                                 (Econst_int (Int.repr 2) tint)
                                                                 tint)
                                                    (Sset _t'11
                                                      (Ecast
                                                        (Ebinop One
                                                          (Ederef
                                                            (Etempvar _p (tptr tint))
                                                            tint)
                                                          (Econst_int (Int.repr 3) tint)
                                                          tint) tbool))
                                                    (Sset _t'11
                                                      (Econst_int (Int.repr 0) tint)))
                                                  (Sifthenelse (Eunop Onotbool
                                                                 (Etempvar _t'11 tint)
                                                                 tint)
                                                    (Sassign
                                                      (Evar _failures tint)
                                                      (Ebinop Oadd
                                                        (Evar _failures tint)
                                                        (Econst_int (Int.repr 1) tint)
                                                        tint))
                                                    Sskip))
                                                Sbreak)
                                              (Ssequence
                                                (Scall None
                                                  (Evar _free (Tfunction
                                                                ((tptr tvoid) ::
                                                                 nil) tvoid
                                                                cc_default))
                                                  ((Etempvar _p (tptr tint)) ::
                                                   nil))
                                                (Sreturn (Some (Ederef
                                                                 (Etempvar _p (tptr tint))
                                                                 tint)))))))))))))))))))))))))))
|}.

Definition f_bad_one_branch := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tint)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Esizeof tint tulong) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr tint))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
        (Econst_int (Int.repr 1) tint))
      (Ssequence
        (Sloop
          (Sifthenelse (Eunop Onotbool
                         (Ebinop Oeq (Ederef (Etempvar _p (tptr tint)) tint)
                           (Econst_int (Int.repr 1) tint) tint) tint)
            (Sassign (Evar _failures tint)
              (Ebinop Oadd (Evar _failures tint)
                (Econst_int (Int.repr 1) tint) tint))
            Sskip)
          Sbreak)
        (Ssequence
          (Sloop
            (Sifthenelse (Eunop Onotbool
                           (Ebinop Oeq
                             (Ederef (Etempvar _p (tptr tint)) tint)
                             (Econst_int (Int.repr 1) tint) tint) tint)
              (Sassign (Evar _failures tint)
                (Ebinop Oadd (Evar _failures tint)
                  (Econst_int (Int.repr 1) tint) tint))
              Sskip)
            Sbreak)
          (Ssequence
            (Sloop
              (Sifthenelse (Eunop Onotbool
                             (Ebinop Oeq
                               (Ederef (Etempvar _p (tptr tint)) tint)
                               (Econst_int (Int.repr 1) tint) tint) tint)
                (Sassign (Evar _failures tint)
                  (Ebinop Oadd (Evar _failures tint)
                    (Econst_int (Int.repr 1) tint) tint))
                Sskip)
              Sbreak)
            (Ssequence
              (Sloop
                (Sifthenelse (Eunop Onotbool
                               (Ebinop Oeq
                                 (Ederef (Etempvar _p (tptr tint)) tint)
                                 (Econst_int (Int.repr 1) tint) tint) tint)
                  (Sassign (Evar _failures tint)
                    (Ebinop Oadd (Evar _failures tint)
                      (Econst_int (Int.repr 1) tint) tint))
                  Sskip)
                Sbreak)
              (Ssequence
                (Sloop
                  (Sifthenelse (Eunop Onotbool
                                 (Ebinop Oeq
                                   (Ederef (Etempvar _p (tptr tint)) tint)
                                   (Econst_int (Int.repr 1) tint) tint) tint)
                    (Sassign (Evar _failures tint)
                      (Ebinop Oadd (Evar _failures tint)
                        (Econst_int (Int.repr 1) tint) tint))
                    Sskip)
                  Sbreak)
                (Ssequence
                  (Sloop
                    (Sifthenelse (Eunop Onotbool
                                   (Ebinop Oeq
                                     (Ederef (Etempvar _p (tptr tint)) tint)
                                     (Econst_int (Int.repr 1) tint) tint)
                                   tint)
                      (Sassign (Evar _failures tint)
                        (Ebinop Oadd (Evar _failures tint)
                          (Econst_int (Int.repr 1) tint) tint))
                      Sskip)
                    Sbreak)
                  (Ssequence
                    (Sloop
                      (Sifthenelse (Eunop Onotbool
                                     (Ebinop Oeq
                                       (Ederef (Etempvar _p (tptr tint))
                                         tint) (Econst_int (Int.repr 1) tint)
                                       tint) tint)
                        (Sassign (Evar _failures tint)
                          (Ebinop Oadd (Evar _failures tint)
                            (Econst_int (Int.repr 1) tint) tint))
                        Sskip)
                      Sbreak)
                    (Ssequence
                      (Sloop
                        (Sifthenelse (Eunop Onotbool
                                       (Ebinop Oeq
                                         (Ederef (Etempvar _p (tptr tint))
                                           tint)
                                         (Econst_int (Int.repr 1) tint) tint)
                                       tint)
                          (Sassign (Evar _failures tint)
                            (Ebinop Oadd (Evar _failures tint)
                              (Econst_int (Int.repr 1) tint) tint))
                          Sskip)
                        Sbreak)
                      (Ssequence
                        (Sloop
                          (Sifthenelse (Eunop Onotbool
                                         (Ebinop Oeq
                                           (Ederef (Etempvar _p (tptr tint))
                                             tint)
                                           (Econst_int (Int.repr 1) tint)
                                           tint) tint)
                            (Sassign (Evar _failures tint)
                              (Ebinop Oadd (Evar _failures tint)
                                (Econst_int (Int.repr 1) tint) tint))
                            Sskip)
                          Sbreak)
                        (Ssequence
                          (Sloop
                            (Sifthenelse (Eunop Onotbool
                                           (Ebinop Oeq
                                             (Ederef
                                               (Etempvar _p (tptr tint))
                                               tint)
                                             (Econst_int (Int.repr 1) tint)
                                             tint) tint)
                              (Sassign (Evar _failures tint)
                                (Ebinop Oadd (Evar _failures tint)
                                  (Econst_int (Int.repr 1) tint) tint))
                              Sskip)
                            Sbreak)
                          (Ssequence
                            (Sifthenelse (Ebinop Oeq (Evar _failures tint)
                                           (Econst_int (Int.repr 7) tint)
                                           tint)
                              (Scall None
                                (Evar _free (Tfunction ((tptr tvoid) :: nil)
                                              tvoid cc_default))
                                ((Etempvar _p (tptr tint)) :: nil))
                              Sskip)
                            (Ssequence
                              (Sloop
                                (Sifthenelse (Eunop Onotbool
                                               (Ebinop One
                                                 (Evar _failures tint)
                                                 (Econst_int (Int.repr 1) tint)
                                                 tint) tint)
                                  (Sassign (Evar _failures tint)
                                    (Ebinop Oadd (Evar _failures tint)
                                      (Econst_int (Int.repr 1) tint) tint))
                                  Sskip)
                                Sbreak)
                              (Ssequence
                                (Sloop
                                  (Sifthenelse (Eunop Onotbool
                                                 (Ebinop One
                                                   (Evar _failures tint)
                                                   (Econst_int (Int.repr 1) tint)
                                                   tint) tint)
                                    (Sassign (Evar _failures tint)
                                      (Ebinop Oadd (Evar _failures tint)
                                        (Econst_int (Int.repr 1) tint) tint))
                                    Sskip)
                                  Sbreak)
                                (Ssequence
                                  (Sloop
                                    (Sifthenelse (Eunop Onotbool
                                                   (Ebinop One
                                                     (Evar _failures tint)
                                                     (Econst_int (Int.repr 1) tint)
                                                     tint) tint)
                                      (Sassign (Evar _failures tint)
                                        (Ebinop Oadd (Evar _failures tint)
                                          (Econst_int (Int.repr 1) tint)
                                          tint))
                                      Sskip)
                                    Sbreak)
                                  (Ssequence
                                    (Sloop
                                      (Sifthenelse (Eunop Onotbool
                                                     (Ebinop One
                                                       (Evar _failures tint)
                                                       (Econst_int (Int.repr 1) tint)
                                                       tint) tint)
                                        (Sassign (Evar _failures tint)
                                          (Ebinop Oadd (Evar _failures tint)
                                            (Econst_int (Int.repr 1) tint)
                                            tint))
                                        Sskip)
                                      Sbreak)
                                    (Ssequence
                                      (Sloop
                                        (Sifthenelse (Eunop Onotbool
                                                       (Ebinop One
                                                         (Evar _failures tint)
                                                         (Econst_int (Int.repr 1) tint)
                                                         tint) tint)
                                          (Sassign (Evar _failures tint)
                                            (Ebinop Oadd
                                              (Evar _failures tint)
                                              (Econst_int (Int.repr 1) tint)
                                              tint))
                                          Sskip)
                                        Sbreak)
                                      (Ssequence
                                        (Sloop
                                          (Sifthenelse (Eunop Onotbool
                                                         (Ebinop One
                                                           (Evar _failures tint)
                                                           (Econst_int (Int.repr 1) tint)
                                                           tint) tint)
                                            (Sassign (Evar _failures tint)
                                              (Ebinop Oadd
                                                (Evar _failures tint)
                                                (Econst_int (Int.repr 1) tint)
                                                tint))
                                            Sskip)
                                          Sbreak)
                                        (Ssequence
                                          (Sloop
                                            (Sifthenelse (Eunop Onotbool
                                                           (Ebinop One
                                                             (Evar _failures tint)
                                                             (Econst_int (Int.repr 1) tint)
                                                             tint) tint)
                                              (Sassign (Evar _failures tint)
                                                (Ebinop Oadd
                                                  (Evar _failures tint)
                                                  (Econst_int (Int.repr 1) tint)
                                                  tint))
                                              Sskip)
                                            Sbreak)
                                          (Ssequence
                                            (Sloop
                                              (Sifthenelse (Eunop Onotbool
                                                             (Ebinop One
                                                               (Evar _failures tint)
                                                               (Econst_int (Int.repr 1) tint)
                                                               tint) tint)
                                                (Sassign
                                                  (Evar _failures tint)
                                                  (Ebinop Oadd
                                                    (Evar _failures tint)
                                                    (Econst_int (Int.repr 1) tint)
                                                    tint))
                                                Sskip)
                                              Sbreak)
                                            (Ssequence
                                              (Sloop
                                                (Sifthenelse (Eunop Onotbool
                                                               (Ebinop One
                                                                 (Evar _failures tint)
                                                                 (Econst_int (Int.repr 1) tint)
                                                                 tint) tint)
                                                  (Sassign
                                                    (Evar _failures tint)
                                                    (Ebinop Oadd
                                                      (Evar _failures tint)
                                                      (Econst_int (Int.repr 1) tint)
                                                      tint))
                                                  Sskip)
                                                Sbreak)
                                              (Ssequence
                                                (Sloop
                                                  (Sifthenelse (Eunop Onotbool
                                                                 (Ebinop One
                                                                   (Evar _failures tint)
                                                                   (Econst_int (Int.repr 1) tint)
                                                                   tint)
                                                                 tint)
                                                    (Sassign
                                                      (Evar _failures tint)
                                                      (Ebinop Oadd
                                                        (Evar _failures tint)
                                                        (Econst_int (Int.repr 1) tint)
                                                        tint))
                                                    Sskip)
                                                  Sbreak)
                                                (Ssequence
                                                  (Scall None
                                                    (Evar _free (Tfunction
                                                                  ((tptr tvoid) ::
                                                                   nil) tvoid
                                                                  cc_default))
                                                    ((Etempvar _p (tptr tint)) ::
                                                     nil))
                                                  (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))))))))))))))))))))))
|}.

Definition f_bad_other_branch := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tint)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Esizeof tint tulong) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr tint))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sloop
        (Sifthenelse (Eunop Onotbool
                       (Ebinop One (Evar _failures tint)
                         (Econst_int (Int.repr 1) tint) tint) tint)
          (Sassign (Evar _failures tint)
            (Ebinop Oadd (Evar _failures tint) (Econst_int (Int.repr 1) tint)
              tint))
          Sskip)
        Sbreak)
      (Ssequence
        (Sloop
          (Sifthenelse (Eunop Onotbool
                         (Ebinop One (Evar _failures tint)
                           (Econst_int (Int.repr 1) tint) tint) tint)
            (Sassign (Evar _failures tint)
              (Ebinop Oadd (Evar _failures tint)
                (Econst_int (Int.repr 1) tint) tint))
            Sskip)
          Sbreak)
        (Ssequence
          (Sloop
            (Sifthenelse (Eunop Onotbool
                           (Ebinop One (Evar _failures tint)
                             (Econst_int (Int.repr 1) tint) tint) tint)
              (Sassign (Evar _failures tint)
                (Ebinop Oadd (Evar _failures tint)
                  (Econst_int (Int.repr 1) tint) tint))
              Sskip)
            Sbreak)
          (Ssequence
            (Sloop
              (Sifthenelse (Eunop Onotbool
                             (Ebinop One (Evar _failures tint)
                               (Econst_int (Int.repr 1) tint) tint) tint)
                (Sassign (Evar _failures tint)
                  (Ebinop Oadd (Evar _failures tint)
                    (Econst_int (Int.repr 1) tint) tint))
                Sskip)
              Sbreak)
            (Ssequence
              (Sloop
                (Sifthenelse (Eunop Onotbool
                               (Ebinop One (Evar _failures tint)
                                 (Econst_int (Int.repr 1) tint) tint) tint)
                  (Sassign (Evar _failures tint)
                    (Ebinop Oadd (Evar _failures tint)
                      (Econst_int (Int.repr 1) tint) tint))
                  Sskip)
                Sbreak)
              (Ssequence
                (Sloop
                  (Sifthenelse (Eunop Onotbool
                                 (Ebinop One (Evar _failures tint)
                                   (Econst_int (Int.repr 1) tint) tint) tint)
                    (Sassign (Evar _failures tint)
                      (Ebinop Oadd (Evar _failures tint)
                        (Econst_int (Int.repr 1) tint) tint))
                    Sskip)
                  Sbreak)
                (Ssequence
                  (Sloop
                    (Sifthenelse (Eunop Onotbool
                                   (Ebinop One (Evar _failures tint)
                                     (Econst_int (Int.repr 1) tint) tint)
                                   tint)
                      (Sassign (Evar _failures tint)
                        (Ebinop Oadd (Evar _failures tint)
                          (Econst_int (Int.repr 1) tint) tint))
                      Sskip)
                    Sbreak)
                  (Ssequence
                    (Sloop
                      (Sifthenelse (Eunop Onotbool
                                     (Ebinop One (Evar _failures tint)
                                       (Econst_int (Int.repr 1) tint) tint)
                                     tint)
                        (Sassign (Evar _failures tint)
                          (Ebinop Oadd (Evar _failures tint)
                            (Econst_int (Int.repr 1) tint) tint))
                        Sskip)
                      Sbreak)
                    (Ssequence
                      (Sloop
                        (Sifthenelse (Eunop Onotbool
                                       (Ebinop One (Evar _failures tint)
                                         (Econst_int (Int.repr 1) tint) tint)
                                       tint)
                          (Sassign (Evar _failures tint)
                            (Ebinop Oadd (Evar _failures tint)
                              (Econst_int (Int.repr 1) tint) tint))
                          Sskip)
                        Sbreak)
                      (Ssequence
                        (Sloop
                          (Sifthenelse (Eunop Onotbool
                                         (Ebinop One (Evar _failures tint)
                                           (Econst_int (Int.repr 1) tint)
                                           tint) tint)
                            (Sassign (Evar _failures tint)
                              (Ebinop Oadd (Evar _failures tint)
                                (Econst_int (Int.repr 1) tint) tint))
                            Sskip)
                          Sbreak)
                        (Ssequence
                          (Sifthenelse (Ebinop Oeq (Evar _failures tint)
                                         (Econst_int (Int.repr 7) tint) tint)
                            (Sassign (Evar _failures tint)
                              (Econst_int (Int.repr 0) tint))
                            (Scall None
                              (Evar _free (Tfunction ((tptr tvoid) :: nil)
                                            tvoid cc_default))
                              ((Etempvar _p (tptr tint)) :: nil)))
                          (Ssequence
                            (Sloop
                              (Sifthenelse (Eunop Onotbool
                                             (Ebinop One
                                               (Evar _failures tint)
                                               (Econst_int (Int.repr 1) tint)
                                               tint) tint)
                                (Sassign (Evar _failures tint)
                                  (Ebinop Oadd (Evar _failures tint)
                                    (Econst_int (Int.repr 1) tint) tint))
                                Sskip)
                              Sbreak)
                            (Ssequence
                              (Sloop
                                (Sifthenelse (Eunop Onotbool
                                               (Ebinop One
                                                 (Evar _failures tint)
                                                 (Econst_int (Int.repr 1) tint)
                                                 tint) tint)
                                  (Sassign (Evar _failures tint)
                                    (Ebinop Oadd (Evar _failures tint)
                                      (Econst_int (Int.repr 1) tint) tint))
                                  Sskip)
                                Sbreak)
                              (Ssequence
                                (Sloop
                                  (Sifthenelse (Eunop Onotbool
                                                 (Ebinop One
                                                   (Evar _failures tint)
                                                   (Econst_int (Int.repr 1) tint)
                                                   tint) tint)
                                    (Sassign (Evar _failures tint)
                                      (Ebinop Oadd (Evar _failures tint)
                                        (Econst_int (Int.repr 1) tint) tint))
                                    Sskip)
                                  Sbreak)
                                (Ssequence
                                  (Sloop
                                    (Sifthenelse (Eunop Onotbool
                                                   (Ebinop One
                                                     (Evar _failures tint)
                                                     (Econst_int (Int.repr 1) tint)
                                                     tint) tint)
                                      (Sassign (Evar _failures tint)
                                        (Ebinop Oadd (Evar _failures tint)
                                          (Econst_int (Int.repr 1) tint)
                                          tint))
                                      Sskip)
                                    Sbreak)
                                  (Ssequence
                                    (Sloop
                                      (Sifthenelse (Eunop Onotbool
                                                     (Ebinop One
                                                       (Evar _failures tint)
                                                       (Econst_int (Int.repr 1) tint)
                                                       tint) tint)
                                        (Sassign (Evar _failures tint)
                                          (Ebinop Oadd (Evar _failures tint)
                                            (Econst_int (Int.repr 1) tint)
                                            tint))
                                        Sskip)
                                      Sbreak)
                                    (Ssequence
                                      (Sloop
                                        (Sifthenelse (Eunop Onotbool
                                                       (Ebinop One
                                                         (Evar _failures tint)
                                                         (Econst_int (Int.repr 1) tint)
                                                         tint) tint)
                                          (Sassign (Evar _failures tint)
                                            (Ebinop Oadd
                                              (Evar _failures tint)
                                              (Econst_int (Int.repr 1) tint)
                                              tint))
                                          Sskip)
                                        Sbreak)
                                      (Ssequence
                                        (Sloop
                                          (Sifthenelse (Eunop Onotbool
                                                         (Ebinop One
                                                           (Evar _failures tint)
                                                           (Econst_int (Int.repr 1) tint)
                                                           tint) tint)
                                            (Sassign (Evar _failures tint)
                                              (Ebinop Oadd
                                                (Evar _failures tint)
                                                (Econst_int (Int.repr 1) tint)
                                                tint))
                                            Sskip)
                                          Sbreak)
                                        (Ssequence
                                          (Sloop
                                            (Sifthenelse (Eunop Onotbool
                                                           (Ebinop One
                                                             (Evar _failures tint)
                                                             (Econst_int (Int.repr 1) tint)
                                                             tint) tint)
                                              (Sassign (Evar _failures tint)
                                                (Ebinop Oadd
                                                  (Evar _failures tint)
                                                  (Econst_int (Int.repr 1) tint)
                                                  tint))
                                              Sskip)
                                            Sbreak)
                                          (Ssequence
                                            (Sloop
                                              (Sifthenelse (Eunop Onotbool
                                                             (Ebinop One
                                                               (Evar _failures tint)
                                                               (Econst_int (Int.repr 1) tint)
                                                               tint) tint)
                                                (Sassign
                                                  (Evar _failures tint)
                                                  (Ebinop Oadd
                                                    (Evar _failures tint)
                                                    (Econst_int (Int.repr 1) tint)
                                                    tint))
                                                Sskip)
                                              Sbreak)
                                            (Ssequence
                                              (Sloop
                                                (Sifthenelse (Eunop Onotbool
                                                               (Ebinop One
                                                                 (Evar _failures tint)
                                                                 (Econst_int (Int.repr 1) tint)
                                                                 tint) tint)
                                                  (Sassign
                                                    (Evar _failures tint)
                                                    (Ebinop Oadd
                                                      (Evar _failures tint)
                                                      (Econst_int (Int.repr 1) tint)
                                                      tint))
                                                  Sskip)
                                                Sbreak)
                                              (Ssequence
                                                (Scall None
                                                  (Evar _free (Tfunction
                                                                ((tptr tvoid) ::
                                                                 nil) tvoid
                                                                cc_default))
                                                  ((Etempvar _p (tptr tint)) ::
                                                   nil))
                                                (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))))))))))))))))))))
|}.

Definition f_bad_leak_in_one_branch := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tint)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Esizeof tint tulong) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr tint))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sloop
        (Sifthenelse (Eunop Onotbool
                       (Ebinop One (Evar _failures tint)
                         (Econst_int (Int.repr 1) tint) tint) tint)
          (Sassign (Evar _failures tint)
            (Ebinop Oadd (Evar _failures tint) (Econst_int (Int.repr 1) tint)
              tint))
          Sskip)
        Sbreak)
      (Ssequence
        (Sloop
          (Sifthenelse (Eunop Onotbool
                         (Ebinop One (Evar _failures tint)
                           (Econst_int (Int.repr 1) tint) tint) tint)
            (Sassign (Evar _failures tint)
              (Ebinop Oadd (Evar _failures tint)
                (Econst_int (Int.repr 1) tint) tint))
            Sskip)
          Sbreak)
        (Ssequence
          (Sloop
            (Sifthenelse (Eunop Onotbool
                           (Ebinop One (Evar _failures tint)
                             (Econst_int (Int.repr 1) tint) tint) tint)
              (Sassign (Evar _failures tint)
                (Ebinop Oadd (Evar _failures tint)
                  (Econst_int (Int.repr 1) tint) tint))
              Sskip)
            Sbreak)
          (Ssequence
            (Sloop
              (Sifthenelse (Eunop Onotbool
                             (Ebinop One (Evar _failures tint)
                               (Econst_int (Int.repr 1) tint) tint) tint)
                (Sassign (Evar _failures tint)
                  (Ebinop Oadd (Evar _failures tint)
                    (Econst_int (Int.repr 1) tint) tint))
                Sskip)
              Sbreak)
            (Ssequence
              (Sloop
                (Sifthenelse (Eunop Onotbool
                               (Ebinop One (Evar _failures tint)
                                 (Econst_int (Int.repr 1) tint) tint) tint)
                  (Sassign (Evar _failures tint)
                    (Ebinop Oadd (Evar _failures tint)
                      (Econst_int (Int.repr 1) tint) tint))
                  Sskip)
                Sbreak)
              (Ssequence
                (Sloop
                  (Sifthenelse (Eunop Onotbool
                                 (Ebinop One (Evar _failures tint)
                                   (Econst_int (Int.repr 1) tint) tint) tint)
                    (Sassign (Evar _failures tint)
                      (Ebinop Oadd (Evar _failures tint)
                        (Econst_int (Int.repr 1) tint) tint))
                    Sskip)
                  Sbreak)
                (Ssequence
                  (Sloop
                    (Sifthenelse (Eunop Onotbool
                                   (Ebinop One (Evar _failures tint)
                                     (Econst_int (Int.repr 1) tint) tint)
                                   tint)
                      (Sassign (Evar _failures tint)
                        (Ebinop Oadd (Evar _failures tint)
                          (Econst_int (Int.repr 1) tint) tint))
                      Sskip)
                    Sbreak)
                  (Ssequence
                    (Sloop
                      (Sifthenelse (Eunop Onotbool
                                     (Ebinop One (Evar _failures tint)
                                       (Econst_int (Int.repr 1) tint) tint)
                                     tint)
                        (Sassign (Evar _failures tint)
                          (Ebinop Oadd (Evar _failures tint)
                            (Econst_int (Int.repr 1) tint) tint))
                        Sskip)
                      Sbreak)
                    (Ssequence
                      (Sloop
                        (Sifthenelse (Eunop Onotbool
                                       (Ebinop One (Evar _failures tint)
                                         (Econst_int (Int.repr 1) tint) tint)
                                       tint)
                          (Sassign (Evar _failures tint)
                            (Ebinop Oadd (Evar _failures tint)
                              (Econst_int (Int.repr 1) tint) tint))
                          Sskip)
                        Sbreak)
                      (Ssequence
                        (Sloop
                          (Sifthenelse (Eunop Onotbool
                                         (Ebinop One (Evar _failures tint)
                                           (Econst_int (Int.repr 1) tint)
                                           tint) tint)
                            (Sassign (Evar _failures tint)
                              (Ebinop Oadd (Evar _failures tint)
                                (Econst_int (Int.repr 1) tint) tint))
                            Sskip)
                          Sbreak)
                        (Ssequence
                          (Sifthenelse (Ebinop One (Evar _failures tint)
                                         (Econst_int (Int.repr 7) tint) tint)
                            (Scall None
                              (Evar _free (Tfunction ((tptr tvoid) :: nil)
                                            tvoid cc_default))
                              ((Etempvar _p (tptr tint)) :: nil))
                            Sskip)
                          (Ssequence
                            (Sloop
                              (Sifthenelse (Eunop Onotbool
                                             (Ebinop One
                                               (Evar _failures tint)
                                               (Econst_int (Int.repr 1) tint)
                                               tint) tint)
                                (Sassign (Evar _failures tint)
                                  (Ebinop Oadd (Evar _failures tint)
                                    (Econst_int (Int.repr 1) tint) tint))
                                Sskip)
                              Sbreak)
                            (Ssequence
                              (Sloop
                                (Sifthenelse (Eunop Onotbool
                                               (Ebinop One
                                                 (Evar _failures tint)
                                                 (Econst_int (Int.repr 1) tint)
                                                 tint) tint)
                                  (Sassign (Evar _failures tint)
                                    (Ebinop Oadd (Evar _failures tint)
                                      (Econst_int (Int.repr 1) tint) tint))
                                  Sskip)
                                Sbreak)
                              (Ssequence
                                (Sloop
                                  (Sifthenelse (Eunop Onotbool
                                                 (Ebinop One
                                                   (Evar _failures tint)
                                                   (Econst_int (Int.repr 1) tint)
                                                   tint) tint)
                                    (Sassign (Evar _failures tint)
                                      (Ebinop Oadd (Evar _failures tint)
                                        (Econst_int (Int.repr 1) tint) tint))
                                    Sskip)
                                  Sbreak)
                                (Ssequence
                                  (Sloop
                                    (Sifthenelse (Eunop Onotbool
                                                   (Ebinop One
                                                     (Evar _failures tint)
                                                     (Econst_int (Int.repr 1) tint)
                                                     tint) tint)
                                      (Sassign (Evar _failures tint)
                                        (Ebinop Oadd (Evar _failures tint)
                                          (Econst_int (Int.repr 1) tint)
                                          tint))
                                      Sskip)
                                    Sbreak)
                                  (Ssequence
                                    (Sloop
                                      (Sifthenelse (Eunop Onotbool
                                                     (Ebinop One
                                                       (Evar _failures tint)
                                                       (Econst_int (Int.repr 1) tint)
                                                       tint) tint)
                                        (Sassign (Evar _failures tint)
                                          (Ebinop Oadd (Evar _failures tint)
                                            (Econst_int (Int.repr 1) tint)
                                            tint))
                                        Sskip)
                                      Sbreak)
                                    (Ssequence
                                      (Sloop
                                        (Sifthenelse (Eunop Onotbool
                                                       (Ebinop One
                                                         (Evar _failures tint)
                                                         (Econst_int (Int.repr 1) tint)
                                                         tint) tint)
                                          (Sassign (Evar _failures tint)
                                            (Ebinop Oadd
                                              (Evar _failures tint)
                                              (Econst_int (Int.repr 1) tint)
                                              tint))
                                          Sskip)
                                        Sbreak)
                                      (Ssequence
                                        (Sloop
                                          (Sifthenelse (Eunop Onotbool
                                                         (Ebinop One
                                                           (Evar _failures tint)
                                                           (Econst_int (Int.repr 1) tint)
                                                           tint) tint)
                                            (Sassign (Evar _failures tint)
                                              (Ebinop Oadd
                                                (Evar _failures tint)
                                                (Econst_int (Int.repr 1) tint)
                                                tint))
                                            Sskip)
                                          Sbreak)
                                        (Ssequence
                                          (Sloop
                                            (Sifthenelse (Eunop Onotbool
                                                           (Ebinop One
                                                             (Evar _failures tint)
                                                             (Econst_int (Int.repr 1) tint)
                                                             tint) tint)
                                              (Sassign (Evar _failures tint)
                                                (Ebinop Oadd
                                                  (Evar _failures tint)
                                                  (Econst_int (Int.repr 1) tint)
                                                  tint))
                                              Sskip)
                                            Sbreak)
                                          (Ssequence
                                            (Sloop
                                              (Sifthenelse (Eunop Onotbool
                                                             (Ebinop One
                                                               (Evar _failures tint)
                                                               (Econst_int (Int.repr 1) tint)
                                                               tint) tint)
                                                (Sassign
                                                  (Evar _failures tint)
                                                  (Ebinop Oadd
                                                    (Evar _failures tint)
                                                    (Econst_int (Int.repr 1) tint)
                                                    tint))
                                                Sskip)
                                              Sbreak)
                                            (Ssequence
                                              (Sloop
                                                (Sifthenelse (Eunop Onotbool
                                                               (Ebinop One
                                                                 (Evar _failures tint)
                                                                 (Econst_int (Int.repr 1) tint)
                                                                 tint) tint)
                                                  (Sassign
                                                    (Evar _failures tint)
                                                    (Ebinop Oadd
                                                      (Evar _failures tint)
                                                      (Econst_int (Int.repr 1) tint)
                                                      tint))
                                                  Sskip)
                                                Sbreak)
                                              (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))))))))))))))))))))
|}.

Definition f_ok_same_in_both := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_i, tint) :: (_p, (tptr tint)) :: (_t'4, (tptr tvoid)) ::
               (_t'3, (tptr tvoid)) :: (_t'2, (tptr tvoid)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Evar _failures tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 4) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    (Ssequence
      (Scall (Some _t'2)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 8) tint) :: nil))
      (Sset _p (Etempvar _t'2 (tptr tvoid)))))
  (Ssequence
    (Sloop
      (Sifthenelse (Eunop Onotbool
                     (Ebinop One (Evar _failures tint)
                       (Econst_int (Int.repr 1) tint) tint) tint)
        (Sassign (Evar _failures tint)
          (Ebinop Oadd (Evar _failures tint) (Econst_int (Int.repr 1) tint)
            tint))
        Sskip)
      Sbreak)
    (Ssequence
      (Sloop
        (Sifthenelse (Eunop Onotbool
                       (Ebinop One (Evar _failures tint)
                         (Econst_int (Int.repr 1) tint) tint) tint)
          (Sassign (Evar _failures tint)
            (Ebinop Oadd (Evar _failures tint) (Econst_int (Int.repr 1) tint)
              tint))
          Sskip)
        Sbreak)
      (Ssequence
        (Sloop
          (Sifthenelse (Eunop Onotbool
                         (Ebinop One (Evar _failures tint)
                           (Econst_int (Int.repr 1) tint) tint) tint)
            (Sassign (Evar _failures tint)
              (Ebinop Oadd (Evar _failures tint)
                (Econst_int (Int.repr 1) tint) tint))
            Sskip)
          Sbreak)
        (Ssequence
          (Sloop
            (Sifthenelse (Eunop Onotbool
                           (Ebinop One (Evar _failures tint)
                             (Econst_int (Int.repr 1) tint) tint) tint)
              (Sassign (Evar _failures tint)
                (Ebinop Oadd (Evar _failures tint)
                  (Econst_int (Int.repr 1) tint) tint))
              Sskip)
            Sbreak)
          (Ssequence
            (Sloop
              (Sifthenelse (Eunop Onotbool
                             (Ebinop One (Evar _failures tint)
                               (Econst_int (Int.repr 1) tint) tint) tint)
                (Sassign (Evar _failures tint)
                  (Ebinop Oadd (Evar _failures tint)
                    (Econst_int (Int.repr 1) tint) tint))
                Sskip)
              Sbreak)
            (Ssequence
              (Sloop
                (Sifthenelse (Eunop Onotbool
                               (Ebinop One (Evar _failures tint)
                                 (Econst_int (Int.repr 1) tint) tint) tint)
                  (Sassign (Evar _failures tint)
                    (Ebinop Oadd (Evar _failures tint)
                      (Econst_int (Int.repr 1) tint) tint))
                  Sskip)
                Sbreak)
              (Ssequence
                (Sloop
                  (Sifthenelse (Eunop Onotbool
                                 (Ebinop One (Evar _failures tint)
                                   (Econst_int (Int.repr 1) tint) tint) tint)
                    (Sassign (Evar _failures tint)
                      (Ebinop Oadd (Evar _failures tint)
                        (Econst_int (Int.repr 1) tint) tint))
                    Sskip)
                  Sbreak)
                (Ssequence
                  (Sloop
                    (Sifthenelse (Eunop Onotbool
                                   (Ebinop One (Evar _failures tint)
                                     (Econst_int (Int.repr 1) tint) tint)
                                   tint)
                      (Sassign (Evar _failures tint)
                        (Ebinop Oadd (Evar _failures tint)
                          (Econst_int (Int.repr 1) tint) tint))
                      Sskip)
                    Sbreak)
                  (Ssequence
                    (Sloop
                      (Sifthenelse (Eunop Onotbool
                                     (Ebinop One (Evar _failures tint)
                                       (Econst_int (Int.repr 1) tint) tint)
                                     tint)
                        (Sassign (Evar _failures tint)
                          (Ebinop Oadd (Evar _failures tint)
                            (Econst_int (Int.repr 1) tint) tint))
                        Sskip)
                      Sbreak)
                    (Ssequence
                      (Sloop
                        (Sifthenelse (Eunop Onotbool
                                       (Ebinop One (Evar _failures tint)
                                         (Econst_int (Int.repr 1) tint) tint)
                                       tint)
                          (Sassign (Evar _failures tint)
                            (Ebinop Oadd (Evar _failures tint)
                              (Econst_int (Int.repr 1) tint) tint))
                          Sskip)
                        Sbreak)
                      (Ssequence
                        (Scall None
                          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                        cc_default))
                          ((Etempvar _p (tptr tint)) :: nil))
                        (Ssequence
                          (Ssequence
                            (Sset _i (Econst_int (Int.repr 0) tint))
                            (Sloop
                              (Ssequence
                                (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                                               (Econst_int (Int.repr 3) tint)
                                               tint)
                                  Sskip
                                  Sbreak)
                                (Ssequence
                                  (Sifthenelse (Ebinop Oeq (Etempvar _i tint)
                                                 (Econst_int (Int.repr 1) tint)
                                                 tint)
                                    (Ssequence
                                      (Scall (Some _t'3)
                                        (Evar _malloc (Tfunction
                                                        (tulong :: nil)
                                                        (tptr tvoid)
                                                        cc_default))
                                        ((Econst_int (Int.repr 4) tint) ::
                                         nil))
                                      (Sset _p (Etempvar _t'3 (tptr tvoid))))
                                    (Ssequence
                                      (Scall (Some _t'4)
                                        (Evar _malloc (Tfunction
                                                        (tulong :: nil)
                                                        (tptr tvoid)
                                                        cc_default))
                                        ((Econst_int (Int.repr 8) tint) ::
                                         nil))
                                      (Sset _p (Etempvar _t'4 (tptr tvoid)))))
                                  (Scall None
                                    (Evar _free (Tfunction
                                                  ((tptr tvoid) :: nil) tvoid
                                                  cc_default))
                                    ((Etempvar _p (tptr tint)) :: nil))))
                              (Sset _i
                                (Ebinop Oadd (Etempvar _i tint)
                                  (Econst_int (Int.repr 1) tint) tint))))
                          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))))))))))
|}.

Definition f_ok_different := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tint)) :: (_q, (tptr tint)) ::
               (_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _p (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 4) tint) :: nil))
      (Sset _q (Etempvar _t'1 (tptr tvoid))))
    (Ssequence
      (Sifthenelse (Evar _failures tint)
        (Ssequence
          (Scall (Some _t'2)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 4) tint) :: nil))
          (Sset _p (Etempvar _t'2 (tptr tvoid))))
        Sskip)
      (Ssequence
        (Sloop
          (Sifthenelse (Eunop Onotbool
                         (Ebinop One (Evar _failures tint)
                           (Econst_int (Int.repr 1) tint) tint) tint)
            (Sassign (Evar _failures tint)
              (Ebinop Oadd (Evar _failures tint)
                (Econst_int (Int.repr 1) tint) tint))
            Sskip)
          Sbreak)
        (Ssequence
          (Sloop
            (Sifthenelse (Eunop Onotbool
                           (Ebinop One (Evar _failures tint)
                             (Econst_int (Int.repr 1) tint) tint) tint)
              (Sassign (Evar _failures tint)
                (Ebinop Oadd (Evar _failures tint)
                  (Econst_int (Int.repr 1) tint) tint))
              Sskip)
            Sbreak)
          (Ssequence
            (Sloop
              (Sifthenelse (Eunop Onotbool
                             (Ebinop One (Evar _failures tint)
                               (Econst_int (Int.repr 1) tint) tint) tint)
                (Sassign (Evar _failures tint)
                  (Ebinop Oadd (Evar _failures tint)
                    (Econst_int (Int.repr 1) tint) tint))
                Sskip)
              Sbreak)
            (Ssequence
              (Sloop
                (Sifthenelse (Eunop Onotbool
                               (Ebinop One (Evar _failures tint)
                                 (Econst_int (Int.repr 1) tint) tint) tint)
                  (Sassign (Evar _failures tint)
                    (Ebinop Oadd (Evar _failures tint)
                      (Econst_int (Int.repr 1) tint) tint))
                  Sskip)
                Sbreak)
              (Ssequence
                (Sloop
                  (Sifthenelse (Eunop Onotbool
                                 (Ebinop One (Evar _failures tint)
                                   (Econst_int (Int.repr 1) tint) tint) tint)
                    (Sassign (Evar _failures tint)
                      (Ebinop Oadd (Evar _failures tint)
                        (Econst_int (Int.repr 1) tint) tint))
                    Sskip)
                  Sbreak)
                (Ssequence
                  (Sloop
                    (Sifthenelse (Eunop Onotbool
                                   (Ebinop One (Evar _failures tint)
                                     (Econst_int (Int.repr 1) tint) tint)
                                   tint)
                      (Sassign (Evar _failures tint)
                        (Ebinop Oadd (Evar _failures tint)
                          (Econst_int (Int.repr 1) tint) tint))
                      Sskip)
                    Sbreak)
                  (Ssequence
                    (Sloop
                      (Sifthenelse (Eunop Onotbool
                                     (Ebinop One (Evar _failures tint)
                                       (Econst_int (Int.repr 1) tint) tint)
                                     tint)
                        (Sassign (Evar _failures tint)
                          (Ebinop Oadd (Evar _failures tint)
                            (Econst_int (Int.repr 1) tint) tint))
                        Sskip)
                      Sbreak)
                    (Ssequence
                      (Sloop
                        (Sifthenelse (Eunop Onotbool
                                       (Ebinop One (Evar _failures tint)
                                         (Econst_int (Int.repr 1) tint) tint)
                                       tint)
                          (Sassign (Evar _failures tint)
                            (Ebinop Oadd (Evar _failures tint)
                              (Econst_int (Int.repr 1) tint) tint))
                          Sskip)
                        Sbreak)
                      (Ssequence
                        (Sloop
                          (Sifthenelse (Eunop Onotbool
                                         (Ebinop One (Evar _failures tint)
                                           (Econst_int (Int.repr 1) tint)
                                           tint) tint)
                            (Sassign (Evar _failures tint)
                              (Ebinop Oadd (Evar _failures tint)
                                (Econst_int (Int.repr 1) tint) tint))
                            Sskip)
                          Sbreak)
                        (Ssequence
                          (Sloop
                            (Sifthenelse (Eunop Onotbool
                                           (Ebinop One (Evar _failures tint)
                                             (Econst_int (Int.repr 1) tint)
                                             tint) tint)
                              (Sassign (Evar _failures tint)
                                (Ebinop Oadd (Evar _failures tint)
                                  (Econst_int (Int.repr 1) tint) tint))
                              Sskip)
                            Sbreak)
                          (Ssequence
                            (Sifthenelse (Ebinop One
                                           (Etempvar _p (tptr tint))
                                           (Ecast
                                             (Econst_int (Int.repr 0) tint)
                                             (tptr tvoid)) tint)
                              (Scall None
                                (Evar _free (Tfunction ((tptr tvoid) :: nil)
                                              tvoid cc_default))
                                ((Etempvar _p (tptr tint)) :: nil))
                              Sskip)
                            (Ssequence
                              (Sloop
                                (Sifthenelse (Eunop Onotbool
                                               (Ebinop One
                                                 (Evar _failures tint)
                                                 (Econst_int (Int.repr 1) tint)
                                                 tint) tint)
                                  (Sassign (Evar _failures tint)
                                    (Ebinop Oadd (Evar _failures tint)
                                      (Econst_int (Int.repr 1) tint) tint))
                                  Sskip)
                                Sbreak)
                              (Ssequence
                                (Sloop
                                  (Sifthenelse (Eunop Onotbool
                                                 (Ebinop One
                                                   (Evar _failures tint)
                                                   (Econst_int (Int.repr 1) tint)
                                                   tint) tint)
                                    (Sassign (Evar _failures tint)
                                      (Ebinop Oadd (Evar _failures tint)
                                        (Econst_int (Int.repr 1) tint) tint))
                                    Sskip)
                                  Sbreak)
                                (Ssequence
                                  (Sloop
                                    (Sifthenelse (Eunop Onotbool
                                                   (Ebinop One
                                                     (Evar _failures tint)
                                                     (Econst_int (Int.repr 1) tint)
                                                     tint) tint)
                                      (Sassign (Evar _failures tint)
                                        (Ebinop Oadd (Evar _failures tint)
                                          (Econst_int (Int.repr 1) tint)
                                          tint))
                                      Sskip)
                                    Sbreak)
                                  (Ssequence
                                    (Sloop
                                      (Sifthenelse (Eunop Onotbool
                                                     (Ebinop One
                                                       (Evar _failures tint)
                                                       (Econst_int (Int.repr 1) tint)
                                                       tint) tint)
                                        (Sassign (Evar _failures tint)
                                          (Ebinop Oadd (Evar _failures tint)
                                            (Econst_int (Int.repr 1) tint)
                                            tint))
                                        Sskip)
                                      Sbreak)
                                    (Ssequence
                                      (Sloop
                                        (Sifthenelse (Eunop Onotbool
                                                       (Ebinop One
                                                         (Evar _failures tint)
                                                         (Econst_int (Int.repr 1) tint)
                                                         tint) tint)
                                          (Sassign (Evar _failures tint)
                                            (Ebinop Oadd
                                              (Evar _failures tint)
                                              (Econst_int (Int.repr 1) tint)
                                              tint))
                                          Sskip)
                                        Sbreak)
                                      (Ssequence
                                        (Sloop
                                          (Sifthenelse (Eunop Onotbool
                                                         (Ebinop One
                                                           (Evar _failures tint)
                                                           (Econst_int (Int.repr 1) tint)
                                                           tint) tint)
                                            (Sassign (Evar _failures tint)
                                              (Ebinop Oadd
                                                (Evar _failures tint)
                                                (Econst_int (Int.repr 1) tint)
                                                tint))
                                            Sskip)
                                          Sbreak)
                                        (Ssequence
                                          (Sloop
                                            (Sifthenelse (Eunop Onotbool
                                                           (Ebinop One
                                                             (Evar _failures tint)
                                                             (Econst_int (Int.repr 1) tint)
                                                             tint) tint)
                                              (Sassign (Evar _failures tint)
                                                (Ebinop Oadd
                                                  (Evar _failures tint)
                                                  (Econst_int (Int.repr 1) tint)
                                                  tint))
                                              Sskip)
                                            Sbreak)
                                          (Ssequence
                                            (Sloop
                                              (Sifthenelse (Eunop Onotbool
                                                             (Ebinop One
                                                               (Evar _failures tint)
                                                               (Econst_int (Int.repr 1) tint)
                                                               tint) tint)
                                                (Sassign
                                                  (Evar _failures tint)
                                                  (Ebinop Oadd
                                                    (Evar _failures tint)
                                                    (Econst_int (Int.repr 1) tint)
                                                    tint))
                                                Sskip)
                                              Sbreak)
                                            (Ssequence
                                              (Sloop
                                                (Sifthenelse (Eunop Onotbool
                                                               (Ebinop One
                                                                 (Evar _failures tint)
                                                                 (Econst_int (Int.repr 1) tint)
                                                                 tint) tint)
                                                  (Sassign
                                                    (Evar _failures tint)
                                                    (Ebinop Oadd
                                                      (Evar _failures tint)
                                                      (Econst_int (Int.repr 1) tint)
                                                      tint))
                                                  Sskip)
                                                Sbreak)
                                              (Ssequence
                                                (Sloop
                                                  (Sifthenelse (Eunop Onotbool
                                                                 (Ebinop One
                                                                   (Evar _failures tint)
                                                                   (Econst_int (Int.repr 1) tint)
                                                                   tint)
                                                                 tint)
                                                    (Sassign
                                                      (Evar _failures tint)
                                                      (Ebinop Oadd
                                                        (Evar _failures tint)
                                                        (Econst_int (Int.repr 1) tint)
                                                        tint))
                                                    Sskip)
                                                  Sbreak)
                                                (Ssequence
                                                  (Sifthenelse (Ebinop One
                                                                 (Etempvar _q (tptr tint))
                                                                 (Ecast
                                                                   (Econst_int (Int.repr 0) tint)
                                                                   (tptr tvoid))
                                                                 tint)
                                                    (Scall None
                                                      (Evar _free (Tfunction
                                                                    ((tptr tvoid) ::
                                                                    nil)
                                                                    tvoid
                                                                    cc_default))
                                                      ((Etempvar _q (tptr tint)) ::
                                                       nil))
                                                    Sskip)
                                                  (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))))))))))))))))))))))
|}.

Definition f_bad_borrow_of_released := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_a, (tptr tint)) :: (_b, (tptr tint)) :: (_p, (tptr tint)) ::
               (_t'4, tint) :: (_t'3, tint) :: (_t'2, (tptr tvoid)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 4) tint) :: nil))
    (Sset _a (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 4) tint) :: nil))
      (Sset _b (Etempvar _t'2 (tptr tvoid))))
    (Ssequence
      (Ssequence
        (Sifthenelse (Ebinop Oeq (Etempvar _a (tptr tint))
                       (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                       tint)
          (Sset _t'3 (Econst_int (Int.repr 1) tint))
          (Sset _t'3
            (Ecast
              (Ebinop Oeq (Etempvar _b (tptr tint))
                (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
              tbool)))
        (Sifthenelse (Etempvar _t'3 tint)
          (Scall None (Evar _abort (Tfunction nil tvoid cc_default)) nil)
          Sskip))
      (Ssequence
        (Sifthenelse (Evar _failures tint)
          (Sset _p (Etempvar _a (tptr tint)))
          (Sset _p (Etempvar _b (tptr tint))))
        (Ssequence
          (Sloop
            (Sifthenelse (Eunop Onotbool
                           (Ebinop One (Evar _failures tint)
                             (Econst_int (Int.repr 1) tint) tint) tint)
              (Sassign (Evar _failures tint)
                (Ebinop Oadd (Evar _failures tint)
                  (Econst_int (Int.repr 1) tint) tint))
              Sskip)
            Sbreak)
          (Ssequence
            (Sloop
              (Sifthenelse (Eunop Onotbool
                             (Ebinop One (Evar _failures tint)
                               (Econst_int (Int.repr 1) tint) tint) tint)
                (Sassign (Evar _failures tint)
                  (Ebinop Oadd (Evar _failures tint)
                    (Econst_int (Int.repr 1) tint) tint))
                Sskip)
              Sbreak)
            (Ssequence
              (Sloop
                (Sifthenelse (Eunop Onotbool
                               (Ebinop One (Evar _failures tint)
                                 (Econst_int (Int.repr 1) tint) tint) tint)
                  (Sassign (Evar _failures tint)
                    (Ebinop Oadd (Evar _failures tint)
                      (Econst_int (Int.repr 1) tint) tint))
                  Sskip)
                Sbreak)
              (Ssequence
                (Sloop
                  (Sifthenelse (Eunop Onotbool
                                 (Ebinop One (Evar _failures tint)
                                   (Econst_int (Int.repr 1) tint) tint) tint)
                    (Sassign (Evar _failures tint)
                      (Ebinop Oadd (Evar _failures tint)
                        (Econst_int (Int.repr 1) tint) tint))
                    Sskip)
                  Sbreak)
                (Ssequence
                  (Sloop
                    (Sifthenelse (Eunop Onotbool
                                   (Ebinop One (Evar _failures tint)
                                     (Econst_int (Int.repr 1) tint) tint)
                                   tint)
                      (Sassign (Evar _failures tint)
                        (Ebinop Oadd (Evar _failures tint)
                          (Econst_int (Int.repr 1) tint) tint))
                      Sskip)
                    Sbreak)
                  (Ssequence
                    (Sloop
                      (Sifthenelse (Eunop Onotbool
                                     (Ebinop One (Evar _failures tint)
                                       (Econst_int (Int.repr 1) tint) tint)
                                     tint)
                        (Sassign (Evar _failures tint)
                          (Ebinop Oadd (Evar _failures tint)
                            (Econst_int (Int.repr 1) tint) tint))
                        Sskip)
                      Sbreak)
                    (Ssequence
                      (Sloop
                        (Sifthenelse (Eunop Onotbool
                                       (Ebinop One (Evar _failures tint)
                                         (Econst_int (Int.repr 1) tint) tint)
                                       tint)
                          (Sassign (Evar _failures tint)
                            (Ebinop Oadd (Evar _failures tint)
                              (Econst_int (Int.repr 1) tint) tint))
                          Sskip)
                        Sbreak)
                      (Ssequence
                        (Sloop
                          (Sifthenelse (Eunop Onotbool
                                         (Ebinop One (Evar _failures tint)
                                           (Econst_int (Int.repr 1) tint)
                                           tint) tint)
                            (Sassign (Evar _failures tint)
                              (Ebinop Oadd (Evar _failures tint)
                                (Econst_int (Int.repr 1) tint) tint))
                            Sskip)
                          Sbreak)
                        (Ssequence
                          (Sloop
                            (Sifthenelse (Eunop Onotbool
                                           (Ebinop One (Evar _failures tint)
                                             (Econst_int (Int.repr 1) tint)
                                             tint) tint)
                              (Sassign (Evar _failures tint)
                                (Ebinop Oadd (Evar _failures tint)
                                  (Econst_int (Int.repr 1) tint) tint))
                              Sskip)
                            Sbreak)
                          (Ssequence
                            (Sloop
                              (Sifthenelse (Eunop Onotbool
                                             (Ebinop One
                                               (Evar _failures tint)
                                               (Econst_int (Int.repr 1) tint)
                                               tint) tint)
                                (Sassign (Evar _failures tint)
                                  (Ebinop Oadd (Evar _failures tint)
                                    (Econst_int (Int.repr 1) tint) tint))
                                Sskip)
                              Sbreak)
                            (Ssequence
                              (Scall None
                                (Evar _free (Tfunction ((tptr tvoid) :: nil)
                                              tvoid cc_default))
                                ((Etempvar _a (tptr tint)) :: nil))
                              (Ssequence
                                (Ssequence
                                  (Sifthenelse (Ebinop Oeq
                                                 (Etempvar _p (tptr tint))
                                                 (Ecast
                                                   (Econst_int (Int.repr 0) tint)
                                                   (tptr tvoid)) tint)
                                    (Sset _t'4
                                      (Ecast (Econst_int (Int.repr 0) tint)
                                        tint))
                                    (Sset _t'4
                                      (Ecast
                                        (Ederef (Etempvar _p (tptr tint))
                                          tint) tint)))
                                  (Sassign (Evar _failures tint)
                                    (Etempvar _t'4 tint)))
                                (Ssequence
                                  (Scall None
                                    (Evar _free (Tfunction
                                                  ((tptr tvoid) :: nil) tvoid
                                                  cc_default))
                                    ((Etempvar _b (tptr tint)) :: nil))
                                  (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))))))))))))))
|}.

Definition f_ok_exits := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_i, tint) :: (_p, (tptr tint)) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Esizeof tint tulong) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr tint))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
        (Econst_int (Int.repr 1) tint))
      (Ssequence
        (Ssequence
          (Sset _i (Econst_int (Int.repr 0) tint))
          (Sloop
            (Ssequence
              (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                             (Econst_int (Int.repr 9) tint) tint)
                Sskip
                Sbreak)
              (Ssequence
                (Sifthenelse (Ebinop Oeq
                               (Ederef (Etempvar _p (tptr tint)) tint)
                               (Etempvar _i tint) tint)
                  Sbreak
                  Sskip)
                (Ssequence
                  (Sifthenelse (Ebinop Ogt (Etempvar _i tint)
                                 (Ebinop Oadd
                                   (Ederef (Etempvar _p (tptr tint)) tint)
                                   (Econst_int (Int.repr 3) tint) tint) tint)
                    Sbreak
                    Sskip)
                  (Sloop
                    (Sifthenelse (Eunop Onotbool
                                   (Ederef (Etempvar _p (tptr tint)) tint)
                                   tint)
                      (Sassign (Evar _failures tint)
                        (Ebinop Oadd (Evar _failures tint)
                          (Econst_int (Int.repr 1) tint) tint))
                      Sskip)
                    Sbreak))))
            (Sset _i
              (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
                tint))))
        (Ssequence
          (Ssequence
            (Sset _i (Econst_int (Int.repr 0) tint))
            (Sloop
              (Ssequence
                (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                               (Econst_int (Int.repr 9) tint) tint)
                  Sskip
                  Sbreak)
                (Ssequence
                  (Sifthenelse (Ebinop Oeq
                                 (Ederef (Etempvar _p (tptr tint)) tint)
                                 (Etempvar _i tint) tint)
                    Sbreak
                    Sskip)
                  (Ssequence
                    (Sifthenelse (Ebinop Ogt (Etempvar _i tint)
                                   (Ebinop Oadd
                                     (Ederef (Etempvar _p (tptr tint)) tint)
                                     (Econst_int (Int.repr 3) tint) tint)
                                   tint)
                      Sbreak
                      Sskip)
                    (Sloop
                      (Sifthenelse (Eunop Onotbool
                                     (Ederef (Etempvar _p (tptr tint)) tint)
                                     tint)
                        (Sassign (Evar _failures tint)
                          (Ebinop Oadd (Evar _failures tint)
                            (Econst_int (Int.repr 1) tint) tint))
                        Sskip)
                      Sbreak))))
              (Sset _i
                (Ebinop Oadd (Etempvar _i tint)
                  (Econst_int (Int.repr 1) tint) tint))))
          (Ssequence
            (Ssequence
              (Sset _i (Econst_int (Int.repr 0) tint))
              (Sloop
                (Ssequence
                  (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                                 (Econst_int (Int.repr 9) tint) tint)
                    Sskip
                    Sbreak)
                  (Ssequence
                    (Sifthenelse (Ebinop Oeq
                                   (Ederef (Etempvar _p (tptr tint)) tint)
                                   (Etempvar _i tint) tint)
                      Sbreak
                      Sskip)
                    (Ssequence
                      (Sifthenelse (Ebinop Ogt (Etempvar _i tint)
                                     (Ebinop Oadd
                                       (Ederef (Etempvar _p (tptr tint))
                                         tint) (Econst_int (Int.repr 3) tint)
                                       tint) tint)
                        Sbreak
                        Sskip)
                      (Sloop
                        (Sifthenelse (Eunop Onotbool
                                       (Ederef (Etempvar _p (tptr tint))
                                         tint) tint)
                          (Sassign (Evar _failures tint)
                            (Ebinop Oadd (Evar _failures tint)
                              (Econst_int (Int.repr 1) tint) tint))
                          Sskip)
                        Sbreak))))
                (Sset _i
                  (Ebinop Oadd (Etempvar _i tint)
                    (Econst_int (Int.repr 1) tint) tint))))
            (Ssequence
              (Ssequence
                (Sset _i (Econst_int (Int.repr 0) tint))
                (Sloop
                  (Ssequence
                    (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                                   (Econst_int (Int.repr 9) tint) tint)
                      Sskip
                      Sbreak)
                    (Ssequence
                      (Sifthenelse (Ebinop Oeq
                                     (Ederef (Etempvar _p (tptr tint)) tint)
                                     (Etempvar _i tint) tint)
                        Sbreak
                        Sskip)
                      (Ssequence
                        (Sifthenelse (Ebinop Ogt (Etempvar _i tint)
                                       (Ebinop Oadd
                                         (Ederef (Etempvar _p (tptr tint))
                                           tint)
                                         (Econst_int (Int.repr 3) tint) tint)
                                       tint)
                          Sbreak
                          Sskip)
                        (Sloop
                          (Sifthenelse (Eunop Onotbool
                                         (Ederef (Etempvar _p (tptr tint))
                                           tint) tint)
                            (Sassign (Evar _failures tint)
                              (Ebinop Oadd (Evar _failures tint)
                                (Econst_int (Int.repr 1) tint) tint))
                            Sskip)
                          Sbreak))))
                  (Sset _i
                    (Ebinop Oadd (Etempvar _i tint)
                      (Econst_int (Int.repr 1) tint) tint))))
              (Ssequence
                (Ssequence
                  (Sset _i (Econst_int (Int.repr 0) tint))
                  (Sloop
                    (Ssequence
                      (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                                     (Econst_int (Int.repr 9) tint) tint)
                        Sskip
                        Sbreak)
                      (Ssequence
                        (Sifthenelse (Ebinop Oeq
                                       (Ederef (Etempvar _p (tptr tint))
                                         tint) (Etempvar _i tint) tint)
                          Sbreak
                          Sskip)
                        (Ssequence
                          (Sifthenelse (Ebinop Ogt (Etempvar _i tint)
                                         (Ebinop Oadd
                                           (Ederef (Etempvar _p (tptr tint))
                                             tint)
                                           (Econst_int (Int.repr 3) tint)
                                           tint) tint)
                            Sbreak
                            Sskip)
                          (Sloop
                            (Sifthenelse (Eunop Onotbool
                                           (Ederef (Etempvar _p (tptr tint))
                                             tint) tint)
                              (Sassign (Evar _failures tint)
                                (Ebinop Oadd (Evar _failures tint)
                                  (Econst_int (Int.repr 1) tint) tint))
                              Sskip)
                            Sbreak))))
                    (Sset _i
                      (Ebinop Oadd (Etempvar _i tint)
                        (Econst_int (Int.repr 1) tint) tint))))
                (Ssequence
                  (Ssequence
                    (Sset _i (Econst_int (Int.repr 0) tint))
                    (Sloop
                      (Ssequence
                        (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                                       (Econst_int (Int.repr 9) tint) tint)
                          Sskip
                          Sbreak)
                        (Ssequence
                          (Sifthenelse (Ebinop Oeq
                                         (Ederef (Etempvar _p (tptr tint))
                                           tint) (Etempvar _i tint) tint)
                            Sbreak
                            Sskip)
                          (Ssequence
                            (Sifthenelse (Ebinop Ogt (Etempvar _i tint)
                                           (Ebinop Oadd
                                             (Ederef
                                               (Etempvar _p (tptr tint))
                                               tint)
                                             (Econst_int (Int.repr 3) tint)
                                             tint) tint)
                              Sbreak
                              Sskip)
                            (Sloop
                              (Sifthenelse (Eunop Onotbool
                                             (Ederef
                                               (Etempvar _p (tptr tint))
                                               tint) tint)
                                (Sassign (Evar _failures tint)
                                  (Ebinop Oadd (Evar _failures tint)
                                    (Econst_int (Int.repr 1) tint) tint))
                                Sskip)
                              Sbreak))))
                      (Sset _i
                        (Ebinop Oadd (Etempvar _i tint)
                          (Econst_int (Int.repr 1) tint) tint))))
                  (Ssequence
                    (Ssequence
                      (Sset _i (Econst_int (Int.repr 0) tint))
                      (Sloop
                        (Ssequence
                          (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                                         (Econst_int (Int.repr 9) tint) tint)
                            Sskip
                            Sbreak)
                          (Ssequence
                            (Sifthenelse (Ebinop Oeq
                                           (Ederef (Etempvar _p (tptr tint))
                                             tint) (Etempvar _i tint) tint)
                              Sbreak
                              Sskip)
                            (Ssequence
                              (Sifthenelse (Ebinop Ogt (Etempvar _i tint)
                                             (Ebinop Oadd
                                               (Ederef
                                                 (Etempvar _p (tptr tint))
                                                 tint)
                                               (Econst_int (Int.repr 3) tint)
                                               tint) tint)
                                Sbreak
                                Sskip)
                              (Sloop
                                (Sifthenelse (Eunop Onotbool
                                               (Ederef
                                                 (Etempvar _p (tptr tint))
                                                 tint) tint)
                                  (Sassign (Evar _failures tint)
                                    (Ebinop Oadd (Evar _failures tint)
                                      (Econst_int (Int.repr 1) tint) tint))
                                  Sskip)
                                Sbreak))))
                        (Sset _i
                          (Ebinop Oadd (Etempvar _i tint)
                            (Econst_int (Int.repr 1) tint) tint))))
                    (Ssequence
                      (Ssequence
                        (Sset _i (Econst_int (Int.repr 0) tint))
                        (Sloop
                          (Ssequence
                            (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                                           (Econst_int (Int.repr 9) tint)
                                           tint)
                              Sskip
                              Sbreak)
                            (Ssequence
                              (Sifthenelse (Ebinop Oeq
                                             (Ederef
                                               (Etempvar _p (tptr tint))
                                               tint) (Etempvar _i tint) tint)
                                Sbreak
                                Sskip)
                              (Ssequence
                                (Sifthenelse (Ebinop Ogt (Etempvar _i tint)
                                               (Ebinop Oadd
                                                 (Ederef
                                                   (Etempvar _p (tptr tint))
                                                   tint)
                                                 (Econst_int (Int.repr 3) tint)
                                                 tint) tint)
                                  Sbreak
                                  Sskip)
                                (Sloop
                                  (Sifthenelse (Eunop Onotbool
                                                 (Ederef
                                                   (Etempvar _p (tptr tint))
                                                   tint) tint)
                                    (Sassign (Evar _failures tint)
                                      (Ebinop Oadd (Evar _failures tint)
                                        (Econst_int (Int.repr 1) tint) tint))
                                    Sskip)
                                  Sbreak))))
                          (Sset _i
                            (Ebinop Oadd (Etempvar _i tint)
                              (Econst_int (Int.repr 1) tint) tint))))
                      (Ssequence
                        (Ssequence
                          (Sset _i (Econst_int (Int.repr 0) tint))
                          (Sloop
                            (Ssequence
                              (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                                             (Econst_int (Int.repr 9) tint)
                                             tint)
                                Sskip
                                Sbreak)
                              (Ssequence
                                (Sifthenelse (Ebinop Oeq
                                               (Ederef
                                                 (Etempvar _p (tptr tint))
                                                 tint) (Etempvar _i tint)
                                               tint)
                                  Sbreak
                                  Sskip)
                                (Ssequence
                                  (Sifthenelse (Ebinop Ogt (Etempvar _i tint)
                                                 (Ebinop Oadd
                                                   (Ederef
                                                     (Etempvar _p (tptr tint))
                                                     tint)
                                                   (Econst_int (Int.repr 3) tint)
                                                   tint) tint)
                                    Sbreak
                                    Sskip)
                                  (Sloop
                                    (Sifthenelse (Eunop Onotbool
                                                   (Ederef
                                                     (Etempvar _p (tptr tint))
                                                     tint) tint)
                                      (Sassign (Evar _failures tint)
                                        (Ebinop Oadd (Evar _failures tint)
                                          (Econst_int (Int.repr 1) tint)
                                          tint))
                                      Sskip)
                                    Sbreak))))
                            (Sset _i
                              (Ebinop Oadd (Etempvar _i tint)
                                (Econst_int (Int.repr 1) tint) tint))))
                        (Ssequence
                          (Ssequence
                            (Sset _i (Econst_int (Int.repr 0) tint))
                            (Sloop
                              (Ssequence
                                (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                                               (Econst_int (Int.repr 9) tint)
                                               tint)
                                  Sskip
                                  Sbreak)
                                (Ssequence
                                  (Sifthenelse (Ebinop Oeq
                                                 (Ederef
                                                   (Etempvar _p (tptr tint))
                                                   tint) (Etempvar _i tint)
                                                 tint)
                                    Sbreak
                                    Sskip)
                                  (Ssequence
                                    (Sifthenelse (Ebinop Ogt
                                                   (Etempvar _i tint)
                                                   (Ebinop Oadd
                                                     (Ederef
                                                       (Etempvar _p (tptr tint))
                                                       tint)
                                                     (Econst_int (Int.repr 3) tint)
                                                     tint) tint)
                                      Sbreak
                                      Sskip)
                                    (Sloop
                                      (Sifthenelse (Eunop Onotbool
                                                     (Ederef
                                                       (Etempvar _p (tptr tint))
                                                       tint) tint)
                                        (Sassign (Evar _failures tint)
                                          (Ebinop Oadd (Evar _failures tint)
                                            (Econst_int (Int.repr 1) tint)
                                            tint))
                                        Sskip)
                                      Sbreak))))
                              (Sset _i
                                (Ebinop Oadd (Etempvar _i tint)
                                  (Econst_int (Int.repr 1) tint) tint))))
                          (Ssequence
                            (Scall None
                              (Evar _free (Tfunction ((tptr tvoid) :: nil)
                                            tvoid cc_default))
                              ((Etempvar _p (tptr tint)) :: nil))
                            (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))))))))))
|}.

Definition f_bad_exit := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_i, tint) :: (_p, (tptr tint)) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Esizeof tint tulong) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr tint))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
        (Econst_int (Int.repr 1) tint))
      (Ssequence
        (Ssequence
          (Sset _i (Econst_int (Int.repr 0) tint))
          (Sloop
            (Ssequence
              (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                             (Econst_int (Int.repr 9) tint) tint)
                Sskip
                Sbreak)
              (Ssequence
                (Sifthenelse (Ebinop Oeq (Etempvar _i tint)
                               (Econst_int (Int.repr 5) tint) tint)
                  (Ssequence
                    (Scall None
                      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                    cc_default))
                      ((Etempvar _p (tptr tint)) :: nil))
                    Sbreak)
                  Sskip)
                (Sifthenelse (Ebinop Ogt (Etempvar _i tint)
                               (Econst_int (Int.repr 7) tint) tint)
                  Sbreak
                  Sskip)))
            (Sset _i
              (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
                tint))))
        (Ssequence
          (Ssequence
            (Sset _i (Econst_int (Int.repr 0) tint))
            (Sloop
              (Ssequence
                (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                               (Econst_int (Int.repr 9) tint) tint)
                  Sskip
                  Sbreak)
                (Ssequence
                  (Sifthenelse (Ebinop Oeq (Evar _failures tint)
                                 (Etempvar _i tint) tint)
                    Sbreak
                    Sskip)
                  (Sifthenelse (Ebinop Ogt (Etempvar _i tint)
                                 (Econst_int (Int.repr 7) tint) tint)
                    Sbreak
                    Sskip)))
              (Sset _i
                (Ebinop Oadd (Etempvar _i tint)
                  (Econst_int (Int.repr 1) tint) tint))))
          (Ssequence
            (Ssequence
              (Sset _i (Econst_int (Int.repr 0) tint))
              (Sloop
                (Ssequence
                  (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                                 (Econst_int (Int.repr 9) tint) tint)
                    Sskip
                    Sbreak)
                  (Ssequence
                    (Sifthenelse (Ebinop Oeq (Evar _failures tint)
                                   (Etempvar _i tint) tint)
                      Sbreak
                      Sskip)
                    (Sifthenelse (Ebinop Ogt (Etempvar _i tint)
                                   (Econst_int (Int.repr 7) tint) tint)
                      Sbreak
                      Sskip)))
                (Sset _i
                  (Ebinop Oadd (Etempvar _i tint)
                    (Econst_int (Int.repr 1) tint) tint))))
            (Ssequence
              (Ssequence
                (Sset _i (Econst_int (Int.repr 0) tint))
                (Sloop
                  (Ssequence
                    (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                                   (Econst_int (Int.repr 9) tint) tint)
                      Sskip
                      Sbreak)
                    (Ssequence
                      (Sifthenelse (Ebinop Oeq (Evar _failures tint)
                                     (Etempvar _i tint) tint)
                        Sbreak
                        Sskip)
                      (Sifthenelse (Ebinop Ogt (Etempvar _i tint)
                                     (Econst_int (Int.repr 7) tint) tint)
                        Sbreak
                        Sskip)))
                  (Sset _i
                    (Ebinop Oadd (Etempvar _i tint)
                      (Econst_int (Int.repr 1) tint) tint))))
              (Ssequence
                (Ssequence
                  (Sset _i (Econst_int (Int.repr 0) tint))
                  (Sloop
                    (Ssequence
                      (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                                     (Econst_int (Int.repr 9) tint) tint)
                        Sskip
                        Sbreak)
                      (Ssequence
                        (Sifthenelse (Ebinop Oeq (Evar _failures tint)
                                       (Etempvar _i tint) tint)
                          Sbreak
                          Sskip)
                        (Sifthenelse (Ebinop Ogt (Etempvar _i tint)
                                       (Econst_int (Int.repr 7) tint) tint)
                          Sbreak
                          Sskip)))
                    (Sset _i
                      (Ebinop Oadd (Etempvar _i tint)
                        (Econst_int (Int.repr 1) tint) tint))))
                (Ssequence
                  (Ssequence
                    (Sset _i (Econst_int (Int.repr 0) tint))
                    (Sloop
                      (Ssequence
                        (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                                       (Econst_int (Int.repr 9) tint) tint)
                          Sskip
                          Sbreak)
                        (Ssequence
                          (Sifthenelse (Ebinop Oeq (Evar _failures tint)
                                         (Etempvar _i tint) tint)
                            Sbreak
                            Sskip)
                          (Sifthenelse (Ebinop Ogt (Etempvar _i tint)
                                         (Econst_int (Int.repr 7) tint) tint)
                            Sbreak
                            Sskip)))
                      (Sset _i
                        (Ebinop Oadd (Etempvar _i tint)
                          (Econst_int (Int.repr 1) tint) tint))))
                  (Ssequence
                    (Ssequence
                      (Sset _i (Econst_int (Int.repr 0) tint))
                      (Sloop
                        (Ssequence
                          (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                                         (Econst_int (Int.repr 9) tint) tint)
                            Sskip
                            Sbreak)
                          (Ssequence
                            (Sifthenelse (Ebinop Oeq (Evar _failures tint)
                                           (Etempvar _i tint) tint)
                              Sbreak
                              Sskip)
                            (Sifthenelse (Ebinop Ogt (Etempvar _i tint)
                                           (Econst_int (Int.repr 7) tint)
                                           tint)
                              Sbreak
                              Sskip)))
                        (Sset _i
                          (Ebinop Oadd (Etempvar _i tint)
                            (Econst_int (Int.repr 1) tint) tint))))
                    (Ssequence
                      (Ssequence
                        (Sset _i (Econst_int (Int.repr 0) tint))
                        (Sloop
                          (Ssequence
                            (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                                           (Econst_int (Int.repr 9) tint)
                                           tint)
                              Sskip
                              Sbreak)
                            (Ssequence
                              (Sifthenelse (Ebinop Oeq (Evar _failures tint)
                                             (Etempvar _i tint) tint)
                                Sbreak
                                Sskip)
                              (Sifthenelse (Ebinop Ogt (Etempvar _i tint)
                                             (Econst_int (Int.repr 7) tint)
                                             tint)
                                Sbreak
                                Sskip)))
                          (Sset _i
                            (Ebinop Oadd (Etempvar _i tint)
                              (Econst_int (Int.repr 1) tint) tint))))
                      (Ssequence
                        (Ssequence
                          (Sset _i (Econst_int (Int.repr 0) tint))
                          (Sloop
                            (Ssequence
                              (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                                             (Econst_int (Int.repr 9) tint)
                                             tint)
                                Sskip
                                Sbreak)
                              (Ssequence
                                (Sifthenelse (Ebinop Oeq
                                               (Evar _failures tint)
                                               (Etempvar _i tint) tint)
                                  Sbreak
                                  Sskip)
                                (Sifthenelse (Ebinop Ogt (Etempvar _i tint)
                                               (Econst_int (Int.repr 7) tint)
                                               tint)
                                  Sbreak
                                  Sskip)))
                            (Sset _i
                              (Ebinop Oadd (Etempvar _i tint)
                                (Econst_int (Int.repr 1) tint) tint))))
                        (Ssequence
                          (Ssequence
                            (Sset _i (Econst_int (Int.repr 0) tint))
                            (Sloop
                              (Ssequence
                                (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                                               (Econst_int (Int.repr 9) tint)
                                               tint)
                                  Sskip
                                  Sbreak)
                                (Ssequence
                                  (Sifthenelse (Ebinop Oeq
                                                 (Evar _failures tint)
                                                 (Etempvar _i tint) tint)
                                    Sbreak
                                    Sskip)
                                  (Sifthenelse (Ebinop Ogt (Etempvar _i tint)
                                                 (Econst_int (Int.repr 7) tint)
                                                 tint)
                                    Sbreak
                                    Sskip)))
                              (Sset _i
                                (Ebinop Oadd (Etempvar _i tint)
                                  (Econst_int (Int.repr 1) tint) tint))))
                          (Ssequence
                            (Ssequence
                              (Sset _i (Econst_int (Int.repr 0) tint))
                              (Sloop
                                (Ssequence
                                  (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                                                 (Econst_int (Int.repr 9) tint)
                                                 tint)
                                    Sskip
                                    Sbreak)
                                  (Ssequence
                                    (Sifthenelse (Ebinop Oeq
                                                   (Evar _failures tint)
                                                   (Etempvar _i tint) tint)
                                      Sbreak
                                      Sskip)
                                    (Sifthenelse (Ebinop Ogt
                                                   (Etempvar _i tint)
                                                   (Econst_int (Int.repr 7) tint)
                                                   tint)
                                      Sbreak
                                      Sskip)))
                                (Sset _i
                                  (Ebinop Oadd (Etempvar _i tint)
                                    (Econst_int (Int.repr 1) tint) tint))))
                            (Ssequence
                              (Scall None
                                (Evar _free (Tfunction ((tptr tvoid) :: nil)
                                              tvoid cc_default))
                                ((Etempvar _p (tptr tint)) :: nil))
                              (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))))))))))))
|}.

Definition f_ok_nested := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_n, tint) :: (_p, (tptr tint)) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Sset _n (Evar _failures tint))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Esizeof tint tulong) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    (Ssequence
      (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr tint))
                     (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                     tint)
        (Sreturn (Some (Econst_int (Int.repr 1) tint)))
        Sskip)
      (Ssequence
        (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                       (Econst_int (Int.repr 1) tint) tint)
          (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                         (Econst_int (Int.repr 2) tint) tint)
            (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                           (Econst_int (Int.repr 3) tint) tint)
              (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                             (Econst_int (Int.repr 4) tint) tint)
                (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                               (Econst_int (Int.repr 5) tint) tint)
                  (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                                 (Econst_int (Int.repr 6) tint) tint)
                    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                                   (Econst_int (Int.repr 7) tint) tint)
                      (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                                     (Econst_int (Int.repr 8) tint) tint)
                        (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
                          (Econst_int (Int.repr 1) tint))
                        (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
                          (Econst_int (Int.repr 2) tint)))
                      (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
                        (Econst_int (Int.repr 3) tint)))
                    (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
                      (Econst_int (Int.repr 4) tint)))
                  (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
                    (Econst_int (Int.repr 5) tint)))
                (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
                  (Econst_int (Int.repr 6) tint)))
              (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
                (Econst_int (Int.repr 7) tint)))
            (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
              (Econst_int (Int.repr 8) tint)))
          (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
            (Econst_int (Int.repr 9) tint)))
        (Ssequence
          (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                         (Econst_int (Int.repr 1) tint) tint)
            (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
              (Econst_int (Int.repr 1) tint))
            (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                           (Econst_int (Int.repr 2) tint) tint)
              (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
                (Econst_int (Int.repr 2) tint))
              (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                             (Econst_int (Int.repr 3) tint) tint)
                (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
                  (Econst_int (Int.repr 3) tint))
                (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                               (Econst_int (Int.repr 4) tint) tint)
                  (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
                    (Econst_int (Int.repr 4) tint))
                  (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                                 (Econst_int (Int.repr 5) tint) tint)
                    (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
                      (Econst_int (Int.repr 5) tint))
                    (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                                   (Econst_int (Int.repr 6) tint) tint)
                      (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
                        (Econst_int (Int.repr 6) tint))
                      (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                                     (Econst_int (Int.repr 7) tint) tint)
                        (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
                          (Econst_int (Int.repr 7) tint))
                        (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                                       (Econst_int (Int.repr 8) tint) tint)
                          (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
                            (Econst_int (Int.repr 8) tint))
                          (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                                         (Econst_int (Int.repr 9) tint) tint)
                            (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
                              (Econst_int (Int.repr 9) tint))
                            (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                                           (Econst_int (Int.repr 10) tint)
                                           tint)
                              (Sassign
                                (Ederef (Etempvar _p (tptr tint)) tint)
                                (Econst_int (Int.repr 10) tint))
                              (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                                             (Econst_int (Int.repr 11) tint)
                                             tint)
                                (Sassign
                                  (Ederef (Etempvar _p (tptr tint)) tint)
                                  (Econst_int (Int.repr 11) tint))
                                (Sassign
                                  (Ederef (Etempvar _p (tptr tint)) tint)
                                  (Econst_int (Int.repr 12) tint)))))))))))))
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _p (tptr tint)) :: nil))
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))
|}.

Definition f_ok_chain := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_n, tint) :: (_p, (tptr tint)) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Sset _n (Evar _failures tint))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Esizeof tint tulong) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    (Ssequence
      (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr tint))
                     (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                     tint)
        (Sreturn (Some (Econst_int (Int.repr 1) tint)))
        Sskip)
      (Ssequence
        (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                       (Econst_int (Int.repr 0) tint) tint)
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _p (tptr tint)) :: nil))
            (Sreturn (Some (Econst_int (Int.repr 0) tint))))
          (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                         (Econst_int (Int.repr 1) tint) tint)
            (Ssequence
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Etempvar _p (tptr tint)) :: nil))
              (Sreturn (Some (Econst_int (Int.repr 1) tint))))
            (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                           (Econst_int (Int.repr 2) tint) tint)
              (Ssequence
                (Scall None
                  (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                cc_default))
                  ((Etempvar _p (tptr tint)) :: nil))
                (Sreturn (Some (Econst_int (Int.repr 2) tint))))
              (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                             (Econst_int (Int.repr 3) tint) tint)
                (Ssequence
                  (Scall None
                    (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                  cc_default))
                    ((Etempvar _p (tptr tint)) :: nil))
                  (Sreturn (Some (Econst_int (Int.repr 3) tint))))
                (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                               (Econst_int (Int.repr 4) tint) tint)
                  (Ssequence
                    (Scall None
                      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                    cc_default))
                      ((Etempvar _p (tptr tint)) :: nil))
                    (Sreturn (Some (Econst_int (Int.repr 4) tint))))
                  (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                                 (Econst_int (Int.repr 5) tint) tint)
                    (Ssequence
                      (Scall None
                        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                      cc_default))
                        ((Etempvar _p (tptr tint)) :: nil))
                      (Sreturn (Some (Econst_int (Int.repr 5) tint))))
                    (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                                   (Econst_int (Int.repr 6) tint) tint)
                      (Ssequence
                        (Scall None
                          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                        cc_default))
                          ((Etempvar _p (tptr tint)) :: nil))
                        (Sreturn (Some (Econst_int (Int.repr 6) tint))))
                      (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                                     (Econst_int (Int.repr 7) tint) tint)
                        (Ssequence
                          (Scall None
                            (Evar _free (Tfunction ((tptr tvoid) :: nil)
                                          tvoid cc_default))
                            ((Etempvar _p (tptr tint)) :: nil))
                          (Sreturn (Some (Econst_int (Int.repr 7) tint))))
                        (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                                       (Econst_int (Int.repr 8) tint) tint)
                          (Ssequence
                            (Scall None
                              (Evar _free (Tfunction ((tptr tvoid) :: nil)
                                            tvoid cc_default))
                              ((Etempvar _p (tptr tint)) :: nil))
                            (Sreturn (Some (Econst_int (Int.repr 8) tint))))
                          (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                                         (Econst_int (Int.repr 9) tint) tint)
                            (Ssequence
                              (Scall None
                                (Evar _free (Tfunction ((tptr tvoid) :: nil)
                                              tvoid cc_default))
                                ((Etempvar _p (tptr tint)) :: nil))
                              (Sreturn (Some (Econst_int (Int.repr 9) tint))))
                            (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                                           (Econst_int (Int.repr 10) tint)
                                           tint)
                              (Ssequence
                                (Scall None
                                  (Evar _free (Tfunction
                                                ((tptr tvoid) :: nil) tvoid
                                                cc_default))
                                  ((Etempvar _p (tptr tint)) :: nil))
                                (Sreturn (Some (Econst_int (Int.repr 10) tint))))
                              (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                                             (Econst_int (Int.repr 11) tint)
                                             tint)
                                (Ssequence
                                  (Scall None
                                    (Evar _free (Tfunction
                                                  ((tptr tvoid) :: nil) tvoid
                                                  cc_default))
                                    ((Etempvar _p (tptr tint)) :: nil))
                                  (Sreturn (Some (Econst_int (Int.repr 11) tint))))
                                (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                                               (Econst_int (Int.repr 12) tint)
                                               tint)
                                  (Ssequence
                                    (Scall None
                                      (Evar _free (Tfunction
                                                    ((tptr tvoid) :: nil)
                                                    tvoid cc_default))
                                      ((Etempvar _p (tptr tint)) :: nil))
                                    (Sreturn (Some (Econst_int (Int.repr 12) tint))))
                                  (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                                                 (Econst_int (Int.repr 13) tint)
                                                 tint)
                                    (Ssequence
                                      (Scall None
                                        (Evar _free (Tfunction
                                                      ((tptr tvoid) :: nil)
                                                      tvoid cc_default))
                                        ((Etempvar _p (tptr tint)) :: nil))
                                      (Sreturn (Some (Econst_int (Int.repr 13) tint))))
                                    (Sifthenelse (Ebinop Oeq
                                                   (Etempvar _n tint)
                                                   (Econst_int (Int.repr 14) tint)
                                                   tint)
                                      (Ssequence
                                        (Scall None
                                          (Evar _free (Tfunction
                                                        ((tptr tvoid) :: nil)
                                                        tvoid cc_default))
                                          ((Etempvar _p (tptr tint)) :: nil))
                                        (Sreturn (Some (Econst_int (Int.repr 14) tint))))
                                      (Sifthenelse (Ebinop Oeq
                                                     (Etempvar _n tint)
                                                     (Econst_int (Int.repr 15) tint)
                                                     tint)
                                        (Ssequence
                                          (Scall None
                                            (Evar _free (Tfunction
                                                          ((tptr tvoid) ::
                                                           nil) tvoid
                                                          cc_default))
                                            ((Etempvar _p (tptr tint)) ::
                                             nil))
                                          (Sreturn (Some (Econst_int (Int.repr 15) tint))))
                                        (Sifthenelse (Ebinop Oeq
                                                       (Etempvar _n tint)
                                                       (Econst_int (Int.repr 16) tint)
                                                       tint)
                                          (Ssequence
                                            (Scall None
                                              (Evar _free (Tfunction
                                                            ((tptr tvoid) ::
                                                             nil) tvoid
                                                            cc_default))
                                              ((Etempvar _p (tptr tint)) ::
                                               nil))
                                            (Sreturn (Some (Econst_int (Int.repr 16) tint))))
                                          (Sifthenelse (Ebinop Oeq
                                                         (Etempvar _n tint)
                                                         (Econst_int (Int.repr 17) tint)
                                                         tint)
                                            (Ssequence
                                              (Scall None
                                                (Evar _free (Tfunction
                                                              ((tptr tvoid) ::
                                                               nil) tvoid
                                                              cc_default))
                                                ((Etempvar _p (tptr tint)) ::
                                                 nil))
                                              (Sreturn (Some (Econst_int (Int.repr 17) tint))))
                                            (Sifthenelse (Ebinop Oeq
                                                           (Etempvar _n tint)
                                                           (Econst_int (Int.repr 18) tint)
                                                           tint)
                                              (Ssequence
                                                (Scall None
                                                  (Evar _free (Tfunction
                                                                ((tptr tvoid) ::
                                                                 nil) tvoid
                                                                cc_default))
                                                  ((Etempvar _p (tptr tint)) ::
                                                   nil))
                                                (Sreturn (Some (Econst_int (Int.repr 18) tint))))
                                              (Sifthenelse (Ebinop Oeq
                                                             (Etempvar _n tint)
                                                             (Econst_int (Int.repr 19) tint)
                                                             tint)
                                                (Ssequence
                                                  (Scall None
                                                    (Evar _free (Tfunction
                                                                  ((tptr tvoid) ::
                                                                   nil) tvoid
                                                                  cc_default))
                                                    ((Etempvar _p (tptr tint)) ::
                                                     nil))
                                                  (Sreturn (Some (Econst_int (Int.repr 19) tint))))
                                                (Sifthenelse (Ebinop Oeq
                                                               (Etempvar _n tint)
                                                               (Econst_int (Int.repr 20) tint)
                                                               tint)
                                                  (Ssequence
                                                    (Scall None
                                                      (Evar _free (Tfunction
                                                                    ((tptr tvoid) ::
                                                                    nil)
                                                                    tvoid
                                                                    cc_default))
                                                      ((Etempvar _p (tptr tint)) ::
                                                       nil))
                                                    (Sreturn (Some (Econst_int (Int.repr 20) tint))))
                                                  (Sifthenelse (Ebinop Oeq
                                                                 (Etempvar _n tint)
                                                                 (Econst_int (Int.repr 21) tint)
                                                                 tint)
                                                    (Ssequence
                                                      (Scall None
                                                        (Evar _free (Tfunction
                                                                    ((tptr tvoid) ::
                                                                    nil)
                                                                    tvoid
                                                                    cc_default))
                                                        ((Etempvar _p (tptr tint)) ::
                                                         nil))
                                                      (Sreturn (Some (Econst_int (Int.repr 21) tint))))
                                                    (Sifthenelse (Ebinop Oeq
                                                                   (Etempvar _n tint)
                                                                   (Econst_int (Int.repr 22) tint)
                                                                   tint)
                                                      (Ssequence
                                                        (Scall None
                                                          (Evar _free 
                                                          (Tfunction
                                                            ((tptr tvoid) ::
                                                             nil) tvoid
                                                            cc_default))
                                                          ((Etempvar _p (tptr tint)) ::
                                                           nil))
                                                        (Sreturn (Some (Econst_int (Int.repr 22) tint))))
                                                      (Sifthenelse (Ebinop Oeq
                                                                    (Etempvar _n tint)
                                                                    (Econst_int (Int.repr 23) tint)
                                                                    tint)
                                                        (Ssequence
                                                          (Scall None
                                                            (Evar _free 
                                                            (Tfunction
                                                              ((tptr tvoid) ::
                                                               nil) tvoid
                                                              cc_default))
                                                            ((Etempvar _p (tptr tint)) ::
                                                             nil))
                                                          (Sreturn (Some (Econst_int (Int.repr 23) tint))))
                                                        (Sifthenelse 
                                                          (Ebinop Oeq
                                                            (Etempvar _n tint)
                                                            (Econst_int (Int.repr 24) tint)
                                                            tint)
                                                          (Ssequence
                                                            (Scall None
                                                              (Evar _free 
                                                              (Tfunction
                                                                ((tptr tvoid) ::
                                                                 nil) tvoid
                                                                cc_default))
                                                              ((Etempvar _p (tptr tint)) ::
                                                               nil))
                                                            (Sreturn (Some (Econst_int (Int.repr 24) tint))))
                                                          (Sifthenelse 
                                                            (Ebinop Oeq
                                                              (Etempvar _n tint)
                                                              (Econst_int (Int.repr 25) tint)
                                                              tint)
                                                            (Ssequence
                                                              (Scall None
                                                                (Evar _free 
                                                                (Tfunction
                                                                  ((tptr tvoid) ::
                                                                   nil) tvoid
                                                                  cc_default))
                                                                ((Etempvar _p (tptr tint)) ::
                                                                 nil))
                                                              (Sreturn (Some (Econst_int (Int.repr 25) tint))))
                                                            (Sassign
                                                              (Ederef
                                                                (Etempvar _p (tptr tint))
                                                                tint)
                                                              (Econst_int (Int.repr 1) tint))))))))))))))))))))))))))))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _p (tptr tint)) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_bad_chain := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_n, tint) :: (_p, (tptr tint)) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Sset _n (Evar _failures tint))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Esizeof tint tulong) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    (Ssequence
      (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr tint))
                     (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                     tint)
        (Sreturn (Some (Econst_int (Int.repr 1) tint)))
        Sskip)
      (Ssequence
        (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                       (Econst_int (Int.repr 0) tint) tint)
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _p (tptr tint)) :: nil))
            (Sreturn (Some (Econst_int (Int.repr 0) tint))))
          (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                         (Econst_int (Int.repr 1) tint) tint)
            (Ssequence
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Etempvar _p (tptr tint)) :: nil))
              (Sreturn (Some (Econst_int (Int.repr 1) tint))))
            (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                           (Econst_int (Int.repr 2) tint) tint)
              (Ssequence
                (Scall None
                  (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                cc_default))
                  ((Etempvar _p (tptr tint)) :: nil))
                (Sreturn (Some (Econst_int (Int.repr 2) tint))))
              (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                             (Econst_int (Int.repr 3) tint) tint)
                (Ssequence
                  (Scall None
                    (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                  cc_default))
                    ((Etempvar _p (tptr tint)) :: nil))
                  (Sreturn (Some (Econst_int (Int.repr 3) tint))))
                (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                               (Econst_int (Int.repr 4) tint) tint)
                  (Ssequence
                    (Scall None
                      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                    cc_default))
                      ((Etempvar _p (tptr tint)) :: nil))
                    (Sreturn (Some (Econst_int (Int.repr 4) tint))))
                  (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                                 (Econst_int (Int.repr 5) tint) tint)
                    (Ssequence
                      (Scall None
                        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                      cc_default))
                        ((Etempvar _p (tptr tint)) :: nil))
                      (Sreturn (Some (Econst_int (Int.repr 5) tint))))
                    (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                                   (Econst_int (Int.repr 6) tint) tint)
                      (Ssequence
                        (Scall None
                          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                        cc_default))
                          ((Etempvar _p (tptr tint)) :: nil))
                        (Sreturn (Some (Econst_int (Int.repr 6) tint))))
                      (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                                     (Econst_int (Int.repr 7) tint) tint)
                        (Ssequence
                          (Scall None
                            (Evar _free (Tfunction ((tptr tvoid) :: nil)
                                          tvoid cc_default))
                            ((Etempvar _p (tptr tint)) :: nil))
                          (Sreturn (Some (Econst_int (Int.repr 7) tint))))
                        (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                                       (Econst_int (Int.repr 8) tint) tint)
                          (Ssequence
                            (Scall None
                              (Evar _free (Tfunction ((tptr tvoid) :: nil)
                                            tvoid cc_default))
                              ((Etempvar _p (tptr tint)) :: nil))
                            (Sreturn (Some (Econst_int (Int.repr 8) tint))))
                          (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                                         (Econst_int (Int.repr 9) tint) tint)
                            (Ssequence
                              (Scall None
                                (Evar _free (Tfunction ((tptr tvoid) :: nil)
                                              tvoid cc_default))
                                ((Etempvar _p (tptr tint)) :: nil))
                              (Sreturn (Some (Econst_int (Int.repr 9) tint))))
                            (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                                           (Econst_int (Int.repr 10) tint)
                                           tint)
                              (Ssequence
                                (Scall None
                                  (Evar _free (Tfunction
                                                ((tptr tvoid) :: nil) tvoid
                                                cc_default))
                                  ((Etempvar _p (tptr tint)) :: nil))
                                (Sreturn (Some (Econst_int (Int.repr 10) tint))))
                              (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                                             (Econst_int (Int.repr 11) tint)
                                             tint)
                                (Ssequence
                                  (Scall None
                                    (Evar _free (Tfunction
                                                  ((tptr tvoid) :: nil) tvoid
                                                  cc_default))
                                    ((Etempvar _p (tptr tint)) :: nil))
                                  (Sreturn (Some (Econst_int (Int.repr 11) tint))))
                                (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                                               (Econst_int (Int.repr 12) tint)
                                               tint)
                                  (Ssequence
                                    (Scall None
                                      (Evar _free (Tfunction
                                                    ((tptr tvoid) :: nil)
                                                    tvoid cc_default))
                                      ((Etempvar _p (tptr tint)) :: nil))
                                    (Sreturn (Some (Econst_int (Int.repr 12) tint))))
                                  (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                                                 (Econst_int (Int.repr 13) tint)
                                                 tint)
                                    (Ssequence
                                      (Scall None
                                        (Evar _free (Tfunction
                                                      ((tptr tvoid) :: nil)
                                                      tvoid cc_default))
                                        ((Etempvar _p (tptr tint)) :: nil))
                                      (Sreturn (Some (Econst_int (Int.repr 13) tint))))
                                    (Sifthenelse (Ebinop Oeq
                                                   (Etempvar _n tint)
                                                   (Econst_int (Int.repr 14) tint)
                                                   tint)
                                      (Ssequence
                                        (Scall None
                                          (Evar _free (Tfunction
                                                        ((tptr tvoid) :: nil)
                                                        tvoid cc_default))
                                          ((Etempvar _p (tptr tint)) :: nil))
                                        (Sreturn (Some (Econst_int (Int.repr 14) tint))))
                                      (Sifthenelse (Ebinop Oeq
                                                     (Etempvar _n tint)
                                                     (Econst_int (Int.repr 15) tint)
                                                     tint)
                                        (Ssequence
                                          (Scall None
                                            (Evar _free (Tfunction
                                                          ((tptr tvoid) ::
                                                           nil) tvoid
                                                          cc_default))
                                            ((Etempvar _p (tptr tint)) ::
                                             nil))
                                          (Sreturn (Some (Econst_int (Int.repr 15) tint))))
                                        (Sifthenelse (Ebinop Oeq
                                                       (Etempvar _n tint)
                                                       (Econst_int (Int.repr 16) tint)
                                                       tint)
                                          (Ssequence
                                            (Scall None
                                              (Evar _free (Tfunction
                                                            ((tptr tvoid) ::
                                                             nil) tvoid
                                                            cc_default))
                                              ((Etempvar _p (tptr tint)) ::
                                               nil))
                                            (Sreturn (Some (Econst_int (Int.repr 16) tint))))
                                          (Sifthenelse (Ebinop Oeq
                                                         (Etempvar _n tint)
                                                         (Econst_int (Int.repr 17) tint)
                                                         tint)
                                            (Ssequence
                                              (Scall None
                                                (Evar _free (Tfunction
                                                              ((tptr tvoid) ::
                                                               nil) tvoid
                                                              cc_default))
                                                ((Etempvar _p (tptr tint)) ::
                                                 nil))
                                              (Sreturn (Some (Econst_int (Int.repr 17) tint))))
                                            (Sifthenelse (Ebinop Oeq
                                                           (Etempvar _n tint)
                                                           (Econst_int (Int.repr 18) tint)
                                                           tint)
                                              (Ssequence
                                                (Scall None
                                                  (Evar _free (Tfunction
                                                                ((tptr tvoid) ::
                                                                 nil) tvoid
                                                                cc_default))
                                                  ((Etempvar _p (tptr tint)) ::
                                                   nil))
                                                (Sreturn (Some (Econst_int (Int.repr 18) tint))))
                                              (Sifthenelse (Ebinop Oeq
                                                             (Etempvar _n tint)
                                                             (Econst_int (Int.repr 19) tint)
                                                             tint)
                                                (Ssequence
                                                  (Scall None
                                                    (Evar _free (Tfunction
                                                                  ((tptr tvoid) ::
                                                                   nil) tvoid
                                                                  cc_default))
                                                    ((Etempvar _p (tptr tint)) ::
                                                     nil))
                                                  (Sreturn (Some (Econst_int (Int.repr 19) tint))))
                                                (Sifthenelse (Ebinop Oeq
                                                               (Etempvar _n tint)
                                                               (Econst_int (Int.repr 20) tint)
                                                               tint)
                                                  (Scall None
                                                    (Evar _free (Tfunction
                                                                  ((tptr tvoid) ::
                                                                   nil) tvoid
                                                                  cc_default))
                                                    ((Etempvar _p (tptr tint)) ::
                                                     nil))
                                                  (Sifthenelse (Ebinop Oeq
                                                                 (Etempvar _n tint)
                                                                 (Econst_int (Int.repr 21) tint)
                                                                 tint)
                                                    (Ssequence
                                                      (Scall None
                                                        (Evar _free (Tfunction
                                                                    ((tptr tvoid) ::
                                                                    nil)
                                                                    tvoid
                                                                    cc_default))
                                                        ((Etempvar _p (tptr tint)) ::
                                                         nil))
                                                      (Sreturn (Some (Econst_int (Int.repr 21) tint))))
                                                    (Sifthenelse (Ebinop Oeq
                                                                   (Etempvar _n tint)
                                                                   (Econst_int (Int.repr 22) tint)
                                                                   tint)
                                                      (Ssequence
                                                        (Scall None
                                                          (Evar _free 
                                                          (Tfunction
                                                            ((tptr tvoid) ::
                                                             nil) tvoid
                                                            cc_default))
                                                          ((Etempvar _p (tptr tint)) ::
                                                           nil))
                                                        (Sreturn (Some (Econst_int (Int.repr 22) tint))))
                                                      (Sifthenelse (Ebinop Oeq
                                                                    (Etempvar _n tint)
                                                                    (Econst_int (Int.repr 23) tint)
                                                                    tint)
                                                        (Ssequence
                                                          (Scall None
                                                            (Evar _free 
                                                            (Tfunction
                                                              ((tptr tvoid) ::
                                                               nil) tvoid
                                                              cc_default))
                                                            ((Etempvar _p (tptr tint)) ::
                                                             nil))
                                                          (Sreturn (Some (Econst_int (Int.repr 23) tint))))
                                                        (Sifthenelse 
                                                          (Ebinop Oeq
                                                            (Etempvar _n tint)
                                                            (Econst_int (Int.repr 24) tint)
                                                            tint)
                                                          (Ssequence
                                                            (Scall None
                                                              (Evar _free 
                                                              (Tfunction
                                                                ((tptr tvoid) ::
                                                                 nil) tvoid
                                                                cc_default))
                                                              ((Etempvar _p (tptr tint)) ::
                                                               nil))
                                                            (Sreturn (Some (Econst_int (Int.repr 24) tint))))
                                                          (Sifthenelse 
                                                            (Ebinop Oeq
                                                              (Etempvar _n tint)
                                                              (Econst_int (Int.repr 25) tint)
                                                              tint)
                                                            (Ssequence
                                                              (Scall None
                                                                (Evar _free 
                                                                (Tfunction
                                                                  ((tptr tvoid) ::
                                                                   nil) tvoid
                                                                  cc_default))
                                                                ((Etempvar _p (tptr tint)) ::
                                                                 nil))
                                                              (Sreturn (Some (Econst_int (Int.repr 25) tint))))
                                                            (Sassign
                                                              (Ederef
                                                                (Etempvar _p (tptr tint))
                                                                tint)
                                                              (Econst_int (Int.repr 1) tint))))))))))))))))))))))))))))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _p (tptr tint)) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_main := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sreturn (Some (Econst_int (Int.repr 0) tint)))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition composites : list composite_definition :=
nil.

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
 (_abort,
   Gfun(External (EF_external "abort" (mksignature nil AST.Xvoid cc_default))
     nil tvoid cc_default)) :: (_failures, Gvar v_failures) ::
 (_ok_many_tests, Gfun(Internal f_ok_many_tests)) ::
 (_bad_after_many_tests, Gfun(Internal f_bad_after_many_tests)) ::
 (_bad_one_branch, Gfun(Internal f_bad_one_branch)) ::
 (_bad_other_branch, Gfun(Internal f_bad_other_branch)) ::
 (_bad_leak_in_one_branch, Gfun(Internal f_bad_leak_in_one_branch)) ::
 (_ok_same_in_both, Gfun(Internal f_ok_same_in_both)) ::
 (_ok_different, Gfun(Internal f_ok_different)) ::
 (_bad_borrow_of_released, Gfun(Internal f_bad_borrow_of_released)) ::
 (_ok_exits, Gfun(Internal f_ok_exits)) ::
 (_bad_exit, Gfun(Internal f_bad_exit)) ::
 (_ok_nested, Gfun(Internal f_ok_nested)) ::
 (_ok_chain, Gfun(Internal f_ok_chain)) ::
 (_bad_chain, Gfun(Internal f_bad_chain)) ::
 (_main, Gfun(Internal f_main)) :: nil).

Definition public_idents : list ident :=
(_main :: _bad_chain :: _ok_chain :: _ok_nested :: _bad_exit :: _ok_exits ::
 _bad_borrow_of_released :: _ok_different :: _ok_same_in_both ::
 _bad_leak_in_one_branch :: _bad_other_branch :: _bad_one_branch ::
 _bad_after_many_tests :: _ok_many_tests :: _abort :: _free :: _malloc ::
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


