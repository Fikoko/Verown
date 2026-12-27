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
  Definition source_file := "repeated.c".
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
Definition _a : ident := $"a".
Definition _b : ident := $"b".
Definition _below_zero : ident := $"below_zero".
Definition _big : ident := $"big".
Definition _both : ident := $"both".
Definition _c : ident := $"c".
Definition _cap : ident := $"cap".
Definition _changed : ident := $"changed".
Definition _changed_in_loop : ident := $"changed_in_loop".
Definition _copy_of_flag : ident := $"copy_of_flag".
Definition _count : ident := $"count".
Definition _fits : ident := $"fits".
Definition _flag_bits : ident := $"flag_bits".
Definition _flags : ident := $"flags".
Definition _free : ident := $"free".
Definition _from : ident := $"from".
Definition _have : ident := $"have".
Definition _i : ident := $"i".
Definition _k : ident := $"k".
Definition _kind : ident := $"kind".
Definition _large_and_shifted : ident := $"large_and_shifted".
Definition _large_and_small : ident := $"large_and_small".
Definition _large_bits : ident := $"large_bits".
Definition _large_changed : ident := $"large_changed".
Definition _large_equal : ident := $"large_equal".
Definition _large_number : ident := $"large_number".
Definition _large_opposite : ident := $"large_opposite".
Definition _large_opposite_sum : ident := $"large_opposite_sum".
Definition _large_product : ident := $"large_product".
Definition _large_sum : ident := $"large_sum".
Definition _large_sum_kept : ident := $"large_sum_kept".
Definition _large_zero : ident := $"large_zero".
Definition _leaks_if_off : ident := $"leaks_if_off".
Definition _len : ident := $"len".
Definition _limit : ident := $"limit".
Definition _long_difference : ident := $"long_difference".
Definition _loop_between : ident := $"loop_between".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _mixed_signs : ident := $"mixed_signs".
Definition _more : ident := $"more".
Definition _more_than_none : ident := $"more_than_none".
Definition _n : ident := $"n".
Definition _name : ident := $"name".
Definition _need : ident := $"need".
Definition _on : ident := $"on".
Definition _opposite : ident := $"opposite".
Definition _other_large : ident := $"other_large".
Definition _other_number : ident := $"other_number".
Definition _other_pointer : ident := $"other_pointer".
Definition _other_sum : ident := $"other_sum".
Definition _p : ident := $"p".
Definition _remembers : ident := $"remembers".
Definition _same_flag : ident := $"same_flag".
Definition _same_number : ident := $"same_number".
Definition _saved : ident := $"saved".
Definition _size : ident := $"size".
Definition _sum_changed : ident := $"sum_changed".
Definition _sum_too_large : ident := $"sum_too_large".
Definition _switch_between : ident := $"switch_between".
Definition _to : ident := $"to".
Definition _twice : ident := $"twice".
Definition _use : ident := $"use".
Definition _with_sign : ident := $"with_sign".
Definition _wrong_way : ident := $"wrong_way".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.

