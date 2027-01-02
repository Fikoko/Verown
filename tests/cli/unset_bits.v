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
  Definition source_file := "unset_bits.c".
  Definition normalized := false.
End Info.

Definition empty_ident : ident := $"".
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
Definition _bad_bool : ident := $"bad_bool".
Definition _bad_copy : ident := $"bad_copy".
Definition _bad_drop : ident := $"bad_drop".
Definition _bad_flag : ident := $"bad_flag".
Definition _bad_inner : ident := $"bad_inner".
Definition _bad_mark : ident := $"bad_mark".
Definition _bad_next : ident := $"bad_next".
Definition _bad_or : ident := $"bad_or".
Definition _bad_plain : ident := $"bad_plain".
Definition _bad_pointer : ident := $"bad_pointer".
Definition _bad_says : ident := $"bad_says".
Definition _bad_some : ident := $"bad_some".
Definition _bad_take : ident := $"bad_take".
Definition _both : ident := $"both".
Definition _d : ident := $"d".
Definition _dirty : ident := $"dirty".
Definition _drop : ident := $"drop".
Definition _free : ident := $"free".
Definition _g : ident := $"g".
Definition _h : ident := $"h".
Definition _in : ident := $"in".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _mark : ident := $"mark".
Definition _memset : ident := $"memset".
Definition _n : ident := $"n".
Definition _none : ident := $"none".
Definition _ok_all : ident := $"ok_all".
Definition _ok_both : ident := $"ok_both".
Definition _ok_copy : ident := $"ok_copy".
Definition _ok_drop : ident := $"ok_drop".
Definition _ok_mark : ident := $"ok_mark".
Definition _ok_memset : ident := $"ok_memset".
Definition _ok_none : ident := $"ok_none".
Definition _ok_says : ident := $"ok_says".
Definition _ok_set : ident := $"ok_set".
Definition _ok_small : ident := $"ok_small".
Definition _ok_union : ident := $"ok_union".
Definition _outer : ident := $"outer".
Definition _owns : ident := $"owns".
Definition _small : ident := $"small".
Definition _t : ident := $"t".
Definition _take : ident := $"take".
Definition _u : ident := $"u".
Definition _v : ident := $"v".
Definition _view : ident := $"view".
Definition _w : ident := $"w".
Definition _x : ident := $"x".
Definition _y : ident := $"y".
Definition _z : ident := $"z".
Definition _t'1 : ident := 128%positive.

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
         (Tstruct _view noattr)) _d (tptr tschar)) :: nil))
  Sskip)
|}.

Definition f_mark := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct _view noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sassign
  (Efield
    (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
      (Tstruct _view noattr)) _owns tint) (Econst_int (Int.repr 1) tint))
|}.

Definition f_take := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct _view noattr))) :: (_d, (tptr tschar)) ::
                nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign
    (Efield
      (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
        (Tstruct _view noattr)) _d (tptr tschar))
    (Etempvar _d (tptr tschar)))
  (Sassign
    (Efield
      (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
        (Tstruct _view noattr)) _owns tint) (Econst_int (Int.repr 1) tint)))
|}.

Definition f_none := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct _view noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sassign
  (Efield
    (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
      (Tstruct _view noattr)) _owns tint) (Econst_int (Int.repr 0) tint))
|}.

Definition f_ok_set := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Etempvar _n tulong) :: nil))
          (Sassign (Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar))
            (Etempvar _t'1 (tptr tvoid))))
        (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
          (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sifthenelse (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar)) :: nil))
        Sskip)
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_ok_both := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _view noattr)) _dirty tint)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                     (Econst_int (Int.repr 2) tint) tint)
        (Ssequence
          (Ssequence
            (Scall (Some _t'1)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default)) ((Etempvar _n tulong) :: nil))
            (Sassign
              (Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar))
              (Etempvar _t'1 (tptr tvoid))))
          (Ssequence
            (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
              (Econst_int (Int.repr 1) tint))
            (Sassign (Efield (Evar _h (Tstruct _view noattr)) _dirty tint)
              (Econst_int (Int.repr 1) tint))))
        Sskip)
      (Ssequence
        (Sifthenelse (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar)) ::
             nil))
          Sskip)
        (Sreturn (Some (Efield (Evar _h (Tstruct _view noattr)) _dirty tint)))))))
