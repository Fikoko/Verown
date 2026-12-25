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
  Definition source_file := "inside.c".
  Definition normalized := false.
End Info.

Definition __537 : ident := $"_537".
Definition __557 : ident := $"_557".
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
Definition __res : ident := $"_res".
Definition _a : ident := $"a".
Definition _b : ident := $"b".
Definition _bad_after_free : ident := $"bad_after_free".
Definition _bad_after_push : ident := $"bad_after_push".
Definition _bad_copied : ident := $"bad_copied".
Definition _bad_free_elements : ident := $"bad_free_elements".
Definition _bad_stored : ident := $"bad_stored".
Definition _bad_two_copies : ident := $"bad_two_copies".
Definition _bigger : ident := $"bigger".
Definition _cap : ident := $"cap".
Definition _data : ident := $"data".
Definition _free : ident := $"free".
Definition _i : ident := $"i".
Definition _inside : ident := $"inside".
Definition _len : ident := $"len".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _memcpy : ident := $"memcpy".
Definition _ok_again : ident := $"ok_again".
Definition _ok_elements : ident := $"ok_elements".
Definition _ok_handed_on : ident := $"ok_handed_on".
Definition _ok_texts : ident := $"ok_texts".
Definition _p : ident := $"p".
Definition _printf : ident := $"printf".
Definition _puts : ident := $"puts".
Definition _q : ident := $"q".
Definition _room : ident := $"room".
Definition _s : ident := $"s".
Definition _slot : ident := $"slot".
Definition _slots_at : ident := $"slots_at".
Definition _small_data : ident := $"small_data".
Definition _small_free : ident := $"small_free".
Definition _small_init : ident := $"small_init".
Definition _small_last : ident := $"small_last".
Definition _small_push : ident := $"small_push".
Definition _strchr : ident := $"strchr".
Definition _sum : ident := $"sum".
Definition _t : ident := $"t".
Definition _text : ident := $"text".
Definition _x : ident := $"x".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.
Definition _t'4 : ident := 131%positive.

