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
  Definition source_file := "growing.c".
  Definition normalized := false.
End Info.

Definition __101 : ident := $"_101".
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
Definition _b : ident := $"b".
Definition _bad_first : ident := $"bad_first".
Definition _bad_push_all : ident := $"bad_push_all".
Definition _bad_push_keeps : ident := $"bad_push_keeps".
Definition _bad_push_keeps_new : ident := $"bad_push_keeps_new".
Definition _bad_push_old : ident := $"bad_push_old".
Definition _bad_realloc : ident := $"bad_realloc".
Definition _bad_share : ident := $"bad_share".
Definition _bad_shrink_forgets : ident := $"bad_shrink_forgets".
Definition _bad_shrink_reads : ident := $"bad_shrink_reads".
Definition _bad_stale : ident := $"bad_stale".
Definition _cap : ident := $"cap".
Definition _empty : ident := $"empty".
Definition _free : ident := $"free".
Definition _grow : ident := $"grow".
Definition _i : ident := $"i".
Definition _items : ident := $"items".
Definition _kept : ident := $"kept".
Definition _len : ident := $"len".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _min_cap : ident := $"min_cap".
Definition _n : ident := $"n".
Definition _new_cap : ident := $"new_cap".
Definition _ok_main : ident := $"ok_main".
Definition _old : ident := $"old".
Definition _p : ident := $"p".
Definition _push : ident := $"push".
Definition _push_copy : ident := $"push_copy".
Definition _push_twice : ident := $"push_twice".
Definition _q : ident := $"q".
Definition _realloc : ident := $"realloc".
Definition _release : ident := $"release".
Definition _s : ident := $"s".
Definition _shrink : ident := $"shrink".
Definition _sum_of : ident := $"sum_of".
Definition _v : ident := $"v".
Definition _w : ident := $"w".
Definition _x : ident := $"x".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.

Definition v_kept := {|
  gvar_info := (tptr tint);
  gvar_init := (Init_space 8 :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition f_grow := {|
  fn_return := tbool;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __101 noattr))) :: (_min_cap, tulong) ::
                nil);
  fn_vars := nil;
  fn_temps := ((_new_cap, tulong) :: (_p, (tptr tint)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _new_cap
    (Ebinop Omul
      (Efield
        (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
          (Tstruct __101 noattr)) _cap tulong) (Econst_int (Int.repr 2) tint)
      tulong))
  (Ssequence
    (Sifthenelse (Ebinop Olt (Etempvar _new_cap tulong)
                   (Etempvar _min_cap tulong) tint)
      (Sset _new_cap (Etempvar _min_cap tulong))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'1)
          (Evar _realloc (Tfunction ((tptr tvoid) :: tulong :: nil)
                           (tptr tvoid) cc_default))
          ((Efield
             (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
               (Tstruct __101 noattr)) _items (tptr tint)) ::
           (Ebinop Omul (Etempvar _new_cap tulong) (Esizeof tint tulong)
             tulong) :: nil))
        (Sset _p (Etempvar _t'1 (tptr tvoid))))
      (Ssequence
        (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tint)) tint)
          (Sreturn (Some (Econst_int (Int.repr 0) tint)))
          Sskip)
        (Ssequence
          (Sassign
            (Efield
              (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
                (Tstruct __101 noattr)) _items (tptr tint))
            (Etempvar _p (tptr tint)))
          (Ssequence
            (Sassign
              (Efield
                (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
                  (Tstruct __101 noattr)) _cap tulong)
              (Etempvar _new_cap tulong))
            (Sreturn (Some (Econst_int (Int.repr 1) tint)))))))))
|}.

