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
  Definition source_file := "overlapping.c".
  Definition normalized := false.
End Info.

Definition __538 : ident := $"_538".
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
Definition _args : ident := $"args".
Definition _bad_after : ident := $"bad_after".
Definition _bad_apart : ident := $"bad_apart".
Definition _bad_formatted : ident := $"bad_formatted".
Definition _bad_released : ident := $"bad_released".
Definition _bigger : ident := $"bigger".
Definition _format : ident := $"format".
Definition _free : ident := $"free".
Definition _len : ident := $"len".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _memcpy : ident := $"memcpy".
Definition _more : ident := $"more".
Definition _n : ident := $"n".
Definition _ok_formatted : ident := $"ok_formatted".
Definition _ok_itself : ident := $"ok_itself".
Definition _ok_other : ident := $"ok_other".
Definition _old : ident := $"old".
Definition _puts : ident := $"puts".
Definition _s : ident := $"s".
Definition _t : ident := $"t".
Definition _text : ident := $"text".
Definition _text_add : ident := $"text_add".
Definition _text_add_apart : ident := $"text_add_apart".
Definition _text_add_late : ident := $"text_add_late".
Definition _text_clear : ident := $"text_clear".
Definition _text_format : ident := $"text_format".
Definition _text_join : ident := $"text_join".
Definition _text_join_late : ident := $"text_join_late".
Definition _text_pass_late : ident := $"text_pass_late".
Definition _u : ident := $"u".
Definition _unproved_late : ident := $"unproved_late".
Definition _vsnprintf : ident := $"vsnprintf".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.

Definition v___stringlit_1 := {|
  gvar_info := (tarray tschar 3);
  gvar_init := (Init_int8 (Int.repr 97) :: Init_int8 (Int.repr 98) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_2 := {|
  gvar_info := (tarray tschar 8);
  gvar_init := (Init_int8 (Int.repr 91) :: Init_int8 (Int.repr 37) ::
                Init_int8 (Int.repr 115) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 37) :: Init_int8 (Int.repr 115) ::
                Init_int8 (Int.repr 93) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_3 := {|
  gvar_info := (tarray tschar 3);
  gvar_init := (Init_int8 (Int.repr 99) :: Init_int8 (Int.repr 100) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_4 := {|
  gvar_info := (tarray tschar 5);
  gvar_init := (Init_int8 (Int.repr 91) :: Init_int8 (Int.repr 37) ::
                Init_int8 (Int.repr 115) :: Init_int8 (Int.repr 93) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition f_text_add := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_t, (tptr (Tstruct __538 noattr))) ::
                (_more, (tptr tschar)) :: (_n, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_bigger, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Ebinop Oadd
         (Ebinop Oadd
           (Efield
             (Ederef (Etempvar _t (tptr (Tstruct __538 noattr)))
               (Tstruct __538 noattr)) _len tulong) (Etempvar _n tulong)
           tulong) (Econst_int (Int.repr 1) tint) tulong) :: nil))
    (Sset _bigger (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _bigger (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Sifthenelse (Efield
                     (Ederef (Etempvar _t (tptr (Tstruct __538 noattr)))
                       (Tstruct __538 noattr)) _text (tptr tschar))
        (Scall None
          (Evar _memcpy (Tfunction
                          ((tptr tvoid) :: (tptr tvoid) :: tulong :: nil)
                          (tptr tvoid) cc_default))
          ((Etempvar _bigger (tptr tschar)) ::
           (Efield
             (Ederef (Etempvar _t (tptr (Tstruct __538 noattr)))
               (Tstruct __538 noattr)) _text (tptr tschar)) ::
           (Efield
             (Ederef (Etempvar _t (tptr (Tstruct __538 noattr)))
               (Tstruct __538 noattr)) _len tulong) :: nil))
        Sskip)
      (Ssequence
        (Scall None
          (Evar _memcpy (Tfunction
                          ((tptr tvoid) :: (tptr tvoid) :: tulong :: nil)
                          (tptr tvoid) cc_default))
          ((Ebinop Oadd (Etempvar _bigger (tptr tschar))
             (Efield
               (Ederef (Etempvar _t (tptr (Tstruct __538 noattr)))
                 (Tstruct __538 noattr)) _len tulong) (tptr tschar)) ::
           (Etempvar _more (tptr tschar)) :: (Etempvar _n tulong) :: nil))
        (Ssequence
          (Sassign
            (Ederef
              (Ebinop Oadd (Etempvar _bigger (tptr tschar))
                (Ebinop Oadd
                  (Efield
                    (Ederef (Etempvar _t (tptr (Tstruct __538 noattr)))
                      (Tstruct __538 noattr)) _len tulong)
                  (Etempvar _n tulong) tulong) (tptr tschar)) tschar)
            (Econst_int (Int.repr 0) tint))
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Efield
                 (Ederef (Etempvar _t (tptr (Tstruct __538 noattr)))
                   (Tstruct __538 noattr)) _text (tptr tschar)) :: nil))
            (Ssequence
              (Sassign
                (Efield
                  (Ederef (Etempvar _t (tptr (Tstruct __538 noattr)))
                    (Tstruct __538 noattr)) _text (tptr tschar))
                (Etempvar _bigger (tptr tschar)))
              (Ssequence
                (Sassign
                  (Efield
                    (Ederef (Etempvar _t (tptr (Tstruct __538 noattr)))
                      (Tstruct __538 noattr)) _len tulong)
                  (Ebinop Oadd
                    (Efield
                      (Ederef (Etempvar _t (tptr (Tstruct __538 noattr)))
                        (Tstruct __538 noattr)) _len tulong)
                    (Etempvar _n tulong) tulong))
                (Sreturn (Some (Econst_int (Int.repr 1) tint)))))))))))
