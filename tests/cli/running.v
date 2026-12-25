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
  Definition source_file := "running.c".
  Definition normalized := false.
End Info.

Definition __295 : ident := $"_295".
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
Definition _abort : ident := $"abort".
Definition _bad_caller : ident := $"bad_caller".
Definition _bad_freed_twice : ident := $"bad_freed_twice".
Definition _bad_not_known : ident := $"bad_not_known".
Definition _bad_on_heap : ident := $"bad_on_heap".
Definition _bad_other_memory : ident := $"bad_other_memory".
Definition _bad_other_release : ident := $"bad_other_release".
Definition _bad_used_late : ident := $"bad_used_late".
Definition _c : ident := $"c".
Definition _cap : ident := $"cap".
Definition _copied : ident := $"copied".
Definition _copied_twice : ident := $"copied_twice".
Definition _d : ident := $"d".
Definition _filled : ident := $"filled".
Definition _free : ident := $"free".
Definition _freed_twice : ident := $"freed_twice".
Definition _full : ident := $"full".
Definition _heap : ident := $"heap".
Definition _i : ident := $"i".
Definition _input : ident := $"input".
Definition _leak_with_own : ident := $"leak_with_own".
Definition _len : ident := $"len".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _memcpy : ident := $"memcpy".
Definition _n : ident := $"n".
Definition _not_known : ident := $"not_known".
Definition _ok_copied : ident := $"ok_copied".
Definition _ok_copied_twice : ident := $"ok_copied_twice".
Definition _ok_only_reads : ident := $"ok_only_reads".
Definition _ok_other_memory : ident := $"ok_other_memory".
Definition _ok_returned : ident := $"ok_returned".
Definition _ok_with_own : ident := $"ok_with_own".
Definition _on_heap : ident := $"on_heap".
Definition _only_reads : ident := $"only_reads".
Definition _other_memory : ident := $"other_memory".
Definition _other_release : ident := $"other_release".
Definition _own : ident := $"own".
Definition _p : ident := $"p".
Definition _returned : ident := $"returned".
Definition _s : ident := $"s".
Definition _shared : ident := $"shared".
Definition _small_data : ident := $"small_data".
Definition _small_free : ident := $"small_free".
Definition _small_get : ident := $"small_get".
Definition _small_new : ident := $"small_new".
Definition _small_push : ident := $"small_push".
Definition _too_long : ident := $"too_long".
Definition _used_late : ident := $"used_late".
Definition _v : ident := $"v".
Definition _with_number : ident := $"with_number".
Definition _wrong_full : ident := $"wrong_full".
Definition _wrong_too_long : ident := $"wrong_too_long".
Definition _wrong_with_number : ident := $"wrong_with_number".
Definition _x : ident := $"x".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.
Definition _t'4 : ident := 131%positive.

Definition f_small_new := {|
  fn_return := tvoid;
  fn_callconv := {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|};
  fn_params := ((__res, (tptr (Tstruct __295 noattr))) :: nil);
  fn_vars := ((_s, (Tstruct __295 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _s (Tstruct __295 noattr)) _len tint)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sassign (Efield (Evar _s (Tstruct __295 noattr)) _cap tint)
      (Econst_int (Int.repr 4) tint))
    (Ssequence
      (Sassign (Efield (Evar _s (Tstruct __295 noattr)) _heap (tptr tint))
        (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
      (Ssequence
        (Sassign
          (Ederef (Etempvar __res (tptr (Tstruct __295 noattr)))
            (Tstruct __295 noattr)) (Evar _s (Tstruct __295 noattr)))
        (Sreturn None)))))
|}.

