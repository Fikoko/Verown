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
  | PBorrow :: ml', h :: hl' => bind (use h) (fun _ => lend ml' hl')
  | (PIgnore | POverlap) :: ml', h :: hl' =>
      match h with None => lend ml' hl' | Some _ => fun _ => Bad Malformed end
  | _ :: ml', _ :: hl' => lend ml' hl'
  | _, _ => ret tt
  end.

Definition claim_call (sg: fsig) (hl: list (option handle)) : M unit :=
  bind (give (sig_params sg) hl) (fun _ => lend (sig_params sg) hl).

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
        m = PBorrow /\ exists s, (handles (own A))!h = Some s /\ usable_status A s = true)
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
  | PMove | PDrop => is_owner s = true /\ (live (own A2))!(status_resource s) = Some false
  end.

Inductive all_passed (rh: handle -> option handle) (A A2: ledger) :
    list pmode -> list (option handle) -> list (option handle) -> Prop :=
  | all_passed_nil: all_passed rh A A2 nil nil nil
  | all_passed_cons: forall m oa o ml la l,
      passed rh A A2 m oa o -> all_passed rh A A2 ml la l ->
      all_passed rh A A2 (m :: ml) (oa :: la) (o :: l).

Lemma claim_call_inv: forall C rh rr A L sg la l x A2,
  rel C rh rr A L -> Forall2 (vrel rh A) la l ->
  length (sig_params sg) = length la ->
  claim_call sg la A = Ok (x, A2) ->
  rel C rh rr A2 L /\ later rh rh A A2 /\ handles (own A2) = handles (own A)
  /\ NoDup (given A (sig_params sg) la)
  /\ all_passed rh A A2 (sig_params sg) la l.
