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
  Definition source_file := "setjmp.c".
  Definition normalized := false.
End Info.

Definition __94 : ident := $"_94".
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
Definition ___jmp_buf_tag : ident := $"__jmp_buf_tag".
Definition ___jmpbuf : ident := $"__jmpbuf".
Definition ___mask_was_saved : ident := $"__mask_was_saved".
Definition ___saved_mask : ident := $"__saved_mask".
Definition ___stringlit_1 : ident := $"__stringlit_1".
Definition ___val : ident := $"__val".
Definition __setjmp : ident := $"_setjmp".
Definition _again : ident := $"again".
Definition _allocates : ident := $"allocates".
Definition _argc : ident := $"argc".
Definition _b : ident := $"b".
Definition _bad_changed : ident := $"bad_changed".
Definition _bad_leaks : ident := $"bad_leaks".
Definition _bad_leaks_here : ident := $"bad_leaks_here".
Definition _bad_much_later : ident := $"bad_much_later".
Definition _bad_releases_twice : ident := $"bad_releases_twice".
Definition _check : ident := $"check".
Definition _current : ident := $"current".
Definition _env : ident := $"env".
Definition _fail : ident := $"fail".
Definition _fail_current : ident := $"fail_current".
Definition _failed : ident := $"failed".
Definition _free : ident := $"free".
Definition _handler : ident := $"handler".
Definition _i : ident := $"i".
Definition _inner : ident := $"inner".
Definition _longjmp : ident := $"longjmp".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _n : ident := $"n".
Definition _ok : ident := $"ok".
Definition _ok_expects_failures : ident := $"ok_expects_failures".
Definition _ok_from_loops : ident := $"ok_from_loops".
Definition _ok_in_branches : ident := $"ok_in_branches".
Definition _ok_local_buffer : ident := $"ok_local_buffer".
Definition _ok_nested : ident := $"ok_nested".
Definition _ok_releases_after : ident := $"ok_releases_after".
Definition _ok_twice : ident := $"ok_twice".
Definition _ok_volatile_variable : ident := $"ok_volatile_variable".
Definition _other : ident := $"other".
Definition _parse : ident := $"parse".
Definition _s : ident := $"s".
Definition _t : ident := $"t".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.
Definition _t'4 : ident := 131%positive.

