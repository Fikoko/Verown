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
  Definition source_file := "own_buffers.c".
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
Definition _bad_all : ident := $"bad_all".
Definition _bad_end : ident := $"bad_end".
Definition _bad_free : ident := $"bad_free".
Definition _bad_late : ident := $"bad_late".
Definition _bad_twice : ident := $"bad_twice".
Definition _bad_unset : ident := $"bad_unset".
Definition _d : ident := $"d".
Definition _drop : ident := $"drop".
Definition _end : ident := $"end".
Definition _free : ident := $"free".
Definition _g : ident := $"g".
Definition _h : ident := $"h".
Definition _init : ident := $"init".
Definition _k : ident := $"k".
Definition _late_copied : ident := $"late_copied".
Definition _late_first : ident := $"late_first".
Definition _late_taken : ident := $"late_taken".
Definition _leak_all : ident := $"leak_all".
Definition _leak_grow : ident := $"leak_grow".
Definition _leak_never : ident := $"leak_never".
Definition _m : ident := $"m".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _memcpy : ident := $"memcpy".
Definition _memset : ident := $"memset".
Definition _n : ident := $"n".
Definition _ok_all : ident := $"ok_all".
Definition _ok_choice : ident := $"ok_choice".
Definition _ok_cleared : ident := $"ok_cleared".
Definition _ok_else : ident := $"ok_else".
Definition _ok_end : ident := $"ok_end".
Definition _ok_first : ident := $"ok_first".
Definition _ok_flag : ident := $"ok_flag".
Definition _ok_grow : ident := $"ok_grow".
Definition _ok_only : ident := $"ok_only".
Definition _ok_reset : ident := $"ok_reset".
Definition _ok_two : ident := $"ok_two".
Definition _p : ident := $"p".
Definition _q : ident := $"q".
Definition _room : ident := $"room".
Definition _s : ident := $"s".
Definition _set : ident := $"set".
Definition _t : ident := $"t".
Definition _text : ident := $"text".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.
Definition _t'4 : ident := 131%positive.

