(** * Functions that only use what their arguments point to

  A function such as [point_init(struct point *p, int x, int y)] writes to the structure that [p] points to, and
  uses no pointer that it reads from memory. So its caller can give it a part of a larger structure, and need not
  know whether the pointers in the rest of that structure may be used now: the function does not use them.

  [direct_set] finds these functions. The theorem [direct_touches] says that they only access the
  blocks that the arguments themselves point to, their own variables, and global variables. The functions that
  they call must be of the same kind. *)

From Stdlib Require Import Lia.
From compcert Require Import Coqlib Maps AST Integers Values Memory Memdata Globalenvs Events.
From compcert Require Import Smallstep Ctypes Cop Clight.
From Verown Require Import Loose.
From Verown Require Import Ownership ClightMonitor Simulation Invariant Contract Checker
  Numbers Provenance Frames Escape Primitives Runs.

(** ** The check *)

Section CHECK.

(** The temporaries that may hold a pointer that was read from memory, or that a function returned. *)
Variable far: ident -> bool.
Variable local: ident -> bool.   (**r the variables of the function that are not temporaries *)
Variable good: ident -> bool.    (**r functions of this kind *)

(** The value of [a], or its address if [lv], is not such a pointer. *)

Fixpoint near (lv: bool) (a: expr) : bool :=
  match a with
  | Etempvar x _ => negb (far x)
  | Evar _ ty => lv || negb (loads ty) || negb (may_point ty)
  | Ederef b ty | Efield b _ ty => if lv || negb (loads ty) then near false b else negb (may_point ty)
  | Eaddrof b _ => near true b
  | Ecast b _ => near false b
  | Ebinop op b c _ => summed op (typeof b) (typeof c) (near false b) (near false c) (near false b && near false c) true
  | _ => true
  end.

Definition reads_near (lv: bool) (a: expr) : bool := forallb (near true) (loaded lv a).

Fixpoint direct_ok (s: statement) : bool :=
  match s with
  | Sskip | Sbreak | Scontinue | Sreturn None => true
  | Sreturn (Some a) => reads_near false a
  | Sset x a => reads_near false a && (far x || near false a)
  | Sassign a1 a2 => reads_near true a1 && reads_near false a2 && near true a1 && (negb (copied (typeof a1)) || near false a2)
  | Scall optid a al =>
      match a with Evar g (Tfunction _ _ _) => negb (local g) && good g | _ => false end
      && forallb (fun a => reads_near false a && near false a) al
      && match optid with Some x => far x | None => true end
  | Ssequence s1 s2 | Sloop s1 s2 => direct_ok s1 && direct_ok s2
  | Sifthenelse a s1 s2 => reads_near false a && direct_ok s1 && direct_ok s2
  | Sswitch a sl => reads_near false a && direct_cases sl
  | _ => false
  end
with direct_cases (sl: labeled_statements) : bool :=
  match sl with LSnil => true | LScons _ s sl => direct_ok s && direct_cases sl end.

End CHECK.

Definition member (s: PTree.t unit) (x: ident) : bool := match s!x with Some _ => true | None => false end.

(** Temporaries that are assigned such a pointer, if those of [s] may hold one. *)

Fixpoint assigned_far (st: statement) (s: PTree.t unit) : PTree.t unit :=
  match st with
  | Sset x a => if near (member s) false a then s else PTree.set x tt s
  | Scall (Some x) _ _ => PTree.set x tt s
  | Ssequence s1 s2 | Sloop s1 s2 | Sifthenelse _ s1 s2 => assigned_far s2 (assigned_far s1 s)
  | Sswitch _ sl => assigned_cases sl s
  | _ => s
  end
with assigned_cases (sl: labeled_statements) (s: PTree.t unit) : PTree.t unit :=
  match sl with LSnil => s | LScons _ st sl => assigned_cases sl (assigned_far st s) end.

