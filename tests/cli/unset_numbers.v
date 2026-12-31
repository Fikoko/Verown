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
  Definition source_file := "unset_numbers.c".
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
Definition _a : ident := $"a".
Definition _add : ident := $"add".
Definition _adds_first : ident := $"adds_first".
Definition _all_set : ident := $"all_set".
Definition _as_argument : ident := $"as_argument".
Definition _asks_deeper : ident := $"asks_deeper".
Definition _asks_length : ident := $"asks_length".
Definition _at : ident := $"at".
Definition _b : ident := $"b".
Definition _buffer : ident := $"buffer".
Definition _by_function : ident := $"by_function".
Definition _by_memset : ident := $"by_memset".
Definition _copied_whole : ident := $"copied_whole".
Definition _data : ident := $"data".
Definition _forgets_size : ident := $"forgets_size".
Definition _forgets_used : ident := $"forgets_used".
Definition _free : ident := $"free".
Definition _grow : ident := $"grow".
Definition _grows_right : ident := $"grows_right".
Definition _grows_wrong : ident := $"grows_wrong".
Definition _half_a_point : ident := $"half_a_point".
Definition _i : ident := $"i".
Definition _in_array : ident := $"in_array".
Definition _in_two_steps : ident := $"in_two_steps".
Definition _inner_field : ident := $"inner_field".
Definition _k : ident := $"k".
Definition _kind : ident := $"kind".
Definition _length : ident := $"length".
Definition _look : ident := $"look".
Definition _main : ident := $"main".
Definition _malloc : ident := $"malloc".
Definition _memset : ident := $"memset".
Definition _n : ident := $"n".
Definition _one_way : ident := $"one_way".
Definition _only_looked_at : ident := $"only_looked_at".
Definition _only_one_field : ident := $"only_one_field".
Definition _out : ident := $"out".
Definition _out_number : ident := $"out_number".
Definition _p : ident := $"p".
Definition _point : ident := $"point".
Definition _port : ident := $"port".
Definition _put : ident := $"put".
Definition _q : ident := $"q".
Definition _read_or_set : ident := $"read_or_set".
Definition _ready : ident := $"ready".
Definition _s : ident := $"s".
Definition _set_at_once : ident := $"set_at_once".
Definition _set_there : ident := $"set_there".
Definition _shape : ident := $"shape".
Definition _size : ident := $"size".
Definition _start : ident := $"start".
Definition _status : ident := $"status".
Definition _sum : ident := $"sum".
Definition _through : ident := $"through".
Definition _through_variable : ident := $"through_variable".
Definition _used : ident := $"used".
Definition _uses : ident := $"uses".
Definition _volatile_parts : ident := $"volatile_parts".
Definition _x : ident := $"x".
Definition _y : ident := $"y".
Definition _t'1 : ident := 128%positive.
Definition _t'2 : ident := 129%positive.
Definition _t'3 : ident := 130%positive.
Definition _t'4 : ident := 131%positive.

Definition f_length := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sreturn (Some (Efield
                 (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                   (Tstruct _buffer noattr)) _size tint)))
|}.

Definition f_start := {|
  fn_return := tvoid;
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
          (Tstruct _buffer noattr)) _size tint)
      (Econst_int (Int.repr 0) tint))
    (Sassign
      (Efield
        (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
          (Tstruct _buffer noattr)) _used tint)
      (Econst_int (Int.repr 0) tint))))
|}.

Definition f_add := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sassign
  (Efield
    (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
      (Tstruct _buffer noattr)) _used tint)
  (Ebinop Oadd
    (Efield
      (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
        (Tstruct _buffer noattr)) _used tint) (Etempvar _n tint) tint))
|}.

Definition f_sum := {|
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

Definition f_put := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_out, (tptr tint)) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Sassign (Ederef (Etempvar _out (tptr tint)) tint) (Etempvar _n tint))
|}.

Definition f_through := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall (Some _t'1)
    (Evar _length (Tfunction ((tptr (Tstruct _buffer noattr)) :: nil) tint
                    cc_default))
    ((Etempvar _b (tptr (Tstruct _buffer noattr))) :: nil))
  (Sreturn (Some (Ebinop Oadd (Etempvar _t'1 tint)
                   (Econst_int (Int.repr 1) tint) tint))))
