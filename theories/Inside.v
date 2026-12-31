(** * Inside trusted functions

  [Bodies] proves what a trusted function does to its caller: it keeps no copies and
  releases only what its signature says. It ignores the order of statements, so it says
  nothing about reading a resource after releasing it. This file adds that. A second pass
  over the body, that follows the order of statements, proves that the memory of a tracked
  resource is only accessed, or handed to a library function,
  - if the caller gave the resource to the function to be used, and
  - while the function has not released it.

  The pass itself is in [Known]. This file proves that it is sound. *)

From Stdlib Require Import Program.Equality Classical.
From compcert Require Import Coqlib Maps AST Integers Values Memory Memdata Globalenvs Events.
From compcert Require Import Smallstep Ctypes Cop Clight.
From Verown Require Import Direct.   (* first: its names are also used elsewhere *)
From Verown Require Import Loose.
From Verown Require Import Ownership ClightMonitor Simulation Invariant Contract Checker
  Numbers Provenance Frames Escape Primitives Runs Bodies.
From Verown Require Export Known.
From Verown Require Leaks.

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

(** No argument that is given to be used gives access to a resource that the function may release through
  an earlier argument. The monitor makes sure of this: it sees the earlier argument released first. *)

Definition parted (T P: block -> Prop) (sg: fsig) (vargs: list val) (m: mem) : Prop :=
  forall i j b1 o1 b2 o2 b, (i < j)%nat ->
    nth_error (sig_params sg) i = Some PDrop -> nth_error vargs i = Some (Vptr b1 o1) ->
    b1 = b \/ (P b1 /\ ptr_in m b1 b) ->
    nth_error (sig_params sg) j = Some PBorrow -> nth_error vargs j = Some (Vptr b2 o2) ->
    b2 = b \/ (P b2 /\ ptr_in m b2 b) -> ~ T b.

(** In every run of at most [n] steps, complete or not. *)

Definition careful_for (n: nat) (fd: fundef) (x: entry) : Prop :=
  forall T P Nu k vargs m j s b, (j <= n)%nat -> is_call_cont k ->
    runs (globalenv p) k j (Callstate fd vargs k m) s ->
    well_called (globalenv p) T P Nu fd (fst x) vargs m -> (snd x = true -> plain_args P (fst x) vargs) -> parted T P (fst x) vargs m -> singled (globalenv p) T fd (fst x) vargs m ->
    touches s b -> T b -> lent P (fst x) vargs m b /\ kept m (mem_of s) b.

(** What the function leaves behind, in every run of at most [n] steps. *)

