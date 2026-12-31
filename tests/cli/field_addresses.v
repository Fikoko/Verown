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
  Definition source_file := "field_addresses.c".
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
Definition _b : ident := $"b".
Definition _body : ident := $"body".
Definition _buffer : ident := $"buffer".
Definition _clear_field : ident := $"clear_field".
Definition _clear_then_make : ident := $"clear_then_make".
Definition _copy_used : ident := $"copy_used".
Definition _d : ident := $"d".
Definition _data : ident := $"data".
Definition _document : ident := $"document".
Definition _free : ident := $"free".
Definition _i : ident := $"i".
Definition _kind : ident := $"kind".
Definition _local_field : ident := $"local_field".
Definition _local_inner : ident := $"local_inner".
Definition _local_leaks : ident := $"local_leaks".
Definition _local_never_set : ident := $"local_never_set".
Definition _local_put : ident := $"local_put".
Definition _local_released_twice : ident := $"local_released_twice".
Definition _made_twice : ident := $"made_twice".
Definition _main : ident := $"main".
Definition _make_field : ident := $"make_field".
Definition _malloc : ident := $"malloc".
Definition _n : ident := $"n".
Definition _old : ident := $"old".
Definition _old_lost : ident := $"old_lost".
Definition _put_at : ident := $"put_at".
Definition _put_bytes_after : ident := $"put_bytes_after".
Definition _put_next : ident := $"put_next".
Definition _released_after : ident := $"released_after".
Definition _replace_field : ident := $"replace_field".
Definition _replace_inner : ident := $"replace_inner".
Definition _replace_rounds : ident := $"replace_rounds".
Definition _s : ident := $"s".
Definition _size : ident := $"size".
Definition _t : ident := $"t".
Definition _text_clear : ident := $"text_clear".
Definition _text_make : ident := $"text_make".
Definition _text_put : ident := $"text_put".
Definition _text_replace : ident := $"text_replace".
Definition _uses : ident := $"uses".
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
  (Sreturn (Some (Ebinop One
                   (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
                   (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)) tint))))
|}.

Definition f_text_replace := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (tptr tschar))) :: nil);
  fn_vars := nil;
  fn_temps := ((_old, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _old (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar)))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 8) tint) :: nil))
      (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    (Ssequence
      (Sifthenelse (Eunop Onotbool
                     (Ederef (Etempvar _s (tptr (tptr tschar)))
                       (tptr tschar)) tint)
        (Ssequence
          (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
            (Etempvar _old (tptr tschar)))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))
        Sskip)
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _old (tptr tschar)) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 1) tint)))))))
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

Definition f_text_put := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (tptr tschar))) :: (_t, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
  (Etempvar _t (tptr tschar)))
|}.

