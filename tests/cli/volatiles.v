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
  Definition source_file := "volatiles.c".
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
Definition _a : ident := $"a".
Definition _b : ident := $"b".
Definition _bytes : ident := $"bytes".
Definition _data : ident := $"data".
Definition _first_bit : ident := $"first_bit".
Definition _free : ident := $"free".
Definition _free_shared : ident := $"free_shared".
Definition _free_when_stopped : ident := $"free_when_stopped".
Definition _i : ident := $"i".
Definition _keep : ident := $"keep".
Definition _level : ident := $"level".
Definition _loudest : ident := $"loudest".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _n : ident := $"n".
Definition _p : ident := $"p".
Definition _port : ident := $"port".
Definition _port__1 : ident := $"port__1".
Definition _q : ident := $"q".
Definition _read_after_free : ident := $"read_after_free".
Definition _ready : ident := $"ready".
Definition _send : ident := $"send".
Definition _share : ident := $"share".
Definition _shared : ident := $"shared".
Definition _status : ident := $"status".
Definition _stop : ident := $"stop".
Definition _twice : ident := $"twice".
Definition _use_keep : ident := $"use_keep".
Definition _wait_for_stop : ident := $"wait_for_stop".
Definition _wipe : ident := $"wipe".
Definition _wipe_after_free : ident := $"wipe_after_free".
Definition _wipe_then_free : ident := $"wipe_then_free".
Definition _x : ident := $"x".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.
Definition _t'4 : ident := 131%positive.

Definition v_stop := {|
  gvar_info := (tvolatile tint);
  gvar_init := (Init_space 4 :: nil);
  gvar_readonly := false;
  gvar_volatile := true
|}.

Definition v_ready := {|
  gvar_info := (tvolatile tbool);
  gvar_init := (Init_space 1 :: nil);
  gvar_readonly := false;
  gvar_volatile := true
|}.

Definition v_level := {|
  gvar_info := (tvolatile tdouble);
  gvar_init := (Init_space 8 :: nil);
  gvar_readonly := false;
  gvar_volatile := true
|}.

Definition v_shared := {|
  gvar_info := (tvolatile (tptr tint));
  gvar_init := (Init_space 8 :: nil);
  gvar_readonly := false;
  gvar_volatile := true
|}.

