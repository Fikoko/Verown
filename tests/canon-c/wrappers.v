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
  Definition source_file := "wrappers.c".
  Definition normalized := false.
End Info.

Definition __1069 : ident := $"_1069".
Definition __1071 : ident := $"_1071".
Definition __1091 : ident := $"_1091".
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
Definition ___compound : ident := $"__compound".
Definition ___func__ : ident := $"__func__".
Definition ___func____1 : ident := $"__func____1".
Definition ___func____2 : ident := $"__func____2".
Definition ___func____3 : ident := $"__func____3".
Definition ___pad5 : ident := $"__pad5".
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
Definition ___stringlit_2 : ident := $"__stringlit_2".
Definition ___stringlit_3 : ident := $"__stringlit_3".
Definition ___stringlit_4 : ident := $"__stringlit_4".
Definition ___stringlit_5 : ident := $"__stringlit_5".
Definition ___stringlit_6 : ident := $"__stringlit_6".
Definition ___stringlit_7 : ident := $"__stringlit_7".
Definition ___stringlit_8 : ident := $"__stringlit_8".
Definition ___stringlit_9 : ident := $"__stringlit_9".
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
Definition __res : ident := $"_res".
Definition __shortbuf : ident := $"_shortbuf".
Definition __unused2 : ident := $"_unused2".
Definition __vtable_offset : ident := $"_vtable_offset".
Definition __wide_data : ident := $"_wide_data".
Definition _a : ident := $"a".
Definition _abort : ident := $"abort".
Definition _b : ident := $"b".
Definition _bad_claim_peek : ident := $"bad_claim_peek".
Definition _bad_claim_stale : ident := $"bad_claim_stale".
Definition _bad_dead_borrow_from_function : ident := $"bad_dead_borrow_from_function".
Definition _bad_dead_borrowed_wrapper : ident := $"bad_dead_borrowed_wrapper".
Definition _bad_drop_in_loop : ident := $"bad_drop_in_loop".
Definition _bad_drop_twice : ident := $"bad_drop_twice".
Definition _bad_free_after_wrap_and_drop : ident := $"bad_free_after_wrap_and_drop".
Definition _bad_free_through_borrow : ident := $"bad_free_through_borrow".
Definition _bad_give_and_lend : ident := $"bad_give_and_lend".
Definition _bad_read_dead_borrow : ident := $"bad_read_dead_borrow".
Definition _bad_unwrap_twice : ident := $"bad_unwrap_twice".
Definition _bad_use_after_consume : ident := $"bad_use_after_consume".
Definition _bad_write_after_wrap : ident := $"bad_write_after_wrap".
Definition _borrowed_Widget_from : ident := $"borrowed_Widget_from".
Definition _borrowed_Widget_get : ident := $"borrowed_Widget_get".
Definition _canon_contract_handler : ident := $"canon_contract_handler".
Definition _contract_default_handler : ident := $"contract_default_handler".
Definition _contract_fail_ : ident := $"contract_fail_".
Definition _expr : ident := $"expr".
Definition _fflush : ident := $"fflush".
Definition _file : ident := $"file".
Definition _fprintf : ident := $"fprintf".
Definition _free : ident := $"free".
Definition _free_fn : ident := $"free_fn".
Definition _func : ident := $"func".
Definition _i : ident := $"i".
Definition _line : ident := $"line".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _mem_alloc : ident := $"mem_alloc".
Definition _mem_free : ident := $"mem_free".
Definition _msg : ident := $"msg".
Definition _n : ident := $"n".
Definition _new : ident := $"new".
Definition _o : ident := $"o".
Definition _ok_borrowed_wrapper : ident := $"ok_borrowed_wrapper".
Definition _ok_functions : ident := $"ok_functions".
Definition _ok_replace : ident := $"ok_replace".
Definition _ok_wrap_and_drop_in_loop : ident := $"ok_wrap_and_drop_in_loop".
Definition _ok_wrap_borrow_drop : ident := $"ok_wrap_borrow_drop".
Definition _ok_wrap_unwrap_free : ident := $"ok_wrap_unwrap_free".
Definition _ok_write_in_loop : ident := $"ok_write_in_loop".
Definition _old : ident := $"old".
Definition _owned_Widget_borrow : ident := $"owned_Widget_borrow".
Definition _owned_Widget_drop : ident := $"owned_Widget_drop".
Definition _owned_Widget_unwrap : ident := $"owned_Widget_unwrap".
Definition _owned_Widget_wrap : ident := $"owned_Widget_wrap".
Definition _p : ident := $"p".
Definition _ptr : ident := $"ptr".
Definition _q : ident := $"q".
Definition _r : ident := $"r".
Definition _raw : ident := $"raw".
Definition _size : ident := $"size".
Definition _stderr : ident := $"stderr".
Definition _sum : ident := $"sum".
Definition _v : ident := $"v".
Definition _value : ident := $"value".
Definition _w : ident := $"w".
Definition _widget_bump : ident := $"widget_bump".
Definition _widget_consume : ident := $"widget_consume".
Definition _widget_countdown : ident := $"widget_countdown".
Definition _widget_free : ident := $"widget_free".
Definition _widget_make : ident := $"widget_make".
Definition _widget_new : ident := $"widget_new".
Definition _widget_peek : ident := $"widget_peek".
Definition _widget_replace : ident := $"widget_replace".
Definition _widget_same : ident := $"widget_same".
Definition _widget_stale : ident := $"widget_stale".
Definition _widget_sum : ident := $"widget_sum".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.
Definition _t'4 : ident := 131%positive.
Definition _t'5 : ident := 132%positive.

