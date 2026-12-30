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
  Definition source_file := "number_parts.c".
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
Definition _at : ident := $"at".
Definition _b : ident := $"b".
Definition _body : ident := $"body".
Definition _buf : ident := $"buf".
Definition _count_up : ident := $"count_up".
Definition _d : ident := $"d".
Definition _data : ident := $"data".
Definition _doc : ident := $"doc".
Definition _doc_clear : ident := $"doc_clear".
Definition _doc_fill : ident := $"doc_fill".
Definition _doc_init : ident := $"doc_init".
Definition _doc_next : ident := $"doc_next".
Definition _doc_page : ident := $"doc_page".
Definition _doc_sum : ident := $"doc_sum".
Definition _end : ident := $"end".
Definition _free : ident := $"free".
Definition _i : ident := $"i".
Definition _id : ident := $"id".
Definition _late_marks : ident := $"late_marks".
Definition _late_sum : ident := $"late_sum".
Definition _leak_again : ident := $"leak_again".
Definition _leak_doc : ident := $"leak_doc".
Definition _len : ident := $"len".
Definition _m : ident := $"m".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _marks : ident := $"marks".
Definition _marks_loop : ident := $"marks_loop".
Definition _n : ident := $"n".
Definition _ok_direct : ident := $"ok_direct".
Definition _ok_doc : ident := $"ok_doc".
Definition _ok_shelf : ident := $"ok_shelf".
Definition _p : ident := $"p".
Definition _pages : ident := $"pages".
Definition _peek_text : ident := $"peek_text".
Definition _point : ident := $"point".
Definition _point_init : ident := $"point_init".
Definition _point_next : ident := $"point_next".
Definition _point_peek : ident := $"point_peek".
Definition _point_sum : ident := $"point_sum".
Definition _point_wide : ident := $"point_wide".
Definition _s : ident := $"s".
Definition _shelf : ident := $"shelf".
Definition _shelf_clear : ident := $"shelf_clear".
Definition _shelf_fill : ident := $"shelf_fill".
Definition _shelf_init : ident := $"shelf_init".
Definition _wrong_clear : ident := $"wrong_clear".
Definition _wrong_direct : ident := $"wrong_direct".
Definition _wrong_fill : ident := $"wrong_fill".
Definition _wrong_lost : ident := $"wrong_lost".
Definition _wrong_peek : ident := $"wrong_peek".
Definition _x : ident := $"x".
Definition _y : ident := $"y".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.

Definition f_point_init := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr (Tstruct _point noattr))) :: (_x, tint) ::
                (_y, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign
    (Efield
      (Ederef (Etempvar _p (tptr (Tstruct _point noattr)))
        (Tstruct _point noattr)) _x tint) (Etempvar _x tint))
  (Sassign
    (Efield
      (Ederef (Etempvar _p (tptr (Tstruct _point noattr)))
        (Tstruct _point noattr)) _y tint) (Etempvar _y tint)))
|}.

Definition f_point_sum := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr (Tstruct _point noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sreturn (Some (Ebinop Oadd
                 (Efield
                   (Ederef (Etempvar _p (tptr (Tstruct _point noattr)))
                     (Tstruct _point noattr)) _x tint)
                 (Efield
                   (Ederef (Etempvar _p (tptr (Tstruct _point noattr)))
                     (Tstruct _point noattr)) _y tint) tint)))
|}.

Definition f_count_up := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, (tptr tint)) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sassign (Ederef (Etempvar _n (tptr tint)) tint)
  (Ebinop Oadd (Ederef (Etempvar _n (tptr tint)) tint)
    (Econst_int (Int.repr 1) tint) tint))
|}.

Definition f_marks_loop := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_m, (tptr tint)) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_i, tint) :: nil);
  fn_body :=
(Ssequence
  (Sset _i (Econst_int (Int.repr 0) tint))
  (Sloop
    (Ssequence
      (Sifthenelse (Ebinop Olt (Etempvar _i tint) (Etempvar _n tint) tint)
        Sskip
        Sbreak)
      (Sassign
        (Ederef
          (Ebinop Oadd (Etempvar _m (tptr tint)) (Etempvar _i tint)
            (tptr tint)) tint) (Econst_int (Int.repr 0) tint)))
    (Sset _i
      (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint) tint))))
