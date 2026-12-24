(** * Runs through code that computes with addresses

  C code compares pointers as numbers, as in [(uintptr_t) p <= (uintptr_t) q]. CompCert
  gives this no meaning, because the answer depends on where the blocks are. A run of
  CompCert's semantics stops there, so a theorem about such runs says nothing about what
  comes after.

  Here such an operation has any answer: a comparison can be true or false, and any other
  operation gives some number. A run goes on with each of them, and the theorems of Verown
  are about all these runs. So they hold whatever the addresses are.

  A number that is computed from an address can be an address again, as in [(char * ) (((uintptr_t) p + 15) & ~15)].
  So the answer of an addition, a subtraction, [&], [|] or [^] can also be a pointer to the block that an operand
  points to, at any offset. It never is a pointer to another block.

  There is one more kind of expression with a value here: [outside], for what is read from a [volatile] variable. It only
  occurs in programs that [Volatile] has rewritten.

  All other steps are CompCert's own. [loose_step] replaces the expressions that have no
  meaning by constants, or by an operand that is moved to another offset, and then takes a step of [Clight.step2]. The runs of CompCert's
  semantics are among these runs: [step2_loose].

  The results of [*], [/], [%], [<<] and [>>] are never pointers. A run stops where it uses such a number to access memory. *)

From compcert Require Import Coqlib Maps AST Integers Values Memory Globalenvs Events.
From compcert Require Import Smallstep Ctypes Cop Clight.

(** ** The answers *)

Definition a_pointer (v: val) : Prop := match v with Vptr _ _ => True | _ => False end.

(** The operands that the result of an operation can point into. In the arithmetic of pointers that is the pointer,
  whatever is added to it. In that of numbers it can be either. *)

Definition sources {A: Type} (op: binary_operation) (t1 t2: type) (x1 x2: A) : list A :=
  match op with
  | Oadd => match classify_add t1 t2 with
            | add_case_pi _ _ | add_case_pl _ => x1 :: nil
            | add_case_ip _ _ | add_case_lp _ => x2 :: nil
            | add_default => x1 :: x2 :: nil end
  | Osub => match classify_sub t1 t2 with
            | sub_case_pi _ _ | sub_case_pl _ => x1 :: nil
            | sub_case_pp _ => nil
            | sub_default => x1 :: x2 :: nil end
  | Oand | Oor | Oxor => x1 :: x2 :: nil
  | _ => nil
  end.

Definition a_null (v: val) : Prop := v = Vint Int.zero \/ v = Vlong Int64.zero.

(** Answers for an operation on [v1] and [v2] that has no meaning. A pointer never equals null,
  also if its block has been released. *)

Definition any_answer (op: binary_operation) (t1 t2: type) (v1 v2 v: val) : Prop :=
  (a_pointer v1 \/ a_pointer v2) /\
  match op with
  | Oeq => v = Vfalse \/ (v = Vtrue /\ ~ a_null v1 /\ ~ a_null v2)
  | One => v = Vtrue \/ (v = Vfalse /\ ~ a_null v1 /\ ~ a_null v2)
  | Olt | Ogt | Ole | Oge => v = Vtrue \/ v = Vfalse
  | _ => (exists n, v = Vlong n)
         \/ exists b o o', In (Vptr b o) (sources op t1 t2 v1 v2) /\ v = Vptr b o'
  end.

(** The pointer [a], moved by [n] bytes. This has no value if [a] is not a pointer. *)

Definition chars : type := Tint I8 Signed noattr.

Definition shifted (a: expr) (n: int64) (ty: type) : expr :=
  Ebinop Oadd (Eaddrof (Ederef a chars) (Tpointer chars noattr)) (Econst_long n (Tlong Signed noattr)) ty.

Definition constant (v: val) (ty: type) : option expr :=
  match v with
  | Vint n => Some (Econst_int n ty)
  | Vlong n => Some (Econst_long n ty)
  | _ => None
  end.

