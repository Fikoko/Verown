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
  Definition source_file := "str.c".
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
Definition ___compound : ident := $"__compound".
Definition ___compound__1 : ident := $"__compound__1".
Definition ___func__ : ident := $"__func__".
Definition ___func____1 : ident := $"__func____1".
Definition ___func____2 : ident := $"__func____2".
Definition ___func____3 : ident := $"__func____3".
Definition ___func____4 : ident := $"__func____4".
Definition ___func____5 : ident := $"__func____5".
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
Definition ___stringlit_19 : ident := $"__stringlit_19".
Definition ___stringlit_2 : ident := $"__stringlit_2".
Definition ___stringlit_20 : ident := $"__stringlit_20".
Definition ___stringlit_21 : ident := $"__stringlit_21".
Definition ___stringlit_22 : ident := $"__stringlit_22".
Definition ___stringlit_23 : ident := $"__stringlit_23".
Definition ___stringlit_24 : ident := $"__stringlit_24".
Definition ___stringlit_25 : ident := $"__stringlit_25".
Definition ___stringlit_26 : ident := $"__stringlit_26".
Definition ___stringlit_27 : ident := $"__stringlit_27".
Definition ___stringlit_28 : ident := $"__stringlit_28".
Definition ___stringlit_29 : ident := $"__stringlit_29".
Definition ___stringlit_3 : ident := $"__stringlit_3".
Definition ___stringlit_30 : ident := $"__stringlit_30".
Definition ___stringlit_31 : ident := $"__stringlit_31".
Definition ___stringlit_4 : ident := $"__stringlit_4".
Definition ___stringlit_5 : ident := $"__stringlit_5".
Definition ___stringlit_6 : ident := $"__stringlit_6".
Definition ___stringlit_7 : ident := $"__stringlit_7".
Definition ___stringlit_8 : ident := $"__stringlit_8".
Definition ___stringlit_9 : ident := $"__stringlit_9".
Definition __res : ident := $"_res".
Definition __res__1 : ident := $"_res__1".
Definition __res__2 : ident := $"_res__2".
Definition __res__3 : ident := $"_res__3".
Definition __res__4 : ident := $"_res__4".
Definition __res__5 : ident := $"_res__5".
Definition _a : ident := $"a".
Definition _abort : ident := $"abort".
Definition _b : ident := $"b".
Definition _bad_count_after_free : ident := $"bad_count_after_free".
Definition _bad_forgotten : ident := $"bad_forgotten".
Definition _bad_free_twice : ident := $"bad_free_twice".
Definition _bad_unwrap_twice : ident := $"bad_unwrap_twice".
Definition _buffer : ident := $"buffer".
Definition _c : ident := $"c".
Definition _canon_contract_handler : ident := $"canon_contract_handler".
Definition _contract_fail_ : ident := $"contract_fail_".
Definition _copy : ident := $"copy".
Definition _count : ident := $"count".
Definition _cstr_alloc_concat : ident := $"cstr_alloc_concat".
Definition _cstr_alloc_copy : ident := $"cstr_alloc_copy".
Definition _cstr_alloc_join : ident := $"cstr_alloc_join".
Definition _cstr_compare : ident := $"cstr_compare".
Definition _cstr_equal : ident := $"cstr_equal".
Definition _cstr_free : ident := $"cstr_free".
Definition _cstr_join : ident := $"cstr_join".
Definition _cstr_len : ident := $"cstr_len".
Definition _dest : ident := $"dest".
Definition _dest_size : ident := $"dest_size".
Definition _discard : ident := $"discard".
Definition _expr : ident := $"expr".
Definition _file : ident := $"file".
Definition _free : ident := $"free".
Definition _func : ident := $"func".
Definition _greeting : ident := $"greeting".
Definition _has_value : ident := $"has_value".
Definition _i : ident := $"i".
Definition _len : ident := $"len".
Definition _len_a : ident := $"len_a".
Definition _len_b : ident := $"len_b".
Definition _line : ident := $"line".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _mem_alloc : ident := $"mem_alloc".
Definition _mem_copy : ident := $"mem_copy".
Definition _mem_free : ident := $"mem_free".
Definition _mem_regions_overlap : ident := $"mem_regions_overlap".
Definition _memcpy : ident := $"memcpy".
Definition _msg : ident := $"msg".
Definition _n : ident := $"n".
Definition _name : ident := $"name".
Definition _needed : ident := $"needed".
Definition _o : ident := $"o".
Definition _ok_copies_in_loop : ident := $"ok_copies_in_loop".
Definition _ok_greeting : ident := $"ok_greeting".
Definition _ok_join : ident := $"ok_join".
Definition _option_charp_is_none : ident := $"option_charp_is_none".
Definition _option_charp_is_some : ident := $"option_charp_is_some".
Definition _option_charp_none : ident := $"option_charp_none".
Definition _option_charp_s : ident := $"option_charp_s".
Definition _option_charp_some : ident := $"option_charp_some".
Definition _option_charp_unwrap : ident := $"option_charp_unwrap".
Definition _pa : ident := $"pa".
Definition _part_len : ident := $"part_len".
Definition _parts : ident := $"parts".
Definition _pb : ident := $"pb".
Definition _pos : ident := $"pos".
Definition _printf : ident := $"printf".
Definition _ptr : ident := $"ptr".
Definition _puts : ident := $"puts".
Definition _r : ident := $"r".
Definition _result : ident := $"result".
Definition _s : ident := $"s".
Definition _sep : ident := $"sep".
Definition _sep_len : ident := $"sep_len".
Definition _size : ident := $"size".
Definition _sp : ident := $"sp".
Definition _src : ident := $"src".
Definition _total_len : ident := $"total_len".
Definition _ua : ident := $"ua".
Definition _ub : ident := $"ub".
Definition _v : ident := $"v".
Definition _value : ident := $"value".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.
Definition _t'4 : ident := 131%positive.
Definition _t'5 : ident := 132%positive.
Definition _t'6 : ident := 133%positive.

