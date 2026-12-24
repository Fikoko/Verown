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
  Definition source_file := "helpers.c".
  Definition normalized := false.
End Info.

Definition __214 : ident := $"_214".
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
Definition _a : ident := $"a".
Definition _append : ident := $"append".
Definition _append_all : ident := $"append_all".
Definition _append_both : ident := $"append_both".
Definition _append_by : ident := $"append_by".
Definition _append_copy : ident := $"append_copy".
Definition _append_walk : ident := $"append_walk".
Definition _b : ident := $"b".
Definition _bad_after_append : ident := $"bad_after_append".
Definition _bad_after_done : ident := $"bad_after_done".
Definition _bad_after_fill : ident := $"bad_after_fill".
Definition _bad_append : ident := $"bad_append".
Definition _bad_append_all : ident := $"bad_append_all".
Definition _bad_append_free : ident := $"bad_append_free".
Definition _bad_append_self : ident := $"bad_append_self".
Definition _bad_between : ident := $"bad_between".
Definition _bad_done : ident := $"bad_done".
Definition _bad_free : ident := $"bad_free".
Definition _bad_keep : ident := $"bad_keep".
Definition _bad_local : ident := $"bad_local".
Definition _bad_loop : ident := $"bad_loop".
Definition _bad_no_done : ident := $"bad_no_done".
Definition _bad_stale : ident := $"bad_stale".
Definition _bad_sum : ident := $"bad_sum".
Definition _bad_twice : ident := $"bad_twice".
Definition _between : ident := $"between".
Definition _cap : ident := $"cap".
Definition _copy_of : ident := $"copy_of".
Definition _d : ident := $"d".
Definition _data : ident := $"data".
Definition _done : ident := $"done".
Definition _empty : ident := $"empty".
Definition _end : ident := $"end".
Definition _fill : ident := $"fill".
Definition _free : ident := $"free".
Definition _from : ident := $"from".
Definition _i : ident := $"i".
Definition _i__1 : ident := $"i__1".
Definition _kept : ident := $"kept".
Definition _leaky : ident := $"leaky".
Definition _leaky_early : ident := $"leaky_early".
Definition _leaky_ignored : ident := $"leaky_ignored".
Definition _leaky_loop : ident := $"leaky_loop".
Definition _leaky_sum : ident := $"leaky_sum".
Definition _len : ident := $"len".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _n : ident := $"n".
Definition _ok_append : ident := $"ok_append".
Definition _ok_copies : ident := $"ok_copies".
Definition _ok_leaky : ident := $"ok_leaky".
Definition _ok_main : ident := $"ok_main".
Definition _p : ident := $"p".
Definition _push : ident := $"push".
Definition _push_all : ident := $"push_all".
Definition _realloc : ident := $"realloc".
Definition _s : ident := $"s".
Definition _sum : ident := $"sum".
Definition _t : ident := $"t".
Definition _through_copy : ident := $"through_copy".
Definition _to : ident := $"to".
Definition _twice : ident := $"twice".
Definition _v : ident := $"v".
Definition _vec_free : ident := $"vec_free".
Definition _x : ident := $"x".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.

Definition f_push := {|
  fn_return := tbool;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: (_x, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_cap, tulong) :: (_p, (tptr tint)) :: (_t'3, tulong) ::
               (_t'2, (tptr tvoid)) :: (_t'1, tulong) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Oeq
                 (Efield
                   (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                     (Tstruct __214 noattr)) _len tulong)
                 (Efield
                   (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                     (Tstruct __214 noattr)) _cap tulong) tint)
    (Ssequence
      (Ssequence
        (Sifthenelse (Efield
                       (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                         (Tstruct __214 noattr)) _cap tulong)
          (Sset _t'1
            (Ecast
              (Ebinop Omul (Econst_int (Int.repr 2) tint)
                (Efield
                  (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                    (Tstruct __214 noattr)) _cap tulong) tulong) tulong))
          (Sset _t'1 (Ecast (Econst_int (Int.repr 4) tint) tulong)))
        (Sset _cap (Etempvar _t'1 tulong)))
      (Ssequence
        (Sifthenelse (Ebinop Ogt (Etempvar _cap tulong)
                       (Econst_int (Int.repr 1000) tint) tint)
          (Sreturn (Some (Econst_int (Int.repr 0) tint)))
          Sskip)
        (Ssequence
          (Ssequence
            (Scall (Some _t'2)
              (Evar _realloc (Tfunction ((tptr tvoid) :: tulong :: nil)
                               (tptr tvoid) cc_default))
              ((Efield
                 (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                   (Tstruct __214 noattr)) _data (tptr tint)) ::
               (Ebinop Omul (Etempvar _cap tulong) (Esizeof tint tulong)
                 tulong) :: nil))
            (Sset _p (Etempvar _t'2 (tptr tvoid))))
          (Ssequence
            (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tint)) tint)
              (Sreturn (Some (Econst_int (Int.repr 0) tint)))
              Sskip)
            (Ssequence
              (Sassign
                (Efield
                  (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                    (Tstruct __214 noattr)) _data (tptr tint))
                (Etempvar _p (tptr tint)))
              (Sassign
                (Efield
                  (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                    (Tstruct __214 noattr)) _cap tulong)
                (Etempvar _cap tulong)))))))
    Sskip)
  (Ssequence
    (Ssequence
      (Ssequence
        (Sset _t'3
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
              (Tstruct __214 noattr)) _len tulong))
        (Sassign
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
              (Tstruct __214 noattr)) _len tulong)
          (Ebinop Oadd (Etempvar _t'3 tulong) (Econst_int (Int.repr 1) tint)
            tulong)))
      (Sassign
        (Ederef
          (Ebinop Oadd
            (Efield
              (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                (Tstruct __214 noattr)) _data (tptr tint))
            (Etempvar _t'3 tulong) (tptr tint)) tint) (Etempvar _x tint)))
    (Sreturn (Some (Econst_int (Int.repr 1) tint)))))
|}.

Definition f_empty := {|
  fn_return := tvoid;
  fn_callconv := {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|};
  fn_params := ((__res, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := ((_v, (Tstruct __214 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _v (Tstruct __214 noattr)) _data (tptr tint))
    (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Sassign (Efield (Evar _v (Tstruct __214 noattr)) _len tulong)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sassign (Efield (Evar _v (Tstruct __214 noattr)) _cap tulong)
        (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Sassign
          (Ederef (Etempvar __res (tptr (Tstruct __214 noattr)))
            (Tstruct __214 noattr)) (Evar _v (Tstruct __214 noattr)))
        (Sreturn None)))))
|}.

Definition f_vec_free := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, tulong) :: nil);
  fn_body :=
(Ssequence
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Efield
       (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
         (Tstruct __214 noattr)) _data (tptr tint)) :: nil))
  (Ssequence
    (Sassign
      (Efield
        (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
          (Tstruct __214 noattr)) _data (tptr tint))
      (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
    (Ssequence
      (Ssequence
        (Sset _t'1 (Ecast (Econst_int (Int.repr 0) tint) tulong))
        (Sassign
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
              (Tstruct __214 noattr)) _cap tulong) (Etempvar _t'1 tulong)))
      (Sassign
        (Efield
          (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
            (Tstruct __214 noattr)) _len tulong) (Etempvar _t'1 tulong)))))
|}.

Definition f_fill := {|
  fn_return := tbool;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_i, tint) :: (_t'1, tbool) :: nil);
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
          (Scall (Some _t'1)
            (Evar _push (Tfunction
                          ((tptr (Tstruct __214 noattr)) :: tint :: nil)
                          tbool cc_default))
            ((Etempvar _v (tptr (Tstruct __214 noattr))) ::
             (Etempvar _i tint) :: nil))
          (Sifthenelse (Eunop Onotbool (Etempvar _t'1 tbool) tint)
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))
            Sskip)))
      (Sset _i
        (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint) tint))))
  (Sreturn (Some (Econst_int (Int.repr 1) tint))))
|}.

Definition f_sum := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_s, tint) :: (_i, tulong) :: nil);
  fn_body :=
(Ssequence
  (Sset _s (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Ssequence
      (Sset _i (Ecast (Econst_int (Int.repr 0) tint) tulong))
      (Sloop
        (Ssequence
          (Sifthenelse (Ebinop Olt (Etempvar _i tulong)
                         (Efield
                           (Ederef
                             (Etempvar _v (tptr (Tstruct __214 noattr)))
                             (Tstruct __214 noattr)) _len tulong) tint)
            Sskip
            Sbreak)
          (Sset _s
            (Ebinop Oadd (Etempvar _s tint)
              (Ederef
                (Ebinop Oadd
                  (Efield
                    (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                      (Tstruct __214 noattr)) _data (tptr tint))
                  (Etempvar _i tulong) (tptr tint)) tint) tint)))
        (Sset _i
          (Ebinop Oadd (Etempvar _i tulong) (Econst_int (Int.repr 1) tint)
            tulong))))
    (Sreturn (Some (Etempvar _s tint)))))
|}.

Definition f_twice := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'2, tbool) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall (Some _t'2)
    (Evar _fill (Tfunction ((tptr (Tstruct __214 noattr)) :: tint :: nil)
                  tbool cc_default))
    ((Etempvar _v (tptr (Tstruct __214 noattr))) ::
     (Econst_int (Int.repr 3) tint) :: nil))
  (Sifthenelse (Etempvar _t'2 tbool)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _sum (Tfunction ((tptr (Tstruct __214 noattr)) :: nil) tint
                     cc_default))
        ((Etempvar _v (tptr (Tstruct __214 noattr))) :: nil))
      (Scall None
        (Evar _fill (Tfunction ((tptr (Tstruct __214 noattr)) :: tint :: nil)
                      tbool cc_default))
        ((Etempvar _v (tptr (Tstruct __214 noattr))) ::
         (Etempvar _t'1 tint) :: nil)))
    Sskip))
|}.

