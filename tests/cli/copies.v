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
  Definition source_file := "copies.c".
  Definition normalized := false.
End Info.

Definition __214 : ident := $"_214".
Definition __216 : ident := $"_216".
Definition __218 : ident := $"_218".
Definition __220 : ident := $"_220".
Definition __222 : ident := $"_222".
Definition __224 : ident := $"_224".
Definition __226 : ident := $"_226".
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
Definition __res__1 : ident := $"_res__1".
Definition __res__2 : ident := $"_res__2".
Definition _at : ident := $"at".
Definition _bad_argument : ident := $"bad_argument".
Definition _bad_copy : ident := $"bad_copy".
Definition _bad_copy_field : ident := $"bad_copy_field".
Definition _bad_copy_into : ident := $"bad_copy_into".
Definition _bad_hide_array : ident := $"bad_hide_array".
Definition _bad_keep : ident := $"bad_keep".
Definition _bad_put : ident := $"bad_put".
Definition _bad_put_cast : ident := $"bad_put_cast".
Definition _bad_put_union : ident := $"bad_put_union".
Definition _bad_released : ident := $"bad_released".
Definition _bad_untracked : ident := $"bad_untracked".
Definition _by : ident := $"by".
Definition _cap : ident := $"cap".
Definition _corners : ident := $"corners".
Definition _first : ident := $"first".
Definition _free : ident := $"free".
Definition _i : ident := $"i".
Definition _id : ident := $"id".
Definition _ignores : ident := $"ignores".
Definition _items : ident := $"items".
Definition _kept : ident := $"kept".
Definition _l : ident := $"l".
Definition _len : ident := $"len".
Definition _m : ident := $"m".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _n : ident := $"n".
Definition _name : ident := $"name".
Definition _number : ident := $"number".
Definition _ok_arguments : ident := $"ok_arguments".
Definition _ok_copy : ident := $"ok_copy".
Definition _ok_main : ident := $"ok_main".
Definition _ok_outlives : ident := $"ok_outlives".
Definition _owner : ident := $"owner".
Definition _p : ident := $"p".
Definition _pointer : ident := $"pointer".
Definition _r : ident := $"r".
Definition _s : ident := $"s".
Definition _shape_moved : ident := $"shape_moved".
Definition _some : ident := $"some".
Definition _strict_copy_pointer : ident := $"strict_copy_pointer".
Definition _strict_copy_union : ident := $"strict_copy_union".
Definition _sum : ident := $"sum".
Definition _t : ident := $"t".
Definition _tag : ident := $"tag".
Definition _to : ident := $"to".
Definition _u : ident := $"u".
Definition _v : ident := $"v".
Definition _value : ident := $"value".
Definition _vec_free : ident := $"vec_free".
Definition _vec_pop : ident := $"vec_pop".
Definition _vec_push : ident := $"vec_push".
Definition _vec_with : ident := $"vec_with".
Definition _x : ident := $"x".
Definition _y : ident := $"y".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.

Definition f_vec_with := {|
  fn_return := tvoid;
  fn_callconv := {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|};
  fn_params := ((__res, (tptr (Tstruct __220 noattr))) :: (_cap, tint) ::
                nil);
  fn_vars := ((_v, (Tstruct __220 noattr)) :: nil);
  fn_temps := ((_t'2, tint) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Ebinop Omul (Etempvar _cap tint)
         (Esizeof (Tstruct __216 noattr) tulong) tulong) :: nil))
    (Sassign
      (Efield (Evar _v (Tstruct __220 noattr)) _items
        (tptr (Tstruct __216 noattr))) (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sassign (Efield (Evar _v (Tstruct __220 noattr)) _len tint)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Ssequence
        (Sifthenelse (Efield (Evar _v (Tstruct __220 noattr)) _items
                       (tptr (Tstruct __216 noattr)))
          (Sset _t'2 (Ecast (Etempvar _cap tint) tint))
          (Sset _t'2 (Ecast (Econst_int (Int.repr 0) tint) tint)))
        (Sassign (Efield (Evar _v (Tstruct __220 noattr)) _cap tint)
          (Etempvar _t'2 tint)))
      (Ssequence
        (Sassign
          (Ederef (Etempvar __res (tptr (Tstruct __220 noattr)))
            (Tstruct __220 noattr)) (Evar _v (Tstruct __220 noattr)))
        (Sreturn None)))))
|}.

Definition f_vec_push := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __220 noattr))) ::
                (_s, (Tstruct __216 noattr)) :: nil);
  fn_vars := ((_s, (Tstruct __216 noattr)) :: nil);
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Evar _s (Tstruct __216 noattr))
    (Etempvar _s (Tstruct __216 noattr)))
  (Ssequence
    (Sifthenelse (Ebinop Oge
                   (Efield
                     (Ederef (Etempvar _v (tptr (Tstruct __220 noattr)))
                       (Tstruct __220 noattr)) _len tint)
                   (Efield
                     (Ederef (Etempvar _v (tptr (Tstruct __220 noattr)))
                       (Tstruct __220 noattr)) _cap tint) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Ssequence
          (Sset _t'1
            (Efield
              (Ederef (Etempvar _v (tptr (Tstruct __220 noattr)))
                (Tstruct __220 noattr)) _len tint))
          (Sassign
            (Efield
              (Ederef (Etempvar _v (tptr (Tstruct __220 noattr)))
                (Tstruct __220 noattr)) _len tint)
            (Ebinop Oadd (Etempvar _t'1 tint) (Econst_int (Int.repr 1) tint)
              tint)))
        (Sassign
          (Ederef
            (Ebinop Oadd
              (Efield
                (Ederef (Etempvar _v (tptr (Tstruct __220 noattr)))
                  (Tstruct __220 noattr)) _items
                (tptr (Tstruct __216 noattr))) (Etempvar _t'1 tint)
              (tptr (Tstruct __216 noattr))) (Tstruct __216 noattr))
          (Evar _s (Tstruct __216 noattr))))
      (Sreturn (Some (Econst_int (Int.repr 1) tint))))))
|}.