Definition v___stringlit_16 := {|
  gvar_info := (tarray tschar 16);
  gvar_init := (Init_int8 (Int.repr 102) :: Init_int8 (Int.repr 114) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 95) :: Init_int8 (Int.repr 102) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 33) :: Init_int8 (Int.repr 61) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 78) ::
                Init_int8 (Int.repr 85) :: Init_int8 (Int.repr 76) ::
                Init_int8 (Int.repr 76) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_6 := {|
  gvar_info := (tarray tschar 16);
  gvar_init := (Init_int8 (Int.repr 67) :: Init_int8 (Int.repr 111) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 100) ::
                Init_int8 (Int.repr 105) :: Init_int8 (Int.repr 116) ::
                Init_int8 (Int.repr 105) :: Init_int8 (Int.repr 111) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 58) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 37) :: Init_int8 (Int.repr 115) ::
                Init_int8 (Int.repr 10) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_5 := {|
  gvar_info := (tarray tschar 16);
  gvar_init := (Init_int8 (Int.repr 70) :: Init_int8 (Int.repr 117) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 99) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 105) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 110) ::
                Init_int8 (Int.repr 58) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 37) :: Init_int8 (Int.repr 115) ::
                Init_int8 (Int.repr 10) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_12 := {|
  gvar_info := (tarray tschar 15);
  gvar_init := (Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 45) ::
                Init_int8 (Int.repr 62) :: Init_int8 (Int.repr 112) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 114) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 33) ::
                Init_int8 (Int.repr 61) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 78) :: Init_int8 (Int.repr 85) ::
                Init_int8 (Int.repr 76) :: Init_int8 (Int.repr 76) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_9 := {|
  gvar_info := (tarray tschar 10);
  gvar_init := (Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 33) :: Init_int8 (Int.repr 61) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 78) ::
                Init_int8 (Int.repr 85) :: Init_int8 (Int.repr 76) ::
                Init_int8 (Int.repr 76) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_15 := {|
  gvar_info := (tarray tschar 42);
  gvar_init := (Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 119) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 100) :: Init_int8 (Int.repr 95) ::
                Init_int8 (Int.repr 87) :: Init_int8 (Int.repr 105) ::
                Init_int8 (Int.repr 100) :: Init_int8 (Int.repr 103) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 116) ::
                Init_int8 (Int.repr 95) :: Init_int8 (Int.repr 100) ::
                Init_int8 (Int.repr 114) :: Init_int8 (Int.repr 111) ::
                Init_int8 (Int.repr 112) :: Init_int8 (Int.repr 58) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 102) ::
                Init_int8 (Int.repr 114) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 95) ::
                Init_int8 (Int.repr 102) :: Init_int8 (Int.repr 110) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 99) ::
                Init_int8 (Int.repr 97) :: Init_int8 (Int.repr 110) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 111) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 98) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 78) ::
                Init_int8 (Int.repr 85) :: Init_int8 (Int.repr 76) ::
                Init_int8 (Int.repr 76) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_8 := {|
  gvar_info := (tarray tschar 38);
  gvar_init := (Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 119) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 100) :: Init_int8 (Int.repr 95) ::
                Init_int8 (Int.repr 87) :: Init_int8 (Int.repr 105) ::
                Init_int8 (Int.repr 100) :: Init_int8 (Int.repr 103) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 116) ::
                Init_int8 (Int.repr 95) :: Init_int8 (Int.repr 117) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 119) ::
                Init_int8 (Int.repr 114) :: Init_int8 (Int.repr 97) ::
                Init_int8 (Int.repr 112) :: Init_int8 (Int.repr 58) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 111) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 99) ::
                Init_int8 (Int.repr 97) :: Init_int8 (Int.repr 110) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 111) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 98) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 78) ::
                Init_int8 (Int.repr 85) :: Init_int8 (Int.repr 76) ::
                Init_int8 (Int.repr 76) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_4 := {|
  gvar_info := (tarray tschar 19);
  gvar_init := (Init_int8 (Int.repr 76) :: Init_int8 (Int.repr 111) ::
                Init_int8 (Int.repr 99) :: Init_int8 (Int.repr 97) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 105) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 110) ::
                Init_int8 (Int.repr 58) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 37) :: Init_int8 (Int.repr 115) ::
                Init_int8 (Int.repr 58) :: Init_int8 (Int.repr 37) ::
                Init_int8 (Int.repr 100) :: Init_int8 (Int.repr 10) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_17 := {|
  gvar_info := (tarray tschar 38);
  gvar_init := (Init_int8 (Int.repr 98) :: Init_int8 (Int.repr 111) ::
                Init_int8 (Int.repr 114) :: Init_int8 (Int.repr 114) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 119) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 100) ::
                Init_int8 (Int.repr 95) :: Init_int8 (Int.repr 87) ::
                Init_int8 (Int.repr 105) :: Init_int8 (Int.repr 100) ::
                Init_int8 (Int.repr 103) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 95) ::
                Init_int8 (Int.repr 103) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 58) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 98) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 99) ::
                Init_int8 (Int.repr 97) :: Init_int8 (Int.repr 110) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 111) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 98) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 78) ::
                Init_int8 (Int.repr 85) :: Init_int8 (Int.repr 76) ::
                Init_int8 (Int.repr 76) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_14 := {|
  gvar_info := (tarray tschar 36);
  gvar_init := (Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 119) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 100) :: Init_int8 (Int.repr 95) ::
                Init_int8 (Int.repr 87) :: Init_int8 (Int.repr 105) ::
                Init_int8 (Int.repr 100) :: Init_int8 (Int.repr 103) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 116) ::
                Init_int8 (Int.repr 95) :: Init_int8 (Int.repr 100) ::
                Init_int8 (Int.repr 114) :: Init_int8 (Int.repr 111) ::
                Init_int8 (Int.repr 112) :: Init_int8 (Int.repr 58) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 111) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 99) ::
                Init_int8 (Int.repr 97) :: Init_int8 (Int.repr 110) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 111) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 98) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 78) ::
                Init_int8 (Int.repr 85) :: Init_int8 (Int.repr 76) ::
                Init_int8 (Int.repr 76) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_11 := {|
  gvar_info := (tarray tschar 38);
  gvar_init := (Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 119) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 100) :: Init_int8 (Int.repr 95) ::
                Init_int8 (Int.repr 87) :: Init_int8 (Int.repr 105) ::
                Init_int8 (Int.repr 100) :: Init_int8 (Int.repr 103) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 116) ::
                Init_int8 (Int.repr 95) :: Init_int8 (Int.repr 117) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 119) ::
                Init_int8 (Int.repr 114) :: Init_int8 (Int.repr 97) ::
                Init_int8 (Int.repr 112) :: Init_int8 (Int.repr 58) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 97) ::
                Init_int8 (Int.repr 108) :: Init_int8 (Int.repr 114) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 97) ::
                Init_int8 (Int.repr 100) :: Init_int8 (Int.repr 121) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 99) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 110) ::
                Init_int8 (Int.repr 115) :: Init_int8 (Int.repr 117) ::
                Init_int8 (Int.repr 109) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 100) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_1 := {|
  gvar_info := (tarray tschar 2);
  gvar_init := (Init_int8 (Int.repr 10) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_10 := {|
  gvar_info := (tarray tschar 11);
  gvar_init := (Init_int8 (Int.repr 119) :: Init_int8 (Int.repr 114) ::
                Init_int8 (Int.repr 97) :: Init_int8 (Int.repr 112) ::
                Init_int8 (Int.repr 112) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 114) :: Init_int8 (Int.repr 115) ::
                Init_int8 (Int.repr 46) :: Init_int8 (Int.repr 99) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_3 := {|
  gvar_info := (tarray tschar 20);
  gvar_init := (Init_int8 (Int.repr 67) :: Init_int8 (Int.repr 79) ::
                Init_int8 (Int.repr 78) :: Init_int8 (Int.repr 84) ::
                Init_int8 (Int.repr 82) :: Init_int8 (Int.repr 65) ::
                Init_int8 (Int.repr 67) :: Init_int8 (Int.repr 84) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 86) ::
                Init_int8 (Int.repr 73) :: Init_int8 (Int.repr 79) ::
                Init_int8 (Int.repr 76) :: Init_int8 (Int.repr 65) ::
                Init_int8 (Int.repr 84) :: Init_int8 (Int.repr 73) ::
                Init_int8 (Int.repr 79) :: Init_int8 (Int.repr 78) ::
                Init_int8 (Int.repr 10) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_18 := {|
  gvar_info := (tarray tschar 10);
  gvar_init := (Init_int8 (Int.repr 98) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 33) :: Init_int8 (Int.repr 61) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 78) ::
                Init_int8 (Int.repr 85) :: Init_int8 (Int.repr 76) ::
                Init_int8 (Int.repr 76) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_2 := {|
  gvar_info := (tarray tschar 194);
  gvar_init := (Init_int8 (Int.repr 226) :: Init_int8 (Int.repr 149) ::
                Init_int8 (Int.repr 144) :: Init_int8 (Int.repr 226) ::
                Init_int8 (Int.repr 149) :: Init_int8 (Int.repr 144) ::
                Init_int8 (Int.repr 226) :: Init_int8 (Int.repr 149) ::
                Init_int8 (Int.repr 144) :: Init_int8 (Int.repr 226) ::
                Init_int8 (Int.repr 149) :: Init_int8 (Int.repr 144) ::
                Init_int8 (Int.repr 226) :: Init_int8 (Int.repr 149) ::
                Init_int8 (Int.repr 144) :: Init_int8 (Int.repr 226) ::
                Init_int8 (Int.repr 149) :: Init_int8 (Int.repr 144) ::
                Init_int8 (Int.repr 226) :: Init_int8 (Int.repr 149) ::
                Init_int8 (Int.repr 144) :: Init_int8 (Int.repr 226) ::
                Init_int8 (Int.repr 149) :: Init_int8 (Int.repr 144) ::
                Init_int8 (Int.repr 226) :: Init_int8 (Int.repr 149) ::
                Init_int8 (Int.repr 144) :: Init_int8 (Int.repr 226) ::
                Init_int8 (Int.repr 149) :: Init_int8 (Int.repr 144) ::
                Init_int8 (Int.repr 226) :: Init_int8 (Int.repr 149) ::
                Init_int8 (Int.repr 144) :: Init_int8 (Int.repr 226) ::
                Init_int8 (Int.repr 149) :: Init_int8 (Int.repr 144) ::
                Init_int8 (Int.repr 226) :: Init_int8 (Int.repr 149) ::
                Init_int8 (Int.repr 144) :: Init_int8 (Int.repr 226) ::
                Init_int8 (Int.repr 149) :: Init_int8 (Int.repr 144) ::
                Init_int8 (Int.repr 226) :: Init_int8 (Int.repr 149) ::
                Init_int8 (Int.repr 144) :: Init_int8 (Int.repr 226) ::
                Init_int8 (Int.repr 149) :: Init_int8 (Int.repr 144) ::
                Init_int8 (Int.repr 226) :: Init_int8 (Int.repr 149) ::
                Init_int8 (Int.repr 144) :: Init_int8 (Int.repr 226) ::
                Init_int8 (Int.repr 149) :: Init_int8 (Int.repr 144) ::
                Init_int8 (Int.repr 226) :: Init_int8 (Int.repr 149) ::
                Init_int8 (Int.repr 144) :: Init_int8 (Int.repr 226) ::
                Init_int8 (Int.repr 149) :: Init_int8 (Int.repr 144) ::
                Init_int8 (Int.repr 226) :: Init_int8 (Int.repr 149) ::
                Init_int8 (Int.repr 144) :: Init_int8 (Int.repr 226) ::
                Init_int8 (Int.repr 149) :: Init_int8 (Int.repr 144) ::
                Init_int8 (Int.repr 226) :: Init_int8 (Int.repr 149) ::
                Init_int8 (Int.repr 144) :: Init_int8 (Int.repr 226) ::
                Init_int8 (Int.repr 149) :: Init_int8 (Int.repr 144) ::
                Init_int8 (Int.repr 226) :: Init_int8 (Int.repr 149) ::
                Init_int8 (Int.repr 144) :: Init_int8 (Int.repr 226) ::
                Init_int8 (Int.repr 149) :: Init_int8 (Int.repr 144) ::
                Init_int8 (Int.repr 226) :: Init_int8 (Int.repr 149) ::
                Init_int8 (Int.repr 144) :: Init_int8 (Int.repr 226) ::
                Init_int8 (Int.repr 149) :: Init_int8 (Int.repr 144) ::
                Init_int8 (Int.repr 226) :: Init_int8 (Int.repr 149) ::
                Init_int8 (Int.repr 144) :: Init_int8 (Int.repr 226) ::
                Init_int8 (Int.repr 149) :: Init_int8 (Int.repr 144) ::
                Init_int8 (Int.repr 226) :: Init_int8 (Int.repr 149) ::
                Init_int8 (Int.repr 144) :: Init_int8 (Int.repr 226) ::
                Init_int8 (Int.repr 149) :: Init_int8 (Int.repr 144) ::
                Init_int8 (Int.repr 226) :: Init_int8 (Int.repr 149) ::
                Init_int8 (Int.repr 144) :: Init_int8 (Int.repr 226) ::
                Init_int8 (Int.repr 149) :: Init_int8 (Int.repr 144) ::
                Init_int8 (Int.repr 226) :: Init_int8 (Int.repr 149) ::
                Init_int8 (Int.repr 144) :: Init_int8 (Int.repr 226) ::
                Init_int8 (Int.repr 149) :: Init_int8 (Int.repr 144) ::
                Init_int8 (Int.repr 226) :: Init_int8 (Int.repr 149) ::
                Init_int8 (Int.repr 144) :: Init_int8 (Int.repr 226) ::
                Init_int8 (Int.repr 149) :: Init_int8 (Int.repr 144) ::
                Init_int8 (Int.repr 226) :: Init_int8 (Int.repr 149) ::
                Init_int8 (Int.repr 144) :: Init_int8 (Int.repr 226) ::
                Init_int8 (Int.repr 149) :: Init_int8 (Int.repr 144) ::
                Init_int8 (Int.repr 226) :: Init_int8 (Int.repr 149) ::
                Init_int8 (Int.repr 144) :: Init_int8 (Int.repr 226) ::
                Init_int8 (Int.repr 149) :: Init_int8 (Int.repr 144) ::
                Init_int8 (Int.repr 226) :: Init_int8 (Int.repr 149) ::
                Init_int8 (Int.repr 144) :: Init_int8 (Int.repr 226) ::
                Init_int8 (Int.repr 149) :: Init_int8 (Int.repr 144) ::
                Init_int8 (Int.repr 226) :: Init_int8 (Int.repr 149) ::
                Init_int8 (Int.repr 144) :: Init_int8 (Int.repr 226) ::
                Init_int8 (Int.repr 149) :: Init_int8 (Int.repr 144) ::
                Init_int8 (Int.repr 226) :: Init_int8 (Int.repr 149) ::
                Init_int8 (Int.repr 144) :: Init_int8 (Int.repr 226) ::
                Init_int8 (Int.repr 149) :: Init_int8 (Int.repr 144) ::
                Init_int8 (Int.repr 226) :: Init_int8 (Int.repr 149) ::
                Init_int8 (Int.repr 144) :: Init_int8 (Int.repr 226) ::
                Init_int8 (Int.repr 149) :: Init_int8 (Int.repr 144) ::
                Init_int8 (Int.repr 226) :: Init_int8 (Int.repr 149) ::
                Init_int8 (Int.repr 144) :: Init_int8 (Int.repr 226) ::
                Init_int8 (Int.repr 149) :: Init_int8 (Int.repr 144) ::
                Init_int8 (Int.repr 226) :: Init_int8 (Int.repr 149) ::
                Init_int8 (Int.repr 144) :: Init_int8 (Int.repr 226) ::
                Init_int8 (Int.repr 149) :: Init_int8 (Int.repr 144) ::
                Init_int8 (Int.repr 226) :: Init_int8 (Int.repr 149) ::
                Init_int8 (Int.repr 144) :: Init_int8 (Int.repr 226) ::
                Init_int8 (Int.repr 149) :: Init_int8 (Int.repr 144) ::
                Init_int8 (Int.repr 226) :: Init_int8 (Int.repr 149) ::
                Init_int8 (Int.repr 144) :: Init_int8 (Int.repr 226) ::
                Init_int8 (Int.repr 149) :: Init_int8 (Int.repr 144) ::
                Init_int8 (Int.repr 226) :: Init_int8 (Int.repr 149) ::
                Init_int8 (Int.repr 144) :: Init_int8 (Int.repr 226) ::
                Init_int8 (Int.repr 149) :: Init_int8 (Int.repr 144) ::
                Init_int8 (Int.repr 226) :: Init_int8 (Int.repr 149) ::
                Init_int8 (Int.repr 144) :: Init_int8 (Int.repr 226) ::
                Init_int8 (Int.repr 149) :: Init_int8 (Int.repr 144) ::
                Init_int8 (Int.repr 226) :: Init_int8 (Int.repr 149) ::
                Init_int8 (Int.repr 144) :: Init_int8 (Int.repr 226) ::
                Init_int8 (Int.repr 149) :: Init_int8 (Int.repr 144) ::
                Init_int8 (Int.repr 10) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_13 := {|
  gvar_info := (tarray tschar 38);
  gvar_init := (Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 119) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 100) :: Init_int8 (Int.repr 95) ::
                Init_int8 (Int.repr 87) :: Init_int8 (Int.repr 105) ::
                Init_int8 (Int.repr 100) :: Init_int8 (Int.repr 103) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 116) ::
                Init_int8 (Int.repr 95) :: Init_int8 (Int.repr 98) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 114) ::
                Init_int8 (Int.repr 114) :: Init_int8 (Int.repr 111) ::
                Init_int8 (Int.repr 119) :: Init_int8 (Int.repr 58) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 111) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 99) ::
                Init_int8 (Int.repr 97) :: Init_int8 (Int.repr 110) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 111) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 98) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 78) ::
                Init_int8 (Int.repr 85) :: Init_int8 (Int.repr 76) ::
                Init_int8 (Int.repr 76) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_7 := {|
  gvar_info := (tarray tschar 16);
  gvar_init := (Init_int8 (Int.repr 77) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 115) :: Init_int8 (Int.repr 115) ::
                Init_int8 (Int.repr 97) :: Init_int8 (Int.repr 103) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 58) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 37) :: Init_int8 (Int.repr 115) ::
                Init_int8 (Int.repr 10) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v_stderr := {|
  gvar_info := (tptr (Tstruct __IO_FILE noattr));
  gvar_init := nil;
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition f_contract_default_handler := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_file, (tptr tschar)) :: (_line, tint) ::
                (_func, (tptr tschar)) :: (_expr, (tptr tschar)) ::
                (_msg, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _fprintf (Tfunction
                     ((tptr (Tstruct __IO_FILE noattr)) :: (tptr tschar) ::
                      nil) tint
                     {|cc_vararg:=(Some 2); cc_unproto:=false; cc_structret:=false|}))
    ((Evar _stderr (tptr (Tstruct __IO_FILE noattr))) ::
     (Evar ___stringlit_1 (tarray tschar 2)) :: nil))
  (Ssequence
    (Scall None
      (Evar _fprintf (Tfunction
                       ((tptr (Tstruct __IO_FILE noattr)) :: (tptr tschar) ::
                        nil) tint
                       {|cc_vararg:=(Some 2); cc_unproto:=false; cc_structret:=false|}))
      ((Evar _stderr (tptr (Tstruct __IO_FILE noattr))) ::
       (Evar ___stringlit_2 (tarray tschar 194)) :: nil))
    (Ssequence
      (Scall None
        (Evar _fprintf (Tfunction
                         ((tptr (Tstruct __IO_FILE noattr)) ::
                          (tptr tschar) :: nil) tint
                         {|cc_vararg:=(Some 2); cc_unproto:=false; cc_structret:=false|}))
        ((Evar _stderr (tptr (Tstruct __IO_FILE noattr))) ::
         (Evar ___stringlit_3 (tarray tschar 20)) :: nil))
      (Ssequence
        (Scall None
          (Evar _fprintf (Tfunction
                           ((tptr (Tstruct __IO_FILE noattr)) ::
                            (tptr tschar) :: nil) tint
                           {|cc_vararg:=(Some 2); cc_unproto:=false; cc_structret:=false|}))
          ((Evar _stderr (tptr (Tstruct __IO_FILE noattr))) ::
           (Evar ___stringlit_2 (tarray tschar 194)) :: nil))
        (Ssequence
          (Scall None
            (Evar _fprintf (Tfunction
                             ((tptr (Tstruct __IO_FILE noattr)) ::
                              (tptr tschar) :: nil) tint
                             {|cc_vararg:=(Some 2); cc_unproto:=false; cc_structret:=false|}))
            ((Evar _stderr (tptr (Tstruct __IO_FILE noattr))) ::
             (Evar ___stringlit_4 (tarray tschar 19)) ::
             (Etempvar _file (tptr tschar)) :: (Etempvar _line tint) :: nil))
          (Ssequence
            (Scall None
              (Evar _fprintf (Tfunction
                               ((tptr (Tstruct __IO_FILE noattr)) ::
                                (tptr tschar) :: nil) tint
                               {|cc_vararg:=(Some 2); cc_unproto:=false; cc_structret:=false|}))
              ((Evar _stderr (tptr (Tstruct __IO_FILE noattr))) ::
               (Evar ___stringlit_5 (tarray tschar 16)) ::
               (Etempvar _func (tptr tschar)) :: nil))
            (Ssequence
              (Scall None
                (Evar _fprintf (Tfunction
                                 ((tptr (Tstruct __IO_FILE noattr)) ::
                                  (tptr tschar) :: nil) tint
                                 {|cc_vararg:=(Some 2); cc_unproto:=false; cc_structret:=false|}))
                ((Evar _stderr (tptr (Tstruct __IO_FILE noattr))) ::
                 (Evar ___stringlit_6 (tarray tschar 16)) ::
                 (Etempvar _expr (tptr tschar)) :: nil))
              (Ssequence
                (Sifthenelse (Ebinop One (Etempvar _msg (tptr tschar))
                               (Ecast (Econst_int (Int.repr 0) tint)
                                 (tptr tvoid)) tint)
                  (Scall None
                    (Evar _fprintf (Tfunction
                                     ((tptr (Tstruct __IO_FILE noattr)) ::
                                      (tptr tschar) :: nil) tint
                                     {|cc_vararg:=(Some 2); cc_unproto:=false; cc_structret:=false|}))
                    ((Evar _stderr (tptr (Tstruct __IO_FILE noattr))) ::
                     (Evar ___stringlit_7 (tarray tschar 16)) ::
                     (Etempvar _msg (tptr tschar)) :: nil))
                  Sskip)
                (Ssequence
                  (Scall None
                    (Evar _fprintf (Tfunction
                                     ((tptr (Tstruct __IO_FILE noattr)) ::
                                      (tptr tschar) :: nil) tint
                                     {|cc_vararg:=(Some 2); cc_unproto:=false; cc_structret:=false|}))
                    ((Evar _stderr (tptr (Tstruct __IO_FILE noattr))) ::
                     (Evar ___stringlit_2 (tarray tschar 194)) :: nil))
                  (Ssequence
                    (Scall None
                      (Evar _fprintf (Tfunction
                                       ((tptr (Tstruct __IO_FILE noattr)) ::
                                        (tptr tschar) :: nil) tint
                                       {|cc_vararg:=(Some 2); cc_unproto:=false; cc_structret:=false|}))
                      ((Evar _stderr (tptr (Tstruct __IO_FILE noattr))) ::
                       (Evar ___stringlit_1 (tarray tschar 2)) :: nil))
                    (Ssequence
                      (Scall None
                        (Evar _fflush (Tfunction
                                        ((tptr (Tstruct __IO_FILE noattr)) ::
                                         nil) tint cc_default))
                        ((Evar _stderr (tptr (Tstruct __IO_FILE noattr))) ::
                         nil))
                      (Scall None
                        (Evar _abort (Tfunction nil tvoid cc_default)) nil))))))))))))