Definition v___stringlit_3 := {|
  gvar_info := (tarray tschar 6);
  gvar_init := (Init_int8 (Int.repr 115) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 118) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_5 := {|
  gvar_info := (tarray tschar 2);
  gvar_init := (Init_int8 (Int.repr 120) :: Init_int8 (Int.repr 0) :: nil);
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

Definition v___stringlit_4 := {|
  gvar_info := (tarray tschar 8);
  gvar_init := (Init_int8 (Int.repr 115) :: Init_int8 (Int.repr 109) ::
                Init_int8 (Int.repr 97) :: Init_int8 (Int.repr 108) ::
                Init_int8 (Int.repr 108) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 114) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_1 := {|
  gvar_info := (tarray tschar 8);
  gvar_init := (Init_int8 (Int.repr 98) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 119) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition f_same_flag := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_on, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Etempvar _on tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Scall None
      (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
      ((Evar ___stringlit_1 (tarray tschar 8)) :: nil))
    (Sifthenelse (Etempvar _on tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_same_number := {|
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
  (Sifthenelse (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 5) tint)
                 tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_opposite := {|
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
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 5) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)
    (Sifthenelse (Ebinop Ole (Etempvar _n tint)
                   (Econst_int (Int.repr 5) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_both := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_a, tint) :: (_b, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'3, tint) :: (_t'2, tint) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Sifthenelse (Etempvar _a tint)
      (Sset _t'2
        (Ecast
          (Ebinop Oeq (Etempvar _b tint) (Econst_int (Int.repr 3) tint) tint)
          tbool))
      (Sset _t'2 (Econst_int (Int.repr 0) tint)))
    (Sifthenelse (Etempvar _t'2 tint)
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 10) tint) :: nil))
        (Sset _p (Etempvar _t'1 (tptr tvoid))))
      Sskip))
  (Ssequence
    (Scall None
      (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
      ((Evar ___stringlit_1 (tarray tschar 8)) :: nil))
    (Ssequence
      (Sifthenelse (Etempvar _a tint)
        (Sset _t'3
          (Ecast
            (Ebinop Oeq (Etempvar _b tint) (Econst_int (Int.repr 3) tint)
              tint) tbool))
        (Sset _t'3 (Econst_int (Int.repr 0) tint)))
      (Sifthenelse (Etempvar _t'3 tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))
        Sskip))))
|}.

Definition f_loop_between := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: (_count, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_i, tint) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop One (Etempvar _n tint) (Econst_int (Int.repr 0) tint)
                 tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Ssequence
      (Sset _i (Econst_int (Int.repr 0) tint))
      (Sloop
        (Ssequence
          (Sifthenelse (Ebinop Olt (Etempvar _i tint) (Etempvar _count tint)
                         tint)
            Sskip
            Sbreak)
          (Sifthenelse (Etempvar _n tint)
            (Scall None
              (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
              ((Etempvar _p (tptr tschar)) :: nil))
            Sskip))
        (Sset _i
          (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
            tint))))
    (Sifthenelse (Etempvar _n tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_switch_between := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: (_kind, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Olt (Etempvar _n tint) (Econst_int (Int.repr 0) tint)
                 tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Sswitch (Etempvar _kind tint)
      (LScons (Some 1)
        (Ssequence
          (Scall None
            (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
            ((Evar ___stringlit_2 (tarray tschar 4)) :: nil))
          Sbreak)
        (LScons None
          (Sifthenelse (Ebinop Olt (Etempvar _n tint)
                         (Econst_int (Int.repr 0) tint) tint)
            (Scall None
              (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
              ((Etempvar _p (tptr tschar)) :: nil))
            Sskip)
          LSnil)))
    (Sifthenelse (Ebinop Olt (Etempvar _n tint)
                   (Econst_int (Int.repr 0) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_remembers := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_c, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_have, tint) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _have (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _c tint)
                   (Econst_int (Int.repr 3) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 10) tint) :: nil))
          (Sset _p (Etempvar _t'1 (tptr tvoid))))
        (Sset _have (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sifthenelse (Ebinop Oeq (Etempvar _c tint)
                     (Econst_int (Int.repr 7) tint) tint)
        (Scall None
          (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
          ((Evar ___stringlit_3 (tarray tschar 6)) :: nil))
        Sskip)
      (Ssequence
        (Sset _c (Econst_int (Int.repr 0) tint))
        (Sifthenelse (Etempvar _have tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _p (tptr tschar)) :: nil))
          Sskip)))))
|}.

Definition f_copy_of_flag := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_on, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_saved, tint) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _saved (Etempvar _on tint))
  (Ssequence
    (Sifthenelse (Etempvar _on tint)
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 10) tint) :: nil))
        (Sset _p (Etempvar _t'1 (tptr tvoid))))
      Sskip)
    (Ssequence
      (Sset _on (Econst_int (Int.repr 0) tint))
      (Sifthenelse (Etempvar _saved tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))
        Sskip))))
|}.

Definition f_other_pointer := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_name, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop One (Etempvar _name (tptr tschar))
                 (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Scall None
      (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
      ((Evar ___stringlit_1 (tarray tschar 8)) :: nil))
    (Sifthenelse (Etempvar _name (tptr tschar))
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_flag_bits := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_flags, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Oand (Etempvar _flags tint)
                 (Econst_int (Int.repr 4) tint) tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Sifthenelse (Ebinop One
                   (Ebinop Oand (Etempvar _flags tint)
                     (Econst_int (Int.repr 4) tint) tint)
                   (Econst_int (Int.repr 0) tint) tint)
      (Scall None
        (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)
    (Sifthenelse (Ebinop Oand (Etempvar _flags tint)
                   (Econst_int (Int.repr 4) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_large_number := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                 (Econst_int (Int.repr 5) tint) tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                 (Econst_int (Int.repr 5) tint) tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_large_opposite := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_len, tulong) :: (_cap, tulong) :: nil);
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
    (Sifthenelse (Ebinop Olt (Etempvar _len tulong) (Etempvar _cap tulong)
                   tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
        ((Evar ___stringlit_1 (tarray tschar 8)) :: nil))
      (Sifthenelse (Ebinop Oge (Etempvar _len tulong) (Etempvar _cap tulong)
                     tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))
        Sskip))))
|}.

Definition f_large_and_small := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_len, tulong) :: (_i, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_fits, tint) ::
               (_t'2, (tptr tvoid)) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Sifthenelse (Ebinop Oge (Etempvar _i tint)
                   (Econst_int (Int.repr 0) tint) tint)
      (Sset _t'1
        (Ecast
          (Ebinop Olt (Ecast (Etempvar _i tint) tulong)
            (Etempvar _len tulong) tint) tbool))
      (Sset _t'1 (Econst_int (Int.repr 0) tint)))
    (Sset _fits (Etempvar _t'1 tint)))
  (Ssequence
    (Sifthenelse (Etempvar _fits tint)
      (Ssequence
        (Scall (Some _t'2)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 10) tint) :: nil))
        (Sset _p (Etempvar _t'2 (tptr tvoid))))
      Sskip)
    (Sifthenelse (Etempvar _fits tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_large_equal := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_len, tulong) :: (_cap, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'3, tint) :: (_t'2, tint) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Oeq (Etempvar _len tulong) (Etempvar _cap tulong)
                 tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Sloop
      (Ssequence
        (Ssequence
          (Sifthenelse (Ebinop One (Etempvar _len tulong)
                         (Etempvar _cap tulong) tint)
            (Ssequence
              (Scall (Some _t'3)
                (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
                ((Evar ___stringlit_4 (tarray tschar 8)) :: nil))
              (Sset _t'2 (Ecast (Etempvar _t'3 tint) tbool)))
            (Sset _t'2 (Econst_int (Int.repr 0) tint)))
          (Sifthenelse (Etempvar _t'2 tint) Sskip Sbreak))
        (Scall None
          (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
          ((Evar ___stringlit_1 (tarray tschar 8)) :: nil)))
      Sskip)
    (Sifthenelse (Ebinop Oeq (Etempvar _len tulong) (Etempvar _cap tulong)
                   tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_below_zero := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tlong) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Olt (Etempvar _n tlong) (Econst_int (Int.repr 0) tint)
                 tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Sifthenelse (Ebinop Olt (Etempvar _n tlong) (Econst_int (Int.repr 0) tint)
                 tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_more_than_none := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                 (Econst_int (Int.repr 0) tint) tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Etempvar _n tulong) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Sifthenelse (Etempvar _n tulong)
      (Scall None
        (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)
    (Sifthenelse (Ebinop One (Etempvar _n tulong)
                   (Econst_int (Int.repr 0) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_large_zero := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop One (Etempvar _n tulong)
                 (Econst_int (Int.repr 0) tint) tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Etempvar _n tulong) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Sifthenelse (Etempvar _n tulong)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_large_sum := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_len, tulong) :: (_cap, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt
                 (Ebinop Oadd (Etempvar _len tulong)
                   (Econst_int (Int.repr 1) tint) tulong)
                 (Etempvar _cap tulong) tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Sifthenelse (Ebinop Ogt
                 (Ebinop Oadd (Etempvar _len tulong)
                   (Econst_int (Int.repr 1) tint) tulong)
                 (Etempvar _cap tulong) tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_large_sum_kept := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_len, tulong) :: (_cap, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_need, tulong) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _need
    (Ebinop Oadd (Etempvar _len tulong) (Econst_int (Int.repr 1) tint)
      tulong))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _need tulong) (Etempvar _cap tulong)
                   tint)
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 10) tint) :: nil))
        (Sset _p (Etempvar _t'1 (tptr tvoid))))
      Sskip)
    (Sifthenelse (Ebinop Ogt (Etempvar _need tulong) (Etempvar _cap tulong)
                   tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_large_opposite_sum := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_len, tulong) :: (_more, tulong) :: (_cap, tulong) :: nil);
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
    (Sifthenelse (Ebinop Ole
                   (Ebinop Oadd (Etempvar _len tulong)
                     (Etempvar _more tulong) tulong) (Etempvar _cap tulong)
                   tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
        ((Evar ___stringlit_1 (tarray tschar 8)) :: nil))
      (Sifthenelse (Ebinop Ogt
                     (Ebinop Oadd (Etempvar _len tulong)
                       (Etempvar _more tulong) tulong) (Etempvar _cap tulong)
                     tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))
        Sskip))))
|}.

Definition f_large_product := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: (_size, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'2, (tptr tvoid)) :: (_t'1, tint) ::
               nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Sifthenelse (Etempvar _size tulong)
      (Sset _t'1
        (Ecast
          (Ebinop Ogt (Etempvar _n tulong)
            (Ebinop Odiv (Econst_long (Int64.repr (-1)) tulong)
              (Etempvar _size tulong) tulong) tint) tbool))
      (Sset _t'1 (Econst_int (Int.repr 0) tint)))
    (Sifthenelse (Etempvar _t'1 tint) (Sreturn None) Sskip))
  (Ssequence
    (Sifthenelse (Ebinop Omul (Etempvar _n tulong) (Etempvar _size tulong)
                   tulong)
      (Ssequence
        (Scall (Some _t'2)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Ebinop Omul (Etempvar _n tulong) (Etempvar _size tulong) tulong) ::
           nil))
        (Sset _p (Etempvar _t'2 (tptr tvoid))))
      Sskip)
    (Sifthenelse (Ebinop One
                   (Ebinop Omul (Etempvar _n tulong) (Etempvar _size tulong)
                     tulong) (Econst_int (Int.repr 0) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_large_bits := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Oand (Etempvar _n tulong)
                 (Ebinop Osub (Etempvar _n tulong)
                   (Econst_int (Int.repr 1) tint) tulong) tulong)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Sifthenelse (Ebinop One
                 (Ebinop Oand (Etempvar _n tulong)
                   (Ebinop Osub (Etempvar _n tulong)
                     (Econst_int (Int.repr 1) tint) tulong) tulong)
                 (Econst_int (Int.repr 0) tint) tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_long_difference := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_from, tlong) :: (_to, tlong) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt
                 (Ebinop Osub (Etempvar _to tlong) (Etempvar _from tlong)
                   tlong) (Econst_int (Int.repr 5) tint) tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Sifthenelse (Ebinop Ogt
                 (Ebinop Osub (Etempvar _to tlong) (Etempvar _from tlong)
                   tlong) (Econst_int (Int.repr 5) tint) tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_large_and_shifted := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: (_k, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_big, tint) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Sset _big
    (Ebinop Ogt
      (Ebinop Oadd
        (Ebinop Oshr (Etempvar _n tulong) (Econst_int (Int.repr 3) tint)
          tulong) (Etempvar _k tint) tulong) (Econst_int (Int.repr 9) tint)
      tint))
  (Ssequence
    (Sifthenelse (Etempvar _big tint)
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 10) tint) :: nil))
        (Sset _p (Etempvar _t'1 (tptr tvoid))))
      Sskip)
    (Sifthenelse (Ebinop Ogt
                   (Ebinop Oadd
                     (Ebinop Oshr (Etempvar _n tulong)
                       (Econst_int (Int.repr 3) tint) tulong)
                     (Etempvar _k tint) tulong)
                   (Econst_int (Int.repr 9) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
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
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 5) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 4) tint) tint)
      (Scall None
        (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil)))))
|}.

Definition f_changed := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_on, tint) :: nil);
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
    (Sifthenelse (Etempvar _on tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
          ((Evar ___stringlit_1 (tarray tschar 8)) :: nil))
        (Sset _on (Etempvar _t'2 tint)))
      (Sifthenelse (Eunop Onotbool (Etempvar _on tint) tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))
        Sskip))))
|}.

Definition f_changed_in_loop := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_on, tint) :: (_count, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_i, tint) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 10) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Etempvar _on tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)
    (Ssequence
      (Ssequence
        (Sset _i (Econst_int (Int.repr 0) tint))
        (Sloop
          (Ssequence
            (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                           (Etempvar _count tint) tint)
              Sskip
              Sbreak)
            (Sset _on (Eunop Onotbool (Etempvar _on tint) tint)))
          (Sset _i
            (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
              tint))))
      (Sifthenelse (Eunop Onotbool (Etempvar _on tint) tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))
        Sskip))))
|}.

Definition f_twice := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_on, tint) :: nil);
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
    (Sifthenelse (Etempvar _on tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
        ((Evar ___stringlit_1 (tarray tschar 8)) :: nil))
      (Sifthenelse (Etempvar _on tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))
        Sskip))))
