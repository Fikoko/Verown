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
  Definition source_file := "emptied.c".
  Definition normalized := false.
End Info.

Definition __116 : ident := $"_116".
Definition __243 : ident := $"_243".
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
Definition ___stringlit_7 : ident := $"__stringlit_7".
Definition __res : ident := $"_res".
Definition __res__1 : ident := $"_res__1".
Definition _abort : ident := $"abort".
Definition _args : ident := $"args".
Definition _cap : ident := $"cap".
Definition _complain : ident := $"complain".
Definition _data : ident := $"data".
Definition _fail : ident := $"fail".
Definition _format : ident := $"format".
Definition _free : ident := $"free".
Definition _handler : ident := $"handler".
Definition _here : ident := $"here".
Definition _i : ident := $"i".
Definition _leak_after_cut : ident := $"leak_after_cut".
Definition _leak_at_cut : ident := $"leak_at_cut".
Definition _leak_copied : ident := $"leak_copied".
Definition _leak_goes_on : ident := $"leak_goes_on".
Definition _leak_grown : ident := $"leak_grown".
Definition _leak_if_none : ident := $"leak_if_none".
Definition _leak_kept : ident := $"leak_kept".
Definition _leak_known : ident := $"leak_known".
Definition _leak_length : ident := $"leak_length".
Definition _leak_no_list : ident := $"leak_no_list".
Definition _leak_old : ident := $"leak_old".
Definition _leak_other_text : ident := $"leak_other_text".
Definition _leak_place : ident := $"leak_place".
Definition _leak_pool : ident := $"leak_pool".
Definition _leak_printed : ident := $"leak_printed".
Definition _leak_second : ident := $"leak_second".
Definition _leak_unknown : ident := $"leak_unknown".
Definition _len : ident := $"len".
Definition _list_clear : ident := $"list_clear".
Definition _list_fit : ident := $"list_fit".
Definition _list_from_pool : ident := $"list_from_pool".
Definition _list_in : ident := $"list_in".
Definition _list_push : ident := $"list_push".
Definition _list_with : ident := $"list_with".
Definition _m : ident := $"m".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _memcpy : ident := $"memcpy".
Definition _n : ident := $"n".
Definition _ok_after_cut : ident := $"ok_after_cut".
Definition _ok_copied : ident := $"ok_copied".
Definition _ok_emptied : ident := $"ok_emptied".
Definition _ok_ends : ident := $"ok_ends".
Definition _ok_grown : ident := $"ok_grown".
Definition _ok_known : ident := $"ok_known".
Definition _ok_no_list : ident := $"ok_no_list".
Definition _ok_printed : ident := $"ok_printed".
Definition _ok_printed_twice : ident := $"ok_printed_twice".
Definition _old : ident := $"old".
Definition _on_failure : ident := $"on_failure".
Definition _places : ident := $"places".
Definition _pool : ident := $"pool".
Definition _puts : ident := $"puts".
Definition _rand : ident := $"rand".
Definition _realloc : ident := $"realloc".
Definition _strcmp : ident := $"strcmp".
Definition _strlen : ident := $"strlen".
Definition _t : ident := $"t".
Definition _text_drop : ident := $"text_drop".
Definition _text_free : ident := $"text_free".
Definition _text_new : ident := $"text_new".
Definition _text_print : ident := $"text_print".
Definition _text_print_badly : ident := $"text_print_badly".
Definition _u : ident := $"u".
Definition _v : ident := $"v".
Definition _vsnprintf : ident := $"vsnprintf".
Definition _w : ident := $"w".
Definition _wrong_rand : ident := $"wrong_rand".
Definition _x : ident := $"x".
Definition _t'1 : ident := 128%positive.
Definition _t'10 : ident := 137%positive.
Definition _t'11 : ident := 138%positive.
Definition _t'12 : ident := 139%positive.
Definition _t'13 : ident := 140%positive.
Definition _t'14 : ident := 141%positive.
Definition _t'15 : ident := 142%positive.
Definition _t'16 : ident := 143%positive.
Definition _t'17 : ident := 144%positive.
Definition _t'18 : ident := 145%positive.
Definition _t'19 : ident := 146%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'20 : ident := 147%positive.
Definition _t'21 : ident := 148%positive.
Definition _t'22 : ident := 149%positive.
Definition _t'23 : ident := 150%positive.
Definition _t'24 : ident := 151%positive.
Definition _t'25 : ident := 152%positive.
Definition _t'26 : ident := 153%positive.
Definition _t'27 : ident := 154%positive.
Definition _t'3 : ident := 130%positive.
Definition _t'4 : ident := 131%positive.
Definition _t'5 : ident := 132%positive.
Definition _t'6 : ident := 133%positive.
Definition _t'7 : ident := 134%positive.
Definition _t'8 : ident := 135%positive.
Definition _t'9 : ident := 136%positive.

Definition v___stringlit_7 := {|
  gvar_info := (tarray tschar 3);
  gvar_init := (Init_int8 (Int.repr 37) :: Init_int8 (Int.repr 115) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_3 := {|
  gvar_info := (tarray tschar 5);
  gvar_init := (Init_int8 (Int.repr 102) :: Init_int8 (Int.repr 111) ::
                Init_int8 (Int.repr 117) :: Init_int8 (Int.repr 114) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_6 := {|
  gvar_info := (tarray tschar 2);
  gvar_init := (Init_int8 (Int.repr 120) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_4 := {|
  gvar_info := (tarray tschar 7);
  gvar_init := (Init_int8 (Int.repr 102) :: Init_int8 (Int.repr 97) ::
                Init_int8 (Int.repr 105) :: Init_int8 (Int.repr 108) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 100) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_1 := {|
  gvar_info := (tarray tschar 2);
  gvar_init := (Init_int8 (Int.repr 98) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_5 := {|
  gvar_info := (tarray tschar 3);
  gvar_init := (Init_int8 (Int.repr 37) :: Init_int8 (Int.repr 100) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_2 := {|
  gvar_info := (tarray tschar 2);
  gvar_init := (Init_int8 (Int.repr 97) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition f_list_with := {|
  fn_return := tvoid;
  fn_callconv := {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|};
  fn_params := ((__res, (tptr (Tstruct __116 noattr))) :: (_n, tulong) ::
                nil);
  fn_vars := ((_v, (Tstruct __116 noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _v (Tstruct __116 noattr)) _len tulong)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sassign (Efield (Evar _v (Tstruct __116 noattr)) _cap tulong)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Ebinop Omul (Etempvar _n tulong) (Esizeof tint tulong) tulong) ::
           nil))
        (Sassign (Efield (Evar _v (Tstruct __116 noattr)) _data (tptr tint))
          (Etempvar _t'1 (tptr tvoid))))
      (Ssequence
        (Sifthenelse (Efield (Evar _v (Tstruct __116 noattr)) _data
                       (tptr tint))
          (Sassign (Efield (Evar _v (Tstruct __116 noattr)) _cap tulong)
            (Etempvar _n tulong))
          Sskip)
        (Ssequence
          (Sassign
            (Ederef (Etempvar __res (tptr (Tstruct __116 noattr)))
              (Tstruct __116 noattr)) (Evar _v (Tstruct __116 noattr)))
          (Sreturn None))))))
|}.

Definition f_list_push := {|
  fn_return := tbool;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __116 noattr))) :: (_x, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_cap, tulong) :: (_data, (tptr tint)) :: (_t'3, tulong) ::
               (_t'2, (tptr tvoid)) :: (_t'1, tulong) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Oeq
                 (Efield
                   (Ederef (Etempvar _v (tptr (Tstruct __116 noattr)))
                     (Tstruct __116 noattr)) _len tulong)
                 (Efield
                   (Ederef (Etempvar _v (tptr (Tstruct __116 noattr)))
                     (Tstruct __116 noattr)) _cap tulong) tint)
    (Ssequence
      (Ssequence
        (Sifthenelse (Ebinop Oeq
                       (Efield
                         (Ederef (Etempvar _v (tptr (Tstruct __116 noattr)))
                           (Tstruct __116 noattr)) _cap tulong)
                       (Econst_int (Int.repr 0) tint) tint)
          (Sset _t'1 (Ecast (Econst_int (Int.repr 2) tint) tulong))
          (Sset _t'1
            (Ecast
              (Ebinop Omul (Econst_int (Int.repr 2) tint)
                (Efield
                  (Ederef (Etempvar _v (tptr (Tstruct __116 noattr)))
                    (Tstruct __116 noattr)) _cap tulong) tulong) tulong)))
        (Sset _cap (Etempvar _t'1 tulong)))
      (Ssequence
        (Ssequence
          (Scall (Some _t'2)
            (Evar _realloc (Tfunction ((tptr tvoid) :: tulong :: nil)
                             (tptr tvoid) cc_default))
            ((Efield
               (Ederef (Etempvar _v (tptr (Tstruct __116 noattr)))
                 (Tstruct __116 noattr)) _data (tptr tint)) ::
             (Ebinop Omul (Etempvar _cap tulong) (Esizeof tint tulong)
               tulong) :: nil))
          (Sset _data (Etempvar _t'2 (tptr tvoid))))
        (Ssequence
          (Sifthenelse (Eunop Onotbool (Etempvar _data (tptr tint)) tint)
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))
            Sskip)
          (Ssequence
            (Sassign
              (Efield
                (Ederef (Etempvar _v (tptr (Tstruct __116 noattr)))
                  (Tstruct __116 noattr)) _data (tptr tint))
              (Etempvar _data (tptr tint)))
            (Sassign
              (Efield
                (Ederef (Etempvar _v (tptr (Tstruct __116 noattr)))
                  (Tstruct __116 noattr)) _cap tulong)
              (Etempvar _cap tulong))))))
    Sskip)
  (Ssequence
    (Ssequence
      (Ssequence
        (Sset _t'3
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct __116 noattr)))
              (Tstruct __116 noattr)) _len tulong))
        (Sassign
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct __116 noattr)))
              (Tstruct __116 noattr)) _len tulong)
          (Ebinop Oadd (Etempvar _t'3 tulong) (Econst_int (Int.repr 1) tint)
            tulong)))
      (Sassign
        (Ederef
          (Ebinop Oadd
            (Efield
              (Ederef (Etempvar _v (tptr (Tstruct __116 noattr)))
                (Tstruct __116 noattr)) _data (tptr tint))
            (Etempvar _t'3 tulong) (tptr tint)) tint) (Etempvar _x tint)))
    (Sreturn (Some (Econst_int (Int.repr 1) tint)))))
|}.

Definition f_list_clear := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __116 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sassign
  (Efield
    (Ederef (Etempvar _v (tptr (Tstruct __116 noattr)))
      (Tstruct __116 noattr)) _len tulong) (Econst_int (Int.repr 0) tint))
|}.

Definition f_list_fit := {|
  fn_return := tbool;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __116 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_data, (tptr tint)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Eunop Onotbool (Etempvar _v (tptr (Tstruct __116 noattr)))
                 tint)
    (Sreturn (Some (Econst_int (Int.repr 1) tint)))
    Sskip)
  (Ssequence
    (Sifthenelse (Ebinop Oeq
                   (Efield
                     (Ederef (Etempvar _v (tptr (Tstruct __116 noattr)))
                       (Tstruct __116 noattr)) _len tulong)
                   (Efield
                     (Ederef (Etempvar _v (tptr (Tstruct __116 noattr)))
                       (Tstruct __116 noattr)) _cap tulong) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sifthenelse (Ebinop Oeq
                     (Efield
                       (Ederef (Etempvar _v (tptr (Tstruct __116 noattr)))
                         (Tstruct __116 noattr)) _len tulong)
                     (Econst_int (Int.repr 0) tint) tint)
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield
               (Ederef (Etempvar _v (tptr (Tstruct __116 noattr)))
                 (Tstruct __116 noattr)) _data (tptr tint)) :: nil))
          (Ssequence
            (Sassign
              (Efield
                (Ederef (Etempvar _v (tptr (Tstruct __116 noattr)))
                  (Tstruct __116 noattr)) _data (tptr tint))
              (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
            (Ssequence
              (Sassign
                (Efield
                  (Ederef (Etempvar _v (tptr (Tstruct __116 noattr)))
                    (Tstruct __116 noattr)) _cap tulong)
                (Econst_int (Int.repr 0) tint))
              (Sreturn (Some (Econst_int (Int.repr 1) tint))))))
        Sskip)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _realloc (Tfunction ((tptr tvoid) :: tulong :: nil)
                             (tptr tvoid) cc_default))
            ((Efield
               (Ederef (Etempvar _v (tptr (Tstruct __116 noattr)))
                 (Tstruct __116 noattr)) _data (tptr tint)) ::
             (Ebinop Omul
               (Efield
                 (Ederef (Etempvar _v (tptr (Tstruct __116 noattr)))
                   (Tstruct __116 noattr)) _len tulong) (Esizeof tint tulong)
               tulong) :: nil))
          (Sset _data (Etempvar _t'1 (tptr tvoid))))
        (Ssequence
          (Sifthenelse (Eunop Onotbool (Etempvar _data (tptr tint)) tint)
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))
            Sskip)
          (Ssequence
            (Sassign
              (Efield
                (Ederef (Etempvar _v (tptr (Tstruct __116 noattr)))
                  (Tstruct __116 noattr)) _data (tptr tint))
              (Etempvar _data (tptr tint)))
            (Ssequence
              (Sassign
                (Efield
                  (Ederef (Etempvar _v (tptr (Tstruct __116 noattr)))
                    (Tstruct __116 noattr)) _cap tulong)
                (Efield
                  (Ederef (Etempvar _v (tptr (Tstruct __116 noattr)))
                    (Tstruct __116 noattr)) _len tulong))
              (Sreturn (Some (Econst_int (Int.repr 1) tint))))))))))
