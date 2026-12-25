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
  Definition source_file := "texts.c".
  Definition normalized := false.
End Info.

Definition __100 : ident := $"_100".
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
Definition ___stringlit_4 : ident := $"__stringlit_4".
Definition ___stringlit_5 : ident := $"__stringlit_5".
Definition ___stringlit_6 : ident := $"__stringlit_6".
Definition ___stringlit_7 : ident := $"__stringlit_7".
Definition __res : ident := $"_res".
Definition _at : ident := $"at".
Definition _calls : ident := $"calls".
Definition _changing : ident := $"changing".
Definition _constant : ident := $"constant".
Definition _count : ident := $"count".
Definition _free : ident := $"free".
Definition _from_caller : ident := $"from_caller".
Definition _from_pool : ident := $"from_pool".
Definition _here : ident := $"here".
Definition _i : ident := $"i".
Definition _join : ident := $"join".
Definition _k : ident := $"k".
Definition _leak_beyond : ident := $"leak_beyond".
Definition _leak_caller : ident := $"leak_caller".
Definition _leak_changing : ident := $"leak_changing".
Definition _leak_copied : ident := $"leak_copied".
Definition _leak_counted : ident := $"leak_counted".
Definition _leak_join : ident := $"leak_join".
Definition _leak_pool : ident := $"leak_pool".
Definition _leak_rest : ident := $"leak_rest".
Definition _leak_where : ident := $"leak_where".
Definition _leak_word : ident := $"leak_word".
Definition _length : ident := $"length".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _n : ident := $"n".
Definition _o : ident := $"o".
Definition _ok_constant : ident := $"ok_constant".
Definition _ok_copied : ident := $"ok_copied".
Definition _ok_counted : ident := $"ok_counted".
Definition _ok_empty : ident := $"ok_empty".
Definition _ok_join : ident := $"ok_join".
Definition _ok_rest : ident := $"ok_rest".
Definition _ok_word : ident := $"ok_word".
Definition _p : ident := $"p".
Definition _parts : ident := $"parts".
Definition _places : ident := $"places".
Definition _pool : ident := $"pool".
Definition _puts : ident := $"puts".
Definition _rest : ident := $"rest".
Definition _s : ident := $"s".
Definition _some : ident := $"some".
Definition _start : ident := $"start".
Definition _text : ident := $"text".
Definition _where : ident := $"where".
Definition _word : ident := $"word".
Definition _wrong_puts : ident := $"wrong_puts".
Definition _wrong_word : ident := $"wrong_word".
Definition _t'1 : ident := 128%positive.
Definition _t'10 : ident := 137%positive.
Definition _t'11 : ident := 138%positive.
Definition _t'12 : ident := 139%positive.
Definition _t'13 : ident := 140%positive.
Definition _t'14 : ident := 141%positive.
Definition _t'15 : ident := 142%positive.
Definition _t'16 : ident := 143%positive.
Definition _t'17 : ident := 144%positive.
Definition _t'18 : ident := 145%positive.
Definition _t'19 : ident := 146%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.
Definition _t'4 : ident := 131%positive.
Definition _t'5 : ident := 132%positive.
Definition _t'6 : ident := 133%positive.
Definition _t'7 : ident := 134%positive.
Definition _t'8 : ident := 135%positive.
Definition _t'9 : ident := 136%positive.

