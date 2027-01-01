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
  Definition source_file := "read_flags.c".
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
Definition _bad_owns : ident := $"bad_owns".
Definition _bad_unset : ident := $"bad_unset".
Definition _d : ident := $"d".
Definition _free : ident := $"free".
Definition _h : ident := $"h".
Definition _has_data : ident := $"has_data".
Definition _leak_case : ident := $"leak_case".
Definition _leak_later : ident := $"leak_later".
Definition _leak_owns : ident := $"leak_owns".
Definition _leak_zero : ident := $"leak_zero".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _n : ident := $"n".
Definition _o : ident := $"o".
Definition _ok_has_data : ident := $"ok_has_data".
Definition _ok_not : ident := $"ok_not".
Definition _ok_number : ident := $"ok_number".
Definition _ok_one : ident := $"ok_one".
Definition _ok_owns : ident := $"ok_owns".
Definition _ok_owns_bool : ident := $"ok_owns_bool".
Definition _ok_owns_by_if : ident := $"ok_owns_by_if".
Definition _ok_owns_not_0 : ident := $"ok_owns_not_0".
Definition _ok_switch : ident := $"ok_switch".
Definition _ok_switch_default : ident := $"ok_switch_default".
Definition _ok_switch_field : ident := $"ok_switch_field".
Definition _ok_switch_variable : ident := $"ok_switch_variable".
Definition _ok_twice : ident := $"ok_twice".
Definition _ok_var : ident := $"ok_var".
Definition _owns : ident := $"owns".
Definition _owns_bool : ident := $"owns_bool".
Definition _owns_by_if : ident := $"owns_by_if".
Definition _owns_not_0 : ident := $"owns_not_0".
Definition _p : ident := $"p".
Definition _s : ident := $"s".
Definition _t : ident := $"t".
Definition _t__1 : ident := $"t__1".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.

Definition f_owns := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _t noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sreturn (Some (Efield
                 (Ederef (Etempvar _s (tptr (Tstruct _t noattr)))
                   (Tstruct _t noattr)) _o tint)))
|}.

Definition f_owns_not_0 := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _t noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sreturn (Some (Ebinop One
                 (Efield
                   (Ederef (Etempvar _s (tptr (Tstruct _t noattr)))
                     (Tstruct _t noattr)) _o tint)
                 (Econst_int (Int.repr 0) tint) tint)))
|}.

Definition f_owns_by_if := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _t noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sifthenelse (Efield
                 (Ederef (Etempvar _s (tptr (Tstruct _t noattr)))
                   (Tstruct _t noattr)) _o tint)
    (Sreturn (Some (Econst_int (Int.repr 1) tint)))
    Sskip)
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition f_has_data := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _t noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sreturn (Some (Ebinop One
                 (Efield
                   (Ederef (Etempvar _s (tptr (Tstruct _t noattr)))
                     (Tstruct _t noattr)) _d (tptr tschar))
                 (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)))
|}.

Definition f_owns_bool := {|
  fn_return := tbool;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _t noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sreturn (Some (Efield
                 (Ederef (Etempvar _s (tptr (Tstruct _t noattr)))
                   (Tstruct _t noattr)) _o tint)))
|}.

