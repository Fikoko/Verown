(** * What is known about tracked pointers

  The definitions behind [Escape]: what is assumed of primitives ([honest]), what the
  checker guarantees at each statement ([tight]), and what is known about memory and about
  the variables of the running functions ([world], [frames]). *)

From Stdlib Require Import Program.Equality.
From compcert Require Import Coqlib Maps AST Integers Values Memory Memdata Globalenvs Events.
From compcert Require Import Smallstep Ctypes Cop Clight.
From Verown Require Import Loose.
From Verown Require Import Ownership ClightMonitor Simulation Invariant Contract Numbers Checker Provenance.

(** ** Handles never change resources *)

(** The handle [h] is, or was, one of the resource [r]. *)

Definition res (L: ledger) (h: handle) (r: resource) : Prop :=
  exists s, (handles (own L))!h = Some s /\ status_resource s = r.

Definition keeps (L L': ledger) : Prop := forall h r, res L h r -> res L' h r.

Lemma keeps_refl: forall L, keeps L L.
Proof. unfold keeps; auto. Qed.

Lemma keeps_trans: forall L1 L2 L3, keeps L1 L2 -> keeps L2 L3 -> keeps L1 L3.
Proof. unfold keeps; auto. Qed.

Lemma res_fun: forall L h r r', res L h r -> res L h r' -> r = r'.
Proof. intros L h r r' (s & A & B) (s' & C & D). congruence. Qed.

Lemma ostep_res: forall st ev st' h s,
  ostep st ev = Ok st' -> (handles st)!h = Some s ->
  exists s', (handles st')!h = Some s' /\ status_resource s' = status_resource s.
Proof.
  intros st ev st' h s S H.
  destruct (classic_prune ev) as [(h1 & r1 & ->) | NP].
  { step_inv S; (eexists; split; [simpl; rewrite PTree.gmap, H; reflexivity | apply cut_resource]). }
  destruct ev; try (exfalso; eapply NP; reflexivity); step_inv S; unfold set_handle, set_live, is_fresh in *; simpl in *;
  repeat match goal with
  | H: negb _ = false |- _ => apply negb_false_iff in H
  | H: _ && _ = true |- _ => apply andb_true_iff in H; destruct H
  | H: proj_sumbool _ = true |- _ => apply proj_sumbool_true in H
  end; subst;
  rewrite ?PTree.gsspec; repeat destruct peq; subst; eauto;
  try (rewrite H in *; discriminate);
  match goal with X: (handles st)!?a = Some _, Y: (handles st)!?a = Some _ |- _ =>
    rewrite X in Y; inv Y end; simpl; eauto.
Qed.

Definition steady {A} (m: M A) : Prop := forall L a L', m L = Ok (a, L') -> keeps L L'.

Lemma steady_ret: forall A (a: A), steady (ret a).
Proof. intros A a L x L' H; inv H; apply keeps_refl. Qed.

Lemma steady_bind: forall A B (m: M A) (f: A -> M B),
  steady m -> (forall a, steady (f a)) -> steady (bind m f).
Proof.
  intros A B m f S1 S2 L x L' H. unfold bind in H.
  destruct (m L) as [[a L1] | v] eqn:E; try discriminate.
  eapply keeps_trans; [eapply S1 | eapply S2]; eauto.
Qed.

