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
  Definition source_file := "nulls.c".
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
Definition _after_free : ident := $"after_free".
Definition _both : ident := $"both".
Definition _count : ident := $"count".
Definition _done : ident := $"done".
Definition _either : ident := $"either".
Definition _first : ident := $"first".
Definition _free : ident := $"free".
Definition _function_pointer : ident := $"function_pointer".
Definition _global_pointer : ident := $"global_pointer".
Definition _in_a_loop : ident := $"in_a_loop".
Definition _in_two_steps : ident := $"in_two_steps".
Definition _item : ident := $"item".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _moved_on : ident := $"moved_on".
Definition _n : ident := $"n".
Definition _name : ident := $"name".
Definition _next : ident := $"next".
Definition _opposite : ident := $"opposite".
Definition _other_field : ident := $"other_field".
Definition _other_item : ident := $"other_item".
Definition _other_words : ident := $"other_words".
Definition _own_field : ident := $"own_field".
Definition _p : ident := $"p".
Definition _printf : ident := $"printf".
Definition _puts : ident := $"puts".
Definition _r : ident := $"r".
Definition _released_twice : ident := $"released_twice".
Definition _s : ident := $"s".
Definition _same_name : ident := $"same_name".
Definition _same_pointers : ident := $"same_pointers".
Definition _set_between : ident := $"set_between".
Definition _t : ident := $"t".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.

Definition v___stringlit_1 := {|
  gvar_info := (tarray tschar 4);
  gvar_init := (Init_int8 (Int.repr 37) :: Init_int8 (Int.repr 100) ::
                Init_int8 (Int.repr 10) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v_first := {|
  gvar_info := (tptr (Tstruct _item noattr));
  gvar_init := (Init_space 8 :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition f_same_name := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _item noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Efield
                 (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                   (Tstruct _item noattr)) _name (tptr tschar))
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Sifthenelse (Efield
                 (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                   (Tstruct _item noattr)) _name (tptr tschar))
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_other_words := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _item noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Oeq
                 (Efield
                   (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                     (Tstruct _item noattr)) _name (tptr tschar))
                 (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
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
          (Tstruct _item noattr)) _count tint)
      (Econst_int (Int.repr 1) tint))
    (Ssequence
      (Sifthenelse (Eunop Onotbool
                     (Efield
                       (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                         (Tstruct _item noattr)) _name (tptr tschar)) tint)
        (Sassign
          (Ederef
            (Ebinop Oadd (Etempvar _p (tptr tschar))
              (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
          (Econst_int (Int.repr 1) tint))
        Sskip)
      (Ssequence
        (Sifthenelse (Ebinop One
                       (Efield
                         (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                           (Tstruct _item noattr)) _name (tptr tschar))
                       (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                       tint)
          (Sreturn None)
          Sskip)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))))))
|}.

Definition f_both := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _item noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'3, tint) :: (_t'2, tint) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Sifthenelse (Efield
                   (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                     (Tstruct _item noattr)) _name (tptr tschar))
      (Sset _t'2
        (Ecast
          (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 2) tint) tint)
          tbool))
      (Sset _t'2 (Econst_int (Int.repr 0) tint)))
    (Sifthenelse (Etempvar _t'2 tint)
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 10) tint) :: nil))
        (Sset _p (Etempvar _t'1 (tptr tvoid))))
      Sskip))
  (Ssequence
    (Scall None
      (Evar _printf (Tfunction ((tptr tschar) :: nil) tint
                      {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|}))
      ((Evar ___stringlit_1 (tarray tschar 4)) :: (Etempvar _n tint) :: nil))
    (Ssequence
      (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                     (Econst_int (Int.repr 2) tint) tint)
        (Sset _t'3
          (Ecast
            (Efield
              (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                (Tstruct _item noattr)) _name (tptr tschar)) tbool))
        (Sset _t'3 (Econst_int (Int.repr 0) tint)))
      (Sifthenelse (Etempvar _t'3 tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))
        Sskip))))
|}.