Definition v___stringlit_7 := {|
  gvar_info := (tarray tschar 6);
  gvar_init := (Init_int8 (Int.repr 108) :: Init_int8 (Int.repr 105) ::
                Init_int8 (Int.repr 118) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 115) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_1 := {|
  gvar_info := (tarray tschar 2);
  gvar_init := (Init_int8 (Int.repr 57) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_5 := {|
  gvar_info := (tarray tschar 2);
  gvar_init := (Init_int8 (Int.repr 98) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_6 := {|
  gvar_info := (tarray tschar 8);
  gvar_init := (Init_int8 (Int.repr 57) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 108) :: Init_int8 (Int.repr 105) ::
                Init_int8 (Int.repr 118) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 115) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_4 := {|
  gvar_info := (tarray tschar 2);
  gvar_init := (Init_int8 (Int.repr 97) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_2 := {|
  gvar_info := (tarray tschar 6);
  gvar_init := (Init_int8 (Int.repr 104) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 108) :: Init_int8 (Int.repr 108) ::
                Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_3 := {|
  gvar_info := (tarray tschar 1);
  gvar_init := (Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition f_length := {|
  fn_return := tulong;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := ((_n, tulong) :: nil);
  fn_body :=
(Ssequence
  (Sset _n (Ecast (Econst_int (Int.repr 0) tint) tulong))
  (Ssequence
    (Swhile
      (Ebinop One
        (Ederef
          (Ebinop Oadd (Etempvar _s (tptr tschar)) (Etempvar _n tulong)
            (tptr tschar)) tschar) (Econst_int (Int.repr 0) tint) tint)
      (Sset _n
        (Ebinop Oadd (Etempvar _n tulong) (Econst_int (Int.repr 1) tint)
          tulong)))
    (Sreturn (Some (Etempvar _n tulong)))))
|}.

Definition f_rest := {|
  fn_return := tvoid;
  fn_callconv := {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|};
  fn_params := ((__res, (tptr (Tstruct __100 noattr))) ::
                (_s, (tptr tschar)) :: (_start, tulong) :: nil);
  fn_vars := ((_o, (Tstruct __100 noattr)) :: nil);
  fn_temps := ((_i, tulong) :: (_n, tulong) :: (_t'2, (tptr tvoid)) ::
               (_t'1, tulong) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _length (Tfunction ((tptr tschar) :: nil) tulong cc_default))
      ((Etempvar _s (tptr tschar)) :: nil))
    (Sset _n (Etempvar _t'1 tulong)))
  (Ssequence
    (Sassign (Efield (Evar _o (Tstruct __100 noattr)) _some tbool)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sassign (Efield (Evar _o (Tstruct __100 noattr)) _text (tptr tschar))
        (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
      (Ssequence
        (Sifthenelse (Ebinop Oge (Etempvar _start tulong)
                       (Etempvar _n tulong) tint)
          (Ssequence
            (Sassign
              (Ederef (Etempvar __res (tptr (Tstruct __100 noattr)))
                (Tstruct __100 noattr)) (Evar _o (Tstruct __100 noattr)))
            (Sreturn None))
          Sskip)
        (Ssequence
          (Ssequence
            (Scall (Some _t'2)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default))
              ((Ebinop Oadd
                 (Ebinop Osub (Etempvar _n tulong) (Etempvar _start tulong)
                   tulong) (Econst_int (Int.repr 1) tint) tulong) :: nil))
            (Sassign
              (Efield (Evar _o (Tstruct __100 noattr)) _text (tptr tschar))
              (Etempvar _t'2 (tptr tvoid))))
          (Ssequence
            (Sifthenelse (Eunop Onotbool
                           (Efield (Evar _o (Tstruct __100 noattr)) _text
                             (tptr tschar)) tint)
              (Ssequence
                (Sassign
                  (Ederef (Etempvar __res (tptr (Tstruct __100 noattr)))
                    (Tstruct __100 noattr)) (Evar _o (Tstruct __100 noattr)))
                (Sreturn None))
              Sskip)
            (Ssequence
              (Ssequence
                (Sset _i (Etempvar _start tulong))
                (Sloop
                  (Ssequence
                    (Sifthenelse (Ebinop Ole (Etempvar _i tulong)
                                   (Etempvar _n tulong) tint)
                      Sskip
                      Sbreak)
                    (Sassign
                      (Ederef
                        (Ebinop Oadd
                          (Efield (Evar _o (Tstruct __100 noattr)) _text
                            (tptr tschar))
                          (Ebinop Osub (Etempvar _i tulong)
                            (Etempvar _start tulong) tulong) (tptr tschar))
                        tschar)
                      (Ederef
                        (Ebinop Oadd (Etempvar _s (tptr tschar))
                          (Etempvar _i tulong) (tptr tschar)) tschar)))
                  (Sset _i
                    (Ebinop Oadd (Etempvar _i tulong)
                      (Econst_int (Int.repr 1) tint) tulong))))
              (Ssequence
                (Sassign
                  (Efield (Evar _o (Tstruct __100 noattr)) _some tbool)
                  (Econst_int (Int.repr 1) tint))
                (Ssequence
                  (Sassign
                    (Ederef (Etempvar __res (tptr (Tstruct __100 noattr)))
                      (Tstruct __100 noattr))
                    (Evar _o (Tstruct __100 noattr)))
                  (Sreturn None))))))))))
|}.

Definition f_join := {|
  fn_return := tvoid;
  fn_callconv := {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|};
  fn_params := ((__res, (tptr (Tstruct __100 noattr))) ::
                (_parts, (tptr (tptr tschar))) :: (_count, tint) :: nil);
  fn_vars := ((_o, (Tstruct __100 noattr)) :: nil);
  fn_temps := ((_i, tint) :: (_n, tulong) :: (_at, tulong) :: (_k, tulong) ::
               (_t'3, tulong) :: (_t'2, (tptr tvoid)) :: (_t'1, tulong) ::
               nil);
  fn_body :=
(Ssequence
  (Sset _n (Ecast (Econst_int (Int.repr 1) tint) tulong))
  (Ssequence
    (Sset _at (Ecast (Econst_int (Int.repr 0) tint) tulong))
    (Ssequence
      (Sassign (Efield (Evar _o (Tstruct __100 noattr)) _some tbool)
        (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Sassign
          (Efield (Evar _o (Tstruct __100 noattr)) _text (tptr tschar))
          (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
        (Ssequence
          (Ssequence
            (Sset _i (Econst_int (Int.repr 0) tint))
            (Sloop
              (Ssequence
                (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                               (Etempvar _count tint) tint)
                  Sskip
                  Sbreak)
                (Ssequence
                  (Sifthenelse (Eunop Onotbool
                                 (Ederef
                                   (Ebinop Oadd
                                     (Etempvar _parts (tptr (tptr tschar)))
                                     (Etempvar _i tint) (tptr (tptr tschar)))
                                   (tptr tschar)) tint)
                    (Ssequence
                      (Sassign
                        (Ederef
                          (Etempvar __res (tptr (Tstruct __100 noattr)))
                          (Tstruct __100 noattr))
                        (Evar _o (Tstruct __100 noattr)))
                      (Sreturn None))
                    Sskip)
                  (Ssequence
                    (Scall (Some _t'1)
                      (Evar _length (Tfunction ((tptr tschar) :: nil) tulong
                                      cc_default))
                      ((Ederef
                         (Ebinop Oadd (Etempvar _parts (tptr (tptr tschar)))
                           (Etempvar _i tint) (tptr (tptr tschar)))
                         (tptr tschar)) :: nil))
                    (Sset _n
                      (Ebinop Oadd (Etempvar _n tulong)
                        (Etempvar _t'1 tulong) tulong)))))
              (Sset _i
                (Ebinop Oadd (Etempvar _i tint)
                  (Econst_int (Int.repr 1) tint) tint))))
          (Ssequence
            (Ssequence
              (Scall (Some _t'2)
                (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                                cc_default)) ((Etempvar _n tulong) :: nil))
              (Sassign
                (Efield (Evar _o (Tstruct __100 noattr)) _text (tptr tschar))
                (Etempvar _t'2 (tptr tvoid))))
            (Ssequence
              (Sifthenelse (Eunop Onotbool
                             (Efield (Evar _o (Tstruct __100 noattr)) _text
                               (tptr tschar)) tint)
                (Ssequence
                  (Sassign
                    (Ederef (Etempvar __res (tptr (Tstruct __100 noattr)))
                      (Tstruct __100 noattr))
                    (Evar _o (Tstruct __100 noattr)))
                  (Sreturn None))
                Sskip)
              (Ssequence
                (Ssequence
                  (Sset _i (Econst_int (Int.repr 0) tint))
                  (Sloop
                    (Ssequence
                      (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                                     (Etempvar _count tint) tint)
                        Sskip
                        Sbreak)
                      (Ssequence
                        (Sset _k
                          (Ecast (Econst_int (Int.repr 0) tint) tulong))
                        (Sloop
                          (Ssequence
                            (Sifthenelse (Ederef
                                           (Ebinop Oadd
                                             (Ederef
                                               (Ebinop Oadd
                                                 (Etempvar _parts (tptr (tptr tschar)))
                                                 (Etempvar _i tint)
                                                 (tptr (tptr tschar)))
                                               (tptr tschar))
                                             (Etempvar _k tulong)
                                             (tptr tschar)) tschar)
                              Sskip
                              Sbreak)
                            (Ssequence
                              (Ssequence
                                (Sset _t'3 (Etempvar _at tulong))
                                (Sset _at
                                  (Ebinop Oadd (Etempvar _t'3 tulong)
                                    (Econst_int (Int.repr 1) tint) tulong)))
                              (Sassign
                                (Ederef
                                  (Ebinop Oadd
                                    (Efield (Evar _o (Tstruct __100 noattr))
                                      _text (tptr tschar))
                                    (Etempvar _t'3 tulong) (tptr tschar))
                                  tschar)
                                (Ederef
                                  (Ebinop Oadd
                                    (Ederef
                                      (Ebinop Oadd
                                        (Etempvar _parts (tptr (tptr tschar)))
                                        (Etempvar _i tint)
                                        (tptr (tptr tschar))) (tptr tschar))
                                    (Etempvar _k tulong) (tptr tschar))
                                  tschar))))
                          (Sset _k
                            (Ebinop Oadd (Etempvar _k tulong)
                              (Econst_int (Int.repr 1) tint) tulong)))))
                    (Sset _i
                      (Ebinop Oadd (Etempvar _i tint)
                        (Econst_int (Int.repr 1) tint) tint))))
                (Ssequence
                  (Sassign
                    (Ederef
                      (Ebinop Oadd
                        (Efield (Evar _o (Tstruct __100 noattr)) _text
                          (tptr tschar)) (Etempvar _at tulong) (tptr tschar))
                      tschar) (Econst_int (Int.repr 0) tint))
                  (Ssequence
                    (Sassign
                      (Efield (Evar _o (Tstruct __100 noattr)) _some tbool)
                      (Econst_int (Int.repr 1) tint))
                    (Ssequence
                      (Sassign
                        (Ederef
                          (Etempvar __res (tptr (Tstruct __100 noattr)))
                          (Tstruct __100 noattr))
                        (Evar _o (Tstruct __100 noattr)))
                      (Sreturn None))))))))))))
|}.

Definition f_word := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'2, (tptr tvoid)) :: (_t'1, tint) ::
               nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Sifthenelse (Ebinop Olt
                   (Ederef
                     (Ebinop Oadd (Etempvar _s (tptr tschar))
                       (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
                   (Econst_int (Int.repr 97) tint) tint)
      (Sset _t'1 (Econst_int (Int.repr 1) tint))
      (Sset _t'1
        (Ecast
          (Ebinop Ogt
            (Ederef
              (Ebinop Oadd (Etempvar _s (tptr tschar))
                (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
            (Econst_int (Int.repr 122) tint) tint) tbool)))
    (Sifthenelse (Etempvar _t'1 tint)
      (Sreturn (Some (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))))
      Sskip))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 2) tint) :: nil))
      (Sset _p (Etempvar _t'2 (tptr tvoid))))
    (Ssequence
      (Sifthenelse (Etempvar _p (tptr tschar))
        (Ssequence
          (Sassign
            (Ederef
              (Ebinop Oadd (Etempvar _p (tptr tschar))
                (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
            (Ederef
              (Ebinop Oadd (Etempvar _s (tptr tschar))
                (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar))
          (Sassign
            (Ederef
              (Ebinop Oadd (Etempvar _p (tptr tschar))
                (Econst_int (Int.repr 1) tint) (tptr tschar)) tschar)
            (Econst_int (Int.repr 0) tint)))
        Sskip)
      (Sreturn (Some (Etempvar _p (tptr tschar)))))))
|}.

Definition v_calls := {|
  gvar_info := tint;
  gvar_init := (Init_space 4 :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition v_changing := {|
  gvar_info := (tarray tschar 2);
  gvar_init := (Init_int8 (Int.repr 57) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition v_constant := {|
  gvar_info := (tarray tschar 8);
  gvar_init := (Init_int8 (Int.repr 57) :: Init_int8 (Int.repr 32) ::
                Init_int8 (Int.repr 108) :: Init_int8 (Int.repr 105) ::
                Init_int8 (Int.repr 118) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 115) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v_where := {|
  gvar_info := (tvolatile (tptr tschar));
  gvar_init := (Init_addrof ___stringlit_1 (Ptrofs.repr 0) :: nil);
  gvar_readonly := false;
  gvar_volatile := true
|}.

Definition f_ok_rest := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_o, (Tstruct __100 noattr)) ::
              (__res, (Tstruct __100 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _rest (Tfunction
                    ((tptr (Tstruct __100 noattr)) :: (tptr tschar) ::
                     tulong :: nil) tvoid
                    {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __100 noattr))
         (tptr (Tstruct __100 noattr))) ::
       (Evar ___stringlit_2 (tarray tschar 6)) ::
       (Econst_int (Int.repr 5) tint) :: nil))
    (Sassign (Evar _o (Tstruct __100 noattr))
      (Evar __res (Tstruct __100 noattr))))
  (Sreturn (Some (Efield (Evar _o (Tstruct __100 noattr)) _some tbool))))
|}.

Definition f_leak_rest := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_o, (Tstruct __100 noattr)) ::
              (__res, (Tstruct __100 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _rest (Tfunction
                    ((tptr (Tstruct __100 noattr)) :: (tptr tschar) ::
                     tulong :: nil) tvoid
                    {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __100 noattr))
         (tptr (Tstruct __100 noattr))) ::
       (Evar ___stringlit_2 (tarray tschar 6)) ::
       (Econst_int (Int.repr 4) tint) :: nil))
    (Sassign (Evar _o (Tstruct __100 noattr))
      (Evar __res (Tstruct __100 noattr))))
  (Sreturn (Some (Efield (Evar _o (Tstruct __100 noattr)) _some tbool))))
|}.

Definition f_ok_empty := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_o, (Tstruct __100 noattr)) ::
              (__res, (Tstruct __100 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _rest (Tfunction
                    ((tptr (Tstruct __100 noattr)) :: (tptr tschar) ::
                     tulong :: nil) tvoid
                    {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __100 noattr))
         (tptr (Tstruct __100 noattr))) ::
       (Evar ___stringlit_3 (tarray tschar 1)) ::
       (Econst_int (Int.repr 0) tint) :: nil))
    (Sassign (Evar _o (Tstruct __100 noattr))
      (Evar __res (Tstruct __100 noattr))))
  (Sreturn (Some (Efield (Evar _o (Tstruct __100 noattr)) _some tbool))))
|}.

Definition f_wrong_puts := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_o, (Tstruct __100 noattr)) ::
              (__res, (Tstruct __100 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None (Evar _puts (Tfunction ((tptr tschar) :: nil) tint cc_default))
    ((Evar ___stringlit_2 (tarray tschar 6)) :: nil))
  (Ssequence
    (Ssequence
      (Scall None
        (Evar _rest (Tfunction
                      ((tptr (Tstruct __100 noattr)) :: (tptr tschar) ::
                       tulong :: nil) tvoid
                      {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
        ((Eaddrof (Evar __res (Tstruct __100 noattr))
           (tptr (Tstruct __100 noattr))) ::
         (Evar ___stringlit_2 (tarray tschar 6)) ::
         (Econst_int (Int.repr 9) tint) :: nil))
      (Sassign (Evar _o (Tstruct __100 noattr))
        (Evar __res (Tstruct __100 noattr))))
    (Sreturn (Some (Efield (Evar _o (Tstruct __100 noattr)) _some tbool)))))
|}.

Definition f_wrong_word := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'2, (tptr tschar)) ::
               (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _word (Tfunction ((tptr tschar) :: nil) (tptr tschar) cc_default))
      ((Evar ___stringlit_2 (tarray tschar 6)) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tschar))))
  (Ssequence
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _word (Tfunction ((tptr tschar) :: nil) (tptr tschar)
                        cc_default))
          ((Evar ___stringlit_1 (tarray tschar 2)) :: nil))
        (Sset _p (Etempvar _t'2 (tptr tschar))))
      (Sreturn (Some (Ebinop Oeq (Etempvar _p (tptr tschar))
                       (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                       tint))))))
|}.

Definition f_ok_counted := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_parts, (tarray (tptr tschar) 2)) ::
              (_o, (Tstruct __100 noattr)) ::
              (__res, (Tstruct __100 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign
    (Ederef
      (Ebinop Oadd (Evar _parts (tarray (tptr tschar) 2))
        (Econst_int (Int.repr 0) tint) (tptr (tptr tschar))) (tptr tschar))
    (Evar ___stringlit_4 (tarray tschar 2)))
  (Ssequence
    (Sassign
      (Ederef
        (Ebinop Oadd (Evar _parts (tarray (tptr tschar) 2))
          (Econst_int (Int.repr 1) tint) (tptr (tptr tschar))) (tptr tschar))
      (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
    (Ssequence
      (Ssequence
        (Scall None
          (Evar _join (Tfunction
                        ((tptr (Tstruct __100 noattr)) ::
                         (tptr (tptr tschar)) :: tint :: nil) tvoid
                        {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
          ((Eaddrof (Evar __res (Tstruct __100 noattr))
             (tptr (Tstruct __100 noattr))) ::
           (Evar _parts (tarray (tptr tschar) 2)) ::
           (Econst_int (Int.repr 2) tint) :: nil))
        (Sassign (Evar _o (Tstruct __100 noattr))
          (Evar __res (Tstruct __100 noattr))))
      (Ssequence
        (Sassign (Evar _calls tint)
          (Ebinop Oadd (Evar _calls tint) (Econst_int (Int.repr 1) tint)
            tint))
        (Sreturn (Some (Efield (Evar _o (Tstruct __100 noattr)) _some tbool)))))))
|}.

Definition f_leak_counted := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Evar _calls tint) (Econst_int (Int.repr 1) tint))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Evar _calls tint)
                   (Econst_int (Int.repr 1) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _word (Tfunction ((tptr tschar) :: nil) (tptr tschar)
                          cc_default))
            ((Evar ___stringlit_4 (tarray tschar 2)) :: nil))
          (Sset _p (Etempvar _t'1 (tptr tschar))))
        (Sreturn (Some (Ebinop Oeq (Etempvar _p (tptr tschar))
                         (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                         tint))))
      Sskip)
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition v_pool := {|
  gvar_info := (tarray tschar 8);
  gvar_init := (Init_space 8 :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition f_from_pool := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'2, (tptr tschar)) :: (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Oeq
                 (Ederef
                   (Ebinop Oadd (Etempvar _s (tptr tschar))
                     (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
                 (Econst_int (Int.repr 97) tint) tint)
    (Sset _t'1
      (Ecast
        (Ebinop Oadd (Evar _pool (tarray tschar 8))
          (Econst_int (Int.repr 0) tint) (tptr tschar)) (tptr tschar)))
    (Ssequence
      (Scall (Some _t'2)
        (Evar _word (Tfunction ((tptr tschar) :: nil) (tptr tschar)
                      cc_default))
        ((Evar ___stringlit_1 (tarray tschar 2)) :: nil))
      (Sset _t'1 (Ecast (Etempvar _t'2 (tptr tschar)) (tptr tschar)))))
  (Sreturn (Some (Etempvar _t'1 (tptr tschar)))))
|}.

Definition f_from_caller := {|
  fn_return := tvoid;
  fn_callconv := {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|};
  fn_params := ((__res, (tptr (Tstruct __100 noattr))) ::
                (_places, (tptr (tptr tschar))) :: (_s, (tptr tschar)) ::
                nil);
  fn_vars := ((_o, (Tstruct __100 noattr)) :: nil);
  fn_temps := ((_t'1, tulong) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _length (Tfunction ((tptr tschar) :: nil) tulong cc_default))
      ((Etempvar _s (tptr tschar)) :: nil))
    (Sassign (Efield (Evar _o (Tstruct __100 noattr)) _some tbool)
      (Ebinop One (Etempvar _t'1 tulong) (Econst_int (Int.repr 0) tint) tint)))
  (Ssequence
    (Sassign (Efield (Evar _o (Tstruct __100 noattr)) _text (tptr tschar))
      (Ederef
        (Ebinop Oadd (Etempvar _places (tptr (tptr tschar)))
          (Econst_int (Int.repr 0) tint) (tptr (tptr tschar))) (tptr tschar)))
    (Ssequence
      (Sassign
        (Ederef (Etempvar __res (tptr (Tstruct __100 noattr)))
          (Tstruct __100 noattr)) (Evar _o (Tstruct __100 noattr)))
      (Sreturn None))))
|}.

Definition f_leak_pool := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _from_pool (Tfunction ((tptr tschar) :: nil) (tptr tschar)
                         cc_default))
      ((Evar ___stringlit_4 (tarray tschar 2)) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tschar))))
  (Sreturn (Some (Ebinop Oeq (Etempvar _p (tptr tschar))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint))))
|}.

Definition f_leak_caller := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_here, (tarray tschar 4)) ::
              (_places, (tarray (tptr tschar) 1)) ::
              (_o, (Tstruct __100 noattr)) ::
              (__res, (Tstruct __100 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign
    (Ederef
      (Ebinop Oadd (Evar _places (tarray (tptr tschar) 1))
        (Econst_int (Int.repr 0) tint) (tptr (tptr tschar))) (tptr tschar))
    (Evar _here (tarray tschar 4)))
  (Ssequence
    (Ssequence
      (Scall None
        (Evar _from_caller (Tfunction
                             ((tptr (Tstruct __100 noattr)) ::
                              (tptr (tptr tschar)) :: (tptr tschar) :: nil)
                             tvoid
                             {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
        ((Eaddrof (Evar __res (Tstruct __100 noattr))
           (tptr (Tstruct __100 noattr))) ::
         (Evar _places (tarray (tptr tschar) 1)) ::
         (Evar ___stringlit_4 (tarray tschar 2)) :: nil))
      (Sassign (Evar _o (Tstruct __100 noattr))
        (Evar __res (Tstruct __100 noattr))))
    (Sreturn (Some (Efield (Evar _o (Tstruct __100 noattr)) _some tbool)))))
|}.

Definition f_ok_join := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_parts, (tarray (tptr tschar) 2)) ::
              (_o, (Tstruct __100 noattr)) ::
              (__res, (Tstruct __100 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign
    (Ederef
      (Ebinop Oadd (Evar _parts (tarray (tptr tschar) 2))
        (Econst_int (Int.repr 0) tint) (tptr (tptr tschar))) (tptr tschar))
    (Evar ___stringlit_4 (tarray tschar 2)))
  (Ssequence
    (Sassign
      (Ederef
        (Ebinop Oadd (Evar _parts (tarray (tptr tschar) 2))
          (Econst_int (Int.repr 1) tint) (tptr (tptr tschar))) (tptr tschar))
      (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
    (Ssequence
      (Ssequence
        (Scall None
          (Evar _join (Tfunction
                        ((tptr (Tstruct __100 noattr)) ::
                         (tptr (tptr tschar)) :: tint :: nil) tvoid
                        {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
          ((Eaddrof (Evar __res (Tstruct __100 noattr))
             (tptr (Tstruct __100 noattr))) ::
           (Evar _parts (tarray (tptr tschar) 2)) ::
           (Econst_int (Int.repr 2) tint) :: nil))
        (Sassign (Evar _o (Tstruct __100 noattr))
          (Evar __res (Tstruct __100 noattr))))
      (Sreturn (Some (Efield (Evar _o (Tstruct __100 noattr)) _some tbool))))))
|}.

Definition f_leak_join := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_parts, (tarray (tptr tschar) 2)) ::
              (_o, (Tstruct __100 noattr)) ::
              (__res, (Tstruct __100 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign
    (Ederef
      (Ebinop Oadd (Evar _parts (tarray (tptr tschar) 2))
        (Econst_int (Int.repr 0) tint) (tptr (tptr tschar))) (tptr tschar))
    (Evar ___stringlit_4 (tarray tschar 2)))
  (Ssequence
    (Sassign
      (Ederef
        (Ebinop Oadd (Evar _parts (tarray (tptr tschar) 2))
          (Econst_int (Int.repr 1) tint) (tptr (tptr tschar))) (tptr tschar))
      (Evar ___stringlit_5 (tarray tschar 2)))
    (Ssequence
      (Ssequence
        (Scall None
          (Evar _join (Tfunction
                        ((tptr (Tstruct __100 noattr)) ::
                         (tptr (tptr tschar)) :: tint :: nil) tvoid
                        {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
          ((Eaddrof (Evar __res (Tstruct __100 noattr))
             (tptr (Tstruct __100 noattr))) ::
           (Evar _parts (tarray (tptr tschar) 2)) ::
           (Econst_int (Int.repr 2) tint) :: nil))
        (Sassign (Evar _o (Tstruct __100 noattr))
          (Evar __res (Tstruct __100 noattr))))
      (Sreturn (Some (Efield (Evar _o (Tstruct __100 noattr)) _some tbool))))))
|}.

Definition f_ok_word := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _word (Tfunction ((tptr tschar) :: nil) (tptr tschar) cc_default))
      ((Evar ___stringlit_6 (tarray tschar 8)) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tschar))))
  (Sreturn (Some (Ebinop Oeq (Etempvar _p (tptr tschar))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint))))
|}.

Definition f_leak_word := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _word (Tfunction ((tptr tschar) :: nil) (tptr tschar) cc_default))
      ((Evar ___stringlit_7 (tarray tschar 6)) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tschar))))
  (Sreturn (Some (Ebinop Oeq (Etempvar _p (tptr tschar))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint))))
|}.

Definition f_ok_constant := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _word (Tfunction ((tptr tschar) :: nil) (tptr tschar) cc_default))
      ((Evar _constant (tarray tschar 8)) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tschar))))
  (Sreturn (Some (Ebinop Oeq (Etempvar _p (tptr tschar))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint))))
|}.

Definition f_leak_changing := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _word (Tfunction ((tptr tschar) :: nil) (tptr tschar) cc_default))
      ((Evar _changing (tarray tschar 2)) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tschar))))
  (Sreturn (Some (Ebinop Oeq (Etempvar _p (tptr tschar))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint))))
|}.

Definition f_leak_where := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'2, (tptr tschar)) ::
               (_t'1, (tvolatile (tptr tschar))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Ssequence
      (Sbuiltin (Some _t'1) (EF_vload Mint64)
        ((tptr (tvolatile (tptr tschar))) :: nil)
        ((Eaddrof (Evar _where (tvolatile (tptr tschar)))
           (tptr (tvolatile (tptr tschar)))) :: nil))
      (Scall (Some _t'2)
        (Evar _word (Tfunction ((tptr tschar) :: nil) (tptr tschar)
                      cc_default))
        ((Etempvar _t'1 (tvolatile (tptr tschar))) :: nil)))
    (Sset _p (Etempvar _t'2 (tptr tschar))))
  (Sreturn (Some (Ebinop Oeq (Etempvar _p (tptr tschar))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint))))
|}.

Definition f_leak_copied := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_s, (tarray tschar 3)) :: nil);
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Sassign
    (Ederef
      (Ebinop Oadd (Evar _s (tarray tschar 3)) (Econst_int (Int.repr 0) tint)
        (tptr tschar)) tschar)
    (Ederef
      (Ebinop Oadd (Evar ___stringlit_1 (tarray tschar 2))
        (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar))
  (Ssequence
    (Sassign
      (Ederef
        (Ebinop Oadd (Evar _s (tarray tschar 3))
          (Econst_int (Int.repr 1) tint) (tptr tschar)) tschar)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sassign
        (Ederef
          (Ebinop Oadd (Evar _s (tarray tschar 3))
            (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
        (Econst_int (Int.repr 97) tint))
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _word (Tfunction ((tptr tschar) :: nil) (tptr tschar)
                          cc_default)) ((Evar _s (tarray tschar 3)) :: nil))
          (Sset _p (Etempvar _t'1 (tptr tschar))))
        (Sreturn (Some (Ebinop Oeq (Etempvar _p (tptr tschar))
                         (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                         tint)))))))
|}.

Definition f_ok_copied := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_s, (tarray tschar 3)) :: nil);
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Sassign
    (Ederef
      (Ebinop Oadd (Evar _s (tarray tschar 3)) (Econst_int (Int.repr 0) tint)
        (tptr tschar)) tschar)
    (Ederef
      (Ebinop Oadd (Evar ___stringlit_1 (tarray tschar 2))
        (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar))
  (Ssequence
    (Sassign
      (Ederef
        (Ebinop Oadd (Evar _s (tarray tschar 3))
          (Econst_int (Int.repr 1) tint) (tptr tschar)) tschar)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Ssequence
        (Scall (Some _t'1)
          (Evar _word (Tfunction ((tptr tschar) :: nil) (tptr tschar)
                        cc_default)) ((Evar _s (tarray tschar 3)) :: nil))
        (Sset _p (Etempvar _t'1 (tptr tschar))))
      (Sreturn (Some (Ebinop Oeq (Etempvar _p (tptr tschar))
                       (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                       tint))))))
|}.

Definition f_leak_beyond := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_s, (tptr tschar)) :: (_p, (tptr tschar)) ::
               (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Sset _s (Evar ___stringlit_1 (tarray tschar 2)))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _word (Tfunction ((tptr tschar) :: nil) (tptr tschar)
                      cc_default))
        ((Ebinop Oadd (Etempvar _s (tptr tschar))
           (Econst_int (Int.repr 5) tint) (tptr tschar)) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tschar))))
    (Sreturn (Some (Ebinop Oeq (Etempvar _p (tptr tschar))
                     (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                     tint)))))
|}.

Definition f_main := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_t'19, tint) :: (_t'18, tint) :: (_t'17, tint) ::
               (_t'16, tint) :: (_t'15, tint) :: (_t'14, tint) ::
               (_t'13, tint) :: (_t'12, tint) :: (_t'11, tint) ::
               (_t'10, tint) :: (_t'9, tint) :: (_t'8, tint) ::
               (_t'7, tint) :: (_t'6, tint) :: (_t'5, tint) ::
               (_t'4, tint) :: (_t'3, tint) :: (_t'2, tint) ::
               (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Sassign
      (Ederef
        (Ebinop Oadd (Evar _changing (tarray tschar 2))
          (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
      (Econst_int (Int.repr 120) tint))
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
                                    (Ssequence
                                      (Ssequence
                                        (Ssequence
                                          (Scall (Some _t'1)
                                            (Evar _ok_rest (Tfunction nil
                                                             tint cc_default))
                                            nil)
                                          (Scall (Some _t'2)
                                            (Evar _leak_rest (Tfunction nil
                                                               tint
                                                               cc_default))
                                            nil))
                                        (Scall (Some _t'3)
                                          (Evar _ok_empty (Tfunction nil tint
                                                            cc_default)) nil))
                                      (Scall (Some _t'4)
                                        (Evar _wrong_puts (Tfunction nil tint
                                                            cc_default)) nil))
                                    (Scall (Some _t'5)
                                      (Evar _wrong_word (Tfunction nil tint
                                                          cc_default)) nil))
                                  (Scall (Some _t'6)
                                    (Evar _ok_counted (Tfunction nil tint
                                                        cc_default)) nil))
                                (Scall (Some _t'7)
                                  (Evar _leak_counted (Tfunction nil tint
                                                        cc_default)) nil))
                              (Scall (Some _t'8)
                                (Evar _leak_pool (Tfunction nil tint
                                                   cc_default)) nil))
                            (Scall (Some _t'9)
                              (Evar _leak_caller (Tfunction nil tint
                                                   cc_default)) nil))
                          (Scall (Some _t'10)
                            (Evar _ok_join (Tfunction nil tint cc_default))
                            nil))
                        (Scall (Some _t'11)
                          (Evar _leak_join (Tfunction nil tint cc_default))
                          nil))
                      (Scall (Some _t'12)
                        (Evar _ok_word (Tfunction nil tint cc_default)) nil))
                    (Scall (Some _t'13)
                      (Evar _leak_word (Tfunction nil tint cc_default)) nil))
                  (Scall (Some _t'14)
                    (Evar _ok_constant (Tfunction nil tint cc_default)) nil))
                (Scall (Some _t'15)
                  (Evar _leak_changing (Tfunction nil tint cc_default)) nil))
              (Scall (Some _t'16)
                (Evar _leak_where (Tfunction nil tint cc_default)) nil))
            (Scall (Some _t'17)
              (Evar _leak_copied (Tfunction nil tint cc_default)) nil))
          (Scall (Some _t'18)
            (Evar _ok_copied (Tfunction nil tint cc_default)) nil))
        (Scall (Some _t'19)
          (Evar _leak_beyond (Tfunction nil tint cc_default)) nil))
      (Sreturn (Some (Ebinop Oadd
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
                                                   (Ebinop Oadd
                                                     (Ebinop Oadd
                                                       (Ebinop Oadd
                                                         (Etempvar _t'1 tint)
                                                         (Etempvar _t'2 tint)
                                                         tint)
                                                       (Etempvar _t'3 tint)
                                                       tint)
                                                     (Etempvar _t'4 tint)
                                                     tint)
                                                   (Etempvar _t'5 tint) tint)
                                                 (Etempvar _t'6 tint) tint)
                                               (Etempvar _t'7 tint) tint)
                                             (Etempvar _t'8 tint) tint)
                                           (Etempvar _t'9 tint) tint)
                                         (Etempvar _t'10 tint) tint)
                                       (Etempvar _t'11 tint) tint)
                                     (Etempvar _t'12 tint) tint)
                                   (Etempvar _t'13 tint) tint)
                                 (Etempvar _t'14 tint) tint)
                               (Etempvar _t'15 tint) tint)
                             (Etempvar _t'16 tint) tint)
                           (Etempvar _t'17 tint) tint) (Etempvar _t'18 tint)
                         tint) (Etempvar _t'19 tint) tint)))))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition composites : list composite_definition :=
(Composite __100 Struct
   (Member_plain _some tbool :: Member_plain _text (tptr tschar) :: nil)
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
     cc_default)) :: (___stringlit_7, Gvar v___stringlit_7) ::
 (___stringlit_1, Gvar v___stringlit_1) ::
 (___stringlit_5, Gvar v___stringlit_5) ::
 (___stringlit_6, Gvar v___stringlit_6) ::
 (___stringlit_4, Gvar v___stringlit_4) ::
 (___stringlit_2, Gvar v___stringlit_2) ::
 (___stringlit_3, Gvar v___stringlit_3) ::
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
 (_puts,
   Gfun(External (EF_external "puts"
                   (mksignature (AST.Xptr :: nil) AST.Xint cc_default))
     ((tptr tschar) :: nil) tint cc_default)) ::
 (_length, Gfun(Internal f_length)) :: (_rest, Gfun(Internal f_rest)) ::
 (_join, Gfun(Internal f_join)) :: (_word, Gfun(Internal f_word)) ::
 (_calls, Gvar v_calls) :: (_changing, Gvar v_changing) ::
 (_constant, Gvar v_constant) :: (_where, Gvar v_where) ::
 (_ok_rest, Gfun(Internal f_ok_rest)) ::
 (_leak_rest, Gfun(Internal f_leak_rest)) ::
 (_ok_empty, Gfun(Internal f_ok_empty)) ::
 (_wrong_puts, Gfun(Internal f_wrong_puts)) ::
 (_wrong_word, Gfun(Internal f_wrong_word)) ::
 (_ok_counted, Gfun(Internal f_ok_counted)) ::
 (_leak_counted, Gfun(Internal f_leak_counted)) :: (_pool, Gvar v_pool) ::
 (_from_pool, Gfun(Internal f_from_pool)) ::
 (_from_caller, Gfun(Internal f_from_caller)) ::
 (_leak_pool, Gfun(Internal f_leak_pool)) ::
 (_leak_caller, Gfun(Internal f_leak_caller)) ::
 (_ok_join, Gfun(Internal f_ok_join)) ::
 (_leak_join, Gfun(Internal f_leak_join)) ::
 (_ok_word, Gfun(Internal f_ok_word)) ::
 (_leak_word, Gfun(Internal f_leak_word)) ::
 (_ok_constant, Gfun(Internal f_ok_constant)) ::
 (_leak_changing, Gfun(Internal f_leak_changing)) ::
 (_leak_where, Gfun(Internal f_leak_where)) ::
 (_leak_copied, Gfun(Internal f_leak_copied)) ::
 (_ok_copied, Gfun(Internal f_ok_copied)) ::
 (_leak_beyond, Gfun(Internal f_leak_beyond)) ::
 (_main, Gfun(Internal f_main)) :: nil).

Definition public_idents : list ident :=
(_main :: _leak_beyond :: _ok_copied :: _leak_copied :: _leak_where ::
 _leak_changing :: _ok_constant :: _leak_word :: _ok_word :: _leak_join ::
 _ok_join :: _leak_caller :: _leak_pool :: _from_caller :: _from_pool ::
 _leak_counted :: _ok_counted :: _wrong_word :: _wrong_puts :: _ok_empty ::
 _leak_rest :: _ok_rest :: _word :: _join :: _rest :: _puts :: _free ::
 _malloc :: ___builtin_debug :: ___builtin_write32_reversed ::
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


