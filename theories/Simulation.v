(** * Abstract ghost states

  The checker works on ledgers and variable maps of its own, called abstract
  here, that stand for many possible ghost states of a real execution. This file
  relates the two and shows that the ghost operations preserve the relation:
  whatever succeeds on the abstract side succeeds on the real one.

  The relation is a renaming of handles and resources, and constrains only
  _usable_ abstract handles: those that still own or borrow a live resource. A
  handle that was moved from, or whose resource was dropped, says nothing about
  the real state. This is safe since every operation on it is a violation, and
  it lets such a handle stand for "unknown".

  A usable abstract handle promises less than the real one may allow:
  - an abstract borrower may stand for a real owner, as when a function is given a
    borrow by a caller that owns the resource;
  - it may stand for nothing at all, as when a function that returns a new
    resource returns [NULL] instead. *)

From compcert Require Import Coqlib Maps AST.
From compcert Require Import Ctypes Cop Clight.
From Verown Require Import Loose.
From Verown Require Import Ownership ClightMonitor.

Ltac positives := unfold Ple, Plt in *; lia.

(** ** Usable handles *)

Definition active (s: status) : bool :=
  match s with Moved _ => false | _ => true end.

Definition is_owner (s: status) : bool :=
  match s with Owner _ => true | _ => false end.

(** An owner, or a borrower that stands for one and may prune its resource. *)

Definition exclusive (s: status) : bool :=
  match s with Owner _ | Lent _ => true | _ => false end.

Lemma owner_exclusive: forall s, is_owner s = true -> exclusive s = true.
Proof. destruct s; simpl; auto. Qed.

Definition usable_status (L: ledger) (s: status) : bool :=
  active s && is_live (own L) (status_resource s).

Definition usable (L: ledger) (h: handle) : Prop :=
  exists s, (handles (own L))!h = Some s /\ usable_status L s = true.

Definition known (L: ledger) (h: handle) : Prop := (handles (own L))!h <> None.

(** ** The relation *)

Definition bounded (L: ledger) : Prop :=
  (forall h, Ple (next L) h -> (handles (own L))!h = None)
  /\ (forall r, Ple (next L) r -> (live (own L))!r = None)
  /\ (forall h s, (handles (own L))!h = Some s -> Plt (status_resource s) (next L)).

(** What the current function must respect.
  - [keep_handle] and [keep_resource] are what its callers still rely on: it must
    leave them as they are.
  - [pin = Some (r, o)] says what the abstract resource [r] stands for, throughout
    the function: [o], or nothing if [o = None]. *)

Record context : Type := mk_context {
  keep_handle : handle -> Prop;
  keep_resource : resource -> Prop;
  pin : option (resource * option resource)
}.

Definition no_context : context := mk_context (fun _ => False) (fun _ => False) None.

