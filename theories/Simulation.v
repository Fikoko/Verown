(** * Abstract ghost states

  The checker works on ledgers and variable maps of its own, called abstract
  here, that stand for many possible ghost states of a real execution. This file
  relates the two and shows that the ghost operations preserve the relation:
  whatever succeeds on the abstract side succeeds on the real one.

  The relation is a renaming of handles and resources, and constrains only
  _usable_ abstract handles: those that still own or borrow a live resource. A
  handle that was moved from, or whose resource was dropped, says nothing about
  the real state. This is safe since every operation on it is a violation, and
  it lets such a handle stand for "unknown". *)

From compcert Require Import Coqlib Maps AST.
From compcert Require Import Ctypes Cop Clight.
From Verown Require Import Ownership ClightMonitor.

(** ** Usable handles *)

Definition active (s: status) : bool :=
  match s with Moved _ => false | _ => true end.

Definition usable_status (L: ledger) (s: status) : bool :=
  active s && is_live (own L) (status_resource s).

Definition usable (L: ledger) (h: handle) : Prop :=
  exists s, (handles (own L))!h = Some s /\ usable_status L s = true.

Definition known (L: ledger) (h: handle) : Prop := (handles (own L))!h <> None.

Definition rename (sg: resource -> resource) (s: status) : status :=
  match s with
  | Owner r => Owner (sg r)
  | Borrower r => Borrower (sg r)
  | Moved r => Moved (sg r)
  end.

(** ** The relation *)

Definition bounded (L: ledger) : Prop :=
  (forall h, Ple (next L) h -> (handles (own L))!h = None)
  /\ (forall r, Ple (next L) r -> (live (own L))!r = None)
  /\ (forall h s, (handles (own L))!h = Some s -> Plt (status_resource s) (next L)).

Record rel (rh: handle -> handle) (rr: resource -> resource) (A L: ledger) : Prop := {
  rel_bounded: bounded A;
  rel_inv: inv L;
  rel_status: forall h s, (handles (own A))!h = Some s -> usable_status A s = true ->
    (handles (own L))!(rh h) = Some (rename rr s)
    /\ (live (own L))!(rr (status_resource s)) = Some true;
  rel_inj_handle: forall h1 h2, usable A h1 -> usable A h2 -> rh h1 = rh h2 -> h1 = h2;
  rel_inj_resource: forall h1 h2 s1 s2,
    (handles (own A))!h1 = Some s1 -> usable_status A s1 = true ->
    (handles (own A))!h2 = Some s2 -> usable_status A s2 = true ->
    rr (status_resource s1) = rr (status_resource s2) ->
    status_resource s1 = status_resource s2
}.

(** [vrel rh A oa o]: the abstract handle [oa] stands for the real one [o]. *)

Definition vrel (rh: handle -> handle) (A: ledger) (oa o: option handle) : Prop :=
  match oa with
  | None => o = None
  | Some h => known A h /\ (usable A h -> o = Some (rh h))
  end.

(** From one abstract state to a later one, handles stay known, no handle becomes
  usable again, and the renaming of usable ones does not change. *)

Definition later (rh rh': handle -> handle) (A A': ledger) : Prop :=
  forall h, known A h -> known A' h /\ (usable A' h -> usable A h /\ rh' h = rh h).

Lemma later_refl: forall rh A, later rh rh A A.
Proof. intros rh A h K; auto. Qed.

Lemma later_trans: forall rh1 rh2 rh3 A1 A2 A3,
  later rh1 rh2 A1 A2 -> later rh2 rh3 A2 A3 -> later rh1 rh3 A1 A3.
