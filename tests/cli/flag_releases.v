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
  Definition source_file := "flag_releases.c".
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
Definition _always : ident := $"always".
Definition _asks : ident := $"asks".
Definition _b : ident := $"b".
Definition _bad_always : ident := $"bad_always".
Definition _bad_flag : ident := $"bad_flag".
Definition _bad_twice : ident := $"bad_twice".
Definition _bad_use : ident := $"bad_use".
Definition _borrow : ident := $"borrow".
Definition _calls_itself : ident := $"calls_itself".
Definition _clear : ident := $"clear".
Definition _data : ident := $"data".
Definition _drop : ident := $"drop".
Definition _early : ident := $"early".
Definition _free : ident := $"free".
Definition _in_loop : ident := $"in_loop".
Definition _is_owned : ident := $"is_owned".
Definition _keeps_flag : ident := $"keeps_flag".
Definition _leaks_given : ident := $"leaks_given".
Definition _leaks_kept : ident := $"leaks_kept".
Definition _leaks_lost : ident := $"leaks_lost".
Definition _leaks_wrong_way : ident := $"leaks_wrong_way".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _n : ident := $"n".
Definition _no_itself : ident := $"no_itself".
Definition _no_leak : ident := $"no_leak".
Definition _no_loop : ident := $"no_loop".
Definition _none : ident := $"none".
Definition _ok_borrowed : ident := $"ok_borrowed".
Definition _ok_either : ident := $"ok_either".
Definition _ok_given : ident := $"ok_given".
Definition _ok_later : ident := $"ok_later".
Definition _ok_own : ident := $"ok_own".
Definition _ok_replaced : ident := $"ok_replaced".
Definition _ok_twice : ident := $"ok_twice".
Definition _own : ident := $"own".
Definition _owns : ident := $"owns".
Definition _p : ident := $"p".
Definition _replace : ident := $"replace".
Definition _set : ident := $"set".
Definition _v : ident := $"v".
Definition _view : ident := $"view".
Definition _wrong_way : ident := $"wrong_way".
Definition _t'1 : ident := 128%positive.

Definition f_none := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct _view noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign
    (Efield
      (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
        (Tstruct _view noattr)) _data (tptr tschar))
    (Econst_int (Int.repr 0) tint))
  (Sassign
    (Efield
      (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
        (Tstruct _view noattr)) _owns tint) (Econst_int (Int.repr 0) tint)))
|}.

Definition f_own := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct _view noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 4) tint) :: nil))
    (Sassign
      (Efield
        (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
          (Tstruct _view noattr)) _data (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Sassign
    (Efield
      (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
        (Tstruct _view noattr)) _owns tint) (Econst_int (Int.repr 1) tint)))
|}.

Definition f_borrow := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct _view noattr))) :: (_p, (tptr tschar)) ::
                nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign
    (Efield
      (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
        (Tstruct _view noattr)) _data (tptr tschar))
    (Etempvar _p (tptr tschar)))
  (Sassign
    (Efield
      (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
        (Tstruct _view noattr)) _owns tint) (Econst_int (Int.repr 0) tint)))
|}.

Definition f_set := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct _view noattr))) :: (_p, (tptr tschar)) ::
                (_owns, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign
    (Efield
      (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
        (Tstruct _view noattr)) _data (tptr tschar))
    (Etempvar _p (tptr tschar)))
  (Sassign
    (Efield
      (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
        (Tstruct _view noattr)) _owns tint) (Etempvar _owns tint)))
|}.

Definition f_is_owned := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct _view noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sreturn (Some (Efield
                 (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
                   (Tstruct _view noattr)) _owns tint)))
|}.

Definition f_drop := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct _view noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sifthenelse (Efield
               (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
                 (Tstruct _view noattr)) _owns tint)
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Efield
       (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
         (Tstruct _view noattr)) _data (tptr tschar)) :: nil))
  Sskip)
|}.

Definition f_clear := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct _view noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sifthenelse (Efield
                 (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
                   (Tstruct _view noattr)) _owns tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield
         (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
           (Tstruct _view noattr)) _data (tptr tschar)) :: nil))
    Sskip)
  (Ssequence
    (Sassign
      (Efield
        (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
          (Tstruct _view noattr)) _data (tptr tschar))
      (Econst_int (Int.repr 0) tint))
    (Sassign
      (Efield
        (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
          (Tstruct _view noattr)) _owns tint) (Econst_int (Int.repr 0) tint))))
|}.