Definition f_push := {|
  fn_return := tbool;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __101 noattr))) :: (_x, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'3, tulong) :: (_t'2, tbool) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Eunop Onotbool (Etempvar _v (tptr (Tstruct __101 noattr)))
                 tint)
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))
    Sskip)
  (Ssequence
    (Ssequence
      (Sifthenelse (Ebinop Oge
                     (Efield
                       (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
                         (Tstruct __101 noattr)) _len tulong)
                     (Efield
                       (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
                         (Tstruct __101 noattr)) _cap tulong) tint)
        (Ssequence
          (Scall (Some _t'2)
            (Evar _grow (Tfunction
                          ((tptr (Tstruct __101 noattr)) :: tulong :: nil)
                          tbool cc_default))
            ((Etempvar _v (tptr (Tstruct __101 noattr))) ::
             (Ebinop Oadd
               (Efield
                 (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
                   (Tstruct __101 noattr)) _len tulong)
               (Econst_int (Int.repr 1) tint) tulong) :: nil))
          (Sset _t'1
            (Ecast (Eunop Onotbool (Etempvar _t'2 tbool) tint) tbool)))
        (Sset _t'1 (Econst_int (Int.repr 0) tint)))
      (Sifthenelse (Etempvar _t'1 tint)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))
        Sskip))
    (Ssequence
      (Ssequence
        (Ssequence
          (Sset _t'3
            (Efield
              (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
                (Tstruct __101 noattr)) _len tulong))
          (Sassign
            (Efield
              (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
                (Tstruct __101 noattr)) _len tulong)
            (Ebinop Oadd (Etempvar _t'3 tulong)
              (Econst_int (Int.repr 1) tint) tulong)))
        (Sassign
          (Ederef
            (Ebinop Oadd
              (Efield
                (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
                  (Tstruct __101 noattr)) _items (tptr tint))
              (Etempvar _t'3 tulong) (tptr tint)) tint) (Etempvar _x tint)))
      (Sreturn (Some (Econst_int (Int.repr 1) tint))))))
|}.

Definition f_push_twice := {|
  fn_return := tbool;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __101 noattr))) :: (_x, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'3, tbool) :: (_t'2, tint) :: (_t'1, tbool) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _push (Tfunction ((tptr (Tstruct __101 noattr)) :: tint :: nil)
                    tbool cc_default))
      ((Etempvar _v (tptr (Tstruct __101 noattr))) :: (Etempvar _x tint) ::
       nil))
    (Sifthenelse (Etempvar _t'1 tbool)
      (Ssequence
        (Scall (Some _t'3)
          (Evar _push (Tfunction
                        ((tptr (Tstruct __101 noattr)) :: tint :: nil) tbool
                        cc_default))
          ((Etempvar _v (tptr (Tstruct __101 noattr))) ::
           (Etempvar _x tint) :: nil))
        (Sset _t'2 (Ecast (Etempvar _t'3 tbool) tbool)))
      (Sset _t'2 (Econst_int (Int.repr 0) tint))))
  (Sreturn (Some (Etempvar _t'2 tint))))
|}.

Definition f_push_copy := {|
  fn_return := tbool;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __101 noattr))) :: (_x, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_i, tulong) :: (_cap, tulong) :: (_p, (tptr tint)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _cap
    (Ebinop Oadd
      (Ebinop Omul
        (Efield
          (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
            (Tstruct __101 noattr)) _cap tulong)
        (Econst_int (Int.repr 2) tint) tulong) (Econst_int (Int.repr 1) tint)
      tulong))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Ebinop Omul (Etempvar _cap tulong) (Esizeof tint tulong) tulong) ::
         nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    (Ssequence
      (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tint)) tint)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))
        Sskip)
      (Ssequence
        (Ssequence
          (Sset _i (Ecast (Econst_int (Int.repr 0) tint) tulong))
          (Sloop
            (Ssequence
              (Sifthenelse (Ebinop Olt (Etempvar _i tulong)
                             (Efield
                               (Ederef
                                 (Etempvar _v (tptr (Tstruct __101 noattr)))
                                 (Tstruct __101 noattr)) _len tulong) tint)
                Sskip
                Sbreak)
              (Sassign
                (Ederef
                  (Ebinop Oadd (Etempvar _p (tptr tint)) (Etempvar _i tulong)
                    (tptr tint)) tint)
                (Ederef
                  (Ebinop Oadd
                    (Efield
                      (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
                        (Tstruct __101 noattr)) _items (tptr tint))
                    (Etempvar _i tulong) (tptr tint)) tint)))
            (Sset _i
              (Ebinop Oadd (Etempvar _i tulong)
                (Econst_int (Int.repr 1) tint) tulong))))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield
               (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
                 (Tstruct __101 noattr)) _items (tptr tint)) :: nil))
          (Ssequence
            (Sassign
              (Ederef
                (Ebinop Oadd (Etempvar _p (tptr tint))
                  (Efield
                    (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
                      (Tstruct __101 noattr)) _len tulong) (tptr tint)) tint)
              (Etempvar _x tint))
            (Ssequence
              (Sassign
                (Efield
                  (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
                    (Tstruct __101 noattr)) _items (tptr tint))
                (Etempvar _p (tptr tint)))
              (Ssequence
                (Sassign
                  (Efield
                    (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
                      (Tstruct __101 noattr)) _len tulong)
                  (Ebinop Oadd
                    (Efield
                      (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
                        (Tstruct __101 noattr)) _len tulong)
                    (Econst_int (Int.repr 1) tint) tulong))
                (Ssequence
                  (Sassign
                    (Efield
                      (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
                        (Tstruct __101 noattr)) _cap tulong)
                    (Etempvar _cap tulong))
                  (Sreturn (Some (Econst_int (Int.repr 1) tint))))))))))))
