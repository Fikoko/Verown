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
  Definition source_file := "stack.c".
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
Definition _buf : ident := $"buf".
Definition _by_a_function : ident := $"by_a_function".
Definition _cap : ident := $"cap".
Definition _conditional : ident := $"conditional".
Definition _data : ident := $"data".
Definition _first : ident := $"first".
Definition _free : ident := $"free".
Definition _global_buffer : ident := $"global_buffer".
Definition _growing : ident := $"growing".
Definition _here : ident := $"here".
Definition _i : ident := $"i".
Definition _i__1 : ident := $"i__1".
Definition _k : ident := $"k".
Definition _len : ident := $"len".
Definition _local : ident := $"local".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _memcpy : ident := $"memcpy".
Definition _memset : ident := $"memset".
Definition _more : ident := $"more".
Definition _moved_on : ident := $"moved_on".
Definition _n : ident := $"n".
Definition _next : ident := $"next".
Definition _node : ident := $"node".
Definition _one : ident := $"one".
Definition _one_node : ident := $"one_node".
Definition _one_way_out : ident := $"one_way_out".
Definition _other : ident := $"other".
Definition _other_buffer : ident := $"other_buffer".
Definition _p : ident := $"p".
Definition _plain : ident := $"plain".
Definition _printf : ident := $"printf".
Definition _q : ident := $"q".
Definition _r : ident := $"r".
Definition _release : ident := $"release".
Definition _shared : ident := $"shared".
Definition _sum : ident := $"sum".
Definition _two : ident := $"two".
Definition _two_buffers : ident := $"two_buffers".
Definition _two_ways_out : ident := $"two_ways_out".
Definition _used_later : ident := $"used_later".
Definition _wrong_way : ident := $"wrong_way".
Definition _x : ident := $"x".
Definition _t'1 : ident := 128%positive.
Definition _t'10 : ident := 137%positive.
Definition _t'11 : ident := 138%positive.
Definition _t'12 : ident := 139%positive.
Definition _t'13 : ident := 140%positive.
Definition _t'14 : ident := 141%positive.
Definition _t'15 : ident := 142%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.
Definition _t'4 : ident := 131%positive.
Definition _t'5 : ident := 132%positive.
Definition _t'6 : ident := 133%positive.
Definition _t'7 : ident := 134%positive.
Definition _t'8 : ident := 135%positive.
Definition _t'9 : ident := 136%positive.

Definition v___stringlit_1 := {|
  gvar_info := (tarray tschar 4);
  gvar_init := (Init_int8 (Int.repr 37) :: Init_int8 (Int.repr 100) ::
                Init_int8 (Int.repr 10) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition f_plain := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_buf, (tarray tschar 64)) :: nil);
  fn_temps := ((_p, (tptr tschar)) :: (_r, tint) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Sset _p (Evar _buf (tarray tschar 64)))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                   (Esizeof (tarray tschar 64) tulong) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Etempvar _n tulong) :: nil))
          (Sset _p (Etempvar _t'1 (tptr tvoid))))
        (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tschar)) tint)
          (Sreturn (Some (Eunop Oneg (Econst_int (Int.repr 1) tint) tint)))
          Sskip))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                        (tptr tvoid) cc_default))
        ((Etempvar _p (tptr tschar)) :: (Econst_int (Int.repr 0) tint) ::
         (Etempvar _n tulong) :: nil))
      (Ssequence
        (Sset _r
          (Ederef
            (Ebinop Oadd (Etempvar _p (tptr tschar))
              (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar))
        (Ssequence
          (Sifthenelse (Ebinop One (Etempvar _p (tptr tschar))
                         (Evar _buf (tarray tschar 64)) tint)
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _p (tptr tschar)) :: nil))
            Sskip)
          (Sreturn (Some (Etempvar _r tint))))))))
|}.