|}.

Definition f_text_add_late := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_t, (tptr (Tstruct __538 noattr))) ::
                (_more, (tptr tschar)) :: (_n, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_bigger, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Ebinop Oadd
         (Ebinop Oadd
           (Efield
             (Ederef (Etempvar _t (tptr (Tstruct __538 noattr)))
               (Tstruct __538 noattr)) _len tulong) (Etempvar _n tulong)
           tulong) (Econst_int (Int.repr 1) tint) tulong) :: nil))
    (Sset _bigger (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _bigger (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Sifthenelse (Efield
                     (Ederef (Etempvar _t (tptr (Tstruct __538 noattr)))
                       (Tstruct __538 noattr)) _text (tptr tschar))
        (Scall None
          (Evar _memcpy (Tfunction
                          ((tptr tvoid) :: (tptr tvoid) :: tulong :: nil)
                          (tptr tvoid) cc_default))
          ((Etempvar _bigger (tptr tschar)) ::
           (Efield
             (Ederef (Etempvar _t (tptr (Tstruct __538 noattr)))
               (Tstruct __538 noattr)) _text (tptr tschar)) ::
           (Efield
             (Ederef (Etempvar _t (tptr (Tstruct __538 noattr)))
               (Tstruct __538 noattr)) _len tulong) :: nil))
        Sskip)
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield
             (Ederef (Etempvar _t (tptr (Tstruct __538 noattr)))
               (Tstruct __538 noattr)) _text (tptr tschar)) :: nil))
        (Ssequence
          (Sassign
            (Efield
              (Ederef (Etempvar _t (tptr (Tstruct __538 noattr)))
                (Tstruct __538 noattr)) _text (tptr tschar))
            (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
          (Ssequence
            (Scall None
              (Evar _memcpy (Tfunction
                              ((tptr tvoid) :: (tptr tvoid) :: tulong :: nil)
                              (tptr tvoid) cc_default))
              ((Ebinop Oadd (Etempvar _bigger (tptr tschar))
                 (Efield
                   (Ederef (Etempvar _t (tptr (Tstruct __538 noattr)))
                     (Tstruct __538 noattr)) _len tulong) (tptr tschar)) ::
               (Etempvar _more (tptr tschar)) :: (Etempvar _n tulong) :: nil))
            (Ssequence
              (Sassign
                (Ederef
                  (Ebinop Oadd (Etempvar _bigger (tptr tschar))
                    (Ebinop Oadd
                      (Efield
                        (Ederef (Etempvar _t (tptr (Tstruct __538 noattr)))
                          (Tstruct __538 noattr)) _len tulong)
                      (Etempvar _n tulong) tulong) (tptr tschar)) tschar)
                (Econst_int (Int.repr 0) tint))
              (Ssequence
                (Sassign
                  (Efield
                    (Ederef (Etempvar _t (tptr (Tstruct __538 noattr)))
                      (Tstruct __538 noattr)) _text (tptr tschar))
                  (Etempvar _bigger (tptr tschar)))
                (Ssequence
                  (Sassign
                    (Efield
                      (Ederef (Etempvar _t (tptr (Tstruct __538 noattr)))
                        (Tstruct __538 noattr)) _len tulong)
                    (Ebinop Oadd
                      (Efield
                        (Ederef (Etempvar _t (tptr (Tstruct __538 noattr)))
                          (Tstruct __538 noattr)) _len tulong)
                      (Etempvar _n tulong) tulong))
                  (Sreturn (Some (Econst_int (Int.repr 1) tint))))))))))))
|}.

