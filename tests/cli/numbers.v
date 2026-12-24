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
  Definition source_file := "numbers.c".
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
Definition ___errno_location : ident := $"__errno_location".
Definition ___stringlit_1 : ident := $"__stringlit_1".
Definition ___stringlit_2 : ident := $"__stringlit_2".
Definition ___stringlit_3 : ident := $"__stringlit_3".
Definition ___stringlit_4 : ident := $"__stringlit_4".
Definition ___stringlit_5 : ident := $"__stringlit_5".
Definition ___stringlit_6 : ident := $"__stringlit_6".
Definition ___tm_gmtoff : ident := $"__tm_gmtoff".
Definition ___tm_zone : ident := $"__tm_zone".
Definition _a : ident := $"a".
Definition _b : ident := $"b".
Definition _bad_end_after_free : ident := $"bad_end_after_free".
Definition _bad_free_end : ident := $"bad_free_end".
Definition _bad_global_end : ident := $"bad_global_end".
Definition _bad_leak : ident := $"bad_leak".
Definition _bad_time_after_free : ident := $"bad_time_after_free".
Definition _buffer : ident := $"buffer".
Definition _clock_gettime : ident := $"clock_gettime".
Definition _count : ident := $"count".
Definition _end : ident := $"end".
Definition _free : ident := $"free".
Definition _last : ident := $"last".
Definition _localtime_r : ident := $"localtime_r".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _more : ident := $"more".
Definition _n : ident := $"n".
Definition _nanosleep : ident := $"nanosleep".
Definition _now : ident := $"now".
Definition _ok_date : ident := $"ok_date".
Definition _ok_end : ident := $"ok_end".
Definition _ok_loop : ident := $"ok_loop".
Definition _ok_no_end : ident := $"ok_no_end".
Definition _ok_not_tracked : ident := $"ok_not_tracked".
Definition _ok_time : ident := $"ok_time".
Definition _parts : ident := $"parts".
Definition _passed : ident := $"passed".
Definition _pause : ident := $"pause".
Definition _puts : ident := $"puts".
Definition _start : ident := $"start".
Definition _strdup : ident := $"strdup".
Definition _strftime : ident := $"strftime".
Definition _strtod : ident := $"strtod".
Definition _strtol : ident := $"strtol".
Definition _strtoll : ident := $"strtoll".
Definition _strtoull : ident := $"strtoull".
Definition _text : ident := $"text".
Definition _time : ident := $"time".
Definition _timespec : ident := $"timespec".
Definition _tm : ident := $"tm".
Definition _tm_hour : ident := $"tm_hour".
Definition _tm_isdst : ident := $"tm_isdst".
Definition _tm_mday : ident := $"tm_mday".
Definition _tm_min : ident := $"tm_min".
Definition _tm_mon : ident := $"tm_mon".
Definition _tm_sec : ident := $"tm_sec".
Definition _tm_wday : ident := $"tm_wday".
Definition _tm_yday : ident := $"tm_yday".
Definition _tm_year : ident := $"tm_year".
Definition _tv_nsec : ident := $"tv_nsec".
Definition _tv_sec : ident := $"tv_sec".
Definition _x : ident := $"x".
Definition _t'1 : ident := 128%positive.
Definition _t'10 : ident := 137%positive.
Definition _t'11 : ident := 138%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.
Definition _t'4 : ident := 131%positive.
Definition _t'5 : ident := 132%positive.
Definition _t'6 : ident := 133%positive.
Definition _t'7 : ident := 134%positive.
Definition _t'8 : ident := 135%positive.
Definition _t'9 : ident := 136%positive.

