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
  Definition source_file := "never_set.c".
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
Definition _age : ident := $"age".
Definition _b : ident := $"b".
Definition _bad_clear : ident := $"bad_clear".
Definition _bad_loop : ident := $"bad_loop".
Definition _bad_nothing_set : ident := $"bad_nothing_set".
Definition _bad_one_way : ident := $"bad_one_way".
Definition _bad_person : ident := $"bad_person".
Definition _bad_replace : ident := $"bad_replace".
Definition _bad_size_only : ident := $"bad_size_only".
Definition _bad_structure : ident := $"bad_structure".
Definition _bad_switch : ident := $"bad_switch".
Definition _bad_through : ident := $"bad_through".
Definition _buffer : ident := $"buffer".
Definition _buffer_clear : ident := $"buffer_clear".
Definition _buffer_first : ident := $"buffer_first".
Definition _buffer_grow : ident := $"buffer_grow".
Definition _buffer_set : ident := $"buffer_set".
Definition _data : ident := $"data".
Definition _email : ident := $"email".
Definition _free : ident := $"free".
Definition _i : ident := $"i".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _missed_size : ident := $"missed_size".
Definition _n : ident := $"n".
Definition _name : ident := $"name".
Definition _ok_first : ident := $"ok_first".
Definition _ok_null : ident := $"ok_null".
Definition _ok_person : ident := $"ok_person".
Definition _ok_same_condition : ident := $"ok_same_condition".
Definition _ok_structure : ident := $"ok_structure".
Definition _ok_switch : ident := $"ok_switch".
Definition _ok_ways : ident := $"ok_ways".
Definition _ok_zero : ident := $"ok_zero".
Definition _p : ident := $"p".
Definition _person : ident := $"person".
Definition _person_clear : ident := $"person_clear".
Definition _s : ident := $"s".
Definition _size : ident := $"size".
Definition _t : ident := $"t".
Definition _text_clear : ident := $"text_clear".
Definition _text_make : ident := $"text_make".
Definition _text_replace : ident := $"text_replace".
Definition _text_replace_twice : ident := $"text_replace_twice".
Definition _t'1 : ident := 128%positive.

Definition f_text_make := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (tptr tschar))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Sreturn (Some (Econst_int (Int.repr 1) tint))))
|}.

Definition f_text_replace := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (tptr tschar))) :: nil);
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
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar)) :: nil))
    (Ssequence
      (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
        (Etempvar _t (tptr tschar)))
      (Sreturn (Some (Econst_int (Int.repr 1) tint))))))
|}.

Definition f_text_replace_twice := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (tptr tschar))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _text_replace (Tfunction ((tptr (tptr tschar)) :: nil) tint
                          cc_default))
    ((Etempvar _s (tptr (tptr tschar))) :: nil))
  (Ssequence
    (Scall (Some _t'1)
      (Evar _text_replace (Tfunction ((tptr (tptr tschar)) :: nil) tint
                            cc_default))
      ((Etempvar _s (tptr (tptr tschar))) :: nil))
    (Sreturn (Some (Etempvar _t'1 tint)))))
|}.

Definition f_text_clear := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (tptr tschar))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar)) :: nil))
  (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
    (Econst_int (Int.repr 0) tint)))
|}.

Definition f_buffer_set := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Etempvar _n tint) :: nil))
    (Sset _t (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield
           (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
             (Tstruct _buffer noattr)) _data (tptr tschar)) :: nil))
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
              (Tstruct _buffer noattr)) _data (tptr tschar))
          (Etempvar _t (tptr tschar)))
        (Ssequence
          (Sassign
            (Efield
              (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                (Tstruct _buffer noattr)) _size tulong) (Etempvar _n tint))
          (Sreturn (Some (Econst_int (Int.repr 1) tint))))))))
|}.

Definition f_buffer_grow := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                 (Efield
                   (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                     (Tstruct _buffer noattr)) _size tulong) tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _buffer_set (Tfunction
                            ((tptr (Tstruct _buffer noattr)) :: tint :: nil)
                            tint cc_default))
        ((Etempvar _b (tptr (Tstruct _buffer noattr))) ::
         (Etempvar _n tint) :: nil))
      (Sreturn (Some (Etempvar _t'1 tint))))
    Sskip)
  (Sreturn (Some (Econst_int (Int.repr 1) tint))))
|}.

