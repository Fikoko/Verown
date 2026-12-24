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
  Definition source_file := "lengths.c".
  Definition normalized := false.
End Info.

Definition __214 : ident := $"_214".
Definition __216 : ident := $"_216".
Definition __218 : ident := $"_218".
Definition __220 : ident := $"_220".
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
Definition __res : ident := $"_res".
Definition _bad_argument : ident := $"bad_argument".
Definition _bad_hide : ident := $"bad_hide".
Definition _bad_hide_call : ident := $"bad_hide_call".
Definition _bad_hide_cast : ident := $"bad_hide_cast".
Definition _bad_hide_result : ident := $"bad_hide_result".
Definition _bad_len_pointer : ident := $"bad_len_pointer".
Definition _bad_read_cast : ident := $"bad_read_cast".
Definition _bad_read_struct : ident := $"bad_read_struct".
Definition _bad_read_union : ident := $"bad_read_union".
Definition _bad_store : ident := $"bad_store".
Definition _c : ident := $"c".
Definition _cap : ident := $"cap".
Definition _counted_len : ident := $"counted_len".
Definition _e : ident := $"e".
Definition _end : ident := $"end".
Definition _free : ident := $"free".
Definition _inner : ident := $"inner".
Definition _items : ident := $"items".
Definition _len : ident := $"len".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _n : ident := $"n".
Definition _number : ident := $"number".
Definition _ok_main : ident := $"ok_main".
Definition _pointer : ident := $"pointer".
Definition _r : ident := $"r".
Definition _range_size : ident := $"range_size".
Definition _start : ident := $"start".
Definition _undefined_sum : ident := $"undefined_sum".
Definition _uses : ident := $"uses".
Definition _v : ident := $"v".
Definition _vec_free : ident := $"vec_free".
Definition _vec_left : ident := $"vec_left".
Definition _vec_len : ident := $"vec_len".
Definition _vec_len_of : ident := $"vec_len_of".
Definition _vec_len_of_copy : ident := $"vec_len_of_copy".
Definition _vec_set_len : ident := $"vec_set_len".
Definition _vec_with : ident := $"vec_with".
Definition _w : ident := $"w".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.

