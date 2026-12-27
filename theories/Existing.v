(** * Pointers to memory that does not exist yet

  A program can have a pointer to memory that has been released, but never one to memory that it will only get later: nobody has given it such a pointer. CompCert's
  semantics does not say this anywhere, so it is proved here, for the runs of [Loose]. [Fields] needs it: what [p == q] says can only change if one of the
  blocks starts to exist, or is released.

  A function without a body can get blocks of its own and keep them for itself. Nothing is known about what it writes there. So [Q] are the blocks that the program could know of: a
  pointer to another one is neither in its variables nor in one of the blocks [Q]. *)

From compcert Require Import Coqlib Maps AST Integers Values Memory Globalenvs Events Smallstep.
From compcert Require Import Ctypes Cop Clight.
From Verown Require ClightMonitor.
From Verown Require Import Provenance.
From Verown Require Import Loose.
Local Open Scope list_scope.

Definition blocks : Type := block -> bool.

Definition known (Q: blocks) (v: val) : Prop := forall b o, v = Vptr b o -> Q b = true.

Definition more (Q Q': blocks) : Prop := forall b, Q b = true -> Q' b = true.

Record vars_known (Q: blocks) (e: env) (le: temp_env) : Prop := {
  env_known: forall x b ty, e!x = Some (b, ty) -> Q b = true;
  temps_known: forall x v, le!x = Some v -> known Q v }.

Lemma known_more: forall Q Q' v, known Q v -> more Q Q' -> known Q' v.
Proof. intros * T N b o E. eapply N, T; eauto. Qed.

Lemma vars_more: forall Q Q' e le, vars_known Q e le -> more Q Q' -> vars_known Q' e le.
Proof. intros * [E T] N. constructor; eauto using known_more. Qed.

Lemma vars_set: forall Q e le x v, vars_known Q e le -> known Q v -> vars_known Q e (PTree.set x v le).
Proof. intros * [E T] V. constructor; auto. intros y u U. rewrite PTree.gsspec in U. destruct (peq y x); [inv U; auto | eauto]. Qed.

Lemma number_known: forall Q v, (forall b o, v <> Vptr b o) -> known Q v.
Proof. intros * N b o ->. destruct (N b o eq_refl). Qed.

Lemma ptrofs_known: forall Q n, known Q (Vptrofs n).
Proof. intros. apply number_known. unfold Vptrofs. destruct Archi.ptr64; discriminate. Qed.

Section VALUES.

Variable p: program.
Local Notation ge := (globalenv p).

Record memory_known (Q: blocks) (m: Mem.mem) : Prop := {
  known_valid: forall b, Q b = true -> Mem.valid_block m b;
  known_globals: forall b, Plt b (Genv.genv_next ge) -> Q b = true;
  known_inside: forall b' b, Q b' = true -> ptr_in m b' b -> Q b = true }.

(** ** Expressions *)

Section EVAL.

Variables (Q: blocks) (m: Mem.mem).
Hypothesis M: memory_known Q m.

Lemma symbol_known: forall x b, Genv.find_symbol ge x = Some b -> Q b = true.
Proof. intros * F. apply (known_globals _ _ M). eapply Genv.genv_symb_range; exact F. Qed.

Lemma deref_known: forall ty b o bf v, Q b = true -> deref_loc ty m b o bf v -> known Q v.
Proof.
  intros * V D. inv D; try (intros b1 o1 E; inv E; exact V).
- intros b1 o1 ->. match goal with X: Mem.loadv _ _ _ = _ |- _ => apply loadv_load in X; apply load_ptr in X; exact (known_inside _ _ M _ _ V X) end.
- match goal with X: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv X end. intros b1 o1 E. discriminate E.
Qed.

Lemma binary_known: forall op v1 t1 v2 t2 v, Provenance.computed (genv_cenv ge) op v1 t1 v2 t2 m v -> known Q v1 -> known Q v2 -> known Q v.
Proof. intros * C T1 T2 b o ->. apply binary_ptr in C. destruct C as [(o1 & ->) | (o1 & ->)]; [eapply T1 | eapply T2]; reflexivity. Qed.

Variables (e: env) (le: temp_env).
Hypothesis V: vars_known Q e le.

Lemma eval_known: (forall a v, Loose.eval_expr ge e le m a v -> known Q v) /\ (forall a b o bf, Loose.eval_lvalue ge e le m a b o bf -> Q b = true).
Proof.
  destruct V as [E T]. apply Loose.eval_expr_lvalue_ind; intros; try (apply number_known; intros; discriminate); try apply ptrofs_known; eauto using symbol_known.
- intros b1 o1 X. inv X. auto.
- intros b1 o1 ->. destruct (unary_ptr _ _ _ _ _ _ H1).
- eapply (binary_known op v1 (typeof a1) v2 (typeof a2)); eauto. left. exact H3.
- intros b1 o1 ->. apply cast_ptr in H1. subst. eapply H0; reflexivity.
- eapply deref_known; eauto.
- eapply (binary_known op v1 (typeof a1) v2 (typeof a2)); eauto. right. eauto.
- intros b1 o1 ->. destruct (H0 _ _ eq_refl) as (id & F). eapply symbol_known; eauto.
Qed.

Lemma value_known: forall a a' v, reads ge e le m a a' -> Clight.eval_expr ge e le m a' v -> known Q v.
Proof. intros * R E. eapply (proj1 eval_known). eapply reads_eval; eauto. Qed.

Lemma values_known: forall al al' tys vl, list_forall2 (reads ge e le m) al al' -> Clight.eval_exprlist ge e le m al' tys vl -> forall v, In v vl -> known Q v.
Proof.
  intros * R E. revert al R. induction E; intros al0 R w I; [destruct I | ]. inv R. destruct I as [<- | I]; [ | eauto].
  intros b o ->. match goal with X: sem_cast _ _ _ _ = _ |- _ => apply cast_ptr in X; subst end. eapply value_known with (v := Vptr b o); eauto.
Qed.

End EVAL.

(** ** Memory *)

Lemma assign_known: forall Q ty m b o bf v m', assign_loc ge ty m b o bf v m' -> memory_known Q m -> known Q v -> memory_known Q m'.
Proof.
  intros * A [V G I] K. destruct (assign_perm _ _ _ _ _ _ _ _ A) as [_ N]. constructor; auto.
- intros b' X. unfold Mem.valid_block. rewrite N. exact (V _ X).
- intros b' b1 X J. destruct (assign_ptr _ _ _ _ _ _ _ _ A _ _ J) as [J' | [_ J']]; [eauto | ]. unfold brings in J'. destruct (ClightMonitor.copied ty).
  + destruct J' as (b2 & o2 & E & y & _ & J'). apply (I b2); [eapply K; eauto | ]. apply ptr_in_at. eauto.
  + destruct J' as (o1 & ->). eapply K; reflexivity.
Qed.

Lemma ptr_valid: forall m b' b, ptr_in m b' b -> Mem.valid_block m b'.
Proof. intros * (o & ofs & q & n & P & _). eapply Mem.perm_valid_block; eauto. Qed.

Definition and_also (Q: blocks) (b: block) : blocks := fun b' => Q b' || peq b' b.

Lemma and_more: forall Q b, more Q (and_also Q b).
Proof. intros * b' E. unfold and_also. rewrite E. reflexivity. Qed.

Lemma alloc_known: forall Q m lo hi m' b, Mem.alloc m lo hi = (m', b) -> memory_known Q m -> memory_known (and_also Q b) m'.
Proof.
  intros * A [V G I]. unfold and_also. constructor.
- intros b' E. apply orb_true_iff in E. destruct E as [E | E]; [eapply Mem.valid_block_alloc; eauto | apply proj_sumbool_true in E; subst; eapply Mem.valid_new_block; eauto].
- intros b' L. rewrite G by auto. reflexivity.
- intros b' b1 E J. apply orb_true_iff. left. pose proof (alloc_ptr _ _ _ _ _ _ _ A J) as J'. apply orb_true_iff in E. destruct E as [E | E]; [eauto | ].
  apply proj_sumbool_true in E. subst. apply ptr_valid in J'. destruct (Mem.fresh_block_alloc _ _ _ _ _ A J').