|}.

Definition f_shrink := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __101 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tint)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Oeq
                 (Efield
                   (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
                     (Tstruct __101 noattr)) _len tulong)
                 (Econst_int (Int.repr 0) tint) tint)
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield
           (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
             (Tstruct __101 noattr)) _items (tptr tint)) :: nil))
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
              (Tstruct __101 noattr)) _items (tptr tint))
          (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
        (Ssequence
          (Sassign
            (Efield
              (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
                (Tstruct __101 noattr)) _cap tulong)
            (Econst_int (Int.repr 0) tint))
          (Sreturn None))))
    Sskip)
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _realloc (Tfunction ((tptr tvoid) :: tulong :: nil)
                         (tptr tvoid) cc_default))
        ((Efield
           (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
             (Tstruct __101 noattr)) _items (tptr tint)) ::
         (Ebinop Omul
           (Efield
             (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
               (Tstruct __101 noattr)) _len tulong) (Esizeof tint tulong)
           tulong) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    (Sifthenelse (Etempvar _p (tptr tint))
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
              (Tstruct __101 noattr)) _items (tptr tint))
          (Etempvar _p (tptr tint)))
        (Sassign
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
              (Tstruct __101 noattr)) _cap tulong)
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
              (Tstruct __101 noattr)) _len tulong)))
      Sskip)))
|}.

Definition f_sum_of := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_v, (Tstruct __101 noattr)) :: nil);
  fn_temps := ((_i, tint) :: (_s, tint) :: nil);
  fn_body :=
(Ssequence
  (Sset _s (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sassign (Efield (Evar _v (Tstruct __101 noattr)) _items (tptr tint))
      (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
    (Ssequence
      (Sassign (Efield (Evar _v (Tstruct __101 noattr)) _len tulong)
        (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Sassign (Efield (Evar _v (Tstruct __101 noattr)) _cap tulong)
          (Econst_int (Int.repr 0) tint))
        (Ssequence
          (Ssequence
            (Sset _i (Econst_int (Int.repr 0) tint))
            (Sloop
              (Ssequence
                (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                               (Etempvar _n tint) tint)
                  Sskip
                  Sbreak)
                (Scall None
                  (Evar _push (Tfunction
                                ((tptr (Tstruct __101 noattr)) :: tint ::
                                 nil) tbool cc_default))
                  ((Eaddrof (Evar _v (Tstruct __101 noattr))
                     (tptr (Tstruct __101 noattr))) :: (Etempvar _i tint) ::
                   nil)))
              (Sset _i
                (Ebinop Oadd (Etempvar _i tint)
                  (Econst_int (Int.repr 1) tint) tint))))
          (Ssequence
            (Ssequence
              (Sset _i (Econst_int (Int.repr 0) tint))
              (Sloop
                (Ssequence
                  (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                                 (Ecast
                                   (Efield (Evar _v (Tstruct __101 noattr))
                                     _len tulong) tint) tint)
                    Sskip
                    Sbreak)
                  (Sset _s
                    (Ebinop Oadd (Etempvar _s tint)
                      (Ederef
                        (Ebinop Oadd
                          (Efield (Evar _v (Tstruct __101 noattr)) _items
                            (tptr tint)) (Etempvar _i tint) (tptr tint))
                        tint) tint)))
                (Sset _i
                  (Ebinop Oadd (Etempvar _i tint)
                    (Econst_int (Int.repr 1) tint) tint))))
            (Ssequence
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Efield (Evar _v (Tstruct __101 noattr)) _items (tptr tint)) ::
                 nil))
              (Sreturn (Some (Etempvar _s tint))))))))))