Definition f_vec_len := {|
  fn_return := tulong;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, tulong) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Etempvar _v (tptr (Tstruct __214 noattr)))
    (Sset _t'1
      (Ecast
        (Efield
          (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
            (Tstruct __214 noattr)) _len tulong) tulong))
    (Sset _t'1 (Ecast (Econst_int (Int.repr 0) tint) tulong)))
  (Sreturn (Some (Etempvar _t'1 tulong))))
|}.

Definition f_vec_left := {|
  fn_return := tulong;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sreturn (Some (Ebinop Osub
                 (Efield
                   (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                     (Tstruct __214 noattr)) _cap tulong)
                 (Efield
                   (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                     (Tstruct __214 noattr)) _len tulong) tulong)))
|}.

Definition f_counted_len := {|
  fn_return := tulong;
  fn_callconv := cc_default;
  fn_params := ((_c, (tptr (Tstruct __216 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sreturn (Some (Ebinop Oadd
                 (Efield
                   (Efield
                     (Ederef (Etempvar _c (tptr (Tstruct __216 noattr)))
                       (Tstruct __216 noattr)) _inner (Tstruct __214 noattr))
                   _len tulong)
                 (Efield
                   (Ederef (Etempvar _c (tptr (Tstruct __216 noattr)))
                     (Tstruct __216 noattr)) _uses tulong) tulong)))
|}.

Definition f_vec_with := {|
  fn_return := tvoid;
  fn_callconv := {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|};
  fn_params := ((__res, (tptr (Tstruct __214 noattr))) :: (_cap, tulong) ::
                nil);
  fn_vars := ((_v, (Tstruct __214 noattr)) :: nil);
  fn_temps := ((_t'2, tulong) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Ebinop Omul (Etempvar _cap tulong) (Esizeof tint tulong) tulong) ::
       nil))
    (Sassign (Efield (Evar _v (Tstruct __214 noattr)) _items (tptr tint))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sassign (Efield (Evar _v (Tstruct __214 noattr)) _len tulong)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Ssequence
        (Sifthenelse (Efield (Evar _v (Tstruct __214 noattr)) _items
                       (tptr tint))
          (Sset _t'2 (Ecast (Etempvar _cap tulong) tulong))
          (Sset _t'2 (Ecast (Econst_int (Int.repr 0) tint) tulong)))
        (Sassign (Efield (Evar _v (Tstruct __214 noattr)) _cap tulong)
          (Etempvar _t'2 tulong)))
      (Ssequence
        (Sassign
          (Ederef (Etempvar __res (tptr (Tstruct __214 noattr)))
            (Tstruct __214 noattr)) (Evar _v (Tstruct __214 noattr)))
        (Sreturn None)))))
|}.

Definition f_undefined_sum := {|
  fn_return := tulong;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sreturn (Some (Ebinop Oadd
                 (Efield
                   (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                     (Tstruct __214 noattr)) _len tulong)
                 (Ecast
                   (Efield
                     (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                       (Tstruct __214 noattr)) _items (tptr tint)) tulong)
                 tulong)))
|}.

Definition f_vec_len_of := {|
  fn_return := tulong;
  fn_callconv := cc_default;
  fn_params := ((_v, (Tstruct __214 noattr)) :: nil);
  fn_vars := ((_v, (Tstruct __214 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Evar _v (Tstruct __214 noattr))
    (Etempvar _v (Tstruct __214 noattr)))
  (Sreturn (Some (Efield (Evar _v (Tstruct __214 noattr)) _len tulong))))
|}.

Definition f_vec_len_of_copy := {|
  fn_return := tulong;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, tulong) :: nil);
  fn_body :=
(Ssequence
  (Scall (Some _t'1)
    (Evar _vec_len_of (Tfunction ((Tstruct __214 noattr) :: nil) tulong
                        cc_default))
    ((Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
       (Tstruct __214 noattr)) :: nil))
  (Sreturn (Some (Etempvar _t'1 tulong))))
|}.

Definition f_range_size := {|
  fn_return := tlong;
  fn_callconv := cc_default;
  fn_params := ((_r, (Tstruct __218 noattr)) :: nil);
  fn_vars := ((_r, (Tstruct __218 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Evar _r (Tstruct __218 noattr))
    (Etempvar _r (Tstruct __218 noattr)))
  (Sreturn (Some (Ebinop Osub
                   (Efield (Evar _r (Tstruct __218 noattr)) _end tlong)
                   (Efield (Evar _r (Tstruct __218 noattr)) _start tlong)
                   tlong))))
|}.

Definition f_vec_set_len := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: (_n, tulong) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sifthenelse (Ebinop Ole (Etempvar _n tulong)
               (Efield
                 (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                   (Tstruct __214 noattr)) _cap tulong) tint)
  (Sassign
    (Efield
      (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
        (Tstruct __214 noattr)) _len tulong) (Etempvar _n tulong))
  Sskip)
|}.

Definition f_vec_free := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sifthenelse (Eunop Onotbool (Etempvar _v (tptr (Tstruct __214 noattr)))
                 tint)
    (Sreturn None)
    Sskip)
  (Ssequence
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield
         (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
           (Tstruct __214 noattr)) _items (tptr tint)) :: nil))
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
            (Tstruct __214 noattr)) _items (tptr tint))
        (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
              (Tstruct __214 noattr)) _len tulong)
          (Econst_int (Int.repr 0) tint))
        (Sassign
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
              (Tstruct __214 noattr)) _cap tulong)
          (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_bad_len_pointer := {|
  fn_return := tulong;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sreturn (Some (Ecast
                 (Efield
                   (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
                     (Tstruct __214 noattr)) _items (tptr tint)) tulong)))
|}.

Definition f_bad_hide := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sassign
  (Efield
    (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
      (Tstruct __214 noattr)) _len tulong)
  (Ecast
    (Efield
      (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
        (Tstruct __214 noattr)) _items (tptr tint)) tulong))
|}.

Definition f_bad_hide_cast := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sassign
  (Ederef
    (Ecast
      (Eaddrof
        (Efield
          (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
            (Tstruct __214 noattr)) _len tulong) (tptr tulong))
      (tptr (tptr tint))) (tptr tint))
  (Efield
    (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
      (Tstruct __214 noattr)) _items (tptr tint)))
|}.

Definition f_bad_hide_call := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Scall None
  (Evar _vec_set_len (Tfunction
                       ((tptr (Tstruct __214 noattr)) :: tulong :: nil) tvoid
                       cc_default))
  ((Etempvar _v (tptr (Tstruct __214 noattr))) ::
   (Ecast
     (Efield
       (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
         (Tstruct __214 noattr)) _items (tptr tint)) tulong) :: nil))
|}.

Definition f_bad_hide_result := {|
  fn_return := tvoid;
  fn_callconv := {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|};
  fn_params := ((__res, (tptr (Tstruct __214 noattr))) ::
                (_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := ((_w, (Tstruct __214 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _w (Tstruct __214 noattr)) _items (tptr tint))
    (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Sassign (Efield (Evar _w (Tstruct __214 noattr)) _cap tulong)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sassign (Efield (Evar _w (Tstruct __214 noattr)) _len tulong)
        (Ecast
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
              (Tstruct __214 noattr)) _items (tptr tint)) tulong))
      (Ssequence
        (Sassign
          (Ederef (Etempvar __res (tptr (Tstruct __214 noattr)))
            (Tstruct __214 noattr)) (Evar _w (Tstruct __214 noattr)))
        (Sreturn None)))))