|}.

Definition f_read_or_set := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign
    (Efield
      (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
        (Tstruct _buffer noattr)) _size tint) (Etempvar _n tint))
  (Sreturn (Some (Efield
                   (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                     (Tstruct _buffer noattr)) _size tint))))
|}.

Definition f_grow := {|
  fn_return := tvoid;
  fn_callconv := cc_default;
  fn_params := ((_b, (tptr (Tstruct _buffer noattr))) :: (_n, tint) :: nil);
  fn_vars := nil;
  fn_temps := ((_t'1, (tptr tvoid)) :: nil);
  fn_body :=
(Sifthenelse (Ebinop Ogt (Etempvar _n tint)
               (Efield
                 (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
                   (Tstruct _buffer noattr)) _size tint) tint)
  (Ssequence
    (Scall None
      (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
      ((Efield
         (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
           (Tstruct _buffer noattr)) _data (tptr tschar)) :: nil))
    (Ssequence
      (Ssequence
        (Scall (Some _t'1)
          (Evar _malloc (Tfunction (tulong :: nil) (tptr tvoid) cc_default))
          ((Etempvar _n tint) :: nil))
        (Sassign
          (Efield
            (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
              (Tstruct _buffer noattr)) _data (tptr tschar))
          (Etempvar _t'1 (tptr tvoid))))
      (Sassign
        (Efield
          (Ederef (Etempvar _b (tptr (Tstruct _buffer noattr)))
            (Tstruct _buffer noattr)) _size tint) (Etempvar _n tint))))
  Sskip)
|}.

Definition f_all_set := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _size tint)
    (Etempvar _n tint))
  (Ssequence
    (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _used tint)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _used tint)
        (Ebinop Oadd (Efield (Evar _b (Tstruct _buffer noattr)) _used tint)
          (Efield (Evar _b (Tstruct _buffer noattr)) _size tint) tint))
      (Sreturn (Some (Efield (Evar _b (Tstruct _buffer noattr)) _used tint))))))
|}.

