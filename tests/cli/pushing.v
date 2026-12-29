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
  Definition source_file := "pushing.c".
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
Definition _b : ident := $"b".
Definition _bad_after_push : ident := $"bad_after_push".
Definition _bad_dangling : ident := $"bad_dangling".
Definition _bad_literal : ident := $"bad_literal".
Definition _bad_not_set : ident := $"bad_not_set".
Definition _bad_old_new : ident := $"bad_old_new".
Definition _bad_part : ident := $"bad_part".
Definition _bad_realloc : ident := $"bad_realloc".
Definition _bad_same_again : ident := $"bad_same_again".
Definition _bad_twice : ident := $"bad_twice".
Definition _bad_use_new : ident := $"bad_use_new".
Definition _buffer : ident := $"buffer".
Definition _c : ident := $"c".
Definition _cap : ident := $"cap".
Definition _data : ident := $"data".
Definition _fail : ident := $"fail".
Definition _free : ident := $"free".
Definition _i : ident := $"i".
Definition _leak_cleared : ident := $"leak_cleared".
Definition _leak_early : ident := $"leak_early".
Definition _leak_lazy : ident := $"leak_lazy".
Definition _leak_other : ident := $"leak_other".
Definition _leak_replaced : ident := $"leak_replaced".
Definition _len : ident := $"len".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _memcpy : ident := $"memcpy".
Definition _n : ident := $"n".
Definition _o : ident := $"o".
Definition _ok_append : ident := $"ok_append".
Definition _ok_early : ident := $"ok_early".
Definition _ok_free : ident := $"ok_free".
Definition _ok_free_new : ident := $"ok_free_new".
Definition _ok_goto : ident := $"ok_goto".
Definition _ok_init : ident := $"ok_init".
Definition _ok_init_with : ident := $"ok_init_with".
Definition _ok_late : ident := $"ok_late".
Definition _ok_lazy : ident := $"ok_lazy".
Definition _ok_loop : ident := $"ok_loop".
Definition _ok_push : ident := $"ok_push".
Definition _ok_push_copy : ident := $"ok_push_copy".
Definition _ok_through_new : ident := $"ok_through_new".
Definition _ok_use : ident := $"ok_use".
Definition _realloc : ident := $"realloc".
Definition _s : ident := $"s".
Definition _t : ident := $"t".
Definition _u : ident := $"u".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.
Definition _t'4 : ident := 131%positive.

Definition v___stringlit_1 := {|
  gvar_info := (tarray tschar 4);
  gvar_init := (Init_int8 (Int.repr 97) :: Init_int8 (Int.repr 98) ::
                Init_int8 (Int.repr 99) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition f_ok_init := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign
    (Efield
      (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
        (Tstruct _buffer noattr)) _data (tptr tschar))
    (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Sassign
      (Efield
        (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
          (Tstruct _buffer noattr)) _len tulong)
      (Econst_int (Int.repr 0) tint))
    (Sassign
      (Efield
        (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
          (Tstruct _buffer noattr)) _cap tulong)
      (Econst_int (Int.repr 0) tint))))
|}.

Definition f_ok_init_with := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: (_n, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Etempvar _n tulong) :: nil))
    (Sassign
      (Efield
        (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
          (Tstruct _buffer noattr)) _data (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool
                   (Efield
                     (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                       (Tstruct _buffer noattr)) _data (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
            (Tstruct _buffer noattr)) _len tulong)
        (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
              (Tstruct _buffer noattr)) _cap tulong) (Etempvar _n tulong))
        (Sreturn (Some (Econst_int (Int.repr 1) tint)))))))
|}.

