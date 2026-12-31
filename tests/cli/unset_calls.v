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
  Definition source_file := "unset_calls.c".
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
Definition _a : ident := $"a".
Definition _asks_first : ident := $"asks_first".
Definition _asks_room : ident := $"asks_room".
Definition _b : ident := $"b".
Definition _both_parts : ident := $"both_parts".
Definition _buffer : ident := $"buffer".
Definition _c : ident := $"c".
Definition _data : ident := $"data".
Definition _flag_here : ident := $"flag_here".
Definition _free : ident := $"free".
Definition _has : ident := $"has".
Definition _i : ident := $"i".
Definition _is_some : ident := $"is_some".
Definition _keep : ident := $"keep".
Definition _kept : ident := $"kept".
Definition _length : ident := $"length".
Definition _looks_at_size : ident := $"looks_at_size".
Definition _looks_first : ident := $"looks_first".
Definition _looks_in_loop : ident := $"looks_in_loop".
Definition _main : ident := $"main".
Definition _may_set : ident := $"may_set".
Definition _n : ident := $"n".
Definition _never_some : ident := $"never_some".
Definition _none : ident := $"none".
Definition _o : ident := $"o".
Definition _one_number : ident := $"one_number".
Definition _one_way : ident := $"one_way".
Definition _only_reads : ident := $"only_reads".
Definition _only_size : ident := $"only_size".
Definition _only_size_deeper : ident := $"only_size_deeper".
Definition _option : ident := $"option".
Definition _other_part : ident := $"other_part".
Definition _out : ident := $"out".
Definition _owns : ident := $"owns".
Definition _p : ident := $"p".
Definition _pair : ident := $"pair".
Definition _read_size : ident := $"read_size".
Definition _releases : ident := $"releases".
Definition _room : ident := $"room".
Definition _same : ident := $"same".
Definition _set_all : ident := $"set_all".
Definition _set_by_copy : ident := $"set_by_copy".
Definition _set_kept : ident := $"set_kept".
Definition _set_number : ident := $"set_number".
Definition _set_size : ident := $"set_size".
Definition _set_size_there : ident := $"set_size_there".
Definition _set_two : ident := $"set_two".
Definition _sets_the_rest : ident := $"sets_the_rest".
Definition _size : ident := $"size".
Definition _some : ident := $"some".
Definition _through_copy : ident := $"through_copy".
Definition _through_kept : ident := $"through_kept".
Definition _through_result : ident := $"through_result".
Definition _through_two : ident := $"through_two".
Definition _used : ident := $"used".
Definition _value : ident := $"value".
Definition _value_or : ident := $"value_or".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.

Definition v_kept := {|
  gvar_info := (tptr (Tstruct _buffer noattr));
  gvar_init := (Init_space 8 :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition f_set_size := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sassign
  (Efield
    (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
      (Tstruct _buffer noattr)) _size tint) (Etempvar _n tint))
|}.

Definition f_set_size_there := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Scall None
  (Evar _set_size (Tfunction ((tptr (Tstruct _buffer noattr)) :: tint :: nil)
                    tvoid cc_default))
  ((Etempvar _b (tptr (Tstruct _buffer noattr))) :: (Etempvar _n tint) ::
   nil))
|}.

Definition f_set_all := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign
    (Efield
      (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
        (Tstruct _buffer noattr)) _data (tptr tschar))
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sassign
      (Efield
        (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
          (Tstruct _buffer noattr)) _size tint)
      (Econst_int (Int.repr 0) tint))
    (Sassign
      (Efield
        (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
          (Tstruct _buffer noattr)) _used tint)
      (Econst_int (Int.repr 0) tint))))
|}.

Definition f_length := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sreturn (Some (Efield
                 (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                   (Tstruct _buffer noattr)) _size tint)))
|}.

Definition f_room := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sreturn (Some (Ebinop Osub
                 (Efield
                   (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                     (Tstruct _buffer noattr)) _size tint)
                 (Efield
                   (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                     (Tstruct _buffer noattr)) _used tint) tint)))
|}.

Definition f_read_size := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Olt (Etempvar _n tint) (Econst_int (Int.repr 0) tint)
                 tint)
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))
    Sskip)
  (Ssequence
    (Sassign
      (Efield
        (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
          (Tstruct _buffer noattr)) _size tint) (Etempvar _n tint))
    (Sreturn (Some (Econst_int (Int.repr 1) tint)))))
