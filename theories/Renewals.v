(** * The updates of a whole program

  [Updates] checks one function, if the functions that it calls do what is said of them. Here all functions
  of the program are checked together, trusted ones and their helpers, starting from everything
  that they might do and dropping what fails. The result, [renewed_in], is a list of trusted
  functions that release what they replace. *)

From compcert Require Import Coqlib Maps Errors AST Integers Values Memory Memdata Globalenvs Events.
From compcert Require Import Smallstep Ctypes Cop Clight.
From Verown Require Import Loose.
From Verown Require Import Ownership ClightMonitor Checker Numbers Provenance Escape Frames Runs Primitives
  Bodies Trust.
From Verown Require Import Promises Updates.

(** ** One function *)

Definition calm (updates: ident -> list update) (tab: table) : table := fun id =>
  if in_dec update_eq Quiet (updates id) then tab id else None.

Definition nothing (l: list know) : bool := match l with nil => true | _ => false end.

(** The classes of its variables are right, and what it calls changes no variable that it has no pointer to.
  Then the function changes none itself. [st] may be anything. *)

Definition shape_ok (p: program) (tab: table) (updates: ident -> list update) (x: entry) (f: function)
    (st: classes * classes) : bool :=
  let vars := Bodies.known (prog_comp_env p) f st in
  body_ok (fst x) (type_of_params (fn_params f)) vars (get_temp st)
    (callees_in (calm updates tab) p vars) (fn_body f)
  && params_checked (fst x) (snd x) (get_temp st) O (fn_params f)
  && forallb (fun x => match vars (fst x) with Some _ => true | None => false end) (fn_vars f)
  && forallb (fun x => existsb (fun y => Pos.eqb (fst x) (fst y)) (fn_vars f)) (PTree.elements (fst st)).

Definition outcome_ok (p: program) (facts: ident -> list promise) (updates: ident -> list update)
    (x: entry) (f: function) (st: classes * classes) (u: update) : bool :=
  match follow (fst x) (Bodies.known (prog_comp_env p) f st) (get_temp st) (prog_comp_env p) facts updates u
          (fn_return f) (declared f) (fn_body f) (first_states u (fn_params f)) with
  | Some r => forallb (fun s => settled u s Unk) (e_nrm r) && nothing (e_brk r) && nothing (e_cnt r)
  | None => false end.

Lemma signatures_calm: forall updates tab l r, signatures (calm updates tab) l = Some r ->
  signatures tab l = Some r /\ forall id, In id l -> In Quiet (updates id).