(** This is enough in practice. If it is not, [direct_ok] notices. *)

Definition far_of (f: function) : PTree.t unit := Nat.iter 4 (assigned_far (fn_body f)) (PTree.empty _).

Definition is_local (f: function) (x: ident) : bool := existsb (fun y => Pos.eqb x (fst y)) (fn_vars f).

Definition direct_function (good: ident -> bool) (f: function) : bool :=
  let s := far_of f in direct_ok (member s) (is_local f) good (fn_body f).

Definition direct_def (defs: PTree.t (globdef (Ctypes.fundef function) type)) (good: ident -> bool) (id: ident) : bool :=
  match defs!id with Some (Gfun (Internal f)) => direct_function good f | _ => false end.

(** Functions are taken out until all that are left pass. *)

Fixpoint direct_among (n: nat) (defs: PTree.t (globdef (Ctypes.fundef function) type)) (l: list ident) : list ident :=
  match n with
  | O => nil
  | S n =>
      let s := PTree_Properties.of_list (map (fun x => (x, tt)) l) in
      let l' := filter (direct_def defs (member s)) l in
      if Nat.eqb (length l') (length l) then l else direct_among n defs l'
  end.

Definition direct_set (p: program) : PTree.t unit :=
  let l := direct_among (S (length (prog_defs p))) (prog_defmap p)
             (flat_map (fun x => match snd x with Gfun (Internal _) => fst x :: nil | _ => nil end) (prog_defs p)) in
  let s := PTree_Properties.of_list (map (fun x => (x, tt)) l) in
  if forallb (fun x => direct_def (prog_defmap p) (member s) (fst x)) (PTree.elements s) then s else PTree.empty _.

(** The call [a(..)] is one of such a function, if [vars] are the variables of the caller. *)

Definition calls_direct (s: PTree.t unit) (vars: ident -> bool) (a: expr) : bool :=
  match a with Evar g (Tfunction _ _ _) => negb (vars g) && member s g | _ => false end.

Lemma direct_closed: forall p id, member (direct_set p) id = true -> direct_def (prog_defmap p) (member (direct_set p)) id = true.
Proof.
  unfold direct_set; intros p id.
  match goal with |- context [if ?c then _ else _] => destruct c eqn:C end.
- intros M. rewrite forallb_forall in C. unfold member in M.
  match type of M with match ?x with _ => _ end = _ => destruct x as [u | ] eqn:E; [ | discriminate] end.
  apply PTree.elements_correct in E. exact (C _ E).
- unfold member at 1. rewrite PTree.gempty. discriminate.
Qed.

(** ** What it proves *)

Section SOUND.

Variable p: program.
Let ge := globalenv p.
Variable good: ident -> bool.
Hypothesis CLOSED: forall id, good id = true -> direct_def (prog_defmap p) good id = true.

Variables (m0: mem) (D: block -> Prop) (K: cont).
Hypothesis GLOBAL: forall id b, Genv.find_symbol ge id = Some b -> D b.
Hypothesis FRESH: forall b, ~ Mem.valid_block m0 b -> D b.
Hypothesis KC: is_call_cont K.

Notation far f := (member (far_of f)).

Record frame (f: function) (e: env) (le: temp_env) : Prop := {
  fr_vars: forall x b ty, e!x = Some (b, ty) -> D b;
  fr_names: forall x, is_local f x = false -> e!x = None;
  fr_temps: forall x b o, le!x = Some (Vptr b o) -> far f x = false -> D b
}.

Section EXPR.

Variables (f: function) (e: env) (le: temp_env) (m: mem).
Hypothesis FR: frame f e le.

Theorem near_ok:
  (forall a v, eval_expr ge e le m a v -> forall b o, v = Vptr b o -> near (far f) false a = true -> D b)
  /\ (forall a b o bf, eval_lvalue ge e le m a b o bf -> near (far f) true a = true -> D b).
Proof.
  assert (BIN: forall op a1 a2 ty v1 v2 b o,
    (forall b o, v1 = Vptr b o -> near (far f) false a1 = true -> D b) ->
    (forall b o, v2 = Vptr b o -> near (far f) false a2 = true -> D b) ->
    computed ge op v1 (typeof a1) v2 (typeof a2) m (Vptr b o) ->
    near (far f) false (Ebinop op a1 a2 ty) = true -> D b).
  { intros * I1 I2 C N. cbn [near] in N.
    apply (summed_ptr (near (far f) false a1) (near (far f) false a2)
             (near (far f) false a1 && near (far f) false a2) true) in C.
    destruct C as [((o1 & ->) & [Z | Z]) | ((o2 & ->) & [Z | Z])]; rewrite Z in N;
      try (apply andb_true_iff in N; destruct N); eauto. }
  apply eval_expr_lvalue_ind; intros; try discriminate.
- subst. cbn [near] in *. apply (fr_temps _ _ _ FR id b o); auto.
  match goal with X: negb _ = true |- _ => apply negb_true_iff in X; exact X end.
- match goal with X: Vptr _ _ = Vptr _ _ |- _ => inv X end. auto.
- subst. exfalso. eapply unary_ptr; eauto.
- subst. apply (BIN op a1 a2 ty v1 v2 b o); auto. left; auto.
- subst. match goal with X: sem_cast _ _ _ _ = _ |- _ => apply cast_ptr in X; subst end. eauto.
- (* load *)
  subst. match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => rename X into LV end.
  match goal with X: near _ false a = true |- _ => rename X into N end.
  match goal with X: near _ true a = true -> D loc |- _ => rename X into IH end.
  assert (Q: loads (typeof a) = false -> near (far f) true a = true).
  { clear - N LV. inv LV; intros LD; cbn [typeof near] in N, LD |- *; rewrite LD in *; auto. }
  assert (R: loads (typeof a) = true -> may_point (typeof a) = false).
  { clear - N LV. inv LV; intros LD; cbn [typeof near] in N, LD |- *; rewrite LD in *; apply negb_true_iff; exact N. }
  match goal with X: deref_loc _ _ _ _ _ _ |- _ => rename X into DL end.
  unfold loads in Q, R. inv DL; try (match goal with X: access_mode _ = _ |- _ => rewrite X in Q, R end); auto.
  + exfalso. match goal with X: Mem.loadv _ _ _ = _ |- _ =>
      rewrite (load_points _ _ _ _ _ _ _ ltac:(eassumption) X) in R end. specialize (R eq_refl). discriminate.
  + exfalso. match goal with X: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv X end.
- subst. apply (BIN op a1 a2 ty v1 v2 b o); auto. right; auto.
- match goal with X: forall b o, v = Vptr b o -> _, Y: v = Vptr _ _ |- _ => destruct (X _ _ Y) as (id & G) end. eauto.
- eapply fr_vars; eauto.
- eauto.
- eauto.
- eauto.
- eauto.
Qed.

Lemma reads_ok: forall lv a a' b o bf, reads_near (far f) lv a = true -> In a' (loaded lv a) ->
  eval_lvalue ge e le m a' b o bf -> D b.
Proof.
  intros * R I LV. unfold reads_near in R. rewrite forallb_forall in R. eapply (proj2 near_ok); eauto.
Qed.

Lemma args_near: forall al tys vl, eval_exprlist ge e le m al tys vl ->
  forallb (fun a => reads_near (far f) false a && near (far f) false a) al = true ->
  forall j b o, nth_error vl j = Some (Vptr b o) -> D b.
Proof.
  induction 1; intros A j b o N; [destruct j; discriminate | ].
  simpl in A. rewrite !andb_true_iff in A. destruct A as [[_ A1] A2].
  destruct j; simpl in N; [ | eauto]. inv N.
  match goal with X: sem_cast _ _ _ _ = _ |- _ => apply cast_ptr in X; subst end. eapply (proj1 near_ok); eauto.
Qed.

End EXPR.

Lemma named_function: forall e le m g targs tres cc vf fd, eval_expr ge e le m (Evar g (Tfunction targs tres cc)) vf -> e!g = None ->
  Genv.find_funct ge vf = Some fd -> exists b, Genv.find_symbol ge g = Some b /\ Genv.find_funct_ptr ge b = Some fd.
Proof using.
  intros * EV N FF. inv EV.
  match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end; [congruence | ].
  match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end; try discriminate.
  simpl in FF. rewrite dec_eq_true in FF. eauto.
Qed.

Lemma alloc_other: forall e m vars e' m', alloc_variables ge e m vars e' m' -> forall x, e!x = None -> ~ In x (var_names vars) -> e'!x = None.
Proof using.
  induction 1; intros x N I; auto. simpl in I. apply IHalloc_variables; [ | tauto]. rewrite PTree.gso; auto.
Qed.

Lemma bound_temp: forall params vargs le0 le, bind_parameter_temps params vargs le0 = Some le ->
  forall x v, le!x = Some v -> le0!x = Some v \/ exists j, nth_error vargs j = Some v.
Proof using.
  induction params as [ | [y t] params IH]; intros [ | v0 vargs] le0 le B x v X; simpl in B; try discriminate; [inv B; auto | ].
  destruct (IH _ _ _ B _ _ X) as [Y | (j & Y)]; [ | right; exists (S j); exact Y].
  rewrite PTree.gsspec in Y. destruct (peq x y); auto. inv Y. right. exists O. reflexivity.
Qed.

(** The states in a run of such a function. *)

Notation body f := (direct_ok (far f) (is_local f) good).

Inductive goes_on (f: function) : cont -> Prop :=
  | on_base: goes_on f K
  | on_seq: forall s k, body f s = true -> goes_on f k -> goes_on f (Kseq s k)
  | on_loop1: forall s1 s2 k, body f s1 = true -> body f s2 = true -> goes_on f k -> goes_on f (Kloop1 s1 s2 k)
  | on_loop2: forall s1 s2 k, body f s1 = true -> body f s2 = true -> goes_on f k -> goes_on f (Kloop2 s1 s2 k)
  | on_switch: forall k, goes_on f k -> goes_on f (Kswitch k)
  | on_call: forall optid f' e le k, frame f' e le -> match optid with Some x => far f' x = true | None => True end ->
      goes_on f' k -> goes_on f (Kcall optid f' e le k).