Definition f_either := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _item noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'3, tint) :: (_t'2, tint) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Sifthenelse (Eunop Onotbool
                   (Efield
                     (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                       (Tstruct _item noattr)) _name (tptr tschar)) tint)
      (Sset _t'2 (Econst_int (Int.repr 1) tint))
      (Sset _t'2
        (Ecast
          (Efield
            (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
              (Tstruct _item noattr)) _next (tptr (Tstruct _item noattr)))
          tbool)))
    (Sifthenelse (Etempvar _t'2 tint)
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 10) tint) :: nil))
        (Sset _p (Etempvar _t'1 (tptr tvoid))))
      Sskip))
  (Ssequence
    (Sifthenelse (Eunop Onotbool
                   (Efield
                     (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                       (Tstruct _item noattr)) _name (tptr tschar)) tint)
      (Sset _t'3 (Econst_int (Int.repr 1) tint))
      (Sset _t'3
        (Ecast
          (Efield
            (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
              (Tstruct _item noattr)) _next (tptr (Tstruct _item noattr)))
          tbool)))
    (Sifthenelse (Etempvar _t'3 tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_global_pointer := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Evar _first (tptr (Tstruct _item noattr)))
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Sifthenelse (Evar _first (tptr (Tstruct _item noattr)))
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_in_two_steps := {|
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
                     (Tstruct _item noattr)) _next
                   (tptr (Tstruct _item noattr)))
      (Sset _t'2
        (Ecast
          (Efield
            (Ederef
              (Efield
                (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                  (Tstruct _item noattr)) _next
                (tptr (Tstruct _item noattr))) (Tstruct _item noattr)) _name
            (tptr tschar)) tbool))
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
                     (Tstruct _item noattr)) _next
                   (tptr (Tstruct _item noattr)))
      (Sset _t'3
        (Ecast
          (Efield
            (Ederef
              (Efield
                (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                  (Tstruct _item noattr)) _next
                (tptr (Tstruct _item noattr))) (Tstruct _item noattr)) _name
            (tptr tschar)) tbool))
      (Sset _t'3 (Econst_int (Int.repr 0) tint)))
    (Sifthenelse (Etempvar _t'3 tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_function_pointer := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _item noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Efield
                 (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                   (Tstruct _item noattr)) _done
                 (tptr (Tfunction (tint :: nil) tvoid cc_default)))
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Sifthenelse (Efield
                 (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                   (Tstruct _item noattr)) _done
                 (tptr (Tfunction (tint :: nil) tvoid cc_default)))
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_in_a_loop := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _item noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Swhile
  (Etempvar _s (tptr (Tstruct _item noattr)))
  (Ssequence
    (Sifthenelse (Efield
                   (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                     (Tstruct _item noattr)) _name (tptr tschar))
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 10) tint) :: nil))
        (Sset _p (Etempvar _t'1 (tptr tvoid))))
      Sskip)
    (Ssequence
      (Sifthenelse (Efield
                     (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                       (Tstruct _item noattr)) _name (tptr tschar))
        (Ssequence
          (Scall None
            (Evar _puts (Tfunction ((tptr tschar) :: nil) tint cc_default))
            ((Efield
               (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                 (Tstruct _item noattr)) _name (tptr tschar)) :: nil))
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _p (tptr tschar)) :: nil)))
        Sskip)
      (Sset _s
        (Efield
          (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
            (Tstruct _item noattr)) _next (tptr (Tstruct _item noattr)))))))
|}.

Definition f_own_field := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_s, (tptr (Tstruct _item noattr))) :: (_t'2, (tptr tvoid)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Esizeof (Tstruct _item noattr) tulong) :: nil))
    (Sset _s (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _s (tptr (Tstruct _item noattr)))
                   tint)
      (Sreturn None)
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 10) tint) :: nil))
        (Sassign
          (Efield
            (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
              (Tstruct _item noattr)) _name (tptr tschar))
          (Etempvar _t'2 (tptr tvoid))))
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
              (Tstruct _item noattr)) _count tint)
          (Econst_int (Int.repr 3) tint))
        (Ssequence
          (Sifthenelse (Efield
                         (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                           (Tstruct _item noattr)) _name (tptr tschar))
            (Sassign
              (Ederef
                (Ebinop Oadd
                  (Efield
                    (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                      (Tstruct _item noattr)) _name (tptr tschar))
                  (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
              (Econst_int (Int.repr 0) tint))
            Sskip)
          (Ssequence
            (Sifthenelse (Efield
                           (Ederef
                             (Etempvar _s (tptr (Tstruct _item noattr)))
                             (Tstruct _item noattr)) _name (tptr tschar))
              (Scall None
                (Evar _puts (Tfunction ((tptr tschar) :: nil) tint
                              cc_default))
                ((Efield
                   (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                     (Tstruct _item noattr)) _name (tptr tschar)) :: nil))
              Sskip)
            (Ssequence
              (Sifthenelse (Efield
                             (Ederef
                               (Etempvar _s (tptr (Tstruct _item noattr)))
                               (Tstruct _item noattr)) _name (tptr tschar))
                (Scall None
                  (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                cc_default))
                  ((Efield
                     (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                       (Tstruct _item noattr)) _name (tptr tschar)) :: nil))
                Sskip)
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Etempvar _s (tptr (Tstruct _item noattr))) :: nil)))))))))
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
                   (Tstruct _item noattr)) _name (tptr tschar))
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
          (Tstruct _item noattr)) _name (tptr tschar))
      (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
    (Sifthenelse (Efield
                   (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                     (Tstruct _item noattr)) _name (tptr tschar))
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_other_item := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _item noattr))) ::
                (_t, (tptr (Tstruct _item noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Efield
                 (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                   (Tstruct _item noattr)) _name (tptr tschar))
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Sassign
      (Efield
        (Ederef (Etempvar _t (tptr (Tstruct _item noattr)))
          (Tstruct _item noattr)) _name (tptr tschar))
      (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
    (Sifthenelse (Efield
                   (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                     (Tstruct _item noattr)) _name (tptr tschar))
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_moved_on := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _item noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Efield
                 (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                   (Tstruct _item noattr)) _name (tptr tschar))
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
                     (Tstruct _item noattr)) _name (tptr tschar))
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_opposite := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _item noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Efield
                 (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                   (Tstruct _item noattr)) _name (tptr tschar))
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Sifthenelse (Ebinop Oeq
                 (Efield
                   (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                     (Tstruct _item noattr)) _name (tptr tschar))
                 (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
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
                   (Tstruct _item noattr)) _name (tptr tschar))
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Sifthenelse (Efield
                 (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                   (Tstruct _item noattr)) _next
                 (tptr (Tstruct _item noattr)))
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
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
              (Tstruct _item noattr)) _name (tptr tschar))
          (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
        (Ssequence
          (Sifthenelse (Efield
                         (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                           (Tstruct _item noattr)) _name (tptr tschar))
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
                               (Tstruct _item noattr)) _name (tptr tschar))
                (Sset _r (Econst_int (Int.repr 2) tint))
                Sskip)
              (Sreturn (Some (Etempvar _r tint))))))))))
