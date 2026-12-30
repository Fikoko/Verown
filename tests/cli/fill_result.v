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
  Definition source_file := "tests/cli/fill_result.c".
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
Definition _buf : ident := $"buf".
Definition _c : ident := $"c".
Definition _data : ident := $"data".
Definition _fill : ident := $"fill".
Definition _fill_cases : ident := $"fill_cases".
Definition _fill_compared : ident := $"fill_compared".
Definition _fill_first_null : ident := $"fill_first_null".
Definition _fill_inner : ident := $"fill_inner".
Definition _fill_lost : ident := $"fill_lost".
Definition _fill_number : ident := $"fill_number".
Definition _fill_text : ident := $"fill_text".
Definition _fill_through : ident := $"fill_through".
Definition _fill_undone : ident := $"fill_undone".
Definition _free : ident := $"free".
Definition _id : ident := $"id".
Definition _in : ident := $"in".
Definition _leak_changed : ident := $"leak_changed".
Definition _leak_lost : ident := $"leak_lost".
Definition _leak_number : ident := $"leak_number".
Definition _leak_through : ident := $"leak_through".
Definition _leak_two : ident := $"leak_two".
Definition _leak_wrong_way : ident := $"leak_wrong_way".
Definition _len : ident := $"len".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _n : ident := $"n".
Definition _ok : ident := $"ok".
Definition _ok_cases : ident := $"ok_cases".
Definition _ok_compared : ident := $"ok_compared".
Definition _ok_fill : ident := $"ok_fill".
Definition _ok_first_null : ident := $"ok_first_null".
Definition _ok_inner : ident := $"ok_inner".
Definition _ok_text : ident := $"ok_text".
Definition _ok_two : ident := $"ok_two".
Definition _ok_undone : ident := $"ok_undone".
Definition _outer : ident := $"outer".
Definition _p : ident := $"p".
Definition _s : ident := $"s".
Definition _strcpy : ident := $"strcpy".
Definition _strlen : ident := $"strlen".
Definition _t : ident := $"t".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.

Definition f_fill := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr (Tstruct _buf noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Etempvar _n tint) :: nil))
    (Sassign
      (Efield
        (Ederef (Etempvar _p (tptr (Tstruct _buf noattr)))
          (Tstruct _buf noattr)) _data (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool
                   (Efield
                     (Ederef (Etempvar _p (tptr (Tstruct _buf noattr)))
                       (Tstruct _buf noattr)) _data (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _p (tptr (Tstruct _buf noattr)))
            (Tstruct _buf noattr)) _len tint) (Etempvar _n tint))
      (Sreturn (Some (Econst_int (Int.repr 1) tint))))))
|}.

Definition f_fill_text := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr (Tstruct _buf noattr))) :: (_s, (tptr tschar)) ::
                nil);
  fn_vars := nil;
  fn_temps := ((_t'2, (tptr tvoid)) :: (_t'1, tulong) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _strlen (Tfunction ((tptr tschar) :: nil) tulong cc_default))
        ((Etempvar _s (tptr tschar)) :: nil))
      (Scall (Some _t'2)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Ebinop Oadd (Etempvar _t'1 tulong) (Econst_int (Int.repr 1) tint)
           tulong) :: nil)))
    (Sassign
      (Efield
        (Ederef (Etempvar _p (tptr (Tstruct _buf noattr)))
          (Tstruct _buf noattr)) _data (tptr tschar))
      (Etempvar _t'2 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool
                   (Efield
                     (Ederef (Etempvar _p (tptr (Tstruct _buf noattr)))
                       (Tstruct _buf noattr)) _data (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _strcpy (Tfunction ((tptr tschar) :: (tptr tschar) :: nil)
                        (tptr tschar) cc_default))
        ((Efield
           (Ederef (Etempvar _p (tptr (Tstruct _buf noattr)))
             (Tstruct _buf noattr)) _data (tptr tschar)) ::
         (Etempvar _s (tptr tschar)) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 1) tint))))))
|}.

