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
  Definition source_file := "constants.c".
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
Definition ___stringlit_2 : ident := $"__stringlit_2".
Definition ___stringlit_3 : ident := $"__stringlit_3".
Definition ___stringlit_4 : ident := $"__stringlit_4".
Definition ___stringlit_5 : ident := $"__stringlit_5".
Definition ___stringlit_6 : ident := $"__stringlit_6".
Definition _bad_boundary : ident := $"bad_boundary".
Definition _bad_changed : ident := $"bad_changed".
Definition _bad_cut : ident := $"bad_cut".
Definition _bad_forgotten : ident := $"bad_forgotten".
Definition _bad_gap : ident := $"bad_gap".
Definition _bad_leaks : ident := $"bad_leaks".
Definition _bad_result_code : ident := $"bad_result_code".
Definition _bad_sign : ident := $"bad_sign".
Definition _bad_twice : ident := $"bad_twice".
Definition _bad_unset : ident := $"bad_unset".
Definition _c : ident := $"c".
Definition _chain : ident := $"chain".
Definition _copied_number : ident := $"copied_number".
Definition _count : ident := $"count".
Definition _excluded : ident := $"excluded".
Definition _field : ident := $"field".
Definition _free : ident := $"free".
Definition _from_range : ident := $"from_range".
Definition _i : ident := $"i".
Definition _j : ident := $"j".
Definition _job : ident := $"job".
Definition _k : ident := $"k".
Definition _larger : ident := $"larger".
Definition _lengths : ident := $"lengths".
Definition _m : ident := $"m".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _modes : ident := $"modes".
Definition _n : ident := $"n".
Definition _name : ident := $"name".
Definition _negative : ident := $"negative".
Definition _other_number : ident := $"other_number".
Definition _p : ident := $"p".
Definition _rc : ident := $"rc".
Definition _result_code : ident := $"result_code".
Definition _set_number : ident := $"set_number".
Definition _set_other : ident := $"set_other".
Definition _small_type : ident := $"small_type".
Definition _squeezed : ident := $"squeezed".
Definition _state : ident := $"state".
Definition _states : ident := $"states".
Definition _truth_from : ident := $"truth_from".
Definition _truth_too : ident := $"truth_too".
Definition _two_values : ident := $"two_values".
Definition _use : ident := $"use".
Definition _with_unsigned : ident := $"with_unsigned".
Definition _written_differently : ident := $"written_differently".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.
Definition _t'4 : ident := 131%positive.

Definition v___stringlit_4 := {|
  gvar_info := (tarray tschar 2);
  gvar_init := (Init_int8 (Int.repr 98) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_1 := {|
  gvar_info := (tarray tschar 4);
  gvar_init := (Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 110) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_3 := {|
  gvar_info := (tarray tschar 5);
  gvar_init := (Init_int8 (Int.repr 114) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 97) :: Init_int8 (Int.repr 100) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_6 := {|
  gvar_info := (tarray tschar 6);
  gvar_init := (Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 111) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 48) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_2 := {|
  gvar_info := (tarray tschar 8);
  gvar_init := (Init_int8 (Int.repr 98) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 119) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_5 := {|
  gvar_info := (tarray tschar 9);
  gvar_init := (Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 103) :: Init_int8 (Int.repr 97) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 105) ::
                Init_int8 (Int.repr 118) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition f_other_number := {|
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
    (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                   (Econst_int (Int.repr 0) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)
    (Ssequence
      (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                     (Econst_int (Int.repr 1) tint) tint)
        (Scall None
          (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
          ((Evar ___stringlit_1 (tarray tschar 4)) :: nil))
        Sskip)
      (Sifthenelse (Ebinop One (Etempvar _n tint)
                     (Econst_int (Int.repr 0) tint) tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))
        Sskip))))
|}.

Definition f_states := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_state, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Oeq (Etempvar _state tint)
                 (Econst_int (Int.repr 2) tint) tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Scall None
      (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
      ((Evar ___stringlit_2 (tarray tschar 8)) :: nil))
    (Ssequence
      (Sifthenelse (Ebinop Oeq (Etempvar _state tint)
                     (Econst_int (Int.repr 1) tint) tint)
        (Scall None
          (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
          ((Evar ___stringlit_1 (tarray tschar 4)) :: nil))
        Sskip)
      (Sifthenelse (Ebinop Oeq (Etempvar _state tint)
                     (Econst_int (Int.repr 2) tint) tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))
        Sskip))))
|}.