Definition v___stringlit_1 := {|
  gvar_info := (tarray tschar 4);
  gvar_init := (Init_int8 (Int.repr 37) :: Init_int8 (Int.repr 100) ::
                Init_int8 (Int.repr 10) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_2 := {|
  gvar_info := (tarray tschar 4);
  gvar_init := (Init_int8 (Int.repr 97) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 98) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition f_small_init := {|
  fn_return := tvoid;
  fn_callconv := {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|};
  fn_params := ((__res, (tptr (Tstruct __537 noattr))) :: nil);
  fn_vars := ((_s, (Tstruct __537 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _s (Tstruct __537 noattr)) _data (tptr tint))
    (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Sassign (Efield (Evar _s (Tstruct __537 noattr)) _len tulong)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sassign (Efield (Evar _s (Tstruct __537 noattr)) _cap tulong)
        (Econst_int (Int.repr 4) tint))
      (Ssequence
        (Sassign (Efield (Evar _s (Tstruct __537 noattr)) _inside tint)
          (Econst_int (Int.repr 1) tint))
        (Ssequence
          (Sassign
            (Ederef
              (Ebinop Oadd
                (Efield (Evar _s (Tstruct __537 noattr)) _room
                  (tarray tint 4)) (Econst_int (Int.repr 0) tint)
                (tptr tint)) tint) (Econst_int (Int.repr 0) tint))
          (Ssequence
            (Sassign
              (Ederef
                (Ebinop Oadd
                  (Efield (Evar _s (Tstruct __537 noattr)) _room
                    (tarray tint 4)) (Econst_int (Int.repr 1) tint)
                  (tptr tint)) tint) (Econst_int (Int.repr 0) tint))
            (Ssequence
              (Sassign
                (Ederef
                  (Ebinop Oadd
                    (Efield (Evar _s (Tstruct __537 noattr)) _room
                      (tarray tint 4)) (Econst_int (Int.repr 2) tint)
                    (tptr tint)) tint) (Econst_int (Int.repr 0) tint))
              (Ssequence
                (Sassign
                  (Ederef
                    (Ebinop Oadd
                      (Efield (Evar _s (Tstruct __537 noattr)) _room
                        (tarray tint 4)) (Econst_int (Int.repr 3) tint)
                      (tptr tint)) tint) (Econst_int (Int.repr 0) tint))
                (Ssequence
                  (Sassign
                    (Ederef (Etempvar __res (tptr (Tstruct __537 noattr)))
                      (Tstruct __537 noattr))
                    (Evar _s (Tstruct __537 noattr)))
                  (Sreturn None))))))))))
|}.

Definition f_small_data := {|
  fn_return := (tptr tint);
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct __537 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tint)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Efield
                 (Ederef (Etempvar _s (tptr (Tstruct __537 noattr)))
                   (Tstruct __537 noattr)) _inside tint)
    (Sset _t'1
      (Ecast
        (Ecast
          (Efield
            (Ederef (Etempvar _s (tptr (Tstruct __537 noattr)))
              (Tstruct __537 noattr)) _room (tarray tint 4)) (tptr tint))
        (tptr tint)))
    (Sset _t'1
      (Ecast
        (Efield
          (Ederef (Etempvar _s (tptr (Tstruct __537 noattr)))
            (Tstruct __537 noattr)) _data (tptr tint)) (tptr tint))))
  (Sreturn (Some (Etempvar _t'1 (tptr tint)))))
|}.

Definition f_small_last := {|
  fn_return := (tptr tint);
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct __537 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'2, (tptr tint)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt
                 (Efield
                   (Ederef (Etempvar _s (tptr (Tstruct __537 noattr)))
                     (Tstruct __537 noattr)) _len tulong)
                 (Econst_int (Int.repr 0) tint) tint)
    (Ssequence
      (Scall (Some _t'2)
        (Evar _small_data (Tfunction ((tptr (Tstruct __537 noattr)) :: nil)
                            (tptr tint) cc_default))
        ((Etempvar _s (tptr (Tstruct __537 noattr))) :: nil))
      (Sset _t'1
        (Ecast
          (Ebinop Oadd (Etempvar _t'2 (tptr tint))
            (Ebinop Osub
              (Efield
                (Ederef (Etempvar _s (tptr (Tstruct __537 noattr)))
                  (Tstruct __537 noattr)) _len tulong)
              (Econst_int (Int.repr 1) tint) tulong) (tptr tint))
          (tptr tvoid))))
    (Sset _t'1
      (Ecast (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
        (tptr tvoid))))
  (Sreturn (Some (Etempvar _t'1 (tptr tvoid)))))
|}.

Definition f_small_push := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct __537 noattr))) :: (_x, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_bigger, (tptr tint)) :: (_t'4, tulong) ::
               (_t'3, (tptr tint)) :: (_t'2, (tptr tint)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Oeq
                 (Efield
                   (Ederef (Etempvar _s (tptr (Tstruct __537 noattr)))
                     (Tstruct __537 noattr)) _len tulong)
                 (Efield
                   (Ederef (Etempvar _s (tptr (Tstruct __537 noattr)))
                     (Tstruct __537 noattr)) _cap tulong) tint)
    (Ssequence
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Ebinop Omul
             (Ebinop Omul (Econst_int (Int.repr 2) tint)
               (Efield
                 (Ederef (Etempvar _s (tptr (Tstruct __537 noattr)))
                   (Tstruct __537 noattr)) _cap tulong) tulong)
             (Esizeof tint tulong) tulong) :: nil))
        (Sset _bigger (Etempvar _t'1 (tptr tvoid))))
      (Ssequence
        (Sifthenelse (Eunop Onotbool (Etempvar _bigger (tptr tint)) tint)
          (Sreturn (Some (Econst_int (Int.repr 0) tint)))
          Sskip)
        (Ssequence
          (Ssequence
            (Scall (Some _t'2)
              (Evar _small_data (Tfunction
                                  ((tptr (Tstruct __537 noattr)) :: nil)
                                  (tptr tint) cc_default))
              ((Etempvar _s (tptr (Tstruct __537 noattr))) :: nil))
            (Scall None
              (Evar _memcpy (Tfunction
                              ((tptr tvoid) :: (tptr tvoid) :: tulong :: nil)
                              (tptr tvoid) cc_default))
              ((Etempvar _bigger (tptr tint)) ::
               (Etempvar _t'2 (tptr tint)) ::
               (Ebinop Omul
                 (Efield
                   (Ederef (Etempvar _s (tptr (Tstruct __537 noattr)))
                     (Tstruct __537 noattr)) _len tulong)
                 (Esizeof tint tulong) tulong) :: nil)))
          (Ssequence
            (Sifthenelse (Eunop Onotbool
                           (Efield
                             (Ederef
                               (Etempvar _s (tptr (Tstruct __537 noattr)))
                               (Tstruct __537 noattr)) _inside tint) tint)
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Efield
                   (Ederef (Etempvar _s (tptr (Tstruct __537 noattr)))
                     (Tstruct __537 noattr)) _data (tptr tint)) :: nil))
              Sskip)
            (Ssequence
              (Sassign
                (Efield
                  (Ederef (Etempvar _s (tptr (Tstruct __537 noattr)))
                    (Tstruct __537 noattr)) _data (tptr tint))
                (Etempvar _bigger (tptr tint)))
              (Ssequence
                (Sassign
                  (Efield
                    (Ederef (Etempvar _s (tptr (Tstruct __537 noattr)))
                      (Tstruct __537 noattr)) _inside tint)
                  (Econst_int (Int.repr 0) tint))
                (Sassign
                  (Efield
                    (Ederef (Etempvar _s (tptr (Tstruct __537 noattr)))
                      (Tstruct __537 noattr)) _cap tulong)
                  (Ebinop Omul
                    (Efield
                      (Ederef (Etempvar _s (tptr (Tstruct __537 noattr)))
                        (Tstruct __537 noattr)) _cap tulong)
                    (Econst_int (Int.repr 2) tint) tulong))))))))
    Sskip)
  (Ssequence
    (Ssequence
      (Ssequence
        (Ssequence
          (Scall (Some _t'3)
            (Evar _small_data (Tfunction
                                ((tptr (Tstruct __537 noattr)) :: nil)
                                (tptr tint) cc_default))
            ((Etempvar _s (tptr (Tstruct __537 noattr))) :: nil))
          (Sset _t'4
            (Efield
              (Ederef (Etempvar _s (tptr (Tstruct __537 noattr)))
                (Tstruct __537 noattr)) _len tulong)))
        (Sassign
          (Efield
            (Ederef (Etempvar _s (tptr (Tstruct __537 noattr)))
              (Tstruct __537 noattr)) _len tulong)
          (Ebinop Oadd (Etempvar _t'4 tulong) (Econst_int (Int.repr 1) tint)
            tulong)))
      (Sassign
        (Ederef
          (Ebinop Oadd (Etempvar _t'3 (tptr tint)) (Etempvar _t'4 tulong)
            (tptr tint)) tint) (Etempvar _x tint)))
    (Sreturn (Some (Econst_int (Int.repr 1) tint)))))
|}.

Definition f_small_free := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct __537 noattr))) :: nil);
  fn_vars := ((__res, (Tstruct __537 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sifthenelse (Eunop Onotbool
                 (Efield
                   (Ederef (Etempvar _s (tptr (Tstruct __537 noattr)))
                     (Tstruct __537 noattr)) _inside tint) tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield
         (Ederef (Etempvar _s (tptr (Tstruct __537 noattr)))
           (Tstruct __537 noattr)) _data (tptr tint)) :: nil))
    Sskip)
  (Ssequence
    (Scall None
      (Evar _small_init (Tfunction ((tptr (Tstruct __537 noattr)) :: nil)
                          tvoid
                          {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __537 noattr))
         (tptr (Tstruct __537 noattr))) :: nil))
    (Sassign
      (Ederef (Etempvar _s (tptr (Tstruct __537 noattr)))
        (Tstruct __537 noattr)) (Evar __res (Tstruct __537 noattr)))))
