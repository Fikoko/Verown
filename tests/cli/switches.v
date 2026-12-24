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
  Definition source_file := "switches.c".
  Definition normalized := false.
End Info.

Definition __107 : ident := $"_107".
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
Definition _bad_after : ident := $"bad_after".
Definition _bad_fall : ident := $"bad_fall".
Definition _bad_inner : ident := $"bad_inner".
Definition _bad_last : ident := $"bad_last".
Definition _bad_loop : ident := $"bad_loop".
Definition _bad_trusted : ident := $"bad_trusted".
Definition _bad_use : ident := $"bad_use".
Definition _clear : ident := $"clear".
Definition _drop : ident := $"drop".
Definition _free : ident := $"free".
Definition _i : ident := $"i".
Definition _kept : ident := $"kept".
Definition _kind : ident := $"kind".
Definition _l : ident := $"l".
Definition _leak_case : ident := $"leak_case".
Definition _leak_fall : ident := $"leak_fall".
Definition _leak_none : ident := $"leak_none".
Definition _main : ident := $"main".
Definition _make : ident := $"make".
Definition _malloc : ident := $"malloc".
Definition _n : ident := $"n".
Definition _ok_after : ident := $"ok_after".
Definition _ok_each : ident := $"ok_each".
Definition _ok_empty : ident := $"ok_empty".
Definition _ok_helpers : ident := $"ok_helpers".
Definition _ok_loop : ident := $"ok_loop".
Definition _ok_machine : ident := $"ok_machine".
Definition _ok_nested : ident := $"ok_nested".
Definition _ok_trusted : ident := $"ok_trusted".
Definition _p : ident := $"p".
Definition _puts : ident := $"puts".
Definition _q : ident := $"q".
Definition _read_kind : ident := $"read_kind".
Definition _realloc : ident := $"realloc".
Definition _state : ident := $"state".
Definition _t_clear : ident := $"t_clear".
Definition _t_drop : ident := $"t_drop".
Definition _t_grow : ident := $"t_grow".
Definition _t_init : ident := $"t_init".
Definition _t_init2 : ident := $"t_init2".
Definition _t_make : ident := $"t_make".
Definition _text : ident := $"text".
Definition _w_after : ident := $"w_after".
Definition _w_clear : ident := $"w_clear".
Definition _w_drop : ident := $"w_drop".
Definition _w_init1 : ident := $"w_init1".
Definition _w_init2 : ident := $"w_init2".
Definition _w_init3 : ident := $"w_init3".
Definition _w_keep : ident := $"w_keep".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.
Definition _t'4 : ident := 131%positive.
Definition _t'5 : ident := 132%positive.
Definition _t'6 : ident := 133%positive.

