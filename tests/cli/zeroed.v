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
  Definition source_file := "zeroed.c".
  Definition normalized := false.
End Info.

Definition __104 : ident := $"_104".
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
Definition _b : ident := $"b".
Definition _bad_after : ident := $"bad_after".
Definition _bad_copy : ident := $"bad_copy".
Definition _bad_drop : ident := $"bad_drop".
Definition _bad_end : ident := $"bad_end".
Definition _bad_flag : ident := $"bad_flag".
Definition _bad_kept : ident := $"bad_kept".
Definition _bad_maybe : ident := $"bad_maybe".
Definition _bad_other : ident := $"bad_other".
Definition _bad_room : ident := $"bad_room".
Definition _bad_twice : ident := $"bad_twice".
Definition _bad_view : ident := $"bad_view".
Definition _c : ident := $"c".
Definition _clear : ident := $"clear".
Definition _close_view : ident := $"close_view".
Definition _d : ident := $"d".
Definition _drop : ident := $"drop".
Definition _end : ident := $"end".
Definition _free : ident := $"free".
Definition _grow : ident := $"grow".
Definition _h : ident := $"h".
Definition _i : ident := $"i".
Definition _in : ident := $"in".
Definition _init : ident := $"init".
Definition _late_eight : ident := $"late_eight".
Definition _late_part : ident := $"late_part".
Definition _leak_flag : ident := $"leak_flag".
Definition _leak_init : ident := $"leak_init".
Definition _leak_never : ident := $"leak_never".
Definition _leak_other : ident := $"leak_other".
Definition _leak_over : ident := $"leak_over".
Definition _leak_room : ident := $"leak_room".
Definition _leak_view : ident := $"leak_view".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _memset : ident := $"memset".
Definition _mine : ident := $"mine".
Definition _n : ident := $"n".
Definition _o : ident := $"o".
Definition _ok_again : ident := $"ok_again".
Definition _ok_all : ident := $"ok_all".
Definition _ok_bit : ident := $"ok_bit".
Definition _ok_bool : ident := $"ok_bool".
Definition _ok_both : ident := $"ok_both".
Definition _ok_clear : ident := $"ok_clear".
Definition _ok_end : ident := $"ok_end".
Definition _ok_error : ident := $"ok_error".
Definition _ok_first : ident := $"ok_first".
Definition _ok_flag : ident := $"ok_flag".
Definition _ok_grow : ident := $"ok_grow".
Definition _ok_inner : ident := $"ok_inner".
Definition _ok_loop : ident := $"ok_loop".
Definition _ok_null : ident := $"ok_null".
Definition _ok_own_room : ident := $"ok_own_room".
Definition _ok_owns : ident := $"ok_owns".
Definition _ok_reset : ident := $"ok_reset".
Definition _ok_room : ident := $"ok_room".
Definition _ok_size : ident := $"ok_size".
Definition _ok_small : ident := $"ok_small".
Definition _ok_some : ident := $"ok_some".
Definition _ok_switch : ident := $"ok_switch".
Definition _ok_two : ident := $"ok_two".
Definition _ok_view : ident := $"ok_view".
Definition _open_view : ident := $"open_view".
Definition _out : ident := $"out".
Definition _own : ident := $"own".
Definition _owns : ident := $"owns".
Definition _p : ident := $"p".
Definition _pair : ident := $"pair".
Definition _q : ident := $"q".
Definition _r : ident := $"r".
Definition _room : ident := $"room".
Definition _s : ident := $"s".
Definition _size : ident := $"size".
Definition _small : ident := $"small".
Definition _text : ident := $"text".
Definition _v : ident := $"v".
Definition _view : ident := $"view".
Definition _t'1 : ident := 128%positive.
Definition _t'10 : ident := 137%positive.
Definition _t'11 : ident := 138%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.
Definition _t'4 : ident := 131%positive.
Definition _t'5 : ident := 132%positive.
Definition _t'6 : ident := 133%positive.
Definition _t'7 : ident := 134%positive.
Definition _t'8 : ident := 135%positive.
Definition _t'9 : ident := 136%positive.