Definition f_ok_free := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Efield
       (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
         (Tstruct _buffer noattr)) _data (tptr tschar)) :: nil))
  (Ssequence
    (Sassign
      (Efield
        (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
          (Tstruct _buffer noattr)) _data (tptr tschar))
      (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
            (Tstruct _buffer noattr)) _len tulong)
        (Econst_int (Int.repr 0) tint))
      (Sassign
        (Efield
          (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
            (Tstruct _buffer noattr)) _cap tulong)
        (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_ok_push := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: (_c, tschar) :: nil);
  fn_vars := nil;
  fn_temps := ((_cap, tulong) :: (_t, (tptr tschar)) :: (_t'3, tulong) ::
               (_t'2, (tptr tvoid)) :: (_t'1, tulong) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Oeq
                 (Efield
                   (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                     (Tstruct _buffer noattr)) _len tulong)
                 (Efield
                   (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                     (Tstruct _buffer noattr)) _cap tulong) tint)
    (Ssequence
      (Ssequence
        (Sifthenelse (Efield
                       (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                         (Tstruct _buffer noattr)) _cap tulong)
          (Sset _t'1
            (Ecast
              (Ebinop Omul (Econst_int (Int.repr 2) tint)
                (Efield
                  (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                    (Tstruct _buffer noattr)) _cap tulong) tulong) tulong))
          (Sset _t'1 (Ecast (Econst_int (Int.repr 8) tint) tulong)))
        (Sset _cap (Etempvar _t'1 tulong)))
      (Ssequence
        (Ssequence
          (Scall (Some _t'2)
            (Evar _realloc (Tfunction ((tptr tvoid) :: tulong :: nil)
                             (tptr tvoid) cc_default))
            ((Efield
               (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                 (Tstruct _buffer noattr)) _data (tptr tschar)) ::
             (Etempvar _cap tulong) :: nil))
          (Sset _t (Etempvar _t'2 (tptr tvoid))))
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
            (Sassign
              (Efield
                (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                  (Tstruct _buffer noattr)) _cap tulong)
              (Etempvar _cap tulong))))))
    Sskip)
  (Ssequence
    (Ssequence
      (Ssequence
        (Sset _t'3
          (Efield
            (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
              (Tstruct _buffer noattr)) _len tulong))
        (Sassign
          (Efield
            (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
              (Tstruct _buffer noattr)) _len tulong)
          (Ebinop Oadd (Etempvar _t'3 tulong) (Econst_int (Int.repr 1) tint)
            tulong)))
      (Sassign
        (Ederef
          (Ebinop Oadd
            (Efield
              (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                (Tstruct _buffer noattr)) _data (tptr tschar))
            (Etempvar _t'3 tulong) (tptr tschar)) tschar)
        (Etempvar _c tschar)))
    (Sreturn (Some (Econst_int (Int.repr 1) tint)))))
|}.

Definition f_ok_push_copy := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: (_c, tschar) :: nil);
  fn_vars := nil;
  fn_temps := ((_cap, tulong) :: (_t, (tptr tschar)) :: (_t'3, tulong) ::
               (_t'2, (tptr tvoid)) :: (_t'1, tulong) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Oeq
                 (Efield
                   (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                     (Tstruct _buffer noattr)) _len tulong)
                 (Efield
                   (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                     (Tstruct _buffer noattr)) _cap tulong) tint)
    (Ssequence
      (Ssequence
        (Sifthenelse (Efield
                       (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                         (Tstruct _buffer noattr)) _cap tulong)
          (Sset _t'1
            (Ecast
              (Ebinop Omul (Econst_int (Int.repr 2) tint)
                (Efield
                  (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                    (Tstruct _buffer noattr)) _cap tulong) tulong) tulong))
          (Sset _t'1 (Ecast (Econst_int (Int.repr 8) tint) tulong)))
        (Sset _cap (Etempvar _t'1 tulong)))
      (Ssequence
        (Ssequence
          (Scall (Some _t'2)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Etempvar _cap tulong) :: nil))
          (Sset _t (Etempvar _t'2 (tptr tvoid))))
        (Ssequence
          (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))
            Sskip)
          (Ssequence
            (Sifthenelse (Efield
                           (Ederef
                             (Etempvar _b (tptr (Tstruct _buffer noattr)))
                             (Tstruct _buffer noattr)) _len tulong)
              (Scall None
                (Evar _memcpy (Tfunction
                                ((tptr tvoid) :: (tptr tvoid) :: tulong ::
                                 nil) (tptr tvoid) cc_default))
                ((Etempvar _t (tptr tschar)) ::
                 (Efield
                   (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                     (Tstruct _buffer noattr)) _data (tptr tschar)) ::
                 (Efield
                   (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                     (Tstruct _buffer noattr)) _len tulong) :: nil))
              Sskip)
            (Ssequence
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Efield
                   (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                     (Tstruct _buffer noattr)) _data (tptr tschar)) :: nil))
              (Ssequence
                (Sassign
                  (Efield
                    (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                      (Tstruct _buffer noattr)) _data (tptr tschar))
                  (Etempvar _t (tptr tschar)))
                (Sassign
                  (Efield
                    (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                      (Tstruct _buffer noattr)) _cap tulong)
                  (Etempvar _cap tulong))))))))
    Sskip)
  (Ssequence
    (Ssequence
      (Ssequence
        (Sset _t'3
          (Efield
            (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
              (Tstruct _buffer noattr)) _len tulong))
        (Sassign
          (Efield
            (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
              (Tstruct _buffer noattr)) _len tulong)
          (Ebinop Oadd (Etempvar _t'3 tulong) (Econst_int (Int.repr 1) tint)
            tulong)))
      (Sassign
        (Ederef
          (Ebinop Oadd
            (Efield
              (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                (Tstruct _buffer noattr)) _data (tptr tschar))
            (Etempvar _t'3 tulong) (tptr tschar)) tschar)
        (Etempvar _c tschar)))
    (Sreturn (Some (Econst_int (Int.repr 1) tint)))))
|}.

Definition f_ok_append := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) ::
                (_s, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'2, tint) :: (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Swhile
    (Ederef (Etempvar _s (tptr tschar)) tschar)
    (Ssequence
      (Ssequence
        (Ssequence
          (Sset _t'1 (Etempvar _s (tptr tschar)))
          (Sset _s
            (Ebinop Oadd (Etempvar _t'1 (tptr tschar))
              (Econst_int (Int.repr 1) tint) (tptr tschar))))
        (Scall (Some _t'2)
          (Evar _ok_push (Tfunction
                           ((tptr (Tstruct _buffer noattr)) :: tschar :: nil)
                           tint cc_default))
          ((Etempvar _b (tptr (Tstruct _buffer noattr))) ::
           (Ederef (Etempvar _t'1 (tptr tschar)) tschar) :: nil)))
      (Sifthenelse (Eunop Onotbool (Etempvar _t'2 tint) tint)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))
        Sskip)))
  (Sreturn (Some (Econst_int (Int.repr 1) tint))))
|}.

Definition f_ok_loop := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_t'2, (tptr tvoid)) :: (_t'1, tint) ::
               nil);
  fn_body :=
(Ssequence
  (Sloop
    (Ssequence
      (Ssequence
        (Ssequence
          (Sset _t'1 (Etempvar _n tint))
          (Sset _n
            (Ebinop Osub (Etempvar _t'1 tint) (Econst_int (Int.repr 1) tint)
              tint)))
        (Sifthenelse (Etempvar _t'1 tint) Sskip Sbreak))
      (Ssequence
        (Ssequence
          (Scall (Some _t'2)
            (Evar _realloc (Tfunction ((tptr tvoid) :: tulong :: nil)
                             (tptr tvoid) cc_default))
            ((Efield
               (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                 (Tstruct _buffer noattr)) _data (tptr tschar)) ::
             (Econst_int (Int.repr 9) tint) :: nil))
          (Sset _t (Etempvar _t'2 (tptr tvoid))))
        (Ssequence
          (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))
            Sskip)
          (Sassign
            (Efield
              (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                (Tstruct _buffer noattr)) _data (tptr tschar))
            (Etempvar _t (tptr tschar))))))
    Sskip)
  (Sreturn (Some (Econst_int (Int.repr 1) tint))))
|}.

Definition f_ok_goto := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_u, (tptr tschar)) ::
               (_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _t (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sset _u (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
    (Ssequence
      (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
        (Sgoto _fail)
        Sskip)
      (Ssequence
        (Ssequence
          (Scall (Some _t'2)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 9) tint) :: nil))
          (Sset _u (Etempvar _t'2 (tptr tvoid))))
        (Ssequence
          (Sifthenelse (Eunop Onotbool (Etempvar _u (tptr tschar)) tint)
            (Sgoto _fail)
            Sskip)
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _t (tptr tschar)) :: nil))
            (Ssequence
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Efield
                   (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                     (Tstruct _buffer noattr)) _data (tptr tschar)) :: nil))
              (Ssequence
                (Sassign
                  (Efield
                    (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                      (Tstruct _buffer noattr)) _data (tptr tschar))
                  (Etempvar _u (tptr tschar)))
                (Ssequence
                  (Sreturn (Some (Econst_int (Int.repr 1) tint)))
                  (Ssequence
                    (Slabel _fail
                      (Scall None
                        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                      cc_default))
                        ((Etempvar _t (tptr tschar)) :: nil)))
                    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))))))
|}.

Definition f_ok_through_new := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _t (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield
           (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
             (Tstruct _buffer noattr)) _data (tptr tschar)) :: nil))
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
              (Tstruct _buffer noattr)) _data (tptr tschar))
          (Etempvar _t (tptr tschar)))
        (Ssequence
          (Sassign
            (Ederef
              (Ebinop Oadd (Etempvar _t (tptr tschar))
                (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
            (Econst_int (Int.repr 1) tint))
          (Sreturn (Some (Econst_int (Int.repr 1) tint))))))))
|}.

Definition f_ok_lazy := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Eunop Onotbool
                 (Efield
                   (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                     (Tstruct _buffer noattr)) _data (tptr tschar)) tint)
    (Ssequence
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 8) tint) :: nil))
        (Sassign
          (Efield
            (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
              (Tstruct _buffer noattr)) _data (tptr tschar))
          (Etempvar _t'1 (tptr tvoid))))
      (Sifthenelse (Eunop Onotbool
                     (Efield
                       (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                         (Tstruct _buffer noattr)) _data (tptr tschar)) tint)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))
        Sskip))
    Sskip)
  (Sreturn (Some (Econst_int (Int.repr 1) tint))))
|}.

Definition f_ok_early := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 3) tint)
                 tint)
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))
    Sskip)
  (Ssequence
    (Sifthenelse (Ebinop One
                   (Efield
                     (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                       (Tstruct _buffer noattr)) _data (tptr tschar))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 8) tint) :: nil))
        (Sassign
          (Efield
            (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
              (Tstruct _buffer noattr)) _data (tptr tschar))
          (Etempvar _t'1 (tptr tvoid))))
      (Sreturn (Some (Econst_int (Int.repr 1) tint))))))
|}.

Definition f_ok_free_new := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _t (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield
           (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
             (Tstruct _buffer noattr)) _data (tptr tschar)) :: nil))
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
              (Tstruct _buffer noattr)) _data (tptr tschar))
          (Etempvar _t (tptr tschar)))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _t (tptr tschar)) :: nil))
          (Ssequence
            (Sassign
              (Efield
                (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                  (Tstruct _buffer noattr)) _data (tptr tschar))
              (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
            (Sreturn (Some (Econst_int (Int.repr 1) tint)))))))))
