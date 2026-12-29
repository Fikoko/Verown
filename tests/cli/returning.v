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
  Definition source_file := "returning.c".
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
Definition __res : ident := $"_res".
Definition _age : ident := $"age".
Definition _age_of : ident := $"age_of".
Definition _bad_borrowed : ident := $"bad_borrowed".
Definition _bad_copied : ident := $"bad_copied".
Definition _bad_found : ident := $"bad_found".
Definition _bad_inside : ident := $"bad_inside".
Definition _bad_literal : ident := $"bad_literal".
Definition _bad_one_way : ident := $"bad_one_way".
Definition _bad_skipped : ident := $"bad_skipped".
Definition _bad_through : ident := $"bad_through".
Definition _c : ident := $"c".
Definition _free : ident := $"free".
Definition _late_free : ident := $"late_free".
Definition _late_new : ident := $"late_new".
Definition _letter : ident := $"letter".
Definition _main : ident := $"main".
Definition _make : ident := $"make".
Definition _malloc : ident := $"malloc".
Definition _n : ident := $"n".
Definition _name : ident := $"name".
Definition _name_of : ident := $"name_of".
Definition _ok_copied : ident := $"ok_copied".
Definition _ok_copy : ident := $"ok_copy".
Definition _ok_last : ident := $"ok_last".
Definition _ok_longer : ident := $"ok_longer".
Definition _ok_or_new : ident := $"ok_or_new".
Definition _ok_renewed : ident := $"ok_renewed".
Definition _ok_through : ident := $"ok_through".
Definition _ok_unwrapped : ident := $"ok_unwrapped".
Definition _p : ident := $"p".
Definition _person : ident := $"person".
Definition _realloc : ident := $"realloc".
Definition _renew : ident := $"renew".
Definition _s : ident := $"s".
Definition _skip : ident := $"skip".
Definition _strchr : ident := $"strchr".
Definition _strcpy : ident := $"strcpy".
Definition _strlen : ident := $"strlen".
Definition _t : ident := $"t".
Definition _text : ident := $"text".
Definition _title : ident := $"title".
Definition _x : ident := $"x".
Definition _y : ident := $"y".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.

Definition v___stringlit_2 := {|
  gvar_info := (tarray tschar 4);
  gvar_init := (Init_int8 (Int.repr 97) :: Init_int8 (Int.repr 98) ::
                Init_int8 (Int.repr 99) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_4 := {|
  gvar_info := (tarray tschar 4);
  gvar_init := (Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 119) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_1 := {|
  gvar_info := (tarray tschar 5);
  gvar_init := (Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 111) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_3 := {|
  gvar_info := (tarray tschar 6);
  gvar_init := (Init_int8 (Int.repr 104) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 108) :: Init_int8 (Int.repr 108) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition f_ok_copy := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_t'2, (tptr tvoid)) ::
               (_t'1, tulong) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _strlen (Tfunction ((tptr tschar) :: nil) tulong cc_default))
        ((Etempvar _s (tptr tschar)) :: nil))
      (Scall (Some _t'2)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Ebinop Oadd (Etempvar _t'1 tulong) (Econst_int (Int.repr 1) tint)
           tulong) :: nil)))
    (Sset _t (Etempvar _t'2 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
      (Sreturn (Some (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _strcpy (Tfunction ((tptr tschar) :: (tptr tschar) :: nil)
                        (tptr tschar) cc_default))
        ((Etempvar _t (tptr tschar)) :: (Etempvar _s (tptr tschar)) :: nil))
      (Sreturn (Some (Etempvar _t (tptr tschar)))))))
|}.

Definition f_ok_or_new := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'2, (tptr tschar)) :: (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Etempvar _p (tptr tschar))
    (Sset _t'1 (Ecast (Etempvar _p (tptr tschar)) (tptr tschar)))
    (Ssequence
      (Scall (Some _t'2)
        (Evar _ok_copy (Tfunction ((tptr tschar) :: nil) (tptr tschar)
                         cc_default))
        ((Evar ___stringlit_1 (tarray tschar 5)) :: nil))
      (Sset _t'1 (Ecast (Etempvar _t'2 (tptr tschar)) (tptr tschar)))))
  (Sreturn (Some (Etempvar _t'1 (tptr tschar)))))
|}.

Definition f_ok_longer := {|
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
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))
        (Sreturn (Some (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))))
      Sskip)
    (Sreturn (Some (Etempvar _t (tptr tschar))))))
|}.