Definition v___stringlit_1 := {|
  gvar_info := (tarray tschar 2);
  gvar_init := (Init_int8 (Int.repr 48) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition v___stringlit_2 := {|
  gvar_info := (tarray tschar 2);
  gvar_init := (Init_int8 (Int.repr 49) :: Init_int8 (Int.repr 0) :: nil);
  gvar_readonly := true;
  gvar_volatile := false
|}.

Definition f_ok_each := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'2, tint) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2) (Evar _read_kind (Tfunction nil tint cc_default))
          nil)
        (Sswitch (Etempvar _t'2 tint)
          (LScons (Some 0)
            (Ssequence
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Etempvar _p (tptr tschar)) :: nil))
              (Sreturn (Some (Econst_int (Int.repr 1) tint))))
            (LScons (Some 1)
              (Ssequence
                (Sassign
                  (Ederef
                    (Ebinop Oadd (Etempvar _p (tptr tschar))
                      (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
                  (Econst_int (Int.repr 97) tint))
                (Ssequence
                  (Scall None
                    (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                  cc_default))
                    ((Etempvar _p (tptr tschar)) :: nil))
                  Sbreak))
              (LScons None
                (Scall None
                  (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                cc_default))
                  ((Etempvar _p (tptr tschar)) :: nil))
                LSnil)))))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_ok_after := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'2, tint) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2) (Evar _read_kind (Tfunction nil tint cc_default))
          nil)
        (Sswitch (Etempvar _t'2 tint)
          (LScons (Some 0)
            (Ssequence
              (Sassign
                (Ederef
                  (Ebinop Oadd (Etempvar _p (tptr tschar))
                    (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
                (Econst_int (Int.repr 97) tint))
              Sbreak)
            (LScons (Some 1)
              Sskip
              (LScons (Some 2)
                Sskip
                (LScons (Some 3)
                  (Sassign
                    (Ederef
                      (Ebinop Oadd (Etempvar _p (tptr tschar))
                        (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
                    (Econst_int (Int.repr 98) tint))
                  (LScons (Some 4)
                    (Ssequence
                      (Sassign
                        (Ederef
                          (Ebinop Oadd (Etempvar _p (tptr tschar))
                            (Econst_int (Int.repr 1) tint) (tptr tschar))
                          tschar) (Econst_int (Int.repr 99) tint))
                      Sbreak)
                    LSnil)))))))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_ok_loop := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_n, tint) :: (_i, tint) :: (_p, (tptr tschar)) ::
               (_t'3, tint) :: (_t'2, (tptr tvoid)) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1) (Evar _read_kind (Tfunction nil tint cc_default)) nil)
    (Sset _n (Etempvar _t'1 tint)))
  (Ssequence
    (Ssequence
      (Sset _i (Econst_int (Int.repr 0) tint))
      (Sloop
        (Ssequence
          (Sifthenelse (Ebinop Olt (Etempvar _i tint) (Etempvar _n tint)
                         tint)
            Sskip
            Sbreak)
          (Ssequence
            (Ssequence
              (Scall (Some _t'2)
                (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                                cc_default))
                ((Econst_int (Int.repr 8) tint) :: nil))
              (Sset _p (Etempvar _t'2 (tptr tvoid))))
            (Ssequence
              (Ssequence
                (Scall (Some _t'3)
                  (Evar _read_kind (Tfunction nil tint cc_default)) nil)
                (Sswitch (Etempvar _t'3 tint)
                  (LScons (Some 0)
                    (Ssequence
                      (Scall None
                        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                      cc_default))
                        ((Etempvar _p (tptr tschar)) :: nil))
                      Scontinue)
                    (LScons (Some 1)
                      (Ssequence
                        (Sloop
                          (Ssequence
                            Sskip
                            (Ssequence
                              (Sifthenelse (Etempvar _i tint) Sbreak Sskip)
                              (Sset _i
                                (Ebinop Oadd (Etempvar _i tint)
                                  (Econst_int (Int.repr 1) tint) tint))))
                          Sskip)
                        Sbreak)
                      (LScons None
                        (Sifthenelse (Ebinop Ogt (Etempvar _i tint)
                                       (Econst_int (Int.repr 5) tint) tint)
                          (Ssequence
                            (Scall None
                              (Evar _free (Tfunction ((tptr tvoid) :: nil)
                                            tvoid cc_default))
                              ((Etempvar _p (tptr tschar)) :: nil))
                            (Sreturn (Some (Etempvar _i tint))))
                          Sskip)
                        LSnil)))))
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Etempvar _p (tptr tschar)) :: nil)))))
        (Sset _i
          (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
            tint))))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_ok_nested := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'3, tint) :: (_t'2, tint) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2) (Evar _read_kind (Tfunction nil tint cc_default))
        nil)
      (Sswitch (Etempvar _t'2 tint)
        (LScons (Some 0)
          (Ssequence
            (Scall (Some _t'3)
              (Evar _read_kind (Tfunction nil tint cc_default)) nil)
            (Sswitch (Etempvar _t'3 tint)
              (LScons (Some 7)
                (Ssequence
                  (Scall None
                    (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                  cc_default))
                    ((Etempvar _p (tptr tschar)) :: nil))
                  (Sreturn (Some (Econst_int (Int.repr 1) tint))))
                (LScons None Sbreak LSnil))))
          (LScons None
            (Ssequence
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Etempvar _p (tptr tschar)) :: nil))
              Sbreak)
            LSnil))))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_ok_machine := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_state, tint) ::
               (_q, (tptr tschar)) :: (_t'3, (tptr tvoid)) :: (_t'2, tint) ::
               (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Sset _p (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Sset _state (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Swhile
        (Ebinop One (Etempvar _state tint) (Econst_int (Int.repr 3) tint)
          tint)
        (Sswitch (Etempvar _state tint)
          (LScons (Some 0)
            (Ssequence
              (Ssequence
                (Ssequence
                  (Scall (Some _t'1)
                    (Evar _read_kind (Tfunction nil tint cc_default)) nil)
                  (Sifthenelse (Etempvar _t'1 tint)
                    (Sset _t'2 (Ecast (Econst_int (Int.repr 1) tint) tint))
                    (Sset _t'2 (Ecast (Econst_int (Int.repr 3) tint) tint))))
                (Sset _state (Etempvar _t'2 tint)))
              Sbreak)
            (LScons (Some 1)
              (Ssequence
                (Ssequence
                  (Scall (Some _t'3)
                    (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                                    cc_default))
                    ((Econst_int (Int.repr 4) tint) :: nil))
                  (Sset _q (Etempvar _t'3 (tptr tvoid))))
                (Ssequence
                  (Sifthenelse (Etempvar _q (tptr tschar))
                    (Sassign
                      (Ederef
                        (Ebinop Oadd (Etempvar _q (tptr tschar))
                          (Econst_int (Int.repr 0) tint) (tptr tschar))
                        tschar) (Econst_int (Int.repr 1) tint))
                    Sskip)
                  (Ssequence
                    (Scall None
                      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                    cc_default))
                      ((Etempvar _q (tptr tschar)) :: nil))
                    (Ssequence
                      (Sset _state (Econst_int (Int.repr 2) tint))
                      Sbreak))))
              (LScons (Some 2)
                (Ssequence
                  (Sset _state (Econst_int (Int.repr 0) tint))
                  Sbreak)
                (LScons None
                  (Sreturn (Some (Econst_int (Int.repr 1) tint)))
                  LSnil))))))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_ok_empty := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'3, tint) :: (_t'2, tint) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2) (Evar _read_kind (Tfunction nil tint cc_default))
        nil)
      (Sswitch (Etempvar _t'2 tint) LSnil))
    (Ssequence
      (Ssequence
        (Scall (Some _t'3) (Evar _read_kind (Tfunction nil tint cc_default))
          nil)
        (Sswitch (Etempvar _t'3 tint) (LScons None Sskip LSnil)))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_make := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_kind, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Sswitch (Etempvar _kind tint)
  (LScons (Some 0)
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 8) tint) :: nil))
      (Sreturn (Some (Etempvar _t'1 (tptr tvoid)))))
    (LScons (Some 1)
      (Ssequence
        (Scall (Some _t'2)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 16) tint) :: nil))
        (Sreturn (Some (Etempvar _t'2 (tptr tvoid)))))
      (LScons None
        (Sreturn (Some (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))))
        LSnil))))
|}.

Definition f_clear := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, (tptr (Tstruct __107 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sswitch (Efield
           (Ederef (Etempvar _n (tptr (Tstruct __107 noattr)))
             (Tstruct __107 noattr)) _kind tulong)
  (LScons (Some 1)
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield
           (Ederef (Etempvar _n (tptr (Tstruct __107 noattr)))
             (Tstruct __107 noattr)) _text (tptr tschar)) :: nil))
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _n (tptr (Tstruct __107 noattr)))
              (Tstruct __107 noattr)) _text (tptr tschar))
          (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
        Sbreak))
    (LScons None Sbreak LSnil)))
|}.

Definition f_drop := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr tschar)) :: (_kind, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sswitch (Etempvar _kind tint)
  (LScons (Some 0)
    (Scall None
      (Evar _puts (Tfunction ((tptr tschar) :: nil) tint cc_default))
      ((Evar ___stringlit_1 (tarray tschar 2)) :: nil))
    (LScons None
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      LSnil)))
|}.

Definition f_ok_helpers := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'3, tint) ::
               (_t'2, (tptr tschar)) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Ssequence
      (Scall (Some _t'1) (Evar _read_kind (Tfunction nil tint cc_default))
        nil)
      (Scall (Some _t'2)
        (Evar _make (Tfunction (tint :: nil) (tptr tschar) cc_default))
        ((Etempvar _t'1 tint) :: nil)))
    (Sset _p (Etempvar _t'2 (tptr tschar))))
  (Ssequence
    (Sifthenelse (Etempvar _p (tptr tschar))
      (Sassign
        (Ederef
          (Ebinop Oadd (Etempvar _p (tptr tschar))
            (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
        (Econst_int (Int.repr 97) tint))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'3) (Evar _read_kind (Tfunction nil tint cc_default))
          nil)
        (Scall None
          (Evar _drop (Tfunction ((tptr tschar) :: tint :: nil) tvoid
                        cc_default))
          ((Etempvar _p (tptr tschar)) :: (Etempvar _t'3 tint) :: nil)))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_t_make := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_kind, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'2, (tptr tvoid)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sswitch (Etempvar _kind tint)
    (LScons (Some 0)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 8) tint) :: nil))
          (Sset _p (Etempvar _t'1 (tptr tvoid))))
        Sbreak)
      (LScons (Some 1)
        (Ssequence
          (Scall (Some _t'2)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 16) tint) :: nil))
          (Sreturn (Some (Etempvar _t'2 (tptr tvoid)))))
        (LScons None
          (Sset _p (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
          LSnil))))
  (Sreturn (Some (Etempvar _p (tptr tschar)))))
|}.

Definition f_t_drop := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr tschar)) :: (_kind, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sswitch (Etempvar _kind tint)
  (LScons (Some 0)
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      (Sreturn None))
    (LScons (Some 1)
      (Scall None
        (Evar _puts (Tfunction ((tptr tschar) :: nil) tint cc_default))
        ((Evar ___stringlit_2 (tarray tschar 2)) :: nil))
      (LScons None
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))
        LSnil))))
|}.

Definition f_t_init := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, (tptr (Tstruct __107 noattr))) :: (_kind, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Sswitch (Etempvar _kind tint)
  (LScons (Some 0)
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _n (tptr (Tstruct __107 noattr)))
            (Tstruct __107 noattr)) _kind tulong)
        (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _n (tptr (Tstruct __107 noattr)))
              (Tstruct __107 noattr)) _text (tptr tschar))
          (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
        (Sreturn None)))
    (LScons None
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _n (tptr (Tstruct __107 noattr)))
              (Tstruct __107 noattr)) _kind tulong)
          (Econst_int (Int.repr 1) tint))
        (Ssequence
          (Ssequence
            (Scall (Some _t'1)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default))
              ((Econst_int (Int.repr 8) tint) :: nil))
            (Sassign
              (Efield
                (Ederef (Etempvar _n (tptr (Tstruct __107 noattr)))
                  (Tstruct __107 noattr)) _text (tptr tschar))
              (Etempvar _t'1 (tptr tvoid))))
          (Sreturn None)))
      LSnil)))
|}.

Definition f_t_init2 := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, (tptr (Tstruct __107 noattr))) :: (_kind, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Sswitch (Etempvar _kind tint)
  (LScons (Some 0)
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _n (tptr (Tstruct __107 noattr)))
            (Tstruct __107 noattr)) _kind tulong)
        (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _n (tptr (Tstruct __107 noattr)))
              (Tstruct __107 noattr)) _text (tptr tschar))
          (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
        Sbreak))
    (LScons None
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _n (tptr (Tstruct __107 noattr)))
              (Tstruct __107 noattr)) _kind tulong)
          (Econst_int (Int.repr 1) tint))
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 8) tint) :: nil))
          (Sassign
            (Efield
              (Ederef (Etempvar _n (tptr (Tstruct __107 noattr)))
                (Tstruct __107 noattr)) _text (tptr tschar))
            (Etempvar _t'1 (tptr tvoid)))))
      LSnil)))