|}.

Definition f_ok_use := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := ((_i, tint) :: (_t'4, tint) :: (_t'3, tint) :: (_t'2, tint) ::
               (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _ok_init (Tfunction ((tptr (Tstruct _buffer noattr)) :: nil) tvoid
                     cc_default))
    ((Eaddrof (Evar _b (Tstruct _buffer noattr))
       (tptr (Tstruct _buffer noattr))) :: nil))
  (Ssequence
    (Ssequence
      (Sset _i (Econst_int (Int.repr 0) tint))
      (Sloop
        (Ssequence
          (Sifthenelse (Ebinop Olt (Etempvar _i tint) (Etempvar _n tint)
                         tint)
            Sskip
            Sbreak)
          (Ssequence
            (Scall (Some _t'1)
              (Evar _ok_push (Tfunction
                               ((tptr (Tstruct _buffer noattr)) :: tschar ::
                                nil) tint cc_default))
              ((Eaddrof (Evar _b (Tstruct _buffer noattr))
                 (tptr (Tstruct _buffer noattr))) ::
               (Econst_int (Int.repr 120) tint) :: nil))
            (Sifthenelse (Eunop Onotbool (Etempvar _t'1 tint) tint)
              (Ssequence
                (Scall None
                  (Evar _ok_free (Tfunction
                                   ((tptr (Tstruct _buffer noattr)) :: nil)
                                   tvoid cc_default))
                  ((Eaddrof (Evar _b (Tstruct _buffer noattr))
                     (tptr (Tstruct _buffer noattr))) :: nil))
                (Sreturn (Some (Econst_int (Int.repr 1) tint))))
              Sskip)))
        (Sset _i
          (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
            tint))))
    (Ssequence
      (Ssequence
        (Ssequence
          (Scall (Some _t'2)
            (Evar _ok_append (Tfunction
                               ((tptr (Tstruct _buffer noattr)) ::
                                (tptr tschar) :: nil) tint cc_default))
            ((Eaddrof (Evar _b (Tstruct _buffer noattr))
               (tptr (Tstruct _buffer noattr))) ::
             (Evar ___stringlit_1 (tarray tschar 4)) :: nil))
          (Sifthenelse (Eunop Onotbool (Etempvar _t'2 tint) tint)
            (Sset _t'3 (Econst_int (Int.repr 1) tint))
            (Ssequence
              (Scall (Some _t'4)
                (Evar _ok_push_copy (Tfunction
                                      ((tptr (Tstruct _buffer noattr)) ::
                                       tschar :: nil) tint cc_default))
                ((Eaddrof (Evar _b (Tstruct _buffer noattr))
                   (tptr (Tstruct _buffer noattr))) ::
                 (Econst_int (Int.repr 121) tint) :: nil))
              (Sset _t'3
                (Ecast (Eunop Onotbool (Etempvar _t'4 tint) tint) tbool)))))
        (Sifthenelse (Etempvar _t'3 tint)
          (Ssequence
            (Scall None
              (Evar _ok_free (Tfunction
                               ((tptr (Tstruct _buffer noattr)) :: nil) tvoid
                               cc_default))
              ((Eaddrof (Evar _b (Tstruct _buffer noattr))
                 (tptr (Tstruct _buffer noattr))) :: nil))
            (Sreturn (Some (Econst_int (Int.repr 1) tint))))
          Sskip))
      (Ssequence
        (Scall None
          (Evar _ok_free (Tfunction ((tptr (Tstruct _buffer noattr)) :: nil)
                           tvoid cc_default))
          ((Eaddrof (Evar _b (Tstruct _buffer noattr))
             (tptr (Tstruct _buffer noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_bad_use_new := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _t (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield
           (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
             (Tstruct _buffer noattr)) _data (tptr tschar)) :: nil))
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
              (Tstruct _buffer noattr)) _data (tptr tschar))
          (Etempvar _t (tptr tschar)))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield
               (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                 (Tstruct _buffer noattr)) _data (tptr tschar)) :: nil))
          (Ssequence
            (Sassign
              (Ederef
                (Ebinop Oadd (Etempvar _t (tptr tschar))
                  (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
              (Econst_int (Int.repr 1) tint))
            (Ssequence
              (Sassign
                (Efield
                  (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                    (Tstruct _buffer noattr)) _data (tptr tschar))
                (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
              (Sreturn (Some (Econst_int (Int.repr 1) tint))))))))))
|}.

Definition f_bad_dangling := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _t (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield
           (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
             (Tstruct _buffer noattr)) _data (tptr tschar)) :: nil))
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
              (Tstruct _buffer noattr)) _data (tptr tschar))
          (Etempvar _t (tptr tschar)))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _t (tptr tschar)) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 1) tint))))))))
|}.