Definition f_ok_last := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_t'2, (tptr tschar)) ::
               (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Sset _t (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Sloop
      (Ssequence
        (Ssequence
          (Ssequence
            (Sset _t'1 (Etempvar _n tint))
            (Sset _n
              (Ebinop Osub (Etempvar _t'1 tint)
                (Econst_int (Int.repr 1) tint) tint)))
          (Sifthenelse (Etempvar _t'1 tint) Sskip Sbreak))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _t (tptr tschar)) :: nil))
          (Ssequence
            (Scall (Some _t'2)
              (Evar _ok_copy (Tfunction ((tptr tschar) :: nil) (tptr tschar)
                               cc_default))
              ((Evar ___stringlit_2 (tarray tschar 4)) :: nil))
            (Sset _t (Etempvar _t'2 (tptr tschar))))))
      Sskip)
    (Sreturn (Some (Etempvar _t (tptr tschar))))))
|}.

Definition f_ok_through := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_x, (Tstruct _person noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _ok_copy (Tfunction ((tptr tschar) :: nil) (tptr tschar)
                       cc_default))
      ((Evar ___stringlit_2 (tarray tschar 4)) :: nil))
    (Sassign (Efield (Evar _x (Tstruct _person noattr)) _name (tptr tschar))
      (Etempvar _t'1 (tptr tschar))))
  (Sreturn (Some (Efield (Evar _x (Tstruct _person noattr)) _name
                   (tptr tschar)))))
|}.

Definition f_ok_copied := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_x, (Tstruct _letter noattr)) ::
              (_y, (Tstruct _letter noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _ok_copy (Tfunction ((tptr tschar) :: nil) (tptr tschar)
                       cc_default))
      ((Evar ___stringlit_2 (tarray tschar 4)) :: nil))
    (Sassign (Efield (Evar _x (Tstruct _letter noattr)) _text (tptr tschar))
      (Etempvar _t'1 (tptr tschar))))
  (Ssequence
    (Sassign (Efield (Evar _x (Tstruct _letter noattr)) _title (tptr tschar))
      (Evar ___stringlit_3 (tarray tschar 6)))
    (Ssequence
      (Sassign (Evar _y (Tstruct _letter noattr))
        (Evar _x (Tstruct _letter noattr)))
      (Sreturn (Some (Efield (Evar _y (Tstruct _letter noattr)) _text
                       (tptr tschar)))))))
|}.

Definition f_make := {|
  fn_return := tvoid;
  fn_callconv := {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|};
  fn_params := ((__res, (tptr (Tstruct _person noattr))) ::
                (_s, (tptr tschar)) :: nil);
  fn_vars := ((_x, (Tstruct _person noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _ok_copy (Tfunction ((tptr tschar) :: nil) (tptr tschar)
                       cc_default)) ((Etempvar _s (tptr tschar)) :: nil))
    (Sassign (Efield (Evar _x (Tstruct _person noattr)) _name (tptr tschar))
      (Etempvar _t'1 (tptr tschar))))
  (Ssequence
    (Sassign (Efield (Evar _x (Tstruct _person noattr)) _age tint)
      (Econst_int (Int.repr 1) tint))
    (Ssequence
      (Sassign
        (Ederef (Etempvar __res (tptr (Tstruct _person noattr)))
          (Tstruct _person noattr)) (Evar _x (Tstruct _person noattr)))
      (Sreturn None))))
|}.

Definition f_name_of := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_x, (Tstruct _person noattr)) :: nil);
  fn_vars := ((_x, (Tstruct _person noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Evar _x (Tstruct _person noattr))
    (Etempvar _x (Tstruct _person noattr)))
  (Sreturn (Some (Efield (Evar _x (Tstruct _person noattr)) _name
                   (tptr tschar)))))
|}.

Definition f_age_of := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_x, (tptr (Tstruct _person noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sreturn (Some (Efield
                 (Ederef (Etempvar _x (tptr (Tstruct _person noattr)))
                   (Tstruct _person noattr)) _age tint)))
|}.

Definition f_ok_unwrapped := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_x, (Tstruct _person noattr)) ::
              (__res, (Tstruct _person noattr)) :: nil);
  fn_temps := ((_t'2, (tptr tschar)) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _make (Tfunction
                    ((tptr (Tstruct _person noattr)) :: (tptr tschar) :: nil)
                    tvoid
                    {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct _person noattr))
         (tptr (Tstruct _person noattr))) ::
       (Evar ___stringlit_2 (tarray tschar 4)) :: nil))
    (Sassign (Evar _x (Tstruct _person noattr))
      (Evar __res (Tstruct _person noattr))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _age_of (Tfunction ((tptr (Tstruct _person noattr)) :: nil)
                        tint cc_default))
        ((Eaddrof (Evar _x (Tstruct _person noattr))
           (tptr (Tstruct _person noattr))) :: nil))
      (Sifthenelse (Ebinop Ogt (Etempvar _t'1 tint)
                     (Econst_int (Int.repr 5) tint) tint)
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _x (Tstruct _person noattr)) _name (tptr tschar)) ::
             nil))
          (Sreturn (Some (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))))
        Sskip))
    (Ssequence
      (Scall (Some _t'2)
        (Evar _name_of (Tfunction ((Tstruct _person noattr) :: nil)
                         (tptr tschar) cc_default))
        ((Evar _x (Tstruct _person noattr)) :: nil))
      (Sreturn (Some (Etempvar _t'2 (tptr tschar)))))))
|}.

Definition f_renew := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_x, (tptr (Tstruct _person noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Efield
       (Ederef (Etempvar _x (tptr (Tstruct _person noattr)))
         (Tstruct _person noattr)) _name (tptr tschar)) :: nil))
  (Ssequence
    (Scall (Some _t'1)
      (Evar _ok_copy (Tfunction ((tptr tschar) :: nil) (tptr tschar)
                       cc_default))
      ((Evar ___stringlit_4 (tarray tschar 4)) :: nil))
    (Sassign
      (Efield
        (Ederef (Etempvar _x (tptr (Tstruct _person noattr)))
          (Tstruct _person noattr)) _name (tptr tschar))
      (Etempvar _t'1 (tptr tschar)))))
|}.

Definition f_ok_renewed := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_x, (Tstruct _person noattr)) ::
              (__res, (Tstruct _person noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _make (Tfunction
                    ((tptr (Tstruct _person noattr)) :: (tptr tschar) :: nil)
                    tvoid
                    {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct _person noattr))
         (tptr (Tstruct _person noattr))) ::
       (Evar ___stringlit_2 (tarray tschar 4)) :: nil))
    (Sassign (Evar _x (Tstruct _person noattr))
      (Evar __res (Tstruct _person noattr))))
  (Ssequence
    (Sifthenelse (Etempvar _n tint)
      (Scall None
        (Evar _renew (Tfunction ((tptr (Tstruct _person noattr)) :: nil)
                       tvoid cc_default))
        ((Eaddrof (Evar _x (Tstruct _person noattr))
           (tptr (Tstruct _person noattr))) :: nil))
      Sskip)
    (Sreturn (Some (Efield (Evar _x (Tstruct _person noattr)) _name
                     (tptr tschar))))))
|}.

Definition f_late_new := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tulong)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Ebinop Oadd (Etempvar _n tulong) (Econst_int (Int.repr 16) tint)
         tulong) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tulong)) tint)
      (Sreturn (Some (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))))
      Sskip)
    (Ssequence
      (Sassign (Ederef (Etempvar _p (tptr tulong)) tulong)
        (Etempvar _n tulong))
      (Sreturn (Some (Ebinop Oadd
                       (Ecast (Etempvar _p (tptr tulong)) (tptr tschar))
                       (Econst_int (Int.repr 16) tint) (tptr tschar)))))))