Definition f_fill_inner := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr (Tstruct _outer noattr))) ::
                (_s, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _fill_text (Tfunction
                         ((tptr (Tstruct _buf noattr)) :: (tptr tschar) ::
                          nil) tint cc_default))
      ((Eaddrof
         (Efield
           (Ederef (Etempvar _p (tptr (Tstruct _outer noattr)))
             (Tstruct _outer noattr)) _in (Tstruct _buf noattr))
         (tptr (Tstruct _buf noattr))) :: (Etempvar _s (tptr tschar)) :: nil))
    (Sifthenelse (Eunop Onotbool (Etempvar _t'1 tint) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip))
  (Ssequence
    (Sassign
      (Efield
        (Ederef (Etempvar _p (tptr (Tstruct _outer noattr)))
          (Tstruct _outer noattr)) _id tint) (Econst_int (Int.repr 1) tint))
    (Sreturn (Some (Econst_int (Int.repr 1) tint)))))
|}.

Definition f_fill_compared := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr (Tstruct _buf noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Etempvar _n tint) :: nil))
    (Sassign
      (Efield
        (Ederef (Etempvar _p (tptr (Tstruct _buf noattr)))
          (Tstruct _buf noattr)) _data (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Sreturn (Some (Ebinop One
                   (Efield
                     (Ederef (Etempvar _p (tptr (Tstruct _buf noattr)))
                       (Tstruct _buf noattr)) _data (tptr tschar))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint))))
|}.

Definition f_fill_first_null := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr (Tstruct _buf noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign
    (Efield
      (Ederef (Etempvar _p (tptr (Tstruct _buf noattr)))
        (Tstruct _buf noattr)) _data (tptr tschar))
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Etempvar _n tint) :: nil))
      (Sset _t (Etempvar _t'1 (tptr tvoid))))
    (Ssequence
      (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))
        Sskip)
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _p (tptr (Tstruct _buf noattr)))
              (Tstruct _buf noattr)) _data (tptr tschar))
          (Etempvar _t (tptr tschar)))
        (Sreturn (Some (Econst_int (Int.repr 1) tint)))))))
|}.

Definition f_fill_undone := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr (Tstruct _buf noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Etempvar _n tint) :: nil))
    (Sassign
      (Efield
        (Ederef (Etempvar _p (tptr (Tstruct _buf noattr)))
          (Tstruct _buf noattr)) _data (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool
                   (Efield
                     (Ederef (Etempvar _p (tptr (Tstruct _buf noattr)))
                       (Tstruct _buf noattr)) _data (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                     (Econst_int (Int.repr 7) tint) tint)
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield
               (Ederef (Etempvar _p (tptr (Tstruct _buf noattr)))
                 (Tstruct _buf noattr)) _data (tptr tschar)) :: nil))
          (Ssequence
            (Sassign
              (Efield
                (Ederef (Etempvar _p (tptr (Tstruct _buf noattr)))
                  (Tstruct _buf noattr)) _data (tptr tschar))
              (Econst_int (Int.repr 0) tint))
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
        Sskip)
      (Sreturn (Some (Econst_int (Int.repr 1) tint))))))
|}.

Definition f_fill_cases := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr (Tstruct _buf noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign
    (Efield
      (Ederef (Etempvar _p (tptr (Tstruct _buf noattr)))
        (Tstruct _buf noattr)) _data (tptr tschar))
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sswitch (Etempvar _n tint)
      (LScons (Some 1)
        Sskip
        (LScons (Some 3)
          (Ssequence
            (Sassign
              (Efield
                (Ederef (Etempvar _p (tptr (Tstruct _buf noattr)))
                  (Tstruct _buf noattr)) _len tint)
              (Econst_int (Int.repr 0) tint))
            (Sreturn (Some (Econst_int (Int.repr 0) tint))))
          (LScons None
            (Ssequence
              (Ssequence
                (Scall (Some _t'1)
                  (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                                  cc_default))
                  ((Econst_int (Int.repr 8) tint) :: nil))
                (Sassign
                  (Efield
                    (Ederef (Etempvar _p (tptr (Tstruct _buf noattr)))
                      (Tstruct _buf noattr)) _data (tptr tschar))
                  (Etempvar _t'1 (tptr tvoid))))
              (Sifthenelse (Eunop Onotbool
                             (Efield
                               (Ederef
                                 (Etempvar _p (tptr (Tstruct _buf noattr)))
                                 (Tstruct _buf noattr)) _data (tptr tschar))
                             tint)
                (Sreturn (Some (Econst_int (Int.repr 0) tint)))
                Sskip))
            LSnil))))
    (Sreturn (Some (Econst_int (Int.repr 1) tint)))))
|}.

Definition f_fill_lost := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr (Tstruct _buf noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Etempvar _n tint) :: nil))
    (Sassign
      (Efield
        (Ederef (Etempvar _p (tptr (Tstruct _buf noattr)))
          (Tstruct _buf noattr)) _data (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                   (Econst_int (Int.repr 3) tint) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Sreturn (Some (Econst_int (Int.repr 1) tint)))))
|}.