Proof.
  intros * R V LEN E. unfold claim_call, bind in E.
  destruct (give _ _ A) as [[u A1] | ] eqn:G; try discriminate.
  assert (K: all_known A la).
  { clear - V. induction V; constructor; auto. destruct x; auto. apply H. }
  destruct (give_inv _ _ _ _ _ _ _ _ _ R K LEN G) as (R1 & LT1 & HS & ND & GV & OT & F1).
  destruct (lend_inv _ _ _ _ _ (all_known_same _ _ _ HS K) LEN E) as (O & N & F2).
  destruct (same_own _ _ _ _ _ _ R1 O N) as [R2 LT2].
  split; [auto | split; [eapply later_trans; eauto | split; [congruence | split; [auto | ]]]].
  assert (OL: forall s, usable_status A1 s = true -> usable_status A s = true).
  { intros s US. apply usable_status_inv in US. destruct US as [AC LV].
    apply usable_status_intro; auto.
    destruct (in_dec peq (status_resource s) (given A (sig_params sg) la)) as [I | I].
    apply GV in I. destruct I; congruence. rewrite <- OT; auto. }
  clear - V F1 F2 GV O HS OL. revert F1 GV. generalize (given A (sig_params sg) la).
  intros G0 F1 GV. revert l V F2. generalize dependent (sig_params sg). intros ml F1.
  induction F1; intros l0 V F2; inv V; inv F2; constructor; auto.
  destruct y0 as [h' | ]; [right | left; auto].
  destruct y as [h | ]; [ | simpl in H2; discriminate].
  destruct (consumes x) eqn:CM.
- destruct (H eq_refl h eq_refl) as (r & HH & I). apply GV in I. destruct I as [I1 I2].
  assert (US: usable_status A (Owner r) = true) by (apply usable_status_intro; auto).
  destruct (vrel_usable _ _ _ _ _ H2 HH US) as [Q | (h0 & Q & T)]; inv Q.
  exists h, (Owner r), h0. repeat (split; auto). simpl. rewrite O.
  destruct x; try discriminate; auto.
- destruct (H5 h eq_refl eq_refl) as (-> & s & HH & US). rewrite HS in HH.
  destruct (vrel_usable _ _ _ _ _ H2 HH (OL _ US)) as [Q | (h0 & Q & T)]; inv Q.
  exists h, s, h0. repeat (split; auto). rewrite O. apply usable_status_inv in US. tauto.
Qed.

(** ** Entering the function *)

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

(** Where the usable handles of the function come from, while the remaining
  parameters, which consume [G], are not yet in place. *)

Definition from_caller (G: list resource) (rhk: handle -> option handle)
                       (rrk: resource -> resource) (Ak: ledger) : Prop :=
  forall h s h', tracks rhk Ak h s h' ->
  exists hc sc hc', tracks rh A hc sc hc' /\ rrk (status_resource s) = rr (status_resource sc)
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

Lemma enter_one: forall m oa o G rhk rrk Ak mk,
  (mk = Owner /\ consumes m = true \/ mk = Borrower /\ m = PBorrow) ->
  passed rh A A2 m oa o ->
  rel CC rhk rrk Ak L ->
  from_caller (match oa with
               | Some h => match (handles (own A))!h with
                           | Some s => if consumes m then status_resource s :: G else G
                           | None => G
                           end
               | None => G
               end) rhk rrk Ak ->
  (consumes m = true -> forall h s, oa = Some h -> (handles (own A))!h = Some s ->
     ~ In (status_resource s) G) ->
  let A1 := with_new mk Ak nil in
  exists rhk' rrk', rel CC rhk' rrk' A1 L /\ later rhk rhk' Ak A1
  /\ vrel rhk' A1 (Some (next Ak)) o
  /\ from_caller G rhk' rrk' A1
  /\ (forall r, Plt r (next Ak) -> rrk' r = rrk r)
  /\ (forall h s h', tracks rhk' A1 h s h' ->
        tracks rhk Ak h s h'
        \/ (status_resource s = h /\ h = next Ak /\ exists hc sc,
             oa = Some hc /\ o = Some h' /\ tracks rh A hc sc h'
             /\ rrk' h = rr (status_resource sc))).
Proof.
  intros * MK PS RK FC ND A1.
  assert (MK': forall r, status_resource (mk r) = r /\ active (mk r) = true)
    by (intros; destruct MK as [[-> _] | [-> _]]; auto).
  assert (OWN: is_owner (mk (next Ak)) = consumes m)
    by (destruct MK as [[-> ->] | [-> ->]]; auto).
  destruct (rel_bounded _ _ _ _ _ RK) as (B1 & B2 & B3).
  (* The resource behind the argument, if it is tracked. *)
  assert (HO: exists ho, forall h', o = Some h' -> exists h s,
     oa = Some h /\ tracks rh A h s h' /\ ho = rr (status_resource s)
     /\ (if consumes m then is_owner s = true /\ (live (own A2))!(status_resource s) = Some false
         else (live (own A2))!(status_resource s) = Some true)).
  { destruct PS as [-> | (h & s & h' & -> & -> & T & X)].
    exists 1%positive; discriminate.
    exists (rr (status_resource s)). intros h0 Q; inv Q. exists h, s.
    destruct m; simpl; tauto. }
  destruct HO as [ho HO].
  assert (NEW: rel CC (upd rhk (next Ak) o) (upd rrk (next Ak) ho) A1 L
     /\ later rhk (upd rhk (next Ak) o) Ak A1
     /\ vrel (upd rhk (next Ak) o) A1 (Some (next Ak)) o).
  { apply new_resource; auto. intros h' Q. rewrite OWN.
    destruct (HO _ Q) as (h & s & -> & T & -> & X).
    destruct (rel_status _ _ _ _ _ R _ _ _ T) as (s' & P1 & (P2 & P3 & P4) & P5).
    exists s'. do 3 (split; [auto | ]). split; [ | split; [auto | split]].
    - intros CM. rewrite CM in X. apply P4; tauto.
    - intros h2 s2 h2' T2 OO EQ.
      destruct (FC _ _ _ T2) as (hc & sc & hc' & Tc & E & Y). rewrite E in EQ.
      destruct T as (T1 & T1' & T1''). rewrite T1 in *.
      destruct (consumes m) eqn:CM.
      + destruct X as [X1 X2].
        assert (Z: status_resource s = status_resource sc).
        { eapply (rel_unique _ _ _ _ _ R) with (h1 := h) (h2 := hc); eauto. split; eauto. }
        destruct (is_owner s2).
        * destruct Y as (_ & Y & _). apply Y. rewrite Z. left; auto.
        * congruence.
      + destruct OO as [OO | OO]; try discriminate. rewrite OO in Y.
        destruct Y as (Y1 & _ & Y3).
        assert (Z: status_resource sc = status_resource s).
        { eapply (rel_unique _ _ _ _ _ R) with (h1 := hc) (h2 := h); eauto. split; eauto. }
        congruence.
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
  + destruct (HO _ Q) as (hc & sc & Q1 & Tc & Q2 & X). exists hc, sc, h'.
    destruct (MK' (next Ak)) as [-> _]. rewrite upd_same, OWN.
    split; [auto | split; [auto | ]].
    destruct (consumes m) eqn:CM; auto. destruct X. split; [auto | split; auto].
    eapply ND; eauto. apply Tc.
  + destruct (FC _ _ _ T1) as (hc & sc & hc' & Tc & E & Y). exists hc, sc, hc'.
    rewrite upd_other by auto. split; [auto | split; [auto | ]].
    destruct (is_owner s); auto. destruct Y as (Y1 & Y2 & Y3). split; [auto | split; auto].
    intro I. apply Y2. destruct oa as [h0 | ]; auto.
    destruct ((handles (own A))!h0); auto. destruct (consumes m); auto. right; auto.
- intros r P. apply upd_other. intro; subst; positives.
- intros h s h' T. destruct (OLD _ _ _ T) as [(-> & -> & Q) | (N1 & N2 & T1)]; auto.
  right. destruct (MK' (next Ak)) as [-> _]. split; [auto | split; [auto | ]].
  destruct (HO _ Q) as (hc & sc & Q1 & Tc & Q2 & X). exists hc, sc.
  rewrite upd_same. auto.
Qed.

Lemma enter_all: forall ml la l, all_passed rh A A2 ml la l ->
  forall rhk rrk Ak,
  rel CC rhk rrk Ak L -> NoDup (given A ml la) -> from_caller (given A ml la) rhk rrk Ak ->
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
  induction 1; intros rhk rrk Ak RK ND FC; cbv zeta.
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
    assert (EN: enter_params (m :: ml) Ak = let (l, A2) := enter_params ml Ak in (None :: l, A2))
      by (destruct IG; subst m; auto).
    rewrite EN. simpl.
    destruct (IHall_passed rhk rrk Ak RK ND FC)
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
    set (mk := if consumes m then Owner else Borrower).
    assert (MK: mk = Owner /\ consumes m = true \/ mk = Borrower /\ m = PBorrow)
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
               end) rhk rrk Ak) by exact FC.
    destruct (enter_one _ _ _ _ _ _ _ _ MK H RK FC1 ND1)
      as (rh1 & rr1 & R1 & LT1 & V1 & FC2 & RR1 & OLD1).
    destruct (IHall_passed rh1 rr1 _ R1 ND2 FC2)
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
  NoDup (given A ml la) -> all_passed rh A A2 ml la l ->
  let lp := fst (enter_params ml ledger_init) in
  let A' := snd (enter_params ml ledger_init) in
  exists rhk rrk,
    rel (callee_context C rh rr A2 (pin_for r lp l L)) rhk rrk A' L
    /\ Forall2 (vrel rhk A') lp l.
Proof.
  intros * R R2 LT HS ND AP lp A'.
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
      pose proof (rel_unique _ _ _ _ _ R _ _ _ _ _ _ T O T0 Q). congruence. }
    split; simpl; intros [Q | Q]; auto.
    - destruct Q as (h2 & s2 & T0).
      destruct (rel_status _ _ _ _ _ R _ _ _ T) as (s' & X1 & (X2 & _) & _).
      destruct (rel_status _ _ _ _ _ R2 _ _ _ T0) as (s'' & Y1 & (Y2 & _) & _).
      eapply NE; eauto. congruence.
    - destruct Q as (h2 & s2 & h2' & T0 & Q). eapply NE; eauto. }
  destruct (callee_kept _ _ _ _ _ None R2) as [K1 K2].
  assert (R0: rel CC (fun _ => None) (fun x => x) ledger_init L).
  { constructor; auto using bounded_init; try (apply R);
    try (intros; exfalso; eapply tracks_init; eauto; fail).
    simpl. discriminate. }
  destruct (enter_all C CC rh rr A A2 L R FREE _ _ _ AP _ _ _ R0 ND)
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
  | RBorrowOf n => match nth n ml PIgnore with PBorrow => true | _ => false end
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
  destruct P as [ | (hc & sc & h0 & X1 & X2 & T & LV)]; try discriminate. inv X2.
  destruct (rel_status _ _ _ _ _ R _ _ _ T) as (s' & X & (Y & _) & _).
  rewrite X in H1. inv H1. exists hc, sc, h0. split; auto. split; auto.
  destruct T as (T1 & T2 & T3). split; [congruence | split; auto].
  apply usable_status_inv in T2. apply usable_status_intro; tauto.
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
    exists s'. do 5 (split; [auto | ]). split.
    - intros h2 s2 h2' T2 _ Q2. apply F2. right. eauto 6.
    - intros _. split; intro; [apply F1 | apply F2]; auto. }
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