Definition f_ok_first := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _pair noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                    (tptr tvoid) cc_default))
    ((Eaddrof (Evar _h (Tstruct _pair noattr)) (tptr (Tstruct _pair noattr))) ::
     (Econst_int (Int.repr 0) tint) ::
     (Esizeof (Tstruct _pair noattr) tulong) :: nil))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Etempvar _n tulong) :: nil))
      (Sassign (Efield (Evar _h (Tstruct _pair noattr)) _a (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield (Evar _h (Tstruct _pair noattr)) _a (tptr tschar)) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_ok_both := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _pair noattr)) :: nil);
  fn_temps := ((_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                    (tptr tvoid) cc_default))
    ((Eaddrof (Evar _h (Tstruct _pair noattr)) (tptr (Tstruct _pair noattr))) ::
     (Econst_int (Int.repr 0) tint) ::
     (Esizeof (Tstruct _pair noattr) tulong) :: nil))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Etempvar _n tulong) :: nil))
      (Sassign (Efield (Evar _h (Tstruct _pair noattr)) _a (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    (Ssequence
      (Sifthenelse (Efield (Evar _h (Tstruct _pair noattr)) _a (tptr tschar))
        (Ssequence
          (Scall (Some _t'2)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Etempvar _n tulong) :: nil))
          (Sassign (Efield (Evar _h (Tstruct _pair noattr)) _b (tptr tschar))
            (Etempvar _t'2 (tptr tvoid))))
        Sskip)
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield (Evar _h (Tstruct _pair noattr)) _b (tptr tschar)) :: nil))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _pair noattr)) _a (tptr tschar)) ::
             nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_ok_some := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _pair noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                    (tptr tvoid) cc_default))
    ((Eaddrof (Evar _h (Tstruct _pair noattr)) (tptr (Tstruct _pair noattr))) ::
     (Econst_int (Int.repr 0) tint) ::
     (Esizeof (Tstruct _pair noattr) tulong) :: nil))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Etempvar _n tulong) :: nil))
        (Sassign (Efield (Evar _h (Tstruct _pair noattr)) _a (tptr tschar))
          (Etempvar _t'1 (tptr tvoid))))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield (Evar _h (Tstruct _pair noattr)) _a (tptr tschar)) :: nil))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield (Evar _h (Tstruct _pair noattr)) _b (tptr tschar)) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_ok_error := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _pair noattr)) :: nil);
  fn_temps := ((_r, tint) :: (_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) ::
               nil);
  fn_body :=
(Ssequence
  (Sset _r (Econst_int (Int.repr 1) tint))
  (Ssequence
    (Scall None
      (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                      (tptr tvoid) cc_default))
      ((Eaddrof (Evar _h (Tstruct _pair noattr))
         (tptr (Tstruct _pair noattr))) :: (Econst_int (Int.repr 0) tint) ::
       (Esizeof (Tstruct _pair noattr) tulong) :: nil))
    (Ssequence
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Etempvar _n tulong) :: nil))
        (Sassign (Efield (Evar _h (Tstruct _pair noattr)) _a (tptr tschar))
          (Etempvar _t'1 (tptr tvoid))))
      (Ssequence
        (Sifthenelse (Eunop Onotbool
                       (Efield (Evar _h (Tstruct _pair noattr)) _a
                         (tptr tschar)) tint)
          (Sgoto _out)
          Sskip)
        (Ssequence
          (Ssequence
            (Scall (Some _t'2)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default)) ((Etempvar _n tulong) :: nil))
            (Sassign
              (Efield (Evar _h (Tstruct _pair noattr)) _b (tptr tschar))
              (Etempvar _t'2 (tptr tvoid))))
          (Ssequence
            (Sifthenelse (Eunop Onotbool
                           (Efield (Evar _h (Tstruct _pair noattr)) _b
                             (tptr tschar)) tint)
              (Sgoto _out)
              Sskip)
            (Ssequence
              (Sset _r (Econst_int (Int.repr 0) tint))
              (Ssequence
                (Slabel _out
                  (Scall None
                    (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                  cc_default))
                    ((Efield (Evar _h (Tstruct _pair noattr)) _a
                       (tptr tschar)) :: nil)))
                (Ssequence
                  (Scall None
                    (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                                  cc_default))
                    ((Efield (Evar _h (Tstruct _pair noattr)) _b
                       (tptr tschar)) :: nil))
                  (Sreturn (Some (Etempvar _r tint))))))))))))
|}.

Definition f_ok_again := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _pair noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Etempvar _n tulong) :: nil))
    (Sassign (Efield (Evar _h (Tstruct _pair noattr)) _a (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield (Evar _h (Tstruct _pair noattr)) _a (tptr tschar)) :: nil))
    (Ssequence
      (Scall None
        (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                        (tptr tvoid) cc_default))
        ((Eaddrof (Evar _h (Tstruct _pair noattr))
           (tptr (Tstruct _pair noattr))) ::
         (Econst_int (Int.repr 0) tint) ::
         (Esizeof (Tstruct _pair noattr) tulong) :: nil))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield (Evar _h (Tstruct _pair noattr)) _a (tptr tschar)) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_ok_loop := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_h, (Tstruct _pair noattr)) :: nil);
  fn_temps := ((_i, tint) :: (_t'1, (tptr tvoid)) :: nil);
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
          (Scall None
            (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                            (tptr tvoid) cc_default))
            ((Eaddrof (Evar _h (Tstruct _pair noattr))
               (tptr (Tstruct _pair noattr))) ::
             (Econst_int (Int.repr 0) tint) ::
             (Esizeof (Tstruct _pair noattr) tulong) :: nil))
          (Ssequence
            (Ssequence
              (Scall (Some _t'1)
                (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                                cc_default))
                ((Econst_int (Int.repr 8) tint) :: nil))
              (Sassign
                (Efield (Evar _h (Tstruct _pair noattr)) _a (tptr tschar))
                (Etempvar _t'1 (tptr tvoid))))
            (Ssequence
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Efield (Evar _h (Tstruct _pair noattr)) _a (tptr tschar)) ::
                 nil))
              (Scall None
                (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid
                              cc_default))
                ((Efield (Evar _h (Tstruct _pair noattr)) _b (tptr tschar)) ::
                 nil))))))
      (Sset _i
        (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint) tint))))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition f_ok_room := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _text noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                    (tptr tvoid) cc_default))
    ((Eaddrof (Evar _h (Tstruct _text noattr)) (tptr (Tstruct _text noattr))) ::
     (Econst_int (Int.repr 0) tint) ::
     (Esizeof (Tstruct _text noattr) tulong) :: nil))
  (Ssequence
    (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
      (Efield (Evar _h (Tstruct _text noattr)) _room (tarray tschar 16)))
    (Ssequence
      (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                     (Econst_int (Int.repr 16) tint) tint)
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Etempvar _n tulong) :: nil))
          (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
            (Etempvar _t'1 (tptr tvoid))))
        Sskip)
      (Ssequence
        (Sifthenelse (Ebinop One
                       (Efield (Evar _h (Tstruct _text noattr)) _d
                         (tptr tschar))
                       (Efield (Evar _h (Tstruct _text noattr)) _room
                         (tarray tschar 16)) tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar)) ::
             nil))
          Sskip)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_ok_null := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _text noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                    (tptr tvoid) cc_default))
    ((Eaddrof (Evar _h (Tstruct _text noattr)) (tptr (Tstruct _text noattr))) ::
     (Econst_int (Int.repr 0) tint) ::
     (Esizeof (Tstruct _text noattr) tulong) :: nil))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                   (Econst_int (Int.repr 16) tint) tint)
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Etempvar _n tulong) :: nil))
        (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
          (Etempvar _t'1 (tptr tvoid))))
      (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                     (Econst_int (Int.repr 2) tint) tint)
        (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
          (Efield (Evar _h (Tstruct _text noattr)) _room (tarray tschar 16)))
        Sskip))
    (Ssequence
      (Sifthenelse (Ebinop One
                     (Efield (Evar _h (Tstruct _text noattr)) _d
                       (tptr tschar))
                     (Efield (Evar _h (Tstruct _text noattr)) _room
                       (tarray tschar 16)) tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar)) :: nil))
        Sskip)
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_ok_flag := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _pair noattr)) :: nil);
  fn_temps := ((_p, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                    (tptr tvoid) cc_default))
    ((Eaddrof (Evar _h (Tstruct _pair noattr)) (tptr (Tstruct _pair noattr))) ::
     (Econst_int (Int.repr 0) tint) ::
     (Esizeof (Tstruct _pair noattr) tulong) :: nil))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Ssequence
          (Scall (Some _t'1)
            (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
            ((Etempvar _n tulong) :: nil))
          (Sset _p (Etempvar _t'1 (tptr tvoid))))
        (Sassign (Efield (Evar _h (Tstruct _pair noattr)) _n tint)
          (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Ssequence
      (Sifthenelse (Efield (Evar _h (Tstruct _pair noattr)) _n tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Etempvar _p (tptr tschar)) :: nil))
        Sskip)
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_ok_owns := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: (_b, (tptr tschar)) :: nil);
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                    (tptr tvoid) cc_default))
    ((Eaddrof (Evar _h (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     (Econst_int (Int.repr 0) tint) ::
     (Esizeof (Tstruct _view noattr) tulong) :: nil))
  (Ssequence
    (Sassign (Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar))
      (Etempvar _b (tptr tschar)))
    (Ssequence
      (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                     (Econst_int (Int.repr 2) tint) tint)
        (Ssequence
          (Ssequence
            (Scall (Some _t'1)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default)) ((Etempvar _n tulong) :: nil))
            (Sassign
              (Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar))
              (Etempvar _t'1 (tptr tvoid))))
          (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
            (Econst_int (Int.repr 1) tint)))
        Sskip)
      (Ssequence
        (Sifthenelse (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar)) ::
             nil))
          Sskip)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_ok_bool := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: (_b, (tptr tschar)) :: nil);
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                    (tptr tvoid) cc_default))
    ((Eaddrof (Evar _h (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     (Econst_int (Int.repr 0) tint) ::
     (Esizeof (Tstruct _view noattr) tulong) :: nil))
  (Ssequence
    (Sassign (Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar))
      (Etempvar _b (tptr tschar)))
    (Ssequence
      (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                     (Econst_int (Int.repr 2) tint) tint)
        (Ssequence
          (Ssequence
            (Scall (Some _t'1)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default)) ((Etempvar _n tulong) :: nil))
            (Sassign
              (Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar))
              (Etempvar _t'1 (tptr tvoid))))
          (Sassign (Efield (Evar _h (Tstruct _view noattr)) _own tbool)
            (Econst_int (Int.repr 1) tint)))
        Sskip)
      (Ssequence
        (Sifthenelse (Efield (Evar _h (Tstruct _view noattr)) _own tbool)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar)) ::
             nil))
          Sskip)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_ok_bit := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: (_b, (tptr tschar)) :: nil);
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                    (tptr tvoid) cc_default))
    ((Eaddrof (Evar _h (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     (Econst_int (Int.repr 0) tint) ::
     (Esizeof (Tstruct _view noattr) tulong) :: nil))
  (Ssequence
    (Sassign (Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar))
      (Etempvar _b (tptr tschar)))
    (Ssequence
      (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                     (Econst_int (Int.repr 2) tint) tint)
        (Ssequence
          (Ssequence
            (Scall (Some _t'1)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default)) ((Etempvar _n tulong) :: nil))
            (Sassign
              (Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar))
              (Etempvar _t'1 (tptr tvoid))))
          (Sassign (Efield (Evar _h (Tstruct _view noattr)) _mine tint)
            (Econst_int (Int.repr 1) tint)))
        Sskip)
      (Ssequence
        (Sifthenelse (Efield (Evar _h (Tstruct _view noattr)) _mine tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar)) ::
             nil))
          Sskip)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_ok_small := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: (_b, (tptr tschar)) :: nil);
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                    (tptr tvoid) cc_default))
    ((Eaddrof (Evar _h (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     (Econst_int (Int.repr 0) tint) ::
     (Esizeof (Tstruct _view noattr) tulong) :: nil))
  (Ssequence
    (Sassign (Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar))
      (Etempvar _b (tptr tschar)))
    (Ssequence
      (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                     (Econst_int (Int.repr 2) tint) tint)
        (Ssequence
          (Ssequence
            (Scall (Some _t'1)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default)) ((Etempvar _n tulong) :: nil))
            (Sassign
              (Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar))
              (Etempvar _t'1 (tptr tvoid))))
          (Sassign (Efield (Evar _h (Tstruct _view noattr)) _small tint)
            (Eunop Oneg (Econst_int (Int.repr 2) tint) tint)))
        Sskip)
      (Ssequence
        (Sifthenelse (Ebinop Olt
                       (Efield (Evar _h (Tstruct _view noattr)) _small tint)
                       (Econst_int (Int.repr 0) tint) tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar)) ::
             nil))
          Sskip)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_ok_size := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: (_b, (tptr tschar)) :: nil);
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                    (tptr tvoid) cc_default))
    ((Eaddrof (Evar _h (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     (Econst_int (Int.repr 0) tint) ::
     (Esizeof (Tstruct _view noattr) tulong) :: nil))
  (Ssequence
    (Sassign (Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar))
      (Etempvar _b (tptr tschar)))
    (Ssequence
      (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                     (Econst_int (Int.repr 2) tint) tint)
        (Ssequence
          (Ssequence
            (Scall (Some _t'1)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default)) ((Etempvar _n tulong) :: nil))
            (Sassign
              (Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar))
              (Etempvar _t'1 (tptr tvoid))))
          (Sassign (Efield (Evar _h (Tstruct _view noattr)) _size tulong)
            (Econst_int (Int.repr 8) tint)))
        Sskip)
      (Ssequence
        (Sifthenelse (Ebinop One
                       (Efield (Evar _h (Tstruct _view noattr)) _size tulong)
                       (Econst_int (Int.repr 0) tint) tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar)) ::
             nil))
          Sskip)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_ok_inner := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: (_b, (tptr tschar)) :: nil);
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                    (tptr tvoid) cc_default))
    ((Eaddrof (Evar _h (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     (Econst_int (Int.repr 0) tint) ::
     (Esizeof (Tstruct _view noattr) tulong) :: nil))
  (Ssequence
    (Sassign (Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar))
      (Etempvar _b (tptr tschar)))
    (Ssequence
      (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                     (Econst_int (Int.repr 2) tint) tint)
        (Ssequence
          (Ssequence
            (Scall (Some _t'1)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default)) ((Etempvar _n tulong) :: nil))
            (Sassign
              (Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar))
              (Etempvar _t'1 (tptr tvoid))))
          (Sassign
            (Efield
              (Efield (Evar _h (Tstruct _view noattr)) _in
                (Tstruct __104 noattr)) _o tint)
            (Econst_int (Int.repr 1) tint)))
        Sskip)
      (Ssequence
        (Sifthenelse (Efield
                       (Efield (Evar _h (Tstruct _view noattr)) _in
                         (Tstruct __104 noattr)) _o tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar)) ::
             nil))
          Sskip)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_ok_own_room := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                    (tptr tvoid) cc_default))
    ((Eaddrof (Evar _h (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     (Econst_int (Int.repr 0) tint) ::
     (Esizeof (Tstruct _view noattr) tulong) :: nil))
  (Ssequence
    (Sassign (Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar))
      (Efield (Evar _h (Tstruct _view noattr)) _room (tarray tschar 8)))
    (Ssequence
      (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                     (Econst_int (Int.repr 8) tint) tint)
        (Ssequence
          (Ssequence
            (Scall (Some _t'1)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default)) ((Etempvar _n tulong) :: nil))
            (Sassign
              (Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar))
              (Etempvar _t'1 (tptr tvoid))))
          (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
            (Econst_int (Int.repr 1) tint)))
        Sskip)
      (Ssequence
        (Sifthenelse (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar)) ::
             nil))
          Sskip)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_ok_reset := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Etempvar _n tulong) :: nil))
    (Sassign (Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
      (Econst_int (Int.repr 1) tint))
    (Ssequence
      (Sifthenelse (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar)) :: nil))
        Sskip)
      (Ssequence
        (Scall None
          (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                          (tptr tvoid) cc_default))
          ((Eaddrof (Evar _h (Tstruct _view noattr))
             (tptr (Tstruct _view noattr))) ::
           (Econst_int (Int.repr 0) tint) ::
           (Esizeof (Tstruct _view noattr) tulong) :: nil))
        (Ssequence
          (Sifthenelse (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar)) ::
               nil))
            Sskip)
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_ok_switch := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: (_b, (tptr tschar)) :: nil);
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                    (tptr tvoid) cc_default))
    ((Eaddrof (Evar _h (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     (Econst_int (Int.repr 0) tint) ::
     (Esizeof (Tstruct _view noattr) tulong) :: nil))
  (Ssequence
    (Sassign (Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar))
      (Etempvar _b (tptr tschar)))
    (Ssequence
      (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                     (Econst_int (Int.repr 2) tint) tint)
        (Ssequence
          (Ssequence
            (Scall (Some _t'1)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default)) ((Etempvar _n tulong) :: nil))
            (Sassign
              (Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar))
              (Etempvar _t'1 (tptr tvoid))))
          (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
            (Econst_int (Int.repr 2) tint)))
        Sskip)
      (Ssequence
        (Sswitch (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
          (LScons (Some 2)
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar)) ::
               nil))
            LSnil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_leak_never := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _pair noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                    (tptr tvoid) cc_default))
    ((Eaddrof (Evar _h (Tstruct _pair noattr)) (tptr (Tstruct _pair noattr))) ::
     (Econst_int (Int.repr 0) tint) ::
     (Esizeof (Tstruct _pair noattr) tulong) :: nil))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Etempvar _n tulong) :: nil))
      (Sassign (Efield (Evar _h (Tstruct _pair noattr)) _a (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_leak_other := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _pair noattr)) :: nil);
  fn_temps := ((_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                    (tptr tvoid) cc_default))
    ((Eaddrof (Evar _h (Tstruct _pair noattr)) (tptr (Tstruct _pair noattr))) ::
     (Econst_int (Int.repr 0) tint) ::
     (Esizeof (Tstruct _pair noattr) tulong) :: nil))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Etempvar _n tulong) :: nil))
      (Sassign (Efield (Evar _h (Tstruct _pair noattr)) _a (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Etempvar _n tulong) :: nil))
        (Sassign (Efield (Evar _h (Tstruct _pair noattr)) _b (tptr tschar))
          (Etempvar _t'2 (tptr tvoid))))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield (Evar _h (Tstruct _pair noattr)) _a (tptr tschar)) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_leak_over := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _pair noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Etempvar _n tulong) :: nil))
    (Sassign (Efield (Evar _h (Tstruct _pair noattr)) _a (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Scall None
      (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                      (tptr tvoid) cc_default))
      ((Eaddrof (Evar _h (Tstruct _pair noattr))
         (tptr (Tstruct _pair noattr))) :: (Econst_int (Int.repr 0) tint) ::
       (Esizeof (Tstruct _pair noattr) tulong) :: nil))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield (Evar _h (Tstruct _pair noattr)) _a (tptr tschar)) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_leak_room := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _text noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
    (Efield (Evar _h (Tstruct _text noattr)) _room (tarray tschar 16)))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                   (Econst_int (Int.repr 16) tint) tint)
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Etempvar _n tulong) :: nil))
        (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
          (Etempvar _t'1 (tptr tvoid))))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                        (tptr tvoid) cc_default))
        ((Eaddrof (Evar _h (Tstruct _text noattr))
           (tptr (Tstruct _text noattr))) ::
         (Econst_int (Int.repr 0) tint) ::
         (Esizeof (Tstruct _text noattr) tulong) :: nil))
      (Ssequence
        (Sifthenelse (Ebinop One
                       (Efield (Evar _h (Tstruct _text noattr)) _d
                         (tptr tschar))
                       (Efield (Evar _h (Tstruct _text noattr)) _room
                         (tarray tschar 16)) tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar)) ::
             nil))
          Sskip)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_leak_flag := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Etempvar _n tulong) :: nil))
    (Sassign (Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
      (Econst_int (Int.repr 1) tint))
    (Ssequence
      (Scall None
        (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                        (tptr tvoid) cc_default))
        ((Eaddrof (Evar _h (Tstruct _view noattr))
           (tptr (Tstruct _view noattr))) ::
         (Econst_int (Int.repr 0) tint) ::
         (Esizeof (Tstruct _view noattr) tulong) :: nil))
      (Ssequence
        (Sifthenelse (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar)) ::
             nil))
          Sskip)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_bad_twice := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _pair noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                    (tptr tvoid) cc_default))
    ((Eaddrof (Evar _h (Tstruct _pair noattr)) (tptr (Tstruct _pair noattr))) ::
     (Econst_int (Int.repr 0) tint) ::
     (Esizeof (Tstruct _pair noattr) tulong) :: nil))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Etempvar _n tulong) :: nil))
      (Sassign (Efield (Evar _h (Tstruct _pair noattr)) _a (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield (Evar _h (Tstruct _pair noattr)) _a (tptr tschar)) :: nil))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield (Evar _h (Tstruct _pair noattr)) _a (tptr tschar)) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_bad_after := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _pair noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Etempvar _n tulong) :: nil))
    (Sassign (Efield (Evar _h (Tstruct _pair noattr)) _a (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield (Evar _h (Tstruct _pair noattr)) _a (tptr tschar)) :: nil))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield (Evar _h (Tstruct _pair noattr)) _a (tptr tschar)) :: nil))
      (Ssequence
        (Scall None
          (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                          (tptr tvoid) cc_default))
          ((Eaddrof (Evar _h (Tstruct _pair noattr))
             (tptr (Tstruct _pair noattr))) ::
           (Econst_int (Int.repr 0) tint) ::
           (Esizeof (Tstruct _pair noattr) tulong) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_bad_maybe := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _pair noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Etempvar _n tulong) :: nil))
    (Sassign (Efield (Evar _h (Tstruct _pair noattr)) _a (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield (Evar _h (Tstruct _pair noattr)) _a (tptr tschar)) :: nil))
    (Ssequence
      (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                     (Econst_int (Int.repr 2) tint) tint)
        (Scall None
          (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                          (tptr tvoid) cc_default))
          ((Eaddrof (Evar _h (Tstruct _pair noattr))
             (tptr (Tstruct _pair noattr))) ::
           (Econst_int (Int.repr 0) tint) ::
           (Esizeof (Tstruct _pair noattr) tulong) :: nil))
        Sskip)
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield (Evar _h (Tstruct _pair noattr)) _a (tptr tschar)) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_bad_copy := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _pair noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                    (tptr tvoid) cc_default))
    ((Eaddrof (Evar _h (Tstruct _pair noattr)) (tptr (Tstruct _pair noattr))) ::
     (Econst_int (Int.repr 0) tint) ::
     (Esizeof (Tstruct _pair noattr) tulong) :: nil))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Etempvar _n tulong) :: nil))
      (Sassign (Efield (Evar _h (Tstruct _pair noattr)) _a (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    (Ssequence
      (Sassign (Efield (Evar _h (Tstruct _pair noattr)) _b (tptr tschar))
        (Efield (Evar _h (Tstruct _pair noattr)) _a (tptr tschar)))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield (Evar _h (Tstruct _pair noattr)) _a (tptr tschar)) :: nil))
        (Ssequence
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _pair noattr)) _b (tptr tschar)) ::
             nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_bad_room := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _text noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                    (tptr tvoid) cc_default))
    ((Eaddrof (Evar _h (Tstruct _text noattr)) (tptr (Tstruct _text noattr))) ::
     (Econst_int (Int.repr 0) tint) ::
     (Esizeof (Tstruct _text noattr) tulong) :: nil))
  (Ssequence
    (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
      (Efield (Evar _h (Tstruct _text noattr)) _room (tarray tschar 16)))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar)) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_bad_flag := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: (_b, (tptr tschar)) :: nil);
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                    (tptr tvoid) cc_default))
    ((Eaddrof (Evar _h (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     (Econst_int (Int.repr 0) tint) ::
     (Esizeof (Tstruct _view noattr) tulong) :: nil))
  (Ssequence
    (Sassign (Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar))
      (Etempvar _b (tptr tschar)))
    (Ssequence
      (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                     (Econst_int (Int.repr 2) tint) tint)
        (Ssequence
          (Ssequence
            (Scall (Some _t'1)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default)) ((Etempvar _n tulong) :: nil))
            (Sassign
              (Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar))
              (Etempvar _t'1 (tptr tvoid))))
          (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
            (Econst_int (Int.repr 1) tint)))
        Sskip)
      (Ssequence
        (Sifthenelse (Eunop Onotbool
                       (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
                       tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar)) ::
             nil))
          Sskip)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_bad_other := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: (_b, (tptr tschar)) :: nil);
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                    (tptr tvoid) cc_default))
    ((Eaddrof (Evar _h (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     (Econst_int (Int.repr 0) tint) ::
     (Esizeof (Tstruct _view noattr) tulong) :: nil))
  (Ssequence
    (Sassign (Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar))
      (Etempvar _b (tptr tschar)))
    (Ssequence
      (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                     (Econst_int (Int.repr 2) tint) tint)
        (Ssequence
          (Ssequence
            (Scall (Some _t'1)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default)) ((Etempvar _n tulong) :: nil))
            (Sassign
              (Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar))
              (Etempvar _t'1 (tptr tvoid))))
          (Sassign (Efield (Evar _h (Tstruct _view noattr)) _own tbool)
            (Econst_int (Int.repr 1) tint)))
        Sskip)
      (Ssequence
        (Sifthenelse (Ebinop Oeq
                       (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
                       (Econst_int (Int.repr 0) tint) tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar)) ::
             nil))
          Sskip)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_bad_kept := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                    (tptr tvoid) cc_default))
    ((Eaddrof (Evar _h (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     (Econst_int (Int.repr 0) tint) ::
     (Esizeof (Tstruct _view noattr) tulong) :: nil))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Etempvar _n tulong) :: nil))
      (Sassign (Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    (Ssequence
      (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
        (Econst_int (Int.repr 1) tint))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar)) :: nil))
        (Ssequence
          (Sifthenelse (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
            (Scall None
              (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
              ((Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar)) ::
               nil))
            Sskip)
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_late_part := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _pair noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Etempvar _n tulong) :: nil))
    (Sassign (Efield (Evar _h (Tstruct _pair noattr)) _a (tptr tschar))
      (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield (Evar _h (Tstruct _pair noattr)) _a (tptr tschar)) :: nil))
    (Ssequence
      (Scall None
        (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                        (tptr tvoid) cc_default))
        ((Eaddrof (Evar _h (Tstruct _pair noattr))
           (tptr (Tstruct _pair noattr))) ::
         (Econst_int (Int.repr 0) tint) :: (Esizeof (tptr tschar) tulong) ::
         nil))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield (Evar _h (Tstruct _pair noattr)) _a (tptr tschar)) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_late_eight := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: (_b, (tptr tschar)) :: nil);
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                    (tptr tvoid) cc_default))
    ((Eaddrof (Evar _h (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     (Econst_int (Int.repr 0) tint) :: (Econst_int (Int.repr 16) tint) ::
     nil))
  (Ssequence
    (Sassign (Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar))
      (Etempvar _b (tptr tschar)))
    (Ssequence
      (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                     (Econst_int (Int.repr 2) tint) tint)
        (Ssequence
          (Ssequence
            (Scall (Some _t'1)
              (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid)
                              cc_default)) ((Etempvar _n tulong) :: nil))
            (Sassign
              (Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar))
              (Etempvar _t'1 (tptr tvoid))))
          (Sassign (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
            (Econst_int (Int.repr 1) tint)))
        Sskip)
      (Ssequence
        (Sifthenelse (Efield (Evar _h (Tstruct _view noattr)) _owns tint)
          (Scall None
            (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
            ((Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar)) ::
             nil))
          Sskip)
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_init := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _text noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                    (tptr tvoid) cc_default))
    ((Etempvar _s (tptr (Tstruct _text noattr))) ::
     (Econst_int (Int.repr 0) tint) ::
     (Esizeof (Tstruct _text noattr) tulong) :: nil))
  (Sassign
    (Efield
      (Ederef (Etempvar _s (tptr (Tstruct _text noattr)))
        (Tstruct _text noattr)) _d (tptr tschar))
    (Efield
      (Ederef (Etempvar _s (tptr (Tstruct _text noattr)))
        (Tstruct _text noattr)) _room (tarray tschar 16))))
|}.

