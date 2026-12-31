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
  Definition source_file := "pointer_params.c".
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
Definition _copy_text : ident := $"copy_text".
Definition _each_round : ident := $"each_round".
Definition _free : ident := $"free".
Definition _from : ident := $"from".
Definition _made_and_released : ident := $"made_and_released".
Definition _made_twice : ident := $"made_twice".
Definition _main : ident := $"main".
Definition _make : ident := $"make".
Definition _make_or_not : ident := $"make_or_not".
Definition _make_text : ident := $"make_text".
Definition _malloc : ident := $"malloc".
Definition _n : ident := $"n".
Definition _never_set : ident := $"never_set".
Definition _new_leaks : ident := $"new_leaks".
Definition _new_released : ident := $"new_released".
Definition _next : ident := $"next".
Definition _node : ident := $"node".
Definition _old : ident := $"old".
Definition _old_leaks : ident := $"old_leaks".
Definition _old_lost : ident := $"old_lost".
Definition _only_if_null : ident := $"only_if_null".
Definition _put_back : ident := $"put_back".
Definition _put_back_late : ident := $"put_back_late".
Definition _replace_node : ident := $"replace_node".
Definition _round_leaks : ident := $"round_leaks".
Definition _s : ident := $"s".
Definition _some_rounds : ident := $"some_rounds".
Definition _store_first : ident := $"store_first".
Definition _strcpy : ident := $"strcpy".
Definition _strlen : ident := $"strlen".
Definition _t : ident := $"t".
Definition _text_stored : ident := $"text_stored".
Definition _used_after : ident := $"used_after".
Definition _value : ident := $"value".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.

Definition v___stringlit_1 := {|
  gvar_info := (tarray tschar 4);
  gvar_init := (Init_int8 (Int.repr 97) :: Init_int8 (Int.repr 98) ::
                Init_int8 (Int.repr 99) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition f_store_first := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (tptr tschar))) :: nil);
  fn_vars := nil;
  fn_temps := ((_old, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _old (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar)))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 8) tint) :: nil))
      (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _old (tptr tschar)) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 1) tint))))))
|}.

Definition f_put_back := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (tptr tschar))) :: nil);
  fn_vars := nil;
  fn_temps := ((_old, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _old (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar)))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 8) tint) :: nil))
      (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    (Ssequence
      (Sifthenelse (Eunop Onotbool
                     (Ederef (Etempvar _s (tptr (tptr tschar)))
                       (tptr tschar)) tint)
        (Ssequence
          (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
            (Etempvar _old (tptr tschar)))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))
        Sskip)
      (Ssequence
        (Sassign
          (Ederef
            (Ebinop Oadd
              (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
              (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
          (Econst_int (Int.repr 0) tint))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _old (tptr tschar)) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 1) tint))))))))
|}.

Definition f_copy_text := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (tptr tschar))) :: (_from, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_t'2, (tptr tvoid)) ::
               (_t'1, tulong) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _strlen (Tfunction ((tptr tschar) :: nil) tulong cc_default))
        ((Etempvar _from (tptr tschar)) :: nil))
      (Scall (Some _t'2)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Ebinop Oadd (Etempvar _t'1 tulong) (Econst_int (Int.repr 1) tint)
           tulong) :: nil)))
    (Sset _t (Etempvar _t'2 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _strcpy (Tfunction ((tptr tschar) :: (tptr tschar) :: nil)
                        (tptr tschar) cc_default))
        ((Etempvar _t (tptr tschar)) :: (Etempvar _from (tptr tschar)) ::
         nil))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar)) :: nil))
        (Ssequence
          (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
            (Etempvar _t (tptr tschar)))
          (Sreturn (Some (Econst_int (Int.repr 1) tint))))))))
|}.

