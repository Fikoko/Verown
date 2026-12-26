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
  Definition source_file := "attempts.c".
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
Definition _a : ident := $"a".
Definition _abort : ident := $"abort".
Definition _adder : ident := $"adder".
Definition _b : ident := $"b".
Definition _bad_after_list : ident := $"bad_after_list".
Definition _bad_changed : ident := $"bad_changed".
Definition _bad_free_always : ident := $"bad_free_always".
Definition _bad_free_if_taken : ident := $"bad_free_if_taken".
Definition _bad_loop : ident := $"bad_loop".
Definition _bad_other_name : ident := $"bad_other_name".
Definition _bad_use_after_free : ident := $"bad_use_after_free".
Definition _bad_zero : ident := $"bad_zero".
Definition _choice : ident := $"choice".
Definition _fail : ident := $"fail".
Definition _free : ident := $"free".
Definition _give : ident := $"give".
Definition _h : ident := $"h".
Definition _holder : ident := $"holder".
Definition _i : ident := $"i".
Definition _item : ident := $"item".
Definition _item_free : ident := $"item_free".
Definition _item_new : ident := $"item_new".
Definition _items : ident := $"items".
Definition _k : ident := $"k".
Definition _l : ident := $"l".
Definition _l2 : ident := $"l2".
Definition _leak_early : ident := $"leak_early".
Definition _leak_ignored : ident := $"leak_ignored".
Definition _leak_wrong_test : ident := $"leak_wrong_test".
Definition _len : ident := $"len".
Definition _list : ident := $"list".
Definition _list_add : ident := $"list_add".
Definition _list_add_two : ident := $"list_add_two".
Definition _list_append : ident := $"list_append".
Definition _list_free : ident := $"list_free".
Definition _list_new : ident := $"list_new".
Definition _list_put : ident := $"list_put".
Definition _m : ident := $"m".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _n : ident := $"n".
Definition _ok : ident := $"ok".
Definition _ok_cleanup : ident := $"ok_cleanup".
Definition _ok_free_if_not : ident := $"ok_free_if_not".
Definition _ok_later : ident := $"ok_later".
Definition _ok_loop : ident := $"ok_loop".
Definition _ok_result : ident := $"ok_result".
Definition _ok_try_again : ident := $"ok_try_again".
Definition _ok_two : ident := $"ok_two".
Definition _ok_use_after : ident := $"ok_use_after".
Definition _ok_wrapper : ident := $"ok_wrapper".
Definition _ok_zero : ident := $"ok_zero".
Definition _r : ident := $"r".
Definition _rc : ident := $"rc".
Definition _strict_compare : ident := $"strict_compare".
Definition _strict_field : ident := $"strict_field".
Definition _strict_pointer : ident := $"strict_pointer".
Definition _strict_sign : ident := $"strict_sign".
Definition _v : ident := $"v".
Definition _value : ident := $"value".
Definition _t'1 : ident := 128%positive.
Definition _t'10 : ident := 137%positive.
Definition _t'11 : ident := 138%positive.
Definition _t'12 : ident := 139%positive.
Definition _t'13 : ident := 140%positive.
Definition _t'14 : ident := 141%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.
Definition _t'4 : ident := 131%positive.
Definition _t'5 : ident := 132%positive.
Definition _t'6 : ident := 133%positive.
Definition _t'7 : ident := 134%positive.
Definition _t'8 : ident := 135%positive.
Definition _t'9 : ident := 136%positive.

Definition v_choice := {|
  gvar_info := tint;
  gvar_init := (Init_space 4 :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition f_list_new := {|
  fn_return := (tptr (Tstruct _list noattr));
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Esizeof (Tstruct _list noattr) tulong) :: nil))
    (Sset _l (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _l (tptr (Tstruct _list noattr)))
                   tint)
      (Scall None (Evar _abort (Tfunction nil tvoid cc_default)) nil)
      Sskip)
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _l (tptr (Tstruct _list noattr)))
            (Tstruct _list noattr)) _len tulong)
        (Econst_int (Int.repr 0) tint))
      (Sreturn (Some (Etempvar _l (tptr (Tstruct _list noattr))))))))
|}.

Definition f_item_new := {|
  fn_return := (tptr (Tstruct _item noattr));
  fn_callconv := cc_default;
  fn_params := ((_value, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_n, (tptr (Tstruct _item noattr))) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Esizeof (Tstruct _item noattr) tulong) :: nil))
    (Sset _n (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _n (tptr (Tstruct _item noattr)))
                   tint)
      (Scall None (Evar _abort (Tfunction nil tvoid cc_default)) nil)
      Sskip)
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
            (Tstruct _item noattr)) _value tint) (Etempvar _value tint))
      (Sreturn (Some (Etempvar _n (tptr (Tstruct _item noattr))))))))
|}.

Definition f_item_free := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, (tptr (Tstruct _item noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
  ((Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
|}.

Definition f_list_free := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_l, (tptr (Tstruct _list noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_i, tulong) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Sset _i (Ecast (Econst_int (Int.repr 0) tint) tulong))
    (Sloop
      (Ssequence
        (Sifthenelse (Ebinop Olt (Etempvar _i tulong)
                       (Efield
                         (Ederef (Etempvar _l (tptr (Tstruct _list noattr)))
                           (Tstruct _list noattr)) _len tulong) tint)
          Sskip
          Sbreak)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Ederef
             (Ebinop Oadd
               (Efield
                 (Ederef (Etempvar _l (tptr (Tstruct _list noattr)))
                   (Tstruct _list noattr)) _items
                 (tarray (tptr (Tstruct _item noattr)) 4))
               (Etempvar _i tulong) (tptr (tptr (Tstruct _item noattr))))
             (tptr (Tstruct _item noattr))) :: nil)))
      (Sset _i
        (Ebinop Oadd (Etempvar _i tulong) (Econst_int (Int.repr 1) tint)
          tulong))))
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil)))
|}.