|}.

Definition f_ok_all := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
    (Econst_int (Int.repr 1) tint))
  (Ssequence
    (Sassign (Efield (Evar _h (Tstruct _view noattr)) _dirty tint)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sassign (Efield (Evar _h (Tstruct _view noattr)) _b tbool)
        (Econst_int (Int.repr 1) tint))
      (Ssequence
        (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
          (Ebinop Oor (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
            (Efield (Evar _h (Tstruct _view noattr)) _dirty tint) tint))
        (Sreturn (Some (Ebinop Oadd
                         (Efield (Evar _h (Tstruct _view noattr)) _b tbool)
                         (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
                         tint)))))))
|}.

Definition f_ok_memset := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                    (tptr tvoid) cc_default))
    ((Eaddrof (Evar _h (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     (Econst_int (Int.repr 0) tint) ::
     (Esizeof (Tstruct _view noattr) tulong) :: nil))
  (Sreturn (Some (Efield (Evar _h (Tstruct _view noattr)) _owns tint))))
|}.

Definition f_ok_copy := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_h, (Tstruct _view noattr)) :: (_g, (Tstruct _view noattr)) ::
              nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
    (Econst_int (Int.repr 1) tint))
  (Ssequence
    (Sassign (Efield (Evar _h (Tstruct _view noattr)) _w tint)
      (Econst_int (Int.repr 2) tint))
    (Ssequence
      (Sassign (Evar _g (Tstruct _view noattr))
        (Evar _h (Tstruct _view noattr)))
      (Sreturn (Some (Ebinop Oadd
                       (Efield (Evar _g (Tstruct _view noattr)) _owns tint)
                       (Efield (Evar _g (Tstruct _view noattr)) _w tint)
                       tint))))))
|}.

Definition f_ok_mark := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _mark (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                  cc_default))
    ((Eaddrof (Evar _h (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     nil))
  (Sreturn (Some (Efield (Evar _h (Tstruct _view noattr)) _owns tint))))
|}.

Definition f_ok_drop := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Etempvar _n tulong) :: nil))
        (Scall None
          (Evar _take (Tfunction
                        ((tptr (Tstruct _view noattr)) :: (tptr tschar) ::
                         nil) tvoid cc_default))
          ((Eaddrof (Evar _h (Tstruct _view noattr))
             (tptr (Tstruct _view noattr))) ::
           (Etempvar _t'1 (tptr tvoid)) :: nil)))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _drop (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                      cc_default))
        ((Eaddrof (Evar _h (Tstruct _view noattr))
           (tptr (Tstruct _view noattr))) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_ok_none := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _none (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                  cc_default))
    ((Eaddrof (Evar _h (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     nil))
  (Ssequence
    (Scall None
      (Evar _drop (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                    cc_default))
      ((Eaddrof (Evar _h (Tstruct _view noattr))
         (tptr (Tstruct _view noattr))) :: nil))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_ok_union := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_u, (Tunion _both noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _u (Tunion _both noattr)) _y tint)
    (Econst_int (Int.repr 2) tint))
  (Sreturn (Some (Efield (Evar _u (Tunion _both noattr)) _x tint))))
|}.

Definition f_ok_says := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := ((_t, tint) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
          (Econst_int (Int.repr 1) tint))
        (Sset _t (Etempvar _n tint)))
      Sskip)
    (Ssequence
      (Sifthenelse (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
        (Sreturn (Some (Etempvar _t tint)))
        Sskip)
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_ok_small := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := ((_t, tint) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _view noattr)) _small tint)
    (Econst_int (Int.repr 7) tint))
  (Ssequence
    (Sifthenelse (Ebinop Oeq
                   (Efield (Evar _h (Tstruct _view noattr)) _small tint)
                   (Eunop Oneg (Econst_int (Int.repr 1) tint) tint) tint)
      (Sset _t (Etempvar _n tint))
      Sskip)
    (Sreturn (Some (Etempvar _t tint)))))