Definition later (m: mem) : Prop := forall b, Mem.valid_block m0 b -> Mem.valid_block m b.

Inductive right_state : state -> Prop :=
  | right_body: forall f s k e le m, frame f e le -> body f s = true -> goes_on f k -> later m -> right_state (State f s k e le m)
  | right_call: forall f vargs k m, direct_function good f = true -> goes_on f k -> is_call_cont k -> later m ->
      (forall j b o, nth_error vargs j = Some (Vptr b o) -> D b) -> right_state (Callstate (Internal f) vargs k m)
  | right_return: forall f v k m, goes_on f k -> is_call_cont k -> later m -> right_state (Returnstate v k m).

Lemma goes_on_call: forall f k, goes_on f k -> goes_on f (call_cont k) /\ is_call_cont (call_cont k).
Proof.
  induction 1; simpl; auto; [ | split; [constructor; auto | exact I]].
  replace (call_cont K) with K by (destruct K; try contradiction; reflexivity). split; auto. constructor.
Qed.

Lemma goes_on_other: forall f k, goes_on f k -> is_call_cont k -> forall g, goes_on g k.
Proof. intros f k G C g. destruct G; try contradiction; [constructor | constructor; auto]. Qed.

Lemma right_accesses: forall s b, right_state s -> accesses ge s b -> D b.
Proof.
  intros s b R A. inv A; inv R; match goal with X: frame _ _ _ |- _ => rename X into FR end;
  match goal with X: direct_ok _ _ _ _ = true |- _ => rename X into OK end.
