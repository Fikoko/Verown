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
  Definition source_file := "parts.c".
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
Definition ___stringlit_2 : ident := $"__stringlit_2".
Definition _abort : ident := $"abort".
Definition _bad_added_before : ident := $"bad_added_before".
Definition _bad_after : ident := $"bad_after".
Definition _bad_after_a_function : ident := $"bad_after_a_function".
Definition _bad_in_a_function : ident := $"bad_in_a_function".
Definition _bad_old_name : ident := $"bad_old_name".
Definition _bad_only_sometimes : ident := $"bad_only_sometimes".
Definition _bad_part_of_it : ident := $"bad_part_of_it".
Definition _bad_released : ident := $"bad_released".
Definition _bad_second_time : ident := $"bad_second_time".
Definition _bad_two_arguments : ident := $"bad_two_arguments".
Definition _choice : ident := $"choice".
Definition _first : ident := $"first".
Definition _free : ident := $"free".
Definition _helper : ident := $"helper".
Definition _helper_inside : ident := $"helper_inside".
Definition _helper_result : ident := $"helper_result".
Definition _helper_two : ident := $"helper_two".
Definition _i : ident := $"i".
Definition _item : ident := $"item".
Definition _item_free : ident := $"item_free".
Definition _item_new : ident := $"item_new".
Definition _item_rename : ident := $"item_rename".
Definition _k : ident := $"k".
Definition _l : ident := $"l".
Definition _list : ident := $"list".
Definition _list_add : ident := $"list_add".
Definition _list_detach : ident := $"list_detach".
Definition _list_find : ident := $"list_find".
Definition _list_free : ident := $"list_free".
Definition _list_new : ident := $"list_new".
Definition _list_remove : ident := $"list_remove".
Definition _list_replace : ident := $"list_replace".
Definition _list_three : ident := $"list_three".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _n : ident := $"n".
Definition _name : ident := $"name".
Definition _next : ident := $"next".
Definition _ok_before : ident := $"ok_before".
Definition _ok_detach : ident := $"ok_detach".
Definition _ok_found_again : ident := $"ok_found_again".
Definition _ok_in_a_function : ident := $"ok_in_a_function".
Definition _ok_in_a_loop : ident := $"ok_in_a_loop".
Definition _ok_other_list : ident := $"ok_other_list".
Definition _ok_rename : ident := $"ok_rename".
Definition _ok_replace : ident := $"ok_replace".
Definition _ok_result_of_a_function : ident := $"ok_result_of_a_function".
Definition _ok_sometimes : ident := $"ok_sometimes".
Definition _ok_twice : ident := $"ok_twice".
Definition _p : ident := $"p".
Definition _s : ident := $"s".
Definition _strcpy : ident := $"strcpy".
Definition _strict_other_item : ident := $"strict_other_item".
Definition _strlen : ident := $"strlen".
Definition _v : ident := $"v".
Definition _value : ident := $"value".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.
Definition _t'4 : ident := 131%positive.

Definition v___stringlit_1 := {|
  gvar_info := (tarray tschar 5);
  gvar_init := (Init_int8 (Int.repr 105) :: Init_int8 (Int.repr 116) ::
                Init_int8 (Int.repr 101) :: Init_int8 (Int.repr 109) ::
                Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_2 := {|
  gvar_info := (tarray tschar 6);
  gvar_init := (Init_int8 (Int.repr 111) :: Init_int8 (Int.repr 116) ::
                Init_int8 (Int.repr 104) :: Init_int8 (Int.repr 101) ::
                Init_int8 (Int.repr 114) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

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

Definition f_item_free := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, (tptr (Tstruct _item noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Efield
       (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
         (Tstruct _item noattr)) _name (tptr tschar)) :: nil))
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Etempvar _n (tptr (Tstruct _item noattr))) :: nil)))
|}.

