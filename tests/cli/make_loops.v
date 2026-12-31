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
  Definition source_file := "make_loops.c".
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
Definition _buffer : ident := $"buffer".
Definition _data : ident := $"data".
Definition _filled_sometimes : ident := $"filled_sometimes".
Definition _free : ident := $"free".
Definition _from_new : ident := $"from_new".
Definition _from_null : ident := $"from_null".
Definition _gives_up : ident := $"gives_up".
Definition _grows : ident := $"grows".
Definition _i : ident := $"i".
Definition _keeps_one : ident := $"keeps_one".
Definition _kept : ident := $"kept".
Definition _looks_first : ident := $"looks_first".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _memcpy : ident := $"memcpy".
Definition _n : ident := $"n".
Definition _name : ident := $"name".
Definition _never_filled : ident := $"never_filled".
Definition _not_released : ident := $"not_released".
Definition _old : ident := $"old".
Definition _only_name : ident := $"only_name".
Definition _only_twice : ident := $"only_twice".
Definition _other_field : ident := $"other_field".
Definition _p : ident := $"p".
Definition _pair : ident := $"pair".
Definition _put_back_late : ident := $"put_back_late".
Definition _puts_back : ident := $"puts_back".
Definition _read_too_early : ident := $"read_too_early".
Definition _s : ident := $"s".
Definition _same : ident := $"same".
Definition _size : ident := $"size".
Definition _still_there : ident := $"still_there".
Definition _t : ident := $"t".
Definition _text : ident := $"text".
Definition _twice_released : ident := $"twice_released".
Definition _used_after : ident := $"used_after".
Definition _with_copy : ident := $"with_copy".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.

Definition v_kept := {|
  gvar_info := (tptr tschar);
  gvar_init := (Init_space 8 :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition f_from_null := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (tptr tschar))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_old, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Swhile
      (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 0) tint) tint)
      (Ssequence
        (Sset _old (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar)))
        (Ssequence
          (Ssequence
            (Scall (Some _t'1)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default))
              ((Econst_int (Int.repr 8) tint) :: nil))
            (Sassign
              (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
              (Etempvar _t'1 (tptr tvoid))))
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _old (tptr tschar)) :: nil))
            (Sset _n
              (Ebinop Osub (Etempvar _n tint) (Econst_int (Int.repr 1) tint)
                tint))))))
    (Sreturn (Some (Econst_int (Int.repr 1) tint)))))
|}.

Definition f_from_new := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_i, tint) :: (_old, (tptr tschar)) :: (_t'2, (tptr tvoid)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign
    (Efield
      (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
        (Tstruct _buffer noattr)) _size tint) (Econst_int (Int.repr 8) tint))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 8) tint) :: nil))
      (Sassign
        (Efield
          (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
            (Tstruct _buffer noattr)) _data (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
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
              (Sset _old
                (Efield
                  (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                    (Tstruct _buffer noattr)) _data (tptr tschar)))
              (Ssequence
                (Ssequence
                  (Scall (Some _t'2)
                    (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                                    cc_default))
                    ((Econst_int (Int.repr 8) tint) :: nil))
                  (Sassign
                    (Efield
                      (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                        (Tstruct _buffer noattr)) _data (tptr tschar))
                    (Etempvar _t'2 (tptr tvoid))))
                (Scall None
                  (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                cc_default))
                  ((Etempvar _old (tptr tschar)) :: nil)))))
          (Sset _i
            (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
              tint))))
      (Sreturn (Some (Econst_int (Int.repr 1) tint))))))
|}.

