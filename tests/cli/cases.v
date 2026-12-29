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
  Definition source_file := "cases.c".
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
Definition ___stringlit_10 : ident := $"__stringlit_10".
Definition ___stringlit_11 : ident := $"__stringlit_11".
Definition ___stringlit_12 : ident := $"__stringlit_12".
Definition ___stringlit_13 : ident := $"__stringlit_13".
Definition ___stringlit_14 : ident := $"__stringlit_14".
Definition ___stringlit_15 : ident := $"__stringlit_15".
Definition ___stringlit_16 : ident := $"__stringlit_16".
Definition ___stringlit_17 : ident := $"__stringlit_17".
Definition ___stringlit_18 : ident := $"__stringlit_18".
Definition ___stringlit_19 : ident := $"__stringlit_19".
Definition ___stringlit_2 : ident := $"__stringlit_2".
Definition ___stringlit_20 : ident := $"__stringlit_20".
Definition ___stringlit_21 : ident := $"__stringlit_21".
Definition ___stringlit_22 : ident := $"__stringlit_22".
Definition ___stringlit_3 : ident := $"__stringlit_3".
Definition ___stringlit_4 : ident := $"__stringlit_4".
Definition ___stringlit_5 : ident := $"__stringlit_5".
Definition ___stringlit_6 : ident := $"__stringlit_6".
Definition ___stringlit_7 : ident := $"__stringlit_7".
Definition ___stringlit_8 : ident := $"__stringlit_8".
Definition ___stringlit_9 : ident := $"__stringlit_9".
Definition _after_if : ident := $"after_if".
Definition _bad_changed : ident := $"bad_changed".
Definition _bad_forgotten : ident := $"bad_forgotten".
Definition _bad_goes_on : ident := $"bad_goes_on".
Definition _bad_leak : ident := $"bad_leak".
Definition _bad_many : ident := $"bad_many".
Definition _bad_other : ident := $"bad_other".
Definition _bad_read : ident := $"bad_read".
Definition _bad_twice : ident := $"bad_twice".
Definition _c : ident := $"c".
Definition _early : ident := $"early".
Definition _field : ident := $"field".
Definition _free : ident := $"free".
Definition _goes_on : ident := $"goes_on".
Definition _i : ident := $"i".
Definition _in_loop : ident := $"in_loop".
Definition _inside : ident := $"inside".
Definition _j : ident := $"j".
Definition _job : ident := $"job".
Definition _kind : ident := $"kind".
Definition _letter : ident := $"letter".
Definition _loop_inside : ident := $"loop_inside".
Definition _m : ident := $"m".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _many : ident := $"many".
Definition _mode : ident := $"mode".
Definition _n : ident := $"n".
Definition _name : ident := $"name".
Definition _negative : ident := $"negative".
Definition _nested : ident := $"nested".
Definition _owned : ident := $"owned".
Definition _p : ident := $"p".
Definition _q : ident := $"q".
Definition _range : ident := $"range".
Definition _remembered : ident := $"remembered".
Definition _result : ident := $"result".
Definition _size : ident := $"size".
Definition _state : ident := $"state".
Definition _then_if : ident := $"then_if".
Definition _twice : ident := $"twice".
Definition _use : ident := $"use".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.