|}.

Definition f_wrong_way := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_on, tint) :: nil);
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
    (Sifthenelse (Etempvar _on tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)
    (Sifthenelse (Etempvar _on tint)
      (Scall None
        (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_leaks_if_off := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_on, tint) :: nil);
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
    (Sifthenelse (Etempvar _on tint)
      (Scall None
        (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)
    (Sifthenelse (Etempvar _on tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_other_large := {|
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
      ((Econst_int (Int.repr 10) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                   (Econst_int (Int.repr 5) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)
    (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                   (Econst_int (Int.repr 4) tint) tint)
      (Scall None
        (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil)))))
|}.

Definition f_large_changed := {|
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
      ((Econst_int (Int.repr 10) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                   (Econst_int (Int.repr 5) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)
    (Ssequence
      (Sset _n
        (Ebinop Osub (Etempvar _n tulong) (Econst_int (Int.repr 1) tint)
          tulong))
      (Sifthenelse (Ebinop Ole (Etempvar _n tulong)
                     (Econst_int (Int.repr 5) tint) tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))
        Sskip))))
|}.

Definition f_other_sum := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_len, tulong) :: (_cap, tulong) :: nil);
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
    (Sifthenelse (Ebinop Ogt
                   (Ebinop Oadd (Etempvar _len tulong)
                     (Econst_int (Int.repr 1) tint) tulong)
                   (Etempvar _cap tulong) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)
    (Sifthenelse (Ebinop Ogt
                   (Ebinop Oadd (Etempvar _len tulong)
                     (Econst_int (Int.repr 2) tint) tulong)
                   (Etempvar _cap tulong) tint)
      (Scall None
        (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil)))))
|}.