Definition f_only_twice := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (tptr tschar))) :: nil);
  fn_vars := nil;
  fn_temps := ((_old, (tptr tschar)) :: (_t'2, (tptr tvoid)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sset _old (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar)))
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 16) tint) :: nil))
        (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
          (Etempvar _t'2 (tptr tvoid))))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _old (tptr tschar)) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 1) tint)))))))
|}.

Definition f_grows := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_old, (tptr tschar)) :: (_t'3, tint) ::
               (_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign
    (Efield
      (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
        (Tstruct _buffer noattr)) _size tint) (Econst_int (Int.repr 1) tint))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 1) tint) :: nil))
      (Sassign
        (Efield
          (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
            (Tstruct _buffer noattr)) _data (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    (Ssequence
      (Swhile
        (Ebinop Olt
          (Efield
            (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
              (Tstruct _buffer noattr)) _size tint) (Etempvar _n tint) tint)
        (Ssequence
          (Sset _old
            (Efield
              (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                (Tstruct _buffer noattr)) _data (tptr tschar)))
          (Ssequence
            (Ssequence
              (Scall (Some _t'2)
                (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                                cc_default))
                ((Ebinop Omul (Econst_int (Int.repr 2) tint)
                   (Efield
                     (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                       (Tstruct _buffer noattr)) _size tint) tint) :: nil))
              (Sassign
                (Efield
                  (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                    (Tstruct _buffer noattr)) _data (tptr tschar))
                (Etempvar _t'2 (tptr tvoid))))
            (Ssequence
              (Ssequence
                (Sifthenelse (Eunop Onotbool
                               (Efield
                                 (Ederef
                                   (Etempvar _b (tptr (Tstruct _buffer noattr)))
                                   (Tstruct _buffer noattr)) _data
                                 (tptr tschar)) tint)
                  (Sset _t'3 (Econst_int (Int.repr 1) tint))
                  (Sset _t'3
                    (Ecast
                      (Eunop Onotbool (Etempvar _old (tptr tschar)) tint)
                      tbool)))
                (Sifthenelse (Etempvar _t'3 tint)
                  (Ssequence
                    (Scall None
                      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                    cc_default))
                      ((Etempvar _old (tptr tschar)) :: nil))
                    (Sreturn (Some (Econst_int (Int.repr 1) tint))))
                  Sskip))
              (Ssequence
                (Scall None
                  (Evar _memcpy (Tfunction
                                  ((tptr tvoid) :: (tptr tvoid) :: tulong ::
                                   nil) (tptr tvoid) cc_default))
                  ((Efield
                     (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                       (Tstruct _buffer noattr)) _data (tptr tschar)) ::
                   (Etempvar _old (tptr tschar)) ::
                   (Efield
                     (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                       (Tstruct _buffer noattr)) _size tint) :: nil))
                (Ssequence
                  (Scall None
                    (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                  cc_default))
                    ((Etempvar _old (tptr tschar)) :: nil))
                  (Sassign
                    (Efield
                      (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                        (Tstruct _buffer noattr)) _size tint)
                    (Ebinop Omul (Econst_int (Int.repr 2) tint)
                      (Efield
                        (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                          (Tstruct _buffer noattr)) _size tint) tint))))))))
      (Sreturn (Some (Econst_int (Int.repr 1) tint))))))
|}.

Definition f_puts_back := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (tptr tschar))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_old, (tptr tschar)) :: (_t'2, (tptr tvoid)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Swhile
      (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 0) tint) tint)
      (Ssequence
        (Sset _old (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar)))
        (Ssequence
          (Ssequence
            (Scall (Some _t'2)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default))
              ((Econst_int (Int.repr 8) tint) :: nil))
            (Sassign
              (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
              (Etempvar _t'2 (tptr tvoid))))
          (Ssequence
            (Sifthenelse (Eunop Onotbool
                           (Ederef (Etempvar _s (tptr (tptr tschar)))
                             (tptr tschar)) tint)
              (Ssequence
                (Sassign
                  (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
                  (Etempvar _old (tptr tschar)))
                (Sreturn (Some (Econst_int (Int.repr 1) tint))))
              Sskip)
            (Ssequence
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Etempvar _old (tptr tschar)) :: nil))
              (Sset _n
                (Ebinop Osub (Etempvar _n tint)
                  (Econst_int (Int.repr 1) tint) tint)))))))
    (Sreturn (Some (Econst_int (Int.repr 1) tint)))))
|}.

