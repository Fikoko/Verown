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
  Definition source_file := "buffers.c".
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
Definition _bad_again : ident := $"bad_again".
Definition _bad_early_exit : ident := $"bad_early_exit".
Definition _bad_lost : ident := $"bad_lost".
Definition _bad_null : ident := $"bad_null".
Definition _bad_number : ident := $"bad_number".
Definition _bad_old_pointer : ident := $"bad_old_pointer".
Definition _bad_other : ident := $"bad_other".
Definition _bad_replaced : ident := $"bad_replaced".
Definition _bad_twice : ident := $"bad_twice".
Definition _bad_union : ident := $"bad_union".
Definition _bad_use : ident := $"bad_use".
Definition _bits : ident := $"bits".
Definition _buffer : ident := $"buffer".
Definition _cap : ident := $"cap".
Definition _data : ident := $"data".
Definition _either : ident := $"either".
Definition _first : ident := $"first".
Definition _free : ident := $"free".
Definition _i : ident := $"i".
Definition _id : ident := $"id".
Definition _inner : ident := $"inner".
Definition _len : ident := $"len".
Definition _m : ident := $"m".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _memcpy : ident := $"memcpy".
Definition _mixed : ident := $"mixed".
Definition _n : ident := $"n".
Definition _ok_again : ident := $"ok_again".
Definition _ok_grow : ident := $"ok_grow".
Definition _ok_grow_by_hand : ident := $"ok_grow_by_hand".
Definition _ok_grow_increment : ident := $"ok_grow_increment".
Definition _ok_grow_int : ident := $"ok_grow_int".
Definition _ok_length_after : ident := $"ok_length_after".
Definition _ok_nested : ident := $"ok_nested".
Definition _ok_reset : ident := $"ok_reset".
Definition _old : ident := $"old".
Definition _p : ident := $"p".
Definition _realloc : ident := $"realloc".
Definition _s : ident := $"s".
Definition _small : ident := $"small".
Definition _t : ident := $"t".
Definition _two : ident := $"two".
Definition _u : ident := $"u".
Definition _w : ident := $"w".
Definition _word : ident := $"word".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.