Definition f_list_add := {|
  fn_return := tbool;
  fn_callconv := cc_default;
  fn_params := ((_l, (tptr (Tstruct _list noattr))) ::
                (_n, (tptr (Tstruct _item noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'2, tulong) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Sifthenelse (Ebinop Oeq
                   (Efield
                     (Ederef (Etempvar _l (tptr (Tstruct _list noattr)))
                       (Tstruct _list noattr)) _len tulong)
                   (Econst_int (Int.repr 4) tint) tint)
      (Sset _t'1 (Econst_int (Int.repr 1) tint))
      (Sset _t'1
        (Ecast
          (Ebinop Olt (Evar _choice tint) (Econst_int (Int.repr 0) tint)
            tint) tbool)))
    (Sifthenelse (Etempvar _t'1 tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip))
  (Ssequence
    (Ssequence
      (Ssequence
        (Sset _t'2
          (Efield
            (Ederef (Etempvar _l (tptr (Tstruct _list noattr)))
              (Tstruct _list noattr)) _len tulong))
        (Sassign
          (Efield
            (Ederef (Etempvar _l (tptr (Tstruct _list noattr)))
              (Tstruct _list noattr)) _len tulong)
          (Ebinop Oadd (Etempvar _t'2 tulong) (Econst_int (Int.repr 1) tint)
            tulong)))
      (Sassign
        (Ederef
          (Ebinop Oadd
            (Efield
              (Ederef (Etempvar _l (tptr (Tstruct _list noattr)))
                (Tstruct _list noattr)) _items
              (tarray (tptr (Tstruct _item noattr)) 4))
            (Etempvar _t'2 tulong) (tptr (tptr (Tstruct _item noattr))))
          (tptr (Tstruct _item noattr)))
        (Etempvar _n (tptr (Tstruct _item noattr)))))
    (Sreturn (Some (Econst_int (Int.repr 1) tint)))))
|}.

Definition f_list_put := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, (tptr (Tstruct _item noattr))) ::
                (_l, (tptr (Tstruct _list noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'2, tint) :: (_t'1, tbool) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _list_add (Tfunction
                        ((tptr (Tstruct _list noattr)) ::
                         (tptr (Tstruct _item noattr)) :: nil) tbool
                        cc_default))
      ((Etempvar _l (tptr (Tstruct _list noattr))) ::
       (Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
    (Sifthenelse (Etempvar _t'1 tbool)
      (Sset _t'2 (Ecast (Econst_int (Int.repr 0) tint) tint))
      (Sset _t'2
        (Ecast (Eunop Oneg (Econst_int (Int.repr 1) tint) tint) tint))))
  (Sreturn (Some (Etempvar _t'2 tint))))
|}.

Definition f_list_add_two := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_l, (tptr (Tstruct _list noattr))) ::
                (_a, (tptr (Tstruct _item noattr))) ::
                (_b, (tptr (Tstruct _item noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'3, tulong) :: (_t'2, tulong) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Sifthenelse (Ebinop Ogt
                   (Efield
                     (Ederef (Etempvar _l (tptr (Tstruct _list noattr)))
                       (Tstruct _list noattr)) _len tulong)
                   (Econst_int (Int.repr 2) tint) tint)
      (Sset _t'1 (Econst_int (Int.repr 1) tint))
      (Sset _t'1
        (Ecast
          (Ebinop Olt (Evar _choice tint) (Econst_int (Int.repr 0) tint)
            tint) tbool)))
    (Sifthenelse (Etempvar _t'1 tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip))
  (Ssequence
    (Ssequence
      (Ssequence
        (Sset _t'2
          (Efield
            (Ederef (Etempvar _l (tptr (Tstruct _list noattr)))
              (Tstruct _list noattr)) _len tulong))
        (Sassign
          (Efield
            (Ederef (Etempvar _l (tptr (Tstruct _list noattr)))
              (Tstruct _list noattr)) _len tulong)
          (Ebinop Oadd (Etempvar _t'2 tulong) (Econst_int (Int.repr 1) tint)
            tulong)))
      (Sassign
        (Ederef
          (Ebinop Oadd
            (Efield
              (Ederef (Etempvar _l (tptr (Tstruct _list noattr)))
                (Tstruct _list noattr)) _items
              (tarray (tptr (Tstruct _item noattr)) 4))
            (Etempvar _t'2 tulong) (tptr (tptr (Tstruct _item noattr))))
          (tptr (Tstruct _item noattr)))
        (Etempvar _a (tptr (Tstruct _item noattr)))))
    (Ssequence
      (Ssequence
        (Ssequence
          (Sset _t'3
            (Efield
              (Ederef (Etempvar _l (tptr (Tstruct _list noattr)))
                (Tstruct _list noattr)) _len tulong))
          (Sassign
            (Efield
              (Ederef (Etempvar _l (tptr (Tstruct _list noattr)))
                (Tstruct _list noattr)) _len tulong)
            (Ebinop Oadd (Etempvar _t'3 tulong)
              (Econst_int (Int.repr 1) tint) tulong)))
        (Sassign
          (Ederef
            (Ebinop Oadd
              (Efield
                (Ederef (Etempvar _l (tptr (Tstruct _list noattr)))
                  (Tstruct _list noattr)) _items
                (tarray (tptr (Tstruct _item noattr)) 4))
              (Etempvar _t'3 tulong) (tptr (tptr (Tstruct _item noattr))))
            (tptr (Tstruct _item noattr)))
          (Etempvar _b (tptr (Tstruct _item noattr)))))
      (Sreturn (Some (Econst_int (Int.repr 1) tint))))))
|}.

Definition f_list_append := {|
  fn_return := tbool;
  fn_callconv := cc_default;
  fn_params := ((_l, (tptr (Tstruct _list noattr))) ::
                (_n, (tptr (Tstruct _item noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, tbool) :: nil);
  fn_body :=
(Ssequence
  (Scall (Some _t'1)
    (Evar _list_add (Tfunction
                      ((tptr (Tstruct _list noattr)) ::
                       (tptr (Tstruct _item noattr)) :: nil) tbool
                      cc_default))
    ((Etempvar _l (tptr (Tstruct _list noattr))) ::
     (Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
  (Sreturn (Some (Etempvar _t'1 tbool))))
|}.

Definition f_ok_free_if_not := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) ::
               (_n, (tptr (Tstruct _item noattr))) :: (_t'3, tbool) ::
               (_t'2, (tptr (Tstruct _item noattr))) ::
               (_t'1, (tptr (Tstruct _list noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _list_new (Tfunction nil (tptr (Tstruct _list noattr))
                        cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _item_new (Tfunction (tint :: nil)
                          (tptr (Tstruct _item noattr)) cc_default))
        ((Econst_int (Int.repr 1) tint) :: nil))
      (Sset _n (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
    (Ssequence
      (Ssequence
        (Scall (Some _t'3)
          (Evar _list_add (Tfunction
                            ((tptr (Tstruct _list noattr)) ::
                             (tptr (Tstruct _item noattr)) :: nil) tbool
                            cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) ::
           (Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
        (Sifthenelse (Eunop Onotbool (Etempvar _t'3 tbool) tint)
          (Scall None
            (Evar _item_free (Tfunction
                               ((tptr (Tstruct _item noattr)) :: nil) tvoid
                               cc_default))
            ((Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
          Sskip))
      (Ssequence
        (Scall None
          (Evar _list_free (Tfunction ((tptr (Tstruct _list noattr)) :: nil)
                             tvoid cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_ok_use_after := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) ::
               (_n, (tptr (Tstruct _item noattr))) :: (_v, tint) ::
               (_t'3, tbool) :: (_t'2, (tptr (Tstruct _item noattr))) ::
               (_t'1, (tptr (Tstruct _list noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _list_new (Tfunction nil (tptr (Tstruct _list noattr))
                        cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _item_new (Tfunction (tint :: nil)
                          (tptr (Tstruct _item noattr)) cc_default))
        ((Econst_int (Int.repr 1) tint) :: nil))
      (Sset _n (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
    (Ssequence
      (Sset _v (Econst_int (Int.repr 1) tint))
      (Ssequence
        (Ssequence
          (Scall (Some _t'3)
            (Evar _list_add (Tfunction
                              ((tptr (Tstruct _list noattr)) ::
                               (tptr (Tstruct _item noattr)) :: nil) tbool
                              cc_default))
            ((Etempvar _l (tptr (Tstruct _list noattr))) ::
             (Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
          (Sifthenelse (Etempvar _t'3 tbool)
            (Ssequence
              (Sassign
                (Efield
                  (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
                    (Tstruct _item noattr)) _value tint)
                (Econst_int (Int.repr 2) tint))
              (Sset _v
                (Efield
                  (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
                    (Tstruct _item noattr)) _value tint)))
            (Ssequence
              (Sset _v
                (Efield
                  (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
                    (Tstruct _item noattr)) _value tint))
              (Scall None
                (Evar _item_free (Tfunction
                                   ((tptr (Tstruct _item noattr)) :: nil)
                                   tvoid cc_default))
                ((Etempvar _n (tptr (Tstruct _item noattr))) :: nil)))))
        (Ssequence
          (Scall None
            (Evar _list_free (Tfunction
                               ((tptr (Tstruct _list noattr)) :: nil) tvoid
                               cc_default))
            ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
          (Sreturn (Some (Etempvar _v tint))))))))
|}.

Definition f_ok_zero := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) ::
               (_n, (tptr (Tstruct _item noattr))) :: (_t'3, tint) ::
               (_t'2, (tptr (Tstruct _item noattr))) ::
               (_t'1, (tptr (Tstruct _list noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _list_new (Tfunction nil (tptr (Tstruct _list noattr))
                        cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _item_new (Tfunction (tint :: nil)
                          (tptr (Tstruct _item noattr)) cc_default))
        ((Econst_int (Int.repr 1) tint) :: nil))
      (Sset _n (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
    (Ssequence
      (Ssequence
        (Scall (Some _t'3)
          (Evar _list_put (Tfunction
                            ((tptr (Tstruct _item noattr)) ::
                             (tptr (Tstruct _list noattr)) :: nil) tint
                            cc_default))
          ((Etempvar _n (tptr (Tstruct _item noattr))) ::
           (Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
        (Sifthenelse (Ebinop One (Etempvar _t'3 tint)
                       (Econst_int (Int.repr 0) tint) tint)
          (Ssequence
            (Scall None
              (Evar _item_free (Tfunction
                                 ((tptr (Tstruct _item noattr)) :: nil) tvoid
                                 cc_default))
              ((Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
            (Ssequence
              (Scall None
                (Evar _list_free (Tfunction
                                   ((tptr (Tstruct _list noattr)) :: nil)
                                   tvoid cc_default))
                ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
              (Sreturn (Some (Econst_int (Int.repr 1) tint)))))
          Sskip))
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
              (Tstruct _item noattr)) _value tint)
          (Econst_int (Int.repr 2) tint))
        (Ssequence
          (Scall None
            (Evar _list_free (Tfunction
                               ((tptr (Tstruct _list noattr)) :: nil) tvoid
                               cc_default))
            ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_ok_later := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) ::
               (_n, (tptr (Tstruct _item noattr))) :: (_ok, tbool) ::
               (_t'3, tbool) :: (_t'2, (tptr (Tstruct _item noattr))) ::
               (_t'1, (tptr (Tstruct _list noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _list_new (Tfunction nil (tptr (Tstruct _list noattr))
                        cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _item_new (Tfunction (tint :: nil)
                          (tptr (Tstruct _item noattr)) cc_default))
        ((Econst_int (Int.repr 1) tint) :: nil))
      (Sset _n (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
    (Ssequence
      (Ssequence
        (Scall (Some _t'3)
          (Evar _list_add (Tfunction
                            ((tptr (Tstruct _list noattr)) ::
                             (tptr (Tstruct _item noattr)) :: nil) tbool
                            cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) ::
           (Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
        (Sset _ok (Ecast (Etempvar _t'3 tbool) tbool)))
      (Ssequence
        (Sassign (Evar _choice tint)
          (Ebinop Oadd (Evar _choice tint) (Econst_int (Int.repr 1) tint)
            tint))
        (Ssequence
          (Sifthenelse (Eunop Onotbool (Etempvar _ok tbool) tint)
            (Sassign (Evar _choice tint)
              (Ebinop Osub (Evar _choice tint) (Econst_int (Int.repr 1) tint)
                tint))
            Sskip)
          (Ssequence
            (Sifthenelse (Ebinop Oeq (Etempvar _ok tbool)
                           (Econst_int (Int.repr 0) tint) tint)
              (Scall None
                (Evar _item_free (Tfunction
                                   ((tptr (Tstruct _item noattr)) :: nil)
                                   tvoid cc_default))
                ((Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
              Sskip)
            (Ssequence
              (Sifthenelse (Etempvar _ok tbool)
                (Sassign
                  (Efield
                    (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
                      (Tstruct _item noattr)) _value tint)
                  (Econst_int (Int.repr 2) tint))
                Sskip)
              (Ssequence
                (Scall None
                  (Evar _list_free (Tfunction
                                     ((tptr (Tstruct _list noattr)) :: nil)
                                     tvoid cc_default))
                  ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
                (Sreturn (Some (Etempvar _ok tbool)))))))))))
|}.

Definition f_ok_result := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) ::
               (_n, (tptr (Tstruct _item noattr))) :: (_rc, tint) ::
               (_t'5, tint) :: (_t'4, tbool) :: (_t'3, tint) ::
               (_t'2, (tptr (Tstruct _item noattr))) ::
               (_t'1, (tptr (Tstruct _list noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _list_new (Tfunction nil (tptr (Tstruct _list noattr))
                        cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _item_new (Tfunction (tint :: nil)
                          (tptr (Tstruct _item noattr)) cc_default))
        ((Econst_int (Int.repr 1) tint) :: nil))
      (Sset _n (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
    (Ssequence
      (Sifthenelse (Ebinop Ogt (Evar _choice tint)
                     (Econst_int (Int.repr 5) tint) tint)
        (Ssequence
          (Scall (Some _t'3)
            (Evar _list_put (Tfunction
                              ((tptr (Tstruct _item noattr)) ::
                               (tptr (Tstruct _list noattr)) :: nil) tint
                              cc_default))
            ((Etempvar _n (tptr (Tstruct _item noattr))) ::
             (Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
          (Sset _rc (Etempvar _t'3 tint)))
        (Ssequence
          (Ssequence
            (Scall (Some _t'4)
              (Evar _list_add (Tfunction
                                ((tptr (Tstruct _list noattr)) ::
                                 (tptr (Tstruct _item noattr)) :: nil) tbool
                                cc_default))
              ((Etempvar _l (tptr (Tstruct _list noattr))) ::
               (Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
            (Sifthenelse (Etempvar _t'4 tbool)
              (Sset _t'5 (Ecast (Econst_int (Int.repr 0) tint) tint))
              (Sset _t'5 (Ecast (Econst_int (Int.repr 1) tint) tint))))
          (Sset _rc (Etempvar _t'5 tint))))
      (Ssequence
        (Sifthenelse (Etempvar _rc tint)
          (Scall None
            (Evar _item_free (Tfunction
                               ((tptr (Tstruct _item noattr)) :: nil) tvoid
                               cc_default))
            ((Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
          Sskip)
        (Ssequence
          (Scall None
            (Evar _list_free (Tfunction
                               ((tptr (Tstruct _list noattr)) :: nil) tvoid
                               cc_default))
            ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
          (Sreturn (Some (Etempvar _rc tint))))))))
|}.

Definition f_ok_loop := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) :: (_i, tint) ::
               (_n, (tptr (Tstruct _item noattr))) :: (_t'3, tbool) ::
               (_t'2, (tptr (Tstruct _item noattr))) ::
               (_t'1, (tptr (Tstruct _list noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _list_new (Tfunction nil (tptr (Tstruct _list noattr))
                        cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Sset _i (Econst_int (Int.repr 0) tint))
      (Sloop
        (Ssequence
          (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                         (Econst_int (Int.repr 6) tint) tint)
            Sskip
            Sbreak)
          (Ssequence
            (Ssequence
              (Scall (Some _t'2)
                (Evar _item_new (Tfunction (tint :: nil)
                                  (tptr (Tstruct _item noattr)) cc_default))
                ((Etempvar _i tint) :: nil))
              (Sset _n (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
            (Ssequence
              (Ssequence
                (Scall (Some _t'3)
                  (Evar _list_add (Tfunction
                                    ((tptr (Tstruct _list noattr)) ::
                                     (tptr (Tstruct _item noattr)) :: nil)
                                    tbool cc_default))
                  ((Etempvar _l (tptr (Tstruct _list noattr))) ::
                   (Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
                (Sifthenelse (Eunop Onotbool (Etempvar _t'3 tbool) tint)
                  (Ssequence
                    (Scall None
                      (Evar _item_free (Tfunction
                                         ((tptr (Tstruct _item noattr)) ::
                                          nil) tvoid cc_default))
                      ((Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
                    Sbreak)
                  Sskip))
              (Sassign
                (Efield
                  (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
                    (Tstruct _item noattr)) _value tint)
                (Ebinop Oadd
                  (Efield
                    (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
                      (Tstruct _item noattr)) _value tint)
                  (Econst_int (Int.repr 1) tint) tint)))))
        (Sset _i
          (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
            tint))))
    (Ssequence
      (Scall None
        (Evar _list_free (Tfunction ((tptr (Tstruct _list noattr)) :: nil)
                           tvoid cc_default))
        ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_ok_cleanup := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) ::
               (_n, (tptr (Tstruct _item noattr))) :: (_rc, tint) ::
               (_t'3, tint) :: (_t'2, (tptr (Tstruct _item noattr))) ::
               (_t'1, (tptr (Tstruct _list noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _list_new (Tfunction nil (tptr (Tstruct _list noattr))
                        cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _item_new (Tfunction (tint :: nil)
                          (tptr (Tstruct _item noattr)) cc_default))
        ((Econst_int (Int.repr 1) tint) :: nil))
      (Sset _n (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
    (Ssequence
      (Sset _rc (Eunop Oneg (Econst_int (Int.repr 1) tint) tint))
      (Ssequence
        (Ssequence
          (Scall (Some _t'3)
            (Evar _list_put (Tfunction
                              ((tptr (Tstruct _item noattr)) ::
                               (tptr (Tstruct _list noattr)) :: nil) tint
                              cc_default))
            ((Etempvar _n (tptr (Tstruct _item noattr))) ::
             (Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
          (Sifthenelse (Ebinop One (Etempvar _t'3 tint)
                         (Econst_int (Int.repr 0) tint) tint)
            (Sgoto _fail)
            Sskip))
        (Ssequence
          (Sset _n (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
          (Ssequence
            (Sset _rc (Econst_int (Int.repr 0) tint))
            (Ssequence
              (Slabel _fail
                (Sifthenelse (Ebinop One (Etempvar _rc tint)
                               (Econst_int (Int.repr 0) tint) tint)
                  (Scall None
                    (Evar _item_free (Tfunction
                                       ((tptr (Tstruct _item noattr)) :: nil)
                                       tvoid cc_default))
                    ((Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
                  Sskip))
              (Ssequence
                (Scall None
                  (Evar _list_free (Tfunction
                                     ((tptr (Tstruct _list noattr)) :: nil)
                                     tvoid cc_default))
                  ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
                (Sreturn (Some (Etempvar _rc tint)))))))))))
|}.

Definition f_ok_two := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) ::
               (_a, (tptr (Tstruct _item noattr))) ::
               (_b, (tptr (Tstruct _item noattr))) :: (_t'4, tint) ::
               (_t'3, (tptr (Tstruct _item noattr))) ::
               (_t'2, (tptr (Tstruct _item noattr))) ::
               (_t'1, (tptr (Tstruct _list noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _list_new (Tfunction nil (tptr (Tstruct _list noattr))
                        cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _item_new (Tfunction (tint :: nil)
                          (tptr (Tstruct _item noattr)) cc_default))
        ((Econst_int (Int.repr 1) tint) :: nil))
      (Sset _a (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
    (Ssequence
      (Ssequence
        (Scall (Some _t'3)
          (Evar _item_new (Tfunction (tint :: nil)
                            (tptr (Tstruct _item noattr)) cc_default))
          ((Econst_int (Int.repr 2) tint) :: nil))
        (Sset _b (Etempvar _t'3 (tptr (Tstruct _item noattr)))))
      (Ssequence
        (Ssequence
          (Scall (Some _t'4)
            (Evar _list_add_two (Tfunction
                                  ((tptr (Tstruct _list noattr)) ::
                                   (tptr (Tstruct _item noattr)) ::
                                   (tptr (Tstruct _item noattr)) :: nil) tint
                                  cc_default))
            ((Etempvar _l (tptr (Tstruct _list noattr))) ::
             (Etempvar _a (tptr (Tstruct _item noattr))) ::
             (Etempvar _b (tptr (Tstruct _item noattr))) :: nil))
          (Sifthenelse (Eunop Onotbool (Etempvar _t'4 tint) tint)
            (Ssequence
              (Scall None
                (Evar _item_free (Tfunction
                                   ((tptr (Tstruct _item noattr)) :: nil)
                                   tvoid cc_default))
                ((Etempvar _a (tptr (Tstruct _item noattr))) :: nil))
              (Scall None
                (Evar _item_free (Tfunction
                                   ((tptr (Tstruct _item noattr)) :: nil)
                                   tvoid cc_default))
                ((Etempvar _b (tptr (Tstruct _item noattr))) :: nil)))
            (Sassign
              (Efield
                (Ederef (Etempvar _a (tptr (Tstruct _item noattr)))
                  (Tstruct _item noattr)) _value tint)
              (Efield
                (Ederef (Etempvar _b (tptr (Tstruct _item noattr)))
                  (Tstruct _item noattr)) _value tint))))
        (Ssequence
          (Scall None
            (Evar _list_free (Tfunction
                               ((tptr (Tstruct _list noattr)) :: nil) tvoid
                               cc_default))
            ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_ok_try_again := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) ::
               (_l2, (tptr (Tstruct _list noattr))) ::
               (_n, (tptr (Tstruct _item noattr))) :: (_t'6, tbool) ::
               (_t'5, tint) :: (_t'4, tbool) ::
               (_t'3, (tptr (Tstruct _item noattr))) ::
               (_t'2, (tptr (Tstruct _list noattr))) ::
               (_t'1, (tptr (Tstruct _list noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _list_new (Tfunction nil (tptr (Tstruct _list noattr))
                        cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _list_new (Tfunction nil (tptr (Tstruct _list noattr))
                          cc_default)) nil)
      (Sset _l2 (Etempvar _t'2 (tptr (Tstruct _list noattr)))))
    (Ssequence
      (Ssequence
        (Scall (Some _t'3)
          (Evar _item_new (Tfunction (tint :: nil)
                            (tptr (Tstruct _item noattr)) cc_default))
          ((Econst_int (Int.repr 1) tint) :: nil))
        (Sset _n (Etempvar _t'3 (tptr (Tstruct _item noattr)))))
      (Ssequence
        (Ssequence
          (Ssequence
            (Scall (Some _t'4)
              (Evar _list_add (Tfunction
                                ((tptr (Tstruct _list noattr)) ::
                                 (tptr (Tstruct _item noattr)) :: nil) tbool
                                cc_default))
              ((Etempvar _l (tptr (Tstruct _list noattr))) ::
               (Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
            (Sifthenelse (Eunop Onotbool (Etempvar _t'4 tbool) tint)
              (Ssequence
                (Scall (Some _t'6)
                  (Evar _list_add (Tfunction
                                    ((tptr (Tstruct _list noattr)) ::
                                     (tptr (Tstruct _item noattr)) :: nil)
                                    tbool cc_default))
                  ((Etempvar _l2 (tptr (Tstruct _list noattr))) ::
                   (Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
                (Sset _t'5
                  (Ecast (Eunop Onotbool (Etempvar _t'6 tbool) tint) tbool)))
              (Sset _t'5 (Econst_int (Int.repr 0) tint))))
          (Sifthenelse (Etempvar _t'5 tint)
            (Scall None
              (Evar _item_free (Tfunction
                                 ((tptr (Tstruct _item noattr)) :: nil) tvoid
                                 cc_default))
              ((Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
            Sskip))
        (Ssequence
          (Scall None
            (Evar _list_free (Tfunction
                               ((tptr (Tstruct _list noattr)) :: nil) tvoid
                               cc_default))
            ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
          (Ssequence
            (Scall None
              (Evar _list_free (Tfunction
                                 ((tptr (Tstruct _list noattr)) :: nil) tvoid
                                 cc_default))
              ((Etempvar _l2 (tptr (Tstruct _list noattr))) :: nil))
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))
|}.

Definition f_give := {|
  fn_return := tbool;
  fn_callconv := cc_default;
  fn_params := ((_l, (tptr (Tstruct _list noattr))) :: (_value, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_n, (tptr (Tstruct _item noattr))) :: (_t'2, tbool) ::
               (_t'1, (tptr (Tstruct _item noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _item_new (Tfunction (tint :: nil) (tptr (Tstruct _item noattr))
                        cc_default)) ((Etempvar _value tint) :: nil))
    (Sset _n (Etempvar _t'1 (tptr (Tstruct _item noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _list_add (Tfunction
                          ((tptr (Tstruct _list noattr)) ::
                           (tptr (Tstruct _item noattr)) :: nil) tbool
                          cc_default))
        ((Etempvar _l (tptr (Tstruct _list noattr))) ::
         (Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
      (Sifthenelse (Etempvar _t'2 tbool)
        (Sreturn (Some (Econst_int (Int.repr 1) tint)))
        Sskip))
    (Ssequence
      (Scall None
        (Evar _item_free (Tfunction ((tptr (Tstruct _item noattr)) :: nil)
                           tvoid cc_default))
        ((Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_ok_wrapper := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) :: (_k, tint) ::
               (_t'3, tbool) :: (_t'2, tbool) ::
               (_t'1, (tptr (Tstruct _list noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _list_new (Tfunction nil (tptr (Tstruct _list noattr))
                        cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _give (Tfunction
                        ((tptr (Tstruct _list noattr)) :: tint :: nil) tbool
                        cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) ::
           (Econst_int (Int.repr 1) tint) :: nil))
        (Scall (Some _t'3)
          (Evar _give (Tfunction
                        ((tptr (Tstruct _list noattr)) :: tint :: nil) tbool
                        cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) ::
           (Econst_int (Int.repr 2) tint) :: nil)))
      (Sset _k
        (Ebinop Oadd (Etempvar _t'2 tbool) (Etempvar _t'3 tbool) tint)))
    (Ssequence
      (Scall None
        (Evar _list_free (Tfunction ((tptr (Tstruct _list noattr)) :: nil)
                           tvoid cc_default))
        ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
      (Sreturn (Some (Etempvar _k tint))))))
|}.

Definition f_bad_free_always := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) ::
               (_n, (tptr (Tstruct _item noattr))) ::
               (_t'2, (tptr (Tstruct _item noattr))) ::
               (_t'1, (tptr (Tstruct _list noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _list_new (Tfunction nil (tptr (Tstruct _list noattr))
                        cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _item_new (Tfunction (tint :: nil)
                          (tptr (Tstruct _item noattr)) cc_default))
        ((Econst_int (Int.repr 1) tint) :: nil))
      (Sset _n (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
    (Ssequence
      (Scall None
        (Evar _list_add (Tfunction
                          ((tptr (Tstruct _list noattr)) ::
                           (tptr (Tstruct _item noattr)) :: nil) tbool
                          cc_default))
        ((Etempvar _l (tptr (Tstruct _list noattr))) ::
         (Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
      (Ssequence
        (Scall None
          (Evar _item_free (Tfunction ((tptr (Tstruct _item noattr)) :: nil)
                             tvoid cc_default))
          ((Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
        (Ssequence
          (Scall None
            (Evar _list_free (Tfunction
                               ((tptr (Tstruct _list noattr)) :: nil) tvoid
                               cc_default))
            ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_bad_free_if_taken := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) ::
               (_n, (tptr (Tstruct _item noattr))) :: (_t'3, tbool) ::
               (_t'2, (tptr (Tstruct _item noattr))) ::
               (_t'1, (tptr (Tstruct _list noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _list_new (Tfunction nil (tptr (Tstruct _list noattr))
                        cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _item_new (Tfunction (tint :: nil)
                          (tptr (Tstruct _item noattr)) cc_default))
        ((Econst_int (Int.repr 1) tint) :: nil))
      (Sset _n (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
    (Ssequence
      (Ssequence
        (Scall (Some _t'3)
          (Evar _list_add (Tfunction
                            ((tptr (Tstruct _list noattr)) ::
                             (tptr (Tstruct _item noattr)) :: nil) tbool
                            cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) ::
           (Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
        (Sifthenelse (Etempvar _t'3 tbool)
          (Scall None
            (Evar _item_free (Tfunction
                               ((tptr (Tstruct _item noattr)) :: nil) tvoid
                               cc_default))
            ((Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
          Sskip))
      (Ssequence
        (Scall None
          (Evar _list_free (Tfunction ((tptr (Tstruct _list noattr)) :: nil)
                             tvoid cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_bad_zero := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) ::
               (_n, (tptr (Tstruct _item noattr))) :: (_t'3, tint) ::
               (_t'2, (tptr (Tstruct _item noattr))) ::
               (_t'1, (tptr (Tstruct _list noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _list_new (Tfunction nil (tptr (Tstruct _list noattr))
                        cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _item_new (Tfunction (tint :: nil)
                          (tptr (Tstruct _item noattr)) cc_default))
        ((Econst_int (Int.repr 1) tint) :: nil))
      (Sset _n (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
    (Ssequence
      (Ssequence
        (Scall (Some _t'3)
          (Evar _list_put (Tfunction
                            ((tptr (Tstruct _item noattr)) ::
                             (tptr (Tstruct _list noattr)) :: nil) tint
                            cc_default))
          ((Etempvar _n (tptr (Tstruct _item noattr))) ::
           (Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
        (Sifthenelse (Eunop Onotbool (Etempvar _t'3 tint) tint)
          (Scall None
            (Evar _item_free (Tfunction
                               ((tptr (Tstruct _item noattr)) :: nil) tvoid
                               cc_default))
            ((Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
          Sskip))
      (Ssequence
        (Scall None
          (Evar _list_free (Tfunction ((tptr (Tstruct _list noattr)) :: nil)
                             tvoid cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_bad_after_list := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) ::
               (_n, (tptr (Tstruct _item noattr))) :: (_t'3, tbool) ::
               (_t'2, (tptr (Tstruct _item noattr))) ::
               (_t'1, (tptr (Tstruct _list noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _list_new (Tfunction nil (tptr (Tstruct _list noattr))
                        cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _item_new (Tfunction (tint :: nil)
                          (tptr (Tstruct _item noattr)) cc_default))
        ((Econst_int (Int.repr 1) tint) :: nil))
      (Sset _n (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
    (Ssequence
      (Ssequence
        (Scall (Some _t'3)
          (Evar _list_add (Tfunction
                            ((tptr (Tstruct _list noattr)) ::
                             (tptr (Tstruct _item noattr)) :: nil) tbool
                            cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) ::
           (Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
        (Sifthenelse (Eunop Onotbool (Etempvar _t'3 tbool) tint)
          (Ssequence
            (Scall None
              (Evar _item_free (Tfunction
                                 ((tptr (Tstruct _item noattr)) :: nil) tvoid
                                 cc_default))
              ((Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
            (Ssequence
              (Scall None
                (Evar _list_free (Tfunction
                                   ((tptr (Tstruct _list noattr)) :: nil)
                                   tvoid cc_default))
                ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
              (Sreturn (Some (Econst_int (Int.repr 1) tint)))))
          Sskip))
      (Ssequence
        (Scall None
          (Evar _list_free (Tfunction ((tptr (Tstruct _list noattr)) :: nil)
                             tvoid cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
        (Sreturn (Some (Efield
                         (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
                           (Tstruct _item noattr)) _value tint)))))))
|}.

Definition f_bad_use_after_free := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) ::
               (_n, (tptr (Tstruct _item noattr))) :: (_t'3, tbool) ::
               (_t'2, (tptr (Tstruct _item noattr))) ::
               (_t'1, (tptr (Tstruct _list noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _list_new (Tfunction nil (tptr (Tstruct _list noattr))
                        cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _item_new (Tfunction (tint :: nil)
                          (tptr (Tstruct _item noattr)) cc_default))
        ((Econst_int (Int.repr 1) tint) :: nil))
      (Sset _n (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
    (Ssequence
      (Ssequence
        (Scall (Some _t'3)
          (Evar _list_add (Tfunction
                            ((tptr (Tstruct _list noattr)) ::
                             (tptr (Tstruct _item noattr)) :: nil) tbool
                            cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) ::
           (Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
        (Sifthenelse (Eunop Onotbool (Etempvar _t'3 tbool) tint)
          (Scall None
            (Evar _item_free (Tfunction
                               ((tptr (Tstruct _item noattr)) :: nil) tvoid
                               cc_default))
            ((Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
          Sskip))
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
              (Tstruct _item noattr)) _value tint)
          (Econst_int (Int.repr 2) tint))
        (Ssequence
          (Scall None
            (Evar _list_free (Tfunction
                               ((tptr (Tstruct _list noattr)) :: nil) tvoid
                               cc_default))
            ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_bad_other_name := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) ::
               (_n, (tptr (Tstruct _item noattr))) ::
               (_m, (tptr (Tstruct _item noattr))) :: (_t'3, tbool) ::
               (_t'2, (tptr (Tstruct _item noattr))) ::
               (_t'1, (tptr (Tstruct _list noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _list_new (Tfunction nil (tptr (Tstruct _list noattr))
                        cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _item_new (Tfunction (tint :: nil)
                          (tptr (Tstruct _item noattr)) cc_default))
        ((Econst_int (Int.repr 1) tint) :: nil))
      (Sset _n (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
    (Ssequence
      (Sset _m (Etempvar _n (tptr (Tstruct _item noattr))))
      (Ssequence
        (Ssequence
          (Scall (Some _t'3)
            (Evar _list_add (Tfunction
                              ((tptr (Tstruct _list noattr)) ::
                               (tptr (Tstruct _item noattr)) :: nil) tbool
                              cc_default))
            ((Etempvar _l (tptr (Tstruct _list noattr))) ::
             (Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
          (Sifthenelse (Etempvar _t'3 tbool)
            (Scall None
              (Evar _item_free (Tfunction
                                 ((tptr (Tstruct _item noattr)) :: nil) tvoid
                                 cc_default))
              ((Etempvar _m (tptr (Tstruct _item noattr))) :: nil))
            (Scall None
              (Evar _item_free (Tfunction
                                 ((tptr (Tstruct _item noattr)) :: nil) tvoid
                                 cc_default))
              ((Etempvar _n (tptr (Tstruct _item noattr))) :: nil))))
        (Ssequence
          (Scall None
            (Evar _list_free (Tfunction
                               ((tptr (Tstruct _list noattr)) :: nil) tvoid
                               cc_default))
            ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_bad_changed := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) ::
               (_n, (tptr (Tstruct _item noattr))) :: (_ok, tbool) ::
               (_t'3, tbool) :: (_t'2, (tptr (Tstruct _item noattr))) ::
               (_t'1, (tptr (Tstruct _list noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _list_new (Tfunction nil (tptr (Tstruct _list noattr))
                        cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _item_new (Tfunction (tint :: nil)
                          (tptr (Tstruct _item noattr)) cc_default))
        ((Econst_int (Int.repr 1) tint) :: nil))
      (Sset _n (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
    (Ssequence
      (Ssequence
        (Scall (Some _t'3)
          (Evar _list_add (Tfunction
                            ((tptr (Tstruct _list noattr)) ::
                             (tptr (Tstruct _item noattr)) :: nil) tbool
                            cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) ::
           (Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
        (Sset _ok (Ecast (Etempvar _t'3 tbool) tbool)))
      (Ssequence
        (Sset _ok (Ecast (Eunop Onotbool (Etempvar _ok tbool) tint) tbool))
        (Ssequence
          (Sifthenelse (Eunop Onotbool (Etempvar _ok tbool) tint)
            (Scall None
              (Evar _item_free (Tfunction
                                 ((tptr (Tstruct _item noattr)) :: nil) tvoid
                                 cc_default))
              ((Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
            Sskip)
          (Ssequence
            (Scall None
              (Evar _list_free (Tfunction
                                 ((tptr (Tstruct _list noattr)) :: nil) tvoid
                                 cc_default))
              ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))
|}.

Definition f_bad_loop := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) ::
               (_n, (tptr (Tstruct _item noattr))) :: (_i, tint) ::
               (_t'3, tbool) :: (_t'2, (tptr (Tstruct _item noattr))) ::
               (_t'1, (tptr (Tstruct _list noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _list_new (Tfunction nil (tptr (Tstruct _list noattr))
                        cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _item_new (Tfunction (tint :: nil)
                          (tptr (Tstruct _item noattr)) cc_default))
        ((Econst_int (Int.repr 0) tint) :: nil))
      (Sset _n (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
    (Ssequence
      (Ssequence
        (Sset _i (Econst_int (Int.repr 0) tint))
        (Sloop
          (Ssequence
            (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                           (Econst_int (Int.repr 3) tint) tint)
              Sskip
              Sbreak)
            (Ssequence
              (Scall (Some _t'3)
                (Evar _list_add (Tfunction
                                  ((tptr (Tstruct _list noattr)) ::
                                   (tptr (Tstruct _item noattr)) :: nil)
                                  tbool cc_default))
                ((Etempvar _l (tptr (Tstruct _list noattr))) ::
                 (Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
              (Sifthenelse (Eunop Onotbool (Etempvar _t'3 tbool) tint)
                Sbreak
                Sskip)))
          (Sset _i
            (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
              tint))))
      (Ssequence
        (Scall None
          (Evar _list_free (Tfunction ((tptr (Tstruct _list noattr)) :: nil)
                             tvoid cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_leak_ignored := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) ::
               (_n, (tptr (Tstruct _item noattr))) ::
               (_t'2, (tptr (Tstruct _item noattr))) ::
               (_t'1, (tptr (Tstruct _list noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _list_new (Tfunction nil (tptr (Tstruct _list noattr))
                        cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _item_new (Tfunction (tint :: nil)
                          (tptr (Tstruct _item noattr)) cc_default))
        ((Econst_int (Int.repr 1) tint) :: nil))
      (Sset _n (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
    (Ssequence
      (Scall None
        (Evar _list_add (Tfunction
                          ((tptr (Tstruct _list noattr)) ::
                           (tptr (Tstruct _item noattr)) :: nil) tbool
                          cc_default))
        ((Etempvar _l (tptr (Tstruct _list noattr))) ::
         (Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
      (Ssequence
        (Scall None
          (Evar _list_free (Tfunction ((tptr (Tstruct _list noattr)) :: nil)
                             tvoid cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_leak_early := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) ::
               (_n, (tptr (Tstruct _item noattr))) :: (_t'3, tint) ::
               (_t'2, (tptr (Tstruct _item noattr))) ::
               (_t'1, (tptr (Tstruct _list noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _list_new (Tfunction nil (tptr (Tstruct _list noattr))
                        cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _item_new (Tfunction (tint :: nil)
                          (tptr (Tstruct _item noattr)) cc_default))
        ((Econst_int (Int.repr 1) tint) :: nil))
      (Sset _n (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
    (Ssequence
      (Ssequence
        (Scall (Some _t'3)
          (Evar _list_put (Tfunction
                            ((tptr (Tstruct _item noattr)) ::
                             (tptr (Tstruct _list noattr)) :: nil) tint
                            cc_default))
          ((Etempvar _n (tptr (Tstruct _item noattr))) ::
           (Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
        (Sifthenelse (Ebinop One (Etempvar _t'3 tint)
                       (Econst_int (Int.repr 0) tint) tint)
          (Ssequence
            (Scall None
              (Evar _list_free (Tfunction
                                 ((tptr (Tstruct _list noattr)) :: nil) tvoid
                                 cc_default))
              ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
            (Sreturn (Some (Econst_int (Int.repr 1) tint))))
          Sskip))
      (Ssequence
        (Scall None
          (Evar _list_free (Tfunction ((tptr (Tstruct _list noattr)) :: nil)
                             tvoid cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_leak_wrong_test := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) ::
               (_n, (tptr (Tstruct _item noattr))) :: (_t'3, tint) ::
               (_t'2, (tptr (Tstruct _item noattr))) ::
               (_t'1, (tptr (Tstruct _list noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _list_new (Tfunction nil (tptr (Tstruct _list noattr))
                        cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _item_new (Tfunction (tint :: nil)
                          (tptr (Tstruct _item noattr)) cc_default))
        ((Econst_int (Int.repr 1) tint) :: nil))
      (Sset _n (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
    (Ssequence
      (Ssequence
        (Scall (Some _t'3)
          (Evar _list_put (Tfunction
                            ((tptr (Tstruct _item noattr)) ::
                             (tptr (Tstruct _list noattr)) :: nil) tint
                            cc_default))
          ((Etempvar _n (tptr (Tstruct _item noattr))) ::
           (Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
        (Sifthenelse (Ebinop Ogt (Etempvar _t'3 tint)
                       (Econst_int (Int.repr 0) tint) tint)
          (Scall None
            (Evar _item_free (Tfunction
                               ((tptr (Tstruct _item noattr)) :: nil) tvoid
                               cc_default))
            ((Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
          Sskip))
      (Ssequence
        (Scall None
          (Evar _list_free (Tfunction ((tptr (Tstruct _list noattr)) :: nil)
                             tvoid cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_strict_compare := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) ::
               (_n, (tptr (Tstruct _item noattr))) :: (_t'3, tint) ::
               (_t'2, (tptr (Tstruct _item noattr))) ::
               (_t'1, (tptr (Tstruct _list noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _list_new (Tfunction nil (tptr (Tstruct _list noattr))
                        cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _item_new (Tfunction (tint :: nil)
                          (tptr (Tstruct _item noattr)) cc_default))
        ((Econst_int (Int.repr 1) tint) :: nil))
      (Sset _n (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
    (Ssequence
      (Ssequence
        (Scall (Some _t'3)
          (Evar _list_put (Tfunction
                            ((tptr (Tstruct _item noattr)) ::
                             (tptr (Tstruct _list noattr)) :: nil) tint
                            cc_default))
          ((Etempvar _n (tptr (Tstruct _item noattr))) ::
           (Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
        (Sifthenelse (Ebinop Olt (Etempvar _t'3 tint)
                       (Econst_int (Int.repr 0) tint) tint)
          (Scall None
            (Evar _item_free (Tfunction
                               ((tptr (Tstruct _item noattr)) :: nil) tvoid
                               cc_default))
            ((Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
          Sskip))
      (Ssequence
        (Scall None
          (Evar _list_free (Tfunction ((tptr (Tstruct _list noattr)) :: nil)
                             tvoid cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_strict_sign := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) ::
               (_n, (tptr (Tstruct _item noattr))) :: (_rc, tint) ::
               (_t'4, tint) :: (_t'3, tint) ::
               (_t'2, (tptr (Tstruct _item noattr))) ::
               (_t'1, (tptr (Tstruct _list noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _list_new (Tfunction nil (tptr (Tstruct _list noattr))
                        cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _item_new (Tfunction (tint :: nil)
                          (tptr (Tstruct _item noattr)) cc_default))
        ((Econst_int (Int.repr 1) tint) :: nil))
      (Sset _n (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
    (Ssequence
      (Ssequence
        (Scall (Some _t'3)
          (Evar _list_put (Tfunction
                            ((tptr (Tstruct _item noattr)) ::
                             (tptr (Tstruct _list noattr)) :: nil) tint
                            cc_default))
          ((Etempvar _n (tptr (Tstruct _item noattr))) ::
           (Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
        (Sset _rc (Etempvar _t'3 tint)))
      (Ssequence
        (Ssequence
          (Sifthenelse (Ebinop Olt (Etempvar _rc tint)
                         (Econst_int (Int.repr 0) tint) tint)
            (Sset _t'4 (Econst_int (Int.repr 1) tint))
            (Sset _t'4
              (Ecast
                (Ebinop Ogt (Etempvar _rc tint)
                  (Econst_int (Int.repr 0) tint) tint) tbool)))
          (Sifthenelse (Etempvar _t'4 tint)
            (Scall None
              (Evar _item_free (Tfunction
                                 ((tptr (Tstruct _item noattr)) :: nil) tvoid
                                 cc_default))
              ((Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
            Sskip))
        (Ssequence
          (Sifthenelse (Ebinop Oge (Etempvar _rc tint)
                         (Econst_int (Int.repr 0) tint) tint)
            (Sassign (Evar _choice tint)
              (Ebinop Oadd (Evar _choice tint) (Econst_int (Int.repr 0) tint)
                tint))
            Sskip)
          (Ssequence
            (Scall None
              (Evar _list_free (Tfunction
                                 ((tptr (Tstruct _list noattr)) :: nil) tvoid
                                 cc_default))
              ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))
|}.

Definition f_strict_field := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_h, (Tstruct _holder noattr)) :: nil);
  fn_temps := ((_n, (tptr (Tstruct _item noattr))) :: (_t'3, tbool) ::
               (_t'2, (tptr (Tstruct _item noattr))) ::
               (_t'1, (tptr (Tstruct _list noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _list_new (Tfunction nil (tptr (Tstruct _list noattr))
                        cc_default)) nil)
    (Sassign
      (Efield (Evar _h (Tstruct _holder noattr)) _l
        (tptr (Tstruct _list noattr)))
      (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _item_new (Tfunction (tint :: nil)
                          (tptr (Tstruct _item noattr)) cc_default))
        ((Econst_int (Int.repr 1) tint) :: nil))
      (Sset _n (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
    (Ssequence
      (Ssequence
        (Scall (Some _t'3)
          (Evar _list_add (Tfunction
                            ((tptr (Tstruct _list noattr)) ::
                             (tptr (Tstruct _item noattr)) :: nil) tbool
                            cc_default))
          ((Efield (Evar _h (Tstruct _holder noattr)) _l
             (tptr (Tstruct _list noattr))) ::
           (Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
        (Sifthenelse (Eunop Onotbool (Etempvar _t'3 tbool) tint)
          (Scall None
            (Evar _item_free (Tfunction
                               ((tptr (Tstruct _item noattr)) :: nil) tvoid
                               cc_default))
            ((Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
          Sskip))
      (Ssequence
        (Scall None
          (Evar _list_free (Tfunction ((tptr (Tstruct _list noattr)) :: nil)
                             tvoid cc_default))
          ((Efield (Evar _h (Tstruct _holder noattr)) _l
             (tptr (Tstruct _list noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition v_adder := {|
  gvar_info := (tptr (Tfunction
                       ((tptr (Tstruct _list noattr)) ::
                        (tptr (Tstruct _item noattr)) :: nil) tbool
                       cc_default));
  gvar_init := (Init_space 8 :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition f_strict_pointer := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) ::
               (_n, (tptr (Tstruct _item noattr))) :: (_t'3, tbool) ::
               (_t'2, (tptr (Tstruct _item noattr))) ::
               (_t'1, (tptr (Tstruct _list noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _list_new (Tfunction nil (tptr (Tstruct _list noattr))
                        cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _item_new (Tfunction (tint :: nil)
                          (tptr (Tstruct _item noattr)) cc_default))
        ((Econst_int (Int.repr 1) tint) :: nil))
      (Sset _n (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
    (Ssequence
      (Sassign
        (Evar _adder (tptr (Tfunction
                             ((tptr (Tstruct _list noattr)) ::
                              (tptr (Tstruct _item noattr)) :: nil) tbool
                             cc_default)))
        (Evar _list_append (Tfunction
                             ((tptr (Tstruct _list noattr)) ::
                              (tptr (Tstruct _item noattr)) :: nil) tbool
                             cc_default)))
      (Ssequence
        (Ssequence
          (Scall (Some _t'3)
            (Evar _adder (tptr (Tfunction
                                 ((tptr (Tstruct _list noattr)) ::
                                  (tptr (Tstruct _item noattr)) :: nil) tbool
                                 cc_default)))
            ((Etempvar _l (tptr (Tstruct _list noattr))) ::
             (Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
          (Sifthenelse (Eunop Onotbool (Etempvar _t'3 tbool) tint)
            (Scall None
              (Evar _item_free (Tfunction
                                 ((tptr (Tstruct _item noattr)) :: nil) tvoid
                                 cc_default))
              ((Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
            Sskip))
        (Ssequence
          (Scall None
            (Evar _list_free (Tfunction
                               ((tptr (Tstruct _list noattr)) :: nil) tvoid
                               cc_default))
            ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_main := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_r, tint) :: (_t'14, tint) :: (_t'13, tint) ::
               (_t'12, tint) :: (_t'11, tint) :: (_t'10, tint) ::
               (_t'9, tint) :: (_t'8, tint) :: (_t'7, tint) ::
               (_t'6, tint) :: (_t'5, tint) :: (_t'4, tint) ::
               (_t'3, tint) :: (_t'2, tint) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Sset _r (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Ssequence
        (Sassign (Evar _choice tint)
          (Eunop Oneg (Econst_int (Int.repr 9) tint) tint))
        (Sloop
          (Ssequence
            (Sifthenelse (Ebinop Olt (Evar _choice tint)
                           (Econst_int (Int.repr 9) tint) tint)
              Sskip
              Sbreak)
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
                                          (Evar _ok_free_if_not (Tfunction
                                                                  nil tint
                                                                  cc_default))
                                          nil)
                                        (Scall (Some _t'2)
                                          (Evar _ok_use_after (Tfunction nil
                                                                tint
                                                                cc_default))
                                          nil))
                                      (Scall (Some _t'3)
                                        (Evar _ok_zero (Tfunction nil tint
                                                         cc_default)) nil))
                                    (Scall (Some _t'4)
                                      (Evar _ok_later (Tfunction nil tint
                                                        cc_default)) nil))
                                  (Scall (Some _t'5)
                                    (Evar _ok_result (Tfunction nil tint
                                                       cc_default)) nil))
                                (Scall (Some _t'6)
                                  (Evar _ok_loop (Tfunction nil tint
                                                   cc_default)) nil))
                              (Scall (Some _t'7)
                                (Evar _ok_cleanup (Tfunction nil tint
                                                    cc_default)) nil))
                            (Scall (Some _t'8)
                              (Evar _ok_two (Tfunction nil tint cc_default))
                              nil))
                          (Scall (Some _t'9)
                            (Evar _ok_try_again (Tfunction nil tint
                                                  cc_default)) nil))
                        (Scall (Some _t'10)
                          (Evar _strict_sign (Tfunction nil tint cc_default))
                          nil))
                      (Scall (Some _t'11)
                        (Evar _ok_wrapper (Tfunction nil tint cc_default))
                        nil))
                    (Scall (Some _t'12)
                      (Evar _strict_compare (Tfunction nil tint cc_default))
                      nil))
                  (Scall (Some _t'13)
                    (Evar _strict_field (Tfunction nil tint cc_default)) nil))
                (Scall (Some _t'14)
                  (Evar _strict_pointer (Tfunction nil tint cc_default)) nil))
              (Sset _r
                (Ebinop Oadd (Etempvar _r tint)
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
                                          (Ebinop Oadd (Etempvar _t'1 tint)
                                            (Etempvar _t'2 tint) tint)
                                          (Etempvar _t'3 tint) tint)
                                        (Etempvar _t'4 tint) tint)
                                      (Etempvar _t'5 tint) tint)
                                    (Etempvar _t'6 tint) tint)
                                  (Etempvar _t'7 tint) tint)
                                (Etempvar _t'8 tint) tint)
                              (Etempvar _t'9 tint) tint)
                            (Etempvar _t'10 tint) tint) (Etempvar _t'11 tint)
                          tint) (Etempvar _t'12 tint) tint)
                      (Etempvar _t'13 tint) tint) (Etempvar _t'14 tint) tint)
                  tint))))
          (Sassign (Evar _choice tint)
            (Ebinop Oadd (Evar _choice tint) (Econst_int (Int.repr 8) tint)
              tint))))
      (Sreturn (Some (Ebinop Oeq (Etempvar _r tint)
                       (Econst_int (Int.repr 0) tint) tint)))))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition composites : list composite_definition :=
(Composite _item Struct (Member_plain _value tint :: nil) noattr ::
 Composite _list Struct
   (Member_plain _len tulong ::
    Member_plain _items (tarray (tptr (Tstruct _item noattr)) 4) :: nil)
   noattr ::
 Composite _holder Struct
   (Member_plain _l (tptr (Tstruct _list noattr)) :: nil)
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
 (_abort,
   Gfun(External (EF_external "abort" (mksignature nil AST.Xvoid cc_default))
     nil tvoid cc_default)) :: (_choice, Gvar v_choice) ::
 (_list_new, Gfun(Internal f_list_new)) ::
 (_item_new, Gfun(Internal f_item_new)) ::
 (_item_free, Gfun(Internal f_item_free)) ::
 (_list_free, Gfun(Internal f_list_free)) ::
 (_list_add, Gfun(Internal f_list_add)) ::
 (_list_put, Gfun(Internal f_list_put)) ::
 (_list_add_two, Gfun(Internal f_list_add_two)) ::
 (_list_append, Gfun(Internal f_list_append)) ::
 (_ok_free_if_not, Gfun(Internal f_ok_free_if_not)) ::
 (_ok_use_after, Gfun(Internal f_ok_use_after)) ::
 (_ok_zero, Gfun(Internal f_ok_zero)) ::
 (_ok_later, Gfun(Internal f_ok_later)) ::
 (_ok_result, Gfun(Internal f_ok_result)) ::
 (_ok_loop, Gfun(Internal f_ok_loop)) ::
 (_ok_cleanup, Gfun(Internal f_ok_cleanup)) ::
 (_ok_two, Gfun(Internal f_ok_two)) ::
 (_ok_try_again, Gfun(Internal f_ok_try_again)) ::
 (_give, Gfun(Internal f_give)) ::
 (_ok_wrapper, Gfun(Internal f_ok_wrapper)) ::
 (_bad_free_always, Gfun(Internal f_bad_free_always)) ::
 (_bad_free_if_taken, Gfun(Internal f_bad_free_if_taken)) ::
 (_bad_zero, Gfun(Internal f_bad_zero)) ::
 (_bad_after_list, Gfun(Internal f_bad_after_list)) ::
 (_bad_use_after_free, Gfun(Internal f_bad_use_after_free)) ::
 (_bad_other_name, Gfun(Internal f_bad_other_name)) ::
 (_bad_changed, Gfun(Internal f_bad_changed)) ::
 (_bad_loop, Gfun(Internal f_bad_loop)) ::
 (_leak_ignored, Gfun(Internal f_leak_ignored)) ::
 (_leak_early, Gfun(Internal f_leak_early)) ::
 (_leak_wrong_test, Gfun(Internal f_leak_wrong_test)) ::
 (_strict_compare, Gfun(Internal f_strict_compare)) ::
 (_strict_sign, Gfun(Internal f_strict_sign)) ::
 (_strict_field, Gfun(Internal f_strict_field)) :: (_adder, Gvar v_adder) ::
 (_strict_pointer, Gfun(Internal f_strict_pointer)) ::
 (_main, Gfun(Internal f_main)) :: nil).

Definition public_idents : list ident :=
(_main :: _strict_pointer :: _strict_field :: _strict_sign ::
 _strict_compare :: _leak_wrong_test :: _leak_early :: _leak_ignored ::
 _bad_loop :: _bad_changed :: _bad_other_name :: _bad_use_after_free ::
 _bad_after_list :: _bad_zero :: _bad_free_if_taken :: _bad_free_always ::
 _ok_wrapper :: _ok_try_again :: _ok_two :: _ok_cleanup :: _ok_loop ::
 _ok_result :: _ok_later :: _ok_zero :: _ok_use_after :: _ok_free_if_not ::
 _abort :: _free :: _malloc :: ___builtin_debug ::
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


