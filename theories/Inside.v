(** * Inside trusted functions

  [Bodies] proves what a trusted function does to its caller: it keeps no copies and
  releases only what its signature says. It ignores the order of statements, so it says
  nothing about reading a resource after releasing it. This file adds that. A second pass
  over the body, that follows the order of statements, proves that the memory of a tracked
  resource is only accessed, or handed to a library function,
  - if the caller gave the resource to the function to be used, and
  - while the function has not released it.

  It uses the classes that [Bodies] found. All it has to remember is how much may have been
  released: nothing, only what the variables of [PDrop] arguments held, or anything. *)

From Stdlib Require Import Program.Equality Classical.
From compcert Require Import Coqlib Maps AST Integers Values Memory Memdata Globalenvs Events.
From compcert Require Import Smallstep Ctypes Cop Clight.
From Verown Require Import Ownership ClightMonitor Simulation Invariant Contract Checker
  Provenance Frames Escape Primitives Runs Bodies.

Inductive mode : Type := Whole | InnerGone | Gone.

Definition mle (a b: mode) : bool :=
  match a, b with
  | Whole, _ | _, Gone | InnerGone, InnerGone => true
  | _, _ => false
  end.

Definition mmax (a b: mode) : mode := if mle a b then b else a.

Definition omax (a b: option mode) : option mode :=
  match a, b with Some a, Some b => Some (mmax a b) | None, x | x, None => x end.

Definition ole (a: option mode) (b: mode) : bool :=
  match a with Some a => mle a b | None => true end.

(** The modes in which a statement can end: normally, with [break], with [continue]. *)

Record outcome : Type := ends { nrm : option mode; brk : option mode; cnt : option mode }.

Definition both (a b: outcome) : outcome :=
  ends (omax (nrm a) (nrm b)) (omax (brk a) (brk b)) (omax (cnt a) (cnt b)).

Lemma mle_refl: forall a, mle a a = true. Proof. destruct a; auto. Qed.
Lemma mle_trans: forall a b c, mle a b = true -> mle b c = true -> mle a c = true.
Proof. destruct a, b, c; auto. Qed.
Lemma mmax_l: forall a b, mle a (mmax a b) = true. Proof. destruct a, b; auto. Qed.
Lemma mmax_r: forall a b, mle b (mmax a b) = true. Proof. destruct a, b; auto. Qed.

(** ** The check *)

Section FLOW.

Variable sg: fsig.
Variable vars: ident -> option cls.
Variable temps: ident -> cls.
Variable callees: expr -> option (list entry).

Definition usable (j: nat) : bool :=
  match nth_error (sig_params sg) j with Some (PBorrow | PMove | PDrop) => true | _ => false end.

Definition source_usable : bool :=
  match source (sig_result sg) with Some j => usable j | None => true end.

(** No argument but [j] is a [PDrop]. *)

Definition sole (j: nat) : bool :=
  forallb (fun i => match nth_error (sig_params sg) i with Some PDrop => Nat.eqb i j | _ => true end)
    (seq 0 (length (sig_params sg))).

(** Memory that a pointer of class [c] points to may be accessed. *)

Definition access_ok (M: mode) (c: cls) : bool :=
  match c with
  | Clean | Local _ => true
  | At j | Within j =>
      is_out sg j || match M with
                     | Whole => usable j | InnerGone => usable j && sole j | Gone => false end
  | Inner | Drop | Lent => match M with Whole => true | _ => false end
  | Source => match M with Whole => source_usable | _ => false end
  | Any | Top => false
  end.

Definition reads_ok (M: mode) (lv: bool) (a: expr) : bool :=
  forallb (fun l => access_ok M (class sg vars temps true l)) (loaded lv a).

(** What the callee may use must be usable here. *)

Definition gives (a: expr) : cls := through sg vars (class sg vars temps false a).