Definition f_conditional := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_buf, (tarray tschar 64)) :: nil);
  fn_temps := ((_p, (tptr tschar)) :: (_t'2, (tptr tvoid)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                   (Esizeof (tarray tschar 64) tulong) tint)
      (Ssequence
        (Scall (Some _t'2)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Etempvar _n tulong) :: nil))
        (Sset _t'1 (Ecast (Etempvar _t'2 (tptr tvoid)) (tptr tvoid))))
      (Sset _t'1 (Ecast (Evar _buf (tarray tschar 64)) (tptr tvoid))))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr tschar))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
      (Sreturn (Some (Eunop Oneg (Econst_int (Int.repr 1) tint) tint)))
      Sskip)
    (Ssequence
      (Sassign
        (Ederef
          (Ebinop Oadd (Etempvar _p (tptr tschar))
            (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
        (Econst_int (Int.repr 1) tint))
      (Ssequence
        (Sifthenelse (Ebinop Oeq (Evar _buf (tarray tschar 64))
                       (Etempvar _p (tptr tschar)) tint)
          (Sreturn (Some (Econst_int (Int.repr 0) tint)))
          Sskip)
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _p (tptr tschar)) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_two_ways_out := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_buf, (tarray tschar 64)) :: nil);
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _p (Evar _buf (tarray tschar 64)))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                   (Esizeof (tarray tschar 64) tulong) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Etempvar _n tulong) :: nil))
          (Sset _p (Etempvar _t'1 (tptr tvoid))))
        (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tschar)) tint)
          (Sreturn (Some (Eunop Oneg (Econst_int (Int.repr 1) tint) tint)))
          Sskip))
      Sskip)
    (Ssequence
      (Sassign
        (Ederef
          (Ebinop Oadd (Etempvar _p (tptr tschar))
            (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
        (Ecast (Etempvar _n tulong) tschar))
      (Ssequence
        (Scall None
          (Evar _printf (Tfunction ((tptr tschar) :: nil) tint
                          {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|}))
          ((Evar ___stringlit_1 (tarray tschar 4)) ::
           (Ederef
             (Ebinop Oadd (Etempvar _p (tptr tschar))
               (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar) :: nil))
        (Ssequence
          (Sifthenelse (Ebinop Oeq
                         (Ederef
                           (Ebinop Oadd (Etempvar _p (tptr tschar))
                             (Econst_int (Int.repr 0) tint) (tptr tschar))
                           tschar) (Econst_int (Int.repr 0) tint) tint)
            (Ssequence
              (Sifthenelse (Ebinop One (Etempvar _p (tptr tschar))
                             (Evar _buf (tarray tschar 64)) tint)
                (Scall None
                  (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                cc_default))
                  ((Etempvar _p (tptr tschar)) :: nil))
                Sskip)
              (Sreturn (Some (Econst_int (Int.repr 1) tint))))
            Sskip)
          (Ssequence
            (Sassign
              (Ederef
                (Ebinop Oadd (Etempvar _p (tptr tschar))
                  (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
              (Econst_int (Int.repr 1) tint))
            (Ssequence
              (Sifthenelse (Ebinop One (Etempvar _p (tptr tschar))
                             (Evar _buf (tarray tschar 64)) tint)
                (Scall None
                  (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                cc_default))
                  ((Etempvar _p (tptr tschar)) :: nil))
                Sskip)
              (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))))
|}.

Definition f_two_buffers := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: (_k, tulong) :: nil);
  fn_vars := ((_one, (tarray tschar 64)) :: (_two, (tarray tschar 64)) ::
              nil);
  fn_temps := ((_p, (tptr tschar)) :: (_q, (tptr tschar)) ::
               (_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _p (Evar _one (tarray tschar 64)))
  (Ssequence
    (Sset _q (Evar _two (tarray tschar 64)))
    (Ssequence
      (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                     (Econst_int (Int.repr 64) tint) tint)
        (Ssequence
          (Ssequence
            (Scall (Some _t'1)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default)) ((Etempvar _n tulong) :: nil))
            (Sset _p (Etempvar _t'1 (tptr tvoid))))
          (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tschar)) tint)
            (Sreturn (Some (Eunop Oneg (Econst_int (Int.repr 1) tint) tint)))
            Sskip))
        Sskip)
      (Ssequence
        (Sifthenelse (Ebinop Ogt (Etempvar _k tulong)
                       (Econst_int (Int.repr 64) tint) tint)
          (Ssequence
            (Ssequence
              (Scall (Some _t'2)
                (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                                cc_default)) ((Etempvar _k tulong) :: nil))
              (Sset _q (Etempvar _t'2 (tptr tvoid))))
            (Sifthenelse (Eunop Onotbool (Etempvar _q (tptr tschar)) tint)
              (Ssequence
                (Sifthenelse (Ebinop One (Etempvar _p (tptr tschar))
                               (Evar _one (tarray tschar 64)) tint)
                  (Scall None
                    (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                  cc_default))
                    ((Etempvar _p (tptr tschar)) :: nil))
                  Sskip)
                (Sreturn (Some (Eunop Oneg (Econst_int (Int.repr 1) tint)
                                 tint))))
              Sskip))
          Sskip)
        (Ssequence
          (Sassign
            (Ederef
              (Ebinop Oadd (Etempvar _p (tptr tschar))
                (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
            (Econst_int (Int.repr 0) tint))
          (Ssequence
            (Sassign
              (Ederef
                (Ebinop Oadd (Etempvar _q (tptr tschar))
                  (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
              (Econst_int (Int.repr 0) tint))
            (Ssequence
              (Sifthenelse (Ebinop One (Etempvar _p (tptr tschar))
                             (Evar _one (tarray tschar 64)) tint)
                (Scall None
                  (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                cc_default))
                  ((Etempvar _p (tptr tschar)) :: nil))
                Sskip)
              (Ssequence
                (Sifthenelse (Ebinop One (Etempvar _q (tptr tschar))
                               (Evar _two (tarray tschar 64)) tint)
                  (Scall None
                    (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                  cc_default))
                    ((Etempvar _q (tptr tschar)) :: nil))
                  Sskip)
                (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))))
|}.

Definition f_growing := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_first, (tarray tint 4)) :: nil);
  fn_temps := ((_data, (tptr tint)) :: (_cap, tint) :: (_len, tint) ::
               (_i, tint) :: (_more, (tptr tint)) :: (_sum, tint) ::
               (_i__1, tint) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _data (Evar _first (tarray tint 4)))
  (Ssequence
    (Sset _cap (Econst_int (Int.repr 4) tint))
    (Ssequence
      (Sset _len (Econst_int (Int.repr 0) tint))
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
                (Sifthenelse (Ebinop Oeq (Etempvar _len tint)
                               (Etempvar _cap tint) tint)
                  (Ssequence
                    (Ssequence
                      (Scall (Some _t'1)
                        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                                        cc_default))
                        ((Ebinop Omul
                           (Ebinop Omul (Econst_int (Int.repr 2) tint)
                             (Etempvar _cap tint) tint) (Esizeof tint tulong)
                           tulong) :: nil))
                      (Sset _more (Etempvar _t'1 (tptr tvoid))))
                    (Ssequence
                      (Sifthenelse (Eunop Onotbool
                                     (Etempvar _more (tptr tint)) tint)
                        (Ssequence
                          (Sifthenelse (Ebinop One
                                         (Etempvar _data (tptr tint))
                                         (Evar _first (tarray tint 4)) tint)
                            (Scall None
                              (Evar _free (Tfunction ((tptr tvoid) :: nil)
                                            tvoid cc_default))
                              ((Etempvar _data (tptr tint)) :: nil))
                            Sskip)
                          (Sreturn (Some (Eunop Oneg
                                           (Econst_int (Int.repr 1) tint)
                                           tint))))
                        Sskip)
                      (Ssequence
                        (Scall None
                          (Evar _memcpy (Tfunction
                                          ((tptr tvoid) :: (tptr tvoid) ::
                                           tulong :: nil) (tptr tvoid)
                                          cc_default))
                          ((Etempvar _more (tptr tint)) ::
                           (Etempvar _data (tptr tint)) ::
                           (Ebinop Omul (Etempvar _len tint)
                             (Esizeof tint tulong) tulong) :: nil))
                        (Ssequence
                          (Sifthenelse (Ebinop One
                                         (Etempvar _data (tptr tint))
                                         (Evar _first (tarray tint 4)) tint)
                            (Scall None
                              (Evar _free (Tfunction ((tptr tvoid) :: nil)
                                            tvoid cc_default))
                              ((Etempvar _data (tptr tint)) :: nil))
                            Sskip)
                          (Ssequence
                            (Sset _data (Etempvar _more (tptr tint)))
                            (Sset _cap
                              (Ebinop Omul (Econst_int (Int.repr 2) tint)
                                (Etempvar _cap tint) tint)))))))
                  Sskip)
                (Ssequence
                  (Sassign
                    (Ederef
                      (Ebinop Oadd (Etempvar _data (tptr tint))
                        (Etempvar _len tint) (tptr tint)) tint)
                    (Etempvar _i tint))
                  (Sset _len
                    (Ebinop Oadd (Etempvar _len tint)
                      (Econst_int (Int.repr 1) tint) tint)))))
            (Sset _i
              (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
                tint))))
        (Ssequence
          (Sset _sum (Econst_int (Int.repr 0) tint))
          (Ssequence
            (Ssequence
              (Sset _i__1 (Econst_int (Int.repr 0) tint))
              (Sloop
                (Ssequence
                  (Sifthenelse (Ebinop Olt (Etempvar _i__1 tint)
                                 (Etempvar _len tint) tint)
                    Sskip
                    Sbreak)
                  (Sset _sum
                    (Ebinop Oadd (Etempvar _sum tint)
                      (Ederef
                        (Ebinop Oadd (Etempvar _data (tptr tint))
                          (Etempvar _i__1 tint) (tptr tint)) tint) tint)))
                (Sset _i__1
                  (Ebinop Oadd (Etempvar _i__1 tint)
                    (Econst_int (Int.repr 1) tint) tint))))
            (Ssequence
              (Sifthenelse (Ebinop One (Etempvar _data (tptr tint))
                             (Evar _first (tarray tint 4)) tint)
                (Scall None
                  (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                cc_default))
                  ((Etempvar _data (tptr tint)) :: nil))
                Sskip)
              (Sreturn (Some (Etempvar _sum tint))))))))))
|}.

Definition f_one_node := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_local, tint) :: nil);
  fn_vars := ((_here, (Tstruct _node noattr)) :: nil);
  fn_temps := ((_x, (tptr (Tstruct _node noattr))) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Sset _x
    (Eaddrof (Evar _here (Tstruct _node noattr))
      (tptr (Tstruct _node noattr))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _local tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Esizeof (Tstruct _node noattr) tulong) :: nil))
          (Sset _x (Etempvar _t'1 (tptr tvoid))))
        (Sifthenelse (Eunop Onotbool
                       (Etempvar _x (tptr (Tstruct _node noattr))) tint)
          (Sreturn (Some (Eunop Oneg (Econst_int (Int.repr 1) tint) tint)))
          Sskip))
      Sskip)
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _x (tptr (Tstruct _node noattr)))
            (Tstruct _node noattr)) _n tint) (Econst_int (Int.repr 1) tint))
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _x (tptr (Tstruct _node noattr)))
              (Tstruct _node noattr)) _next (tptr (Tstruct _node noattr)))
          (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
        (Ssequence
          (Sifthenelse (Ebinop One
                         (Etempvar _x (tptr (Tstruct _node noattr)))
                         (Eaddrof (Evar _here (Tstruct _node noattr))
                           (tptr (Tstruct _node noattr))) tint)
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _x (tptr (Tstruct _node noattr))) :: nil))
            Sskip)
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition v_shared := {|
  gvar_info := (tarray tschar 128);
  gvar_init := (Init_space 128 :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition f_global_buffer := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _p (Evar _shared (tarray tschar 128)))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                   (Esizeof (tarray tschar 128) tulong) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Etempvar _n tulong) :: nil))
          (Sset _p (Etempvar _t'1 (tptr tvoid))))
        (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tschar)) tint)
          (Sreturn (Some (Eunop Oneg (Econst_int (Int.repr 1) tint) tint)))
          Sskip))
      Sskip)
    (Ssequence
      (Sassign
        (Ederef
          (Ebinop Oadd (Etempvar _p (tptr tschar))
            (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
        (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Sifthenelse (Ebinop One (Etempvar _p (tptr tschar))
                       (Evar _shared (tarray tschar 128)) tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _p (tptr tschar)) :: nil))
          Sskip)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_release := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
  ((Etempvar _p (tptr tschar)) :: nil))
|}.

Definition f_by_a_function := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_buf, (tarray tschar 64)) :: nil);
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _p (Evar _buf (tarray tschar 64)))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                   (Esizeof (tarray tschar 64) tulong) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Etempvar _n tulong) :: nil))
          (Sset _p (Etempvar _t'1 (tptr tvoid))))
        (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tschar)) tint)
          (Sreturn (Some (Eunop Oneg (Econst_int (Int.repr 1) tint) tint)))
          Sskip))
      Sskip)
    (Ssequence
      (Sassign
        (Ederef
          (Ebinop Oadd (Etempvar _p (tptr tschar))
            (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
        (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Sifthenelse (Ebinop One (Etempvar _p (tptr tschar))
                       (Evar _buf (tarray tschar 64)) tint)
          (Scall None
            (Evar _release (Tfunction ((tptr tschar) :: nil) tvoid
                             cc_default))
            ((Etempvar _p (tptr tschar)) :: nil))
          Sskip)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_wrong_way := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_buf, (tarray tschar 64)) :: nil);
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _p (Evar _buf (tarray tschar 64)))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                   (Esizeof (tarray tschar 64) tulong) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Etempvar _n tulong) :: nil))
          (Sset _p (Etempvar _t'1 (tptr tvoid))))
        (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tschar)) tint)
          (Sreturn (Some (Eunop Oneg (Econst_int (Int.repr 1) tint) tint)))
          Sskip))
      Sskip)
    (Ssequence
      (Sassign
        (Ederef
          (Ebinop Oadd (Etempvar _p (tptr tschar))
            (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
        (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr tschar))
                       (Evar _buf (tarray tschar 64)) tint)
          (Sreturn (Some (Econst_int (Int.repr 0) tint)))
          Sskip)
        (Sreturn (Some (Econst_int (Int.repr 1) tint)))))))