Definition f_make_field := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Sassign
    (Efield
      (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
        (Tstruct _buffer noattr)) _uses tint) (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sassign
      (Efield
        (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
          (Tstruct _buffer noattr)) _size tulong)
      (Econst_int (Int.repr 8) tint))
    (Ssequence
      (Scall (Some _t'1)
        (Evar _text_make (Tfunction ((tptr (tptr tschar)) :: nil) tint
                           cc_default))
        ((Eaddrof
           (Efield
             (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
               (Tstruct _buffer noattr)) _data (tptr tschar))
           (tptr (tptr tschar))) :: nil))
      (Sreturn (Some (Etempvar _t'1 tint))))))
|}.

Definition f_replace_field := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Sassign
    (Efield
      (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
        (Tstruct _buffer noattr)) _uses tint)
    (Ebinop Oadd
      (Efield
        (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
          (Tstruct _buffer noattr)) _uses tint)
      (Econst_int (Int.repr 1) tint) tint))
  (Ssequence
    (Scall (Some _t'1)
      (Evar _text_replace (Tfunction ((tptr (tptr tschar)) :: nil) tint
                            cc_default))
      ((Eaddrof
         (Efield
           (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
             (Tstruct _buffer noattr)) _data (tptr tschar))
         (tptr (tptr tschar))) :: nil))
    (Sreturn (Some (Etempvar _t'1 tint)))))
|}.

Definition f_replace_rounds := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Swhile
    (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 0) tint) tint)
    (Ssequence
      (Scall None
        (Evar _text_replace (Tfunction ((tptr (tptr tschar)) :: nil) tint
                              cc_default))
        ((Eaddrof
           (Efield
             (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
               (Tstruct _buffer noattr)) _data (tptr tschar))
           (tptr (tptr tschar))) :: nil))
      (Sset _n
        (Ebinop Osub (Etempvar _n tint) (Econst_int (Int.repr 1) tint) tint))))
  (Sreturn (Some (Econst_int (Int.repr 1) tint))))
|}.

Definition f_clear_then_make := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _text_clear (Tfunction ((tptr (tptr tschar)) :: nil) tvoid
                        cc_default))
    ((Eaddrof
       (Efield
         (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
           (Tstruct _buffer noattr)) _data (tptr tschar))
       (tptr (tptr tschar))) :: nil))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tint)
                   (Econst_int (Int.repr 0) tint) tint)
      (Scall None
        (Evar _text_make (Tfunction ((tptr (tptr tschar)) :: nil) tint
                           cc_default))
        ((Eaddrof
           (Efield
             (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
               (Tstruct _buffer noattr)) _data (tptr tschar))
           (tptr (tptr tschar))) :: nil))
      Sskip)
    (Sreturn (Some (Econst_int (Int.repr 1) tint)))))
|}.

Definition f_replace_inner := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_d, (tptr (Tstruct _document noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall (Some _t'1)
    (Evar _text_replace (Tfunction ((tptr (tptr tschar)) :: nil) tint
                          cc_default))
    ((Eaddrof
       (Efield
         (Efield
           (Ederef (Etempvar _d (tptr (Tstruct _document noattr)))
             (Tstruct _document noattr)) _body (Tstruct _buffer noattr))
         _data (tptr tschar)) (tptr (tptr tschar))) :: nil))
  (Sreturn (Some (Etempvar _t'1 tint))))
|}.

Definition f_clear_field := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _text_clear (Tfunction ((tptr (tptr tschar)) :: nil) tvoid
                        cc_default))
    ((Eaddrof
       (Efield
         (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
           (Tstruct _buffer noattr)) _data (tptr tschar))
       (tptr (tptr tschar))) :: nil))
  (Sassign
    (Efield
      (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
        (Tstruct _buffer noattr)) _size tulong)
    (Econst_int (Int.repr 0) tint)))
|}.

