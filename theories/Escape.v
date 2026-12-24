(** * Nothing escapes

  [Checker] proves that no accepted program violates the discipline, as seen by a monitor
  that follows variables. This file proves that the monitor misses nothing: in an accepted
  program, a pointer to a tracked resource is only ever found in variables that the monitor
  knows about, so it cannot be used without being seen.

  The conclusion, [no_access_after_release], does not mention variables or handles: no
  statement of a followed function accesses the memory of a resource that has been
  released, however it obtained the pointer.

  [live_not_released] is about the other direction: what the monitor believes to be live has
  not been released by any function, primitives included.

  Primitives are not followed, so their signatures are not enough here: they could keep a
  copy of a pointer. [honest], in [Frames], says what is assumed of them. *)

From Stdlib Require Import Program.Equality Classical.
From compcert Require Import Coqlib Maps AST Integers Values Memory Memdata Globalenvs Events.
From compcert Require Import Smallstep Ctypes Cop Clight.
From Verown Require Import Ownership ClightMonitor Simulation Invariant Contract Checker
  Provenance Frames.

Section STEPS.

Variable sp: spec.
Variable ge: genv.

Notation world := (world ge).
Notation frame_ok := (frame_ok sp ge).
Notation frames := (frames sp ge).

(** ** Assignments *)

Lemma ptemps_assign: forall E e a1 a2, ptemps (assign_place E e a1 a2) = ptemps E.
Proof.
  intros. unfold assign_place.
  destruct a1; auto; try (destruct (e!i); auto; fail);
  destruct (var_base _) as [[] | ]; auto; destruct (e!_); auto; destruct (handle_of _ _); auto.
Qed.

Lemma assign_place_some: forall E e a1 a2 id h,
  handle_of E a2 = Some h -> var_base a1 = Some (PVar id) -> e!id <> None ->
  assign_place E e a1 a2 = set_var id (Some h) E.
Proof.
  intros * HO VB NE. unfold assign_place. rewrite HO.
  destruct a1; try discriminate VB.
- simpl in VB. inv VB. destruct (e!id); congruence.
- rewrite VB. destruct (e!id); congruence.
Qed.

Lemma assign_place_none: forall E e a1 a2,
  handle_of E a2 = None ->
  assign_place E e a1 a2 = E
  \/ exists id ty, a1 = Evar id ty /\ e!id <> None /\ assign_place E e a1 a2 = set_var id None E.
Proof.
  intros * HO. unfold assign_place. rewrite HO.
  destruct a1; auto; try (destruct (var_base _) as [[] | ]; auto; destruct (e!_); auto; fail).
  destruct (e!i) eqn:X; auto. right. exists i, t; split; auto. split; auto. congruence.
Qed.

Lemma cast_copied: forall v2 t2 t1 m v,
  sem_cast v2 t2 t1 m = Some v -> copied t1 = true -> loads t2 = false.
Proof.
  unfold copied, sem_cast; intros * CV C.
  destruct t1; try discriminate C;
  try (destruct i, s; discriminate C); try (destruct f; discriminate C);
  destruct t2; auto; try discriminate CV;
  try (destruct i0; discriminate CV); try (destruct i1; discriminate CV);
  try (destruct f; discriminate CV); destruct v2; discriminate CV.
Qed.

Section ASSIGN.

Variables (L: ledger) (B: block -> option resource) (H: homes) (m: mem) (K: cont).
Variables (d: nat) (f: function) (e: env) (le: temp_env) (E: penv).
Hypothesis W: world B H m K.
Hypothesis F: frame_ok L B H m d f e le E.