Definition f_ok_first := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_t, (tptr tschar)) :: (_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _text noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
    (Efield (Evar _h (Tstruct _text noattr)) _room (tarray tschar 16)))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                   (Econst_int (Int.repr 16) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Etempvar _n tulong) :: nil))
          (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
            (Etempvar _t'1 (tptr tvoid))))
        (Sifthenelse (Eunop Onotbool
                       (Efield (Evar _h (Tstruct _text noattr)) _d
                         (tptr tschar)) tint)
          (Sreturn (Some (Econst_int (Int.repr 1) tint)))
          Sskip))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _memcpy (Tfunction
                        ((tptr tvoid) :: (tptr tvoid) :: tulong :: nil)
                        (tptr tvoid) cc_default))
        ((Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar)) ::
         (Etempvar _t (tptr tschar)) :: (Etempvar _n tulong) :: nil))
      (Ssequence
        (Sifthenelse (Ebinop One
                       (Efield (Evar _h (Tstruct _text noattr)) _d
                         (tptr tschar))
                       (Efield (Evar _h (Tstruct _text noattr)) _room
                         (tarray tschar 16)) tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar)) ::
             nil))
          Sskip)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_ok_cleared := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _text noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                    (tptr tvoid) cc_default))
    ((Eaddrof (Evar _h (Tstruct _text noattr)) (tptr (Tstruct _text noattr))) ::
     (Econst_int (Int.repr 0) tint) ::
     (Esizeof (Tstruct _text noattr) tulong) :: nil))
  (Ssequence
    (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
      (Efield (Evar _h (Tstruct _text noattr)) _room (tarray tschar 16)))
    (Ssequence
      (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                     (Econst_int (Int.repr 16) tint) tint)
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Etempvar _n tulong) :: nil))
          (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
            (Etempvar _t'1 (tptr tvoid))))
        Sskip)
      (Ssequence
        (Sifthenelse (Ebinop One
                       (Efield (Evar _h (Tstruct _text noattr)) _d
                         (tptr tschar))
                       (Efield (Evar _h (Tstruct _text noattr)) _room
                         (tarray tschar 16)) tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar)) ::
             nil))
          Sskip)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_ok_else := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _text noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                 (Econst_int (Int.repr 16) tint) tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Etempvar _n tulong) :: nil))
      (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
      (Efield (Evar _h (Tstruct _text noattr)) _room (tarray tschar 16))))
  (Ssequence
    (Sifthenelse (Ebinop One
                   (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
                   (Efield (Evar _h (Tstruct _text noattr)) _room
                     (tarray tschar 16)) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar)) :: nil))
      Sskip)
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_ok_choice := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _text noattr)) :: nil);
  fn_temps := ((_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _text noattr)) _n tulong)
    (Etempvar _n tulong))
  (Ssequence
    (Ssequence
      (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                     (Econst_int (Int.repr 16) tint) tint)
        (Ssequence
          (Scall (Some _t'2)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Etempvar _n tulong) :: nil))
          (Sset _t'1 (Ecast (Etempvar _t'2 (tptr tvoid)) (tptr tvoid))))
        (Sset _t'1
          (Ecast
            (Efield (Evar _h (Tstruct _text noattr)) _room
              (tarray tschar 16)) (tptr tvoid))))
      (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    (Ssequence
      (Sifthenelse (Ebinop Oeq
                     (Efield (Evar _h (Tstruct _text noattr)) _d
                       (tptr tschar))
                     (Efield (Evar _h (Tstruct _text noattr)) _room
                       (tarray tschar 16)) tint)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))
        Sskip)
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar)) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_ok_grow := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_k, tint) :: nil);
  fn_vars := ((_h, (Tstruct _text noattr)) :: nil);
  fn_temps := ((_p, (tptr tschar)) :: (_t'2, (tptr tvoid)) :: (_t'1, tint) ::
               nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
    (Efield (Evar _h (Tstruct _text noattr)) _room (tarray tschar 16)))
  (Ssequence
    (Sloop
      (Ssequence
        (Ssequence
          (Ssequence
            (Sset _t'1 (Etempvar _k tint))
            (Sset _k
              (Ebinop Osub (Etempvar _t'1 tint)
                (Econst_int (Int.repr 1) tint) tint)))
          (Sifthenelse (Etempvar _t'1 tint) Sskip Sbreak))
        (Ssequence
          (Ssequence
            (Scall (Some _t'2)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default))
              ((Econst_int (Int.repr 64) tint) :: nil))
            (Sset _p (Etempvar _t'2 (tptr tvoid))))
          (Ssequence
            (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tschar)) tint)
              Sbreak
              Sskip)
            (Ssequence
              (Sifthenelse (Ebinop One
                             (Efield (Evar _h (Tstruct _text noattr)) _d
                               (tptr tschar))
                             (Efield (Evar _h (Tstruct _text noattr)) _room
                               (tarray tschar 16)) tint)
                (Scall None
                  (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                cc_default))
                  ((Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar)) ::
                   nil))
                Sskip)
              (Sassign
                (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
                (Etempvar _p (tptr tschar)))))))
      Sskip)
    (Ssequence
      (Sifthenelse (Ebinop One
                     (Efield (Evar _h (Tstruct _text noattr)) _d
                       (tptr tschar))
                     (Efield (Evar _h (Tstruct _text noattr)) _room
                       (tarray tschar 16)) tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar)) :: nil))
        Sskip)
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_ok_flag := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _text noattr)) :: nil);
  fn_temps := ((_m, tint) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
    (Efield (Evar _h (Tstruct _text noattr)) _room (tarray tschar 16)))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                   (Econst_int (Int.repr 16) tint) tint)
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Etempvar _n tulong) :: nil))
        (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
          (Etempvar _t'1 (tptr tvoid))))
      Sskip)
    (Ssequence
      (Sset _m
        (Ebinop One
          (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
          (Efield (Evar _h (Tstruct _text noattr)) _room (tarray tschar 16))
          tint))
      (Ssequence
        (Sifthenelse (Etempvar _m tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar)) ::
             nil))
          Sskip)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_ok_reset := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _text noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Etempvar _n tulong) :: nil))
    (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Ebinop One
                   (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
                   (Efield (Evar _h (Tstruct _text noattr)) _room
                     (tarray tschar 16)) tint)
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar)) :: nil))
        (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
          (Efield (Evar _h (Tstruct _text noattr)) _room (tarray tschar 16))))
      Sskip)
    (Ssequence
      (Sassign
        (Ederef
          (Ebinop Oadd
            (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
            (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
        (Econst_int (Int.repr 1) tint))
      (Ssequence
        (Sifthenelse (Ebinop One
                       (Efield (Evar _h (Tstruct _text noattr)) _d
                         (tptr tschar))
                       (Efield (Evar _h (Tstruct _text noattr)) _room
                         (tarray tschar 16)) tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar)) ::
             nil))
          Sskip)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_ok_end := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _text noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
    (Efield (Evar _h (Tstruct _text noattr)) _room (tarray tschar 16)))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                   (Econst_int (Int.repr 16) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Etempvar _n tulong) :: nil))
          (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
            (Etempvar _t'1 (tptr tvoid))))
        (Sifthenelse (Eunop Onotbool
                       (Efield (Evar _h (Tstruct _text noattr)) _d
                         (tptr tschar)) tint)
          (Sreturn (Some (Econst_int (Int.repr 1) tint)))
          Sskip))
      Sskip)
    (Ssequence
      (Sassign (Efield (Evar _h (Tstruct _text noattr)) _end (tptr tschar))
        (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar)))
      (Ssequence
        (Sassign
          (Ederef
            (Efield (Evar _h (Tstruct _text noattr)) _end (tptr tschar))
            tschar) (Econst_int (Int.repr 0) tint))
        (Ssequence
          (Sifthenelse (Ebinop One
                         (Efield (Evar _h (Tstruct _text noattr)) _d
                           (tptr tschar))
                         (Efield (Evar _h (Tstruct _text noattr)) _room
                           (tarray tschar 16)) tint)
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar)) ::
               nil))
            Sskip)
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_ok_only := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_h, (Tstruct _text noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
    (Efield (Evar _h (Tstruct _text noattr)) _room (tarray tschar 16)))
  (Ssequence
    (Sassign
      (Ederef
        (Ebinop Oadd
          (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
          (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
      (Econst_int (Int.repr 1) tint))
    (Sreturn (Some (Ederef
                     (Ebinop Oadd
                       (Efield (Evar _h (Tstruct _text noattr)) _room
                         (tarray tschar 16)) (Econst_int (Int.repr 0) tint)
                       (tptr tschar)) tschar)))))
|}.

Definition f_leak_never := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _text noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
    (Efield (Evar _h (Tstruct _text noattr)) _room (tarray tschar 16)))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                   (Econst_int (Int.repr 16) tint) tint)
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Etempvar _n tulong) :: nil))
        (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
          (Etempvar _t'1 (tptr tvoid))))
      Sskip)
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_leak_grow := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_k, tint) :: nil);
  fn_vars := ((_h, (Tstruct _text noattr)) :: nil);
  fn_temps := ((_t'2, (tptr tvoid)) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
    (Efield (Evar _h (Tstruct _text noattr)) _room (tarray tschar 16)))
  (Ssequence
    (Sloop
      (Ssequence
        (Ssequence
          (Ssequence
            (Sset _t'1 (Etempvar _k tint))
            (Sset _k
              (Ebinop Osub (Etempvar _t'1 tint)
                (Econst_int (Int.repr 1) tint) tint)))
          (Sifthenelse (Etempvar _t'1 tint) Sskip Sbreak))
        (Ssequence
          (Scall (Some _t'2)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 64) tint) :: nil))
          (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
            (Etempvar _t'2 (tptr tvoid)))))
      Sskip)
    (Ssequence
      (Sifthenelse (Ebinop One
                     (Efield (Evar _h (Tstruct _text noattr)) _d
                       (tptr tschar))
                     (Efield (Evar _h (Tstruct _text noattr)) _room
                       (tarray tschar 16)) tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar)) :: nil))
        Sskip)
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_bad_free := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _text noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
    (Efield (Evar _h (Tstruct _text noattr)) _room (tarray tschar 16)))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                   (Econst_int (Int.repr 16) tint) tint)
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Etempvar _n tulong) :: nil))
        (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
          (Etempvar _t'1 (tptr tvoid))))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar)) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_bad_twice := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _text noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
    (Efield (Evar _h (Tstruct _text noattr)) _room (tarray tschar 16)))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                   (Econst_int (Int.repr 16) tint) tint)
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Etempvar _n tulong) :: nil))
        (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
          (Etempvar _t'1 (tptr tvoid))))
      Sskip)
    (Ssequence
      (Sifthenelse (Ebinop One
                     (Efield (Evar _h (Tstruct _text noattr)) _d
                       (tptr tschar))
                     (Efield (Evar _h (Tstruct _text noattr)) _room
                       (tarray tschar 16)) tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar)) :: nil))
        Sskip)
      (Ssequence
        (Sifthenelse (Ebinop One
                       (Efield (Evar _h (Tstruct _text noattr)) _d
                         (tptr tschar))
                       (Efield (Evar _h (Tstruct _text noattr)) _room
                         (tarray tschar 16)) tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar)) ::
             nil))
          Sskip)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_bad_late := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _text noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
    (Efield (Evar _h (Tstruct _text noattr)) _room (tarray tschar 16)))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                   (Econst_int (Int.repr 16) tint) tint)
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Etempvar _n tulong) :: nil))
        (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
          (Etempvar _t'1 (tptr tvoid))))
      Sskip)
    (Ssequence
      (Sifthenelse (Ebinop One
                     (Efield (Evar _h (Tstruct _text noattr)) _d
                       (tptr tschar))
                     (Efield (Evar _h (Tstruct _text noattr)) _room
                       (tarray tschar 16)) tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar)) :: nil))
        Sskip)
      (Sreturn (Some (Ederef
                       (Ebinop Oadd
                         (Efield (Evar _h (Tstruct _text noattr)) _d
                           (tptr tschar)) (Econst_int (Int.repr 0) tint)
                         (tptr tschar)) tschar))))))
