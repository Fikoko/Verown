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
  Definition source_file := "same.c".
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
Definition ___stringlit_1 : ident := $"__stringlit_1".
Definition _a : ident := $"a".
Definition _array : ident := $"array".
Definition _array_changed : ident := $"array_changed".
Definition _at : ident := $"at".
Definition _b : ident := $"b".
Definition _both : ident := $"both".
Definition _buf : ident := $"buf".
Definition _buffer : ident := $"buffer".
Definition _changed : ident := $"changed".
Definition _end : ident := $"end".
Definition _equal : ident := $"equal".
Definition _fields : ident := $"fields".
Definition _free : ident := $"free".
Definition _function_between : ident := $"function_between".
Definition _i : ident := $"i".
Definition _in_array : ident := $"in_array".
Definition _j : ident := $"j".
Definition _k : ident := $"k".
Definition _length : ident := $"length".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _mine : ident := $"mine".
Definition _n : ident := $"n".
Definition _names : ident := $"names".
Definition _opposite : ident := $"opposite".
Definition _order : ident := $"order".
Definition _other : ident := $"other".
Definition _p : ident := $"p".
Definition _pair : ident := $"pair".
Definition _position : ident := $"position".
Definition _printf : ident := $"printf".
Definition _q : ident := $"q".
Definition _released : ident := $"released".
Definition _remembered : ident := $"remembered".
Definition _s : ident := $"s".
Definition _same_twice : ident := $"same_twice".
Definition _t : ident := $"t".
Definition _u : ident := $"u".
Definition _wrong_way : ident := $"wrong_way".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.

