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
  Definition source_file := "pointers.c".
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
Definition _apply : ident := $"apply".
Definition _ask : ident := $"ask".
Definition _bad_ask_after_free : ident := $"bad_ask_after_free".
Definition _bad_different : ident := $"bad_different".
Definition _bad_discard_global : ident := $"bad_discard_global".
Definition _bad_discard_twice : ident := $"bad_discard_twice".
Definition _bad_forgotten : ident := $"bad_forgotten".
Definition _bad_free_by_pointer : ident := $"bad_free_by_pointer".
Definition _bad_use_after_discard : ident := $"bad_use_after_discard".
Definition _discard : ident := $"discard".
Definition _f : ident := $"f".
Definition _finish : ident := $"finish".
Definition _free : ident := $"free".
Definition _global : ident := $"global".
Definition _how : ident := $"how".
Definition _is_big : ident := $"is_big".
Definition _look : ident := $"look".
Definition _main : ident := $"main".
Definition _make : ident := $"make".
Definition _malloc : ident := $"malloc".
Definition _n : ident := $"n".
Definition _never : ident := $"never".
Definition _next : ident := $"next".
Definition _node : ident := $"node".
Definition _ok_apply : ident := $"ok_apply".
Definition _ok_borrow : ident := $"ok_borrow".
Definition _ok_never : ident := $"ok_never".
Definition _ok_table : ident := $"ok_table".
Definition _ops : ident := $"ops".
Definition _ops__1 : ident := $"ops__1".
Definition _p : ident := $"p".
Definition _r : ident := $"r".
Definition _twice : ident := $"twice".
Definition _use_twice : ident := $"use_twice".
Definition _value : ident := $"value".
Definition _value__1 : ident := $"value__1".
Definition _x : ident := $"x".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.

Definition f_twice := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_x, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sreturn (Some (Ebinop Omul (Econst_int (Int.repr 2) tint) (Etempvar _x tint)
                 tint)))
|}.

Definition f_next := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_x, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sreturn (Some (Ebinop Oadd (Etempvar _x tint) (Econst_int (Int.repr 1) tint)
                 tint)))
|}.

Definition f_apply := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_f, (tptr (Tfunction (tint :: nil) tint cc_default))) ::
                (_x, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'2, tint) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Etempvar _f (tptr (Tfunction (tint :: nil) tint cc_default)))
      ((Etempvar _x tint) :: nil))
    (Scall (Some _t'2)
      (Ederef (Etempvar _f (tptr (Tfunction (tint :: nil) tint cc_default)))
        (Tfunction (tint :: nil) tint cc_default))
      ((Etempvar _x tint) :: nil)))
  (Sreturn (Some (Ebinop Oadd (Etempvar _t'1 tint) (Etempvar _t'2 tint) tint))))
|}.

Definition f_ok_apply := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_t'2, tint) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _apply (Tfunction
                     ((tptr (Tfunction (tint :: nil) tint cc_default)) ::
                      tint :: nil) tint cc_default))
      ((Evar _twice (Tfunction (tint :: nil) tint cc_default)) ::
       (Econst_int (Int.repr 1) tint) :: nil))
    (Scall (Some _t'2)
      (Evar _apply (Tfunction
                     ((tptr (Tfunction (tint :: nil) tint cc_default)) ::
                      tint :: nil) tint cc_default))
      ((Evar _next (Tfunction (tint :: nil) tint cc_default)) ::
       (Econst_int (Int.repr 1) tint) :: nil)))
  (Sreturn (Some (Ebinop Oadd (Etempvar _t'1 tint) (Etempvar _t'2 tint) tint))))
|}.

