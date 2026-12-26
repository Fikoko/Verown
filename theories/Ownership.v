(** * The ownership discipline

  This file defines the discipline on its own, with no reference to Clight.

  A _resource_ is something that must be released once. A _handle_ is a
  permission to a resource: it owns it, borrows it, or used to own it and has
  given it away. Copying a pointer in C does not create a handle; both copies
  stand for the same one.

  A program's behavior is seen as a sequence of ownership events. The monitor
  [ostep] processes them one by one and stops at the first violation. The
  theorems at the end check the monitor against properties stated directly on
  event sequences, so that its definition does not have to be taken on trust. *)

From compcert Require Import Coqlib Maps.

Definition resource := positive.
Definition handle := positive.

(** ** Events *)

(** Each event names both the handle and the resource it refers to. *)

Inductive event : Type :=
  | EAcquire (h: handle) (r: resource)      (**r new resource [r], owned by [h] *)
  | EMove (h h': handle) (r: resource)      (**r ownership goes from [h] to [h'] *)
  | EBorrow (h h': handle) (r: resource)    (**r [h'] borrows [r] through [h] *)
  | EUse (h: handle) (r: resource)          (**r [r] is used through [h] *)
  | EDrop (h: handle) (r: resource)         (**r [r] is released through [h] *)
  | EPrune (h: handle) (r: resource).       (**r parts of [r] may be released through [h] *)

(** ** Monitor state *)

Inductive status : Type :=
  | Owner (r: resource)
  | Borrower (r: resource)
  | Lent (r: resource)      (**r a borrower that may prune: for the checker only, the monitor makes none *)
  | Moved (r: resource).

Definition status_resource (s: status) : resource :=
  match s with Owner r => r | Borrower r => r | Lent r => r | Moved r => r end.

Record ostate : Type := mk_ostate {
  handles : PTree.t status;
  live : PTree.t bool       (**r [Some true]: live; [Some false]: dropped *)
}.

Definition ostate_init : ostate := mk_ostate (PTree.empty _) (PTree.empty _).

(** ** Violations *)

Inductive violation : Type :=
  | UseAfterMove (h: handle)
  | UseAfterDrop (h: handle)      (**r includes use of a dead borrow *)
  | MoveAfterMove (h: handle)
  | MoveAfterDrop (h: handle)
  | MoveOfBorrow (h: handle)
  | DropAfterMove (h: handle)
  | DoubleDrop (h: handle)
  | DropOfBorrow (h: handle)
  | PruneOfBorrow (h: handle)     (**r only found by the checker *)
  | Malformed.                    (**r not a program error: a bad event *)

Inductive outcome (A: Type) : Type :=
  | Ok (a: A)
  | Bad (v: violation).
Arguments Ok {A}.
Arguments Bad {A}.

(** ** The monitor *)

Definition is_live (st: ostate) (r: resource) : bool :=
  match (live st)!r with Some b => b | None => false end.

Definition is_fresh (st: ostate) (h: handle) : bool :=
  match (handles st)!h with None => true | Some _ => false end.

Definition set_handle (h: handle) (s: status) (st: ostate) : ostate :=
  mk_ostate (PTree.set h s (handles st)) (live st).

Definition set_live (r: resource) (b: bool) (st: ostate) : ostate :=
  mk_ostate (handles st) (PTree.set r b (live st)).

(** After parts of [r] may have been released, only [h] and the owner are good for anything. Other borrows may lead to such a part. *)