Definition v___stringlit_1 := {|
  gvar_info := (tarray tschar 4);
  gvar_init := (Init_int8 (Int.repr 37) :: Init_int8 (Int.repr 100) ::
                Init_int8 (Int.repr 10) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition f_same_twice := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr tschar)) :: (_q, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _t (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr tschar))
                   (Etempvar _q (tptr tschar)) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 8) tint) :: nil))
          (Sset _t (Etempvar _t'1 (tptr tvoid))))
        (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
          (Sreturn (Some (Eunop Oneg (Econst_int (Int.repr 1) tint) tint)))
          Sskip))
      Sskip)
    (Ssequence
      (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr tschar))
                     (Etempvar _q (tptr tschar)) tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _t (tptr tschar)) :: nil))
        Sskip)
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_opposite := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr tschar)) :: (_q, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _t (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Sifthenelse (Ebinop One (Etempvar _p (tptr tschar))
                   (Etempvar _q (tptr tschar)) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 8) tint) :: nil))
          (Sset _t (Etempvar _t'1 (tptr tvoid))))
        (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
          (Sreturn (Some (Eunop Oneg (Econst_int (Int.repr 1) tint) tint)))
          Sskip))
      Sskip)
    (Ssequence
      (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr tschar))
                     (Etempvar _q (tptr tschar)) tint)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))
        Sskip)
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _t (tptr tschar)) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_buffer := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_buf, (tarray tschar 64)) :: nil);
  fn_temps := ((_p, (tptr tschar)) :: (_mine, (tptr tschar)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _p (Evar _buf (tarray tschar 64)))
  (Ssequence
    (Sset _mine (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
    (Ssequence
      (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                     (Econst_int (Int.repr 64) tint) tint)
        (Ssequence
          (Ssequence
            (Scall (Some _t'1)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default)) ((Etempvar _n tulong) :: nil))
            (Sset _p (Etempvar _t'1 (tptr tvoid))))
          (Ssequence
            (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tschar)) tint)
              (Sreturn (Some (Eunop Oneg (Econst_int (Int.repr 1) tint) tint)))
              Sskip)
            (Sset _mine (Etempvar _p (tptr tschar)))))
        Sskip)
      (Ssequence
        (Sassign
          (Ederef
            (Ebinop Oadd (Etempvar _p (tptr tschar))
              (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
          (Econst_int (Int.repr 0) tint))
        (Ssequence
          (Scall None
            (Evar _printf (Tfunction ((tptr tschar) :: nil) tint
                            {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|}))
            ((Evar ___stringlit_1 (tarray tschar 4)) ::
             (Ederef
               (Ebinop Oadd (Etempvar _p (tptr tschar))
                 (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar) ::
             nil))
          (Ssequence
            (Sifthenelse (Etempvar _mine (tptr tschar))
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Etempvar _mine (tptr tschar)) :: nil))
              Sskip)
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))
|}.

Definition f_fields := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _pair noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _t (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Sifthenelse (Ebinop One
                   (Efield
                     (Ederef (Etempvar _s (tptr (Tstruct _pair noattr)))
                       (Tstruct _pair noattr)) _a (tptr tschar))
                   (Efield
                     (Ederef (Etempvar _s (tptr (Tstruct _pair noattr)))
                       (Tstruct _pair noattr)) _b (tptr tschar)) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 8) tint) :: nil))
          (Sset _t (Etempvar _t'1 (tptr tvoid))))
        (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
          (Sreturn (Some (Eunop Oneg (Econst_int (Int.repr 1) tint) tint)))
          Sskip))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _printf (Tfunction ((tptr tschar) :: nil) tint
                        {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|}))
        ((Evar ___stringlit_1 (tarray tschar 4)) ::
         (Efield
           (Ederef (Etempvar _s (tptr (Tstruct _pair noattr)))
             (Tstruct _pair noattr)) _n tint) :: nil))
      (Ssequence
        (Sifthenelse (Ebinop One
                       (Efield
                         (Ederef (Etempvar _s (tptr (Tstruct _pair noattr)))
                           (Tstruct _pair noattr)) _a (tptr tschar))
                       (Efield
                         (Ederef (Etempvar _s (tptr (Tstruct _pair noattr)))
                           (Tstruct _pair noattr)) _b (tptr tschar)) tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _t (tptr tschar)) :: nil))
          Sskip)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_position := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_at, (tptr tschar)) :: (_end, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_u, (tptr tschar)) ::
               (_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _t (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Sifthenelse (Ebinop Olt (Etempvar _at (tptr tschar))
                   (Etempvar _end (tptr tschar)) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 8) tint) :: nil))
          (Sset _t (Etempvar _t'1 (tptr tvoid))))
        (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
          (Sreturn (Some (Eunop Oneg (Econst_int (Int.repr 1) tint) tint)))
          Sskip))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 4) tint) :: nil))
        (Sset _u (Etempvar _t'2 (tptr tvoid))))
      (Ssequence
        (Scall None
          (Evar _printf (Tfunction ((tptr tschar) :: nil) tint
                          {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|}))
          ((Evar ___stringlit_1 (tarray tschar 4)) ::
           (Ebinop One (Etempvar _u (tptr tschar))
             (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint) ::
           nil))
        (Ssequence
          (Sifthenelse (Etempvar _u (tptr tschar))
            (Sassign
              (Ederef
                (Ebinop Oadd (Etempvar _u (tptr tschar))
                  (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
              (Econst_int (Int.repr 1) tint))
            Sskip)
          (Ssequence
            (Sifthenelse (Ebinop Oge (Etempvar _at (tptr tschar))
                           (Etempvar _end (tptr tschar)) tint)
              (Ssequence
                (Scall None
                  (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                cc_default))
                  ((Etempvar _u (tptr tschar)) :: nil))
                (Sreturn (Some (Econst_int (Int.repr 0) tint))))
              Sskip)
            (Ssequence
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Etempvar _t (tptr tschar)) :: nil))
              (Ssequence
                (Scall None
                  (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                cc_default))
                  ((Etempvar _u (tptr tschar)) :: nil))
                (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))))
|}.

Definition f_both := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr tschar)) :: (_q, (tptr tschar)) :: (_k, tint) ::
                nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_t'3, tint) :: (_t'2, tint) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _t (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Ssequence
      (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr tschar))
                     (Etempvar _q (tptr tschar)) tint)
        (Sset _t'2
          (Ecast
            (Ebinop Ogt (Etempvar _k tint) (Econst_int (Int.repr 0) tint)
              tint) tbool))
        (Sset _t'2 (Econst_int (Int.repr 0) tint)))
      (Sifthenelse (Etempvar _t'2 tint)
        (Ssequence
          (Ssequence
            (Scall (Some _t'1)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default))
              ((Econst_int (Int.repr 8) tint) :: nil))
            (Sset _t (Etempvar _t'1 (tptr tvoid))))
          (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
            (Sreturn (Some (Eunop Oneg (Econst_int (Int.repr 1) tint) tint)))
            Sskip))
        Sskip))
    (Ssequence
      (Ssequence
        (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr tschar))
                       (Etempvar _q (tptr tschar)) tint)
          (Sset _t'3
            (Ecast
              (Ebinop Ogt (Etempvar _k tint) (Econst_int (Int.repr 0) tint)
                tint) tbool))
          (Sset _t'3 (Econst_int (Int.repr 0) tint)))
        (Sifthenelse (Etempvar _t'3 tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _t (tptr tschar)) :: nil))
          Sskip))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_array := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr tschar)) :: nil);
  fn_vars := ((_buf, (tarray tschar 16)) :: nil);
  fn_temps := ((_t, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _t (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Sassign
      (Ederef
        (Ebinop Oadd (Evar _buf (tarray tschar 16))
          (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr tschar))
                     (Evar _buf (tarray tschar 16)) tint)
        (Ssequence
          (Ssequence
            (Scall (Some _t'1)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default))
              ((Econst_int (Int.repr 8) tint) :: nil))
            (Sset _t (Etempvar _t'1 (tptr tvoid))))
          (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
            (Sreturn (Some (Eunop Oneg (Econst_int (Int.repr 1) tint) tint)))
            Sskip))
        Sskip)
      (Ssequence
        (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr tschar))
                       (Evar _buf (tarray tschar 16)) tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _t (tptr tschar)) :: nil))
          Sskip)
        (Sreturn (Some (Ederef
                         (Ebinop Oadd (Evar _buf (tarray tschar 16))
                           (Econst_int (Int.repr 0) tint) (tptr tschar))
                         tschar)))))))
|}.