|}.

Definition f_set_number := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_out, (tptr tint)) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sassign (Ederef (Etempvar _out (tptr tint)) tint) (Etempvar _n tint))
|}.

Definition f_set_two := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _set_number (Tfunction ((tptr tint) :: tint :: nil) tvoid
                        cc_default))
    ((Eaddrof
       (Efield
         (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
           (Tstruct _buffer noattr)) _size tint) (tptr tint)) ::
     (Etempvar _n tint) :: nil))
  (Scall None
    (Evar _set_number (Tfunction ((tptr tint) :: tint :: nil) tvoid
                        cc_default))
    ((Eaddrof
       (Efield
         (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
           (Tstruct _buffer noattr)) _used tint) (tptr tint)) ::
     (Econst_int (Int.repr 0) tint) :: nil)))
|}.

Definition f_set_by_copy := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_c, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_body :=
(Ssequence
  (Sset _c (Etempvar _b (tptr (Tstruct _buffer noattr))))
  (Sassign
    (Efield
      (Ederef (Etempvar _c (tptr (Tstruct _buffer noattr)))
        (Tstruct _buffer noattr)) _used tint) (Econst_int (Int.repr 0) tint)))
|}.

Definition f_same := {|
  fn_return := (tptr (Tstruct _buffer noattr));
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sreturn (Some (Etempvar _b (tptr (Tstruct _buffer noattr)))))
|}.

Definition f_keep := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sassign (Evar _kept (tptr (Tstruct _buffer noattr)))
  (Etempvar _b (tptr (Tstruct _buffer noattr))))
|}.

Definition f_set_kept := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sassign
  (Efield
    (Ederef (Evar _kept (tptr (Tstruct _buffer noattr)))
      (Tstruct _buffer noattr)) _used tint) (Econst_int (Int.repr 1) tint))
|}.

Definition f_none := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_o, (tptr (Tstruct _option noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sassign
  (Efield
    (Ederef (Etempvar _o (tptr (Tstruct _option noattr)))
      (Tstruct _option noattr)) _has tint) (Econst_int (Int.repr 0) tint))
|}.

Definition f_some := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_o, (tptr (Tstruct _option noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign
    (Efield
      (Ederef (Etempvar _o (tptr (Tstruct _option noattr)))
        (Tstruct _option noattr)) _has tint) (Econst_int (Int.repr 1) tint))
  (Sassign
    (Efield
      (Ederef (Etempvar _o (tptr (Tstruct _option noattr)))
        (Tstruct _option noattr)) _value tint) (Etempvar _n tint)))
|}.

Definition f_is_some := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_o, (tptr (Tstruct _option noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sreturn (Some (Efield
                 (Ederef (Etempvar _o (tptr (Tstruct _option noattr)))
                   (Tstruct _option noattr)) _has tint)))
|}.

Definition f_value_or := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_o, (tptr (Tstruct _option noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sifthenelse (Efield
                 (Ederef (Etempvar _o (tptr (Tstruct _option noattr)))
                   (Tstruct _option noattr)) _has tint)
    (Sreturn (Some (Efield
                     (Ederef (Etempvar _o (tptr (Tstruct _option noattr)))
                       (Tstruct _option noattr)) _value tint)))
    Sskip)
  (Sreturn (Some (Etempvar _n tint))))
|}.

