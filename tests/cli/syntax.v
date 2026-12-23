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
  Definition source_file := "tests/cli/syntax.c".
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
Definition ___stringlit_1 : ident := $"__stringlit_1".
Definition ___stringlit_2 : ident := $"__stringlit_2".
Definition ___stringlit_3 : ident := $"__stringlit_3".
Definition __res : ident := $"_res".
Definition _a : ident := $"a".
Definition _a_b : ident := $"a$b".
Definition _again : ident := $"again".
Definition _al : ident := $"al".
Definition _aligned : ident := $"aligned".
Definition _ap : ident := $"ap".
Definition _b : ident := $"b".
Definition _big : ident := $"big".
Definition _bits : ident := $"bits".
Definition _by_value : ident := $"by_value".
Definition _bytes : ident := $"bytes".
Definition _c : ident := $"c".
Definition _control : ident := $"control".
Definition _d : ident := $"d".
Definition _external_function : ident := $"external_function".
Definition _external_variable : ident := $"external_variable".
Definition _f : ident := $"f".
Definition _first : ident := $"first".
Definition _flag : ident := $"flag".
Definition _floats : ident := $"floats".
Definition _fp : ident := $"fp".
Definition _huge : ident := $"huge".
Definition _i : ident := $"i".
Definition _l : ident := $"l".
Definition _main : ident := $"main".
Definition _medium : ident := $"medium".
Definition _middle : ident := $"middle".
Definition _n : ident := $"n".
Definition _name : ident := $"name".
Definition _next : ident := $"next".
Definition _node : ident := $"node".
Definition _number : ident := $"number".
Definition _nums : ident := $"nums".
Definition _old_style : ident := $"old_style".
Definition _p : ident := $"p".
Definition _r : ident := $"r".
Definition _second : ident := $"second".
Definition _small : ident := $"small".
Definition _table : ident := $"table".
Definition _tiny : ident := $"tiny".
Definition _u : ident := $"u".
Definition _uninitialized : ident := $"uninitialized".
Definition _variadic : ident := $"variadic".
Definition _wide : ident := $"wide".
Definition _x : ident := $"x".
Definition _y : ident := $"y".
Definition _yes : ident := $"yes".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.
Definition _t'4 : ident := 131%positive.