Definition f_small_data := {|
  fn_return := (tptr tint);
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct __295 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tint)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Efield
                 (Ederef (Etempvar _s (tptr (Tstruct __295 noattr)))
                   (Tstruct __295 noattr)) _heap (tptr tint))
    (Sset _t'1
      (Ecast
        (Efield
          (Ederef (Etempvar _s (tptr (Tstruct __295 noattr)))
            (Tstruct __295 noattr)) _heap (tptr tint)) (tptr tint)))
    (Sset _t'1
      (Ecast
        (Efield
          (Ederef (Etempvar _s (tptr (Tstruct __295 noattr)))
            (Tstruct __295 noattr)) _own (tarray tint 4)) (tptr tint))))
  (Sreturn (Some (Etempvar _t'1 (tptr tint)))))
|}.

Definition f_small_push := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct __295 noattr))) :: (_x, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tint)) :: (_t'4, tint) :: (_t'3, (tptr tint)) ::
               (_t'2, tint) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Oeq
                 (Efield
                   (Ederef (Etempvar _s (tptr (Tstruct __295 noattr)))
                     (Tstruct __295 noattr)) _len tint)
                 (Efield
                   (Ederef (Etempvar _s (tptr (Tstruct __295 noattr)))
                     (Tstruct __295 noattr)) _cap tint) tint)
    (Ssequence
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Ebinop Omul (Econst_int (Int.repr 16) tint) (Esizeof tint tulong)
             tulong) :: nil))
        (Sset _p (Etempvar _t'1 (tptr tvoid))))
      (Ssequence
        (Ssequence
          (Sifthenelse (Ebinop Oeq
                         (Efield
                           (Ederef
                             (Etempvar _s (tptr (Tstruct __295 noattr)))
                             (Tstruct __295 noattr)) _cap tint)
                         (Econst_int (Int.repr 16) tint) tint)
            (Sset _t'2 (Econst_int (Int.repr 1) tint))
            (Sset _t'2
              (Ecast
                (Ebinop Oeq (Etempvar _p (tptr tint))
                  (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
                tbool)))
          (Sifthenelse (Etempvar _t'2 tint)
            (Scall None (Evar _abort (Tfunction nil tvoid cc_default)) nil)
            Sskip))
        (Ssequence
          (Scall None
            (Evar _memcpy (Tfunction
                            ((tptr tvoid) :: (tptr tvoid) :: tulong :: nil)
                            (tptr tvoid) cc_default))
            ((Etempvar _p (tptr tint)) ::
             (Efield
               (Ederef (Etempvar _s (tptr (Tstruct __295 noattr)))
                 (Tstruct __295 noattr)) _own (tarray tint 4)) ::
             (Ebinop Omul (Econst_int (Int.repr 4) tint)
               (Esizeof tint tulong) tulong) :: nil))
          (Ssequence
            (Sassign
              (Efield
                (Ederef (Etempvar _s (tptr (Tstruct __295 noattr)))
                  (Tstruct __295 noattr)) _heap (tptr tint))
              (Etempvar _p (tptr tint)))
            (Sassign
              (Efield
                (Ederef (Etempvar _s (tptr (Tstruct __295 noattr)))
                  (Tstruct __295 noattr)) _cap tint)
              (Econst_int (Int.repr 16) tint))))))
    Sskip)
  (Ssequence
    (Ssequence
      (Ssequence
        (Scall (Some _t'3)
          (Evar _small_data (Tfunction ((tptr (Tstruct __295 noattr)) :: nil)
                              (tptr tint) cc_default))
          ((Etempvar _s (tptr (Tstruct __295 noattr))) :: nil))
        (Sset _t'4
          (Efield
            (Ederef (Etempvar _s (tptr (Tstruct __295 noattr)))
              (Tstruct __295 noattr)) _len tint)))
      (Sassign
        (Efield
          (Ederef (Etempvar _s (tptr (Tstruct __295 noattr)))
            (Tstruct __295 noattr)) _len tint)
        (Ebinop Oadd (Etempvar _t'4 tint) (Econst_int (Int.repr 1) tint)
          tint)))
    (Sassign
      (Ederef
        (Ebinop Oadd (Etempvar _t'3 (tptr tint)) (Etempvar _t'4 tint)
          (tptr tint)) tint) (Etempvar _x tint))))
|}.

Definition f_small_get := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct __295 noattr))) :: (_i, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tint)) :: nil);
  fn_body :=
(Ssequence
  (Scall (Some _t'1)
    (Evar _small_data (Tfunction ((tptr (Tstruct __295 noattr)) :: nil)
                        (tptr tint) cc_default))
    ((Etempvar _s (tptr (Tstruct __295 noattr))) :: nil))
  (Sreturn (Some (Ederef
                   (Ebinop Oadd (Etempvar _t'1 (tptr tint))
                     (Etempvar _i tint) (tptr tint)) tint))))
|}.

Definition f_small_free := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct __295 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Efield
       (Ederef (Etempvar _s (tptr (Tstruct __295 noattr)))
         (Tstruct __295 noattr)) _heap (tptr tint)) :: nil))
  (Ssequence
    (Sassign
      (Efield
        (Ederef (Etempvar _s (tptr (Tstruct __295 noattr)))
          (Tstruct __295 noattr)) _heap (tptr tint))
      (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _s (tptr (Tstruct __295 noattr)))
            (Tstruct __295 noattr)) _len tint)
        (Econst_int (Int.repr 0) tint))
      (Sassign
        (Efield
          (Ederef (Etempvar _s (tptr (Tstruct __295 noattr)))
            (Tstruct __295 noattr)) _cap tint)
        (Econst_int (Int.repr 4) tint)))))
|}.

