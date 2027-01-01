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
  Definition source_file := "copied_flags.c".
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
Definition _bad_flag : ident := $"bad_flag".
Definition _bad_keep : ident := $"bad_keep".
Definition _data : ident := $"data".
Definition _drop : ident := $"drop".
Definition _drop_both : ident := $"drop_both".
Definition _drop_keep : ident := $"drop_keep".
Definition _drop_return : ident := $"drop_return".
Definition _free : ident := $"free".
Definition _leak_again : ident := $"leak_again".
Definition _leak_flag : ident := $"leak_flag".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _n : ident := $"n".
Definition _ok_both : ident := $"ok_both".
Definition _ok_either : ident := $"ok_either".
Definition _ok_keep : ident := $"ok_keep".
Definition _ok_own : ident := $"ok_own".
Definition _ok_return : ident := $"ok_return".
Definition _ok_twice : ident := $"ok_twice".
Definition _owns : ident := $"owns".
Definition _p : ident := $"p".
Definition _q : ident := $"q".
Definition _set : ident := $"set".
Definition _u : ident := $"u".
Definition _v : ident := $"v".
Definition _view : ident := $"view".
Definition _w : ident := $"w".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.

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

Definition f_drop := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct _view noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_q, (tptr tschar)) :: (_w, tint) :: nil);
  fn_body :=
(Ssequence
  (Sset _q
    (Efield
      (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
        (Tstruct _view noattr)) _data (tptr tschar)))
  (Ssequence
    (Sset _w
      (Efield
        (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
          (Tstruct _view noattr)) _owns tint))
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
            (Tstruct _view noattr)) _owns tint)
        (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
              (Tstruct _view noattr)) _data (tptr tschar))
          (Econst_int (Int.repr 0) tint))
        (Sifthenelse (Etempvar _w tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _q (tptr tschar)) :: nil))
          Sskip)))))
|}.

Definition f_drop_both := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct _view noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Sifthenelse (Efield
                   (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
                     (Tstruct _view noattr)) _data (tptr tschar))
      (Sset _t'1
        (Ecast
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
              (Tstruct _view noattr)) _owns tint) tbool))
      (Sset _t'1 (Econst_int (Int.repr 0) tint)))
    (Sifthenelse (Etempvar _t'1 tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield
           (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
             (Tstruct _view noattr)) _data (tptr tschar)) :: nil))
      Sskip))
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

Definition f_drop_return := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct _view noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_w, tint) :: (_u, tint) :: nil);
  fn_body :=
(Ssequence
  (Sset _w
    (Ebinop One
      (Efield
        (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
          (Tstruct _view noattr)) _owns tint) (Econst_int (Int.repr 0) tint)
      tint))
  (Ssequence
    (Sset _u (Etempvar _w tint))
    (Ssequence
      (Sifthenelse (Eunop Onotbool (Etempvar _u tint) tint)
        (Sreturn None)
        Sskip)
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield
             (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
               (Tstruct _view noattr)) _data (tptr tschar)) :: nil))
        (Sassign
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
              (Tstruct _view noattr)) _owns tint)
          (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_drop_keep := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct _view noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_q, (tptr tschar)) :: (_w, tint) :: nil);
  fn_body :=
(Ssequence
  (Sset _q
    (Efield
      (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
        (Tstruct _view noattr)) _data (tptr tschar)))
  (Ssequence
    (Sset _w
      (Efield
        (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
          (Tstruct _view noattr)) _owns tint))
    (Sifthenelse (Etempvar _w tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _q (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_ok_own := {|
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

Definition f_ok_either := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_v, (Tstruct _view noattr)) :: (_b, (tarray tschar 4)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 2) tint)
                 tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 4) tint) :: nil))
      (Scall None
        (Evar _set (Tfunction
                     ((tptr (Tstruct _view noattr)) :: (tptr tschar) ::
                      tint :: nil) tvoid cc_default))
        ((Eaddrof (Evar _v (Tstruct _view noattr))
           (tptr (Tstruct _view noattr))) :: (Etempvar _t'1 (tptr tvoid)) ::
         (Econst_int (Int.repr 1) tint) :: nil)))
    (Scall None
      (Evar _set (Tfunction
                   ((tptr (Tstruct _view noattr)) :: (tptr tschar) :: tint ::
                    nil) tvoid cc_default))
      ((Eaddrof (Evar _v (Tstruct _view noattr))
         (tptr (Tstruct _view noattr))) :: (Evar _b (tarray tschar 4)) ::
       (Econst_int (Int.repr 0) tint) :: nil)))
  (Scall None
    (Evar _drop (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                  cc_default))
    ((Eaddrof (Evar _v (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     nil)))
|}.

Definition f_ok_twice := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_v, (Tstruct _view noattr)) :: (_b, (tarray tschar 4)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 2) tint)
                 tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 4) tint) :: nil))
      (Scall None
        (Evar _set (Tfunction
                     ((tptr (Tstruct _view noattr)) :: (tptr tschar) ::
                      tint :: nil) tvoid cc_default))
        ((Eaddrof (Evar _v (Tstruct _view noattr))
           (tptr (Tstruct _view noattr))) :: (Etempvar _t'1 (tptr tvoid)) ::
         (Econst_int (Int.repr 1) tint) :: nil)))
    (Scall None
      (Evar _set (Tfunction
                   ((tptr (Tstruct _view noattr)) :: (tptr tschar) :: tint ::
                    nil) tvoid cc_default))
      ((Eaddrof (Evar _v (Tstruct _view noattr))
         (tptr (Tstruct _view noattr))) :: (Evar _b (tarray tschar 4)) ::
       (Econst_int (Int.repr 0) tint) :: nil)))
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

