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
  Definition source_file := "variadic.c".
  Definition normalized := false.
End Info.

Definition __IO_FILE : ident := $"_IO_FILE".
Definition __IO_backup_base : ident := $"_IO_backup_base".
Definition __IO_buf_base : ident := $"_IO_buf_base".
Definition __IO_buf_end : ident := $"_IO_buf_end".
Definition __IO_codecvt : ident := $"_IO_codecvt".
Definition __IO_marker : ident := $"_IO_marker".
Definition __IO_read_base : ident := $"_IO_read_base".
Definition __IO_read_end : ident := $"_IO_read_end".
Definition __IO_read_ptr : ident := $"_IO_read_ptr".
Definition __IO_save_base : ident := $"_IO_save_base".
Definition __IO_save_end : ident := $"_IO_save_end".
Definition __IO_wide_data : ident := $"_IO_wide_data".
Definition __IO_write_base : ident := $"_IO_write_base".
Definition __IO_write_end : ident := $"_IO_write_end".
Definition __IO_write_ptr : ident := $"_IO_write_ptr".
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
Definition ___pad5 : ident := $"__pad5".
Definition ___stringlit_1 : ident := $"__stringlit_1".
Definition ___stringlit_2 : ident := $"__stringlit_2".
Definition ___stringlit_3 : ident := $"__stringlit_3".
Definition ___stringlit_4 : ident := $"__stringlit_4".
Definition ___stringlit_5 : ident := $"__stringlit_5".
Definition ___stringlit_6 : ident := $"__stringlit_6".
Definition ___stringlit_7 : ident := $"__stringlit_7".
Definition ___stringlit_8 : ident := $"__stringlit_8".
Definition __chain : ident := $"_chain".
Definition __codecvt : ident := $"_codecvt".
Definition __cur_column : ident := $"_cur_column".
Definition __fileno : ident := $"_fileno".
Definition __flags : ident := $"_flags".
Definition __flags2 : ident := $"_flags2".
Definition __freeres_buf : ident := $"_freeres_buf".
Definition __freeres_list : ident := $"_freeres_list".
Definition __lock : ident := $"_lock".
Definition __markers : ident := $"_markers".
Definition __mode : ident := $"_mode".
Definition __offset : ident := $"_offset".
Definition __old_offset : ident := $"_old_offset".
Definition __shortbuf : ident := $"_shortbuf".
Definition __unused2 : ident := $"_unused2".
Definition __vtable_offset : ident := $"_vtable_offset".
Definition __wide_data : ident := $"_wide_data".
Definition _a : ident := $"a".
Definition _again : ident := $"again".
Definition _all : ident := $"all".
Definition _area : ident := $"area".
Definition _args : ident := $"args".
Definition _bad_after_free : ident := $"bad_after_free".
Definition _bad_argument : ident := $"bad_argument".
Definition _bad_extra : ident := $"bad_extra".
Definition _bad_free_twice : ident := $"bad_free_twice".
Definition _bad_leak : ident := $"bad_leak".
Definition _format : ident := $"format".
Definition _free : ident := $"free".
Definition _free_and_report : ident := $"free_and_report".
Definition _free_argument : ident := $"free_argument".
Definition _height : ident := $"height".
Definition _i : ident := $"i".
Definition _longest : ident := $"longest".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _most : ident := $"most".
Definition _n : ident := $"n".
Definition _ok_arguments : ident := $"ok_arguments".
Definition _ok_print : ident := $"ok_print".
Definition _ok_release : ident := $"ok_release".
Definition _ok_sum : ident := $"ok_sum".
Definition _out : ident := $"out".
Definition _p : ident := $"p".
Definition _print_new : ident := $"print_new".
Definition _printf : ident := $"printf".
Definition _puts : ident := $"puts".
Definition _report : ident := $"report".
Definition _s : ident := $"s".
Definition _size : ident := $"size".
Definition _stdout : ident := $"stdout".
Definition _strlen : ident := $"strlen".
Definition _sum : ident := $"sum".
Definition _text : ident := $"text".
Definition _total : ident := $"total".
Definition _vfprintf : ident := $"vfprintf".
Definition _vprintf : ident := $"vprintf".
Definition _vsnprintf : ident := $"vsnprintf".
Definition _width : ident := $"width".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.
Definition _t'4 : ident := 131%positive.
Definition _t'5 : ident := 132%positive.
Definition _t'6 : ident := 133%positive.
Definition _t'7 : ident := 134%positive.
Definition _t'8 : ident := 135%positive.
Definition _t'9 : ident := 136%positive.