|}.

Definition f_ok_emptied := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __116 noattr)) ::
              (__res, (Tstruct __116 noattr)) :: nil);
  fn_temps := ((_t'1, tbool) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _list_with (Tfunction
                         ((tptr (Tstruct __116 noattr)) :: tulong :: nil)
                         tvoid
                         {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __116 noattr))
         (tptr (Tstruct __116 noattr))) :: (Econst_int (Int.repr 8) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __116 noattr))
      (Evar __res (Tstruct __116 noattr))))
  (Ssequence
    (Scall None
      (Evar _list_push (Tfunction
                         ((tptr (Tstruct __116 noattr)) :: tint :: nil) tbool
                         cc_default))
      ((Eaddrof (Evar _v (Tstruct __116 noattr))
         (tptr (Tstruct __116 noattr))) :: (Econst_int (Int.repr 1) tint) ::
       nil))
    (Ssequence
      (Scall None
        (Evar _list_fit (Tfunction ((tptr (Tstruct __116 noattr)) :: nil)
                          tbool cc_default))
        ((Eaddrof (Evar _v (Tstruct __116 noattr))
           (tptr (Tstruct __116 noattr))) :: nil))
      (Ssequence
        (Scall None
          (Evar _list_clear (Tfunction ((tptr (Tstruct __116 noattr)) :: nil)
                              tvoid cc_default))
          ((Eaddrof (Evar _v (Tstruct __116 noattr))
             (tptr (Tstruct __116 noattr))) :: nil))
        (Ssequence
          (Scall (Some _t'1)
            (Evar _list_fit (Tfunction ((tptr (Tstruct __116 noattr)) :: nil)
                              tbool cc_default))
            ((Eaddrof (Evar _v (Tstruct __116 noattr))
               (tptr (Tstruct __116 noattr))) :: nil))
          (Sreturn (Some (Etempvar _t'1 tbool))))))))
|}.

Definition f_leak_kept := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __116 noattr)) ::
              (__res, (Tstruct __116 noattr)) :: nil);
  fn_temps := ((_t'1, tbool) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _list_with (Tfunction
                         ((tptr (Tstruct __116 noattr)) :: tulong :: nil)
                         tvoid
                         {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __116 noattr))
         (tptr (Tstruct __116 noattr))) :: (Econst_int (Int.repr 8) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __116 noattr))
      (Evar __res (Tstruct __116 noattr))))
  (Ssequence
    (Scall None
      (Evar _list_push (Tfunction
                         ((tptr (Tstruct __116 noattr)) :: tint :: nil) tbool
                         cc_default))
      ((Eaddrof (Evar _v (Tstruct __116 noattr))
         (tptr (Tstruct __116 noattr))) :: (Econst_int (Int.repr 1) tint) ::
       nil))
    (Ssequence
      (Scall (Some _t'1)
        (Evar _list_fit (Tfunction ((tptr (Tstruct __116 noattr)) :: nil)
                          tbool cc_default))
        ((Eaddrof (Evar _v (Tstruct __116 noattr))
           (tptr (Tstruct __116 noattr))) :: nil))
      (Sreturn (Some (Etempvar _t'1 tbool))))))
|}.

Definition f_ok_no_list := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __116 noattr)) ::
              (__res, (Tstruct __116 noattr)) :: nil);
  fn_temps := ((_t'1, tbool) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _list_with (Tfunction
                         ((tptr (Tstruct __116 noattr)) :: tulong :: nil)
                         tvoid
                         {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __116 noattr))
         (tptr (Tstruct __116 noattr))) :: (Econst_int (Int.repr 8) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __116 noattr))
      (Evar __res (Tstruct __116 noattr))))
  (Ssequence
    (Scall None
      (Evar _list_fit (Tfunction ((tptr (Tstruct __116 noattr)) :: nil) tbool
                        cc_default))
      ((Eaddrof (Evar _v (Tstruct __116 noattr))
         (tptr (Tstruct __116 noattr))) :: nil))
    (Ssequence
      (Scall (Some _t'1)
        (Evar _list_fit (Tfunction ((tptr (Tstruct __116 noattr)) :: nil)
                          tbool cc_default))
        ((Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) :: nil))
      (Sreturn (Some (Etempvar _t'1 tbool))))))
|}.

Definition f_leak_no_list := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __116 noattr)) ::
              (__res, (Tstruct __116 noattr)) :: nil);
  fn_temps := ((_t'1, tbool) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _list_with (Tfunction
                         ((tptr (Tstruct __116 noattr)) :: tulong :: nil)
                         tvoid
                         {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __116 noattr))
         (tptr (Tstruct __116 noattr))) :: (Econst_int (Int.repr 8) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __116 noattr))
      (Evar __res (Tstruct __116 noattr))))
  (Ssequence
    (Scall None
      (Evar _list_push (Tfunction
                         ((tptr (Tstruct __116 noattr)) :: tint :: nil) tbool
                         cc_default))
      ((Eaddrof (Evar _v (Tstruct __116 noattr))
         (tptr (Tstruct __116 noattr))) :: (Econst_int (Int.repr 1) tint) ::
       nil))
    (Ssequence
      (Scall (Some _t'1)
        (Evar _list_fit (Tfunction ((tptr (Tstruct __116 noattr)) :: nil)
                          tbool cc_default))
        ((Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) :: nil))
      (Sreturn (Some (Etempvar _t'1 tbool))))))
|}.

Definition f_ok_grown := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __116 noattr)) ::
              (__res, (Tstruct __116 noattr)) :: nil);
  fn_temps := ((_i, tint) :: (_t'1, tbool) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _list_with (Tfunction
                         ((tptr (Tstruct __116 noattr)) :: tulong :: nil)
                         tvoid
                         {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __116 noattr))
         (tptr (Tstruct __116 noattr))) :: (Econst_int (Int.repr 1) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __116 noattr))
      (Evar __res (Tstruct __116 noattr))))
  (Ssequence
    (Ssequence
      (Sset _i (Econst_int (Int.repr 0) tint))
      (Sloop
        (Ssequence
          (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                         (Econst_int (Int.repr 9) tint) tint)
            Sskip
            Sbreak)
          (Scall None
            (Evar _list_push (Tfunction
                               ((tptr (Tstruct __116 noattr)) :: tint :: nil)
                               tbool cc_default))
            ((Eaddrof (Evar _v (Tstruct __116 noattr))
               (tptr (Tstruct __116 noattr))) :: (Etempvar _i tint) :: nil)))
        (Sset _i
          (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
            tint))))
    (Ssequence
      (Sassign (Efield (Evar _v (Tstruct __116 noattr)) _len tulong)
        (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Scall (Some _t'1)
          (Evar _list_fit (Tfunction ((tptr (Tstruct __116 noattr)) :: nil)
                            tbool cc_default))
          ((Eaddrof (Evar _v (Tstruct __116 noattr))
             (tptr (Tstruct __116 noattr))) :: nil))
        (Sreturn (Some (Etempvar _t'1 tbool)))))))
|}.

Definition f_leak_grown := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __116 noattr)) ::
              (__res, (Tstruct __116 noattr)) :: nil);
  fn_temps := ((_i, tint) :: (_t'1, tbool) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _list_with (Tfunction
                         ((tptr (Tstruct __116 noattr)) :: tulong :: nil)
                         tvoid
                         {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __116 noattr))
         (tptr (Tstruct __116 noattr))) :: (Econst_int (Int.repr 1) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __116 noattr))
      (Evar __res (Tstruct __116 noattr))))
  (Ssequence
    (Ssequence
      (Sset _i (Econst_int (Int.repr 0) tint))
      (Sloop
        (Ssequence
          (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                         (Econst_int (Int.repr 9) tint) tint)
            Sskip
            Sbreak)
          (Scall None
            (Evar _list_push (Tfunction
                               ((tptr (Tstruct __116 noattr)) :: tint :: nil)
                               tbool cc_default))
            ((Eaddrof (Evar _v (Tstruct __116 noattr))
               (tptr (Tstruct __116 noattr))) :: (Etempvar _i tint) :: nil)))
        (Sset _i
          (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
            tint))))
    (Ssequence
      (Sassign (Efield (Evar _v (Tstruct __116 noattr)) _len tulong)
        (Ebinop Osub (Efield (Evar _v (Tstruct __116 noattr)) _len tulong)
          (Econst_int (Int.repr 8) tint) tulong))
      (Ssequence
        (Scall (Some _t'1)
          (Evar _list_fit (Tfunction ((tptr (Tstruct __116 noattr)) :: nil)
                            tbool cc_default))
          ((Eaddrof (Evar _v (Tstruct __116 noattr))
             (tptr (Tstruct __116 noattr))) :: nil))
        (Sreturn (Some (Etempvar _t'1 tbool)))))))
|}.

Definition f_leak_if_none := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __116 noattr)) :: (_w, (Tstruct __116 noattr)) ::
              (__res, (Tstruct __116 noattr)) ::
              (__res__1, (Tstruct __116 noattr)) :: nil);
  fn_temps := ((_t'1, tbool) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _list_with (Tfunction
                         ((tptr (Tstruct __116 noattr)) :: tulong :: nil)
                         tvoid
                         {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res__1 (Tstruct __116 noattr))
         (tptr (Tstruct __116 noattr))) :: (Econst_int (Int.repr 8) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __116 noattr))
      (Evar __res__1 (Tstruct __116 noattr))))
  (Ssequence
    (Ssequence
      (Scall None
        (Evar _list_with (Tfunction
                           ((tptr (Tstruct __116 noattr)) :: tulong :: nil)
                           tvoid
                           {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
        ((Eaddrof (Evar __res (Tstruct __116 noattr))
           (tptr (Tstruct __116 noattr))) ::
         (Econst_int (Int.repr 8) tint) :: nil))
      (Sassign (Evar _w (Tstruct __116 noattr))
        (Evar __res (Tstruct __116 noattr))))
    (Ssequence
      (Sifthenelse (Ebinop Oeq
                     (Efield (Evar _v (Tstruct __116 noattr)) _cap tulong)
                     (Econst_int (Int.repr 8) tint) tint)
        (Scall None
          (Evar _list_clear (Tfunction ((tptr (Tstruct __116 noattr)) :: nil)
                              tvoid cc_default))
          ((Eaddrof (Evar _w (Tstruct __116 noattr))
             (tptr (Tstruct __116 noattr))) :: nil))
        (Scall None
          (Evar _list_push (Tfunction
                             ((tptr (Tstruct __116 noattr)) :: tint :: nil)
                             tbool cc_default))
          ((Eaddrof (Evar _w (Tstruct __116 noattr))
             (tptr (Tstruct __116 noattr))) ::
           (Econst_int (Int.repr 1) tint) :: nil)))
      (Ssequence
        (Scall None
          (Evar _list_fit (Tfunction ((tptr (Tstruct __116 noattr)) :: nil)
                            tbool cc_default))
          ((Eaddrof (Evar _v (Tstruct __116 noattr))
             (tptr (Tstruct __116 noattr))) :: nil))
        (Ssequence
          (Scall (Some _t'1)
            (Evar _list_fit (Tfunction ((tptr (Tstruct __116 noattr)) :: nil)
                              tbool cc_default))
            ((Eaddrof (Evar _w (Tstruct __116 noattr))
               (tptr (Tstruct __116 noattr))) :: nil))
          (Sreturn (Some (Etempvar _t'1 tbool))))))))
|}.

Definition f_leak_unknown := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __116 noattr)) ::
              (__res, (Tstruct __116 noattr)) :: nil);
  fn_temps := ((_t'2, tbool) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _list_with (Tfunction
                         ((tptr (Tstruct __116 noattr)) :: tulong :: nil)
                         tvoid
                         {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __116 noattr))
         (tptr (Tstruct __116 noattr))) :: (Econst_int (Int.repr 8) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __116 noattr))
      (Evar __res (Tstruct __116 noattr))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _strcmp (Tfunction ((tptr tschar) :: (tptr tschar) :: nil) tint
                        cc_default))
        ((Evar ___stringlit_2 (tarray tschar 2)) ::
         (Evar ___stringlit_1 (tarray tschar 2)) :: nil))
      (Sifthenelse (Etempvar _t'1 tint)
        (Scall None
          (Evar _list_push (Tfunction
                             ((tptr (Tstruct __116 noattr)) :: tint :: nil)
                             tbool cc_default))
          ((Eaddrof (Evar _v (Tstruct __116 noattr))
             (tptr (Tstruct __116 noattr))) ::
           (Econst_int (Int.repr 1) tint) :: nil))
        Sskip))
    (Ssequence
      (Scall (Some _t'2)
        (Evar _list_fit (Tfunction ((tptr (Tstruct __116 noattr)) :: nil)
                          tbool cc_default))
        ((Eaddrof (Evar _v (Tstruct __116 noattr))
           (tptr (Tstruct __116 noattr))) :: nil))
      (Sreturn (Some (Etempvar _t'2 tbool))))))
|}.

Definition f_ok_known := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __116 noattr)) ::
              (__res, (Tstruct __116 noattr)) :: nil);
  fn_temps := ((_t'2, tbool) :: (_t'1, tulong) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _list_with (Tfunction
                         ((tptr (Tstruct __116 noattr)) :: tulong :: nil)
                         tvoid
                         {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __116 noattr))
         (tptr (Tstruct __116 noattr))) :: (Econst_int (Int.repr 8) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __116 noattr))
      (Evar __res (Tstruct __116 noattr))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _strlen (Tfunction ((tptr tschar) :: nil) tulong cc_default))
        ((Evar ___stringlit_3 (tarray tschar 5)) :: nil))
      (Sassign (Efield (Evar _v (Tstruct __116 noattr)) _len tulong)
        (Ebinop Osub (Etempvar _t'1 tulong) (Econst_int (Int.repr 4) tint)
          tulong)))
    (Ssequence
      (Scall (Some _t'2)
        (Evar _list_fit (Tfunction ((tptr (Tstruct __116 noattr)) :: nil)
                          tbool cc_default))
        ((Eaddrof (Evar _v (Tstruct __116 noattr))
           (tptr (Tstruct __116 noattr))) :: nil))
      (Sreturn (Some (Etempvar _t'2 tbool))))))
|}.

Definition f_leak_known := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __116 noattr)) ::
              (__res, (Tstruct __116 noattr)) :: nil);
  fn_temps := ((_t'2, tbool) :: (_t'1, tulong) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _list_with (Tfunction
                         ((tptr (Tstruct __116 noattr)) :: tulong :: nil)
                         tvoid
                         {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __116 noattr))
         (tptr (Tstruct __116 noattr))) :: (Econst_int (Int.repr 8) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __116 noattr))
      (Evar __res (Tstruct __116 noattr))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _strlen (Tfunction ((tptr tschar) :: nil) tulong cc_default))
        ((Evar ___stringlit_3 (tarray tschar 5)) :: nil))
      (Sassign (Efield (Evar _v (Tstruct __116 noattr)) _len tulong)
        (Ebinop Osub (Etempvar _t'1 tulong) (Econst_int (Int.repr 3) tint)
          tulong)))
    (Ssequence
      (Scall (Some _t'2)
        (Evar _list_fit (Tfunction ((tptr (Tstruct __116 noattr)) :: nil)
                          tbool cc_default))
        ((Eaddrof (Evar _v (Tstruct __116 noattr))
           (tptr (Tstruct __116 noattr))) :: nil))
      (Sreturn (Some (Etempvar _t'2 tbool))))))
|}.

Definition f_ok_copied := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __116 noattr)) :: (_n, (tarray tulong 2)) ::
              (_len, tulong) :: (__res, (Tstruct __116 noattr)) :: nil);
  fn_temps := ((_t'1, tbool) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _list_with (Tfunction
                         ((tptr (Tstruct __116 noattr)) :: tulong :: nil)
                         tvoid
                         {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __116 noattr))
         (tptr (Tstruct __116 noattr))) :: (Econst_int (Int.repr 8) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __116 noattr))
      (Evar __res (Tstruct __116 noattr))))
  (Ssequence
    (Sassign
      (Ederef
        (Ebinop Oadd (Evar _n (tarray tulong 2))
          (Econst_int (Int.repr 0) tint) (tptr tulong)) tulong)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sassign
        (Ederef
          (Ebinop Oadd (Evar _n (tarray tulong 2))
            (Econst_int (Int.repr 1) tint) (tptr tulong)) tulong)
        (Econst_int (Int.repr 3) tint))
      (Ssequence
        (Scall None
          (Evar _memcpy (Tfunction
                          ((tptr tvoid) :: (tptr tvoid) :: tulong :: nil)
                          (tptr tvoid) cc_default))
          ((Eaddrof (Evar _len tulong) (tptr tulong)) ::
           (Ebinop Oadd (Evar _n (tarray tulong 2))
             (Econst_int (Int.repr 0) tint) (tptr tulong)) ::
           (Esizeof tulong tulong) :: nil))
        (Ssequence
          (Sassign (Efield (Evar _v (Tstruct __116 noattr)) _len tulong)
            (Evar _len tulong))
          (Ssequence
            (Scall (Some _t'1)
              (Evar _list_fit (Tfunction
                                ((tptr (Tstruct __116 noattr)) :: nil) tbool
                                cc_default))
              ((Eaddrof (Evar _v (Tstruct __116 noattr))
                 (tptr (Tstruct __116 noattr))) :: nil))
            (Sreturn (Some (Etempvar _t'1 tbool)))))))))
|}.

Definition f_leak_copied := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __116 noattr)) :: (_n, (tarray tulong 2)) ::
              (_len, tulong) :: (__res, (Tstruct __116 noattr)) :: nil);
  fn_temps := ((_t'1, tbool) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _list_with (Tfunction
                         ((tptr (Tstruct __116 noattr)) :: tulong :: nil)
                         tvoid
                         {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __116 noattr))
         (tptr (Tstruct __116 noattr))) :: (Econst_int (Int.repr 8) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __116 noattr))
      (Evar __res (Tstruct __116 noattr))))
  (Ssequence
    (Sassign
      (Ederef
        (Ebinop Oadd (Evar _n (tarray tulong 2))
          (Econst_int (Int.repr 0) tint) (tptr tulong)) tulong)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sassign
        (Ederef
          (Ebinop Oadd (Evar _n (tarray tulong 2))
            (Econst_int (Int.repr 1) tint) (tptr tulong)) tulong)
        (Econst_int (Int.repr 3) tint))
      (Ssequence
        (Scall None
          (Evar _memcpy (Tfunction
                          ((tptr tvoid) :: (tptr tvoid) :: tulong :: nil)
                          (tptr tvoid) cc_default))
          ((Eaddrof (Evar _len tulong) (tptr tulong)) ::
           (Ebinop Oadd (Evar _n (tarray tulong 2))
             (Econst_int (Int.repr 1) tint) (tptr tulong)) ::
           (Esizeof tulong tulong) :: nil))
        (Ssequence
          (Sassign (Efield (Evar _v (Tstruct __116 noattr)) _len tulong)
            (Evar _len tulong))
          (Ssequence
            (Scall (Some _t'1)
              (Evar _list_fit (Tfunction
                                ((tptr (Tstruct __116 noattr)) :: nil) tbool
                                cc_default))
              ((Eaddrof (Evar _v (Tstruct __116 noattr))
                 (tptr (Tstruct __116 noattr))) :: nil))
            (Sreturn (Some (Etempvar _t'1 tbool)))))))))
|}.

Definition f_on_failure := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Scall None (Evar _puts (Tfunction ((tptr tschar) :: nil) tint cc_default))
  ((Evar ___stringlit_4 (tarray tschar 7)) :: nil))
|}.

Definition v_handler := {|
  gvar_info := (tptr (Tfunction nil tvoid cc_default));
  gvar_init := (Init_addrof _on_failure (Ptrofs.repr 0) :: nil);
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
(Ssequence
  (Scall None (Evar _handler (tptr (Tfunction nil tvoid cc_default))) nil)
  (Scall None (Evar _abort (Tfunction nil tvoid cc_default)) nil))
|}.

Definition f_complain := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Scall None (Evar _puts (Tfunction ((tptr tschar) :: nil) tint cc_default))
  ((Evar ___stringlit_4 (tarray tschar 7)) :: nil))
|}.

Definition f_ok_ends := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __116 noattr)) :: (_x, tint) ::
              (__res, (Tstruct __116 noattr)) :: nil);
  fn_temps := ((_t'1, tbool) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _list_with (Tfunction
                         ((tptr (Tstruct __116 noattr)) :: tulong :: nil)
                         tvoid
                         {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __116 noattr))
         (tptr (Tstruct __116 noattr))) :: (Econst_int (Int.repr 8) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __116 noattr))
      (Evar __res (Tstruct __116 noattr))))
  (Ssequence
    (Sassign (Evar _x tint) (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sifthenelse (Ebinop Ogt (Eaddrof (Evar _x tint) (tptr tint))
                     (Efield (Evar _v (Tstruct __116 noattr)) _data
                       (tptr tint)) tint)
        (Ssequence
          (Scall None
            (Evar _list_push (Tfunction
                               ((tptr (Tstruct __116 noattr)) :: tint :: nil)
                               tbool cc_default))
            ((Eaddrof (Evar _v (Tstruct __116 noattr))
               (tptr (Tstruct __116 noattr))) ::
             (Econst_int (Int.repr 1) tint) :: nil))
          (Scall None (Evar _fail (Tfunction nil tvoid cc_default)) nil))
        Sskip)
      (Ssequence
        (Scall (Some _t'1)
          (Evar _list_fit (Tfunction ((tptr (Tstruct __116 noattr)) :: nil)
                            tbool cc_default))
          ((Eaddrof (Evar _v (Tstruct __116 noattr))
             (tptr (Tstruct __116 noattr))) :: nil))
        (Sreturn (Some (Etempvar _t'1 tbool)))))))
|}.

Definition f_leak_goes_on := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __116 noattr)) :: (_x, tint) ::
              (__res, (Tstruct __116 noattr)) :: nil);
  fn_temps := ((_t'1, tbool) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _list_with (Tfunction
                         ((tptr (Tstruct __116 noattr)) :: tulong :: nil)
                         tvoid
                         {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __116 noattr))
         (tptr (Tstruct __116 noattr))) :: (Econst_int (Int.repr 8) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __116 noattr))
      (Evar __res (Tstruct __116 noattr))))
  (Ssequence
    (Sassign (Evar _x tint) (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sifthenelse (Ebinop Ogt (Eaddrof (Evar _x tint) (tptr tint))
                     (Efield (Evar _v (Tstruct __116 noattr)) _data
                       (tptr tint)) tint)
        (Ssequence
          (Scall None
            (Evar _list_push (Tfunction
                               ((tptr (Tstruct __116 noattr)) :: tint :: nil)
                               tbool cc_default))
            ((Eaddrof (Evar _v (Tstruct __116 noattr))
               (tptr (Tstruct __116 noattr))) ::
             (Econst_int (Int.repr 1) tint) :: nil))
          (Scall None (Evar _complain (Tfunction nil tvoid cc_default)) nil))
        Sskip)
      (Ssequence
        (Scall (Some _t'1)
          (Evar _list_fit (Tfunction ((tptr (Tstruct __116 noattr)) :: nil)
                            tbool cc_default))
          ((Eaddrof (Evar _v (Tstruct __116 noattr))
             (tptr (Tstruct __116 noattr))) :: nil))
        (Sreturn (Some (Etempvar _t'1 tbool)))))))
|}.

Definition f_wrong_rand := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __116 noattr)) ::
              (__res, (Tstruct __116 noattr)) :: nil);
  fn_temps := ((_t'1, tbool) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _list_with (Tfunction
                         ((tptr (Tstruct __116 noattr)) :: tulong :: nil)
                         tvoid
                         {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __116 noattr))
         (tptr (Tstruct __116 noattr))) :: (Econst_int (Int.repr 8) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __116 noattr))
      (Evar __res (Tstruct __116 noattr))))
  (Ssequence
    (Scall None (Evar _rand (Tfunction nil tint cc_default)) nil)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _list_fit (Tfunction ((tptr (Tstruct __116 noattr)) :: nil)
                          tbool cc_default))
        ((Eaddrof (Evar _v (Tstruct __116 noattr))
           (tptr (Tstruct __116 noattr))) :: nil))
      (Sreturn (Some (Etempvar _t'1 tbool))))))
|}.

Definition v_pool := {|
  gvar_info := (tarray tint 8);
  gvar_init := (Init_space 32 :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition f_list_from_pool := {|
  fn_return := tvoid;
  fn_callconv := {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|};
  fn_params := ((__res, (tptr (Tstruct __116 noattr))) :: (_n, tulong) ::
                nil);
  fn_vars := ((_v, (Tstruct __116 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _v (Tstruct __116 noattr)) _len tulong)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sassign (Efield (Evar _v (Tstruct __116 noattr)) _cap tulong)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sassign (Efield (Evar _v (Tstruct __116 noattr)) _data (tptr tint))
        (Ebinop Oadd (Evar _pool (tarray tint 8))
          (Econst_int (Int.repr 0) tint) (tptr tint)))
      (Ssequence
        (Sassign
          (Ederef (Etempvar __res (tptr (Tstruct __116 noattr)))
            (Tstruct __116 noattr)) (Evar _v (Tstruct __116 noattr)))
        (Sreturn None)))))
|}.

Definition f_list_in := {|
  fn_return := tvoid;
  fn_callconv := {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|};
  fn_params := ((__res, (tptr (Tstruct __116 noattr))) ::
                (_places, (tptr (tptr tint))) :: (_n, tulong) :: nil);
  fn_vars := ((_v, (Tstruct __116 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _v (Tstruct __116 noattr)) _len tulong)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sassign (Efield (Evar _v (Tstruct __116 noattr)) _cap tulong)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sassign (Efield (Evar _v (Tstruct __116 noattr)) _data (tptr tint))
        (Ederef
          (Ebinop Oadd (Etempvar _places (tptr (tptr tint)))
            (Etempvar _n tulong) (tptr (tptr tint))) (tptr tint)))
      (Ssequence
        (Sassign
          (Ederef (Etempvar __res (tptr (Tstruct __116 noattr)))
            (Tstruct __116 noattr)) (Evar _v (Tstruct __116 noattr)))
        (Sreturn None)))))