|}.

Definition f_late_free := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sifthenelse (Etempvar _p (tptr tschar))
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Ebinop Osub (Etempvar _p (tptr tschar)) (Econst_int (Int.repr 16) tint)
       (tptr tschar)) :: nil))
  Sskip)
|}.

Definition f_bad_inside := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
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
      (Sreturn (Some (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))))
      Sskip)
    (Sreturn (Some (Ebinop Oadd (Etempvar _t (tptr tschar))
                     (Etempvar _n tulong) (tptr tschar))))))
|}.

Definition f_bad_one_way := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_t'2, tint) ::
               (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _ok_copy (Tfunction ((tptr tschar) :: nil) (tptr tschar)
                       cc_default))
      ((Evar ___stringlit_2 (tarray tschar 4)) :: nil))
    (Sset _t (Etempvar _t'1 (tptr tschar))))
  (Ssequence
    (Ssequence
      (Sifthenelse (Etempvar _t (tptr tschar))
        (Sset _t'2
          (Ecast
            (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 1) tint)
              tint) tbool))
        (Sset _t'2 (Econst_int (Int.repr 0) tint)))
      (Sifthenelse (Etempvar _t'2 tint)
        (Sset _t
          (Ebinop Oadd (Etempvar _t (tptr tschar)) (Etempvar _n tint)
            (tptr tschar)))
        Sskip))
    (Sreturn (Some (Etempvar _t (tptr tschar))))))
|}.

Definition f_bad_through := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_x, (Tstruct _person noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _ok_copy (Tfunction ((tptr tschar) :: nil) (tptr tschar)
                       cc_default))
      ((Evar ___stringlit_2 (tarray tschar 4)) :: nil))
    (Sassign (Efield (Evar _x (Tstruct _person noattr)) _name (tptr tschar))
      (Etempvar _t'1 (tptr tschar))))
  (Ssequence
    (Sifthenelse (Efield (Evar _x (Tstruct _person noattr)) _name
                   (tptr tschar))
      (Sassign
        (Efield (Evar _x (Tstruct _person noattr)) _name (tptr tschar))
        (Ebinop Oadd
          (Efield (Evar _x (Tstruct _person noattr)) _name (tptr tschar))
          (Etempvar _n tulong) (tptr tschar)))
      Sskip)
    (Sreturn (Some (Efield (Evar _x (Tstruct _person noattr)) _name
                     (tptr tschar))))))
|}.

