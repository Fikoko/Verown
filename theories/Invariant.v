(** * Loop invariants

  An abstract state (a variable map and a ledger) is a loop invariant if every
  state reaching the loop head is an instance of it. [guess] proposes one and is
  not verified; [instance] checks a proposal, and [instance_sound] is all that the
  soundness of the checker needs. *)

From compcert Require Import Coqlib Maps AST.
From compcert Require Import Ctypes Cop Clight.
From Verown Require Import Loose.
From Verown Require Import Ownership ClightMonitor Simulation.

(** ** Checking that one state is an instance of another *)

Definition apply_map (m: PTree.t positive) (x: positive) : positive :=
  match m!x with Some y => y | None => x end.

Definition usableb (L: ledger) (h: handle) : bool :=
  match (handles (own L))!h with Some s => usable_status L s | None => false end.

Definition knownb (L: ledger) (h: handle) : bool :=
  match (handles (own L))!h with Some _ => true | None => false end.

(** An invariant may treat an owner as a mere borrower. *)

Definition covers (mr: PTree.t resource) (s s': status) : bool :=
  peq (status_resource s') (apply_map mr (status_resource s))
  && (negb (is_owner s) || is_owner s').

Definition opt_is (o: option positive) (x: positive) : bool :=
  match o with Some y => peq y x | None => false end.

(** Each variable that the invariant [I] leaves untracked is untracked in [S], and
  each one that has a usable handle in [I] has the corresponding one in [S]. *)

Definition check_vars (mh: PTree.t handle) (LI: ledger) (tI tS: PTree.t handle) : bool :=
  forallb (fun x => let '(id, h) := x in
     knownb LI h && (negb (usableb LI h) || opt_is (tS!id) (apply_map mh h)))
    (PTree.elements tI)
  && forallb (fun x => match tI!(fst x) with Some _ => true | None => false end)
       (PTree.elements tS).

Definition check_status (mh: PTree.t handle) (mr: PTree.t resource) (LI LS: ledger) : bool :=
  forallb (fun x => let '(h, s) := x in
     negb (usable_status LI s) ||
     match (handles (own LS))!(apply_map mh h) with
     | Some s' => covers mr s s' && usable_status LS s'
     | None => false
     end)
    (PTree.elements (handles (own LI))).

(** Distinct resources of the invariant may be the same one in [S], unless one of
  them is owned. *)

Definition check_unique (mr: PTree.t resource) (LI: ledger) : bool :=
  let l := filter (fun x => usable_status LI (snd x)) (PTree.elements (handles (own LI))) in
  forallb (fun x => forallb (fun y =>
     negb (is_owner (snd x))
     || negb (peq (apply_map mr (status_resource (snd x)))
                  (apply_map mr (status_resource (snd y))))
     || peq (status_resource (snd x)) (status_resource (snd y))) l) l.

Definition check_bounded (L: ledger) : bool :=
  forallb (fun x => plt (fst x) (next L) && plt (status_resource (snd x)) (next L))
    (PTree.elements (handles (own L)))
  && forallb (fun x => plt (fst x) (next L)) (PTree.elements (live (own L))).

(** The pinned resource of the function must keep its name. *)

Definition check_pin (mr: PTree.t resource) (LI: ledger) (pin: option resource) : bool :=
  match pin with
  | None => true
  | Some p => peq (apply_map mr p) p && plt p (next LI)
  end.

Definition instance (pin: option resource) (mh: PTree.t handle) (mr: PTree.t resource)
                    (ES: penv) (LS: ledger) (EI: penv) (LI: ledger) : bool :=
  check_vars mh LI (ptemps EI) (ptemps ES) && check_vars mh LI (pvars EI) (pvars ES)
  && check_status mh mr LI LS && check_unique mr LI && check_bounded LI
  && check_pin mr LI pin.

(** ** Soundness *)

Ltac bools :=
  repeat match goal with
  | H: _ && _ = true |- _ => apply andb_true_iff in H; destruct H
  | H: proj_sumbool _ = true |- _ => apply proj_sumbool_true in H
  end.

Lemma usableb_true: forall L h, usable L h -> usableb L h = true.
Proof. intros L h (s & A & B). unfold usableb. rewrite A. auto. Qed.

Lemma opt_is_true: forall o x, opt_is o x = true -> o = Some x.
Proof. destruct o; simpl; intros; try discriminate. bools. congruence. Qed.

Lemma check_bounded_sound: forall L, check_bounded L = true -> bounded L.
Proof.
  unfold check_bounded; intros L C. bools. rewrite forallb_forall in H, H0.
  split; [ | split].
- intros h P. destruct ((handles (own L))!h) eqn:X; auto.
  apply PTree.elements_correct in X. apply H in X. bools. simpl in *. positives.
- intros r P. destruct ((live (own L))!r) eqn:X; auto.
  apply PTree.elements_correct in X. apply H0 in X. bools. simpl in *. positives.
- intros h s X. apply PTree.elements_correct in X. apply H in X. bools. auto.
Qed.

Lemma check_vars_sound: forall mh rh LI LS tI tS t,
  check_vars mh LI tI tS = true ->
  (forall h, usable LI h -> usable LS (apply_map mh h)) ->
  (forall i, vrel rh LS tS!i t!i) ->
  forall i, vrel (fun h => rh (apply_map mh h)) LI tI!i t!i.
Proof.
  unfold check_vars; intros * C US V i. bools. rewrite forallb_forall in H, H0.
  specialize (V i). destruct (tI!i) as [h | ] eqn:X; simpl.
- apply PTree.elements_correct in X. apply H in X. bools. split.
  + unfold known, knownb in *. destruct ((handles (own LI))!h); congruence.
  + intros U. rewrite (usableb_true _ _ U) in H2. simpl in H2.
    apply opt_is_true in H2. rewrite H2 in V. destruct V as [_ V]. auto.
- destruct (tS!i) as [h | ] eqn:Y; auto.
  apply PTree.elements_correct in Y. apply H0 in Y. simpl in Y. rewrite X in Y. discriminate.
Qed.

(** If [S] is an instance of [I], whatever [S] stands for, [I] stands for too. *)

Theorem instance_sound: forall C mh mr ES LS EI LI rh rr E L,
  instance (option_map fst (pin C)) mh mr ES LS EI LI = true ->
  rel C rh rr LS L -> erel rh LS ES E ->
  exists rh' rr', rel C rh' rr' LI L /\ erel rh' LI EI E.
Proof.
  unfold instance; intros * CK R X. bools.
  match goal with H: check_status _ _ _ _ = true |- _ => rename H into CS end.
  match goal with H: check_unique _ _ = true |- _ => rename H into CI end.
  match goal with H: check_bounded _ = true |- _ => rename H into CB end.
  match goal with H: check_pin _ _ _ = true |- _ => rename H into CP end.
  unfold check_status in CS. rewrite forallb_forall in CS.
  assert (ST: forall h s, (handles (own LI))!h = Some s -> usable_status LI s = true ->
     exists s', (handles (own LS))!(apply_map mh h) = Some s'
     /\ usable_status LS s' = true
     /\ status_resource s' = apply_map mr (status_resource s)
     /\ (is_owner s = true -> is_owner s' = true)).
  { intros h s A B. apply PTree.elements_correct in A. apply CS in A.
    rewrite B in A. simpl in A.
    destruct ((handles (own LS))!(apply_map mh h)) as [s' | ]; try discriminate.
    unfold covers in A. bools. exists s'. repeat split; auto.
    intros O. rewrite O in *. auto. }
  set (rh' := fun h => rh (apply_map mh h)). set (rr' := fun r => rr (apply_map mr r)).
  assert (T: forall h s h', tracks rh' LI h s h' ->
     exists s1, tracks rh LS (apply_map mh h) s1 h'
     /\ status_resource s1 = apply_map mr (status_resource s)
     /\ (is_owner s = true -> is_owner s1 = true)).
  { intros h s h' (A & B & D). destruct (ST _ _ A B) as (s1 & P1 & P2 & P3 & P4).
    exists s1; split; auto. split; auto. }
  assert (US: forall h, usable LI h -> usable LS (apply_map mh h)).
  { intros h (s & A & B). destruct (ST _ _ A B) as (s1 & P1 & P2 & _). exists s1; auto. }
  exists rh', rr'. split.
- destruct R. constructor; auto using check_bounded_sound.
  + intros h s h' A. destruct (T _ _ _ A) as (s1 & P1 & P2 & P3).
    destruct (rel_status _ _ _ P1) as (s' & Q1 & (Q2 & Q3 & Q4) & Q5).
    rewrite P2 in *. exists s'. unfold backs. auto 8.
  + intros h1 s1 h1' h2 s2 h2' A1 O A2 Q.
    destruct (T _ _ _ A1) as (t1 & P1 & P2 & P3). destruct (T _ _ _ A2) as (t2 & Q1 & Q2 & _).
    unfold rr' in Q. rewrite <- P2, <- Q2 in Q.
    specialize (rel_unique _ _ _ _ _ _ P1 (P3 O) Q1 Q). rewrite P2, Q2 in rel_unique.
    destruct A1 as (A1 & B1 & _), A2 as (A2 & B2 & _). unfold check_unique in CI.
    rewrite forallb_forall in CI. specialize (CI (h1, s1)).
    rewrite forallb_forall in CI.
    specialize (CI (proj2 (filter_In _ _ _)
                     (conj (PTree.elements_correct _ _ A1) B1)) (h2, s2)
                   (proj2 (filter_In _ _ _)
                     (conj (PTree.elements_correct _ _ A2) B2))).
    cbn [fst snd] in CI. rewrite O, rel_unique, peq_same in CI. simpl in CI. bools. auto.
  + intros h s h' A O. destruct (T _ _ _ A) as (s1 & P1 & P2 & P3).
    unfold rr'. rewrite <- P2. eauto.
  + intros r o P. rewrite P in CP. simpl in CP. bools. split; auto.
    intros h s h' A Q. destruct (T _ _ _ A) as (s1 & P1 & P2 & P3).
    unfold rr'. rewrite H0. destruct (rel_pin _ _ P) as [_ PN]. eapply PN; eauto. congruence.
- intros [i | i]; simpl.
  + eapply check_vars_sound with (tS := ptemps ES); eauto. intro j; apply (X (PTemp j)).
  + eapply check_vars_sound with (tS := pvars ES); eauto. intro j; apply (X (PVar j)).
Qed.

(** ** Guessing

  Nothing below is verified, or needs to be: a bad guess is rejected by
  [instance], and makes the checker reject the program. *)

Definition places (E: penv) : list (place * handle) :=
  map (fun x => (PTemp (fst x), snd x)) (PTree.elements (ptemps E))
  ++ map (fun x => (PVar (fst x), snd x)) (PTree.elements (pvars E)).

(** Forget the handles that no variable refers to. *)

Definition trim (E: penv) (L: ledger) : ledger :=
  mk_ledger
    (mk_ostate
      (fold_left (fun t x => match (handles (own L))!(snd x) with
                             | Some s => PTree.set (snd x) s t
                             | None => t
                             end) (places E) (PTree.empty _))
      (live (own L)))
    nil (next L).

Definition place_eq (p q: place) : {p = q} + {p <> q}.
Proof. decide equality; apply peq. Defined.

(** Weaken what is known about the variables [ps]. One that is another name for an owner that stays, as [e] in
  [for (e = list; e != NULL; e = e->next)], becomes a borrower of it. Another name for a borrower becomes one of its own.
  If that is not enough, or it is something else, it gets a handle that must not be used. *)

Definition weaker (ps: list place) (E: penv) (L: ledger) (p: place) : status :=
  match lookup E p with
  | Some h =>
      match (handles (own L))!h with
      | Some (Owner r) =>
          if is_live (own L) r
             && existsb (fun x => peq h (snd x) && negb (in_dec place_eq (fst x) ps)) (places E)
          then Borrower r else Moved 1%positive
      | Some (Borrower r) =>
          if is_live (own L) r
             && existsb (fun x => peq h (snd x) && negb (place_eq (fst x) p)) (places E)
          then Borrower r else Moved 1%positive
      | _ => Moved 1%positive
      end
  | None => Moved 1%positive
  end.

Definition forget (ps: list place) (E: penv) (L: ledger) : penv * ledger :=
  let '(E', L') := fold_left (fun x p =>
      let '(E', L') := x in
      (match p with
       | PTemp id => set_temp id (Some (next L')) E'
       | PVar id => set_var id (Some (next L')) E'
       end,
       mk_ledger (set_handle (next L') (weaker ps E L p) (own L')) nil (Pos.succ (next L'))))
    ps (E, L) in
  (E', trim E' L').

(** Match the variables of [S] with those of the proposed invariant [I]: the
  renamings, and the variables for which that fails. *)

Record matching : Type := mk_matching {
  to_h : PTree.t handle;
  to_r : PTree.t resource; from_r : PTree.t resource;
  bad : list place
}.

Definition fits (m: PTree.t positive) (x y: positive) : bool :=
  match m!x with None => true | Some z => peq z y end.

Definition match_place (LI: ledger) (ES: penv) (LS: ledger)
                       (m: matching) (x: place * handle) : matching :=
  let '(p, h) := x in
  let fail := mk_matching (to_h m) (to_r m) (from_r m) (p :: bad m) in
  match (handles (own LI))!h with
  | None => fail
  | Some s =>
      if negb (usable_status LI s) then m else
      match lookup ES p with
      | None => fail
      | Some h' =>
          match (handles (own LS))!h' with
          | None => fail
          | Some s' =>
              let r := status_resource s in let r' := status_resource s' in
              if usable_status LS s'
                 && match s, s' with
                    | Borrower _, _ | Owner _, Owner _ => true | _, _ => false end
                 && fits (to_h m) h h'
                 && fits (to_r m) r r' && fits (from_r m) r' r
              then mk_matching (PTree.set h h' (to_h m))
                               (PTree.set r r' (to_r m)) (PTree.set r' r (from_r m)) (bad m)
              else fail
          end
      end
  end.

Definition match_states (ES: penv) (LS: ledger) (EI: penv) (LI: ledger) : matching :=
  let new := filter (fun x => match lookup EI (fst x) with None => true | _ => false end)
                    (places ES) in
  fold_left (match_place LI ES LS) (places EI)
    (mk_matching (PTree.empty _) (PTree.empty _) (PTree.empty _)
                 (map fst new)).
