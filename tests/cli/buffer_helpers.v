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
  Definition source_file := "buffer_helpers.c".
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
Definition _bad_cast : ident := $"bad_cast".
Definition _bad_null_test : ident := $"bad_null_test".
Definition _bad_other : ident := $"bad_other".
Definition _bad_rele : ident := $"bad_rele".
Definition _bad_twice : ident := $"bad_twice".
Definition _bad_unset : ident := $"bad_unset".
Definition _bad_unset_copied : ident := $"bad_unset_copied".
Definition _bad_unset_plain : ident := $"bad_unset_plain".
Definition _bad_unset_read : ident := $"bad_unset_read".
Definition _c : ident := $"c".
Definition _d : ident := $"d".
Definition _drop : ident := $"drop".
Definition _dropn : ident := $"dropn".
Definition _e : ident := $"e".
Definition _fl : ident := $"fl".
Definition _fr : ident := $"fr".
Definition _free : ident := $"free".
Definition _freeif : ident := $"freeif".
Definition _g : ident := $"g".
Definition _grow : ident := $"grow".
Definition _h : ident := $"h".
Definition _leak : ident := $"leak".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _n : ident := $"n".
Definition _o : ident := $"o".
Definition _ok_field : ident := $"ok_field".
Definition _ok_flag : ident := $"ok_flag".
Definition _ok_flag_first : ident := $"ok_flag_first".
Definition _ok_flag_given : ident := $"ok_flag_given".
Definition _ok_flag_read : ident := $"ok_flag_read".
Definition _ok_flag_same : ident := $"ok_flag_same".
Definition _ok_grow : ident := $"ok_grow".
Definition _ok_grow_in : ident := $"ok_grow_in".
Definition _ok_if : ident := $"ok_if".
Definition _ok_n : ident := $"ok_n".
Definition _ok_only : ident := $"ok_only".
Definition _ok_ptr : ident := $"ok_ptr".
Definition _ok_rele : ident := $"ok_rele".
Definition _ok_same_if : ident := $"ok_same_if".
Definition _p : ident := $"p".
Definition _q : ident := $"q".
Definition _r : ident := $"r".
Definition _rele : ident := $"rele".
Definition _s : ident := $"s".
Definition _t : ident := $"t".
Definition _w : ident := $"w".
Definition _t'1 : ident := 128%positive.

Definition f_grow := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _t noattr))) :: (_n, tint) ::
                (_p, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Sifthenelse (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 4) tint)
               tint)
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Etempvar _n tint) :: nil))
    (Sassign
      (Efield
        (Ederef (Etempvar _s (tptr (Tstruct _t noattr))) (Tstruct _t noattr))
        _d (tptr tschar)) (Etempvar _t'1 (tptr tvoid))))
  (Sassign
    (Efield
      (Ederef (Etempvar _s (tptr (Tstruct _t noattr))) (Tstruct _t noattr))
      _d (tptr tschar)) (Etempvar _p (tptr tschar))))
|}.

Definition f_drop := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _t noattr))) :: (_p, (tptr tschar)) ::
                nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sifthenelse (Ebinop One
               (Efield
                 (Ederef (Etempvar _s (tptr (Tstruct _t noattr)))
                   (Tstruct _t noattr)) _d (tptr tschar))
               (Etempvar _p (tptr tschar)) tint)
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Efield
       (Ederef (Etempvar _s (tptr (Tstruct _t noattr))) (Tstruct _t noattr))
       _d (tptr tschar)) :: nil))
  Sskip)
|}.

Definition f_dropn := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _t noattr))) :: (_p, (tptr tschar)) ::
                nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop One
                 (Efield
                   (Ederef (Etempvar _s (tptr (Tstruct _t noattr)))
                     (Tstruct _t noattr)) _d (tptr tschar))
                 (Etempvar _p (tptr tschar)) tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield
         (Ederef (Etempvar _s (tptr (Tstruct _t noattr)))
           (Tstruct _t noattr)) _d (tptr tschar)) :: nil))
    Sskip)
  (Sassign
    (Efield
      (Ederef (Etempvar _s (tptr (Tstruct _t noattr))) (Tstruct _t noattr))
      _d (tptr tschar)) (Etempvar _p (tptr tschar))))
