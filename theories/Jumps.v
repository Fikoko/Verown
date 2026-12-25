(** * Programs without [goto]

  The checker does not follow [goto]. [jumpless p] is [p] without most of them. A [goto] to a label in the last part of a
  function, outside of its loops, is replaced by a copy of the code from the label to the end of the function:

<<
    if (bad) goto done;                 if (bad) { free(p); return r; }
    use(p);                 becomes     use(p);
    done:                               free(p);
    free(p);                            return r;
    return r;
>>

  A copy may contain other [goto]s, to later labels, which are replaced first. If this does not remove all [goto]s of a
  function, then the function stays as it is, and the checker rejects it. That happens for a [goto] back to an earlier label,
  and for a label in a loop or a [switch].

  The theorem [jumpless_covers] says that every run of [p] is a run of [jumpless p], through the same memory. *)

From compcert Require Import Coqlib Maps AST Integers Values Memory Globalenvs Events.
From compcert Require Import Smallstep Linking Ctypes Cop Clight.
From Verown Require Import Loose Plain.

(** ** Replacing them *)

(** [t] has the code to use for each label. *)

Fixpoint unjump (t: PTree.t statement) (s: statement) : statement :=
  match s with
  | Sgoto l => match t!l with Some c => c | None => s end
  | Slabel _ s => unjump t s
  | Ssequence s1 s2 => Ssequence (unjump t s1) (unjump t s2)
  | Sifthenelse a s1 s2 => Sifthenelse a (unjump t s1) (unjump t s2)
  | Sloop s1 s2 => Sloop (unjump t s1) (unjump t s2)
  | Sswitch a sl => Sswitch a (unjump_cases t sl)
  | _ => s
  end
with unjump_cases (t: PTree.t statement) (sl: labeled_statements) : labeled_statements :=
  match sl with LSnil => LSnil | LScons n s sl => LScons n (unjump t s) (unjump_cases t sl) end.

Fixpoint no_jump (s: statement) : bool :=
  match s with
  | Sgoto _ => false
  | Slabel _ s => no_jump s
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => no_jump s1 && no_jump s2
  | Sswitch _ sl => no_jump_cases sl
  | _ => true
  end
with no_jump_cases (sl: labeled_statements) : bool :=
  match sl with LSnil => true | LScons _ s sl => no_jump s && no_jump_cases sl end.

(** The code that runs in [k], until the end of the function. *)

Fixpoint rest (t: PTree.t statement) (k: cont) : option statement :=
  match k with
  | Kstop => Some (Sreturn None)
  | Kseq s k => match rest t k with Some c => Some (Ssequence (unjump t s) c) | None => None end
  | _ => None
  end.

Definition landing (t: PTree.t statement) (body: statement) (l: label) : option statement :=
  match find_label l body Kstop with
  | Some (s, k) => match rest t k with Some c => Some (Ssequence (unjump t s) c) | None => None end
  | None => None
  end.

Fixpoint labels (s: statement) : list label :=
  match s with
  | Slabel l s => l :: labels s
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => labels s1 ++ labels s2
  | Sswitch _ sl => labels_cases sl
  | _ => nil
  end
with labels_cases (sl: labeled_statements) : list label :=
  match sl with LSnil => nil | LScons _ s sl => labels s ++ labels_cases sl end.

(** Copies in copies can make the code much larger. This stops at a size that no function needs. *)

Fixpoint size (s: statement) : Z :=
  match s with
  | Slabel _ s => size s
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => 1 + size s1 + size s2
  | Sswitch _ sl => 1 + size_cases sl
  | _ => 1
  end
with size_cases (sl: labeled_statements) : Z :=
  match sl with LSnil => 0 | LScons _ s sl => size s + size_cases sl end.

Definition add_landing (body: statement) (t: PTree.t statement) (l: label) : PTree.t statement :=
  match t!l with
  | Some _ => t
  | None =>
      match landing t body l with
      | Some c => if no_jump c && (size c <=? 10000) then PTree.set l c t else t
      | None => t
      end
  end.

Fixpoint landings (n: nat) (body: statement) (ls: list label) (t: PTree.t statement) : PTree.t statement :=
  match n with
  | O => t
  | S n => landings n body ls (fold_left (add_landing body) ls t)
  end.

Definition unjumped (body: statement) : statement :=
  let ls := labels body in unjump (landings (length ls) body ls (PTree.empty _)) body.

Definition jumpless_body (body: statement) : statement :=
  let s := unjumped body in if no_jump s then s else body.