Definition f_wait_for_stop := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tint)) :: (_t'4, (tvolatile tbool)) ::
               (_t'3, tint) :: (_t'2, (tvolatile tint)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Esizeof tint tulong) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr tint))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
        (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Sloop
          (Ssequence
            (Ssequence
              (Ssequence
                (Sbuiltin (Some _t'2) (EF_vload Mint32)
                  ((tptr (tvolatile tint)) :: nil)
                  ((Eaddrof (Evar _stop (tvolatile tint))
                     (tptr (tvolatile tint))) :: nil))
                (Sifthenelse (Eunop Onotbool (Etempvar _t'2 (tvolatile tint))
                               tint)
                  (Ssequence
                    (Sbuiltin (Some _t'4) (EF_vload Mbool)
                      ((tptr (tvolatile tbool)) :: nil)
                      ((Eaddrof (Evar _ready (tvolatile tbool))
                         (tptr (tvolatile tbool))) :: nil))
                    (Sset _t'3
                      (Ecast
                        (Eunop Onotbool (Etempvar _t'4 (tvolatile tbool))
                          tint) tbool)))
                  (Sset _t'3 (Econst_int (Int.repr 0) tint))))
              (Sifthenelse (Etempvar _t'3 tint) Sskip Sbreak))
            (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
              (Ebinop Oadd (Ederef (Etempvar _p (tptr tint)) tint)
                (Econst_int (Int.repr 1) tint) tint)))
          Sskip)
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _p (tptr tint)) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_send := {|
  fn_return := tuint;
  fn_callconv := cc_default;
  fn_params := ((_port__1, (tptr (Tstruct _port noattr))) ::
                (_data, (tptr tuchar)) :: (_n, tuint) :: nil);
  fn_vars := nil;
  fn_temps := ((_i, tuint) :: (_t'2, (tvolatile tuint)) ::
               (_t'1, (tvolatile tuint)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Sset _i (Econst_int (Int.repr 0) tint))
    (Sloop
      (Ssequence
        (Sifthenelse (Ebinop Olt (Etempvar _i tuint) (Etempvar _n tuint)
                       tint)
          Sskip
          Sbreak)
        (Ssequence
          (Sloop
            (Ssequence
              (Sbuiltin (Some _t'1) (EF_vload Mint32)
                ((tptr (tvolatile tuint)) :: nil)
                ((Eaddrof
                   (Efield
                     (Ederef
                       (Etempvar _port__1 (tptr (Tstruct _port noattr)))
                       (Tstruct _port noattr)) _status (tvolatile tuint))
                   (tptr (tvolatile tuint))) :: nil))
              (Sifthenelse (Ebinop Oeq
                             (Ebinop Oand (Etempvar _t'1 (tvolatile tuint))
                               (Econst_int (Int.repr 1) tuint) tuint)
                             (Econst_int (Int.repr 0) tint) tint)
                Sskip
                Sbreak))
            Sskip)
          (Sbuiltin None (EF_vstore Mint8unsigned)
            ((tptr (tvolatile tuchar)) :: (tvolatile tuchar) :: nil)
            ((Eaddrof
               (Efield
                 (Ederef (Etempvar _port__1 (tptr (Tstruct _port noattr)))
                   (Tstruct _port noattr)) _data (tvolatile tuchar))
               (tptr (tvolatile tuchar))) ::
             (Ederef
               (Ebinop Oadd (Etempvar _data (tptr tuchar))
                 (Etempvar _i tuint) (tptr tuchar)) tuchar) :: nil))))
      (Sset _i
        (Ebinop Oadd (Etempvar _i tuint) (Econst_int (Int.repr 1) tint)
          tuint))))
  (Ssequence
    (Sbuiltin (Some _t'2) (EF_vload Mint32) ((tptr (tvolatile tuint)) :: nil)
      ((Eaddrof
         (Efield
           (Ederef (Etempvar _port__1 (tptr (Tstruct _port noattr)))
             (Tstruct _port noattr)) _status (tvolatile tuint))
         (tptr (tvolatile tuint))) :: nil))
    (Sreturn (Some (Etempvar _t'2 (tvolatile tuint))))))
|}.

Definition f_wipe := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_data, (tptr tvoid)) :: (_n, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr (tvolatile tuchar))) ::
               (_t'2, (tptr (tvolatile tuchar))) :: (_t'1, tulong) :: nil);
  fn_body :=
(Ssequence
  (Sset _p (Etempvar _data (tptr tvoid)))
  (Sloop
    (Ssequence
      (Ssequence
        (Ssequence
          (Sset _t'1 (Etempvar _n tulong))
          (Sset _n
            (Ebinop Osub (Etempvar _t'1 tulong)
              (Econst_int (Int.repr 1) tint) tulong)))
        (Sifthenelse (Etempvar _t'1 tulong) Sskip Sbreak))
      (Ssequence
        (Ssequence
          (Sset _t'2 (Etempvar _p (tptr (tvolatile tuchar))))
          (Sset _p
            (Ebinop Oadd (Etempvar _t'2 (tptr (tvolatile tuchar)))
              (Econst_int (Int.repr 1) tint) (tptr (tvolatile tuchar)))))
        (Sbuiltin None (EF_vstore Mint8unsigned)
          ((tptr (tvolatile tuchar)) :: (tvolatile tuchar) :: nil)
          ((Eaddrof
             (Ederef (Etempvar _t'2 (tptr (tvolatile tuchar)))
               (tvolatile tuchar)) (tptr (tvolatile tuchar))) ::
           (Econst_int (Int.repr 0) tint) :: nil))))
    Sskip))
|}.

Definition f_wipe_then_free := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tint)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 16) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr tint))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _wipe (Tfunction ((tptr tvoid) :: tulong :: nil) tvoid
                      cc_default))
        ((Etempvar _p (tptr tint)) :: (Econst_int (Int.repr 16) tint) :: nil))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tint)) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_loudest := {|
  fn_return := tdouble;
  fn_callconv := cc_default;
  fn_params := ((_x, tdouble) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'2, tdouble) :: (_t'1, (tvolatile tdouble)) :: nil);
  fn_body :=
(Ssequence
  (Sbuiltin None (EF_vstore Mfloat64)
    ((tptr (tvolatile tdouble)) :: (tvolatile tdouble) :: nil)
    ((Eaddrof (Evar _level (tvolatile tdouble)) (tptr (tvolatile tdouble))) ::
     (Etempvar _x tdouble) :: nil))
  (Ssequence
    (Ssequence
      (Sbuiltin (Some _t'1) (EF_vload Mfloat64)
        ((tptr (tvolatile tdouble)) :: nil)
        ((Eaddrof (Evar _level (tvolatile tdouble))
           (tptr (tvolatile tdouble))) :: nil))
      (Scall (Some _t'2)
        (Evar ___builtin_fmax (Tfunction (tdouble :: tdouble :: nil) tdouble
                                cc_default))
        ((Eunop Oabsfloat (Etempvar _x tdouble) tdouble) ::
         (Etempvar _t'1 (tvolatile tdouble)) :: nil)))
    (Sreturn (Some (Etempvar _t'2 tdouble)))))
|}.

Definition f_first_bit := {|
  fn_return := tuint;
  fn_callconv := cc_default;
  fn_params := ((_x, tuint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'2, tint) :: (_t'1, tuint) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Etempvar _x tuint)
    (Ssequence
      (Scall (Some _t'2)
        (Evar ___builtin_ctz (Tfunction (tuint :: nil) tint cc_default))
        ((Etempvar _x tuint) :: nil))
      (Sset _t'1 (Ecast (Ecast (Etempvar _t'2 tint) tuint) tuint)))
    (Sset _t'1 (Ecast (Econst_int (Int.repr 32) tuint) tuint)))
  (Sreturn (Some (Etempvar _t'1 tuint))))
|}.

Definition f_wipe_after_free := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tint)) :: (_q, (tptr (tvolatile tint))) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 16) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr tint))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sset _q (Etempvar _p (tptr tint)))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tint)) :: nil))
        (Ssequence
          (Sbuiltin None (EF_vstore Mint32)
            ((tptr (tvolatile tint)) :: (tvolatile tint) :: nil)
            ((Eaddrof
               (Ederef (Etempvar _q (tptr (tvolatile tint)))
                 (tvolatile tint)) (tptr (tvolatile tint))) ::
             (Econst_int (Int.repr 0) tint) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_read_after_free := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr (tvolatile tint))) :: (_t'2, (tvolatile tint)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Esizeof (tvolatile tint) tulong) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr (tvolatile tint)))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sbuiltin None (EF_vstore Mint32)
        ((tptr (tvolatile tint)) :: (tvolatile tint) :: nil)
        ((Eaddrof
           (Ederef (Etempvar _p (tptr (tvolatile tint))) (tvolatile tint))
           (tptr (tvolatile tint))) :: (Econst_int (Int.repr 0) tint) :: nil))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Ecast (Etempvar _p (tptr (tvolatile tint))) (tptr tvoid)) :: nil))
        (Ssequence
          (Sbuiltin (Some _t'2) (EF_vload Mint32)
            ((tptr (tvolatile tint)) :: nil)
            ((Eaddrof
               (Ederef (Etempvar _p (tptr (tvolatile tint)))
                 (tvolatile tint)) (tptr (tvolatile tint))) :: nil))
          (Sreturn (Some (Etempvar _t'2 (tvolatile tint)))))))))
|}.

Definition f_free_when_stopped := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tint)) :: (_t'2, (tvolatile tint)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Esizeof tint tulong) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr tint))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Sbuiltin (Some _t'2) (EF_vload Mint32)
          ((tptr (tvolatile tint)) :: nil)
          ((Eaddrof (Evar _stop (tvolatile tint)) (tptr (tvolatile tint))) ::
           nil))
        (Sifthenelse (Etempvar _t'2 (tvolatile tint))
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _p (tptr tint)) :: nil))
          Sskip))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tint)) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_share := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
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
    (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr tint))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sbuiltin None (EF_vstore Mint64)
        ((tptr (tvolatile (tptr tint))) :: (tvolatile (tptr tint)) :: nil)
        ((Eaddrof (Evar _shared (tvolatile (tptr tint)))
           (tptr (tvolatile (tptr tint)))) :: (Etempvar _p (tptr tint)) ::
         nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_free_shared := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tint)) :: (_t'1, (tvolatile (tptr tint))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Sbuiltin (Some _t'1) (EF_vload Mint64)
      ((tptr (tvolatile (tptr tint))) :: nil)
      ((Eaddrof (Evar _shared (tvolatile (tptr tint)))
         (tptr (tvolatile (tptr tint)))) :: nil))
    (Sset _p (Etempvar _t'1 (tvolatile (tptr tint)))))
  (Ssequence
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tint)) :: nil))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_keep := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr tint)) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sbuiltin None (EF_vstore Mint64)
  ((tptr (tvolatile (tptr tint))) :: (tvolatile (tptr tint)) :: nil)
  ((Eaddrof (Evar _shared (tvolatile (tptr tint)))
     (tptr (tvolatile (tptr tint)))) :: (Etempvar _p (tptr tint)) :: nil))
|}.

Definition f_use_keep := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tint)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 16) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr tint))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _wipe (Tfunction ((tptr tvoid) :: tulong :: nil) tvoid
                      cc_default))
        ((Etempvar _p (tptr tint)) :: (Econst_int (Int.repr 16) tint) :: nil))
      (Ssequence
        (Scall None
          (Evar _keep (Tfunction ((tptr tint) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tint)) :: nil))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _p (tptr tint)) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_twice := {|
  fn_return := tint;
  fn_callconv := {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|};
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_a, (tarray tulong 3)) :: (_b, (tarray tulong 3)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar ___builtin_va_start (Tfunction ((tptr tvoid) :: nil) tvoid
                                cc_default))
    ((Evar _a (tarray tulong 3)) :: nil))
  (Ssequence
    (Sbuiltin None (EF_memcpy 24 4) ((tptr tvoid) :: (tptr tvoid) :: nil)
      ((Evar _b (tarray tulong 3)) :: (Evar _a (tarray tulong 3)) :: nil))
    (Sreturn (Some (Etempvar _n tint)))))