Definition f_ok_both := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_v, (Tstruct _view noattr)) :: (_b, (tarray tschar 4)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 2) tint)
                 tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 4) tint) :: nil))
      (Scall None
        (Evar _set (Tfunction
                     ((tptr (Tstruct _view noattr)) :: (tptr tschar) ::
                      tint :: nil) tvoid cc_default))
        ((Eaddrof (Evar _v (Tstruct _view noattr))
           (tptr (Tstruct _view noattr))) :: (Etempvar _t'1 (tptr tvoid)) ::
         (Econst_int (Int.repr 1) tint) :: nil)))
    (Scall None
      (Evar _set (Tfunction
                   ((tptr (Tstruct _view noattr)) :: (tptr tschar) :: tint ::
                    nil) tvoid cc_default))
      ((Eaddrof (Evar _v (Tstruct _view noattr))
         (tptr (Tstruct _view noattr))) :: (Evar _b (tarray tschar 4)) ::
       (Econst_int (Int.repr 0) tint) :: nil)))
  (Scall None
    (Evar _drop_both (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                       cc_default))
    ((Eaddrof (Evar _v (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     nil)))
|}.

Definition f_ok_return := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_v, (Tstruct _view noattr)) :: (_b, (tarray tschar 4)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 2) tint)
                 tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 4) tint) :: nil))
      (Scall None
        (Evar _set (Tfunction
                     ((tptr (Tstruct _view noattr)) :: (tptr tschar) ::
                      tint :: nil) tvoid cc_default))
        ((Eaddrof (Evar _v (Tstruct _view noattr))
           (tptr (Tstruct _view noattr))) :: (Etempvar _t'1 (tptr tvoid)) ::
         (Econst_int (Int.repr 1) tint) :: nil)))
    (Scall None
      (Evar _set (Tfunction
                   ((tptr (Tstruct _view noattr)) :: (tptr tschar) :: tint ::
                    nil) tvoid cc_default))
      ((Eaddrof (Evar _v (Tstruct _view noattr))
         (tptr (Tstruct _view noattr))) :: (Evar _b (tarray tschar 4)) ::
       (Econst_int (Int.repr 0) tint) :: nil)))
  (Ssequence
    (Scall None
      (Evar _drop_return (Tfunction ((tptr (Tstruct _view noattr)) :: nil)
                           tvoid cc_default))
      ((Eaddrof (Evar _v (Tstruct _view noattr))
         (tptr (Tstruct _view noattr))) :: nil))
    (Scall None
      (Evar _drop_return (Tfunction ((tptr (Tstruct _view noattr)) :: nil)
                           tvoid cc_default))
      ((Eaddrof (Evar _v (Tstruct _view noattr))
         (tptr (Tstruct _view noattr))) :: nil))))
|}.

Definition f_ok_keep := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_v, (Tstruct _view noattr)) :: (_b, (tarray tschar 4)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 2) tint)
                 tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 4) tint) :: nil))
      (Scall None
        (Evar _set (Tfunction
                     ((tptr (Tstruct _view noattr)) :: (tptr tschar) ::
                      tint :: nil) tvoid cc_default))
        ((Eaddrof (Evar _v (Tstruct _view noattr))
           (tptr (Tstruct _view noattr))) :: (Etempvar _t'1 (tptr tvoid)) ::
         (Econst_int (Int.repr 1) tint) :: nil)))
    (Scall None
      (Evar _set (Tfunction
                   ((tptr (Tstruct _view noattr)) :: (tptr tschar) :: tint ::
                    nil) tvoid cc_default))
      ((Eaddrof (Evar _v (Tstruct _view noattr))
         (tptr (Tstruct _view noattr))) :: (Evar _b (tarray tschar 4)) ::
       (Econst_int (Int.repr 0) tint) :: nil)))
  (Scall None
    (Evar _drop_keep (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                       cc_default))
    ((Eaddrof (Evar _v (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     nil)))
|}.

Definition f_bad_keep := {|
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
  (Ssequence
    (Scall None
      (Evar _drop_keep (Tfunction ((tptr (Tstruct _view noattr)) :: nil)
                         tvoid cc_default))
      ((Eaddrof (Evar _v (Tstruct _view noattr))
         (tptr (Tstruct _view noattr))) :: nil))
    (Scall None
      (Evar _drop_keep (Tfunction ((tptr (Tstruct _view noattr)) :: nil)
                         tvoid cc_default))
      ((Eaddrof (Evar _v (Tstruct _view noattr))
         (tptr (Tstruct _view noattr))) :: nil))))
|}.

