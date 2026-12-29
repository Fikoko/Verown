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
  Definition source_file := "inner_updates.c".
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
Definition _bad_after : ident := $"bad_after".
Definition _bad_before : ident := $"bad_before".
Definition _bad_copy : ident := $"bad_copy".
Definition _bad_look : ident := $"bad_look".
Definition _bad_shift : ident := $"bad_shift".
Definition _bad_use : ident := $"bad_use".
Definition _body : ident := $"body".
Definition _buf : ident := $"buf".
Definition _buf_clear : ident := $"buf_clear".
Definition _buf_set : ident := $"buf_set".
Definition _d : ident := $"d".
Definition _data : ident := $"data".
Definition _doc : ident := $"doc".
Definition _free : ident := $"free".
Definition _id : ident := $"id".
Definition _late_again : ident := $"late_again".
Definition _late_direct : ident := $"late_direct".
Definition _late_pair : ident := $"late_pair".
Definition _leak_clear : ident := $"leak_clear".
Definition _leak_lost : ident := $"leak_lost".
Definition _leak_some : ident := $"leak_some".
Definition _leak_use : ident := $"leak_use".
Definition _left : ident := $"left".
Definition _len : ident := $"len".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _n : ident := $"n".
Definition _number : ident := $"number".
Definition _ok_clear : ident := $"ok_clear".
Definition _ok_deep : ident := $"ok_deep".
Definition _ok_if : ident := $"ok_if".
Definition _ok_set : ident := $"ok_set".
Definition _ok_shelf : ident := $"ok_shelf".
Definition _ok_shelf_clear : ident := $"ok_shelf_clear".
Definition _ok_then_free : ident := $"ok_then_free".
Definition _ok_use : ident := $"ok_use".
Definition _old : ident := $"old".
Definition _p : ident := $"p".
Definition _pages : ident := $"pages".
Definition _pair : ident := $"pair".
Definition _right : ident := $"right".
Definition _s : ident := $"s".
Definition _shelf : ident := $"shelf".
Definition _t'1 : ident := 128%positive.

Definition f_buf_clear := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buf noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Efield
       (Ederef (Etempvar _b (tptr (Tstruct _buf noattr)))
         (Tstruct _buf noattr)) _data (tptr tschar)) :: nil))
  (Ssequence
    (Sassign
      (Efield
        (Ederef (Etempvar _b (tptr (Tstruct _buf noattr)))
          (Tstruct _buf noattr)) _data (tptr tschar))
      (Econst_int (Int.repr 0) tint))
    (Sassign
      (Efield
        (Ederef (Etempvar _b (tptr (Tstruct _buf noattr)))
          (Tstruct _buf noattr)) _len tint) (Econst_int (Int.repr 0) tint))))
|}.

Definition f_buf_set := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buf noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Efield
       (Ederef (Etempvar _b (tptr (Tstruct _buf noattr)))
         (Tstruct _buf noattr)) _data (tptr tschar)) :: nil))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Ebinop Oadd (Etempvar _n tint) (Econst_int (Int.repr 1) tint) tint) ::
         nil))
      (Sassign
        (Efield
          (Ederef (Etempvar _b (tptr (Tstruct _buf noattr)))
            (Tstruct _buf noattr)) _data (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    (Sassign
      (Efield
        (Ederef (Etempvar _b (tptr (Tstruct _buf noattr)))
          (Tstruct _buf noattr)) _len tint) (Etempvar _n tint))))
|}.