Proof.
  induction l as [ | i l]; simpl; intros r S; [split; [auto | contradiction] | ].
  unfold calm in S at 1. destruct (in_dec _ _ _); [ | discriminate].
  destruct (tab i) as [sg | ]; [ | discriminate].
  destruct (signatures (calm updates tab) l) as [r' | ]; [ | discriminate].
  destruct (IHl _ eq_refl) as [A B]. rewrite A. split; auto. intros id [<- | I]; auto.
Qed.

Lemma named_function: forall (p: program) e le m i ty vf fd l t c,
  ty = Tfunction l t c -> e!i = None ->
  eval_expr (globalenv p) e le m (Evar i ty) vf -> Genv.find_funct (globalenv p) vf = Some fd ->
  In (i, Gfun fd) (prog_defs p).
Proof.
  intros * -> EI EV FF. inv EV. match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end; [congruence | ].
  match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end; try discriminate.
  simpl in FF. rewrite dec_eq_true in FF. apply (in_prog_defmap (program_of_program p)).
  apply Genv.find_def_symbol. eexists; split; [eassumption | ]. apply Genv.find_funct_ptr_iff; auto.
Qed.

Theorem function_upholds: forall p tab facts updates N x f st u,
  (forall g b1 q, In q (facts g) -> Genv.find_symbol (globalenv p) g = Some b1 ->
     exists fd, Genv.find_funct_ptr (globalenv p) b1 = Some fd /\ kept_for (globalenv p) N fd q) ->
  (forall id fd x, In (id, Gfun fd) (prog_defs p) -> tab id = Some x -> honest_for (globalenv p) N fd x) ->
  (forall id fd x q, In (id, Gfun fd) (prog_defs p) -> tab id = Some x -> In q (updates id) ->
     upholds (globalenv p) N fd x q) ->
  shape_ok p tab updates x f st = true -> outcome_ok p facts updates x f st u = true ->
  upholds (globalenv p) (S N) (Internal f) x u.
Proof.
  intros * FACTS HON UPS SH OUT T0 P Nu k vargs m v m' j LJ KC R WC PA. set (ge := globalenv p) in *.
  apply called_nothing in WC. clear T0. set (T := Frames.nothing) in WC.
  assert (MAIN: forall b o, Mem.valid_block m b -> (u = Quiet \/ ready u P vargs m b o) -> over u P vargs m b o m' v).
  2: { destruct (update_eq u Quiet) as [-> | NQ]; [ | destruct u; [congruence | intros b o VB RD; eapply MAIN; eauto ..]].
       intros b c ofs w PB NA L. eapply (MAIN b Ptrofs.zero); eauto. eapply co_private; eauto. }
  intros b o VB RD. destruct x as [sg helper]. simpl in WC, PA.
  unfold shape_ok in SH. set (vars := Bodies.known (prog_comp_env p) f st) in *. set (temps := get_temp st) in *.
  rewrite !andb_true_iff in SH. destruct SH as [[[O1 O2] O5] O6]. cbn [fst snd] in O1, O2.
  unfold outcome_ok in OUT. fold vars temps in OUT. cbn [fst] in OUT.
  destruct (follow _ _ _ _ _ _ _ _ _ _ _) as [r | ] eqn:EX; [ | discriminate].
  rewrite !andb_true_iff in OUT. destruct OUT as [[K1 K2] K3].
  inv R. match goal with X: loose_step _ _ _ _ |- _ => inv_loose X end.
  match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end.
  match goal with X: alloc_variables _ _ _ _ _ _ |- _ => rename X into AL end.
  destruct (alloc_facts _ _ _ _ _ _ _ _ _ _ _ WC AL) as (FR & AP & VA & PE & PT & VS); auto.
  assert (V: forall x, e!x = None <-> vars x = None).
  { intros x. rewrite (alloc_names _ _ _ _ _ _ AL). unfold empty_env. rewrite PTree.gempty.
    rewrite forallb_forall in O5, O6. split.
    - intros [_ NI]. destruct (vars x) as [c | ] eqn:VX; auto. exfalso. apply NI.
      unfold vars, Bodies.known, get_vars in VX. simpl in VX. apply PTree.elements_correct in VX. apply O6 in VX.
      apply existsb_exists in VX. destruct VX as ([y ty] & IN & EQ). simpl in EQ.
      apply Pos.eqb_eq in EQ. subst y. apply (in_map fst) in IN. exact IN.
    - intros VX. split; auto. intros IN. unfold var_names in IN. apply in_map_iff in IN.
      destruct IN as ([y ty] & EQ & IN). simpl in EQ. subst y. apply O5 in IN. simpl in IN.
      change (vars x) with (get_vars st x) in VX. rewrite VX in IN. discriminate. }
  assert (LOCAL: forall x, declared f x = true <-> e!x <> None).
  { intros x. rewrite (Bodies.alloc_names _ _ _ _ _ _ AL). unfold declared, empty_env. rewrite PTree.gempty.
    rewrite existsb_exists. unfold var_names. rewrite in_map_iff. split.
    - intros ([y ty] & IN & E) [_ C]. apply Pos.eqb_eq in E. apply C. exists (y, ty); auto.
    - intros C. destruct (in_dec peq x (map fst (fn_vars f))) as [IN | NI].
      + apply in_map_iff in IN. destruct IN as (y & E & IN). exists y; split; auto. apply Pos.eqb_eq; auto.
      + exfalso. apply C. split; auto. rewrite <- in_map_iff. exact NI. }
  assert (MINE: forall i, known (plainly u) i = true ->
    exists b1 o1, nth_error vargs i = Some (Vptr b1 o1) /\ P b1).
  { intros i KN. destruct RD as [-> | RD]; [discriminate | ].
    destruct u as [ | j0 d0 | j0 n0 d0 | j0 d0 | j0]; unfold known in KN; simpl in KN, RD;
      try contradiction; try discriminate; rewrite ?orb_false_r in KN.
    - apply Nat.eqb_eq in KN. subst i. destruct RD as [(b1 & o1 & A & B & _) _]. eauto.
    - destruct RD as ((b1 & o1 & A & B & _) & _ & (b2 & o2 & C & D) & _).
      apply orb_true_iff in KN. destruct KN as [KN | KN]; apply Nat.eqb_eq in KN; subst i; eauto.
    - apply Nat.eqb_eq in KN. subst i. destruct RD as [(b1 & o1 & A & B & _) _]. eauto. }
  assert (DIST: forall i j b1 o1 b2 o2, distinct u i j = true ->
    nth_error vargs i = Some (Vptr b1 o1) -> nth_error vargs j = Some (Vptr b2 o2) -> b1 <> b2).
  { intros i i' b1 o1 b2 o2 D A B. unfold distinct in D.
    destruct RD as [-> | RD]; [simpl in D; rewrite andb_false_r in D; discriminate | ]. apply andb_true_iff in D. destruct D as [NE D].
    assert (NE': i <> i') by (intros ->; rewrite Nat.eqb_refl in NE; discriminate). clear NE.
    assert (AL1: forall q, known (plainly u) q = true -> alone vargs q).
    { intros q KN. destruct u as [ | j0 d0 | j0 n0 d0 | j0 d0 | j0]; unfold known in KN; simpl in KN, RD;
        try contradiction; try discriminate; rewrite ?orb_false_r in KN.
      - apply Nat.eqb_eq in KN. subst q. apply RD.
      - apply orb_true_iff in KN. destruct KN as [KN | KN]; apply Nat.eqb_eq in KN; subst q; apply RD.
      - apply Nat.eqb_eq in KN. subst q. apply RD. }
    apply orb_true_iff in D. destruct D as [D | D]; apply AL1 in D.
    - apply not_eq_sym. exact (D _ _ _ _ _ (not_eq_sym NE') B A).
    - exact (D _ _ _ _ _ NE' A B). }
  eapply (follow_ok p facts updates u T P Nu sg vargs m vars temps (callees_in (calm updates tab) p vars) f e k N b o)
    with (n := N) (k := k) (l := first_states u (fn_params f));
    [exact V | exact WC | exact FR | exact AP | apply known_right; reflexivity | | intros ? [] | | | exact FACTS | exact LOCAL | exact VB
     | exact MINE | exact DIST | apply Nat.le_refl | exact O1 | exact EX | constructor | apply call_cont_id; auto
     | | | | | | | | | eassumption].
- intros x b0 ty NS X. simpl in NS. unfold not_a_struct in NS. rewrite forallb_forall in NS.
  destruct (alloc_types _ _ _ _ _ _ AL _ _ _ X) as [Y | Y]; [unfold empty_env in Y; rewrite PTree.gempty in Y; discriminate | ].
  apply NS in Y. simpl in Y. rewrite Pos.eqb_refl in Y. simpl in Y. apply negb_true_iff in Y. exact Y.
- intros a l le1 m2 vf fd' tys tres cc C EV FF CF TF.
  destruct (callees_found _ _ _ _ V _ _ _ _ _ _ _ _ _ C EV FF CF TF) as (id & sg' & A & B & D).
  unfold calm in B. destruct (in_dec _ _ _) as [Q | ]; [ | discriminate].
  exists sg'; split; auto. split; [eapply HON; eauto | eapply UPS; eauto].
- intros g t1 t2 t3 l le1 m2 vf fd' q x a C EV FF DC IQ IX. subst a.
  assert (EG: e!g = None). { destruct (e!g) eqn:E; auto. exfalso. assert (declared f g = true) by (apply LOCAL; congruence). congruence. }
  unfold callees_in in C. rewrite (proj1 (V g) EG) in C. apply signatures_calm in C. destruct C as [C _].
  simpl in C. destruct (tab g) as [y | ] eqn:TG; inv C. destruct IX as [<- | []].
  eapply UPS; eauto. eapply named_function; eauto.
- (* the end of the body *)
  intros i le1 m2 v1 m3 LI MO TO FM (s & IS & HS) R1. rewrite forallb_forall in K1. specialize (K1 _ IS).
  inv R1. match goal with X: loose_step _ _ _ _ |- _ => inv_loose X end; try contradiction.
  match goal with X: runs _ _ _ _ _ |- _ => apply runs_returned in X; inv X end.
  eapply (at_return p u T P Nu sg vargs m f e) with (rv := Unk); eauto. exact I.
- destruct (e_brk r); [ | discriminate]. intros ? ? ? ? ? _ _ _ _ (s & [] & _).
- destruct (e_cnt r); [ | discriminate]. intros ? ? ? ? ? _ _ _ _ (s & [] & _).
- lia.
- constructor; auto.
  + intros b' b0 I. destruct (co_memory _ _ _ _ _ _ _ _ WC _ _ (PT _ _ I)) as (X & Y & _).
    split; auto. split; auto. intros L. eapply FR; eauto.
  + intros x b0 ty c EX0 VX. destruct (VS _ _ _ EX0) as (Y1 & Y2 & Y3). split; auto. split; auto.
    intros b1 I. exfalso. eapply Y3; eauto.
  + intros. eapply alloc_keeps; eauto.
  + intros b' b0 x [N0 | (y & ty & EY & _)] I.
    * eapply (co_numbers _ _ _ _ _ _ _ _ WC); [exact N0 | ]. eapply alloc_variables_at; eauto.
    * exfalso. destruct (VS _ _ _ EY) as (_ & _ & Y3). eapply Y3. apply ptr_in_at; eauto.
- eapply params_fit; eauto.
  { intros i x t b0 o0 X Y. eapply (co_types _ _ _ _ _ _ _ _ WC); [exact Y | reflexivity | ].
    apply (param_type _ _ _ _ X). }
  { intros i x t b0 o0 LG X Y. eapply (co_number _ _ _ _ _ _ _ _ WC); eauto. reflexivity.
    apply (param_type _ _ _ _ X). }
  intros id b0 o0 X. apply undef_temps in X. discriminate.
- intros b0 c ofs w PB _ L. eapply alloc_load; eauto. eapply co_private; eauto.
- (* the state at the start *)
  pose proof (older_alloc _ _ _ _ _ _ AL) as OL.
  destruct RD as [-> | RD].
  { eexists. split; [left; reflexivity | ]. split; [ | intros c []]. constructor; simpl; try discriminate.
    - intros. exact I.
    - contradiction.
    - apply OL.
    - intros x b1 ty X. apply (VS _ _ _ X).
    - intros c []. }
  assert (DI: forall a, nth_error vargs (param (plainly u)) = Some a -> how (plainly u) = Direct -> a = Vptr b o).
  { destruct u; simpl in *; try contradiction; try discriminate. congruence. }
  assert (TK: true_in vargs m b o e (first_know (plainly u) (fn_params f)) le m1).
  { constructor; simpl; try discriminate.
    - intros x w LE. unfold get; simpl. destruct ((start (plainly u) O (fn_params f) (PTree.empty aval))!x) eqn:ST; [ | exact I].
      eapply (start_ok (plainly u) vargs b o e DI) with (le0 := create_undef_temps (fn_temps f)) (i := O); eauto.
      intros y w0 a1 _ Y. rewrite PTree.gempty in Y. discriminate.
    - assert (BX: forall j0 d0, in_box P vargs m j0 d0 b o -> exists a, at_cell vargs e (CArg j0 d0) a /\ Mem.loadv Mptr m1 a = Some (Vptr b o)).
      { intros j0 d0 (b1 & o1 & A & B & L). exists (ahead d0 (Vptr b1 o1)). split; [simpl; rewrite A; reflexivity | ]. simpl in L |- *. unfold Mem.loadv in *.
        destruct (zle _ _); [ | discriminate]. eapply alloc_load; eauto. eapply co_private; eauto. }
      intros c IC. destruct u; simpl in *; try contradiction; destruct IC as [<- | []]; apply BX; apply RD.
    - apply OL.
    - intros x b1 ty X. apply (VS _ _ _ X).
    - intros c []. }
  exists (first_know (plainly u) (fn_params f)). split; [destruct u; [contradiction RD | left; auto ..] | ].
  split; [exact TK | ]. intros c IC. destruct u as [ | j0 d0 | j0 n0 d0 | j0 d0 | j0]; simpl in IC; try contradiction;
  destruct IC as [<- | []]; unfold mine, known; simpl; rewrite Nat.eqb_refl; auto.
Qed.

(** ** All functions *)

Definition in_list (t: PTree.t (list update)) (id: ident) : list update :=
  match t!id with Some l => l | None => nil end.

(** The functions without a body that release their argument, or give it back. The second name of [realloc], in [Resized], releases it and returns new memory. *)

Fixpoint dropped (n: nat) (ml: list pmode) : list nat :=
  match ml with nil => nil | PDrop :: ml => n :: dropped (S n) ml | _ :: ml => dropped (S n) ml end.

Definition mover (sg: fsig) : option nat :=
  match sig_result sg, sig_out sg with
  | RMoveOf j, _ => if Known.either sg then Some j else None
  | ROwned, None => match dropped O (sig_params sg) with j :: nil => Some j | _ => None end
  | _, _ => None end.

Section PROGRAM.

Variable p: program.
Variable tab: table.
Variable facts: ident -> list promise.

Definition update_ok (shapes: PTree.t (classes * classes)) (updates: ident -> list update) (id: ident) (u: update)
    : bool :=
  match (prog_defmap p)!id, tab id with
  | Some (Gfun (Internal f)), Some x =>
      match shapes!id with
      | Some st => (if update_eq u Quiet then shape_ok p tab updates x f st
                    else proj_sumbool (in_dec update_eq Quiet (updates id)))
                   && outcome_ok p facts updates x f st u
      | None => false end
  | Some (Gfun fd), Some x =>
      match u with
      | Quiet => true
      | Move j => is_library fd && match mover (fst x) with Some i => Nat.eqb i j | None => false end
      | _ => false end
  | _, _ => false end.

Definition updates_ok (shapes: PTree.t (classes * classes)) (t: PTree.t (list update)) : bool :=
  forallb (fun x => forallb (update_ok shapes (in_list t) (fst x)) (snd x)) (PTree.elements t).

Fixpoint prune_updates (n: nat) (shapes: PTree.t (classes * classes)) (t: PTree.t (list update))
    : PTree.t (list update) :=
  if updates_ok shapes t then t
  else match n with
       | O => PTree.empty _
       | S n => prune_updates n shapes (PTree.map (fun id l => filter (update_ok shapes (in_list t) id) l) t)
       end.

(** What a function might do, from the types of its parameters. *)

Definition possible (ce: composite_env) (away: list (nat * Z)) (fd: fundef) (sg: fsig) : list update :=
  match fd with
  | External _ _ _ _ => Quiet :: match mover sg with Some j => Move j :: nil | None => nil end
  | Internal f =>
      let tys := map snd (fn_params f) in
      let at_ (test: type -> bool) := filter (fun j => match nth_error tys j with Some ty => test ty | None => false end)
                                       (seq 0 (length tys)) in
      let boxes := at_ (fun ty => match ty with Tpointer (Tstruct _ _) _ | Tpointer (Tpointer _ _) _ => true | _ => false end) in
      let slots := at_ (fun ty => match ty with Tpointer (Tpointer _ _) _ => true | _ => false end) in
      let pointers := at_ (fun ty => match ty with Tpointer _ _ => true | _ => false end) in
      let slot := slot_of_arg ce tys in
      Quiet :: map (fun j => Keep j (slot j)) boxes
      ++ map (fun x => Keep (fst x) (snd x))
           (filter (fun x => negb (existsb (Nat.eqb (fst x)) boxes && Z.eqb (snd x) (slot (fst x)))) away)
      ++ flat_map (fun j => map (fun n => Detach j n (slot j)) (filter (fun n => negb (Nat.eqb n j)) slots)) boxes
      ++ map (fun j => Renew j (slot j)) boxes
      ++ flat_map (fun j => map (Renew j) (more_slots ce tys j)) boxes
      ++ flat_map (fun j => map (Keep j) (filter (fun d => negb (existsb (fun x => Nat.eqb (fst x) j && Z.eqb (snd x) d) away)) (more_slots ce tys j))) boxes
      ++ match fn_return f with Tpointer _ _ => map Move pointers | _ => nil end
  end.

Definition update_table : PTree.t (list update) :=
  let shapes := fold_left (fun t x => match snd x, tab (fst x) with
      | Gfun (Internal f), Some e =>
          PTree.set (fst x) (infer_function (fst e) (snd e) (prog_comp_env p) f (callees_in tab p)) t
      | _, _ => t end) (prog_defs p) (PTree.empty _) in
  let far := distances p in
  let t := fold_left (fun t x => match snd x, tab (fst x) with
      | Gfun fd, Some e => PTree.set (fst x) (possible (prog_comp_env p) (distances_to (fst x) far) fd (fst e)) t
      | _, _ => t end) (prog_defs p) (PTree.empty _) in
  prune_updates (S (length (flat_map snd (PTree.elements t)))) shapes t.

(** *** Soundness *)

Let ge := globalenv p.

Hypothesis FACTS: forall N g b1 q, In q (facts g) -> Genv.find_symbol ge g = Some b1 ->
  exists fd, Genv.find_funct_ptr ge b1 = Some fd /\ kept_for ge N fd q.
Hypothesis HONEST: forall N id fd x, In (id, Gfun fd) (prog_defs p) -> tab id = Some x -> honest_for ge N fd x.
Hypothesis NAMES: list_norepet (map fst (prog_defs p)).

(** What is assumed of [realloc]: if it does not return null, it returns the pointer that it was given, or has
  released it. *)

Definition moves (fd: fundef) (sg: fsig) (j: nat) : Prop :=
  forall T P Nu k vargs m v m' b o, is_call_cont k ->
    run_to ge k (Callstate fd vargs k m) (Returnstate v k m') -> well_called ge T P Nu fd sg vargs m ->
    nth_error vargs j = Some (Vptr b o) -> v = Vnullptr \/ v = Vptr b o \/ freed m' b o.

Hypothesis MOVERS: forall id fd x j, In (id, Gfun fd) (prog_defs p) -> tab id = Some x ->
  is_library fd = true -> mover (fst x) = Some j -> moves fd (fst x) j.

Lemma prune_updates_ok: forall shapes n t, updates_ok shapes (prune_updates n shapes t) = true.
Proof using. induction n; intros; simpl; destruct (updates_ok shapes t) eqn:OK; auto. Qed.

Theorem all_uphold: forall shapes t, updates_ok shapes t = true ->
  forall N id fd x u, In (id, Gfun fd) (prog_defs p) -> tab id = Some x -> In u (in_list t id) ->
  upholds ge N fd x u.
Proof.
  intros shapes t OK.
  assert (EACH: forall id q, In q (in_list t id) -> update_ok shapes (in_list t) id q = true).
  { unfold in_list at 1; intros id q I. destruct (t!id) as [l | ] eqn:T; [ | contradiction].
    apply PTree.elements_correct in T. unfold updates_ok in OK. rewrite forallb_forall in OK.
    specialize (OK _ T). simpl in OK. rewrite forallb_forall in OK. auto. }
  induction N as [ | N IH]; intros id fd x u IN TB IU.
- intros T P Nu k vargs m v m' j LJ KC R. replace j with O in R by lia. inv R.
- pose proof (EACH _ _ IU) as UO. unfold update_ok in UO.
  assert (D: (prog_defmap p)!id = Some (Gfun fd)) by (apply prog_defmap_norepet; auto).
  rewrite D, TB in UO. destruct fd as [f | ef targs tres cc].
  + destruct (shapes!id) as [st | ] eqn:SH; [ | discriminate]. apply andb_true_iff in UO. destruct UO as [U1 U2].
    eapply function_upholds with (facts := facts) (updates := in_list t) (st := st); eauto.
    destruct (update_eq u Quiet) as [-> | ]; auto. apply proj_sumbool_true in U1. pose proof (EACH _ _ U1) as UO.
    unfold update_ok in UO. rewrite D, TB, SH in UO. apply andb_true_iff in UO. destruct UO as [UO _].
    destruct (update_eq Quiet Quiet); [exact UO | congruence].
  + intros T P Nu k vargs m v m' j LJ KC R WC PA. apply runs_run_to in R. destruct u; try discriminate.
    * apply external_run in R. destruct R as (tr & X). eapply external_framed; eauto.
    * apply andb_true_iff in UO. destruct UO as [LB UO].
      destruct (mover (fst x)) as [i | ] eqn:MV; [ | discriminate]. apply Nat.eqb_eq in UO. subst i.
      intros b o VB RD. eapply MOVERS; eauto.
Qed.

End PROGRAM.

(** ** The trusted functions *)

(** Where the pointers in the variable are. Otherwise it holds only numbers. *)

Definition places (ce: composite_env) (fd: fundef) (n: nat) : list Z :=
  match type_of_fundef fd with
  | Tfunction targs _ _ =>
      match nth_error targs n with
      | Some (Tpointer ty _) =>
          match pointer_slot ce ty with
          | Some d => if is_struct ty || Z.eqb (sizeof ce ty) 8 then d :: nil else nil
          | None => match pointer_slots ce ty with Some l => if is_struct ty then l else nil | None => nil end end
      | _ => nil end
  | _ => nil end.

Definition trusted_updates (sp cl: spec) (p: program) : PTree.t (list update) :=
  let t := promises p in
  update_table p (trust_table sp cl p) (facts_in t).

Definition renewed_in (sp cl: spec) (p: program) : list ident :=
  let renewing := filter (fun x => renews (snd x)) (PTree.elements sp) in
  match renewing with
  | nil => nil
  | _ =>
    let t := trusted_updates sp cl p in
    if unique_names p then
      map fst (filter (fun x => match (prog_defmap p)!(fst x), sig_out (snd x) with
                                | Some (Gfun fd), Some n =>
                                    match places (prog_comp_env p) fd n with
                                    | nil => false
                                    | ds => forallb (fun d => proj_sumbool (in_dec update_eq (Renew n d) (in_list t (fst x)))) ds end
                                | _, _ => false end) renewing)
    else nil
  end.

(** What this assumes something about. *)

Definition movers_in (sp cl: spec) (p: program) : list (ident * nat) :=
  let tab := trust_table sp cl p in
  flat_map (fun x => match snd x, tab (fst x) with
                     | Gfun fd, Some e => match mover (fst e) with
                                          | Some j => if is_library fd then (fst x, j) :: nil else nil
                                          | None => nil end
                     | _, _ => nil end) (prog_defs p).

Lemma trust_all_honest: forall sp cl p,
  (forall id fd sg, In (id, sg) (assumptions sp cl p) -> In (id, Gfun fd) (prog_defs p) ->
     honest_function (globalenv p) fd sg) ->
  forall N id fd x, In (id, Gfun fd) (prog_defs p) -> trust_table sp cl p id = Some x ->
  honest_for (globalenv p) N fd x.
Proof.
  intros sp cl p A. pose proof (trust_library _ _ _ A) as LIB.
  destruct (ok_except (fun id => is_in id (fst (trust sp cl p))) (trust_table sp cl p) p) eqn:OK.
- intros. eapply all_honest; eauto.
- intros N id fd [sg h] IN TB T P Nu k vargs m v m' j LJ KC R WC _. simpl in *.
  eapply (LIB id fd (sg, h)); eauto; [ | eapply runs_run_to; eauto].
  apply orb_true_iff. left. unfold trust, trust_table in *. cbv zeta in *. unfold trust in OK, TB. cbv zeta in OK, TB.
  destruct (ok_except (fun id0 => is_in id0 (fst (search sp cl p))) (with_helpers sp (snd (search sp cl p))) p) eqn:Q;
    [congruence | ].
  simpl in *. unfold with_helpers in TB. destruct (sp!id) eqn:SP; [ | rewrite PTree.gempty in TB; discriminate].
  eapply keys_in; eauto.
Qed.

(** A function of [renewed_in] is given a variable that holds pointers at [places], and no other pointer to a
  resource. The proofs follow the variable: it is one of [P]. No other argument points to the variable. In the end each pointer is still there, or its
  resource has been released. *)

Theorem renewals_sound: forall sp cl p,
  (forall id fd sg, In (id, sg) (assumptions sp cl p) -> In (id, Gfun fd) (prog_defs p) ->
     honest_function (globalenv p) fd sg) ->
  (forall id fd sg h j, In (id, j) (movers_in sp cl p) -> In (id, Gfun fd) (prog_defs p) ->
     trust_table sp cl p id = Some (sg, h) -> moves p fd sg j) ->
  forall id sg fd, In id (renewed_in sp cl p) -> sp!id = Some sg -> (prog_defmap p)!id = Some (Gfun fd) ->
  forall T P Nu k vargs m v m' n b1 o1, is_call_cont k ->
    run_to (globalenv p) k (Callstate fd vargs k m) (Returnstate v k m') ->
    well_called (globalenv p) T P Nu fd sg vargs m ->
    sig_out sg = Some n -> nth_error vargs n = Some (Vptr b1 o1) -> P b1 ->
    (forall i b2 o2, i <> n -> nth_error vargs i = Some (Vptr b2 o2) -> b2 <> b1) ->
    let ds := places (prog_comp_env p) fd n in
    (forall d b o, In d ds -> Mem.loadv Mptr m (ahead d (Vptr b1 o1)) = Some (Vptr b o) ->
       freed m' b o \/ Mem.loadv Mptr m' (ahead d (Vptr b1 o1)) = Some (Vptr b o))
    /\ (forall b x, T b -> ptr_at m b1 b x -> exists d, In d ds /\ Ptrofs.unsigned o1 + d <= x < Ptrofs.unsigned o1 + d + 8).
Proof.
  intros * HON MOV id sg fd I SP D * KC R WC SO NA PB AO ds.
  unfold renewed_in in I. destruct (filter _ (PTree.elements sp)) as [ | x0 l0] eqn:RN; [contradiction | ].
  destruct (unique_names p) eqn:UN; [ | contradiction].
  apply in_map_iff in I. destruct I as ([id1 sg1] & E & I). simpl in E. subst id1.
  apply filter_In in I. destruct I as [I1 I2]. simpl in I2. rewrite D in I2.
  rewrite <- RN in I1. apply filter_In in I1. destruct I1 as [I1 _]. apply PTree.elements_complete in I1.
  assert (sg1 = sg) by congruence. subst sg1. clear RN x0 l0.
  rewrite SO in I2. fold ds in I2. assert (NN: ds <> nil) by (intros E; rewrite E in I2; discriminate).
  assert (IL: forall d, In d ds -> In (Renew n d) (in_list (trusted_updates sp cl p) id)).
  { destruct ds as [ | d0 dl]; [discriminate | ].
    assert (I3: forallb (fun d => proj_sumbool (in_dec update_eq (Renew n d) (in_list (trusted_updates sp cl p) id))) (d0 :: dl) = true) by exact I2.
    clear I2. rename I3 into I2. rewrite forallb_forall in I2. intros d ID. specialize (I2 _ ID). apply proj_sumbool_true in I2. exact I2. }
  clear I2.
  assert (IN: In (id, Gfun fd) (prog_defs p)) by (apply (in_prog_defmap (program_of_program p)); exact D).
  assert (TB: trust_table sp cl p id = Some (sg, false)).
  { unfold trust_table, with_helpers. rewrite SP. auto. }
  destruct (co_target _ _ _ _ _ _ _ _ WC _ SO) as [NP | (b2 & o0 & targs & tres & cc & ty & a & NA2 & _ & TF & NT & _ & _ & BD & _)];
    [exfalso; eapply NP; eauto | ].
  assert (b2 = b1 /\ o0 = o1) as [-> ->] by (split; congruence). split.
- intros d b o ID L. pose proof (IL _ ID) as IU. apply run_to_runs in R. destruct R as (i & R).
  assert (VB: Mem.valid_block m b).
  { apply loadv_load, load_ptr in L. apply (co_memory _ _ _ _ _ _ _ _ WC _ _ L). }
  assert (UP: upholds (globalenv p) i fd (sg, false) (Renew n d)).
  { unfold trusted_updates, update_table in IU. cbv zeta in IU.
    eapply all_uphold; [ | | | | apply prune_updates_ok | exact IN | exact TB | exact IU].
    - intros N g b0 q IQ FS. eapply all_kept; [apply prune_ok | exact IQ | exact FS].
    - intros. eapply trust_all_honest; eauto.
    - unfold unique_names in UN. apply distinct_norepet in UN. apply UN.
    - intros id0 fd0 [sg0 h0] j IN0 TB0 LB MV. simpl in *. eapply MOV; eauto. unfold movers_in.
      apply in_flat_map. exists (id0, Gfun fd0). split; auto. simpl. rewrite TB0. simpl. rewrite MV, LB. left; auto. }
  destruct (UP T P Nu k vargs m v m' i (le_n _) KC R WC ltac:(discriminate) b o VB) as [X | (w & W1 & W2)]; auto.
  + split; [exists b1, o1; auto | ]. intros i0 b2 o2 b3 o3 NE A B.
    assert (b3 = b1) by congruence. subst b3. eapply AO; eauto.
  + right. congruence.
- intros b x TB1 I.
  assert (X: 0 <= x - Ptrofs.unsigned o1 < sizeof (globalenv p) ty).
  { destruct (BD x) as [X | X]; [ | exact X | ].
    - destruct I as (ofs' & q & n0 & PE & _). eapply Mem.perm_max, Mem.perm_implies; eauto. constructor.
    - exfalso. eapply (co_numbers _ _ _ _ _ _ _ _ WC); [exact (X PB) | exact I | exact TB1]. }
  set (z := x - Ptrofs.unsigned o1) in *. assert (XZ: x = Ptrofs.unsigned o1 + z) by (unfold z; lia).
  change (genv_cenv (globalenv p)) with (prog_comp_env p) in X.
  assert (NN': is_struct ty = true -> ~ number (prog_comp_env p) ty z).
  { intros ST NX. destruct (co_fields _ _ _ _ _ _ _ _ WC _ _ _ _ _ _ _ NA2 PB TF NT ST) as (_ & NB).
    eapply (co_numbers _ _ _ _ _ _ _ _ WC); [ | exact I | exact TB1]. specialize (NB z NX). rewrite XZ. exact NB. }
  unfold ds, places in *. rewrite TF, NT in *. destruct (pointer_slot _ ty) as [d | ] eqn:PS.
  + pose proof (pointer_slot_size _ _ _ PS) as SZ. destruct (_ || _) eqn:ST; [ | congruence]. exists d. split; [left; auto | ].
    destruct (is_struct ty) eqn:ST'; [ | simpl in ST; apply Z.eqb_eq in ST; lia].
    destruct (Z_le_dec d z) as [LX | ]; [destruct (Z_lt_dec z (d + 8)); [lia | ] | ];
      (exfalso; apply NN'; auto; eapply pointer_within_rest; [exact PS | lia | lia]).
  + destruct (pointer_slots _ ty) as [l | ] eqn:PL; [ | congruence]. destruct (is_struct ty) eqn:ST'; [ | congruence].
    destruct (existsb (fun d => (d <=? z) && (z <? d + 8)) l) eqn:EX.
    * apply existsb_exists in EX. destruct EX as (d & ID & RG). rewrite andb_true_iff, Z.leb_le, Z.ltb_lt in RG. exists d. split; auto. lia.
    * exfalso. apply NN'; auto. eapply pointers_within_rest; [exact PL | exact X | ]. intros d ID.
      destruct (Z_lt_dec z d); [auto | right]. destruct (Z_lt_dec z (d + 8)); [exfalso | lia].
      assert (existsb (fun d => (d <=? z) && (z <? d + 8)) l = true); [ | congruence].
      apply existsb_exists. exists d. split; auto. rewrite andb_true_iff, Z.leb_le, Z.ltb_lt. lia.
Qed.