Definition f_drop := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_s, (tptr (Tstruct _text noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop One
                 (Efield
                   (Ederef (Etempvar _s (tptr (Tstruct _text noattr)))
                     (Tstruct _text noattr)) _d (tptr tschar))
                 (Efield
                   (Ederef (Etempvar _s (tptr (Tstruct _text noattr)))
                     (Tstruct _text noattr)) _room (tarray tschar 16)) tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield
         (Ederef (Etempvar _s (tptr (Tstruct _text noattr)))
           (Tstruct _text noattr)) _d (tptr tschar)) :: nil))
    Sskip)
  (Scall None
    (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                    (tptr tvoid) cc_default))
    ((Etempvar _s (tptr (Tstruct _text noattr))) ::
     (Econst_int (Int.repr 0) tint) ::
     (Esizeof (Tstruct _text noattr) tulong) :: nil)))
|}.

Definition f_clear := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr (Tstruct _pair noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Efield
       (Ederef (Etempvar _p (tptr (Tstruct _pair noattr)))
         (Tstruct _pair noattr)) _a (tptr tschar)) :: nil))
  (Ssequence
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield
         (Ederef (Etempvar _p (tptr (Tstruct _pair noattr)))
           (Tstruct _pair noattr)) _b (tptr tschar)) :: nil))
    (Scall None
      (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                      (tptr tvoid) cc_default))
      ((Etempvar _p (tptr (Tstruct _pair noattr))) ::
       (Econst_int (Int.repr 0) tint) ::
       (Esizeof (Tstruct _pair noattr) tulong) :: nil))))