|}.

Definition f_empty := {|
  fn_return := tvoid;
  fn_callconv := {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|};
  fn_params := ((__res, (tptr (Tstruct __101 noattr))) :: nil);
  fn_vars := ((_v, (Tstruct __101 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _v (Tstruct __101 noattr)) _items (tptr tint))
    (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Sassign (Efield (Evar _v (Tstruct __101 noattr)) _len tulong)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sassign (Efield (Evar _v (Tstruct __101 noattr)) _cap tulong)
        (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Sassign
          (Ederef (Etempvar __res (tptr (Tstruct __101 noattr)))
            (Tstruct __101 noattr)) (Evar _v (Tstruct __101 noattr)))
        (Sreturn None)))))
|}.

Definition f_release := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __101 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Efield
       (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
         (Tstruct __101 noattr)) _items (tptr tint)) :: nil))
  (Ssequence
    (Sassign
      (Efield
        (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
          (Tstruct __101 noattr)) _items (tptr tint))
      (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
            (Tstruct __101 noattr)) _len tulong)
        (Econst_int (Int.repr 0) tint))
      (Sassign
        (Efield
          (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
            (Tstruct __101 noattr)) _cap tulong)
        (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_bad_push_keeps := {|
  fn_return := tbool;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __101 noattr))) :: (_x, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, tbool) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Evar _kept (tptr tint))
    (Efield
      (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
        (Tstruct __101 noattr)) _items (tptr tint)))
  (Ssequence
    (Scall (Some _t'1)
      (Evar _push (Tfunction ((tptr (Tstruct __101 noattr)) :: tint :: nil)
                    tbool cc_default))
      ((Etempvar _v (tptr (Tstruct __101 noattr))) :: (Etempvar _x tint) ::
       nil))
    (Sreturn (Some (Etempvar _t'1 tbool)))))
|}.

Definition f_bad_push_keeps_new := {|
  fn_return := tbool;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __101 noattr))) :: (_x, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_b, tbool) :: (_t'1, tbool) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _push (Tfunction ((tptr (Tstruct __101 noattr)) :: tint :: nil)
                    tbool cc_default))
      ((Etempvar _v (tptr (Tstruct __101 noattr))) :: (Etempvar _x tint) ::
       nil))
    (Sset _b (Ecast (Etempvar _t'1 tbool) tbool)))
  (Ssequence
    (Sassign (Evar _kept (tptr tint))
      (Efield
        (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
          (Tstruct __101 noattr)) _items (tptr tint)))
    (Sreturn (Some (Etempvar _b tbool)))))
|}.

Definition f_bad_push_all := {|
  fn_return := tbool;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __101 noattr))) ::
                (_w, (tptr (Tstruct __101 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_i, tulong) :: (_t'1, tbool) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Sset _i (Ecast (Econst_int (Int.repr 0) tint) tulong))
    (Sloop
      (Ssequence
        (Sifthenelse (Ebinop Olt (Etempvar _i tulong)
                       (Efield
                         (Ederef (Etempvar _w (tptr (Tstruct __101 noattr)))
                           (Tstruct __101 noattr)) _len tulong) tint)
          Sskip
          Sbreak)
        (Ssequence
          (Scall (Some _t'1)
            (Evar _push (Tfunction
                          ((tptr (Tstruct __101 noattr)) :: tint :: nil)
                          tbool cc_default))
            ((Etempvar _v (tptr (Tstruct __101 noattr))) ::
             (Ederef
               (Ebinop Oadd
                 (Efield
                   (Ederef (Etempvar _w (tptr (Tstruct __101 noattr)))
                     (Tstruct __101 noattr)) _items (tptr tint))
                 (Etempvar _i tulong) (tptr tint)) tint) :: nil))
          (Sifthenelse (Eunop Onotbool (Etempvar _t'1 tbool) tint)
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))
            Sskip)))
      (Sset _i
        (Ebinop Oadd (Etempvar _i tulong) (Econst_int (Int.repr 1) tint)
          tulong))))
  (Ssequence
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield
         (Ederef (Etempvar _w (tptr (Tstruct __101 noattr)))
           (Tstruct __101 noattr)) _items (tptr tint)) :: nil))
    (Sreturn (Some (Econst_int (Int.repr 1) tint)))))
