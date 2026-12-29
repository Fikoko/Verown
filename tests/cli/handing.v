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
  Definition source_file := "handing.c".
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
Definition __res : ident := $"_res".
Definition __res__1 : ident := $"_res__1".
Definition _age : ident := $"age".
Definition _count : ident := $"count".
Definition _free : ident := $"free".
Definition _i : ident := $"i".
Definition _late : ident := $"late".
Definition _late_second : ident := $"late_second".
Definition _leak_cleared : ident := $"leak_cleared".
Definition _leak_early : ident := $"leak_early".
Definition _leak_kept : ident := $"leak_kept".
Definition _leak_moved : ident := $"leak_moved".
Definition _leak_other : ident := $"leak_other".
Definition _leak_overwritten : ident := $"leak_overwritten".
Definition _leak_replaced : ident := $"leak_replaced".
Definition _leak_twice : ident := $"leak_twice".
Definition _letter : ident := $"letter".
Definition _main : ident := $"main".
Definition _make : ident := $"make".
Definition _malloc : ident := $"malloc".
Definition _n : ident := $"n".
Definition _name : ident := $"name".
Definition _new_text : ident := $"new_text".
Definition _ok_between : ident := $"ok_between".
Definition _ok_copied : ident := $"ok_copied".
Definition _ok_filled : ident := $"ok_filled".
Definition _ok_loop : ident := $"ok_loop".
Definition _ok_passed : ident := $"ok_passed".
Definition _ok_read : ident := $"ok_read".
Definition _ok_returned : ident := $"ok_returned".
Definition _person : ident := $"person".
Definition _s : ident := $"s".
Definition _t : ident := $"t".
Definition _take : ident := $"take".
Definition _text : ident := $"text".
Definition _title : ident := $"title".
Definition _x : ident := $"x".
Definition _y : ident := $"y".
Definition _z : ident := $"z".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.

Definition v___stringlit_1 := {|
  gvar_info := (tarray tschar 6);
  gvar_init := (Init_int8 (Int.repr 104) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 108) :: Init_int8 (Int.repr 108) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition f_new_text := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall (Some _t'1)
    (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
    ((Ebinop Oadd (Etempvar _n tint) (Econst_int (Int.repr 1) tint) tint) ::
     nil))
  (Sreturn (Some (Etempvar _t'1 (tptr tvoid)))))
|}.

Definition f_take := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
  ((Etempvar _s (tptr tschar)) :: nil))
|}.

Definition f_make := {|
  fn_return := tvoid;
  fn_callconv := {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|};
  fn_params := ((__res, (tptr (Tstruct _person noattr))) :: nil);
  fn_vars := ((_x, (Tstruct _person noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sassign (Efield (Evar _x (Tstruct _person noattr)) _name (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sassign (Efield (Evar _x (Tstruct _person noattr)) _age tint)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sassign
        (Ederef (Etempvar __res (tptr (Tstruct _person noattr)))
          (Tstruct _person noattr)) (Evar _x (Tstruct _person noattr)))
      (Sreturn None))))
|}.

Definition f_count := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sreturn (Some (Ebinop Oadd (Etempvar _n tint) (Econst_int (Int.repr 1) tint)
                 tint)))
|}.

Definition f_ok_returned := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_x, (Tstruct _person noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _new_text (Tfunction (tint :: nil) (tptr tschar) cc_default))
      ((Etempvar _n tint) :: nil))
    (Sassign (Efield (Evar _x (Tstruct _person noattr)) _name (tptr tschar))
      (Etempvar _t'1 (tptr tschar))))
  (Ssequence
    (Sassign (Efield (Evar _x (Tstruct _person noattr)) _age tint)
      (Etempvar _n tint))
    (Sreturn (Some (Efield (Evar _x (Tstruct _person noattr)) _name
                     (tptr tschar))))))
|}.