Definition f_ok_clear := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_d, (tptr (Tstruct _doc noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _buf_clear (Tfunction ((tptr (Tstruct _buf noattr)) :: nil) tvoid
                       cc_default))
    ((Eaddrof
       (Efield
         (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
           (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
       (tptr (Tstruct _buf noattr))) :: nil))
  (Sassign
    (Efield
      (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
        (Tstruct _doc noattr)) _pages tint) (Econst_int (Int.repr 0) tint)))
|}.

Definition f_ok_set := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_d, (tptr (Tstruct _doc noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _buf_set (Tfunction ((tptr (Tstruct _buf noattr)) :: tint :: nil)
                     tvoid cc_default))
    ((Eaddrof
       (Efield
         (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
           (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
       (tptr (Tstruct _buf noattr))) :: (Etempvar _n tint) :: nil))
  (Sassign
    (Efield
      (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
        (Tstruct _doc noattr)) _pages tint) (Etempvar _n tint)))
|}.

Definition f_ok_if := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_d, (tptr (Tstruct _doc noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                 (Efield
                   (Efield
                     (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
                       (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
                   _len tint) tint)
    (Scall None
      (Evar _buf_set (Tfunction ((tptr (Tstruct _buf noattr)) :: tint :: nil)
                       tvoid cc_default))
      ((Eaddrof
         (Efield
           (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
             (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
         (tptr (Tstruct _buf noattr))) :: (Etempvar _n tint) :: nil))
    Sskip)
  (Sassign
    (Efield
      (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
        (Tstruct _doc noattr)) _id tint) (Etempvar _n tint)))
|}.

Definition f_ok_then_free := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_d, (tptr (Tstruct _doc noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _buf_set (Tfunction ((tptr (Tstruct _buf noattr)) :: tint :: nil)
                     tvoid cc_default))
    ((Eaddrof
       (Efield
         (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
           (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
       (tptr (Tstruct _buf noattr))) :: (Etempvar _n tint) :: nil))
  (Ssequence
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield
         (Efield
           (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
             (Tstruct _doc noattr)) _body (Tstruct _buf noattr)) _data
         (tptr tschar)) :: nil))
    (Sassign
      (Efield
        (Efield
          (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
            (Tstruct _doc noattr)) _body (Tstruct _buf noattr)) _data
        (tptr tschar)) (Econst_int (Int.repr 0) tint))))
|}.

Definition f_ok_shelf_clear := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _shelf noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Scall None
  (Evar _ok_clear (Tfunction ((tptr (Tstruct _doc noattr)) :: nil) tvoid
                    cc_default))
  ((Eaddrof
     (Efield
       (Ederef (Etempvar _s (tptr (Tstruct _shelf noattr)))
         (Tstruct _shelf noattr)) _doc (Tstruct _doc noattr))
     (tptr (Tstruct _doc noattr))) :: nil))
|}.

Definition f_ok_shelf := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _shelf noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _ok_set (Tfunction ((tptr (Tstruct _doc noattr)) :: tint :: nil)
                    tvoid cc_default))
    ((Eaddrof
       (Efield
         (Ederef (Etempvar _s (tptr (Tstruct _shelf noattr)))
           (Tstruct _shelf noattr)) _doc (Tstruct _doc noattr))
       (tptr (Tstruct _doc noattr))) :: (Etempvar _n tint) :: nil))
  (Sassign
    (Efield
      (Ederef (Etempvar _s (tptr (Tstruct _shelf noattr)))
        (Tstruct _shelf noattr)) _number tlong) (Etempvar _n tint)))
|}.

Definition f_ok_deep := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _shelf noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Scall None
  (Evar _buf_set (Tfunction ((tptr (Tstruct _buf noattr)) :: tint :: nil)
                   tvoid cc_default))
  ((Eaddrof
     (Efield
       (Efield
         (Ederef (Etempvar _s (tptr (Tstruct _shelf noattr)))
           (Tstruct _shelf noattr)) _doc (Tstruct _doc noattr)) _body
       (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) ::
   (Etempvar _n tint) :: nil))
|}.