Definition f_with_copy := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_old, (tptr tschar)) :: (_same, (tptr tschar)) ::
               (_t'2, (tptr tvoid)) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Sassign
    (Efield
      (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
        (Tstruct _buffer noattr)) _size tint) (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sassign
      (Efield
        (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
          (Tstruct _buffer noattr)) _data (tptr tschar))
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sloop
        (Ssequence
          Sskip
          (Ssequence
            (Ssequence
              (Ssequence
                (Sset _t'1 (Etempvar _n tint))
                (Sset _n
                  (Ebinop Osub (Etempvar _t'1 tint)
                    (Econst_int (Int.repr 1) tint) tint)))
              (Sifthenelse (Ebinop Ole (Etempvar _t'1 tint)
                             (Econst_int (Int.repr 0) tint) tint)
                Sbreak
                Sskip))
            (Ssequence
              (Sset _old
                (Efield
                  (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                    (Tstruct _buffer noattr)) _data (tptr tschar)))
              (Ssequence
                (Sset _same (Etempvar _old (tptr tschar)))
                (Ssequence
                  (Ssequence
                    (Scall (Some _t'2)
                      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                                      cc_default))
                      ((Econst_int (Int.repr 8) tint) :: nil))
                    (Sassign
                      (Efield
                        (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                          (Tstruct _buffer noattr)) _data (tptr tschar))
                      (Etempvar _t'2 (tptr tvoid))))
                  (Scall None
                    (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                  cc_default))
                    ((Etempvar _same (tptr tschar)) :: nil)))))))
        Sskip)
      (Sreturn (Some (Econst_int (Int.repr 1) tint))))))
|}.

Definition f_only_name := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr (Tstruct _pair noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_old, (tptr tschar)) :: (_t'2, (tptr tvoid)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sassign
      (Efield
        (Ederef (Etempvar _p (tptr (Tstruct _pair noattr)))
          (Tstruct _pair noattr)) _name (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 3) tint) tint)
      (Ssequence
        (Sset _old
          (Efield
            (Ederef (Etempvar _p (tptr (Tstruct _pair noattr)))
              (Tstruct _pair noattr)) _name (tptr tschar)))
        (Ssequence
          (Ssequence
            (Scall (Some _t'2)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default))
              ((Econst_int (Int.repr 16) tint) :: nil))
            (Sassign
              (Efield
                (Ederef (Etempvar _p (tptr (Tstruct _pair noattr)))
                  (Tstruct _pair noattr)) _name (tptr tschar))
              (Etempvar _t'2 (tptr tvoid))))
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _old (tptr tschar)) :: nil))))
      Sskip)
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _p (tptr (Tstruct _pair noattr)))
            (Tstruct _pair noattr)) _text (tptr tschar))
        (Econst_int (Int.repr 0) tint))
      (Sreturn (Some (Econst_int (Int.repr 1) tint))))))
|}.

Definition f_gives_up := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign
    (Efield
      (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
        (Tstruct _buffer noattr)) _size tint) (Econst_int (Int.repr 8) tint))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 8) tint) :: nil))
      (Sassign
        (Efield
          (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
            (Tstruct _buffer noattr)) _data (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    (Ssequence
      (Sifthenelse (Eunop Onotbool
                     (Efield
                       (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                         (Tstruct _buffer noattr)) _data (tptr tschar)) tint)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))
        Sskip)
      (Ssequence
        (Sset _t
          (Efield
            (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
              (Tstruct _buffer noattr)) _data (tptr tschar)))
        (Ssequence
          (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                         (Econst_int (Int.repr 1) tint) tint)
            (Ssequence
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Etempvar _t (tptr tschar)) :: nil))
              (Ssequence
                (Sassign
                  (Efield
                    (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                      (Tstruct _buffer noattr)) _data (tptr tschar))
                  (Econst_int (Int.repr 0) tint))
                (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
            Sskip)
          (Ssequence
            (Sassign
              (Ederef
                (Ebinop Oadd (Etempvar _t (tptr tschar))
                  (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
              (Econst_int (Int.repr 0) tint))
            (Sreturn (Some (Econst_int (Int.repr 1) tint)))))))))
|}.

