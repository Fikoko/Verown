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
  Definition source_file := "one-of.c".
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
Definition ___stringlit_10 : ident := $"__stringlit_10".
Definition ___stringlit_2 : ident := $"__stringlit_2".
Definition ___stringlit_3 : ident := $"__stringlit_3".
Definition ___stringlit_4 : ident := $"__stringlit_4".
Definition ___stringlit_5 : ident := $"__stringlit_5".
Definition ___stringlit_6 : ident := $"__stringlit_6".
Definition ___stringlit_7 : ident := $"__stringlit_7".
Definition ___stringlit_8 : ident := $"__stringlit_8".
Definition ___stringlit_9 : ident := $"__stringlit_9".
Definition _a : ident := $"a".
Definition _another_order : ident := $"another_order".
Definition _asks_again : ident := $"asks_again".
Definition _b : ident := $"b".
Definition _before : ident := $"before".
Definition _best : ident := $"best".
Definition _buf : ident := $"buf".
Definition _c : ident := $"c".
Definition _changed_between : ident := $"changed_between".
Definition _checked : ident := $"checked".
Definition _compared : ident := $"compared".
Definition _d : ident := $"d".
Definition _either : ident := $"either".
Definition _first_null : ident := $"first_null".
Definition _free : ident := $"free".
Definition _given_after : ident := $"given_after".
Definition _i : ident := $"i".
Definition _in_a_loop : ident := $"in_a_loop".
Definition _keeps : ident := $"keeps".
Definition _key : ident := $"key".
Definition _last : ident := $"last".
Definition _longer : ident := $"longer".
Definition _longer_of_two : ident := $"longer_of_two".
Definition _lost_if_not : ident := $"lost_if_not".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _may_be_text : ident := $"may_be_text".
Definition _n : ident := $"n".
Definition _name : ident := $"name".
Definition _next : ident := $"next".
Definition _node : ident := $"node".
Definition _nodes : ident := $"nodes".
Definition _not_null : ident := $"not_null".
Definition _one_is_lost : ident := $"one_is_lost".
Definition _one_is_not_new : ident := $"one_is_not_new".
Definition _one_of_three : ident := $"one_of_three".
Definition _or_nothing : ident := $"or_nothing".
Definition _other : ident := $"other".
Definition _other_question : ident := $"other_question".
Definition _other_used_after : ident := $"other_used_after".
Definition _own : ident := $"own".
Definition _own_name : ident := $"own_name".
Definition _p : ident := $"p".
Definition _pick : ident := $"pick".
Definition _q : ident := $"q".
Definition _r : ident := $"r".
Definition _released_twice : ident := $"released_twice".
Definition _releases_text : ident := $"releases_text".
Definition _s : ident := $"s".
Definition _skipped : ident := $"skipped".
Definition _slot : ident := $"slot".
Definition _smaller : ident := $"smaller".
Definition _start : ident := $"start".
Definition _strcpy : ident := $"strcpy".
Definition _strlen : ident := $"strlen".
Definition _the_same_twice : ident := $"the_same_twice".
Definition _three_ways : ident := $"three_ways".
Definition _unused : ident := $"unused".
Definition _used_after : ident := $"used_after".
Definition _when : ident := $"when".
Definition _which : ident := $"which".
Definition _with_constants : ident := $"with_constants".
Definition _with_default : ident := $"with_default".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.
Definition _t'4 : ident := 131%positive.