|}.

Definition f_point_next := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr (Tstruct _point noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Scall None
  (Evar _count_up (Tfunction ((tptr tint) :: nil) tvoid cc_default))
  ((Eaddrof
     (Efield
       (Ederef (Etempvar _p (tptr (Tstruct _point noattr)))
         (Tstruct _point noattr)) _x tint) (tptr tint)) :: nil))
|}.

Definition f_doc_init := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_d, (tptr (Tstruct _doc noattr))) :: (_x, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _point_init (Tfunction
                        ((tptr (Tstruct _point noattr)) :: tint :: tint ::
                         nil) tvoid cc_default))
    ((Eaddrof
       (Efield
         (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
           (Tstruct _doc noattr)) _at (Tstruct _point noattr))
       (tptr (Tstruct _point noattr))) :: (Etempvar _x tint) ::
     (Ebinop Oadd (Etempvar _x tint) (Econst_int (Int.repr 1) tint) tint) ::
     nil))
  (Ssequence
    (Sassign
      (Efield
        (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
          (Tstruct _doc noattr)) _pages tint) (Econst_int (Int.repr 1) tint))
    (Ssequence
      (Sassign
        (Efield
          (Efield
            (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
              (Tstruct _doc noattr)) _body (Tstruct _buf noattr)) _len tint)
        (Econst_int (Int.repr 0) tint))
      (Sassign
        (Efield
          (Efield
            (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
              (Tstruct _doc noattr)) _body (Tstruct _buf noattr)) _data
          (tptr tschar)) (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_doc_clear := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_d, (tptr (Tstruct _doc noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Efield
       (Efield
         (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
           (Tstruct _doc noattr)) _body (Tstruct _buf noattr)) _data
       (tptr tschar)) :: nil))
  (Ssequence
    (Sassign
      (Efield
        (Efield
          (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
            (Tstruct _doc noattr)) _body (Tstruct _buf noattr)) _data
        (tptr tschar)) (Econst_int (Int.repr 0) tint))
    (Scall None
      (Evar _point_init (Tfunction
                          ((tptr (Tstruct _point noattr)) :: tint :: tint ::
                           nil) tvoid cc_default))
      ((Eaddrof
         (Efield
           (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
             (Tstruct _doc noattr)) _at (Tstruct _point noattr))
         (tptr (Tstruct _point noattr))) :: (Econst_int (Int.repr 0) tint) ::
       (Econst_int (Int.repr 0) tint) :: nil))))
|}.

Definition f_doc_fill := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_d, (tptr (Tstruct _doc noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _point_init (Tfunction
                        ((tptr (Tstruct _point noattr)) :: tint :: tint ::
                         nil) tvoid cc_default))
    ((Eaddrof
       (Efield
         (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
           (Tstruct _doc noattr)) _at (Tstruct _point noattr))
       (tptr (Tstruct _point noattr))) :: (Econst_int (Int.repr 0) tint) ::
     (Econst_int (Int.repr 0) tint) :: nil))
  (Ssequence
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield
         (Efield
           (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
             (Tstruct _doc noattr)) _body (Tstruct _buf noattr)) _data
         (tptr tschar)) :: nil))
    (Ssequence
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Etempvar _n tint) :: nil))
        (Sassign
          (Efield
            (Efield
              (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
                (Tstruct _doc noattr)) _body (Tstruct _buf noattr)) _data
            (tptr tschar)) (Etempvar _t'1 (tptr tvoid))))
      (Sassign
        (Efield
          (Efield
            (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
              (Tstruct _doc noattr)) _body (Tstruct _buf noattr)) _len tint)
        (Etempvar _n tint)))))
|}.

Definition f_doc_page := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_d, (tptr (Tstruct _doc noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _count_up (Tfunction ((tptr tint) :: nil) tvoid cc_default))
    ((Eaddrof
       (Efield
         (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
           (Tstruct _doc noattr)) _pages tint) (tptr tint)) :: nil))
  (Ssequence
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield
         (Efield
           (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
             (Tstruct _doc noattr)) _body (Tstruct _buf noattr)) _data
         (tptr tschar)) :: nil))
    (Ssequence
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Etempvar _n tint) :: nil))
        (Sassign
          (Efield
            (Efield
              (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
                (Tstruct _doc noattr)) _body (Tstruct _buf noattr)) _data
            (tptr tschar)) (Etempvar _t'1 (tptr tvoid))))
      (Scall None
        (Evar _count_up (Tfunction ((tptr tint) :: nil) tvoid cc_default))
        ((Eaddrof
           (Efield
             (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
               (Tstruct _doc noattr)) _pages tint) (tptr tint)) :: nil)))))