Definition f_never := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_f,
                 (tptr (Tfunction (tint :: tint :: tint :: nil) tint
                         cc_default))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'2, tint) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Oeq
                 (Etempvar _f (tptr (Tfunction (tint :: tint :: tint :: nil)
                                      tint cc_default)))
                 (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
    (Sset _t'1 (Ecast (Econst_int (Int.repr 0) tint) tint))
    (Ssequence
      (Scall (Some _t'2)
        (Etempvar _f (tptr (Tfunction (tint :: tint :: tint :: nil) tint
                             cc_default)))
        ((Econst_int (Int.repr 1) tint) :: (Econst_int (Int.repr 2) tint) ::
         (Econst_int (Int.repr 3) tint) :: nil))
      (Sset _t'1 (Ecast (Etempvar _t'2 tint) tint))))
  (Sreturn (Some (Etempvar _t'1 tint))))
|}.

Definition f_ok_never := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall (Some _t'1)
    (Evar _never (Tfunction
                   ((tptr (Tfunction (tint :: tint :: tint :: nil) tint
                            cc_default)) :: nil) tint cc_default))
    ((Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) :: nil))
  (Sreturn (Some (Etempvar _t'1 tint))))
|}.

Definition f_value := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, (tptr (Tstruct _node noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sreturn (Some (Efield
                 (Ederef (Etempvar _n (tptr (Tstruct _node noattr)))
                   (Tstruct _node noattr)) _value tint)))
|}.

Definition f_is_big := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, (tptr (Tstruct _node noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sreturn (Some (Ebinop Ogt
                 (Efield
                   (Ederef (Etempvar _n (tptr (Tstruct _node noattr)))
                     (Tstruct _node noattr)) _value tint)
                 (Econst_int (Int.repr 100) tint) tint)))
|}.

Definition f_ask := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, (tptr (Tstruct _node noattr))) ::
                (_f,
                 (tptr (Tfunction ((tptr (Tstruct _node noattr)) :: nil) tint
                         cc_default))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall (Some _t'1)
    (Etempvar _f (tptr (Tfunction ((tptr (Tstruct _node noattr)) :: nil) tint
                         cc_default)))
    ((Etempvar _n (tptr (Tstruct _node noattr))) :: nil))
  (Sreturn (Some (Etempvar _t'1 tint))))
|}.

Definition f_ok_borrow := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_n, (tptr (Tstruct _node noattr))) :: (_r, tint) ::
               (_t'3, tint) :: (_t'2, tint) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Esizeof (Tstruct _node noattr) tulong) :: nil))
    (Sset _n (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _n (tptr (Tstruct _node noattr)))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _n (tptr (Tstruct _node noattr)))
            (Tstruct _node noattr)) _value tint)
        (Econst_int (Int.repr 1) tint))
      (Ssequence
        (Ssequence
          (Ssequence
            (Scall (Some _t'2)
              (Evar _ask (Tfunction
                           ((tptr (Tstruct _node noattr)) ::
                            (tptr (Tfunction
                                    ((tptr (Tstruct _node noattr)) :: nil)
                                    tint cc_default)) :: nil) tint
                           cc_default))
              ((Etempvar _n (tptr (Tstruct _node noattr))) ::
               (Evar _value (Tfunction ((tptr (Tstruct _node noattr)) :: nil)
                              tint cc_default)) :: nil))
            (Scall (Some _t'3)
              (Evar _ask (Tfunction
                           ((tptr (Tstruct _node noattr)) ::
                            (tptr (Tfunction
                                    ((tptr (Tstruct _node noattr)) :: nil)
                                    tint cc_default)) :: nil) tint
                           cc_default))
              ((Etempvar _n (tptr (Tstruct _node noattr))) ::
               (Evar _is_big (Tfunction
                               ((tptr (Tstruct _node noattr)) :: nil) tint
                               cc_default)) :: nil)))
          (Sset _r
            (Ebinop Oadd (Etempvar _t'2 tint) (Etempvar _t'3 tint) tint)))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _n (tptr (Tstruct _node noattr))) :: nil))
          (Sreturn (Some (Etempvar _r tint))))))))
|}.

