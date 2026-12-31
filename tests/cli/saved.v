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
  Definition source_file := "saved.c".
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
Definition _after_free : ident := $"after_free".
Definition _both : ident := $"both".
Definition _bytes : ident := $"bytes".
Definition _calls_between : ident := $"calls_between".
Definition _cap : ident := $"cap".
Definition _change : ident := $"change".
Definition _changed_by_call : ident := $"changed_by_call".
Definition _count : ident := $"count".
Definition _deep : ident := $"deep".
Definition _field_sum : ident := $"field_sum".
Definition _field_sum_changed : ident := $"field_sum_changed".
Definition _first : ident := $"first".
Definition _flag : ident := $"flag".
Definition _free : ident := $"free".
Definition _i : ident := $"i".
Definition _in : ident := $"in".
Definition _inner : ident := $"inner".
Definition _item : ident := $"item".
Definition _len : ident := $"len".
Definition _look : ident := $"look".
Definition _loop_with_field : ident := $"loop_with_field".
Definition _main : ident := $"main".
Definition _make : ident := $"make".
Definition _malloc : ident := $"malloc".
Definition _n : ident := $"n".
Definition _next : ident := $"next".
Definition _number : ident := $"number".
Definition _on : ident := $"on".
Definition _only_first : ident := $"only_first".
Definition _opposite_field : ident := $"opposite_field".
Definition _other : ident := $"other".
Definition _other_bit : ident := $"other_bit".
Definition _other_field : ident := $"other_field".
Definition _other_global : ident := $"other_global".
Definition _other_item : ident := $"other_item".
Definition _other_next : ident := $"other_next".
Definition _p : ident := $"p".
Definition _q : ident := $"q".
Definition _r : ident := $"r".
Definition _ready : ident := $"ready".
Definition _s : ident := $"s".
Definition _same_bytes : ident := $"same_bytes".
Definition _same_field : ident := $"same_field".
Definition _same_length : ident := $"same_length".
Definition _second : ident := $"second".
Definition _set_between : ident := $"set_between".
Definition _set_by_pointer : ident := $"set_by_pointer".
Definition _t : ident := $"t".
Definition _through_pointer : ident := $"through_pointer".
Definition _two_fields : ident := $"two_fields".
Definition _u : ident := $"u".
Definition _unknown_call : ident := $"unknown_call".
Definition _writes_to_new : ident := $"writes_to_new".
Definition _writes_to_old : ident := $"writes_to_old".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.

Definition v_on := {|
  gvar_info := tint;
  gvar_init := (Init_space 4 :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition v_count := {|
  gvar_info := tint;
  gvar_init := (Init_space 4 :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition f_look := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _item noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sreturn (Some (Ebinop Oadd
                 (Efield
                   (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                     (Tstruct _item noattr)) _ready tint)
                 (Econst_int (Int.repr 1) tint) tint)))
|}.

Definition f_change := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _item noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sassign
  (Efield
    (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
      (Tstruct _item noattr)) _ready tint) (Econst_int (Int.repr 0) tint))
|}.

Definition f_make := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_q, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 1) tint) :: nil))
    (Sset _q (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _q (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Sassign
        (Ederef
          (Ebinop Oadd (Etempvar _q (tptr tschar))
            (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
        (Ecast (Etempvar _n tint) tschar))
      (Sreturn (Some (Etempvar _q (tptr tschar)))))))
|}.

Definition f_same_field := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _item noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Efield
                 (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                   (Tstruct _item noattr)) _ready tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Sifthenelse (Efield
                 (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                   (Tstruct _item noattr)) _ready tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_same_length := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _item noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt
                 (Efield
                   (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                     (Tstruct _item noattr)) _len tulong)
                 (Econst_int (Int.repr 5) tint) tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Sifthenelse (Ebinop Ole
                   (Efield
                     (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                       (Tstruct _item noattr)) _len tulong)
                   (Econst_int (Int.repr 5) tint) tint)
      (Sreturn None)
      Sskip)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))))