Definition f_between := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tint)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _push (Tfunction ((tptr (Tstruct __214 noattr)) :: tint :: nil)
                  tbool cc_default))
    ((Etempvar _v (tptr (Tstruct __214 noattr))) ::
     (Econst_int (Int.repr 1) tint) :: nil))
  (Ssequence
    (Sset _p
      (Efield
        (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
          (Tstruct __214 noattr)) _data (tptr tint)))
    (Ssequence
      (Sifthenelse (Etempvar _p (tptr tint))
        (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
          (Econst_int (Int.repr 2) tint))
        Sskip)
      (Ssequence
        (Scall None
          (Evar _push (Tfunction
                        ((tptr (Tstruct __214 noattr)) :: tint :: nil) tbool
                        cc_default))
          ((Etempvar _v (tptr (Tstruct __214 noattr))) ::
           (Econst_int (Int.repr 3) tint) :: nil))
        (Ssequence
          (Sset _p
            (Efield
              (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                (Tstruct __214 noattr)) _data (tptr tint)))
          (Sifthenelse (Etempvar _p (tptr tint))
            (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
              (Econst_int (Int.repr 4) tint))
            Sskip))))))
|}.

Definition f_through_copy := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tint)) :: (_i, tint) :: (_i__1, tint) ::
               (_t'2, tbool) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Ebinop Omul (Etempvar _n tint) (Esizeof tint tulong) tulong) :: nil))
    (Sset _t (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tint)) tint)
      (Sreturn None)
      Sskip)
    (Ssequence
      (Ssequence
        (Sset _i (Econst_int (Int.repr 0) tint))
        (Sloop
          (Ssequence
            (Sifthenelse (Ebinop Olt (Etempvar _i tint) (Etempvar _n tint)
                           tint)
              Sskip
              Sbreak)
            (Sassign
              (Ederef
                (Ebinop Oadd (Etempvar _t (tptr tint)) (Etempvar _i tint)
                  (tptr tint)) tint) (Etempvar _i tint)))
          (Sset _i
            (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
              tint))))
      (Ssequence
        (Ssequence
          (Sset _i__1 (Econst_int (Int.repr 0) tint))
          (Sloop
            (Ssequence
              (Sifthenelse (Ebinop Olt (Etempvar _i__1 tint)
                             (Etempvar _n tint) tint)
                Sskip
                Sbreak)
              (Ssequence
                (Scall (Some _t'2)
                  (Evar _push (Tfunction
                                ((tptr (Tstruct __214 noattr)) :: tint ::
                                 nil) tbool cc_default))
                  ((Etempvar _v (tptr (Tstruct __214 noattr))) ::
                   (Ederef
                     (Ebinop Oadd (Etempvar _t (tptr tint))
                       (Etempvar _i__1 tint) (tptr tint)) tint) :: nil))
                (Sifthenelse (Eunop Onotbool (Etempvar _t'2 tbool) tint)
                  Sbreak
                  Sskip)))
            (Sset _i__1
              (Ebinop Oadd (Etempvar _i__1 tint)
                (Econst_int (Int.repr 1) tint) tint))))
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _t (tptr tint)) :: nil))))))
|}.

Definition f_done := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Scall None
  (Evar _vec_free (Tfunction ((tptr (Tstruct __214 noattr)) :: nil) tvoid
                    cc_default))
  ((Etempvar _v (tptr (Tstruct __214 noattr))) :: nil))
|}.