Definition f_sets_the_rest := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _set_size (Tfunction
                      ((tptr (Tstruct _buffer noattr)) :: tint :: nil) tvoid
                      cc_default))
    ((Eaddrof (Evar _b (Tstruct _buffer noattr))
       (tptr (Tstruct _buffer noattr))) :: (Etempvar _n tint) :: nil))
  (Ssequence
    (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _used tint)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Scall (Some _t'1)
        (Evar _room (Tfunction ((tptr (Tstruct _buffer noattr)) :: nil) tint
                      cc_default))
        ((Eaddrof (Evar _b (Tstruct _buffer noattr))
           (tptr (Tstruct _buffer noattr))) :: nil))
      (Sreturn (Some (Etempvar _t'1 tint))))))
|}.

Definition f_may_set := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _read_size (Tfunction
                         ((tptr (Tstruct _buffer noattr)) :: tint :: nil)
                         tint cc_default))
      ((Eaddrof (Evar _b (Tstruct _buffer noattr))
         (tptr (Tstruct _buffer noattr))) :: (Etempvar _n tint) :: nil))
    (Sifthenelse (Eunop Onotbool (Etempvar _t'1 tint) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip))
  (Sreturn (Some (Efield (Evar _b (Tstruct _buffer noattr)) _size tint))))
|}.

Definition f_through_two := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _set_two (Tfunction
                     ((tptr (Tstruct _buffer noattr)) :: tint :: nil) tvoid
                     cc_default))
    ((Eaddrof (Evar _b (Tstruct _buffer noattr))
       (tptr (Tstruct _buffer noattr))) :: (Etempvar _n tint) :: nil))
  (Sreturn (Some (Ebinop Oadd
                   (Efield (Evar _b (Tstruct _buffer noattr)) _size tint)
                   (Efield (Evar _b (Tstruct _buffer noattr)) _used tint)
                   tint))))
|}.

Definition f_through_copy := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _set_by_copy (Tfunction ((tptr (Tstruct _buffer noattr)) :: nil)
                         tvoid cc_default))
    ((Eaddrof (Evar _b (Tstruct _buffer noattr))
       (tptr (Tstruct _buffer noattr))) :: nil))
  (Sreturn (Some (Efield (Evar _b (Tstruct _buffer noattr)) _used tint))))
|}.

Definition f_through_result := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := ((_c, (tptr (Tstruct _buffer noattr))) ::
               (_t'1, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _same (Tfunction ((tptr (Tstruct _buffer noattr)) :: nil)
                    (tptr (Tstruct _buffer noattr)) cc_default))
      ((Eaddrof (Evar _b (Tstruct _buffer noattr))
         (tptr (Tstruct _buffer noattr))) :: nil))
    (Sset _c (Etempvar _t'1 (tptr (Tstruct _buffer noattr)))))
  (Ssequence
    (Sassign
      (Efield
        (Ederef (Etempvar _c (tptr (Tstruct _buffer noattr)))
          (Tstruct _buffer noattr)) _used tint)
      (Econst_int (Int.repr 2) tint))
    (Sreturn (Some (Efield (Evar _b (Tstruct _buffer noattr)) _used tint)))))
|}.

Definition f_through_kept := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _keep (Tfunction ((tptr (Tstruct _buffer noattr)) :: nil) tvoid
                  cc_default))
    ((Eaddrof (Evar _b (Tstruct _buffer noattr))
       (tptr (Tstruct _buffer noattr))) :: nil))
  (Ssequence
    (Scall None (Evar _set_kept (Tfunction nil tvoid cc_default)) nil)
    (Sreturn (Some (Efield (Evar _b (Tstruct _buffer noattr)) _used tint)))))
|}.