Definition f_ok_grow := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := ((_i, tint) :: (_cap, tulong) :: (_t, (tptr tschar)) ::
               (_t'2, (tptr tvoid)) :: (_t'1, tulong) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar))
    (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _len tulong)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _cap tulong)
        (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Ssequence
          (Sset _i (Econst_int (Int.repr 0) tint))
          (Sloop
            (Ssequence
              (Sifthenelse (Ebinop Olt (Etempvar _i tint) (Etempvar _n tint)
                             tint)
                Sskip
                Sbreak)
              (Ssequence
                (Sifthenelse (Ebinop Oeq
                               (Efield (Evar _b (Tstruct _buffer noattr))
                                 _len tulong)
                               (Efield (Evar _b (Tstruct _buffer noattr))
                                 _cap tulong) tint)
                  (Ssequence
                    (Ssequence
                      (Sifthenelse (Efield (Evar _b (Tstruct _buffer noattr))
                                     _cap tulong)
                        (Sset _t'1
                          (Ecast
                            (Ebinop Omul (Econst_int (Int.repr 2) tint)
                              (Efield (Evar _b (Tstruct _buffer noattr)) _cap
                                tulong) tulong) tulong))
                        (Sset _t'1
                          (Ecast (Econst_int (Int.repr 8) tint) tulong)))
                      (Sset _cap (Etempvar _t'1 tulong)))
                    (Ssequence
                      (Ssequence
                        (Scall (Some _t'2)
                          (Evar _realloc (Tfunction
                                           ((tptr tvoid) :: tulong :: nil)
                                           (tptr tvoid) cc_default))
                          ((Efield (Evar _b (Tstruct _buffer noattr)) _data
                             (tptr tschar)) :: (Etempvar _cap tulong) :: nil))
                        (Sset _t (Etempvar _t'2 (tptr tvoid))))
                      (Ssequence
                        (Sifthenelse (Eunop Onotbool
                                       (Etempvar _t (tptr tschar)) tint)
                          (Ssequence
                            (Scall None
                              (Evar _free (Tfunction ((tptr tvoid) :: nil)
                                            tvoid cc_default))
                              ((Efield (Evar _b (Tstruct _buffer noattr))
                                 _data (tptr tschar)) :: nil))
                            (Sreturn (Some (Econst_int (Int.repr 1) tint))))
                          Sskip)
                        (Ssequence
                          (Sassign
                            (Efield (Evar _b (Tstruct _buffer noattr)) _data
                              (tptr tschar)) (Etempvar _t (tptr tschar)))
                          (Sassign
                            (Efield (Evar _b (Tstruct _buffer noattr)) _cap
                              tulong) (Etempvar _cap tulong))))))
                  Sskip)
                (Ssequence
                  (Sassign
                    (Ederef
                      (Ebinop Oadd
                        (Efield (Evar _b (Tstruct _buffer noattr)) _data
                          (tptr tschar))
                        (Efield (Evar _b (Tstruct _buffer noattr)) _len
                          tulong) (tptr tschar)) tschar)
                    (Econst_int (Int.repr 120) tint))
                  (Sassign
                    (Efield (Evar _b (Tstruct _buffer noattr)) _len tulong)
                    (Ebinop Oadd
                      (Efield (Evar _b (Tstruct _buffer noattr)) _len tulong)
                      (Econst_int (Int.repr 1) tint) tulong)))))
            (Sset _i
              (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
                tint))))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar)) ::
             nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_ok_grow_increment := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := ((_i, tint) :: (_t, (tptr tschar)) :: (_t'2, tulong) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar))
    (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _len tulong)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _cap tulong)
        (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Ssequence
          (Sset _i (Econst_int (Int.repr 0) tint))
          (Sloop
            (Ssequence
              (Sifthenelse (Ebinop Olt (Etempvar _i tint) (Etempvar _n tint)
                             tint)
                Sskip
                Sbreak)
              (Ssequence
                (Sifthenelse (Ebinop Oeq
                               (Efield (Evar _b (Tstruct _buffer noattr))
                                 _len tulong)
                               (Efield (Evar _b (Tstruct _buffer noattr))
                                 _cap tulong) tint)
                  (Ssequence
                    (Ssequence
                      (Scall (Some _t'1)
                        (Evar _realloc (Tfunction
                                         ((tptr tvoid) :: tulong :: nil)
                                         (tptr tvoid) cc_default))
                        ((Efield (Evar _b (Tstruct _buffer noattr)) _data
                           (tptr tschar)) ::
                         (Ebinop Oadd
                           (Ebinop Omul (Econst_int (Int.repr 2) tint)
                             (Efield (Evar _b (Tstruct _buffer noattr)) _cap
                               tulong) tulong) (Econst_int (Int.repr 1) tint)
                           tulong) :: nil))
                      (Sset _t (Etempvar _t'1 (tptr tvoid))))
                    (Ssequence
                      (Sifthenelse (Eunop Onotbool
                                     (Etempvar _t (tptr tschar)) tint)
                        (Ssequence
                          (Scall None
                            (Evar _free (Tfunction ((tptr tvoid) :: nil)
                                          tvoid cc_default))
                            ((Efield (Evar _b (Tstruct _buffer noattr)) _data
                               (tptr tschar)) :: nil))
                          (Sreturn (Some (Econst_int (Int.repr 1) tint))))
                        Sskip)
                      (Ssequence
                        (Sassign
                          (Efield (Evar _b (Tstruct _buffer noattr)) _data
                            (tptr tschar)) (Etempvar _t (tptr tschar)))
                        (Sassign
                          (Efield (Evar _b (Tstruct _buffer noattr)) _cap
                            tulong)
                          (Ebinop Oadd
                            (Ebinop Omul (Econst_int (Int.repr 2) tint)
                              (Efield (Evar _b (Tstruct _buffer noattr)) _cap
                                tulong) tulong)
                            (Econst_int (Int.repr 1) tint) tulong)))))
                  Sskip)
                (Ssequence
                  (Ssequence
                    (Sset _t'2
                      (Efield (Evar _b (Tstruct _buffer noattr)) _len tulong))
                    (Sassign
                      (Efield (Evar _b (Tstruct _buffer noattr)) _len tulong)
                      (Ebinop Oadd (Etempvar _t'2 tulong)
                        (Econst_int (Int.repr 1) tint) tulong)))
                  (Sassign
                    (Ederef
                      (Ebinop Oadd
                        (Efield (Evar _b (Tstruct _buffer noattr)) _data
                          (tptr tschar)) (Etempvar _t'2 tulong)
                        (tptr tschar)) tschar)
                    (Econst_int (Int.repr 120) tint)))))
            (Sset _i
              (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
                tint))))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar)) ::
             nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_ok_grow_int := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _small noattr)) :: nil);
  fn_temps := ((_i, tint) :: (_t, (tptr tschar)) :: (_t'2, tint) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _b (Tstruct _small noattr)) _data (tptr tschar))
    (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Sassign (Efield (Evar _b (Tstruct _small noattr)) _len tint)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sassign (Efield (Evar _b (Tstruct _small noattr)) _cap tint)
        (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Ssequence
          (Sset _i (Econst_int (Int.repr 0) tint))
          (Sloop
            (Ssequence
              (Sifthenelse (Ebinop Olt (Etempvar _i tint) (Etempvar _n tint)
                             tint)
                Sskip
                Sbreak)
              (Ssequence
                (Sifthenelse (Ebinop Oeq
                               (Efield (Evar _b (Tstruct _small noattr)) _len
                                 tint)
                               (Efield (Evar _b (Tstruct _small noattr)) _cap
                                 tint) tint)
                  (Ssequence
                    (Ssequence
                      (Scall (Some _t'1)
                        (Evar _realloc (Tfunction
                                         ((tptr tvoid) :: tulong :: nil)
                                         (tptr tvoid) cc_default))
                        ((Efield (Evar _b (Tstruct _small noattr)) _data
                           (tptr tschar)) ::
                         (Ebinop Oadd
                           (Ebinop Omul (Econst_int (Int.repr 2) tint)
                             (Efield (Evar _b (Tstruct _small noattr)) _cap
                               tint) tint) (Econst_int (Int.repr 1) tint)
                           tint) :: nil))
                      (Sset _t (Etempvar _t'1 (tptr tvoid))))
                    (Ssequence
                      (Sifthenelse (Eunop Onotbool
                                     (Etempvar _t (tptr tschar)) tint)
                        (Ssequence
                          (Scall None
                            (Evar _free (Tfunction ((tptr tvoid) :: nil)
                                          tvoid cc_default))
                            ((Efield (Evar _b (Tstruct _small noattr)) _data
                               (tptr tschar)) :: nil))
                          (Sreturn (Some (Econst_int (Int.repr 1) tint))))
                        Sskip)
                      (Ssequence
                        (Sassign
                          (Efield (Evar _b (Tstruct _small noattr)) _data
                            (tptr tschar)) (Etempvar _t (tptr tschar)))
                        (Sassign
                          (Efield (Evar _b (Tstruct _small noattr)) _cap
                            tint)
                          (Ebinop Oadd
                            (Ebinop Omul (Econst_int (Int.repr 2) tint)
                              (Efield (Evar _b (Tstruct _small noattr)) _cap
                                tint) tint) (Econst_int (Int.repr 1) tint)
                            tint)))))
                  Sskip)
                (Ssequence
                  (Ssequence
                    (Sset _t'2
                      (Efield (Evar _b (Tstruct _small noattr)) _len tint))
                    (Sassign
                      (Efield (Evar _b (Tstruct _small noattr)) _len tint)
                      (Ebinop Oadd (Etempvar _t'2 tint)
                        (Econst_int (Int.repr 1) tint) tint)))
                  (Sassign
                    (Ederef
                      (Ebinop Oadd
                        (Efield (Evar _b (Tstruct _small noattr)) _data
                          (tptr tschar)) (Etempvar _t'2 tint) (tptr tschar))
                      tschar) (Econst_int (Int.repr 120) tint)))))
            (Sset _i
              (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
                tint))))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _b (Tstruct _small noattr)) _data (tptr tschar)) ::
             nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_ok_grow_by_hand := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := ((_i, tint) :: (_t, (tptr tschar)) :: (_t'3, tulong) ::
               (_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool
                   (Efield (Evar _b (Tstruct _buffer noattr)) _data
                     (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _len tulong)
        (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _cap tulong)
          (Econst_int (Int.repr 8) tint))
        (Ssequence
          (Ssequence
            (Sset _i (Econst_int (Int.repr 0) tint))
            (Sloop
              (Ssequence
                (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                               (Etempvar _n tint) tint)
                  Sskip
                  Sbreak)
                (Ssequence
                  (Sifthenelse (Ebinop Oeq
                                 (Efield (Evar _b (Tstruct _buffer noattr))
                                   _len tulong)
                                 (Efield (Evar _b (Tstruct _buffer noattr))
                                   _cap tulong) tint)
                    (Ssequence
                      (Ssequence
                        (Scall (Some _t'2)
                          (Evar _malloc (Tfunction (tulong :: nil)
                                          (tptr tvoid) cc_default))
                          ((Ebinop Omul (Econst_int (Int.repr 2) tint)
                             (Efield (Evar _b (Tstruct _buffer noattr)) _cap
                               tulong) tulong) :: nil))
                        (Sset _t (Etempvar _t'2 (tptr tvoid))))
                      (Ssequence
                        (Sifthenelse (Eunop Onotbool
                                       (Etempvar _t (tptr tschar)) tint)
                          (Ssequence
                            (Scall None
                              (Evar _free (Tfunction ((tptr tvoid) :: nil)
                                            tvoid cc_default))
                              ((Efield (Evar _b (Tstruct _buffer noattr))
                                 _data (tptr tschar)) :: nil))
                            (Sreturn (Some (Econst_int (Int.repr 1) tint))))
                          Sskip)
                        (Ssequence
                          (Scall None
                            (Evar _memcpy (Tfunction
                                            ((tptr tvoid) :: (tptr tvoid) ::
                                             tulong :: nil) (tptr tvoid)
                                            cc_default))
                            ((Etempvar _t (tptr tschar)) ::
                             (Efield (Evar _b (Tstruct _buffer noattr)) _data
                               (tptr tschar)) ::
                             (Efield (Evar _b (Tstruct _buffer noattr)) _len
                               tulong) :: nil))
                          (Ssequence
                            (Scall None
                              (Evar _free (Tfunction ((tptr tvoid) :: nil)
                                            tvoid cc_default))
                              ((Efield (Evar _b (Tstruct _buffer noattr))
                                 _data (tptr tschar)) :: nil))
                            (Ssequence
                              (Sassign
                                (Efield (Evar _b (Tstruct _buffer noattr))
                                  _data (tptr tschar))
                                (Etempvar _t (tptr tschar)))
                              (Sassign
                                (Efield (Evar _b (Tstruct _buffer noattr))
                                  _cap tulong)
                                (Ebinop Omul
                                  (Efield (Evar _b (Tstruct _buffer noattr))
                                    _cap tulong)
                                  (Econst_int (Int.repr 2) tint) tulong)))))))
                    Sskip)
                  (Ssequence
                    (Ssequence
                      (Sset _t'3
                        (Efield (Evar _b (Tstruct _buffer noattr)) _len
                          tulong))
                      (Sassign
                        (Efield (Evar _b (Tstruct _buffer noattr)) _len
                          tulong)
                        (Ebinop Oadd (Etempvar _t'3 tulong)
                          (Econst_int (Int.repr 1) tint) tulong)))
                    (Sassign
                      (Ederef
                        (Ebinop Oadd
                          (Efield (Evar _b (Tstruct _buffer noattr)) _data
                            (tptr tschar)) (Etempvar _t'3 tulong)
                          (tptr tschar)) tschar)
                      (Econst_int (Int.repr 120) tint)))))
              (Sset _i
                (Ebinop Oadd (Etempvar _i tint)
                  (Econst_int (Int.repr 1) tint) tint))))
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Efield (Evar _b (Tstruct _buffer noattr)) _data
                 (tptr tschar)) :: nil))
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))
|}.

Definition f_ok_again := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := ((_i, tint) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _len tulong)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Ssequence
      (Sset _i (Econst_int (Int.repr 0) tint))
      (Sloop
        (Ssequence
          (Sifthenelse (Ebinop Olt (Etempvar _i tint) (Etempvar _n tint)
                         tint)
            Sskip
            Sbreak)
          (Ssequence
            (Ssequence
              (Scall (Some _t'1)
                (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                                cc_default))
                ((Econst_int (Int.repr 8) tint) :: nil))
              (Sassign
                (Efield (Evar _b (Tstruct _buffer noattr)) _data
                  (tptr tschar)) (Etempvar _t'1 (tptr tvoid))))
            (Ssequence
              (Sifthenelse (Eunop Onotbool
                             (Efield (Evar _b (Tstruct _buffer noattr)) _data
                               (tptr tschar)) tint)
                (Sreturn (Some (Econst_int (Int.repr 1) tint)))
                Sskip)
              (Ssequence
                (Sassign
                  (Ederef
                    (Ebinop Oadd
                      (Efield (Evar _b (Tstruct _buffer noattr)) _data
                        (tptr tschar)) (Econst_int (Int.repr 0) tint)
                      (tptr tschar)) tschar) (Econst_int (Int.repr 0) tint))
                (Ssequence
                  (Sassign
                    (Efield (Evar _b (Tstruct _buffer noattr)) _len tulong)
                    (Ebinop Oadd
                      (Efield (Evar _b (Tstruct _buffer noattr)) _len tulong)
                      (Econst_int (Int.repr 1) tint) tulong))
                  (Scall None
                    (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                  cc_default))
                    ((Efield (Evar _b (Tstruct _buffer noattr)) _data
                       (tptr tschar)) :: nil)))))))
        (Sset _i
          (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
            tint))))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_ok_nested := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_s, (Tstruct _inner noattr)) :: nil);
  fn_temps := ((_i, tint) :: (_t, (tptr tschar)) :: (_t'3, tulong) ::
               (_t'2, (tptr tvoid)) :: (_t'1, tulong) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _s (Tstruct _inner noattr)) _id tint)
    (Econst_int (Int.repr 1) tint))
  (Ssequence
    (Sassign
      (Efield
        (Efield (Evar _s (Tstruct _inner noattr)) _b
          (Tstruct _buffer noattr)) _data (tptr tschar))
      (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
    (Ssequence
      (Ssequence
        (Ssequence
          (Sset _t'1 (Ecast (Econst_int (Int.repr 0) tint) tulong))
          (Sassign
            (Efield
              (Efield (Evar _s (Tstruct _inner noattr)) _b
                (Tstruct _buffer noattr)) _cap tulong)
            (Etempvar _t'1 tulong)))
        (Sassign
          (Efield
            (Efield (Evar _s (Tstruct _inner noattr)) _b
              (Tstruct _buffer noattr)) _len tulong) (Etempvar _t'1 tulong)))
      (Ssequence
        (Ssequence
          (Sset _i (Econst_int (Int.repr 0) tint))
          (Sloop
            (Ssequence
              (Sifthenelse (Ebinop Olt (Etempvar _i tint) (Etempvar _n tint)
                             tint)
                Sskip
                Sbreak)
              (Ssequence
                (Sifthenelse (Ebinop Oeq
                               (Efield
                                 (Efield (Evar _s (Tstruct _inner noattr)) _b
                                   (Tstruct _buffer noattr)) _len tulong)
                               (Efield
                                 (Efield (Evar _s (Tstruct _inner noattr)) _b
                                   (Tstruct _buffer noattr)) _cap tulong)
                               tint)
                  (Ssequence
                    (Ssequence
                      (Scall (Some _t'2)
                        (Evar _realloc (Tfunction
                                         ((tptr tvoid) :: tulong :: nil)
                                         (tptr tvoid) cc_default))
                        ((Efield
                           (Efield (Evar _s (Tstruct _inner noattr)) _b
                             (Tstruct _buffer noattr)) _data (tptr tschar)) ::
                         (Ebinop Oadd
                           (Ebinop Omul (Econst_int (Int.repr 2) tint)
                             (Efield
                               (Efield (Evar _s (Tstruct _inner noattr)) _b
                                 (Tstruct _buffer noattr)) _cap tulong)
                             tulong) (Econst_int (Int.repr 1) tint) tulong) ::
                         nil))
                      (Sset _t (Etempvar _t'2 (tptr tvoid))))
                    (Ssequence
                      (Sifthenelse (Eunop Onotbool
                                     (Etempvar _t (tptr tschar)) tint)
                        (Ssequence
                          (Scall None
                            (Evar _free (Tfunction ((tptr tvoid) :: nil)
                                          tvoid cc_default))
                            ((Efield
                               (Efield (Evar _s (Tstruct _inner noattr)) _b
                                 (Tstruct _buffer noattr)) _data
                               (tptr tschar)) :: nil))
                          (Sreturn (Some (Econst_int (Int.repr 1) tint))))
                        Sskip)
                      (Ssequence
                        (Sassign
                          (Efield
                            (Efield (Evar _s (Tstruct _inner noattr)) _b
                              (Tstruct _buffer noattr)) _data (tptr tschar))
                          (Etempvar _t (tptr tschar)))
                        (Sassign
                          (Efield
                            (Efield (Evar _s (Tstruct _inner noattr)) _b
                              (Tstruct _buffer noattr)) _cap tulong)
                          (Ebinop Oadd
                            (Ebinop Omul (Econst_int (Int.repr 2) tint)
                              (Efield
                                (Efield (Evar _s (Tstruct _inner noattr)) _b
                                  (Tstruct _buffer noattr)) _cap tulong)
                              tulong) (Econst_int (Int.repr 1) tint) tulong)))))
                  Sskip)
                (Ssequence
                  (Ssequence
                    (Sset _t'3
                      (Efield
                        (Efield (Evar _s (Tstruct _inner noattr)) _b
                          (Tstruct _buffer noattr)) _len tulong))
                    (Sassign
                      (Efield
                        (Efield (Evar _s (Tstruct _inner noattr)) _b
                          (Tstruct _buffer noattr)) _len tulong)
                      (Ebinop Oadd (Etempvar _t'3 tulong)
                        (Econst_int (Int.repr 1) tint) tulong)))
                  (Sassign
                    (Ederef
                      (Ebinop Oadd
                        (Efield
                          (Efield (Evar _s (Tstruct _inner noattr)) _b
                            (Tstruct _buffer noattr)) _data (tptr tschar))
                        (Etempvar _t'3 tulong) (tptr tschar)) tschar)
                    (Econst_int (Int.repr 120) tint)))))
            (Sset _i
              (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
                tint))))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield
               (Efield (Evar _s (Tstruct _inner noattr)) _b
                 (Tstruct _buffer noattr)) _data (tptr tschar)) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_ok_reset := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _len tulong)
      (Econst_int (Int.repr 3) tint))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar)) ::
         nil))
      (Ssequence
        (Sassign
          (Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar))
          (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
        (Ssequence
          (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _len tulong)
            (Econst_int (Int.repr 0) tint))
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Efield (Evar _b (Tstruct _buffer noattr)) _data
                 (tptr tschar)) :: nil))
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))
|}.

Definition f_ok_length_after := {|
  fn_return := tulong;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := ((_n, tulong) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _len tulong)
      (Econst_int (Int.repr 3) tint))
    (Ssequence
      (Sset _n (Efield (Evar _b (Tstruct _buffer noattr)) _len tulong))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar)) ::
           nil))
        (Sreturn (Some (Ebinop Oadd (Etempvar _n tulong)
                         (Efield (Evar _b (Tstruct _buffer noattr)) _len
                           tulong) tulong)))))))
|}.

Definition f_bad_lost := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := ((_i, tint) :: (_t'2, tulong) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar))
    (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _len tulong)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _cap tulong)
        (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Ssequence
          (Sset _i (Econst_int (Int.repr 0) tint))
          (Sloop
            (Ssequence
              (Sifthenelse (Ebinop Olt (Etempvar _i tint) (Etempvar _n tint)
                             tint)
                Sskip
                Sbreak)
              (Ssequence
                (Ssequence
                  (Scall (Some _t'1)
                    (Evar _realloc (Tfunction ((tptr tvoid) :: tulong :: nil)
                                     (tptr tvoid) cc_default))
                    ((Efield (Evar _b (Tstruct _buffer noattr)) _data
                       (tptr tschar)) ::
                     (Ebinop Oadd
                       (Efield (Evar _b (Tstruct _buffer noattr)) _len
                         tulong) (Econst_int (Int.repr 1) tint) tulong) ::
                     nil))
                  (Sassign
                    (Efield (Evar _b (Tstruct _buffer noattr)) _data
                      (tptr tschar)) (Etempvar _t'1 (tptr tvoid))))
                (Ssequence
                  (Sifthenelse (Eunop Onotbool
                                 (Efield (Evar _b (Tstruct _buffer noattr))
                                   _data (tptr tschar)) tint)
                    (Sreturn (Some (Econst_int (Int.repr 1) tint)))
                    Sskip)
                  (Ssequence
                    (Ssequence
                      (Sset _t'2
                        (Efield (Evar _b (Tstruct _buffer noattr)) _len
                          tulong))
                      (Sassign
                        (Efield (Evar _b (Tstruct _buffer noattr)) _len
                          tulong)
                        (Ebinop Oadd (Etempvar _t'2 tulong)
                          (Econst_int (Int.repr 1) tint) tulong)))
                    (Sassign
                      (Ederef
                        (Ebinop Oadd
                          (Efield (Evar _b (Tstruct _buffer noattr)) _data
                            (tptr tschar)) (Etempvar _t'2 tulong)
                          (tptr tschar)) tschar)
                      (Econst_int (Int.repr 120) tint))))))
            (Sset _i
              (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
                tint))))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar)) ::
             nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_bad_replaced := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := ((_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _len tulong)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 16) tint) :: nil))
        (Sassign
          (Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar))
          (Etempvar _t'2 (tptr tvoid))))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar)) ::
           nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_bad_null := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar))
      (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar)) ::
         nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_bad_again := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := ((_i, tint) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar))
    (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _len tulong)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _cap tulong)
        (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Ssequence
          (Sset _i (Econst_int (Int.repr 0) tint))
          (Sloop
            (Ssequence
              (Sifthenelse (Ebinop Olt (Etempvar _i tint) (Etempvar _n tint)
                             tint)
                Sskip
                Sbreak)
              (Ssequence
                (Scall (Some _t'1)
                  (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                                  cc_default))
                  ((Econst_int (Int.repr 8) tint) :: nil))
                (Sassign
                  (Efield (Evar _b (Tstruct _buffer noattr)) _data
                    (tptr tschar)) (Etempvar _t'1 (tptr tvoid)))))
            (Sset _i
              (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
                tint))))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar)) ::
             nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_bad_early_exit := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := ((_i, tint) :: (_t, (tptr tschar)) :: (_t'2, tulong) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar))
    (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _len tulong)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _cap tulong)
        (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Ssequence
          (Sset _i (Econst_int (Int.repr 0) tint))
          (Sloop
            (Ssequence
              (Sifthenelse (Ebinop Olt (Etempvar _i tint) (Etempvar _n tint)
                             tint)
                Sskip
                Sbreak)
              (Ssequence
                (Ssequence
                  (Scall (Some _t'1)
                    (Evar _realloc (Tfunction ((tptr tvoid) :: tulong :: nil)
                                     (tptr tvoid) cc_default))
                    ((Efield (Evar _b (Tstruct _buffer noattr)) _data
                       (tptr tschar)) ::
                     (Ebinop Oadd
                       (Efield (Evar _b (Tstruct _buffer noattr)) _len
                         tulong) (Econst_int (Int.repr 1) tint) tulong) ::
                     nil))
                  (Sset _t (Etempvar _t'1 (tptr tvoid))))
                (Ssequence
                  (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar))
                                 tint)
                    (Sreturn (Some (Econst_int (Int.repr 1) tint)))
                    Sskip)
                  (Ssequence
                    (Sassign
                      (Efield (Evar _b (Tstruct _buffer noattr)) _data
                        (tptr tschar)) (Etempvar _t (tptr tschar)))
                    (Ssequence
                      (Ssequence
                        (Sset _t'2
                          (Efield (Evar _b (Tstruct _buffer noattr)) _len
                            tulong))
                        (Sassign
                          (Efield (Evar _b (Tstruct _buffer noattr)) _len
                            tulong)
                          (Ebinop Oadd (Etempvar _t'2 tulong)
                            (Econst_int (Int.repr 1) tint) tulong)))
                      (Sassign
                        (Ederef
                          (Ebinop Oadd
                            (Efield (Evar _b (Tstruct _buffer noattr)) _data
                              (tptr tschar)) (Etempvar _t'2 tulong)
                            (tptr tschar)) tschar)
                        (Econst_int (Int.repr 120) tint)))))))
            (Sset _i
              (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
                tint))))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar)) ::
             nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_bad_old_pointer := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := ((_first, (tptr tschar)) :: (_t, (tptr tschar)) ::
               (_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool
                   (Efield (Evar _b (Tstruct _buffer noattr)) _data
                     (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sset _first
        (Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar)))
      (Ssequence
        (Ssequence
          (Scall (Some _t'2)
            (Evar _realloc (Tfunction ((tptr tvoid) :: tulong :: nil)
                             (tptr tvoid) cc_default))
            ((Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar)) ::
             (Econst_int (Int.repr 16) tint) :: nil))
          (Sset _t (Etempvar _t'2 (tptr tvoid))))
        (Ssequence
          (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
            (Ssequence
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Efield (Evar _b (Tstruct _buffer noattr)) _data
                   (tptr tschar)) :: nil))
              (Sreturn (Some (Econst_int (Int.repr 1) tint))))
            Sskip)
          (Ssequence
            (Sassign
              (Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar))
              (Etempvar _t (tptr tschar)))
            (Ssequence
              (Sassign (Ederef (Etempvar _first (tptr tschar)) tschar)
                (Econst_int (Int.repr 120) tint))
              (Ssequence
                (Scall None
                  (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                cc_default))
                  ((Efield (Evar _b (Tstruct _buffer noattr)) _data
                     (tptr tschar)) :: nil))
                (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))))
|}.

Definition f_bad_twice := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar)) ::
       nil))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar)) ::
         nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_bad_use := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool
                   (Efield (Evar _b (Tstruct _buffer noattr)) _data
                     (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _len tulong)
        (Econst_int (Int.repr 1) tint))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar)) ::
           nil))
        (Ssequence
          (Sassign
            (Ederef
              (Ebinop Oadd
                (Efield (Evar _b (Tstruct _buffer noattr)) _data
                  (tptr tschar))
                (Efield (Evar _b (Tstruct _buffer noattr)) _len tulong)
                (tptr tschar)) tschar) (Econst_int (Int.repr 0) tint))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_bad_other := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_b, (Tstruct _two noattr)) :: nil);
  fn_temps := ((_t, (tptr tschar)) :: (_t'2, (tptr tvoid)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sassign (Efield (Evar _b (Tstruct _two noattr)) _data (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool
                   (Efield (Evar _b (Tstruct _two noattr)) _data
                     (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sassign (Efield (Evar _b (Tstruct _two noattr)) _old (tptr tschar))
        (Efield (Evar _b (Tstruct _two noattr)) _data (tptr tschar)))
      (Ssequence
        (Ssequence
          (Scall (Some _t'2)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 16) tint) :: nil))
          (Sset _t (Etempvar _t'2 (tptr tvoid))))
        (Ssequence
          (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
            (Ssequence
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Efield (Evar _b (Tstruct _two noattr)) _data (tptr tschar)) ::
                 nil))
              (Sreturn (Some (Econst_int (Int.repr 1) tint))))
            Sskip)
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Efield (Evar _b (Tstruct _two noattr)) _data (tptr tschar)) ::
               nil))
            (Ssequence
              (Sassign
                (Efield (Evar _b (Tstruct _two noattr)) _data (tptr tschar))
                (Etempvar _t (tptr tschar)))
              (Ssequence
                (Sassign
                  (Ederef
                    (Efield (Evar _b (Tstruct _two noattr)) _old
                      (tptr tschar)) tschar)
                  (Econst_int (Int.repr 120) tint))
                (Ssequence
                  (Scall None
                    (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                  cc_default))
                    ((Efield (Evar _b (Tstruct _two noattr)) _data
                       (tptr tschar)) :: nil))
                  (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))))))
|}.

Definition f_bad_number := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_w, (Tstruct _word noattr)) :: nil);
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sassign (Efield (Evar _w (Tstruct _word noattr)) _bits tulong)
        (Ecast (Etempvar _p (tptr tschar)) tulong))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))
        (Ssequence
          (Sassign
            (Ederef
              (Ecast (Efield (Evar _w (Tstruct _word noattr)) _bits tulong)
                (tptr tschar)) tschar) (Econst_int (Int.repr 120) tint))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_bad_union := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_m, (Tstruct _mixed noattr)) :: nil);
  fn_temps := ((_n, tulong) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sassign
      (Efield
        (Efield (Evar _m (Tstruct _mixed noattr)) _u (Tunion _either noattr))
        _p (tptr tschar)) (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool
                   (Efield
                     (Efield (Evar _m (Tstruct _mixed noattr)) _u
                       (Tunion _either noattr)) _p (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sset _n
        (Efield
          (Efield (Evar _m (Tstruct _mixed noattr)) _u
            (Tunion _either noattr)) _n tulong))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield
             (Efield (Evar _m (Tstruct _mixed noattr)) _u
               (Tunion _either noattr)) _p (tptr tschar)) :: nil))
        (Ssequence
          (Sassign (Ederef (Ecast (Etempvar _n tulong) (tptr tschar)) tschar)
            (Econst_int (Int.repr 120) tint))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition composites : list composite_definition :=
(Composite _buffer Struct
   (Member_plain _data (tptr tschar) :: Member_plain _len tulong ::
    Member_plain _cap tulong :: nil)
   noattr ::
 Composite _small Struct
   (Member_plain _data (tptr tschar) :: Member_plain _len tint ::
    Member_plain _cap tint :: nil)
   noattr ::
 Composite _two Struct
   (Member_plain _data (tptr tschar) :: Member_plain _old (tptr tschar) ::
    Member_plain _len tulong :: nil)
   noattr ::
 Composite _inner Struct
   (Member_plain _b (Tstruct _buffer noattr) :: Member_plain _id tint :: nil)
   noattr ::
 Composite _word Struct
   (Member_plain _bits tulong :: Member_plain _len tulong :: nil)
   noattr ::
 Composite _either Union
   (Member_plain _p (tptr tschar) :: Member_plain _n tulong :: nil)
   noattr ::
 Composite _mixed Struct
   (Member_plain _u (Tunion _either noattr) :: Member_plain _len tulong ::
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
 (_realloc,
   Gfun(External (EF_external "realloc"
                   (mksignature (AST.Xptr :: AST.Xlong :: nil) AST.Xptr
                     cc_default)) ((tptr tvoid) :: tulong :: nil)
     (tptr tvoid) cc_default)) ::
 (_free, Gfun(External EF_free ((tptr tvoid) :: nil) tvoid cc_default)) ::
 (_memcpy,
   Gfun(External (EF_external "memcpy"
                   (mksignature (AST.Xptr :: AST.Xptr :: AST.Xlong :: nil)
                     AST.Xptr cc_default))
     ((tptr tvoid) :: (tptr tvoid) :: tulong :: nil) (tptr tvoid)
     cc_default)) :: (_ok_grow, Gfun(Internal f_ok_grow)) ::
 (_ok_grow_increment, Gfun(Internal f_ok_grow_increment)) ::
 (_ok_grow_int, Gfun(Internal f_ok_grow_int)) ::
 (_ok_grow_by_hand, Gfun(Internal f_ok_grow_by_hand)) ::
 (_ok_again, Gfun(Internal f_ok_again)) ::
 (_ok_nested, Gfun(Internal f_ok_nested)) ::
 (_ok_reset, Gfun(Internal f_ok_reset)) ::
 (_ok_length_after, Gfun(Internal f_ok_length_after)) ::
 (_bad_lost, Gfun(Internal f_bad_lost)) ::
 (_bad_replaced, Gfun(Internal f_bad_replaced)) ::
 (_bad_null, Gfun(Internal f_bad_null)) ::
 (_bad_again, Gfun(Internal f_bad_again)) ::
 (_bad_early_exit, Gfun(Internal f_bad_early_exit)) ::
 (_bad_old_pointer, Gfun(Internal f_bad_old_pointer)) ::
 (_bad_twice, Gfun(Internal f_bad_twice)) ::
 (_bad_use, Gfun(Internal f_bad_use)) ::
 (_bad_other, Gfun(Internal f_bad_other)) ::
 (_bad_number, Gfun(Internal f_bad_number)) ::
 (_bad_union, Gfun(Internal f_bad_union)) :: nil).

Definition public_idents : list ident :=
(_bad_union :: _bad_number :: _bad_other :: _bad_use :: _bad_twice ::
 _bad_old_pointer :: _bad_early_exit :: _bad_again :: _bad_null ::
 _bad_replaced :: _bad_lost :: _ok_length_after :: _ok_reset :: _ok_nested ::
 _ok_again :: _ok_grow_by_hand :: _ok_grow_int :: _ok_grow_increment ::
 _ok_grow :: _memcpy :: _free :: _realloc :: _malloc :: ___builtin_debug ::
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


