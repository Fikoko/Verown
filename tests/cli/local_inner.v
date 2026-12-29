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
  Definition source_file := "local_inner.c".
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
Definition ___compound : ident := $"__compound".
Definition _any : ident := $"any".
Definition _b : ident := $"b".
Definition _bad_both : ident := $"bad_both".
Definition _bad_copy : ident := $"bad_copy".
Definition _bad_old : ident := $"bad_old".
Definition _bad_twice : ident := $"bad_twice".
Definition _bad_use : ident := $"bad_use".
Definition _body : ident := $"body".
Definition _box : ident := $"box".
Definition _buf : ident := $"buf".
Definition _buf_clear : ident := $"buf_clear".
Definition _buf_empty : ident := $"buf_empty".
Definition _buf_first : ident := $"buf_first".
Definition _buf_full : ident := $"buf_full".
Definition _buf_init : ident := $"buf_init".
Definition _buf_set : ident := $"buf_set".
Definition _d : ident := $"d".
Definition _data : ident := $"data".
Definition _doc : ident := $"doc".
Definition _e : ident := $"e".
Definition _free : ident := $"free".
Definition _i : ident := $"i".
Definition _id : ident := $"id".
Definition _kind : ident := $"kind".
Definition _late_early : ident := $"late_early".
Definition _late_pair : ident := $"late_pair".
Definition _late_union : ident := $"late_union".
Definition _leak_again : ident := $"leak_again".
Definition _leak_early : ident := $"leak_early".
Definition _leak_end : ident := $"leak_end".
Definition _leak_field : ident := $"leak_field".
Definition _leak_full : ident := $"leak_full".
Definition _leak_other : ident := $"leak_other".
Definition _leak_pair : ident := $"leak_pair".
Definition _left : ident := $"left".
Definition _len : ident := $"len".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _n : ident := $"n".
Definition _number : ident := $"number".
Definition _numbers : ident := $"numbers".
Definition _ok_both : ident := $"ok_both".
Definition _ok_deep : ident := $"ok_deep".
Definition _ok_early : ident := $"ok_early".
Definition _ok_free : ident := $"ok_free".
Definition _ok_loop : ident := $"ok_loop".
Definition _ok_program : ident := $"ok_program".
Definition _ok_return : ident := $"ok_return".
Definition _out : ident := $"out".
Definition _p : ident := $"p".
Definition _pages : ident := $"pages".
Definition _pair : ident := $"pair".
Definition _right : ident := $"right".
Definition _s : ident := $"s".
Definition _shelf : ident := $"shelf".
Definition _t'1 : ident := 128%positive.

Definition f_buf_init := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buf noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign
    (Efield
      (Ederef (Etempvar _b (tptr (Tstruct _buf noattr)))
        (Tstruct _buf noattr)) _data (tptr tschar))
    (Econst_int (Int.repr 0) tint))
  (Sassign
    (Efield
      (Ederef (Etempvar _b (tptr (Tstruct _buf noattr)))
        (Tstruct _buf noattr)) _len tint) (Econst_int (Int.repr 0) tint)))
|}.

Definition f_buf_empty := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buf noattr))) :: nil);
  fn_vars := ((___compound, (Tstruct _buf noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Sassign (Efield (Evar ___compound (Tstruct _buf noattr)) _len tint)
      (Econst_int (Int.repr 0) tint))
    (Sassign
      (Efield (Evar ___compound (Tstruct _buf noattr)) _data (tptr tschar))
      (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))))
  (Sassign
    (Ederef (Etempvar _b (tptr (Tstruct _buf noattr))) (Tstruct _buf noattr))
    (Evar ___compound (Tstruct _buf noattr))))
|}.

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