Definition f_looks_first := {|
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
      (Sifthenelse (Ebinop Oeq (Etempvar _old (tptr tschar))
                     (Ederef (Etempvar _s (tptr (tptr tschar)))
                       (tptr tschar)) tint)
        (Sset _n (Econst_int (Int.repr 0) tint))
        Sskip)
      (Ssequence
        (Swhile
          (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 0) tint) tint)
          (Ssequence
            (Sset _old
              (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar)))
            (Ssequence
              (Sifthenelse (Etempvar _old (tptr tschar))
                (Sassign
                  (Ederef
                    (Ebinop Oadd (Etempvar _old (tptr tschar))
                      (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
                  (Econst_int (Int.repr 0) tint))
                Sskip)
              (Sset _n
                (Ebinop Osub (Etempvar _n tint)
                  (Econst_int (Int.repr 1) tint) tint)))))
        (Sreturn (Some (Econst_int (Int.repr 1) tint)))))))
|}.

Definition f_main := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_s, (tptr tschar)) :: (_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _from_null (Tfunction ((tptr (tptr tschar)) :: tint :: nil) tint
                         cc_default))
      ((Eaddrof (Evar _s (tptr tschar)) (tptr (tptr tschar))) ::
       (Econst_int (Int.repr 3) tint) :: nil))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Evar _s (tptr tschar)) :: nil))
      (Ssequence
        (Scall None
          (Evar _from_new (Tfunction
                            ((tptr (Tstruct _buffer noattr)) :: tint :: nil)
                            tint cc_default))
          ((Eaddrof (Evar _b (Tstruct _buffer noattr))
             (tptr (Tstruct _buffer noattr))) ::
           (Econst_int (Int.repr 3) tint) :: nil))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar)) ::
             nil))
          (Ssequence
            (Scall None
              (Evar _puts_back (Tfunction
                                 ((tptr (tptr tschar)) :: tint :: nil) tint
                                 cc_default))
              ((Eaddrof (Evar _s (tptr tschar)) (tptr (tptr tschar))) ::
               (Econst_int (Int.repr 3) tint) :: nil))
            (Ssequence
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default)) ((Evar _s (tptr tschar)) :: nil))
              (Ssequence
                (Scall None
                  (Evar _grows (Tfunction
                                 ((tptr (Tstruct _buffer noattr)) :: tint ::
                                  nil) tint cc_default))
                  ((Eaddrof (Evar _b (Tstruct _buffer noattr))
                     (tptr (Tstruct _buffer noattr))) ::
                   (Econst_int (Int.repr 100) tint) :: nil))
                (Ssequence
                  (Scall None
                    (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                  cc_default))
                    ((Efield (Evar _b (Tstruct _buffer noattr)) _data
                       (tptr tschar)) :: nil))
                  (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition f_never_filled := {|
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
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _old (tptr tschar)) :: nil))
          (Sset _n
            (Ebinop Osub (Etempvar _n tint) (Econst_int (Int.repr 1) tint)
              tint))))))
  (Sreturn (Some (Econst_int (Int.repr 1) tint))))
|}.

Definition f_filled_sometimes := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_old, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign
    (Efield
      (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
        (Tstruct _buffer noattr)) _size tint) (Etempvar _n tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 3) tint) tint)
      (Sassign
        (Efield
          (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
            (Tstruct _buffer noattr)) _data (tptr tschar))
        (Econst_int (Int.repr 0) tint))
      Sskip)
    (Ssequence
      (Sset _old
        (Efield
          (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
            (Tstruct _buffer noattr)) _data (tptr tschar)))
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 8) tint) :: nil))
          (Sassign
            (Efield
              (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                (Tstruct _buffer noattr)) _data (tptr tschar))
            (Etempvar _t'1 (tptr tvoid))))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _old (tptr tschar)) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 1) tint))))))))
|}.

Definition f_read_too_early := {|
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

Definition f_other_field := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr (Tstruct _pair noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_old, (tptr tschar)) :: (_t'2, (tptr tvoid)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sassign
      (Efield
        (Ederef (Etempvar _p (tptr (Tstruct _pair noattr)))
          (Tstruct _pair noattr)) _name (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sset _old
      (Efield
        (Ederef (Etempvar _p (tptr (Tstruct _pair noattr)))
          (Tstruct _pair noattr)) _text (tptr tschar)))
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 8) tint) :: nil))
        (Sassign
          (Efield
            (Ederef (Etempvar _p (tptr (Tstruct _pair noattr)))
              (Tstruct _pair noattr)) _text (tptr tschar))
          (Etempvar _t'2 (tptr tvoid))))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _old (tptr tschar)) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 1) tint)))))))
|}.

Definition f_twice_released := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (tptr tschar))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_old, (tptr tschar)) :: (_t'2, (tptr tvoid)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Swhile
      (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 0) tint) tint)
      (Ssequence
        (Sset _old (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar)))
        (Ssequence
          (Ssequence
            (Scall (Some _t'2)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default))
              ((Econst_int (Int.repr 8) tint) :: nil))
            (Sassign
              (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
              (Etempvar _t'2 (tptr tvoid))))
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _old (tptr tschar)) :: nil))
            (Ssequence
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Etempvar _old (tptr tschar)) :: nil))
              (Sset _n
                (Ebinop Osub (Etempvar _n tint)
                  (Econst_int (Int.repr 1) tint) tint)))))))
    (Sreturn (Some (Econst_int (Int.repr 1) tint)))))