Definition hands_ok (M: mode) (al: list expr) (sg': fsig) : bool :=
  forallb (fun x => match fst x with PIgnore => true | _ => access_ok M (gives (snd x)) end)
    (combine (sig_params sg') al).

Definition freed (M: mode) (al: list expr) (sg': fsig) : mode :=
  fold_right (fun x M => match fst x with
                         | PDrop => match gives (snd x) with
                                    | Clean => M | Inner => mmax InnerGone M | _ => Gone end
                         | _ => M end) M (combine (sig_params sg') al).

Definition ends_loop (I: mode) (r1 r2: outcome) : option outcome :=
  if ole (nrm r2) I then Some (ends (omax (brk r1) (brk r2)) None None) else None.

(** The mode at the start of the second part of a loop. *)

Definition middle (r: outcome) : mode :=
  match omax (nrm r) (cnt r) with Some m => m | None => Whole end.

Fixpoint flow (s: statement) (M: mode) : option outcome :=
  let on (b: bool) (r: outcome) := if b then Some r else None in
  match s with
  | Sskip => Some (ends (Some M) None None)
  | Sbreak => Some (ends None (Some M) None)
  | Scontinue => Some (ends None None (Some M))
  | Sreturn None => Some (ends None None None)
  | Sreturn (Some a) => on (reads_ok M false a) (ends None None None)
  | Sset _ a => on (reads_ok M false a) (ends (Some M) None None)
  | Sassign a1 a2 =>
      on (reads_ok M true a1 && reads_ok M false a2 && access_ok M (class sg vars temps true a1)
          && (negb (copied (typeof a1)) || access_ok M (class sg vars temps false a2)))
         (ends (Some M) None None)
  | Scall _ a al =>
      match callees a with
      | Some l => on (forallb (reads_ok M false) (a :: al)
                      && forallb (fun x => hands_ok M al (fst x)) l)
                     (ends (Some (fold_right (fun x M' => mmax (freed M al (fst x)) M') M l)) None None)
      | None => None
      end
  | Ssequence s1 s2 =>
      match flow s1 M with
      | Some r1 =>
          match nrm r1 with
          | None => Some r1
          | Some M1 => match flow s2 M1 with
                       | Some r2 => Some (both (ends None (brk r1) (cnt r1)) r2)
                       | None => None end
          end
      | None => None
      end
  | Sifthenelse a s1 s2 =>
      if reads_ok M false a
      then match flow s1 M, flow s2 M with Some r1, Some r2 => Some (both r1 r2) | _, _ => None end
      else None
  | Sloop s1 s2 =>
      let try (I: mode) :=
        if mle M I
        then match flow s1 I with
             | Some r1 => match flow s2 (middle r1) with
                          | Some r2 => ends_loop I r1 r2 | None => None end
             | None => None end
        else None in
      match try Whole with
      | Some r => Some r
      | None => match try InnerGone with Some r => Some r | None => try Gone end
      end
  | _ => None
  end.

End FLOW.

(** ** What is proved *)

Section TOUCHES.

Variables (tab: table) (p: program).

(** [s] accesses the block [b], or calls a function without body with a pointer to it. This
  leaves out pointers that the signature calls untracked. *)

Inductive touches : state -> block -> Prop :=
  | touches_access: forall s b, accesses (globalenv p) s b -> touches s b
  | touches_library: forall ef targs tres cc vargs k m j b o,
      nth_error vargs j = Some (Vptr b o) ->
      (forall id x, In (id, Gfun (External ef targs tres cc)) (prog_defs p) -> tab id = Some x ->
         exists md, nth_error (sig_params (fst x)) j = Some md /\ md <> PIgnore) ->
      touches (Callstate (External ef targs tres cc) vargs k m) b.

Definition mem_of (s: state) : mem :=
  match s with State _ _ _ _ _ m => m | Callstate _ _ _ m => m | Returnstate _ _ m => m end.

(** [b] has every permission in [m'] that it had in [m]: it has not been released. *)

Definition kept (m m': mem) (b: block) : Prop :=
  forall x k q, Mem.perm m b x k q -> Mem.perm m' b x k q.

(** In every run of at most [n] steps, complete or not. *)

Definition careful_for (n: nat) (fd: fundef) (x: entry) : Prop :=
  forall T P k vargs m j s b, (j <= n)%nat -> is_call_cont k ->
    runs (globalenv p) k j (Callstate fd vargs k m) s ->
    well_called (globalenv p) T P fd (fst x) vargs m -> (snd x = true -> plain_args P (fst x) vargs) ->
    touches s b -> T b -> lent P (fst x) vargs m b /\ kept m (mem_of s) b.

End TOUCHES.

Lemma runs_split_any: forall ge K0 n s1 s, runs ge K0 n s1 s ->
  forall o f e le k, let K := Kcall o f e le k in
  over K0 k -> over K (cont_in s1) ->
  runs ge K n s1 s \/
  exists n1 n2 v1 m1, runs ge K n1 s1 (Returnstate v1 K m1)
    /\ runs ge K0 n2 (Returnstate v1 K m1) s /\ (n1 + n2 = n)%nat.
Proof.
  intros * R. induction R; intros * OK OS.
- left. constructor.
- destruct (classic (returned K s1)) as [(v1 & m1 & ->) | NR].
  + right. exists O, (S n), v1, m1. split; [constructor | ]. split; auto. econstructor; eauto.
  + destruct (IHR o f e le k) as [A | (n1 & n2 & v1 & m1 & A & B & C)]; auto.
    { eapply step_over; eauto. }
    { left. econstructor; eauto. }
    right. exists (S n1), n2, v1, m1. split; [econstructor; eauto | ]. split; auto. lia.
Qed.

(** Storing changes no permission. *)

Lemma assign_perm: forall ce ty m loc ofs bf v m' b x k q,
  assign_loc ce ty m loc ofs bf v m' -> Mem.perm m b x k q -> Mem.perm m' b x k q.
Proof.
  intros * A PE. inv A.
- unfold Mem.storev in *. destruct (zle _ _); [ | discriminate]. eapply Mem.perm_store_1; eauto.
- eapply Mem.perm_storebytes_1; eauto.
- match goal with Z: store_bitfield _ _ _ _ _ _ _ _ _ _ |- _ => inv Z end.
  unfold Mem.storev in *. destruct (zle _ _); [ | discriminate]. eapply Mem.perm_store_1; eauto.
Qed.

(** ** Running a body *)

Section RUN.

Variables (tab: table) (p: program).
Let ge := globalenv p.

Variables (T P: block -> Prop) (sg: fsig) (vargs: list val) (m0: mem).
Variable vars: ident -> option cls.
Variable temps: ident -> cls.
Variable callees: expr -> option (list entry).
Variables (fd: fundef) (f: function) (e: env) (K: cont) (N: nat).

Hypothesis VARS: forall x, e!x = None <-> vars x = None.
Hypothesis WC: well_called ge T P fd sg vargs m0.
Hypothesis FRESH: forall b, own_var e b -> ~ Mem.valid_block m0 b.
Hypothesis APART: forall x y b tx ty, e!x = Some (b, tx) -> e!y = Some (b, ty) -> x = y.
Hypothesis BODY: type_of_fundef fd = type_of_function f.
Hypothesis KC: is_call_cont K.

Hypothesis CALLEES: forall a l le m vf fd' tys tres cc,
  callees a = Some l -> eval_expr ge e le m a vf -> Genv.find_funct ge vf = Some fd' ->
  classify_fun (typeof a) = fun_case_f tys tres cc -> type_of_fundef fd' = Tfunction tys tres cc ->
  exists x, In x l /\ honest_for ge N fd' x /\ careful_for tab p N fd' x.

Local Notation ok := (body_ok sg (type_of_params (fn_params f)) vars temps callees).
Local Notation flw := (flow sg vars temps callees).
Local Notation mem_ok := (memory_ok ge T P sg vargs m0 vars e).
Local Notation tmp_ok := (temps_ok T P sg vargs m0 temps e).
Local Notation fit := (fits T P sg vargs m0 e).

Definition mode_ok (M: mode) (m: mem) : Prop := forall b, T b ->
  match M with Whole => True | InnerGone => ~ inner P sg vargs m0 b | Gone => False end ->
  kept m0 m b.

Definition fine (m: mem) (b: block) : Prop := lent P sg vargs m0 b /\ kept m0 m b.

Lemma mode_weaken: forall M M' m, mle M M' = true -> mode_ok M m -> mode_ok M' m.
Proof. intros M M' m L H b TB X. apply H; auto. destruct M, M'; simpl in *; auto; try discriminate; tauto. Qed.

Lemma usable_true: forall j, usable sg j = true ->
  exists md, nth_error (sig_params sg) j = Some md /\ md <> PIgnore.
Proof using.
  unfold usable; intros j U. destruct (nth_error _ j) as [[] | ]; try discriminate;
  eexists; split; try reflexivity; discriminate.
Qed.

Lemma sole_true: forall j i, sole sg j = true -> nth_error (sig_params sg) i = Some PDrop -> i = j.
Proof using.
  unfold sole; intros j i S E. rewrite forallb_forall in S. specialize (S i).
  rewrite E in S. apply Nat.eqb_eq, S, in_seq.
  assert (i < length (sig_params sg))%nat by (apply nth_error_Some; congruence). lia.
Qed.

(** An access that the check allows is fine. *)

Lemma flat_access: forall M c m b, access_ok sg M c = true -> flat c = c -> mode_ok M m ->
  allows T P sg vargs m0 c b -> T b -> fine m b.
Proof.
  intros M c m b A FC MD AL TB.
  assert (X: M = Whole /\ lent P sg vargs m0 b).
  { destruct c; simpl in *; try discriminate; try contradiction;
    destruct M; try discriminate; split; auto.
    - unfold source_usable in A. destruct (AL TB) as (j & b1 & o & S & N1 & R).
      apply comes_from_cases in S. destruct S as [S | (S & _ & MD')].
      + rewrite S in A. apply usable_true in A. destruct A as (md & A & B). exists j, md, b1, o; auto.
      + exists j, PDrop, b1, o. repeat (split; auto). discriminate.
    - apply drop_lent, inner_drop; auto.
    - apply drop_lent; auto.
    - apply AL; auto. }
  destruct X as [-> X]. split; auto; apply MD; simpl; auto.
Qed.

Lemma access_fine: forall M c m b o, access_ok sg M c = true -> mode_ok M m ->
  fit c b o -> T b -> fine m b.
Proof.
  intros M c m b o A MD F TB. destruct (co_tracked _ _ _ _ _ _ _ WC _ TB) as [VB NP].
  assert (ARG: forall j o', nth_error vargs j = Some (Vptr b o') ->
    access_ok sg M (At j) = true -> fine m b).
  { intros j o' NA A'. simpl in A'. apply orb_true_iff in A'. destruct A' as [A' | A'].
    { exfalso. apply NP. eapply target_private; eauto. unfold is_out in A'.
      destruct (sig_out sg) as [n | ] eqn:SO; [ | discriminate]. apply Nat.eqb_eq in A'. subst n.
      exists j, o'; auto. }
    assert (U: usable sg j = true).
    { destruct M; auto; try discriminate. apply andb_true_iff in A'. tauto. }
    destruct (usable_true _ U) as (md & U1 & U2). split. { exists j, md, b, o'; auto. }
    apply MD; auto. destruct M; auto; try discriminate.
    intros (i & b1 & o1 & I1 & I2 & I3 & I4). apply andb_true_iff in A'. destruct A' as [_ A'].
    assert (i = j) by (eapply sole_true; eauto). subst i. congruence. }
  destruct c; try discriminate A;
    try (eapply flat_access; [exact A | reflexivity | exact MD | simpl in F |- *; tauto | exact TB]).
- simpl in F. eapply ARG; eauto.
- destruct F as (o' & F). eapply ARG; eauto.
- exfalso. destruct F as (ty & F). eapply FRESH; eauto. exists x, ty; auto.
Qed.

(** Every access of a statement that passes. *)

Lemma statement_fine: forall s M r k le m b,
  mem_ok m -> tmp_ok m le -> mode_ok M m -> flw s M = Some r ->
  accesses ge (State f s k e le m) b -> T b -> fine m b.
Proof.
  intros * MO TO MD FL AC TB.
  pose proof (class_ok ge T P sg vargs m0 vars temps e VARS fd WC FRESH m le MO TO) as [CE CL].
  assert (RD: forall lv a a' o bf, reads_ok sg vars temps M lv a = true -> In a' (loaded lv a) ->
    eval_lvalue ge e le m a' b o bf -> fine m b).
  { intros * R I EV. unfold reads_ok in R. rewrite forallb_forall in R.
    eapply access_fine; eauto. apply (CL _ _ _ _ EV). }
  inv AC.
- match goal with X: In _ (values_of _) |- _ => rename X into IA end.
  destruct s; simpl in IA; try contradiction; simpl in FL; try discriminate.
  + destruct IA as [<- | []].
    match type of FL with (if ?c then _ else _) = _ => destruct c eqn:C; [ | discriminate] end.
    rewrite !andb_true_iff in C. eapply RD; eauto. tauto.
  + destruct IA as [<- | []]. destruct (reads_ok _ _ _ _ _ _) eqn:C; [ | discriminate]. eauto.
  + destruct (callees e0); [ | discriminate].
    match type of FL with (if ?c then _ else _) = _ => destruct c eqn:C; [ | discriminate] end.
    apply andb_true_iff in C. destruct C as [C _].
    change (forallb (reads_ok sg vars temps M false) (e0 :: l) = true) in C.
    rewrite forallb_forall in C. eapply RD; eauto.
  + destruct IA as [<- | []]. destruct (reads_ok _ _ _ _ _ _) eqn:C; [ | discriminate]. eauto.
  + destruct o0; simpl in IA; [ | contradiction]. destruct IA as [<- | []].
    destruct (reads_ok _ _ _ _ _ _) eqn:C; [ | discriminate]. eauto.
- simpl in FL. match type of FL with (if ?c then _ else _) = _ => destruct c eqn:C; [ | discriminate] end.
  rewrite !andb_true_iff in C. eapply RD; eauto. tauto.
- simpl in FL. match type of FL with (if ?c then _ else _) = _ => destruct c eqn:C; [ | discriminate] end.
  rewrite !andb_true_iff in C. eapply access_fine; [ | eauto | eapply CL; eauto | auto]. tauto.
- simpl in FL. match type of FL with (if ?c then _ else _) = _ => destruct c eqn:C; [ | discriminate] end.
  rewrite !andb_true_iff in C. destruct C as [_ C].
  match goal with X: copied _ = true |- _ => rewrite X in C end. simpl in C.
  match goal with X: sem_cast _ _ _ _ = _ |- _ => apply cast_ptr in X; subst end.
  eapply access_fine; [exact C | eauto | eapply CE; eauto | auto].
Qed.

(** *** Calls *)

Section CALL.

Variables (m: mem) (le: temp_env) (al: list expr) (tys: list type) (args: list val).
Variables (sg': fsig) (M: mode).
Hypothesis MO: mem_ok m.
Hypothesis TO: tmp_ok m le.
Hypothesis MD: mode_ok M m.
Hypothesis EA: eval_exprlist ge e le m al tys args.

Lemma gives_ok: forall j aj b1 o b,
  nth_error args j = Some (Vptr b1 o) -> nth_error al j = Some aj ->
  (b1 = b \/ (private_here P e b1 /\ ptr_in m b1 b)) -> T b ->
  allows T P sg vargs m0 (gives sg vars temps aj) b.
Proof. intros. eapply through_ok; eauto. Qed.

Lemma gives_flat: forall a, flat (gives sg vars temps a) = gives sg vars temps a.
Proof.
  intros a. unfold gives. destruct (class _ _ _ _ _); simpl; auto; unfold passed;
  try (destruct (is_source sg j), (is_lent sg j); auto).
  destruct (vars x) as [[] | ]; auto.
Qed.

Lemma arg_expr: forall j b o, nth_error args j = Some (Vptr b o) ->
  exists aj, nth_error al j = Some aj.
Proof. intros j b o N1. edestruct arg_class as (aj & A & _); eauto. Qed.

Lemma in_combine_nth: forall (A B: Type) j (l1: list A) (l2: list B) x y,
  nth_error l1 j = Some x -> nth_error l2 j = Some y -> In (x, y) (combine l1 l2).
Proof using.
  induction j; destruct l1, l2; simpl; intros; try discriminate.
  inv H; inv H0; auto. right; eauto.
Qed.

Lemma handed_fine: forall b, hands_ok sg vars temps M al sg' = true ->
  lent (private_here P e) sg' args m b -> T b -> fine m b.
Proof.
  intros b H (j & md & b1 & o & N1 & NI & N2 & R) TB.
  destruct (arg_expr _ _ _ N2) as (aj & N3).
  unfold hands_ok in H. rewrite forallb_forall in H.
  specialize (H _ (in_combine_nth _ _ _ _ _ _ _ N1 N3)). simpl in H.
  assert (A: access_ok sg M (gives sg vars temps aj) = true) by (destruct md; auto; congruence).
  eapply flat_access; eauto using gives_flat, gives_ok.
Qed.

Lemma freed_ge: mle M (freed sg vars temps M al sg') = true.
Proof using.
  clear MD. unfold freed. induction (combine _ _) as [ | [md a] l]; simpl. apply mle_refl.
  destruct md; auto. destruct (gives _ _ _ a); auto; try (destruct M; auto; fail).
  eapply mle_trans; eauto. apply mmax_r.
Qed.

Lemma freed_max: forall h (l: list entry), In (sg', h) l ->
  mle (freed sg vars temps M al sg')
    (fold_right (fun x M' => mmax (freed sg vars temps M al (fst x)) M') M l) = true.
Proof using.
  clear MD. induction l as [ | x l]; intros IN; [contradiction | ].
  cbn [fold_right]. destruct IN as [-> | IN]; [apply mmax_l | ].
  eapply mle_trans; [apply IHl; auto | apply mmax_r].
Qed.

Lemma freed_in: forall a, In (PDrop, a) (combine (sig_params sg') al) ->
  match gives sg vars temps a with
  | Clean => True | Inner => mle InnerGone (freed sg vars temps M al sg') = true
  | _ => freed sg vars temps M al sg' = Gone end.
Proof using.
  clear MD. unfold freed. intros a. induction (combine _ _) as [ | [md a1] l]; [contradiction | ].
  cbn [fold_right fst snd]. set (R := fold_right _ M l) in *. clearbody R. intros [I | I].
- inv I. destruct (gives _ _ _ a); auto; destruct R; reflexivity.
- specialize (IHl I). destruct md; auto.
  destruct (gives _ _ _ a); auto; destruct (gives _ _ _ a1); auto;
  try (subst R; reflexivity); destruct R; auto.
Qed.

Lemma call_mode: forall v m1, respects_pointers T (private_here P e) sg' args m v m1 ->
  mode_ok (freed sg vars temps M al sg') m1.
Proof.
  intros v m1 RP b TB X.
  assert (K1: kept m0 m b).
  { apply MD; auto. pose proof freed_ge as G. destruct M; auto;
    destruct (freed _ _ _ _ _ _); auto; discriminate. }
  destruct (classic (droppable (private_here P e) sg' args m b)) as [DR | ND].
- exfalso. destruct DR as (j & b1 & o & N1 & N2 & R).
  destruct (arg_expr _ _ _ N2) as (aj & N3).
  pose proof (gives_ok _ _ _ _ _ N2 N3 R TB) as A.
  pose proof (freed_in _ (in_combine_nth _ _ _ _ _ _ _ N1 N3)) as F.
  destruct (gives sg vars temps aj); try (rewrite F in X; exact X).
  + simpl in A. auto.
  + simpl in A. destruct (freed _ _ _ _ _ _); try discriminate; auto.
- intros x k q PE. eapply rp_frees; eauto.
Qed.

End CALL.

(** *** Continuations *)

(** The modes in which a continuation may be entered normally, with [break], or with
  [continue]. *)

Definition entries : Type := (mode -> Prop) * (mode -> Prop) * (mode -> Prop).

Definition accept (en: entries) (r: outcome) : Prop :=
  (forall M, nrm r = Some M -> fst (fst en) M) /\ (forall M, brk r = Some M -> snd (fst en) M)
  /\ (forall M, cnt r = Some M -> snd en M).

(** A loop runs, with the mode at most [I] at its start and [m1] before its second part. *)

Definition looping (after: mode -> Prop) (s1 s2: statement) (I m1: mode) (r1 r2: outcome) : Prop :=
  flw s1 I = Some r1 /\ flw s2 m1 = Some r2
  /\ ole (nrm r1) m1 = true /\ ole (cnt r1) m1 = true /\ ole (nrm r2) I = true
  /\ (forall M, brk r1 = Some M -> after M) /\ (forall M, brk r2 = Some M -> after M).

Fixpoint enters (k: cont) : entries :=
  match k with
  | Kseq s k =>
      (fun M => exists M' r, mle M M' = true /\ flw s M' = Some r /\ accept (enters k) r,
       snd (fst (enters k)), snd (enters k))
  | Kloop1 s1 s2 k =>
      let next M := exists I m1 r1 r2, mle M m1 = true /\ looping (fst (fst (enters k))) s1 s2 I m1 r1 r2 in
      (next, fst (fst (enters k)), next)
  | Kloop2 s1 s2 k =>
      (fun M => exists I m1 r1 r2, mle M I = true /\ looping (fst (fst (enters k))) s1 s2 I m1 r1 r2,
       fst (fst (enters k)), fun _ => True)
  | _ => (fun _ => True, fun _ => True, fun _ => True)
  end.

Lemma omax_some: forall a b M, (a = Some M \/ b = Some M) ->
  exists M', omax a b = Some M' /\ mle M M' = true.
Proof using.
  intros a b M [-> | ->]; [destruct b | destruct a]; simpl; eexists; split; try reflexivity;
  auto using mle_refl, mmax_l, mmax_r.
Qed.

(** Entering in a lower mode is fine too. *)

Lemma enters_down: forall k M M', mle M M' = true ->
  (fst (fst (enters k)) M' -> fst (fst (enters k)) M)
  /\ (snd (fst (enters k)) M' -> snd (fst (enters k)) M)
  /\ (snd (enters k) M' -> snd (enters k) M).
Proof.
  induction k; intros M M' L; simpl; auto; destruct (IHk _ _ L) as (A & B & C);
  repeat split; auto.
- intros (M1 & r & X & Y). exists M1, r. split; auto. eapply mle_trans; eauto.
- intros (I & m1 & r1 & r2 & X & Y). exists I, m1, r1, r2. split; auto. eapply mle_trans; eauto.
- intros (I & m1 & r1 & r2 & X & Y). exists I, m1, r1, r2. split; auto. eapply mle_trans; eauto.
- intros (I & m1 & r1 & r2 & X & Y). exists I, m1, r1, r2. split; auto. eapply mle_trans; eauto.
Qed.

Lemma accept_both: forall k r1 r2, accept (enters k) (both r1 r2) ->
  accept (enters k) r1 /\ accept (enters k) r2.
Proof.
  intros k r1 r2 (A & B & C). unfold both in *; simpl in *.
  repeat split; intros M X;
  match goal with
  | |- fst (fst _) _ => destruct (omax_some (nrm r1) (nrm r2) M) as (M' & Y & L); auto;
                        eapply enters_down; eauto
  | |- snd (fst _) _ => destruct (omax_some (brk r1) (brk r2) M) as (M' & Y & L); auto;
                        eapply enters_down; eauto
  | |- snd _ _ => destruct (omax_some (cnt r1) (cnt r2) M) as (M' & Y & L); auto;
                  eapply enters_down; eauto
  end.
Qed.

Lemma flow_loop: forall s1 s2 M r k, flw (Sloop s1 s2) M = Some r -> accept (enters k) r ->
  exists I m1 r1 r2, mle M I = true /\ looping (fst (fst (enters k))) s1 s2 I m1 r1 r2.
Proof.
  intros s1 s2 M r k FL AC.
  assert (TRY: forall I,
    (if mle M I then match flw s1 I with
       | Some r1 => match flw s2 (middle r1) with Some r2 => ends_loop I r1 r2 | None => None end
       | None => None end else None) = Some r ->
    exists I m1 r1 r2, mle M I = true /\ looping (fst (fst (enters k))) s1 s2 I m1 r1 r2).
  { intros I X. destruct (mle M I) eqn:LE; [ | discriminate].
    destruct (flw s1 I) as [r1 | ] eqn:F1; [ | discriminate].
    destruct (flw s2 (middle r1)) as [r2 | ] eqn:F2; [ | discriminate].
    unfold ends_loop in X. destruct (ole (nrm r2) I) eqn:O; [ | discriminate]. inv X.
    exists I, (middle r1), r1, r2. split; auto. unfold looping. split; auto. split; auto.
    destruct AC as (A & _). simpl in A.
    split. { unfold middle, ole. destruct (nrm r1), (cnt r1); simpl; auto using mmax_l, mle_refl. }
    split. { unfold middle, ole. destruct (nrm r1), (cnt r1); simpl; auto using mmax_r, mle_refl. }
    split; auto. split; intros M1 B1;
    destruct (omax_some (brk r1) (brk r2) M1) as (M2 & Y & L); auto; eapply enters_down; eauto. }
  cbn [flow] in FL.
  match type of FL with match ?a with _ => _ end = _ => destruct a eqn:X1 end.
  { inv FL. exact (TRY Whole X1). }
  match type of FL with match ?a with _ => _ end = _ => destruct a eqn:X2 end.
  { inv FL. exact (TRY InnerGone X2). }
  exact (TRY Gone FL).
Qed.

Lemma ole_some: forall o I M, ole o I = true -> o = Some M -> mle M I = true.
Proof using. intros; subst; auto. Qed.

(** *** The run *)

Theorem body_careful: forall n, (n <= N)%nat -> forall s k le m t b M r,
  runs ge K n (State f s k e le m) t ->
  ok s = true -> cont_ok sg vars temps callees f K k -> mem_ok m -> tmp_ok m le ->
  mode_ok M m -> flw s M = Some r -> accept (enters k) r ->
  touches tab p t b -> T b -> fine (mem_of t) b.
Proof.
  induction n as [n IH] using (well_founded_induction lt_wf).
  intros LN s k le m t b M r R OK CK MO TO MD FL AC TT TB. inv R.
  { inv TT. simpl. eapply statement_fine; eauto. }
  match goal with X: step2 _ _ _ _ |- _ => rename X into ST end.
  match goal with X: runs _ _ _ _ _ |- _ => rename X into R end.
  assert (GO: forall s1 k1 le1 m1 M1 r1, s2 = State f s1 k1 e le1 m1 ->
    ok s1 = true -> cont_ok sg vars temps callees f K k1 -> mem_ok m1 -> tmp_ok m1 le1 ->
    mode_ok M1 m1 -> flw s1 M1 = Some r1 -> accept (enters k1) r1 -> fine (mem_of t) b).
  { intros. subst s2. eapply (IH n0); eauto; lia. }
  assert (SKIP: forall k1 le1 m1 M1, s2 = State f Sskip k1 e le1 m1 ->
    cont_ok sg vars temps callees f K k1 -> mem_ok m1 -> tmp_ok m1 le1 ->
    mode_ok M1 m1 -> fst (fst (enters k1)) M1 -> fine (mem_of t) b).
  { intros. eapply GO; eauto. reflexivity.
    repeat split; simpl; intros M2 X; inv X; auto. }
  assert (END: forall v1 m1, s2 = Returnstate v1 K m1 -> fine (mem_of t) b).
  { intros v1 m1 ->. apply runs_returned in R. subst t. inv TT.
    match goal with X: accesses _ _ _ |- _ => inv X end. }
  unfold step2 in ST. inv ST; simpl in OK; try discriminate.
- (* assignment *)
  edestruct assign_keeps as (A & B & C);
    [exact VARS | exact WC | exact FRESH | exact APART | exact MO | exact TO | eauto .. | ].
  simpl in FL.
  match type of FL with (if ?c then _ else _) = _ => destruct c eqn:X; [inv FL | discriminate] end.
  eapply SKIP with (M1 := M); eauto; [ | apply AC; auto].
  intros b0 TB0 Y x kd q PE. eapply assign_perm; eauto. apply MD; auto.
- (* set *)
  simpl in FL. destruct (reads_ok _ _ _ _ _ _); inv FL.
  eapply SKIP with (M1 := M); eauto; [ | apply AC; auto].
  intros i b0 o X. rewrite PTree.gsspec in X. destruct (peq i id); auto.
  inv X. match goal with X: eval_expr _ _ _ _ _ _ |- _ =>
    destruct (proj1 (class_ok ge T P sg vargs m0 vars temps e VARS fd WC FRESH m le MO TO) _ _ X _ _ eq_refl) end.
  split; auto. eapply cle_fits; eauto.
- (* call *)
  simpl in FL. destruct (callees a) as [l | ] eqn:CE; [ | discriminate].
  match type of FL with (if ?c then _ else _) = _ => destruct c eqn:X; [inv FL | discriminate] end.
  apply andb_true_iff in X. destruct X as [_ HO].
  edestruct CALLEES as ([sg' h] & IN & HF & CF); eauto.
  rewrite forallb_forall in OK, HO. specialize (OK _ IN). specialize (HO _ IN). simpl in OK, HO.
  rewrite !andb_true_iff in OK. destruct OK as [[OK AO] RO].
  assert (WC': well_called ge T (private_here P e) fd0 sg' vargs0 m) by (eapply callee_called; eauto).
  assert (PA: h = true -> plain_args (private_here P e) sg' vargs0).
  { intros HE. subst h. unfold args_ok in AO. simpl in AO.
    rewrite forallb_forall in AO. intros j b0 o NA NO.
    edestruct arg_class as (aj & N1 & _ & F1);
      [exact VARS | exact WC | exact FRESH | exact MO | exact TO | eauto | exact NA | ].
    assert (Q: In (j, aj) (combine (seq O (length al)) al)).
    { eapply in_combine; [ | exact N1]. rewrite nth_error_seq.
      replace (Nat.ltb j (length al)) with true; auto. symmetry. apply Nat.ltb_lt. apply nth_error_Some. congruence. }
    apply AO in Q. simpl in Q. unfold is_out in NO. rewrite NO in Q. simpl in Q.
    apply (cle_fits _ _ _ _ _ _ _ _ _ _ Q) in F1. unfold private_here. simpl in F1. tauto. }
  destruct (runs_split_any ge K _ _ _ R optid f e le k)
    as [R1 | (n1 & n2 & v1 & m1 & R1 & R2 & LEN)].
  { eapply cont_over; eauto. } { constructor. }
  + (* still inside *)
    assert (LN': (n0 <= N)%nat) by lia.
    destruct (CF T (private_here P e) (Kcall optid f e le k) _ _ _ _ b LN' I R1 WC' PA TT TB) as [LE KE].
    assert (FI: fine m b) by (eapply handed_fine; eauto). destruct FI as [F1 F2].
    split; auto. intros x kd q PE. apply KE, F2; auto.
  + assert (RP: respects_pointers T (private_here P e) sg' vargs0 m v1 m1).
    { eapply HF; [ | | exact R1 | | ]; eauto. lia. exact I. }
    assert (CM: mode_ok (freed sg vars temps M al sg') m1) by (eapply call_mode; eauto).
    edestruct (call_keeps ge T P sg vargs m0 vars temps e) with (m := m) (le := le) as (A & B & C); eauto.
    inversion R2; subst.
    { inv TT. match goal with X: accesses _ _ _ |- _ => inv X end. }
    match goal with X: step2 _ _ _ _ |- _ => unfold step2 in X; inv X end.
    match goal with X: runs _ K _ (State _ _ _ _ _ _) _ |- _ =>
      eapply IH with (M := fold_right (fun x M' => mmax (freed sg vars temps M al (fst x)) M') M l);
      [ | | exact X | ..] end; eauto; try lia; try reflexivity.
    eapply mode_weaken; [eapply freed_max; exact IN | exact CM].
- (* sequence *)
  apply andb_true_iff in OK. destruct OK as [O1 O2]. simpl in FL.
  destruct (flw s1 M) as [r1 | ] eqn:F1; [ | discriminate].
  assert (CK': cont_ok sg vars temps callees f K (Kseq s0 k)) by (constructor; auto).
  destruct (nrm r1) as [M1 | ] eqn:NR.
  + destruct (flw s0 M1) as [r2 | ] eqn:F2; [ | discriminate]. inv FL.
    apply accept_both in AC. destruct AC as [(_ & A2 & A3) AC2]. simpl in A2, A3.
    eapply GO; eauto. repeat split; simpl; auto. intros M2 X. rewrite NR in X. inv X.
    exists M2, r2. split; auto using mle_refl.
  + inv FL. eapply GO; eauto. destruct AC as (_ & A2 & A3). repeat split; simpl; auto.
    intros M2 X. congruence.
- (* skip, then the rest *)
  apply cont_inside in CK; auto; decompose [and] CK; clear CK. inv FL.
  destruct AC as (A & _). destruct (A _ eq_refl) as (M' & r & L & F & AC).
  eapply GO with (M1 := M'); eauto using mode_weaken.
- apply cont_inside in CK; auto; decompose [and] CK; clear CK. inv FL.
  destruct AC as (_ & _ & A). specialize (A _ eq_refl). simpl in A.
  eapply GO; eauto. reflexivity. repeat split; simpl; intros M2 X; inv X; auto.
- apply cont_inside in CK; auto; decompose [and] CK; clear CK. inv FL.
  destruct AC as (_ & A & _). specialize (A _ eq_refl). simpl in A.
  eapply GO; eauto. reflexivity. repeat split; simpl; intros M2 X; inv X; auto.
- (* if *)
  apply andb_true_iff in OK. destruct OK as [O1 O2]. simpl in FL.
  destruct (reads_ok _ _ _ _ _ _); [ | discriminate].
  destruct (flw s1 M) as [r1 | ] eqn:F1; [ | discriminate].
  destruct (flw s0 M) as [r2 | ] eqn:F2; [ | discriminate]. inv FL.
  apply accept_both in AC. destruct AC. destruct b0; eapply GO; eauto.
- (* loop *)
  apply andb_true_iff in OK. destruct OK as [O1 O2].
  destruct (flow_loop _ _ _ _ _ FL AC) as (I & m1 & r1 & r2 & L & LP).
  assert (LP' := LP). destruct LP' as (F1 & F2 & L1 & L2 & L3 & B1 & B2).
  eapply GO with (M1 := I); eauto using mode_weaken. constructor; auto.
  repeat split; simpl; auto; intros M1 X; exists I, m1, r1, r2; eauto using ole_some.
- (* the second part of a loop *)
  apply cont_inside in CK; auto; decompose [and] CK; clear CK.
  assert (A: exists I m1 r1 r2, mle M m1 = true /\ looping (fst (fst (enters k0))) s1 s0 I m1 r1 r2).
  { destruct AC as (A1 & _ & A2).
    match goal with X: _ = Sskip \/ _ |- _ => destruct X; subst end; inv FL;
    [exact (A1 _ eq_refl) | exact (A2 _ eq_refl)]. }
  destruct A as (I & m1 & r1 & r2 & L & LP).
  assert (LP' := LP). destruct LP' as (F1 & F2 & L1 & L2 & L3 & B1 & B2).
  eapply GO with (M1 := m1); eauto using mode_weaken. constructor; auto.
  repeat split; simpl; auto; intros M1 X; exists I, m1, r1, r2; eauto using ole_some.
- (* break *)
  apply cont_inside in CK; auto; decompose [and] CK; clear CK. inv FL.
  destruct AC as (_ & A & _). eapply SKIP; eauto. apply A; auto.
- (* the next iteration *)
  apply cont_inside in CK; auto; decompose [and] CK; clear CK. inv FL.
  destruct AC as (A & _). destruct (A _ eq_refl) as (I & m1 & r1 & r2 & L & LP).
  assert (LP' := LP). destruct LP' as (F1 & F2 & L1 & L2 & L3 & B1 & B2).
  assert (OL: ok (Sloop s1 s0) = true) by (simpl; apply andb_true_iff; auto).
  (* the loop statement is about to run its first part again: look one step further *)
  inversion R; subst.
  { inv TT. match goal with X: accesses _ _ _ |- _ => inv X end.
    match goal with X: In _ (values_of _) |- _ => destruct X end. }
  match goal with X: step2 _ _ _ _ |- _ => unfold step2 in X; inv X end;
    try (exfalso; match goal with X: _ = Sskip \/ _ |- _ => destruct X; discriminate end).
  match goal with X: runs _ K _ (State _ _ _ _ _ _) _ |- _ => eapply IH with (M := I); [ | | exact X | ..] end;
    eauto using mode_weaken; try lia. constructor; auto.
  repeat split; simpl; auto; intros M1 X; exists I, m1, r1, r2; eauto using ole_some.
- apply cont_inside in CK; auto; decompose [and] CK; clear CK. inv FL.
  destruct AC as (_ & A & _). eapply SKIP; eauto. apply A; auto.
- eapply END. rewrite (cont_call_cont _ _ _ _ _ _ KC _ CK). reflexivity.
- eapply END. rewrite (cont_call_cont _ _ _ _ _ _ KC _ CK). reflexivity.
- assert (k = K) by (eapply cont_is_call; eauto). subst k. eapply END; eauto.
- apply cont_inside in CK; auto. contradiction.
- apply cont_inside in CK; auto. contradiction.
Qed.

End RUN.

(** ** Functions, and tables of signatures *)

Definition inside_ok (tab: table) (p: program) (x: entry) (f: function) : bool :=
  let (sg, helper) := x in
  let st := infer_function sg helper (callees_in tab p) f in
  match flow sg (get_vars st) (get_temp st) (callees_in tab p (get_vars st)) (fn_body f) Whole with
  | Some _ => true | None => false end.

(** Functions of the table with a body that fails, or that [Bodies] has not checked. *)

Definition careless (assumed: ident -> bool) (tab: table) (p: program) : list ident :=
  flat_map (fun x => match snd x, tab (fst x) with
                     | Gfun (Internal f), Some y =>
                         if negb (assumed (fst x)) && inside_ok tab p y f then nil else fst x :: nil
                     | _, _ => nil end) (prog_defs p).

(** The function uses tracked memory as it should, in every run. *)

Definition careful_function (tab: table) (p: program) (fd: fundef) (x: entry) : Prop :=
  forall n, careful_for tab p n fd x.

Section TABLE.

Variables (tab: table) (p: program).
Let ge := globalenv p.

Lemma no_touch_return: forall v k m b, ~ touches tab p (Returnstate v k m) b.
Proof. intros v k m b T. inv T. match goal with X: accesses _ _ _ |- _ => inv X end. Qed.

Lemma external_careful: forall N id ef targs tres cc x,
  In (id, Gfun (External ef targs tres cc)) (prog_defs p) -> tab id = Some x ->
  careful_for tab p N (External ef targs tres cc) x.
Proof.
  intros N id ef targs tres cc x IN TB T P k vargs m j s b LJ KC R WC PA TT TT'. inv R.
- inv TT. { match goal with X: accesses _ _ _ |- _ => inv X end. }
  match goal with X: forall _ _, _ -> _ -> _ |- _ => destruct (X _ _ IN TB) as (md & A & B) end.
  split; [ | intros x0 k0 q PE; exact PE].
  do 4 eexists. split; [exact A | ]. split; auto. split; eauto.
- match goal with X: step2 _ _ _ _ |- _ => unfold step2 in X; inv X end.
  match goal with X: runs _ _ _ _ _ |- _ => apply runs_returned in X; subst end.
  exfalso. eapply no_touch_return; eauto.
Qed.

Lemma internal_careful: forall N x f,
  (forall id fd x, In (id, Gfun fd) (prog_defs p) -> tab id = Some x ->
     honest_for ge N fd x /\ careful_for tab p N fd x) ->
  function_ok tab p x f = true -> inside_ok tab p x f = true ->
  careful_for tab p (S N) (Internal f) x.
Proof.
  intros N [sg helper] f IH OK IOK T P k vargs m j s b LJ KC R WC PA TT TB. simpl in WC, PA |- *.
  unfold function_ok in OK. unfold inside_ok in IOK.
  set (st := infer_function sg helper (callees_in tab p) f) in *.
  set (vars := get_vars st) in *. set (temps := get_temp st) in *.
  rewrite !andb_true_iff in OK. destruct OK as [[[[[O1 O2] O3] O4] O5] O6].
  destruct (flow sg vars temps (callees_in tab p vars) (fn_body f) Whole) as [r | ] eqn:FL;
    [ | discriminate].
  inv R. { inv TT. match goal with X: accesses _ _ _ |- _ => inv X end. }
  match goal with X: step2 _ _ _ _ |- _ => unfold step2 in X; inv X end.
  match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end.
  match goal with X: alloc_variables _ _ _ _ _ _ |- _ => rename X into AL end.
  destruct (alloc_facts _ _ _ _ _ _ _ _ _ _ WC AL) as (FR & AP & VA & PE & PT & VS); auto.
  assert (V: forall x, e!x = None <-> vars x = None).
  { intros x. rewrite (alloc_names _ _ _ _ _ _ AL). unfold empty_env. rewrite PTree.gempty.
    rewrite forallb_forall in O5, O6. split.
    - intros [_ NI]. destruct (vars x) as [c | ] eqn:VX; auto. exfalso. apply NI.
      unfold vars, get_vars in VX. apply PTree.elements_correct in VX. apply O6 in VX.
      apply existsb_exists in VX. destruct VX as ([y ty] & IN & EQ). simpl in EQ.
      apply Pos.eqb_eq in EQ. subst y. apply (in_map fst) in IN. exact IN.
    - intros VX. split; auto. intros IN. unfold var_names in IN. apply in_map_iff in IN.
      destruct IN as ([y ty] & EQ & IN). simpl in EQ. subst y. apply O5 in IN. simpl in IN.
      rewrite VX in IN. discriminate. }
  match goal with X: runs _ _ _ _ _ |- _ => rename X into R end.
  refine (body_careful tab p T P sg vargs m vars temps (callees_in tab p vars) (Internal f) f e k N
    V WC FR AP eq_refl KC _ n _ _ _ _ _ _ _ Whole r R O1 _ _ _ _ FL _ TT TB).
- intros a l le1 m2 vf fd' tys tres cc C EV FF CF TF.
  destruct (callees_found _ _ _ _ V _ _ _ _ _ _ _ _ _ C EV FF CF TF) as (id & sg' & A & B & D).
  exists sg'; split; auto. eapply IH; eauto.
- lia.
- constructor.
- constructor; auto.
  + intros b' b0 I. destruct (co_memory _ _ _ _ _ _ _ WC _ _ (PT _ _ I)) as (X & Y & _).
    split; auto. split; auto. intros L. eapply FR; eauto.
  + intros x b0 ty c EX VX. destruct (VS _ _ _ EX) as (Y1 & Y2 & Y3). split; auto. split; auto.
    intros b1 I. exfalso. eapply Y3; eauto.
  + intros. eapply alloc_keeps; eauto.
- eapply params_fit; eauto.
  { intros i x t b0 o X Y. destruct (co_types _ _ _ _ _ _ _ WC _ _ _ _ _ _ Y eq_refl) as (t' & Z1 & Z2).
    simpl in Z1. rewrite (param_type _ _ _ _ X) in Z1. congruence. }
  intros id b0 o X. apply undef_temps in X. discriminate.
- intros b0 _ _ x k0 q X. eapply alloc_keeps; eauto.
- destruct k; try contradiction; repeat split; simpl; auto.
Qed.

Variable assumed: ident -> bool.
Hypothesis OK: ok_except assumed tab p = true.
Hypothesis LIB: honest_except assumed tab p.
Hypothesis CARE: forall id fd x, In id (careless assumed tab p) ->
  In (id, Gfun fd) (prog_defs p) -> tab id = Some x -> careful_function tab p fd x.

Theorem table_careful: forall id fd x,
  In (id, Gfun fd) (prog_defs p) -> tab id = Some x -> careful_function tab p fd x.
Proof.
  intros id fd x IN TB N. revert id fd x IN TB. induction N as [ | N IH]; intros id fd x IN TB.
- destruct fd as [f | ]; [ | eapply external_careful; eauto].
  intros T P k vargs m j s b LJ KC R WC PA TT _. replace j with O in R by lia. inv R.
  inv TT. match goal with X: accesses _ _ _ |- _ => inv X end.
- destruct fd as [f | ]; [ | eapply external_careful; eauto].
  destruct (negb (assumed id) && inside_ok tab p x f) eqn:C.
  + apply andb_true_iff in C. destruct C as [C1 C2]. apply negb_true_iff in C1.
    apply internal_careful; auto.
    { intros. split; [eapply all_honest; eauto | eauto]. }
    pose proof OK as OK'. unfold ok_except in OK'. rewrite forallb_forall in OK'.
    specialize (OK' _ IN). simpl in OK'. rewrite C1 in OK'. unfold definition_ok in OK'.
    simpl in OK'. rewrite TB in OK'. destruct x. exact OK'.
  + eapply CARE; eauto. unfold careless. apply in_flat_map. exists (id, Gfun (Internal f)).
    split; auto. simpl. rewrite TB, C. left; auto.
Qed.

End TABLE.

(** ** In a program that the first checker accepts

  While a call of a trusted function runs, it and the functions it calls only touch the
  memory of a resource that is live when the call begins, and that has not been released
  since. *)

Lemma used_was_live: forall m0 oh L oh' L' h r,
  match m0 with
  | PIgnore => ret None | PBorrow => bind (use oh) (fun _ => ret oh) | PMove => move oh
  | PDrop => bind (drop oh) (fun _ => ret None) end L = Ok (oh', L') ->
  m0 <> PIgnore -> oh = Some h -> res L h r -> is_live (own L) r = true.
Proof.
  intros * U NI -> (s & A & B).
  destruct m0; try congruence; unfold bind, move, derive in U; simpl in U; rewrite A in U;
  unfold emit in U; destruct (ostep _ _) eqn:S; simpl in U; try discriminate;
  step_inv S; simpl in *;
  repeat match goal with
  | X: negb _ = false |- _ => apply negb_false_iff in X
  | X: _ && _ = true |- _ => apply andb_true_iff in X; destruct X
  | X: proj_sumbool _ = true |- _ => apply proj_sumbool_true in X
  end; subst; simpl in *; congruence.
Qed.

Lemma pass_was_live: forall ml hl L hl' L' j md h r, inv L ->
  pass ml hl L = Ok (hl', L') -> nth_error ml j = Some md -> md <> PIgnore ->
  nth_error hl j = Some (Some h) -> res L h r -> is_live (own L) r = true.
Proof.
  induction ml as [ | m ml]; intros * I PS MD NI N R; [destruct j; discriminate | ].
  destruct hl as [ | oh hl]; [destruct j; discriminate | ].
  simpl in PS. unfold bind at 1 in PS.
  match type of PS with match ?x with _ => _ end = _ =>
    destruct x as [[oh' L1] | ] eqn:X; try discriminate end.
  unfold bind at 1 in PS. destruct (pass ml hl L1) as [[rest L2] | ] eqn:Y; try discriminate.
  destruct j; simpl in MD, N.
- inv MD. inv N. eapply used_was_live; eauto.
- assert (KN: (live (own L))!r <> None) by (eapply res_known; eauto).
  destruct (fading_mode _ _ _ _ _ X _ KN) as (_ & Z). apply Z.
  eapply IHml; [ | exact Y | exact MD | exact NI | exact N | ].
  + assert (Q: ClightMonitor.safe (match m with
      | PIgnore => ret None | PBorrow => bind (use oh) (fun _ => ret oh) | PMove => move oh
      | PDrop => bind (drop oh) (fun _ => ret None) end)).
    { destruct m; auto using safe_ret, safe_bind, safe_use, safe_drop, safe_move. }
    specialize (Q L I). rewrite X in Q. exact Q.
  + assert (Q: steady (match m with
      | PIgnore => ret None | PBorrow => bind (use oh) (fun _ => ret oh) | PMove => move oh
      | PDrop => bind (drop oh) (fun _ => ret None) end)).
    { destruct m; try apply steady_ret; try apply steady_derive;
      apply steady_bind; auto using steady_use, steady_drop, steady_ret. }
    eapply Q; eauto.
Qed.

Section ACCEPTED.

Variables (cl sp: spec) (p: program) (tab: table).
Hypothesis CK: check cl sp p = true.
Hypothesis HN: honest sp p.
Hypothesis CARE: forall id fd sg, sp!id = Some sg -> In (id, Gfun fd) (prog_defs p) ->
  careful_function tab p fd (sg, false).

Theorem touches_only_live: forall f optid a al k e le m E fl al0 rs L B sg t fd vargs s b r,
  let k' := Kcall optid f e le k in
  observed sp p (State f (Scall optid a al) k e le m, mk_ghost (Followed E) fl al0 rs, L) B ->
  callee sp e a = Some sg ->
  step2 (globalenv p) (State f (Scall optid a al) k e le m) t (Callstate fd vargs k' m) ->
  run_to (globalenv p) k' (Callstate fd vargs k' m) s ->
  touches tab p s b -> B b = Some r ->
  is_live (own L) r = true /\ kept m (mem_of s) b.
Proof.
  intros * O CE ST RUN TT X.
  destruct (observed_body _ _ _ CK HN _ _ _ _ _ _ _ _ _ _ _ _ O) as (H & W & FS & TI).
  destruct (observed_safe _ _ _ CK HN _ _ O) as [G SF].
  assert (I0: inv L) by (inv SF; auto).
  inv FS. match goal with Z: Frames.frame_ok _ _ _ _ _ _ _ _ _ _ _ |- _ => rename Z into F end.
  set (g := mk_ghost (Followed E) fl al0 rs) in *.
  destruct (ghost_step sp g (State f (Scall optid a al) k e le m) L) as [[g' L'] | v] eqn:GS;
    [ | exfalso; eapply good_no_violation; eauto].
  destruct TI as (OP & _ & UN & TC). simpl in OP. apply open_app in OP. destruct OP as [_ OP].
  apply open_app in OP. destruct OP as [OD OA].
  unfold ghost_step in GS; simpl in GS. unfold bind at 1 in GS.
  destruct (use_places E _ L) as [[u L1] | ] eqn:UP; [ | discriminate GS].
  rewrite CE in TC, OA, GS. destruct TC as (NF & FR & OUT). unfold bind at 1 in GS.
  destruct (pass _ _ L1) as [[hl' L2] | ] eqn:PS; [ | discriminate GS]. clear GS.
  unfold step2 in ST. inv ST.
  match goal with X1: eval_exprlist _ _ _ _ _ _ _, X2: classify_fun _ = _,
    X3: type_of_fundef _ = _ |- _ => rename X1 into EL, X2 into CF, X3 into TF end.
  assert (OS: forall n0 j aj, sig_out sg = Some n0 -> source (sig_result sg) = Some j ->
            nth_error al j = Some aj -> open (hidden_of sp f) (addrs false aj)).
  { intros n0 j aj SO SR N. rewrite SO, SR in OA. rewrite N in OA. exact OA. }
  assert (WC: well_called (globalenv p) (tracked B) (private H) fd sg vargs m)
    by (eapply primitive_called with (L := L); eauto).
  assert (CA: careful_function tab p fd (sg, false)).
  { destruct a; try discriminate. unfold names_function in NF. simpl in NF, CE.
    destruct t; try discriminate. destruct (e!i) eqn:EI; try discriminate.
    match goal with X: eval_expr _ _ _ _ _ _ |- _ => inv X end.
    match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end; [congruence | ].
    match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end; try discriminate.
    match goal with X: Genv.find_funct _ _ = _ |- _ => simpl in X; rewrite dec_eq_true in X end.
    eapply CARE; eauto. apply (in_prog_defmap (program_of_program p)). apply Genv.find_def_symbol.
    eexists; split; eauto. apply Genv.find_funct_ptr_iff; auto. }
  apply run_to_runs in RUN. destruct RUN as (n & RUN).
  assert (T: tracked B b) by (unfold tracked; congruence).
  assert (PA: snd (sg, false) = true -> plain_args (private H) sg vargs) by (intros Y; discriminate Y).
  destruct (CA n (tracked B) (private H) k' _ _ n _ b (le_n _) I RUN WC PA TT T) as [LE KE].
  split; auto. destruct LE as (j & md & b1 & o & N1 & NI & N2 & R).
  edestruct arg_handle as (h & N3 & RS);
    [exact W | exact F | exact EL | exact OD | exact UN | exact N2 | exact R | exact X | ].
  assert (KN: (live (own L))!r <> None) by (eapply res_known; eauto).
  destruct (fading_use_all _ _ _ _ UP _ KN) as (_ & Z). apply Z.
  eapply pass_was_live; [ | exact PS | exact N1 | exact NI | exact N3 | ].
- pose proof (safe_use_all (map (lookup E) (uses false a ++ flat_map (uses false) al)) L I0) as Q.
  unfold use_places in UP. rewrite UP in Q. exact Q.
- eapply steady_use_all; eauto.
Qed.

End ACCEPTED.