- match goal with X: In _ (values_of _) |- _ => rename X into IA end.
  destruct s0; simpl in IA; try contradiction; cbn [direct_ok] in OK; try discriminate; rewrite ?andb_true_iff in OK.
  + destruct IA as [<- | []]. eapply reads_ok; [exact FR | | eauto | eauto]. tauto.
  + destruct IA as [<- | []]. eapply reads_ok; [exact FR | | eauto | eauto]. tauto.
  + destruct OK as [[O1 O2] _]. destruct IA as [<- | IA].
    * destruct e0; try discriminate. destruct t; try discriminate. simpl in *. contradiction.
    * rewrite forallb_forall in O2. apply O2 in IA. apply andb_true_iff in IA. eapply reads_ok; [exact FR | | eauto | eauto]. tauto.
  + destruct IA as [<- | []]. eapply reads_ok; [exact FR | | eauto | eauto]. tauto.
  + destruct o0; simpl in IA; [ | contradiction]. destruct IA as [<- | []]. eapply reads_ok; [exact FR | | eauto | eauto]. exact OK.
  + destruct IA as [<- | []]. eapply reads_ok; [exact FR | | eauto | eauto]. tauto.
- cbn [direct_ok] in OK. rewrite !andb_true_iff in OK. eapply reads_ok; [exact FR | | eauto | eauto]. tauto.
- cbn [direct_ok] in OK. rewrite !andb_true_iff in OK. eapply (proj2 (near_ok _ _ _ _ FR)); eauto. tauto.
- cbn [direct_ok] in OK. rewrite !andb_true_iff in OK. destruct OK as [_ OK].
  match goal with X: copied _ = true |- _ => rewrite X in OK end. simpl in OK.
  match goal with X: sem_cast _ _ _ _ = _ |- _ => apply cast_ptr in X; subst end.
  eapply (proj1 (near_ok _ _ _ _ FR)); eauto.