Definition f_excluded := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _p (Ecast (Econst_int (Int.repr 0) tint) (tptr tschar)))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 10) tint) :: nil))
        (Sset _p (Etempvar _t'1 (tptr tvoid))))
      Sskip)
    (Ssequence
      (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                     (Econst_int (Int.repr 3) tint) tint)
        (Sreturn None)
        Sskip)
      (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                     (Econst_int (Int.repr 2) tint) tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))
        Sskip))))
|}.

Definition f_larger := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 3) tint)
                 tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 5) tint) tint)
      (Scall None
        (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)
    (Sifthenelse (Ebinop Oge (Etempvar _n tint)
                   (Econst_int (Int.repr 4) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_from_range := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 0) tint)
                 tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                   (Econst_int (Int.repr 7) tint) tint)
      (Scall None
        (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)
    (Sifthenelse (Ebinop Oge (Etempvar _n tint)
                   (Econst_int (Int.repr 1) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_chain := {|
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
  (Sifthenelse (Ebinop Oeq (Etempvar _n tint) (Econst_int (Int.repr 0) tint)
                 tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                   (Econst_int (Int.repr 1) tint) tint)
      (Ssequence
        (Scall None
          (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tschar)) :: nil)))
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil)))))
|}.

Definition f_squeezed := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'4, tint) :: (_t'3, tint) ::
               (_t'2, tint) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 10) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Ssequence
      (Ssequence
        (Ssequence
          (Sifthenelse (Ebinop Olt (Etempvar _n tint)
                         (Econst_int (Int.repr 2) tint) tint)
            (Sset _t'2 (Econst_int (Int.repr 1) tint))
            (Sset _t'2
              (Ecast
                (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 4) tint)
                  tint) tbool)))
          (Sifthenelse (Etempvar _t'2 tint)
            (Sset _t'3 (Econst_int (Int.repr 1) tint))
            (Sset _t'3
              (Ecast
                (Ebinop Oeq (Etempvar _n tint) (Econst_int (Int.repr 2) tint)
                  tint) tbool))))
        (Sifthenelse (Etempvar _t'3 tint)
          (Sset _t'4 (Econst_int (Int.repr 1) tint))
          (Sset _t'4
            (Ecast
              (Ebinop Oeq (Etempvar _n tint) (Econst_int (Int.repr 4) tint)
                tint) tbool))))
      (Sifthenelse (Etempvar _t'4 tint)
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _p (tptr tschar)) :: nil))
          (Sreturn None))
        Sskip))
    (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                   (Econst_int (Int.repr 3) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_set_number := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_c, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_n, tint) :: (_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Sset _n (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Etempvar _c tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 10) tint) :: nil))
          (Sset _p (Etempvar _t'1 (tptr tvoid))))
        (Sset _n (Econst_int (Int.repr 2) tint)))
      Sskip)
    (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_set_other := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_c, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_n, tint) :: (_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Sset _n (Econst_int (Int.repr 1) tint))
  (Ssequence
    (Sset _p (Ecast (Econst_int (Int.repr 0) tint) (tptr tschar)))
    (Ssequence
      (Sifthenelse (Etempvar _c tint)
        (Ssequence
          (Ssequence
            (Scall (Some _t'1)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default))
              ((Econst_int (Int.repr 10) tint) :: nil))
            (Sset _p (Etempvar _t'1 (tptr tvoid))))
          (Sset _n (Econst_int (Int.repr 2) tint)))
        Sskip)
      (Ssequence
        (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                       (Econst_int (Int.repr 1) tint) tint)
          (Sreturn None)
          Sskip)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))))))
|}.