Definition v___stringlit_5 := {|
  gvar_info := (tarray tschar 2);
  gvar_init := (Init_int8 (Int.repr 120) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_6 := {|
  gvar_info := (tarray tschar 3);
  gvar_init := (Init_int8 (Int.repr 49) :: Init_int8 (Int.repr 50) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_4 := {|
  gvar_info := (tarray tschar 9);
  gvar_init := (Init_int8 (Int.repr 37) :: Init_int8 (Int.repr 89) ::
                Init_int8 (Int.repr 45) :: Init_int8 (Int.repr 37) ::
                Init_int8 (Int.repr 109) :: Init_int8 (Int.repr 45) ::
                Init_int8 (Int.repr 37) :: Init_int8 (Int.repr 100) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_2 := {|
  gvar_info := (tarray tschar 4);
  gvar_init := (Init_int8 (Int.repr 55) :: Init_int8 (Int.repr 46) ::
                Init_int8 (Int.repr 53) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_3 := {|
  gvar_info := (tarray tschar 6);
  gvar_init := (Init_int8 (Int.repr 49) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 50) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 51) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_1 := {|
  gvar_info := (tarray tschar 6);
  gvar_init := (Init_int8 (Int.repr 49) :: Init_int8 (Int.repr 50) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 51) ::
                Init_int8 (Int.repr 52) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition f_ok_end := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_end, (tptr tschar)) :: nil);
  fn_temps := ((_text, (tptr tschar)) :: (_a, tlong) :: (_more, tint) ::
               (_b, tlong) :: (_t'7, tlong) :: (_t'6, tlong) ::
               (_t'5, tint) :: (_t'4, (tptr tint)) :: (_t'3, tlong) ::
               (_t'2, (tptr tint)) :: (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _strdup (Tfunction ((tptr tschar) :: nil) (tptr tschar)
                      cc_default))
      ((Evar ___stringlit_1 (tarray tschar 6)) :: nil))
    (Sset _text (Etempvar _t'1 (tptr tschar))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _text (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar ___errno_location (Tfunction nil (tptr tint) cc_default))
          nil)
        (Sassign (Ederef (Etempvar _t'2 (tptr tint)) tint)
          (Econst_int (Int.repr 0) tint)))
      (Ssequence
        (Ssequence
          (Scall (Some _t'3)
            (Evar _strtol (Tfunction
                            ((tptr tschar) :: (tptr (tptr tschar)) :: tint ::
                             nil) tlong cc_default))
            ((Etempvar _text (tptr tschar)) ::
             (Eaddrof (Evar _end (tptr tschar)) (tptr (tptr tschar))) ::
             (Econst_int (Int.repr 10) tint) :: nil))
          (Sset _a (Etempvar _t'3 tlong)))
        (Ssequence
          (Ssequence
            (Ssequence
              (Scall (Some _t'4)
                (Evar ___errno_location (Tfunction nil (tptr tint)
                                          cc_default)) nil)
              (Sifthenelse (Ebinop Oeq
                             (Ederef (Etempvar _t'4 (tptr tint)) tint)
                             (Econst_int (Int.repr 0) tint) tint)
                (Sset _t'5
                  (Ecast
                    (Ebinop Oeq (Ederef (Evar _end (tptr tschar)) tschar)
                      (Econst_int (Int.repr 32) tint) tint) tbool))
                (Sset _t'5 (Econst_int (Int.repr 0) tint))))
            (Sset _more (Etempvar _t'5 tint)))
          (Ssequence
            (Ssequence
              (Sifthenelse (Etempvar _more tint)
                (Ssequence
                  (Scall (Some _t'7)
                    (Evar _strtol (Tfunction
                                    ((tptr tschar) :: (tptr (tptr tschar)) ::
                                     tint :: nil) tlong cc_default))
                    ((Evar _end (tptr tschar)) ::
                     (Eaddrof (Evar _end (tptr tschar)) (tptr (tptr tschar))) ::
                     (Econst_int (Int.repr 10) tint) :: nil))
                  (Sset _t'6 (Ecast (Etempvar _t'7 tlong) tlong)))
                (Sset _t'6 (Ecast (Econst_int (Int.repr 0) tint) tlong)))
              (Sset _b (Etempvar _t'6 tlong)))
            (Ssequence
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Etempvar _text (tptr tschar)) :: nil))
              (Sreturn (Some (Ebinop Oeq
                               (Ebinop Oadd (Etempvar _a tlong)
                                 (Etempvar _b tlong) tlong)
                               (Econst_int (Int.repr 46) tint) tint))))))))))
|}.

Definition f_ok_no_end := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_text, (tptr tschar)) :: (_x, tdouble) :: (_t'2, tdouble) ::
               (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _strdup (Tfunction ((tptr tschar) :: nil) (tptr tschar)
                      cc_default))
      ((Evar ___stringlit_2 (tarray tschar 4)) :: nil))
    (Sset _text (Etempvar _t'1 (tptr tschar))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _text (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _strtod (Tfunction
                          ((tptr tschar) :: (tptr (tptr tschar)) :: nil)
                          tdouble cc_default))
          ((Etempvar _text (tptr tschar)) ::
           (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) :: nil))
        (Sset _x (Etempvar _t'2 tdouble)))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _text (tptr tschar)) :: nil))
        (Sreturn (Some (Ebinop Ogt (Etempvar _x tdouble)
                         (Econst_float (Float.of_bits (Int64.repr 4619567317775286272)) tdouble)
                         tint)))))))
|}.

Definition f_ok_not_tracked := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_buffer, (tarray tschar 8)) :: (_end, (tptr tschar)) :: nil);
  fn_temps := ((_a, tulong) :: (_t'3, tint) :: (_t'2, tint) ::
               (_t'1, tulong) :: nil);
  fn_body :=
(Ssequence
  (Sassign
    (Ederef
      (Ebinop Oadd (Evar _buffer (tarray tschar 8))
        (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
    (Econst_int (Int.repr 48) tint))
  (Ssequence
    (Sassign
      (Ederef
        (Ebinop Oadd (Evar _buffer (tarray tschar 8))
          (Econst_int (Int.repr 1) tint) (tptr tschar)) tschar)
      (Econst_int (Int.repr 120) tint))
    (Ssequence
      (Sassign
        (Ederef
          (Ebinop Oadd (Evar _buffer (tarray tschar 8))
            (Econst_int (Int.repr 2) tint) (tptr tschar)) tschar)
        (Econst_int (Int.repr 49) tint))
      (Ssequence
        (Sassign
          (Ederef
            (Ebinop Oadd (Evar _buffer (tarray tschar 8))
              (Econst_int (Int.repr 3) tint) (tptr tschar)) tschar)
          (Econst_int (Int.repr 102) tint))
        (Ssequence
          (Sassign
            (Ederef
              (Ebinop Oadd (Evar _buffer (tarray tschar 8))
                (Econst_int (Int.repr 4) tint) (tptr tschar)) tschar)
            (Econst_int (Int.repr 0) tint))
          (Ssequence
            (Sassign
              (Ederef
                (Ebinop Oadd (Evar _buffer (tarray tschar 8))
                  (Econst_int (Int.repr 5) tint) (tptr tschar)) tschar)
              (Econst_int (Int.repr 0) tint))
            (Ssequence
              (Sassign
                (Ederef
                  (Ebinop Oadd (Evar _buffer (tarray tschar 8))
                    (Econst_int (Int.repr 6) tint) (tptr tschar)) tschar)
                (Econst_int (Int.repr 0) tint))
              (Ssequence
                (Sassign
                  (Ederef
                    (Ebinop Oadd (Evar _buffer (tarray tschar 8))
                      (Econst_int (Int.repr 7) tint) (tptr tschar)) tschar)
                  (Econst_int (Int.repr 0) tint))
                (Ssequence
                  (Ssequence
                    (Scall (Some _t'1)
                      (Evar _strtoull (Tfunction
                                        ((tptr tschar) ::
                                         (tptr (tptr tschar)) :: tint :: nil)
                                        tulong cc_default))
                      ((Evar _buffer (tarray tschar 8)) ::
                       (Eaddrof (Evar _end (tptr tschar))
                         (tptr (tptr tschar))) ::
                       (Econst_int (Int.repr 0) tint) :: nil))
                    (Sset _a (Etempvar _t'1 tulong)))
                  (Ssequence
                    (Ssequence
                      (Sifthenelse (Ebinop One (Evar _end (tptr tschar))
                                     (Evar _buffer (tarray tschar 8)) tint)
                        (Sset _t'2
                          (Ecast
                            (Ebinop Oeq
                              (Ederef (Evar _end (tptr tschar)) tschar)
                              (Econst_int (Int.repr 0) tint) tint) tbool))
                        (Sset _t'2 (Econst_int (Int.repr 0) tint)))
                      (Sifthenelse (Etempvar _t'2 tint)
                        (Sset _t'3
                          (Ecast
                            (Ebinop Oeq (Etempvar _a tulong)
                              (Econst_int (Int.repr 31) tint) tint) tbool))
                        (Sset _t'3 (Econst_int (Int.repr 0) tint))))
                    (Sreturn (Some (Etempvar _t'3 tint)))))))))))))
|}.

Definition f_count := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_text, (tptr tschar)) :: nil);
  fn_vars := ((_end, (tptr tschar)) :: nil);
  fn_temps := ((_n, tint) :: nil);
  fn_body :=
(Ssequence
  (Sset _n (Econst_int (Int.repr 0) tint))
  (Sloop
    (Ssequence
      Sskip
      (Ssequence
        (Scall None
          (Evar _strtoll (Tfunction
                           ((tptr tschar) :: (tptr (tptr tschar)) :: tint ::
                            nil) tlong cc_default))
          ((Etempvar _text (tptr tschar)) ::
           (Eaddrof (Evar _end (tptr tschar)) (tptr (tptr tschar))) ::
           (Econst_int (Int.repr 10) tint) :: nil))
        (Ssequence
          (Sifthenelse (Ebinop Oeq (Evar _end (tptr tschar))
                         (Etempvar _text (tptr tschar)) tint)
            (Sreturn (Some (Etempvar _n tint)))
            Sskip)
          (Ssequence
            (Sset _n
              (Ebinop Oadd (Etempvar _n tint) (Econst_int (Int.repr 1) tint)
                tint))
            (Sset _text (Evar _end (tptr tschar)))))))
    Sskip))
|}.

Definition f_ok_loop := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_text, (tptr tschar)) :: (_n, tint) :: (_t'2, tint) ::
               (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _strdup (Tfunction ((tptr tschar) :: nil) (tptr tschar)
                      cc_default))
      ((Evar ___stringlit_3 (tarray tschar 6)) :: nil))
    (Sset _text (Etempvar _t'1 (tptr tschar))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _text (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _count (Tfunction ((tptr tschar) :: nil) tint cc_default))
          ((Etempvar _text (tptr tschar)) :: nil))
        (Sset _n (Etempvar _t'2 tint)))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _text (tptr tschar)) :: nil))
        (Sreturn (Some (Etempvar _n tint)))))))
|}.

Definition f_ok_time := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_now, (Tstruct _timespec noattr)) ::
              (_pause, (Tstruct _timespec noattr)) :: nil);
  fn_temps := ((_start, (tptr (Tstruct _timespec noattr))) ::
               (_passed, tlong) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Esizeof (Tstruct _timespec noattr) tulong) :: nil))
    (Sset _start (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sassign (Efield (Evar _pause (Tstruct _timespec noattr)) _tv_sec tlong)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sassign
        (Efield (Evar _pause (Tstruct _timespec noattr)) _tv_nsec tlong)
        (Econst_int (Int.repr 1000) tint))
      (Ssequence
        (Sifthenelse (Eunop Onotbool
                       (Etempvar _start (tptr (Tstruct _timespec noattr)))
                       tint)
          (Sreturn (Some (Econst_int (Int.repr 1) tint)))
          Sskip)
        (Ssequence
          (Scall None
            (Evar _clock_gettime (Tfunction
                                   (tint ::
                                    (tptr (Tstruct _timespec noattr)) :: nil)
                                   tint cc_default))
            ((Econst_int (Int.repr 1) tint) ::
             (Etempvar _start (tptr (Tstruct _timespec noattr))) :: nil))
          (Ssequence
            (Scall None
              (Evar _nanosleep (Tfunction
                                 ((tptr (Tstruct _timespec noattr)) ::
                                  (tptr (Tstruct _timespec noattr)) :: nil)
                                 tint cc_default))
              ((Eaddrof (Evar _pause (Tstruct _timespec noattr))
                 (tptr (Tstruct _timespec noattr))) ::
               (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) :: nil))
            (Ssequence
              (Scall None
                (Evar _clock_gettime (Tfunction
                                       (tint ::
                                        (tptr (Tstruct _timespec noattr)) ::
                                        nil) tint cc_default))
                ((Econst_int (Int.repr 1) tint) ::
                 (Eaddrof (Evar _now (Tstruct _timespec noattr))
                   (tptr (Tstruct _timespec noattr))) :: nil))
              (Ssequence
                (Sset _passed
                  (Ebinop Osub
                    (Ebinop Oadd
                      (Ebinop Omul
                        (Ebinop Osub
                          (Efield (Evar _now (Tstruct _timespec noattr))
                            _tv_sec tlong)
                          (Efield
                            (Ederef
                              (Etempvar _start (tptr (Tstruct _timespec noattr)))
                              (Tstruct _timespec noattr)) _tv_sec tlong)
                          tlong) (Econst_long (Int64.repr 1000000000) tlong)
                        tlong)
                      (Efield (Evar _now (Tstruct _timespec noattr)) _tv_nsec
                        tlong) tlong)
                    (Efield
                      (Ederef
                        (Etempvar _start (tptr (Tstruct _timespec noattr)))
                        (Tstruct _timespec noattr)) _tv_nsec tlong) tlong))
                (Ssequence
                  (Scall None
                    (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                  cc_default))
                    ((Etempvar _start (tptr (Tstruct _timespec noattr))) ::
                     nil))
                  (Sreturn (Some (Ebinop Ogt (Etempvar _passed tlong)
                                   (Econst_int (Int.repr 0) tint) tint))))))))))))
|}.

Definition f_ok_date := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_now, tlong) :: (_parts, (Tstruct _tm noattr)) :: nil);
  fn_temps := ((_text, (tptr tschar)) :: (_t'5, tulong) :: (_t'4, tint) ::
               (_t'3, (tptr (Tstruct _tm noattr))) :: (_t'2, (tptr tvoid)) ::
               (_t'1, tlong) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _time (Tfunction ((tptr tlong) :: nil) tlong cc_default))
      ((Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) :: nil))
    (Sassign (Evar _now tlong) (Etempvar _t'1 tlong)))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 64) tint) :: nil))
      (Sset _text (Etempvar _t'2 (tptr tvoid))))
    (Ssequence
      (Sifthenelse (Eunop Onotbool (Etempvar _text (tptr tschar)) tint)
        (Sreturn (Some (Econst_int (Int.repr 1) tint)))
        Sskip)
      (Ssequence
        (Ssequence
          (Ssequence
            (Scall (Some _t'3)
              (Evar _localtime_r (Tfunction
                                   ((tptr tlong) ::
                                    (tptr (Tstruct _tm noattr)) :: nil)
                                   (tptr (Tstruct _tm noattr)) cc_default))
              ((Eaddrof (Evar _now tlong) (tptr tlong)) ::
               (Eaddrof (Evar _parts (Tstruct _tm noattr))
                 (tptr (Tstruct _tm noattr))) :: nil))
            (Sifthenelse (Etempvar _t'3 (tptr (Tstruct _tm noattr)))
              (Ssequence
                (Scall (Some _t'5)
                  (Evar _strftime (Tfunction
                                    ((tptr tschar) :: tulong ::
                                     (tptr tschar) ::
                                     (tptr (Tstruct _tm noattr)) :: nil)
                                    tulong cc_default))
                  ((Etempvar _text (tptr tschar)) ::
                   (Econst_int (Int.repr 64) tint) ::
                   (Evar ___stringlit_4 (tarray tschar 9)) ::
                   (Eaddrof (Evar _parts (Tstruct _tm noattr))
                     (tptr (Tstruct _tm noattr))) :: nil))
                (Sset _t'4 (Ecast (Etempvar _t'5 tulong) tbool)))
              (Sset _t'4 (Econst_int (Int.repr 0) tint))))
          (Sifthenelse (Etempvar _t'4 tint)
            (Scall None
              (Evar _puts (Tfunction ((tptr tschar) :: nil) tint cc_default))
              ((Etempvar _text (tptr tschar)) :: nil))
            Sskip))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _text (tptr tschar)) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_bad_end_after_free := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_end, (tptr tschar)) :: nil);
  fn_temps := ((_text, (tptr tschar)) :: (_a, tlong) :: (_t'3, tint) ::
               (_t'2, tlong) :: (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _strdup (Tfunction ((tptr tschar) :: nil) (tptr tschar)
                      cc_default))
      ((Evar ___stringlit_1 (tarray tschar 6)) :: nil))
    (Sset _text (Etempvar _t'1 (tptr tschar))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _text (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _strtol (Tfunction
                          ((tptr tschar) :: (tptr (tptr tschar)) :: tint ::
                           nil) tlong cc_default))
          ((Etempvar _text (tptr tschar)) ::
           (Eaddrof (Evar _end (tptr tschar)) (tptr (tptr tschar))) ::
           (Econst_int (Int.repr 10) tint) :: nil))
        (Sset _a (Etempvar _t'2 tlong)))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _text (tptr tschar)) :: nil))
        (Ssequence
          (Sifthenelse (Ebinop Oeq (Etempvar _a tlong)
                         (Econst_int (Int.repr 12) tint) tint)
            (Sset _t'3
              (Ecast
                (Ebinop Oeq (Ederef (Evar _end (tptr tschar)) tschar)
                  (Econst_int (Int.repr 32) tint) tint) tbool))
            (Sset _t'3 (Econst_int (Int.repr 0) tint)))
          (Sreturn (Some (Etempvar _t'3 tint))))))))
|}.

Definition f_bad_free_end := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_end, (tptr tschar)) :: nil);
  fn_temps := ((_text, (tptr tschar)) :: (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _strdup (Tfunction ((tptr tschar) :: nil) (tptr tschar)
                      cc_default))
      ((Evar ___stringlit_5 (tarray tschar 2)) :: nil))
    (Sset _text (Etempvar _t'1 (tptr tschar))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _text (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _strtol (Tfunction
                        ((tptr tschar) :: (tptr (tptr tschar)) :: tint ::
                         nil) tlong cc_default))
        ((Etempvar _text (tptr tschar)) ::
         (Eaddrof (Evar _end (tptr tschar)) (tptr (tptr tschar))) ::
         (Econst_int (Int.repr 10) tint) :: nil))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Evar _end (tptr tschar)) :: nil))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _text (tptr tschar)) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_bad_leak := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_end, (tptr tschar)) :: nil);
  fn_temps := ((_text, (tptr tschar)) :: (_a, tlong) :: (_t'2, tlong) ::
               (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _strdup (Tfunction ((tptr tschar) :: nil) (tptr tschar)
                      cc_default))
      ((Evar ___stringlit_6 (tarray tschar 3)) :: nil))
    (Sset _text (Etempvar _t'1 (tptr tschar))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _text (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _strtol (Tfunction
                          ((tptr tschar) :: (tptr (tptr tschar)) :: tint ::
                           nil) tlong cc_default))
          ((Etempvar _text (tptr tschar)) ::
           (Eaddrof (Evar _end (tptr tschar)) (tptr (tptr tschar))) ::
           (Econst_int (Int.repr 10) tint) :: nil))
        (Sset _a (Etempvar _t'2 tlong)))
      (Ssequence
        (Sifthenelse (Ederef (Evar _end (tptr tschar)) tschar)
          (Sreturn (Some (Econst_int (Int.repr 1) tint)))
          Sskip)
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _text (tptr tschar)) :: nil))
          (Sreturn (Some (Ecast (Etempvar _a tlong) tint))))))))
|}.

Definition v_last := {|
  gvar_info := (tptr tschar);
  gvar_init := (Init_space 8 :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition f_bad_global_end := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_text, (tptr tschar)) :: (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _strdup (Tfunction ((tptr tschar) :: nil) (tptr tschar)
                      cc_default))
      ((Evar ___stringlit_6 (tarray tschar 3)) :: nil))
    (Sset _text (Etempvar _t'1 (tptr tschar))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _text (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _strtol (Tfunction
                        ((tptr tschar) :: (tptr (tptr tschar)) :: tint ::
                         nil) tlong cc_default))
        ((Etempvar _text (tptr tschar)) ::
         (Eaddrof (Evar _last (tptr tschar)) (tptr (tptr tschar))) ::
         (Econst_int (Int.repr 10) tint) :: nil))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _text (tptr tschar)) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_bad_time_after_free := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_start, (tptr (Tstruct _timespec noattr))) :: (_t'2, tint) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Esizeof (Tstruct _timespec noattr) tulong) :: nil))
    (Sset _start (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool
                   (Etempvar _start (tptr (Tstruct _timespec noattr))) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _start (tptr (Tstruct _timespec noattr))) :: nil))
      (Ssequence
        (Scall (Some _t'2)
          (Evar _clock_gettime (Tfunction
                                 (tint ::
                                  (tptr (Tstruct _timespec noattr)) :: nil)
                                 tint cc_default))
          ((Econst_int (Int.repr 1) tint) ::
           (Etempvar _start (tptr (Tstruct _timespec noattr))) :: nil))
        (Sreturn (Some (Etempvar _t'2 tint)))))))
|}.

Definition f_main := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_t'11, tint) :: (_t'10, tint) :: (_t'9, tint) ::
               (_t'8, tint) :: (_t'7, tint) :: (_t'6, tint) ::
               (_t'5, tint) :: (_t'4, tint) :: (_t'3, tint) ::
               (_t'2, tint) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Ssequence
      (Ssequence
        (Ssequence
          (Ssequence
            (Ssequence
              (Ssequence
                (Ssequence
                  (Ssequence
                    (Ssequence
                      (Ssequence
                        (Scall (Some _t'1)
                          (Evar _ok_end (Tfunction nil tint cc_default)) nil)
                        (Scall (Some _t'2)
                          (Evar _ok_no_end (Tfunction nil tint cc_default))
                          nil))
                      (Scall (Some _t'3)
                        (Evar _ok_not_tracked (Tfunction nil tint cc_default))
                        nil))
                    (Scall (Some _t'4)
                      (Evar _ok_loop (Tfunction nil tint cc_default)) nil))
                  (Scall (Some _t'5)
                    (Evar _ok_time (Tfunction nil tint cc_default)) nil))
                (Scall (Some _t'6)
                  (Evar _ok_date (Tfunction nil tint cc_default)) nil))
              (Scall (Some _t'7)
                (Evar _bad_end_after_free (Tfunction nil tint cc_default))
                nil))
            (Scall (Some _t'8)
              (Evar _bad_free_end (Tfunction nil tint cc_default)) nil))
          (Scall (Some _t'9) (Evar _bad_leak (Tfunction nil tint cc_default))
            nil))
        (Scall (Some _t'10)
          (Evar _bad_global_end (Tfunction nil tint cc_default)) nil))
      (Scall (Some _t'11)
        (Evar _bad_time_after_free (Tfunction nil tint cc_default)) nil))
    (Sreturn (Some (Ebinop Oadd
                     (Ebinop Oadd
                       (Ebinop Oadd
                         (Ebinop Oadd
                           (Ebinop Oadd
                             (Ebinop Oadd
                               (Ebinop Oadd
                                 (Ebinop Oadd
                                   (Ebinop Oadd
                                     (Ebinop Oadd (Etempvar _t'1 tint)
                                       (Etempvar _t'2 tint) tint)
                                     (Etempvar _t'3 tint) tint)
                                   (Etempvar _t'4 tint) tint)
                                 (Etempvar _t'5 tint) tint)
                               (Etempvar _t'6 tint) tint)
                             (Etempvar _t'7 tint) tint) (Etempvar _t'8 tint)
                           tint) (Etempvar _t'9 tint) tint)
                       (Etempvar _t'10 tint) tint) (Etempvar _t'11 tint)
                     tint))))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition composites : list composite_definition :=
(Composite _tm Struct
   (Member_plain _tm_sec tint :: Member_plain _tm_min tint ::
    Member_plain _tm_hour tint :: Member_plain _tm_mday tint ::
    Member_plain _tm_mon tint :: Member_plain _tm_year tint ::
    Member_plain _tm_wday tint :: Member_plain _tm_yday tint ::
    Member_plain _tm_isdst tint :: Member_plain ___tm_gmtoff tlong ::
    Member_plain ___tm_zone (tptr tschar) :: nil)
   noattr ::
 Composite _timespec Struct
   (Member_plain _tv_sec tlong :: Member_plain _tv_nsec tlong :: nil)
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
     cc_default)) :: (___stringlit_5, Gvar v___stringlit_5) ::
 (___stringlit_6, Gvar v___stringlit_6) ::
 (___stringlit_4, Gvar v___stringlit_4) ::
 (___stringlit_2, Gvar v___stringlit_2) ::
 (___stringlit_3, Gvar v___stringlit_3) ::
 (___stringlit_1, Gvar v___stringlit_1) ::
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
 (___errno_location,
   Gfun(External (EF_external "__errno_location"
                   (mksignature nil AST.Xptr cc_default)) nil (tptr tint)
     cc_default)) ::
 (_puts,
   Gfun(External (EF_external "puts"
                   (mksignature (AST.Xptr :: nil) AST.Xint cc_default))
     ((tptr tschar) :: nil) tint cc_default)) ::
 (_strtod,
   Gfun(External (EF_external "strtod"
                   (mksignature (AST.Xptr :: AST.Xptr :: nil) AST.Xfloat
                     cc_default))
     ((tptr tschar) :: (tptr (tptr tschar)) :: nil) tdouble cc_default)) ::
 (_strtol,
   Gfun(External (EF_external "strtol"
                   (mksignature (AST.Xptr :: AST.Xptr :: AST.Xint :: nil)
                     AST.Xlong cc_default))
     ((tptr tschar) :: (tptr (tptr tschar)) :: tint :: nil) tlong
     cc_default)) ::
 (_strtoll,
   Gfun(External (EF_external "strtoll"
                   (mksignature (AST.Xptr :: AST.Xptr :: AST.Xint :: nil)
                     AST.Xlong cc_default))
     ((tptr tschar) :: (tptr (tptr tschar)) :: tint :: nil) tlong
     cc_default)) ::
 (_strtoull,
   Gfun(External (EF_external "strtoull"
                   (mksignature (AST.Xptr :: AST.Xptr :: AST.Xint :: nil)
                     AST.Xlong cc_default))
     ((tptr tschar) :: (tptr (tptr tschar)) :: tint :: nil) tulong
     cc_default)) ::
 (_malloc, Gfun(External EF_malloc (tulong :: nil) (tptr tvoid) cc_default)) ::
 (_free, Gfun(External EF_free ((tptr tvoid) :: nil) tvoid cc_default)) ::
 (_strdup,
   Gfun(External (EF_external "strdup"
                   (mksignature (AST.Xptr :: nil) AST.Xptr cc_default))
     ((tptr tschar) :: nil) (tptr tschar) cc_default)) ::
 (_time,
   Gfun(External (EF_external "time"
                   (mksignature (AST.Xptr :: nil) AST.Xlong cc_default))
     ((tptr tlong) :: nil) tlong cc_default)) ::
 (_strftime,
   Gfun(External (EF_external "strftime"
                   (mksignature
                     (AST.Xptr :: AST.Xlong :: AST.Xptr :: AST.Xptr :: nil)
                     AST.Xlong cc_default))
     ((tptr tschar) :: tulong :: (tptr tschar) ::
      (tptr (Tstruct _tm noattr)) :: nil) tulong cc_default)) ::
 (_localtime_r,
   Gfun(External (EF_external "localtime_r"
                   (mksignature (AST.Xptr :: AST.Xptr :: nil) AST.Xptr
                     cc_default))
     ((tptr tlong) :: (tptr (Tstruct _tm noattr)) :: nil)
     (tptr (Tstruct _tm noattr)) cc_default)) ::
 (_nanosleep,
   Gfun(External (EF_external "nanosleep"
                   (mksignature (AST.Xptr :: AST.Xptr :: nil) AST.Xint
                     cc_default))
     ((tptr (Tstruct _timespec noattr)) ::
      (tptr (Tstruct _timespec noattr)) :: nil) tint cc_default)) ::
 (_clock_gettime,
   Gfun(External (EF_external "clock_gettime"
                   (mksignature (AST.Xint :: AST.Xptr :: nil) AST.Xint
                     cc_default))
     (tint :: (tptr (Tstruct _timespec noattr)) :: nil) tint cc_default)) ::
 (_ok_end, Gfun(Internal f_ok_end)) ::
 (_ok_no_end, Gfun(Internal f_ok_no_end)) ::
 (_ok_not_tracked, Gfun(Internal f_ok_not_tracked)) ::
 (_count, Gfun(Internal f_count)) :: (_ok_loop, Gfun(Internal f_ok_loop)) ::
 (_ok_time, Gfun(Internal f_ok_time)) ::
 (_ok_date, Gfun(Internal f_ok_date)) ::
 (_bad_end_after_free, Gfun(Internal f_bad_end_after_free)) ::
 (_bad_free_end, Gfun(Internal f_bad_free_end)) ::
 (_bad_leak, Gfun(Internal f_bad_leak)) :: (_last, Gvar v_last) ::
 (_bad_global_end, Gfun(Internal f_bad_global_end)) ::
 (_bad_time_after_free, Gfun(Internal f_bad_time_after_free)) ::
 (_main, Gfun(Internal f_main)) :: nil).

Definition public_idents : list ident :=
(_main :: _bad_time_after_free :: _bad_global_end :: _last :: _bad_leak ::
 _bad_free_end :: _bad_end_after_free :: _ok_date :: _ok_time :: _ok_loop ::
 _ok_not_tracked :: _ok_no_end :: _ok_end :: _clock_gettime :: _nanosleep ::
 _localtime_r :: _strftime :: _time :: _strdup :: _free :: _malloc ::
 _strtoull :: _strtoll :: _strtol :: _strtod :: _puts :: ___errno_location ::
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