Definition f_fill_number := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr (Tstruct _buf noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Etempvar _n tint) :: nil))
    (Sassign
      (Efield
        (Ederef (Etempvar _p (tptr (Tstruct _buf noattr)))
          (Tstruct _buf noattr)) _data (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool
                   (Efield
                     (Ederef (Etempvar _p (tptr (Tstruct _buf noattr)))
                       (Tstruct _buf noattr)) _data (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Sreturn (Some (Etempvar _n tint)))))
|}.

Definition f_fill_through := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr (Tstruct _buf noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign
    (Efield
      (Ederef (Etempvar _p (tptr (Tstruct _buf noattr)))
        (Tstruct _buf noattr)) _data (tptr tschar))
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sswitch (Etempvar _n tint)
      (LScons (Some 1)
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 4) tint) :: nil))
          (Sassign
            (Efield
              (Ederef (Etempvar _p (tptr (Tstruct _buf noattr)))
                (Tstruct _buf noattr)) _data (tptr tschar))
            (Etempvar _t'1 (tptr tvoid))))
        (LScons (Some 2)
          (Sreturn (Some (Econst_int (Int.repr 0) tint)))
          (LScons None
            (Ssequence
              (Ssequence
                (Scall (Some _t'2)
                  (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                                  cc_default))
                  ((Econst_int (Int.repr 8) tint) :: nil))
                (Sassign
                  (Efield
                    (Ederef (Etempvar _p (tptr (Tstruct _buf noattr)))
                      (Tstruct _buf noattr)) _data (tptr tschar))
                  (Etempvar _t'2 (tptr tvoid))))
              (Sifthenelse (Eunop Onotbool
                             (Efield
                               (Ederef
                                 (Etempvar _p (tptr (Tstruct _buf noattr)))
                                 (Tstruct _buf noattr)) _data (tptr tschar))
                             tint)
                (Sreturn (Some (Econst_int (Int.repr 0) tint)))
                Sskip))
            LSnil))))
    (Sreturn (Some (Econst_int (Int.repr 1) tint)))))
|}.

Definition f_ok_fill := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buf noattr)) :: nil);
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall (Some _t'1)
    (Evar _fill (Tfunction ((tptr (Tstruct _buf noattr)) :: tint :: nil) tint
                  cc_default))
    ((Eaddrof (Evar _b (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) ::
     (Etempvar _n tint) :: nil))
  (Sifthenelse (Etempvar _t'1 tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield (Evar _b (Tstruct _buf noattr)) _data (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_ok_text := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr tschar)) :: nil);
  fn_vars := ((_b, (Tstruct _buf noattr)) :: nil);
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall (Some _t'1)
    (Evar _fill_text (Tfunction
                       ((tptr (Tstruct _buf noattr)) :: (tptr tschar) :: nil)
                       tint cc_default))
    ((Eaddrof (Evar _b (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) ::
     (Etempvar _s (tptr tschar)) :: nil))
  (Sifthenelse (Etempvar _t'1 tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield (Evar _b (Tstruct _buf noattr)) _data (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_ok_inner := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr tschar)) :: nil);
  fn_vars := ((_b, (Tstruct _outer noattr)) :: nil);
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _fill_inner (Tfunction
                          ((tptr (Tstruct _outer noattr)) :: (tptr tschar) ::
                           nil) tint cc_default))
      ((Eaddrof (Evar _b (Tstruct _outer noattr))
         (tptr (Tstruct _outer noattr))) :: (Etempvar _s (tptr tschar)) ::
       nil))
    (Sifthenelse (Eunop Onotbool (Etempvar _t'1 tint) tint)
      (Sreturn None)
      Sskip))
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Efield
       (Efield (Evar _b (Tstruct _outer noattr)) _in (Tstruct _buf noattr))
       _data (tptr tschar)) :: nil)))
|}.

Definition f_ok_compared := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buf noattr)) :: nil);
  fn_temps := ((_ok, tint) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _fill_compared (Tfunction
                             ((tptr (Tstruct _buf noattr)) :: tint :: nil)
                             tint cc_default))
      ((Eaddrof (Evar _b (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) ::
       (Etempvar _n tint) :: nil))
    (Sset _ok (Etempvar _t'1 tint)))
  (Sifthenelse (Etempvar _ok tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield (Evar _b (Tstruct _buf noattr)) _data (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_ok_first_null := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buf noattr)) :: nil);
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _fill_first_null (Tfunction
                               ((tptr (Tstruct _buf noattr)) :: tint :: nil)
                               tint cc_default))
      ((Eaddrof (Evar _b (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) ::
       (Etempvar _n tint) :: nil))
    (Sifthenelse (Ebinop Oeq (Etempvar _t'1 tint)
                   (Econst_int (Int.repr 0) tint) tint)
      (Sreturn None)
      Sskip))
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Efield (Evar _b (Tstruct _buf noattr)) _data (tptr tschar)) :: nil)))
|}.