Definition f_bad_flag := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct _view noattr)) :: (_b, (tarray tschar 4)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _set (Tfunction
                 ((tptr (Tstruct _view noattr)) :: (tptr tschar) :: tint ::
                  nil) tvoid cc_default))
    ((Eaddrof (Evar _v (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     (Evar _b (tarray tschar 4)) :: (Econst_int (Int.repr 0) tint) :: nil))
  (Ssequence
    (Sassign (Efield (Evar _v (Tstruct _view noattr)) _owns tint)
      (Econst_int (Int.repr 1) tint))
    (Scall None
      (Evar _drop (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                    cc_default))
      ((Eaddrof (Evar _v (Tstruct _view noattr))
         (tptr (Tstruct _view noattr))) :: nil))))
|}.

Definition f_leak_flag := {|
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
  (Ssequence
    (Sassign (Efield (Evar _v (Tstruct _view noattr)) _owns tint)
      (Econst_int (Int.repr 0) tint))
    (Scall None
      (Evar _drop (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                    cc_default))
      ((Eaddrof (Evar _v (Tstruct _view noattr))
         (tptr (Tstruct _view noattr))) :: nil))))
|}.

Definition f_leak_again := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct _view noattr)) :: nil);
  fn_temps := ((_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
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
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 4) tint) :: nil))
      (Scall None
        (Evar _set (Tfunction
                     ((tptr (Tstruct _view noattr)) :: (tptr tschar) ::
                      tint :: nil) tvoid cc_default))
        ((Eaddrof (Evar _v (Tstruct _view noattr))
           (tptr (Tstruct _view noattr))) :: (Etempvar _t'2 (tptr tvoid)) ::
         (Econst_int (Int.repr 1) tint) :: nil)))
    (Scall None
      (Evar _drop (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                    cc_default))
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
      (Scall None
        (Evar _ok_either (Tfunction (tint :: nil) tvoid cc_default))
        ((Econst_int (Int.repr 3) tint) :: nil))
      (Ssequence
        (Scall None
          (Evar _ok_twice (Tfunction (tint :: nil) tvoid cc_default))
          ((Econst_int (Int.repr 3) tint) :: nil))
        (Ssequence
          (Scall None
            (Evar _ok_both (Tfunction (tint :: nil) tvoid cc_default))
            ((Econst_int (Int.repr 1) tint) :: nil))
          (Ssequence
            (Scall None
              (Evar _ok_return (Tfunction (tint :: nil) tvoid cc_default))
              ((Econst_int (Int.repr 3) tint) :: nil))
            (Ssequence
              (Scall None
                (Evar _ok_keep (Tfunction (tint :: nil) tvoid cc_default))
                ((Econst_int (Int.repr 3) tint) :: nil))
              (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))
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
 (_set, Gfun(Internal f_set)) :: (_drop, Gfun(Internal f_drop)) ::
 (_drop_both, Gfun(Internal f_drop_both)) ::
 (_drop_return, Gfun(Internal f_drop_return)) ::
 (_drop_keep, Gfun(Internal f_drop_keep)) ::
 (_ok_own, Gfun(Internal f_ok_own)) ::
 (_ok_either, Gfun(Internal f_ok_either)) ::
 (_ok_twice, Gfun(Internal f_ok_twice)) ::
 (_ok_both, Gfun(Internal f_ok_both)) ::
 (_ok_return, Gfun(Internal f_ok_return)) ::
 (_ok_keep, Gfun(Internal f_ok_keep)) ::
 (_bad_keep, Gfun(Internal f_bad_keep)) ::
 (_bad_flag, Gfun(Internal f_bad_flag)) ::
 (_leak_flag, Gfun(Internal f_leak_flag)) ::
 (_leak_again, Gfun(Internal f_leak_again)) ::
 (_main, Gfun(Internal f_main)) :: nil).

Definition public_idents : list ident :=
(_main :: _leak_again :: _leak_flag :: _bad_flag :: _bad_keep :: _ok_keep ::
 _ok_return :: _ok_both :: _ok_twice :: _ok_either :: _ok_own ::
 _drop_keep :: _drop_return :: _drop_both :: _drop :: _set :: _free ::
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


