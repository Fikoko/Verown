(** * What a call cannot reach

  A caller has some variables whose address it only gives to functions that do not keep it. This
  file proves two things about them, for any call and everything that it calls in turn:
  - afterwards, nothing outside the caller points to these variables;
  - a variable whose address the call was not given has not changed.

  No signature is used. A function without a body follows CompCert's rules for such functions:
  it behaves in the same way if memory that nothing points to is taken away. So it cannot use it. *)

From Stdlib Require Import Program.Equality.
From compcert Require Import Coqlib Maps Errors AST Integers Values Memory Memdata Globalenvs Events.
From compcert Require Import Smallstep Ctypes Cop Clight.
From Verown Require Import Loose.
From Verown Require Import Leaks.
From Verown Require Import Ownership ClightMonitor Checker Provenance Frames Runs Bodies Inside Promises.

(** ** The check *)

(** It uses [hot] of [Leaks]. *)

Section MIND.

Variable writes: bool.   (**r may they be used to write? *)
Variable quiet: ident -> list nat.   (**r for each function, the parameters that it does not keep, or that it only reads from *)
Variable local: ident -> bool.
Variables X V: ident -> bool.

Definition quiet_at (a: expr) (j: nat) : bool :=
  match a with
  | Evar g (Tfunction _ _ _) => negb (local g) && existsb (Nat.eqb j) (quiet g)
  | _ => false
  end.

Fixpoint args_mind (a: expr) (j: nat) (al: list expr) : bool :=
  match al with
  | nil => true
  | b :: al => implb (hot X V false b) (quiet_at a j) && args_mind a (S j) al
  end.

(** The addresses are only used to read and write, and given to functions that do not keep them. Without [writes], they are only used to read. *)

Fixpoint mind (s: statement) : bool :=
  match s with
  | Sskip | Sbreak | Scontinue | Sreturn None => true
  | Sassign a1 a2 => (copied (typeof a1) || negb (hot X V false a2)) && (if writes then true else negb (hot X V true a1))
  | Sset x a => implb (hot X V false a) (X x)
  | Scall _ a al => args_mind a O al
  | Sbuiltin _ _ _ al => forallb (fun a => negb (hot X V false a)) al
  | Sreturn (Some a) => negb (hot X V false a)
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => mind s1 && mind s2
  | Slabel _ s => mind s
  | Sswitch _ sl => mind_cases sl
  | Sgoto _ => false
  end
with mind_cases (sl: labeled_statements) : bool :=
  match sl with LSnil => true | LScons _ s sl => mind s && mind_cases sl end.

Lemma mind_chosen: forall n sl, mind_cases sl = true -> mind (seq_of_labeled_statement (select_switch n sl)) = true.
Proof.
  intros n sl M. apply (select_switch_all (fun s => mind s = true)); auto.
  - intros s1 s2 M1 M2. simpl. rewrite M1; auto.
  - revert M. induction sl; simpl; intros M; auto. apply andb_true_iff in M. destruct M; auto.
Qed.

Fixpoint mind_cont (k: cont) : bool :=
  match k with
  | Kseq s k => mind s && mind_cont k
  | Kloop1 s1 s2 k | Kloop2 s1 s2 k => mind s1 && mind s2 && mind_cont k
  | Kswitch k => mind_cont k
  | Kstop | Kcall _ _ _ _ _ => true
  end.

Lemma mind_call_cont: forall k, mind_cont (call_cont k) = true.
Proof. induction k; simpl; auto. Qed.

End MIND.

(** The temporaries for the parameters in [js]. *)

Fixpoint param_temps (js: nat -> bool) (i: nat) (l: list (ident * type)) (x: ident) : bool :=
  match l with nil => false | (y, _) :: l => (js i && Pos.eqb x y) || param_temps js (S i) l x end.

Definition keeps_quiet (writes: bool) (quiet: ident -> list nat) (f: function) (js: list nat) : bool :=
  mind writes quiet (declared f) (param_temps (fun j => existsb (Nat.eqb j) js) O (fn_params f)) nobody (fn_body f).

Definition quiet_ok (writes: bool) (p: program) (quiet: ident -> list nat) : Prop :=
  forall g, quiet g <> nil ->
    exists f, (prog_defmap p)!g = Some (Gfun (Internal f)) /\ keeps_quiet writes quiet f (quiet g) = true.

(** ** Memory

  [B] are the blocks of the caller's variables. [J] are blocks that functions without a body have
  made, and that nothing else points to. Nothing is known about what these contain. *)

Section WORLD.

Variable ge: genv.
Variables (B J: block -> bool) (m: mem).

Definition value_ok (h: bool) (v: val) : Prop :=
  forall b o, v = Vptr b o -> Mem.valid_block m b /\ J b = false /\ (B b = true -> h = true).

Record world : Prop := {
  w_mem: forall b' b, ptr_in m b' b -> J b' = true \/ (Mem.valid_block m b /\ J b = false /\ B b = false);
  w_junk: forall b, J b = true -> Mem.valid_block m b;
  w_vars: forall b, B b = true -> Mem.valid_block m b /\ J b = false;
  w_globals: forall id b, Genv.find_symbol ge id = Some b ->
    Mem.valid_block m b /\ J b = false /\ B b = false
}.

Definition temps_ok (X: ident -> bool) (le: temp_env) : Prop :=
  forall x v, le!x = Some v -> value_ok (X x) v.

Definition env_ok (V: ident -> bool) (e: env) : Prop :=
  forall x b ty, e!x = Some (b, ty) -> Mem.valid_block m b /\ J b = false /\ (B b = true -> V x = true).

Lemma value_ok_more: forall h h' v, value_ok h v -> (h = true -> h' = true) -> value_ok h' v.
Proof. intros * A I b o E. destruct (A _ _ E) as (? & ? & ?); auto. Qed.

Lemma value_ok_cast: forall h v t1 t2 v', value_ok h v -> sem_cast v t1 t2 m = Some v' -> value_ok h v'.
Proof. intros * A C b o ->. apply cast_ptr in C. eauto. Qed.

Theorem eval_hot: forall X V e le, world -> temps_ok X le -> env_ok V e ->
  (forall a v, eval_expr ge e le m a v -> value_ok (hot X V false a) v)
  /\ (forall a b o bf, eval_lvalue ge e le m a b o bf ->
       value_ok (hot X V true a) (Vptr b o)
       /\ (loads (typeof a) = false -> hot X V false a = hot X V true a)).