Definition f_bad_not_set := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _t (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield
           (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
             (Tstruct _buffer noattr)) _data (tptr tschar)) :: nil))
      (Ssequence
        (Sifthenelse (Efield
                       (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                         (Tstruct _buffer noattr)) _len tulong)
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _t (tptr tschar)) :: nil))
            (Sreturn (Some (Econst_int (Int.repr 0) tint))))
          Sskip)
        (Ssequence
          (Sassign
            (Efield
              (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                (Tstruct _buffer noattr)) _data (tptr tschar))
            (Etempvar _t (tptr tschar)))
          (Sreturn (Some (Econst_int (Int.repr 1) tint))))))))
|}.

Definition f_bad_twice := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _t (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield
           (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
             (Tstruct _buffer noattr)) _data (tptr tschar)) :: nil))
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
              (Tstruct _buffer noattr)) _data (tptr tschar))
          (Etempvar _t (tptr tschar)))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _t (tptr tschar)) :: nil))
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Efield
                 (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                   (Tstruct _buffer noattr)) _data (tptr tschar)) :: nil))
            (Ssequence
              (Sassign
                (Efield
                  (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                    (Tstruct _buffer noattr)) _data (tptr tschar))
                (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
              (Sreturn (Some (Econst_int (Int.repr 1) tint))))))))))