Definition f_looks_first := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_o, (Tstruct _option noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _none (Tfunction ((tptr (Tstruct _option noattr)) :: nil) tvoid
                  cc_default))
    ((Eaddrof (Evar _o (Tstruct _option noattr))
       (tptr (Tstruct _option noattr))) :: nil))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 1) tint) tint)
      (Scall None
        (Evar _some (Tfunction
                      ((tptr (Tstruct _option noattr)) :: tint :: nil) tvoid
                      cc_default))
        ((Eaddrof (Evar _o (Tstruct _option noattr))
           (tptr (Tstruct _option noattr))) :: (Etempvar _n tint) :: nil))
      Sskip)
    (Ssequence
      (Sifthenelse (Efield (Evar _o (Tstruct _option noattr)) _has tint)
        (Sreturn (Some (Efield (Evar _o (Tstruct _option noattr)) _value
                         tint)))
        Sskip)
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_asks_first := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_o, (Tstruct _option noattr)) :: nil);
  fn_temps := ((_t'2, tint) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _none (Tfunction ((tptr (Tstruct _option noattr)) :: nil) tvoid
                  cc_default))
    ((Eaddrof (Evar _o (Tstruct _option noattr))
       (tptr (Tstruct _option noattr))) :: nil))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 1) tint) tint)
      (Scall None
        (Evar _some (Tfunction
                      ((tptr (Tstruct _option noattr)) :: tint :: nil) tvoid
                      cc_default))
        ((Eaddrof (Evar _o (Tstruct _option noattr))
           (tptr (Tstruct _option noattr))) :: (Etempvar _n tint) :: nil))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'1)
          (Evar _is_some (Tfunction ((tptr (Tstruct _option noattr)) :: nil)
                           tint cc_default))
          ((Eaddrof (Evar _o (Tstruct _option noattr))
             (tptr (Tstruct _option noattr))) :: nil))
        (Sifthenelse (Etempvar _t'1 tint)
          (Sreturn (Some (Efield (Evar _o (Tstruct _option noattr)) _value
                           tint)))
          Sskip))
      (Ssequence
        (Scall (Some _t'2)
          (Evar _value_or (Tfunction
                            ((tptr (Tstruct _option noattr)) :: tint :: nil)
                            tint cc_default))
          ((Eaddrof (Evar _o (Tstruct _option noattr))
             (tptr (Tstruct _option noattr))) ::
           (Econst_int (Int.repr 2) tint) :: nil))
        (Sreturn (Some (Etempvar _t'2 tint)))))))
|}.

Definition f_looks_in_loop := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_o, (Tstruct _option noattr)) :: nil);
  fn_temps := ((_i, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _none (Tfunction ((tptr (Tstruct _option noattr)) :: nil) tvoid
                  cc_default))
    ((Eaddrof (Evar _o (Tstruct _option noattr))
       (tptr (Tstruct _option noattr))) :: nil))
  (Ssequence
    (Ssequence
      (Sset _i (Econst_int (Int.repr 0) tint))
      (Sloop
        (Ssequence
          (Sifthenelse (Ebinop Olt (Etempvar _i tint) (Etempvar _n tint)
                         tint)
            Sskip
            Sbreak)
          (Sifthenelse (Ebinop Oeq (Etempvar _i tint)
                         (Econst_int (Int.repr 2) tint) tint)
            (Scall None
              (Evar _some (Tfunction
                            ((tptr (Tstruct _option noattr)) :: tint :: nil)
                            tvoid cc_default))
              ((Eaddrof (Evar _o (Tstruct _option noattr))
                 (tptr (Tstruct _option noattr))) :: (Etempvar _i tint) ::
               nil))
            Sskip))
        (Sset _i
          (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
            tint))))
    (Ssequence
      (Sifthenelse (Eunop Onotbool
                     (Efield (Evar _o (Tstruct _option noattr)) _has tint)
                     tint)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))
        Sskip)
      (Sreturn (Some (Efield (Evar _o (Tstruct _option noattr)) _value tint))))))
|}.

Definition f_flag_here := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_o, (Tstruct _option noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _o (Tstruct _option noattr)) _has tint)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 1) tint) tint)
      (Ssequence
        (Sassign (Efield (Evar _o (Tstruct _option noattr)) _has tint)
          (Econst_int (Int.repr 1) tint))
        (Sassign (Efield (Evar _o (Tstruct _option noattr)) _value tint)
          (Etempvar _n tint)))
      Sskip)
    (Ssequence
      (Sifthenelse (Efield (Evar _o (Tstruct _option noattr)) _has tint)
        (Sreturn (Some (Efield (Evar _o (Tstruct _option noattr)) _value
                         tint)))
        Sskip)
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_both_parts := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_p, (Tstruct _pair noattr)) :: nil);
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _some (Tfunction ((tptr (Tstruct _option noattr)) :: tint :: nil)
                  tvoid cc_default))
    ((Eaddrof
       (Efield (Evar _p (Tstruct _pair noattr)) _a (Tstruct _option noattr))
       (tptr (Tstruct _option noattr))) :: (Etempvar _n tint) :: nil))
  (Ssequence
    (Scall None
      (Evar _none (Tfunction ((tptr (Tstruct _option noattr)) :: nil) tvoid
                    cc_default))
      ((Eaddrof
         (Efield (Evar _p (Tstruct _pair noattr)) _b
           (Tstruct _option noattr)) (tptr (Tstruct _option noattr))) :: nil))
    (Ssequence
      (Scall (Some _t'1)
        (Evar _value_or (Tfunction
                          ((tptr (Tstruct _option noattr)) :: tint :: nil)
                          tint cc_default))
        ((Eaddrof
           (Efield (Evar _p (Tstruct _pair noattr)) _b
             (Tstruct _option noattr)) (tptr (Tstruct _option noattr))) ::
         (Econst_int (Int.repr 1) tint) :: nil))
      (Sreturn (Some (Ebinop Oadd
                       (Efield
                         (Efield (Evar _p (Tstruct _pair noattr)) _a
                           (Tstruct _option noattr)) _value tint)
                       (Etempvar _t'1 tint) tint))))))
|}.

Definition f_owns := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar))
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Scall None
      (Evar _set_size (Tfunction
                        ((tptr (Tstruct _buffer noattr)) :: tint :: nil)
                        tvoid cc_default))
      ((Eaddrof (Evar _b (Tstruct _buffer noattr))
         (tptr (Tstruct _buffer noattr))) :: (Etempvar _n tint) :: nil))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar)) ::
         nil))
      (Sreturn (Some (Efield (Evar _b (Tstruct _buffer noattr)) _size tint))))))
