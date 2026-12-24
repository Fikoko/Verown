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
  Definition source_file := "fields.c".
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
Definition _bad_after_free : ident := $"bad_after_free".
Definition _bad_copy : ident := $"bad_copy".
Definition _bad_double_free : ident := $"bad_double_free".
Definition _bad_freed_items : ident := $"bad_freed_items".
Definition _bad_leak : ident := $"bad_leak".
Definition _bad_lost : ident := $"bad_lost".
Definition _bad_stale : ident := $"bad_stale".
Definition _bad_stale_field : ident := $"bad_stale_field".
Definition _bad_stale_in_loop : ident := $"bad_stale_in_loop".
Definition _bad_untracked : ident := $"bad_untracked".
Definition _cap : ident := $"cap".
Definition _first : ident := $"first".
Definition _free : ident := $"free".
Definition _i : ident := $"i".
Definition _items : ident := $"items".
Definition _len : ident := $"len".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _n : ident := $"n".
Definition _ok_after_free : ident := $"ok_after_free".
Definition _ok_loop : ident := $"ok_loop".
Definition _ok_moved : ident := $"ok_moved".
Definition _ok_null : ident := $"ok_null".
Definition _ok_untracked : ident := $"ok_untracked".
Definition _ok_use : ident := $"ok_use".
Definition _p : ident := $"p".
Definition _r : ident := $"r".
Definition _v : ident := $"v".
Definition _vec_alloc : ident := $"vec_alloc".
Definition _vec_at : ident := $"vec_at".
Definition _vec_free : ident := $"vec_free".
Definition _vec_init : ident := $"vec_init".
Definition _vec_push : ident := $"vec_push".
Definition _w : ident := $"w".
Definition _x : ident := $"x".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.

Definition f_vec_init := {|
  fn_return := tvoid;
  fn_callconv := {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|};
  fn_params := ((__res, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := ((_v, (Tstruct __214 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _v (Tstruct __214 noattr)) _items (tptr tint))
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

Definition f_vec_alloc := {|
  fn_return := tvoid;
  fn_callconv := {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|};
  fn_params := ((__res, (tptr (Tstruct __214 noattr))) :: (_n, tulong) ::
                nil);
  fn_vars := ((_v, (Tstruct __214 noattr)) :: nil);
  fn_temps := ((_t'2, tulong) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Ebinop Omul (Etempvar _n tulong) (Esizeof tint tulong) tulong) ::
       nil))
    (Sassign (Efield (Evar _v (Tstruct __214 noattr)) _items (tptr tint))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sassign (Efield (Evar _v (Tstruct __214 noattr)) _len tulong)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Ssequence
        (Sifthenelse (Efield (Evar _v (Tstruct __214 noattr)) _items
                       (tptr tint))
          (Sset _t'2 (Ecast (Etempvar _n tulong) tulong))
          (Sset _t'2 (Ecast (Econst_int (Int.repr 0) tint) tulong)))
        (Sassign (Efield (Evar _v (Tstruct __214 noattr)) _cap tulong)
          (Etempvar _t'2 tulong)))
      (Ssequence
        (Sassign
          (Ederef (Etempvar __res (tptr (Tstruct __214 noattr)))
            (Tstruct __214 noattr)) (Evar _v (Tstruct __214 noattr)))
        (Sreturn None)))))
|}.

Definition f_vec_push := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: (_x, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_i, tulong) :: (_cap, tulong) :: (_items, (tptr tint)) ::
               (_t'3, tulong) :: (_t'2, (tptr tvoid)) :: (_t'1, tulong) ::
               nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Eunop Onotbool (Etempvar _v (tptr (Tstruct __214 noattr)))
                 tint)
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))
    Sskip)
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
          (Ssequence
            (Scall (Some _t'2)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default))
              ((Ebinop Omul (Etempvar _cap tulong) (Esizeof tint tulong)
                 tulong) :: nil))
            (Sset _items (Etempvar _t'2 (tptr tvoid))))
          (Ssequence
            (Sifthenelse (Eunop Onotbool (Etempvar _items (tptr tint)) tint)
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
                                       (Etempvar _v (tptr (Tstruct __214 noattr)))
                                       (Tstruct __214 noattr)) _len tulong)
                                   tint)
                      Sskip
                      Sbreak)
                    (Sassign
                      (Ederef
                        (Ebinop Oadd (Etempvar _items (tptr tint))
                          (Etempvar _i tulong) (tptr tint)) tint)
                      (Ederef
                        (Ebinop Oadd
                          (Efield
                            (Ederef
                              (Etempvar _v (tptr (Tstruct __214 noattr)))
                              (Tstruct __214 noattr)) _items (tptr tint))
                          (Etempvar _i tulong) (tptr tint)) tint)))
                  (Sset _i
                    (Ebinop Oadd (Etempvar _i tulong)
                      (Econst_int (Int.repr 1) tint) tulong))))
              (Ssequence
                (Scall None
                  (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                cc_default))
                  ((Efield
                     (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                       (Tstruct __214 noattr)) _items (tptr tint)) :: nil))
                (Ssequence
                  (Sassign
                    (Efield
                      (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                        (Tstruct __214 noattr)) _items (tptr tint))
                    (Etempvar _items (tptr tint)))
                  (Sassign
                    (Efield
                      (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                        (Tstruct __214 noattr)) _cap tulong)
                    (Etempvar _cap tulong))))))))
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
            (Ebinop Oadd (Etempvar _t'3 tulong)
              (Econst_int (Int.repr 1) tint) tulong)))
        (Sassign
          (Ederef
            (Ebinop Oadd
              (Efield
                (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                  (Tstruct __214 noattr)) _items (tptr tint))
              (Etempvar _t'3 tulong) (tptr tint)) tint) (Etempvar _x tint)))
      (Sreturn (Some (Econst_int (Int.repr 1) tint))))))
|}.

