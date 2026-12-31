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
  Definition source_file := "some_rounds.c".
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
Definition _buffer : ident := $"buffer".
Definition _copy : ident := $"copy".
Definition _copy_is_lost : ident := $"copy_is_lost".
Definition _d : ident := $"d".
Definition _data : ident := $"data".
Definition _free : ident := $"free".
Definition _i : ident := $"i".
Definition _if_there_is_memory : ident := $"if_there_is_memory".
Definition _inner_loop : ident := $"inner_loop".
Definition _j : ident := $"j".
Definition _local_structure : ident := $"local_structure".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _n : ident := $"n".
Definition _new_memory_first : ident := $"new_memory_first".
Definition _new_memory_lost : ident := $"new_memory_lost".
Definition _old : ident := $"old".
Definition _one_round : ident := $"one_round".
Definition _put_back_and_continue : ident := $"put_back_and_continue".
Definition _read_before_the_loop : ident := $"read_before_the_loop".
Definition _released_always : ident := $"released_always".
Definition _released_and_kept : ident := $"released_and_kept".
Definition _size : ident := $"size".
Definition _stops_without_memory : ident := $"stops_without_memory".
Definition _t : ident := $"t".
Definition _twice : ident := $"twice".
Definition _variable : ident := $"variable".
Definition _variable_continue : ident := $"variable_continue".
Definition _variable_leaks : ident := $"variable_leaks".
Definition _variable_released_always : ident := $"variable_released_always".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.

Definition f_variable := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_d, (tptr tschar)) :: (_t, (tptr tschar)) ::
               (_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 4) tint) :: nil))
    (Sset _d (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Swhile
      (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 0) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'2)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 8) tint) :: nil))
          (Sset _t (Etempvar _t'2 (tptr tvoid))))
        (Ssequence
          (Sifthenelse (Etempvar _t (tptr tschar))
            (Ssequence
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Etempvar _d (tptr tschar)) :: nil))
              (Sset _d (Etempvar _t (tptr tschar))))
            Sskip)
          (Sset _n
            (Ebinop Osub (Etempvar _n tint) (Econst_int (Int.repr 1) tint)
              tint)))))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _d (tptr tschar)) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 1) tint))))))
|}.

Definition f_variable_continue := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_d, (tptr tschar)) :: (_t, (tptr tschar)) ::
               (_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 4) tint) :: nil))
    (Sset _d (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Swhile
      (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 0) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'2)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 8) tint) :: nil))
          (Sset _t (Etempvar _t'2 (tptr tvoid))))
        (Ssequence
          (Sset _n
            (Ebinop Osub (Etempvar _n tint) (Econst_int (Int.repr 1) tint)
              tint))
          (Ssequence
            (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
              Scontinue
              Sskip)
            (Ssequence
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Etempvar _d (tptr tschar)) :: nil))
              (Sset _d (Etempvar _t (tptr tschar))))))))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _d (tptr tschar)) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 1) tint))))))
|}.

Definition f_local_structure := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := ((_old, (tptr tschar)) :: (_t, (tptr tschar)) ::
               (_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 4) tint) :: nil))
    (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Swhile
      (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 0) tint) tint)
      (Ssequence
        (Sset _old
          (Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar)))
        (Ssequence
          (Ssequence
            (Scall (Some _t'2)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default))
              ((Econst_int (Int.repr 8) tint) :: nil))
            (Sset _t (Etempvar _t'2 (tptr tvoid))))
          (Ssequence
            (Sifthenelse (Etempvar _t (tptr tschar))
              (Ssequence
                (Sassign
                  (Efield (Evar _b (Tstruct _buffer noattr)) _data
                    (tptr tschar)) (Etempvar _t (tptr tschar)))
                (Scall None
                  (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                cc_default))
                  ((Etempvar _old (tptr tschar)) :: nil)))
              Sskip)
            (Sset _n
              (Ebinop Osub (Etempvar _n tint) (Econst_int (Int.repr 1) tint)
                tint))))))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar)) ::
         nil))
      (Sreturn (Some (Econst_int (Int.repr 1) tint))))))
|}.