Definition v___stringlit_1 := {|
  gvar_info := (tarray tschar 16);
  gvar_init := (Init_int8 (Int.repr 115) :: Init_int8 (Int.repr 97) ::
                Init_int8 (Int.repr 121) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 34) :: Init_int8 (Int.repr 104) ::
                Init_int8 (Int.repr 105) :: Init_int8 (Int.repr 34) ::
                Init_int8 (Int.repr 10) :: Init_int8 (Int.repr 92) ::
                Init_int8 (Int.repr 32) :: Init_int8 (Int.repr 40) ::
                Init_int8 (Int.repr 42) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 40) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_3 := {|
  gvar_info := (tarray tschar 3);
  gvar_init := (Init_int8 (Int.repr 37) :: Init_int8 (Int.repr 100) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_2 := {|
  gvar_info := (tarray tschar 1);
  gvar_init := (Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v_external_variable := {|
  gvar_info := tint;
  gvar_init := nil;
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition v_table := {|
  gvar_info := (tarray tint 4);
  gvar_init := (Init_int32 (Int.repr 1) :: Init_int32 (Int.repr (-2)) ::
                Init_int32 (Int.repr 2147483647) ::
                Init_int32 (Int.repr (-2147483648)) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v_small := {|
  gvar_info := tschar;
  gvar_init := (Init_int8 (Int.repr (-5)) :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition v_medium := {|
  gvar_info := tshort;
  gvar_init := (Init_int16 (Int.repr (-300)) :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition v_big := {|
  gvar_info := tlong;
  gvar_init := (Init_int64 (Int64.repr (-9223372036854775808)) :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition v_huge := {|
  gvar_info := tulong;
  gvar_init := (Init_int64 (Int64.repr (-1)) :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition v_f := {|
  gvar_info := tfloat;
  gvar_init := (Init_float32 (Float32.of_bits (Int.repr (-1077936128))) ::
                nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition v_d := {|
  gvar_info := tdouble;
  gvar_init := (Init_float64 (Float.of_bits (Int64.repr 4962933279127225623)) ::
                nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition v_tiny := {|
  gvar_info := tdouble;
  gvar_init := (Init_float64 (Float.of_bits (Int64.repr (-9223372036854775808))) ::
                nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition v_flag := {|
  gvar_info := (tvolatile tint);
  gvar_init := (Init_space 4 :: nil);
  gvar_readonly := false;
  gvar_volatile := true
|}.

Definition v_wide := {|
  gvar_info := (talignas 5%N tint);
  gvar_init := (Init_space 4 :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition v_second := {|
  gvar_info := (Tstruct _node noattr);
  gvar_init := (Init_int64 (Int64.repr 0) :: Init_int32 (Int.repr 3) ::
                Init_space 4 :: Init_addrof ___stringlit_1 (Ptrofs.repr 0) ::
                Init_int64 (Int64.repr 0) :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition v_first := {|
  gvar_info := (Tstruct _node noattr);
  gvar_init := (Init_addrof _second (Ptrofs.repr 0) ::
                Init_float64 (Float.of_bits (Int64.repr 4591870180066957722)) ::
                Init_addrof ___stringlit_2 (Ptrofs.repr 0) ::
                Init_addrof _external_function (Ptrofs.repr 0) :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition v_middle := {|
  gvar_info := (tptr tint);
  gvar_init := (Init_addrof _table (Ptrofs.repr 8) :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition v_uninitialized := {|
  gvar_info := (tarray tint 100);
  gvar_init := (Init_space 400 :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition v_a_b := {|
  gvar_info := tint;
  gvar_init := (Init_space 4 :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition f_variadic := {|
  fn_return := tint;
  fn_callconv := {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|};
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_ap, (tarray tulong 3)) :: nil);
  fn_temps := ((_r, tint) :: (_x, tdouble) :: (_t'2, tdouble) ::
               (_t'1, tuint) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar ___builtin_va_start (Tfunction ((tptr tvoid) :: nil) tvoid
                                cc_default))
    ((Evar _ap (tarray tulong 3)) :: nil))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar ___compcert_va_int32 (Tfunction ((tptr tvoid) :: nil) tuint
                                     cc_default))
        ((Evar _ap (tarray tulong 3)) :: nil))
      (Sset _r (Ecast (Etempvar _t'1 tuint) tint)))
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar ___compcert_va_float64 (Tfunction ((tptr tvoid) :: nil)
                                         tdouble cc_default))
          ((Evar _ap (tarray tulong 3)) :: nil))
        (Sset _x (Ecast (Etempvar _t'2 tdouble) tdouble)))
      (Sreturn (Some (Ebinop Oadd (Etempvar _r tint)
                       (Ecast (Etempvar _x tdouble) tint) tint))))))
|}.

Definition f_by_value := {|
  fn_return := tvoid;
  fn_callconv := {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|};
  fn_params := ((__res, (tptr (Tstruct _bits noattr))) ::
                (_b, (Tstruct _bits noattr)) :: nil);
  fn_vars := ((_b, (Tstruct _bits noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Evar _b (Tstruct _bits noattr))
    (Etempvar _b (Tstruct _bits noattr)))
  (Ssequence
    (Sassign (Efield (Evar _b (Tstruct _bits noattr)) _a tint)
      (Econst_int (Int.repr 5) tint))
    (Ssequence
      (Sassign (Efield (Evar _b (Tstruct _bits noattr)) _b tint)
        (Eunop Oneg (Econst_int (Int.repr 3) tint) tint))
      (Ssequence
        (Sassign (Efield (Evar _b (Tstruct _bits noattr)) _c tbool)
          (Eunop Onotbool (Efield (Evar _b (Tstruct _bits noattr)) _c tbool)
            tint))
        (Ssequence
          (Sassign (Efield (Evar _b (Tstruct _bits noattr)) _d tint)
            (Eunop Onotint (Efield (Evar _b (Tstruct _bits noattr)) _d tint)
              tint))
          (Ssequence
            (Sassign
              (Ederef (Etempvar __res (tptr (Tstruct _bits noattr)))
                (Tstruct _bits noattr)) (Evar _b (Tstruct _bits noattr)))
            (Sreturn None)))))))
|}.

Definition f_control := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_x, tint) :: (_u, tuint) :: (_l, tlong) :: nil);
  fn_vars := nil;
  fn_temps := ((_r, tint) :: (_i, tint) :: (_t'2, tint) :: (_t'1, tint) ::
               nil);
  fn_body :=
(Ssequence
  (Sset _r (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sswitch (Etempvar _x tint)
      (LScons (Some 0)
        (Ssequence (Sset _r (Econst_int (Int.repr 1) tint)) Sbreak)
        (LScons (Some 4294967289)
          (Sset _r (Econst_int (Int.repr 2) tint))
          (LScons (Some 100)
            (Ssequence (Sset _r (Econst_int (Int.repr 3) tint)) Sbreak)
            (LScons None (Sset _r (Econst_int (Int.repr 4) tint)) LSnil)))))
    (Ssequence
      (Sswitch (Etempvar _l tlong)
        (LScons (Some 18446744068709551616)
          (Sset _r
            (Ebinop Oadd (Etempvar _r tint) (Econst_int (Int.repr 1) tint)
              tint))
          LSnil))
      (Ssequence
        (Slabel _again
          (Swhile
            (Ebinop Olt (Etempvar _r tint) (Econst_int (Int.repr 10) tint)
              tint)
            (Ssequence
              (Sset _r
                (Ebinop Oadd (Etempvar _r tint)
                  (Econst_int (Int.repr 2) tint) tint))
              (Ssequence
                (Sifthenelse (Ebinop Oeq (Etempvar _r tint)
                               (Econst_int (Int.repr 7) tint) tint)
                  Scontinue
                  Sskip)
                (Sifthenelse (Ebinop Oeq
                               (Ebinop Omod (Etempvar _r tint)
                                 (Econst_int (Int.repr 5) tint) tint)
                               (Econst_int (Int.repr 0) tint) tint)
                  Sbreak
                  Sskip)))))
        (Ssequence
          (Sloop
            (Sset _r
              (Ebinop Osub (Etempvar _r tint) (Econst_int (Int.repr 1) tint)
                tint))
            (Ssequence
              (Ssequence
                (Sifthenelse (Ebinop Ogt (Etempvar _r tint)
                               (Econst_int (Int.repr 3) tint) tint)
                  (Sset _t'1
                    (Ecast
                      (Ebinop One (Etempvar _x tint)
                        (Econst_int (Int.repr 4) tint) tint) tbool))
                  (Sset _t'1 (Econst_int (Int.repr 0) tint)))
                (Sifthenelse (Etempvar _t'1 tint)
                  (Sset _t'2 (Econst_int (Int.repr 1) tint))
                  (Sset _t'2
                    (Ecast
                      (Ebinop Oge (Etempvar _u tuint)
                        (Econst_int (Int.repr 3) tuint) tint) tbool))))
              (Sifthenelse (Etempvar _t'2 tint) Sskip Sbreak)))
          (Ssequence
            (Ssequence
              (Sset _i (Econst_int (Int.repr 0) tint))
              (Sloop
                (Ssequence
                  (Sifthenelse (Ebinop Ole (Etempvar _i tint)
                                 (Econst_int (Int.repr 3) tint) tint)
                    Sskip
                    Sbreak)
                  (Sloop
                    (Ssequence
                      Sskip
                      (Ssequence
                        (Sset _r
                          (Ebinop Oxor (Etempvar _r tint) (Etempvar _i tint)
                            tint))
                        (Ssequence
                          (Sset _r
                            (Ebinop Oor (Etempvar _r tint)
                              (Econst_int (Int.repr 1) tint) tint))
                          (Ssequence
                            (Sset _r
                              (Ebinop Oand (Etempvar _r tint)
                                (Econst_int (Int.repr 255) tint) tint))
                            Sbreak))))
                    Sskip))
                (Sset _i
                  (Ebinop Oadd (Etempvar _i tint)
                    (Econst_int (Int.repr 1) tint) tint))))
            (Ssequence
              (Sifthenelse (Ebinop Olt (Etempvar _r tint)
                             (Econst_int (Int.repr 0) tint) tint)
                (Sgoto _again)
                Sskip)
              (Sreturn (Some (Ebinop Oshr
                               (Ebinop Oshl (Etempvar _r tint)
                                 (Econst_int (Int.repr 2) tint) tint)
                               (Econst_int (Int.repr 1) tint) tint))))))))))
|}.

Definition f_floats := {|
  fn_return := tdouble;
  fn_callconv := cc_default;
  fn_params := ((_a, tfloat) :: (_b, tdouble) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'3, tdouble) :: (_t'2, (tvolatile tint)) ::
               (_t'1, (tvolatile tint)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Sbuiltin (Some _t'1) (EF_vload Mint32) ((tptr (tvolatile tint)) :: nil)
      ((Eaddrof (Evar _flag (tvolatile tint)) (tptr (tvolatile tint))) ::
       nil))
    (Sbuiltin None (EF_vstore Mint32)
      ((tptr (tvolatile tint)) :: (tvolatile tint) :: nil)
      ((Eaddrof (Evar _flag (tvolatile tint)) (tptr (tvolatile tint))) ::
       (Ebinop Oadd (Etempvar _t'1 (tvolatile tint))
         (Econst_int (Int.repr 1) tint) tint) :: nil)))
  (Ssequence
    (Ssequence
      (Sbuiltin (Some _t'2) (EF_vload Mint32)
        ((tptr (tvolatile tint)) :: nil)
        ((Eaddrof (Evar _flag (tvolatile tint)) (tptr (tvolatile tint))) ::
         nil))
      (Sbuiltin None (EF_annot 1%positive "a point %1" (AST.Tint :: nil))
        (tint :: nil) ((Etempvar _t'2 (tvolatile tint)) :: nil)))
    (Ssequence
      (Sbuiltin None
        (EF_inline_asm "nop" (mksignature nil AST.Xvoid cc_default)
          ("MEMORY" :: nil)) nil nil)
      (Ssequence
        (Scall None (Evar ___builtin_membar (Tfunction nil tvoid cc_default))
          nil)
        (Ssequence
          (Scall (Some _t'3)
            (Evar ___builtin_sqrt (Tfunction (tdouble :: nil) tdouble
                                    cc_default))
            ((Etempvar _b tdouble) :: nil))
          (Sreturn (Some (Ebinop Oadd
                           (Ebinop Oadd
                             (Ebinop Osub
                               (Ebinop Odiv
                                 (Ebinop Omul
                                   (Eunop Oabsfloat
                                     (Eunop Oneg (Etempvar _a tfloat) tfloat)
                                     tdouble) (Etempvar _b tdouble) tdouble)
                                 (Econst_float (Float.of_bits (Int64.repr 4613937818241073152)) tdouble)
                                 tdouble)
                               (Econst_float (Float.of_bits (Int64.repr 118622047889322841)) tdouble)
                               tdouble)
                             (Econst_single (Float32.of_bits (Int.repr 1075838976)) tfloat)
                             tdouble) (Etempvar _t'3 tdouble) tdouble))))))))
|}.

Definition f_main := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_b, (Tstruct _bits noattr)) ::
              (_al, (Tstruct _aligned noattr)) ::
              (_n, (Tstruct _node noattr)) ::
              (_nums, (tarray (Tunion _number noattr) 3)) ::
              (__res, (Tstruct _bits noattr)) :: nil);
  fn_temps := ((_p, (tptr (Tstruct _node noattr))) ::
               (_fp,
                (tptr (Tfunction (tint :: tuint :: tlong :: nil) tint
                        cc_default))) :: (_c, tuchar) :: (_yes, tbool) ::
               (_t'4, tdouble) :: (_t'3, tint) :: (_t'2, tint) ::
               (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Sassign (Efield (Evar _b (Tstruct _bits noattr)) _a tint)
      (Econst_int (Int.repr 1) tint))
    (Ssequence
      (Sassign (Efield (Evar _b (Tstruct _bits noattr)) _b tint)
        (Econst_int (Int.repr 2) tint))
      (Ssequence
        (Sassign (Efield (Evar _b (Tstruct _bits noattr)) _c tbool)
          (Econst_int (Int.repr 1) tint))
        (Ssequence
          (Sassign (Efield (Evar _b (Tstruct _bits noattr)) _d tint)
            (Econst_int (Int.repr 7) tint))
          (Ssequence
            (Sassign
              (Efield (Evar _al (Tstruct _aligned noattr)) _x
                (talignas 4%N tint)) (Econst_int (Int.repr 1) tint))
            (Ssequence
              (Sbuiltin None (EF_vstore Mint32)
                ((tptr (tvolatile tint)) :: (tvolatile tint) :: nil)
                ((Eaddrof
                   (Efield (Evar _al (Tstruct _aligned noattr)) _y
                     (tvolatile tint)) (tptr (tvolatile tint))) ::
                 (Econst_int (Int.repr 2) tint) :: nil))
              (Ssequence
                (Sassign (Evar _n (Tstruct _node noattr))
                  (Evar _first (Tstruct _node noattr)))
                (Ssequence
                  (Sset _p
                    (Eaddrof (Evar _n (Tstruct _node noattr))
                      (tptr (Tstruct _node noattr))))
                  (Ssequence
                    (Sset _fp
                      (Evar _control (Tfunction
                                       (tint :: tuint :: tlong :: nil) tint
                                       cc_default)))
                    (Ssequence
                      (Sset _c
                        (Ecast
                          (Ecast (Econst_int (Int.repr 300) tint) tuchar)
                          tuchar))
                      (Ssequence
                        (Sset _yes
                          (Ecast
                            (Ebinop One
                              (Etempvar _p (tptr (Tstruct _node noattr)))
                              (Ecast (Econst_int (Int.repr 0) tint)
                                (tptr tvoid)) tint) tbool))
                        (Ssequence
                          (Ssequence
                            (Scall None
                              (Evar _by_value (Tfunction
                                                ((tptr (Tstruct _bits noattr)) ::
                                                 (Tstruct _bits noattr) ::
                                                 nil) tvoid
                                                {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
                              ((Eaddrof (Evar __res (Tstruct _bits noattr))
                                 (tptr (Tstruct _bits noattr))) ::
                               (Evar _b (Tstruct _bits noattr)) :: nil))
                            (Sassign (Evar _b (Tstruct _bits noattr))
                              (Evar __res (Tstruct _bits noattr))))
                          (Ssequence
                            (Sassign
                              (Efield
                                (Ederef
                                  (Ebinop Oadd
                                    (Evar _nums (tarray (Tunion _number noattr) 3))
                                    (Econst_int (Int.repr 1) tint)
                                    (tptr (Tunion _number noattr)))
                                  (Tunion _number noattr)) _i tint)
                              (Eunop Oneg (Econst_int (Int.repr 1) tint)
                                tint))
                            (Ssequence
                              (Sassign
                                (Efield
                                  (Ederef
                                    (Efield (Evar _n (Tstruct _node noattr))
                                      _next (tptr (Tstruct _node noattr)))
                                    (Tstruct _node noattr)) _n
                                  (Tunion _number noattr))
                                (Ederef
                                  (Ebinop Oadd
                                    (Evar _nums (tarray (Tunion _number noattr) 3))
                                    (Econst_int (Int.repr 1) tint)
                                    (tptr (Tunion _number noattr)))
                                  (Tunion _number noattr)))
                              (Ssequence
                                (Sbuiltin None (EF_vstore Mint32)
                                  ((tptr (tvolatile tint)) ::
                                   (tvolatile tint) :: nil)
                                  ((Eaddrof
                                     (Efield
                                       (Evar _al (Tstruct _aligned noattr))
                                       _y (tvolatile tint))
                                     (tptr (tvolatile tint))) ::
                                   (Ebinop Oadd
                                     (Esizeof (Tstruct _node noattr) tulong)
                                     (Ealignof tdouble tulong) tulong) ::
                                   nil))
                                (Ssequence
                                  (Sassign
                                    (Efield
                                      (Efield
                                        (Evar _n (Tstruct _node noattr)) _n
                                        (Tunion _number noattr)) _i tint)
                                    (Ebinop Oadd
                                      (Efield
                                        (Efield
                                          (Ederef
                                            (Etempvar _p (tptr (Tstruct _node noattr)))
                                            (Tstruct _node noattr)) _n
                                          (Tunion _number noattr)) _i tint)
                                      (Ederef
                                        (Ebinop Oadd
                                          (Efield
                                            (Ederef
                                              (Efield
                                                (Ederef
                                                  (Etempvar _p (tptr (Tstruct _node noattr)))
                                                  (Tstruct _node noattr))
                                                _next
                                                (tptr (Tstruct _node noattr)))
                                              (Tstruct _node noattr)) _name
                                            (tptr tschar))
                                          (Econst_int (Int.repr 0) tint)
                                          (tptr tschar)) tschar) tint))
                                  (Ssequence
                                    (Ssequence
                                      (Scall (Some _t'1)
                                        (Evar _old_style (Tfunction nil tint
                                                           {|cc_vararg:=None; cc_unproto:=true; cc_structret:=false|}))
                                        ((Econst_int (Int.repr 1) tint) ::
                                         (Econst_float (Float.of_bits (Int64.repr 4611686018427387904)) tdouble) ::
                                         nil))
                                      (Sassign (Evar _a_b tint)
                                        (Ebinop Oadd
                                          (Evar _external_variable tint)
                                          (Etempvar _t'1 tint) tint)))
                                    (Ssequence
                                      (Ssequence
                                        (Scall (Some _t'2)
                                          (Etempvar _fp (tptr (Tfunction
                                                                (tint ::
                                                                 tuint ::
                                                                 tlong ::
                                                                 nil) tint
                                                                cc_default)))
                                          ((Econst_int (Int.repr 1) tint) ::
                                           (Econst_int (Int.repr 2) tuint) ::
                                           (Econst_long (Int64.repr 3) tlong) ::
                                           nil))
                                        (Scall None
                                          (Evar _external_function (Tfunction
                                                                    ((tptr tschar) ::
                                                                    nil) tint
                                                                    {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|}))
                                          ((Evar ___stringlit_3 (tarray tschar 3)) ::
                                           (Etempvar _t'2 tint) ::
                                           (Ecast (Etempvar _c tuchar)
                                             tshort) :: nil)))
                                      (Ssequence
                                        (Ssequence
                                          (Scall (Some _t'3)
                                            (Evar _variadic (Tfunction
                                                              (tint :: nil)
                                                              tint
                                                              {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|}))
                                            ((Econst_int (Int.repr 2) tint) ::
                                             (Econst_int (Int.repr 1) tint) ::
                                             (Econst_float (Float.of_bits (Int64.repr 4611686018427387904)) tdouble) ::
                                             nil))
                                          (Scall (Some _t'4)
                                            (Evar _floats (Tfunction
                                                            (tfloat ::
                                                             tdouble :: nil)
                                                            tdouble
                                                            cc_default))
                                            ((Econst_single (Float32.of_bits (Int.repr 1065353216)) tfloat) ::
                                             (Econst_float (Float.of_bits (Int64.repr 4611686018427387904)) tdouble) ::
                                             nil)))
                                        (Sreturn (Some (Ebinop Oadd
                                                         (Ebinop Oadd
                                                           (Ebinop Oadd
                                                             (Etempvar _t'3 tint)
                                                             (Ecast
                                                               (Etempvar _t'4 tdouble)
                                                               tint) tint)
                                                           (Etempvar _yes tbool)
                                                           tint)
                                                         (Ecast
                                                           (Eunop Oneg
                                                             (Econst_long (Int64.repr 5000000000) tlong)
                                                             tlong) tint)
                                                         tint))))))))))))))))))))))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition composites : list composite_definition :=
(Composite _bits Struct
   (Member_bitfield _a I32 Unsigned noattr 3 false ::
    Member_bitfield _b I32 Signed noattr 5 false ::
    Member_bitfield empty_ident I32 Unsigned noattr 2 true ::
    Member_bitfield _c IBool Unsigned noattr 1 false ::
    Member_plain _d tint :: nil)
   noattr ::
 Composite _number Union
   (Member_plain _i tint :: Member_plain _d tdouble ::
    Member_plain _bytes (tarray tschar 8) :: nil)
   noattr ::
 Composite _node Struct
   (Member_plain _next (tptr (Tstruct _node noattr)) ::
    Member_plain _n (Tunion _number noattr) ::
    Member_plain _name (tptr tschar) ::
    Member_plain _f
      (tptr (Tfunction (tint :: nil) tint
              {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|})) ::
    nil)
   noattr ::
 Composite _aligned Struct
   (Member_plain _x (talignas 4%N tint) ::
    Member_plain _y (tvolatile tint) :: nil)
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
 (___stringlit_3, Gvar v___stringlit_3) ::
 (___stringlit_2, Gvar v___stringlit_2) ::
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
 (_external_variable, Gvar v_external_variable) ::
 (_external_function,
   Gfun(External (EF_external "external_function"
                   (mksignature (AST.Xptr :: nil) AST.Xint
                     {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|}))
     ((tptr tschar) :: nil) tint
     {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|})) ::
 (_old_style,
   Gfun(External (EF_external "old_style"
                   (mksignature nil AST.Xint
                     {|cc_vararg:=None; cc_unproto:=true; cc_structret:=false|}))
     nil tint {|cc_vararg:=None; cc_unproto:=true; cc_structret:=false|})) ::
 (_table, Gvar v_table) :: (_small, Gvar v_small) ::
 (_medium, Gvar v_medium) :: (_big, Gvar v_big) :: (_huge, Gvar v_huge) ::
 (_f, Gvar v_f) :: (_d, Gvar v_d) :: (_tiny, Gvar v_tiny) ::
 (_flag, Gvar v_flag) :: (_wide, Gvar v_wide) :: (_second, Gvar v_second) ::
 (_first, Gvar v_first) :: (_middle, Gvar v_middle) ::
 (_uninitialized, Gvar v_uninitialized) :: (_a_b, Gvar v_a_b) ::
 (_variadic, Gfun(Internal f_variadic)) ::
 (_by_value, Gfun(Internal f_by_value)) ::
 (_control, Gfun(Internal f_control)) ::
 (_floats, Gfun(Internal f_floats)) :: (_main, Gfun(Internal f_main)) :: nil).

Definition public_idents : list ident :=
(_main :: _a_b :: _uninitialized :: _middle :: _first :: _second :: _wide ::
 _flag :: _tiny :: _d :: _f :: _huge :: _big :: _medium :: _small ::
 _old_style :: _external_function :: _external_variable ::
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