|}.

Definition f_two_fields := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _item noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'3, tint) :: (_t'2, tint) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Sifthenelse (Efield
                   (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                     (Tstruct _item noattr)) _ready tint)
      (Sset _t'2
        (Ecast
          (Efield
            (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
              (Tstruct _item noattr)) _len tulong) tbool))
      (Sset _t'2 (Econst_int (Int.repr 0) tint)))
    (Sifthenelse (Etempvar _t'2 tint)
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 10) tint) :: nil))
        (Sset _p (Etempvar _t'1 (tptr tvoid))))
      Sskip))
  (Ssequence
    (Sifthenelse (Efield
                   (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                     (Tstruct _item noattr)) _ready tint)
      (Sset _t'3
        (Ecast
          (Efield
            (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
              (Tstruct _item noattr)) _len tulong) tbool))
      (Sset _t'3 (Econst_int (Int.repr 0) tint)))
    (Sifthenelse (Etempvar _t'3 tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_other_field := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _item noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Efield
                 (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                   (Tstruct _item noattr)) _ready tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Sassign
      (Efield
        (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
          (Tstruct _item noattr)) _len tulong)
      (Econst_int (Int.repr 1) tint))
    (Ssequence
      (Sassign
        (Efield
          (Efield
            (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
              (Tstruct _item noattr)) _in (Tstruct _inner noattr)) _deep
          tint) (Econst_int (Int.repr 3) tint))
      (Sifthenelse (Efield
                     (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                       (Tstruct _item noattr)) _ready tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))
        Sskip))))
|}.

Definition f_through_pointer := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_flag, (tptr tint)) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ederef (Etempvar _flag (tptr tint)) tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Sifthenelse (Ederef (Etempvar _flag (tptr tint)) tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_other_global := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Evar _on tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Sassign (Evar _count tint) (Econst_int (Int.repr 1) tint))
    (Sifthenelse (Evar _on tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_calls_between := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _item noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_q, (tptr tschar)) ::
               (_t'2, (tptr tvoid)) :: (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Efield
                 (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                   (Tstruct _item noattr)) _ready tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _make (Tfunction (tint :: nil) (tptr tschar) cc_default))
        ((Econst_int (Int.repr 3) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tschar))))
    Sskip)
  (Ssequence
    (Scall None
      (Evar _look (Tfunction ((tptr (Tstruct _item noattr)) :: nil) tint
                    cc_default))
      ((Etempvar _s (tptr (Tstruct _item noattr))) :: nil))
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 10) tint) :: nil))
        (Sset _q (Etempvar _t'2 (tptr tvoid))))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _q (tptr tschar)) :: nil))
        (Sifthenelse (Efield
                       (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                         (Tstruct _item noattr)) _ready tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _p (tptr tschar)) :: nil))
          Sskip)))))
|}.