Definition f_bad_ask_after_free := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_n, (tptr (Tstruct _node noattr))) :: (_t'2, tint) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Esizeof (Tstruct _node noattr) tulong) :: nil))
    (Sset _n (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _n (tptr (Tstruct _node noattr)))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _n (tptr (Tstruct _node noattr)))
            (Tstruct _node noattr)) _value tint)
        (Econst_int (Int.repr 1) tint))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _n (tptr (Tstruct _node noattr))) :: nil))
        (Ssequence
          (Scall (Some _t'2)
            (Evar _ask (Tfunction
                         ((tptr (Tstruct _node noattr)) ::
                          (tptr (Tfunction
                                  ((tptr (Tstruct _node noattr)) :: nil) tint
                                  cc_default)) :: nil) tint cc_default))
            ((Etempvar _n (tptr (Tstruct _node noattr))) ::
             (Evar _value (Tfunction ((tptr (Tstruct _node noattr)) :: nil)
                            tint cc_default)) :: nil))
          (Sreturn (Some (Etempvar _t'2 tint))))))))
|}.

Definition f_make := {|
  fn_return := (tptr (Tstruct _node noattr));
  fn_callconv := cc_default;
  fn_params := ((_value__1, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_n, (tptr (Tstruct _node noattr))) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Esizeof (Tstruct _node noattr) tulong) :: nil))
    (Sset _n (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Ebinop One (Etempvar _n (tptr (Tstruct _node noattr)))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
      (Sassign
        (Efield
          (Ederef (Etempvar _n (tptr (Tstruct _node noattr)))
            (Tstruct _node noattr)) _value tint) (Etempvar _value__1 tint))
      Sskip)
    (Sreturn (Some (Etempvar _n (tptr (Tstruct _node noattr)))))))
|}.

Definition f_discard := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, (tptr (Tstruct _node noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
  ((Etempvar _n (tptr (Tstruct _node noattr))) :: nil))
|}.

Definition v_ops__1 := {|
  gvar_info := (Tstruct _ops noattr);
  gvar_init := (Init_addrof _make (Ptrofs.repr 0) ::
                Init_addrof _discard (Ptrofs.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition f_ok_table := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_n, (tptr (Tstruct _node noattr))) ::
               (_t'1, (tptr (Tstruct _node noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Efield (Evar _ops__1 (Tstruct _ops noattr)) _make
        (tptr (Tfunction (tint :: nil) (tptr (Tstruct _node noattr))
                cc_default))) ((Econst_int (Int.repr 1) tint) :: nil))
    (Sset _n (Etempvar _t'1 (tptr (Tstruct _node noattr)))))
  (Ssequence
    (Scall None
      (Efield (Evar _ops__1 (Tstruct _ops noattr)) _discard
        (tptr (Tfunction ((tptr (Tstruct _node noattr)) :: nil) tvoid
                cc_default)))
      ((Etempvar _n (tptr (Tstruct _node noattr))) :: nil))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_bad_discard_twice := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_n, (tptr (Tstruct _node noattr))) ::
               (_t'1, (tptr (Tstruct _node noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Efield (Evar _ops__1 (Tstruct _ops noattr)) _make
        (tptr (Tfunction (tint :: nil) (tptr (Tstruct _node noattr))
                cc_default))) ((Econst_int (Int.repr 1) tint) :: nil))
    (Sset _n (Etempvar _t'1 (tptr (Tstruct _node noattr)))))
  (Ssequence
    (Scall None
      (Efield (Evar _ops__1 (Tstruct _ops noattr)) _discard
        (tptr (Tfunction ((tptr (Tstruct _node noattr)) :: nil) tvoid
                cc_default)))
      ((Etempvar _n (tptr (Tstruct _node noattr))) :: nil))
    (Ssequence
      (Scall None
        (Efield (Evar _ops__1 (Tstruct _ops noattr)) _discard
          (tptr (Tfunction ((tptr (Tstruct _node noattr)) :: nil) tvoid
                  cc_default)))
        ((Etempvar _n (tptr (Tstruct _node noattr))) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_bad_use_after_discard := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_n, (tptr (Tstruct _node noattr))) ::
               (_t'1, (tptr (Tstruct _node noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Efield (Evar _ops__1 (Tstruct _ops noattr)) _make
        (tptr (Tfunction (tint :: nil) (tptr (Tstruct _node noattr))
                cc_default))) ((Econst_int (Int.repr 1) tint) :: nil))
    (Sset _n (Etempvar _t'1 (tptr (Tstruct _node noattr)))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _n (tptr (Tstruct _node noattr)))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Scall None
        (Efield (Evar _ops__1 (Tstruct _ops noattr)) _discard
          (tptr (Tfunction ((tptr (Tstruct _node noattr)) :: nil) tvoid
                  cc_default)))
        ((Etempvar _n (tptr (Tstruct _node noattr))) :: nil))
      (Sreturn (Some (Efield
                       (Ederef (Etempvar _n (tptr (Tstruct _node noattr)))
                         (Tstruct _node noattr)) _value tint))))))
|}.

Definition f_bad_forgotten := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_n, (tptr (Tstruct _node noattr))) ::
               (_t'1, (tptr (Tstruct _node noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Efield (Evar _ops__1 (Tstruct _ops noattr)) _make
        (tptr (Tfunction (tint :: nil) (tptr (Tstruct _node noattr))
                cc_default))) ((Econst_int (Int.repr 1) tint) :: nil))
    (Sset _n (Etempvar _t'1 (tptr (Tstruct _node noattr)))))
  (Sreturn (Some (Ebinop Oeq (Etempvar _n (tptr (Tstruct _node noattr)))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint))))
|}.

Definition v_global := {|
  gvar_info := (tptr (Tstruct _node noattr));
  gvar_init := (Init_space 8 :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition f_bad_discard_global := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Efield (Evar _ops__1 (Tstruct _ops noattr)) _discard
      (tptr (Tfunction ((tptr (Tstruct _node noattr)) :: nil) tvoid
              cc_default)))
    ((Evar _global (tptr (Tstruct _node noattr))) :: nil))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition f_finish := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, (tptr (Tstruct _node noattr))) :: (_how, tlong) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Etempvar _n (tptr (Tstruct _node noattr))) :: nil))
  (Sreturn (Some (Ecast (Etempvar _how tlong) tint))))