(** The abstract handle [h] is usable, has status [s], and stands for [h']. *)

Definition tracks (rh: handle -> option handle) (A: ledger)
                  (h: handle) (s: status) (h': handle) : Prop :=
  (handles (own A))!h = Some s /\ usable_status A s = true /\ rh h = Some h'.

(** The real status [s'] allows everything that the abstract one [s] does. *)

Definition backs (rr: resource -> resource) (s s': status) : Prop :=
  status_resource s' = rr (status_resource s) /\ active s' = true
  /\ (exclusive s = true -> is_owner s' = true).

Record rel (C: context) (rh: handle -> option handle) (rr: resource -> resource)
           (A L: ledger) : Prop := {
  rel_bounded: bounded A;
  rel_inv: inv L;
  rel_status: forall h s h', tracks rh A h s h' ->
    exists s', (handles (own L))!h' = Some s' /\ backs rr s s'
               /\ (live (own L))!(rr (status_resource s)) = Some true;
  rel_unique: forall h1 s1 h1' h2 s2 h2',
    tracks rh A h1 s1 h1' -> exclusive s1 = true -> tracks rh A h2 s2 h2' ->
    rr (status_resource s1) = rr (status_resource s2) ->
    status_resource s1 = status_resource s2;
  (* A borrower stands for something only if the owner does. *)
  rel_owned: forall h0 s0 h s h', (handles (own A))!h0 = Some s0 -> usable_status A s0 = true -> exclusive s0 = true ->
    tracks rh A h s h' -> status_resource s = status_resource s0 -> exists h0', rh h0 = Some h0';
  (* No borrower that a caller relies on would end if the resource is pruned. *)
  rel_shut: forall h s h', tracks rh A h s h' -> exclusive s = true ->
    forall h0, keep_handle C h0 -> (handles (own L))!h0 <> Some (Borrower (rr (status_resource s)));
  rel_free: forall h s h', tracks rh A h s h' -> is_owner s = true ->
    ~ keep_handle C h' /\ ~ keep_resource C (rr (status_resource s));
  rel_kept: (forall h, keep_handle C h -> Plt h (next L))
            /\ (forall r, keep_resource C r -> Plt r (next L));
  rel_pin: forall r o, pin C = Some (r, o) ->
    Plt r (next A)
    /\ forall h s h', tracks rh A h s h' -> status_resource s = r -> o = Some (rr r)
}.

(** The abstract value [oa] stands for the real one [o]. *)

Definition vrel (rh: handle -> option handle) (A: ledger) (oa o: option handle) : Prop :=
  match oa with
  | None => o = None
  | Some h => known A h /\ (usable A h -> o = rh h)
  end.

(** From one abstract state to a later one, handles stay known, no handle becomes
  usable again, and what usable ones stand for does not change. *)

Definition later (rh rh': handle -> option handle) (A A': ledger) : Prop :=
  forall h, known A h -> known A' h /\ (usable A' h -> usable A h /\ rh' h = rh h).

(** From one real ledger to a later one, what must be kept is kept. *)

Definition respects (C: context) (L L': ledger) : Prop :=
  (forall h, keep_handle C h -> (handles (own L'))!h = (handles (own L))!h)
  /\ (forall r, keep_resource C r -> (live (own L'))!r = (live (own L))!r)
  /\ Ple (next L) (next L').

Lemma respects_refl: forall C L, respects C L L.
Proof. intros; split; [ | split]; auto. apply Ple_refl. Qed.

Lemma respects_trans: forall C L1 L2 L3,
  respects C L1 L2 -> respects C L2 L3 -> respects C L1 L3.
Proof.
  intros C L1 L2 L3 (A1 & B1 & N1) (A2 & B2 & N2). split; [ | split].
- intros. rewrite A2, A1; auto.
- intros. rewrite B2, B1; auto.
- eapply Ple_trans; eauto.
Qed.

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
  rewrite B in H. discriminate. positives.
Qed.

Lemma live_bound: forall A r b, bounded A -> (live (own A))!r = Some b -> Plt r (next A).
Proof.
  intros A r b (_ & B & _) H. destruct (plt r (next A)); auto.
  rewrite B in H. discriminate. positives.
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

(** ** Changing one side of the relation *)

(** The abstract state may forget. *)

Lemma rel_forget: forall C rh rr A A' L,
  rel C rh rr A L -> bounded A' -> Ple (next A) (next A') ->
  (forall h s, (handles (own A'))!h = Some s -> usable_status A' s = true ->
     (handles (own A))!h = Some s /\ usable_status A s = true) ->
  rel C rh rr A' L.
Proof.
  intros * R B N OLD.
  assert (T: forall h s h', tracks rh A' h s h' -> tracks rh A h s h').
  { intros h s h' (X & Y & Z). destruct (OLD _ _ X Y). split; auto. }
  destruct R. constructor; eauto.
- intros h0 s0 h s h' X Y. destruct (OLD _ _ X Y). eauto.
- intros r o P. destruct (rel_pin0 _ _ P) as [P1 P2]. split; eauto.
  positives.
Qed.

(** The real state may change, except for what the abstract one relies on. *)

Lemma rel_real: forall C rh rr A L L',
  rel C rh rr A L -> inv L' -> Ple (next L) (next L') ->
  (forall h s h', tracks rh A h s h' ->
     (handles (own L'))!h' = (handles (own L))!h'
     /\ (live (own L'))!(rr (status_resource s)) = (live (own L))!(rr (status_resource s))) ->
  (forall h r, keep_handle C h -> (handles (own L'))!h = Some (Borrower r) -> (handles (own L))!h = Some (Borrower r)) ->
  rel C rh rr A L'.
Proof.
  intros * R I N SAME KEPT. destruct R. constructor; auto.
- intros h s h' T. destruct (SAME _ _ _ T) as [-> ->]. exact (rel_status0 _ _ _ T).
- intros h s h' T X h0 K Q. eapply rel_shut0; eauto.
- destruct rel_kept0 as [K1 K2]. split; intros x P;
  [apply K1 in P | apply K2 in P]; positives.
Qed.

(** Updating the renamings at the next fresh name. *)

Definition upd {T} (f: positive -> T) (x: positive) (y: T) : positive -> T :=
  fun z => if peq z x then y else f z.

Lemma upd_same: forall T (f: positive -> T) x y, upd f x y x = y.
Proof. unfold upd; intros. apply peq_true. Qed.

Lemma upd_other: forall T (f: positive -> T) x y z, z <> x -> upd f x y z = f z.
Proof. unfold upd; intros. apply peq_false; auto. Qed.

(** The abstract state may get a new handle, standing for [o]. *)

Lemma rel_new: forall C rh rr rr' A A' L s o,
  rel C rh rr A L -> bounded A' -> next A' = Pos.succ (next A) ->
  (handles (own A'))!(next A) = Some s ->
  (forall h s, h <> next A -> (handles (own A'))!h = Some s -> usable_status A' s = true ->
     (handles (own A))!h = Some s /\ usable_status A s = true) ->
  (forall h, known A h -> known A' h) ->
  (forall r, Plt r (next A) -> rr' r = rr r) ->
  (forall h', o = Some h' ->
     (exists s', (handles (own L))!h' = Some s' /\ backs rr' s s'
                 /\ (live (own L))!(rr' (status_resource s)) = Some true)
     /\ (forall h2 s2 h2', tracks rh A h2 s2 h2' -> exclusive s = true \/ exclusive s2 = true ->
           usable_status A' s2 = true ->
           rr' (status_resource s) = rr (status_resource s2) ->
           status_resource s = status_resource s2)
     /\ (forall h2 s2, (handles (own A))!h2 = Some s2 -> usable_status A s2 = true -> usable_status A' s2 = true -> exclusive s2 = true ->
           status_resource s = status_resource s2 -> exists h2', rh h2 = Some h2')
     /\ (exclusive s = true -> forall h0, keep_handle C h0 -> (handles (own L))!h0 <> Some (Borrower (rr' (status_resource s))))
     /\ (is_owner s = true ->
           ~ keep_handle C h' /\ ~ keep_resource C (rr' (status_resource s)))
     /\ (forall r x, pin C = Some (r, x) -> status_resource s = r -> x = Some (rr' r))) ->
  (exclusive s = true -> forall h2 s2, (handles (own A))!h2 = Some s2 -> usable_status A' s2 = true ->
     status_resource s2 <> status_resource s) ->
  rel C (upd rh (next A) o) rr' A' L
  /\ later rh (upd rh (next A) o) A A'
  /\ vrel (upd rh (next A) o) A' (Some (next A)) o.
Proof.
  intros * R B NX HN OLD KN RR NEW ALONE. pose proof R as R0. destruct R0.
  assert (LT: forall h s, (handles (own A))!h = Some s ->
              h <> next A /\ rr' (status_resource s) = rr (status_resource s)).
  { intros h s1 X. split.
    intro; subst h. apply known_bound in X; auto. positives.
    apply RR. destruct rel_bounded0 as (_ & _ & B3). eauto. }
  assert (T: forall h s1 h', tracks (upd rh (next A) o) A' h s1 h' ->
     (h = next A /\ s1 = s /\ o = Some h')
     \/ (h <> next A /\ tracks rh A h s1 h' /\ usable_status A' s1 = true
         /\ rr' (status_resource s1) = rr (status_resource s1))).
  { intros h s1 h' (X & Y & Z). destruct (peq h (next A)).
    - left. subst h. rewrite upd_same in Z. split; [auto | split]; congruence.
    - right. rewrite upd_other in Z by auto. destruct (OLD _ _ n X Y) as [X' Y'].
      repeat split; auto. eapply LT; eauto. }
  split; [ | split].
- constructor; auto.
  + intros h s1 h' X. destruct (T _ _ _ X) as [(-> & -> & ->) | (_ & X' & _ & E)].
    * apply NEW; auto.
    * unfold backs. rewrite E. apply rel_status0 in X'. exact X'.
  + intros * X1 O1 X2 EQ.
    destruct (T _ _ _ X1) as [(-> & -> & E1) | (_ & Y1 & U1 & E1)];
    destruct (T _ _ _ X2) as [(-> & -> & E2) | (_ & Y2 & U2 & E2)]; auto.
    * destruct (NEW _ E1) as (_ & N & _). eapply N; eauto. congruence.
    * destruct (NEW _ E2) as (_ & N & _). symmetry. eapply N; eauto. congruence.
    * eapply rel_unique0 with (1 := Y1); eauto. congruence.
  + intros h0 s0 h s1 h' X0 Y0 O X Q. destruct (peq h0 (next A)) as [-> | NE].
    * rewrite HN in X0. inv X0. rewrite upd_same.
      destruct (T _ _ _ X) as [(-> & -> & E) | (_ & (Y1 & Y2 & _) & U & _)]; [eauto | ].
      exfalso. eapply ALONE; eauto.
    * rewrite upd_other by auto. destruct (OLD _ _ NE X0 Y0) as [X1 Y1].
      destruct (T _ _ _ X) as [(-> & -> & E) | (_ & Y & _ & _)]; [ | eauto].
      destruct (NEW _ E) as (_ & _ & N & _). eauto.
  + intros h s1 h' X O h0 K. destruct (T _ _ _ X) as [(-> & -> & E) | (_ & Y & _ & E)].
    * destruct (NEW _ E) as (_ & _ & _ & N & _). auto.
    * rewrite E. eauto.
  + intros h s1 h' X O. destruct (T _ _ _ X) as [(-> & -> & E) | (_ & Y & _ & E)].
    * destruct (NEW _ E) as (_ & _ & _ & _ & N & _). auto.
    * rewrite E. eauto.
  + intros r x P. destruct (rel_pin0 _ _ P) as [P1 P2]. split. positives.
    intros h s1 h' X Q. destruct (T _ _ _ X) as [(-> & -> & E) | (_ & Y & _ & E)].
    * destruct (NEW _ E) as (_ & _ & _ & _ & _ & N). eauto.
    * rewrite RR by auto. eauto.
- intros h K. split; auto. intros (s1 & X & Y).
  unfold known in K. destruct ((handles (own A))!h) as [s2 | ] eqn:Z; [ | congruence].
  destruct (LT _ _ Z) as [N _]. destruct (OLD _ _ N X Y) as [X' Y'].
  split. exists s1; split; congruence. apply upd_other; auto.
- simpl. split. unfold known; congruence. intros _. rewrite upd_same; auto.
Qed.

(** ** Simulation of ghost operations *)

(** [simulates C Q ma m]: from related ledgers, if [ma] succeeds on the abstract
  one, then [m] succeeds on the real one, with related results. *)

Definition result_rel (A B: Type) := (handle -> option handle) -> ledger -> A -> B -> Prop.

Definition simulates {X Y} (C: context) (rh: handle -> option handle)
    (rr: resource -> resource) (A L: ledger)
    (Q: result_rel X Y) (ma: M X) (m: M Y) : Prop :=
  forall x A', ma A = Ok (x, A') ->
  exists rh' rr' y L',
    m L = Ok (y, L') /\ rel C rh' rr' A' L' /\ later rh rh' A A' /\ respects C L L'
    /\ Q rh' A' x y.

Definition any {X Y} : result_rel X Y := fun _ _ _ _ => True.

Lemma sim_ret: forall X Y (Q: result_rel X Y) C rh rr A L x y,
  rel C rh rr A L -> Q rh A x y -> simulates C rh rr A L Q (ret x) (ret y).
Proof.
  intros * R q x' A' E. inv E. exists rh, rr, y, L; auto using later_refl, respects_refl.
Qed.

Lemma sim_bind: forall X Y X' Y' (Q: result_rel X Y) (Q': result_rel X' Y')
    C rh rr A L ma m fa f,
  simulates C rh rr A L Q ma m ->
  (forall rh1 rr1 A1 L1 x y, rel C rh1 rr1 A1 L1 -> later rh rh1 A A1 -> Q rh1 A1 x y ->
     simulates C rh1 rr1 A1 L1 Q' (fa x) (f y)) ->
  simulates C rh rr A L Q' (bind ma fa) (bind m f).
Proof.
  intros * S1 S2 x' A' E. unfold bind in E.
  destruct (ma A) as [[x A1] | ] eqn:MA; try discriminate.
  destruct (S1 _ _ MA) as (rh1 & rr1 & y & L1 & M1 & R1 & X1 & P1 & Q1).
  destruct (S2 _ _ _ _ _ _ R1 X1 Q1 _ _ E) as (rh2 & rr2 & y' & L2 & M2 & R2 & X2 & P2 & Q2).
  exists rh2, rr2, y', L2. unfold bind. rewrite M1.
  eauto 8 using later_trans, respects_trans.
Qed.

(** What a usable abstract handle says about the value it stands for. *)

Lemma vrel_usable: forall rh A h s o,
  vrel rh A (Some h) o -> (handles (own A))!h = Some s -> usable_status A s = true ->
  o = None \/ exists h', o = Some h' /\ tracks rh A h s h'.
Proof.
  intros * [_ U] H US. rewrite U by (exists s; auto).
  destruct (rh h) as [h' | ] eqn:X; auto. right; exists h'; repeat split; auto.
Qed.

Lemma backs_usable: forall rr s s' L,
  backs rr s s' -> (live (own L))!(rr (status_resource s)) = Some true ->
  usable_status L s' = true.
Proof.
  intros * (E & AC & _) LV. apply usable_status_intro; auto. congruence.
Qed.

Lemma vrel_known: forall rh A h o, vrel rh A (Some h) o ->
  exists s, (handles (own A))!h = Some s.
Proof.
  intros * [K _]. unfold known in K. destruct ((handles (own A))!h); eauto. congruence.
Qed.

(** *** Use *)

Lemma use_inv: forall A h s x A', (handles (own A))!h = Some s ->
  use (Some h) A = Ok (x, A') ->
  usable_status A s = true /\ own A' = own A /\ next A' = next A.
Proof.
  intros * H E.
  assert (US: usable_status A s = true).
  { simpl in E. rewrite H in E. unfold emit in E.
    destruct (ostep _ _) eqn:S; try discriminate. eapply ok_usable; eauto. }
  follow (use_ok _ _ _ H US) E. auto.
Qed.

Lemma same_own: forall C rh rr A A' L, rel C rh rr A L ->
  own A' = own A -> next A' = next A -> rel C rh rr A' L /\ later rh rh A A'.
Proof.
  intros * R O N. split.
- eapply rel_forget; eauto.
  destruct R. unfold bounded. rewrite O, N. auto.
  rewrite N; apply Ple_refl.
  unfold usable_status. rewrite O. auto.
- intros h K. unfold known, usable, usable_status in *. rewrite O. auto.
Qed.

Lemma sim_use: forall C rh rr A L oa o,
  rel C rh rr A L -> vrel rh A oa o -> simulates C rh rr A L any (use oa) (use o).
Proof.
  intros * R V x A' E. destruct oa as [h | ].
- destruct (vrel_known _ _ _ _ V) as [s H].
  destruct (use_inv _ _ _ _ _ H E) as (US & O & N).
  destruct (same_own _ _ _ _ _ _ R O N) as [R' LT].
  destruct (vrel_usable _ _ _ _ _ V H US) as [-> | (h' & -> & T)].
  + exists rh, rr, tt, L. simpl. unfold any. auto using respects_refl.
  + destruct (rel_status _ _ _ _ _ R _ _ _ T) as (s' & H' & BK & LV).
    pose proof (use_ok _ _ _ H' (backs_usable _ _ _ _ BK LV)) as E'.
    exists rh, rr, tt. eexists. split; [exact E' | ]. split; [ | split; [ | split]].
    * eapply rel_real; eauto. eapply safe_inv; [apply safe_use | apply R | exact E'].
      apply Ple_refl.
    * auto.
    * split; [ | split]; simpl; auto. apply Ple_refl.
    * exact I.
- simpl in V. subst o. inv E. exists rh, rr, tt, L. simpl. unfold any.
  auto using later_refl, respects_refl.
Qed.

(** *** Drop *)

Lemma drop_inv: forall A h s x A', (handles (own A))!h = Some s ->
  drop (Some h) A = Ok (x, A') ->
  exists r, s = Owner r /\ (live (own A))!r = Some true
            /\ own A' = set_live r false (own A) /\ next A' = next A.
Proof.
  intros * H E.
  assert (US: usable_status A s = true).
  { simpl in E. rewrite H in E. unfold emit in E.
    destruct (ostep _ _) eqn:S; try discriminate. eapply ok_usable; eauto. }
  assert (OW: exists r, s = Owner r).
  { simpl in E. rewrite H in E. unfold emit in E. simpl in E. rewrite H in E.
    destruct s; try discriminate; eauto. }
  destruct OW as [r ->]. destruct (usable_status_inv _ _ US) as [_ LV]. simpl in LV.
  follow (drop_ok _ _ _ H LV) E. exists r; auto.
Qed.

(** An abstract resource may be given up, whatever happens to the real one. *)

Lemma killed: forall A A' r, bounded A -> (live (own A))!r = Some true ->
  own A' = set_live r false (own A) -> next A' = next A ->
  bounded A'
  /\ (forall s, usable_status A' s = true ->
        usable_status A s = true /\ status_resource s <> r)
  /\ (forall s, usable_status A s = true -> status_resource s <> r ->
        usable_status A' s = true)
  /\ (forall rh, later rh rh A A').
Proof.
  intros * B LV O N.
  assert (P: forall s, usable_status A' s = true ->
        usable_status A s = true /\ status_resource s <> r).
  { intros s US. apply usable_status_inv in US. destruct US as [AC LV0].
    rewrite O in LV0. simpl in LV0. rewrite PTree.gsspec in LV0.
    destruct peq; try discriminate. split; auto. apply usable_status_intro; auto. }
  split; [ | split; [auto | split]].
- pose proof (live_bound _ _ _ B LV) as LT. destruct B as (B1 & B2 & B3).
  unfold bounded. rewrite O, N. split; [auto | split]; simpl; auto.
  intros r0 Q. rewrite PTree.gso; auto. intro; subst. positives.
- intros s US NE. apply usable_status_inv in US. destruct US.
  apply usable_status_intro; auto. rewrite O; simpl. rewrite PTree.gso; auto.
- intros rh h K. unfold known in *. rewrite O. split; auto.
  intros (s & X & Y). split; auto. rewrite O in X. apply P in Y. exists s; tauto.
Qed.

Lemma rel_kill: forall C rh rr A A' L r, rel C rh rr A L ->
  (live (own A))!r = Some true ->
  own A' = set_live r false (own A) -> next A' = next A ->
  rel C rh rr A' L /\ later rh rh A A'
  /\ (forall h s h', tracks rh A' h s h' -> tracks rh A h s h' /\ status_resource s <> r).
Proof.
  intros * R LV O N.
  destruct (killed _ _ _ (rel_bounded _ _ _ _ _ R) LV O N) as (B & P & _ & LT).
  split; [ | split; auto].
- eapply rel_forget; eauto. rewrite N; apply Ple_refl.
  intros h s X Y. rewrite O in X. apply P in Y. tauto.
- intros h s h' (X & Y & Z). rewrite O in X. apply P in Y. unfold tracks. tauto.
Qed.

(** What real statuses say about abstract ones, after a resource is given up. *)

Lemma apart: forall C rh rr A L h r h' h2 s2 h2',
  rel C rh rr A L -> tracks rh A h (Owner r) h' -> tracks rh A h2 s2 h2' ->
  status_resource s2 <> r -> h2' <> h' /\ rr (status_resource s2) <> rr r.
Proof.
  intros * R T T2 NE.
  assert (X: rr (status_resource s2) <> rr r).
  { intro Q. apply NE. symmetry. symmetry in Q.
    apply (rel_unique _ _ _ _ _ R _ _ _ _ _ _ T eq_refl T2 Q). }
  split; auto. intro; subst h2'.
  destruct (rel_status _ _ _ _ _ R _ _ _ T) as (s' & P1 & (Q1 & _) & _).
  destruct (rel_status _ _ _ _ _ R _ _ _ T2) as (s'' & P2 & (Q2 & _) & _).
  simpl in Q1. congruence.
Qed.

Lemma sim_drop: forall C rh rr A L oa o,
  rel C rh rr A L -> vrel rh A oa o -> simulates C rh rr A L any (drop oa) (drop o).
Proof.
  intros * R V x A' E. destruct oa as [h | ].
- destruct (vrel_known _ _ _ _ V) as [s H].
  destruct (drop_inv _ _ _ _ _ H E) as (r & -> & LV & O & N).
  assert (US: usable_status A (Owner r) = true) by (apply usable_status_intro; auto).
  destruct (rel_kill _ _ _ _ _ _ _ R LV O N) as (R' & LT & OLD).
  destruct (vrel_usable _ _ _ _ _ V H US) as [-> | (h' & -> & T)].
  + exists rh, rr, tt, L. simpl. unfold any. auto using respects_refl.
  + destruct (rel_status _ _ _ _ _ R _ _ _ T) as (s' & H' & (E1 & _ & E2) & LV').
    specialize (E2 eq_refl). destruct s' as [r' | | |]; try discriminate.
    simpl in E1, LV'. subst r'.
    pose proof (drop_ok _ _ _ H' LV') as E'.
    destruct (rel_free _ _ _ _ _ R _ _ _ T eq_refl) as [_ FR]. simpl in FR.
    exists rh, rr, tt. eexists. split; [exact E' | ]. split; [ | split; [auto | split]].
    * eapply rel_real; eauto. eapply safe_inv; [apply safe_drop | apply R | exact E'].
      apply Ple_refl.
      simpl. intros h2 s2 h2' T2. split; auto. apply OLD in T2. destruct T2 as [T2 NE].
      apply PTree.gso. exact (proj2 (apart _ _ _ _ _ _ _ _ _ _ _ R T T2 NE)).
    * split; [ | split]; simpl; auto. 2: apply Ple_refl.
      intros r0 K. apply PTree.gso. congruence.
    * exact I.
- simpl in V. subst o. inv E. exists rh, rr, tt, L. simpl. unfold any.
  auto using later_refl, respects_refl.
Qed.

(** *** New resources *)

(** The abstract ledger after adding a handle to a new resource. *)

Definition with_new (mk: resource -> status) (A: ledger) (hist: list event) : ledger :=
  mk_ledger (set_handle (next A) (mk (next A)) (set_live (next A) true (own A)))
            hist (Pos.succ (next A)).

Lemma new_resource: forall mk C rh rr A L o ho hist,
  rel C rh rr A L ->
  (forall r, status_resource (mk r) = r /\ active (mk r) = true) ->
  (forall h', o = Some h' ->
     exists s', (handles (own L))!h' = Some s'
     /\ active s' = true /\ status_resource s' = ho
     /\ (exclusive (mk (next A)) = true -> is_owner s' = true)
     /\ (live (own L))!ho = Some true
     /\ (forall h2 s2 h2', tracks rh A h2 s2 h2' ->
           exclusive (mk (next A)) = true \/ exclusive s2 = true ->
           ho <> rr (status_resource s2))
     /\ (exclusive (mk (next A)) = true -> forall h0, keep_handle C h0 -> (handles (own L))!h0 <> Some (Borrower ho))
     /\ (is_owner (mk (next A)) = true -> ~ keep_handle C h' /\ ~ keep_resource C ho)) ->
  let A' := with_new mk A hist in
  let rh' := upd rh (next A) o in
  let rr' := upd rr (next A) ho in
  rel C rh' rr' A' L /\ later rh rh' A A' /\ vrel rh' A' (Some (next A)) o.
Proof.
  intros * R MK NEW. destruct (MK (next A)) as [MK1 MK2].
  destruct (rel_bounded _ _ _ _ _ R) as (B1 & B2 & B3).
  apply rel_new with (rr := rr) (s := mk (next A)); auto.
- split; [ | split]; simpl.
  + intros h P. rewrite PTree.gso. apply B1. positives. intro; subst; positives.
  + intros r P. rewrite PTree.gso. apply B2. positives. intro; subst; positives.
  + intros h s X. rewrite PTree.gsspec in X. destruct peq.
    inv X. rewrite MK1. positives. apply B3 in X. positives.
- simpl. apply PTree.gss.
- simpl. intros h s N X US. rewrite PTree.gso in X by auto. split; auto.
  apply usable_status_inv in US. destruct US as [AC LV]. simpl in LV.
  apply usable_status_intro; auto. rewrite PTree.gso in LV; auto.
  apply B3 in X. intro Q; rewrite Q in X. positives.
- unfold known; simpl. intros h K. rewrite PTree.gsspec. destruct peq; auto. congruence.
- intros r P. apply upd_other. intro; subst; positives.
- intros h' E. destruct (NEW _ E) as (s' & P1 & P2 & P3 & P4 & P5 & P6 & P8 & P7).
  unfold backs. rewrite MK1, upd_same. split; [ | split; [ | split; [ | split; [ | split]]]]; auto.
  + exists s'; auto.
  + intros h2 s2 h2' T O _ Q. exfalso. eapply P6; eauto.
  + intros h2 s2 X _ _ _ Q. apply B3 in X. rewrite <- Q in X. positives.
  + intros r x P Q. subst r. destruct (rel_pin _ _ _ _ _ R _ _ P). positives.
- intros _ h2 s2 X _ Q. rewrite MK1 in Q. apply B3 in X. rewrite Q in X. positives.
Qed.

Lemma acquire_new: forall A, bounded A ->
  acquire A = Ok (Some (next A), with_new Owner A (history A ++ EAcquire (next A) (next A) :: nil)).
Proof. exact acquire_ok. Qed.

Lemma sim_acquire: forall C rh rr A L,
  rel C rh rr A L -> simulates C rh rr A L vrel acquire acquire.
Proof.
  intros * R x A' E.
  follow (acquire_new _ (rel_bounded _ _ _ _ _ R)) E.
  pose proof (rel_inv _ _ _ _ _ R) as IL. pose proof (inv_bounded _ IL) as BL.
  pose proof (acquire_ok _ BL) as E'.
  match type of E' with _ = Ok (_, ?l) => set (L' := l) in * end.
  assert (R': rel C rh rr A L').
  { eapply rel_real; eauto. eapply safe_inv; [apply safe_acquire | exact IL | exact E'].
    unfold L'; simpl; positives.
    intros h s h' T. destruct (rel_status _ _ _ _ _ R _ _ _ T) as (s' & X & _ & Y).
    apply known_bound in X; auto. apply live_bound in Y; auto.
    unfold L'; simpl. split; apply PTree.gso; intro Q; rewrite Q in *; positives.
    intros h r K. unfold L'; simpl. rewrite PTree.gso; auto.
    apply (proj1 (rel_kept _ _ _ _ _ R)) in K. intro; subst; positives. }
  destruct (rel_kept _ _ _ _ _ R) as [K1 K2].
  destruct (new_resource Owner C rh rr A L' (Some (next L)) (next L)
              (history A ++ EAcquire (next A) (next A) :: nil) R')
    as (R2 & LT & V); auto.
  { intros h' Q; inv Q. exists (Owner (next L)). unfold L'; simpl.
    rewrite !PTree.gss. do 5 (split; [auto | ]). split.
    - intros h2 s2 h2' T _ Q. destruct (rel_status _ _ _ _ _ R _ _ _ T) as (s' & _ & _ & Y).
      apply live_bound in Y; auto. rewrite <- Q in Y. positives.
    - split. { intros _ h0 K. rewrite PTree.gso by (apply K1 in K; intro; subst; positives).
        intros Q. apply (proj2 (proj2 BL)) in Q. simpl in Q. positives. }
      intros _. split; intro Q; [apply K1 in Q | apply K2 in Q]; positives. }
  do 4 eexists. split; [exact E' | ]. split; [exact R2 | ]. split; [exact LT | ].
  split; [ | exact V]. unfold L'. split; [ | split]; simpl.
- intros h K. apply PTree.gso. apply K1 in K. intro; subst; positives.
- intros r K. apply PTree.gso. apply K2 in K. intro; subst; positives.
- positives.
Qed.

(** *** Move

  The checker is stricter than the monitor: a move ends the borrows of the
  resource, as in Rust. In the monitor, a borrow survives until the resource is
  dropped. The reason is that a function may return the pointer it was given, and
  claim that it is a borrow. The monitor sees the same handle, and rejects its use
  once the owner has moved. *)

Definition strict_move (oh: option handle) : M (option handle) :=
  bind (drop oh) (fun _ => match oh with None => ret None | Some _ => acquire end).

Lemma sim_move: forall C rh rr A L oa o,
  rel C rh rr A L -> vrel rh A oa o ->
  simulates C rh rr A L vrel (strict_move oa) (move o).
Proof.
  intros * R V x A' E. unfold strict_move, bind in E.
  destruct (drop oa A) as [[u A1] | ] eqn:D; try discriminate.
  destruct oa as [h | ].
- destruct (vrel_known _ _ _ _ V) as [s H].
  destruct (drop_inv _ _ _ _ _ H D) as (r & -> & LV & O & N).
  assert (US: usable_status A (Owner r) = true) by (apply usable_status_intro; auto).
  destruct (rel_kill _ _ _ _ _ _ _ R LV O N) as (R1 & LT1 & OLD).
  follow (acquire_new _ (rel_bounded _ _ _ _ _ R1)) E.
  destruct (vrel_usable _ _ _ _ _ V H US) as [-> | (h' & -> & T)].
  + destruct (new_resource Owner C rh rr A1 L None 1%positive
              (history A1 ++ EAcquire (next A1) (next A1) :: nil) R1)
      as (R2 & LT & V2); auto. discriminate.
    do 4 eexists. split; [reflexivity | ]. split; [exact R2 | ].
    split; [eapply later_trans; eauto | ]. split; [apply respects_refl | exact V2].
  + destruct (rel_status _ _ _ _ _ R _ _ _ T) as (s' & H' & (E1 & _ & E2) & LV').
    specialize (E2 eq_refl). destruct s' as [r' | | |]; try discriminate.
    simpl in E1, LV'. subst r'.
    pose proof (rel_inv _ _ _ _ _ R) as IL. pose proof (inv_bounded _ IL) as BL.
    pose proof (move_ok _ _ _ BL H' LV') as E'.
    destruct (rel_free _ _ _ _ _ R _ _ _ T eq_refl) as [FH FR]. simpl in FR.
    destruct (rel_kept _ _ _ _ _ R) as [K1 K2].
    match type of E' with _ = Ok (_, ?l) => set (L' := l) in * end.
    assert (NH: h' <> next L) by (apply known_bound in H'; auto; intro; subst; positives).
    assert (R': rel C rh rr A1 L').
    { eapply rel_real; eauto. eapply safe_inv; [apply safe_move | exact IL | exact E'].
      unfold L'; simpl; positives.
      intros h2 s2 h2' T2. apply OLD in T2. destruct T2 as [T2 NE].
      destruct (apart _ _ _ _ _ _ _ _ _ _ _ R T T2 NE) as [N1 N2].
      destruct (rel_status _ _ _ _ _ R _ _ _ T2) as (s'' & X & _ & _).
      apply known_bound in X; auto.
      unfold L'; simpl. split; auto. rewrite !PTree.gso; auto.
      intro; subst; positives.
      intros h2 r2 K. unfold L'; simpl. rewrite !PTree.gso; auto. congruence.
      apply K1 in K. intro; subst; positives. }
    destruct (new_resource Owner C rh rr A1 L' (Some (next L)) (rr r)
              (history A1 ++ EAcquire (next A1) (next A1) :: nil) R')
      as (R2 & LT & V2); auto.
    { intros h0 Q; inv Q. exists (Owner (rr r)). unfold L'; simpl.
      rewrite PTree.gss. do 5 (split; [auto | ]). split.
      - intros h2 s2 h2' T2 _ Q. apply OLD in T2. destruct T2 as [T2 NE].
        destruct (apart _ _ _ _ _ _ _ _ _ _ _ R T T2 NE) as [_ N2]. congruence.
      - split. { intros _ h2 K. rewrite !PTree.gso; [ | congruence | apply K1 in K; intro; subst; positives].
          exact (rel_shut _ _ _ _ _ R _ _ _ T eq_refl _ K). }
        intros _. split; auto. intro Q; apply K1 in Q; positives. }
    do 4 eexists. split; [exact E' | ]. split; [exact R2 | ].
    split; [eapply later_trans; eauto | ]. split; [ | exact V2].
    unfold L'. split; [ | split]; simpl; auto.
    * intros h0 K. rewrite !PTree.gso; auto. congruence.
      apply K1 in K. intro; subst; positives.
    * positives.
- simpl in V. subst o. simpl in D. inv D. inv E. exists rh, rr, None, L. simpl.
  auto using later_refl, respects_refl.
Qed.

(** *** Prune

  The checker allows this only if the function can rely on it that nobody else needs the borrows that end: it owns the resource,
  or its caller lent it for this. *)

Definition alone (A: ledger) (r: resource) : bool :=
  existsb (fun x => exclusive (snd x) && peq (status_resource (snd x)) r) (PTree.elements (handles (own A))).

Definition strict_prune (oh: option handle) : M unit := fun A =>
  match oh with
  | Some h =>
      match (handles (own A))!h with
      | Some s => if alone A (status_resource s) then prune oh A else Bad (PruneOfBorrow h)
      | None => Ok (tt, A)
      end
  | None => Ok (tt, A)
  end.

Lemma alone_inv: forall A r, alone A r = true ->
  exists h s, (handles (own A))!h = Some s /\ exclusive s = true /\ status_resource s = r.
Proof.
  unfold alone; intros A r H. apply existsb_exists in H. destruct H as ([h s] & I & E).
  apply PTree.elements_complete in I. apply andb_true_iff in E. destruct E as [E1 E2].
  apply proj_sumbool_true in E2. eauto.
Qed.

Lemma prune_ok: forall L h s, (handles (own L))!h = Some s -> usable_status L s = true ->
  prune (Some h) L = Ok (tt, mk_ledger (prune_handles h (status_resource s) (own L))
                                       (history L ++ EPrune h (status_resource s) :: nil) (next L)).
Proof.
  intros. simpl. rewrite H. unfold emit. simpl. rewrite H.
  apply usable_status_inv in H0. destruct H0 as [AC LV].
  destruct s; simpl in *; try discriminate; rewrite peq_same; simpl;
  unfold is_live; rewrite LV; auto.
Qed.

Lemma prune_inv: forall A h s x A', (handles (own A))!h = Some s ->
  prune (Some h) A = Ok (x, A') ->
  usable_status A s = true /\ own A' = prune_handles h (status_resource s) (own A) /\ next A' = next A.
Proof.
  intros * H E.
  assert (US: usable_status A s = true).
  { simpl in E. rewrite H in E. unfold emit in E. simpl in E. rewrite H in E. unfold usable_status.
    destruct s; simpl in *; try discriminate; rewrite peq_same in E; simpl in E;
    destruct (is_live _ _); auto; discriminate. }
  follow (prune_ok _ _ _ H US) E. auto.
Qed.

(** What is left of the abstract state: it forgets some borrowers. *)

Lemma pruned_old: forall A A' h r, bounded A -> own A' = prune_handles h r (own A) -> next A' = next A ->
  bounded A'
  /\ (forall h2 s2, (handles (own A'))!h2 = Some s2 -> usable_status A' s2 = true ->
        (handles (own A))!h2 = Some s2 /\ usable_status A s2 = true /\ (h2 = h \/ status_resource s2 <> r \/ exclusive s2 = true))
  /\ (forall rh, later rh rh A A').
Proof.
  intros * (B1 & B2 & B3) O N.
  assert (OLD: forall h2 s2, (handles (own A'))!h2 = Some s2 -> exists s, (handles (own A))!h2 = Some s /\ s2 = cut h r h2 s).
  { intros h2 s2 H. rewrite O in H. simpl in H. rewrite PTree.gmap in H.
    destruct ((handles (own A))!h2) as [s | ]; [ | discriminate]. inv H. eauto. }
  assert (U: forall h2 s2, (handles (own A'))!h2 = Some s2 -> usable_status A' s2 = true ->
        (handles (own A))!h2 = Some s2 /\ usable_status A s2 = true /\ (h2 = h \/ status_resource s2 <> r \/ exclusive s2 = true)).
  { intros h2 s2 H US. destruct (OLD _ _ H) as (s & X & ->). apply usable_status_inv in US. destruct US as [AC LV].
    rewrite O in LV. simpl in LV. rewrite cut_resource in LV |- *.
    assert (E: cut h r h2 s = s /\ (h2 = h \/ status_resource s <> r \/ exclusive s = true)).
    { destruct s; simpl in *; auto; try discriminate. destruct (peq r0 r); simpl in *; auto.
      destruct (peq h2 h); simpl in *; auto; discriminate. }
    destruct E as [E1 E2]. rewrite E1 in *. split; [auto | split; [ | auto]]. apply usable_status_intro; auto. }
  split; [ | split; [exact U | ]].
- unfold bounded. rewrite N. split; [ | split].
  + intros h2 P. rewrite O; simpl. rewrite PTree.gmap, B1; auto.
  + intros r2 P. rewrite O; simpl. auto.
  + intros h2 s2 H. destruct (OLD _ _ H) as (s & X & ->). rewrite cut_resource. eauto.
- intros rh h2 K. split.
  + unfold known in *. rewrite O; simpl. rewrite PTree.gmap. destruct ((handles (own A))!h2); [discriminate | congruence].
  + intros (s2 & X & Y). split; auto. destruct (U _ _ X Y) as (P1 & P2 & _). exists s2; auto.
Qed.

Lemma rel_pruned: forall C rh rr A A' L h r, rel C rh rr A L ->
  own A' = prune_handles h r (own A) -> next A' = next A -> rel C rh rr A' L /\ later rh rh A A'.
Proof.
  intros * R O N. destruct (pruned_old _ _ _ _ (rel_bounded _ _ _ _ _ R) O N) as (B & U & LT).
  split; auto. eapply rel_forget; eauto. rewrite N; apply Ple_refl.
  intros h2 s2 X Y. destruct (U _ _ X Y) as (P1 & P2 & _). auto.
Qed.

Lemma sim_prune: forall C rh rr A L oa o,
  rel C rh rr A L -> vrel rh A oa o -> simulates C rh rr A L any (strict_prune oa) (prune o).
Proof.
  intros * R V x A' E. destruct oa as [h | ].
- destruct (vrel_known _ _ _ _ V) as [s H]. unfold strict_prune in E. rewrite H in E.
  destruct (alone A (status_resource s)) eqn:AL; [ | discriminate].
  destruct (prune_inv _ _ _ _ _ H E) as (US & O & N).
  destruct (rel_pruned _ _ _ _ _ _ _ _ R O N) as [R' LT].
  destruct (vrel_usable _ _ _ _ _ V H US) as [-> | (h' & -> & T)].
  + exists rh, rr, tt, L. simpl. unfold any. auto using respects_refl.
  + destruct (rel_status _ _ _ _ _ R _ _ _ T) as (s' & H' & BK & LV).
    pose proof (prune_ok _ _ _ H' (backs_usable _ _ _ _ BK LV)) as E'.
    destruct (alone_inv _ _ AL) as (h0 & s0 & H0 & X0 & Q0).
    assert (US0: usable_status A s0 = true).
    { apply usable_status_inv in US. destruct US as [_ US]. apply usable_status_intro; [destruct s0; auto; discriminate | congruence]. }
    destruct (rel_owned _ _ _ _ _ R _ _ _ _ _ H0 US0 X0 T (eq_sym Q0)) as [h0' RH].
    assert (T0: tracks rh A h0 s0 h0') by (split; auto).
    destruct BK as (BK1 & _). rewrite BK1 in E'.
    exists rh, rr, tt. eexists. split; [exact E' | ]. split; [ | split; [auto | split]].
    * eapply rel_real; eauto. eapply safe_inv; [apply safe_prune | apply R | exact E'].
      apply Ple_refl.
      { intros h2 s2 h2' (X2 & U2 & Z2). split; auto.
        destruct (pruned_old _ _ _ _ (rel_bounded _ _ _ _ _ R) O N) as (_ & U & _).
        destruct (U _ _ X2 U2) as (P1 & P2 & P3).
        assert (T2: tracks rh A h2 s2 h2') by (split; auto).
        destruct (rel_status _ _ _ _ _ R _ _ _ T2) as (s2' & H2' & (Y1 & Y2 & Y3) & _).
        simpl. rewrite PTree.gmap, H2'. simpl. f_equal. destruct s2'; simpl; auto. simpl in Y1.
        destruct (peq r (rr (status_resource s))) as [Q | Q]; auto. destruct (peq h2' h') as [Q2 | Q2]; auto. exfalso.
        assert (Q3: status_resource s0 = status_resource s2).
        { apply (rel_unique _ _ _ _ _ R _ _ _ _ _ _ T0 X0 T2). congruence. }
        destruct P3 as [-> | [P3 | P3]]; [ | congruence | specialize (Y3 P3); discriminate].
        destruct T as (_ & _ & T). congruence. }
      { intros h2 r2 K. simpl. rewrite PTree.gmap. destruct ((handles (own L))!h2) as [s2 | ] eqn:H2; simpl; [ | auto].
        intros Q. inv Q. destruct s2; simpl in *; try congruence. destruct (_ && _); congruence. }
    * split; [ | split]; simpl; auto. 2: apply Ple_refl.
      intros h2 K. rewrite PTree.gmap. destruct ((handles (own L))!h2) as [s2 | ] eqn:H2; simpl; auto. f_equal.
      destruct s2; simpl; auto. destruct (peq r (rr (status_resource s))) as [-> | Q]; auto. exfalso.
      rewrite <- Q0 in H2. exact (rel_shut _ _ _ _ _ R _ _ _ T0 X0 _ K H2).
    * exact I.
- simpl in V. subst o. inv E. exists rh, rr, tt, L. simpl. unfold any.
  auto using later_refl, respects_refl.
Qed.

(** *** Borrow *)

(** A new abstract borrower of a known resource, standing for any handle that the
  real state has for it. *)

Lemma new_borrower: forall C rh rr A A' L h s o,
  rel C rh rr A L -> (handles (own A))!h = Some s -> usable_status A s = true ->
  own A' = set_handle (next A) (Borrower (status_resource s)) (own A) ->
  next A' = Pos.succ (next A) ->
  (forall h', o = Some h' ->
     (exists h0, tracks rh A h s h0)
     /\ exists s', (handles (own L))!h' = Some s' /\ active s' = true
                   /\ status_resource s' = rr (status_resource s)) ->
  rel C (upd rh (next A) o) rr A' L /\ later rh (upd rh (next A) o) A A'
  /\ vrel (upd rh (next A) o) A' (Some (next A)) o.
Proof.
  intros * R H US O N NEW. pose proof (rel_bounded _ _ _ _ _ R) as (B1 & B2 & B3).
  assert (UQ: forall s0, usable_status A' s0 = usable_status A s0)
    by (intros; unfold usable_status; rewrite O; auto).
  apply rel_new with (rr := rr) (s := Borrower (status_resource s)); auto.
- unfold bounded. rewrite O, N. split; [ | split]; simpl.
  + intros h0 P. rewrite PTree.gso. apply B1. positives. intro; subst; positives.
  + intros r P. apply B2. positives.
  + intros h0 s0 X. rewrite PTree.gsspec in X. destruct peq.
    inv X. simpl. apply B3 in H. positives. apply B3 in X. positives.
- rewrite O; simpl. apply PTree.gss.
- rewrite O; simpl. intros h0 s0 NE X Y. rewrite PTree.gso in X by auto.
  rewrite UQ in Y. auto.
- unfold known; rewrite O; simpl. intros h0 K. rewrite PTree.gsspec. destruct peq; auto.
  congruence.
- intros h' E. destruct (NEW _ E) as ((h0 & T) & s' & P1 & P2 & P3).
  destruct (rel_status _ _ _ _ _ R _ _ _ T) as (_ & _ & _ & LV).
  split; [ | split; [ | split; [ | split; [ | split]]]]; simpl.
  + exists s'. unfold backs; simpl. repeat split; auto; discriminate.
  + intros h2 s2 h2' T2 [X | X] _ Q; try discriminate. symmetry in Q |- *.
    eapply (rel_unique _ _ _ _ _ R) with (1 := T2); eauto.
  + intros h2 s2 X Y _ Z Q. eapply (rel_owned _ _ _ _ _ R); eauto.
  + discriminate.
  + discriminate.
  + intros r x P Q. destruct (rel_pin _ _ _ _ _ R _ _ P) as [_ PN]. eauto.
- discriminate.
Qed.

Lemma borrow_inv: forall A h s x A', bounded A -> (handles (own A))!h = Some s ->
  borrow (Some h) A = Ok (x, A') ->
  usable_status A s = true /\ x = Some (next A)
  /\ own A' = set_handle (next A) (Borrower (status_resource s)) (own A)
  /\ next A' = Pos.succ (next A).
Proof.
  intros * B H E.
  assert (US: usable_status A s = true).
  { unfold borrow, derive in E. rewrite H in E. unfold emit in E.
    destruct (ostep _ _) eqn:S; try discriminate. eapply ok_usable; eauto 6. }
  follow (borrow_ok _ _ _ B H US) E. auto.
Qed.

Lemma sim_borrow: forall C rh rr A L oa o,
  rel C rh rr A L -> vrel rh A oa o -> simulates C rh rr A L vrel (borrow oa) (borrow o).
Proof.
  intros * R V x A' E. destruct oa as [h | ].
- destruct (vrel_known _ _ _ _ V) as [s H].
  destruct (borrow_inv _ _ _ _ _ (rel_bounded _ _ _ _ _ R) H E) as (US & -> & O & N).
  destruct (vrel_usable _ _ _ _ _ V H US) as [-> | (h' & -> & T)].
  + destruct (new_borrower _ _ _ _ _ _ _ _ None R H US O N) as (R2 & LT & V2).
    discriminate.
    do 4 eexists. split; [reflexivity | ]. eauto using respects_refl.
  + destruct (rel_status _ _ _ _ _ R _ _ _ T) as (s' & H' & BK & LV).
    pose proof (rel_inv _ _ _ _ _ R) as IL. pose proof (inv_bounded _ IL) as BL.
    pose proof (borrow_ok _ _ _ BL H' (backs_usable _ _ _ _ BK LV)) as E'.
    destruct (rel_kept _ _ _ _ _ R) as [K1 K2].
    match type of E' with _ = Ok (_, ?l) => set (L' := l) in * end.
    assert (R': rel C rh rr A L').
    { eapply rel_real; eauto. eapply safe_inv; [apply safe_borrow | exact IL | exact E'].
      unfold L'; simpl; positives.
      intros h2 s2 h2' T2. destruct (rel_status _ _ _ _ _ R _ _ _ T2) as (s'' & X & _ & _).
      apply known_bound in X; auto. unfold L'; simpl. split; auto.
      apply PTree.gso. intro; subst; positives.
      intros h2 r2 K. unfold L'; simpl. rewrite PTree.gso; auto. apply K1 in K. intro; subst; positives. }
    destruct (new_borrower _ _ _ _ _ _ _ _ (Some (next L)) R' H US O N) as (R2 & LT & V2).
    { intros h0 Q; inv Q. split; eauto. destruct BK as (Q1 & _).
      exists (Borrower (status_resource s')). unfold L'; simpl.
      rewrite PTree.gss. auto. }
    do 4 eexists. split; [exact E' | ]. split; [exact R2 | ]. split; [exact LT | ].
    split; [ | exact V2]. unfold L'. split; [ | split]; simpl; auto.
    * intros h0 K. apply PTree.gso. apply K1 in K. intro; subst; positives.
    * positives.
- simpl in V. subst o. inv E. exists rh, rr, None, L. simpl.
  auto using later_refl, respects_refl.
Qed.

(** ** Simulation of calls to primitives *)

Lemma sim_use_all: forall C la l, forall rh rr A L,
  rel C rh rr A L -> Forall2 (vrel rh A) la l ->
  simulates C rh rr A L any (use_all la) (use_all l).
Proof.
  induction la; intros l rh rr A L R F; inv F; simpl.
- apply sim_ret; auto. exact I.
- eapply sim_bind. eapply sim_use; eauto.
  intros. apply IHla; auto. eapply vrel_list_later; eauto.
Qed.

(** [pass], with strict moves. *)

Fixpoint strict_pass_each (ml: list pmode) (hl: list (option handle)) : M (list (option handle)) :=
  match ml, hl with
  | m :: ml', h :: hl' =>
      bind
        match m with
        | PIgnore | POverlap => ret None
        | PBorrow | PPrune => bind (use h) (fun _ => ret h)
        | PMove => strict_move h
        | PDrop => bind (drop h) (fun _ => ret None)
        end (fun h' =>
      bind (strict_pass_each ml' hl') (fun rest => ret (h' :: rest)))
  | _, _ => ret nil
  end.

Fixpoint strict_prune_all (l: list (option handle)) : M unit :=
  match l with
  | nil => ret tt
  | oh :: l' => bind (strict_prune oh) (fun _ => strict_prune_all l')
  end.

Definition strict_pass (ml: list pmode) (hl: list (option handle)) : M (list (option handle)) :=
  bind (use_all (overlapping ml hl)) (fun _ =>
  bind (strict_pass_each ml hl) (fun hl' =>
  bind (strict_prune_all (pruned ml hl)) (fun _ => ret hl'))).

Definition vrel_list : result_rel (list (option handle)) (list (option handle)) :=
  fun rh A => Forall2 (vrel rh A).

Lemma sim_pass_each: forall C ml la l rh rr A L,
  rel C rh rr A L -> Forall2 (vrel rh A) la l ->
  simulates C rh rr A L vrel_list (strict_pass_each ml la) (pass_each ml l).
Proof.
  intros C.
  assert (NIL: forall rh A, vrel_list rh A nil nil) by (constructor).
  induction ml as [ | m ml]; intros la l rh rr A L R F; simpl.
  apply sim_ret; auto.
  inv F. apply sim_ret; auto.
  eapply sim_bind with (Q := vrel).
- destruct m.
  + apply sim_ret; simpl; auto.
  + eapply sim_bind. eapply sim_use; eauto.
    intros. apply sim_ret; eauto using vrel_later.
  + apply sim_ret; simpl; auto.
  + eapply sim_bind. eapply sim_use; eauto.
    intros. apply sim_ret; eauto using vrel_later.
  + eapply sim_move; eauto.
  + eapply sim_bind. eapply sim_drop; eauto. intros. apply sim_ret; simpl; auto.
- intros. eapply sim_bind. apply IHml; eauto. eapply vrel_list_later; eauto.
  intros. apply sim_ret; auto. constructor; eauto using vrel_later.
Qed.

Lemma overlapping_rel: forall (V: option handle -> option handle -> Prop) ml la l,
  Forall2 V la l -> Forall2 V (overlapping ml la) (overlapping ml l).
Proof.
  induction ml as [ | m ml]; intros la l F; [constructor | ].
  inv F; [destruct m; constructor | ]. destruct m; simpl; auto.
Qed.

Lemma pruned_rel: forall (V: option handle -> option handle -> Prop) ml la l,
  Forall2 V la l -> Forall2 V (pruned ml la) (pruned ml l).
Proof.
  induction ml as [ | m ml]; intros la l F; [constructor | ].
  inv F; [destruct m; constructor | ]. destruct m; simpl; auto.
Qed.

Lemma sim_prune_all: forall C la l, forall rh rr A L,
  rel C rh rr A L -> Forall2 (vrel rh A) la l ->
  simulates C rh rr A L any (strict_prune_all la) (prune_all l).
Proof.
  induction la; intros l rh rr A L R F; inv F; simpl.
- apply sim_ret; auto. exact I.
- eapply sim_bind. eapply sim_prune; eauto.
  intros. apply IHla; auto. eapply vrel_list_later; eauto.
Qed.

Lemma sim_pass: forall C ml la l rh rr A L,
  rel C rh rr A L -> Forall2 (vrel rh A) la l ->
  simulates C rh rr A L vrel_list (strict_pass ml la) (pass ml l).
Proof.
  intros. eapply sim_bind. eapply sim_use_all; eauto using overlapping_rel.
  intros. eapply sim_bind. { apply sim_pass_each; eauto. eapply vrel_list_later; eauto. }
  intros. eapply sim_bind. { apply sim_prune_all; eauto. apply pruned_rel. eauto using vrel_list_later. }
  intros. apply sim_ret; auto. eapply vrel_list_later; eauto.
Qed.

Lemma vrel_nth: forall rh A la l n, Forall2 (vrel rh A) la l ->
  vrel rh A (nth n la None) (nth n l None).
Proof.
  intros until n; intros F. revert n.
  induction F; intros [ | n]; simpl; auto.
Qed.

Lemma sim_produce: forall C r la l rh rr A L,
  rel C rh rr A L -> Forall2 (vrel rh A) la l ->
  simulates C rh rr A L vrel (produce r la) (produce r l).
Proof.
  intros. destruct r; simpl.
- apply sim_ret; simpl; auto.
- apply sim_acquire; auto.
- apply sim_ret; auto using vrel_nth.
- apply sim_borrow; auto using vrel_nth.
Qed.

(** Variable maps. *)

Definition erel (rh: handle -> option handle) (A: ledger) (Ea E: penv) : Prop :=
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

Lemma erel_set_place: forall rh A p oa o Ea E,
  vrel rh A oa o -> erel rh A Ea E -> erel rh A (set_place p oa Ea) (set_place p o E).
Proof. intros. destruct p; simpl; auto using erel_set_temp, erel_set_var. Qed.

Definition place_eq (p q: place) : {p = q} + {p <> q}.
Proof. decide equality; apply peq. Defined.

Lemma lookup_set_place: forall p p' oh E,
  lookup (set_place p oh E) p' = if place_eq p' p then oh else lookup E p'.
Proof.
  assert (U: forall id oh (u: PTree.t handle) i, (update id oh u)!i = if peq i id then oh else u!i).
  { intros. destruct oh; simpl; [apply PTree.gsspec | ]. rewrite PTree.grspec. auto. }
  intros p p' oh E. destruct (place_eq p' p) as [-> | N].
- destruct p; simpl; rewrite U; apply peq_true.
- destruct p, p'; simpl; auto; rewrite U; apply peq_false; congruence.
Qed.

(** ** Putting something into another object

  The checker does the same as the monitor, with two more checks. Before the call, it must own what it gives. After the call,
  no variable may still stand for it, except those that get a new handle. *)

Definition can_use (A: ledger) (h: handle) : bool :=
  match (handles (own A))!h with Some s => usable_status A s | None => false end.

Lemma can_use_ok: forall A h, can_use A h = true <-> usable A h.
Proof.
  unfold can_use, usable; intros. destruct ((handles (own A))!h) as [s | ]; split; intros H; eauto; try discriminate.
- destruct H as (s' & X & Y). inv X; auto.
- destruct H as (s' & X & _). discriminate.
Qed.

Definition may_keep (A: ledger) (oh: option handle) : bool :=
  match oh with Some h => can_use A h | None => true end.

Fixpoint strict_rehome (pl: place -> bool) (oh: option handle) (ps: list place) (E: penv) : M penv :=
  match ps with
  | nil => ret E
  | p :: ps' =>
      if pl p then bind (borrow oh) (fun h => strict_rehome pl oh ps' (set_place p h E))
      else fun A => if may_keep A oh then strict_rehome pl oh ps' E A
                    else Bad (UseAfterDrop (match oh with Some h => h | None => 1%positive end))
  end.

Definition owned_resource (A: ledger) (h: handle) : option resource :=
  match (handles (own A))!h with Some (Owner r) => if is_live (own A) r then Some r else None | _ => None end.

Definition is_resource (A: ledger) (h: handle) (r: resource) : bool :=
  match (handles (own A))!h with Some s => peq (status_resource s) r | None => false end.

(** [A0] is the ledger before the call, and [A] the one after it. *)

Definition all_gone (A0 A: ledger) (l: list handle) (E: penv) (ps: list place) : bool :=
  forallb (fun h => match owned_resource A0 h with
    | Some r => forallb (fun p => stands_in l E p
                                  || match lookup E p with
                                     | Some h2 => negb (can_use A h2 && is_resource A0 h2 r) | None => true end) ps
    | None => false end) l.

Definition strict_keep (A0: ledger) (ps: list place) (sg: fsig) (E: penv) (al: list expr) (hl: list (option handle)) : M penv :=
  match keeper sg with
  | None => ret E
  | Some n => fun A =>
      if all_gone A0 A (given_args sg E al) E ps
      then strict_rehome (stands_in (given_args sg E al) E) (nth n hl None) ps E A
      else Bad Malformed
  end.

Lemma sim_borrow_none: forall C rh rr A L oa,
  rel C rh rr A L -> match oa with Some h => known A h | None => True end ->
  simulates C rh rr A L (fun rh A x (_: option handle) => vrel rh A x None) (borrow oa) (ret None).
Proof.
  intros * R V x A' E. destruct oa as [h | ].
- unfold known in V. destruct ((handles (own A))!h) as [s | ] eqn:H; [ | congruence].
  destruct (borrow_inv _ _ _ _ _ (rel_bounded _ _ _ _ _ R) H E) as (US & -> & O & N).
  destruct (new_borrower _ _ _ _ _ _ _ _ None R H US O N) as (R2 & LT & V2). discriminate.
  do 4 eexists. split; [reflexivity | ]. eauto using respects_refl.
- inv E. exists rh, rr, None, L. simpl. auto using later_refl, respects_refl.
Qed.

(** The monitor may give a new handle to a variable that the checker cannot use any more. *)

Lemma rel_borrow: forall C rh rr A L oa o,
  rel C rh rr A L -> vrel rh A oa o -> may_keep A oa = true ->
  exists h L', borrow o L = Ok (h, L') /\ rel C rh rr A L' /\ respects C L L'.
Proof.
  intros * R V MK. destruct oa as [h | ]; [ | simpl in V; subst o; exists None, L; auto using respects_refl].
  simpl in MK. unfold can_use in MK. destruct ((handles (own A))!h) as [s | ] eqn:H; [ | discriminate].
  destruct (vrel_usable _ _ _ _ _ V H MK) as [-> | (h' & -> & T)]; [exists None, L; auto using respects_refl | ].
  destruct (rel_status _ _ _ _ _ R _ _ _ T) as (s' & H' & BK & LV).
  pose proof (rel_inv _ _ _ _ _ R) as IL. pose proof (inv_bounded _ IL) as BL.
  pose proof (borrow_ok _ _ _ BL H' (backs_usable _ _ _ _ BK LV)) as E'.
  destruct (rel_kept _ _ _ _ _ R) as [K1 K2].
  match type of E' with _ = Ok (_, ?l) => set (L' := l) in * end.
  exists (Some (next L)), L'. split; [exact E' | ]. split.
- eapply rel_real; eauto. eapply safe_inv; [apply safe_borrow | exact IL | exact E'].
  unfold L'; simpl; positives.
  intros h2 s2 h2' T2. destruct (rel_status _ _ _ _ _ R _ _ _ T2) as (s'' & X & _ & _).
  apply known_bound in X; auto. unfold L'; simpl. split; auto.
  apply PTree.gso. intro; subst; positives.
  intros h2 r2 K. unfold L'; simpl. rewrite PTree.gso; auto. apply K1 in K. intro; subst; positives.
- unfold L'. split; [ | split]; simpl; auto.
  + intros h0 K. apply PTree.gso. apply K1 in K. intro; subst; positives.
  + positives.
Qed.

Lemma sim_rehome: forall C pa pl oa o ps rh rr A L Ea E,
  rel C rh rr A L -> vrel rh A oa o -> erel rh A Ea E ->
  (forall p, In p ps -> pa p = true -> pl p = true \/ lookup E p = None) ->
  (forall p, In p ps -> pa p = false -> pl p = true -> exists h, lookup Ea p = Some h /\ ~ usable A h) ->
  simulates C rh rr A L erel (strict_rehome pa oa ps Ea) (rehome pl o ps E).
Proof.
  intros C pa pl oa o. induction ps as [ | p ps]; intros * R V X F1 F2; simpl; [apply sim_ret; auto | ].
  assert (LATER: forall rh1 A1, later rh rh1 A A1 ->
    forall q, In q ps -> pa q = false -> pl q = true -> exists h, lookup Ea q = Some h /\ ~ usable A1 h).
  { intros rh1 A1 LT q I Q1 Q2. destruct (F2 _ (or_intror I) Q1 Q2) as (h & H1 & H2). exists h; split; auto. intros U. apply H2.
    pose proof (X q) as W. rewrite H1 in W. destruct W as [K _]. apply (LT _ K); auto. }
  destruct (pa p) eqn:PA.
- assert (NEW: forall rh1 A1 x, later rh rh1 A A1 -> forall q, In q ps -> pa q = false -> pl q = true ->
            exists h, lookup (set_place p x Ea) q = Some h /\ ~ usable A1 h).
  { intros rh1 A1 x LT q I Q1 Q2. rewrite lookup_set_place. destruct (place_eq q p); [congruence | eauto]. }
  destruct (pl p) eqn:PL.
  + eapply sim_bind. apply sim_borrow; eauto.
    intros rh1 rr1 A1 L1 x y R1 LT V1. apply IHps; eauto using vrel_later, erel_later, erel_set_place.
    intros q I Q. rewrite lookup_set_place. destruct (place_eq q p); [subst; auto | apply F1; simpl; auto].
  + destruct (F1 _ (or_introl eq_refl) PA) as [Q | NO]; [congruence | ].
    change (rehome pl o ps E) with (bind (ret None) (fun _: option handle => rehome pl o ps E)).
    eapply sim_bind. apply sim_borrow_none; auto. destruct oa; auto; apply V.
    intros rh1 rr1 A1 L1 x y R1 LT V1. simpl in V1. apply IHps; eauto using vrel_later; [ | intros; apply F1; simpl; auto].
    intros q. rewrite lookup_set_place. destruct (place_eq q p); [ | eapply erel_later; eauto].
    subst q. rewrite NO. exact V1.
- intros x A' H. destruct (may_keep A oa) eqn:MK; [ | discriminate]. destruct (pl p) eqn:PL; [ | eapply IHps; eauto; intros; [apply F1 | apply F2]; simpl; auto].
  destruct (rel_borrow _ _ _ _ _ _ _ R V MK) as (h & L1 & B & R1 & RS). unfold bind. rewrite B.
  destruct (F2 _ (or_introl eq_refl) PA PL) as (h2 & LK & NU).
  assert (X1: erel rh A Ea (set_place p h E)).
  { intros q. rewrite lookup_set_place. destruct (place_eq q p); [subst q | apply X].
    pose proof (X p) as W. rewrite LK in *. destruct W as [K _]. split; auto. contradiction. }
  destruct (IHps rh rr A L1 Ea (set_place p h E) R1 V X1) with (3 := H) as (rh' & rr' & y & L' & Y1 & Y2 & Y3 & Y4 & Y5).
  { intros q I Q. rewrite lookup_set_place. destruct (place_eq q p); [subst; congruence | apply F1; simpl; auto]. }
  { intros q I. apply F2; simpl; auto. }
  exists rh', rr', y, L'. eauto 8 using respects_trans.
Qed.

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
  intros US.
  assert (ALL: forall q, In q l -> lookup E q = None \/ lookup E q = rh h).
  { intros q J. specialize (S q J). pose proof (X q) as W.
    destruct (lookup Ea q) as [h' | ]; simpl in S, W; auto.
    apply proj_sumbool_true in S. subst h'. right; apply W; auto. }
  destruct (rh h) as [h' | ].
  + apply first_handle_same; auto. exists p; auto.
  + apply first_handle_none. intros q J. destruct (ALL q J); auto.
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

(** The same for a pointer that was read from memory. *)

Definition single_fetch (E: penv) (a: expr) : bool :=
  match read_from false a with Some b => single E b | None => single E a end.

Lemma single_fetched: forall E a, single_fetch E a = true -> single E a = true.
Proof.
  unfold single_fetch; intros E a S. destruct (read_from false a) eqn:O; auto.
  unfold single. rewrite (read_from_roots _ _ _ O). reflexivity.
Qed.

Lemma sim_fetch: forall C rh rr A L Ea E a,
  rel C rh rr A L -> erel rh A Ea E -> single_fetch Ea a = true ->
  simulates C rh rr A L vrel (fetch Ea a) (fetch E a).
Proof.
  unfold single_fetch, fetch; intros * R X S. destruct (read_from false a).
- apply sim_borrow; auto using vrel_handle_of.
- apply sim_ret; auto using vrel_handle_of.
Qed.

Lemma sim_fetch_all: forall C Ea E al rh rr A L,
  rel C rh rr A L -> erel rh A Ea E -> forallb (single_fetch Ea) al = true ->
  simulates C rh rr A L vrel_list (fetch_all Ea al) (fetch_all E al).
Proof.
  induction al; simpl; intros * R X S. { apply sim_ret; auto. constructor. }
  apply andb_true_iff in S. destruct S as [S1 S2].
  eapply sim_bind. { apply sim_fetch; auto. }
  intros. eapply sim_bind. { apply IHal; eauto using erel_later. }
  intros. apply sim_ret; auto. constructor; eauto using vrel_later.
Qed.

Lemma vrel_stored: forall rh A Ea E a1 a2,
  erel rh A Ea E -> single Ea a2 = true -> vrel rh A (stored_handle Ea a1 a2) (stored_handle E a1 a2).
Proof.
  intros. unfold stored_handle. destruct (by_address a1 a2); [reflexivity | apply vrel_handle_of; auto].
Qed.

(** Storing into a field leaves the handle of the structure alone if the stored
  value is not tracked. So the abstract handles must already agree. *)

Lemma erel_assign_place: forall rh A Ea E e a1 a2,
  erel rh A Ea E -> single Ea a2 = true ->
  (forall h id, stored_handle Ea a1 a2 = Some h -> var_base a1 = Some (PVar id) ->
     (exists ty, a1 = Evar id ty)
     \/ lookup Ea (PVar id) = None \/ lookup Ea (PVar id) = Some h) ->
  erel rh A (assign_place Ea e a1 a2) (assign_place E e a1 a2).
Proof.
  intros * X S OK. pose proof (vrel_stored _ _ _ _ a1 _ X S) as V.
  unfold assign_place.
  assert (FIELD: forall id, (forall h, stored_handle Ea a1 a2 = Some h ->
       lookup Ea (PVar id) = None \/ lookup Ea (PVar id) = Some h) ->
     erel rh A
     match stored_handle Ea a1 a2 with Some h => set_var id (Some h) Ea | None => Ea end
     match stored_handle E a1 a2 with Some h => set_var id (Some h) E | None => E end).
  { intros id F. destruct (stored_handle Ea a1 a2) as [ha | ]; [ | rewrite V; auto].
    destruct (stored_handle E a1 a2) as [h | ] eqn:HE. apply erel_set_var; auto.
    destruct V as [K U]. intros [i | i]; simpl. apply (X (PTemp i)).
    rewrite PTree.gsspec. destruct peq. 2: apply (X (PVar i)).
    subst i. pose proof (X (PVar id)) as W. simpl in W. split; auto. intros US.
    destruct (F _ eq_refl) as [Q | Q]; simpl in Q; rewrite Q in W.
    rewrite W; auto. apply W; auto. }
  destruct a1 as [ | | | | id0 ty0 | | | | | | | a1 i t | | ]; simpl; auto.
- destruct (e!id0); auto using erel_set_var.
- destruct (var_base a1) as [[ | id] | ] eqn:B; auto.
  destruct (e!id); auto. specialize (FIELD id).
  assert (Y: forall h, stored_handle Ea (Efield a1 i t) a2 = Some h ->
       lookup Ea (PVar id) = None \/ lookup Ea (PVar id) = Some h).
  { intros h Q. destruct (OK h id Q) as [[ty Z] | Z]; auto. discriminate. }
  specialize (FIELD Y).
  destruct (stored_handle Ea (Efield a1 i t) a2), (stored_handle E (Efield a1 i t) a2); auto.
Qed.

Lemma erel_deliver: forall rh A sg Ea E e al oa o,
  erel rh A Ea E -> vrel rh A oa o ->
  erel rh A (fst (deliver sg Ea e al oa)) (fst (deliver sg E e al o))
  /\ vrel rh A (snd (deliver sg Ea e al oa)) (snd (deliver sg E e al o)).
Proof.
  intros * X V. unfold deliver. destruct (sig_out sg); simpl; auto.
  split; [ | reflexivity]. destruct (out_var e al n); auto using erel_set_var.
Qed.

(** *** What a call gives away for another object to keep *)

Lemma dropped_abstract: forall (V: option handle -> option handle -> Prop) ml la l h, Forall2 V la l ->
  In h (dropped_args ml la) -> exists o, V (Some h) o /\ forall h', o = Some h' -> In h' (dropped_args ml l).
Proof.
  induction ml as [ | m ml]; intros la l h F I; [contradiction | ].
  destruct F as [ | oa o la l V1 F]; [destruct m; contradiction | ].
  assert (REST: In h (dropped_args ml la) -> exists o0, V (Some h) o0 /\ forall h', o0 = Some h' -> In h' (dropped_args (m :: ml) (o :: l))).
  { intros J. destruct (IHml _ _ _ F J) as (o0 & X & Y). exists o0; split; auto. intros h' Q. apply Y in Q.
    destruct m; simpl; auto. destruct o; simpl; auto. }
  destruct m; auto. simpl in I. destruct oa as [ha | ]; auto. destruct I as [-> | I]; auto.
  exists o; split; auto. intros h' ->. simpl; auto.
Qed.

Lemma dropped_real: forall (V: option handle -> option handle -> Prop) ml la l h, Forall2 V la l ->
  (forall o, V None o -> o = None) ->
  In h (dropped_args ml l) -> exists ha, V (Some ha) (Some h) /\ In ha (dropped_args ml la).
Proof.
  induction ml as [ | m ml]; intros la l h F NN I; [contradiction | ].
  destruct F as [ | oa o la l V1 F]; [destruct m; contradiction | ].
  assert (REST: In h (dropped_args ml l) -> exists ha, V (Some ha) (Some h) /\ In ha (dropped_args (m :: ml) (oa :: la))).
  { intros J. destruct (IHml _ _ _ F NN J) as (ha & X & Y). exists ha; split; auto.
    destruct m; simpl; auto. destruct oa; simpl; auto. }
  destruct m; auto. simpl in I. destruct o as [h0 | ]; auto. destruct I as [-> | I]; auto.
  destruct oa as [ha | ]; [ | apply NN in V1; discriminate]. exists ha; simpl; auto.
Qed.

Lemma stands_in_true: forall l E p, stands_in l E p = true <-> exists h, lookup E p = Some h /\ In h l.
Proof.
  unfold stands_in; intros. destruct (lookup E p) as [h | ]; split; intros H; try discriminate.
- apply existsb_exists in H. destruct H as (h' & I & Q). apply proj_sumbool_true in Q. subst. eauto.
- destruct H as (h' & X & I). inv X. apply existsb_exists. exists h'. split; auto. apply peq_same.
- destruct H as (h' & X & _). discriminate.
Qed.

Lemma owned_resource_some: forall A h r, owned_resource A h = Some r ->
  (handles (own A))!h = Some (Owner r) /\ usable_status A (Owner r) = true.
Proof.
  unfold owned_resource, usable_status; intros A h r H. destruct ((handles (own A))!h) as [[ | | | ] | ]; try discriminate.
  simpl. destruct (is_live _ _) eqn:LV; inv H. auto.
Qed.

Lemma sim_keep: forall C ps sg al rh0 rr0 A0 L0 rh rr A L Ea E hla hl,
  rel C rh0 rr0 A0 L0 -> erel rh0 A0 Ea E ->
  Forall2 (vrel rh0 A0) (map (handle_of Ea) al) (map (handle_of E) al) ->
  later rh0 rh A0 A -> rel C rh rr A L -> Forall2 (vrel rh A) hla hl ->
  simulates C rh rr A L erel (strict_keep A0 ps sg Ea al hla) (keep_given ps sg E al hl).
Proof.
  intros * R0 X0 V0 LT R V. unfold strict_keep, keep_given.
  destruct (keeper sg) as [n | ]; [ | apply sim_ret; eauto using erel_later].
  set (ga := given_args sg Ea al). set (g := given_args sg E al).
  intros x A' H. destruct (all_gone _ _ _ _ _) eqn:AG; [ | discriminate].
  unfold all_gone in AG. rewrite forallb_forall in AG.
  revert x A' H. fold (simulates C rh rr A L erel (strict_rehome (stands_in ga Ea) (nth n hla None) ps Ea)
                                              (rehome (stands_in g E) (nth n hl None) ps E)).
  apply sim_rehome; eauto using vrel_nth, erel_later.
- intros p _ P. apply stands_in_true in P. destruct P as (ha & LK & I).
  destruct (dropped_abstract _ _ _ _ _ V0 I) as (o & VA & GO).
  specialize (AG _ I). destruct (owned_resource A0 ha) as [r | ] eqn:OR; [ | discriminate].
  destruct (owned_resource_some _ _ _ OR) as (HA & US).
  assert (U: usable A0 ha) by (eexists; eauto).
  pose proof (X0 p) as W. rewrite LK in W. destruct W as [_ W]. destruct VA as [_ VA].
  rewrite (W U), <- (VA U). destruct o as [h0 | ]; auto. left. apply stands_in_true.
  exists h0. split; auto. rewrite (W U), <- (VA U); auto.
- intros p IP P Q. apply stands_in_true in Q. destruct Q as (h0 & LK & I).
  destruct (dropped_real _ _ _ _ _ V0 ltac:(simpl; auto) I) as (ha & VA & IA).
  pose proof (X0 p) as W. rewrite LK in W. destruct (lookup Ea p) as [h2 | ] eqn:LA; [ | discriminate W].
  exists h2; split; auto. intros U2.
  specialize (AG _ IA). destruct (owned_resource A0 ha) as [r | ] eqn:OR; [ | discriminate].
  destruct (owned_resource_some _ _ _ OR) as (HA & US).
  assert (U: usable A0 ha) by (eexists; eauto).
  rewrite forallb_forall in AG. specialize (AG _ IP). fold ga in AG. rewrite P, LA in AG. simpl in AG.
  apply negb_true_iff in AG. rewrite (proj2 (can_use_ok A h2) U2) in AG. simpl in AG.
  destruct W as [K2 W]. destruct (LT _ K2) as [_ Z]. destruct (Z U2) as [U0 _].
  destruct U0 as (s2 & H2 & S2). destruct VA as [_ VA].
  assert (T1: tracks rh0 A0 ha (Owner r) h0) by (split; [auto | split; [auto | symmetry; auto]]).
  assert (T2: tracks rh0 A0 h2 s2 h0) by (split; [auto | split; [auto | symmetry; apply W; eexists; eauto]]).
  destruct (rel_status _ _ _ _ _ R0 _ _ _ T1) as (s' & Y1 & (Y2 & _) & _).
  destruct (rel_status _ _ _ _ _ R0 _ _ _ T2) as (s'' & Z1 & (Z2 & _) & _).
  assert (Q: status_resource (Owner r) = status_resource s2)
    by (eapply (rel_unique _ _ _ _ _ R0); [exact T1 | reflexivity | exact T2 | congruence]).
  unfold is_resource in AG. rewrite H2, <- Q in AG. simpl in AG. rewrite peq_same in AG. discriminate.
Qed.