Definition f_text_add_apart := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_t, (tptr (Tstruct __538 noattr))) ::
                (_more, (tptr tschar)) :: (_n, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_bigger, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Ebinop Oadd
         (Ebinop Oadd
           (Efield
             (Ederef (Etempvar _t (tptr (Tstruct __538 noattr)))
               (Tstruct __538 noattr)) _len tulong) (Etempvar _n tulong)
           tulong) (Econst_int (Int.repr 1) tint) tulong) :: nil))
    (Sset _bigger (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _bigger (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Sifthenelse (Efield
                     (Ederef (Etempvar _t (tptr (Tstruct __538 noattr)))
                       (Tstruct __538 noattr)) _text (tptr tschar))
        (Scall None
          (Evar _memcpy (Tfunction
                          ((tptr tvoid) :: (tptr tvoid) :: tulong :: nil)
                          (tptr tvoid) cc_default))
          ((Etempvar _bigger (tptr tschar)) ::
           (Efield
             (Ederef (Etempvar _t (tptr (Tstruct __538 noattr)))
               (Tstruct __538 noattr)) _text (tptr tschar)) ::
           (Efield
             (Ederef (Etempvar _t (tptr (Tstruct __538 noattr)))
               (Tstruct __538 noattr)) _len tulong) :: nil))
        Sskip)
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield
             (Ederef (Etempvar _t (tptr (Tstruct __538 noattr)))
               (Tstruct __538 noattr)) _text (tptr tschar)) :: nil))
        (Ssequence
          (Sassign
            (Efield
              (Ederef (Etempvar _t (tptr (Tstruct __538 noattr)))
                (Tstruct __538 noattr)) _text (tptr tschar))
            (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
          (Ssequence
            (Scall None
              (Evar _memcpy (Tfunction
                              ((tptr tvoid) :: (tptr tvoid) :: tulong :: nil)
                              (tptr tvoid) cc_default))
              ((Ebinop Oadd (Etempvar _bigger (tptr tschar))
                 (Efield
                   (Ederef (Etempvar _t (tptr (Tstruct __538 noattr)))
                     (Tstruct __538 noattr)) _len tulong) (tptr tschar)) ::
               (Etempvar _more (tptr tschar)) :: (Etempvar _n tulong) :: nil))
            (Ssequence
              (Sassign
                (Ederef
                  (Ebinop Oadd (Etempvar _bigger (tptr tschar))
                    (Ebinop Oadd
                      (Efield
                        (Ederef (Etempvar _t (tptr (Tstruct __538 noattr)))
                          (Tstruct __538 noattr)) _len tulong)
                      (Etempvar _n tulong) tulong) (tptr tschar)) tschar)
                (Econst_int (Int.repr 0) tint))
              (Ssequence
                (Sassign
                  (Efield
                    (Ederef (Etempvar _t (tptr (Tstruct __538 noattr)))
                      (Tstruct __538 noattr)) _text (tptr tschar))
                  (Etempvar _bigger (tptr tschar)))
                (Ssequence
                  (Sassign
                    (Efield
                      (Ederef (Etempvar _t (tptr (Tstruct __538 noattr)))
                        (Tstruct __538 noattr)) _len tulong)
                    (Ebinop Oadd
                      (Efield
                        (Ederef (Etempvar _t (tptr (Tstruct __538 noattr)))
                          (Tstruct __538 noattr)) _len tulong)
                      (Etempvar _n tulong) tulong))
                  (Sreturn (Some (Econst_int (Int.repr 1) tint))))))))))))
|}.