Definition f_early := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct _view noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sifthenelse (Eunop Onotbool
                 (Efield
                   (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
                     (Tstruct _view noattr)) _owns tint) tint)
    (Sreturn None)
    Sskip)
  (Ssequence
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield
         (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
           (Tstruct _view noattr)) _data (tptr tschar)) :: nil))
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
            (Tstruct _view noattr)) _data (tptr tschar))
        (Econst_int (Int.repr 0) tint))
      (Sassign
        (Efield
          (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
            (Tstruct _view noattr)) _owns tint)
        (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_asks := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct _view noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall (Some _t'1)
    (Evar _is_owned (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tint
                      cc_default))
    ((Etempvar _v (tptr (Tstruct _view noattr))) :: nil))
  (Sifthenelse (Etempvar _t'1 tint)
    (Scall None
      (Evar _clear (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                     cc_default))
      ((Etempvar _v (tptr (Tstruct _view noattr))) :: nil))
    Sskip))
|}.

Definition f_replace := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct _view noattr))) :: (_p, (tptr tschar)) ::
                nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _clear (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                   cc_default))
    ((Etempvar _v (tptr (Tstruct _view noattr))) :: nil))
  (Scall None
    (Evar _borrow (Tfunction
                    ((tptr (Tstruct _view noattr)) :: (tptr tschar) :: nil)
                    tvoid cc_default))
    ((Etempvar _v (tptr (Tstruct _view noattr))) ::
     (Etempvar _p (tptr tschar)) :: nil)))
|}.

Definition f_always := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct _view noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
  ((Efield
     (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
       (Tstruct _view noattr)) _data (tptr tschar)) :: nil))
|}.

Definition f_keeps_flag := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct _view noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sifthenelse (Efield
                 (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
                   (Tstruct _view noattr)) _owns tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield
         (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
           (Tstruct _view noattr)) _data (tptr tschar)) :: nil))
    Sskip)
  (Sassign
    (Efield
      (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
        (Tstruct _view noattr)) _data (tptr tschar))
    (Econst_int (Int.repr 0) tint)))
|}.

Definition f_wrong_way := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct _view noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sifthenelse (Eunop Onotbool
               (Efield
                 (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
                   (Tstruct _view noattr)) _owns tint) tint)
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Efield
       (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
         (Tstruct _view noattr)) _data (tptr tschar)) :: nil))
  Sskip)
|}.