Definition v___stringlit_1 := {|
  gvar_info := (tarray tschar 2);
  gvar_init := (Init_int8 (Int.repr 97) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v_env := {|
  gvar_info := (tarray (Tstruct ___jmp_buf_tag noattr) 1);
  gvar_init := (Init_space 200 :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition v_other := {|
  gvar_info := (tarray (Tstruct ___jmp_buf_tag noattr) 1);
  gvar_init := (Init_space 200 :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition v_handler := {|
  gvar_info := (tptr (Tfunction nil tvoid cc_default));
  gvar_init := (Init_space 8 :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition f_fail := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Scall None
  (Evar _longjmp (Tfunction
                   ((tptr (Tstruct ___jmp_buf_tag noattr)) :: tint :: nil)
                   tvoid cc_default))
  ((Evar _env (tarray (Tstruct ___jmp_buf_tag noattr) 1)) ::
   (Econst_int (Int.repr 1) tint) :: nil))
|}.

Definition f_check := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_ok, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sifthenelse (Eunop Onotbool (Etempvar _ok tint) tint)
  (Scall None (Evar _handler (tptr (Tfunction nil tvoid cc_default))) nil)
  Sskip)
|}.

Definition f_parse := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None (Evar _check (Tfunction (tint :: nil) tvoid cc_default))
    ((Ebinop One
       (Ederef
         (Ebinop Oadd (Etempvar _s (tptr tschar))
           (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
       (Econst_int (Int.repr 0) tint) tint) :: nil))
  (Sreturn (Some (Ederef
                   (Ebinop Oadd (Etempvar _s (tptr tschar))
                     (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar))))
|}.

Definition f_ok_expects_failures := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_failed, tint) :: (_t'2, tint) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Sset _failed (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sassign (Evar _handler (tptr (Tfunction nil tvoid cc_default)))
      (Evar _fail (Tfunction nil tvoid cc_default)))
    (Ssequence
      (Ssequence
        (Scall (Some _t'1)
          (Evar __setjmp (Tfunction
                           ((tptr (Tstruct ___jmp_buf_tag noattr)) :: nil)
                           tint cc_default))
          ((Evar _env (tarray (Tstruct ___jmp_buf_tag noattr) 1)) :: nil))
        (Sifthenelse (Ebinop Oeq (Etempvar _t'1 tint)
                       (Econst_int (Int.repr 0) tint) tint)
          (Scall None
            (Evar _check (Tfunction (tint :: nil) tvoid cc_default))
            ((Econst_int (Int.repr 0) tint) :: nil))
          (Sset _failed (Econst_int (Int.repr 1) tint))))
      (Ssequence
        (Ssequence
          (Scall (Some _t'2)
            (Evar __setjmp (Tfunction
                             ((tptr (Tstruct ___jmp_buf_tag noattr)) :: nil)
                             tint cc_default))
            ((Evar _env (tarray (Tstruct ___jmp_buf_tag noattr) 1)) :: nil))
          (Sifthenelse (Ebinop Oeq (Etempvar _t'2 tint)
                         (Econst_int (Int.repr 0) tint) tint)
            (Scall None
              (Evar _check (Tfunction (tint :: nil) tvoid cc_default))
              ((Econst_int (Int.repr 1) tint) :: nil))
            (Sset _failed (Econst_int (Int.repr 1) tint))))
        (Sreturn (Some (Etempvar _failed tint)))))))
|}.

Definition f_ok_releases_after := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_s, (tptr tschar)) :: (_t'2, tint) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 10) tint) :: nil))
    (Sset _s (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sassign (Evar _handler (tptr (Tfunction nil tvoid cc_default)))
      (Evar _fail (Tfunction nil tvoid cc_default)))
    (Ssequence
      (Sifthenelse (Eunop Onotbool (Etempvar _s (tptr tschar)) tint)
        (Sreturn (Some (Econst_int (Int.repr 1) tint)))
        Sskip)
      (Ssequence
        (Sassign
          (Ederef
            (Ebinop Oadd (Etempvar _s (tptr tschar))
              (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
          (Econst_int (Int.repr 97) tint))
        (Ssequence
          (Ssequence
            (Scall (Some _t'2)
              (Evar __setjmp (Tfunction
                               ((tptr (Tstruct ___jmp_buf_tag noattr)) ::
                                nil) tint cc_default))
              ((Evar _env (tarray (Tstruct ___jmp_buf_tag noattr) 1)) :: nil))
            (Sifthenelse (Ebinop Oeq (Etempvar _t'2 tint)
                           (Econst_int (Int.repr 0) tint) tint)
              (Scall None
                (Evar _parse (Tfunction ((tptr tschar) :: nil) tint
                               cc_default))
                ((Etempvar _s (tptr tschar)) :: nil))
              Sskip))
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _s (tptr tschar)) :: nil))
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))
|}.

Definition f_ok_twice := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_s, (tptr tschar)) :: (_t, (tptr tschar)) :: (_t'4, tint) ::
               (_t'3, (tptr tvoid)) :: (_t'2, tint) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 10) tint) :: nil))
    (Sset _s (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sassign (Evar _handler (tptr (Tfunction nil tvoid cc_default)))
      (Evar _fail (Tfunction nil tvoid cc_default)))
    (Ssequence
      (Sifthenelse (Eunop Onotbool (Etempvar _s (tptr tschar)) tint)
        (Sreturn (Some (Econst_int (Int.repr 1) tint)))
        Sskip)
      (Ssequence
        (Sassign
          (Ederef
            (Ebinop Oadd (Etempvar _s (tptr tschar))
              (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
          (Econst_int (Int.repr 97) tint))
        (Ssequence
          (Ssequence
            (Scall (Some _t'2)
              (Evar __setjmp (Tfunction
                               ((tptr (Tstruct ___jmp_buf_tag noattr)) ::
                                nil) tint cc_default))
              ((Evar _env (tarray (Tstruct ___jmp_buf_tag noattr) 1)) :: nil))
            (Sifthenelse (Ebinop Oeq (Etempvar _t'2 tint)
                           (Econst_int (Int.repr 0) tint) tint)
              (Scall None
                (Evar _parse (Tfunction ((tptr tschar) :: nil) tint
                               cc_default))
                ((Etempvar _s (tptr tschar)) :: nil))
              Sskip))
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _s (tptr tschar)) :: nil))
            (Ssequence
              (Ssequence
                (Scall (Some _t'3)
                  (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                                  cc_default))
                  ((Econst_int (Int.repr 10) tint) :: nil))
                (Sset _t (Etempvar _t'3 (tptr tvoid))))
              (Ssequence
                (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar))
                               tint)
                  (Sreturn (Some (Econst_int (Int.repr 1) tint)))
                  Sskip)
                (Ssequence
                  (Sassign
                    (Ederef
                      (Ebinop Oadd (Etempvar _t (tptr tschar))
                        (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
                    (Econst_int (Int.repr 97) tint))
                  (Ssequence
                    (Ssequence
                      (Scall (Some _t'4)
                        (Evar __setjmp (Tfunction
                                         ((tptr (Tstruct ___jmp_buf_tag noattr)) ::
                                          nil) tint cc_default))
                        ((Evar _env (tarray (Tstruct ___jmp_buf_tag noattr) 1)) ::
                         nil))
                      (Sifthenelse (Ebinop Oeq (Etempvar _t'4 tint)
                                     (Econst_int (Int.repr 0) tint) tint)
                        (Scall None
                          (Evar _parse (Tfunction ((tptr tschar) :: nil) tint
                                         cc_default))
                          ((Etempvar _t (tptr tschar)) :: nil))
                        Sskip))
                    (Ssequence
                      (Scall None
                        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                      cc_default))
                        ((Etempvar _t (tptr tschar)) :: nil))
                      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))))))))
|}.

Definition f_ok_in_branches := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_s, (tptr tschar)) :: (_argc, tint) :: (_t'3, tint) ::
               (_t'2, tint) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 10) tint) :: nil))
    (Sset _s (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _s (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sassign
        (Ederef
          (Ebinop Oadd (Etempvar _s (tptr tschar))
            (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
        (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Sset _argc (Econst_int (Int.repr 2) tint))
        (Ssequence
          (Sifthenelse (Ebinop One
                         (Ederef
                           (Ebinop Oadd (Etempvar _s (tptr tschar))
                             (Econst_int (Int.repr 1) tint) (tptr tschar))
                           tschar) (Econst_int (Int.repr 1) tint) tint)
            (Sloop
              (Ssequence
                (Scall (Some _t'3)
                  (Evar __setjmp (Tfunction
                                   ((tptr (Tstruct ___jmp_buf_tag noattr)) ::
                                    nil) tint cc_default))
                  ((Evar _env (tarray (Tstruct ___jmp_buf_tag noattr) 1)) ::
                   nil))
                (Sifthenelse (Ebinop Oeq (Etempvar _t'3 tint)
                               (Econst_int (Int.repr 0) tint) tint)
                  (Sloop
                    (Ssequence
                      (Ssequence
                        (Ssequence
                          (Sset _t'2 (Etempvar _argc tint))
                          (Sset _argc
                            (Ebinop Osub (Etempvar _t'2 tint)
                              (Econst_int (Int.repr 1) tint) tint)))
                        (Sifthenelse (Etempvar _t'2 tint) Sskip Sbreak))
                      (Scall None
                        (Evar _parse (Tfunction ((tptr tschar) :: nil) tint
                                       cc_default))
                        ((Etempvar _s (tptr tschar)) :: nil)))
                    Sskip)
                  Sskip))
              Sbreak)
            Sskip)
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _s (tptr tschar)) :: nil))
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))
|}.

Definition f_ok_from_loops := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_s, (tptr tschar)) :: (_i, tint) :: (_t'3, tint) ::
               (_t'2, tint) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 10) tint) :: nil))
    (Sset _s (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _s (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sassign
        (Ederef
          (Ebinop Oadd (Etempvar _s (tptr tschar))
            (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
        (Econst_int (Int.repr 1) tint))
      (Ssequence
        (Ssequence
          (Scall (Some _t'3)
            (Evar __setjmp (Tfunction
                             ((tptr (Tstruct ___jmp_buf_tag noattr)) :: nil)
                             tint cc_default))
            ((Evar _env (tarray (Tstruct ___jmp_buf_tag noattr) 1)) :: nil))
          (Sifthenelse (Ebinop Oeq (Etempvar _t'3 tint)
                         (Econst_int (Int.repr 0) tint) tint)
            (Ssequence
              (Sset _i (Econst_int (Int.repr 0) tint))
              (Sloop
                (Ssequence
                  (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                                 (Econst_int (Int.repr 10) tint) tint)
                    Sskip
                    Sbreak)
                  (Sswitch (Ederef
                             (Ebinop Oadd (Etempvar _s (tptr tschar))
                               (Econst_int (Int.repr 0) tint) (tptr tschar))
                             tschar)
                    (LScons (Some 1)
                      (Ssequence
                        (Sloop
                          (Ssequence
                            (Ssequence
                              (Scall (Some _t'2)
                                (Evar _parse (Tfunction
                                               ((tptr tschar) :: nil) tint
                                               cc_default))
                                ((Etempvar _s (tptr tschar)) :: nil))
                              (Sifthenelse (Etempvar _t'2 tint) Sskip Sbreak))
                            (Sassign
                              (Ederef
                                (Ebinop Oadd (Etempvar _s (tptr tschar))
                                  (Econst_int (Int.repr 0) tint)
                                  (tptr tschar)) tschar)
                              (Ebinop Oadd
                                (Ederef
                                  (Ebinop Oadd (Etempvar _s (tptr tschar))
                                    (Econst_int (Int.repr 0) tint)
                                    (tptr tschar)) tschar)
                                (Econst_int (Int.repr 1) tint) tint)))
                          Sskip)
                        Sbreak)
                      (LScons None
                        (Scall None
                          (Evar _check (Tfunction (tint :: nil) tvoid
                                         cc_default))
                          ((Etempvar _i tint) :: nil))
                        LSnil))))
                (Sset _i
                  (Ebinop Oadd (Etempvar _i tint)
                    (Econst_int (Int.repr 1) tint) tint))))
            Sskip))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _s (tptr tschar)) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition v_current := {|
  gvar_info := (tptr (tarray (Tstruct ___jmp_buf_tag noattr) 1));
  gvar_init := (Init_space 8 :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition f_fail_current := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Scall None
  (Evar _longjmp (Tfunction
                   ((tptr (Tstruct ___jmp_buf_tag noattr)) :: tint :: nil)
                   tvoid cc_default))
  ((Ederef (Evar _current (tptr (tarray (Tstruct ___jmp_buf_tag noattr) 1)))
     (tarray (Tstruct ___jmp_buf_tag noattr) 1)) ::
   (Econst_int (Int.repr 2) tint) :: nil))
|}.

Definition f_ok_local_buffer := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_b, (tarray (Tstruct ___jmp_buf_tag noattr) 1)) :: nil);
  fn_temps := ((_s, (tptr tschar)) :: (_t'3, tint) :: (_t'2, tint) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 10) tint) :: nil))
    (Sset _s (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _s (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sassign
        (Ederef
          (Ebinop Oadd (Etempvar _s (tptr tschar))
            (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
        (Econst_int (Int.repr 1) tint))
      (Ssequence
        (Sassign
          (Evar _current (tptr (tarray (Tstruct ___jmp_buf_tag noattr) 1)))
          (Eaddrof (Evar _b (tarray (Tstruct ___jmp_buf_tag noattr) 1))
            (tptr (tarray (Tstruct ___jmp_buf_tag noattr) 1))))
        (Ssequence
          (Ssequence
            (Scall (Some _t'2)
              (Evar __setjmp (Tfunction
                               ((tptr (Tstruct ___jmp_buf_tag noattr)) ::
                                nil) tint cc_default))
              ((Evar _b (tarray (Tstruct ___jmp_buf_tag noattr) 1)) :: nil))
            (Sifthenelse (Ebinop One (Etempvar _t'2 tint)
                           (Econst_int (Int.repr 0) tint) tint)
              (Ssequence
                (Scall None
                  (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                cc_default))
                  ((Etempvar _s (tptr tschar)) :: nil))
                (Sreturn (Some (Econst_int (Int.repr 1) tint))))
              Sskip))
          (Ssequence
            (Ssequence
              (Scall (Some _t'3)
                (Evar _parse (Tfunction ((tptr tschar) :: nil) tint
                               cc_default))
                ((Etempvar _s (tptr tschar)) :: nil))
              (Sifthenelse (Ebinop Oeq (Etempvar _t'3 tint)
                             (Econst_int (Int.repr 2) tint) tint)
                (Scall None
                  (Evar _fail_current (Tfunction nil tvoid cc_default)) nil)
                Sskip))
            (Ssequence
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Etempvar _s (tptr tschar)) :: nil))
              (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))))
|}.

Definition f_inner := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'2, tint) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'2)
      (Evar __setjmp (Tfunction
                       ((tptr (Tstruct ___jmp_buf_tag noattr)) :: nil) tint
                       cc_default))
      ((Evar _other (tarray (Tstruct ___jmp_buf_tag noattr) 1)) :: nil))
    (Sifthenelse (Ebinop Oeq (Etempvar _t'2 tint)
                   (Econst_int (Int.repr 0) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _parse (Tfunction ((tptr tschar) :: nil) tint cc_default))
            ((Etempvar _s (tptr tschar)) :: nil))
          (Sifthenelse (Ebinop Oeq (Etempvar _t'1 tint)
                         (Econst_int (Int.repr 7) tint) tint)
            (Scall None
              (Evar _longjmp (Tfunction
                               ((tptr (Tstruct ___jmp_buf_tag noattr)) ::
                                tint :: nil) tvoid cc_default))
              ((Evar _other (tarray (Tstruct ___jmp_buf_tag noattr) 1)) ::
               (Econst_int (Int.repr 1) tint) :: nil))
            Sskip))
        (Sreturn (Some (Econst_int (Int.repr 0) tint))))
      Sskip))
  (Sreturn (Some (Econst_int (Int.repr 1) tint))))
|}.

Definition f_ok_nested := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_s, (tptr tschar)) :: (_t'2, tint) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 10) tint) :: nil))
    (Sset _s (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _s (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sassign
        (Ederef
          (Ebinop Oadd (Etempvar _s (tptr tschar))
            (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
        (Econst_int (Int.repr 1) tint))
      (Ssequence
        (Ssequence
          (Scall (Some _t'2)
            (Evar __setjmp (Tfunction
                             ((tptr (Tstruct ___jmp_buf_tag noattr)) :: nil)
                             tint cc_default))
            ((Evar _env (tarray (Tstruct ___jmp_buf_tag noattr) 1)) :: nil))
          (Sifthenelse (Ebinop Oeq (Etempvar _t'2 tint)
                         (Econst_int (Int.repr 0) tint) tint)
            (Scall None
              (Evar _inner (Tfunction ((tptr tschar) :: nil) tint cc_default))
              ((Etempvar _s (tptr tschar)) :: nil))
            Sskip))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _s (tptr tschar)) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_ok_volatile_variable := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_n, (tvolatile tint)) :: nil);
  fn_temps := ((_t'2, (tvolatile tint)) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Sbuiltin None (EF_vstore Mint32)
    ((tptr (tvolatile tint)) :: (tvolatile tint) :: nil)
    ((Eaddrof (Evar _n (tvolatile tint)) (tptr (tvolatile tint))) ::
     (Econst_int (Int.repr 0) tint) :: nil))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar __setjmp (Tfunction
                         ((tptr (Tstruct ___jmp_buf_tag noattr)) :: nil) tint
                         cc_default))
        ((Evar _env (tarray (Tstruct ___jmp_buf_tag noattr) 1)) :: nil))
      (Sifthenelse (Ebinop Oeq (Etempvar _t'1 tint)
                     (Econst_int (Int.repr 0) tint) tint)
        (Ssequence
          (Sbuiltin None (EF_vstore Mint32)
            ((tptr (tvolatile tint)) :: (tvolatile tint) :: nil)
            ((Eaddrof (Evar _n (tvolatile tint)) (tptr (tvolatile tint))) ::
             (Econst_int (Int.repr 1) tint) :: nil))
          (Scall None
            (Evar _check (Tfunction (tint :: nil) tvoid cc_default))
            ((Econst_int (Int.repr 0) tint) :: nil)))
        Sskip))
    (Ssequence
      (Sbuiltin (Some _t'2) (EF_vload Mint32)
        ((tptr (tvolatile tint)) :: nil)
        ((Eaddrof (Evar _n (tvolatile tint)) (tptr (tvolatile tint))) :: nil))
      (Sreturn (Some (Etempvar _t'2 (tvolatile tint)))))))
|}.

Definition f_allocates := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 10) tint) :: nil))
    (Sset _t (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
      (Sreturn None)
      Sskip)
    (Ssequence
      (Scall None
        (Evar _parse (Tfunction ((tptr tschar) :: nil) tint cc_default))
        ((Etempvar _s (tptr tschar)) :: nil))
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _t (tptr tschar)) :: nil)))))
|}.

Definition f_bad_leaks := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar __setjmp (Tfunction
                       ((tptr (Tstruct ___jmp_buf_tag noattr)) :: nil) tint
                       cc_default))
      ((Evar _env (tarray (Tstruct ___jmp_buf_tag noattr) 1)) :: nil))
    (Sifthenelse (Ebinop Oeq (Etempvar _t'1 tint)
                   (Econst_int (Int.repr 0) tint) tint)
      (Scall None
        (Evar _allocates (Tfunction ((tptr tschar) :: nil) tvoid cc_default))
        ((Evar ___stringlit_1 (tarray tschar 2)) :: nil))
      Sskip))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition f_bad_leaks_here := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_s, (tptr tschar)) :: (_t'2, tint) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'2)
      (Evar __setjmp (Tfunction
                       ((tptr (Tstruct ___jmp_buf_tag noattr)) :: nil) tint
                       cc_default))
      ((Evar _env (tarray (Tstruct ___jmp_buf_tag noattr) 1)) :: nil))
    (Sifthenelse (Ebinop Oeq (Etempvar _t'2 tint)
                   (Econst_int (Int.repr 0) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 10) tint) :: nil))
          (Sset _s (Etempvar _t'1 (tptr tvoid))))
        (Ssequence
          (Sifthenelse (Eunop Onotbool (Etempvar _s (tptr tschar)) tint)
            (Sreturn (Some (Econst_int (Int.repr 1) tint)))
            Sskip)
          (Ssequence
            (Sassign
              (Ederef
                (Ebinop Oadd (Etempvar _s (tptr tschar))
                  (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
              (Econst_int (Int.repr 1) tint))
            (Ssequence
              (Scall None
                (Evar _parse (Tfunction ((tptr tschar) :: nil) tint
                               cc_default))
                ((Etempvar _s (tptr tschar)) :: nil))
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Etempvar _s (tptr tschar)) :: nil))))))
      Sskip))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition f_bad_releases_twice := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_s, (tptr tschar)) :: (_t'2, tint) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 10) tint) :: nil))
    (Sset _s (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _s (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar __setjmp (Tfunction
                           ((tptr (Tstruct ___jmp_buf_tag noattr)) :: nil)
                           tint cc_default))
          ((Evar _env (tarray (Tstruct ___jmp_buf_tag noattr) 1)) :: nil))
        (Sifthenelse (Ebinop Oeq (Etempvar _t'2 tint)
                       (Econst_int (Int.repr 0) tint) tint)
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _s (tptr tschar)) :: nil))
            (Scall None
              (Evar _check (Tfunction (tint :: nil) tvoid cc_default))
              ((Econst_int (Int.repr 0) tint) :: nil)))
          Sskip))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _s (tptr tschar)) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_bad_much_later := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_s, (tptr tschar)) :: (_again, tint) :: (_t'2, tint) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 10) tint) :: nil))
    (Sset _s (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _s (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar __setjmp (Tfunction
                           ((tptr (Tstruct ___jmp_buf_tag noattr)) :: nil)
                           tint cc_default))
          ((Evar _env (tarray (Tstruct ___jmp_buf_tag noattr) 1)) :: nil))
        (Sset _again (Etempvar _t'2 tint)))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _s (tptr tschar)) :: nil))
        (Ssequence
          (Sifthenelse (Eunop Onotbool (Etempvar _again tint) tint)
            (Scall None
              (Evar _check (Tfunction (tint :: nil) tvoid cc_default))
              ((Econst_int (Int.repr 0) tint) :: nil))
            Sskip)
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_bad_changed := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_s, (tptr tschar)) :: (_t'2, tint) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Sset _s (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar __setjmp (Tfunction
                         ((tptr (Tstruct ___jmp_buf_tag noattr)) :: nil) tint
                         cc_default))
        ((Evar _env (tarray (Tstruct ___jmp_buf_tag noattr) 1)) :: nil))
      (Sifthenelse (Ebinop Oeq (Etempvar _t'2 tint)
                     (Econst_int (Int.repr 0) tint) tint)
        (Ssequence
          (Ssequence
            (Scall (Some _t'1)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default))
              ((Econst_int (Int.repr 10) tint) :: nil))
            (Sset _s (Etempvar _t'1 (tptr tvoid))))
          (Ssequence
            (Sifthenelse (Eunop Onotbool (Etempvar _s (tptr tschar)) tint)
              (Sreturn (Some (Econst_int (Int.repr 1) tint)))
              Sskip)
            (Ssequence
              (Sassign
                (Ederef
                  (Ebinop Oadd (Etempvar _s (tptr tschar))
                    (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
                (Econst_int (Int.repr 1) tint))
              (Scall None
                (Evar _parse (Tfunction ((tptr tschar) :: nil) tint
                               cc_default))
                ((Etempvar _s (tptr tschar)) :: nil)))))
        Sskip))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _s (tptr tschar)) :: nil))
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
    (Scall (Some _t'1)
      (Evar _ok_expects_failures (Tfunction nil tint cc_default)) nil)
    (Sreturn (Some (Etempvar _t'1 tint))))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition composites : list composite_definition :=
(Composite __94 Struct (Member_plain ___val (tarray tulong 16) :: nil) noattr ::
 Composite ___jmp_buf_tag Struct
   (Member_plain ___jmpbuf (tarray tlong 8) ::
    Member_plain ___mask_was_saved tint ::
    Member_plain ___saved_mask (Tstruct __94 noattr) :: nil)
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
 (__setjmp,
   Gfun(External (EF_external "_setjmp"
                   (mksignature (AST.Xptr :: nil) AST.Xint cc_default))
     ((tptr (Tstruct ___jmp_buf_tag noattr)) :: nil) tint cc_default)) ::
 (_longjmp,
   Gfun(External (EF_external "longjmp"
                   (mksignature (AST.Xptr :: AST.Xint :: nil) AST.Xvoid
                     cc_default))
     ((tptr (Tstruct ___jmp_buf_tag noattr)) :: tint :: nil) tvoid
     cc_default)) ::
 (_malloc, Gfun(External EF_malloc (tulong :: nil) (tptr tvoid) cc_default)) ::
 (_free, Gfun(External EF_free ((tptr tvoid) :: nil) tvoid cc_default)) ::
 (_env, Gvar v_env) :: (_other, Gvar v_other) ::
 (_handler, Gvar v_handler) :: (_fail, Gfun(Internal f_fail)) ::
 (_check, Gfun(Internal f_check)) :: (_parse, Gfun(Internal f_parse)) ::
 (_ok_expects_failures, Gfun(Internal f_ok_expects_failures)) ::
 (_ok_releases_after, Gfun(Internal f_ok_releases_after)) ::
 (_ok_twice, Gfun(Internal f_ok_twice)) ::
 (_ok_in_branches, Gfun(Internal f_ok_in_branches)) ::
 (_ok_from_loops, Gfun(Internal f_ok_from_loops)) ::
 (_current, Gvar v_current) ::
 (_fail_current, Gfun(Internal f_fail_current)) ::
 (_ok_local_buffer, Gfun(Internal f_ok_local_buffer)) ::
 (_inner, Gfun(Internal f_inner)) ::
 (_ok_nested, Gfun(Internal f_ok_nested)) ::
 (_ok_volatile_variable, Gfun(Internal f_ok_volatile_variable)) ::
 (_allocates, Gfun(Internal f_allocates)) ::
 (_bad_leaks, Gfun(Internal f_bad_leaks)) ::
 (_bad_leaks_here, Gfun(Internal f_bad_leaks_here)) ::
 (_bad_releases_twice, Gfun(Internal f_bad_releases_twice)) ::
 (_bad_much_later, Gfun(Internal f_bad_much_later)) ::
 (_bad_changed, Gfun(Internal f_bad_changed)) ::
 (_main, Gfun(Internal f_main)) :: nil).

Definition public_idents : list ident :=
(_main :: _bad_changed :: _bad_much_later :: _bad_releases_twice ::
 _bad_leaks_here :: _bad_leaks :: _ok_volatile_variable :: _ok_nested ::
 _ok_local_buffer :: _ok_from_loops :: _ok_in_branches :: _ok_twice ::
 _ok_releases_after :: _ok_expects_failures :: _free :: _malloc ::
 _longjmp :: __setjmp :: ___builtin_debug :: ___builtin_write32_reversed ::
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