|}.

Definition f_other_buffer := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_buf, (tarray tschar 64)) :: (_other, (tarray tschar 64)) ::
              nil);
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _p (Evar _buf (tarray tschar 64)))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                   (Esizeof (tarray tschar 64) tulong) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Etempvar _n tulong) :: nil))
          (Sset _p (Etempvar _t'1 (tptr tvoid))))
        (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tschar)) tint)
          (Sreturn (Some (Eunop Oneg (Econst_int (Int.repr 1) tint) tint)))
          Sskip))
      Sskip)
    (Ssequence
      (Sassign
        (Ederef
          (Ebinop Oadd (Etempvar _p (tptr tschar))
            (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
        (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Sassign
          (Ederef
            (Ebinop Oadd (Evar _other (tarray tschar 64))
              (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
          (Econst_int (Int.repr 0) tint))
        (Ssequence
          (Sifthenelse (Ebinop Oeq (Etempvar _p (tptr tschar))
                         (Evar _other (tarray tschar 64)) tint)
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _p (tptr tschar)) :: nil))
            Sskip)
          (Sreturn (Some (Ederef
                           (Ebinop Oadd (Evar _other (tarray tschar 64))
                             (Econst_int (Int.repr 0) tint) (tptr tschar))
                           tschar))))))))
|}.