|}.

Definition f_t_clear := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, (tptr (Tstruct __107 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sswitch (Efield
             (Ederef (Etempvar _n (tptr (Tstruct __107 noattr)))
               (Tstruct __107 noattr)) _kind tulong)
    (LScons (Some 0)
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield
             (Ederef (Etempvar _n (tptr (Tstruct __107 noattr)))
               (Tstruct __107 noattr)) _text (tptr tschar)) :: nil))
        Sbreak)
      (LScons None
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield
             (Ederef (Etempvar _n (tptr (Tstruct __107 noattr)))
               (Tstruct __107 noattr)) _text (tptr tschar)) :: nil))
        LSnil)))
  (Ssequence
    (Sassign
      (Efield
        (Ederef (Etempvar _n (tptr (Tstruct __107 noattr)))
          (Tstruct __107 noattr)) _kind tulong)
      (Econst_int (Int.repr 0) tint))
    (Sassign
      (Efield
        (Ederef (Etempvar _n (tptr (Tstruct __107 noattr)))
          (Tstruct __107 noattr)) _text (tptr tschar))
      (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))))
|}.

Definition f_t_grow := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, (tptr (Tstruct __107 noattr))) :: (_kind, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_q, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Sswitch (Etempvar _kind tint)
  (LScons (Some 0)
    (Sreturn None)
    (LScons (Some 1)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _realloc (Tfunction ((tptr tvoid) :: tulong :: nil)
                             (tptr tvoid) cc_default))
            ((Efield
               (Ederef (Etempvar _n (tptr (Tstruct __107 noattr)))
                 (Tstruct __107 noattr)) _text (tptr tschar)) ::
             (Econst_int (Int.repr 32) tint) :: nil))
          (Sset _q (Etempvar _t'1 (tptr tvoid))))
        (Ssequence
          (Sifthenelse (Etempvar _q (tptr tschar))
            (Sassign
              (Efield
                (Ederef (Etempvar _n (tptr (Tstruct __107 noattr)))
                  (Tstruct __107 noattr)) _text (tptr tschar))
              (Etempvar _q (tptr tschar)))
            Sskip)
          Sbreak))
      (LScons None Sbreak LSnil))))