Definition f_local_field := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _text_make (Tfunction ((tptr (tptr tschar)) :: nil) tint
                       cc_default))
    ((Eaddrof (Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar))
       (tptr (tptr tschar))) :: nil))
  (Ssequence
    (Swhile
      (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 0) tint) tint)
      (Ssequence
        (Scall None
          (Evar _text_replace (Tfunction ((tptr (tptr tschar)) :: nil) tint
                                cc_default))
          ((Eaddrof
             (Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar))
             (tptr (tptr tschar))) :: nil))
        (Sset _n
          (Ebinop Osub (Etempvar _n tint) (Econst_int (Int.repr 1) tint)
            tint))))
    (Ssequence
      (Scall None
        (Evar _text_clear (Tfunction ((tptr (tptr tschar)) :: nil) tvoid
                            cc_default))
        ((Eaddrof
           (Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar))
           (tptr (tptr tschar))) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_local_inner := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_d, (Tstruct _document noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _d (Tstruct _document noattr)) _kind tint)
    (Econst_int (Int.repr 1) tint))
  (Ssequence
    (Scall None
      (Evar _text_make (Tfunction ((tptr (tptr tschar)) :: nil) tint
                         cc_default))
      ((Eaddrof
         (Efield
           (Efield (Evar _d (Tstruct _document noattr)) _body
             (Tstruct _buffer noattr)) _data (tptr tschar))
         (tptr (tptr tschar))) :: nil))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield
           (Efield (Evar _d (Tstruct _document noattr)) _body
             (Tstruct _buffer noattr)) _data (tptr tschar)) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_local_put := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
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
      (Evar _text_put (Tfunction
                        ((tptr (tptr tschar)) :: (tptr tschar) :: nil) tvoid
                        cc_default))
      ((Eaddrof
         (Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar))
         (tptr (tptr tschar))) :: (Etempvar _t (tptr tschar)) :: nil))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar)) ::
         nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_made_twice := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _text_make (Tfunction ((tptr (tptr tschar)) :: nil) tint
                       cc_default))
    ((Eaddrof
       (Efield
         (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
           (Tstruct _buffer noattr)) _data (tptr tschar))
       (tptr (tptr tschar))) :: nil))
  (Ssequence
    (Scall (Some _t'1)
      (Evar _text_make (Tfunction ((tptr (tptr tschar)) :: nil) tint
                         cc_default))
      ((Eaddrof
         (Efield
           (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
             (Tstruct _buffer noattr)) _data (tptr tschar))
         (tptr (tptr tschar))) :: nil))
    (Sreturn (Some (Etempvar _t'1 tint)))))
|}.

Definition f_old_lost := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall (Some _t'1)
    (Evar _text_make (Tfunction ((tptr (tptr tschar)) :: nil) tint
                       cc_default))
    ((Eaddrof
       (Efield
         (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
           (Tstruct _buffer noattr)) _data (tptr tschar))
       (tptr (tptr tschar))) :: nil))
  (Sreturn (Some (Etempvar _t'1 tint))))
|}.

Definition f_copy_used := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: nil);
  fn_body :=
(Ssequence
  (Sset _t
    (Efield
      (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
        (Tstruct _buffer noattr)) _data (tptr tschar)))
  (Ssequence
    (Scall None
      (Evar _text_replace (Tfunction ((tptr (tptr tschar)) :: nil) tint
                            cc_default))
      ((Eaddrof
         (Efield
           (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
             (Tstruct _buffer noattr)) _data (tptr tschar))
         (tptr (tptr tschar))) :: nil))
    (Ssequence
      (Sifthenelse (Etempvar _t (tptr tschar))
        (Sassign
          (Ederef
            (Ebinop Oadd (Etempvar _t (tptr tschar))
              (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
          (Econst_int (Int.repr 1) tint))
        Sskip)
      (Sreturn (Some (Econst_int (Int.repr 1) tint))))))
|}.

Definition f_released_after := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _text_replace (Tfunction ((tptr (tptr tschar)) :: nil) tint
                          cc_default))
    ((Eaddrof
       (Efield
         (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
           (Tstruct _buffer noattr)) _data (tptr tschar))
       (tptr (tptr tschar))) :: nil))
  (Ssequence
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield
         (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
           (Tstruct _buffer noattr)) _data (tptr tschar)) :: nil))
    (Sreturn (Some (Econst_int (Int.repr 1) tint)))))
|}.

Definition f_local_leaks := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _text_make (Tfunction ((tptr (tptr tschar)) :: nil) tint
                       cc_default))
    ((Eaddrof (Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar))
       (tptr (tptr tschar))) :: nil))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition f_local_released_twice := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _text_make (Tfunction ((tptr (tptr tschar)) :: nil) tint
                       cc_default))
    ((Eaddrof (Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar))
       (tptr (tptr tschar))) :: nil))
  (Ssequence
    (Scall None
      (Evar _text_clear (Tfunction ((tptr (tptr tschar)) :: nil) tvoid
                          cc_default))
      ((Eaddrof
         (Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar))
         (tptr (tptr tschar))) :: nil))
    (Ssequence
      (Scall None
        (Evar _text_make (Tfunction ((tptr (tptr tschar)) :: nil) tint
                           cc_default))
        ((Eaddrof
           (Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar))
           (tptr (tptr tschar))) :: nil))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar)) ::
           nil))
        (Ssequence
          (Scall None
            (Evar _text_clear (Tfunction ((tptr (tptr tschar)) :: nil) tvoid
                                cc_default))
            ((Eaddrof
               (Efield (Evar _b (Tstruct _buffer noattr)) _data
                 (tptr tschar)) (tptr (tptr tschar))) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_put_next := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (tptr tschar))) :: (_t, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
    (Econst_int (Int.repr 0) tint))
  (Sassign
    (Ederef
      (Ebinop Oadd (Etempvar _s (tptr (tptr tschar)))
        (Econst_int (Int.repr 1) tint) (tptr (tptr tschar))) (tptr tschar))
    (Etempvar _t (tptr tschar))))