Definition f_ok_use := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_s, (Tstruct _shelf noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign
    (Efield
      (Efield
        (Efield (Evar _s (Tstruct _shelf noattr)) _doc (Tstruct _doc noattr))
        _body (Tstruct _buf noattr)) _data (tptr tschar))
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sassign
      (Efield
        (Efield
          (Efield (Evar _s (Tstruct _shelf noattr)) _doc
            (Tstruct _doc noattr)) _body (Tstruct _buf noattr)) _len tint)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sassign
        (Efield
          (Efield (Evar _s (Tstruct _shelf noattr)) _doc
            (Tstruct _doc noattr)) _id tint) (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Sassign
          (Efield
            (Efield (Evar _s (Tstruct _shelf noattr)) _doc
              (Tstruct _doc noattr)) _pages tint)
          (Econst_int (Int.repr 0) tint))
        (Ssequence
          (Sassign (Efield (Evar _s (Tstruct _shelf noattr)) _number tlong)
            (Econst_int (Int.repr 0) tint))
          (Ssequence
            (Scall None
              (Evar _ok_shelf (Tfunction
                                ((tptr (Tstruct _shelf noattr)) :: tint ::
                                 nil) tvoid cc_default))
              ((Eaddrof (Evar _s (Tstruct _shelf noattr))
                 (tptr (Tstruct _shelf noattr))) :: (Etempvar _n tint) ::
               nil))
            (Ssequence
              (Scall None
                (Evar _ok_deep (Tfunction
                                 ((tptr (Tstruct _shelf noattr)) :: tint ::
                                  nil) tvoid cc_default))
                ((Eaddrof (Evar _s (Tstruct _shelf noattr))
                   (tptr (Tstruct _shelf noattr))) ::
                 (Ebinop Omul (Econst_int (Int.repr 2) tint)
                   (Etempvar _n tint) tint) :: nil))
              (Ssequence
                (Sset _n
                  (Efield
                    (Efield
                      (Efield (Evar _s (Tstruct _shelf noattr)) _doc
                        (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
                    _len tint))
                (Ssequence
                  (Scall None
                    (Evar _ok_shelf_clear (Tfunction
                                            ((tptr (Tstruct _shelf noattr)) ::
                                             nil) tvoid cc_default))
                    ((Eaddrof (Evar _s (Tstruct _shelf noattr))
                       (tptr (Tstruct _shelf noattr))) :: nil))
                  (Sreturn (Some (Etempvar _n tint))))))))))))
|}.