|}.

Definition f_main := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_bytes, (tarray tuchar 2)) ::
              (_port__1, (Tstruct _port noattr)) :: nil);
  fn_temps := ((_t'2, tint) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Sassign
      (Ederef
        (Ebinop Oadd (Evar _bytes (tarray tuchar 2))
          (Econst_int (Int.repr 0) tint) (tptr tuchar)) tuchar)
      (Econst_int (Int.repr 1) tint))
    (Ssequence
      (Sassign
        (Ederef
          (Ebinop Oadd (Evar _bytes (tarray tuchar 2))
            (Econst_int (Int.repr 1) tint) (tptr tuchar)) tuchar)
        (Econst_int (Int.repr 2) tint))
      (Ssequence
        (Sbuiltin None (EF_vstore Mint32)
          ((tptr (tvolatile tuint)) :: (tvolatile tuint) :: nil)
          ((Eaddrof
             (Efield (Evar _port__1 (Tstruct _port noattr)) _status
               (tvolatile tuint)) (tptr (tvolatile tuint))) ::
           (Econst_int (Int.repr 1) tuint) :: nil))
        (Ssequence
          (Sbuiltin None (EF_vstore Mint8unsigned)
            ((tptr (tvolatile tuchar)) :: (tvolatile tuchar) :: nil)
            ((Eaddrof
               (Efield (Evar _port__1 (Tstruct _port noattr)) _data
                 (tvolatile tuchar)) (tptr (tvolatile tuchar))) ::
             (Econst_int (Int.repr 0) tint) :: nil))
          (Ssequence
            (Scall None
              (Evar _send (Tfunction
                            ((tptr (Tstruct _port noattr)) ::
                             (tptr tuchar) :: tuint :: nil) tuint cc_default))
              ((Eaddrof (Evar _port__1 (Tstruct _port noattr))
                 (tptr (Tstruct _port noattr))) ::
               (Evar _bytes (tarray tuchar 2)) ::
               (Econst_int (Int.repr 2) tint) :: nil))
            (Ssequence
              (Scall None
                (Evar _loudest (Tfunction (tdouble :: nil) tdouble
                                 cc_default))
                ((Econst_float (Float.of_bits (Int64.repr 4607182418800017408)) tdouble) ::
                 nil))
              (Ssequence
                (Scall None
                  (Evar _first_bit (Tfunction (tuint :: nil) tuint
                                     cc_default))
                  ((Econst_int (Int.repr 4) tuint) :: nil))
                (Ssequence
                  (Ssequence
                    (Scall (Some _t'1)
                      (Evar _wait_for_stop (Tfunction nil tint cc_default))
                      nil)
                    (Scall (Some _t'2)
                      (Evar _wipe_then_free (Tfunction nil tint cc_default))
                      nil))
                  (Sreturn (Some (Ebinop Oadd (Etempvar _t'1 tint)
                                   (Etempvar _t'2 tint) tint)))))))))))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition composites : list composite_definition :=
(Composite _port Struct
   (Member_plain _status (tvolatile tuint) ::
    Member_plain _data (tvolatile tuchar) :: nil)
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
 (_stop, Gvar v_stop) :: (_ready, Gvar v_ready) :: (_level, Gvar v_level) ::
 (_shared, Gvar v_shared) ::
 (_wait_for_stop, Gfun(Internal f_wait_for_stop)) ::
 (_send, Gfun(Internal f_send)) :: (_wipe, Gfun(Internal f_wipe)) ::
 (_wipe_then_free, Gfun(Internal f_wipe_then_free)) ::
 (_loudest, Gfun(Internal f_loudest)) ::
 (_first_bit, Gfun(Internal f_first_bit)) ::
 (_wipe_after_free, Gfun(Internal f_wipe_after_free)) ::
 (_read_after_free, Gfun(Internal f_read_after_free)) ::
 (_free_when_stopped, Gfun(Internal f_free_when_stopped)) ::
 (_share, Gfun(Internal f_share)) ::
 (_free_shared, Gfun(Internal f_free_shared)) ::
 (_keep, Gfun(Internal f_keep)) :: (_use_keep, Gfun(Internal f_use_keep)) ::
 (_twice, Gfun(Internal f_twice)) :: (_main, Gfun(Internal f_main)) :: nil).

Definition public_idents : list ident :=
(_main :: _twice :: _use_keep :: _keep :: _free_shared :: _share ::
 _free_when_stopped :: _read_after_free :: _wipe_after_free :: _first_bit ::
 _loudest :: _wipe_then_free :: _wipe :: _send :: _wait_for_stop ::
 _shared :: _level :: _ready :: _stop :: _free :: _malloc ::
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