Qed.

Lemma later_assign: forall m ty loc ofs bf v m', assign_loc ge ty m loc ofs bf v m' -> later m -> later m'.
Proof.
  intros * A L b V. apply L in V. destruct (assign_perm _ _ _ _ _ _ _ _ A) as (_ & NB).
  unfold Mem.valid_block in *. rewrite NB. exact V.
Qed.

Lemma later_free: forall l m m', Mem.free_list m l = Some m' -> later m -> later m'.
Proof.
  induction l as [ | [[b lo] hi] l]; simpl; intros m m' F L; [inv F; auto | ].
  destruct (Mem.free m b lo hi) as [m1 | ] eqn:F1; [ | discriminate].
  eapply IHl; eauto. intros b' V. eapply Mem.valid_block_free_1; eauto.
Qed.

Lemma alloc_near: forall e m vars e' m', alloc_variables ge e m vars e' m' -> later m ->
  (forall x b ty, e!x = Some (b, ty) -> D b) -> later m' /\ (forall x b ty, e'!x = Some (b, ty) -> D b).
Proof.
  induction 1; intros L V; auto. apply IHalloc_variables.
- intros b V1. eapply Mem.valid_block_alloc; eauto.
- intros x b ty1 X. rewrite PTree.gsspec in X. destruct (peq x id); [ | eauto]. inv X.
  apply FRESH. intros V1. eapply Mem.fresh_block_alloc; eauto.
Qed.

Lemma cases_ok: forall f sl, direct_cases (far f) (is_local f) good sl = true -> body f (seq_of_labeled_statement sl) = true.
Proof. induction sl; simpl; intros; auto. apply andb_true_iff in H. destruct H. apply andb_true_iff; auto. Qed.