|}.

Definition f_bad_end := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _text noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
    (Efield (Evar _h (Tstruct _text noattr)) _room (tarray tschar 16)))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                   (Econst_int (Int.repr 16) tint) tint)
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Etempvar _n tulong) :: nil))
        (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
          (Etempvar _t'1 (tptr tvoid))))
      Sskip)
    (Ssequence
      (Sassign (Efield (Evar _h (Tstruct _text noattr)) _end (tptr tschar))
        (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar)))
      (Ssequence
        (Sifthenelse (Ebinop One
                       (Efield (Evar _h (Tstruct _text noattr)) _d
                         (tptr tschar))
                       (Efield (Evar _h (Tstruct _text noattr)) _room
                         (tarray tschar 16)) tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar)) ::
             nil))
          Sskip)
        (Sreturn (Some (Ederef
                         (Efield (Evar _h (Tstruct _text noattr)) _end
                           (tptr tschar)) tschar)))))))
|}.

Definition f_bad_unset := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_h, (Tstruct _text noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
    (Efield (Evar _h (Tstruct _text noattr)) _room (tarray tschar 16)))
  (Ssequence
    (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
      (Efield (Evar _h (Tstruct _text noattr)) _end (tptr tschar)))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar)) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_late_copied := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _text noattr)) :: (_g, (Tstruct _text noattr)) ::
              nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
    (Efield (Evar _h (Tstruct _text noattr)) _room (tarray tschar 16)))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                   (Econst_int (Int.repr 16) tint) tint)
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Etempvar _n tulong) :: nil))
        (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
          (Etempvar _t'1 (tptr tvoid))))
      Sskip)
    (Ssequence
      (Sassign (Evar _g (Tstruct _text noattr))
        (Evar _h (Tstruct _text noattr)))
      (Ssequence
        (Sifthenelse (Ebinop One
                       (Efield (Evar _h (Tstruct _text noattr)) _d
                         (tptr tschar))
                       (Efield (Evar _h (Tstruct _text noattr)) _room
                         (tarray tschar 16)) tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar)) ::
             nil))
          Sskip)
        (Sreturn (Some (Ebinop Oeq
                         (Efield (Evar _g (Tstruct _text noattr)) _n tulong)
                         (Econst_int (Int.repr 0) tint) tint)))))))
