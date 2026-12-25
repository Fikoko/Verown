(** * Runs that use no memory after its release

  [Heap] runs a function that calls [malloc] and [free], in both ways if [malloc] may fail. Here every state of such a run is checked: what it reads,
  writes, or gives to a function without a body must be known, and it must not have been released before. If the run gets to its end like this, and
  releases everything, then the function handles its own memory correctly, although the check of signatures could not show it.

  What is not checked: if an address is inside its block, and if a pointer is [NULL] when it is used. *)

From compcert Require Import Coqlib Maps Errors AST Integers Values Memory Memdata Globalenvs Events.
From compcert Require Import Smallstep Ctypes Cop Clight.
From Verown Require Import Loose.
From Verown Require Import Ownership ClightMonitor Checker Frames Runs Provenance Promises Escape Reach Exact Texts Heap.

Local Open Scope Z_scope.

(** ** The check of a state *)

Section CHECK.

Variables (p: program) (texts: PTree.t block).

(** The blocks that were released. *)

Variable d: list block.

Definition not_dead (b: block) : bool := if in_dec eq_block b d then false else true.

(** What is read or written here is known. It may be a global variable that is not followed. If the pointer is [NULL], the program does not go on. *)

Definition fine_place (e: env) (le: temp_env) (m: mem) (a: expr) : bool :=
  match fst (both p texts e le m a) with
  | Some (b, _, _) => not_dead b
  | None => elsewhere texts e a || nowhere p texts e le m a end.

(** These are not used for addresses. *)

Definition number (ty: type) : bool := match ty with Tint _ _ _ | Tfloat _ _ => true | _ => false end.

Definition fine_value (v: val) : bool := match v with Vptr b _ => not_dead b | Vundef => false | _ => true end.

Definition fine_state (s: state) : bool :=
  match s with
  | State _ s _ e le m =>
      forallb (fun a => forallb (fine_place e le m) (loaded false a)) (values_of s)
      && match s with
         | Sassign a1 a2 =>
             forallb (fine_place e le m) (loaded true a1) && fine_place e le m a1
             && (negb (copied (typeof a1)) || match converted p texts e le m a2 (typeof a1) with Vptr b _ => not_dead b | _ => false end)
         | Scall _ (Evar g _) al =>
             match (prog_defmap p)!g with
             | Some (Gfun (External _ _ _ _)) => forallb (fun a => number (typeof a) || fine_value (value p texts e le m a)) al
             | _ => true end
         | _ => true end
  | _ => true end.

End CHECK.

(** The run may not stop at a call after which the program ends, because the arguments of that call are used. *)

Definition runs_right (p: program) (also: node -> bool) (n: nat) (tm: PTree.t block * mem) (f: function) : bool :=
  Heap.releases_all p (fst tm) (fun x => fine_state p (fst tm) (dead x) (at_state x) && also x) false f nil n (snd tm).

(** ** What a real run does *)

(** The state uses the block: it reads or writes there, or gives a pointer to it to a function without a body, such as [free]. *)

Inductive uses (ge: genv) : state -> block -> Prop :=
  | uses_access: forall s b, accesses ge s b -> uses ge s b
  | uses_outside: forall f o a al k e le m v ef tys res cc a1 b ofs,
      eval_expr ge e le m a v -> Genv.find_funct ge v = Some (External ef tys res cc) ->
      In a1 al -> number (typeof a1) = false -> eval_expr ge e le m a1 (Vptr b ofs) ->
      uses ge (State f (Scall o a al) k e le m) b.

(** This step releases the block. *)