|}.

Definition f_put_bytes_after := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (tptr tschar))) :: (_t, (tptr tschar)) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
    (Econst_int (Int.repr 0) tint))
  (Sassign
    (Ederef
      (Ecast
        (Ebinop Oadd (Ecast (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
          (Econst_int (Int.repr 8) tint) (tptr tschar)) (tptr (tptr tschar)))
      (tptr tschar)) (Etempvar _t (tptr tschar))))
|}.

Definition f_put_at := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (tptr tschar))) :: (_t, (tptr tschar)) ::
                (_i, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Ederef (Etempvar _s (tptr (tptr tschar))) (tptr tschar))
    (Econst_int (Int.repr 0) tint))
  (Sassign
    (Ederef
      (Ebinop Oadd (Etempvar _s (tptr (tptr tschar))) (Etempvar _i tint)
        (tptr (tptr tschar))) (tptr tschar)) (Etempvar _t (tptr tschar))))
|}.

Definition f_local_never_set := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _uses tint)
    (Econst_int (Int.repr 1) tint))
  (Ssequence
    (Scall None
      (Evar _text_replace (Tfunction ((tptr (tptr tschar)) :: nil) tint
                            cc_default))
      ((Eaddrof
         (Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar))
         (tptr (tptr tschar))) :: nil))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar)) ::
         nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition composites : list composite_definition :=
(Composite _buffer Struct
   (Member_plain _uses tint :: Member_plain _data (tptr tschar) ::
    Member_plain _size tulong :: nil)
   noattr ::
 Composite _document Struct
   (Member_plain _kind tint :: Member_plain _body (Tstruct _buffer noattr) ::
    nil)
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
 (_text_clear, Gfun(Internal f_text_clear)) ::
 (_text_put, Gfun(Internal f_text_put)) ::
 (_make_field, Gfun(Internal f_make_field)) ::
 (_replace_field, Gfun(Internal f_replace_field)) ::
 (_replace_rounds, Gfun(Internal f_replace_rounds)) ::
 (_clear_then_make, Gfun(Internal f_clear_then_make)) ::
 (_replace_inner, Gfun(Internal f_replace_inner)) ::
 (_clear_field, Gfun(Internal f_clear_field)) ::
 (_local_field, Gfun(Internal f_local_field)) ::
 (_local_inner, Gfun(Internal f_local_inner)) ::
 (_local_put, Gfun(Internal f_local_put)) ::
 (_made_twice, Gfun(Internal f_made_twice)) ::
 (_old_lost, Gfun(Internal f_old_lost)) ::
 (_copy_used, Gfun(Internal f_copy_used)) ::
 (_released_after, Gfun(Internal f_released_after)) ::
 (_local_leaks, Gfun(Internal f_local_leaks)) ::
 (_local_released_twice, Gfun(Internal f_local_released_twice)) ::
 (_put_next, Gfun(Internal f_put_next)) ::
 (_put_bytes_after, Gfun(Internal f_put_bytes_after)) ::
 (_put_at, Gfun(Internal f_put_at)) ::
 (_local_never_set, Gfun(Internal f_local_never_set)) :: nil).

Definition public_idents : list ident :=
(_local_never_set :: _put_at :: _put_bytes_after :: _put_next ::
 _local_released_twice :: _local_leaks :: _released_after :: _copy_used ::
 _old_lost :: _made_twice :: _local_put :: _local_inner :: _local_field ::
 _clear_field :: _replace_inner :: _clear_then_make :: _replace_rounds ::
 _replace_field :: _make_field :: _text_put :: _text_clear ::
 _text_replace :: _text_make :: _free :: _malloc :: ___builtin_debug ::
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