Definition f_buffer_clear := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Efield
       (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
         (Tstruct _buffer noattr)) _data (tptr tschar)) :: nil))
  (Ssequence
    (Sassign
      (Efield
        (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
          (Tstruct _buffer noattr)) _data (tptr tschar))
      (Econst_int (Int.repr 0) tint))
    (Sassign
      (Efield
        (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
          (Tstruct _buffer noattr)) _size tulong)
      (Econst_int (Int.repr 0) tint))))
|}.

Definition f_buffer_first := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign
    (Efield
      (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
        (Tstruct _buffer noattr)) _data (tptr tschar))
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sassign
      (Efield
        (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
          (Tstruct _buffer noattr)) _size tulong)
      (Econst_int (Int.repr 0) tint))
    (Sreturn (Some (Econst_int (Int.repr 1) tint)))))
|}.

Definition f_person_clear := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr (Tstruct _person noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Efield
       (Ederef (Etempvar _p (tptr (Tstruct _person noattr)))
         (Tstruct _person noattr)) _name (tptr tschar)) :: nil))
  (Ssequence
    (Sassign
      (Efield
        (Ederef (Etempvar _p (tptr (Tstruct _person noattr)))
          (Tstruct _person noattr)) _name (tptr tschar))
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield
           (Ederef (Etempvar _p (tptr (Tstruct _person noattr)))
             (Tstruct _person noattr)) _email (tptr tschar)) :: nil))
      (Sassign
        (Efield
          (Ederef (Etempvar _p (tptr (Tstruct _person noattr)))
            (Tstruct _person noattr)) _email (tptr tschar))
        (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_ok_null := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_t, (tptr tschar)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Evar _t (tptr tschar)) (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Scall None
      (Evar _text_replace (Tfunction ((tptr (tptr tschar)) :: nil) tint
                            cc_default))
      ((Eaddrof (Evar _t (tptr tschar)) (tptr (tptr tschar))) :: nil))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Evar _t (tptr tschar)) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_ok_ways := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_t, (tptr tschar)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 3) tint)
                 tint)
    (Sassign (Evar _t (tptr tschar)) (Econst_int (Int.repr 0) tint))
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 1) tint) tint)
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 8) tint) :: nil))
        (Sassign (Evar _t (tptr tschar)) (Etempvar _t'1 (tptr tvoid))))
      (Scall None
        (Evar _text_make (Tfunction ((tptr (tptr tschar)) :: nil) tint
                           cc_default))
        ((Eaddrof (Evar _t (tptr tschar)) (tptr (tptr tschar))) :: nil))))
  (Ssequence
    (Scall None
      (Evar _text_replace (Tfunction ((tptr (tptr tschar)) :: nil) tint
                            cc_default))
      ((Eaddrof (Evar _t (tptr tschar)) (tptr (tptr tschar))) :: nil))
    (Ssequence
      (Scall None
        (Evar _text_clear (Tfunction ((tptr (tptr tschar)) :: nil) tvoid
                            cc_default))
        ((Eaddrof (Evar _t (tptr tschar)) (tptr (tptr tschar))) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_ok_same_condition := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_t, (tptr tschar)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 3) tint)
                 tint)
    (Scall None
      (Evar _text_make (Tfunction ((tptr (tptr tschar)) :: nil) tint
                         cc_default))
      ((Eaddrof (Evar _t (tptr tschar)) (tptr (tptr tschar))) :: nil))
    Sskip)
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 3) tint) tint)
      (Scall None
        (Evar _text_clear (Tfunction ((tptr (tptr tschar)) :: nil) tvoid
                            cc_default))
        ((Eaddrof (Evar _t (tptr tschar)) (tptr (tptr tschar))) :: nil))
      Sskip)
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_ok_switch := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_t, (tptr tschar)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sswitch (Etempvar _n tint)
    (LScons (Some 0)
      (Ssequence
        (Sassign (Evar _t (tptr tschar)) (Econst_int (Int.repr 0) tint))
        Sbreak)
      (LScons (Some 1)
        (Ssequence
          (Scall None
            (Evar _text_make (Tfunction ((tptr (tptr tschar)) :: nil) tint
                               cc_default))
            ((Eaddrof (Evar _t (tptr tschar)) (tptr (tptr tschar))) :: nil))
          Sbreak)
        (LScons None (Sreturn (Some (Econst_int (Int.repr 0) tint))) LSnil))))
  (Ssequence
    (Scall None
      (Evar _text_clear (Tfunction ((tptr (tptr tschar)) :: nil) tvoid
                          cc_default))
      ((Eaddrof (Evar _t (tptr tschar)) (tptr (tptr tschar))) :: nil))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_ok_structure := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar))
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Scall None
      (Evar _buffer_set (Tfunction
                          ((tptr (Tstruct _buffer noattr)) :: tint :: nil)
                          tint cc_default))
      ((Eaddrof (Evar _b (Tstruct _buffer noattr))
         (tptr (Tstruct _buffer noattr))) ::
       (Econst_int (Int.repr 8) tint) :: nil))
    (Ssequence
      (Scall None
        (Evar _buffer_clear (Tfunction
                              ((tptr (Tstruct _buffer noattr)) :: nil) tvoid
                              cc_default))
        ((Eaddrof (Evar _b (Tstruct _buffer noattr))
           (tptr (Tstruct _buffer noattr))) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_ok_zero := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _size tulong)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar))
      (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
    (Ssequence
      (Scall None
        (Evar _buffer_grow (Tfunction
                             ((tptr (Tstruct _buffer noattr)) :: tint :: nil)
                             tint cc_default))
        ((Eaddrof (Evar _b (Tstruct _buffer noattr))
           (tptr (Tstruct _buffer noattr))) ::
         (Econst_int (Int.repr 8) tint) :: nil))
      (Ssequence
        (Scall None
          (Evar _buffer_clear (Tfunction
                                ((tptr (Tstruct _buffer noattr)) :: nil)
                                tvoid cc_default))
          ((Eaddrof (Evar _b (Tstruct _buffer noattr))
             (tptr (Tstruct _buffer noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_ok_first := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _buffer_first (Tfunction ((tptr (Tstruct _buffer noattr)) :: nil)
                          tint cc_default))
    ((Eaddrof (Evar _b (Tstruct _buffer noattr))
       (tptr (Tstruct _buffer noattr))) :: nil))
  (Ssequence
    (Scall None
      (Evar _buffer_set (Tfunction
                          ((tptr (Tstruct _buffer noattr)) :: tint :: nil)
                          tint cc_default))
      ((Eaddrof (Evar _b (Tstruct _buffer noattr))
         (tptr (Tstruct _buffer noattr))) ::
       (Econst_int (Int.repr 8) tint) :: nil))
    (Ssequence
      (Scall None
        (Evar _buffer_clear (Tfunction
                              ((tptr (Tstruct _buffer noattr)) :: nil) tvoid
                              cc_default))
        ((Eaddrof (Evar _b (Tstruct _buffer noattr))
           (tptr (Tstruct _buffer noattr))) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_ok_person := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_p, (Tstruct _person noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sassign (Efield (Evar _p (Tstruct _person noattr)) _name (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sassign (Efield (Evar _p (Tstruct _person noattr)) _email (tptr tschar))
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Scall None
        (Evar _person_clear (Tfunction
                              ((tptr (Tstruct _person noattr)) :: nil) tvoid
                              cc_default))
        ((Eaddrof (Evar _p (Tstruct _person noattr))
           (tptr (Tstruct _person noattr))) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_bad_replace := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_t, (tptr tschar)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _text_replace (Tfunction ((tptr (tptr tschar)) :: nil) tint
                          cc_default))
    ((Eaddrof (Evar _t (tptr tschar)) (tptr (tptr tschar))) :: nil))
  (Ssequence
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Evar _t (tptr tschar)) :: nil))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_bad_through := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_t, (tptr tschar)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _text_replace_twice (Tfunction ((tptr (tptr tschar)) :: nil) tint
                                cc_default))
    ((Eaddrof (Evar _t (tptr tschar)) (tptr (tptr tschar))) :: nil))
  (Ssequence
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Evar _t (tptr tschar)) :: nil))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_bad_clear := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_t, (tptr tschar)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _text_clear (Tfunction ((tptr (tptr tschar)) :: nil) tvoid
                        cc_default))
    ((Eaddrof (Evar _t (tptr tschar)) (tptr (tptr tschar))) :: nil))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition f_bad_one_way := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_t, (tptr tschar)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 3) tint)
                 tint)
    (Sassign (Evar _t (tptr tschar)) (Econst_int (Int.repr 0) tint))
    Sskip)
  (Ssequence
    (Scall None
      (Evar _text_clear (Tfunction ((tptr (tptr tschar)) :: nil) tvoid
                          cc_default))
      ((Eaddrof (Evar _t (tptr tschar)) (tptr (tptr tschar))) :: nil))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_bad_loop := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_t, (tptr tschar)) :: nil);
  fn_temps := ((_i, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Sset _i (Econst_int (Int.repr 0) tint))
    (Sloop
      (Ssequence
        (Sifthenelse (Ebinop Olt (Etempvar _i tint) (Etempvar _n tint) tint)
          Sskip
          Sbreak)
        (Ssequence
          (Sassign (Evar _t (tptr tschar)) (Econst_int (Int.repr 0) tint))
          Sbreak))
      (Sset _i
        (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint) tint))))
  (Ssequence
    (Scall None
      (Evar _text_clear (Tfunction ((tptr (tptr tschar)) :: nil) tvoid
                          cc_default))
      ((Eaddrof (Evar _t (tptr tschar)) (tptr (tptr tschar))) :: nil))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_bad_switch := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_t, (tptr tschar)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sswitch (Etempvar _n tint)
    (LScons (Some 0)
      (Ssequence
        (Sassign (Evar _t (tptr tschar)) (Econst_int (Int.repr 0) tint))
        Sbreak)
      (LScons (Some 1)
        (Ssequence
          (Scall None
            (Evar _text_make (Tfunction ((tptr (tptr tschar)) :: nil) tint
                               cc_default))
            ((Eaddrof (Evar _t (tptr tschar)) (tptr (tptr tschar))) :: nil))
          Sbreak)
        LSnil)))
  (Ssequence
    (Scall None
      (Evar _text_clear (Tfunction ((tptr (tptr tschar)) :: nil) tvoid
                          cc_default))
      ((Eaddrof (Evar _t (tptr tschar)) (tptr (tptr tschar))) :: nil))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_bad_structure := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _buffer_set (Tfunction
                        ((tptr (Tstruct _buffer noattr)) :: tint :: nil) tint
                        cc_default))
    ((Eaddrof (Evar _b (Tstruct _buffer noattr))
       (tptr (Tstruct _buffer noattr))) :: (Econst_int (Int.repr 8) tint) ::
     nil))
  (Ssequence
    (Scall None
      (Evar _buffer_clear (Tfunction ((tptr (Tstruct _buffer noattr)) :: nil)
                            tvoid cc_default))
      ((Eaddrof (Evar _b (Tstruct _buffer noattr))
         (tptr (Tstruct _buffer noattr))) :: nil))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_bad_size_only := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _size tulong)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Scall None
      (Evar _buffer_set (Tfunction
                          ((tptr (Tstruct _buffer noattr)) :: tint :: nil)
                          tint cc_default))
      ((Eaddrof (Evar _b (Tstruct _buffer noattr))
         (tptr (Tstruct _buffer noattr))) ::
       (Econst_int (Int.repr 8) tint) :: nil))
    (Ssequence
      (Scall None
        (Evar _buffer_clear (Tfunction
                              ((tptr (Tstruct _buffer noattr)) :: nil) tvoid
                              cc_default))
        ((Eaddrof (Evar _b (Tstruct _buffer noattr))
           (tptr (Tstruct _buffer noattr))) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_bad_nothing_set := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _buffer_grow (Tfunction
                         ((tptr (Tstruct _buffer noattr)) :: tint :: nil)
                         tint cc_default))
    ((Eaddrof (Evar _b (Tstruct _buffer noattr))
       (tptr (Tstruct _buffer noattr))) :: (Econst_int (Int.repr 8) tint) ::
     nil))
  (Ssequence
    (Scall None
      (Evar _buffer_clear (Tfunction ((tptr (Tstruct _buffer noattr)) :: nil)
                            tvoid cc_default))
      ((Eaddrof (Evar _b (Tstruct _buffer noattr))
         (tptr (Tstruct _buffer noattr))) :: nil))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_bad_person := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_p, (Tstruct _person noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _p (Tstruct _person noattr)) _name (tptr tschar))
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sassign (Efield (Evar _p (Tstruct _person noattr)) _age tint)
      (Econst_int (Int.repr 40) tint))
    (Ssequence
      (Scall None
        (Evar _person_clear (Tfunction
                              ((tptr (Tstruct _person noattr)) :: nil) tvoid
                              cc_default))
        ((Eaddrof (Evar _p (Tstruct _person noattr))
           (tptr (Tstruct _person noattr))) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_missed_size := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _size tulong)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Scall None
      (Evar _buffer_grow (Tfunction
                           ((tptr (Tstruct _buffer noattr)) :: tint :: nil)
                           tint cc_default))
      ((Eaddrof (Evar _b (Tstruct _buffer noattr))
         (tptr (Tstruct _buffer noattr))) ::
       (Econst_int (Int.repr 8) tint) :: nil))
    (Ssequence
      (Scall None
        (Evar _buffer_clear (Tfunction
                              ((tptr (Tstruct _buffer noattr)) :: nil) tvoid
                              cc_default))
        ((Eaddrof (Evar _b (Tstruct _buffer noattr))
           (tptr (Tstruct _buffer noattr))) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition composites : list composite_definition :=
(Composite _buffer Struct
   (Member_plain _size tulong :: Member_plain _data (tptr tschar) :: nil)
   noattr ::
 Composite _person Struct
   (Member_plain _name (tptr tschar) :: Member_plain _email (tptr tschar) ::
    Member_plain _age tint :: nil)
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
 (_text_make, Gfun(Internal f_text_make)) ::
 (_text_replace, Gfun(Internal f_text_replace)) ::
 (_text_replace_twice, Gfun(Internal f_text_replace_twice)) ::
 (_text_clear, Gfun(Internal f_text_clear)) ::
 (_buffer_set, Gfun(Internal f_buffer_set)) ::
 (_buffer_grow, Gfun(Internal f_buffer_grow)) ::
 (_buffer_clear, Gfun(Internal f_buffer_clear)) ::
 (_buffer_first, Gfun(Internal f_buffer_first)) ::
 (_person_clear, Gfun(Internal f_person_clear)) ::
 (_ok_null, Gfun(Internal f_ok_null)) ::
 (_ok_ways, Gfun(Internal f_ok_ways)) ::
 (_ok_same_condition, Gfun(Internal f_ok_same_condition)) ::
 (_ok_switch, Gfun(Internal f_ok_switch)) ::
 (_ok_structure, Gfun(Internal f_ok_structure)) ::
 (_ok_zero, Gfun(Internal f_ok_zero)) ::
 (_ok_first, Gfun(Internal f_ok_first)) ::
 (_ok_person, Gfun(Internal f_ok_person)) ::
 (_bad_replace, Gfun(Internal f_bad_replace)) ::
 (_bad_through, Gfun(Internal f_bad_through)) ::
 (_bad_clear, Gfun(Internal f_bad_clear)) ::
 (_bad_one_way, Gfun(Internal f_bad_one_way)) ::
 (_bad_loop, Gfun(Internal f_bad_loop)) ::
 (_bad_switch, Gfun(Internal f_bad_switch)) ::
 (_bad_structure, Gfun(Internal f_bad_structure)) ::
 (_bad_size_only, Gfun(Internal f_bad_size_only)) ::
 (_bad_nothing_set, Gfun(Internal f_bad_nothing_set)) ::
 (_bad_person, Gfun(Internal f_bad_person)) ::
 (_missed_size, Gfun(Internal f_missed_size)) :: nil).

Definition public_idents : list ident :=
(_missed_size :: _bad_person :: _bad_nothing_set :: _bad_size_only ::
 _bad_structure :: _bad_switch :: _bad_loop :: _bad_one_way :: _bad_clear ::
 _bad_through :: _bad_replace :: _ok_person :: _ok_first :: _ok_zero ::
 _ok_structure :: _ok_switch :: _ok_same_condition :: _ok_ways :: _ok_null ::
 _person_clear :: _buffer_first :: _buffer_clear :: _buffer_grow ::
 _buffer_set :: _text_clear :: _text_replace_twice :: _text_replace ::
 _text_make :: _free :: _malloc :: ___builtin_debug ::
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