Definition f_vec_at := {|
  fn_return := (tptr tint);
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: (_i, tulong) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sreturn (Some (Ebinop Oadd
                 (Efield
                   (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                     (Tstruct __214 noattr)) _items (tptr tint))
                 (Etempvar _i tulong) (tptr tint))))
|}.

Definition f_vec_free := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, tulong) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Eunop Onotbool (Etempvar _v (tptr (Tstruct __214 noattr)))
                 tint)
    (Sreturn None)
    Sskip)
  (Ssequence
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield
         (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
           (Tstruct __214 noattr)) _items (tptr tint)) :: nil))
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
            (Tstruct __214 noattr)) _items (tptr tint))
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
              (Tstruct __214 noattr)) _len tulong) (Etempvar _t'1 tulong))))))
|}.

Definition f_first := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_x, (tptr tint)) :: (_n, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Etempvar _n tulong)
    (Sset _t'1 (Ecast (Ederef (Etempvar _x (tptr tint)) tint) tint))
    (Sset _t'1 (Ecast (Econst_int (Int.repr 0) tint) tint)))
  (Sreturn (Some (Etempvar _t'1 tint))))
|}.

Definition f_ok_use := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __214 noattr)) ::
              (__res, (Tstruct __214 noattr)) :: nil);
  fn_temps := ((_r, tint) :: (_t'2, (tptr tint)) :: (_t'1, (tptr tint)) ::
               nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _vec_alloc (Tfunction
                         ((tptr (Tstruct __214 noattr)) :: tulong :: nil)
                         tvoid
                         {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: (Econst_int (Int.repr 4) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __214 noattr))
      (Evar __res (Tstruct __214 noattr))))
  (Ssequence
    (Scall None
      (Evar _vec_push (Tfunction
                        ((tptr (Tstruct __214 noattr)) :: tint :: nil) tint
                        cc_default))
      ((Eaddrof (Evar _v (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: (Econst_int (Int.repr 1) tint) ::
       nil))
    (Ssequence
      (Ssequence
        (Scall (Some _t'1)
          (Evar _vec_at (Tfunction
                          ((tptr (Tstruct __214 noattr)) :: tulong :: nil)
                          (tptr tint) cc_default))
          ((Eaddrof (Evar _v (Tstruct __214 noattr))
             (tptr (Tstruct __214 noattr))) ::
           (Econst_int (Int.repr 0) tint) :: nil))
        (Sset _r (Ederef (Etempvar _t'1 (tptr tint)) tint)))
      (Ssequence
        (Scall None
          (Evar _vec_push (Tfunction
                            ((tptr (Tstruct __214 noattr)) :: tint :: nil)
                            tint cc_default))
          ((Eaddrof (Evar _v (Tstruct __214 noattr))
             (tptr (Tstruct __214 noattr))) ::
           (Ebinop Oadd (Etempvar _r tint) (Econst_int (Int.repr 1) tint)
             tint) :: nil))
        (Ssequence
          (Ssequence
            (Scall (Some _t'2)
              (Evar _vec_at (Tfunction
                              ((tptr (Tstruct __214 noattr)) :: tulong ::
                               nil) (tptr tint) cc_default))
              ((Eaddrof (Evar _v (Tstruct __214 noattr))
                 (tptr (Tstruct __214 noattr))) ::
               (Econst_int (Int.repr 1) tint) :: nil))
            (Sset _r (Ederef (Etempvar _t'2 (tptr tint)) tint)))
          (Ssequence
            (Scall None
              (Evar _vec_free (Tfunction
                                ((tptr (Tstruct __214 noattr)) :: nil) tvoid
                                cc_default))
              ((Eaddrof (Evar _v (Tstruct __214 noattr))
                 (tptr (Tstruct __214 noattr))) :: nil))
            (Sreturn (Some (Etempvar _r tint)))))))))
|}.

Definition f_ok_loop := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __214 noattr)) ::
              (__res, (Tstruct __214 noattr)) :: nil);
  fn_temps := ((_i, tint) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _vec_init (Tfunction ((tptr (Tstruct __214 noattr)) :: nil) tvoid
                        {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: nil))
    (Sassign (Evar _v (Tstruct __214 noattr))
      (Evar __res (Tstruct __214 noattr))))
  (Ssequence
    (Ssequence
      (Sset _i (Econst_int (Int.repr 0) tint))
      (Sloop
        (Ssequence
          (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                         (Econst_int (Int.repr 100) tint) tint)
            Sskip
            Sbreak)
          (Ssequence
            (Scall (Some _t'1)
              (Evar _vec_push (Tfunction
                                ((tptr (Tstruct __214 noattr)) :: tint ::
                                 nil) tint cc_default))
              ((Eaddrof (Evar _v (Tstruct __214 noattr))
                 (tptr (Tstruct __214 noattr))) :: (Etempvar _i tint) :: nil))
            (Sifthenelse (Eunop Onotbool (Etempvar _t'1 tint) tint)
              Sbreak
              Sskip)))
        (Sset _i
          (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
            tint))))
    (Ssequence
      (Scall None
        (Evar _vec_free (Tfunction ((tptr (Tstruct __214 noattr)) :: nil)
                          tvoid cc_default))
        ((Eaddrof (Evar _v (Tstruct __214 noattr))
           (tptr (Tstruct __214 noattr))) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_ok_after_free := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __214 noattr)) ::
              (__res, (Tstruct __214 noattr)) ::
              (__res__1, (Tstruct __214 noattr)) :: nil);
  fn_temps := ((_n, tulong) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _vec_alloc (Tfunction
                         ((tptr (Tstruct __214 noattr)) :: tulong :: nil)
                         tvoid
                         {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res__1 (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: (Econst_int (Int.repr 4) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __214 noattr))
      (Evar __res__1 (Tstruct __214 noattr))))
  (Ssequence
    (Scall None
      (Evar _vec_free (Tfunction ((tptr (Tstruct __214 noattr)) :: nil) tvoid
                        cc_default))
      ((Eaddrof (Evar _v (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: nil))
    (Ssequence
      (Sset _n (Efield (Evar _v (Tstruct __214 noattr)) _len tulong))
      (Ssequence
        (Scall None
          (Evar _vec_free (Tfunction ((tptr (Tstruct __214 noattr)) :: nil)
                            tvoid cc_default))
          ((Eaddrof (Evar _v (Tstruct __214 noattr))
             (tptr (Tstruct __214 noattr))) :: nil))
        (Ssequence
          (Ssequence
            (Scall None
              (Evar _vec_alloc (Tfunction
                                 ((tptr (Tstruct __214 noattr)) :: tulong ::
                                  nil) tvoid
                                 {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
              ((Eaddrof (Evar __res (Tstruct __214 noattr))
                 (tptr (Tstruct __214 noattr))) ::
               (Econst_int (Int.repr 3) tint) :: nil))
            (Sassign (Evar _v (Tstruct __214 noattr))
              (Evar __res (Tstruct __214 noattr))))
          (Ssequence
            (Scall None
              (Evar _vec_push (Tfunction
                                ((tptr (Tstruct __214 noattr)) :: tint ::
                                 nil) tint cc_default))
              ((Eaddrof (Evar _v (Tstruct __214 noattr))
                 (tptr (Tstruct __214 noattr))) ::
               (Econst_int (Int.repr 1) tint) :: nil))
            (Ssequence
              (Scall None
                (Evar _vec_free (Tfunction
                                  ((tptr (Tstruct __214 noattr)) :: nil)
                                  tvoid cc_default))
                ((Eaddrof (Evar _v (Tstruct __214 noattr))
                   (tptr (Tstruct __214 noattr))) :: nil))
              (Sreturn (Some (Ebinop Oeq (Etempvar _n tulong)
                               (Econst_int (Int.repr 0) tint) tint))))))))))
|}.

Definition f_ok_null := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _vec_free (Tfunction ((tptr (Tstruct __214 noattr)) :: nil) tvoid
                      cc_default))
    ((Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) :: nil))
  (Ssequence
    (Scall (Some _t'1)
      (Evar _vec_push (Tfunction
                        ((tptr (Tstruct __214 noattr)) :: tint :: nil) tint
                        cc_default))
      ((Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) ::
       (Econst_int (Int.repr 1) tint) :: nil))
    (Sreturn (Some (Etempvar _t'1 tint)))))
|}.

Definition f_ok_moved := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __214 noattr)) :: (_w, (Tstruct __214 noattr)) ::
              (__res, (Tstruct __214 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _vec_alloc (Tfunction
                         ((tptr (Tstruct __214 noattr)) :: tulong :: nil)
                         tvoid
                         {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: (Econst_int (Int.repr 4) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __214 noattr))
      (Evar __res (Tstruct __214 noattr))))
  (Ssequence
    (Sassign (Evar _w (Tstruct __214 noattr))
      (Evar _v (Tstruct __214 noattr)))
    (Ssequence
      (Scall None
        (Evar _vec_push (Tfunction
                          ((tptr (Tstruct __214 noattr)) :: tint :: nil) tint
                          cc_default))
        ((Eaddrof (Evar _w (Tstruct __214 noattr))
           (tptr (Tstruct __214 noattr))) ::
         (Econst_int (Int.repr 1) tint) :: nil))
      (Ssequence
        (Scall None
          (Evar _vec_free (Tfunction ((tptr (Tstruct __214 noattr)) :: nil)
                            tvoid cc_default))
          ((Eaddrof (Evar _w (Tstruct __214 noattr))
             (tptr (Tstruct __214 noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_bad_stale := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __214 noattr)) ::
              (__res, (Tstruct __214 noattr)) :: nil);
  fn_temps := ((_p, (tptr tint)) :: (_r, tint) :: (_t'1, (tptr tint)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _vec_alloc (Tfunction
                         ((tptr (Tstruct __214 noattr)) :: tulong :: nil)
                         tvoid
                         {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: (Econst_int (Int.repr 4) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __214 noattr))
      (Evar __res (Tstruct __214 noattr))))
  (Ssequence
    (Scall None
      (Evar _vec_push (Tfunction
                        ((tptr (Tstruct __214 noattr)) :: tint :: nil) tint
                        cc_default))
      ((Eaddrof (Evar _v (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: (Econst_int (Int.repr 1) tint) ::
       nil))
    (Ssequence
      (Ssequence
        (Scall (Some _t'1)
          (Evar _vec_at (Tfunction
                          ((tptr (Tstruct __214 noattr)) :: tulong :: nil)
                          (tptr tint) cc_default))
          ((Eaddrof (Evar _v (Tstruct __214 noattr))
             (tptr (Tstruct __214 noattr))) ::
           (Econst_int (Int.repr 0) tint) :: nil))
        (Sset _p (Etempvar _t'1 (tptr tint))))
      (Ssequence
        (Scall None
          (Evar _vec_push (Tfunction
                            ((tptr (Tstruct __214 noattr)) :: tint :: nil)
                            tint cc_default))
          ((Eaddrof (Evar _v (Tstruct __214 noattr))
             (tptr (Tstruct __214 noattr))) ::
           (Econst_int (Int.repr 2) tint) :: nil))
        (Ssequence
          (Sset _r (Ederef (Etempvar _p (tptr tint)) tint))
          (Ssequence
            (Scall None
              (Evar _vec_free (Tfunction
                                ((tptr (Tstruct __214 noattr)) :: nil) tvoid
                                cc_default))
              ((Eaddrof (Evar _v (Tstruct __214 noattr))
                 (tptr (Tstruct __214 noattr))) :: nil))
            (Sreturn (Some (Etempvar _r tint)))))))))
|}.

Definition f_bad_stale_in_loop := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __214 noattr)) ::
              (__res, (Tstruct __214 noattr)) :: nil);
  fn_temps := ((_i, tint) :: (_p, (tptr tint)) :: (_t'1, (tptr tint)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _vec_alloc (Tfunction
                         ((tptr (Tstruct __214 noattr)) :: tulong :: nil)
                         tvoid
                         {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: (Econst_int (Int.repr 4) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __214 noattr))
      (Evar __res (Tstruct __214 noattr))))
  (Ssequence
    (Scall None
      (Evar _vec_push (Tfunction
                        ((tptr (Tstruct __214 noattr)) :: tint :: nil) tint
                        cc_default))
      ((Eaddrof (Evar _v (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: (Econst_int (Int.repr 1) tint) ::
       nil))
    (Ssequence
      (Ssequence
        (Scall (Some _t'1)
          (Evar _vec_at (Tfunction
                          ((tptr (Tstruct __214 noattr)) :: tulong :: nil)
                          (tptr tint) cc_default))
          ((Eaddrof (Evar _v (Tstruct __214 noattr))
             (tptr (Tstruct __214 noattr))) ::
           (Econst_int (Int.repr 0) tint) :: nil))
        (Sset _p (Etempvar _t'1 (tptr tint))))
      (Ssequence
        (Ssequence
          (Sset _i (Econst_int (Int.repr 0) tint))
          (Sloop
            (Ssequence
              (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                             (Econst_int (Int.repr 9) tint) tint)
                Sskip
                Sbreak)
              (Scall None
                (Evar _vec_push (Tfunction
                                  ((tptr (Tstruct __214 noattr)) :: tint ::
                                   nil) tint cc_default))
                ((Eaddrof (Evar _v (Tstruct __214 noattr))
                   (tptr (Tstruct __214 noattr))) ::
                 (Ederef (Etempvar _p (tptr tint)) tint) :: nil)))
            (Sset _i
              (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
                tint))))
        (Ssequence
          (Scall None
            (Evar _vec_free (Tfunction ((tptr (Tstruct __214 noattr)) :: nil)
                              tvoid cc_default))
            ((Eaddrof (Evar _v (Tstruct __214 noattr))
               (tptr (Tstruct __214 noattr))) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_bad_stale_field := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __214 noattr)) ::
              (__res, (Tstruct __214 noattr)) :: nil);
  fn_temps := ((_p, (tptr tint)) :: (_r, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _vec_alloc (Tfunction
                         ((tptr (Tstruct __214 noattr)) :: tulong :: nil)
                         tvoid
                         {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: (Econst_int (Int.repr 4) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __214 noattr))
      (Evar __res (Tstruct __214 noattr))))
  (Ssequence
    (Scall None
      (Evar _vec_push (Tfunction
                        ((tptr (Tstruct __214 noattr)) :: tint :: nil) tint
                        cc_default))
      ((Eaddrof (Evar _v (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: (Econst_int (Int.repr 1) tint) ::
       nil))
    (Ssequence
      (Sset _p (Efield (Evar _v (Tstruct __214 noattr)) _items (tptr tint)))
      (Ssequence
        (Scall None
          (Evar _vec_push (Tfunction
                            ((tptr (Tstruct __214 noattr)) :: tint :: nil)
                            tint cc_default))
          ((Eaddrof (Evar _v (Tstruct __214 noattr))
             (tptr (Tstruct __214 noattr))) ::
           (Econst_int (Int.repr 2) tint) :: nil))
        (Ssequence
          (Sset _r (Ederef (Etempvar _p (tptr tint)) tint))
          (Ssequence
            (Scall None
              (Evar _vec_free (Tfunction
                                ((tptr (Tstruct __214 noattr)) :: nil) tvoid
                                cc_default))
              ((Eaddrof (Evar _v (Tstruct __214 noattr))
                 (tptr (Tstruct __214 noattr))) :: nil))
            (Sreturn (Some (Etempvar _r tint)))))))))
|}.

Definition f_bad_after_free := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __214 noattr)) ::
              (__res, (Tstruct __214 noattr)) :: nil);
  fn_temps := ((_p, (tptr tint)) :: (_t'1, (tptr tint)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _vec_alloc (Tfunction
                         ((tptr (Tstruct __214 noattr)) :: tulong :: nil)
                         tvoid
                         {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: (Econst_int (Int.repr 4) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __214 noattr))
      (Evar __res (Tstruct __214 noattr))))
  (Ssequence
    (Scall None
      (Evar _vec_push (Tfunction
                        ((tptr (Tstruct __214 noattr)) :: tint :: nil) tint
                        cc_default))
      ((Eaddrof (Evar _v (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: (Econst_int (Int.repr 1) tint) ::
       nil))
    (Ssequence
      (Ssequence
        (Scall (Some _t'1)
          (Evar _vec_at (Tfunction
                          ((tptr (Tstruct __214 noattr)) :: tulong :: nil)
                          (tptr tint) cc_default))
          ((Eaddrof (Evar _v (Tstruct __214 noattr))
             (tptr (Tstruct __214 noattr))) ::
           (Econst_int (Int.repr 0) tint) :: nil))
        (Sset _p (Etempvar _t'1 (tptr tint))))
      (Ssequence
        (Scall None
          (Evar _vec_free (Tfunction ((tptr (Tstruct __214 noattr)) :: nil)
                            tvoid cc_default))
          ((Eaddrof (Evar _v (Tstruct __214 noattr))
             (tptr (Tstruct __214 noattr))) :: nil))
        (Sreturn (Some (Ederef (Etempvar _p (tptr tint)) tint)))))))
|}.

Definition f_bad_untracked := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __214 noattr)) ::
              (__res, (Tstruct __214 noattr)) :: nil);
  fn_temps := ((_r, tint) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _vec_alloc (Tfunction
                         ((tptr (Tstruct __214 noattr)) :: tulong :: nil)
                         tvoid
                         {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: (Econst_int (Int.repr 4) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __214 noattr))
      (Evar __res (Tstruct __214 noattr))))
  (Ssequence
    (Scall None
      (Evar _vec_push (Tfunction
                        ((tptr (Tstruct __214 noattr)) :: tint :: nil) tint
                        cc_default))
      ((Eaddrof (Evar _v (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: (Econst_int (Int.repr 1) tint) ::
       nil))
    (Ssequence
      (Ssequence
        (Scall (Some _t'1)
          (Evar _first (Tfunction ((tptr tint) :: tulong :: nil) tint
                         cc_default))
          ((Efield (Evar _v (Tstruct __214 noattr)) _items (tptr tint)) ::
           (Efield (Evar _v (Tstruct __214 noattr)) _len tulong) :: nil))
        (Sset _r (Etempvar _t'1 tint)))
      (Ssequence
        (Scall None
          (Evar _vec_free (Tfunction ((tptr (Tstruct __214 noattr)) :: nil)
                            tvoid cc_default))
          ((Eaddrof (Evar _v (Tstruct __214 noattr))
             (tptr (Tstruct __214 noattr))) :: nil))
        (Sreturn (Some (Etempvar _r tint)))))))
|}.

Definition f_ok_untracked := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __214 noattr)) ::
              (__res, (Tstruct __214 noattr)) :: nil);
  fn_temps := ((_r, tint) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _vec_alloc (Tfunction
                         ((tptr (Tstruct __214 noattr)) :: tulong :: nil)
                         tvoid
                         {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: (Econst_int (Int.repr 4) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __214 noattr))
      (Evar __res (Tstruct __214 noattr))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _first (Tfunction ((tptr tint) :: tulong :: nil) tint
                       cc_default))
        ((Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) ::
         (Efield (Evar _v (Tstruct __214 noattr)) _len tulong) :: nil))
      (Sset _r (Etempvar _t'1 tint)))
    (Ssequence
      (Scall None
        (Evar _vec_free (Tfunction ((tptr (Tstruct __214 noattr)) :: nil)
                          tvoid cc_default))
        ((Eaddrof (Evar _v (Tstruct __214 noattr))
           (tptr (Tstruct __214 noattr))) :: nil))
      (Sreturn (Some (Etempvar _r tint))))))
|}.

Definition f_bad_copy := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __214 noattr)) :: (_w, (Tstruct __214 noattr)) ::
              (__res, (Tstruct __214 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _vec_alloc (Tfunction
                         ((tptr (Tstruct __214 noattr)) :: tulong :: nil)
                         tvoid
                         {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: (Econst_int (Int.repr 4) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __214 noattr))
      (Evar __res (Tstruct __214 noattr))))
  (Ssequence
    (Sassign (Evar _w (Tstruct __214 noattr))
      (Evar _v (Tstruct __214 noattr)))
    (Ssequence
      (Scall None
        (Evar _vec_push (Tfunction
                          ((tptr (Tstruct __214 noattr)) :: tint :: nil) tint
                          cc_default))
        ((Eaddrof (Evar _v (Tstruct __214 noattr))
           (tptr (Tstruct __214 noattr))) ::
         (Econst_int (Int.repr 1) tint) :: nil))
      (Ssequence
        (Scall None
          (Evar _vec_push (Tfunction
                            ((tptr (Tstruct __214 noattr)) :: tint :: nil)
                            tint cc_default))
          ((Eaddrof (Evar _w (Tstruct __214 noattr))
             (tptr (Tstruct __214 noattr))) ::
           (Econst_int (Int.repr 1) tint) :: nil))
        (Ssequence
          (Scall None
            (Evar _vec_free (Tfunction ((tptr (Tstruct __214 noattr)) :: nil)
                              tvoid cc_default))
            ((Eaddrof (Evar _v (Tstruct __214 noattr))
               (tptr (Tstruct __214 noattr))) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_bad_double_free := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __214 noattr)) :: (_w, (Tstruct __214 noattr)) ::
              (__res, (Tstruct __214 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _vec_alloc (Tfunction
                         ((tptr (Tstruct __214 noattr)) :: tulong :: nil)
                         tvoid
                         {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: (Econst_int (Int.repr 4) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __214 noattr))
      (Evar __res (Tstruct __214 noattr))))
  (Ssequence
    (Sassign (Evar _w (Tstruct __214 noattr))
      (Evar _v (Tstruct __214 noattr)))
    (Ssequence
      (Scall None
        (Evar _vec_free (Tfunction ((tptr (Tstruct __214 noattr)) :: nil)
                          tvoid cc_default))
        ((Eaddrof (Evar _v (Tstruct __214 noattr))
           (tptr (Tstruct __214 noattr))) :: nil))
      (Ssequence
        (Scall None
          (Evar _vec_free (Tfunction ((tptr (Tstruct __214 noattr)) :: nil)
                            tvoid cc_default))
          ((Eaddrof (Evar _w (Tstruct __214 noattr))
             (tptr (Tstruct __214 noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_bad_freed_items := {|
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
      (Evar _vec_alloc (Tfunction
                         ((tptr (Tstruct __214 noattr)) :: tulong :: nil)
                         tvoid
                         {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: (Econst_int (Int.repr 4) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __214 noattr))
      (Evar __res (Tstruct __214 noattr))))
  (Ssequence
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield (Evar _v (Tstruct __214 noattr)) _items (tptr tint)) :: nil))
    (Ssequence
      (Scall None
        (Evar _vec_free (Tfunction ((tptr (Tstruct __214 noattr)) :: nil)
                          tvoid cc_default))
        ((Eaddrof (Evar _v (Tstruct __214 noattr))
           (tptr (Tstruct __214 noattr))) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_bad_leak := {|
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
      (Evar _vec_alloc (Tfunction
                         ((tptr (Tstruct __214 noattr)) :: tulong :: nil)
                         tvoid
                         {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: (Econst_int (Int.repr 4) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __214 noattr))
      (Evar __res (Tstruct __214 noattr))))
  (Ssequence
    (Scall None
      (Evar _vec_push (Tfunction
                        ((tptr (Tstruct __214 noattr)) :: tint :: nil) tint
                        cc_default))
      ((Eaddrof (Evar _v (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: (Econst_int (Int.repr 1) tint) ::
       nil))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_bad_lost := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __214 noattr)) ::
              (__res, (Tstruct __214 noattr)) ::
              (__res__1, (Tstruct __214 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _vec_alloc (Tfunction
                         ((tptr (Tstruct __214 noattr)) :: tulong :: nil)
                         tvoid
                         {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res__1 (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: (Econst_int (Int.repr 4) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __214 noattr))
      (Evar __res__1 (Tstruct __214 noattr))))
  (Ssequence
    (Ssequence
      (Scall None
        (Evar _vec_alloc (Tfunction
                           ((tptr (Tstruct __214 noattr)) :: tulong :: nil)
                           tvoid
                           {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
        ((Eaddrof (Evar __res (Tstruct __214 noattr))
           (tptr (Tstruct __214 noattr))) ::
         (Econst_int (Int.repr 8) tint) :: nil))
      (Sassign (Evar _v (Tstruct __214 noattr))
        (Evar __res (Tstruct __214 noattr))))
    (Ssequence
      (Scall None
        (Evar _vec_free (Tfunction ((tptr (Tstruct __214 noattr)) :: nil)
                          tvoid cc_default))
        ((Eaddrof (Evar _v (Tstruct __214 noattr))
           (tptr (Tstruct __214 noattr))) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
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
(Composite __214 Struct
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
 (_free, Gfun(External EF_free ((tptr tvoid) :: nil) tvoid cc_default)) ::
 (_vec_init, Gfun(Internal f_vec_init)) ::
 (_vec_alloc, Gfun(Internal f_vec_alloc)) ::
 (_vec_push, Gfun(Internal f_vec_push)) ::
 (_vec_at, Gfun(Internal f_vec_at)) ::
 (_vec_free, Gfun(Internal f_vec_free)) ::
 (_first, Gfun(Internal f_first)) :: (_ok_use, Gfun(Internal f_ok_use)) ::
 (_ok_loop, Gfun(Internal f_ok_loop)) ::
 (_ok_after_free, Gfun(Internal f_ok_after_free)) ::
 (_ok_null, Gfun(Internal f_ok_null)) ::
 (_ok_moved, Gfun(Internal f_ok_moved)) ::
 (_bad_stale, Gfun(Internal f_bad_stale)) ::
 (_bad_stale_in_loop, Gfun(Internal f_bad_stale_in_loop)) ::
 (_bad_stale_field, Gfun(Internal f_bad_stale_field)) ::
 (_bad_after_free, Gfun(Internal f_bad_after_free)) ::
 (_bad_untracked, Gfun(Internal f_bad_untracked)) ::
 (_ok_untracked, Gfun(Internal f_ok_untracked)) ::
 (_bad_copy, Gfun(Internal f_bad_copy)) ::
 (_bad_double_free, Gfun(Internal f_bad_double_free)) ::
 (_bad_freed_items, Gfun(Internal f_bad_freed_items)) ::
 (_bad_leak, Gfun(Internal f_bad_leak)) ::
 (_bad_lost, Gfun(Internal f_bad_lost)) :: (_main, Gfun(Internal f_main)) ::
 nil).

Definition public_idents : list ident :=
(_main :: _bad_lost :: _bad_leak :: _bad_freed_items :: _bad_double_free ::
 _bad_copy :: _ok_untracked :: _bad_untracked :: _bad_after_free ::
 _bad_stale_field :: _bad_stale_in_loop :: _bad_stale :: _ok_moved ::
 _ok_null :: _ok_after_free :: _ok_loop :: _ok_use :: _first :: _vec_free ::
 _vec_at :: _vec_push :: _vec_alloc :: _vec_init :: _free :: _malloc ::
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