|}.

Definition f_bad_old_new := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_o, (tptr tschar)) ::
               (_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _t (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield
           (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
             (Tstruct _buffer noattr)) _data (tptr tschar)) :: nil))
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
              (Tstruct _buffer noattr)) _data (tptr tschar))
          (Etempvar _t (tptr tschar)))
        (Ssequence
          (Sset _o (Etempvar _t (tptr tschar)))
          (Ssequence
            (Ssequence
              (Scall (Some _t'2)
                (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                                cc_default))
                ((Econst_int (Int.repr 9) tint) :: nil))
              (Sset _t (Etempvar _t'2 (tptr tvoid))))
            (Ssequence
              (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
                (Sreturn (Some (Econst_int (Int.repr 0) tint)))
                Sskip)
              (Ssequence
                (Scall None
                  (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                cc_default))
                  ((Efield
                     (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                       (Tstruct _buffer noattr)) _data (tptr tschar)) :: nil))
                (Ssequence
                  (Sassign
                    (Efield
                      (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                        (Tstruct _buffer noattr)) _data (tptr tschar))
                    (Etempvar _t (tptr tschar)))
                  (Ssequence
                    (Sassign
                      (Ederef
                        (Ebinop Oadd (Etempvar _o (tptr tschar))
                          (Econst_int (Int.repr 0) tint) (tptr tschar))
                        tschar) (Econst_int (Int.repr 1) tint))
                    (Sreturn (Some (Econst_int (Int.repr 1) tint)))))))))))))
