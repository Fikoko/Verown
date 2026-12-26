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
  Definition source_file := "into.c".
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
Definition _b : ident := $"b".
Definition _bad_add_freed : ident := $"bad_add_freed".
Definition _bad_add_twice : ident := $"bad_add_twice".
Definition _bad_add_two_same : ident := $"bad_add_two_same".
Definition _bad_after_list : ident := $"bad_after_list".
Definition _bad_free_after : ident := $"bad_free_after".
Definition _bad_loop : ident := $"bad_loop".
Definition _bad_other_list : ident := $"bad_other_list".
Definition _bad_other_name : ident := $"bad_other_name".
Definition _bad_to_freed_list : ident := $"bad_to_freed_list".
Definition _choice : ident := $"choice".
Definition _fill : ident := $"fill".
Definition _first : ident := $"first".
Definition _free : ident := $"free".
Definition _i : ident := $"i".
Definition _item : ident := $"item".
Definition _item_free : ident := $"item_free".
Definition _item_new : ident := $"item_new".
Definition _k : ident := $"k".
Definition _l : ident := $"l".
Definition _last : ident := $"last".
Definition _leak_item : ident := $"leak_item".
Definition _leak_list : ident := $"leak_list".
Definition _list : ident := $"list".
Definition _list_add : ident := $"list_add".
Definition _list_add_two : ident := $"list_add_two".
Definition _list_free : ident := $"list_free".
Definition _list_new : ident := $"list_new".
Definition _m : ident := $"m".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _n : ident := $"n".
Definition _next : ident := $"next".
Definition _ok_assigned_in_call : ident := $"ok_assigned_in_call".
Definition _ok_borrowed_list : ident := $"ok_borrowed_list".
Definition _ok_loop : ident := $"ok_loop".
Definition _ok_maybe : ident := $"ok_maybe".
Definition _ok_other_name : ident := $"ok_other_name".
Definition _ok_two : ident := $"ok_two".
Definition _ok_use_after : ident := $"ok_use_after".
Definition _r : ident := $"r".
Definition _strict_inner : ident := $"strict_inner".
Definition _v : ident := $"v".
Definition _value : ident := $"value".
Definition _t'1 : ident := 128%positive.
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
            (Tstruct _list noattr)) _first (tptr (Tstruct _item noattr)))
        (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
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
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
              (Tstruct _item noattr)) _next (tptr (Tstruct _item noattr)))
          (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
        (Sreturn (Some (Etempvar _n (tptr (Tstruct _item noattr)))))))))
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
  fn_temps := ((_n, (tptr (Tstruct _item noattr))) ::
               (_next, (tptr (Tstruct _item noattr))) :: nil);
  fn_body :=
(Ssequence
  (Sset _n
    (Efield
      (Ederef (Etempvar _l (tptr (Tstruct _list noattr)))
        (Tstruct _list noattr)) _first (tptr (Tstruct _item noattr))))
  (Ssequence
    (Swhile
      (Etempvar _n (tptr (Tstruct _item noattr)))
      (Ssequence
        (Sset _next
          (Efield
            (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
              (Tstruct _item noattr)) _next (tptr (Tstruct _item noattr))))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
          (Sset _n (Etempvar _next (tptr (Tstruct _item noattr)))))))
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))))
|}.

Definition f_list_add := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_l, (tptr (Tstruct _list noattr))) ::
                (_n, (tptr (Tstruct _item noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign
    (Efield
      (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
        (Tstruct _item noattr)) _next (tptr (Tstruct _item noattr)))
    (Efield
      (Ederef (Etempvar _l (tptr (Tstruct _list noattr)))
        (Tstruct _list noattr)) _first (tptr (Tstruct _item noattr))))
  (Sassign
    (Efield
      (Ederef (Etempvar _l (tptr (Tstruct _list noattr)))
        (Tstruct _list noattr)) _first (tptr (Tstruct _item noattr)))
    (Etempvar _n (tptr (Tstruct _item noattr)))))
|}.