|}.

Definition f_doc_next := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_d, (tptr (Tstruct _doc noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _point_next (Tfunction ((tptr (Tstruct _point noattr)) :: nil)
                        tvoid cc_default))
    ((Eaddrof
       (Efield
         (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
           (Tstruct _doc noattr)) _at (Tstruct _point noattr))
       (tptr (Tstruct _point noattr))) :: nil))
  (Ssequence
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield
         (Efield
           (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
             (Tstruct _doc noattr)) _body (Tstruct _buf noattr)) _data
         (tptr tschar)) :: nil))
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Etempvar _n tint) :: nil))
      (Sassign
        (Efield
          (Efield
            (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
              (Tstruct _doc noattr)) _body (Tstruct _buf noattr)) _data
          (tptr tschar)) (Etempvar _t'1 (tptr tvoid))))))
|}.

Definition f_doc_sum := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_d, (tptr (Tstruct _doc noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall (Some _t'1)
    (Evar _point_sum (Tfunction ((tptr (Tstruct _point noattr)) :: nil) tint
                       cc_default))
    ((Eaddrof
       (Efield
         (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
           (Tstruct _doc noattr)) _at (Tstruct _point noattr))
       (tptr (Tstruct _point noattr))) :: nil))
  (Sreturn (Some (Etempvar _t'1 tint))))
|}.

Definition f_shelf_init := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _shelf noattr))) :: (_x, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _point_init (Tfunction
                        ((tptr (Tstruct _point noattr)) :: tint :: tint ::
                         nil) tvoid cc_default))
    ((Eaddrof
       (Efield
         (Ederef (Etempvar _s (tptr (Tstruct _shelf noattr)))
           (Tstruct _shelf noattr)) _end (Tstruct _point noattr))
       (tptr (Tstruct _point noattr))) :: (Etempvar _x tint) ::
     (Econst_int (Int.repr 0) tint) :: nil))
  (Ssequence
    (Scall None
      (Evar _doc_init (Tfunction
                        ((tptr (Tstruct _doc noattr)) :: tint :: nil) tvoid
                        cc_default))
      ((Eaddrof
         (Efield
           (Ederef (Etempvar _s (tptr (Tstruct _shelf noattr)))
             (Tstruct _shelf noattr)) _doc (Tstruct _doc noattr))
         (tptr (Tstruct _doc noattr))) :: (Etempvar _x tint) :: nil))
    (Ssequence
      (Scall None
        (Evar _point_init (Tfunction
                            ((tptr (Tstruct _point noattr)) :: tint ::
                             tint :: nil) tvoid cc_default))
        ((Eaddrof
           (Efield
             (Efield
               (Ederef (Etempvar _s (tptr (Tstruct _shelf noattr)))
                 (Tstruct _shelf noattr)) _doc (Tstruct _doc noattr)) _at
             (Tstruct _point noattr)) (tptr (Tstruct _point noattr))) ::
         (Econst_int (Int.repr 0) tint) :: (Econst_int (Int.repr 0) tint) ::
         nil))
      (Sassign
        (Efield
          (Ederef (Etempvar _s (tptr (Tstruct _shelf noattr)))
            (Tstruct _shelf noattr)) _id tint) (Etempvar _x tint)))))
|}.