|}.

Definition f_only_size := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _set_size (Tfunction
                      ((tptr (Tstruct _buffer noattr)) :: tint :: nil) tvoid
                      cc_default))
    ((Eaddrof (Evar _b (Tstruct _buffer noattr))
       (tptr (Tstruct _buffer noattr))) :: (Etempvar _n tint) :: nil))
  (Sreturn (Some (Efield (Evar _b (Tstruct _buffer noattr)) _used tint))))
|}.

Definition f_only_size_deeper := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _set_size_there (Tfunction
                            ((tptr (Tstruct _buffer noattr)) :: tint :: nil)
                            tvoid cc_default))
    ((Eaddrof (Evar _b (Tstruct _buffer noattr))
       (tptr (Tstruct _buffer noattr))) :: (Etempvar _n tint) :: nil))
  (Sreturn (Some (Efield (Evar _b (Tstruct _buffer noattr)) _used tint))))
|}.

Definition f_only_reads := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _size tint)
    (Etempvar _n tint))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _length (Tfunction ((tptr (Tstruct _buffer noattr)) :: nil)
                        tint cc_default))
        ((Eaddrof (Evar _b (Tstruct _buffer noattr))
           (tptr (Tstruct _buffer noattr))) :: nil))
      (Sifthenelse (Ebinop Ogt (Etempvar _t'1 tint)
                     (Econst_int (Int.repr 3) tint) tint)
        (Sreturn (Some (Efield (Evar _b (Tstruct _buffer noattr)) _used tint)))
        Sskip))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_asks_room := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _set_size (Tfunction
                      ((tptr (Tstruct _buffer noattr)) :: tint :: nil) tvoid
                      cc_default))
    ((Eaddrof (Evar _b (Tstruct _buffer noattr))
       (tptr (Tstruct _buffer noattr))) :: (Etempvar _n tint) :: nil))
  (Ssequence
    (Scall (Some _t'1)
      (Evar _room (Tfunction ((tptr (Tstruct _buffer noattr)) :: nil) tint
                    cc_default))
      ((Eaddrof (Evar _b (Tstruct _buffer noattr))
         (tptr (Tstruct _buffer noattr))) :: nil))
    (Sreturn (Some (Etempvar _t'1 tint)))))
|}.

Definition f_one_number := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _set_number (Tfunction ((tptr tint) :: tint :: nil) tvoid
                        cc_default))
    ((Eaddrof (Efield (Evar _b (Tstruct _buffer noattr)) _size tint)
       (tptr tint)) :: (Etempvar _n tint) :: nil))
  (Sreturn (Some (Efield (Evar _b (Tstruct _buffer noattr)) _used tint))))
|}.

Definition f_never_some := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_o, (Tstruct _option noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _none (Tfunction ((tptr (Tstruct _option noattr)) :: nil) tvoid
                  cc_default))
    ((Eaddrof (Evar _o (Tstruct _option noattr))
       (tptr (Tstruct _option noattr))) :: nil))
  (Sreturn (Some (Efield (Evar _o (Tstruct _option noattr)) _value tint))))
|}.