Definition releases (s s': state) (b: block) : Prop :=
  match s, s' with
  | Callstate (External ef _ _ _) (Vptr b1 _ :: _) _ _, Returnstate v _ _ =>
      b1 = b /\ (ef = EF_free \/ (exists sg, ef = EF_external "realloc" sg) /\ v <> Vnullptr)
  | _, _ => False end.

(** ** The proof *)

Lemma gone_in: forall l l1 b, In b (gone l l1) <-> In b l /\ ~ In b l1.
Proof. unfold gone; intros. rewrite filter_In. destruct (in_dec eq_block b l1); intuition discriminate. Qed.

Local Opaque longest.

Lemma null_ptr: forall b o, Vnullptr <> Vptr b o.
Proof. unfold Vnullptr; intros. destruct Archi.ptr64; discriminate. Qed.

Lemma null_known: Vnullptr <> Vundef.
Proof. unfold Vnullptr; intros. destruct Archi.ptr64; discriminate. Qed.

(** What happens to the lists of blocks. *)

Definition took (ef: external_function) (args: list val) (v: val) (l l1: list block) (m: mem) : Prop :=
  (forall b, In b l1 -> In b l \/ ~ Mem.valid_block m b)
  /\ (ef = EF_free \/ (exists sg, ef = EF_external "realloc" sg) /\ v <> Vnullptr ->
      forall b o more, args = Vptr b o :: more -> In b l /\ (In b l1 -> ~ Mem.valid_block m b))
  /\ (ef = EF_free \/ (exists sg, ef = EF_external "realloc" sg) -> args <> nil /\ hd Vundef args <> Vundef).

Lemma give_new: forall m sz m1 b, give m sz = Some (m1, b) -> ~ Mem.valid_block m b.
Proof.
  unfold give; intros * G. destruct (Mem.alloc _ _ _) as [ma ba] eqn:A. destruct (Mem.store _ _ _ _ _); inv G. eapply Mem.fresh_block_alloc; eauto.
Qed.

Lemma renew_new: forall m b sz m1 b1, renew m b sz = Some (m1, b1) -> ~ Mem.valid_block m b1.
Proof.
  unfold renew; intros * R. destruct (size_of m b); [ | discriminate]. destruct (give m sz) as [[ma ba] | ] eqn:G; [ | discriminate].
  destruct (Mem.loadbytes _ _ _ _); [ | discriminate]. destruct (Mem.storebytes _ _ _ _); [ | discriminate]. destruct (release _ _); inv R. eapply give_new; eauto.
Qed.

Lemma without_in: forall b x l, In x (without b l) -> In x l /\ x <> b.
Proof. unfold without; intros. apply in_remove in H. exact H. Qed.

Lemma took_same: forall ef args v l m, ef <> EF_free -> (forall sg, ef <> EF_external "realloc" sg) -> took ef args v l l m.
Proof. intros * N1 N2. split; [auto | ]. split; [intros [X | [(sg & X) _]] | intros [X | (sg & X)]]; exfalso; try (exact (N1 X)); exact (N2 _ X). Qed.

Lemma outcomes_took: forall ef args m l r, outcomes ef args m l = Some r -> forall v m1 l1, In (v, m1, l1) r -> took ef args v l l1 m.
Proof.
  intros * O v m1 l1 I. destruct ef; cbn [outcomes] in O; try discriminate O.
- destruct (String.eqb name "realloc") eqn:RE.
  + apply String.eqb_eq in RE. subst name. destruct args as [ | v0 [ | v1 args]]; try discriminate O.
    destruct (as_size v1) as [sz | ]; [ | discriminate O]. destruct (Ptrofs.eq_dec sz Ptrofs.zero); [discriminate O | ].
    assert (NUL: v0 = Vnullptr -> match give m sz with Some (m2, b2) => Some ((Vptr b2 Ptrofs.zero, m2, b2 :: l) :: (Vnullptr, m, l) :: nil) | None => None end = Some r ->
      took (EF_external "realloc" sg) (v0 :: v1 :: args) v l l1 m).
    { intros -> X. destruct (give m sz) as [[m2 b2] | ] eqn:G; inv X. split; [ | split].
      - destruct I as [I | [I | []]]; inv I; auto. intros b [<- | B]; [right; eapply give_new; eauto | auto].
      - intros _ b o more X. injection X as X _. destruct (null_ptr _ _ X).
      - intros _. split; [discriminate | ]. exact null_known. }
    destruct (Val.eq v0 Vnullptr) as [E | NN].
    { apply NUL; auto. subst v0. unfold Vnullptr in *. destruct Archi.ptr64; exact O. }
    destruct v0 as [ | | | | | b o]; try discriminate O. destruct (Ptrofs.eq_dec o Ptrofs.zero); [ | discriminate O].
    destruct (in_dec eq_block b l) as [IL | ]; [ | discriminate O]. destruct (renew m b sz) as [[m2 b2] | ] eqn:R; inv O.
    split; [ | split].
    * destruct I as [I | [I | []]]; inv I; auto. intros x [<- | B]; [right; eapply renew_new; eauto | left; apply without_in in B; tauto].
    * intros X b0 o0 more Y. inv Y. split; [exact IL | ]. destruct X as [X | [_ NV]]; [discriminate X | ].
      destruct I as [I | [I | []]]; inv I; [ | contradiction]. intros [<- | B]; [eapply renew_new; eauto | apply without_in in B; tauto].
    * intros _. split; discriminate.
  + assert (N: l1 = l).
    { repeat (first [discriminate O | match type of O with match ?x with _ => _ end = _ => destruct x eqn:? | Some _ = Some _ => inv O end]);
      simpl in I; try contradiction; destruct I as [I | []]; inv I; auto. }
    subst l1. apply took_same; [discriminate | ]. intros sg0 X. inv X. discriminate RE.
- destruct args as [ | w args]; [discriminate O | ]. destruct (as_size w); [ | discriminate O]. destruct (give m _) as [[m2 b2] | ] eqn:G; inv O.
  split; [ | split; [intros [X | [(sg & X) _]]; discriminate X | intros [X | (sg & X)]; discriminate X]].
  destruct I as [I | [I | []]]; inv I; auto. intros b [<- | B]; [right; eapply give_new; eauto | auto].
- destruct args as [ | w args]; [discriminate O | ]. destruct (Val.eq w Vnullptr) as [E | NN].
  { assert (r = (Vundef, m, l) :: nil) by (subst w; unfold Vnullptr in O; destruct Archi.ptr64; congruence). subst w r.
    destruct I as [I | []]. inv I. split; [auto | ]. split.
    - intros _ b o more X. injection X as X _. destruct (null_ptr _ _ X).
    - intros _. split; [discriminate | ]. exact null_known. }
  destruct w as [ | | | | | b o]; try discriminate O. destruct (Ptrofs.eq_dec o Ptrofs.zero); [ | discriminate O].
  destruct (in_dec eq_block b l) as [IL | ]; [ | discriminate O]. destruct (release m b); inv O. destruct I as [I | []]. inv I. split; [ | split].
  + intros x B. apply without_in in B. tauto.
  + intros _ b0 o0 more Y. inv Y. split; [exact IL | ]. intros B. apply without_in in B. tauto.
  + intros _. split; discriminate.
Qed.

Lemma more_took: forall ef args m l u r, more_outcomes ef args m l u = Some r -> forall v m1 l1 u1, In (v, m1, l1, u1) r -> took ef args v l l1 m.
Proof.
  intros * O v m1 l1 u1 I. destruct ef; cbn [more_outcomes] in O; try discriminate O.
- assert (RE: String.eqb name "realloc" = false).
  { destruct (String.eqb name "realloc") eqn:RE; auto. apply String.eqb_eq in RE. subst name. discriminate O. }
  assert (N: l1 = l).
  { repeat (first [discriminate O | match type of O with match ?x with _ => _ end = _ => destruct x eqn:? | Some _ = Some _ => inv O end]);
    simpl in I; try contradiction; destruct I as [I | []]; inv I; auto. }
  subst l1. apply took_same; [discriminate | ]. intros sg0 X. inv X. discriminate RE.
- assert (N: l1 = l).
  { repeat (first [discriminate O | match type of O with match ?x with _ => _ end = _ => destruct x eqn:? | Some _ = Some _ => inv O end]);
    simpl in I; try contradiction; destruct I as [I | []]; inv I; auto. }
  subst l1. apply took_same; discriminate.
- destruct (give_any m) as [[m2 b2] | ] eqn:G; inv O. unfold give_any in G. destruct (Mem.alloc m _ _) as [ma ba] eqn:A.
  destruct (Mem.store _ _ _ _ _); inv G.
  split; [ | split; [intros [X | [(sg & X) _]]; discriminate X | intros [X | (sg & X)]; discriminate X]].
  destruct I as [I | [I | []]]; inv I; auto. intros b [<- | B]; [right; eapply Mem.fresh_block_alloc; eauto | auto].
- destruct args as [ | [ | | | | | b o] args]; try discriminate O. destruct (Ptrofs.eq_dec o Ptrofs.zero); [ | discriminate O].
  destruct (in_dec eq_block b l) as [IL | ]; [ | discriminate O]. destruct (in_dec eq_block b u); [ | discriminate O].
  destruct (Mem.free _ _ _ _); inv O. destruct I as [I | []]. inv I. split; [ | split].
  + intros x B. apply without_in in B. tauto.
  + intros _ b0 o0 more Y. inv Y. split; [exact IL | ]. intros B. apply without_in in B. tauto.
  + intros _. split; discriminate.
Qed.

(** One step of the run: the lists change only at the call of a function without a body. *)

Lemma nexts_lists: forall p texts check short x l x1, nexts p texts check short x = Some l -> In x1 l ->
  match at_state x with
  | Callstate (External ef _ _ _) args k m =>
      exists v m1, at_state x1 = Returnstate v k m1 /\ dead x1 = (gone (live x) (live x1) ++ dead x)%list /\ took ef args v (live x) (live x1) m
  | _ => live x1 = live x /\ dead x1 = dead x end.
Proof.
  intros * N I. unfold nexts in N. destruct (check x); [ | discriminate]. destruct (next p texts (at_state x)) as [s1 | ] eqn:NX.
- inv N. destruct I as [<- | []]. destruct (at_state x) as [ | [ | ] | ]; auto. discriminate NX.
- destruct (at_state x) as [f s k e le m | [ | ef tys res cc] args k m | v k m]; [ | discriminate N | | ].
  + repeat (first [discriminate N | match type of N with match ?x with _ => _ end = _ => destruct x | Some _ = Some _ => inv N end]);
    simpl in I; intuition; subst; auto.
  + destruct (outcomes ef args m (live x)) as [r | ] eqn:O.
    * inv N. apply in_map_iff in I. destruct I as ([[v m1] l1] & <- & I). exists v, m1. simpl. eauto using outcomes_took.
    * destruct (more_outcomes ef args m (live x) (unsized x)) as [r | ] eqn:O2; inv N. apply in_map_iff in I. destruct I as ([[[v m1] l1] u1] & <- & I).
      exists v, m1. simpl. eauto using more_took.
  + destruct k; try discriminate N. destruct (live x); inv N. contradiction.
Qed.

Section PROOF.

Variables (p: program) (texts: PTree.t block) (also: node -> bool).
Let ge := globalenv p.
Let check := fun x => fine_state p texts (dead x) (at_state x) && also x.
Hypothesis C: as_in_C p.
Hypothesis STAY: texts_stay p.
Hypothesis TG: forall x b, texts!x = Some b -> exists v, (prog_defmap p)!x = Some (Gvar v) /\ text v <> None.
Variable K: cont.
Hypothesis KK: is_call_cont K.

(** The memory when the call begins. *)

Variable M: mem.
Hypothesis SYM: symbols_valid p M.

(** New since then, and only one block of the run is there. *)

Definition its_own (j: meminj) (b: block) : Prop :=
  exists b', j b = Some (b', 0) /\ (forall b1 d, j b1 = Some (b', d) -> b1 = b) /\ ~ Mem.valid_block M b'.

Record fine_at (x: node) (j: meminj) (r: state) : Prop := {
  f_node: at_node p texts K x j r;
  f_own: forall b, In b (live x) \/ In b (dead x) -> its_own j b;
  f_new: forall b b' d, j b = Some (b', d) -> ~ Mem.valid_block M b' \/ exists y, Genv.find_symbol ge y = Some b';
  f_older: forall b, Mem.valid_block M b -> Mem.valid_block (memory r) b
}.

Lemma nexts_check: forall x l, nexts p texts check false x = Some l -> check x = true.
Proof. unfold nexts; intros * N. destruct (check x); [auto | discriminate]. Qed.

Lemma fine_step: forall x l j r r1, nexts p texts check false x = Some l -> fine_at x j r -> ~ returned K r -> may_step ge r r1 ->
  exists x1 j1, In x1 l /\ inject_incr j j1 /\ fine_at x1 j1 r1 /\ (forall b, In b (dead x) -> In b (dead x1))
    /\ (forall b', releases r r1 b' -> exists b, In b (dead x1) /\ j1 b = Some (b', 0)).
Proof using C STAY TG KK.
  intros * N [A OW NEW V] NR ST.
  destruct (node_step _ _ _ _ C STAY TG _ KK _ _ _ _ _ N A NR ST) as [[X _] | (x1 & j1 & I & IN & NW & A1 & _)]; [discriminate X | ].
  pose proof (nexts_lists _ _ _ _ _ _ _ N I) as NL.
  pose proof (covers_inject _ _ _ _ (a_covers _ _ _ _ _ _ A)) as MI.
  assert (KEEP: forall b, its_own j b -> its_own j1 b).
  { intros b (b' & J & O & F). exists b'. split; [auto | ]. split; [ | exact F]. intros b1 d J1. destruct (NW _ _ _ J1) as [X | [X _]]; [eauto | ].
    destruct X. exact (Mem.valid_block_inject_2 _ _ _ _ _ _ J MI). }
  exists x1, j1. split; [exact I | ]. split; [exact IN | ]. split; [constructor | split].
- exact A1.
- assert (FRESH: forall b, In b (live x1) -> ~ Mem.valid_block (memory (at_state x)) b -> its_own j1 b).
  { intros b B F. destruct (a_owned _ _ _ _ _ _ A1 _ B) as (b' & J). destruct (NW _ _ _ J) as [X | [X O]].
    - destruct F. eapply Mem.valid_block_inject_1; eauto.
    - exists b'. split; [exact J | ]. split; [exact O | ]. intros Y. exact (X (V _ Y)). }
  intros b B. destruct (at_state x) as [ | [ | ef tys res cc] args k m | ]; try (destruct NL as [E1 E2]; rewrite E1, E2 in B; auto; fail).
  destruct NL as (v & m1 & _ & E & (T & _)). destruct B as [B | B].
  + destruct (T _ B); [auto | apply FRESH; auto].
  + rewrite E in B. apply in_app_or in B. destruct B as [B | B]; [apply gone_in in B; destruct B; auto | auto].
- intros b b' d J. destruct (NW _ _ _ J) as [X | [X _]]; [eauto | ]. left. intros Y. exact (X (V _ Y)).
- intros b B. apply (proj1 (may_older _ _ _ ST)). auto.
- intros b B. destruct (at_state x) as [ | [ | ef tys res cc] args k m | ]; try (destruct NL as [_ E2]; rewrite E2; exact B).
  destruct NL as (v & m1 & _ & E & _). rewrite E. apply in_or_app. auto.
- intros b' R. unfold releases in R. destruct r as [ | [ | ef tys res cc] [ | [ | | | | | b1 o1] vargs] k' m' | ]; try contradiction.
  destruct r1 as [ | | v' k1 m1']; try contradiction. destruct R as [-> R].
  pose proof (a_covers _ _ _ _ _ _ A) as CV. pose proof (a_covers _ _ _ _ _ _ A1) as CV1.
  destruct (at_state x) as [ | [f | ef1 tys1 res1 cc1] args k m | ]; try (simpl in CV; inversion CV; fail).
  simpl in CV. destruct CV as (Q & _ & (l0 & more & BA & BV) & _). inv Q.
  destruct NL as (v & m1 & E1 & E & (_ & T2 & T3)). rewrite E1 in CV1. simpl in CV1.
  assert (IV: Val.inject j1 v v') by (inv CV1; auto). clear CV1.
  assert (R1: ef1 = EF_free \/ (exists sg, ef1 = EF_external "realloc" sg) /\ v <> Vnullptr).
  { destruct R as [R | [R NV]]; [auto | right]. split; [exact R | ]. intros ->. apply null_inject in IV. contradiction. }
  destruct T3 as [NE HD]; [tauto | ]. destruct BV as [ | v0 v0' args l0 V0 BV]; [contradiction | ]. simpl in HD. simpl in BA. injection BA as <- _.
  inv V0; [ | contradiction].
  destruct (T2 R1 _ _ _ eq_refl) as [B NB]. destruct (OW _ (or_introl B)) as (b2 & J & _).
  match goal with X: j ?b0 = Some (b', ?d) |- _ => assert (Z: Some (b', d) = Some (b2, 0)) by congruence end. inv Z.
  eexists. split; [ | apply IN; exact J]. rewrite E. apply in_or_app. left. apply gone_in. split; [exact B | ].
  intros B1. apply (NB B1). eapply Mem.valid_block_inject_1; eauto.
Qed.

(** *** What a checked state uses *)

(** This is new, or a global variable, and it was not released. *)

Definition sound (x: node) (j: meminj) (b': block) : Prop :=
  (~ Mem.valid_block M b' \/ exists y, Genv.find_symbol ge y = Some b') /\ forall b, In b (dead x) -> j b <> Some (b', 0).

Lemma sound_value: forall x j r b o b' o', fine_at x j r -> not_dead (dead x) b = true -> Val.inject j (Vptr b o) (Vptr b' o') -> sound x j b'.
Proof using.
  intros * F ND V. inv V. split; [eapply (f_new _ _ _ F); eauto | ]. intros b1 B J.
  destruct (f_own _ _ _ F b1) as (b2 & J2 & O & _); [auto | ]. assert (b2 = b') by congruence. subst b2.
  match goal with X: j b = Some _ |- _ => apply O in X; subst b1 end. unfold not_dead in ND. destruct (in_dec eq_block b (dead x)); [discriminate | contradiction].
Qed.

Lemma sound_symbol: forall x j r y b', fine_at x j r -> Genv.find_symbol ge y = Some b' -> sound x j b'.
Proof using SYM.
  intros * F Y. split; [eauto | ]. intros b B J. destruct (f_own _ _ _ F b) as (b2 & J2 & _ & N); [auto | ].
  assert (b2 = b') by congruence. subst b2. apply N. eapply SYM; eauto.
Qed.

Lemma sound_place: forall x j r e e' le le' m m' a b' o' bf, fine_at x j r -> same_env j e e' -> same_temps j le le' -> Mem.inject j m m' ->
  fine_place p texts (dead x) e le m a = true -> eval_lvalue ge e' le' m' a b' o' bf -> sound x j b'.
Proof using SYM.
  intros * F SE SL SM FP EV. pose proof (a_seen _ _ _ _ _ _ (f_node _ _ _ F)) as TX.
  pose proof (both_ok p texts _ _ _ _ _ _ _ SE SL SM TX) as [BV BL]. pose proof (BL _ _ _ _ EV) as IP. unfold fine_place in FP.
  destruct (fst (both p texts e le m a)) as [[[b o] bf1] | ]; [destruct IP; eapply sound_value; eauto | ]. clear IP.
  apply orb_true_iff in FP. destruct FP as [EW | NO].
- destruct a; try discriminate. simpl in EW. destruct (e!i) eqn:EI; [discriminate | ]. inv EV; [ | eapply sound_symbol; eauto].
  specialize (SE i). rewrite EI in SE. match goal with X: e'!i = Some _ |- _ => rewrite X in SE end. contradiction.
- destruct a; try discriminate. simpl in NO. inv EV. match goal with X: eval_expr _ _ _ _ _ _ |- _ => apply BV in X; rename X into V end.
  destruct (value p texts e le m a); try discriminate; inv V.
Qed.

Lemma uses_sound: forall x l j r b', nexts p texts check false x = Some l -> fine_at x j r -> uses ge r b' -> sound x j b'.
Proof using SYM.
  intros * N F U. pose proof (nexts_check _ _ N) as CH. unfold check in CH. apply andb_true_iff in CH. destruct CH as [CH _].
  pose proof (a_covers _ _ _ _ _ _ (f_node _ _ _ F)) as CV. pose proof (a_seen _ _ _ _ _ _ (f_node _ _ _ F)) as TX.
  assert (ST: exists f s k' e' le' m', r = State f s k' e' le' m').
  { destruct U as [r b A | ]; [ | eauto 8]. inv A; eauto 8. }
  destruct ST as (f & s & k' & e' & le' & m' & ->).
  assert (X: exists k e le m, at_state x = State f s k e le m /\ same_env j e e' /\ same_temps j le le' /\ Mem.inject j m m').
  { destruct (at_state x) as [ | [ | ] | ]; simpl in CV; try contradiction; inv CV. eauto 10. }
  destruct X as (k & e & le & m & AS & SE & SL & SM). clear CV. rewrite AS in CH. cbn [fine_state] in CH.
  apply andb_true_iff in CH. destruct CH as [R W]. rewrite forallb_forall in R.
  assert (PL: forall a o' bf, fine_place p texts (dead x) e le m a = true -> eval_lvalue ge e' le' m' a b' o' bf -> sound x j b')
    by (intros; eapply sound_place; eauto).
  inversion U as [r b A | f0 o a al k0 e0 le0 m0 v ef tys res cc a1 b ofs EV FF I1 NU E1]; subst.
- inv A.
  + match goal with X: In _ (values_of _) |- _ => apply R in X; rewrite forallb_forall in X; eauto end.
  + rewrite !andb_true_iff in W. destruct W as [[W _] _]. rewrite forallb_forall in W. eauto.
  + rewrite !andb_true_iff in W. destruct W as [[_ W] _]. eauto.
  + rewrite !andb_true_iff in W. destruct W as [_ W]. match goal with X: copied _ = true |- _ => rewrite X in W end. simpl in W.
    match goal with X: eval_expr _ _ _ _ _ _, Y: sem_cast _ _ _ _ = Some _ |- _ => pose proof (converted_same p texts _ _ _ _ _ _ _ SE SL SM TX _ _ _ _ X Y) as V end.
    destruct (converted _ _ _ _ _ _ _); try discriminate. eapply sound_value; eauto.
- unfold nexts in N. destruct (check x); [ | discriminate N]. rewrite AS in N. cbn [next at_state] in N.
  destruct a; try discriminate N. destruct t; try discriminate N.
  destruct (e!i) as [ | ] eqn:EI; [discriminate N | ].
  assert (E'I: e'!i = None) by (specialize (SE i); rewrite EI in SE; destruct (e'!i); [contradiction | auto]).
  destruct ((prog_defmap p)!i) as [[fd | ] | ] eqn:D; try discriminate N.
  assert (Z: External ef tys res cc = fd) by (eapply (callee_is p); [exact E'I | exact D | exact EV | exact FF]). subst fd.
  rewrite forallb_forall in W. specialize (W _ I1). rewrite NU in W. simpl in W.
  pose proof (value_same p texts _ _ _ _ _ _ _ SE SL SM TX _ _ E1) as V. unfold fine_value in W.
  destruct (value p texts e le m a1); try discriminate; try (inv V; fail). eapply sound_value; eauto.
Qed.

(** *** All steps *)

Lemma looked_whole: forall f x, looked_at p texts check false f nil x -> exists l, nexts p texts check false x = Some l /\ forall y, In y l -> looked_at p texts check false f nil y.
Proof using.
  intros * L. inv L; [eauto | ]. exfalso. match goal with X: stops_at _ _ _ _ _ = true |- _ => unfold stops_at in X;
    destruct (at_state x) as [? ? [ | | | | | ] ? ? ? | | ]; try discriminate X; destruct (live x); discriminate X end.
Qed.

Lemma fine_during: forall f r r2, during ge K r r2 -> forall x j, looked_at p texts check false f nil x -> fine_at x j r ->
  exists x2 j2, looked_at p texts check false f nil x2 /\ fine_at x2 j2 r2 /\ (forall b b', In b (dead x) -> j b = Some (b', 0) -> In b (dead x2) /\ j2 b = Some (b', 0)).
Proof using C STAY TG KK.
  intros f. induction 1 as [r | r r1 r2 NR ST D IH]; intros x j L F; [exists x, j; auto | ].
  destruct (looked_whole _ _ L) as (l & N & H). destruct (fine_step _ _ _ _ _ N F NR ST) as (x1 & j1 & I & IN & F1 & DD & _).
  destruct (IH _ _ (H _ I) F1) as (x2 & j2 & L2 & F2 & K2). exists x2, j2. split; [exact L2 | ]. split; [exact F2 | ].
  intros b b' B J. apply K2; auto.
Qed.

End PROOF.

(** ** What this shows

  In every call of such a function, in every run of the program:
  - what is used is new since the call began, or a global variable;
  - what is released is new since the call began, and it is not used later in the call. So it is not released again, either: [free] would use it;
  - when the call returns, everything that it got from [malloc] or [realloc] was released. *)

Theorem runs_right_right: forall p also n f, as_in_C p -> texts_stay p -> list_norepet (map fst (prog_defs p)) ->
  runs_right p also n (texts_of p) f = true ->
  forall s0 t0 args k m, initial_state p s0 -> star loose_step (globalenv p) s0 t0 (Callstate (Internal f) args k m) ->
  forall s1, during (globalenv p) k (Callstate (Internal f) args k m) s1 ->
  (forall b, uses (globalenv p) s1 b -> ~ Mem.valid_block m b \/ exists y, Genv.find_symbol (globalenv p) y = Some b)
  /\ forall s2, ~ returned k s1 -> may_step (globalenv p) s1 s2 ->
     (forall b, releases s1 s2 b -> ~ Mem.valid_block m b /\ forall s3, during (globalenv p) k s2 s3 -> ~ uses (globalenv p) s3 b)
     /\ (forall b v m', gives s1 s2 b -> during (globalenv p) k s2 (Returnstate v k m') -> freed m' b Ptrofs.zero).
Proof.
  intros * C STAY UNIQUE RR * IS S0 * D1. unfold runs_right in RR. pose proof RR as RA. cbv zeta in RA.
  destruct (star_keeps _ STAY _ _ _ S0) as [KK _]; [inv IS; exact Logic.I | ].
  pose proof (texts_good _ UNIQUE) as GOOD.
  assert (TG: forall x b, (fst (texts_of p))!x = Some b -> exists v, (prog_defmap p)!x = Some (Gvar v) /\ text v <> None).
  { intros x b1 T. destruct (proj1 GOOD _ _ T) as (v1 & l & D & T1 & _). exists v1. split; [exact D | congruence]. }
  destruct (PeanoNat.Nat.eq_dec (List.length args) (List.length (fn_params f))) as [LEN | NL].
  2: { assert (NS: forall r, ~ may_step (globalenv p) (Callstate (Internal f) args k m) r).
    { intros r X. apply NL. inversion X as [a t b2 LS | ]; subst. inv_loose LS.
      match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end. eapply bind_length; eauto. }
    assert (s1 = Callstate (Internal f) args k m) by (inv D1; [auto | exfalso; eapply NS; eauto]). subst s1. split.
    - intros b U. inversion U as [r b0 A | ]; subst. inv A.
    - intros s2 _ X. destruct (NS _ X). }
  pose proof (starts_here p f STAY UNIQUE _ _ _ _ _ IS S0 LEN) as A.
  assert (SYM: symbols_valid p m) by exact (a_valid _ _ _ _ _ _ A).
  set (x0 := mk_node (start (snd (texts_of p)) (Internal f)) nil nil nil nil) in *.
  assert (F0: fine_at p (fst (texts_of p)) k m x0 (onto p (fst (texts_of p))) (Callstate (Internal f) args k m)).
  { constructor; [exact A | intros b [[] | []] | | auto]. intros b b' d O. apply onto_inv in O. destruct O as (y & _ & F1 & _). eauto. }
  unfold releases_all in RA. apply andb_true_iff in RA. destruct RA as [RA _].
  destruct (run_looked _ _ _ _ _ _ _ _ RA) as (l0 & N0 & H0). assert (L0 := looked _ _ _ _ _ _ _ _ N0 H0). clear N0 H0 l0.
  destruct (fine_during _ _ also C STAY TG _ KK _ _ _ _ D1 _ _ L0 F0) as (x1 & j1 & L1 & F1 & _).
  destruct (looked_whole _ _ _ _ _ L1) as (l1 & N1 & H1).
  split; [intros b U; exact (proj1 (uses_sound _ _ _ _ _ SYM _ _ _ _ _ N1 F1 U)) | ].
  intros s2 NR ST. split; [ | intros b v m' G D2; eapply releases_all_right; eauto].
  intros b R. destruct (fine_step _ _ also C STAY TG _ KK _ _ _ _ _ _ N1 F1 NR ST) as (x2 & j2 & I & _ & F2 & _ & RD).
  destruct (RD _ R) as (b0 & B & J). split.
- destruct (f_own _ _ _ _ _ _ _ F2 b0 (or_intror B)) as (b' & J' & _ & V). assert (b' = b) by congruence. subst b'. exact V.
- intros s3 D2 U. destruct (fine_during _ _ also C STAY TG _ KK _ _ _ _ D2 _ _ (H1 _ I) F2) as (x3 & j3 & L3 & F3 & KEEP).
  destruct (looked_whole _ _ _ _ _ L3) as (l3 & N3 & _). destruct (KEEP _ _ B J) as [B3 J3].
  exact (proj2 (uses_sound _ _ _ _ _ SYM _ _ _ _ _ N3 F3 U) _ B3 J3).
Qed.