Definition f_shelf_fill := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _shelf noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _point_init (Tfunction
                        ((tptr (Tstruct _point noattr)) :: tint :: tint ::
                         nil) tvoid cc_default))
    ((Eaddrof
       (Efield
         (Ederef (Etempvar _s (tptr (Tstruct _shelf noattr)))
           (Tstruct _shelf noattr)) _end (Tstruct _point noattr))
       (tptr (Tstruct _point noattr))) :: (Etempvar _n tint) ::
     (Econst_int (Int.repr 0) tint) :: nil))
  (Ssequence
    (Scall None
      (Evar _point_init (Tfunction
                          ((tptr (Tstruct _point noattr)) :: tint :: tint ::
                           nil) tvoid cc_default))
      ((Eaddrof
         (Efield
           (Efield
             (Ederef (Etempvar _s (tptr (Tstruct _shelf noattr)))
               (Tstruct _shelf noattr)) _doc (Tstruct _doc noattr)) _at
           (Tstruct _point noattr)) (tptr (Tstruct _point noattr))) ::
       (Etempvar _n tint) :: (Econst_int (Int.repr 0) tint) :: nil))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield
           (Efield
             (Efield
               (Ederef (Etempvar _s (tptr (Tstruct _shelf noattr)))
                 (Tstruct _shelf noattr)) _doc (Tstruct _doc noattr)) _body
             (Tstruct _buf noattr)) _data (tptr tschar)) :: nil))
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Etempvar _n tint) :: nil))
        (Sassign
          (Efield
            (Efield
              (Efield
                (Ederef (Etempvar _s (tptr (Tstruct _shelf noattr)))
                  (Tstruct _shelf noattr)) _doc (Tstruct _doc noattr)) _body
              (Tstruct _buf noattr)) _data (tptr tschar))
          (Etempvar _t'1 (tptr tvoid)))))))
|}.

Definition f_shelf_clear := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _shelf noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _point_init (Tfunction
                        ((tptr (Tstruct _point noattr)) :: tint :: tint ::
                         nil) tvoid cc_default))
    ((Eaddrof
       (Efield
         (Ederef (Etempvar _s (tptr (Tstruct _shelf noattr)))
           (Tstruct _shelf noattr)) _end (Tstruct _point noattr))
       (tptr (Tstruct _point noattr))) :: (Econst_int (Int.repr 0) tint) ::
     (Econst_int (Int.repr 0) tint) :: nil))
  (Scall None
    (Evar _doc_clear (Tfunction ((tptr (Tstruct _doc noattr)) :: nil) tvoid
                       cc_default))
    ((Eaddrof
       (Efield
         (Ederef (Etempvar _s (tptr (Tstruct _shelf noattr)))
           (Tstruct _shelf noattr)) _doc (Tstruct _doc noattr))
       (tptr (Tstruct _doc noattr))) :: nil)))
|}.

Definition f_ok_doc := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_d, (Tstruct _doc noattr)) :: nil);
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _doc_init (Tfunction ((tptr (Tstruct _doc noattr)) :: tint :: nil)
                      tvoid cc_default))
    ((Eaddrof (Evar _d (Tstruct _doc noattr)) (tptr (Tstruct _doc noattr))) ::
     (Etempvar _n tint) :: nil))
  (Ssequence
    (Sifthenelse (Ebinop Olt (Etempvar _n tint)
                   (Econst_int (Int.repr 0) tint) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _doc_fill (Tfunction
                          ((tptr (Tstruct _doc noattr)) :: tint :: nil) tvoid
                          cc_default))
        ((Eaddrof (Evar _d (Tstruct _doc noattr))
           (tptr (Tstruct _doc noattr))) :: (Etempvar _n tint) :: nil))
      (Ssequence
        (Scall None
          (Evar _doc_page (Tfunction
                            ((tptr (Tstruct _doc noattr)) :: tint :: nil)
                            tvoid cc_default))
          ((Eaddrof (Evar _d (Tstruct _doc noattr))
             (tptr (Tstruct _doc noattr))) :: (Etempvar _n tint) :: nil))
        (Ssequence
          (Scall None
            (Evar _doc_next (Tfunction
                              ((tptr (Tstruct _doc noattr)) :: tint :: nil)
                              tvoid cc_default))
            ((Eaddrof (Evar _d (Tstruct _doc noattr))
               (tptr (Tstruct _doc noattr))) :: (Etempvar _n tint) :: nil))
          (Ssequence
            (Ssequence
              (Scall (Some _t'1)
                (Evar _doc_sum (Tfunction
                                 ((tptr (Tstruct _doc noattr)) :: nil) tint
                                 cc_default))
                ((Eaddrof (Evar _d (Tstruct _doc noattr))
                   (tptr (Tstruct _doc noattr))) :: nil))
              (Sset _n (Etempvar _t'1 tint)))
            (Ssequence
              (Scall None
                (Evar _doc_clear (Tfunction
                                   ((tptr (Tstruct _doc noattr)) :: nil)
                                   tvoid cc_default))
                ((Eaddrof (Evar _d (Tstruct _doc noattr))
                   (tptr (Tstruct _doc noattr))) :: nil))
              (Sreturn (Some (Etempvar _n tint))))))))))
|}.

Definition f_ok_shelf := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_s, (Tstruct _shelf noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _shelf_init (Tfunction
                        ((tptr (Tstruct _shelf noattr)) :: tint :: nil) tvoid
                        cc_default))
    ((Eaddrof (Evar _s (Tstruct _shelf noattr))
       (tptr (Tstruct _shelf noattr))) :: (Etempvar _n tint) :: nil))
  (Ssequence
    (Sifthenelse (Ebinop Olt (Etempvar _n tint)
                   (Econst_int (Int.repr 0) tint) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _shelf_fill (Tfunction
                            ((tptr (Tstruct _shelf noattr)) :: tint :: nil)
                            tvoid cc_default))
        ((Eaddrof (Evar _s (Tstruct _shelf noattr))
           (tptr (Tstruct _shelf noattr))) :: (Etempvar _n tint) :: nil))
      (Ssequence
        (Scall None
          (Evar _shelf_clear (Tfunction
                               ((tptr (Tstruct _shelf noattr)) :: nil) tvoid
                               cc_default))
          ((Eaddrof (Evar _s (Tstruct _shelf noattr))
             (tptr (Tstruct _shelf noattr))) :: nil))
        (Sreturn (Some (Etempvar _n tint)))))))