Definition f_append := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_to, (tptr (Tstruct __214 noattr))) ::
                (_from, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_i, tulong) :: (_t'1, tbool) :: nil);
  fn_body :=
(Ssequence
  (Sset _i (Ecast (Econst_int (Int.repr 0) tint) tulong))
  (Sloop
    (Ssequence
      (Sifthenelse (Ebinop Olt (Etempvar _i tulong)
                     (Efield
                       (Ederef (Etempvar _from (tptr (Tstruct __214 noattr)))
                         (Tstruct __214 noattr)) _len tulong) tint)
        Sskip
        Sbreak)
      (Ssequence
        (Scall (Some _t'1)
          (Evar _push (Tfunction
                        ((tptr (Tstruct __214 noattr)) :: tint :: nil) tbool
                        cc_default))
          ((Etempvar _to (tptr (Tstruct __214 noattr))) ::
           (Ederef
             (Ebinop Oadd
               (Efield
                 (Ederef (Etempvar _from (tptr (Tstruct __214 noattr)))
                   (Tstruct __214 noattr)) _data (tptr tint))
               (Etempvar _i tulong) (tptr tint)) tint) :: nil))
        (Sifthenelse (Eunop Onotbool (Etempvar _t'1 tbool) tint)
          (Sreturn None)
          Sskip)))
    (Sset _i
      (Ebinop Oadd (Etempvar _i tulong) (Econst_int (Int.repr 1) tint)
        tulong))))
|}.

Definition f_append_by := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_to, (tptr (Tstruct __214 noattr))) ::
                (_from, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_d, (tptr tint)) :: (_i, tulong) :: (_t'1, tbool) :: nil);
  fn_body :=
(Ssequence
  (Sset _d
    (Efield
      (Ederef (Etempvar _from (tptr (Tstruct __214 noattr)))
        (Tstruct __214 noattr)) _data (tptr tint)))
  (Ssequence
    (Sset _i (Ecast (Econst_int (Int.repr 0) tint) tulong))
    (Sloop
      (Ssequence
        (Sifthenelse (Ebinop Olt (Etempvar _i tulong)
                       (Efield
                         (Ederef
                           (Etempvar _from (tptr (Tstruct __214 noattr)))
                           (Tstruct __214 noattr)) _len tulong) tint)
          Sskip
          Sbreak)
        (Ssequence
          (Scall (Some _t'1)
            (Evar _push (Tfunction
                          ((tptr (Tstruct __214 noattr)) :: tint :: nil)
                          tbool cc_default))
            ((Etempvar _to (tptr (Tstruct __214 noattr))) ::
             (Ederef
               (Ebinop Oadd (Etempvar _d (tptr tint)) (Etempvar _i tulong)
                 (tptr tint)) tint) :: nil))
          (Sifthenelse (Eunop Onotbool (Etempvar _t'1 tbool) tint)
            (Sreturn None)
            Sskip)))
      (Sset _i
        (Ebinop Oadd (Etempvar _i tulong) (Econst_int (Int.repr 1) tint)
          tulong)))))
|}.

Definition f_append_walk := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_to, (tptr (Tstruct __214 noattr))) ::
                (_from, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_end, (tptr tint)) :: (_p, (tptr tint)) :: (_t'1, tbool) ::
               nil);
  fn_body :=
(Ssequence
  (Sset _end
    (Ebinop Oadd
      (Efield
        (Ederef (Etempvar _from (tptr (Tstruct __214 noattr)))
          (Tstruct __214 noattr)) _data (tptr tint))
      (Efield
        (Ederef (Etempvar _from (tptr (Tstruct __214 noattr)))
          (Tstruct __214 noattr)) _len tulong) (tptr tint)))
  (Ssequence
    (Sset _p
      (Efield
        (Ederef (Etempvar _from (tptr (Tstruct __214 noattr)))
          (Tstruct __214 noattr)) _data (tptr tint)))
    (Sloop
      (Ssequence
        (Sifthenelse (Ebinop One (Etempvar _p (tptr tint))
                       (Etempvar _end (tptr tint)) tint)
          Sskip
          Sbreak)
        (Ssequence
          (Scall (Some _t'1)
            (Evar _push (Tfunction
                          ((tptr (Tstruct __214 noattr)) :: tint :: nil)
                          tbool cc_default))
            ((Etempvar _to (tptr (Tstruct __214 noattr))) ::
             (Ederef (Etempvar _p (tptr tint)) tint) :: nil))
          (Sifthenelse (Eunop Onotbool (Etempvar _t'1 tbool) tint)
            (Sreturn None)
            Sskip)))
      (Sset _p
        (Ebinop Oadd (Etempvar _p (tptr tint)) (Econst_int (Int.repr 1) tint)
          (tptr tint))))))
|}.

Definition f_append_both := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_to, (tptr (Tstruct __214 noattr))) ::
                (_a, (tptr (Tstruct __214 noattr))) ::
                (_b, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'3, tint) :: (_t'2, tint) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _append (Tfunction
                    ((tptr (Tstruct __214 noattr)) ::
                     (tptr (Tstruct __214 noattr)) :: nil) tvoid cc_default))
    ((Etempvar _to (tptr (Tstruct __214 noattr))) ::
     (Etempvar _a (tptr (Tstruct __214 noattr))) :: nil))
  (Ssequence
    (Scall None
      (Evar _append (Tfunction
                      ((tptr (Tstruct __214 noattr)) ::
                       (tptr (Tstruct __214 noattr)) :: nil) tvoid
                      cc_default))
      ((Etempvar _to (tptr (Tstruct __214 noattr))) ::
       (Etempvar _b (tptr (Tstruct __214 noattr))) :: nil))
    (Ssequence
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _sum (Tfunction ((tptr (Tstruct __214 noattr)) :: nil) tint
                         cc_default))
            ((Etempvar _a (tptr (Tstruct __214 noattr))) :: nil))
          (Scall (Some _t'2)
            (Evar _sum (Tfunction ((tptr (Tstruct __214 noattr)) :: nil) tint
                         cc_default))
            ((Etempvar _b (tptr (Tstruct __214 noattr))) :: nil)))
        (Scall (Some _t'3)
          (Evar _sum (Tfunction ((tptr (Tstruct __214 noattr)) :: nil) tint
                       cc_default))
          ((Etempvar _to (tptr (Tstruct __214 noattr))) :: nil)))
      (Sreturn (Some (Ebinop Oadd
                       (Ebinop Oadd (Etempvar _t'1 tint) (Etempvar _t'2 tint)
                         tint) (Etempvar _t'3 tint) tint))))))
|}.

Definition f_push_all := {|
  fn_return := tbool;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: (_x, (tptr tint)) ::
                (_n, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_i, tulong) :: (_t'1, tbool) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Sset _i (Ecast (Econst_int (Int.repr 0) tint) tulong))
    (Sloop
      (Ssequence
        (Sifthenelse (Ebinop Olt (Etempvar _i tulong) (Etempvar _n tulong)
                       tint)
          Sskip
          Sbreak)
        (Ssequence
          (Scall (Some _t'1)
            (Evar _push (Tfunction
                          ((tptr (Tstruct __214 noattr)) :: tint :: nil)
                          tbool cc_default))
            ((Etempvar _v (tptr (Tstruct __214 noattr))) ::
             (Ederef
               (Ebinop Oadd (Etempvar _x (tptr tint)) (Etempvar _i tulong)
                 (tptr tint)) tint) :: nil))
          (Sifthenelse (Eunop Onotbool (Etempvar _t'1 tbool) tint)
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))
            Sskip)))
      (Sset _i
        (Ebinop Oadd (Etempvar _i tulong) (Econst_int (Int.repr 1) tint)
          tulong))))
  (Sreturn (Some (Econst_int (Int.repr 1) tint))))
|}.

Definition f_append_all := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_to, (tptr (Tstruct __214 noattr))) ::
                (_from, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _push (Tfunction ((tptr (Tstruct __214 noattr)) :: tint :: nil)
                  tbool cc_default))
    ((Etempvar _to (tptr (Tstruct __214 noattr))) ::
     (Econst_int (Int.repr 0) tint) :: nil))
  (Scall None
    (Evar _push_all (Tfunction
                      ((tptr (Tstruct __214 noattr)) :: (tptr tint) ::
                       tulong :: nil) tbool cc_default))
    ((Etempvar _to (tptr (Tstruct __214 noattr))) ::
     (Efield
       (Ederef (Etempvar _from (tptr (Tstruct __214 noattr)))
         (Tstruct __214 noattr)) _data (tptr tint)) ::
     (Efield
       (Ederef (Etempvar _from (tptr (Tstruct __214 noattr)))
         (Tstruct __214 noattr)) _len tulong) :: nil)))
|}.

Definition f_bad_stale := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tint)) :: nil);
  fn_body :=
(Ssequence
  (Sset _p
    (Efield
      (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
        (Tstruct __214 noattr)) _data (tptr tint)))
  (Ssequence
    (Scall None
      (Evar _push (Tfunction ((tptr (Tstruct __214 noattr)) :: tint :: nil)
                    tbool cc_default))
      ((Etempvar _v (tptr (Tstruct __214 noattr))) ::
       (Econst_int (Int.repr 1) tint) :: nil))
    (Sifthenelse (Etempvar _p (tptr tint))
      (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
        (Econst_int (Int.repr 2) tint))
      Sskip)))
|}.

Definition f_bad_between := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tint)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _push (Tfunction ((tptr (Tstruct __214 noattr)) :: tint :: nil)
                  tbool cc_default))
    ((Etempvar _v (tptr (Tstruct __214 noattr))) ::
     (Econst_int (Int.repr 1) tint) :: nil))
  (Ssequence
    (Sset _p
      (Efield
        (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
          (Tstruct __214 noattr)) _data (tptr tint)))
    (Ssequence
      (Scall None
        (Evar _push (Tfunction ((tptr (Tstruct __214 noattr)) :: tint :: nil)
                      tbool cc_default))
        ((Etempvar _v (tptr (Tstruct __214 noattr))) ::
         (Econst_int (Int.repr 2) tint) :: nil))
      (Sifthenelse (Etempvar _p (tptr tint))
        (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
          (Econst_int (Int.repr 3) tint))
        Sskip))))
|}.

Definition f_bad_loop := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tint)) :: (_i, tint) :: nil);
  fn_body :=