Definition v___stringlit_7 := {|
  gvar_info := (tarray tschar 5);
  gvar_init := (Init_int8 (Int.repr 102) :: Init_int8 (Int.repr 105) ::
                Init_int8 (Int.repr 118) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_14 := {|
  gvar_info := (tarray tschar 2);
  gvar_init := (Init_int8 (Int.repr 56) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_19 := {|
  gvar_info := (tarray tschar 2);
  gvar_init := (Init_int8 (Int.repr 51) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_6 := {|
  gvar_info := (tarray tschar 4);
  gvar_init := (Init_int8 (Int.repr 115) :: Init_int8 (Int.repr 105) ::
                Init_int8 (Int.repr 120) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_13 := {|
  gvar_info := (tarray tschar 2);
  gvar_init := (Init_int8 (Int.repr 57) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_1 := {|
  gvar_info := (tarray tschar 6);
  gvar_init := (Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 116) ::
                Init_int8 (Int.repr 104) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 114) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_9 := {|
  gvar_info := (tarray tschar 2);
  gvar_init := (Init_int8 (Int.repr 98) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_2 := {|
  gvar_info := (tarray tschar 4);
  gvar_init := (Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 110) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_17 := {|
  gvar_info := (tarray tschar 2);
  gvar_init := (Init_int8 (Int.repr 53) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_8 := {|
  gvar_info := (tarray tschar 5);
  gvar_init := (Init_int8 (Int.repr 114) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 97) :: Init_int8 (Int.repr 100) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_10 := {|
  gvar_info := (tarray tschar 5);
  gvar_init := (Init_int8 (Int.repr 109) :: Init_int8 (Int.repr 97) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 121) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_16 := {|
  gvar_info := (tarray tschar 2);
  gvar_init := (Init_int8 (Int.repr 54) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_18 := {|
  gvar_info := (tarray tschar 2);
  gvar_init := (Init_int8 (Int.repr 52) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_5 := {|
  gvar_info := (tarray tschar 4);
  gvar_init := (Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 119) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_3 := {|
  gvar_info := (tarray tschar 8);
  gvar_init := (Init_int8 (Int.repr 98) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 119) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_21 := {|
  gvar_info := (tarray tschar 2);
  gvar_init := (Init_int8 (Int.repr 49) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_22 := {|
  gvar_info := (tarray tschar 2);
  gvar_init := (Init_int8 (Int.repr 48) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_20 := {|
  gvar_info := (tarray tschar 2);
  gvar_init := (Init_int8 (Int.repr 50) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_11 := {|
  gvar_info := (tarray tschar 6);
  gvar_init := (Init_int8 (Int.repr 119) :: Init_int8 (Int.repr 114) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 110) ::
                Init_int8 (Int.repr 103) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_4 := {|
  gvar_info := (tarray tschar 5);
  gvar_init := (Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 111) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_12 := {|
  gvar_info := (tarray tschar 3);
  gvar_init := (Init_int8 (Int.repr 49) :: Init_int8 (Int.repr 48) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_15 := {|
  gvar_info := (tarray tschar 2);
  gvar_init := (Init_int8 (Int.repr 55) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition f_then_if := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_state, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sswitch (Etempvar _state tint)
    (LScons (Some 1)
      (Ssequence
        (Scall None
          (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
          ((Evar ___stringlit_2 (tarray tschar 4)) :: nil))
        Sbreak)
      (LScons (Some 2)
        (Ssequence
          (Ssequence
            (Scall (Some _t'1)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default))
              ((Econst_int (Int.repr 10) tint) :: nil))
            (Sset _p (Etempvar _t'1 (tptr tvoid))))
          Sbreak)
        (LScons None
          (Scall None
            (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
            ((Evar ___stringlit_1 (tarray tschar 6)) :: nil))
          LSnil))))
  (Sifthenelse (Ebinop Oeq (Etempvar _state tint)
                 (Econst_int (Int.repr 2) tint) tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_twice := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_state, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'2, (tptr tvoid)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sswitch (Etempvar _state tint)
    (LScons (Some 1)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 10) tint) :: nil))
          (Sset _p (Etempvar _t'1 (tptr tvoid))))
        Sbreak)
      (LScons (Some 2)
        (Ssequence
          (Ssequence
            (Scall (Some _t'2)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default))
              ((Econst_int (Int.repr 20) tint) :: nil))
            (Sset _p (Etempvar _t'2 (tptr tvoid))))
          Sbreak)
        (LScons None (Sreturn None) LSnil))))
  (Ssequence
    (Scall None
      (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
      ((Evar ___stringlit_3 (tarray tschar 8)) :: nil))
    (Sswitch (Etempvar _state tint)
      (LScons (Some 1)
        (Ssequence
          (Scall None
            (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
            ((Evar ___stringlit_2 (tarray tschar 4)) :: nil))
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _p (tptr tschar)) :: nil))
            Sbreak))
        (LScons (Some 2)
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _p (tptr tschar)) :: nil))
            Sbreak)
          LSnil)))))
|}.

Definition f_inside := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_state, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 10) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Sswitch (Etempvar _state tint)
    (LScons (Some 1)
      (Ssequence
        (Scall None
          (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
          ((Evar ___stringlit_2 (tarray tschar 4)) :: nil))
        (Ssequence
          (Sifthenelse (Ebinop Oeq (Etempvar _state tint)
                         (Econst_int (Int.repr 1) tint) tint)
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _p (tptr tschar)) :: nil))
            Sskip)
          Sbreak))
      (LScons None
        (Sifthenelse (Ebinop One (Etempvar _state tint)
                       (Econst_int (Int.repr 1) tint) tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _p (tptr tschar)) :: nil))
          Sskip)
        LSnil))))
|}.

Definition f_remembered := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_kind, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_owned, tint) ::
               (_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _p (Evar ___stringlit_4 (tarray tschar 5)))
  (Ssequence
    (Sset _owned (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sswitch (Etempvar _kind tint)
        (LScons (Some 0)
          Sbreak
          (LScons (Some 1)
            (Ssequence
              (Ssequence
                (Scall (Some _t'1)
                  (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                                  cc_default))
                  ((Econst_int (Int.repr 10) tint) :: nil))
                (Sset _p (Etempvar _t'1 (tptr tvoid))))
              (Ssequence (Sset _owned (Econst_int (Int.repr 1) tint)) Sbreak))
            (LScons (Some 2)
              (Ssequence
                (Sset _p (Evar ___stringlit_5 (tarray tschar 4)))
                Sbreak)
              (LScons None
                (Ssequence
                  (Ssequence
                    (Scall (Some _t'2)
                      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                                      cc_default))
                      ((Econst_int (Int.repr 20) tint) :: nil))
                    (Sset _p (Etempvar _t'2 (tptr tvoid))))
                  (Ssequence
                    (Sset _owned (Econst_int (Int.repr 1) tint))
                    Sbreak))
                LSnil)))))
      (Ssequence
        (Scall None
          (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))
        (Sifthenelse (Etempvar _owned tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _p (tptr tschar)) :: nil))
          Sskip)))))
|}.

Definition f_goes_on := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_q, (tptr tschar)) :: (_t'3, tint) ::
               (_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _p (Ecast (Econst_int (Int.repr 0) tint) (tptr tschar)))
  (Ssequence
    (Sset _q (Ecast (Econst_int (Int.repr 0) tint) (tptr tschar)))
    (Ssequence
      (Sswitch (Etempvar _n tint)
        (LScons (Some 1)
          (Ssequence
            (Scall (Some _t'1)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default))
              ((Econst_int (Int.repr 10) tint) :: nil))
            (Sset _p (Etempvar _t'1 (tptr tvoid))))
          (LScons (Some 2)
            (Ssequence
              (Ssequence
                (Scall (Some _t'2)
                  (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                                  cc_default))
                  ((Econst_int (Int.repr 10) tint) :: nil))
                (Sset _q (Etempvar _t'2 (tptr tvoid))))
              Sbreak)
            (LScons None Sbreak LSnil))))
      (Ssequence
        (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                       (Econst_int (Int.repr 1) tint) tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _p (tptr tschar)) :: nil))
          Sskip)
        (Ssequence
          (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                         (Econst_int (Int.repr 1) tint) tint)
            (Sset _t'3 (Econst_int (Int.repr 1) tint))
            (Sset _t'3
              (Ecast
                (Ebinop Oeq (Etempvar _n tint) (Econst_int (Int.repr 2) tint)
                  tint) tbool)))
          (Sifthenelse (Etempvar _t'3 tint)
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _q (tptr tschar)) :: nil))
            Sskip))))))
|}.

Definition f_early := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: (_m, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'2, tint) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Sswitch (Etempvar _n tint)
    (LScons (Some 5)
      (Ssequence
        (Sifthenelse (Ebinop Oeq (Etempvar _m tint)
                       (Econst_int (Int.repr 0) tint) tint)
          Sbreak
          Sskip)
        (Ssequence
          (Ssequence
            (Scall (Some _t'1)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default))
              ((Econst_int (Int.repr 10) tint) :: nil))
            (Sset _p (Etempvar _t'1 (tptr tvoid))))
          (Ssequence
            (Scall None
              (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
              ((Evar ___stringlit_7 (tarray tschar 5)) :: nil))
            Sbreak)))
      (LScons (Some 6)
        (Scall None
          (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
          ((Evar ___stringlit_6 (tarray tschar 4)) :: nil))
        LSnil)))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                   (Econst_int (Int.repr 5) tint) tint)
      (Sset _t'2
        (Ecast
          (Ebinop One (Etempvar _m tint) (Econst_int (Int.repr 0) tint) tint)
          tbool))
      (Sset _t'2 (Econst_int (Int.repr 0) tint)))
    (Sifthenelse (Etempvar _t'2 tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_mode := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_m, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sswitch (Etempvar _m tint)
    (LScons (Some 0)
      (Sreturn None)
      (LScons (Some 1)
        (Ssequence
          (Scall None
            (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
            ((Evar ___stringlit_8 (tarray tschar 5)) :: nil))
          Sbreak)
        (LScons (Some 2)
          (Ssequence
            (Ssequence
              (Scall (Some _t'1)
                (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                                cc_default))
                ((Econst_int (Int.repr 10) tint) :: nil))
              (Sset _p (Etempvar _t'1 (tptr tvoid))))
            Sbreak)
          LSnil))))
  (Sifthenelse (Ebinop Oeq (Etempvar _m tint) (Econst_int (Int.repr 2) tint)
                 tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_field := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_j, (tptr (Tstruct _job noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sswitch (Efield
             (Ederef (Etempvar _j (tptr (Tstruct _job noattr)))
               (Tstruct _job noattr)) _state tint)
    (LScons (Some 0)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 10) tint) :: nil))
          (Sset _p (Etempvar _t'1 (tptr tvoid))))
        Sbreak)
      (LScons (Some 1)
        (Ssequence (Sset _p (Evar ___stringlit_2 (tarray tschar 4))) Sbreak)
        (LScons None (Sreturn None) LSnil))))
  (Sifthenelse (Ebinop Oeq
                 (Efield
                   (Ederef (Etempvar _j (tptr (Tstruct _job noattr)))
                     (Tstruct _job noattr)) _state tint)
                 (Econst_int (Int.repr 0) tint) tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_letter := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_c, tschar) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sswitch (Etempvar _c tschar)
    (LScons (Some 97)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 10) tint) :: nil))
          (Sset _p (Etempvar _t'1 (tptr tvoid))))
        Sbreak)
      (LScons (Some 98)
        (Ssequence
          (Scall None
            (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
            ((Evar ___stringlit_9 (tarray tschar 2)) :: nil))
          Sbreak)
        (LScons None Sbreak LSnil))))
  (Sifthenelse (Ebinop Oeq (Etempvar _c tschar)
                 (Econst_int (Int.repr 97) tint) tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_size := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sswitch (Etempvar _n tulong)
    (LScons (Some 0)
      (Sreturn None)
      (LScons (Some 1)
        (Ssequence
          (Ssequence
            (Scall (Some _t'1)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default))
              ((Econst_int (Int.repr 10) tint) :: nil))
            (Sset _p (Etempvar _t'1 (tptr tvoid))))
          Sbreak)
        (LScons None
          (Scall None
            (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
            ((Evar ___stringlit_10 (tarray tschar 5)) :: nil))
          LSnil))))
  (Sifthenelse (Ebinop Oeq (Etempvar _n tulong)
                 (Econst_int (Int.repr 1) tint) tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_negative := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_result, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sswitch (Etempvar _result tint)
    (LScons (Some 4294967295)
      (Ssequence
        (Scall None
          (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
          ((Evar ___stringlit_11 (tarray tschar 6)) :: nil))
        Sbreak)
      (LScons (Some 0)
        (Ssequence
          (Ssequence
            (Scall (Some _t'1)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default))
              ((Econst_int (Int.repr 10) tint) :: nil))
            (Sset _p (Etempvar _t'1 (tptr tvoid))))
          Sbreak)
        LSnil)))
  (Sifthenelse (Ebinop Oeq (Etempvar _result tint)
                 (Econst_int (Int.repr 0) tint) tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_range := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'2, tint) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Sswitch (Etempvar _n tint)
    (LScons (Some 1)
      Sskip
      (LScons (Some 2)
        (Ssequence
          (Ssequence
            (Scall (Some _t'1)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default))
              ((Econst_int (Int.repr 10) tint) :: nil))
            (Sset _p (Etempvar _t'1 (tptr tvoid))))
          Sbreak)
        (LScons None
          (Scall None
            (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
            ((Evar ___stringlit_1 (tarray tschar 6)) :: nil))
          LSnil))))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 0) tint) tint)
      (Sset _t'2
        (Ecast
          (Ebinop Olt (Etempvar _n tint) (Econst_int (Int.repr 3) tint) tint)
          tbool))
      (Sset _t'2 (Econst_int (Int.repr 0) tint)))
    (Sifthenelse (Etempvar _t'2 tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_after_if := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Oeq (Etempvar _n tint) (Econst_int (Int.repr 3) tint)
                 tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Sswitch (Etempvar _n tint)
    (LScons (Some 2)
      (Ssequence
        (Scall None
          (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
          ((Evar ___stringlit_5 (tarray tschar 4)) :: nil))
        Sbreak)
      (LScons (Some 3)
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _p (tptr tschar)) :: nil))
          Sbreak)
        (LScons None
          (Scall None
            (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
            ((Evar ___stringlit_1 (tarray tschar 6)) :: nil))
          LSnil)))))
|}.

Definition f_in_loop := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: (_m, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_i, tint) :: (_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Sset _i (Econst_int (Int.repr 0) tint))
  (Sloop
    (Ssequence
      (Sifthenelse (Ebinop Olt (Etempvar _i tint) (Etempvar _n tint) tint)
        Sskip
        Sbreak)
      (Ssequence
        (Sswitch (Etempvar _m tint)
          (LScons (Some 0)
            Scontinue
            (LScons (Some 1)
              (Ssequence
                (Ssequence
                  (Scall (Some _t'1)
                    (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                                    cc_default))
                    ((Econst_int (Int.repr 10) tint) :: nil))
                  (Sset _p (Etempvar _t'1 (tptr tvoid))))
                Sbreak)
              (LScons None
                (Scall None
                  (Evar _use (Tfunction ((tptr tschar) :: nil) tint
                               cc_default))
                  ((Evar ___stringlit_1 (tarray tschar 6)) :: nil))
                LSnil))))
        (Sifthenelse (Ebinop Oeq (Etempvar _m tint)
                       (Econst_int (Int.repr 1) tint) tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _p (tptr tschar)) :: nil))
          Sskip)))
    (Sset _i
      (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint) tint))))
|}.

Definition f_loop_inside := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_i, tint) :: (_p, (tptr tschar)) :: (_t'2, tint) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sswitch (Etempvar _n tint)
    (LScons (Some 1)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 10) tint) :: nil))
          (Sset _p (Etempvar _t'1 (tptr tvoid))))
        (Ssequence
          (Ssequence
            (Sset _i (Econst_int (Int.repr 0) tint))
            (Sloop
              (Ssequence
                (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                               (Econst_int (Int.repr 5) tint) tint)
                  Sskip
                  Sbreak)
                (Ssequence
                  (Scall (Some _t'2)
                    (Evar _use (Tfunction ((tptr tschar) :: nil) tint
                                 cc_default))
                    ((Evar ___stringlit_2 (tarray tschar 4)) :: nil))
                  (Sifthenelse (Etempvar _t'2 tint) Sbreak Sskip)))
              (Sset _i
                (Ebinop Oadd (Etempvar _i tint)
                  (Econst_int (Int.repr 1) tint) tint))))
          Sbreak))
      (LScons (Some 2)
        (Scall None
          (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
          ((Evar ___stringlit_5 (tarray tschar 4)) :: nil))
        LSnil)))
  (Sifthenelse (Ebinop Oeq (Etempvar _n tint) (Econst_int (Int.repr 1) tint)
                 tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_nested := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: (_m, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'2, tint) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Sswitch (Etempvar _n tint)
    (LScons (Some 1)
      (Ssequence
        (Sswitch (Etempvar _m tint)
          (LScons (Some 1)
            (Ssequence
              (Ssequence
                (Scall (Some _t'1)
                  (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                                  cc_default))
                  ((Econst_int (Int.repr 10) tint) :: nil))
                (Sset _p (Etempvar _t'1 (tptr tvoid))))
              Sbreak)
            (LScons (Some 2)
              (Ssequence
                (Scall None
                  (Evar _use (Tfunction ((tptr tschar) :: nil) tint
                               cc_default))
                  ((Evar ___stringlit_5 (tarray tschar 4)) :: nil))
                Sbreak)
              LSnil)))
        Sbreak)
      (LScons None
        (Scall None
          (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
          ((Evar ___stringlit_1 (tarray tschar 6)) :: nil))
        LSnil)))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                   (Econst_int (Int.repr 1) tint) tint)
      (Sset _t'2
        (Ecast
          (Ebinop Oeq (Etempvar _m tint) (Econst_int (Int.repr 1) tint) tint)
          tbool))
      (Sset _t'2 (Econst_int (Int.repr 0) tint)))
    (Sifthenelse (Etempvar _t'2 tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_many := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sswitch (Etempvar _n tint)
    (LScons (Some 0)
      (Ssequence
        (Scall None
          (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
          ((Evar ___stringlit_22 (tarray tschar 2)) :: nil))
        Sbreak)
      (LScons (Some 1)
        (Ssequence
          (Scall None
            (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
            ((Evar ___stringlit_21 (tarray tschar 2)) :: nil))
          Sbreak)
        (LScons (Some 2)
          (Ssequence
            (Scall None
              (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
              ((Evar ___stringlit_20 (tarray tschar 2)) :: nil))
            Sbreak)
          (LScons (Some 3)
            (Ssequence
              (Scall None
                (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
                ((Evar ___stringlit_19 (tarray tschar 2)) :: nil))
              Sbreak)
            (LScons (Some 4)
              (Ssequence
                (Scall None
                  (Evar _use (Tfunction ((tptr tschar) :: nil) tint
                               cc_default))
                  ((Evar ___stringlit_18 (tarray tschar 2)) :: nil))
                Sbreak)
              (LScons (Some 5)
                (Ssequence
                  (Scall None
                    (Evar _use (Tfunction ((tptr tschar) :: nil) tint
                                 cc_default))
                    ((Evar ___stringlit_17 (tarray tschar 2)) :: nil))
                  Sbreak)
                (LScons (Some 6)
                  (Ssequence
                    (Scall None
                      (Evar _use (Tfunction ((tptr tschar) :: nil) tint
                                   cc_default))
                      ((Evar ___stringlit_16 (tarray tschar 2)) :: nil))
                    Sbreak)
                  (LScons (Some 7)
                    (Ssequence
                      (Scall None
                        (Evar _use (Tfunction ((tptr tschar) :: nil) tint
                                     cc_default))
                        ((Evar ___stringlit_15 (tarray tschar 2)) :: nil))
                      Sbreak)
                    (LScons (Some 8)
                      (Ssequence
                        (Scall None
                          (Evar _use (Tfunction ((tptr tschar) :: nil) tint
                                       cc_default))
                          ((Evar ___stringlit_14 (tarray tschar 2)) :: nil))
                        Sbreak)
                      (LScons (Some 9)
                        (Ssequence
                          (Scall None
                            (Evar _use (Tfunction ((tptr tschar) :: nil) tint
                                         cc_default))
                            ((Evar ___stringlit_13 (tarray tschar 2)) :: nil))
                          Sbreak)
                        (LScons (Some 10)
                          (Ssequence
                            (Scall None
                              (Evar _use (Tfunction ((tptr tschar) :: nil)
                                           tint cc_default))
                              ((Evar ___stringlit_12 (tarray tschar 3)) ::
                               nil))
                            Sbreak)
                          (LScons (Some 11)
                            (Ssequence
                              (Ssequence
                                (Scall (Some _t'1)
                                  (Evar _malloc (Tfunction (tulong :: nil)
                                                  (tptr tvoid) cc_default))
                                  ((Econst_int (Int.repr 10) tint) :: nil))
                                (Sset _p (Etempvar _t'1 (tptr tvoid))))
                              Sbreak)
                            (LScons None
                              (Scall None
                                (Evar _use (Tfunction ((tptr tschar) :: nil)
                                             tint cc_default))
                                ((Evar ___stringlit_1 (tarray tschar 6)) ::
                                 nil))
                              LSnil))))))))))))))
  (Sifthenelse (Ebinop Oeq (Etempvar _n tint) (Econst_int (Int.repr 11) tint)
                 tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_bad_other := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_state, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sswitch (Etempvar _state tint)
    (LScons (Some 1)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 10) tint) :: nil))
          (Sset _p (Etempvar _t'1 (tptr tvoid))))
        Sbreak)
      (LScons (Some 2)
        (Ssequence
          (Scall None
            (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
            ((Evar ___stringlit_5 (tarray tschar 4)) :: nil))
          Sbreak)
        LSnil)))
  (Sifthenelse (Ebinop Oeq (Etempvar _state tint)
                 (Econst_int (Int.repr 2) tint) tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_bad_changed := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_state, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sswitch (Etempvar _state tint)
    (LScons (Some 1)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 10) tint) :: nil))
          (Sset _p (Etempvar _t'1 (tptr tvoid))))
        Sbreak)
      (LScons None
        (Scall None
          (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
          ((Evar ___stringlit_1 (tarray tschar 6)) :: nil))
        LSnil)))
  (Ssequence
    (Sset _state
      (Ebinop Oadd (Etempvar _state tint) (Econst_int (Int.repr 1) tint)
        tint))
    (Sifthenelse (Ebinop Oeq (Etempvar _state tint)
                   (Econst_int (Int.repr 1) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_bad_twice := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_state, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 10) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sswitch (Etempvar _state tint)
      (LScons (Some 1)
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _p (tptr tschar)) :: nil))
          Sbreak)
        (LScons None
          (Scall None
            (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
            ((Evar ___stringlit_1 (tarray tschar 6)) :: nil))
          LSnil)))
    (Sifthenelse (Ebinop One (Etempvar _state tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_bad_goes_on := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 10) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sswitch (Etempvar _n tint)
      (LScons (Some 1)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))
        (LScons (Some 2)
          (Ssequence
            (Scall None
              (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
              ((Etempvar _p (tptr tschar)) :: nil))
            Sbreak)
          LSnil)))
    (Sifthenelse (Ebinop One (Etempvar _n tint)
                   (Econst_int (Int.repr 1) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_bad_forgotten := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_kind, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_owned, tint) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _p (Evar ___stringlit_4 (tarray tschar 5)))
  (Ssequence
    (Sset _owned (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sswitch (Etempvar _kind tint)
        (LScons (Some 1)
          (Ssequence
            (Ssequence
              (Scall (Some _t'1)
                (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                                cc_default))
                ((Econst_int (Int.repr 10) tint) :: nil))
              (Sset _p (Etempvar _t'1 (tptr tvoid))))
            (Ssequence (Sset _owned (Econst_int (Int.repr 1) tint)) Sbreak))
          (LScons (Some 2)
            (Ssequence
              (Sset _p (Evar ___stringlit_5 (tarray tschar 4)))
              (Ssequence (Sset _owned (Econst_int (Int.repr 1) tint)) Sbreak))
            LSnil)))
      (Sifthenelse (Etempvar _owned tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))
        Sskip))))
|}.

Definition f_bad_leak := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sswitch (Etempvar _n tint)
    (LScons (Some 1)
      Sskip
      (LScons (Some 2)
        Sskip
        (LScons (Some 3)
          (Ssequence
            (Ssequence
              (Scall (Some _t'1)
                (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                                cc_default))
                ((Econst_int (Int.repr 10) tint) :: nil))
              (Sset _p (Etempvar _t'1 (tptr tvoid))))
            Sbreak)
          (LScons None (Sreturn None) LSnil)))))
  (Sswitch (Etempvar _n tint)
    (LScons (Some 1)
      Sskip
      (LScons (Some 2)
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _p (tptr tschar)) :: nil))
          Sbreak)
        LSnil))))
|}.

Definition f_bad_many := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sswitch (Etempvar _n tint)
    (LScons (Some 0)
      (Ssequence
        (Scall None
          (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
          ((Evar ___stringlit_22 (tarray tschar 2)) :: nil))
        Sbreak)
      (LScons (Some 1)
        (Ssequence
          (Scall None
            (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
            ((Evar ___stringlit_21 (tarray tschar 2)) :: nil))
          Sbreak)
        (LScons (Some 2)
          (Ssequence
            (Scall None
              (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
              ((Evar ___stringlit_20 (tarray tschar 2)) :: nil))
            Sbreak)
          (LScons (Some 3)
            (Ssequence
              (Scall None
                (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
                ((Evar ___stringlit_19 (tarray tschar 2)) :: nil))
              Sbreak)
            (LScons (Some 4)
              (Ssequence
                (Scall None
                  (Evar _use (Tfunction ((tptr tschar) :: nil) tint
                               cc_default))
                  ((Evar ___stringlit_18 (tarray tschar 2)) :: nil))
                Sbreak)
              (LScons (Some 5)
                (Ssequence
                  (Scall None
                    (Evar _use (Tfunction ((tptr tschar) :: nil) tint
                                 cc_default))
                    ((Evar ___stringlit_17 (tarray tschar 2)) :: nil))
                  Sbreak)
                (LScons (Some 6)
                  (Ssequence
                    (Scall None
                      (Evar _use (Tfunction ((tptr tschar) :: nil) tint
                                   cc_default))
                      ((Evar ___stringlit_16 (tarray tschar 2)) :: nil))
                    Sbreak)
                  (LScons (Some 7)
                    (Ssequence
                      (Scall None
                        (Evar _use (Tfunction ((tptr tschar) :: nil) tint
                                     cc_default))
                        ((Evar ___stringlit_15 (tarray tschar 2)) :: nil))
                      Sbreak)
                    (LScons (Some 8)
                      (Ssequence
                        (Scall None
                          (Evar _use (Tfunction ((tptr tschar) :: nil) tint
                                       cc_default))
                          ((Evar ___stringlit_14 (tarray tschar 2)) :: nil))
                        Sbreak)
                      (LScons (Some 9)
                        (Ssequence
                          (Scall None
                            (Evar _use (Tfunction ((tptr tschar) :: nil) tint
                                         cc_default))
                            ((Evar ___stringlit_13 (tarray tschar 2)) :: nil))
                          Sbreak)
                        (LScons (Some 10)
                          (Ssequence
                            (Scall None
                              (Evar _use (Tfunction ((tptr tschar) :: nil)
                                           tint cc_default))
                              ((Evar ___stringlit_12 (tarray tschar 3)) ::
                               nil))
                            Sbreak)
                          (LScons (Some 11)
                            (Ssequence
                              (Ssequence
                                (Scall (Some _t'1)
                                  (Evar _malloc (Tfunction (tulong :: nil)
                                                  (tptr tvoid) cc_default))
                                  ((Econst_int (Int.repr 10) tint) :: nil))
                                (Sset _p (Etempvar _t'1 (tptr tvoid))))
                              Sbreak)
                            (LScons None
                              (Scall None
                                (Evar _use (Tfunction ((tptr tschar) :: nil)
                                             tint cc_default))
                                ((Evar ___stringlit_1 (tarray tschar 6)) ::
                                 nil))
                              LSnil))))))))))))))
  (Sifthenelse (Ebinop Oge (Etempvar _n tint) (Econst_int (Int.repr 11) tint)
                 tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_bad_read := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 10) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tschar)) tint)
      (Sreturn None)
      Sskip)
    (Ssequence
      (Sassign
        (Ederef
          (Ebinop Oadd (Etempvar _p (tptr tschar))
            (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
        (Econst_int (Int.repr 1) tint))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))
        (Ssequence
          (Sswitch (Ederef
                     (Ebinop Oadd (Etempvar _p (tptr tschar))
                       (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
            (LScons (Some 1)
              (Ssequence
                (Scall None
                  (Evar _use (Tfunction ((tptr tschar) :: nil) tint
                               cc_default))
                  ((Evar ___stringlit_2 (tarray tschar 4)) :: nil))
                Sbreak)
              (LScons None
                (Scall None
                  (Evar _use (Tfunction ((tptr tschar) :: nil) tint
                               cc_default))
                  ((Evar ___stringlit_1 (tarray tschar 6)) :: nil))
                LSnil)))
          (Sifthenelse (Ebinop Oeq
                         (Ederef
                           (Ebinop Oadd (Etempvar _p (tptr tschar))
                             (Econst_int (Int.repr 0) tint) (tptr tschar))
                           tschar) (Econst_int (Int.repr 1) tint) tint)
            (Scall None
              (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
              ((Evar ___stringlit_2 (tarray tschar 4)) :: nil))
            Sskip))))))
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
(Composite _job Struct
   (Member_plain _state tint :: Member_plain _name (tptr tschar) :: nil)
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
     cc_default)) :: (___stringlit_7, Gvar v___stringlit_7) ::
 (___stringlit_14, Gvar v___stringlit_14) ::
 (___stringlit_19, Gvar v___stringlit_19) ::
 (___stringlit_6, Gvar v___stringlit_6) ::
 (___stringlit_13, Gvar v___stringlit_13) ::
 (___stringlit_1, Gvar v___stringlit_1) ::
 (___stringlit_9, Gvar v___stringlit_9) ::
 (___stringlit_2, Gvar v___stringlit_2) ::
 (___stringlit_17, Gvar v___stringlit_17) ::
 (___stringlit_8, Gvar v___stringlit_8) ::
 (___stringlit_10, Gvar v___stringlit_10) ::
 (___stringlit_16, Gvar v___stringlit_16) ::
 (___stringlit_18, Gvar v___stringlit_18) ::
 (___stringlit_5, Gvar v___stringlit_5) ::
 (___stringlit_3, Gvar v___stringlit_3) ::
 (___stringlit_21, Gvar v___stringlit_21) ::
 (___stringlit_22, Gvar v___stringlit_22) ::
 (___stringlit_20, Gvar v___stringlit_20) ::
 (___stringlit_11, Gvar v___stringlit_11) ::
 (___stringlit_4, Gvar v___stringlit_4) ::
 (___stringlit_12, Gvar v___stringlit_12) ::
 (___stringlit_15, Gvar v___stringlit_15) ::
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
 (_use,
   Gfun(External (EF_external "use"
                   (mksignature (AST.Xptr :: nil) AST.Xint cc_default))
     ((tptr tschar) :: nil) tint cc_default)) ::
 (_then_if, Gfun(Internal f_then_if)) :: (_twice, Gfun(Internal f_twice)) ::
 (_inside, Gfun(Internal f_inside)) ::
 (_remembered, Gfun(Internal f_remembered)) ::
 (_goes_on, Gfun(Internal f_goes_on)) :: (_early, Gfun(Internal f_early)) ::
 (_mode, Gfun(Internal f_mode)) :: (_field, Gfun(Internal f_field)) ::
 (_letter, Gfun(Internal f_letter)) :: (_size, Gfun(Internal f_size)) ::
 (_negative, Gfun(Internal f_negative)) ::
 (_range, Gfun(Internal f_range)) ::
 (_after_if, Gfun(Internal f_after_if)) ::
 (_in_loop, Gfun(Internal f_in_loop)) ::
 (_loop_inside, Gfun(Internal f_loop_inside)) ::
 (_nested, Gfun(Internal f_nested)) :: (_many, Gfun(Internal f_many)) ::
 (_bad_other, Gfun(Internal f_bad_other)) ::
 (_bad_changed, Gfun(Internal f_bad_changed)) ::
 (_bad_twice, Gfun(Internal f_bad_twice)) ::
 (_bad_goes_on, Gfun(Internal f_bad_goes_on)) ::
 (_bad_forgotten, Gfun(Internal f_bad_forgotten)) ::
 (_bad_leak, Gfun(Internal f_bad_leak)) ::
 (_bad_many, Gfun(Internal f_bad_many)) ::
 (_bad_read, Gfun(Internal f_bad_read)) :: (_main, Gfun(Internal f_main)) ::
 nil).

Definition public_idents : list ident :=
(_main :: _bad_read :: _bad_many :: _bad_leak :: _bad_forgotten ::
 _bad_goes_on :: _bad_twice :: _bad_changed :: _bad_other :: _many ::
 _nested :: _loop_inside :: _in_loop :: _after_if :: _range :: _negative ::
 _size :: _letter :: _field :: _mode :: _early :: _goes_on :: _remembered ::
 _inside :: _twice :: _then_if :: _use :: _free :: _malloc ::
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