Definition f_skip := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_x, (tptr (Tstruct _person noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sifthenelse (Efield
               (Ederef (Etempvar _x (tptr (Tstruct _person noattr)))
                 (Tstruct _person noattr)) _name (tptr tschar))
  (Sassign
    (Efield
      (Ederef (Etempvar _x (tptr (Tstruct _person noattr)))
        (Tstruct _person noattr)) _name (tptr tschar))
    (Ebinop Oadd
      (Efield
        (Ederef (Etempvar _x (tptr (Tstruct _person noattr)))
          (Tstruct _person noattr)) _name (tptr tschar))
      (Econst_int (Int.repr 1) tint) (tptr tschar)))
  Sskip)
|}.

Definition f_bad_skipped := {|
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
      (Evar _make (Tfunction
                    ((tptr (Tstruct _person noattr)) :: (tptr tschar) :: nil)
                    tvoid
                    {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct _person noattr))
         (tptr (Tstruct _person noattr))) ::
       (Evar ___stringlit_2 (tarray tschar 4)) :: nil))
    (Sassign (Evar _x (Tstruct _person noattr))
      (Evar __res (Tstruct _person noattr))))
  (Ssequence
    (Scall None
      (Evar _skip (Tfunction ((tptr (Tstruct _person noattr)) :: nil) tvoid
                    cc_default))
      ((Eaddrof (Evar _x (Tstruct _person noattr))
         (tptr (Tstruct _person noattr))) :: nil))
    (Sreturn (Some (Efield (Evar _x (Tstruct _person noattr)) _name
                     (tptr tschar))))))
|}.

Definition f_bad_copied := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_x, (Tstruct _person noattr)) ::
              (_y, (Tstruct _person noattr)) ::
              (__res, (Tstruct _person noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _make (Tfunction
                    ((tptr (Tstruct _person noattr)) :: (tptr tschar) :: nil)
                    tvoid
                    {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct _person noattr))
         (tptr (Tstruct _person noattr))) ::
       (Evar ___stringlit_2 (tarray tschar 4)) :: nil))
    (Sassign (Evar _y (Tstruct _person noattr))
      (Evar __res (Tstruct _person noattr))))
  (Ssequence
    (Sifthenelse (Efield (Evar _y (Tstruct _person noattr)) _name
                   (tptr tschar))
      (Sassign
        (Efield (Evar _y (Tstruct _person noattr)) _name (tptr tschar))
        (Ebinop Oadd
          (Efield (Evar _y (Tstruct _person noattr)) _name (tptr tschar))
          (Etempvar _n tulong) (tptr tschar)))
      Sskip)
    (Ssequence
      (Sassign (Evar _x (Tstruct _person noattr))
        (Evar _y (Tstruct _person noattr)))
      (Sreturn (Some (Efield (Evar _x (Tstruct _person noattr)) _name
                       (tptr tschar)))))))
|}.

Definition f_bad_literal := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sreturn (Some (Evar ___stringlit_2 (tarray tschar 4))))
|}.