Qed.

Lemma free_known: forall Q l m m', Mem.free_list m l = Some m' -> memory_known Q m -> memory_known Q m'.
Proof.
  induction l as [ | [[b lo] hi] l IH]; intros m m' F M; simpl in F; [inv F; auto | ].
  destruct (Mem.free m b lo hi) as [m1 | ] eqn:F1; try discriminate. apply (IH _ _ F). destruct M as [V G I]. constructor; auto.
- intros b' X. eapply Mem.valid_block_free_1; eauto.
- intros b' b1 X J. eapply I; eauto. eapply free_ptr; eauto.
Qed.

Lemma variables_known: forall e m l e' m', alloc_variables ge e m l e' m' -> forall Q, memory_known Q m -> (forall x b ty, e!x = Some (b, ty) -> Q b = true) ->
  exists Q', more Q Q' /\ memory_known Q' m' /\ forall x b ty, e'!x = Some (b, ty) -> Q' b = true.
Proof.
  induction 1; intros Q M E; [exists Q; split; [intros b X; auto | auto] | ].
  destruct (IHalloc_variables _ (alloc_known _ _ _ _ _ _ H M)) as (Q' & L & M' & E'); [ | exists Q'; split; [intros b X; apply L, and_more; auto | auto]].
  intros x b ty0 X. rewrite PTree.gsspec in X. destruct (peq x id); [inv X; unfold and_also; rewrite (proj_sumbool_is_true (peq b b) eq_refl); apply orb_true_r | eapply and_more, E; eauto].