|}.

Definition v_canon_contract_handler := {|
  gvar_info := (tptr (Tfunction
                       ((tptr tschar) :: tint :: (tptr tschar) ::
                        (tptr tschar) :: (tptr tschar) :: nil) tvoid
                       cc_default));
  gvar_init := (Init_addrof _contract_default_handler (Ptrofs.repr 0) :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition f_contract_fail_ := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_file, (tptr tschar)) :: (_line, tint) ::
                (_func, (tptr tschar)) :: (_expr, (tptr tschar)) ::
                (_msg, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _canon_contract_handler (tptr (Tfunction
                                          ((tptr tschar) :: tint ::
                                           (tptr tschar) :: (tptr tschar) ::
                                           (tptr tschar) :: nil) tvoid
                                          cc_default)))
    ((Etempvar _file (tptr tschar)) :: (Etempvar _line tint) ::
     (Etempvar _func (tptr tschar)) :: (Etempvar _expr (tptr tschar)) ::
     (Etempvar _msg (tptr tschar)) :: nil))
  (Scall None (Evar _abort (Tfunction nil tvoid cc_default)) nil))
|}.

Definition f_mem_alloc := {|
  fn_return := (tptr tvoid);
  fn_callconv := cc_default;
  fn_params := ((_size, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Oeq (Etempvar _size tulong)
                 (Econst_int (Int.repr 0) tuint) tint)
    (Sreturn (Some (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))))
    Sskip)
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Etempvar _size tulong) :: nil))
    (Sreturn (Some (Etempvar _t'1 (tptr tvoid))))))
|}.

Definition f_mem_free := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_ptr, (tptr tvoid)) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
  ((Etempvar _ptr (tptr tvoid)) :: nil))
|}.

Definition f_owned_Widget_wrap := {|
  fn_return := tvoid;
  fn_callconv := {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|};
  fn_params := ((__res, (tptr (Tstruct __1071 noattr))) ::
                (_ptr, (tptr (Tstruct __1069 noattr))) :: nil);
  fn_vars := ((___compound, (Tstruct __1071 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Sassign
      (Efield (Evar ___compound (Tstruct __1071 noattr)) _ptr
        (tptr (Tstruct __1069 noattr)))
      (Etempvar _ptr (tptr (Tstruct __1069 noattr))))
    (Sassign
      (Ederef (Etempvar __res (tptr (Tstruct __1071 noattr)))
        (Tstruct __1071 noattr)) (Evar ___compound (Tstruct __1071 noattr))))
  (Sreturn None))
|}.