Definition f_if_there_is_memory := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_old, (tptr tschar)) :: (_t, (tptr tschar)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Swhile
    (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 0) tint) tint)
    (Ssequence
      (Sset _old
        (Efield
          (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
            (Tstruct _buffer noattr)) _data (tptr tschar)))
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 8) tint) :: nil))
          (Sset _t (Etempvar _t'1 (tptr tvoid))))
        (Ssequence
          (Sifthenelse (Etempvar _t (tptr tschar))
            (Ssequence
              (Sassign
                (Efield
                  (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                    (Tstruct _buffer noattr)) _data (tptr tschar))
                (Etempvar _t (tptr tschar)))
              (Ssequence
                (Sassign
                  (Ederef
                    (Ebinop Oadd
                      (Efield
                        (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                          (Tstruct _buffer noattr)) _data (tptr tschar))
                      (Econst_int (Int.repr 0) tint) (tptr tschar)) tschar)
                  (Econst_int (Int.repr 0) tint))
                (Scall None
                  (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                cc_default))
                  ((Etempvar _old (tptr tschar)) :: nil))))
            Sskip)
          (Sset _n
            (Ebinop Osub (Etempvar _n tint) (Econst_int (Int.repr 1) tint)
              tint))))))
  (Sreturn (Some (Econst_int (Int.repr 1) tint))))
|}.

Definition f_put_back_and_continue := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_old, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Swhile
    (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 0) tint) tint)
    (Ssequence
      (Sset _old
        (Efield
          (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
            (Tstruct _buffer noattr)) _data (tptr tschar)))
      (Ssequence
        (Sset _n
          (Ebinop Osub (Etempvar _n tint) (Econst_int (Int.repr 1) tint)
            tint))
        (Ssequence
          (Ssequence
            (Scall (Some _t'1)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default))
              ((Econst_int (Int.repr 8) tint) :: nil))
            (Sassign
              (Efield
                (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                  (Tstruct _buffer noattr)) _data (tptr tschar))
              (Etempvar _t'1 (tptr tvoid))))
          (Ssequence
            (Sifthenelse (Eunop Onotbool
                           (Efield
                             (Ederef
                               (Etempvar _b (tptr (Tstruct _buffer noattr)))
                               (Tstruct _buffer noattr)) _data (tptr tschar))
                           tint)
              (Ssequence
                (Sassign
                  (Efield
                    (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                      (Tstruct _buffer noattr)) _data (tptr tschar))
                  (Etempvar _old (tptr tschar)))
                Scontinue)
              Sskip)
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _old (tptr tschar)) :: nil)))))))
  (Sreturn (Some (Econst_int (Int.repr 1) tint))))
|}.

Definition f_new_memory_first := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_old, (tptr tschar)) :: (_t, (tptr tschar)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Swhile
    (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 0) tint) tint)
    (Ssequence
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 8) tint) :: nil))
        (Sset _t (Etempvar _t'1 (tptr tvoid))))
      (Ssequence
        (Sset _n
          (Ebinop Osub (Etempvar _n tint) (Econst_int (Int.repr 1) tint)
            tint))
        (Ssequence
          (Sifthenelse (Eunop Onotbool (Etempvar _t (tptr tschar)) tint)
            Scontinue
            Sskip)
          (Ssequence
            (Sset _old
              (Efield
                (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                  (Tstruct _buffer noattr)) _data (tptr tschar)))
            (Ssequence
              (Sassign
                (Efield
                  (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                    (Tstruct _buffer noattr)) _data (tptr tschar))
                (Etempvar _t (tptr tschar)))
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Etempvar _old (tptr tschar)) :: nil))))))))
  (Sreturn (Some (Econst_int (Int.repr 1) tint))))
|}.

Definition f_one_round := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_old, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Swhile
    (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 0) tint) tint)
    (Ssequence
      (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                     (Econst_int (Int.repr 3) tint) tint)
        (Ssequence
          (Sset _old
            (Efield
              (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                (Tstruct _buffer noattr)) _data (tptr tschar)))
          (Ssequence
            (Ssequence
              (Scall (Some _t'1)
                (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                                cc_default))
                ((Econst_int (Int.repr 8) tint) :: nil))
              (Sassign
                (Efield
                  (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                    (Tstruct _buffer noattr)) _data (tptr tschar))
                (Etempvar _t'1 (tptr tvoid))))
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _old (tptr tschar)) :: nil))))
        Sskip)
      (Sset _n
        (Ebinop Osub (Etempvar _n tint) (Econst_int (Int.repr 1) tint) tint))))
  (Sreturn (Some (Econst_int (Int.repr 1) tint))))
|}.