Definition jumpless_function (f: function) : function :=
  {| fn_return := fn_return f; fn_callconv := fn_callconv f; fn_params := fn_params f;
     fn_vars := fn_vars f; fn_temps := fn_temps f; fn_body := jumpless_body (fn_body f) |}.

Definition jumpless_fundef (fd: fundef) : fundef :=
  match fd with Internal f => Internal (jumpless_function f) | External _ _ _ _ => fd end.

Definition jumpless_defs (defs: defs_t) : defs_t := map (transform_program_globdef jumpless_fundef) defs.

Definition jumpless (p: program) : program :=
  {| prog_defs := jumpless_defs (prog_defs p);
     prog_public := prog_public p; prog_main := prog_main p; prog_types := prog_types p;
     prog_comp_env := prog_comp_env p; prog_comp_env_eq := prog_comp_env_eq p |}.

(** ** How the states correspond *)

Definition ok (f: function) : bool := no_jump (unjumped (fn_body f)).

Local Notation fn := jumpless_function.
Local Notation fdef := jumpless_fundef.

(** Tables that are made as above. *)

Inductive good (f: function) : PTree.t statement -> Prop :=
  | good_nil: good f (PTree.empty _)
  | good_add: forall t l c, good f t -> landing t (fn_body f) l = Some c -> no_jump c = true ->
      good f (PTree.set l c t).

(** [code f s c]: [c] is what replaces [s] in [f]. *)

Definition code (f: function) (s c: statement) : Prop :=
  if ok f then exists t, good f t /\ c = unjump t s /\ no_jump c = true else c = s.

Definition codes (f: function) (sl cl: labeled_statements) : Prop :=
  if ok f then exists t, good f t /\ cl = unjump_cases t sl /\ no_jump_cases cl = true else cl = sl.

(** What a function does next, in both programs. After a [goto], that is a copy of the rest of the function, and what comes after
  it in the new program is never reached: [follows f k c K], where [K] is what the caller does. *)

Inductive next : function -> cont -> cont -> Prop :=
  | next_stop: forall f, next f Kstop Kstop
  | next_call: forall f o g e le k K, next g k K -> next f (Kcall o g e le k) (Kcall o (fn g) e le K)
  | next_seq: forall f s k c K, code f s c -> next f k K -> next f (Kseq s k) (Kseq c K)
  | next_loop1: forall f s1 s2 k c1 c2 K, code f (Sloop s1 s2) (Sloop c1 c2) -> next f k K ->
      next f (Kloop1 s1 s2 k) (Kloop1 c1 c2 K)
  | next_loop2: forall f s1 s2 k c1 c2 K, code f (Sloop s1 s2) (Sloop c1 c2) -> next f k K ->
      next f (Kloop2 s1 s2 k) (Kloop2 c1 c2 K)
  | next_switch: forall f k K, next f k K -> next f (Kswitch k) (Kswitch K)
  | next_copy: forall f k c K, ok f = true -> follows f k c (call_cont K) -> next f k (Kseq c K)