Definition v___stringlit_8 := {|
  gvar_info := (tarray tschar 4);
  gvar_init := (Init_int8 (Int.repr 97) :: Init_int8 (Int.repr 98) ::
                Init_int8 (Int.repr 99) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_4 := {|
  gvar_info := (tarray tschar 2);
  gvar_init := (Init_int8 (Int.repr 120) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_9 := {|
  gvar_info := (tarray tschar 2);
  gvar_init := (Init_int8 (Int.repr 121) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_3 := {|
  gvar_info := (tarray tschar 6);
  gvar_init := (Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 104) ::
                Init_int8 (Int.repr 114) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_2 := {|
  gvar_info := (tarray tschar 4);
  gvar_init := (Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 110) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_6 := {|
  gvar_info := (tarray tschar 5);
  gvar_init := (Init_int8 (Int.repr 116) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 120) :: Init_int8 (Int.repr 116) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_5 := {|
  gvar_info := (tarray tschar 4);
  gvar_init := (Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 119) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_10 := {|
  gvar_info := (tarray tschar 3);
  gvar_init := (Init_int8 (Int.repr 109) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_7 := {|
  gvar_info := (tarray tschar 4);
  gvar_init := (Init_int8 (Int.repr 97) :: Init_int8 (Int.repr 98) ::
                Init_int8 (Int.repr 100) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_1 := {|
  gvar_info := (tarray tschar 5);
  gvar_init := (Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 111) ::
                Init_int8 (Int.repr 110) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition f_either := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr tschar)) :: (_other, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Etempvar _p (tptr tschar))
    (Sset _t'1 (Ecast (Etempvar _p (tptr tschar)) (tptr tschar)))
    (Sset _t'1 (Ecast (Etempvar _other (tptr tschar)) (tptr tschar))))
  (Sreturn (Some (Etempvar _t'1 (tptr tschar)))))
|}.

Definition f_longer := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr tschar)) :: (_q, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'3, (tptr tschar)) :: (_t'2, tulong) :: (_t'1, tulong) ::
               nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _strlen (Tfunction ((tptr tschar) :: nil) tulong cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      (Scall (Some _t'2)
        (Evar _strlen (Tfunction ((tptr tschar) :: nil) tulong cc_default))
        ((Etempvar _q (tptr tschar)) :: nil)))
    (Sifthenelse (Ebinop Ogt (Etempvar _t'1 tulong) (Etempvar _t'2 tulong)
                   tint)
      (Sset _t'3 (Ecast (Etempvar _p (tptr tschar)) (tptr tschar)))
      (Sset _t'3 (Ecast (Etempvar _q (tptr tschar)) (tptr tschar)))))
  (Sreturn (Some (Etempvar _t'3 (tptr tschar)))))
|}.

Definition f_pick := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_which, tint) :: (_a, (tptr tschar)) ::
                (_b, (tptr tschar)) :: (_c, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Oeq (Etempvar _which tint)
                 (Econst_int (Int.repr 0) tint) tint)
    (Sreturn (Some (Etempvar _a (tptr tschar))))
    Sskip)
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _which tint)
                   (Econst_int (Int.repr 1) tint) tint)
      (Sreturn (Some (Etempvar _b (tptr tschar))))
      Sskip)
    (Sreturn (Some (Etempvar _c (tptr tschar))))))
|}.

Definition f_checked := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: (_p, (tptr tschar)) :: (_q, (tptr tschar)) ::
                nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Olt (Etempvar _n tint) (Econst_int (Int.repr 0) tint)
                 tint)
    (Sreturn (Some (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))))
    Sskip)
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 0) tint) tint)
      (Sreturn (Some (Etempvar _p (tptr tschar))))
      Sskip)
    (Sreturn (Some (Etempvar _q (tptr tschar))))))
|}.

Definition f_smaller := {|
  fn_return := (tptr (Tstruct _node noattr));
  fn_callconv := cc_default;
  fn_params := ((_a, (tptr (Tstruct _node noattr))) ::
                (_b, (tptr (Tstruct _node noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_best, (tptr (Tstruct _node noattr))) :: nil);
  fn_body :=
(Ssequence
  (Sset _best (Etempvar _a (tptr (Tstruct _node noattr))))
  (Ssequence
    (Sifthenelse (Ebinop Olt
                   (Efield
                     (Ederef (Etempvar _b (tptr (Tstruct _node noattr)))
                       (Tstruct _node noattr)) _key tint)
                   (Efield
                     (Ederef (Etempvar _best (tptr (Tstruct _node noattr)))
                       (Tstruct _node noattr)) _key tint) tint)
      (Sset _best (Etempvar _b (tptr (Tstruct _node noattr))))
      Sskip)
    (Sreturn (Some (Etempvar _best (tptr (Tstruct _node noattr)))))))
|}.

Definition f_before := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_a, (tptr tschar)) :: (_b, (tptr tschar)) ::
                (_p, (tptr tschar)) :: (_q, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := ((_i, tulong) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Sset _i (Ecast (Econst_int (Int.repr 0) tint) tulong))
  (Ssequence
    (Sloop
      (Ssequence
        (Ssequence
          (Sifthenelse (Ederef
                         (Ebinop Oadd (Etempvar _a (tptr tschar))
                           (Etempvar _i tulong) (tptr tschar)) tschar)
            (Sset _t'1
              (Ecast
                (Ebinop Oeq
                  (Ederef
                    (Ebinop Oadd (Etempvar _a (tptr tschar))
                      (Etempvar _i tulong) (tptr tschar)) tschar)
                  (Ederef
                    (Ebinop Oadd (Etempvar _b (tptr tschar))
                      (Etempvar _i tulong) (tptr tschar)) tschar) tint)
                tbool))
            (Sset _t'1 (Econst_int (Int.repr 0) tint)))
          (Sifthenelse (Etempvar _t'1 tint) Sskip Sbreak))
        (Sset _i
          (Ebinop Oadd (Etempvar _i tulong) (Econst_int (Int.repr 1) tint)
            tulong)))
      Sskip)
    (Ssequence
      (Sifthenelse (Ebinop Olt
                     (Ederef
                       (Ebinop Oadd (Etempvar _a (tptr tschar))
                         (Etempvar _i tulong) (tptr tschar)) tschar)
                     (Ederef
                       (Ebinop Oadd (Etempvar _b (tptr tschar))
                         (Etempvar _i tulong) (tptr tschar)) tschar) tint)
        (Sreturn (Some (Etempvar _p (tptr tschar))))
        Sskip)
      (Sreturn (Some (Etempvar _q (tptr tschar)))))))
|}.

Definition f_with_default := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_name, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _either (Tfunction ((tptr tschar) :: (tptr tschar) :: nil)
                      (tptr tschar) cc_default))
      ((Etempvar _name (tptr tschar)) ::
       (Evar ___stringlit_1 (tarray tschar 5)) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tschar))))
  (Sreturn (Some (Ederef
                   (Ebinop Oadd (Etempvar _p (tptr tschar))
                     (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar))))
|}.

Definition f_longer_of_two := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_a, (tptr tschar)) :: (_b, (tptr tschar)) ::
               (_c, (tptr tschar)) :: (_r, tint) :: (_t'3, (tptr tschar)) ::
               (_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _a (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _a (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 8) tint) :: nil))
        (Sset _b (Etempvar _t'2 (tptr tvoid))))
      (Ssequence
        (Sifthenelse (Eunop Onotbool (Etempvar _b (tptr tschar)) tint)
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _a (tptr tschar)) :: nil))
            (Sreturn (Some (Econst_int (Int.repr 1) tint))))
          Sskip)
        (Ssequence
          (Scall None
            (Evar _strcpy (Tfunction ((tptr tschar) :: (tptr tschar) :: nil)
                            (tptr tschar) cc_default))
            ((Etempvar _a (tptr tschar)) ::
             (Evar ___stringlit_2 (tarray tschar 4)) :: nil))
          (Ssequence
            (Scall None
              (Evar _strcpy (Tfunction
                              ((tptr tschar) :: (tptr tschar) :: nil)
                              (tptr tschar) cc_default))
              ((Etempvar _b (tptr tschar)) ::
               (Evar ___stringlit_3 (tarray tschar 6)) :: nil))
            (Ssequence
              (Ssequence
                (Scall (Some _t'3)
                  (Evar _longer (Tfunction
                                  ((tptr tschar) :: (tptr tschar) :: nil)
                                  (tptr tschar) cc_default))
                  ((Etempvar _a (tptr tschar)) ::
                   (Etempvar _b (tptr tschar)) :: nil))
                (Sset _c (Etempvar _t'3 (tptr tschar))))
              (Ssequence
                (Sset _r
                  (Ederef
                    (Ebinop Oadd (Etempvar _c (tptr tschar))
                      (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar))
                (Ssequence
                  (Scall None
                    (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                  cc_default))
                    ((Etempvar _a (tptr tschar)) :: nil))
                  (Ssequence
                    (Scall None
                      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                    cc_default))
                      ((Etempvar _b (tptr tschar)) :: nil))
                    (Sreturn (Some (Etempvar _r tint)))))))))))))
|}.

Definition f_one_is_not_new := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_a, (tptr tschar)) :: (_c, (tptr tschar)) :: (_r, tint) ::
               (_t'2, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _a (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _a (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sassign
        (Ederef
          (Ebinop Oadd (Etempvar _a (tptr tschar))
            (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
        (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Ssequence
          (Scall (Some _t'2)
            (Evar _either (Tfunction ((tptr tschar) :: (tptr tschar) :: nil)
                            (tptr tschar) cc_default))
            ((Etempvar _a (tptr tschar)) ::
             (Evar ___stringlit_4 (tarray tschar 2)) :: nil))
          (Sset _c (Etempvar _t'2 (tptr tschar))))
        (Ssequence
          (Sset _r
            (Ederef
              (Ebinop Oadd (Etempvar _c (tptr tschar))
                (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar))
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _a (tptr tschar)) :: nil))
            (Sreturn (Some (Etempvar _r tint)))))))))
|}.

Definition f_the_same_twice := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_a, (tptr tschar)) :: (_t'2, (tptr tschar)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _a (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _a (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _either (Tfunction ((tptr tschar) :: (tptr tschar) :: nil)
                          (tptr tschar) cc_default))
          ((Etempvar _a (tptr tschar)) :: (Etempvar _a (tptr tschar)) :: nil))
        (Sset _a (Etempvar _t'2 (tptr tschar))))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _a (tptr tschar)) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_one_of_three := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_buf, (tarray tschar 4)) :: nil);
  fn_temps := ((_a, (tptr tschar)) :: (_c, (tptr tschar)) :: (_r, tint) ::
               (_t'2, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _a (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sassign
      (Ederef
        (Ebinop Oadd (Evar _buf (tarray tschar 4))
          (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
      (Econst_int (Int.repr 98) tint))
    (Ssequence
      (Sassign
        (Ederef
          (Ebinop Oadd (Evar _buf (tarray tschar 4))
            (Econst_int (Int.repr 1) tint) (tptr tschar)) tschar)
        (Econst_int (Int.repr 117) tint))
      (Ssequence
        (Sassign
          (Ederef
            (Ebinop Oadd (Evar _buf (tarray tschar 4))
              (Econst_int (Int.repr 2) tint) (tptr tschar)) tschar)
          (Econst_int (Int.repr 102) tint))
        (Ssequence
          (Sassign
            (Ederef
              (Ebinop Oadd (Evar _buf (tarray tschar 4))
                (Econst_int (Int.repr 3) tint) (tptr tschar)) tschar)
            (Econst_int (Int.repr 0) tint))
          (Ssequence
            (Sifthenelse (Eunop Onotbool (Etempvar _a (tptr tschar)) tint)
              (Sreturn (Some (Econst_int (Int.repr 1) tint)))
              Sskip)
            (Ssequence
              (Scall None
                (Evar _strcpy (Tfunction
                                ((tptr tschar) :: (tptr tschar) :: nil)
                                (tptr tschar) cc_default))
                ((Etempvar _a (tptr tschar)) ::
                 (Evar ___stringlit_5 (tarray tschar 4)) :: nil))
              (Ssequence
                (Ssequence
                  (Scall (Some _t'2)
                    (Evar _pick (Tfunction
                                  (tint :: (tptr tschar) :: (tptr tschar) ::
                                   (tptr tschar) :: nil) (tptr tschar)
                                  cc_default))
                    ((Etempvar _n tint) :: (Etempvar _a (tptr tschar)) ::
                     (Evar _buf (tarray tschar 4)) ::
                     (Evar ___stringlit_6 (tarray tschar 5)) :: nil))
                  (Sset _c (Etempvar _t'2 (tptr tschar))))
                (Ssequence
                  (Sset _r
                    (Ederef
                      (Ebinop Oadd (Etempvar _c (tptr tschar))
                        (Econst_int (Int.repr 1) tint) (tptr tschar)) tschar))
                  (Ssequence
                    (Scall None
                      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                    cc_default))
                      ((Etempvar _a (tptr tschar)) :: nil))
                    (Sreturn (Some (Etempvar _r tint)))))))))))))
|}.

Definition f_or_nothing := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_a, (tptr tschar)) :: (_c, (tptr tschar)) :: (_r, tint) ::
               (_t'3, tint) :: (_t'2, (tptr tschar)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _a (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _a (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sassign
        (Ederef
          (Ebinop Oadd (Etempvar _a (tptr tschar))
            (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
        (Econst_int (Int.repr 1) tint))
      (Ssequence
        (Ssequence
          (Scall (Some _t'2)
            (Evar _checked (Tfunction
                             (tint :: (tptr tschar) :: (tptr tschar) :: nil)
                             (tptr tschar) cc_default))
            ((Etempvar _n tint) :: (Etempvar _a (tptr tschar)) ::
             (Evar ___stringlit_4 (tarray tschar 2)) :: nil))
          (Sset _c (Etempvar _t'2 (tptr tschar))))
        (Ssequence
          (Ssequence
            (Sifthenelse (Etempvar _c (tptr tschar))
              (Sset _t'3
                (Ecast
                  (Ederef
                    (Ebinop Oadd (Etempvar _c (tptr tschar))
                      (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
                  tint))
              (Sset _t'3 (Ecast (Econst_int (Int.repr 0) tint) tint)))
            (Sset _r (Etempvar _t'3 tint)))
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _a (tptr tschar)) :: nil))
            (Sreturn (Some (Etempvar _r tint)))))))))
|}.

Definition f_nodes := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_a, (tptr (Tstruct _node noattr))) ::
               (_b, (tptr (Tstruct _node noattr))) ::
               (_s, (tptr (Tstruct _node noattr))) :: (_r, tint) ::
               (_t'4, (tptr (Tstruct _node noattr))) ::
               (_t'3, (tptr (Tstruct _node noattr))) ::
               (_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Esizeof (Tstruct _node noattr) tulong) :: nil))
    (Sset _a (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _a (tptr (Tstruct _node noattr)))
                   tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Esizeof (Tstruct _node noattr) tulong) :: nil))
        (Sset _b (Etempvar _t'2 (tptr tvoid))))
      (Ssequence
        (Sifthenelse (Eunop Onotbool
                       (Etempvar _b (tptr (Tstruct _node noattr))) tint)
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _a (tptr (Tstruct _node noattr))) :: nil))
            (Sreturn (Some (Econst_int (Int.repr 1) tint))))
          Sskip)
        (Ssequence
          (Sassign
            (Efield
              (Ederef (Etempvar _a (tptr (Tstruct _node noattr)))
                (Tstruct _node noattr)) _key tint)
            (Econst_int (Int.repr 1) tint))
          (Ssequence
            (Sassign
              (Efield
                (Ederef (Etempvar _b (tptr (Tstruct _node noattr)))
                  (Tstruct _node noattr)) _key tint)
              (Econst_int (Int.repr 2) tint))
            (Ssequence
              (Ssequence
                (Ssequence
                  (Sset _t'3
                    (Ecast
                      (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))
                      (tptr (Tstruct _node noattr))))
                  (Sassign
                    (Efield
                      (Ederef (Etempvar _b (tptr (Tstruct _node noattr)))
                        (Tstruct _node noattr)) _next
                      (tptr (Tstruct _node noattr)))
                    (Etempvar _t'3 (tptr (Tstruct _node noattr)))))
                (Sassign
                  (Efield
                    (Ederef (Etempvar _a (tptr (Tstruct _node noattr)))
                      (Tstruct _node noattr)) _next
                    (tptr (Tstruct _node noattr)))
                  (Etempvar _t'3 (tptr (Tstruct _node noattr)))))
              (Ssequence
                (Ssequence
                  (Scall (Some _t'4)
                    (Evar _smaller (Tfunction
                                     ((tptr (Tstruct _node noattr)) ::
                                      (tptr (Tstruct _node noattr)) :: nil)
                                     (tptr (Tstruct _node noattr))
                                     cc_default))
                    ((Etempvar _a (tptr (Tstruct _node noattr))) ::
                     (Etempvar _b (tptr (Tstruct _node noattr))) :: nil))
                  (Sset _s (Etempvar _t'4 (tptr (Tstruct _node noattr)))))
                (Ssequence
                  (Sset _r
                    (Efield
                      (Ederef (Etempvar _s (tptr (Tstruct _node noattr)))
                        (Tstruct _node noattr)) _key tint))
                  (Ssequence
                    (Scall None
                      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                    cc_default))
                      ((Etempvar _b (tptr (Tstruct _node noattr))) :: nil))
                    (Ssequence
                      (Scall None
                        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                      cc_default))
                        ((Etempvar _a (tptr (Tstruct _node noattr))) :: nil))
                      (Sreturn (Some (Etempvar _r tint))))))))))))))
|}.

Definition f_compared := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_a, (tptr tschar)) :: (_c, (tptr tschar)) :: (_r, tint) ::
               (_t'2, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 4) tint) :: nil))
    (Sset _a (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _a (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sassign
        (Ederef
          (Ebinop Oadd (Etempvar _a (tptr tschar))
            (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
        (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Ssequence
          (Scall (Some _t'2)
            (Evar _before (Tfunction
                            ((tptr tschar) :: (tptr tschar) ::
                             (tptr tschar) :: (tptr tschar) :: nil)
                            (tptr tschar) cc_default))
            ((Evar ___stringlit_8 (tarray tschar 4)) ::
             (Evar ___stringlit_7 (tarray tschar 4)) ::
             (Etempvar _a (tptr tschar)) ::
             (Evar ___stringlit_4 (tarray tschar 2)) :: nil))
          (Sset _c (Etempvar _t'2 (tptr tschar))))
        (Ssequence
          (Sset _r
            (Ederef
              (Ebinop Oadd (Etempvar _c (tptr tschar))
                (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar))
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _a (tptr tschar)) :: nil))
            (Sreturn (Some (Etempvar _r tint)))))))))
|}.

Definition f_unused := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_a, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 4) tint) :: nil))
    (Sset _a (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Scall None
      (Evar _either (Tfunction ((tptr tschar) :: (tptr tschar) :: nil)
                      (tptr tschar) cc_default))
      ((Etempvar _a (tptr tschar)) ::
       (Evar ___stringlit_4 (tarray tschar 2)) :: nil))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _a (tptr tschar)) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition v_start := {|
  gvar_info := (tarray tschar 8);
  gvar_init := (Init_space 8 :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition f_in_a_loop := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_last, (tptr tschar)) :: (_i, tint) :: (_n, (tptr tschar)) ::
               (_c, (tptr tschar)) :: (_t'2, (tptr tschar)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _last (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Ssequence
      (Sset _i (Econst_int (Int.repr 0) tint))
      (Sloop
        (Ssequence
          (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                         (Econst_int (Int.repr 5) tint) tint)
            Sskip
            Sbreak)
          (Ssequence
            (Ssequence
              (Scall (Some _t'1)
                (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                                cc_default))
                ((Econst_int (Int.repr 4) tint) :: nil))
              (Sset _n (Etempvar _t'1 (tptr tvoid))))
            (Ssequence
              (Sifthenelse (Eunop Onotbool (Etempvar _n (tptr tschar)) tint)
                Sbreak
                Sskip)
              (Ssequence
                (Sassign
                  (Ederef
                    (Ebinop Oadd (Etempvar _n (tptr tschar))
                      (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
                  (Econst_int (Int.repr 1) tint))
                (Ssequence
                  (Ssequence
                    (Scall (Some _t'2)
                      (Evar _either (Tfunction
                                      ((tptr tschar) :: (tptr tschar) :: nil)
                                      (tptr tschar) cc_default))
                      ((Etempvar _last (tptr tschar)) ::
                       (Evar _start (tarray tschar 8)) :: nil))
                    (Sset _c (Etempvar _t'2 (tptr tschar))))
                  (Ssequence
                    (Sassign
                      (Ederef
                        (Ebinop Oadd (Etempvar _n (tptr tschar))
                          (Econst_int (Int.repr 1) tint) (tptr tschar))
                        tschar)
                      (Ederef
                        (Ebinop Oadd (Etempvar _c (tptr tschar))
                          (Econst_int (Int.repr 0) tint) (tptr tschar))
                        tschar))
                    (Ssequence
                      (Scall None
                        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                      cc_default))
                        ((Etempvar _last (tptr tschar)) :: nil))
                      (Sset _last (Etempvar _n (tptr tschar))))))))))
        (Sset _i
          (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
            tint))))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _last (tptr tschar)) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_when := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: (_p, (tptr tschar)) :: (_q, (tptr tschar)) ::
                nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 0) tint)
                 tint)
    (Sreturn (Some (Etempvar _p (tptr tschar))))
    Sskip)
  (Sreturn (Some (Etempvar _q (tptr tschar)))))
|}.

Definition f_not_null := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_a, (tptr tschar)) :: (_c, (tptr tschar)) ::
               (_t'2, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 4) tint) :: nil))
    (Sset _a (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _a (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _either (Tfunction ((tptr tschar) :: (tptr tschar) :: nil)
                          (tptr tschar) cc_default))
          ((Etempvar _a (tptr tschar)) ::
           (Evar ___stringlit_4 (tarray tschar 2)) :: nil))
        (Sset _c (Etempvar _t'2 (tptr tschar))))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _c (tptr tschar)) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_first_null := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_a, (tptr tschar)) :: (_b, (tptr tschar)) ::
               (_t'2, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 4) tint) :: nil))
    (Sset _a (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq (Etempvar _a (tptr tschar))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _either (Tfunction ((tptr tschar) :: (tptr tschar) :: nil)
                          (tptr tschar) cc_default))
          ((Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) ::
           (Etempvar _a (tptr tschar)) :: nil))
        (Sset _b (Etempvar _t'2 (tptr tschar))))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _b (tptr tschar)) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_asks_again := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_a, (tptr tschar)) :: (_c, (tptr tschar)) ::
               (_t'2, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 4) tint) :: nil))
    (Sset _a (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _a (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _when (Tfunction
                        (tint :: (tptr tschar) :: (tptr tschar) :: nil)
                        (tptr tschar) cc_default))
          ((Etempvar _n tint) :: (Etempvar _a (tptr tschar)) ::
           (Evar ___stringlit_4 (tarray tschar 2)) :: nil))
        (Sset _c (Etempvar _t'2 (tptr tschar))))
      (Ssequence
        (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                       (Econst_int (Int.repr 0) tint) tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _c (tptr tschar)) :: nil))
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _a (tptr tschar)) :: nil)))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_with_constants := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_a, (tptr tschar)) :: (_b, (tptr tschar)) ::
               (_c, (tptr tschar)) :: (_d, (tptr tschar)) ::
               (_t'4, (tptr tschar)) :: (_t'3, (tptr tschar)) ::
               (_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 4) tint) :: nil))
    (Sset _a (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _a (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 4) tint) :: nil))
        (Sset _b (Etempvar _t'2 (tptr tvoid))))
      (Ssequence
        (Sifthenelse (Eunop Onotbool (Etempvar _b (tptr tschar)) tint)
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _a (tptr tschar)) :: nil))
            (Sreturn (Some (Econst_int (Int.repr 1) tint))))
          Sskip)
        (Ssequence
          (Ssequence
            (Scall (Some _t'3)
              (Evar _when (Tfunction
                            (tint :: (tptr tschar) :: (tptr tschar) :: nil)
                            (tptr tschar) cc_default))
              ((Econst_int (Int.repr 1) tint) ::
               (Etempvar _a (tptr tschar)) ::
               (Evar ___stringlit_4 (tarray tschar 2)) :: nil))
            (Sset _c (Etempvar _t'3 (tptr tschar))))
          (Ssequence
            (Ssequence
              (Scall (Some _t'4)
                (Evar _when (Tfunction
                              (tint :: (tptr tschar) :: (tptr tschar) :: nil)
                              (tptr tschar) cc_default))
                ((Econst_int (Int.repr 0) tint) ::
                 (Evar ___stringlit_4 (tarray tschar 2)) ::
                 (Etempvar _b (tptr tschar)) :: nil))
              (Sset _d (Etempvar _t'4 (tptr tschar))))
            (Ssequence
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Etempvar _c (tptr tschar)) :: nil))
              (Ssequence
                (Scall None
                  (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                cc_default))
                  ((Etempvar _d (tptr tschar)) :: nil))
                (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))))
|}.

Definition f_own_name := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_name, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := ((_own, (tptr tschar)) :: (_c, (tptr tschar)) :: (_r, tint) ::
               (_t'2, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _own (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _name (tptr tschar)) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 4) tint) :: nil))
          (Sset _own (Etempvar _t'1 (tptr tvoid))))
        (Ssequence
          (Sifthenelse (Eunop Onotbool (Etempvar _own (tptr tschar)) tint)
            (Sreturn (Some (Econst_int (Int.repr 1) tint)))
            Sskip)
          (Sassign
            (Ederef
              (Ebinop Oadd (Etempvar _own (tptr tschar))
                (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
            (Econst_int (Int.repr 0) tint))))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _either (Tfunction ((tptr tschar) :: (tptr tschar) :: nil)
                          (tptr tschar) cc_default))
          ((Etempvar _name (tptr tschar)) :: (Etempvar _own (tptr tschar)) ::
           nil))
        (Sset _c (Etempvar _t'2 (tptr tschar))))
      (Ssequence
        (Sset _r
          (Ederef
            (Ebinop Oadd (Etempvar _c (tptr tschar))
              (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _own (tptr tschar)) :: nil))
          (Sreturn (Some (Etempvar _r tint))))))))
|}.

Definition f_three_ways := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_a, (tptr tschar)) :: (_c, (tptr tschar)) ::
               (_t'2, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 4) tint) :: nil))
    (Sset _a (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _a (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _pick (Tfunction
                        (tint :: (tptr tschar) :: (tptr tschar) ::
                         (tptr tschar) :: nil) (tptr tschar) cc_default))
          ((Etempvar _n tint) :: (Evar ___stringlit_4 (tarray tschar 2)) ::
           (Etempvar _a (tptr tschar)) ::
           (Evar ___stringlit_9 (tarray tschar 2)) :: nil))
        (Sset _c (Etempvar _t'2 (tptr tschar))))
      (Ssequence
        (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                       (Econst_int (Int.repr 0) tint) tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _a (tptr tschar)) :: nil))
          (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                         (Econst_int (Int.repr 1) tint) tint)
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _c (tptr tschar)) :: nil))
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _a (tptr tschar)) :: nil))))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_another_order := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_a, (tptr tschar)) :: (_c, (tptr tschar)) ::
               (_t'2, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 4) tint) :: nil))
    (Sset _a (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _a (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _pick (Tfunction
                        (tint :: (tptr tschar) :: (tptr tschar) ::
                         (tptr tschar) :: nil) (tptr tschar) cc_default))
          ((Etempvar _n tint) :: (Evar ___stringlit_4 (tarray tschar 2)) ::
           (Etempvar _a (tptr tschar)) ::
           (Evar ___stringlit_9 (tarray tschar 2)) :: nil))
        (Sset _c (Etempvar _t'2 (tptr tschar))))
      (Ssequence
        (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                       (Econst_int (Int.repr 1) tint) tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _c (tptr tschar)) :: nil))
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _a (tptr tschar)) :: nil)))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_may_be_text := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_a, (tptr tschar)) :: (_c, (tptr tschar)) ::
               (_t'2, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 4) tint) :: nil))
    (Sset _a (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _either (Tfunction ((tptr tschar) :: (tptr tschar) :: nil)
                        (tptr tschar) cc_default))
        ((Etempvar _a (tptr tschar)) ::
         (Evar ___stringlit_4 (tarray tschar 2)) :: nil))
      (Sset _c (Etempvar _t'2 (tptr tschar))))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _c (tptr tschar)) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_other_question := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_a, (tptr tschar)) :: (_c, (tptr tschar)) ::
               (_t'2, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 4) tint) :: nil))
    (Sset _a (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _a (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _when (Tfunction
                        (tint :: (tptr tschar) :: (tptr tschar) :: nil)
                        (tptr tschar) cc_default))
          ((Etempvar _n tint) :: (Etempvar _a (tptr tschar)) ::
           (Evar ___stringlit_4 (tarray tschar 2)) :: nil))
        (Sset _c (Etempvar _t'2 (tptr tschar))))
      (Ssequence
        (Sifthenelse (Ebinop Olt (Etempvar _n tint)
                       (Econst_int (Int.repr 0) tint) tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _c (tptr tschar)) :: nil))
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _a (tptr tschar)) :: nil)))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_changed_between := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_a, (tptr tschar)) :: (_c, (tptr tschar)) ::
               (_t'2, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 4) tint) :: nil))
    (Sset _a (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _a (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _when (Tfunction
                        (tint :: (tptr tschar) :: (tptr tschar) :: nil)
                        (tptr tschar) cc_default))
          ((Etempvar _n tint) :: (Etempvar _a (tptr tschar)) ::
           (Evar ___stringlit_4 (tarray tschar 2)) :: nil))
        (Sset _c (Etempvar _t'2 (tptr tschar))))
      (Ssequence
        (Sset _n
          (Ebinop Oadd (Etempvar _n tint) (Econst_int (Int.repr 1) tint)
            tint))
        (Ssequence
          (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                         (Econst_int (Int.repr 0) tint) tint)
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _c (tptr tschar)) :: nil))
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _a (tptr tschar)) :: nil)))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_lost_if_not := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_a, (tptr tschar)) :: (_c, (tptr tschar)) ::
               (_t'2, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 4) tint) :: nil))
    (Sset _a (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _a (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _when (Tfunction
                        (tint :: (tptr tschar) :: (tptr tschar) :: nil)
                        (tptr tschar) cc_default))
          ((Etempvar _n tint) :: (Etempvar _a (tptr tschar)) ::
           (Evar ___stringlit_4 (tarray tschar 2)) :: nil))
        (Sset _c (Etempvar _t'2 (tptr tschar))))
      (Ssequence
        (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                       (Econst_int (Int.repr 0) tint) tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _c (tptr tschar)) :: nil))
          Sskip)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_used_after := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_a, (tptr tschar)) :: (_b, (tptr tschar)) ::
               (_c, (tptr tschar)) :: (_r, tint) :: (_t'3, (tptr tschar)) ::
               (_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _a (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _a (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 8) tint) :: nil))
        (Sset _b (Etempvar _t'2 (tptr tvoid))))
      (Ssequence
        (Sifthenelse (Eunop Onotbool (Etempvar _b (tptr tschar)) tint)
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _a (tptr tschar)) :: nil))
            (Sreturn (Some (Econst_int (Int.repr 1) tint))))
          Sskip)
        (Ssequence
          (Scall None
            (Evar _strcpy (Tfunction ((tptr tschar) :: (tptr tschar) :: nil)
                            (tptr tschar) cc_default))
            ((Etempvar _a (tptr tschar)) ::
             (Evar ___stringlit_3 (tarray tschar 6)) :: nil))
          (Ssequence
            (Scall None
              (Evar _strcpy (Tfunction
                              ((tptr tschar) :: (tptr tschar) :: nil)
                              (tptr tschar) cc_default))
              ((Etempvar _b (tptr tschar)) ::
               (Evar ___stringlit_2 (tarray tschar 4)) :: nil))
            (Ssequence
              (Ssequence
                (Scall (Some _t'3)
                  (Evar _longer (Tfunction
                                  ((tptr tschar) :: (tptr tschar) :: nil)
                                  (tptr tschar) cc_default))
                  ((Etempvar _a (tptr tschar)) ::
                   (Etempvar _b (tptr tschar)) :: nil))
                (Sset _c (Etempvar _t'3 (tptr tschar))))
              (Ssequence
                (Scall None
                  (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                cc_default))
                  ((Etempvar _a (tptr tschar)) :: nil))
                (Ssequence
                  (Sset _r
                    (Ederef
                      (Ebinop Oadd (Etempvar _c (tptr tschar))
                        (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar))
                  (Ssequence
                    (Scall None
                      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                    cc_default))
                      ((Etempvar _b (tptr tschar)) :: nil))
                    (Sreturn (Some (Etempvar _r tint)))))))))))))
|}.

Definition f_other_used_after := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_a, (tptr tschar)) :: (_c, (tptr tschar)) ::
               (_t'2, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _a (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _a (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _strcpy (Tfunction ((tptr tschar) :: (tptr tschar) :: nil)
                        (tptr tschar) cc_default))
        ((Etempvar _a (tptr tschar)) ::
         (Evar ___stringlit_6 (tarray tschar 5)) :: nil))
      (Ssequence
        (Ssequence
          (Scall (Some _t'2)
            (Evar _longer (Tfunction ((tptr tschar) :: (tptr tschar) :: nil)
                            (tptr tschar) cc_default))
            ((Evar ___stringlit_4 (tarray tschar 2)) ::
             (Etempvar _a (tptr tschar)) :: nil))
          (Sset _c (Etempvar _t'2 (tptr tschar))))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _a (tptr tschar)) :: nil))
          (Sreturn (Some (Ederef
                           (Ebinop Oadd (Etempvar _c (tptr tschar))
                             (Econst_int (Int.repr 0) tint) (tptr tschar))
                           tschar))))))))