Definition f_ok_read := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_x, (Tstruct _person noattr)) :: nil);
  fn_temps := ((_t, (tptr tschar)) :: (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _new_text (Tfunction (tint :: nil) (tptr tschar) cc_default))
      ((Etempvar _n tint) :: nil))
    (Sassign (Efield (Evar _x (Tstruct _person noattr)) _name (tptr tschar))
      (Etempvar _t'1 (tptr tschar))))
  (Ssequence
    (Sset _t (Efield (Evar _x (Tstruct _person noattr)) _name (tptr tschar)))
    (Ssequence
      (Sifthenelse (Etempvar _t (tptr tschar))
        (Sassign
          (Ederef
            (Ebinop Oadd (Etempvar _t (tptr tschar))
              (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
          (Econst_int (Int.repr 0) tint))
        Sskip)
      (Sreturn (Some (Etempvar _t (tptr tschar)))))))
|}.

Definition f_ok_passed := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_x, (Tstruct _person noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _new_text (Tfunction (tint :: nil) (tptr tschar) cc_default))
      ((Etempvar _n tint) :: nil))
    (Sassign (Efield (Evar _x (Tstruct _person noattr)) _name (tptr tschar))
      (Etempvar _t'1 (tptr tschar))))
  (Scall None
    (Evar _take (Tfunction ((tptr tschar) :: nil) tvoid cc_default))
    ((Efield (Evar _x (Tstruct _person noattr)) _name (tptr tschar)) :: nil)))
|}.

Definition f_ok_copied := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_x, (Tstruct _letter noattr)) ::
              (_y, (Tstruct _letter noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _new_text (Tfunction (tint :: nil) (tptr tschar) cc_default))
      ((Etempvar _n tint) :: nil))
    (Sassign (Efield (Evar _x (Tstruct _letter noattr)) _text (tptr tschar))
      (Etempvar _t'1 (tptr tschar))))
  (Ssequence
    (Sassign (Efield (Evar _x (Tstruct _letter noattr)) _title (tptr tschar))
      (Evar ___stringlit_1 (tarray tschar 6)))
    (Ssequence
      (Sassign (Evar _y (Tstruct _letter noattr))
        (Evar _x (Tstruct _letter noattr)))
      (Sreturn (Some (Efield (Evar _y (Tstruct _letter noattr)) _text
                       (tptr tschar)))))))
|}.

Definition f_ok_filled := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_x, (Tstruct _person noattr)) ::
              (__res, (Tstruct _person noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _make (Tfunction ((tptr (Tstruct _person noattr)) :: nil) tvoid
                    {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct _person noattr))
         (tptr (Tstruct _person noattr))) :: nil))
    (Sassign (Evar _x (Tstruct _person noattr))
      (Evar __res (Tstruct _person noattr))))
  (Sreturn (Some (Efield (Evar _x (Tstruct _person noattr)) _name
                   (tptr tschar)))))
|}.

Definition f_ok_between := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_x, (Tstruct _person noattr)) ::
              (_z, (Tstruct _person noattr)) :: nil);
  fn_temps := ((_t'3, (tptr tschar)) :: (_t'2, tint) ::
               (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _new_text (Tfunction (tint :: nil) (tptr tschar) cc_default))
      ((Etempvar _n tint) :: nil))
    (Sassign (Efield (Evar _x (Tstruct _person noattr)) _name (tptr tschar))
      (Etempvar _t'1 (tptr tschar))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _count (Tfunction (tint :: nil) tint cc_default))
        ((Etempvar _n tint) :: nil))
      (Sassign (Efield (Evar _x (Tstruct _person noattr)) _age tint)
        (Etempvar _t'2 tint)))
    (Ssequence
      (Ssequence
        (Scall (Some _t'3)
          (Evar _new_text (Tfunction (tint :: nil) (tptr tschar) cc_default))
          ((Etempvar _n tint) :: nil))
        (Sassign
          (Efield (Evar _z (Tstruct _person noattr)) _name (tptr tschar))
          (Etempvar _t'3 (tptr tschar))))
      (Ssequence
        (Scall None
          (Evar _take (Tfunction ((tptr tschar) :: nil) tvoid cc_default))
          ((Efield (Evar _z (Tstruct _person noattr)) _name (tptr tschar)) ::
           nil))
        (Sreturn (Some (Efield (Evar _x (Tstruct _person noattr)) _name
                         (tptr tschar))))))))
|}.

Definition f_ok_loop := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_x, (Tstruct _person noattr)) :: nil);
  fn_temps := ((_i, tint) :: (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _new_text (Tfunction (tint :: nil) (tptr tschar) cc_default))
      ((Etempvar _n tint) :: nil))
    (Sassign (Efield (Evar _x (Tstruct _person noattr)) _name (tptr tschar))
      (Etempvar _t'1 (tptr tschar))))
  (Ssequence
    (Ssequence
      (Sset _i (Econst_int (Int.repr 0) tint))
      (Sloop
        (Ssequence
          (Sifthenelse (Ebinop Olt (Etempvar _i tint) (Etempvar _n tint)
                         tint)
            Sskip
            Sbreak)
          (Sassign (Efield (Evar _x (Tstruct _person noattr)) _age tint)
            (Etempvar _i tint)))
        (Sset _i
          (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
            tint))))
    (Sreturn (Some (Efield (Evar _x (Tstruct _person noattr)) _name
                     (tptr tschar))))))
|}.

Definition f_late_second := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_x, (Tstruct _late noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _new_text (Tfunction (tint :: nil) (tptr tschar) cc_default))
      ((Etempvar _n tint) :: nil))
    (Sassign (Efield (Evar _x (Tstruct _late noattr)) _name (tptr tschar))
      (Etempvar _t'1 (tptr tschar))))
  (Sreturn (Some (Efield (Evar _x (Tstruct _late noattr)) _name
                   (tptr tschar)))))
|}.

Definition f_leak_cleared := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_x, (Tstruct _person noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _new_text (Tfunction (tint :: nil) (tptr tschar) cc_default))
      ((Etempvar _n tint) :: nil))
    (Sassign (Efield (Evar _x (Tstruct _person noattr)) _name (tptr tschar))
      (Etempvar _t'1 (tptr tschar))))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 5) tint) tint)
      (Sassign
        (Efield (Evar _x (Tstruct _person noattr)) _name (tptr tschar))
        (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
      Sskip)
    (Sreturn (Some (Efield (Evar _x (Tstruct _person noattr)) _name
                     (tptr tschar))))))
|}.