|}.

Definition f_end := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_p, (tptr (Tstruct _pair noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Efield
       (Ederef (Etempvar _p (tptr (Tstruct _pair noattr)))
         (Tstruct _pair noattr)) _a (tptr tschar)) :: nil))
  (Scall None (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
    ((Efield
       (Ederef (Etempvar _p (tptr (Tstruct _pair noattr)))
         (Tstruct _pair noattr)) _b (tptr tschar)) :: nil)))
|}.

Definition f_open_view := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct _view noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                    (tptr tvoid) cc_default))
    ((Etempvar _v (tptr (Tstruct _view noattr))) ::
     (Econst_int (Int.repr 0) tint) ::
     (Esizeof (Tstruct _view noattr) tulong) :: nil))
  (Sassign
    (Efield
      (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
        (Tstruct _view noattr)) _d (tptr tschar))
    (Efield
      (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
        (Tstruct _view noattr)) _room (tarray tschar 8))))
|}.

Definition f_grow := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct _view noattr))) :: (_n, tulong) :: nil);
  fn_vars := nil;
  fn_temps := ((_q, (tptr tschar)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Scall (Some _t'1)
      (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
      ((Etempvar _n tulong) :: nil))
    (Sset _q (Etempvar _t'1 (tptr tvoid))))
  (Ssequence
    (Sifthenelse (Eunop Onotbool (Etempvar _q (tptr tschar)) tint)
      (Sreturn None)
      Sskip)
    (Ssequence
      (Sifthenelse (Efield
                     (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
                       (Tstruct _view noattr)) _owns tint)
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield
             (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
               (Tstruct _view noattr)) _d (tptr tschar)) :: nil))
        Sskip)
      (Ssequence
        (Sassign
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
              (Tstruct _view noattr)) _d (tptr tschar))
          (Etempvar _q (tptr tschar)))
        (Sassign
          (Efield
            (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
              (Tstruct _view noattr)) _owns tint)
          (Econst_int (Int.repr 1) tint))))))