|}.

Definition f_ok_direct := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_d, (Tstruct _doc noattr)) :: nil);
  fn_temps := ((_t'2, tint) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Etempvar _n tint) :: nil))
    (Sassign
      (Efield
        (Efield (Evar _d (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
        _data (tptr tschar)) (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Scall None
      (Evar _point_init (Tfunction
                          ((tptr (Tstruct _point noattr)) :: tint :: tint ::
                           nil) tvoid cc_default))
      ((Eaddrof
         (Efield (Evar _d (Tstruct _doc noattr)) _at (Tstruct _point noattr))
         (tptr (Tstruct _point noattr))) :: (Etempvar _n tint) ::
       (Econst_int (Int.repr 1) tint) :: nil))
    (Ssequence
      (Sassign (Efield (Evar _d (Tstruct _doc noattr)) _pages tint)
        (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Scall None
          (Evar _count_up (Tfunction ((tptr tint) :: nil) tvoid cc_default))
          ((Eaddrof (Efield (Evar _d (Tstruct _doc noattr)) _pages tint)
             (tptr tint)) :: nil))
        (Ssequence
          (Ssequence
            (Scall (Some _t'2)
              (Evar _point_sum (Tfunction
                                 ((tptr (Tstruct _point noattr)) :: nil) tint
                                 cc_default))
              ((Eaddrof
                 (Efield (Evar _d (Tstruct _doc noattr)) _at
                   (Tstruct _point noattr)) (tptr (Tstruct _point noattr))) ::
               nil))
            (Sset _n (Etempvar _t'2 tint)))
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Efield
                 (Efield (Evar _d (Tstruct _doc noattr)) _body
                   (Tstruct _buf noattr)) _data (tptr tschar)) :: nil))
            (Sreturn (Some (Etempvar _n tint)))))))))
|}.

Definition f_leak_doc := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_d, (Tstruct _doc noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _doc_init (Tfunction ((tptr (Tstruct _doc noattr)) :: tint :: nil)
                      tvoid cc_default))
    ((Eaddrof (Evar _d (Tstruct _doc noattr)) (tptr (Tstruct _doc noattr))) ::
     (Etempvar _n tint) :: nil))
  (Ssequence
    (Scall None
      (Evar _doc_fill (Tfunction
                        ((tptr (Tstruct _doc noattr)) :: tint :: nil) tvoid
                        cc_default))
      ((Eaddrof (Evar _d (Tstruct _doc noattr)) (tptr (Tstruct _doc noattr))) ::
       (Econst_int (Int.repr 8) tint) :: nil))
    (Ssequence
      (Sifthenelse (Ebinop Olt (Etempvar _n tint)
                     (Econst_int (Int.repr 0) tint) tint)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))
        Sskip)
      (Ssequence
        (Scall None
          (Evar _doc_clear (Tfunction ((tptr (Tstruct _doc noattr)) :: nil)
                             tvoid cc_default))
          ((Eaddrof (Evar _d (Tstruct _doc noattr))
             (tptr (Tstruct _doc noattr))) :: nil))
        (Sreturn (Some (Etempvar _n tint)))))))