Definition f_stops_without_memory := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_old, (tptr tschar)) :: (_t, (tptr tschar)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Swhile
    (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 0) tint) tint)
    (Ssequence
      (Sset _old
        (Efield
          (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
            (Tstruct _buffer noattr)) _data (tptr tschar)))
      (Ssequence
        (Sifthenelse (Eunop Onotbool (Etempvar _old (tptr tschar)) tint)
          (Sreturn (Some (Econst_int (Int.repr 0) tint)))
          Sskip)
        (Ssequence
          (Ssequence
            (Scall (Some _t'1)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default))
              ((Econst_int (Int.repr 8) tint) :: nil))
            (Sset _t (Etempvar _t'1 (tptr tvoid))))
          (Ssequence
            (Sifthenelse (Etempvar _t (tptr tschar))
              (Ssequence
                (Sassign
                  (Efield
                    (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                      (Tstruct _buffer noattr)) _data (tptr tschar))
                  (Etempvar _t (tptr tschar)))
                (Scall None
                  (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                cc_default))
                  ((Etempvar _old (tptr tschar)) :: nil)))
              Sskip)
            (Sset _n
              (Ebinop Osub (Etempvar _n tint) (Econst_int (Int.repr 1) tint)
                tint)))))))
  (Sreturn (Some (Econst_int (Int.repr 1) tint))))
|}.

Definition f_inner_loop := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_i, tint) :: (_j, tint) :: (_t, (tptr tschar)) ::
               (_old, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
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
          (Sset _j (Econst_int (Int.repr 0) tint))
          (Sloop
            (Ssequence
              (Sifthenelse (Ebinop Olt (Etempvar _j tint) (Etempvar _i tint)
                             tint)
                Sskip
                Sbreak)
              (Ssequence
                (Ssequence
                  (Scall (Some _t'1)
                    (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                                    cc_default))
                    ((Econst_int (Int.repr 8) tint) :: nil))
                  (Sset _t (Etempvar _t'1 (tptr tvoid))))
                (Sifthenelse (Etempvar _t (tptr tschar))
                  (Ssequence
                    (Sset _old
                      (Efield
                        (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                          (Tstruct _buffer noattr)) _data (tptr tschar)))
                    (Ssequence
                      (Sassign
                        (Efield
                          (Ederef
                            (Etempvar _b (tptr (Tstruct _buffer noattr)))
                            (Tstruct _buffer noattr)) _data (tptr tschar))
                        (Etempvar _t (tptr tschar)))
                      (Scall None
                        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                      cc_default))
                        ((Etempvar _old (tptr tschar)) :: nil))))
                  Sskip)))
            (Sset _j
              (Ebinop Oadd (Etempvar _j tint) (Econst_int (Int.repr 1) tint)
                tint)))))
      (Sset _i
        (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint) tint))))
  (Sreturn (Some (Econst_int (Int.repr 1) tint))))
|}.

Definition f_twice := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_old, (tptr tschar)) :: (_t, (tptr tschar)) ::
               (_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _old
    (Efield
      (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
        (Tstruct _buffer noattr)) _data (tptr tschar)))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Econst_int (Int.repr 8) tint) :: nil))
      (Sset _t (Etempvar _t'1 (tptr tvoid))))
    (Ssequence
      (Sifthenelse (Etempvar _t (tptr tschar))
        (Ssequence
          (Sassign
            (Efield
              (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                (Tstruct _buffer noattr)) _data (tptr tschar))
            (Etempvar _t (tptr tschar)))
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _old (tptr tschar)) :: nil)))
        Sskip)
      (Ssequence
        (Sset _old
          (Efield
            (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
              (Tstruct _buffer noattr)) _data (tptr tschar)))
        (Ssequence
          (Ssequence
            (Scall (Some _t'2)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default))
              ((Econst_int (Int.repr 16) tint) :: nil))
            (Sset _t (Etempvar _t'2 (tptr tvoid))))
          (Ssequence
            (Sifthenelse (Etempvar _t (tptr tschar))
              (Ssequence
                (Sassign
                  (Efield
                    (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                      (Tstruct _buffer noattr)) _data (tptr tschar))
                  (Etempvar _t (tptr tschar)))
                (Scall None
                  (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                cc_default))
                  ((Etempvar _old (tptr tschar)) :: nil)))
              Sskip)
            (Sreturn (Some (Econst_int (Int.repr 1) tint)))))))))