Definition f_calls_itself := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct _view noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sifthenelse (Etempvar _n tint)
  (Scall None
    (Evar _calls_itself (Tfunction
                          ((tptr (Tstruct _view noattr)) :: tint :: nil)
                          tvoid cc_default))
    ((Etempvar _v (tptr (Tstruct _view noattr))) ::
     (Ebinop Osub (Etempvar _n tint) (Econst_int (Int.repr 1) tint) tint) ::
     nil))
  (Sifthenelse (Efield
                 (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
                   (Tstruct _view noattr)) _owns tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield
         (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
           (Tstruct _view noattr)) _data (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_in_loop := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct _view noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Sloop
  (Ssequence
    (Ssequence
      (Ssequence
        (Sset _t'1 (Etempvar _n tint))
        (Sset _n
          (Ebinop Osub (Etempvar _t'1 tint) (Econst_int (Int.repr 1) tint)
            tint)))
      (Sifthenelse (Etempvar _t'1 tint) Sskip Sbreak))
    (Sifthenelse (Efield
                   (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
                     (Tstruct _view noattr)) _owns tint)
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield
             (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
               (Tstruct _view noattr)) _data (tptr tschar)) :: nil))
        (Sreturn None))
      Sskip))
  Sskip)
|}.

Definition f_ok_own := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct _view noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _own (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                 cc_default))
    ((Eaddrof (Evar _v (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     nil))
  (Scall None
    (Evar _drop (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                  cc_default))
    ((Eaddrof (Evar _v (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     nil)))
|}.

Definition f_ok_borrowed := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct _view noattr)) :: (_b, (tarray tschar 4)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _borrow (Tfunction
                    ((tptr (Tstruct _view noattr)) :: (tptr tschar) :: nil)
                    tvoid cc_default))
    ((Eaddrof (Evar _v (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     (Evar _b (tarray tschar 4)) :: nil))
  (Scall None
    (Evar _drop (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                  cc_default))
    ((Eaddrof (Evar _v (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     nil)))
|}.

Definition f_ok_either := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_v, (Tstruct _view noattr)) :: (_b, (tarray tschar 4)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sifthenelse (Etempvar _n tint)
    (Scall None
      (Evar _own (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                   cc_default))
      ((Eaddrof (Evar _v (Tstruct _view noattr))
         (tptr (Tstruct _view noattr))) :: nil))
    (Scall None
      (Evar _borrow (Tfunction
                      ((tptr (Tstruct _view noattr)) :: (tptr tschar) :: nil)
                      tvoid cc_default))
      ((Eaddrof (Evar _v (Tstruct _view noattr))
         (tptr (Tstruct _view noattr))) :: (Evar _b (tarray tschar 4)) ::
       nil)))
  (Scall None
    (Evar _clear (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                   cc_default))
    ((Eaddrof (Evar _v (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     nil)))
|}.

Definition f_ok_later := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_v, (Tstruct _view noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _none (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                  cc_default))
    ((Eaddrof (Evar _v (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     nil))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 4) tint) :: nil))
          (Sassign
            (Efield (Evar _v (Tstruct _view noattr)) _data (tptr tschar))
            (Etempvar _t'1 (tptr tvoid))))
        (Sassign (Efield (Evar _v (Tstruct _view noattr)) _owns tint)
          (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Scall None
      (Evar _early (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                     cc_default))
      ((Eaddrof (Evar _v (Tstruct _view noattr))
         (tptr (Tstruct _view noattr))) :: nil))))
|}.

Definition f_ok_twice := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_v, (Tstruct _view noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _none (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                  cc_default))
    ((Eaddrof (Evar _v (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     nil))
  (Ssequence
    (Sifthenelse (Etempvar _n tint)
      (Scall None
        (Evar _own (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                     cc_default))
        ((Eaddrof (Evar _v (Tstruct _view noattr))
           (tptr (Tstruct _view noattr))) :: nil))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _clear (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                       cc_default))
        ((Eaddrof (Evar _v (Tstruct _view noattr))
           (tptr (Tstruct _view noattr))) :: nil))
      (Scall None
        (Evar _clear (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                       cc_default))
        ((Eaddrof (Evar _v (Tstruct _view noattr))
           (tptr (Tstruct _view noattr))) :: nil)))))
|}.

Definition f_ok_given := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct _view noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 4) tint) :: nil))
    (Scall None
      (Evar _set (Tfunction
                   ((tptr (Tstruct _view noattr)) :: (tptr tschar) :: tint ::
                    nil) tvoid cc_default))
      ((Eaddrof (Evar _v (Tstruct _view noattr))
         (tptr (Tstruct _view noattr))) :: (Etempvar _t'1 (tptr tvoid)) ::
       (Econst_int (Int.repr 1) tint) :: nil)))
  (Scall None
    (Evar _drop (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                  cc_default))
    ((Eaddrof (Evar _v (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     nil)))
|}.

Definition f_ok_replaced := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct _view noattr)) :: (_b, (tarray tschar 4)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _own (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                 cc_default))
    ((Eaddrof (Evar _v (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     nil))
  (Ssequence
    (Scall None
      (Evar _replace (Tfunction
                       ((tptr (Tstruct _view noattr)) :: (tptr tschar) ::
                        nil) tvoid cc_default))
      ((Eaddrof (Evar _v (Tstruct _view noattr))
         (tptr (Tstruct _view noattr))) :: (Evar _b (tarray tschar 4)) ::
       nil))
    (Scall None
      (Evar _drop (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                    cc_default))
      ((Eaddrof (Evar _v (Tstruct _view noattr))
         (tptr (Tstruct _view noattr))) :: nil))))
|}.

Definition f_bad_twice := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct _view noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _own (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                 cc_default))
    ((Eaddrof (Evar _v (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     nil))
  (Ssequence
    (Scall None
      (Evar _drop (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                    cc_default))
      ((Eaddrof (Evar _v (Tstruct _view noattr))
         (tptr (Tstruct _view noattr))) :: nil))
    (Scall None
      (Evar _drop (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                    cc_default))
      ((Eaddrof (Evar _v (Tstruct _view noattr))
         (tptr (Tstruct _view noattr))) :: nil))))
|}.

Definition f_bad_flag := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct _view noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _own (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                 cc_default))
    ((Eaddrof (Evar _v (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     nil))
  (Ssequence
    (Scall None
      (Evar _drop (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                    cc_default))
      ((Eaddrof (Evar _v (Tstruct _view noattr))
         (tptr (Tstruct _view noattr))) :: nil))
    (Sifthenelse (Efield (Evar _v (Tstruct _view noattr)) _owns tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield (Evar _v (Tstruct _view noattr)) _data (tptr tschar)) ::
         nil))
      Sskip)))
|}.