|}.

Definition f_leak_again := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_d, (Tstruct _doc noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _doc_init (Tfunction ((tptr (Tstruct _doc noattr)) :: tint :: nil)
                      tvoid cc_default))
    ((Eaddrof (Evar _d (Tstruct _doc noattr)) (tptr (Tstruct _doc noattr))) ::
     (Etempvar _n tint) :: nil))
  (Ssequence
    (Scall None
      (Evar _doc_fill (Tfunction
                        ((tptr (Tstruct _doc noattr)) :: tint :: nil) tvoid
                        cc_default))
      ((Eaddrof (Evar _d (Tstruct _doc noattr)) (tptr (Tstruct _doc noattr))) ::
       (Etempvar _n tint) :: nil))
    (Ssequence
      (Scall None
        (Evar _doc_init (Tfunction
                          ((tptr (Tstruct _doc noattr)) :: tint :: nil) tvoid
                          cc_default))
        ((Eaddrof (Evar _d (Tstruct _doc noattr))
           (tptr (Tstruct _doc noattr))) :: (Etempvar _n tint) :: nil))
      (Sreturn (Some (Etempvar _n tint))))))
|}.

Definition f_peek_text := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buf noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sreturn (Some (Ederef
                 (Ebinop Oadd
                   (Efield
                     (Ederef (Etempvar _b (tptr (Tstruct _buf noattr)))
                       (Tstruct _buf noattr)) _data (tptr tschar))
                   (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)))
|}.

Definition f_wrong_clear := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_d, (tptr (Tstruct _doc noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Efield
       (Efield
         (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
           (Tstruct _doc noattr)) _body (Tstruct _buf noattr)) _data
       (tptr tschar)) :: nil))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _peek_text (Tfunction ((tptr (Tstruct _buf noattr)) :: nil)
                           tint cc_default))
        ((Eaddrof
           (Efield
             (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
               (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
           (tptr (Tstruct _buf noattr))) :: nil))
      (Sassign
        (Efield
          (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
            (Tstruct _doc noattr)) _pages tint) (Etempvar _t'1 tint)))
    (Sassign
      (Efield
        (Efield
          (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
            (Tstruct _doc noattr)) _body (Tstruct _buf noattr)) _data
        (tptr tschar)) (Econst_int (Int.repr 0) tint))))
|}.

Definition f_point_peek := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr (Tstruct _point noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sreturn (Some (Ederef
                 (Ebinop Oadd
                   (Efield
                     (Efield
                       (Ederef
                         (Ecast (Etempvar _p (tptr (Tstruct _point noattr)))
                           (tptr (Tstruct _doc noattr)))
                         (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
                     _data (tptr tschar)) (Econst_int (Int.repr 0) tint)
                   (tptr tschar)) tschar)))
|}.

Definition f_wrong_peek := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_d, (tptr (Tstruct _doc noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Efield
       (Efield
         (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
           (Tstruct _doc noattr)) _body (Tstruct _buf noattr)) _data
       (tptr tschar)) :: nil))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _point_peek (Tfunction ((tptr (Tstruct _point noattr)) :: nil)
                            tint cc_default))
        ((Eaddrof
           (Efield
             (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
               (Tstruct _doc noattr)) _at (Tstruct _point noattr))
           (tptr (Tstruct _point noattr))) :: nil))
      (Sassign
        (Efield
          (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
            (Tstruct _doc noattr)) _pages tint) (Etempvar _t'1 tint)))
    (Sassign
      (Efield
        (Efield
          (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
            (Tstruct _doc noattr)) _body (Tstruct _buf noattr)) _data
        (tptr tschar)) (Econst_int (Int.repr 0) tint))))
|}.