Definition f_modes := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_m, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Oeq (Etempvar _m tint) (Econst_int (Int.repr 2) tint)
                 tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _m tint)
                   (Econst_int (Int.repr 1) tint) tint)
      (Scall None
        (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
        ((Evar ___stringlit_3 (tarray tschar 5)) :: nil))
      Sskip)
    (Sifthenelse (Ebinop Oeq (Etempvar _m tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_field := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_j, (tptr (Tstruct _job noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Oeq
                 (Efield
                   (Ederef (Etempvar _j (tptr (Tstruct _job noattr)))
                     (Tstruct _job noattr)) _state tint)
                 (Econst_int (Int.repr 2) tint) tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Sifthenelse (Ebinop Oeq
                 (Efield
                   (Ederef (Etempvar _j (tptr (Tstruct _job noattr)))
                     (Tstruct _job noattr)) _state tint)
                 (Econst_int (Int.repr 2) tint) tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_two_values := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_j, (tptr (Tstruct _job noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'2, tint) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 10) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq
                   (Efield
                     (Ederef (Etempvar _j (tptr (Tstruct _job noattr)))
                       (Tstruct _job noattr)) _state tint)
                   (Econst_int (Int.repr 1) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)
    (Ssequence
      (Sifthenelse (Ebinop Oeq
                     (Efield
                       (Ederef (Etempvar _j (tptr (Tstruct _job noattr)))
                         (Tstruct _job noattr)) _state tint)
                     (Econst_int (Int.repr 2) tint) tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))
        Sskip)
      (Ssequence
        (Sifthenelse (Ebinop One
                       (Efield
                         (Ederef (Etempvar _j (tptr (Tstruct _job noattr)))
                           (Tstruct _job noattr)) _state tint)
                       (Econst_int (Int.repr 1) tint) tint)
          (Sset _t'2
            (Ecast
              (Ebinop One
                (Efield
                  (Ederef (Etempvar _j (tptr (Tstruct _job noattr)))
                    (Tstruct _job noattr)) _state tint)
                (Econst_int (Int.repr 2) tint) tint) tbool))
          (Sset _t'2 (Econst_int (Int.repr 0) tint)))
        (Sifthenelse (Etempvar _t'2 tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _p (tptr tschar)) :: nil))
          Sskip)))))
|}.

Definition f_lengths := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                 (Econst_int (Int.repr 16) tint) tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Etempvar _n tulong) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                   (Econst_int (Int.repr 100) tint) tint)
      (Scall None
        (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)
    (Sifthenelse (Ebinop Oge (Etempvar _n tulong)
                   (Econst_int (Int.repr 17) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_with_unsigned := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tuint) :: nil);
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
    (Sifthenelse (Ebinop Olt (Etempvar _n tuint)
                   (Econst_int (Int.repr 1) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)
    (Sifthenelse (Ebinop One (Etempvar _n tuint)
                   (Econst_int (Int.repr 0) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_small_type := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_k, tuchar) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Oeq (Etempvar _k tuchar)
                 (Econst_int (Int.repr 97) tint) tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _k tuchar)
                   (Econst_int (Int.repr 98) tint) tint)
      (Scall None
        (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
        ((Evar ___stringlit_4 (tarray tschar 2)) :: nil))
      Sskip)
    (Sifthenelse (Ebinop Oeq (Etempvar _k tuchar)
                   (Econst_int (Int.repr 97) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_negative := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                 (Eunop Oneg (Econst_int (Int.repr 1) tint) tint) tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Sifthenelse (Ebinop Olt (Etempvar _n tint)
                   (Econst_int (Int.repr 0) tint) tint)
      (Scall None
        (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
        ((Evar ___stringlit_5 (tarray tschar 9)) :: nil))
      Sskip)
    (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                   (Eunop Oneg (Econst_int (Int.repr 1) tint) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_truth_too := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 5) tint)
                 tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Sifthenelse (Etempvar _n tint)
      (Scall None
        (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
        ((Evar ___stringlit_6 (tarray tschar 6)) :: nil))
      Sskip)
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 5) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_truth_from := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Oeq (Etempvar _n tint) (Econst_int (Int.repr 5) tint)
                 tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _n tint) tint)
      (Sreturn None)
      Sskip)
    (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                   (Econst_int (Int.repr 5) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_copied_number := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_m, tint) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Sset _m (Etempvar _n tint))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 10) tint) :: nil))
        (Sset _p (Etempvar _t'1 (tptr tvoid))))
      Sskip)
    (Ssequence
      (Sifthenelse (Ebinop Oeq (Etempvar _m tint)
                     (Econst_int (Int.repr 3) tint) tint)
        (Sreturn None)
        Sskip)
      (Sifthenelse (Ebinop Oeq (Etempvar _m tint)
                     (Econst_int (Int.repr 2) tint) tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))
        Sskip))))
|}.

Definition f_written_differently := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                 (Econst_int (Int.repr 127) tint) tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                 (Ebinop Oadd (Econst_int (Int.repr 100) tint)
                   (Econst_int (Int.repr 27) tint) tint) tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_result_code := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_count, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_i, tint) :: (_rc, tint) :: (_p, (tptr tschar)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _rc (Eunop Oneg (Econst_int (Int.repr 1) tint) tint))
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
                           (Etempvar _count tint) tint)
              Sskip
              Sbreak)
            (Scall None
              (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
              ((Etempvar _p (tptr tschar)) :: nil)))
          (Sset _i
            (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
              tint))))
      (Ssequence
        (Sifthenelse (Ebinop Ogt (Etempvar _count tint)
                       (Econst_int (Int.repr 3) tint) tint)
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _p (tptr tschar)) :: nil))
            (Sset _rc (Econst_int (Int.repr 7) tint)))
          Sskip)
        (Ssequence
          (Sifthenelse (Ebinop Oeq (Etempvar _rc tint)
                         (Econst_int (Int.repr 7) tint) tint)
            (Sreturn None)
            Sskip)
          (Sifthenelse (Ebinop Olt (Etempvar _rc tint)
                         (Econst_int (Int.repr 0) tint) tint)
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _p (tptr tschar)) :: nil))
            Sskip))))))