Definition f_by_function := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall None
    (Evar _start (Tfunction ((tptr (Tstruct _buffer noattr)) :: nil) tvoid
                   cc_default))
    ((Eaddrof (Evar _b (Tstruct _buffer noattr))
       (tptr (Tstruct _buffer noattr))) :: nil))
  (Ssequence
    (Scall None
      (Evar _add (Tfunction ((tptr (Tstruct _buffer noattr)) :: tint :: nil)
                   tvoid cc_default))
      ((Eaddrof (Evar _b (Tstruct _buffer noattr))
         (tptr (Tstruct _buffer noattr))) ::
       (Econst_int (Int.repr 2) tint) :: nil))
    (Ssequence
      (Scall (Some _t'1)
        (Evar _length (Tfunction ((tptr (Tstruct _buffer noattr)) :: nil)
                        tint cc_default))
        ((Eaddrof (Evar _b (Tstruct _buffer noattr))
           (tptr (Tstruct _buffer noattr))) :: nil))
      (Sreturn (Some (Ebinop Oadd
                       (Efield (Evar _b (Tstruct _buffer noattr)) _used tint)
                       (Etempvar _t'1 tint) tint))))))
|}.

Definition f_only_one_field := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _size tint)
    (Etempvar _n tint))
  (Ssequence
    (Scall (Some _t'1)
      (Evar _length (Tfunction ((tptr (Tstruct _buffer noattr)) :: nil) tint
                      cc_default))
      ((Eaddrof (Evar _b (Tstruct _buffer noattr))
         (tptr (Tstruct _buffer noattr))) :: nil))
    (Sreturn (Some (Etempvar _t'1 tint)))))
|}.

Definition f_by_memset := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _memset (Tfunction ((tptr tvoid) :: tint :: tulong :: nil)
                    (tptr tvoid) cc_default))
    ((Eaddrof (Evar _b (Tstruct _buffer noattr))
       (tptr (Tstruct _buffer noattr))) :: (Econst_int (Int.repr 0) tint) ::
     (Esizeof (Tstruct _buffer noattr) tulong) :: nil))
  (Sreturn (Some (Efield (Evar _b (Tstruct _buffer noattr)) _size tint))))
|}.

Definition f_set_at_once := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_s, (Tstruct _shape noattr)) :: nil);
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Sassign
    (Efield
      (Efield (Evar _s (Tstruct _shape noattr)) _at (Tstruct _point noattr))
      _x tint) (Econst_int (Int.repr 1) tint))
  (Ssequence
    (Sassign
      (Efield
        (Efield (Evar _s (Tstruct _shape noattr)) _at
          (Tstruct _point noattr)) _y tint) (Econst_int (Int.repr 2) tint))
    (Ssequence
      (Sassign (Efield (Evar _s (Tstruct _shape noattr)) _kind tint)
        (Econst_int (Int.repr 3) tint))
      (Ssequence
        (Scall (Some _t'1)
          (Evar _sum (Tfunction ((tptr (Tstruct _point noattr)) :: nil) tint
                       cc_default))
          ((Eaddrof
             (Efield (Evar _s (Tstruct _shape noattr)) _at
               (Tstruct _point noattr)) (tptr (Tstruct _point noattr))) ::
           nil))
        (Sreturn (Some (Ebinop Oadd (Etempvar _t'1 tint)
                         (Efield (Evar _s (Tstruct _shape noattr)) _kind
                           tint) tint)))))))
|}.

Definition f_in_two_steps := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_p, (Tstruct _point noattr)) :: nil);
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Sifthenelse (Etempvar _n tint)
    (Ssequence
      (Sassign (Efield (Evar _p (Tstruct _point noattr)) _x tint)
        (Econst_int (Int.repr 1) tint))
      (Sassign (Efield (Evar _p (Tstruct _point noattr)) _y tint)
        (Econst_int (Int.repr 2) tint)))
    (Ssequence
      (Sassign (Efield (Evar _p (Tstruct _point noattr)) _y tint)
        (Econst_int (Int.repr 3) tint))
      (Sassign (Efield (Evar _p (Tstruct _point noattr)) _x tint)
        (Econst_int (Int.repr 4) tint))))
  (Ssequence
    (Scall (Some _t'1)
      (Evar _sum (Tfunction ((tptr (Tstruct _point noattr)) :: nil) tint
                   cc_default))
      ((Eaddrof (Evar _p (Tstruct _point noattr))
         (tptr (Tstruct _point noattr))) :: nil))
    (Sreturn (Some (Etempvar _t'1 tint)))))
|}.

Definition f_out_number := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_n, tint) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None
    (Evar _put (Tfunction ((tptr tint) :: tint :: nil) tvoid cc_default))
    ((Eaddrof (Evar _n tint) (tptr tint)) ::
     (Econst_int (Int.repr 3) tint) :: nil))
  (Sreturn (Some (Evar _n tint))))
|}.

Definition f_set_there := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Scall (Some _t'1)
    (Evar _read_or_set (Tfunction
                         ((tptr (Tstruct _buffer noattr)) :: tint :: nil)
                         tint cc_default))
    ((Eaddrof (Evar _b (Tstruct _buffer noattr))
       (tptr (Tstruct _buffer noattr))) :: (Etempvar _n tint) :: nil))
  (Sreturn (Some (Etempvar _t'1 tint))))
|}.

Definition f_copied_whole := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_p, (Tstruct _point noattr)) ::
              (_q, (Tstruct _point noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _p (Tstruct _point noattr)) _x tint)
    (Etempvar _n tint))
  (Ssequence
    (Sassign (Evar _q (Tstruct _point noattr))
      (Evar _p (Tstruct _point noattr)))
    (Sreturn (Some (Efield (Evar _p (Tstruct _point noattr)) _x tint)))))
|}.

Definition f_grows_right := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar))
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _size tint)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Scall None
        (Evar _grow (Tfunction
                      ((tptr (Tstruct _buffer noattr)) :: tint :: nil) tvoid
                      cc_default))
        ((Eaddrof (Evar _b (Tstruct _buffer noattr))
           (tptr (Tstruct _buffer noattr))) :: (Etempvar _n tint) :: nil))
      (Ssequence
        (Scall None
          (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
          ((Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar)) ::
           nil))
        (Sreturn (Some (Econst_int (Int.repr 0) tint)))))))