|}.

Definition f_rele := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _t noattr))) :: (_p, (tptr tschar)) ::
                nil);
  fn_vars := nil;
  fn_temps := ((_q, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Sset _q
    (Efield
      (Ederef (Etempvar _s (tptr (Tstruct _t noattr))) (Tstruct _t noattr))
      _d (tptr tschar)))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _q (tptr tschar))
                   (Etempvar _p (tptr tschar)) tint)
      (Sreturn None)
      Sskip)
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _q (tptr tschar)) :: nil))
      (Sassign
        (Efield
          (Ederef (Etempvar _s (tptr (Tstruct _t noattr)))
            (Tstruct _t noattr)) _d (tptr tschar))
        (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_freeif := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_q, (tptr tschar)) :: (_p, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sifthenelse (Ebinop One (Etempvar _q (tptr tschar))
               (Etempvar _p (tptr tschar)) tint)
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Etempvar _q (tptr tschar)) :: nil))
  Sskip)
|}.

Definition f_fr := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_q, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
  ((Etempvar _q (tptr tschar)) :: nil))
|}.

Definition f_fl := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_q, (tptr tschar)) :: (_o, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sifthenelse (Etempvar _o tint)
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Etempvar _q (tptr tschar)) :: nil))
  Sskip)
|}.