Definition f_buf_first := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buf noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Efield
                 (Ederef (Etempvar _b (tptr (Tstruct _buf noattr)))
                   (Tstruct _buf noattr)) _data (tptr tschar))
    (Sset _t'1
      (Ecast
        (Ederef
          (Ebinop Oadd
            (Efield
              (Ederef (Etempvar _b (tptr (Tstruct _buf noattr)))
                (Tstruct _buf noattr)) _data (tptr tschar))
            (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar) tint))
    (Sset _t'1 (Ecast (Econst_int (Int.repr 0) tint) tint)))
  (Sreturn (Some (Etempvar _t'1 tint))))
|}.

Definition f_ok_program := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_d, (Tstruct _doc noattr)) :: nil);
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _buf_init (Tfunction ((tptr (Tstruct _buf noattr)) :: nil) tvoid
                      cc_default))
    ((Eaddrof
       (Efield (Evar _d (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
       (tptr (Tstruct _buf noattr))) :: nil))
  (Ssequence
    (Sassign (Efield (Evar _d (Tstruct _doc noattr)) _id tint)
      (Econst_int (Int.repr 1) tint))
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
        (Ssequence
          (Scall (Some _t'1)
            (Evar _buf_first (Tfunction ((tptr (Tstruct _buf noattr)) :: nil)
                               tint cc_default))
            ((Eaddrof
               (Efield (Evar _d (Tstruct _doc noattr)) _body
                 (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) :: nil))
          (Sset _n (Etempvar _t'1 tint)))
        (Ssequence
          (Scall None
            (Evar _buf_clear (Tfunction ((tptr (Tstruct _buf noattr)) :: nil)
                               tvoid cc_default))
            ((Eaddrof
               (Efield (Evar _d (Tstruct _doc noattr)) _body
                 (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) :: nil))
          (Sreturn (Some (Ebinop Oadd (Etempvar _n tint)
                           (Efield (Evar _d (Tstruct _doc noattr)) _id tint)
                           tint))))))))
|}.

Definition f_ok_deep := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_s, (Tstruct _shelf noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _s (Tstruct _shelf noattr)) _number tlong)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sassign
      (Efield
        (Efield (Evar _s (Tstruct _shelf noattr)) _doc (Tstruct _doc noattr))
        _id tint) (Econst_int (Int.repr 0) tint))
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
            (Efield
              (Efield (Evar _s (Tstruct _shelf noattr)) _doc
                (Tstruct _doc noattr)) _body (Tstruct _buf noattr)) _data
            (tptr tschar))
          (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
        (Ssequence
          (Sassign
            (Efield
              (Efield (Evar _s (Tstruct _shelf noattr)) _doc
                (Tstruct _doc noattr)) _pages tint)
            (Econst_int (Int.repr 0) tint))
          (Ssequence
            (Scall None
              (Evar _buf_set (Tfunction
                               ((tptr (Tstruct _buf noattr)) :: tint :: nil)
                               tvoid cc_default))
              ((Eaddrof
                 (Efield
                   (Efield (Evar _s (Tstruct _shelf noattr)) _doc
                     (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
                 (tptr (Tstruct _buf noattr))) :: (Etempvar _n tint) :: nil))
            (Ssequence
              (Scall None
                (Evar _buf_set (Tfunction
                                 ((tptr (Tstruct _buf noattr)) :: tint ::
                                  nil) tvoid cc_default))
                ((Eaddrof
                   (Efield
                     (Efield (Evar _s (Tstruct _shelf noattr)) _doc
                       (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
                   (tptr (Tstruct _buf noattr))) ::
                 (Ebinop Omul (Econst_int (Int.repr 2) tint)
                   (Etempvar _n tint) tint) :: nil))
              (Ssequence
                (Scall None
                  (Evar _buf_clear (Tfunction
                                     ((tptr (Tstruct _buf noattr)) :: nil)
                                     tvoid cc_default))
                  ((Eaddrof
                     (Efield
                       (Efield (Evar _s (Tstruct _shelf noattr)) _doc
                         (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
                     (tptr (Tstruct _buf noattr))) :: nil))
                (Sreturn (Some (Efield
                                 (Efield (Evar _s (Tstruct _shelf noattr))
                                   _doc (Tstruct _doc noattr)) _pages tint)))))))))))
|}.

Definition f_ok_loop := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_d, (Tstruct _doc noattr)) :: nil);
  fn_temps := ((_i, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _buf_init (Tfunction ((tptr (Tstruct _buf noattr)) :: nil) tvoid
                      cc_default))
    ((Eaddrof
       (Efield (Evar _d (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
       (tptr (Tstruct _buf noattr))) :: nil))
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
            (Evar _buf_set (Tfunction
                             ((tptr (Tstruct _buf noattr)) :: tint :: nil)
                             tvoid cc_default))
            ((Eaddrof
               (Efield (Evar _d (Tstruct _doc noattr)) _body
                 (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) ::
             (Etempvar _i tint) :: nil)))
        (Sset _i
          (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
            tint))))
    (Ssequence
      (Scall None
        (Evar _buf_clear (Tfunction ((tptr (Tstruct _buf noattr)) :: nil)
                           tvoid cc_default))
        ((Eaddrof
           (Efield (Evar _d (Tstruct _doc noattr)) _body
             (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) :: nil))
      (Sreturn (Some (Etempvar _n tint))))))
|}.

Definition f_ok_early := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_s, (Tstruct _shelf noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _buf_empty (Tfunction ((tptr (Tstruct _buf noattr)) :: nil) tvoid
                       cc_default))
    ((Eaddrof
       (Efield
         (Efield (Evar _s (Tstruct _shelf noattr)) _doc
           (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
       (tptr (Tstruct _buf noattr))) :: nil))
  (Ssequence
    (Sifthenelse (Ebinop Olt (Etempvar _n tint)
                   (Econst_int (Int.repr 0) tint) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _buf_set (Tfunction
                         ((tptr (Tstruct _buf noattr)) :: tint :: nil) tvoid
                         cc_default))
        ((Eaddrof
           (Efield
             (Efield (Evar _s (Tstruct _shelf noattr)) _doc
               (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
           (tptr (Tstruct _buf noattr))) :: (Etempvar _n tint) :: nil))
      (Ssequence
        (Scall None
          (Evar _buf_clear (Tfunction ((tptr (Tstruct _buf noattr)) :: nil)
                             tvoid cc_default))
          ((Eaddrof
             (Efield
               (Efield (Evar _s (Tstruct _shelf noattr)) _doc
                 (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
             (tptr (Tstruct _buf noattr))) :: nil))
        (Sreturn (Some (Etempvar _n tint)))))))
|}.

Definition f_ok_free := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_d, (Tstruct _doc noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _buf_init (Tfunction ((tptr (Tstruct _buf noattr)) :: nil) tvoid
                      cc_default))
    ((Eaddrof
       (Efield (Evar _d (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
       (tptr (Tstruct _buf noattr))) :: nil))
  (Ssequence
    (Scall None
      (Evar _buf_set (Tfunction ((tptr (Tstruct _buf noattr)) :: tint :: nil)
                       tvoid cc_default))
      ((Eaddrof
         (Efield (Evar _d (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
         (tptr (Tstruct _buf noattr))) :: (Etempvar _n tint) :: nil))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield
           (Efield (Evar _d (Tstruct _doc noattr)) _body
             (Tstruct _buf noattr)) _data (tptr tschar)) :: nil))
      (Sreturn (Some (Etempvar _n tint))))))
|}.

Definition f_ok_return := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_d, (Tstruct _doc noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _buf_init (Tfunction ((tptr (Tstruct _buf noattr)) :: nil) tvoid
                      cc_default))
    ((Eaddrof
       (Efield (Evar _d (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
       (tptr (Tstruct _buf noattr))) :: nil))
  (Ssequence
    (Scall None
      (Evar _buf_set (Tfunction ((tptr (Tstruct _buf noattr)) :: tint :: nil)
                       tvoid cc_default))
      ((Eaddrof
         (Efield (Evar _d (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
         (tptr (Tstruct _buf noattr))) :: (Etempvar _n tint) :: nil))
    (Sreturn (Some (Efield
                     (Efield (Evar _d (Tstruct _doc noattr)) _body
                       (Tstruct _buf noattr)) _data (tptr tschar))))))
|}.

Definition f_ok_both := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_out, (tptr (Tstruct _buf noattr))) :: (_n, tint) :: nil);
  fn_vars := ((_d, (Tstruct _doc noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _buf_init (Tfunction ((tptr (Tstruct _buf noattr)) :: nil) tvoid
                      cc_default))
    ((Eaddrof
       (Efield (Evar _d (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
       (tptr (Tstruct _buf noattr))) :: nil))
  (Ssequence
    (Scall None
      (Evar _buf_set (Tfunction ((tptr (Tstruct _buf noattr)) :: tint :: nil)
                       tvoid cc_default))
      ((Eaddrof
         (Efield (Evar _d (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
         (tptr (Tstruct _buf noattr))) :: (Etempvar _n tint) :: nil))
    (Ssequence
      (Scall None
        (Evar _buf_set (Tfunction
                         ((tptr (Tstruct _buf noattr)) :: tint :: nil) tvoid
                         cc_default))
        ((Etempvar _out (tptr (Tstruct _buf noattr))) ::
         (Efield
           (Efield (Evar _d (Tstruct _doc noattr)) _body
             (Tstruct _buf noattr)) _len tint) :: nil))
      (Scall None
        (Evar _buf_clear (Tfunction ((tptr (Tstruct _buf noattr)) :: nil)
                           tvoid cc_default))
        ((Eaddrof
           (Efield (Evar _d (Tstruct _doc noattr)) _body
             (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) :: nil)))))
|}.

Definition f_late_early := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_s, (Tstruct _shelf noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _buf_init (Tfunction ((tptr (Tstruct _buf noattr)) :: nil) tvoid
                      cc_default))
    ((Eaddrof
       (Efield
         (Efield (Evar _s (Tstruct _shelf noattr)) _doc
           (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
       (tptr (Tstruct _buf noattr))) :: nil))
  (Ssequence
    (Sifthenelse (Ebinop Olt (Etempvar _n tint)
                   (Econst_int (Int.repr 0) tint) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _buf_set (Tfunction
                         ((tptr (Tstruct _buf noattr)) :: tint :: nil) tvoid
                         cc_default))
        ((Eaddrof
           (Efield
             (Efield (Evar _s (Tstruct _shelf noattr)) _doc
               (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
           (tptr (Tstruct _buf noattr))) :: (Etempvar _n tint) :: nil))
      (Ssequence
        (Scall None
          (Evar _buf_clear (Tfunction ((tptr (Tstruct _buf noattr)) :: nil)
                             tvoid cc_default))
          ((Eaddrof
             (Efield
               (Efield (Evar _s (Tstruct _shelf noattr)) _doc
                 (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
             (tptr (Tstruct _buf noattr))) :: nil))
        (Sreturn (Some (Etempvar _n tint)))))))
|}.

Definition f_late_pair := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_p, (Tstruct _pair noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _buf_init (Tfunction ((tptr (Tstruct _buf noattr)) :: nil) tvoid
                      cc_default))
    ((Eaddrof
       (Efield (Evar _p (Tstruct _pair noattr)) _left (Tstruct _buf noattr))
       (tptr (Tstruct _buf noattr))) :: nil))
  (Ssequence
    (Scall None
      (Evar _buf_init (Tfunction ((tptr (Tstruct _buf noattr)) :: nil) tvoid
                        cc_default))
      ((Eaddrof
         (Efield (Evar _p (Tstruct _pair noattr)) _right
           (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) :: nil))
    (Ssequence
      (Scall None
        (Evar _buf_set (Tfunction
                         ((tptr (Tstruct _buf noattr)) :: tint :: nil) tvoid
                         cc_default))
        ((Eaddrof
           (Efield (Evar _p (Tstruct _pair noattr)) _right
             (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) ::
         (Etempvar _n tint) :: nil))
      (Ssequence
        (Scall None
          (Evar _buf_clear (Tfunction ((tptr (Tstruct _buf noattr)) :: nil)
                             tvoid cc_default))
          ((Eaddrof
             (Efield (Evar _p (Tstruct _pair noattr)) _right
               (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) :: nil))
        (Sreturn (Some (Etempvar _n tint)))))))
|}.

Definition f_late_union := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _box noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _buf_init (Tfunction ((tptr (Tstruct _buf noattr)) :: nil) tvoid
                      cc_default))
    ((Eaddrof
       (Efield
         (Efield (Evar _b (Tstruct _box noattr)) _any (Tunion _any noattr))
         _buf (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) :: nil))
  (Ssequence
    (Scall None
      (Evar _buf_set (Tfunction ((tptr (Tstruct _buf noattr)) :: tint :: nil)
                       tvoid cc_default))
      ((Eaddrof
         (Efield
           (Efield (Evar _b (Tstruct _box noattr)) _any (Tunion _any noattr))
           _buf (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) ::
       (Etempvar _n tint) :: nil))
    (Ssequence
      (Scall None
        (Evar _buf_clear (Tfunction ((tptr (Tstruct _buf noattr)) :: nil)
                           tvoid cc_default))
        ((Eaddrof
           (Efield
             (Efield (Evar _b (Tstruct _box noattr)) _any
               (Tunion _any noattr)) _buf (Tstruct _buf noattr))
           (tptr (Tstruct _buf noattr))) :: nil))
      (Sreturn (Some (Etempvar _n tint))))))
|}.

Definition f_leak_end := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_d, (Tstruct _doc noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _buf_init (Tfunction ((tptr (Tstruct _buf noattr)) :: nil) tvoid
                      cc_default))
    ((Eaddrof
       (Efield (Evar _d (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
       (tptr (Tstruct _buf noattr))) :: nil))
  (Ssequence
    (Scall None
      (Evar _buf_set (Tfunction ((tptr (Tstruct _buf noattr)) :: tint :: nil)
                       tvoid cc_default))
      ((Eaddrof
         (Efield (Evar _d (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
         (tptr (Tstruct _buf noattr))) :: (Etempvar _n tint) :: nil))
    (Sreturn (Some (Etempvar _n tint)))))
|}.

Definition f_leak_early := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_d, (Tstruct _doc noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _buf_init (Tfunction ((tptr (Tstruct _buf noattr)) :: nil) tvoid
                      cc_default))
    ((Eaddrof
       (Efield (Evar _d (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
       (tptr (Tstruct _buf noattr))) :: nil))
  (Ssequence
    (Scall None
      (Evar _buf_set (Tfunction ((tptr (Tstruct _buf noattr)) :: tint :: nil)
                       tvoid cc_default))
      ((Eaddrof
         (Efield (Evar _d (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
         (tptr (Tstruct _buf noattr))) :: (Etempvar _n tint) :: nil))
    (Ssequence
      (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                     (Econst_int (Int.repr 5) tint) tint)
        (Sreturn (Some (Econst_int (Int.repr 1) tint)))
        Sskip)
      (Ssequence
        (Scall None
          (Evar _buf_clear (Tfunction ((tptr (Tstruct _buf noattr)) :: nil)
                             tvoid cc_default))
          ((Eaddrof
             (Efield (Evar _d (Tstruct _doc noattr)) _body
               (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_buf_full := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buf noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sassign
      (Efield
        (Ederef (Etempvar _b (tptr (Tstruct _buf noattr)))
          (Tstruct _buf noattr)) _data (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Sassign
    (Efield
      (Ederef (Etempvar _b (tptr (Tstruct _buf noattr)))
        (Tstruct _buf noattr)) _len tint) (Econst_int (Int.repr 7) tint)))
|}.

Definition f_leak_full := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_d, (Tstruct _doc noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _buf_full (Tfunction ((tptr (Tstruct _buf noattr)) :: nil) tvoid
                      cc_default))
    ((Eaddrof
       (Efield (Evar _d (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
       (tptr (Tstruct _buf noattr))) :: nil))
  (Ssequence
    (Sifthenelse (Ebinop Olt (Etempvar _n tint)
                   (Econst_int (Int.repr 0) tint) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _buf_clear (Tfunction ((tptr (Tstruct _buf noattr)) :: nil)
                           tvoid cc_default))
        ((Eaddrof
           (Efield (Evar _d (Tstruct _doc noattr)) _body
             (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) :: nil))
      (Sreturn (Some (Etempvar _n tint))))))
|}.

Definition f_leak_again := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_d, (Tstruct _doc noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _buf_init (Tfunction ((tptr (Tstruct _buf noattr)) :: nil) tvoid
                      cc_default))
    ((Eaddrof
       (Efield (Evar _d (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
       (tptr (Tstruct _buf noattr))) :: nil))
  (Ssequence
    (Scall None
      (Evar _buf_set (Tfunction ((tptr (Tstruct _buf noattr)) :: tint :: nil)
                       tvoid cc_default))
      ((Eaddrof
         (Efield (Evar _d (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
         (tptr (Tstruct _buf noattr))) :: (Etempvar _n tint) :: nil))
    (Ssequence
      (Scall None
        (Evar _buf_init (Tfunction ((tptr (Tstruct _buf noattr)) :: nil)
                          tvoid cc_default))
        ((Eaddrof
           (Efield (Evar _d (Tstruct _doc noattr)) _body
             (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) :: nil))
      (Ssequence
        (Scall None
          (Evar _buf_clear (Tfunction ((tptr (Tstruct _buf noattr)) :: nil)
                             tvoid cc_default))
          ((Eaddrof
             (Efield (Evar _d (Tstruct _doc noattr)) _body
               (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) :: nil))
        (Sreturn (Some (Etempvar _n tint)))))))
|}.

Definition f_leak_field := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_d, (Tstruct _doc noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _buf_init (Tfunction ((tptr (Tstruct _buf noattr)) :: nil) tvoid
                      cc_default))
    ((Eaddrof
       (Efield (Evar _d (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
       (tptr (Tstruct _buf noattr))) :: nil))
  (Ssequence
    (Scall None
      (Evar _buf_set (Tfunction ((tptr (Tstruct _buf noattr)) :: tint :: nil)
                       tvoid cc_default))
      ((Eaddrof
         (Efield (Evar _d (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
         (tptr (Tstruct _buf noattr))) :: (Etempvar _n tint) :: nil))
    (Ssequence
      (Sassign
        (Efield
          (Efield (Evar _d (Tstruct _doc noattr)) _body
            (Tstruct _buf noattr)) _data (tptr tschar))
        (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Scall None
          (Evar _buf_clear (Tfunction ((tptr (Tstruct _buf noattr)) :: nil)
                             tvoid cc_default))
          ((Eaddrof
             (Efield (Evar _d (Tstruct _doc noattr)) _body
               (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) :: nil))
        (Sreturn (Some (Etempvar _n tint)))))))
|}.

Definition f_leak_other := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_d, (Tstruct _doc noattr)) :: (_e, (Tstruct _doc noattr)) ::
              nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _buf_init (Tfunction ((tptr (Tstruct _buf noattr)) :: nil) tvoid
                      cc_default))
    ((Eaddrof
       (Efield (Evar _d (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
       (tptr (Tstruct _buf noattr))) :: nil))
  (Ssequence
    (Scall None
      (Evar _buf_init (Tfunction ((tptr (Tstruct _buf noattr)) :: nil) tvoid
                        cc_default))
      ((Eaddrof
         (Efield (Evar _e (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
         (tptr (Tstruct _buf noattr))) :: nil))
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
          (Evar _buf_set (Tfunction
                           ((tptr (Tstruct _buf noattr)) :: tint :: nil)
                           tvoid cc_default))
          ((Eaddrof
             (Efield (Evar _e (Tstruct _doc noattr)) _body
               (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) ::
           (Etempvar _n tint) :: nil))
        (Ssequence
          (Scall None
            (Evar _buf_clear (Tfunction ((tptr (Tstruct _buf noattr)) :: nil)
                               tvoid cc_default))
            ((Eaddrof
               (Efield (Evar _d (Tstruct _doc noattr)) _body
                 (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) :: nil))
          (Sreturn (Some (Etempvar _n tint))))))))
|}.

Definition f_leak_pair := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_p, (Tstruct _pair noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _buf_init (Tfunction ((tptr (Tstruct _buf noattr)) :: nil) tvoid
                      cc_default))
    ((Eaddrof
       (Efield (Evar _p (Tstruct _pair noattr)) _left (Tstruct _buf noattr))
       (tptr (Tstruct _buf noattr))) :: nil))
  (Ssequence
    (Scall None
      (Evar _buf_init (Tfunction ((tptr (Tstruct _buf noattr)) :: nil) tvoid
                        cc_default))
      ((Eaddrof
         (Efield (Evar _p (Tstruct _pair noattr)) _right
           (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) :: nil))
    (Ssequence
      (Scall None
        (Evar _buf_set (Tfunction
                         ((tptr (Tstruct _buf noattr)) :: tint :: nil) tvoid
                         cc_default))
        ((Eaddrof
           (Efield (Evar _p (Tstruct _pair noattr)) _left
             (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) ::
         (Etempvar _n tint) :: nil))
      (Ssequence
        (Scall None
          (Evar _buf_set (Tfunction
                           ((tptr (Tstruct _buf noattr)) :: tint :: nil)
                           tvoid cc_default))
          ((Eaddrof
             (Efield (Evar _p (Tstruct _pair noattr)) _right
               (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) ::
           (Etempvar _n tint) :: nil))
        (Scall None
          (Evar _buf_clear (Tfunction ((tptr (Tstruct _buf noattr)) :: nil)
                             tvoid cc_default))
          ((Eaddrof
             (Efield (Evar _p (Tstruct _pair noattr)) _right
               (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) :: nil))))))
|}.

Definition f_bad_use := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_d, (Tstruct _doc noattr)) :: nil);
  fn_temps := ((_p, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _buf_init (Tfunction ((tptr (Tstruct _buf noattr)) :: nil) tvoid
                      cc_default))
    ((Eaddrof
       (Efield (Evar _d (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
       (tptr (Tstruct _buf noattr))) :: nil))
  (Ssequence
    (Scall None
      (Evar _buf_set (Tfunction ((tptr (Tstruct _buf noattr)) :: tint :: nil)
                       tvoid cc_default))
      ((Eaddrof
         (Efield (Evar _d (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
         (tptr (Tstruct _buf noattr))) :: (Etempvar _n tint) :: nil))
    (Ssequence
      (Sset _p
        (Efield
          (Efield (Evar _d (Tstruct _doc noattr)) _body
            (Tstruct _buf noattr)) _data (tptr tschar)))
      (Ssequence
        (Scall None
          (Evar _buf_clear (Tfunction ((tptr (Tstruct _buf noattr)) :: nil)
                             tvoid cc_default))
          ((Eaddrof
             (Efield (Evar _d (Tstruct _doc noattr)) _body
               (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) :: nil))
        (Sreturn (Some (Ederef
                         (Ebinop Oadd (Etempvar _p (tptr tschar))
                           (Econst_int (Int.repr 0) tint) (tptr tschar))
                         tschar)))))))
|}.

Definition f_bad_old := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_d, (Tstruct _doc noattr)) :: nil);
  fn_temps := ((_p, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _buf_init (Tfunction ((tptr (Tstruct _buf noattr)) :: nil) tvoid
                      cc_default))
    ((Eaddrof
       (Efield (Evar _d (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
       (tptr (Tstruct _buf noattr))) :: nil))
  (Ssequence
    (Scall None
      (Evar _buf_set (Tfunction ((tptr (Tstruct _buf noattr)) :: tint :: nil)
                       tvoid cc_default))
      ((Eaddrof
         (Efield (Evar _d (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
         (tptr (Tstruct _buf noattr))) :: (Etempvar _n tint) :: nil))
    (Ssequence
      (Sset _p
        (Efield
          (Efield (Evar _d (Tstruct _doc noattr)) _body
            (Tstruct _buf noattr)) _data (tptr tschar)))
      (Ssequence
        (Scall None
          (Evar _buf_set (Tfunction
                           ((tptr (Tstruct _buf noattr)) :: tint :: nil)
                           tvoid cc_default))
          ((Eaddrof
             (Efield (Evar _d (Tstruct _doc noattr)) _body
               (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) ::
           (Ebinop Omul (Econst_int (Int.repr 2) tint) (Etempvar _n tint)
             tint) :: nil))
        (Ssequence
          (Sset _n
            (Ederef
              (Ebinop Oadd (Etempvar _p (tptr tschar))
                (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar))
          (Ssequence
            (Scall None
              (Evar _buf_clear (Tfunction
                                 ((tptr (Tstruct _buf noattr)) :: nil) tvoid
                                 cc_default))
              ((Eaddrof
                 (Efield (Evar _d (Tstruct _doc noattr)) _body
                   (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) ::
               nil))
            (Sreturn (Some (Etempvar _n tint)))))))))
|}.

Definition f_bad_twice := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_d, (Tstruct _doc noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _buf_init (Tfunction ((tptr (Tstruct _buf noattr)) :: nil) tvoid
                      cc_default))
    ((Eaddrof
       (Efield (Evar _d (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
       (tptr (Tstruct _buf noattr))) :: nil))
  (Ssequence
    (Scall None
      (Evar _buf_set (Tfunction ((tptr (Tstruct _buf noattr)) :: tint :: nil)
                       tvoid cc_default))
      ((Eaddrof
         (Efield (Evar _d (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
         (tptr (Tstruct _buf noattr))) :: (Etempvar _n tint) :: nil))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield
           (Efield (Evar _d (Tstruct _doc noattr)) _body
             (Tstruct _buf noattr)) _data (tptr tschar)) :: nil))
      (Scall None
        (Evar _buf_clear (Tfunction ((tptr (Tstruct _buf noattr)) :: nil)
                           tvoid cc_default))
        ((Eaddrof
           (Efield (Evar _d (Tstruct _doc noattr)) _body
             (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) :: nil)))))
|}.

Definition f_bad_copy := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_d, (Tstruct _doc noattr)) :: (_e, (Tstruct _doc noattr)) ::
              nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _buf_init (Tfunction ((tptr (Tstruct _buf noattr)) :: nil) tvoid
                      cc_default))
    ((Eaddrof
       (Efield (Evar _d (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
       (tptr (Tstruct _buf noattr))) :: nil))
  (Ssequence
    (Scall None
      (Evar _buf_set (Tfunction ((tptr (Tstruct _buf noattr)) :: tint :: nil)
                       tvoid cc_default))
      ((Eaddrof
         (Efield (Evar _d (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
         (tptr (Tstruct _buf noattr))) :: (Etempvar _n tint) :: nil))
    (Ssequence
      (Sassign (Evar _e (Tstruct _doc noattr))
        (Evar _d (Tstruct _doc noattr)))
      (Ssequence
        (Scall None
          (Evar _buf_clear (Tfunction ((tptr (Tstruct _buf noattr)) :: nil)
                             tvoid cc_default))
          ((Eaddrof
             (Efield (Evar _e (Tstruct _doc noattr)) _body
               (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) :: nil))
        (Scall None
          (Evar _buf_clear (Tfunction ((tptr (Tstruct _buf noattr)) :: nil)
                             tvoid cc_default))
          ((Eaddrof
             (Efield (Evar _d (Tstruct _doc noattr)) _body
               (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) :: nil))))))
|}.

Definition f_bad_both := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_out, (tptr (Tstruct _buf noattr))) :: (_n, tint) :: nil);
  fn_vars := ((_d, (Tstruct _doc noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _buf_init (Tfunction ((tptr (Tstruct _buf noattr)) :: nil) tvoid
                      cc_default))
    ((Eaddrof
       (Efield (Evar _d (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
       (tptr (Tstruct _buf noattr))) :: nil))
  (Ssequence
    (Scall None
      (Evar _buf_set (Tfunction ((tptr (Tstruct _buf noattr)) :: tint :: nil)
                       tvoid cc_default))
      ((Eaddrof
         (Efield (Evar _d (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
         (tptr (Tstruct _buf noattr))) :: (Etempvar _n tint) :: nil))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield
           (Ederef (Etempvar _out (tptr (Tstruct _buf noattr)))
             (Tstruct _buf noattr)) _data (tptr tschar)) :: nil))
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _out (tptr (Tstruct _buf noattr)))
              (Tstruct _buf noattr)) _data (tptr tschar))
          (Efield
            (Efield (Evar _d (Tstruct _doc noattr)) _body
              (Tstruct _buf noattr)) _data (tptr tschar)))
        (Scall None
          (Evar _buf_clear (Tfunction ((tptr (Tstruct _buf noattr)) :: nil)
                             tvoid cc_default))
          ((Eaddrof
             (Efield (Evar _d (Tstruct _doc noattr)) _body
               (Tstruct _buf noattr)) (tptr (Tstruct _buf noattr))) :: nil))))))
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
   noattr ::
 Composite _any Union
   (Member_plain _buf (Tstruct _buf noattr) ::
    Member_plain _numbers (tarray tlong 2) :: nil)
   noattr ::
 Composite _box Struct
   (Member_plain _kind tint :: Member_plain _any (Tunion _any noattr) :: nil)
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
 (_buf_init, Gfun(Internal f_buf_init)) ::
 (_buf_empty, Gfun(Internal f_buf_empty)) ::
 (_buf_clear, Gfun(Internal f_buf_clear)) ::
 (_buf_set, Gfun(Internal f_buf_set)) ::
 (_buf_first, Gfun(Internal f_buf_first)) ::
 (_ok_program, Gfun(Internal f_ok_program)) ::
 (_ok_deep, Gfun(Internal f_ok_deep)) ::
 (_ok_loop, Gfun(Internal f_ok_loop)) ::
 (_ok_early, Gfun(Internal f_ok_early)) ::
 (_ok_free, Gfun(Internal f_ok_free)) ::
 (_ok_return, Gfun(Internal f_ok_return)) ::
 (_ok_both, Gfun(Internal f_ok_both)) ::
 (_late_early, Gfun(Internal f_late_early)) ::
 (_late_pair, Gfun(Internal f_late_pair)) ::
 (_late_union, Gfun(Internal f_late_union)) ::
 (_leak_end, Gfun(Internal f_leak_end)) ::
 (_leak_early, Gfun(Internal f_leak_early)) ::
 (_buf_full, Gfun(Internal f_buf_full)) ::
 (_leak_full, Gfun(Internal f_leak_full)) ::
 (_leak_again, Gfun(Internal f_leak_again)) ::
 (_leak_field, Gfun(Internal f_leak_field)) ::
 (_leak_other, Gfun(Internal f_leak_other)) ::
 (_leak_pair, Gfun(Internal f_leak_pair)) ::
 (_bad_use, Gfun(Internal f_bad_use)) ::
 (_bad_old, Gfun(Internal f_bad_old)) ::
 (_bad_twice, Gfun(Internal f_bad_twice)) ::
 (_bad_copy, Gfun(Internal f_bad_copy)) ::
 (_bad_both, Gfun(Internal f_bad_both)) :: nil).

Definition public_idents : list ident :=
(_bad_both :: _bad_copy :: _bad_twice :: _bad_old :: _bad_use ::
 _leak_pair :: _leak_other :: _leak_field :: _leak_again :: _leak_full ::
 _buf_full :: _leak_early :: _leak_end :: _late_union :: _late_pair ::
 _late_early :: _ok_both :: _ok_return :: _ok_free :: _ok_early ::
 _ok_loop :: _ok_deep :: _ok_program :: _buf_first :: _buf_set ::
 _buf_clear :: _buf_empty :: _buf_init :: _free :: _malloc ::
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


