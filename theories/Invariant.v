(** * Loop invariants

  An abstract state (a variable map and a ledger) is a loop invariant if every
  state reaching the loop head is an instance of it. [guess] proposes one and is
  not verified; [instance] checks a proposal, and [instance_sound] is all that the
  soundness of the checker needs. *)

From compcert Require Import Coqlib Maps AST.
From compcert Require Import Ctypes Cop Clight.
From Verown Require Import Ownership ClightMonitor Simulation.

(** ** Checking that one state is an instance of another *)

Definition apply_map (m: PTree.t positive) (x: positive) : positive :=
  match m!x with Some y => y | None => 1%positive end.

Definition usableb (L: ledger) (h: handle) : bool :=
  match (handles (own L))!h with Some s => usable_status L s | None => false end.

Definition knownb (L: ledger) (h: handle) : bool :=
  match (handles (own L))!h with Some _ => true | None => false end.

Definition status_eqb (s1 s2: status) : bool :=
  match s1, s2 with
  | Owner r1, Owner r2 | Borrower r1, Borrower r2 | Moved r1, Moved r2 => peq r1 r2
  | _, _ => false
  end.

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
     | Some s' => status_eqb s' (rename (apply_map mr) s) && usable_status LS s'
     | None => false
     end)
    (PTree.elements (handles (own LI))).

Definition check_injective (mh: PTree.t handle) (mr: PTree.t resource) (LI: ledger) : bool :=
  let l := filter (fun x => usable_status LI (snd x)) (PTree.elements (handles (own LI))) in
  forallb (fun x => forallb (fun y =>
     (negb (peq (apply_map mh (fst x)) (apply_map mh (fst y))) || peq (fst x) (fst y))
     && (negb (peq (apply_map mr (status_resource (snd x)))
                   (apply_map mr (status_resource (snd y))))
         || peq (status_resource (snd x)) (status_resource (snd y)))) l) l.

Definition check_bounded (L: ledger) : bool :=
  forallb (fun x => plt (fst x) (next L) && plt (status_resource (snd x)) (next L))
    (PTree.elements (handles (own L)))
  && forallb (fun x => plt (fst x) (next L)) (PTree.elements (live (own L))).

Definition instance (mh: PTree.t handle) (mr: PTree.t resource)
                    (ES: penv) (LS: ledger) (EI: penv) (LI: ledger) : bool :=
  check_vars mh LI (ptemps EI) (ptemps ES) && check_vars mh LI (pvars EI) (pvars ES)
  && check_status mh mr LI LS && check_injective mh mr LI && check_bounded LI.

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

Lemma status_eqb_true: forall s1 s2, status_eqb s1 s2 = true -> s1 = s2.
Proof. destruct s1, s2; simpl; intros; try discriminate; bools; congruence. Qed.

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

Lemma check_vars_sound: forall mh rh rr LI LS L tI tS t,
  rel rh rr LS L ->
  check_vars mh LI tI tS = true ->
  (forall h, usable LI h -> usable LS (apply_map mh h)) ->
  (forall i, vrel rh LS tS!i t!i) ->
  forall i, vrel (fun h => rh (apply_map mh h)) LI tI!i t!i.
Proof.
  unfold check_vars; intros * R C US V i. bools. rewrite forallb_forall in H, H0.
  specialize (V i). destruct (tI!i) as [h | ] eqn:X; simpl.
- apply PTree.elements_correct in X. apply H in X. bools. split.
  + unfold known, knownb in *. destruct ((handles (own LI))!h); congruence.
  + intros U. rewrite (usableb_true _ _ U) in H2. simpl in H2.
    apply opt_is_true in H2. rewrite H2 in V. destruct V as [_ V]. auto.
- destruct (tS!i) as [h | ] eqn:Y; auto.
  apply PTree.elements_correct in Y. apply H0 in Y. simpl in Y. rewrite X in Y. discriminate.
Qed.

(** If [S] is an instance of [I], whatever [S] stands for, [I] stands for too. *)

Theorem instance_sound: forall mh mr ES LS EI LI rh rr E L,
  instance mh mr ES LS EI LI = true ->
  rel rh rr LS L -> erel rh LS ES E ->
  exists rh' rr', rel rh' rr' LI L /\ erel rh' LI EI E.