(Ssequence
  (Sset _p
    (Efield
      (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
        (Tstruct __214 noattr)) _data (tptr tint)))
  (Ssequence
    (Sset _i (Econst_int (Int.repr 0) tint))
    (Sloop
      (Ssequence
        (Sifthenelse (Ebinop Olt (Etempvar _i tint) (Etempvar _n tint) tint)
          Sskip
          Sbreak)
        (Ssequence
          (Sifthenelse (Etempvar _p (tptr tint))
            (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
              (Etempvar _i tint))
            Sskip)
          (Scall None
            (Evar _push (Tfunction
                          ((tptr (Tstruct __214 noattr)) :: tint :: nil)
                          tbool cc_default))
            ((Etempvar _v (tptr (Tstruct __214 noattr))) ::
             (Etempvar _i tint) :: nil))))
      (Sset _i
        (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint) tint)))))
|}.

Definition f_bad_local := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tint)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Esizeof tint tulong) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tint)) tint)
      (Sreturn None)
      Sskip)
    (Ssequence
      (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
        (Econst_int (Int.repr 1) tint))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tint)) :: nil))
        (Scall None
          (Evar _push (Tfunction
                        ((tptr (Tstruct __214 noattr)) :: tint :: nil) tbool
                        cc_default))
          ((Etempvar _v (tptr (Tstruct __214 noattr))) ::
           (Ederef (Etempvar _p (tptr tint)) tint) :: nil))))))
|}.

Definition f_bad_twice := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tint)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Esizeof tint tulong) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Scall None
      (Evar _push (Tfunction ((tptr (Tstruct __214 noattr)) :: tint :: nil)
                    tbool cc_default))
      ((Etempvar _v (tptr (Tstruct __214 noattr))) ::
       (Econst_int (Int.repr 1) tint) :: nil))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tint)) :: nil))
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tint)) :: nil)))))
|}.

Definition f_bad_free := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
  ((Efield
     (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
       (Tstruct __214 noattr)) _data (tptr tint)) :: nil))
|}.

Definition f_bad_done := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _vec_free (Tfunction ((tptr (Tstruct __214 noattr)) :: nil) tvoid
                      cc_default))
    ((Etempvar _v (tptr (Tstruct __214 noattr))) :: nil))
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 4) tint) :: nil))
    (Sassign
      (Efield
        (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
          (Tstruct __214 noattr)) _data (tptr tint))
      (Etempvar _t'1 (tptr tvoid)))))
|}.

Definition f_bad_append := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_to, (tptr (Tstruct __214 noattr))) ::
                (_from, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_d, (tptr tint)) :: (_i, tulong) :: (_t'2, tbool) ::
               (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Sset _d
    (Efield
      (Ederef (Etempvar _to (tptr (Tstruct __214 noattr)))
        (Tstruct __214 noattr)) _data (tptr tint)))
  (Ssequence
    (Sset _i (Ecast (Econst_int (Int.repr 0) tint) tulong))
    (Sloop
      (Ssequence
        (Sifthenelse (Ebinop Olt (Etempvar _i tulong)
                       (Efield
                         (Ederef
                           (Etempvar _from (tptr (Tstruct __214 noattr)))
                           (Tstruct __214 noattr)) _len tulong) tint)
          Sskip
          Sbreak)
        (Ssequence
          (Ssequence
            (Sifthenelse (Etempvar _d (tptr tint))
              (Sset _t'1
                (Ecast
                  (Ederef
                    (Ebinop Oadd (Etempvar _d (tptr tint))
                      (Econst_int (Int.repr 0) tint) (tptr tint)) tint) tint))
              (Sset _t'1
                (Ecast
                  (Ederef
                    (Ebinop Oadd
                      (Efield
                        (Ederef
                          (Etempvar _from (tptr (Tstruct __214 noattr)))
                          (Tstruct __214 noattr)) _data (tptr tint))
                      (Etempvar _i tulong) (tptr tint)) tint) tint)))
            (Scall (Some _t'2)
              (Evar _push (Tfunction
                            ((tptr (Tstruct __214 noattr)) :: tint :: nil)
                            tbool cc_default))
              ((Etempvar _to (tptr (Tstruct __214 noattr))) ::
               (Etempvar _t'1 tint) :: nil)))
          (Sifthenelse (Eunop Onotbool (Etempvar _t'2 tbool) tint)
            (Sreturn None)
            Sskip)))
      (Sset _i
        (Ebinop Oadd (Etempvar _i tulong) (Econst_int (Int.repr 1) tint)
          tulong)))))
|}.

Definition f_bad_append_all := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_to, (tptr (Tstruct __214 noattr))) ::
                (_from, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _sum (Tfunction ((tptr (Tstruct __214 noattr)) :: nil) tint
                   cc_default))
      ((Etempvar _from (tptr (Tstruct __214 noattr))) :: nil))
    (Scall None
      (Evar _push (Tfunction ((tptr (Tstruct __214 noattr)) :: tint :: nil)
                    tbool cc_default))
      ((Etempvar _to (tptr (Tstruct __214 noattr))) ::
       (Etempvar _t'1 tint) :: nil)))
  (Scall None
    (Evar _push_all (Tfunction
                      ((tptr (Tstruct __214 noattr)) :: (tptr tint) ::
                       tulong :: nil) tbool cc_default))
    ((Etempvar _to (tptr (Tstruct __214 noattr))) ::
     (Efield
       (Ederef (Etempvar _to (tptr (Tstruct __214 noattr)))
         (Tstruct __214 noattr)) _data (tptr tint)) ::
     (Efield
       (Ederef (Etempvar _to (tptr (Tstruct __214 noattr)))
         (Tstruct __214 noattr)) _len tulong) :: nil)))
|}.

Definition f_bad_append_free := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_to, (tptr (Tstruct __214 noattr))) ::
                (_from, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _append (Tfunction
                    ((tptr (Tstruct __214 noattr)) ::
                     (tptr (Tstruct __214 noattr)) :: nil) tvoid cc_default))
    ((Etempvar _to (tptr (Tstruct __214 noattr))) ::
     (Etempvar _from (tptr (Tstruct __214 noattr))) :: nil))
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Efield
       (Ederef (Etempvar _from (tptr (Tstruct __214 noattr)))
         (Tstruct __214 noattr)) _data (tptr tint)) :: nil)))
|}.

Definition v_kept := {|
  gvar_info := (tptr tint);
  gvar_init := (Init_space 8 :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition f_bad_keep := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _push (Tfunction ((tptr (Tstruct __214 noattr)) :: tint :: nil)
                  tbool cc_default))
    ((Etempvar _v (tptr (Tstruct __214 noattr))) ::
     (Econst_int (Int.repr 1) tint) :: nil))
  (Sassign (Evar _kept (tptr tint))
    (Efield
      (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
        (Tstruct __214 noattr)) _data (tptr tint))))
|}.

Definition f_bad_sum := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Efield
       (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
         (Tstruct __214 noattr)) _data (tptr tint)) :: nil))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition f_leaky := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tint)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Esizeof tint tulong) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Scall None
      (Evar _push (Tfunction ((tptr (Tstruct __214 noattr)) :: tint :: nil)
                    tbool cc_default))
      ((Etempvar _v (tptr (Tstruct __214 noattr))) ::
       (Econst_int (Int.repr 1) tint) :: nil))
    (Sifthenelse (Etempvar _p (tptr tint))
      (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
        (Econst_int (Int.repr 1) tint))
      Sskip)))
|}.