Definition f_item_new := {|
  fn_return := (tptr (Tstruct _item noattr));
  fn_callconv := cc_default;
  fn_params := ((_value, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_n, (tptr (Tstruct _item noattr))) :: (_t'2, (tptr tvoid)) ::
               (_t'1, (tptr tvoid)) :: nil);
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
        (Ssequence
          (Scall (Some _t'2)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 8) tint) :: nil))
          (Sassign
            (Efield
              (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
                (Tstruct _item noattr)) _name (tptr tschar))
            (Etempvar _t'2 (tptr tvoid))))
        (Ssequence
          (Sifthenelse (Eunop Onotbool
                         (Efield
                           (Ederef
                             (Etempvar _n (tptr (Tstruct _item noattr)))
                             (Tstruct _item noattr)) _name (tptr tschar))
                         tint)
            (Scall None (Evar _abort (Tfunction nil tvoid cc_default)) nil)
            Sskip)
          (Ssequence
            (Scall None
              (Evar _strcpy (Tfunction
                              ((tptr tschar) :: (tptr tschar) :: nil)
                              (tptr tschar) cc_default))
              ((Efield
                 (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
                   (Tstruct _item noattr)) _name (tptr tschar)) ::
               (Evar ___stringlit_1 (tarray tschar 5)) :: nil))
            (Ssequence
              (Sassign
                (Efield
                  (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
                    (Tstruct _item noattr)) _next
                  (tptr (Tstruct _item noattr)))
                (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
              (Sreturn (Some (Etempvar _n (tptr (Tstruct _item noattr))))))))))))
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
            (Evar _item_free (Tfunction
                               ((tptr (Tstruct _item noattr)) :: nil) tvoid
                               cc_default))
            ((Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
          (Sset _n (Etempvar _next (tptr (Tstruct _item noattr)))))))
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))))
|}.

Definition f_list_find := {|
  fn_return := (tptr (Tstruct _item noattr));
  fn_callconv := cc_default;
  fn_params := ((_l, (tptr (Tstruct _list noattr))) :: (_value, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_n, (tptr (Tstruct _item noattr))) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Sset _n
    (Efield
      (Ederef (Etempvar _l (tptr (Tstruct _list noattr)))
        (Tstruct _list noattr)) _first (tptr (Tstruct _item noattr))))
  (Ssequence
    (Sloop
      (Ssequence
        (Ssequence
          (Sifthenelse (Etempvar _n (tptr (Tstruct _item noattr)))
            (Sset _t'1
              (Ecast
                (Ebinop One
                  (Efield
                    (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
                      (Tstruct _item noattr)) _value tint)
                  (Etempvar _value tint) tint) tbool))
            (Sset _t'1 (Econst_int (Int.repr 0) tint)))
          (Sifthenelse (Etempvar _t'1 tint) Sskip Sbreak))
        (Sset _n
          (Efield
            (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
              (Tstruct _item noattr)) _next (tptr (Tstruct _item noattr)))))
      Sskip)
    (Ssequence
      (Sifthenelse (Eunop Onotbool
                     (Etempvar _n (tptr (Tstruct _item noattr))) tint)
        (Scall None (Evar _abort (Tfunction nil tvoid cc_default)) nil)
        Sskip)
      (Sreturn (Some (Etempvar _n (tptr (Tstruct _item noattr))))))))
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

Definition f_list_detach := {|
  fn_return := (tptr (Tstruct _item noattr));
  fn_callconv := cc_default;
  fn_params := ((_l, (tptr (Tstruct _list noattr))) ::
                (_n, (tptr (Tstruct _item noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr (tptr (Tstruct _item noattr)))) :: nil);
  fn_body :=
(Ssequence
  (Sset _p
    (Eaddrof
      (Efield
        (Ederef (Etempvar _l (tptr (Tstruct _list noattr)))
          (Tstruct _list noattr)) _first (tptr (Tstruct _item noattr)))
      (tptr (tptr (Tstruct _item noattr)))))
  (Ssequence
    (Swhile
      (Ebinop One
        (Ederef (Etempvar _p (tptr (tptr (Tstruct _item noattr))))
          (tptr (Tstruct _item noattr)))
        (Etempvar _n (tptr (Tstruct _item noattr))) tint)
      (Sset _p
        (Eaddrof
          (Efield
            (Ederef
              (Ederef (Etempvar _p (tptr (tptr (Tstruct _item noattr))))
                (tptr (Tstruct _item noattr))) (Tstruct _item noattr)) _next
            (tptr (Tstruct _item noattr)))
          (tptr (tptr (Tstruct _item noattr))))))
    (Ssequence
      (Sassign
        (Ederef (Etempvar _p (tptr (tptr (Tstruct _item noattr))))
          (tptr (Tstruct _item noattr)))
        (Efield
          (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
            (Tstruct _item noattr)) _next (tptr (Tstruct _item noattr))))
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
              (Tstruct _item noattr)) _next (tptr (Tstruct _item noattr)))
          (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
        (Sreturn (Some (Etempvar _n (tptr (Tstruct _item noattr)))))))))
|}.

Definition f_list_remove := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_l, (tptr (Tstruct _list noattr))) :: (_value, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'2, (tptr (Tstruct _item noattr))) ::
               (_t'1, (tptr (Tstruct _item noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _list_find (Tfunction
                         ((tptr (Tstruct _list noattr)) :: tint :: nil)
                         (tptr (Tstruct _item noattr)) cc_default))
      ((Etempvar _l (tptr (Tstruct _list noattr))) ::
       (Etempvar _value tint) :: nil))
    (Scall (Some _t'2)
      (Evar _list_detach (Tfunction
                           ((tptr (Tstruct _list noattr)) ::
                            (tptr (Tstruct _item noattr)) :: nil)
                           (tptr (Tstruct _item noattr)) cc_default))
      ((Etempvar _l (tptr (Tstruct _list noattr))) ::
       (Etempvar _t'1 (tptr (Tstruct _item noattr))) :: nil)))
  (Scall None
    (Evar _item_free (Tfunction ((tptr (Tstruct _item noattr)) :: nil) tvoid
                       cc_default))
    ((Etempvar _t'2 (tptr (Tstruct _item noattr))) :: nil)))
|}.

Definition f_list_replace := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_l, (tptr (Tstruct _list noattr))) :: (_value, tint) ::
                (_n, (tptr (Tstruct _item noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _list_remove (Tfunction
                         ((tptr (Tstruct _list noattr)) :: tint :: nil) tvoid
                         cc_default))
    ((Etempvar _l (tptr (Tstruct _list noattr))) :: (Etempvar _value tint) ::
     nil))
  (Scall None
    (Evar _list_add (Tfunction
                      ((tptr (Tstruct _list noattr)) ::
                       (tptr (Tstruct _item noattr)) :: nil) tvoid
                      cc_default))
    ((Etempvar _l (tptr (Tstruct _list noattr))) ::
     (Etempvar _n (tptr (Tstruct _item noattr))) :: nil)))
|}.

Definition f_item_rename := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_n, (tptr (Tstruct _item noattr))) ::
                (_name, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := ((_s, (tptr tschar)) :: (_t'2, (tptr tvoid)) ::
               (_t'1, tulong) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _strlen (Tfunction ((tptr tschar) :: nil) tulong cc_default))
        ((Etempvar _name (tptr tschar)) :: nil))
      (Scall (Some _t'2)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Ebinop Oadd (Etempvar _t'1 tulong) (Econst_int (Int.repr 1) tint)
           tulong) :: nil)))
    (Sset _s (Etempvar _t'2 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _s (tptr tschar)) tint)
      (Scall None (Evar _abort (Tfunction nil tvoid cc_default)) nil)
      Sskip)
    (Ssequence
      (Scall None
        (Evar _strcpy (Tfunction ((tptr tschar) :: (tptr tschar) :: nil)
                        (tptr tschar) cc_default))
        ((Etempvar _s (tptr tschar)) :: (Etempvar _name (tptr tschar)) ::
         nil))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield
             (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
               (Tstruct _item noattr)) _name (tptr tschar)) :: nil))
        (Ssequence
          (Sassign
            (Efield
              (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
                (Tstruct _item noattr)) _name (tptr tschar))
            (Etempvar _s (tptr tschar)))
          (Sreturn (Some (Etempvar _s (tptr tschar)))))))))
|}.