|}.

Definition f_bad_after_push := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_t'2, tint) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _t (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield
           (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
             (Tstruct _buffer noattr)) _data (tptr tschar)) :: nil))
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
              (Tstruct _buffer noattr)) _data (tptr tschar))
          (Etempvar _t (tptr tschar)))
        (Ssequence
          (Ssequence
            (Scall (Some _t'2)
              (Evar _ok_push (Tfunction
                               ((tptr (Tstruct _buffer noattr)) :: tschar ::
                                nil) tint cc_default))
              ((Etempvar _b (tptr (Tstruct _buffer noattr))) ::
               (Econst_int (Int.repr 120) tint) :: nil))
            (Sifthenelse (Eunop Onotbool (Etempvar _t'2 tint) tint)
              (Sreturn (Some (Econst_int (Int.repr 0) tint)))
              Sskip))
          (Ssequence
            (Sassign
              (Ederef
                (Ebinop Oadd (Etempvar _t (tptr tschar))
                  (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
              (Econst_int (Int.repr 1) tint))
            (Sreturn (Some (Econst_int (Int.repr 1) tint)))))))))
|}.

Definition f_bad_same_again := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_t'2, tint) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _t (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Sloop
        (Ssequence
          (Ssequence
            (Ssequence
              (Sset _t'2 (Etempvar _n tint))
              (Sset _n
                (Ebinop Osub (Etempvar _t'2 tint)
                  (Econst_int (Int.repr 1) tint) tint)))
            (Sifthenelse (Etempvar _t'2 tint) Sskip Sbreak))
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Efield
                 (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                   (Tstruct _buffer noattr)) _data (tptr tschar)) :: nil))
            (Sassign
              (Efield
                (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                  (Tstruct _buffer noattr)) _data (tptr tschar))
              (Etempvar _t (tptr tschar)))))
        Sskip)
      (Sreturn (Some (Econst_int (Int.repr 1) tint))))))