Definition f_filled := {|
  fn_return := tvoid;
  fn_callconv := {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|};
  fn_params := ((__res, (tptr (Tstruct __295 noattr))) :: (_n, tint) :: nil);
  fn_vars := ((_s, (Tstruct __295 noattr)) ::
              (__res__1, (Tstruct __295 noattr)) :: nil);
  fn_temps := ((_i, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _small_new (Tfunction ((tptr (Tstruct __295 noattr)) :: nil)
                         tvoid
                         {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res__1 (Tstruct __295 noattr))
         (tptr (Tstruct __295 noattr))) :: nil))
    (Sassign (Evar _s (Tstruct __295 noattr))
      (Evar __res__1 (Tstruct __295 noattr))))
  (Ssequence
    (Ssequence
      (Sset _i (Econst_int (Int.repr 0) tint))
      (Sloop
        (Ssequence
          (Sifthenelse (Ebinop Olt (Etempvar _i tint) (Etempvar _n tint)
                         tint)
            Sskip
            Sbreak)
          (Scall None
            (Evar _small_push (Tfunction
                                ((tptr (Tstruct __295 noattr)) :: tint ::
                                 nil) tvoid cc_default))
            ((Eaddrof (Evar _s (Tstruct __295 noattr))
               (tptr (Tstruct __295 noattr))) :: (Etempvar _i tint) :: nil)))
        (Sset _i
          (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
            tint))))
    (Ssequence
      (Sassign
        (Ederef (Etempvar __res (tptr (Tstruct __295 noattr)))
          (Tstruct __295 noattr)) (Evar _s (Tstruct __295 noattr)))
      (Sreturn None))))
|}.

Definition v_input := {|
  gvar_info := tint;
  gvar_init := (Init_space 4 :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition v_shared := {|
  gvar_info := (tptr tint);
  gvar_init := (Init_space 8 :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition f_copied := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __295 noattr)) :: (_c, (Tstruct __295 noattr)) ::
              (__res, (Tstruct __295 noattr)) :: nil);
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _filled (Tfunction ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                      tvoid
                      {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __295 noattr))
         (tptr (Tstruct __295 noattr))) :: (Econst_int (Int.repr 3) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __295 noattr))
      (Evar __res (Tstruct __295 noattr))))
  (Ssequence
    (Sassign (Evar _c (Tstruct __295 noattr))
      (Evar _v (Tstruct __295 noattr)))
    (Ssequence
      (Scall None
        (Evar _small_push (Tfunction
                            ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                            tvoid cc_default))
        ((Eaddrof (Evar _c (Tstruct __295 noattr))
           (tptr (Tstruct __295 noattr))) ::
         (Econst_int (Int.repr 9) tint) :: nil))
      (Ssequence
        (Scall (Some _t'1)
          (Evar _small_get (Tfunction
                             ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                             tint cc_default))
          ((Eaddrof (Evar _v (Tstruct __295 noattr))
             (tptr (Tstruct __295 noattr))) ::
           (Econst_int (Int.repr 0) tint) :: nil))
        (Sifthenelse (Ebinop One (Etempvar _t'1 tint)
                       (Econst_int (Int.repr 0) tint) tint)
          (Scall None (Evar _abort (Tfunction nil tvoid cc_default)) nil)
          Sskip)))))
|}.

Definition f_copied_twice := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __295 noattr)) :: (_c, (Tstruct __295 noattr)) ::
              (_d, (Tstruct __295 noattr)) ::
              (__res, (Tstruct __295 noattr)) :: nil);
  fn_temps := ((_t'2, tint) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _filled (Tfunction ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                      tvoid
                      {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __295 noattr))
         (tptr (Tstruct __295 noattr))) :: (Econst_int (Int.repr 2) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __295 noattr))
      (Evar __res (Tstruct __295 noattr))))
  (Ssequence
    (Sassign (Evar _c (Tstruct __295 noattr))
      (Evar _v (Tstruct __295 noattr)))
    (Ssequence
      (Scall None
        (Evar _small_push (Tfunction
                            ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                            tvoid cc_default))
        ((Eaddrof (Evar _c (Tstruct __295 noattr))
           (tptr (Tstruct __295 noattr))) ::
         (Econst_int (Int.repr 9) tint) :: nil))
      (Ssequence
        (Sassign (Evar _d (Tstruct __295 noattr))
          (Evar _v (Tstruct __295 noattr)))
        (Ssequence
          (Scall None
            (Evar _small_push (Tfunction
                                ((tptr (Tstruct __295 noattr)) :: tint ::
                                 nil) tvoid cc_default))
            ((Eaddrof (Evar _d (Tstruct __295 noattr))
               (tptr (Tstruct __295 noattr))) ::
             (Econst_int (Int.repr 8) tint) :: nil))
          (Ssequence
            (Ssequence
              (Scall (Some _t'1)
                (Evar _small_get (Tfunction
                                   ((tptr (Tstruct __295 noattr)) :: tint ::
                                    nil) tint cc_default))
                ((Eaddrof (Evar _d (Tstruct __295 noattr))
                   (tptr (Tstruct __295 noattr))) ::
                 (Econst_int (Int.repr 2) tint) :: nil))
              (Scall (Some _t'2)
                (Evar _small_get (Tfunction
                                   ((tptr (Tstruct __295 noattr)) :: tint ::
                                    nil) tint cc_default))
                ((Eaddrof (Evar _c (Tstruct __295 noattr))
                   (tptr (Tstruct __295 noattr))) ::
                 (Econst_int (Int.repr 2) tint) :: nil)))
            (Scall None
              (Evar _small_push (Tfunction
                                  ((tptr (Tstruct __295 noattr)) :: tint ::
                                   nil) tvoid cc_default))
              ((Eaddrof (Evar _v (Tstruct __295 noattr))
                 (tptr (Tstruct __295 noattr))) ::
               (Ebinop Oadd (Etempvar _t'1 tint) (Etempvar _t'2 tint) tint) ::
               nil))))))))
|}.