|}.

Definition f_bad_flag := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sifthenelse (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar)) :: nil))
    Sskip)
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition f_bad_some := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                 (Econst_int (Int.repr 2) tint) tint)
    (Ssequence
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Etempvar _n tulong) :: nil))
        (Sassign (Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar))
          (Etempvar _t'1 (tptr tvoid))))
      (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
        (Econst_int (Int.repr 1) tint)))
    Sskip)
  (Ssequence
    (Sifthenelse (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar)) :: nil))
      Sskip)
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_bad_next := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _view noattr)) _dirty tint)
    (Econst_int (Int.repr 1) tint))
  (Ssequence
    (Sifthenelse (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_bad_bool := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
    (Econst_int (Int.repr 1) tint))
  (Sreturn (Some (Efield (Evar _h (Tstruct _view noattr)) _b tbool))))
|}.

Definition f_bad_plain := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
    (Econst_int (Int.repr 1) tint))
  (Sreturn (Some (Efield (Evar _h (Tstruct _view noattr)) _w tint))))
|}.

Definition f_bad_or := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
    (Ebinop Oor (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
      (Econst_int (Int.repr 1) tint) tint))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition f_bad_inner := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_h, (Tstruct _outer noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign
    (Efield
      (Efield (Evar _h (Tstruct _outer noattr)) _in (Tstruct _view noattr))
      _owns tint) (Econst_int (Int.repr 1) tint))
  (Ssequence
    (Sassign (Efield (Evar _h (Tstruct _outer noattr)) _z tint)
      (Econst_int (Int.repr 2) tint))
    (Sreturn (Some (Efield
                     (Efield (Evar _h (Tstruct _outer noattr)) _in
                       (Tstruct _view noattr)) _dirty tint)))))
|}.

Definition f_bad_copy := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_h, (Tstruct _outer noattr)) ::
              (_g, (Tstruct _outer noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign
    (Efield
      (Efield (Evar _h (Tstruct _outer noattr)) _in (Tstruct _view noattr))
      _owns tint) (Econst_int (Int.repr 1) tint))
  (Ssequence
    (Sassign (Efield (Evar _h (Tstruct _outer noattr)) _z tint)
      (Econst_int (Int.repr 2) tint))
    (Ssequence
      (Sassign (Evar _g (Tstruct _outer noattr))
        (Evar _h (Tstruct _outer noattr)))
      (Sreturn (Some (Efield
                       (Efield (Evar _g (Tstruct _outer noattr)) _in
                         (Tstruct _view noattr)) _dirty tint))))))
|}.

Definition f_bad_drop := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar))
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Scall None
      (Evar _drop (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                    cc_default))
      ((Eaddrof (Evar _h (Tstruct _view noattr))
         (tptr (Tstruct _view noattr))) :: nil))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_bad_mark := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _mark (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                  cc_default))
    ((Eaddrof (Evar _h (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     nil))
  (Sreturn (Some (Efield (Evar _h (Tstruct _view noattr)) _dirty tint))))
|}.