Definition f_list_add_two := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_l, (tptr (Tstruct _list noattr))) ::
                (_a, (tptr (Tstruct _item noattr))) ::
                (_b, (tptr (Tstruct _item noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _list_add (Tfunction
                      ((tptr (Tstruct _list noattr)) ::
                       (tptr (Tstruct _item noattr)) :: nil) tvoid
                      cc_default))
    ((Etempvar _l (tptr (Tstruct _list noattr))) ::
     (Etempvar _a (tptr (Tstruct _item noattr))) :: nil))
  (Ssequence
    (Scall None
      (Evar _list_add (Tfunction
                        ((tptr (Tstruct _list noattr)) ::
                         (tptr (Tstruct _item noattr)) :: nil) tvoid
                        cc_default))
      ((Etempvar _l (tptr (Tstruct _list noattr))) ::
       (Etempvar _b (tptr (Tstruct _item noattr))) :: nil))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_ok_use_after := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) ::
               (_n, (tptr (Tstruct _item noattr))) :: (_v, tint) ::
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
                           (tptr (Tstruct _item noattr)) :: nil) tvoid
                          cc_default))
        ((Etempvar _l (tptr (Tstruct _list noattr))) ::
         (Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
              (Tstruct _item noattr)) _value tint)
          (Econst_int (Int.repr 2) tint))
        (Ssequence
          (Sset _v
            (Efield
              (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
                (Tstruct _item noattr)) _value tint))
          (Ssequence
            (Scall None
              (Evar _list_free (Tfunction
                                 ((tptr (Tstruct _list noattr)) :: nil) tvoid
                                 cc_default))
              ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
            (Sreturn (Some (Etempvar _v tint)))))))))
|}.