|}.

Definition f_used_after := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_old, (tptr tschar)) :: (_t'2, (tptr tvoid)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign
    (Efield
      (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
        (Tstruct _buffer noattr)) _size tint) (Econst_int (Int.repr 8) tint))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 8) tint) :: nil))
      (Sassign
        (Efield
          (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
            (Tstruct _buffer noattr)) _data (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    (Ssequence
      (Swhile
        (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 0) tint) tint)
        (Ssequence
          (Sset _old
            (Efield
              (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                (Tstruct _buffer noattr)) _data (tptr tschar)))
          (Ssequence
            (Ssequence
              (Scall (Some _t'2)
                (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                                cc_default))
                ((Econst_int (Int.repr 8) tint) :: nil))
              (Sassign
                (Efield
                  (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                    (Tstruct _buffer noattr)) _data (tptr tschar))
                (Etempvar _t'2 (tptr tvoid))))
            (Ssequence
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Etempvar _old (tptr tschar)) :: nil))
              (Ssequence
                (Sifthenelse (Etempvar _old (tptr tschar))
                  (Sassign
                    (Ederef
                      (Ebinop Oadd (Etempvar _old (tptr tschar))
                        (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
                    (Econst_int (Int.repr 1) tint))
                  Sskip)
                (Sset _n
                  (Ebinop Osub (Etempvar _n tint)
                    (Econst_int (Int.repr 1) tint) tint)))))))
      (Sreturn (Some (Econst_int (Int.repr 1) tint))))))
|}.

Definition f_still_there := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (tptr tschar))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_old, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Swhile
      (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 0) tint) tint)
      (Ssequence
        (Sset _old (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar)))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _old (tptr tschar)) :: nil))
          (Sset _n
            (Ebinop Osub (Etempvar _n tint) (Econst_int (Int.repr 1) tint)
              tint)))))
    (Sreturn (Some (Econst_int (Int.repr 1) tint)))))
|}.

Definition f_put_back_late := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (tptr tschar))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_old, (tptr tschar)) :: (_t'2, (tptr tvoid)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 0) tint) tint)
      (Ssequence
        (Sset _old (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar)))
        (Ssequence
          (Ssequence
            (Scall (Some _t'2)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default))
              ((Econst_int (Int.repr 8) tint) :: nil))
            (Sassign
              (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
              (Etempvar _t'2 (tptr tvoid))))
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _old (tptr tschar)) :: nil))
            (Sifthenelse (Eunop Onotbool
                           (Ederef (Etempvar _s (tptr (tptr tschar)))
                             (tptr tschar)) tint)
              (Sassign
                (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
                (Etempvar _old (tptr tschar)))
              Sskip))))
      Sskip)
    (Sreturn (Some (Econst_int (Int.repr 1) tint)))))
|}.