Definition f_copy_of := {|
  fn_return := (tptr tint);
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tint)) :: (_i, tulong) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Ebinop Omul
         (Efield
           (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
             (Tstruct __214 noattr)) _len tulong) (Esizeof tint tulong)
         tulong) :: nil))
    (Sset _t (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tint)) tint)
      (Sreturn (Some (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))))
      Sskip)
    (Ssequence
      (Ssequence
        (Sset _i (Ecast (Econst_int (Int.repr 0) tint) tulong))
        (Sloop
          (Ssequence
            (Sifthenelse (Ebinop Olt (Etempvar _i tulong)
                           (Efield
                             (Ederef
                               (Etempvar _v (tptr (Tstruct __214 noattr)))
                               (Tstruct __214 noattr)) _len tulong) tint)
              Sskip
              Sbreak)
            (Sassign
              (Ederef
                (Ebinop Oadd (Etempvar _t (tptr tint)) (Etempvar _i tulong)
                  (tptr tint)) tint)
              (Ederef
                (Ebinop Oadd
                  (Efield
                    (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                      (Tstruct __214 noattr)) _data (tptr tint))
                  (Etempvar _i tulong) (tptr tint)) tint)))
          (Sset _i
            (Ebinop Oadd (Etempvar _i tulong) (Econst_int (Int.repr 1) tint)
              tulong))))
      (Sreturn (Some (Etempvar _t (tptr tint)))))))
|}.

Definition f_append_copy := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_to, (tptr (Tstruct __214 noattr))) ::
                (_from, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tint)) :: (_t'1, (tptr tint)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _copy_of (Tfunction ((tptr (Tstruct __214 noattr)) :: nil)
                       (tptr tint) cc_default))
      ((Etempvar _from (tptr (Tstruct __214 noattr))) :: nil))
    (Sset _t (Etempvar _t'1 (tptr tint))))
  (Ssequence
    (Sifthenelse (Etempvar _t (tptr tint))
      (Scall None
        (Evar _push_all (Tfunction
                          ((tptr (Tstruct __214 noattr)) :: (tptr tint) ::
                           tulong :: nil) tbool cc_default))
        ((Etempvar _to (tptr (Tstruct __214 noattr))) ::
         (Etempvar _t (tptr tint)) ::
         (Efield
           (Ederef (Etempvar _from (tptr (Tstruct __214 noattr)))
             (Tstruct __214 noattr)) _len tulong) :: nil))
      Sskip)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _t (tptr tint)) :: nil))))
|}.

Definition f_leaky_early := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tint)) :: (_i, tint) :: (_i__1, tint) ::
               (_t'2, tbool) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Ebinop Omul (Etempvar _n tint) (Esizeof tint tulong) tulong) :: nil))
    (Sset _t (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tint)) tint)
      (Sreturn None)
      Sskip)
    (Ssequence
      (Ssequence
        (Sset _i (Econst_int (Int.repr 0) tint))
        (Sloop
          (Ssequence
            (Sifthenelse (Ebinop Olt (Etempvar _i tint) (Etempvar _n tint)
                           tint)
              Sskip
              Sbreak)
            (Sassign
              (Ederef
                (Ebinop Oadd (Etempvar _t (tptr tint)) (Etempvar _i tint)
                  (tptr tint)) tint) (Etempvar _i tint)))
          (Sset _i
            (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
              tint))))
      (Ssequence
        (Ssequence
          (Sset _i__1 (Econst_int (Int.repr 0) tint))
          (Sloop
            (Ssequence
              (Sifthenelse (Ebinop Olt (Etempvar _i__1 tint)
                             (Etempvar _n tint) tint)
                Sskip
                Sbreak)
              (Ssequence
                (Scall (Some _t'2)
                  (Evar _push (Tfunction
                                ((tptr (Tstruct __214 noattr)) :: tint ::
                                 nil) tbool cc_default))
                  ((Etempvar _v (tptr (Tstruct __214 noattr))) ::
                   (Ederef
                     (Ebinop Oadd (Etempvar _t (tptr tint))
                       (Etempvar _i__1 tint) (tptr tint)) tint) :: nil))
                (Sifthenelse (Eunop Onotbool (Etempvar _t'2 tbool) tint)
                  (Sreturn None)
                  Sskip)))
            (Sset _i__1
              (Ebinop Oadd (Etempvar _i__1 tint)
                (Econst_int (Int.repr 1) tint) tint))))
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _t (tptr tint)) :: nil))))))
|}.

Definition f_leaky_loop := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_i, tint) :: (_t, (tptr tint)) :: (_t'1, (tptr tvoid)) ::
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
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Esizeof tint tulong) :: nil))
          (Sset _t (Etempvar _t'1 (tptr tvoid))))
        (Ssequence
          (Sifthenelse (Etempvar _t (tptr tint))
            (Sassign (Ederef (Etempvar _t (tptr tint)) tint)
              (Etempvar _i tint))
            Sskip)
          (Scall None
            (Evar _push (Tfunction
                          ((tptr (Tstruct __214 noattr)) :: tint :: nil)
                          tbool cc_default))
            ((Etempvar _v (tptr (Tstruct __214 noattr))) ::
             (Etempvar _i tint) :: nil)))))
    (Sset _i
      (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint) tint))))
|}.

Definition f_leaky_ignored := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _copy_of (Tfunction ((tptr (Tstruct __214 noattr)) :: nil)
                     (tptr tint) cc_default))
    ((Etempvar _v (tptr (Tstruct __214 noattr))) :: nil))
  (Scall None
    (Evar _push (Tfunction ((tptr (Tstruct __214 noattr)) :: tint :: nil)
                  tbool cc_default))
    ((Etempvar _v (tptr (Tstruct __214 noattr))) ::
     (Econst_int (Int.repr 1) tint) :: nil)))
|}.