Definition f_changed := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr tschar)) :: (_q, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _t (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr tschar))
                   (Etempvar _q (tptr tschar)) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 8) tint) :: nil))
          (Sset _t (Etempvar _t'1 (tptr tvoid))))
        (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
          (Sreturn (Some (Eunop Oneg (Econst_int (Int.repr 1) tint) tint)))
          Sskip))
      Sskip)
    (Ssequence
      (Sset _p
        (Ebinop Oadd (Etempvar _p (tptr tschar))
          (Econst_int (Int.repr 1) tint) (tptr tschar)))
      (Ssequence
        (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr tschar))
                       (Etempvar _q (tptr tschar)) tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _t (tptr tschar)) :: nil))
          Sskip)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_other := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _pair noattr))) :: (_q, (tptr tschar)) ::
                nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _t (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Sifthenelse (Ebinop Oeq
                   (Efield
                     (Ederef (Etempvar _s (tptr (Tstruct _pair noattr)))
                       (Tstruct _pair noattr)) _a (tptr tschar))
                   (Etempvar _q (tptr tschar)) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 8) tint) :: nil))
          (Sset _t (Etempvar _t'1 (tptr tvoid))))
        (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
          (Sreturn (Some (Eunop Oneg (Econst_int (Int.repr 1) tint) tint)))
          Sskip))
      Sskip)
    (Ssequence
      (Sifthenelse (Ebinop Oeq
                     (Efield
                       (Ederef (Etempvar _s (tptr (Tstruct _pair noattr)))
                         (Tstruct _pair noattr)) _b (tptr tschar))
                     (Etempvar _q (tptr tschar)) tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _t (tptr tschar)) :: nil))
        Sskip)
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_wrong_way := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr tschar)) :: (_q, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _t (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
      (Sreturn (Some (Eunop Oneg (Econst_int (Int.repr 1) tint) tint)))
      Sskip)
    (Ssequence
      (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr tschar))
                     (Etempvar _q (tptr tschar)) tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _t (tptr tschar)) :: nil))
        Sskip)
      (Ssequence
        (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr tschar))
                       (Etempvar _q (tptr tschar)) tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _t (tptr tschar)) :: nil))
          Sskip)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_released := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr tschar)) :: (_q, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_u, (tptr tschar)) ::
               (_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _t (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr tschar))
                   (Etempvar _q (tptr tschar)) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 8) tint) :: nil))
          (Sset _t (Etempvar _t'1 (tptr tvoid))))
        (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
          (Sreturn (Some (Eunop Oneg (Econst_int (Int.repr 1) tint) tint)))
          Sskip))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 4) tint) :: nil))
        (Sset _u (Etempvar _t'2 (tptr tvoid))))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _u (tptr tschar)) :: nil))
        (Ssequence
          (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr tschar))
                         (Etempvar _q (tptr tschar)) tint)
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _t (tptr tschar)) :: nil))
            Sskip)
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_length := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := ((_n, tint) :: nil);
  fn_body :=