Definition f_ok_if := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: (_b, (tarray tschar 4)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 2) tint)
                 tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 4) tint) :: nil))
      (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
      (Evar _b (tarray tschar 4))))
  (Ssequence
    (Scall None
      (Evar _drop (Tfunction
                    ((tptr (Tstruct _t noattr)) :: (tptr tschar) :: nil)
                    tvoid cc_default))
      ((Eaddrof (Evar _h (Tstruct _t noattr)) (tptr (Tstruct _t noattr))) ::
       (Evar _b (tarray tschar 4)) :: nil))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_ok_n := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: (_b, (tarray tschar 4)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 2) tint)
                 tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 4) tint) :: nil))
      (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
      (Evar _b (tarray tschar 4))))
  (Ssequence
    (Scall None
      (Evar _dropn (Tfunction
                     ((tptr (Tstruct _t noattr)) :: (tptr tschar) :: nil)
                     tvoid cc_default))
      ((Eaddrof (Evar _h (Tstruct _t noattr)) (tptr (Tstruct _t noattr))) ::
       (Evar _b (tarray tschar 4)) :: nil))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_ok_grow := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: (_b, (tarray tschar 4)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _grow (Tfunction
                  ((tptr (Tstruct _t noattr)) :: tint :: (tptr tschar) ::
                   nil) tvoid cc_default))
    ((Eaddrof (Evar _h (Tstruct _t noattr)) (tptr (Tstruct _t noattr))) ::
     (Etempvar _n tint) :: (Evar _b (tarray tschar 4)) :: nil))
  (Ssequence
    (Scall None
      (Evar _drop (Tfunction
                    ((tptr (Tstruct _t noattr)) :: (tptr tschar) :: nil)
                    tvoid cc_default))
      ((Eaddrof (Evar _h (Tstruct _t noattr)) (tptr (Tstruct _t noattr))) ::
       (Evar _b (tarray tschar 4)) :: nil))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_ok_grow_in := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: (_b, (tarray tschar 4)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _grow (Tfunction
                  ((tptr (Tstruct _t noattr)) :: tint :: (tptr tschar) ::
                   nil) tvoid cc_default))
    ((Eaddrof (Evar _h (Tstruct _t noattr)) (tptr (Tstruct _t noattr))) ::
     (Etempvar _n tint) :: (Evar _b (tarray tschar 4)) :: nil))
  (Ssequence
    (Sifthenelse (Ebinop One
                   (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
                   (Evar _b (tarray tschar 4)) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar)) :: nil))
      Sskip)
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_ok_ptr := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (tarray tschar 4)) :: nil);
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 2) tint)
                 tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 4) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    (Sset _p (Evar _b (tarray tschar 4))))
  (Ssequence
    (Scall None
      (Evar _freeif (Tfunction ((tptr tschar) :: (tptr tschar) :: nil) tvoid
                      cc_default))
      ((Etempvar _p (tptr tschar)) :: (Evar _b (tarray tschar 4)) :: nil))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_ok_only := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: (_b, (tarray tschar 4)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 4) tint) :: nil))
    (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Scall None
      (Evar _drop (Tfunction
                    ((tptr (Tstruct _t noattr)) :: (tptr tschar) :: nil)
                    tvoid cc_default))
      ((Eaddrof (Evar _h (Tstruct _t noattr)) (tptr (Tstruct _t noattr))) ::
       (Evar _b (tarray tschar 4)) :: nil))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_ok_field := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: (_b, (tarray tschar 4)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 2) tint)
                 tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 4) tint) :: nil))
      (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
      (Evar _b (tarray tschar 4))))
  (Ssequence
    (Scall None
      (Evar _freeif (Tfunction ((tptr tschar) :: (tptr tschar) :: nil) tvoid
                      cc_default))
      ((Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar)) ::
       (Evar _b (tarray tschar 4)) :: nil))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_leak := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: (_b, (tarray tschar 4)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 2) tint)
                 tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 4) tint) :: nil))
      (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
      (Evar _b (tarray tschar 4))))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 3) tint) tint)
      (Scall None
        (Evar _drop (Tfunction
                      ((tptr (Tstruct _t noattr)) :: (tptr tschar) :: nil)
                      tvoid cc_default))
        ((Eaddrof (Evar _h (Tstruct _t noattr)) (tptr (Tstruct _t noattr))) ::
         (Evar _b (tarray tschar 4)) :: nil))
      Sskip)
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_bad_other := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: (_b, (tarray tschar 4)) ::
              (_c, (tarray tschar 4)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 2) tint)
                 tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 4) tint) :: nil))
      (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
      (Evar _b (tarray tschar 4))))
  (Ssequence
    (Scall None
      (Evar _drop (Tfunction
                    ((tptr (Tstruct _t noattr)) :: (tptr tschar) :: nil)
                    tvoid cc_default))
      ((Eaddrof (Evar _h (Tstruct _t noattr)) (tptr (Tstruct _t noattr))) ::
       (Evar _c (tarray tschar 4)) :: nil))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_bad_twice := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: (_b, (tarray tschar 4)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 2) tint)
                 tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 4) tint) :: nil))
      (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
      (Evar _b (tarray tschar 4))))
  (Ssequence
    (Scall None
      (Evar _drop (Tfunction
                    ((tptr (Tstruct _t noattr)) :: (tptr tschar) :: nil)
                    tvoid cc_default))
      ((Eaddrof (Evar _h (Tstruct _t noattr)) (tptr (Tstruct _t noattr))) ::
       (Evar _b (tarray tschar 4)) :: nil))
    (Ssequence
      (Scall None
        (Evar _drop (Tfunction
                      ((tptr (Tstruct _t noattr)) :: (tptr tschar) :: nil)
                      tvoid cc_default))
        ((Eaddrof (Evar _h (Tstruct _t noattr)) (tptr (Tstruct _t noattr))) ::
         (Evar _b (tarray tschar 4)) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_ok_rele := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: (_b, (tarray tschar 4)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _grow (Tfunction
                  ((tptr (Tstruct _t noattr)) :: tint :: (tptr tschar) ::
                   nil) tvoid cc_default))
    ((Eaddrof (Evar _h (Tstruct _t noattr)) (tptr (Tstruct _t noattr))) ::
     (Etempvar _n tint) :: (Evar _b (tarray tschar 4)) :: nil))
  (Ssequence
    (Scall None
      (Evar _rele (Tfunction
                    ((tptr (Tstruct _t noattr)) :: (tptr tschar) :: nil)
                    tvoid cc_default))
      ((Eaddrof (Evar _h (Tstruct _t noattr)) (tptr (Tstruct _t noattr))) ::
       (Evar _b (tarray tschar 4)) :: nil))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_bad_rele := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: (_b, (tarray tschar 4)) ::
              (_e, (tarray tschar 4)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
    (Evar _e (tarray tschar 4)))
  (Ssequence
    (Scall None
      (Evar _rele (Tfunction
                    ((tptr (Tstruct _t noattr)) :: (tptr tschar) :: nil)
                    tvoid cc_default))
      ((Eaddrof (Evar _h (Tstruct _t noattr)) (tptr (Tstruct _t noattr))) ::
       (Evar _b (tarray tschar 4)) :: nil))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_bad_unset := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: (_b, (tarray tschar 4)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 2) tint)
                 tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 4) tint) :: nil))
      (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Scall None
      (Evar _freeif (Tfunction ((tptr tschar) :: (tptr tschar) :: nil) tvoid
                      cc_default))
      ((Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar)) ::
       (Evar _b (tarray tschar 4)) :: nil))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_bad_unset_copied := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: (_g, (Tstruct _t noattr)) ::
              (_b, (tarray tschar 4)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 2) tint)
                 tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 4) tint) :: nil))
      (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Sassign (Evar _g (Tstruct _t noattr)) (Evar _h (Tstruct _t noattr)))
    (Ssequence
      (Scall None
        (Evar _freeif (Tfunction ((tptr tschar) :: (tptr tschar) :: nil)
                        tvoid cc_default))
        ((Efield (Evar _g (Tstruct _t noattr)) _d (tptr tschar)) ::
         (Evar _b (tarray tschar 4)) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_bad_unset_read := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: nil);
  fn_temps := ((_q, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 2) tint)
                 tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 4) tint) :: nil))
      (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Sset _q (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar)))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _q (tptr tschar)) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_bad_unset_plain := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: (_g, (Tstruct _t noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 2) tint)
                 tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 4) tint) :: nil))
      (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Sassign (Evar _g (Tstruct _t noattr)) (Evar _h (Tstruct _t noattr)))
    (Ssequence
      (Scall None
        (Evar _fr (Tfunction ((tptr tschar) :: nil) tvoid cc_default))
        ((Efield (Evar _g (Tstruct _t noattr)) _d (tptr tschar)) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_ok_flag := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: nil);
  fn_temps := ((_q, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 4) tint) :: nil))
          (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
            (Etempvar _t'1 (tptr tvoid))))
        (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
          (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sset _q (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar)))
      (Ssequence
        (Sifthenelse (Efield (Evar _h (Tstruct _t noattr)) _o tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _q (tptr tschar)) :: nil))
          Sskip)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_ok_flag_read := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: nil);
  fn_temps := ((_q, (tptr tschar)) :: (_w, tint) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 4) tint) :: nil))
          (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
            (Etempvar _t'1 (tptr tvoid))))
        (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
          (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sset _q (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar)))
      (Ssequence
        (Sset _w (Efield (Evar _h (Tstruct _t noattr)) _o tint))
        (Ssequence
          (Sifthenelse (Etempvar _w tint)
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _q (tptr tschar)) :: nil))
            Sskip)
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_ok_flag_given := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 4) tint) :: nil))
          (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
            (Etempvar _t'1 (tptr tvoid))))
        (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
          (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _fl (Tfunction ((tptr tschar) :: tint :: nil) tvoid cc_default))
        ((Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar)) ::
         (Efield (Evar _h (Tstruct _t noattr)) _o tint) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_ok_flag_same := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
    (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 2) tint) tint))
  (Ssequence
    (Sifthenelse (Efield (Evar _h (Tstruct _t noattr)) _o tint)
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 4) tint) :: nil))
        (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
          (Etempvar _t'1 (tptr tvoid))))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _fl (Tfunction ((tptr tschar) :: tint :: nil) tvoid cc_default))
        ((Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar)) ::
         (Efield (Evar _h (Tstruct _t noattr)) _o tint) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_ok_same_if := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: nil);
  fn_temps := ((_q, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 2) tint)
                 tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 4) tint) :: nil))
      (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Sset _q (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar)))
    (Ssequence
      (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                     (Econst_int (Int.repr 2) tint) tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _q (tptr tschar)) :: nil))
        Sskip)
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_ok_flag_first := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: nil);
  fn_temps := ((_q, (tptr tschar)) :: (_w, tint) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 4) tint) :: nil))
          (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
            (Etempvar _t'1 (tptr tvoid))))
        (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
          (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sset _w (Efield (Evar _h (Tstruct _t noattr)) _o tint))
      (Ssequence
        (Sset _q (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar)))
        (Ssequence
          (Sifthenelse (Etempvar _w tint)
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _q (tptr tschar)) :: nil))
            Sskip)
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_bad_cast := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: nil);
  fn_temps := ((_q, (tptr tschar)) :: (_r, (tptr tschar)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 4) tint) :: nil))
          (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
            (Etempvar _t'1 (tptr tvoid))))
        (Sassign (Efield (Evar _h (Tstruct _t noattr)) _o tint)
          (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sset _q (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar)))
      (Ssequence
        (Sset _r (Ecast (Etempvar _q (tptr tschar)) (tptr tschar)))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _r (tptr tschar)) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_bad_null_test := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _t noattr)) :: nil);
  fn_temps := ((_q, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 2) tint)
                 tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 4) tint) :: nil))
      (Sassign (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Sset _q (Efield (Evar _h (Tstruct _t noattr)) _d (tptr tschar)))
    (Ssequence
      (Sifthenelse (Etempvar _q (tptr tschar))
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _q (tptr tschar)) :: nil))
        Sskip)
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition composites : list composite_definition :=
(Composite _t Struct
   (Member_plain _d (tptr tschar) :: Member_plain _o tint :: nil)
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
 (_grow, Gfun(Internal f_grow)) :: (_drop, Gfun(Internal f_drop)) ::
 (_dropn, Gfun(Internal f_dropn)) :: (_rele, Gfun(Internal f_rele)) ::
 (_freeif, Gfun(Internal f_freeif)) :: (_fr, Gfun(Internal f_fr)) ::
 (_fl, Gfun(Internal f_fl)) :: (_ok_if, Gfun(Internal f_ok_if)) ::
 (_ok_n, Gfun(Internal f_ok_n)) :: (_ok_grow, Gfun(Internal f_ok_grow)) ::
 (_ok_grow_in, Gfun(Internal f_ok_grow_in)) ::
 (_ok_ptr, Gfun(Internal f_ok_ptr)) ::
 (_ok_only, Gfun(Internal f_ok_only)) ::
 (_ok_field, Gfun(Internal f_ok_field)) :: (_leak, Gfun(Internal f_leak)) ::
 (_bad_other, Gfun(Internal f_bad_other)) ::
 (_bad_twice, Gfun(Internal f_bad_twice)) ::
 (_ok_rele, Gfun(Internal f_ok_rele)) ::
 (_bad_rele, Gfun(Internal f_bad_rele)) ::
 (_bad_unset, Gfun(Internal f_bad_unset)) ::
 (_bad_unset_copied, Gfun(Internal f_bad_unset_copied)) ::
 (_bad_unset_read, Gfun(Internal f_bad_unset_read)) ::
 (_bad_unset_plain, Gfun(Internal f_bad_unset_plain)) ::
 (_ok_flag, Gfun(Internal f_ok_flag)) ::
 (_ok_flag_read, Gfun(Internal f_ok_flag_read)) ::
 (_ok_flag_given, Gfun(Internal f_ok_flag_given)) ::
 (_ok_flag_same, Gfun(Internal f_ok_flag_same)) ::
 (_ok_same_if, Gfun(Internal f_ok_same_if)) ::
 (_ok_flag_first, Gfun(Internal f_ok_flag_first)) ::
 (_bad_cast, Gfun(Internal f_bad_cast)) ::
 (_bad_null_test, Gfun(Internal f_bad_null_test)) :: nil).

Definition public_idents : list ident :=
(_bad_null_test :: _bad_cast :: _ok_flag_first :: _ok_same_if ::
 _ok_flag_same :: _ok_flag_given :: _ok_flag_read :: _ok_flag ::
 _bad_unset_plain :: _bad_unset_read :: _bad_unset_copied :: _bad_unset ::
 _bad_rele :: _ok_rele :: _bad_twice :: _bad_other :: _leak :: _ok_field ::
 _ok_only :: _ok_ptr :: _ok_grow_in :: _ok_grow :: _ok_n :: _ok_if :: _fl ::
 _fr :: _freeif :: _rele :: _dropn :: _drop :: _grow :: _free :: _malloc ::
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


