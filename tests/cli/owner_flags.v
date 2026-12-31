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
  Definition source_file := "owner_flags.c".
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
Definition _b : ident := $"b".
Definition _bits : ident := $"bits".
Definition _data : ident := $"data".
Definition _end : ident := $"end".
Definition _flag : ident := $"flag".
Definition _flag_bit : ident := $"flag_bit".
Definition _flag_bool : ident := $"flag_bool".
Definition _flag_cleared : ident := $"flag_cleared".
Definition _flag_failed : ident := $"flag_failed".
Definition _flag_first : ident := $"flag_first".
Definition _flag_inner : ident := $"flag_inner".
Definition _flag_kind : ident := $"flag_kind".
Definition _flag_label : ident := $"flag_label".
Definition _flag_loop : ident := $"flag_loop".
Definition _flag_pointer : ident := $"flag_pointer".
Definition _flag_states : ident := $"flag_states".
Definition _flag_switch : ident := $"flag_switch".
Definition _flag_written : ident := $"flag_written".
Definition _free : ident := $"free".
Definition _h : ident := $"h".
Definition _i : ident := $"i".
Definition _in : ident := $"in".
Definition _kind : ident := $"kind".
Definition _leak_cleared : ident := $"leak_cleared".
Definition _leak_not_set : ident := $"leak_not_set".
Definition _leak_other_kind : ident := $"leak_other_kind".
Definition _leak_too_large : ident := $"leak_too_large".
Definition _leak_turned : ident := $"leak_turned".
Definition _leak_twice : ident := $"leak_twice".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _n : ident := $"n".
Definition _number : ident := $"number".
Definition _o : ident := $"o".
Definition _outer : ident := $"outer".
Definition _owns : ident := $"owns".
Definition _p : ident := $"p".
Definition _s : ident := $"s".
Definition _size : ident := $"size".
Definition _small : ident := $"small".
Definition _state : ident := $"state".
Definition _strict : ident := $"strict".
Definition _t : ident := $"t".
Definition _text : ident := $"text".
Definition _v : ident := $"v".
Definition _value : ident := $"value".
Definition _view : ident := $"view".
Definition _t'1 : ident := 128%positive.