(** ** Values from outside

  A [volatile] variable can be changed by something outside the program, so reading it gives any number, or the
  address of a global variable, that fits its type. [Volatile] rewrites the program so that all these reads are
  explicit. For the value it writes an expression that has no meaning in CompCert's semantics: a load from [0]. *)

Definition outside (ty0 ty: type) : expr := Ederef (Econst_long Int64.zero ty0) ty.

Definition fits_type (ty: type) (v: val) : Prop :=
  exists chunk, access_mode ty = By_value chunk /\ Val.load_result chunk v = v.

Definition literal (v: val) (ty: type) : option expr :=
  match v with
  | Vint n => Some (Econst_int n ty)
  | Vlong n => Some (Econst_long n ty)
  | Vfloat x => Some (Econst_float x ty)
  | Vsingle x => Some (Econst_single x ty)
  | _ => None
  end.

Definition address_of (id: ident) : expr := Eaddrof (Evar id chars) (Tpointer chars noattr).

(** ** Replacing them *)

Section READS.

Variables (ge: genv) (e: env) (le: temp_env) (m: mem).

(** [reads a a']: [a'] is [a] with constants for some operations that have no meaning. *)

Inductive reads : expr -> expr -> Prop :=
  | reads_same: forall a, reads a a
  | reads_answer: forall op a1 a2 ty a1' a2' v1 v2 v c,
      reads a1 a1' -> Clight.eval_expr ge e le m a1' v1 ->
      reads a2 a2' -> Clight.eval_expr ge e le m a2' v2 ->
      sem_binary_operation ge op v1 (typeof a1) v2 (typeof a2) m = None ->
      any_answer op (typeof a1) (typeof a2) v1 v2 v -> constant v ty = Some c ->
      reads (Ebinop op a1 a2 ty) c
  | reads_pointer: forall op a1 a2 ty a1' a2' v1 v2 a n,
      reads a1 a1' -> Clight.eval_expr ge e le m a1' v1 ->
      reads a2 a2' -> Clight.eval_expr ge e le m a2' v2 ->
      sem_binary_operation ge op v1 (typeof a1) v2 (typeof a2) m = None ->
      In a (sources op (typeof a1) (typeof a2) a1' a2') ->
      reads (Ebinop op a1 a2 ty) (shifted a n ty)
  | reads_number: forall ty0 ty v c, fits_type ty v -> literal v ty = Some c -> reads (outside ty0 ty) c
  | reads_address: forall ty0 ty id n, access_mode ty = By_value Mptr -> e!id = None ->
      reads (outside ty0 ty) (shifted (address_of id) n ty)
  | reads_binop: forall op a1 a2 ty a1' a2',
      reads a1 a1' -> reads a2 a2' -> reads (Ebinop op a1 a2 ty) (Ebinop op a1' a2' ty)
  | reads_unop: forall op a ty a', reads a a' -> reads (Eunop op a ty) (Eunop op a' ty)
  | reads_cast: forall a ty a', reads a a' -> reads (Ecast a ty) (Ecast a' ty)
  | reads_addrof: forall a ty a', reads a a' -> reads (Eaddrof a ty) (Eaddrof a' ty)
  | reads_deref: forall a ty a', reads a a' -> reads (Ederef a ty) (Ederef a' ty)
  | reads_field: forall a i ty a', reads a a' -> reads (Efield a i ty) (Efield a' i ty).

(** The same in the expressions that a statement evaluates first. *)

Inductive reads_in : statement -> statement -> Prop :=
  | in_same: forall s, reads_in s s
  | in_assign: forall a1 a2 a1' a2', reads a1 a1' -> reads a2 a2' ->
      reads_in (Sassign a1 a2) (Sassign a1' a2')
  | in_set: forall id a a', reads a a' -> reads_in (Sset id a) (Sset id a')
  | in_call: forall optid a al a' al', reads a a' -> list_forall2 reads al al' ->
      reads_in (Scall optid a al) (Scall optid a' al')
  | in_builtin: forall optid ef tys al al', list_forall2 reads al al' ->
      reads_in (Sbuiltin optid ef tys al) (Sbuiltin optid ef tys al')
  | in_if: forall a s1 s2 a', reads a a' ->
      reads_in (Sifthenelse a s1 s2) (Sifthenelse a' s1 s2)
  | in_return: forall a a', reads a a' -> reads_in (Sreturn (Some a)) (Sreturn (Some a'))
  | in_switch: forall a sl a', reads a a' -> reads_in (Sswitch a sl) (Sswitch a' sl).

End READS.

(** ** Steps *)

Inductive loose_step (ge: genv) : state -> trace -> state -> Prop :=
  | loose_state: forall f s s1 k e le m t s',
      reads_in ge e le m s s1 -> step2 ge (State f s1 k e le m) t s' ->
      loose_step ge (State f s k e le m) t s'
  | loose_call: forall fd args k m t s',
      step2 ge (Callstate fd args k m) t s' -> loose_step ge (Callstate fd args k m) t s'
  | loose_return: forall v k m t s',
      step2 ge (Returnstate v k m) t s' -> loose_step ge (Returnstate v k m) t s'.

(** Every step of CompCert's semantics is one of these. *)

Theorem step2_loose: forall ge s t s', step2 ge s t s' -> loose_step ge s t s'.
Proof. intros ge s t s' ST. destruct s; econstructor; eauto. constructor. Qed.

Corollary star_loose: forall ge s t s', star step2 ge s t s' -> star loose_step ge s t s'.
Proof. induction 1; [constructor | econstructor; eauto using step2_loose]. Qed.

(** ** Values of expressions

  The proofs are by induction on evaluations. These relations have a rule for each kind of
  expression, as CompCert's have, and one more, for operations without a meaning. They hide the names of CompCert's.
  They are only used in proofs: [loose_step] does not need them. *)

Section EVAL.

Variables (ge: genv) (e: env) (le: temp_env) (m: mem).

Inductive eval_expr : expr -> val -> Prop :=
  | value_int: forall n ty, eval_expr (Econst_int n ty) (Vint n)
  | value_float: forall x ty, eval_expr (Econst_float x ty) (Vfloat x)
  | value_single: forall x ty, eval_expr (Econst_single x ty) (Vsingle x)
  | value_long: forall n ty, eval_expr (Econst_long n ty) (Vlong n)
  | value_temp: forall id ty v, le!id = Some v -> eval_expr (Etempvar id ty) v
  | value_addrof: forall a ty loc ofs, eval_lvalue a loc ofs Full -> eval_expr (Eaddrof a ty) (Vptr loc ofs)
  | value_unop: forall op a ty v1 v, eval_expr a v1 ->
      sem_unary_operation op v1 (typeof a) m = Some v -> eval_expr (Eunop op a ty) v
  | value_binop: forall op a1 a2 ty v1 v2 v, eval_expr a1 v1 -> eval_expr a2 v2 ->
      sem_binary_operation ge op v1 (typeof a1) v2 (typeof a2) m = Some v ->
      eval_expr (Ebinop op a1 a2 ty) v
  | value_cast: forall a ty v1 v, eval_expr a v1 ->
      sem_cast v1 (typeof a) ty m = Some v -> eval_expr (Ecast a ty) v
  | value_sizeof: forall t ty, eval_expr (Esizeof t ty) (Vptrofs (Ptrofs.repr (sizeof ge t)))
  | value_alignof: forall t ty, eval_expr (Ealignof t ty) (Vptrofs (Ptrofs.repr (alignof ge t)))
  | value_load: forall a loc ofs bf v, eval_lvalue a loc ofs bf ->
      deref_loc (typeof a) m loc ofs bf v -> eval_expr a v
  | value_answer: forall op a1 a2 ty v1 v2 v, eval_expr a1 v1 -> eval_expr a2 v2 ->
      sem_binary_operation ge op v1 (typeof a1) v2 (typeof a2) m = None ->
      any_answer op (typeof a1) (typeof a2) v1 v2 v -> eval_expr (Ebinop op a1 a2 ty) v
  | value_outside: forall ty0 ty v, fits_type ty v ->
      (forall b o, v = Vptr b o -> exists id, Genv.find_symbol ge id = Some b) -> v <> Vundef -> eval_expr (Ederef (Econst_long Int64.zero ty0) ty) v

with eval_lvalue : expr -> block -> ptrofs -> bitfield -> Prop :=
  | place_local: forall id l ty, e!id = Some (l, ty) ->
      eval_lvalue (Evar id ty) l Ptrofs.zero Full
  | place_global: forall id l ty, e!id = None -> Genv.find_symbol ge id = Some l ->
      eval_lvalue (Evar id ty) l Ptrofs.zero Full
  | place_deref: forall a ty l ofs, eval_expr a (Vptr l ofs) -> eval_lvalue (Ederef a ty) l ofs Full
  | place_struct: forall a i ty l ofs id co att delta bf, eval_expr a (Vptr l ofs) ->
      typeof a = Tstruct id att -> ge.(genv_cenv)!id = Some co ->
      field_offset ge i (co_members co) = Errors.OK (delta, bf) ->
      eval_lvalue (Efield a i ty) l (Ptrofs.add ofs (Ptrofs.repr delta)) bf
  | place_union: forall a i ty l ofs id co att delta bf, eval_expr a (Vptr l ofs) ->
      typeof a = Tunion id att -> ge.(genv_cenv)!id = Some co ->
      union_field_offset ge i (co_members co) = Errors.OK (delta, bf) ->
      eval_lvalue (Efield a i ty) l (Ptrofs.add ofs (Ptrofs.repr delta)) bf.

Scheme eval_expr_both := Minimality for eval_expr Sort Prop
  with eval_lvalue_both := Minimality for eval_lvalue Sort Prop.
Combined Scheme eval_expr_lvalue_ind from eval_expr_both, eval_lvalue_both.

Inductive eval_exprlist : list expr -> list type -> list val -> Prop :=
  | values_nil: eval_exprlist nil nil nil
  | values_cons: forall a al ty tys v1 v2 vl, eval_expr a v1 ->
      sem_cast v1 (typeof a) ty m = Some v2 -> eval_exprlist al tys vl ->
      eval_exprlist (a :: al) (ty :: tys) (v2 :: vl).

Lemma eval_strict:
  (forall a v, Clight.eval_expr ge e le m a v -> eval_expr a v)
  /\ (forall a b o bf, Clight.eval_lvalue ge e le m a b o bf -> eval_lvalue a b o bf).
Proof.
  apply Clight.eval_expr_lvalue_ind; intros;
  [ .. | eapply place_struct; eauto | eapply place_union; eauto];
  try (econstructor; eauto; fail).
Qed.

Lemma sources_map: forall {A B: Type} (g: A -> B) op t1 t2 x1 x2,
  sources op t1 t2 (g x1) (g x2) = map g (sources op t1 t2 x1 x2).
Proof. intros. unfold sources. destruct op; auto; [destruct (classify_add _ _) | destruct (classify_sub _ _)]; auto. Qed.

(** An answer that is a pointer comes from an operand. *)

Lemma answer_ptr: forall op t1 t2 v1 v2 b o, any_answer op t1 t2 v1 v2 (Vptr b o) ->
  exists o1, In (Vptr b o1) (sources op t1 t2 v1 v2).
Proof.
  unfold any_answer, Vtrue, Vfalse; intros * [_ A].
  destruct op; try (exfalso; intuition discriminate);
  destruct A as [(n & A) | (b1 & o1 & o2 & I & A)]; [discriminate | inv A; eauto | discriminate | inv A; eauto
    | discriminate | inv A; eauto | discriminate | inv A; eauto | discriminate | inv A; eauto
    | discriminate | inv A; eauto | discriminate | inv A; eauto | discriminate | inv A; eauto
    | discriminate | inv A; eauto | discriminate | inv A; eauto].
Qed.

Lemma reads_type: forall a a', reads ge e le m a a' -> typeof a' = typeof a.
Proof.
  intros * R. inv R; auto.
- unfold constant in *. destruct v; try discriminate;
  match goal with X: Some _ = Some _ |- _ => inv X end; auto.
- destruct v; try discriminate; match goal with X: literal _ _ = _ |- _ => inv X end; auto.
Qed.

Lemma shifted_eval: forall a n ty w, Clight.eval_expr ge e le m (shifted a n ty) w ->
  exists b o o', Clight.eval_expr ge e le m a (Vptr b o) /\ w = Vptr b o'.
Proof.
  unfold shifted. intros * X. inv X; [ | match goal with Z: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Z end].
  match goal with Z: Clight.eval_expr _ _ _ _ (Eaddrof _ _) _ |- _ => inv Z end;
    [ | match goal with Z: Clight.eval_lvalue _ _ _ _ (Eaddrof _ _) _ _ _ |- _ => inv Z end].
  match goal with Z: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Z end.
  match goal with Z: Clight.eval_expr _ _ _ _ (Econst_long _ _) _ |- _ => inv Z end;
    [ | match goal with Z: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Z end].
  match goal with Z: sem_binary_operation _ _ _ _ _ _ _ = _ |- _ => inv Z end. eauto.
Qed.

(** An expression has at most one value. *)

Lemma deref_one: forall ty b o bf v, deref_loc ty m b o bf v -> forall w, deref_loc ty m b o bf w -> v = w.
Proof.
  intros * D w E. inv D; inv E; try congruence.
  repeat match goal with X: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv X end. congruence.
Qed.

Lemma eval_both_one:
  (forall a v, Clight.eval_expr ge e le m a v -> forall w, Clight.eval_expr ge e le m a w -> v = w)
  /\ (forall a b o bf, Clight.eval_lvalue ge e le m a b o bf ->
       forall b' o' bf', Clight.eval_lvalue ge e le m a b' o' bf' -> b = b' /\ o = o' /\ bf = bf').
Proof.
  apply Clight.eval_expr_lvalue_ind; intros.
  all: match goal with X: Clight.eval_expr _ _ _ _ _ ?w |- _ = ?w => inv X
                     | X: Clight.eval_lvalue _ _ _ _ _ ?b _ _ |- _ = ?b /\ _ => inv X end.
  all: try (match goal with X: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => solve [inv X] end).
  all: try congruence.
  all: repeat match goal with
       | IH: (forall w, Clight.eval_expr ge e le m ?a w -> _ = w), X: Clight.eval_expr ge e le m ?a _ |- _ =>
           apply IH in X
       | IH: (forall b' o' bf', Clight.eval_lvalue ge e le m ?a b' o' bf' -> _), X: Clight.eval_lvalue ge e le m ?a _ _ _ |- _ =>
           apply IH in X; destruct X as (? & ? & ?) end; subst; try congruence.
  all: try (eapply deref_one; eauto; fail).
  all: repeat match goal with X: Vptr _ _ = Vptr _ _ |- _ => inv X end;
    repeat split; try congruence.
Qed.

Lemma eval_one: forall a v w, Clight.eval_expr ge e le m a v -> Clight.eval_expr ge e le m a w -> w = v.
Proof. intros. symmetry. eapply eval_both_one; eauto. Qed.

Lemma reads_eval: forall a a', reads ge e le m a a' ->
  (forall v, Clight.eval_expr ge e le m a' v -> eval_expr a v)
  /\ (forall b o bf, Clight.eval_lvalue ge e le m a' b o bf -> eval_lvalue a b o bf).
Proof.
  assert (NL: forall a a' v,
    (forall b o bf, Clight.eval_lvalue ge e le m a' b o bf -> eval_lvalue a b o bf) ->
    typeof a' = typeof a ->
    (exists b o bf, Clight.eval_lvalue ge e le m a' b o bf /\ deref_loc (typeof a') m b o bf v) ->
    eval_expr a v).
  { intros * L T (b & o & bf & X & Y). rewrite T in Y. eapply value_load; eauto. }
  induction 1.
- destruct eval_strict; auto.
- destruct IHreads1 as [V1 _], IHreads2 as [V2 _]. split.
  + intros w X. assert (w = v).
    { unfold constant in *. destruct v; try discriminate;
      match goal with X: Some _ = Some _ |- _ => inv X end; inv X; auto;
      match goal with Z: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Z end. }
    subst w. eapply value_answer; eauto.
  + intros * X. unfold constant in *. destruct v; try discriminate;
    match goal with X: Some _ = Some _ |- _ => inv X end; inv X.
- destruct IHreads1 as [V1 _], IHreads2 as [V2 _]. split; [ | intros * X; inv X].
  intros w X. apply shifted_eval in X. destruct X as (b & o & o' & X & ->).
  eapply value_answer; eauto.
  assert (Y: In (Vptr b o) (sources op (typeof a1) (typeof a2) v1 v2)).
  { unfold sources in *; destruct op; try contradiction;
    [destruct (classify_add _ _) | destruct (classify_sub _ _) | .. ]; simpl in *;
    intuition (subst; eauto using eval_one). }
  split.
  { unfold sources in Y; destruct op; try contradiction;
    [destruct (classify_add _ _) | destruct (classify_sub _ _) | .. ]; simpl in Y;
    intuition (subst; simpl; auto). }
  unfold sources in Y |- *. destruct op; try contradiction; right; exists b, o, o'; auto.
- (* a number from outside *)
  split; [intros w X | intros * X]; (destruct v; inv H0; inv X;
    try (match goal with Z: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Z end));
  (eapply value_outside; [assumption | intros; discriminate | discriminate]).
- (* an address *)
  split; [ | intros * X; inv X]. intros w X. apply shifted_eval in X. destruct X as (b & o & o' & X & ->).
  eapply value_outside; [exists Mptr; split; auto | | discriminate].
  intros b1 o1 Y. inv Y. unfold address_of in X.
  inv X; [ | match goal with Z: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Z end].
  match goal with Z: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Z end; [congruence | eauto].
- pose proof (reads_type _ _ H). pose proof (reads_type _ _ H0).
  destruct IHreads1 as [V1 _], IHreads2 as [V2 _].
  split; intros * X; inv X; [ | match goal with Z: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Z end].
  eapply value_binop; eauto. congruence.
- pose proof (reads_type _ _ H). destruct IHreads as [V _].
  split; intros * X; inv X; [ | match goal with Z: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Z end].
  eapply value_unop; eauto. congruence.
- pose proof (reads_type _ _ H). destruct IHreads as [V _].
  split; intros * X; inv X; [ | match goal with Z: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Z end].
  eapply value_cast; eauto. congruence.
- destruct IHreads as [_ V].
  split; intros * X; inv X; [ | match goal with Z: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Z end].
  apply value_addrof; auto.
- destruct IHreads as [V _].
  assert (L: forall b o bf, Clight.eval_lvalue ge e le m (Ederef a' ty) b o bf -> eval_lvalue (Ederef a ty) b o bf).
  { intros * X. inv X. apply place_deref; auto. }
  split; auto. intros v X. inv X. eapply NL; eauto 6.
- pose proof (reads_type _ _ H). destruct IHreads as [V _].
  assert (L: forall b o bf, Clight.eval_lvalue ge e le m (Efield a' i ty) b o bf -> eval_lvalue (Efield a i ty) b o bf).
  { intros * X. inv X; [eapply place_struct | eapply place_union]; try (apply V; eassumption);
    try (rewrite <- H0; eassumption); eassumption. }
  split; auto. intros v X. inv X. eapply NL; eauto 6.
Qed.

Lemma reads_evals: forall al al', list_forall2 (reads ge e le m) al al' ->
  forall tys vl, Clight.eval_exprlist ge e le m al' tys vl -> eval_exprlist al tys vl.
Proof.
  induction 1; intros * X; inv X; [constructor | ].
  rewrite (reads_type _ _ H) in *. destruct (reads_eval _ _ H). econstructor; eauto.
Qed.

Lemma reads_refl_list: forall al, list_forall2 (reads ge e le m) al al.
Proof. induction al; constructor; auto using reads_same. Qed.

Lemma reads_in_shape: forall s s1, reads_in ge e le m s s1 ->
  match s1 with
  | Sassign a1' a2' => exists a1 a2, s = Sassign a1 a2 /\ reads ge e le m a1 a1' /\ reads ge e le m a2 a2'
  | Sset id a' => exists a, s = Sset id a /\ reads ge e le m a a'
  | Scall o a' al' => exists a al, s = Scall o a al /\ reads ge e le m a a' /\ list_forall2 (reads ge e le m) al al'
  | Sbuiltin o ef tys al' => exists al, s = Sbuiltin o ef tys al /\ list_forall2 (reads ge e le m) al al'
  | Sifthenelse a' x y => exists a, s = Sifthenelse a x y /\ reads ge e le m a a'
  | Sreturn (Some a') => exists a, s = Sreturn (Some a) /\ reads ge e le m a a'
  | Sswitch a' sl => exists a, s = Sswitch a sl /\ reads ge e le m a a'
  | _ => s = s1
  end.
Proof.
  intros * R. inv R; eauto 6. destruct s1; eauto 8 using reads_same, reads_refl_list.
  destruct o; eauto using reads_same.
Qed.

Lemma reads_in_jump: forall s x, reads_in ge e le m s x ->
  (x = Sskip \/ x = Scontinue) \/ (x = Sskip \/ x = Sbreak) -> s = x.
Proof. intros * R [[-> | ->] | [-> | ->]]; apply (reads_in_shape _ _ R). Qed.

Lemma reads_in_both: forall s s1, reads_in ge e le m s s1 ->
  match s, s1 with
  | Sassign a1 a2, Sassign a1' a2' => reads ge e le m a1 a1' /\ reads ge e le m a2 a2'
  | Sset id a, Sset id' a' => id' = id /\ reads ge e le m a a'
  | Scall o a al, Scall o' a' al' => o' = o /\ reads ge e le m a a' /\ list_forall2 (reads ge e le m) al al'
  | Sbuiltin o ef tys al, Sbuiltin o' ef' tys' al' =>
      o' = o /\ ef' = ef /\ tys' = tys /\ list_forall2 (reads ge e le m) al al'
  | Sifthenelse a x y, Sifthenelse a' x' y' => x' = x /\ y' = y /\ reads ge e le m a a'
  | Sreturn (Some a), Sreturn (Some a') => reads ge e le m a a'
  | Sswitch a sl, Sswitch a' sl' => sl' = sl /\ reads ge e le m a a'
  | _, _ => s1 = s
  end.
Proof.
  intros * R. inv R; auto 6. destruct s1; auto 6 using reads_same, reads_refl_list.
  destruct o; auto using reads_same.
Qed.

End EVAL.

(** Takes a step apart: like [inv] for a step of [step2], with the relations above. *)

Ltac named a a' := try (clear a'; rename a into a').
Ltac plain a a' := try clear a'.

Ltac loosen name :=
  repeat match goal with
  | R: reads ?ge ?e ?le ?m ?a ?a' |- _ =>
      let V := fresh "RV" in let L := fresh "RL" in let T := fresh "RT" in
      pose proof (reads_type _ _ _ _ _ _ R) as T;
      destruct (reads_eval _ _ _ _ _ _ R) as [V L]; clear R;
      repeat match goal with
      | X: Clight.eval_expr ge e le m a' _ |- _ => apply V in X
      | X: Clight.eval_lvalue ge e le m a' _ _ _ |- _ => apply L in X
      end;
      rewrite ?T in *; clear V L T; name a a'
  | R: list_forall2 (reads ?ge ?e ?le ?m) ?al ?al', X: Clight.eval_exprlist ?ge ?e ?le ?m ?al' _ _ |- _ =>
      apply (reads_evals _ _ _ _ _ _ R) in X; clear R; name al al'
  end.

Ltac inv_loose H :=
  let R := fresh "RD" in let ST := fresh "ST" in
  let zs := fresh "zs" in let zr := fresh "zr" in let zt := fresh "zt" in let zn := fresh "zn" in
  inversion H as [? zs zr ? ? ? ? zt zn R ST | ? ? ? ? zt zn ST | ? zr ? zt zn ST]; clear H; subst;
  unfold step2 in ST; inv ST;
  try (match type of R with reads_in _ _ _ _ _ ?x => is_var x;
       match goal with D: x = _ \/ x = _ |- _ =>
         apply reads_in_jump in R; [ | first [left; exact D | right; exact D]]; subst end end);
  lazymatch goal with
  | R: reads_in _ _ _ _ ?s _ |- _ =>
      tryif is_var s then
        (apply reads_in_shape in R; cbn beta iota in R;
         repeat match type of R with
         | exists _, _ => let x := fresh "a" in destruct R as [x R]
         | _ = _ /\ _ => let E := fresh "RE" in destruct R as [E R]; subst s
         end;
         try (match type of R with _ = _ => subst s end);
         repeat match goal with
         | X: reads _ _ _ _ _ _ /\ _ |- _ => destruct X
         end; loosen named)
      else
        (apply reads_in_both in R; cbn beta iota in R;
         repeat match type of R with
         | ?x = _ /\ _ => let E := fresh "RE" in destruct R as [E R]; first [subst x | clear E]
         end;
         try (match type of R with _ = _ => first [discriminate R | inversion R; clear R; subst] end);
         repeat match goal with
         | X: reads _ _ _ _ _ _ /\ _ |- _ => destruct X
         end; loosen plain)
  | _ => idtac
  end.

(** For a claim about [sources op]: looks at each case. *)

Ltac by_sources op :=
  unfold sources in *; destruct op; try contradiction;
  [destruct (classify_add _ _) | destruct (classify_sub _ _) | .. ]; simpl in *; try contradiction;
  rewrite ?app_nil_r, ?in_app_iff in *.