Definition f_one_way_out := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_buf, (tarray tschar 64)) :: nil);
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _p (Evar _buf (tarray tschar 64)))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                   (Esizeof (tarray tschar 64) tulong) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Etempvar _n tulong) :: nil))
          (Sset _p (Etempvar _t'1 (tptr tvoid))))
        (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tschar)) tint)
          (Sreturn (Some (Eunop Oneg (Econst_int (Int.repr 1) tint) tint)))
          Sskip))
      Sskip)
    (Ssequence
      (Sassign
        (Ederef
          (Ebinop Oadd (Etempvar _p (tptr tschar))
            (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
        (Ecast (Etempvar _n tulong) tschar))
      (Ssequence
        (Sifthenelse (Ebinop Oeq
                       (Ederef
                         (Ebinop Oadd (Etempvar _p (tptr tschar))
                           (Econst_int (Int.repr 0) tint) (tptr tschar))
                         tschar) (Econst_int (Int.repr 0) tint) tint)
          (Sreturn (Some (Econst_int (Int.repr 1) tint)))
          Sskip)
        (Ssequence
          (Sifthenelse (Ebinop One (Etempvar _p (tptr tschar))
                         (Evar _buf (tarray tschar 64)) tint)
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _p (tptr tschar)) :: nil))
            Sskip)
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_used_later := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_buf, (tarray tschar 64)) :: nil);
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _p (Evar _buf (tarray tschar 64)))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                   (Esizeof (tarray tschar 64) tulong) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Etempvar _n tulong) :: nil))
          (Sset _p (Etempvar _t'1 (tptr tvoid))))
        (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tschar)) tint)
          (Sreturn (Some (Eunop Oneg (Econst_int (Int.repr 1) tint) tint)))
          Sskip))
      Sskip)
    (Ssequence
      (Sassign
        (Ederef
          (Ebinop Oadd (Etempvar _p (tptr tschar))
            (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
        (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Sifthenelse (Ebinop One (Etempvar _p (tptr tschar))
                       (Evar _buf (tarray tschar 64)) tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _p (tptr tschar)) :: nil))
          Sskip)
        (Sreturn (Some (Ederef
                         (Ebinop Oadd (Etempvar _p (tptr tschar))
                           (Econst_int (Int.repr 0) tint) (tptr tschar))
                         tschar)))))))