Definition f_bad_says := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := ((_t, tint) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
          (Econst_int (Int.repr 1) tint))
        (Sset _t (Etempvar _n tint)))
      Sskip)
    (Ssequence
      (Sifthenelse (Eunop Onotbool
                     (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
                     tint)
        (Sreturn (Some (Etempvar _t tint)))
        Sskip)
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_bad_pointer := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
    (Econst_int (Int.repr 1) tint))
  (Ssequence
    (Sifthenelse (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar)) :: nil))
      Sskip)
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_bad_take := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
    (Ebinop Ogt (Etempvar _n tulong) (Econst_int (Int.repr 2) tint) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                   (Econst_int (Int.repr 3) tint) tint)
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Etempvar _n tulong) :: nil))
        (Sassign (Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar))
          (Etempvar _t'1 (tptr tvoid))))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar)) :: nil))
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
(Composite _view Struct
   (Member_plain _d (tptr tschar) ::
    Member_bitfield _owns I32 Unsigned noattr 1 false ::
    Member_bitfield _dirty I32 Unsigned noattr 1 false ::
    Member_plain _w tint ::
    Member_bitfield _b IBool Unsigned noattr 1 false ::
    Member_bitfield _small I32 Signed noattr 3 false :: nil)
   noattr ::
 Composite _outer Struct
   (Member_plain _v tint :: Member_plain _in (Tstruct _view noattr) ::
    Member_bitfield empty_ident I32 Unsigned noattr 3 true ::
    Member_bitfield _z I32 Signed noattr 3 false :: nil)
   noattr ::
 Composite _both Union
   (Member_bitfield _x I32 Unsigned noattr 3 false :: Member_plain _y tint ::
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
 (_memset,
   Gfun(External (EF_external "memset"
                   (mksignature (AST.Xptr :: AST.Xint :: AST.Xlong :: nil)
                     AST.Xptr cc_default))
     ((tptr tvoid) :: tint :: tulong :: nil) (tptr tvoid) cc_default)) ::
 (_drop, Gfun(Internal f_drop)) :: (_mark, Gfun(Internal f_mark)) ::
 (_take, Gfun(Internal f_take)) :: (_none, Gfun(Internal f_none)) ::
 (_ok_set, Gfun(Internal f_ok_set)) ::
 (_ok_both, Gfun(Internal f_ok_both)) ::
 (_ok_all, Gfun(Internal f_ok_all)) ::
 (_ok_memset, Gfun(Internal f_ok_memset)) ::
 (_ok_copy, Gfun(Internal f_ok_copy)) ::
 (_ok_mark, Gfun(Internal f_ok_mark)) ::
 (_ok_drop, Gfun(Internal f_ok_drop)) ::
 (_ok_none, Gfun(Internal f_ok_none)) ::
 (_ok_union, Gfun(Internal f_ok_union)) ::
 (_ok_says, Gfun(Internal f_ok_says)) ::
 (_ok_small, Gfun(Internal f_ok_small)) ::
 (_bad_flag, Gfun(Internal f_bad_flag)) ::
 (_bad_some, Gfun(Internal f_bad_some)) ::
 (_bad_next, Gfun(Internal f_bad_next)) ::
 (_bad_bool, Gfun(Internal f_bad_bool)) ::
 (_bad_plain, Gfun(Internal f_bad_plain)) ::
 (_bad_or, Gfun(Internal f_bad_or)) ::
 (_bad_inner, Gfun(Internal f_bad_inner)) ::
 (_bad_copy, Gfun(Internal f_bad_copy)) ::
 (_bad_drop, Gfun(Internal f_bad_drop)) ::
 (_bad_mark, Gfun(Internal f_bad_mark)) ::
 (_bad_says, Gfun(Internal f_bad_says)) ::
 (_bad_pointer, Gfun(Internal f_bad_pointer)) ::
 (_bad_take, Gfun(Internal f_bad_take)) :: (_main, Gfun(Internal f_main)) ::
 nil).

Definition public_idents : list ident :=
(_main :: _bad_take :: _bad_pointer :: _bad_says :: _bad_mark :: _bad_drop ::
 _bad_copy :: _bad_inner :: _bad_or :: _bad_plain :: _bad_bool ::
 _bad_next :: _bad_some :: _bad_flag :: _ok_small :: _ok_says :: _ok_union ::
 _ok_none :: _ok_drop :: _ok_mark :: _ok_copy :: _ok_memset :: _ok_all ::
 _ok_both :: _ok_set :: _memset :: _free :: _malloc :: ___builtin_debug ::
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


