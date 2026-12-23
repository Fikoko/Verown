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
  Definition source_file := "unfreed.c".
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
Definition __res : ident := $"_res".
Definition __res__1 : ident := $"_res__1".
Definition _b : ident := $"b".
Definition _bad_break : ident := $"bad_break".
Definition _bad_early_return : ident := $"bad_early_return".
Definition _bad_either : ident := $"bad_either".
Definition _bad_forgotten : ident := $"bad_forgotten".
Definition _bad_ignored : ident := $"bad_ignored".
Definition _bad_in_loop : ident := $"bad_in_loop".
Definition _bad_one_branch : ident := $"bad_one_branch".
Definition _bad_overwritten : ident := $"bad_overwritten".
Definition _bad_unwrapped : ident := $"bad_unwrapped".
Definition _box : ident := $"box".
Definition _box_free : ident := $"box_free".
Definition _box_free_some : ident := $"box_free_some".
Definition _box_new : ident := $"box_new".
Definition _box_same : ident := $"box_same".
Definition _box_take : ident := $"box_take".
Definition _discard : ident := $"discard".
Definition _free : ident := $"free".
Definition _i : ident := $"i".
Definition _keep : ident := $"keep".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _o : ident := $"o".
Definition _ok_held_across_loop : ident := $"ok_held_across_loop".
Definition _ok_kept : ident := $"ok_kept".
Definition _ok_loop : ident := $"ok_loop".
Definition _ok_null_test : ident := $"ok_null_test".
Definition _ok_other_tests : ident := $"ok_other_tests".
Definition _ok_structure : ident := $"ok_structure".
Definition _ok_two : ident := $"ok_two".
Definition _owner : ident := $"owner".
Definition _p : ident := $"p".
Definition _ptr : ident := $"ptr".
Definition _q : ident := $"q".
Definition _size : ident := $"size".
Definition _sum : ident := $"sum".
Definition _unwrap : ident := $"unwrap".
Definition _value : ident := $"value".
Definition _wrap : ident := $"wrap".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.

Definition f_box_new := {|
  fn_return := (tptr (Tstruct _box noattr));
  fn_callconv := cc_default;
  fn_params := ((_value, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_b, (tptr (Tstruct _box noattr))) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Esizeof (Tstruct _box noattr) tulong) :: nil))
    (Sset _b (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _b (tptr (Tstruct _box noattr)))
                   tint)
      (Sreturn (Some (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))))
      Sskip)
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _b (tptr (Tstruct _box noattr)))
            (Tstruct _box noattr)) _value tint) (Etempvar _value tint))
      (Sreturn (Some (Etempvar _b (tptr (Tstruct _box noattr))))))))
|}.

Definition f_box_free := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _box noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
  ((Etempvar _b (tptr (Tstruct _box noattr))) :: nil))
|}.

Definition f_box_same := {|
  fn_return := (tptr (Tstruct _box noattr));
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _box noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sreturn (Some (Etempvar _b (tptr (Tstruct _box noattr)))))
|}.

Definition f_box_free_some := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _box noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sifthenelse (Ebinop Ogt
               (Efield
                 (Ederef (Etempvar _b (tptr (Tstruct _box noattr)))
                   (Tstruct _box noattr)) _value tint)
               (Econst_int (Int.repr 0) tint) tint)
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Etempvar _b (tptr (Tstruct _box noattr))) :: nil))
  Sskip)
|}.

Definition f_box_take := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _box noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sreturn (Some (Efield
                 (Ederef (Etempvar _b (tptr (Tstruct _box noattr)))
                   (Tstruct _box noattr)) _value tint)))
|}.