Definition cut (h: handle) (r: resource) (h': handle) (s: status) : status :=
  match s with Borrower r' => if peq r' r && negb (peq h' h) then Moved r else s | _ => s end.

Definition prune_handles (h: handle) (r: resource) (st: ostate) : ostate :=
  mk_ostate (PTree.map (cut h r) (handles st)) (live st).

Definition ostep (st: ostate) (ev: event) : outcome ostate :=
  match ev with
  | EAcquire h r =>
      match (live st)!r with
      | None =>
          if is_fresh st h
          then Ok (set_handle h (Owner r) (set_live r true st))
          else Bad Malformed
      | Some _ => Bad Malformed
      end
  | EMove h h' r =>
      match (handles st)!h with
      | Some (Owner r') =>
          if negb (peq r r' && is_fresh st h') then Bad Malformed
          else if is_live st r
          then Ok (set_handle h' (Owner r) (set_handle h (Moved r) st))
          else Bad (MoveAfterDrop h)
      | Some (Borrower _ | Lent _) => Bad (MoveOfBorrow h)
      | Some (Moved _) => Bad (MoveAfterMove h)
      | None => Bad Malformed
      end
  | EBorrow h h' r =>
      match (handles st)!h with
      | Some (Moved _) => Bad (UseAfterMove h)
      | Some s =>
          if negb (peq r (status_resource s) && is_fresh st h') then Bad Malformed
          else if is_live st r
          then Ok (set_handle h' (Borrower r) st)
          else Bad (UseAfterDrop h)
      | None => Bad Malformed
      end
  | EUse h r =>
      match (handles st)!h with
      | Some (Moved _) => Bad (UseAfterMove h)
      | Some s =>
          if negb (peq r (status_resource s)) then Bad Malformed
          else if is_live st r then Ok st else Bad (UseAfterDrop h)
      | None => Bad Malformed
      end
  | EDrop h r =>
      match (handles st)!h with
      | Some (Owner r') =>
          if negb (peq r r') then Bad Malformed
          else if is_live st r then Ok (set_live r false st)
          else Bad (DoubleDrop h)
      | Some (Borrower _ | Lent _) => Bad (DropOfBorrow h)
      | Some (Moved _) => Bad (DropAfterMove h)
      | None => Bad Malformed
      end
  | EPrune h r =>
      match (handles st)!h with
      | Some (Moved _) => Bad (UseAfterMove h)
      | Some s =>
          if negb (peq r (status_resource s)) then Bad Malformed
          else if is_live st r then Ok (prune_handles h r st) else Bad (UseAfterDrop h)
      | None => Bad Malformed
      end
  end.

Fixpoint run (st: ostate) (tr: list event) : outcome ostate :=
  match tr with
  | nil => Ok st
  | ev :: tr' =>
      match ostep st ev with Ok st' => run st' tr' | Bad v => Bad v end
  end.

Lemma run_app: forall tr1 tr2 st,
  run st (tr1 ++ tr2) =
  match run st tr1 with Ok st' => run st' tr2 | Bad v => Bad v end.
Proof.
  induction tr1; simpl; intros. auto. destruct (ostep st a); auto.
Qed.

Lemma run_cons: forall ev tr st,
  run st (ev :: tr) = match ostep st ev with Ok st' => run st' tr | Bad v => Bad v end.
Proof. reflexivity. Qed.

(** ** What the monitor guarantees *)

(** The handle an event acts through, if any. *)

Definition source (ev: event) : option handle :=
  match ev with
  | EAcquire _ _ => None
  | EMove h _ _ | EBorrow h _ _ | EUse h _ | EDrop h _ | EPrune h _ => Some h
  end.

Definition event_resource (ev: event) : resource :=
  match ev with
  | EAcquire _ r | EMove _ _ r | EBorrow _ _ r | EUse _ r | EDrop _ r | EPrune _ r => r
  end.

(** Case analysis on a successful step. *)

Ltac step_inv H :=
  unfold ostep in H;
  repeat match type of H with
  | match ?x with _ => _ end = Ok _ =>
      let E := fresh "E" in destruct x eqn:E; try discriminate H
  end;
  try (inversion H; subst; clear H).

Lemma classic_prune: forall ev, (exists h r, ev = EPrune h r) \/ (forall h r, ev <> EPrune h r).
Proof. destruct ev; try (right; discriminate). left; eauto. Qed.

Lemma cut_moved: forall h r h' s x, cut h r h' s = Moved x -> status_resource s = x.
Proof. intros * E. destruct s; simpl in *; try congruence. destruct (_ && _) eqn:Q; [ | discriminate].
  apply andb_true_iff in Q. destruct Q as [Q _]. apply proj_sumbool_true in Q. congruence. Qed.

Lemma cut_resource: forall h r h' s, status_resource (cut h r h' s) = status_resource s.
Proof. intros. destruct s; simpl; auto. destruct (_ && _) eqn:Q; auto. apply andb_true_iff in Q. destruct Q as [Q _]. apply proj_sumbool_true in Q. auto. Qed.

Lemma cut_owner: forall h r h' s x, cut h r h' s = Owner x <-> s = Owner x.
Proof. intros. destruct s; simpl; try tauto. destruct (_ && _); split; discriminate. Qed.

(** A moved-from handle stays moved, and nothing can be done through it. *)

Lemma ostep_moved: forall st ev st' h r,
  ostep st ev = Ok st' -> (handles st)!h = Some (Moved r) ->
  (handles st')!h = Some (Moved r) /\ source ev <> Some h.
Proof.
  intros st ev st' h r S M.
  destruct (classic_prune ev) as [(h0 & r0 & ->) | NP].
  { step_inv S; (split; [simpl; rewrite PTree.gmap, M; reflexivity | simpl; congruence]). }
  destruct ev; try (exfalso; eapply NP; reflexivity); step_inv S; unfold set_handle, set_live, is_fresh in *; simpl in *;
  repeat match goal with
  | H: negb _ = false |- _ => apply negb_false_iff in H
  | H: _ && _ = true |- _ => apply andb_true_iff in H; destruct H
  end;
  split; try congruence; rewrite ?PTree.gsspec;
  repeat destruct peq; subst; auto; try congruence;
  rewrite M in *; discriminate.
Qed.

Lemma run_moved: forall tr st st' h r ev,
  run st tr = Ok st' -> (handles st)!h = Some (Moved r) ->
  In ev tr -> source ev <> Some h.
Proof.
  induction tr; simpl; intros st st' h r ev R M I. contradiction.
  destruct (ostep st a) eqn:S; try discriminate.
  destruct (ostep_moved _ _ _ _ _ S M) as [M' N].
  destruct I as [<- | I]; eauto.
Qed.

(** A dropped resource stays dropped, and no event refers to it again. *)

Lemma ostep_dropped: forall st ev st' r,
  ostep st ev = Ok st' -> (live st)!r = Some false ->
  (live st')!r = Some false /\ event_resource ev <> r.
Proof.
  intros st ev st' r S D.
  destruct ev; step_inv S; unfold set_handle, set_live, is_live in *; simpl in *;
  split; rewrite ?PTree.gsspec; try destruct peq; subst; auto; try congruence;
  first [ destruct peq; auto; fail | intro; subst; rewrite D in E2; discriminate E2 ].
Qed.

Lemma run_dropped: forall tr st st' r ev,
  run st tr = Ok st' -> (live st)!r = Some false ->
  In ev tr -> event_resource ev <> r.
Proof.
  induction tr; simpl; intros st st' r ev R D I. contradiction.
  destruct (ostep st a) eqn:S; try discriminate.
  destruct (ostep_dropped _ _ _ _ S D) as [D' N].
  destruct I as [<- | I]; eauto.
Qed.

(** *** Main properties

  All three are about a sequence that the monitor accepts from the initial
  state. None of them mentions the monitor's internal state. *)

(** Once ownership has moved out of [h], nothing is done through [h]. *)

Theorem no_use_after_move: forall tr1 h h' r tr2 st ev,
  run ostate_init (tr1 ++ EMove h h' r :: tr2) = Ok st ->
  In ev tr2 -> source ev <> Some h.
Proof.
  intros tr1 h h' r tr2 st ev R I. rewrite run_app in R.
  destruct (run ostate_init tr1) as [st1 | ]; try discriminate.
  rewrite run_cons in R. destruct (ostep st1 (EMove h h' r)) as [st2 | ] eqn:S; try discriminate.
  assert (M: (handles st2)!h = Some (Moved r)).
  { step_inv S. apply negb_false_iff in E1. apply andb_true_iff in E1. destruct E1 as [_ F].
    unfold is_fresh in F. simpl. rewrite PTree.gso, PTree.gss; auto.
    intro; subst h'. rewrite E in F. discriminate. }
  eapply run_moved; eauto.
Qed.

(** Once [r] has been dropped, no event refers to it: it is not dropped again,
  not used through its former owner, and not used through any borrow. *)

Theorem nothing_after_drop: forall tr1 h r tr2 st ev,
  run ostate_init (tr1 ++ EDrop h r :: tr2) = Ok st ->
  In ev tr2 -> event_resource ev <> r.
Proof.
  intros tr1 h r tr2 st ev R I. rewrite run_app in R.
  destruct (run ostate_init tr1) as [st1 | ]; try discriminate.
  rewrite run_cons in R. destruct (ostep st1 (EDrop h r)) as [st2 | ] eqn:S; try discriminate.
  assert (D: (live st2)!r = Some false).
  { step_inv S. simpl. apply PTree.gss. }
  eapply run_dropped; eauto.
Qed.

Corollary no_double_drop: forall tr1 h r tr2 st h',
  run ostate_init (tr1 ++ EDrop h r :: tr2) = Ok st -> ~ In (EDrop h' r) tr2.
Proof.
  intros; intro I. eapply nothing_after_drop in I; eauto.
Qed.

Corollary no_dead_borrow: forall tr1 h r tr2 st h',
  run ostate_init (tr1 ++ EDrop h r :: tr2) = Ok st -> ~ In (EUse h' r) tr2.
Proof.
  intros; intro I. eapply nothing_after_drop in I; eauto.
Qed.

(** After [r] was pruned through [h], nothing is done through another handle that was borrowed from [r] before. *)

Lemma ostep_borrower: forall st ev st' h r,
  ostep st ev = Ok st' -> (handles st)!h = Some (Borrower r) ->
  (handles st')!h = Some (Borrower r) \/ (handles st')!h = Some (Moved r).
Proof.
  intros * S B. destruct ev; step_inv S; unfold set_handle, set_live, is_fresh in *; simpl in *;
  repeat match goal with
  | H: negb _ = false |- _ => apply negb_false_iff in H
  | H: _ && _ = true |- _ => apply andb_true_iff in H; destruct H
  end; auto;
  try (rewrite PTree.gmap, B; simpl; destruct (_ && _) eqn:Q; auto;
       apply andb_true_iff in Q; destruct Q as [Q _]; apply proj_sumbool_true in Q; subst; auto; fail);
  rewrite ?PTree.gsspec; repeat destruct peq; subst; auto; rewrite B in *; discriminate.
Qed.

Lemma run_borrower: forall tr st st' h r, run st tr = Ok st' ->
  (handles st)!h = Some (Borrower r) \/ (handles st)!h = Some (Moved r) ->
  (handles st')!h = Some (Borrower r) \/ (handles st')!h = Some (Moved r).
Proof.
  induction tr as [ | ev tr IH]; simpl; intros * R B. { inv R; auto. }
  destruct (ostep st ev) as [st1 | ] eqn:S; [ | discriminate]. eapply IH; eauto.
  destruct B as [B | B]; [eapply ostep_borrower; eauto | right; eapply ostep_moved; eauto].
Qed.

Theorem no_use_after_prune: forall tr1 h0 h1 r tr2 h tr3 st ev,
  run ostate_init (tr1 ++ EBorrow h0 h1 r :: tr2 ++ EPrune h r :: tr3) = Ok st -> h <> h1 ->
  In ev tr3 -> source ev <> Some h1.
Proof.
  intros * R N I. rewrite run_app in R. destruct (run ostate_init tr1) as [st1 | ]; [ | discriminate].
  rewrite run_cons in R. destruct (ostep st1 (EBorrow h0 h1 r)) as [st2 | ] eqn:S1; [ | discriminate].
  rewrite run_app in R. destruct (run st2 tr2) as [st3 | ] eqn:R2; [ | discriminate].
  rewrite run_cons in R. destruct (ostep st3 (EPrune h r)) as [st4 | ] eqn:S2; [ | discriminate].
  assert (B: (handles st2)!h1 = Some (Borrower r)) by (step_inv S1; simpl; apply PTree.gss).
  assert (M: (handles st4)!h1 = Some (Moved r)).
  { destruct (run_borrower _ _ _ _ _ R2 (or_introl B)) as [X | X];
    (assert (Q: st4 = prune_handles h r st3) by (step_inv S2; auto));
    subst st4; simpl; rewrite PTree.gmap, X; simpl; auto;
    (destruct (peq r r); [ | congruence]); (destruct (peq h1 h); [congruence | reflexivity]). }
  eapply run_moved; eauto.
Qed.

(** A resource never has two owners. *)

Definition wf (st: ostate) : Prop :=
  (forall h s, (handles st)!h = Some s -> (live st)!(status_resource s) <> None)
  /\ (forall h1 h2 r, (handles st)!h1 = Some (Owner r) ->
                      (handles st)!h2 = Some (Owner r) -> h1 = h2).

Lemma ostep_wf: forall st ev st', wf st -> ostep st ev = Ok st' -> wf st'.
Proof.
  intros st ev st' [K U] S.
  destruct (classic_prune ev) as [(h & r & ->) | NP].
  { assert (E: st' = prune_handles h r st) by (step_inv S; auto). subst st'. split; simpl.
    - intros h0 s. rewrite PTree.gmap. destruct ((handles st)!h0) as [s0 | ] eqn:H0; [ | discriminate].
      intros X; inv X. rewrite cut_resource. eauto.
    - intros h1 h2 r0. rewrite !PTree.gmap.
      destruct ((handles st)!h1) as [s1 | ] eqn:H1, ((handles st)!h2) as [s2 | ] eqn:H2; try discriminate.
      simpl. intros X Y. injection X as X. injection Y as Y. apply cut_owner in X. apply cut_owner in Y. subst. eauto. }
  destruct ev; try (exfalso; eapply NP; reflexivity); step_inv S; unfold set_handle, set_live, is_fresh in *;
  repeat match goal with
  | H: negb _ = false |- _ => apply negb_false_iff in H
  | H: _ && _ = true |- _ => apply andb_true_iff in H; destruct H
  | H: proj_sumbool _ = true |- _ => apply proj_sumbool_true in H; subst
  end; split; simpl; auto.
- intros h0 s. rewrite !PTree.gsspec. destruct (peq h0 h).
  + intros X; inv X; simpl. rewrite peq_true. congruence.
  + intros X. destruct peq; [congruence | eauto].
- intros h1 h2 r0. rewrite !PTree.gsspec. destruct (peq h1 h), (peq h2 h); subst; auto.
  + intros X Y; inv X. apply K in Y. simpl in Y. congruence.
  + intros X Y; inv Y. apply K in X. simpl in X. congruence.
  + eauto.
- intros h0 s. rewrite !PTree.gsspec. repeat destruct peq; intros X; try (inv X; simpl).
  + apply K in E. exact E.
  + apply K in E. exact E.
  + eauto.
- intros h1 h2 r1. rewrite !PTree.gsspec.
  repeat destruct peq; intros X Y; subst; try congruence; eauto.
  + inv X. exfalso. apply n0. eauto.
  + inv Y. exfalso. apply n0. eauto.
- intros h0 s0. rewrite PTree.gsspec. destruct peq; intros X; [inv X; simpl | eauto].
  apply K in E. exact E.
- intros h1 h2 r1. rewrite !PTree.gsspec. repeat destruct peq; intros X Y; try congruence; eauto.
- intros h0 s0. rewrite PTree.gsspec. destruct peq; intros X; [inv X; simpl | eauto].
  apply K in E. exact E.
- intros h1 h2 r1. rewrite !PTree.gsspec. repeat destruct peq; intros X Y; try congruence; eauto.
- intros h0 s0. rewrite PTree.gsspec. destruct peq; intros X; [inv X; simpl | eauto].
  apply K in E. exact E.
- intros h1 h2 r1. rewrite !PTree.gsspec. repeat destruct peq; intros X Y; try congruence; eauto.
- intros h0 s X. rewrite PTree.gsspec. destruct peq; [congruence | eauto].
Qed.

Lemma run_wf: forall tr st st', wf st -> run st tr = Ok st' -> wf st'.
Proof.
  induction tr; simpl; intros st st' W R. inv R; auto.
  destruct (ostep st a) eqn:S; try discriminate. eauto using ostep_wf.
Qed.

Theorem unique_owner: forall tr st h1 h2 r,
  run ostate_init tr = Ok st ->
  (handles st)!h1 = Some (Owner r) -> (handles st)!h2 = Some (Owner r) -> h1 = h2.
Proof.
  intros tr st h1 h2 r R. apply run_wf in R. apply R.
  split; simpl; intros; rewrite PTree.gempty in *; discriminate.
Qed.