Definition f_vec_pop := {|
  fn_return := tvoid;
  fn_callconv := {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|};
  fn_params := ((__res, (tptr (Tstruct __218 noattr))) ::
                (_v, (tptr (Tstruct __220 noattr))) :: nil);
  fn_vars := ((_m, (Tstruct __218 noattr)) :: nil);
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _m (Tstruct __218 noattr)) _some tbool)
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sifthenelse (Ebinop Oeq
                   (Efield
                     (Ederef (Etempvar _v (tptr (Tstruct __220 noattr)))
                       (Tstruct __220 noattr)) _len tint)
                   (Econst_int (Int.repr 0) tint) tint)
      (Ssequence
        (Sassign
          (Ederef (Etempvar __res (tptr (Tstruct __218 noattr)))
            (Tstruct __218 noattr)) (Evar _m (Tstruct __218 noattr)))
        (Sreturn None))
      Sskip)
    (Ssequence
      (Sassign (Efield (Evar _m (Tstruct __218 noattr)) _some tbool)
        (Econst_int (Int.repr 1) tint))
      (Ssequence
        (Ssequence
          (Ssequence
            (Sset _t'1
              (Ecast
                (Ebinop Osub
                  (Efield
                    (Ederef (Etempvar _v (tptr (Tstruct __220 noattr)))
                      (Tstruct __220 noattr)) _len tint)
                  (Econst_int (Int.repr 1) tint) tint) tint))
            (Sassign
              (Efield
                (Ederef (Etempvar _v (tptr (Tstruct __220 noattr)))
                  (Tstruct __220 noattr)) _len tint) (Etempvar _t'1 tint)))
          (Sassign
            (Efield (Evar _m (Tstruct __218 noattr)) _value
              (Tstruct __216 noattr))
            (Ederef
              (Ebinop Oadd
                (Efield
                  (Ederef (Etempvar _v (tptr (Tstruct __220 noattr)))
                    (Tstruct __220 noattr)) _items
                  (tptr (Tstruct __216 noattr))) (Etempvar _t'1 tint)
                (tptr (Tstruct __216 noattr))) (Tstruct __216 noattr))))
        (Ssequence
          (Sassign
            (Ederef (Etempvar __res (tptr (Tstruct __218 noattr)))
              (Tstruct __218 noattr)) (Evar _m (Tstruct __218 noattr)))
          (Sreturn None))))))
|}.

Definition f_shape_moved := {|
  fn_return := tvoid;
  fn_callconv := {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|};
  fn_params := ((__res, (tptr (Tstruct __216 noattr))) ::
                (_s, (Tstruct __216 noattr)) ::
                (_by, (Tstruct __214 noattr)) :: nil);
  fn_vars := ((_s, (Tstruct __216 noattr)) ::
              (_by, (Tstruct __214 noattr)) ::
              (_r, (Tstruct __216 noattr)) :: nil);
  fn_temps := ((_i, tint) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Evar _s (Tstruct __216 noattr))
    (Etempvar _s (Tstruct __216 noattr)))
  (Ssequence
    (Sassign (Evar _by (Tstruct __214 noattr))
      (Etempvar _by (Tstruct __214 noattr)))
    (Ssequence
      (Sassign (Evar _r (Tstruct __216 noattr))
        (Evar _s (Tstruct __216 noattr)))
      (Ssequence
        (Ssequence
          (Sset _i (Econst_int (Int.repr 0) tint))
          (Sloop
            (Ssequence
              (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                             (Econst_int (Int.repr 4) tint) tint)
                Sskip
                Sbreak)
              (Ssequence
                (Sassign
                  (Efield
                    (Ederef
                      (Ebinop Oadd
                        (Efield (Evar _r (Tstruct __216 noattr)) _corners
                          (tarray (Tstruct __214 noattr) 4))
                        (Etempvar _i tint) (tptr (Tstruct __214 noattr)))
                      (Tstruct __214 noattr)) _x tint)
                  (Ebinop Oadd
                    (Efield
                      (Ederef
                        (Ebinop Oadd
                          (Efield (Evar _r (Tstruct __216 noattr)) _corners
                            (tarray (Tstruct __214 noattr) 4))
                          (Etempvar _i tint) (tptr (Tstruct __214 noattr)))
                        (Tstruct __214 noattr)) _x tint)
                    (Efield (Evar _by (Tstruct __214 noattr)) _x tint) tint))
                (Sassign
                  (Efield
                    (Ederef
                      (Ebinop Oadd
                        (Efield (Evar _r (Tstruct __216 noattr)) _corners
                          (tarray (Tstruct __214 noattr) 4))
                        (Etempvar _i tint) (tptr (Tstruct __214 noattr)))
                      (Tstruct __214 noattr)) _y tint)
                  (Ebinop Oadd
                    (Efield
                      (Ederef
                        (Ebinop Oadd
                          (Efield (Evar _r (Tstruct __216 noattr)) _corners
                            (tarray (Tstruct __214 noattr) 4))
                          (Etempvar _i tint) (tptr (Tstruct __214 noattr)))
                        (Tstruct __214 noattr)) _y tint)
                    (Efield (Evar _by (Tstruct __214 noattr)) _y tint) tint))))
            (Sset _i
              (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
                tint))))
        (Ssequence
          (Sassign
            (Ederef
              (Ebinop Oadd
                (Efield (Evar _r (Tstruct __216 noattr)) _corners
                  (tarray (Tstruct __214 noattr) 4))
                (Econst_int (Int.repr 0) tint) (tptr (Tstruct __214 noattr)))
              (Tstruct __214 noattr)) (Evar _by (Tstruct __214 noattr)))
          (Ssequence
            (Sassign
              (Ederef (Etempvar __res (tptr (Tstruct __216 noattr)))
                (Tstruct __216 noattr)) (Evar _r (Tstruct __216 noattr)))
            (Sreturn None)))))))
|}.

Definition f_vec_free := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct __220 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sifthenelse (Eunop Onotbool (Etempvar _v (tptr (Tstruct __220 noattr)))
                 tint)
    (Sreturn None)
    Sskip)
  (Ssequence
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield
         (Ederef (Etempvar _v (tptr (Tstruct __220 noattr)))
           (Tstruct __220 noattr)) _items (tptr (Tstruct __216 noattr))) ::
       nil))
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _v (tptr (Tstruct __220 noattr)))
            (Tstruct __220 noattr)) _items (tptr (Tstruct __216 noattr)))
        (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct __220 noattr)))
              (Tstruct __220 noattr)) _len tint)
          (Econst_int (Int.repr 0) tint))
        (Sassign
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct __220 noattr)))
              (Tstruct __220 noattr)) _cap tint)
          (Econst_int (Int.repr 0) tint))))))
|}.