|}.

Definition f_close_view := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_v, (tptr (Tstruct _view noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sifthenelse (Efield
                 (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
                   (Tstruct _view noattr)) _owns tint)
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield
         (Ederef (Etempvar _v (tptr (Tstruct _view noattr)))
           (Tstruct _view noattr)) _d (tptr tschar)) :: nil))
    Sskip)
  (Scall None
    (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                    (tptr tvoid) cc_default))
    ((Etempvar _v (tptr (Tstruct _view noattr))) ::
     (Econst_int (Int.repr 0) tint) ::
     (Esizeof (Tstruct _view noattr) tulong) :: nil)))
|}.

Definition f_ok_all := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _text noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _init (Tfunction ((tptr (Tstruct _text noattr)) :: nil) tvoid
                  cc_default))
    ((Eaddrof (Evar _h (Tstruct _text noattr)) (tptr (Tstruct _text noattr))) ::
     nil))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                   (Econst_int (Int.repr 16) tint) tint)
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Etempvar _n tulong) :: nil))
        (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
          (Etempvar _t'1 (tptr tvoid))))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _drop (Tfunction ((tptr (Tstruct _text noattr)) :: nil) tvoid
                      cc_default))
        ((Eaddrof (Evar _h (Tstruct _text noattr))
           (tptr (Tstruct _text noattr))) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_ok_two := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _text noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _init (Tfunction ((tptr (Tstruct _text noattr)) :: nil) tvoid
                  cc_default))
    ((Eaddrof (Evar _h (Tstruct _text noattr)) (tptr (Tstruct _text noattr))) ::
     nil))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                   (Econst_int (Int.repr 16) tint) tint)
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Etempvar _n tulong) :: nil))
        (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
          (Etempvar _t'1 (tptr tvoid))))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _drop (Tfunction ((tptr (Tstruct _text noattr)) :: nil) tvoid
                      cc_default))
        ((Eaddrof (Evar _h (Tstruct _text noattr))
           (tptr (Tstruct _text noattr))) :: nil))
      (Ssequence
        (Scall None
          (Evar _drop (Tfunction ((tptr (Tstruct _text noattr)) :: nil) tvoid
                        cc_default))
          ((Eaddrof (Evar _h (Tstruct _text noattr))
             (tptr (Tstruct _text noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_ok_clear := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _pair noattr)) :: nil);
  fn_temps := ((_t'2, (tptr tvoid)) :: (_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                    (tptr tvoid) cc_default))
    ((Eaddrof (Evar _h (Tstruct _pair noattr)) (tptr (Tstruct _pair noattr))) ::
     (Econst_int (Int.repr 0) tint) ::
     (Esizeof (Tstruct _pair noattr) tulong) :: nil))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Etempvar _n tulong) :: nil))
      (Sassign (Efield (Evar _h (Tstruct _pair noattr)) _a (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    (Ssequence
      (Ssequence
        (Scall (Some _t'2)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Etempvar _n tulong) :: nil))
        (Sassign (Efield (Evar _h (Tstruct _pair noattr)) _b (tptr tschar))
          (Etempvar _t'2 (tptr tvoid))))
      (Ssequence
        (Scall None
          (Evar _clear (Tfunction ((tptr (Tstruct _pair noattr)) :: nil)
                         tvoid cc_default))
          ((Eaddrof (Evar _h (Tstruct _pair noattr))
             (tptr (Tstruct _pair noattr))) :: nil))
        (Ssequence
          (Scall None
            (Evar _clear (Tfunction ((tptr (Tstruct _pair noattr)) :: nil)
                           tvoid cc_default))
            ((Eaddrof (Evar _h (Tstruct _pair noattr))
               (tptr (Tstruct _pair noattr))) :: nil))
          (Sreturn (Some (Econst_int (Int.repr 0) tint))))))))
|}.

Definition f_ok_end := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _pair noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                    (tptr tvoid) cc_default))
    ((Eaddrof (Evar _h (Tstruct _pair noattr)) (tptr (Tstruct _pair noattr))) ::
     (Econst_int (Int.repr 0) tint) ::
     (Esizeof (Tstruct _pair noattr) tulong) :: nil))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                   (Econst_int (Int.repr 2) tint) tint)
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Etempvar _n tulong) :: nil))
        (Sassign (Efield (Evar _h (Tstruct _pair noattr)) _b (tptr tschar))
          (Etempvar _t'1 (tptr tvoid))))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _end (Tfunction ((tptr (Tstruct _pair noattr)) :: nil) tvoid
                     cc_default))
        ((Eaddrof (Evar _h (Tstruct _pair noattr))
           (tptr (Tstruct _pair noattr))) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_leak_init := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _text noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _init (Tfunction ((tptr (Tstruct _text noattr)) :: nil) tvoid
                  cc_default))
    ((Eaddrof (Evar _h (Tstruct _text noattr)) (tptr (Tstruct _text noattr))) ::
     nil))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                   (Econst_int (Int.repr 16) tint) tint)
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Etempvar _n tulong) :: nil))
        (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
          (Etempvar _t'1 (tptr tvoid))))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _init (Tfunction ((tptr (Tstruct _text noattr)) :: nil) tvoid
                      cc_default))
        ((Eaddrof (Evar _h (Tstruct _text noattr))
           (tptr (Tstruct _text noattr))) :: nil))
      (Ssequence
        (Scall None
          (Evar _drop (Tfunction ((tptr (Tstruct _text noattr)) :: nil) tvoid
                        cc_default))
          ((Eaddrof (Evar _h (Tstruct _text noattr))
             (tptr (Tstruct _text noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_bad_end := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _pair noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                    (tptr tvoid) cc_default))
    ((Eaddrof (Evar _h (Tstruct _pair noattr)) (tptr (Tstruct _pair noattr))) ::
     (Econst_int (Int.repr 0) tint) ::
     (Esizeof (Tstruct _pair noattr) tulong) :: nil))
  (Ssequence
    (Ssequence
      (Scall (Some _t'1)
        (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
        ((Etempvar _n tulong) :: nil))
      (Sassign (Efield (Evar _h (Tstruct _pair noattr)) _b (tptr tschar))
        (Etempvar _t'1 (tptr tvoid))))
    (Ssequence
      (Scall None
        (Evar _end (Tfunction ((tptr (Tstruct _pair noattr)) :: nil) tvoid
                     cc_default))
        ((Eaddrof (Evar _h (Tstruct _pair noattr))
           (tptr (Tstruct _pair noattr))) :: nil))
      (Ssequence
        (Scall None
          (Evar _end (Tfunction ((tptr (Tstruct _pair noattr)) :: nil) tvoid
                       cc_default))
          ((Eaddrof (Evar _h (Tstruct _pair noattr))
             (tptr (Tstruct _pair noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_bad_drop := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _text noattr)) :: nil);
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _init (Tfunction ((tptr (Tstruct _text noattr)) :: nil) tvoid
                  cc_default))
    ((Eaddrof (Evar _h (Tstruct _text noattr)) (tptr (Tstruct _text noattr))) ::
     nil))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                   (Econst_int (Int.repr 16) tint) tint)
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Etempvar _n tulong) :: nil))
        (Sassign (Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar))
          (Etempvar _t'1 (tptr tvoid))))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield (Evar _h (Tstruct _text noattr)) _d (tptr tschar)) :: nil))
      (Ssequence
        (Scall None
          (Evar _drop (Tfunction ((tptr (Tstruct _text noattr)) :: nil) tvoid
                        cc_default))
          ((Eaddrof (Evar _h (Tstruct _text noattr))
             (tptr (Tstruct _text noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_ok_view := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _open_view (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                       cc_default))
    ((Eaddrof (Evar _h (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     nil))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _n tulong)
                   (Econst_int (Int.repr 8) tint) tint)
      (Scall None
        (Evar _grow (Tfunction
                      ((tptr (Tstruct _view noattr)) :: tulong :: nil) tvoid
                      cc_default))
        ((Eaddrof (Evar _h (Tstruct _view noattr))
           (tptr (Tstruct _view noattr))) :: (Etempvar _n tulong) :: nil))
      Sskip)
    (Ssequence
      (Scall None
        (Evar _close_view (Tfunction ((tptr (Tstruct _view noattr)) :: nil)
                            tvoid cc_default))
        ((Eaddrof (Evar _h (Tstruct _view noattr))
           (tptr (Tstruct _view noattr))) :: nil))
      (Ssequence
        (Scall None
          (Evar _close_view (Tfunction ((tptr (Tstruct _view noattr)) :: nil)
                              tvoid cc_default))
          ((Eaddrof (Evar _h (Tstruct _view noattr))
             (tptr (Tstruct _view noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_ok_grow := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _open_view (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                       cc_default))
    ((Eaddrof (Evar _h (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     nil))
  (Ssequence
    (Scall None
      (Evar _grow (Tfunction ((tptr (Tstruct _view noattr)) :: tulong :: nil)
                    tvoid cc_default))
      ((Eaddrof (Evar _h (Tstruct _view noattr))
         (tptr (Tstruct _view noattr))) :: (Etempvar _n tulong) :: nil))
    (Ssequence
      (Scall None
        (Evar _grow (Tfunction
                      ((tptr (Tstruct _view noattr)) :: tulong :: nil) tvoid
                      cc_default))
        ((Eaddrof (Evar _h (Tstruct _view noattr))
           (tptr (Tstruct _view noattr))) ::
         (Ebinop Oadd (Etempvar _n tulong) (Econst_int (Int.repr 8) tint)
           tulong) :: nil))
      (Ssequence
        (Scall None
          (Evar _close_view (Tfunction ((tptr (Tstruct _view noattr)) :: nil)
                              tvoid cc_default))
          ((Eaddrof (Evar _h (Tstruct _view noattr))
             (tptr (Tstruct _view noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_leak_view := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _open_view (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                       cc_default))
    ((Eaddrof (Evar _h (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     nil))
  (Ssequence
    (Scall None
      (Evar _grow (Tfunction ((tptr (Tstruct _view noattr)) :: tulong :: nil)
                    tvoid cc_default))
      ((Eaddrof (Evar _h (Tstruct _view noattr))
         (tptr (Tstruct _view noattr))) :: (Etempvar _n tulong) :: nil))
    (Ssequence
      (Scall None
        (Evar _open_view (Tfunction ((tptr (Tstruct _view noattr)) :: nil)
                           tvoid cc_default))
        ((Eaddrof (Evar _h (Tstruct _view noattr))
           (tptr (Tstruct _view noattr))) :: nil))
      (Ssequence
        (Scall None
          (Evar _close_view (Tfunction ((tptr (Tstruct _view noattr)) :: nil)
                              tvoid cc_default))
          ((Eaddrof (Evar _h (Tstruct _view noattr))
             (tptr (Tstruct _view noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_bad_view := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tulong) :: nil);
  fn_vars := ((_h, (Tstruct _view noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _open_view (Tfunction ((tptr (Tstruct _view noattr)) :: nil) tvoid
                       cc_default))
    ((Eaddrof (Evar _h (Tstruct _view noattr)) (tptr (Tstruct _view noattr))) ::
     nil))
  (Ssequence
    (Scall None
      (Evar _grow (Tfunction ((tptr (Tstruct _view noattr)) :: tulong :: nil)
                    tvoid cc_default))
      ((Eaddrof (Evar _h (Tstruct _view noattr))
         (tptr (Tstruct _view noattr))) :: (Etempvar _n tulong) :: nil))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield (Evar _h (Tstruct _view noattr)) _d (tptr tschar)) :: nil))
      (Ssequence
        (Scall None
          (Evar _close_view (Tfunction ((tptr (Tstruct _view noattr)) :: nil)
                              tvoid cc_default))
          ((Eaddrof (Evar _h (Tstruct _view noattr))
             (tptr (Tstruct _view noattr))) :: nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_main := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_t'11, tint) :: (_t'10, tint) :: (_t'9, tint) ::
               (_t'8, tint) :: (_t'7, tint) :: (_t'6, tint) ::
               (_t'5, tint) :: (_t'4, tint) :: (_t'3, tint) ::
               (_t'2, tint) :: (_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Ssequence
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
                          (Evar _ok_view (Tfunction (tulong :: nil) tint
                                           cc_default))
                          ((Econst_int (Int.repr 3) tint) :: nil))
                        (Scall (Some _t'2)
                          (Evar _ok_grow (Tfunction (tulong :: nil) tint
                                           cc_default))
                          ((Econst_int (Int.repr 3) tint) :: nil)))
                      (Scall (Some _t'3)
                        (Evar _leak_view (Tfunction (tulong :: nil) tint
                                           cc_default))
                        ((Econst_int (Int.repr 3) tint) :: nil)))
                    (Scall (Some _t'4)
                      (Evar _bad_view (Tfunction (tulong :: nil) tint
                                        cc_default))
                      ((Econst_int (Int.repr 3) tint) :: nil)))
                  (Scall (Some _t'5)
                    (Evar _ok_all (Tfunction (tulong :: nil) tint cc_default))
                    ((Econst_int (Int.repr 3) tint) :: nil)))
                (Scall (Some _t'6)
                  (Evar _ok_two (Tfunction (tulong :: nil) tint cc_default))
                  ((Econst_int (Int.repr 3) tint) :: nil)))
              (Scall (Some _t'7)
                (Evar _ok_clear (Tfunction (tulong :: nil) tint cc_default))
                ((Econst_int (Int.repr 3) tint) :: nil)))
            (Scall (Some _t'8)
              (Evar _ok_end (Tfunction (tulong :: nil) tint cc_default))
              ((Econst_int (Int.repr 3) tint) :: nil)))
          (Scall (Some _t'9)
            (Evar _leak_init (Tfunction (tulong :: nil) tint cc_default))
            ((Econst_int (Int.repr 3) tint) :: nil)))
        (Scall (Some _t'10)
          (Evar _bad_end (Tfunction (tulong :: nil) tint cc_default))
          ((Econst_int (Int.repr 3) tint) :: nil)))
      (Scall (Some _t'11)
        (Evar _bad_drop (Tfunction (tulong :: nil) tint cc_default))
        ((Econst_int (Int.repr 3) tint) :: nil)))
    (Sreturn (Some (Ebinop Oadd
                     (Ebinop Oadd
                       (Ebinop Oadd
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
                               (Etempvar _t'6 tint) tint)
                             (Etempvar _t'7 tint) tint) (Etempvar _t'8 tint)
                           tint) (Etempvar _t'9 tint) tint)
                       (Etempvar _t'10 tint) tint) (Etempvar _t'11 tint)
                     tint))))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition composites : list composite_definition :=
(Composite _pair Struct
   (Member_plain _a (tptr tschar) :: Member_plain _n tint ::
    Member_plain _b (tptr tschar) :: nil)
   noattr ::
 Composite _text Struct
   (Member_plain _d (tptr tschar) :: Member_plain _n tulong ::
    Member_plain _room (tarray tschar 16) :: nil)
   noattr ::
 Composite __104 Struct
   (Member_plain _c tschar :: Member_plain _o tint :: nil)
   noattr ::
 Composite _view Struct
   (Member_plain _d (tptr tschar) :: Member_plain _owns tint ::
    Member_plain _own tbool ::
    Member_bitfield _mine I32 Unsigned noattr 1 false ::
    Member_bitfield _small I32 Signed noattr 3 false ::
    Member_plain _size tulong :: Member_plain _in (Tstruct __104 noattr) ::
    Member_plain _room (tarray tschar 8) :: nil)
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
 (_memset,
   Gfun(External (EF_external "memset"
                   (mksignature (AST.Xptr :: AST.Xint :: AST.Xlong :: nil)
                     AST.Xptr cc_default))
     ((tptr tvoid) :: tint :: tulong :: nil) (tptr tvoid) cc_default)) ::
 (_ok_first, Gfun(Internal f_ok_first)) ::
 (_ok_both, Gfun(Internal f_ok_both)) ::
 (_ok_some, Gfun(Internal f_ok_some)) ::
 (_ok_error, Gfun(Internal f_ok_error)) ::
 (_ok_again, Gfun(Internal f_ok_again)) ::
 (_ok_loop, Gfun(Internal f_ok_loop)) ::
 (_ok_room, Gfun(Internal f_ok_room)) ::
 (_ok_null, Gfun(Internal f_ok_null)) ::
 (_ok_flag, Gfun(Internal f_ok_flag)) ::
 (_ok_owns, Gfun(Internal f_ok_owns)) ::
 (_ok_bool, Gfun(Internal f_ok_bool)) ::
 (_ok_bit, Gfun(Internal f_ok_bit)) ::
 (_ok_small, Gfun(Internal f_ok_small)) ::
 (_ok_size, Gfun(Internal f_ok_size)) ::
 (_ok_inner, Gfun(Internal f_ok_inner)) ::
 (_ok_own_room, Gfun(Internal f_ok_own_room)) ::
 (_ok_reset, Gfun(Internal f_ok_reset)) ::
 (_ok_switch, Gfun(Internal f_ok_switch)) ::
 (_leak_never, Gfun(Internal f_leak_never)) ::
 (_leak_other, Gfun(Internal f_leak_other)) ::
 (_leak_over, Gfun(Internal f_leak_over)) ::
 (_leak_room, Gfun(Internal f_leak_room)) ::
 (_leak_flag, Gfun(Internal f_leak_flag)) ::
 (_bad_twice, Gfun(Internal f_bad_twice)) ::
 (_bad_after, Gfun(Internal f_bad_after)) ::
 (_bad_maybe, Gfun(Internal f_bad_maybe)) ::
 (_bad_copy, Gfun(Internal f_bad_copy)) ::
 (_bad_room, Gfun(Internal f_bad_room)) ::
 (_bad_flag, Gfun(Internal f_bad_flag)) ::
 (_bad_other, Gfun(Internal f_bad_other)) ::
 (_bad_kept, Gfun(Internal f_bad_kept)) ::
 (_late_part, Gfun(Internal f_late_part)) ::
 (_late_eight, Gfun(Internal f_late_eight)) ::
 (_init, Gfun(Internal f_init)) :: (_drop, Gfun(Internal f_drop)) ::
 (_clear, Gfun(Internal f_clear)) :: (_end, Gfun(Internal f_end)) ::
 (_open_view, Gfun(Internal f_open_view)) ::
 (_grow, Gfun(Internal f_grow)) ::
 (_close_view, Gfun(Internal f_close_view)) ::
 (_ok_all, Gfun(Internal f_ok_all)) :: (_ok_two, Gfun(Internal f_ok_two)) ::
 (_ok_clear, Gfun(Internal f_ok_clear)) ::
 (_ok_end, Gfun(Internal f_ok_end)) ::
 (_leak_init, Gfun(Internal f_leak_init)) ::
 (_bad_end, Gfun(Internal f_bad_end)) ::
 (_bad_drop, Gfun(Internal f_bad_drop)) ::
 (_ok_view, Gfun(Internal f_ok_view)) ::
 (_ok_grow, Gfun(Internal f_ok_grow)) ::
 (_leak_view, Gfun(Internal f_leak_view)) ::
 (_bad_view, Gfun(Internal f_bad_view)) :: (_main, Gfun(Internal f_main)) ::
 nil).

Definition public_idents : list ident :=
(_main :: _bad_view :: _leak_view :: _ok_grow :: _ok_view :: _bad_drop ::
 _bad_end :: _leak_init :: _ok_end :: _ok_clear :: _ok_two :: _ok_all ::
 _late_eight :: _late_part :: _bad_kept :: _bad_other :: _bad_flag ::
 _bad_room :: _bad_copy :: _bad_maybe :: _bad_after :: _bad_twice ::
 _leak_flag :: _leak_room :: _leak_over :: _leak_other :: _leak_never ::
 _ok_switch :: _ok_reset :: _ok_own_room :: _ok_inner :: _ok_size ::
 _ok_small :: _ok_bit :: _ok_bool :: _ok_owns :: _ok_flag :: _ok_null ::
 _ok_room :: _ok_loop :: _ok_again :: _ok_error :: _ok_some :: _ok_both ::
 _ok_first :: _memset :: _free :: _malloc :: ___builtin_debug ::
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