Definition f_returned := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __295 noattr)) :: (_c, (Tstruct __295 noattr)) ::
              (__res, (Tstruct __295 noattr)) :: nil);
  fn_temps := ((_t'2, tint) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _filled (Tfunction ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                      tvoid
                      {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __295 noattr))
         (tptr (Tstruct __295 noattr))) :: (Econst_int (Int.repr 3) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __295 noattr))
      (Evar __res (Tstruct __295 noattr))))
  (Ssequence
    (Sassign (Evar _c (Tstruct __295 noattr))
      (Evar _v (Tstruct __295 noattr)))
    (Ssequence
      (Scall None
        (Evar _small_push (Tfunction
                            ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                            tvoid cc_default))
        ((Eaddrof (Evar _c (Tstruct __295 noattr))
           (tptr (Tstruct __295 noattr))) ::
         (Econst_int (Int.repr 9) tint) :: nil))
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _small_get (Tfunction
                               ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                               tint cc_default))
            ((Eaddrof (Evar _v (Tstruct __295 noattr))
               (tptr (Tstruct __295 noattr))) ::
             (Econst_int (Int.repr 0) tint) :: nil))
          (Scall (Some _t'2)
            (Evar _small_get (Tfunction
                               ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                               tint cc_default))
            ((Eaddrof (Evar _c (Tstruct __295 noattr))
               (tptr (Tstruct __295 noattr))) ::
             (Econst_int (Int.repr 3) tint) :: nil)))
        (Sreturn (Some (Ebinop Oadd (Etempvar _t'1 tint) (Etempvar _t'2 tint)
                         tint)))))))
|}.

Definition f_full := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __295 noattr)) :: (_c, (Tstruct __295 noattr)) ::
              (__res, (Tstruct __295 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _filled (Tfunction ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                      tvoid
                      {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __295 noattr))
         (tptr (Tstruct __295 noattr))) :: (Econst_int (Int.repr 4) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __295 noattr))
      (Evar __res (Tstruct __295 noattr))))
  (Ssequence
    (Sassign (Evar _c (Tstruct __295 noattr))
      (Evar _v (Tstruct __295 noattr)))
    (Ssequence
      (Scall None
        (Evar _small_push (Tfunction
                            ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                            tvoid cc_default))
        ((Eaddrof (Evar _c (Tstruct __295 noattr))
           (tptr (Tstruct __295 noattr))) ::
         (Econst_int (Int.repr 9) tint) :: nil))
      (Ssequence
        (Scall None
          (Evar _small_free (Tfunction ((tptr (Tstruct __295 noattr)) :: nil)
                              tvoid cc_default))
          ((Eaddrof (Evar _c (Tstruct __295 noattr))
             (tptr (Tstruct __295 noattr))) :: nil))
        (Scall None
          (Evar _small_get (Tfunction
                             ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                             tint cc_default))
          ((Eaddrof (Evar _v (Tstruct __295 noattr))
             (tptr (Tstruct __295 noattr))) ::
           (Econst_int (Int.repr 0) tint) :: nil))))))
|}.