Definition v___stringlit_5 := {|
  gvar_info := (tarray tschar 4);
  gvar_init := (Init_int8 (Int.repr 97) :: Init_int8 (Int.repr 98) ::
                Init_int8 (Int.repr 99) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_3 := {|
  gvar_info := (tarray tschar 15);
  gvar_init := (Init_int8 (Int.repr 37) :: Init_int8 (Int.repr 100) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 99) ::
                Init_int8 (Int.repr 104) :: Init_int8 (Int.repr 97) ::
                Init_int8 (Int.repr 114) :: Init_int8 (Int.repr 97) ::
                Init_int8 (Int.repr 99) :: Init_int8 (Int.repr 116) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 114) ::
                Init_int8 (Int.repr 115) :: Init_int8 (Int.repr 10) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_6 := {|
  gvar_info := (tarray tschar 3);
  gvar_init := (Init_int8 (Int.repr 97) :: Init_int8 (Int.repr 98) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_7 := {|
  gvar_info := (tarray tschar 3);
  gvar_init := (Init_int8 (Int.repr 37) :: Init_int8 (Int.repr 100) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_4 := {|
  gvar_info := (tarray tschar 7);
  gvar_init := (Init_int8 (Int.repr 37) :: Init_int8 (Int.repr 100) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 37) ::
                Init_int8 (Int.repr 100) :: Init_int8 (Int.repr 10) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_1 := {|
  gvar_info := (tarray tschar 4);
  gvar_init := (Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 119) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_2 := {|
  gvar_info := (tarray tschar 10);
  gvar_init := (Init_int8 (Int.repr 37) :: Init_int8 (Int.repr 100) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 97) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 100) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 37) ::
                Init_int8 (Int.repr 115) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_8 := {|
  gvar_info := (tarray tschar 4);
  gvar_init := (Init_int8 (Int.repr 37) :: Init_int8 (Int.repr 115) ::
                Init_int8 (Int.repr 10) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v_stdout := {|
  gvar_info := (tptr (Tstruct __IO_FILE noattr));
  gvar_init := nil;
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition f_print_new := {|
  fn_return := (tptr tschar);
  fn_callconv := {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|};
  fn_params := ((_format, (tptr tschar)) :: nil);
  fn_vars := ((_args, (tarray tulong 3)) :: (_again, (tarray tulong 3)) ::
              nil);
  fn_temps := ((_n, tint) :: (_text, (tptr tschar)) ::
               (_t'3, (tptr tvoid)) :: (_t'2, (tptr tvoid)) ::
               (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar ___builtin_va_start (Tfunction ((tptr tvoid) :: nil) tvoid
                                cc_default))
    ((Evar _args (tarray tulong 3)) :: nil))
  (Ssequence
    (Sbuiltin None (EF_memcpy 24 4) ((tptr tvoid) :: (tptr tvoid) :: nil)
      ((Evar _again (tarray tulong 3)) :: (Evar _args (tarray tulong 3)) ::
       nil))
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
        (Ssequence
          (Sifthenelse (Ebinop Olt (Etempvar _n tint)
                         (Econst_int (Int.repr 0) tint) tint)
            (Sset _t'2
              (Ecast (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                (tptr tvoid)))
            (Ssequence
              (Scall (Some _t'3)
                (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                                cc_default))
                ((Ebinop Oadd (Ecast (Etempvar _n tint) tulong)
                   (Econst_int (Int.repr 1) tint) tulong) :: nil))
              (Sset _t'2 (Ecast (Etempvar _t'3 (tptr tvoid)) (tptr tvoid)))))
          (Sset _text (Etempvar _t'2 (tptr tvoid))))
        (Ssequence
          (Sifthenelse (Etempvar _text (tptr tschar))
            (Scall None
              (Evar _vsnprintf (Tfunction
                                 ((tptr tschar) :: tulong :: (tptr tschar) ::
                                  (tptr tulong) :: nil) tint cc_default))
              ((Etempvar _text (tptr tschar)) ::
               (Ebinop Oadd (Ecast (Etempvar _n tint) tulong)
                 (Econst_int (Int.repr 1) tint) tulong) ::
               (Etempvar _format (tptr tschar)) ::
               (Evar _again (tarray tulong 3)) :: nil))
            Sskip)
          (Sreturn (Some (Etempvar _text (tptr tschar)))))))))
|}.

Definition f_report := {|
  fn_return := tvoid;
  fn_callconv := {|cc_vararg:=(Some 2); cc_unproto:=false; cc_structret:=false|};
  fn_params := ((_out, (tptr (Tstruct __IO_FILE noattr))) ::
                (_format, (tptr tschar)) :: nil);
  fn_vars := ((_args, (tarray tulong 3)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar ___builtin_va_start (Tfunction ((tptr tvoid) :: nil) tvoid
                                cc_default))
    ((Evar _args (tarray tulong 3)) :: nil))
  (Scall None
    (Evar _vfprintf (Tfunction
                      ((tptr (Tstruct __IO_FILE noattr)) :: (tptr tschar) ::
                       (tptr tulong) :: nil) tint cc_default))
    ((Etempvar _out (tptr (Tstruct __IO_FILE noattr))) ::
     (Etempvar _format (tptr tschar)) :: (Evar _args (tarray tulong 3)) ::
     nil)))
|}.

Definition f_sum := {|
  fn_return := tint;
  fn_callconv := {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|};
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_args, (tarray tulong 3)) :: nil);
  fn_temps := ((_total, tint) :: (_t'2, tuint) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Sset _total (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Scall None
      (Evar ___builtin_va_start (Tfunction ((tptr tvoid) :: nil) tvoid
                                  cc_default))
      ((Evar _args (tarray tulong 3)) :: nil))
    (Ssequence
      (Sloop
        (Ssequence
          (Ssequence
            (Ssequence
              (Sset _t'1 (Etempvar _n tint))
              (Sset _n
                (Ebinop Osub (Etempvar _t'1 tint)
                  (Econst_int (Int.repr 1) tint) tint)))
            (Sifthenelse (Ebinop Ogt (Etempvar _t'1 tint)
                           (Econst_int (Int.repr 0) tint) tint)
              Sskip
              Sbreak))
          (Ssequence
            (Scall (Some _t'2)
              (Evar ___compcert_va_int32 (Tfunction ((tptr tvoid) :: nil)
                                           tuint cc_default))
              ((Evar _args (tarray tulong 3)) :: nil))
            (Sset _total
              (Ebinop Oadd (Etempvar _total tint)
                (Ecast (Etempvar _t'2 tuint) tint) tint))))
        Sskip)
      (Sreturn (Some (Etempvar _total tint))))))
|}.

Definition f_free_and_report := {|
  fn_return := tvoid;
  fn_callconv := {|cc_vararg:=(Some 2); cc_unproto:=false; cc_structret:=false|};
  fn_params := ((_p, (tptr tschar)) :: (_format, (tptr tschar)) :: nil);
  fn_vars := ((_args, (tarray tulong 3)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar ___builtin_va_start (Tfunction ((tptr tvoid) :: nil) tvoid
                                cc_default))
    ((Evar _args (tarray tulong 3)) :: nil))
  (Ssequence
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    (Scall None
      (Evar _vprintf (Tfunction ((tptr tschar) :: (tptr tulong) :: nil) tint
                       cc_default))
      ((Etempvar _format (tptr tschar)) :: (Evar _args (tarray tulong 3)) ::
       nil))))
|}.

Definition f_ok_print := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_text, (tptr tschar)) :: (_t'2, tulong) ::
               (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _print_new (Tfunction ((tptr tschar) :: nil) (tptr tschar)
                         {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|}))
      ((Evar ___stringlit_2 (tarray tschar 10)) ::
       (Econst_int (Int.repr 1) tint) ::
       (Evar ___stringlit_1 (tarray tschar 4)) :: nil))
    (Sset _text (Etempvar _t'1 (tptr tschar))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _text (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _strlen (Tfunction ((tptr tschar) :: nil) tulong cc_default))
          ((Etempvar _text (tptr tschar)) :: nil))
        (Scall None
          (Evar _report (Tfunction
                          ((tptr (Tstruct __IO_FILE noattr)) ::
                           (tptr tschar) :: nil) tvoid
                          {|cc_vararg:=(Some 2); cc_unproto:=false; cc_structret:=false|}))
          ((Evar _stdout (tptr (Tstruct __IO_FILE noattr))) ::
           (Evar ___stringlit_3 (tarray tschar 15)) ::
           (Ecast (Etempvar _t'2 tulong) tint) :: nil)))
      (Ssequence
        (Scall None
          (Evar _puts (Tfunction ((tptr tschar) :: nil) tint cc_default))
          ((Etempvar _text (tptr tschar)) :: nil))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _text (tptr tschar)) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_ok_sum := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tint)) :: (_t'3, tint) :: (_t'2, tint) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Esizeof tint tulong) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tint)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Ssequence
          (Scall (Some _t'2)
            (Evar _sum (Tfunction (tint :: nil) tint
                         {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|}))
            ((Econst_int (Int.repr 3) tint) ::
             (Econst_int (Int.repr 1) tint) ::
             (Econst_int (Int.repr 2) tint) ::
             (Econst_int (Int.repr 3) tint) :: nil))
          (Scall (Some _t'3)
            (Evar _sum (Tfunction (tint :: nil) tint
                         {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|}))
            ((Econst_int (Int.repr 0) tint) :: nil)))
        (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
          (Ebinop Oadd (Etempvar _t'2 tint) (Etempvar _t'3 tint) tint)))
      (Ssequence
        (Scall None
          (Evar _printf (Tfunction ((tptr tschar) :: nil) tint
                          {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|}))
          ((Evar ___stringlit_4 (tarray tschar 7)) ::
           (Ederef (Etempvar _p (tptr tint)) tint) ::
           (Econst_int (Int.repr 4) tint) :: nil))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _p (tptr tint)) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_area := {|
  fn_return := tdouble;
  fn_callconv := {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|};
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_args, (tarray tulong 3)) :: (_s, (Tstruct _size noattr)) ::
              nil);
  fn_temps := ((_all, tdouble) :: (_i, tint) :: (_t'2, tdouble) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _all (Ecast (Econst_int (Int.repr 0) tint) tdouble))
  (Ssequence
    (Scall None
      (Evar ___builtin_va_start (Tfunction ((tptr tvoid) :: nil) tvoid
                                  cc_default))
      ((Evar _args (tarray tulong 3)) :: nil))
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
              (Ssequence
                (Scall (Some _t'1)
                  (Evar ___compcert_va_composite (Tfunction
                                                   ((tptr tvoid) :: tulong ::
                                                    nil) (tptr tvoid)
                                                   cc_default))
                  ((Evar _args (tarray tulong 3)) ::
                   (Esizeof (Tstruct _size noattr) tulong) :: nil))
                (Sassign (Evar _s (Tstruct _size noattr))
                  (Ederef
                    (Ecast (Etempvar _t'1 (tptr tvoid))
                      (tptr (Tstruct _size noattr))) (Tstruct _size noattr))))
              (Ssequence
                (Scall (Some _t'2)
                  (Evar ___compcert_va_float64 (Tfunction
                                                 ((tptr tvoid) :: nil)
                                                 tdouble cc_default))
                  ((Evar _args (tarray tulong 3)) :: nil))
                (Sset _all
                  (Ebinop Oadd (Etempvar _all tdouble)
                    (Ebinop Omul
                      (Ecast
                        (Ebinop Omul
                          (Efield (Evar _s (Tstruct _size noattr)) _width
                            tlong)
                          (Efield (Evar _s (Tstruct _size noattr)) _height
                            tlong) tlong) tdouble)
                      (Ecast (Etempvar _t'2 tdouble) tdouble) tdouble)
                    tdouble)))))
          (Sset _i
            (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
              tint))))
      (Sreturn (Some (Etempvar _all tdouble))))))
|}.

Definition f_longest := {|
  fn_return := tulong;
  fn_callconv := {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|};
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_args, (tarray tulong 3)) :: nil);
  fn_temps := ((_most, tulong) :: (_i, tint) :: (_s, (tptr tschar)) ::
               (_t'3, tulong) :: (_t'2, tulong) :: (_t'1, tulong) :: nil);
  fn_body :=
(Ssequence
  (Sset _most (Ecast (Econst_int (Int.repr 0) tint) tulong))
  (Ssequence
    (Scall None
      (Evar ___builtin_va_start (Tfunction ((tptr tvoid) :: nil) tvoid
                                  cc_default))
      ((Evar _args (tarray tulong 3)) :: nil))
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
              (Ssequence
                (Scall (Some _t'1)
                  (Evar ___compcert_va_int64 (Tfunction ((tptr tvoid) :: nil)
                                               tulong cc_default))
                  ((Evar _args (tarray tulong 3)) :: nil))
                (Sset _s (Ecast (Etempvar _t'1 tulong) (tptr tschar))))
              (Ssequence
                (Scall (Some _t'3)
                  (Evar _strlen (Tfunction ((tptr tschar) :: nil) tulong
                                  cc_default))
                  ((Etempvar _s (tptr tschar)) :: nil))
                (Sifthenelse (Ebinop Ogt (Etempvar _t'3 tulong)
                               (Etempvar _most tulong) tint)
                  (Ssequence
                    (Scall (Some _t'2)
                      (Evar _strlen (Tfunction ((tptr tschar) :: nil) tulong
                                      cc_default))
                      ((Etempvar _s (tptr tschar)) :: nil))
                    (Sset _most (Etempvar _t'2 tulong)))
                  Sskip))))
          (Sset _i
            (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
              tint))))
      (Sreturn (Some (Etempvar _most tulong))))))
|}.

Definition f_ok_arguments := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_a, (Tstruct _size noattr)) :: nil);
  fn_temps := ((_p, (tptr tschar)) :: (_t'3, tdouble) ::
               (_t'2, (tptr tvoid)) :: (_t'1, tulong) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _a (Tstruct _size noattr)) _width tlong)
    (Econst_int (Int.repr 2) tint))
  (Ssequence
    (Sassign (Efield (Evar _a (Tstruct _size noattr)) _height tlong)
      (Econst_int (Int.repr 3) tint))
    (Ssequence
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _longest (Tfunction (tint :: nil) tulong
                             {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|}))
            ((Econst_int (Int.repr 2) tint) ::
             (Evar ___stringlit_6 (tarray tschar 3)) ::
             (Evar ___stringlit_5 (tarray tschar 4)) :: nil))
          (Scall (Some _t'2)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Ebinop Oadd (Etempvar _t'1 tulong)
               (Econst_int (Int.repr 1) tint) tulong) :: nil)))
        (Sset _p (Etempvar _t'2 (tptr tvoid))))
      (Ssequence
        (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tschar)) tint)
          (Sreturn (Some (Econst_int (Int.repr 1) tint)))
          Sskip)
        (Ssequence
          (Ssequence
            (Scall (Some _t'3)
              (Evar _area (Tfunction (tint :: nil) tdouble
                            {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|}))
              ((Econst_int (Int.repr 2) tint) ::
               (Evar _a (Tstruct _size noattr)) ::
               (Econst_float (Float.of_bits (Int64.repr 4602678819172646912)) tdouble) ::
               (Evar _a (Tstruct _size noattr)) ::
               (Econst_float (Float.of_bits (Int64.repr 4609434218613702656)) tdouble) ::
               nil))
            (Sassign
              (Ederef
                (Ebinop Oadd (Etempvar _p (tptr tschar))
                  (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
              (Ebinop Ogt (Etempvar _t'3 tdouble)
                (Econst_float (Float.of_bits (Int64.repr 4621256167635550208)) tdouble)
                tint)))
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _p (tptr tschar)) :: nil))
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))
|}.

Definition f_ok_release := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Scall None
      (Evar _free_and_report (Tfunction
                               ((tptr tschar) :: (tptr tschar) :: nil) tvoid
                               {|cc_vararg:=(Some 2); cc_unproto:=false; cc_structret:=false|}))
      ((Etempvar _p (tptr tschar)) ::
       (Evar ___stringlit_4 (tarray tschar 7)) ::
       (Econst_int (Int.repr 1) tint) :: (Econst_int (Int.repr 2) tint) ::
       nil))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_bad_leak := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_text, (tptr tschar)) :: (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _print_new (Tfunction ((tptr tschar) :: nil) (tptr tschar)
                         {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|}))
      ((Evar ___stringlit_7 (tarray tschar 3)) ::
       (Econst_int (Int.repr 1) tint) :: nil))
    (Sset _text (Etempvar _t'1 (tptr tschar))))
  (Sreturn (Some (Ebinop One (Etempvar _text (tptr tschar))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint))))
|}.

Definition f_bad_free_twice := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Scall None
      (Evar _free_and_report (Tfunction
                               ((tptr tschar) :: (tptr tschar) :: nil) tvoid
                               {|cc_vararg:=(Some 2); cc_unproto:=false; cc_structret:=false|}))
      ((Etempvar _p (tptr tschar)) ::
       (Evar ___stringlit_4 (tarray tschar 7)) ::
       (Econst_int (Int.repr 1) tint) :: (Econst_int (Int.repr 2) tint) ::
       nil))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_bad_after_free := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tint)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Esizeof tint tulong) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tint)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
        (Econst_int (Int.repr 1) tint))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tint)) :: nil))
        (Ssequence
          (Scall None
            (Evar _printf (Tfunction ((tptr tschar) :: nil) tint
                            {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|}))
            ((Evar ___stringlit_4 (tarray tschar 7)) ::
             (Econst_int (Int.repr 1) tint) ::
             (Ederef (Etempvar _p (tptr tint)) tint) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_bad_extra := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sassign
        (Ederef
          (Ebinop Oadd (Etempvar _p (tptr tschar))
            (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
        (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Scall None
          (Evar _report (Tfunction
                          ((tptr (Tstruct __IO_FILE noattr)) ::
                           (tptr tschar) :: nil) tvoid
                          {|cc_vararg:=(Some 2); cc_unproto:=false; cc_structret:=false|}))
          ((Evar _stdout (tptr (Tstruct __IO_FILE noattr))) ::
           (Evar ___stringlit_8 (tarray tschar 4)) ::
           (Etempvar _p (tptr tschar)) :: nil))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _p (tptr tschar)) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_free_argument := {|
  fn_return := tint;
  fn_callconv := {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|};
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_args, (tarray tulong 3)) :: nil);
  fn_temps := ((_t'1, tulong) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar ___builtin_va_start (Tfunction ((tptr tvoid) :: nil) tvoid
                                cc_default))
    ((Evar _args (tarray tulong 3)) :: nil))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar ___compcert_va_int64 (Tfunction ((tptr tvoid) :: nil) tulong
                                     cc_default))
        ((Evar _args (tarray tulong 3)) :: nil))
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Ecast (Etempvar _t'1 tulong) (tptr tvoid)) :: nil)))
    (Sreturn (Some (Etempvar _n tint)))))
|}.

Definition f_bad_argument := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall (Some _t'1)
    (Evar _free_argument (Tfunction (tint :: nil) tint
                           {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|}))
    ((Econst_int (Int.repr 1) tint) ::
     (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) :: nil))
  (Sreturn (Some (Etempvar _t'1 tint))))
|}.

Definition f_main := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_t'9, tint) :: (_t'8, tint) :: (_t'7, tint) ::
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
                    (Scall (Some _t'1)
                      (Evar _ok_print (Tfunction nil tint cc_default)) nil)
                    (Scall (Some _t'2)
                      (Evar _ok_sum (Tfunction nil tint cc_default)) nil))
                  (Scall (Some _t'3)
                    (Evar _ok_arguments (Tfunction nil tint cc_default)) nil))
                (Scall (Some _t'4)
                  (Evar _ok_release (Tfunction nil tint cc_default)) nil))
              (Scall (Some _t'5)
                (Evar _bad_leak (Tfunction nil tint cc_default)) nil))
            (Scall (Some _t'6)
              (Evar _bad_free_twice (Tfunction nil tint cc_default)) nil))
          (Scall (Some _t'7)
            (Evar _bad_after_free (Tfunction nil tint cc_default)) nil))
        (Scall (Some _t'8) (Evar _bad_extra (Tfunction nil tint cc_default))
          nil))
      (Scall (Some _t'9) (Evar _bad_argument (Tfunction nil tint cc_default))
        nil))
    (Sreturn (Some (Ebinop Oadd
                     (Ebinop Oadd
                       (Ebinop Oadd
                         (Ebinop Oadd
                           (Ebinop Oadd
                             (Ebinop Oadd
                               (Ebinop Oadd
                                 (Ebinop Oadd (Etempvar _t'1 tint)
                                   (Etempvar _t'2 tint) tint)
                                 (Etempvar _t'3 tint) tint)
                               (Etempvar _t'4 tint) tint)
                             (Etempvar _t'5 tint) tint) (Etempvar _t'6 tint)
                           tint) (Etempvar _t'7 tint) tint)
                       (Etempvar _t'8 tint) tint) (Etempvar _t'9 tint) tint))))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition composites : list composite_definition :=
(Composite __IO_FILE Struct
   (Member_plain __flags tint :: Member_plain __IO_read_ptr (tptr tschar) ::
    Member_plain __IO_read_end (tptr tschar) ::
    Member_plain __IO_read_base (tptr tschar) ::
    Member_plain __IO_write_base (tptr tschar) ::
    Member_plain __IO_write_ptr (tptr tschar) ::
    Member_plain __IO_write_end (tptr tschar) ::
    Member_plain __IO_buf_base (tptr tschar) ::
    Member_plain __IO_buf_end (tptr tschar) ::
    Member_plain __IO_save_base (tptr tschar) ::
    Member_plain __IO_backup_base (tptr tschar) ::
    Member_plain __IO_save_end (tptr tschar) ::
    Member_plain __markers (tptr (Tstruct __IO_marker noattr)) ::
    Member_plain __chain (tptr (Tstruct __IO_FILE noattr)) ::
    Member_plain __fileno tint :: Member_plain __flags2 tint ::
    Member_plain __old_offset tlong :: Member_plain __cur_column tushort ::
    Member_plain __vtable_offset tschar ::
    Member_plain __shortbuf (tarray tschar 1) ::
    Member_plain __lock (tptr tvoid) :: Member_plain __offset tlong ::
    Member_plain __codecvt (tptr (Tstruct __IO_codecvt noattr)) ::
    Member_plain __wide_data (tptr (Tstruct __IO_wide_data noattr)) ::
    Member_plain __freeres_list (tptr (Tstruct __IO_FILE noattr)) ::
    Member_plain __freeres_buf (tptr tvoid) :: Member_plain ___pad5 tulong ::
    Member_plain __mode tint :: Member_plain __unused2 (tarray tschar 20) ::
    nil)
   noattr ::
 Composite _size Struct
   (Member_plain _width tlong :: Member_plain _height tlong :: nil)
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
     cc_default)) :: (___stringlit_5, Gvar v___stringlit_5) ::
 (___stringlit_3, Gvar v___stringlit_3) ::
 (___stringlit_6, Gvar v___stringlit_6) ::
 (___stringlit_7, Gvar v___stringlit_7) ::
 (___stringlit_4, Gvar v___stringlit_4) ::
 (___stringlit_1, Gvar v___stringlit_1) ::
 (___stringlit_2, Gvar v___stringlit_2) ::
 (___stringlit_8, Gvar v___stringlit_8) ::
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
 (_stdout, Gvar v_stdout) ::
 (_printf,
   Gfun(External (EF_external "printf"
                   (mksignature (AST.Xptr :: nil) AST.Xint
                     {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|}))
     ((tptr tschar) :: nil) tint
     {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|})) ::
 (_vfprintf,
   Gfun(External (EF_external "vfprintf"
                   (mksignature (AST.Xptr :: AST.Xptr :: AST.Xptr :: nil)
                     AST.Xint cc_default))
     ((tptr (Tstruct __IO_FILE noattr)) :: (tptr tschar) :: (tptr tulong) ::
      nil) tint cc_default)) ::
 (_vprintf,
   Gfun(External (EF_external "vprintf"
                   (mksignature (AST.Xptr :: AST.Xptr :: nil) AST.Xint
                     cc_default)) ((tptr tschar) :: (tptr tulong) :: nil)
     tint cc_default)) ::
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
 (_strlen,
   Gfun(External (EF_external "strlen"
                   (mksignature (AST.Xptr :: nil) AST.Xlong cc_default))
     ((tptr tschar) :: nil) tulong cc_default)) ::
 (_print_new, Gfun(Internal f_print_new)) ::
 (_report, Gfun(Internal f_report)) :: (_sum, Gfun(Internal f_sum)) ::
 (_free_and_report, Gfun(Internal f_free_and_report)) ::
 (_ok_print, Gfun(Internal f_ok_print)) ::
 (_ok_sum, Gfun(Internal f_ok_sum)) :: (_area, Gfun(Internal f_area)) ::
 (_longest, Gfun(Internal f_longest)) ::
 (_ok_arguments, Gfun(Internal f_ok_arguments)) ::
 (_ok_release, Gfun(Internal f_ok_release)) ::
 (_bad_leak, Gfun(Internal f_bad_leak)) ::
 (_bad_free_twice, Gfun(Internal f_bad_free_twice)) ::
 (_bad_after_free, Gfun(Internal f_bad_after_free)) ::
 (_bad_extra, Gfun(Internal f_bad_extra)) ::
 (_free_argument, Gfun(Internal f_free_argument)) ::
 (_bad_argument, Gfun(Internal f_bad_argument)) ::
 (_main, Gfun(Internal f_main)) :: nil).

Definition public_idents : list ident :=
(_main :: _bad_argument :: _bad_extra :: _bad_after_free ::
 _bad_free_twice :: _bad_leak :: _ok_release :: _ok_arguments :: _ok_sum ::
 _ok_print :: _strlen :: _free :: _malloc :: _puts :: _vsnprintf ::
 _vprintf :: _vfprintf :: _printf :: _stdout :: ___builtin_debug ::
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