Definition f_replace_node := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, (tptr (tptr (Tstruct _node noattr)))) ::
                (_value, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_old, (tptr (Tstruct _node noattr))) ::
               (_t, (tptr (Tstruct _node noattr))) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Sset _old
    (Ederef (Etempvar _n (tptr (tptr (Tstruct _node noattr))))
      (tptr (Tstruct _node noattr))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Esizeof (Tstruct _node noattr) tulong) :: nil))
      (Sset _t (Etempvar _t'1 (tptr tvoid))))
    (Ssequence
      (Sifthenelse (Eunop Onotbool
                     (Etempvar _t (tptr (Tstruct _node noattr))) tint)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))
        Sskip)
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _t (tptr (Tstruct _node noattr)))
              (Tstruct _node noattr)) _next (tptr (Tstruct _node noattr)))
          (Econst_int (Int.repr 0) tint))
        (Ssequence
          (Sassign
            (Efield
              (Ederef (Etempvar _t (tptr (Tstruct _node noattr)))
                (Tstruct _node noattr)) _value tint) (Etempvar _value tint))
          (Ssequence
            (Sassign
              (Ederef (Etempvar _n (tptr (tptr (Tstruct _node noattr))))
                (tptr (Tstruct _node noattr)))
              (Etempvar _t (tptr (Tstruct _node noattr))))
            (Ssequence
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Etempvar _old (tptr (Tstruct _node noattr))) :: nil))
              (Sreturn (Some (Econst_int (Int.repr 1) tint))))))))))
|}.

Definition f_only_if_null := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (tptr tschar))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Eunop Onotbool
                 (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
                 tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 8) tint) :: nil))
      (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Sreturn (Some (Ebinop One
                   (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint))))
|}.

Definition f_each_round := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (tptr tschar))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_old, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Swhile
    (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 0) tint) tint)
    (Ssequence
      (Sset _old (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar)))
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 8) tint) :: nil))
          (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
            (Etempvar _t'1 (tptr tvoid))))
        (Ssequence
          (Sifthenelse (Eunop Onotbool
                         (Ederef (Etempvar _s (tptr (tptr tschar)))
                           (tptr tschar)) tint)
            (Ssequence
              (Sassign
                (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
                (Etempvar _old (tptr tschar)))
              (Sreturn (Some (Econst_int (Int.repr 0) tint))))
            Sskip)
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _old (tptr tschar)) :: nil))
            (Sset _n
              (Ebinop Osub (Etempvar _n tint) (Econst_int (Int.repr 1) tint)
                tint)))))))
  (Sreturn (Some (Econst_int (Int.repr 1) tint))))
|}.

Definition f_some_rounds := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (tptr tschar))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_old, (tptr tschar)) :: (_t, (tptr tschar)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Swhile
    (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 0) tint) tint)
    (Ssequence
      (Sset _old (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar)))
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 8) tint) :: nil))
          (Sset _t (Etempvar _t'1 (tptr tvoid))))
        (Ssequence
          (Sifthenelse (Etempvar _t (tptr tschar))
            (Ssequence
              (Sassign
                (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
                (Etempvar _t (tptr tschar)))
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Etempvar _old (tptr tschar)) :: nil)))
            Sskip)
          (Sset _n
            (Ebinop Osub (Etempvar _n tint) (Econst_int (Int.repr 1) tint)
              tint))))))
  (Sreturn (Some (Econst_int (Int.repr 1) tint))))
|}.

Definition f_make := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (tptr tschar))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool
                   (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
                   tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Sassign
        (Ederef
          (Ebinop Oadd
            (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
            (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
        (Econst_int (Int.repr 0) tint))
      (Sreturn (Some (Econst_int (Int.repr 1) tint))))))
|}.

Definition f_make_text := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (tptr tschar))) :: (_from, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_t'2, (tptr tvoid)) ::
               (_t'1, tulong) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _strlen (Tfunction ((tptr tschar) :: nil) tulong cc_default))
        ((Etempvar _from (tptr tschar)) :: nil))
      (Scall (Some _t'2)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Ebinop Oadd (Etempvar _t'1 tulong) (Econst_int (Int.repr 1) tint)
           tulong) :: nil)))
    (Sset _t (Etempvar _t'2 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
      (Ssequence
        (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
          (Econst_int (Int.repr 0) tint))
        (Sreturn (Some (Econst_int (Int.repr 0) tint))))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _strcpy (Tfunction ((tptr tschar) :: (tptr tschar) :: nil)
                        (tptr tschar) cc_default))
        ((Etempvar _t (tptr tschar)) :: (Etempvar _from (tptr tschar)) ::
         nil))
      (Ssequence
        (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
          (Etempvar _t (tptr tschar)))
        (Sreturn (Some (Econst_int (Int.repr 1) tint)))))))