Definition f_leaky_sum := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tint)) :: (_t'2, tint) :: (_t'1, (tptr tint)) ::
               nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _copy_of (Tfunction ((tptr (Tstruct __214 noattr)) :: nil)
                       (tptr tint) cc_default))
      ((Etempvar _v (tptr (Tstruct __214 noattr))) :: nil))
    (Sset _t (Etempvar _t'1 (tptr tint))))
  (Ssequence
    (Sifthenelse (Etempvar _t (tptr tint))
      (Sset _t'2
        (Ecast
          (Ederef
            (Ebinop Oadd (Etempvar _t (tptr tint))
              (Econst_int (Int.repr 0) tint) (tptr tint)) tint) tint))
      (Sset _t'2 (Ecast (Econst_int (Int.repr 0) tint) tint)))
    (Sreturn (Some (Etempvar _t'2 tint)))))
|}.

Definition f_ok_main := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __214 noattr)) ::
              (__res, (Tstruct __214 noattr)) :: nil);
  fn_temps := ((_s, tint) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _empty (Tfunction ((tptr (Tstruct __214 noattr)) :: nil) tvoid
                     {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: nil))
    (Sassign (Evar _v (Tstruct __214 noattr))
      (Evar __res (Tstruct __214 noattr))))
  (Ssequence
    (Scall None
      (Evar _fill (Tfunction ((tptr (Tstruct __214 noattr)) :: tint :: nil)
                    tbool cc_default))
      ((Eaddrof (Evar _v (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: (Econst_int (Int.repr 10) tint) ::
       nil))
    (Ssequence
      (Scall None
        (Evar _twice (Tfunction ((tptr (Tstruct __214 noattr)) :: nil) tvoid
                       cc_default))
        ((Eaddrof (Evar _v (Tstruct __214 noattr))
           (tptr (Tstruct __214 noattr))) :: nil))
      (Ssequence
        (Scall None
          (Evar _between (Tfunction ((tptr (Tstruct __214 noattr)) :: nil)
                           tvoid cc_default))
          ((Eaddrof (Evar _v (Tstruct __214 noattr))
             (tptr (Tstruct __214 noattr))) :: nil))
        (Ssequence
          (Scall None
            (Evar _through_copy (Tfunction
                                  ((tptr (Tstruct __214 noattr)) :: tint ::
                                   nil) tvoid cc_default))
            ((Eaddrof (Evar _v (Tstruct __214 noattr))
               (tptr (Tstruct __214 noattr))) ::
             (Econst_int (Int.repr 5) tint) :: nil))
          (Ssequence
            (Ssequence
              (Scall (Some _t'1)
                (Evar _sum (Tfunction ((tptr (Tstruct __214 noattr)) :: nil)
                             tint cc_default))
                ((Eaddrof (Evar _v (Tstruct __214 noattr))
                   (tptr (Tstruct __214 noattr))) :: nil))
              (Sset _s (Etempvar _t'1 tint)))
            (Ssequence
              (Scall None
                (Evar _done (Tfunction ((tptr (Tstruct __214 noattr)) :: nil)
                              tvoid cc_default))
                ((Eaddrof (Evar _v (Tstruct __214 noattr))
                   (tptr (Tstruct __214 noattr))) :: nil))
              (Sreturn (Some (Etempvar _s tint))))))))))
|}.

Definition f_ok_append := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_a, (Tstruct __214 noattr)) :: (_b, (Tstruct __214 noattr)) ::
              (__res, (Tstruct __214 noattr)) ::
              (__res__1, (Tstruct __214 noattr)) :: nil);
  fn_temps := ((_s, tint) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _empty (Tfunction ((tptr (Tstruct __214 noattr)) :: nil) tvoid
                     {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res__1 (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: nil))
    (Sassign (Evar _a (Tstruct __214 noattr))
      (Evar __res__1 (Tstruct __214 noattr))))
  (Ssequence
    (Ssequence
      (Scall None
        (Evar _empty (Tfunction ((tptr (Tstruct __214 noattr)) :: nil) tvoid
                       {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
        ((Eaddrof (Evar __res (Tstruct __214 noattr))
           (tptr (Tstruct __214 noattr))) :: nil))
      (Sassign (Evar _b (Tstruct __214 noattr))
        (Evar __res (Tstruct __214 noattr))))
    (Ssequence
      (Scall None
        (Evar _fill (Tfunction ((tptr (Tstruct __214 noattr)) :: tint :: nil)
                      tbool cc_default))
        ((Eaddrof (Evar _a (Tstruct __214 noattr))
           (tptr (Tstruct __214 noattr))) ::
         (Econst_int (Int.repr 3) tint) :: nil))
      (Ssequence
        (Scall None
          (Evar _fill (Tfunction
                        ((tptr (Tstruct __214 noattr)) :: tint :: nil) tbool
                        cc_default))
          ((Eaddrof (Evar _b (Tstruct __214 noattr))
             (tptr (Tstruct __214 noattr))) ::
           (Econst_int (Int.repr 4) tint) :: nil))
        (Ssequence
          (Scall None
            (Evar _append (Tfunction
                            ((tptr (Tstruct __214 noattr)) ::
                             (tptr (Tstruct __214 noattr)) :: nil) tvoid
                            cc_default))
            ((Eaddrof (Evar _a (Tstruct __214 noattr))
               (tptr (Tstruct __214 noattr))) ::
             (Eaddrof (Evar _b (Tstruct __214 noattr))
               (tptr (Tstruct __214 noattr))) :: nil))
          (Ssequence
            (Scall None
              (Evar _append_by (Tfunction
                                 ((tptr (Tstruct __214 noattr)) ::
                                  (tptr (Tstruct __214 noattr)) :: nil) tvoid
                                 cc_default))
              ((Eaddrof (Evar _b (Tstruct __214 noattr))
                 (tptr (Tstruct __214 noattr))) ::
               (Eaddrof (Evar _a (Tstruct __214 noattr))
                 (tptr (Tstruct __214 noattr))) :: nil))
            (Ssequence
              (Scall None
                (Evar _append_walk (Tfunction
                                     ((tptr (Tstruct __214 noattr)) ::
                                      (tptr (Tstruct __214 noattr)) :: nil)
                                     tvoid cc_default))
                ((Eaddrof (Evar _a (Tstruct __214 noattr))
                   (tptr (Tstruct __214 noattr))) ::
                 (Eaddrof (Evar _b (Tstruct __214 noattr))
                   (tptr (Tstruct __214 noattr))) :: nil))
              (Ssequence
                (Ssequence
                  (Scall (Some _t'1)
                    (Evar _append_both (Tfunction
                                         ((tptr (Tstruct __214 noattr)) ::
                                          (tptr (Tstruct __214 noattr)) ::
                                          (tptr (Tstruct __214 noattr)) ::
                                          nil) tint cc_default))
                    ((Eaddrof (Evar _a (Tstruct __214 noattr))
                       (tptr (Tstruct __214 noattr))) ::
                     (Eaddrof (Evar _b (Tstruct __214 noattr))
                       (tptr (Tstruct __214 noattr))) ::
                     (Eaddrof (Evar _b (Tstruct __214 noattr))
                       (tptr (Tstruct __214 noattr))) :: nil))
                  (Sset _s (Etempvar _t'1 tint)))
                (Ssequence
                  (Scall None
                    (Evar _append_all (Tfunction
                                        ((tptr (Tstruct __214 noattr)) ::
                                         (tptr (Tstruct __214 noattr)) ::
                                         nil) tvoid cc_default))
                    ((Eaddrof (Evar _b (Tstruct __214 noattr))
                       (tptr (Tstruct __214 noattr))) ::
                     (Eaddrof (Evar _a (Tstruct __214 noattr))
                       (tptr (Tstruct __214 noattr))) :: nil))
                  (Ssequence
                    (Scall None
                      (Evar _vec_free (Tfunction
                                        ((tptr (Tstruct __214 noattr)) ::
                                         nil) tvoid cc_default))
                      ((Eaddrof (Evar _a (Tstruct __214 noattr))
                         (tptr (Tstruct __214 noattr))) :: nil))
                    (Ssequence
                      (Scall None
                        (Evar _vec_free (Tfunction
                                          ((tptr (Tstruct __214 noattr)) ::
                                           nil) tvoid cc_default))
                        ((Eaddrof (Evar _b (Tstruct __214 noattr))
                           (tptr (Tstruct __214 noattr))) :: nil))
                      (Sreturn (Some (Etempvar _s tint))))))))))))))
|}.

Definition f_ok_copies := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_a, (Tstruct __214 noattr)) :: (_b, (Tstruct __214 noattr)) ::
              (__res, (Tstruct __214 noattr)) ::
              (__res__1, (Tstruct __214 noattr)) :: nil);
  fn_temps := ((_t, (tptr tint)) :: (_x, tint) :: (_t'2, tint) ::
               (_t'1, (tptr tint)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _empty (Tfunction ((tptr (Tstruct __214 noattr)) :: nil) tvoid
                     {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res__1 (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: nil))
    (Sassign (Evar _a (Tstruct __214 noattr))
      (Evar __res__1 (Tstruct __214 noattr))))
  (Ssequence
    (Ssequence
      (Scall None
        (Evar _empty (Tfunction ((tptr (Tstruct __214 noattr)) :: nil) tvoid
                       {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
        ((Eaddrof (Evar __res (Tstruct __214 noattr))
           (tptr (Tstruct __214 noattr))) :: nil))
      (Sassign (Evar _b (Tstruct __214 noattr))
        (Evar __res (Tstruct __214 noattr))))
    (Ssequence
      (Scall None
        (Evar _fill (Tfunction ((tptr (Tstruct __214 noattr)) :: tint :: nil)
                      tbool cc_default))
        ((Eaddrof (Evar _a (Tstruct __214 noattr))
           (tptr (Tstruct __214 noattr))) ::
         (Econst_int (Int.repr 3) tint) :: nil))
      (Ssequence
        (Scall None
          (Evar _append_copy (Tfunction
                               ((tptr (Tstruct __214 noattr)) ::
                                (tptr (Tstruct __214 noattr)) :: nil) tvoid
                               cc_default))
          ((Eaddrof (Evar _b (Tstruct __214 noattr))
             (tptr (Tstruct __214 noattr))) ::
           (Eaddrof (Evar _a (Tstruct __214 noattr))
             (tptr (Tstruct __214 noattr))) :: nil))
        (Ssequence
          (Ssequence
            (Scall (Some _t'1)
              (Evar _copy_of (Tfunction
                               ((tptr (Tstruct __214 noattr)) :: nil)
                               (tptr tint) cc_default))
              ((Eaddrof (Evar _b (Tstruct __214 noattr))
                 (tptr (Tstruct __214 noattr))) :: nil))
            (Sset _t (Etempvar _t'1 (tptr tint))))
          (Ssequence
            (Ssequence
              (Sifthenelse (Etempvar _t (tptr tint))
                (Sset _t'2
                  (Ecast
                    (Ederef
                      (Ebinop Oadd (Etempvar _t (tptr tint))
                        (Econst_int (Int.repr 0) tint) (tptr tint)) tint)
                    tint))
                (Sset _t'2 (Ecast (Econst_int (Int.repr 0) tint) tint)))
              (Sset _x (Etempvar _t'2 tint)))
            (Ssequence
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Etempvar _t (tptr tint)) :: nil))
              (Ssequence
                (Scall None
                  (Evar _vec_free (Tfunction
                                    ((tptr (Tstruct __214 noattr)) :: nil)
                                    tvoid cc_default))
                  ((Eaddrof (Evar _a (Tstruct __214 noattr))
                     (tptr (Tstruct __214 noattr))) :: nil))
                (Ssequence
                  (Scall None
                    (Evar _vec_free (Tfunction
                                      ((tptr (Tstruct __214 noattr)) :: nil)
                                      tvoid cc_default))
                    ((Eaddrof (Evar _b (Tstruct __214 noattr))
                       (tptr (Tstruct __214 noattr))) :: nil))
                  (Sreturn (Some (Etempvar _x tint))))))))))))
|}.

Definition f_ok_leaky := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __214 noattr)) ::
              (__res, (Tstruct __214 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _empty (Tfunction ((tptr (Tstruct __214 noattr)) :: nil) tvoid
                     {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: nil))
    (Sassign (Evar _v (Tstruct __214 noattr))
      (Evar __res (Tstruct __214 noattr))))
  (Ssequence
    (Scall None
      (Evar _leaky (Tfunction ((tptr (Tstruct __214 noattr)) :: nil) tvoid
                     cc_default))
      ((Eaddrof (Evar _v (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: nil))
    (Ssequence
      (Scall None
        (Evar _vec_free (Tfunction ((tptr (Tstruct __214 noattr)) :: nil)
                          tvoid cc_default))
        ((Eaddrof (Evar _v (Tstruct __214 noattr))
           (tptr (Tstruct __214 noattr))) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_bad_after_fill := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __214 noattr)) ::
              (__res, (Tstruct __214 noattr)) :: nil);
  fn_temps := ((_p, (tptr tint)) :: (_x, tint) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _empty (Tfunction ((tptr (Tstruct __214 noattr)) :: nil) tvoid
                     {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: nil))
    (Sassign (Evar _v (Tstruct __214 noattr))
      (Evar __res (Tstruct __214 noattr))))
  (Ssequence
    (Scall None
      (Evar _push (Tfunction ((tptr (Tstruct __214 noattr)) :: tint :: nil)
                    tbool cc_default))
      ((Eaddrof (Evar _v (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: (Econst_int (Int.repr 1) tint) ::
       nil))
    (Ssequence
      (Sset _p (Efield (Evar _v (Tstruct __214 noattr)) _data (tptr tint)))
      (Ssequence
        (Scall None
          (Evar _fill (Tfunction
                        ((tptr (Tstruct __214 noattr)) :: tint :: nil) tbool
                        cc_default))
          ((Eaddrof (Evar _v (Tstruct __214 noattr))
             (tptr (Tstruct __214 noattr))) ::
           (Econst_int (Int.repr 10) tint) :: nil))
        (Ssequence
          (Ssequence
            (Sifthenelse (Etempvar _p (tptr tint))
              (Sset _t'1
                (Ecast (Ederef (Etempvar _p (tptr tint)) tint) tint))
              (Sset _t'1 (Ecast (Econst_int (Int.repr 0) tint) tint)))
            (Sset _x (Etempvar _t'1 tint)))
          (Ssequence
            (Scall None
              (Evar _vec_free (Tfunction
                                ((tptr (Tstruct __214 noattr)) :: nil) tvoid
                                cc_default))
              ((Eaddrof (Evar _v (Tstruct __214 noattr))
                 (tptr (Tstruct __214 noattr))) :: nil))
            (Sreturn (Some (Etempvar _x tint)))))))))
|}.

Definition f_bad_after_done := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __214 noattr)) ::
              (__res, (Tstruct __214 noattr)) :: nil);
  fn_temps := ((_p, (tptr tint)) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _empty (Tfunction ((tptr (Tstruct __214 noattr)) :: nil) tvoid
                     {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: nil))
    (Sassign (Evar _v (Tstruct __214 noattr))
      (Evar __res (Tstruct __214 noattr))))
  (Ssequence
    (Scall None
      (Evar _fill (Tfunction ((tptr (Tstruct __214 noattr)) :: tint :: nil)
                    tbool cc_default))
      ((Eaddrof (Evar _v (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: (Econst_int (Int.repr 3) tint) ::
       nil))
    (Ssequence
      (Sset _p (Efield (Evar _v (Tstruct __214 noattr)) _data (tptr tint)))
      (Ssequence
        (Scall None
          (Evar _done (Tfunction ((tptr (Tstruct __214 noattr)) :: nil) tvoid
                        cc_default))
          ((Eaddrof (Evar _v (Tstruct __214 noattr))
             (tptr (Tstruct __214 noattr))) :: nil))
        (Ssequence
          (Sifthenelse (Etempvar _p (tptr tint))
            (Sset _t'1 (Ecast (Ederef (Etempvar _p (tptr tint)) tint) tint))
            (Sset _t'1 (Ecast (Econst_int (Int.repr 0) tint) tint)))
          (Sreturn (Some (Etempvar _t'1 tint))))))))
|}.

Definition f_bad_append_self := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_a, (Tstruct __214 noattr)) ::
              (__res, (Tstruct __214 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _empty (Tfunction ((tptr (Tstruct __214 noattr)) :: nil) tvoid
                     {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: nil))
    (Sassign (Evar _a (Tstruct __214 noattr))
      (Evar __res (Tstruct __214 noattr))))
  (Ssequence
    (Scall None
      (Evar _fill (Tfunction ((tptr (Tstruct __214 noattr)) :: tint :: nil)
                    tbool cc_default))
      ((Eaddrof (Evar _a (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: (Econst_int (Int.repr 3) tint) ::
       nil))
    (Ssequence
      (Scall None
        (Evar _append_by (Tfunction
                           ((tptr (Tstruct __214 noattr)) ::
                            (tptr (Tstruct __214 noattr)) :: nil) tvoid
                           cc_default))
        ((Eaddrof (Evar _a (Tstruct __214 noattr))
           (tptr (Tstruct __214 noattr))) ::
         (Eaddrof (Evar _a (Tstruct __214 noattr))
           (tptr (Tstruct __214 noattr))) :: nil))
      (Ssequence
        (Scall None
          (Evar _vec_free (Tfunction ((tptr (Tstruct __214 noattr)) :: nil)
                            tvoid cc_default))
          ((Eaddrof (Evar _a (Tstruct __214 noattr))
             (tptr (Tstruct __214 noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_bad_after_append := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_a, (Tstruct __214 noattr)) :: (_b, (Tstruct __214 noattr)) ::
              (__res, (Tstruct __214 noattr)) ::
              (__res__1, (Tstruct __214 noattr)) :: nil);
  fn_temps := ((_p, (tptr tint)) :: (_x, tint) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _empty (Tfunction ((tptr (Tstruct __214 noattr)) :: nil) tvoid
                     {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res__1 (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: nil))
    (Sassign (Evar _a (Tstruct __214 noattr))
      (Evar __res__1 (Tstruct __214 noattr))))
  (Ssequence
    (Ssequence
      (Scall None
        (Evar _empty (Tfunction ((tptr (Tstruct __214 noattr)) :: nil) tvoid
                       {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
        ((Eaddrof (Evar __res (Tstruct __214 noattr))
           (tptr (Tstruct __214 noattr))) :: nil))
      (Sassign (Evar _b (Tstruct __214 noattr))
        (Evar __res (Tstruct __214 noattr))))
    (Ssequence
      (Scall None
        (Evar _fill (Tfunction ((tptr (Tstruct __214 noattr)) :: tint :: nil)
                      tbool cc_default))
        ((Eaddrof (Evar _a (Tstruct __214 noattr))
           (tptr (Tstruct __214 noattr))) ::
         (Econst_int (Int.repr 3) tint) :: nil))
      (Ssequence
        (Scall None
          (Evar _fill (Tfunction
                        ((tptr (Tstruct __214 noattr)) :: tint :: nil) tbool
                        cc_default))
          ((Eaddrof (Evar _b (Tstruct __214 noattr))
             (tptr (Tstruct __214 noattr))) ::
           (Econst_int (Int.repr 4) tint) :: nil))
        (Ssequence
          (Sset _p
            (Efield (Evar _a (Tstruct __214 noattr)) _data (tptr tint)))
          (Ssequence
            (Scall None
              (Evar _append (Tfunction
                              ((tptr (Tstruct __214 noattr)) ::
                               (tptr (Tstruct __214 noattr)) :: nil) tvoid
                              cc_default))
              ((Eaddrof (Evar _a (Tstruct __214 noattr))
                 (tptr (Tstruct __214 noattr))) ::
               (Eaddrof (Evar _b (Tstruct __214 noattr))
                 (tptr (Tstruct __214 noattr))) :: nil))
            (Ssequence
              (Ssequence
                (Sifthenelse (Etempvar _p (tptr tint))
                  (Sset _t'1
                    (Ecast (Ederef (Etempvar _p (tptr tint)) tint) tint))
                  (Sset _t'1 (Ecast (Econst_int (Int.repr 0) tint) tint)))
                (Sset _x (Etempvar _t'1 tint)))
              (Ssequence
                (Scall None
                  (Evar _vec_free (Tfunction
                                    ((tptr (Tstruct __214 noattr)) :: nil)
                                    tvoid cc_default))
                  ((Eaddrof (Evar _a (Tstruct __214 noattr))
                     (tptr (Tstruct __214 noattr))) :: nil))
                (Ssequence
                  (Scall None
                    (Evar _vec_free (Tfunction
                                      ((tptr (Tstruct __214 noattr)) :: nil)
                                      tvoid cc_default))
                    ((Eaddrof (Evar _b (Tstruct __214 noattr))
                       (tptr (Tstruct __214 noattr))) :: nil))
                  (Sreturn (Some (Etempvar _x tint))))))))))))
|}.

Definition f_bad_no_done := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __214 noattr)) ::
              (__res, (Tstruct __214 noattr)) :: nil);
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _empty (Tfunction ((tptr (Tstruct __214 noattr)) :: nil) tvoid
                     {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: nil))
    (Sassign (Evar _v (Tstruct __214 noattr))
      (Evar __res (Tstruct __214 noattr))))
  (Ssequence
    (Scall None
      (Evar _fill (Tfunction ((tptr (Tstruct __214 noattr)) :: tint :: nil)
                    tbool cc_default))
      ((Eaddrof (Evar _v (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: (Econst_int (Int.repr 3) tint) ::
       nil))
    (Ssequence
      (Scall (Some _t'1)
        (Evar _sum (Tfunction ((tptr (Tstruct __214 noattr)) :: nil) tint
                     cc_default))
        ((Eaddrof (Evar _v (Tstruct __214 noattr))
           (tptr (Tstruct __214 noattr))) :: nil))
      (Sreturn (Some (Etempvar _t'1 tint))))))
|}.

Definition composites : list composite_definition :=
(Composite __214 Struct
   (Member_plain _data (tptr tint) :: Member_plain _len tulong ::
    Member_plain _cap tulong :: nil)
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
 (_realloc,
   Gfun(External (EF_external "realloc"
                   (mksignature (AST.Xptr :: AST.Xlong :: nil) AST.Xptr
                     cc_default)) ((tptr tvoid) :: tulong :: nil)
     (tptr tvoid) cc_default)) ::
 (_free, Gfun(External EF_free ((tptr tvoid) :: nil) tvoid cc_default)) ::
 (_push, Gfun(Internal f_push)) :: (_empty, Gfun(Internal f_empty)) ::
 (_vec_free, Gfun(Internal f_vec_free)) :: (_fill, Gfun(Internal f_fill)) ::
 (_sum, Gfun(Internal f_sum)) :: (_twice, Gfun(Internal f_twice)) ::
 (_between, Gfun(Internal f_between)) ::
 (_through_copy, Gfun(Internal f_through_copy)) ::
 (_done, Gfun(Internal f_done)) :: (_append, Gfun(Internal f_append)) ::
 (_append_by, Gfun(Internal f_append_by)) ::
 (_append_walk, Gfun(Internal f_append_walk)) ::
 (_append_both, Gfun(Internal f_append_both)) ::
 (_push_all, Gfun(Internal f_push_all)) ::
 (_append_all, Gfun(Internal f_append_all)) ::
 (_bad_stale, Gfun(Internal f_bad_stale)) ::
 (_bad_between, Gfun(Internal f_bad_between)) ::
 (_bad_loop, Gfun(Internal f_bad_loop)) ::
 (_bad_local, Gfun(Internal f_bad_local)) ::
 (_bad_twice, Gfun(Internal f_bad_twice)) ::
 (_bad_free, Gfun(Internal f_bad_free)) ::
 (_bad_done, Gfun(Internal f_bad_done)) ::
 (_bad_append, Gfun(Internal f_bad_append)) ::
 (_bad_append_all, Gfun(Internal f_bad_append_all)) ::
 (_bad_append_free, Gfun(Internal f_bad_append_free)) ::
 (_kept, Gvar v_kept) :: (_bad_keep, Gfun(Internal f_bad_keep)) ::
 (_bad_sum, Gfun(Internal f_bad_sum)) :: (_leaky, Gfun(Internal f_leaky)) ::
 (_copy_of, Gfun(Internal f_copy_of)) ::
 (_append_copy, Gfun(Internal f_append_copy)) ::
 (_leaky_early, Gfun(Internal f_leaky_early)) ::
 (_leaky_loop, Gfun(Internal f_leaky_loop)) ::
 (_leaky_ignored, Gfun(Internal f_leaky_ignored)) ::
 (_leaky_sum, Gfun(Internal f_leaky_sum)) ::
 (_ok_main, Gfun(Internal f_ok_main)) ::
 (_ok_append, Gfun(Internal f_ok_append)) ::
 (_ok_copies, Gfun(Internal f_ok_copies)) ::
 (_ok_leaky, Gfun(Internal f_ok_leaky)) ::
 (_bad_after_fill, Gfun(Internal f_bad_after_fill)) ::
 (_bad_after_done, Gfun(Internal f_bad_after_done)) ::
 (_bad_append_self, Gfun(Internal f_bad_append_self)) ::
 (_bad_after_append, Gfun(Internal f_bad_after_append)) ::
 (_bad_no_done, Gfun(Internal f_bad_no_done)) :: nil).

Definition public_idents : list ident :=
(_bad_no_done :: _bad_after_append :: _bad_append_self :: _bad_after_done ::
 _bad_after_fill :: _ok_leaky :: _ok_copies :: _ok_append :: _ok_main ::
 _leaky_sum :: _leaky_ignored :: _leaky_loop :: _leaky_early ::
 _append_copy :: _copy_of :: _leaky :: _bad_sum :: _bad_keep :: _kept ::
 _bad_append_free :: _bad_append_all :: _bad_append :: _bad_done ::
 _bad_free :: _bad_twice :: _bad_local :: _bad_loop :: _bad_between ::
 _bad_stale :: _append_all :: _push_all :: _append_both :: _append_walk ::
 _append_by :: _append :: _done :: _through_copy :: _between :: _twice ::
 _sum :: _fill :: _vec_free :: _empty :: _push :: _free :: _realloc ::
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