Definition v___func__ := {|
  gvar_info := (tarray tschar 20);
  gvar_init := (Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 119) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 100) :: Init_int8 (Int.repr 95) ::
                Init_int8 (Int.repr 87) :: Init_int8 (Int.repr 105) ::
                Init_int8 (Int.repr 100) :: Init_int8 (Int.repr 103) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 116) ::
                Init_int8 (Int.repr 95) :: Init_int8 (Int.repr 117) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 119) ::
                Init_int8 (Int.repr 114) :: Init_int8 (Int.repr 97) ::
                Init_int8 (Int.repr 112) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition f_owned_Widget_unwrap := {|
  fn_return := (tptr (Tstruct __1069 noattr));
  fn_callconv := cc_default;
  fn_params := ((_o, (tptr (Tstruct __1071 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_raw, (tptr (Tstruct __1069 noattr))) :: nil);
  fn_body :=
(Ssequence
  (Sloop
    (Sifthenelse (Eunop Onotbool
                   (Ebinop One (Etempvar _o (tptr (Tstruct __1071 noattr)))
                     (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                     tint) tint)
      (Scall None
        (Evar _contract_fail_ (Tfunction
                                ((tptr tschar) :: tint :: (tptr tschar) ::
                                 (tptr tschar) :: (tptr tschar) :: nil) tvoid
                                cc_default))
        ((Evar ___stringlit_10 (tarray tschar 11)) ::
         (Econst_int (Int.repr 13) tint) ::
         (Evar ___func__ (tarray tschar 20)) ::
         (Evar ___stringlit_9 (tarray tschar 10)) ::
         (Evar ___stringlit_8 (tarray tschar 38)) :: nil))
      Sskip)
    Sbreak)
  (Ssequence
    (Sloop
      (Sifthenelse (Eunop Onotbool
                     (Ebinop One
                       (Efield
                         (Ederef (Etempvar _o (tptr (Tstruct __1071 noattr)))
                           (Tstruct __1071 noattr)) _ptr
                         (tptr (Tstruct __1069 noattr)))
                       (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                       tint) tint)
        (Scall None
          (Evar _contract_fail_ (Tfunction
                                  ((tptr tschar) :: tint :: (tptr tschar) ::
                                   (tptr tschar) :: (tptr tschar) :: nil)
                                  tvoid cc_default))
          ((Evar ___stringlit_10 (tarray tschar 11)) ::
           (Econst_int (Int.repr 13) tint) ::
           (Evar ___func__ (tarray tschar 20)) ::
           (Evar ___stringlit_12 (tarray tschar 15)) ::
           (Evar ___stringlit_11 (tarray tschar 38)) :: nil))
        Sskip)
      Sbreak)
    (Ssequence
      (Sset _raw
        (Efield
          (Ederef (Etempvar _o (tptr (Tstruct __1071 noattr)))
            (Tstruct __1071 noattr)) _ptr (tptr (Tstruct __1069 noattr))))
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _o (tptr (Tstruct __1071 noattr)))
              (Tstruct __1071 noattr)) _ptr (tptr (Tstruct __1069 noattr)))
          (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
        (Sreturn (Some (Etempvar _raw (tptr (Tstruct __1069 noattr)))))))))
|}.

Definition v___func____1 := {|
  gvar_info := (tarray tschar 20);
  gvar_init := (Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 119) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 100) :: Init_int8 (Int.repr 95) ::
                Init_int8 (Int.repr 87) :: Init_int8 (Int.repr 105) ::
                Init_int8 (Int.repr 100) :: Init_int8 (Int.repr 103) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 116) ::
                Init_int8 (Int.repr 95) :: Init_int8 (Int.repr 98) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 114) ::
                Init_int8 (Int.repr 114) :: Init_int8 (Int.repr 111) ::
                Init_int8 (Int.repr 119) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition f_owned_Widget_borrow := {|
  fn_return := (tptr (Tstruct __1069 noattr));
  fn_callconv := cc_default;
  fn_params := ((_o, (tptr (Tstruct __1071 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sloop
    (Sifthenelse (Eunop Onotbool
                   (Ebinop One (Etempvar _o (tptr (Tstruct __1071 noattr)))
                     (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                     tint) tint)
      (Scall None
        (Evar _contract_fail_ (Tfunction
                                ((tptr tschar) :: tint :: (tptr tschar) ::
                                 (tptr tschar) :: (tptr tschar) :: nil) tvoid
                                cc_default))
        ((Evar ___stringlit_10 (tarray tschar 11)) ::
         (Econst_int (Int.repr 13) tint) ::
         (Evar ___func____1 (tarray tschar 20)) ::
         (Evar ___stringlit_9 (tarray tschar 10)) ::
         (Evar ___stringlit_13 (tarray tschar 38)) :: nil))
      Sskip)
    Sbreak)
  (Sreturn (Some (Efield
                   (Ederef (Etempvar _o (tptr (Tstruct __1071 noattr)))
                     (Tstruct __1071 noattr)) _ptr
                   (tptr (Tstruct __1069 noattr))))))
|}.

Definition v___func____2 := {|
  gvar_info := (tarray tschar 18);
  gvar_init := (Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 119) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 100) :: Init_int8 (Int.repr 95) ::
                Init_int8 (Int.repr 87) :: Init_int8 (Int.repr 105) ::
                Init_int8 (Int.repr 100) :: Init_int8 (Int.repr 103) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 116) ::
                Init_int8 (Int.repr 95) :: Init_int8 (Int.repr 100) ::
                Init_int8 (Int.repr 114) :: Init_int8 (Int.repr 111) ::
                Init_int8 (Int.repr 112) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition f_owned_Widget_drop := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_o, (tptr (Tstruct __1071 noattr))) ::
                (_free_fn,
                 (tptr (Tfunction ((tptr (Tstruct __1069 noattr)) :: nil)
                         tvoid cc_default))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sloop
    (Sifthenelse (Eunop Onotbool
                   (Ebinop One (Etempvar _o (tptr (Tstruct __1071 noattr)))
                     (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                     tint) tint)
      (Scall None
        (Evar _contract_fail_ (Tfunction
                                ((tptr tschar) :: tint :: (tptr tschar) ::
                                 (tptr tschar) :: (tptr tschar) :: nil) tvoid
                                cc_default))
        ((Evar ___stringlit_10 (tarray tschar 11)) ::
         (Econst_int (Int.repr 13) tint) ::
         (Evar ___func____2 (tarray tschar 18)) ::
         (Evar ___stringlit_9 (tarray tschar 10)) ::
         (Evar ___stringlit_14 (tarray tschar 36)) :: nil))
      Sskip)
    Sbreak)
  (Ssequence
    (Sloop
      (Sifthenelse (Eunop Onotbool
                     (Ebinop One
                       (Etempvar _free_fn (tptr (Tfunction
                                                  ((tptr (Tstruct __1069 noattr)) ::
                                                   nil) tvoid cc_default)))
                       (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                       tint) tint)
        (Scall None
          (Evar _contract_fail_ (Tfunction
                                  ((tptr tschar) :: tint :: (tptr tschar) ::
                                   (tptr tschar) :: (tptr tschar) :: nil)
                                  tvoid cc_default))
          ((Evar ___stringlit_10 (tarray tschar 11)) ::
           (Econst_int (Int.repr 13) tint) ::
           (Evar ___func____2 (tarray tschar 18)) ::
           (Evar ___stringlit_16 (tarray tschar 16)) ::
           (Evar ___stringlit_15 (tarray tschar 42)) :: nil))
        Sskip)
      Sbreak)
    (Sifthenelse (Ebinop One
                   (Efield
                     (Ederef (Etempvar _o (tptr (Tstruct __1071 noattr)))
                       (Tstruct __1071 noattr)) _ptr
                     (tptr (Tstruct __1069 noattr)))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
      (Ssequence
        (Scall None
          (Etempvar _free_fn (tptr (Tfunction
                                     ((tptr (Tstruct __1069 noattr)) :: nil)
                                     tvoid cc_default)))
          ((Efield
             (Ederef (Etempvar _o (tptr (Tstruct __1071 noattr)))
               (Tstruct __1071 noattr)) _ptr (tptr (Tstruct __1069 noattr))) ::
           nil))
        (Sassign
          (Efield
            (Ederef (Etempvar _o (tptr (Tstruct __1071 noattr)))
              (Tstruct __1071 noattr)) _ptr (tptr (Tstruct __1069 noattr)))
          (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))))
      Sskip)))
|}.

Definition f_borrowed_Widget_from := {|
  fn_return := tvoid;
  fn_callconv := {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|};
  fn_params := ((__res, (tptr (Tstruct __1091 noattr))) ::
                (_ptr, (tptr (Tstruct __1069 noattr))) :: nil);
  fn_vars := ((___compound, (Tstruct __1091 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Sassign
      (Efield (Evar ___compound (Tstruct __1091 noattr)) _ptr
        (tptr (Tstruct __1069 noattr)))
      (Etempvar _ptr (tptr (Tstruct __1069 noattr))))
    (Sassign
      (Ederef (Etempvar __res (tptr (Tstruct __1091 noattr)))
        (Tstruct __1091 noattr)) (Evar ___compound (Tstruct __1091 noattr))))
  (Sreturn None))
|}.

Definition v___func____3 := {|
  gvar_info := (tarray tschar 20);
  gvar_init := (Init_int8 (Int.repr 98) :: Init_int8 (Int.repr 111) ::
                Init_int8 (Int.repr 114) :: Init_int8 (Int.repr 114) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 119) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 100) ::
                Init_int8 (Int.repr 95) :: Init_int8 (Int.repr 87) ::
                Init_int8 (Int.repr 105) :: Init_int8 (Int.repr 100) ::
                Init_int8 (Int.repr 103) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 95) ::
                Init_int8 (Int.repr 103) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition f_borrowed_Widget_get := {|
  fn_return := (tptr (Tstruct __1069 noattr));
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct __1091 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sloop
    (Sifthenelse (Eunop Onotbool
                   (Ebinop One (Etempvar _b (tptr (Tstruct __1091 noattr)))
                     (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                     tint) tint)
      (Scall None
        (Evar _contract_fail_ (Tfunction
                                ((tptr tschar) :: tint :: (tptr tschar) ::
                                 (tptr tschar) :: (tptr tschar) :: nil) tvoid
                                cc_default))
        ((Evar ___stringlit_10 (tarray tschar 11)) ::
         (Econst_int (Int.repr 14) tint) ::
         (Evar ___func____3 (tarray tschar 20)) ::
         (Evar ___stringlit_18 (tarray tschar 10)) ::
         (Evar ___stringlit_17 (tarray tschar 38)) :: nil))
      Sskip)
    Sbreak)
  (Sreturn (Some (Efield
                   (Ederef (Etempvar _b (tptr (Tstruct __1091 noattr)))
                     (Tstruct __1091 noattr)) _ptr
                   (tptr (Tstruct __1069 noattr))))))
|}.