Lemma emit_keeps: forall ev nx L L', emit ev nx L = Ok L' -> keeps L L'.
Proof.
  unfold emit; intros * H h r (s & A & B).
  destruct (ostep (own L) ev) eqn:S; try discriminate. inv H.
  destruct (ostep_res _ _ _ _ _ S A) as (s' & A' & B'). exists s'; simpl; split; congruence.
Qed.

Lemma steady_use: forall oh, steady (use oh).
Proof.
  intros [h | ] L a L' H; simpl in H; [ | inv H; apply keeps_refl].
  destruct ((handles (own L))!h); [ | inv H; apply keeps_refl].
  destruct (emit _ _ _) eqn:E; inv H. eapply emit_keeps; eauto.
Qed.

Lemma steady_drop: forall oh, steady (drop oh).
Proof.
  intros [h | ] L a L' H; simpl in H; [ | inv H; apply keeps_refl].
  destruct ((handles (own L))!h); [ | inv H; apply keeps_refl].
  destruct (emit _ _ _) eqn:E; inv H. eapply emit_keeps; eauto.
Qed.

Lemma steady_prune: forall oh, steady (prune oh).
Proof.
  intros [h | ] L a L' H; unfold prune in H; [ | inv H; apply keeps_refl].
  destruct ((handles (own L))!h); [ | inv H; apply keeps_refl].
  destruct (emit _ _ _) eqn:E; inv H. eapply emit_keeps; eauto.
Qed.

Lemma steady_prune_all: forall l, steady (prune_all l).
Proof. induction l; simpl; auto using steady_ret, steady_bind, steady_prune. Qed.

Lemma steady_derive: forall mk oh, steady (derive mk oh).
Proof.
  intros mk [h | ] L a L' H; simpl in H; [ | inv H; apply keeps_refl].
  destruct ((handles (own L))!h); [ | inv H; apply keeps_refl].
  destruct (emit _ _ _) eqn:E; inv H. eapply emit_keeps; eauto.
Qed.

Lemma steady_acquire: steady acquire.
Proof.
  intros L a L' H. unfold acquire in H. destruct (emit _ _ _) eqn:E; inv H.
  eapply emit_keeps; eauto.
Qed.

Lemma steady_use_all: forall l, steady (use_all l).
Proof. induction l; simpl; auto using steady_ret, steady_bind, steady_use. Qed.

Lemma steady_pass_each: forall ml hl, steady (pass_each ml hl).
Proof.
  induction ml; destruct hl; simpl; auto using steady_ret.
  apply steady_bind; [ | auto using steady_bind, steady_ret].
  destruct a; try apply steady_ret; try apply steady_derive;
  apply steady_bind; auto using steady_use, steady_drop, steady_ret.
Qed.

Lemma steady_pass: forall ml hl, steady (pass ml hl).
Proof.
  intros. apply steady_bind; [apply steady_use_all | intros]. apply steady_bind; [apply steady_pass_each | intros].
  apply steady_bind; auto using steady_prune_all, steady_ret.
Qed.

Lemma steady_produce: forall r hl, steady (produce r hl).
Proof.
  destruct r; simpl; intros; auto using steady_ret, steady_acquire; apply steady_derive.
Qed.

(** *** Resources do not come back

  A resource of [L] is still known in [L'], and live there only if it was live before. *)

Definition fades (L L': ledger) : Prop := forall r, (live (own L))!r <> None ->
  (live (own L'))!r <> None /\ (is_live (own L') r = true -> is_live (own L) r = true).

Definition fading {A} (m: M A) : Prop := forall L a L', m L = Ok (a, L') -> fades L L'.

(** *** Handles of released resources

  A function that updates a variable may leave the same memory there, for a new resource. Old copies of
  the pointer then have a handle of a resource that has been released. They cannot be used, so
  they do no harm. *)

Definition stale (L: ledger) (h: handle) : Prop :=
  exists r, res L h r /\ (live (own L))!r <> None /\ is_live (own L) r = false.

Definition has (L: ledger) (h: handle) (r: resource) : Prop := res L h r \/ stale L h.

Definition moves (L L': ledger) : Prop := keeps L L' /\ fades L L'.

Lemma moves_refl: forall L, moves L L.
Proof. split; [apply keeps_refl | unfold fades; auto]. Qed.

Lemma stale_moves: forall L L' h, moves L L' -> stale L h -> stale L' h.
Proof.
  intros L L' h [K F] (r & R & N & D). destruct (F _ N) as (N' & D'). exists r. split; auto. split; auto.
  destruct (is_live (own L') r); auto. rewrite D' in D; auto.
Qed.

Lemma has_moves: forall L L' h r, moves L L' -> has L h r -> has L' h r.
Proof. intros L L' h r M [R | T]; [left; apply M; auto | right; eapply stale_moves; eauto]. Qed.

(** A usable handle of a block is one of its resource. *)

Lemma has_live: forall L h r r', has L h r -> res L h r' -> is_live (own L) r' = true -> res L h r.
Proof.
  intros L h r r' [R | (r2 & R & _ & D)] R' LV; auto.
  rewrite (res_fun _ _ _ _ R R') in D. congruence.
Qed.

Lemma fades_refl: forall L, fades L L.
Proof. unfold fades; auto. Qed.

Lemma fades_trans: forall L1 L2 L3, fades L1 L2 -> fades L2 L3 -> fades L1 L3.
Proof.
  intros L1 L2 L3 A B r K. destruct (A _ K) as (K2 & A2). destruct (B _ K2) as (K3 & A3). auto.
Qed.

Lemma fading_ret: forall A (a: A), fading (ret a).
Proof. intros A a L x L' H; inv H; apply fades_refl. Qed.

Lemma fading_bind: forall A B (m: M A) (f: A -> M B),
  fading m -> (forall a, fading (f a)) -> fading (bind m f).
Proof.
  intros A B m f S1 S2 L x L' H. unfold bind in H.
  destruct (m L) as [[a L1] | v] eqn:E; try discriminate.
  eapply fades_trans; [eapply S1 | eapply S2]; eauto.
Qed.

Lemma emit_fades: forall ev nx L L', emit ev nx L = Ok L' -> fades L L'.
Proof.
  unfold emit; intros * H r K. destruct (ostep (own L) ev) eqn:S; try discriminate. inv H.
  simpl. destruct ev; step_inv S; unfold is_live, set_handle, set_live in *; simpl; auto;
  rewrite !PTree.gsspec; destruct (peq r _); subst; auto; try congruence.
  split; discriminate.
Qed.

Lemma fading_use: forall oh, fading (use oh).
Proof.
  intros [h | ] L a L' H; simpl in H; [ | inv H; apply fades_refl].
  destruct ((handles (own L))!h); [ | inv H; apply fades_refl].
  destruct (emit _ _ _) eqn:E; inv H. eapply emit_fades; eauto.
Qed.

Lemma fading_drop: forall oh, fading (drop oh).
Proof.
  intros [h | ] L a L' H; simpl in H; [ | inv H; apply fades_refl].
  destruct ((handles (own L))!h); [ | inv H; apply fades_refl].
  destruct (emit _ _ _) eqn:E; inv H. eapply emit_fades; eauto.
Qed.

Lemma fading_prune: forall oh, fading (prune oh).
Proof.
  intros [h | ] L a L' H; unfold prune in H; [ | inv H; apply fades_refl].
  destruct ((handles (own L))!h); [ | inv H; apply fades_refl].
  destruct (emit _ _ _) eqn:E; inv H. eapply emit_fades; eauto.
Qed.

Lemma fading_prune_all: forall l, fading (prune_all l).
Proof. induction l; simpl; auto using fading_ret, fading_bind, fading_prune. Qed.

Lemma fading_derive: forall mk oh, fading (derive mk oh).
Proof.
  intros mk [h | ] L a L' H; simpl in H; [ | inv H; apply fades_refl].
  destruct ((handles (own L))!h); [ | inv H; apply fades_refl].
  destruct (emit _ _ _) eqn:E; inv H. eapply emit_fades; eauto.
Qed.

Lemma fading_acquire: fading acquire.
Proof.
  intros L a L' H. unfold acquire in H. destruct (emit _ _ _) eqn:E; inv H.
  eapply emit_fades; eauto.
Qed.

Lemma fading_use_all: forall l, fading (use_all l).
Proof. induction l; simpl; auto using fading_ret, fading_bind, fading_use. Qed.

Lemma fading_mode: forall m oh, fading (match m with
  | PIgnore | POverlap => ret None | PBorrow | PPrune => bind (use oh) (fun _ => ret oh) | PMove => move oh
  | PDrop => bind (drop oh) (fun _ => ret None) end).
Proof.
  intros m oh. destruct m; try apply fading_ret; try apply fading_derive;
  apply fading_bind; auto using fading_use, fading_drop, fading_ret.
Qed.

Lemma fading_pass_each: forall ml hl, fading (pass_each ml hl).
Proof.
  induction ml; destruct hl; simpl; auto using fading_ret.
  apply fading_bind; [apply fading_mode | auto using fading_bind, fading_ret].
Qed.

Lemma fading_pass: forall ml hl, fading (pass ml hl).
Proof.
  intros. apply fading_bind; [apply fading_use_all | intros]. apply fading_bind; [apply fading_pass_each | intros].
  apply fading_bind; auto using fading_prune_all, fading_ret.
Qed.

Lemma fading_produce: forall r hl, fading (produce r hl).
Proof.
  destruct r; simpl; intros; auto using fading_ret, fading_acquire; apply fading_derive.
Qed.

(** *** Putting something into another object *)

Lemma steady_rehome: forall pl oh ps E, steady (rehome pl oh ps E).
Proof.
  induction ps; simpl; intros; [apply steady_ret | ]. destruct (pl a); auto.
  apply steady_bind; auto. apply steady_derive.
Qed.

Lemma fading_rehome: forall pl oh ps E, fading (rehome pl oh ps E).
Proof.
  induction ps; simpl; intros; [apply fading_ret | ]. destruct (pl a); auto.
  apply fading_bind; auto. apply fading_derive.
Qed.

Lemma steady_keep_given: forall ps sg E al hl, steady (keep_given ps sg E al hl).
Proof. intros. unfold keep_given. destruct (keeper sg); auto using steady_ret, steady_rehome. Qed.

Lemma fading_keep_given: forall ps sg E al hl, fading (keep_given ps sg E al hl).
Proof. intros. unfold keep_given. destruct (keeper sg); auto using fading_ret, fading_rehome. Qed.

(** It only changes the variables that it is about, and makes no owners. *)

Lemma rehome_lookup: forall pl oh ps E L E' L' p, rehome pl oh ps E L = Ok (E', L') ->
  lookup E' p = lookup E p \/ pl p = true.
Proof.
  induction ps as [ | q ps]; simpl; intros * H; [inv H; auto | ].
  destruct (pl q) eqn:PQ; eauto. unfold bind in H. destruct (borrow oh L) as [[h L1] | ]; [ | discriminate].
  destruct (IHps _ _ _ _ p H) as [X | X]; auto. rewrite lookup_set_place in X. destruct (place_eq p q); [subst; auto | auto].
Qed.

Lemma borrow_owners: forall oh L oh' L' h r, borrow oh L = Ok (oh', L') ->
  (handles (own L'))!h = Some (Owner r) -> (handles (own L))!h = Some (Owner r).
Proof.
  unfold borrow, derive; intros oh L oh' L' h r H X. destruct oh as [h0 | ]; [ | inv H; auto].
  destruct ((handles (own L))!h0); [ | inv H; auto]. destruct (emit _ _ _) eqn:EM; inv H.
  unfold emit in EM. destruct (ostep _ _) eqn:S; inv EM. simpl in X.
  step_inv S; simpl in X; rewrite PTree.gsspec in X; destruct (peq h (next L)); auto; discriminate X.
Qed.

Lemma rehome_owners: forall pl oh ps E L E' L' h r, rehome pl oh ps E L = Ok (E', L') ->
  (handles (own L'))!h = Some (Owner r) -> (handles (own L))!h = Some (Owner r).
Proof.
  induction ps as [ | q ps]; simpl; intros * H X; [inv H; auto | ].
  destruct (pl q); eauto. unfold bind in H. destruct (borrow oh L) as [[h1 L1] | ] eqn:B; [ | discriminate].
  eauto using borrow_owners.
Qed.

Lemma keep_given_lookup: forall ps sg E al hl L E' L' p, keep_given ps sg E al hl L = Ok (E', L') ->
  lookup E' p = lookup E p \/ (keeper sg <> None /\ stands_in (given_args sg E al) E p = true).
Proof.
  unfold keep_given; intros * H. destruct (keeper sg); [ | inv H; auto].
  destruct (rehome_lookup _ _ _ _ _ _ _ p H); auto. right; split; auto. discriminate.
Qed.

Lemma keep_given_owners: forall ps sg E al hl L E' L' h r, keep_given ps sg E al hl L = Ok (E', L') ->
  (handles (own L'))!h = Some (Owner r) -> (handles (own L))!h = Some (Owner r).
Proof. unfold keep_given; intros * H X. destruct (keeper sg); [eapply rehome_owners; eauto | inv H; auto]. Qed.

Lemma dropped_args_in: forall ml hl h, In h (dropped_args ml hl) ->
  exists j, nth_error ml j = Some PDrop /\ nth_error hl j = Some (Some h).
Proof.
  induction ml as [ | m ml]; intros hl h I; [contradiction | ].
  destruct hl as [ | oh hl]; [destruct m; contradiction | ].
  assert (REST: In h (dropped_args ml hl) -> exists j, nth_error (m :: ml) j = Some PDrop /\ nth_error (oh :: hl) j = Some (Some h)).
  { intros J. destruct (IHml _ _ J) as (j & X & Y). exists (S j); auto. }
  destruct m; auto. simpl in I. destruct oh as [h0 | ]; auto. destruct I as [-> | I]; auto. exists O; auto.
Qed.

(** *** Uses *)

Lemma use_live: forall h L u L', use (Some h) L = Ok (u, L') ->
  own L' = own L /\ forall r, res L h r -> is_live (own L) r = true.
Proof.
  intros h L u L' H. simpl in H.
  destruct ((handles (own L))!h) as [s | ] eqn:HS.
- unfold emit in H. simpl in H. rewrite HS in H.
  destruct s; simpl in H; rewrite ?peq_same in H; simpl in H; try discriminate;
  match type of H with context [is_live ?st ?r] => destruct (is_live st r) eqn:LV end;
  inv H; simpl; (split; auto; intros r0 (s & A & B); rewrite HS in A; inv A; auto).
- inv H. split; auto. intros r (s & A & B). congruence.
Qed.

Lemma use_all_live: forall l L u L', use_all l L = Ok (u, L') ->
  forall h r, In (Some h) l -> res L h r -> is_live (own L) r = true.
Proof.
  induction l as [ | oh l]; simpl; intros L u L' H h r I R; [contradiction | ].
  unfold bind in H. destruct (use oh L) as [[[] L1] | ] eqn:U; try discriminate.
  destruct I as [-> | I].
- eapply use_live; eauto.
- assert (O: own L1 = own L).
  { destruct oh; [eapply use_live; eauto | simpl in U; inv U; auto]. }
  rewrite <- O. eapply IHl; eauto. unfold res. rewrite O. exact R.
Qed.

(** What [pass] does first, using the arguments that may overlap, changes nothing. *)

Lemma use_all_own: forall l L u L', use_all l L = Ok (u, L') -> own L' = own L.
Proof.
  induction l as [ | oh l]; simpl; intros L u L' H; [inv H; auto | ].
  unfold bind in H. destruct (use oh L) as [[[] L1] | ] eqn:U; try discriminate.
  rewrite (IHl _ _ _ H). destruct oh; [eapply use_live; eauto | simpl in U; inv U; auto].
Qed.

Lemma pass_split: forall ml hl L hl' L', pass ml hl L = Ok (hl', L') ->
  exists L0 L1, use_all (overlapping ml hl) L = Ok (tt, L0) /\ pass_each ml hl L0 = Ok (hl', L1) /\ own L0 = own L
  /\ prune_all (pruned ml hl) L1 = Ok (tt, L').
Proof.
  unfold pass, bind; intros * P. destruct (use_all _ L) as [[[] L0] | ] eqn:U; try discriminate.
  destruct (pass_each ml hl L0) as [[hl1 L1] | ] eqn:P1; try discriminate.
  destruct (prune_all _ L1) as [[[] L2] | ] eqn:P2; try discriminate. unfold ret in P. inv P.
  exists L0, L1. repeat split; auto. eapply use_all_own; eauto.
Qed.

(** An argument passed as [PDrop] is released. *)

Lemma drop_drops: forall h r L u L', drop (Some h) L = Ok (u, L') -> res L h r ->
  is_live (own L') r = false.
Proof.
  intros * D (s & A & B). simpl in D. rewrite A in D. unfold emit in D.
  destruct (ostep _ _) eqn:S; inv D. step_inv S. simpl in *. unfold is_live, set_live; simpl.
  apply negb_false_iff in E1. apply proj_sumbool_true in E1. subst. rewrite PTree.gss. auto.
Qed.

Lemma pass_drops_each: forall ml hl L hl' L' j h r,
  pass_each ml hl L = Ok (hl', L') -> nth_error ml j = Some PDrop ->
  nth_error hl j = Some (Some h) -> res L h r -> (live (own L))!r <> None ->
  is_live (own L') r = false.
Proof.
  induction ml as [ | m ml]; intros * P MD N R K; [destruct j; discriminate | ].
  destruct hl as [ | oh hl]; [destruct j; discriminate | ].
  simpl in P. unfold bind at 1 in P.
  match type of P with match ?x with _ => _ end = _ =>
    destruct x as [[oh' L1] | ] eqn:X; try discriminate end.
  unfold bind at 1 in P. destruct (pass_each ml hl L1) as [[rest L2] | ] eqn:Y; try discriminate.
  inv P. pose proof (fading_pass_each _ _ _ _ _ Y) as F2.
  pose proof (fading_mode _ _ _ _ _ X) as F1. destruct (F1 _ K) as (K1 & _).
  destruct j; simpl in *.
- inv N. inv MD. unfold bind in X. destruct (drop (Some h) L) as [[u L3] | ] eqn:D; try discriminate.
  inv X. pose proof (drop_drops _ _ _ _ _ D R) as DR. destruct (F2 _ K1) as (_ & Z).
  destruct (is_live (own L') r); auto. rewrite Z in DR; auto.
- eapply IHml; eauto.
  match type of X with ?f L = _ =>
    assert (ST: steady f) by (destruct m; try apply steady_ret; try apply steady_derive;
      apply steady_bind; auto using steady_use, steady_drop, steady_ret) end.
  eapply ST; eauto.
Qed.

Lemma pass_drops: forall ml hl L hl' L' j h r,
  pass ml hl L = Ok (hl', L') -> nth_error ml j = Some PDrop ->
  nth_error hl j = Some (Some h) -> res L h r -> (live (own L))!r <> None ->
  is_live (own L') r = false.
Proof.
  intros * P MD N R K. destruct (pass_split _ _ _ _ _ P) as (L0 & L1 & U & P0 & O & PR).
  assert (K0: (live (own L0))!r <> None) by (rewrite O; auto).
  assert (D: is_live (own L1) r = false).
  { eapply pass_drops_each; eauto; unfold res in *; rewrite O; auto. }
  destruct (fading_pass_each _ _ _ _ _ P0 _ K0) as [K1 _].
  destruct (fading_prune_all _ _ _ _ PR _ K1) as [_ X].
  destruct (is_live (own L') r); auto. rewrite X in D; auto.
Qed.

(** *** Calls to primitives *)

Lemma derive_res: forall mk h r L oh L',
  (forall x h' r', exists s, forall st st', ostep st (mk x h' r') = Ok st' ->
     (handles st')!h' = Some s /\ status_resource s = r') ->
  derive mk (Some h) L = Ok (oh, L') -> res L h r ->
  exists h', oh = Some h' /\ res L' h' r.
Proof.
  intros * MK D (s & A & B). simpl in D. rewrite A in D. unfold emit in D.
  destruct (ostep _ _) eqn:S; inv D. eexists; split; eauto.
  destruct (MK h (next L) (status_resource s)) as (s' & X). apply X in S.
  exists s'; auto.
Qed.

Lemma move_makes: forall x h' r', exists s, forall st st', ostep st (EMove x h' r') = Ok st' ->
  (handles st')!h' = Some s /\ status_resource s = r'.
Proof.
  intros. exists (Owner r'). intros st st' S. step_inv S. simpl. rewrite PTree.gss. auto.
Qed.

Lemma borrow_makes: forall x h' r', exists s, forall st st', ostep st (EBorrow x h' r') = Ok st' ->
  (handles st')!h' = Some s /\ status_resource s = r'.
Proof.
  intros. exists (Borrower r'). intros st st' S. step_inv S; simpl; rewrite PTree.gss; auto.
Qed.

(** An argument passed as [PMove], [PBorrow] or [PPrune] keeps its resource. *)

Definition stays (m: pmode) : bool := match m with PMove | PBorrow | PPrune => true | _ => false end.

Lemma pass_res_each: forall ml hl L hl' L' j h r,
  pass_each ml hl L = Ok (hl', L') ->
  (exists m, nth_error ml j = Some m /\ stays m = true) ->
  nth_error hl j = Some (Some h) -> res L h r ->
  exists h', nth j hl' None = Some h' /\ res L' h' r.
Proof.
  induction ml as [ | m ml]; intros * P MD N R; [destruct j, MD as (? & ? & _); discriminate | ].
  destruct hl as [ | oh hl]; [destruct j; discriminate | ].
  simpl in P. unfold bind at 1 in P.
  match type of P with match ?x with _ => _ end = _ =>
    destruct x as [[oh' L1] | ] eqn:X; try discriminate end.
  unfold bind at 1 in P. destruct (pass_each ml hl L1) as [[rest L2] | ] eqn:Y; try discriminate.
  inv P. pose proof (steady_pass_each _ _ _ _ _ Y) as K2.
  destruct j; simpl in *.
- inv N. destruct MD as (m0 & MD & ST). inv MD. destruct m0; try discriminate ST.
  3: { destruct (derive_res _ _ _ _ _ _ move_makes X R) as (h' & -> & R'). eauto. }
  all: unfold bind in X; destruct (use (Some h) L) as [[u L3] | ] eqn:U; try discriminate;
    inv X; apply steady_use in U; eauto.
- eapply IHml; eauto.
  match type of X with ?f L = _ =>
    assert (ST: steady f) by (destruct m; try apply steady_ret; try apply steady_derive;
      apply steady_bind; auto using steady_use, steady_drop, steady_ret) end.
  eapply ST; eauto.
Qed.

Lemma pass_res: forall ml hl L hl' L' j h r,
  pass ml hl L = Ok (hl', L') ->
  (exists m, nth_error ml j = Some m /\ stays m = true) ->
  nth_error hl j = Some (Some h) -> res L h r ->
  exists h', nth j hl' None = Some h' /\ res L' h' r.
Proof.
  intros * P MD N R. destruct (pass_split _ _ _ _ _ P) as (L0 & L1 & U & P0 & O & PR).
  assert (R0: res L0 h r) by (unfold res in *; rewrite O; auto).
  destruct (pass_res_each _ _ _ _ _ _ _ _ P0 MD N R0) as (h' & N' & R').
  exists h'; split; auto. eapply steady_prune_all; eauto.
Qed.

(** After a move, the new handle is not the one that acquired the resource. *)

Lemma pass_moved_each: forall ml hl L hl' L' j h,
  inv L -> pass_each ml hl L = Ok (hl', L') -> nth_error ml j = Some PMove ->
  nth j hl' None = Some h -> exists r, res L' h r /\ r <> h.
Proof.
  induction ml as [ | m ml]; intros * I P MD N; [destruct j; discriminate | ].
  destruct hl as [ | oh hl]; [simpl in P; inv P; destruct j; discriminate | ].
  simpl in P. unfold bind at 1 in P.
  match type of P with match ?x with _ => _ end = _ =>
    destruct x as [[oh' L1] | ] eqn:X; try discriminate end.
  unfold bind at 1 in P. destruct (pass_each ml hl L1) as [[rest L2] | ] eqn:Y; try discriminate.
  inv P. pose proof (steady_pass_each _ _ _ _ _ Y) as K2.
  destruct j; simpl in *.
- inv MD. destruct oh as [h0 | ]; [ | inv X].
  simpl in X. destruct ((handles (own L))!h0) as [s | ] eqn:HS; [ | inv X].
  pose proof (known_live_below _ _ _ I HS) as B.
  destruct (derive_res EMove h0 (status_resource s) L (Some h) L1 move_makes)
    as (h' & E & R').
  + simpl. rewrite HS. exact X.
  + exists s; auto.
  + inv E. exists (status_resource s); split; auto.
    destruct (emit _ _ _); inv X. unfold Plt in B. intro; subst. lia.
- eapply IHml with (L := L1) (hl := hl); eauto.
  match type of X with ?f L = _ =>
    assert (ST: safe f) by (destruct m; try apply safe_ret; try apply safe_move;
      apply safe_bind; auto using safe_use, safe_drop, safe_ret) end.
  specialize (ST L I). rewrite X in ST. exact ST.
Qed.

Lemma pass_moved: forall ml hl L hl' L' j h,
  inv L -> pass ml hl L = Ok (hl', L') -> nth_error ml j = Some PMove ->
  nth j hl' None = Some h -> exists r, res L' h r /\ r <> h.
Proof.
  intros * I P MD N. destruct (pass_split _ _ _ _ _ P) as (L0 & L1 & U & P0 & O & PR).
  edestruct pass_moved_each as (r & R & NE); [ | exact P0 | exact MD | exact N | ].
  { pose proof (safe_use_all (overlapping ml hl) L I) as X. rewrite U in X. exact X. }
  exists r; split; auto. eapply steady_prune_all; eauto.
Qed.

Lemma produce_res: forall sg hl L oh L' j h r,
  produce (sig_result sg) hl L = Ok (oh, L') -> source (sig_result sg) = Some j ->
  nth j hl None = Some h -> res L h r -> exists h', oh = Some h' /\ res L' h' r.
Proof.
  intros * P SR N R. destruct (sig_result sg); inv SR; simpl in P.
- inv P. eauto.
- rewrite N in P. eapply derive_res; eauto. apply borrow_makes.
Qed.

Lemma acquire_res: forall L oh L', acquire L = Ok (oh, L') -> exists h, oh = Some h /\ res L' h h.
Proof.
  unfold acquire, emit; intros L oh L' A. destruct (ostep _ _) eqn:S; inv A. exists (next L). split; auto.
  unfold res; simpl. step_inv S; simpl; rewrite PTree.gss; eexists; split; eauto.
Qed.

(** The result is a handle that acquired its resource only if the signature says so. *)

Definition acquired (L: ledger) (h: handle) : bool :=
  match (handles (own L))!h with Some (Owner r) => proj_sumbool (peq r h) | _ => false end.

Lemma produce_acquired: forall sg hl hl' L L1 h L2,
  inv L -> fits_result sg = true -> pass (sig_params sg) hl L = Ok (hl', L1) ->
  produce (sig_result sg) hl' L1 = Ok (Some h, L2) -> acquired L2 h = true ->
  sig_result sg = ROwned.
Proof.
  unfold fits_result; intros * I F P PR AC. destruct (sig_result sg); auto; simpl in PR.
- discriminate.
- destruct (nth_error (sig_params sg) n) as [[] | ] eqn:N; try discriminate.
  inv PR. destruct (pass_moved _ _ _ _ _ _ _ I P N H0) as (r & (s & A & B) & NE).
  unfold acquired in AC. rewrite A in AC. destruct s; try discriminate.
  apply proj_sumbool_true in AC. simpl in B. congruence.
- unfold borrow in PR. destruct (nth n hl' None) as [h0 | ]; [ | discriminate].
  simpl in PR. destruct ((handles (own L1))!h0) as [s | ]; [ | discriminate].
  unfold emit in PR. destruct (ostep _ _) eqn:S; inv PR.
  unfold acquired in AC. simpl in AC.
  assert (X: (handles a)!(next L1) = Some (Borrower (status_resource s)))
    by (step_inv S; simpl; apply PTree.gss).
  rewrite X in AC. discriminate.
Qed.

(** ** What is assumed of primitives *)

Lemma comes_from_cases: forall sg j, comes_from sg j = true ->
  source (sig_result sg) = Some j
  \/ (source (sig_result sg) = None /\ exists m, nth_error (sig_params sg) j = Some m /\ hands_over sg m = true).
Proof.
  unfold comes_from; intros sg j C. destruct (source (sig_result sg)) as [n | ].
- apply Nat.eqb_eq in C. subst; auto.
- right. destruct (nth_error _ j) as [m | ]; try discriminate. eauto.
Qed.

Lemma moving_out: forall sg, moving sg = true -> exists n,
  sig_out sg = Some n /\ sig_result sg = ROwned /\ nth_error (sig_params sg) n = Some PMove.
Proof.
  unfold moving; intros sg U. destruct (sig_out sg) as [n | ]; try discriminate.
  destruct (sig_result sg); try discriminate. exists n.
  destruct (nth_error (sig_params sg) n) as [[] | ]; try discriminate. auto.
Qed.

Lemma renews_out: forall sg, renews sg = true -> exists n,
  sig_out sg = Some n /\ sig_result sg = ROwned /\ nth_error (sig_params sg) n = Some PDrop.
Proof.
  unfold renews, updates; intros sg U. destruct (sig_out sg) as [n | ]; try discriminate.
  destruct (sig_result sg); try discriminate. exists n.
  destruct (nth_error (sig_params sg) n) as [[] | ]; try discriminate. auto.
Qed.

(** Clight steps from a call until it returns to its continuation [k]. *)

Definition returned (k: cont) (s: state) : Prop := exists v m, s = Returnstate v k m.

Inductive run_to (ge: genv) (k: cont) : state -> state -> Prop :=
  | run_to_refl: forall s, run_to ge k s s
  | run_to_step: forall s1 s2 t s3,
      run_to ge k s1 s2 -> ~ returned k s2 -> loose_step ge s2 t s3 -> run_to ge k s1 s3.

Section CONTRACT.

Variable ge: genv.
Variables T P: block -> Prop.    (**r tracked blocks; variables that may point to them *)
Variable Nu: block -> Z -> Prop.  (**r the bytes of variables that hold numbers: see [Numbers] *)

Definition numbers_clean (m: mem) : Prop := forall b' b x, Nu b' x -> ptr_at m b' b x -> ~ T b.

(** The variable that the call writes its result to. *)

Definition target (sg: fsig) (vargs: list val) (b: block) : Prop :=
  exists n o, sig_out sg = Some n /\ nth_error vargs n = Some (Vptr b o).

Definition target_at (sg: fsig) (vargs: list val) (b: block) (o: ptrofs) : Prop :=
  exists n, sig_out sg = Some n /\ nth_error vargs n = Some (Vptr b o).

(** This variable, of type [ty], is a whole variable or a part of a structure, at the offset [o]. If it is
  followed, the rest of the structure holds only numbers. *)

Definition holds_only (Nu: block -> Z -> Prop) (ge: genv) (m: mem) (b: block) (o: ptrofs) (ty: type) : Prop :=
  (o = Ptrofs.zero \/ Ptrofs.unsigned o + sizeof ge ty <= Ptrofs.max_unsigned)
  /\ (is_struct ty = false -> forall x, 0 <= x - Ptrofs.unsigned o < sizeof ge ty -> ~ Nu b x)
  /\ (forall x, Mem.perm m b x Max Nonempty -> 0 <= x - Ptrofs.unsigned o < sizeof ge ty \/ (P b -> Nu b x))
  /\ (forall x, Nu b (Ptrofs.unsigned o + x) -> 0 <= x < sizeof ge ty -> number ge ty x).

(** The pointers in the argument that the result comes from: the argument itself,
  or the contents of the variable it points to. *)

Definition in_source (sg: fsig) (vargs: list val) (m: mem) (b: block) : Prop :=
  exists j b1 o, comes_from sg j = true /\ nth_error vargs j = Some (Vptr b1 o)
    /\ (b1 = b \/ (P b1 /\ ptr_in m b1 b)).

(** The pointers that the signature lets the function release: arguments passed as [PDrop],
  or the contents of the variables they point to. *)

Definition droppable (sg: fsig) (vargs: list val) (m: mem) (b: block) : Prop :=
  exists j b1 o, nth_error (sig_params sg) j = Some PDrop /\ nth_error vargs j = Some (Vptr b1 o)
    /\ (b1 = b \/ (P b1 /\ ptr_in m b1 b)).

Lemma renewed: forall sg vargs m b, renews sg = true ->
  (in_source sg vargs m b <-> droppable sg vargs m b).
Proof.
  intros sg vargs m b R. destruct (renews_out _ R) as (n & _ & RO & _). unfold in_source, comes_from.
  assert (NM: moving sg = false).
  { destruct (moving sg) eqn:M; auto. destruct (moving_out _ M) as (n' & X & _ & Y).
    destruct (renews_out _ R) as (n2 & X' & _ & Y'). congruence. }
  unfold hands_over. rewrite R, RO, NM. simpl. split.
- intros (j & b1 & o & CF & X). exists j, b1, o. destruct (nth_error _ j) as [[] | ]; try discriminate. auto.
- intros (j & b1 & o & MD & X). exists j, b1, o. rewrite MD. auto.
Qed.

(** The pointers given to the function to use: all but those that its signature calls
  untracked. *)

Definition lent (sg: fsig) (vargs: list val) (m: mem) (b: block) : Prop :=
  exists j md b1 o, nth_error (sig_params sg) j = Some md /\ md <> PIgnore
    /\ nth_error vargs j = Some (Vptr b1 o) /\ (b1 = b \/ (P b1 /\ ptr_in m b1 b)).

(** The block of the argument that the result may point into. *)

Definition echoed (sg: fsig) (vargs: list val) (b: block) : Prop :=
  sig_out sg = None /\ sig_echo sg = true
  /\ exists j o, source (sig_result sg) = Some j /\ nth_error vargs j = Some (Vptr b o).

(** What callers guarantee. The variable for the result can be one that is not followed. Then no tracked
  pointer may be put there. *)

Record well_called (fd: fundef) (sg: fsig) (vargs: list val) (m: mem) : Prop := {
  co_memory: confined T P m;
  co_tracked: forall b, T b -> Mem.valid_block m b /\ ~ P b;
  co_private: forall b, P b -> Mem.valid_block m b;
  co_globals: forall id b, Genv.find_symbol ge id = Some b ->
    Mem.valid_block m b /\ ~ T b /\ ~ P b;
  co_args: forall i b o, nth_error vargs i = Some (Vptr b o) -> Mem.valid_block m b;
  co_target: forall n, sig_out sg = Some n ->
    (forall b o, nth_error vargs n <> Some (Vptr b o)) \/
    exists b o targs tres cc ty a, nth_error vargs n = Some (Vptr b o)
      /\ (P b \/ ~ T b /\ forall c, T c -> ~ in_source sg vargs m c)
      /\ type_of_fundef fd = Tfunction targs tres cc
      /\ nth_error targs n = Some (Tpointer ty a)
      /\ holds_only Nu ge m b o ty;
  co_source: forall n j b o, sig_out sg = Some n -> source (sig_result sg) = Some j ->
    nth_error vargs j = Some (Vptr b o) -> ~ P b;
  co_types: forall i b o targs tres cc, nth_error vargs i = Some (Vptr b o) ->
    type_of_fundef fd = Tfunction targs tres cc ->
    forall ty, nth_error targs i = Some ty -> may_point ty = true;
  co_numbers: numbers_clean m;
  co_places: forall b x, Nu b x -> P b;
  co_number: forall i b o targs tres cc ty, nth_error vargs i = Some (Vptr b o) ->
    type_of_fundef fd = Tfunction targs tres cc -> nth_error targs i = Some ty ->
    is_long ty = true -> ~ T b /\ ~ P b;
  co_fields: forall i b o targs tres cc ty, nth_error vargs i = Some (Vptr b o) -> P b ->
    type_of_fundef fd = Tfunction targs tres cc -> nth_error targs i = Some ty ->
    is_struct (pointee ty) = true ->
    Ptrofs.unsigned o + sizeof ge (pointee ty) <= Ptrofs.max_unsigned
    /\ forall x, number ge (pointee ty) x -> Nu b (Ptrofs.unsigned o + x)
}.

(** What the primitive must respect. In short: it keeps no copy of a tracked pointer,
  hands one back only where its signature says, never as a number in a structure, and releases only
  what its signature says. *)

Record respects_pointers (sg: fsig) (vargs: list val) (m: mem) (v: val) (m': mem) : Prop := {
  rp_valid: forall b, Mem.valid_block m b -> Mem.valid_block m' b;
  rp_perm: forall b x q, Mem.valid_block m b -> Mem.perm m' b x Max q -> Mem.perm m b x Max q;
  rp_memory: forall b' b, ptr_in m' b' b -> Mem.valid_block m' b /\ ~ P b
    /\ (T b -> (~ target sg vargs b' /\ ptr_in m b' b)
               \/ (target sg vargs b' /\ in_source sg vargs m b));
  rp_result: forall b o, v = Vptr b o -> Mem.valid_block m' b /\ (P b -> echoed sg vargs b)
    /\ (T b -> sig_out sg = None /\ in_source sg vargs m b);
  rp_new: forall b o, v = Vptr b o -> sig_result sg = ROwned -> sig_out sg = None ->
    ~ Mem.valid_block m b /\ forall b', ~ ptr_in m' b' b;
  rp_frees: forall b x k q, T b -> ~ droppable sg vargs m b ->
    Mem.perm m b x k q -> Mem.perm m' b x k q;
  rp_numbers: numbers_clean m'
}.

End CONTRACT.

Definition honest_function (ge: genv) (fd: fundef) (sg: fsig) : Prop :=
  forall T P Nu k vargs m v m', is_call_cont k ->
    run_to ge k (Callstate fd vargs k m) (Returnstate v k m') ->
    well_called ge T P Nu fd sg vargs m -> respects_pointers T P Nu sg vargs m v m'.

(** What a function must do for the memory that it leaves in a variable to be followed. New memory is pointed to
  from that variable only: not from elsewhere in memory, not from a number in it, and not
  from the returned value. This is about all functions that fill or update a variable, but only [Escape] uses it.
  [Filling] proves it. *)

Definition nothing (b: block) : Prop := False.

Definition fills_only (ge: genv) (fd: fundef) (sg: fsig) : Prop :=
  forall P Nu k vargs m v m', is_call_cont k ->
    run_to ge k (Callstate fd vargs k m) (Returnstate v k m') ->
    well_called ge nothing P Nu fd sg vargs m ->
    (forall b, target sg vargs b -> P b) ->
    (forall b' b, ptr_in m' b' b -> Mem.valid_block m b \/ target sg vargs b')
    /\ (forall b o, v = Vptr b o -> Mem.valid_block m b)
    /\ (forall b' b x, Nu b' x -> ptr_at m' b' b x -> Mem.valid_block m b).

Lemma called_nothing: forall ge T P Nu fd sg vargs m,
  well_called ge T P Nu fd sg vargs m -> well_called ge nothing P Nu fd sg vargs m.
Proof.
  intros * W. constructor; try (apply W; fail).
- intros b' b I. destruct (co_memory _ _ _ _ _ _ _ _ W _ _ I) as (X & Y & _).
  split; [auto | split; [auto | intros []]].
- intros b [].
- intros id b X. destruct (co_globals _ _ _ _ _ _ _ _ W _ _ X) as (Y & _ & Z).
  split; [auto | split; [intros [] | auto]].
- intros n SO. destruct (co_target _ _ _ _ _ _ _ _ W _ SO) as [Q | (b & o & targs & tres & cc & ty & a & N & _ & Q)]; [left; exact Q | right].
  exists b, o, targs, tres, cc, ty, a. split; [exact N | ]. split; [right; split; [intros [] | intros c []] | exact Q].
- intros b' b x _ _ [].
- intros. split; [intros [] | eapply (co_number _ _ _ _ _ _ _ _ W); eauto].
Qed.

(** The functions [pk] of the program that do. *)

Definition packs (pk: ident -> bool) (sp: spec) (p: program) : Prop :=
  forall id sg b fd, pk id = true -> sp!id = Some sg ->
    Genv.find_symbol (globalenv p) id = Some b ->
    Genv.find_funct_ptr (globalenv p) b = Some fd ->
    fills_only (globalenv p) fd sg.

(** The primitives of [p] respect their signatures as far as pointers go. *)

Definition honest (sp: spec) (p: program) : Prop :=
  forall id sg b fd, sp!id = Some sg ->
    Genv.find_symbol (globalenv p) id = Some b ->
    Genv.find_funct_ptr (globalenv p) b = Some fd ->
    honest_function (globalenv p) fd sg.

(** ** What the checker guarantees about the real state *)

(** At most one handle is a root of [a]. *)

Definition unique (E: penv) (a: expr) : Prop :=
  forall q h, In q (roots false a) -> lookup E q = Some h -> handle_of E a = Some h.

Definition tight (ce: composite_env) (sp: spec) (hid: ident -> bool) (e: env) (E: penv) (s: statement) : Prop :=
  open hid (shown (number_place ce) sp e s)
  /\ forallb regular (exprs_of s) = true
  /\ match s with
     | Sset _ a | Sreturn (Some a) => unique E a
     | Sassign a1 a2 =>
         unique E a2
         /\ (forall h, stored_handle E a1 a2 = Some h -> exists id,
               var_base a1 = Some (PVar id) /\ (hid id = true \/ unfollowed hid E a2 = true) /\ e!id <> None
               /\ (overwrites ce a1 = true
                   \/ lookup E (PVar id) = None \/ lookup E (PVar id) = Some h))
         /\ (copied (typeof a1) = true ->
               var_base a2 <> None \/ open hid (addrs false a2))
         /\ (stored_handle E a1 a2 <> None ->
               spares_numbers ce a1 a2 || negb (copied (typeof a1)) && number_value ce hid E a2
               || unfollowed hid E a2 = true)
     | Scall _ a al =>
         Forall (unique E) al
         /\ match callee sp e a with
            | Some sg =>
                names_function a = true /\ fits_result sg = true
                /\ number_args ce hid E a al = true
                /\ forall n, sig_out sg = Some n ->
                   no_variable al n = true \/
                   exists id, out_var e al n = Some id
                              /\ (hid id = true \/ sources_unfollowed hid E sg al = true)
                              /\ out_fits ce a al n = true
            | None => True
            end
     | _ => True
     end.

Lemma first_handle_in: forall E l q h, In q l -> lookup E q = Some h ->
  exists h', first_handle E l = Some h'.
Proof.
  induction l; simpl; intros q h I LK; [contradiction | ].
  destruct (lookup E a) eqn:X; eauto. destruct I as [-> | I]; [congruence | eauto].
Qed.

Lemma known_tracked: forall rh A Ea E q h,
  erel rh A Ea E -> lookup E q = Some h -> exists ha, lookup Ea q = Some ha.
Proof.
  intros * X LK. specialize (X q). unfold vrel in X.
  destruct (lookup Ea q); eauto. congruence.
Qed.

Lemma sure_unique: forall rh A Ea E a,
  erel rh A Ea E -> single Ea a = true -> sure Ea A a = true -> unique E a.
Proof.
  intros * X SG SU q h I LK.
  destruct (first_handle_in _ _ _ _ I LK) as (h' & F).
  unfold handle_of. rewrite F. f_equal.
  apply first_handle_some in F. destruct F as (q' & I' & LK').
  destruct (known_tracked _ _ _ _ _ _ X LK) as (ha & LA).
  destruct (known_tracked _ _ _ _ _ _ X LK') as (ha' & LA').
  unfold sure in SU.
  assert (F1: In q (filter (is_tracked Ea) (roots false a)))
    by (apply filter_In; split; auto; unfold is_tracked; rewrite LA; auto).
  assert (F2: In q' (filter (is_tracked Ea) (roots false a)))
    by (apply filter_In; split; auto; unfold is_tracked; rewrite LA'; auto).
  destruct (filter _ _) as [ | p0 l] eqn:FL; [contradiction | ].
  apply orb_true_iff in SU. destruct SU as [SU | SU].
- rewrite forallb_forall in SU.
  assert (Y: forall x, In x (p0 :: l) -> x = p0).
  { intros x [-> | Z]; auto. apply SU in Z. apply proj_sumbool_true in Z. auto. }
  rewrite (Y _ F1) in LK. rewrite (Y _ F2) in LK'. congruence.
- unfold single in SG. rewrite forallb_forall in SG.
  assert (Y: forall x hx, In x (roots false a) -> lookup Ea x = Some hx ->
             handle_of Ea a = Some hx).
  { intros x hx Z1 Z2. apply SG in Z1. rewrite Z2 in Z1. unfold same_handle in Z1.
    destruct (handle_of Ea a); [ | discriminate].
    apply proj_sumbool_true in Z1. congruence. }
  assert (F0: In p0 (roots false a)).
  { assert (Z: In p0 (filter (is_tracked Ea) (roots false a))) by (rewrite FL; left; auto).
    apply filter_In in Z. tauto. }
  destruct (lookup Ea p0) as [h0 | ] eqn:L0; [ | discriminate].
  pose proof (Y _ _ F0 L0) as Z0. pose proof (Y _ _ I LA) as Z1. pose proof (Y _ _ I' LA') as Z2.
  assert (ha = h0) by congruence. assert (ha' = h0) by congruence. subst ha ha'.
  assert (US: usable A h0).
  { unfold usableb in SU. unfold usable. destruct ((handles (own A))!h0); [eauto | discriminate]. }
  pose proof (X q) as V. pose proof (X q') as V'. rewrite LA in V. rewrite LA' in V'.
  destruct V as [_ V]. destruct V' as [_ V']. specialize (V US). specialize (V' US). congruence.
Qed.

Lemma none_hidden_open: forall hid l, none_hidden hid l = true -> open hid l.
Proof.
  unfold none_hidden, open; intros hid l H id I. rewrite forallb_forall in H.
  apply H in I. apply negb_true_iff in I. auto.
Qed.

Lemma agree_shown: forall fits sp e e' s, agree e e' -> shown fits sp e s = shown fits sp e' s.
Proof.
  intros fits sp e e' s A. destruct s; auto. simpl. rewrite (agree_callee _ _ _ _ A). auto.
Qed.

Lemma agree_out_var: forall e e' al n, agree e e' -> out_var e al n = out_var e' al n.
Proof.
  intros e e' al n A. unfold out_var. destruct (nth_error al n) as [[] | ]; auto.
  destruct (var_base e0) as [[i | i] | ]; auto. specialize (A i).
  destruct (e!i), (e'!i); auto; exfalso; intuition discriminate.
Qed.

Ltac split_checks :=
  repeat match goal with
  | H: _ && _ = true |- _ => apply andb_true_iff in H; destruct H
  | H: guard _ _ _ = Pass |- _ => apply guard_pass in H; destruct H
  | H: check_after _ _ _ _ _ = Pass |- _ =>
      apply check_after_pass in H; destruct H as (?x & ?A' & ?ABS & H)
  end.

Lemma none_single: forall E a, handle_of E a = None -> single E a = true.
Proof.
  unfold single; intros E a HO. apply forallb_forall. intros q I.
  destruct (lookup E q) eqn:LK; auto. destruct (first_handle_in _ _ _ _ I LK) as (h' & X).
  unfold handle_of in HO. congruence.
Qed.

Lemma number_value_known: forall rh A Ea E ce hid a, erel rh A Ea E ->
  number_value ce hid Ea a = true -> number_value ce hid E a = true.
Proof.
  intros rh A Ea E ce hid a X.
  assert (L: forall a c c', (c = true -> c' = true) ->
    match handle_of Ea a with None => none_hidden hid (addrs false a) | Some _ => false end || c = true ->
    match handle_of E a with None => none_hidden hid (addrs false a) | Some _ => false end || c' = true).
  { intros a0 c c' CC N. apply orb_true_iff in N. apply orb_true_iff. destruct N as [N | N]; [left | auto].
    destruct (handle_of Ea a0) eqn:HO; [discriminate | ].
    pose proof (vrel_handle_of _ _ _ _ _ X (none_single _ _ HO)) as V. rewrite HO in V. simpl in V.
    rewrite V. exact N. }
  induction a; intros N; cbn [number_value] in N |- *; (eapply L; [ | exact N]); auto.
  intros Y. apply andb_true_iff in Y. apply andb_true_iff. tauto.
Qed.

Lemma unfollowed_known: forall rh A Ea E hid a, erel rh A Ea E ->
  unfollowed hid Ea a = true -> unfollowed hid E a = true.
Proof.
  unfold unfollowed; intros * X U. apply andb_true_iff in U. destruct U as [U1 U2].
  rewrite U1. simpl. rewrite forallb_forall in *. intros q I. specialize (U2 _ I).
  apply orb_true_iff in U2. apply orb_true_iff. destruct U2 as [U2 | U2]; auto. left.
  pose proof (X q) as V. unfold is_tracked in *. destruct (lookup Ea q); [discriminate | ].
  simpl in V. rewrite V. auto.
Qed.

Lemma sources_known: forall rh A Ea E hid sg al, erel rh A Ea E ->
  sources_unfollowed hid Ea sg al = true -> sources_unfollowed hid E sg al = true.
Proof.
  unfold sources_unfollowed; intros * X U. rewrite forallb_forall in *. intros j I. specialize (U _ I).
  destruct (comes_from sg j); auto. destruct (nth_error al j); auto. eapply unfollowed_known; eauto.
Qed.

Lemma number_args_known: forall rh A Ea E ce hid a al,
  erel rh A Ea E ->
  number_args ce hid Ea a al = true -> number_args ce hid E a al = true.
Proof.
  unfold number_args; intros * X N. destruct (typeof a); auto.
  rewrite forallb_forall in *. intros [ty x] I. specialize (N _ I). simpl in *.
  destruct ty; auto. cbn [number_arg fst snd] in *. eapply number_value_known; eauto.
Qed.

Lemma singles_fetched: forall E al, forallb (single_fetch E) al = true -> forallb (single E) al = true.
Proof. intros E al. rewrite !forallb_forall. auto using single_fetched. Qed.

Lemma exec_tight: forall J d q s K Kb Kc C Ea A E L e,
  exec J d q s K Kb Kc Ea A = Pass -> agree (local_env J) e -> stands_for C Ea A E L ->
  inner J = false -> tight (structures (by_pointer J)) (trusted J) (hidden J) e E s.
Proof.
  intros * CK AG (rh & rr & _ & X) IJ.
  assert (PP: forall s, passes_place J Ea A s = false) by (intros; unfold passes_place; rewrite IJ; reflexivity).
  assert (CO: contained (structures (by_pointer J)) (trusted J) (local_env J) (hidden J) Ea A s = true
              /\ exists a, a = Pass /\ a = match s with
                 | Sset _ a | Sreturn (Some a) => guard (single Ea a) (mk_error Leaks None Ea A) Pass
                 | Sassign a1 a2 => guard (single Ea a2 && store_ok (structures (by_pointer J)) Ea (local_env J) a1 a2)
                                          (mk_error Leaks None Ea A) Pass
                 | Scall _ _ al => guard (forallb (single Ea) al) (mk_error Leaks None Ea A) Pass
                 | _ => Pass end).
  { destruct s; simpl in CK; apply guard_pass in CK; destruct CK as [CO CK];
    try rewrite PP, orb_false_r in CO; split; auto;
    try (exists Pass; split; auto; fail).
    - split_checks. eexists; split; [ | reflexivity].
      repeat match goal with Y: _ = true |- _ => rewrite Y; clear Y end. auto.
    - split_checks. eexists; split; [ | reflexivity].
      match goal with Y: single_fetch _ _ = true |- _ => rewrite (single_fetched _ _ Y) end. auto.
    - destruct (callee (trusted J) (local_env J) e0);
        [ | destruct (callee (claims J) _ _);
            [ | destruct (through e0); [ | discriminate]; destruct (by_pointer J _)]];
      try discriminate; split_checks; (eexists; split; [ | reflexivity]);
      match goal with Y: forallb (single_fetch _) _ = true |- _ => rewrite (singles_fetched _ _ Y) end; auto.
    - destruct o; [ | exists Pass; auto]. split_checks. eexists; split; [ | reflexivity].
      match goal with Y: single_fetch _ _ = true |- _ => rewrite (single_fetched _ _ Y) end. auto. }
  clear CK. destruct CO as [CO (z & -> & CK)]. symmetry in CK.
  unfold contained in CO. apply andb_true_iff in CO. destruct CO as [CO CS].
  apply andb_true_iff in CO. destruct CO as [NH RG].
  apply none_hidden_open in NH. rewrite (agree_shown _ _ _ _ _ AG) in NH.
  unfold tight. split; [exact NH | split; [exact RG | ]].
  destruct s; auto.
- (* assign *)
  split_checks.
  match goal with Y: store_ok _ _ _ _ _ = true |- _ => rename Y into SO end.
  match goal with Y: store_hidden _ _ _ _ _ _ = true |- _ => rename Y into SH end.
  split; [ | split; [ | split]].
  + eapply sure_unique; eauto.
  + intros h HO.
    match goal with Y: single _ _ = true |- _ =>
      pose proof (vrel_stored _ _ _ _ e0 _ X Y) as V end.
    destruct (stored_handle Ea e0 e1) as [ha | ] eqn:HA; [ | simpl in V; congruence].
    pose proof SO as SO'. unfold store_ok in SO'. rewrite HA in SO'.
    apply andb_true_iff in SO'. destruct SO' as [LB _]. unfold local_base in LB.
    unfold store_hidden in SH. rewrite HA in SH.
    destruct (var_base e0) as [[id | id] | ] eqn:VB; try discriminate.
    apply andb_true_iff in SH. destruct SH as [HI SH].
    exists id; split; auto. split.
    { apply orb_true_iff in HI. destruct HI as [HI | HI]; [left; auto | right; eapply unfollowed_known; eauto]. }
    split.
    { intro Z. apply AG in Z. unfold is_local in LB. rewrite Z in LB. discriminate. }
    destruct (store_ok_fields _ _ _ _ _ _ _ SO HA VB) as [Z | Z]; auto.
    rewrite <- orb_assoc in SH. apply orb_true_iff in SH. destruct SH as [SH | SH']; auto. right.
    pose proof (X (PVar id)) as W. destruct Z as [Z | Z]; rewrite Z in W.
    { left. exact W. }
    right. unfold is_tracked in SH'. rewrite Z in SH'. simpl in SH'.
    assert (US: usable A ha).
    { unfold usableb in SH'. unfold usable. destruct ((handles (own A))!ha); [eauto | discriminate]. }
    destruct W as [_ W]. destruct V as [_ V]. rewrite (W US), <- (V US). auto.
  + intros CP. match goal with Z: negb _ || _ = true |- _ => rewrite CP in Z; simpl in Z; rename Z into Y end.
    unfold copy_ok in Y. destruct (var_base e1); [left; congruence | right].
    apply andb_true_iff in Y. apply none_hidden_open. tauto.
  + intros HE. destruct (stored_handle Ea e0 e1) eqn:HA.
    { match goal with Y: spares_numbers _ _ _ || _ || _ = true |- _ => apply orb_true_iff in Y; apply orb_true_iff;
        destruct Y as [Y | Y]; [left | right; eapply unfollowed_known; eauto];
        apply orb_true_iff in Y; apply orb_true_iff;
        destruct Y as [Y | Y]; [left; exact Y | right]; apply andb_true_iff in Y; apply andb_true_iff;
        destruct Y; split; auto; eapply number_value_known; eauto end. }
    match goal with Z: single _ _ = true |- _ =>
      pose proof (vrel_stored _ _ _ _ e0 _ X Z) as V end.
    rewrite HA in V. simpl in V. congruence.
- (* set *)
  split_checks. eapply sure_unique; eauto.
- (* call *)
  split_checks. split.
  + apply Forall_forall. intros a I.
    repeat match goal with Y: forallb _ _ = true |- _ => rewrite forallb_forall in Y end.
    eapply sure_unique; eauto.
  + rewrite <- (agree_callee _ _ _ _ AG).
    destruct (callee (trusted J) (local_env J) e0) as [sg | ]; auto. split_checks.
    split; auto. split; auto. split.
    { eapply number_args_known; eauto. }
    intros n SO. rewrite SO in *.
    destruct (no_variable l n) eqn:NV; [left; auto | right]. split_checks. simpl in *. split_checks.
    rewrite <- (agree_out_var _ _ _ _ AG).
    destruct (out_var (local_env J) l n) as [id | ]; [ | discriminate].
    match goal with Z: hidden J id || _ = true |- _ => apply orb_true_iff in Z; rename Z into HU end.
    exists id. split; auto. split; auto. destruct HU as [HU | HU]; [left; auto | right; eapply sources_known; eauto].
- destruct o; auto. split_checks. eapply sure_unique; eauto.
Qed.

Lemma good_tight: forall n sp cl p f s k e le m E fl al rs L,
  good n sp cl p (State f s k e le m, mk_ghost (Followed E) fl al rs, L) ->
  tight (prog_comp_env p) sp (hidden_of sp f) e E s.
Proof.
  intros * G. inv G.
- match goal with X: exec _ _ _ _ _ _ _ _ _ = Pass |- _ => eapply exec_tight in X; eauto; simpl; apply andb_false_r end.
- repeat split; auto. intros id [].
Qed.

(** What an assignment stores a handle in. This also holds in functions that are checked with [inner]. *)

Lemma good_stored: forall Base Inner n sp cl p f a1 a2 k e le m E fl al rs L h,
  good_in Base Inner n sp cl p (State f (Sassign a1 a2) k e le m, mk_ghost (Followed E) fl al rs, L) ->
  stored_handle E a1 a2 = Some h -> exists id, var_base a1 = Some (PVar id) /\ e!id <> None
    /\ (overwrites (prog_comp_env p) a1 = true \/ lookup E (PVar id) = None \/ lookup E (PVar id) = Some h).
Proof.
  intros * G HO. inv G.
  match goal with Y: exec _ _ _ _ _ _ _ _ _ = Pass |- _ => rename Y into CK end.
  match goal with Y: agree _ _ |- _ => rename Y into AG end.
  match goal with Y: stands_for _ _ _ _ _ |- _ => destruct Y as (rh & rr & _ & X) end.
  simpl in CK. apply guard_pass in CK. destruct CK as [CO CK].
  unfold passes_place in CO. rewrite andb_false_r, orb_false_r in CO.
  unfold contained in CO. apply andb_true_iff in CO. destruct CO as [_ CS].
  split_checks.
  match goal with Y: store_ok _ _ _ _ _ = true |- _ => rename Y into SO end.
  match goal with Y: store_hidden _ _ _ _ _ _ = true |- _ => rename Y into SH end.
  match goal with Y: single _ _ = true |- _ => pose proof (vrel_stored _ _ _ _ a1 _ X Y) as V end.
  destruct (stored_handle Ea a1 a2) as [ha | ] eqn:HA; [ | simpl in V; congruence].
  pose proof SO as SO'. unfold store_ok in SO'. rewrite HA in SO'.
  apply andb_true_iff in SO'. destruct SO' as [LB _]. unfold local_base in LB.
  unfold store_hidden in SH. rewrite HA in SH.
  destruct (var_base a1) as [[id | id] | ] eqn:VB; try discriminate.
  apply andb_true_iff in SH. destruct SH as [HI SH].
  exists id; split; auto. split.
  { intro Z. apply AG in Z. unfold is_local in LB. simpl in LB. rewrite Z in LB. discriminate. }
  destruct (store_ok_fields _ _ _ _ _ _ _ SO HA VB) as [Z | Z]; auto.
  rewrite <- orb_assoc in SH. apply orb_true_iff in SH. destruct SH as [SH | SH']; auto. right.
  pose proof (X (PVar id)) as W. destruct Z as [Z | Z]; rewrite Z in W.
  { left. exact W. }
  right. unfold is_tracked in SH'. rewrite Z in SH'. simpl in SH'.
  assert (US: usable A ha).
  { unfold usableb in SH'. unfold usable. destruct ((handles (own A))!ha); [eauto | discriminate]. }
  destruct W as [_ W]. destruct V as [_ V]. rewrite (W US), <- (V US). auto.
Qed.

(** ** The invariant *)

(** [homes b = Some (d, id, h)]: the block [b] is, or was, the variable [id] of a function
  at depth [d] in the call stack; [h] tells whether it may hold tracked pointers. *)

Record homes : Type := mk_homes {
  home_of :> block -> option (nat * ident * bool);
  places : block -> Z -> Prop    (**r the bytes that hold numbers *)
}.

Definition tracked (B: block -> option resource) (b: block) : Prop := B b <> None.
Definition private (H: homes) (b: block) : Prop := exists d id, H b = Some (d, id, true).

(** The block [b] is a variable of a running function. *)

Inductive running : cont -> block -> Prop :=
  | running_here: forall optid f e le k id b ty,
      e!id = Some (b, ty) -> running (Kcall optid f e le k) b
  | running_below: forall optid f e le k b,
      running (call_cont k) b -> running (Kcall optid f e le k) b.

Definition gone (m: mem) (b: block) : Prop := forall x, ~ Mem.perm m b x Max Nonempty.

Section INVARIANT.

Variable sp: spec.
Variable ge: genv.

(** Facts about all blocks. [K] is the call stack. *)

Record world (B: block -> option resource) (H: homes) (m: mem) (K: cont) : Prop := {
  w_memory: confined (tracked B) (private H) m;
  w_tracked: forall b, tracked B b -> Mem.valid_block m b /\ H b = None;
  w_homes: forall b, H b <> None -> Mem.valid_block m b /\ (running K b \/ gone m b);
  w_globals: forall id b, Genv.find_symbol ge id = Some b ->
    B b = None /\ H b = None /\ Mem.valid_block m b;
  w_numbers: numbers_clean (tracked B) (places H) m;
  w_places: forall b x, places H b x -> private H b
}.

(** The ghost handle [oh] of the value [v] is right. *)

Definition value_ok (L: ledger) (B: block -> option resource) (H: homes) (m: mem)
                    (v: val) (oh: option handle) : Prop :=
  forall b o, v = Vptr b o ->
    Mem.valid_block m b /\ ~ private H b
    /\ forall r, B b = Some r -> exists h, oh = Some h /\ has L h r.

(** The same for the variables of a function at depth [d]. *)

Record frame_ok (L: ledger) (B: block -> option resource) (H: homes) (m: mem)
                (d: nat) (f: function) (e: env) (le: temp_env) (E: penv) : Prop := {
  f_temps: forall id v, le!id = Some v -> value_ok L B H m v (ptemps E)!id;
  f_vars: forall id b ty, e!id = Some (b, ty) ->
    H b = Some (d, id, hidden_of sp f id)
    /\ (forall x, Mem.perm m b x Max Nonempty -> 0 <= x < sizeof ge ty)
    /\ forall b' r, ptr_in m b b' -> B b' = Some r ->
        exists h, (pvars E)!id = Some h /\ has L h r;
  f_places: forall id b ty x, e!id = Some (b, ty) ->
    (places H b x <-> hidden_of sp f id = true /\ numeric ge ty x)
}.

Inductive frames (L: ledger) (B: block -> option resource) (H: homes) (m: mem) :
    cont -> list frame -> Prop :=
  | frames_nil: frames L B H m Kstop nil
  | frames_cons: forall optid f e le k E fl,
      frame_ok L B H m (length fl) f e le E ->
      frames L B H m (call_cont k) fl ->
      frames L B H m (Kcall optid f e le k) (Followed E :: fl).

(** *** Frames that a step does not touch *)

Record unchanged (B: block -> option resource) (H: homes) (m: mem)
                 (B': block -> option resource) (H': homes) (m': mem) : Prop := {
  u_valid: forall b, Mem.valid_block m b ->
    Mem.valid_block m' b /\ B' b = B b /\ H' b = H b;
  u_perm: forall b x q, Mem.valid_block m b ->
    Mem.perm m' b x Max q -> Mem.perm m b x Max q;
  u_places: forall b x, Mem.valid_block m b -> (places H' b x <-> places H b x)
}.

Lemma value_moves: forall L B H m L' B' H' m' v oh,
  value_ok L B H m v oh -> moves L L' -> unchanged B H m B' H' m' ->
  value_ok L' B' H' m' v oh.
Proof.
  intros * V KP U b o E. destruct (V b o E) as (V1 & V2 & V3).
  destruct (u_valid _ _ _ _ _ _ U b V1) as (U1 & U2 & U3).
  split; auto. split.
- intros (d & id & X). apply V2. exists d, id. congruence.
- intros r X. rewrite U2 in X. destruct (V3 r X) as (h & Y & Z). eauto using has_moves.
Qed.

Lemma frame_moves: forall K L B H m L' B' H' m' d f e le E,
  world B H m K -> frame_ok L B H m d f e le E -> moves L L' -> unchanged B H m B' H' m' ->
  (forall id b ty b' r, e!id = Some (b, ty) -> ptr_in m' b b' -> B' b' = Some r -> ptr_in m b b') ->
  frame_ok L' B' H' m' d f e le E.
Proof.
  intros * W F KP U S. constructor.
- intros id v X. eapply value_moves; eauto. eapply f_temps; eauto.
- intros id b ty X. destruct (f_vars _ _ _ _ _ _ _ _ _ F _ _ _ X) as (F1 & F2 & F3).
  assert (V: Mem.valid_block m b) by (eapply w_homes; eauto; congruence).
  destruct (u_valid _ _ _ _ _ _ U b V) as (U1 & U2 & U3).
  split; [congruence | split].
  + intros x P. apply F2. eapply u_perm; eauto.
  + intros b' r P T. pose proof (S _ _ _ _ _ X P T) as P0.
    destruct (w_memory _ _ _ _ W _ _ P0) as (V' & _).
    destruct (u_valid _ _ _ _ _ _ U b' V') as (_ & U2' & _). rewrite U2' in T.
    destruct (F3 _ _ P0 T) as (h & Y & Z). eauto using has_moves.
- intros id b ty x X. destruct (f_vars _ _ _ _ _ _ _ _ _ F _ _ _ X) as (F1 & _).
  rewrite (u_places _ _ _ _ _ _ U) by (eapply w_homes; eauto; congruence). eapply f_places; eauto.
Qed.

Lemma frames_move: forall K0 L B H m L' B' H' m' K fl,
  frames L B H m K fl ->
  world B H m K0 -> moves L L' -> unchanged B H m B' H' m' ->
  (forall b d id h b' r, H b = Some (d, id, h) -> (d < length fl)%nat ->
     ptr_in m' b b' -> B' b' = Some r -> ptr_in m b b') ->
  frames L' B' H' m' K fl.
Proof.
  intros * F W KP U. induction F; intros S; constructor.
- eapply frame_moves; eauto. intros. eapply S; eauto. eapply f_vars; eauto. simpl; lia.
- apply IHF. intros. eapply S; eauto. simpl; lia.
Qed.

Lemma running_cont: forall optid f e le k optid' le' k' b,
  running (Kcall optid f e le k) b -> call_cont k' = call_cont k ->
  running (Kcall optid' f e le' k') b.
Proof.
  intros * R E. inv R; [eapply running_here; eauto | apply running_below; congruence].
Qed.

(** ** Evaluation in a followed function *)

(** What [fetch] gives is good too: a value that was read from memory does not point to a tracked resource. *)

Lemma fetched_value: forall L0 E a L o L' B H m v, fetch E a L = Ok (o, L') ->
  value_ok L0 B H m v (handle_of E a) -> value_ok L0 B H m v o.
Proof.
  unfold fetch; intros * F V. destruct (read_from false a) as [x | ] eqn:R; [ | inv F; exact V].
  intros b ofs P. destruct (V _ _ P) as (X & Y & Z). split; auto. split; auto. intros r T.
  destruct (Z _ T) as (h & Q & _). unfold handle_of in Q. rewrite (read_from_roots _ _ _ R) in Q. discriminate.
Qed.

Lemma fetched_values: forall L0 E B H m al L hl L' n vl, fetch_all E al L = Ok (hl, L') ->
  Forall2 (value_ok L0 B H m) vl (firstn n (map (handle_of E) al)) -> Forall2 (value_ok L0 B H m) vl (firstn n hl).
Proof.
  induction al; simpl; unfold bind, ret; intros L hl L' n vl F V; [inv F; exact V | ].
  destruct (fetch E a L) as [[h L1] | ] eqn:F1; [ | discriminate].
  destruct (fetch_all E al L1) as [[hl1 L2] | ] eqn:F2; [ | discriminate]. inv F.
  destruct n; [exact V | ]. simpl in V |- *. inv V.
  constructor; eauto using fetched_value.
Qed.

(** A value that has a handle keeps it. *)

Lemma fetched_keeps: forall E a L o L' h, fetch E a L = Ok (o, L') -> handle_of E a = Some h -> o = Some h.
Proof.
  unfold fetch; intros * F HO. destruct (read_from false a) as [x | ] eqn:R; [ | inv F; exact HO].
  unfold handle_of in HO. rewrite (read_from_roots _ _ _ R) in HO. discriminate.
Qed.

Lemma fetched_args: forall E al L hl L', fetch_all E al L = Ok (hl, L') ->
  forall i h, nth_error (map (handle_of E) al) i = Some (Some h) -> nth_error hl i = Some (Some h).
Proof.
  induction al; simpl; unfold bind, ret; intros L hl L' F i h N; [destruct i; discriminate | ].
  destruct (fetch E a L) as [[o L1] | ] eqn:F1; [ | discriminate].
  destruct (fetch_all E al L1) as [[hl1 L2] | ] eqn:F2; [ | discriminate]. inv F.
  destruct i; simpl in *; [ | eauto]. f_equal. eapply fetched_keeps; eauto. congruence.
Qed.

Lemma steady_fetch: forall E a, steady (fetch E a).
Proof. intros. unfold fetch. destruct (read_from false a); [apply steady_derive | apply steady_ret]. Qed.

Lemma steady_fetch_all: forall E al, steady (fetch_all E al).
Proof. induction al; simpl; auto using steady_ret, steady_bind, steady_fetch. Qed.

Lemma fading_fetch: forall E a, fading (fetch E a).
Proof. intros. unfold fetch. destruct (read_from false a); [apply fading_derive | apply fading_ret]. Qed.

Lemma fading_fetch_all: forall E al, fading (fetch_all E al).
Proof. induction al; simpl; auto using fading_ret, fading_bind, fading_fetch. Qed.

Lemma moves_trans: forall L1 L2 L3, moves L1 L2 -> moves L2 L3 -> moves L1 L3.
Proof. intros * [X1 Y1] [X2 Y2]. split; [eapply keeps_trans | eapply fades_trans]; eauto. Qed.

(** The state after [fetch_all]. *)

Lemma fetched_moves: forall E al L hl L', fetch_all E al L = Ok (hl, L') -> moves L L' /\ (inv L -> inv L').
Proof.
  intros * F. split; [split; [eapply steady_fetch_all | eapply fading_fetch_all]; eauto | ].
  intros I. pose proof (safe_fetch_all E al L I) as X. rewrite F in X. exact X.
Qed.

Lemma root_whole: forall e le m r l o, root_ok ge r = true -> (exists id ty, r = Evar id ty) ->
  eval_lvalue ge e le m r l o Full ->
  o = Ptrofs.zero /\ Ptrofs.unsigned o + sizeof ge (typeof r) <= Ptrofs.max_unsigned.
Proof.
  intros e le m r l o RO (id & ty & ->) EL. unfold root_ok in RO. apply Z.leb_le in RO.
  assert (o = Ptrofs.zero) by (inv EL; auto). subst. rewrite Ptrofs.unsigned_zero. split; auto.
Qed.

Section EVAL.

Variables (L: ledger) (B: block -> option resource) (H: homes) (m: mem) (K: cont).
Variables (d: nat) (f: function) (e: env) (le: temp_env) (E: penv).
Hypothesis W: world B H m K.
Hypothesis F: frame_ok L B H m d f e le E.

Let hid := hidden_of sp f.
Let T := tracked B.
Let P := private H.

Lemma temps_public: forall id b o, le!id = Some (Vptr b o) -> ~ P b.
Proof. intros. eapply f_temps in H0; eauto. destruct (H0 _ _ eq_refl) as (_ & X & _). exact X. Qed.

Lemma vars_private: forall id b ty, e!id = Some (b, ty) -> ~ T b /\ (P b <-> hid id = true).
Proof.
  intros. destruct (f_vars _ _ _ _ _ _ _ _ _ F _ _ _ H0) as (X & _). split.
- intros Y. apply (w_tracked _ _ _ _ W) in Y. destruct Y; congruence.
- unfold P, private, hid. split.
  + intros (d' & id' & Y). congruence.
  + intros Y. rewrite Y in X. eauto.
Qed.

Lemma globals_public: forall id b, Genv.find_symbol ge id = Some b -> ~ T b /\ ~ P b.
Proof.
  intros. destruct (w_globals _ _ _ _ W _ _ H0) as (X & Y & _). unfold T, P, tracked, private.
  split; [congruence | intros (d' & id' & Z); congruence].
Qed.

(** Where the numbers of a variable are, seen from one of its parts. *)

Lemma place_numbers: forall a loc ofs bf, number_place ge a = true -> eval_lvalue ge e le m a loc ofs bf ->
  private H loc -> Ptrofs.unsigned ofs + sizeof ge (typeof a) <= Ptrofs.max_unsigned
  /\ forall x, number ge (typeof a) x -> places H loc (Ptrofs.unsigned ofs + x).
Proof.
  unfold number_place; intros a loc ofs bf NP LV PV.
  destruct (path ge a) as [[[r1 d1] ex1] | ] eqn:P1; [ | discriminate].
  destruct r1; try discriminate NP. destruct ex1; [ | discriminate NP].
  destruct (path_eval _ _ _ _ _ _ _ _ LV _ _ _ P1) as (_ & o1 & L1 & OE).
  assert (RO: root_ok ge (Evar i t) = true) by (destruct (path_root _ _ _ _ _ P1) as [[X _] | [X _]]; exact X).
  destruct (root_whole _ _ _ _ _ _ RO ltac:(eauto) L1) as (-> & B1). specialize (OE B1).
  rewrite Ptrofs.unsigned_zero in OE, B1. simpl in OE, B1. rewrite OE.
  destruct (path_range _ _ _ _ _ P1) as (R1 & R2). simpl in R2. split; [lia | ].
  intros x X. inv L1.
- eapply f_places; eauto. split.
  { match goal with X: e!i = Some _ |- _ => destruct (f_vars _ _ _ _ _ _ _ _ _ F _ _ _ X) as (HV & _) end.
    destruct PV as (d' & i' & PV). congruence. }
  split; auto. eapply (path_number _ _ _ _ _ _ P1 eq_refl). eauto.
- match goal with X: Genv.find_symbol _ _ = Some _ |- _ => destruct (w_globals _ _ _ _ W _ _ X) as (_ & HG & _) end.
  destruct PV as (d' & i' & PV). congruence.
Qed.

Lemma places_numbers: forall a loc ofs bf b, eval_lvalue ge e le m a loc ofs bf -> number_place ge a = true ->
  is_long (typeof a) = true -> P loc -> ptr_at m loc b (Ptrofs.unsigned ofs) -> ~ T b.
Proof.
  intros a loc ofs bf b LV N LG PL PA TB. destruct (place_numbers _ _ _ _ N LV PL) as (_ & Q).
  eapply (w_numbers _ _ _ _ W); [ | exact PA | exact TB].
  rewrite <- (Z.add_0_r (Ptrofs.unsigned ofs)). apply Q. destruct (typeof a) as [ | | s a' | | | | | | ]; try discriminate LG.
  apply number_long. change (sizeof ge (Tlong s a')) with 8. lia.
Qed.

Definition origin := eval_origin ge e le m T P hid (w_memory _ _ _ _ W)
  temps_public vars_private globals_public places_numbers.

Lemma eval_valid:
  (forall a v, eval_expr ge e le m a v -> forall b o, v = Vptr b o -> Mem.valid_block m b)
  /\ (forall a b o bf, eval_lvalue ge e le m a b o bf -> Mem.valid_block m b).
Proof.
  apply eval_expr_lvalue_ind; intros; try discriminate; subst; eauto.
- eapply f_temps in H0; eauto. destruct (H0 _ _ eq_refl); auto.
- inv H2; auto.
- exfalso; eapply unary_ptr; eauto.
- apply (fun x => binary_ptr _ _ _ _ _ _ _ _ _ (or_introl x)) in H4. destruct H4 as [(o1 & ->) | (o2 & ->)]; eauto.
- apply cast_ptr in H2. eauto.
- inv H2; auto.
  + match goal with X: Mem.loadv _ _ _ = _ |- _ =>
      apply loadv_load in X; apply load_ptr in X; eapply w_memory in X; eauto; tauto end.
  + match goal with X: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv X end.
- apply (fun x => binary_ptr ge _ _ _ _ _ m _ _ (or_intror x)) in H5. destruct H5 as [(o1 & ->) | (o2 & ->)]; eauto.
- destruct (H1 _ _ eq_refl) as (id & G). eapply w_globals; eauto.
- eapply w_homes; eauto. eapply f_vars in H0; eauto. destruct H0; congruence.
- eapply w_globals; eauto.
Qed.

(** What a variable holds has a handle. *)

Lemma holds_handle: forall q b r, holds e le m q b -> B b = Some r ->
  exists h, lookup E q = Some h /\ has L h r.
Proof.
  intros [id | id] b r HB X; simpl in *.
- destruct HB as (o & Y). eapply f_temps in Y; eauto. destruct (Y _ _ eq_refl) as (_ & _ & Z); auto.
- destruct HB as (b' & ty & Y & Z). eapply f_vars in Y; eauto. destruct Y as (_ & _ & Y); eauto.
Qed.

Lemma roots_handle: forall a b r, unique E a -> from_roots e le m T (roots false a) b ->
  B b = Some r -> exists h, handle_of E a = Some h /\ has L h r.
Proof.
  intros a b r U R X. destruct R as (q & I & HB). unfold T, tracked; congruence.
  destruct (holds_handle _ _ _ HB X) as (h & LK & RS). eauto.
Qed.

Lemma eval_value: forall a v, eval_expr ge e le m a v -> open hid (derefs (number_place ge) a) ->
  unique E a -> open hid (addrs false a) -> value_ok L B H m v (handle_of E a).
Proof.
  intros a v EV O U OA b o ->.
  destruct (proj1 origin _ _ EV O _ _ eq_refl) as (R & A & _).
  split; [eapply (proj1 eval_valid); eauto | split].
- eapply open_not_hidden; eauto using vars_private.
- intros; eapply roots_handle; eauto.
Qed.

End EVAL.

End INVARIANT.