Proof.
  intros X V e le W T E. apply eval_expr_lvalue_ind; simpl; intros;
  try (intros b1 o1 Z; discriminate).
- eapply T; eauto.
- tauto.
- intros b1 o1 ->. exfalso; eapply unary_ptr; eauto.
- intros b1 o1 ->. apply (fun x => binary_ptr _ _ _ _ _ _ _ _ _ (or_introl x)) in H3. destruct H3 as [(o2 & ->) | (o2 & ->)].
  + destruct (H0 _ _ eq_refl) as (? & ? & A). split; auto. split; auto. intros Z. rewrite A; auto.
  + destruct (H2 _ _ eq_refl) as (? & ? & A). split; auto. split; auto. intros Z. rewrite A; auto. apply orb_true_r.
- eapply value_ok_cast; eauto.
- intros b1 o1 ->. destruct H0 as [A L]. destruct (A _ _ eq_refl) as (A1 & A2 & A3). inv H1.
  + match goal with Z: Mem.loadv _ _ _ = _ |- _ => apply loadv_load in Z; apply load_ptr in Z; rename Z into LD end.
    destruct (w_mem W _ _ LD) as [Z | (Z1 & Z2 & Z3)]; [congruence | ]. split; auto. split; auto. congruence.
  + rewrite L; auto. unfold loads. match goal with Z: access_mode _ = _ |- _ => rewrite Z; auto end.
  + rewrite L; auto. unfold loads. match goal with Z: access_mode _ = _ |- _ => rewrite Z; auto end.
  + match goal with Z: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv Z end.
- intros b1 o1 ->. apply (fun x => binary_ptr ge _ _ _ _ _ m _ _ (or_intror x)) in H4. destruct H4 as [(o2 & ->) | (o2 & ->)].
  + destruct (H0 _ _ eq_refl) as (? & ? & A). split; auto. split; auto. intros Z. rewrite A; auto.
  + destruct (H2 _ _ eq_refl) as (? & ? & A). split; auto. split; auto. intros Z. rewrite A; auto. apply orb_true_r.
- intros b1 o1 Z. destruct (H0 _ _ Z) as (id & G). destruct (w_globals W _ _ G) as (? & ? & ?).
  split; auto. split; auto. congruence.
- split; [ | intros ->; reflexivity]. intros b1 o1 Z. inv Z. eapply E; eauto.
- split; [ | intros ->; reflexivity]. intros b1 o1 Z. inv Z. destruct (w_globals W _ _ H0) as (? & ? & ?).
  split; auto. split; auto. congruence.
- split; [auto | intros ->; reflexivity].
- split; [ | intros ->; reflexivity]. intros b1 o1 Z. inv Z. eapply H0; eauto.
- split; [ | intros ->; reflexivity]. intros b1 o1 Z. inv Z. eapply H0; eauto.
Qed.

End WORLD.

(** Later states have more blocks. New ones may be junk. *)