|}.

Definition f_released_twice := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_a, (tptr tschar)) :: (_b, (tptr tschar)) ::
               (_c, (tptr tschar)) :: (_t'3, (tptr tschar)) ::
               (_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 4) tint) :: nil))
    (Sset _a (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 4) tint) :: nil))
      (Sset _b (Etempvar _t'2 (tptr tvoid))))
    (Ssequence
      (Ssequence
        (Scall (Some _t'3)
          (Evar _checked (Tfunction
                           (tint :: (tptr tschar) :: (tptr tschar) :: nil)
                           (tptr tschar) cc_default))
          ((Etempvar _n tint) :: (Etempvar _a (tptr tschar)) ::
           (Etempvar _b (tptr tschar)) :: nil))
        (Sset _c (Etempvar _t'3 (tptr tschar))))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _c (tptr tschar)) :: nil))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _a (tptr tschar)) :: nil))
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _b (tptr tschar)) :: nil))
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))
|}.

Definition f_releases_text := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_a, (tptr tschar)) :: (_c, (tptr tschar)) ::
               (_t'2, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 4) tint) :: nil))
    (Sset _a (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _a (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _pick (Tfunction
                        (tint :: (tptr tschar) :: (tptr tschar) ::
                         (tptr tschar) :: nil) (tptr tschar) cc_default))
          ((Etempvar _n tint) :: (Etempvar _a (tptr tschar)) ::
           (Etempvar _a (tptr tschar)) ::
           (Evar ___stringlit_4 (tarray tschar 2)) :: nil))
        (Sset _c (Etempvar _t'2 (tptr tschar))))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _c (tptr tschar)) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_given_after := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_a, (tptr tschar)) :: (_c, (tptr tschar)) ::
               (_t'2, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _a (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _a (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sassign
        (Ederef
          (Ebinop Oadd (Etempvar _a (tptr tschar))
            (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
        (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _a (tptr tschar)) :: nil))
        (Ssequence
          (Ssequence
            (Scall (Some _t'2)
              (Evar _longer (Tfunction
                              ((tptr tschar) :: (tptr tschar) :: nil)
                              (tptr tschar) cc_default))
              ((Etempvar _a (tptr tschar)) ::
               (Evar ___stringlit_4 (tarray tschar 2)) :: nil))
            (Sset _c (Etempvar _t'2 (tptr tschar))))
          (Sreturn (Some (Ebinop Oeq (Etempvar _c (tptr tschar))
                           (Ecast (Econst_int (Int.repr 0) tint)
                             (tptr tvoid)) tint))))))))
|}.

Definition f_one_is_lost := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_a, (tptr tschar)) :: (_b, (tptr tschar)) ::
               (_c, (tptr tschar)) :: (_t'3, (tptr tschar)) ::
               (_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 4) tint) :: nil))
    (Sset _a (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _a (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 4) tint) :: nil))
        (Sset _b (Etempvar _t'2 (tptr tvoid))))
      (Ssequence
        (Sifthenelse (Eunop Onotbool (Etempvar _b (tptr tschar)) tint)
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _a (tptr tschar)) :: nil))
            (Sreturn (Some (Econst_int (Int.repr 1) tint))))
          Sskip)
        (Ssequence
          (Ssequence
            (Scall (Some _t'3)
              (Evar _checked (Tfunction
                               (tint :: (tptr tschar) :: (tptr tschar) ::
                                nil) (tptr tschar) cc_default))
              ((Ebinop Oadd (Econst_int (Int.repr 1) tint) (Etempvar _n tint)
                 tint) :: (Etempvar _a (tptr tschar)) ::
               (Etempvar _b (tptr tschar)) :: nil))
            (Sset _c (Etempvar _t'3 (tptr tschar))))
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _c (tptr tschar)) :: nil))
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))
|}.