|}.

Definition f_bad_part := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _t (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield
           (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
             (Tstruct _buffer noattr)) _data (tptr tschar)) :: nil))
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
              (Tstruct _buffer noattr)) _data (tptr tschar))
          (Ebinop Oadd (Etempvar _t (tptr tschar))
            (Econst_int (Int.repr 1) tint) (tptr tschar)))
        (Sreturn (Some (Econst_int (Int.repr 1) tint)))))))
|}.

Definition f_bad_literal := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Efield
       (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
         (Tstruct _buffer noattr)) _data (tptr tschar)) :: nil))
  (Ssequence
    (Sassign
      (Efield
        (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
          (Tstruct _buffer noattr)) _data (tptr tschar))
      (Evar ___stringlit_1 (tarray tschar 4)))
    (Sreturn (Some (Econst_int (Int.repr 1) tint)))))
|}.

Definition f_bad_realloc := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _realloc (Tfunction ((tptr tvoid) :: tulong :: nil) (tptr tvoid)
                       cc_default))
      ((Efield
         (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
           (Tstruct _buffer noattr)) _data (tptr tschar)) ::
       (Econst_int (Int.repr 100) tint) :: nil))
    (Sassign
      (Efield
        (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
          (Tstruct _buffer noattr)) _data (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Sreturn (Some (Ebinop One
                   (Efield
                     (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                       (Tstruct _buffer noattr)) _data (tptr tschar))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint))))
|}.

Definition f_leak_other := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _t (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield
           (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
             (Tstruct _buffer noattr)) _data (tptr tschar)) :: nil))
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
              (Tstruct _buffer noattr)) _data (tptr tschar))
          (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
        (Sreturn (Some (Econst_int (Int.repr 1) tint)))))))
|}.

Definition f_leak_early := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _t (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Sifthenelse (Etempvar _n tint)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))
        Sskip)
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield
             (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
               (Tstruct _buffer noattr)) _data (tptr tschar)) :: nil))
        (Ssequence
          (Sassign
            (Efield
              (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                (Tstruct _buffer noattr)) _data (tptr tschar))
            (Etempvar _t (tptr tschar)))
          (Sreturn (Some (Econst_int (Int.repr 1) tint))))))))
|}.

Definition f_leak_replaced := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sassign
      (Efield
        (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
          (Tstruct _buffer noattr)) _data (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool
                   (Efield
                     (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                       (Tstruct _buffer noattr)) _data (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 9) tint) :: nil))
        (Sassign
          (Efield
            (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
              (Tstruct _buffer noattr)) _data (tptr tschar))
          (Etempvar _t'2 (tptr tvoid))))
      (Sreturn (Some (Econst_int (Int.repr 1) tint))))))
|}.