Definition f_bad_use := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct _view noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _own (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                 cc_default))
    ((Eaddrof (Evar _v (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     nil))
  (Ssequence
    (Scall None
      (Evar _drop (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                    cc_default))
      ((Eaddrof (Evar _v (Tstruct _view noattr))
         (tptr (Tstruct _view noattr))) :: nil))
    (Sassign
      (Ederef (Efield (Evar _v (Tstruct _view noattr)) _data (tptr tschar))
        tschar) (Econst_int (Int.repr 1) tint))))
|}.

Definition f_bad_always := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct _view noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _own (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                 cc_default))
    ((Eaddrof (Evar _v (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     nil))
  (Ssequence
    (Scall None
      (Evar _always (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                      cc_default))
      ((Eaddrof (Evar _v (Tstruct _view noattr))
         (tptr (Tstruct _view noattr))) :: nil))
    (Scall None
      (Evar _clear (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                     cc_default))
      ((Eaddrof (Evar _v (Tstruct _view noattr))
         (tptr (Tstruct _view noattr))) :: nil))))
|}.

Definition f_no_itself := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_v, (Tstruct _view noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _own (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                 cc_default))
    ((Eaddrof (Evar _v (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     nil))
  (Scall None
    (Evar _calls_itself (Tfunction
                          ((tptr (Tstruct _view noattr)) :: tint :: nil)
                          tvoid cc_default))
    ((Eaddrof (Evar _v (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     (Etempvar _n tint) :: nil)))
|}.

Definition f_no_loop := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_v, (Tstruct _view noattr)) :: nil);
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _own (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                 cc_default))
    ((Eaddrof (Evar _v (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     nil))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 0) tint) tint)
      (Sset _t'1 (Ecast (Etempvar _n tint) tint))
      (Sset _t'1 (Ecast (Econst_int (Int.repr 1) tint) tint)))
    (Scall None
      (Evar _in_loop (Tfunction
                       ((tptr (Tstruct _view noattr)) :: tint :: nil) tvoid
                       cc_default))
      ((Eaddrof (Evar _v (Tstruct _view noattr))
         (tptr (Tstruct _view noattr))) :: (Etempvar _t'1 tint) :: nil))))
|}.

Definition f_no_leak := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_v, (Tstruct _view noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _none (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                  cc_default))
    ((Eaddrof (Evar _v (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     nil))
  (Ssequence
    (Sifthenelse (Etempvar _n tint)
      (Scall None
        (Evar _own (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                     cc_default))
        ((Eaddrof (Evar _v (Tstruct _view noattr))
           (tptr (Tstruct _view noattr))) :: nil))
      Sskip)
    (Scall None
      (Evar _asks (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                    cc_default))
      ((Eaddrof (Evar _v (Tstruct _view noattr))
         (tptr (Tstruct _view noattr))) :: nil))))
|}.

Definition f_leaks_given := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct _view noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 4) tint) :: nil))
    (Scall None
      (Evar _set (Tfunction
                   ((tptr (Tstruct _view noattr)) :: (tptr tschar) :: tint ::
                    nil) tvoid cc_default))
      ((Eaddrof (Evar _v (Tstruct _view noattr))
         (tptr (Tstruct _view noattr))) :: (Etempvar _t'1 (tptr tvoid)) ::
       (Econst_int (Int.repr 0) tint) :: nil)))
  (Scall None
    (Evar _drop (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                  cc_default))
    ((Eaddrof (Evar _v (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     nil)))
|}.

Definition f_leaks_wrong_way := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct _view noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _own (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                 cc_default))
    ((Eaddrof (Evar _v (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     nil))
  (Scall None
    (Evar _wrong_way (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                       cc_default))
    ((Eaddrof (Evar _v (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     nil)))
|}.

Definition f_leaks_lost := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_v, (Tstruct _view noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _own (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                 cc_default))
    ((Eaddrof (Evar _v (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     nil))
  (Ssequence
    (Sifthenelse (Etempvar _n tint)
      (Scall None
        (Evar _none (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                      cc_default))
        ((Eaddrof (Evar _v (Tstruct _view noattr))
           (tptr (Tstruct _view noattr))) :: nil))
      Sskip)
    (Scall None
      (Evar _clear (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                     cc_default))
      ((Eaddrof (Evar _v (Tstruct _view noattr))
         (tptr (Tstruct _view noattr))) :: nil))))
|}.

Definition f_leaks_kept := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct _view noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _own (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                 cc_default))
    ((Eaddrof (Evar _v (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     nil))
  (Ssequence
    (Scall None
      (Evar _own (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                   cc_default))
      ((Eaddrof (Evar _v (Tstruct _view noattr))
         (tptr (Tstruct _view noattr))) :: nil))
    (Scall None
      (Evar _keeps_flag (Tfunction ((tptr (Tstruct _view noattr)) :: nil)
                          tvoid cc_default))
      ((Eaddrof (Evar _v (Tstruct _view noattr))
         (tptr (Tstruct _view noattr))) :: nil))))
|}.

Definition f_main := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None (Evar _ok_own (Tfunction nil tvoid cc_default)) nil)
    (Ssequence
      (Scall None (Evar _ok_borrowed (Tfunction nil tvoid cc_default)) nil)
      (Ssequence
        (Scall None
          (Evar _ok_either (Tfunction (tint :: nil) tvoid cc_default))
          ((Econst_int (Int.repr 1) tint) :: nil))
        (Ssequence
          (Scall None
            (Evar _ok_later (Tfunction (tint :: nil) tvoid cc_default))
            ((Econst_int (Int.repr 3) tint) :: nil))
          (Ssequence
            (Scall None
              (Evar _ok_twice (Tfunction (tint :: nil) tvoid cc_default))
              ((Econst_int (Int.repr 1) tint) :: nil))
            (Ssequence
              (Scall None
                (Evar _no_leak (Tfunction (tint :: nil) tvoid cc_default))
                ((Econst_int (Int.repr 0) tint) :: nil))
              (Ssequence
                (Scall None (Evar _ok_given (Tfunction nil tvoid cc_default))
                  nil)
                (Ssequence
                  (Scall None
                    (Evar _ok_replaced (Tfunction nil tvoid cc_default)) nil)
                  (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition composites : list composite_definition :=
(Composite _view Struct
   (Member_plain _data (tptr tschar) :: Member_plain _owns tint :: nil)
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
 (_none, Gfun(Internal f_none)) :: (_own, Gfun(Internal f_own)) ::
 (_borrow, Gfun(Internal f_borrow)) :: (_set, Gfun(Internal f_set)) ::
 (_is_owned, Gfun(Internal f_is_owned)) :: (_drop, Gfun(Internal f_drop)) ::
 (_clear, Gfun(Internal f_clear)) :: (_early, Gfun(Internal f_early)) ::
 (_asks, Gfun(Internal f_asks)) :: (_replace, Gfun(Internal f_replace)) ::
 (_always, Gfun(Internal f_always)) ::
 (_keeps_flag, Gfun(Internal f_keeps_flag)) ::
 (_wrong_way, Gfun(Internal f_wrong_way)) ::
 (_calls_itself, Gfun(Internal f_calls_itself)) ::
 (_in_loop, Gfun(Internal f_in_loop)) ::
 (_ok_own, Gfun(Internal f_ok_own)) ::
 (_ok_borrowed, Gfun(Internal f_ok_borrowed)) ::
 (_ok_either, Gfun(Internal f_ok_either)) ::
 (_ok_later, Gfun(Internal f_ok_later)) ::
 (_ok_twice, Gfun(Internal f_ok_twice)) ::
 (_ok_given, Gfun(Internal f_ok_given)) ::
 (_ok_replaced, Gfun(Internal f_ok_replaced)) ::
 (_bad_twice, Gfun(Internal f_bad_twice)) ::
 (_bad_flag, Gfun(Internal f_bad_flag)) ::
 (_bad_use, Gfun(Internal f_bad_use)) ::
 (_bad_always, Gfun(Internal f_bad_always)) ::
 (_no_itself, Gfun(Internal f_no_itself)) ::
 (_no_loop, Gfun(Internal f_no_loop)) ::
 (_no_leak, Gfun(Internal f_no_leak)) ::
 (_leaks_given, Gfun(Internal f_leaks_given)) ::
 (_leaks_wrong_way, Gfun(Internal f_leaks_wrong_way)) ::
 (_leaks_lost, Gfun(Internal f_leaks_lost)) ::
 (_leaks_kept, Gfun(Internal f_leaks_kept)) ::
 (_main, Gfun(Internal f_main)) :: nil).

Definition public_idents : list ident :=
(_main :: _leaks_kept :: _leaks_lost :: _leaks_wrong_way :: _leaks_given ::
 _no_leak :: _no_loop :: _no_itself :: _bad_always :: _bad_use ::
 _bad_flag :: _bad_twice :: _ok_replaced :: _ok_given :: _ok_twice ::
 _ok_later :: _ok_either :: _ok_borrowed :: _ok_own :: _free :: _malloc ::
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