Proof.
  intros * X Y h K. destruct (X h K) as [K2 U2]. destruct (Y h K2) as [K3 U3].
  split; auto. intros U. destruct (U3 U) as [V E]. destruct (U2 V) as [W E'].
  split; congruence.
Qed.

Lemma vrel_later: forall rh rh' A A' oa o,
  vrel rh A oa o -> later rh rh' A A' -> vrel rh' A' oa o.
Proof.
  intros * V X. destruct oa as [h | ]; simpl in *; auto.
  destruct V as [K U]. destruct (X h K) as [K' U']. split; auto.
  intros V. destruct (U' V) as [W ->]. auto.
Qed.

Lemma vrel_list_later: forall rh rh' A A' la l,
  Forall2 (vrel rh A) la l -> later rh rh' A A' -> Forall2 (vrel rh' A') la l.
Proof.
  induction 1; constructor; eauto using vrel_later.
Qed.

(** ** Basic facts *)

Lemma usable_status_inv: forall L s, usable_status L s = true ->
  active s = true /\ (live (own L))!(status_resource s) = Some true.
Proof.
  unfold usable_status, is_live; intros. apply andb_true_iff in H. destruct H. split; auto.
  destruct ((live (own L))!(status_resource s)) as [[] | ]; auto; discriminate.
Qed.

Lemma usable_status_intro: forall L s, active s = true ->
  (live (own L))!(status_resource s) = Some true -> usable_status L s = true.
Proof.
  unfold usable_status, is_live; intros. rewrite H, H0. auto.
Qed.

Lemma known_bound: forall A h s, bounded A -> (handles (own A))!h = Some s -> Plt h (next A).
Proof.
  intros A h s (B & _ & _) H. destruct (plt h (next A)); auto.
  rewrite B in H. discriminate. unfold Ple, Plt in *; lia.
Qed.

Lemma live_bound: forall A r b, bounded A -> (live (own A))!r = Some b -> Plt r (next A).
Proof.
  intros A r b (_ & B & _) H. destruct (plt r (next A)); auto.
  rewrite B in H. discriminate. unfold Ple, Plt in *; lia.
Qed.

Lemma inv_bounded: forall L, inv L -> bounded L.
Proof.
  intros L I. pose proof I as (_ & A & B). split; [auto | split]; auto.
  intros. eapply known_live_below; eauto.
Qed.

Lemma fresh_bounded: forall A, bounded A -> is_fresh (own A) (next A) = true.
Proof.
  intros A (B & _ & _). unfold is_fresh. rewrite B; auto. apply Ple_refl.
Qed.

(** ** Simulation of ghost operations *)

(** [simulates Q ma m]: from related ledgers, if [ma] succeeds on the abstract
  one, then [m] succeeds on the real one, with related results. *)

Definition result_rel (A B: Type) := (handle -> handle) -> ledger -> A -> B -> Prop.

Definition simulates {X Y} (rh: handle -> handle) (rr: resource -> resource) (A L: ledger)
    (Q: result_rel X Y) (ma: M X) (m: M Y) : Prop :=
  forall x A', ma A = Ok (x, A') ->
  exists rh' rr' y L',
    m L = Ok (y, L') /\ rel rh' rr' A' L' /\ later rh rh' A A' /\ Q rh' A' x y.

Definition any {X Y} : result_rel X Y := fun _ _ _ _ => True.

Lemma sim_ret: forall X Y (Q: result_rel X Y) rh rr A L x y,
  rel rh rr A L -> Q rh A x y -> simulates rh rr A L Q (ret x) (ret y).
Proof.
  intros * R q x' A' E. inv E. exists rh, rr, y, L; auto using later_refl.
Qed.

Lemma sim_bind: forall X Y X' Y' (Q: result_rel X Y) (Q': result_rel X' Y')
    rh rr A L ma m fa f,
  simulates rh rr A L Q ma m ->
  (forall rh1 rr1 A1 L1 x y, rel rh1 rr1 A1 L1 -> later rh rh1 A A1 -> Q rh1 A1 x y ->
     simulates rh1 rr1 A1 L1 Q' (fa x) (f y)) ->
  simulates rh rr A L Q' (bind ma fa) (bind m f).
Proof.
  intros * S1 S2 x' A' E. unfold bind in E.
  destruct (ma A) as [[x A1] | ] eqn:MA; try discriminate.
  destruct (S1 _ _ MA) as (rh1 & rr1 & y & L1 & M1 & R1 & X1 & Q1).
  destruct (S2 _ _ _ _ _ _ R1 X1 Q1 _ _ E) as (rh2 & rr2 & y' & L2 & M2 & R2 & X2 & Q2).
  exists rh2, rr2, y', L2. unfold bind. rewrite M1. eauto using later_trans.
Qed.

(** What a successful step on a tracked handle says about it. *)

Lemma ok_usable: forall A h s ev o,
  (handles (own A))!h = Some s ->
  ostep (own A) ev = Ok o ->
  ev = EUse h (status_resource s) \/ ev = EDrop h (status_resource s)
  \/ (exists h', ev = EMove h h' (status_resource s))
  \/ (exists h', ev = EBorrow h h' (status_resource s)) ->
  usable_status A s = true.
Proof.
  intros A h s ev o H S C. unfold usable_status.
  destruct C as [-> | [-> | [[h' ->] | [h' ->]]]]; simpl in S; rewrite H in S;
  destruct s; simpl in *; try discriminate;
  repeat match type of S with
  | (if ?b then _ else _) = _ => destruct b eqn:?; try discriminate
  end; auto.
Qed.

(** Updating the renamings at the next fresh names. *)

Definition upd (f: positive -> positive) (x y: positive) : positive -> positive :=
  fun z => if peq z x then y else f z.

Lemma upd_same: forall f x y, upd f x y x = y.
Proof. unfold upd; intros. apply peq_true. Qed.

Lemma upd_other: forall f x y z, z <> x -> upd f x y z = f z.
Proof. unfold upd; intros. apply peq_false; auto. Qed.

(** The ledger operations, seen through their effect on [own] only. *)

Lemma use_ok: forall L h s, (handles (own L))!h = Some s -> usable_status L s = true ->
  use (Some h) L = Ok (tt, mk_ledger (own L) (history L ++ EUse h (status_resource s) :: nil) (next L)).
Proof.
  intros. simpl. rewrite H. unfold emit. simpl. rewrite H.
  apply usable_status_inv in H0. destruct H0 as [AC LV].
  destruct s; simpl in *; try discriminate; rewrite peq_same; simpl;
  unfold is_live; rewrite LV; auto.
Qed.

Lemma drop_ok: forall L h r, (handles (own L))!h = Some (Owner r) ->
  (live (own L))!r = Some true ->
  drop (Some h) L = Ok (tt, mk_ledger (set_live r false (own L))
                                      (history L ++ EDrop h r :: nil) (next L)).
Proof.
  intros. simpl. rewrite H. unfold emit. simpl. rewrite H, peq_same. simpl.
  unfold is_live; rewrite H0. auto.
Qed.

Lemma move_ok: forall L h r, bounded L -> (handles (own L))!h = Some (Owner r) ->
  (live (own L))!r = Some true ->
  move (Some h) L = Ok (Some (next L),
    mk_ledger (set_handle (next L) (Owner r) (set_handle h (Moved r) (own L)))
              (history L ++ EMove h (next L) r :: nil) (Pos.succ (next L))).
Proof.
  intros. unfold move, derive. rewrite H0. unfold emit. simpl.
  rewrite H0, peq_same, fresh_bounded by auto. simpl. unfold is_live; rewrite H1. auto.
Qed.

Lemma borrow_ok: forall L h s, bounded L -> (handles (own L))!h = Some s ->
  usable_status L s = true ->
  borrow (Some h) L = Ok (Some (next L),
    mk_ledger (set_handle (next L) (Borrower (status_resource s)) (own L))
              (history L ++ EBorrow h (next L) (status_resource s) :: nil) (Pos.succ (next L))).
Proof.
  intros. unfold borrow, derive. rewrite H0. unfold emit. simpl. rewrite H0.
  apply usable_status_inv in H1. destruct H1 as [AC LV].
  destruct s; simpl in *; try discriminate; rewrite peq_same, fresh_bounded by auto;
  simpl; unfold is_live; rewrite LV; auto.
Qed.

Lemma acquire_ok: forall L, bounded L ->
  acquire L = Ok (Some (next L),
    mk_ledger (set_handle (next L) (Owner (next L)) (set_live (next L) true (own L)))
              (history L ++ EAcquire (next L) (next L) :: nil) (Pos.succ (next L))).
Proof.
  intros L B. unfold acquire, emit. simpl.
  pose proof B as (_ & B2 & _). rewrite B2 by apply Ple_refl.
  rewrite fresh_bounded by auto. auto.
Qed.

(** The invariant of the real ledger is preserved by any operation. *)

Lemma safe_inv: forall X (m: M X) L x L', safe m -> inv L -> m L = Ok (x, L') -> inv L'.
Proof.
  intros X m L x L' S I E. specialize (S L I). rewrite E in S. auto.
Qed.

(** From [EQ: m L = Ok x] and [E: m L = Ok y], replace [y]. *)

Ltac follow EQ E :=
  let Q := fresh "Q" in
  pose proof (eq_trans (eq_sym EQ) E) as Q; clear E; inv Q.

Ltac positives := unfold Ple, Plt in *; lia.

(** *** Use *)


Lemma sim_use: forall rh rr A L oa o,
  rel rh rr A L -> vrel rh A oa o -> simulates rh rr A L any (use oa) (use o).
Proof.
  intros * R V x A' E. destruct oa as [h | ]; simpl in V.
- destruct V as [K U]. unfold known in K.
  destruct ((handles (own A))!h) as [s | ] eqn:H; try congruence.
  assert (US: usable_status A s = true).
  { simpl in E. rewrite H in E. unfold emit in E.
    destruct (ostep _ _) eqn:S; try discriminate. eapply ok_usable; eauto. }
  follow (use_ok _ _ _ H US) E.
  rewrite U by (exists s; auto).
  destruct (rel_status _ _ _ _ R _ _ H US) as [H' LV'].
  assert (US': usable_status L (rename rr s) = true).
  { apply usable_status_inv in US. destruct US as [AC _].
    apply usable_status_intro; destruct s; auto. }
  pose proof (use_ok _ _ _ H' US') as E'.
  exists rh, rr, tt. eexists. split; [exact E' | ]. split; [ | split; [ | exact I]].
  + destruct R. constructor; auto. eapply safe_inv; [apply safe_use | | exact E']; auto.
  + intros h0 K0. split; auto.
- subst o. inv E. exists rh, rr, tt, L. simpl. unfold any. auto using later_refl.
Qed.

(** *** Drop *)

Lemma sim_drop: forall rh rr A L oa o,
  rel rh rr A L -> vrel rh A oa o -> simulates rh rr A L any (drop oa) (drop o).
Proof.
  intros * R V x A' E. destruct oa as [h | ]; simpl in V.
- destruct V as [K U]. unfold known in K.
  destruct ((handles (own A))!h) as [s | ] eqn:H; try congruence.
  assert (US: usable_status A s = true).
  { simpl in E. rewrite H in E. unfold emit in E.
    destruct (ostep _ _) eqn:S; try discriminate. eapply ok_usable; eauto. }
  assert (OW: exists r, s = Owner r).
  { simpl in E. rewrite H in E. unfold emit in E. simpl in E. rewrite H in E.
    destruct s; try discriminate; eauto. }
  destruct OW as [r ->].
  destruct (usable_status_inv _ _ US) as [_ LV]. simpl in LV.
  follow (drop_ok _ _ _ H LV) E.
  rewrite U by (exists (Owner r); auto).
  destruct (rel_status _ _ _ _ R _ _ H US) as [H' LV']. simpl in H', LV'.
  pose proof (drop_ok _ _ _ H' LV') as E'.
  (* Usable after the drop means usable before, with another resource. *)
  assert (P: forall s, usable_status (mk_ledger (set_live r false (own A))
                 (history A ++ EDrop h r :: nil) (next A)) s = true ->
             usable_status A s = true /\ status_resource s <> r).
  { intros s0 US0. apply usable_status_inv in US0. destruct US0 as [AC LV0].
    simpl in LV0. rewrite PTree.gsspec in LV0. destruct peq; try discriminate.
    split; auto. apply usable_status_intro; auto. }
  exists rh, rr, tt. eexists. split; [exact E' | ]. split; [ | split; [ | exact I]].
  + pose proof R as R0. destruct R0. constructor.
    * pose proof (live_bound _ _ _ rel_bounded0 LV) as LT.
      destruct rel_bounded0 as (B1 & B2 & B3). split; [auto | split]; simpl; auto.
      intros r0 Q. rewrite PTree.gso; auto. intro; subst. positives.
    * eapply safe_inv; [apply safe_drop | | exact E']; auto.
    * simpl. intros h0 s0 H0 US0. apply P in US0. destruct US0 as [US0 NE].
      destruct (rel_status0 _ _ H0 US0) as [X Y]. split; auto.
      rewrite PTree.gso; auto. intro Q. apply NE.
      apply (rel_inj_resource0 h0 h s0 (Owner r)); auto.
    * intros h1 h2 (s1 & X1 & Y1) (s2 & X2 & Y2). simpl in X1, X2.
      apply P in Y1. apply P in Y2.
      apply rel_inj_handle0; [exists s1 | exists s2]; tauto.
    * simpl. intros h1 h2 s1 s2 X1 Y1 X2 Y2. apply P in Y1. apply P in Y2.
      eapply rel_inj_resource0; eauto; tauto.
  + intros h0 K0. split; auto. intros (s0 & X & Y). simpl in X. apply P in Y.
    split; auto. exists s0; tauto.
- subst o. inv E. exists rh, rr, tt, L. simpl. unfold any. auto using later_refl.
Qed.

(** *** Move and borrow *)

(** Both add a handle at the next fresh name, for an existing resource. *)

Lemma rel_add_handle: forall rh rr A L A' L' s r,
  rel rh rr A L -> inv L' ->
  next A' = Pos.succ (next A) ->
  live (own A') = live (own A) -> live (own L') = live (own L) ->
  (handles (own A'))!(next A) = Some s ->
  (handles (own L'))!(next L) = Some (rename rr s) ->
  status_resource s = r ->
  (exists h0 s0, (handles (own A))!h0 = Some s0 /\ usable_status A s0 = true
                 /\ status_resource s0 = r) ->
  (forall h, h <> next A -> (handles (own A))!h = None -> (handles (own A'))!h = None) ->
  (forall h, h <> next A -> known A h -> known A' h) ->
  (forall h s, (handles (own A'))!h = Some s -> Plt (status_resource s) (next A)) ->
  (forall h s, h <> next A -> (handles (own A'))!h = Some s -> usable_status A' s = true ->
     (handles (own A))!h = Some s
     /\ (handles (own L'))!(rh h) = (handles (own L))!(rh h)) ->
  rel (upd rh (next A) (next L)) rr A' L'
  /\ later rh (upd rh (next A) (next L)) A A'
  /\ vrel (upd rh (next A) (next L)) A' (Some (next A)) (Some (next L)).
Proof.
  intros * R IL NX LA LL HA HL SR (h0 & s0 & H0 & US0 & SR0) NONE KN BND OLD.
  assert (US: forall s, usable_status A' s = usable_status A s).
  { intros. unfold usable_status, is_live. rewrite LA. auto. }
  pose proof R as R0. destruct R0.
  assert (LT: forall h s, (handles (own A))!h = Some s -> h <> next A).
  { intros h s1 X Y. subst h. apply known_bound in X; auto. positives. }
  assert (LT': forall h s, (handles (own A))!h = Some s -> usable_status A s = true ->
               rh h <> next L).
  { intros h s1 X Y Z. destruct (rel_status0 _ _ X Y) as [W _].
    apply known_bound in W; [ | apply inv_bounded; auto]. rewrite Z in W. positives. }
  split; [ | split].
- constructor; auto.
  + destruct rel_bounded0 as (B1 & B2 & B3). split; [ | split]; rewrite NX.
    * intros h P. apply NONE. positives. apply B1. positives.
    * intros r0 P. rewrite LA. apply B2. positives.
    * intros h s1 X. apply BND in X. positives.
  + intros h s1 X Y. destruct (peq h (next A)).
    * subst h. rewrite HA in X. inv X. rewrite upd_same. split; auto.
      rewrite LL, <- SR0. eapply rel_status0; eauto.
    * destruct (OLD _ _ n X Y) as [X' Z]. rewrite upd_other, Z, LL by auto.
      rewrite US in Y. auto.
  + intros h1 h2 (s1 & X1 & Y1) (s2 & X2 & Y2) EQ. unfold upd in EQ.
    destruct (peq h1 (next A)), (peq h2 (next A)); try congruence.
    * destruct (OLD _ _ n X2 Y2) as [X' _]. rewrite US in Y2.
      exfalso. eapply LT'; eauto.
    * destruct (OLD _ _ n X1 Y1) as [X' _]. rewrite US in Y1.
      exfalso. eapply LT'; eauto.
    * destruct (OLD _ _ n X1 Y1) as [X1' _]. destruct (OLD _ _ n0 X2 Y2) as [X2' _].
      rewrite US in Y1, Y2. apply rel_inj_handle0; auto; [exists s1 | exists s2]; auto.
  + assert (Q: forall h s1, (handles (own A'))!h = Some s1 -> usable_status A' s1 = true ->
               exists h' s', (handles (own A))!h' = Some s' /\ usable_status A s' = true
                             /\ status_resource s' = status_resource s1).
    { intros h s1 X Y. destruct (peq h (next A)).
      - subst h. rewrite HA in X. inv X. exists h0, s0; auto.
      - destruct (OLD _ _ n X Y) as [X' _]. rewrite US in Y. exists h, s1; auto. }
    intros h1 h2 s1 s2 X1 Y1 X2 Y2 EQ.
    destruct (Q _ _ X1 Y1) as (a & sa & P1 & P2 & P3).
    destruct (Q _ _ X2 Y2) as (b & sb & Q1 & Q2 & Q3).
    rewrite <- P3, <- Q3 in *. eapply rel_inj_resource0; eauto.
- intros h K. assert (h <> next A).
  { unfold known in K. destruct ((handles (own A))!h) eqn:X; try congruence. eauto. }
  split; auto. intros (s1 & X & Y). destruct (OLD _ _ H X Y) as [X' _]. rewrite US in Y.
  split. exists s1; auto. apply upd_other; auto.
- simpl. split. unfold known. congruence. intros _. rewrite upd_same. auto.
Qed.

Lemma sim_move: forall rh rr A L oa o,
  rel rh rr A L -> vrel rh A oa o -> simulates rh rr A L vrel (move oa) (move o).
Proof.
  intros * R V x A' E. destruct oa as [h | ]; simpl in V.
- destruct V as [K U]. unfold known in K.
  destruct ((handles (own A))!h) as [s | ] eqn:H; try congruence.
  assert (US: usable_status A s = true).
  { unfold move, derive in E. rewrite H in E. unfold emit in E.
    destruct (ostep _ _) eqn:S; try discriminate. eapply ok_usable; eauto. }
  assert (OW: exists r, s = Owner r).
  { unfold move, derive in E. rewrite H in E. unfold emit in E. simpl in E. rewrite H in E.
    destruct s; try discriminate; eauto. }
  destruct OW as [r ->].
  destruct (usable_status_inv _ _ US) as [_ LV]. simpl in LV.
  pose proof R as R0. destruct R0.
  follow (move_ok _ _ _ rel_bounded0 H LV) E.
  rewrite U by (exists (Owner r); auto).
  destruct (rel_status0 _ _ H US) as [H' LV']. simpl in H', LV'.
  pose proof (move_ok _ _ _ (inv_bounded _ rel_inv0) H' LV') as E'.
  assert (NH: h <> next A) by (intro; subst h; apply known_bound in H; auto; positives).
  assert (NH': rh h <> next L).
  { intro Q. rewrite Q in H'. apply known_bound in H'; [positives | apply inv_bounded; auto]. }
  exists (upd rh (next A) (next L)), rr. do 2 eexists. split; [exact E' | ].
  eapply rel_add_handle with (s := Owner r); simpl; eauto.
  + eapply safe_inv; [apply safe_move | | exact E']; auto.
  + apply PTree.gss.
  + apply PTree.gss.
  + intros h0 N X. rewrite !PTree.gso; auto. congruence.
  + unfold known; simpl. intros h0 N X. rewrite PTree.gso by auto.
    rewrite PTree.gsspec. destruct peq; congruence.
  + destruct rel_bounded0 as (B1 & B2 & B3). pose proof (B3 _ _ H).
    intros h0 s0 X. rewrite !PTree.gsspec in X.
    repeat destruct peq; try (inv X; auto; fail). eauto.
  + intros h0 s0 N X Y. rewrite PTree.gso in X by auto. rewrite PTree.gsspec in X.
    destruct (peq h0 h). inv X. discriminate Y.
    assert (Y0: usable_status A s0 = true) by exact Y.
    split; auto. rewrite !PTree.gso; auto.
    * intro Q. apply n. apply rel_inj_handle0; auto; [exists s0 | exists (Owner r)]; auto.
    * intro Q. destruct (rel_status0 _ _ X Y0) as [W _]. rewrite Q in W.
      apply known_bound in W; [positives | apply inv_bounded; auto].
- subst o. inv E. exists rh, rr, None, L. simpl. auto using later_refl.
Qed.

Lemma sim_borrow: forall rh rr A L oa o,
  rel rh rr A L -> vrel rh A oa o -> simulates rh rr A L vrel (borrow oa) (borrow o).
Proof.
  intros * R V x A' E. destruct oa as [h | ]; simpl in V.
- destruct V as [K U]. unfold known in K.
  destruct ((handles (own A))!h) as [s | ] eqn:H; try congruence.
  assert (US: usable_status A s = true).
  { unfold borrow, derive in E. rewrite H in E. unfold emit in E.
    destruct (ostep _ _) eqn:S; try discriminate. eapply ok_usable; eauto 6. }
  pose proof R as R0. destruct R0.
  follow (borrow_ok _ _ _ rel_bounded0 H US) E.
  rewrite U by (exists s; auto).
  destruct (rel_status0 _ _ H US) as [H' LV'].
  assert (US': usable_status L (rename rr s) = true).
  { apply usable_status_inv in US. destruct US as [AC _].
    apply usable_status_intro; destruct s; auto. }
  pose proof (borrow_ok _ _ _ (inv_bounded _ rel_inv0) H' US') as E'.
  exists (upd rh (next A) (next L)), rr. do 2 eexists. split; [exact E' | ].
  eapply rel_add_handle with (s := Borrower (status_resource s)); simpl; eauto.
  + eapply safe_inv; [apply safe_borrow | | exact E']; auto.
  + apply PTree.gss.
  + rewrite PTree.gss. destruct s; auto.
  + intros h0 N X. rewrite PTree.gso; auto.
  + unfold known; simpl. intros h0 N X. rewrite PTree.gso by auto. auto.
  + destruct rel_bounded0 as (B1 & B2 & B3). pose proof (B3 _ _ H).
    intros h0 s0 X. rewrite PTree.gsspec in X. destruct peq; [inv X; auto | eauto].
  + intros h0 s0 N X Y. rewrite PTree.gso in X by auto.
    assert (Y0: usable_status A s0 = true) by exact Y.
    split; auto. rewrite PTree.gso; auto.
    intro Q. destruct (rel_status0 _ _ X Y0) as [W _]. rewrite Q in W.
    apply known_bound in W; [positives | apply inv_bounded; auto].
- subst o. inv E. exists rh, rr, None, L. simpl. auto using later_refl.
Qed.

(** *** Acquire *)

Lemma sim_acquire: forall rh rr A L,
  rel rh rr A L -> simulates rh rr A L vrel acquire acquire.
Proof.
  intros * R x A' E. pose proof R as R0. destruct R0.
  follow (acquire_ok _ rel_bounded0) E.
  pose proof (acquire_ok _ (inv_bounded _ rel_inv0)) as E'.
  destruct rel_bounded0 as (B1 & B2 & B3).
  assert (B: bounded A) by (split; auto).
  assert (OLD: forall h s, h <> next A -> (handles (own A))!h = Some s ->
             active s = true ->
             (PTree.set (next A) true (live (own A)))!(status_resource s) = Some true ->
             usable_status A s = true
             /\ (handles (own L))!(rh h) = Some (rename rr s)
             /\ (live (own L))!(rr (status_resource s)) = Some true
             /\ status_resource s <> next A
             /\ rh h <> next L /\ rr (status_resource s) <> next L).
  { intros h s N X AC LV. pose proof (B3 _ _ X) as P.
    assert (NR: status_resource s <> next A) by (intro Q; rewrite Q in P; positives).
    rewrite PTree.gso in LV by auto.
    assert (Y: usable_status A s = true) by (apply usable_status_intro; auto).
    destruct (rel_status0 _ _ X Y) as [W1 W2]. pose proof W1 as W3. pose proof W2 as W4.
    apply known_bound in W1; [ | apply inv_bounded; auto].
    apply live_bound in W2; [ | apply inv_bounded; auto].
    repeat split; auto; intro Q; rewrite Q in *; positives. }
  exists (upd rh (next A) (next L)), (upd rr (next A) (next L)).
  do 2 eexists. split; [exact E' | ]. split; [ | split].
- constructor.
  + split; [ | split]; simpl.
    * intros h P. rewrite PTree.gso. apply B1. positives. intro; subst; positives.
    * intros r P. rewrite PTree.gso. apply B2. positives. intro; subst; positives.
    * intros h s X. rewrite PTree.gsspec in X. destruct peq.
      inv X. simpl. positives. apply B3 in X. positives.
  + eapply safe_inv; [apply safe_acquire | | exact E']; auto.
  + simpl. intros h s X Y. apply usable_status_inv in Y. destruct Y as [AC LV]. simpl in LV.
    rewrite PTree.gsspec in X. destruct (peq h (next A)).
    * inv X. simpl. rewrite !upd_same, !PTree.gss. auto.
    * destruct (OLD _ _ n X AC LV) as (P1 & P2 & P3 & P4 & P5 & P6).
      rewrite !upd_other, !PTree.gso by auto. split; auto.
      rewrite P2. destruct s; simpl in *; rewrite upd_other; auto.
  + intros h1 h2 (s1 & X1 & Y1) (s2 & X2 & Y2) EQ. simpl in X1, X2.
    apply usable_status_inv in Y1. destruct Y1 as [AC1 LV1]. simpl in LV1.
    apply usable_status_inv in Y2. destruct Y2 as [AC2 LV2]. simpl in LV2.
    rewrite PTree.gsspec in X1, X2. unfold upd in EQ.
    destruct (peq h1 (next A)), (peq h2 (next A)); try congruence.
    * destruct (OLD _ _ n X2 AC2 LV2) as (_ & _ & _ & _ & P5 & _). congruence.
    * destruct (OLD _ _ n X1 AC1 LV1) as (_ & _ & _ & _ & P5 & _). congruence.
    * destruct (OLD _ _ n X1 AC1 LV1) as (P1 & _).
      destruct (OLD _ _ n0 X2 AC2 LV2) as (Q1 & _).
      apply rel_inj_handle0; auto; [exists s1 | exists s2]; auto.
  + simpl. intros h1 h2 s1 s2 X1 Y1 X2 Y2 EQ.
    apply usable_status_inv in Y1. destruct Y1 as [AC1 LV1]. simpl in LV1.
    apply usable_status_inv in Y2. destruct Y2 as [AC2 LV2]. simpl in LV2.
    rewrite PTree.gsspec in X1, X2.
    destruct (peq h1 (next A)), (peq h2 (next A)).
    * congruence.
    * inv X1. simpl in *. destruct (OLD _ _ n X2 AC2 LV2) as (_ & _ & _ & P4 & _ & P6).
      rewrite upd_same, upd_other in EQ by auto. congruence.
    * inv X2. simpl in *. destruct (OLD _ _ n X1 AC1 LV1) as (_ & _ & _ & P4 & _ & P6).
      rewrite upd_same, upd_other in EQ by auto. congruence.
    * destruct (OLD _ _ n X1 AC1 LV1) as (P1 & _ & _ & P4 & _).
      destruct (OLD _ _ n0 X2 AC2 LV2) as (Q1 & _ & _ & Q4 & _).
      rewrite !upd_other in EQ by auto.
      exact (rel_inj_resource0 _ _ _ _ X1 P1 X2 Q1 EQ).
- intros h K.
  assert (N: h <> next A).
  { intro; subst h. apply K. apply B1. apply Ple_refl. }
  split. unfold known; simpl. rewrite PTree.gso; auto.
  intros (s & X & Y). simpl in X. rewrite PTree.gso in X by auto.
  apply usable_status_inv in Y. destruct Y as [AC LV]. simpl in LV.
  destruct (OLD _ _ N X AC LV) as (P1 & _). split. exists s; auto. apply upd_other; auto.
- simpl. split. unfold known; simpl. rewrite PTree.gss. congruence.
  intros _. rewrite upd_same. auto.
Qed.

(** ** Simulation of calls and variable updates *)

Lemma sim_weaken: forall X Y (Q Q': result_rel X Y) rh rr A L ma m,
  simulates rh rr A L Q ma m -> (forall r a x y, Q r a x y -> Q' r a x y) ->
  simulates rh rr A L Q' ma m.
Proof.
  intros * S W x A' E. destruct (S _ _ E) as (a & b & c & d & P1 & P2 & P3 & P4).
  exists a, b, c, d; auto.
Qed.

Lemma sim_use_all: forall la l, forall rh rr A L,
  rel rh rr A L -> Forall2 (vrel rh A) la l ->
  simulates rh rr A L any (use_all la) (use_all l).
Proof.
  induction la; intros l rh rr A L R F; inv F; simpl.
- apply sim_ret; auto. exact I.
- eapply sim_bind. eapply sim_use; eauto.
  intros. apply IHla; auto. eapply vrel_list_later; eauto.
Qed.

Definition vrel_list : result_rel (list (option handle)) (list (option handle)) :=
  fun rh A => Forall2 (vrel rh A).

Lemma sim_pass: forall ml la l rh rr A L,
  rel rh rr A L -> Forall2 (vrel rh A) la l ->
  simulates rh rr A L vrel_list (pass ml la) (pass ml l).
Proof.
  assert (NIL: forall rh A, vrel_list rh A nil nil) by (constructor).
  induction ml as [ | m ml]; intros la l rh rr A L R F; simpl.
  apply sim_ret; auto.
  inv F. apply sim_ret; auto.
  eapply sim_bind with (Q := vrel).
- destruct m.
  + apply sim_ret; simpl; auto.
  + eapply sim_bind. eapply sim_use; eauto.
    intros. apply sim_ret; eauto using vrel_later.
  + eapply sim_move; eauto.
  + eapply sim_bind. eapply sim_drop; eauto. intros. apply sim_ret; simpl; auto.
- intros. eapply sim_bind. apply IHml; eauto. eapply vrel_list_later; eauto.
  intros. apply sim_ret; auto. constructor; eauto using vrel_later.
Qed.

Lemma vrel_nth: forall rh A la l n, Forall2 (vrel rh A) la l ->
  vrel rh A (nth n la None) (nth n l None).
Proof.
  intros until n; intros F. revert n.
  induction F; intros [ | n]; simpl; auto.
Qed.

Lemma sim_produce: forall r la l rh rr A L,
  rel rh rr A L -> Forall2 (vrel rh A) la l ->
  simulates rh rr A L vrel (produce r la) (produce r l).
Proof.
  intros. destruct r; simpl.
- apply sim_ret; simpl; auto.
- apply sim_acquire; auto.
- apply sim_ret; auto using vrel_nth.
- apply sim_borrow; auto using vrel_nth.
Qed.

(** Variable maps. *)

Definition erel (rh: handle -> handle) (A: ledger) (Ea E: penv) : Prop :=
  forall p, vrel rh A (lookup Ea p) (lookup E p).

Lemma erel_later: forall rh rh' A A' Ea E,
  erel rh A Ea E -> later rh rh' A A' -> erel rh' A' Ea E.
Proof. intros * X Y p. eapply vrel_later; eauto. Qed.

Lemma vrel_update: forall rh A id oa o (ta t: PTree.t handle),
  vrel rh A oa o -> (forall i, vrel rh A ta!i t!i) ->
  forall i, vrel rh A (update id oa ta)!i (update id o t)!i.
Proof.
  intros * V X i.
  assert (U: forall (oh: option handle) (u: PTree.t handle),
             (update id oh u)!i = if peq i id then oh else u!i).
  { intros. destruct oh; simpl. apply PTree.gsspec. rewrite PTree.grspec. auto. }
  rewrite !U. destruct peq; auto.
Qed.

Lemma erel_set_temp: forall rh A id oa o Ea E,
  vrel rh A oa o -> erel rh A Ea E -> erel rh A (set_temp id oa Ea) (set_temp id o E).
Proof.
  intros * V X [i | i]; simpl.
  apply vrel_update; auto. intro j; apply (X (PTemp j)). apply (X (PVar i)).
Qed.

Lemma erel_set_var: forall rh A id oa o Ea E,
  vrel rh A oa o -> erel rh A Ea E -> erel rh A (set_var id oa Ea) (set_var id o E).
Proof.
  intros * V X [i | i]; simpl.
  apply (X (PTemp i)). apply vrel_update; auto. intro j; apply (X (PVar j)).
Qed.

Lemma erel_set_opt: forall rh A optid oa o Ea E,
  vrel rh A oa o -> erel rh A Ea E -> erel rh A (set_opt optid oa Ea) (set_opt optid o E).
Proof.
  intros. destruct optid; simpl; auto using erel_set_temp.
Qed.

Lemma erel_lookups: forall rh A Ea E l, erel rh A Ea E ->
  Forall2 (vrel rh A) (map (lookup Ea) l) (map (lookup E) l).
Proof. induction l; simpl; constructor; auto. Qed.

(** The value of an expression comes from at most one tracked variable's handle. *)

Definition same_handle (oh1 oh2: option handle) : bool :=
  match oh1, oh2 with Some h1, Some h2 => peq h1 h2 | _, _ => false end.

Definition single (E: penv) (a: expr) : bool :=
  forallb (fun p => match lookup E p with
                    | None => true
                    | oh => same_handle oh (handle_of E a)
                    end) (roots false a).

Lemma first_handle_some: forall E l h, first_handle E l = Some h ->
  exists p, In p l /\ lookup E p = Some h.
Proof.
  induction l; simpl; intros h F. discriminate.
  destruct (lookup E a) eqn:X. inv F; eauto.
  destruct (IHl _ F) as (p & P & Q); eauto.
Qed.

Lemma first_handle_none: forall E l, (forall p, In p l -> lookup E p = None) ->
  first_handle E l = None.
Proof.
  induction l; simpl; intros; auto. rewrite H by auto. auto.
Qed.

Lemma first_handle_none_inv: forall E l, first_handle E l = None ->
  forall p, In p l -> lookup E p = None.
Proof.
  induction l; simpl; intros F p I. contradiction.
  destruct (lookup E a) eqn:X; try discriminate. destruct I; subst; auto.
Qed.

Lemma first_handle_same: forall E l h,
  (forall p, In p l -> lookup E p = None \/ lookup E p = Some h) ->
  (exists p, In p l /\ lookup E p = Some h) -> first_handle E l = Some h.
Proof.
  induction l; simpl; intros h X (p & I & Y). contradiction.
  destruct (X a (or_introl eq_refl)) as [Z | Z]; rewrite Z; auto.
  apply IHl; auto. destruct I. subst; congruence. eauto.
Qed.

Lemma vrel_handle_of: forall rh A Ea E a,
  erel rh A Ea E -> single Ea a = true -> vrel rh A (handle_of Ea a) (handle_of E a).
Proof.
  intros rh A Ea E a X S. unfold single in S. rewrite forallb_forall in S.
  unfold handle_of in *. set (l := roots false a) in *.
  destruct (first_handle Ea l) as [h | ] eqn:F; simpl.
- destruct (first_handle_some _ _ _ F) as (p & I & P).
  pose proof (X p) as V. rewrite P in V. destruct V as [K U]. split; auto.
  intros US. apply first_handle_same; eauto.
  intros q J. specialize (S q J). pose proof (X q) as W.
  destruct (lookup Ea q) as [h' | ]; simpl in S, W; auto.
  apply proj_sumbool_true in S. subst h'. right; apply W; auto.
- apply first_handle_none. intros p I. pose proof (X p) as V.
  rewrite (first_handle_none_inv _ _ F p I) in V. exact V.
Qed.

Lemma vrel_handles: forall rh A Ea E al,
  erel rh A Ea E -> forallb (single Ea) al = true ->
  Forall2 (vrel rh A) (map (handle_of Ea) al) (map (handle_of E) al).
Proof.
  induction al; simpl; intros X S; constructor;
  apply andb_true_iff in S; destruct S; auto using vrel_handle_of.
Qed.

Lemma erel_assign_place: forall rh A Ea E e a1 a2,
  erel rh A Ea E -> single Ea a2 = true ->
  erel rh A (assign_place Ea e a1 a2) (assign_place E e a1 a2).
Proof.
  intros * X S. pose proof (vrel_handle_of _ _ _ _ _ X S) as V.
  unfold assign_place.
  assert (FIELD: forall id, erel rh A
     match e!id with
     | Some _ => match handle_of Ea a2 with Some h => set_var id (Some h) Ea | None => Ea end
     | None => Ea end
     match e!id with
     | Some _ => match handle_of E a2 with Some h => set_var id (Some h) E | None => E end
     | None => E end).
  { intros id. destruct (e!id); auto.
    destruct (handle_of Ea a2) as [ha | ]; simpl in V.
    - destruct (handle_of E a2) as [h | ] eqn:HE.
      + apply erel_set_var; auto.
      + (* the abstract handle is unusable, and constrains nothing *)
        destruct V as [K U]. intros [i | i]; simpl. apply (X (PTemp i)).
        rewrite PTree.gsspec. destruct peq. 2: apply (X (PVar i)).
        split; auto. intros US. specialize (U US). discriminate.
    - rewrite V. auto. }
  destruct a1; simpl; auto.
- destruct (e!i); auto using erel_set_var.
- destruct (var_base a1) as [[] | ]; auto.
Qed.

Lemma erel_deliver: forall rh A sg Ea E e al oa o,
  erel rh A Ea E -> vrel rh A oa o ->
  erel rh A (fst (deliver sg Ea e al oa)) (fst (deliver sg E e al o))
  /\ vrel rh A (snd (deliver sg Ea e al oa)) (snd (deliver sg E e al o)).
Proof.
  intros * X V. unfold deliver. destruct (sig_out sg); simpl; auto.
  split; [ | reflexivity]. destruct (out_var e al n); auto using erel_set_var.
Qed.