Definition f_ok_other_name := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) ::
               (_n, (tptr (Tstruct _item noattr))) ::
               (_m, (tptr (Tstruct _item noattr))) ::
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
        (Scall None
          (Evar _list_add (Tfunction
                            ((tptr (Tstruct _list noattr)) ::
                             (tptr (Tstruct _item noattr)) :: nil) tvoid
                            cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) ::
           (Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
        (Ssequence
          (Sassign
            (Efield
              (Ederef (Etempvar _m (tptr (Tstruct _item noattr)))
                (Tstruct _item noattr)) _value tint)
            (Econst_int (Int.repr 2) tint))
          (Ssequence
            (Sassign
              (Efield
                (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
                  (Tstruct _item noattr)) _value tint)
              (Efield
                (Ederef (Etempvar _m (tptr (Tstruct _item noattr)))
                  (Tstruct _item noattr)) _value tint))
            (Ssequence
              (Scall None
                (Evar _list_free (Tfunction
                                   ((tptr (Tstruct _list noattr)) :: nil)
                                   tvoid cc_default))
                ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
              (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))))
|}.

Definition f_ok_assigned_in_call := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) ::
               (_n, (tptr (Tstruct _item noattr))) ::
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
      (Ssequence
        (Ssequence
          (Scall (Some _t'2)
            (Evar _item_new (Tfunction (tint :: nil)
                              (tptr (Tstruct _item noattr)) cc_default))
            ((Econst_int (Int.repr 1) tint) :: nil))
          (Sset _t'3
            (Ecast (Etempvar _t'2 (tptr (Tstruct _item noattr)))
              (tptr (Tstruct _item noattr)))))
        (Sset _n (Etempvar _t'3 (tptr (Tstruct _item noattr)))))
      (Scall None
        (Evar _list_add (Tfunction
                          ((tptr (Tstruct _list noattr)) ::
                           (tptr (Tstruct _item noattr)) :: nil) tvoid
                          cc_default))
        ((Etempvar _l (tptr (Tstruct _list noattr))) ::
         (Etempvar _t'3 (tptr (Tstruct _item noattr))) :: nil)))
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
            (Tstruct _item noattr)) _value tint)
        (Econst_int (Int.repr 2) tint))
      (Ssequence
        (Scall None
          (Evar _list_free (Tfunction ((tptr (Tstruct _list noattr)) :: nil)
                             tvoid cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_ok_two := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) ::
               (_a, (tptr (Tstruct _item noattr))) ::
               (_b, (tptr (Tstruct _item noattr))) :: (_r, tint) ::
               (_t'4, tint) :: (_t'3, (tptr (Tstruct _item noattr))) ::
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
          (Sset _r (Etempvar _t'4 tint)))
        (Ssequence
          (Sassign
            (Efield
              (Ederef (Etempvar _a (tptr (Tstruct _item noattr)))
                (Tstruct _item noattr)) _value tint)
            (Efield
              (Ederef (Etempvar _b (tptr (Tstruct _item noattr)))
                (Tstruct _item noattr)) _value tint))
          (Ssequence
            (Scall None
              (Evar _list_free (Tfunction
                                 ((tptr (Tstruct _list noattr)) :: nil) tvoid
                                 cc_default))
              ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
            (Sreturn (Some (Etempvar _r tint)))))))))
|}.

Definition f_ok_loop := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) ::
               (_last, (tptr (Tstruct _item noattr))) :: (_i, tint) ::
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
    (Sset _last (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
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
              (Ssequence
                (Scall (Some _t'2)
                  (Evar _item_new (Tfunction (tint :: nil)
                                    (tptr (Tstruct _item noattr)) cc_default))
                  ((Etempvar _i tint) :: nil))
                (Sset _n (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
              (Ssequence
                (Scall None
                  (Evar _list_add (Tfunction
                                    ((tptr (Tstruct _list noattr)) ::
                                     (tptr (Tstruct _item noattr)) :: nil)
                                    tvoid cc_default))
                  ((Etempvar _l (tptr (Tstruct _list noattr))) ::
                   (Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
                (Ssequence
                  (Sassign
                    (Efield
                      (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
                        (Tstruct _item noattr)) _value tint)
                    (Etempvar _i tint))
                  (Sset _last (Etempvar _n (tptr (Tstruct _item noattr))))))))
          (Sset _i
            (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
              tint))))
      (Ssequence
        (Sifthenelse (Etempvar _last (tptr (Tstruct _item noattr)))
          (Sassign
            (Efield
              (Ederef (Etempvar _last (tptr (Tstruct _item noattr)))
                (Tstruct _item noattr)) _value tint)
            (Econst_int (Int.repr 7) tint))
          Sskip)
        (Ssequence
          (Scall None
            (Evar _list_free (Tfunction
                               ((tptr (Tstruct _list noattr)) :: nil) tvoid
                               cc_default))
            ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_ok_maybe := {|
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
      (Sifthenelse (Evar _choice tint)
        (Scall None
          (Evar _list_add (Tfunction
                            ((tptr (Tstruct _list noattr)) ::
                             (tptr (Tstruct _item noattr)) :: nil) tvoid
                            cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) ::
           (Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
        (Scall None
          (Evar _item_free (Tfunction ((tptr (Tstruct _item noattr)) :: nil)
                             tvoid cc_default))
          ((Etempvar _n (tptr (Tstruct _item noattr))) :: nil)))
      (Ssequence
        (Scall None
          (Evar _list_free (Tfunction ((tptr (Tstruct _list noattr)) :: nil)
                             tvoid cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_fill := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_l, (tptr (Tstruct _list noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_n, (tptr (Tstruct _item noattr))) ::
               (_t'1, (tptr (Tstruct _item noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _item_new (Tfunction (tint :: nil) (tptr (Tstruct _item noattr))
                        cc_default)) ((Econst_int (Int.repr 1) tint) :: nil))
    (Sset _n (Etempvar _t'1 (tptr (Tstruct _item noattr)))))
  (Ssequence
    (Scall None
      (Evar _list_add (Tfunction
                        ((tptr (Tstruct _list noattr)) ::
                         (tptr (Tstruct _item noattr)) :: nil) tvoid
                        cc_default))
      ((Etempvar _l (tptr (Tstruct _list noattr))) ::
       (Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
    (Sassign
      (Efield
        (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
          (Tstruct _item noattr)) _value tint)
      (Econst_int (Int.repr 3) tint))))
|}.

Definition f_ok_borrowed_list := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) ::
               (_t'1, (tptr (Tstruct _list noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _list_new (Tfunction nil (tptr (Tstruct _list noattr))
                        cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Scall None
      (Evar _fill (Tfunction ((tptr (Tstruct _list noattr)) :: nil) tvoid
                    cc_default))
      ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
    (Ssequence
      (Scall None
        (Evar _list_free (Tfunction ((tptr (Tstruct _list noattr)) :: nil)
                           tvoid cc_default))
        ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_bad_after_list := {|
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
                           (tptr (Tstruct _item noattr)) :: nil) tvoid
                          cc_default))
        ((Etempvar _l (tptr (Tstruct _list noattr))) ::
         (Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
      (Ssequence
        (Scall None
          (Evar _list_free (Tfunction ((tptr (Tstruct _list noattr)) :: nil)
                             tvoid cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
        (Sreturn (Some (Efield
                         (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
                           (Tstruct _item noattr)) _value tint)))))))
|}.

Definition f_bad_other_name := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) ::
               (_n, (tptr (Tstruct _item noattr))) ::
               (_m, (tptr (Tstruct _item noattr))) ::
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
        (Scall None
          (Evar _list_add (Tfunction
                            ((tptr (Tstruct _list noattr)) ::
                             (tptr (Tstruct _item noattr)) :: nil) tvoid
                            cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) ::
           (Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
        (Ssequence
          (Scall None
            (Evar _list_free (Tfunction
                               ((tptr (Tstruct _list noattr)) :: nil) tvoid
                               cc_default))
            ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
          (Sreturn (Some (Efield
                           (Ederef
                             (Etempvar _m (tptr (Tstruct _item noattr)))
                             (Tstruct _item noattr)) _value tint))))))))
|}.

Definition f_bad_free_after := {|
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
                           (tptr (Tstruct _item noattr)) :: nil) tvoid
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

Definition f_bad_add_twice := {|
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
                           (tptr (Tstruct _item noattr)) :: nil) tvoid
                          cc_default))
        ((Etempvar _l (tptr (Tstruct _list noattr))) ::
         (Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
      (Ssequence
        (Scall None
          (Evar _list_add (Tfunction
                            ((tptr (Tstruct _list noattr)) ::
                             (tptr (Tstruct _item noattr)) :: nil) tvoid
                            cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) ::
           (Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
        (Ssequence
          (Scall None
            (Evar _list_free (Tfunction
                               ((tptr (Tstruct _list noattr)) :: nil) tvoid
                               cc_default))
            ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_bad_other_list := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) ::
               (_k, (tptr (Tstruct _list noattr))) ::
               (_n, (tptr (Tstruct _item noattr))) ::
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
      (Sset _k (Etempvar _t'2 (tptr (Tstruct _list noattr)))))
    (Ssequence
      (Ssequence
        (Scall (Some _t'3)
          (Evar _item_new (Tfunction (tint :: nil)
                            (tptr (Tstruct _item noattr)) cc_default))
          ((Econst_int (Int.repr 1) tint) :: nil))
        (Sset _n (Etempvar _t'3 (tptr (Tstruct _item noattr)))))
      (Ssequence
        (Scall None
          (Evar _list_add (Tfunction
                            ((tptr (Tstruct _list noattr)) ::
                             (tptr (Tstruct _item noattr)) :: nil) tvoid
                            cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) ::
           (Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
        (Ssequence
          (Scall None
            (Evar _list_free (Tfunction
                               ((tptr (Tstruct _list noattr)) :: nil) tvoid
                               cc_default))
            ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
          (Ssequence
            (Sassign
              (Efield
                (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
                  (Tstruct _item noattr)) _value tint)
              (Econst_int (Int.repr 2) tint))
            (Ssequence
              (Scall None
                (Evar _list_free (Tfunction
                                   ((tptr (Tstruct _list noattr)) :: nil)
                                   tvoid cc_default))
                ((Etempvar _k (tptr (Tstruct _list noattr))) :: nil))
              (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))))
|}.

Definition f_bad_add_two_same := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) ::
               (_n, (tptr (Tstruct _item noattr))) :: (_r, tint) ::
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
      (Ssequence
        (Scall (Some _t'3)
          (Evar _list_add_two (Tfunction
                                ((tptr (Tstruct _list noattr)) ::
                                 (tptr (Tstruct _item noattr)) ::
                                 (tptr (Tstruct _item noattr)) :: nil) tint
                                cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) ::
           (Etempvar _n (tptr (Tstruct _item noattr))) ::
           (Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
        (Sset _r (Etempvar _t'3 tint)))
      (Ssequence
        (Scall None
          (Evar _list_free (Tfunction ((tptr (Tstruct _list noattr)) :: nil)
                             tvoid cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
        (Sreturn (Some (Etempvar _r tint)))))))
|}.

Definition f_bad_add_freed := {|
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
        (Evar _item_free (Tfunction ((tptr (Tstruct _item noattr)) :: nil)
                           tvoid cc_default))
        ((Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
      (Ssequence
        (Scall None
          (Evar _list_add (Tfunction
                            ((tptr (Tstruct _list noattr)) ::
                             (tptr (Tstruct _item noattr)) :: nil) tvoid
                            cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) ::
           (Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
        (Ssequence
          (Scall None
            (Evar _list_free (Tfunction
                               ((tptr (Tstruct _list noattr)) :: nil) tvoid
                               cc_default))
            ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_bad_to_freed_list := {|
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
        (Evar _list_free (Tfunction ((tptr (Tstruct _list noattr)) :: nil)
                           tvoid cc_default))
        ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
      (Ssequence
        (Scall None
          (Evar _list_add (Tfunction
                            ((tptr (Tstruct _list noattr)) ::
                             (tptr (Tstruct _item noattr)) :: nil) tvoid
                            cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) ::
           (Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_bad_loop := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_n, (tptr (Tstruct _item noattr))) :: (_i, tint) ::
               (_l, (tptr (Tstruct _list noattr))) ::
               (_t'2, (tptr (Tstruct _item noattr))) ::
               (_t'1, (tptr (Tstruct _list noattr))) :: nil);
  fn_body :=
(Ssequence
  (Sset _n (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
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
            (Ssequence
              (Scall (Some _t'1)
                (Evar _list_new (Tfunction nil (tptr (Tstruct _list noattr))
                                  cc_default)) nil)
              (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
            (Ssequence
              (Sifthenelse (Etempvar _n (tptr (Tstruct _item noattr)))
                (Sassign
                  (Efield
                    (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
                      (Tstruct _item noattr)) _value tint)
                  (Etempvar _i tint))
                Sskip)
              (Ssequence
                (Ssequence
                  (Scall (Some _t'2)
                    (Evar _item_new (Tfunction (tint :: nil)
                                      (tptr (Tstruct _item noattr))
                                      cc_default))
                    ((Etempvar _i tint) :: nil))
                  (Sset _n (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
                (Ssequence
                  (Scall None
                    (Evar _list_add (Tfunction
                                      ((tptr (Tstruct _list noattr)) ::
                                       (tptr (Tstruct _item noattr)) :: nil)
                                      tvoid cc_default))
                    ((Etempvar _l (tptr (Tstruct _list noattr))) ::
                     (Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
                  (Scall None
                    (Evar _list_free (Tfunction
                                       ((tptr (Tstruct _list noattr)) :: nil)
                                       tvoid cc_default))
                    ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil)))))))
        (Sset _i
          (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
            tint))))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_leak_list := {|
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
                           (tptr (Tstruct _item noattr)) :: nil) tvoid
                          cc_default))
        ((Etempvar _l (tptr (Tstruct _list noattr))) ::
         (Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
              (Tstruct _item noattr)) _value tint)
          (Econst_int (Int.repr 2) tint))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_leak_item := {|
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
      (Sifthenelse (Evar _choice tint)
        (Scall None
          (Evar _list_add (Tfunction
                            ((tptr (Tstruct _list noattr)) ::
                             (tptr (Tstruct _item noattr)) :: nil) tvoid
                            cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) ::
           (Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
        Sskip)
      (Ssequence
        (Scall None
          (Evar _list_free (Tfunction ((tptr (Tstruct _list noattr)) :: nil)
                             tvoid cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_strict_inner := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) ::
               (_n, (tptr (Tstruct _item noattr))) ::
               (_next, (tptr (Tstruct _item noattr))) ::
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
      (Sset _next
        (Efield
          (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
            (Tstruct _item noattr)) _next (tptr (Tstruct _item noattr))))
      (Ssequence
        (Scall None
          (Evar _list_add (Tfunction
                            ((tptr (Tstruct _list noattr)) ::
                             (tptr (Tstruct _item noattr)) :: nil) tvoid
                            cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) ::
           (Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
        (Ssequence
          (Sifthenelse (Etempvar _next (tptr (Tstruct _item noattr)))
            (Sassign
              (Efield
                (Ederef (Etempvar _next (tptr (Tstruct _item noattr)))
                  (Tstruct _item noattr)) _value tint)
              (Econst_int (Int.repr 2) tint))
            Sskip)
          (Ssequence
            (Scall None
              (Evar _list_free (Tfunction
                                 ((tptr (Tstruct _list noattr)) :: nil) tvoid
                                 cc_default))
              ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))
|}.

Definition f_main := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_t'9, tint) :: (_t'8, tint) :: (_t'7, tint) ::
               (_t'6, tint) :: (_t'5, tint) :: (_t'4, tint) ::
               (_t'3, tint) :: (_t'2, tint) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Sassign (Evar _choice tint) (Econst_int (Int.repr 1) tint))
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
                        (Evar _ok_use_after (Tfunction nil tint cc_default))
                        nil)
                      (Scall (Some _t'2)
                        (Evar _ok_other_name (Tfunction nil tint cc_default))
                        nil))
                    (Scall (Some _t'3)
                      (Evar _ok_assigned_in_call (Tfunction nil tint
                                                   cc_default)) nil))
                  (Scall (Some _t'4)
                    (Evar _ok_two (Tfunction nil tint cc_default)) nil))
                (Scall (Some _t'5)
                  (Evar _ok_loop (Tfunction nil tint cc_default)) nil))
              (Scall (Some _t'6)
                (Evar _ok_maybe (Tfunction nil tint cc_default)) nil))
            (Scall (Some _t'7)
              (Evar _ok_borrowed_list (Tfunction nil tint cc_default)) nil))
          (Scall (Some _t'8)
            (Evar _strict_inner (Tfunction nil tint cc_default)) nil))
        (Sifthenelse (Ebinop Oeq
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
                             (Etempvar _t'6 tint) tint) (Etempvar _t'7 tint)
                           tint) (Etempvar _t'8 tint) tint)
                       (Econst_int (Int.repr 2) tint) tint)
          (Sset _t'9 (Ecast (Econst_int (Int.repr 0) tint) tint))
          (Sset _t'9 (Ecast (Econst_int (Int.repr 1) tint) tint))))
      (Sreturn (Some (Etempvar _t'9 tint)))))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition composites : list composite_definition :=
(Composite _item Struct
   (Member_plain _value tint ::
    Member_plain _next (tptr (Tstruct _item noattr)) :: nil)
   noattr ::
 Composite _list Struct
   (Member_plain _first (tptr (Tstruct _item noattr)) :: nil)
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
 (_list_add_two, Gfun(Internal f_list_add_two)) ::
 (_ok_use_after, Gfun(Internal f_ok_use_after)) ::
 (_ok_other_name, Gfun(Internal f_ok_other_name)) ::
 (_ok_assigned_in_call, Gfun(Internal f_ok_assigned_in_call)) ::
 (_ok_two, Gfun(Internal f_ok_two)) ::
 (_ok_loop, Gfun(Internal f_ok_loop)) ::
 (_ok_maybe, Gfun(Internal f_ok_maybe)) :: (_fill, Gfun(Internal f_fill)) ::
 (_ok_borrowed_list, Gfun(Internal f_ok_borrowed_list)) ::
 (_bad_after_list, Gfun(Internal f_bad_after_list)) ::
 (_bad_other_name, Gfun(Internal f_bad_other_name)) ::
 (_bad_free_after, Gfun(Internal f_bad_free_after)) ::
 (_bad_add_twice, Gfun(Internal f_bad_add_twice)) ::
 (_bad_other_list, Gfun(Internal f_bad_other_list)) ::
 (_bad_add_two_same, Gfun(Internal f_bad_add_two_same)) ::
 (_bad_add_freed, Gfun(Internal f_bad_add_freed)) ::
 (_bad_to_freed_list, Gfun(Internal f_bad_to_freed_list)) ::
 (_bad_loop, Gfun(Internal f_bad_loop)) ::
 (_leak_list, Gfun(Internal f_leak_list)) ::
 (_leak_item, Gfun(Internal f_leak_item)) ::
 (_strict_inner, Gfun(Internal f_strict_inner)) ::
 (_main, Gfun(Internal f_main)) :: nil).

Definition public_idents : list ident :=
(_main :: _strict_inner :: _leak_item :: _leak_list :: _bad_loop ::
 _bad_to_freed_list :: _bad_add_freed :: _bad_add_two_same ::
 _bad_other_list :: _bad_add_twice :: _bad_free_after :: _bad_other_name ::
 _bad_after_list :: _ok_borrowed_list :: _ok_maybe :: _ok_loop :: _ok_two ::
 _ok_assigned_in_call :: _ok_other_name :: _ok_use_after :: _abort ::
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