Definition f_flag := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 4) tint) :: nil))
          (Sassign
            (Efield (Evar _h (Tstruct _view noattr)) _data (tptr tschar))
            (Etempvar _t'1 (tptr tvoid))))
        (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
          (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sifthenelse (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield (Evar _h (Tstruct _view noattr)) _data (tptr tschar)) ::
           nil))
        Sskip)
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_flag_first := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
          (Econst_int (Int.repr 1) tint))
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 4) tint) :: nil))
          (Sassign
            (Efield (Evar _h (Tstruct _view noattr)) _data (tptr tschar))
            (Etempvar _t'1 (tptr tvoid)))))
      Sskip)
    (Ssequence
      (Sifthenelse (Eunop Onotbool
                     (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
                     tint)
        (Sreturn (Some (Econst_int (Int.repr 1) tint)))
        Sskip)
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield (Evar _h (Tstruct _view noattr)) _data (tptr tschar)) ::
           nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_flag_failed := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _view noattr)) _data (tptr tschar))
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                     (Econst_int (Int.repr 2) tint) tint)
        (Ssequence
          (Ssequence
            (Scall (Some _t'1)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default))
              ((Econst_int (Int.repr 4) tint) :: nil))
            (Sassign
              (Efield (Evar _h (Tstruct _view noattr)) _data (tptr tschar))
              (Etempvar _t'1 (tptr tvoid))))
          (Ssequence
            (Sifthenelse (Eunop Onotbool
                           (Efield (Evar _h (Tstruct _view noattr)) _data
                             (tptr tschar)) tint)
              (Sreturn (Some (Econst_int (Int.repr 1) tint)))
              Sskip)
            (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
              (Econst_int (Int.repr 1) tint))))
        Sskip)
      (Ssequence
        (Sifthenelse (Ebinop Oeq
                       (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
                       (Econst_int (Int.repr 1) tint) tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _view noattr)) _data (tptr tschar)) ::
             nil))
          Sskip)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_flag_bool := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _strict noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _strict noattr)) _owns tbool)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 4) tint) :: nil))
          (Sassign
            (Efield (Evar _h (Tstruct _strict noattr)) _data (tptr tschar))
            (Etempvar _t'1 (tptr tvoid))))
        (Sassign (Efield (Evar _h (Tstruct _strict noattr)) _owns tbool)
          (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sifthenelse (Efield (Evar _h (Tstruct _strict noattr)) _owns tbool)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield (Evar _h (Tstruct _strict noattr)) _data (tptr tschar)) ::
           nil))
        Sskip)
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_flag_states := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _small noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _small noattr)) _state tschar)
    (Eunop Oneg (Econst_int (Int.repr 1) tint) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 4) tint) :: nil))
          (Sassign
            (Efield (Evar _h (Tstruct _small noattr)) _data (tptr tschar))
            (Etempvar _t'1 (tptr tvoid))))
        (Sassign (Efield (Evar _h (Tstruct _small noattr)) _state tschar)
          (Econst_int (Int.repr 3) tint)))
      Sskip)
    (Ssequence
      (Sifthenelse (Ebinop Ogt
                     (Efield (Evar _h (Tstruct _small noattr)) _state tschar)
                     (Econst_int (Int.repr 0) tint) tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield (Evar _h (Tstruct _small noattr)) _data (tptr tschar)) ::
           nil))
        Sskip)
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_flag_kind := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_v, (Tstruct _value noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _v (Tstruct _value noattr)) _kind tint)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Sassign (Efield (Evar _v (Tstruct _value noattr)) _kind tint)
          (Econst_int (Int.repr 1) tint))
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 4) tint) :: nil))
          (Sassign
            (Efield (Evar _v (Tstruct _value noattr)) _text (tptr tschar))
            (Etempvar _t'1 (tptr tvoid)))))
      Sskip)
    (Ssequence
      (Sifthenelse (Ebinop Oeq
                     (Efield (Evar _v (Tstruct _value noattr)) _kind tint)
                     (Econst_int (Int.repr 1) tint) tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield (Evar _v (Tstruct _value noattr)) _text (tptr tschar)) ::
           nil))
        Sskip)
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_flag_switch := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_v, (Tstruct _value noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _v (Tstruct _value noattr)) _kind tint)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Sassign (Efield (Evar _v (Tstruct _value noattr)) _kind tint)
          (Econst_int (Int.repr 1) tint))
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 4) tint) :: nil))
          (Sassign
            (Efield (Evar _v (Tstruct _value noattr)) _text (tptr tschar))
            (Etempvar _t'1 (tptr tvoid)))))
      Sskip)
    (Ssequence
      (Sswitch (Efield (Evar _v (Tstruct _value noattr)) _kind tint)
        (LScons (Some 0)
          Sbreak
          (LScons (Some 1)
            (Ssequence
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Efield (Evar _v (Tstruct _value noattr)) _text
                   (tptr tschar)) :: nil))
              Sbreak)
            (LScons None Sbreak LSnil))))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_flag_inner := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_o, (Tstruct _outer noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign
    (Efield
      (Efield (Evar _o (Tstruct _outer noattr)) _in (Tstruct _view noattr))
      _owns tint) (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 4) tint) :: nil))
          (Sassign
            (Efield
              (Efield (Evar _o (Tstruct _outer noattr)) _in
                (Tstruct _view noattr)) _data (tptr tschar))
            (Etempvar _t'1 (tptr tvoid))))
        (Sassign
          (Efield
            (Efield (Evar _o (Tstruct _outer noattr)) _in
              (Tstruct _view noattr)) _owns tint)
          (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sassign (Efield (Evar _o (Tstruct _outer noattr)) _size tint)
        (Etempvar _n tint))
      (Ssequence
        (Sifthenelse (Efield
                       (Efield (Evar _o (Tstruct _outer noattr)) _in
                         (Tstruct _view noattr)) _owns tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield
               (Efield (Evar _o (Tstruct _outer noattr)) _in
                 (Tstruct _view noattr)) _data (tptr tschar)) :: nil))
          Sskip)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_flag_pointer := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _view noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign
    (Efield
      (Ederef (Etempvar _s (tptr (Tstruct _view noattr)))
        (Tstruct _view noattr)) _owns tint) (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 4) tint) :: nil))
          (Sset _p (Etempvar _t'1 (tptr tvoid))))
        (Sassign
          (Efield
            (Ederef (Etempvar _s (tptr (Tstruct _view noattr)))
              (Tstruct _view noattr)) _owns tint)
          (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sifthenelse (Efield
                     (Ederef (Etempvar _s (tptr (Tstruct _view noattr)))
                       (Tstruct _view noattr)) _owns tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))
        Sskip)
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_flag_cleared := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 4) tint) :: nil))
    (Sassign (Efield (Evar _h (Tstruct _view noattr)) _data (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
      (Econst_int (Int.repr 1) tint))
    (Ssequence
      (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                     (Econst_int (Int.repr 2) tint) tint)
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _view noattr)) _data (tptr tschar)) ::
             nil))
          (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
            (Econst_int (Int.repr 0) tint)))
        Sskip)
      (Ssequence
        (Sifthenelse (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _view noattr)) _data (tptr tschar)) ::
             nil))
          Sskip)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_flag_loop := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := ((_i, tint) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Sset _i (Econst_int (Int.repr 0) tint))
    (Sloop
      (Ssequence
        (Sifthenelse (Ebinop Olt (Etempvar _i tint) (Etempvar _n tint) tint)
          Sskip
          Sbreak)
        (Ssequence
          (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
            (Econst_int (Int.repr 0) tint))
          (Ssequence
            (Sifthenelse (Ebinop Ogt (Etempvar _i tint)
                           (Econst_int (Int.repr 2) tint) tint)
              (Ssequence
                (Ssequence
                  (Scall (Some _t'1)
                    (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                                    cc_default))
                    ((Econst_int (Int.repr 4) tint) :: nil))
                  (Sassign
                    (Efield (Evar _h (Tstruct _view noattr)) _data
                      (tptr tschar)) (Etempvar _t'1 (tptr tvoid))))
                (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
                  (Econst_int (Int.repr 1) tint)))
              Sskip)
            (Sifthenelse (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Efield (Evar _h (Tstruct _view noattr)) _data
                   (tptr tschar)) :: nil))
              Sskip))))
      (Sset _i
        (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint) tint))))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition f_flag_label := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Ebinop Olt (Etempvar _n tint)
                   (Econst_int (Int.repr 0) tint) tint)
      (Sgoto _end)
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 4) tint) :: nil))
        (Sassign
          (Efield (Evar _h (Tstruct _view noattr)) _data (tptr tschar))
          (Etempvar _t'1 (tptr tvoid))))
      (Ssequence
        (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
          (Econst_int (Int.repr 1) tint))
        (Ssequence
          (Slabel _end
            (Sifthenelse (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Efield (Evar _h (Tstruct _view noattr)) _data
                   (tptr tschar)) :: nil))
              Sskip))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_flag_bit := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _bits noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _bits noattr)) _owns tint)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 4) tint) :: nil))
          (Sassign
            (Efield (Evar _h (Tstruct _bits noattr)) _data (tptr tschar))
            (Etempvar _t'1 (tptr tvoid))))
        (Sassign (Efield (Evar _h (Tstruct _bits noattr)) _owns tint)
          (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sifthenelse (Efield (Evar _h (Tstruct _bits noattr)) _owns tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield (Evar _h (Tstruct _bits noattr)) _data (tptr tschar)) ::
           nil))
        Sskip)
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_flag_written := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _view noattr)) :: (_b, (tarray tschar 8)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _view noattr)) _data (tptr tschar))
    (Evar _b (tarray tschar 8)))
  (Ssequence
    (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                     (Econst_int (Int.repr 8) tint) tint)
        (Ssequence
          (Ssequence
            (Scall (Some _t'1)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default)) ((Etempvar _n tint) :: nil))
            (Sassign
              (Efield (Evar _h (Tstruct _view noattr)) _data (tptr tschar))
              (Etempvar _t'1 (tptr tvoid))))
          (Ssequence
            (Sifthenelse (Eunop Onotbool
                           (Efield (Evar _h (Tstruct _view noattr)) _data
                             (tptr tschar)) tint)
              (Sreturn (Some (Econst_int (Int.repr 1) tint)))
              Sskip)
            (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
              (Econst_int (Int.repr 1) tint))))
        Sskip)
      (Ssequence
        (Sassign
          (Ederef
            (Ebinop Oadd
              (Efield (Evar _h (Tstruct _view noattr)) _data (tptr tschar))
              (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
          (Econst_int (Int.repr 1) tint))
        (Ssequence
          (Sifthenelse (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Efield (Evar _h (Tstruct _view noattr)) _data (tptr tschar)) ::
               nil))
            Sskip)
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_leak_not_set := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 4) tint) :: nil))
        (Sassign
          (Efield (Evar _h (Tstruct _view noattr)) _data (tptr tschar))
          (Etempvar _t'1 (tptr tvoid))))
      Sskip)
    (Ssequence
      (Sifthenelse (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield (Evar _h (Tstruct _view noattr)) _data (tptr tschar)) ::
           nil))
        Sskip)
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_leak_turned := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _view noattr)) _data (tptr tschar))
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                     (Econst_int (Int.repr 2) tint) tint)
        (Ssequence
          (Ssequence
            (Scall (Some _t'1)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default))
              ((Econst_int (Int.repr 4) tint) :: nil))
            (Sassign
              (Efield (Evar _h (Tstruct _view noattr)) _data (tptr tschar))
              (Etempvar _t'1 (tptr tvoid))))
          (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
            (Econst_int (Int.repr 1) tint)))
        Sskip)
      (Ssequence
        (Sifthenelse (Eunop Onotbool
                       (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
                       tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _view noattr)) _data (tptr tschar)) ::
             nil))
          Sskip)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_leak_cleared := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 4) tint) :: nil))
          (Sassign
            (Efield (Evar _h (Tstruct _view noattr)) _data (tptr tschar))
            (Etempvar _t'1 (tptr tvoid))))
        (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
          (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
        (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Sifthenelse (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _view noattr)) _data (tptr tschar)) ::
             nil))
          Sskip)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_leak_too_large := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _small noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _small noattr)) _state tschar)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 4) tint) :: nil))
          (Sassign
            (Efield (Evar _h (Tstruct _small noattr)) _data (tptr tschar))
            (Etempvar _t'1 (tptr tvoid))))
        (Sassign (Efield (Evar _h (Tstruct _small noattr)) _state tschar)
          (Econst_int (Int.repr 256) tint)))
      Sskip)
    (Ssequence
      (Sifthenelse (Efield (Evar _h (Tstruct _small noattr)) _state tschar)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield (Evar _h (Tstruct _small noattr)) _data (tptr tschar)) ::
           nil))
        Sskip)
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_leak_other_kind := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_v, (Tstruct _value noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _v (Tstruct _value noattr)) _kind tint)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Sassign (Efield (Evar _v (Tstruct _value noattr)) _kind tint)
          (Econst_int (Int.repr 1) tint))
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 4) tint) :: nil))
          (Sassign
            (Efield (Evar _v (Tstruct _value noattr)) _text (tptr tschar))
            (Etempvar _t'1 (tptr tvoid)))))
      Sskip)
    (Ssequence
      (Sifthenelse (Ebinop Oeq
                     (Efield (Evar _v (Tstruct _value noattr)) _kind tint)
                     (Econst_int (Int.repr 2) tint) tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield (Evar _v (Tstruct _value noattr)) _text (tptr tschar)) ::
           nil))
        Sskip)
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_leak_twice := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _view noattr))) ::
                (_t, (tptr (Tstruct _view noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _p (Ecast (Econst_int (Int.repr 0) tint) (tptr tschar)))
  (Ssequence
    (Sassign
      (Efield
        (Ederef (Etempvar _s (tptr (Tstruct _view noattr)))
          (Tstruct _view noattr)) _owns tint) (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                     (Econst_int (Int.repr 2) tint) tint)
        (Ssequence
          (Ssequence
            (Scall (Some _t'1)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default))
              ((Econst_int (Int.repr 4) tint) :: nil))
            (Sset _p (Etempvar _t'1 (tptr tvoid))))
          (Sassign
            (Efield
              (Ederef (Etempvar _s (tptr (Tstruct _view noattr)))
                (Tstruct _view noattr)) _owns tint)
            (Econst_int (Int.repr 1) tint)))
        Sskip)
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _t (tptr (Tstruct _view noattr)))
              (Tstruct _view noattr)) _owns tint)
          (Econst_int (Int.repr 0) tint))
        (Ssequence
          (Sifthenelse (Efield
                         (Ederef (Etempvar _s (tptr (Tstruct _view noattr)))
                           (Tstruct _view noattr)) _owns tint)
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _p (tptr tschar)) :: nil))
            Sskip)
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition composites : list composite_definition :=
(Composite _view Struct
   (Member_plain _data (tptr tschar) :: Member_plain _owns tint :: nil)
   noattr ::
 Composite _strict Struct
   (Member_plain _data (tptr tschar) :: Member_plain _owns tbool :: nil)
   noattr ::
 Composite _small Struct
   (Member_plain _data (tptr tschar) :: Member_plain _state tschar :: nil)
   noattr ::
 Composite _value Struct
   (Member_plain _kind tint :: Member_plain _text (tptr tschar) ::
    Member_plain _number tint :: nil)
   noattr ::
 Composite _outer Struct
   (Member_plain _size tint :: Member_plain _in (Tstruct _view noattr) ::
    nil)
   noattr ::
 Composite _bits Struct
   (Member_plain _data (tptr tschar) ::
    Member_bitfield _owns I32 Unsigned noattr 1 false :: nil)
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
 (_flag, Gfun(Internal f_flag)) ::
 (_flag_first, Gfun(Internal f_flag_first)) ::
 (_flag_failed, Gfun(Internal f_flag_failed)) ::
 (_flag_bool, Gfun(Internal f_flag_bool)) ::
 (_flag_states, Gfun(Internal f_flag_states)) ::
 (_flag_kind, Gfun(Internal f_flag_kind)) ::
 (_flag_switch, Gfun(Internal f_flag_switch)) ::
 (_flag_inner, Gfun(Internal f_flag_inner)) ::
 (_flag_pointer, Gfun(Internal f_flag_pointer)) ::
 (_flag_cleared, Gfun(Internal f_flag_cleared)) ::
 (_flag_loop, Gfun(Internal f_flag_loop)) ::
 (_flag_label, Gfun(Internal f_flag_label)) ::
 (_flag_bit, Gfun(Internal f_flag_bit)) ::
 (_flag_written, Gfun(Internal f_flag_written)) ::
 (_leak_not_set, Gfun(Internal f_leak_not_set)) ::
 (_leak_turned, Gfun(Internal f_leak_turned)) ::
 (_leak_cleared, Gfun(Internal f_leak_cleared)) ::
 (_leak_too_large, Gfun(Internal f_leak_too_large)) ::
 (_leak_other_kind, Gfun(Internal f_leak_other_kind)) ::
 (_leak_twice, Gfun(Internal f_leak_twice)) :: nil).

Definition public_idents : list ident :=
(_leak_twice :: _leak_other_kind :: _leak_too_large :: _leak_cleared ::
 _leak_turned :: _leak_not_set :: _flag_written :: _flag_bit ::
 _flag_label :: _flag_loop :: _flag_cleared :: _flag_pointer ::
 _flag_inner :: _flag_switch :: _flag_kind :: _flag_states :: _flag_bool ::
 _flag_failed :: _flag_first :: _flag :: _free :: _malloc ::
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