Definition f_sum_changed := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_len, tulong) :: (_cap, tulong) :: nil);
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
    (Sifthenelse (Ebinop Ogt
                   (Ebinop Oadd (Etempvar _len tulong)
                     (Econst_int (Int.repr 1) tint) tulong)
                   (Etempvar _cap tulong) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)
    (Ssequence
      (Sset _len
        (Ebinop Oadd (Etempvar _len tulong) (Econst_int (Int.repr 1) tint)
          tulong))
      (Sifthenelse (Ebinop Ole
                     (Ebinop Oadd (Etempvar _len tulong)
                       (Econst_int (Int.repr 1) tint) tulong)
                     (Etempvar _cap tulong) tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))
        Sskip))))
|}.

Definition f_sum_too_large := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_len, tulong) :: (_cap, tulong) :: nil);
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
    (Sifthenelse (Ebinop Ogt
                   (Ebinop Oadd (Etempvar _len tulong)
                     (Econst_int (Int.repr 1) tint) tulong)
                   (Etempvar _cap tulong) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)
    (Sifthenelse (Ebinop Olt (Etempvar _len tulong) (Etempvar _cap tulong)
                   tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_with_sign := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tlong) :: nil);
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
    (Sifthenelse (Ebinop Ogt (Etempvar _n tlong)
                   (Econst_int (Int.repr 0) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)
    (Sifthenelse (Ebinop One (Etempvar _n tlong)
                   (Econst_int (Int.repr 0) tint) tint)
      (Scall None
        (Evar _use (Tfunction ((tptr tschar) :: nil) tint cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil)))))
|}.

Definition f_mixed_signs := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tuint) :: (_limit, tint) :: nil);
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
    (Sifthenelse (Ebinop Ogt (Etempvar _n tuint) (Etempvar _limit tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)
    (Sifthenelse (Ebinop Ole (Ecast (Etempvar _n tuint) tint)
                   (Etempvar _limit tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_main := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None (Evar _same_flag (Tfunction (tint :: nil) tvoid cc_default))
      ((Econst_int (Int.repr 1) tint) :: nil))
    (Ssequence
      (Scall None
        (Evar _same_number (Tfunction (tint :: nil) tvoid cc_default))
        ((Econst_int (Int.repr 7) tint) :: nil))
      (Ssequence
        (Scall None
          (Evar _opposite (Tfunction (tint :: nil) tvoid cc_default))
          ((Econst_int (Int.repr 3) tint) :: nil))
        (Ssequence
          (Scall None
            (Evar _both (Tfunction (tint :: tint :: nil) tvoid cc_default))
            ((Econst_int (Int.repr 1) tint) ::
             (Econst_int (Int.repr 3) tint) :: nil))
          (Ssequence
            (Scall None
              (Evar _loop_between (Tfunction (tint :: tint :: nil) tvoid
                                    cc_default))
              ((Econst_int (Int.repr 1) tint) ::
               (Econst_int (Int.repr 3) tint) :: nil))
            (Ssequence
              (Scall None
                (Evar _switch_between (Tfunction (tint :: tint :: nil) tvoid
                                        cc_default))
                ((Eunop Oneg (Econst_int (Int.repr 1) tint) tint) ::
                 (Econst_int (Int.repr 2) tint) :: nil))
              (Ssequence
                (Scall None
                  (Evar _remembers (Tfunction (tint :: nil) tvoid cc_default))
                  ((Econst_int (Int.repr 5) tint) :: nil))
                (Ssequence
                  (Scall None
                    (Evar _copy_of_flag (Tfunction (tint :: nil) tvoid
                                          cc_default))
                    ((Econst_int (Int.repr 1) tint) :: nil))
                  (Ssequence
                    (Scall None
                      (Evar _other_pointer (Tfunction ((tptr tschar) :: nil)
                                             tvoid cc_default))
                      ((Evar ___stringlit_5 (tarray tschar 2)) :: nil))
                    (Ssequence
                      (Scall None
                        (Evar _flag_bits (Tfunction (tint :: nil) tvoid
                                           cc_default))
                        ((Econst_int (Int.repr 4) tint) :: nil))
                      (Ssequence
                        (Scall None
                          (Evar _large_number (Tfunction (tulong :: nil)
                                                tvoid cc_default))
                          ((Econst_int (Int.repr 9) tint) :: nil))
                        (Ssequence
                          (Scall None
                            (Evar _large_opposite (Tfunction
                                                    (tulong :: tulong :: nil)
                                                    tvoid cc_default))
                            ((Econst_int (Int.repr 1) tint) ::
                             (Econst_int (Int.repr 2) tint) :: nil))
                          (Ssequence
                            (Scall None
                              (Evar _large_and_small (Tfunction
                                                       (tulong :: tint ::
                                                        nil) tvoid
                                                       cc_default))
                              ((Econst_int (Int.repr 3) tint) ::
                               (Econst_int (Int.repr 2) tint) :: nil))
                            (Ssequence
                              (Scall None
                                (Evar _large_equal (Tfunction
                                                     (tulong :: tulong ::
                                                      nil) tvoid cc_default))
                                ((Econst_int (Int.repr 2) tint) ::
                                 (Econst_int (Int.repr 2) tint) :: nil))
                              (Ssequence
                                (Scall None
                                  (Evar _below_zero (Tfunction (tlong :: nil)
                                                      tvoid cc_default))
                                  ((Eunop Oneg (Econst_int (Int.repr 1) tint)
                                     tint) :: nil))
                                (Ssequence
                                  (Scall None
                                    (Evar _more_than_none (Tfunction
                                                            (tulong :: nil)
                                                            tvoid cc_default))
                                    ((Econst_int (Int.repr 3) tint) :: nil))
                                  (Ssequence
                                    (Scall None
                                      (Evar _large_zero (Tfunction
                                                          (tulong :: nil)
                                                          tvoid cc_default))
                                      ((Econst_int (Int.repr 9) tint) :: nil))
                                    (Ssequence
                                      (Scall None
                                        (Evar _leaks_if_off (Tfunction
                                                              (tint :: nil)
                                                              tvoid
                                                              cc_default))
                                        ((Econst_int (Int.repr 0) tint) ::
                                         nil))
                                      (Ssequence
                                        (Scall None
                                          (Evar _large_sum (Tfunction
                                                             (tulong ::
                                                              tulong :: nil)
                                                             tvoid
                                                             cc_default))
                                          ((Econst_int (Int.repr 1) tint) ::
                                           (Econst_int (Int.repr 1) tint) ::
                                           nil))
                                        (Ssequence
                                          (Scall None
                                            (Evar _large_sum_kept (Tfunction
                                                                    (tulong ::
                                                                    tulong ::
                                                                    nil)
                                                                    tvoid
                                                                    cc_default))
                                            ((Econst_int (Int.repr 1) tint) ::
                                             (Econst_int (Int.repr 1) tint) ::
                                             nil))
                                          (Ssequence
                                            (Scall None
                                              (Evar _large_opposite_sum 
                                              (Tfunction
                                                (tulong :: tulong ::
                                                 tulong :: nil) tvoid
                                                cc_default))
                                              ((Econst_int (Int.repr 1) tint) ::
                                               (Econst_int (Int.repr 2) tint) ::
                                               (Econst_int (Int.repr 3) tint) ::
                                               nil))
                                            (Ssequence
                                              (Scall None
                                                (Evar _large_product 
                                                (Tfunction
                                                  (tulong :: tulong :: nil)
                                                  tvoid cc_default))
                                                ((Econst_int (Int.repr 2) tint) ::
                                                 (Econst_int (Int.repr 3) tint) ::
                                                 nil))
                                              (Ssequence
                                                (Scall None
                                                  (Evar _large_bits (Tfunction
                                                                    (tulong ::
                                                                    nil)
                                                                    tvoid
                                                                    cc_default))
                                                  ((Econst_int (Int.repr 6) tint) ::
                                                   nil))
                                                (Ssequence
                                                  (Scall None
                                                    (Evar _long_difference 
                                                    (Tfunction
                                                      (tlong :: tlong :: nil)
                                                      tvoid cc_default))
                                                    ((Econst_int (Int.repr 1) tint) ::
                                                     (Econst_int (Int.repr 9) tint) ::
                                                     nil))
                                                  (Ssequence
                                                    (Scall None
                                                      (Evar _large_and_shifted 
                                                      (Tfunction
                                                        (tulong :: tint ::
                                                         nil) tvoid
                                                        cc_default))
                                                      ((Econst_int (Int.repr 80) tint) ::
                                                       (Econst_int (Int.repr 1) tint) ::
                                                       nil))
                                                    (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))))))))))))))))))))))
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
     cc_default)) :: (___stringlit_3, Gvar v___stringlit_3) ::
 (___stringlit_5, Gvar v___stringlit_5) ::
 (___stringlit_2, Gvar v___stringlit_2) ::
 (___stringlit_4, Gvar v___stringlit_4) ::
 (___stringlit_1, Gvar v___stringlit_1) ::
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
 (_same_flag, Gfun(Internal f_same_flag)) ::
 (_same_number, Gfun(Internal f_same_number)) ::
 (_opposite, Gfun(Internal f_opposite)) :: (_both, Gfun(Internal f_both)) ::
 (_loop_between, Gfun(Internal f_loop_between)) ::
 (_switch_between, Gfun(Internal f_switch_between)) ::
 (_remembers, Gfun(Internal f_remembers)) ::
 (_copy_of_flag, Gfun(Internal f_copy_of_flag)) ::
 (_other_pointer, Gfun(Internal f_other_pointer)) ::
 (_flag_bits, Gfun(Internal f_flag_bits)) ::
 (_large_number, Gfun(Internal f_large_number)) ::
 (_large_opposite, Gfun(Internal f_large_opposite)) ::
 (_large_and_small, Gfun(Internal f_large_and_small)) ::
 (_large_equal, Gfun(Internal f_large_equal)) ::
 (_below_zero, Gfun(Internal f_below_zero)) ::
 (_more_than_none, Gfun(Internal f_more_than_none)) ::
 (_large_zero, Gfun(Internal f_large_zero)) ::
 (_large_sum, Gfun(Internal f_large_sum)) ::
 (_large_sum_kept, Gfun(Internal f_large_sum_kept)) ::
 (_large_opposite_sum, Gfun(Internal f_large_opposite_sum)) ::
 (_large_product, Gfun(Internal f_large_product)) ::
 (_large_bits, Gfun(Internal f_large_bits)) ::
 (_long_difference, Gfun(Internal f_long_difference)) ::
 (_large_and_shifted, Gfun(Internal f_large_and_shifted)) ::
 (_other_number, Gfun(Internal f_other_number)) ::
 (_changed, Gfun(Internal f_changed)) ::
 (_changed_in_loop, Gfun(Internal f_changed_in_loop)) ::
 (_twice, Gfun(Internal f_twice)) ::
 (_wrong_way, Gfun(Internal f_wrong_way)) ::
 (_leaks_if_off, Gfun(Internal f_leaks_if_off)) ::
 (_other_large, Gfun(Internal f_other_large)) ::
 (_large_changed, Gfun(Internal f_large_changed)) ::
 (_other_sum, Gfun(Internal f_other_sum)) ::
 (_sum_changed, Gfun(Internal f_sum_changed)) ::
 (_sum_too_large, Gfun(Internal f_sum_too_large)) ::
 (_with_sign, Gfun(Internal f_with_sign)) ::
 (_mixed_signs, Gfun(Internal f_mixed_signs)) ::
 (_main, Gfun(Internal f_main)) :: nil).

Definition public_idents : list ident :=
(_main :: _mixed_signs :: _with_sign :: _sum_too_large :: _sum_changed ::
 _other_sum :: _large_changed :: _other_large :: _leaks_if_off ::
 _wrong_way :: _twice :: _changed_in_loop :: _changed :: _other_number ::
 _large_and_shifted :: _long_difference :: _large_bits :: _large_product ::
 _large_opposite_sum :: _large_sum_kept :: _large_sum :: _large_zero ::
 _more_than_none :: _below_zero :: _large_equal :: _large_and_small ::
 _large_opposite :: _large_number :: _flag_bits :: _other_pointer ::
 _copy_of_flag :: _remembers :: _switch_between :: _loop_between :: _both ::
 _opposite :: _same_number :: _same_flag :: _use :: _free :: _malloc ::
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