Lemma chosen_ok: forall f z sl, direct_cases (far f) (is_local f) good sl = true ->
  body f (seq_of_labeled_statement (select_switch z sl)) = true.
Proof.
  intros f z sl H. apply cases_ok. unfold select_switch. destruct (select_switch_case z sl) eqn:E.
- revert l E H. induction sl; simpl; intros l E H; [discriminate | ]. pose proof H as H'. apply andb_true_iff in H'. destruct H' as [_ H'].
  destruct o; [ | eauto]. destruct (zeq _ _); [inv E; exact H | eauto].
- clear E. induction sl; simpl in *; auto. apply andb_true_iff in H. destruct H. destruct o; auto. simpl. apply andb_true_iff; auto.
Qed.

(** The base continuation is that of a call. *)

Ltac onward G := inversion G; clear G; subst;
  try (exfalso; match goal with X: is_call_cont ?k, E: ?k = _ |- _ => rewrite E in X; exact X | X: is_call_cont _ |- _ => exact X end).

Lemma right_step: forall s t s', right_state s -> ~ returned K s -> loose_step ge s t s' -> right_state s'.
Proof.
  intros s t s' R NR ST. inv R.
- match goal with X: frame _ _ _ |- _ => rename X into FR end.
  match goal with X: goes_on _ _ |- _ => rename X into G end.
  match goal with X: later _ |- _ => rename X into L end.
  match goal with X: direct_ok _ _ _ _ = true |- _ => rename X into OK end.
  inv_loose ST; cbn [direct_ok] in OK; try discriminate; rewrite ?andb_true_iff in OK.
  all: try (match goal with X: Mem.free_list _ _ = _ |- _ =>
         apply later_free in X; [ | exact L];
         first [ destruct (goes_on_call _ _ G); econstructor; eauto; fail | econstructor; eauto; fail ] end).
  + (* assignment *)
    constructor; auto. eapply later_assign; eauto.
  + (* set *)
    destruct OK as [_ OK]. constructor; auto. constructor; try apply FR.
    intros x b o X FX. rewrite PTree.gsspec in X. destruct (peq x id); [ | eapply fr_temps; eauto]. subst x. inv X.
    rewrite FX in OK. eapply (proj1 (near_ok _ _ _ _ FR)); eauto.
  + (* call *)
    destruct OK as [[O1 O2] O3].
    destruct a as [ | | | | g tg | | | | | | | | | ]; try discriminate. destruct tg; try discriminate.
    apply andb_true_iff in O1. destruct O1 as [LG GG]. apply negb_true_iff in LG.
    match goal with X: Genv.find_funct _ _ = Some fd |- _ => rename X into FF end.
    match goal with X: eval_expr _ _ _ _ (Evar g _) _ |- _ => rename X into EF end.
    destruct (named_function _ _ _ _ _ _ _ _ _ EF (fr_names _ _ _ FR _ LG) FF) as (b & FS & FP).
    apply CLOSED in GG. unfold direct_def in GG.
    assert (DM: (prog_defmap p)!g = Some (Gfun fd)).
    { apply (proj2 (Genv.find_def_symbol (program_of_program p) g (Gfun fd))). exists b. split; [exact FS | ].
      apply Genv.find_funct_ptr_iff. exact FP. }
    rewrite DM in GG. destruct fd as [f1 | ]; [ | discriminate].
    econstructor; [exact GG | | exact I | exact L | eapply args_near; eauto].
    constructor; auto. destruct optid; auto.
  + destruct OK. constructor; auto. constructor; auto.
  + onward G. constructor; auto.
  + onward G. constructor; auto.
  + onward G. constructor; auto.
  + destruct OK as [[_ O1] O2]. constructor; auto. destruct b; auto.
  + destruct OK. constructor; auto. constructor; auto.
  + onward G. constructor; auto. constructor; auto.
  + onward G. constructor; auto.
  + onward G. constructor; auto. simpl. apply andb_true_iff; auto.
  + onward G. constructor; auto.
  + destruct OK as [_ OK]. constructor; auto. apply chosen_ok; auto. constructor; auto.
  + onward G. constructor; auto.
  + onward G. constructor; auto.