Definition f_widget_new := {|
  fn_return := (tptr (Tstruct __1069 noattr));
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall (Some _t'1)
    (Evar _mem_alloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
    ((Esizeof (Tstruct __1069 noattr) tulong) :: nil))
  (Sreturn (Some (Ecast (Etempvar _t'1 (tptr tvoid))
                   (tptr (Tstruct __1069 noattr))))))
|}.

Definition f_widget_free := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_w, (tptr (Tstruct __1069 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Scall None
  (Evar _mem_free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
  ((Etempvar _w (tptr (Tstruct __1069 noattr))) :: nil))
|}.

Definition f_ok_wrap_borrow_drop := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_o, (Tstruct __1071 noattr)) ::
              (__res, (Tstruct __1071 noattr)) :: nil);
  fn_temps := ((_p, (tptr (Tstruct __1069 noattr))) ::
               (_b, (tptr (Tstruct __1069 noattr))) :: (_v, tint) ::
               (_t'2, (tptr (Tstruct __1069 noattr))) ::
               (_t'1, (tptr (Tstruct __1069 noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _widget_new (Tfunction nil (tptr (Tstruct __1069 noattr))
                          cc_default)) nil)
    (Sset _p (Etempvar _t'1 (tptr (Tstruct __1069 noattr)))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr (Tstruct __1069 noattr)))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _p (tptr (Tstruct __1069 noattr)))
            (Tstruct __1069 noattr)) _value tint)
        (Econst_int (Int.repr 42) tint))
      (Ssequence
        (Ssequence
          (Scall None
            (Evar _owned_Widget_wrap (Tfunction
                                       ((tptr (Tstruct __1071 noattr)) ::
                                        (tptr (Tstruct __1069 noattr)) ::
                                        nil) tvoid
                                       {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
            ((Eaddrof (Evar __res (Tstruct __1071 noattr))
               (tptr (Tstruct __1071 noattr))) ::
             (Etempvar _p (tptr (Tstruct __1069 noattr))) :: nil))
          (Sassign (Evar _o (Tstruct __1071 noattr))
            (Evar __res (Tstruct __1071 noattr))))
        (Ssequence
          (Ssequence
            (Scall (Some _t'2)
              (Evar _owned_Widget_borrow (Tfunction
                                           ((tptr (Tstruct __1071 noattr)) ::
                                            nil)
                                           (tptr (Tstruct __1069 noattr))
                                           cc_default))
              ((Eaddrof (Evar _o (Tstruct __1071 noattr))
                 (tptr (Tstruct __1071 noattr))) :: nil))
            (Sset _b (Etempvar _t'2 (tptr (Tstruct __1069 noattr)))))
          (Ssequence
            (Sset _v
              (Efield
                (Ederef (Etempvar _b (tptr (Tstruct __1069 noattr)))
                  (Tstruct __1069 noattr)) _value tint))
            (Ssequence
              (Scall None
                (Evar _owned_Widget_drop (Tfunction
                                           ((tptr (Tstruct __1071 noattr)) ::
                                            (tptr (Tfunction
                                                    ((tptr (Tstruct __1069 noattr)) ::
                                                     nil) tvoid cc_default)) ::
                                            nil) tvoid cc_default))
                ((Eaddrof (Evar _o (Tstruct __1071 noattr))
                   (tptr (Tstruct __1071 noattr))) ::
                 (Evar _widget_free (Tfunction
                                      ((tptr (Tstruct __1069 noattr)) :: nil)
                                      tvoid cc_default)) :: nil))
              (Sreturn (Some (Etempvar _v tint))))))))))
|}.

Definition f_ok_wrap_unwrap_free := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_o, (Tstruct __1071 noattr)) ::
              (__res, (Tstruct __1071 noattr)) :: nil);
  fn_temps := ((_p, (tptr (Tstruct __1069 noattr))) ::
               (_q, (tptr (Tstruct __1069 noattr))) ::
               (_t'2, (tptr (Tstruct __1069 noattr))) ::
               (_t'1, (tptr (Tstruct __1069 noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _widget_new (Tfunction nil (tptr (Tstruct __1069 noattr))
                          cc_default)) nil)
    (Sset _p (Etempvar _t'1 (tptr (Tstruct __1069 noattr)))))
  (Ssequence
    (Ssequence
      (Scall None
        (Evar _owned_Widget_wrap (Tfunction
                                   ((tptr (Tstruct __1071 noattr)) ::
                                    (tptr (Tstruct __1069 noattr)) :: nil)
                                   tvoid
                                   {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
        ((Eaddrof (Evar __res (Tstruct __1071 noattr))
           (tptr (Tstruct __1071 noattr))) ::
         (Etempvar _p (tptr (Tstruct __1069 noattr))) :: nil))
      (Sassign (Evar _o (Tstruct __1071 noattr))
        (Evar __res (Tstruct __1071 noattr))))
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _owned_Widget_unwrap (Tfunction
                                       ((tptr (Tstruct __1071 noattr)) ::
                                        nil) (tptr (Tstruct __1069 noattr))
                                       cc_default))
          ((Eaddrof (Evar _o (Tstruct __1071 noattr))
             (tptr (Tstruct __1071 noattr))) :: nil))
        (Sset _q (Etempvar _t'2 (tptr (Tstruct __1069 noattr)))))
      (Ssequence
        (Scall None
          (Evar _widget_free (Tfunction
                               ((tptr (Tstruct __1069 noattr)) :: nil) tvoid
                               cc_default))
          ((Etempvar _q (tptr (Tstruct __1069 noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_ok_borrowed_wrapper := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_b, (Tstruct __1091 noattr)) ::
              (__res, (Tstruct __1091 noattr)) :: nil);
  fn_temps := ((_p, (tptr (Tstruct __1069 noattr))) :: (_v, tint) ::
               (_t'2, (tptr (Tstruct __1069 noattr))) ::
               (_t'1, (tptr (Tstruct __1069 noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _widget_new (Tfunction nil (tptr (Tstruct __1069 noattr))
                          cc_default)) nil)
    (Sset _p (Etempvar _t'1 (tptr (Tstruct __1069 noattr)))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr (Tstruct __1069 noattr)))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _p (tptr (Tstruct __1069 noattr)))
            (Tstruct __1069 noattr)) _value tint)
        (Econst_int (Int.repr 7) tint))
      (Ssequence
        (Ssequence
          (Scall None
            (Evar _borrowed_Widget_from (Tfunction
                                          ((tptr (Tstruct __1091 noattr)) ::
                                           (tptr (Tstruct __1069 noattr)) ::
                                           nil) tvoid
                                          {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
            ((Eaddrof (Evar __res (Tstruct __1091 noattr))
               (tptr (Tstruct __1091 noattr))) ::
             (Etempvar _p (tptr (Tstruct __1069 noattr))) :: nil))
          (Sassign (Evar _b (Tstruct __1091 noattr))
            (Evar __res (Tstruct __1091 noattr))))
        (Ssequence
          (Ssequence
            (Scall (Some _t'2)
              (Evar _borrowed_Widget_get (Tfunction
                                           ((tptr (Tstruct __1091 noattr)) ::
                                            nil)
                                           (tptr (Tstruct __1069 noattr))
                                           cc_default))
              ((Eaddrof (Evar _b (Tstruct __1091 noattr))
                 (tptr (Tstruct __1091 noattr))) :: nil))
            (Sset _v
              (Efield
                (Ederef (Etempvar _t'2 (tptr (Tstruct __1069 noattr)))
                  (Tstruct __1069 noattr)) _value tint)))
          (Ssequence
            (Scall None
              (Evar _widget_free (Tfunction
                                   ((tptr (Tstruct __1069 noattr)) :: nil)
                                   tvoid cc_default))
              ((Etempvar _p (tptr (Tstruct __1069 noattr))) :: nil))
            (Sreturn (Some (Etempvar _v tint)))))))))
|}.

Definition f_ok_write_in_loop := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr (Tstruct __1069 noattr))) :: (_i, tint) ::
               (_t'1, (tptr (Tstruct __1069 noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _widget_new (Tfunction nil (tptr (Tstruct __1069 noattr))
                          cc_default)) nil)
    (Sset _p (Etempvar _t'1 (tptr (Tstruct __1069 noattr)))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr (Tstruct __1069 noattr)))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Sset _i (Econst_int (Int.repr 0) tint))
        (Sloop
          (Ssequence
            (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                           (Econst_int (Int.repr 3) tint) tint)
              Sskip
              Sbreak)
            (Sassign
              (Efield
                (Ederef (Etempvar _p (tptr (Tstruct __1069 noattr)))
                  (Tstruct __1069 noattr)) _value tint) (Etempvar _i tint)))
          (Sset _i
            (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
              tint))))
      (Ssequence
        (Scall None
          (Evar _widget_free (Tfunction
                               ((tptr (Tstruct __1069 noattr)) :: nil) tvoid
                               cc_default))
          ((Etempvar _p (tptr (Tstruct __1069 noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_ok_wrap_and_drop_in_loop := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_o, (Tstruct __1071 noattr)) ::
              (__res, (Tstruct __1071 noattr)) :: nil);
  fn_temps := ((_sum, tint) :: (_i, tint) ::
               (_p, (tptr (Tstruct __1069 noattr))) ::
               (_t'2, (tptr (Tstruct __1069 noattr))) ::
               (_t'1, (tptr (Tstruct __1069 noattr))) :: nil);
  fn_body :=
(Ssequence
  (Sset _sum (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Ssequence
      (Sset _i (Econst_int (Int.repr 0) tint))
      (Sloop
        (Ssequence
          (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                         (Econst_int (Int.repr 3) tint) tint)
            Sskip
            Sbreak)
          (Ssequence
            (Ssequence
              (Scall (Some _t'1)
                (Evar _widget_new (Tfunction nil
                                    (tptr (Tstruct __1069 noattr))
                                    cc_default)) nil)
              (Sset _p (Etempvar _t'1 (tptr (Tstruct __1069 noattr)))))
            (Ssequence
              (Sifthenelse (Ebinop Oeq
                             (Etempvar _p (tptr (Tstruct __1069 noattr)))
                             (Ecast (Econst_int (Int.repr 0) tint)
                               (tptr tvoid)) tint)
                Scontinue
                Sskip)
              (Ssequence
                (Sassign
                  (Efield
                    (Ederef (Etempvar _p (tptr (Tstruct __1069 noattr)))
                      (Tstruct __1069 noattr)) _value tint)
                  (Etempvar _i tint))
                (Ssequence
                  (Ssequence
                    (Scall None
                      (Evar _owned_Widget_wrap (Tfunction
                                                 ((tptr (Tstruct __1071 noattr)) ::
                                                  (tptr (Tstruct __1069 noattr)) ::
                                                  nil) tvoid
                                                 {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
                      ((Eaddrof (Evar __res (Tstruct __1071 noattr))
                         (tptr (Tstruct __1071 noattr))) ::
                       (Etempvar _p (tptr (Tstruct __1069 noattr))) :: nil))
                    (Sassign (Evar _o (Tstruct __1071 noattr))
                      (Evar __res (Tstruct __1071 noattr))))
                  (Ssequence
                    (Ssequence
                      (Scall (Some _t'2)
                        (Evar _owned_Widget_borrow (Tfunction
                                                     ((tptr (Tstruct __1071 noattr)) ::
                                                      nil)
                                                     (tptr (Tstruct __1069 noattr))
                                                     cc_default))
                        ((Eaddrof (Evar _o (Tstruct __1071 noattr))
                           (tptr (Tstruct __1071 noattr))) :: nil))
                      (Sset _sum
                        (Ebinop Oadd (Etempvar _sum tint)
                          (Efield
                            (Ederef
                              (Etempvar _t'2 (tptr (Tstruct __1069 noattr)))
                              (Tstruct __1069 noattr)) _value tint) tint)))
                    (Ssequence
                      (Scall None
                        (Evar _owned_Widget_drop (Tfunction
                                                   ((tptr (Tstruct __1071 noattr)) ::
                                                    (tptr (Tfunction
                                                            ((tptr (Tstruct __1069 noattr)) ::
                                                             nil) tvoid
                                                            cc_default)) ::
                                                    nil) tvoid cc_default))
                        ((Eaddrof (Evar _o (Tstruct __1071 noattr))
                           (tptr (Tstruct __1071 noattr))) ::
                         (Evar _widget_free (Tfunction
                                              ((tptr (Tstruct __1069 noattr)) ::
                                               nil) tvoid cc_default)) ::
                         nil))
                      (Sifthenelse (Ebinop Ogt (Etempvar _sum tint)
                                     (Econst_int (Int.repr 100) tint) tint)
                        Sbreak
                        Sskip))))))))
        (Sset _i
          (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
            tint))))
    (Sreturn (Some (Etempvar _sum tint)))))
|}.

Definition f_bad_write_after_wrap := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_o, (Tstruct __1071 noattr)) ::
              (__res, (Tstruct __1071 noattr)) :: nil);
  fn_temps := ((_p, (tptr (Tstruct __1069 noattr))) ::
               (_t'1, (tptr (Tstruct __1069 noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _widget_new (Tfunction nil (tptr (Tstruct __1069 noattr))
                          cc_default)) nil)
    (Sset _p (Etempvar _t'1 (tptr (Tstruct __1069 noattr)))))
  (Ssequence
    (Ssequence
      (Scall None
        (Evar _owned_Widget_wrap (Tfunction
                                   ((tptr (Tstruct __1071 noattr)) ::
                                    (tptr (Tstruct __1069 noattr)) :: nil)
                                   tvoid
                                   {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
        ((Eaddrof (Evar __res (Tstruct __1071 noattr))
           (tptr (Tstruct __1071 noattr))) ::
         (Etempvar _p (tptr (Tstruct __1069 noattr))) :: nil))
      (Sassign (Evar _o (Tstruct __1071 noattr))
        (Evar __res (Tstruct __1071 noattr))))
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _p (tptr (Tstruct __1069 noattr)))
            (Tstruct __1069 noattr)) _value tint)
        (Econst_int (Int.repr 1) tint))
      (Ssequence
        (Scall None
          (Evar _owned_Widget_drop (Tfunction
                                     ((tptr (Tstruct __1071 noattr)) ::
                                      (tptr (Tfunction
                                              ((tptr (Tstruct __1069 noattr)) ::
                                               nil) tvoid cc_default)) ::
                                      nil) tvoid cc_default))
          ((Eaddrof (Evar _o (Tstruct __1071 noattr))
             (tptr (Tstruct __1071 noattr))) ::
           (Evar _widget_free (Tfunction
                                ((tptr (Tstruct __1069 noattr)) :: nil) tvoid
                                cc_default)) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_bad_unwrap_twice := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_o, (Tstruct __1071 noattr)) ::
              (__res, (Tstruct __1071 noattr)) :: nil);
  fn_temps := ((_q, (tptr (Tstruct __1069 noattr))) ::
               (_r, (tptr (Tstruct __1069 noattr))) ::
               (_t'3, (tptr (Tstruct __1069 noattr))) ::
               (_t'2, (tptr (Tstruct __1069 noattr))) ::
               (_t'1, (tptr (Tstruct __1069 noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _widget_new (Tfunction nil (tptr (Tstruct __1069 noattr))
                            cc_default)) nil)
      (Scall None
        (Evar _owned_Widget_wrap (Tfunction
                                   ((tptr (Tstruct __1071 noattr)) ::
                                    (tptr (Tstruct __1069 noattr)) :: nil)
                                   tvoid
                                   {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
        ((Eaddrof (Evar __res (Tstruct __1071 noattr))
           (tptr (Tstruct __1071 noattr))) ::
         (Etempvar _t'1 (tptr (Tstruct __1069 noattr))) :: nil)))
    (Sassign (Evar _o (Tstruct __1071 noattr))
      (Evar __res (Tstruct __1071 noattr))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _owned_Widget_unwrap (Tfunction
                                     ((tptr (Tstruct __1071 noattr)) :: nil)
                                     (tptr (Tstruct __1069 noattr))
                                     cc_default))
        ((Eaddrof (Evar _o (Tstruct __1071 noattr))
           (tptr (Tstruct __1071 noattr))) :: nil))
      (Sset _q (Etempvar _t'2 (tptr (Tstruct __1069 noattr)))))
    (Ssequence
      (Ssequence
        (Scall (Some _t'3)
          (Evar _owned_Widget_unwrap (Tfunction
                                       ((tptr (Tstruct __1071 noattr)) ::
                                        nil) (tptr (Tstruct __1069 noattr))
                                       cc_default))
          ((Eaddrof (Evar _o (Tstruct __1071 noattr))
             (tptr (Tstruct __1071 noattr))) :: nil))
        (Sset _r (Etempvar _t'3 (tptr (Tstruct __1069 noattr)))))
      (Ssequence
        (Scall None
          (Evar _widget_free (Tfunction
                               ((tptr (Tstruct __1069 noattr)) :: nil) tvoid
                               cc_default))
          ((Etempvar _q (tptr (Tstruct __1069 noattr))) :: nil))
        (Ssequence
          (Scall None
            (Evar _widget_free (Tfunction
                                 ((tptr (Tstruct __1069 noattr)) :: nil)
                                 tvoid cc_default))
            ((Etempvar _r (tptr (Tstruct __1069 noattr))) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_bad_drop_twice := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_o, (Tstruct __1071 noattr)) ::
              (__res, (Tstruct __1071 noattr)) :: nil);
  fn_temps := ((_t'1, (tptr (Tstruct __1069 noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _widget_new (Tfunction nil (tptr (Tstruct __1069 noattr))
                            cc_default)) nil)
      (Scall None
        (Evar _owned_Widget_wrap (Tfunction
                                   ((tptr (Tstruct __1071 noattr)) ::
                                    (tptr (Tstruct __1069 noattr)) :: nil)
                                   tvoid
                                   {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
        ((Eaddrof (Evar __res (Tstruct __1071 noattr))
           (tptr (Tstruct __1071 noattr))) ::
         (Etempvar _t'1 (tptr (Tstruct __1069 noattr))) :: nil)))
    (Sassign (Evar _o (Tstruct __1071 noattr))
      (Evar __res (Tstruct __1071 noattr))))
  (Ssequence
    (Scall None
      (Evar _owned_Widget_drop (Tfunction
                                 ((tptr (Tstruct __1071 noattr)) ::
                                  (tptr (Tfunction
                                          ((tptr (Tstruct __1069 noattr)) ::
                                           nil) tvoid cc_default)) :: nil)
                                 tvoid cc_default))
      ((Eaddrof (Evar _o (Tstruct __1071 noattr))
         (tptr (Tstruct __1071 noattr))) ::
       (Evar _widget_free (Tfunction ((tptr (Tstruct __1069 noattr)) :: nil)
                            tvoid cc_default)) :: nil))
    (Ssequence
      (Scall None
        (Evar _owned_Widget_drop (Tfunction
                                   ((tptr (Tstruct __1071 noattr)) ::
                                    (tptr (Tfunction
                                            ((tptr (Tstruct __1069 noattr)) ::
                                             nil) tvoid cc_default)) :: nil)
                                   tvoid cc_default))
        ((Eaddrof (Evar _o (Tstruct __1071 noattr))
           (tptr (Tstruct __1071 noattr))) ::
         (Evar _widget_free (Tfunction
                              ((tptr (Tstruct __1069 noattr)) :: nil) tvoid
                              cc_default)) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_bad_read_dead_borrow := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_o, (Tstruct __1071 noattr)) ::
              (__res, (Tstruct __1071 noattr)) :: nil);
  fn_temps := ((_b, (tptr (Tstruct __1069 noattr))) ::
               (_t'2, (tptr (Tstruct __1069 noattr))) ::
               (_t'1, (tptr (Tstruct __1069 noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _widget_new (Tfunction nil (tptr (Tstruct __1069 noattr))
                            cc_default)) nil)
      (Scall None
        (Evar _owned_Widget_wrap (Tfunction
                                   ((tptr (Tstruct __1071 noattr)) ::
                                    (tptr (Tstruct __1069 noattr)) :: nil)
                                   tvoid
                                   {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
        ((Eaddrof (Evar __res (Tstruct __1071 noattr))
           (tptr (Tstruct __1071 noattr))) ::
         (Etempvar _t'1 (tptr (Tstruct __1069 noattr))) :: nil)))
    (Sassign (Evar _o (Tstruct __1071 noattr))
      (Evar __res (Tstruct __1071 noattr))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _owned_Widget_borrow (Tfunction
                                     ((tptr (Tstruct __1071 noattr)) :: nil)
                                     (tptr (Tstruct __1069 noattr))
                                     cc_default))
        ((Eaddrof (Evar _o (Tstruct __1071 noattr))
           (tptr (Tstruct __1071 noattr))) :: nil))
      (Sset _b (Etempvar _t'2 (tptr (Tstruct __1069 noattr)))))
    (Ssequence
      (Scall None
        (Evar _owned_Widget_drop (Tfunction
                                   ((tptr (Tstruct __1071 noattr)) ::
                                    (tptr (Tfunction
                                            ((tptr (Tstruct __1069 noattr)) ::
                                             nil) tvoid cc_default)) :: nil)
                                   tvoid cc_default))
        ((Eaddrof (Evar _o (Tstruct __1071 noattr))
           (tptr (Tstruct __1071 noattr))) ::
         (Evar _widget_free (Tfunction
                              ((tptr (Tstruct __1069 noattr)) :: nil) tvoid
                              cc_default)) :: nil))
      (Sreturn (Some (Efield
                       (Ederef (Etempvar _b (tptr (Tstruct __1069 noattr)))
                         (Tstruct __1069 noattr)) _value tint))))))
|}.

Definition f_bad_dead_borrowed_wrapper := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_b, (Tstruct __1091 noattr)) ::
              (__res, (Tstruct __1091 noattr)) :: nil);
  fn_temps := ((_p, (tptr (Tstruct __1069 noattr))) ::
               (_t'2, (tptr (Tstruct __1069 noattr))) ::
               (_t'1, (tptr (Tstruct __1069 noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _widget_new (Tfunction nil (tptr (Tstruct __1069 noattr))
                          cc_default)) nil)
    (Sset _p (Etempvar _t'1 (tptr (Tstruct __1069 noattr)))))
  (Ssequence
    (Ssequence
      (Scall None
        (Evar _borrowed_Widget_from (Tfunction
                                      ((tptr (Tstruct __1091 noattr)) ::
                                       (tptr (Tstruct __1069 noattr)) :: nil)
                                      tvoid
                                      {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
        ((Eaddrof (Evar __res (Tstruct __1091 noattr))
           (tptr (Tstruct __1091 noattr))) ::
         (Etempvar _p (tptr (Tstruct __1069 noattr))) :: nil))
      (Sassign (Evar _b (Tstruct __1091 noattr))
        (Evar __res (Tstruct __1091 noattr))))
    (Ssequence
      (Scall None
        (Evar _widget_free (Tfunction ((tptr (Tstruct __1069 noattr)) :: nil)
                             tvoid cc_default))
        ((Etempvar _p (tptr (Tstruct __1069 noattr))) :: nil))
      (Ssequence
        (Scall (Some _t'2)
          (Evar _borrowed_Widget_get (Tfunction
                                       ((tptr (Tstruct __1091 noattr)) ::
                                        nil) (tptr (Tstruct __1069 noattr))
                                       cc_default))
          ((Eaddrof (Evar _b (Tstruct __1091 noattr))
             (tptr (Tstruct __1091 noattr))) :: nil))
        (Sreturn (Some (Efield
                         (Ederef
                           (Etempvar _t'2 (tptr (Tstruct __1069 noattr)))
                           (Tstruct __1069 noattr)) _value tint)))))))
|}.

Definition f_bad_free_after_wrap_and_drop := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_o, (Tstruct __1071 noattr)) ::
              (__res, (Tstruct __1071 noattr)) :: nil);
  fn_temps := ((_p, (tptr (Tstruct __1069 noattr))) ::
               (_t'1, (tptr (Tstruct __1069 noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _widget_new (Tfunction nil (tptr (Tstruct __1069 noattr))
                          cc_default)) nil)
    (Sset _p (Etempvar _t'1 (tptr (Tstruct __1069 noattr)))))
  (Ssequence
    (Ssequence
      (Scall None
        (Evar _owned_Widget_wrap (Tfunction
                                   ((tptr (Tstruct __1071 noattr)) ::
                                    (tptr (Tstruct __1069 noattr)) :: nil)
                                   tvoid
                                   {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
        ((Eaddrof (Evar __res (Tstruct __1071 noattr))
           (tptr (Tstruct __1071 noattr))) ::
         (Etempvar _p (tptr (Tstruct __1069 noattr))) :: nil))
      (Sassign (Evar _o (Tstruct __1071 noattr))
        (Evar __res (Tstruct __1071 noattr))))
    (Ssequence
      (Scall None
        (Evar _owned_Widget_drop (Tfunction
                                   ((tptr (Tstruct __1071 noattr)) ::
                                    (tptr (Tfunction
                                            ((tptr (Tstruct __1069 noattr)) ::
                                             nil) tvoid cc_default)) :: nil)
                                   tvoid cc_default))
        ((Eaddrof (Evar _o (Tstruct __1071 noattr))
           (tptr (Tstruct __1071 noattr))) ::
         (Evar _widget_free (Tfunction
                              ((tptr (Tstruct __1069 noattr)) :: nil) tvoid
                              cc_default)) :: nil))
      (Ssequence
        (Scall None
          (Evar _widget_free (Tfunction
                               ((tptr (Tstruct __1069 noattr)) :: nil) tvoid
                               cc_default))
          ((Etempvar _p (tptr (Tstruct __1069 noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_bad_free_through_borrow := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_o, (Tstruct __1071 noattr)) ::
              (__res, (Tstruct __1071 noattr)) :: nil);
  fn_temps := ((_t'2, (tptr (Tstruct __1069 noattr))) ::
               (_t'1, (tptr (Tstruct __1069 noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _widget_new (Tfunction nil (tptr (Tstruct __1069 noattr))
                            cc_default)) nil)
      (Scall None
        (Evar _owned_Widget_wrap (Tfunction
                                   ((tptr (Tstruct __1071 noattr)) ::
                                    (tptr (Tstruct __1069 noattr)) :: nil)
                                   tvoid
                                   {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
        ((Eaddrof (Evar __res (Tstruct __1071 noattr))
           (tptr (Tstruct __1071 noattr))) ::
         (Etempvar _t'1 (tptr (Tstruct __1069 noattr))) :: nil)))
    (Sassign (Evar _o (Tstruct __1071 noattr))
      (Evar __res (Tstruct __1071 noattr))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _owned_Widget_borrow (Tfunction
                                     ((tptr (Tstruct __1071 noattr)) :: nil)
                                     (tptr (Tstruct __1069 noattr))
                                     cc_default))
        ((Eaddrof (Evar _o (Tstruct __1071 noattr))
           (tptr (Tstruct __1071 noattr))) :: nil))
      (Scall None
        (Evar _widget_free (Tfunction ((tptr (Tstruct __1069 noattr)) :: nil)
                             tvoid cc_default))
        ((Etempvar _t'2 (tptr (Tstruct __1069 noattr))) :: nil)))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_bad_drop_in_loop := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_o, (Tstruct __1071 noattr)) ::
              (__res, (Tstruct __1071 noattr)) :: nil);
  fn_temps := ((_b, (tptr (Tstruct __1069 noattr))) :: (_sum, tint) ::
               (_i, tint) :: (_t'2, (tptr (Tstruct __1069 noattr))) ::
               (_t'1, (tptr (Tstruct __1069 noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _widget_new (Tfunction nil (tptr (Tstruct __1069 noattr))
                            cc_default)) nil)
      (Scall None
        (Evar _owned_Widget_wrap (Tfunction
                                   ((tptr (Tstruct __1071 noattr)) ::
                                    (tptr (Tstruct __1069 noattr)) :: nil)
                                   tvoid
                                   {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
        ((Eaddrof (Evar __res (Tstruct __1071 noattr))
           (tptr (Tstruct __1071 noattr))) ::
         (Etempvar _t'1 (tptr (Tstruct __1069 noattr))) :: nil)))
    (Sassign (Evar _o (Tstruct __1071 noattr))
      (Evar __res (Tstruct __1071 noattr))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _owned_Widget_borrow (Tfunction
                                     ((tptr (Tstruct __1071 noattr)) :: nil)
                                     (tptr (Tstruct __1069 noattr))
                                     cc_default))
        ((Eaddrof (Evar _o (Tstruct __1071 noattr))
           (tptr (Tstruct __1071 noattr))) :: nil))
      (Sset _b (Etempvar _t'2 (tptr (Tstruct __1069 noattr)))))
    (Ssequence
      (Sset _sum (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Ssequence
          (Sset _i (Econst_int (Int.repr 0) tint))
          (Sloop
            (Ssequence
              (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                             (Econst_int (Int.repr 3) tint) tint)
                Sskip
                Sbreak)
              (Ssequence
                (Sset _sum
                  (Ebinop Oadd (Etempvar _sum tint)
                    (Efield
                      (Ederef (Etempvar _b (tptr (Tstruct __1069 noattr)))
                        (Tstruct __1069 noattr)) _value tint) tint))
                (Scall None
                  (Evar _owned_Widget_drop (Tfunction
                                             ((tptr (Tstruct __1071 noattr)) ::
                                              (tptr (Tfunction
                                                      ((tptr (Tstruct __1069 noattr)) ::
                                                       nil) tvoid cc_default)) ::
                                              nil) tvoid cc_default))
                  ((Eaddrof (Evar _o (Tstruct __1071 noattr))
                     (tptr (Tstruct __1071 noattr))) ::
                   (Evar _widget_free (Tfunction
                                        ((tptr (Tstruct __1069 noattr)) ::
                                         nil) tvoid cc_default)) :: nil))))
            (Sset _i
              (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
                tint))))
        (Sreturn (Some (Etempvar _sum tint)))))))
|}.

Definition f_widget_make := {|
  fn_return := (tptr (Tstruct __1069 noattr));
  fn_callconv := cc_default;
  fn_params := ((_value, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_w, (tptr (Tstruct __1069 noattr))) ::
               (_t'1, (tptr (Tstruct __1069 noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _widget_new (Tfunction nil (tptr (Tstruct __1069 noattr))
                          cc_default)) nil)
    (Sset _w (Etempvar _t'1 (tptr (Tstruct __1069 noattr)))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _w (tptr (Tstruct __1069 noattr)))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
      (Sreturn (Some (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))))
      Sskip)
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _w (tptr (Tstruct __1069 noattr)))
            (Tstruct __1069 noattr)) _value tint) (Etempvar _value tint))
      (Sreturn (Some (Etempvar _w (tptr (Tstruct __1069 noattr))))))))
|}.

Definition f_widget_sum := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_a, (tptr (Tstruct __1069 noattr))) ::
                (_b, (tptr (Tstruct __1069 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sreturn (Some (Ebinop Oadd
                 (Efield
                   (Ederef (Etempvar _a (tptr (Tstruct __1069 noattr)))
                     (Tstruct __1069 noattr)) _value tint)
                 (Efield
                   (Ederef (Etempvar _b (tptr (Tstruct __1069 noattr)))
                     (Tstruct __1069 noattr)) _value tint) tint)))
|}.

Definition f_widget_same := {|
  fn_return := (tptr (Tstruct __1069 noattr));
  fn_callconv := cc_default;
  fn_params := ((_w, (tptr (Tstruct __1069 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sreturn (Some (Etempvar _w (tptr (Tstruct __1069 noattr)))))
|}.

Definition f_widget_bump := {|
  fn_return := (tptr (Tstruct __1069 noattr));
  fn_callconv := cc_default;
  fn_params := ((_w, (tptr (Tstruct __1069 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign
    (Efield
      (Ederef (Etempvar _w (tptr (Tstruct __1069 noattr)))
        (Tstruct __1069 noattr)) _value tint)
    (Ebinop Oadd
      (Efield
        (Ederef (Etempvar _w (tptr (Tstruct __1069 noattr)))
          (Tstruct __1069 noattr)) _value tint)
      (Econst_int (Int.repr 1) tint) tint))
  (Sreturn (Some (Etempvar _w (tptr (Tstruct __1069 noattr))))))
|}.

Definition f_widget_consume := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_w, (tptr (Tstruct __1069 noattr))) :: nil);
  fn_vars := ((_o, (Tstruct __1071 noattr)) ::
              (__res, (Tstruct __1071 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt
                 (Efield
                   (Ederef (Etempvar _w (tptr (Tstruct __1069 noattr)))
                     (Tstruct __1069 noattr)) _value tint)
                 (Econst_int (Int.repr 10) tint) tint)
    (Ssequence
      (Scall None
        (Evar _widget_free (Tfunction ((tptr (Tstruct __1069 noattr)) :: nil)
                             tvoid cc_default))
        ((Etempvar _w (tptr (Tstruct __1069 noattr))) :: nil))
      (Sreturn None))
    Sskip)
  (Ssequence
    (Ssequence
      (Scall None
        (Evar _owned_Widget_wrap (Tfunction
                                   ((tptr (Tstruct __1071 noattr)) ::
                                    (tptr (Tstruct __1069 noattr)) :: nil)
                                   tvoid
                                   {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
        ((Eaddrof (Evar __res (Tstruct __1071 noattr))
           (tptr (Tstruct __1071 noattr))) ::
         (Etempvar _w (tptr (Tstruct __1069 noattr))) :: nil))
      (Sassign (Evar _o (Tstruct __1071 noattr))
        (Evar __res (Tstruct __1071 noattr))))
    (Scall None
      (Evar _owned_Widget_drop (Tfunction
                                 ((tptr (Tstruct __1071 noattr)) ::
                                  (tptr (Tfunction
                                          ((tptr (Tstruct __1069 noattr)) ::
                                           nil) tvoid cc_default)) :: nil)
                                 tvoid cc_default))
      ((Eaddrof (Evar _o (Tstruct __1071 noattr))
         (tptr (Tstruct __1071 noattr))) ::
       (Evar _widget_free (Tfunction ((tptr (Tstruct __1069 noattr)) :: nil)
                            tvoid cc_default)) :: nil))))
|}.

Definition f_widget_countdown := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_w, (tptr (Tstruct __1069 noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ole (Etempvar _n tint) (Econst_int (Int.repr 0) tint)
                 tint)
    (Sreturn (Some (Efield
                     (Ederef (Etempvar _w (tptr (Tstruct __1069 noattr)))
                       (Tstruct __1069 noattr)) _value tint)))
    Sskip)
  (Ssequence
    (Scall (Some _t'1)
      (Evar _widget_countdown (Tfunction
                                ((tptr (Tstruct __1069 noattr)) :: tint ::
                                 nil) tint cc_default))
      ((Etempvar _w (tptr (Tstruct __1069 noattr))) ::
       (Ebinop Osub (Etempvar _n tint) (Econst_int (Int.repr 1) tint) tint) ::
       nil))
    (Sreturn (Some (Etempvar _t'1 tint)))))
|}.

Definition f_widget_replace := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_old, (tptr (Tstruct __1069 noattr))) ::
                (_new, (tptr (Tstruct __1069 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _widget_free (Tfunction ((tptr (Tstruct __1069 noattr)) :: nil)
                         tvoid cc_default))
    ((Etempvar _old (tptr (Tstruct __1069 noattr))) :: nil))
  (Sreturn (Some (Efield
                   (Ederef (Etempvar _new (tptr (Tstruct __1069 noattr)))
                     (Tstruct __1069 noattr)) _value tint))))
|}.

Definition f_widget_peek := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_w, (tptr (Tstruct __1069 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_v, tint) :: nil);
  fn_body :=
(Ssequence
  (Sset _v
    (Efield
      (Ederef (Etempvar _w (tptr (Tstruct __1069 noattr)))
        (Tstruct __1069 noattr)) _value tint))
  (Ssequence
    (Scall None
      (Evar _widget_free (Tfunction ((tptr (Tstruct __1069 noattr)) :: nil)
                           tvoid cc_default))
      ((Etempvar _w (tptr (Tstruct __1069 noattr))) :: nil))
    (Sreturn (Some (Etempvar _v tint)))))
|}.

Definition f_widget_stale := {|
  fn_return := (tptr (Tstruct __1069 noattr));
  fn_callconv := cc_default;
  fn_params := ((_w, (tptr (Tstruct __1069 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _widget_free (Tfunction ((tptr (Tstruct __1069 noattr)) :: nil)
                         tvoid cc_default))
    ((Etempvar _w (tptr (Tstruct __1069 noattr))) :: nil))
  (Sreturn (Some (Etempvar _w (tptr (Tstruct __1069 noattr))))))
|}.

Definition f_ok_functions := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_sum, tint) :: (_i, tint) ::
               (_p, (tptr (Tstruct __1069 noattr))) ::
               (_q, (tptr (Tstruct __1069 noattr))) ::
               (_r, (tptr (Tstruct __1069 noattr))) :: (_t'5, tint) ::
               (_t'4, (tptr (Tstruct __1069 noattr))) ::
               (_t'3, (tptr (Tstruct __1069 noattr))) :: (_t'2, tint) ::
               (_t'1, (tptr (Tstruct __1069 noattr))) :: nil);
  fn_body :=
(Ssequence
  (Sset _sum (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Ssequence
      (Sset _i (Econst_int (Int.repr 0) tint))
      (Sloop
        (Ssequence
          (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                         (Econst_int (Int.repr 3) tint) tint)
            Sskip
            Sbreak)
          (Ssequence
            (Ssequence
              (Scall (Some _t'1)
                (Evar _widget_make (Tfunction (tint :: nil)
                                     (tptr (Tstruct __1069 noattr))
                                     cc_default))
                ((Etempvar _i tint) :: nil))
              (Sset _p (Etempvar _t'1 (tptr (Tstruct __1069 noattr)))))
            (Ssequence
              (Sifthenelse (Ebinop Oeq
                             (Etempvar _p (tptr (Tstruct __1069 noattr)))
                             (Ecast (Econst_int (Int.repr 0) tint)
                               (tptr tvoid)) tint)
                (Sreturn (Some (Econst_int (Int.repr 1) tint)))
                Sskip)
              (Ssequence
                (Ssequence
                  (Scall (Some _t'2)
                    (Evar _widget_sum (Tfunction
                                        ((tptr (Tstruct __1069 noattr)) ::
                                         (tptr (Tstruct __1069 noattr)) ::
                                         nil) tint cc_default))
                    ((Etempvar _p (tptr (Tstruct __1069 noattr))) ::
                     (Etempvar _p (tptr (Tstruct __1069 noattr))) :: nil))
                  (Sset _sum
                    (Ebinop Oadd (Etempvar _sum tint) (Etempvar _t'2 tint)
                      tint)))
                (Ssequence
                  (Ssequence
                    (Scall (Some _t'3)
                      (Evar _widget_bump (Tfunction
                                           ((tptr (Tstruct __1069 noattr)) ::
                                            nil)
                                           (tptr (Tstruct __1069 noattr))
                                           cc_default))
                      ((Etempvar _p (tptr (Tstruct __1069 noattr))) :: nil))
                    (Sset _q (Etempvar _t'3 (tptr (Tstruct __1069 noattr)))))
                  (Ssequence
                    (Ssequence
                      (Scall (Some _t'4)
                        (Evar _widget_same (Tfunction
                                             ((tptr (Tstruct __1069 noattr)) ::
                                              nil)
                                             (tptr (Tstruct __1069 noattr))
                                             cc_default))
                        ((Etempvar _q (tptr (Tstruct __1069 noattr))) :: nil))
                      (Sset _r
                        (Etempvar _t'4 (tptr (Tstruct __1069 noattr)))))
                    (Ssequence
                      (Ssequence
                        (Scall (Some _t'5)
                          (Evar _widget_countdown (Tfunction
                                                    ((tptr (Tstruct __1069 noattr)) ::
                                                     tint :: nil) tint
                                                    cc_default))
                          ((Etempvar _r (tptr (Tstruct __1069 noattr))) ::
                           (Econst_int (Int.repr 3) tint) :: nil))
                        (Sset _sum
                          (Ebinop Oadd (Etempvar _sum tint)
                            (Etempvar _t'5 tint) tint)))
                      (Scall None
                        (Evar _widget_consume (Tfunction
                                                ((tptr (Tstruct __1069 noattr)) ::
                                                 nil) tvoid cc_default))
                        ((Etempvar _q (tptr (Tstruct __1069 noattr))) :: nil)))))))))
        (Sset _i
          (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
            tint))))
    (Sreturn (Some (Etempvar _sum tint)))))
|}.

Definition f_ok_replace := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr (Tstruct __1069 noattr))) ::
               (_q, (tptr (Tstruct __1069 noattr))) :: (_v, tint) ::
               (_t'4, tint) :: (_t'3, tint) ::
               (_t'2, (tptr (Tstruct __1069 noattr))) ::
               (_t'1, (tptr (Tstruct __1069 noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _widget_make (Tfunction (tint :: nil)
                           (tptr (Tstruct __1069 noattr)) cc_default))
      ((Econst_int (Int.repr 1) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr (Tstruct __1069 noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _widget_make (Tfunction (tint :: nil)
                             (tptr (Tstruct __1069 noattr)) cc_default))
        ((Econst_int (Int.repr 2) tint) :: nil))
      (Sset _q (Etempvar _t'2 (tptr (Tstruct __1069 noattr)))))
    (Ssequence
      (Ssequence
        (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr (Tstruct __1069 noattr)))
                       (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                       tint)
          (Sset _t'3 (Econst_int (Int.repr 1) tint))
          (Sset _t'3
            (Ecast
              (Ebinop Oeq (Etempvar _q (tptr (Tstruct __1069 noattr)))
                (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
              tbool)))
        (Sifthenelse (Etempvar _t'3 tint)
          (Sreturn (Some (Econst_int (Int.repr 1) tint)))
          Sskip))
      (Ssequence
        (Ssequence
          (Scall (Some _t'4)
            (Evar _widget_replace (Tfunction
                                    ((tptr (Tstruct __1069 noattr)) ::
                                     (tptr (Tstruct __1069 noattr)) :: nil)
                                    tint cc_default))
            ((Etempvar _p (tptr (Tstruct __1069 noattr))) ::
             (Etempvar _q (tptr (Tstruct __1069 noattr))) :: nil))
          (Sset _v (Etempvar _t'4 tint)))
        (Ssequence
          (Scall None
            (Evar _widget_free (Tfunction
                                 ((tptr (Tstruct __1069 noattr)) :: nil)
                                 tvoid cc_default))
            ((Etempvar _q (tptr (Tstruct __1069 noattr))) :: nil))
          (Sreturn (Some (Etempvar _v tint))))))))
|}.

Definition f_bad_use_after_consume := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr (Tstruct __1069 noattr))) ::
               (_t'1, (tptr (Tstruct __1069 noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _widget_make (Tfunction (tint :: nil)
                           (tptr (Tstruct __1069 noattr)) cc_default))
      ((Econst_int (Int.repr 1) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr (Tstruct __1069 noattr)))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr (Tstruct __1069 noattr)))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _widget_consume (Tfunction
                                ((tptr (Tstruct __1069 noattr)) :: nil) tvoid
                                cc_default))
        ((Etempvar _p (tptr (Tstruct __1069 noattr))) :: nil))
      (Sreturn (Some (Efield
                       (Ederef (Etempvar _p (tptr (Tstruct __1069 noattr)))
                         (Tstruct __1069 noattr)) _value tint))))))
|}.

Definition f_bad_dead_borrow_from_function := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr (Tstruct __1069 noattr))) ::
               (_r, (tptr (Tstruct __1069 noattr))) ::
               (_t'2, (tptr (Tstruct __1069 noattr))) ::
               (_t'1, (tptr (Tstruct __1069 noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _widget_make (Tfunction (tint :: nil)
                           (tptr (Tstruct __1069 noattr)) cc_default))
      ((Econst_int (Int.repr 1) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr (Tstruct __1069 noattr)))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr (Tstruct __1069 noattr)))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _widget_same (Tfunction
                               ((tptr (Tstruct __1069 noattr)) :: nil)
                               (tptr (Tstruct __1069 noattr)) cc_default))
          ((Etempvar _p (tptr (Tstruct __1069 noattr))) :: nil))
        (Sset _r (Etempvar _t'2 (tptr (Tstruct __1069 noattr)))))
      (Ssequence
        (Scall None
          (Evar _widget_free (Tfunction
                               ((tptr (Tstruct __1069 noattr)) :: nil) tvoid
                               cc_default))
          ((Etempvar _p (tptr (Tstruct __1069 noattr))) :: nil))
        (Sreturn (Some (Efield
                         (Ederef (Etempvar _r (tptr (Tstruct __1069 noattr)))
                           (Tstruct __1069 noattr)) _value tint)))))))
|}.

Definition f_bad_give_and_lend := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr (Tstruct __1069 noattr))) :: (_t'2, tint) ::
               (_t'1, (tptr (Tstruct __1069 noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _widget_make (Tfunction (tint :: nil)
                           (tptr (Tstruct __1069 noattr)) cc_default))
      ((Econst_int (Int.repr 1) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr (Tstruct __1069 noattr)))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr (Tstruct __1069 noattr)))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Scall (Some _t'2)
        (Evar _widget_replace (Tfunction
                                ((tptr (Tstruct __1069 noattr)) ::
                                 (tptr (Tstruct __1069 noattr)) :: nil) tint
                                cc_default))
        ((Etempvar _p (tptr (Tstruct __1069 noattr))) ::
         (Etempvar _p (tptr (Tstruct __1069 noattr))) :: nil))
      (Sreturn (Some (Etempvar _t'2 tint))))))
|}.

Definition f_bad_claim_peek := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr (Tstruct __1069 noattr))) :: (_v, tint) ::
               (_t'2, tint) :: (_t'1, (tptr (Tstruct __1069 noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _widget_make (Tfunction (tint :: nil)
                           (tptr (Tstruct __1069 noattr)) cc_default))
      ((Econst_int (Int.repr 1) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr (Tstruct __1069 noattr)))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr (Tstruct __1069 noattr)))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _widget_peek (Tfunction
                               ((tptr (Tstruct __1069 noattr)) :: nil) tint
                               cc_default))
          ((Etempvar _p (tptr (Tstruct __1069 noattr))) :: nil))
        (Sset _v (Etempvar _t'2 tint)))
      (Ssequence
        (Scall None
          (Evar _widget_free (Tfunction
                               ((tptr (Tstruct __1069 noattr)) :: nil) tvoid
                               cc_default))
          ((Etempvar _p (tptr (Tstruct __1069 noattr))) :: nil))
        (Sreturn (Some (Etempvar _v tint)))))))
|}.

Definition f_bad_claim_stale := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr (Tstruct __1069 noattr))) ::
               (_t'2, (tptr (Tstruct __1069 noattr))) ::
               (_t'1, (tptr (Tstruct __1069 noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _widget_make (Tfunction (tint :: nil)
                           (tptr (Tstruct __1069 noattr)) cc_default))
      ((Econst_int (Int.repr 1) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr (Tstruct __1069 noattr)))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr (Tstruct __1069 noattr)))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _widget_stale (Tfunction
                                ((tptr (Tstruct __1069 noattr)) :: nil)
                                (tptr (Tstruct __1069 noattr)) cc_default))
          ((Etempvar _p (tptr (Tstruct __1069 noattr))) :: nil))
        (Sset _p (Etempvar _t'2 (tptr (Tstruct __1069 noattr)))))
      (Ssequence
        (Scall None
          (Evar _widget_free (Tfunction
                               ((tptr (Tstruct __1069 noattr)) :: nil) tvoid
                               cc_default))
          ((Etempvar _p (tptr (Tstruct __1069 noattr))) :: nil))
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
 Composite __1069 Struct (Member_plain _value tint :: nil) noattr ::
 Composite __1071 Struct
   (Member_plain _ptr (tptr (Tstruct __1069 noattr)) :: nil)
   noattr ::
 Composite __1091 Struct
   (Member_plain _ptr (tptr (Tstruct __1069 noattr)) :: nil)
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
     cc_default)) :: (___stringlit_16, Gvar v___stringlit_16) ::
 (___stringlit_6, Gvar v___stringlit_6) ::
 (___stringlit_5, Gvar v___stringlit_5) ::
 (___stringlit_12, Gvar v___stringlit_12) ::
 (___stringlit_9, Gvar v___stringlit_9) ::
 (___stringlit_15, Gvar v___stringlit_15) ::
 (___stringlit_8, Gvar v___stringlit_8) ::
 (___stringlit_4, Gvar v___stringlit_4) ::
 (___stringlit_17, Gvar v___stringlit_17) ::
 (___stringlit_14, Gvar v___stringlit_14) ::
 (___stringlit_11, Gvar v___stringlit_11) ::
 (___stringlit_1, Gvar v___stringlit_1) ::
 (___stringlit_10, Gvar v___stringlit_10) ::
 (___stringlit_3, Gvar v___stringlit_3) ::
 (___stringlit_18, Gvar v___stringlit_18) ::
 (___stringlit_2, Gvar v___stringlit_2) ::
 (___stringlit_13, Gvar v___stringlit_13) ::
 (___stringlit_7, Gvar v___stringlit_7) ::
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
 (_abort,
   Gfun(External (EF_external "abort" (mksignature nil AST.Xvoid cc_default))
     nil tvoid cc_default)) :: (_stderr, Gvar v_stderr) ::
 (_fflush,
   Gfun(External (EF_external "fflush"
                   (mksignature (AST.Xptr :: nil) AST.Xint cc_default))
     ((tptr (Tstruct __IO_FILE noattr)) :: nil) tint cc_default)) ::
 (_fprintf,
   Gfun(External (EF_external "fprintf"
                   (mksignature (AST.Xptr :: AST.Xptr :: nil) AST.Xint
                     {|cc_vararg:=(Some 2); cc_unproto:=false; cc_structret:=false|}))
     ((tptr (Tstruct __IO_FILE noattr)) :: (tptr tschar) :: nil) tint
     {|cc_vararg:=(Some 2); cc_unproto:=false; cc_structret:=false|})) ::
 (_contract_default_handler, Gfun(Internal f_contract_default_handler)) ::
 (_canon_contract_handler, Gvar v_canon_contract_handler) ::
 (_contract_fail_, Gfun(Internal f_contract_fail_)) ::
 (_mem_alloc, Gfun(Internal f_mem_alloc)) ::
 (_mem_free, Gfun(Internal f_mem_free)) ::
 (_owned_Widget_wrap, Gfun(Internal f_owned_Widget_wrap)) ::
 (___func__, Gvar v___func__) ::
 (_owned_Widget_unwrap, Gfun(Internal f_owned_Widget_unwrap)) ::
 (___func____1, Gvar v___func____1) ::
 (_owned_Widget_borrow, Gfun(Internal f_owned_Widget_borrow)) ::
 (___func____2, Gvar v___func____2) ::
 (_owned_Widget_drop, Gfun(Internal f_owned_Widget_drop)) ::
 (_borrowed_Widget_from, Gfun(Internal f_borrowed_Widget_from)) ::
 (___func____3, Gvar v___func____3) ::
 (_borrowed_Widget_get, Gfun(Internal f_borrowed_Widget_get)) ::
 (_widget_new, Gfun(Internal f_widget_new)) ::
 (_widget_free, Gfun(Internal f_widget_free)) ::
 (_ok_wrap_borrow_drop, Gfun(Internal f_ok_wrap_borrow_drop)) ::
 (_ok_wrap_unwrap_free, Gfun(Internal f_ok_wrap_unwrap_free)) ::
 (_ok_borrowed_wrapper, Gfun(Internal f_ok_borrowed_wrapper)) ::
 (_ok_write_in_loop, Gfun(Internal f_ok_write_in_loop)) ::
 (_ok_wrap_and_drop_in_loop, Gfun(Internal f_ok_wrap_and_drop_in_loop)) ::
 (_bad_write_after_wrap, Gfun(Internal f_bad_write_after_wrap)) ::
 (_bad_unwrap_twice, Gfun(Internal f_bad_unwrap_twice)) ::
 (_bad_drop_twice, Gfun(Internal f_bad_drop_twice)) ::
 (_bad_read_dead_borrow, Gfun(Internal f_bad_read_dead_borrow)) ::
 (_bad_dead_borrowed_wrapper, Gfun(Internal f_bad_dead_borrowed_wrapper)) ::
 (_bad_free_after_wrap_and_drop, Gfun(Internal f_bad_free_after_wrap_and_drop)) ::
 (_bad_free_through_borrow, Gfun(Internal f_bad_free_through_borrow)) ::
 (_bad_drop_in_loop, Gfun(Internal f_bad_drop_in_loop)) ::
 (_widget_make, Gfun(Internal f_widget_make)) ::
 (_widget_sum, Gfun(Internal f_widget_sum)) ::
 (_widget_same, Gfun(Internal f_widget_same)) ::
 (_widget_bump, Gfun(Internal f_widget_bump)) ::
 (_widget_consume, Gfun(Internal f_widget_consume)) ::
 (_widget_countdown, Gfun(Internal f_widget_countdown)) ::
 (_widget_replace, Gfun(Internal f_widget_replace)) ::
 (_widget_peek, Gfun(Internal f_widget_peek)) ::
 (_widget_stale, Gfun(Internal f_widget_stale)) ::
 (_ok_functions, Gfun(Internal f_ok_functions)) ::
 (_ok_replace, Gfun(Internal f_ok_replace)) ::
 (_bad_use_after_consume, Gfun(Internal f_bad_use_after_consume)) ::
 (_bad_dead_borrow_from_function, Gfun(Internal f_bad_dead_borrow_from_function)) ::
 (_bad_give_and_lend, Gfun(Internal f_bad_give_and_lend)) ::
 (_bad_claim_peek, Gfun(Internal f_bad_claim_peek)) ::
 (_bad_claim_stale, Gfun(Internal f_bad_claim_stale)) ::
 (_main, Gfun(Internal f_main)) :: nil).

Definition public_idents : list ident :=
(_main :: _bad_claim_stale :: _bad_claim_peek :: _bad_give_and_lend ::
 _bad_dead_borrow_from_function :: _bad_use_after_consume :: _ok_replace ::
 _ok_functions :: _bad_drop_in_loop :: _bad_free_through_borrow ::
 _bad_free_after_wrap_and_drop :: _bad_dead_borrowed_wrapper ::
 _bad_read_dead_borrow :: _bad_drop_twice :: _bad_unwrap_twice ::
 _bad_write_after_wrap :: _ok_wrap_and_drop_in_loop :: _ok_write_in_loop ::
 _ok_borrowed_wrapper :: _ok_wrap_unwrap_free :: _ok_wrap_borrow_drop ::
 _canon_contract_handler :: _fprintf :: _fflush :: _stderr :: _abort ::
 _free :: _malloc :: ___builtin_debug :: ___builtin_write32_reversed ::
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