|}.

Definition f_released_twice := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_s, (tptr (Tstruct _item noattr))) :: (_t'2, (tptr tvoid)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Esizeof (Tstruct _item noattr) tulong) :: nil))
    (Sset _s (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _s (tptr (Tstruct _item noattr)))
                   tint)
      (Sreturn None)
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 10) tint) :: nil))
        (Sassign
          (Efield
            (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
              (Tstruct _item noattr)) _name (tptr tschar))
          (Etempvar _t'2 (tptr tvoid))))
      (Ssequence
        (Sifthenelse (Efield
                       (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                         (Tstruct _item noattr)) _name (tptr tschar))
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield
               (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                 (Tstruct _item noattr)) _name (tptr tschar)) :: nil))
          Sskip)
        (Ssequence
          (Sifthenelse (Efield
                         (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                           (Tstruct _item noattr)) _name (tptr tschar))
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Efield
                 (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                   (Tstruct _item noattr)) _name (tptr tschar)) :: nil))
            Sskip)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _s (tptr (Tstruct _item noattr))) :: nil)))))))
|}.

Definition f_same_pointers := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _item noattr))) ::
                (_t, (tptr (Tstruct _item noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Oeq
                 (Efield
                   (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                     (Tstruct _item noattr)) _next
                   (tptr (Tstruct _item noattr)))
                 (Etempvar _t (tptr (Tstruct _item noattr))) tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Sifthenelse (Ebinop Oeq
                 (Efield
                   (Ederef (Etempvar _s (tptr (Tstruct _item noattr)))
                     (Tstruct _item noattr)) _next
                   (tptr (Tstruct _item noattr)))
                 (Etempvar _t (tptr (Tstruct _item noattr))) tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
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
(Composite _item Struct
   (Member_plain _name (tptr tschar) ::
    Member_plain _next (tptr (Tstruct _item noattr)) ::
    Member_plain _done (tptr (Tfunction (tint :: nil) tvoid cc_default)) ::
    Member_plain _count tint :: nil)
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
 (_first, Gvar v_first) :: (_same_name, Gfun(Internal f_same_name)) ::
 (_other_words, Gfun(Internal f_other_words)) ::
 (_both, Gfun(Internal f_both)) :: (_either, Gfun(Internal f_either)) ::
 (_global_pointer, Gfun(Internal f_global_pointer)) ::
 (_in_two_steps, Gfun(Internal f_in_two_steps)) ::
 (_function_pointer, Gfun(Internal f_function_pointer)) ::
 (_in_a_loop, Gfun(Internal f_in_a_loop)) ::
 (_own_field, Gfun(Internal f_own_field)) ::
 (_set_between, Gfun(Internal f_set_between)) ::
 (_other_item, Gfun(Internal f_other_item)) ::
 (_moved_on, Gfun(Internal f_moved_on)) ::
 (_opposite, Gfun(Internal f_opposite)) ::
 (_other_field, Gfun(Internal f_other_field)) ::
 (_after_free, Gfun(Internal f_after_free)) ::
 (_released_twice, Gfun(Internal f_released_twice)) ::
 (_same_pointers, Gfun(Internal f_same_pointers)) ::
 (_main, Gfun(Internal f_main)) :: nil).

Definition public_idents : list ident :=
(_main :: _same_pointers :: _released_twice :: _after_free :: _other_field ::
 _opposite :: _moved_on :: _other_item :: _set_between :: _own_field ::
 _in_a_loop :: _function_pointer :: _in_two_steps :: _global_pointer ::
 _either :: _both :: _other_words :: _same_name :: _first :: _free ::
 _malloc :: _puts :: _printf :: ___builtin_debug ::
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