|}.

Definition f_moved_on := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_buf, (tarray tschar 64)) :: nil);
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _p (Evar _buf (tarray tschar 64)))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                   (Esizeof (tarray tschar 64) tulong) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Etempvar _n tulong) :: nil))
          (Sset _p (Etempvar _t'1 (tptr tvoid))))
        (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tschar)) tint)
          (Sreturn (Some (Eunop Oneg (Econst_int (Int.repr 1) tint) tint)))
          Sskip))
      Sskip)
    (Ssequence
      (Sassign
        (Ederef
          (Ebinop Oadd (Etempvar _p (tptr tschar))
            (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
        (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Sset _p (Evar _buf (tarray tschar 64)))
        (Ssequence
          (Sifthenelse (Ebinop One (Etempvar _p (tptr tschar))
                         (Evar _buf (tarray tschar 64)) tint)
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _p (tptr tschar)) :: nil))
            Sskip)
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_main := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_t'15, tint) :: (_t'14, tint) :: (_t'13, tint) ::
               (_t'12, tint) :: (_t'11, tint) :: (_t'10, tint) ::
               (_t'9, tint) :: (_t'8, tint) :: (_t'7, tint) ::
               (_t'6, tint) :: (_t'5, tint) :: (_t'4, tint) ::
               (_t'3, tint) :: (_t'2, tint) :: (_t'1, tint) :: nil);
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
                        (Ssequence
                          (Ssequence
                            (Ssequence
                              (Ssequence
                                (Scall (Some _t'1)
                                  (Evar _plain (Tfunction (tulong :: nil)
                                                 tint cc_default))
                                  ((Econst_int (Int.repr 3) tint) :: nil))
                                (Scall (Some _t'2)
                                  (Evar _plain (Tfunction (tulong :: nil)
                                                 tint cc_default))
                                  ((Econst_int (Int.repr 100) tint) :: nil)))
                              (Scall (Some _t'3)
                                (Evar _conditional (Tfunction (tulong :: nil)
                                                     tint cc_default))
                                ((Econst_int (Int.repr 3) tint) :: nil)))
                            (Scall (Some _t'4)
                              (Evar _conditional (Tfunction (tulong :: nil)
                                                   tint cc_default))
                              ((Econst_int (Int.repr 100) tint) :: nil)))
                          (Scall (Some _t'5)
                            (Evar _two_ways_out (Tfunction (tulong :: nil)
                                                  tint cc_default))
                            ((Econst_int (Int.repr 3) tint) :: nil)))
                        (Scall (Some _t'6)
                          (Evar _two_ways_out (Tfunction (tulong :: nil) tint
                                                cc_default))
                          ((Econst_int (Int.repr 256) tint) :: nil)))
                      (Scall (Some _t'7)
                        (Evar _two_buffers (Tfunction
                                             (tulong :: tulong :: nil) tint
                                             cc_default))
                        ((Econst_int (Int.repr 3) tint) ::
                         (Econst_int (Int.repr 100) tint) :: nil)))
                    (Scall (Some _t'8)
                      (Evar _two_buffers (Tfunction (tulong :: tulong :: nil)
                                           tint cc_default))
                      ((Econst_int (Int.repr 100) tint) ::
                       (Econst_int (Int.repr 3) tint) :: nil)))
                  (Scall (Some _t'9)
                    (Evar _growing (Tfunction (tint :: nil) tint cc_default))
                    ((Econst_int (Int.repr 20) tint) :: nil)))
                (Scall (Some _t'10)
                  (Evar _one_node (Tfunction (tint :: nil) tint cc_default))
                  ((Econst_int (Int.repr 0) tint) :: nil)))
              (Scall (Some _t'11)
                (Evar _one_node (Tfunction (tint :: nil) tint cc_default))
                ((Econst_int (Int.repr 1) tint) :: nil)))
            (Scall (Some _t'12)
              (Evar _global_buffer (Tfunction (tulong :: nil) tint
                                     cc_default))
              ((Econst_int (Int.repr 3) tint) :: nil)))
          (Scall (Some _t'13)
            (Evar _global_buffer (Tfunction (tulong :: nil) tint cc_default))
            ((Econst_int (Int.repr 200) tint) :: nil)))
        (Scall (Some _t'14)
          (Evar _by_a_function (Tfunction (tulong :: nil) tint cc_default))
          ((Econst_int (Int.repr 3) tint) :: nil)))
      (Scall (Some _t'15)
        (Evar _by_a_function (Tfunction (tulong :: nil) tint cc_default))
        ((Econst_int (Int.repr 100) tint) :: nil)))
    (Sreturn (Some (Ebinop Olt
                     (Ebinop Oadd
                       (Ebinop Oadd
                         (Ebinop Oadd
                           (Ebinop Oadd
                             (Ebinop Oadd
                               (Ebinop Oadd
                                 (Ebinop Oadd
                                   (Ebinop Oadd
                                     (Ebinop Oadd
                                       (Ebinop Oadd
                                         (Ebinop Oadd
                                           (Ebinop Oadd
                                             (Ebinop Oadd
                                               (Ebinop Oadd
                                                 (Etempvar _t'1 tint)
                                                 (Etempvar _t'2 tint) tint)
                                               (Etempvar _t'3 tint) tint)
                                             (Etempvar _t'4 tint) tint)
                                           (Etempvar _t'5 tint) tint)
                                         (Etempvar _t'6 tint) tint)
                                       (Etempvar _t'7 tint) tint)
                                     (Etempvar _t'8 tint) tint)
                                   (Etempvar _t'9 tint) tint)
                                 (Etempvar _t'10 tint) tint)
                               (Etempvar _t'11 tint) tint)
                             (Etempvar _t'12 tint) tint)
                           (Etempvar _t'13 tint) tint) (Etempvar _t'14 tint)
                         tint) (Etempvar _t'15 tint) tint)
                     (Econst_int (Int.repr 0) tint) tint))))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition composites : list composite_definition :=
(Composite _node Struct
   (Member_plain _n tint ::
    Member_plain _next (tptr (Tstruct _node noattr)) :: nil)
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
 (_printf,
   Gfun(External (EF_external "printf"
                   (mksignature (AST.Xptr :: nil) AST.Xint
                     {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|}))
     ((tptr tschar) :: nil) tint
     {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|})) ::
 (_plain, Gfun(Internal f_plain)) ::
 (_conditional, Gfun(Internal f_conditional)) ::
 (_two_ways_out, Gfun(Internal f_two_ways_out)) ::
 (_two_buffers, Gfun(Internal f_two_buffers)) ::
 (_growing, Gfun(Internal f_growing)) ::
 (_one_node, Gfun(Internal f_one_node)) :: (_shared, Gvar v_shared) ::
 (_global_buffer, Gfun(Internal f_global_buffer)) ::
 (_release, Gfun(Internal f_release)) ::
 (_by_a_function, Gfun(Internal f_by_a_function)) ::
 (_wrong_way, Gfun(Internal f_wrong_way)) ::
 (_other_buffer, Gfun(Internal f_other_buffer)) ::
 (_one_way_out, Gfun(Internal f_one_way_out)) ::
 (_used_later, Gfun(Internal f_used_later)) ::
 (_moved_on, Gfun(Internal f_moved_on)) :: (_main, Gfun(Internal f_main)) ::
 nil).

Definition public_idents : list ident :=
(_main :: _moved_on :: _used_later :: _one_way_out :: _other_buffer ::
 _wrong_way :: _by_a_function :: _global_buffer :: _one_node :: _growing ::
 _two_buffers :: _two_ways_out :: _conditional :: _plain :: _printf ::
 _memset :: _memcpy :: _free :: _malloc :: ___builtin_debug ::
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