Definition grows (J: block -> bool) (m: mem) (J': block -> bool) (m': mem) : Prop :=
  (forall b, Mem.valid_block m b -> Mem.valid_block m' b)
  /\ (forall b, J b = true -> J' b = true)
  /\ (forall b, J' b = true -> J b = true \/ ~ Mem.valid_block m b).

Lemma grows_refl: forall J m, grows J m J m. Proof. split; auto. Qed.

Lemma grows_same: forall J m m', (forall b, Mem.valid_block m b -> Mem.valid_block m' b) -> grows J m J m'.
Proof. split; auto. Qed.

Lemma grows_trans: forall J1 m1 J2 m2 J3 m3, grows J1 m1 J2 m2 -> grows J2 m2 J3 m3 -> grows J1 m1 J3 m3.
Proof.
  intros * (A1 & A2 & A3) (B1 & B2 & B3). repeat split; auto.
  intros b Z. destruct (B3 _ Z) as [Y | Y]; auto.
Qed.

Lemma still_not_junk: forall J m J' m' b, grows J m J' m' -> Mem.valid_block m b -> J b = false -> J' b = false.
Proof.
  intros * (_ & _ & G) V N. destruct (J' b) eqn:E; auto. destruct (G _ E); [congruence | contradiction].
Qed.

Lemma grown_value: forall B J m J' m' h v, grows J m J' m' -> value_ok B J m h v -> value_ok B J' m' h v.
Proof.
  intros * G A b o E. destruct (A _ _ E) as (? & ? & ?). split; [apply G; auto | ].
  split; auto. eapply still_not_junk; eauto.
Qed.

Lemma grown_temps: forall B J m J' m' X le, grows J m J' m' -> temps_ok B J m X le -> temps_ok B J' m' X le.
Proof. intros * G A x v L. eapply grown_value; eauto. Qed.

Lemma grown_env: forall B J m J' m' V e, grows J m J' m' -> env_ok B J m V e -> env_ok B J' m' V e.
Proof.
  intros * G A x b ty E. destruct (A _ _ _ E) as (? & ? & ?). split; [apply G; auto | ].
  split; auto. eapply still_not_junk; eauto.
Qed.

Lemma set_temps: forall B J m X le x v, temps_ok B J m X le -> value_ok B J m (X x) v ->
  temps_ok B J m X (PTree.set x v le).
Proof. intros * A V y w. rewrite PTree.gsspec. destruct (peq y x); [intros Z; inv Z; auto | apply A]. Qed.

(** The world after a change that brings no bad pointers. *)

Lemma world_after: forall ge B J m m', world ge B J m ->
  (forall b, Mem.valid_block m b -> Mem.valid_block m' b) ->
  (forall b' b, ptr_in m' b' b -> ptr_in m b' b \/ J b' = true
     \/ (Mem.valid_block m b /\ J b = false /\ B b = false)) -> world ge B J m'.
Proof.
  intros * W VA PT. destruct W. constructor; auto.
- intros b' b I. apply PT in I. destruct I as [I | [I | (? & ? & ?)]]; auto.
  apply w_mem0 in I. destruct I as [I | (? & ? & ?)]; auto.
- intros b Z. apply w_vars0 in Z. destruct Z; auto.
- intros id b Z. apply w_globals0 in Z. destruct Z as (? & ? & ?); auto.
Qed.

(** The contents of [B]. *)

Definition same (B: block -> bool) (m m': mem) : Prop := Mem.unchanged_on (fun b _ => B b = true) m m'.

Lemma same_load: forall B m m', same B m m' ->
  forall b c o v, B b = true -> Mem.load c m b o = Some v -> Mem.load c m' b o = Some v.
Proof. intros * S b c o v BB L. eapply Mem.load_unchanged_on; eauto. Qed.

Lemma same_ptr: forall B m m' b b' x, same B m m' -> B b = true -> ptr_at m b b' x -> ptr_at m' b b' x.
Proof.
  intros * S BB (o & q & n & P & G). exists o, q, n.
  split; [eapply Mem.perm_unchanged_on; eauto | ]. rewrite <- G. eapply Mem.unchanged_on_contents; eauto.
Qed.

Lemma same_trans: forall B a b c, same B a b -> same B b c -> same B a c.
Proof. intros. eapply Mem.unchanged_on_trans; eauto. Qed.

(** ** Assignments, allocation, release *)

Lemma assign_world: forall ge B J m ce ty b1 o1 bf v m', world ge B J m -> J b1 = false ->
  assign_loc ce ty m b1 o1 bf v m' -> value_ok B J m (copied ty) v -> world ge B J m'.
Proof.
  intros * W NJ A V. eapply world_after; eauto.
- intros b. unfold Mem.valid_block. rewrite (proj2 (Provenance.assign_perm _ _ _ _ _ _ _ _ A)). auto.
- intros b' b I. destruct (assign_ptr _ _ _ _ _ _ _ _ A _ _ I) as [Z | [-> Z]]; auto.
  right; right. unfold brings in Z. destruct (copied ty).
  + destruct Z as (b2 & o2 & -> & y & _ & Z). assert (Z': ptr_in m b2 b) by (apply ptr_in_at; eauto). clear Z. rename Z' into Z.
    destruct (V _ _ eq_refl) as (_ & N & _).
    destruct (w_mem _ _ _ _ W _ _ Z) as [Y | Y]; [congruence | auto].
  + destruct Z as (o & ->). destruct (V _ _ eq_refl) as (? & ? & C). split; auto. split; auto.
    destruct (B b); auto. discriminate C; auto.
Qed.

Lemma assign_other: forall ce ty m b1 o1 bf v m', assign_loc ce ty m b1 o1 bf v m' ->
  forall B, B b1 = false -> same B m m'.
Proof.
  intros * A B N. inv A.
- apply storev_store in H0. eapply Mem.store_unchanged_on; eauto; intros; congruence.
- eapply Mem.storebytes_unchanged_on; eauto; intros; congruence.
- match goal with X: store_bitfield _ _ _ _ _ _ _ _ _ _ |- _ => inv X end.
  match goal with X: Mem.storev _ _ _ _ = _ |- _ => apply storev_store in X; eapply Mem.store_unchanged_on; eauto; intros; congruence end.
Qed.

Lemma alloc_vars: forall ge e m vars e' m', alloc_variables ge e m vars e' m' ->
  (forall b, Mem.valid_block m b -> Mem.valid_block m' b)
  /\ (forall b' b, ptr_in m' b' b -> ptr_in m b' b)
  /\ (forall x b ty, e'!x = Some (b, ty) -> e!x = Some (b, ty)
        \/ (~ Mem.valid_block m b /\ Mem.valid_block m' b))
  /\ (forall B, same B m m').
Proof.
  induction 1 as [ | e m id ty vars m1 b1 m2 e2 A R (IH1 & IH2 & IH3 & IH4)].
  { split; [auto | split; [auto | split; [auto | intros; apply Mem.unchanged_on_refl]]]. }
  assert (V1: forall b, Mem.valid_block m b -> Mem.valid_block m1 b)
    by (intros; eapply Mem.valid_block_alloc; eauto).
  split; [auto | split; [ | split]].
- intros. eapply alloc_ptr; eauto.
- intros x b t X. destruct (IH3 _ _ _ X) as [Y | [Y1 Y2]]; [ | right; split; auto].
  rewrite PTree.gsspec in Y. destruct (peq x id); auto. inv Y. right. split.
  eapply Mem.fresh_block_alloc; eauto. apply IH1. eapply Mem.valid_new_block; eauto.
- intros B. eapply same_trans; [eapply Mem.alloc_unchanged_on; eauto | auto].
Qed.

Lemma free_vars: forall l m m', Mem.free_list m l = Some m' ->
  (forall b, Mem.valid_block m b -> Mem.valid_block m' b)
  /\ (forall b' b, ptr_in m' b' b -> ptr_in m b' b)
  /\ (forall B, (forall b lo hi, In (b, lo, hi) l -> B b = false) -> same B m m').
Proof.
  induction l as [ | [[b1 lo] hi] l]; simpl; intros m m' F. { inv F. split; [auto | split; [auto | intros; apply Mem.unchanged_on_refl]]. }
  destruct (Mem.free m b1 lo hi) as [m1 | ] eqn:FR; [ | discriminate].
  destruct (IHl _ _ F) as (IH1 & IH2 & IH3). split; [ | split].
- intros. apply IH1. eapply Mem.valid_block_free_1; eauto.
- intros. eapply free_ptr; eauto.
- intros B N. eapply same_trans; [ | apply IH3; eauto].
  eapply Mem.free_unchanged_on; eauto. intros i _ BB. rewrite (N b1 lo hi) in BB by auto. discriminate.
Qed.

(** ** Functions without a body *)

Section EXTERNAL.

Variables (ge: genv) (B J: block -> bool) (m: mem).
Hypothesis W: world ge B J m.

(** Everything but [B] and [J] stays where it is. *)

Definition visible : meminj := fun b =>
  if plt b (Mem.nextblock m) then if B b || J b then None else Some (b, 0) else None.

Lemma visible_some: forall b b' d, visible b = Some (b', d) ->
  b' = b /\ d = 0 /\ Mem.valid_block m b /\ B b = false /\ J b = false.
Proof.
  unfold visible; intros * H. destruct (plt _ _); [ | discriminate].
  destruct (B b) eqn:X, (J b) eqn:Y; simpl in H; try discriminate. inv H. auto.
Qed.

Lemma visible_yes: forall b, Mem.valid_block m b -> J b = false -> B b = false -> visible b = Some (b, 0).
Proof. unfold visible; intros * V X Y. rewrite pred_dec_true by exact V. rewrite X, Y. auto. Qed.

Lemma visible_value: forall v, value_ok B J m false v -> Val.inject visible v v.
Proof.
  intros v V. destruct v; auto. destruct (V _ _ eq_refl) as (V1 & V2 & V3).
  apply Val.inject_ptr with (delta := 0).
- apply visible_yes; auto. destruct (B b); auto. discriminate V3; auto.
- change (Ptrofs.repr 0) with Ptrofs.zero. rewrite Ptrofs.add_zero. auto.
Qed.

Lemma visible_mem: Mem.inject visible m m.
Proof.
  constructor.
- constructor.
  + intros * V P. apply visible_some in V. destruct V as (-> & -> & _). rewrite Z.add_0_r. auto.
  + intros * V _ _. apply visible_some in V. destruct V as (_ & -> & _). apply Z.divide_0_r.
  + intros * V P. apply visible_some in V. destruct V as (-> & -> & V1 & V2 & V3). rewrite Z.add_0_r.
    destruct (ZMap.get ofs (Mem.mem_contents m)!!b1) as [ | | v q n] eqn:G; try constructor.
    apply visible_value. intros b o ->.
    destruct (w_mem _ _ _ _ W b1 b) as [Z | (Z1 & Z2 & Z3)]; [exists ofs, o, q, n; auto | congruence | ].
    split; auto. split; auto. congruence.
- intros b N. unfold visible. rewrite pred_dec_false; auto.
- intros * V. apply visible_some in V. destruct V as (-> & _ & V & _). auto.
- intros b1 b1' d1 b2 b2' d2 o1 o2 N V1 V2 _ _. apply visible_some in V1. apply visible_some in V2.
  destruct V1 as (-> & _). destruct V2 as (-> & _). auto.
- intros * V _. apply visible_some in V. destruct V as (_ & -> & _).
  pose proof (Ptrofs.unsigned_range_2 ofs). lia.
- intros * V P. apply visible_some in V. destruct V as (-> & -> & _). rewrite Z.add_0_r in P. auto.
- intros * V _ _. apply visible_some in V. tauto.
Qed.

Lemma visible_symbols: symbols_inject visible ge ge.
Proof.
  split; [auto | split; [ | split]].
- intros id b1 b2 d V F. apply visible_some in V. destruct V as (-> & -> & _). auto.
- intros id b1 _ F. exists b1; split; auto. destruct (w_globals _ _ _ _ W _ _ F) as (? & ? & ?).
  apply visible_yes; auto.
- intros b1 b2 d V. apply visible_some in V. destruct V as (-> & _). auto.
Qed.

Theorem external_world: forall ef vargs t v m', external_call ef ge vargs m t v m' ->
  (forall a, In a vargs -> value_ok B J m false a) ->
  exists J', grows J m J' m' /\ world ge B J' m' /\ value_ok B J' m' false v /\ same B m m'.
Proof.
  intros * EC AR.
  assert (AI: Val.inject_list visible vargs vargs).
  { clear EC. induction vargs; constructor; auto using visible_value with coqlib. }
  edestruct (external_call_mem_inject_gen ef)
    as (f' & v2 & m2 & EC2 & VI & MI & U1 & _ & INC & SEP);
    [exact visible_symbols | exact EC | exact visible_mem | exact AI | ].
  destruct (external_call_deterministic _ _ _ _ _ _ _ _ _ EC EC2) as [<- <-]. clear EC2.
  assert (VA: forall b, Mem.valid_block m b -> Mem.valid_block m' b)
    by (intros; eapply external_call_valid_block; eauto).
  set (J' := fun b => J b || (if plt b (Mem.nextblock m') then match f' b with None => negb (B b) | Some _ => false end else false)).
  assert (HID: forall b, B b = true -> f' b = None).
  { intros b Z. destruct (f' b) as [[b' d] | ] eqn:F; auto. exfalso.
    destruct (w_vars _ _ _ _ W _ Z) as [Z1 _].
    assert (N: visible b = None).
    { unfold visible. rewrite Z. simpl. destruct (plt _ _); auto. }
    destruct (SEP _ _ _ N F) as [A _]. auto. }
  assert (HIDJ: forall b, J b = true -> f' b = None).
  { intros b Z. destruct (f' b) as [[b' d] | ] eqn:F; auto. exfalso.
    pose proof (w_junk _ _ _ _ W _ Z) as Z1.
    assert (N: visible b = None).
    { unfold visible. rewrite Z, orb_true_r. destruct (plt _ _); auto. }
    destruct (SEP _ _ _ N F) as [A _]. auto. }
  assert (SEEN: forall b b' d, f' b = Some (b', d) -> Mem.valid_block m' b /\ J' b = false /\ B b = false).
  { intros * F. split; [ | split].
    - destruct (plt b (Mem.nextblock m')); auto. rewrite (Mem.mi_freeblocks _ _ _ MI) in F; auto. discriminate.
    - unfold J'. rewrite F. destruct (J b) eqn:Z; [rewrite HIDJ in F by auto; discriminate | ].
      destruct (plt _ _); auto.
    - destruct (B b) eqn:Z; auto. rewrite HID in F by auto. discriminate. }
  assert (G: grows J m J' m').
  { split; [auto | split]; unfold J'; intros b Z.
    - rewrite Z. auto.
    - destruct (J b) eqn:Y; auto. right. simpl in Z. intros V. destruct (plt _ _); [ | discriminate].
      destruct (f' b) eqn:F; [discriminate | ]. destruct (B b) eqn:X; [discriminate | ].
      rewrite (INC b b 0) in F; [discriminate | apply visible_yes; auto]. }
  exists J'. split; [exact G | split; [ | split]].
- constructor.
  + intros b' b (o & ofs & q & n & P & C).
    destruct (f' b') as [[b2 d] | ] eqn:F.
    * right. pose proof (Mem.mi_memval _ _ _ (Mem.mi_inj _ _ _ MI) _ _ _ _ F P) as M. rewrite C in M. inv M.
      match goal with Z: Val.inject _ _ _ |- _ => inv Z end. eapply SEEN; eauto.
    * destruct (B b') eqn:Z.
      { destruct (w_vars _ _ _ _ W _ Z) as [Z1 Z2]. right.
        assert (LU: loc_unmapped visible b' o).
        { unfold loc_unmapped, visible. rewrite Z. simpl. destruct (plt _ _); auto. }
        assert (P0: Mem.perm m b' o Cur Readable) by (eapply Mem.unchanged_on_perm; eauto).
        assert (I: ptr_in m b' b).
        { exists o, ofs, q, n; split; auto. rewrite <- C. symmetry. eapply Mem.unchanged_on_contents; eauto. }
        destruct (w_mem _ _ _ _ W _ _ I) as [Y | (Y1 & Y2 & Y3)]; [congruence | ].
        split; auto. split; auto. eapply still_not_junk; eauto. }
      { left. unfold J'. rewrite F, Z. rewrite pred_dec_true; [apply orb_true_r | ].
        change (Mem.valid_block m' b'). eapply Mem.perm_valid_block; eauto. }
  + unfold J'; intros b Z. apply orb_true_iff in Z. destruct Z as [Z | Z].
    apply VA. eapply w_junk; eauto. destruct (plt b (Mem.nextblock m')); [auto | discriminate].
  + intros b Z. destruct (w_vars _ _ _ _ W _ Z). split; auto. eapply still_not_junk; eauto.
  + intros id b Z. destruct (w_globals _ _ _ _ W _ _ Z) as (? & ? & ?). split; auto. split; auto.
    eapply still_not_junk; eauto.
- intros b o ->. inv VI.
  match goal with Z: f' _ = Some _ |- _ => destruct (SEEN _ _ _ Z) as (? & ? & ?) end. split; auto. split; auto. congruence.
- eapply Mem.unchanged_on_implies; [exact U1 | ]. intros b o Z _.
  unfold loc_unmapped, visible. rewrite Z. simpl. destruct (plt _ _); auto.
Qed.

End EXTERNAL.

(** ** Calls *)

Section CALLS.

Variables (writes: bool) (p: program) (quiet: ident -> list nat).
Let ge := globalenv p.
Hypothesis QUIET: quiet_ok writes p quiet.

Variable B: block -> bool.
Variable lent: bool.            (**r may the call have the address of a variable in [B]? *)
Variable K: cont.
Hypothesis KC: is_call_cont K.

Definition minds (f: function) (X: ident -> bool) (s: statement) (k: cont) : Prop :=
  (forall x, X x = false)
  \/ (lent = true /\ mind writes quiet (declared f) X nobody s = true /\ mind_cont writes quiet (declared f) X nobody k = true).

Lemma minds_part: forall f X s k s' k', minds f X s k ->
  (mind writes quiet (declared f) X nobody s = true -> mind_cont writes quiet (declared f) X nobody k = true ->
   mind writes quiet (declared f) X nobody s' = true /\ mind_cont writes quiet (declared f) X nobody k' = true) ->
  minds f X s' k'.
Proof. intros * [C | (A & C & D)] H; [left; auto | right]. destruct (H C D); auto. Qed.

Definition names (f: function) (e: env) : Prop := forall x, declared f x = true <-> e!x <> None.

(** Then [B] does not change. *)

Definition still : Prop := lent = false \/ writes = false.

(** The frames above [K]. *)

Inductive above (J: block -> bool) (m: mem) : cont -> Prop :=
  | above_same: above J m K
  | above_seq: forall s k, above J m k -> above J m (Kseq s k)
  | above_loop1: forall s1 s2 k, above J m k -> above J m (Kloop1 s1 s2 k)
  | above_loop2: forall s1 s2 k, above J m k -> above J m (Kloop2 s1 s2 k)
  | above_switch: forall k, above J m k -> above J m (Kswitch k)
  | above_call: forall o f e le k X, above J m k -> names f e -> env_ok B J m nobody e -> temps_ok B J m X le ->
      minds f X Sskip k -> above J m (Kcall o f e le k).

Lemma above_grows: forall J m J' m', grows J m J' m' -> forall k, above J m k -> above J' m' k.
Proof.
  induction 2; try (constructor; auto; fail).
  econstructor; eauto. eapply grown_env; eauto. eapply grown_temps; eauto.
Qed.

Lemma above_call_cont: forall J m k, above J m k -> above J m (call_cont k).
Proof.
  induction 1; simpl; auto; try (econstructor; eauto; fail).
  rewrite call_cont_id by exact KC. constructor.
Qed.

Lemma above_uncall: forall J m k, above J m (call_cont k) -> above J m k.
Proof. induction k; simpl; intros; auto; constructor; auto. Qed.

Definition hot_param (h: nat -> bool) (fd: fundef) : Prop :=
  (forall j, h j = false)
  \/ (lent = true /\ exists f, fd = Internal f
      /\ mind writes quiet (declared f) (param_temps h O (fn_params f)) nobody (fn_body f) = true).

Inductive fine (J: block -> bool) : state -> Prop :=
  | fine_state: forall f s k e le m X, world ge B J m -> names f e -> env_ok B J m nobody e -> temps_ok B J m X le ->
      minds f X s k -> above J m k -> fine J (State f s k e le m)
  | fine_call: forall fd args k m h, world ge B J m ->
      (forall j v, nth_error args j = Some v -> value_ok B J m (h j) v) -> hot_param h fd ->
      is_call_cont k -> above J m k -> fine J (Callstate fd args k m)
  | fine_return: forall v k m, world ge B J m -> value_ok B J m false v -> above J m k ->
      fine J (Returnstate v k m).

Lemma hot_cold: forall X, (forall x, X x = false) -> forall a lv, hot X nobody lv a = false.
Proof.
  intros X C. induction a; simpl; intros; auto; rewrite ?IHa, ?IHa1, ?IHa2, ?andb_false_r; auto.
Qed.

Lemma args_ok: forall J e le m X V, world ge B J m -> env_ok B J m V e -> temps_ok B J m X le ->
  forall al tys args, eval_exprlist ge e le m al tys args ->
  forall j v, nth_error args j = Some v ->
  exists a, nth_error al j = Some a /\ value_ok B J m (hot X V false a) v.
Proof.
  intros * W E T. induction 1; intros j v N; destruct j; simpl in *; try discriminate; eauto.
  inv N. exists a; split; auto. eapply value_ok_cast; eauto. eapply eval_hot; eauto.
Qed.

Lemma args_mind_nth: forall local X V a al j i b, args_mind quiet local X V a i al = true ->
  nth_error al j = Some b -> hot X V false b = true -> quiet_at quiet local a (i + j) = true.
Proof.
  induction al; intros j i b A N H; destruct j; simpl in *; try discriminate;
  apply andb_true_iff in A; destruct A as [A1 A2].
- inv N. rewrite H in A1. rewrite Nat.add_0_r. exact A1.
- rewrite Nat.add_succ_r. rewrite <- Nat.add_succ_l. eauto.
Qed.

Lemma param_temps_mono: forall (h h': nat -> bool) l i x, (forall j, h j = true -> h' j = true) ->
  param_temps h i l x = true -> param_temps h' i l x = true.
Proof.
  induction l as [ | [y t] l]; simpl; intros i x I H; auto.
  apply orb_true_iff in H. apply orb_true_iff. destruct H as [H | H]; [left | right; auto].
  apply andb_true_iff in H. destruct H as [H1 H2]. rewrite (I _ H1), H2. auto.
Qed.

(** Which function a call with a hot argument calls. *)

Lemma quiet_callee: forall f e le m a j vf fd, names f e ->
  quiet_at quiet (declared f) a j = true -> eval_expr ge e le m a vf -> Genv.find_funct ge vf = Some fd ->
  exists g f1, fd = Internal f1 /\ keeps_quiet writes quiet f1 (quiet g) = true /\ In j (quiet g)
    /\ (forall i, quiet_at quiet (declared f) a i = true -> In i (quiet g)).
Proof.
  intros * E1 Q EV FF. destruct a; try discriminate. destruct t; try discriminate. simpl in Q.
  apply andb_true_iff in Q. destruct Q as [Q1 Q2]. apply negb_true_iff in Q1.
  apply existsb_exists in Q2. destruct Q2 as (j' & I & EQ). apply Nat.eqb_eq in EQ. subst j'.
  destruct (QUIET i) as (f1 & D & KQ). { intros Z. rewrite Z in I. contradiction. }
  exists i, f1. split; [ | split; [exact KQ | split; [exact I | ]]].
- inv EV. match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end.
  + exfalso. assert (declared f i = true) by (apply E1; congruence). congruence.
  + match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end; try discriminate.
    match goal with X: Genv.find_symbol _ _ = Some ?l |- _ => rename X into FS; rename l into b1 end.
    pose proof (defined _ _ _ _ D FS) as D1. simpl in FF.
    destruct (Ptrofs.eq_dec _ _); [ | discriminate]. 
    change (Genv.find_funct_ptr (globalenv p) b1 = Some fd) in FF. congruence.
- simpl. intros i1 Z. apply andb_true_iff in Z. destruct Z as [_ Z].
  apply existsb_exists in Z. destruct Z as (j' & I1 & EQ). apply Nat.eqb_eq in EQ. subst; auto.
Qed.
(** What a call gives to its callee. *)

Lemma args_hot: forall J f e le m X V a al tys args vf fd, lent = true ->
  world ge B J m -> names f e -> env_ok B J m V e -> temps_ok B J m X le ->
  args_mind quiet (declared f) X V a O al = true ->
  eval_expr ge e le m a vf -> eval_exprlist ge e le m al tys args -> Genv.find_funct ge vf = Some fd ->
  exists h, (forall j v, nth_error args j = Some v -> value_ok B J m (h j) v) /\ hot_param h fd.
Proof.
  intros * L W NM EO TO M EF EL FF. pose proof (args_ok _ _ _ _ _ _ W EO TO _ _ _ EL) as AR.
  destruct (existsb (fun j => match nth_error al j with Some b => hot X V false b | None => false end)
              (seq 0 (length al))) eqn:SOME.
- apply existsb_exists in SOME. destruct SOME as (j & _ & H).
  destruct (nth_error al j) as [b | ] eqn:N; [ | discriminate].
  pose proof (args_mind_nth _ _ _ _ _ _ _ _ M N H) as Q.
  destruct (quiet_callee _ _ _ _ _ _ _ _ NM Q EF FF) as (g & f1 & -> & KQ & _ & ALL).
  exists (fun j => existsb (Nat.eqb j) (quiet g)). split; [ | right; eauto].
  intros i v N1. destruct (AR _ _ N1) as (b1 & N2 & Z). eapply value_ok_more; [exact Z | ].
  intros H1. apply existsb_exists. exists i. split; [ | apply Nat.eqb_refl]. apply ALL.
  exact (args_mind_nth _ _ _ _ _ _ _ _ M N2 H1).
- exists (fun _ => false). split; [ | left; auto].
  intros j v N. destruct (AR _ _ N) as (b & N1 & Z). eapply value_ok_more; [exact Z | ].
  intros H. exfalso. enough (E: true = false) by discriminate. rewrite <- SOME. symmetry.
  apply existsb_exists. exists j. rewrite N1. split; auto.
  apply in_seq. assert (j < length al)%nat by (apply nth_error_Some; congruence). lia.
Qed.

Lemma names_alloc: forall f m e m', alloc_variables ge empty_env m (fn_vars f) e m' -> names f e.
Proof.
  intros * AL x. unfold declared. rewrite existsb_exists.
  pose proof (Bodies.alloc_names _ _ _ _ _ _ AL x) as A. unfold empty_env in A. rewrite PTree.gempty in A. split.
- intros ([y ty] & IN & E) N. apply Pos.eqb_eq in E. simpl in E. subst y. apply A in N.
  apply (proj2 N). apply in_map_iff. exists (x, ty); auto.
- intros N. destruct (in_dec peq x (var_names (fn_vars f))) as [I | I]; [ | exfalso; tauto].
  apply in_map_iff in I. destruct I as ([y ty] & E & I). exists (y, ty). simpl in *. subst.
  split; auto. apply Pos.eqb_refl.
Qed.

Lemma params_ok: forall J m h params i rest le0 le, bind_parameter_temps params rest le0 = Some le ->
  forall X, (forall x, param_temps h i params x = true -> X x = true) ->
  (forall j v, nth_error rest j = Some v -> value_ok B J m (h (i + j)%nat) v) ->
  temps_ok B J m X le0 -> temps_ok B J m X le.
Proof.
  induction params as [ | [x ty] params]; simpl; intros * BP X IN A T.
- destruct rest; inv BP. auto.
- destruct rest as [ | v rest]; [discriminate | ]. eapply IHparams; [exact BP | | | ].
  + intros y H. apply IN. rewrite H. apply orb_true_r.
  + intros j w N. replace (S i + j)%nat with (i + S j)%nat by lia. apply A. exact N.
  + apply set_temps; auto. eapply value_ok_more; [apply (A O); reflexivity | ].
    rewrite Nat.add_0_r. intros H. apply IN. rewrite H, Pos.eqb_refl. auto.
Qed.

Lemma undef_temps: forall J m X l, temps_ok B J m X (create_undef_temps l).
Proof.
  induction l as [ | [x ty] l]; simpl.
- intros x v H. rewrite PTree.gempty in H. discriminate.
- apply set_temps; auto. intros b o H. discriminate.
Qed.

Lemma env_blocks_cold: forall J m e b lo hi, env_ok B J m nobody e -> B b = true ->
  In (b, lo, hi) (blocks_of_env ge e) -> False.
Proof.
  intros * EO BB I. unfold blocks_of_env in I. apply in_map_iff in I. destruct I as ([x [b1 ty]] & E & I).
  apply PTree.elements_complete in I. unfold block_of_binding in E. inv E.
  destruct (EO _ _ _ I) as (_ & _ & Z). discriminate (Z BB).
Qed.

Ltac under A := inv A; [exfalso; generalize KC;
  match goal with Z: K = _ |- _ => rewrite Z | Z: _ = K |- _ => rewrite <- Z end; simpl; tauto | ].

Ltac part M := eapply minds_part; [exact M | simpl; rewrite ?andb_true_iff; intuition auto].

(** One step. If nothing was lent, or only to read, then [B] does not change. *)

Theorem fine_step: forall J s t s', fine J s -> ~ returned K s -> loose_step ge s t s' ->
  exists J', grows J (mem_of s) J' (mem_of s') /\ fine J' s'
    /\ (still -> same B (mem_of s) (mem_of s')).
Proof.
  intros J s t s' F NR ST.
  assert (STAY: forall s1, mem_of s1 = mem_of s -> fine J s1 ->
    exists J', grows J (mem_of s) J' (mem_of s1) /\ fine J' s1 /\ (still -> same B (mem_of s) (mem_of s1))).
  { intros s1 E F1. rewrite E. exists J. split; [apply grows_refl | split; [auto | ]]. intros _; apply Mem.unchanged_on_refl. }
  inv F.
- (* statement *)
  rename H into W, H0 into NM, H1 into EO, H2 into TO, H3 into M, H4 into AB. simpl mem_of in *.
  destruct (eval_hot ge B J m X nobody e le W TO EO) as [EV LV].
  inv_loose ST; try (apply STAY; [reflexivity | ]).
  + (* assign *)
    match goal with Z: eval_lvalue _ _ _ _ _ _ _ _ |- _ => destruct (LV _ _ _ _ Z) as [A _] end.
    destruct (A _ _ eq_refl) as (A1 & A2 & A3).
    match goal with Z: assign_loc _ _ _ _ _ _ _ _ |- _ => rename Z into AS end.
    pose proof (Provenance.assign_perm _ _ _ _ _ _ _ _ AS) as [_ NB].
    assert (G: grows J m J m') by (apply grows_same; unfold Mem.valid_block; rewrite NB; auto).
    exists J. split; [exact G | split].
    * econstructor; eauto using grown_env, grown_temps, above_grows; [ | part M].
      eapply assign_world; [exact W | exact A2 | exact AS | ].
      eapply value_ok_cast; [ | eassumption]. eapply value_ok_more; [apply EV; eassumption | ].
      intros H. destruct M as [M | (_ & M & _)]; [rewrite hot_cold in H; auto; discriminate | ].
      simpl in M. rewrite H in M. rewrite orb_false_r in M. apply andb_true_iff in M. exact (proj1 M).
    * intros L. eapply assign_other; [eassumption | ]. apply not_true_iff_false. intros BB. specialize (A3 BB).
      destruct M as [M | (M & M1 & _)]; [rewrite hot_cold in A3; auto; discriminate | ].
      destruct L as [L | L]; [congruence | ]. simpl in M1. rewrite L, A3, andb_false_r in M1. discriminate.
  + (* set *)
    econstructor; eauto; [ | part M]. apply set_temps; auto.
    eapply value_ok_more; [apply EV; eassumption | ]. intros H.
    destruct M as [M | (_ & M & _)]; [rewrite hot_cold in H; auto; discriminate | ].
    simpl in M. rewrite H in M. exact M.
  + (* call *)
    match goal with Z: eval_exprlist _ _ _ _ _ _ _ |- _ => rename Z into EL end.
    pose proof (args_ok _ _ _ _ _ _ W EO TO _ _ _ EL) as AR.
    assert (AB': above J m (Kcall optid f e le k)) by (econstructor; eauto; part M).
    destruct M as [M | (L & M & _)].
    { apply fine_call with (h := fun _ => false); auto; [ | left; auto | exact Logic.I].
      intros j v N. destruct (AR _ _ N) as (b & _ & Z). rewrite hot_cold in Z; auto. }
    destruct (args_hot _ _ _ _ _ _ _ _ _ _ _ _ _ L W NM EO TO M ltac:(eassumption) EL ltac:(eassumption)) as (h & HH1 & HH2).
    eapply fine_call; eauto. exact Logic.I.
  + (* builtin *)
    match goal with Z: eval_exprlist _ _ _ _ _ _ _ |- _ => rename Z into EL end.
    pose proof (args_ok _ _ _ _ _ _ W EO TO _ _ _ EL) as AR.
    match goal with Z: external_call _ _ _ _ _ _ _ |- _ => rename Z into EC end.
    edestruct external_world as (J' & G & W' & V' & SM); [exact W | exact EC | | ].
    { intros a I. apply In_nth_error in I. destruct I as (j & N). destruct (AR _ _ N) as (b & N1 & Z).
      eapply value_ok_more; [exact Z | ]. intros H.
      destruct M as [M | (_ & M & _)]; [rewrite hot_cold in H; auto | ].
      simpl in M. rewrite forallb_forall in M. specialize (M _ (nth_error_In _ _ N1)). rewrite H in M. discriminate. }
    exists J'. split; [exact G | split; auto].
    econstructor; eauto using grown_env, above_grows; [ | part M].
    destruct optid; simpl; [ | eapply grown_temps; eauto]. apply set_temps; [eapply grown_temps; eauto | ].
    eapply value_ok_more; [exact V' | discriminate].
  + econstructor; eauto; [part M | constructor; auto].
  + under AB. econstructor; eauto; part M.
  + under AB. econstructor; eauto; part M.
  + under AB. econstructor; eauto; part M.
  + econstructor; eauto. part M. destruct b; auto.
  + econstructor; eauto; [part M | constructor; auto].
  + under AB. econstructor; eauto; [part M | constructor; auto].
  + under AB. econstructor; eauto; part M.
  + under AB. econstructor; eauto; part M.
  + under AB. econstructor; eauto; part M.
  + (* return *)
    match goal with Z: Mem.free_list _ _ = _ |- _ => rename Z into FL end.
    destruct (free_vars _ _ _ FL) as (F1 & F2 & F3). exists J.
    assert (G: grows J m J m') by (apply grows_same; auto). split; [exact G | split].
    * constructor; [eapply world_after; eauto | intros ? ? Z; discriminate | ].
      apply above_call_cont. eapply above_grows; eauto.
    * intros _. apply F3. intros b lo hi I. destruct (B b) eqn:BB; auto. exfalso. eapply env_blocks_cold; eauto.
  + match goal with Z: Mem.free_list _ _ = _ |- _ => rename Z into FL end.
    destruct (free_vars _ _ _ FL) as (F1 & F2 & F3). exists J.
    assert (G: grows J m J m') by (apply grows_same; auto). split; [exact G | split].
    * constructor; [eapply world_after; eauto | | apply above_call_cont; eapply above_grows; eauto].
      eapply grown_value; [exact G | ]. eapply value_ok_cast; [ | eassumption].
      eapply value_ok_more; [apply EV; eassumption | ]. intros H.
      destruct M as [M | (_ & M & _)]; [rewrite hot_cold in H; auto | ]. simpl in M. rewrite H in M. discriminate.
    * intros _. apply F3. intros b lo hi I. destruct (B b) eqn:BB; auto. exfalso. eapply env_blocks_cold; eauto.
  + match goal with Z: Mem.free_list _ _ = _ |- _ => rename Z into FL end.
    destruct (free_vars _ _ _ FL) as (F1 & F2 & F3). exists J.
    assert (G: grows J m J m') by (apply grows_same; auto). split; [exact G | split].
    * constructor; [eapply world_after; eauto | intros ? ? Z; discriminate | eapply above_grows; eauto].
    * intros _. apply F3. intros b lo hi I. destruct (B b) eqn:BB; auto. exfalso. eapply env_blocks_cold; eauto.
  + (* switch *)
    econstructor; eauto; [ | constructor; auto]. destruct M as [M | (L & M & MK)]; [left; auto | ].
    right. split; [exact L | ]. split; [apply mind_chosen; exact M | exact MK].
  + under AB. econstructor; eauto; part M.
  + under AB. econstructor; eauto; part M.
  + econstructor; eauto; part M.
  + (* goto *)
    match goal with Z: find_label _ _ _ = _ |- _ => apply find_label_call_cont in Z; rename Z into FL end.
    econstructor; eauto.
    * destruct M as [M | (_ & M & _)]; [left; auto | discriminate].
    * apply above_uncall. rewrite FL, call_cont_idem. apply above_call_cont. auto.
- (* entry *)
  rename H into W, H0 into AR, H1 into HP, H2 into CC, H3 into AB. simpl mem_of in *. inv_loose ST.
  + match goal with Z: function_entry2 _ _ _ _ _ _ _ |- _ => inv Z end.
    match goal with Z: alloc_variables _ _ _ _ _ _ |- _ => rename Z into AL end.
    destruct (alloc_vars _ _ _ _ _ _ AL) as (A1 & A2 & A3 & A4). exists J.
    assert (G: grows J m J m1) by (apply grows_same; auto). split; [exact G | split].
    * assert (EO: env_ok B J m1 nobody e).
      { intros x b ty X. destruct (A3 _ _ _ X) as [Y | [Y Z]].
        - unfold empty_env in Y. rewrite PTree.gempty in Y. discriminate.
        - split; auto. split.
          destruct (J b) eqn:JJ; auto. exfalso. apply Y. eapply w_junk; eauto.
          intros BB. exfalso. apply Y. eapply w_vars; eauto. }
      apply fine_state with (X := param_temps h O (fn_params f)); eauto using names_alloc, above_grows;
        [eapply world_after; eauto | | ].
      { eapply params_ok with (h := h) (i := O); [eassumption | | | apply undef_temps].
        - auto.
        - intros j v N. eapply grown_value; eauto. }
      destruct HP as [HP | (L & f1 & E & HP)].
      { left. intros x. clear - HP. generalize O. induction (fn_params f) as [ | [y t] l]; simpl; intros; auto.
        rewrite HP. simpl. auto. }
      { inv E. right. split; auto. split; auto.
        destruct k; try contradiction; reflexivity. }
    * intros _. apply A4.
  + match goal with Z: external_call _ _ _ _ _ _ _ |- _ => rename Z into EC end.
    edestruct external_world as (J' & G & W' & V' & SM); [exact W | exact EC | | ].
    { intros a I. apply In_nth_error in I. destruct I as (j & N). eapply value_ok_more; [eapply AR; eauto | ].
      destruct HP as [HP | (_ & f1 & E & _)]; [rewrite HP; auto | discriminate]. }
    exists J'. split; [exact G | split; auto]. constructor; eauto using above_grows.
- (* return to a caller *)
  rename H into W, H0 into V, H1 into AB. simpl mem_of in *. inv_loose ST.
  apply STAY; [reflexivity | ]. inv AB; [exfalso; apply NR; exists v, m; congruence | ].
  econstructor; eauto. destruct optid; simpl; auto. apply set_temps; auto.
  eapply value_ok_more; [exact V | discriminate].
Qed.

Lemma fine_runs: forall n s s', runs ge K n s s' -> forall J, fine J s ->
  exists J', grows J (mem_of s) J' (mem_of s') /\ fine J' s'
    /\ (still -> same B (mem_of s) (mem_of s')).
Proof.
  induction 1; intros J F.
- exists J. split; [apply grows_refl | split; auto]. intros _; apply Mem.unchanged_on_refl.
- destruct (fine_step _ _ _ _ F H H0) as (J1 & G1 & F1 & S1). destruct (IHruns _ F1) as (J2 & G2 & F2 & S2).
  exists J2. split; [eapply grows_trans; eauto | split; auto]. intros L. eapply same_trans; eauto.
Qed.

(** A whole call. *)

Theorem call_reach: forall J n fd args m v m' h, world ge B J m ->
  (forall j w, nth_error args j = Some w -> value_ok B J m (h j) w) -> hot_param h fd ->
  runs ge K n (Callstate fd args K m) (Returnstate v K m') ->
  exists J', grows J m J' m' /\ world ge B J' m' /\ value_ok B J' m' false v /\ (still -> same B m m').
Proof.
  intros * W A H R. destruct (fine_runs _ _ _ R J) as (J' & G & F & SM).
  { econstructor; eauto. constructor. }
  exists J'. inv F. auto.
Qed.

End CALLS.