|}.

Definition f_bad_read_cast := {|
  fn_return := tulong;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sreturn (Some (Ederef
                 (Ecast (Etempvar _v (tptr (Tstruct __214 noattr)))
                   (tptr tulong)) tulong)))
|}.

Definition f_bad_read_struct := {|
  fn_return := tulong;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sreturn (Some (Efield
                 (Ederef
                   (Ecast (Etempvar _v (tptr (Tstruct __214 noattr)))
                     (tptr (Tstruct __218 noattr))) (Tstruct __218 noattr))
                 _start tlong)))
|}.

Definition f_bad_read_union := {|
  fn_return := tulong;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __214 noattr))) :: nil);
  fn_vars := ((_e, (Tunion __220 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _e (Tunion __220 noattr)) _pointer (tptr tint))
    (Efield
      (Ederef (Etempvar _v (tptr (Tstruct __214 noattr)))
        (Tstruct __214 noattr)) _items (tptr tint)))
  (Sreturn (Some (Efield (Evar _e (Tunion __220 noattr)) _number tulong))))
|}.

Definition f_ok_main := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __214 noattr)) :: (_r, (Tstruct __218 noattr)) ::
              (__res, (Tstruct __214 noattr)) :: nil);
  fn_temps := ((_n, tulong) :: (_t'3, tlong) :: (_t'2, tulong) ::
               (_t'1, tulong) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _vec_with (Tfunction
                        ((tptr (Tstruct __214 noattr)) :: tulong :: nil)
                        tvoid
                        {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: (Econst_int (Int.repr 4) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __214 noattr))
      (Evar __res (Tstruct __214 noattr))))
  (Ssequence
    (Sassign (Efield (Evar _r (Tstruct __218 noattr)) _start tlong)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sassign (Efield (Evar _r (Tstruct __218 noattr)) _end tlong)
        (Econst_int (Int.repr 3) tint))
      (Ssequence
        (Scall None
          (Evar _vec_set_len (Tfunction
                               ((tptr (Tstruct __214 noattr)) :: tulong ::
                                nil) tvoid cc_default))
          ((Eaddrof (Evar _v (Tstruct __214 noattr))
             (tptr (Tstruct __214 noattr))) ::
           (Ebinop Osub (Efield (Evar _v (Tstruct __214 noattr)) _cap tulong)
             (Econst_int (Int.repr 1) tint) tulong) :: nil))
        (Ssequence
          (Ssequence
            (Ssequence
              (Ssequence
                (Scall (Some _t'1)
                  (Evar _vec_len (Tfunction
                                   ((tptr (Tstruct __214 noattr)) :: nil)
                                   tulong cc_default))
                  ((Eaddrof (Evar _v (Tstruct __214 noattr))
                     (tptr (Tstruct __214 noattr))) :: nil))
                (Scall (Some _t'2)
                  (Evar _vec_len_of (Tfunction
                                      ((Tstruct __214 noattr) :: nil) tulong
                                      cc_default))
                  ((Evar _v (Tstruct __214 noattr)) :: nil)))
              (Scall (Some _t'3)
                (Evar _range_size (Tfunction ((Tstruct __218 noattr) :: nil)
                                    tlong cc_default))
                ((Evar _r (Tstruct __218 noattr)) :: nil)))
            (Sset _n
              (Ebinop Oadd
                (Ebinop Oadd (Etempvar _t'1 tulong) (Etempvar _t'2 tulong)
                  tulong) (Etempvar _t'3 tlong) tulong)))
          (Ssequence
            (Sifthenelse (Ebinop Ogt
                           (Efield (Evar _v (Tstruct __214 noattr)) _len
                             tulong) (Econst_int (Int.repr 0) tint) tint)
              (Sassign
                (Ederef
                  (Ebinop Oadd
                    (Efield (Evar _v (Tstruct __214 noattr)) _items
                      (tptr tint))
                    (Ebinop Osub
                      (Efield (Evar _v (Tstruct __214 noattr)) _len tulong)
                      (Econst_int (Int.repr 1) tint) tulong) (tptr tint))
                  tint) (Econst_int (Int.repr 1) tint))
              Sskip)
            (Ssequence
              (Scall None
                (Evar _vec_free (Tfunction
                                  ((tptr (Tstruct __214 noattr)) :: nil)
                                  tvoid cc_default))
                ((Eaddrof (Evar _v (Tstruct __214 noattr))
                   (tptr (Tstruct __214 noattr))) :: nil))
              (Sreturn (Some (Ebinop Ogt (Etempvar _n tulong)
                               (Econst_int (Int.repr 5) tint) tint))))))))))
|}.

Definition f_bad_store := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __214 noattr)) ::
              (__res, (Tstruct __214 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _vec_with (Tfunction
                        ((tptr (Tstruct __214 noattr)) :: tulong :: nil)
                        tvoid
                        {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: (Econst_int (Int.repr 4) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __214 noattr))
      (Evar __res (Tstruct __214 noattr))))
  (Ssequence
    (Sassign (Efield (Evar _v (Tstruct __214 noattr)) _len tulong)
      (Ecast (Efield (Evar _v (Tstruct __214 noattr)) _items (tptr tint))
        tulong))
    (Ssequence
      (Scall None
        (Evar _vec_free (Tfunction ((tptr (Tstruct __214 noattr)) :: nil)
                          tvoid cc_default))
        ((Eaddrof (Evar _v (Tstruct __214 noattr))
           (tptr (Tstruct __214 noattr))) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_bad_argument := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __214 noattr)) ::
              (__res, (Tstruct __214 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _vec_with (Tfunction
                        ((tptr (Tstruct __214 noattr)) :: tulong :: nil)
                        tvoid
                        {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) :: (Econst_int (Int.repr 4) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __214 noattr))
      (Evar __res (Tstruct __214 noattr))))
  (Ssequence
    (Scall None
      (Evar _vec_set_len (Tfunction
                           ((tptr (Tstruct __214 noattr)) :: tulong :: nil)
                           tvoid cc_default))
      ((Eaddrof (Evar _v (Tstruct __214 noattr))
         (tptr (Tstruct __214 noattr))) ::
       (Ecast (Efield (Evar _v (Tstruct __214 noattr)) _items (tptr tint))
         tulong) :: nil))
    (Ssequence
      (Scall None
        (Evar _vec_free (Tfunction ((tptr (Tstruct __214 noattr)) :: nil)
                          tvoid cc_default))
        ((Eaddrof (Evar _v (Tstruct __214 noattr))
           (tptr (Tstruct __214 noattr))) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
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
    (Scall (Some _t'1) (Evar _ok_main (Tfunction nil tint cc_default)) nil)
    (Sreturn (Some (Etempvar _t'1 tint))))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition composites : list composite_definition :=
(Composite __214 Struct
   (Member_plain _items (tptr tint) :: Member_plain _len tulong ::
    Member_plain _cap tulong :: nil)
   noattr ::
 Composite __216 Struct
   (Member_plain _inner (Tstruct __214 noattr) ::
    Member_plain _uses tulong :: nil)
   noattr ::
 Composite __218 Struct
   (Member_plain _start tlong :: Member_plain _end tlong :: nil)
   noattr ::
 Composite __220 Union
   (Member_plain _pointer (tptr tint) :: Member_plain _number tulong :: nil)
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
 (_vec_len, Gfun(Internal f_vec_len)) ::
 (_vec_left, Gfun(Internal f_vec_left)) ::
 (_counted_len, Gfun(Internal f_counted_len)) ::
 (_vec_with, Gfun(Internal f_vec_with)) ::
 (_undefined_sum, Gfun(Internal f_undefined_sum)) ::
 (_vec_len_of, Gfun(Internal f_vec_len_of)) ::
 (_vec_len_of_copy, Gfun(Internal f_vec_len_of_copy)) ::
 (_range_size, Gfun(Internal f_range_size)) ::
 (_vec_set_len, Gfun(Internal f_vec_set_len)) ::
 (_vec_free, Gfun(Internal f_vec_free)) ::
 (_bad_len_pointer, Gfun(Internal f_bad_len_pointer)) ::
 (_bad_hide, Gfun(Internal f_bad_hide)) ::
 (_bad_hide_cast, Gfun(Internal f_bad_hide_cast)) ::
 (_bad_hide_call, Gfun(Internal f_bad_hide_call)) ::
 (_bad_hide_result, Gfun(Internal f_bad_hide_result)) ::
 (_bad_read_cast, Gfun(Internal f_bad_read_cast)) ::
 (_bad_read_struct, Gfun(Internal f_bad_read_struct)) ::
 (_bad_read_union, Gfun(Internal f_bad_read_union)) ::
 (_ok_main, Gfun(Internal f_ok_main)) ::
 (_bad_store, Gfun(Internal f_bad_store)) ::
 (_bad_argument, Gfun(Internal f_bad_argument)) ::
 (_main, Gfun(Internal f_main)) :: nil).

Definition public_idents : list ident :=
(_main :: _bad_argument :: _bad_store :: _ok_main :: _bad_read_union ::
 _bad_read_struct :: _bad_read_cast :: _bad_hide_result :: _bad_hide_call ::
 _bad_hide_cast :: _bad_hide :: _bad_len_pointer :: _vec_free ::
 _vec_set_len :: _range_size :: _vec_len_of_copy :: _vec_len_of ::
 _undefined_sum :: _vec_with :: _counted_len :: _vec_left :: _vec_len ::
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