|}.

Definition f_bad_share := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __101 noattr))) ::
                (_w, (tptr (Tstruct __101 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Efield
       (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
         (Tstruct __101 noattr)) _items (tptr tint)) :: nil))
  (Ssequence
    (Sassign
      (Efield
        (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
          (Tstruct __101 noattr)) _items (tptr tint))
      (Efield
        (Ederef (Etempvar _w (tptr (Tstruct __101 noattr)))
          (Tstruct __101 noattr)) _items (tptr tint)))
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
            (Tstruct __101 noattr)) _len tulong)
        (Efield
          (Ederef (Etempvar _w (tptr (Tstruct __101 noattr)))
            (Tstruct __101 noattr)) _len tulong))
      (Sassign
        (Efield
          (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
            (Tstruct __101 noattr)) _cap tulong)
        (Efield
          (Ederef (Etempvar _w (tptr (Tstruct __101 noattr)))
            (Tstruct __101 noattr)) _cap tulong)))))
|}.

Definition f_bad_first := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __101 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _push (Tfunction ((tptr (Tstruct __101 noattr)) :: tint :: nil)
                  tbool cc_default))
    ((Etempvar _v (tptr (Tstruct __101 noattr))) ::
     (Econst_int (Int.repr 0) tint) :: nil))
  (Sreturn (Some (Ederef
                   (Ebinop Oadd
                     (Efield
                       (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
                         (Tstruct __101 noattr)) _items (tptr tint))
                     (Econst_int (Int.repr 0) tint) (tptr tint)) tint))))
|}.