Definition f_point_wide := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr (Tstruct _point noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sassign
  (Efield
    (Efield
      (Ederef
        (Ecast (Etempvar _p (tptr (Tstruct _point noattr)))
          (tptr (Tstruct _doc noattr))) (Tstruct _doc noattr)) _body
      (Tstruct _buf noattr)) _data (tptr tschar))
  (Econst_int (Int.repr 0) tint))
|}.

Definition f_wrong_fill := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_d, (tptr (Tstruct _doc noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _point_wide (Tfunction ((tptr (Tstruct _point noattr)) :: nil)
                        tvoid cc_default))
    ((Eaddrof
       (Efield
         (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
           (Tstruct _doc noattr)) _at (Tstruct _point noattr))
       (tptr (Tstruct _point noattr))) :: nil))
  (Ssequence
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield
         (Efield
           (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
             (Tstruct _doc noattr)) _body (Tstruct _buf noattr)) _data
         (tptr tschar)) :: nil))
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Etempvar _n tint) :: nil))
      (Sassign
        (Efield
          (Efield
            (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
              (Tstruct _doc noattr)) _body (Tstruct _buf noattr)) _data
          (tptr tschar)) (Etempvar _t'1 (tptr tvoid))))))
|}.

Definition f_wrong_lost := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_d, (tptr (Tstruct _doc noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _point_init (Tfunction
                        ((tptr (Tstruct _point noattr)) :: tint :: tint ::
                         nil) tvoid cc_default))
    ((Eaddrof
       (Efield
         (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
           (Tstruct _doc noattr)) _at (Tstruct _point noattr))
       (tptr (Tstruct _point noattr))) :: (Econst_int (Int.repr 0) tint) ::
     (Econst_int (Int.repr 0) tint) :: nil))
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Etempvar _n tint) :: nil))
    (Sassign
      (Efield
        (Efield
          (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
            (Tstruct _doc noattr)) _body (Tstruct _buf noattr)) _data
        (tptr tschar)) (Etempvar _t'1 (tptr tvoid)))))
|}.

Definition f_wrong_direct := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_d, (Tstruct _doc noattr)) :: nil);
  fn_temps := ((_t'2, tint) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Etempvar _n tint) :: nil))
    (Sassign
      (Efield
        (Efield (Evar _d (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
        _data (tptr tschar)) (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield
         (Efield (Evar _d (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
         _data (tptr tschar)) :: nil))
    (Ssequence
      (Scall (Some _t'2)
        (Evar _point_peek (Tfunction ((tptr (Tstruct _point noattr)) :: nil)
                            tint cc_default))
        ((Eaddrof
           (Efield (Evar _d (Tstruct _doc noattr)) _at
             (Tstruct _point noattr)) (tptr (Tstruct _point noattr))) :: nil))
      (Sreturn (Some (Etempvar _t'2 tint))))))
|}.

Definition f_late_marks := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_d, (tptr (Tstruct _doc noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _marks_loop (Tfunction ((tptr tint) :: tint :: nil) tvoid
                        cc_default))
    ((Efield
       (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
         (Tstruct _doc noattr)) _marks (tarray tint 4)) ::
     (Econst_int (Int.repr 4) tint) :: nil))
  (Ssequence
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield
         (Efield
           (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
             (Tstruct _doc noattr)) _body (Tstruct _buf noattr)) _data
         (tptr tschar)) :: nil))
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Etempvar _n tint) :: nil))
      (Sassign
        (Efield
          (Efield
            (Ederef (Etempvar _d (tptr (Tstruct _doc noattr)))
              (Tstruct _doc noattr)) _body (Tstruct _buf noattr)) _data
          (tptr tschar)) (Etempvar _t'1 (tptr tvoid))))))
|}.

Definition f_late_sum := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_d, (Tstruct _doc noattr)) :: nil);
  fn_temps := ((_t'2, tint) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Etempvar _n tint) :: nil))
    (Sassign
      (Efield
        (Efield (Evar _d (Tstruct _doc noattr)) _body (Tstruct _buf noattr))
        _data (tptr tschar)) (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Scall None
      (Evar _point_init (Tfunction
                          ((tptr (Tstruct _point noattr)) :: tint :: tint ::
                           nil) tvoid cc_default))
      ((Eaddrof
         (Efield (Evar _d (Tstruct _doc noattr)) _at (Tstruct _point noattr))
         (tptr (Tstruct _point noattr))) :: (Etempvar _n tint) ::
       (Econst_int (Int.repr 1) tint) :: nil))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield
           (Efield (Evar _d (Tstruct _doc noattr)) _body
             (Tstruct _buf noattr)) _data (tptr tschar)) :: nil))
      (Ssequence
        (Scall (Some _t'2)
          (Evar _point_sum (Tfunction ((tptr (Tstruct _point noattr)) :: nil)
                             tint cc_default))
          ((Eaddrof
             (Efield (Evar _d (Tstruct _doc noattr)) _at
               (Tstruct _point noattr)) (tptr (Tstruct _point noattr))) ::
           nil))
        (Sreturn (Some (Etempvar _t'2 tint)))))))
|}.

Definition composites : list composite_definition :=
(Composite _point Struct
   (Member_plain _x tint :: Member_plain _y tint :: nil)
   noattr ::
 Composite _buf Struct
   (Member_plain _len tint :: Member_plain _data (tptr tschar) :: nil)
   noattr ::
 Composite _doc Struct
   (Member_plain _at (Tstruct _point noattr) ::
    Member_plain _body (Tstruct _buf noattr) :: Member_plain _pages tint ::
    Member_plain _marks (tarray tint 4) :: nil)
   noattr ::
 Composite _shelf Struct
   (Member_plain _id tint :: Member_plain _doc (Tstruct _doc noattr) ::
    Member_plain _end (Tstruct _point noattr) :: nil)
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
 (_point_init, Gfun(Internal f_point_init)) ::
 (_point_sum, Gfun(Internal f_point_sum)) ::
 (_count_up, Gfun(Internal f_count_up)) ::
 (_marks_loop, Gfun(Internal f_marks_loop)) ::
 (_point_next, Gfun(Internal f_point_next)) ::
 (_doc_init, Gfun(Internal f_doc_init)) ::
 (_doc_clear, Gfun(Internal f_doc_clear)) ::
 (_doc_fill, Gfun(Internal f_doc_fill)) ::
 (_doc_page, Gfun(Internal f_doc_page)) ::
 (_doc_next, Gfun(Internal f_doc_next)) ::
 (_doc_sum, Gfun(Internal f_doc_sum)) ::
 (_shelf_init, Gfun(Internal f_shelf_init)) ::
 (_shelf_fill, Gfun(Internal f_shelf_fill)) ::
 (_shelf_clear, Gfun(Internal f_shelf_clear)) ::
 (_ok_doc, Gfun(Internal f_ok_doc)) ::
 (_ok_shelf, Gfun(Internal f_ok_shelf)) ::
 (_ok_direct, Gfun(Internal f_ok_direct)) ::
 (_leak_doc, Gfun(Internal f_leak_doc)) ::
 (_leak_again, Gfun(Internal f_leak_again)) ::
 (_peek_text, Gfun(Internal f_peek_text)) ::
 (_wrong_clear, Gfun(Internal f_wrong_clear)) ::
 (_point_peek, Gfun(Internal f_point_peek)) ::
 (_wrong_peek, Gfun(Internal f_wrong_peek)) ::
 (_point_wide, Gfun(Internal f_point_wide)) ::
 (_wrong_fill, Gfun(Internal f_wrong_fill)) ::
 (_wrong_lost, Gfun(Internal f_wrong_lost)) ::
 (_wrong_direct, Gfun(Internal f_wrong_direct)) ::
 (_late_marks, Gfun(Internal f_late_marks)) ::
 (_late_sum, Gfun(Internal f_late_sum)) :: nil).

Definition public_idents : list ident :=
(_late_sum :: _late_marks :: _wrong_direct :: _wrong_lost :: _wrong_fill ::
 _point_wide :: _wrong_peek :: _point_peek :: _wrong_clear :: _peek_text ::
 _leak_again :: _leak_doc :: _ok_direct :: _ok_shelf :: _ok_doc ::
 _shelf_clear :: _shelf_fill :: _shelf_init :: _doc_sum :: _doc_next ::
 _doc_page :: _doc_fill :: _doc_clear :: _doc_init :: _point_next ::
 _marks_loop :: _count_up :: _point_sum :: _point_init :: _free :: _malloc ::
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


