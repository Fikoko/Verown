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
  Definition source_file := "elements.c".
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
Definition _after_free : ident := $"after_free".
Definition _array_changed : ident := $"array_changed".
Definition _array_field : ident := $"array_field".
Definition _array_in_field : ident := $"array_in_field".
Definition _b : ident := $"b".
Definition _buffer : ident := $"buffer".
Definition _calloc : ident := $"calloc".
Definition _count_changed : ident := $"count_changed".
Definition _each_element : ident := $"each_element".
Definition _element_changed : ident := $"element_changed".
Definition _field_of_element : ident := $"field_of_element".
Definition _flags : ident := $"flags".
Definition _free : ident := $"free".
Definition _global_array : ident := $"global_array".
Definition _i : ident := $"i".
Definition _index_changed : ident := $"index_changed".
Definition _item : ident := $"item".
Definition _items : ident := $"items".
Definition _j : ident := $"j".
Definition _last_element : ident := $"last_element".
Definition _letter : ident := $"letter".
Definition _local_array : ident := $"local_array".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _marks : ident := $"marks".
Definition _n : ident := $"n".
Definition _name : ident := $"name".
Definition _names : ident := $"names".
Definition _next_element : ident := $"next_element".
Definition _number_index : ident := $"number_index".
Definition _opposite : ident := $"opposite".
Definition _other_index : ident := $"other_index".
Definition _own_elements : ident := $"own_elements".
Definition _p : ident := $"p".
Definition _pointer_element : ident := $"pointer_element".
Definition _printf : ident := $"printf".
Definition _puts : ident := $"puts".
Definition _r : ident := $"r".
Definition _ready : ident := $"ready".
Definition _s : ident := $"s".
Definition _same_element : ident := $"same_element".
Definition _size_index : ident := $"size_index".
Definition _t : ident := $"t".
Definition _table : ident := $"table".
Definition _two_indexes : ident := $"two_indexes".
Definition _used : ident := $"used".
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