Definition f_late_again := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_d, (tptr (Tstruct _doc noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _buf_clear (Tfunction ((tptr (Tstruct _buf noattr)) :: nil) tvoid
                       cc_default))
    ((Eaddrof
       (Efield
         (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
           (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
       (tptr (Tstruct _buf noattr))) :: nil))
  (Scall None
    (Evar _buf_set (Tfunction ((tptr (Tstruct _buf noattr)) :: tint :: nil)
                     tvoid cc_default))
    ((Eaddrof
       (Efield
         (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
           (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
       (tptr (Tstruct _buf noattr))) :: (Etempvar _n tint) :: nil)))
|}.

Definition f_late_direct := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_d, (Tstruct _doc noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign
    (Efield
      (Efield (Evar _d (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
      _data (tptr tschar)) (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sassign
      (Efield
        (Efield (Evar _d (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
        _len tint) (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Scall None
        (Evar _buf_set (Tfunction
                         ((tptr (Tstruct _buf noattr)) :: tint :: nil) tvoid
                         cc_default))
        ((Eaddrof
           (Efield (Evar _d (Tstruct _doc noattr)) _body
             (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) ::
         (Etempvar _n tint) :: nil))
      (Ssequence
        (Scall None
          (Evar _buf_clear (Tfunction ((tptr (Tstruct _buf noattr)) :: nil)
                             tvoid cc_default))
          ((Eaddrof
             (Efield (Evar _d (Tstruct _doc noattr)) _body
               (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) :: nil))
        (Sreturn (Some (Etempvar _n tint)))))))
|}.

Definition f_late_pair := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr (Tstruct _pair noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Scall None
  (Evar _buf_set (Tfunction ((tptr (Tstruct _buf noattr)) :: tint :: nil)
                   tvoid cc_default))
  ((Eaddrof
     (Efield
       (Ederef (Etempvar _p (tptr (Tstruct _pair noattr)))
         (Tstruct _pair noattr)) _right (Tstruct _buf noattr))
     (tptr (Tstruct _buf noattr))) :: (Etempvar _n tint) :: nil))
|}.

Definition f_leak_lost := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_d, (tptr (Tstruct _doc noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign
    (Efield
      (Efield
        (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
          (Tstruct _doc noattr)) _body (Tstruct _buf noattr)) _data
      (tptr tschar)) (Econst_int (Int.repr 0) tint))
  (Scall None
    (Evar _buf_set (Tfunction ((tptr (Tstruct _buf noattr)) :: tint :: nil)
                     tvoid cc_default))
    ((Eaddrof
       (Efield
         (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
           (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
       (tptr (Tstruct _buf noattr))) :: (Etempvar _n tint) :: nil)))
|}.

Definition f_leak_clear := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_d, (tptr (Tstruct _doc noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Scall None
  (Evar _buf_set (Tfunction ((tptr (Tstruct _buf noattr)) :: tint :: nil)
                   tvoid cc_default))
  ((Eaddrof
     (Efield
       (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
         (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
     (tptr (Tstruct _buf noattr))) :: (Etempvar _n tint) :: nil))
|}.

Definition f_leak_some := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_d, (tptr (Tstruct _doc noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sifthenelse (Ebinop Ogt
               (Efield
                 (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
                   (Tstruct _doc noattr)) _pages tint)
               (Econst_int (Int.repr 0) tint) tint)
  (Scall None
    (Evar _buf_clear (Tfunction ((tptr (Tstruct _buf noattr)) :: nil) tvoid
                       cc_default))
    ((Eaddrof
       (Efield
         (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
           (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
       (tptr (Tstruct _buf noattr))) :: nil))
  Sskip)
|}.

Definition f_leak_use := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_s, (Tstruct _shelf noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign
    (Efield
      (Efield
        (Efield (Evar _s (Tstruct _shelf noattr)) _doc (Tstruct _doc noattr))
        _body (Tstruct _buf noattr)) _data (tptr tschar))
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sassign
      (Efield
        (Efield
          (Efield (Evar _s (Tstruct _shelf noattr)) _doc
            (Tstruct _doc noattr)) _body (Tstruct _buf noattr)) _len tint)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sassign
        (Efield
          (Efield (Evar _s (Tstruct _shelf noattr)) _doc
            (Tstruct _doc noattr)) _id tint) (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Sassign
          (Efield
            (Efield (Evar _s (Tstruct _shelf noattr)) _doc
              (Tstruct _doc noattr)) _pages tint)
          (Econst_int (Int.repr 0) tint))
        (Ssequence
          (Sassign (Efield (Evar _s (Tstruct _shelf noattr)) _number tlong)
            (Econst_int (Int.repr 0) tint))
          (Ssequence
            (Scall None
              (Evar _ok_deep (Tfunction
                               ((tptr (Tstruct _shelf noattr)) :: tint ::
                                nil) tvoid cc_default))
              ((Eaddrof (Evar _s (Tstruct _shelf noattr))
                 (tptr (Tstruct _shelf noattr))) :: (Etempvar _n tint) ::
               nil))
            (Sreturn (Some (Etempvar _n tint)))))))))
|}.

Definition f_bad_before := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_d, (tptr (Tstruct _doc noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Efield
       (Efield
         (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
           (Tstruct _doc noattr)) _body (Tstruct _buf noattr)) _data
       (tptr tschar)) :: nil))
  (Scall None
    (Evar _buf_set (Tfunction ((tptr (Tstruct _buf noattr)) :: tint :: nil)
                     tvoid cc_default))
    ((Eaddrof
       (Efield
         (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
           (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
       (tptr (Tstruct _buf noattr))) :: (Etempvar _n tint) :: nil)))
|}.

Definition f_bad_copy := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_d, (tptr (Tstruct _doc noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_old, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Sset _old
    (Efield
      (Efield
        (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
          (Tstruct _doc noattr)) _body (Tstruct _buf noattr)) _data
      (tptr tschar)))
  (Ssequence
    (Scall None
      (Evar _buf_set (Tfunction ((tptr (Tstruct _buf noattr)) :: tint :: nil)
                       tvoid cc_default))
      ((Eaddrof
         (Efield
           (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
             (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
         (tptr (Tstruct _buf noattr))) :: (Etempvar _n tint) :: nil))
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _old (tptr tschar)) :: nil))))
|}.

Definition f_bad_after := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_d, (tptr (Tstruct _doc noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _buf_set (Tfunction ((tptr (Tstruct _buf noattr)) :: tint :: nil)
                     tvoid cc_default))
    ((Eaddrof
       (Efield
         (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
           (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
       (tptr (Tstruct _buf noattr))) :: (Etempvar _n tint) :: nil))
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Efield
       (Efield
         (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
           (Tstruct _doc noattr)) _body (Tstruct _buf noattr)) _data
       (tptr tschar)) :: nil)))
|}.

Definition f_bad_use := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_d, (tptr (Tstruct _doc noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_old, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Sset _old
    (Efield
      (Efield
        (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
          (Tstruct _doc noattr)) _body (Tstruct _buf noattr)) _data
      (tptr tschar)))
  (Ssequence
    (Scall None
      (Evar _buf_set (Tfunction ((tptr (Tstruct _buf noattr)) :: tint :: nil)
                       tvoid cc_default))
      ((Eaddrof
         (Efield
           (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
             (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
         (tptr (Tstruct _buf noattr))) :: (Etempvar _n tint) :: nil))
    (Sreturn (Some (Ederef
                     (Ebinop Oadd (Etempvar _old (tptr tschar))
                       (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)))))
|}.

Definition f_bad_shift := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_d, (tptr (Tstruct _doc noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Scall None
  (Evar _buf_set (Tfunction ((tptr (Tstruct _buf noattr)) :: tint :: nil)
                   tvoid cc_default))
  ((Ebinop Oadd
     (Ecast
       (Eaddrof
         (Efield
           (Efield
             (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
               (Tstruct _doc noattr)) _body (Tstruct _buf noattr)) _len tint)
         (tptr tint)) (tptr (Tstruct _buf noattr)))
     (Econst_int (Int.repr 1) tint) (tptr (Tstruct _buf noattr))) ::
   (Etempvar _n tint) :: nil))
|}.

Definition f_bad_look := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_d, (tptr (Tstruct _doc noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _buf_clear (Tfunction ((tptr (Tstruct _buf noattr)) :: nil) tvoid
                       cc_default))
    ((Eaddrof
       (Efield
         (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
           (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
       (tptr (Tstruct _buf noattr))) :: nil))
  (Sreturn (Some (Efield
                   (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
                     (Tstruct _doc noattr)) _id tint))))
|}.

Definition composites : list composite_definition :=
(Composite _buf Struct
   (Member_plain _len tint :: Member_plain _data (tptr tschar) :: nil)
   noattr ::
 Composite _doc Struct
   (Member_plain _id tint :: Member_plain _body (Tstruct _buf noattr) ::
    Member_plain _pages tint :: nil)
   noattr ::
 Composite _shelf Struct
   (Member_plain _number tlong :: Member_plain _doc (Tstruct _doc noattr) ::
    nil)
   noattr ::
 Composite _pair Struct
   (Member_plain _left (Tstruct _buf noattr) ::
    Member_plain _right (Tstruct _buf noattr) :: nil)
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
 (_buf_clear, Gfun(Internal f_buf_clear)) ::
 (_buf_set, Gfun(Internal f_buf_set)) ::
 (_ok_clear, Gfun(Internal f_ok_clear)) ::
 (_ok_set, Gfun(Internal f_ok_set)) :: (_ok_if, Gfun(Internal f_ok_if)) ::
 (_ok_then_free, Gfun(Internal f_ok_then_free)) ::
 (_ok_shelf_clear, Gfun(Internal f_ok_shelf_clear)) ::
 (_ok_shelf, Gfun(Internal f_ok_shelf)) ::
 (_ok_deep, Gfun(Internal f_ok_deep)) ::
 (_ok_use, Gfun(Internal f_ok_use)) ::
 (_late_again, Gfun(Internal f_late_again)) ::
 (_late_direct, Gfun(Internal f_late_direct)) ::
 (_late_pair, Gfun(Internal f_late_pair)) ::
 (_leak_lost, Gfun(Internal f_leak_lost)) ::
 (_leak_clear, Gfun(Internal f_leak_clear)) ::
 (_leak_some, Gfun(Internal f_leak_some)) ::
 (_leak_use, Gfun(Internal f_leak_use)) ::
 (_bad_before, Gfun(Internal f_bad_before)) ::
 (_bad_copy, Gfun(Internal f_bad_copy)) ::
 (_bad_after, Gfun(Internal f_bad_after)) ::
 (_bad_use, Gfun(Internal f_bad_use)) ::
 (_bad_shift, Gfun(Internal f_bad_shift)) ::
 (_bad_look, Gfun(Internal f_bad_look)) :: nil).

Definition public_idents : list ident :=
(_bad_look :: _bad_shift :: _bad_use :: _bad_after :: _bad_copy ::
 _bad_before :: _leak_use :: _leak_some :: _leak_clear :: _leak_lost ::
 _late_pair :: _late_direct :: _late_again :: _ok_use :: _ok_deep ::
 _ok_shelf :: _ok_shelf_clear :: _ok_then_free :: _ok_if :: _ok_set ::
 _ok_clear :: _buf_set :: _buf_clear :: _free :: _malloc ::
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