|}.

Definition f_volatile_parts := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_p, (Tstruct _port noattr)) ::
              (_q, (tvolatile (tptr tschar))) :: nil);
  fn_temps := ((_t'4, (tvolatile tint)) ::
               (_t'3, (tvolatile (tptr tschar))) :: (_t'2, tint) ::
               (_t'1, (tvolatile (tptr tschar))) :: nil);
  fn_body :=
(Ssequence
  (Sbuiltin None (EF_vstore Mint64)
    ((tptr (tvolatile (tptr tschar))) :: (tvolatile (tptr tschar)) :: nil)
    ((Eaddrof
       (Efield (Evar _p (Tstruct _port noattr)) _data
         (tvolatile (tptr tschar))) (tptr (tvolatile (tptr tschar)))) ::
     (Econst_int (Int.repr 0) tint) :: nil))
  (Ssequence
    (Sbuiltin None (EF_vstore Mint32)
      ((tptr (tvolatile tint)) :: (tvolatile tint) :: nil)
      ((Eaddrof
         (Efield (Evar _p (Tstruct _port noattr)) _status (tvolatile tint))
         (tptr (tvolatile tint))) :: (Econst_int (Int.repr 1) tint) :: nil))
    (Ssequence
      (Sassign (Efield (Evar _p (Tstruct _port noattr)) _uses tint)
        (Econst_int (Int.repr 2) tint))
      (Ssequence
        (Sbuiltin None (EF_vstore Mint64)
          ((tptr (tvolatile (tptr tschar))) :: (tvolatile (tptr tschar)) ::
           nil)
          ((Eaddrof (Evar _q (tvolatile (tptr tschar)))
             (tptr (tvolatile (tptr tschar)))) ::
           (Econst_int (Int.repr 0) tint) :: nil))
        (Ssequence
          (Ssequence
            (Ssequence
              (Sbuiltin (Some _t'1) (EF_vload Mint64)
                ((tptr (tvolatile (tptr tschar))) :: nil)
                ((Eaddrof
                   (Efield (Evar _p (Tstruct _port noattr)) _data
                     (tvolatile (tptr tschar)))
                   (tptr (tvolatile (tptr tschar)))) :: nil))
              (Sifthenelse (Etempvar _t'1 (tvolatile (tptr tschar)))
                (Sset _t'2 (Econst_int (Int.repr 1) tint))
                (Ssequence
                  (Sbuiltin (Some _t'3) (EF_vload Mint64)
                    ((tptr (tvolatile (tptr tschar))) :: nil)
                    ((Eaddrof (Evar _q (tvolatile (tptr tschar)))
                       (tptr (tvolatile (tptr tschar)))) :: nil))
                  (Sset _t'2
                    (Ecast (Etempvar _t'3 (tvolatile (tptr tschar))) tbool)))))
            (Sifthenelse (Etempvar _t'2 tint)
              (Sreturn (Some (Econst_int (Int.repr 0) tint)))
              Sskip))
          (Ssequence
            (Sbuiltin (Some _t'4) (EF_vload Mint32)
              ((tptr (tvolatile tint)) :: nil)
              ((Eaddrof
                 (Efield (Evar _p (Tstruct _port noattr)) _status
                   (tvolatile tint)) (tptr (tvolatile tint))) :: nil))
            (Sreturn (Some (Ebinop Oadd (Etempvar _t'4 (tvolatile tint))
                             (Efield (Evar _p (Tstruct _port noattr)) _uses
                               tint) tint)))))))))
|}.

Definition f_forgets_size := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar))
    (Econst_int (Int.repr 0) tint))
  (Sreturn (Some (Efield (Evar _b (Tstruct _buffer noattr)) _size tint))))
|}.

Definition f_forgets_used := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _size tint)
    (Etempvar _n tint))
  (Ssequence
    (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _used tint)
      (Ebinop Oadd (Efield (Evar _b (Tstruct _buffer noattr)) _used tint)
        (Etempvar _n tint) tint))
    (Sreturn (Some (Etempvar _n tint)))))
|}.

Definition f_one_way := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sifthenelse (Ebinop Ogt (Etempvar _n tint) (Econst_int (Int.repr 3) tint)
                 tint)
    (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _size tint)
      (Etempvar _n tint))
    Sskip)
  (Ssequence
    (Sifthenelse (Ebinop Ogt
                   (Efield (Evar _b (Tstruct _buffer noattr)) _size tint)
                   (Econst_int (Int.repr 5) tint) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_inner_field := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_s, (Tstruct _shape noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign
    (Efield
      (Efield (Evar _s (Tstruct _shape noattr)) _at (Tstruct _point noattr))
      _x tint) (Etempvar _n tint))
  (Ssequence
    (Sassign (Efield (Evar _s (Tstruct _shape noattr)) _kind tint)
      (Econst_int (Int.repr 1) tint))
    (Sreturn (Some (Efield
                     (Efield (Evar _s (Tstruct _shape noattr)) _at
                       (Tstruct _point noattr)) _y tint)))))
|}.

Definition f_asks_length := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar))
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Scall (Some _t'1)
      (Evar _length (Tfunction ((tptr (Tstruct _buffer noattr)) :: nil) tint
                      cc_default))
      ((Eaddrof (Evar _b (Tstruct _buffer noattr))
         (tptr (Tstruct _buffer noattr))) :: nil))
    (Sreturn (Some (Etempvar _t'1 tint)))))
|}.

Definition f_asks_deeper := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _used tint)
    (Econst_int (Int.repr 1) tint))
  (Ssequence
    (Scall (Some _t'1)
      (Evar _through (Tfunction ((tptr (Tstruct _buffer noattr)) :: nil) tint
                       cc_default))
      ((Eaddrof (Evar _b (Tstruct _buffer noattr))
         (tptr (Tstruct _buffer noattr))) :: nil))
    (Sreturn (Some (Etempvar _t'1 tint)))))
|}.

Definition f_adds_first := {|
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
    (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _size tint)
      (Econst_int (Int.repr 0) tint))
    (Ssequence
      (Scall None
        (Evar _add (Tfunction
                     ((tptr (Tstruct _buffer noattr)) :: tint :: nil) tvoid
                     cc_default))
        ((Eaddrof (Evar _b (Tstruct _buffer noattr))
           (tptr (Tstruct _buffer noattr))) ::
         (Econst_int (Int.repr 1) tint) :: nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_half_a_point := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_p, (Tstruct _point noattr)) :: nil);
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _p (Tstruct _point noattr)) _x tint)
    (Econst_int (Int.repr 1) tint))
  (Ssequence
    (Scall (Some _t'1)
      (Evar _sum (Tfunction ((tptr (Tstruct _point noattr)) :: nil) tint
                   cc_default))
      ((Eaddrof (Evar _p (Tstruct _point noattr))
         (tptr (Tstruct _point noattr))) :: nil))
    (Sreturn (Some (Etempvar _t'1 tint)))))
|}.

Definition f_grows_wrong := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar))
    (Econst_int (Int.repr 0) tint))
  (Ssequence
    (Scall None
      (Evar _grow (Tfunction ((tptr (Tstruct _buffer noattr)) :: tint :: nil)
                    tvoid cc_default))
      ((Eaddrof (Evar _b (Tstruct _buffer noattr))
         (tptr (Tstruct _buffer noattr))) :: (Etempvar _n tint) :: nil))
    (Ssequence
      (Scall None
        (Evar _free (Tfunction ((tptr tvoid) :: nil) tvoid cc_default))
        ((Efield (Evar _b (Tstruct _buffer noattr)) _data (tptr tschar)) ::
         nil))
      (Sreturn (Some (Econst_int (Int.repr 0) tint))))))
|}.

Definition f_as_argument := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_p, (Tstruct _point noattr)) :: nil);
  fn_temps := ((_t'1, tint) :: nil);
  fn_body :=
(Ssequence
  (Sassign (Efield (Evar _p (Tstruct _point noattr)) _x tint)
    (Econst_int (Int.repr 1) tint))
  (Ssequence
    (Scall (Some _t'1)
      (Evar _ready (Tfunction (tint :: nil) tint cc_default))
      ((Efield (Evar _p (Tstruct _point noattr)) _y tint) :: nil))
    (Sreturn (Some (Etempvar _t'1 tint)))))
|}.

Definition f_through_variable := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_b, (Tstruct _buffer noattr)) :: nil);
  fn_temps := ((_k, tint) :: nil);
  fn_body :=
(Ssequence
  (Sset _k (Efield (Evar _b (Tstruct _buffer noattr)) _size tint))
  (Ssequence
    (Sifthenelse (Ebinop Ogt (Etempvar _k tint) (Etempvar _n tint) tint)
      (Sreturn (Some (Econst_int (Int.repr 1) tint)))
      Sskip)
    (Sreturn (Some (Econst_int (Int.repr 0) tint)))))
|}.

Definition f_main := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := nil;
  fn_temps := ((_i, tint) :: nil);
  fn_body :=
(Ssequence
  (Ssequence
    (Ssequence
      (Sset _i (Econst_int (Int.repr 0) tint))
      (Sloop
        (Ssequence
          (Sifthenelse (Ebinop Olt (Etempvar _i tint)
                         (Econst_int (Int.repr 3) tint) tint)
            Sskip
            Sbreak)
          (Ssequence
            (Scall None
              (Evar _all_set (Tfunction (tint :: nil) tint cc_default))
              ((Etempvar _i tint) :: nil))
            (Ssequence
              (Scall None (Evar _by_function (Tfunction nil tint cc_default))
                nil)
              (Ssequence
                (Scall None
                  (Evar _only_one_field (Tfunction (tint :: nil) tint
                                          cc_default))
                  ((Etempvar _i tint) :: nil))
                (Ssequence
                  (Scall None
                    (Evar _by_memset (Tfunction nil tint cc_default)) nil)
                  (Ssequence
                    (Scall None
                      (Evar _set_at_once (Tfunction nil tint cc_default))
                      nil)
                    (Ssequence
                      (Scall None
                        (Evar _in_two_steps (Tfunction (tint :: nil) tint
                                              cc_default))
                        ((Etempvar _i tint) :: nil))
                      (Ssequence
                        (Scall None
                          (Evar _set_there (Tfunction (tint :: nil) tint
                                             cc_default))
                          ((Etempvar _i tint) :: nil))
                        (Ssequence
                          (Scall None
                            (Evar _out_number (Tfunction nil tint cc_default))
                            nil)
                          (Ssequence
                            (Scall None
                              (Evar _volatile_parts (Tfunction nil tint
                                                      cc_default)) nil)
                            (Ssequence
                              (Scall None
                                (Evar _copied_whole (Tfunction (tint :: nil)
                                                      tint cc_default))
                                ((Etempvar _i tint) :: nil))
                              (Scall None
                                (Evar _grows_right (Tfunction (tint :: nil)
                                                     tint cc_default))
                                ((Etempvar _i tint) :: nil)))))))))))))
        (Sset _i
          (Ebinop Oadd (Etempvar _i tint) (Econst_int (Int.repr 1) tint)
            tint))))
    (Sreturn (Some (Econst_int (Int.repr 0) tint))))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition f_in_array := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := ((_n, tint) :: nil);
  fn_vars := ((_a, (tarray tint 3)) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Sassign
    (Ederef
      (Ebinop Oadd (Evar _a (tarray tint 3)) (Econst_int (Int.repr 0) tint)
        (tptr tint)) tint) (Etempvar _n tint))
  (Sreturn (Some (Ederef
                   (Ebinop Oadd (Evar _a (tarray tint 3))
                     (Econst_int (Int.repr 1) tint) (tptr tint)) tint))))
|}.

Definition f_only_looked_at := {|
  fn_return := tint;
  fn_callconv := cc_default;
  fn_params := nil;
  fn_vars := ((_n, tint) :: nil);
  fn_temps := nil;
  fn_body :=
(Ssequence
  (Scall None (Evar _look (Tfunction ((tptr tint) :: nil) tvoid cc_default))
    ((Eaddrof (Evar _n tint) (tptr tint)) :: nil))
  (Sreturn (Some (Econst_int (Int.repr 0) tint))))
|}.

Definition composites : list composite_definition :=
(Composite _buffer Struct
   (Member_plain _data (tptr tschar) :: Member_plain _size tint ::
    Member_plain _used tint :: nil)
   noattr ::
 Composite _point Struct
   (Member_plain _x tint :: Member_plain _y tint :: nil)
   noattr ::
 Composite _shape Struct
   (Member_plain _at (Tstruct _point noattr) :: Member_plain _kind tint ::
    nil)
   noattr ::
 Composite _port Struct
   (Member_plain _data (tvolatile (tptr tschar)) ::
    Member_plain _status (tvolatile tint) :: Member_plain _uses tint :: nil)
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
 (_ready,
   Gfun(External (EF_external "ready"
                   (mksignature (AST.Xint :: nil) AST.Xint cc_default))
     (tint :: nil) tint cc_default)) ::
 (_look,
   Gfun(External (EF_external "look"
                   (mksignature (AST.Xptr :: nil) AST.Xvoid cc_default))
     ((tptr tint) :: nil) tvoid cc_default)) ::
 (_length, Gfun(Internal f_length)) :: (_start, Gfun(Internal f_start)) ::
 (_add, Gfun(Internal f_add)) :: (_sum, Gfun(Internal f_sum)) ::
 (_put, Gfun(Internal f_put)) :: (_through, Gfun(Internal f_through)) ::
 (_read_or_set, Gfun(Internal f_read_or_set)) ::
 (_grow, Gfun(Internal f_grow)) :: (_all_set, Gfun(Internal f_all_set)) ::
 (_by_function, Gfun(Internal f_by_function)) ::
 (_only_one_field, Gfun(Internal f_only_one_field)) ::
 (_by_memset, Gfun(Internal f_by_memset)) ::
 (_set_at_once, Gfun(Internal f_set_at_once)) ::
 (_in_two_steps, Gfun(Internal f_in_two_steps)) ::
 (_out_number, Gfun(Internal f_out_number)) ::
 (_set_there, Gfun(Internal f_set_there)) ::
 (_copied_whole, Gfun(Internal f_copied_whole)) ::
 (_grows_right, Gfun(Internal f_grows_right)) ::
 (_volatile_parts, Gfun(Internal f_volatile_parts)) ::
 (_forgets_size, Gfun(Internal f_forgets_size)) ::
 (_forgets_used, Gfun(Internal f_forgets_used)) ::
 (_one_way, Gfun(Internal f_one_way)) ::
 (_inner_field, Gfun(Internal f_inner_field)) ::
 (_asks_length, Gfun(Internal f_asks_length)) ::
 (_asks_deeper, Gfun(Internal f_asks_deeper)) ::
 (_adds_first, Gfun(Internal f_adds_first)) ::
 (_half_a_point, Gfun(Internal f_half_a_point)) ::
 (_grows_wrong, Gfun(Internal f_grows_wrong)) ::
 (_as_argument, Gfun(Internal f_as_argument)) ::
 (_through_variable, Gfun(Internal f_through_variable)) ::
 (_main, Gfun(Internal f_main)) :: (_in_array, Gfun(Internal f_in_array)) ::
 (_only_looked_at, Gfun(Internal f_only_looked_at)) :: nil).

Definition public_idents : list ident :=
(_only_looked_at :: _in_array :: _main :: _through_variable ::
 _as_argument :: _grows_wrong :: _half_a_point :: _adds_first ::
 _asks_deeper :: _asks_length :: _inner_field :: _one_way :: _forgets_used ::
 _forgets_size :: _volatile_parts :: _grows_right :: _copied_whole ::
 _set_there :: _out_number :: _in_two_steps :: _set_at_once :: _by_memset ::
 _only_one_field :: _by_function :: _all_set :: _grow :: _read_or_set ::
 _through :: _put :: _sum :: _add :: _start :: _length :: _look :: _ready ::
 _memset :: _free :: _malloc :: ___builtin_debug ::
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