Proof.
  unfold instance; intros * C R X. bools.
  match goal with H: check_status _ _ _ _ = true |- _ => rename H into CS end.
  match goal with H: check_injective _ _ _ = true |- _ => rename H into CI end.
  match goal with H: check_bounded _ = true |- _ => rename H into CB end.
  unfold check_status in CS. rewrite forallb_forall in CS.
  assert (ST: forall h s, (handles (own LI))!h = Some s -> usable_status LI s = true ->
     (handles (own LS))!(apply_map mh h) = Some (rename (apply_map mr) s)
     /\ usable_status LS (rename (apply_map mr) s) = true).
  { intros h s A B. apply PTree.elements_correct in A. apply CS in A.
    rewrite B in A. simpl in A.
    destruct ((handles (own LS))!(apply_map mh h)) as [s' | ]; try discriminate.
    bools. match goal with Q: status_eqb _ _ = true |- _ => apply status_eqb_true in Q end.
    subst s'. auto. }
  assert (US: forall h, usable LI h -> usable LS (apply_map mh h)).
  { intros h (s & A & B). destruct (ST _ _ A B). eexists; eauto. }
  assert (RES: forall s, status_resource (rename (apply_map mr) s)
                         = apply_map mr (status_resource s)) by (destruct s; auto).
  assert (INJ: forall h1 h2 s1 s2,
     (handles (own LI))!h1 = Some s1 -> usable_status LI s1 = true ->
     (handles (own LI))!h2 = Some s2 -> usable_status LI s2 = true ->
     (apply_map mh h1 = apply_map mh h2 -> h1 = h2)
     /\ (apply_map mr (status_resource s1) = apply_map mr (status_resource s2) ->
         status_resource s1 = status_resource s2)).
  { intros h1 h2 s1 s2 A1 B1 A2 B2. unfold check_injective in CI.
    rewrite forallb_forall in CI. specialize (CI (h1, s1)).
    rewrite forallb_forall in CI.
    specialize (CI (proj2 (filter_In _ _ _)
                     (conj (PTree.elements_correct _ _ A1) B1)) (h2, s2)
                   (proj2 (filter_In _ _ _)
                     (conj (PTree.elements_correct _ _ A2) B2))).
    cbn [fst snd] in CI. bools.
    match goal with
    | P1: negb (proj_sumbool (peq (apply_map mh _) _)) || _ = true,
      P2: negb (proj_sumbool (peq (apply_map mr _) _)) || _ = true |- _ =>
        split; intro Q; [rewrite Q, peq_same in P1; simpl in P1
                        | rewrite Q, peq_same in P2; simpl in P2]
    end; bools; auto. }
  exists (fun h => rh (apply_map mh h)), (fun r => rr (apply_map mr r)). split.
- destruct R. constructor; auto using check_bounded_sound.
  + intros h s A B. destruct (ST _ _ A B) as [P Q].
    destruct (rel_status _ _ P Q) as [V W]. rewrite RES in W. split; auto.
    rewrite V. destruct s; auto.
  + intros h1 h2 U1 U2 Q. pose proof (US _ U1). pose proof (US _ U2).
    destruct U1 as (s1 & A1 & B1), U2 as (s2 & A2 & B2).
    eapply INJ; eauto.
  + intros h1 h2 s1 s2 A1 B1 A2 B2 Q.
    destruct (ST _ _ A1 B1) as [P1 Q1]. destruct (ST _ _ A2 B2) as [P2 Q2].
    destruct (INJ _ _ _ _ A1 B1 A2 B2) as [_ J]. apply J.
    rewrite <- !RES in *. eapply rel_inj_resource; eauto.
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

(** Give the variables [ps] a handle that must not be used. *)

Definition forget (ps: list place) (E: penv) (L: ledger) : penv * ledger :=
  let h := next L in
  let E' := fold_left (fun E p => match p with
                                  | PTemp id => set_temp id (Some h) E
                                  | PVar id => set_var id (Some h) E
                                  end) ps E in
  (E', trim E' (mk_ledger (set_handle h (Moved 1%positive) (own L)) nil (Pos.succ h))).

(** Match the variables of [S] with those of the proposed invariant [I]: the
  renamings, and the variables for which that fails. *)

Record matching : Type := mk_matching {
  to_h : PTree.t handle; from_h : PTree.t handle;
  to_r : PTree.t resource; from_r : PTree.t resource;
  bad : list place
}.

Definition fits (m: PTree.t positive) (x y: positive) : bool :=
  match m!x with None => true | Some z => peq z y end.

Definition match_place (LI: ledger) (ES: penv) (LS: ledger)
                       (m: matching) (x: place * handle) : matching :=
  let '(p, h) := x in
  let fail := mk_matching (to_h m) (from_h m) (to_r m) (from_r m) (p :: bad m) in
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
                    | Owner _, Owner _ | Borrower _, Borrower _ => true | _, _ => false end
                 && fits (to_h m) h h' && fits (from_h m) h' h
                 && fits (to_r m) r r' && fits (from_r m) r' r
              then mk_matching (PTree.set h h' (to_h m)) (PTree.set h' h (from_h m))
                               (PTree.set r r' (to_r m)) (PTree.set r' r (from_r m)) (bad m)
              else fail
          end
      end
  end.

Definition match_states (ES: penv) (LS: ledger) (EI: penv) (LI: ledger) : matching :=
  let new := filter (fun x => match lookup EI (fst x) with None => true | _ => false end)
                    (places ES) in
  fold_left (match_place LI ES LS) (places EI)
    (mk_matching (PTree.empty _) (PTree.empty _) (PTree.empty _) (PTree.empty _)
                 (map fst new)).