Definition f_on_heap := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __295 noattr)) :: (_c, (Tstruct __295 noattr)) ::
              (__res, (Tstruct __295 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _filled (Tfunction ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                      tvoid
                      {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __295 noattr))
         (tptr (Tstruct __295 noattr))) :: (Econst_int (Int.repr 5) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __295 noattr))
      (Evar __res (Tstruct __295 noattr))))
  (Ssequence
    (Sassign (Evar _c (Tstruct __295 noattr))
      (Evar _v (Tstruct __295 noattr)))
    (Ssequence
      (Scall None
        (Evar _small_push (Tfunction
                            ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                            tvoid cc_default))
        ((Eaddrof (Evar _c (Tstruct __295 noattr))
           (tptr (Tstruct __295 noattr))) ::
         (Econst_int (Int.repr 9) tint) :: nil))
      (Ssequence
        (Scall None
          (Evar _small_free (Tfunction ((tptr (Tstruct __295 noattr)) :: nil)
                              tvoid cc_default))
          ((Eaddrof (Evar _c (Tstruct __295 noattr))
             (tptr (Tstruct __295 noattr))) :: nil))
        (Ssequence
          (Scall None
            (Evar _small_get (Tfunction
                               ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                               tint cc_default))
            ((Eaddrof (Evar _v (Tstruct __295 noattr))
               (tptr (Tstruct __295 noattr))) ::
             (Econst_int (Int.repr 0) tint) :: nil))
          (Scall None
            (Evar _small_free (Tfunction
                                ((tptr (Tstruct __295 noattr)) :: nil) tvoid
                                cc_default))
            ((Eaddrof (Evar _v (Tstruct __295 noattr))
               (tptr (Tstruct __295 noattr))) :: nil)))))))
|}.

Definition f_freed_twice := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __295 noattr)) :: (_c, (Tstruct __295 noattr)) ::
              (__res, (Tstruct __295 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _filled (Tfunction ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                      tvoid
                      {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __295 noattr))
         (tptr (Tstruct __295 noattr))) :: (Econst_int (Int.repr 5) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __295 noattr))
      (Evar __res (Tstruct __295 noattr))))
  (Ssequence
    (Sassign (Evar _c (Tstruct __295 noattr))
      (Evar _v (Tstruct __295 noattr)))
    (Ssequence
      (Scall None
        (Evar _small_free (Tfunction ((tptr (Tstruct __295 noattr)) :: nil)
                            tvoid cc_default))
        ((Eaddrof (Evar _c (Tstruct __295 noattr))
           (tptr (Tstruct __295 noattr))) :: nil))
      (Scall None
        (Evar _small_free (Tfunction ((tptr (Tstruct __295 noattr)) :: nil)
                            tvoid cc_default))
        ((Eaddrof (Evar _v (Tstruct __295 noattr))
           (tptr (Tstruct __295 noattr))) :: nil)))))
|}.

Definition f_used_late := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tint)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 4) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Sifthenelse (Etempvar _p (tptr tint))
    (Ssequence
      (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
        (Econst_int (Int.repr 1) tint))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tint)) :: nil))
        (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
          (Econst_int (Int.repr 2) tint))))
    Sskip))
|}.

Definition f_not_known := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __295 noattr)) :: (_c, (Tstruct __295 noattr)) ::
              (__res, (Tstruct __295 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _filled (Tfunction ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                      tvoid
                      {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __295 noattr))
         (tptr (Tstruct __295 noattr))) :: (Evar _input tint) :: nil))
    (Sassign (Evar _v (Tstruct __295 noattr))
      (Evar __res (Tstruct __295 noattr))))
  (Ssequence
    (Sassign (Evar _c (Tstruct __295 noattr))
      (Evar _v (Tstruct __295 noattr)))
    (Ssequence
      (Scall None
        (Evar _small_push (Tfunction
                            ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                            tvoid cc_default))
        ((Eaddrof (Evar _c (Tstruct __295 noattr))
           (tptr (Tstruct __295 noattr))) ::
         (Econst_int (Int.repr 9) tint) :: nil))
      (Scall None
        (Evar _small_get (Tfunction
                           ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                           tint cc_default))
        ((Eaddrof (Evar _v (Tstruct __295 noattr))
           (tptr (Tstruct __295 noattr))) ::
         (Econst_int (Int.repr 0) tint) :: nil)))))
|}.

Definition f_with_number := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_v, (Tstruct __295 noattr)) :: (_c, (Tstruct __295 noattr)) ::
              (__res, (Tstruct __295 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _filled (Tfunction ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                      tvoid
                      {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __295 noattr))
         (tptr (Tstruct __295 noattr))) :: (Etempvar _n tint) :: nil))
    (Sassign (Evar _v (Tstruct __295 noattr))
      (Evar __res (Tstruct __295 noattr))))
  (Ssequence
    (Sassign (Evar _c (Tstruct __295 noattr))
      (Evar _v (Tstruct __295 noattr)))
    (Ssequence
      (Scall None
        (Evar _small_push (Tfunction
                            ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                            tvoid cc_default))
        ((Eaddrof (Evar _c (Tstruct __295 noattr))
           (tptr (Tstruct __295 noattr))) ::
         (Econst_int (Int.repr 9) tint) :: nil))
      (Scall None
        (Evar _small_get (Tfunction
                           ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                           tint cc_default))
        ((Eaddrof (Evar _v (Tstruct __295 noattr))
           (tptr (Tstruct __295 noattr))) ::
         (Econst_int (Int.repr 0) tint) :: nil)))))