Definition f_skipped := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr tschar)) :: (_q, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Oeq (Ederef (Etempvar _p (tptr tschar)) tschar)
                 (Econst_int (Int.repr 32) tint) tint)
    (Sreturn (Some (Ebinop Oadd (Etempvar _p (tptr tschar))
                     (Econst_int (Int.repr 1) tint) (tptr tschar))))
    Sskip)
  (Sreturn (Some (Etempvar _q (tptr tschar)))))
|}.

Definition f_keeps := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_slot, (tptr (tptr tschar))) :: (_p, (tptr tschar)) ::
                (_q, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Ederef (Etempvar _slot (tptr (tptr tschar))) (tptr tschar))
    (Etempvar _p (tptr tschar)))
  (Ssequence
    (Sifthenelse (Etempvar _p (tptr tschar))
      (Sset _t'1 (Ecast (Etempvar _p (tptr tschar)) (tptr tschar)))
      (Sset _t'1 (Ecast (Etempvar _q (tptr tschar)) (tptr tschar))))
    (Sreturn (Some (Etempvar _t'1 (tptr tschar))))))
|}.

Definition f_main := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _with_default (Tfunction ((tptr tschar) :: nil) tint cc_default))
      ((Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) :: nil))
    (Ssequence
      (Scall None (Evar _longer_of_two (Tfunction nil tint cc_default)) nil)
      (Ssequence
        (Scall None (Evar _one_is_not_new (Tfunction nil tint cc_default))
          nil)
        (Ssequence
          (Scall None (Evar _the_same_twice (Tfunction nil tint cc_default))
            nil)
          (Ssequence
            (Scall None
              (Evar _one_of_three (Tfunction (tint :: nil) tint cc_default))
              ((Econst_int (Int.repr 2) tint) :: nil))
            (Ssequence
              (Scall None
                (Evar _or_nothing (Tfunction (tint :: nil) tint cc_default))
                ((Econst_int (Int.repr 0) tint) :: nil))
              (Ssequence
                (Scall None (Evar _nodes (Tfunction nil tint cc_default))
                  nil)
                (Ssequence
                  (Scall None
                    (Evar _compared (Tfunction nil tint cc_default)) nil)
                  (Ssequence
                    (Scall None
                      (Evar _unused (Tfunction nil tint cc_default)) nil)
                    (Ssequence
                      (Scall None
                        (Evar _in_a_loop (Tfunction nil tint cc_default))
                        nil)
                      (Ssequence
                        (Scall None
                          (Evar _not_null (Tfunction nil tint cc_default))
                          nil)
                        (Ssequence
                          (Scall None
                            (Evar _first_null (Tfunction nil tint cc_default))
                            nil)
                          (Ssequence
                            (Scall None
                              (Evar _asks_again (Tfunction (tint :: nil) tint
                                                  cc_default))
                              ((Econst_int (Int.repr 0) tint) :: nil))
                            (Ssequence
                              (Scall None
                                (Evar _asks_again (Tfunction (tint :: nil)
                                                    tint cc_default))
                                ((Econst_int (Int.repr 1) tint) :: nil))
                              (Ssequence
                                (Scall None
                                  (Evar _with_constants (Tfunction nil tint
                                                          cc_default)) nil)
                                (Ssequence
                                  (Scall None
                                    (Evar _own_name (Tfunction
                                                      ((tptr tschar) :: nil)
                                                      tint cc_default))
                                    ((Ecast (Econst_int (Int.repr 0) tint)
                                       (tptr tvoid)) :: nil))
                                  (Ssequence
                                    (Scall None
                                      (Evar _own_name (Tfunction
                                                        ((tptr tschar) ::
                                                         nil) tint
                                                        cc_default))
                                      ((Evar ___stringlit_10 (tarray tschar 3)) ::
                                       nil))
                                    (Ssequence
                                      (Scall None
                                        (Evar _three_ways (Tfunction
                                                            (tint :: nil)
                                                            tint cc_default))
                                        ((Econst_int (Int.repr 0) tint) ::
                                         nil))
                                      (Ssequence
                                        (Scall None
                                          (Evar _three_ways (Tfunction
                                                              (tint :: nil)
                                                              tint
                                                              cc_default))
                                          ((Econst_int (Int.repr 1) tint) ::
                                           nil))
                                        (Ssequence
                                          (Scall None
                                            (Evar _another_order (Tfunction
                                                                   (tint ::
                                                                    nil) tint
                                                                   cc_default))
                                            ((Econst_int (Int.repr 0) tint) ::
                                             nil))
                                          (Ssequence
                                            (Scall None
                                              (Evar _another_order (Tfunction
                                                                    (tint ::
                                                                    nil) tint
                                                                    cc_default))
                                              ((Econst_int (Int.repr 1) tint) ::
                                               nil))
                                            (Ssequence
                                              (Scall None
                                                (Evar _another_order 
                                                (Tfunction (tint :: nil) tint
                                                  cc_default))
                                                ((Econst_int (Int.repr 2) tint) ::
                                                 nil))
                                              (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))))))))))))))))))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition composites : list composite_definition :=
(Composite _node Struct
   (Member_plain _key tint ::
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
     cc_default)) :: (___stringlit_8, Gvar v___stringlit_8) ::
 (___stringlit_4, Gvar v___stringlit_4) ::
 (___stringlit_9, Gvar v___stringlit_9) ::
 (___stringlit_3, Gvar v___stringlit_3) ::
 (___stringlit_2, Gvar v___stringlit_2) ::
 (___stringlit_6, Gvar v___stringlit_6) ::
 (___stringlit_5, Gvar v___stringlit_5) ::
 (___stringlit_10, Gvar v___stringlit_10) ::
 (___stringlit_7, Gvar v___stringlit_7) ::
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
 (_malloc, Gfun(External EF_malloc (tulong :: nil) (tptr tvoid) cc_default)) ::
 (_free, Gfun(External EF_free ((tptr tvoid) :: nil) tvoid cc_default)) ::
 (_strcpy,
   Gfun(External (EF_external "strcpy"
                   (mksignature (AST.Xptr :: AST.Xptr :: nil) AST.Xptr
                     cc_default)) ((tptr tschar) :: (tptr tschar) :: nil)
     (tptr tschar) cc_default)) ::
 (_strlen,
   Gfun(External (EF_external "strlen"
                   (mksignature (AST.Xptr :: nil) AST.Xlong cc_default))
     ((tptr tschar) :: nil) tulong cc_default)) ::
 (_either, Gfun(Internal f_either)) :: (_longer, Gfun(Internal f_longer)) ::
 (_pick, Gfun(Internal f_pick)) :: (_checked, Gfun(Internal f_checked)) ::
 (_smaller, Gfun(Internal f_smaller)) ::
 (_before, Gfun(Internal f_before)) ::
 (_with_default, Gfun(Internal f_with_default)) ::
 (_longer_of_two, Gfun(Internal f_longer_of_two)) ::
 (_one_is_not_new, Gfun(Internal f_one_is_not_new)) ::
 (_the_same_twice, Gfun(Internal f_the_same_twice)) ::
 (_one_of_three, Gfun(Internal f_one_of_three)) ::
 (_or_nothing, Gfun(Internal f_or_nothing)) ::
 (_nodes, Gfun(Internal f_nodes)) ::
 (_compared, Gfun(Internal f_compared)) ::
 (_unused, Gfun(Internal f_unused)) :: (_start, Gvar v_start) ::
 (_in_a_loop, Gfun(Internal f_in_a_loop)) ::
 (_when, Gfun(Internal f_when)) :: (_not_null, Gfun(Internal f_not_null)) ::
 (_first_null, Gfun(Internal f_first_null)) ::
 (_asks_again, Gfun(Internal f_asks_again)) ::
 (_with_constants, Gfun(Internal f_with_constants)) ::
 (_own_name, Gfun(Internal f_own_name)) ::
 (_three_ways, Gfun(Internal f_three_ways)) ::
 (_another_order, Gfun(Internal f_another_order)) ::
 (_may_be_text, Gfun(Internal f_may_be_text)) ::
 (_other_question, Gfun(Internal f_other_question)) ::
 (_changed_between, Gfun(Internal f_changed_between)) ::
 (_lost_if_not, Gfun(Internal f_lost_if_not)) ::
 (_used_after, Gfun(Internal f_used_after)) ::
 (_other_used_after, Gfun(Internal f_other_used_after)) ::
 (_released_twice, Gfun(Internal f_released_twice)) ::
 (_releases_text, Gfun(Internal f_releases_text)) ::
 (_given_after, Gfun(Internal f_given_after)) ::
 (_one_is_lost, Gfun(Internal f_one_is_lost)) ::
 (_skipped, Gfun(Internal f_skipped)) :: (_keeps, Gfun(Internal f_keeps)) ::
 (_main, Gfun(Internal f_main)) :: nil).

Definition public_idents : list ident :=
(_main :: _keeps :: _skipped :: _one_is_lost :: _given_after ::
 _releases_text :: _released_twice :: _other_used_after :: _used_after ::
 _lost_if_not :: _changed_between :: _other_question :: _may_be_text ::
 _another_order :: _three_ways :: _own_name :: _with_constants ::
 _asks_again :: _first_null :: _not_null :: _when :: _in_a_loop :: _unused ::
 _compared :: _nodes :: _or_nothing :: _one_of_three :: _the_same_twice ::
 _one_is_not_new :: _longer_of_two :: _with_default :: _before :: _smaller ::
 _checked :: _pick :: _longer :: _either :: _strlen :: _strcpy :: _free ::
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