Definition v_kept := {|
  gvar_info := (Tstruct __222 noattr);
  gvar_init := (Init_space 16 :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition f_bad_keep := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_l, (Tstruct __222 noattr)) :: nil);
  fn_vars := ((_l, (Tstruct __222 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Evar _l (Tstruct __222 noattr))
    (Etempvar _l (Tstruct __222 noattr)))
  (Sassign (Evar _kept (Tstruct __222 noattr))
    (Evar _l (Tstruct __222 noattr))))
|}.

Definition f_bad_put := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_to, (tptr (Tstruct __222 noattr))) ::
                (_l, (Tstruct __222 noattr)) :: nil);
  fn_vars := ((_l, (Tstruct __222 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Evar _l (Tstruct __222 noattr))
    (Etempvar _l (Tstruct __222 noattr)))
  (Sassign
    (Ederef (Etempvar _to (tptr (Tstruct __222 noattr)))
      (Tstruct __222 noattr)) (Evar _l (Tstruct __222 noattr))))
|}.

Definition f_bad_put_union := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_to, (tptr (Tstruct __226 noattr))) ::
                (_t, (Tstruct __226 noattr)) :: nil);
  fn_vars := ((_t, (Tstruct __226 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Evar _t (Tstruct __226 noattr))
    (Etempvar _t (Tstruct __226 noattr)))
  (Sassign
    (Ederef (Etempvar _to (tptr (Tstruct __226 noattr)))
      (Tstruct __226 noattr)) (Evar _t (Tstruct __226 noattr))))
|}.