Definition f_writes_to_new := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _item noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Efield
                 (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                   (Tstruct _item noattr)) _ready tint)
    (Ssequence
      (Ssequence
        (Scall (Some _t'1)
          (Evar _make (Tfunction (tint :: nil) (tptr tschar) cc_default))
          ((Econst_int (Int.repr 3) tint) :: nil))
        (Sset _p (Etempvar _t'1 (tptr tschar))))
      (Ssequence
        (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tschar)) tint)
          (Sreturn None)
          Sskip)
        (Sassign
          (Ederef
            (Ebinop Oadd (Etempvar _p (tptr tschar))
              (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
          (Econst_int (Int.repr 2) tint))))
    Sskip)
  (Sifthenelse (Efield
                 (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                   (Tstruct _item noattr)) _ready tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_loop_with_field := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _item noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_i, tint) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Sset _i (Econst_int (Int.repr 0) tint))
  (Sloop
    (Ssequence
      (Sifthenelse (Ebinop Olt (Etempvar _i tint) (Etempvar _n tint) tint)
        Sskip
        Sbreak)
      (Ssequence
        (Sifthenelse (Ebinop Ogt
                       (Efield
                         (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                           (Tstruct _item noattr)) _len tulong)
                       (Econst_int (Int.repr 3) tint) tint)
          (Ssequence
            (Scall (Some _t'1)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default))
              ((Econst_int (Int.repr 10) tint) :: nil))
            (Sset _p (Etempvar _t'1 (tptr tvoid))))
          Sskip)
        (Ssequence
          (Scall None
            (Evar _look (Tfunction ((tptr (Tstruct _item noattr)) :: nil)
                          tint cc_default))
            ((Etempvar _s (tptr (Tstruct _item noattr))) :: nil))
          (Ssequence
            (Sifthenelse (Ebinop Ogt
                           (Efield
                             (Ederef
                               (Etempvar _s (tptr (Tstruct _item noattr)))
                               (Tstruct _item noattr)) _len tulong)
                           (Econst_int (Int.repr 3) tint) tint)
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Etempvar _p (tptr tschar)) :: nil))
              Sskip)
            (Sassign
              (Efield
                (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                  (Tstruct _item noattr)) _len tulong)
              (Ebinop Oadd
                (Efield
                  (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                    (Tstruct _item noattr)) _len tulong)
                (Econst_int (Int.repr 1) tint) tulong))))))
    (Sset _i
      (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint) tint))))
|}.

Definition f_field_sum := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _item noattr))) :: (_cap, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt
                 (Ebinop Oadd
                   (Efield
                     (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                       (Tstruct _item noattr)) _len tulong)
                   (Econst_int (Int.repr 1) tint) tulong)
                 (Etempvar _cap tulong) tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Sifthenelse (Ebinop Ogt
                 (Ebinop Oadd
                   (Efield
                     (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                       (Tstruct _item noattr)) _len tulong)
                   (Econst_int (Int.repr 1) tint) tulong)
                 (Etempvar _cap tulong) tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_other_bit := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _item noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Efield
                 (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                   (Tstruct _item noattr)) _first tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Sassign
      (Efield
        (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
          (Tstruct _item noattr)) _second tint)
      (Econst_int (Int.repr 1) tint))
    (Sifthenelse (Efield
                   (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                     (Tstruct _item noattr)) _first tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_field_sum_changed := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _item noattr))) :: (_cap, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt
                 (Ebinop Oadd
                   (Efield
                     (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                       (Tstruct _item noattr)) _len tulong)
                   (Econst_int (Int.repr 1) tint) tulong)
                 (Etempvar _cap tulong) tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Sassign
      (Efield
        (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
          (Tstruct _item noattr)) _len tulong)
      (Ebinop Oadd
        (Efield
          (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
            (Tstruct _item noattr)) _len tulong)
        (Econst_int (Int.repr 1) tint) tulong))
    (Sifthenelse (Ebinop Ogt
                   (Ebinop Oadd
                     (Efield
                       (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                         (Tstruct _item noattr)) _len tulong)
                     (Econst_int (Int.repr 1) tint) tulong)
                   (Etempvar _cap tulong) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_set_between := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _item noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Efield
                 (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                   (Tstruct _item noattr)) _ready tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Sassign
      (Efield
        (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
          (Tstruct _item noattr)) _ready tint)
      (Econst_int (Int.repr 1) tint))
    (Sifthenelse (Efield
                   (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                     (Tstruct _item noattr)) _ready tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_changed_by_call := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _item noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Efield
                 (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                   (Tstruct _item noattr)) _ready tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Scall None
      (Evar _change (Tfunction ((tptr (Tstruct _item noattr)) :: nil) tvoid
                      cc_default))
      ((Etempvar _s (tptr (Tstruct _item noattr))) :: nil))
    (Sifthenelse (Efield
                   (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                     (Tstruct _item noattr)) _ready tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_set_by_pointer := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _item noattr))) :: (_q, (tptr tint)) ::
                nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Efield
                 (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                   (Tstruct _item noattr)) _ready tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Sassign (Ederef (Etempvar _q (tptr tint)) tint)
      (Econst_int (Int.repr 1) tint))
    (Sifthenelse (Efield
                   (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                     (Tstruct _item noattr)) _ready tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_other_item := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _item noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Efield
                 (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                   (Tstruct _item noattr)) _ready tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Sset _s
      (Efield
        (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
          (Tstruct _item noattr)) _next (tptr (Tstruct _item noattr))))
    (Sifthenelse (Efield
                   (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                     (Tstruct _item noattr)) _ready tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_other_next := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _item noattr))) ::
                (_t, (tptr (Tstruct _item noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Efield
                 (Ederef
                   (Efield
                     (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                       (Tstruct _item noattr)) _next
                     (tptr (Tstruct _item noattr))) (Tstruct _item noattr))
                 _ready tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Sassign
      (Efield
        (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
          (Tstruct _item noattr)) _next (tptr (Tstruct _item noattr)))
      (Etempvar _t (tptr (Tstruct _item noattr))))
    (Sifthenelse (Efield
                   (Ederef
                     (Efield
                       (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                         (Tstruct _item noattr)) _next
                       (tptr (Tstruct _item noattr))) (Tstruct _item noattr))
                   _ready tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_unknown_call := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Evar _on tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Scall None (Evar _other (Tfunction (tint :: nil) tvoid cc_default))
      ((Econst_int (Int.repr 1) tint) :: nil))
    (Sifthenelse (Evar _on tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_opposite_field := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _item noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Efield
                 (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                   (Tstruct _item noattr)) _ready tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Sifthenelse (Eunop Onotbool
                 (Efield
                   (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                     (Tstruct _item noattr)) _ready tint) tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_same_bytes := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_u, (tptr (Tunion _both noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Efield
                 (Ederef (Etempvar _u (tptr (Tunion _both noattr)))
                   (Tunion _both noattr)) _number tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Sassign
      (Ederef
        (Ebinop Oadd
          (Efield
            (Ederef (Etempvar _u (tptr (Tunion _both noattr)))
              (Tunion _both noattr)) _bytes (tarray tschar 4))
          (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
      (Econst_int (Int.repr 1) tint))
    (Sifthenelse (Efield
                   (Ederef (Etempvar _u (tptr (Tunion _both noattr)))
                     (Tunion _both noattr)) _number tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_only_first := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _item noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Sifthenelse (Efield
               (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                 (Tstruct _item noattr)) _ready tint)
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 10) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  Sskip)
|}.

Definition f_after_free := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_s, (tptr (Tstruct _item noattr))) :: (_r, tint) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Esizeof (Tstruct _item noattr) tulong) :: nil))
    (Sset _s (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sset _r (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sifthenelse (Eunop Onotbool
                     (Etempvar _s (tptr (Tstruct _item noattr))) tint)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))
        Sskip)
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
              (Tstruct _item noattr)) _ready tint) (Evar _count tint))
        (Ssequence
          (Sifthenelse (Efield
                         (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                           (Tstruct _item noattr)) _ready tint)
            (Sset _r (Econst_int (Int.repr 1) tint))
            Sskip)
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _s (tptr (Tstruct _item noattr))) :: nil))
            (Ssequence
              (Sifthenelse (Efield
                             (Ederef
                               (Etempvar _s (tptr (Tstruct _item noattr)))
                               (Tstruct _item noattr)) _ready tint)
                (Sset _r (Econst_int (Int.repr 2) tint))
                Sskip)
              (Sreturn (Some (Etempvar _r tint))))))))))