|}.

Definition f_leak_pool := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __116 noattr)) :: (_w, (Tstruct __116 noattr)) ::
              (__res, (Tstruct __116 noattr)) ::
              (__res__1, (Tstruct __116 noattr)) :: nil);
  fn_temps := ((_t'1, tbool) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _list_with (Tfunction
                         ((tptr (Tstruct __116 noattr)) :: tulong :: nil)
                         tvoid
                         {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res__1 (Tstruct __116 noattr))
         (tptr (Tstruct __116 noattr))) :: (Econst_int (Int.repr 8) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __116 noattr))
      (Evar __res__1 (Tstruct __116 noattr))))
  (Ssequence
    (Scall None
      (Evar _list_fit (Tfunction ((tptr (Tstruct __116 noattr)) :: nil) tbool
                        cc_default))
      ((Eaddrof (Evar _v (Tstruct __116 noattr))
         (tptr (Tstruct __116 noattr))) :: nil))
    (Ssequence
      (Ssequence
        (Scall None
          (Evar _list_from_pool (Tfunction
                                  ((tptr (Tstruct __116 noattr)) :: tulong ::
                                   nil) tvoid
                                  {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
          ((Eaddrof (Evar __res (Tstruct __116 noattr))
             (tptr (Tstruct __116 noattr))) ::
           (Econst_int (Int.repr 8) tint) :: nil))
        (Sassign (Evar _w (Tstruct __116 noattr))
          (Evar __res (Tstruct __116 noattr))))
      (Ssequence
        (Scall (Some _t'1)
          (Evar _list_fit (Tfunction ((tptr (Tstruct __116 noattr)) :: nil)
                            tbool cc_default))
          ((Eaddrof (Evar _w (Tstruct __116 noattr))
             (tptr (Tstruct __116 noattr))) :: nil))
        (Sreturn (Some (Etempvar _t'1 tbool)))))))
|}.

Definition f_leak_place := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __116 noattr)) :: (_w, (Tstruct __116 noattr)) ::
              (_here, (tarray tint 2)) ::
              (_places, (tarray (tptr tint) 1)) ::
              (__res, (Tstruct __116 noattr)) ::
              (__res__1, (Tstruct __116 noattr)) :: nil);
  fn_temps := ((_t'1, tbool) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _list_with (Tfunction
                         ((tptr (Tstruct __116 noattr)) :: tulong :: nil)
                         tvoid
                         {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res__1 (Tstruct __116 noattr))
         (tptr (Tstruct __116 noattr))) :: (Econst_int (Int.repr 8) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __116 noattr))
      (Evar __res__1 (Tstruct __116 noattr))))
  (Ssequence
    (Scall None
      (Evar _list_fit (Tfunction ((tptr (Tstruct __116 noattr)) :: nil) tbool
                        cc_default))
      ((Eaddrof (Evar _v (Tstruct __116 noattr))
         (tptr (Tstruct __116 noattr))) :: nil))
    (Ssequence
      (Sassign
        (Ederef
          (Ebinop Oadd (Evar _places (tarray (tptr tint) 1))
            (Econst_int (Int.repr 0) tint) (tptr (tptr tint))) (tptr tint))
        (Evar _here (tarray tint 2)))
      (Ssequence
        (Ssequence
          (Scall None
            (Evar _list_in (Tfunction
                             ((tptr (Tstruct __116 noattr)) ::
                              (tptr (tptr tint)) :: tulong :: nil) tvoid
                             {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
            ((Eaddrof (Evar __res (Tstruct __116 noattr))
               (tptr (Tstruct __116 noattr))) ::
             (Evar _places (tarray (tptr tint) 1)) ::
             (Econst_int (Int.repr 0) tint) :: nil))
          (Sassign (Evar _w (Tstruct __116 noattr))
            (Evar __res (Tstruct __116 noattr))))
        (Ssequence
          (Scall (Some _t'1)
            (Evar _list_fit (Tfunction ((tptr (Tstruct __116 noattr)) :: nil)
                              tbool cc_default))
            ((Eaddrof (Evar _w (Tstruct __116 noattr))
               (tptr (Tstruct __116 noattr))) :: nil))
          (Sreturn (Some (Etempvar _t'1 tbool))))))))
|}.

Definition f_text_new := {|
  fn_return := tvoid;
  fn_callconv := {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|};
  fn_params := ((__res, (tptr (Tstruct __243 noattr))) :: nil);
  fn_vars := ((_t, (Tstruct __243 noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _t (Tstruct __243 noattr)) _len tulong)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sassign (Efield (Evar _t (Tstruct __243 noattr)) _cap tulong)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 8) tint) :: nil))
        (Sassign
          (Efield (Evar _t (Tstruct __243 noattr)) _data (tptr tschar))
          (Etempvar _t'1 (tptr tvoid))))
      (Ssequence
        (Sifthenelse (Efield (Evar _t (Tstruct __243 noattr)) _data
                       (tptr tschar))
          (Ssequence
            (Sassign (Efield (Evar _t (Tstruct __243 noattr)) _cap tulong)
              (Econst_int (Int.repr 8) tint))
            (Sassign
              (Ederef
                (Ebinop Oadd
                  (Efield (Evar _t (Tstruct __243 noattr)) _data
                    (tptr tschar)) (Econst_int (Int.repr 0) tint)
                  (tptr tschar)) tschar) (Econst_int (Int.repr 0) tint)))
          Sskip)
        (Ssequence
          (Sassign
            (Ederef (Etempvar __res (tptr (Tstruct __243 noattr)))
              (Tstruct __243 noattr)) (Evar _t (Tstruct __243 noattr)))
          (Sreturn None))))))
|}.

Definition f_text_free := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_t, (tptr (Tstruct __243 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Efield
       (Ederef (Etempvar _t (tptr (Tstruct __243 noattr)))
         (Tstruct __243 noattr)) _data (tptr tschar)) :: nil))
  (Ssequence
    (Sassign
      (Efield
        (Ederef (Etempvar _t (tptr (Tstruct __243 noattr)))
          (Tstruct __243 noattr)) _data (tptr tschar))
      (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _t (tptr (Tstruct __243 noattr)))
            (Tstruct __243 noattr)) _len tulong)
        (Econst_int (Int.repr 0) tint))
      (Sassign
        (Efield
          (Ederef (Etempvar _t (tptr (Tstruct __243 noattr)))
            (Tstruct __243 noattr)) _cap tulong)
        (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_text_print := {|
  fn_return := tbool;
  fn_callconv := {|cc_vararg:=(Some 2); cc_unproto:=false; cc_structret:=false|};
  fn_params := ((_t, (tptr (Tstruct __243 noattr))) ::
                (_format, (tptr tschar)) :: nil);
  fn_vars := ((_args, (tarray tulong 3)) :: nil);
  fn_temps := ((_n, tint) :: (_m, tint) :: (_old, (tptr tschar)) ::
               (_cap, tulong) :: (_data, (tptr tschar)) :: (_t'3, tint) ::
               (_t'2, (tptr tvoid)) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Sset _old (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Scall None
      (Evar ___builtin_va_start (Tfunction ((tptr tvoid) :: nil) tvoid
                                  cc_default))
      ((Evar _args (tarray tulong 3)) :: nil))
    (Ssequence
      (Ssequence
        (Scall (Some _t'1)
          (Evar _vsnprintf (Tfunction
                             ((tptr tschar) :: tulong :: (tptr tschar) ::
                              (tptr tulong) :: nil) tint cc_default))
          ((Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) ::
           (Econst_int (Int.repr 0) tint) ::
           (Etempvar _format (tptr tschar)) ::
           (Evar _args (tarray tulong 3)) :: nil))
        (Sset _n (Etempvar _t'1 tint)))
      (Ssequence
        (Sifthenelse (Ebinop Olt (Etempvar _n tint)
                       (Econst_int (Int.repr 0) tint) tint)
          (Sreturn (Some (Econst_int (Int.repr 0) tint)))
          Sskip)
        (Ssequence
          (Sifthenelse (Ebinop Ogt
                         (Ebinop Oadd
                           (Ebinop Oadd
                             (Efield
                               (Ederef
                                 (Etempvar _t (tptr (Tstruct __243 noattr)))
                                 (Tstruct __243 noattr)) _len tulong)
                             (Etempvar _n tint) tulong)
                           (Econst_int (Int.repr 1) tint) tulong)
                         (Efield
                           (Ederef
                             (Etempvar _t (tptr (Tstruct __243 noattr)))
                             (Tstruct __243 noattr)) _cap tulong) tint)
            (Ssequence
              (Sset _cap
                (Ebinop Oadd
                  (Ebinop Oadd
                    (Efield
                      (Ederef (Etempvar _t (tptr (Tstruct __243 noattr)))
                        (Tstruct __243 noattr)) _len tulong)
                    (Etempvar _n tint) tulong) (Econst_int (Int.repr 1) tint)
                  tulong))
              (Ssequence
                (Ssequence
                  (Scall (Some _t'2)
                    (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                                    cc_default))
                    ((Etempvar _cap tulong) :: nil))
                  (Sset _data (Etempvar _t'2 (tptr tvoid))))
                (Ssequence
                  (Sifthenelse (Eunop Onotbool (Etempvar _data (tptr tschar))
                                 tint)
                    (Sreturn (Some (Econst_int (Int.repr 0) tint)))
                    Sskip)
                  (Ssequence
                    (Sifthenelse (Ebinop Ogt
                                   (Efield
                                     (Ederef
                                       (Etempvar _t (tptr (Tstruct __243 noattr)))
                                       (Tstruct __243 noattr)) _len tulong)
                                   (Econst_int (Int.repr 0) tint) tint)
                      (Scall None
                        (Evar _memcpy (Tfunction
                                        ((tptr tvoid) :: (tptr tvoid) ::
                                         tulong :: nil) (tptr tvoid)
                                        cc_default))
                        ((Etempvar _data (tptr tschar)) ::
                         (Efield
                           (Ederef
                             (Etempvar _t (tptr (Tstruct __243 noattr)))
                             (Tstruct __243 noattr)) _data (tptr tschar)) ::
                         (Efield
                           (Ederef
                             (Etempvar _t (tptr (Tstruct __243 noattr)))
                             (Tstruct __243 noattr)) _len tulong) :: nil))
                      Sskip)
                    (Ssequence
                      (Sset _old
                        (Efield
                          (Ederef (Etempvar _t (tptr (Tstruct __243 noattr)))
                            (Tstruct __243 noattr)) _data (tptr tschar)))
                      (Ssequence
                        (Sassign
                          (Efield
                            (Ederef
                              (Etempvar _t (tptr (Tstruct __243 noattr)))
                              (Tstruct __243 noattr)) _data (tptr tschar))
                          (Etempvar _data (tptr tschar)))
                        (Sassign
                          (Efield
                            (Ederef
                              (Etempvar _t (tptr (Tstruct __243 noattr)))
                              (Tstruct __243 noattr)) _cap tulong)
                          (Etempvar _cap tulong))))))))
            Sskip)
          (Ssequence
            (Scall None
              (Evar ___builtin_va_start (Tfunction ((tptr tvoid) :: nil)
                                          tvoid cc_default))
              ((Evar _args (tarray tulong 3)) :: nil))
            (Ssequence
              (Ssequence
                (Scall (Some _t'3)
                  (Evar _vsnprintf (Tfunction
                                     ((tptr tschar) :: tulong ::
                                      (tptr tschar) :: (tptr tulong) :: nil)
                                     tint cc_default))
                  ((Ebinop Oadd
                     (Efield
                       (Ederef (Etempvar _t (tptr (Tstruct __243 noattr)))
                         (Tstruct __243 noattr)) _data (tptr tschar))
                     (Efield
                       (Ederef (Etempvar _t (tptr (Tstruct __243 noattr)))
                         (Tstruct __243 noattr)) _len tulong) (tptr tschar)) ::
                   (Ebinop Osub
                     (Efield
                       (Ederef (Etempvar _t (tptr (Tstruct __243 noattr)))
                         (Tstruct __243 noattr)) _cap tulong)
                     (Efield
                       (Ederef (Etempvar _t (tptr (Tstruct __243 noattr)))
                         (Tstruct __243 noattr)) _len tulong) tulong) ::
                   (Etempvar _format (tptr tschar)) ::
                   (Evar _args (tarray tulong 3)) :: nil))
                (Sset _m (Etempvar _t'3 tint)))
              (Ssequence
                (Scall None
                  (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                cc_default))
                  ((Etempvar _old (tptr tschar)) :: nil))
                (Ssequence
                  (Sifthenelse (Ebinop One (Etempvar _m tint)
                                 (Etempvar _n tint) tint)
                    (Ssequence
                      (Sassign
                        (Ederef
                          (Ebinop Oadd
                            (Efield
                              (Ederef
                                (Etempvar _t (tptr (Tstruct __243 noattr)))
                                (Tstruct __243 noattr)) _data (tptr tschar))
                            (Efield
                              (Ederef
                                (Etempvar _t (tptr (Tstruct __243 noattr)))
                                (Tstruct __243 noattr)) _len tulong)
                            (tptr tschar)) tschar)
                        (Econst_int (Int.repr 0) tint))
                      (Sreturn (Some (Econst_int (Int.repr 0) tint))))
                    Sskip)
                  (Ssequence
                    (Sassign
                      (Efield
                        (Ederef (Etempvar _t (tptr (Tstruct __243 noattr)))
                          (Tstruct __243 noattr)) _len tulong)
                      (Ebinop Oadd
                        (Efield
                          (Ederef (Etempvar _t (tptr (Tstruct __243 noattr)))
                            (Tstruct __243 noattr)) _len tulong)
                        (Etempvar _n tint) tulong))
                    (Sreturn (Some (Econst_int (Int.repr 1) tint)))))))))))))
|}.

Definition f_text_print_badly := {|
  fn_return := tbool;
  fn_callconv := {|cc_vararg:=(Some 2); cc_unproto:=false; cc_structret:=false|};
  fn_params := ((_t, (tptr (Tstruct __243 noattr))) ::
                (_format, (tptr tschar)) :: nil);
  fn_vars := ((_args, (tarray tulong 3)) :: nil);
  fn_temps := ((_n, tint) :: (_data, (tptr tschar)) ::
               (_t'2, (tptr tvoid)) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar ___builtin_va_start (Tfunction ((tptr tvoid) :: nil) tvoid
                                cc_default))
    ((Evar _args (tarray tulong 3)) :: nil))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _vsnprintf (Tfunction
                           ((tptr tschar) :: tulong :: (tptr tschar) ::
                            (tptr tulong) :: nil) tint cc_default))
        ((Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) ::
         (Econst_int (Int.repr 0) tint) ::
         (Etempvar _format (tptr tschar)) ::
         (Evar _args (tarray tulong 3)) :: nil))
      (Sset _n (Etempvar _t'1 tint)))
    (Ssequence
      (Sifthenelse (Ebinop Olt (Etempvar _n tint)
                     (Econst_int (Int.repr 0) tint) tint)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))
        Sskip)
      (Ssequence
        (Ssequence
          (Scall (Some _t'2)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Ebinop Oadd (Etempvar _n tint) (Econst_int (Int.repr 1) tint)
               tint) :: nil))
          (Sset _data (Etempvar _t'2 (tptr tvoid))))
        (Ssequence
          (Sifthenelse (Eunop Onotbool (Etempvar _data (tptr tschar)) tint)
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))
            Sskip)
          (Ssequence
            (Scall None
              (Evar ___builtin_va_start (Tfunction ((tptr tvoid) :: nil)
                                          tvoid cc_default))
              ((Evar _args (tarray tulong 3)) :: nil))
            (Ssequence
              (Scall None
                (Evar _vsnprintf (Tfunction
                                   ((tptr tschar) :: tulong ::
                                    (tptr tschar) :: (tptr tulong) :: nil)
                                   tint cc_default))
                ((Etempvar _data (tptr tschar)) ::
                 (Ebinop Oadd (Etempvar _n tint)
                   (Econst_int (Int.repr 1) tint) tint) ::
                 (Etempvar _format (tptr tschar)) ::
                 (Evar _args (tarray tulong 3)) :: nil))
              (Ssequence
                (Sassign
                  (Efield
                    (Ederef (Etempvar _t (tptr (Tstruct __243 noattr)))
                      (Tstruct __243 noattr)) _data (tptr tschar))
                  (Etempvar _data (tptr tschar)))
                (Ssequence
                  (Sassign
                    (Efield
                      (Ederef (Etempvar _t (tptr (Tstruct __243 noattr)))
                        (Tstruct __243 noattr)) _len tulong)
                    (Etempvar _n tint))
                  (Ssequence
                    (Sassign
                      (Efield
                        (Ederef (Etempvar _t (tptr (Tstruct __243 noattr)))
                          (Tstruct __243 noattr)) _cap tulong)
                      (Ebinop Oadd (Etempvar _n tint)
                        (Econst_int (Int.repr 1) tint) tint))
                    (Sreturn (Some (Econst_int (Int.repr 1) tint)))))))))))))
|}.

Definition f_text_drop := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_t, (tptr (Tstruct __243 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sifthenelse (Ebinop Ogt
               (Efield
                 (Ederef (Etempvar _t (tptr (Tstruct __243 noattr)))
                   (Tstruct __243 noattr)) _len tulong)
               (Econst_int (Int.repr 0) tint) tint)
  (Scall None
    (Evar _text_free (Tfunction ((tptr (Tstruct __243 noattr)) :: nil) tvoid
                       cc_default))
    ((Etempvar _t (tptr (Tstruct __243 noattr))) :: nil))
  Sskip)
|}.

Definition f_ok_printed := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_t, (Tstruct __243 noattr)) ::
              (__res, (Tstruct __243 noattr)) ::
              (__res__1, (Tstruct __243 noattr)) :: nil);
  fn_temps := ((_n, tint) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _text_new (Tfunction ((tptr (Tstruct __243 noattr)) :: nil) tvoid
                        {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res__1 (Tstruct __243 noattr))
         (tptr (Tstruct __243 noattr))) :: nil))
    (Sassign (Evar _t (Tstruct __243 noattr))
      (Evar __res__1 (Tstruct __243 noattr))))
  (Ssequence
    (Sset _n (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Scall None
        (Evar _text_print (Tfunction
                            ((tptr (Tstruct __243 noattr)) ::
                             (tptr tschar) :: nil) tbool
                            {|cc_vararg:=(Some 2); cc_unproto:=false; cc_structret:=false|}))
        ((Eaddrof (Evar _t (Tstruct __243 noattr))
           (tptr (Tstruct __243 noattr))) ::
         (Evar ___stringlit_5 (tarray tschar 3)) ::
         (Econst_int (Int.repr 5) tint) :: nil))
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _strcmp (Tfunction ((tptr tschar) :: (tptr tschar) :: nil)
                            tint cc_default))
            ((Evar ___stringlit_2 (tarray tschar 2)) ::
             (Evar ___stringlit_1 (tarray tschar 2)) :: nil))
          (Sset _n (Etempvar _t'1 tint)))
        (Ssequence
          (Scall None
            (Evar _text_free (Tfunction
                               ((tptr (Tstruct __243 noattr)) :: nil) tvoid
                               cc_default))
            ((Eaddrof (Evar _t (Tstruct __243 noattr))
               (tptr (Tstruct __243 noattr))) :: nil))
          (Ssequence
            (Ssequence
              (Scall None
                (Evar _text_new (Tfunction
                                  ((tptr (Tstruct __243 noattr)) :: nil)
                                  tvoid
                                  {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
                ((Eaddrof (Evar __res (Tstruct __243 noattr))
                   (tptr (Tstruct __243 noattr))) :: nil))
              (Sassign (Evar _t (Tstruct __243 noattr))
                (Evar __res (Tstruct __243 noattr))))
            (Ssequence
              (Sifthenelse (Ebinop One
                             (Efield (Evar _t (Tstruct __243 noattr)) _cap
                               tulong) (Econst_int (Int.repr 8) tint) tint)
                (Sreturn (Some (Etempvar _n tint)))
                Sskip)
              (Ssequence
                (Scall None
                  (Evar _text_print (Tfunction
                                      ((tptr (Tstruct __243 noattr)) ::
                                       (tptr tschar) :: nil) tbool
                                      {|cc_vararg:=(Some 2); cc_unproto:=false; cc_structret:=false|}))
                  ((Eaddrof (Evar _t (Tstruct __243 noattr))
                     (tptr (Tstruct __243 noattr))) ::
                   (Evar ___stringlit_7 (tarray tschar 3)) ::
                   (Evar ___stringlit_6 (tarray tschar 2)) :: nil))
                (Ssequence
                  (Scall None
                    (Evar _text_free (Tfunction
                                       ((tptr (Tstruct __243 noattr)) :: nil)
                                       tvoid cc_default))
                    ((Eaddrof (Evar _t (Tstruct __243 noattr))
                       (tptr (Tstruct __243 noattr))) :: nil))
                  (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))))))
|}.

Definition f_leak_printed := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_t, (Tstruct __243 noattr)) ::
              (__res, (Tstruct __243 noattr)) :: nil);
  fn_temps := ((_t'1, tbool) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _text_new (Tfunction ((tptr (Tstruct __243 noattr)) :: nil) tvoid
                        {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __243 noattr))
         (tptr (Tstruct __243 noattr))) :: nil))
    (Sassign (Evar _t (Tstruct __243 noattr))
      (Evar __res (Tstruct __243 noattr))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _text_print (Tfunction
                            ((tptr (Tstruct __243 noattr)) ::
                             (tptr tschar) :: nil) tbool
                            {|cc_vararg:=(Some 2); cc_unproto:=false; cc_structret:=false|}))
        ((Eaddrof (Evar _t (Tstruct __243 noattr))
           (tptr (Tstruct __243 noattr))) ::
         (Evar ___stringlit_5 (tarray tschar 3)) ::
         (Econst_int (Int.repr 5) tint) :: nil))
      (Sifthenelse (Eunop Onotbool (Etempvar _t'1 tbool) tint)
        (Sreturn (Some (Econst_int (Int.repr 1) tint)))
        Sskip))
    (Ssequence
      (Sifthenelse (Ebinop Oeq
                     (Efield (Evar _t (Tstruct __243 noattr)) _cap tulong)
                     (Econst_int (Int.repr 0) tint) tint)
        (Sreturn (Some (Econst_int (Int.repr 2) tint)))
        Sskip)
      (Ssequence
        (Scall None
          (Evar _text_free (Tfunction ((tptr (Tstruct __243 noattr)) :: nil)
                             tvoid cc_default))
          ((Eaddrof (Evar _t (Tstruct __243 noattr))
             (tptr (Tstruct __243 noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_leak_length := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_t, (Tstruct __243 noattr)) ::
              (__res, (Tstruct __243 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _text_new (Tfunction ((tptr (Tstruct __243 noattr)) :: nil) tvoid
                        {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __243 noattr))
         (tptr (Tstruct __243 noattr))) :: nil))
    (Sassign (Evar _t (Tstruct __243 noattr))
      (Evar __res (Tstruct __243 noattr))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq
                   (Efield (Evar _t (Tstruct __243 noattr)) _cap tulong)
                   (Econst_int (Int.repr 0) tint) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _text_print (Tfunction
                            ((tptr (Tstruct __243 noattr)) ::
                             (tptr tschar) :: nil) tbool
                            {|cc_vararg:=(Some 2); cc_unproto:=false; cc_structret:=false|}))
        ((Eaddrof (Evar _t (Tstruct __243 noattr))
           (tptr (Tstruct __243 noattr))) ::
         (Evar ___stringlit_5 (tarray tschar 3)) ::
         (Econst_int (Int.repr 5) tint) :: nil))
      (Ssequence
        (Scall None
          (Evar _text_drop (Tfunction ((tptr (Tstruct __243 noattr)) :: nil)
                             tvoid cc_default))
          ((Eaddrof (Evar _t (Tstruct __243 noattr))
             (tptr (Tstruct __243 noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_leak_other_text := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_t, (Tstruct __243 noattr)) :: (_u, (Tstruct __243 noattr)) ::
              (__res, (Tstruct __243 noattr)) ::
              (__res__1, (Tstruct __243 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _text_new (Tfunction ((tptr (Tstruct __243 noattr)) :: nil) tvoid
                        {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res__1 (Tstruct __243 noattr))
         (tptr (Tstruct __243 noattr))) :: nil))
    (Sassign (Evar _t (Tstruct __243 noattr))
      (Evar __res__1 (Tstruct __243 noattr))))
  (Ssequence
    (Ssequence
      (Scall None
        (Evar _text_new (Tfunction ((tptr (Tstruct __243 noattr)) :: nil)
                          tvoid
                          {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
        ((Eaddrof (Evar __res (Tstruct __243 noattr))
           (tptr (Tstruct __243 noattr))) :: nil))
      (Sassign (Evar _u (Tstruct __243 noattr))
        (Evar __res (Tstruct __243 noattr))))
    (Ssequence
      (Sifthenelse (Ebinop Oeq
                     (Efield (Evar _t (Tstruct __243 noattr)) _cap tulong)
                     (Econst_int (Int.repr 0) tint) tint)
        (Ssequence
          (Scall None
            (Evar _text_free (Tfunction
                               ((tptr (Tstruct __243 noattr)) :: nil) tvoid
                               cc_default))
            ((Eaddrof (Evar _u (Tstruct __243 noattr))
               (tptr (Tstruct __243 noattr))) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 1) tint))))
        Sskip)
      (Ssequence
        (Scall None
          (Evar _text_print (Tfunction
                              ((tptr (Tstruct __243 noattr)) ::
                               (tptr tschar) :: nil) tbool
                              {|cc_vararg:=(Some 2); cc_unproto:=false; cc_structret:=false|}))
          ((Eaddrof (Evar _u (Tstruct __243 noattr))
             (tptr (Tstruct __243 noattr))) ::
           (Evar ___stringlit_5 (tarray tschar 3)) ::
           (Econst_int (Int.repr 5) tint) :: nil))
        (Ssequence
          (Scall None
            (Evar _text_free (Tfunction
                               ((tptr (Tstruct __243 noattr)) :: nil) tvoid
                               cc_default))
            ((Eaddrof (Evar _t (Tstruct __243 noattr))
               (tptr (Tstruct __243 noattr))) :: nil))
          (Ssequence
            (Sifthenelse (Ebinop Oeq
                           (Efield (Evar _u (Tstruct __243 noattr)) _cap
                             tulong) (Econst_int (Int.repr 0) tint) tint)
              (Scall None
                (Evar _text_free (Tfunction
                                   ((tptr (Tstruct __243 noattr)) :: nil)
                                   tvoid cc_default))
                ((Eaddrof (Evar _u (Tstruct __243 noattr))
                   (tptr (Tstruct __243 noattr))) :: nil))
              Sskip)
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))
|}.

Definition f_leak_old := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_t, (Tstruct __243 noattr)) ::
              (__res, (Tstruct __243 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _text_new (Tfunction ((tptr (Tstruct __243 noattr)) :: nil) tvoid
                        {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __243 noattr))
         (tptr (Tstruct __243 noattr))) :: nil))
    (Sassign (Evar _t (Tstruct __243 noattr))
      (Evar __res (Tstruct __243 noattr))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq
                   (Efield (Evar _t (Tstruct __243 noattr)) _cap tulong)
                   (Econst_int (Int.repr 0) tint) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _text_print_badly (Tfunction
                                  ((tptr (Tstruct __243 noattr)) ::
                                   (tptr tschar) :: nil) tbool
                                  {|cc_vararg:=(Some 2); cc_unproto:=false; cc_structret:=false|}))
        ((Eaddrof (Evar _t (Tstruct __243 noattr))
           (tptr (Tstruct __243 noattr))) ::
         (Evar ___stringlit_5 (tarray tschar 3)) ::
         (Econst_int (Int.repr 5) tint) :: nil))
      (Ssequence
        (Scall None
          (Evar _text_free (Tfunction ((tptr (Tstruct __243 noattr)) :: nil)
                             tvoid cc_default))
          ((Eaddrof (Evar _t (Tstruct __243 noattr))
             (tptr (Tstruct __243 noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_ok_printed_twice := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_t, (Tstruct __243 noattr)) ::
              (__res, (Tstruct __243 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _text_new (Tfunction ((tptr (Tstruct __243 noattr)) :: nil) tvoid
                        {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __243 noattr))
         (tptr (Tstruct __243 noattr))) :: nil))
    (Sassign (Evar _t (Tstruct __243 noattr))
      (Evar __res (Tstruct __243 noattr))))
  (Ssequence
    (Scall None
      (Evar _text_print (Tfunction
                          ((tptr (Tstruct __243 noattr)) :: (tptr tschar) ::
                           nil) tbool
                          {|cc_vararg:=(Some 2); cc_unproto:=false; cc_structret:=false|}))
      ((Eaddrof (Evar _t (Tstruct __243 noattr))
         (tptr (Tstruct __243 noattr))) ::
       (Evar ___stringlit_5 (tarray tschar 3)) ::
       (Econst_int (Int.repr 5) tint) :: nil))
    (Ssequence
      (Scall None
        (Evar _text_print (Tfunction
                            ((tptr (Tstruct __243 noattr)) ::
                             (tptr tschar) :: nil) tbool
                            {|cc_vararg:=(Some 2); cc_unproto:=false; cc_structret:=false|}))
        ((Eaddrof (Evar _t (Tstruct __243 noattr))
           (tptr (Tstruct __243 noattr))) ::
         (Evar ___stringlit_5 (tarray tschar 3)) ::
         (Econst_int (Int.repr 6) tint) :: nil))
      (Ssequence
        (Scall None
          (Evar _text_free (Tfunction ((tptr (Tstruct __243 noattr)) :: nil)
                             tvoid cc_default))
          ((Eaddrof (Evar _t (Tstruct __243 noattr))
             (tptr (Tstruct __243 noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_leak_at_cut := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_t, (Tstruct __243 noattr)) :: (_u, (Tstruct __243 noattr)) ::
              (__res, (Tstruct __243 noattr)) ::
              (__res__1, (Tstruct __243 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _text_new (Tfunction ((tptr (Tstruct __243 noattr)) :: nil) tvoid
                        {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res__1 (Tstruct __243 noattr))
         (tptr (Tstruct __243 noattr))) :: nil))
    (Sassign (Evar _t (Tstruct __243 noattr))
      (Evar __res__1 (Tstruct __243 noattr))))
  (Ssequence
    (Ssequence
      (Scall None
        (Evar _text_new (Tfunction ((tptr (Tstruct __243 noattr)) :: nil)
                          tvoid
                          {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
        ((Eaddrof (Evar __res (Tstruct __243 noattr))
           (tptr (Tstruct __243 noattr))) :: nil))
      (Sassign (Evar _u (Tstruct __243 noattr))
        (Evar __res (Tstruct __243 noattr))))
    (Ssequence
      (Scall None
        (Evar _text_free (Tfunction ((tptr (Tstruct __243 noattr)) :: nil)
                           tvoid cc_default))
        ((Eaddrof (Evar _t (Tstruct __243 noattr))
           (tptr (Tstruct __243 noattr))) :: nil))
      (Sreturn (Some (Ebinop Oeq
                       (Efield (Evar _u (Tstruct __243 noattr)) _cap tulong)
                       (Econst_int (Int.repr 8) tint) tint))))))
|}.

Definition f_leak_after_cut := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_t, (Tstruct __243 noattr)) :: (_u, (Tstruct __243 noattr)) ::
              (__res, (Tstruct __243 noattr)) ::
              (__res__1, (Tstruct __243 noattr)) :: nil);
  fn_temps := ((_n, tint) :: nil);
  fn_body :=
(Ssequence
  (Sset _n (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Ssequence
      (Scall None
        (Evar _text_new (Tfunction ((tptr (Tstruct __243 noattr)) :: nil)
                          tvoid
                          {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
        ((Eaddrof (Evar __res__1 (Tstruct __243 noattr))
           (tptr (Tstruct __243 noattr))) :: nil))
      (Sassign (Evar _t (Tstruct __243 noattr))
        (Evar __res__1 (Tstruct __243 noattr))))
    (Ssequence
      (Scall None
        (Evar _text_free (Tfunction ((tptr (Tstruct __243 noattr)) :: nil)
                           tvoid cc_default))
        ((Eaddrof (Evar _t (Tstruct __243 noattr))
           (tptr (Tstruct __243 noattr))) :: nil))
      (Ssequence
        (Ssequence
          (Ssequence
            (Scall None
              (Evar _text_new (Tfunction
                                ((tptr (Tstruct __243 noattr)) :: nil) tvoid
                                {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
              ((Eaddrof (Evar __res (Tstruct __243 noattr))
                 (tptr (Tstruct __243 noattr))) :: nil))
            (Sassign (Evar _u (Tstruct __243 noattr))
              (Evar __res (Tstruct __243 noattr))))
          (Sifthenelse (Etempvar _n tint)
            (Scall None
              (Evar _text_free (Tfunction
                                 ((tptr (Tstruct __243 noattr)) :: nil) tvoid
                                 cc_default))
              ((Eaddrof (Evar _u (Tstruct __243 noattr))
                 (tptr (Tstruct __243 noattr))) :: nil))
            Sskip))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_ok_after_cut := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_t, (Tstruct __243 noattr)) :: (_u, (Tstruct __243 noattr)) ::
              (__res, (Tstruct __243 noattr)) ::
              (__res__1, (Tstruct __243 noattr)) :: nil);
  fn_temps := ((_n, tint) :: nil);
  fn_body :=
(Ssequence
  (Sset _n (Econst_int (Int.repr 1) tint))
  (Ssequence
    (Ssequence
      (Scall None
        (Evar _text_new (Tfunction ((tptr (Tstruct __243 noattr)) :: nil)
                          tvoid
                          {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
        ((Eaddrof (Evar __res__1 (Tstruct __243 noattr))
           (tptr (Tstruct __243 noattr))) :: nil))
      (Sassign (Evar _t (Tstruct __243 noattr))
        (Evar __res__1 (Tstruct __243 noattr))))
    (Ssequence
      (Scall None
        (Evar _text_free (Tfunction ((tptr (Tstruct __243 noattr)) :: nil)
                           tvoid cc_default))
        ((Eaddrof (Evar _t (Tstruct __243 noattr))
           (tptr (Tstruct __243 noattr))) :: nil))
      (Ssequence
        (Ssequence
          (Ssequence
            (Scall None
              (Evar _text_new (Tfunction
                                ((tptr (Tstruct __243 noattr)) :: nil) tvoid
                                {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
              ((Eaddrof (Evar __res (Tstruct __243 noattr))
                 (tptr (Tstruct __243 noattr))) :: nil))
            (Sassign (Evar _u (Tstruct __243 noattr))
              (Evar __res (Tstruct __243 noattr))))
          (Sifthenelse (Etempvar _n tint)
            (Scall None
              (Evar _text_free (Tfunction
                                 ((tptr (Tstruct __243 noattr)) :: nil) tvoid
                                 cc_default))
              ((Eaddrof (Evar _u (Tstruct __243 noattr))
                 (tptr (Tstruct __243 noattr))) :: nil))
            Sskip))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_leak_second := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_t, (Tstruct __243 noattr)) ::
              (__res, (Tstruct __243 noattr)) ::
              (__res__1, (Tstruct __243 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _text_new (Tfunction ((tptr (Tstruct __243 noattr)) :: nil) tvoid
                        {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res__1 (Tstruct __243 noattr))
         (tptr (Tstruct __243 noattr))) :: nil))
    (Sassign (Evar _t (Tstruct __243 noattr))
      (Evar __res__1 (Tstruct __243 noattr))))
  (Ssequence
    (Scall None
      (Evar _text_print (Tfunction
                          ((tptr (Tstruct __243 noattr)) :: (tptr tschar) ::
                           nil) tbool
                          {|cc_vararg:=(Some 2); cc_unproto:=false; cc_structret:=false|}))
      ((Eaddrof (Evar _t (Tstruct __243 noattr))
         (tptr (Tstruct __243 noattr))) ::
       (Evar ___stringlit_5 (tarray tschar 3)) ::
       (Econst_int (Int.repr 5) tint) :: nil))
    (Ssequence
      (Scall None
        (Evar _text_free (Tfunction ((tptr (Tstruct __243 noattr)) :: nil)
                           tvoid cc_default))
        ((Eaddrof (Evar _t (Tstruct __243 noattr))
           (tptr (Tstruct __243 noattr))) :: nil))
      (Ssequence
        (Ssequence
          (Scall None
            (Evar _text_new (Tfunction ((tptr (Tstruct __243 noattr)) :: nil)
                              tvoid
                              {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
            ((Eaddrof (Evar __res (Tstruct __243 noattr))
               (tptr (Tstruct __243 noattr))) :: nil))
          (Sassign (Evar _t (Tstruct __243 noattr))
            (Evar __res (Tstruct __243 noattr))))
        (Ssequence
          (Scall None
            (Evar _text_print (Tfunction
                                ((tptr (Tstruct __243 noattr)) ::
                                 (tptr tschar) :: nil) tbool
                                {|cc_vararg:=(Some 2); cc_unproto:=false; cc_structret:=false|}))
            ((Eaddrof (Evar _t (Tstruct __243 noattr))
               (tptr (Tstruct __243 noattr))) ::
             (Evar ___stringlit_5 (tarray tschar 3)) ::
             (Econst_int (Int.repr 6) tint) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_main := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_t'27, tint) :: (_t'26, tint) :: (_t'25, tint) ::
               (_t'24, tint) :: (_t'23, tint) :: (_t'22, tint) ::
               (_t'21, tint) :: (_t'20, tint) :: (_t'19, tint) ::
               (_t'18, tint) :: (_t'17, tint) :: (_t'16, tint) ::
               (_t'15, tint) :: (_t'14, tint) :: (_t'13, tint) ::
               (_t'12, tint) :: (_t'11, tint) :: (_t'10, tint) ::
               (_t'9, tint) :: (_t'8, tint) :: (_t'7, tint) ::
               (_t'6, tint) :: (_t'5, tint) :: (_t'4, tint) ::
               (_t'3, tint) :: (_t'2, tint) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Ssequence
      (Ssequence
        (Ssequence
          (Ssequence
            (Ssequence
              (Ssequence
                (Ssequence
                  (Ssequence
                    (Ssequence
                      (Ssequence
                        (Ssequence
                          (Ssequence
                            (Ssequence
                              (Ssequence
                                (Ssequence
                                  (Ssequence
                                    (Ssequence
                                      (Ssequence
                                        (Ssequence
                                          (Ssequence
                                            (Ssequence
                                              (Ssequence
                                                (Ssequence
                                                  (Ssequence
                                                    (Ssequence
                                                      (Ssequence
                                                        (Scall (Some _t'1)
                                                          (Evar _ok_emptied 
                                                          (Tfunction nil tint
                                                            cc_default)) nil)
                                                        (Scall (Some _t'2)
                                                          (Evar _ok_no_list 
                                                          (Tfunction nil tint
                                                            cc_default)) nil))
                                                      (Scall (Some _t'3)
                                                        (Evar _leak_no_list 
                                                        (Tfunction nil tint
                                                          cc_default)) nil))
                                                    (Scall (Some _t'4)
                                                      (Evar _leak_kept 
                                                      (Tfunction nil tint
                                                        cc_default)) nil))
                                                  (Scall (Some _t'5)
                                                    (Evar _ok_grown (Tfunction
                                                                    nil tint
                                                                    cc_default))
                                                    nil))
                                                (Scall (Some _t'6)
                                                  (Evar _leak_grown (Tfunction
                                                                    nil tint
                                                                    cc_default))
                                                  nil))
                                              (Scall (Some _t'7)
                                                (Evar _leak_if_none (Tfunction
                                                                    nil tint
                                                                    cc_default))
                                                nil))
                                            (Scall (Some _t'8)
                                              (Evar _leak_unknown (Tfunction
                                                                    nil tint
                                                                    cc_default))
                                              nil))
                                          (Scall (Some _t'9)
                                            (Evar _ok_known (Tfunction nil
                                                              tint
                                                              cc_default))
                                            nil))
                                        (Scall (Some _t'10)
                                          (Evar _leak_known (Tfunction nil
                                                              tint
                                                              cc_default))
                                          nil))
                                      (Scall (Some _t'11)
                                        (Evar _ok_copied (Tfunction nil tint
                                                           cc_default)) nil))
                                    (Scall (Some _t'12)
                                      (Evar _leak_copied (Tfunction nil tint
                                                           cc_default)) nil))
                                  (Scall (Some _t'13)
                                    (Evar _ok_ends (Tfunction nil tint
                                                     cc_default)) nil))
                                (Scall (Some _t'14)
                                  (Evar _leak_goes_on (Tfunction nil tint
                                                        cc_default)) nil))
                              (Scall (Some _t'15)
                                (Evar _wrong_rand (Tfunction nil tint
                                                    cc_default)) nil))
                            (Scall (Some _t'16)
                              (Evar _leak_pool (Tfunction nil tint
                                                 cc_default)) nil))
                          (Scall (Some _t'17)
                            (Evar _leak_place (Tfunction nil tint cc_default))
                            nil))
                        (Scall (Some _t'18)
                          (Evar _ok_printed (Tfunction nil tint cc_default))
                          nil))
                      (Scall (Some _t'19)
                        (Evar _leak_printed (Tfunction nil tint cc_default))
                        nil))
                    (Scall (Some _t'20)
                      (Evar _leak_length (Tfunction nil tint cc_default))
                      nil))
                  (Scall (Some _t'21)
                    (Evar _leak_other_text (Tfunction nil tint cc_default))
                    nil))
                (Scall (Some _t'22)
                  (Evar _leak_old (Tfunction nil tint cc_default)) nil))
              (Scall (Some _t'23)
                (Evar _ok_printed_twice (Tfunction nil tint cc_default)) nil))
            (Scall (Some _t'24)
              (Evar _leak_at_cut (Tfunction nil tint cc_default)) nil))
          (Scall (Some _t'25)
            (Evar _leak_after_cut (Tfunction nil tint cc_default)) nil))
        (Scall (Some _t'26)
          (Evar _ok_after_cut (Tfunction nil tint cc_default)) nil))
      (Scall (Some _t'27) (Evar _leak_second (Tfunction nil tint cc_default))
        nil))
    (Sreturn (Some (Ebinop Oadd
                     (Ebinop Oadd
                       (Ebinop Oadd
                         (Ebinop Oadd
                           (Ebinop Oadd
                             (Ebinop Oadd
                               (Ebinop Oadd
                                 (Ebinop Oadd
                                   (Ebinop Oadd
                                     (Ebinop Oadd
                                       (Ebinop Oadd
                                         (Ebinop Oadd
                                           (Ebinop Oadd
                                             (Ebinop Oadd
                                               (Ebinop Oadd
                                                 (Ebinop Oadd
                                                   (Ebinop Oadd
                                                     (Ebinop Oadd
                                                       (Ebinop Oadd
                                                         (Ebinop Oadd
                                                           (Ebinop Oadd
                                                             (Ebinop Oadd
                                                               (Ebinop Oadd
                                                                 (Ebinop Oadd
                                                                   (Ebinop Oadd
                                                                    (Ebinop Oadd
                                                                    (Etempvar _t'1 tint)
                                                                    (Etempvar _t'2 tint)
                                                                    tint)
                                                                    (Etempvar _t'3 tint)
                                                                    tint)
                                                                   (Etempvar _t'4 tint)
                                                                   tint)
                                                                 (Etempvar _t'5 tint)
                                                                 tint)
                                                               (Etempvar _t'6 tint)
                                                               tint)
                                                             (Etempvar _t'7 tint)
                                                             tint)
                                                           (Etempvar _t'8 tint)
                                                           tint)
                                                         (Etempvar _t'9 tint)
                                                         tint)
                                                       (Etempvar _t'10 tint)
                                                       tint)
                                                     (Etempvar _t'11 tint)
                                                     tint)
                                                   (Etempvar _t'12 tint)
                                                   tint)
                                                 (Etempvar _t'13 tint) tint)
                                               (Etempvar _t'14 tint) tint)
                                             (Etempvar _t'15 tint) tint)
                                           (Etempvar _t'16 tint) tint)
                                         (Etempvar _t'17 tint) tint)
                                       (Etempvar _t'18 tint) tint)
                                     (Etempvar _t'19 tint) tint)
                                   (Etempvar _t'20 tint) tint)
                                 (Etempvar _t'21 tint) tint)
                               (Etempvar _t'22 tint) tint)
                             (Etempvar _t'23 tint) tint)
                           (Etempvar _t'24 tint) tint) (Etempvar _t'25 tint)
                         tint) (Etempvar _t'26 tint) tint)
                     (Etempvar _t'27 tint) tint))))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition composites : list composite_definition :=
(Composite __116 Struct
   (Member_plain _data (tptr tint) :: Member_plain _len tulong ::
    Member_plain _cap tulong :: nil)
   noattr ::
 Composite __243 Struct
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
     cc_default)) :: (___stringlit_7, Gvar v___stringlit_7) ::
 (___stringlit_3, Gvar v___stringlit_3) ::
 (___stringlit_6, Gvar v___stringlit_6) ::
 (___stringlit_4, Gvar v___stringlit_4) ::
 (___stringlit_1, Gvar v___stringlit_1) ::
 (___stringlit_5, Gvar v___stringlit_5) ::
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
     cc_default)) ::
 (_strlen,
   Gfun(External (EF_external "strlen"
                   (mksignature (AST.Xptr :: nil) AST.Xlong cc_default))
     ((tptr tschar) :: nil) tulong cc_default)) ::
 (_strcmp,
   Gfun(External (EF_external "strcmp"
                   (mksignature (AST.Xptr :: AST.Xptr :: nil) AST.Xint
                     cc_default)) ((tptr tschar) :: (tptr tschar) :: nil)
     tint cc_default)) ::
 (_puts,
   Gfun(External (EF_external "puts"
                   (mksignature (AST.Xptr :: nil) AST.Xint cc_default))
     ((tptr tschar) :: nil) tint cc_default)) ::
 (_rand,
   Gfun(External (EF_external "rand" (mksignature nil AST.Xint cc_default))
     nil tint cc_default)) ::
 (_abort,
   Gfun(External (EF_external "abort" (mksignature nil AST.Xvoid cc_default))
     nil tvoid cc_default)) :: (_list_with, Gfun(Internal f_list_with)) ::
 (_list_push, Gfun(Internal f_list_push)) ::
 (_list_clear, Gfun(Internal f_list_clear)) ::
 (_list_fit, Gfun(Internal f_list_fit)) ::
 (_ok_emptied, Gfun(Internal f_ok_emptied)) ::
 (_leak_kept, Gfun(Internal f_leak_kept)) ::
 (_ok_no_list, Gfun(Internal f_ok_no_list)) ::
 (_leak_no_list, Gfun(Internal f_leak_no_list)) ::
 (_ok_grown, Gfun(Internal f_ok_grown)) ::
 (_leak_grown, Gfun(Internal f_leak_grown)) ::
 (_leak_if_none, Gfun(Internal f_leak_if_none)) ::
 (_leak_unknown, Gfun(Internal f_leak_unknown)) ::
 (_ok_known, Gfun(Internal f_ok_known)) ::
 (_leak_known, Gfun(Internal f_leak_known)) ::
 (_ok_copied, Gfun(Internal f_ok_copied)) ::
 (_leak_copied, Gfun(Internal f_leak_copied)) ::
 (_on_failure, Gfun(Internal f_on_failure)) :: (_handler, Gvar v_handler) ::
 (_fail, Gfun(Internal f_fail)) :: (_complain, Gfun(Internal f_complain)) ::
 (_ok_ends, Gfun(Internal f_ok_ends)) ::
 (_leak_goes_on, Gfun(Internal f_leak_goes_on)) ::
 (_wrong_rand, Gfun(Internal f_wrong_rand)) :: (_pool, Gvar v_pool) ::
 (_list_from_pool, Gfun(Internal f_list_from_pool)) ::
 (_list_in, Gfun(Internal f_list_in)) ::
 (_leak_pool, Gfun(Internal f_leak_pool)) ::
 (_leak_place, Gfun(Internal f_leak_place)) ::
 (_vsnprintf,
   Gfun(External (EF_external "vsnprintf"
                   (mksignature
                     (AST.Xptr :: AST.Xlong :: AST.Xptr :: AST.Xptr :: nil)
                     AST.Xint cc_default))
     ((tptr tschar) :: tulong :: (tptr tschar) :: (tptr tulong) :: nil) tint
     cc_default)) :: (_text_new, Gfun(Internal f_text_new)) ::
 (_text_free, Gfun(Internal f_text_free)) ::
 (_text_print, Gfun(Internal f_text_print)) ::
 (_text_print_badly, Gfun(Internal f_text_print_badly)) ::
 (_text_drop, Gfun(Internal f_text_drop)) ::
 (_ok_printed, Gfun(Internal f_ok_printed)) ::
 (_leak_printed, Gfun(Internal f_leak_printed)) ::
 (_leak_length, Gfun(Internal f_leak_length)) ::
 (_leak_other_text, Gfun(Internal f_leak_other_text)) ::
 (_leak_old, Gfun(Internal f_leak_old)) ::
 (_ok_printed_twice, Gfun(Internal f_ok_printed_twice)) ::
 (_leak_at_cut, Gfun(Internal f_leak_at_cut)) ::
 (_leak_after_cut, Gfun(Internal f_leak_after_cut)) ::
 (_ok_after_cut, Gfun(Internal f_ok_after_cut)) ::
 (_leak_second, Gfun(Internal f_leak_second)) ::
 (_main, Gfun(Internal f_main)) :: nil).

Definition public_idents : list ident :=
(_main :: _leak_second :: _ok_after_cut :: _leak_after_cut :: _leak_at_cut ::
 _ok_printed_twice :: _leak_old :: _leak_other_text :: _leak_length ::
 _leak_printed :: _ok_printed :: _text_drop :: _text_print_badly ::
 _text_print :: _text_free :: _text_new :: _vsnprintf :: _leak_place ::
 _leak_pool :: _list_in :: _list_from_pool :: _wrong_rand :: _leak_goes_on ::
 _ok_ends :: _leak_copied :: _ok_copied :: _leak_known :: _ok_known ::
 _leak_unknown :: _leak_if_none :: _leak_grown :: _ok_grown ::
 _leak_no_list :: _ok_no_list :: _leak_kept :: _ok_emptied :: _list_fit ::
 _list_clear :: _list_push :: _list_with :: _abort :: _rand :: _puts ::
 _strcmp :: _strlen :: _memcpy :: _free :: _realloc :: _malloc ::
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