|}.

Definition f_variable_released_always := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_d, (tptr tschar)) :: (_t, (tptr tschar)) ::
               (_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 4) tint) :: nil))
    (Sset _d (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Swhile
      (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 0) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'2)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 8) tint) :: nil))
          (Sset _t (Etempvar _t'2 (tptr tvoid))))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Etempvar _d (tptr tschar)) :: nil))
          (Ssequence
            (Sifthenelse (Etempvar _t (tptr tschar))
              (Sset _d (Etempvar _t (tptr tschar)))
              Sskip)
            (Sset _n
              (Ebinop Osub (Etempvar _n tint) (Econst_int (Int.repr 1) tint)
                tint))))))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _d (tptr tschar)) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 1) tint))))))
|}.

Definition f_variable_leaks := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_d, (tptr tschar)) :: (_t, (tptr tschar)) ::
               (_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 4) tint) :: nil))
    (Sset _d (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Swhile
      (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 0) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'2)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 8) tint) :: nil))
          (Sset _t (Etempvar _t'2 (tptr tvoid))))
        (Ssequence
          (Sifthenelse (Etempvar _t (tptr tschar))
            (Sset _d (Etempvar _t (tptr tschar)))
            Sskip)
          (Sset _n
            (Ebinop Osub (Etempvar _n tint) (Econst_int (Int.repr 1) tint)
              tint)))))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Etempvar _d (tptr tschar)) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 1) tint))))))
|}.

Definition f_released_always := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_old, (tptr tschar)) :: (_t, (tptr tschar)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Swhile
    (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 0) tint) tint)
    (Ssequence
      (Sset _old
        (Efield
          (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
            (Tstruct _buffer noattr)) _data (tptr tschar)))
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 8) tint) :: nil))
          (Sset _t (Etempvar _t'1 (tptr tvoid))))
        (Ssequence
          (Sifthenelse (Etempvar _t (tptr tschar))
            (Sassign
              (Efield
                (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                  (Tstruct _buffer noattr)) _data (tptr tschar))
              (Etempvar _t (tptr tschar)))
            Sskip)
          (Ssequence
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Etempvar _old (tptr tschar)) :: nil))
            (Sset _n
              (Ebinop Osub (Etempvar _n tint) (Econst_int (Int.repr 1) tint)
                tint)))))))
  (Sreturn (Some (Econst_int (Int.repr 1) tint))))
|}.

Definition f_released_and_kept := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_old, (tptr tschar)) :: (_t, (tptr tschar)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Swhile
    (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 0) tint) tint)
    (Ssequence
      (Sset _old
        (Efield
          (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
            (Tstruct _buffer noattr)) _data (tptr tschar)))
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 8) tint) :: nil))
          (Sset _t (Etempvar _t'1 (tptr tvoid))))
        (Ssequence
          (Sifthenelse (Etempvar _t (tptr tschar))
            (Ssequence
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Etempvar _old (tptr tschar)) :: nil))
              (Sifthenelse (Ebinop One (Etempvar _n tint)
                             (Econst_int (Int.repr 3) tint) tint)
                (Sassign
                  (Efield
                    (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                      (Tstruct _buffer noattr)) _data (tptr tschar))
                  (Etempvar _t (tptr tschar)))
                Sskip))
            Sskip)
          (Sset _n
            (Ebinop Osub (Etempvar _n tint) (Econst_int (Int.repr 1) tint)
              tint))))))
  (Sreturn (Some (Econst_int (Int.repr 1) tint))))
|}.

Definition f_read_before_the_loop := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_old, (tptr tschar)) :: (_t, (tptr tschar)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sset _old
    (Efield
      (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
        (Tstruct _buffer noattr)) _data (tptr tschar)))
  (Ssequence
    (Swhile
      (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 0) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Econst_int (Int.repr 8) tint) :: nil))
          (Sset _t (Etempvar _t'1 (tptr tvoid))))
        (Ssequence
          (Sifthenelse (Etempvar _t (tptr tschar))
            (Ssequence
              (Sassign
                (Efield
                  (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                    (Tstruct _buffer noattr)) _data (tptr tschar))
                (Etempvar _t (tptr tschar)))
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Etempvar _old (tptr tschar)) :: nil)))
            Sskip)
          (Sset _n
            (Ebinop Osub (Etempvar _n tint) (Econst_int (Int.repr 1) tint)
              tint)))))
    (Sreturn (Some (Econst_int (Int.repr 1) tint)))))