Definition f_bad_push_old := {|
  fn_return := tbool;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __101 noattr))) :: (_x, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_old, (tptr tint)) :: (_t'3, tulong) :: (_t'2, tbool) ::
               (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Sset _old
    (Efield
      (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
        (Tstruct __101 noattr)) _items (tptr tint)))
  (Ssequence
    (Ssequence
      (Sifthenelse (Ebinop Oge
                     (Efield
                       (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
                         (Tstruct __101 noattr)) _len tulong)
                     (Efield
                       (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
                         (Tstruct __101 noattr)) _cap tulong) tint)
        (Ssequence
          (Scall (Some _t'2)
            (Evar _grow (Tfunction
                          ((tptr (Tstruct __101 noattr)) :: tulong :: nil)
                          tbool cc_default))
            ((Etempvar _v (tptr (Tstruct __101 noattr))) ::
             (Ebinop Oadd
               (Efield
                 (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
                   (Tstruct __101 noattr)) _len tulong)
               (Econst_int (Int.repr 1) tint) tulong) :: nil))
          (Sset _t'1
            (Ecast (Eunop Onotbool (Etempvar _t'2 tbool) tint) tbool)))
        (Sset _t'1 (Econst_int (Int.repr 0) tint)))
      (Sifthenelse (Etempvar _t'1 tint)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))
        Sskip))
    (Ssequence
      (Ssequence
        (Ssequence
          (Sset _t'3
            (Efield
              (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
                (Tstruct __101 noattr)) _len tulong))
          (Sassign
            (Efield
              (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
                (Tstruct __101 noattr)) _len tulong)
            (Ebinop Oadd (Etempvar _t'3 tulong)
              (Econst_int (Int.repr 1) tint) tulong)))
        (Sassign
          (Ederef
            (Ebinop Oadd (Etempvar _old (tptr tint)) (Etempvar _t'3 tulong)
              (tptr tint)) tint) (Etempvar _x tint)))
      (Sreturn (Some (Econst_int (Int.repr 1) tint))))))
|}.

Definition f_bad_shrink_reads := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __101 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_old, (tptr tint)) :: (_p, (tptr tint)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _old
    (Efield
      (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
        (Tstruct __101 noattr)) _items (tptr tint)))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _realloc (Tfunction ((tptr tvoid) :: tulong :: nil)
                         (tptr tvoid) cc_default))
        ((Etempvar _old (tptr tint)) :: (Econst_int (Int.repr 4) tint) ::
         nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    (Ssequence
      (Sifthenelse (Etempvar _p (tptr tint))
        (Ssequence
          (Sassign
            (Efield
              (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
                (Tstruct __101 noattr)) _items (tptr tint))
            (Etempvar _p (tptr tint)))
          (Sassign
            (Efield
              (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
                (Tstruct __101 noattr)) _cap tulong)
            (Econst_int (Int.repr 1) tint)))
        Sskip)
      (Sreturn (Some (Ederef (Etempvar _old (tptr tint)) tint))))))
|}.

Definition f_bad_shrink_forgets := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __101 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tint)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _realloc (Tfunction ((tptr tvoid) :: tulong :: nil) (tptr tvoid)
                       cc_default))
      ((Efield
         (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
           (Tstruct __101 noattr)) _items (tptr tint)) ::
       (Econst_int (Int.repr 4) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Sifthenelse (Etempvar _p (tptr tint))
    (Sassign
      (Efield
        (Ederef (Etempvar _v (tptr (Tstruct __101 noattr)))
          (Tstruct __101 noattr)) _cap tulong)
      (Econst_int (Int.repr 1) tint))
    Sskip))
|}.

Definition f_ok_main := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __101 noattr)) ::
              (__res, (Tstruct __101 noattr)) :: nil);
  fn_temps := ((_s, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _empty (Tfunction ((tptr (Tstruct __101 noattr)) :: nil) tvoid
                     {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __101 noattr))
         (tptr (Tstruct __101 noattr))) :: nil))
    (Sassign (Evar _v (Tstruct __101 noattr))
      (Evar __res (Tstruct __101 noattr))))
  (Ssequence
    (Scall None
      (Evar _push (Tfunction ((tptr (Tstruct __101 noattr)) :: tint :: nil)
                    tbool cc_default))
      ((Eaddrof (Evar _v (Tstruct __101 noattr))
         (tptr (Tstruct __101 noattr))) :: (Econst_int (Int.repr 1) tint) ::
       nil))
    (Ssequence
      (Scall None
        (Evar _push_twice (Tfunction
                            ((tptr (Tstruct __101 noattr)) :: tint :: nil)
                            tbool cc_default))
        ((Eaddrof (Evar _v (Tstruct __101 noattr))
           (tptr (Tstruct __101 noattr))) ::
         (Econst_int (Int.repr 2) tint) :: nil))
      (Ssequence
        (Scall None
          (Evar _push_copy (Tfunction
                             ((tptr (Tstruct __101 noattr)) :: tint :: nil)
                             tbool cc_default))
          ((Eaddrof (Evar _v (Tstruct __101 noattr))
             (tptr (Tstruct __101 noattr))) ::
           (Econst_int (Int.repr 3) tint) :: nil))
        (Ssequence
          (Scall None
            (Evar _shrink (Tfunction ((tptr (Tstruct __101 noattr)) :: nil)
                            tvoid cc_default))
            ((Eaddrof (Evar _v (Tstruct __101 noattr))
               (tptr (Tstruct __101 noattr))) :: nil))
          (Ssequence
            (Sset _s
              (Ederef
                (Ebinop Oadd
                  (Efield (Evar _v (Tstruct __101 noattr)) _items
                    (tptr tint)) (Econst_int (Int.repr 0) tint) (tptr tint))
                tint))
            (Ssequence
              (Scall None
                (Evar _release (Tfunction
                                 ((tptr (Tstruct __101 noattr)) :: nil) tvoid
                                 cc_default))
                ((Eaddrof (Evar _v (Tstruct __101 noattr))
                   (tptr (Tstruct __101 noattr))) :: nil))
              (Sreturn (Some (Etempvar _s tint))))))))))
|}.