Definition v_marks := {|
  gvar_info := (tarray tint 16);
  gvar_init := (Init_space 64 :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition v_names := {|
  gvar_info := (tarray (tptr tschar) 16);
  gvar_init := (Init_space 128 :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition f_same_element := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_a, (tptr tint)) :: (_i, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ederef
                 (Ebinop Oadd (Etempvar _a (tptr tint)) (Etempvar _i tint)
                   (tptr tint)) tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Sifthenelse (Ederef
                 (Ebinop Oadd (Etempvar _a (tptr tint)) (Etempvar _i tint)
                   (tptr tint)) tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_size_index := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_a, (tptr tint)) :: (_i, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ederef
                 (Ebinop Oadd (Etempvar _a (tptr tint)) (Etempvar _i tulong)
                   (tptr tint)) tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Scall None
      (Evar _printf (Tfunction ((tptr tschar) :: nil) tint
                      {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|}))
      ((Evar ___stringlit_1 (tarray tschar 4)) ::
       (Econst_int (Int.repr 1) tint) :: nil))
    (Sifthenelse (Ederef
                   (Ebinop Oadd (Etempvar _a (tptr tint))
                     (Etempvar _i tulong) (tptr tint)) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_number_index := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_a, (tptr tint)) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Oeq
                 (Ederef
                   (Ebinop Oadd (Etempvar _a (tptr tint))
                     (Econst_int (Int.repr 3) tint) (tptr tint)) tint)
                 (Econst_int (Int.repr 2) tint) tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Sifthenelse (Ebinop Oeq
                 (Ederef
                   (Ebinop Oadd (Etempvar _a (tptr tint))
                     (Econst_int (Int.repr 3) tint) (tptr tint)) tint)
                 (Econst_int (Int.repr 2) tint) tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_next_element := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_a, (tptr tint)) :: (_i, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt
                 (Ederef
                   (Ebinop Oadd (Etempvar _a (tptr tint))
                     (Ebinop Oadd (Etempvar _i tint)
                       (Econst_int (Int.repr 1) tint) tint) (tptr tint))
                   tint) (Econst_int (Int.repr 0) tint) tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Sifthenelse (Ebinop Ogt
                 (Ederef
                   (Ebinop Oadd (Etempvar _a (tptr tint))
                     (Ebinop Oadd (Etempvar _i tint)
                       (Econst_int (Int.repr 1) tint) tint) (tptr tint))
                   tint) (Econst_int (Int.repr 0) tint) tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_array_field := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: (_i, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ederef
                 (Ebinop Oadd
                   (Efield
                     (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                       (Tstruct _buffer noattr)) _used (tarray tint 8))
                   (Etempvar _i tint) (tptr tint)) tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Sifthenelse (Ederef
                 (Ebinop Oadd
                   (Efield
                     (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                       (Tstruct _buffer noattr)) _used (tarray tint 8))
                   (Etempvar _i tint) (tptr tint)) tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_last_element := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ederef
                 (Ebinop Oadd
                   (Efield
                     (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                       (Tstruct _buffer noattr)) _flags (tptr tint))
                   (Ebinop Osub
                     (Efield
                       (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                         (Tstruct _buffer noattr)) _n tint)
                     (Econst_int (Int.repr 1) tint) tint) (tptr tint)) tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Sifthenelse (Ederef
                 (Ebinop Oadd
                   (Efield
                     (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                       (Tstruct _buffer noattr)) _flags (tptr tint))
                   (Ebinop Osub
                     (Efield
                       (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                         (Tstruct _buffer noattr)) _n tint)
                     (Econst_int (Int.repr 1) tint) tint) (tptr tint)) tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_field_of_element := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_a, (tptr (Tstruct _item noattr))) :: (_i, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Efield
                 (Ederef
                   (Ebinop Oadd (Etempvar _a (tptr (Tstruct _item noattr)))
                     (Etempvar _i tulong) (tptr (Tstruct _item noattr)))
                   (Tstruct _item noattr)) _ready tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Sassign
      (Efield
        (Ederef
          (Ebinop Oadd (Etempvar _a (tptr (Tstruct _item noattr)))
            (Etempvar _i tulong) (tptr (Tstruct _item noattr)))
          (Tstruct _item noattr)) _name (tptr tschar))
      (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
    (Sifthenelse (Efield
                   (Ederef
                     (Ebinop Oadd (Etempvar _a (tptr (Tstruct _item noattr)))
                       (Etempvar _i tulong) (tptr (Tstruct _item noattr)))
                     (Tstruct _item noattr)) _ready tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_global_array := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_i, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ederef
                 (Ebinop Oadd (Evar _marks (tarray tint 16))
                   (Etempvar _i tint) (tptr tint)) tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Sifthenelse (Ederef
                 (Ebinop Oadd (Evar _marks (tarray tint 16))
                   (Etempvar _i tint) (tptr tint)) tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_local_array := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_i, tint) :: nil);
  fn_vars := ((_a, (tarray tint 4)) :: nil);
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign
    (Ederef
      (Ebinop Oadd (Evar _a (tarray tint 4)) (Econst_int (Int.repr 0) tint)
        (tptr tint)) tint) (Econst_int (Int.repr 1) tint))
  (Ssequence
    (Sassign
      (Ederef
        (Ebinop Oadd (Evar _a (tarray tint 4)) (Econst_int (Int.repr 1) tint)
          (tptr tint)) tint) (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sassign
        (Ederef
          (Ebinop Oadd (Evar _a (tarray tint 4))
            (Econst_int (Int.repr 2) tint) (tptr tint)) tint)
        (Econst_int (Int.repr 1) tint))
      (Ssequence
        (Sassign
          (Ederef
            (Ebinop Oadd (Evar _a (tarray tint 4))
              (Econst_int (Int.repr 3) tint) (tptr tint)) tint)
          (Econst_int (Int.repr 0) tint))
        (Ssequence
          (Sifthenelse (Ederef
                         (Ebinop Oadd (Evar _a (tarray tint 4))
                           (Etempvar _i tint) (tptr tint)) tint)
            (Ssequence
              (Scall (Some _t'1)
                (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                                cc_default))
                ((Econst_int (Int.repr 10) tint) :: nil))
              (Sset _p (Etempvar _t'1 (tptr tvoid))))
            Sskip)
          (Sifthenelse (Ederef
                         (Ebinop Oadd (Evar _a (tarray tint 4))
                           (Etempvar _i tint) (tptr tint)) tint)
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _p (tptr tschar)) :: nil))
            Sskip))))))
|}.

Definition f_two_indexes := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_a, (tptr (tarray tint 8))) :: (_i, tint) :: (_j, tint) ::
                nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ederef
                 (Ebinop Oadd
                   (Ederef
                     (Ebinop Oadd (Etempvar _a (tptr (tarray tint 8)))
                       (Etempvar _i tint) (tptr (tarray tint 8)))
                     (tarray tint 8)) (Etempvar _j tint) (tptr tint)) tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Sifthenelse (Ederef
                 (Ebinop Oadd
                   (Ederef
                     (Ebinop Oadd (Etempvar _a (tptr (tarray tint 8)))
                       (Etempvar _i tint) (tptr (tarray tint 8)))
                     (tarray tint 8)) (Etempvar _j tint) (tptr tint)) tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_pointer_element := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_i, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ederef
                 (Ebinop Oadd (Evar _names (tarray (tptr tschar) 16))
                   (Etempvar _i tint) (tptr (tptr tschar))) (tptr tschar))
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Sifthenelse (Ebinop One
                 (Ederef
                   (Ebinop Oadd (Evar _names (tarray (tptr tschar) 16))
                     (Etempvar _i tint) (tptr (tptr tschar))) (tptr tschar))
                 (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_each_element := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_a, (tptr tint)) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_i, tint) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Sset _i (Econst_int (Int.repr 0) tint))
  (Sloop
    (Ssequence
      (Sifthenelse (Ebinop Olt (Etempvar _i tint) (Etempvar _n tint) tint)
        Sskip
        Sbreak)
      (Ssequence
        (Sifthenelse (Ederef
                       (Ebinop Oadd (Etempvar _a (tptr tint))
                         (Etempvar _i tint) (tptr tint)) tint)
          (Ssequence
            (Scall (Some _t'1)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default))
              ((Econst_int (Int.repr 10) tint) :: nil))
            (Sset _p (Etempvar _t'1 (tptr tvoid))))
          Sskip)
        (Sifthenelse (Ederef
                       (Ebinop Oadd (Etempvar _a (tptr tint))
                         (Etempvar _i tint) (tptr tint)) tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _p (tptr tschar)) :: nil))
          Sskip)))
    (Sset _i
      (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint) tint))))
|}.

Definition f_letter := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr tschar)) :: (_i, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'3, tint) :: (_t'2, tint) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Sifthenelse (Ebinop Oeq
                   (Ederef
                     (Ebinop Oadd (Etempvar _s (tptr tschar))
                       (Etempvar _i tint) (tptr tschar)) tschar)
                   (Econst_int (Int.repr 97) tint) tint)
      (Sset _t'2 (Econst_int (Int.repr 1) tint))
      (Sset _t'2
        (Ecast
          (Ebinop Oeq
            (Ederef
              (Ebinop Oadd (Etempvar _s (tptr tschar)) (Etempvar _i tint)
                (tptr tschar)) tschar) (Econst_int (Int.repr 98) tint) tint)
          tbool)))
    (Sifthenelse (Etempvar _t'2 tint)
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 10) tint) :: nil))
        (Sset _p (Etempvar _t'1 (tptr tvoid))))
      Sskip))
  (Ssequence
    (Sifthenelse (Ebinop Oeq
                   (Ederef
                     (Ebinop Oadd (Etempvar _s (tptr tschar))
                       (Etempvar _i tint) (tptr tschar)) tschar)
                   (Econst_int (Int.repr 97) tint) tint)
      (Sset _t'3 (Econst_int (Int.repr 1) tint))
      (Sset _t'3
        (Ecast
          (Ebinop Oeq
            (Ederef
              (Ebinop Oadd (Etempvar _s (tptr tschar)) (Etempvar _i tint)
                (tptr tschar)) tschar) (Econst_int (Int.repr 98) tint) tint)
          tbool)))
    (Sifthenelse (Etempvar _t'3 tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_table := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_t, (tptr tint)) :: (_s, (tptr tuchar)) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ederef
                 (Ebinop Oadd (Etempvar _t (tptr tint))
                   (Ederef (Etempvar _s (tptr tuchar)) tuchar) (tptr tint))
                 tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Sifthenelse (Ederef
                 (Ebinop Oadd (Etempvar _t (tptr tint))
                   (Ederef (Etempvar _s (tptr tuchar)) tuchar) (tptr tint))
                 tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_own_elements := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_a, (tptr (tptr tschar))) :: (_t'2, (tptr tvoid)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Ebinop Omul (Econst_int (Int.repr 2) tint)
         (Esizeof (tptr tschar) tulong) tulong) :: nil))
    (Sset _a (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _a (tptr (tptr tschar))) tint)
      (Sreturn None)
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 10) tint) :: nil))
        (Sassign
          (Ederef
            (Ebinop Oadd (Etempvar _a (tptr (tptr tschar)))
              (Econst_int (Int.repr 0) tint) (tptr (tptr tschar)))
            (tptr tschar)) (Etempvar _t'2 (tptr tvoid))))
      (Ssequence
        (Sassign
          (Ederef
            (Ebinop Oadd (Etempvar _a (tptr (tptr tschar)))
              (Econst_int (Int.repr 1) tint) (tptr (tptr tschar)))
            (tptr tschar))
          (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
        (Ssequence
          (Sifthenelse (Ederef
                         (Ebinop Oadd (Etempvar _a (tptr (tptr tschar)))
                           (Econst_int (Int.repr 0) tint)
                           (tptr (tptr tschar))) (tptr tschar))
            (Sassign
              (Ederef
                (Ebinop Oadd
                  (Ederef
                    (Ebinop Oadd (Etempvar _a (tptr (tptr tschar)))
                      (Econst_int (Int.repr 0) tint) (tptr (tptr tschar)))
                    (tptr tschar)) (Econst_int (Int.repr 0) tint)
                  (tptr tschar)) tschar) (Econst_int (Int.repr 0) tint))
            Sskip)
          (Ssequence
            (Sifthenelse (Ederef
                           (Ebinop Oadd (Etempvar _a (tptr (tptr tschar)))
                             (Econst_int (Int.repr 0) tint)
                             (tptr (tptr tschar))) (tptr tschar))
              (Scall None
                (Evar _puts (Tfunction ((tptr tschar) :: nil) tint
                              cc_default))
                ((Ederef
                   (Ebinop Oadd (Etempvar _a (tptr (tptr tschar)))
                     (Econst_int (Int.repr 0) tint) (tptr (tptr tschar)))
                   (tptr tschar)) :: nil))
              Sskip)
            (Ssequence
              (Sifthenelse (Ederef
                             (Ebinop Oadd (Etempvar _a (tptr (tptr tschar)))
                               (Econst_int (Int.repr 0) tint)
                               (tptr (tptr tschar))) (tptr tschar))
                (Scall None
                  (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                cc_default))
                  ((Ederef
                     (Ebinop Oadd (Etempvar _a (tptr (tptr tschar)))
                       (Econst_int (Int.repr 0) tint) (tptr (tptr tschar)))
                     (tptr tschar)) :: nil))
                Sskip)
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Etempvar _a (tptr (tptr tschar))) :: nil)))))))))
|}.