|}.

Definition f_look := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, (tptr (Tstruct _node noattr))) :: (_how, tlong) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sreturn (Some (Ebinop Oadd
                 (Efield
                   (Ederef (Etempvar _n (tptr (Tstruct _node noattr)))
                     (Tstruct _node noattr)) _value tint)
                 (Ecast (Etempvar _how tlong) tint) tint)))
|}.

Definition f_use_twice := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, (tptr (Tstruct _node noattr))) ::
                (_f,
                 (tptr (Tfunction
                         ((tptr (Tstruct _node noattr)) :: tlong :: nil) tint
                         cc_default))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall (Some _t'1)
    (Etempvar _f (tptr (Tfunction
                         ((tptr (Tstruct _node noattr)) :: tlong :: nil) tint
                         cc_default)))
    ((Etempvar _n (tptr (Tstruct _node noattr))) ::
     (Econst_int (Int.repr 1) tint) :: nil))
  (Sreturn (Some (Ebinop Oadd (Etempvar _t'1 tint)
                   (Efield
                     (Ederef (Etempvar _n (tptr (Tstruct _node noattr)))
                       (Tstruct _node noattr)) _value tint) tint))))
|}.

Definition f_bad_different := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_n, (tptr (Tstruct _node noattr))) :: (_r, tint) ::
               (_t'3, tint) :: (_t'2, tint) ::
               (_t'1, (tptr (Tstruct _node noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _make (Tfunction (tint :: nil) (tptr (Tstruct _node noattr))
                    cc_default)) ((Econst_int (Int.repr 1) tint) :: nil))
    (Sset _n (Etempvar _t'1 (tptr (Tstruct _node noattr)))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _n (tptr (Tstruct _node noattr)))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _use_twice (Tfunction
                             ((tptr (Tstruct _node noattr)) ::
                              (tptr (Tfunction
                                      ((tptr (Tstruct _node noattr)) ::
                                       tlong :: nil) tint cc_default)) ::
                              nil) tint cc_default))
          ((Etempvar _n (tptr (Tstruct _node noattr))) ::
           (Evar _look (Tfunction
                         ((tptr (Tstruct _node noattr)) :: tlong :: nil) tint
                         cc_default)) :: nil))
        (Sset _r (Etempvar _t'2 tint)))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _n (tptr (Tstruct _node noattr))) :: nil))
        (Ssequence
          (Scall (Some _t'3)
            (Evar _finish (Tfunction
                            ((tptr (Tstruct _node noattr)) :: tlong :: nil)
                            tint cc_default))
            ((Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) ::
             (Econst_int (Int.repr 0) tint) :: nil))
          (Sreturn (Some (Ebinop Oadd (Etempvar _r tint) (Etempvar _t'3 tint)
                           tint))))))))