Definition f_bad_put_cast := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_to, (tptr (Tstruct __214 noattr))) ::
                (_l, (tptr (Tstruct __222 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sassign
  (Ederef (Etempvar _to (tptr (Tstruct __214 noattr)))
    (Tstruct __214 noattr))
  (Ederef
    (Ecast
      (Eaddrof
        (Efield
          (Ederef (Etempvar _l (tptr (Tstruct __222 noattr)))
            (Tstruct __222 noattr)) _owner (tptr tint)) (tptr (tptr tint)))
      (tptr (Tstruct __214 noattr))) (Tstruct __214 noattr)))
|}.

Definition f_bad_hide_array := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct __216 noattr))) ::
                (_v, (tptr (Tstruct __220 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sassign
  (Ederef
    (Ecast
      (Efield
        (Ederef (Etempvar _s (tptr (Tstruct __216 noattr)))
          (Tstruct __216 noattr)) _corners (tarray (Tstruct __214 noattr) 4))
      (tptr (tptr (Tstruct __216 noattr)))) (tptr (Tstruct __216 noattr)))
  (Efield
    (Ederef (Etempvar _v (tptr (Tstruct __220 noattr)))
      (Tstruct __220 noattr)) _items (tptr (Tstruct __216 noattr))))
|}.

Definition f_ok_main := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __220 noattr)) :: (_s, (Tstruct __216 noattr)) ::
              (_p, (Tstruct __214 noattr)) :: (_m, (Tstruct __218 noattr)) ::
              (__res, (Tstruct __218 noattr)) ::
              (__res__1, (Tstruct __216 noattr)) ::
              (__res__2, (Tstruct __220 noattr)) :: nil);
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _vec_with (Tfunction
                        ((tptr (Tstruct __220 noattr)) :: tint :: nil) tvoid
                        {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res__2 (Tstruct __220 noattr))
         (tptr (Tstruct __220 noattr))) :: (Econst_int (Int.repr 2) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __220 noattr))
      (Evar __res__2 (Tstruct __220 noattr))))
  (Ssequence
    (Sassign (Efield (Evar _s (Tstruct __216 noattr)) _tag tschar)
      (Econst_int (Int.repr 97) tint))
    (Ssequence
      (Sassign (Efield (Evar _s (Tstruct __216 noattr)) _at tdouble)
        (Econst_float (Float.of_bits (Int64.repr 4602678819172646912)) tdouble))
      (Ssequence
        (Sassign
          (Efield
            (Ederef
              (Ebinop Oadd
                (Efield (Evar _s (Tstruct __216 noattr)) _corners
                  (tarray (Tstruct __214 noattr) 4))
                (Econst_int (Int.repr 0) tint) (tptr (Tstruct __214 noattr)))
              (Tstruct __214 noattr)) _x tint)
          (Econst_int (Int.repr 1) tint))
        (Ssequence
          (Sassign
            (Efield
              (Ederef
                (Ebinop Oadd
                  (Efield (Evar _s (Tstruct __216 noattr)) _corners
                    (tarray (Tstruct __214 noattr) 4))
                  (Econst_int (Int.repr 0) tint)
                  (tptr (Tstruct __214 noattr))) (Tstruct __214 noattr)) _y
              tint) (Econst_int (Int.repr 2) tint))
          (Ssequence
            (Sassign
              (Efield
                (Ederef
                  (Ebinop Oadd
                    (Efield (Evar _s (Tstruct __216 noattr)) _corners
                      (tarray (Tstruct __214 noattr) 4))
                    (Econst_int (Int.repr 1) tint)
                    (tptr (Tstruct __214 noattr))) (Tstruct __214 noattr)) _x
                tint) (Econst_int (Int.repr 0) tint))
            (Ssequence
              (Sassign
                (Efield
                  (Ederef
                    (Ebinop Oadd
                      (Efield (Evar _s (Tstruct __216 noattr)) _corners
                        (tarray (Tstruct __214 noattr) 4))
                      (Econst_int (Int.repr 1) tint)
                      (tptr (Tstruct __214 noattr))) (Tstruct __214 noattr))
                  _y tint) (Econst_int (Int.repr 0) tint))
              (Ssequence
                (Sassign
                  (Efield
                    (Ederef
                      (Ebinop Oadd
                        (Efield (Evar _s (Tstruct __216 noattr)) _corners
                          (tarray (Tstruct __214 noattr) 4))
                        (Econst_int (Int.repr 2) tint)
                        (tptr (Tstruct __214 noattr)))
                      (Tstruct __214 noattr)) _x tint)
                  (Econst_int (Int.repr 0) tint))
                (Ssequence
                  (Sassign
                    (Efield
                      (Ederef
                        (Ebinop Oadd
                          (Efield (Evar _s (Tstruct __216 noattr)) _corners
                            (tarray (Tstruct __214 noattr) 4))
                          (Econst_int (Int.repr 2) tint)
                          (tptr (Tstruct __214 noattr)))
                        (Tstruct __214 noattr)) _y tint)
                    (Econst_int (Int.repr 0) tint))
                  (Ssequence
                    (Sassign
                      (Efield
                        (Ederef
                          (Ebinop Oadd
                            (Efield (Evar _s (Tstruct __216 noattr)) _corners
                              (tarray (Tstruct __214 noattr) 4))
                            (Econst_int (Int.repr 3) tint)
                            (tptr (Tstruct __214 noattr)))
                          (Tstruct __214 noattr)) _x tint)
                      (Econst_int (Int.repr 0) tint))
                    (Ssequence
                      (Sassign
                        (Efield
                          (Ederef
                            (Ebinop Oadd
                              (Efield (Evar _s (Tstruct __216 noattr))
                                _corners (tarray (Tstruct __214 noattr) 4))
                              (Econst_int (Int.repr 3) tint)
                              (tptr (Tstruct __214 noattr)))
                            (Tstruct __214 noattr)) _y tint)
                        (Econst_int (Int.repr 0) tint))
                      (Ssequence
                        (Sassign
                          (Ederef
                            (Ebinop Oadd
                              (Efield (Evar _s (Tstruct __216 noattr)) _name
                                (tarray tschar 5))
                              (Econst_int (Int.repr 0) tint) (tptr tschar))
                            tschar) (Econst_int (Int.repr 97) tint))
                        (Ssequence
                          (Sassign
                            (Ederef
                              (Ebinop Oadd
                                (Efield (Evar _s (Tstruct __216 noattr))
                                  _name (tarray tschar 5))
                                (Econst_int (Int.repr 1) tint) (tptr tschar))
                              tschar) (Econst_int (Int.repr 98) tint))
                          (Ssequence
                            (Sassign
                              (Ederef
                                (Ebinop Oadd
                                  (Efield (Evar _s (Tstruct __216 noattr))
                                    _name (tarray tschar 5))
                                  (Econst_int (Int.repr 2) tint)
                                  (tptr tschar)) tschar)
                              (Econst_int (Int.repr 99) tint))
                            (Ssequence
                              (Sassign
                                (Ederef
                                  (Ebinop Oadd
                                    (Efield (Evar _s (Tstruct __216 noattr))
                                      _name (tarray tschar 5))
                                    (Econst_int (Int.repr 3) tint)
                                    (tptr tschar)) tschar)
                                (Econst_int (Int.repr 0) tint))
                              (Ssequence
                                (Sassign
                                  (Ederef
                                    (Ebinop Oadd
                                      (Efield
                                        (Evar _s (Tstruct __216 noattr))
                                        _name (tarray tschar 5))
                                      (Econst_int (Int.repr 4) tint)
                                      (tptr tschar)) tschar)
                                  (Econst_int (Int.repr 0) tint))
                                (Ssequence
                                  (Sassign
                                    (Efield (Evar _s (Tstruct __216 noattr))
                                      _id tlong)
                                    (Econst_int (Int.repr 7) tint))
                                  (Ssequence
                                    (Sassign
                                      (Efield
                                        (Evar _p (Tstruct __214 noattr)) _x
                                        tint) (Econst_int (Int.repr 3) tint))
                                    (Ssequence
                                      (Sassign
                                        (Efield
                                          (Evar _p (Tstruct __214 noattr)) _y
                                          tint)
                                        (Econst_int (Int.repr 4) tint))
                                      (Ssequence
                                        (Sifthenelse (Ebinop Ogt
                                                       (Efield
                                                         (Evar _v (Tstruct __220 noattr))
                                                         _cap tint)
                                                       (Econst_int (Int.repr 0) tint)
                                                       tint)
                                          (Ssequence
                                            (Sassign
                                              (Ederef
                                                (Ebinop Oadd
                                                  (Efield
                                                    (Evar _v (Tstruct __220 noattr))
                                                    _items
                                                    (tptr (Tstruct __216 noattr)))
                                                  (Econst_int (Int.repr 0) tint)
                                                  (tptr (Tstruct __216 noattr)))
                                                (Tstruct __216 noattr))
                                              (Evar _s (Tstruct __216 noattr)))
                                            (Ssequence
                                              (Sassign
                                                (Efield
                                                  (Evar _v (Tstruct __220 noattr))
                                                  _len tint)
                                                (Ebinop Oadd
                                                  (Efield
                                                    (Evar _v (Tstruct __220 noattr))
                                                    _len tint)
                                                  (Econst_int (Int.repr 1) tint)
                                                  tint))
                                              (Sassign
                                                (Efield
                                                  (Evar _s (Tstruct __216 noattr))
                                                  _id tlong)
                                                (Efield
                                                  (Ederef
                                                    (Ebinop Oadd
                                                      (Efield
                                                        (Evar _v (Tstruct __220 noattr))
                                                        _items
                                                        (tptr (Tstruct __216 noattr)))
                                                      (Econst_int (Int.repr 0) tint)
                                                      (tptr (Tstruct __216 noattr)))
                                                    (Tstruct __216 noattr))
                                                  _id tlong))))
                                          Sskip)
                                        (Ssequence
                                          (Ssequence
                                            (Scall None
                                              (Evar _shape_moved (Tfunction
                                                                   ((tptr (Tstruct __216 noattr)) ::
                                                                    (Tstruct __216 noattr) ::
                                                                    (Tstruct __214 noattr) ::
                                                                    nil)
                                                                   tvoid
                                                                   {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
                                              ((Eaddrof
                                                 (Evar __res__1 (Tstruct __216 noattr))
                                                 (tptr (Tstruct __216 noattr))) ::
                                               (Evar _s (Tstruct __216 noattr)) ::
                                               (Evar _p (Tstruct __214 noattr)) ::
                                               nil))
                                            (Sassign
                                              (Evar _s (Tstruct __216 noattr))
                                              (Evar __res__1 (Tstruct __216 noattr))))
                                          (Ssequence
                                            (Scall None
                                              (Evar _vec_push (Tfunction
                                                                ((tptr (Tstruct __220 noattr)) ::
                                                                 (Tstruct __216 noattr) ::
                                                                 nil) tint
                                                                cc_default))
                                              ((Eaddrof
                                                 (Evar _v (Tstruct __220 noattr))
                                                 (tptr (Tstruct __220 noattr))) ::
                                               (Evar _s (Tstruct __216 noattr)) ::
                                               nil))
                                            (Ssequence
                                              (Ssequence
                                                (Scall None
                                                  (Evar _vec_pop (Tfunction
                                                                   ((tptr (Tstruct __218 noattr)) ::
                                                                    (tptr (Tstruct __220 noattr)) ::
                                                                    nil)
                                                                   tvoid
                                                                   {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
                                                  ((Eaddrof
                                                     (Evar __res (Tstruct __218 noattr))
                                                     (tptr (Tstruct __218 noattr))) ::
                                                   (Eaddrof
                                                     (Evar _v (Tstruct __220 noattr))
                                                     (tptr (Tstruct __220 noattr))) ::
                                                   nil))
                                                (Sassign
                                                  (Evar _m (Tstruct __218 noattr))
                                                  (Evar __res (Tstruct __218 noattr))))
                                              (Ssequence
                                                (Scall None
                                                  (Evar _vec_free (Tfunction
                                                                    ((tptr (Tstruct __220 noattr)) ::
                                                                    nil)
                                                                    tvoid
                                                                    cc_default))
                                                  ((Eaddrof
                                                     (Evar _v (Tstruct __220 noattr))
                                                     (tptr (Tstruct __220 noattr))) ::
                                                   nil))
                                                (Ssequence
                                                  (Sifthenelse (Efield
                                                                 (Evar _m (Tstruct __218 noattr))
                                                                 _some tbool)
                                                    (Sset _t'1
                                                      (Ecast
                                                        (Ecast
                                                          (Efield
                                                            (Efield
                                                              (Evar _m (Tstruct __218 noattr))
                                                              _value
                                                              (Tstruct __216 noattr))
                                                            _id tlong) tint)
                                                        tint))
                                                    (Sset _t'1
                                                      (Ecast
                                                        (Econst_int (Int.repr 0) tint)
                                                        tint)))
                                                  (Sreturn (Some (Etempvar _t'1 tint))))))))))))))))))))))))))))
|}.

Definition f_ok_copy := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __220 noattr)) :: (_s, (Tstruct __216 noattr)) ::
              (_p, (Tstruct __214 noattr)) ::
              (__res, (Tstruct __220 noattr)) :: nil);
  fn_temps := ((_first, (tptr (Tstruct __216 noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _vec_with (Tfunction
                        ((tptr (Tstruct __220 noattr)) :: tint :: nil) tvoid
                        {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __220 noattr))
         (tptr (Tstruct __220 noattr))) :: (Econst_int (Int.repr 2) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __220 noattr))
      (Evar __res (Tstruct __220 noattr))))
  (Ssequence
    (Sassign (Efield (Evar _p (Tstruct __214 noattr)) _x tint)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sassign (Efield (Evar _p (Tstruct __214 noattr)) _y tint)
        (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Sifthenelse (Ebinop Ogt
                       (Efield (Evar _v (Tstruct __220 noattr)) _cap tint)
                       (Econst_int (Int.repr 1) tint) tint)
          (Ssequence
            (Sassign
              (Efield
                (Ederef
                  (Ebinop Oadd
                    (Efield (Evar _v (Tstruct __220 noattr)) _items
                      (tptr (Tstruct __216 noattr)))
                    (Econst_int (Int.repr 0) tint)
                    (tptr (Tstruct __216 noattr))) (Tstruct __216 noattr))
                _id tlong) (Econst_int (Int.repr 1) tint))
            (Ssequence
              (Sassign (Evar _s (Tstruct __216 noattr))
                (Ederef
                  (Ebinop Oadd
                    (Efield (Evar _v (Tstruct __220 noattr)) _items
                      (tptr (Tstruct __216 noattr)))
                    (Econst_int (Int.repr 0) tint)
                    (tptr (Tstruct __216 noattr))) (Tstruct __216 noattr)))
              (Ssequence
                (Sassign
                  (Ederef
                    (Ebinop Oadd
                      (Efield (Evar _v (Tstruct __220 noattr)) _items
                        (tptr (Tstruct __216 noattr)))
                      (Econst_int (Int.repr 1) tint)
                      (tptr (Tstruct __216 noattr))) (Tstruct __216 noattr))
                  (Ederef
                    (Ebinop Oadd
                      (Efield (Evar _v (Tstruct __220 noattr)) _items
                        (tptr (Tstruct __216 noattr)))
                      (Econst_int (Int.repr 0) tint)
                      (tptr (Tstruct __216 noattr))) (Tstruct __216 noattr)))
                (Ssequence
                  (Sset _first
                    (Efield (Evar _v (Tstruct __220 noattr)) _items
                      (tptr (Tstruct __216 noattr))))
                  (Ssequence
                    (Sassign (Evar _p (Tstruct __214 noattr))
                      (Ederef
                        (Ebinop Oadd
                          (Efield
                            (Ederef
                              (Etempvar _first (tptr (Tstruct __216 noattr)))
                              (Tstruct __216 noattr)) _corners
                            (tarray (Tstruct __214 noattr) 4))
                          (Econst_int (Int.repr 2) tint)
                          (tptr (Tstruct __214 noattr)))
                        (Tstruct __214 noattr)))
                    (Sassign
                      (Ederef
                        (Ebinop Oadd
                          (Efield (Evar _s (Tstruct __216 noattr)) _corners
                            (tarray (Tstruct __214 noattr) 4))
                          (Econst_int (Int.repr 1) tint)
                          (tptr (Tstruct __214 noattr)))
                        (Tstruct __214 noattr))
                      (Ederef
                        (Ebinop Oadd
                          (Efield
                            (Ederef
                              (Ebinop Oadd
                                (Efield (Evar _v (Tstruct __220 noattr))
                                  _items (tptr (Tstruct __216 noattr)))
                                (Econst_int (Int.repr 1) tint)
                                (tptr (Tstruct __216 noattr)))
                              (Tstruct __216 noattr)) _corners
                            (tarray (Tstruct __214 noattr) 4))
                          (Econst_int (Int.repr 0) tint)
                          (tptr (Tstruct __214 noattr)))
                        (Tstruct __214 noattr))))))))
          Sskip)
        (Ssequence
          (Scall None
            (Evar _vec_free (Tfunction ((tptr (Tstruct __220 noattr)) :: nil)
                              tvoid cc_default))
            ((Eaddrof (Evar _v (Tstruct __220 noattr))
               (tptr (Tstruct __220 noattr))) :: nil))
          (Sreturn (Some (Efield (Evar _p (Tstruct __214 noattr)) _x tint))))))))
|}.

Definition f_ok_outlives := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_r, (Tstruct __216 noattr)) :: nil);
  fn_temps := ((_s, (tptr (Tstruct __216 noattr))) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Esizeof (Tstruct __216 noattr) tulong) :: nil))
    (Sset _s (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _s (tptr (Tstruct __216 noattr)))
                   tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _s (tptr (Tstruct __216 noattr)))
            (Tstruct __216 noattr)) _id tlong)
        (Econst_int (Int.repr 1) tint))
      (Ssequence
        (Sassign (Evar _r (Tstruct __216 noattr))
          (Ederef (Etempvar _s (tptr (Tstruct __216 noattr)))
            (Tstruct __216 noattr)))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _s (tptr (Tstruct __216 noattr))) :: nil))
          (Sreturn (Some (Ecast
                           (Efield (Evar _r (Tstruct __216 noattr)) _id
                             tlong) tint))))))))
|}.

Definition f_sum := {|
  fn_return := tlong;
  fn_callconv := cc_default;
  fn_params := ((_s, (Tstruct __216 noattr)) ::
                (_p, (Tstruct __214 noattr)) :: nil);
  fn_vars := ((_s, (Tstruct __216 noattr)) :: (_p, (Tstruct __214 noattr)) ::
              nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Evar _s (Tstruct __216 noattr))
    (Etempvar _s (Tstruct __216 noattr)))
  (Ssequence
    (Sassign (Evar _p (Tstruct __214 noattr))
      (Etempvar _p (Tstruct __214 noattr)))
    (Ssequence
      (Sassign (Efield (Evar _s (Tstruct __216 noattr)) _id tlong)
        (Ebinop Oadd (Efield (Evar _s (Tstruct __216 noattr)) _id tlong)
          (Efield (Evar _p (Tstruct __214 noattr)) _x tint) tlong))
      (Sreturn (Some (Ebinop Oadd
                       (Efield (Evar _s (Tstruct __216 noattr)) _id tlong)
                       (Efield (Evar _p (Tstruct __214 noattr)) _y tint)
                       tlong))))))
|}.

Definition f_ok_arguments := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __220 noattr)) ::
              (__res, (Tstruct __220 noattr)) :: nil);
  fn_temps := ((_n, tlong) :: (_t'1, tlong) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _vec_with (Tfunction
                        ((tptr (Tstruct __220 noattr)) :: tint :: nil) tvoid
                        {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __220 noattr))
         (tptr (Tstruct __220 noattr))) :: (Econst_int (Int.repr 2) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __220 noattr))
      (Evar __res (Tstruct __220 noattr))))
  (Ssequence
    (Sset _n (Ecast (Econst_int (Int.repr 0) tint) tlong))
    (Ssequence
      (Sifthenelse (Ebinop Ogt
                     (Efield (Evar _v (Tstruct __220 noattr)) _cap tint)
                     (Econst_int (Int.repr 1) tint) tint)
        (Ssequence
          (Sassign
            (Efield
              (Ederef
                (Ebinop Oadd
                  (Efield (Evar _v (Tstruct __220 noattr)) _items
                    (tptr (Tstruct __216 noattr)))
                  (Econst_int (Int.repr 0) tint)
                  (tptr (Tstruct __216 noattr))) (Tstruct __216 noattr)) _id
              tlong) (Econst_int (Int.repr 1) tint))
          (Ssequence
            (Sassign (Efield (Evar _v (Tstruct __220 noattr)) _len tint)
              (Econst_int (Int.repr 1) tint))
            (Ssequence
              (Ssequence
                (Scall (Some _t'1)
                  (Evar _sum (Tfunction
                               ((Tstruct __216 noattr) ::
                                (Tstruct __214 noattr) :: nil) tlong
                               cc_default))
                  ((Ederef
                     (Ebinop Oadd
                       (Efield (Evar _v (Tstruct __220 noattr)) _items
                         (tptr (Tstruct __216 noattr)))
                       (Econst_int (Int.repr 0) tint)
                       (tptr (Tstruct __216 noattr))) (Tstruct __216 noattr)) ::
                   (Ederef
                     (Ebinop Oadd
                       (Efield
                         (Ederef
                           (Ebinop Oadd
                             (Efield (Evar _v (Tstruct __220 noattr)) _items
                               (tptr (Tstruct __216 noattr)))
                             (Econst_int (Int.repr 0) tint)
                             (tptr (Tstruct __216 noattr)))
                           (Tstruct __216 noattr)) _corners
                         (tarray (Tstruct __214 noattr) 4))
                       (Econst_int (Int.repr 1) tint)
                       (tptr (Tstruct __214 noattr))) (Tstruct __214 noattr)) ::
                   nil))
                (Sset _n (Etempvar _t'1 tlong)))
              (Scall None
                (Evar _vec_push (Tfunction
                                  ((tptr (Tstruct __220 noattr)) ::
                                   (Tstruct __216 noattr) :: nil) tint
                                  cc_default))
                ((Eaddrof (Evar _v (Tstruct __220 noattr))
                   (tptr (Tstruct __220 noattr))) ::
                 (Ederef
                   (Ebinop Oadd
                     (Efield (Evar _v (Tstruct __220 noattr)) _items
                       (tptr (Tstruct __216 noattr)))
                     (Econst_int (Int.repr 0) tint)
                     (tptr (Tstruct __216 noattr))) (Tstruct __216 noattr)) ::
                 nil)))))
        Sskip)
      (Ssequence
        (Scall None
          (Evar _vec_free (Tfunction ((tptr (Tstruct __220 noattr)) :: nil)
                            tvoid cc_default))
          ((Eaddrof (Evar _v (Tstruct __220 noattr))
             (tptr (Tstruct __220 noattr))) :: nil))
        (Sreturn (Some (Ecast (Etempvar _n tlong) tint)))))))
|}.

Definition f_bad_copy := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_r, (Tstruct __216 noattr)) :: nil);
  fn_temps := ((_s, (tptr (Tstruct __216 noattr))) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Esizeof (Tstruct __216 noattr) tulong) :: nil))
    (Sset _s (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _s (tptr (Tstruct __216 noattr)))
                   tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _s (tptr (Tstruct __216 noattr)))
            (Tstruct __216 noattr)) _id tlong)
        (Econst_int (Int.repr 1) tint))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _s (tptr (Tstruct __216 noattr))) :: nil))
        (Ssequence
          (Sassign (Evar _r (Tstruct __216 noattr))
            (Ederef (Etempvar _s (tptr (Tstruct __216 noattr)))
              (Tstruct __216 noattr)))
          (Sreturn (Some (Ecast
                           (Efield (Evar _r (Tstruct __216 noattr)) _id
                             tlong) tint))))))))