|}.

Definition f_ok_trusted := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_n, (Tstruct __107 noattr)) :: (_l, (Tstruct __107 noattr)) ::
              nil);
  fn_temps := ((_p, (tptr tschar)) :: (_t'6, tint) :: (_t'5, tint) ::
               (_t'4, tint) :: (_t'3, tint) :: (_t'2, (tptr tschar)) ::
               (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Ssequence
      (Scall (Some _t'1) (Evar _read_kind (Tfunction nil tint cc_default))
        nil)
      (Scall (Some _t'2)
        (Evar _t_make (Tfunction (tint :: nil) (tptr tschar) cc_default))
        ((Etempvar _t'1 tint) :: nil)))
    (Sset _p (Etempvar _t'2 (tptr tschar))))
  (Ssequence
    (Sifthenelse (Etempvar _p (tptr tschar))
      (Sassign
        (Ederef
          (Ebinop Oadd (Etempvar _p (tptr tschar))
            (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
        (Econst_int (Int.repr 97) tint))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'3) (Evar _read_kind (Tfunction nil tint cc_default))
          nil)
        (Scall None
          (Evar _t_drop (Tfunction ((tptr tschar) :: tint :: nil) tvoid
                          cc_default))
          ((Etempvar _p (tptr tschar)) :: (Etempvar _t'3 tint) :: nil)))
      (Ssequence
        (Ssequence
          (Scall (Some _t'4)
            (Evar _read_kind (Tfunction nil tint cc_default)) nil)
          (Scall None
            (Evar _t_init (Tfunction
                            ((tptr (Tstruct __107 noattr)) :: tint :: nil)
                            tvoid cc_default))
            ((Eaddrof (Evar _n (Tstruct __107 noattr))
               (tptr (Tstruct __107 noattr))) :: (Etempvar _t'4 tint) :: nil)))
        (Ssequence
          (Ssequence
            (Scall (Some _t'5)
              (Evar _read_kind (Tfunction nil tint cc_default)) nil)
            (Scall None
              (Evar _t_grow (Tfunction
                              ((tptr (Tstruct __107 noattr)) :: tint :: nil)
                              tvoid cc_default))
              ((Eaddrof (Evar _n (Tstruct __107 noattr))
                 (tptr (Tstruct __107 noattr))) :: (Etempvar _t'5 tint) ::
               nil)))
          (Ssequence
            (Scall None
              (Evar _t_clear (Tfunction
                               ((tptr (Tstruct __107 noattr)) :: nil) tvoid
                               cc_default))
              ((Eaddrof (Evar _n (Tstruct __107 noattr))
                 (tptr (Tstruct __107 noattr))) :: nil))
            (Ssequence
              (Ssequence
                (Scall (Some _t'6)
                  (Evar _read_kind (Tfunction nil tint cc_default)) nil)
                (Scall None
                  (Evar _t_init2 (Tfunction
                                   ((tptr (Tstruct __107 noattr)) :: tint ::
                                    nil) tvoid cc_default))
                  ((Eaddrof (Evar _l (Tstruct __107 noattr))
                     (tptr (Tstruct __107 noattr))) ::
                   (Etempvar _t'6 tint) :: nil)))
              (Ssequence
                (Scall None
                  (Evar _t_clear (Tfunction
                                   ((tptr (Tstruct __107 noattr)) :: nil)
                                   tvoid cc_default))
                  ((Eaddrof (Evar _l (Tstruct __107 noattr))
                     (tptr (Tstruct __107 noattr))) :: nil))
                (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))))
|}.

Definition f_w_drop := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr tschar)) :: (_kind, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sswitch (Etempvar _kind tint)
  (LScons (Some 0)
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sbreak)
    (LScons (Some 1)
      Sbreak
      (LScons None
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))
        LSnil))))
|}.

Definition f_w_clear := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, (tptr (Tstruct __107 noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sswitch (Efield
           (Ederef (Etempvar _n (tptr (Tstruct __107 noattr)))
             (Tstruct __107 noattr)) _kind tulong)
  (LScons (Some 1)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield
         (Ederef (Etempvar _n (tptr (Tstruct __107 noattr)))
           (Tstruct __107 noattr)) _text (tptr tschar)) :: nil))
    LSnil))
|}.

Definition v_kept := {|
  gvar_info := (tptr tschar);
  gvar_init := (Init_space 8 :: nil);
  gvar_readonly := false;
  gvar_volatile := false
|}.

Definition f_w_keep := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr tschar)) :: (_kind, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sswitch (Etempvar _kind tint)
  (LScons (Some 0)
    (Ssequence
      (Scall None
        (Evar _puts (Tfunction ((tptr tschar) :: nil) tint cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      Sbreak)
    (LScons (Some 1)
      (Sassign (Evar _kept (tptr tschar)) (Etempvar _p (tptr tschar)))
      LSnil)))
|}.

Definition f_w_init1 := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, (tptr (Tstruct __107 noattr))) :: (_kind, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sswitch (Etempvar _kind tint)
  (LScons (Some 0)
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _n (tptr (Tstruct __107 noattr)))
            (Tstruct __107 noattr)) _kind tulong)
        (Econst_int (Int.repr 0) tint))
      Sbreak)
    (LScons None
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _n (tptr (Tstruct __107 noattr)))
              (Tstruct __107 noattr)) _kind tulong)
          (Econst_int (Int.repr 1) tint))
        (Sassign
          (Efield
            (Ederef (Etempvar _n (tptr (Tstruct __107 noattr)))
              (Tstruct __107 noattr)) _text (tptr tschar))
          (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))))
      LSnil)))
|}.

Definition f_w_init2 := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, (tptr (Tstruct __107 noattr))) :: (_kind, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sswitch (Etempvar _kind tint)
  (LScons (Some 0)
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _n (tptr (Tstruct __107 noattr)))
            (Tstruct __107 noattr)) _kind tulong)
        (Econst_int (Int.repr 0) tint))
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _n (tptr (Tstruct __107 noattr)))
              (Tstruct __107 noattr)) _text (tptr tschar))
          (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
        Sbreak))
    (LScons (Some 1)
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _n (tptr (Tstruct __107 noattr)))
              (Tstruct __107 noattr)) _kind tulong)
          (Econst_int (Int.repr 1) tint))
        (Sassign
          (Efield
            (Ederef (Etempvar _n (tptr (Tstruct __107 noattr)))
              (Tstruct __107 noattr)) _text (tptr tschar))
          (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))))
      LSnil)))