|}.

Definition f_too_long := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __295 noattr)) :: (_c, (Tstruct __295 noattr)) ::
              (__res, (Tstruct __295 noattr)) :: nil);
  fn_temps := ((_i, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _filled (Tfunction ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                      tvoid
                      {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __295 noattr))
         (tptr (Tstruct __295 noattr))) :: (Econst_int (Int.repr 3) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __295 noattr))
      (Evar __res (Tstruct __295 noattr))))
  (Ssequence
    (Sassign (Evar _c (Tstruct __295 noattr))
      (Evar _v (Tstruct __295 noattr)))
    (Ssequence
      (Scall None
        (Evar _small_push (Tfunction
                            ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                            tvoid cc_default))
        ((Eaddrof (Evar _c (Tstruct __295 noattr))
           (tptr (Tstruct __295 noattr))) ::
         (Econst_int (Int.repr 9) tint) :: nil))
      (Ssequence
        (Sset _i (Econst_int (Int.repr 0) tint))
        (Sloop
          (Ssequence
            (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                           (Econst_int (Int.repr 100000) tint) tint)
              Sskip
              Sbreak)
            (Scall None
              (Evar _small_get (Tfunction
                                 ((tptr (Tstruct __295 noattr)) :: tint ::
                                  nil) tint cc_default))
              ((Eaddrof (Evar _v (Tstruct __295 noattr))
                 (tptr (Tstruct __295 noattr))) ::
               (Econst_int (Int.repr 0) tint) :: nil)))
          (Sset _i
            (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
              tint)))))))
|}.

Definition f_only_reads := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sreturn (Some (Ederef (Evar _shared (tptr tint)) tint)))
|}.

Definition f_other_memory := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __295 noattr)) :: (_c, (Tstruct __295 noattr)) ::
              (__res, (Tstruct __295 noattr)) :: nil);
  fn_temps := ((_x, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _filled (Tfunction ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                      tvoid
                      {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __295 noattr))
         (tptr (Tstruct __295 noattr))) :: (Econst_int (Int.repr 3) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __295 noattr))
      (Evar __res (Tstruct __295 noattr))))
  (Ssequence
    (Sassign (Evar _c (Tstruct __295 noattr))
      (Evar _v (Tstruct __295 noattr)))
    (Ssequence
      (Scall None
        (Evar _small_push (Tfunction
                            ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                            tvoid cc_default))
        ((Eaddrof (Evar _c (Tstruct __295 noattr))
           (tptr (Tstruct __295 noattr))) ::
         (Econst_int (Int.repr 9) tint) :: nil))
      (Ssequence
        (Sset _x (Ederef (Evar _shared (tptr tint)) tint))
        (Scall None
          (Evar _small_get (Tfunction
                             ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                             tint cc_default))
          ((Eaddrof (Evar _v (Tstruct __295 noattr))
             (tptr (Tstruct __295 noattr))) :: (Etempvar _x tint) :: nil))))))
|}.

Definition f_other_release := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __295 noattr)) :: (_c, (Tstruct __295 noattr)) ::
              (__res, (Tstruct __295 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _filled (Tfunction ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                      tvoid
                      {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __295 noattr))
         (tptr (Tstruct __295 noattr))) :: (Econst_int (Int.repr 3) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __295 noattr))
      (Evar __res (Tstruct __295 noattr))))
  (Ssequence
    (Sassign (Evar _c (Tstruct __295 noattr))
      (Evar _v (Tstruct __295 noattr)))
    (Ssequence
      (Scall None
        (Evar _small_push (Tfunction
                            ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                            tvoid cc_default))
        ((Eaddrof (Evar _c (Tstruct __295 noattr))
           (tptr (Tstruct __295 noattr))) ::
         (Econst_int (Int.repr 9) tint) :: nil))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Evar _shared (tptr tint)) :: nil))
        (Scall None
          (Evar _small_get (Tfunction
                             ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                             tint cc_default))
          ((Eaddrof (Evar _v (Tstruct __295 noattr))
             (tptr (Tstruct __295 noattr))) ::
           (Econst_int (Int.repr 0) tint) :: nil))))))
|}.