Definition f_not_released := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_old, (tptr tschar)) :: (_t'2, (tptr tvoid)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign
    (Efield
      (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
        (Tstruct _buffer noattr)) _size tint) (Econst_int (Int.repr 8) tint))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 8) tint) :: nil))
      (Sassign
        (Efield
          (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
            (Tstruct _buffer noattr)) _data (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    (Ssequence
      (Swhile
        (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 0) tint) tint)
        (Ssequence
          (Sset _old
            (Efield
              (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                (Tstruct _buffer noattr)) _data (tptr tschar)))
          (Ssequence
            (Ssequence
              (Scall (Some _t'2)
                (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                                cc_default))
                ((Econst_int (Int.repr 8) tint) :: nil))
              (Sassign
                (Efield
                  (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                    (Tstruct _buffer noattr)) _data (tptr tschar))
                (Etempvar _t'2 (tptr tvoid))))
            (Ssequence
              (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                             (Econst_int (Int.repr 1) tint) tint)
                (Scall None
                  (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                cc_default))
                  ((Etempvar _old (tptr tschar)) :: nil))
                Sskip)
              (Sset _n
                (Ebinop Osub (Etempvar _n tint)
                  (Econst_int (Int.repr 1) tint) tint))))))
      (Sreturn (Some (Econst_int (Int.repr 1) tint))))))
|}.

Definition f_keeps_one := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (tptr tschar))) :: nil);
  fn_vars := nil;
  fn_temps := ((_old, (tptr tschar)) :: (_t'2, (tptr tvoid)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sset _old (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar)))
    (Ssequence
      (Sassign (Evar _kept (tptr tschar)) (Etempvar _old (tptr tschar)))
      (Ssequence
        (Ssequence
          (Scall (Some _t'2)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 8) tint) :: nil))
          (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
            (Etempvar _t'2 (tptr tvoid))))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _old (tptr tschar)) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 1) tint))))))))
|}.

Definition composites : list composite_definition :=
(Composite _buffer Struct
   (Member_plain _size tint :: Member_plain _data (tptr tschar) :: nil)
   noattr ::
 Composite _pair Struct
   (Member_plain _name (tptr tschar) :: Member_plain _text (tptr tschar) ::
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
 (_memcpy,
   Gfun(External (EF_external "memcpy"
                   (mksignature (AST.Xptr :: AST.Xptr :: AST.Xlong :: nil)
                     AST.Xptr cc_default))
     ((tptr tvoid) :: (tptr tvoid) :: tulong :: nil) (tptr tvoid)
     cc_default)) :: (_kept, Gvar v_kept) ::
 (_from_null, Gfun(Internal f_from_null)) ::
 (_from_new, Gfun(Internal f_from_new)) ::
 (_only_twice, Gfun(Internal f_only_twice)) ::
 (_grows, Gfun(Internal f_grows)) ::
 (_puts_back, Gfun(Internal f_puts_back)) ::
 (_with_copy, Gfun(Internal f_with_copy)) ::
 (_only_name, Gfun(Internal f_only_name)) ::
 (_gives_up, Gfun(Internal f_gives_up)) ::
 (_looks_first, Gfun(Internal f_looks_first)) ::
 (_main, Gfun(Internal f_main)) ::
 (_never_filled, Gfun(Internal f_never_filled)) ::
 (_filled_sometimes, Gfun(Internal f_filled_sometimes)) ::
 (_read_too_early, Gfun(Internal f_read_too_early)) ::
 (_other_field, Gfun(Internal f_other_field)) ::
 (_twice_released, Gfun(Internal f_twice_released)) ::
 (_used_after, Gfun(Internal f_used_after)) ::
 (_still_there, Gfun(Internal f_still_there)) ::
 (_put_back_late, Gfun(Internal f_put_back_late)) ::
 (_not_released, Gfun(Internal f_not_released)) ::
 (_keeps_one, Gfun(Internal f_keeps_one)) :: nil).

Definition public_idents : list ident :=
(_keeps_one :: _not_released :: _put_back_late :: _still_there ::
 _used_after :: _twice_released :: _other_field :: _read_too_early ::
 _filled_sometimes :: _never_filled :: _main :: _looks_first :: _gives_up ::
 _only_name :: _with_copy :: _puts_back :: _grows :: _only_twice ::
 _from_new :: _from_null :: _kept :: _memcpy :: _free :: _malloc ::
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