Definition f_other_index := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_a, (tptr tint)) :: (_i, tint) :: (_j, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ederef
                 (Ebinop Oadd (Etempvar _a (tptr tint)) (Etempvar _i tint)
                   (tptr tint)) tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Sifthenelse (Ederef
                 (Ebinop Oadd (Etempvar _a (tptr tint)) (Etempvar _j tint)
                   (tptr tint)) tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_index_changed := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_a, (tptr tint)) :: (_i, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ederef
                 (Ebinop Oadd (Etempvar _a (tptr tint)) (Etempvar _i tint)
                   (tptr tint)) tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Sset _i
      (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint) tint))
    (Sifthenelse (Ederef
                   (Ebinop Oadd (Etempvar _a (tptr tint)) (Etempvar _i tint)
                     (tptr tint)) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_element_changed := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_a, (tptr tint)) :: (_i, tint) :: (_j, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ederef
                 (Ebinop Oadd (Etempvar _a (tptr tint)) (Etempvar _i tint)
                   (tptr tint)) tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Sassign
      (Ederef
        (Ebinop Oadd (Etempvar _a (tptr tint)) (Etempvar _j tint)
          (tptr tint)) tint) (Econst_int (Int.repr 0) tint))
    (Sifthenelse (Ederef
                   (Ebinop Oadd (Etempvar _a (tptr tint)) (Etempvar _i tint)
                     (tptr tint)) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_array_changed := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_a, (tptr tint)) :: (_b, (tptr tint)) :: (_i, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ederef
                 (Ebinop Oadd (Etempvar _a (tptr tint)) (Etempvar _i tint)
                   (tptr tint)) tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Sset _a (Etempvar _b (tptr tint)))
    (Sifthenelse (Ederef
                   (Ebinop Oadd (Etempvar _a (tptr tint)) (Etempvar _i tint)
                     (tptr tint)) tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_count_changed := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ederef
                 (Ebinop Oadd
                   (Efield
                     (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                       (Tstruct _buffer noattr)) _flags (tptr tint))
                   (Ebinop Osub
                     (Efield
                       (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                         (Tstruct _buffer noattr)) _n tint)
                     (Econst_int (Int.repr 1) tint) tint) (tptr tint)) tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Sassign
      (Efield
        (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
          (Tstruct _buffer noattr)) _n tint)
      (Ebinop Osub
        (Efield
          (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
            (Tstruct _buffer noattr)) _n tint) (Econst_int (Int.repr 1) tint)
        tint))
    (Sifthenelse (Ederef
                   (Ebinop Oadd
                     (Efield
                       (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                         (Tstruct _buffer noattr)) _flags (tptr tint))
                     (Ebinop Osub
                       (Efield
                         (Ederef
                           (Etempvar _b (tptr (Tstruct _buffer noattr)))
                           (Tstruct _buffer noattr)) _n tint)
                       (Econst_int (Int.repr 1) tint) tint) (tptr tint))
                   tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_opposite := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_a, (tptr tint)) :: (_i, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Ederef
                 (Ebinop Oadd (Etempvar _a (tptr tint)) (Etempvar _i tint)
                   (tptr tint)) tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Sifthenelse (Eunop Onotbool
                 (Ederef
                   (Ebinop Oadd (Etempvar _a (tptr tint)) (Etempvar _i tint)
                     (tptr tint)) tint) tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    Sskip))
|}.

Definition f_after_free := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_i, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_a, (tptr tint)) :: (_r, tint) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _calloc (Tfunction (tulong :: tulong :: nil) (tptr tvoid)
                      cc_default))
      ((Econst_int (Int.repr 4) tint) :: (Esizeof tint tulong) :: nil))
    (Sset _a (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sset _r (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sifthenelse (Eunop Onotbool (Etempvar _a (tptr tint)) tint)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))
        Sskip)
      (Ssequence
        (Sifthenelse (Ederef
                       (Ebinop Oadd (Etempvar _a (tptr tint))
                         (Etempvar _i tint) (tptr tint)) tint)
          (Sset _r (Econst_int (Int.repr 1) tint))
          Sskip)
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _a (tptr tint)) :: nil))
          (Ssequence
            (Sifthenelse (Ederef
                           (Ebinop Oadd (Etempvar _a (tptr tint))
                             (Etempvar _i tint) (tptr tint)) tint)
              (Sset _r (Econst_int (Int.repr 2) tint))
              Sskip)
            (Sreturn (Some (Etempvar _r tint)))))))))
