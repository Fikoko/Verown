(** * Runs of a function

  A run of a call that makes another call contains a complete run of that call. This is
  what lets [Bodies] reason about nested calls by induction on the length of the run. *)

From Stdlib Require Import Program.Equality Classical.
From compcert Require Import Coqlib Maps AST Integers Values Memory Globalenvs Events.
From compcert Require Import Smallstep Ctypes Cop Clight.
From Verown Require Import Loose.
From Verown Require Import ClightMonitor Simulation Checker Frames.

Section RUNS.

Variable ge: genv.

(** [n] steps, none of them after the return to [k]. *)

Inductive runs (k: cont) : nat -> state -> state -> Prop :=
  | runs_none: forall s, runs k O s s
  | runs_more: forall n s1 t s2 s3,
      ~ returned k s1 -> loose_step ge s1 t s2 -> runs k n s2 s3 -> runs k (S n) s1 s3.

Lemma runs_snoc: forall k n s1 s2, runs k n s1 s2 -> forall t s3,
  ~ returned k s2 -> loose_step ge s2 t s3 -> runs k (S n) s1 s3.
Proof.
  induction 1; intros. econstructor; eauto. constructor. econstructor; eauto.
Qed.

Lemma run_to_runs: forall k s1 s2, run_to ge k s1 s2 -> exists n, runs k n s1 s2.
Proof.
  induction 1. exists O; constructor. destruct IHrun_to as (n & R).
  exists (S n). eapply runs_snoc; eauto.
Qed.

Lemma runs_run_to: forall k n s1 s2, runs k n s1 s2 -> run_to ge k s1 s2.
Proof.
  assert (X: forall k n s2 s3, runs k n s2 s3 -> forall s1, run_to ge k s1 s2 -> run_to ge k s1 s3).
  { induction 1; intros; auto. apply IHruns. eapply run_to_step; eauto. }
  intros. eapply X; eauto. constructor.
Qed.

Lemma runs_returned: forall k n v m s, runs k n (Returnstate v k m) s -> s = Returnstate v k m.
Proof. intros * R. inv R; auto. exfalso. apply H. exists v, m; auto. Qed.

(** [k] is [K] with more on top. *)

Inductive over (K: cont) : cont -> Prop :=
  | over_same: over K K
  | over_seq: forall s k, over K k -> over K (Kseq s k)
  | over_loop1: forall s1 s2 k, over K k -> over K (Kloop1 s1 s2 k)
  | over_loop2: forall s1 s2 k, over K k -> over K (Kloop2 s1 s2 k)
  | over_switch: forall k, over K k -> over K (Kswitch k)
  | over_call: forall o f e le k, over K k -> over K (Kcall o f e le k).

Fixpoint height (k: cont) : nat :=
  match k with
  | Kstop => O
  | Kseq _ k | Kloop1 _ _ k | Kloop2 _ _ k | Kswitch k | Kcall _ _ _ _ k => S (height k)
  end.

Lemma over_height: forall K k, over K k -> (height K <= height k)%nat.
Proof. induction 1; simpl; lia. Qed.

Lemma over_call_cont: forall K k, is_call_cont K -> over K k -> over K (call_cont k).
Proof.
  induction 2; simpl; auto; try (constructor; auto; fail).
  destruct K; try contradiction; constructor.
Qed.

Lemma over_uncall: forall K k, over K (call_cont k) -> over K k.
Proof. induction k; simpl; intros; auto; constructor; auto. Qed.

Definition cont_in (s: state) : cont :=
  match s with State _ _ k _ _ _ => k | Callstate _ _ k _ => k | Returnstate _ k _ => k end.

Lemma step_over: forall o f e le k s t s', let K := Kcall o f e le k in
  over K (cont_in s) -> ~ returned K s -> loose_step ge s t s' -> over K (cont_in s').
Proof.
  intros * O NR ST. assert (C: is_call_cont K) by exact I.
  inv_loose ST; simpl in *; auto; try (constructor; auto; fail); try (apply over_call_cont; auto; fail);
  try (inv O; auto; fail).
- inv O; constructor; auto.
- match goal with X: find_label _ _ _ = _ |- _ => apply find_label_call_cont in X; rename X into FL end.
  apply over_uncall. rewrite FL, call_cont_idem. apply over_call_cont; auto.
- inv O; auto. exfalso. apply NR. unfold K. eexists _, _. reflexivity.
Qed.

(** The complete run of the inner call. *)

Lemma runs_split: forall K0 n s1 v m, runs K0 n s1 (Returnstate v K0 m) ->
  forall o f e le k, let K := Kcall o f e le k in
  over K0 k -> over K (cont_in s1) ->
  exists n1 n2 v1 m1, runs K n1 s1 (Returnstate v1 K m1)
    /\ runs K0 n2 (Returnstate v1 K m1) (Returnstate v K0 m) /\ (n1 + n2 = n)%nat.
Proof.
  intros * R. remember (Returnstate v K0 m) as s3. induction R; intros * OK OS.
- subst s. simpl in OS. apply over_height in OS. apply over_height in OK. unfold K in OS.
  simpl in OS. lia.
- destruct (classic (returned K s1)) as [(v1 & m1 & ->) | NR].
  + exists O, (S n), v1, m1. split; [constructor | ]. split; auto. econstructor; eauto.
  + destruct (IHR Heqs3 o f e le k) as (n1 & n2 & v1 & m1 & A & B & C); auto.
    { eapply step_over; eauto. }
    exists (S n1), n2, v1, m1. split; [econstructor; eauto | ]. split; auto. lia.
Qed.

Lemma runs_return: forall K0 n v1 o f e le k m1 v m,
  runs K0 n (Returnstate v1 (Kcall o f e le k) m1) (Returnstate v K0 m) -> over K0 k ->
  exists n', n = S n'
    /\ runs K0 n' (State f Sskip k e (set_opttemp o v1 le) m1) (Returnstate v K0 m).
Proof.
  intros * R O. inversion R; subst.
- apply over_height in O. simpl in O. lia.
- match goal with X: loose_step _ _ _ _ |- _ => inv_loose X end. eauto.
Qed.

End RUNS.