with follows : function -> cont -> statement -> cont -> Prop :=
  | follows_end: forall f k K, is_call_cont k -> is_call_cont K -> next f k K -> follows f k (Sreturn None) K
  | follows_seq: forall f s k c c' K, code f s c -> follows f k c' K -> follows f (Kseq s k) (Ssequence c c') K.

Scheme next_both := Minimality for next Sort Prop
  with follows_both := Minimality for follows Sort Prop.
Combined Scheme next_follows_ind from next_both, follows_both.

(** A [break] outside of a loop, which C does not allow. The run stops soon. *)

Fixpoint only_seqs (k: cont) : Prop :=
  match k with Kseq _ k => only_seqs k | Kstop | Kcall _ _ _ _ _ => True | _ => False end.

(** The two states have the same memory and variables. *)

Inductive matches : state -> state -> Prop :=
  | match_state: forall f s k e le m c K, code f s c -> next f k K ->
      matches (State f s k e le m) (State (fn f) c K e le m)
  | match_stuck: forall f s k e le m K, s = Sbreak \/ s = Scontinue -> only_seqs k ->
      matches (State f s k e le m) (State (fn f) s K e le m)
  | match_call: forall f fd vl k m K, is_call_cont k -> is_call_cont K -> next f k K ->
      matches (Callstate fd vl k m) (Callstate (fdef fd) vl K m)
  | match_return: forall f v k m K, is_call_cont k -> is_call_cont K -> next f k K ->
      matches (Returnstate v k m) (Returnstate v K m).

Lemma code_shape: forall f s c, code f s c ->
  match s with
  | Ssequence s1 s2 => exists c1 c2, c = Ssequence c1 c2 /\ code f s1 c1 /\ code f s2 c2
  | Sifthenelse a s1 s2 => exists c1 c2, c = Sifthenelse a c1 c2 /\ code f s1 c1 /\ code f s2 c2
  | Sloop s1 s2 => exists c1 c2, c = Sloop c1 c2 /\ code f s1 c1 /\ code f s2 c2
  | Sswitch a sl => exists cl, c = Sswitch a cl /\ codes f sl cl
  | Slabel l s1 => (ok f = true /\ code f s1 c) \/ (ok f = false /\ c = s)
  | Sgoto l => (ok f = true /\ exists t, good f t /\ t!l = Some c) \/ (ok f = false /\ c = s)
  | _ => c = s
  end.
Proof.
  unfold code, codes. intros f s c C. destruct (ok f).
- destruct C as (t & G & -> & N). destruct s; simpl in *; auto;
  try (apply andb_true_iff in N; destruct N; do 2 eexists; split; [reflexivity | ]; eauto 8; fail); eauto 8.
  left. split; auto. exists t. split; auto. destruct (t!l); [reflexivity | discriminate].
- subst c. destruct s; auto; eauto 8.
Qed.

Lemma code_same: forall f s, match s with
  | Ssequence _ _ | Sifthenelse _ _ _ | Sloop _ _ | Sswitch _ _ | Slabel _ _ | Sgoto _ => False | _ => True end -> code f s s.
Proof.
  unfold code; intros f s X. destruct (ok f); auto. exists (PTree.empty _). split; [constructor | ].
  destruct s; try contradiction; auto.
Qed.

Lemma code_loop: forall f s1 s2 c1 c2, code f (Sloop s1 s2) (Sloop c1 c2) -> code f s1 c1 /\ code f s2 c2.
Proof. intros * C. apply code_shape in C. destruct C as (x & y & E & A & B). inv E. auto. Qed.

(** In a loop, both parts come from the same table, so they are kept together. *)

Lemma codes_seq: forall f sl cl, codes f sl cl -> code f (seq_of_labeled_statement sl) (seq_of_labeled_statement cl).
Proof.
  unfold code, codes; intros f sl cl C. destruct (ok f); [ | congruence].
  destruct C as (t & G & -> & N). exists t. split; auto.
  assert (E: seq_of_labeled_statement (unjump_cases t sl) = unjump t (seq_of_labeled_statement sl)).
  { clear. induction sl; simpl; congruence. }
  split; auto. clear E. induction sl; simpl in *; auto.
  apply andb_true_iff in N. destruct N as [-> N]. simpl. auto.
Qed.

Lemma codes_select: forall f n sl cl, codes f sl cl -> codes f (select_switch n sl) (select_switch n cl).
Proof.
  unfold codes; intros f n sl cl C. destruct (ok f); [ | congruence].
  destruct C as (t & G & -> & N). exists t. split; auto. unfold select_switch.
  assert (D: forall sl, no_jump_cases (unjump_cases t sl) = true ->
    select_switch_default (unjump_cases t sl) = unjump_cases t (select_switch_default sl)
    /\ no_jump_cases (unjump_cases t (select_switch_default sl)) = true).
  { clear. induction sl as [ | [k | ] s sl IH]; intros N; auto.
    cbn in N. apply andb_true_iff in N. destruct N as [_ N]. exact (IH N). }
  assert (C: match select_switch_case n sl with
    | Some x => select_switch_case n (unjump_cases t sl) = Some (unjump_cases t x) /\ no_jump_cases (unjump_cases t x) = true
    | None => select_switch_case n (unjump_cases t sl) = None end).
  { clear D. revert N. induction sl as [ | [k | ] s sl IH]; intros N; [reflexivity | | ];
    pose proof N as N'; cbn in N'; apply andb_true_iff in N'; destruct N' as [_ N'].
    - cbn. destruct (zeq k n); [split; [reflexivity | exact N] | exact (IH N')].
    - exact (IH N'). }
  destruct (select_switch_case n sl); [destruct C as [E C]; rewrite E; auto | rewrite C; destruct (D _ N) as [E X]; rewrite E; auto].
Qed.

(** The callers are the same. *)

Lemma next_any: forall f g k K, is_call_cont k -> is_call_cont K -> next f k K -> next g k K.
Proof. intros * I J N. inv N; simpl in *; try contradiction; constructor; auto. Qed.

Lemma next_callers:
  (forall f k K, next f k K -> forall g, next g (call_cont k) (call_cont K))
  /\ (forall f k c K, follows f k c K -> forall g, next g (call_cont k) K).
Proof.
  apply next_follows_ind; intros; simpl; auto; try (constructor; auto; fail).
  replace (call_cont k) with k by (destruct k; simpl in *; tauto). eapply next_any; eauto.
Qed.

Lemma callers: forall f g k K, next f k K -> next g (call_cont k) (call_cont K).
Proof. intros * N. exact (proj1 next_callers _ _ _ N g). Qed.

Lemma follows_seqs: forall f k c K, follows f k c K -> only_seqs k.
Proof. induction 1; simpl; auto. destruct k; simpl in *; auto; contradiction. Qed.

(** ** Where a [goto] goes *)

Fixpoint before (k k0: cont) : cont :=
  match k with
  | Kstop => k0
  | Kseq s k => Kseq s (before k k0)
  | Kloop1 s1 s2 k => Kloop1 s1 s2 (before k k0)
  | Kloop2 s1 s2 k => Kloop2 s1 s2 (before k k0)
  | Kswitch k => Kswitch (before k k0)
  | Kcall o f e le k => Kcall o f e le (before k k0)
  end.

Definition put_before (k0: cont) (x: option (statement * cont)) : option (statement * cont) :=
  match x with Some (s, k) => Some (s, before k k0) | None => None end.

Lemma label_before: forall k0 l s k, find_label l s (before k k0) = put_before k0 (find_label l s k)
with label_before_cases: forall k0 l sl k, find_label_ls l sl (before k k0) = put_before k0 (find_label_ls l sl k).
Proof.
- intros k0 l. induction s; intros k; simpl; auto.
  + pose proof (IHs1 (Kseq s2 k)) as X. cbn [before] in X. rewrite X. clear X.
    destruct (find_label l s1 _) as [[] | ]; simpl; auto.
  + rewrite IHs1. destruct (find_label l s1 _) as [[] | ]; simpl; auto.
  + pose proof (IHs1 (Kloop1 s1 s2 k)) as X. cbn [before] in X. rewrite X. clear X.
    destruct (find_label l s1 _) as [[] | ]; simpl; auto. exact (IHs2 (Kloop2 s1 s2 k)).
  + exact (label_before_cases k0 l l0 (Kswitch k)).
  + destruct (ident_eq l l0); auto.
- intros k0 l. induction sl; intros k; simpl; auto.
  pose proof (label_before k0 l s (Kseq (seq_of_labeled_statement sl) k)) as X. cbn [before] in X. rewrite X. clear X.
  destruct (find_label l s _) as [[] | ]; simpl; auto.
Qed.

Lemma rest_follows: forall f t k0 K0, ok f = true -> good f t -> is_call_cont k0 -> is_call_cont K0 -> next f k0 K0 ->
  forall k c, rest t k = Some c -> no_jump c = true -> follows f (before k k0) c K0.
Proof.
  intros * O G I I' N. induction k; simpl; intros c R J; try discriminate.
- inv R. constructor; auto.
- destruct (rest t k) as [c1 | ]; inv R. simpl in J. apply andb_true_iff in J. destruct J.
  constructor; auto. unfold code. rewrite O. eauto.
Qed.

Lemma good_landing: forall f t l c, good f t -> t!l = Some c ->
  exists t', good f t' /\ landing t' (fn_body f) l = Some c /\ no_jump c = true.
Proof.
  induction 1; intros E; [rewrite PTree.gempty in E; discriminate | ].
  rewrite PTree.gsspec in E. destruct (peq l l0); [inv E; eauto | auto].
Qed.

(** A [goto] that has been replaced. *)

Lemma jump_replaced: forall f t l c k K s' k', ok f = true -> good f t -> t!l = Some c -> next f k K ->
  find_label l (fn_body f) (call_cont k) = Some (s', k') ->
  exists c1 c2, c = Ssequence c1 c2 /\ code f s' c1 /\ next f k' (Kseq c2 K).
Proof.
  intros * O G E N F. destruct (good_landing _ _ _ _ G E) as (t1 & G1 & L & J).
  change (call_cont k) with (before Kstop (call_cont k)) in F. rewrite label_before in F.
  unfold landing in L. destruct (find_label l (fn_body f) Kstop) as [[s1 k1] | ]; [ | discriminate].
  simpl in F. inv F. destruct (rest t1 k1) as [c2 | ] eqn:R; inv L.
  simpl in J. apply andb_true_iff in J. destruct J.
  exists (unjump t1 s'), c2. split; auto. split; [unfold code; rewrite O; eauto | ].
  apply next_copy; auto. eapply rest_follows; eauto; [apply ends_in_call | apply ends_in_call | ].
  eapply callers; eauto.
Qed.

(** One that has not. *)

Lemma none_after: forall l s k K, find_label l s k = None -> find_label l s K = None.
Proof.
  intros * X. change k with (before Kstop k) in X. change K with (before Kstop K).
  rewrite label_before in X |- *. destruct (find_label l s Kstop) as [[] | ]; [discriminate | auto].
Qed.

Lemma jump_kept: forall f l, ok f = false -> forall s k K s' k', next f k K ->
  find_label l s k = Some (s', k') -> exists K', find_label l s K = Some (s', K') /\ next f k' K'
with jump_kept_cases: forall f l, ok f = false -> forall sl k K s' k', next f k K ->
  find_label_ls l sl k = Some (s', k') -> exists K', find_label_ls l sl K = Some (s', K') /\ next f k' K'.
Proof.
- intros f l O. assert (C: forall s, code f s s) by (intros; unfold code; rewrite O; auto).
  induction s; intros k K s' k' N F; simpl in F; try discriminate; simpl.
  + assert (N2: next f (Kseq s2 k) (Kseq s2 K)) by (constructor; auto).
    destruct (find_label l s1 (Kseq s2 k)) as [[x y] | ] eqn:X.
    * inv F. destruct (IHs1 _ _ _ _ N2 X) as (K' & E & N'). rewrite E. eauto.
    * rewrite (none_after _ _ _ (Kseq s2 K) X). eauto.
  + destruct (find_label l s1 k) as [[x y] | ] eqn:X.
    * inv F. destruct (IHs1 _ _ _ _ N X) as (K' & E & N'). rewrite E. eauto.
    * rewrite (none_after _ _ _ K X). eauto.
  + assert (N1: next f (Kloop1 s1 s2 k) (Kloop1 s1 s2 K)) by (constructor; auto).
    assert (N2: next f (Kloop2 s1 s2 k) (Kloop2 s1 s2 K)) by (constructor; auto).
    destruct (find_label l s1 (Kloop1 s1 s2 k)) as [[x y] | ] eqn:X.
    * inv F. destruct (IHs1 _ _ _ _ N1 X) as (K' & E & N'). rewrite E. eauto.
    * rewrite (none_after _ _ _ (Kloop1 s1 s2 K) X). eauto.
  + eapply jump_kept_cases; eauto. constructor; auto.
  + destruct (ident_eq l l0); [inv F; eauto | eauto].
- intros f l O. assert (C: forall s, code f s s) by (intros; unfold code; rewrite O; auto).
  induction sl; intros k K s' k' N F; simpl in F; try discriminate; simpl.
  assert (N2: next f (Kseq (seq_of_labeled_statement sl) k) (Kseq (seq_of_labeled_statement sl) K)) by (constructor; auto).
  destruct (find_label l s (Kseq (seq_of_labeled_statement sl) k)) as [[x y] | ] eqn:X.
  + inv F. destruct (jump_kept f l O s _ _ _ _ N2 X) as (K' & E & N'). rewrite E. eauto.
  + rewrite (none_after _ _ _ (Kseq (seq_of_labeled_statement sl) K) X). eauto.
Qed.

(** The body of a function. *)

Lemma landings_good: forall f n ls t, good f t -> good f (landings n (fn_body f) ls t).
Proof.
  induction n; simpl; intros ls t G; auto. apply IHn. revert t G. generalize ls at 1. induction ls0; simpl; auto.
  intros t G. apply IHls0. unfold add_landing. destruct (t!a); auto.
  destruct (landing t (fn_body f) a) eqn:L; auto. destruct (no_jump s) eqn:J; simpl; auto.
  destruct (size s <=? 10000); auto. constructor; auto.
Qed.

Lemma body_code: forall f, code f (fn_body f) (fn_body (fn f)).
Proof.
  intros f. unfold code, ok. simpl. unfold jumpless_body. destruct (no_jump (unjumped (fn_body f))) eqn:J; auto.
  eexists; split; [ | split; [reflexivity | exact J]]. apply landings_good. constructor.
Qed.

Section JUMPS.

Variable p: program.
Variable names: list external_function.

Local Notation ge := (globalenv p).
Local Notation tge := (globalenv (jumpless p)).

Lemma progmatch: match_program (fun _ f tf => tf = fdef f) eq (program_of_program p) (program_of_program (jumpless p)).
Proof. exact (match_transform_program fdef (program_of_program p)). Qed.

Lemma same_symbols: forall x, Genv.find_symbol tge x = Genv.find_symbol ge x.
Proof. exact (Genv.find_symbol_transf progmatch). Qed.

Definition same_eval := keep_eval ge tge eq_refl same_symbols.
Definition same_evals := keep_evals ge tge eq_refl same_symbols.
Definition same_alloc := keep_alloc ge tge eq_refl.
Definition same_assign := keep_assign ge tge eq_refl.

Lemma same_type: forall fd, type_of_fundef (fdef fd) = type_of_fundef fd.
Proof. destruct fd; reflexivity. Qed.

Local Notation steps := (star (usual_step names) tge).

Lemma one: forall c t c', step2 tge c t c' -> proper t -> by_name names c c' -> steps c t c'.
Proof. intros. apply star_one. left. split; [apply step2_full; assumption | auto]. Qed.

Lemma one_full: forall c t c', full_step tge c t c' -> proper t -> by_name names c c' -> steps c t c'.
Proof. intros. apply star_one. left. split; auto. Qed.

Lemma same_received: forall fd tys vl, received (fdef fd) tys vl = received fd tys vl.
Proof. destruct fd; reflexivity. Qed.

Lemma two: forall c1 c2 t c3, step2 tge c1 E0 c2 -> by_name names c1 c2 -> steps c2 t c3 -> steps c1 t c3.
Proof. intros * A B C. eapply star_left; [left; split; [apply step2_full, A | split; [constructor | exact B]] | exact C | reflexivity]. Qed.

Lemma same_in: forall fd, is_in names (fdef fd) = is_in names fd.
Proof. destruct fd; reflexivity. Qed.

Ltac loops := match goal with X: next _ (_ _) _ |- _ => inv X end;
  [ | match goal with X: follows _ _ _ _ |- _ => inv X; contradiction end].

Lemma code_exit: forall f s c s', code f s c -> s = Sskip \/ s = s' -> s' = Sbreak \/ s' = Scontinue -> c = s.
Proof. intros * C [-> | ->] [-> | ->]; exact (code_shape _ _ _ C). Qed.

Ltac same_exit := match goal with C: code _ ?s ?c, X: ?s = Sskip \/ ?s = _ |- _ =>
  pose proof (code_exit _ _ _ _ C X ltac:(auto)); subst c end.

Theorem jumpless_step: forall s t s', own_step names ge s t s' -> forall c, matches s c ->
  exists c', steps c t c' /\ matches s' c'.
Proof.
  assert (P0: proper E0) by constructor.
  assert (SK: forall f, code f Sskip Sskip) by (intros; apply code_same; exact I).
  assert (NC: forall f k c K, next f k (Kseq c K) -> is_call_cont k -> c = Sreturn None).
  { intros * N C. inv N; simpl in C; try contradiction. match goal with X: follows _ _ _ _ |- _ => inv X end; auto; contradiction. }
  assert (BR: forall f, code f Sbreak Sbreak /\ code f Scontinue Scontinue) by (intros; split; apply code_same; exact I).
  intros s t s' (ST & PR & BN). inv_full ST; intros c M; inv M;
  try (match goal with X: ?s = Sbreak \/ ?s = Scontinue |- _ => destruct X; discriminate end);
  try (match goal with X: only_seqs _ |- _ => simpl in X; try contradiction end);
  try (match goal with X: code _ ?s _ |- _ => is_var s; fail 1 | X: code _ (Sloop _ _) _ |- _ => fail 1 | X: code _ _ _ |- _ => apply code_shape in X; cbn beta iota in X end).
- (* assignment *) subst. eexists; split; [apply one; [ | assumption | exact I] | constructor; eauto].
  econstructor; try (apply same_eval; eassumption); [eassumption | apply same_assign; eassumption].
- (* set *) subst. eexists; split; [apply one; [ | assumption | exact I] | constructor; eauto].
  constructor. apply same_eval; auto.
- (* call *) subst.
  match goal with X: Genv.find_funct _ ?vf = Some _, Y: type_of_fundef _ = _ |- _ =>
    pose proof (Genv.find_funct_transf progmatch _ X) as FF; rewrite <- same_type in Y end.
  eexists; split; [apply one_full; [ | assumption | ] | rewrite <- same_received; econstructor; [exact I | | constructor; eassumption]; exact I].
  + eapply full_call; [eassumption | apply same_eval; eassumption | apply same_evals; eassumption | exact FF | eassumption | assumption].
  + simpl in *. rewrite same_in. exact BN.
- (* builtin *) subst. eexists; split; [apply one; [ | assumption | exact I] | constructor; eauto].
  econstructor; [apply same_evals; eassumption
    | eapply external_call_symbols_preserved; [exact (Genv.senv_transf progmatch) | eassumption]].
- (* sequence *) match goal with X: exists _, _ |- _ => destruct X as (c1 & c2 & -> & C1 & C2) end.
  eexists; split; [apply one; [constructor | assumption | exact I] | constructor; auto; constructor; auto].
- (* skip in a sequence *) subst. match goal with X: next _ _ _ |- _ => inv X end.
  + eexists; split; [apply one; [constructor | assumption | exact I] | constructor; auto].
  + match goal with X: follows _ _ _ _ |- _ => inv X; [contradiction | ] end.
    eexists; split; [eapply two; [constructor | exact I | apply one; [constructor | assumption | exact I]] | ].
    constructor; auto. apply next_copy; auto.
- (* continue in a sequence *) subst. match goal with X: next _ _ _ |- _ => inv X end.
  + eexists; split; [apply one; [constructor | assumption | exact I] | constructor; auto; apply BR].
  + match goal with X: follows _ _ _ _ |- _ => inv X; [contradiction | ] end.
    eexists; split; [apply star_refl | apply match_stuck; auto; eapply follows_seqs; eauto].
- eexists; split; [apply star_refl | apply match_stuck; auto].
- (* break in a sequence *) subst. match goal with X: next _ _ _ |- _ => inv X end.
  + eexists; split; [apply one; [constructor | assumption | exact I] | constructor; auto; apply BR].
  + match goal with X: follows _ _ _ _ |- _ => inv X; [contradiction | ] end.
    eexists; split; [apply star_refl | apply match_stuck; auto; eapply follows_seqs; eauto].
- eexists; split; [apply star_refl | apply match_stuck; auto].
- (* if *) match goal with X: exists _, _ |- _ => destruct X as (c1 & c2 & -> & C1 & C2) end.
  eexists; split; [apply one; [econstructor; [apply same_eval; eassumption | eassumption] | assumption | exact I] | ].
  constructor; auto. destruct b; auto.
- (* loop *) match goal with X: code _ _ _ |- _ => pose proof X as L; apply code_shape in X; destruct X as (c1 & c2 & -> & C1 & C2) end.
  eexists; split; [apply one; [constructor | assumption | exact I] | apply match_state; auto; constructor; auto].
- (* the end of a loop's first part *) loops. same_exit.
  match goal with X: code _ (Sloop _ _) _ |- _ => destruct (code_loop _ _ _ _ _ X) end.
  eexists; split; [apply one; [constructor; assumption | assumption | destruct H; subst; exact I]
    | apply match_state; auto; constructor; auto].
- (* a break *) subst. loops. eexists; split; [apply one; [apply step_break_loop1 | assumption | exact I] | apply match_state; auto].
- (* the end of a loop's second part *) subst. loops.
  eexists; split; [apply one; [apply step_skip_loop2 | assumption | exact I] | apply match_state; auto].
- subst. loops. eexists; split; [apply one; [apply step_break_loop2 | assumption | exact I] | apply match_state; auto].
- (* return *) subst. eexists; split; [apply one; [constructor; eassumption | assumption | exact I] | ].
  eapply match_return; [apply ends_in_call | apply ends_in_call | eapply callers; eassumption].
- subst. eexists; split; [apply one; [econstructor; [apply same_eval; eassumption | eassumption | eassumption]
    | assumption | exact I] | ].
  eapply match_return; [apply ends_in_call | apply ends_in_call | eapply callers; eassumption].
- (* the end of a function *) subst.
  match goal with X: next _ _ _ |- _ => rename X into NX end. pose proof (callers _ f _ _ NX) as CK.
  replace (call_cont k) with k in CK by (destruct k; simpl in *; tauto).
  assert (NK: is_call_cont K \/ exists K', K = Kseq (Sreturn None) K').
  { inv NX; simpl in *; auto; try contradiction. right.
    match goal with X: follows _ _ _ _ |- _ => inv X end; [eauto | contradiction]. }
  destruct NK as [NK | (K' & ->)].
  + eexists; split; [apply one; [constructor; eassumption | assumption | exact I] | eapply match_return; eauto].
  + eexists; split; [eapply two; [apply step_skip_seq | exact I | apply one; [apply step_return_0; eassumption | assumption | exact I]] | ].
    simpl in CK. eapply match_return; [assumption | apply ends_in_call | exact CK].
- (* switch *) match goal with X: exists _, _ |- _ => destruct X as (cl & -> & CL) end.
  eexists; split; [apply one; [econstructor; [apply same_eval; eassumption | eassumption] | assumption | exact I] | ].
  apply match_state; [apply codes_seq, codes_select; assumption | constructor; assumption].
- (* the end of a switch *) loops. same_exit.
  eexists; split; [apply one; [constructor; assumption | assumption | destruct H; subst; exact I] | apply match_state; auto].
- subst. loops. eexists; split; [apply one; [apply step_continue_switch | assumption | exact I] | apply match_state; auto; apply BR].
- (* a label *) match goal with X: _ \/ _ |- _ => destruct X as [(O & C) | (O & ->)] end.
  + eexists; split; [apply star_refl | apply match_state; auto].
  + eexists; split; [apply one; [constructor | assumption | exact I] | apply match_state; auto].
    unfold code. rewrite O. reflexivity.
- (* goto *) match goal with X: next _ _ _ |- _ => rename X into NX end. match goal with X: find_label _ _ _ = _ |- _ => rename X into FL end.
  match goal with X: _ \/ _ |- _ => destruct X as [(O & t & G & E) | (O & ->)] end.
  + destruct (jump_replaced _ _ _ _ _ _ _ _ O G E NX FL) as (c1 & c2 & -> & C1 & N).
    eexists; split; [apply one; [constructor | assumption | exact I] | apply match_state; auto].
  + destruct (jump_kept _ _ O _ _ _ _ _ (callers _ f _ _ NX) FL) as (K' & E & N).
    eexists; split; [apply one; [constructor | assumption | exact I] | apply match_state; [ | exact N]].
    * unfold ok in O. simpl. unfold jumpless_body. rewrite O. exact E.
    * unfold code. rewrite O. reflexivity.
- (* the start of a function *) eexists; split; [apply one; [ | assumption | exact I] | ].
  + apply step_internal_function with (e := e) (le := le) (m1 := m1). inv H. constructor; auto. apply same_alloc; assumption.
  + apply match_state; [apply body_code | eapply next_any; eassumption].
- (* a function without a body *) eexists; split; [apply one; [ | assumption | exact I] | eapply match_return; eassumption].
  apply step_external_function. eapply external_call_symbols_preserved; [exact (Genv.senv_transf progmatch) | eassumption].
- (* back in the caller *) match goal with X: next _ _ _ |- _ => inv X; [ | contradiction] end.
  eexists; split; [apply one; [constructor | assumption | exact I] | apply match_state; auto].
Unshelve. all: assumption.
Qed.

Lemma jumpless_choice: forall s s', chooses s s' -> forall c, matches s c -> exists c', steps c E0 c' /\ matches s' c'.
Proof.
  intros * C c M. inv C; inv M; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end);
  match goal with X: code _ _ _ |- _ => apply code_shape in X; cbn [maybe] in X end.
- match goal with X: exists _, _ |- _ => destruct X as (c1 & c2 & -> & C1 & C2) end.
  exists (State (fn f) (if b then c1 else c2) K e le m). split; [apply star_one; right; split; [reflexivity | constructor] | ].
  constructor; auto. destruct b; auto.
- subst. eexists. split; [apply star_one; right; split; [reflexivity | constructor] | ].
  constructor; auto. apply code_same. exact I.
Qed.

(** ** Each run *)

Theorem jumpless_covers: forall s0 t s, initial_state p s0 -> star (usual_step names) ge s0 t s ->
  exists s1, initial_state (jumpless p) s1 /\ exists s', steps s1 t s' /\ matches s s'.
Proof.
  intros * I R. inv I. exists (Callstate (fdef f) nil Kstop m0). split.
  - apply initial_state_intro with (b := b).
    + exact (Genv.init_mem_transf progmatch H).
    + change (Genv.find_symbol tge (prog_main p) = Some b). rewrite same_symbols. exact H0.
    + exact (Genv.find_funct_ptr_transf progmatch _ H1).
    + rewrite same_type. exact H2.
  - assert (M: matches (Callstate f nil Kstop m0) (Callstate (fdef f) nil Kstop m0)).
    { apply match_call with (f := jumpless_function {| fn_return := Tvoid; fn_callconv := cc_default; fn_params := nil;
        fn_vars := nil; fn_temps := nil; fn_body := Sskip |}); [exact I | exact I | constructor]. }
    revert M. generalize (Callstate (fdef f) nil Kstop m0). clear - R.
    induction R; intros c M; [eexists; split; [apply star_refl | exact M] | ].
    assert (X: exists c1, steps c t1 c1 /\ matches s2 c1).
    { destruct H as [H | [-> H]]; [exact (jumpless_step _ _ _ H _ M) | exact (jumpless_choice _ _ H _ M)]. }
    destruct X as (c1 & A & M1). destruct (IHR _ M1) as (c2 & B & M2).
    exists c2. split; auto. eapply star_trans; eauto.
Qed.

End JUMPS.