|}.

Definition f_bad_copy_field := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __220 noattr)) :: (_p, (Tstruct __214 noattr)) ::
              (__res, (Tstruct __220 noattr)) :: nil);
  fn_temps := ((_first, (tptr (Tstruct __216 noattr))) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _vec_with (Tfunction
                        ((tptr (Tstruct __220 noattr)) :: tint :: nil) tvoid
                        {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __220 noattr))
         (tptr (Tstruct __220 noattr))) :: (Econst_int (Int.repr 2) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __220 noattr))
      (Evar __res (Tstruct __220 noattr))))
  (Ssequence
    (Sifthenelse (Ebinop Oeq
                   (Efield (Evar _v (Tstruct __220 noattr)) _cap tint)
                   (Econst_int (Int.repr 0) tint) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sset _first
        (Efield (Evar _v (Tstruct __220 noattr)) _items
          (tptr (Tstruct __216 noattr))))
      (Ssequence
        (Scall None
          (Evar _vec_free (Tfunction ((tptr (Tstruct __220 noattr)) :: nil)
                            tvoid cc_default))
          ((Eaddrof (Evar _v (Tstruct __220 noattr))
             (tptr (Tstruct __220 noattr))) :: nil))
        (Ssequence
          (Sassign (Evar _p (Tstruct __214 noattr))
            (Ederef
              (Ebinop Oadd
                (Efield
                  (Ederef (Etempvar _first (tptr (Tstruct __216 noattr)))
                    (Tstruct __216 noattr)) _corners
                  (tarray (Tstruct __214 noattr) 4))
                (Econst_int (Int.repr 2) tint) (tptr (Tstruct __214 noattr)))
              (Tstruct __214 noattr)))
          (Sreturn (Some (Efield (Evar _p (Tstruct __214 noattr)) _x tint))))))))