|}.

Definition f_w_init3 := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_n, (tptr (Tstruct __107 noattr))) :: (_kind, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Sswitch (Etempvar _kind tint)
  (LScons (Some 0)
    (Ssequence
      (Scall (Some _t'1) (Evar _read_kind (Tfunction nil tint cc_default))
        nil)
      (Sifthenelse (Etempvar _t'1 tint) Sbreak Sskip))
    (LScons None
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _n (tptr (Tstruct __107 noattr)))
              (Tstruct __107 noattr)) _kind tulong)
          (Econst_int (Int.repr 1) tint))
        (Sassign
          (Efield
            (Ederef (Etempvar _n (tptr (Tstruct __107 noattr)))
              (Tstruct __107 noattr)) _text (tptr tschar))
          (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid))))
      LSnil)))
|}.

Definition f_w_after := {|
  fn_return := (tptr tschar);
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr tschar)) :: (_kind, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sswitch (Etempvar _kind tint)
    (LScons (Some 1)
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      (LScons None
        (Sassign
          (Ederef
            (Ebinop Oadd (Etempvar _p (tptr tschar))
              (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
          (Econst_int (Int.repr 1) tint))
        LSnil)))
  (Sreturn (Some (Etempvar _p (tptr tschar)))))
|}.

Definition f_bad_trusted := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_n, (Tstruct __107 noattr)) :: nil);
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _w_keep (Tfunction ((tptr tschar) :: tint :: nil) tvoid
                        cc_default))
        ((Etempvar _p (tptr tschar)) :: (Econst_int (Int.repr 1) tint) ::
         nil))
      (Ssequence
        (Scall None
          (Evar _w_drop (Tfunction ((tptr tschar) :: tint :: nil) tvoid
                          cc_default))
          ((Etempvar _p (tptr tschar)) :: (Econst_int (Int.repr 1) tint) ::
           nil))
        (Ssequence
          (Scall None
            (Evar _t_init (Tfunction
                            ((tptr (Tstruct __107 noattr)) :: tint :: nil)
                            tvoid cc_default))
            ((Eaddrof (Evar _n (Tstruct __107 noattr))
               (tptr (Tstruct __107 noattr))) ::
             (Econst_int (Int.repr 1) tint) :: nil))
          (Ssequence
            (Scall None
              (Evar _w_clear (Tfunction
                               ((tptr (Tstruct __107 noattr)) :: nil) tvoid
                               cc_default))
              ((Eaddrof (Evar _n (Tstruct __107 noattr))
                 (tptr (Tstruct __107 noattr))) :: nil))
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))))
|}.