- (* the function starts *)
  inv_loose ST. match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end.
  match goal with X: alloc_variables _ _ _ _ _ _ |- _ => rename X into AL end.
  destruct (alloc_near _ _ _ _ _ AL) as [L1 V1]; [auto | intros x b ty X; unfold empty_env in X; rewrite PTree.gempty in X; discriminate | ].
  constructor; auto. constructor; auto.
  + intros x NL. apply (alloc_other _ _ _ _ _ AL).
    * unfold empty_env. apply PTree.gempty.
    * intros I. apply in_map_iff in I. destruct I as ([y ty] & E & I). simpl in E. subst y.
      unfold is_local in NL. assert (X: existsb (fun y => Pos.eqb x (fst y)) (fn_vars f) = true).
      { apply existsb_exists. exists (x, ty). split; auto. apply Pos.eqb_refl. }
      congruence.
  + intros x b o X _. match goal with Y: bind_parameter_temps _ _ _ = _ |- _ =>
      destruct (bound_temp _ _ _ _ Y _ _ X) as [Z | (j & Z)] end; [ | eauto].
    apply undef_temps in Z. discriminate.
- (* it returns *)
  match goal with X: goes_on _ _ |- _ => rename X into G end.
  inv_loose ST. inversion G; clear G; subst. { exfalso. apply NR. unfold returned; match goal with X: K = _ |- _ => rewrite X | _ => idtac end; eauto. }
  constructor; auto. match goal with X: frame _ _ _ |- _ => rename X into FR end. constructor; try apply FR.
  intros x b o X FX. destruct optid as [y | ]; simpl in X; [ | eapply fr_temps; eauto].
  rewrite PTree.gsspec in X. destruct (peq x y); [congruence | eapply fr_temps; eauto].
Qed.

Lemma right_run: forall n s s', runs ge K n s s' -> right_state s -> right_state s'.
Proof. induction 1; intros; auto. apply IHruns. eapply right_step; eauto. Qed.

End SOUND.

(** In a run of such a function, complete or not, each access is to a block that an argument points to, to a new block, or
  to a global variable. It calls no function without a body. *)

Theorem direct_touches: forall p id fd k vargs m n s,
  member (direct_set p) id = true -> (prog_defmap p)!id = Some (Gfun fd) -> is_call_cont k ->
  runs (globalenv p) k n (Callstate fd vargs k m) s ->
  (forall b, accesses (globalenv p) s b -> Mem.valid_block m b ->
     (exists j o, nth_error vargs j = Some (Vptr b o)) \/ exists g, Genv.find_symbol (globalenv p) g = Some b)
  /\ forall ef targs tres cc vargs' k' m', s <> Callstate (External ef targs tres cc) vargs' k' m'.
Proof.
  intros * M DM KC R.
  set (D := fun b => ~ Mem.valid_block m b \/ (exists j o, nth_error vargs j = Some (Vptr b o))
                     \/ exists g, Genv.find_symbol (globalenv p) g = Some b).
  assert (RS: right_state (member (direct_set p)) m D k s).
  { eapply right_run; [apply direct_closed | | | exact KC | exact R | ]; unfold D; eauto.
    pose proof (direct_closed _ _ M) as X. unfold direct_def in X. rewrite DM in X. destruct fd as [f | ]; [ | discriminate].
    apply right_call; auto. constructor. intros b V; exact V. intros; eauto. }
  split.
- intros b A V. assert (X: D b) by (eapply right_accesses; [ | exact RS | exact A]; unfold D; eauto). unfold D in X. tauto.
- intros * ->. inv RS.
Qed.