Definition f_other_part := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_p, (Tstruct _pair noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _some (Tfunction ((tptr (Tstruct _option noattr)) :: tint :: nil)
                  tvoid cc_default))
    ((Eaddrof
       (Efield (Evar _p (Tstruct _pair noattr)) _a (Tstruct _option noattr))
       (tptr (Tstruct _option noattr))) :: (Etempvar _n tint) :: nil))
  (Ssequence
    (Sassign
      (Efield
        (Efield (Evar _p (Tstruct _pair noattr)) _b (Tstruct _option noattr))
        _has tint) (Econst_int (Int.repr 1) tint))
    (Sreturn (Some (Efield
                     (Efield (Evar _p (Tstruct _pair noattr)) _b
                       (Tstruct _option noattr)) _value tint)))))
|}.

Definition f_one_way := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 3) tint)
                 tint)
    (Scall None
      (Evar _set_all (Tfunction ((tptr (Tstruct _buffer noattr)) :: nil)
                       tvoid cc_default))
      ((Eaddrof (Evar _b (Tstruct _buffer noattr))
         (tptr (Tstruct _buffer noattr))) :: nil))
    (Scall None
      (Evar _set_size (Tfunction
                        ((tptr (Tstruct _buffer noattr)) :: tint :: nil)
                        tvoid cc_default))
      ((Eaddrof (Evar _b (Tstruct _buffer noattr))
         (tptr (Tstruct _buffer noattr))) :: (Etempvar _n tint) :: nil)))
  (Sreturn (Some (Efield (Evar _b (Tstruct _buffer noattr)) _used tint))))
|}.

Definition f_releases := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _set_size (Tfunction
                      ((tptr (Tstruct _buffer noattr)) :: tint :: nil) tvoid
                      cc_default))
    ((Eaddrof (Evar _b (Tstruct _buffer noattr))
       (tptr (Tstruct _buffer noattr))) :: (Etempvar _n tint) :: nil))
  (Ssequence
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar)) ::
       nil))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_main := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_i, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Ssequence
      (Sset _i (Econst_int (Int.repr 0) tint))
      (Sloop
        (Ssequence
          (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                         (Econst_int (Int.repr 4) tint) tint)
            Sskip
            Sbreak)
          (Ssequence
            (Scall None
              (Evar _sets_the_rest (Tfunction (tint :: nil) tint cc_default))
              ((Etempvar _i tint) :: nil))
            (Ssequence
              (Scall None
                (Evar _may_set (Tfunction (tint :: nil) tint cc_default))
                ((Etempvar _i tint) :: nil))
              (Ssequence
                (Scall None
                  (Evar _through_two (Tfunction (tint :: nil) tint
                                       cc_default))
                  ((Etempvar _i tint) :: nil))
                (Ssequence
                  (Scall None
                    (Evar _through_copy (Tfunction nil tint cc_default)) nil)
                  (Ssequence
                    (Scall None
                      (Evar _through_result (Tfunction nil tint cc_default))
                      nil)
                    (Ssequence
                      (Scall None
                        (Evar _through_kept (Tfunction nil tint cc_default))
                        nil)
                      (Ssequence
                        (Scall None
                          (Evar _looks_first (Tfunction (tint :: nil) tint
                                               cc_default))
                          ((Etempvar _i tint) :: nil))
                        (Ssequence
                          (Scall None
                            (Evar _asks_first (Tfunction (tint :: nil) tint
                                                cc_default))
                            ((Etempvar _i tint) :: nil))
                          (Ssequence
                            (Scall None
                              (Evar _looks_in_loop (Tfunction (tint :: nil)
                                                     tint cc_default))
                              ((Etempvar _i tint) :: nil))
                            (Ssequence
                              (Scall None
                                (Evar _flag_here (Tfunction (tint :: nil)
                                                   tint cc_default))
                                ((Etempvar _i tint) :: nil))
                              (Ssequence
                                (Scall None
                                  (Evar _both_parts (Tfunction (tint :: nil)
                                                      tint cc_default))
                                  ((Etempvar _i tint) :: nil))
                                (Scall None
                                  (Evar _owns (Tfunction (tint :: nil) tint
                                                cc_default))
                                  ((Etempvar _i tint) :: nil))))))))))))))
        (Sset _i
          (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
            tint))))
    (Sreturn (Some (Econst_int (Int.repr 0) tint))))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition f_looks_at_size := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _size tint)
    (Etempvar _n tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 3) tint) tint)
      (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _used tint)
        (Econst_int (Int.repr 1) tint))
      Sskip)
    (Ssequence
      (Sifthenelse (Ebinop Ogt
                     (Efield (Evar _b (Tstruct _buffer noattr)) _size tint)
                     (Econst_int (Int.repr 5) tint) tint)
        (Sreturn (Some (Econst_int (Int.repr 1) tint)))
        Sskip)
      (Sreturn (Some (Efield (Evar _b (Tstruct _buffer noattr)) _used tint))))))