Definition f_bad_fall := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'2, tint) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2) (Evar _read_kind (Tfunction nil tint cc_default))
        nil)
      (Sswitch (Etempvar _t'2 tint)
        (LScons (Some 0)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _p (tptr tschar)) :: nil))
          (LScons (Some 1)
            (Ssequence
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Etempvar _p (tptr tschar)) :: nil))
              Sbreak)
            (LScons None
              (Ssequence
                (Scall None
                  (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                cc_default))
                  ((Etempvar _p (tptr tschar)) :: nil))
                Sbreak)
              LSnil)))))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_bad_after := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'2, tint) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2) (Evar _read_kind (Tfunction nil tint cc_default))
        nil)
      (Sswitch (Etempvar _t'2 tint)
        (LScons (Some 0)
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _p (tptr tschar)) :: nil))
            Sbreak)
          (LScons (Some 1) Sbreak LSnil))))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_bad_use := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      (Ssequence
        (Sswitch (Ederef
                   (Ebinop Oadd (Etempvar _p (tptr tschar))
                     (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
          (LScons None Sskip LSnil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_bad_loop := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_n, tint) :: (_t'4, tint) ::
               (_t'3, tint) :: (_t'2, tint) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2) (Evar _read_kind (Tfunction nil tint cc_default))
        nil)
      (Sset _n (Etempvar _t'2 tint)))
    (Ssequence
      (Sloop
        (Ssequence
          (Ssequence
            (Ssequence
              (Sset _t'3 (Etempvar _n tint))
              (Sset _n
                (Ebinop Osub (Etempvar _t'3 tint)
                  (Econst_int (Int.repr 1) tint) tint)))
            (Sifthenelse (Etempvar _t'3 tint) Sskip Sbreak))
          (Ssequence
            (Scall (Some _t'4)
              (Evar _read_kind (Tfunction nil tint cc_default)) nil)
            (Sswitch (Etempvar _t'4 tint)
              (LScons (Some 0)
                (Ssequence
                  (Scall None
                    (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                  cc_default))
                    ((Etempvar _p (tptr tschar)) :: nil))
                  Scontinue)
                (LScons (Some 1)
                  Sbreak
                  (LScons None
                    (Sreturn (Some (Econst_int (Int.repr 0) tint)))
                    LSnil))))))
        Sskip)
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_bad_last := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'2, tint) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Etempvar _p (tptr tschar)) :: nil))
    (Ssequence
      (Ssequence
        (Scall (Some _t'2) (Evar _read_kind (Tfunction nil tint cc_default))
          nil)
        (Sswitch (Etempvar _t'2 tint)
          (LScons (Some 0)
            (Sreturn (Some (Econst_int (Int.repr 0) tint)))
            (LScons (Some 1)
              (Sreturn (Some (Econst_int (Int.repr 1) tint)))
              LSnil))))
      (Ssequence
        (Scall None
          (Evar _puts (Tfunction ((tptr tschar) :: nil) tint cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_bad_inner := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'2, tint) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Sloop
    (Ssequence
      Sskip
      (Ssequence
        (Scall (Some _t'2) (Evar _read_kind (Tfunction nil tint cc_default))
          nil)
        (Sswitch (Etempvar _t'2 tint)
          (LScons (Some 0)
            (Ssequence
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Etempvar _p (tptr tschar)) :: nil))
              Sbreak)
            (LScons None
              (Ssequence
                (Scall None
                  (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                cc_default))
                  ((Etempvar _p (tptr tschar)) :: nil))
                (Sreturn (Some (Econst_int (Int.repr 0) tint))))
              LSnil)))))
    Sskip))
|}.

Definition f_leak_case := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'2, tint) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _p (tptr tschar)) tint)
      (Sreturn (Some (Econst_int (Int.repr 0) tint)))
      Sskip)
    (Ssequence
      (Ssequence
        (Scall (Some _t'2) (Evar _read_kind (Tfunction nil tint cc_default))
          nil)
        (Sswitch (Etempvar _t'2 tint)
          (LScons (Some 0)
            (Sreturn (Some (Econst_int (Int.repr 1) tint)))
            (LScons None Sbreak LSnil))))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_leak_none := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'2, tint) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _p (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Ssequence
      (Scall (Some _t'2) (Evar _read_kind (Tfunction nil tint cc_default))
        nil)
      (Sswitch (Etempvar _t'2 tint)
        (LScons (Some 0)
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _p (tptr tschar)) :: nil))
            Sbreak)
          (LScons (Some 1)
            (Ssequence
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Etempvar _p (tptr tschar)) :: nil))
              Sbreak)
            LSnil))))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_leak_fall := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_p, (tptr tschar)) :: (_t'3, (tptr tvoid)) ::
               (_t'2, (tptr tvoid)) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Sset _p (Ecast (Econst_int (Int.repr 0) tint) (tptr tvoid)))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1) (Evar _read_kind (Tfunction nil tint cc_default))
        nil)
      (Sswitch (Etempvar _t'1 tint)
        (LScons (Some 0)
          (Ssequence
            (Scall (Some _t'2)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default))
              ((Econst_int (Int.repr 8) tint) :: nil))
            (Sset _p (Etempvar _t'2 (tptr tvoid))))
          (LScons (Some 1)
            (Ssequence
              (Ssequence
                (Scall (Some _t'3)
                  (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                                  cc_default))
                  ((Econst_int (Int.repr 16) tint) :: nil))
                (Sset _p (Etempvar _t'3 (tptr tvoid))))
              Sbreak)
            (LScons None
              (Sreturn (Some (Econst_int (Int.repr 0) tint)))
              LSnil)))))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _p (tptr tschar)) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition composites : list composite_definition :=
(Composite __107 Struct
   (Member_plain _text (tptr tschar) :: Member_plain _kind tulong :: nil)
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
 (_realloc,
   Gfun(External (EF_external "realloc"
                   (mksignature (AST.Xptr :: AST.Xlong :: nil) AST.Xptr
                     cc_default)) ((tptr tvoid) :: tulong :: nil)
     (tptr tvoid) cc_default)) ::
 (_puts,
   Gfun(External (EF_external "puts"
                   (mksignature (AST.Xptr :: nil) AST.Xint cc_default))
     ((tptr tschar) :: nil) tint cc_default)) ::
 (_read_kind,
   Gfun(External (EF_external "read_kind"
                   (mksignature nil AST.Xint cc_default)) nil tint
     cc_default)) :: (_ok_each, Gfun(Internal f_ok_each)) ::
 (_ok_after, Gfun(Internal f_ok_after)) ::
 (_ok_loop, Gfun(Internal f_ok_loop)) ::
 (_ok_nested, Gfun(Internal f_ok_nested)) ::
 (_ok_machine, Gfun(Internal f_ok_machine)) ::
 (_ok_empty, Gfun(Internal f_ok_empty)) :: (_make, Gfun(Internal f_make)) ::
 (_clear, Gfun(Internal f_clear)) :: (_drop, Gfun(Internal f_drop)) ::
 (_ok_helpers, Gfun(Internal f_ok_helpers)) ::
 (_t_make, Gfun(Internal f_t_make)) :: (_t_drop, Gfun(Internal f_t_drop)) ::
 (_t_init, Gfun(Internal f_t_init)) ::
 (_t_init2, Gfun(Internal f_t_init2)) ::
 (_t_clear, Gfun(Internal f_t_clear)) ::
 (_t_grow, Gfun(Internal f_t_grow)) ::
 (_ok_trusted, Gfun(Internal f_ok_trusted)) ::
 (_w_drop, Gfun(Internal f_w_drop)) ::
 (_w_clear, Gfun(Internal f_w_clear)) :: (_kept, Gvar v_kept) ::
 (_w_keep, Gfun(Internal f_w_keep)) ::
 (_w_init1, Gfun(Internal f_w_init1)) ::
 (_w_init2, Gfun(Internal f_w_init2)) ::
 (_w_init3, Gfun(Internal f_w_init3)) ::
 (_w_after, Gfun(Internal f_w_after)) ::
 (_bad_trusted, Gfun(Internal f_bad_trusted)) ::
 (_bad_fall, Gfun(Internal f_bad_fall)) ::
 (_bad_after, Gfun(Internal f_bad_after)) ::
 (_bad_use, Gfun(Internal f_bad_use)) ::
 (_bad_loop, Gfun(Internal f_bad_loop)) ::
 (_bad_last, Gfun(Internal f_bad_last)) ::
 (_bad_inner, Gfun(Internal f_bad_inner)) ::
 (_leak_case, Gfun(Internal f_leak_case)) ::
 (_leak_none, Gfun(Internal f_leak_none)) ::
 (_leak_fall, Gfun(Internal f_leak_fall)) :: nil).

Definition public_idents : list ident :=
(_leak_fall :: _leak_none :: _leak_case :: _bad_inner :: _bad_last ::
 _bad_loop :: _bad_use :: _bad_after :: _bad_fall :: _bad_trusted ::
 _w_after :: _w_init3 :: _w_init2 :: _w_init1 :: _w_keep :: _kept ::
 _w_clear :: _w_drop :: _ok_trusted :: _t_grow :: _t_clear :: _t_init2 ::
 _t_init :: _t_drop :: _t_make :: _ok_helpers :: _drop :: _clear :: _make ::
 _ok_empty :: _ok_machine :: _ok_nested :: _ok_loop :: _ok_after ::
 _ok_each :: _read_kind :: _puts :: _realloc :: _free :: _malloc ::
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