|}.

Definition f_late_taken := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _text noattr)) :: nil);
  fn_temps := ((_q, (tptr (Tstruct _text noattr))) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Sset _q
    (Eaddrof (Evar _h (Tstruct _text noattr)) (tptr (Tstruct _text noattr))))
  (Ssequence
    (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
      (Efield (Evar _h (Tstruct _text noattr)) _room (tarray tschar 16)))
    (Ssequence
      (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                     (Econst_int (Int.repr 16) tint) tint)
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Etempvar _n tulong) :: nil))
          (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
            (Etempvar _t'1 (tptr tvoid))))
        Sskip)
      (Ssequence
        (Sifthenelse (Ebinop One
                       (Efield (Evar _h (Tstruct _text noattr)) _d
                         (tptr tschar))
                       (Efield (Evar _h (Tstruct _text noattr)) _room
                         (tarray tschar 16)) tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar)) ::
             nil))
          Sskip)
        (Sreturn (Some (Ebinop Oeq
                         (Etempvar _q (tptr (Tstruct _text noattr)))
                         (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                         tint)))))))
|}.

Definition f_late_first := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _text noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
    (Efield (Evar _h (Tstruct _text noattr)) _room (tarray tschar 16)))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                   (Econst_int (Int.repr 16) tint) tint)
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Etempvar _n tulong) :: nil))
        (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
          (Etempvar _t'1 (tptr tvoid))))
      Sskip)
    (Ssequence
      (Sifthenelse (Ebinop One
                     (Efield (Evar _h (Tstruct _text noattr)) _d
                       (tptr tschar))
                     (Ebinop Oadd
                       (Efield (Evar _h (Tstruct _text noattr)) _room
                         (tarray tschar 16)) (Econst_int (Int.repr 0) tint)
                       (tptr tschar)) tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar)) :: nil))
        Sskip)
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_init := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _text noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign
    (Efield
      (Ederef (Etempvar _s (tptr (Tstruct _text noattr)))
        (Tstruct _text noattr)) _d (tptr tschar))
    (Efield
      (Ederef (Etempvar _s (tptr (Tstruct _text noattr)))
        (Tstruct _text noattr)) _room (tarray tschar 16)))
  (Sassign
    (Efield
      (Ederef (Etempvar _s (tptr (Tstruct _text noattr)))
        (Tstruct _text noattr)) _n tulong) (Econst_int (Int.repr 0) tint)))