|}.

Definition f_new_memory_lost := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_old, (tptr tschar)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Swhile
    (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 0) tint) tint)
    (Ssequence
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Econst_int (Int.repr 8) tint) :: nil))
        (Sset _t (Etempvar _t'1 (tptr tvoid))))
      (Ssequence
        (Sifthenelse (Ebinop Oeq (Etempvar _n tint)
                       (Econst_int (Int.repr 3) tint) tint)
          (Ssequence
            (Sset _old
              (Efield
                (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                  (Tstruct _buffer noattr)) _data (tptr tschar)))
            (Ssequence
              (Sassign
                (Efield
                  (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                    (Tstruct _buffer noattr)) _data (tptr tschar))
                (Etempvar _t (tptr tschar)))
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Etempvar _old (tptr tschar)) :: nil))))
          Sskip)
        (Sset _n
          (Ebinop Osub (Etempvar _n tint) (Econst_int (Int.repr 1) tint)
            tint)))))
  (Sreturn (Some (Econst_int (Int.repr 1) tint))))
|}.

Definition f_copy_is_lost := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t, (tptr tschar)) :: (_old, (tptr tschar)) ::
               (_copy, (tptr tschar)) :: (_t'2, (tptr tvoid)) ::
               (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Econst_int (Int.repr 8) tint) :: nil))
    (Sset _t (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sset _old
      (Efield
        (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
          (Tstruct _buffer noattr)) _data (tptr tschar)))
    (Ssequence
      (Sassign
        (Efield
          (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
            (Tstruct _buffer noattr)) _data (tptr tschar))
        (Etempvar _t (tptr tschar)))
      (Ssequence
        (Sset _copy
          (Efield
            (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
              (Tstruct _buffer noattr)) _data (tptr tschar)))
        (Ssequence
          (Ssequence
            (Scall (Some _t'2)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default))
              ((Econst_int (Int.repr 8) tint) :: nil))
            (Sassign
              (Efield
                (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                  (Tstruct _buffer noattr)) _data (tptr tschar))
              (Etempvar _t'2 (tptr tvoid))))
          (Ssequence
            (Sset _copy (Ecast (Econst_int (Int.repr 0) tint) (tptr tschar)))
            (Ssequence
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Etempvar _old (tptr tschar)) :: nil))
              (Sreturn (Some (Econst_int (Int.repr 1) tint))))))))))
|}.

Definition composites : list composite_definition :=
(Composite _buffer Struct
   (Member_plain _data (tptr tschar) :: Member_plain _size tint :: nil)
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
 (_variable, Gfun(Internal f_variable)) ::
 (_variable_continue, Gfun(Internal f_variable_continue)) ::
 (_local_structure, Gfun(Internal f_local_structure)) ::
 (_if_there_is_memory, Gfun(Internal f_if_there_is_memory)) ::
 (_put_back_and_continue, Gfun(Internal f_put_back_and_continue)) ::
 (_new_memory_first, Gfun(Internal f_new_memory_first)) ::
 (_one_round, Gfun(Internal f_one_round)) ::
 (_stops_without_memory, Gfun(Internal f_stops_without_memory)) ::
 (_inner_loop, Gfun(Internal f_inner_loop)) ::
 (_twice, Gfun(Internal f_twice)) ::
 (_variable_released_always, Gfun(Internal f_variable_released_always)) ::
 (_variable_leaks, Gfun(Internal f_variable_leaks)) ::
 (_released_always, Gfun(Internal f_released_always)) ::
 (_released_and_kept, Gfun(Internal f_released_and_kept)) ::
 (_read_before_the_loop, Gfun(Internal f_read_before_the_loop)) ::
 (_new_memory_lost, Gfun(Internal f_new_memory_lost)) ::
 (_copy_is_lost, Gfun(Internal f_copy_is_lost)) :: nil).

Definition public_idents : list ident :=
(_copy_is_lost :: _new_memory_lost :: _read_before_the_loop ::
 _released_and_kept :: _released_always :: _variable_leaks ::
 _variable_released_always :: _twice :: _inner_loop ::
 _stops_without_memory :: _one_round :: _new_memory_first ::
 _put_back_and_continue :: _if_there_is_memory :: _local_structure ::
 _variable_continue :: _variable :: _free :: _malloc :: ___builtin_debug ::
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