|}.

Definition f_slots_at := {|
  fn_return := (tptr (tptr tvoid));
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct __557 noattr))) :: (_i, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sreturn (Some (Ebinop Oadd
                 (Efield
                   (Ederef (Etempvar _s (tptr (Tstruct __557 noattr)))
                     (Tstruct __557 noattr)) _slot (tarray (tptr tvoid) 2))
                 (Etempvar _i tint) (tptr (tptr tvoid)))))
|}.

Definition f_ok_elements := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_s, (Tstruct __537 noattr)) ::
              (__res, (Tstruct __537 noattr)) :: nil);
  fn_temps := ((_i, tint) :: (_sum, tint) :: (_p, (tptr tint)) ::
               (_t'1, (tptr tint)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _small_init (Tfunction ((tptr (Tstruct __537 noattr)) :: nil)
                          tvoid
                          {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __537 noattr))
         (tptr (Tstruct __537 noattr))) :: nil))
    (Sassign (Evar _s (Tstruct __537 noattr))
      (Evar __res (Tstruct __537 noattr))))
  (Ssequence
    (Sset _sum (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Ssequence
        (Sset _i (Econst_int (Int.repr 0) tint))
        (Sloop
          (Ssequence
            (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                           (Econst_int (Int.repr 10) tint) tint)
              Sskip
              Sbreak)
            (Scall None
              (Evar _small_push (Tfunction
                                  ((tptr (Tstruct __537 noattr)) :: tint ::
                                   nil) tint cc_default))
              ((Eaddrof (Evar _s (Tstruct __537 noattr))
                 (tptr (Tstruct __537 noattr))) :: (Etempvar _i tint) :: nil)))
          (Sset _i
            (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
              tint))))
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _small_data (Tfunction
                                ((tptr (Tstruct __537 noattr)) :: nil)
                                (tptr tint) cc_default))
            ((Eaddrof (Evar _s (Tstruct __537 noattr))
               (tptr (Tstruct __537 noattr))) :: nil))
          (Sset _p (Etempvar _t'1 (tptr tint))))
        (Ssequence
          (Ssequence
            (Sset _i (Econst_int (Int.repr 0) tint))
            (Sloop
              (Ssequence
                (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                               (Ecast
                                 (Efield (Evar _s (Tstruct __537 noattr))
                                   _len tulong) tint) tint)
                  Sskip
                  Sbreak)
                (Sset _sum
                  (Ebinop Oadd (Etempvar _sum tint)
                    (Ederef
                      (Ebinop Oadd (Etempvar _p (tptr tint))
                        (Etempvar _i tint) (tptr tint)) tint) tint)))
              (Sset _i
                (Ebinop Oadd (Etempvar _i tint)
                  (Econst_int (Int.repr 1) tint) tint))))
          (Ssequence
            (Scall None
              (Evar _small_free (Tfunction
                                  ((tptr (Tstruct __537 noattr)) :: nil)
                                  tvoid cc_default))
              ((Eaddrof (Evar _s (Tstruct __537 noattr))
                 (tptr (Tstruct __537 noattr))) :: nil))
            (Sreturn (Some (Etempvar _sum tint)))))))))