|}.

Definition f_set := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _text noattr))) :: (_n, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                 (Econst_int (Int.repr 16) tint) tint)
    (Ssequence
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Etempvar _n tulong) :: nil))
        (Sset _p (Etempvar _t'1 (tptr tvoid))))
      (Ssequence
        (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tschar)) tint)
          (Sreturn (Some (Econst_int (Int.repr 0) tint)))
          Sskip)
        (Ssequence
          (Sifthenelse (Ebinop One
                         (Efield
                           (Ederef
                             (Etempvar _s (tptr (Tstruct _text noattr)))
                             (Tstruct _text noattr)) _d (tptr tschar))
                         (Efield
                           (Ederef
                             (Etempvar _s (tptr (Tstruct _text noattr)))
                             (Tstruct _text noattr)) _room
                           (tarray tschar 16)) tint)
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Efield
                 (Ederef (Etempvar _s (tptr (Tstruct _text noattr)))
                   (Tstruct _text noattr)) _d (tptr tschar)) :: nil))
            Sskip)
          (Sassign
            (Efield
              (Ederef (Etempvar _s (tptr (Tstruct _text noattr)))
                (Tstruct _text noattr)) _d (tptr tschar))
            (Etempvar _p (tptr tschar))))))
    Sskip)
  (Ssequence
    (Sassign
      (Ederef
        (Ebinop Oadd
          (Efield
            (Ederef (Etempvar _s (tptr (Tstruct _text noattr)))
              (Tstruct _text noattr)) _d (tptr tschar))
          (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
      (Econst_int (Int.repr 0) tint))
    (Sreturn (Some (Econst_int (Int.repr 1) tint)))))
|}.

Definition f_drop := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _text noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sifthenelse (Ebinop One
               (Efield
                 (Ederef (Etempvar _s (tptr (Tstruct _text noattr)))
                   (Tstruct _text noattr)) _d (tptr tschar))
               (Efield
                 (Ederef (Etempvar _s (tptr (Tstruct _text noattr)))
                   (Tstruct _text noattr)) _room (tarray tschar 16)) tint)
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Efield
       (Ederef (Etempvar _s (tptr (Tstruct _text noattr)))
         (Tstruct _text noattr)) _d (tptr tschar)) :: nil))
  Sskip)