Definition v___stringlit_19 := {|
  gvar_info := (tarray tschar 14);
  gvar_init := (Init_int8 (Int.repr 112) :: Init_int8 (Int.repr 97) ::
                Init_int8 (Int.repr 114) :: Init_int8 (Int.repr 116) ::
                Init_int8 (Int.repr 115) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 33) :: Init_int8 (Int.repr 61) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 78) ::
                Init_int8 (Int.repr 85) :: Init_int8 (Int.repr 76) ::
                Init_int8 (Int.repr 76) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_7 := {|
  gvar_info := (tarray tschar 24);
  gvar_init := (Init_int8 (Int.repr 99) :: Init_int8 (Int.repr 115) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 114) ::
                Init_int8 (Int.repr 95) :: Init_int8 (Int.repr 99) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 109) ::
                Init_int8 (Int.repr 112) :: Init_int8 (Int.repr 97) ::
                Init_int8 (Int.repr 114) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 58) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 97) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 105) :: Init_int8 (Int.repr 115) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 78) ::
                Init_int8 (Int.repr 85) :: Init_int8 (Int.repr 76) ::
                Init_int8 (Int.repr 76) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_1 := {|
  gvar_info := (tarray tschar 43);
  gvar_init := (Init_int8 (Int.repr 109) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 109) :: Init_int8 (Int.repr 95) ::
                Init_int8 (Int.repr 99) :: Init_int8 (Int.repr 111) ::
                Init_int8 (Int.repr 112) :: Init_int8 (Int.repr 121) ::
                Init_int8 (Int.repr 58) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 114) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 103) :: Init_int8 (Int.repr 105) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 110) ::
                Init_int8 (Int.repr 115) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 118) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 114) ::
                Init_int8 (Int.repr 108) :: Init_int8 (Int.repr 97) ::
                Init_int8 (Int.repr 112) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 226) :: Init_int8 (Int.repr 128) ::
                Init_int8 (Int.repr 148) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 117) :: Init_int8 (Int.repr 115) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 109) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 109) :: Init_int8 (Int.repr 95) ::
                Init_int8 (Int.repr 109) :: Init_int8 (Int.repr 111) ::
                Init_int8 (Int.repr 118) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_24 := {|
  gvar_info := (tarray tschar 4);
  gvar_init := (Init_int8 (Int.repr 37) :: Init_int8 (Int.repr 100) ::
                Init_int8 (Int.repr 10) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_31 := {|
  gvar_info := (tarray tschar 2);
  gvar_init := (Init_int8 (Int.repr 120) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_5 := {|
  gvar_info := (tarray tschar 14);
  gvar_init := (Init_int8 (Int.repr 40) :: Init_int8 (Int.repr 111) ::
                Init_int8 (Int.repr 41) :: Init_int8 (Int.repr 46) ::
                Init_int8 (Int.repr 104) :: Init_int8 (Int.repr 97) ::
                Init_int8 (Int.repr 115) :: Init_int8 (Int.repr 95) ::
                Init_int8 (Int.repr 118) :: Init_int8 (Int.repr 97) ::
                Init_int8 (Int.repr 108) :: Init_int8 (Int.repr 117) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_17 := {|
  gvar_info := (tarray tschar 15);
  gvar_init := (Init_int8 (Int.repr 100) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 115) :: Init_int8 (Int.repr 116) ::
                Init_int8 (Int.repr 95) :: Init_int8 (Int.repr 115) ::
                Init_int8 (Int.repr 105) :: Init_int8 (Int.repr 122) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 62) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 48) :: Init_int8 (Int.repr 117) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_13 := {|
  gvar_info := (tarray tschar 24);
  gvar_init := (Init_int8 (Int.repr 99) :: Init_int8 (Int.repr 115) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 114) ::
                Init_int8 (Int.repr 95) :: Init_int8 (Int.repr 106) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 105) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 58) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 100) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 115) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 105) :: Init_int8 (Int.repr 115) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 78) ::
                Init_int8 (Int.repr 85) :: Init_int8 (Int.repr 76) ::
                Init_int8 (Int.repr 76) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_23 := {|
  gvar_info := (tarray tschar 6);
  gvar_init := (Init_int8 (Int.repr 119) :: Init_int8 (Int.repr 111) ::
                Init_int8 (Int.repr 114) :: Init_int8 (Int.repr 108) ::
                Init_int8 (Int.repr 100) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_14 := {|
  gvar_info := (tarray tschar 13);
  gvar_init := (Init_int8 (Int.repr 100) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 115) :: Init_int8 (Int.repr 116) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 33) ::
                Init_int8 (Int.repr 61) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 78) :: Init_int8 (Int.repr 85) ::
                Init_int8 (Int.repr 76) :: Init_int8 (Int.repr 76) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_22 := {|
  gvar_info := (tarray tschar 8);
  gvar_init := (Init_int8 (Int.repr 72) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 108) :: Init_int8 (Int.repr 108) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 44) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_27 := {|
  gvar_info := (tarray tschar 2);
  gvar_init := (Init_int8 (Int.repr 98) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_4 := {|
  gvar_info := (tarray tschar 29);
  gvar_init := (Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 112) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 105) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 110) ::
                Init_int8 (Int.repr 95) :: Init_int8 (Int.repr 117) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 119) ::
                Init_int8 (Int.repr 114) :: Init_int8 (Int.repr 97) ::
                Init_int8 (Int.repr 112) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 99) :: Init_int8 (Int.repr 97) ::
                Init_int8 (Int.repr 108) :: Init_int8 (Int.repr 108) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 100) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 111) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 78) :: Init_int8 (Int.repr 111) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_8 := {|
  gvar_info := (tarray tschar 10);
  gvar_init := (Init_int8 (Int.repr 97) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 33) :: Init_int8 (Int.repr 61) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 78) ::
                Init_int8 (Int.repr 85) :: Init_int8 (Int.repr 76) ::
                Init_int8 (Int.repr 76) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_2 := {|
  gvar_info := (tarray tschar 38);
  gvar_init := (Init_int8 (Int.repr 33) :: Init_int8 (Int.repr 109) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 109) ::
                Init_int8 (Int.repr 95) :: Init_int8 (Int.repr 114) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 103) ::
                Init_int8 (Int.repr 105) :: Init_int8 (Int.repr 111) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 115) ::
                Init_int8 (Int.repr 95) :: Init_int8 (Int.repr 111) ::
                Init_int8 (Int.repr 118) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 114) :: Init_int8 (Int.repr 108) ::
                Init_int8 (Int.repr 97) :: Init_int8 (Int.repr 112) ::
                Init_int8 (Int.repr 40) :: Init_int8 (Int.repr 100) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 115) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 44) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 115) ::
                Init_int8 (Int.repr 114) :: Init_int8 (Int.repr 99) ::
                Init_int8 (Int.repr 44) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 115) :: Init_int8 (Int.repr 105) ::
                Init_int8 (Int.repr 122) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 41) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_9 := {|
  gvar_info := (tarray tschar 24);
  gvar_init := (Init_int8 (Int.repr 99) :: Init_int8 (Int.repr 115) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 114) ::
                Init_int8 (Int.repr 95) :: Init_int8 (Int.repr 99) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 109) ::
                Init_int8 (Int.repr 112) :: Init_int8 (Int.repr 97) ::
                Init_int8 (Int.repr 114) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 58) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 98) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 105) :: Init_int8 (Int.repr 115) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 78) ::
                Init_int8 (Int.repr 85) :: Init_int8 (Int.repr 76) ::
                Init_int8 (Int.repr 76) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_29 := {|
  gvar_info := (tarray tschar 5);
  gvar_init := (Init_int8 (Int.repr 97) :: Init_int8 (Int.repr 44) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 98) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_15 := {|
  gvar_info := (tarray tschar 55);
  gvar_init := (Init_int8 (Int.repr 47) :: Init_int8 (Int.repr 104) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 109) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 47) ::
                Init_int8 (Int.repr 117) :: Init_int8 (Int.repr 115) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 114) ::
                Init_int8 (Int.repr 47) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 99) :: Init_int8 (Int.repr 108) ::
                Init_int8 (Int.repr 105) :: Init_int8 (Int.repr 112) ::
                Init_int8 (Int.repr 115) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 45) :: Init_int8 (Int.repr 99) ::
                Init_int8 (Int.repr 97) :: Init_int8 (Int.repr 110) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 110) ::
                Init_int8 (Int.repr 45) :: Init_int8 (Int.repr 99) ::
                Init_int8 (Int.repr 47) :: Init_int8 (Int.repr 99) ::
                Init_int8 (Int.repr 97) :: Init_int8 (Int.repr 110) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 110) ::
                Init_int8 (Int.repr 45) :: Init_int8 (Int.repr 99) ::
                Init_int8 (Int.repr 47) :: Init_int8 (Int.repr 117) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 105) ::
                Init_int8 (Int.repr 108) :: Init_int8 (Int.repr 47) ::
                Init_int8 (Int.repr 115) :: Init_int8 (Int.repr 116) ::
                Init_int8 (Int.repr 114) :: Init_int8 (Int.repr 47) ::
                Init_int8 (Int.repr 115) :: Init_int8 (Int.repr 116) ::
                Init_int8 (Int.repr 114) :: Init_int8 (Int.repr 95) ::
                Init_int8 (Int.repr 106) :: Init_int8 (Int.repr 111) ::
                Init_int8 (Int.repr 105) :: Init_int8 (Int.repr 110) ::
                Init_int8 (Int.repr 46) :: Init_int8 (Int.repr 104) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_30 := {|
  gvar_info := (tarray tschar 2);
  gvar_init := (Init_int8 (Int.repr 63) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_16 := {|
  gvar_info := (tarray tschar 26);
  gvar_init := (Init_int8 (Int.repr 99) :: Init_int8 (Int.repr 115) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 114) ::
                Init_int8 (Int.repr 95) :: Init_int8 (Int.repr 106) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 105) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 58) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 100) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 115) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 95) ::
                Init_int8 (Int.repr 115) :: Init_int8 (Int.repr 105) ::
                Init_int8 (Int.repr 122) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 105) ::
                Init_int8 (Int.repr 115) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 48) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_18 := {|
  gvar_info := (tarray tschar 25);
  gvar_init := (Init_int8 (Int.repr 99) :: Init_int8 (Int.repr 115) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 114) ::
                Init_int8 (Int.repr 95) :: Init_int8 (Int.repr 106) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 105) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 58) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 112) ::
                Init_int8 (Int.repr 97) :: Init_int8 (Int.repr 114) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 115) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 105) ::
                Init_int8 (Int.repr 115) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 78) :: Init_int8 (Int.repr 85) ::
                Init_int8 (Int.repr 76) :: Init_int8 (Int.repr 76) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_21 := {|
  gvar_info := (tarray tschar 31);
  gvar_init := (Init_int8 (Int.repr 99) :: Init_int8 (Int.repr 115) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 114) ::
                Init_int8 (Int.repr 95) :: Init_int8 (Int.repr 97) ::
                Init_int8 (Int.repr 108) :: Init_int8 (Int.repr 108) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 99) ::
                Init_int8 (Int.repr 95) :: Init_int8 (Int.repr 106) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 105) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 58) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 112) ::
                Init_int8 (Int.repr 97) :: Init_int8 (Int.repr 114) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 115) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 105) ::
                Init_int8 (Int.repr 115) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 78) :: Init_int8 (Int.repr 85) ::
                Init_int8 (Int.repr 76) :: Init_int8 (Int.repr 76) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_6 := {|
  gvar_info := (tarray tschar 50);
  gvar_init := (Init_int8 (Int.repr 47) :: Init_int8 (Int.repr 104) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 109) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 47) ::
                Init_int8 (Int.repr 117) :: Init_int8 (Int.repr 115) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 114) ::
                Init_int8 (Int.repr 47) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 99) :: Init_int8 (Int.repr 108) ::
                Init_int8 (Int.repr 105) :: Init_int8 (Int.repr 112) ::
                Init_int8 (Int.repr 115) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 45) :: Init_int8 (Int.repr 99) ::
                Init_int8 (Int.repr 97) :: Init_int8 (Int.repr 110) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 110) ::
                Init_int8 (Int.repr 45) :: Init_int8 (Int.repr 99) ::
                Init_int8 (Int.repr 47) :: Init_int8 (Int.repr 99) ::
                Init_int8 (Int.repr 97) :: Init_int8 (Int.repr 110) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 110) ::
                Init_int8 (Int.repr 45) :: Init_int8 (Int.repr 99) ::
                Init_int8 (Int.repr 47) :: Init_int8 (Int.repr 117) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 105) ::
                Init_int8 (Int.repr 108) :: Init_int8 (Int.repr 47) ::
                Init_int8 (Int.repr 115) :: Init_int8 (Int.repr 116) ::
                Init_int8 (Int.repr 114) :: Init_int8 (Int.repr 47) ::
                Init_int8 (Int.repr 115) :: Init_int8 (Int.repr 116) ::
                Init_int8 (Int.repr 114) :: Init_int8 (Int.repr 46) ::
                Init_int8 (Int.repr 104) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_25 := {|
  gvar_info := (tarray tschar 6);
  gvar_init := (Init_int8 (Int.repr 97) :: Init_int8 (Int.repr 103) ::
                Init_int8 (Int.repr 97) :: Init_int8 (Int.repr 105) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_12 := {|
  gvar_info := (tarray tschar 29);
  gvar_init := (Init_int8 (Int.repr 99) :: Init_int8 (Int.repr 115) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 114) ::
                Init_int8 (Int.repr 95) :: Init_int8 (Int.repr 97) ::
                Init_int8 (Int.repr 108) :: Init_int8 (Int.repr 108) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 99) ::
                Init_int8 (Int.repr 95) :: Init_int8 (Int.repr 99) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 110) ::
                Init_int8 (Int.repr 99) :: Init_int8 (Int.repr 97) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 58) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 98) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 105) ::
                Init_int8 (Int.repr 115) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 78) :: Init_int8 (Int.repr 85) ::
                Init_int8 (Int.repr 76) :: Init_int8 (Int.repr 76) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_10 := {|
  gvar_info := (tarray tschar 10);
  gvar_init := (Init_int8 (Int.repr 98) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 33) :: Init_int8 (Int.repr 61) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 78) ::
                Init_int8 (Int.repr 85) :: Init_int8 (Int.repr 76) ::
                Init_int8 (Int.repr 76) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_3 := {|
  gvar_info := (tarray tschar 49);
  gvar_init := (Init_int8 (Int.repr 47) :: Init_int8 (Int.repr 104) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 109) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 47) ::
                Init_int8 (Int.repr 117) :: Init_int8 (Int.repr 115) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 114) ::
                Init_int8 (Int.repr 47) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 99) :: Init_int8 (Int.repr 108) ::
                Init_int8 (Int.repr 105) :: Init_int8 (Int.repr 112) ::
                Init_int8 (Int.repr 115) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 45) :: Init_int8 (Int.repr 99) ::
                Init_int8 (Int.repr 97) :: Init_int8 (Int.repr 110) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 110) ::
                Init_int8 (Int.repr 45) :: Init_int8 (Int.repr 99) ::
                Init_int8 (Int.repr 47) :: Init_int8 (Int.repr 99) ::
                Init_int8 (Int.repr 97) :: Init_int8 (Int.repr 110) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 110) ::
                Init_int8 (Int.repr 45) :: Init_int8 (Int.repr 99) ::
                Init_int8 (Int.repr 47) :: Init_int8 (Int.repr 99) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 114) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 47) ::
                Init_int8 (Int.repr 109) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 109) :: Init_int8 (Int.repr 111) ::
                Init_int8 (Int.repr 114) :: Init_int8 (Int.repr 121) ::
                Init_int8 (Int.repr 46) :: Init_int8 (Int.repr 104) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_11 := {|
  gvar_info := (tarray tschar 29);
  gvar_init := (Init_int8 (Int.repr 99) :: Init_int8 (Int.repr 115) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 114) ::
                Init_int8 (Int.repr 95) :: Init_int8 (Int.repr 97) ::
                Init_int8 (Int.repr 108) :: Init_int8 (Int.repr 108) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 99) ::
                Init_int8 (Int.repr 95) :: Init_int8 (Int.repr 99) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 110) ::
                Init_int8 (Int.repr 99) :: Init_int8 (Int.repr 97) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 58) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 97) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 105) ::
                Init_int8 (Int.repr 115) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 78) :: Init_int8 (Int.repr 85) ::
                Init_int8 (Int.repr 76) :: Init_int8 (Int.repr 76) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_26 := {|
  gvar_info := (tarray tschar 2);
  gvar_init := (Init_int8 (Int.repr 97) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_28 := {|
  gvar_info := (tarray tschar 3);
  gvar_init := (Init_int8 (Int.repr 44) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_20 := {|
  gvar_info := (tarray tschar 1);
  gvar_init := (Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v_canon_contract_handler := {|
  gvar_info := (tptr (Tfunction
                       ((tptr tschar) :: tint :: (tptr tschar) ::
                        (tptr tschar) :: (tptr tschar) :: nil) tvoid
                       cc_default));
  gvar_init := nil;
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

Definition f_mem_regions_overlap := {|
  fn_return := tbool;
  fn_callconv := cc_default;
  fn_params := ((_a, (tptr tvoid)) :: (_b, (tptr tvoid)) ::
                (_size, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_ua, tulong) :: (_ub, tulong) :: (_t'3, tint) ::
               (_t'2, tint) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Ssequence
      (Sifthenelse (Eunop Onotbool (Etempvar _a (tptr tvoid)) tint)
        (Sset _t'1 (Econst_int (Int.repr 1) tint))
        (Sset _t'1
          (Ecast (Eunop Onotbool (Etempvar _b (tptr tvoid)) tint) tbool)))
      (Sifthenelse (Etempvar _t'1 tint)
        (Sset _t'2 (Econst_int (Int.repr 1) tint))
        (Sset _t'2
          (Ecast
            (Ebinop Oeq (Etempvar _size tulong)
              (Econst_int (Int.repr 0) tuint) tint) tbool))))
    (Sifthenelse (Etempvar _t'2 tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip))
  (Ssequence
    (Sset _ua (Ecast (Ecast (Etempvar _a (tptr tvoid)) tulong) tulong))
    (Ssequence
      (Sset _ub (Ecast (Ecast (Etempvar _b (tptr tvoid)) tulong) tulong))
      (Ssequence
        (Sifthenelse (Ebinop Ole (Etempvar _ua tulong) (Etempvar _ub tulong)
                       tint)
          (Sset _t'3
            (Ecast
              (Ebinop Olt
                (Ebinop Osub (Etempvar _ub tulong) (Etempvar _ua tulong)
                  tulong) (Etempvar _size tulong) tint) tint))
          (Sset _t'3
            (Ecast
              (Ebinop Olt
                (Ebinop Osub (Etempvar _ua tulong) (Etempvar _ub tulong)
                  tulong) (Etempvar _size tulong) tint) tint)))
        (Sreturn (Some (Etempvar _t'3 tint)))))))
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

Definition v___func__ := {|
  gvar_info := (tarray tschar 9);
  gvar_init := (Init_int8 (Int.repr 109) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 109) :: Init_int8 (Int.repr 95) ::
                Init_int8 (Int.repr 99) :: Init_int8 (Int.repr 111) ::
                Init_int8 (Int.repr 112) :: Init_int8 (Int.repr 121) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition f_mem_copy := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_dest, (tptr tvoid)) :: (_src, (tptr tvoid)) ::
                (_size, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'3, tbool) :: (_t'2, tint) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Ssequence
      (Sifthenelse (Eunop Onotbool (Etempvar _dest (tptr tvoid)) tint)
        (Sset _t'1 (Econst_int (Int.repr 1) tint))
        (Sset _t'1
          (Ecast (Eunop Onotbool (Etempvar _src (tptr tvoid)) tint) tbool)))
      (Sifthenelse (Etempvar _t'1 tint)
        (Sset _t'2 (Econst_int (Int.repr 1) tint))
        (Sset _t'2
          (Ecast
            (Ebinop Oeq (Etempvar _size tulong)
              (Econst_int (Int.repr 0) tuint) tint) tbool))))
    (Sifthenelse (Etempvar _t'2 tint) (Sreturn None) Sskip))
  (Ssequence
    (Sloop
      (Ssequence
        (Scall (Some _t'3)
          (Evar _mem_regions_overlap (Tfunction
                                       ((tptr tvoid) :: (tptr tvoid) ::
                                        tulong :: nil) tbool cc_default))
          ((Etempvar _dest (tptr tvoid)) :: (Etempvar _src (tptr tvoid)) ::
           (Etempvar _size tulong) :: nil))
        (Sifthenelse (Eunop Onotbool
                       (Eunop Onotbool (Etempvar _t'3 tbool) tint) tint)
          (Scall None
            (Evar _contract_fail_ (Tfunction
                                    ((tptr tschar) :: tint ::
                                     (tptr tschar) :: (tptr tschar) ::
                                     (tptr tschar) :: nil) tvoid cc_default))
            ((Evar ___stringlit_3 (tarray tschar 49)) ::
             (Econst_int (Int.repr 537) tint) ::
             (Evar ___func__ (tarray tschar 9)) ::
             (Evar ___stringlit_2 (tarray tschar 38)) ::
             (Evar ___stringlit_1 (tarray tschar 43)) :: nil))
          Sskip))
      Sbreak)
    (Scall None
      (Evar _memcpy (Tfunction
                      ((tptr tvoid) :: (tptr tvoid) :: tulong :: nil)
                      (tptr tvoid) cc_default))
      ((Etempvar _dest (tptr tvoid)) :: (Etempvar _src (tptr tvoid)) ::
       (Etempvar _size tulong) :: nil))))
|}.

Definition f_option_charp_some := {|
  fn_return := tvoid;
  fn_callconv := {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|};
  fn_params := ((__res, (tptr (Tstruct _option_charp_s noattr))) ::
                (_v, (tptr tschar)) :: nil);
  fn_vars := ((___compound, (Tstruct _option_charp_s noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Ssequence
      (Sassign
        (Efield (Evar ___compound (Tstruct _option_charp_s noattr))
          _has_value tbool) (Econst_int (Int.repr 1) tint))
      (Sassign
        (Efield (Evar ___compound (Tstruct _option_charp_s noattr)) _value
          (tptr tschar)) (Etempvar _v (tptr tschar))))
    (Sassign
      (Ederef (Etempvar __res (tptr (Tstruct _option_charp_s noattr)))
        (Tstruct _option_charp_s noattr))
      (Evar ___compound (Tstruct _option_charp_s noattr))))
  (Sreturn None))
|}.

Definition f_option_charp_none := {|
  fn_return := tvoid;
  fn_callconv := {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|};
  fn_params := ((__res, (tptr (Tstruct _option_charp_s noattr))) :: nil);
  fn_vars := ((___compound, (Tstruct _option_charp_s noattr)) :: nil);
  fn_temps := ((___compound__1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Ssequence
      (Ssequence
        (Sassign
          (Efield (Evar ___compound (Tstruct _option_charp_s noattr))
            _has_value tbool) (Econst_int (Int.repr 0) tint))
        (Sset ___compound__1
          (Ecast (Econst_int (Int.repr 0) tint) (tptr tschar))))
      (Sassign
        (Efield (Evar ___compound (Tstruct _option_charp_s noattr)) _value
          (tptr tschar)) (Etempvar ___compound__1 (tptr tschar))))
    (Sassign
      (Ederef (Etempvar __res (tptr (Tstruct _option_charp_s noattr)))
        (Tstruct _option_charp_s noattr))
      (Evar ___compound (Tstruct _option_charp_s noattr))))
  (Sreturn None))
|}.

Definition f_option_charp_is_some := {|
  fn_return := tbool;
  fn_callconv := cc_default;
  fn_params := ((_o, (Tstruct _option_charp_s noattr)) :: nil);
  fn_vars := ((_o, (Tstruct _option_charp_s noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Evar _o (Tstruct _option_charp_s noattr))
    (Etempvar _o (Tstruct _option_charp_s noattr)))
  (Sreturn (Some (Efield (Evar _o (Tstruct _option_charp_s noattr))
                   _has_value tbool))))
|}.

Definition f_option_charp_is_none := {|
  fn_return := tbool;
  fn_callconv := cc_default;
  fn_params := ((_o, (Tstruct _option_charp_s noattr)) :: nil);
  fn_vars := ((_o, (Tstruct _option_charp_s noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Evar _o (Tstruct _option_charp_s noattr))
    (Etempvar _o (Tstruct _option_charp_s noattr)))
  (Sreturn (Some (Eunop Onotbool
                   (Efield (Evar _o (Tstruct _option_charp_s noattr))
                     _has_value tbool) tint))))
|}.

Definition v___func____1 := {|
  gvar_info := (tarray tschar 20);
  gvar_init := (Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 112) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 105) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 110) ::
                Init_int8 (Int.repr 95) :: Init_int8 (Int.repr 99) ::
                Init_int8 (Int.repr 104) :: Init_int8 (Int.repr 97) ::
                Init_int8 (Int.repr 114) :: Init_int8 (Int.repr 112) ::
                Init_int8 (Int.repr 95) :: Init_int8 (Int.repr 117) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 119) ::
                Init_int8 (Int.repr 114) :: Init_int8 (Int.repr 97) ::
                Init_int8 (Int.repr 112) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition f_option_charp_unwrap := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_o, (Tstruct _option_charp_s noattr)) :: nil);
  fn_vars := ((_o, (Tstruct _option_charp_s noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Evar _o (Tstruct _option_charp_s noattr))
    (Etempvar _o (Tstruct _option_charp_s noattr)))
  (Ssequence
    (Sloop
      (Sifthenelse (Eunop Onotbool
                     (Efield (Evar _o (Tstruct _option_charp_s noattr))
                       _has_value tbool) tint)
        (Scall None
          (Evar _contract_fail_ (Tfunction
                                  ((tptr tschar) :: tint :: (tptr tschar) ::
                                   (tptr tschar) :: (tptr tschar) :: nil)
                                  tvoid cc_default))
          ((Evar ___stringlit_6 (tarray tschar 50)) ::
           (Econst_int (Int.repr 80) tint) ::
           (Evar ___func____1 (tarray tschar 20)) ::
           (Evar ___stringlit_5 (tarray tschar 14)) ::
           (Evar ___stringlit_4 (tarray tschar 29)) :: nil))
        Sskip)
      Sbreak)
    (Sreturn (Some (Efield (Evar _o (Tstruct _option_charp_s noattr)) _value
                     (tptr tschar))))))
|}.

Definition f_cstr_len := {|
  fn_return := tulong;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := ((_len, tulong) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Eunop Onotbool (Etempvar _s (tptr tschar)) tint)
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))
    Sskip)
  (Ssequence
    (Sset _len (Ecast (Econst_int (Int.repr 0) tint) tulong))
    (Ssequence
      (Swhile
        (Ebinop One
          (Ederef
            (Ebinop Oadd (Etempvar _s (tptr tschar)) (Etempvar _len tulong)
              (tptr tschar)) tschar) (Econst_int (Int.repr 0) tint) tint)
        (Sset _len
          (Ebinop Oadd (Etempvar _len tulong) (Econst_int (Int.repr 1) tint)
            tulong)))
      (Sreturn (Some (Etempvar _len tulong))))))
|}.

Definition v___func____2 := {|
  gvar_info := (tarray tschar 13);
  gvar_init := (Init_int8 (Int.repr 99) :: Init_int8 (Int.repr 115) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 114) ::
                Init_int8 (Int.repr 95) :: Init_int8 (Int.repr 99) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 109) ::
                Init_int8 (Int.repr 112) :: Init_int8 (Int.repr 97) ::
                Init_int8 (Int.repr 114) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition f_cstr_compare := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_a, (tptr tschar)) :: (_b, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := ((_pa, (tptr tschar)) :: (_pb, (tptr tschar)) ::
               (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Sloop
    (Sifthenelse (Eunop Onotbool
                   (Ebinop One (Etempvar _a (tptr tschar))
                     (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                     tint) tint)
      (Scall None
        (Evar _contract_fail_ (Tfunction
                                ((tptr tschar) :: tint :: (tptr tschar) ::
                                 (tptr tschar) :: (tptr tschar) :: nil) tvoid
                                cc_default))
        ((Evar ___stringlit_6 (tarray tschar 50)) ::
         (Econst_int (Int.repr 114) tint) ::
         (Evar ___func____2 (tarray tschar 13)) ::
         (Evar ___stringlit_8 (tarray tschar 10)) ::
         (Evar ___stringlit_7 (tarray tschar 24)) :: nil))
      Sskip)
    Sbreak)
  (Ssequence
    (Sloop
      (Sifthenelse (Eunop Onotbool
                     (Ebinop One (Etempvar _b (tptr tschar))
                       (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                       tint) tint)
        (Scall None
          (Evar _contract_fail_ (Tfunction
                                  ((tptr tschar) :: tint :: (tptr tschar) ::
                                   (tptr tschar) :: (tptr tschar) :: nil)
                                  tvoid cc_default))
          ((Evar ___stringlit_6 (tarray tschar 50)) ::
           (Econst_int (Int.repr 115) tint) ::
           (Evar ___func____2 (tarray tschar 13)) ::
           (Evar ___stringlit_10 (tarray tschar 10)) ::
           (Evar ___stringlit_9 (tarray tschar 24)) :: nil))
        Sskip)
      Sbreak)
    (Ssequence
      (Sset _pa (Etempvar _a (tptr tschar)))
      (Ssequence
        (Sset _pb (Etempvar _b (tptr tschar)))
        (Ssequence
          (Sloop
            (Ssequence
              (Ssequence
                (Sifthenelse (Ederef (Etempvar _pa (tptr tschar)) tschar)
                  (Sset _t'1
                    (Ecast
                      (Ebinop Oeq
                        (Ederef (Etempvar _pa (tptr tschar)) tschar)
                        (Ederef (Etempvar _pb (tptr tschar)) tschar) tint)
                      tbool))
                  (Sset _t'1 (Econst_int (Int.repr 0) tint)))
                (Sifthenelse (Etempvar _t'1 tint) Sskip Sbreak))
              (Ssequence
                (Sset _pa
                  (Ebinop Oadd (Etempvar _pa (tptr tschar))
                    (Econst_int (Int.repr 1) tint) (tptr tschar)))
                (Sset _pb
                  (Ebinop Oadd (Etempvar _pb (tptr tschar))
                    (Econst_int (Int.repr 1) tint) (tptr tschar)))))
            Sskip)
          (Sreturn (Some (Ebinop Osub
                           (Ecast
                             (Ecast
                               (Ederef (Etempvar _pa (tptr tschar)) tschar)
                               tuchar) tint)
                           (Ecast
                             (Ecast
                               (Ederef (Etempvar _pb (tptr tschar)) tschar)
                               tuchar) tint) tint))))))))
|}.

Definition f_cstr_alloc_copy := {|
  fn_return := tvoid;
  fn_callconv := {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|};
  fn_params := ((__res, (tptr (Tstruct _option_charp_s noattr))) ::
                (_s, (tptr tschar)) :: nil);
  fn_vars := ((__res__1, (Tstruct _option_charp_s noattr)) ::
              (__res__2, (Tstruct _option_charp_s noattr)) ::
              (__res__3, (Tstruct _option_charp_s noattr)) :: nil);
  fn_temps := ((_len, tulong) :: (_copy, (tptr tschar)) ::
               (_t'2, (tptr tvoid)) :: (_t'1, tulong) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Eunop Onotbool (Etempvar _s (tptr tschar)) tint)
    (Ssequence
      (Ssequence
        (Scall None
          (Evar _option_charp_none (Tfunction
                                     ((tptr (Tstruct _option_charp_s noattr)) ::
                                      nil) tvoid
                                     {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
          ((Eaddrof (Evar __res__3 (Tstruct _option_charp_s noattr))
             (tptr (Tstruct _option_charp_s noattr))) :: nil))
        (Sassign
          (Ederef (Etempvar __res (tptr (Tstruct _option_charp_s noattr)))
            (Tstruct _option_charp_s noattr))
          (Evar __res__3 (Tstruct _option_charp_s noattr))))
      (Sreturn None))
    Sskip)
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _cstr_len (Tfunction ((tptr tschar) :: nil) tulong cc_default))
        ((Etempvar _s (tptr tschar)) :: nil))
      (Sset _len (Etempvar _t'1 tulong)))
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _mem_alloc (Tfunction (tulong :: nil) (tptr tvoid)
                             cc_default))
          ((Ebinop Oadd (Etempvar _len tulong)
             (Econst_int (Int.repr 1) tuint) tulong) :: nil))
        (Sset _copy (Ecast (Etempvar _t'2 (tptr tvoid)) (tptr tschar))))
      (Ssequence
        (Sifthenelse (Eunop Onotbool (Etempvar _copy (tptr tschar)) tint)
          (Ssequence
            (Ssequence
              (Scall None
                (Evar _option_charp_none (Tfunction
                                           ((tptr (Tstruct _option_charp_s noattr)) ::
                                            nil) tvoid
                                           {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
                ((Eaddrof (Evar __res__2 (Tstruct _option_charp_s noattr))
                   (tptr (Tstruct _option_charp_s noattr))) :: nil))
              (Sassign
                (Ederef
                  (Etempvar __res (tptr (Tstruct _option_charp_s noattr)))
                  (Tstruct _option_charp_s noattr))
                (Evar __res__2 (Tstruct _option_charp_s noattr))))
            (Sreturn None))
          Sskip)
        (Ssequence
          (Scall None
            (Evar _mem_copy (Tfunction
                              ((tptr tvoid) :: (tptr tvoid) :: tulong :: nil)
                              tvoid cc_default))
            ((Etempvar _copy (tptr tschar)) :: (Etempvar _s (tptr tschar)) ::
             (Ebinop Oadd (Etempvar _len tulong)
               (Econst_int (Int.repr 1) tuint) tulong) :: nil))
          (Ssequence
            (Ssequence
              (Scall None
                (Evar _option_charp_some (Tfunction
                                           ((tptr (Tstruct _option_charp_s noattr)) ::
                                            (tptr tschar) :: nil) tvoid
                                           {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
                ((Eaddrof (Evar __res__1 (Tstruct _option_charp_s noattr))
                   (tptr (Tstruct _option_charp_s noattr))) ::
                 (Etempvar _copy (tptr tschar)) :: nil))
              (Sassign
                (Ederef
                  (Etempvar __res (tptr (Tstruct _option_charp_s noattr)))
                  (Tstruct _option_charp_s noattr))
                (Evar __res__1 (Tstruct _option_charp_s noattr))))
            (Sreturn None)))))))
|}.

Definition v___func____3 := {|
  gvar_info := (tarray tschar 18);
  gvar_init := (Init_int8 (Int.repr 99) :: Init_int8 (Int.repr 115) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 114) ::
                Init_int8 (Int.repr 95) :: Init_int8 (Int.repr 97) ::
                Init_int8 (Int.repr 108) :: Init_int8 (Int.repr 108) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 99) ::
                Init_int8 (Int.repr 95) :: Init_int8 (Int.repr 99) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 110) ::
                Init_int8 (Int.repr 99) :: Init_int8 (Int.repr 97) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition f_cstr_alloc_concat := {|
  fn_return := tvoid;
  fn_callconv := {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|};
  fn_params := ((__res, (tptr (Tstruct _option_charp_s noattr))) ::
                (_a, (tptr tschar)) :: (_b, (tptr tschar)) :: nil);
  fn_vars := ((__res__1, (Tstruct _option_charp_s noattr)) ::
              (__res__2, (Tstruct _option_charp_s noattr)) :: nil);
  fn_temps := ((_len_a, tulong) :: (_len_b, tulong) ::
               (_result, (tptr tschar)) :: (_t'3, (tptr tvoid)) ::
               (_t'2, tulong) :: (_t'1, tulong) :: nil);
  fn_body :=
(Ssequence
  (Sloop
    (Sifthenelse (Eunop Onotbool
                   (Ebinop One (Etempvar _a (tptr tschar))
                     (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                     tint) tint)
      (Scall None
        (Evar _contract_fail_ (Tfunction
                                ((tptr tschar) :: tint :: (tptr tschar) ::
                                 (tptr tschar) :: (tptr tschar) :: nil) tvoid
                                cc_default))
        ((Evar ___stringlit_6 (tarray tschar 50)) ::
         (Econst_int (Int.repr 186) tint) ::
         (Evar ___func____3 (tarray tschar 18)) ::
         (Evar ___stringlit_8 (tarray tschar 10)) ::
         (Evar ___stringlit_11 (tarray tschar 29)) :: nil))
      Sskip)
    Sbreak)
  (Ssequence
    (Sloop
      (Sifthenelse (Eunop Onotbool
                     (Ebinop One (Etempvar _b (tptr tschar))
                       (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                       tint) tint)
        (Scall None
          (Evar _contract_fail_ (Tfunction
                                  ((tptr tschar) :: tint :: (tptr tschar) ::
                                   (tptr tschar) :: (tptr tschar) :: nil)
                                  tvoid cc_default))
          ((Evar ___stringlit_6 (tarray tschar 50)) ::
           (Econst_int (Int.repr 187) tint) ::
           (Evar ___func____3 (tarray tschar 18)) ::
           (Evar ___stringlit_10 (tarray tschar 10)) ::
           (Evar ___stringlit_12 (tarray tschar 29)) :: nil))
        Sskip)
      Sbreak)
    (Ssequence
      (Ssequence
        (Scall (Some _t'1)
          (Evar _cstr_len (Tfunction ((tptr tschar) :: nil) tulong
                            cc_default))
          ((Etempvar _a (tptr tschar)) :: nil))
        (Sset _len_a (Etempvar _t'1 tulong)))
      (Ssequence
        (Ssequence
          (Scall (Some _t'2)
            (Evar _cstr_len (Tfunction ((tptr tschar) :: nil) tulong
                              cc_default))
            ((Etempvar _b (tptr tschar)) :: nil))
          (Sset _len_b (Etempvar _t'2 tulong)))
        (Ssequence
          (Ssequence
            (Scall (Some _t'3)
              (Evar _mem_alloc (Tfunction (tulong :: nil) (tptr tvoid)
                                 cc_default))
              ((Ebinop Oadd
                 (Ebinop Oadd (Etempvar _len_a tulong)
                   (Etempvar _len_b tulong) tulong)
                 (Econst_int (Int.repr 1) tuint) tulong) :: nil))
            (Sset _result (Ecast (Etempvar _t'3 (tptr tvoid)) (tptr tschar))))
          (Ssequence
            (Sifthenelse (Eunop Onotbool (Etempvar _result (tptr tschar))
                           tint)
              (Ssequence
                (Ssequence
                  (Scall None
                    (Evar _option_charp_none (Tfunction
                                               ((tptr (Tstruct _option_charp_s noattr)) ::
                                                nil) tvoid
                                               {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
                    ((Eaddrof
                       (Evar __res__2 (Tstruct _option_charp_s noattr))
                       (tptr (Tstruct _option_charp_s noattr))) :: nil))
                  (Sassign
                    (Ederef
                      (Etempvar __res (tptr (Tstruct _option_charp_s noattr)))
                      (Tstruct _option_charp_s noattr))
                    (Evar __res__2 (Tstruct _option_charp_s noattr))))
                (Sreturn None))
              Sskip)
            (Ssequence
              (Scall None
                (Evar _mem_copy (Tfunction
                                  ((tptr tvoid) :: (tptr tvoid) :: tulong ::
                                   nil) tvoid cc_default))
                ((Etempvar _result (tptr tschar)) ::
                 (Etempvar _a (tptr tschar)) :: (Etempvar _len_a tulong) ::
                 nil))
              (Ssequence
                (Scall None
                  (Evar _mem_copy (Tfunction
                                    ((tptr tvoid) :: (tptr tvoid) ::
                                     tulong :: nil) tvoid cc_default))
                  ((Ebinop Oadd (Etempvar _result (tptr tschar))
                     (Etempvar _len_a tulong) (tptr tschar)) ::
                   (Etempvar _b (tptr tschar)) ::
                   (Ebinop Oadd (Etempvar _len_b tulong)
                     (Econst_int (Int.repr 1) tuint) tulong) :: nil))
                (Ssequence
                  (Ssequence
                    (Scall None
                      (Evar _option_charp_some (Tfunction
                                                 ((tptr (Tstruct _option_charp_s noattr)) ::
                                                  (tptr tschar) :: nil) tvoid
                                                 {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
                      ((Eaddrof
                         (Evar __res__1 (Tstruct _option_charp_s noattr))
                         (tptr (Tstruct _option_charp_s noattr))) ::
                       (Etempvar _result (tptr tschar)) :: nil))
                    (Sassign
                      (Ederef
                        (Etempvar __res (tptr (Tstruct _option_charp_s noattr)))
                        (Tstruct _option_charp_s noattr))
                      (Evar __res__1 (Tstruct _option_charp_s noattr))))
                  (Sreturn None))))))))))
|}.

Definition f_cstr_free := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Scall None
  (Evar _mem_free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
  ((Etempvar _s (tptr tschar)) :: nil))
|}.

Definition f_cstr_equal := {|
  fn_return := tbool;
  fn_callconv := cc_default;
  fn_params := ((_a, (tptr tschar)) :: (_b, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'2, tint) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Oeq (Etempvar _a (tptr tschar))
                 (Etempvar _b (tptr tschar)) tint)
    (Sreturn (Some (Econst_int (Int.repr 1) tint)))
    Sskip)
  (Ssequence
    (Ssequence
      (Sifthenelse (Eunop Onotbool (Etempvar _a (tptr tschar)) tint)
        (Sset _t'1 (Econst_int (Int.repr 1) tint))
        (Sset _t'1
          (Ecast (Eunop Onotbool (Etempvar _b (tptr tschar)) tint) tbool)))
      (Sifthenelse (Etempvar _t'1 tint)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))
        Sskip))
    (Ssequence
      (Scall (Some _t'2)
        (Evar _cstr_compare (Tfunction
                              ((tptr tschar) :: (tptr tschar) :: nil) tint
                              cc_default))
        ((Etempvar _a (tptr tschar)) :: (Etempvar _b (tptr tschar)) :: nil))
      (Sreturn (Some (Ebinop Oeq (Etempvar _t'2 tint)
                       (Econst_int (Int.repr 0) tint) tint))))))
|}.

Definition v___func____4 := {|
  gvar_info := (tarray tschar 10);
  gvar_init := (Init_int8 (Int.repr 99) :: Init_int8 (Int.repr 115) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 114) ::
                Init_int8 (Int.repr 95) :: Init_int8 (Int.repr 106) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 105) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition f_cstr_join := {|
  fn_return := tbool;
  fn_callconv := cc_default;
  fn_params := ((_dest, (tptr tschar)) :: (_dest_size, tulong) ::
                (_parts, (tptr (tptr tschar))) :: (_count, tulong) ::
                (_sep, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := ((_i, tulong) :: (_pos, tulong) :: (_sep_len, tulong) ::
               (_sp, (tptr tschar)) :: (_part_len, tulong) ::
               (_needed, tulong) :: (_t'5, tint) :: (_t'4, tint) ::
               (_t'3, tulong) :: (_t'2, tulong) :: (_t'1, (tptr tschar)) ::
               nil);
  fn_body :=
(Ssequence
  (Sloop
    (Sifthenelse (Eunop Onotbool
                   (Ebinop One (Etempvar _dest (tptr tschar))
                     (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                     tint) tint)
      (Scall None
        (Evar _contract_fail_ (Tfunction
                                ((tptr tschar) :: tint :: (tptr tschar) ::
                                 (tptr tschar) :: (tptr tschar) :: nil) tvoid
                                cc_default))
        ((Evar ___stringlit_15 (tarray tschar 55)) ::
         (Econst_int (Int.repr 156) tint) ::
         (Evar ___func____4 (tarray tschar 10)) ::
         (Evar ___stringlit_14 (tarray tschar 13)) ::
         (Evar ___stringlit_13 (tarray tschar 24)) :: nil))
      Sskip)
    Sbreak)
  (Ssequence
    (Sloop
      (Sifthenelse (Eunop Onotbool
                     (Ebinop Ogt (Etempvar _dest_size tulong)
                       (Econst_int (Int.repr 0) tuint) tint) tint)
        (Scall None
          (Evar _contract_fail_ (Tfunction
                                  ((tptr tschar) :: tint :: (tptr tschar) ::
                                   (tptr tschar) :: (tptr tschar) :: nil)
                                  tvoid cc_default))
          ((Evar ___stringlit_15 (tarray tschar 55)) ::
           (Econst_int (Int.repr 157) tint) ::
           (Evar ___func____4 (tarray tschar 10)) ::
           (Evar ___stringlit_17 (tarray tschar 15)) ::
           (Evar ___stringlit_16 (tarray tschar 26)) :: nil))
        Sskip)
      Sbreak)
    (Ssequence
      (Sifthenelse (Ebinop Oeq (Etempvar _count tulong)
                     (Econst_int (Int.repr 0) tuint) tint)
        (Ssequence
          (Sassign
            (Ederef
              (Ebinop Oadd (Etempvar _dest (tptr tschar))
                (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
            (Econst_int (Int.repr 0) tint))
          (Sreturn (Some (Econst_int (Int.repr 1) tint))))
        Sskip)
      (Ssequence
        (Sloop
          (Sifthenelse (Eunop Onotbool
                         (Ebinop One (Etempvar _parts (tptr (tptr tschar)))
                           (Ecast (Econst_int (Int.repr 0) tint)
                             (tptr tvoid)) tint) tint)
            (Scall None
              (Evar _contract_fail_ (Tfunction
                                      ((tptr tschar) :: tint ::
                                       (tptr tschar) :: (tptr tschar) ::
                                       (tptr tschar) :: nil) tvoid
                                      cc_default))
              ((Evar ___stringlit_15 (tarray tschar 55)) ::
               (Econst_int (Int.repr 164) tint) ::
               (Evar ___func____4 (tarray tschar 10)) ::
               (Evar ___stringlit_19 (tarray tschar 14)) ::
               (Evar ___stringlit_18 (tarray tschar 25)) :: nil))
            Sskip)
          Sbreak)
        (Ssequence
          (Ssequence
            (Sifthenelse (Ebinop Oeq (Etempvar _sep (tptr tschar))
                           (Ecast (Econst_int (Int.repr 0) tint)
                             (tptr tvoid)) tint)
              (Sset _t'1
                (Ecast (Evar ___stringlit_20 (tarray tschar 1))
                  (tptr tschar)))
              (Sset _t'1 (Ecast (Etempvar _sep (tptr tschar)) (tptr tschar))))
            (Sset _sp (Etempvar _t'1 (tptr tschar))))
          (Ssequence
            (Ssequence
              (Scall (Some _t'2)
                (Evar _cstr_len (Tfunction ((tptr tschar) :: nil) tulong
                                  cc_default))
                ((Etempvar _sp (tptr tschar)) :: nil))
              (Sset _sep_len (Etempvar _t'2 tulong)))
            (Ssequence
              (Sset _pos (Ecast (Econst_int (Int.repr 0) tint) tulong))
              (Ssequence
                (Ssequence
                  (Sset _i (Ecast (Econst_int (Int.repr 0) tint) tulong))
                  (Sloop
                    (Ssequence
                      (Sifthenelse (Ebinop Olt (Etempvar _i tulong)
                                     (Etempvar _count tulong) tint)
                        Sskip
                        Sbreak)
                      (Ssequence
                        (Sifthenelse (Eunop Onotbool
                                       (Ederef
                                         (Ebinop Oadd
                                           (Etempvar _parts (tptr (tptr tschar)))
                                           (Etempvar _i tulong)
                                           (tptr (tptr tschar)))
                                         (tptr tschar)) tint)
                          (Ssequence
                            (Sassign
                              (Ederef
                                (Ebinop Oadd (Etempvar _dest (tptr tschar))
                                  (Econst_int (Int.repr 0) tint)
                                  (tptr tschar)) tschar)
                              (Econst_int (Int.repr 0) tint))
                            (Sreturn (Some (Econst_int (Int.repr 0) tint))))
                          Sskip)
                        (Ssequence
                          (Ssequence
                            (Scall (Some _t'3)
                              (Evar _cstr_len (Tfunction
                                                ((tptr tschar) :: nil) tulong
                                                cc_default))
                              ((Ederef
                                 (Ebinop Oadd
                                   (Etempvar _parts (tptr (tptr tschar)))
                                   (Etempvar _i tulong) (tptr (tptr tschar)))
                                 (tptr tschar)) :: nil))
                            (Sset _part_len (Etempvar _t'3 tulong)))
                          (Ssequence
                            (Sset _needed
                              (Ebinop Oadd (Etempvar _part_len tulong)
                                (Econst_int (Int.repr 1) tuint) tulong))
                            (Ssequence
                              (Ssequence
                                (Sifthenelse (Ebinop Olt
                                               (Ebinop Oadd
                                                 (Etempvar _i tulong)
                                                 (Econst_int (Int.repr 1) tuint)
                                                 tulong)
                                               (Etempvar _count tulong) tint)
                                  (Sset _t'4
                                    (Ecast
                                      (Ebinop Ogt (Etempvar _sep_len tulong)
                                        (Econst_int (Int.repr 0) tuint) tint)
                                      tbool))
                                  (Sset _t'4 (Econst_int (Int.repr 0) tint)))
                                (Sifthenelse (Etempvar _t'4 tint)
                                  (Sset _needed
                                    (Ebinop Oadd (Etempvar _needed tulong)
                                      (Etempvar _sep_len tulong) tulong))
                                  Sskip))
                              (Ssequence
                                (Sifthenelse (Ebinop Ogt
                                               (Ebinop Oadd
                                                 (Etempvar _pos tulong)
                                                 (Etempvar _needed tulong)
                                                 tulong)
                                               (Etempvar _dest_size tulong)
                                               tint)
                                  (Ssequence
                                    (Sassign
                                      (Ederef
                                        (Ebinop Oadd
                                          (Etempvar _dest (tptr tschar))
                                          (Econst_int (Int.repr 0) tint)
                                          (tptr tschar)) tschar)
                                      (Econst_int (Int.repr 0) tint))
                                    (Sreturn (Some (Econst_int (Int.repr 0) tint))))
                                  Sskip)
                                (Ssequence
                                  (Scall None
                                    (Evar _mem_copy (Tfunction
                                                      ((tptr tvoid) ::
                                                       (tptr tvoid) ::
                                                       tulong :: nil) tvoid
                                                      cc_default))
                                    ((Ebinop Oadd
                                       (Etempvar _dest (tptr tschar))
                                       (Etempvar _pos tulong) (tptr tschar)) ::
                                     (Ederef
                                       (Ebinop Oadd
                                         (Etempvar _parts (tptr (tptr tschar)))
                                         (Etempvar _i tulong)
                                         (tptr (tptr tschar))) (tptr tschar)) ::
                                     (Etempvar _part_len tulong) :: nil))
                                  (Ssequence
                                    (Sset _pos
                                      (Ebinop Oadd (Etempvar _pos tulong)
                                        (Etempvar _part_len tulong) tulong))
                                    (Ssequence
                                      (Sifthenelse (Ebinop Olt
                                                     (Ebinop Oadd
                                                       (Etempvar _i tulong)
                                                       (Econst_int (Int.repr 1) tuint)
                                                       tulong)
                                                     (Etempvar _count tulong)
                                                     tint)
                                        (Sset _t'5
                                          (Ecast
                                            (Ebinop Ogt
                                              (Etempvar _sep_len tulong)
                                              (Econst_int (Int.repr 0) tuint)
                                              tint) tbool))
                                        (Sset _t'5
                                          (Econst_int (Int.repr 0) tint)))
                                      (Sifthenelse (Etempvar _t'5 tint)
                                        (Ssequence
                                          (Scall None
                                            (Evar _mem_copy (Tfunction
                                                              ((tptr tvoid) ::
                                                               (tptr tvoid) ::
                                                               tulong :: nil)
                                                              tvoid
                                                              cc_default))
                                            ((Ebinop Oadd
                                               (Etempvar _dest (tptr tschar))
                                               (Etempvar _pos tulong)
                                               (tptr tschar)) ::
                                             (Etempvar _sp (tptr tschar)) ::
                                             (Etempvar _sep_len tulong) ::
                                             nil))
                                          (Sset _pos
                                            (Ebinop Oadd
                                              (Etempvar _pos tulong)
                                              (Etempvar _sep_len tulong)
                                              tulong)))
                                        Sskip))))))))))
                    (Sset _i
                      (Ebinop Oadd (Etempvar _i tulong)
                        (Econst_int (Int.repr 1) tint) tulong))))
                (Ssequence
                  (Sassign
                    (Ederef
                      (Ebinop Oadd (Etempvar _dest (tptr tschar))
                        (Etempvar _pos tulong) (tptr tschar)) tschar)
                    (Econst_int (Int.repr 0) tint))
                  (Sreturn (Some (Econst_int (Int.repr 1) tint))))))))))))
|}.

Definition v___func____5 := {|
  gvar_info := (tarray tschar 16);
  gvar_init := (Init_int8 (Int.repr 99) :: Init_int8 (Int.repr 115) ::
                Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 114) ::
                Init_int8 (Int.repr 95) :: Init_int8 (Int.repr 97) ::
                Init_int8 (Int.repr 108) :: Init_int8 (Int.repr 108) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 99) ::
                Init_int8 (Int.repr 95) :: Init_int8 (Int.repr 106) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 105) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition f_cstr_alloc_join := {|
  fn_return := tvoid;
  fn_callconv := {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|};
  fn_params := ((__res, (tptr (Tstruct _option_charp_s noattr))) ::
                (_parts, (tptr (tptr tschar))) :: (_count, tulong) ::
                (_sep, (tptr tschar)) :: nil);
  fn_vars := ((__res__1, (Tstruct _option_charp_s noattr)) ::
              (__res__2, (Tstruct _option_charp_s noattr)) ::
              (__res__3, (Tstruct _option_charp_s noattr)) ::
              (__res__4, (Tstruct _option_charp_s noattr)) ::
              (__res__5, (Tstruct _option_charp_s noattr)) :: nil);
  fn_temps := ((_i, tulong) :: (_total_len, tulong) :: (_sep_len, tulong) ::
               (_buffer, (tptr tschar)) :: (_sp, (tptr tschar)) ::
               (_t'6, tbool) :: (_t'5, (tptr tvoid)) :: (_t'4, tint) ::
               (_t'3, tulong) :: (_t'2, tulong) :: (_t'1, (tptr tschar)) ::
               nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Oeq (Etempvar _count tulong)
                 (Econst_int (Int.repr 0) tuint) tint)
    (Ssequence
      (Ssequence
        (Scall None
          (Evar _cstr_alloc_copy (Tfunction
                                   ((tptr (Tstruct _option_charp_s noattr)) ::
                                    (tptr tschar) :: nil) tvoid
                                   {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
          ((Eaddrof (Evar __res__5 (Tstruct _option_charp_s noattr))
             (tptr (Tstruct _option_charp_s noattr))) ::
           (Evar ___stringlit_20 (tarray tschar 1)) :: nil))
        (Sassign
          (Ederef (Etempvar __res (tptr (Tstruct _option_charp_s noattr)))
            (Tstruct _option_charp_s noattr))
          (Evar __res__5 (Tstruct _option_charp_s noattr))))
      (Sreturn None))
    Sskip)
  (Ssequence
    (Sloop
      (Sifthenelse (Eunop Onotbool
                     (Ebinop One (Etempvar _parts (tptr (tptr tschar)))
                       (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                       tint) tint)
        (Scall None
          (Evar _contract_fail_ (Tfunction
                                  ((tptr tschar) :: tint :: (tptr tschar) ::
                                   (tptr tschar) :: (tptr tschar) :: nil)
                                  tvoid cc_default))
          ((Evar ___stringlit_15 (tarray tschar 55)) ::
           (Econst_int (Int.repr 228) tint) ::
           (Evar ___func____5 (tarray tschar 16)) ::
           (Evar ___stringlit_19 (tarray tschar 14)) ::
           (Evar ___stringlit_21 (tarray tschar 31)) :: nil))
        Sskip)
      Sbreak)
    (Ssequence
      (Ssequence
        (Sifthenelse (Ebinop Oeq (Etempvar _sep (tptr tschar))
                       (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                       tint)
          (Sset _t'1
            (Ecast (Evar ___stringlit_20 (tarray tschar 1)) (tptr tschar)))
          (Sset _t'1 (Ecast (Etempvar _sep (tptr tschar)) (tptr tschar))))
        (Sset _sp (Etempvar _t'1 (tptr tschar))))
      (Ssequence
        (Ssequence
          (Scall (Some _t'2)
            (Evar _cstr_len (Tfunction ((tptr tschar) :: nil) tulong
                              cc_default))
            ((Etempvar _sp (tptr tschar)) :: nil))
          (Sset _sep_len (Etempvar _t'2 tulong)))
        (Ssequence
          (Sset _total_len (Ecast (Econst_int (Int.repr 1) tint) tulong))
          (Ssequence
            (Ssequence
              (Sset _i (Ecast (Econst_int (Int.repr 0) tint) tulong))
              (Sloop
                (Ssequence
                  (Sifthenelse (Ebinop Olt (Etempvar _i tulong)
                                 (Etempvar _count tulong) tint)
                    Sskip
                    Sbreak)
                  (Ssequence
                    (Sifthenelse (Eunop Onotbool
                                   (Ederef
                                     (Ebinop Oadd
                                       (Etempvar _parts (tptr (tptr tschar)))
                                       (Etempvar _i tulong)
                                       (tptr (tptr tschar))) (tptr tschar))
                                   tint)
                      (Ssequence
                        (Ssequence
                          (Scall None
                            (Evar _option_charp_none (Tfunction
                                                       ((tptr (Tstruct _option_charp_s noattr)) ::
                                                        nil) tvoid
                                                       {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
                            ((Eaddrof
                               (Evar __res__4 (Tstruct _option_charp_s noattr))
                               (tptr (Tstruct _option_charp_s noattr))) ::
                             nil))
                          (Sassign
                            (Ederef
                              (Etempvar __res (tptr (Tstruct _option_charp_s noattr)))
                              (Tstruct _option_charp_s noattr))
                            (Evar __res__4 (Tstruct _option_charp_s noattr))))
                        (Sreturn None))
                      Sskip)
                    (Ssequence
                      (Ssequence
                        (Scall (Some _t'3)
                          (Evar _cstr_len (Tfunction ((tptr tschar) :: nil)
                                            tulong cc_default))
                          ((Ederef
                             (Ebinop Oadd
                               (Etempvar _parts (tptr (tptr tschar)))
                               (Etempvar _i tulong) (tptr (tptr tschar)))
                             (tptr tschar)) :: nil))
                        (Sset _total_len
                          (Ebinop Oadd (Etempvar _total_len tulong)
                            (Etempvar _t'3 tulong) tulong)))
                      (Ssequence
                        (Sifthenelse (Ebinop Olt
                                       (Ebinop Oadd (Etempvar _i tulong)
                                         (Econst_int (Int.repr 1) tuint)
                                         tulong) (Etempvar _count tulong)
                                       tint)
                          (Sset _t'4
                            (Ecast
                              (Ebinop Ogt (Etempvar _sep_len tulong)
                                (Econst_int (Int.repr 0) tuint) tint) tbool))
                          (Sset _t'4 (Econst_int (Int.repr 0) tint)))
                        (Sifthenelse (Etempvar _t'4 tint)
                          (Sset _total_len
                            (Ebinop Oadd (Etempvar _total_len tulong)
                              (Etempvar _sep_len tulong) tulong))
                          Sskip)))))
                (Sset _i
                  (Ebinop Oadd (Etempvar _i tulong)
                    (Econst_int (Int.repr 1) tint) tulong))))
            (Ssequence
              (Ssequence
                (Scall (Some _t'5)
                  (Evar _mem_alloc (Tfunction (tulong :: nil) (tptr tvoid)
                                     cc_default))
                  ((Etempvar _total_len tulong) :: nil))
                (Sset _buffer
                  (Ecast (Etempvar _t'5 (tptr tvoid)) (tptr tschar))))
              (Ssequence
                (Sifthenelse (Eunop Onotbool (Etempvar _buffer (tptr tschar))
                               tint)
                  (Ssequence
                    (Ssequence
                      (Scall None
                        (Evar _option_charp_none (Tfunction
                                                   ((tptr (Tstruct _option_charp_s noattr)) ::
                                                    nil) tvoid
                                                   {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
                        ((Eaddrof
                           (Evar __res__3 (Tstruct _option_charp_s noattr))
                           (tptr (Tstruct _option_charp_s noattr))) :: nil))
                      (Sassign
                        (Ederef
                          (Etempvar __res (tptr (Tstruct _option_charp_s noattr)))
                          (Tstruct _option_charp_s noattr))
                        (Evar __res__3 (Tstruct _option_charp_s noattr))))
                    (Sreturn None))
                  Sskip)
                (Ssequence
                  (Ssequence
                    (Scall (Some _t'6)
                      (Evar _cstr_join (Tfunction
                                         ((tptr tschar) :: tulong ::
                                          (tptr (tptr tschar)) :: tulong ::
                                          (tptr tschar) :: nil) tbool
                                         cc_default))
                      ((Etempvar _buffer (tptr tschar)) ::
                       (Etempvar _total_len tulong) ::
                       (Etempvar _parts (tptr (tptr tschar))) ::
                       (Etempvar _count tulong) ::
                       (Etempvar _sp (tptr tschar)) :: nil))
                    (Sifthenelse (Etempvar _t'6 tbool)
                      (Ssequence
                        (Ssequence
                          (Scall None
                            (Evar _option_charp_some (Tfunction
                                                       ((tptr (Tstruct _option_charp_s noattr)) ::
                                                        (tptr tschar) :: nil)
                                                       tvoid
                                                       {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
                            ((Eaddrof
                               (Evar __res__2 (Tstruct _option_charp_s noattr))
                               (tptr (Tstruct _option_charp_s noattr))) ::
                             (Etempvar _buffer (tptr tschar)) :: nil))
                          (Sassign
                            (Ederef
                              (Etempvar __res (tptr (Tstruct _option_charp_s noattr)))
                              (Tstruct _option_charp_s noattr))
                            (Evar __res__2 (Tstruct _option_charp_s noattr))))
                        (Sreturn None))
                      Sskip))
                  (Ssequence
                    (Scall None
                      (Evar _mem_free (Tfunction ((tptr tvoid) :: nil) tvoid
                                        cc_default))
                      ((Etempvar _buffer (tptr tschar)) :: nil))
                    (Ssequence
                      (Ssequence
                        (Scall None
                          (Evar _option_charp_none (Tfunction
                                                     ((tptr (Tstruct _option_charp_s noattr)) ::
                                                      nil) tvoid
                                                     {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
                          ((Eaddrof
                             (Evar __res__1 (Tstruct _option_charp_s noattr))
                             (tptr (Tstruct _option_charp_s noattr))) :: nil))
                        (Sassign
                          (Ederef
                            (Etempvar __res (tptr (Tstruct _option_charp_s noattr)))
                            (Tstruct _option_charp_s noattr))
                          (Evar __res__1 (Tstruct _option_charp_s noattr))))
                      (Sreturn None))))))))))))
|}.

Definition f_greeting := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_name, (tptr tschar)) :: nil);
  fn_vars := ((_r, (Tstruct _option_charp_s noattr)) ::
              (__res, (Tstruct _option_charp_s noattr)) :: nil);
  fn_temps := ((_t'2, (tptr tschar)) :: (_t'1, tbool) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _cstr_alloc_concat (Tfunction
                                 ((tptr (Tstruct _option_charp_s noattr)) ::
                                  (tptr tschar) :: (tptr tschar) :: nil)
                                 tvoid
                                 {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct _option_charp_s noattr))
         (tptr (Tstruct _option_charp_s noattr))) ::
       (Evar ___stringlit_22 (tarray tschar 8)) ::
       (Etempvar _name (tptr tschar)) :: nil))
    (Sassign (Evar _r (Tstruct _option_charp_s noattr))
      (Evar __res (Tstruct _option_charp_s noattr))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _option_charp_is_none (Tfunction
                                      ((Tstruct _option_charp_s noattr) ::
                                       nil) tbool cc_default))
        ((Evar _r (Tstruct _option_charp_s noattr)) :: nil))
      (Sifthenelse (Etempvar _t'1 tbool)
        (Sreturn (Some (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))))
        Sskip))
    (Ssequence
      (Scall (Some _t'2)
        (Evar _option_charp_unwrap (Tfunction
                                     ((Tstruct _option_charp_s noattr) ::
                                      nil) (tptr tschar) cc_default))
        ((Evar _r (Tstruct _option_charp_s noattr)) :: nil))
      (Sreturn (Some (Etempvar _t'2 (tptr tschar)))))))
|}.

Definition f_count := {|
  fn_return := tulong;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr tschar)) :: (_c, tschar) :: nil);
  fn_vars := nil;
  fn_temps := ((_n, tulong) :: nil);
  fn_body :=
(Ssequence
  (Sset _n (Ecast (Econst_int (Int.repr 0) tint) tulong))
  (Ssequence
    (Sloop
      (Ssequence
        (Sifthenelse (Ebinop One (Ederef (Etempvar _s (tptr tschar)) tschar)
                       (Econst_int (Int.repr 0) tint) tint)
          Sskip
          Sbreak)
        (Sifthenelse (Ebinop Oeq (Ederef (Etempvar _s (tptr tschar)) tschar)
                       (Etempvar _c tschar) tint)
          (Sset _n
            (Ebinop Oadd (Etempvar _n tulong) (Econst_int (Int.repr 1) tint)
              tulong))
          Sskip))
      (Sset _s
        (Ebinop Oadd (Etempvar _s (tptr tschar))
          (Econst_int (Int.repr 1) tint) (tptr tschar))))
    (Sreturn (Some (Etempvar _n tulong)))))
|}.

Definition f_discard := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Scall None
  (Evar _cstr_free (Tfunction ((tptr tschar) :: nil) tvoid cc_default))
  ((Etempvar _s (tptr tschar)) :: nil))
|}.

Definition f_ok_greeting := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_s, (tptr tschar)) :: (_t'2, tulong) ::
               (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _greeting (Tfunction ((tptr tschar) :: nil) (tptr tschar)
                        cc_default))
      ((Evar ___stringlit_23 (tarray tschar 6)) :: nil))
    (Sset _s (Etempvar _t'1 (tptr tschar))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _s (tptr tschar))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _count (Tfunction ((tptr tschar) :: tschar :: nil) tulong
                         cc_default))
          ((Etempvar _s (tptr tschar)) :: (Econst_int (Int.repr 108) tint) ::
           nil))
        (Scall None
          (Evar _printf (Tfunction ((tptr tschar) :: nil) tint
                          {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|}))
          ((Evar ___stringlit_24 (tarray tschar 4)) ::
           (Ecast (Etempvar _t'2 tulong) tint) :: nil)))
      (Ssequence
        (Scall None
          (Evar _discard (Tfunction ((tptr tschar) :: nil) tvoid cc_default))
          ((Etempvar _s (tptr tschar)) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_ok_copies_in_loop := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_r, (Tstruct _option_charp_s noattr)) ::
              (__res, (Tstruct _option_charp_s noattr)) :: nil);
  fn_temps := ((_i, tint) :: (_t'2, tbool) :: (_t'1, (tptr tschar)) :: nil);
  fn_body :=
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
            (Scall None
              (Evar _cstr_alloc_copy (Tfunction
                                       ((tptr (Tstruct _option_charp_s noattr)) ::
                                        (tptr tschar) :: nil) tvoid
                                       {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
              ((Eaddrof (Evar __res (Tstruct _option_charp_s noattr))
                 (tptr (Tstruct _option_charp_s noattr))) ::
               (Evar ___stringlit_25 (tarray tschar 6)) :: nil))
            (Sassign (Evar _r (Tstruct _option_charp_s noattr))
              (Evar __res (Tstruct _option_charp_s noattr))))
          (Ssequence
            (Scall (Some _t'2)
              (Evar _option_charp_is_some (Tfunction
                                            ((Tstruct _option_charp_s noattr) ::
                                             nil) tbool cc_default))
              ((Evar _r (Tstruct _option_charp_s noattr)) :: nil))
            (Sifthenelse (Etempvar _t'2 tbool)
              (Ssequence
                (Scall (Some _t'1)
                  (Evar _option_charp_unwrap (Tfunction
                                               ((Tstruct _option_charp_s noattr) ::
                                                nil) (tptr tschar)
                                               cc_default))
                  ((Evar _r (Tstruct _option_charp_s noattr)) :: nil))
                (Scall None
                  (Evar _cstr_free (Tfunction ((tptr tschar) :: nil) tvoid
                                     cc_default))
                  ((Etempvar _t'1 (tptr tschar)) :: nil)))
              Sskip))))
      (Sset _i
        (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint) tint))))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition f_ok_join := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_parts, (tarray (tptr tschar) 2)) ::
              (_r, (Tstruct _option_charp_s noattr)) ::
              (__res, (Tstruct _option_charp_s noattr)) :: nil);
  fn_temps := ((_s, (tptr tschar)) :: (_t'3, tbool) ::
               (_t'2, (tptr tschar)) :: (_t'1, tbool) :: nil);
  fn_body :=
(Ssequence
  (Sassign
    (Ederef
      (Ebinop Oadd (Evar _parts (tarray (tptr tschar) 2))
        (Econst_int (Int.repr 0) tint) (tptr (tptr tschar))) (tptr tschar))
    (Evar ___stringlit_26 (tarray tschar 2)))
  (Ssequence
    (Sassign
      (Ederef
        (Ebinop Oadd (Evar _parts (tarray (tptr tschar) 2))
          (Econst_int (Int.repr 1) tint) (tptr (tptr tschar))) (tptr tschar))
      (Evar ___stringlit_27 (tarray tschar 2)))
    (Ssequence
      (Ssequence
        (Scall None
          (Evar _cstr_alloc_join (Tfunction
                                   ((tptr (Tstruct _option_charp_s noattr)) ::
                                    (tptr (tptr tschar)) :: tulong ::
                                    (tptr tschar) :: nil) tvoid
                                   {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
          ((Eaddrof (Evar __res (Tstruct _option_charp_s noattr))
             (tptr (Tstruct _option_charp_s noattr))) ::
           (Evar _parts (tarray (tptr tschar) 2)) ::
           (Econst_int (Int.repr 2) tint) ::
           (Evar ___stringlit_28 (tarray tschar 3)) :: nil))
        (Sassign (Evar _r (Tstruct _option_charp_s noattr))
          (Evar __res (Tstruct _option_charp_s noattr))))
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _option_charp_is_some (Tfunction
                                          ((Tstruct _option_charp_s noattr) ::
                                           nil) tbool cc_default))
            ((Evar _r (Tstruct _option_charp_s noattr)) :: nil))
          (Sifthenelse (Eunop Onotbool (Etempvar _t'1 tbool) tint)
            (Sreturn (Some (Econst_int (Int.repr 1) tint)))
            Sskip))
        (Ssequence
          (Ssequence
            (Scall (Some _t'2)
              (Evar _option_charp_unwrap (Tfunction
                                           ((Tstruct _option_charp_s noattr) ::
                                            nil) (tptr tschar) cc_default))
              ((Evar _r (Tstruct _option_charp_s noattr)) :: nil))
            (Sset _s (Etempvar _t'2 (tptr tschar))))
          (Ssequence
            (Ssequence
              (Scall (Some _t'3)
                (Evar _cstr_equal (Tfunction
                                    ((tptr tschar) :: (tptr tschar) :: nil)
                                    tbool cc_default))
                ((Etempvar _s (tptr tschar)) ::
                 (Evar ___stringlit_29 (tarray tschar 5)) :: nil))
              (Sifthenelse (Eunop Onotbool (Etempvar _t'3 tbool) tint)
                (Scall None
                  (Evar _puts (Tfunction ((tptr tschar) :: nil) tint
                                cc_default))
                  ((Evar ___stringlit_30 (tarray tschar 2)) :: nil))
                Sskip))
            (Ssequence
              (Scall None
                (Evar _cstr_free (Tfunction ((tptr tschar) :: nil) tvoid
                                   cc_default))
                ((Etempvar _s (tptr tschar)) :: nil))
              (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))))
|}.

Definition f_bad_free_twice := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_s, (tptr tschar)) :: (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _greeting (Tfunction ((tptr tschar) :: nil) (tptr tschar)
                        cc_default))
      ((Evar ___stringlit_23 (tarray tschar 6)) :: nil))
    (Sset _s (Etempvar _t'1 (tptr tschar))))
  (Ssequence
    (Scall None
      (Evar _discard (Tfunction ((tptr tschar) :: nil) tvoid cc_default))
      ((Etempvar _s (tptr tschar)) :: nil))
    (Ssequence
      (Scall None
        (Evar _cstr_free (Tfunction ((tptr tschar) :: nil) tvoid cc_default))
        ((Etempvar _s (tptr tschar)) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_bad_count_after_free := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_s, (tptr tschar)) :: (_t'2, tulong) ::
               (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _greeting (Tfunction ((tptr tschar) :: nil) (tptr tschar)
                        cc_default))
      ((Evar ___stringlit_23 (tarray tschar 6)) :: nil))
    (Sset _s (Etempvar _t'1 (tptr tschar))))
  (Ssequence
    (Scall None
      (Evar _discard (Tfunction ((tptr tschar) :: nil) tvoid cc_default))
      ((Etempvar _s (tptr tschar)) :: nil))
    (Ssequence
      (Scall (Some _t'2)
        (Evar _count (Tfunction ((tptr tschar) :: tschar :: nil) tulong
                       cc_default))
        ((Etempvar _s (tptr tschar)) :: (Econst_int (Int.repr 108) tint) ::
         nil))
      (Sreturn (Some (Ecast (Etempvar _t'2 tulong) tint))))))
|}.

Definition f_bad_unwrap_twice := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_r, (Tstruct _option_charp_s noattr)) ::
              (__res, (Tstruct _option_charp_s noattr)) :: nil);
  fn_temps := ((_t'2, (tptr tschar)) :: (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _cstr_alloc_copy (Tfunction
                               ((tptr (Tstruct _option_charp_s noattr)) ::
                                (tptr tschar) :: nil) tvoid
                               {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct _option_charp_s noattr))
         (tptr (Tstruct _option_charp_s noattr))) ::
       (Evar ___stringlit_31 (tarray tschar 2)) :: nil))
    (Sassign (Evar _r (Tstruct _option_charp_s noattr))
      (Evar __res (Tstruct _option_charp_s noattr))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _option_charp_unwrap (Tfunction
                                     ((Tstruct _option_charp_s noattr) ::
                                      nil) (tptr tschar) cc_default))
        ((Evar _r (Tstruct _option_charp_s noattr)) :: nil))
      (Scall None
        (Evar _cstr_free (Tfunction ((tptr tschar) :: nil) tvoid cc_default))
        ((Etempvar _t'1 (tptr tschar)) :: nil)))
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _option_charp_unwrap (Tfunction
                                       ((Tstruct _option_charp_s noattr) ::
                                        nil) (tptr tschar) cc_default))
          ((Evar _r (Tstruct _option_charp_s noattr)) :: nil))
        (Scall None
          (Evar _cstr_free (Tfunction ((tptr tschar) :: nil) tvoid
                             cc_default))
          ((Etempvar _t'2 (tptr tschar)) :: nil)))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_bad_forgotten := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_s, (tptr tschar)) :: (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _greeting (Tfunction ((tptr tschar) :: nil) (tptr tschar)
                        cc_default))
      ((Evar ___stringlit_23 (tarray tschar 6)) :: nil))
    (Sset _s (Etempvar _t'1 (tptr tschar))))
  (Sreturn (Some (Ebinop Oeq (Etempvar _s (tptr tschar))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint))))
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
(Composite _option_charp_s Struct
   (Member_plain _has_value tbool :: Member_plain _value (tptr tschar) ::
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
     cc_default)) :: (___stringlit_19, Gvar v___stringlit_19) ::
 (___stringlit_7, Gvar v___stringlit_7) ::
 (___stringlit_1, Gvar v___stringlit_1) ::
 (___stringlit_24, Gvar v___stringlit_24) ::
 (___stringlit_31, Gvar v___stringlit_31) ::
 (___stringlit_5, Gvar v___stringlit_5) ::
 (___stringlit_17, Gvar v___stringlit_17) ::
 (___stringlit_13, Gvar v___stringlit_13) ::
 (___stringlit_23, Gvar v___stringlit_23) ::
 (___stringlit_14, Gvar v___stringlit_14) ::
 (___stringlit_22, Gvar v___stringlit_22) ::
 (___stringlit_27, Gvar v___stringlit_27) ::
 (___stringlit_4, Gvar v___stringlit_4) ::
 (___stringlit_8, Gvar v___stringlit_8) ::
 (___stringlit_2, Gvar v___stringlit_2) ::
 (___stringlit_9, Gvar v___stringlit_9) ::
 (___stringlit_29, Gvar v___stringlit_29) ::
 (___stringlit_15, Gvar v___stringlit_15) ::
 (___stringlit_30, Gvar v___stringlit_30) ::
 (___stringlit_16, Gvar v___stringlit_16) ::
 (___stringlit_18, Gvar v___stringlit_18) ::
 (___stringlit_21, Gvar v___stringlit_21) ::
 (___stringlit_6, Gvar v___stringlit_6) ::
 (___stringlit_25, Gvar v___stringlit_25) ::
 (___stringlit_12, Gvar v___stringlit_12) ::
 (___stringlit_10, Gvar v___stringlit_10) ::
 (___stringlit_3, Gvar v___stringlit_3) ::
 (___stringlit_11, Gvar v___stringlit_11) ::
 (___stringlit_26, Gvar v___stringlit_26) ::
 (___stringlit_28, Gvar v___stringlit_28) ::
 (___stringlit_20, Gvar v___stringlit_20) ::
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
 (_abort,
   Gfun(External (EF_external "abort" (mksignature nil AST.Xvoid cc_default))
     nil tvoid cc_default)) ::
 (_canon_contract_handler, Gvar v_canon_contract_handler) ::
 (_contract_fail_, Gfun(Internal f_contract_fail_)) ::
 (_memcpy,
   Gfun(External (EF_external "memcpy"
                   (mksignature (AST.Xptr :: AST.Xptr :: AST.Xlong :: nil)
                     AST.Xptr cc_default))
     ((tptr tvoid) :: (tptr tvoid) :: tulong :: nil) (tptr tvoid)
     cc_default)) ::
 (_mem_regions_overlap, Gfun(Internal f_mem_regions_overlap)) ::
 (_mem_alloc, Gfun(Internal f_mem_alloc)) ::
 (_mem_free, Gfun(Internal f_mem_free)) :: (___func__, Gvar v___func__) ::
 (_mem_copy, Gfun(Internal f_mem_copy)) ::
 (_option_charp_some, Gfun(Internal f_option_charp_some)) ::
 (_option_charp_none, Gfun(Internal f_option_charp_none)) ::
 (_option_charp_is_some, Gfun(Internal f_option_charp_is_some)) ::
 (_option_charp_is_none, Gfun(Internal f_option_charp_is_none)) ::
 (___func____1, Gvar v___func____1) ::
 (_option_charp_unwrap, Gfun(Internal f_option_charp_unwrap)) ::
 (_cstr_len, Gfun(Internal f_cstr_len)) ::
 (___func____2, Gvar v___func____2) ::
 (_cstr_compare, Gfun(Internal f_cstr_compare)) ::
 (_cstr_alloc_copy, Gfun(Internal f_cstr_alloc_copy)) ::
 (___func____3, Gvar v___func____3) ::
 (_cstr_alloc_concat, Gfun(Internal f_cstr_alloc_concat)) ::
 (_cstr_free, Gfun(Internal f_cstr_free)) ::
 (_cstr_equal, Gfun(Internal f_cstr_equal)) ::
 (___func____4, Gvar v___func____4) ::
 (_cstr_join, Gfun(Internal f_cstr_join)) ::
 (___func____5, Gvar v___func____5) ::
 (_cstr_alloc_join, Gfun(Internal f_cstr_alloc_join)) ::
 (_greeting, Gfun(Internal f_greeting)) ::
 (_count, Gfun(Internal f_count)) :: (_discard, Gfun(Internal f_discard)) ::
 (_ok_greeting, Gfun(Internal f_ok_greeting)) ::
 (_ok_copies_in_loop, Gfun(Internal f_ok_copies_in_loop)) ::
 (_ok_join, Gfun(Internal f_ok_join)) ::
 (_bad_free_twice, Gfun(Internal f_bad_free_twice)) ::
 (_bad_count_after_free, Gfun(Internal f_bad_count_after_free)) ::
 (_bad_unwrap_twice, Gfun(Internal f_bad_unwrap_twice)) ::
 (_bad_forgotten, Gfun(Internal f_bad_forgotten)) ::
 (_main, Gfun(Internal f_main)) :: nil).

Definition public_idents : list ident :=
(_main :: _bad_forgotten :: _bad_unwrap_twice :: _bad_count_after_free ::
 _bad_free_twice :: _ok_join :: _ok_copies_in_loop :: _ok_greeting ::
 _memcpy :: _canon_contract_handler :: _abort :: _free :: _malloc :: _puts ::
 _printf :: ___builtin_debug :: ___builtin_write32_reversed ::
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