|}.

Definition f_ok_again := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_s, (Tstruct __537 noattr)) ::
              (__res, (Tstruct __537 noattr)) :: nil);
  fn_temps := ((_p, (tptr tint)) :: (_t'2, (tptr tint)) ::
               (_t'1, (tptr tint)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _small_init (Tfunction ((tptr (Tstruct __537 noattr)) :: nil)
                          tvoid
                          {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __537 noattr))
         (tptr (Tstruct __537 noattr))) :: nil))
    (Sassign (Evar _s (Tstruct __537 noattr))
      (Evar __res (Tstruct __537 noattr))))
  (Ssequence
    (Scall None
      (Evar _small_push (Tfunction
                          ((tptr (Tstruct __537 noattr)) :: tint :: nil) tint
                          cc_default))
      ((Eaddrof (Evar _s (Tstruct __537 noattr))
         (tptr (Tstruct __537 noattr))) :: (Econst_int (Int.repr 1) tint) ::
       nil))
    (Ssequence
      (Ssequence
        (Scall (Some _t'1)
          (Evar _small_last (Tfunction ((tptr (Tstruct __537 noattr)) :: nil)
                              (tptr tint) cc_default))
          ((Eaddrof (Evar _s (Tstruct __537 noattr))
             (tptr (Tstruct __537 noattr))) :: nil))
        (Sset _p (Etempvar _t'1 (tptr tint))))
      (Ssequence
        (Sifthenelse (Etempvar _p (tptr tint))
          (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
            (Econst_int (Int.repr 2) tint))
          Sskip)
        (Ssequence
          (Scall None
            (Evar _small_push (Tfunction
                                ((tptr (Tstruct __537 noattr)) :: tint ::
                                 nil) tint cc_default))
            ((Eaddrof (Evar _s (Tstruct __537 noattr))
               (tptr (Tstruct __537 noattr))) ::
             (Econst_int (Int.repr 3) tint) :: nil))
          (Ssequence
            (Ssequence
              (Scall (Some _t'2)
                (Evar _small_last (Tfunction
                                    ((tptr (Tstruct __537 noattr)) :: nil)
                                    (tptr tint) cc_default))
                ((Eaddrof (Evar _s (Tstruct __537 noattr))
                   (tptr (Tstruct __537 noattr))) :: nil))
              (Sset _p (Etempvar _t'2 (tptr tint))))
            (Ssequence
              (Sifthenelse (Etempvar _p (tptr tint))
                (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
                  (Econst_int (Int.repr 4) tint))
                Sskip)
              (Ssequence
                (Scall None
                  (Evar _small_free (Tfunction
                                      ((tptr (Tstruct __537 noattr)) :: nil)
                                      tvoid cc_default))
                  ((Eaddrof (Evar _s (Tstruct __537 noattr))
                     (tptr (Tstruct __537 noattr))) :: nil))
                (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))))
|}.

Definition f_ok_handed_on := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_s, (Tstruct __537 noattr)) :: (_t, (Tstruct __537 noattr)) ::
              (__res, (Tstruct __537 noattr)) :: nil);
  fn_temps := ((_p, (tptr tint)) :: (_t'1, (tptr tint)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _small_init (Tfunction ((tptr (Tstruct __537 noattr)) :: nil)
                          tvoid
                          {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __537 noattr))
         (tptr (Tstruct __537 noattr))) :: nil))
    (Sassign (Evar _s (Tstruct __537 noattr))
      (Evar __res (Tstruct __537 noattr))))
  (Ssequence
    (Scall None
      (Evar _small_push (Tfunction
                          ((tptr (Tstruct __537 noattr)) :: tint :: nil) tint
                          cc_default))
      ((Eaddrof (Evar _s (Tstruct __537 noattr))
         (tptr (Tstruct __537 noattr))) :: (Econst_int (Int.repr 1) tint) ::
       nil))
    (Ssequence
      (Sassign (Evar _t (Tstruct __537 noattr))
        (Evar _s (Tstruct __537 noattr)))
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _small_data (Tfunction
                                ((tptr (Tstruct __537 noattr)) :: nil)
                                (tptr tint) cc_default))
            ((Eaddrof (Evar _t (Tstruct __537 noattr))
               (tptr (Tstruct __537 noattr))) :: nil))
          (Sset _p (Etempvar _t'1 (tptr tint))))
        (Ssequence
          (Scall None
            (Evar _printf (Tfunction ((tptr tschar) :: nil) tint
                            {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|}))
            ((Evar ___stringlit_1 (tarray tschar 4)) ::
             (Ederef
               (Ebinop Oadd (Etempvar _p (tptr tint))
                 (Econst_int (Int.repr 0) tint) (tptr tint)) tint) :: nil))
          (Ssequence
            (Scall None
              (Evar _small_free (Tfunction
                                  ((tptr (Tstruct __537 noattr)) :: nil)
                                  tvoid cc_default))
              ((Eaddrof (Evar _t (Tstruct __537 noattr))
                 (tptr (Tstruct __537 noattr))) :: nil))
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))
|}.

Definition f_ok_texts := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_text, (tarray tschar 8)) :: nil);
  fn_temps := ((_p, (tptr tschar)) :: (_q, (tptr tschar)) ::
               (_t'2, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _memcpy (Tfunction
                      ((tptr tvoid) :: (tptr tvoid) :: tulong :: nil)
                      (tptr tvoid) cc_default))
      ((Evar _text (tarray tschar 8)) ::
       (Evar ___stringlit_2 (tarray tschar 4)) ::
       (Econst_int (Int.repr 4) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _strchr (Tfunction ((tptr tschar) :: tint :: nil) (tptr tschar)
                        cc_default))
        ((Evar _text (tarray tschar 8)) :: (Econst_int (Int.repr 98) tint) ::
         nil))
      (Sset _q (Etempvar _t'2 (tptr tschar))))
    (Ssequence
      (Sifthenelse (Etempvar _q (tptr tschar))
        (Sassign (Ederef (Etempvar _q (tptr tschar)) tschar)
          (Econst_int (Int.repr 99) tint))
        Sskip)
      (Ssequence
        (Scall None
          (Evar _puts (Tfunction ((tptr tschar) :: nil) tint cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_bad_after_push := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_s, (Tstruct __537 noattr)) ::
              (__res, (Tstruct __537 noattr)) :: nil);
  fn_temps := ((_p, (tptr tint)) :: (_t'1, (tptr tint)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _small_init (Tfunction ((tptr (Tstruct __537 noattr)) :: nil)
                          tvoid
                          {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __537 noattr))
         (tptr (Tstruct __537 noattr))) :: nil))
    (Sassign (Evar _s (Tstruct __537 noattr))
      (Evar __res (Tstruct __537 noattr))))
  (Ssequence
    (Scall None
      (Evar _small_push (Tfunction
                          ((tptr (Tstruct __537 noattr)) :: tint :: nil) tint
                          cc_default))
      ((Eaddrof (Evar _s (Tstruct __537 noattr))
         (tptr (Tstruct __537 noattr))) :: (Econst_int (Int.repr 1) tint) ::
       nil))
    (Ssequence
      (Ssequence
        (Scall (Some _t'1)
          (Evar _small_data (Tfunction ((tptr (Tstruct __537 noattr)) :: nil)
                              (tptr tint) cc_default))
          ((Eaddrof (Evar _s (Tstruct __537 noattr))
             (tptr (Tstruct __537 noattr))) :: nil))
        (Sset _p (Etempvar _t'1 (tptr tint))))
      (Ssequence
        (Scall None
          (Evar _small_push (Tfunction
                              ((tptr (Tstruct __537 noattr)) :: tint :: nil)
                              tint cc_default))
          ((Eaddrof (Evar _s (Tstruct __537 noattr))
             (tptr (Tstruct __537 noattr))) ::
           (Econst_int (Int.repr 2) tint) :: nil))
        (Ssequence
          (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
            (Econst_int (Int.repr 3) tint))
          (Ssequence
            (Scall None
              (Evar _small_free (Tfunction
                                  ((tptr (Tstruct __537 noattr)) :: nil)
                                  tvoid cc_default))
              ((Eaddrof (Evar _s (Tstruct __537 noattr))
                 (tptr (Tstruct __537 noattr))) :: nil))
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))
|}.

Definition f_bad_after_free := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_s, (Tstruct __537 noattr)) ::
              (__res, (Tstruct __537 noattr)) :: nil);
  fn_temps := ((_p, (tptr tint)) :: (_t'2, tint) :: (_t'1, (tptr tint)) ::
               nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _small_init (Tfunction ((tptr (Tstruct __537 noattr)) :: nil)
                          tvoid
                          {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __537 noattr))
         (tptr (Tstruct __537 noattr))) :: nil))
    (Sassign (Evar _s (Tstruct __537 noattr))
      (Evar __res (Tstruct __537 noattr))))
  (Ssequence
    (Scall None
      (Evar _small_push (Tfunction
                          ((tptr (Tstruct __537 noattr)) :: tint :: nil) tint
                          cc_default))
      ((Eaddrof (Evar _s (Tstruct __537 noattr))
         (tptr (Tstruct __537 noattr))) :: (Econst_int (Int.repr 1) tint) ::
       nil))
    (Ssequence
      (Ssequence
        (Scall (Some _t'1)
          (Evar _small_last (Tfunction ((tptr (Tstruct __537 noattr)) :: nil)
                              (tptr tint) cc_default))
          ((Eaddrof (Evar _s (Tstruct __537 noattr))
             (tptr (Tstruct __537 noattr))) :: nil))
        (Sset _p (Etempvar _t'1 (tptr tint))))
      (Ssequence
        (Scall None
          (Evar _small_free (Tfunction ((tptr (Tstruct __537 noattr)) :: nil)
                              tvoid cc_default))
          ((Eaddrof (Evar _s (Tstruct __537 noattr))
             (tptr (Tstruct __537 noattr))) :: nil))
        (Ssequence
          (Sifthenelse (Etempvar _p (tptr tint))
            (Sset _t'2 (Ecast (Ederef (Etempvar _p (tptr tint)) tint) tint))
            (Sset _t'2 (Ecast (Econst_int (Int.repr 0) tint) tint)))
          (Sreturn (Some (Etempvar _t'2 tint))))))))
|}.

Definition f_bad_free_elements := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_s, (Tstruct __537 noattr)) ::
              (__res, (Tstruct __537 noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tint)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _small_init (Tfunction ((tptr (Tstruct __537 noattr)) :: nil)
                          tvoid
                          {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __537 noattr))
         (tptr (Tstruct __537 noattr))) :: nil))
    (Sassign (Evar _s (Tstruct __537 noattr))
      (Evar __res (Tstruct __537 noattr))))
  (Ssequence
    (Scall None
      (Evar _small_push (Tfunction
                          ((tptr (Tstruct __537 noattr)) :: tint :: nil) tint
                          cc_default))
      ((Eaddrof (Evar _s (Tstruct __537 noattr))
         (tptr (Tstruct __537 noattr))) :: (Econst_int (Int.repr 1) tint) ::
       nil))
    (Ssequence
      (Ssequence
        (Scall (Some _t'1)
          (Evar _small_data (Tfunction ((tptr (Tstruct __537 noattr)) :: nil)
                              (tptr tint) cc_default))
          ((Eaddrof (Evar _s (Tstruct __537 noattr))
             (tptr (Tstruct __537 noattr))) :: nil))
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _t'1 (tptr tint)) :: nil)))
      (Ssequence
        (Scall None
          (Evar _small_free (Tfunction ((tptr (Tstruct __537 noattr)) :: nil)
                              tvoid cc_default))
          ((Eaddrof (Evar _s (Tstruct __537 noattr))
             (tptr (Tstruct __537 noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_bad_two_copies := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_s, (Tstruct __537 noattr)) :: (_t, (Tstruct __537 noattr)) ::
              (__res, (Tstruct __537 noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tint)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _small_init (Tfunction ((tptr (Tstruct __537 noattr)) :: nil)
                          tvoid
                          {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __537 noattr))
         (tptr (Tstruct __537 noattr))) :: nil))
    (Sassign (Evar _s (Tstruct __537 noattr))
      (Evar __res (Tstruct __537 noattr))))
  (Ssequence
    (Scall None
      (Evar _small_push (Tfunction
                          ((tptr (Tstruct __537 noattr)) :: tint :: nil) tint
                          cc_default))
      ((Eaddrof (Evar _s (Tstruct __537 noattr))
         (tptr (Tstruct __537 noattr))) :: (Econst_int (Int.repr 1) tint) ::
       nil))
    (Ssequence
      (Sassign (Evar _t (Tstruct __537 noattr))
        (Evar _s (Tstruct __537 noattr)))
      (Ssequence
        (Scall None
          (Evar _small_push (Tfunction
                              ((tptr (Tstruct __537 noattr)) :: tint :: nil)
                              tint cc_default))
          ((Eaddrof (Evar _t (Tstruct __537 noattr))
             (tptr (Tstruct __537 noattr))) ::
           (Econst_int (Int.repr 2) tint) :: nil))
        (Ssequence
          (Ssequence
            (Scall (Some _t'1)
              (Evar _small_data (Tfunction
                                  ((tptr (Tstruct __537 noattr)) :: nil)
                                  (tptr tint) cc_default))
              ((Eaddrof (Evar _s (Tstruct __537 noattr))
                 (tptr (Tstruct __537 noattr))) :: nil))
            (Scall None
              (Evar _printf (Tfunction ((tptr tschar) :: nil) tint
                              {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|}))
              ((Evar ___stringlit_1 (tarray tschar 4)) ::
               (Ederef
                 (Ebinop Oadd (Etempvar _t'1 (tptr tint))
                   (Econst_int (Int.repr 0) tint) (tptr tint)) tint) :: nil)))
          (Ssequence
            (Scall None
              (Evar _small_free (Tfunction
                                  ((tptr (Tstruct __537 noattr)) :: nil)
                                  tvoid cc_default))
              ((Eaddrof (Evar _t (Tstruct __537 noattr))
                 (tptr (Tstruct __537 noattr))) :: nil))
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))
|}.

Definition f_bad_stored := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_s, (Tstruct __557 noattr)) :: nil);
  fn_temps := ((_p, (tptr (tptr tvoid))) :: (_t'2, (tptr tvoid)) ::
               (_t'1, (tptr (tptr tvoid))) :: nil);
  fn_body :=
(Ssequence
  (Sassign
    (Ederef
      (Ebinop Oadd
        (Efield (Evar _s (Tstruct __557 noattr)) _slot
          (tarray (tptr tvoid) 2)) (Econst_int (Int.repr 0) tint)
        (tptr (tptr tvoid))) (tptr tvoid))
    (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Sassign
      (Ederef
        (Ebinop Oadd
          (Efield (Evar _s (Tstruct __557 noattr)) _slot
            (tarray (tptr tvoid) 2)) (Econst_int (Int.repr 1) tint)
          (tptr (tptr tvoid))) (tptr tvoid))
      (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
    (Ssequence
      (Ssequence
        (Scall (Some _t'1)
          (Evar _slots_at (Tfunction
                            ((tptr (Tstruct __557 noattr)) :: tint :: nil)
                            (tptr (tptr tvoid)) cc_default))
          ((Eaddrof (Evar _s (Tstruct __557 noattr))
             (tptr (Tstruct __557 noattr))) ::
           (Econst_int (Int.repr 0) tint) :: nil))
        (Sset _p (Etempvar _t'1 (tptr (tptr tvoid)))))
      (Ssequence
        (Ssequence
          (Scall (Some _t'2)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 1) tint) :: nil))
          (Sassign (Ederef (Etempvar _p (tptr (tptr tvoid))) (tptr tvoid))
            (Etempvar _t'2 (tptr tvoid))))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Ederef
               (Ebinop Oadd
                 (Efield (Evar _s (Tstruct __557 noattr)) _slot
                   (tarray (tptr tvoid) 2)) (Econst_int (Int.repr 0) tint)
                 (tptr (tptr tvoid))) (tptr tvoid)) :: nil))
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Ederef
                 (Ebinop Oadd
                   (Efield (Evar _s (Tstruct __557 noattr)) _slot
                     (tarray (tptr tvoid) 2)) (Econst_int (Int.repr 0) tint)
                   (tptr (tptr tvoid))) (tptr tvoid)) :: nil))
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))
|}.

Definition f_bad_copied := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_a, (tptr tvoid)) :: (_b, (tptr tvoid)) :: nil);
  fn_temps := ((_p, (tptr (tptr tvoid))) :: (_t'2, (tptr tvoid)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 1) tint) :: nil))
    (Sassign (Evar _a (tptr tvoid)) (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sassign (Evar _b (tptr tvoid))
      (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _memcpy (Tfunction
                          ((tptr tvoid) :: (tptr tvoid) :: tulong :: nil)
                          (tptr tvoid) cc_default))
          ((Eaddrof (Evar _b (tptr tvoid)) (tptr (tptr tvoid))) ::
           (Eaddrof (Evar _a (tptr tvoid)) (tptr (tptr tvoid))) ::
           (Esizeof (tptr tvoid) tulong) :: nil))
        (Sset _p (Etempvar _t'2 (tptr tvoid))))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Evar _a (tptr tvoid)) :: nil))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Ederef (Etempvar _p (tptr (tptr tvoid))) (tptr tvoid)) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_main := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_t'4, tint) :: (_t'3, tint) :: (_t'2, tint) ::
               (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Ssequence
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _ok_elements (Tfunction nil tint cc_default)) nil)
          (Scall (Some _t'2) (Evar _ok_again (Tfunction nil tint cc_default))
            nil))
        (Scall (Some _t'3)
          (Evar _ok_handed_on (Tfunction nil tint cc_default)) nil))
      (Scall (Some _t'4) (Evar _ok_texts (Tfunction nil tint cc_default))
        nil))
    (Sreturn (Some (Ebinop Oadd
                     (Ebinop Oadd
                       (Ebinop Oadd (Etempvar _t'1 tint) (Etempvar _t'2 tint)
                         tint) (Etempvar _t'3 tint) tint)
                     (Etempvar _t'4 tint) tint))))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition composites : list composite_definition :=
(Composite __537 Struct
   (Member_plain _data (tptr tint) :: Member_plain _len tulong ::
    Member_plain _cap tulong :: Member_plain _inside tint ::
    Member_plain _room (tarray tint 4) :: nil)
   noattr ::
 Composite __557 Struct
   (Member_plain _slot (tarray (tptr tvoid) 2) :: nil)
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
 (___stringlit_2, Gvar v___stringlit_2) ::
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
 (_printf,
   Gfun(External (EF_external "printf"
                   (mksignature (AST.Xptr :: nil) AST.Xint
                     {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|}))
     ((tptr tschar) :: nil) tint
     {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|})) ::
 (_puts,
   Gfun(External (EF_external "puts"
                   (mksignature (AST.Xptr :: nil) AST.Xint cc_default))
     ((tptr tschar) :: nil) tint cc_default)) ::
 (_malloc, Gfun(External EF_malloc (tulong :: nil) (tptr tvoid) cc_default)) ::
 (_free, Gfun(External EF_free ((tptr tvoid) :: nil) tvoid cc_default)) ::
 (_memcpy,
   Gfun(External (EF_external "memcpy"
                   (mksignature (AST.Xptr :: AST.Xptr :: AST.Xlong :: nil)
                     AST.Xptr cc_default))
     ((tptr tvoid) :: (tptr tvoid) :: tulong :: nil) (tptr tvoid)
     cc_default)) ::
 (_strchr,
   Gfun(External (EF_external "strchr"
                   (mksignature (AST.Xptr :: AST.Xint :: nil) AST.Xptr
                     cc_default)) ((tptr tschar) :: tint :: nil)
     (tptr tschar) cc_default)) ::
 (_small_init, Gfun(Internal f_small_init)) ::
 (_small_data, Gfun(Internal f_small_data)) ::
 (_small_last, Gfun(Internal f_small_last)) ::
 (_small_push, Gfun(Internal f_small_push)) ::
 (_small_free, Gfun(Internal f_small_free)) ::
 (_slots_at, Gfun(Internal f_slots_at)) ::
 (_ok_elements, Gfun(Internal f_ok_elements)) ::
 (_ok_again, Gfun(Internal f_ok_again)) ::
 (_ok_handed_on, Gfun(Internal f_ok_handed_on)) ::
 (_ok_texts, Gfun(Internal f_ok_texts)) ::
 (_bad_after_push, Gfun(Internal f_bad_after_push)) ::
 (_bad_after_free, Gfun(Internal f_bad_after_free)) ::
 (_bad_free_elements, Gfun(Internal f_bad_free_elements)) ::
 (_bad_two_copies, Gfun(Internal f_bad_two_copies)) ::
 (_bad_stored, Gfun(Internal f_bad_stored)) ::
 (_bad_copied, Gfun(Internal f_bad_copied)) ::
 (_main, Gfun(Internal f_main)) :: nil).

Definition public_idents : list ident :=
(_main :: _bad_copied :: _bad_stored :: _bad_two_copies ::
 _bad_free_elements :: _bad_after_free :: _bad_after_push :: _ok_texts ::
 _ok_handed_on :: _ok_again :: _ok_elements :: _slots_at :: _small_free ::
 _small_push :: _small_last :: _small_data :: _small_init :: _strchr ::
 _memcpy :: _free :: _malloc :: _puts :: _printf :: ___builtin_debug ::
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