Definition f_bad_found := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_c, tschar) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_t'3, (tptr tschar)) ::
               (_t'2, (tptr tvoid)) :: (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _ok_copy (Tfunction ((tptr tschar) :: nil) (tptr tschar)
                       cc_default))
      ((Evar ___stringlit_2 (tarray tschar 4)) :: nil))
    (Sset _t (Etempvar _t'1 (tptr tschar))))
  (Ssequence
    (Sifthenelse (Etempvar _t (tptr tschar))
      (Ssequence
        (Scall (Some _t'3)
          (Evar _strchr (Tfunction ((tptr tschar) :: tint :: nil)
                          (tptr tschar) cc_default))
          ((Etempvar _t (tptr tschar)) :: (Etempvar _c tschar) :: nil))
        (Sset _t'2 (Ecast (Etempvar _t'3 (tptr tschar)) (tptr tvoid))))
      (Sset _t'2
        (Ecast (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
          (tptr tvoid))))
    (Sreturn (Some (Etempvar _t'2 (tptr tvoid))))))
|}.

Definition f_bad_borrowed := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr (Tstruct _person noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sreturn (Some (Efield
                 (Ederef (Etempvar _p (tptr (Tstruct _person noattr)))
                   (Tstruct _person noattr)) _name (tptr tschar))))
|}.

Definition composites : list composite_definition :=
(Composite _person Struct
   (Member_plain _name (tptr tschar) :: Member_plain _age tint :: nil)
   noattr ::
 Composite _letter Struct
   (Member_plain _text (tptr tschar) :: Member_plain _title (tptr tschar) ::
    nil)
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
     cc_default)) :: (___stringlit_2, Gvar v___stringlit_2) ::
 (___stringlit_4, Gvar v___stringlit_4) ::
 (___stringlit_1, Gvar v___stringlit_1) ::
 (___stringlit_3, Gvar v___stringlit_3) ::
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
 (_strcpy,
   Gfun(External (EF_external "strcpy"
                   (mksignature (AST.Xptr :: AST.Xptr :: nil) AST.Xptr
                     cc_default)) ((tptr tschar) :: (tptr tschar) :: nil)
     (tptr tschar) cc_default)) ::
 (_strchr,
   Gfun(External (EF_external "strchr"
                   (mksignature (AST.Xptr :: AST.Xint :: nil) AST.Xptr
                     cc_default)) ((tptr tschar) :: tint :: nil)
     (tptr tschar) cc_default)) ::
 (_strlen,
   Gfun(External (EF_external "strlen"
                   (mksignature (AST.Xptr :: nil) AST.Xlong cc_default))
     ((tptr tschar) :: nil) tulong cc_default)) ::
 (_ok_copy, Gfun(Internal f_ok_copy)) ::
 (_ok_or_new, Gfun(Internal f_ok_or_new)) ::
 (_ok_longer, Gfun(Internal f_ok_longer)) ::
 (_ok_last, Gfun(Internal f_ok_last)) ::
 (_ok_through, Gfun(Internal f_ok_through)) ::
 (_ok_copied, Gfun(Internal f_ok_copied)) ::
 (_make, Gfun(Internal f_make)) :: (_name_of, Gfun(Internal f_name_of)) ::
 (_age_of, Gfun(Internal f_age_of)) ::
 (_ok_unwrapped, Gfun(Internal f_ok_unwrapped)) ::
 (_renew, Gfun(Internal f_renew)) ::
 (_ok_renewed, Gfun(Internal f_ok_renewed)) ::
 (_late_new, Gfun(Internal f_late_new)) ::
 (_late_free, Gfun(Internal f_late_free)) ::
 (_bad_inside, Gfun(Internal f_bad_inside)) ::
 (_bad_one_way, Gfun(Internal f_bad_one_way)) ::
 (_bad_through, Gfun(Internal f_bad_through)) ::
 (_skip, Gfun(Internal f_skip)) ::
 (_bad_skipped, Gfun(Internal f_bad_skipped)) ::
 (_bad_copied, Gfun(Internal f_bad_copied)) ::
 (_bad_literal, Gfun(Internal f_bad_literal)) ::
 (_bad_found, Gfun(Internal f_bad_found)) ::
 (_bad_borrowed, Gfun(Internal f_bad_borrowed)) :: nil).

Definition public_idents : list ident :=
(_bad_borrowed :: _bad_found :: _bad_literal :: _bad_copied ::
 _bad_skipped :: _skip :: _bad_through :: _bad_one_way :: _bad_inside ::
 _late_free :: _late_new :: _ok_renewed :: _renew :: _ok_unwrapped ::
 _age_of :: _name_of :: _make :: _ok_copied :: _ok_through :: _ok_last ::
 _ok_longer :: _ok_or_new :: _ok_copy :: _strlen :: _strchr :: _strcpy ::
 _free :: _realloc :: _malloc :: ___builtin_debug ::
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