Definition f_ok_copied := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None (Evar _copied (Tfunction nil tvoid cc_default)) nil)
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition f_ok_copied_twice := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None (Evar _copied_twice (Tfunction nil tvoid cc_default)) nil)
  (Ssequence
    (Scall None (Evar _copied (Tfunction nil tvoid cc_default)) nil)
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_ok_returned := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall (Some _t'1) (Evar _returned (Tfunction nil tint cc_default)) nil)
  (Sreturn (Some (Etempvar _t'1 tint))))
|}.

Definition f_ok_with_own := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_s, (Tstruct __295 noattr)) ::
              (__res, (Tstruct __295 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _filled (Tfunction ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                      tvoid
                      {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __295 noattr))
         (tptr (Tstruct __295 noattr))) :: (Econst_int (Int.repr 5) tint) ::
       nil))
    (Sassign (Evar _s (Tstruct __295 noattr))
      (Evar __res (Tstruct __295 noattr))))
  (Ssequence
    (Scall None (Evar _copied (Tfunction nil tvoid cc_default)) nil)
    (Ssequence
      (Scall None
        (Evar _small_push (Tfunction
                            ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                            tvoid cc_default))
        ((Eaddrof (Evar _s (Tstruct __295 noattr))
           (tptr (Tstruct __295 noattr))) ::
         (Econst_int (Int.repr 1) tint) :: nil))
      (Ssequence
        (Scall None
          (Evar _small_free (Tfunction ((tptr (Tstruct __295 noattr)) :: nil)
                              tvoid cc_default))
          ((Eaddrof (Evar _s (Tstruct __295 noattr))
             (tptr (Tstruct __295 noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_leak_with_own := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_s, (Tstruct __295 noattr)) ::
              (__res, (Tstruct __295 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _filled (Tfunction ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                      tvoid
                      {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __295 noattr))
         (tptr (Tstruct __295 noattr))) :: (Econst_int (Int.repr 5) tint) ::
       nil))
    (Sassign (Evar _s (Tstruct __295 noattr))
      (Evar __res (Tstruct __295 noattr))))
  (Ssequence
    (Scall None (Evar _copied (Tfunction nil tvoid cc_default)) nil)
    (Ssequence
      (Scall None
        (Evar _small_push (Tfunction
                            ((tptr (Tstruct __295 noattr)) :: tint :: nil)
                            tvoid cc_default))
        ((Eaddrof (Evar _s (Tstruct __295 noattr))
           (tptr (Tstruct __295 noattr))) ::
         (Econst_int (Int.repr 1) tint) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_wrong_full := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None (Evar _full (Tfunction nil tvoid cc_default)) nil)
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition f_bad_on_heap := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None (Evar _on_heap (Tfunction nil tvoid cc_default)) nil)
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition f_bad_freed_twice := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None (Evar _freed_twice (Tfunction nil tvoid cc_default)) nil)
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition f_bad_used_late := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None (Evar _used_late (Tfunction nil tvoid cc_default)) nil)
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition f_bad_not_known := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None (Evar _not_known (Tfunction nil tvoid cc_default)) nil)
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition f_wrong_with_number := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None (Evar _with_number (Tfunction (tint :: nil) tvoid cc_default))
    ((Econst_int (Int.repr 3) tint) :: nil))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition f_wrong_too_long := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None (Evar _too_long (Tfunction nil tvoid cc_default)) nil)
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition f_ok_only_reads := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Evar _shared (tptr tint))
    (Eaddrof (Evar _input tint) (tptr tint)))
  (Ssequence
    (Scall (Some _t'1) (Evar _only_reads (Tfunction nil tint cc_default))
      nil)
    (Sreturn (Some (Etempvar _t'1 tint)))))
|}.

Definition f_ok_other_memory := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Evar _shared (tptr tint))
    (Eaddrof (Evar _input tint) (tptr tint)))
  (Ssequence
    (Scall None (Evar _other_memory (Tfunction nil tvoid cc_default)) nil)
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_bad_other_memory := {|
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
      ((Econst_int (Int.repr 4) tint) :: nil))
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
        (Sassign (Evar _shared (tptr tint)) (Etempvar _p (tptr tint)))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _p (tptr tint)) :: nil))
          (Ssequence
            (Scall None (Evar _other_memory (Tfunction nil tvoid cc_default))
              nil)
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))
|}.