Definition f_ok_var := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: nil);
  fn_temps := ((_t__1, tint) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 4) tint) :: nil))
          (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
            (Etempvar _t'1 (tptr tvoid))))
        (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
          (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sset _t__1 (Efield (Evar _h (Tstruct _t noattr)) _o tint))
      (Ssequence
        (Sifthenelse (Etempvar _t__1 tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar)) :: nil))
          Sskip)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_ok_owns := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: nil);
  fn_temps := ((_t'2, tint) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 4) tint) :: nil))
          (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
            (Etempvar _t'1 (tptr tvoid))))
        (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
          (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _owns (Tfunction ((tptr (Tstruct _t noattr)) :: nil) tint
                        cc_default))
          ((Eaddrof (Evar _h (Tstruct _t noattr)) (tptr (Tstruct _t noattr))) ::
           nil))
        (Sifthenelse (Etempvar _t'2 tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar)) :: nil))
          Sskip))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_ok_owns_not_0 := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: nil);
  fn_temps := ((_t'2, tint) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 4) tint) :: nil))
          (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
            (Etempvar _t'1 (tptr tvoid))))
        (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
          (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _owns_not_0 (Tfunction ((tptr (Tstruct _t noattr)) :: nil)
                              tint cc_default))
          ((Eaddrof (Evar _h (Tstruct _t noattr)) (tptr (Tstruct _t noattr))) ::
           nil))
        (Sifthenelse (Etempvar _t'2 tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar)) :: nil))
          Sskip))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_ok_not := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: nil);
  fn_temps := ((_t'2, tint) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 4) tint) :: nil))
          (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
            (Etempvar _t'1 (tptr tvoid))))
        (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
          (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _owns (Tfunction ((tptr (Tstruct _t noattr)) :: nil) tint
                        cc_default))
          ((Eaddrof (Evar _h (Tstruct _t noattr)) (tptr (Tstruct _t noattr))) ::
           nil))
        (Sifthenelse (Eunop Onotbool (Etempvar _t'2 tint) tint)
          (Sreturn (Some (Econst_int (Int.repr 0) tint)))
          Sskip))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar)) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_ok_owns_by_if := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: nil);
  fn_temps := ((_t'2, tint) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 4) tint) :: nil))
          (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
            (Etempvar _t'1 (tptr tvoid))))
        (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
          (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _owns_by_if (Tfunction ((tptr (Tstruct _t noattr)) :: nil)
                              tint cc_default))
          ((Eaddrof (Evar _h (Tstruct _t noattr)) (tptr (Tstruct _t noattr))) ::
           nil))
        (Sifthenelse (Etempvar _t'2 tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar)) :: nil))
          Sskip))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_ok_has_data := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: nil);
  fn_temps := ((_t'2, tint) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 4) tint) :: nil))
        (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
          (Etempvar _t'1 (tptr tvoid))))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _has_data (Tfunction ((tptr (Tstruct _t noattr)) :: nil) tint
                            cc_default))
          ((Eaddrof (Evar _h (Tstruct _t noattr)) (tptr (Tstruct _t noattr))) ::
           nil))
        (Sifthenelse (Etempvar _t'2 tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar)) :: nil))
          Sskip))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_ok_owns_bool := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: nil);
  fn_temps := ((_t'2, tbool) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 4) tint) :: nil))
          (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
            (Etempvar _t'1 (tptr tvoid))))
        (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
          (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _owns_bool (Tfunction ((tptr (Tstruct _t noattr)) :: nil)
                             tbool cc_default))
          ((Eaddrof (Evar _h (Tstruct _t noattr)) (tptr (Tstruct _t noattr))) ::
           nil))
        (Sifthenelse (Etempvar _t'2 tbool)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar)) :: nil))
          Sskip))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_ok_twice := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _t noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'3, tint) :: (_t'2, tint) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _p (Ecast (Econst_int (Int.repr 0) tint) (tptr tschar)))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _owns (Tfunction ((tptr (Tstruct _t noattr)) :: nil) tint
                      cc_default))
        ((Etempvar _s (tptr (Tstruct _t noattr))) :: nil))
      (Sifthenelse (Etempvar _t'2 tint)
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 4) tint) :: nil))
          (Sset _p (Etempvar _t'1 (tptr tvoid))))
        Sskip))
    (Ssequence
      (Ssequence
        (Scall (Some _t'3)
          (Evar _owns (Tfunction ((tptr (Tstruct _t noattr)) :: nil) tint
                        cc_default))
          ((Etempvar _s (tptr (Tstruct _t noattr))) :: nil))
        (Sifthenelse (Etempvar _t'3 tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _p (tptr tschar)) :: nil))
          Sskip))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_ok_switch := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: nil);
  fn_temps := ((_t__1, tint) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 4) tint) :: nil))
          (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
            (Etempvar _t'1 (tptr tvoid))))
        (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
          (Econst_int (Int.repr 2) tint)))
      Sskip)
    (Ssequence
      (Sset _t__1 (Efield (Evar _h (Tstruct _t noattr)) _o tint))
      (Ssequence
        (Sswitch (Etempvar _t__1 tint)
          (LScons (Some 2)
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar)) ::
               nil))
            LSnil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_ok_one := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: nil);
  fn_temps := ((_t'2, tint) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 4) tint) :: nil))
    (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
      (Econst_int (Int.repr 1) tint))
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _owns (Tfunction ((tptr (Tstruct _t noattr)) :: nil) tint
                        cc_default))
          ((Eaddrof (Evar _h (Tstruct _t noattr)) (tptr (Tstruct _t noattr))) ::
           nil))
        (Sifthenelse (Etempvar _t'2 tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar)) :: nil))
          Sskip))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_ok_switch_field := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 4) tint) :: nil))
          (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
            (Etempvar _t'1 (tptr tvoid))))
        (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
          (Econst_int (Int.repr 2) tint)))
      Sskip)
    (Ssequence
      (Sswitch (Efield (Evar _h (Tstruct _t noattr)) _o tint)
        (LScons (Some 2)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar)) :: nil))
          LSnil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_ok_number := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: nil);
  fn_temps := ((_t__1, tint) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 4) tint) :: nil))
          (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
            (Etempvar _t'1 (tptr tvoid))))
        (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
          (Econst_int (Int.repr 2) tint)))
      Sskip)
    (Ssequence
      (Sset _t__1 (Efield (Evar _h (Tstruct _t noattr)) _o tint))
      (Ssequence
        (Sifthenelse (Ebinop Oeq (Etempvar _t__1 tint)
                       (Econst_int (Int.repr 2) tint) tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar)) :: nil))
          Sskip)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_ok_switch_default := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: nil);
  fn_temps := ((_t__1, tint) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 4) tint) :: nil))
          (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
            (Etempvar _t'1 (tptr tvoid))))
        (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
          (Econst_int (Int.repr 2) tint)))
      Sskip)
    (Ssequence
      (Sset _t__1 (Efield (Evar _h (Tstruct _t noattr)) _o tint))
      (Ssequence
        (Sswitch (Etempvar _t__1 tint)
          (LScons (Some 2)
            (Ssequence
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar)) ::
                 nil))
              Sbreak)
            (LScons None Sbreak LSnil)))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_ok_switch_variable := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_o, tint) :: (_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Sset _o (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 4) tint) :: nil))
          (Sset _p (Etempvar _t'1 (tptr tvoid))))
        (Sset _o (Econst_int (Int.repr 2) tint)))
      Sskip)
    (Ssequence
      (Sswitch (Etempvar _o tint)
        (LScons (Some 2)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _p (tptr tschar)) :: nil))
          LSnil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_leak_owns := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: nil);
  fn_temps := ((_t'2, tint) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 4) tint) :: nil))
          (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
            (Etempvar _t'1 (tptr tvoid))))
        (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
          (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _owns (Tfunction ((tptr (Tstruct _t noattr)) :: nil) tint
                        cc_default))
          ((Eaddrof (Evar _h (Tstruct _t noattr)) (tptr (Tstruct _t noattr))) ::
           nil))
        (Sifthenelse (Eunop Onotbool (Etempvar _t'2 tint) tint)
          (Sreturn (Some (Econst_int (Int.repr 1) tint)))
          Sskip))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_leak_later := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: nil);
  fn_temps := ((_t__1, tint) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sset _t__1 (Efield (Evar _h (Tstruct _t noattr)) _o tint))
    (Ssequence
      (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                     (Econst_int (Int.repr 2) tint) tint)
        (Ssequence
          (Ssequence
            (Scall (Some _t'1)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default))
              ((Econst_int (Int.repr 4) tint) :: nil))
            (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
              (Etempvar _t'1 (tptr tvoid))))
          (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
            (Econst_int (Int.repr 1) tint)))
        Sskip)
      (Ssequence
        (Sifthenelse (Etempvar _t__1 tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar)) :: nil))
          Sskip)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_leak_zero := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: nil);
  fn_temps := ((_t'2, tint) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 4) tint) :: nil))
    (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
      (Econst_int (Int.repr 1) tint))
    (Ssequence
      (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
        (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Ssequence
          (Scall (Some _t'2)
            (Evar _owns (Tfunction ((tptr (Tstruct _t noattr)) :: nil) tint
                          cc_default))
            ((Eaddrof (Evar _h (Tstruct _t noattr))
               (tptr (Tstruct _t noattr))) :: nil))
          (Sifthenelse (Etempvar _t'2 tint)
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar)) ::
               nil))
            Sskip))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_bad_owns := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: nil);
  fn_temps := ((_t'2, tint) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 4) tint) :: nil))
      (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    (Ssequence
      (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                     (Econst_int (Int.repr 2) tint) tint)
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar)) :: nil))
          (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
            (Econst_int (Int.repr 1) tint)))
        Sskip)
      (Ssequence
        (Ssequence
          (Scall (Some _t'2)
            (Evar _owns (Tfunction ((tptr (Tstruct _t noattr)) :: nil) tint
                          cc_default))
            ((Eaddrof (Evar _h (Tstruct _t noattr))
               (tptr (Tstruct _t noattr))) :: nil))
          (Sifthenelse (Etempvar _t'2 tint)
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar)) ::
               nil))
            Sskip))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_leak_case := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: nil);
  fn_temps := ((_t__1, tint) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 4) tint) :: nil))
          (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
            (Etempvar _t'1 (tptr tvoid))))
        (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
          (Econst_int (Int.repr 2) tint)))
      Sskip)
    (Ssequence
      (Sset _t__1 (Efield (Evar _h (Tstruct _t noattr)) _o tint))
      (Ssequence
        (Sswitch (Etempvar _t__1 tint)
          (LScons (Some 1)
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar)) ::
               nil))
            LSnil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_bad_unset := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: nil);
  fn_temps := ((_t__1, tint) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
    (Econst_int (Int.repr 1) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 4) tint) :: nil))
          (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
            (Etempvar _t'1 (tptr tvoid))))
        (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
          (Econst_int (Int.repr 2) tint)))
      Sskip)
    (Ssequence
      (Sset _t__1 (Efield (Evar _h (Tstruct _t noattr)) _o tint))
      (Ssequence
        (Sswitch (Etempvar _t__1 tint)
          (LScons (Some 1)
            Sskip
            (LScons (Some 2)
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar)) ::
                 nil))
              LSnil)))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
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
(Composite _t Struct
   (Member_plain _d (tptr tschar) :: Member_plain _o tint :: nil)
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
 (_free, Gfun(External EF_free ((tptr tvoid) :: nil) tvoid cc_default)) ::
 (_owns, Gfun(Internal f_owns)) ::
 (_owns_not_0, Gfun(Internal f_owns_not_0)) ::
 (_owns_by_if, Gfun(Internal f_owns_by_if)) ::
 (_has_data, Gfun(Internal f_has_data)) ::
 (_owns_bool, Gfun(Internal f_owns_bool)) ::
 (_ok_var, Gfun(Internal f_ok_var)) ::
 (_ok_owns, Gfun(Internal f_ok_owns)) ::
 (_ok_owns_not_0, Gfun(Internal f_ok_owns_not_0)) ::
 (_ok_not, Gfun(Internal f_ok_not)) ::
 (_ok_owns_by_if, Gfun(Internal f_ok_owns_by_if)) ::
 (_ok_has_data, Gfun(Internal f_ok_has_data)) ::
 (_ok_owns_bool, Gfun(Internal f_ok_owns_bool)) ::
 (_ok_twice, Gfun(Internal f_ok_twice)) ::
 (_ok_switch, Gfun(Internal f_ok_switch)) ::
 (_ok_one, Gfun(Internal f_ok_one)) ::
 (_ok_switch_field, Gfun(Internal f_ok_switch_field)) ::
 (_ok_number, Gfun(Internal f_ok_number)) ::
 (_ok_switch_default, Gfun(Internal f_ok_switch_default)) ::
 (_ok_switch_variable, Gfun(Internal f_ok_switch_variable)) ::
 (_leak_owns, Gfun(Internal f_leak_owns)) ::
 (_leak_later, Gfun(Internal f_leak_later)) ::
 (_leak_zero, Gfun(Internal f_leak_zero)) ::
 (_bad_owns, Gfun(Internal f_bad_owns)) ::
 (_leak_case, Gfun(Internal f_leak_case)) ::
 (_bad_unset, Gfun(Internal f_bad_unset)) ::
 (_main, Gfun(Internal f_main)) :: nil).

Definition public_idents : list ident :=
(_main :: _bad_unset :: _leak_case :: _bad_owns :: _leak_zero ::
 _leak_later :: _leak_owns :: _ok_switch_variable :: _ok_switch_default ::
 _ok_number :: _ok_switch_field :: _ok_one :: _ok_switch :: _ok_twice ::
 _ok_owns_bool :: _ok_has_data :: _ok_owns_by_if :: _ok_not ::
 _ok_owns_not_0 :: _ok_owns :: _ok_var :: _free :: _malloc ::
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