Definition f_ok_undone := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buf noattr)) :: nil);
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall (Some _t'1)
    (Evar _fill_undone (Tfunction
                         ((tptr (Tstruct _buf noattr)) :: tint :: nil) tint
                         cc_default))
    ((Eaddrof (Evar _b (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) ::
     (Etempvar _n tint) :: nil))
  (Sifthenelse (Etempvar _t'1 tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield (Evar _b (Tstruct _buf noattr)) _data (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_ok_cases := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buf noattr)) :: nil);
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall (Some _t'1)
    (Evar _fill_cases (Tfunction
                        ((tptr (Tstruct _buf noattr)) :: tint :: nil) tint
                        cc_default))
    ((Eaddrof (Evar _b (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) ::
     (Etempvar _n tint) :: nil))
  (Sifthenelse (Etempvar _t'1 tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield (Evar _b (Tstruct _buf noattr)) _data (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_ok_two := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buf noattr)) :: (_c, (Tstruct _buf noattr)) ::
              nil);
  fn_temps := ((_t'2, tint) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _fill (Tfunction ((tptr (Tstruct _buf noattr)) :: tint :: nil)
                    tint cc_default))
      ((Eaddrof (Evar _b (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) ::
       (Etempvar _n tint) :: nil))
    (Sifthenelse (Eunop Onotbool (Etempvar _t'1 tint) tint)
      (Sreturn None)
      Sskip))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _fill (Tfunction ((tptr (Tstruct _buf noattr)) :: tint :: nil)
                      tint cc_default))
        ((Eaddrof (Evar _c (Tstruct _buf noattr))
           (tptr (Tstruct _buf noattr))) :: (Etempvar _n tint) :: nil))
      (Sifthenelse (Eunop Onotbool (Etempvar _t'2 tint) tint)
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _b (Tstruct _buf noattr)) _data (tptr tschar)) ::
             nil))
          (Sreturn None))
        Sskip))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield (Evar _b (Tstruct _buf noattr)) _data (tptr tschar)) :: nil))
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield (Evar _c (Tstruct _buf noattr)) _data (tptr tschar)) :: nil)))))
|}.