|}.

Definition f_ok_all := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _text noattr)) :: nil);
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _init (Tfunction ((tptr (Tstruct _text noattr)) :: nil) tvoid
                  cc_default))
    ((Eaddrof (Evar _h (Tstruct _text noattr)) (tptr (Tstruct _text noattr))) ::
     nil))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _set (Tfunction
                     ((tptr (Tstruct _text noattr)) :: tulong :: nil) tint
                     cc_default))
        ((Eaddrof (Evar _h (Tstruct _text noattr))
           (tptr (Tstruct _text noattr))) :: (Etempvar _n tulong) :: nil))
      (Sifthenelse (Eunop Onotbool (Etempvar _t'1 tint) tint)
        (Sreturn (Some (Econst_int (Int.repr 1) tint)))
        Sskip))
    (Ssequence
      (Scall None
        (Evar _drop (Tfunction ((tptr (Tstruct _text noattr)) :: nil) tvoid
                      cc_default))
        ((Eaddrof (Evar _h (Tstruct _text noattr))
           (tptr (Tstruct _text noattr))) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_ok_two := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _text noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _init (Tfunction ((tptr (Tstruct _text noattr)) :: nil) tvoid
                  cc_default))
    ((Eaddrof (Evar _h (Tstruct _text noattr)) (tptr (Tstruct _text noattr))) ::
     nil))
  (Ssequence
    (Scall None
      (Evar _set (Tfunction ((tptr (Tstruct _text noattr)) :: tulong :: nil)
                   tint cc_default))
      ((Eaddrof (Evar _h (Tstruct _text noattr))
         (tptr (Tstruct _text noattr))) :: (Etempvar _n tulong) :: nil))
    (Ssequence
      (Scall None
        (Evar _set (Tfunction
                     ((tptr (Tstruct _text noattr)) :: tulong :: nil) tint
                     cc_default))
        ((Eaddrof (Evar _h (Tstruct _text noattr))
           (tptr (Tstruct _text noattr))) ::
         (Ebinop Oadd (Etempvar _n tulong) (Econst_int (Int.repr 1) tint)
           tulong) :: nil))
      (Ssequence
        (Scall None
          (Evar _drop (Tfunction ((tptr (Tstruct _text noattr)) :: nil) tvoid
                        cc_default))
          ((Eaddrof (Evar _h (Tstruct _text noattr))
             (tptr (Tstruct _text noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_leak_all := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _text noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _init (Tfunction ((tptr (Tstruct _text noattr)) :: nil) tvoid
                  cc_default))
    ((Eaddrof (Evar _h (Tstruct _text noattr)) (tptr (Tstruct _text noattr))) ::
     nil))
  (Ssequence
    (Scall None
      (Evar _set (Tfunction ((tptr (Tstruct _text noattr)) :: tulong :: nil)
                   tint cc_default))
      ((Eaddrof (Evar _h (Tstruct _text noattr))
         (tptr (Tstruct _text noattr))) :: (Etempvar _n tulong) :: nil))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_bad_all := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _text noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _init (Tfunction ((tptr (Tstruct _text noattr)) :: nil) tvoid
                  cc_default))
    ((Eaddrof (Evar _h (Tstruct _text noattr)) (tptr (Tstruct _text noattr))) ::
     nil))
  (Ssequence
    (Scall None
      (Evar _set (Tfunction ((tptr (Tstruct _text noattr)) :: tulong :: nil)
                   tint cc_default))
      ((Eaddrof (Evar _h (Tstruct _text noattr))
         (tptr (Tstruct _text noattr))) :: (Etempvar _n tulong) :: nil))
    (Ssequence
      (Scall None
        (Evar _drop (Tfunction ((tptr (Tstruct _text noattr)) :: nil) tvoid
                      cc_default))
        ((Eaddrof (Evar _h (Tstruct _text noattr))
           (tptr (Tstruct _text noattr))) :: nil))
      (Ssequence
        (Scall None
          (Evar _drop (Tfunction ((tptr (Tstruct _text noattr)) :: nil) tvoid
                        cc_default))
          ((Eaddrof (Evar _h (Tstruct _text noattr))
             (tptr (Tstruct _text noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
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
            (Evar _ok_all (Tfunction (tulong :: nil) tint cc_default))
            ((Econst_int (Int.repr 20) tint) :: nil))
          (Scall (Some _t'2)
            (Evar _ok_two (Tfunction (tulong :: nil) tint cc_default))
            ((Econst_int (Int.repr 3) tint) :: nil)))
        (Scall (Some _t'3)
          (Evar _leak_all (Tfunction (tulong :: nil) tint cc_default))
          ((Econst_int (Int.repr 20) tint) :: nil)))
      (Scall (Some _t'4)
        (Evar _bad_all (Tfunction (tulong :: nil) tint cc_default))
        ((Econst_int (Int.repr 20) tint) :: nil)))
    (Sreturn (Some (Ebinop Oadd
                     (Ebinop Oadd
                       (Ebinop Oadd (Etempvar _t'1 tint) (Etempvar _t'2 tint)
                         tint) (Etempvar _t'3 tint) tint)
                     (Etempvar _t'4 tint) tint))))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition composites : list composite_definition :=
(Composite _text Struct
   (Member_plain _d (tptr tschar) :: Member_plain _n tulong ::
    Member_plain _room (tarray tschar 16) ::
    Member_plain _end (tptr tschar) :: nil)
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
 (_memcpy,
   Gfun(External (EF_external "memcpy"
                   (mksignature (AST.Xptr :: AST.Xptr :: AST.Xlong :: nil)
                     AST.Xptr cc_default))
     ((tptr tvoid) :: (tptr tvoid) :: tulong :: nil) (tptr tvoid)
     cc_default)) ::
 (_memset,
   Gfun(External (EF_external "memset"
                   (mksignature (AST.Xptr :: AST.Xint :: AST.Xlong :: nil)
                     AST.Xptr cc_default))
     ((tptr tvoid) :: tint :: tulong :: nil) (tptr tvoid) cc_default)) ::
 (_ok_first, Gfun(Internal f_ok_first)) ::
 (_ok_cleared, Gfun(Internal f_ok_cleared)) ::
 (_ok_else, Gfun(Internal f_ok_else)) ::
 (_ok_choice, Gfun(Internal f_ok_choice)) ::
 (_ok_grow, Gfun(Internal f_ok_grow)) ::
 (_ok_flag, Gfun(Internal f_ok_flag)) ::
 (_ok_reset, Gfun(Internal f_ok_reset)) ::
 (_ok_end, Gfun(Internal f_ok_end)) ::
 (_ok_only, Gfun(Internal f_ok_only)) ::
 (_leak_never, Gfun(Internal f_leak_never)) ::
 (_leak_grow, Gfun(Internal f_leak_grow)) ::
 (_bad_free, Gfun(Internal f_bad_free)) ::
 (_bad_twice, Gfun(Internal f_bad_twice)) ::
 (_bad_late, Gfun(Internal f_bad_late)) ::
 (_bad_end, Gfun(Internal f_bad_end)) ::
 (_bad_unset, Gfun(Internal f_bad_unset)) ::
 (_late_copied, Gfun(Internal f_late_copied)) ::
 (_late_taken, Gfun(Internal f_late_taken)) ::
 (_late_first, Gfun(Internal f_late_first)) ::
 (_init, Gfun(Internal f_init)) :: (_set, Gfun(Internal f_set)) ::
 (_drop, Gfun(Internal f_drop)) :: (_ok_all, Gfun(Internal f_ok_all)) ::
 (_ok_two, Gfun(Internal f_ok_two)) ::
 (_leak_all, Gfun(Internal f_leak_all)) ::
 (_bad_all, Gfun(Internal f_bad_all)) :: (_main, Gfun(Internal f_main)) ::
 nil).

Definition public_idents : list ident :=
(_main :: _bad_all :: _leak_all :: _ok_two :: _ok_all :: _drop :: _set ::
 _init :: _late_first :: _late_taken :: _late_copied :: _bad_unset ::
 _bad_end :: _bad_late :: _bad_twice :: _bad_free :: _leak_grow ::
 _leak_never :: _ok_only :: _ok_end :: _ok_reset :: _ok_flag :: _ok_grow ::
 _ok_choice :: _ok_else :: _ok_cleared :: _ok_first :: _memset :: _memcpy ::
 _free :: _malloc :: ___builtin_debug :: ___builtin_write32_reversed ::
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