|}.

Definition f_make_or_not := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (tptr tschar))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Ebinop Olt (Etempvar _n tint)
                   (Econst_int (Int.repr 0) tint) tint)
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar)) :: nil))
        (Ssequence
          (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
            (Econst_int (Int.repr 0) tint))
          (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
      Sskip)
    (Sreturn (Some (Econst_int (Int.repr 1) tint)))))
|}.

Definition f_old_lost := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (tptr tschar))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Sreturn (Some (Econst_int (Int.repr 1) tint))))
|}.

Definition f_old_leaks := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (tptr tschar))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_old, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _old (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar)))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 8) tint) :: nil))
      (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    (Ssequence
      (Sifthenelse (Ebinop Olt (Etempvar _n tint)
                     (Econst_int (Int.repr 0) tint) tint)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))
        Sskip)
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _old (tptr tschar)) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 1) tint)))))))
|}.

Definition f_new_leaks := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (tptr tschar))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_old, (tptr tschar)) :: (_t'2, (tptr tvoid)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _old (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar)))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 8) tint) :: nil))
      (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    (Ssequence
      (Sifthenelse (Ebinop Olt (Etempvar _n tint)
                     (Econst_int (Int.repr 0) tint) tint)
        (Ssequence
          (Scall (Some _t'2)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 9) tint) :: nil))
          (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
            (Etempvar _t'2 (tptr tvoid))))
        Sskip)
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _old (tptr tschar)) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 1) tint)))))))
|}.

Definition f_used_after := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (tptr tschar))) :: nil);
  fn_vars := nil;
  fn_temps := ((_old, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _old (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar)))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 8) tint) :: nil))
      (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _old (tptr tschar)) :: nil))
      (Sreturn (Some (Ederef
                       (Ebinop Oadd (Etempvar _old (tptr tschar))
                         (Econst_int (Int.repr 0) tint) (tptr tschar))
                       tschar))))))
|}.

Definition f_put_back_late := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (tptr tschar))) :: nil);
  fn_vars := nil;
  fn_temps := ((_old, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _old (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar)))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 8) tint) :: nil))
      (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _old (tptr tschar)) :: nil))
      (Ssequence
        (Sifthenelse (Eunop Onotbool
                       (Ederef (Etempvar _s (tptr (tptr tschar)))
                         (tptr tschar)) tint)
          (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
            (Etempvar _old (tptr tschar)))
          Sskip)
        (Sreturn (Some (Econst_int (Int.repr 1) tint)))))))
|}.

Definition f_new_released := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (tptr tschar))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_old, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _old (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar)))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 8) tint) :: nil))
      (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _old (tptr tschar)) :: nil))
      (Ssequence
        (Sifthenelse (Ebinop Olt (Etempvar _n tint)
                       (Econst_int (Int.repr 0) tint) tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar)) ::
             nil))
          Sskip)
        (Sreturn (Some (Econst_int (Int.repr 1) tint)))))))
|}.

Definition f_round_leaks := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (tptr tschar))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_old, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Swhile
    (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 0) tint) tint)
    (Ssequence
      (Sset _old (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar)))
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 8) tint) :: nil))
          (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
            (Etempvar _t'1 (tptr tvoid))))
        (Ssequence
          (Sifthenelse (Ebinop One (Etempvar _n tint)
                         (Econst_int (Int.repr 3) tint) tint)
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _old (tptr tschar)) :: nil))
            Sskip)
          (Sset _n
            (Ebinop Osub (Etempvar _n tint) (Econst_int (Int.repr 1) tint)
              tint))))))
  (Sreturn (Some (Econst_int (Int.repr 1) tint))))
|}.