|}.

Definition f_writes_to_old := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _item noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_q, (tptr tschar)) ::
               (_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 10) tint) :: nil))
    (Sset _q (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _q (tptr tschar)) tint)
      (Sreturn None)
      Sskip)
    (Ssequence
      (Sifthenelse (Efield
                     (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                       (Tstruct _item noattr)) _ready tint)
        (Ssequence
          (Scall (Some _t'2)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 10) tint) :: nil))
          (Sset _p (Etempvar _t'2 (tptr tvoid))))
        Sskip)
      (Ssequence
        (Sassign
          (Ederef
            (Ebinop Oadd (Etempvar _q (tptr tschar))
              (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
          (Econst_int (Int.repr 1) tint))
        (Ssequence
          (Sifthenelse (Efield
                         (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                           (Tstruct _item noattr)) _ready tint)
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _p (tptr tschar)) :: nil))
            Sskip)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _q (tptr tschar)) :: nil)))))))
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
(Composite _inner Struct (Member_plain _deep tint :: nil) noattr ::
 Composite _item Struct
   (Member_plain _ready tint :: Member_plain _len tulong ::
    Member_plain _in (Tstruct _inner noattr) ::
    Member_plain _next (tptr (Tstruct _item noattr)) ::
    Member_bitfield _first I32 Unsigned noattr 1 false ::
    Member_bitfield _second I32 Unsigned noattr 1 false :: nil)
   noattr ::
 Composite _both Union
   (Member_plain _number tint :: Member_plain _bytes (tarray tschar 4) ::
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
 (_on, Gvar v_on) :: (_count, Gvar v_count) ::
 (_other,
   Gfun(External (EF_external "other"
                   (mksignature (AST.Xint :: nil) AST.Xvoid cc_default))
     (tint :: nil) tvoid cc_default)) :: (_look, Gfun(Internal f_look)) ::
 (_change, Gfun(Internal f_change)) :: (_make, Gfun(Internal f_make)) ::
 (_same_field, Gfun(Internal f_same_field)) ::
 (_same_length, Gfun(Internal f_same_length)) ::
 (_two_fields, Gfun(Internal f_two_fields)) ::
 (_other_field, Gfun(Internal f_other_field)) ::
 (_through_pointer, Gfun(Internal f_through_pointer)) ::
 (_other_global, Gfun(Internal f_other_global)) ::
 (_calls_between, Gfun(Internal f_calls_between)) ::
 (_writes_to_new, Gfun(Internal f_writes_to_new)) ::
 (_loop_with_field, Gfun(Internal f_loop_with_field)) ::
 (_field_sum, Gfun(Internal f_field_sum)) ::
 (_other_bit, Gfun(Internal f_other_bit)) ::
 (_field_sum_changed, Gfun(Internal f_field_sum_changed)) ::
 (_set_between, Gfun(Internal f_set_between)) ::
 (_changed_by_call, Gfun(Internal f_changed_by_call)) ::
 (_set_by_pointer, Gfun(Internal f_set_by_pointer)) ::
 (_other_item, Gfun(Internal f_other_item)) ::
 (_other_next, Gfun(Internal f_other_next)) ::
 (_unknown_call, Gfun(Internal f_unknown_call)) ::
 (_opposite_field, Gfun(Internal f_opposite_field)) ::
 (_same_bytes, Gfun(Internal f_same_bytes)) ::
 (_only_first, Gfun(Internal f_only_first)) ::
 (_after_free, Gfun(Internal f_after_free)) ::
 (_writes_to_old, Gfun(Internal f_writes_to_old)) ::
 (_main, Gfun(Internal f_main)) :: nil).

Definition public_idents : list ident :=
(_main :: _writes_to_old :: _after_free :: _only_first :: _same_bytes ::
 _opposite_field :: _unknown_call :: _other_next :: _other_item ::
 _set_by_pointer :: _changed_by_call :: _set_between :: _field_sum_changed ::
 _other_bit :: _field_sum :: _loop_with_field :: _writes_to_new ::
 _calls_between :: _other_global :: _through_pointer :: _other_field ::
 _two_fields :: _same_length :: _same_field :: _make :: _change :: _look ::
 _other :: _count :: _on :: _free :: _malloc :: ___builtin_debug ::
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