Definition f_list_three := {|
  fn_return := (tptr (Tstruct _list noattr));
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) ::
               (_t'4, (tptr (Tstruct _item noattr))) ::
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
        ((Econst_int (Int.repr 3) tint) :: nil))
      (Scall None
        (Evar _list_add (Tfunction
                          ((tptr (Tstruct _list noattr)) ::
                           (tptr (Tstruct _item noattr)) :: nil) tvoid
                          cc_default))
        ((Etempvar _l (tptr (Tstruct _list noattr))) ::
         (Etempvar _t'2 (tptr (Tstruct _item noattr))) :: nil)))
    (Ssequence
      (Ssequence
        (Scall (Some _t'3)
          (Evar _item_new (Tfunction (tint :: nil)
                            (tptr (Tstruct _item noattr)) cc_default))
          ((Econst_int (Int.repr 2) tint) :: nil))
        (Scall None
          (Evar _list_add (Tfunction
                            ((tptr (Tstruct _list noattr)) ::
                             (tptr (Tstruct _item noattr)) :: nil) tvoid
                            cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) ::
           (Etempvar _t'3 (tptr (Tstruct _item noattr))) :: nil)))
      (Ssequence
        (Ssequence
          (Scall (Some _t'4)
            (Evar _item_new (Tfunction (tint :: nil)
                              (tptr (Tstruct _item noattr)) cc_default))
            ((Econst_int (Int.repr 1) tint) :: nil))
          (Scall None
            (Evar _list_add (Tfunction
                              ((tptr (Tstruct _list noattr)) ::
                               (tptr (Tstruct _item noattr)) :: nil) tvoid
                              cc_default))
            ((Etempvar _l (tptr (Tstruct _list noattr))) ::
             (Etempvar _t'4 (tptr (Tstruct _item noattr))) :: nil)))
        (Sreturn (Some (Etempvar _l (tptr (Tstruct _list noattr)))))))))
|}.

Definition f_ok_before := {|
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
      (Evar _list_three (Tfunction nil (tptr (Tstruct _list noattr))
                          cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _list_find (Tfunction
                           ((tptr (Tstruct _list noattr)) :: tint :: nil)
                           (tptr (Tstruct _item noattr)) cc_default))
        ((Etempvar _l (tptr (Tstruct _list noattr))) ::
         (Econst_int (Int.repr 1) tint) :: nil))
      (Sset _n (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
    (Ssequence
      (Sset _v
        (Efield
          (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
            (Tstruct _item noattr)) _value tint))
      (Ssequence
        (Scall None
          (Evar _list_remove (Tfunction
                               ((tptr (Tstruct _list noattr)) :: tint :: nil)
                               tvoid cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) ::
           (Econst_int (Int.repr 1) tint) :: nil))
        (Ssequence
          (Scall None
            (Evar _list_free (Tfunction
                               ((tptr (Tstruct _list noattr)) :: nil) tvoid
                               cc_default))
            ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
          (Sreturn (Some (Ebinop Osub (Etempvar _v tint)
                           (Econst_int (Int.repr 1) tint) tint))))))))
|}.

Definition f_ok_found_again := {|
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
      (Evar _list_three (Tfunction nil (tptr (Tstruct _list noattr))
                          cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _list_find (Tfunction
                           ((tptr (Tstruct _list noattr)) :: tint :: nil)
                           (tptr (Tstruct _item noattr)) cc_default))
        ((Etempvar _l (tptr (Tstruct _list noattr))) ::
         (Econst_int (Int.repr 2) tint) :: nil))
      (Sset _n (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
    (Ssequence
      (Scall None
        (Evar _list_remove (Tfunction
                             ((tptr (Tstruct _list noattr)) :: tint :: nil)
                             tvoid cc_default))
        ((Etempvar _l (tptr (Tstruct _list noattr))) ::
         (Econst_int (Int.repr 1) tint) :: nil))
      (Ssequence
        (Ssequence
          (Scall (Some _t'3)
            (Evar _list_find (Tfunction
                               ((tptr (Tstruct _list noattr)) :: tint :: nil)
                               (tptr (Tstruct _item noattr)) cc_default))
            ((Etempvar _l (tptr (Tstruct _list noattr))) ::
             (Econst_int (Int.repr 2) tint) :: nil))
          (Sset _n (Etempvar _t'3 (tptr (Tstruct _item noattr)))))
        (Ssequence
          (Sassign
            (Efield
              (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
                (Tstruct _item noattr)) _value tint)
            (Econst_int (Int.repr 5) tint))
          (Ssequence
            (Scall None
              (Evar _list_free (Tfunction
                                 ((tptr (Tstruct _list noattr)) :: nil) tvoid
                                 cc_default))
              ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))
|}.

Definition f_ok_twice := {|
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
      (Evar _list_three (Tfunction nil (tptr (Tstruct _list noattr))
                          cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Scall None
      (Evar _list_remove (Tfunction
                           ((tptr (Tstruct _list noattr)) :: tint :: nil)
                           tvoid cc_default))
      ((Etempvar _l (tptr (Tstruct _list noattr))) ::
       (Econst_int (Int.repr 1) tint) :: nil))
    (Ssequence
      (Scall None
        (Evar _list_remove (Tfunction
                             ((tptr (Tstruct _list noattr)) :: tint :: nil)
                             tvoid cc_default))
        ((Etempvar _l (tptr (Tstruct _list noattr))) ::
         (Econst_int (Int.repr 2) tint) :: nil))
      (Ssequence
        (Scall None
          (Evar _list_free (Tfunction ((tptr (Tstruct _list noattr)) :: nil)
                             tvoid cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_ok_in_a_loop := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) :: (_i, tint) ::
               (_n, (tptr (Tstruct _item noattr))) ::
               (_t'2, (tptr (Tstruct _item noattr))) ::
               (_t'1, (tptr (Tstruct _list noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _list_three (Tfunction nil (tptr (Tstruct _list noattr))
                          cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Sset _i (Econst_int (Int.repr 1) tint))
      (Sloop
        (Ssequence
          (Sifthenelse (Ebinop Ole (Etempvar _i tint)
                         (Econst_int (Int.repr 3) tint) tint)
            Sskip
            Sbreak)
          (Ssequence
            (Ssequence
              (Scall (Some _t'2)
                (Evar _list_find (Tfunction
                                   ((tptr (Tstruct _list noattr)) :: tint ::
                                    nil) (tptr (Tstruct _item noattr))
                                   cc_default))
                ((Etempvar _l (tptr (Tstruct _list noattr))) ::
                 (Etempvar _i tint) :: nil))
              (Sset _n (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
            (Ssequence
              (Sassign
                (Efield
                  (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
                    (Tstruct _item noattr)) _value tint)
                (Ebinop Oadd
                  (Efield
                    (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
                      (Tstruct _item noattr)) _value tint)
                  (Econst_int (Int.repr 0) tint) tint))
              (Scall None
                (Evar _list_remove (Tfunction
                                     ((tptr (Tstruct _list noattr)) ::
                                      tint :: nil) tvoid cc_default))
                ((Etempvar _l (tptr (Tstruct _list noattr))) ::
                 (Etempvar _i tint) :: nil)))))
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

Definition f_ok_detach := {|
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
      (Evar _list_three (Tfunction nil (tptr (Tstruct _list noattr))
                          cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _list_find (Tfunction
                             ((tptr (Tstruct _list noattr)) :: tint :: nil)
                             (tptr (Tstruct _item noattr)) cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) ::
           (Econst_int (Int.repr 2) tint) :: nil))
        (Scall (Some _t'3)
          (Evar _list_detach (Tfunction
                               ((tptr (Tstruct _list noattr)) ::
                                (tptr (Tstruct _item noattr)) :: nil)
                               (tptr (Tstruct _item noattr)) cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) ::
           (Etempvar _t'2 (tptr (Tstruct _item noattr))) :: nil)))
      (Sset _n (Etempvar _t'3 (tptr (Tstruct _item noattr)))))
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
            (Tstruct _item noattr)) _value tint)
        (Econst_int (Int.repr 7) tint))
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

Definition f_ok_replace := {|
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
      (Evar _list_three (Tfunction nil (tptr (Tstruct _list noattr))
                          cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _item_new (Tfunction (tint :: nil)
                          (tptr (Tstruct _item noattr)) cc_default))
        ((Econst_int (Int.repr 4) tint) :: nil))
      (Sset _n (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
    (Ssequence
      (Scall None
        (Evar _list_replace (Tfunction
                              ((tptr (Tstruct _list noattr)) :: tint ::
                               (tptr (Tstruct _item noattr)) :: nil) tvoid
                              cc_default))
        ((Etempvar _l (tptr (Tstruct _list noattr))) ::
         (Econst_int (Int.repr 2) tint) ::
         (Etempvar _n (tptr (Tstruct _item noattr))) :: nil))
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
              (Tstruct _item noattr)) _value tint)
          (Econst_int (Int.repr 5) tint))
        (Ssequence
          (Scall None
            (Evar _list_free (Tfunction
                               ((tptr (Tstruct _list noattr)) :: nil) tvoid
                               cc_default))
            ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_ok_rename := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) ::
               (_n, (tptr (Tstruct _item noattr))) :: (_s, (tptr tschar)) ::
               (_t'3, (tptr tschar)) ::
               (_t'2, (tptr (Tstruct _item noattr))) ::
               (_t'1, (tptr (Tstruct _list noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _list_three (Tfunction nil (tptr (Tstruct _list noattr))
                          cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _list_find (Tfunction
                           ((tptr (Tstruct _list noattr)) :: tint :: nil)
                           (tptr (Tstruct _item noattr)) cc_default))
        ((Etempvar _l (tptr (Tstruct _list noattr))) ::
         (Econst_int (Int.repr 2) tint) :: nil))
      (Sset _n (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
    (Ssequence
      (Ssequence
        (Scall (Some _t'3)
          (Evar _item_rename (Tfunction
                               ((tptr (Tstruct _item noattr)) ::
                                (tptr tschar) :: nil) (tptr tschar)
                               cc_default))
          ((Etempvar _n (tptr (Tstruct _item noattr))) ::
           (Evar ___stringlit_2 (tarray tschar 6)) :: nil))
        (Sset _s (Etempvar _t'3 (tptr tschar))))
      (Ssequence
        (Sassign
          (Ederef
            (Ebinop Oadd (Etempvar _s (tptr tschar))
              (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
          (Econst_int (Int.repr 79) tint))
        (Ssequence
          (Sassign
            (Efield
              (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
                (Tstruct _item noattr)) _value tint)
            (Econst_int (Int.repr 5) tint))
          (Ssequence
            (Scall None
              (Evar _list_free (Tfunction
                                 ((tptr (Tstruct _list noattr)) :: nil) tvoid
                                 cc_default))
              ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))
|}.

Definition f_ok_other_list := {|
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
      (Evar _list_three (Tfunction nil (tptr (Tstruct _list noattr))
                          cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _list_three (Tfunction nil (tptr (Tstruct _list noattr))
                            cc_default)) nil)
      (Sset _k (Etempvar _t'2 (tptr (Tstruct _list noattr)))))
    (Ssequence
      (Ssequence
        (Scall (Some _t'3)
          (Evar _list_find (Tfunction
                             ((tptr (Tstruct _list noattr)) :: tint :: nil)
                             (tptr (Tstruct _item noattr)) cc_default))
          ((Etempvar _k (tptr (Tstruct _list noattr))) ::
           (Econst_int (Int.repr 2) tint) :: nil))
        (Sset _n (Etempvar _t'3 (tptr (Tstruct _item noattr)))))
      (Ssequence
        (Scall None
          (Evar _list_remove (Tfunction
                               ((tptr (Tstruct _list noattr)) :: tint :: nil)
                               tvoid cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) ::
           (Econst_int (Int.repr 2) tint) :: nil))
        (Ssequence
          (Sassign
            (Efield
              (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
                (Tstruct _item noattr)) _value tint)
            (Econst_int (Int.repr 5) tint))
          (Ssequence
            (Scall None
              (Evar _list_free (Tfunction
                                 ((tptr (Tstruct _list noattr)) :: nil) tvoid
                                 cc_default))
              ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
            (Ssequence
              (Scall None
                (Evar _list_free (Tfunction
                                   ((tptr (Tstruct _list noattr)) :: nil)
                                   tvoid cc_default))
                ((Etempvar _k (tptr (Tstruct _list noattr))) :: nil))
              (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))))
|}.

Definition f_helper := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_l, (tptr (Tstruct _list noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr (Tstruct _item noattr))) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _list_remove (Tfunction
                         ((tptr (Tstruct _list noattr)) :: tint :: nil) tvoid
                         cc_default))
    ((Etempvar _l (tptr (Tstruct _list noattr))) ::
     (Econst_int (Int.repr 1) tint) :: nil))
  (Ssequence
    (Scall (Some _t'1)
      (Evar _list_find (Tfunction
                         ((tptr (Tstruct _list noattr)) :: tint :: nil)
                         (tptr (Tstruct _item noattr)) cc_default))
      ((Etempvar _l (tptr (Tstruct _list noattr))) ::
       (Econst_int (Int.repr 2) tint) :: nil))
    (Sassign
      (Efield
        (Ederef (Etempvar _t'1 (tptr (Tstruct _item noattr)))
          (Tstruct _item noattr)) _value tint)
      (Econst_int (Int.repr 5) tint))))
|}.

Definition f_ok_in_a_function := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) ::
               (_t'2, (tptr (Tstruct _item noattr))) ::
               (_t'1, (tptr (Tstruct _list noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _list_three (Tfunction nil (tptr (Tstruct _list noattr))
                          cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Scall None
      (Evar _helper (Tfunction ((tptr (Tstruct _list noattr)) :: nil) tvoid
                      cc_default))
      ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _list_find (Tfunction
                             ((tptr (Tstruct _list noattr)) :: tint :: nil)
                             (tptr (Tstruct _item noattr)) cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) ::
           (Econst_int (Int.repr 3) tint) :: nil))
        (Sassign
          (Efield
            (Ederef (Etempvar _t'2 (tptr (Tstruct _item noattr)))
              (Tstruct _item noattr)) _value tint)
          (Econst_int (Int.repr 6) tint)))
      (Ssequence
        (Scall None
          (Evar _list_free (Tfunction ((tptr (Tstruct _list noattr)) :: nil)
                             tvoid cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_helper_result := {|
  fn_return := (tptr (Tstruct _item noattr));
  fn_callconv := cc_default;
  fn_params := ((_l, (tptr (Tstruct _list noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr (Tstruct _item noattr))) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _list_remove (Tfunction
                         ((tptr (Tstruct _list noattr)) :: tint :: nil) tvoid
                         cc_default))
    ((Etempvar _l (tptr (Tstruct _list noattr))) ::
     (Econst_int (Int.repr 1) tint) :: nil))
  (Ssequence
    (Scall (Some _t'1)
      (Evar _list_find (Tfunction
                         ((tptr (Tstruct _list noattr)) :: tint :: nil)
                         (tptr (Tstruct _item noattr)) cc_default))
      ((Etempvar _l (tptr (Tstruct _list noattr))) ::
       (Econst_int (Int.repr 2) tint) :: nil))
    (Sreturn (Some (Etempvar _t'1 (tptr (Tstruct _item noattr)))))))
|}.

Definition f_ok_result_of_a_function := {|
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
      (Evar _list_three (Tfunction nil (tptr (Tstruct _list noattr))
                          cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _helper_result (Tfunction
                               ((tptr (Tstruct _list noattr)) :: nil)
                               (tptr (Tstruct _item noattr)) cc_default))
        ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
      (Sset _n (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
            (Tstruct _item noattr)) _value tint)
        (Econst_int (Int.repr 5) tint))
      (Ssequence
        (Scall None
          (Evar _list_free (Tfunction ((tptr (Tstruct _list noattr)) :: nil)
                             tvoid cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_ok_sometimes := {|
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
      (Evar _list_three (Tfunction nil (tptr (Tstruct _list noattr))
                          cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _list_find (Tfunction
                           ((tptr (Tstruct _list noattr)) :: tint :: nil)
                           (tptr (Tstruct _item noattr)) cc_default))
        ((Etempvar _l (tptr (Tstruct _list noattr))) ::
         (Econst_int (Int.repr 2) tint) :: nil))
      (Sset _n (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
    (Ssequence
      (Sifthenelse (Evar _choice tint)
        (Scall None
          (Evar _list_remove (Tfunction
                               ((tptr (Tstruct _list noattr)) :: tint :: nil)
                               tvoid cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) ::
           (Econst_int (Int.repr 1) tint) :: nil))
        (Sassign
          (Efield
            (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
              (Tstruct _item noattr)) _value tint)
          (Econst_int (Int.repr 5) tint)))
      (Ssequence
        (Scall None
          (Evar _list_free (Tfunction ((tptr (Tstruct _list noattr)) :: nil)
                             tvoid cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_bad_after := {|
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
      (Evar _list_three (Tfunction nil (tptr (Tstruct _list noattr))
                          cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _list_find (Tfunction
                           ((tptr (Tstruct _list noattr)) :: tint :: nil)
                           (tptr (Tstruct _item noattr)) cc_default))
        ((Etempvar _l (tptr (Tstruct _list noattr))) ::
         (Econst_int (Int.repr 1) tint) :: nil))
      (Sset _n (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
    (Ssequence
      (Scall None
        (Evar _list_remove (Tfunction
                             ((tptr (Tstruct _list noattr)) :: tint :: nil)
                             tvoid cc_default))
        ((Etempvar _l (tptr (Tstruct _list noattr))) ::
         (Econst_int (Int.repr 1) tint) :: nil))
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

Definition f_bad_part_of_it := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) ::
               (_n, (tptr (Tstruct _item noattr))) :: (_s, (tptr tschar)) ::
               (_t'2, (tptr (Tstruct _item noattr))) ::
               (_t'1, (tptr (Tstruct _list noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _list_three (Tfunction nil (tptr (Tstruct _list noattr))
                          cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _list_find (Tfunction
                           ((tptr (Tstruct _list noattr)) :: tint :: nil)
                           (tptr (Tstruct _item noattr)) cc_default))
        ((Etempvar _l (tptr (Tstruct _list noattr))) ::
         (Econst_int (Int.repr 1) tint) :: nil))
      (Sset _n (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
    (Ssequence
      (Sset _s
        (Efield
          (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
            (Tstruct _item noattr)) _name (tptr tschar)))
      (Ssequence
        (Scall None
          (Evar _list_remove (Tfunction
                               ((tptr (Tstruct _list noattr)) :: tint :: nil)
                               tvoid cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) ::
           (Econst_int (Int.repr 1) tint) :: nil))
        (Ssequence
          (Sassign
            (Ederef
              (Ebinop Oadd (Etempvar _s (tptr tschar))
                (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
            (Econst_int (Int.repr 73) tint))
          (Ssequence
            (Scall None
              (Evar _list_free (Tfunction
                                 ((tptr (Tstruct _list noattr)) :: nil) tvoid
                                 cc_default))
              ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))
|}.

Definition f_bad_old_name := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) ::
               (_n, (tptr (Tstruct _item noattr))) :: (_s, (tptr tschar)) ::
               (_t'2, (tptr (Tstruct _item noattr))) ::
               (_t'1, (tptr (Tstruct _list noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _list_three (Tfunction nil (tptr (Tstruct _list noattr))
                          cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _list_find (Tfunction
                           ((tptr (Tstruct _list noattr)) :: tint :: nil)
                           (tptr (Tstruct _item noattr)) cc_default))
        ((Etempvar _l (tptr (Tstruct _list noattr))) ::
         (Econst_int (Int.repr 1) tint) :: nil))
      (Sset _n (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
    (Ssequence
      (Sset _s
        (Efield
          (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
            (Tstruct _item noattr)) _name (tptr tschar)))
      (Ssequence
        (Scall None
          (Evar _item_rename (Tfunction
                               ((tptr (Tstruct _item noattr)) ::
                                (tptr tschar) :: nil) (tptr tschar)
                               cc_default))
          ((Etempvar _n (tptr (Tstruct _item noattr))) ::
           (Evar ___stringlit_2 (tarray tschar 6)) :: nil))
        (Ssequence
          (Sassign
            (Ederef
              (Ebinop Oadd (Etempvar _s (tptr tschar))
                (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
            (Econst_int (Int.repr 73) tint))
          (Ssequence
            (Scall None
              (Evar _list_free (Tfunction
                                 ((tptr (Tstruct _list noattr)) :: nil) tvoid
                                 cc_default))
              ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))
|}.

Definition f_bad_added_before := {|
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
          (Evar _list_remove (Tfunction
                               ((tptr (Tstruct _list noattr)) :: tint :: nil)
                               tvoid cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) ::
           (Econst_int (Int.repr 1) tint) :: nil))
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
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))
|}.

Definition f_bad_second_time := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) ::
               (_n, (tptr (Tstruct _item noattr))) :: (_i, tint) ::
               (_t'2, (tptr (Tstruct _item noattr))) ::
               (_t'1, (tptr (Tstruct _list noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _list_three (Tfunction nil (tptr (Tstruct _list noattr))
                          cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _list_find (Tfunction
                           ((tptr (Tstruct _list noattr)) :: tint :: nil)
                           (tptr (Tstruct _item noattr)) cc_default))
        ((Etempvar _l (tptr (Tstruct _list noattr))) ::
         (Econst_int (Int.repr 1) tint) :: nil))
      (Sset _n (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
    (Ssequence
      (Ssequence
        (Sset _i (Econst_int (Int.repr 1) tint))
        (Sloop
          (Ssequence
            (Sifthenelse (Ebinop Ole (Etempvar _i tint)
                           (Econst_int (Int.repr 2) tint) tint)
              Sskip
              Sbreak)
            (Ssequence
              (Sassign
                (Efield
                  (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
                    (Tstruct _item noattr)) _value tint) (Etempvar _i tint))
              (Scall None
                (Evar _list_remove (Tfunction
                                     ((tptr (Tstruct _list noattr)) ::
                                      tint :: nil) tvoid cc_default))
                ((Etempvar _l (tptr (Tstruct _list noattr))) ::
                 (Etempvar _i tint) :: nil))))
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

Definition f_bad_after_a_function := {|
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
      (Evar _list_three (Tfunction nil (tptr (Tstruct _list noattr))
                          cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _list_find (Tfunction
                           ((tptr (Tstruct _list noattr)) :: tint :: nil)
                           (tptr (Tstruct _item noattr)) cc_default))
        ((Etempvar _l (tptr (Tstruct _list noattr))) ::
         (Econst_int (Int.repr 1) tint) :: nil))
      (Sset _n (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
    (Ssequence
      (Scall None
        (Evar _helper (Tfunction ((tptr (Tstruct _list noattr)) :: nil) tvoid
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
                               ((tptr (Tstruct _list noattr)) :: nil) tvoid
                               cc_default))
            ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_bad_only_sometimes := {|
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
      (Evar _list_three (Tfunction nil (tptr (Tstruct _list noattr))
                          cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _list_find (Tfunction
                           ((tptr (Tstruct _list noattr)) :: tint :: nil)
                           (tptr (Tstruct _item noattr)) cc_default))
        ((Etempvar _l (tptr (Tstruct _list noattr))) ::
         (Econst_int (Int.repr 2) tint) :: nil))
      (Sset _n (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
    (Ssequence
      (Sifthenelse (Evar _choice tint)
        (Scall None
          (Evar _list_remove (Tfunction
                               ((tptr (Tstruct _list noattr)) :: tint :: nil)
                               tvoid cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) ::
           (Econst_int (Int.repr 2) tint) :: nil))
        Sskip)
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
              (Tstruct _item noattr)) _value tint)
          (Econst_int (Int.repr 5) tint))
        (Ssequence
          (Scall None
            (Evar _list_free (Tfunction
                               ((tptr (Tstruct _list noattr)) :: nil) tvoid
                               cc_default))
            ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_helper_two := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_l, (tptr (Tstruct _list noattr))) ::
                (_n, (tptr (Tstruct _item noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _list_remove (Tfunction
                         ((tptr (Tstruct _list noattr)) :: tint :: nil) tvoid
                         cc_default))
    ((Etempvar _l (tptr (Tstruct _list noattr))) ::
     (Econst_int (Int.repr 1) tint) :: nil))
  (Sreturn (Some (Efield
                   (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
                     (Tstruct _item noattr)) _value tint))))
|}.

Definition f_bad_two_arguments := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_l, (tptr (Tstruct _list noattr))) :: (_v, tint) ::
               (_t'3, tint) :: (_t'2, (tptr (Tstruct _item noattr))) ::
               (_t'1, (tptr (Tstruct _list noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _list_three (Tfunction nil (tptr (Tstruct _list noattr))
                          cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _list_find (Tfunction
                             ((tptr (Tstruct _list noattr)) :: tint :: nil)
                             (tptr (Tstruct _item noattr)) cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) ::
           (Econst_int (Int.repr 1) tint) :: nil))
        (Scall (Some _t'3)
          (Evar _helper_two (Tfunction
                              ((tptr (Tstruct _list noattr)) ::
                               (tptr (Tstruct _item noattr)) :: nil) tint
                              cc_default))
          ((Etempvar _l (tptr (Tstruct _list noattr))) ::
           (Etempvar _t'2 (tptr (Tstruct _item noattr))) :: nil)))
      (Sset _v (Etempvar _t'3 tint)))
    (Ssequence
      (Scall None
        (Evar _list_free (Tfunction ((tptr (Tstruct _list noattr)) :: nil)
                           tvoid cc_default))
        ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
      (Sreturn (Some (Etempvar _v tint))))))
|}.

Definition f_helper_inside := {|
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
      (Evar _list_three (Tfunction nil (tptr (Tstruct _list noattr))
                          cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _list_find (Tfunction
                           ((tptr (Tstruct _list noattr)) :: tint :: nil)
                           (tptr (Tstruct _item noattr)) cc_default))
        ((Etempvar _l (tptr (Tstruct _list noattr))) ::
         (Econst_int (Int.repr 1) tint) :: nil))
      (Sset _n (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
    (Ssequence
      (Scall None
        (Evar _list_remove (Tfunction
                             ((tptr (Tstruct _list noattr)) :: tint :: nil)
                             tvoid cc_default))
        ((Etempvar _l (tptr (Tstruct _list noattr))) ::
         (Econst_int (Int.repr 1) tint) :: nil))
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
          (Sreturn (Some (Etempvar _v tint))))))))
|}.

Definition f_bad_in_a_function := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall (Some _t'1) (Evar _helper_inside (Tfunction nil tint cc_default))
    nil)
  (Sreturn (Some (Etempvar _t'1 tint))))
|}.

Definition f_bad_released := {|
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
      (Evar _list_three (Tfunction nil (tptr (Tstruct _list noattr))
                          cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Scall None
      (Evar _list_free (Tfunction ((tptr (Tstruct _list noattr)) :: nil)
                         tvoid cc_default))
      ((Etempvar _l (tptr (Tstruct _list noattr))) :: nil))
    (Ssequence
      (Scall None
        (Evar _list_remove (Tfunction
                             ((tptr (Tstruct _list noattr)) :: tint :: nil)
                             tvoid cc_default))
        ((Etempvar _l (tptr (Tstruct _list noattr))) ::
         (Econst_int (Int.repr 1) tint) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_strict_other_item := {|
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
      (Evar _list_three (Tfunction nil (tptr (Tstruct _list noattr))
                          cc_default)) nil)
    (Sset _l (Etempvar _t'1 (tptr (Tstruct _list noattr)))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2)
        (Evar _list_find (Tfunction
                           ((tptr (Tstruct _list noattr)) :: tint :: nil)
                           (tptr (Tstruct _item noattr)) cc_default))
        ((Etempvar _l (tptr (Tstruct _list noattr))) ::
         (Econst_int (Int.repr 2) tint) :: nil))
      (Sset _n (Etempvar _t'2 (tptr (Tstruct _item noattr)))))
    (Ssequence
      (Scall None
        (Evar _list_remove (Tfunction
                             ((tptr (Tstruct _list noattr)) :: tint :: nil)
                             tvoid cc_default))
        ((Etempvar _l (tptr (Tstruct _list noattr))) ::
         (Econst_int (Int.repr 1) tint) :: nil))
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _n (tptr (Tstruct _item noattr)))
              (Tstruct _item noattr)) _value tint)
          (Econst_int (Int.repr 5) tint))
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
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1) (Evar _ok_before (Tfunction nil tint cc_default)) nil)
    (Sreturn (Some (Etempvar _t'1 tint))))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition composites : list composite_definition :=
(Composite _item Struct
   (Member_plain _value tint :: Member_plain _name (tptr tschar) ::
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
     cc_default)) :: (___stringlit_1, Gvar v___stringlit_1) ::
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
 (_malloc, Gfun(External EF_malloc (tulong :: nil) (tptr tvoid) cc_default)) ::
 (_free, Gfun(External EF_free ((tptr tvoid) :: nil) tvoid cc_default)) ::
 (_abort,
   Gfun(External (EF_external "abort" (mksignature nil AST.Xvoid cc_default))
     nil tvoid cc_default)) ::
 (_strcpy,
   Gfun(External (EF_external "strcpy"
                   (mksignature (AST.Xptr :: AST.Xptr :: nil) AST.Xptr
                     cc_default)) ((tptr tschar) :: (tptr tschar) :: nil)
     (tptr tschar) cc_default)) ::
 (_strlen,
   Gfun(External (EF_external "strlen"
                   (mksignature (AST.Xptr :: nil) AST.Xlong cc_default))
     ((tptr tschar) :: nil) tulong cc_default)) ::
 (_choice, Gvar v_choice) :: (_list_new, Gfun(Internal f_list_new)) ::
 (_item_free, Gfun(Internal f_item_free)) ::
 (_item_new, Gfun(Internal f_item_new)) ::
 (_list_free, Gfun(Internal f_list_free)) ::
 (_list_find, Gfun(Internal f_list_find)) ::
 (_list_add, Gfun(Internal f_list_add)) ::
 (_list_detach, Gfun(Internal f_list_detach)) ::
 (_list_remove, Gfun(Internal f_list_remove)) ::
 (_list_replace, Gfun(Internal f_list_replace)) ::
 (_item_rename, Gfun(Internal f_item_rename)) ::
 (_list_three, Gfun(Internal f_list_three)) ::
 (_ok_before, Gfun(Internal f_ok_before)) ::
 (_ok_found_again, Gfun(Internal f_ok_found_again)) ::
 (_ok_twice, Gfun(Internal f_ok_twice)) ::
 (_ok_in_a_loop, Gfun(Internal f_ok_in_a_loop)) ::
 (_ok_detach, Gfun(Internal f_ok_detach)) ::
 (_ok_replace, Gfun(Internal f_ok_replace)) ::
 (_ok_rename, Gfun(Internal f_ok_rename)) ::
 (_ok_other_list, Gfun(Internal f_ok_other_list)) ::
 (_helper, Gfun(Internal f_helper)) ::
 (_ok_in_a_function, Gfun(Internal f_ok_in_a_function)) ::
 (_helper_result, Gfun(Internal f_helper_result)) ::
 (_ok_result_of_a_function, Gfun(Internal f_ok_result_of_a_function)) ::
 (_ok_sometimes, Gfun(Internal f_ok_sometimes)) ::
 (_bad_after, Gfun(Internal f_bad_after)) ::
 (_bad_part_of_it, Gfun(Internal f_bad_part_of_it)) ::
 (_bad_old_name, Gfun(Internal f_bad_old_name)) ::
 (_bad_added_before, Gfun(Internal f_bad_added_before)) ::
 (_bad_second_time, Gfun(Internal f_bad_second_time)) ::
 (_bad_after_a_function, Gfun(Internal f_bad_after_a_function)) ::
 (_bad_only_sometimes, Gfun(Internal f_bad_only_sometimes)) ::
 (_helper_two, Gfun(Internal f_helper_two)) ::
 (_bad_two_arguments, Gfun(Internal f_bad_two_arguments)) ::
 (_helper_inside, Gfun(Internal f_helper_inside)) ::
 (_bad_in_a_function, Gfun(Internal f_bad_in_a_function)) ::
 (_bad_released, Gfun(Internal f_bad_released)) ::
 (_strict_other_item, Gfun(Internal f_strict_other_item)) ::
 (_main, Gfun(Internal f_main)) :: nil).

Definition public_idents : list ident :=
(_main :: _strict_other_item :: _bad_released :: _bad_in_a_function ::
 _bad_two_arguments :: _bad_only_sometimes :: _bad_after_a_function ::
 _bad_second_time :: _bad_added_before :: _bad_old_name :: _bad_part_of_it ::
 _bad_after :: _ok_sometimes :: _ok_result_of_a_function ::
 _ok_in_a_function :: _ok_other_list :: _ok_rename :: _ok_replace ::
 _ok_detach :: _ok_in_a_loop :: _ok_twice :: _ok_found_again :: _ok_before ::
 _strlen :: _strcpy :: _abort :: _free :: _malloc :: ___builtin_debug ::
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