Definition f_bad_other_release := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None (Evar _other_release (Tfunction nil tvoid cc_default)) nil)
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition f_bad_caller := {|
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
      ((Econst_int (Int.repr 4) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Scall None (Evar _copied (Tfunction nil tvoid cc_default)) nil)
    (Ssequence
      (Sifthenelse (Etempvar _p (tptr tint))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _p (tptr tint)) :: nil))
          (Sassign (Ederef (Etempvar _p (tptr tint)) tint)
            (Econst_int (Int.repr 1) tint)))
        Sskip)
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_main := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_t'4, tint) :: (_t'3, tint) :: (_t'2, tint) ::
               (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Ssequence
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _ok_copied (Tfunction nil tint cc_default)) nil)
          (Scall (Some _t'2)
            (Evar _ok_copied_twice (Tfunction nil tint cc_default)) nil))
        (Scall (Some _t'3)
          (Evar _ok_returned (Tfunction nil tint cc_default)) nil))
      (Scall (Some _t'4) (Evar _ok_with_own (Tfunction nil tint cc_default))
        nil))
    (Sreturn (Some (Ebinop Oadd
                     (Ebinop Oadd
                       (Ebinop Oadd (Etempvar _t'1 tint) (Etempvar _t'2 tint)
                         tint) (Etempvar _t'3 tint) tint)
                     (Etempvar _t'4 tint) tint))))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition composites : list composite_definition :=
(Composite __295 Struct
   (Member_plain _len tint :: Member_plain _cap tint ::
    Member_plain _heap (tptr tint) :: Member_plain _own (tarray tint 4) ::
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
 (_abort,
   Gfun(External (EF_external "abort" (mksignature nil AST.Xvoid cc_default))
     nil tvoid cc_default)) ::
 (_memcpy,
   Gfun(External (EF_external "memcpy"
                   (mksignature (AST.Xptr :: AST.Xptr :: AST.Xlong :: nil)
                     AST.Xptr cc_default))
     ((tptr tvoid) :: (tptr tvoid) :: tulong :: nil) (tptr tvoid)
     cc_default)) :: (_small_new, Gfun(Internal f_small_new)) ::
 (_small_data, Gfun(Internal f_small_data)) ::
 (_small_push, Gfun(Internal f_small_push)) ::
 (_small_get, Gfun(Internal f_small_get)) ::
 (_small_free, Gfun(Internal f_small_free)) ::
 (_filled, Gfun(Internal f_filled)) :: (_input, Gvar v_input) ::
 (_shared, Gvar v_shared) :: (_copied, Gfun(Internal f_copied)) ::
 (_copied_twice, Gfun(Internal f_copied_twice)) ::
 (_returned, Gfun(Internal f_returned)) :: (_full, Gfun(Internal f_full)) ::
 (_on_heap, Gfun(Internal f_on_heap)) ::
 (_freed_twice, Gfun(Internal f_freed_twice)) ::
 (_used_late, Gfun(Internal f_used_late)) ::
 (_not_known, Gfun(Internal f_not_known)) ::
 (_with_number, Gfun(Internal f_with_number)) ::
 (_too_long, Gfun(Internal f_too_long)) ::
 (_only_reads, Gfun(Internal f_only_reads)) ::
 (_other_memory, Gfun(Internal f_other_memory)) ::
 (_other_release, Gfun(Internal f_other_release)) ::
 (_ok_copied, Gfun(Internal f_ok_copied)) ::
 (_ok_copied_twice, Gfun(Internal f_ok_copied_twice)) ::
 (_ok_returned, Gfun(Internal f_ok_returned)) ::
 (_ok_with_own, Gfun(Internal f_ok_with_own)) ::
 (_leak_with_own, Gfun(Internal f_leak_with_own)) ::
 (_wrong_full, Gfun(Internal f_wrong_full)) ::
 (_bad_on_heap, Gfun(Internal f_bad_on_heap)) ::
 (_bad_freed_twice, Gfun(Internal f_bad_freed_twice)) ::
 (_bad_used_late, Gfun(Internal f_bad_used_late)) ::
 (_bad_not_known, Gfun(Internal f_bad_not_known)) ::
 (_wrong_with_number, Gfun(Internal f_wrong_with_number)) ::
 (_wrong_too_long, Gfun(Internal f_wrong_too_long)) ::
 (_ok_only_reads, Gfun(Internal f_ok_only_reads)) ::
 (_ok_other_memory, Gfun(Internal f_ok_other_memory)) ::
 (_bad_other_memory, Gfun(Internal f_bad_other_memory)) ::
 (_bad_other_release, Gfun(Internal f_bad_other_release)) ::
 (_bad_caller, Gfun(Internal f_bad_caller)) ::
 (_main, Gfun(Internal f_main)) :: nil).

Definition public_idents : list ident :=
(_main :: _bad_caller :: _bad_other_release :: _bad_other_memory ::
 _ok_other_memory :: _ok_only_reads :: _wrong_too_long ::
 _wrong_with_number :: _bad_not_known :: _bad_used_late ::
 _bad_freed_twice :: _bad_on_heap :: _wrong_full :: _leak_with_own ::
 _ok_with_own :: _ok_returned :: _ok_copied_twice :: _ok_copied :: _shared ::
 _input :: _memcpy :: _abort :: _free :: _malloc :: ___builtin_debug ::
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