Definition f_bad_stale := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __101 noattr)) ::
              (__res, (Tstruct __101 noattr)) :: nil);
  fn_temps := ((_p, (tptr tint)) :: (_x, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _empty (Tfunction ((tptr (Tstruct __101 noattr)) :: nil) tvoid
                     {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __101 noattr))
         (tptr (Tstruct __101 noattr))) :: nil))
    (Sassign (Evar _v (Tstruct __101 noattr))
      (Evar __res (Tstruct __101 noattr))))
  (Ssequence
    (Scall None
      (Evar _push (Tfunction ((tptr (Tstruct __101 noattr)) :: tint :: nil)
                    tbool cc_default))
      ((Eaddrof (Evar _v (Tstruct __101 noattr))
         (tptr (Tstruct __101 noattr))) :: (Econst_int (Int.repr 1) tint) ::
       nil))
    (Ssequence
      (Sset _p (Efield (Evar _v (Tstruct __101 noattr)) _items (tptr tint)))
      (Ssequence
        (Scall None
          (Evar _push (Tfunction
                        ((tptr (Tstruct __101 noattr)) :: tint :: nil) tbool
                        cc_default))
          ((Eaddrof (Evar _v (Tstruct __101 noattr))
             (tptr (Tstruct __101 noattr))) ::
           (Econst_int (Int.repr 2) tint) :: nil))
        (Ssequence
          (Sset _x (Ederef (Etempvar _p (tptr tint)) tint))
          (Ssequence
            (Scall None
              (Evar _release (Tfunction
                               ((tptr (Tstruct __101 noattr)) :: nil) tvoid
                               cc_default))
              ((Eaddrof (Evar _v (Tstruct __101 noattr))
                 (tptr (Tstruct __101 noattr))) :: nil))
            (Sreturn (Some (Etempvar _x tint)))))))))
|}.

Definition f_bad_realloc := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tint)) :: (_q, (tptr tint)) ::
               (_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 4) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tint)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _realloc (Tfunction ((tptr tvoid) :: tulong :: nil)
                           (tptr tvoid) cc_default))
          ((Etempvar _p (tptr tint)) :: (Econst_int (Int.repr 8) tint) ::
           nil))
        (Sset _q (Etempvar _t'2 (tptr tvoid))))
      (Ssequence
        (Sifthenelse (Eunop Onotbool (Etempvar _q (tptr tint)) tint)
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _p (tptr tint)) :: nil))
            (Sreturn (Some (Econst_int (Int.repr 1) tint))))
          Sskip)
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _q (tptr tint)) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition composites : list composite_definition :=
(Composite __101 Struct
   (Member_plain _items (tptr tint) :: Member_plain _len tulong ::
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
 (_kept, Gvar v_kept) :: (_grow, Gfun(Internal f_grow)) ::
 (_push, Gfun(Internal f_push)) ::
 (_push_twice, Gfun(Internal f_push_twice)) ::
 (_push_copy, Gfun(Internal f_push_copy)) ::
 (_shrink, Gfun(Internal f_shrink)) :: (_sum_of, Gfun(Internal f_sum_of)) ::
 (_empty, Gfun(Internal f_empty)) :: (_release, Gfun(Internal f_release)) ::
 (_bad_push_keeps, Gfun(Internal f_bad_push_keeps)) ::
 (_bad_push_keeps_new, Gfun(Internal f_bad_push_keeps_new)) ::
 (_bad_push_all, Gfun(Internal f_bad_push_all)) ::
 (_bad_share, Gfun(Internal f_bad_share)) ::
 (_bad_first, Gfun(Internal f_bad_first)) ::
 (_bad_push_old, Gfun(Internal f_bad_push_old)) ::
 (_bad_shrink_reads, Gfun(Internal f_bad_shrink_reads)) ::
 (_bad_shrink_forgets, Gfun(Internal f_bad_shrink_forgets)) ::
 (_ok_main, Gfun(Internal f_ok_main)) ::
 (_bad_stale, Gfun(Internal f_bad_stale)) ::
 (_bad_realloc, Gfun(Internal f_bad_realloc)) :: nil).

Definition public_idents : list ident :=
(_bad_realloc :: _bad_stale :: _ok_main :: _bad_shrink_forgets ::
 _bad_shrink_reads :: _bad_push_old :: _bad_first :: _bad_share ::
 _bad_push_all :: _bad_push_keeps_new :: _bad_push_keeps :: _release ::
 _empty :: _sum_of :: _shrink :: _push_copy :: _push_twice :: _push ::
 _free :: _realloc :: _malloc :: ___builtin_debug ::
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