Definition f_ok_null_test := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr (Tstruct _box noattr))) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Esizeof (Tstruct _box noattr) tulong) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr (Tstruct _box noattr)))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr (Tstruct _box noattr))) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_ok_other_tests := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr (Tstruct _box noattr))) ::
               (_q, (tptr (Tstruct _box noattr))) :: (_t'2, (tptr tvoid)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Esizeof (Tstruct _box noattr) tulong) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Etempvar _p (tptr (Tstruct _box noattr)))
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr (Tstruct _box noattr))) :: nil))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Esizeof (Tstruct _box noattr) tulong) :: nil))
        (Sset _q (Etempvar _t'2 (tptr tvoid))))
      (Ssequence
        (Sifthenelse (Ebinop One
                       (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                       (Etempvar _q (tptr (Tstruct _box noattr))) tint)
          (Ssequence
            (Sassign
              (Efield
                (Ederef (Etempvar _q (tptr (Tstruct _box noattr)))
                  (Tstruct _box noattr)) _value tint)
              (Econst_int (Int.repr 1) tint))
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _q (tptr (Tstruct _box noattr))) :: nil)))
          Sskip)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_ok_two := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr (Tstruct _box noattr))) ::
               (_q, (tptr (Tstruct _box noattr))) ::
               (_t'2, (tptr (Tstruct _box noattr))) ::
               (_t'1, (tptr (Tstruct _box noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _box_new (Tfunction (tint :: nil) (tptr (Tstruct _box noattr))
                       cc_default)) ((Econst_int (Int.repr 1) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr (Tstruct _box noattr)))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr (Tstruct _box noattr)))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _box_new (Tfunction (tint :: nil)
                           (tptr (Tstruct _box noattr)) cc_default))
          ((Econst_int (Int.repr 2) tint) :: nil))
        (Sset _q (Etempvar _t'2 (tptr (Tstruct _box noattr)))))
      (Ssequence
        (Sifthenelse (Ebinop Oeq (Etempvar _q (tptr (Tstruct _box noattr)))
                       (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                       tint)
          (Ssequence
            (Scall None
              (Evar _box_free (Tfunction
                                ((tptr (Tstruct _box noattr)) :: nil) tvoid
                                cc_default))
              ((Etempvar _p (tptr (Tstruct _box noattr))) :: nil))
            (Sreturn (Some (Econst_int (Int.repr 1) tint))))
          Sskip)
        (Ssequence
          (Scall None
            (Evar _box_free (Tfunction ((tptr (Tstruct _box noattr)) :: nil)
                              tvoid cc_default))
            ((Etempvar _q (tptr (Tstruct _box noattr))) :: nil))
          (Ssequence
            (Scall None
              (Evar _box_free (Tfunction
                                ((tptr (Tstruct _box noattr)) :: nil) tvoid
                                cc_default))
              ((Etempvar _p (tptr (Tstruct _box noattr))) :: nil))
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))
|}.

Definition f_ok_loop := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_sum, tint) :: (_i, tint) ::
               (_p, (tptr (Tstruct _box noattr))) ::
               (_t'2, (tptr (Tstruct _box noattr))) ::
               (_t'1, (tptr (Tstruct _box noattr))) :: nil);
  fn_body :=
(Ssequence
  (Sset _sum (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Ssequence
      (Sset _i (Econst_int (Int.repr 0) tint))
      (Sloop
        (Ssequence
          (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                         (Econst_int (Int.repr 10) tint) tint)
            Sskip
            Sbreak)
          (Ssequence
            (Ssequence
              (Scall (Some _t'1)
                (Evar _box_new (Tfunction (tint :: nil)
                                 (tptr (Tstruct _box noattr)) cc_default))
                ((Etempvar _i tint) :: nil))
              (Sset _p (Etempvar _t'1 (tptr (Tstruct _box noattr)))))
            (Ssequence
              (Sifthenelse (Ebinop Oeq
                             (Etempvar _p (tptr (Tstruct _box noattr)))
                             (Ecast (Econst_int (Int.repr 0) tint)
                               (tptr tvoid)) tint)
                Sbreak
                Sskip)
              (Ssequence
                (Sset _sum
                  (Ebinop Oadd (Etempvar _sum tint)
                    (Efield
                      (Ederef (Etempvar _p (tptr (Tstruct _box noattr)))
                        (Tstruct _box noattr)) _value tint) tint))
                (Ssequence
                  (Sifthenelse (Ebinop Oeq (Etempvar _i tint)
                                 (Econst_int (Int.repr 5) tint) tint)
                    (Ssequence
                      (Scall None
                        (Evar _box_free (Tfunction
                                          ((tptr (Tstruct _box noattr)) ::
                                           nil) tvoid cc_default))
                        ((Etempvar _p (tptr (Tstruct _box noattr))) :: nil))
                      Scontinue)
                    Sskip)
                  (Ssequence
                    (Scall (Some _t'2)
                      (Evar _box_same (Tfunction
                                        ((tptr (Tstruct _box noattr)) :: nil)
                                        (tptr (Tstruct _box noattr))
                                        cc_default))
                      ((Etempvar _p (tptr (Tstruct _box noattr))) :: nil))
                    (Scall None
                      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                    cc_default))
                      ((Etempvar _t'2 (tptr (Tstruct _box noattr))) :: nil))))))))
        (Sset _i
          (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
            tint))))
    (Sreturn (Some (Etempvar _sum tint)))))
|}.

Definition f_ok_held_across_loop := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr (Tstruct _box noattr))) ::
               (_t'1, (tptr (Tstruct _box noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _box_new (Tfunction (tint :: nil) (tptr (Tstruct _box noattr))
                       cc_default)) ((Econst_int (Int.repr 0) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr (Tstruct _box noattr)))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr (Tstruct _box noattr)))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Swhile
        (Ebinop Olt
          (Efield
            (Ederef (Etempvar _p (tptr (Tstruct _box noattr)))
              (Tstruct _box noattr)) _value tint)
          (Econst_int (Int.repr 10) tint) tint)
        (Sassign
          (Efield
            (Ederef (Etempvar _p (tptr (Tstruct _box noattr)))
              (Tstruct _box noattr)) _value tint)
          (Ebinop Oadd
            (Efield
              (Ederef (Etempvar _p (tptr (Tstruct _box noattr)))
                (Tstruct _box noattr)) _value tint)
            (Econst_int (Int.repr 1) tint) tint)))
      (Ssequence
        (Scall None
          (Evar _box_free (Tfunction ((tptr (Tstruct _box noattr)) :: nil)
                            tvoid cc_default))
          ((Etempvar _p (tptr (Tstruct _box noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_ok_structure := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_o, (Tstruct _owner noattr)) ::
              (__res, (Tstruct _owner noattr)) ::
              (__res__1, (Tstruct _owner noattr)) :: nil);
  fn_temps := ((_p, (tptr (Tstruct _box noattr))) ::
               (_t'2, (tptr (Tstruct _box noattr))) ::
               (_t'1, (tptr (Tstruct _box noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _box_new (Tfunction (tint :: nil) (tptr (Tstruct _box noattr))
                         cc_default))
        ((Econst_int (Int.repr 1) tint) :: nil))
      (Scall None
        (Evar _wrap (Tfunction
                      ((tptr (Tstruct _owner noattr)) ::
                       (tptr (Tstruct _box noattr)) :: nil) tvoid
                      {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
        ((Eaddrof (Evar __res__1 (Tstruct _owner noattr))
           (tptr (Tstruct _owner noattr))) ::
         (Etempvar _t'1 (tptr (Tstruct _box noattr))) :: nil)))
    (Sassign (Evar _o (Tstruct _owner noattr))
      (Evar __res__1 (Tstruct _owner noattr))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _unwrap (Tfunction ((tptr (Tstruct _owner noattr)) :: nil)
                        (tptr (Tstruct _box noattr)) cc_default))
        ((Eaddrof (Evar _o (Tstruct _owner noattr))
           (tptr (Tstruct _owner noattr))) :: nil))
      (Sset _p (Etempvar _t'2 (tptr (Tstruct _box noattr)))))
    (Ssequence
      (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr (Tstruct _box noattr)))
                     (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                     tint)
        (Sreturn (Some (Econst_int (Int.repr 1) tint)))
        Sskip)
      (Ssequence
        (Ssequence
          (Scall None
            (Evar _wrap (Tfunction
                          ((tptr (Tstruct _owner noattr)) ::
                           (tptr (Tstruct _box noattr)) :: nil) tvoid
                          {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
            ((Eaddrof (Evar __res (Tstruct _owner noattr))
               (tptr (Tstruct _owner noattr))) ::
             (Etempvar _p (tptr (Tstruct _box noattr))) :: nil))
          (Sassign (Evar _o (Tstruct _owner noattr))
            (Evar __res (Tstruct _owner noattr))))
        (Ssequence
          (Sassign (Efield (Evar _o (Tstruct _owner noattr)) _size tint)
            (Econst_int (Int.repr 3) tint))
          (Ssequence
            (Scall None
              (Evar _discard (Tfunction
                               ((tptr (Tstruct _owner noattr)) :: nil) tvoid
                               cc_default))
              ((Eaddrof (Evar _o (Tstruct _owner noattr))
                 (tptr (Tstruct _owner noattr))) :: nil))
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))
|}.

Definition f_ok_kept := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr (Tstruct _box noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _box_new (Tfunction (tint :: nil) (tptr (Tstruct _box noattr))
                       cc_default)) ((Econst_int (Int.repr 1) tint) :: nil))
    (Scall None
      (Evar _keep (Tfunction ((tptr (Tstruct _box noattr)) :: nil) tvoid
                    cc_default))
      ((Etempvar _t'1 (tptr (Tstruct _box noattr))) :: nil)))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition f_bad_forgotten := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr (Tstruct _box noattr))) ::
               (_t'1, (tptr (Tstruct _box noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _box_new (Tfunction (tint :: nil) (tptr (Tstruct _box noattr))
                       cc_default)) ((Econst_int (Int.repr 1) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr (Tstruct _box noattr)))))
  (Ssequence
    (Sifthenelse (Etempvar _p (tptr (Tstruct _box noattr)))
      (Sassign
        (Efield
          (Ederef (Etempvar _p (tptr (Tstruct _box noattr)))
            (Tstruct _box noattr)) _value tint)
        (Econst_int (Int.repr 2) tint))
      Sskip)
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_bad_ignored := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
    ((Econst_int (Int.repr 16) tint) :: nil))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition f_bad_early_return := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr (Tstruct _box noattr))) ::
               (_q, (tptr (Tstruct _box noattr))) ::
               (_t'2, (tptr (Tstruct _box noattr))) ::
               (_t'1, (tptr (Tstruct _box noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _box_new (Tfunction (tint :: nil) (tptr (Tstruct _box noattr))
                       cc_default)) ((Econst_int (Int.repr 1) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr (Tstruct _box noattr)))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr (Tstruct _box noattr)))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _box_new (Tfunction (tint :: nil)
                           (tptr (Tstruct _box noattr)) cc_default))
          ((Econst_int (Int.repr 2) tint) :: nil))
        (Sset _q (Etempvar _t'2 (tptr (Tstruct _box noattr)))))
      (Ssequence
        (Sifthenelse (Ebinop Oeq (Etempvar _q (tptr (Tstruct _box noattr)))
                       (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                       tint)
          (Sreturn (Some (Econst_int (Int.repr 1) tint)))
          Sskip)
        (Ssequence
          (Scall None
            (Evar _box_free (Tfunction ((tptr (Tstruct _box noattr)) :: nil)
                              tvoid cc_default))
            ((Etempvar _q (tptr (Tstruct _box noattr))) :: nil))
          (Ssequence
            (Scall None
              (Evar _box_free (Tfunction
                                ((tptr (Tstruct _box noattr)) :: nil) tvoid
                                cc_default))
              ((Etempvar _p (tptr (Tstruct _box noattr))) :: nil))
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))
|}.

Definition f_bad_either := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr (Tstruct _box noattr))) ::
               (_q, (tptr (Tstruct _box noattr))) :: (_t'3, tint) ::
               (_t'2, (tptr (Tstruct _box noattr))) ::
               (_t'1, (tptr (Tstruct _box noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _box_new (Tfunction (tint :: nil) (tptr (Tstruct _box noattr))
                       cc_default)) ((Econst_int (Int.repr 1) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr (Tstruct _box noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _box_new (Tfunction (tint :: nil) (tptr (Tstruct _box noattr))
                         cc_default))
        ((Econst_int (Int.repr 2) tint) :: nil))
      (Sset _q (Etempvar _t'2 (tptr (Tstruct _box noattr)))))
    (Ssequence
      (Ssequence
        (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr (Tstruct _box noattr)))
                       (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                       tint)
          (Sset _t'3 (Econst_int (Int.repr 1) tint))
          (Sset _t'3
            (Ecast
              (Ebinop Oeq (Etempvar _q (tptr (Tstruct _box noattr)))
                (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
              tbool)))
        (Sifthenelse (Etempvar _t'3 tint)
          (Sreturn (Some (Econst_int (Int.repr 1) tint)))
          Sskip))
      (Ssequence
        (Scall None
          (Evar _box_free (Tfunction ((tptr (Tstruct _box noattr)) :: nil)
                            tvoid cc_default))
          ((Etempvar _p (tptr (Tstruct _box noattr))) :: nil))
        (Ssequence
          (Scall None
            (Evar _box_free (Tfunction ((tptr (Tstruct _box noattr)) :: nil)
                              tvoid cc_default))
            ((Etempvar _q (tptr (Tstruct _box noattr))) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_bad_overwritten := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_o, (Tstruct _owner noattr)) ::
              (__res, (Tstruct _owner noattr)) ::
              (__res__1, (Tstruct _owner noattr)) :: nil);
  fn_temps := ((_t'2, (tptr (Tstruct _box noattr))) ::
               (_t'1, (tptr (Tstruct _box noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _box_new (Tfunction (tint :: nil) (tptr (Tstruct _box noattr))
                         cc_default))
        ((Econst_int (Int.repr 1) tint) :: nil))
      (Scall None
        (Evar _wrap (Tfunction
                      ((tptr (Tstruct _owner noattr)) ::
                       (tptr (Tstruct _box noattr)) :: nil) tvoid
                      {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
        ((Eaddrof (Evar __res__1 (Tstruct _owner noattr))
           (tptr (Tstruct _owner noattr))) ::
         (Etempvar _t'1 (tptr (Tstruct _box noattr))) :: nil)))
    (Sassign (Evar _o (Tstruct _owner noattr))
      (Evar __res__1 (Tstruct _owner noattr))))
  (Ssequence
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _box_new (Tfunction (tint :: nil)
                           (tptr (Tstruct _box noattr)) cc_default))
          ((Econst_int (Int.repr 2) tint) :: nil))
        (Scall None
          (Evar _wrap (Tfunction
                        ((tptr (Tstruct _owner noattr)) ::
                         (tptr (Tstruct _box noattr)) :: nil) tvoid
                        {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
          ((Eaddrof (Evar __res (Tstruct _owner noattr))
             (tptr (Tstruct _owner noattr))) ::
           (Etempvar _t'2 (tptr (Tstruct _box noattr))) :: nil)))
      (Sassign (Evar _o (Tstruct _owner noattr))
        (Evar __res (Tstruct _owner noattr))))
    (Ssequence
      (Scall None
        (Evar _discard (Tfunction ((tptr (Tstruct _owner noattr)) :: nil)
                         tvoid cc_default))
        ((Eaddrof (Evar _o (Tstruct _owner noattr))
           (tptr (Tstruct _owner noattr))) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_bad_in_loop := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_i, tint) :: (_p, (tptr (Tstruct _box noattr))) ::
               (_t'1, (tptr (Tstruct _box noattr))) :: nil);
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
            (Scall (Some _t'1)
              (Evar _box_new (Tfunction (tint :: nil)
                               (tptr (Tstruct _box noattr)) cc_default))
              ((Etempvar _i tint) :: nil))
            (Sset _p (Etempvar _t'1 (tptr (Tstruct _box noattr)))))
          (Sifthenelse (Ebinop One (Etempvar _p (tptr (Tstruct _box noattr)))
                         (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                         tint)
            (Sassign
              (Efield
                (Ederef (Etempvar _p (tptr (Tstruct _box noattr)))
                  (Tstruct _box noattr)) _value tint)
              (Ebinop Oadd
                (Efield
                  (Ederef (Etempvar _p (tptr (Tstruct _box noattr)))
                    (Tstruct _box noattr)) _value tint)
                (Econst_int (Int.repr 1) tint) tint))
            Sskip)))
      (Sset _i
        (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint) tint))))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition f_bad_one_branch := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr (Tstruct _box noattr))) ::
               (_t'1, (tptr (Tstruct _box noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _box_new (Tfunction (tint :: nil) (tptr (Tstruct _box noattr))
                       cc_default)) ((Econst_int (Int.repr 1) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr (Tstruct _box noattr)))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr (Tstruct _box noattr)))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sifthenelse (Efield
                     (Ederef (Etempvar _p (tptr (Tstruct _box noattr)))
                       (Tstruct _box noattr)) _value tint)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))
        Sskip)
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr (Tstruct _box noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_bad_break := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr (Tstruct _box noattr))) ::
               (_t'1, (tptr (Tstruct _box noattr))) :: nil);
  fn_body :=
(Ssequence
  (Sloop
    (Ssequence
      Sskip
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _box_new (Tfunction (tint :: nil)
                             (tptr (Tstruct _box noattr)) cc_default))
            ((Econst_int (Int.repr 1) tint) :: nil))
          (Sset _p (Etempvar _t'1 (tptr (Tstruct _box noattr)))))
        (Ssequence
          (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr (Tstruct _box noattr)))
                         (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                         tint)
            Scontinue
            Sskip)
          (Ssequence
            (Sifthenelse (Efield
                           (Ederef (Etempvar _p (tptr (Tstruct _box noattr)))
                             (Tstruct _box noattr)) _value tint)
              Sbreak
              Sskip)
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _p (tptr (Tstruct _box noattr))) :: nil))))))
    Sskip)
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition f_bad_unwrapped := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_o, (Tstruct _owner noattr)) ::
              (__res, (Tstruct _owner noattr)) :: nil);
  fn_temps := ((_p, (tptr (Tstruct _box noattr))) ::
               (_t'2, (tptr (Tstruct _box noattr))) ::
               (_t'1, (tptr (Tstruct _box noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _box_new (Tfunction (tint :: nil) (tptr (Tstruct _box noattr))
                         cc_default))
        ((Econst_int (Int.repr 1) tint) :: nil))
      (Scall None
        (Evar _wrap (Tfunction
                      ((tptr (Tstruct _owner noattr)) ::
                       (tptr (Tstruct _box noattr)) :: nil) tvoid
                      {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
        ((Eaddrof (Evar __res (Tstruct _owner noattr))
           (tptr (Tstruct _owner noattr))) ::
         (Etempvar _t'1 (tptr (Tstruct _box noattr))) :: nil)))
    (Sassign (Evar _o (Tstruct _owner noattr))
      (Evar __res (Tstruct _owner noattr))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _unwrap (Tfunction ((tptr (Tstruct _owner noattr)) :: nil)
                        (tptr (Tstruct _box noattr)) cc_default))
        ((Eaddrof (Evar _o (Tstruct _owner noattr))
           (tptr (Tstruct _owner noattr))) :: nil))
      (Sset _p (Etempvar _t'2 (tptr (Tstruct _box noattr)))))
    (Sreturn (Some (Ebinop One (Etempvar _p (tptr (Tstruct _box noattr)))
                     (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                     tint)))))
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
(Composite _box Struct (Member_plain _value tint :: nil) noattr ::
 Composite _owner Struct
   (Member_plain _ptr (tptr (Tstruct _box noattr)) ::
    Member_plain _size tint :: nil)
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
 (_keep,
   Gfun(External (EF_external "keep"
                   (mksignature (AST.Xptr :: nil) AST.Xvoid cc_default))
     ((tptr (Tstruct _box noattr)) :: nil) tvoid cc_default)) ::
 (_wrap,
   Gfun(External (EF_external "wrap"
                   (mksignature (AST.Xptr :: AST.Xptr :: nil) AST.Xvoid
                     {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
     ((tptr (Tstruct _owner noattr)) :: (tptr (Tstruct _box noattr)) :: nil)
     tvoid {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|})) ::
 (_unwrap,
   Gfun(External (EF_external "unwrap"
                   (mksignature (AST.Xptr :: nil) AST.Xptr cc_default))
     ((tptr (Tstruct _owner noattr)) :: nil) (tptr (Tstruct _box noattr))
     cc_default)) ::
 (_discard,
   Gfun(External (EF_external "discard"
                   (mksignature (AST.Xptr :: nil) AST.Xvoid cc_default))
     ((tptr (Tstruct _owner noattr)) :: nil) tvoid cc_default)) ::
 (_box_new, Gfun(Internal f_box_new)) ::
 (_box_free, Gfun(Internal f_box_free)) ::
 (_box_same, Gfun(Internal f_box_same)) ::
 (_box_free_some, Gfun(Internal f_box_free_some)) ::
 (_box_take, Gfun(Internal f_box_take)) ::
 (_ok_null_test, Gfun(Internal f_ok_null_test)) ::
 (_ok_other_tests, Gfun(Internal f_ok_other_tests)) ::
 (_ok_two, Gfun(Internal f_ok_two)) ::
 (_ok_loop, Gfun(Internal f_ok_loop)) ::
 (_ok_held_across_loop, Gfun(Internal f_ok_held_across_loop)) ::
 (_ok_structure, Gfun(Internal f_ok_structure)) ::
 (_ok_kept, Gfun(Internal f_ok_kept)) ::
 (_bad_forgotten, Gfun(Internal f_bad_forgotten)) ::
 (_bad_ignored, Gfun(Internal f_bad_ignored)) ::
 (_bad_early_return, Gfun(Internal f_bad_early_return)) ::
 (_bad_either, Gfun(Internal f_bad_either)) ::
 (_bad_overwritten, Gfun(Internal f_bad_overwritten)) ::
 (_bad_in_loop, Gfun(Internal f_bad_in_loop)) ::
 (_bad_one_branch, Gfun(Internal f_bad_one_branch)) ::
 (_bad_break, Gfun(Internal f_bad_break)) ::
 (_bad_unwrapped, Gfun(Internal f_bad_unwrapped)) ::
 (_main, Gfun(Internal f_main)) :: nil).

Definition public_idents : list ident :=
(_main :: _bad_unwrapped :: _bad_break :: _bad_one_branch :: _bad_in_loop ::
 _bad_overwritten :: _bad_either :: _bad_early_return :: _bad_ignored ::
 _bad_forgotten :: _ok_kept :: _ok_structure :: _ok_held_across_loop ::
 _ok_loop :: _ok_two :: _ok_other_tests :: _ok_null_test :: _box_take ::
 _box_free_some :: _box_same :: _box_free :: _box_new :: _discard ::
 _unwrap :: _wrap :: _keep :: _free :: _malloc :: ___builtin_debug ::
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