Definition f_leak_replaced := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_x, (Tstruct _person noattr)) :: nil);
  fn_temps := ((_t'2, (tptr tschar)) :: (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _new_text (Tfunction (tint :: nil) (tptr tschar) cc_default))
      ((Etempvar _n tint) :: nil))
    (Sassign (Efield (Evar _x (Tstruct _person noattr)) _name (tptr tschar))
      (Etempvar _t'1 (tptr tschar))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _new_text (Tfunction (tint :: nil) (tptr tschar) cc_default))
        ((Etempvar _n tint) :: nil))
      (Sassign
        (Efield (Evar _x (Tstruct _person noattr)) _name (tptr tschar))
        (Etempvar _t'2 (tptr tschar))))
    (Sreturn (Some (Efield (Evar _x (Tstruct _person noattr)) _name
                     (tptr tschar))))))
|}.

Definition f_leak_other := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_x, (Tstruct _person noattr)) ::
              (_y, (Tstruct _person noattr)) :: nil);
  fn_temps := ((_t'2, (tptr tschar)) :: (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _new_text (Tfunction (tint :: nil) (tptr tschar) cc_default))
      ((Etempvar _n tint) :: nil))
    (Sassign (Efield (Evar _x (Tstruct _person noattr)) _name (tptr tschar))
      (Etempvar _t'1 (tptr tschar))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _new_text (Tfunction (tint :: nil) (tptr tschar) cc_default))
        ((Etempvar _n tint) :: nil))
      (Sassign
        (Efield (Evar _y (Tstruct _person noattr)) _name (tptr tschar))
        (Etempvar _t'2 (tptr tschar))))
    (Sreturn (Some (Efield (Evar _y (Tstruct _person noattr)) _name
                     (tptr tschar))))))
|}.

Definition f_leak_early := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_x, (Tstruct _person noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _new_text (Tfunction (tint :: nil) (tptr tschar) cc_default))
      ((Etempvar _n tint) :: nil))
    (Sassign (Efield (Evar _x (Tstruct _person noattr)) _name (tptr tschar))
      (Etempvar _t'1 (tptr tschar))))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 5) tint) tint)
      (Sreturn (Some (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))))
      Sskip)
    (Sreturn (Some (Efield (Evar _x (Tstruct _person noattr)) _name
                     (tptr tschar))))))
|}.

Definition f_leak_moved := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_x, (Tstruct _person noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _new_text (Tfunction (tint :: nil) (tptr tschar) cc_default))
      ((Etempvar _n tint) :: nil))
    (Sassign (Efield (Evar _x (Tstruct _person noattr)) _name (tptr tschar))
      (Etempvar _t'1 (tptr tschar))))
  (Ssequence
    (Sassign (Efield (Evar _x (Tstruct _person noattr)) _name (tptr tschar))
      (Ebinop Oadd
        (Efield (Evar _x (Tstruct _person noattr)) _name (tptr tschar))
        (Econst_int (Int.repr 1) tint) (tptr tschar)))
    (Sreturn (Some (Efield (Evar _x (Tstruct _person noattr)) _name
                     (tptr tschar))))))
|}.