Qed.

(** Functions without a body: CompCert says that they do the same in a memory where the blocks have moved. So they do not make up addresses. *)

Definition place (Q: blocks) : meminj := fun b => if Q b then Some (b, 0) else None.

Lemma placed: forall Q b b' d, place Q b = Some (b', d) -> b' = b /\ d = 0 /\ Q b = true.
Proof. unfold place. intros * E. destruct (Q b); inv E. auto. Qed.

Lemma value_placed: forall Q v, known Q v -> Val.inject (place Q) v v.
Proof.
  intros * T. destruct v; auto. econstructor; [unfold place; rewrite (T _ _ eq_refl); reflexivity | ]. symmetry. apply Ptrofs.add_zero.
Qed.

Lemma memory_placed: forall Q m, memory_known Q m -> Mem.inject (place Q) m m.
Proof.
  intros Q m [V G I]. constructor.
- constructor.
  + intros * F P. apply placed in F. destruct F as (-> & -> & _). rewrite Z.add_0_r. exact P.
  + intros * F _ P. apply placed in F. destruct F as (-> & -> & _). apply Z.divide_0_r.
  + intros * F P. apply placed in F. destruct F as (-> & -> & X). rewrite Z.add_0_r.
    destruct (ZMap.get ofs (Mem.mem_contents m) !! b1) as [ | | v q n] eqn:GT; constructor. apply value_placed. intros b o ->. apply (I b1); auto. exists ofs, o, q, n. auto.
- intros b N. unfold place. destruct (Q b) eqn:E; auto. destruct (N (V _ E)).
- intros * F. apply placed in F. destruct F as (-> & _ & X). auto.
- intros b1 b1' d1 b2 b2' d2 o1 o2 NE F1 F2 _ _. apply placed in F1. apply placed in F2. destruct F1 as (-> & _), F2 as (-> & _). auto.
- intros * F P. apply placed in F. destruct F as (_ & -> & _). pose proof (Ptrofs.unsigned_range_2 ofs). lia.
- intros * F P. apply placed in F. destruct F as (-> & -> & _). rewrite Z.add_0_r in P. auto.
- intros * F _ _. apply placed in F. tauto.
Qed.