|}.

Definition f_bad_copy_into := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_r, (Tstruct __216 noattr)) :: nil);
  fn_temps := ((_s, (tptr (Tstruct __216 noattr))) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Esizeof (Tstruct __216 noattr) tulong) :: nil))
    (Sset _s (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _s (tptr (Tstruct __216 noattr)))
                   tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sassign (Efield (Evar _r (Tstruct __216 noattr)) _id tlong)
        (Econst_int (Int.repr 1) tint))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _s (tptr (Tstruct __216 noattr))) :: nil))
        (Ssequence
          (Sassign
            (Ederef (Etempvar _s (tptr (Tstruct __216 noattr)))
              (Tstruct __216 noattr)) (Evar _r (Tstruct __216 noattr)))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_bad_argument := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_p, (Tstruct __214 noattr)) :: nil);
  fn_temps := ((_s, (tptr (Tstruct __216 noattr))) :: (_t'2, tlong) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Esizeof (Tstruct __216 noattr) tulong) :: nil))
    (Sset _s (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sassign (Efield (Evar _p (Tstruct __214 noattr)) _x tint)
      (Econst_int (Int.repr 3) tint))
    (Ssequence
      (Sassign (Efield (Evar _p (Tstruct __214 noattr)) _y tint)
        (Econst_int (Int.repr 4) tint))
      (Ssequence
        (Sifthenelse (Eunop Onotbool
                       (Etempvar _s (tptr (Tstruct __216 noattr))) tint)
          (Sreturn (Some (Econst_int (Int.repr 1) tint)))
          Sskip)
        (Ssequence
          (Sassign
            (Efield
              (Ederef (Etempvar _s (tptr (Tstruct __216 noattr)))
                (Tstruct __216 noattr)) _id tlong)
            (Econst_int (Int.repr 1) tint))
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _s (tptr (Tstruct __216 noattr))) :: nil))
            (Ssequence
              (Scall (Some _t'2)
                (Evar _sum (Tfunction
                             ((Tstruct __216 noattr) ::
                              (Tstruct __214 noattr) :: nil) tlong
                             cc_default))
                ((Ederef (Etempvar _s (tptr (Tstruct __216 noattr)))
                   (Tstruct __216 noattr)) ::
                 (Evar _p (Tstruct __214 noattr)) :: nil))
              (Sreturn (Some (Ecast (Etempvar _t'2 tlong) tint))))))))))
|}.

Definition f_strict_copy_pointer := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_m, (Tstruct __222 noattr)) :: nil);
  fn_temps := ((_l, (tptr (Tstruct __222 noattr))) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Esizeof (Tstruct __222 noattr) tulong) :: nil))
    (Sset _l (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _l (tptr (Tstruct __222 noattr)))
                   tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _l (tptr (Tstruct __222 noattr)))
            (Tstruct __222 noattr)) _owner (tptr tint))
        (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
      (Ssequence
        (Sassign (Evar _m (Tstruct __222 noattr))
          (Ederef (Etempvar _l (tptr (Tstruct __222 noattr)))
            (Tstruct __222 noattr)))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _l (tptr (Tstruct __222 noattr))) :: nil))
          (Sreturn (Some (Ebinop Oeq
                           (Efield (Evar _m (Tstruct __222 noattr)) _owner
                             (tptr tint))
                           (Ecast (Econst_int (Int.repr 0) tint)
                             (tptr tvoid)) tint))))))))