Definition settled_for (n: nat) (fd: fundef) (x: entry) : Prop :=
  forall T P Nu k vargs m j v m', (j <= n)%nat -> is_call_cont k ->
    runs (globalenv p) k j (Callstate fd vargs k m) (Returnstate v k m') ->
    well_called (globalenv p) T P Nu fd (fst x) vargs m -> (snd x = true -> plain_args P (fst x) vargs) -> parted T P (fst x) vargs m -> singled (globalenv p) T fd (fst x) vargs m ->
    settles (globalenv p) T P fd (fst x) vargs m v m'.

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

(** Storing changes no byte outside of the place. *)

Lemma assign_outside: forall ce ty m b1 o v m' b' b x, assign_loc ce ty m b1 o Full v m' ->
  ptr_at m' b' b x -> ~ (b' = b1 /\ Ptrofs.unsigned o <= x < Ptrofs.unsigned o + sizeof ce ty) ->
  ptr_at m b' b x.
Proof.
  intros * A (ofs & q & n & PR & G) NR. pose proof (Provenance.assign_perm _ _ _ _ _ _ _ _ A) as [PE _].
  exists ofs, q, n. split; [apply PE; exact PR | ].
  assert (SET: forall vl, Mem.mem_contents m' = PMap.set b1 (Mem.setN vl (Ptrofs.unsigned o) (Mem.mem_contents m)!!b1) (Mem.mem_contents m) ->
    Z.of_nat (length vl) = sizeof ce ty -> ZMap.get x (Mem.mem_contents m)!!b' = Fragment (Vptr b ofs) q n).
  { intros vl C L. rewrite C, PMap.gsspec in G. destruct (peq b' b1); auto. subst b'.
    rewrite Mem.setN_outside in G; auto. rewrite L.
    destruct (Z_lt_dec x (Ptrofs.unsigned o)); auto. right.
    destruct (Z_lt_dec x (Ptrofs.unsigned o + sizeof ce ty)); [exfalso; apply NR; split; auto; lia | lia]. }
  inv A.
- match goal with X: Mem.storev _ _ _ _ = _ |- _ => apply storev_store in X; apply Mem.store_mem_contents in X; eapply SET; [exact X | ] end.
  rewrite encode_val_length, <- size_chunk_conv. apply by_value_size; auto.
- match goal with X: Mem.storebytes _ _ _ _ = _ |- _ => apply Mem.storebytes_mem_contents in X; eapply SET; [exact X | ] end.
  match goal with X: Mem.loadbytes _ _ _ _ = _ |- _ => apply Mem.loadbytes_length in X; rewrite X end.
  apply Z2Nat.id. pose proof (sizeof_pos ce ty); lia.
Qed.

(** ** Running a body *)

Lemma sole_true: forall sg j i, sole sg j = true -> nth_error (sig_params sg) i = Some PDrop -> i = j.
Proof using.
  unfold sole; intros sg j i S E. rewrite forallb_forall in S. specialize (S i).
  rewrite E in S. apply Nat.eqb_eq, S, in_seq.
  assert (i < length (sig_params sg))%nat by (apply nth_error_Some; congruence). lia.
Qed.

Section RUN.

Variables (tab: table) (p: program).
Let ge := globalenv p.

Variables (T P: block -> Prop) (Nu: block -> Z -> Prop) (sg: fsig) (vargs: list val) (m0: mem).
Variable vars: locals.
Variable temps: ident -> cls.
Variable callees: expr -> option (list entry).
Variables (fd: fundef) (f: function) (e: env) (K: cont) (N: nat).
Variable vp: option ident.
Variable direct: expr -> bool.

Hypothesis VARS: forall x, e!x = None <-> vars x = None.
Hypothesis WC: well_called ge T P Nu fd sg vargs m0.
Hypothesis DISJOINT: parted T P sg vargs m0.
Hypothesis FRESH: forall b, own_var e b -> ~ Mem.valid_block m0 b.
Hypothesis APART: forall x y b tx ty, e!x = Some (b, tx) -> e!y = Some (b, ty) -> x = y.
Hypothesis PARTS: part_right ge vars temps fd.
Hypothesis SIMPLE: forall x b ty, not_struct vars x = true -> e!x = Some (b, ty) -> is_struct ty = false.
Hypothesis BODY: type_of_fundef fd = type_of_function f.
Hypothesis KC: is_call_cont K.

Hypothesis CALLEES: forall a l le m vf fd' tys tres cc,
  callees a = Some l -> eval_expr ge e le m a vf -> Genv.find_funct ge vf = Some fd' ->
  classify_fun (typeof a) = fun_case_f tys tres cc -> type_of_fundef fd' = Tfunction tys tres cc ->
  exists x, In x l /\ honest_for ge N fd' x /\ careful_for tab p N fd' x /\ settled_for p N fd' x.

Hypothesis DIRECT: forall a le m vf fd', direct a = true -> eval_expr ge e le m a vf -> Genv.find_funct ge vf = Some fd' ->
  forall vargs' k m1 n s b, is_call_cont k -> runs ge k n (Callstate fd' vargs' k m1) s -> touches tab p s b ->
  Mem.valid_block m1 b -> (exists j o, nth_error vargs' j = Some (Vptr b o)) \/ exists g, Genv.find_symbol ge g = Some b.

Local Notation ps := (type_of_params (fn_params f)).
Local Notation ok := (body_ok sg ps vars temps callees).
Local Notation flw := (flow sg ps vars temps ge callees vp direct).
Variable vw: option ident.
Variable same: expr -> bool.
Hypothesis PLAINLY: forall a le m vf fd', same a = true -> eval_expr ge e le m a vf -> Genv.find_funct ge vf = Some fd' ->
  exists ef targs tres cc, fd' = External ef targs tres cc /\ (ef = EF_malloc \/ ef = EF_free).
Local Notation written := (written_so_far ge T P sg vargs m0 vars temps callees f vw same).
Local Notation mem_ok := (memory_ok ge T P sg vargs m0 vars e Nu).
Local Notation tmp_ok := (temps_ok T P sg vargs m0 temps e).
Local Notation fit := (fits T P sg vargs m0 e).
Local Notation cl := (class sg vars temps).

Definition mode_ok (M: mode) (m: mem) : Prop := forall b, T b ->
  match M with Whole => True | InnerGone => ~ inner P sg vargs m0 b | Gone => False end ->
  kept m0 m b.

Definition fine (m: mem) (b: block) : Prop := lent P sg vargs m0 b /\ kept m0 m b.

(** What a state of knowledge says. *)

Record knows (K: know) (m: mem) (le: temp_env) : Prop := {
  kn_mode: mode_ok (rel K) m;
  kn_valid: forall x b o, In x (valid K) -> le!x = Some (Vptr b o) -> T b -> kept m0 m b;
  kn_sound: forall i x b' o b, In i (sound K) -> covers x i = true -> target_at sg vargs b' o ->
    ptr_at m b' b (Ptrofs.unsigned o + x) -> T b -> kept m0 m b;
  kn_spared: forall x, spared K = Some x -> (forall b o, le!x <> Some (Vptr b o)) ->
    forall b, T b -> kept m0 m b
}.

Lemma knows_all: forall K m le, (forall b, T b -> kept m0 m b) -> knows K m le.
Proof using. intros. constructor; intros; auto. intros b TB _; auto. Qed.

Lemma knows_whole: forall K m le, knows K m le -> rel K = Whole -> forall b, T b -> kept m0 m b.
Proof using. intros * KN W b TB. apply (kn_mode _ _ _ KN); auto. rewrite W. exact I. Qed.

Lemma knows_noted: forall l K m le, knows K m le -> knows (noted l K) m le.
Proof using. intros * [A B C D]. constructor; auto. Qed.

(** What the notes say. *)

Definition bare (m: mem) : Prop := forall b' b x, target sg vargs b' -> ptr_at m b' b x -> ~ T b.

Definition emptied (m: mem) : Prop := forall j b' o ty a, partner sg ps = Some j ->
  nth_error ps j = Some (Tpointer ty a) -> nth_error vargs j = Some (Vptr b' o) ->
  forall b x, Ptrofs.unsigned o <= x < Ptrofs.unsigned o + sizeof ge ty -> ptr_at m b' b x -> ~ T b.

Definition distinct (m: mem) : Prop := forall b' o i j x y b, target_at sg vargs b' o ->
  In i (own_slots sg ps ge) -> In j (own_slots sg ps ge) -> i <> j -> covers x i = true -> covers y j = true ->
  ptr_at m b' b (Ptrofs.unsigned o + x) -> ptr_at m b' b (Ptrofs.unsigned o + y) -> ~ T b.

Definition fresh_in (i: Z * Z) (m: mem) : Prop := forall b' o x b, target_at sg vargs b' o -> covers x i = true ->
  ptr_at m b' b (Ptrofs.unsigned o + x) -> ~ T b.

Definition fact_ok (c: fact) (m: mem) : Prop :=
  match c with
  | Bare => bare m
  | Emptied => emptied m
  | Split x => (forall b' ty b z, e!x = Some (b', ty) -> ptr_at m b' b z -> ~ T b) \/ bare m
  | Lasts _ | Ours _ => True
  | Distinct => distinct m
  | Fresh i => fresh_in i m
  end.

Definition lasts_ok (l: list fact) (le: temp_env) : Prop := forall x b o,
  le!x = Some (Vptr b o) -> T b -> (In (Lasts x) l -> ~ may_drop P sg vargs m0 b) /\ ~ In (Ours x) l.

Definition notes_ok (K: know) (m: mem) : Prop := forall c, In c (notes K) -> fact_ok c m.

Lemma notes_weaken: forall K K' m, kle K K' = true -> notes_ok K m -> notes_ok K' m.
Proof using. intros K1 K2 m L N1 c I. apply N1. eapply kle_notes; eauto. Qed.

(** The memory that a fact is about. *)

Definition about (c: fact) (b': block) : Prop :=
  match c with
  | Bare => target sg vargs b'
  | Emptied => exists j o, nth_error vargs j = Some (Vptr b' o)
  | Split x => target sg vargs b' \/ exists ty, e!x = Some (b', ty)
  | Lasts _ | Ours _ => False
  | Distinct | Fresh _ => target sg vargs b'
  end.

(** Whether it matters where in that memory. *)

Definition placed (c: fact) : bool := match c with Emptied | Distinct | Fresh _ => true | _ => false end.

Lemma fact_kept: forall c m m', fact_ok c m ->
  (forall b' b x, about c b' -> ptr_at m' b' b x -> T b ->
     ptr_in m b' b /\ (placed c = true -> ptr_at m b' b x)) -> fact_ok c m'.
Proof using.
  intros c m m' F H. destruct c; simpl in *.
7: { intros b' o x b TA C PT TB. pose proof (at_target _ _ _ _ TA) as TG. eapply F; eauto. eapply H; eauto. }
6: { intros b' o i j x y b TA I J NE C1 C2 P1 P2 TB. pose proof (at_target _ _ _ _ TA) as TG.
  eapply (F b' o i j x y b); eauto; eapply H; eauto. }
- intros b' b x TG PT TB. destruct (H _ _ _ TG PT TB) as [I _]. apply ptr_in_at in I. destruct I as (z & I). eapply F; eauto.
- intros j b' o ty a PJ NT NV b x R PT TB. destruct (H b' b x ltac:(eauto) PT TB) as [_ I].
  eapply F; eauto.
- destruct F as [F | F]; [left | right].
  + intros b' ty b z X PT TB. destruct (H b' b z ltac:(eauto) PT TB) as [I _]. apply ptr_in_at in I. destruct I as (z' & I). eapply F; eauto.
  + intros b' b z TG PT TB. destruct (H b' b z ltac:(auto) PT TB) as [I _]. apply ptr_in_at in I. destruct I as (z' & I). eapply F; eauto.
- exact I.
- exact I.
Qed.

Lemma mode_weaken: forall M M' m, mle M M' = true -> mode_ok M m -> mode_ok M' m.
Proof. intros M M' m L H b TB X. apply H; auto. destruct M, M'; simpl in *; auto; try discriminate; tauto. Qed.

Lemma knows_weaken: forall K K' m le, kle K K' = true -> knows K m le -> knows K' m le.
Proof.
  intros * L KN. apply kle_cases in L. destruct L as [L | (_ & L1 & L2 & L3 & L4)].
- apply knows_all. eapply knows_whole; eauto.
- destruct KN as [N1 N2 N3 N4]. constructor; eauto using mode_weaken.
Qed.

(** *** Valid pointers *)

Lemma target_at_one: forall b1 o1 b2 o2, target_at sg vargs b1 o1 -> target_at sg vargs b2 o2 -> b1 = b2 /\ o1 = o2.
Proof using. intros b1 o1 b2 o2 (n & A & B) (n' & C & D). split; congruence. Qed.

Lemma field_place: forall m le a loc ofs bf i ty, mem_ok m -> tmp_ok m le ->
  eval_lvalue ge e le m a loc ofs bf -> field sg ps vars temps ge a = Some (i, ty) ->
  bf = Full /\ exists o d, target_at sg vargs loc o /\ i = (d, d + sizeof ge (typeof a)) /\ Ptrofs.unsigned ofs = Ptrofs.unsigned o + d.
Proof.
  intros * MO TO LV FD. unfold field in FD. destruct (path ge a) as [[[q d] ex] | ] eqn:PA; [ | discriminate].
  destruct q as [ | | | | | | a1 ty1 | | | | | | | ]; try discriminate.
  destruct (cl false a1) eqn:CL; try discriminate.
  destruct (is_out sg j) eqn:W1; try discriminate. apply is_out_true in W1.
  destruct (nth_error _ j) as [[ | | | | ty' a' | | | | ] | ] eqn:NT; try discriminate.
  destruct (type_eq _ ty') as [E | ]; try discriminate. inv FD.
  destruct (path_eval ge e le m _ _ _ _ LV _ _ _ PA) as (-> & o0 & LR & OE). inv LR.
  match goal with X: eval_expr _ _ _ _ a1 _ |- _ =>
    destruct (proj1 (class_ok ge T P sg vargs m0 vars temps e VARS Nu fd WC FRESH APART PARTS m le MO TO) _ _ X _ _ eq_refl) as (_ & F) end.
  rewrite CL in F. simpl in F.
  destruct (co_target _ _ _ _ _ _ _ _ WC _ W1) as [Q | (b1 & o1 & targs & tres & cc & ty0 & a'' & N1 & _ & FT & N3 & H1 & _)];
    [exfalso; eapply Q; eauto | ].
  rewrite BODY in FT. inv FT. rewrite NT in N3. inv N3.
  rewrite F in N1. inv N1. split; auto. exists o1, d. split; [exists j; auto | ]. split; auto.
  assert (RO: root_ok ge (Ederef a1 ty0) = true) by (destruct (path_root _ _ _ _ _ PA) as [[X _] | [X _]]; exact X).
  unfold root_ok in RO. apply Z.leb_le in RO. apply OE. cbn [typeof] in RO |- *.
  destruct H1 as [-> | H1]; [rewrite Ptrofs.unsigned_zero; lia | exact H1].
Qed.

Lemma target_one: forall b1 b2, target sg vargs b1 -> target sg vargs b2 -> b1 = b2.
Proof using. intros b1 b2 (n & o & A & B) (n' & o' & C & D). congruence. Qed.

(** What an argument gives access to that the function does not release. *)

Definition steadfast (m: mem) : Prop := forall b, T b -> ~ may_drop P sg vargs m0 b -> kept m0 m b.

Lemma mem_steadfast: forall m, mem_ok m -> steadfast m.
Proof. intros m MO b TB ND x k q PE. eapply mo_frees; eauto. Qed.

Lemma untaken_borrowed: forall j, untaken sg j = true -> nth_error (sig_params sg) j = Some PBorrow.
Proof using. unfold untaken; intros j U. destruct (nth_error _ j) as [[] | ]; auto; discriminate. Qed.

Lemma untaken_safe: forall j b2 o2 b, untaken sg j = true -> nth_error vargs j = Some (Vptr b2 o2) ->
  b2 = b \/ (P b2 /\ ptr_in m0 b2 b) -> T b -> ~ may_drop P sg vargs m0 b.
Proof using DISJOINT.
  intros j b2 o2 b U N2 R2 TB (i & b1 & o1 & N1 & V1 & R1). pose proof (untaken_borrowed _ U) as BJ.
  refine (DISJOINT i j b1 o1 b2 o2 b _ N1 V1 R1 BJ N2 R2 TB).
  unfold untaken in U. rewrite BJ in U. rewrite forallb_forall in U. specialize (U i).
  rewrite N1 in U. apply Nat.ltb_lt, U, in_seq. assert (i < length (sig_params sg))%nat by (apply nth_error_Some; congruence). lia.
Qed.

(** What is read from memory that an argument points to, and which the function may only use, was already there when
  the call began, also if the function has changed the variable for its result. *)

Lemma was_there: forall m k b1 o b, mem_ok m -> separate sg = true -> nth_error vargs k = Some (Vptr b1 o) ->
  ptr_in m b1 b -> T b -> P b1 /\ ptr_in m0 b1 b.
Proof.
  intros m k b1 o b MO SE NA I TB.
  assert (NO: ~ own_var e b1) by (intros L; eapply FRESH; [exact L | ]; eapply co_args; eauto).
  assert (I0: ptr_in m0 b1 b).
  { destruct (mo_outside _ _ _ _ _ _ _ _ _ _ MO _ _ I TB NO) as [O | [TG IS]]; auto.
    assert (PB: P b1) by (eapply target_private; eauto). destruct IS as (j & b2 & o2 & CF & N2 & R). destruct TG as (n & o1 & SO & N1).
    assert (j = n).
    { unfold separate in SE. rewrite SO in SE. apply andb_true_iff in SE. destruct SE as [S1 S2].
      destruct (comes_from_cases _ _ CF) as [C | (_ & md & M & _)].
      - rewrite C in S2. apply Nat.eqb_eq; auto.
      - rewrite forallb_forall in S1. specialize (S1 j). rewrite CF in S1. apply Nat.eqb_eq, S1, in_seq.
        assert (j < length (sig_params sg))%nat by (apply nth_error_Some; congruence). lia. }
    subst j. rewrite N1 in N2. inv N2. destruct R as [-> | [_ R]]; auto.
    exfalso. destruct (co_tracked _ _ _ _ _ _ _ _ WC _ TB). auto. }
  split; auto. eapply co_memory; eauto.
Qed.

Lemma from_lent_safe: forall m le a b1 o b, mem_ok m -> tmp_ok m le -> from_lent sg vars temps a = true ->
  fit (cl true a) b1 o -> ptr_in m b1 b -> T b -> ~ may_drop P sg vargs m0 b.
Proof.
  intros * MO TO L F I TB. unfold from_lent in L. apply andb_true_iff in L. destruct L as [SE L].
  assert (X: exists k o', nth_error vargs k = Some (Vptr b1 o') /\ untaken sg k = true).
  { destruct (cl true a); try discriminate; simpl in F; [eauto | destruct F; eauto]. }
  destruct X as (k & o' & NA & U). eapply untaken_safe; eauto. right. eapply was_there; eauto.
Qed.

Theorem lasts_ok_expr: forall l m le, mem_ok m -> tmp_ok m le -> lasts_ok l le ->
  (forall a v, eval_expr ge e le m a v -> forall b o, v = Vptr b o -> lasts sg vars temps l false a = true -> T b ->
     ~ may_drop P sg vargs m0 b)
  /\ (forall a b o bf, eval_lvalue ge e le m a b o bf -> lasts sg vars temps l true a = true -> T b ->
     ~ may_drop P sg vargs m0 b).
Proof.
  intros l m le MO TO LK.
  pose proof (class_ok ge T P sg vargs m0 vars temps e VARS Nu fd WC FRESH APART PARTS m le MO TO) as [_ CL].
  apply eval_expr_lvalue_ind; intros; try discriminate;
  match goal with X: lasts _ _ _ _ _ _ = true |- _ => rename X into L end; cbn [lasts orb] in L; try discriminate.
- (* temporary *) subst. eapply LK; [eassumption | assumption | apply has_true; exact L].
- (* address *) match goal with X: Vptr _ _ = Vptr _ _ |- _ => inv X end; eauto.
- (* binary *)
  subst. match goal with X: sem_binary_operation _ _ _ _ _ _ _ = _ |- _ => rename X into SB end.
  apply or_introl with (B := any_answer op (typeof a1) (typeof a2) v1 v2 (Vptr b o)) in SB.
  apply (summed_ptr (lasts sg vars temps l false a1) (lasts sg vars temps l false a2)
    (lasts sg vars temps l false a1 && lasts sg vars temps l false a2) false) in SB.
  destruct SB as [((o1 & ->) & [SB | SB]) | ((o2 & ->) & [SB | SB])]; rewrite SB in L; try (apply andb_true_iff in L; destruct L); eauto.
- (* cast *) subst. match goal with X: sem_cast _ _ _ _ = _ |- _ => apply cast_ptr in X; subst end. eauto.
- (* l-value *)
  match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => rename X into LV end.
  assert (REF: loads (typeof a) = false -> lasts sg vars temps l true a = true).
  { clear - L LV. inv LV; intros LD; cbn [typeof lasts] in L, LD |- *; try discriminate; rewrite LD in L; exact L. }
  assert (LOAD: loads (typeof a) = true -> from_lent sg vars temps a = true).
  { clear - L LV. inv LV; intros LD; cbn [typeof lasts] in L, LD |- *; try discriminate; rewrite LD in L; exact L. }
  match goal with X: deref_loc _ _ _ _ _ _ |- _ => rename X into DL end.
  destruct (CL _ _ _ _ LV) as [_ F].
  unfold loads in REF, LOAD. inv DL; try (match goal with X: access_mode _ = _ |- _ => rewrite X in REF, LOAD end); auto.
  + match goal with X: Mem.loadv _ _ _ = _ |- _ => rename X into LD end.
    eapply from_lent_safe; eauto. apply ptr_in_at. eexists. eapply load_at; exact LD.
  + match goal with X: Vptr _ _ = Vptr _ _ |- _ => inv X end. auto.
  + match goal with X: Vptr _ _ = Vptr _ _ |- _ => inv X end. auto.
  + match goal with X: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv X end.
- (* an answer *)
  subst. match goal with X: any_answer _ _ _ _ _ _ |- _ => rename X into SB end.
  apply or_intror with (A := sem_binary_operation ge op v1 (typeof a1) v2 (typeof a2) m = Some (Vptr b o)) in SB.
  apply (summed_ptr (lasts sg vars temps l false a1) (lasts sg vars temps l false a2)
    (lasts sg vars temps l false a1 && lasts sg vars temps l false a2) false) in SB.
  destruct SB as [((o1 & ->) & [SB | SB]) | ((o2 & ->) & [SB | SB])]; rewrite SB in L; try (apply andb_true_iff in L; destruct L); eauto.
- (* from outside *) exfalso. match goal with X: forall b o, v = Vptr b o -> _, Y: v = Vptr _ _ |- _ => destruct (X _ _ Y) as (id & G) end.
  destruct (co_globals _ _ _ _ _ _ _ _ WC _ _ G) as (_ & NT & _). contradiction.
- eauto.
- eauto.
- eauto.
Qed.

(** What the function stored in the variable for the result itself is not tracked. *)

Theorem mine_ok: forall Q m le, mem_ok m -> tmp_ok m le -> notes_ok Q m -> lasts_ok (notes Q) le ->
  (forall a v, eval_expr ge e le m a v -> forall b o, v = Vptr b o -> mine sg ps vars temps ge (notes Q) false a = true -> ~ T b)
  /\ (forall a b o bf, eval_lvalue ge e le m a b o bf -> mine sg ps vars temps ge (notes Q) true a = true -> ~ T b).
Proof.
  intros Q m le MO TO NK LK.
  pose proof (class_ok ge T P sg vargs m0 vars temps e VARS Nu fd WC FRESH APART PARTS m le MO TO) as [CE CL].
  pose (more := fun lv a => match a with
    | Etempvar x _ => has (notes Q) (Ours x)
    | Ederef b ty | Efield b _ ty => if lv || negb (loads ty) then mine sg ps vars temps ge (notes Q) false b else stored_fresh sg ps vars temps ge (notes Q) a
    | Eaddrof b _ => mine sg ps vars temps ge (notes Q) true b
    | Ecast b _ => mine sg ps vars temps ge (notes Q) false b
    | Ebinop op b c _ => summed op (typeof b) (typeof c) (mine sg ps vars temps ge (notes Q) false b) (mine sg ps vars temps ge (notes Q) false c)
                           (mine sg ps vars temps ge (notes Q) false b && mine sg ps vars temps ge (notes Q) false c) false
    | _ => false end).
  assert (CASES: forall lv a, mine sg ps vars temps ge (notes Q) lv a = true -> cle (cl lv a) Clean = true \/ more lv a = true).
  { intros lv a L. rewrite <- orb_true_iff. destruct a; exact L. }
  assert (X: (forall a v, eval_expr ge e le m a v -> eval_expr ge e le m a v /\
        forall b o, v = Vptr b o -> mine sg ps vars temps ge (notes Q) false a = true -> ~ T b)
    /\ (forall a b o bf, eval_lvalue ge e le m a b o bf -> eval_lvalue ge e le m a b o bf /\
        (mine sg ps vars temps ge (notes Q) true a = true -> ~ T b))).
  2: { destruct X as [X Y]. split; intros; [eapply X | eapply Y]; eauto. }
  assert (V: forall a v b o, eval_expr ge e le m a v -> v = Vptr b o -> mine sg ps vars temps ge (notes Q) false a = true ->
    (more false a = true -> ~ T b) -> ~ T b).
  { intros a v b o EV -> L R. apply CASES in L. destruct L as [L | L]; auto.
    destruct (CE _ _ EV _ _ eq_refl) as [_ F]. apply (cle_fits _ _ _ _ _ _ _ _ _ _ L) in F. simpl in F. tauto. }
  assert (W: forall a b o bf, eval_lvalue ge e le m a b o bf -> mine sg ps vars temps ge (notes Q) true a = true ->
    (more true a = true -> ~ T b) -> ~ T b).
  { intros a b o bf EV L R. apply CASES in L. destruct L as [L | L]; auto.
    destruct (CL _ _ _ _ EV) as [_ F]. apply (cle_fits _ _ _ _ _ _ _ _ _ _ L) in F. simpl in F. tauto. }
  apply eval_expr_lvalue_ind; intros;
  repeat match goal with X: _ /\ _ |- _ => destruct X end;
  match goal with |- ?G /\ _ => assert (EV: G) by (econstructor; eauto) end; (split; [exact EV | ]);
  intros; try discriminate;
  match goal with
  | L: mine _ _ _ _ _ _ false ?a = true |- _ => refine (V a _ _ _ EV ltac:(first [eassumption | reflexivity]) L _)
  | L: mine _ _ _ _ _ _ true ?a = true |- _ => refine (W a _ _ _ EV L _) end;
  let R := fresh "L" in intros R; cbn [more orb andb] in R;
  try discriminate.
- (* temporary *) subst. intros TB. eapply LK; [eassumption | exact TB | apply has_true; eassumption].
- (* address *) match goal with X: Vptr _ _ = Vptr _ _ |- _ => inv X end; eauto.
- (* binary *)
  subst. match goal with X: sem_binary_operation _ _ _ _ _ _ _ = _ |- _ => rename X into SB end.
  apply or_introl with (B := any_answer op (typeof a1) (typeof a2) v1 v2 (Vptr b o)) in SB. unfold more in *.
  eapply summed_ptr in SB.
  destruct SB as [((o1 & ->) & [SB | SB]) | ((o2 & ->) & [SB | SB])]; rewrite SB in L; try (apply andb_true_iff in L; destruct L); eauto.
- (* cast *) subst. match goal with X: sem_cast _ _ _ _ = _ |- _ => apply cast_ptr in X; subst end. eauto.
- (* l-value *)
  assert (REF: loads (typeof a) = false -> mine sg ps vars temps ge (notes Q) true a = true).
  { match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => clear - L X; inv X end; intros LD; unfold more in L;
    cbn [typeof] in L, LD; try discriminate; rewrite LD in L; cbn [negb orb andb] in L; cbn [mine orb andb]; rewrite L; apply orb_true_r. }
  match goal with X: deref_loc _ _ _ _ _ _ |- _ => rename X into DL end.
  unfold loads in REF. inv DL; try (match goal with X: access_mode _ = _ |- _ => rewrite X in REF end); auto.
  + match goal with X: Mem.loadv _ _ _ = _, Y: access_mode _ = _ |- _ => rename X into LV; rename Y into AM end.
    assert (FA: stored_fresh sg ps vars temps ge (notes Q) a = true).
    { match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => clear - X L AM; inv X end; unfold more in L;
      cbn [typeof] in L, AM; try discriminate; unfold loads in L; rewrite AM in L; exact L. }
    unfold stored_fresh in FA. destruct (field sg ps vars temps ge a) as [[i1 t1] | ] eqn:FD; [ | discriminate].
    match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => destruct (field_place _ _ _ _ _ _ _ _ MO TO X FD) as (_ & o1 & d1 & TG & -> & OE) end.
    apply load_at in LV. apply orb_true_iff in FA. destruct FA as [FA | FA]; apply has_true, NK in FA.
    { eapply FA; [eapply at_target; exact TG | exact LV]. }
    rewrite OE in LV. eapply FA; [exact TG | | exact LV].
    unfold covers. cbn [fst snd]. rewrite <- (by_value_size ge _ _ AM). pose proof (size_chunk_pos chunk).
    apply andb_true_iff. rewrite Z.leb_le, Z.ltb_lt. lia.
  + match goal with X: Vptr _ _ = Vptr _ _ |- _ => inv X end. auto.
  + match goal with X: Vptr _ _ = Vptr _ _ |- _ => inv X end. auto.
  + match goal with X: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv X end.
- (* an answer *)
  subst. match goal with X: any_answer _ _ _ _ _ _ |- _ => rename X into SB end.
  apply or_intror with (A := sem_binary_operation ge op v1 (typeof a1) v2 (typeof a2) m = Some (Vptr b o)) in SB. unfold more in *.
  eapply summed_ptr in SB.
  destruct SB as [((o1 & ->) & [SB | SB]) | ((o2 & ->) & [SB | SB])]; rewrite SB in L; try (apply andb_true_iff in L; destruct L); eauto.
- (* from outside *) match goal with X: forall b o, v = Vptr b o -> _, Y: v = Vptr _ _ |- _ => destruct (X _ _ Y) as (id & G) end.
  destruct (co_globals _ _ _ _ _ _ _ _ WC _ _ G) as (_ & NT & _). exact NT.
- eauto.
- eauto.
- eauto.
Qed.

Section VALID.

Variables (Q: know) (m: mem) (le: temp_env).
Hypothesis MO: mem_ok m.
Hypothesis TO: tmp_ok m le.
Hypothesis KN: knows Q m le.
Hypothesis LK: lasts_ok (notes Q) le.

Local Notation live := (alive sg ps vars temps ge Q).

Lemma alive_clean: forall lv a b o, cle (cl lv a) Clean = true -> fit (cl lv a) b o -> T b -> kept m0 m b.
Proof. intros * C F TB. apply (cle_fits _ _ _ _ _ _ _ _ _ _ C) in F. simpl in F. tauto. Qed.

Definition rest (lv: bool) (a: expr) : bool :=
  match a with
  | Etempvar x _ => id_in (valid Q) x || has (notes Q) (Lasts x)
  | Ederef b ty | Efield b _ ty =>
      if lv || negb (loads ty) then live false b
      else match field sg ps vars temps ge a with Some (i, _) => range_in (sound Q) i | None => false end
  | Eaddrof b _ => live true b
  | Ecast b _ => live false b
  | Ebinop op b c _ => summed op (typeof b) (typeof c) (live false b) (live false c) (live false b && live false c) false
  | _ => false
  end.

Lemma alive_cases: forall lv a, live lv a = true ->
  cle (cl lv a) Clean = true \/ lasts sg vars temps (notes Q) lv a = true \/ rest lv a = true.
Proof using.
  intros lv a L. rewrite <- !orb_true_iff, orb_assoc.
  replace (cle (cl lv a) Clean || lasts sg vars temps (notes Q) lv a || rest lv a) with (live lv a) by (destruct a; reflexivity). exact L.
Qed.

Theorem alive_ok:
  (forall a v, eval_expr ge e le m a v -> forall b o, v = Vptr b o -> live false a = true -> T b -> kept m0 m b)
  /\ (forall a b o bf, eval_lvalue ge e le m a b o bf -> live true a = true -> T b -> kept m0 m b).
Proof.
  pose proof (class_ok ge T P sg vargs m0 vars temps e VARS Nu fd WC FRESH APART PARTS m le MO TO) as [CE CL].
  pose proof (lasts_ok_expr (notes Q) m le MO TO LK) as [SE SL].
  assert (X: (forall a v, eval_expr ge e le m a v -> eval_expr ge e le m a v /\
        forall b o, v = Vptr b o -> live false a = true -> T b -> kept m0 m b)
    /\ (forall a b o bf, eval_lvalue ge e le m a b o bf -> eval_lvalue ge e le m a b o bf /\
        (live true a = true -> T b -> kept m0 m b))).
  2: { destruct X as [X Y]. split; intros; [eapply X | eapply Y]; eauto. }
  assert (V: forall a v b o, eval_expr ge e le m a v -> v = Vptr b o -> live false a = true -> T b ->
    (rest false a = true -> kept m0 m b) -> kept m0 m b).
  { intros a v b o EV -> L TB R. apply alive_cases in L. destruct L as [L | [L | L]]; auto.
    2: { apply mem_steadfast; auto. eapply SE; eauto. }
    destruct (CE _ _ EV _ _ eq_refl). eapply alive_clean; eauto. }
  assert (W: forall a b o bf, eval_lvalue ge e le m a b o bf -> live true a = true -> T b ->
    (rest true a = true -> kept m0 m b) -> kept m0 m b).
  { intros a b o bf EV L TB R. apply alive_cases in L. destruct L as [L | [L | L]]; auto.
    2: { apply mem_steadfast; auto. eapply SL; eauto. }
    destruct (CL _ _ _ _ EV). eapply alive_clean; eauto. }
  apply eval_expr_lvalue_ind; intros;
  repeat match goal with X: _ /\ _ |- _ => destruct X end;
  match goal with |- ?G /\ _ => assert (EV: G) by (econstructor; eauto) end; (split; [exact EV | ]);
  intros; try discriminate;
  match goal with
  | L: alive _ _ _ _ _ _ false ?a = true |- _ => refine (V a _ _ _ EV ltac:(first [eassumption | reflexivity]) L ltac:(assumption) _)
  | L: alive _ _ _ _ _ _ true ?a = true |- _ => refine (W a _ _ _ EV L ltac:(assumption) _) end;
  let R := fresh "L" in intros R; cbn [rest orb andb] in R;
  try discriminate.
- (* temporary *) subst. apply orb_true_iff in L. destruct L as [L | L].
  + eapply kn_valid; [exact KN | apply id_in_true; exact L | eassumption | assumption].
  + intros x k q PE. eapply mo_frees; [exact MO | assumption | | exact PE]. eapply LK; [eassumption | assumption | apply has_true; exact L].
- (* address *) match goal with X: Vptr _ _ = Vptr _ _ |- _ => inv X end; eauto.
- (* binary *)
  subst. match goal with X: sem_binary_operation _ _ _ _ _ _ _ = _ |- _ => rename X into SB end.
  apply or_introl with (B := any_answer op (typeof a1) (typeof a2) v1 v2 (Vptr b o)) in SB.
  apply (summed_ptr (live false a1) (live false a2) (live false a1 && live false a2) false) in SB.
  destruct SB as [((o1 & ->) & [SB | SB]) | ((o2 & ->) & [SB | SB])]; rewrite SB in L; try (apply andb_true_iff in L; destruct L); eauto.
- (* cast *) subst. match goal with X: sem_cast _ _ _ _ = _ |- _ => apply cast_ptr in X; subst end. eauto.
- (* l-value *)
  assert (REF: loads (typeof a) = false -> live true a = true).
  { match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => clear - L X; inv X end; intros LD;
    cbn [typeof rest] in L, LD; try discriminate; rewrite LD in L; cbn [negb orb andb] in L; cbn [alive orb andb]; rewrite L; apply orb_true_r. }
  match goal with X: deref_loc _ _ _ _ _ _ |- _ => rename X into DL end.
  unfold loads in REF. inv DL; try (match goal with X: access_mode _ = _ |- _ => rewrite X in REF end); auto.
  + match goal with X: Mem.loadv _ _ _ = _, Y: access_mode _ = _ |- _ => rename X into LV; rename Y into AM end.
    assert (FA: exists i1 t1, field sg ps vars temps ge a = Some (i1, t1) /\ range_in (sound Q) i1 = true).
    { match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => clear - X L AM; inv X end;
      cbn [typeof rest] in L, AM; try discriminate; unfold loads in L; rewrite AM in L; cbn [negb orb andb] in L;
      try discriminate;
      match type of L with match ?x with _ => _ end = true => destruct x as [[i1 t1] | ] eqn:FD; [eauto | discriminate] end. }
    destruct FA as (i1 & t1 & FD & L').
    match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => destruct (field_place _ _ _ _ _ _ _ _ MO TO X FD) as (_ & o1 & d1 & TG & -> & OE) end.
    eapply kn_sound; [exact KN | apply range_in_true; exact L' | | exact TG | rewrite <- OE; eapply load_at; exact LV | auto].
    unfold covers. cbn [fst snd]. rewrite <- (by_value_size ge _ _ AM). pose proof (size_chunk_pos chunk).
    apply andb_true_iff. rewrite Z.leb_le, Z.ltb_lt. lia.
  + match goal with X: Vptr _ _ = Vptr _ _ |- _ => inv X end. auto.
  + match goal with X: Vptr _ _ = Vptr _ _ |- _ => inv X end. auto.
  + match goal with X: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv X end.
- (* an answer *)
  subst. match goal with X: any_answer _ _ _ _ _ _ |- _ => rename X into SB end.
  apply or_intror with (A := sem_binary_operation ge op v1 (typeof a1) v2 (typeof a2) m = Some (Vptr b o)) in SB.
  apply (summed_ptr (live false a1) (live false a2) (live false a1 && live false a2) false) in SB.
  destruct SB as [((o1 & ->) & [SB | SB]) | ((o2 & ->) & [SB | SB])]; rewrite SB in L; try (apply andb_true_iff in L; destruct L); eauto.
- (* from outside *) match goal with X: fits_type _ _ |- _ => rewrite (fits_loads _ _ X) in L; cbn [negb] in L; cbv iota in L end.
  destruct (field sg ps vars temps ge _) as [[i1 t1] | ] eqn:FD; [ | discriminate L]. exfalso. clear - FD. unfold field in FD.
  cbn [path] in FD. destruct (root_ok ge _); [ | discriminate FD]. cbn in FD. discriminate FD.
- eauto.
- eauto.
- eauto.
Qed.

End VALID.

Lemma usable_true: forall j, usable sg j = true ->
  exists md, nth_error (sig_params sg) j = Some md /\ md <> PIgnore.
Proof using.
  unfold usable; intros j U. destruct (nth_error _ j) as [[] | ]; try discriminate;
  eexists; split; try reflexivity; discriminate.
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
      apply comes_from_cases in S. destruct S as [S | (S & md & MD' & HO)].
      + rewrite S in A. apply usable_true in A. destruct A as (md & A & B). exists j, md, b1, o; auto.
      + exists j, md, b1, o. repeat (split; auto). intros ->. discriminate.
    - apply drop_lent, inner_drop; auto.
    - apply drop_lent; auto.
    - apply AL; auto. }
  destruct X as [-> X]. split; auto; apply MD; simpl; auto.
Qed.

Lemma access_fine: forall M c m b o, access_ok sg M c = true -> mode_ok M m -> steadfast m ->
  fit c b o -> T b -> fine m b.
Proof.
  intros M c m b o A MD SD F TB. destruct (co_tracked _ _ _ _ _ _ _ _ WC _ TB) as [VB NP].
  assert (ARG: forall j o', nth_error vargs j = Some (Vptr b o') ->
    access_ok sg M (At j) = true -> fine m b).
  { intros j o' NA A'. simpl in A'. rewrite !orb_true_iff in A'. destruct A' as [[A' | A'] | A'].
    2: { split. { exists j, PBorrow, b, o'. split; [apply untaken_borrowed; auto | ]. split; [discriminate | auto]. }
         apply SD; auto. eapply untaken_safe; eauto. }
    { exfalso. eapply target_untracked; [exact WC | | exact TB]. unfold is_out in A'.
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
- destruct M; try discriminate. simpl in A. apply andb_true_iff in A. destruct A as [A1 A2].
  split; [ | apply MD; simpl; auto]. destruct F as [(o' & F) | (_ & _ & F)].
  + destruct (usable_true _ A1) as (md & U1 & U2). exists j, md, b, o'; auto.
  + pose proof (F TB) as F'. eapply (flat_access Whole Source m0); [exact A2 | reflexivity | | simpl; auto | exact TB].
    intros b1 _ _ x k q PE; exact PE.
- destruct M; try discriminate. simpl in A. apply andb_true_iff in A. destruct A as [A1 A2].
  split; [ | apply MD; simpl; auto]. destruct F as [(o' & F) | (_ & _ & F)].
  + destruct (usable_true _ A1) as (md & U1 & U2). exists j, md, b, o'; auto.
  + destruct (F TB) as [F' | F']; auto. eapply (flat_access Whole Source m0); [exact A2 | reflexivity | | simpl; auto | exact TB].
    intros b1 _ _ x k q PE; exact PE.
- exfalso. destruct F as (ty & F). eapply FRESH; eauto. exists x, ty; auto.
Qed.

Lemma allowed_fine: forall Q m le lv a b o, mem_ok m -> tmp_ok m le -> knows Q m le ->
  allowed sg ps vars temps ge Q lv a = true -> fit (cl lv a) b o ->
  (alive sg ps vars temps ge Q lv a = true -> T b -> kept m0 m b) -> (mine sg ps vars temps ge (notes Q) lv a = true -> ~ T b) -> T b -> fine m b.
Proof.
  unfold allowed; intros * MO TO KN A F AL MI TB. rewrite !orb_true_iff in A. destruct A as [[A | A] | A]; [ | | exfalso; apply MI; auto].
- eapply access_fine; eauto using mem_steadfast. apply KN.
- apply andb_true_iff in A. destruct A as [A1 A2]. split; auto.
  assert (X: fine m0 b). { eapply access_fine; [exact A1 | | | exact F | exact TB]; intros b1 _ _ x k q PE; exact PE. }
  apply X.
Qed.

(** Every access of a statement that passes. *)

Lemma statement_fine: forall s M r k le m b,
  mem_ok m -> tmp_ok m le -> knows M m le -> notes_ok M m -> lasts_ok (notes M) le -> flw s M = Some r ->
  accesses ge (State f s k e le m) b -> T b -> fine m b.
Proof.
  intros * MO TO MD NK LK FL AC TB. pose proof (mine_ok M m le MO TO NK LK) as [ME MR].
  pose proof (class_ok ge T P sg vargs m0 vars temps e VARS Nu fd WC FRESH APART PARTS m le MO TO) as [CE CL].
  pose proof (alive_ok M m le MO TO MD LK) as [AE AL].
  assert (RD: forall lv a a' o bf, reads_ok sg ps vars temps ge M lv a = true -> In a' (loaded lv a) ->
    eval_lvalue ge e le m a' b o bf -> fine m b).
  { intros * R I EV. unfold reads_ok in R. rewrite forallb_forall in R.
    eapply allowed_fine; eauto. apply (CL _ _ _ _ EV). }
  inv AC.
- match goal with X: In _ (values_of _) |- _ => rename X into IA end.
  destruct s; simpl in IA; try contradiction; cbn [flow] in FL; try discriminate.
  + destruct IA as [<- | []].
    match type of FL with (if ?c then _ else _) = _ => destruct c eqn:C; [ | discriminate] end.
    rewrite !andb_true_iff in C. eapply RD; eauto. tauto.
  + destruct IA as [<- | []]. destruct (reads_ok _ _ _ _ _ _ _ _) eqn:C; [ | discriminate]. eauto.
  + destruct (callees e0); [ | discriminate].
    match type of FL with (if ?c then _ else _) = _ => destruct c eqn:C; [ | discriminate] end.
    rewrite !andb_true_iff in C. destruct C as [[C _] _].
    rewrite forallb_forall in C. eapply RD; eauto.
  + destruct IA as [<- | []]. destruct (reads_ok _ _ _ _ _ _ _ _) eqn:C; [ | discriminate]. eauto.
  + destruct o0; simpl in IA; [ | contradiction]. destruct IA as [<- | []].
    destruct (reads_ok _ _ _ _ _ _ _ _) eqn:C; [ | discriminate]. eauto.
  + destruct IA as [<- | []]. destruct (reads_ok _ _ _ _ _ _ _ _) eqn:C; [ | discriminate]. eauto.
- cbn [flow] in FL. match type of FL with (if ?c then _ else _) = _ => destruct c eqn:C; [ | discriminate] end.
  rewrite !andb_true_iff in C. eapply RD; eauto. tauto.
- cbn [flow] in FL. match type of FL with (if ?c then _ else _) = _ => destruct c eqn:C; [ | discriminate] end.
  rewrite !andb_true_iff in C. eapply allowed_fine; [exact MO | exact TO | exact MD | apply C | eapply CL; eauto | intros; eapply AL; eauto | eapply MR; eauto | auto].
- cbn [flow] in FL. match type of FL with (if ?c then _ else _) = _ => destruct c eqn:C; [ | discriminate] end.
  rewrite !andb_true_iff in C. destruct C as [_ C].
  match goal with X: copied _ = true |- _ => rewrite X in C end. simpl in C.
  match goal with X: sem_cast _ _ _ _ = _ |- _ => apply cast_ptr in X; subst end.
  eapply allowed_fine; [exact MO | exact TO | exact MD | exact C | eapply CE; eauto | intros; eapply AE; eauto | eapply ME; eauto | auto].
Qed.

(** *** Pointers in the variables of others

  A variable that this function was not given to use gets no pointers to tracked memory. *)

Definition idle (b': block) : Prop :=
  forall j o, nth_error vargs j = Some (Vptr b' o) -> nth_error (sig_params sg) j = Some PIgnore.

Definition still (m: mem) : Prop := forall b' b x, P b' -> ~ target sg vargs b' -> idle b' ->
  ptr_at m b' b x -> T b -> ptr_at m0 b' b x.

Lemma not_own: forall b, P b -> ~ own_var e b.
Proof using WC FRESH. intros b PB O. eapply FRESH; eauto. eapply co_private; eauto. Qed.

Lemma still_assign: forall m le a1 a2 loc ofs bf v2 v m',
  mem_ok m -> tmp_ok m le -> still m ->
  eval_lvalue ge e le m a1 loc ofs bf -> eval_expr ge e le m a2 v2 ->
  sem_cast v2 (typeof a2) (typeof a1) m = Some v ->
  assign_loc ge (typeof a1) m loc ofs bf v m' ->
  store_ok sg vars (cl true a1) (stored sg ps vars temps (typeof a1) a2) = true -> still m'.
Proof.
  intros * MO TO ST LV EV CV AL SO b' b x PB NT ID PT TB.
  destruct (assign_at _ _ _ _ _ _ _ _ AL _ _ _ PT) as [[O _] | [-> B]]; [eapply ST; eauto | exfalso].
  edestruct stored_ok as (_ & o & F); [exact VARS | exact WC | exact FRESH | exact APART | exact PARTS | exact BODY | exact MO | exact TO | exact EV | exact CV | exact B | ].
  edestruct store_fits as (_ & _ & X); [exact SO | | exact F | ].
  { eapply (class_ok ge T P sg vargs m0 vars temps e VARS Nu fd WC FRESH APART PARTS m le MO TO); eauto. }
  destruct (X TB) as [(y & ty & d & EY & _) | [TG _]]; [ | contradiction].
  eapply not_own; eauto. exists y, ty; auto.
Qed.

(** *** Tests, and assignments *)

Lemma lasts_set: forall Q le m id a v, notes_ok Q m -> lasts_ok (notes Q) le -> eval_expr ge e le m a v ->
  mem_ok m -> tmp_ok m le -> lasts_ok (notes_set sg ps vars temps ge id a (notes Q)) (PTree.set id v le).
Proof.
  intros * NK LK EV MO TO x b o X TB. unfold notes_set. destruct (Pos.eq_dec x id) as [-> | NE].
- rewrite PTree.gss in X. inv X. split.
  + intros I. rewrite !in_app_iff in I. destruct I as [I | [I | I]].
    * destruct (lasts _ _ _ _ false a) eqn:L; [ | contradiction]. eapply (proj1 (lasts_ok_expr (notes Q) m le MO TO LK)); eauto.
    * destruct (_ && _); [destruct I as [I | []]; discriminate | contradiction].
    * apply filter_In in I. destruct I as [_ I]. rewrite Pos.eqb_refl in I. discriminate.
  + intros I. rewrite !in_app_iff in I. destruct I as [I | [I | I]].
    * destruct (lasts _ _ _ _ false a); [destruct I as [I | []]; discriminate | contradiction].
    * destruct (_ && _) eqn:L; [ | contradiction]. apply andb_true_iff in L. destruct L as [L _].
      eapply (proj1 (mine_ok Q m le MO TO NK LK)); eauto.
    * apply filter_In in I. destruct I as [_ I]. rewrite Pos.eqb_refl in I. discriminate.
- rewrite PTree.gso in X by auto. destruct (LK _ _ _ X TB) as [L1 L2].
  split; intros I; [apply L1 | apply L2]; rewrite !in_app_iff in I; (destruct I as [I | [I | I]]; [ | | apply filter_In in I; tauto]); exfalso.
  1,3: destruct (lasts _ _ _ _ false a); [destruct I as [I | []]; inv I; congruence | contradiction].
  all: destruct (_ && _); [destruct I as [I | []]; inv I; congruence | contradiction].
Qed.

Lemma knows_test: forall Q m le a v x, knows Q m le ->
  eval_expr ge e le m a v -> bool_val v (typeof a) m = Some x -> knows (after_test x a Q) m le.
Proof using.
  unfold after_test; intros * KN EV BV. destruct (Leaks.null_if x a) as [y | ] eqn:NL; auto.
  destruct (spared Q) as [z | ] eqn:SP; auto. destruct (Pos.eqb_spec y z); auto. subst z.
  apply knows_noted, knows_all. apply (kn_spared _ _ _ KN _ SP). intros b o.
  eapply Leaks.null_if_absent; eauto.
Qed.

Lemma knows_set: forall Q m le id a v, mem_ok m -> tmp_ok m le -> knows Q m le -> lasts_ok (notes Q) le ->
  eval_expr ge e le m a v -> knows (after_set sg ps vars temps ge id a Q) m (PTree.set id v le).
Proof.
  intros * MO TO KN LK EV.
  assert (OLD: forall x b o, In x (filter (fun x => negb (Pos.eqb x id)) (valid Q)) ->
    (PTree.set id v le)!x = Some (Vptr b o) -> T b -> kept m0 m b).
  { intros x b o I X. apply filter_In in I. destruct I as [I NE]. apply negb_true_iff, Pos.eqb_neq in NE.
    rewrite PTree.gso in X by auto. eapply kn_valid; eauto. }
  constructor; cbn [rel valid sound spared notes after_set].
- apply KN.
- intros x b o I X TB. destruct (alive _ _ _ _ _ _ false a) eqn:A; [ | eapply OLD; eauto].
  destruct I as [<- | I]; [ | eapply OLD; eauto]. rewrite PTree.gss in X. inv X.
  eapply (proj1 (alive_ok Q m le MO TO KN LK)); eauto.
- apply KN.
- intros x E NP. unfold after_set in E. cbn [spared] in E. destruct (spared Q) as [y | ] eqn:SP; [ | discriminate].
  assert (OTHER: x <> id -> y = x -> forall b, T b -> kept m0 m b).
  { intros NE ->. apply (kn_spared _ _ _ KN _ SP). intros b o Y. apply (NP b o). rewrite PTree.gso; auto. }
  destruct (Leaks.exact a) as [z | ] eqn:EX.
  + destruct (Pos.eqb_spec y z).
    * inv E. apply (kn_spared _ _ _ KN _ SP). intros b o Y. apply (NP b o). rewrite PTree.gss. f_equal.
      eapply Leaks.exact_value; eauto.
    * destruct (Pos.eqb_spec y id); inv E. apply OTHER; auto.
  + destruct (Pos.eqb_spec y id); inv E. apply OTHER; auto.
Qed.

Lemma knows_assign: forall Q m le a1 a2 loc ofs bf v2 v m',
  mem_ok m -> tmp_ok m le -> knows Q m le -> notes_ok Q m -> lasts_ok (notes Q) le ->
  eval_lvalue ge e le m a1 loc ofs bf -> eval_expr ge e le m a2 v2 ->
  sem_cast v2 (typeof a2) (typeof a1) m = Some v ->
  assign_loc ge (typeof a1) m loc ofs bf v m' ->
  store_ok sg vars (cl true a1) (stored sg ps vars temps (typeof a1) a2) = true ->
  knows (after_assign sg ps vars temps ge a1 a2 Q) m' le.
Proof.
  intros * MO TO KN NK LK LV EV CV AL SO.
  assert (PE: forall b, kept m0 m b -> kept m0 m' b).
  { intros b X x k q Y. eapply assign_perm; eauto. }
  assert (GOOD: forall b, negb (copied (typeof a1)) && (alive sg ps vars temps ge Q false a2 || mine sg ps vars temps ge (notes Q) false a2) = true ->
    brings ge m (typeof a1) v b -> T b -> kept m0 m b).
  { intros b G B TB. apply andb_true_iff in G. destruct G as [G1 G2]. unfold brings in B.
    destruct (copied _); [discriminate | ]. destruct B as (o & ->). apply cast_ptr in CV.
    apply orb_true_iff in G2. destruct G2 as [G2 | G2]; [ | subst v2; destruct (proj1 (mine_ok Q m le MO TO NK LK) _ _ EV _ _ eq_refl G2 TB)].
    eapply (proj1 (alive_ok Q m le MO TO KN LK)); eauto. }
  assert (OUT: forall c, cl true a1 = c -> match c with At _ | Within _ | Echo _ | Mixed _ | Top => False | _ => True end ->
    target sg vargs loc -> ~ P loc).
  { intros c E X TG PL. destruct (proj2 (class_ok ge T P sg vargs m0 vars temps e VARS Nu fd WC FRESH APART PARTS m le MO TO) _ _ _ _ LV) as (_ & F).
    rewrite E in F. destruct c; simpl in F; try contradiction; try tauto.
    destruct F as (ty & F). eapply FRESH; [exists x, ty; exact F | ]. eapply co_private; eauto. }
  assert (SAME: (target sg vargs loc -> ~ P loc) -> knows Q m' le).
  { intros NT. constructor.
    - intros b TB X. apply PE, KN; auto.
    - intros. apply PE. eapply kn_valid; eauto.
    - intros i x b' o b I C TA PT TB. pose proof (at_target _ _ _ _ TA) as TG. apply PE.
      destruct (assign_at _ _ _ _ _ _ _ _ AL _ _ _ PT) as [[O _] | [-> B]].
      2: { exfalso. edestruct stored_ok as (_ & o9 & FT); [exact VARS | exact WC | exact FRESH | exact APART | exact PARTS | exact BODY | exact MO | exact TO | exact EV | exact CV | exact B | ].
           destruct (proj2 (class_ok ge T P sg vargs m0 vars temps e VARS Nu fd WC FRESH APART PARTS m le MO TO) _ _ _ _ LV) as (_ & FL).
           edestruct store_fits as (_ & _ & X); [exact SO | exact FL | exact FT | ].
           destruct (X TB) as [(y & ty & d & EY & _) | [_ IS]].
           - eapply FRESH; [exists y, ty; exact EY | ]. eapply target_valid; eauto.
           - apply (NT TG). eapply target_private; eauto. }
      eapply kn_sound; eauto.
    - intros. apply PE. eapply kn_spared; eauto. }
  assert (BYTES: forall i x b' o b,
    In i (match field sg ps vars temps ge a1 with
          | Some (i, _) => if negb (copied (typeof a1)) && (alive sg ps vars temps ge Q false a2 || mine sg ps vars temps ge (notes Q) false a2)
                           then i :: sound Q else filter (disjoint i) (sound Q)
          | None => if negb (copied (typeof a1)) && (alive sg ps vars temps ge Q false a2 || mine sg ps vars temps ge (notes Q) false a2) then sound Q else nil end) ->
    covers x i = true -> target_at sg vargs b' o -> ptr_at m' b' b (Ptrofs.unsigned o + x) -> T b -> kept m0 m b).
  { intros i x b' o b I C TG PT TB. unfold covers in C.
    destruct (negb (copied (typeof a1)) && (alive sg ps vars temps ge Q false a2 || mine sg ps vars temps ge (notes Q) false a2)) eqn:G.
    - destruct (assign_at _ _ _ _ _ _ _ _ AL _ _ _ PT) as [[O NR] | [_ B]]; [ | eapply GOOD; eauto].
      destruct (field sg ps vars temps ge a1) as [[i1 t1] | ] eqn:FD; [ | exact (kn_sound _ _ _ KN i x b' o b I C TG O TB)].
      destruct (field_place _ _ _ _ _ _ _ _ MO TO LV FD) as (-> & o1 & d1 & TG1 & -> & OE).
      destruct (target_at_one _ _ _ _ TG1 TG) as [<- <-].
      destruct I as [<- | I]; [ | exact (kn_sound _ _ _ KN i x _ _ b I C TG O TB)].
      exfalso. apply NR. split; auto. split; auto.
      cbn [fst snd] in C. rewrite andb_true_iff, Z.leb_le, Z.ltb_lt in C. lia.
    - destruct (field sg ps vars temps ge a1) as [[i1 t1] | ] eqn:FD; [ | contradiction].
      destruct (field_place _ _ _ _ _ _ _ _ MO TO LV FD) as (-> & o1 & d1 & TG1 & -> & OE).
      destruct (target_at_one _ _ _ _ TG1 TG) as [<- <-].
      apply filter_In in I. destruct I as [I D].
      eapply kn_sound; [exact KN | exact I | exact C | exact TG | | exact TB].
      eapply assign_outside; [exact AL | exact PT | ]. intros (_ & R).
      unfold disjoint in D. cbn [fst snd] in C, D.
      rewrite andb_true_iff, Z.leb_le, Z.ltb_lt in C. rewrite orb_true_iff, !Z.leb_le in D. lia. }
  unfold after_assign.
  assert (CS: match cl true a1 with At _ | Within _ | Echo _ | Mixed _ | Top => True | _ => target sg vargs loc -> ~ P loc end).
  { destruct (cl true a1) eqn:E; auto; eapply OUT; eauto; exact I. }
  apply knows_noted. destruct (cl true a1); try (apply SAME; exact CS); clear CS OUT SAME.
  all: constructor; cbn [rel valid sound spared];
    [ intros b TB X; apply PE, KN; auto
    | intros; apply PE; eapply kn_valid; eauto
    | intros i x b' o b I C TG PT TB; apply PE; eapply BYTES; eauto
    | intros; apply PE; eapply kn_spared; eauto ].
Qed.

Lemma knows_and_sound: forall l K1 m le, knows K1 m le ->
  (forall i x b' o b, In i l -> covers x i = true -> target_at sg vargs b' o -> ptr_at m b' b (Ptrofs.unsigned o + x) -> ~ T b) -> knows (and_sound l K1) m le.
Proof using.
  intros * [A B C D] V. constructor; cbn [rel valid sound spared and_sound]; auto.
  intros i x b' o b I CV TA PT TB. apply in_app_iff in I. destruct I as [I | I]; [exfalso; eapply V; eauto | eapply C; eauto].
Qed.

Lemma untracked_ok: forall l m, (forall c, In c l -> fact_ok c m) ->
  forall i x b' o b, In i (untracked sg ps ge l) -> covers x i = true -> target_at sg vargs b' o -> ptr_at m b' b (Ptrofs.unsigned o + x) -> ~ T b.
Proof using.
  intros l m N1 i x b' o b I CV TA PT. unfold untracked in I. apply in_app_iff in I. destruct I as [I | I].
- destruct (has l Bare) eqn:H; [ | contradiction]. apply has_true, N1 in H. eapply H; [eapply at_target; exact TA | exact PT].
- apply in_flat_map in I. destruct I as (c & I & J). destruct c; try contradiction. destruct J as [<- | []]. exact (N1 _ I b' o x b TA CV PT).
Qed.

Lemma knows_and_valid: forall l K1 m le, knows K1 m le ->
  (forall x b o, In x l -> le!x = Some (Vptr b o) -> T b -> kept m0 m b) -> knows (and_valid l K1) m le.
Proof using.
  intros * [A B C D] V. constructor; cbn [rel valid sound spared and_valid]; auto.
  intros x b o I. apply in_app_iff in I. destruct I; eauto.
Qed.

Lemma lasting_in: forall l x, In x (lasting l) -> In (Lasts x) l.
Proof using.
  unfold lasting; intros l x I. apply in_flat_map in I. destruct I as (c & J & I).
  destruct c; try contradiction. destruct I as [<- | []]. auto.
Qed.

(** Facts about where tracked pointers are, after an assignment. *)

Lemma holder_private: forall m b' b x, mem_ok m -> ptr_at m b' b x -> T b -> ~ own_var e b' -> P b'.
Proof.
  intros m b' b x MO PT TB NO. assert (I: ptr_in m b' b) by (apply ptr_in_at; eauto).
  destruct (mo_outside _ _ _ _ _ _ _ _ _ _ MO _ _ I TB NO) as [O | [TG IS]].
- eapply co_memory; eauto.
- eapply target_private; eauto.
Qed.

Lemma target_bounded: forall m b' o b x ty, mem_ok m -> target_at sg vargs b' o -> out_type sg ps = Some ty ->
  ptr_at m b' b x -> T b -> 0 <= x - Ptrofs.unsigned o < sizeof ge ty
  /\ (is_struct ty = true -> ~ number ge ty (x - Ptrofs.unsigned o)).
Proof.
  intros m b' o b x ty MO TG OT PT TB.
  exact (target_spot ge T P sg vargs m0 vars e Nu fd WC FRESH f BODY m b' b x o ty MO OT TG PT TB).
Qed.

Lemma empties_ok: forall m le a1 a2 loc ofs bf v2 v m', mem_ok m -> tmp_ok m le -> mem_ok m' ->
  eval_lvalue ge e le m a1 loc ofs bf -> eval_expr ge e le m a2 v2 ->
  sem_cast v2 (typeof a2) (typeof a1) m = Some v ->
  assign_loc ge (typeof a1) m loc ofs bf v m' ->
  (forall b, brings ge m (typeof a1) v b -> ~ T b) ->
  empties sg ps vars temps ge a1 = true -> emptied m'.
Proof.
  intros * MO TO MO' LV EV CV AL NB EM. unfold empties in EM. destruct a1; try discriminate.
  destruct (cl false a1) eqn:CL; try discriminate.
  destruct (typeof a1) as [ | | | | | | | si sa | ] eqn:TA; try discriminate.
  destruct (partner sg ps) as [j' | ] eqn:PJ; try discriminate.
  apply andb_true_iff in EM. destruct EM as [EQ EM]. apply Nat.eqb_eq in EQ. subst j'.
  destruct (nth_error ps j) as [[ | | | | ty' a' | | | | ] | ] eqn:NT; try discriminate.
  destruct (_ ! si) as [co | ] eqn:CO; try discriminate. apply andb_true_iff in EM. destruct EM as [EQ EM].
  apply proj_sumbool_true in EQ. subst ty'.
  destruct (field_offset _ _ _) as [[d []] | ] eqn:FO; try discriminate.
  rewrite !andb_true_iff, !Z.leb_le in EM. destruct EM as [[D0 D1] FU].
  intros j0 b' o ty a PJ' NT' NV b x R PT TB. assert (j0 = j) by congruence. subst j0.
  assert (ty = Tstruct si sa) by congruence. subst ty.
  assert (NO: ~ own_var e b') by (intros L; eapply FRESH; eauto; eapply co_args; eauto).
  assert (PB: P b') by (eapply holder_private; eauto).
  destruct (co_fields _ _ _ _ _ _ _ _ WC _ _ _ _ _ _ _ NV PB BODY NT' eq_refl) as [BD NN]. cbn [pointee] in BD, NN.
  assert (LOC: loc = b' /\ bf = Full /\ Ptrofs.unsigned ofs = Ptrofs.unsigned o + d).
  { inv LV; [ | congruence].
    match goal with X: eval_expr _ _ _ _ a1 _ |- _ =>
      destruct (proj1 (class_ok ge T P sg vargs m0 vars temps e VARS Nu fd WC FRESH APART PARTS m le MO TO) _ _ X _ _ eq_refl) as (_ & F) end.
    rewrite CL in F. simpl in F. rewrite NV in F. inv F.
    match goal with X: typeof a1 = Tstruct _ _ |- _ => rewrite TA in X; inv X end.
    match goal with X: _ ! _ = Some co0 |- _ => simpl in X end.
    assert (co0 = co) by (change (prog_comp_env p) with (genv_cenv ge) in *; congruence). subst co0.
    assert (delta = d /\ bf = Full) as [-> ->] by (split; congruence). split; auto. split; auto.
    pose proof (Ptrofs.unsigned_range ofs0). pose proof (sizeof_pos ge t).
    unfold Ptrofs.add. rewrite (Ptrofs.unsigned_repr d) by lia. apply Ptrofs.unsigned_repr. lia. }
  destruct LOC as (-> & -> & OE).
  destruct (full_covers ge _ _ (x - Ptrofs.unsigned o) FU ltac:(lia)) as [C | [_ C]].
- simpl in C. unfold covers in C. simpl in C. rewrite orb_false_r, andb_true_iff, Z.leb_le, Z.ltb_lt in C.
  destruct (assign_at _ _ _ _ _ _ _ _ AL _ _ _ PT) as [[_ NR] | [_ B]]; [ | eapply NB; eauto].
  apply NR. split; auto. split; auto. cbn [typeof]. change (prog_comp_env p) with (genv_cenv ge) in C. lia.
- eapply (mo_numbers _ _ _ _ _ _ _ _ _ _ MO'); [ | exact PT | exact TB]. left.
  replace x with (Ptrofs.unsigned o + (x - Ptrofs.unsigned o)) by lia. apply NN. exact C.
Qed.

Lemma notes_assigned: forall Q m le a1 a2 loc ofs bf v2 v m', mem_ok m -> tmp_ok m le -> mem_ok m' ->
  notes_ok Q m -> lasts_ok (notes Q) le -> eval_lvalue ge e le m a1 loc ofs bf -> eval_expr ge e le m a2 v2 ->
  sem_cast v2 (typeof a2) (typeof a1) m = Some v ->
  assign_loc ge (typeof a1) m loc ofs bf v m' ->
  store_ok sg vars (cl true a1) (stored sg ps vars temps (typeof a1) a2) = true ->
  notes_ok (after_assign sg ps vars temps ge a1 a2 Q) m'.
Proof.
  intros * MO TO MO' NK LK LV EV CV AL SO c I. unfold after_assign, notes_assign in I. cbn [noted notes] in I.
  destruct (proj2 (class_ok ge T P sg vargs m0 vars temps e VARS Nu fd WC FRESH APART PARTS m le MO TO) _ _ _ _ LV) as (_ & FL).
  destruct (tidy sg ps vars temps ge (notes Q) a1 a2) eqn:TD.
- unfold tidy in TD. apply andb_true_iff in TD. destruct TD as [NC CC]. apply negb_true_iff in NC.
  assert (NB: forall b, brings ge m (typeof a1) v b -> ~ T b).
  { intros b B. unfold brings in B. rewrite NC in B. destruct B as (o & ->). apply cast_ptr in CV. subst v2.
    exact (proj1 (mine_ok Q m le MO TO NK LK) _ _ EV _ _ eq_refl CC). }
  rewrite !in_app_iff in I. destruct I as [I | [I | [I | [I | I]]]].
  + destruct (whole _ _ _ _ a1) eqn:WH; [ | contradiction]. destruct I as [<- | []].
    intros b' b x TG PT TB.
    destruct a1; try discriminate. simpl in WH.
    destruct (cl false a1) eqn:CL; try discriminate.
    apply andb_true_iff in WH. destruct WH as [W1 W2]. apply is_out_true in W1.
    destruct (nth_error _ j) as [[ | | | | ty' a | | | | ] | ] eqn:NT; try discriminate.
    apply proj_sumbool_true in W2. subst ty'.
    destruct TG as (n & o & Q1 & Q2). assert (n = j) by congruence. subst n.
    simpl in FL. rewrite CL in FL. simpl in FL. rewrite Q2 in FL. inv FL.
    assert (bf = Full) by (inv LV; auto). subst bf.
    assert (OT: out_type sg ps = Some t) by (unfold out_type; rewrite W1, NT; reflexivity).
    destruct (target_bounded _ _ _ _ _ _ MO' ltac:(exists j; split; eauto) OT PT TB) as [RG _].
    destruct (assign_at _ _ _ _ _ _ _ _ AL _ _ _ PT) as [[_ NR] | [_ B]]; [ | exact (NB _ B TB)].
    apply NR. split; auto. split; auto. cbn [typeof]. lia.
  + destruct (empties _ _ _ _ _ a1) eqn:EM; [ | contradiction]. destruct I as [<- | []].
    exact (empties_ok _ _ _ _ _ _ _ _ _ _ MO TO MO' LV EV CV AL NB EM).
  + unfold fresh_store in I. destruct (field sg ps vars temps ge a1) as [[i t] | ] eqn:FD; [ | contradiction].
    destruct (_ && _); [ | contradiction]. destruct I as [<- | []].
    destruct (field_place _ _ _ _ _ _ _ _ MO TO LV FD) as (-> & o1 & d & TG & -> & OE).
    intros b' o x b TA C PT TB. destruct (target_at_one _ _ _ _ TA TG) as [-> ->].
    destruct (assign_at _ _ _ _ _ _ _ _ AL _ _ _ PT) as [[_ NR] | [_ B]]; [ | exact (NB _ B TB)].
    apply NR. split; auto. split; auto. unfold covers in C. cbn [fst snd] in C. rewrite andb_true_iff, Z.leb_le, Z.ltb_lt in C. lia.
  + destruct a1; try contradiction. destruct (vars i) as [d | ] eqn:VX; [ | contradiction]. destruct I as [<- | []].
    left. intros b' ty b z EX PT. apply NB.
    inv LV; [ | match goal with X: e!i = None |- _ => apply VARS in X; congruence end].
    match goal with X: e!i = Some (loc, _) |- _ => rewrite EX in X; inv X; rename EX into EL end.
    eapply assign_whole; [exact AL | | apply ptr_in_at; eauto].
    intros x0 X. clear MO'. eapply mo_vars; eauto.
  + eapply fact_kept; [apply NK; exact I | ]. intros b' b x _ PT TB.
    destruct (assign_at _ _ _ _ _ _ _ _ AL _ _ _ PT) as [[O _] | [_ B]]; [ | exfalso; eapply NB; eauto].
    split; auto. apply ptr_in_at; eauto.
- apply filter_In in I. destruct I as [I KP]. eapply fact_kept; [apply NK; exact I | ]. intros b' b x AB PT TB.
  destruct (assign_at _ _ _ _ _ _ _ _ AL _ _ _ PT) as [[O _] | [-> B]]; [split; auto; apply ptr_in_at; eauto | exfalso].
  edestruct stored_ok as (_ & o & F); [exact VARS | exact WC | exact FRESH | exact APART | exact PARTS | exact BODY | exact MO | exact TO | exact EV | exact CV | exact B | ].
  edestruct store_fits as (_ & _ & X); [exact SO | exact FL | exact F | ].
  assert (NOWN: (exists y ty, e!y = Some (loc, ty)) -> ~ target sg vargs loc).
  { intros L TG. eapply FRESH; [exact L | ]. eapply target_valid; eauto. }
  assert (NARG: (exists y ty, e!y = Some (loc, ty)) -> forall j o0, nth_error vargs j <> Some (Vptr loc o0)).
  { intros L j o0 N1. eapply FRESH; [exact L | ]. eapply co_args; eauto. }
  destruct (cl true a1) eqn:CL; try discriminate KP; try (destruct c; try discriminate KP; contradiction AB); simpl in FL;
    try (destruct (X TB) as [(y & ty & d & EY & _) | [TG IS]];
         [assert (own_var e loc) by (exists y, ty; exact EY); tauto | pose proof (target_private _ _ _ _ _ _ _ _ WC _ _ TG TB IS); tauto]).
  assert (L: exists y ty, e!y = Some (loc, ty)) by (destruct FL as (ty & FL); eauto).
  destruct c; simpl in AB.
  + eapply NOWN; eauto.
  + destruct AB as (j & o0 & N1). eapply NARG; eauto.
  + destruct AB as [TG | (ty & EX)]; [eapply NOWN; eauto | ]. destruct FL as (ty2 & FL).
    apply negb_true_iff, Pos.eqb_neq in KP. apply KP. eapply APART; eauto.
  + contradiction.
  + contradiction.
  + eapply NOWN; eauto.
  + eapply NOWN; eauto.
Qed.

Lemma notes_test: forall Q m a x, notes_ok Q m -> notes_ok (after_test x a Q) m.
Proof using.
  unfold after_test; intros * NK. destruct (Leaks.null_if x a) as [y | ]; auto.
  destruct (spared Q) as [z | ]; auto. destruct (Pos.eqb y z); auto.
Qed.

(** *** Calls *)

Section CALL.

Variables (m: mem) (le: temp_env) (al: list expr) (tys tl: list type) (args: list val).
Variables (sg': fsig) (Q: know).
Hypothesis MO: mem_ok m.
Hypothesis TO: tmp_ok m le.
Hypothesis KN: knows Q m le.
Hypothesis LK: lasts_ok (notes Q) le.
Hypothesis NK: notes_ok Q m.
Hypothesis EA: eval_exprlist ge e le m al tl args.
Hypothesis TL: extends tys tl.
Hypothesis OWN: forall j aj b1 o b,
  nth_error (sig_params sg') j = Some PDrop -> nth_error args j = Some (Vptr b1 o) -> nth_error al j = Some aj ->
  self_stored sg vars temps aj = true -> (b1 = b \/ (private_here P e b1 /\ ptr_in m b1 b)) -> T b -> False.

Lemma gives_ok: forall j aj b1 o b,
  nth_error args j = Some (Vptr b1 o) -> nth_error al j = Some aj ->
  (b1 = b \/ (private_here P e b1 /\ ptr_in m b1 b)) -> T b ->
  allows T P sg vargs m0 (gives sg vars temps aj) b.
Proof. intros. eapply through_ok; eauto. Qed.

Lemma dropped_ok: forall j aj b1 o b, nth_error (sig_params sg') j = Some PDrop ->
  nth_error args j = Some (Vptr b1 o) -> nth_error al j = Some aj ->
  (b1 = b \/ (private_here P e b1 /\ ptr_in m b1 b)) -> T b ->
  allows T P sg vargs m0 (dropped sg vars temps aj) b.
Proof. intros. unfold dropped. destruct (self_stored _ _ _ aj) eqn:OW; [exfalso; eauto | eapply gives_ok; eauto]. Qed.

Lemma gives_flat: forall a, flat (gives sg vars temps a) = gives sg vars temps a.
Proof.
  intros a. unfold gives. destruct (class _ _ _ _ _); simpl; auto; unfold passed;
  try (destruct (is_source sg j), (is_lent sg j); auto); try (unfold echoes; destruct (sig_echo sg && _); [reflexivity | ]); try (unfold reused; destruct (is_lent sg j && _); auto; fail).
  destruct (vars x) as [[] | ]; auto.
Qed.

Lemma arg_expr: forall j b o, nth_error args j = Some (Vptr b o) ->
  exists aj, nth_error al j = Some aj.
Proof. intros j b o N1. edestruct arg_class as (aj & A & _); eauto. Qed.

Lemma arg_value: forall j b o aj, nth_error args j = Some (Vptr b o) -> nth_error al j = Some aj ->
  fit (cl false aj) b o /\ exists v2 ty, eval_expr ge e le m aj v2 /\ sem_cast v2 (typeof aj) ty m = Some (Vptr b o).
Proof.
  intros j b o aj N1 N2. split.
- edestruct arg_class as (a' & A & _ & F); [exact VARS | exact WC | exact FRESH | exact APART | exact PARTS | exact MO | exact TO | exact EA | exact N1 | ]. congruence.
- clear - EA N1 N2. revert j N1 N2. induction EA; intros [ | j] N1 N2; simpl in *; try discriminate; eauto.
  inv N1; inv N2. eauto.
Qed.

Lemma in_combine_nth: forall (A B: Type) j (l1: list A) (l2: list B) x y,
  nth_error l1 j = Some x -> nth_error l2 j = Some y -> In (x, y) (combine l1 l2).
Proof using.
  induction j; destruct l1, l2; simpl; intros; try discriminate.
  inv H; inv H0; auto. right; eauto.
Qed.

(** An argument that points to a variable of the callers. *)

Lemma arg_private: forall j b o, nth_error args j = Some (Vptr b o) -> P b ->
  exists aj, nth_error al j = Some aj /\ In (j, aj) (combine (seq O (length al)) al)
    /\ match cl false aj with
       | Top => True | At k | Within k | Echo k | Mixed k => exists o', nth_error vargs k = Some (Vptr b o') | _ => False end.
Proof.
  intros j b o N1 PB. destruct (arg_expr _ _ _ N1) as (aj & N2). exists aj. split; auto. split.
- apply in_combine_nth with (j := j); auto. rewrite nth_error_seq.
  replace (Nat.ltb j (length al)) with true; auto. symmetry. apply Nat.ltb_lt. apply nth_error_Some. congruence.
- destruct (arg_value _ _ _ _ N1 N2) as (F & _). destruct (cl false aj); simpl in F; auto;
    try (destruct F as [F | (F & _)]; [exact F | contradiction]); try tauto; eauto.
  destruct F as (ty & F). eapply not_own; eauto. exists x, ty; auto.
Qed.

Lemma arg_foreign: forall k b o, nth_error vargs k = Some (Vptr b o) -> ~ own_var e b.
Proof. intros k b o N1 L. eapply FRESH; eauto. eapply co_args; eauto. Qed.

(** All pointers in the variable for the result are valid. *)

Lemma firm_ok: forall b' b, firm sg ps ge Q = true -> target sg vargs b' -> ptr_in m b' b -> T b -> kept m0 m b.
Proof.
  intros b' b FM TG I TB. apply ptr_in_at in I. destruct I as (x & I).
  destruct TG as (n & o & SO & N1). assert (TA: target_at sg vargs b' o) by (exists n; auto). unfold firm in FM. rewrite SO in FM.
  destruct (nth_error ps n) as [[ | | | | ty a | | | | ] | ] eqn:NT; try discriminate.
  assert (OT: out_type sg ps = Some ty) by (unfold out_type; rewrite SO, NT; reflexivity).
  destruct (target_bounded _ _ _ _ _ _ MO TA OT I TB) as [RG NN].
  destruct (full_covers ge _ _ _ FM RG) as [C | [ST C]]; [ | exfalso; apply NN; auto].
  apply existsb_exists in C. destruct C as (i & J & C).
  eapply kn_sound; [exact KN | exact J | exact C | exact TA | | exact TB].
  replace (Ptrofs.unsigned o + (x - Ptrofs.unsigned o)) with x by lia. exact I.
Qed.

(** What an argument that was given to be used gives access to is still valid. *)

Lemma borrowed_kept: forall j b1 o b, untaken sg j = true -> nth_error vargs j = Some (Vptr b1 o) ->
  firm sg ps ge Q = true -> b1 = b \/ (private_here P e b1 /\ ptr_in m b1 b) -> T b -> kept m0 m b.
Proof.
  intros j b1 o b U N1 FM R TB. destruct R as [-> | [PR I]].
- apply mem_steadfast; auto. eapply untaken_safe; eauto.
- pose proof (arg_foreign _ _ _ N1) as NO. destruct PR as [PB | PB]; [ | contradiction].
  destruct (classic (target sg vargs b1)) as [TG | NT]; [eapply firm_ok; eauto | ].
  destruct (mo_outside _ _ _ _ _ _ _ _ _ _ MO _ _ I TB NO) as [O | [TG _]]; [ | contradiction].
  apply mem_steadfast; auto. eapply untaken_safe; eauto.
Qed.

(** The same for the variable for the result. *)

Lemma target_kept: forall j b1 o b, is_out sg j = true -> nth_error vargs j = Some (Vptr b1 o) ->
  firm sg ps ge Q = true -> b1 = b \/ (private_here P e b1 /\ ptr_in m b1 b) -> T b -> kept m0 m b.
Proof.
  intros j b1 o b U N1 FM R TB. assert (TG: target sg vargs b1) by (exists j, o; split; auto; apply is_out_true; auto).
  destruct R as [-> | [_ I]]; [ | eapply firm_ok; eauto].
  exfalso. eapply target_untracked; eauto.
Qed.

Lemma handed_fine: forall b, hands_ok sg ps vars temps ge Q al sg' = true ->
  lent (private_here P e) sg' args m b -> T b -> fine m b.
Proof.
  intros b H (j & md & b1 & o & N1 & NI & N2 & R) TB.
  destruct (arg_expr _ _ _ N2) as (aj & N3).
  unfold hands_ok in H. rewrite forallb_forall in H.
  specialize (H _ (in_combine_nth _ _ _ _ _ _ _ N1 N3)). simpl in H.
  destruct (match md with PDrop => self_stored sg vars temps aj | _ => false end) eqn:OW.
  { exfalso. destruct md; try discriminate OW. eauto. }
  assert (A: access_ok sg (rel Q) (gives sg vars temps aj) = true
    \/ (access_ok sg Whole (gives sg vars temps aj) = true /\ cle (cl false aj) Any = true
        /\ alive sg ps vars temps ge Q false aj = true)
    \/ lent_still sg ps vars temps ge Q aj = true \/ (cle (cl false aj) Any = true /\ mine sg ps vars temps ge (notes Q) false aj = true))
    by (destruct md; try congruence; rewrite ?OW in H; cbn [orb] in H; rewrite !orb_true_iff, !andb_true_iff in H; tauto).
  destruct A as [A | [(A1 & A2 & A3) | [A | [A2 A3]]]].
4: { exfalso. destruct (arg_value _ _ _ _ N2 N3) as (F & v2 & ty2 & EV & CV).
  apply (cle_fits _ _ _ _ _ _ _ _ _ _ A2) in F. simpl in F.
  destruct R as [-> | [PR _]]; [ | unfold private_here in PR; tauto].
  apply cast_ptr in CV. subst v2. eapply (proj1 (mine_ok Q m le MO TO NK LK)); eauto. }
- eapply flat_access; eauto using gives_flat, gives_ok. apply KN.
- split.
  + assert (X: fine m0 b).
    { eapply flat_access; [exact A1 | apply gives_flat | | eapply gives_ok; eauto | exact TB]. intros b2 _ _ x k q PE; exact PE. }
    apply X.
  + destruct (arg_value _ _ _ _ N2 N3) as (F & EV).
    apply (cle_fits _ _ _ _ _ _ _ _ _ _ A2) in F. simpl in F.
    destruct R as [-> | [PR _]]; [ | unfold private_here in PR; tauto].
    destruct EV as (v2 & ty2 & EV & CV). apply cast_ptr in CV. subst v2.
    eapply (proj1 (alive_ok Q m le MO TO KN LK)); eauto.
- unfold lent_still in A. rewrite !andb_true_iff in A. destruct A as [[A1 A2] A3]. split.
  + assert (X: fine m0 b).
    { eapply flat_access; [exact A1 | apply gives_flat | | eapply gives_ok; eauto | exact TB]. intros b2 _ _ x k q PE; exact PE. }
    apply X.
  + destruct (arg_value _ _ _ _ N2 N3) as (F & v2 & ty2 & EV & CV).
    destruct (cl false aj) eqn:CJ; try discriminate; simpl in F.
    * apply orb_true_iff in A3. destruct A3; [eapply borrowed_kept | eapply target_kept]; eauto.
    * destruct F as (o' & F). apply orb_true_iff in A3. destruct A3; [eapply borrowed_kept | eapply target_kept]; eauto.
    * apply andb_true_iff in A3. destruct A3 as [A3 A4].
      destruct F as [(o' & F) | (F1 & F2 & _)]; [eapply borrowed_kept; eauto | ].
      destruct R as [-> | [PR _]]; [ | unfold private_here in PR; tauto].
      apply cast_ptr in CV. subst v2. eapply (proj1 (alive_ok Q m le MO TO KN LK)); eauto.
    * apply andb_true_iff in A3. destruct A3 as [A3 A4].
      destruct F as [(o' & F) | (F1 & F2 & _)]; [eapply borrowed_kept; eauto | ].
      destruct R as [-> | [PR _]]; [ | unfold private_here in PR; tauto].
      apply cast_ptr in CV. subst v2. eapply (proj1 (alive_ok Q m le MO TO KN LK)); eauto.
Qed.

(** The same if the function only uses what the arguments themselves point to. *)

Lemma direct_fine: forall j b o, forallb (allowed sg ps vars temps ge Q false) al = true ->
  nth_error args j = Some (Vptr b o) -> T b -> fine m b.
Proof.
  intros j b o H N2 TB. destruct (arg_expr _ _ _ N2) as (aj & N3).
  rewrite forallb_forall in H. specialize (H _ (nth_error_In _ _ N3)).
  destruct (arg_value _ _ _ _ N2 N3) as (F & v2 & ty2 & EV & CV). apply cast_ptr in CV. subst v2.
  eapply allowed_fine; eauto. { intros A _. eapply (proj1 (alive_ok Q m le MO TO KN LK)); eauto. }
  eapply (proj1 (mine_ok Q m le MO TO NK LK)); eauto.
Qed.

Lemma freed_ge: mle (rel Q) (freed sg vars temps (rel Q) al sg') = true.
Proof using.
  unfold freed. induction (combine _ _) as [ | [md a] l]; simpl. apply mle_refl.
  destruct md; auto. destruct (dropped _ _ _ a); auto; try (destruct (rel Q); auto; fail).
  eapply mle_trans; eauto. apply mmax_r.
Qed.

Lemma freed_max: forall h (l: list entry), In (sg', h) l ->
  mle (freed sg vars temps (rel Q) al sg')
    (fold_right (fun x M' => mmax (freed sg vars temps (rel Q) al (fst x)) M') (rel Q) l) = true.
Proof using.
  induction l as [ | x l]; intros IN; [contradiction | ].
  cbn [fold_right]. destruct IN as [-> | IN]; [apply mmax_l | ].
  eapply mle_trans; [apply IHl; auto | apply mmax_r].
Qed.

Lemma freed_in: forall a, In (PDrop, a) (combine (sig_params sg') al) ->
  match dropped sg vars temps a with
  | Clean => True | Inner => mle InnerGone (freed sg vars temps (rel Q) al sg') = true
  | _ => freed sg vars temps (rel Q) al sg' = Gone end.
Proof using.
  unfold freed. intros a. induction (combine _ _) as [ | [md a1] l]; [contradiction | ].
  cbn [fold_right fst snd]. set (R := fold_right _ (rel Q) l) in *. clearbody R. intros [I | I].
- inv I. destruct (dropped _ _ _ a); auto; destruct R; reflexivity.
- specialize (IHl I). destruct md; auto.
  destruct (dropped _ _ _ a); auto; destruct (dropped _ _ _ a1); auto;
  try (subst R; reflexivity); destruct R; auto.
Qed.

(** The arguments of a call that passes are parted, too. *)

Lemma call_parted: parts_ok sg ps vars temps ge Q al sg' = true ->
  (forall b, droppable (private_here P e) sg' args m b -> T b -> may_drop P sg vargs m0 b) ->
  parted T (private_here P e) sg' args m.
Proof.
  intros PS REL i j b1 o1 b2 o2 b LT N1 V1 R1 N2 V2 R2 TB.
  assert (MD: may_drop P sg vargs m0 b) by (apply REL; auto; exists i, b1, o1; auto).
  destruct (arg_expr _ _ _ V2) as (aj & N3).
  assert (I: In (j, aj) (combine (seq O (length al)) al)).
  { apply in_combine_nth with (j := j); auto. rewrite nth_error_seq.
    replace (Nat.ltb j (length al)) with true; auto. symmetry. apply Nat.ltb_lt. apply nth_error_Some. congruence. }
  unfold parts_ok in PS. rewrite forallb_forall in PS. specialize (PS _ I). cbn [fst snd] in PS. rewrite N2 in PS.
  rewrite !orb_true_iff in PS. destruct (arg_value _ _ _ _ V2 N3) as (F & EV).
  destruct PS as [[[PS | PS] | PS] | PS].
- apply negb_true_iff in PS. unfold drops_before in PS.
  assert (X: existsb (fun i => match nth_error (sig_params sg') i with Some PDrop => true | _ => false end) (seq 0 j) = true).
  { apply existsb_exists. exists i. split; [apply in_seq; lia | rewrite N1; auto]. }
  congruence.
- assert (A: allows T P sg vargs m0 (gives sg vars temps aj) b) by (eapply gives_ok; eauto).
  assert (A': allows T P sg vargs m0 Clean b) by (eapply le_allows; eauto). exact (A' TB).
- apply andb_true_iff in PS. destruct PS as [A2 A3].
  apply (cle_fits _ _ _ _ _ _ _ _ _ _ A2) in F. simpl in F.
  destruct R2 as [-> | [PR _]]; [ | unfold private_here in PR; tauto].
  destruct EV as (v2 & ty2 & EV & CV). apply cast_ptr in CV. subst v2.
  apply orb_true_iff in A3. destruct A3 as [A3 | A3]; [ | exact (proj1 (mine_ok Q m le MO TO NK LK) _ _ EV _ _ eq_refl A3 TB)].
  exact (proj1 (lasts_ok_expr (notes Q) m le MO TO LK) _ _ EV _ _ eq_refl A3 TB MD).
- assert (KEY: forall k, (exists o', nth_error vargs k = Some (Vptr b2 o')) -> untaken sg k && separate sg = true -> False).
  { intros k (o' & NK0) U. apply andb_true_iff in U. destruct U as [U1 U2].
    refine (untaken_safe k b2 o' b U1 NK0 _ TB MD).
    destruct R2 as [E | (_ & PI)]; auto. right. eapply was_there; eauto. }
  destruct (cl false aj); try discriminate; simpl in F; eapply KEY; eauto.
Qed.

(** If the callee may release the pointers of a structure, they are different pointers. *)

Lemma own_place_ok: forall n an ty b' o4, nth_error al n = Some an -> nth_error args n = Some (Vptr b' o4) ->
  own_place sg ps temps ge an ty <> nil -> exists o d, target_at sg vargs b' o /\ Ptrofs.unsigned o4 = Ptrofs.unsigned o + d
    /\ own_place sg ps temps ge an ty = map (fun i => (fst i + d, snd i + d)) (slots ge ty).
Proof.
  intros * N1 N2 NE. destruct (arg_value _ _ _ _ N2 N1) as (_ & v2 & ty2 & EV & CV). apply cast_ptr in CV. subst v2.
  assert (KEY: forall x b o k, le!x = Some (Vptr b o) -> temps x = At k -> is_out sg k = true -> target_at sg vargs b o).
  { intros x b o k L TX OX. destruct (TO _ _ _ L) as [_ F]. rewrite TX in F. simpl in F. exists k. split; [apply is_out_true; exact OX | exact F]. }
  unfold own_place in *. destruct an as [ | | | | | y ty0 | | q ty0 | | | | | | ]; try congruence;
  destruct ty0 as [ | | | | ty0 at0 | | | | ]; try congruence.
- destruct (temps y) eqn:TY; try congruence. destruct (is_out sg j) eqn:OJ; [ | congruence].
  inv EV; [ | match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
  exists o4, 0. split; [eapply KEY; eauto | ]. split; [lia | ]. clear. induction (slots ge ty) as [ | [i1 i2] l IH]; simpl; auto.
  rewrite <- IH, !Z.add_0_r. reflexivity.
- change (prog_comp_env p) with (genv_cenv ge) in *.
  destruct (path ge q) as [[[r d] ex] | ] eqn:PT0; [ | congruence].
  destruct r as [ | | | | | | r t1 | | | | | | | ]; try congruence. destruct r as [ | | | | | y t2 | | | | | | | | ]; try congruence.
  destruct (out_type sg ps) as [t' | ] eqn:OT; [ | congruence].
  destruct (temps y) eqn:TY; try congruence. destruct (_ && _) eqn:Q0; [ | congruence]. apply andb_true_iff in Q0. destruct Q0 as [Q1 Q2].
  apply proj_sumbool_true in Q2. subst t'.
  inv EV; [ | match goal with X: eval_lvalue _ _ _ _ (Eaddrof _ _) _ _ _ |- _ => inv X end].
  match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ =>
    destruct (path_eval ge e le m _ _ _ _ X _ _ _ PT0) as (_ & o & LR & OE) end.
  inv LR. match goal with X: eval_expr _ _ _ _ _ _ |- _ => inv X end;
    [ | match goal with X: eval_lvalue _ _ _ _ (Etempvar _ _) _ _ _ |- _ => inv X end].
  assert (TA: target_at sg vargs b' o) by (eapply KEY; eauto).
  exists o, d. split; [exact TA | ]. split; [ | reflexivity].
  rewrite OE; [lia | ]. cbn [typeof].
  assert (RO: root_ok ge (Ederef (Etempvar y t2) t1) = true) by (destruct (path_root _ _ _ _ _ PT0) as [[X _] | [X _]]; exact X).
  unfold root_ok in RO. simpl in RO. apply Z.leb_le in RO.
  destruct TA as (n9 & SO9 & N9). unfold out_type in OT. rewrite SO9 in OT.
  destruct (nth_error ps n9) as [[ | | | | t9 a9 | | | | ] | ] eqn:NT; inv OT.
  destruct (co_target _ _ _ _ _ _ _ _ WC _ SO9) as [QN | (b1 & o1 & targs & tres1 & cc1 & ty0' & a'' & N3 & _ & FT & N4 & H1 & _)];
    [exfalso; eapply QN; eauto | ].
  rewrite BODY in FT. inv FT. rewrite NT in N4. inv N4. rewrite N9 in N3. inv N3.
  destruct H1 as [-> | H1]; [rewrite Ptrofs.unsigned_zero, Z.add_0_l; exact RO | exact H1].
Qed.

Lemma call_singled: forall a fd' tres cc, classify_fun (typeof a) = fun_case_f tys tres cc ->
  type_of_fundef fd' = Tfunction tys tres cc -> apart_ok sg ps vars temps ge Q a al sg' = true -> singled ge T fd' sg' args m.
Proof.
  intros a fd' tres cc CF TF AP n targs tres' cc' ty at1 b' o i j x y b SO PD TF' NT NV I J NE C1 C2 P1 P2 TB.
  rewrite TF in TF'. inv TF'. unfold apart_ok in AP. rewrite CF, SO in AP. apply orb_true_iff in AP. destruct AP as [AP | AP].
  { apply negb_true_iff in AP. unfold twofold, drops_at in AP. rewrite SO, PD, NT in AP. apply NE. eapply one_slot; eauto. }
  destruct (arg_expr _ _ _ NV) as (an & AN). rewrite AN, NT in AP. destruct (arg_value _ _ _ _ NV AN) as (F & _).
  rewrite !orb_true_iff in AP. destruct AP as [[AP | AP] | AP].
- apply (cle_fits _ _ _ _ _ _ _ _ _ _ AP) in F. simpl in F. destruct F as (F1 & F2 & _). apply F1.
  eapply holder_private; eauto.
- destruct (cl false an) eqn:CA; try discriminate. simpl in F. destruct F as (tx & EX).
  match type of EX with e!?z = _ => destruct (vars z) as [c' | ] eqn:VX; [ | discriminate] end.
  destruct (mo_vars _ _ _ _ _ _ _ _ _ _ MO _ _ _ _ EX VX) as (_ & _ & Z).
  assert (A: allows T P sg vargs m0 Clean b) by (assert (Z': allows T P sg vargs m0 (flat c') b) by (apply Z; apply ptr_in_at; eauto); eapply le_allows; eauto). exact (A TB).
- apply andb_true_iff in AP. destruct AP as [HD AP]. apply has_true, NK in HD.
  destruct (own_place _ _ _ _ an ty) as [ | z l] eqn:OP; [discriminate | ].
  destruct (own_place_ok _ _ ty _ _ AN NV ltac:(congruence)) as (o0 & d & TA & OE & MP). rewrite OP in MP. rewrite MP in AP.
  rewrite forallb_forall in AP.
  assert (IN: forall k, In k (slots ge ty) -> In (fst k + d, snd k + d) (own_slots sg ps ge)).
  { intros k K1. apply range_in_true, AP. apply in_map_iff. exists k. auto. }
  assert (CO: forall z k, covers z k = true -> covers (z + d) (fst k + d, snd k + d) = true).
  { unfold covers; intros z0 k. cbn [fst snd]. rewrite !andb_true_iff, !Z.leb_le, !Z.ltb_lt. lia. }
  refine (HD b' o0 _ _ (x + d) (y + d) b TA (IN _ I) (IN _ J) _ (CO _ _ C1) (CO _ _ C2) _ _ TB).
  + intros E. apply NE. destruct i, j. inv E. f_equal; lia.
  + replace (Ptrofs.unsigned o0 + (x + d)) with (Ptrofs.unsigned o + x) by lia. exact P1.
  + replace (Ptrofs.unsigned o0 + (y + d)) with (Ptrofs.unsigned o + y) by lia. exact P2.
Qed.

Lemma call_mode: forall v m1, respects_pointers T (private_here P e) (numbers_here ge e Nu) sg' args m v m1 ->
  mode_ok (freed sg vars temps (rel Q) al sg') m1.
Proof.
  intros v m1 RP b TB X.
  assert (K1: kept m0 m b).
  { apply KN; auto. pose proof freed_ge as G. destruct (rel Q); auto;
    destruct (freed _ _ _ _ _ _); auto; discriminate. }
  destruct (classic (droppable (private_here P e) sg' args m b)) as [DR | ND].
- exfalso. destruct DR as (j & b1 & o & N1 & N2 & R).
  destruct (arg_expr _ _ _ N2) as (aj & N3).
  pose proof (dropped_ok _ _ _ _ _ N1 N2 N3 R TB) as A.
  pose proof (freed_in _ (in_combine_nth _ _ _ _ _ _ _ N1 N3)) as F.
  destruct (dropped sg vars temps aj); try (rewrite F in X; exact X).
  + simpl in A. auto.
  + simpl in A. destruct (freed _ _ _ _ _ _); try discriminate; auto.
- intros x k q PE. eapply rp_frees; eauto.
Qed.

Variables (a: expr) (optid: option ident) (fd': fundef) (tres: type) (cc: calling_convention).
Variables (v: val) (m1: mem).
Hypothesis CF: classify_fun (typeof a) = fun_case_f tys tres cc.
Hypothesis TF: type_of_fundef fd' = Tfunction tys tres cc.
Hypothesis CK: call_ok sg ps vars temps optid a al sg' = true.
Hypothesis RP: respects_pointers T (private_here P e) (numbers_here ge e Nu) sg' args m v m1.
Hypothesis PK: param_kept sg vargs vp le.
Hypothesis SE: settles ge T (private_here P e) fd' sg' args m v m1.

Lemma still_call: passes_ok sg vars temps al sg' = true -> still m -> still m1.
Proof.
  intros PA ST b' b x PB NT ID PT TB. apply ST; auto. eapply se_still; [exact SE | left; exact PB | | | exact PT | exact TB].
- intros (n & o & SO & AN).
  edestruct call_target as (_ & _ & Z); [exact VARS | exact WC | exact FRESH | exact APART | .. | exact SO | exact AN | ]; eauto.
  destruct Z as [(d & FV & _) | [TG _]]; [ | contradiction].
  destruct FV as (y & ty & EY & _). eapply not_own; eauto. exists y, ty; auto.
- intros j o AN. destruct (arg_private _ _ _ AN PB) as (aj & _ & I & C).
  unfold passes_ok in PA. rewrite forallb_forall in PA. specialize (PA _ I). cbn [fst snd] in PA.
  assert (KO: forall k, (exists o', nth_error vargs k = Some (Vptr b' o')) -> usable sg k || is_out sg k = true -> False).
  { intros k (o' & NK0) U. apply orb_true_iff in U. destruct U as [U | U].
    - unfold usable in U. rewrite (ID _ _ NK0) in U. discriminate.
    - apply NT. exists k, o'. split; auto. apply is_out_true; auto. }
  destruct (nth_error (sig_params sg') j) as [[] | ]; auto; exfalso;
  destruct (cl false aj); try contradiction; try discriminate; eauto.
Qed.

Lemma calm_call: forall b' b x, calm sg vars temps al sg' = true -> P b' ->
  ptr_at m1 b' b x -> T b -> ptr_at m b' b x.
Proof.
  intros b' b x CA PB PT TB.
  unfold calm in CA. rewrite forallb_forall in CA.
  assert (X: forall j o, nth_error args j = Some (Vptr b' o) ->
    nth_error (sig_params sg') j = Some PIgnore /\ sig_out sg' <> Some j).
  { intros j o AN. destruct (arg_private _ _ _ AN PB) as (aj & _ & I & C). specialize (CA _ I). cbn [fst snd] in CA.
    assert (Y: match nth_error (sig_params sg') j, sig_out sg' with
               | Some PIgnore, Some n => negb (Nat.eqb n j) | Some PIgnore, None => true | _, _ => false end = true)
      by (destruct (cl false aj); try contradiction; try discriminate; exact CA).
    destruct (nth_error (sig_params sg') j) as [[] | ]; try discriminate. split; auto.
    destruct (sig_out sg') as [n | ]; [ | discriminate]. intros E. inv E. rewrite Nat.eqb_refl in Y. discriminate. }
  eapply se_still; [exact SE | left; exact PB | | | exact PT | exact TB].
- intros (n & o & SO & AN). destruct (X _ _ AN); contradiction.
- intros j o AN. apply (X _ _ AN).
Qed.

Lemma after_mode: forall h l, In (sg', h) l -> mode_ok (freed_all sg vars temps (rel Q) al l) m1.
Proof. intros h l I. eapply mode_weaken; [eapply freed_max; exact I | eapply call_mode; exact RP]. Qed.

Lemma knows_little: forall M m2 le2, mode_ok M m2 -> knows (mk_know M nil nil None nil) m2 le2.
Proof using. intros. constructor; cbn [rel valid sound spared]; auto; intros; try contradiction; discriminate. Qed.

Lemma lent_valid: forall b, hands_ok sg ps vars temps ge Q al sg' = true ->
  in_source (private_here P e) sg' args m b -> (forall j, comes_from sg' j = true -> nth_error (sig_params sg') j = Some PDrop) ->
  T b -> kept m0 m b.
Proof.
  intros b HO (j & b1 & o & C & N1 & R) D TB. eapply handed_fine; eauto.
  exists j, PDrop, b1, o. split; auto. split; [discriminate | ]. auto.
Qed.

(** The callee only releases what the variable [x] holds. *)

Lemma drops_only_ok: forall x b, drops_only vars al sg' x = true -> T b ->
  droppable (private_here P e) sg' args m b -> exists b' ty z, e!x = Some (b', ty) /\ ptr_at m b' b z.
Proof.
  intros x b D TB (j & b1 & o & N1 & N2 & R). unfold drops_only in D. apply andb_true_iff in D. destruct D as [D1 D2].
  destruct (arg_expr _ _ _ N2) as (aj & N3). rewrite forallb_forall in D2.
  specialize (D2 _ (in_combine_nth _ _ _ _ _ _ _ N1 N3)). cbn [fst snd] in D2.
  destruct aj; try discriminate. apply andb_true_iff in D2. destruct D2 as [EQ LD]. apply Pos.eqb_eq in EQ. subst i.
  destruct (sig_out sg'); [discriminate | ]. destruct (vars x) as [c | ] eqn:VX; [ | discriminate].
  destruct (arg_value _ _ _ _ N2 N3) as (F & v2 & ty2 & EV & CV). apply cast_ptr in CV. subst v2.
  assert (NP: ~ private_here P e b1).
  { simpl in F. unfold got in F. rewrite LD in F. cbn [negb orb] in F.
    unfold private_here. destruct (may_point t); [ | simpl in F; tauto].
    rewrite VX in F. simpl in F. rewrite VX in F. destruct c; simpl in F; tauto. }
  destruct R as [-> | [PB _]]; [ | contradiction].
  inv EV. match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end;
    [ | match goal with X: e!x = None |- _ => apply VARS in X; congruence end].
  exists loc, t. match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end;
    try (unfold loads in LD; simpl in LD; match goal with X: access_mode _ = _ |- _ => simpl in X; rewrite X in LD; discriminate end).
  eexists. split; [assumption | eapply load_at; eauto].
Qed.

Lemma unharmed_ok: unharmed vars al sg' Q = true ->
  forall b' b x, target sg vargs b' -> ptr_at m1 b' b x -> T b -> kept m0 m1 b.
Proof.
  unfold unharmed; intros U b' b x TG PT TB. apply andb_true_iff in U. destruct U as [W U].
  apply existsb_exists in U. destruct U as (c & I & D). destruct c; try discriminate.
  eapply kept_trans; [eapply knows_whole; eauto; unfold whole_in in W; destruct (rel Q); congruence | ].
  intros y k q PE. eapply rp_frees; eauto. intros DR.
  destruct (drops_only_ok _ _ D TB DR) as (bx & ty & z & EX & PX).
  assert (I2: ptr_in m b' b).
  { destruct (rp_memory _ _ _ _ _ _ _ _ RP b' b) as (_ & _ & Z); [apply ptr_in_at; eauto | ].
    destruct (Z TB) as [[_ O] | [(n & o & SO & _) _]]; auto.
    unfold drops_only in D. rewrite SO in D. discriminate. }
  apply ptr_in_at in I2. destruct I2 as (z2 & I2).
  destruct (NK _ I) as [F | F]; [eapply F; eauto | eapply F; eauto].
Qed.

Lemma splits_ok: forall c, mem_ok m1 -> In c (splits sg ps vars temps vp a al sg') -> fact_ok c m1.
Proof.
  intros c MO1 I. unfold splits in I. destruct (moving sg') eqn:MV; [ | contradiction].
  destruct (sig_out sg') as [n | ] eqn:SO; [ | contradiction].
  destruct (typeof a) as [ | | | | | | targs tres0 cc0 | | ] eqn:TA; try contradiction.
  simpl in CF. inv CF.
  destruct (nth_error al n) as [an | ] eqn:AN; [ | contradiction]. destruct an as [ | | | | | | | an tan | | | | | | ]; try contradiction.
  destruct an as [ | | | | x tx | | | | | | | | | ]; try contradiction.
  destruct tan as [ | | | | t1 a1 | | | | ]; try contradiction.
  destruct (nth_error tys n) as [[ | | | | tn atn | | | | ] | ] eqn:TNN; try contradiction.
  destruct (partner sg' tys) as [j | ] eqn:PJ; [ | contradiction].
  destruct (nth_error al j) as [aj | ] eqn:AJ; [ | contradiction]. destruct aj as [ | | | | | y ty0 | | | | | | | | ]; try contradiction.
  destruct ty0 as [ | | | | t2 a2 | | | | ]; try contradiction.
  destruct (nth_error tys j) as [[ | | | | ty att | | | | ] | ] eqn:TN; try contradiction.
  destruct (out_type sg ps) as [ty' | ] eqn:OT; [ | contradiction].
  destruct (vars x) as [d | ] eqn:VX; [ | contradiction]. destruct vp as [z | ] eqn:VP; [ | contradiction].
  destruct (Pos.eqb y z && proj_sumbool (type_eq ty ty') && _) eqn:C; [ | contradiction]. destruct I as [<- | []].
  rewrite !andb_true_iff in C. destruct C as [[C1 C2] C3]. apply Pos.eqb_eq in C1. subst z.
  apply proj_sumbool_true in C2. subst ty'. simpl.
  destruct (classic (exists b', target sg vargs b')) as [(b' & TG) | NT]; [ | right; intros b' b z TG; exfalso; eauto].
  destruct (e!x) as [[bx tyx] | ] eqn:EX; [ | apply VARS in EX; congruence].
  destruct (TG) as (n9 & o3 & TX). assert (LY: le!y = Some (Vptr b' o3)) by (apply PK; auto; exists n9; exact TX).
  assert (NJ: nth_error args j = Some (Vptr b' o3)).
  { apply TL in TN. clear - EA AJ TN LY. revert j AJ TN. induction EA; intros [ | j] AJ TN; simpl in *; try discriminate; eauto.
    inv AJ. inv TN. match goal with X: eval_expr _ _ _ _ _ _ |- _ => inv X end;
      [ | match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
    match goal with X: _ ! y = Some _ |- _ => rewrite LY in X; inv X end.
    match goal with X: sem_cast _ _ _ _ = _ |- _ => unfold sem_cast in X; simpl in X; destruct Archi.ptr64; inv X end; reflexivity. }
  destruct (classic (exists o1, nth_error args n = Some (Vptr bx o1))) as [(o1 & NN) | NN].
- edestruct (se_split _ _ _ _ _ _ _ _ _ SE) as [Z | Z]; [exact MV | exact SO | exact NN | exact TF | exact PJ | exact TN | exact NJ | | ].
  + left. intros b0 ty1 b z EY PT. inv EY. eapply Z; eauto.
  + right. intros b0 b z TG0 PT TB. rewrite (target_one _ _ TG0 TG) in PT.
    destruct (target_bounded m1 b' o3 b z ty MO1 ltac:(exists n9; exact TX) OT PT TB) as [RG _].
    apply (Z b z); [lia | exact PT | exact TB].
- exfalso. apply NN.
  destruct (eval_arg' _ _ _ _ _ _ _ EA _ _ _ AN (TL _ _ TNN)) as (v0 & v1 & N1 & EV & CV).
  inv EV; [ | match goal with X: eval_lvalue _ _ _ _ (Eaddrof _ _) _ _ _ |- _ => inv X end].
  match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end; [ | congruence].
  assert (loc = bx) by congruence. subst loc. exists Ptrofs.zero. rewrite N1. f_equal.
  unfold sem_cast in CV; simpl in CV; destruct Archi.ptr64; inv CV; reflexivity.
Qed.

(** The callee gets a pointer to the variable that this function updates, or to a part of it, with [renewed_slots]. *)

Lemma renewed_place: forall i x b' o, In i (renewed_slots sg ps ge vp a al sg') -> covers x i = true -> target_at sg vargs b' o ->
  exists n o4 i1 x1 ty att, sig_out sg' = Some n /\ nth_error args n = Some (Vptr b' o4) /\ nth_error tys n = Some (Tpointer ty att)
              /\ In i1 (slots ge ty) /\ covers x1 i1 = true /\ Ptrofs.unsigned o4 + x1 = Ptrofs.unsigned o + x.
Proof.
  intros i x b' o I C TA. unfold renewed_slots in I.
  destruct (sig_out sg') as [n | ] eqn:SO; [ | contradiction].
  destruct (typeof a) as [ | | | | | | targs tres0 cc0 | | ] eqn:TY; try contradiction.
  simpl in CF. inv CF. exists n.
    destruct (nth_error al n) as [an | ] eqn:AN; [ | contradiction].
      destruct an as [ | | | | | y ty0 | | q ty0 | | | | | | ]; try contradiction;
      destruct ty0 as [ | | | | ty0 at0 | | | | ]; try contradiction;
      destruct (nth_error tys n) as [[ | | | | ty att | | | | ] | ] eqn:TN; try contradiction;
      (destruct vp as [z | ] eqn:VP; [ | contradiction]);
      destruct (eval_arg' _ _ _ _ _ _ _ EA _ _ _ AN (TL _ _ TN)) as (v2 & v3 & N2 & EX & CV).
      - destruct (Pos.eqb_spec y z); [ | contradiction]. subst z.
        pose proof (PK y eq_refl _ _ TA) as LY.
        inv EX; [ | match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
        match goal with X: _ ! y = Some _ |- _ => rewrite LY in X; inv X end.
        exists o, i, x, ty, att. split; auto. split; [ | auto].
        rewrite N2. f_equal. unfold sem_cast in CV; simpl in CV; destruct Archi.ptr64; inv CV; reflexivity.
      - destruct (path ge q) as [[[r d] ex] | ] eqn:PT0; [ | contradiction].
        destruct r as [ | | | | | | r t1 | | | | | | | ]; try contradiction. destruct r as [ | | | | | y t2 | | | | | | | | ]; try contradiction.
        destruct (out_type sg ps) as [t' | ] eqn:OT; [ | contradiction].
        destruct (_ && _) eqn:Q0; [ | contradiction]. apply andb_true_iff in Q0. destruct Q0 as [Q1 Q2].
        apply Pos.eqb_eq in Q1. subst z. apply proj_sumbool_true in Q2. subst t'.
        pose proof (PK y eq_refl _ _ TA) as LY.
        inv EX; [ | match goal with X: eval_lvalue _ _ _ _ (Eaddrof _ _) _ _ _ |- _ => inv X end].
        match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ =>
          destruct (path_eval ge e le m _ _ _ _ X _ _ _ PT0) as (_ & o4 & LR & OE) end.
        inv LR. match goal with X: eval_expr _ _ _ _ _ _ |- _ => inv X end;
          [ | match goal with X: eval_lvalue _ _ _ _ (Etempvar _ _) _ _ _ |- _ => inv X end].
        match goal with X: _ ! y = Some _ |- _ => rewrite LY in X; inv X end.
        apply in_map_iff in I. destruct I as ([i1 i2] & <- & I).
        exists ofs, (i1, i2), (x - d), ty, att. split; auto.
        split; [rewrite N2; f_equal; unfold sem_cast in CV; simpl in CV; destruct Archi.ptr64; inv CV; reflexivity | ].
        split; auto. split; auto. split.
        + unfold covers in *. cbn [fst snd] in *. rewrite andb_true_iff, Z.leb_le, Z.ltb_lt in *. lia.
        + rewrite OE; [lia | ]. cbn [typeof].
          assert (RO: root_ok ge (Ederef (Etempvar y t2) t1) = true) by (destruct (path_root _ _ _ _ _ PT0) as [[X _] | [X _]]; exact X).
          unfold root_ok in RO. simpl in RO. apply Z.leb_le in RO.
          destruct TA as (n9 & SO9 & N9). unfold out_type in OT. rewrite SO9 in OT.
          destruct (nth_error ps n9) as [[ | | | | t9 a9 | | | | ] | ] eqn:NT; inv OT.
          destruct (co_target _ _ _ _ _ _ _ _ WC _ SO9) as [QN | (b1 & o1 & targs & tres1 & cc1 & ty0' & a'' & N1 & _ & FT & N3 & H1 & _)];
            [exfalso; eapply QN; eauto | ].
          rewrite BODY in FT. inv FT. rewrite NT in N3. inv N3. rewrite N9 in N1. inv N1.
          destruct H1 as [-> | H1]; [rewrite Ptrofs.unsigned_zero, Z.add_0_l; exact RO | exact H1].
Qed.

(** If what the callee leaves there comes from none of its arguments, no tracked pointer is left. *)

Lemma refreshed_ok: refreshes sg' = true -> forall b' b x, target sg' args b' -> ptr_at m1 b' b x -> ~ T b.
Proof.
  intros RF b' b x TG PT TB. destruct (rp_memory _ _ _ _ _ _ _ _ RP b' b) as (_ & _ & Z); [apply ptr_in_at; eauto | ].
  destruct (Z TB) as [[Z1 _] | [_ (j & b1 & o & C & _)]]; [contradiction | ].
  unfold refreshes in RF. destruct (sig_out sg'); [ | discriminate].
  destruct (comes_from_cases _ _ C) as [SR | (SR & md & N1 & H)]; rewrite SR in RF; [discriminate | ].
  rewrite forallb_forall in RF. specialize (RF _ (nth_error_In _ _ N1)). rewrite H in RF. discriminate.
Qed.

Lemma notes_called: forall h l, In (sg', h) l -> mem_ok m1 ->
  notes_ok (after_call sg ps vars temps ge vp optid a al l Q) m1.
Proof.
  intros h l IN MO1 c I. unfold after_call, notes_call in I. cbn [noted notes] in I. apply in_app_iff in I.
  destruct I as [I | I].
- destruct l as [ | [sg0 h0] [ | ]]; try contradiction. destruct IN as [E | []]. inv E.
  rewrite !in_app_iff in I. destruct I as [I | [I | I]]; [apply splits_ok; auto | | ].
  2: { unfold fresh_again in I. destruct (refreshes sg') eqn:RF; [ | contradiction]. apply in_map_iff in I. destruct I as (i & <- & I1).
    intros b' o x b TA C1 P1. destruct (renewed_place _ _ _ _ I1 C1 TA) as (n & o3 & i1 & x1 & ty & att & SO & NA & _).
    exact (refreshed_ok RF b' b _ (ex_intro _ n (ex_intro _ o3 (conj SO NA))) P1). }
  unfold parts_again in I. destruct (_ && _) eqn:PA; [ | contradiction]. destruct I as [<- | []].
  rewrite !andb_true_iff in PA. destruct PA as [[RF _] CV]. rewrite forallb_forall in CV.
  intros b' o i j x y b TA I1 _ _ C1 _ P1 _. apply CV, range_in_true in I1.
  destruct (renewed_place _ _ _ _ I1 C1 TA) as (n & o3 & i1 & x1 & ty & att & SO & NA & _).
  exact (refreshed_ok RF b' b _ (ex_intro _ n (ex_intro _ o3 (conj SO NA))) P1).
- apply filter_In in I. destruct I as [I ST]. rewrite forallb_forall in ST. specialize (ST _ IN). cbn [fst] in ST.
  eapply fact_kept; [apply NK; exact I | ]. intros b' b x AB PT TB.
  destruct (rp_memory _ _ _ _ _ _ _ _ RP b' b) as (_ & _ & Z); [apply ptr_in_at; eauto | ].
  assert (FAR: forall okv, match sig_out sg' with
      | None => true
      | Some n => match nth_error al n with
                  | Some an => match cl false an with Local y => okv y | _ => false end
                  | None => false end end = true -> target sg' args b' -> exists y ty, okv y = true /\ e!y = Some (b', ty)).
  { intros okv F (n & o & SO & N1). rewrite SO in F. destruct (nth_error al n) as [an | ] eqn:AN; [ | discriminate].
    destruct (arg_value _ _ _ _ N1 AN) as (FT & _). destruct (cl false an); try discriminate.
    simpl in FT. destruct FT as (ty & FT). eauto. }
  assert (NOWN: (exists y ty, e!y = Some (b', ty)) -> ~ target sg vargs b').
  { intros L TG. eapply FRESH; [exact L | ]. eapply target_valid; eauto. }
  destruct c; simpl in ST, AB.
  + split; [ | discriminate]. destruct (Z TB) as [[_ O] | [TG _]]; auto. exfalso.
    destruct (FAR _ ST TG) as (y & ty & _ & EY). eapply NOWN; eauto.
  + destruct AB as (j & o & N1).
    assert (NO: ~ own_var e b') by (intros L; eapply FRESH; eauto; eapply co_args; eauto).
    assert (PB: P b') by (eapply holder_private; [exact MO1 | exact PT | exact TB | exact NO]).
    assert (X: ptr_at m b' b x) by (eapply calm_call; eauto). split; auto. apply ptr_in_at; eauto.
  + split; [ | discriminate]. destruct (Z TB) as [[_ O] | [TG _]]; auto. exfalso.
    destruct (FAR _ ST TG) as (y & ty & NE & EY). destruct AB as [TG2 | (ty2 & EX)]; [eapply NOWN; eauto | ].
    apply negb_true_iff, Pos.eqb_neq in NE. apply NE. eapply APART; eauto.
  + contradiction.
  + contradiction.
  + assert (NO: ~ own_var e b') by (intros L; eapply NOWN; eauto).
    assert (PB: P b') by (eapply holder_private; [exact MO1 | exact PT | exact TB | exact NO]).
    assert (X: ptr_at m b' b x) by (eapply calm_call; eauto). split; auto. apply ptr_in_at; eauto.
  + assert (NO: ~ own_var e b') by (intros L; eapply NOWN; eauto).
    assert (PB: P b') by (eapply holder_private; [exact MO1 | exact PT | exact TB | exact NO]).
    assert (X: ptr_at m b' b x) by (eapply calm_call; eauto). split; auto. apply ptr_in_at; eauto.
Qed.

Lemma lasts_called: forall h l, In (sg', h) l ->
  lasts_ok (notes (after_call sg ps vars temps ge vp optid a al l Q)) (set_opttemp optid v le).
Proof.
  intros h l IN x b o X TB.
  assert (KEPT: forall c, (c = Lasts x \/ c = Ours x) -> In c (notes (after_call sg ps vars temps ge vp optid a al l Q)) ->
    In c (notes Q) /\ le!x = Some (Vptr b o)).
  2: { split; intros I; apply KEPT in I; auto; destruct I as [I Y]; destruct (LK _ _ _ Y TB); auto. }
  intros c C I. unfold after_call, notes_call in I. cbn [noted notes] in I. apply in_app_iff in I.
  destruct I as [I | I].
- exfalso. destruct l as [ | [sg0 h0] [ | ]]; try contradiction.
  { rewrite !in_app_iff in I. destruct I as [I | [I | I]].
    - unfold splits in I.
      repeat match type of I with In _ (match ?x with _ => _ end) => destruct x; try contradiction end.
      destruct I as [<- | []]; destruct C; discriminate.
    - unfold parts_again in I. destruct (_ && _); [destruct I as [<- | []]; destruct C; discriminate | contradiction].
    - unfold fresh_again in I. destruct (refreshes _); [ | contradiction]. apply in_map_iff in I. destruct I as (i & <- & _). destruct C; discriminate. }
- apply filter_In in I. destruct I as [I ST]. rewrite forallb_forall in ST. specialize (ST _ IN).
  assert (N1: not_set optid x = true) by (destruct C; subst c; exact ST). split; auto. rewrite <- X. destruct optid as [y | ]; simpl in *; auto.
  apply negb_true_iff, Pos.eqb_neq in N1. symmetry. apply PTree.gso; auto.
Qed.

(** The callee releases one pointer of the variable for the result. The others are different, so they are still valid. *)

Lemma others_left_ok: forall i x b' o b, mem_ok m1 -> In i (others_left sg ps vars temps ge al sg' Q) -> covers x i = true -> target_at sg vargs b' o ->
  ptr_at m1 b' b (Ptrofs.unsigned o + x) -> T b -> kept m0 m1 b.
Proof.
  intros i x b' o b MO1 I C TA PT TB. unfold others_left in I. destruct (released_slot _ _ _ _ _ _ _ _) as [i0 | ] eqn:RS; [ | contradiction].
  apply filter_In in I. destruct I as [I DS]. apply andb_true_iff in DS. destruct DS as [DS OS]. apply range_in_true in OS.
  unfold released_slot in RS. destruct (_ && _) eqn:HD in RS; [ | discriminate].
  rewrite !andb_true_iff in HD. destruct HD as [[HD NO] CA]. apply has_true, NK in HD.
  destruct (filter _ _) as [ | [md y] [ | ]] eqn:FI; try discriminate.
  destruct (_ && _) eqn:CL in RS; [ | discriminate]. apply andb_true_iff in CL. destruct CL as [CL LD].
  destruct y as [ | | | | | | | | | | | y fd1 ty1 | | ]; try discriminate.
  destruct (field sg ps vars temps ge (Efield y fd1 ty1)) as [[i1 t1] | ] eqn:FD; [ | discriminate].
  destruct (range_in _ i1) eqn:RI; inv RS. apply range_in_true in RI.
  assert (NW: ~ own_var e b') by (intros L; eapply FRESH; [exact L | ]; eapply target_valid; eauto using at_target).
  assert (PM: ptr_at m b' b (Ptrofs.unsigned o + x)).
  { eapply calm_call; [exact CA | | exact PT | exact TB]. eapply holder_private; [exact MO1 | exact PT | exact TB | exact NW]. }
  eapply kept_trans.
  { destruct (whole_in Q) eqn:W; [eapply knows_whole; eauto; unfold whole_in in W; destruct (rel Q); congruence | eapply kn_sound; eauto]. }
  intros z k q PE. eapply rp_frees; eauto. intros (j & b1 & o1 & N1 & N2 & R).
  destruct (arg_expr _ _ _ N2) as (aj & N3). pose proof (in_combine_nth _ _ _ _ _ _ _ N1 N3) as IN.
  assert (I2: In (PDrop, aj) ((md, Efield y fd1 ty1) :: nil)) by (rewrite <- FI; apply filter_In; auto).
  destruct I2 as [I2 | []]. inv I2.
  destruct (arg_value _ _ _ _ N2 N3) as (F & v2 & ty2 & EV & CV). apply cast_ptr in CV. subst v2.
  apply (cle_fits _ _ _ _ _ _ _ _ _ _ CL) in F. simpl in F.
  destruct R as [-> | [PR _]]; [ | unfold private_here in PR; tauto].
  inv EV. destruct (field_place _ _ _ _ _ _ _ _ MO TO ltac:(eassumption) FD) as (-> & o2 & d & TA2 & -> & OE).
  destruct (target_at_one _ _ _ _ TA2 TA) as [<- <-].
  match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end;
    try (unfold loads in LD; cbn [typeof] in *; match goal with X: access_mode _ = _ |- _ => rewrite X in LD; discriminate end).
  match goal with X: Mem.loadv _ _ _ = Some (Vptr b o1) |- _ => apply load_at in X; rename X into P0 end. rewrite OE in P0.
  cbn [typeof] in *. match goal with X: access_mode _ = By_value _ |- _ => pose proof (by_value_size ge _ _ X) as SZ end.
  unfold disjoint in DS. unfold covers in C. cbn [fst snd] in DS. rewrite andb_true_iff, Z.leb_le, Z.ltb_lt in C.
  rewrite orb_true_iff, !Z.leb_le in DS.
  refine (HD loc o2 _ _ d x b TA2 RI OS _ _ _ P0 PM TB).
  - intros <-. cbn [fst snd] in *. lia.
  - unfold covers. cbn [fst snd]. rewrite andb_true_iff, Z.leb_le, Z.ltb_lt. pose proof (size_chunk_pos chunk). lia.
  - unfold covers. rewrite andb_true_iff, Z.leb_le, Z.ltb_lt. exact C.
Qed.

Lemma knows_call: forall h l, In (sg', h) l -> mem_ok m1 -> hands_ok sg ps vars temps ge Q al sg' = true \/ drops_any sg' = false ->
  knows (after_call sg ps vars temps ge vp optid a al l Q) m1 (set_opttemp optid v le).
Proof.
  intros h l IN MO1 HO.
  assert (NEED: forall j, nth_error (sig_params sg') j = Some PDrop -> hands_ok sg ps vars temps ge Q al sg' = true).
  { intros j N1. destruct HO as [HO | HO]; [exact HO | exfalso]. unfold drops_any in HO.
    assert (Z: existsb (fun m => match m with PDrop => true | _ => false end) (sig_params sg') = true)
      by (apply existsb_exists; exists PDrop; split; [eapply nth_error_In; eauto | reflexivity]).
    congruence. }
  pose proof (after_mode _ _ IN) as MD. pose proof (lasts_called _ _ IN) as LS. pose proof (notes_called _ _ IN MO1) as NS.
  unfold after_call in *. cbn [noted notes] in LS, NS. apply knows_noted. apply knows_and_sound.
  2: { apply untracked_ok. exact NS. }
  clear NS. apply knows_and_valid.
  2: { intros x b o I X TB. apply mem_steadfast; auto. eapply LS; eauto. apply lasting_in; exact I. }
  clear LS.
  destruct (forallb (fun x => releases_none sg vars temps al (fst x)) l) eqn:RN.
- (* nothing is released *)
  rewrite forallb_forall in RN. specialize (RN _ IN). cbn [fst] in RN.
  assert (KE: forall b, T b -> kept m m1 b).
  { intros b TB x k q PE. eapply rp_frees; eauto. intros (j & b1 & o & N1 & N2 & R).
    destruct (arg_expr _ _ _ N2) as (aj & N3). pose proof (dropped_ok _ _ _ _ _ N1 N2 N3 R TB) as A.
    unfold releases_none in RN. rewrite forallb_forall in RN.
    specialize (RN _ (in_combine_nth _ _ _ _ _ _ _ N1 N3)). cbn [fst snd] in RN.
    assert (A': allows T P sg vargs m0 Clean b) by (eapply le_allows; eauto). exact (A' TB). }
  assert (OTHER: forall x, not_set optid x = true -> (set_opttemp optid v le)!x = le!x).
  { intros x NS. destruct optid as [y | ]; simpl in *; auto. apply negb_true_iff, Pos.eqb_neq in NS. apply PTree.gso; auto. }
  constructor; cbn [rel valid sound spared]; auto.
  + intros x b o I X TB. apply filter_In in I. destruct I as [I NS]. rewrite OTHER in X by auto.
    eapply kept_trans; [ | apply KE; auto]. eapply kn_valid; eauto.
  + intros i x b' o b I C TA PT TB. pose proof (at_target _ _ _ _ TA) as TG.
    apply in_app_iff in I. destruct I as [I | I].
    2: { exfalso. unfold refreshed in I. destruct l as [ | [sg0 h0] [ | ]]; try contradiction. destruct IN as [E | []]. inv E.
      destruct (refreshes sg') eqn:RF; [ | contradiction].
      destruct (renewed_place _ _ _ _ I C TA) as (n & o3 & i1 & x1 & ty & att & SO & NA & _).
      exact (refreshed_ok RF b' b _ (ex_intro _ n (ex_intro _ o3 (conj SO NA))) PT TB). }
    destruct (_ || _) eqn:CA; [ | contradiction].
    apply orb_true_iff in CA. eapply kept_trans; [ | apply KE; auto]. destruct CA as [CA | CA].
    * rewrite forallb_forall in CA. specialize (CA _ IN). cbn [fst] in CA.
      eapply kn_sound; eauto. eapply calm_call; eauto.
      eapply holder_private; [exact MO1 | exact PT | exact TB | ]. intros L. eapply FRESH; [exact L | ]. eapply target_valid; eauto.
    * rewrite !andb_true_iff in CA. destruct CA as [[_ FM] CA].
      rewrite forallb_forall in CA. specialize (CA _ IN). unfold no_out in CA. cbn [fst] in CA.
      eapply firm_ok; eauto.
      destruct (rp_memory _ _ _ _ _ _ _ _ RP b' b) as (_ & _ & Z); [apply ptr_in_at; eauto | ].
      destruct (Z TB) as [[_ O] | [(n & o9 & SO & _) _]]; auto. rewrite SO in CA. discriminate.
  + intros x E NP b TB. destruct (spared Q) as [y | ] eqn:SP; [ | discriminate].
    destruct (not_set optid y) eqn:NS; inv E.
    eapply kept_trans; [ | apply KE; auto]. eapply kn_spared; eauto. intros b0 o0. rewrite <- OTHER by auto. apply NP.
- destruct l as [ | [sg0 h0] [ | ]]; try (apply knows_little; exact MD).
  destruct IN as [E | []]. inv E. destruct (either sg') eqn:EI.
  + (* released, or given back *)
    assert (SO: exists j, sig_result sg' = RMoveOf j /\ nth_error (sig_params sg') j = Some PDrop).
    { unfold either in EI. destruct (sig_result sg'); try discriminate. destruct (sig_out sg'); try discriminate.
      exists n. destruct (nth_error _ n) as [[] | ]; try discriminate. auto. }
    destruct SO as (j & SR & SD).
    destruct optid as [y | ]; [ | apply knows_little; exact MD].
    constructor; cbn [rel valid sound spared]; auto; try (intros; contradiction).
    * intros x b o I X TB. destruct I as [<- | []]. cbn [set_opttemp] in X. rewrite PTree.gss in X. inv X.
      eapply kept_trans; [ | eapply se_result; eauto].
      eapply lent_valid; eauto; [eapply rp_result; eauto | ].
      intros j0 C. unfold comes_from in C. rewrite SR in C. simpl in C. apply Nat.eqb_eq in C. congruence.
    * intros x E NP b TB. destruct (whole_in Q) eqn:W; inv E.
      eapply kept_trans; [eapply knows_whole; eauto; unfold whole_in in W; destruct (rel Q); congruence | ].
      eapply se_null; eauto. intros b0 o0 ->. eapply NP. cbn [set_opttemp]. apply PTree.gss.
  + destruct (refreshes sg') eqn:RF.
    { rewrite orb_true_r. constructor; cbn [rel valid sound spared]; auto; try (intros; first [contradiction | discriminate]).
      intros i x b' o b I C TA PT TB. exfalso.
      destruct (renewed_place _ _ _ _ I C TA) as (n & o3 & i1 & x1 & ty & att & SO & NA & _).
      exact (refreshed_ok RF b' b _ (ex_intro _ n (ex_intro _ o3 (conj SO NA))) PT TB). }
    rewrite orb_false_r. destruct (renews sg') eqn:RW.
    2: { constructor; cbn [rel valid sound spared]; auto; try (intros; first [contradiction | discriminate]).
      intros i x b' o b I C TA PT TB. destruct (unharmed _ _ _ _) eqn:UH; [eapply unharmed_ok; eauto; eapply at_target; eauto | eapply others_left_ok; eauto]. }
    constructor; cbn [rel valid sound spared]; auto; try (intros; first [contradiction | discriminate]).
    intros i x b' o b I C TA PT TB. pose proof (at_target _ _ _ _ TA) as TG.
    destruct (renewed_place _ _ _ _ I C TA) as (n & o3 & i1 & x1 & ty & att & SO & NA & TN & I1 & C1 & OX). rewrite <- OX in PT. clear I C.
    assert (TG': target sg' args b') by (exists n, o3; auto).
    eapply kept_trans; [ | eapply se_sound; eauto].
    destruct (renews_out _ RW) as (n0 & _ & _ & ND).
    eapply lent_valid; eauto.
    * destruct (rp_memory _ _ _ _ _ _ _ _ RP b' b) as (_ & _ & Z); [apply ptr_in_at; eauto | ].
      destruct (Z TB) as [[Z1 _] | [_ Z1]]; [contradiction | exact Z1].
    * intros j0 C0. unfold comes_from in C0.
      destruct (renews_out _ RW) as (n2 & S2 & RO & R2). rewrite RO in C0. simpl in C0.
      destruct (nth_error _ j0) as [[] | ]; try discriminate; auto. simpl in C0.
      destruct (moving_out _ C0) as (n3 & S3 & _ & R3). congruence.
Qed.

End CALL.

(** *** Continuations *)

(** What must be known where a continuation is entered normally, with [break], or with
  [continue]. *)

Definition entries : Type := (know -> Prop) * (know -> Prop) * (know -> Prop).

Definition accept (en: entries) (r: outcome) : Prop :=
  (forall M, nrm r = Some M -> fst (fst en) M) /\ (forall M, brk r = Some M -> snd (fst en) M)
  /\ (forall M, cnt r = Some M -> snd en M).

(** A loop runs. [I] is known at its start, and [m1] before its second part. *)

Definition looping (after: know -> Prop) (s1 s2: statement) (I m1: know) (r1 r2: outcome) : Prop :=
  flw s1 I = Some r1 /\ flw s2 m1 = Some r2
  /\ ole (nrm r1) m1 = true /\ ole (cnt r1) m1 = true /\ ole (nrm r2) I = true
  /\ (forall M, brk r1 = Some M -> after M) /\ (forall M, brk r2 = Some M -> after M).

Fixpoint enters (k: cont) : entries :=
  match k with
  | Kseq s k =>
      (fun M => exists M' r, kle M M' = true /\ flw s M' = Some r /\ accept (enters k) r,
       snd (fst (enters k)), snd (enters k))
  | Kloop1 s1 s2 k =>
      let next M := exists I m1 r1 r2, kle M m1 = true /\ looping (fst (fst (enters k))) s1 s2 I m1 r1 r2 in
      (next, fst (fst (enters k)), next)
  | Kloop2 s1 s2 k =>
      (fun M => exists I m1 r1 r2, kle M I = true /\ looping (fst (fst (enters k))) s1 s2 I m1 r1 r2,
       fst (fst (enters k)), fun _ => True)
  | Kswitch k => (fst (fst (enters k)), fst (fst (enters k)), snd (enters k))
  | _ => (fun M => done sg ps ge M = true, fun _ => True, fun _ => True)
  end.

Lemma omax_some: forall a b M, (a = Some M \/ b = Some M) ->
  exists M', omax a b = Some M' /\ kle M M' = true.
Proof using.
  intros a b M [-> | ->]; [destruct b | destruct a]; simpl; eexists; split; try reflexivity;
  auto using kle_refl, kjoin_l, kjoin_r.
Qed.

(** Knowing more is fine too. *)

Lemma enters_down: forall k M M', kle M M' = true ->
  (fst (fst (enters k)) M' -> fst (fst (enters k)) M)
  /\ (snd (fst (enters k)) M' -> snd (fst (enters k)) M)
  /\ (snd (enters k) M' -> snd (enters k) M).
Proof.
  induction k; intros M M' L; simpl; eauto using done_down; destruct (IHk _ _ L) as (A & B & C);
  repeat split; auto.
- intros (M1 & r & X & Y). exists M1, r. split; auto. eapply kle_trans; eauto.
- intros (I & m1 & r1 & r2 & X & Y). exists I, m1, r1, r2. split; auto. eapply kle_trans; eauto.
- intros (I & m1 & r1 & r2 & X & Y). exists I, m1, r1, r2. split; auto. eapply kle_trans; eauto.
- intros (I & m1 & r1 & r2 & X & Y). exists I, m1, r1, r2. split; auto. eapply kle_trans; eauto.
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

Lemma accept_part: forall k r1 r, part_of both r1 r -> accept (enters k) r -> accept (enters k) r1.
Proof. induction 1; intros AC; auto; apply accept_both in AC; tauto. Qed.

Lemma flow_loop: forall s1 s2 M r k, flw (Sloop s1 s2) M = Some r -> accept (enters k) r ->
  exists I m1 r1 r2, kle M I = true /\ looping (fst (fst (enters k))) s1 s2 I m1 r1 r2.
Proof.
  intros s1 s2 M r k FL AC.
  assert (TRY: forall I,
    (if kle M I then match flw s1 I with
       | Some r1 => match flw s2 (middle r1) with Some r2 => ends_loop I r1 r2 | None => None end
       | None => None end else None) = Some r ->
    exists I m1 r1 r2, kle M I = true /\ looping (fst (fst (enters k))) s1 s2 I m1 r1 r2).
  { intros I X. destruct (kle M I) eqn:LE; [ | discriminate].
    destruct (flw s1 I) as [r1 | ] eqn:F1; [ | discriminate].
    destruct (flw s2 (middle r1)) as [r2 | ] eqn:F2; [ | discriminate].
    unfold ends_loop in X. destruct (ole (nrm r2) I) eqn:O; [ | discriminate]. inv X.
    exists I, (middle r1), r1, r2. split; auto. unfold looping. split; auto. split; auto.
    destruct AC as (A & _). simpl in A.
    split. { unfold middle, ole. destruct (nrm r1), (cnt r1); simpl; auto using kjoin_l, kle_refl. }
    split. { unfold middle, ole. destruct (nrm r1), (cnt r1); simpl; auto using kjoin_r, kle_refl. }
    split; auto. split; intros M1 B1;
    destruct (omax_some (brk r1) (brk r2) M1) as (M2 & Y & L); auto; eapply enters_down; eauto. }
  cbn [flow] in FL.
  match type of FL with match ?a with _ => _ end = _ => destruct a eqn:X1 end.
  { inv FL. exact (TRY _ X1). }
  match type of FL with match ?a with _ => _ end = _ => destruct a eqn:X0 end.
  { inv FL. destruct (existsb _ _); [exact (TRY _ X0) | discriminate]. }
  match type of FL with match ?a with _ => _ end = _ => destruct a eqn:X6 end.
  { inv FL. destruct (existsb is_fresh _); [exact (TRY _ X6) | discriminate]. }
  match type of FL with match ?a with _ => _ end = _ => destruct a eqn:X2 end.
  { inv FL. exact (TRY _ X2). }
  match type of FL with match ?a with _ => _ end = _ => destruct a eqn:X3 end.
  { inv FL. exact (TRY _ X3). }
  match type of FL with match ?a with _ => _ end = _ => destruct a eqn:X4 end.
  { inv FL. exact (TRY _ X4). }
  match type of FL with match ?a with _ => _ end = _ => destruct a eqn:X5 end.
  { inv FL. exact (TRY _ X5). }
  exact (TRY _ FL).
Qed.

Lemma ole_some: forall o I M, ole o I = true -> o = Some M -> kle M I = true.
Proof using. intros; subst; auto. Qed.

(** *** The run *)

Lemma runs_over: forall o f1 e1 le k n s1 s, let K1 := Kcall o f1 e1 le k in
  runs ge K1 n s1 s -> over K1 (cont_in s1) -> over K1 (cont_in s).
Proof using. intros * R. induction R; auto. intros O. apply IHR. eapply step_over; eauto. Qed.

(** What holds when the function returns. *)

Definition leaves (m': mem) : Prop :=
  still m' /\ (moving sg = true -> partner sg ps <> None -> bare m' \/ emptied m') /\ (renews sg = true -> forall i b' o b x, In i (own_slots sg ps ge) -> covers x i = true ->
    target_at sg vargs b' o -> ptr_at m' b' b (Ptrofs.unsigned o + x) -> T b -> kept m0 m' b).

Definition good (t: state) : Prop :=
  (forall b, touches tab p t b -> T b -> fine (mem_of t) b)
  /\ (forall v m', t = Returnstate v K m' -> leaves m').

Lemma leave: forall M m le m', knows M m le -> notes_ok M m -> still m -> done sg ps ge M = true ->
  Mem.free_list m (blocks_of_env ge e) = Some m' -> leaves m'.
Proof.
  intros * KN NK ST D FL. pose proof (free_list_at _ _ _ FL) as AT.
  unfold done in D. apply andb_true_iff in D. destruct D as [D D2]. split; [ | split].
- intros b' b x PB NT ID PT TB. eapply ST; eauto.
- intros MV PN. rewrite MV in D2. simpl in D2. destruct (partner sg ps); [ | congruence].
  apply orb_true_iff in D2. destruct D2 as [D2 | D2]; apply has_true, NK in D2; [left | right].
  + intros b' b x TG PT. eapply D2; eauto.
  + intros j0 b' o ty a PJ NT NV b x R PT. eapply D2; eauto.
- intros RW i b' o b x I C TG PT TB x0 k q PE. eapply leave_keeps; [exact FL | | ].
  { intros id ty EX. eapply FRESH; [exists id, ty; exact EX | ]. eapply co_tracked; eauto. }
  rewrite RW, !orb_true_iff in D. destruct D as [[D | D] | D]; [discriminate | | ].
  + eapply knows_whole; eauto. unfold whole_in in D. destruct (rel M); congruence.
  + apply andb_true_iff in D. destruct D as [_ D]. rewrite forallb_forall in D. eapply kn_sound; eauto. apply range_in_true. auto.
Qed.

Lemma set_keeps: forall id v le, param_kept sg vargs vp le -> may_set vp id = true ->
  param_kept sg vargs vp (PTree.set id v le).
Proof using.
  intros id v le PK MS x E. rewrite PTree.gso; auto. unfold may_set in MS. rewrite E in MS.
  intros <-. rewrite Pos.eqb_refl in MS. discriminate.
Qed.

Lemma lasts_weaken: forall K1 K2 le, kle K1 K2 = true -> lasts_ok (notes K1) le -> lasts_ok (notes K2) le.
Proof using. intros * L LK x b o X TB. destruct (LK _ _ _ X TB) as [A B]. split; [intros I; apply A | intros I; apply B]; eapply kle_notes; eauto. Qed.

Lemma lasts_test: forall Q le a x, lasts_ok (notes Q) le -> lasts_ok (notes (after_test x a Q)) le.
Proof using.
  unfold after_test; intros * LK. destruct (Leaks.null_if x a) as [y | ]; auto.
  destruct (spared Q) as [z | ]; auto. destruct (Pos.eqb y z); auto.
Qed.

Lemma notes_set_ok: forall Q m id a, notes_ok Q m -> notes_ok (after_set sg ps vars temps ge id a Q) m.
Proof using.
  intros * NK c I. cbn [after_set notes] in I. unfold notes_set in I. rewrite !in_app_iff in I. destruct I as [I | [I | I]].
- destruct (lasts _ _ _ _ _ _); [ | contradiction]. destruct I as [<- | []]. exact Logic.I.
- destruct (_ && _); [ | contradiction]. destruct I as [<- | []]. exact Logic.I.
- apply filter_In in I. apply NK; tauto.
Qed.

Lemma lasts_assigned: forall Q le a1 a2, lasts_ok (notes Q) le ->
  lasts_ok (notes (after_assign sg ps vars temps ge a1 a2 Q)) le.
Proof using.
  intros * LK x b o X TB.
  assert (KEPT: forall c, (c = Lasts x \/ c = Ours x) -> In c (notes (after_assign sg ps vars temps ge a1 a2 Q)) -> In c (notes Q)).
  2: { destruct (LK _ _ _ X TB). split; intros I; apply KEPT in I; auto. }
  intros c C I. unfold after_assign, notes_assign in I. cbn [noted notes] in I.
  destruct (tidy _ _ _ _ _ _ a1 a2).
- rewrite !in_app_iff in I. destruct I as [I | [I | [I | [I | I]]]]; auto; exfalso.
  + destruct (whole _ _ _ _ a1); [destruct I as [<- | []]; destruct C; discriminate | contradiction].
  + destruct (empties _ _ _ _ _ a1); [destruct I as [<- | []]; destruct C; discriminate | contradiction].
  + unfold fresh_store in I. destruct (field _ _ _ _ _ a1) as [[i t] | ]; [ | contradiction]. destruct (_ && _); [destruct I as [<- | []]; destruct C; discriminate | contradiction].
  + destruct a1; try contradiction. destruct (vars i); [destruct I as [<- | []]; destruct C; discriminate | contradiction].
- apply filter_In in I. tauto.
Qed.

Theorem body_careful: forall n, (n <= N)%nat -> forall s k le m t M r,
  runs ge K n (State f s k e le m) t ->
  ok s = true -> cont_ok sg vars temps callees f K k -> mem_ok m -> tmp_ok m le ->
  knows M m le -> notes_ok M m -> lasts_ok (notes M) le -> still m -> param_kept sg vargs vp le ->
  param_kept sg vargs vw le -> written s k m le -> flw s M = Some r -> accept (enters k) r -> good t.
Proof.
  induction n as [n IH] using (well_founded_induction lt_wf).
  intros LN s k le m t M r R OK CK MO TO MD NK LK ST PK PW WO FL AC. inv R.
  { split; [ | discriminate]. intros b TT TB. inv TT. simpl. eapply statement_fine; eauto. }
  match goal with X: loose_step _ _ _ _ |- _ => rename X into STEP end.
  match goal with X: runs _ _ _ _ _ |- _ => rename X into R end.
  assert (GO: forall s1 k1 le1 m1 M1 r1, s2 = State f s1 k1 e le1 m1 ->
    ok s1 = true -> cont_ok sg vars temps callees f K k1 -> mem_ok m1 -> tmp_ok m1 le1 ->
    knows M1 m1 le1 -> notes_ok M1 m1 -> lasts_ok (notes M1) le1 -> still m1 -> param_kept sg vargs vp le1 -> flw s1 M1 = Some r1 -> accept (enters k1) r1 -> good t).
  { intros. subst s2.
    edestruct written_step as (PW1 & WO1); [exact VARS | exact WC | exact FRESH | exact APART | exact PARTS | exact SIMPLE | exact BODY | exact STEP | exact OK | exact CK | exact MO | exact TO | exact PW | exact WO | reflexivity | ].
    eapply (IH n0); eauto; lia. }
  assert (SKIP: forall k1 le1 m1 M1, s2 = State f Sskip k1 e le1 m1 ->
    cont_ok sg vars temps callees f K k1 -> mem_ok m1 -> tmp_ok m1 le1 ->
    knows M1 m1 le1 -> notes_ok M1 m1 -> lasts_ok (notes M1) le1 -> still m1 -> param_kept sg vargs vp le1 -> fst (fst (enters k1)) M1 -> good t).
  { intros. eapply GO; eauto. reflexivity.
    repeat split; simpl; intros M2 X; inv X; auto. }
  assert (END: forall v1 m1, s2 = Returnstate v1 K m1 -> done sg ps ge M = true ->
    Mem.free_list m (blocks_of_env ge e) = Some m1 -> good t).
  { intros v1 m1 -> D FRL. apply runs_returned in R. subst t. split.
    - intros b TT. inv TT. match goal with X: accesses _ _ _ |- _ => inv X end.
    - intros v m' E. inv E. eapply leave; eauto. }
  inv_loose STEP; simpl in OK; try discriminate.
- (* assignment *)
  apply andb_true_iff in OK. destruct OK as [OK SPA].
  edestruct assign_keeps as (A & B & C);
    [exact VARS | exact WC | exact FRESH | exact APART | exact PARTS | exact SIMPLE | exact BODY | exact MO | exact TO | eauto .. | ].
  assert (ST1: still m') by (eapply still_assign with (m := m); eauto).
  cbn [flow] in FL.
  match type of FL with (if ?c then _ else _) = _ => destruct c eqn:X; [inv FL | discriminate] end.
  eapply SKIP; [reflexivity | auto .. | eapply knows_assign with (m := m); eauto | eapply notes_assigned with (m := m); eauto | eapply lasts_assigned; eauto | auto | auto | exact (proj1 AC _ eq_refl)].
- (* set *)
  cbn [flow] in FL. destruct (reads_ok _ _ _ _ _ _ _ _ && _) eqn:C; inv FL.
  apply andb_true_iff in C. destruct C as [_ MS].
  eapply SKIP; [reflexivity | auto | auto | | eapply knows_set; eauto | apply notes_set_ok; exact NK | eapply lasts_set; eauto | auto | eapply set_keeps; eauto | exact (proj1 AC _ eq_refl)].
  intros i b0 o X. rewrite PTree.gsspec in X. destruct (peq i id); auto.
  inv X. match goal with X: eval_expr _ _ _ _ _ _ |- _ =>
    destruct (proj1 (class_ok ge T P sg vargs m0 vars temps e VARS Nu fd WC FRESH APART PARTS m le MO TO) _ _ X _ _ eq_refl) end.
  split; auto. eapply cle_fits; eauto.
- (* call *)
  apply andb_true_iff in OK. destruct OK as [NKO OK].
  cbn [flow] in FL. destruct (callees a) as [l | ] eqn:CE; [ | discriminate].
  match type of FL with (if ?c then _ else _) = _ => destruct c eqn:X; [inv FL | discriminate] end.
  rewrite !andb_true_iff in X. destruct X as [[_ HO] MS].
  edestruct CALLEES as ([sg' h] & IN & HF & CF & SF); eauto.
  rewrite forallb_forall in OK, HO. specialize (OK _ IN). specialize (HO _ IN). simpl in OK, HO.
  rewrite !andb_true_iff in HO. destruct HO as [[[HO PO] PSO] APO].
  rewrite !andb_true_iff in OK. destruct OK as [[OK AO] RO].
  assert (RR: forall b0, droppable (private_here P e) sg' vargs0 m b0 -> T b0 -> may_drop P sg vargs m0 b0).
  { intros b0 DR TB. eapply releases with (sg' := sg') (al := al) (args := vargs0); eauto. eapply written_releases; eauto. }
  assert (OWN: forall j aj b1 o b0, nth_error (sig_params sg') j = Some PDrop -> nth_error vargs0 j = Some (Vptr b1 o) -> nth_error al j = Some aj ->
    self_stored sg vars temps aj = true -> (b1 = b0 \/ (private_here P e b1 /\ ptr_in m b1 b0)) -> T b0 -> False).
  { intros j aj b1 o b0 PD NV NA OW RE TB. unfold self_stored in OW. apply andb_true_iff in OW. destruct OW as [_ OW]. apply negb_true_iff in OW.
    eapply released_own with (sg' := sg') (al := al) (args := vargs0); eauto. eapply written_releases; eauto. }
  assert (WC': well_called ge T (private_here P e) (numbers_here ge e Nu) fd0 sg' vargs0 m) by (eapply callee_called; eauto).
  assert (PA: h = true -> plain_args (private_here P e) sg' vargs0).
  { intros HE. subst h. unfold args_ok in AO. simpl in AO.
    rewrite forallb_forall in AO. intros j b0 o NA NO.
    edestruct arg_class as (aj & N1 & _ & F1);
      [exact VARS | exact WC | exact FRESH | exact APART | exact PARTS | exact MO | exact TO | eauto | exact NA | ].
    assert (Q: In (j, aj) (combine (seq O (length al)) al)).
    { eapply in_combine; [ | exact N1]. rewrite nth_error_seq.
      replace (Nat.ltb j (length al)) with true; auto. symmetry. apply Nat.ltb_lt. apply nth_error_Some. congruence. }
    apply AO in Q. simpl in Q. unfold is_out in NO. rewrite NO in Q. simpl in Q.
    apply (cle_fits _ _ _ _ _ _ _ _ _ _ Q) in F1. unfold private_here. simpl in F1. tauto. }
  assert (DJ: parted T (private_here P e) sg' vargs0 m).
  { eapply call_parted with (le := le); eauto. }
  assert (SG: singled ge T fd0 sg' vargs0 m).
  { eapply call_singled with (le := le); eauto. }
  destruct (runs_split_any ge K _ _ _ R optid f e le k)
    as [R1 | (n1 & n2 & v1 & m1 & R1 & R2 & LEN)].
  { eapply cont_over; eauto. } { constructor. }
  + (* still inside *)
    assert (LN': (n0 <= N)%nat) by lia.
    split.
    * intros b TT TB.
      destruct (CF T (private_here P e) (numbers_here ge e Nu) (Kcall optid f e le k) _ _ _ _ b LN' I R1 WC' PA DJ SG TT TB) as [LE KE].
      assert (FI: fine m b).
      { unfold given_ok in HO. apply orb_true_iff in HO. destruct HO as [HO | HO]; [eapply handed_fine; eauto | ].
        rewrite !andb_true_iff in HO. destruct HO as [[DA _] HO].
        destruct (co_tracked _ _ _ _ _ _ _ _ WC' _ TB) as [VB _].
        match goal with X: eval_expr _ _ _ _ a ?vf, Y: Genv.find_funct _ ?vf = Some fd0 |- _ =>
          destruct (DIRECT _ _ _ _ _ DA X Y _ (Kcall optid f e le k) _ _ _ b I R1 TT VB) as [(j & o & NA) | (g & G)] end; [eapply direct_fine; eauto | exfalso].
        destruct (co_globals _ _ _ _ _ _ _ _ WC' _ _ G) as (_ & NT & _). contradiction. } destruct FI as [F1 F2].
      split; auto. intros x kd q PE. apply KE, F2; auto.
    * intros v m' ->. exfalso. apply runs_over in R1; [ | constructor]. apply cont_over in CK.
      apply over_height in R1. apply over_height in CK. simpl in R1. lia.
  + assert (RP: respects_pointers T (private_here P e) (numbers_here ge e Nu) sg' vargs0 m v1 m1).
    { eapply HF; [ | | exact R1 | | ]; eauto. lia. exact I. }
    assert (SE: settles ge T (private_here P e) fd0 sg' vargs0 m v1 m1).
    { eapply SF; [ | | exact R1 | | | | ]; eauto. lia. exact I. }
    assert (ST1: still m1) by (eapply still_call; eauto).
    assert (CM: knows (after_call sg ps vars temps ge vp optid a al l M) m1 (set_opttemp optid v1 le))
      by (eapply knows_call; eauto; first [eapply call_keeps with (m := m) (le := le); eauto; fail | 
        unfold given_ok in HO; rewrite orb_true_iff, !andb_true_iff, negb_true_iff in HO; tauto]).
    assert (CL: lasts_ok (notes (after_call sg ps vars temps ge vp optid a al l M)) (set_opttemp optid v1 le)) by (eapply lasts_called; eauto).
    edestruct (call_keeps ge T P sg vargs m0 vars temps e) with (m := m) (le := le) as (A & B & C & D); eauto.
    assert (CN: notes_ok (after_call sg ps vars temps ge vp optid a al l M) m1) by (eapply notes_called with (m := m) (le := le) (args := vargs0) (v := v1); eauto).
    inversion R2; subst.
    { split.
      - intros b TT. inv TT. match goal with X: accesses _ _ _ |- _ => inv X end.
      - intros v m' E. exfalso. injection E as _ E _. apply cont_over in CK. apply over_height in CK. rewrite <- E in CK. simpl in CK. lia. }
    match goal with X: loose_step _ _ _ _ |- _ => inv_loose X end.
    assert (PK1: param_kept sg vargs vp (set_opttemp optid v1 le)).
    { destruct optid; [eapply set_keeps; eauto | exact PK]. }
    edestruct written_called as (PW1 & WO1); [exact PLAINLY | exact WO | exact PW | exact CE | exact IN | eassumption | eassumption | eassumption | eassumption | eapply converted_extends; eassumption | | exact R1 | exact C | exact D | ]. { exact I. }
    match goal with X: runs _ K _ (State _ _ _ _ _ _) _ |- _ =>
      eapply IH; [ | | exact X | | | | | exact CM | exact CN | exact CL | exact ST1 | exact PK1 | exact PW1 | exact WO1 | reflexivity | ] end; eauto; try lia.
- (* sequence *)
  apply andb_true_iff in OK. destruct OK as [O1 O2]. cbn [flow] in FL.
  destruct (flw s1 M) as [r1 | ] eqn:F1; [ | discriminate].
  assert (CK': cont_ok sg vars temps callees f K (Kseq s0 k)) by (constructor; auto).
  destruct (nrm r1) as [M1 | ] eqn:NR.
  + destruct (flw s0 M1) as [r2 | ] eqn:F2; [ | discriminate]. inv FL.
    apply accept_both in AC. destruct AC as [(_ & A2 & A3) AC2]. simpl in A2, A3.
    eapply GO; eauto. repeat split; simpl; auto. intros M2 X. rewrite NR in X. inv X.
    exists M2, r2. split; auto using kle_refl.
  + inv FL. eapply GO; eauto. destruct AC as (_ & A2 & A3). repeat split; simpl; auto.
    intros M2 X. congruence.
- (* skip, then the rest *)
  apply cont_inside in CK; auto; decompose [and] CK; clear CK. inv FL.
  destruct AC as (A & _). destruct (A _ eq_refl) as (M' & r & L & F & AC).
  eapply GO with (M1 := M'); eauto using knows_weaken, notes_weaken, lasts_weaken.
- apply cont_inside in CK; auto; decompose [and] CK; clear CK. inv FL.
  destruct AC as (_ & _ & A). specialize (A _ eq_refl). simpl in A.
  eapply GO; eauto. reflexivity. repeat split; simpl; intros M2 X; inv X; auto.
- apply cont_inside in CK; auto; decompose [and] CK; clear CK. inv FL.
  destruct AC as (_ & A & _). specialize (A _ eq_refl). simpl in A.
  eapply GO; eauto. reflexivity. repeat split; simpl; intros M2 X; inv X; auto.
- (* if *)
  apply andb_true_iff in OK. destruct OK as [O1 O2]. cbn [flow] in FL.
  destruct (reads_ok _ _ _ _ _ _ _ _); [ | discriminate].
  destruct (flw s1 _) as [r1 | ] eqn:F1; [ | discriminate].
  destruct (flw s0 _) as [r2 | ] eqn:F2; [ | discriminate]. inv FL.
  apply accept_both in AC. destruct AC. destruct b; (eapply GO; [reflexivity | | | | | eapply knows_test | apply notes_test | apply lasts_test | ..]; eauto).
- (* loop *)
  apply andb_true_iff in OK. destruct OK as [O1 O2].
  destruct (flow_loop _ _ _ _ _ FL AC) as (I & m1 & r1 & r2 & L & LP).
  assert (LP' := LP). destruct LP' as (F1 & F2 & L1 & L2 & L3 & B1 & B2).
  eapply GO with (M1 := I); eauto using knows_weaken, notes_weaken, lasts_weaken. constructor; auto.
  repeat split; simpl; auto; intros M1 X; exists I, m1, r1, r2; eauto using ole_some.
- (* the second part of a loop *)
  apply cont_inside in CK; auto; decompose [and] CK; clear CK.
  assert (A: exists I m1 r1 r2, kle M m1 = true /\ looping (fst (fst (enters k0))) s1 s0 I m1 r1 r2).
  { destruct AC as (A1 & _ & A2).
    match goal with X: _ = Sskip \/ _ |- _ => destruct X; subst end; inv FL;
    [exact (A1 _ eq_refl) | exact (A2 _ eq_refl)]. }
  destruct A as (I & m1 & r1 & r2 & L & LP).
  assert (LP' := LP). destruct LP' as (F1 & F2 & L1 & L2 & L3 & B1 & B2).
  eapply GO with (M1 := m1); eauto using knows_weaken, notes_weaken, lasts_weaken. constructor; auto.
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
  { split; [ | discriminate]. intros b TT TB. inv TT. match goal with X: accesses _ _ _ |- _ => inv X end.
    match goal with X: In _ (values_of _) |- _ => destruct X end. }
  match goal with X: loose_step _ _ _ _ |- _ => inv_loose X end;
    try (exfalso; match goal with X: _ = Sskip \/ _ |- _ => destruct X; discriminate end).
  match goal with X: runs _ K _ (State _ _ _ _ _ _) _ |- _ => eapply IH with (M := I); [ | | exact X | ..] end;
    eauto using knows_weaken, notes_weaken, lasts_weaken; try lia. constructor; auto.
  { eapply written_enter_loop. eapply written_skip_loop; eauto. }
  repeat split; simpl; auto; intros M1 X; exists I, m1, r1, r2; eauto using ole_some.
- apply cont_inside in CK; auto; decompose [and] CK; clear CK. inv FL.
  destruct AC as (_ & A & _). eapply SKIP; eauto. apply A; auto.
- cbn [flow] in FL. destruct (done _ _ _ _) eqn:D; [ | discriminate].
  eapply END; eauto. rewrite (cont_call_cont _ _ _ _ _ _ KC _ CK). reflexivity.
- cbn [flow] in FL. destruct (reads_ok _ _ _ _ _ _ _ _ && _) eqn:D; [ | discriminate]. apply andb_true_iff in D. destruct D as [_ D].
  eapply END; eauto. rewrite (cont_call_cont _ _ _ _ _ _ KC _ CK). reflexivity.
- assert (k = K) by (eapply cont_is_call; eauto). subst k. inv FL. destruct AC as (A & _). specialize (A _ eq_refl).
  eapply END; eauto. destruct K; try contradiction; exact A.
- (* switch *)
  rewrite flow_switch in FL. destruct (reads_ok _ _ _ _ _ _ _ _); [ | discriminate].
  destruct (flow_entries sg ps vars temps ge callees vp direct sl false M) as [r1 | ] eqn:FE; [injection FL as <- | discriminate].
  match goal with X: sem_switch_arg _ _ = Some ?z |- _ =>
    destruct (flow_entries_ok sg ps vars temps ge callees vp direct _ _ _ FE z) as (r2 & F2 & PO) end.
  eapply GO; [reflexivity | | constructor; auto | exact MO | exact TO | exact MD | exact NK | exact LK | exact ST | exact PK | exact F2 | ].
  + apply (select_switch_all (fun s => ok s = true)); auto.
    * intros s1 s3 X Y. simpl. rewrite X; auto.
    * revert OK. clear. induction sl; simpl; intros OK; auto. apply andb_true_iff in OK. destruct OK; auto.
  + apply (accept_part _ _ _ PO). destruct AC as (A1 & _ & A3).
    split; [ | split]; cbn [enters fst snd]; intros M1 X.
    * destruct (omax_some (nrm r1) (brk r1) M1 (or_introl X)) as (M2 & Y & L). exact (proj1 (enters_down k _ _ L) (A1 _ Y)).
    * destruct (omax_some (nrm r1) (brk r1) M1 (or_intror X)) as (M2 & Y & L). exact (proj1 (enters_down k _ _ L) (A1 _ Y)).
    * exact (A3 _ X).
- (* the end of a switch *)
  apply cont_inside in CK; auto.
  assert (A: fst (fst (enters k0)) M).
  { destruct AC as (A1 & A2 & _).
    match goal with X: _ = Sskip \/ _ |- _ => destruct X; subst end; inv FL; [exact (A1 _ eq_refl) | exact (A2 _ eq_refl)]. }
  eapply SKIP; eauto.
- (* continue in a switch *)
  apply cont_inside in CK; auto. inv FL. destruct AC as (_ & _ & A). specialize (A _ eq_refl). simpl in A.
  eapply GO; eauto. reflexivity. repeat split; simpl; intros M2 X; inv X; auto.
Qed.

End RUN.

(** ** Functions, and tables of signatures *)

Definition shadows (vars: locals) (x: ident) : bool := match vars x with Some _ => true | None => false end.

Definition inside_with (d: PTree.t unit) (tab: table) (p: program) (x: entry) (f: function) (vp: option ident) : bool :=
  let (sg, helper) := x in
  let st := infer_function sg helper (prog_comp_env p) f (callees_in tab p) in
  let vars := known (prog_comp_env p) f st in
  let parms := type_of_params (fn_params f) in
  match flow sg parms vars (get_temp st) (prog_comp_env p) (callees_in tab p vars) vp (calls_direct d (shadows vars))
          (fn_body f) (first_know sg parms (prog_comp_env p) (fn_params f)) with
  | Some r => match nrm r with Some K => done sg parms (prog_comp_env p) K | None => true end
  | None => false end.

Definition inside_ok (d: PTree.t unit) (tab: table) (p: program) (x: entry) (f: function) : bool :=
  negb (either (fst x)) && (inside_with d tab p x f (out_param (fst x) f) || inside_with d tab p x f None).

(** Functions of the table with a body that fails, or that [Bodies] has not checked. *)

Definition careless (assumed: ident -> bool) (tab: table) (p: program) : list ident :=
  let d := direct_set p in
  flat_map (fun x => match snd x, tab (fst x) with
                     | Gfun (Internal f), Some y =>
                         if negb (assumed (fst x)) && inside_ok d tab p y f then nil else fst x :: nil
                     | _, _ => nil end) (prog_defs p).

(** The function uses tracked memory as it should, in every run. *)

Definition careful_function (tab: table) (p: program) (fd: fundef) (x: entry) : Prop :=
  forall n, careful_for tab p n fd x.

(** The function leaves behind what [settles] says, in every run. *)

Definition settled_function (p: program) (fd: fundef) (x: entry) : Prop :=
  forall n, settled_for p n fd x.

(** The functions that this is assumed of: those that are not proved. *)

Definition settled_except (assumed: ident -> bool) (tab: table) (p: program) : Prop :=
  forall id fd x, In (id, Gfun fd) (prog_defs p) -> tab id = Some x ->
    In id (careless assumed tab p) \/ assumed id || is_library fd = true -> settled_function p fd x.

Section TABLE.

Variables (tab: table) (p: program).
Let ge := globalenv p.

Lemma no_touch_return: forall v k m b, ~ touches tab p (Returnstate v k m) b.
Proof. intros v k m b T. inv T. match goal with X: accesses _ _ _ |- _ => inv X end. Qed.

Lemma external_careful: forall N id ef targs tres cc x,
  In (id, Gfun (External ef targs tres cc)) (prog_defs p) -> tab id = Some x ->
  careful_for tab p N (External ef targs tres cc) x.
Proof.
  intros N id ef targs tres cc x IN TB T P Nu k vargs m j s b LJ KC R WC PA _ _ TT TT'. inv R.
- inv TT. { match goal with X: accesses _ _ _ |- _ => inv X end. }
  match goal with X: forall _ _, _ -> _ -> _ |- _ => destruct (X _ _ IN TB) as (md & A & B) end.
  split; [ | intros x0 k0 q PE; exact PE].
  do 4 eexists. split; [exact A | ]. split; auto. split; eauto.
- match goal with X: loose_step _ _ _ _ |- _ => inv_loose X end.
  match goal with X: runs _ _ _ _ _ |- _ => apply runs_returned in X; subst end.
  exfalso. eapply no_touch_return; eauto.
Qed.

Lemma internal_run: forall N x f,
  (forall id fd x, In (id, Gfun fd) (prog_defs p) -> tab id = Some x ->
     honest_for ge N fd x /\ careful_for tab p N fd x /\ settled_for p N fd x) ->
  function_ok tab p x f = true -> inside_ok (direct_set p) tab p x f = true ->
  forall T P Nu k vargs m j s, (j <= S N)%nat -> is_call_cont k ->
    runs ge k j (Callstate (Internal f) vargs k m) s ->
    well_called ge T P Nu (Internal f) (fst x) vargs m -> (snd x = true -> plain_args P (fst x) vargs) -> parted T P (fst x) vargs m -> singled ge T (Internal f) (fst x) vargs m ->
    (forall b, touches tab p s b -> T b -> lent P (fst x) vargs m b /\ kept m (mem_of s) b)
    /\ (forall v m', s = Returnstate v k m' -> settles ge T P (Internal f) (fst x) vargs m v m').
Proof.
  intros N [sg helper] f IH OK IOK T P Nu k vargs m j s LJ KC R WC PA DJ SG. simpl in WC, PA, DJ, SG |- *.
  unfold function_ok in OK. unfold inside_ok in IOK.
  set (st := infer_function sg helper (prog_comp_env p) f (callees_in tab p)) in *.
  set (vars := known (prog_comp_env p) f st) in *. set (temps := get_temp st) in *.
  rewrite !andb_true_iff in OK. destruct OK as [[[[[O1 O2] O3] O4] O5] O6].
  apply andb_true_iff in IOK. destruct IOK as [EI IOK]. apply negb_true_iff in EI. cbn [fst] in EI, IOK.
  assert (W: exists vp, inside_with (direct_set p) tab p (sg, helper) f vp = true /\ (vp = None \/ vp = out_param sg f)).
  { apply orb_true_iff in IOK. destruct IOK as [IOK | IOK]; eauto. }
  clear IOK. destruct W as (vp & IOK & VP). unfold inside_with in IOK. fold st in IOK. fold vars temps in IOK.
  destruct (flow sg _ vars temps _ (callees_in tab p vars) vp _ (fn_body f) (first_know sg _ _ (fn_params f))) as [r | ] eqn:FL;
    [ | discriminate].
  inv R. { split; [ | discriminate]. intros b TT. inv TT. match goal with X: accesses _ _ _ |- _ => inv X end. }
  match goal with X: loose_step _ _ _ _ |- _ => inv_loose X end.
  match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end.
  match goal with X: alloc_variables _ _ _ _ _ _ |- _ => rename X into AL end.
  destruct (alloc_facts _ _ _ _ _ _ _ _ _ _ _ WC AL) as (FR & AP & VA & PE & PT & VS); auto.
  assert (V: forall x, e!x = None <-> vars x = None).
  { intros x. rewrite (alloc_names _ _ _ _ _ _ AL). unfold empty_env. rewrite PTree.gempty.
    rewrite forallb_forall in O5, O6. split.
    - intros [_ NI]. destruct (vars x) as [c | ] eqn:VX; auto. exfalso. apply NI.
      unfold vars, known, get_vars in VX. simpl in VX. apply PTree.elements_correct in VX. apply O6 in VX.
      apply existsb_exists in VX. destruct VX as ([y ty] & IN & EQ). simpl in EQ.
      apply Pos.eqb_eq in EQ. subst y. apply (in_map fst) in IN. exact IN.
    - intros VX. split; auto. intros IN. unfold var_names in IN. apply in_map_iff in IN.
      destruct IN as ([y ty] & EQ & IN). simpl in EQ. subst y. apply O5 in IN. simpl in IN.
      change (vars x) with (get_vars st x) in VX. rewrite VX in IN. discriminate. }
  match goal with X: runs _ _ _ _ _ |- _ => rename X into R end.
  assert (G: good tab p T P sg vargs m f k s).
  2: { destruct G as [G1 G2]. split; [exact G1 | ]. intros v m' E. destruct (G2 _ _ E) as (L1 & L3 & L2).
    constructor; [ | congruence | congruence | exact L1 | ].
    2: { intros n0 b1 o1 j0 b2 o2 targs tres cc ty a MV SO NV TF PJ NT NJ.
      simpl in TF. unfold type_of_function in TF. injection TF as TF _ _. subst targs.
      destruct L3 as [L3 | L3]; [exact MV | congruence | left | right].
      - intros b x PT1. assert (TG: target sg vargs b1) by (exists n0, o1; auto). exact (L3 b1 b x TG PT1).
      - intros b x R1 PT1. exact (L3 _ _ _ _ _ PJ NT NJ b x R1 PT1). }
    intros n0 b' o targs tres cc ty a i x b RW SO NV TF NT I C PT1 TB.
    simpl in TF. unfold type_of_function in TF. injection TF as TF _ _. subst targs.
    eapply L2; eauto; [ | exists n0; auto]. unfold own_slots. rewrite SO, NT. exact I. }
  assert (W: exists vw, writes_all sg (type_of_params (fn_params f)) vars temps (callees_in tab p vars) ge vw (plain_primitive p vars) (fn_body f) = true
               /\ (vw = None \/ vw = out_param sg f)).
  { unfold fully_written in O3. apply orb_true_iff in O3. destruct O3 as [O3 | O3]; eauto. }
  destruct W as (vw & W & VW).
  refine (body_careful tab p T P Nu sg vargs m vars temps (callees_in tab p vars) (Internal f) f e k N vp (calls_direct (direct_set p) (shadows vars))
    V WC DJ FR AP _ _ eq_refl KC _ _ vw (plain_primitive p vars) (plain_primitive_right p vars e V) n _ _ _ _ _ _ (first_know sg _ _ (fn_params f)) r R O1 _ _ _ _ _ _ _ _
    (param_first vw sg f vargs _ _ VW ltac:(auto) ltac:(eassumption)) (written_first p T P Nu _ sg vargs m _ f vars temps _ vw _ k _ WC PT KC W) FL _).
- apply known_right. reflexivity.
- intros x b0 ty NS X. simpl in NS. unfold not_a_struct in NS. rewrite forallb_forall in NS.
  destruct (alloc_types _ _ _ _ _ _ AL _ _ _ X) as [Y | Y]; [unfold empty_env in Y; rewrite PTree.gempty in Y; discriminate | ].
  apply NS in Y. simpl in Y. rewrite Pos.eqb_refl in Y. simpl in Y. apply negb_true_iff in Y. exact Y.
- intros a l le1 m2 vf fd' tys tres cc C EV FF CF TF.
  destruct (callees_found _ _ _ _ V _ _ _ _ _ _ _ _ _ C EV FF CF TF) as (id & sg' & A & B & D).
  exists sg'; split; auto. eapply IH; eauto.
- intros a le1 m2 vf fd' DA EV FF vargs' k1 m3 n1 s1 b0 KC1 R1 TT VB. unfold calls_direct in DA.
  destruct a as [ | | | | i t0 | | | | | | | | | ]; try discriminate. destruct t0; try discriminate. apply andb_true_iff in DA. destruct DA as [SH DA].
  assert (EN: e!i = None) by (apply V; unfold shadows in SH; destruct (vars i); [discriminate | reflexivity]).
  destruct (named_function _ _ _ _ _ _ _ _ _ _ EV EN FF) as (b1 & FS & FP).
  assert (DM: (prog_defmap p)!i = Some (Gfun fd')).
  { apply (proj2 (Genv.find_def_symbol (program_of_program p) i (Gfun fd'))). exists b1. split; [exact FS | ].
    apply Genv.find_funct_ptr_iff. exact FP. }
  destruct (direct_touches _ _ _ _ _ _ _ _ DA DM KC1 R1) as [X Y]. inv TT; [eapply X; eauto | ].
  exfalso. eapply Y. reflexivity.
- lia.
- constructor.
- constructor; auto.
  + intros b' b0 I. destruct (co_memory _ _ _ _ _ _ _ _ WC _ _ (PT _ _ I)) as (X & Y & _).
    split; auto. split; auto. intros L. eapply FR; eauto.
  + intros x b0 ty c EX VX. destruct (VS _ _ _ EX) as (Y1 & Y2 & Y3). split; auto. split; auto.
    intros b1 I. exfalso. eapply Y3; eauto.
  + intros. eapply alloc_keeps; eauto.
  + intros b' b0 x [N0 | (y & ty & EY & _)] I.
    * eapply (co_numbers _ _ _ _ _ _ _ _ WC); [exact N0 | ]. eapply alloc_variables_at; eauto.
    * exfalso. destruct (VS _ _ _ EY) as (_ & _ & Y3). eapply Y3. apply ptr_in_at; eauto.
- eapply params_fit; eauto.
  { intros i x t b0 o X Y. eapply (co_types _ _ _ _ _ _ _ _ WC); [exact Y | reflexivity | ].
    apply (param_type _ _ _ _ X). }
  { intros i x t b0 o LG X Y. eapply (co_number _ _ _ _ _ _ _ _ WC); eauto. reflexivity.
    apply (param_type _ _ _ _ X). }
  intros id b0 o X. apply undef_temps in X. discriminate.
- apply knows_all. intros b0 _ x k0 q X. eapply alloc_keeps; eauto.
- intros c I. cbn [first_know noted notes] in I. unfold first_notes in I. apply in_app_iff in I. destruct I as [I | I].
  2: { destruct (twofold _ _ _) eqn:TW; [ | contradiction]. destruct I as [<- | []].
    unfold twofold, drops_at in TW. destruct (sig_out sg) as [n0 | ] eqn:SO; [ | discriminate]. apply andb_true_iff in TW. destruct TW as [PD _].
    destruct (nth_error (sig_params sg) n0) as [[] | ] eqn:PN; try discriminate PD.
    intros b' o i1 j1 x y b0 (n1 & SO1 & NV) I1 J1 NE C1 C2 P1 P2. rewrite SO in SO1. inv SO1.
    unfold own_slots in I1, J1. rewrite SO in I1, J1.
    destruct (nth_error (type_of_params (fn_params f)) n1) as [[ | | | | ty9 a9 | | | | ] | ] eqn:NT; try contradiction.
    eapply (SG n1 _ _ _ ty9 a9 b' o i1 j1 x y b0); eauto; try reflexivity; eapply alloc_variables_at; eauto. }
  apply in_flat_map in I. destruct I as (y & _ & I).
  destruct (untaken _ _); [destruct I as [<- | []]; exact Logic.I | contradiction].
- intros x b o X TB. split.
  2: { cbn [first_know noted notes]. unfold first_notes. intros I. apply in_app_iff in I. destruct I as [I | I]; [ | destruct (twofold _ _ _); [destruct I as [I | []]; discriminate | contradiction]].
    apply in_flat_map in I. destruct I as (z & _ & I). destruct (untaken _ _); [destruct I as [I | []]; discriminate | contradiction]. }
  intros I. cbn [first_know noted notes] in I. unfold first_notes in I. apply in_app_iff in I. destruct I as [I | I].
  2: { destruct (twofold _ _ _); [destruct I as [I | []]; discriminate | contradiction]. }
  apply in_flat_map in I.
  destruct I as ([i [y ty]] & J & I). cbn [fst snd] in I. destruct (untaken sg i) eqn:U; [ | contradiction].
  destruct I as [E | []]. inv E.
  assert (NP: nth_error (fn_params f) i = Some (x, ty)).
  { apply In_nth_error in J. destruct J as (q & J). clear - J.
    assert (G: forall (l: list (ident * type)) k q i z, nth_error (combine (seq k (length l)) l) q = Some (i, z) -> nth_error l (i - k) = Some z /\ (k <= i)%nat).
    { induction l as [ | w l IH]; intros k q1 i1 z N; simpl in N; [destruct q1; discriminate | ].
      destruct q1; simpl in N; [inv N; rewrite Nat.sub_diag; auto | ].
      apply IH in N. destruct N as [N L]. split; [ | lia]. replace (i1 - k)%nat with (S (i1 - S k)) by lia. exact N. }
    apply G in J. rewrite Nat.sub_0_r in J. tauto. }
  match goal with Y: bind_parameter_temps _ _ _ = _ |- _ => rewrite (bind_param _ _ _ _ _ _ _ Y ltac:(auto) NP) in X end.
  eapply untaken_safe; eauto.
- intros b' b x _ _ _ PT1 _. eapply alloc_variables_at; eauto.
- eapply param_first; eauto.
- destruct (nrm r) as [M | ] eqn:NR; destruct k; try contradiction; repeat split; simpl; intros M1 E; try exact Logic.I; rewrite NR in E; inv E; exact IOK.
Qed.

(** [malloc] and [free], which CompCert defines, move no pointers. *)

Lemma external_settled: forall ef targs tres cc sg h,
  match ef with EF_malloc => sg = malloc_sig | EF_free => sg = free_sig | _ => False end ->
  settled_function p (External ef targs tres cc) (sg, h).
Proof.
  intros * E n T P Nu k vargs m j v m' _ _ R _ _ _ _. apply runs_run_to in R. apply external_run in R.
  destruct R as (t & X).
  assert (S: (forall b' b x, ptr_at m' b' b x -> ptr_at m b' b x) /\ renews sg = false /\ either sg = false /\ moving sg = false).
  { destruct ef; try contradiction; subst sg; (split; [ | repeat split; reflexivity]); simpl in X; inv X; auto.
    - intros b1 b2 x PT.
      match goal with Y: Mem.store _ _ _ _ _ = _ |- _ => rename Y into ST end.
      destruct (written_at _ _ _ _ _ (Mem.store_mem_contents _ _ _ _ _ _ ST)
                  (fun b o => Mem.perm_store_2 _ _ _ _ _ _ ST b o Cur Readable) _ _ _ PT)
        as [[Z _] | (_ & ofs & q & n0 & Z)].
      + eapply alloc_at; eauto.
      + apply encode_ptr in Z. unfold Vptrofs in Z. destruct Archi.ptr64; discriminate.
    - intros b1 b2 x PT. match goal with Y: Mem.free m ?b ?lo ?hi = _ |- _ =>
        apply (free_list_at ((b, lo, hi) :: nil) m m'); [simpl; rewrite Y; reflexivity | exact PT] end. }
  destruct S as (S1 & S2 & S3 & S4). constructor; simpl; try congruence. intros; auto.
Qed.

Variable assumed: ident -> bool.
Hypothesis OK: ok_except assumed tab p = true.
Hypothesis LIB: honest_except assumed tab p.
Hypothesis CARE: forall id fd x, In id (careless assumed tab p) ->
  In (id, Gfun fd) (prog_defs p) -> tab id = Some x -> careful_function tab p fd x.
Hypothesis SETTLED: settled_except assumed tab p.

Lemma not_run: forall k j f vargs m s, (j <= 0)%nat -> runs ge k j (Callstate f vargs k m) s -> s = Callstate f vargs k m.
Proof. intros * L R. replace j with O in R by lia. inv R. reflexivity. Qed.

Lemma table_runs: forall N id fd x, In (id, Gfun fd) (prog_defs p) -> tab id = Some x ->
  careful_for tab p N fd x /\ settled_for p N fd x.
Proof.
  assert (CK: forall id fd sg h, In (id, Gfun fd) (prog_defs p) -> tab id = Some (sg, h) -> assumed id = false ->
    definition_ok tab p (id, Gfun fd) = true).
  { intros id fd sg h IN TB A. pose proof OK as OK'. unfold ok_except in OK'. rewrite forallb_forall in OK'.
    specialize (OK' _ IN). simpl in OK'. rewrite A in OK'. exact OK'. }
  assert (EXT: forall N id ef targs tres cc x, In (id, Gfun (External ef targs tres cc)) (prog_defs p) -> tab id = Some x ->
    careful_for tab p N (External ef targs tres cc) x /\ settled_for p N (External ef targs tres cc) x).
  { intros N id ef targs tres cc x IN TB. split; [eapply external_careful; eauto | ].
    destruct (assumed id || is_library (External ef targs tres cc)) eqn:LB; [eapply SETTLED; eauto | ].
    apply orb_false_iff in LB. destruct LB as [A LB]. destruct x as [sg h].
    pose proof (CK _ _ _ _ IN TB A) as D. unfold definition_ok in D. simpl in D. rewrite TB in D.
    apply external_settled. destruct ef; try discriminate LB; apply proj_sumbool_true in D; exact D. }
  induction N as [ | N IH]; intros id fd x IN TB; (destruct fd as [f | ]; [ | eapply EXT; eauto]).
- split.
  + intros T P Nu k vargs m j s b LJ KC R WC PA _ _ TT _. apply not_run in R; auto. subst s.
    inv TT. match goal with X: accesses _ _ _ |- _ => inv X end.
  + intros T P Nu k vargs m j v m' LJ KC R. apply not_run in R; auto. discriminate.
- destruct (negb (assumed id) && inside_ok (direct_set p) tab p x f) eqn:C.
  + apply andb_true_iff in C. destruct C as [C1 C2]. apply negb_true_iff in C1. destruct x as [sg h].
    pose proof (CK _ _ _ _ IN TB C1) as FO. unfold definition_ok in FO. simpl in FO. rewrite TB in FO.
    assert (IR := internal_run N (sg, h) f). split.
    * intros T P Nu k vargs m j s b LJ KC R WC PA DJ SG TT TB'. eapply IR; eauto.
      intros. split; [eapply all_honest; eauto | eauto].
    * intros T P Nu k vargs m j v m' LJ KC R WC PA DJ SG. eapply IR; eauto.
      intros. split; [eapply all_honest; eauto | eauto].
  + assert (X: careful_function tab p (Internal f) x /\ settled_function p (Internal f) x).
    { assert (I: In id (careless assumed tab p)); [ | split; [apply (CARE id) | apply (SETTLED id)]; auto].
      unfold careless. apply in_flat_map. exists (id, Gfun (Internal f)).
      split; auto. simpl. rewrite TB, C. left; auto. }
    destruct X; auto.
Qed.

Theorem table_careful: forall id fd x,
  In (id, Gfun fd) (prog_defs p) -> tab id = Some x -> careful_function tab p fd x.
Proof. intros id fd x IN TB N. eapply table_runs; eauto. Qed.

End TABLE.

(** ** In a program that the first checker accepts

  While a call of a trusted function runs, it and the functions it calls only touch the
  memory of a resource that is live when the call begins, and that has not been released
  since. *)

(** What a call releases through one argument, it does not use through a later one. *)

Lemma dropped_dead: forall h L oh' L' r, drop (Some h) L = Ok (oh', L') -> res L h r -> is_live (own L') r = false.
Proof.
  intros * D (s & A & B). unfold drop, bind, move, derive in D. simpl in D. rewrite A in D.
  unfold emit in D. destruct (ostep _ _) eqn:S; simpl in D; try discriminate. inv D.
  step_inv S; simpl in *; unfold is_live; simpl; rewrite ?PTree.gss; auto.
Qed.

Lemma pass_apart_each: forall ml hl L hl' L' i j h1 h2 r, inv L -> pass_each ml hl L = Ok (hl', L') -> (i < j)%nat ->
  nth_error ml i = Some PDrop -> nth_error ml j = Some PBorrow ->
  nth_error hl i = Some (Some h1) -> nth_error hl j = Some (Some h2) -> res L h1 r -> res L h2 r -> False.
Proof.
  induction ml as [ | m ml]; intros * I PS LT M1 M2 N1 N2 R1 R2; [destruct i; discriminate | ].
  destruct hl as [ | oh hl]; [destruct i; discriminate | ].
  simpl in PS. unfold bind at 1 in PS.
  match type of PS with match ?x with _ => _ end = _ =>
    destruct x as [[oh' L1] | ] eqn:X; try discriminate end.
  unfold bind at 1 in PS. destruct (pass_each ml hl L1) as [[rest L2] | ] eqn:Y; try discriminate.
  assert (I1: inv L1).
  { assert (Q: ClightMonitor.safe (match m with
      | PIgnore | POverlap => ret None | PBorrow | PPrune => bind (use oh) (fun _ => ret oh) | PMove => move oh
      | PDrop => bind (drop oh) (fun _ => ret None) end)).
    { destruct m; auto using safe_ret, safe_bind, safe_use, safe_drop, safe_move. }
    specialize (Q L I). rewrite X in Q. exact Q. }
  assert (ST: forall h, res L h r -> res L1 h r).
  { intros h RS. assert (Q: steady (match m with
      | PIgnore | POverlap => ret None | PBorrow | PPrune => bind (use oh) (fun _ => ret oh) | PMove => move oh
      | PDrop => bind (drop oh) (fun _ => ret None) end)).
    { destruct m; try apply steady_ret; try apply steady_derive;
      apply steady_bind; auto using steady_use, steady_drop, steady_ret. }
    eapply Q; eauto. }
  destruct j; [lia | ]. simpl in M2, N2. destruct i; simpl in M1, N1.
- inv M1. inv N1. unfold bind in X. destruct (drop (Some h1) L) as [[u L3] | ] eqn:D; [ | discriminate].
  unfold ret in X. inv X. pose proof (dropped_dead _ _ _ _ _ D R1) as DD.
  assert (LV: is_live (own L1) r = true) by (eapply pass_was_live_each; [exact I1 | exact Y | exact M2 | discriminate | discriminate | exact N2 | auto]).
  congruence.
- eapply IHml with (i := i) (j := j); eauto. lia.
Qed.

Lemma pass_apart: forall ml hl L hl' L' i j h1 h2 r, inv L -> pass ml hl L = Ok (hl', L') -> (i < j)%nat ->
  nth_error ml i = Some PDrop -> nth_error ml j = Some PBorrow ->
  nth_error hl i = Some (Some h1) -> nth_error hl j = Some (Some h2) -> res L h1 r -> res L h2 r -> False.
Proof.
  intros * I PS LT M1 M2 N1 N2 R1 R2. destruct (pass_split _ _ _ _ _ PS) as (L0 & L1' & U & P0 & O & PR).
  assert (I0: inv L0) by (pose proof (safe_use_all (overlapping ml hl) L I) as X; rewrite U in X; exact X).
  assert (RS: forall h, res L h r -> res L0 h r) by (intros h X; unfold res in *; rewrite O; exact X).
  exact (pass_apart_each _ _ _ _ _ _ _ _ _ _ I0 P0 LT M1 M2 N1 N2 (RS _ R1) (RS _ R2)).
Qed.

(** The same signature without [POverlap]. It promises less: the function may rely on it that these arguments
  do not overlap with what it releases. *)

Definition spaced_mode (m: pmode) : pmode := match m with POverlap => PBorrow | _ => m end.

Definition spaced (sg: fsig) : fsig :=
  {| sig_params := map spaced_mode (sig_params sg); sig_result := sig_result sg; sig_out := sig_out sg; sig_echo := sig_echo sg; sig_into := sig_into sg |}.

Lemma spaced_nth: forall sg j, nth_error (sig_params (spaced sg)) j = option_map spaced_mode (nth_error (sig_params sg) j).
Proof. intros. simpl. rewrite nth_error_map. destruct (nth_error _ _); auto. Qed.

Lemma spaced_comes: forall sg j, comes_from (spaced sg) j = comes_from sg j.
Proof.
  intros sg j. unfold comes_from. change (sig_result (spaced sg)) with (sig_result sg).
  destruct (source (sig_result sg)); auto. rewrite spaced_nth.
  assert (X: renews (spaced sg) = renews sg /\ moving (spaced sg) = moving sg).
  { unfold renews, moving. change (sig_result (spaced sg)) with (sig_result sg). change (sig_out (spaced sg)) with (sig_out sg).
    destruct (sig_out sg) as [n | ]; auto. unfold updates. change (sig_result (spaced sg)) with (sig_result sg).
    change (sig_out (spaced sg)) with (sig_out sg). rewrite ?spaced_nth.
    destruct (nth_error (sig_params sg) n) as [[] | ]; auto. }
  destruct X as [X1 X2]. destruct (nth_error (sig_params sg) j) as [[] | ]; simpl; auto.
Qed.

Lemma spaced_called: forall ge T P Nu fd sg vargs m,
  well_called ge T P Nu fd sg vargs m -> well_called ge T P Nu fd (spaced sg) vargs m.
Proof.
  intros * W. constructor; try (apply W; fail).
  intros n SO. destruct (co_target _ _ _ _ _ _ _ _ W _ SO) as [Q | (b & o & targs & tres & cc & ty & a & N & F & Q)]; [left; exact Q | right].
  exists b, o, targs, tres, cc, ty, a. split; auto. split; auto. destruct F as [F | [F1 F2]]; auto. right. split; auto.
  intros c TC (j & b1 & o9 & CF & X). rewrite spaced_comes in CF. eapply F2; eauto. exists j, b1, o9. auto.
Qed.

Lemma spaced_lent: forall P sg vargs m b, lent P (spaced sg) vargs m b -> lent P sg vargs m b.
Proof.
  intros * (j & md & b1 & o & N & NI & X). rewrite spaced_nth in N.
  destruct (nth_error (sig_params sg) j) as [md0 | ] eqn:E; inv N. exists j, md0, b1, o. split; auto. split; auto.
  intros ->. apply NI. auto.
Qed.

(** In this call, what an [overlap] argument gives access to is not what the call may release. *)

Definition spaced_out (B: block -> option resource) (sg: fsig) (vargs: list val) (m: mem) : Prop :=
  forall i j b1 o1 b2 o2 b,
    nth_error (sig_params sg) i = Some PDrop -> nth_error vargs i = Some (Vptr b1 o1) -> b1 = b \/ ptr_in m b1 b ->
    nth_error (sig_params sg) j = Some POverlap -> nth_error vargs j = Some (Vptr b2 o2) -> b2 = b \/ ptr_in m b2 b ->
    B b = None.

Section ACCEPTED.

Variables (cl sp: spec) (p: program) (tab: table).
Hypothesis CK: check cl sp p = true.
Hypothesis HN: honest sp p.
Variable pk: ident -> bool.
Hypothesis PK: packs pk sp p.
(** The functions that are only careful if their arguments do not overlap. *)
Variable some: ident -> Prop.
Hypothesis CARE: forall id fd sg, sp!id = Some sg -> In (id, Gfun fd) (prog_defs p) ->
  careful_function tab p fd (sg, false) \/ some id /\ careful_function tab p fd (spaced sg, false).

Theorem touches_only_live: forall f optid a al k e le m E fl al0 rs L B sg t fd vargs s b r,
  let k' := Kcall optid f e le k in
  observed pk sp p (State f (Scall optid a al) k e le m, mk_ghost (Followed E) fl al0 rs, L) B ->
  callee sp e a = Some sg ->
  loose_step (globalenv p) (State f (Scall optid a al) k e le m) t (Callstate fd vargs k' m) ->
  run_to (globalenv p) k' (Callstate fd vargs k' m) s ->
  (forall id ty, a = Evar id ty -> some id -> spaced_out B sg vargs m) ->
  (forall id ty targs tres cc, a = Evar id ty -> sp!id = Some sg -> (prog_defmap p)!id = Some (Gfun fd) -> type_of_fundef fd = Tfunction targs tres cc -> twofold (globalenv p) sg targs = true -> singled (globalenv p) (tracked B) fd sg vargs m) ->
  touches tab p s b -> B b = Some r ->
  is_live (own L) r = true /\ kept m (mem_of s) b.
Proof.
  intros * O CE ST RUN SPC SGC TT X.
  destruct (observed_body _ _ _ CK HN _ PK _ _ _ _ _ _ _ _ _ _ _ _ O) as (H & W & FS & TI).
  destruct (observed_safe _ _ _ CK HN _ PK _ _ O) as [G SF].
  assert (I0: inv L) by (inv SF; auto).
  inv FS. match goal with Z: Frames.frame_ok _ _ _ _ _ _ _ _ _ _ _ |- _ => rename Z into F end.
  set (g := mk_ghost (Followed E) fl al0 rs) in *.
  destruct (ghost_step (globalenv p) sp g (State f (Scall optid a al) k e le m) L) as [[g' L'] | v] eqn:GS;
    [ | exfalso; eapply good_no_violation; eauto].
  destruct TI as (OP & _ & UN & TC). simpl in OP. apply open_app in OP. destruct OP as [_ OP].
  apply open_app in OP. destruct OP as [OD OA].
  unfold ghost_step in GS; simpl in GS. unfold bind at 1 in GS.
  destruct (use_places E _ L) as [[u L0] | ] eqn:UP; [ | discriminate GS]. unfold bind at 1 in GS.
  destruct (fetch_all E al L0) as [[hl0 L1] | ] eqn:FT; [ | discriminate GS].
  destruct (fetched_moves _ _ _ _ _ FT) as [MV0 I1]. pose proof (fetched_args _ _ _ _ _ FT) as AGR.
  rewrite CE in TC, OA, GS. destruct TC as (NF & FR & NMA & OUT). unfold bind at 1 in GS.
  destruct (pass _ _ L1) as [[hl' L2] | ] eqn:PS; [ | discriminate GS]. clear GS.
  inv_loose ST.
  match goal with X1: eval_exprlist _ _ _ _ _ _ _, X2: classify_fun _ = _,
    X3: type_of_fundef _ = _ |- _ => rename X1 into EL, X2 into CF, X3 into TF end.
  assert (OS: forall n0 j aj, sig_out sg = Some n0 -> source (sig_result sg) = Some j ->
            nth_error al j = Some aj -> open (hidden_of sp f) (addrs false aj)).
  { intros n0 j aj SO SR N. unfold gives_back in OA. rewrite SO, SR in OA. rewrite N in OA. exact OA. }
  assert (WC: well_called (globalenv p) (tracked B) (private H) (places H) fd sg vargs m)
    by (eapply primitive_called with (L := L); eauto).
  assert (DN: forall i ty, a = Evar i ty -> sp!i = Some sg /\ (prog_defmap p)!i = Some (Gfun fd)).
  { clear RUN TT X. intros i ty ->. unfold names_function in NF. simpl in NF, CE.
    destruct ty; try discriminate NF. destruct (e!i) eqn:EI; try discriminate CE.
    match goal with X: eval_expr _ _ _ _ _ _ |- _ => inv X end.
    match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end; [congruence | ].
    match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end; try discriminate.
    match goal with X: Genv.find_funct _ _ = _ |- _ => simpl in X; rewrite dec_eq_true in X end.
    split; [exact CE | ]. apply Genv.find_def_symbol. eexists; split; eauto. apply Genv.find_funct_ptr_iff; auto. }
  assert (CA: careful_function tab p fd (sg, false)
    \/ spaced_out B sg vargs m /\ careful_function tab p fd (spaced sg, false)).
  { destruct a; try discriminate CE. destruct (DN _ _ eq_refl) as [CE' DM].
    destruct (CARE i fd sg CE') as [Y | [Y1 Y2]]; [ | left; exact Y | right; split; [eapply SPC; eauto | exact Y2]].
    apply (in_prog_defmap (program_of_program p)). exact DM. }
  apply run_to_runs in RUN. destruct RUN as (n & RUN).
  assert (T: tracked B b) by (unfold tracked; congruence).
  assert (PA: snd (sg, false) = true -> plain_args (private H) sg vargs) by (intros Y; discriminate Y).
  assert (I2: inv L0).
  { pose proof (safe_use_all (map (lookup E) (uses false a ++ flat_map (uses false) al)) L I0) as Q.
    unfold use_places in UP. rewrite UP in Q. exact Q. }
  specialize (I1 I2).
  assert (MV: moves L L1).
  { eapply moves_trans; [ | exact MV0]. split; [eapply steady_use_all | eapply fading_use_all]; eauto. }
  assert (DJ: parted (tracked B) (private H) sg vargs m).
  { intros i j b1 o1 b2 o2 b0 LT M1 V1 R1 M2 V2 R2 TB0. unfold tracked in TB0.
    destruct (B b0) as [r0 | ] eqn:B0; [ | congruence].
    edestruct (arg_handle) with (j := i) (b := b0) as (h1 & N1 & RS1);
      [exact W | exact F | exact EL | exact OD | exact UN | exact V1 | exact R1 | exact B0 | ]. apply AGR in N1.
    edestruct (arg_handle) with (j := j) (b := b0) as (h2 & N2 & RS2);
      [exact W | exact F | exact EL | exact OD | exact UN | exact V2 | | exact B0 | ].
    { auto. }
    apply AGR in N2. eapply pass_apart; [exact I1 | exact PS | exact LT | exact M1 | exact M2 | exact N1 | exact N2 | |].
    - eapply pass_has; [exact I1 | exact PS | exact M1 | discriminate | exact N1 | eapply has_moves; [ | exact RS1]].
      exact MV.
    - eapply pass_has; [exact I1 | exact PS | exact M2 | discriminate | exact N2 | eapply has_moves; [ | exact RS2]].
      exact MV. }
  assert (SG: singled (globalenv p) (tracked B) fd sg vargs m).
  { clear - SGC CE DN. intros n0 targs tres cc ty a0 b' o i j x y b0 SO PD TD NT NV I1 J1 NE.
    destruct (twofold (globalenv p) sg targs) eqn:TW.
    - destruct a; try discriminate CE. destruct (DN _ _ eq_refl). eapply SGC; eauto.
    - exfalso. unfold twofold, drops_at in TW. rewrite SO, PD, NT in TW. apply NE. eapply one_slot; eauto. }
  assert (LK: lent (private H) sg vargs m b /\ kept m (mem_of s) b).
  { destruct CA as [CA | [SO CA]].
    - exact (CA n (tracked B) (private H) (places H) k' _ _ n _ b (le_n _) I RUN WC PA DJ SG TT T).
    - destruct (CA n (tracked B) (private H) (places H) k' vargs m n s b (le_n _) I RUN (spaced_called _ _ _ _ _ _ _ _ WC)) as [LE KE];
        [intros Y; discriminate Y | | | exact TT | exact T | ].
      + intros i j b1 o1 b2 o2 b0 LT M1 V1 R1 M2 V2 R2 TB0.
        cbn [fst] in M1, M2. rewrite spaced_nth in M1, M2.
        destruct (nth_error (sig_params sg) i) as [m1 | ] eqn:E1; [ | discriminate].
        destruct (nth_error (sig_params sg) j) as [m2 | ] eqn:E2; [ | discriminate].
        assert (m1 = PDrop) by (destruct m1; inv M1; auto). subst m1.
        assert (Q: m2 = PBorrow \/ m2 = POverlap) by (destruct m2; inv M2; auto).
        destruct Q as [-> | ->]; [exact (DJ i j b1 o1 b2 o2 b0 LT E1 V1 R1 E2 V2 R2 TB0) | ].
        unfold tracked in TB0. apply TB0. eapply (SO i j); eauto; tauto.
      + cbn [fst]. intros n0 targs tres cc ty a0 b' o i j x y b0 SO1 PD. rewrite spaced_nth in PD.
        destruct (nth_error (sig_params sg) n0) as [m1 | ] eqn:E1; [ | discriminate].
        assert (m1 = PDrop) by (destruct m1; inv PD; auto). subst m1. eapply SG; eauto.
      + split; auto. eapply spaced_lent; exact LE. }
  destruct LK as [LE KE].
  split; auto. destruct LE as (j & md & b1 & o & N1 & NI & N2 & R).
  edestruct arg_handle as (h & N3 & RS);
    [exact W | exact F | exact EL | exact OD | exact UN | exact N2 | exact R | exact X | ].
  apply AGR in N3. assert (R1: res L1 h r)
    by (eapply pass_has; [exact I1 | exact PS | exact N1 | exact NI | exact N3 | eapply has_moves; eauto]).
  assert (LV: is_live (own L1) r = true)
    by (eapply pass_was_live; [exact I1 | exact PS | exact N1 | exact NI | exact N3 | exact R1]).
  assert (KN: (live (own L))!r <> None).
  { destruct RS as [RS | (r' & Y1 & Y2 & _)]; [eapply res_known; eauto | ].
    assert (Y3: res L1 h r') by (eapply (proj1 MV); eauto).
    destruct R1 as (s1 & Z1 & <-). destruct Y3 as (s2 & Z2 & <-).
    replace s1 with s2 by congruence. exact Y2. }
  destruct (proj2 MV _ KN) as (_ & Z). exact (Z LV).
Qed.

End ACCEPTED.

(** The functions that may release what a structure with several pointers holds. If it holds the same pointer twice, a function that releases both
  would release the memory twice. *)

Definition need_different (sp: spec) (p: program) : list ident :=
  map fst (filter (fun x => match (prog_defmap p)!(fst x) with
    | Some (Gfun fd) => match type_of_fundef fd with Tfunction targs _ _ => twofold (prog_comp_env p) (snd x) targs | _ => false end
    | _ => false end) (PTree.elements sp)).