Definition f_leak_cleared := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Efield
       (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
         (Tstruct _buffer noattr)) _data (tptr tschar)) :: nil))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 8) tint) :: nil))
      (Sassign
        (Efield
          (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
            (Tstruct _buffer noattr)) _data (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_leak_lazy := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Eunop Onotbool
                 (Efield
                   (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                     (Tstruct _buffer noattr)) _data (tptr tschar)) tint)
    (Ssequence
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 8) tint) :: nil))
        (Sassign
          (Efield
            (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
              (Tstruct _buffer noattr)) _data (tptr tschar))
          (Etempvar _t'1 (tptr tvoid))))
      (Ssequence
        (Scall (Some _t'2)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 9) tint) :: nil))
        (Sassign
          (Efield
            (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
              (Tstruct _buffer noattr)) _data (tptr tschar))
          (Etempvar _t'2 (tptr tvoid)))))
    Sskip)
  (Sreturn (Some (Econst_int (Int.repr 1) tint))))
|}.

Definition f_ok_late := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign
    (Efield
      (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
        (Tstruct _buffer noattr)) _len tulong)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Eunop Onotbool
                   (Efield
                     (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                       (Tstruct _buffer noattr)) _data (tptr tschar)) tint)
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 8) tint) :: nil))
        (Sassign
          (Efield
            (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
              (Tstruct _buffer noattr)) _data (tptr tschar))
          (Etempvar _t'1 (tptr tvoid))))
      Sskip)
    (Sreturn (Some (Econst_int (Int.repr 1) tint)))))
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
 (_memcpy,
   Gfun(External (EF_external "memcpy"
                   (mksignature (AST.Xptr :: AST.Xptr :: AST.Xlong :: nil)
                     AST.Xptr cc_default))
     ((tptr tvoid) :: (tptr tvoid) :: tulong :: nil) (tptr tvoid)
     cc_default)) :: (_ok_init, Gfun(Internal f_ok_init)) ::
 (_ok_init_with, Gfun(Internal f_ok_init_with)) ::
 (_ok_free, Gfun(Internal f_ok_free)) ::
 (_ok_push, Gfun(Internal f_ok_push)) ::
 (_ok_push_copy, Gfun(Internal f_ok_push_copy)) ::
 (_ok_append, Gfun(Internal f_ok_append)) ::
 (_ok_loop, Gfun(Internal f_ok_loop)) ::
 (_ok_goto, Gfun(Internal f_ok_goto)) ::
 (_ok_through_new, Gfun(Internal f_ok_through_new)) ::
 (_ok_lazy, Gfun(Internal f_ok_lazy)) ::
 (_ok_early, Gfun(Internal f_ok_early)) ::
 (_ok_free_new, Gfun(Internal f_ok_free_new)) ::
 (_ok_use, Gfun(Internal f_ok_use)) ::
 (_bad_use_new, Gfun(Internal f_bad_use_new)) ::
 (_bad_dangling, Gfun(Internal f_bad_dangling)) ::
 (_bad_not_set, Gfun(Internal f_bad_not_set)) ::
 (_bad_twice, Gfun(Internal f_bad_twice)) ::
 (_bad_old_new, Gfun(Internal f_bad_old_new)) ::
 (_bad_after_push, Gfun(Internal f_bad_after_push)) ::
 (_bad_same_again, Gfun(Internal f_bad_same_again)) ::
 (_bad_part, Gfun(Internal f_bad_part)) ::
 (_bad_literal, Gfun(Internal f_bad_literal)) ::
 (_bad_realloc, Gfun(Internal f_bad_realloc)) ::
 (_leak_other, Gfun(Internal f_leak_other)) ::
 (_leak_early, Gfun(Internal f_leak_early)) ::
 (_leak_replaced, Gfun(Internal f_leak_replaced)) ::
 (_leak_cleared, Gfun(Internal f_leak_cleared)) ::
 (_leak_lazy, Gfun(Internal f_leak_lazy)) ::
 (_ok_late, Gfun(Internal f_ok_late)) :: nil).

Definition public_idents : list ident :=
(_ok_late :: _leak_lazy :: _leak_cleared :: _leak_replaced :: _leak_early ::
 _leak_other :: _bad_realloc :: _bad_literal :: _bad_part ::
 _bad_same_again :: _bad_after_push :: _bad_old_new :: _bad_twice ::
 _bad_not_set :: _bad_dangling :: _bad_use_new :: _ok_use :: _ok_free_new ::
 _ok_early :: _ok_lazy :: _ok_through_new :: _ok_goto :: _ok_loop ::
 _ok_append :: _ok_push_copy :: _ok_push :: _ok_free :: _ok_init_with ::
 _ok_init :: _memcpy :: _free :: _realloc :: _malloc :: ___builtin_debug ::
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


