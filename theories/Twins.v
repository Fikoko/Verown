(** * Functions that return one of their arguments

  Which of its arguments does [char *longer(char *p, char *q)] return? No signature can say this: [-> borrow p] is wrong if it returns [q]. But if such a
  function changes nothing, the program can be written in another way. There, a second function does the same, and returns nothing. Then

<<
    r = longer(a, b);        becomes        longer'(a, b);  if (?) r = a; else r = b;
>>

  The checker follows both ways, so it knows on each of them which pointer [r] is.

  This works for functions that only read memory: they have no assignments except to temporaries, have no local variables in memory, and call only functions without a body that
  change nothing, by the same assumption as in [Fields]. All that they return has to come from the parameters, or be [NULL].

  The theorem [twinned_covers] says that every run of the program is a run of the new one, with the same memory and variables. Only inside of such a function, the
  new program is in the second function. *)

From Stdlib Require Import String.
From compcert Require Import Coqlib Maps AST Integers Values Memory Globalenvs Events.
From compcert Require Import Smallstep Linking Ctypes Cop Clight.
From Verown Require Import Loose Bodies Plain Once Conditions Fields Outcomes.
Local Open Scope list_scope.

(** ** Which functions *)

(** The value of [a] is one of the temporaries [D], or [NULL] if [z]. *)

Fixpoint derives (z: bool) (D: ids) (a: expr) : bool :=
  match a with
  | Etempvar x ty => is_ptr ty && mem x D
  | Ecast (Econst_int n (Tint I32 _ _)) ty => is_ptr ty && z && Int.eq n Int.zero
  | Ecast a ty => is_ptr ty && derives z D a
  | _ => false
  end.

(** [s] changes no memory, sets the temporaries [D] only to each other, and returns one of them. [reader] are the functions that it may call. *)

Fixpoint pure (reader: ident -> bool) (z: bool) (D: ids) (s: statement) : bool :=
  match s with
  | Sskip | Sbreak | Scontinue => true
  | Sset x a => negb (mem x D) || derives z D a
  | Scall o (Evar g (Tfunction _ _ _)) _ => reader g && match o with Some x => negb (mem x D) | None => true end
  | Ssequence a b | Sifthenelse _ a b | Sloop a b => pure reader z D a && pure reader z D b
  | Sreturn (Some a) => derives z D a
  | _ => false
  end.

(** The end of [s] is not reached. *)

Fixpoint returns (s: statement) : bool :=
  match s with
  | Sreturn (Some _) => true
  | Ssequence a b => returns a || returns b
  | Sifthenelse _ a b => returns a && returns b
  | _ => false
  end.

(** The same without a result. *)

Fixpoint blank (s: statement) : statement :=
  match s with
  | Sreturn (Some _) => Sreturn None
  | Ssequence a b => Ssequence (blank a) (blank b)
  | Sifthenelse c a b => Sifthenelse c (blank a) (blank b)
  | Sloop a b => Sloop (blank a) (blank b)
  | _ => s
  end.

Definition blank_function (f: function) : function :=
  {| fn_return := fn_return f; fn_callconv := fn_callconv f; fn_params := fn_params f;
     fn_vars := fn_vars f; fn_temps := fn_temps f; fn_body := blank (fn_body f) |}.

Definition same_expr (a b: expr) : bool := proj_sumbool (expr_eq a b).