|}.

Definition f_array_in_field := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: (_i, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Efield
                 (Ederef
                   (Ebinop Oadd
                     (Efield
                       (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                         (Tstruct _buffer noattr)) _items
                       (tptr (Tstruct _item noattr))) (Etempvar _i tulong)
                     (tptr (Tstruct _item noattr))) (Tstruct _item noattr))
                 _ready tint)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 10) tint) :: nil))
      (Sset _p (Etempvar _t'1 (tptr tvoid))))
    Sskip)
  (Ssequence
    (Sassign
      (Efield
        (Ederef
          (Ebinop Oadd
            (Efield
              (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                (Tstruct _buffer noattr)) _items
              (tptr (Tstruct _item noattr))) (Etempvar _i tulong)
            (tptr (Tstruct _item noattr))) (Tstruct _item noattr)) _name
        (tptr tschar)) (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
    (Sifthenelse (Efield
                   (Ederef
                     (Ebinop Oadd
                       (Efield
                         (Ederef
                           (Etempvar _b (tptr (Tstruct _buffer noattr)))
                           (Tstruct _buffer noattr)) _items
                         (tptr (Tstruct _item noattr))) (Etempvar _i tulong)
                       (tptr (Tstruct _item noattr))) (Tstruct _item noattr))
                   _ready tint)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sskip)))
|}.

Definition f_main := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sreturn (Some (Econst_int (Int.repr 0) tint)))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition composites : list composite_definition :=
(Composite _item Struct
   (Member_plain _ready tint :: Member_plain _name (tptr tschar) :: nil)
   noattr ::
 Composite _buffer Struct
   (Member_plain _used (tarray tint 8) :: Member_plain _n tint ::
    Member_plain _items (tptr (Tstruct _item noattr)) ::
    Member_plain _flags (tptr tint) :: nil)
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
 (_printf,
   Gfun(External (EF_external "printf"
                   (mksignature (AST.Xptr :: nil) AST.Xint
                     {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|}))
     ((tptr tschar) :: nil) tint
     {|cc_vararg:=(Some 1); cc_unproto:=false; cc_structret:=false|})) ::
 (_puts,
   Gfun(External (EF_external "puts"
                   (mksignature (AST.Xptr :: nil) AST.Xint cc_default))
     ((tptr tschar) :: nil) tint cc_default)) ::
 (_malloc, Gfun(External EF_malloc (tulong :: nil) (tptr tvoid) cc_default)) ::
 (_calloc,
   Gfun(External (EF_external "calloc"
                   (mksignature (AST.Xlong :: AST.Xlong :: nil) AST.Xptr
                     cc_default)) (tulong :: tulong :: nil) (tptr tvoid)
     cc_default)) ::
 (_free, Gfun(External EF_free ((tptr tvoid) :: nil) tvoid cc_default)) ::
 (_marks, Gvar v_marks) :: (_names, Gvar v_names) ::
 (_same_element, Gfun(Internal f_same_element)) ::
 (_size_index, Gfun(Internal f_size_index)) ::
 (_number_index, Gfun(Internal f_number_index)) ::
 (_next_element, Gfun(Internal f_next_element)) ::
 (_array_field, Gfun(Internal f_array_field)) ::
 (_last_element, Gfun(Internal f_last_element)) ::
 (_field_of_element, Gfun(Internal f_field_of_element)) ::
 (_global_array, Gfun(Internal f_global_array)) ::
 (_local_array, Gfun(Internal f_local_array)) ::
 (_two_indexes, Gfun(Internal f_two_indexes)) ::
 (_pointer_element, Gfun(Internal f_pointer_element)) ::
 (_each_element, Gfun(Internal f_each_element)) ::
 (_letter, Gfun(Internal f_letter)) :: (_table, Gfun(Internal f_table)) ::
 (_own_elements, Gfun(Internal f_own_elements)) ::
 (_other_index, Gfun(Internal f_other_index)) ::
 (_index_changed, Gfun(Internal f_index_changed)) ::
 (_element_changed, Gfun(Internal f_element_changed)) ::
 (_array_changed, Gfun(Internal f_array_changed)) ::
 (_count_changed, Gfun(Internal f_count_changed)) ::
 (_opposite, Gfun(Internal f_opposite)) ::
 (_after_free, Gfun(Internal f_after_free)) ::
 (_array_in_field, Gfun(Internal f_array_in_field)) ::
 (_main, Gfun(Internal f_main)) :: nil).

Definition public_idents : list ident :=
(_main :: _array_in_field :: _after_free :: _opposite :: _count_changed ::
 _array_changed :: _element_changed :: _index_changed :: _other_index ::
 _own_elements :: _table :: _letter :: _each_element :: _pointer_element ::
 _two_indexes :: _local_array :: _global_array :: _field_of_element ::
 _last_element :: _array_field :: _next_element :: _number_index ::
 _size_index :: _same_element :: _names :: _marks :: _free :: _calloc ::
 _malloc :: _puts :: _printf :: ___builtin_debug ::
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