Variables (a1 a2: expr) (loc: block) (ofs: ptrofs) (bf: bitfield) (v2 v: val) (m': mem).
Hypothesis TI: tight sp (hidden_of sp f) e E (Sassign a1 a2).
Hypothesis LV: eval_lvalue ge e le m a1 loc ofs bf.
Hypothesis RV: eval_expr ge e le m a2 v2.
Hypothesis CV: sem_cast v2 (typeof a2) (typeof a1) m = Some v.
Hypothesis AL: assign_loc ge (typeof a1) m loc ofs bf v m'.

Lemma var_base_root: forall a q, var_base a = Some q -> In q (roots true a).
Proof.
  destruct a; simpl; intros q X; try discriminate; [inv X; auto | rewrite X; simpl; auto].
Qed.

Lemma brought_ok: forall b, brings m (typeof a1) v b ->
  Mem.valid_block m b /\ ~ private H b
  /\ forall r, B b = Some r -> exists h, handle_of E a2 = Some h /\ res L h r.
Proof.
  destruct TI as (O & _ & U & _ & CB). simpl in O.
  apply open_app in O. destruct O as [_ O]. apply open_app in O. destruct O as [O2 OA].
  intros b BR. unfold brings in BR. destruct (copied (typeof a1)) eqn:C.
- pose proof (cast_copied _ _ _ _ _ CV C) as LD.
  destruct BR as (b2 & o2 & VE & P). rewrite VE in CV. apply cast_ptr in CV.
  destruct (w_memory _ _ _ _ _ W _ _ P) as (V & NP & TP). split; auto. split; auto.
  intros r X. assert (P2: private H b2) by (apply TP; unfold tracked; congruence).
  destruct (proj1 (origin sp ge L B H m K d f e le E W F) _ _ RV O2 _ _ CV) as (_ & AD & BA).
  destruct (var_base a2) as [q | ] eqn:VB;
    [ | exfalso; destruct (CB eq_refl) as [Z | [_ Z]]; [congruence | ];
        eapply open_not_hidden; eauto using vars_private].
  destruct (BA LD _ VB) as (id & -> & [(ty & Y) | (_ & _ & Y)]); [ | contradiction].
  apply var_base_root in VB. rewrite <- roots_lv in VB by auto.
  destruct (f_vars _ _ _ _ _ _ _ _ _ _ _ F _ _ _ Y) as (_ & _ & Z).
  destruct (Z _ _ P X) as (h & Z1 & Z2). exists h; split; auto. eapply U; eauto.
- destruct BR as (o & VE). rewrite VE in CV. apply cast_ptr in CV.
  eapply eval_value; eauto.
Qed.

Lemma stored_in: forall b' b, ptr_in m' b' b -> ptr_in m b' b \/ (b' = loc /\ brings m (typeof a1) v b).
Proof. intros. eapply assign_ptr; eauto. Qed.

(** A tracked pointer is stored in a variable that may hold it. *)

Lemma target_var: forall h, handle_of E a2 = Some h -> exists id ty,
  var_base a1 = Some (PVar id) /\ e!id = Some (loc, ty) /\ hidden_of sp f id = true
  /\ ((exists ty, a1 = Evar id ty) \/ lookup E (PVar id) = None \/ lookup E (PVar id) = Some h).
Proof.
  intros h HO. destruct TI as (O & _ & _ & ST & _). simpl in O.
  apply open_app in O. destruct O as [O1 _].
  destruct (ST _ HO) as (id & VB & HI & NE & C).
  destruct (proj2 (origin sp ge L B H m K d f e le E W F) _ _ _ _ LV O1) as (_ & _ & BA).
  destruct (BA _ VB) as (id' & X & [(ty & Y) | (Y & _)]); inv X; [ | congruence].
  exists id', ty; auto.
Qed.

Lemma stored_tracked: forall b' b r, ptr_in m' b' b -> B b = Some r ->
  ptr_in m b' b \/ exists h, b' = loc /\ handle_of E a2 = Some h /\ res L h r.
Proof.
  intros * P X. destruct (stored_in _ _ P) as [ | [-> BR]]; auto. right.
  apply brought_ok in BR. destruct BR as (_ & _ & Y). destruct (Y _ X) as (h & Z). eauto.
Qed.

Lemma assign_unchanged: unchanged B H m B H m'.
Proof.
  destruct (assign_perm _ _ _ _ _ _ _ _ AL) as [PE NX]. constructor.
- intros b V. unfold Mem.valid_block in *. rewrite NX. auto.
- intros. apply PE; auto.
Qed.

Lemma assign_world: world B H m' K.
Proof.
  destruct (assign_perm _ _ _ _ _ _ _ _ AL) as [PE NX].
  assert (VA: forall b, Mem.valid_block m b -> Mem.valid_block m' b)
    by (unfold Mem.valid_block; intros; rewrite NX; auto).
  constructor.
- intros b' b P. destruct (stored_in _ _ P) as [Q | [-> BR]].
  + destruct (w_memory _ _ _ _ _ W _ _ Q) as (X & Y & Z). auto.
  + destruct (brought_ok _ BR) as (X & Y & Z). split; auto. split; auto.
    intros T. unfold tracked in T. destruct (B b) as [r | ] eqn:BB; [ | congruence].
    destruct (Z _ eq_refl) as (h & HO & _). destruct (target_var _ HO) as (id & ty & _ & Q & HI & _).
    destruct (f_vars _ _ _ _ _ _ _ _ _ _ _ F _ _ _ Q) as (Q1 & _). rewrite HI in Q1.
    exists d, id; auto.
- intros b T. destruct (w_tracked _ _ _ _ _ W _ T); auto.
- intros b T. destruct (w_homes _ _ _ _ _ W _ T) as (X & [Y | Y]); split; auto.
  right. intros x P. apply (Y x). apply PE. auto.
- intros id b X. destruct (w_globals _ _ _ _ _ W _ _ X) as (Y1 & Y2 & Y3). auto.
Qed.

Lemma assign_frame: frame_ok L B H m' d f e le (assign_place E e a1 a2).
Proof.
  constructor.
- intros id w X. rewrite ptemps_assign. eapply value_moves; eauto using assign_unchanged, keeps_refl.
  eapply f_temps; eauto.
- intros id0 b0 ty0 X. destruct (f_vars _ _ _ _ _ _ _ _ _ _ _ F _ _ _ X) as (F1 & F2 & F3).
  split; auto. split.
  { intros x P. apply F2. eapply u_perm; eauto using assign_unchanged.
    eapply w_homes; eauto. congruence. }
  intros b r P BB.
  (* a variable assigned as a whole *)
  assert (WH: forall ty, a1 = Evar id0 ty -> b0 = loc /\ exists h, handle_of E a2 = Some h /\ res L h r).
  { intros ty EA.
    assert (Y: e!id0 = Some (loc, ty) /\ ofs = Ptrofs.zero /\ bf = Full).
    { pose proof LV as LV'. rewrite EA in LV'. clear - LV' X. inv LV'; auto. congruence. }
    destruct Y as (Y1 & Y2 & Y3).
    assert (b0 = loc) by congruence. assert (TE: ty0 = typeof a1) by (rewrite EA; simpl; congruence).
    split; auto. rewrite TE in F2. rewrite H0 in F2, P.
    pose proof AL as AL'. rewrite Y2, Y3 in AL'.
    pose proof (assign_whole _ _ _ _ _ _ AL' F2 _ P) as BR.
    destruct (brought_ok _ BR) as (_ & _ & Y); auto. }
  destruct (handle_of E a2) as [h | ] eqn:HO.
  + destruct (target_var _ HO) as (id & ty & VB & Q & HI & C).
    rewrite (assign_place_some _ _ _ _ _ _ HO VB) by congruence. simpl.
    destruct (peq id0 id).
    * subst id0. rewrite PTree.gss. exists h; split; auto.
      destruct C as [(ty' & EA) | C].
      { destruct (WH _ EA) as (_ & h' & Y & Z). congruence. }
      destruct (stored_tracked _ _ _ P BB) as [O | (h' & _ & Y & Z)]; [ | congruence].
      destruct (F3 _ _ O BB) as (h0 & Y & Z). simpl in C. destruct C; congruence.
    * rewrite PTree.gso by auto.
      destruct (stored_tracked _ _ _ P BB) as [O | (h' & -> & _)]; eauto.
      destruct (f_vars _ _ _ _ _ _ _ _ _ _ _ F _ _ _ Q) as (Q1 & _). congruence.
  + assert (O: ptr_in m b0 b).
    { destruct (stored_tracked _ _ _ P BB) as [O | (h' & _ & Y & _)]; [auto | congruence]. }
    destruct (assign_place_none E e a1 _ HO) as [-> | (id & ty & EA & _ & ->)]; eauto.
    simpl. destruct (peq id0 id).
    * subst id0. destruct (WH _ EA) as (_ & h' & Y & _). congruence.
    * rewrite PTree.gro by auto. eauto.
Qed.

Lemma assign_frames: forall k fl, frames L B H m k fl -> d = length fl -> frames L B H m' k fl.
Proof.
  intros * FS D. eapply frames_move; eauto using assign_unchanged, keeps_refl.
  intros b d0 id h b' r X LT P BB.
  destruct (stored_tracked _ _ _ P BB) as [O | (h' & -> & HO & _)]; auto.
  destruct (target_var _ HO) as (id' & ty & _ & Q & _).
  destruct (f_vars _ _ _ _ _ _ _ _ _ _ _ F _ _ _ Q) as (Q1 & _).
  exfalso. assert (d = d0) by congruence. lia.
Qed.

End ASSIGN.

(** ** Entering a function *)

Record entered (B: block -> option resource) (H0: homes) (m0: mem) (d: nat) (hid: ident -> bool)
               (H: homes) (e: env) (m: mem) : Prop := {
  en_memory: confined (tracked B) (private H) m;
  en_tracked: forall b, tracked B b -> Mem.valid_block m b /\ H b = None;
  en_vars: forall id b ty, e!id = Some (b, ty) ->
    H b = Some (d, id, hid id) /\ (forall x, Mem.perm m b x Max Nonempty -> 0 <= x < sizeof ge ty)
    /\ forall b', ~ ptr_in m b b';
  en_homes: forall b, H b <> None -> Mem.valid_block m b
    /\ (Mem.valid_block m0 b \/ exists id ty, e!id = Some (b, ty));
  en_old: unchanged B H0 m0 B H m;
  en_contents: forall b' b, ptr_in m b' b -> ptr_in m0 b' b
}.

Lemma ptr_in_valid: forall m b' b, ptr_in m b' b -> Mem.valid_block m b'.
Proof. intros m b' b (o & ofs & q & n & P & _). eapply Mem.perm_valid_block; eauto. Qed.

Lemma alloc_entered: forall B H0 m0 d hid e m vars e' m',
  alloc_variables ge e m vars e' m' -> list_norepet (var_names vars) ->
  (forall id, In id (var_names vars) -> e!id = None) ->
  forall H, entered B H0 m0 d hid H e m -> exists H', entered B H0 m0 d hid H' e' m'.
Proof.
  induction 1; simpl; intros ND FR HA EN; eauto. inv ND.
  match goal with X: Mem.alloc _ _ _ = _ |- _ => rename X into AL end.
  pose proof (Mem.alloc_result _ _ _ _ _ AL) as BE.
  assert (NV: ~ Mem.valid_block m b1) by (eapply Mem.fresh_block_alloc; eauto).
  assert (OLD: forall b, Mem.valid_block m b -> Mem.valid_block m1 b)
    by (intros; eapply Mem.valid_block_alloc; eauto).
  assert (PT: forall b' b, ptr_in m1 b' b -> ptr_in m b' b) by (intros; eapply alloc_ptr; eauto).
  set (HB := fun b => if eq_block b b1 then Some (d, id, hid id) else HA b).
  assert (HO: forall b, Mem.valid_block m b -> HB b = HA b).
  { intros b V. unfold HB. destruct (eq_block b b1); auto. congruence. }
  assert (HN: HA b1 = None).
  { destruct (HA b1) eqn:X; auto. exfalso. apply NV. eapply en_homes; eauto. congruence. }
  match goal with X: list_norepet _ |- _ => apply (IHalloc_variables X) with (H := HB) end.
- intros i I. rewrite PTree.gso; auto. intro; subst; contradiction.
- constructor.
  + intros b' b P. apply PT in P. destruct (en_memory _ _ _ _ _ _ _ _ EN _ _ P) as (X & Y & Z).
    split; auto. split.
    * intros (d' & i & Q). rewrite HO in Q by auto. apply Y. exists d', i; auto.
    * intros T. destruct (Z T) as (d' & i & Q). exists d', i.
      rewrite HO; auto. eapply ptr_in_valid; eauto.
  + intros b T. destruct (en_tracked _ _ _ _ _ _ _ _ EN _ T). split; auto. rewrite HO; auto.
  + intros i b t X. rewrite PTree.gsspec in X. destruct (peq i id).
    * inv X. unfold HB. rewrite dec_eq_true. split; auto. split.
      { intros x P. eapply Mem.perm_alloc_3; eauto. }
      { intros b' P. apply PT in P. apply ptr_in_valid in P. contradiction. }
    * destruct (en_vars _ _ _ _ _ _ _ _ EN _ _ _ X) as (Y1 & Y2 & Y3).
      assert (V: Mem.valid_block m b) by (eapply en_homes; eauto; congruence).
      rewrite HO by auto. split; auto. split.
      { intros x P. apply Y2. eapply Mem.perm_alloc_4; eauto. intro; subst; contradiction. }
      { intros b' P. apply PT in P. eapply Y3; eauto. }
  + intros b X. unfold HB in X. destruct (eq_block b b1).
    * subst b. split. eapply Mem.valid_new_block; eauto. right. exists id, ty. apply PTree.gss.
    * destruct (en_homes _ _ _ _ _ _ _ _ EN _ X) as (V & Y). split; auto.
      destruct Y as [Y | (i & t & Y)]; auto. right. exists i, t. rewrite PTree.gso; auto.
      intro; subst. rewrite FR in Y by auto. discriminate.
  + destruct (en_old _ _ _ _ _ _ _ _ EN) as [U1 U2]. constructor.
    * intros b V. destruct (U1 b V) as (X & Y & Z). split; auto. split; auto. rewrite HO; auto.
    * intros b x q V P. apply U2; auto. eapply Mem.perm_alloc_4; eauto.
      intro; subst. apply NV. apply U1; auto.
  + intros b' b P. apply PT in P. eapply en_contents; eauto.
Qed.

Lemma undef_temps: forall l id v, (create_undef_temps l)!id = Some v -> v = Vundef.
Proof.
  induction l as [ | [i t] l]; simpl; intros id v X.
- rewrite PTree.gempty in X. discriminate.
- rewrite PTree.gsspec in X. destruct (peq id i); [congruence | eauto].
Qed.

Lemma params_ok: forall L B H m params vargs al,
  Forall2 (value_ok L B H m) vargs al -> forall le0 le E,
  bind_parameter_temps params vargs le0 = Some le ->
  (forall id v, le0!id = Some v -> value_ok L B H m v (ptemps E)!id) ->
  forall id v, le!id = Some v -> value_ok L B H m v (ptemps (bind_params params al E))!id.
Proof.
  induction params as [ | [i t] params]; simpl; intros vargs al VA le0 le E BP OK.
- destruct vargs; inv BP. inv VA. auto.
- destruct vargs; try discriminate. inv VA. eapply IHparams; eauto.
  intros id w X. simpl. rewrite PTree.gsspec in X. destruct (peq id i).
  + inv X. destruct y; simpl; [rewrite PTree.gss | rewrite PTree.grs]; auto.
  + destruct y; simpl; [rewrite PTree.gso | rewrite PTree.gro]; auto.
Qed.

(** ** Leaving a function *)

Lemma free_list_effect: forall l m m', Mem.free_list m l = Some m' ->
  (forall b, Mem.valid_block m b -> Mem.valid_block m' b)
  /\ (forall b x k q, Mem.perm m' b x k q -> Mem.perm m b x k q)
  /\ (forall b' b, ptr_in m' b' b -> ptr_in m b' b)
  /\ (forall b lo hi x k q, In (b, lo, hi) l -> lo <= x < hi -> ~ Mem.perm m' b x k q).
Proof.
  induction l as [ | [[b0 lo0] hi0] l]; simpl; intros m m' FL.
- inv FL. repeat split; auto. 
- destruct (Mem.free m b0 lo0 hi0) as [m1 | ] eqn:FR; try discriminate.
  destruct (IHl _ _ FL) as (A & X & C & D). split; [ | split; [ | split]].
  + intros. apply A. eapply Mem.valid_block_free_1; eauto.
  + intros. eapply Mem.perm_free_3; eauto.
  + intros. eapply free_ptr; eauto.
  + intros b lo hi x k q [I | I] R P; [ | eapply D; eauto].
    inv I. apply X in P. eapply Mem.perm_free_2; eauto.
Qed.

Lemma free_list_keeps: forall l m m' b x k q, Mem.free_list m l = Some m' ->
  (forall lo hi, ~ In (b, lo, hi) l) -> Mem.perm m b x k q -> Mem.perm m' b x k q.
Proof.
  induction l as [ | [[b0 lo0] hi0] l]; simpl; intros m m' b x k q FL NI P; [congruence | ].
  destruct (Mem.free m b0 lo0 hi0) as [m1 | ] eqn:FR; try discriminate.
  eapply IHl; eauto. intros lo hi I. eapply NI; eauto.
  eapply Mem.perm_free_1; eauto. left. intros ->. eapply NI; eauto.
Qed.

Lemma leave_keeps: forall e m m' b x k q, Mem.free_list m (blocks_of_env ge e) = Some m' ->
  (forall id ty, e!id <> Some (b, ty)) -> Mem.perm m b x k q -> Mem.perm m' b x k q.
Proof.
  intros * FL NE P. eapply free_list_keeps; eauto. intros lo hi I.
  unfold blocks_of_env in I. apply in_map_iff in I. destruct I as ([id [b1 ty]] & X & I).
  simpl in X. inv X. apply PTree.elements_complete in I. eapply NE; eauto.
Qed.

Lemma alloc_keeps: forall e m vars e' m', alloc_variables ge e m vars e' m' ->
  forall b x k q, Mem.perm m b x k q -> Mem.perm m' b x k q.
Proof. induction 1; intros; eauto. apply IHalloc_variables. eapply Mem.perm_alloc_1; eauto. Qed.

Lemma leave_world: forall L B H m d f e le E optid k m',
  world B H m (Kcall optid f e le k) -> frame_ok L B H m d f e le E ->
  Mem.free_list m (blocks_of_env ge e) = Some m' ->
  world B H m' (call_cont k) /\ unchanged B H m B H m'
  /\ forall b' b, ptr_in m' b' b -> ptr_in m b' b.
Proof.
  intros * W F FL. destruct (free_list_effect _ _ _ FL) as (A & X & C & D).
  split; [ | split]; auto; [ | constructor; auto].
  constructor.
- intros b' b P. apply C in P. destruct (w_memory _ _ _ _ _ W _ _ P) as (Y1 & Y2 & Y3). auto.
- intros b T. destruct (w_tracked _ _ _ _ _ W _ T); auto.
- intros b T. destruct (w_homes _ _ _ _ _ W _ T) as (V & R). split; auto.
  destruct R as [R | R]; [ | right; intros x P; apply (R x); auto].
  inv R; auto. right. intros x P.
  match goal with Z: e!_ = Some _ |- _ => rename Z into EB end.
  destruct (f_vars _ _ _ _ _ _ _ _ _ _ _ F _ _ _ EB) as (_ & Y & _).
  eapply D; [ | | exact P].
  + unfold blocks_of_env. apply in_map_iff. exists (id, (b, ty)). split; [reflexivity | ].
    apply PTree.elements_correct; eauto.
  + apply Y. auto.
- intros id b Y. destruct (w_globals _ _ _ _ _ W _ _ Y) as (Y1 & Y2 & Y3). auto.
Qed.

(** ** Primitives *)

(** When a primitive returns a pointer with a handle that acquired its resource, that is
  the pointer's block from then on. *)

Definition learned (L: ledger) (r: option handle) (v: val) (B: block -> option resource) :
    block -> option resource :=
  match v, r with
  | Vptr b _, Some h =>
      if acquired L h then fun b' => if eq_block b' b then Some h else B b' else B
  | _, _ => B
  end.

(** What is known, during a call to a primitive, about the result [res0] that its
  signature announces. The caller's variables will be [E1], and the returned value will
  have the handle [r]. *)

Record pending (L: ledger) (B: block -> option resource) (H: homes) (m: mem)
               (e: env) (E: penv) (sg: fsig) (vargs: list val)
               (res0 r: option handle) (E1: penv) : Prop := {
  p_source: forall b r0, in_source (private H) sg vargs m b -> B b = Some r0 ->
    exists h, res0 = Some h /\ res L h r0;
  p_new: forall h, res0 = Some h -> acquired L h = true -> sig_result sg = ROwned;
  p_out: (sig_out sg = None /\ E1 = E /\ r = res0)
    \/ (exists n id b ty, sig_out sg = Some n /\ E1 = set_var id res0 E /\ r = None
          /\ e!id = Some (b, ty) /\ nth_error vargs n = Some (Vptr b Ptrofs.zero))
    \/ (E1 = E /\ r = None /\ sig_out sg <> None /\ forall b, ~ target sg vargs b)
}.

Lemma set_opt_temps: forall optid r E id,
  (ptemps (set_opt optid r E))!id =
  match optid with Some i => if peq id i then r else (ptemps E)!id | None => (ptemps E)!id end.
Proof.
  intros. destruct optid as [i | ]; auto. simpl. destruct (peq id i).
- subst. destruct r; simpl; [apply PTree.gss | apply PTree.grs].
- destruct r; simpl; [apply PTree.gso | apply PTree.gro]; auto.
Qed.

Lemma set_opt_vars: forall optid r E, pvars (set_opt optid r E) = pvars E.
Proof. destruct optid; auto. Qed.

Lemma set_opttemp_get: forall optid v le id,
  (set_opttemp optid v le)!id =
  match optid with Some i => if peq id i then Some v else le!id | None => le!id end.
Proof. intros. destruct optid as [i | ]; simpl; auto. apply PTree.gsspec. Qed.

Lemma primitive_returns:
  forall L B H m optid f e le k E fl fd sg vargs res0 r E1 v m',
  world B H m (Kcall optid f e le k) ->
  frame_ok L B H m (length fl) f e le E ->
  frames L B H m (call_cont k) fl ->
  pending L B H m e E sg vargs res0 r E1 ->
  well_called ge (tracked B) (private H) fd sg vargs m ->
  respects_pointers (tracked B) (private H) sg vargs m v m' ->
  let B' := learned L r v B in
  world B' H m' (Kcall None f e (set_opttemp optid v le) k)
  /\ frame_ok L B' H m' (length fl) f e (set_opttemp optid v le) (set_opt optid r E1)
  /\ frames L B' H m' (call_cont k) fl
  /\ (forall b, Mem.valid_block m b -> B' b = B b)
  /\ (forall b r0, B' b = Some r0 -> B b = Some r0 \/ res L r0 r0).
Proof.
  intros * W F FS PD WC RP B'.
  assert (BN: forall b r0, B' b = Some r0 -> B b = Some r0
              \/ (exists o, v = Vptr b o /\ r = Some r0 /\ res L r0 r0
                  /\ ~ Mem.valid_block m b /\ forall b', ~ ptr_in m' b' b)).
  { intros b r0 X. unfold B', learned in X. destruct v as [ | | | | | b0 o0]; auto.
    destruct r as [h | ]; auto. destruct (acquired L h) eqn:AC; auto.
    destruct (eq_block b b0); auto. inv X. right. exists o0.
    destruct (p_out _ _ _ _ _ _ _ _ _ _ _ PD) as [(SO & _ & RE) | [(n & id & b & ty & _ & _ & RE & _) | (_ & RE & _)]];
      [ | discriminate | discriminate].
    destruct (rp_new _ _ _ _ _ _ _ RP _ _ eq_refl
               (p_new _ _ _ _ _ _ _ _ _ _ _ PD _ (eq_sym RE) AC) SO) as (N1 & N2).
    repeat split; auto. unfold acquired in AC. unfold res.
    destruct ((handles (own L))!r0) as [[] | ]; try discriminate.
    apply proj_sumbool_true in AC. eexists; split; [reflexivity | auto]. }
  assert (BM: forall b r0, B b = Some r0 -> B' b = Some r0 \/ ~ Mem.valid_block m b).
  { intros b r0 X. destruct (classic (Mem.valid_block m b)); auto. left.
    unfold B', learned. destruct v as [ | | | | | b0 o0]; auto.
    destruct r as [h | ] eqn:RR; auto. destruct (acquired L h) eqn:AC; auto.
    destruct (eq_block b b0); auto. subst b0. exfalso.
    destruct (p_out _ _ _ _ _ _ _ _ _ _ _ PD) as [(SO & _ & RE) | [(n & id & b1 & ty & _ & _ & RE & _) | (_ & RE & _)]];
      [ | discriminate | discriminate].
    destruct (rp_new _ _ _ _ _ _ _ RP _ _ eq_refl
               (p_new _ _ _ _ _ _ _ _ _ _ _ PD _ (eq_sym RE) AC) SO) as (N1 & N2). auto. }
  assert (BV: forall b, Mem.valid_block m b -> B' b = B b).
  { intros b V. destruct (B b) as [r0 | ] eqn:X.
    - destruct (BM _ _ X); [auto | contradiction].
    - destruct (B' b) as [r0 | ] eqn:Y; auto.
      destruct (BN _ _ Y) as [Z | (o & _ & _ & _ & Z & _)]; [congruence | contradiction]. }
  assert (BI: forall b' b r0, ptr_in m' b' b -> B' b = Some r0 -> B b = Some r0).
  { intros b' b r0 P X. destruct (BN _ _ X) as [Z | (o & _ & _ & _ & _ & Z)]; auto.
    exfalso; eapply Z; eauto. }
  assert (TP: forall n b, sig_out sg = Some n -> target sg vargs b ->
              nth_error vargs n = Some (Vptr b Ptrofs.zero) /\ private H b).
  { intros n b SO (n' & o & SO' & N). assert (n' = n) by congruence. subst n'.
    destruct (co_target _ _ _ _ _ _ _ WC _ SO) as [Q | (b1 & _ & _ & _ & _ & _ & N1 & P1 & _)];
      [exfalso; eapply Q; eauto | ].
    assert (b1 = b) by congruence. subst b1. auto. }
  assert (U: unchanged B H m B' H m').
  { constructor. intros b V. split; [eapply rp_valid; eauto | auto]. eapply rp_perm; eauto. }
  (* a tracked pointer in memory is where it was, or in the variable for the result *)
  assert (PI: forall b' b r0, ptr_in m' b' b -> B' b = Some r0 ->
     ptr_in m b' b \/ (exists n, sig_out sg = Some n /\ target sg vargs b'
                               /\ exists h, res0 = Some h /\ res L h r0)).
  { intros b' b r0 P X. pose proof (BI _ _ _ P X) as X0.
    destruct (rp_memory _ _ _ _ _ _ _ RP _ _ P) as (_ & _ & Y).
    destruct Y as [[_ Y] | [Y1 Y2]]; auto. unfold tracked; congruence.
    right. destruct Y1 as (n & o & SO & N). exists n; split; auto. split. exists n, o; auto.
    eapply p_source; eauto. }
  split; [ | split; [ | split; [ | split; [exact BV | ]]]];
    [ | | | intros b r0 X; destruct (BN _ _ X) as [ | (o & _ & _ & Y & _)]; auto].
- constructor.
  + intros b' b P. destruct (rp_memory _ _ _ _ _ _ _ RP _ _ P) as (X & Y & Z).
    split; auto. split; auto. intros T. unfold tracked in T.
    destruct (B' b) as [r0 | ] eqn:BB; [ | congruence].
    destruct (PI _ _ _ P BB) as [O | (n & SO & TG & _)].
    * eapply w_memory; eauto. unfold tracked. rewrite (BI _ _ _ P BB). discriminate.
    * eapply TP; eauto.
  + intros b T. unfold tracked in T. destruct (B' b) as [r0 | ] eqn:BB; [ | congruence].
    destruct (BN _ _ BB) as [Z | (o & V & _ & _ & NV & _)].
    * destruct (w_tracked _ _ _ _ _ W b) as (V & Y). unfold tracked; congruence.
      split; auto. eapply rp_valid; eauto.
    * split. eapply rp_result; eauto.
      destruct (H b) eqn:HB; auto. exfalso. apply NV. eapply w_homes; eauto. congruence.
  + intros b T. destruct (w_homes _ _ _ _ _ W _ T) as (V & Y). split. eapply rp_valid; eauto.
    destruct Y as [Y | Y]; [left; eapply running_cont; eauto | right].
    intros x P. apply (Y x). eapply rp_perm; eauto.
  + intros id b X. destruct (w_globals _ _ _ _ _ W _ _ X) as (Y1 & Y2 & Y3).
    rewrite BV by auto. split; auto. split; auto. eapply rp_valid; eauto.
- constructor.
  + intros id w X. rewrite set_opt_temps. rewrite set_opttemp_get in X.
    assert (OLD: le!id = Some w -> value_ok L B' H m' w (ptemps E1)!id).
    { intros Y. assert (ptemps E1 = ptemps E) as ->.
      { destruct (p_out _ _ _ _ _ _ _ _ _ _ _ PD) as [(_ & -> & _) | [(n & i & b & ty & _ & -> & _) | (-> & _)]]; auto. }
      eapply value_moves; eauto using keeps_refl. eapply f_temps; eauto. }
    destruct optid as [i | ]; auto. destruct (peq id i); auto. inv X.
    intros b o ->. destruct (rp_result _ _ _ _ _ _ _ RP _ _ eq_refl) as (Y1 & Y2 & Y3).
    split; auto. split; auto. intros r0 BB.
    destruct (BN _ _ BB) as [Z | (o' & _ & RE & RR & _)]; [ | eauto].
    destruct Y3 as (SO & IS). unfold tracked; congruence.
    destruct (p_out _ _ _ _ _ _ _ _ _ _ _ PD) as [(_ & _ & ->) | [(n & i' & b' & ty & SO' & _) | (_ & _ & SO' & _)]];
      [ | congruence | congruence].
    eapply p_source; eauto.
  + intros id b ty X. rewrite set_opt_vars.
    destruct (f_vars _ _ _ _ _ _ _ _ _ _ _ F _ _ _ X) as (F1 & F2 & F3). split; auto. split.
    { intros x P. apply F2. eapply rp_perm; eauto. eapply w_homes; eauto. congruence. }
    intros b' r0 P BB.
    destruct (p_out _ _ _ _ _ _ _ _ _ _ _ PD)
      as [(SO & -> & _) | [(n & i & bt & t & SO & -> & _ & EB & N) | (-> & _ & _ & NT)]].
    * destruct (PI _ _ _ P BB) as [O | (n & SO' & _)]; [ | congruence]. eapply F3; eauto.
    * destruct (f_vars _ _ _ _ _ _ _ _ _ _ _ F _ _ _ EB) as (G1 & _).
      destruct (rp_memory _ _ _ _ _ _ _ RP _ _ P) as (_ & _ & Z).
      pose proof (BI _ _ _ P BB) as BB0.
      destruct Z as [[NT O] | [TG IS]]. unfold tracked; congruence.
      { assert (id <> i).
        { intro; subst i. apply NT. exists n, Ptrofs.zero. split; auto. congruence. }
        destruct (F3 _ _ O BB0) as (h & Y & Z). exists h; split; auto.
        simpl. destruct res0; simpl; [rewrite PTree.gso | rewrite PTree.gro]; auto. }
      { destruct (TP _ _ SO TG) as (N' & _). assert (bt = b) by congruence. subst bt.
        assert (i = id) by congruence. subst i.
        destruct (p_source _ _ _ _ _ _ _ _ _ _ _ PD _ _ IS BB0) as (h & -> & Z).
        exists h; split; auto. simpl. apply PTree.gss. }
    * destruct (PI _ _ _ P BB) as [O | (n & _ & TG & _)]; [ | exfalso; eapply NT; eauto].
      eapply F3; eauto.
- eapply frames_move; eauto using keeps_refl.
  intros b d id h b' r0 X LT P BB.
  destruct (PI _ _ _ P BB) as [O | (n & SO & TG & _)]; auto.
  destruct (TP _ _ SO TG) as (N & _). exfalso.
  destruct (p_out _ _ _ _ _ _ _ _ _ _ _ PD)
    as [(SO' & _) | [(n' & i & bt & t & SO' & _ & _ & EB & N') | (_ & _ & _ & NT)]];
    [congruence | | eapply NT; eauto].
  destruct (f_vars _ _ _ _ _ _ _ _ _ _ _ F _ _ _ EB) as (G1 & _).
  assert (n' = n) by congruence. subst n'. assert (bt = b) by congruence. subst bt.
  assert (d = length fl) by congruence. lia.
Qed.

(** ** The arguments of a call *)

Lemma eval_arg: forall e le m al tys vargs, eval_exprlist ge e le m al tys vargs ->
  forall i v, nth_error vargs i = Some v -> exists a ty v1,
  nth_error al i = Some a /\ nth_error tys i = Some ty
  /\ eval_expr ge e le m a v1 /\ sem_cast v1 (typeof a) ty m = Some v.
Proof.
  induction 1; intros i v N. destruct i; discriminate.
  destruct i; simpl in N |- *; [inv N; eauto 8 | eauto].
Qed.

Lemma eval_arg': forall e le m al tys vargs, eval_exprlist ge e le m al tys vargs ->
  forall i a, nth_error al i = Some a -> exists v ty v1,
  nth_error vargs i = Some v /\ nth_error tys i = Some ty
  /\ eval_expr ge e le m a v1 /\ sem_cast v1 (typeof a) ty m = Some v.
Proof.
  induction 1; intros i x N. destruct i; discriminate.
  destruct i; simpl in N |- *; [inv N; eauto 8 | eauto].
Qed.

Lemma open_flat_map: forall hid (g: expr -> list ident) l, open hid (flat_map g l) ->
  forall a, In a l -> open hid (g a).
Proof.
  intros hid g l O a I id J. apply O. apply in_flat_map. eauto.
Qed.

Lemma base_addrs: forall a q id, var_base a = Some q -> In id (addrs true a) -> q = PVar id.
Proof.
  induction a; simpl; intros q id V I; try discriminate; eauto.
  inv V. destruct I as [-> | []]; auto.
Qed.

Lemma addrs_roots: forall a lv id, In id (addrs lv a) -> In (PVar id) (roots lv a).
Proof.
  induction a; simpl; intros lv id I; try contradiction; auto.
- destruct (_ || _); [destruct I as [-> | []]; auto | contradiction].
- destruct (_ || _); [auto | contradiction].
- destruct b; try contradiction; apply in_app_iff in I; apply in_app_iff; destruct I; auto.
- destruct (_ || _); [ | contradiction]. destruct (var_base a) as [q | ] eqn:V; auto.
  left. eapply base_addrs; eauto.
Qed.

Lemma cast_value: forall L B H m v oh t1 t2 v',
  value_ok L B H m v oh -> sem_cast v t1 t2 m = Some v' -> value_ok L B H m v' oh.
Proof. intros * V C b o ->. apply cast_ptr in C. eauto. Qed.

Lemma cast_pointer: forall b o t ty a m v,
  sem_cast (Vptr b o) t (Tpointer ty a) m = Some v -> v = Vptr b o.
Proof.
  unfold sem_cast; intros * C.
  destruct t; simpl in C; try destruct i; try destruct f; try destruct Archi.ptr64;
  try discriminate; inv C; auto.
Qed.

Section CALL.

Variables (L: ledger) (B: block -> option resource) (H: homes) (m: mem) (K: cont).
Variables (d: nat) (f: function) (e: env) (le: temp_env) (E: penv).
Hypothesis W: world B H m K.
Hypothesis F: frame_ok L B H m d f e le E.

Variables (al: list expr) (tys: list type) (vargs: list val).
Hypothesis EV: eval_exprlist ge e le m al tys vargs.
Hypothesis OD: open (hidden_of sp f) (flat_map derefs al).
Hypothesis UN: Forall (unique E) al.

(** To a function that is followed. *)

Lemma followed_args: open (hidden_of sp f) (flat_map (addrs false) al) ->
  Forall2 (value_ok L B H m) vargs (map (handle_of E) al).
Proof.
  revert OD UN. induction EV; simpl; intros O U OA; constructor;
  apply open_app in O; destruct O; apply open_app in OA; destruct OA; inv U; auto.
  eapply cast_value; eauto. eapply eval_value; eauto.
Qed.

(** To a primitive. *)

Variables (a: expr) (sg: fsig) (targs: list type) (tres: type) (cc: calling_convention).
Variable fd: fundef.
Hypothesis FT: classify_fun (typeof a) = fun_case_f tys tres cc.
Hypothesis TF: type_of_fundef fd = Tfunction tys tres cc.

Lemma arg_handle: forall j b1 o b r, nth_error vargs j = Some (Vptr b1 o) ->
  b1 = b \/ (private H b1 /\ ptr_in m b1 b) -> B b = Some r ->
  exists h, nth_error (map (handle_of E) al) j = Some (Some h) /\ res L h r.
Proof.
  intros j b1 o b r N C X.
  destruct (eval_arg _ _ _ _ _ _ EV _ _ N) as (aj & ty & v1 & N1 & _ & EX & CV).
  apply cast_ptr in CV. subst v1.
  pose proof (nth_error_In _ _ N1) as I.
  assert (U: unique E aj) by (rewrite Forall_forall in UN; auto).
  pose proof (open_flat_map _ _ _ OD _ I) as O.
  destruct (proj1 (origin sp ge L B H m K d f e le E W F) _ _ EX O _ _ eq_refl) as (R & A & _).
  assert (Q: exists h, handle_of E aj = Some h /\ res L h r).
  { destruct C as [-> | [P1 P2]].
    - eapply roots_handle; eauto.
    - destruct (A P1) as (id & t & Y1 & Y2).
      destruct (f_vars _ _ _ _ _ _ _ _ _ _ _ F _ _ _ Y2) as (_ & _ & Y3).
      destruct (Y3 _ _ P2 X) as (h & Z1 & Z2). exists h; split; auto.
      apply (U (PVar id)); [ | exact Z1]. apply addrs_roots; auto. }
  destruct Q as (h & HO & RS). exists h. split; auto.
  rewrite nth_error_map, N1. simpl. congruence.
Qed.

Lemma source_handle: forall b r, in_source (private H) sg vargs m b -> B b = Some r ->
  exists j h, comes_from sg j = true
    /\ nth_error (map (handle_of E) al) j = Some (Some h) /\ res L h r.
Proof.
  intros b r (j & b1 & o & SR & N & C) X.
  destruct (arg_handle _ _ _ _ _ N C X) as (h & Y & Z). eauto.
Qed.

Lemma dropped_handle: forall b r, droppable (private H) sg vargs m b -> B b = Some r ->
  exists j h, nth_error (sig_params sg) j = Some PDrop
    /\ nth_error (map (handle_of E) al) j = Some (Some h) /\ res L h r.
Proof.
  intros b r (j & b1 & o & MD & N & C) X.
  destruct (arg_handle _ _ _ _ _ N C X) as (h & Y & Z). eauto.
Qed.

Hypothesis OS: forall n j aj, sig_out sg = Some n -> source (sig_result sg) = Some j ->
  nth_error al j = Some aj -> open (hidden_of sp f) (addrs false aj).
Hypothesis OUT: forall n, sig_out sg = Some n -> no_variable al n = true \/
  exists id, out_var e al n = Some id /\ hidden_of sp f id = true /\ out_fits a al n = true.

Lemma constant_value: forall x v, constant x = true -> eval_expr ge e le m x v ->
  forall b o, v <> Vptr b o.
Proof.
  induction x; simpl; intros v C X b0 o0 ->; try discriminate;
  inv X; try match goal with Y: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Y end.
  match goal with Y: sem_cast _ _ _ _ = _ |- _ => apply cast_ptr in Y; subst end.
  eapply IHx; eauto.
Qed.

Lemma out_target: forall n, sig_out sg = Some n ->
  (no_variable al n = true /\ out_var e al n = None /\ forall b o, nth_error vargs n <> Some (Vptr b o)) \/
  exists id b ty att,
  out_var e al n = Some id /\ e!id = Some (b, ty) /\ hidden_of sp f id = true
  /\ nth_error vargs n = Some (Vptr b Ptrofs.zero) /\ nth_error tys n = Some (Tpointer ty att).
Proof.
  intros n SO. destruct (OUT _ SO) as [NV | (id & OV & HI & OF)].
  { left. split; auto. unfold no_variable, out_var in *.
    destruct (nth_error al n) as [an | ] eqn:N; [ | discriminate]. split.
    - destruct an; auto; discriminate.
    - intros b o Q. destruct (eval_arg _ _ _ _ _ _ EV _ _ Q) as (aj & ty & v1 & N1 & _ & EX & CV).
      assert (aj = an) by congruence. subst aj. apply cast_ptr in CV. subst v1.
      eapply constant_value; eauto. }
  right.
  unfold out_fits in OF. destruct (typeof a) eqn:TA; try discriminate.
  simpl in FT. inv FT.
  destruct (nth_error al n) as [an | ] eqn:N; [ | discriminate].
  assert (Q: exists iv ty tp, an = Eaddrof (Evar iv ty) tp)
    by (destruct an; try discriminate; destruct an; try discriminate; eauto).
  destruct Q as (iv & ty & tp & ->).
  assert (NT: exists att, nth_error tys n = Some (Tpointer ty att)).
  { destruct (nth_error tys n) as [ty' | ]; [ | discriminate].
    destruct ty'; try discriminate. apply proj_sumbool_true in OF. subst. eauto. }
  destruct NT as (att & NT).
  unfold out_var in OV. rewrite N in OV. destruct (e!iv) eqn:EI; [ | discriminate]. inv OV.
  destruct (eval_arg' _ _ _ _ _ _ EV _ _ N) as (v & t' & v1 & N1 & N2 & EX & CV).
  assert (t' = Tpointer ty att) by congruence. subst t'.
  inv EX; [ | match goal with X: eval_lvalue _ _ _ _ (Eaddrof _ _) _ _ _ |- _ => inv X end].
  match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end; [ | congruence].
  unfold typeof at 1 in CV. apply cast_pointer in CV. subst v. exists id, loc, ty, att.
  split; [unfold out_var; rewrite N, EI; auto | auto].
Qed.

Lemma primitive_called: well_called ge (tracked B) (private H) fd sg vargs m.
Proof.
  constructor.
- eapply w_memory; eauto.
- intros b T. destruct (w_tracked _ _ _ _ _ W _ T). split; auto. intros (d' & id & X). congruence.
- intros b (d' & id & X). eapply w_homes; eauto. congruence.
- intros id b X. split. eapply w_globals; eauto. eapply globals_public; eauto.
- intros i b o N. destruct (eval_arg _ _ _ _ _ _ EV _ _ N) as (aj & ty & v1 & _ & _ & EX & CV).
  apply cast_ptr in CV. eapply (proj1 (eval_valid sp ge L B H m K d f e le E W F)); eauto.
- intros n SO. destruct (out_target _ SO) as [(_ & _ & Q) | (id & b & ty & att & _ & EB & HI & N & NT)];
  [left; exact Q | right].
  destruct (f_vars _ _ _ _ _ _ _ _ _ _ _ F _ _ _ EB) as (Y1 & Y2 & _). rewrite HI in Y1.
  exists b, tys, tres, cc, ty, att. split; auto. split; auto. exists d, id; auto.
- intros n j b o SO SR N. destruct (eval_arg _ _ _ _ _ _ EV _ _ N) as (aj & ty & v1 & N1 & _ & EX & CV).
  apply cast_ptr in CV. pose proof (nth_error_In _ _ N1) as I.
  destruct (proj1 (origin sp ge L B H m K d f e le E W F) _ _ EX
              (open_flat_map _ _ _ OD _ I) _ _ CV) as (_ & A & _).
  eapply open_not_hidden with (2 := OS _ _ _ SO SR N1); eauto. eapply vars_private; eauto.
- intros i b o targs0 tres0 cc0 N TY. destruct (eval_arg _ _ _ _ _ _ EV _ _ N) as (aj & ty & v1 & _ & N2 & _ & CV).
  exists ty. split; [congruence | eapply cast_points; eauto].
Qed.

(** What may come back in an updated variable is not followed any more. *)

Hypothesis FG: renews sg = true -> forall b, droppable (private H) sg vargs m b -> B b = None.

Lemma primitive_pending: forall L1 L2 hl' res0,
  inv L -> fits_result sg = true ->
  pass (sig_params sg) (map (handle_of E) al) L = Ok (hl', L1) ->
  produce (sig_result sg) hl' L1 = Ok (res0, L2) ->
  pending L2 B H m e E sg vargs res0 (snd (deliver sg E e al res0)) (fst (deliver sg E e al res0)).
Proof.
  intros * I FR PS PR. constructor.
- intros b r IS X. destruct (source_handle _ _ IS X) as (j & h & CF & N & RS).
  destruct (comes_from_cases _ _ CF) as [SR | (_ & RN & _)];
    [ | exfalso; apply renewed in IS; auto; rewrite (FG RN _ IS) in X; discriminate].
  assert (MD: nth_error (sig_params sg) j = Some PMove \/ nth_error (sig_params sg) j = Some PBorrow).
  { unfold fits_result in FR. destruct (sig_result sg); inv SR;
    destruct (nth_error (sig_params sg) j) as [[] | ]; try discriminate; auto. }
  destruct (pass_res _ _ _ _ _ _ _ _ PS MD N RS) as (h' & N' & RS').
  eapply produce_res; eauto.
- intros h -> AC. eapply produce_acquired; eauto.
- assert (Q: sig_out sg = None \/ exists n, sig_out sg = Some n)
    by (destruct (sig_out sg); eauto).
  unfold deliver. destruct Q as [SO | (n & SO)]; rewrite SO; [left; auto | right].
  destruct (out_target _ SO) as [(_ & OV & NT) | (id & b & ty & att & OV & EB & _ & N & _)].
  { right. rewrite OV. split; auto. split; auto. split; [congruence | ].
    intros b (n' & o & SO' & N). assert (n' = n) by congruence. subst n'. eapply NT; eauto. }
  left. exists n, id, b, ty. rewrite OV. auto.
Qed.

End CALL.

(** ** The invariant over executions *)

Fixpoint csize (k: cont) : nat :=
  match k with
  | Kstop => O
  | Kseq _ k | Kloop1 _ _ k | Kloop2 _ _ k | Kswitch k | Kcall _ _ _ _ k => S (csize k)
  end.

Lemma csize_call_cont: forall k, (csize (call_cont k) <= csize k)%nat.
Proof. induction k; simpl; lia. Qed.

(** Within a primitive called with continuation [k]. *)

Inductive inside (k: cont) (r: option handle) (fl: list frame) :
    cont -> option handle -> list frame -> Prop :=
  | inside_first: inside k r fl k r fl
  | inside_call: forall optid f e le k1 r1 fl1,
      inside k r fl (call_cont k1) r1 fl1 ->
      inside k r fl (Kcall optid f e le k1) None (Primitive r1 :: fl1).

Lemma inside_size: forall k r fl k1 r1 fl1, inside k r fl k1 r1 fl1 ->
  (csize k <= csize k1)%nat.
Proof. induction 1; auto. simpl. pose proof (csize_call_cont k1). lia. Qed.

(** The permissions [Keep], of blocks of known resources, are there while these are live. *)

Section KEEP.

Variable Keep: block -> resource -> Z -> perm_kind -> permission -> Prop.

Record held (B: block -> option resource) (L: ledger) (m: mem) : Prop := {
  hd_known: forall b r, B b = Some r -> (live (own L))!r <> None;
  hd_keep: forall b r x k q, Keep b r x k q ->
    Mem.valid_block m b /\ (live (own L))!r <> None
    /\ (is_live (own L) r = true -> B b = Some r /\ Mem.perm m b x k q)
}.

Lemma held_moves: forall B L m L' m', held B L m -> fades L L' ->
  (forall b, Mem.valid_block m b -> Mem.valid_block m' b) ->
  (forall b x k q, tracked B b -> Mem.perm m b x k q -> Mem.perm m' b x k q) ->
  held B L' m'.
Proof.
  intros * [K1 K2] FD VA PE. constructor.
- intros b r X. apply FD. eauto.
- intros b r x k q X. destruct (K2 _ _ _ _ _ X) as (V & Y & Z). destruct (FD r Y) as (Y' & Q).
  split; auto. split; auto. intros LV. destruct (Z (Q LV)) as (Z1 & Z2). split; auto.
  apply PE; auto. unfold tracked; congruence.
Qed.

(** Following fewer blocks. *)

Definition less (B' B: block -> option resource) : Prop := forall b r, B' b = Some r -> B b = Some r.

Lemma less_tracked: forall B' B b, less B' B -> tracked B' b -> tracked B b.
Proof.
  unfold tracked; intros * LE T. destruct (B' b) as [r | ] eqn:X; [ | congruence].
  rewrite (LE _ _ X). discriminate.
Qed.

Lemma world_less: forall B' B H m k, less B' B -> world B H m k -> world B' H m k.
Proof.
  intros * LE W. constructor.
- intros b' b P. destruct (w_memory _ _ _ _ _ W _ _ P) as (X & Y & Z).
  split; auto. split; auto. intros T. apply Z. eapply less_tracked; eauto.
- intros b T. apply (w_tracked _ _ _ _ _ W). eapply less_tracked; eauto.
- apply W.
- intros id b X. destruct (w_globals _ _ _ _ _ W _ _ X) as (Y1 & Y2 & Y3). split; auto.
  destruct (B' b) as [r | ] eqn:Q; auto. apply LE in Q. congruence.
Qed.

Lemma value_less: forall L B' B H m v oh, less B' B -> value_ok L B H m v oh -> value_ok L B' H m v oh.
Proof. intros * LE V b o E. destruct (V b o E) as (X & Y & Z). auto. Qed.

Lemma frame_less: forall L B' B H m d f e le E, less B' B ->
  frame_ok L B H m d f e le E -> frame_ok L B' H m d f e le E.
Proof.
  intros * LE F. constructor.
- intros id v X. eapply value_less; eauto. eapply f_temps; eauto.
- intros id b ty X. destruct (f_vars _ _ _ _ _ _ _ _ _ _ _ F _ _ _ X) as (Y1 & Y2 & Y3). eauto 6.
Qed.

Lemma frames_less: forall L B' B H m k fl, less B' B -> frames L B H m k fl -> frames L B' H m k fl.
Proof. intros * LE F. induction F; constructor; auto. eapply frame_less; eauto. Qed.

Lemma held_less: forall B' B L m, less B' B ->
  (forall b r, B b = Some r -> B' b = Some r \/ is_live (own L) r = false) -> held B L m -> held B' L m.
Proof.
  intros * LE GO [K1 K2]. constructor.
- intros b r X. eapply K1; eauto.
- intros b r x k q X. destruct (K2 _ _ _ _ _ X) as (V & Y & Z). split; auto. split; auto.
  intros LV. destruct (Z LV) as (Z1 & Z2). split; auto. destruct (GO _ _ Z1); auto. congruence.
Qed.

Inductive safe (B: block -> option resource) : mstate -> Prop :=
  | safe_body: forall H f s k e le m E fl al rs L,
      inv L -> world B H m (Kcall None f e le k) ->
      frame_ok L B H m (length fl) f e le E -> frames L B H m (call_cont k) fl ->
      held B L m ->
      safe B (State f s k e le m, mk_ghost (Followed E) fl al rs, L)
  | safe_call: forall H f vargs k m fl al rs L,
      inv L -> world B H m k -> is_call_cont k ->
      Forall2 (value_ok L B H m) vargs al -> frames L B H m k fl ->
      held B L m ->
      safe B (Callstate (Internal f) vargs k m, mk_ghost (Followed penv_empty) fl al rs, L)
  | safe_return: forall H v k m E fl al rs L,
      inv L -> world B H m k -> value_ok L B H m v rs -> frames L B H m k fl ->
      held B L m ->
      safe B (Returnstate v k m, mk_ghost (Followed E) fl al rs, L)
  | safe_primitive: forall H m optid f e le k E fl fd sg vargs res0 r E1 s r' fl' al rs L,
      inv L -> world B H m (Kcall optid f e le k) ->
      frame_ok L B H m (length fl) f e le E -> frames L B H m (call_cont k) fl ->
      pending L B H m e E sg vargs res0 r E1 ->
      well_called ge (tracked B) (private H) fd sg vargs m ->
      honest_function ge fd sg ->
      run_to ge (Kcall optid f e le k) (Callstate fd vargs (Kcall optid f e le k) m) s ->
      inside (Kcall optid f e le k) r (Followed E1 :: fl) (call_cont (cont_of s)) r' fl' ->
      held B L m ->
      (forall b r0, B b = Some r0 -> is_live (own L) r0 = true ->
         ~ droppable (private H) sg vargs m b) ->
      safe B (s, mk_ghost (Primitive r') fl' al rs, L).

End KEEP.

(** A function that updates a variable may move the memory that the variable owns, or keep it for
  the new resource, and so for the other arguments that it drops. From then on, that memory is not
  followed. *)

Definition names (L: ledger) (r: resource) (x: pmode * option handle) : bool :=
  match x with
  | (PDrop, Some h) => match (handles (own L))!h with
                       | Some s => if peq r (status_resource s) then true else false | None => false end
  | _ => false end.

Definition forget (sg: fsig) (E: penv) (al: list expr) (L: ledger)
    (B: block -> option resource) : block -> option resource :=
  if renews sg then
    fun b => match B b with
             | Some r => if existsb (names L r) (combine (sig_params sg) (map (handle_of E) al))
                         then None else Some r
             | None => None end
  else B.

Lemma forget_less: forall sg E al L B b r, forget sg E al L B b = Some r -> B b = Some r.
Proof.
  unfold forget; intros * X. destruct (renews sg); auto.
  destruct (B b); auto. destruct (existsb _ _); congruence.
Qed.

Lemma in_combine: forall A C (l: list A) (l': list C) j a c,
  nth_error l j = Some a -> nth_error l' j = Some c -> In (a, c) (combine l l').
Proof.
  induction l as [ | x l IH]; intros [ | y l'] [ | j] a c N1 N2; simpl in *; try discriminate; eauto.
  left; congruence.
Qed.

Lemma combine_in: forall A C (l: list A) (l': list C) a c, In (a, c) (combine l l') ->
  exists j, nth_error l j = Some a /\ nth_error l' j = Some c.
Proof.
  induction l as [ | x l IH]; intros [ | y l'] a c I; simpl in I; try contradiction.
  destruct I as [I | I]; [inv I; exists O; auto | ]. destruct (IH _ _ _ I) as (j & N1 & N2). exists (S j); auto.
Qed.

(** Only resources that the call drops are forgotten. *)

Lemma forget_cases: forall sg E al L B b r, B b = Some r ->
  forget sg E al L B b = Some r
  \/ exists j h, nth_error (sig_params sg) j = Some PDrop
       /\ nth_error (map (handle_of E) al) j = Some (Some h) /\ res L h r.
Proof.
  unfold forget; intros * X. destruct (renews sg); auto. rewrite X.
  destruct (existsb _ _) eqn:EX; auto. right. apply existsb_exists in EX.
  destruct EX as ([md oh] & I & N). apply combine_in in I. destruct I as (j & N1 & N2).
  unfold names in N. destruct md; try discriminate. destruct oh as [h | ]; try discriminate.
  destruct (_ ! h) as [s | ] eqn:HS; try discriminate. destruct (peq _ _); try discriminate. subst r.
  exists j, h. split; auto. split; auto. exists s; auto.
Qed.

Lemma forget_drops: forall sg E al L B j h b r, renews sg = true ->
  nth_error (sig_params sg) j = Some PDrop -> nth_error (map (handle_of E) al) j = Some (Some h) ->
  res L h r -> B b = Some r -> forget sg E al L B b = None.
Proof.
  unfold forget; intros * RN N1 N2 (s & HS & SR) X. rewrite RN, X.
  replace (existsb _ _) with true; auto. symmetry. apply existsb_exists.
  exists (PDrop, Some h). split; [eapply in_combine; eauto | ]. simpl. rewrite HS, SR, dec_eq_true. auto.
Qed.

Definition learn (sp: spec) (ms: mstate) (B: block -> option resource) : block -> option resource :=
  match ms with
  | (State _ (Scall _ a al) _ e _ _, g, L) =>
      match current g, callee sp e a with
      | Followed E, Some sg => forget sg E al L B
      | _, _ => B end
  | (Returnstate v _ _, g, L) =>
      match current g with Primitive r => learned L r v B | Followed _ => B end
  | _ => B
  end.

Lemma world_cont: forall B H m k k', world B H m k ->
  (forall b, running k b -> running k' b) -> world B H m k'.
Proof.
  intros * W R. constructor; try (apply W; fail).
  intros b X. destruct (w_homes _ _ _ _ _ W _ X) as (V & [Y | Y]); auto.
Qed.

Lemma unchanged_refl: forall B H m, unchanged B H m B H m.
Proof. constructor; auto. Qed.

Lemma frame_keeps: forall K L L' B H m d f e le E,
  world B H m K -> frame_ok L B H m d f e le E -> keeps L L' -> frame_ok L' B H m d f e le E.
Proof. intros. eapply frame_moves; eauto using unchanged_refl. Qed.

Lemma frames_keep: forall K L L' B H m k fl,
  world B H m K -> frames L B H m k fl -> keeps L L' -> frames L' B H m k fl.
Proof. intros. eapply frames_move; eauto using unchanged_refl. Qed.

Lemma steady_ghost_step: forall g s, steady (ghost_step sp g s).
Proof.
  intros. unfold ghost_step. destruct (current g); [ | apply steady_ret ].
  unfold followed_step, use_places.
  repeat first
    [ apply steady_ret | apply steady_use_all | apply steady_pass | apply steady_produce
    | apply steady_bind | progress intros
    | match goal with |- steady (match ?x with _ => _ end) => destruct x end ].
Qed.

Lemma fading_ghost_step: forall g s, fading (ghost_step sp g s).
Proof.
  intros. unfold ghost_step. destruct (current g); [ | apply fading_ret ].
  unfold followed_step, use_places.
  repeat first
    [ apply fading_ret | apply fading_use_all | apply fading_pass | apply fading_produce
    | apply fading_bind | progress intros
    | match goal with |- fading (match ?x with _ => _ end) => destruct x end ].
Qed.

Lemma res_known: forall L h r, inv L -> res L h r -> (live (own L))!r <> None.
Proof.
  intros L h r (R & _) (s & X & <-). apply run_wf in R.
  - eapply R; eauto.
  - split; simpl; intros; rewrite PTree.gempty in *; discriminate.
Qed.

(** Setting a temporary. *)

Lemma frame_set: forall L B H m d f e le E optid v oh,
  frame_ok L B H m d f e le E -> value_ok L B H m v oh ->
  frame_ok L B H m d f e (set_opttemp optid v le) (set_opt optid oh E).
Proof.
  intros * F V. constructor.
- intros id w X. rewrite set_opt_temps. rewrite set_opttemp_get in X.
  destruct optid as [i | ]; [destruct (peq id i); [inv X; auto | ] | ]; eapply f_temps; eauto.
- intros. rewrite set_opt_vars. eapply f_vars; eauto.
Qed.

Lemma undef_ok: forall L B H m oh, value_ok L B H m Vundef oh.
Proof. intros L B H m oh b o X; discriminate. Qed.

End STEPS.

(** The function that a primitive's name refers to. *)

Lemma primitive_found: forall sp p e le m a vf fd sg,
  honest sp p -> callee sp e a = Some sg -> names_function a = true ->
  eval_expr (globalenv p) e le m a vf -> Genv.find_funct (globalenv p) vf = Some fd ->
  honest_function (globalenv p) fd sg.
Proof.
  intros * HN CE NF EV FF. destruct a; try discriminate. unfold names_function in NF. simpl in NF, CE.
  destruct t; try discriminate. destruct (e!i) eqn:EI; try discriminate.
  inv EV. match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end. congruence.
  match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end; try discriminate.
  simpl in FF. rewrite dec_eq_true in FF. eapply HN; eauto.
Qed.

Section EXECUTIONS.

Variables (n: nat) (sp cl: spec) (p: program).
Variable Keep: block -> resource -> Z -> perm_kind -> permission -> Prop.
Hypothesis HN: honest sp p.

Notation ge := (globalenv p).
Notation safe := (safe sp ge Keep).
Notation held := (held Keep).
Notation world := (Frames.world ge).
Notation frame_ok := (Frames.frame_ok sp ge).
Notation frames := (Frames.frames sp ge).

Lemma safe_step: forall B ms t ms',
  safe B ms -> good n sp cl p ms -> good n sp cl p ms' -> mstep sp ge ms t ms' ->
  safe (learn sp ms B) ms'.
Proof.
  intros * SF G G' S. inv S.
  match goal with X: step2 _ _ _ _ |- _ => rename X into ST end.
  match goal with X: ghost_step _ _ _ _ = _ |- _ => rename X into GS end.
  pose proof (steady_ghost_step sp g s _ _ _ GS) as KP.
  pose proof (fading_ghost_step sp g s _ _ _ GS) as FD.
  assert (IL: inv L -> inv L').
  { intros I. pose proof (safe_ghost_step sp g s L I) as X. rewrite GS in X. exact X. }
  inv SF.
- (* in a function's body *)
  match goal with X: inv L |- _ => pose proof (IL X) as IL'; rename X into IL0 end.
  match goal with X: Frames.world _ _ _ _ _ |- _ => rename X into W end.
  match goal with X: Frames.frame_ok _ _ _ _ _ _ _ _ _ _ _ |- _ => rename X into F end.
  match goal with X: Frames.frames _ _ _ _ _ _ _ _ |- _ => rename X into FS end.
  match goal with X: Escape.held _ _ _ _ |- _ => rename X into HD end.
  assert (HD': held B L' m) by (eapply held_moves; eauto).
  pose proof (good_tight _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ G) as TI.
  assert (F': Frames.frame_ok sp ge L' B H m (length fl) f e le E) by (eapply frame_keeps with (L := L); eauto).
  assert (FS': Frames.frames sp ge L' B H m (call_cont k) fl) by (eapply frames_keep with (L := L); eauto).
  assert (RET: forall v oh al1 m', Mem.free_list m (blocks_of_env ge e) = Some m' ->
            value_ok L' B H m v oh ->
            safe B (Returnstate v (call_cont k) m', mk_ghost (Followed E) fl al1 oh, L')).
  { intros v oh al1 m1 FL V. destruct (leave_world sp ge _ _ _ _ _ _ _ _ _ _ _ _ W F' FL) as (W' & U & PT).
    eapply safe_return with (H := H); eauto.
    - eapply value_moves; eauto using keeps_refl.
    - eapply frames_move; eauto using keeps_refl.
    - eapply held_moves; eauto using fades_refl. apply U.
      intros b x k0 q T P. eapply leave_keeps; eauto. intros id ty EB.
      apply (w_tracked _ _ _ _ _ W) in T. apply (f_vars _ _ _ _ _ _ _ _ _ _ _ F) in EB.
      destruct T, EB. congruence. }
  assert (MOVE: forall s' k', call_cont k' = call_cont k ->
            safe B (State f s' k' e le m, mk_ghost (Followed E) fl al rs, L')).
  { intros s2 k' CC. eapply safe_body with (H := H); eauto; [ | rewrite CC; auto].
    eapply world_cont; eauto. intros; eapply running_cont; eauto. }
  unfold ghost_step in GS; simpl current in GS; cbv iota beta in GS.
  inv ST; try (match goal with X: _ \/ _ |- _ => destruct X; subst end);
  simpl learn;
  try (lazymatch goal with
       | |- context [Callstate] => idtac
       | _ => simpl in GS; unfold bind, ret in GS;
              try (match type of GS with match ?x with _ => _ end = _ =>
                     destruct x as [[? ?] | ]; try discriminate GS end);
              inv GS; try (apply MOVE; auto; fail)
       end).
  + (* assign *)
    eapply safe_body with (H := H); eauto.
    * eapply assign_world with (L := L'); eauto.
    * eapply assign_frame with (K := Kcall None f e le k); eauto.
    * eapply assign_frames with (L := L') (E := E) (K := Kcall None f e le k); eauto.
    * match goal with X: assign_loc _ _ _ _ _ _ _ _ |- _ => apply assign_perm in X; destruct X as [PE NX] end.
      eapply held_moves; eauto using fades_refl.
      { unfold Mem.valid_block. rewrite NX. auto. }
      { intros. apply PE; auto. }
  + (* set *)
    destruct TI as (O & _ & U). simpl in O. apply open_app in O. destruct O as [O1 O2].
    eapply safe_body with (H := H); eauto.
    * eapply world_cont; eauto. intros; eapply running_cont; eauto.
    * apply (frame_set _ _ _ _ _ _ _ _ _ _ _ (Some id)); auto. eapply eval_value; eauto.
  + (* call *)
    destruct TI as (O & _ & UN & TC). simpl in O. apply open_app in O. destruct O as [_ O].
    apply open_app in O. destruct O as [OD OA].
    simpl in GS. unfold bind at 1 in GS.
    destruct (use_places E _ L) as [[u L1] | ] eqn:UP; [ | discriminate GS].
    pose proof (steady_use_all _ _ _ _ UP) as K1.
    assert (I1: inv L1) by (pose proof (safe_use_all (map (lookup E)
      (uses false a ++ flat_map (uses false) al0)) L IL0) as X; unfold use_places in UP;
      rewrite UP in X; exact X).
    assert (F1: Frames.frame_ok sp ge L1 B H m (length fl) f e le E) by (eapply frame_keeps with (L := L); eauto).
    destruct (callee sp e a) as [sg | ] eqn:CE.
    * destruct TC as (NF & FR & OUT). unfold bind at 1 in GS.
      destruct (pass _ _ L1) as [[hl' L2] | ] eqn:PS; [ | discriminate GS].
      unfold bind in GS. destruct (produce _ hl' L2) as [[res0 L3] | ] eqn:PR; [ | discriminate GS].
      set (B0 := B) in *. set (B1 := forget sg E al0 L B0).
      assert (LE: less B1 B0) by (intros b r; apply forget_less).
      match goal with X1: eval_exprlist _ _ _ _ _ _ _, X2: classify_fun _ = _,
        X3: type_of_fundef _ = _ |- _ => rename X1 into EL, X2 into CF, X3 into TF end.
      assert (OS: forall n0 j aj, sig_out sg = Some n0 -> source (sig_result sg) = Some j ->
                nth_error al0 j = Some aj -> open (hidden_of sp f) (addrs false aj)).
      { intros n0 j aj SO SR N. rewrite SO, SR in OA. rewrite N in OA. exact OA. }
      assert (SP: forall b r0, B0 b = Some r0 -> is_live (own L3) r0 = true ->
                ~ droppable (private H) sg vargs m b).
      { intros b r0 X LV DR.
        edestruct dropped_handle as (j & h & MD & N & RS);
          [exact W | exact F1 | exact EL | exact OD | exact UN | exact DR | exact X | ].
        assert (KN: (live (own L1))!r0 <> None) by (eapply res_known; eauto).
        pose proof (pass_drops _ _ _ _ _ _ _ _ PS MD N RS KN) as NL.
        destruct (fading_pass _ _ _ _ _ PS _ KN) as (KN2 & _).
        destruct (fading_produce _ _ _ _ _ PR _ KN2) as (_ & Z). rewrite Z in NL; auto. discriminate. }
      assert (L3 = L') by (destruct (deliver sg E e al0 res0); inv GS; auto). subst L3.
      assert (GONE: forall b r, B0 b = Some r -> B1 b = Some r \/ is_live (own L') r = false).
      { intros b r X. destruct (forget_cases sg E al0 L _ _ _ X) as [Y | (j & h & MD & N & RS)]; auto.
        right. apply K1 in RS.
        assert (KN: (live (own L1))!r <> None) by (eapply res_known; eauto).
        pose proof (pass_drops _ _ _ _ _ _ _ _ PS MD N RS KN) as NL.
        destruct (fading_pass _ _ _ _ _ PS _ KN) as (KN2 & _).
        destruct (fading_produce _ _ _ _ _ PR _ KN2) as (_ & Z). destruct (is_live (own L') r); auto.
        rewrite Z in NL; auto. }
      assert (HB: held B1 L' m) by (eapply held_less; eauto).
      assert (FG: renews sg = true -> forall b, droppable (private H) sg vargs m b -> B1 b = None).
      { intros RN b DR. destruct (B1 b) as [r | ] eqn:X; auto. pose proof (LE _ _ X) as X0.
        edestruct dropped_handle as (j & h & MD & N & RS);
          [exact W | exact F | exact EL | exact OD | exact UN | exact DR | exact X0 | ].
        unfold B1 in X. rewrite (forget_drops _ _ _ _ _ _ _ _ _ RN MD N RS X0) in X. discriminate. }
      pose proof (world_less _ _ _ _ _ _ LE W) as W1. pose proof (frame_less _ _ _ _ _ _ _ _ _ _ _ _ LE F1) as F2.
      pose proof (frame_less _ _ _ _ _ _ _ _ _ _ _ _ LE F') as F3. pose proof (frames_less _ _ _ _ _ _ _ _ _ LE FS') as FS1.
      clear HD HD' FS FS' MOVE RET. clearbody B1.
      assert (PD: pending L' B1 H m e E sg vargs res0 (snd (deliver sg E e al0 res0))
                          (fst (deliver sg E e al0 res0))) by (eapply primitive_pending with (L := L1) (L1 := L2); eauto).
      destruct (deliver sg E e al0 res0) as [E1 r]. inv GS. unfold enter; simpl. simpl in PD.
      eapply safe_primitive with (H := H) (optid := optid) (fd := fd) (vargs := vargs) (m := m) (sg := sg); eauto.
      { eapply world_cont; eauto. intros; eapply running_cont; eauto. }
      { eapply primitive_called with (L := L1); eauto. }
      { eapply primitive_found; eauto. }
      { apply run_to_refl. }
      { simpl. apply inside_first. }
    * inv GS. unfold enter in *; simpl in *. inv G'.
      eapply safe_call with (H := H); eauto.
      { eapply world_cont; eauto. intros; eapply running_cont; eauto. }
      { eapply followed_args; eauto. }
      { constructor; auto. }
  + (* builtin *)
    exfalso. inv G. match goal with X: exec _ _ _ _ _ _ _ _ _ = Pass |- _ =>
      simpl in X; apply guard_pass in X; destruct X; discriminate end.
  + (* return *) apply RET; auto. apply undef_ok.
  + (* return a value *)
    destruct TI as (O & _ & U). simpl in O. apply open_app in O. destruct O as [O1 O2].
    apply RET; auto. eapply cast_value; eauto. eapply eval_value; eauto.
  + (* end of the function *)
    match goal with X: is_call_cont _ |- _ => rewrite <- (call_cont_id _ X) end.
    apply RET; auto. apply undef_ok.
  + (* goto *)
    match goal with X: find_label _ _ _ = _ |- _ => apply find_label_call_cont in X;
      apply MOVE; rewrite X; apply call_cont_idem end.
- (* entering a function *)
  match goal with X: Escape.held _ _ _ _ |- _ => rename X into HD end.
  match goal with X: inv L |- _ => pose proof (IL X) as IL'; clear X end.
  match goal with X: Frames.world _ _ _ _ _ |- _ => rename X into W end.
  match goal with X: Frames.frames _ _ _ _ _ _ _ _ |- _ => rename X into FS end.
  match goal with X: Forall2 _ _ _ |- _ => rename X into VA end.
  match goal with X: is_call_cont _ |- _ => rename X into IC end.
  inv ST. inv GS. simpl learn.
  match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end.
  assert (EN: entered ge B H m (length fl) (hidden_of sp f) H empty_env m).
  { constructor; auto using unchanged_refl.
    - apply W. - apply W.
    - intros id b ty X. unfold empty_env in X. rewrite PTree.gempty in X. discriminate.
    - intros b X. destruct (w_homes _ _ _ _ _ W _ X); auto. }
  match goal with X: alloc_variables _ _ _ _ _ _, Y: list_norepet (var_names (fn_vars _)) |- _ =>
    destruct (alloc_entered ge B H m (length fl) (hidden_of sp f) _ _ _ _ _ X Y) with (H := H)
      as (H' & EN'); auto end.
  pose proof (en_old _ _ _ _ _ _ _ _ _ EN') as U.
  unfold stay; simpl. eapply safe_body with (H := H'); eauto.
  + constructor.
    * apply EN'.
    * apply EN'.
    * intros b X. destruct (en_homes _ _ _ _ _ _ _ _ _ EN' _ X) as (V & [Y | (id & ty & Y)]);
        split; auto; [ | left; eapply running_here; eauto].
      destruct (u_valid _ _ _ _ _ _ U _ Y) as (_ & _ & Z). rewrite Z in X.
      destruct (w_homes _ _ _ _ _ W _ X) as (_ & [Q | Q]).
      { left. apply running_below. rewrite call_cont_id; auto. }
      { right. intros x P. apply (Q x). eapply u_perm; eauto. }
    * intros id b X. destruct (w_globals _ _ _ _ _ W _ _ X) as (Y1 & Y2 & Y3).
      destruct (u_valid _ _ _ _ _ _ U _ Y3) as (Z1 & _ & Z2). split; auto. split; auto. congruence.
  + constructor.
    * simpl. eapply params_ok; eauto.
      { clear - VA U. induction VA; constructor; auto. eapply value_moves; eauto using keeps_refl. }
      { intros id v X. apply undef_temps in X. subst. apply undef_ok. }
    * intros id b ty X. destruct (en_vars _ _ _ _ _ _ _ _ _ EN' _ _ _ X) as (Y1 & Y2 & Y3).
      split; auto. split; auto. intros b' r P. exfalso; eapply Y3; eauto.
  + rewrite call_cont_id by auto. eapply frames_move; eauto using keeps_refl.
    intros. eapply en_contents; eauto.
  + eapply held_moves; eauto using fades_refl. apply U. intros; eapply alloc_keeps; eauto.
- (* returning from a function *)
  match goal with X: inv L |- _ => pose proof (IL X) as IL'; clear X end.
  match goal with X: Frames.world _ _ _ _ _ |- _ => rename X into W end.
  match goal with X: Frames.frames _ _ _ _ _ _ _ _ |- _ => rename X into FS end.
  inv ST. inv GS. simpl learn. inv FS. unfold leave; simpl.
  eapply safe_body with (H := H); eauto.
  + eapply world_cont; eauto. intros; eapply running_cont; eauto.
  + apply frame_set; auto.
- (* inside a primitive *)
  match goal with X: inv L |- _ => pose proof (IL X) as IL'; rename X into IL0 end.
  match goal with X: inside _ _ _ _ _ _ |- _ => rename X into IN end.
  match goal with X: run_to _ _ _ _ |- _ => rename X into RUN end.
  match goal with X: Escape.held _ _ _ _ |- _ => rename X into HD end.
  match goal with X: forall b r0, _ -> _ -> ~ droppable _ _ _ _ _ |- _ => rename X into SP end.
  assert (GO: ~ returned (Kcall optid f e le k) s -> learn sp (s, mk_ghost (Primitive r') fl' al rs, L) B = B ->
     L' = L -> forall r2 fl2 al2 rs2, g' = mk_ghost (Primitive r2) fl2 al2 rs2 ->
     inside (Kcall optid f e le k) r (Followed E1 :: fl) (call_cont (cont_of s')) r2 fl2 ->
     safe (learn sp (s, mk_ghost (Primitive r') fl' al rs, L) B) (s', g', L')).
  { intros NR -> -> * -> IN'. eapply safe_primitive; eauto. eapply run_to_step; eauto. }
  assert (LL: L' = L) by (unfold ghost_step in GS; simpl in GS; inv GS; auto).
  assert (GG: g' = primitive_step (mk_ghost (Primitive r') fl' al rs) s)
    by (unfold ghost_step in GS; simpl in GS; inv GS; auto).
  clear GS KP FD IL IL'.
  assert (NRS: forall f0 s0 k0 e0 le0 m0, ~ returned (Kcall optid f e le k) (State f0 s0 k0 e0 le0 m0))
    by (intros * (? & ? & X); discriminate).
  assert (NRC: forall f0 s0 k0 e0, ~ returned (Kcall optid f e le k) (Callstate f0 s0 k0 e0))
    by (intros * (? & ? & X); discriminate).
  pose proof ST as ST'. inv ST; try (match goal with X: _ \/ _ |- _ => destruct X; subst end);
  simpl in IN;
  try (eapply GO; [auto | auto | auto | reflexivity | simpl; exact IN]).
  + (* call *)
    eapply GO; [auto | auto | auto | reflexivity | ]. simpl. apply inside_call. exact IN.
  + eapply GO; [auto | auto | auto | reflexivity | ]. simpl. rewrite call_cont_idem. exact IN.
  + eapply GO; [auto | auto | auto | reflexivity | ]. simpl. rewrite call_cont_idem. exact IN.
  + eapply GO; [auto | auto | auto | reflexivity | ]. simpl.
    match goal with X: find_label _ _ _ = _ |- _ => apply find_label_call_cont in X;
      rewrite X, call_cont_idem end. exact IN.
  + (* a return *)
    inv IN.
    * (* from the primitive itself *)
      assert (RP: respects_pointers (tracked B) (private H) sg vargs m v m0)
        by (match goal with X: honest_function _ _ _ |- _ => eapply X; eauto; exact I end).
      assert (Y: let B' := learned L r' v B in
        world B' H m0 (Kcall None f0 e0 (set_opttemp optid0 v le0) k0)
        /\ frame_ok L B' H m0 (length fl) f0 e0 (set_opttemp optid0 v le0) (set_opt optid0 r' E1)
        /\ frames L B' H m0 (call_cont k0) fl
        /\ (forall b, Mem.valid_block m b -> B' b = B b)
        /\ (forall b r0, B' b = Some r0 -> B b = Some r0 \/ res L r0 r0))
        by (eapply primitive_returns; eauto).
      destruct Y as (Y1 & Y2 & Y3 & Y4 & Y5).
      eapply safe_body with (H := H); eauto. constructor.
      { intros b r0 X. destruct (Y5 _ _ X); [eapply hd_known; eauto | eapply res_known; eauto]. }
      { intros b r0 x k1 q X. destruct (hd_keep _ _ _ _ HD _ _ _ _ _ X) as (V & X1 & X2).
        split; [eapply rp_valid; eauto | ]. split; auto. intros LV. destruct (X2 LV) as (X3 & X4).
        split; [rewrite <- X3; apply Y4; auto | ]. eapply rp_frees; eauto. unfold tracked; congruence. }
    * match goal with X: inside _ _ _ _ _ _ |- _ => rename X into IN end.
      eapply GO; [ | simpl; unfold learned; destruct v; auto | auto | reflexivity | exact IN].
      intros (v1 & m1 & X). inv X. pose proof (inside_size _ _ _ _ _ _ IN) as Z.
      simpl in Z. pose proof (csize_call_cont k). lia.
Qed.

End EXECUTIONS.

(** ** The theorems *)

(** [observed sp p ms B]: some execution of [p] reaches [ms], and [B] maps the blocks that
  primitives returned as new resources, along that execution, to these resources. *)

Inductive observed (sp: spec) (p: program) : mstate -> (block -> option resource) -> Prop :=
  | observed_start: forall s,
      initial_state p s -> observed sp p (s, ghost_init, ledger_init) (fun _ => None)
  | observed_step: forall ms B t ms',
      observed sp p ms B -> mstep sp (globalenv p) ms t ms' ->
      observed sp p ms' (learn sp ms B).

Theorem reachable_observed: forall sp p t ms, reachable sp p t ms -> exists B, observed sp p ms B.
Proof.
  intros sp p t ms (s0 & I & S).
  assert (X: forall ms1 t ms2, star (mstep sp) (globalenv p) ms1 t ms2 ->
             forall B, observed sp p ms1 B -> exists B', observed sp p ms2 B').
  { induction 1; intros; eauto using observed_step. }
  eapply X; eauto. apply observed_start; auto.
Qed.

(** [accesses ge s b]: executing the statement of [s] reads or writes the block [b]. *)

Definition values_of (s: statement) : list expr :=
  match s with
  | Sset _ a | Sifthenelse a _ _ | Sswitch a _ | Sreturn (Some a) | Sassign _ a => a :: nil
  | Scall _ a al => a :: al
  | _ => nil
  end.

Inductive accesses (ge: genv) : state -> block -> Prop :=
  | reads: forall f s k e le m a a' b o bf,        (**r while evaluating an expression *)
      In a (values_of s) -> In a' (loaded false a) -> eval_lvalue ge e le m a' b o bf ->
      accesses ge (State f s k e le m) b
  | reads_for_target: forall f a1 a2 k e le m a' b o bf,
      In a' (loaded true a1) -> eval_lvalue ge e le m a' b o bf ->
      accesses ge (State f (Sassign a1 a2) k e le m) b
  | writes: forall f a1 a2 k e le m b o bf,
      eval_lvalue ge e le m a1 b o bf ->
      accesses ge (State f (Sassign a1 a2) k e le m) b
  | copies: forall f a1 a2 k e le m v b o,         (**r a structure *)
      copied (typeof a1) = true -> eval_expr ge e le m a2 v ->
      sem_cast v (typeof a2) (typeof a1) m = Some (Vptr b o) ->
      accesses ge (State f (Sassign a1 a2) k e le m) b.

(** [variable_of k fl b h]: the block [b] is a variable of a running function, and its
  handle is [h]. *)

Inductive variable_of : cont -> list frame -> block -> handle -> Prop :=
  | variable_here: forall optid f e le k E fl id b ty h,
      e!id = Some (b, ty) -> (pvars E)!id = Some h ->
      variable_of (Kcall optid f e le k) (Followed E :: fl) b h
  | variable_below: forall optid f e le k F fl b h,
      variable_of (call_cont k) fl b h ->
      variable_of (Kcall optid f e le k) (F :: fl) b h.

Lemma init_mem_valid: forall (p: program) m b' b,
  Genv.init_mem p = Some m -> ptr_in m b' b -> Mem.valid_block m b.
Proof.
  intros * I (o & ofs & q & n & PE & G).
  apply Genv.initmem_inject in I.
  assert (V: Mem.valid_block m b') by (eapply Mem.perm_valid_block; eauto).
  assert (FI: Mem.flat_inj (Mem.nextblock m) b' = Some (b', 0))
    by (unfold Mem.flat_inj; destruct (plt b' (Mem.nextblock m)); auto; contradiction).
  pose proof (Mem.mi_memval _ _ _ (Mem.mi_inj _ _ _ I) _ _ _ _ FI PE) as X.
  rewrite G in X. inv X. match goal with Y: Val.inject _ _ _ |- _ => inv Y end.
  match goal with Y: Mem.flat_inj _ b = _ |- _ =>
    unfold Mem.flat_inj in Y; destruct (plt b (Mem.nextblock m)); [auto | discriminate] end.
Qed.

(** [later sp p ms B ms' B']: execution goes on from [ms] to [ms']. *)

Inductive later (sp: spec) (p: program) (ms: mstate) (B: block -> option resource) :
    mstate -> (block -> option resource) -> Prop :=
  | later_refl: later sp p ms B ms B
  | later_step: forall ms1 B1 t ms2,
      later sp p ms B ms1 B1 -> mstep sp (globalenv p) ms1 t ms2 ->
      later sp p ms B ms2 (learn sp ms1 B1).

Definition nothing_kept: block -> resource -> Z -> perm_kind -> permission -> Prop :=
  fun _ _ _ _ _ => False.

Section ACCEPTED.

Variables (cl sp: spec) (p: program).
Hypothesis CK: check cl sp p = true.
Hypothesis HN: honest sp p.

Lemma observed_safe: forall ms B, observed sp p ms B ->
  good max_iterations sp cl p ms /\ safe sp (globalenv p) nothing_kept B ms.
Proof.
  unfold check in CK. apply andb_true_iff in CK. destruct CK as [CL CM].
  induction 1.
- inv H. assert (D: (prog_defmap p)!(prog_main p) = Some (Gfun f)).
  { apply Genv.find_def_symbol. exists b; split; auto.
    apply Genv.find_funct_ptr_iff; auto. }
  rewrite D in CM. destruct f as [f | ]; try discriminate.
  unfold check_function in CM. apply passes_pass in CM. split.
  + eapply good_call with (C := no_context) (R := fun _ _ => Pass) (lp := nil); eauto.
    exact I. constructor. apply rel_init.
  + eapply safe_call with (H := fun _ => None).
    * apply inv_init.
    * constructor.
      { intros b' b0 P. split. eapply init_mem_valid; eauto.
        split. intros (d & id & X); discriminate. intros X. exfalso; apply X; auto. }
      { intros b0 X. exfalso; apply X; auto. }
      { intros b0 X. exfalso; apply X; auto. }
      { intros id b0 X. split; auto. split; auto. eapply Genv.find_symbol_not_fresh; eauto. }
    * exact I.
    * constructor.
    * constructor.
    * constructor; [intros; discriminate | intros * []].
- destruct IHobserved as [G SF].
  assert (G': good max_iterations sp cl p ms') by (eapply good_step; eauto).
  split; auto. eapply safe_step; eauto.
Qed.

(** What a followed function sees when it is about to execute a statement. *)

Lemma observed_body: forall f s k e le m E fl al rs L B,
  observed sp p (State f s k e le m, mk_ghost (Followed E) fl al rs, L) B ->
  exists H, Frames.world (globalenv p) B H m (Kcall None f e le k)
    /\ Frames.frames sp (globalenv p) L B H m (Kcall None f e le k) (Followed E :: fl)
    /\ tight sp (hidden_of sp f) e E s.
Proof.
  intros * O. destruct (observed_safe _ _ O) as [G SF]. inv SF.
  exists H. split; auto. split. constructor; auto. eapply good_tight; eauto.
Qed.

(** Nothing escapes: every pointer to a tracked resource, in memory or in a temporary of
  the running function, is in a variable whose handle is one of that resource. *)

Theorem nothing_escapes: forall f s k e le m E fl al rs L B b r,
  observed sp p (State f s k e le m, mk_ghost (Followed E) fl al rs, L) B ->
  B b = Some r ->
  (forall b', ptr_in m b' b ->
     exists h, variable_of (Kcall None f e le k) (Followed E :: fl) b' h /\ res L h r)
  /\ (forall id o, le!id = Some (Vptr b o) -> exists h, (ptemps E)!id = Some h /\ res L h r).
Proof.
  intros * O X. destruct (observed_body _ _ _ _ _ _ _ _ _ _ _ _ O) as (H & W & F & _). split.
- intros b' P.
  assert (PV: private H b').
  { destruct (w_memory _ _ _ _ _ W _ _ P) as (_ & _ & Y). apply Y. unfold tracked; congruence. }
  destruct PV as (d & id & PV).
  destruct (w_homes _ _ _ _ _ W b') as (_ & R). congruence.
  destruct R as [R | R].
  + clear O W PV. induction F; inv R.
    * match goal with Y: Frames.frame_ok _ _ _ _ _ _ _ _ _ _ _ |- _ => rename Y into FO end.
      match goal with Y: _!_ = Some (b', _) |- _ => pose proof Y as EB;
        apply (f_vars _ _ _ _ _ _ _ _ _ _ _ FO) in Y; destruct Y as (_ & _ & Y);
        destruct (Y _ _ P X) as (h & Z1 & Z2) end.
      exists h; split; auto. eapply variable_here; eauto.
    * destruct IHF as (h & Z1 & Z2); auto. exists h; split; auto. apply variable_below; auto.
  + exfalso. destruct P as (x & ofs & q & n & PE & _). apply (R x).
    eapply Mem.perm_max, Mem.perm_implies; eauto. constructor.
- intros id o Y. inv F. match goal with Z: Frames.frame_ok _ _ _ _ _ _ _ _ _ _ _ |- _ =>
    destruct (f_temps _ _ _ _ _ _ _ _ _ _ _ Z _ _ Y _ _ eq_refl) as (_ & _ & Q) end. auto.
Qed.

(** Nothing is released behind the monitor's back: while a resource is live in the ledger,
  its block keeps every permission that it had when the program's own code first saw it, or
  at any time since. So a primitive cannot release a resource unless its signature says so. *)

Theorem live_not_released: forall f s k e le m E fl al rs L B f' s' k' e' le' m' E' fl' al' rs' L' B' b r,
  let ms := (State f s k e le m, mk_ghost (Followed E) fl al rs, L) in
  let ms' := (State f' s' k' e' le' m', mk_ghost (Followed E') fl' al' rs', L') in
  observed sp p ms B -> later sp p ms B ms' B' ->
  B b = Some r -> is_live (own L') r = true ->
  forall x kd q, Mem.perm m b x kd q -> Mem.perm m' b x kd q.
Proof.
  intros * O LT X LV x kd q PE.
  set (Keep := fun b0 r0 x0 k0 q0 => B b0 = Some r0 /\ Mem.perm m b0 x0 k0 q0).
  assert (Y: good max_iterations sp cl p ms' /\ safe sp (globalenv p) Keep B' ms').
  { clear LV. induction LT.
    - destruct (observed_safe _ _ O) as [G SF]. split; auto. unfold ms in *. inv SF.
      match goal with Z: held _ _ _ _ |- _ => destruct Z as [K1 _] end.
      eapply safe_body with (H := H); eauto. constructor; auto.
      intros b0 r0 x0 k0 q0 [Z1 Z2]. split; eauto. eapply Mem.perm_valid_block; eauto.
    - destruct IHLT as [G SF].
      assert (G': good max_iterations sp cl p ms2).
      { eapply good_step; eauto. unfold check in CK. apply andb_true_iff in CK. apply CK. }
      split; auto. eapply safe_step; eauto. }
  destruct Y as [_ SF]. unfold ms' in SF. inv SF.
  match goal with Z: held _ _ _ _ |- _ => destruct Z as [_ K2] end.
  destruct (K2 b r x kd q) as (_ & _ & Z); [split; auto | apply Z; auto].
Qed.

(** The resources used by a statement are live. *)

Lemma uses_live: forall E l L u L' q h r,
  use_places E l L = Ok (u, L') -> In q l -> lookup E q = Some h -> res L h r ->
  is_live (own L) r = true.
Proof.
  intros * U I LK R. eapply use_all_live; eauto. rewrite <- LK. apply in_map; auto.
Qed.

(** No statement of a followed function accesses the memory of a released resource. *)

Theorem no_access_after_release: forall f s k e le m E fl al rs L B b r,
  observed sp p (State f s k e le m, mk_ghost (Followed E) fl al rs, L) B ->
  accesses (globalenv p) (State f s k e le m) b ->
  B b = Some r ->
  is_live (own L) r = true.
Proof.
  intros * O AC X.
  destruct (observed_body _ _ _ _ _ _ _ _ _ _ _ _ O) as (H & W & FS & TI).
  destruct (observed_safe _ _ O) as [G _].
  inv FS. match goal with Z: Frames.frame_ok _ _ _ _ _ _ _ _ _ _ _ |- _ => rename Z into F end.
  set (g := mk_ghost (Followed E) fl al rs) in *.
  assert (NB: exists g' L', ghost_step sp g (State f s k e le m) L = Ok (g', L')).
  { destruct (ghost_step sp g (State f s k e le m) L) as [[g' L'] | v] eqn:GS; eauto.
    exfalso. eapply good_no_violation; eauto. }
  destruct NB as (g' & L' & GS). unfold ghost_step in GS; simpl in GS.
  assert (T: tracked B b) by (unfold tracked; congruence).
  (* an access through an expression goes through one of its [uses] *)
  assert (LD: forall lv a a' o bf, open (hidden_of sp f) (derefs a) -> regular a = true ->
     In a' (loaded lv a) -> eval_lvalue (globalenv p) e le m a' b o bf ->
     exists q h, In q (uses lv a) /\ lookup E q = Some h /\ res L h r).
  { intros lv a a' o bf OP RG I EV.
    destruct (loads_seen (globalenv p) e le m (tracked B) (private H) (hidden_of sp f)
                (w_memory _ _ _ _ _ W) (temps_public sp _ _ _ _ _ _ _ _ _ _ F)
                (vars_private sp _ _ _ _ _ _ _ _ _ _ _ W F) (globals_public _ _ _ _ _ W)
                a lv OP RG _ _ _ _ I EV T) as (q & Q1 & Q2).
    destruct (holds_handle sp _ _ _ _ _ _ _ _ _ _ F _ _ _ Q2 X) as (h & Q3 & Q4). eauto 6. }
  destruct TI as (OP & RG & TS).
  assert (AT: forall a o bf, open (hidden_of sp f) (derefs a) -> regular a = true ->
     eval_lvalue (globalenv p) e le m a b o bf ->
     exists q h, In q (accessed a) /\ lookup E q = Some h /\ res L h r).
  { intros a o bf OP' RG' EV.
    destruct (access_seen (globalenv p) e le m (tracked B) (private H) (hidden_of sp f)
                (w_memory _ _ _ _ _ W) (temps_public sp _ _ _ _ _ _ _ _ _ _ F)
                (vars_private sp _ _ _ _ _ _ _ _ _ _ _ W F) (globals_public _ _ _ _ _ W)
                a _ _ _ EV OP' RG' T) as (q & Q1 & Q2).
    destruct (holds_handle sp _ _ _ _ _ _ _ _ _ _ F _ _ _ Q2 X) as (h & Q3 & Q4). eauto 6. }
  assert (USE: forall l (c: M ghost), bind (use_places E l) (fun _ => c) L = Ok (g', L') ->
     (exists q h, In q l /\ lookup E q = Some h /\ res L h r) -> is_live (own L) r = true).
  { intros l c BD (q & h & Q1 & Q2 & Q3). unfold bind in BD.
    destruct (use_places E l L) as [[u L1] | ] eqn:U; [ | discriminate].
    eapply uses_live; eauto. }
  inv AC.
- (* reading *)
  match goal with Y1: In _ (values_of _), Y2: In _ (loaded _ _), Y3: eval_lvalue _ _ _ _ _ _ _ _ |- _ =>
    rename Y1 into IA, Y2 into IL, Y3 into EV end.
  destruct s; simpl in IA; try contradiction; simpl in OP, RG.
  + destruct IA as [<- | []]. apply open_app in OP. destruct OP as [_ OP].
    apply open_app in OP. destruct OP as [OP _]. rewrite !andb_true_iff in RG.
    destruct (LD false _ _ _ _ OP (proj1 (proj2 RG)) IL EV) as (q & h & Q1 & Q2 & Q3).
    eapply USE; [exact GS | ]. exists q, h. rewrite !in_app_iff. auto.
  + destruct IA as [<- | []]. apply open_app in OP. destruct OP as [OP _].
    rewrite !andb_true_iff in RG.
    destruct (LD false _ _ _ _ OP (proj1 RG) IL EV) as (q & h & Q1 & Q2 & Q3).
    eapply USE; [exact GS | eauto].
  + apply open_app in OP. destruct OP as [OP1 OP]. apply open_app in OP. destruct OP as [OP2 _].
    apply andb_true_iff in RG. destruct RG as [RG1 RG2].
    eapply USE; [exact GS | ]. destruct IA as [<- | IA].
    * destruct (LD false _ _ _ _ OP1 RG1 IL EV) as (q & h & Q1 & Q2 & Q3).
      exists q, h. rewrite in_app_iff. auto.
    * rewrite forallb_forall in RG2.
      destruct (LD false _ _ _ _ (open_flat_map _ _ _ OP2 _ IA) (RG2 _ IA) IL EV)
        as (q & h & Q1 & Q2 & Q3).
      exists q, h. rewrite in_app_iff, in_flat_map. eauto 8.
  + destruct IA as [<- | []]. rewrite !andb_true_iff in RG.
    destruct (LD false _ _ _ _ OP (proj1 RG) IL EV) as (q & h & Q1 & Q2 & Q3).
    eapply USE; [exact GS | ]. exists q, h. rewrite in_app_iff. auto.
  + destruct o0; simpl in IA; [ | contradiction]. destruct IA as [<- | []].
    apply open_app in OP. destruct OP as [OP _]. simpl in RG. rewrite !andb_true_iff in RG.
    destruct (LD false _ _ _ _ OP (proj1 RG) IL EV) as (q & h & Q1 & Q2 & Q3).
    eapply USE; [exact GS | eauto].
  + destruct IA as [<- | []]. rewrite !andb_true_iff in RG.
    destruct (LD false _ _ _ _ OP (proj1 RG) IL EV) as (q & h & Q1 & Q2 & Q3).
    eapply USE; [exact GS | eauto].
- (* reading to find where to write *)
  simpl in OP, RG. apply open_app in OP. destruct OP as [OP _]. rewrite !andb_true_iff in RG.
  match goal with Y2: In _ (loaded _ _), Y3: eval_lvalue _ _ _ _ _ _ _ _ |- _ =>
    destruct (LD true _ _ _ _ OP (proj1 RG) Y2 Y3) as (q & h & Q1 & Q2 & Q3) end.
  eapply USE; [exact GS | ]. exists q, h. rewrite !in_app_iff. auto.
- (* writing *)
  simpl in OP, RG. apply open_app in OP. destruct OP as [OP _]. rewrite !andb_true_iff in RG.
  match goal with Y3: eval_lvalue _ _ _ _ _ _ _ _ |- _ =>
    destruct (AT _ _ _ OP (proj1 RG) Y3) as (q & h & Q1 & Q2 & Q3) end.
  eapply USE; [exact GS | ]. exists q, h. rewrite !in_app_iff. auto.
- (* copying a structure: not from a resource *)
  exfalso. destruct TS as (UQ & _ & CB).
  match goal with Y1: copied _ = true, Y2: eval_expr _ _ _ _ _ _, Y3: sem_cast _ _ _ _ = _ |- _ =>
    rename Y1 into CP, Y2 into EV, Y3 into CV end.
  specialize (CB CP). pose proof (cast_copied _ _ _ _ _ CV CP) as NL. apply cast_ptr in CV.
  simpl in OP. apply open_app in OP. destruct OP as [_ OP]. apply open_app in OP. destruct OP as [OP _].
  destruct (proj1 (origin sp (globalenv p) L B H m _ _ f e le E W F) _ _ EV OP _ _ CV) as (RO & _ & BA).
  destruct (var_base a2) as [q | ] eqn:VB;
    [ | destruct CB as [Z | [Z _]]; [congruence | ];
        destruct (RO T) as (q & Q1 & Q2);
        destruct (holds_handle sp _ _ _ _ _ _ _ _ _ _ F _ _ _ Q2 X) as (h & Q3 & _);
        rewrite (UQ _ _ Q1 Q3) in Z; discriminate].
  destruct (BA NL _ VB) as (id & _ & [(ty & Y) | (_ & Y & _)]); [ | contradiction].
  apply (vars_private sp (globalenv p) L B H m _ _ f e le E W F) in Y. tauto.
Qed.

End ACCEPTED.