Definition f_text_format := {|
  fn_return := tint;
  fn_callconv := {|cc_vararg:=(Some 2); cc_unproto:=false; cc_structret:=false|};
  fn_params := ((_t, (tptr (Tstruct __538 noattr))) ::
                (_format, (tptr tschar)) :: nil);
  fn_vars := ((_args, (tarray tulong 3)) :: nil);
  fn_temps := ((_bigger, (tptr tschar)) :: (_n, tint) :: (_t'3, tint) ::
               (_t'2, tint) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 100) tint) :: nil))
    (Sset _bigger (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _bigger (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Scall None
        (Evar ___builtin_va_start (Tfunction ((tptr tvoid) :: nil) tvoid
                                    cc_default))
        ((Evar _args (tarray tulong 3)) :: nil))
      (Ssequence
        (Ssequence
          (Scall (Some _t'2)
            (Evar _vsnprintf (Tfunction
                               ((tptr tschar) :: tulong :: (tptr tschar) ::
                                (tptr tulong) :: nil) tint cc_default))
            ((Etempvar _bigger (tptr tschar)) ::
             (Econst_int (Int.repr 100) tint) ::
             (Etempvar _format (tptr tschar)) ::
             (Evar _args (tarray tulong 3)) :: nil))
          (Sset _n (Etempvar _t'2 tint)))
        (Ssequence
          (Ssequence
            (Sifthenelse (Ebinop Olt (Etempvar _n tint)
                           (Econst_int (Int.repr 0) tint) tint)
              (Sset _t'3 (Econst_int (Int.repr 1) tint))
              (Sset _t'3
                (Ecast
                  (Ebinop Oge (Etempvar _n tint)
                    (Econst_int (Int.repr 100) tint) tint) tbool)))
            (Sifthenelse (Etempvar _t'3 tint)
              (Ssequence
                (Scall None
                  (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                cc_default))
                  ((Etempvar _bigger (tptr tschar)) :: nil))
                (Sreturn (Some (Econst_int (Int.repr 0) tint))))
              Sskip))
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Efield
                 (Ederef (Etempvar _t (tptr (Tstruct __538 noattr)))
                   (Tstruct __538 noattr)) _text (tptr tschar)) :: nil))
            (Ssequence
              (Sassign
                (Efield
                  (Ederef (Etempvar _t (tptr (Tstruct __538 noattr)))
                    (Tstruct __538 noattr)) _text (tptr tschar))
                (Etempvar _bigger (tptr tschar)))
              (Ssequence
                (Sassign
                  (Efield
                    (Ederef (Etempvar _t (tptr (Tstruct __538 noattr)))
                      (Tstruct __538 noattr)) _len tulong)
                  (Ecast (Etempvar _n tint) tulong))
                (Sreturn (Some (Econst_int (Int.repr 1) tint)))))))))))
|}.

Definition f_text_join := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_t, (tptr (Tstruct __538 noattr))) ::
                (_more, (tptr tschar)) :: (_n, tulong) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Scall None
  (Evar _text_add (Tfunction
                    ((tptr (Tstruct __538 noattr)) :: (tptr tschar) ::
                     tulong :: nil) tint cc_default))
  ((Etempvar _t (tptr (Tstruct __538 noattr))) ::
   (Etempvar _more (tptr tschar)) :: (Etempvar _n tulong) :: nil))
|}.

Definition f_text_join_late := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_t, (tptr (Tstruct __538 noattr))) ::
                (_more, (tptr tschar)) :: (_n, tulong) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Scall None
  (Evar _text_add_late (Tfunction
                         ((tptr (Tstruct __538 noattr)) :: (tptr tschar) ::
                          tulong :: nil) tint cc_default))
  ((Etempvar _t (tptr (Tstruct __538 noattr))) ::
   (Etempvar _more (tptr tschar)) :: (Etempvar _n tulong) :: nil))
|}.

Definition f_text_pass_late := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_t, (tptr (Tstruct __538 noattr))) ::
                (_more, (tptr tschar)) :: (_n, tulong) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Scall None
  (Evar _text_add_late (Tfunction
                         ((tptr (Tstruct __538 noattr)) :: (tptr tschar) ::
                          tulong :: nil) tint cc_default))
  ((Etempvar _t (tptr (Tstruct __538 noattr))) ::
   (Etempvar _more (tptr tschar)) :: (Etempvar _n tulong) :: nil))
|}.

Definition f_text_clear := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_t, (tptr (Tstruct __538 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Efield
       (Ederef (Etempvar _t (tptr (Tstruct __538 noattr)))
         (Tstruct __538 noattr)) _text (tptr tschar)) :: nil))
  (Ssequence
    (Sassign
      (Efield
        (Ederef (Etempvar _t (tptr (Tstruct __538 noattr)))
          (Tstruct __538 noattr)) _text (tptr tschar))
      (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
    (Sassign
      (Efield
        (Ederef (Etempvar _t (tptr (Tstruct __538 noattr)))
          (Tstruct __538 noattr)) _len tulong)
      (Econst_int (Int.repr 0) tint))))
|}.