(Ssequence
  (Sset _n (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Swhile
      (Ederef
        (Ebinop Oadd (Etempvar _s (tptr tschar)) (Etempvar _n tint)
          (tptr tschar)) tschar)
      (Sset _n
        (Ebinop Oadd (Etempvar _n tint) (Econst_int (Int.repr 1) tint) tint)))
    (Sreturn (Some (Etempvar _n tint)))))
|}.

Definition f_function_between := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr tschar)) :: (_q, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_t'2, tint) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Sset _t (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr tschar))
                   (Etempvar _q (tptr tschar)) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 8) tint) :: nil))
          (Sset _t (Etempvar _t'1 (tptr tvoid))))
        (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
          (Sreturn (Some (Eunop Oneg (Econst_int (Int.repr 1) tint) tint)))
          Sskip))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _length (Tfunction ((tptr tschar) :: nil) tint cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))
        (Scall None
          (Evar _printf (Tfunction ((tptr tschar) :: nil) tint
                          {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|}))
          ((Evar ___stringlit_1 (tarray tschar 4)) :: (Etempvar _t'2 tint) ::
           nil)))
      (Ssequence
        (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr tschar))
                       (Etempvar _q (tptr tschar)) tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _t (tptr tschar)) :: nil))
          Sskip)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_remembered := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr tschar)) :: (_q, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_equal, tint) ::
               (_u, (tptr tschar)) :: (_t'2, (tptr tvoid)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _t (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Sset _equal
      (Ebinop Oeq (Etempvar _p (tptr tschar)) (Etempvar _q (tptr tschar))
        tint))
    (Ssequence
      (Sifthenelse (Etempvar _equal tint)
        (Ssequence
          (Ssequence
            (Scall (Some _t'1)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default))
              ((Econst_int (Int.repr 8) tint) :: nil))
            (Sset _t (Etempvar _t'1 (tptr tvoid))))
          (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
            (Sreturn (Some (Eunop Oneg (Econst_int (Int.repr 1) tint) tint)))
            Sskip))
        Sskip)
      (Ssequence
        (Ssequence
          (Scall (Some _t'2)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 4) tint) :: nil))
          (Sset _u (Etempvar _t'2 (tptr tvoid))))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _u (tptr tschar)) :: nil))
          (Ssequence
            (Sifthenelse (Etempvar _equal tint)
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Etempvar _t (tptr tschar)) :: nil))
              Sskip)
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))
|}.

Definition f_in_array := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_names, (tptr (tptr tschar))) :: (_i, tint) ::
                (_q, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_k, tint) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Sset _t (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Sifthenelse (Ebinop Oeq
                   (Ederef
                     (Ebinop Oadd (Etempvar _names (tptr (tptr tschar)))
                       (Etempvar _i tint) (tptr (tptr tschar)))
                     (tptr tschar)) (Etempvar _q (tptr tschar)) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 8) tint) :: nil))
          (Sset _t (Etempvar _t'1 (tptr tvoid))))
        (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
          (Sreturn (Some (Eunop Oneg (Econst_int (Int.repr 1) tint) tint)))
          Sskip))
      Sskip)
    (Ssequence
      (Ssequence
        (Sset _k (Econst_int (Int.repr 0) tint))
        (Sloop
          (Ssequence
            (Sifthenelse (Ebinop Olt (Etempvar _k tint)
                           (Econst_int (Int.repr 3) tint) tint)
              Sskip
              Sbreak)
            (Scall None
              (Evar _printf (Tfunction ((tptr tschar) :: nil) tint
                              {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|}))
              ((Evar ___stringlit_1 (tarray tschar 4)) ::
               (Etempvar _k tint) :: nil)))
          (Sset _k
            (Ebinop Oadd (Etempvar _k tint) (Econst_int (Int.repr 1) tint)
              tint))))
      (Ssequence
        (Sifthenelse (Ebinop One
                       (Ederef
                         (Ebinop Oadd (Etempvar _names (tptr (tptr tschar)))
                           (Etempvar _i tint) (tptr (tptr tschar)))
                         (tptr tschar)) (Etempvar _q (tptr tschar)) tint)
          (Sreturn (Some (Econst_int (Int.repr 1) tint)))
          Sskip)
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _t (tptr tschar)) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_array_changed := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_names, (tptr (tptr tschar))) :: (_i, tint) :: (_j, tint) ::
                (_q, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _t (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Sifthenelse (Ebinop Oeq
                   (Ederef
                     (Ebinop Oadd (Etempvar _names (tptr (tptr tschar)))
                       (Etempvar _i tint) (tptr (tptr tschar)))
                     (tptr tschar)) (Etempvar _q (tptr tschar)) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 8) tint) :: nil))
          (Sset _t (Etempvar _t'1 (tptr tvoid))))
        (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
          (Sreturn (Some (Eunop Oneg (Econst_int (Int.repr 1) tint) tint)))
          Sskip))
      Sskip)
    (Ssequence
      (Sassign
        (Ederef
          (Ebinop Oadd (Etempvar _names (tptr (tptr tschar)))
            (Etempvar _j tint) (tptr (tptr tschar))) (tptr tschar))
        (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
      (Ssequence
        (Sifthenelse (Ebinop Oeq
                       (Ederef
                         (Ebinop Oadd (Etempvar _names (tptr (tptr tschar)))
                           (Etempvar _i tint) (tptr (tptr tschar)))
                         (tptr tschar)) (Etempvar _q (tptr tschar)) tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _t (tptr tschar)) :: nil))
          Sskip)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_order := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr tschar)) :: (_q, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _t (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Sifthenelse (Ebinop Olt (Etempvar _p (tptr tschar))
                   (Etempvar _q (tptr tschar)) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 8) tint) :: nil))
          (Sset _t (Etempvar _t'1 (tptr tvoid))))
        (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
          (Sreturn (Some (Eunop Oneg (Econst_int (Int.repr 1) tint) tint)))
          Sskip))
      Sskip)
    (Ssequence
      (Sifthenelse (Ebinop Ole (Etempvar _p (tptr tschar))
                     (Etempvar _q (tptr tschar)) tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _t (tptr tschar)) :: nil))
        Sskip)
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition composites : list composite_definition :=
(Composite _pair Struct
   (Member_plain _a (tptr tschar) :: Member_plain _b (tptr tschar) ::
    Member_plain _n tint :: nil)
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
     cc_default)) :: (___stringlit_1, Gvar v___stringlit_1) ::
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
 (_printf,
   Gfun(External (EF_external "printf"
                   (mksignature (AST.Xptr :: nil) AST.Xint
                     {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|}))
     ((tptr tschar) :: nil) tint
     {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|})) ::
 (_same_twice, Gfun(Internal f_same_twice)) ::
 (_opposite, Gfun(Internal f_opposite)) ::
 (_buffer, Gfun(Internal f_buffer)) :: (_fields, Gfun(Internal f_fields)) ::
 (_position, Gfun(Internal f_position)) :: (_both, Gfun(Internal f_both)) ::
 (_array, Gfun(Internal f_array)) :: (_changed, Gfun(Internal f_changed)) ::
 (_other, Gfun(Internal f_other)) ::
 (_wrong_way, Gfun(Internal f_wrong_way)) ::
 (_released, Gfun(Internal f_released)) ::
 (_length, Gfun(Internal f_length)) ::
 (_function_between, Gfun(Internal f_function_between)) ::
 (_remembered, Gfun(Internal f_remembered)) ::
 (_in_array, Gfun(Internal f_in_array)) ::
 (_array_changed, Gfun(Internal f_array_changed)) ::
 (_order, Gfun(Internal f_order)) :: nil).

Definition public_idents : list ident :=
(_order :: _array_changed :: _in_array :: _remembered :: _function_between ::
 _released :: _wrong_way :: _other :: _changed :: _array :: _both ::
 _position :: _fields :: _buffer :: _opposite :: _same_twice :: _printf ::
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