Definition f_text_stored := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (tptr tschar))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar)) :: nil))
  (Ssequence
    (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
      (Evar ___stringlit_1 (tarray tschar 4)))
    (Sreturn (Some (Econst_int (Int.repr 1) tint)))))
|}.

Definition f_never_set := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (tptr tschar))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 0) tint)
                 tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 8) tint) :: nil))
      (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Sreturn (Some (Econst_int (Int.repr 1) tint))))
|}.

Definition f_made_twice := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (tptr tschar))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _make (Tfunction ((tptr (tptr tschar)) :: nil) tint cc_default))
    ((Etempvar _s (tptr (tptr tschar))) :: nil))
  (Ssequence
    (Scall None
      (Evar _make (Tfunction ((tptr (tptr tschar)) :: nil) tint cc_default))
      ((Etempvar _s (tptr (tptr tschar))) :: nil))
    (Sreturn (Some (Econst_int (Int.repr 1) tint)))))
|}.

Definition f_made_and_released := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (tptr tschar))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Ebinop Olt (Etempvar _n tint)
                   (Econst_int (Int.repr 0) tint) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar)) :: nil))
      Sskip)
    (Sreturn (Some (Econst_int (Int.repr 1) tint)))))
|}.

Definition composites : list composite_definition :=
(Composite _node Struct
   (Member_plain _next (tptr (Tstruct _node noattr)) ::
    Member_plain _value tint :: nil)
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
 (_malloc, Gfun(External EF_malloc (tulong :: nil) (tptr tvoid) cc_default)) ::
 (_free, Gfun(External EF_free ((tptr tvoid) :: nil) tvoid cc_default)) ::
 (_strlen,
   Gfun(External (EF_external "strlen"
                   (mksignature (AST.Xptr :: nil) AST.Xlong cc_default))
     ((tptr tschar) :: nil) tulong cc_default)) ::
 (_strcpy,
   Gfun(External (EF_external "strcpy"
                   (mksignature (AST.Xptr :: AST.Xptr :: nil) AST.Xptr
                     cc_default)) ((tptr tschar) :: (tptr tschar) :: nil)
     (tptr tschar) cc_default)) ::
 (_store_first, Gfun(Internal f_store_first)) ::
 (_put_back, Gfun(Internal f_put_back)) ::
 (_copy_text, Gfun(Internal f_copy_text)) ::
 (_replace_node, Gfun(Internal f_replace_node)) ::
 (_only_if_null, Gfun(Internal f_only_if_null)) ::
 (_each_round, Gfun(Internal f_each_round)) ::
 (_some_rounds, Gfun(Internal f_some_rounds)) ::
 (_make, Gfun(Internal f_make)) ::
 (_make_text, Gfun(Internal f_make_text)) ::
 (_make_or_not, Gfun(Internal f_make_or_not)) ::
 (_old_lost, Gfun(Internal f_old_lost)) ::
 (_old_leaks, Gfun(Internal f_old_leaks)) ::
 (_new_leaks, Gfun(Internal f_new_leaks)) ::
 (_used_after, Gfun(Internal f_used_after)) ::
 (_put_back_late, Gfun(Internal f_put_back_late)) ::
 (_new_released, Gfun(Internal f_new_released)) ::
 (_round_leaks, Gfun(Internal f_round_leaks)) ::
 (_text_stored, Gfun(Internal f_text_stored)) ::
 (_never_set, Gfun(Internal f_never_set)) ::
 (_made_twice, Gfun(Internal f_made_twice)) ::
 (_made_and_released, Gfun(Internal f_made_and_released)) :: nil).

Definition public_idents : list ident :=
(_made_and_released :: _made_twice :: _never_set :: _text_stored ::
 _round_leaks :: _new_released :: _put_back_late :: _used_after ::
 _new_leaks :: _old_leaks :: _old_lost :: _make_or_not :: _make_text ::
 _make :: _some_rounds :: _each_round :: _only_if_null :: _replace_node ::
 _copy_text :: _put_back :: _store_first :: _strcpy :: _strlen :: _free ::
 _malloc :: ___builtin_debug :: ___builtin_write32_reversed ::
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