|}.

Definition f_bad_free_by_pointer := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_f,
                (tptr (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))) ::
               (_p, (tptr tint)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _f (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default)))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 4) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    (Ssequence
      (Scall None
        (Etempvar _f (tptr (Tfunction ((tptr tvoid) :: nil) tvoid cc_default)))
        ((Etempvar _p (tptr tint)) :: nil))
      (Ssequence
        (Scall None
          (Etempvar _f (tptr (Tfunction ((tptr tvoid) :: nil) tvoid
                               cc_default)))
          ((Etempvar _p (tptr tint)) :: nil))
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
(Composite _node Struct (Member_plain _value tint :: nil) noattr ::
 Composite _ops Struct
   (Member_plain _make
      (tptr (Tfunction (tint :: nil) (tptr (Tstruct _node noattr))
              cc_default)) ::
    Member_plain _discard
      (tptr (Tfunction ((tptr (Tstruct _node noattr)) :: nil) tvoid
              cc_default)) :: nil)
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
 (_twice, Gfun(Internal f_twice)) :: (_next, Gfun(Internal f_next)) ::
 (_apply, Gfun(Internal f_apply)) ::
 (_ok_apply, Gfun(Internal f_ok_apply)) ::
 (_never, Gfun(Internal f_never)) ::
 (_ok_never, Gfun(Internal f_ok_never)) ::
 (_value, Gfun(Internal f_value)) :: (_is_big, Gfun(Internal f_is_big)) ::
 (_ask, Gfun(Internal f_ask)) :: (_ok_borrow, Gfun(Internal f_ok_borrow)) ::
 (_bad_ask_after_free, Gfun(Internal f_bad_ask_after_free)) ::
 (_make, Gfun(Internal f_make)) :: (_discard, Gfun(Internal f_discard)) ::
 (_ops__1, Gvar v_ops__1) :: (_ok_table, Gfun(Internal f_ok_table)) ::
 (_bad_discard_twice, Gfun(Internal f_bad_discard_twice)) ::
 (_bad_use_after_discard, Gfun(Internal f_bad_use_after_discard)) ::
 (_bad_forgotten, Gfun(Internal f_bad_forgotten)) ::
 (_global, Gvar v_global) ::
 (_bad_discard_global, Gfun(Internal f_bad_discard_global)) ::
 (_finish, Gfun(Internal f_finish)) :: (_look, Gfun(Internal f_look)) ::
 (_use_twice, Gfun(Internal f_use_twice)) ::
 (_bad_different, Gfun(Internal f_bad_different)) ::
 (_bad_free_by_pointer, Gfun(Internal f_bad_free_by_pointer)) ::
 (_main, Gfun(Internal f_main)) :: nil).

Definition public_idents : list ident :=
(_main :: _bad_free_by_pointer :: _bad_different :: _bad_discard_global ::
 _bad_forgotten :: _bad_use_after_discard :: _bad_discard_twice ::
 _ok_table :: _bad_ask_after_free :: _ok_borrow :: _ok_never :: _ok_apply ::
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