Lemma external_known: forall Q ef vl m t v m', external_call ef ge vl m t v m' -> memory_known Q m -> (forall u, In u vl -> known Q u) ->
  exists Q', more Q Q' /\ memory_known Q' m' /\ known Q' v.
Proof.
  intros * X M A. assert (IG: meminj_preserves_globals ge (place Q)).
  { split; [ | split].
    - intros id b F. unfold place. rewrite (symbol_known _ _ M _ _ F). reflexivity.
    - intros b gv F. unfold place. rewrite (known_globals _ _ M); auto. apply Genv.find_var_info_iff in F. eapply Genv.genv_defs_range; exact F.
    - intros b1 b2 d gv _ F. apply placed in F. tauto. }
  assert (IL: Val.inject_list (place Q) vl vl).
  { clear X. induction vl; constructor; [apply value_placed, A; left; auto | apply IHvl; intros; apply A; right; auto]. }
  destruct (external_call_mem_inject ef t v m' IG X (memory_placed _ _ M) IL) as (f' & v' & m2' & _ & IV & IM & _ & _ & IN & _).
  assert (LE: forall b, Q b = true -> f' b = Some (b, 0)) by (intros b E; apply IN; unfold place; rewrite E; reflexivity).
  exists (fun b => match f' b with Some _ => true | None => false end). split; [intros b E; rewrite (LE _ E); reflexivity | split; [constructor | ]].
- intros b E. destruct (f' b) as [[b1 d] | ] eqn:F; try discriminate E. destruct (plt b (Mem.nextblock m')) as [P | P]; auto. rewrite (Mem.mi_freeblocks _ _ _ IM b P) in F. discriminate F.
- intros b L. rewrite LE; auto. apply (known_globals _ _ M). exact L.
- intros b' b E (o & ofs & q & n & P & GT). destruct (f' b') as [[b1 d] | ] eqn:F; try discriminate E.
  pose proof (Mem.mi_memval _ _ _ (Mem.mi_inj _ _ _ IM) _ _ _ _ F P) as I. rewrite GT in I. inv I. match goal with Z: Val.inject _ _ _ |- _ => inv Z end.
  match goal with Z: f' b = _ |- _ => rewrite Z end. reflexivity.
- intros b o ->. inv IV. match goal with Z: f' b = _ |- _ => rewrite Z end. reflexivity.
Qed.

(** ** Runs *)

Fixpoint cont_known (Q: blocks) (k: cont) : Prop :=
  match k with
  | Kstop => True
  | Kseq _ k | Kloop1 _ _ k | Kloop2 _ _ k | Kswitch k => cont_known Q k
  | Kcall _ _ e le k => vars_known Q e le /\ cont_known Q k
  end.

Lemma cont_more: forall Q Q' k, cont_known Q k -> more Q Q' -> cont_known Q' k.
Proof. induction k; simpl; intros K L; auto. destruct K. split; eauto using vars_more. Qed.

Lemma cont_call: forall Q k, cont_known Q k -> cont_known Q (call_cont k).
Proof. induction k; simpl; auto. Qed.

Lemma cont_label: forall Q l s k s1 k1, find_label l s k = Some (s1, k1) -> cont_known Q k -> cont_known Q k1
with cont_label_cases: forall Q l sl k s1 k1, find_label_ls l sl k = Some (s1, k1) -> cont_known Q k -> cont_known Q k1.
Proof.
- intros Q l. induction s; intros k s3 k3 F K; simpl in F; try discriminate.
  + destruct (find_label l s1 _) as [[] | ] eqn:E; [inv F; eapply IHs1; [exact E | exact K] | eauto].
  + destruct (find_label l s1 _) as [[] | ] eqn:E; [inv F; eapply IHs1; [exact E | exact K] | eauto].
  + destruct (find_label l s1 _) as [[] | ] eqn:E; [inv F; eapply IHs1; [exact E | exact K] | eapply IHs2; [exact F | exact K]].
  + eapply cont_label_cases; [exact F | exact K].
  + destruct (ident_eq l l0); [inv F; auto | eauto].
- intros Q l. induction sl; intros k s3 k3 F K; simpl in F; try discriminate.
  destruct (find_label l s _) as [[] | ] eqn:E; [inv F; eapply cont_label; [exact E | exact K] | eauto].
Qed.

Inductive good : state -> Prop :=
  | good_at: forall Q f s k e le m, memory_known Q m -> vars_known Q e le -> cont_known Q k -> good (State f s k e le m)
  | good_call: forall Q fd args k m, memory_known Q m -> (forall v, In v args -> known Q v) -> cont_known Q k -> good (Callstate fd args k m)
  | good_return: forall Q v k m, memory_known Q m -> known Q v -> cont_known Q k -> good (Returnstate v k m).

Lemma undef_known: forall Q l x v, (create_undef_temps l)!x = Some v -> known Q v.
Proof.
  induction l as [ | [y t] l IH]; intros x v E; simpl in E; [rewrite PTree.gempty in E; discriminate | ].
  rewrite PTree.gsspec in E. destruct (peq x y); [inv E; apply number_known; discriminate | eauto].
Qed.

Lemma bind_known: forall Q params vl le le', bind_parameter_temps params vl le = Some le' -> (forall v, In v vl -> known Q v) ->
  (forall x v, le!x = Some v -> known Q v) -> forall x v, le'!x = Some v -> known Q v.
Proof.
  induction params as [ | [y t] params IH]; intros [ | u vl] le le' B A T; simpl in B; try discriminate; [inv B; auto | ].
  eapply IH; [exact B | intros; apply A; right; auto | ]. intros x v E. rewrite PTree.gsspec in E. destruct (peq x y); [inv E; apply A; left; auto | eauto].
Qed.

Lemma received_known: forall Q fd tys vl, (forall v, In v vl -> known Q v) -> forall v, In v (received fd tys vl) -> known Q v.
Proof. intros * A v I. apply A. destruct fd; simpl in I; auto. rewrite <- (firstn_skipn (length tys) vl). apply in_or_app. auto. Qed.

Theorem good_step: forall s t s', good s -> loose_step ge s t s' -> good s'.
Proof.
  intros * G H. inversion H as [? ? s1 ? ? ? ? ? ? R FS | ? ? ? ? ? ? ST | ? ? ? ? ? ST]; subst; clear H.
- inversion G as [Q ? ? ? ? ? ? M V K | | ]; subst; clear G. pose proof (value_known _ _ M _ _ V) as VK.
  inversion FS as [? ? ? ? ? ? ? ? tyargs tyres cconv more0 vf vl fd CF EF EA FF TF MO | ? ? ? NC ST]; subst; clear FS.
  + apply reads_in_shape in R. destruct R as (a0 & al0 & -> & R1 & R2). apply good_call with (Q := Q); [exact M | | split; auto].
    apply received_known. eapply values_known; eauto.
  + unfold step2 in ST. inv ST; try discriminate NC; apply reads_in_shape in R; cbn beta iota in R;
    repeat (match type of R with exists _, _ => let x := fresh "a" in destruct R as [x R] | _ = _ /\ _ => let E := fresh in destruct R as [E R] end); subst;
    try (econstructor; eauto using cont_call; fail).
    * destruct R as [R1 R2]. apply good_at with (Q := Q); auto. eapply assign_known; eauto.
      intros b o ->. match goal with X: sem_cast _ _ _ _ = _ |- _ => apply cast_ptr in X; subst end. eapply VK; [exact R2 | eassumption | reflexivity].
    * apply good_at with (Q := Q); auto. apply vars_set; eauto.
    * match goal with X: external_call _ _ _ _ _ _ _ |- _ => destruct (external_known Q _ _ _ _ _ _ X M) as (Q' & L & M' & K') end; [eapply values_known; eauto | ].
      apply good_at with (Q := Q'); eauto using cont_more. destruct optid; simpl; [apply vars_set | ]; eauto using vars_more.
    * apply good_return with (Q := Q); [eapply free_known; eauto | apply number_known; discriminate | apply cont_call; auto].
    * apply good_return with (Q := Q); [eapply free_known; eauto | | apply cont_call; auto].
      intros b o ->. match goal with X: sem_cast _ _ _ _ = _ |- _ => apply cast_ptr in X; subst end. eapply VK; [exact R | eassumption | reflexivity].
    * apply good_return with (Q := Q); [eapply free_known; eauto | apply number_known; discriminate | auto].
    * apply good_at with (Q := Q); auto. eapply cont_label; eauto using cont_call.
- inversion G as [ | Q ? ? ? ? M A K | ]; subst; clear G. unfold step2 in ST. inv ST.
  + match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end.
    match goal with X: alloc_variables _ _ _ _ _ _ |- _ => destruct (variables_known _ _ _ _ _ X Q M) as (Q' & L & M' & E') end; [intros * E; rewrite PTree.gempty in E; discriminate E | ].
    apply good_at with (Q := Q'); eauto using cont_more. constructor; auto. eapply bind_known; eauto using known_more, undef_known.
  + match goal with X: external_call _ _ _ _ _ _ _ |- _ => destruct (external_known Q _ _ _ _ _ _ X M A) as (Q' & L & M' & K') end.
    apply good_return with (Q := Q'); eauto using cont_more.
- inversion G as [ | | Q ? ? ? M A K]; subst; clear G. unfold step2 in ST. inv ST. destruct K as [V K]. apply good_at with (Q := Q); auto. destruct optid; simpl; auto. apply vars_set; auto.
Qed.

Lemma good_initial: forall s, initial_state p s -> good s.
Proof.
  intros * I. inv I. match goal with X: Genv.init_mem _ = Some _ |- _ => rename X into IM end. pose proof (Genv.init_mem_genv_next _ IM) as N.
  apply good_call with (Q := fun b => if plt b (Mem.nextblock m0) then true else false); [ | intros v [] | exact Logic.I]. constructor.
- intros b' E. destruct (plt b' _); [auto | discriminate].
- intros b' L. rewrite <- N. destruct (plt b' _); auto.
- intros b' b1 _ (o & ofs & q & n & P & GT). pose proof (Genv.initmem_inject _ IM) as J.
  assert (F: Mem.flat_inj (Mem.nextblock m0) b' = Some (b', 0)) by (unfold Mem.flat_inj; destruct (plt b' _); [reflexivity | exfalso; eapply n0, Mem.perm_valid_block; eauto]).
  pose proof (Mem.mi_memval _ _ _ (Mem.mi_inj _ _ _ J) _ _ _ _ F P) as I. rewrite GT in I. inv I. match goal with Z: Val.inject _ _ _ |- _ => inv Z end.
  match goal with Z: Mem.flat_inj _ b1 = _ |- _ => unfold Mem.flat_inj in Z; destruct (plt b1 _); [reflexivity | discriminate Z] end.
Qed.

(** What this says about the values that a statement computes with. *)

Lemma good_values: forall f s k e le m, good (State f s k e le m) -> forall a b o, Loose.eval_expr ge e le m a (Vptr b o) -> Mem.valid_block m b.
Proof. intros * G a b o E. inversion G as [Q ? ? ? ? ? ? M V K | | ]; subst. eapply (known_valid _ _ M), (proj1 (eval_known _ _ M _ _ V)); eauto. Qed.

End VALUES.