Definition f_ok_itself := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_t, (Tstruct __538 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _t (Tstruct __538 noattr)) _text (tptr tschar))
    (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Sassign (Efield (Evar _t (Tstruct __538 noattr)) _len tulong)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Scall None
        (Evar _text_add (Tfunction
                          ((tptr (Tstruct __538 noattr)) :: (tptr tschar) ::
                           tulong :: nil) tint cc_default))
        ((Eaddrof (Evar _t (Tstruct __538 noattr))
           (tptr (Tstruct __538 noattr))) ::
         (Evar ___stringlit_1 (tarray tschar 3)) ::
         (Econst_int (Int.repr 2) tint) :: nil))
      (Ssequence
        (Sifthenelse (Efield (Evar _t (Tstruct __538 noattr)) _text
                       (tptr tschar))
          (Scall None
            (Evar _text_add (Tfunction
                              ((tptr (Tstruct __538 noattr)) ::
                               (tptr tschar) :: tulong :: nil) tint
                              cc_default))
            ((Eaddrof (Evar _t (Tstruct __538 noattr))
               (tptr (Tstruct __538 noattr))) ::
             (Efield (Evar _t (Tstruct __538 noattr)) _text (tptr tschar)) ::
             (Efield (Evar _t (Tstruct __538 noattr)) _len tulong) :: nil))
          Sskip)
        (Ssequence
          (Sifthenelse (Efield (Evar _t (Tstruct __538 noattr)) _text
                         (tptr tschar))
            (Scall None
              (Evar _text_add (Tfunction
                                ((tptr (Tstruct __538 noattr)) ::
                                 (tptr tschar) :: tulong :: nil) tint
                                cc_default))
              ((Eaddrof (Evar _t (Tstruct __538 noattr))
                 (tptr (Tstruct __538 noattr))) ::
               (Ebinop Oadd
                 (Efield (Evar _t (Tstruct __538 noattr)) _text
                   (tptr tschar)) (Econst_int (Int.repr 1) tint)
                 (tptr tschar)) :: (Econst_int (Int.repr 1) tint) :: nil))
            Sskip)
          (Ssequence
            (Scall None
              (Evar _text_clear (Tfunction
                                  ((tptr (Tstruct __538 noattr)) :: nil)
                                  tvoid cc_default))
              ((Eaddrof (Evar _t (Tstruct __538 noattr))
                 (tptr (Tstruct __538 noattr))) :: nil))
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))
|}.