Definition f_leak_lost := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buf noattr)) :: nil);
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall (Some _t'1)
    (Evar _fill_lost (Tfunction ((tptr (Tstruct _buf noattr)) :: tint :: nil)
                       tint cc_default))
    ((Eaddrof (Evar _b (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) ::
     (Etempvar _n tint) :: nil))
  (Sifthenelse (Etempvar _t'1 tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield (Evar _b (Tstruct _buf noattr)) _data (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_leak_number := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buf noattr)) :: nil);
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall (Some _t'1)
    (Evar _fill_number (Tfunction
                         ((tptr (Tstruct _buf noattr)) :: tint :: nil) tint
                         cc_default))
    ((Eaddrof (Evar _b (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) ::
     (Etempvar _n tint) :: nil))
  (Sifthenelse (Etempvar _t'1 tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield (Evar _b (Tstruct _buf noattr)) _data (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_leak_through := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buf noattr)) :: nil);
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall (Some _t'1)
    (Evar _fill_through (Tfunction
                          ((tptr (Tstruct _buf noattr)) :: tint :: nil) tint
                          cc_default))
    ((Eaddrof (Evar _b (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) ::
     (Etempvar _n tint) :: nil))
  (Sifthenelse (Etempvar _t'1 tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield (Evar _b (Tstruct _buf noattr)) _data (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_leak_wrong_way := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buf noattr)) :: nil);
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall (Some _t'1)
    (Evar _fill (Tfunction ((tptr (Tstruct _buf noattr)) :: tint :: nil) tint
                  cc_default))
    ((Eaddrof (Evar _b (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) ::
     (Etempvar _n tint) :: nil))
  (Sifthenelse (Eunop Onotbool (Etempvar _t'1 tint) tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield (Evar _b (Tstruct _buf noattr)) _data (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_leak_two := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buf noattr)) :: (_c, (Tstruct _buf noattr)) ::
              nil);
  fn_temps := ((_t'2, tint) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _fill (Tfunction ((tptr (Tstruct _buf noattr)) :: tint :: nil)
                    tint cc_default))
      ((Eaddrof (Evar _b (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) ::
       (Etempvar _n tint) :: nil))
    (Sifthenelse (Eunop Onotbool (Etempvar _t'1 tint) tint)
      (Sreturn None)
      Sskip))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _fill (Tfunction ((tptr (Tstruct _buf noattr)) :: tint :: nil)
                      tint cc_default))
        ((Eaddrof (Evar _c (Tstruct _buf noattr))
           (tptr (Tstruct _buf noattr))) :: (Etempvar _n tint) :: nil))
      (Sifthenelse (Eunop Onotbool (Etempvar _t'2 tint) tint)
        (Sreturn None)
        Sskip))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield (Evar _b (Tstruct _buf noattr)) _data (tptr tschar)) :: nil))
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield (Evar _c (Tstruct _buf noattr)) _data (tptr tschar)) :: nil)))))
|}.

Definition f_leak_changed := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buf noattr)) :: nil);
  fn_temps := ((_ok, tint) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _fill (Tfunction ((tptr (Tstruct _buf noattr)) :: tint :: nil)
                    tint cc_default))
      ((Eaddrof (Evar _b (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) ::
       (Etempvar _n tint) :: nil))
    (Sset _ok (Etempvar _t'1 tint)))
  (Ssequence
    (Sset _ok (Econst_int (Int.repr 0) tint))
    (Sifthenelse (Etempvar _ok tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield (Evar _b (Tstruct _buf noattr)) _data (tptr tschar)) :: nil))
      Sskip)))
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
(Composite _buf Struct
   (Member_plain _data (tptr tschar) :: Member_plain _len tint :: nil)
   noattr ::
 Composite _outer Struct
   (Member_plain _id tint :: Member_plain _in (Tstruct _buf noattr) :: nil)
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
 (_strcpy,
   Gfun(External (EF_external "strcpy"
                   (mksignature (AST.Xptr :: AST.Xptr :: nil) AST.Xptr
                     cc_default)) ((tptr tschar) :: (tptr tschar) :: nil)
     (tptr tschar) cc_default)) ::
 (_strlen,
   Gfun(External (EF_external "strlen"
                   (mksignature (AST.Xptr :: nil) AST.Xlong cc_default))
     ((tptr tschar) :: nil) tulong cc_default)) ::
 (_fill, Gfun(Internal f_fill)) ::
 (_fill_text, Gfun(Internal f_fill_text)) ::
 (_fill_inner, Gfun(Internal f_fill_inner)) ::
 (_fill_compared, Gfun(Internal f_fill_compared)) ::
 (_fill_first_null, Gfun(Internal f_fill_first_null)) ::
 (_fill_undone, Gfun(Internal f_fill_undone)) ::
 (_fill_cases, Gfun(Internal f_fill_cases)) ::
 (_fill_lost, Gfun(Internal f_fill_lost)) ::
 (_fill_number, Gfun(Internal f_fill_number)) ::
 (_fill_through, Gfun(Internal f_fill_through)) ::
 (_ok_fill, Gfun(Internal f_ok_fill)) ::
 (_ok_text, Gfun(Internal f_ok_text)) ::
 (_ok_inner, Gfun(Internal f_ok_inner)) ::
 (_ok_compared, Gfun(Internal f_ok_compared)) ::
 (_ok_first_null, Gfun(Internal f_ok_first_null)) ::
 (_ok_undone, Gfun(Internal f_ok_undone)) ::
 (_ok_cases, Gfun(Internal f_ok_cases)) ::
 (_ok_two, Gfun(Internal f_ok_two)) ::
 (_leak_lost, Gfun(Internal f_leak_lost)) ::
 (_leak_number, Gfun(Internal f_leak_number)) ::
 (_leak_through, Gfun(Internal f_leak_through)) ::
 (_leak_wrong_way, Gfun(Internal f_leak_wrong_way)) ::
 (_leak_two, Gfun(Internal f_leak_two)) ::
 (_leak_changed, Gfun(Internal f_leak_changed)) ::
 (_main, Gfun(Internal f_main)) :: nil).

Definition public_idents : list ident :=
(_main :: _leak_changed :: _leak_two :: _leak_wrong_way :: _leak_through ::
 _leak_number :: _leak_lost :: _ok_two :: _ok_cases :: _ok_undone ::
 _ok_first_null :: _ok_compared :: _ok_inner :: _ok_text :: _ok_fill ::
 _fill_through :: _fill_number :: _fill_lost :: _fill_cases ::
 _fill_undone :: _fill_first_null :: _fill_compared :: _fill_inner ::
 _fill_text :: _fill :: _strlen :: _strcpy :: _free :: _malloc ::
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