|}.

Definition f_strict_copy_union := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_u, (Tstruct __226 noattr)) :: nil);
  fn_temps := ((_t, (tptr (Tstruct __226 noattr))) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Esizeof (Tstruct __226 noattr) tulong) :: nil))
    (Sset _t (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr (Tstruct __226 noattr)))
                   tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _t (tptr (Tstruct __226 noattr)))
            (Tstruct __226 noattr)) _tag tschar)
        (Econst_int (Int.repr 1) tint))
      (Ssequence
        (Sassign (Evar _u (Tstruct __226 noattr))
          (Ederef (Etempvar _t (tptr (Tstruct __226 noattr)))
            (Tstruct __226 noattr)))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _t (tptr (Tstruct __226 noattr))) :: nil))
          (Sreturn (Some (Efield (Evar _u (Tstruct __226 noattr)) _tag
                           tschar))))))))
|}.

Definition f_bad_released := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_r, (Tstruct __216 noattr)) :: (_p, (Tstruct __214 noattr)) ::
              (__res, (Tstruct __216 noattr)) :: nil);
  fn_temps := ((_s, (tptr (Tstruct __216 noattr))) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Esizeof (Tstruct __216 noattr) tulong) :: nil))
    (Sset _s (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sassign (Efield (Evar _p (Tstruct __214 noattr)) _x tint)
      (Econst_int (Int.repr 3) tint))
    (Ssequence
      (Sassign (Efield (Evar _p (Tstruct __214 noattr)) _y tint)
        (Econst_int (Int.repr 4) tint))
      (Ssequence
        (Sifthenelse (Eunop Onotbool
                       (Etempvar _s (tptr (Tstruct __216 noattr))) tint)
          (Sreturn (Some (Econst_int (Int.repr 1) tint)))
          Sskip)
        (Ssequence
          (Sassign
            (Efield
              (Ederef (Etempvar _s (tptr (Tstruct __216 noattr)))
                (Tstruct __216 noattr)) _id tlong)
            (Econst_int (Int.repr 1) tint))
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _s (tptr (Tstruct __216 noattr))) :: nil))
            (Ssequence
              (Ssequence
                (Scall None
                  (Evar _shape_moved (Tfunction
                                       ((tptr (Tstruct __216 noattr)) ::
                                        (Tstruct __216 noattr) ::
                                        (Tstruct __214 noattr) :: nil) tvoid
                                       {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
                  ((Eaddrof (Evar __res (Tstruct __216 noattr))
                     (tptr (Tstruct __216 noattr))) ::
                   (Ederef (Etempvar _s (tptr (Tstruct __216 noattr)))
                     (Tstruct __216 noattr)) ::
                   (Evar _p (Tstruct __214 noattr)) :: nil))
                (Sassign (Evar _r (Tstruct __216 noattr))
                  (Evar __res (Tstruct __216 noattr))))
              (Sreturn (Some (Efield (Evar _r (Tstruct __216 noattr)) _tag
                               tschar))))))))))