|}.

Definition f_bad_leaks := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 3) tint)
                 tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Sifthenelse (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 5) tint)
                 tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_bad_unset := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 5) tint)
                 tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Sifthenelse (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 3) tint)
                 tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_bad_twice := {|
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
    (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 1) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_bad_changed := {|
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
    (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                   (Econst_int (Int.repr 0) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)
    (Ssequence
      (Sset _n
        (Ebinop Oadd (Etempvar _n tint) (Econst_int (Int.repr 1) tint) tint))
      (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                     (Econst_int (Int.repr 1) tint) tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))
        Sskip))))
|}.

Definition f_bad_sign := {|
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
    (Sifthenelse (Ebinop Olt (Etempvar _n tint)
                   (Econst_int (Int.repr 0) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)
    (Sifthenelse (Ebinop Ogt (Ecast (Etempvar _n tint) tuint)
                   (Econst_int (Int.repr 5) tuint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_bad_cut := {|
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
    (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                   (Econst_int (Int.repr 256) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)
    (Sifthenelse (Ebinop Oeq (Ecast (Etempvar _n tint) tuchar)
                   (Econst_int (Int.repr 0) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_bad_boundary := {|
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
    (Sifthenelse (Ebinop Oge (Etempvar _n tint)
                   (Econst_int (Int.repr 3) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)
    (Sifthenelse (Ebinop Ole (Etempvar _n tint)
                   (Econst_int (Int.repr 3) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_bad_forgotten := {|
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
    (Sifthenelse (Ebinop Oeq (Etempvar _state tint)
                   (Econst_int (Int.repr 0) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)
    (Sifthenelse (Ebinop Oeq (Etempvar _state tint)
                   (Econst_int (Int.repr 1) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_bad_gap := {|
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
    (Sifthenelse (Ebinop Olt (Etempvar _n tint)
                   (Econst_int (Int.repr 3) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 3) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_bad_result_code := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_count, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_rc, tint) :: (_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Sset _rc (Eunop Oneg (Econst_int (Int.repr 1) tint) tint))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    (Ssequence
      (Sifthenelse (Ebinop Ogt (Etempvar _count tint)
                     (Econst_int (Int.repr 3) tint) tint)
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _p (tptr tschar)) :: nil))
          (Sset _rc (Econst_int (Int.repr 7) tint)))
        Sskip)
      (Sifthenelse (Ebinop One (Etempvar _rc tint)
                     (Econst_int (Int.repr 6) tint) tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))
        Sskip))))
|}.

Definition f_main := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_j, (Tstruct _job noattr)) :: nil);
  fn_temps := ((_n, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Sassign (Efield (Evar _j (Tstruct _job noattr)) _state tint)
      (Econst_int (Int.repr 2) tint))
    (Ssequence
      (Sassign (Efield (Evar _j (Tstruct _job noattr)) _name (tptr tschar))
        (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Ssequence
          (Sset _n (Eunop Oneg (Econst_int (Int.repr 2) tint) tint))
          (Sloop
            (Ssequence
              (Sifthenelse (Ebinop Olt (Etempvar _n tint)
                             (Econst_int (Int.repr 9) tint) tint)
                Sskip
                Sbreak)
              (Ssequence
                (Scall None
                  (Evar _other_number (Tfunction (tint :: nil) tvoid
                                        cc_default))
                  ((Etempvar _n tint) :: nil))
                (Ssequence
                  (Scall None
                    (Evar _states (Tfunction (tint :: nil) tvoid cc_default))
                    ((Etempvar _n tint) :: nil))
                  (Ssequence
                    (Scall None
                      (Evar _excluded (Tfunction (tint :: nil) tvoid
                                        cc_default))
                      ((Etempvar _n tint) :: nil))
                    (Ssequence
                      (Scall None
                        (Evar _larger (Tfunction (tint :: nil) tvoid
                                        cc_default))
                        ((Etempvar _n tint) :: nil))
                      (Ssequence
                        (Scall None
                          (Evar _from_range (Tfunction (tint :: nil) tvoid
                                              cc_default))
                          ((Etempvar _n tint) :: nil))
                        (Ssequence
                          (Scall None
                            (Evar _chain (Tfunction (tint :: nil) tvoid
                                           cc_default))
                            ((Etempvar _n tint) :: nil))
                          (Ssequence
                            (Scall None
                              (Evar _squeezed (Tfunction (tint :: nil) tvoid
                                                cc_default))
                              ((Etempvar _n tint) :: nil))
                            (Ssequence
                              (Scall None
                                (Evar _set_number (Tfunction (tint :: nil)
                                                    tvoid cc_default))
                                ((Etempvar _n tint) :: nil))
                              (Ssequence
                                (Scall None
                                  (Evar _set_other (Tfunction (tint :: nil)
                                                     tvoid cc_default))
                                  ((Etempvar _n tint) :: nil))
                                (Ssequence
                                  (Scall None
                                    (Evar _with_unsigned (Tfunction
                                                           (tuint :: nil)
                                                           tvoid cc_default))
                                    ((Etempvar _n tint) :: nil))
                                  (Ssequence
                                    (Scall None
                                      (Evar _negative (Tfunction
                                                        (tint :: nil) tvoid
                                                        cc_default))
                                      ((Etempvar _n tint) :: nil))
                                    (Ssequence
                                      (Scall None
                                        (Evar _truth_too (Tfunction
                                                           (tint :: nil)
                                                           tvoid cc_default))
                                        ((Etempvar _n tint) :: nil))
                                      (Ssequence
                                        (Scall None
                                          (Evar _truth_from (Tfunction
                                                              (tint :: nil)
                                                              tvoid
                                                              cc_default))
                                          ((Etempvar _n tint) :: nil))
                                        (Ssequence
                                          (Scall None
                                            (Evar _copied_number (Tfunction
                                                                   (tint ::
                                                                    nil)
                                                                   tvoid
                                                                   cc_default))
                                            ((Etempvar _n tint) :: nil))
                                          (Ssequence
                                            (Scall None
                                              (Evar _result_code (Tfunction
                                                                   (tint ::
                                                                    nil)
                                                                   tvoid
                                                                   cc_default))
                                              ((Etempvar _n tint) :: nil))
                                            (Ssequence
                                              (Sassign
                                                (Efield
                                                  (Evar _j (Tstruct _job noattr))
                                                  _state tint)
                                                (Etempvar _n tint))
                                              (Ssequence
                                                (Scall None
                                                  (Evar _field (Tfunction
                                                                 ((tptr (Tstruct _job noattr)) ::
                                                                  nil) tvoid
                                                                 cc_default))
                                                  ((Eaddrof
                                                     (Evar _j (Tstruct _job noattr))
                                                     (tptr (Tstruct _job noattr))) ::
                                                   nil))
                                                (Scall None
                                                  (Evar _two_values (Tfunction
                                                                    ((tptr (Tstruct _job noattr)) ::
                                                                    nil)
                                                                    tvoid
                                                                    cc_default))
                                                  ((Eaddrof
                                                     (Evar _j (Tstruct _job noattr))
                                                     (tptr (Tstruct _job noattr))) ::
                                                   nil))))))))))))))))))))
            (Sset _n
              (Ebinop Oadd (Etempvar _n tint) (Econst_int (Int.repr 1) tint)
                tint))))
        (Ssequence
          (Scall None
            (Evar _modes (Tfunction (tint :: nil) tvoid cc_default))
            ((Econst_int (Int.repr 0) tint) :: nil))
          (Ssequence
            (Scall None
              (Evar _modes (Tfunction (tint :: nil) tvoid cc_default))
              ((Econst_int (Int.repr 1) tint) :: nil))
            (Ssequence
              (Scall None
                (Evar _modes (Tfunction (tint :: nil) tvoid cc_default))
                ((Econst_int (Int.repr 2) tint) :: nil))
              (Ssequence
                (Scall None
                  (Evar _lengths (Tfunction (tulong :: nil) tvoid cc_default))
                  ((Econst_int (Int.repr 16) tint) :: nil))
                (Ssequence
                  (Scall None
                    (Evar _lengths (Tfunction (tulong :: nil) tvoid
                                     cc_default))
                    ((Econst_int (Int.repr 17) tint) :: nil))
                  (Ssequence
                    (Scall None
                      (Evar _lengths (Tfunction (tulong :: nil) tvoid
                                       cc_default))
                      ((Econst_int (Int.repr 200) tint) :: nil))
                    (Ssequence
                      (Scall None
                        (Evar _small_type (Tfunction (tuchar :: nil) tvoid
                                            cc_default))
                        ((Econst_int (Int.repr 97) tint) :: nil))
                      (Ssequence
                        (Scall None
                          (Evar _small_type (Tfunction (tuchar :: nil) tvoid
                                              cc_default))
                          ((Econst_int (Int.repr 98) tint) :: nil))
                        (Ssequence
                          (Scall None
                            (Evar _written_differently (Tfunction
                                                         (tint :: nil) tvoid
                                                         cc_default))
                            ((Econst_int (Int.repr 127) tint) :: nil))
                          (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))))))))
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
     cc_default)) :: (___stringlit_4, Gvar v___stringlit_4) ::
 (___stringlit_1, Gvar v___stringlit_1) ::
 (___stringlit_3, Gvar v___stringlit_3) ::
 (___stringlit_6, Gvar v___stringlit_6) ::
 (___stringlit_2, Gvar v___stringlit_2) ::
 (___stringlit_5, Gvar v___stringlit_5) ::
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
 (_other_number, Gfun(Internal f_other_number)) ::
 (_states, Gfun(Internal f_states)) ::
 (_excluded, Gfun(Internal f_excluded)) ::
 (_larger, Gfun(Internal f_larger)) ::
 (_from_range, Gfun(Internal f_from_range)) ::
 (_chain, Gfun(Internal f_chain)) ::
 (_squeezed, Gfun(Internal f_squeezed)) ::
 (_set_number, Gfun(Internal f_set_number)) ::
 (_set_other, Gfun(Internal f_set_other)) ::
 (_modes, Gfun(Internal f_modes)) :: (_field, Gfun(Internal f_field)) ::
 (_two_values, Gfun(Internal f_two_values)) ::
 (_lengths, Gfun(Internal f_lengths)) ::
 (_with_unsigned, Gfun(Internal f_with_unsigned)) ::
 (_small_type, Gfun(Internal f_small_type)) ::
 (_negative, Gfun(Internal f_negative)) ::
 (_truth_too, Gfun(Internal f_truth_too)) ::
 (_truth_from, Gfun(Internal f_truth_from)) ::
 (_copied_number, Gfun(Internal f_copied_number)) ::
 (_written_differently, Gfun(Internal f_written_differently)) ::
 (_result_code, Gfun(Internal f_result_code)) ::
 (_bad_leaks, Gfun(Internal f_bad_leaks)) ::
 (_bad_unset, Gfun(Internal f_bad_unset)) ::
 (_bad_twice, Gfun(Internal f_bad_twice)) ::
 (_bad_changed, Gfun(Internal f_bad_changed)) ::
 (_bad_sign, Gfun(Internal f_bad_sign)) ::
 (_bad_cut, Gfun(Internal f_bad_cut)) ::
 (_bad_boundary, Gfun(Internal f_bad_boundary)) ::
 (_bad_forgotten, Gfun(Internal f_bad_forgotten)) ::
 (_bad_gap, Gfun(Internal f_bad_gap)) ::
 (_bad_result_code, Gfun(Internal f_bad_result_code)) ::
 (_main, Gfun(Internal f_main)) :: nil).

Definition public_idents : list ident :=
(_main :: _bad_result_code :: _bad_gap :: _bad_forgotten :: _bad_boundary ::
 _bad_cut :: _bad_sign :: _bad_changed :: _bad_twice :: _bad_unset ::
 _bad_leaks :: _result_code :: _written_differently :: _copied_number ::
 _truth_from :: _truth_too :: _negative :: _small_type :: _with_unsigned ::
 _lengths :: _two_values :: _field :: _modes :: _set_other :: _set_number ::
 _squeezed :: _chain :: _from_range :: _larger :: _excluded :: _states ::
 _other_number :: _use :: _free :: _malloc :: ___builtin_debug ::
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