(** [s'] is [blank s], if [s] is [pure]. *)

Fixpoint mirrors (s s': statement) : bool :=
  match s, s' with
  | Sskip, Sskip | Sbreak, Sbreak | Scontinue, Scontinue => true
  | Sset x a, Sset x' a' => proj_sumbool (peq x x') && same_expr a a'
  | Scall o a l, Scall o' a' l' => proj_sumbool (option_eq peq o o') && same_expr a a' && proj_sumbool (list_eq_dec expr_eq l l')
  | Sreturn (Some _), Sreturn None => true
  | Ssequence a b, Ssequence a' b' | Sloop a b, Sloop a' b' => mirrors a a' && mirrors b b'
  | Sifthenelse c a b, Sifthenelse c' a' b' => same_expr c c' && mirrors a a' && mirrors b b'
  | _, _ => false
  end.

Definition var_eq: forall x y: ident * type, {x = y} + {x <> y}.
Proof. decide equality; [apply type_eq | apply peq]. Defined.

Definition same_vars (l l': list (ident * type)) : bool := proj_sumbool (list_eq_dec var_eq l l').

(** The temporaries that a result can come from. This is a guess: [pure] checks it. *)

Fixpoint feeds (s: statement) (D: ids) : ids :=
  match s with
  | Sset x a => if mem x D then add_all (temps_of a) D else D
  | Sreturn (Some a) => add_all (temps_of a) D
  | Ssequence a b | Sifthenelse _ a b | Sloop a b => feeds a (feeds b D)
  | _ => D
  end.

Fixpoint numbers (D: ids) (i: nat) (params: list (ident * type)) : list nat :=
  match params with
  | nil => nil
  | (x, _) :: l => if mem x D then i :: numbers D (S i) l else numbers D (S i) l
  end.

(** The second function, the arguments that the first may return, and whether it may return [NULL]. *)

Record twin : Type := mk_twin { other : ident; picks : list nat; nulls : bool }.

Definition fits (reader: ident -> bool) (y: ident) (f g: function) : option twin :=
  let D := Nat.iter 8 (feeds (fn_body f)) (PTree.empty _) in
  let z := negb (pure reader false D (fn_body f)) in
  let l := numbers D 0 (fn_params f) in
  if pure reader z D (fn_body f) && returns (fn_body f) && mirrors (fn_body f) (fn_body g)
     && is_ptr (fn_return f) && proj_sumbool (type_eq (type_of_function f) (type_of_function g))
     && same_vars (fn_params f) (fn_params g) && same_vars (fn_temps f) (fn_temps g)
     && same_vars (fn_vars f) nil && same_vars (fn_vars g) nil
     && Nat.leb 2 (length l)
  then Some (mk_twin y l z) else None.

Definition reads_only (readers: list string) (t: PTree.t (globdef fundef type)) (g: ident) : bool :=
  match t!g with Some (Gfun (External ef _ _ _)) => is_reader readers ef | _ => false end.

Section PROGRAM.

Variable readers: list string.
Variable pairs: PTree.t ident.
Variable t: PTree.t (globdef fundef type).

Definition twin_of (x: ident) : option twin :=
  match pairs!x with
  | Some y =>
      match t!x, t!y with
      | Some (Gfun (Internal f)), Some (Gfun (Internal g)) => fits (reads_only readers t) y f g
      | _, _ => None
      end
  | None => None
  end.

(** ** The new program *)

(** Expressions with the same value after a function that changes nothing. *)

Fixpoint steady (a: expr) : bool :=
  match a with
  | Econst_int _ _ | Econst_float _ _ | Econst_single _ _ | Econst_long _ _ | Etempvar _ _ | Evar _ _ | Esizeof _ _ | Ealignof _ _ => true
  | Eaddrof a _ | Ederef a _ | Efield a _ _ => steady a
  | Ecast a ty => steady a && unlimited ty
  | Ebinop op a b _ => negb (comparing op) && steady a && steady b
  | Eunop _ _ _ => false
  end.

Definition null : expr := Ecast (Econst_int Int.zero (Tint I32 Signed noattr)) any_pointer.

(** The arguments [l], as the function gets them. *)

Fixpoint picked (tys: list type) (al: list expr) (l: list nat) : option (list expr) :=
  match l with
  | nil => Some nil
  | i :: l =>
      match nth_error al i, nth_error tys i, picked tys al l with
      | Some a, Some ty, Some l' => if steady a && is_ptr ty then Some (Ecast a ty :: l') else None
      | _, _, _ => None
      end
  end.

(** [x] is one of these. *)

Fixpoint choice (x: ident) (l: list expr) : statement :=
  match l with
  | nil => Sskip
  | a :: nil => Sset x a
  | a :: l => Sifthenelse any_outcome (Sset x a) (choice x l)
  end.

Definition twin_call (vs: list ident) (o: option ident) (a: expr) (al: list expr) : statement :=
  match a with
  | Evar f (Tfunction tys ty cc) =>
      match twin_of f with
      | Some w =>
          match match o with Some _ => picked tys al (picks w) | None => Some nil end with
          | Some l =>
              if proj_sumbool (in_dec ident_eq f vs) || proj_sumbool (in_dec ident_eq (other w) vs) then Scall o a al
              else Ssequence (Scall None (Evar (other w) (Tfunction tys ty cc)) al)
                             (match o with Some x => choice x (if nulls w then null :: l else l) | None => Sskip end)
          | None => Scall o a al
          end
      | None => Scall o a al
      end
  | _ => Scall o a al
  end.

Fixpoint twin_stmt (vs: list ident) (s: statement) : statement :=
  match s with
  | Scall o a al => twin_call vs o a al
  | Ssequence s1 s2 => Ssequence (twin_stmt vs s1) (twin_stmt vs s2)
  | Sifthenelse a s1 s2 => Sifthenelse a (twin_stmt vs s1) (twin_stmt vs s2)
  | Sloop s1 s2 => Sloop (twin_stmt vs s1) (twin_stmt vs s2)
  | Sswitch a sl => Sswitch a (twin_cases vs sl)
  | Slabel l s => Slabel l (twin_stmt vs s)
  | _ => s
  end
with twin_cases (vs: list ident) (sl: labeled_statements) : labeled_statements :=
  match sl with LSnil => LSnil | LScons n s sl => LScons n (twin_stmt vs s) (twin_cases vs sl) end.

Definition twin_function (f: function) : function :=
  {| fn_return := fn_return f; fn_callconv := fn_callconv f; fn_params := fn_params f;
     fn_vars := fn_vars f; fn_temps := fn_temps f; fn_body := twin_stmt (var_names (fn_vars f)) (fn_body f) |}.

Definition twin_fundef (fd: fundef) : fundef :=
  match fd with Internal f => Internal (twin_function f) | External _ _ _ _ => fd end.

Fixpoint twin_cont (vs: list ident) (k: cont) : cont :=
  match k with
  | Kstop => Kstop
  | Kseq s k => Kseq (twin_stmt vs s) (twin_cont vs k)
  | Kloop1 s1 s2 k => Kloop1 (twin_stmt vs s1) (twin_stmt vs s2) (twin_cont vs k)
  | Kloop2 s1 s2 k => Kloop2 (twin_stmt vs s1) (twin_stmt vs s2) (twin_cont vs k)
  | Kswitch k => Kswitch (twin_cont vs k)
  | Kcall o f e le k => Kcall o (twin_function f) e le (twin_cont (var_names (fn_vars f)) k)
  end.

End PROGRAM.

Definition twin_defs (readers: list string) (pairs: list (ident * ident)) (defs: list (ident * globdef fundef type)) : list (ident * globdef fundef type) :=
  let m := PTree_Properties.of_list pairs in let t := PTree_Properties.of_list defs in
  map (transform_program_globdef (twin_fundef readers m t)) defs.

Definition twinned (readers: list string) (pairs: list (ident * ident)) (p: program) : program :=
  {| prog_defs := twin_defs readers pairs (prog_defs p); prog_public := prog_public p; prog_main := prog_main p;
     prog_types := prog_types p; prog_comp_env := prog_comp_env p; prog_comp_env_eq := prog_comp_env_eq p |}.

(** The second functions, which the original program has and does not call. *)

Definition with_twins (pairs: list (ident * ident)) (defs: list (ident * globdef fundef type)) : list (ident * globdef fundef type) :=
  let t := PTree_Properties.of_list defs in
  defs ++ flat_map (fun x => match t!(fst x) with
    | Some (Gfun (Internal f)) => (snd x, Gfun (Internal (blank_function f))) :: nil | _ => nil end) pairs.

(** Those of [pairs] for which there is a second function that fits. *)

Definition twins_in (readers: list string) (pairs: list (ident * ident)) (p: program) : list (ident * twin) :=
  let m := PTree_Properties.of_list pairs in let t := PTree_Properties.of_list (prog_defs p) in
  flat_map (fun x => match twin_of readers m t (fst x) with Some w => (fst x, w) :: nil | None => nil end) pairs.

(** ** Expressions *)

Section KEPT.

Variables (ge: genv) (e: env) (le: temp_env) (m m': Mem.mem).
Hypothesis kept: Mem.unchanged_on (fun _ _ => True) m m'.

Lemma load_kept: forall c b o v, Mem.load c m b o = Some v -> Mem.load c m' b o = Some v.
Proof. intros. eapply Mem.load_unchanged_on; eauto; simpl; auto. Qed.

Lemma loadv_kept: forall c a v, Mem.loadv c m a = Some v -> Mem.loadv c m' a = Some v.
Proof. intros * L. destruct a; try discriminate. simpl in *. destruct (zle _ _); [apply load_kept; exact L | discriminate]. Qed.

Lemma deref_kept: forall ty b o bf v, deref_loc ty m b o bf v -> deref_loc ty m' b o bf v.
Proof.
  intros * D. inv D; [eapply deref_loc_value | apply deref_loc_reference | apply deref_loc_copy | apply deref_loc_bitfield]; eauto using loadv_kept.
  match goal with X: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv X end. constructor; auto using loadv_kept.
Qed.

Lemma eval_kept: forall a, steady a = true ->
  (forall v, Clight.eval_expr ge e le m a v -> Clight.eval_expr ge e le m' a v)
  /\ (forall b o bf, Clight.eval_lvalue ge e le m a b o bf -> Clight.eval_lvalue ge e le m' a b o bf).
Proof.
  assert (UP: forall a, (forall b o bf, Clight.eval_lvalue ge e le m a b o bf -> Clight.eval_lvalue ge e le m' a b o bf) ->
    forall b o bf v, Clight.eval_lvalue ge e le m a b o bf -> deref_loc (typeof a) m b o bf v -> Clight.eval_expr ge e le m' a v)
    by (intros; eapply Clight.eval_Elvalue; eauto using deref_kept).
  induction a; intros S; simpl in S; try discriminate; rewrite ?andb_true_iff in S; repeat match goal with X: _ /\ _ |- _ => destruct X end;
  repeat match goal with IH: ?x = true -> _, X: ?x = true |- _ => destruct (IH X); clear IH end.
  all: match goal with |- context [Clight.eval_expr _ _ _ _ ?x _] =>
      assert (L: forall b1 o1 bf1, Clight.eval_lvalue ge e le m x b1 o1 bf1 -> Clight.eval_lvalue ge e le m' x b1 o1 bf1) end;
    [ intros * L; inv L; first [apply eval_Evar_global; auto; fail | eapply eval_Efield_union; eauto; fail | econstructor; eauto] | split; [ | exact L]; intros * E; inv E; try (econstructor; eauto; fail); try (eapply UP; eauto; fail)].
  - econstructor; eauto. match goal with X: sem_binary_operation _ _ _ _ _ _ _ = _ |- _ => rewrite <- X end. apply calculates. apply negb_true_iff. assumption.
  - econstructor; eauto. match goal with X: sem_cast _ _ _ _ = _ |- _ => rewrite <- X end. apply unlimited_cast; assumption.
Qed.

Lemma steady_constant: forall v ty c, constant v ty = Some c -> steady c = true.
Proof. intros * C. destruct v; inv C; reflexivity. Qed.

Lemma steady_reads: forall a a', reads ge e le m a a' -> steady a = true -> steady a' = true /\ reads ge e le m' a a'.
Proof.
  induction 1; intros S; simpl in S; rewrite ?andb_true_iff in S; repeat match goal with X: _ /\ _ |- _ => destruct X end; try discriminate;
  repeat match goal with IH: ?x = true -> _, X: ?x = true |- _ => destruct (IH X); clear IH end.
  all: try (split; [simpl; rewrite ?andb_true_iff; auto | constructor; auto]; fail).
  - split; [eapply steady_constant; eauto | ]. eapply reads_answer; eauto; try (apply eval_kept; assumption).
    match goal with X: sem_binary_operation _ _ _ _ _ _ _ = None |- _ => rewrite <- X end. apply calculates. apply negb_true_iff; assumption.
  - assert (SA: steady a = true).
    { match goal with X: In a (sources _ _ _ _ _) |- _ => rename X into I end. destruct op; try contradiction; simpl in I;
      repeat match type of I with context [match ?t with _ => _ end] => destruct t end; simpl in I; intuition (subst; auto). }
    split; [simpl; rewrite SA; reflexivity | ]. eapply reads_pointer; eauto; try (apply eval_kept; simpl; rewrite ?SA; auto; fail).
    match goal with X: sem_binary_operation _ _ _ _ _ _ _ = None |- _ => rewrite <- X end. apply calculates. apply negb_true_iff; assumption.
  - split; [ | eapply reads_number; eauto]. match goal with X: literal ?v _ = _ |- _ => destruct v; inv X; reflexivity end.
Qed.

End KEPT.

(** ** Runs *)

Section TWINS.

Variable readers: list string.
Hypothesis readers_read: forall name sg, In name readers -> only_reads (EF_external name sg).
Variable pairs: list (ident * ident).
Variable p: program.

Local Notation pm := (PTree_Properties.of_list pairs).
Local Notation pt := (PTree_Properties.of_list (prog_defs p)).
Local Notation ge := (globalenv p).
Local Notation tge := (globalenv (twinned readers pairs p)).
Local Notation tw := (twin_of readers pm pt).
Local Notation fdef := (twin_fundef readers pm pt).
Local Notation fn := (twin_function readers pm pt).
Local Notation st := (twin_stmt readers pm pt).
Local Notation cases := (twin_cases readers pm pt).
Local Notation ct := (twin_cont readers pm pt).
Local Notation rd := (reads_only readers pt).

Lemma progmatch: match_program (fun _ f tf => tf = fdef f) eq (program_of_program p) (program_of_program (twinned readers pairs p)).
Proof. exact (match_transform_program fdef (program_of_program p)). Qed.

Lemma same_symbols: forall x, Genv.find_symbol tge x = Genv.find_symbol ge x.
Proof. exact (Genv.find_symbol_transf progmatch). Qed.

Definition same_eval := keep_eval ge tge eq_refl same_symbols.
Definition same_evals := keep_evals ge tge eq_refl same_symbols.
Definition same_alloc := keep_alloc ge tge eq_refl.
Definition same_assign := keep_assign ge tge eq_refl.

Lemma same_type: forall fd, type_of_fundef (fdef fd) = type_of_fundef fd.
Proof. destruct fd; reflexivity. Qed.

Lemma same_received: forall fd tys vl, received (fdef fd) tys vl = received fd tys vl.
Proof. destruct fd; reflexivity. Qed.

Lemma reads_to: forall e le m a a', reads ge e le m a a' -> reads tge e le m a a'.
Proof.
  induction 1; try (econstructor; eauto; fail).
- eapply reads_answer; eauto; apply same_eval; auto.
- eapply reads_pointer; eauto; apply same_eval; auto.
Qed.

Lemma reads_list_to: forall e le m al al', list_forall2 (reads ge e le m) al al' -> list_forall2 (reads tge e le m) al al'.
Proof. induction 1; constructor; auto using reads_to. Qed.

Lemma reads_in_to: forall e le m s s1, reads_in ge e le m s s1 -> reads_in tge e le m s s1.
Proof. induction 1; constructor; auto using reads_to, reads_list_to. Qed.

Lemma silent: forall s t s', step2 tge s t s' -> star loose_step tge s t s'.
Proof. intros. apply star_one, step2_loose; auto. Qed.

(** *** Statements and continuations *)

Lemma call_cont_same: forall k vs vs', ct vs (call_cont k) = ct vs' (call_cont k).
Proof. induction k; simpl; auto. Qed.

Lemma cont_call: forall k vs, call_cont (ct vs k) = ct vs (call_cont k).
Proof. induction k; simpl; auto. Qed.

Lemma is_call: forall k vs, is_call_cont k -> is_call_cont (ct vs k).
Proof. destruct k; simpl; auto. Qed.

Lemma only_call: forall k vs vs', is_call_cont k -> ct vs k = ct vs' k.
Proof. destruct k; simpl; tauto. Qed.

Lemma seq_same: forall vs sl, st vs (seq_of_labeled_statement sl) = seq_of_labeled_statement (cases vs sl).
Proof. induction sl; simpl; congruence. Qed.

Lemma select_same: forall vs n sl, cases vs (select_switch n sl) = select_switch n (cases vs sl).
Proof.
  intros vs n sl. unfold select_switch.
  assert (D: cases vs (select_switch_default sl) = select_switch_default (cases vs sl)).
  { induction sl as [ | [k | ] s sl IH]; simpl; auto. }
  assert (C: select_switch_case n (cases vs sl) = option_map (cases vs) (select_switch_case n sl)).
  { clear D. induction sl as [ | [k | ] s sl IH]; [reflexivity | | exact IH]. cbn. destruct (zeq k n); [reflexivity | exact IH]. }
  rewrite C. destruct (select_switch_case n sl); simpl; auto.
Qed.

Definition moved (vs: list ident) (y: option (statement * cont)) : option (statement * cont) :=
  match y with Some (s, k) => Some (st vs s, ct vs k) | None => None end.

Lemma choice_label: forall l x al k, find_label l (choice x al) k = None.
Proof. induction al as [ | a [ | b al] IH]; intros; try reflexivity. cbn [choice find_label] in *. apply IH. Qed.

Lemma label_same: forall vs l s k, find_label l (st vs s) (ct vs k) = moved vs (find_label l s k)
with label_cases: forall vs l sl k,
  find_label_ls l (cases vs sl) (ct vs k) = moved vs (find_label_ls l sl k).
Proof.
- intros vs l. induction s; intros k; simpl; auto.
  + unfold twin_call. destruct e; try reflexivity. destruct t; try reflexivity. destruct (tw i) as [w | ]; try reflexivity.
    destruct (match o with Some _ => _ | None => _ end) as [al | ]; try reflexivity. destruct (_ || _); try reflexivity.
    cbn [find_label]. destruct o; [apply choice_label | reflexivity].
  + pose proof (IHs1 (Kseq s2 k)) as Y. cbn [twin_cont] in Y. rewrite Y. clear Y.
    destruct (find_label l s1 _) as [[] | ]; simpl; auto.
  + rewrite IHs1. destruct (find_label l s1 _) as [[] | ]; simpl; auto.
  + pose proof (IHs1 (Kloop1 s1 s2 k)) as Y. cbn [twin_cont] in Y. rewrite Y. clear Y.
    destruct (find_label l s1 _) as [[] | ]; simpl; auto. exact (IHs2 (Kloop2 s1 s2 k)).
  + exact (label_cases vs l l0 (Kswitch k)).
  + destruct (ident_eq l l0); auto.
- intros vs l. induction sl; intros k; simpl; auto.
  rewrite <- seq_same. pose proof (label_same vs l s (Kseq (seq_of_labeled_statement sl) k)) as Y.
  cbn [twin_cont] in Y. rewrite Y. clear Y. destruct (find_label l s _) as [[] | ]; simpl; auto.
Qed.

Lemma label_declares: forall l s k s' k', find_label l s k = Some (s', k') -> declares k -> declares k'
with label_cases_declares: forall l sl k s' k', find_label_ls l sl k = Some (s', k') -> declares k -> declares k'.
Proof.
- intros l. induction s; intros k s' k' F Q; simpl in F; try discriminate.
  + destruct (find_label l s1 _) as [[] | ] eqn:Y; [inv F; eapply IHs1 | eapply IHs2]; eauto.
  + destruct (find_label l s1 _) as [[] | ] eqn:Y; [inv F; eapply IHs1 | eapply IHs2]; eauto.
  + destruct (find_label l s1 _) as [[] | ] eqn:Y; [inv F; eapply IHs1 | eapply IHs2]; eauto.
  + eapply label_cases_declares; eauto.
  + destruct (ident_eq l l0); [inv F; auto | eauto].
- intros l. induction sl; intros k s' k' F Q; simpl in F; try discriminate.
  destruct (find_label l s _) as [[] | ] eqn:Y; [inv F; eapply label_declares | eapply IHsl]; eauto.
Qed.

(** *** In the function *)

Definition jumps (s: statement) : bool := match s with Sbreak | Scontinue => true | _ => false end.

Fixpoint pure_cont (z: bool) (D: ids) (k: cont) : bool :=
  match k with
  | Kseq s k => pure rd z D s && pure_cont z D k
  | Kloop1 a b k | Kloop2 a b k => pure rd z D a && pure rd z D b && pure_cont z D k
  | Kcall _ _ _ _ _ => true
  | _ => false
  end.

(** If the statement before [k] ends, the function returns. *)

Fixpoint ends (k: cont) : bool :=
  match k with Kseq s k => returns s || ends k | Kloop1 _ _ _ | Kloop2 _ _ _ => true | _ => false end.

Fixpoint outs (k: cont) : bool :=
  match k with Kseq _ k => outs k | Kloop1 _ _ k | Kloop2 _ _ k => outs k && ends k | _ => true end.

Definition goes (s: statement) (k: cont) : bool := outs k && (jumps s || returns s || ends k).

Fixpoint blank_cont (kt: cont) (k: cont) : cont :=
  match k with
  | Kseq s k => Kseq (blank s) (blank_cont kt k)
  | Kloop1 a b k => Kloop1 (blank a) (blank b) (blank_cont kt k)
  | Kloop2 a b k => Kloop2 (blank a) (blank b) (blank_cont kt k)
  | _ => kt
  end.

Lemma mirrors_blank: forall s s' z D, mirrors s s' = true -> pure rd z D s = true -> s' = blank s.
Proof.
  induction s; intros s' z D M P; destruct s'; simpl in M; try discriminate; simpl in P; try discriminate;
  repeat (match goal with
    | X: _ && _ = true |- _ => apply andb_true_iff in X; destruct X
    | X: proj_sumbool _ = true |- _ => apply proj_sumbool_true in X; subst
    | X: same_expr _ _ = true |- _ => apply proj_sumbool_true in X; subst
    | X: context [match ?o with Some _ => _ | None => _ end] |- _ => is_var o; destruct o; try discriminate
    end); try reflexivity; simpl; f_equal; eauto.
Qed.

(** The second function is not changed by the new program. *)

Lemma reader_has_no_twin: forall g, rd g = true -> tw g = None.
Proof.
  unfold reads_only, twin_of. intros g R. destruct (pm!g) as [y | ]; auto. match type of R with match ?t with _ => _ end = _ => destruct t as [[[f1 | ef tys ty cc] | ] | ] eqn:E; try discriminate R end.
  reflexivity.
Qed.

Lemma blank_same: forall vs z D s, pure rd z D s = true -> st vs (blank s) = blank s.
Proof.
  intros vs z D. induction s; intros P; simpl in P; try discriminate; rewrite ?andb_true_iff in P; repeat match goal with X: _ /\ _ |- _ => destruct X end; simpl; auto;
  try (f_equal; auto; fail).
- destruct e; try discriminate. destruct t; try discriminate. apply andb_true_iff in P. destruct P as [P _]. unfold twin_call.
  rewrite (reader_has_no_twin _ P). reflexivity.
- destruct o; [reflexivity | discriminate].
Qed.

(** The values that it can return: [NULL], and those of some arguments. *)

Definition result_of (w: twin) (args: list val) (v: val) : Prop :=
  (nulls w = true /\ v = Vnullptr) \/ exists i, In i (picks w) /\ nth_error args i = Some v.

Definition holding (R: val -> Prop) (D: ids) (le: temp_env) : Prop := forall x v, mem x D = true -> le!x = Some v -> v = Vundef \/ R v.

Lemma derives_reads: forall z D a e le m a', derives z D a = true -> reads tge e le m a a' -> a' = a.
Proof.
  intros z D. induction a; intros e le m a' S R; simpl in S; try discriminate; inv R; auto.
  destruct a; try discriminate; try (apply andb_true_iff in S; destruct S as [_ S]; f_equal; eapply IHa; eauto; fail).
  f_equal. match goal with X: reads _ _ _ _ _ _ |- _ => inv X; auto end.
Qed.

Lemma zero_cast: forall si a ty m v, is_ptr ty = true -> sem_cast (Vint Int.zero) (Tint I32 si a) ty m = Some v -> v = Vnullptr.
Proof. intros * P C. destruct ty; try discriminate. unfold sem_cast in C. cbn in C. inv C. destruct si; reflexivity. Qed.

Lemma undef_cast: forall ty ty' m v, is_ptr ty = true -> is_ptr ty' = true -> sem_cast Vundef ty ty' m = Some v -> False.
Proof. intros * P Q C. destruct ty; try discriminate. destruct ty'; try discriminate. Qed.

Lemma cast_derives: forall z D a ty, derives z D (Ecast a ty) = true ->
  is_ptr ty = true /\ ((exists si at', a = Econst_int Int.zero (Tint I32 si at') /\ z = true) \/ derives z D a = true).
Proof.
  intros z D a ty S. destruct a as [n u | | | | | | | | | | | | | ]; simpl in S; try (rewrite andb_false_r in S; discriminate); try (apply andb_true_iff in S; simpl; tauto).
  destruct u as [ | sz si at' | | | | | | | ]; try (rewrite andb_false_r in S; discriminate); destruct sz; try (rewrite andb_false_r in S; discriminate). rewrite !andb_true_iff in S. destruct S as [[P Q] N].
  apply Int.same_if_eq in N. subst n. split; [exact P | left; eauto].
Qed.

Lemma derives_ptr: forall z D a, derives z D a = true -> is_ptr (typeof a) = true.
Proof. destruct a; try discriminate; intros S; [simpl in S; apply andb_true_iff in S; tauto | apply cast_derives in S; tauto]. Qed.

Lemma derives_value: forall (R: val -> Prop) z D a, derives z D a = true -> (z = true -> R Vnullptr) ->
  forall e le m v, holding R D le -> Clight.eval_expr tge e le m a v -> v = Vundef \/ R v.
Proof.
  intros R z D a S Z e le m. revert S. induction a; intros S v H E; try discriminate.
- simpl in S. apply andb_true_iff in S. destruct S as [_ S]. inv E; [eauto | match goal with X: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
- apply cast_derives in S. destruct S as [P S]. inv E; [ | match goal with X: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
  destruct S as [(si & at' & -> & Q) | Q].
  + right. match goal with X: Clight.eval_expr _ _ _ _ (Econst_int _ _) _ |- _ => inv X end; [ | match goal with X: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
    match goal with C: sem_cast _ _ _ _ = _ |- _ => simpl in C; apply zero_cast in C; auto; subst end. auto.
  + match goal with X: Clight.eval_expr _ _ _ _ a ?u, C: sem_cast ?u _ _ _ = _ |- _ =>
      destruct (cast_ptr _ _ _ _ _ m (derives_ptr _ _ _ Q) P C) as [-> _]; eapply IHa; eauto end.
Qed.

(** *** The arguments *)

Lemma bound: forall params args le le', bind_parameter_temps params args le = Some le' ->
  forall x v, le'!x = Some v -> le!x = Some v \/ exists i ty, nth_error params i = Some (x, ty) /\ nth_error args i = Some v.
Proof.
  induction params as [ | [y ty] params IH]; intros args le le' B x v G; destruct args as [ | a args]; simpl in B; try discriminate; [inv B; auto | ].
  destruct (IH _ _ _ B _ _ G) as [X | (i & ty' & N1 & N2)]; [ | right; exists (S i), ty'; auto].
  rewrite PTree.gsspec in X. destruct (peq x y); auto. inv X. right. exists O, ty. auto.
Qed.

Lemma undefined: forall temps x v, (create_undef_temps temps)!x = Some v -> v = Vundef.
Proof.
  induction temps as [ | [y ty] l IH]; simpl; intros x v G; [rewrite PTree.gempty in G; discriminate | ].
  rewrite PTree.gsspec in G. destruct (peq x y); [inv G; auto | eauto].
Qed.

Lemma numbers_in: forall D params j i x ty, nth_error params i = Some (x, ty) -> mem x D = true -> In ((j + i)%nat) (numbers D j params).
Proof.
  induction params as [ | [y t] l IH]; intros j i x ty N M; destruct i; try discriminate; simpl in *.
- inv N. rewrite M, Nat.add_0_r. left; auto.
- specialize (IH (S j) _ _ _ N M). rewrite Nat.add_succ_comm in IH. destruct (mem y D); [right | ]; auto.
Qed.

(** The function returns to a caller that then chooses. *)

Definition unchanged := Mem.unchanged_on (fun _ _ => True).

Inductive lands (R: val -> Prop) (m: Mem.mem) : cont -> cont -> Prop :=
  | lands_call: forall o f e le k C, declared f e -> declares k ->
      (forall v m', R v -> unchanged m m' ->
        star loose_step tge (State (fn f) C (ct (var_names (fn_vars f)) k) e le m') E0
                            (State (fn f) Sskip (ct (var_names (fn_vars f)) k) e (set_opttemp o v le) m')) ->
      lands R m (Kcall o f e le k) (Kcall None (fn f) e le (Kseq C (ct (var_names (fn_vars f)) k))).

Lemma picked_right: forall tys more al l ps, picked tys al l = Some ps ->
  forall e le m m' al' vl, list_forall2 (reads tge e le m) al al' -> Clight.eval_exprlist tge e le m al' (tys ++ more) vl -> unchanged m m' ->
  forall i v, In i l -> nth_error vl i = Some v ->
  exists a a', In a ps /\ reads tge e le m' a a' /\ Clight.eval_expr tge e le m' a' v.
Proof.
  induction l as [ | j l IH]; intros ps P e le m m' al' vl RL EL U i v I N; [contradiction | ].
  cbn [picked] in P. destruct (nth_error al j) as [a | ] eqn:N1; try discriminate. destruct (nth_error tys j) as [ty | ] eqn:N2; try discriminate.
  destruct (picked tys al l) as [ps1 | ] eqn:P1; try discriminate. destruct (steady a && is_ptr ty) eqn:SP; inv P. apply andb_true_iff in SP. destruct SP as [ST PT].
  destruct I as [<- | I].
  2: { destruct (IH _ eq_refl _ _ _ _ _ _ RL EL U _ _ I N) as (b & b' & X & Y). exists b, b'. split; [right; auto | auto]. }
  clear IH P1. assert (Q: exists a' v1, reads tge e le m a a' /\ Clight.eval_expr tge e le m a' v1 /\ sem_cast v1 (typeof a') ty m = Some v).
  { assert (N3: nth_error (tys ++ more) j = Some ty) by (rewrite nth_error_app1; auto; apply nth_error_Some; congruence). clear N2.
    revert al al' vl RL EL N1 N3 N. generalize (tys ++ more) as ts. induction j; intros ts al al' vl RL EL N1 N3 N; inv RL; try discriminate; inv EL; try discriminate; simpl in *.
    - inv N1. inv N3. inv N. eauto.
    - eapply IHj; eauto. }
  destruct Q as (a' & v1 & RA & EA & CA). exists (Ecast a ty), (Ecast a' ty). split; [left; auto | ].
  destruct (steady_reads _ _ _ _ _ U _ _ RA ST) as [ST' RA']. split; [apply reads_cast; exact RA' | ].
  econstructor; [apply (eval_kept _ _ _ _ _ U _ ST'); exact EA | ].
  rewrite <- CA. apply unlimited_cast. destruct ty; try discriminate; reflexivity.
Qed.

Lemma choice_right: forall x f k e le m v l, (exists a a', In a l /\ reads tge e le m a a' /\ Clight.eval_expr tge e le m a' v) ->
  star loose_step tge (State f (choice x l) k e le m) E0 (State f Sskip k e (PTree.set x v le) m).
Proof.
  intros x f k e le m v. induction l as [ | b l IH]; intros (a & a' & I & RA & EA); [contradiction | ].
  assert (SET: a = b -> star loose_step tge (State f (Sset x b) k e le m) E0 (State f Sskip k e (PTree.set x v le) m)).
  { intros ->. apply star_one. eapply loose_state; [apply in_set; exact RA | apply full_other; [reflexivity | constructor; exact EA]]. }
  destruct l as [ | c l]; [destruct I as [<- | []]; apply SET; reflexivity | ].
  assert (B: exists b0: bool, star loose_step tge (State f (if b0 then Sset x b else choice x (c :: l)) k e le m) E0 (State f Sskip k e (PTree.set x v le) m)).
  { destruct I as [-> | I]; [exists true; apply SET; reflexivity | exists false; apply IH; eauto]. }
  destruct B as [b0 B]. eapply star_left with (t1 := E0) (t2 := E0); [ | exact B | reflexivity].
  set (n := if b0 then Int.one else Int.zero).
  eapply loose_state with (s1 := Sifthenelse (Econst_int n (Tint I32 Signed noattr)) _ _).
- apply in_if. apply reads_number with (v := Vint n); [ | reflexivity]. exists Mint32; split; reflexivity.
- apply full_other; [reflexivity | ]. eapply Clight.step_ifthenelse with (b := b0); [constructor | ]. destruct b0; reflexivity.
Qed.

(** *** Related states *)

Definition tstate (s: state) : state :=
  match s with
  | State f s k e le m => State (fn f) (st (var_names (fn_vars f)) s) (ct (var_names (fn_vars f)) k) e le m
  | Callstate fd vl k m => Callstate (fdef fd) vl (ct nil k) m
  | Returnstate v k m => Returnstate v (ct nil k) m
  end.

(** In the function [f], or in one that it called. *)

Record inside (R: val -> Prop) (z: bool) (D: ids) (f g: function) (k kt: cont) (le: temp_env) (m1 m: Mem.mem) : Prop := {
  in_vars: fn_vars f = nil /\ fn_vars g = nil /\ is_ptr (fn_return f) = true;
  in_cont: pure_cont z D k = true;
  in_null: z = true -> R Vnullptr;
  in_temps: holding R D le;
  in_caller: lands R m1 (call_cont k) kt;
  in_memory: unchanged m1 m }.

Inductive related : state -> state -> Prop :=
  | rel_same: forall s, fine s -> related s (tstate s)
  | rel_enter: forall f g y w args k kt m, twin_of readers pm pt y = Some w -> pt!y = Some (Gfun (Internal f)) -> pt!(other w) = Some (Gfun (Internal g)) ->
      lands (result_of w args) m k kt -> related (Callstate (Internal f) args k m) (Callstate (Internal (fn g)) args kt m)
  | rel_in: forall R z D f g s k kt le m1 m, inside R z D f g k kt le m1 m -> pure rd z D s = true -> goes s k = true ->
      related (State f s k empty_env le m) (State g (blank s) (blank_cont kt k) empty_env le m)
  | rel_call: forall R z D f g ef tys ty cc vl o k kt le m1 m, inside R z D f g k kt le m1 m -> is_reader readers ef = true -> goes Sskip k = true ->
      match o with Some x => mem x D = false | None => True end ->
      related (Callstate (External ef tys ty cc) vl (Kcall o f empty_env le k) m) (Callstate (External ef tys ty cc) vl (Kcall o g empty_env le (blank_cont kt k)) m)
  | rel_back: forall R z D f g v o k kt le m1 m, inside R z D f g k kt le m1 m -> goes Sskip k = true ->
      match o with Some x => mem x D = false | None => True end ->
      related (Returnstate v (Kcall o f empty_env le k) m) (Returnstate v (Kcall o g empty_env le (blank_cont kt k)) m)
  | rel_leave: forall (R: val -> Prop) v k kt m1 m, lands R m1 k kt -> R v -> unchanged m1 m -> related (Returnstate v k m) (Returnstate Vundef kt m).

(** *** Steps inside *)

Lemma lands_call_cont: forall R m k kt, lands R m k kt -> is_call_cont kt.
Proof. intros * L. inv L. exact Logic.I. Qed.

Lemma blank_call: forall R m kt k, lands R m (call_cont k) kt -> call_cont (blank_cont kt k) = kt.
Proof. induction k; simpl; intros L; auto; inv L; reflexivity. Qed.

Lemma goes_split: forall s k, goes s k = true <-> outs k = true /\ (jumps s = true \/ returns s = true \/ ends k = true).
Proof. intros. unfold goes. rewrite andb_true_iff, !orb_true_iff. tauto. Qed.

Lemma alloc_none: forall g e m e' m', alloc_variables g e m nil e' m' -> e' = e /\ m' = m.
Proof. intros * A. inv A. auto. Qed.

Lemma find_twin: forall e le m x tys ty cc vf fd, e!x = None -> Clight.eval_expr ge e le m (Evar x (Tfunction tys ty cc)) vf ->
  Genv.find_funct ge vf = Some fd -> pt!x = Some (Gfun fd).
Proof. exact (name_found p). Qed.

Lemma holding_set: forall R z D le x a m v, holding R D le -> (z = true -> R Vnullptr) -> negb (mem x D) || derives z D a = true ->
  Clight.eval_expr tge empty_env le m a v -> holding R D (PTree.set x v le).
Proof.
  intros * H Z C E y w M G. rewrite PTree.gsspec in G. destruct (peq y x); [ | eauto]. inv G.
  rewrite M in C. simpl in C. exact (derives_value R z D a C Z _ _ _ _ H E).
Qed.

Lemma holding_other: forall R D le o v, holding R D le -> match o with Some x => mem x D = false | None => True end -> holding R D (set_opttemp o v le).
Proof.
  intros * H N. destruct o as [x | ]; simpl; auto. intros y w M G. rewrite PTree.gsspec in G. destruct (peq y x); [subst; congruence | eauto].
Qed.

Lemma reader_in: forall (t: PTree.t (globdef fundef type)) x fd, t!x = Some (Gfun fd) -> reads_only readers t x = true ->
  exists ef tys ty cc, fd = External ef tys ty cc /\ is_reader readers ef = true.
Proof. unfold reads_only. intros t x fd T R. rewrite T in R. destruct fd as [ | ef tys ty cc]; [discriminate | eauto 6]. Qed.

Lemma reader_is: forall x fd, pt!x = Some (Gfun fd) -> rd x = true -> exists ef tys ty cc, fd = External ef tys ty cc /\ is_reader readers ef = true.
Proof. exact (reader_in pt). Qed.

Ltac inv_own FS :=
  let N := fresh "N" in let ST := fresh "ST" in
  inversion FS as [ | ? ? ? N ST]; subst; try discriminate; unfold step2 in ST; inv ST; try discriminate N;
  try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end).

Lemma inside_step: forall R z D f g s k kt le m1 m t s', inside R z D f g k kt le m1 m -> pure rd z D s = true -> goes s k = true ->
  loose_step ge (State f s k empty_env le m) t s' ->
  exists q, star loose_step tge (State g (blank s) (blank_cont kt k) empty_env le m) t q /\ related s' q.
Proof.
  intros * IN PU GO ST. inversion ST as [? ? s1 ? ? ? ? ? ? RI FS | | ]; subst. clear ST. pose proof (reads_in_to _ _ _ _ _ RI) as RT.
  pose proof IN as [(V1 & V2 & RP) KC NU HO LA ME].
  apply goes_split in GO. destruct GO as [OU GO].
  assert (NEXT: forall s2 k2, pure rd z D s2 = true -> pure_cont z D k2 = true -> call_cont k2 = call_cont k -> goes s2 k2 = true ->
    related (State f s2 k2 empty_env le m) (State g (blank s2) (blank_cont kt k2) empty_env le m)).
  { intros * P1 P2 P3 P4. apply (rel_in R z D f g s2 k2 kt le m1 m); auto. constructor; auto. rewrite P3. exact LA. }
  destruct s; try discriminate PU.
- (* skip *) inv RI. inv_own FS; simpl in KC, GO, OU; try discriminate KC; rewrite ?andb_true_iff in *.
  + eexists. split; [apply silent; constructor | ]. apply NEXT; try tauto; auto. apply goes_split. rewrite orb_true_iff in GO. simpl. intuition discriminate.
  + eexists. split; [apply silent; apply Clight.step_skip_or_continue_loop1; auto | ]. apply (NEXT s2 (Kloop2 s1 s2 k0)); simpl; rewrite ?andb_true_iff; try tauto; auto.
    apply goes_split. simpl. rewrite andb_true_iff. tauto.
  + eexists. split; [apply silent; apply Clight.step_skip_loop2; auto | ]. apply (NEXT (Sloop s1 s2) k0); simpl; rewrite ?andb_true_iff; try tauto; auto.
    apply goes_split. simpl. tauto.
  + exfalso. destruct k; simpl in *; try contradiction; try discriminate; intuition discriminate.
- (* a variable *)
  assert (X: exists a v, s1 = Sset i a /\ reads ge empty_env le m e a /\ Clight.eval_expr ge empty_env le m a v /\ t = E0 /\ s' = State f Sskip k empty_env (PTree.set i v le) m).
  { inv RI; inv_own FS; do 2 eexists; (split; [reflexivity | split; [first [eassumption | apply reads_same] | split; [eassumption | split; reflexivity]]]). }
  destruct X as (a & v & -> & RA & EV & -> & ->). apply same_eval in EV. eexists. split.
  + apply star_one. eapply loose_state; [exact RT | apply full_other; [reflexivity | apply Clight.step_set; exact EV]].
  + apply rel_in with (R := R) (z := z) (D := D) (m1 := m1) (s := Sskip); [ | reflexivity | apply goes_split; simpl in *; intuition discriminate].
    constructor; auto. eapply holding_set with (a := a) (z := z); eauto. simpl in PU. apply orb_true_iff in PU. apply orb_true_iff. destruct PU as [PU | PU]; [auto | right].
    rewrite (derives_reads _ _ _ _ _ _ _ PU (reads_to _ _ _ _ _ RA)). exact PU.
- (* a call *) simpl in PU. destruct e; try discriminate. destruct t0; try discriminate. apply andb_true_iff in PU. destruct PU as [RD OK].
  assert (X: exists al, s1 = Scall o (Evar i (Tfunction l0 t0 c)) al) by (inv RI; eauto; match goal with X: reads _ _ _ _ (Evar _ _) _ |- _ => inv X; eauto end).
  destruct X as [al ->]. inversion FS; subst; [ | discriminate].
  match goal with E: Clight.eval_expr _ _ _ _ (Evar _ _) _, F: Genv.find_funct _ _ = Some _ |- _ =>
    pose proof (find_twin _ _ _ _ _ _ _ _ _ (PTree.gempty _ i) E F) as TF; pose proof (Genv.find_funct_transf progmatch _ F) as F2 end.
  destruct (reader_is _ _ TF RD) as (ef & tys & ty & cc & -> & RE).
  eexists. split.
  + apply star_one. eapply loose_state; [exact RT | ]. eapply full_call; eauto; [apply same_eval; eassumption | apply same_evals; eassumption].
  + eapply rel_call; eauto; [apply goes_split; simpl in *; intuition discriminate | ]. destruct o; auto. apply negb_true_iff. exact OK.
- (* a sequence *) inv RI. inv_own FS. simpl in *. rewrite ?andb_true_iff in *. eexists. split; [apply silent; constructor | ].
  apply (NEXT s2 (Kseq s3 k)); simpl; rewrite ?andb_true_iff; try tauto; auto. apply goes_split. simpl. rewrite !orb_true_iff in *. intuition discriminate.
- (* a condition *) simpl in *. rewrite ?andb_true_iff in *.
  assert (Q: forall b: bool, related (State f (if b then s2 else s3) k empty_env le m) (State g (if b then blank s2 else blank s3) (blank_cont kt k) empty_env le m)).
  { intros b. destruct b; apply NEXT; try tauto; apply goes_split; intuition discriminate. }
  inv RI; inv_own FS; (eexists; split; [ | apply Q]); apply star_one.
  + eapply loose_state; [constructor | apply full_other; [reflexivity | econstructor; [apply same_eval; eassumption | assumption]]].
  + eapply loose_state; [apply in_if; apply reads_to; eassumption | apply full_other; [reflexivity | econstructor; [apply same_eval; eassumption | assumption]]].
- (* a loop *) inv RI. inv_own FS. simpl in *. rewrite ?andb_true_iff in *. eexists. split; [apply silent; constructor | ].
  apply (NEXT s2 (Kloop1 s2 s3 k)); simpl; rewrite ?andb_true_iff; try tauto; auto. apply goes_split. simpl. rewrite andb_true_iff. intuition discriminate.
- (* break *) inv RI. inv_own FS; simpl in KC, GO, OU; try discriminate KC; rewrite ?andb_true_iff in *.
  + eexists. split; [apply silent; constructor | ]. apply NEXT; try tauto; auto. apply goes_split. simpl. tauto.
  + eexists. split; [apply silent; apply Clight.step_break_loop1 | ]. apply (NEXT Sskip k0); try tauto; auto. apply goes_split. simpl. tauto.
  + eexists. split; [apply silent; apply Clight.step_break_loop2 | ]. apply (NEXT Sskip k0); try tauto; auto. apply goes_split. simpl. tauto.
- (* continue *) inv RI. inv_own FS; simpl in KC, GO, OU; try discriminate KC; rewrite ?andb_true_iff in *.
  + eexists. split; [apply silent; constructor | ]. apply NEXT; try tauto; auto. apply goes_split. simpl. tauto.
  + eexists. split; [apply silent; apply Clight.step_skip_or_continue_loop1; auto | ]. apply (NEXT s2 (Kloop2 s1 s2 k0)); simpl; rewrite ?andb_true_iff; try tauto; auto.
    apply goes_split. simpl. rewrite andb_true_iff. tauto.
- (* return *) destruct o as [a | ]; [ | discriminate]. simpl in PU.
  assert (X: s1 = Sreturn (Some a)) by (inv RI; auto; match goal with X: reads _ _ _ _ _ _ |- _ => apply reads_to in X; rewrite (derives_reads _ _ _ _ _ _ _ PU X); auto end).
  subst s1. inv_own FS.
  match goal with X: Mem.free_list _ _ = _ |- _ => rewrite (eq_refl : blocks_of_env ge empty_env = nil) in X; inv X end.
  exists (Returnstate Vundef kt m'). split.
  + apply silent. cbn [blank]. rewrite <- (blank_call _ _ _ _ LA) at 2. constructor. reflexivity.
  + eapply rel_leave; eauto.
    match goal with E: Clight.eval_expr _ _ _ _ _ _, C: sem_cast _ _ _ _ = _ |- _ => apply same_eval in E;
      pose proof (derives_value _ _ _ _ PU NU _ _ _ _ HO E) as [-> | Y];
      [exfalso; eapply undef_cast; [ | | exact C]; [eapply derives_ptr; eauto | exact RP]
      | destruct (cast_ptr _ _ _ _ _ m' (derives_ptr _ _ _ PU) RP C) as [-> _]; exact Y] end.
Qed.

(** *** Other steps *)

Lemma fits_right: forall y f g w, fits rd y f g = Some w -> other w = y /\ exists D,
  picks w = numbers D 0 (fn_params f) /\ pure rd (nulls w) D (fn_body f) = true /\ returns (fn_body f) = true /\ fn_body g = blank (fn_body f)
  /\ is_ptr (fn_return f) = true /\ type_of_function f = type_of_function g /\ fn_params g = fn_params f /\ fn_temps g = fn_temps f
  /\ fn_vars f = nil /\ fn_vars g = nil.
Proof.
  unfold fits. intros y f g w F. set (D := Nat.iter _ _ _) in *. clearbody D. cbv zeta in F. unfold same_vars in F.
  match type of F with (if ?c then _ else _) = _ => destruct c eqn:C; [ | discriminate] end. inv F. rewrite !andb_true_iff in C.
  repeat match goal with X: _ /\ _ |- _ => destruct X | X: proj_sumbool _ = true |- _ => apply proj_sumbool_true in X end.
  split; [reflexivity | ]. exists D. cbn [picks nulls]. repeat (split; [solve [auto | eapply mirrors_blank; eauto] | ]). auto.
Qed.

Lemma twin_right: forall x w, tw x = Some w -> exists f g, pt!x = Some (Gfun (Internal f)) /\ pt!(other w) = Some (Gfun (Internal g)) /\ fits rd (other w) f g = Some w.
Proof.
  assert (Q: forall t: PTree.t (globdef fundef type), forall x w, twin_of readers pm t x = Some w ->
    exists f g, t!x = Some (Gfun (Internal f)) /\ t!(other w) = Some (Gfun (Internal g)) /\ fits (reads_only readers t) (other w) f g = Some w).
  { unfold twin_of. intros t x w T. destruct (pm!x) as [y | ]; try discriminate. destruct (t!x) as [[[f | ] | ] | ]; try discriminate.
    destruct (t!y) as [[[g | ] | ] | ] eqn:E; try discriminate. assert (O: other w = y).
    { revert T. unfold fits. cbv zeta. match goal with |- (if ?c then _ else _) = _ -> _ => destruct c end; intros T; inv T. reflexivity. }
    subst y. exists f, g. auto. }
  exact (Q pt).
Qed.

Lemma enter_step: forall x f g w args k kt m t s', tw x = Some w -> pt!x = Some (Gfun (Internal f)) -> pt!(other w) = Some (Gfun (Internal g)) ->
  lands (result_of w args) m k kt -> loose_step ge (Callstate (Internal f) args k m) t s' ->
  exists q, star loose_step tge (Callstate (Internal (fn g)) args kt m) t q /\ related s' q.
Proof.
  intros * TW D1 D2 LA ST. destruct (twin_right _ _ TW) as (f1 & g1 & E1 & E2 & F). rewrite D1 in E1. rewrite D2 in E2. inv E1. inv E2.
  destruct (fits_right _ _ _ _ F) as (_ & D & PK & PU & RE & BO & RP & TY & PA & TE & V1 & V2).
  inversion ST as [ | ? ? ? ? ? ? ST2 | ]; subst. unfold step2 in ST2. inv ST2.
  match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end.
  match goal with X: alloc_variables _ _ _ _ _ _ |- _ => rename X into AV end. match goal with X: bind_parameter_temps _ _ _ = _ |- _ => rename X into BP end. rewrite V1 in AV. apply alloc_none in AV. destruct AV as [-> ->].
  assert (KC: call_cont k = k /\ blank_cont kt k = kt /\ outs k = true) by (inv LA; auto). destruct KC as (K1 & K2 & K3).
  exists (State (fn g1) (blank (fn_body f1)) (blank_cont kt k) empty_env le m). split.
- apply silent. rewrite K2. replace (blank (fn_body f1)) with (fn_body (fn g1)).
  + apply step_internal_function. constructor; cbn [fn_vars fn_params fn_temps twin_function]; rewrite ?V2, ?PA, ?TE; auto; try constructor.
  + cbn [fn_body twin_function]. rewrite BO. eapply blank_same; eauto.
- apply rel_in with (R := result_of w args) (z := nulls w) (D := D) (m1 := m); auto.
  + constructor; auto; [inv LA; reflexivity | left; auto | | rewrite K1; exact LA | apply Mem.unchanged_on_refl].
    intros y v M G. destruct (bound _ _ _ _ BP _ _ G) as [U | (i & ty & X1 & X2)]; [left; eapply undefined; eauto | right].
    right. exists i. split; auto. rewrite PK. apply (numbers_in _ _ O _ _ _ X1 M).
  + unfold goes. rewrite K3, RE, orb_true_r. reflexivity.
Qed.

Lemma twin_callee: forall x w f g e, tw x = Some w -> pt!x = Some (Gfun (Internal f)) -> pt!(other w) = Some (Gfun (Internal g)) -> e!(other w) = None ->
  exists b, (forall le m, Clight.eval_expr tge e le m (Evar (other w) (type_of_function f)) (Vptr b Ptrofs.zero))
    /\ Genv.find_funct tge (Vptr b Ptrofs.zero) = Some (Internal (fn g)) /\ type_of_fundef (Internal (fn g)) = type_of_function f.
Proof.
  intros * TW D1 D2 N. destruct (twin_right _ _ TW) as (f1 & g1 & E1 & E2 & F). rewrite D1 in E1. rewrite D2 in E2. inv E1. inv E2.
  destruct (fits_right _ _ _ _ F) as (_ & D & _ & _ & _ & _ & _ & TY & _).
  change ((prog_defmap (program_of_program p))!(other w) = Some (Gfun (Internal g1))) in D2. apply Genv.find_def_symbol in D2.
  destruct D2 as (b & SY & DE). apply Genv.find_funct_ptr_iff in DE. exists b. split; [ | split].
- intros. eapply Clight.eval_Elvalue; [apply eval_Evar_global; [exact N | rewrite same_symbols; exact SY] | apply deref_loc_reference; reflexivity].
- exact (Genv.find_funct_transf progmatch (Vptr b Ptrofs.zero) DE).
- symmetry. exact TY.
Qed.

(** A call in the rest of the program. *)

Lemma call_related: forall f o a al k e le m s1 t s', declared f e -> declares k ->
  reads_in ge e le m (Scall o a al) s1 -> full_step ge (State f s1 k e le m) t s' ->
  exists q, star loose_step tge (State (fn f) (twin_call readers pm pt (var_names (fn_vars f)) o a al) (ct (var_names (fn_vars f)) k) e le m) t q /\ related s' q.
Proof.
  intros * DF DK RI FS. set (vs := var_names (fn_vars f)).
  assert (X: exists a' al', s1 = Scall o a' al' /\ reads ge e le m a a' /\ list_forall2 (reads ge e le m) al al') by (inv RI; eauto 8 using reads_same, reads_refl_list).
  destruct X as (a' & al' & -> & RA & RL). inversion FS as [ ? ? ? ? ? ? ? ? tys ty cc more vf vl fd CF EA EL FF TF MO | ? ? ? N ? ]; subst; [ | discriminate N].
  pose proof (reads_to _ _ _ _ _ RA) as RA2. pose proof (reads_list_to _ _ _ _ _ RL) as RL2.
  assert (SAME: star loose_step tge (State (fn f) (Scall o a al) (ct vs k) e le m) E0 (Callstate (fdef fd) (received fd tys vl) (Kcall o (fn f) e le (ct vs k)) m)).
  { apply star_one. eapply loose_state; [apply in_call; eassumption | ]. rewrite <- (same_received fd).
    eapply full_call with (vf := vf) (more := more); eauto; [apply same_eval; auto | apply same_evals; auto | exact (Genv.find_funct_transf progmatch _ FF) | rewrite same_type; auto]. }
  assert (GOOD: exists q, star loose_step tge (State (fn f) (Scall o a al) (ct vs k) e le m) E0 q /\ related (Callstate fd (received fd tys vl) (Kcall o f e le k) m) q).
  { eexists. split; [exact SAME | ]. apply (rel_same (Callstate fd (received fd tys vl) (Kcall o f e le k) m)). simpl. auto. }
  unfold twin_call. destruct a; try exact GOOD. destruct t; try exact GOOD. destruct (tw i) as [w | ] eqn:TW; try exact GOOD.
  destruct (match o with Some _ => _ | None => _ end) as [ps | ] eqn:PS; try exact GOOD.
  destruct (_ || _) eqn:VS; try exact GOOD. clear SAME GOOD. apply orb_false_iff in VS. destruct VS as [V1 V2].
  assert (N1: e!i = None) by (apply DF; destruct (in_dec ident_eq i vs); [discriminate | assumption]).
  assert (N2: e!(other w) = None) by (apply DF; destruct (in_dec ident_eq (other w) vs); [discriminate | assumption]). clear V1 V2.
  assert (a' = Evar i (Tfunction l t c)) by (inv RA; auto). subst a'. simpl in CF. inv CF.
  pose proof (find_twin _ _ _ _ _ _ _ _ _ N1 EA FF) as D1. destruct (twin_right _ _ TW) as (f1 & g1 & E1 & E2 & FI). rewrite D1 in E1. inv E1.
  destruct (twin_callee _ _ _ _ e TW D1 E2 N2) as (b & CE & CF & CT). simpl in TF. rewrite TF in CE, CT.
  set (args := received (Internal f1) tys vl). set (C := match o with Some x => choice x (if nulls w then null :: ps else ps) | None => Sskip end).
  exists (Callstate (Internal (fn g1)) args (Kcall None (fn f) e le (Kseq C (ct vs k))) m). split.
- eapply star_left with (t1 := E0) (t2 := E0); [apply step2_loose; constructor | | reflexivity]. apply star_one.
  eapply loose_state; [apply in_call; [apply reads_same | exact RL2] | ].
  apply (full_call tge (fn f) None (Evar (other w) (Tfunction tys ty cc)) al' (Kseq C (ct vs k)) e le m tys ty cc more (Vptr b Ptrofs.zero) vl (Internal (fn g1))); auto.
  apply same_evals; auto.
- apply rel_enter with (y := i) (w := w); auto. constructor; auto. intros v m' R U. subst C. destruct o as [x | ]; [ | apply star_refl].
  apply choice_right. destruct R as [[Z ->] | (j & I & N)].
  + rewrite Z. exists null, null. split; [left; reflexivity | split; [apply reads_same | ]]. econstructor; [constructor | reflexivity].
  + destruct (picked_right _ more _ _ _ PS _ _ _ m' _ _ RL2 (proj1 (conj (same_evals _ _ _ _ _ _ EL) Logic.I)) U j v I) as (b1 & b2 & I1 & R1 & R2).
    * unfold args, received in N. rewrite <- (firstn_skipn (length tys) vl). rewrite nth_error_app1; auto. apply nth_error_Some. congruence.
    * exists b1, b2. split; auto. destruct (nulls w); [right | ]; auto.
Qed.

(** A step in the rest of the program. *)

Lemma normal_step: forall s t s', fine s -> loose_step ge s t s' -> exists q, star loose_step tge (tstate s) t q /\ related s' q.
Proof.
  intros * FI ST. inversion ST as [f s0 s1 k e le m ? ? RI FS | fd args k m ? ? ST2 | v k m ? ? ST2]; subst; cbn [tstate fine] in *.
- destruct FI as [DF DK]. pose proof (reads_in_to _ _ _ _ _ RI) as RT.
  assert (DONE: forall c, fine s' -> star loose_step tge (State (fn f) (st (var_names (fn_vars f)) s0) (ct (var_names (fn_vars f)) k) e le m) t c -> c = tstate s' ->
    exists q, star loose_step tge (State (fn f) (st (var_names (fn_vars f)) s0) (ct (var_names (fn_vars f)) k) e le m) t q /\ related s' q).
  { intros * G X ->. eexists. split; [exact X | constructor; exact G]. }
  destruct s0; try (inversion RI; subst; inv_own FS; (eapply DONE; [cbn [fine declares] in *; auto; tauto | apply silent; constructor; auto; fail | reflexivity]); fail).
  + (* skip *) inv RI. inv_own FS; cbn [declares] in DK.
    * eapply DONE; [simpl; tauto | apply silent; constructor | reflexivity].
    * eapply DONE; [simpl; tauto | apply silent; apply Clight.step_skip_or_continue_loop1; auto | reflexivity].
    * eapply DONE; [simpl; tauto | apply silent; apply Clight.step_skip_loop2 | reflexivity].
    * eapply DONE; [simpl; auto | apply silent; apply Clight.step_skip_call; [apply is_call; auto | eassumption] | cbn [tstate]; f_equal; apply only_call; auto].
    * eapply DONE; [simpl; tauto | apply silent; apply step_skip_break_switch; auto | reflexivity].
  + (* an assignment *)
    assert (X: exists a1 a2, s1 = Sassign a1 a2) by (inv RI; eauto). destruct X as (a1 & a2 & ->). inv_own FS.
    eapply DONE; [simpl; auto | apply star_one; eapply loose_state; [exact RT | apply full_other; [reflexivity | ]] | reflexivity].
    eapply Clight.step_assign; [apply same_eval; eassumption | apply same_eval; eassumption | eassumption | apply same_assign; eassumption].
  + (* a variable *)
    assert (X: exists a1, s1 = Sset i a1) by (inv RI; eauto). destruct X as (a1 & ->). inv_own FS.
    eapply DONE; [simpl; auto | apply star_one; eapply loose_state; [exact RT | apply full_other; [reflexivity | ]] | reflexivity].
    apply Clight.step_set. apply same_eval; eassumption.
  + (* a call *) eapply call_related; eauto.
  + (* a builtin *)
    assert (X: exists al, s1 = Sbuiltin o e0 l al) by (inv RI; eauto). destruct X as (al & ->). inv_own FS.
    eapply DONE; [simpl; auto | apply star_one; eapply loose_state; [exact RT | apply full_other; [reflexivity | ]] | reflexivity].
    eapply Clight.step_builtin; [apply same_evals; eassumption | eapply external_call_symbols_preserved; [exact (Genv.senv_transf progmatch) | eassumption]].
  + (* a condition *)
    assert (X: exists a1, s1 = Sifthenelse a1 s0_1 s0_2 /\ reads ge e le m e0 a1) by (inv RI; eauto using reads_same). destruct X as (a1 & -> & RA). inv_own FS.
    exists (tstate (State f (if b then s0_1 else s0_2) k e le m)). split; [ | constructor; destruct b; simpl; auto].
    apply star_one. eapply loose_state; [apply in_if; apply reads_to; exact RA | apply full_other; [reflexivity | ]]. cbn [tstate].
    replace (st (var_names (fn_vars f)) (if b then s0_1 else s0_2)) with (if b then st (var_names (fn_vars f)) s0_1 else st (var_names (fn_vars f)) s0_2) by (destruct b; reflexivity).
    eapply Clight.step_ifthenelse; [apply same_eval; eassumption | assumption].
  + (* return *) destruct o as [a | ].
    * assert (X: exists a1, s1 = Sreturn (Some a1)) by (inv RI; eauto). destruct X as (a1 & ->). inv_own FS.
      eapply DONE; [simpl; auto using ends_in_call, call_declares | apply star_one; eapply loose_state; [exact RT | apply full_other; [reflexivity | ]] | ].
      -- eapply step_return_1; [apply same_eval; eassumption | eassumption | match goal with X: Mem.free_list _ _ = _ |- _ => exact X end].
      -- cbn [tstate]. rewrite cont_call. f_equal. apply call_cont_same.
    * inv RI. inv_own FS. eapply DONE; [simpl; auto using ends_in_call, call_declares | apply silent; apply step_return_0; eassumption | ].
      cbn [tstate]. rewrite cont_call. f_equal. apply call_cont_same.
  + (* a switch *)
    assert (X: exists a1, s1 = Sswitch a1 l /\ reads ge e le m e0 a1) by (inv RI; eauto using reads_same). destruct X as (a1 & -> & RA). inv_own FS.
    eexists. split; [ | constructor; simpl; auto]. cbn [tstate twin_cont]. rewrite seq_same, select_same.
    apply star_one. eapply loose_state; [apply in_switch; apply reads_to; exact RA | apply full_other; [reflexivity | ]].
    eapply Clight.step_switch; [apply same_eval; eassumption | eassumption].
  + (* goto *) inv RI. inv_own FS. match goal with X: find_label _ _ _ = _ |- _ => rename X into FL end.
    eapply DONE; [simpl; split; [auto | eapply label_declares; eauto using call_declares] | apply silent; constructor | reflexivity].
    rewrite cont_call. cbn [fn_body twin_function]. rewrite label_same, FL. reflexivity.
- destruct FI as [IC DK]. unfold step2 in ST2. inv ST2.
  + match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end.
    exists (tstate (State f (fn_body f) k e le m1)). split; [ | constructor; simpl; split; [ | auto]].
    * cbn [tstate]. rewrite (only_call k (var_names (fn_vars f)) nil) by assumption. apply silent. apply step_internal_function. constructor; auto. apply same_alloc; auto.
    * intros y. match goal with A: alloc_variables _ _ _ _ _ _ |- _ => rewrite (alloc_names _ _ _ _ _ _ A y) end. split; [tauto | auto using PTree.gempty].
  + eexists. split; [apply silent; apply step_external_function; eapply external_call_symbols_preserved; [exact (Genv.senv_transf progmatch) | eassumption] | ].
    apply (rel_same (Returnstate vres k m')). simpl; auto.
- destruct FI as [IC DK]. unfold step2 in ST2. inv ST2. cbn [declares] in DK. eexists. split; [apply silent; constructor | ].
  apply (rel_same (State f Sskip k0 e (set_opttemp optid v le) m)). simpl; tauto.
Qed.

Lemma reader_keeps: forall ef vl m t v m', is_reader readers ef = true -> external_call ef ge vl m t v m' -> unchanged m m'.
Proof.
  intros * R C. destruct ef; try discriminate R. simpl in R. apply existsb_exists in R. destruct R as (n & I & E). apply String.eqb_eq in E. subst n.
  exact (readers_read _ _ I _ _ _ _ _ _ C).
Qed.

Lemma step_related: forall s t s', loose_step ge s t s' -> forall q, related s q -> exists q', star loose_step tge q t q' /\ related s' q'.
Proof.
  intros * ST q RE. inv RE.
- eapply normal_step; eauto.
- eapply enter_step; eauto.
- eapply inside_step; eauto.
- inversion ST as [ | ? ? ? ? ? ? ST2 | ]; subst. unfold step2 in ST2. inv ST2.
  eexists. split; [apply silent; apply step_external_function; eapply external_call_symbols_preserved; [exact (Genv.senv_transf progmatch) | eassumption] | ].
  apply rel_back with (R := R) (z := z) (D := D) (m1 := m1); auto. match goal with X: inside _ _ _ _ _ _ _ _ _ _ |- _ => destruct X end. constructor; auto.
  eapply Mem.unchanged_on_trans; [eassumption | eapply reader_keeps; eauto].
- inversion ST as [ | | ? ? ? ? ? ST2]; subst. unfold step2 in ST2. inv ST2. eexists. split; [apply silent; constructor | ].
  apply rel_in with (R := R) (z := z) (D := D) (m1 := m1) (s := Sskip); auto. match goal with X: inside _ _ _ _ _ _ _ _ _ _ |- _ => destruct X end. constructor; auto. apply holding_other; auto.
- match goal with X: lands _ _ _ _ |- _ => inversion X as [o f e le k0 C DF DK GO]; subst end. inversion ST as [ | | ? ? ? ? ? ST2]; subst. unfold step2 in ST2. inv ST2.
  exists (tstate (State f Sskip k0 e (set_opttemp o v le) m)). split; [ | constructor; simpl; auto].
  eapply star_left with (t1 := E0) (t2 := E0); [apply step2_loose; constructor | | reflexivity].
  eapply star_left with (t1 := E0) (t2 := E0); [apply step2_loose; constructor | | reflexivity]. apply GO; auto.
Qed.

Lemma star_related: forall s t s', star loose_step ge s t s' -> forall q, related s q ->
  exists q', star loose_step tge q t q' /\ related s' q'.
Proof.
  induction 1; intros q R; [exists q; split; [constructor | auto] | ].
  destruct (step_related _ _ _ H _ R) as (q1 & S1 & R1). destruct (IHstar _ R1) as (q2 & S2 & R2).
  exists q2. split; auto. eapply star_trans; eauto.
Qed.

(** *** The same state

  The memory and the variables are the same, and so is the next thing to do. Two things can differ: the function that is called,
  and the result of a function of [pairs], which only has variables in it. *)

Definition begins (s s': statement) : Prop :=
  match s with
  | Scall o a al => s' = s \/ exists f w tys ty cc, a = Evar f (Tfunction tys ty cc) /\ tw f = Some w /\ s' = Scall None (Evar (other w) (Tfunction tys ty cc)) al
  | Sreturn (Some a) => s' = s \/ (s' = Sreturn None /\ exists z D, derives z D a = true)
  | Sassign _ _ | Sset _ _ | Sbuiltin _ _ _ _ | Sreturn None | Sbreak | Scontinue | Sskip | Sgoto _ => s' = s
  | Sifthenelse a _ _ => exists s1 s2, s' = Sifthenelse a s1 s2
  | Sswitch a _ => exists sl, s' = Sswitch a sl
  | Ssequence _ _ => exists s1 s2, s' = Ssequence s1 s2
  | Sloop _ _ => exists s1 s2, s' = Sloop s1 s2
  | Slabel l _ => exists s1, s' = Slabel l s1
  end.

Inductive like : state -> state -> Prop :=
  | like_state: forall f f' s s' k k' e le m, begins s s' -> like (State f s k e le m) (State f' s' k' e le m)
  | like_call: forall fd args k k' m, like (Callstate fd args k m) (Callstate (fdef fd) args k' m)
  | like_twin: forall x w f g args k k' m, tw x = Some w -> pt!x = Some (Gfun (Internal f)) -> pt!(other w) = Some (Gfun (Internal g)) ->
      like (Callstate (Internal f) args k m) (Callstate (fdef (Internal g)) args k' m)
  | like_return: forall v v' k k' m, like (Returnstate v k m) (Returnstate v' k' m).

Lemma related_like: forall s q, related s q -> exists q', star loose_step tge q E0 q' /\ like s q'.
Proof.
  intros * R. inv R; try (eexists; split; [apply star_refl | econstructor; eauto; fail]).
- destruct s as [f s k e le m | fd args k m | v k m]; cbn [tstate]; try (eexists; split; [apply star_refl | constructor]; fail).
  destruct s; try (eexists; split; [apply star_refl | constructor; simpl; eauto; fail]).
  + cbn [twin_stmt]. unfold twin_call.
    assert (SAME: exists q', star loose_step tge (State (fn f) (Scall o e0 l) (ct (var_names (fn_vars f)) k) e le m) E0 q' /\ like (State f (Scall o e0 l) k e le m) q').
    { eexists; split; [apply star_refl | constructor; simpl; auto]. }
    destruct e0; try exact SAME. destruct t; try exact SAME. destruct (tw i) as [w | ] eqn:TW; try exact SAME.
    destruct (match o with Some _ => _ | None => _ end); try exact SAME. destruct (_ || _); try exact SAME.
    eexists. split; [apply star_one, step2_loose; constructor | constructor]. simpl. right. eauto 9.
  + eexists. split; [apply star_refl | constructor]. simpl. destruct o; auto.
- eexists. split; [apply star_refl | constructor]. match goal with |- begins ?x _ => destruct x as [ | | | | | | | | | | [a | ] | | | ] end; simpl in *; eauto; try discriminate.
Qed.

(** Each run of the program is one of the new one. *)

Theorem twinned_covers: forall s0 t s, initial_state p s0 -> star loose_step ge s0 t s ->
  exists q0, initial_state (twinned readers pairs p) q0 /\ exists q, star loose_step tge q0 t q /\ like s q.
Proof.
  intros * I R. inv I. exists (Callstate (fdef f) nil Kstop m0). split.
- apply initial_state_intro with (b := b).
  + exact (Genv.init_mem_transf progmatch H).
  + change (Genv.find_symbol tge (prog_main p) = Some b). rewrite same_symbols. exact H0.
  + exact (Genv.find_funct_ptr_transf progmatch _ H1).
  + rewrite same_type. exact H2.
- destruct (star_related _ _ _ R (Callstate (fdef f) nil Kstop m0)) as (q & S1 & R1).
  + apply (rel_same (Callstate f nil Kstop m0)). simpl. auto.
  + destruct (related_like _ _ R1) as (q' & S2 & L). exists q'. split; auto. eapply star_trans; [exact S1 | exact S2 | rewrite E0_right; reflexivity].
Qed.

End TWINS.