|}.

Definition f_ignores := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (Tstruct __220 noattr)) :: nil);
  fn_vars := ((_v, (Tstruct __220 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Sassign (Evar _v (Tstruct __220 noattr))
  (Etempvar _v (Tstruct __220 noattr)))
|}.

Definition f_bad_untracked := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_v, (Tstruct __220 noattr)) ::
              (__res, (Tstruct __220 noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Ssequence
    (Scall None
      (Evar _vec_with (Tfunction
                        ((tptr (Tstruct __220 noattr)) :: tint :: nil) tvoid
                        {|cc_vararg:=None; cc_unproto:=false; cc_structret:=true|}))
      ((Eaddrof (Evar __res (Tstruct __220 noattr))
         (tptr (Tstruct __220 noattr))) :: (Econst_int (Int.repr 2) tint) ::
       nil))
    (Sassign (Evar _v (Tstruct __220 noattr))
      (Evar __res (Tstruct __220 noattr))))
  (Ssequence
    (Scall None
      (Evar _ignores (Tfunction ((Tstruct __220 noattr) :: nil) tvoid
                       cc_default))
      ((Evar _v (Tstruct __220 noattr)) :: nil))
    (Ssequence
      (Scall None
        (Evar _vec_free (Tfunction ((tptr (Tstruct __220 noattr)) :: nil)
                          tvoid cc_default))
        ((Eaddrof (Evar _v (Tstruct __220 noattr))
           (tptr (Tstruct __220 noattr))) :: nil))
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
   (Member_plain _x tint :: Member_plain _y tint :: nil)
   noattr ::
 Composite __216 Struct
   (Member_plain _tag tschar :: Member_plain _at tdouble ::
    Member_plain _corners (tarray (Tstruct __214 noattr) 4) ::
    Member_plain _name (tarray tschar 5) :: Member_plain _id tlong :: nil)
   noattr ::
 Composite __218 Struct
   (Member_plain _some tbool :: Member_plain _value (Tstruct __216 noattr) ::
    nil)
   noattr ::
 Composite __220 Struct
   (Member_plain _items (tptr (Tstruct __216 noattr)) ::
    Member_plain _len tint :: Member_plain _cap tint :: nil)
   noattr ::
 Composite __222 Struct
   (Member_plain _at (Tstruct __214 noattr) ::
    Member_plain _owner (tptr tint) :: nil)
   noattr ::
 Composite __224 Union
   (Member_plain _pointer (tptr tint) :: Member_plain _number tlong :: nil)
   noattr ::
 Composite __226 Struct
   (Member_plain _tag tschar :: Member_plain _value (Tunion __224 noattr) ::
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
 (_vec_with, Gfun(Internal f_vec_with)) ::
 (_vec_push, Gfun(Internal f_vec_push)) ::
 (_vec_pop, Gfun(Internal f_vec_pop)) ::
 (_shape_moved, Gfun(Internal f_shape_moved)) ::
 (_vec_free, Gfun(Internal f_vec_free)) :: (_kept, Gvar v_kept) ::
 (_bad_keep, Gfun(Internal f_bad_keep)) ::
 (_bad_put, Gfun(Internal f_bad_put)) ::
 (_bad_put_union, Gfun(Internal f_bad_put_union)) ::
 (_bad_put_cast, Gfun(Internal f_bad_put_cast)) ::
 (_bad_hide_array, Gfun(Internal f_bad_hide_array)) ::
 (_ok_main, Gfun(Internal f_ok_main)) ::
 (_ok_copy, Gfun(Internal f_ok_copy)) ::
 (_ok_outlives, Gfun(Internal f_ok_outlives)) ::
 (_sum, Gfun(Internal f_sum)) ::
 (_ok_arguments, Gfun(Internal f_ok_arguments)) ::
 (_bad_copy, Gfun(Internal f_bad_copy)) ::
 (_bad_copy_field, Gfun(Internal f_bad_copy_field)) ::
 (_bad_copy_into, Gfun(Internal f_bad_copy_into)) ::
 (_bad_argument, Gfun(Internal f_bad_argument)) ::
 (_strict_copy_pointer, Gfun(Internal f_strict_copy_pointer)) ::
 (_strict_copy_union, Gfun(Internal f_strict_copy_union)) ::
 (_bad_released, Gfun(Internal f_bad_released)) ::
 (_ignores, Gfun(Internal f_ignores)) ::
 (_bad_untracked, Gfun(Internal f_bad_untracked)) ::
 (_main, Gfun(Internal f_main)) :: nil).

Definition public_idents : list ident :=
(_main :: _bad_untracked :: _ignores :: _bad_released ::
 _strict_copy_union :: _strict_copy_pointer :: _bad_argument ::
 _bad_copy_into :: _bad_copy_field :: _bad_copy :: _ok_arguments ::
 _ok_outlives :: _ok_copy :: _ok_main :: _bad_hide_array :: _bad_put_cast ::
 _bad_put_union :: _bad_put :: _bad_keep :: _kept :: _vec_free ::
 _shape_moved :: _vec_pop :: _vec_push :: _vec_with :: _free :: _malloc ::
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