Definition f_ok_other := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_t, (Tstruct __538 noattr)) :: (_u, (Tstruct __538 noattr)) ::
              nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _t (Tstruct __538 noattr)) _text (tptr tschar))
    (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Sassign (Efield (Evar _t (Tstruct __538 noattr)) _len tulong)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sassign (Efield (Evar _u (Tstruct __538 noattr)) _text (tptr tschar))
        (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
      (Ssequence
        (Sassign (Efield (Evar _u (Tstruct __538 noattr)) _len tulong)
          (Econst_int (Int.repr 0) tint))
        (Ssequence
          (Scall None
            (Evar _text_add (Tfunction
                              ((tptr (Tstruct __538 noattr)) ::
                               (tptr tschar) :: tulong :: nil) tint
                              cc_default))
            ((Eaddrof (Evar _t (Tstruct __538 noattr))
               (tptr (Tstruct __538 noattr))) ::
             (Evar ___stringlit_1 (tarray tschar 3)) ::
             (Econst_int (Int.repr 2) tint) :: nil))
          (Ssequence
            (Sifthenelse (Efield (Evar _t (Tstruct __538 noattr)) _text
                           (tptr tschar))
              (Scall None
                (Evar _text_add (Tfunction
                                  ((tptr (Tstruct __538 noattr)) ::
                                   (tptr tschar) :: tulong :: nil) tint
                                  cc_default))
                ((Eaddrof (Evar _u (Tstruct __538 noattr))
                   (tptr (Tstruct __538 noattr))) ::
                 (Efield (Evar _t (Tstruct __538 noattr)) _text
                   (tptr tschar)) ::
                 (Efield (Evar _t (Tstruct __538 noattr)) _len tulong) ::
                 nil))
              Sskip)
            (Ssequence
              (Sifthenelse (Efield (Evar _t (Tstruct __538 noattr)) _text
                             (tptr tschar))
                (Scall None
                  (Evar _text_add_apart (Tfunction
                                          ((tptr (Tstruct __538 noattr)) ::
                                           (tptr tschar) :: tulong :: nil)
                                          tint cc_default))
                  ((Eaddrof (Evar _u (Tstruct __538 noattr))
                     (tptr (Tstruct __538 noattr))) ::
                   (Efield (Evar _t (Tstruct __538 noattr)) _text
                     (tptr tschar)) ::
                   (Efield (Evar _t (Tstruct __538 noattr)) _len tulong) ::
                   nil))
                Sskip)
              (Ssequence
                (Scall None
                  (Evar _text_clear (Tfunction
                                      ((tptr (Tstruct __538 noattr)) :: nil)
                                      tvoid cc_default))
                  ((Eaddrof (Evar _t (Tstruct __538 noattr))
                     (tptr (Tstruct __538 noattr))) :: nil))
                (Ssequence
                  (Scall None
                    (Evar _text_clear (Tfunction
                                        ((tptr (Tstruct __538 noattr)) ::
                                         nil) tvoid cc_default))
                    ((Eaddrof (Evar _u (Tstruct __538 noattr))
                       (tptr (Tstruct __538 noattr))) :: nil))
                  (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))))))
|}.

Definition f_ok_formatted := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_t, (Tstruct __538 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _t (Tstruct __538 noattr)) _text (tptr tschar))
    (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Sassign (Efield (Evar _t (Tstruct __538 noattr)) _len tulong)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Scall None
        (Evar _text_add (Tfunction
                          ((tptr (Tstruct __538 noattr)) :: (tptr tschar) ::
                           tulong :: nil) tint cc_default))
        ((Eaddrof (Evar _t (Tstruct __538 noattr))
           (tptr (Tstruct __538 noattr))) ::
         (Evar ___stringlit_1 (tarray tschar 3)) ::
         (Econst_int (Int.repr 2) tint) :: nil))
      (Ssequence
        (Sifthenelse (Efield (Evar _t (Tstruct __538 noattr)) _text
                       (tptr tschar))
          (Scall None
            (Evar _text_format (Tfunction
                                 ((tptr (Tstruct __538 noattr)) ::
                                  (tptr tschar) :: nil) tint
                                 {|cc_vararg:=(Some 2); cc_unproto:=false; cc_structret:=false|}))
            ((Eaddrof (Evar _t (Tstruct __538 noattr))
               (tptr (Tstruct __538 noattr))) ::
             (Evar ___stringlit_2 (tarray tschar 8)) ::
             (Efield (Evar _t (Tstruct __538 noattr)) _text (tptr tschar)) ::
             (Ebinop Oadd
               (Efield (Evar _t (Tstruct __538 noattr)) _text (tptr tschar))
               (Econst_int (Int.repr 1) tint) (tptr tschar)) :: nil))
          Sskip)
        (Ssequence
          (Scall None
            (Evar _text_clear (Tfunction
                                ((tptr (Tstruct __538 noattr)) :: nil) tvoid
                                cc_default))
            ((Eaddrof (Evar _t (Tstruct __538 noattr))
               (tptr (Tstruct __538 noattr))) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_unproved_late := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_t, (Tstruct __538 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _t (Tstruct __538 noattr)) _text (tptr tschar))
    (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Sassign (Efield (Evar _t (Tstruct __538 noattr)) _len tulong)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Scall None
        (Evar _text_add (Tfunction
                          ((tptr (Tstruct __538 noattr)) :: (tptr tschar) ::
                           tulong :: nil) tint cc_default))
        ((Eaddrof (Evar _t (Tstruct __538 noattr))
           (tptr (Tstruct __538 noattr))) ::
         (Evar ___stringlit_1 (tarray tschar 3)) ::
         (Econst_int (Int.repr 2) tint) :: nil))
      (Ssequence
        (Sifthenelse (Efield (Evar _t (Tstruct __538 noattr)) _text
                       (tptr tschar))
          (Scall None
            (Evar _text_add_late (Tfunction
                                   ((tptr (Tstruct __538 noattr)) ::
                                    (tptr tschar) :: tulong :: nil) tint
                                   cc_default))
            ((Eaddrof (Evar _t (Tstruct __538 noattr))
               (tptr (Tstruct __538 noattr))) ::
             (Efield (Evar _t (Tstruct __538 noattr)) _text (tptr tschar)) ::
             (Efield (Evar _t (Tstruct __538 noattr)) _len tulong) :: nil))
          Sskip)
        (Ssequence
          (Scall None
            (Evar _text_clear (Tfunction
                                ((tptr (Tstruct __538 noattr)) :: nil) tvoid
                                cc_default))
            ((Eaddrof (Evar _t (Tstruct __538 noattr))
               (tptr (Tstruct __538 noattr))) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_bad_apart := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_t, (Tstruct __538 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _t (Tstruct __538 noattr)) _text (tptr tschar))
    (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Sassign (Efield (Evar _t (Tstruct __538 noattr)) _len tulong)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Scall None
        (Evar _text_add (Tfunction
                          ((tptr (Tstruct __538 noattr)) :: (tptr tschar) ::
                           tulong :: nil) tint cc_default))
        ((Eaddrof (Evar _t (Tstruct __538 noattr))
           (tptr (Tstruct __538 noattr))) ::
         (Evar ___stringlit_1 (tarray tschar 3)) ::
         (Econst_int (Int.repr 2) tint) :: nil))
      (Ssequence
        (Sifthenelse (Efield (Evar _t (Tstruct __538 noattr)) _text
                       (tptr tschar))
          (Scall None
            (Evar _text_add_apart (Tfunction
                                    ((tptr (Tstruct __538 noattr)) ::
                                     (tptr tschar) :: tulong :: nil) tint
                                    cc_default))
            ((Eaddrof (Evar _t (Tstruct __538 noattr))
               (tptr (Tstruct __538 noattr))) ::
             (Efield (Evar _t (Tstruct __538 noattr)) _text (tptr tschar)) ::
             (Efield (Evar _t (Tstruct __538 noattr)) _len tulong) :: nil))
          Sskip)
        (Ssequence
          (Scall None
            (Evar _text_clear (Tfunction
                                ((tptr (Tstruct __538 noattr)) :: nil) tvoid
                                cc_default))
            ((Eaddrof (Evar _t (Tstruct __538 noattr))
               (tptr (Tstruct __538 noattr))) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_bad_released := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_t, (Tstruct __538 noattr)) :: nil);
  fn_temps := ((_old, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _t (Tstruct __538 noattr)) _text (tptr tschar))
    (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Sassign (Efield (Evar _t (Tstruct __538 noattr)) _len tulong)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Scall None
        (Evar _text_add (Tfunction
                          ((tptr (Tstruct __538 noattr)) :: (tptr tschar) ::
                           tulong :: nil) tint cc_default))
        ((Eaddrof (Evar _t (Tstruct __538 noattr))
           (tptr (Tstruct __538 noattr))) ::
         (Evar ___stringlit_1 (tarray tschar 3)) ::
         (Econst_int (Int.repr 2) tint) :: nil))
      (Ssequence
        (Sset _old
          (Efield (Evar _t (Tstruct __538 noattr)) _text (tptr tschar)))
        (Ssequence
          (Sifthenelse (Etempvar _old (tptr tschar))
            (Ssequence
              (Scall None
                (Evar _text_add (Tfunction
                                  ((tptr (Tstruct __538 noattr)) ::
                                   (tptr tschar) :: tulong :: nil) tint
                                  cc_default))
                ((Eaddrof (Evar _t (Tstruct __538 noattr))
                   (tptr (Tstruct __538 noattr))) ::
                 (Evar ___stringlit_3 (tarray tschar 3)) ::
                 (Econst_int (Int.repr 2) tint) :: nil))
              (Scall None
                (Evar _text_add (Tfunction
                                  ((tptr (Tstruct __538 noattr)) ::
                                   (tptr tschar) :: tulong :: nil) tint
                                  cc_default))
                ((Eaddrof (Evar _t (Tstruct __538 noattr))
                   (tptr (Tstruct __538 noattr))) ::
                 (Etempvar _old (tptr tschar)) ::
                 (Econst_int (Int.repr 2) tint) :: nil)))
            Sskip)
          (Ssequence
            (Scall None
              (Evar _text_clear (Tfunction
                                  ((tptr (Tstruct __538 noattr)) :: nil)
                                  tvoid cc_default))
              ((Eaddrof (Evar _t (Tstruct __538 noattr))
                 (tptr (Tstruct __538 noattr))) :: nil))
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))
|}.

Definition f_bad_after := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_t, (Tstruct __538 noattr)) :: nil);
  fn_temps := ((_old, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _t (Tstruct __538 noattr)) _text (tptr tschar))
    (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Sassign (Efield (Evar _t (Tstruct __538 noattr)) _len tulong)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Scall None
        (Evar _text_add (Tfunction
                          ((tptr (Tstruct __538 noattr)) :: (tptr tschar) ::
                           tulong :: nil) tint cc_default))
        ((Eaddrof (Evar _t (Tstruct __538 noattr))
           (tptr (Tstruct __538 noattr))) ::
         (Evar ___stringlit_1 (tarray tschar 3)) ::
         (Econst_int (Int.repr 2) tint) :: nil))
      (Ssequence
        (Sset _old
          (Efield (Evar _t (Tstruct __538 noattr)) _text (tptr tschar)))
        (Ssequence
          (Sifthenelse (Etempvar _old (tptr tschar))
            (Ssequence
              (Scall None
                (Evar _text_add (Tfunction
                                  ((tptr (Tstruct __538 noattr)) ::
                                   (tptr tschar) :: tulong :: nil) tint
                                  cc_default))
                ((Eaddrof (Evar _t (Tstruct __538 noattr))
                   (tptr (Tstruct __538 noattr))) ::
                 (Etempvar _old (tptr tschar)) ::
                 (Econst_int (Int.repr 2) tint) :: nil))
              (Scall None
                (Evar _puts (Tfunction ((tptr tschar) :: nil) tint
                              cc_default))
                ((Etempvar _old (tptr tschar)) :: nil)))
            Sskip)
          (Ssequence
            (Scall None
              (Evar _text_clear (Tfunction
                                  ((tptr (Tstruct __538 noattr)) :: nil)
                                  tvoid cc_default))
              ((Eaddrof (Evar _t (Tstruct __538 noattr))
                 (tptr (Tstruct __538 noattr))) :: nil))
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))
|}.

Definition f_bad_formatted := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_t, (Tstruct __538 noattr)) :: nil);
  fn_temps := ((_s, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _t (Tstruct __538 noattr)) _text (tptr tschar))
    (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Sassign (Efield (Evar _t (Tstruct __538 noattr)) _len tulong)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 2) tint) :: nil))
        (Sset _s (Etempvar _t'1 (tptr tvoid))))
      (Ssequence
        (Sifthenelse (Etempvar _s (tptr tschar))
          (Ssequence
            (Sassign
              (Ederef
                (Ebinop Oadd (Etempvar _s (tptr tschar))
                  (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
              (Econst_int (Int.repr 0) tint))
            (Ssequence
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Etempvar _s (tptr tschar)) :: nil))
              (Scall None
                (Evar _text_format (Tfunction
                                     ((tptr (Tstruct __538 noattr)) ::
                                      (tptr tschar) :: nil) tint
                                     {|cc_vararg:=(Some 2); cc_unproto:=false; cc_structret:=false|}))
                ((Eaddrof (Evar _t (Tstruct __538 noattr))
                   (tptr (Tstruct __538 noattr))) ::
                 (Evar ___stringlit_4 (tarray tschar 5)) ::
                 (Etempvar _s (tptr tschar)) :: nil))))
          Sskip)
        (Ssequence
          (Scall None
            (Evar _text_clear (Tfunction
                                ((tptr (Tstruct __538 noattr)) :: nil) tvoid
                                cc_default))
            ((Eaddrof (Evar _t (Tstruct __538 noattr))
               (tptr (Tstruct __538 noattr))) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_main := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_t'3, tint) :: (_t'2, tint) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Ssequence
      (Ssequence
        (Scall (Some _t'1) (Evar _ok_itself (Tfunction nil tint cc_default))
          nil)
        (Scall (Some _t'2) (Evar _ok_other (Tfunction nil tint cc_default))
          nil))
      (Scall (Some _t'3) (Evar _ok_formatted (Tfunction nil tint cc_default))
        nil))
    (Sreturn (Some (Ebinop Oadd
                     (Ebinop Oadd (Etempvar _t'1 tint) (Etempvar _t'2 tint)
                       tint) (Etempvar _t'3 tint) tint))))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition composites : list composite_definition :=
(Composite __538 Struct
   (Member_plain _text (tptr tschar) :: Member_plain _len tulong :: nil)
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
 (___stringlit_3, Gvar v___stringlit_3) ::
 (___stringlit_4, Gvar v___stringlit_4) ::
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
 (_vsnprintf,
   Gfun(External (EF_external "vsnprintf"
                   (mksignature
                     (AST.Xptr :: AST.Xlong :: AST.Xptr :: AST.Xptr :: nil)
                     AST.Xint cc_default))
     ((tptr tschar) :: tulong :: (tptr tschar) :: (tptr tulong) :: nil) tint
     cc_default)) ::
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
     cc_default)) :: (_text_add, Gfun(Internal f_text_add)) ::
 (_text_add_late, Gfun(Internal f_text_add_late)) ::
 (_text_add_apart, Gfun(Internal f_text_add_apart)) ::
 (_text_format, Gfun(Internal f_text_format)) ::
 (_text_join, Gfun(Internal f_text_join)) ::
 (_text_join_late, Gfun(Internal f_text_join_late)) ::
 (_text_pass_late, Gfun(Internal f_text_pass_late)) ::
 (_text_clear, Gfun(Internal f_text_clear)) ::
 (_ok_itself, Gfun(Internal f_ok_itself)) ::
 (_ok_other, Gfun(Internal f_ok_other)) ::
 (_ok_formatted, Gfun(Internal f_ok_formatted)) ::
 (_unproved_late, Gfun(Internal f_unproved_late)) ::
 (_bad_apart, Gfun(Internal f_bad_apart)) ::
 (_bad_released, Gfun(Internal f_bad_released)) ::
 (_bad_after, Gfun(Internal f_bad_after)) ::
 (_bad_formatted, Gfun(Internal f_bad_formatted)) ::
 (_main, Gfun(Internal f_main)) :: nil).

Definition public_idents : list ident :=
(_main :: _bad_formatted :: _bad_after :: _bad_released :: _bad_apart ::
 _unproved_late :: _ok_formatted :: _ok_other :: _ok_itself :: _text_clear ::
 _text_pass_late :: _text_join_late :: _text_join :: _text_format ::
 _text_add_apart :: _text_add_late :: _text_add :: _memcpy :: _free ::
 _malloc :: _puts :: _vsnprintf :: ___builtin_debug ::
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


