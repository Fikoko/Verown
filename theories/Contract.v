(** * Function contracts

  A signature that is not trusted is a claim about a function's body. This file
  defines what the claim means on each side, and shows that the two fit:

  - the function may assume its parameters are as [enter_params] says, and owes
    its caller a result as [owes] says;
  - the caller gives its arguments with [claim_call], and gets the result of
    [claim_result].

  While the function runs, its caller's resources are protected by the context
  of the relation: see [callee_context]. *)

From compcert Require Import Coqlib Maps AST.
From compcert Require Import Ctypes Cop Clight.
From Verown Require Import Loose.
From Verown Require Import Ownership ClightMonitor Simulation Invariant.

(** ** The function's side *)

Definition consumes (m: pmode) : bool :=
  match m with PMove | PDrop => true | _ => false end.

(** Each parameter gets a resource of its own: borrowed ones may in fact be the
  same resource, and the function cannot tell. *)

Fixpoint enter_params (ml: list pmode) (A: ledger) : list (option handle) * ledger :=
  match ml with
  | nil => (nil, A)
  | m :: ml' =>
      let (oh, A1) :=
        match m with
        | PIgnore | POverlap => (None, A)
        | PBorrow => (Some (next A), with_new Borrower A nil)
        | PPrune => (Some (next A), with_new Lent A nil)
        | PMove | PDrop => (Some (next A), with_new Owner A nil)
        end in
      let (l, A2) := enter_params ml' A1 in (oh :: l, A2)
  end.

(** What a function may return. It may always return something that is not tracked,
  such as [NULL]. The resource returned for [RMoveOf] is not compared with the
  argument, as callers do not rely on it. *)

Definition owes (r: rmode) (pinned: option resource) (oh: option handle) (A: ledger) : bool :=
  match oh with
  | None => true
  | Some h =>
      match (handles (own A))!h with
      | None => false
      | Some s =>
          usable_status A s &&
          match r with
          | RNone => false
          | ROwned | RMoveOf _ => is_owner s
          | RBorrowOf _ =>
              match pinned with Some p => peq (status_resource s) p | None => false end
          end
      end
  end.

(** ** The caller's side *)

(** Resources given away are dropped, as far as the caller can tell. Borrowed ones
  must still be usable after that, so no resource is both given and lent. *)

Fixpoint give (ml: list pmode) (hl: list (option handle)) : M unit :=
  match ml, hl with
  | m :: ml', h :: hl' =>
      if consumes m then bind (drop h) (fun _ => give ml' hl') else give ml' hl'
  | _, _ => ret tt
  end.

Fixpoint lend (ml: list pmode) (hl: list (option handle)) : M unit :=
  match ml, hl with
  | (PBorrow | PPrune) :: ml', h :: hl' => bind (use h) (fun _ => lend ml' hl')
  | (PIgnore | POverlap) :: ml', h :: hl' =>
      match h with None => lend ml' hl' | Some _ => fun _ => Bad Malformed end
  | _ :: ml', _ :: hl' => lend ml' hl'
  | _, _ => ret tt
  end.

(** The function may prune what it gets as [PPrune]. So its caller must be able to do the same, does not rely on other borrows of this
  resource afterwards, and does not pass it as another argument as well: the function takes them for different resources. *)

Definition resource_of (A: ledger) (oh: option handle) : option resource :=
  match oh with Some h => option_map status_resource (handles (own A))!h | None => None end.

Fixpoint named (A: ledger) (hl: list (option handle)) : list resource :=
  match hl with
  | nil => nil
  | h :: hl' => match resource_of A h with Some r => r :: named A hl' | None => named A hl' end
  end.

Fixpoint lent (A: ledger) (ml: list pmode) (hl: list (option handle)) : list resource :=
  match ml, hl with
  | PPrune :: ml', h :: hl' => match resource_of A h with Some r => r :: lent A ml' hl' | None => lent A ml' hl' end
  | _ :: ml', _ :: hl' => lent A ml' hl'
  | _, _ => nil
  end.

Fixpoint solo (A: ledger) (ml: list pmode) (hl: list (option handle)) : bool :=
  match ml, hl with
  | m :: ml', h :: hl' =>
      match resource_of A h with
      | Some r => negb (in_dec peq r (match m with PPrune => named A hl' | _ => lent A ml' hl' end))
      | None => true
      end && solo A ml' hl'
  | _, _ => true
  end.

Definition lone (A: ledger) (r: resource) : bool :=
  forallb (fun x => negb (usable_status A (snd x)) || negb (peq (status_resource (snd x)) r) || exclusive (snd x))
          (PTree.elements (handles (own A))).

Definition may_lend (A: ledger) (oh: option handle) : bool :=
  match oh with
  | None => true
  | Some h => match (handles (own A))!h with Some s => exclusive s && lone A (status_resource s) | None => true end
  end.

Definition lendable (ml: list pmode) (hl: list (option handle)) : M unit := fun A =>
  if solo A ml hl then
    match find (fun oh => negb (may_lend A oh)) (pruned ml hl) with
    | None => Ok (tt, A)
    | Some (Some h) => Bad (PruneOfBorrow h)
    | Some None => Bad Malformed
    end
  else match find (fun oh => match oh with Some _ => true | None => false end) (pruned ml hl) with
       | Some (Some h) => Bad (PruneOfBorrow h)
       | _ => Bad Malformed
       end.

Definition claim_call (sg: fsig) (hl: list (option handle)) : M unit :=
  bind (strict_prune_all (pruned (sig_params sg) hl)) (fun _ =>
  bind (lendable (sig_params sg) hl) (fun _ =>
  bind (give (sig_params sg) hl) (fun _ => lend (sig_params sg) hl))).

Definition claim_result (r: rmode) (hl: list (option handle)) : M (option handle) :=
  match r with
  | RNone => ret None
  | ROwned | RMoveOf _ => acquire
  | RBorrowOf n => borrow (nth n hl None)
  end.

(** ** What a successful call says about the arguments *)

(** The resources given away, from the abstract ledger [A] before the call. *)

Fixpoint given (A: ledger) (ml: list pmode) (hl: list (option handle)) : list resource :=
  match ml, hl with
  | m :: ml', h :: hl' =>
      match h with
      | Some h0 =>
          match (handles (own A))!h0 with
          | Some s => if consumes m then status_resource s :: given A ml' hl' else given A ml' hl'
          | None => given A ml' hl'
          end
      | None => given A ml' hl'
      end
  | _, _ => nil
  end.

Lemma given_handles: forall A A' ml hl, handles (own A') = handles (own A) ->
  given A' ml hl = given A ml hl.
Proof.
  induction ml as [ | m ml]; destruct hl as [ | [h | ] hl]; simpl; intros; auto.
  rewrite H. destruct ((handles (own A))!h); rewrite IHml; auto.
Qed.

Lemma Forall2_weaken: forall X Y (P Q: X -> Y -> Prop) l l',
  Forall2 P l l' -> (forall x y, P x y -> Q x y) -> Forall2 Q l l'.
Proof. induction 1; auto. Qed.

Definition all_known (A: ledger) (hl: list (option handle)) : Prop :=
  Forall (fun oh => match oh with Some h => known A h | None => True end) hl.

Lemma all_known_same: forall A A' hl, handles (own A') = handles (own A) ->
  all_known A hl -> all_known A' hl.
Proof.
  intros. eapply Forall_impl; [ | exact H0]. intros [h | ]; auto.
  unfold known. rewrite H. auto.
Qed.

Lemma give_inv: forall C rh rr L ml hl A x A', rel C rh rr A L ->
  all_known A hl -> length ml = length hl ->
  give ml hl A = Ok (x, A') ->
  rel C rh rr A' L /\ later rh rh A A'
  /\ handles (own A') = handles (own A)
  /\ NoDup (given A ml hl)
  /\ (forall r, In r (given A ml hl) ->
        (live (own A))!r = Some true /\ (live (own A'))!r = Some false)
  /\ (forall r, ~ In r (given A ml hl) -> (live (own A'))!r = (live (own A))!r)
  /\ Forall2 (fun m oh => consumes m = true -> forall h, oh = Some h ->
        exists r, (handles (own A))!h = Some (Owner r) /\ In r (given A ml hl))
       ml hl.
Proof.
  assert (NIL: forall C rh rr L A, rel C rh rr A L ->
     rel C rh rr A L /\ later rh rh A A /\ handles (own A) = handles (own A)
     /\ NoDup (@nil resource)
     /\ (forall r, In r (@nil resource) ->
           (live (own A))!r = Some true /\ (live (own A))!r = Some false)
     /\ (forall r, ~ In r (@nil resource) -> (live (own A))!r = (live (own A))!r)).
  { intros. repeat (split; auto using later_refl); try constructor; contradiction. }
  induction ml as [ | m ml]; intros [ | oh hl] A x A' R F LEN E; try discriminate LEN.
- simpl in E. inv E. destruct (NIL _ _ _ _ _ R) as (P1 & P2 & P3 & P4 & P5 & P6).
  simpl. auto 10.
- injection LEN as LEN. inv F. simpl in E.
  assert (SKIP: consumes m = false \/ oh = None -> give ml hl A = Ok (x, A') ->
     given A (m :: ml) (oh :: hl) = given A ml hl).
  { intros [Q | Q] _; subst; simpl; auto. rewrite Q.
    destruct oh; auto. destruct ((handles (own A))!h); auto. }
  destruct (consumes m) eqn:CM; [destruct oh as [h | ] | ].
  + unfold bind in E. destruct (drop (Some h) A) as [[u A1] | ] eqn:D; try discriminate.
    simpl in H1. unfold known in H1.
    destruct ((handles (own A))!h) as [s | ] eqn:H; [ | congruence].
    destruct (drop_inv _ _ _ _ _ H D) as (r & -> & LV & O & N).
    destruct (rel_kill _ _ _ _ _ _ _ R LV O N) as (R1 & LT1 & _).
    assert (HS: handles (own A1) = handles (own A)) by (rewrite O; auto).
    destruct (IHml hl A1 x A' R1) as (P1 & P2 & P3 & P4 & P5 & P6 & P7); auto.
    { apply all_known_same with (A := A); auto. }
    rewrite (given_handles _ _ _ _ HS) in *.
    assert (NI: ~ In r (given A ml hl)).
    { intro Q. apply P5 in Q. destruct Q as [Q _]. rewrite O in Q. simpl in Q.
      rewrite PTree.gss in Q. discriminate. }
    simpl. rewrite H, CM. simpl.
    split; [auto | split; [eapply later_trans; eauto | split; [congruence | ]]].
    split; [constructor; auto | split; [ | split]].
    * intros r0 [Q | Q].
      { subst r0. split; auto. rewrite P6 by auto. rewrite O. simpl. apply PTree.gss. }
      { assert (r0 <> r) by congruence. apply P5 in Q. rewrite O in Q. simpl in Q.
        rewrite PTree.gso in Q; auto. }
    * intros r0 Q. rewrite P6 by tauto. rewrite O. simpl. apply PTree.gso.
      intro; subst; tauto.
    * constructor.
      { intros _ h0 Q. inv Q. exists r; auto. }
      { eapply Forall2_weaken; [exact P7 | ]. simpl. intros m0 oh0 Q CM0 h0 Q0.
        destruct (Q CM0 h0 Q0) as (r0 & X & Y). rewrite HS in X. eauto. }
  + unfold bind in E. simpl in E. rewrite SKIP by auto.
    destruct (IHml _ _ _ _ R H2 LEN E) as (P1 & P2 & P3 & P4 & P5 & P6 & P7).
    repeat (split; auto). simpl. constructor; auto. intros; discriminate.
  + rewrite SKIP by auto.
    destruct (IHml _ _ _ _ R H2 LEN E) as (P1 & P2 & P3 & P4 & P5 & P6 & P7).
    repeat (split; auto). simpl. constructor; auto. intros; congruence.
Qed.

Lemma lend_inv: forall ml hl A x A',
  all_known A hl -> length ml = length hl ->
  lend ml hl A = Ok (x, A') ->
  own A' = own A /\ next A' = next A
  /\ Forall2 (fun m oh => forall h, oh = Some h -> consumes m = false ->
        (m = PBorrow \/ m = PPrune) /\ exists s, (handles (own A))!h = Some s /\ usable_status A s = true)
       ml hl.
Proof.
  induction ml as [ | m ml]; intros [ | oh hl] A x A' F LEN E; try discriminate LEN.
  simpl in E. inv E. auto.
  injection LEN as LEN. inv F. simpl in E. destruct m.
- destruct oh; try discriminate. destruct (IHml _ _ _ _ H2 LEN E) as (O & N & P).
  split; [auto | split]; auto. constructor; auto. intros; discriminate.
- unfold bind in E. destruct (use oh A) as [[u A1] | ] eqn:U; try discriminate.
  assert (P: own A1 = own A /\ next A1 = next A /\ forall h, oh = Some h ->
             exists s, (handles (own A))!h = Some s /\ usable_status A s = true).
  { destruct oh as [h | ]; [ | inv U; repeat split; auto; discriminate].
    simpl in H1. unfold known in H1.
    destruct ((handles (own A))!h) as [s | ] eqn:H; [ | congruence].
    destruct (use_inv _ _ _ _ _ H U) as (P1 & P2 & P3). repeat split; auto.
    intros h0 Q; inv Q; eauto. }
  destruct P as (O1 & N1 & P).
  destruct (IHml hl A1 x A') as (O & N & Q); auto.
  { apply all_known_same with (A := A); auto. rewrite O1; auto. }
  split; [congruence | split; [congruence | ]]. constructor; auto.
  eapply Forall2_weaken; [exact Q | ]. simpl. intros m0 oh0 Z h0 Q0 Q1.
  destruct (Z h0 Q0 Q1) as (Z1 & s0 & Z2 & Z3). split; auto. exists s0.
  unfold usable_status in *. rewrite O1 in *. auto.
- destruct oh; try discriminate. destruct (IHml _ _ _ _ H2 LEN E) as (O & N & P).
  split; [auto | split]; auto. constructor; auto. intros; discriminate.
- unfold bind in E. destruct (use oh A) as [[u A1] | ] eqn:U; try discriminate.
  assert (P: own A1 = own A /\ next A1 = next A /\ forall h, oh = Some h ->
             exists s, (handles (own A))!h = Some s /\ usable_status A s = true).
  { destruct oh as [h | ]; [ | inv U; repeat split; auto; discriminate].
    simpl in H1. unfold known in H1.
    destruct ((handles (own A))!h) as [s | ] eqn:H; [ | congruence].
    destruct (use_inv _ _ _ _ _ H U) as (P1 & P2 & P3). repeat split; auto.
    intros h0 Q; inv Q; eauto. }
  destruct P as (O1 & N1 & P).
  destruct (IHml hl A1 x A') as (O & N & Q); auto.
  { apply all_known_same with (A := A); auto. rewrite O1; auto. }
  split; [congruence | split; [congruence | ]]. constructor; auto.
  eapply Forall2_weaken; [exact Q | ]. simpl. intros m0 oh0 Z h0 Q0 Q1.
  destruct (Z h0 Q0 Q1) as (Z1 & s0 & Z2 & Z3). split; auto. exists s0.
  unfold usable_status in *. rewrite O1 in *. auto.
- destruct (IHml _ _ _ _ H2 LEN E) as (O & N & P).
  split; [auto | split]; auto. constructor; auto. intros; discriminate.
- destruct (IHml _ _ _ _ H2 LEN E) as (O & N & P).
  split; [auto | split]; auto. constructor; auto. intros; discriminate.
Qed.

(** Each real argument is untracked, or stands behind its abstract handle, whose
  resource is gone from [A2], the ledger after the call, exactly if it was given. *)

Definition passed (rh: handle -> option handle) (A A2: ledger)
                  (m: pmode) (oa o: option handle) : Prop :=
  o = None \/
  exists h s h', oa = Some h /\ o = Some h' /\ tracks rh A h s h' /\
  match m with
  | PIgnore | POverlap => False
  | PBorrow => (live (own A2))!(status_resource s) = Some true
  | PPrune => (live (own A2))!(status_resource s) = Some true /\ exclusive s = true /\ lone A (status_resource s) = true
  | PMove | PDrop => is_owner s = true /\ (live (own A2))!(status_resource s) = Some false
  end.

Inductive all_passed (rh: handle -> option handle) (A A2: ledger) :
    list pmode -> list (option handle) -> list (option handle) -> Prop :=
  | all_passed_nil: all_passed rh A A2 nil nil nil
  | all_passed_cons: forall m oa o ml la l,
      passed rh A A2 m oa o -> all_passed rh A A2 ml la l ->
      all_passed rh A A2 (m :: ml) (oa :: la) (o :: l).

Lemma lendable_inv: forall ml hl A x A', lendable ml hl A = Ok (x, A') ->
  A' = A /\ solo A ml hl = true /\ forall oh, In oh (pruned ml hl) -> may_lend A oh = true.
Proof.
  unfold lendable; intros * E. destruct (solo A ml hl); [ | destruct (find _ _) as [[ | ] | ]; discriminate].
  destruct (find _ _) as [[h | ] | ] eqn:F; try discriminate. inv E. split; [auto | split; auto].
  intros oh I. apply find_none with (1 := F) in I. apply negb_false_iff in I. auto.
Qed.

Lemma claim_call_inv: forall C rh rr A L sg la l x A2,
  rel C rh rr A L -> Forall2 (vrel rh A) la l ->
  length (sig_params sg) = length la ->
  claim_call sg la A = Ok (x, A2) ->
  exists Ap, rel C rh rr Ap L /\ later rh rh A Ap /\ solo Ap (sig_params sg) la = true
  /\ rel C rh rr A2 L /\ later rh rh Ap A2 /\ handles (own A2) = handles (own Ap)
  /\ NoDup (given Ap (sig_params sg) la)
  /\ all_passed rh Ap A2 (sig_params sg) la l.
Proof.
  intros * R0 V0 LEN E. unfold claim_call in E. unfold bind in E at 1.
  destruct (strict_prune_all _ A) as [[u0 A0] | ] eqn:P; [ | discriminate].
  assert (R: rel C rh rr A0 L /\ later rh rh A A0).
  { clear - P R0. revert A A0 u0 P R0. generalize (pruned (sig_params sg) la).
    induction l; simpl; intros. { inv P. auto using later_refl. }
    unfold bind in P. destruct (strict_prune a A) as [[u A1] | ] eqn:Q; [ | discriminate].
    assert (X: rel C rh rr A1 L /\ later rh rh A A1).
    { destruct a as [h | ]; [ | inv Q; auto using later_refl]. unfold strict_prune in Q.
      destruct ((handles (own A))!h) as [s | ] eqn:H; [ | inv Q; auto using later_refl].
      destruct (alone A _); [ | discriminate]. destruct (prune_inv _ _ _ _ _ H Q) as (_ & O & N).
      eapply rel_pruned; eauto. }
    destruct X as [X1 X2]. destruct (IHl _ _ _ P X1). split; auto. eapply later_trans; eauto. }
  destruct R as [R LT0]. unfold bind in E at 1.
  destruct (lendable _ _ A0) as [[u1 A0'] | ] eqn:LE; [ | discriminate].
  destruct (lendable_inv _ _ _ _ _ LE) as (-> & SO & ML). clear LE.
  assert (V: Forall2 (vrel rh A0) la l) by (eapply vrel_list_later; eauto).
  exists A0. split; [auto | split; [auto | split; [auto | ]]].
  clear P LT0 R0 V0. unfold bind in E. rename A0 into A1'. set (A0 := A1') in *.
  destruct (give _ _ A0) as [[u A1] | ] eqn:G; try discriminate.
  assert (K: all_known A0 la).
  { clear - V. induction V; constructor; auto. destruct x; auto. apply H. }
  destruct (give_inv _ _ _ _ _ _ _ _ _ R K LEN G) as (R1 & LT1 & HS & ND & GV & OT & F1).
  destruct (lend_inv _ _ _ _ _ (all_known_same _ _ _ HS K) LEN E) as (O & N & F2).
  destruct (same_own _ _ _ _ _ _ R1 O N) as [R2 LT2].
  split; [auto | split; [eapply later_trans; eauto | split; [congruence | split; [auto | ]]]].
  assert (OL: forall s, usable_status A1 s = true -> usable_status A0 s = true).
  { intros s US. apply usable_status_inv in US. destruct US as [AC LV].
    apply usable_status_intro; auto.
    destruct (in_dec peq (status_resource s) (given A0 (sig_params sg) la)) as [I | I].
    apply GV in I. destruct I; congruence. rewrite <- OT; auto. }
  clear - V F1 F2 GV O HS OL ML. revert F1 GV. generalize (given A0 (sig_params sg) la).
  intros G0 F1 GV. revert l V F2 ML. generalize dependent (sig_params sg). intros ml F1.
  induction F1; intros l0 V F2 ML; inv V; inv F2; constructor; auto;
    [ | apply IHF1; auto; intros oh I; apply ML; destruct x; simpl; auto].
  destruct y0 as [h' | ]; [right | left; auto].
  destruct y as [h | ]; [ | simpl in H2; discriminate].
  destruct (consumes x) eqn:CM.
- destruct (H eq_refl h eq_refl) as (r & HH & I). apply GV in I. destruct I as [I1 I2].
  assert (US: usable_status A0 (Owner r) = true) by (apply usable_status_intro; auto).
  destruct (vrel_usable _ _ _ _ _ H2 HH US) as [Q | (h0 & Q & T)]; inv Q.
  exists h, (Owner r), h0. repeat (split; auto). simpl. rewrite O.
  destruct x; try discriminate; auto.
- destruct (H5 h eq_refl eq_refl) as (PM & s & HH & US). rewrite HS in HH.
  destruct (vrel_usable _ _ _ _ _ H2 HH (OL _ US)) as [Q | (h0 & Q & T)]; inv Q.
  exists h, s, h0. repeat (split; auto). rewrite O. apply usable_status_inv in US.
  destruct PM as [-> | ->]; [tauto | ]. split; [tauto | ].
  specialize (ML (Some h) (or_introl eq_refl)). unfold may_lend in ML. rewrite HH in ML.
  apply andb_true_iff in ML. exact ML.
Qed.

(** ** Entering the function *)

Lemma lent_named: forall A ml la, incl (lent A ml la) (named A la).
Proof.
  induction ml as [ | m ml]; intros [ | oa la] r I; simpl in *; try contradiction; [destruct m; contradiction | ].
  destruct m; try (destruct (resource_of A oa); simpl; auto; right; apply (IHml _ _ I); fail);
  try (destruct (resource_of A oa); simpl; [right | ]; apply (IHml _ _ I); fail).
  destruct (resource_of A oa); [destruct I; [left; auto | right; apply (IHml _ _ H)] | apply (IHml _ _ I)].
Qed.

(** Everything the caller can still use after the call is protected, along with
  what its own callers rely on. *)

Definition callee_context (C: context) (rh: handle -> option handle)
    (rr: resource -> resource) (A2: ledger) (p: option (resource * option resource)) : context :=
  mk_context
    (fun h' => keep_handle C h' \/ exists h s, tracks rh A2 h s h')
    (fun r' => keep_resource C r' \/
               exists h s h', tracks rh A2 h s h' /\ r' = rr (status_resource s))
    p.

Definition pinned (r: rmode) (lp: list (option handle)) : option resource :=
  match r with RBorrowOf n => nth n lp None | _ => None end.

(** What the pinned resource really is, given the actual arguments [l]. *)

Definition pin_for (r: rmode) (lp l: list (option handle)) (L: ledger)
    : option (resource * option resource) :=
  match r with
  | RBorrowOf n =>
      match nth n lp None with
      | Some p => Some (p, match nth n l None with
                           | Some h' => option_map status_resource (handles (own L))!h'
                           | None => None
                           end)
      | None => None
      end
  | _ => None
  end.

Lemma pin_for_pinned: forall r lp l L, option_map fst (pin_for r lp l L) = pinned r lp.
Proof. destruct r; simpl; auto. intros. destruct (nth n lp None); auto. Qed.

Section ENTER.

Variables (C CC: context) (rh: handle -> option handle) (rr: resource -> resource).
Variables (A A2 L: ledger).
Hypothesis R: rel C rh rr A L.
Hypothesis FREE: forall h s h', tracks rh A h s h' -> is_owner s = true ->
  (live (own A2))!(status_resource s) = Some false ->
  ~ keep_handle CC h' /\ ~ keep_resource CC (rr (status_resource s)).
Hypothesis SHUT: forall h s h', tracks rh A h s h' -> exclusive s = true ->
  (live (own A2))!(status_resource s) = Some false \/ lone A (status_resource s) = true ->
  forall h0, keep_handle CC h0 -> (handles (own L))!h0 <> Some (Borrower (rr (status_resource s))).

(** Where the usable handles of the function come from, while the remaining
  parameters, which consume [G], are not yet in place. [B] are all resources of these parameters, and [P] those that may be
  pruned. *)

Definition from_caller (G B P: list resource) (rhk: handle -> option handle)
                       (rrk: resource -> resource) (Ak: ledger) : Prop :=
  forall h s h', tracks rhk Ak h s h' ->
  exists hc sc hc', tracks rh A hc sc hc' /\ rrk (status_resource s) = rr (status_resource sc)
  /\ ~ In (status_resource sc) P
  /\ (exclusive s = true -> exclusive sc = true /\ (is_owner s = false -> ~ In (status_resource sc) B))
  /\ if is_owner s
     then is_owner sc = true /\ ~ In (status_resource sc) G
          /\ (live (own A2))!(status_resource sc) = Some false
     else (live (own A2))!(status_resource sc) = Some true.

(** The parameter that a usable handle of the function was made for. *)

Definition is_param (rrk: resource -> resource) (lp la l: list (option handle))
                    (h: handle) (s: status) (h': handle) : Prop :=
  status_resource s = h /\
  exists n hc sc, nth n lp None = Some h /\ nth n la None = Some hc
    /\ nth n l None = Some h' /\ tracks rh A hc sc h' /\ rrk h = rr (status_resource sc).

Lemma enter_one: forall m oa o G B P rhk rrk Ak mk,
  (mk = Owner /\ consumes m = true \/ mk = Borrower /\ m = PBorrow \/ mk = Lent /\ m = PPrune) ->
  passed rh A A2 m oa o ->
  rel CC rhk rrk Ak L ->
  from_caller (match oa with
               | Some h => match (handles (own A))!h with
                           | Some s => if consumes m then status_resource s :: G else G
                           | None => G
                           end
               | None => G
               end)
              (match resource_of A oa with Some r => r :: B | None => B end)
              (match m with PPrune => match resource_of A oa with Some r => r :: P | None => P end | _ => P end) rhk rrk Ak ->
  (forall r, resource_of A oa = Some r -> ~ In r (match m with PPrune => B | _ => P end)) -> incl P B ->
  (consumes m = true -> forall h s, oa = Some h -> (handles (own A))!h = Some s ->
     ~ In (status_resource s) G) ->
  let A1 := with_new mk Ak nil in
  exists rhk' rrk', rel CC rhk' rrk' A1 L /\ later rhk rhk' Ak A1
  /\ vrel rhk' A1 (Some (next Ak)) o
  /\ from_caller G B P rhk' rrk' A1
  /\ (forall r, Plt r (next Ak) -> rrk' r = rrk r)
  /\ (forall h s h', tracks rhk' A1 h s h' ->
        tracks rhk Ak h s h'
        \/ (status_resource s = h /\ h = next Ak /\ exists hc sc,
             oa = Some hc /\ o = Some h' /\ tracks rh A hc sc h'
             /\ rrk' h = rr (status_resource sc))).
Proof.
  intros * MK PS RK FC SOLO PB ND A1.
  assert (MK': forall r, status_resource (mk r) = r /\ active (mk r) = true)
    by (intros; destruct MK as [[-> _] | [[-> _] | [-> _]]]; auto).
  assert (OWN: is_owner (mk (next Ak)) = consumes m)
    by (destruct MK as [[-> ->] | [[-> ->] | [-> ->]]]; auto).
  assert (EXC: exclusive (mk (next Ak)) = consumes m || match m with PPrune => true | _ => false end)
    by (destruct MK as [[-> CM] | [[-> ->] | [-> ->]]]; auto; rewrite CM; auto).
  destruct (rel_bounded _ _ _ _ _ RK) as (B1 & B2 & B3).
  (* The resource behind the argument, if it is tracked. *)
  assert (HO: exists ho, forall h', o = Some h' -> exists h s,
     oa = Some h /\ tracks rh A h s h' /\ ho = rr (status_resource s)
     /\ (if consumes m then is_owner s = true /\ (live (own A2))!(status_resource s) = Some false
         else (live (own A2))!(status_resource s) = Some true)
     /\ (m = PPrune -> exclusive s = true /\ lone A (status_resource s) = true)).
  { destruct PS as [-> | (h & s & h' & -> & -> & T & X)].
    exists 1%positive; discriminate.
    exists (rr (status_resource s)). intros h0 Q; inv Q. exists h, s.
    split; [auto | split; [auto | split; [auto | ]]].
    destruct m; simpl in *; try tauto; split; try tauto; try discriminate. }
  destruct HO as [ho HO].
  assert (NEW: rel CC (upd rhk (next Ak) o) (upd rrk (next Ak) ho) A1 L
     /\ later rhk (upd rhk (next Ak) o) Ak A1
     /\ vrel (upd rhk (next Ak) o) A1 (Some (next Ak)) o).
  { apply new_resource; auto. intros h' Q. rewrite OWN, EXC.
    destruct (HO _ Q) as (h & s & -> & T & -> & X & XP).
    assert (XE: consumes m || match m with PPrune => true | _ => false end = true -> exclusive s = true).
    { destruct (consumes m); simpl. intros _; apply owner_exclusive; tauto.
      intros Z. apply XP. destruct m; auto; discriminate. }
    assert (RO: resource_of A (Some h) = Some (status_resource s)) by (destruct T as (T1 & _); simpl; rewrite T1; auto).
    destruct (rel_status _ _ _ _ _ R _ _ _ T) as (s' & P1 & (P2 & P3 & P4) & P5).
    exists s'. do 3 (split; [auto | ]). split; [ | split; [auto | split; [ | split]]].
    - intros CM. auto.
    - intros h2 s2 h2' T2 OO EQ.
      destruct (FC _ _ _ T2) as (hc & sc & hc' & Tc & E & YP & YB & Y). rewrite E in EQ. rewrite RO in YP, YB, SOLO.
      destruct T as (T1 & T1' & T1''). rewrite T1 in *.
      destruct (match m with PPrune => true | _ => false end) eqn:PP.
      { destruct m; try discriminate. apply YP. left.
        eapply (rel_unique _ _ _ _ _ R) with (h1 := h) (h2 := hc); eauto. split; eauto. }
      rewrite orb_false_r in OO.
      destruct (consumes m) eqn:CM.
      + destruct X as [X1 X2].
        assert (Z: status_resource s = status_resource sc).
        { eapply (rel_unique _ _ _ _ _ R) with (h1 := h) (h2 := hc); eauto. split; eauto. }
        destruct (is_owner s2).
        * destruct Y as (_ & Y & _). apply Y. rewrite Z. left; auto.
        * congruence.
      + destruct OO as [OO | OO]; try discriminate. destruct (YB OO) as [YE YN].
        assert (Z: status_resource sc = status_resource s).
        { eapply (rel_unique _ _ _ _ _ R) with (h1 := hc) (h2 := h); eauto. split; eauto. }
        destruct (is_owner s2) eqn:OS; [destruct Y as (Y1 & _ & Y3); congruence | ].
        apply (YN eq_refl). left; auto.
    - intros EX. apply SHUT with (h := h) (h' := h'); auto. destruct (consumes m) eqn:CM; [left; tauto | right].
      apply XP. destruct m; auto; discriminate.
    - intros CM. rewrite CM in X. destruct X. eauto. }
  destruct NEW as (RN & LT & V).
  exists (upd rhk (next Ak) o), (upd rrk (next Ak) ho).
  assert (OLD: forall h s h', tracks (upd rhk (next Ak) o) A1 h s h' ->
     (h = next Ak /\ s = mk (next Ak) /\ o = Some h')
     \/ (h <> next Ak /\ status_resource s <> next Ak /\ tracks rhk Ak h s h')).
  { intros h s h' (X & Y & Z). unfold A1 in X; simpl in X.
    rewrite PTree.gsspec in X. destruct (peq h (next Ak)).
    - left. subst h. inv X. rewrite upd_same in Z. auto.
    - right. rewrite upd_other in Z by auto. split; auto.
      assert (NR: status_resource s <> next Ak)
        by (intro Q; apply B3 in X; rewrite Q in X; positives).
      split; auto. split; auto. split; auto.
      apply usable_status_inv in Y. destruct Y as [AC LV]. unfold A1 in LV; simpl in LV.
      rewrite PTree.gso in LV by auto. apply usable_status_intro; auto. }
  split; [auto | split; [auto | split; [auto | split; [ | split]]]].
- intros h s h' T. destruct (OLD _ _ _ T) as [(-> & -> & Q) | (N1 & N2 & T1)].
  + destruct (HO _ Q) as (hc & sc & Q1 & Tc & Q2 & X & XP). exists hc, sc, h'.
    destruct (MK' (next Ak)) as [-> _]. rewrite upd_same, OWN, EXC.
    assert (RO: resource_of A oa = Some (status_resource sc)) by (subst oa; destruct Tc as (T1 & _); simpl; rewrite T1; auto).
    specialize (SOLO _ RO).
    split; [auto | split; [auto | split; [ | split]]].
    { destruct m; auto. }
    { intros EX. destruct (consumes m) eqn:CM; [split; [apply owner_exclusive; tauto | discriminate] | ].
      destruct m; try discriminate. split; [tauto | auto]. }
    destruct (consumes m) eqn:CM; auto. destruct X. split; [auto | split; auto].
    eapply ND; eauto. apply Tc.
  + destruct (FC _ _ _ T1) as (hc & sc & hc' & Tc & E & YP & YB & Y). exists hc, sc, hc'.
    rewrite upd_other by auto. split; [auto | split; [auto | split; [ | split]]].
    { intro I. apply YP. destruct m; auto. destruct (resource_of A oa); simpl; auto. }
    { intros EX. destruct (YB EX) as [Z1 Z2]. split; auto. intros EY I. apply (Z2 EY). destruct (resource_of A oa); simpl; auto. }
    destruct (is_owner s); auto. destruct Y as (Y1 & Y2 & Y3). split; [auto | split; auto].
    intro I. apply Y2. destruct oa as [h0 | ]; auto.
    destruct ((handles (own A))!h0); auto. destruct (consumes m); auto. right; auto.
- intros r LTr. apply upd_other. intro; subst; positives.
- intros h s h' T. destruct (OLD _ _ _ T) as [(-> & -> & Q) | (N1 & N2 & T1)]; auto.
  right. destruct (MK' (next Ak)) as [-> _]. split; [auto | split; [auto | ]].
  destruct (HO _ Q) as (hc & sc & Q1 & Tc & Q2 & X & _). exists hc, sc.
  rewrite upd_same. auto.
Qed.

Lemma enter_all: forall ml la l, all_passed rh A A2 ml la l ->
  forall rhk rrk Ak,
  rel CC rhk rrk Ak L -> NoDup (given A ml la) -> solo A ml la = true ->
  from_caller (given A ml la) (named A la) (lent A ml la) rhk rrk Ak ->
  let lp := fst (enter_params ml Ak) in
  let A' := snd (enter_params ml Ak) in
  exists rhk' rrk', rel CC rhk' rrk' A' L /\ later rhk rhk' Ak A'
  /\ Forall2 (vrel rhk' A') lp l
  /\ Ple (next Ak) (next A')
  /\ (forall r, Plt r (next Ak) -> rrk' r = rrk r)
  /\ (forall n p, nth n lp None = Some p -> Ple (next Ak) p /\ Plt p (next A'))
  /\ (forall n1 n2 p, nth n1 lp None = Some p -> nth n2 lp None = Some p -> n1 = n2)
  /\ (forall h s h', tracks rhk' A' h s h' ->
        tracks rhk Ak h s h' \/ is_param rrk' lp la l h s h').
Proof.
  induction 1; intros rhk rrk Ak RK ND SO FC; cbv zeta.
- simpl. exists rhk, rrk. split; [auto | split; [apply later_refl | split; [constructor | ]]].
  split; [apply Ple_refl | split; [auto | split; [ | split; [ | auto]]]];
  intros; destruct n || destruct n1; discriminate.
- assert (SKIP: (m = PIgnore \/ m = POverlap) \/ (m <> PIgnore /\ m <> POverlap))
    by (destruct m; auto; right; split; discriminate).
  destruct SKIP as [IG | [TR TR2]].
  + (* an ignored parameter *)
    assert (GE: given A (m :: ml) (oa :: la) = given A ml la).
    { destruct IG; subst m; simpl; (destruct oa; auto; destruct ((handles (own A))!h); auto). }
    rewrite GE in *.
    simpl in SO. apply andb_true_iff in SO. destruct SO as [_ SO].
    assert (FC': from_caller (given A ml la) (named A la) (lent A ml la) rhk rrk Ak).
    { intros h s h' T. destruct (FC _ _ _ T) as (hc & sc & hc' & Tc & E & YP & YB & Y). exists hc, sc, hc'.
      split; [auto | split; [auto | split; [ | split; [ | auto]]]].
      - destruct IG; subst m; auto.
      - intros EX. destruct (YB EX) as [Z1 Z2]. split; auto. intros EY I. apply (Z2 EY). simpl. destruct (resource_of A oa); simpl; auto. }
    assert (EN: enter_params (m :: ml) Ak = let (l, A2) := enter_params ml Ak in (None :: l, A2))
      by (destruct IG; subst m; auto).
    rewrite EN. simpl.
    destruct (IHall_passed rhk rrk Ak RK ND SO FC')
      as (rhk' & rrk' & P1 & P2 & P3 & P4 & P5 & P6 & P7 & P8).
    destruct (enter_params ml Ak) as [lp A'] eqn:EP. simpl in *.
    exists rhk', rrk'. split; [auto | split; [auto | split]].
    { constructor; auto. simpl. destruct H as [ | (? & ? & ? & _ & _ & _ & N)]; auto. exfalso. destruct IG; subst m; exact N. }
    split; [auto | split; [auto | split; [ | split]]].
    { intros [ | n] p Q; try discriminate. eapply P6; eauto. }
    { intros [ | n1] [ | n2] p Q1 Q2; try discriminate. f_equal; eapply P7; eauto. }
    { intros h s h' T. destruct (P8 _ _ _ T) as [T1 | (Q & n & hc & sc & T1)]; auto.
      right. split; auto. exists (S n), hc, sc. auto. }
  + (* a parameter with a resource of its own *)
    set (mk := match m with PMove | PDrop => Owner | PPrune => Lent | _ => Borrower end).
    assert (MK: mk = Owner /\ consumes m = true \/ mk = Borrower /\ m = PBorrow \/ mk = Lent /\ m = PPrune)
      by (unfold mk; destruct m; auto; congruence).
    assert (EP: enter_params (m :: ml) Ak =
       (Some (next Ak) :: fst (enter_params ml (with_new mk Ak nil)),
        snd (enter_params ml (with_new mk Ak nil)))).
    { unfold mk. destruct m; try congruence; simpl;
      match goal with |- (let (_, _) := ?x in _) = _ => destruct x end; auto. }
    rewrite EP. simpl fst; simpl snd.
    assert (ND1: consumes m = true -> forall h s, oa = Some h -> (handles (own A))!h = Some s ->
       ~ In (status_resource s) (given A ml la)).
    { intros CM h s -> HH. simpl in ND. rewrite HH, CM in ND. inv ND; auto. }
    assert (ND2: NoDup (given A ml la)).
    { simpl in ND. destruct oa; auto. destruct ((handles (own A))!h); auto.
      destruct (consumes m); auto. inv ND; auto. }
    assert (FC1: from_caller (match oa with
               | Some h => match (handles (own A))!h with
                           | Some s => if consumes m then status_resource s :: given A ml la
                                       else given A ml la
                           | None => given A ml la
                           end
               | None => given A ml la
               end)
              (match resource_of A oa with Some r => r :: named A la | None => named A la end)
              (match m with PPrune => match resource_of A oa with Some r => r :: lent A ml la | None => lent A ml la end | _ => lent A ml la end)
              rhk rrk Ak) by (destruct m; exact FC).
    simpl in SO. apply andb_true_iff in SO. destruct SO as [SO1 SO2].
    assert (SO3: forall r, resource_of A oa = Some r -> ~ In r (match m with PPrune => named A la | _ => lent A ml la end)).
    { intros r E. rewrite E in SO1. apply negb_true_iff in SO1. destruct (in_dec _ _ _); [discriminate | auto]. }
    destruct (enter_one _ _ _ _ _ _ _ _ _ _ MK H RK FC1 SO3 (lent_named _ _ _) ND1)
      as (rh1 & rr1 & R1 & LT1 & V1 & FC2 & RR1 & OLD1).
    destruct (IHall_passed rh1 rr1 _ R1 ND2 SO2 FC2)
      as (rhk' & rrk' & P1 & P2 & P3 & P4 & P5 & P6 & P7 & P8).
    destruct (enter_params ml (with_new mk Ak nil)) as [lp A']. simpl in *.
    exists rhk', rrk'. split; [auto | split; [eapply later_trans; eauto | split]].
    { constructor; auto. eapply vrel_later; eauto. }
    split; [positives | split; [ | split; [ | split]]].
    { intros r Q. rewrite P5 by positives. auto. }
    { intros [ | n] p Q. inv Q. positives. apply P6 in Q. positives. }
    { intros [ | n1] [ | n2] p Q1 Q2; auto.
      - inv Q1. apply P6 in Q2. positives.
      - inv Q2. apply P6 in Q1. positives.
      - f_equal; eapply P7; eauto. }
    { intros h s h' T. destruct (P8 _ _ _ T) as [T1 | (Q & n & hc & sc & T1)].
      - destruct (OLD1 _ _ _ T1) as [T2 | (Q1 & Q2 & hc & sc & Q3 & Q4 & Q5 & Q6)]; auto.
        right. split; auto. exists O, hc, sc. simpl. subst h.
        split; [f_equal; symmetry; exact Q2 | split; [auto | split; [auto | split; [auto | ]]]].
        rewrite P5; [exact Q6 | ]. rewrite Q2. positives.
      - right. split; auto. exists (S n), hc, sc. auto. }
Qed.

End ENTER.

(** The function starts with an empty abstract ledger, extended by its
  parameters. *)

Lemma tracks_init: forall rh h s h', ~ tracks rh ledger_init h s h'.
Proof. intros rh h s h' (X & _). simpl in X. rewrite PTree.gempty in X. discriminate. Qed.

Lemma bounded_init: bounded ledger_init.
Proof. apply inv_bounded, inv_init. Qed.

Lemma callee_kept: forall C rh rr A2 L p, rel C rh rr A2 L ->
  let CC := callee_context C rh rr A2 p in
  (forall h, keep_handle CC h -> Plt h (next L))
  /\ (forall r, keep_resource CC r -> Plt r (next L)).
Proof.
  intros * R. destruct (rel_kept _ _ _ _ _ R) as [K1 K2].
  pose proof (inv_bounded _ (rel_inv _ _ _ _ _ R)) as BL. split; simpl.
- intros h' [Q | (h & s & T)]; auto.
  destruct (rel_status _ _ _ _ _ R _ _ _ T) as (s' & X & _). eapply known_bound; eauto.
- intros r' [Q | (h & s & h' & T & ->)]; auto.
  destruct (rel_status _ _ _ _ _ R _ _ _ T) as (s' & _ & _ & X). eapply live_bound; eauto.
Qed.

Theorem enter_callee: forall C rh rr A A2 L ml la l r,
  rel C rh rr A L -> rel C rh rr A2 L -> later rh rh A A2 ->
  handles (own A2) = handles (own A) ->
  NoDup (given A ml la) -> solo A ml la = true -> all_passed rh A A2 ml la l ->
  let lp := fst (enter_params ml ledger_init) in
  let A' := snd (enter_params ml ledger_init) in
  exists rhk rrk,
    rel (callee_context C rh rr A2 (pin_for r lp l L)) rhk rrk A' L
    /\ Forall2 (vrel rhk A') lp l.
Proof.
  intros * R R2 LT HS ND SO AP lp A'.
  set (CC := callee_context C rh rr A2 None).
  assert (T2: forall h s h', tracks rh A2 h s h' -> tracks rh A h s h'
              /\ (live (own A2))!(status_resource s) = Some true).
  { intros h s h' (X & Y & Z). rewrite HS in X.
    assert (K: known A h) by (unfold known; congruence).
    destruct (LT h K) as [_ U]. destruct U as [(s1 & U1 & U2) _].
    exists s; rewrite HS; auto. apply usable_status_inv in Y.
    split; [ | tauto]. split; auto. split; auto. congruence. }
  assert (FREE: forall h s h', tracks rh A h s h' -> is_owner s = true ->
    (live (own A2))!(status_resource s) = Some false ->
    ~ keep_handle CC h' /\ ~ keep_resource CC (rr (status_resource s))).
  { intros h s h' T O D. destruct (rel_free _ _ _ _ _ R _ _ _ T O) as [F1 F2].
    assert (NE: forall h2 s2 h2', tracks rh A2 h2 s2 h2' ->
              rr (status_resource s) <> rr (status_resource s2)).
    { intros h2 s2 h2' T0 Q. apply T2 in T0. destruct T0 as [T0 LV].
      pose proof (rel_unique _ _ _ _ _ R _ _ _ _ _ _ T (owner_exclusive _ O) T0 Q). congruence. }
    split; simpl; intros [Q | Q]; auto.
    - destruct Q as (h2 & s2 & T0).
      destruct (rel_status _ _ _ _ _ R _ _ _ T) as (s' & X1 & (X2 & _) & _).
      destruct (rel_status _ _ _ _ _ R2 _ _ _ T0) as (s'' & Y1 & (Y2 & _) & _).
      eapply NE; eauto. congruence.
    - destruct Q as (h2 & s2 & h2' & T0 & Q). eapply NE; eauto. }
  assert (SHUT: forall h s h', tracks rh A h s h' -> exclusive s = true ->
    (live (own A2))!(status_resource s) = Some false \/ lone A (status_resource s) = true ->
    forall h0, keep_handle CC h0 -> (handles (own L))!h0 <> Some (Borrower (rr (status_resource s)))).
  { intros h s h' T O D h0 [K | (h2 & s2 & T0)] Q. { exact (rel_shut _ _ _ _ _ R _ _ _ T O _ K Q). }
    destruct (rel_status _ _ _ _ _ R2 _ _ _ T0) as (s'' & Y1 & (Y2 & _ & Y3) & _).
    rewrite Q in Y1. inv Y1. simpl in Y2, Y3. apply T2 in T0. destruct T0 as [T0 LV].
    pose proof (rel_unique _ _ _ _ _ R _ _ _ _ _ _ T O T0 Y2) as E.
    destruct D as [D | D]; [congruence | ].
    destruct T0 as (X1 & X2 & _). unfold lone in D. rewrite forallb_forall in D.
    specialize (D _ (PTree.elements_correct _ _ X1)). simpl in D. rewrite X2, E, peq_same in D. simpl in D.
    specialize (Y3 D). discriminate. }
  destruct (callee_kept _ _ _ _ _ None R2) as [K1 K2].
  assert (R0: rel CC (fun _ => None) (fun x => x) ledger_init L).
  { constructor; auto using bounded_init; try (apply R);
    try (intros; exfalso; eapply tracks_init; eauto; fail).
    simpl. discriminate. }
  destruct (enter_all C CC rh rr A A2 L R FREE SHUT _ _ _ AP _ _ _ R0 ND SO)
    as (rhk & rrk & P1 & P2 & P3 & P4 & P5 & P6 & P7 & P8).
  { intros h s h' T. exfalso; eapply tracks_init; eauto. }
  exists rhk, rrk. split; auto. fold lp A' in P1, P3, P4, P6, P7, P8 |- *.
  destruct P1. constructor; auto. simpl. intros p x Q.
  destruct r; try discriminate. simpl in Q.
  destruct (nth n lp None) as [p0 | ] eqn:NP; inv Q. split. eapply P6; eauto.
  intros h s h' T Q. destruct (P8 _ _ _ T) as [T0 | (Q1 & m & hc & sc & N1 & N2 & N3 & Tc & E)].
  exfalso; eapply tracks_init; eauto.
  assert (HP: h = p) by congruence. rewrite HP in *.
  assert (MN: m = n) by exact (P7 _ _ _ N1 NP). rewrite MN in *.
  rewrite N3. destruct (Simulation.rel_status _ _ _ _ _ R _ _ _ Tc) as (s' & X & (Y & _) & _).
  rewrite X. simpl. congruence.
Qed.

(** ** While the function runs *)

(** Whatever it does, the caller's abstract state still stands for the real one. *)

Lemma caller_kept: forall C rh rr A2 L L' p,
  rel C rh rr A2 L -> inv L' -> respects (callee_context C rh rr A2 p) L L' ->
  rel C rh rr A2 L'.
Proof.
  intros * R I (S1 & S2 & N). eapply rel_real; eauto.
  intros h s h' T. split; [apply S1 | apply S2]; simpl; right; eauto 6.
  intros h r' K. rewrite S1; simpl; auto.
Qed.

Lemma respects_caller: forall C rh rr A2 L L' p,
  respects (callee_context C rh rr A2 p) L L' -> respects C L L'.
Proof.
  intros * (S1 & S2 & N). split; [ | split]; auto; intros;
  [apply S1 | apply S2]; simpl; auto.
Qed.

(** ** Returning to the caller *)

(** What the pinned resource is for the caller. *)

Definition pin_means (rh: handle -> option handle) (rr: resource -> resource)
    (A2: ledger) (la: list (option handle)) (r: rmode)
    (p: option (resource * option resource)) : Prop :=
  forall n q x, r = RBorrowOf n -> p = Some (q, Some x) ->
  exists hc sc hc', nth n la None = Some hc /\ tracks rh A2 hc sc hc'
                    /\ x = rr (status_resource sc).

Definition borrows_well (ml: list pmode) (r: rmode) : bool :=
  match r with
  | RBorrowOf n => match nth n ml PIgnore with PBorrow | PPrune => true | _ => false end
  | _ => true
  end.

Lemma all_passed_nth: forall rh A A2 ml la l, all_passed rh A A2 ml la l ->
  forall n, passed rh A A2 (nth n ml PIgnore) (nth n la None) (nth n l None).
Proof.
  induction 1; intros [ | n]; simpl; auto; left; auto.
Qed.

Lemma pin_for_means: forall C rh rr A A2 L ml la l r lp,
  rel C rh rr A L -> handles (own A2) = handles (own A) ->
  all_passed rh A A2 ml la l -> borrows_well ml r = true ->
  pin_means rh rr A2 la r (pin_for r lp l L).
Proof.
  intros * R HS AP BW n q x -> Q. simpl in Q, BW.
  destruct (nth n lp None); inv Q.
  pose proof (all_passed_nth _ _ _ _ _ _ AP n) as P.
  destruct (nth n l None) as [h' | ]; try discriminate.
  destruct (nth n ml PIgnore); try discriminate.
  all: destruct P as [ | (hc & sc & h0 & X1 & X2 & T & LV)]; try discriminate; inv X2.
  2: destruct LV as [LV _].
  all: (destruct (rel_status _ _ _ _ _ R _ _ _ T) as (s' & X & (Y & _) & _);
  rewrite X in H1; inv H1; exists hc, sc, h0; split; auto; split; auto;
  destruct T as (T1 & T2 & T3); split; [congruence | split; auto];
  apply usable_status_inv in T2; apply usable_status_intro; tauto).
Qed.

Theorem return_to_caller: forall C rh rr A2 L la p r rhf rrf Af oa o oc A3,
  rel C rh rr A2 L ->
  Forall (fun oh => match oh with Some h => known A2 h | None => True end) la ->
  rel (callee_context C rh rr A2 p) rhf rrf Af L ->
  pin_means rh rr A2 la r p ->
  vrel rhf Af oa o -> owes r (option_map fst p) oa Af = true ->
  claim_result r la A2 = Ok (oc, A3) ->
  exists rh' rr', rel C rh' rr' A3 L /\ later rh rh' A2 A3 /\ vrel rh' A3 oc o.
Proof.
  intros * R KN RF PM V OW CR.
  (* The result, if it is tracked. *)
  assert (RES: o = None \/ exists h s h', oa = Some h /\ o = Some h' /\ tracks rhf Af h s h'
     /\ match r with
        | RNone => False
        | ROwned | RMoveOf _ => is_owner s = true
        | RBorrowOf _ => exists q x, p = Some (q, x) /\ status_resource s = q
        end).
  { destruct oa as [h | ]; [ | left; exact V]. unfold owes in OW.
    destruct ((handles (own Af))!h) as [s | ] eqn:H; try discriminate.
    apply andb_true_iff in OW. destruct OW as [US OW].
    destruct (vrel_usable _ _ _ _ _ V H US) as [ | (h' & -> & T)]; auto.
    right. exists h, s, h'. do 3 (split; [auto | ]).
    destruct r; auto. discriminate.
    destruct p as [[q x] | ]; try discriminate. simpl in OW.
    apply proj_sumbool_true in OW. eauto. }
  assert (OWNED: acquire A2 = Ok (oc, A3) ->
     (o = None \/ exists h s h', oa = Some h /\ o = Some h' /\ tracks rhf Af h s h'
        /\ is_owner s = true) ->
     exists rh' rr', rel C rh' rr' A3 L /\ later rh rh' A2 A3 /\ vrel rh' A3 oc o).
  { intros E Q. follow (acquire_new _ (rel_bounded _ _ _ _ _ R)) E.
    assert (HO: exists ho, forall h', o = Some h' -> exists h s,
       tracks rhf Af h s h' /\ is_owner s = true /\ ho = rrf (status_resource s)).
    { destruct Q as [-> | (h & s & h' & _ & -> & T & O)].
      exists 1%positive; discriminate.
      exists (rrf (status_resource s)). intros h0 Q; inv Q; eauto. }
    destruct HO as [ho HO]. do 2 eexists.
    apply new_resource with (mk := Owner) (o := o) (ho := ho) (rr := rr); auto.
    intros h' Q'. destruct (HO _ Q') as (h & s & T & O & ->).
    destruct (rel_status _ _ _ _ _ RF _ _ _ T) as (s' & X1 & (X2 & X3 & X4) & X5).
    destruct (rel_free _ _ _ _ _ RF _ _ _ T O) as [F1 F2]. simpl in F1, F2.
    pose proof (owner_exclusive _ O) as OE. exists s'. do 5 (split; [auto | ]). split.
    - intros h2 s2 h2' T2 _ Q2. apply F2. right. eauto 6.
    - split. { intros _ h0 K. apply (rel_shut _ _ _ _ _ RF _ _ _ T (owner_exclusive _ O)). left; auto. }
      intros _. split; intro; [apply F1 | apply F2]; auto. }
  destruct r; simpl in CR.
- inv CR. destruct RES as [-> | (? & ? & ? & _ & _ & _ & [])].
  exists rh, rr. simpl. auto using later_refl.
- auto.
- auto.
- destruct (nth n la None) as [hc | ] eqn:NA.
  + assert (K: known A2 hc).
    { assert (I: In (Some hc) la).
      { rewrite <- NA. apply nth_In. destruct (lt_dec n (length la)); auto.
        rewrite nth_overflow in NA by lia. discriminate. }
      rewrite Forall_forall in KN. apply (KN _ I). }
    unfold known in K. destruct ((handles (own A2))!hc) as [sc | ] eqn:HH; [ | congruence].
    destruct (borrow_inv _ _ _ _ _ (rel_bounded _ _ _ _ _ R) HH CR) as (US & -> & O & N).
    do 2 eexists. eapply new_borrower; eauto.
    intros h' ->. destruct RES as [ | (h & s & h0 & _ & Q & T & q & x & -> & E)];
      try discriminate. inv Q.
    destruct (rel_pin _ _ _ _ _ RF _ _ eq_refl) as [_ PN].
    specialize (PN _ _ _ T eq_refl). subst x.
    destruct (PM _ _ _ eq_refl eq_refl) as (hc1 & sc1 & hc' & N1 & Tc & E).
    rewrite NA in N1; inv N1. destruct Tc as (T1 & T2 & T3). rewrite HH in T1; inv T1.
    split. exists hc'; split; auto.
    destruct (rel_status _ _ _ _ _ RF _ _ _ T) as (s' & X1 & (X2 & X3 & X4) & X5).
    exists s'. split; [auto | split; [auto | congruence]].
  + simpl in CR. inv CR.
    assert (o = None).
    { destruct RES as [ | (h & s & h0 & _ & Q & T & q & x & -> & E)]; auto.
      destruct (rel_pin _ _ _ _ _ RF _ _ eq_refl) as [_ PN].
      specialize (PN _ _ _ T E). subst x.
      destruct (PM _ _ _ eq_refl eq_refl) as (hc1 & sc1 & hc' & N1 & _). congruence. }
    subst o. exists rh, rr. simpl. auto using later_refl.
Qed.