|}.

Definition composites : list composite_definition :=
(Composite _buffer Struct
   (Member_plain _data (tptr tschar) :: Member_plain _size tint ::
    Member_plain _used tint :: nil)
   noattr ::
 Composite _option Struct
   (Member_plain _has tint :: Member_plain _value tint :: nil)
   noattr ::
 Composite _pair Struct
   (Member_plain _a (Tstruct _option noattr) ::
    Member_plain _b (Tstruct _option noattr) :: nil)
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
 (_free, Gfun(External EF_free ((tptr tvoid) :: nil) tvoid cc_default)) ::
 (_kept, Gvar v_kept) :: (_set_size, Gfun(Internal f_set_size)) ::
 (_set_size_there, Gfun(Internal f_set_size_there)) ::
 (_set_all, Gfun(Internal f_set_all)) ::
 (_length, Gfun(Internal f_length)) :: (_room, Gfun(Internal f_room)) ::
 (_read_size, Gfun(Internal f_read_size)) ::
 (_set_number, Gfun(Internal f_set_number)) ::
 (_set_two, Gfun(Internal f_set_two)) ::
 (_set_by_copy, Gfun(Internal f_set_by_copy)) ::
 (_same, Gfun(Internal f_same)) :: (_keep, Gfun(Internal f_keep)) ::
 (_set_kept, Gfun(Internal f_set_kept)) :: (_none, Gfun(Internal f_none)) ::
 (_some, Gfun(Internal f_some)) :: (_is_some, Gfun(Internal f_is_some)) ::
 (_value_or, Gfun(Internal f_value_or)) ::
 (_sets_the_rest, Gfun(Internal f_sets_the_rest)) ::
 (_may_set, Gfun(Internal f_may_set)) ::
 (_through_two, Gfun(Internal f_through_two)) ::
 (_through_copy, Gfun(Internal f_through_copy)) ::
 (_through_result, Gfun(Internal f_through_result)) ::
 (_through_kept, Gfun(Internal f_through_kept)) ::
 (_looks_first, Gfun(Internal f_looks_first)) ::
 (_asks_first, Gfun(Internal f_asks_first)) ::
 (_looks_in_loop, Gfun(Internal f_looks_in_loop)) ::
 (_flag_here, Gfun(Internal f_flag_here)) ::
 (_both_parts, Gfun(Internal f_both_parts)) ::
 (_owns, Gfun(Internal f_owns)) ::
 (_only_size, Gfun(Internal f_only_size)) ::
 (_only_size_deeper, Gfun(Internal f_only_size_deeper)) ::
 (_only_reads, Gfun(Internal f_only_reads)) ::
 (_asks_room, Gfun(Internal f_asks_room)) ::
 (_one_number, Gfun(Internal f_one_number)) ::
 (_never_some, Gfun(Internal f_never_some)) ::
 (_other_part, Gfun(Internal f_other_part)) ::
 (_one_way, Gfun(Internal f_one_way)) ::
 (_releases, Gfun(Internal f_releases)) :: (_main, Gfun(Internal f_main)) ::
 (_looks_at_size, Gfun(Internal f_looks_at_size)) :: nil).

Definition public_idents : list ident :=
(_looks_at_size :: _main :: _releases :: _one_way :: _other_part ::
 _never_some :: _one_number :: _asks_room :: _only_reads ::
 _only_size_deeper :: _only_size :: _owns :: _both_parts :: _flag_here ::
 _looks_in_loop :: _asks_first :: _looks_first :: _through_kept ::
 _through_result :: _through_copy :: _through_two :: _may_set ::
 _sets_the_rest :: _value_or :: _is_some :: _some :: _none :: _set_kept ::
 _keep :: _same :: _set_by_copy :: _set_two :: _set_number :: _read_size ::
 _room :: _length :: _set_all :: _set_size_there :: _set_size :: _kept ::
 _free :: ___builtin_debug :: ___builtin_write32_reversed ::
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