Definition f_leak_overwritten := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_x, (Tstruct _person noattr)) ::
              (_y, (Tstruct _person noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _new_text (Tfunction (tint :: nil) (tptr tschar) cc_default))
      ((Etempvar _n tint) :: nil))
    (Sassign (Efield (Evar _x (Tstruct _person noattr)) _name (tptr tschar))
      (Etempvar _t'1 (tptr tschar))))
  (Ssequence
    (Sassign (Efield (Evar _y (Tstruct _person noattr)) _name (tptr tschar))
      (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
    (Ssequence
      (Sassign (Evar _x (Tstruct _person noattr))
        (Evar _y (Tstruct _person noattr)))
      (Sreturn (Some (Efield (Evar _x (Tstruct _person noattr)) _name
                       (tptr tschar)))))))
|}.

Definition f_leak_kept := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_x, (Tstruct _person noattr)) :: nil);
  fn_temps := ((_t, (tptr tschar)) :: (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _new_text (Tfunction (tint :: nil) (tptr tschar) cc_default))
      ((Etempvar _n tint) :: nil))
    (Sassign (Efield (Evar _x (Tstruct _person noattr)) _name (tptr tschar))
      (Etempvar _t'1 (tptr tschar))))
  (Ssequence
    (Sset _t (Efield (Evar _x (Tstruct _person noattr)) _name (tptr tschar)))
    (Sreturn (Some (Ebinop One (Etempvar _t (tptr tschar))
                     (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                     tint)))))
|}.

Definition f_leak_twice := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_x, (Tstruct _person noattr)) ::
              (__res, (Tstruct _person noattr)) ::
              (__res__1, (Tstruct _person noattr)) :: nil);
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _make (Tfunction ((tptr (Tstruct _person noattr)) :: nil) tvoid
                    {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res__1 (Tstruct _person noattr))
         (tptr (Tstruct _person noattr))) :: nil))
    (Sassign (Evar _x (Tstruct _person noattr))
      (Evar __res__1 (Tstruct _person noattr))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _count (Tfunction (tint :: nil) tint cc_default))
        ((Etempvar _n tint) :: nil))
      (Sassign (Efield (Evar _x (Tstruct _person noattr)) _age tint)
        (Etempvar _t'1 tint)))
    (Ssequence
      (Ssequence
        (Scall None
          (Evar _make (Tfunction ((tptr (Tstruct _person noattr)) :: nil)
                        tvoid
                        {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
          ((Eaddrof (Evar __res (Tstruct _person noattr))
             (tptr (Tstruct _person noattr))) :: nil))
        (Sassign (Evar _x (Tstruct _person noattr))
          (Evar __res (Tstruct _person noattr))))
      (Sreturn (Some (Efield (Evar _x (Tstruct _person noattr)) _name
                       (tptr tschar)))))))
|}.

Definition composites : list composite_definition :=
(Composite _person Struct
   (Member_plain _name (tptr tschar) :: Member_plain _age tint :: nil)
   noattr ::
 Composite _letter Struct
   (Member_plain _text (tptr tschar) :: Member_plain _title (tptr tschar) ::
    nil)
   noattr ::
 Composite _late Struct
   (Member_plain _age tint :: Member_plain _name (tptr tschar) :: nil)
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
 (_free, Gfun(External EF_free ((tptr tvoid) :: nil) tvoid cc_default)) ::
 (_new_text, Gfun(Internal f_new_text)) :: (_take, Gfun(Internal f_take)) ::
 (_make, Gfun(Internal f_make)) :: (_count, Gfun(Internal f_count)) ::
 (_ok_returned, Gfun(Internal f_ok_returned)) ::
 (_ok_read, Gfun(Internal f_ok_read)) ::
 (_ok_passed, Gfun(Internal f_ok_passed)) ::
 (_ok_copied, Gfun(Internal f_ok_copied)) ::
 (_ok_filled, Gfun(Internal f_ok_filled)) ::
 (_ok_between, Gfun(Internal f_ok_between)) ::
 (_ok_loop, Gfun(Internal f_ok_loop)) ::
 (_late_second, Gfun(Internal f_late_second)) ::
 (_leak_cleared, Gfun(Internal f_leak_cleared)) ::
 (_leak_replaced, Gfun(Internal f_leak_replaced)) ::
 (_leak_other, Gfun(Internal f_leak_other)) ::
 (_leak_early, Gfun(Internal f_leak_early)) ::
 (_leak_moved, Gfun(Internal f_leak_moved)) ::
 (_leak_overwritten, Gfun(Internal f_leak_overwritten)) ::
 (_leak_kept, Gfun(Internal f_leak_kept)) ::
 (_leak_twice, Gfun(Internal f_leak_twice)) :: nil).

Definition public_idents : list ident :=
(_leak_twice :: _leak_kept :: _leak_overwritten :: _leak_moved ::
 _leak_early :: _leak_other :: _leak_replaced :: _leak_cleared ::
 _late_second :: _ok_loop :: _ok_between :: _ok_filled :: _ok_copied ::
 _ok_passed :: _ok_read :: _ok_returned :: _count :: _make :: _take ::
 _new_text :: _free :: _malloc :: ___builtin_debug ::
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


