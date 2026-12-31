(** * Nothing escapes

  [Checker] proves that no accepted program violates the discipline, as seen by a monitor
  that follows variables. This file proves that the monitor misses nothing: in an accepted
  program, a pointer to a tracked resource is only ever found in variables that the monitor
  knows about, so it cannot be used without being seen.

  The conclusion, [no_access_after_release], does not mention variables or handles: no
  statement of a followed function accesses the memory of a resource that has been
  released, however it obtained the pointer.

  [live_not_released] is about the other direction: what the monitor believes to be live has
  not been released by any function, primitives included.

  Primitives are not followed, so their signatures are not enough here: they could keep a
  copy of a pointer. [honest], in [Frames], says what is assumed of them. *)

From Stdlib Require Import Program.Equality Classical.
From compcert Require Import Coqlib Maps AST Integers Values Memory Memdata Globalenvs Events.
From compcert Require Import Smallstep Ctypes Cop Clight.
From Verown Require Import Loose.
From Verown Require Import Ownership ClightMonitor Simulation Invariant Contract Checker
  Numbers Provenance Frames.

Arguments alike : simpl never.

Section STEPS.

Variable sp: spec.
Variable ge: genv.

Notation world := (world ge).
Notation frame_ok := (frame_ok sp ge).
Notation frames := (frames sp ge).

(** ** Assignments *)

Lemma ptemps_assign: forall ce E e a1 a2, ptemps (assign_place ce E e a1 a2) = ptemps E.
Proof.
  intros. unfold assign_place. destruct (var_base _) as [[] | ]; auto. destruct (e!_); auto.
  destruct (overwrites _ _); auto. destruct (stored_handle _ _ _); auto.
Qed.

Lemma assign_place_some: forall ce E e a1 a2 id h,
  stored_handle E a1 a2 = Some h -> var_base a1 = Some (PVar id) -> e!id <> None ->
  assign_place ce E e a1 a2 = set_var id (Some h) E.
Proof.
  intros * HO VB NE. unfold assign_place. rewrite HO, VB. destruct (e!id); [ | congruence].
  destruct (overwrites _ _); auto.
Qed.

Lemma assign_place_none: forall ce E e a1 a2,
  stored_handle E a1 a2 = None ->
  assign_place ce E e a1 a2 = E
  \/ exists id, var_base a1 = Some (PVar id) /\ overwrites ce a1 = true /\ e!id <> None
       /\ assign_place ce E e a1 a2 = set_var id None E.
Proof.
  intros * HO. unfold assign_place. rewrite HO. destruct (var_base a1) as [[ | id] | ]; auto.
  destruct (e!id) eqn:X; auto. destruct (overwrites ce a1); auto. right. exists id. repeat split; auto. congruence.
Qed.

Lemma cast_copied: forall v2 t2 t1 m v,
  sem_cast v2 t2 t1 m = Some v -> copied t1 = true -> loads t2 = false.
Proof.
  unfold copied, sem_cast; intros * CV C.
  destruct t1; try discriminate C;
  try (destruct i, s; discriminate C); try (destruct f; discriminate C);
  destruct t2; auto; try discriminate CV;
  try (destruct i0; discriminate CV); try (destruct i1; discriminate CV);
  try (destruct f; discriminate CV); destruct v2; discriminate CV.
Qed.

(** The variable that an l-value is part of. *)

Lemma whole_root: forall a r d ex, path ge a = Some (r, d, ex) -> whole_type a = typeof r.
Proof.
  induction a; simpl; intros r d ex Q; try discriminate; try (destruct (root_ok _ _); inv Q; auto; fail).
  destruct (path ge a) as [[[r0 d0] ex0] | ]; [ | discriminate]. rewrite (IHa _ _ _ eq_refl).
  destruct (typeof a); try discriminate; destruct (_ ! _); try discriminate.
- destruct (field_offset _ _ _) as [[d' []] | ]; try discriminate.
  destruct (field_type _ _); try discriminate. destruct (_ && _); inv Q; auto.
- destruct (union_field_offset _ _ _) as [[d' []] | ]; try discriminate.
  destruct (_ && _); inv Q; auto.
Qed.

Lemma local_type: forall e le m a id l o b0 ty, var_base a = Some (PVar id) -> eval_lvalue ge e le m a l o b0 ->
  e!id = Some (l, ty) -> whole_type a = ty.
Proof.
  intros e le m. induction a; simpl; intros id l o b0 ty VB EL EB; try discriminate.
- inv VB. inv EL; congruence.
- assert (AM: access_mode (typeof a) = By_copy) by (inv EL; match goal with X: typeof a = _ |- _ => rewrite X end; auto).
  assert (Q: exists o', eval_expr ge e le m a (Vptr l o')) by (inv EL; eauto).
  destruct Q as (o' & Q). inv Q; try discriminate VB.
  match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end; try congruence; eauto.
  match goal with X: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv X end.
Qed.

Lemma path_var: forall a id r d ex, var_base a = Some (PVar id) -> path ge a = Some (r, d, ex) ->
  exists ty, r = Evar id ty.
Proof.
  induction a; simpl; intros id r d ex VB Q; try discriminate.
- inv VB. destruct (root_ok _ _); inv Q. eauto.
- destruct (path ge a) as [[[r0 d0] ex0] | ]; [ | discriminate]. pose proof (IHa _ _ _ _ VB eq_refl) as X.
  destruct (typeof a); try discriminate; destruct (_ ! _); try discriminate.
  + destruct (field_offset _ _ _) as [[d' []] | ]; try discriminate.
    destruct (field_type _ _); try discriminate. destruct (_ && _); inv Q; auto.
  + destruct (union_field_offset _ _ _) as [[d' []] | ]; try discriminate.
    destruct (_ && _); inv Q; auto.
Qed.

Section PLACES.

Variables (L: ledger) (B: block -> option resource) (H: homes) (m: mem) (K: cont).
Variables (d: nat) (f: function) (e: env) (le: temp_env) (E: penv).
Hypothesis W: world B H m K.
Hypothesis F: frame_ok L B H m d f e le E.

Lemma number_value_ok: forall a v, eval_expr ge e le m a v -> open (hidden_of sp f) (derefs (number_place ge) a) ->
  number_value ge (hidden_of sp f) E a = true -> forall b o, v = Vptr b o -> ~ private H b /\ ~ tracked B b.
Proof.
  assert (SMALL: forall a v, eval_expr ge e le m a v -> is_small (typeof a) = true ->
    match a with Evar _ _ | Ederef _ _ | Efield _ _ _ => True | _ => False end ->
    forall b o, v = Vptr b o -> False).
  { intros a v EV SM LV b o ->. inv EV; try contradiction.
    2: { match goal with X: fits_type _ _ |- _ => apply fits_points in X end. simpl in SM. destruct ty; discriminate. }
    match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end;
    try (match goal with X: access_mode _ = _ |- _ => destruct (typeof a) as [ | [] [] | | [] | | | | | ]; discriminate end).
    - match goal with X: Mem.loadv _ _ _ = _ |- _ => apply load_points with (ty := typeof a) in X; [ | assumption] end.
      destruct (typeof a); discriminate.
    - match goal with X: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv X end. }
  assert (BASE: forall a v, eval_expr ge e le m a v -> open (hidden_of sp f) (derefs (number_place ge) a) ->
    match handle_of E a with None => none_hidden (hidden_of sp f) (addrs false a) | Some _ => false end = true ->
    forall b o, v = Vptr b o -> ~ private H b /\ ~ tracked B b).
  { intros a v EV O N b o ->. destruct (handle_of E a) eqn:HO; [discriminate | ].
    apply none_hidden_open in N.
    assert (U: unique E a).
    { intros q h I LK. destruct (first_handle_in _ _ _ _ I LK) as (h' & X). unfold handle_of in HO. congruence. }
    destruct (eval_value sp ge L B H m K d f e le E W F _ _ EV O U N _ _ eq_refl) as (_ & NP & Z).
    split; auto. unfold tracked. destruct (B b) as [r | ]; [ | congruence].
    destruct (Z _ eq_refl) as (h & X & _). congruence. }
  induction a; intros v EV O N b0 o0 ->; cbn [number_value] in N; apply orb_true_iff in N;
  (destruct N as [N | N]; [eapply BASE; eauto | ]); try discriminate N;
  try (exfalso; eapply SMALL; [exact EV | exact N | exact I | reflexivity]).
- (* binary *)
  apply andb_true_iff in N. destruct N as [N1 N2]. simpl in O. apply open_app in O. destruct O as [O1 O2].
  assert (C: exists v1 v2, eval_expr ge e le m a1 v1 /\ eval_expr ge e le m a2 v2
    /\ computed ge b v1 (typeof a1) v2 (typeof a2) m (Vptr b0 o0)).
  { inv EV; [ | match goal with X: eval_lvalue _ _ _ _ (Ebinop _ _ _ _) _ _ _ |- _ => inv X end | ]; unfold computed; eauto 6. }
  destruct C as (v1 & v2 & E1 & E2 & C). apply binary_ptr in C. destruct C as [(o1 & ->) | (o2 & ->)]; eauto.
- (* cast *)
  inv EV; [ | match goal with X: eval_lvalue _ _ _ _ (Ecast _ _) _ _ _ |- _ => inv X end].
  match goal with X: sem_cast _ _ _ _ = _ |- _ => apply cast_ptr in X; subst end. eauto.
- (* field *)
  apply orb_true_iff in N. destruct N as [N | N]; [exfalso; eapply SMALL; [exact EV | exact N | exact I | reflexivity] | ].
  apply andb_true_iff in N. destruct N as [LG N]. destruct t as [ | | s a' | | | | | | ]; try discriminate LG.
  inv EV. match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => rename X into LV end.
  match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end; try discriminate;
    try (match goal with X: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv X end; fail).
  match goal with X: access_mode _ = _ |- _ => inv X end.
  match goal with X: Mem.loadv _ _ _ = _ |- _ => apply loadv_load in X; pose proof (load_ptr_at _ _ _ _ _ _ X) as I end.
  assert (IN: ptr_in m loc b0) by (apply ptr_in_at; eauto).
  destruct (w_memory _ _ _ _ _ W _ _ IN) as (_ & NP & TP). split; auto. intros TB.
  destruct (place_numbers sp ge L B H m K d f e le E W F _ _ _ _ N LV (TP TB)) as (_ & PL).
  eapply (w_numbers _ _ _ _ _ W); [ | exact I | exact TB].
  rewrite <- (Z.add_0_r (Ptrofs.unsigned ofs)). apply PL. apply number_long.
  change (sizeof ge (Tlong s a')) with 8. lia.
Qed.

End PLACES.

(** What an expression that uses only variables that are not followed gives access to is not tracked. *)

Section UNFOLLOWED.

Variables (L: ledger) (B: block -> option resource) (H: homes) (m: mem) (K: cont).
Variables (d: nat) (f: function) (e: env) (le: temp_env) (E: penv).
Hypothesis W: world B H m K.
Hypothesis F: frame_ok L B H m d f e le E.

Lemma unfollowed_root: forall x q b, unfollowed (hidden_of sp f) E x = true -> In q (roots false x) ->
  holds e le m q b -> tracked B b -> False.
Proof.
  unfold unfollowed; intros x q b U I HB TB. apply andb_true_iff in U. destruct U as [_ U].
  rewrite forallb_forall in U. specialize (U _ I).
  assert (TB': tracked B b) by exact TB. unfold tracked in TB'. destruct (B b) as [r | ] eqn:X; [ | congruence].
  destruct (holds_handle sp ge L B H m d f e le E F _ _ _ HB X) as (h & LK & _).
  unfold is_tracked in U. rewrite LK in U. simpl in U. destruct q as [ | id]; [discriminate | ].
  destruct HB as (b' & ty & EB & PI). apply negb_true_iff in U.
  destruct (w_memory _ _ _ _ _ W _ _ PI) as (_ & _ & TP).
  apply (vars_private sp ge L B H m K d f e le E W F) in EB. destruct EB as (_ & EB).
  apply EB in TP; auto. congruence.
Qed.

Lemma unfollowed_value: forall x v b o, unfollowed (hidden_of sp f) E x = true -> open (hidden_of sp f) (derefs (number_place ge) x) ->
  eval_expr ge e le m x v -> v = Vptr b o -> ~ tracked B b /\ ~ private H b.
Proof.
  intros x v b o U O EX VE.
  destruct (proj1 (origin sp ge L B H m K d f e le E W F) _ _ EX O _ _ VE) as (R & A & _). split.
- intros TB. destruct (R TB) as (q & I & HB). eapply unfollowed_root; eauto.
- unfold unfollowed in U. apply andb_true_iff in U. destruct U as [U1 _]. apply none_hidden_open in U1.
  eapply open_not_hidden with (2 := U1); eauto using vars_private.
Qed.

End UNFOLLOWED.

Section ASSIGN.

Variables (L: ledger) (B: block -> option resource) (H: homes) (m: mem) (K: cont).
Variables (d: nat) (f: function) (e: env) (le: temp_env) (E: penv).
Hypothesis W: world B H m K.
Hypothesis F: frame_ok L B H m d f e le E.

Variables (a1 a2: expr) (loc: block) (ofs: ptrofs) (bf: bitfield) (v2 v: val) (m': mem).
Hypothesis TI: tight ge sp (hidden_of sp f) e E (Sassign a1 a2).
Hypothesis LV: eval_lvalue ge e le m a1 loc ofs bf.
Hypothesis RV: eval_expr ge e le m a2 v2.
Hypothesis CV: sem_cast v2 (typeof a2) (typeof a1) m = Some v.
Hypothesis AL: assign_loc ge (typeof a1) m loc ofs bf v m'.

Lemma var_base_root: forall a q, var_base a = Some q -> In q (roots true a).
Proof.
  destruct a; simpl; intros q X; try discriminate; [inv X; auto | rewrite X; simpl; auto].
Qed.

Lemma brought_ok: forall b, brings ge m (typeof a1) v b ->
  Mem.valid_block m b /\ ~ private H b
  /\ forall r, B b = Some r -> exists h, stored_handle E a1 a2 = Some h /\ has L h r.
Proof.
  destruct TI as (O & _ & U & _ & CB & _). simpl in O.
  apply open_app in O. destruct O as [_ O]. apply open_app in O. destruct O as [O2 OA].
  intros b BR. unfold brings in BR. destruct (copied (typeof a1)) eqn:C.
- pose proof (cast_copied _ _ _ _ _ CV C) as LD.
  destruct BR as (b2 & o2 & VE & y0 & _ & P). assert (P': ptr_in m b2 b) by (apply ptr_in_at; eauto). clear P. rename P' into P.
  rewrite VE in CV. apply cast_ptr in CV.
  destruct (w_memory _ _ _ _ _ W _ _ P) as (V & NP & TP). split; auto. split; auto.
  intros r X. assert (P2: private H b2) by (apply TP; unfold tracked; congruence).
  destruct (proj1 (origin sp ge L B H m K d f e le E W F) _ _ RV O2 _ _ CV) as (_ & AD & BA).
  destruct (var_base a2) as [q | ] eqn:VB;
    [assert (SH: stored_handle E a1 a2 = handle_of E a2)
       by (unfold stored_handle, by_address; rewrite VB, andb_false_r; reflexivity)
    | exfalso; destruct (CB eq_refl) as [Z | Z]; [congruence | ];
        eapply open_not_hidden; eauto using vars_private].
  destruct (BA LD _ VB) as (id & -> & [(ty & Y) | (_ & _ & Y)]); [ | contradiction].
  apply var_base_root in VB. rewrite <- roots_lv in VB by auto.
  destruct (f_vars _ _ _ _ _ _ _ _ _ _ _ F _ _ _ Y) as (_ & _ & Z).
  destruct (Z _ _ P X) as (h & Z1 & Z2). exists h; split; auto.
  rewrite SH. eapply U; eauto.
- replace (stored_handle E a1 a2) with (handle_of E a2)
    by (unfold stored_handle, by_address; rewrite C; reflexivity).
  destruct BR as (o & VE). rewrite VE in CV. apply cast_ptr in CV.
  eapply eval_value; eauto.
Qed.

Lemma brought_unfollowed: unfollowed (hidden_of sp f) E a2 = true ->
  forall b, brings ge m (typeof a1) v b -> ~ tracked B b.
Proof.
  destruct TI as (O & _). simpl in O.
  apply open_app in O. destruct O as [_ O]. apply open_app in O. destruct O as [O2 _].
  intros UF b BR TB. unfold brings in BR. destruct (copied (typeof a1)) eqn:C.
- pose proof (cast_copied _ _ _ _ _ CV C) as LD.
  destruct BR as (b2 & o2 & VE & y0 & _ & P). assert (P': ptr_in m b2 b) by (apply ptr_in_at; eauto). clear P. rename P' into P.
  rewrite VE in CV. apply cast_ptr in CV.
  destruct (w_memory _ _ _ _ _ W _ _ P) as (V & NP & TP).
  destruct (proj1 (origin sp ge L B H m K d f e le E W F) _ _ RV O2 _ _ CV) as (_ & AD & BA).
  destruct (var_base a2) as [q | ] eqn:VB.
  + destruct (BA LD _ VB) as (id & -> & [(ty & Y) | (_ & _ & Y)]); [ | apply Y; auto].
    apply var_base_root in VB. rewrite <- roots_lv in VB by auto.
    eapply (unfollowed_root _ _ _ _ _ _ _ _ _ _ W F); [exact UF | exact VB | exists b2, ty; eauto | exact TB].
  + pose proof UF as UF'. unfold unfollowed in UF'. apply andb_true_iff in UF'. destruct UF' as [U1 _].
    apply none_hidden_open in U1. eapply open_not_hidden with (2 := U1); eauto using vars_private.
- destruct BR as (o & VE). rewrite VE in CV. apply cast_ptr in CV.
  destruct (unfollowed_value _ _ _ _ _ _ _ _ _ _ W F _ _ _ _ UF O2 RV CV) as (NT & _). auto.
Qed.

Lemma stored_in: forall b' b, ptr_in m' b' b -> ptr_in m b' b \/ (b' = loc /\ brings ge m (typeof a1) v b).
Proof. intros. eapply assign_ptr; eauto. Qed.

(** A tracked pointer is stored in a variable that may hold it. *)

Lemma target_var: forall h, stored_handle E a1 a2 = Some h -> exists id ty,
  var_base a1 = Some (PVar id) /\ e!id = Some (loc, ty)
  /\ (forall b, brings ge m (typeof a1) v b -> tracked B b -> hidden_of sp f id = true)
  /\ (overwrites ge a1 = true \/ lookup E (PVar id) = None \/ lookup E (PVar id) = Some h).
Proof.
  intros h HO. destruct TI as (O & _ & _ & ST & _). simpl in O.
  apply open_app in O. destruct O as [O1 _].
  destruct (ST _ HO) as (id & VB & HI & NE & C).
  destruct (proj2 (origin sp ge L B H m K d f e le E W F) _ _ _ _ LV O1) as (_ & _ & BA).
  destruct (BA _ VB) as (id' & X & [(ty & Y) | (Y & _)]); inv X; [ | congruence].
  exists id', ty. split; auto. split; auto. split; auto.
  intros b BR TB. destruct HI as [HI | HI]; auto. exfalso. eapply brought_unfollowed; eauto.
Qed.

Lemma stored_tracked: forall b' b r, ptr_in m' b' b -> B b = Some r ->
  ptr_in m b' b \/ exists h, b' = loc /\ stored_handle E a1 a2 = Some h /\ has L h r.
Proof.
  intros * P X. destruct (stored_in _ _ P) as [ | [-> BR]]; auto. right.
  apply brought_ok in BR. destruct BR as (_ & _ & Y). destruct (Y _ X) as (h & Z). eauto.
Qed.

Lemma assign_unchanged: unchanged B H m B H m'.
Proof.
  destruct (assign_perm _ _ _ _ _ _ _ _ AL) as [PE NX]. constructor.
- intros b V. unfold Mem.valid_block in *. rewrite NX. auto.
- intros. apply PE; auto.
- tauto.
Qed.

(** No tracked pointer is stored where a number is. *)

Lemma assign_numbers: numbers_clean (tracked B) (places H) m'.
Proof.
  intros b' b x N P T. destruct (assign_into _ _ _ _ _ _ _ _ AL _ _ _ P) as [O | (-> & RG & BR)].
  { eapply (w_numbers _ _ _ _ _ W); eauto. }
  assert (BR': brings ge m (typeof a1) v b).
  { unfold brings. destruct (copied (typeof a1)); auto. destruct BR as (b2 & o2 & VE & Q).
    exists b2, o2. split; auto. exists (x - Ptrofs.unsigned ofs). split; [lia | exact Q]. }
  unfold tracked in T. destruct (B b) as [r | ] eqn:BB; [ | congruence].
  destruct (brought_ok _ BR') as (_ & _ & Z). destruct (Z _ BB) as (h & HO & _). clear Z.
  destruct (target_var _ HO) as (id & ty & VB & EB & HI & _).
  apply (f_places _ _ _ _ _ _ _ _ _ _ _ F _ _ _ _ EB) in N. destruct N as (_ & ST & N).
  destruct TI as (OO & _ & _ & _ & _ & SN). rewrite HO in SN. specialize (SN ltac:(discriminate)).
  apply orb_true_iff in SN. destruct SN as [SN | SN].
  2: { eapply brought_unfollowed; eauto. unfold tracked; congruence. }
  apply orb_true_iff in SN. destruct SN as [SN | SN].
  2: { apply andb_true_iff in SN. destruct SN as [CP SN]. apply negb_true_iff in CP. rewrite CP in BR.
       destruct BR as (o2 & VE). rewrite VE in CV. apply cast_ptr in CV.
       simpl in OO. apply open_app in OO. destruct OO as [_ OO]. apply open_app in OO. destruct OO as [O2 _].
       destruct (number_value_ok _ _ _ _ _ _ _ _ _ _ W F _ _ RV O2 SN _ _ CV) as (_ & NT). apply NT. unfold tracked; congruence. }
  unfold spares_numbers in SN. rewrite (local_type _ _ _ _ _ _ _ _ _ VB LV EB), ST in SN. simpl in SN.
  destruct (path ge a1) as [[[r1 d1] ex1] | ] eqn:P1; [ | discriminate].
  destruct (path_eval _ _ _ _ _ _ _ _ LV _ _ _ P1) as (_ & o1 & L1 & OE).
  assert (V1: exists i t, r1 = Evar i t) by (destruct (path_var _ _ _ _ _ VB P1); eauto).
  assert (RO: root_ok ge r1 = true) by (destruct (path_root _ _ _ _ _ P1) as [[X _] | [X _]]; exact X).
  destruct (root_whole _ _ _ _ _ _ _ RO V1 L1) as (-> & B1). specialize (OE B1).
  rewrite Ptrofs.unsigned_zero in OE. simpl in OE.
  rewrite <- (local_type _ _ _ _ _ _ _ _ _ VB LV EB), (whole_root _ _ _ _ P1) in N.
  replace x with (d1 + (x - Ptrofs.unsigned ofs)) in N by lia.
  assert (RX: 0 <= x - Ptrofs.unsigned ofs < sizeof ge (typeof a1)) by lia.
  destruct (number_path _ _ _ _ _ _ P1 RX N) as (-> & N1).
  destruct (copied (typeof a1)) eqn:CP.
  2: { destruct BR as (o2 & VE). rewrite VE in CV. apply cast_points in CV.
       destruct (typeof a1); try discriminate SN; try discriminate CV; inv N1; discriminate. }
  apply andb_true_iff in SN. destruct SN as [S2 AK].
  destruct BR as (b2 & o2 & VE & Q). rewrite VE in CV. apply cast_ptr in CV.
  assert (Q': ptr_in m b2 b) by (apply ptr_in_at; eauto).
  assert (AM: access_mode (typeof a2) = By_copy).
  { unfold alike in AK. destruct (typeof a2); try discriminate AK. auto. }
  assert (TB: tracked B b) by (unfold tracked; congruence).
  assert (P2: exists r2 d2 ex2, path ge a2 = Some (r2, d2, ex2)).
  { unfold number_place in S2. destruct (path ge a2) as [[[]] | ]; [eauto | discriminate]. }
  destruct P2 as (r2 & d2 & ex2 & P2).
  destruct (path_value _ _ _ _ _ _ _ (or_introl AM) ltac:(rewrite <- CV; exact RV) _ _ _ P2) as (bf2 & LV2).
  destruct (w_memory _ _ _ _ _ W _ _ Q') as (_ & _ & PV).
  destruct (place_numbers sp ge L B H m K d f e le E W F _ _ _ _ S2 LV2 (PV TB)) as (_ & PL).
  eapply (w_numbers _ _ _ _ _ W); [ | exact Q | exact TB]. apply PL.
  rewrite alike_sym in AK. eapply alike_number; eauto.
Qed.

Lemma assign_world: world B H m' K.
Proof.
  destruct (assign_perm _ _ _ _ _ _ _ _ AL) as [PE NX].
  assert (VA: forall b, Mem.valid_block m b -> Mem.valid_block m' b)
    by (unfold Mem.valid_block; intros; rewrite NX; auto).
  constructor.
- intros b' b P. destruct (stored_in _ _ P) as [Q | [-> BR]].
  + destruct (w_memory _ _ _ _ _ W _ _ Q) as (X & Y & Z). auto.
  + destruct (brought_ok _ BR) as (X & Y & Z). split; auto. split; auto.
    intros T. unfold tracked in T. destruct (B b) as [r | ] eqn:BB; [ | congruence].
    destruct (Z _ eq_refl) as (h & HO & _). destruct (target_var _ HO) as (id & ty & _ & Q & HI & _).
    destruct (f_vars _ _ _ _ _ _ _ _ _ _ _ F _ _ _ Q) as (Q1 & _). rewrite (HI b BR) in Q1 by (unfold tracked; congruence).
    exists d, id; auto.
- intros b T. destruct (w_tracked _ _ _ _ _ W _ T); auto.
- intros b T. destruct (w_homes _ _ _ _ _ W _ T) as (X & [Y | Y]); split; auto.
  right. intros x P. apply (Y x). apply PE. auto.
- intros id b X. destruct (w_globals _ _ _ _ _ W _ _ X) as (Y1 & Y2 & Y3). auto.
- exact assign_numbers.
- apply W.
Qed.

(** After an assignment to the only pointer of a structure, all tracked pointers in it are new. *)

Lemma replaced: forall id b0 ty0 b r, overwrites ge a1 = true -> var_base a1 = Some (PVar id) -> e!id = Some (b0, ty0) ->
  ptr_in m' b0 b -> B b = Some r -> exists h, stored_handle E a1 a2 = Some h /\ has L h r.
Proof.
  intros id b0 ty0 b r OV VB X P BB.
  destruct (f_vars _ _ _ _ _ _ _ _ _ _ _ F _ _ _ X) as (F1 & F2 & _).
  assert (Q: brings ge m (typeof a1) v b).
  2: { destruct (brought_ok _ Q) as (_ & _ & Y); auto. }
  destruct (assign_perm _ _ _ _ _ _ _ _ AL) as [PE _].
  assert (OC: (exists i t, a1 = Evar i t) \/ match path ge a1 with
      | Some (Evar _ ty, d, true) => is_struct ty && Numbers.is_pointer (typeof a1) && sole ge 20 ty d
      | _ => false end = true)
    by (clear - OV; destruct a1; try discriminate OV; [left; eauto | right; exact OV]).
  destruct OC as [(id1 & ty1 & EA) | OV'].
- assert (Y: b0 = loc /\ ty0 = typeof a1 /\ ofs = Ptrofs.zero /\ bf = Full).
  { pose proof LV as LV'. rewrite EA in LV', VB |- *. simpl in VB |- *. clear - LV' VB X. inv VB. inv LV'; [ | congruence]. repeat split; congruence. }
  destruct Y as (Y1 & Y2 & Y3 & Y4). rewrite Y1 in P, F2. rewrite Y2 in F2. pose proof AL as AL'. rewrite Y3, Y4 in AL'.
  eapply assign_whole; eauto.
- clear OV. rename OV' into OV.
  destruct (path ge a1) as [[[r1 d1] ex1] | ] eqn:P1; [ | discriminate].
  destruct r1; try discriminate. destruct ex1; [ | discriminate]. rewrite !andb_true_iff in OV. destruct OV as [[ST IP] SO].
  destruct (path_var _ _ _ _ _ VB P1) as (ty2 & Z). inv Z.
  destruct (path_eval _ _ _ _ _ _ _ _ LV _ _ _ P1) as (-> & o1 & L1 & OE).
  assert (RO: root_ok ge (Evar id ty2) = true) by (destruct (path_root _ _ _ _ _ P1) as [[Y _] | [Y _]]; exact Y).
  destruct (root_whole _ _ _ _ _ _ _ RO ltac:(eauto) L1) as (-> & B1). specialize (OE B1).
  rewrite Ptrofs.unsigned_zero in OE. simpl in OE.
  assert (Y: loc = b0 /\ ty2 = ty0) by (clear - L1 X; inv L1; [split; congruence | congruence]).
  destruct Y as (-> & ->).
  apply ptr_in_at in P. destruct P as (x & P).
  destruct (assign_at _ _ _ _ _ _ _ _ AL _ _ _ P) as [(O & NI) | (_ & BR)]; auto. exfalso.
  assert (R: 0 <= x < sizeof ge ty0).
  { apply F2. apply PE. destruct P as (? & ? & ? & P & _). eapply Mem.perm_max, Mem.perm_implies; [exact P | constructor]. }
  assert (TB: tracked B b) by (unfold tracked; congruence).
  destruct (sole_ok _ _ _ _ _ SO R) as [N | N].
  + assert (PV: private H b0) by (eapply w_memory; eauto; apply ptr_in_at; eauto).
    eapply (w_numbers _ _ _ _ _ W); [ | exact O | exact TB]. eapply f_places; eauto. split; [ | split; auto].
    destruct PV as (d' & i' & PV). congruence.
  + apply NI. split; auto. split; auto. destruct (typeof a1); try discriminate IP. simpl. change Archi.ptr64 with true. simpl. lia.
Qed.

Lemma assign_frame: frame_ok L B H m' d f e le (assign_place ge E e a1 a2).
Proof.
  constructor.
- intros id w X. rewrite ptemps_assign. eapply value_moves; eauto using assign_unchanged, moves_refl.
  eapply f_temps; eauto.
- intros id0 b0 ty0 X. destruct (f_vars _ _ _ _ _ _ _ _ _ _ _ F _ _ _ X) as (F1 & F2 & F3).
  split; auto. split.
  { intros x P. apply F2. eapply u_perm; eauto using assign_unchanged.
    eapply w_homes; eauto. congruence. }
  intros b r P BB.
  (* every pointer in the variable is replaced *)
  assert (WH: overwrites ge a1 = true -> var_base a1 = Some (PVar id0) -> exists h, stored_handle E a1 a2 = Some h /\ has L h r)
    by (intros OV VB; eapply replaced; eauto).
  destruct (stored_handle E a1 a2) as [h | ] eqn:HO.
  + destruct (target_var _ HO) as (id & ty & VB & Q & HI & C).
    rewrite (assign_place_some _ _ _ _ _ _ _ HO VB) by congruence. simpl.
    destruct (peq id0 id).
    * subst id0. rewrite PTree.gss. exists h; split; auto.
      destruct C as [OV | C].
      { destruct (WH OV VB) as (h' & Y & Z). congruence. }
      destruct (stored_tracked _ _ _ P BB) as [O | (h' & _ & Y & Z)]; [ | congruence].
      destruct (F3 _ _ O BB) as (h0 & Y & Z). simpl in C. destruct C; congruence.
    * rewrite PTree.gso by auto.
      destruct (stored_tracked _ _ _ P BB) as [O | (h' & -> & _)]; eauto.
      destruct (f_vars _ _ _ _ _ _ _ _ _ _ _ F _ _ _ Q) as (Q1 & _). congruence.
  + assert (O: ptr_in m b0 b).
    { destruct (stored_tracked _ _ _ P BB) as [O | (h' & _ & Y & _)]; [auto | congruence]. }
    destruct (assign_place_none ge E e a1 _ HO) as [-> | (id & VB & OV & _ & ->)]; eauto.
    simpl. destruct (peq id0 id).
    * subst id0. destruct (WH OV VB) as (h' & Y & _). congruence.
    * rewrite PTree.gro by auto. eauto.
- intros. eapply f_places; eauto.
Qed.

Lemma assign_frames: forall k fl, frames L B H m k fl -> d = length fl -> frames L B H m' k fl.
Proof.
  intros * FS D. eapply frames_move; eauto using assign_unchanged, moves_refl.
  intros b d0 id h b' r X LT P BB.
  destruct (stored_tracked _ _ _ P BB) as [O | (h' & -> & HO & _)]; auto.
  destruct (target_var _ HO) as (id' & ty & _ & Q & _).
  destruct (f_vars _ _ _ _ _ _ _ _ _ _ _ F _ _ _ Q) as (Q1 & _).
  exfalso. assert (d = d0) by congruence. lia.
Qed.

End ASSIGN.

(** ** Pointers that remain, by position *)

Lemma free_list_at: forall l m m', Mem.free_list m l = Some m' ->
  forall b' b x, ptr_at m' b' b x -> ptr_at m b' b x.
Proof.
  induction l as [ | [[b0 lo0] hi0] l]; simpl; intros m m' FL b' b x PT.
- inv FL. auto.
- destruct (Mem.free m b0 lo0 hi0) as [m1 | ] eqn:FR; try discriminate.
  apply (IHl _ _ FL) in PT. destruct PT as (ofs & q & n & PR & G). exists ofs, q, n. split.
  + eapply Mem.perm_free_3; eauto.
  + apply Mem.free_result in FR. subst m1. exact G.
Qed.

Local Transparent Mem.alloc.

Lemma alloc_at: forall m lo hi m1 b1, Mem.alloc m lo hi = (m1, b1) ->
  forall b' b x, ptr_at m1 b' b x -> ptr_at m b' b x.
Proof.
  intros * A b' b x (ofs & q & n & PR & G). pose proof (Mem.alloc_result _ _ _ _ _ A) as N.
  assert (C: Mem.mem_contents m1 = PMap.set (Mem.nextblock m) (ZMap.init Undef) (Mem.mem_contents m)).
  { unfold Mem.alloc in A. inv A. reflexivity. }
  rewrite C, PMap.gsspec in G. destruct (peq b' (Mem.nextblock m)) as [E | NE].
- rewrite ZMap.gi in G. discriminate.
- exists ofs, q, n. split; auto. eapply Mem.perm_alloc_4; eauto. congruence.
Qed.

Local Opaque Mem.alloc.

Lemma alloc_variables_at: forall e m vars e' m', alloc_variables ge e m vars e' m' ->
  forall b' b x, ptr_at m' b' b x -> ptr_at m b' b x.
Proof. induction 1; intros; auto. eapply alloc_at; eauto. Qed.

(** ** Entering a function *)

Record entered (B: block -> option resource) (H0: homes) (m0: mem) (d: nat) (hid: ident -> bool)
               (H: homes) (e: env) (m: mem) : Prop := {
  en_memory: confined (tracked B) (private H) m;
  en_tracked: forall b, tracked B b -> Mem.valid_block m b /\ H b = None;
  en_vars: forall id b ty, e!id = Some (b, ty) ->
    H b = Some (d, id, hid id) /\ (forall x, Mem.perm m b x Max Nonempty -> 0 <= x < sizeof ge ty)
    /\ forall b', ~ ptr_in m b b';
  en_homes: forall b, H b <> None -> Mem.valid_block m b
    /\ (Mem.valid_block m0 b \/ exists id ty, e!id = Some (b, ty));
  en_old: unchanged B H0 m0 B H m;
  en_contents: forall b' b, ptr_in m b' b -> ptr_in m0 b' b;
  en_numbers: numbers_clean (tracked B) (places H) m;
  en_private: forall b x, places H b x -> private H b;
  en_places: forall id b ty x, e!id = Some (b, ty) ->
    (places H b x <-> hid id = true /\ numeric ge ty x)
}.

Lemma ptr_in_valid: forall m b' b, ptr_in m b' b -> Mem.valid_block m b'.
Proof. intros m b' b (o & ofs & q & n & P & _). eapply Mem.perm_valid_block; eauto. Qed.

Lemma alloc_entered: forall B H0 m0 d hid e m vars e' m',
  alloc_variables ge e m vars e' m' -> list_norepet (var_names vars) ->
  (forall id, In id (var_names vars) -> e!id = None) ->
  forall H, entered B H0 m0 d hid H e m -> exists H', entered B H0 m0 d hid H' e' m'.
Proof.
  induction 1; simpl; intros ND FR HA EN; eauto. inv ND.
  match goal with X: Mem.alloc _ _ _ = _ |- _ => rename X into AL end.
  pose proof (Mem.alloc_result _ _ _ _ _ AL) as BE.
  assert (NV: ~ Mem.valid_block m b1) by (eapply Mem.fresh_block_alloc; eauto).
  assert (OLD: forall b, Mem.valid_block m b -> Mem.valid_block m1 b)
    by (intros; eapply Mem.valid_block_alloc; eauto).
  assert (PT: forall b' b, ptr_in m1 b' b -> ptr_in m b' b) by (intros; eapply alloc_ptr; eauto).
  set (HB := mk_homes (fun b => if eq_block b b1 then Some (d, id, hid id) else HA b)
    (fun b x => if eq_block b b1 then hid id = true /\ numeric ge ty x else places HA b x)).
  assert (HO: forall b, Mem.valid_block m b -> HB b = HA b).
  { intros b V. simpl. destruct (eq_block b b1); auto. congruence. }
  assert (HN: HA b1 = None).
  { destruct (HA b1) eqn:X; auto. exfalso. apply NV. eapply en_homes; eauto. congruence. }
  match goal with X: list_norepet _ |- _ => apply (IHalloc_variables X) with (H := HB) end.
- intros i I. rewrite PTree.gso; auto. intro; subst; contradiction.
- constructor.
  + intros b' b P. apply PT in P. destruct (en_memory _ _ _ _ _ _ _ _ EN _ _ P) as (X & Y & Z).
    split; auto. split.
    * intros (d' & i & Q). rewrite HO in Q by auto. apply Y. exists d', i; auto.
    * intros T. destruct (Z T) as (d' & i & Q). exists d', i.
      rewrite HO; auto. eapply ptr_in_valid; eauto.
  + intros b T. destruct (en_tracked _ _ _ _ _ _ _ _ EN _ T). split; auto. rewrite HO; auto.
  + intros i b t X. rewrite PTree.gsspec in X. destruct (peq i id).
    * inv X. simpl. rewrite dec_eq_true. split; auto. split.
      { intros x P. eapply Mem.perm_alloc_3; eauto. }
      { intros b' P. apply PT in P. apply ptr_in_valid in P. contradiction. }
    * destruct (en_vars _ _ _ _ _ _ _ _ EN _ _ _ X) as (Y1 & Y2 & Y3).
      assert (V: Mem.valid_block m b) by (eapply en_homes; eauto; congruence).
      rewrite HO by auto. split; auto. split.
      { intros x P. apply Y2. eapply Mem.perm_alloc_4; eauto. intro; subst; contradiction. }
      { intros b' P. apply PT in P. eapply Y3; eauto. }
  + intros b X. simpl in X. destruct (eq_block b b1).
    * subst b. split. eapply Mem.valid_new_block; eauto. right. exists id, ty. apply PTree.gss.
    * destruct (en_homes _ _ _ _ _ _ _ _ EN _ X) as (V & Y). split; auto.
      destruct Y as [Y | (i & t & Y)]; auto. right. exists i, t. rewrite PTree.gso; auto.
      intro; subst. rewrite FR in Y by auto. discriminate.
  + destruct (en_old _ _ _ _ _ _ _ _ EN) as [U1 U2 U3]. constructor.
    * intros b V. destruct (U1 b V) as (X & Y & Z). split; auto. split; auto. rewrite HO; auto.
    * intros b x q V P. apply U2; auto. eapply Mem.perm_alloc_4; eauto.
      intro; subst. apply NV. apply U1; auto.
    * intros b x V. destruct (U1 b V) as (X & _). simpl. destruct (eq_block b b1); [congruence | ].
      apply U3; auto.
  + intros b' b P. apply PT in P. eapply en_contents; eauto.
  + intros b' b x N P. simpl in N. destruct (eq_block b' b1).
    * subst b'. exfalso. apply NV. eapply ptr_in_valid. apply PT, ptr_in_at. eauto.
    * eapply (en_numbers _ _ _ _ _ _ _ _ EN); eauto. eapply alloc_at; eauto.
  + intros b x N. simpl in N. destruct (eq_block b b1) as [-> | NE].
    * exists d, id. simpl. rewrite dec_eq_true. destruct N as [-> _]. auto.
    * destruct (en_private _ _ _ _ _ _ _ _ EN _ _ N) as (d' & i & X). exists d', i. simpl.
      rewrite dec_eq_false; auto.
  + intros i b t x X. rewrite PTree.gsspec in X. simpl. destruct (peq i id).
    * inv X. rewrite dec_eq_true. tauto.
    * assert (V: Mem.valid_block m b).
      { eapply en_homes; eauto. destruct (en_vars _ _ _ _ _ _ _ _ EN _ _ _ X) as (Y1 & _). congruence. }
      rewrite dec_eq_false by congruence. eapply en_places; eauto.
Qed.

Lemma undef_temps: forall l id v, (create_undef_temps l)!id = Some v -> v = Vundef.
Proof.
  induction l as [ | [i t] l]; simpl; intros id v X.
- rewrite PTree.gempty in X. discriminate.
- rewrite PTree.gsspec in X. destruct (peq id i); [congruence | eauto].
Qed.

Lemma params_ok: forall L B H m params vargs al,
  Forall2 (value_ok L B H m) vargs (firstn (length vargs) al) -> forall le0 le E,
  bind_parameter_temps params vargs le0 = Some le ->
  (forall id v, le0!id = Some v -> value_ok L B H m v (ptemps E)!id) ->
  forall id v, le!id = Some v -> value_ok L B H m v (ptemps (bind_params params al E))!id.
Proof.
  induction params as [ | [i t] params]; simpl; intros vargs al VA le0 le E BP OK.
- destruct vargs; inv BP. auto.
- destruct vargs; try discriminate. destruct al; inv VA. eapply IHparams; eauto.
  intros id w X. simpl. rewrite PTree.gsspec in X. destruct (peq id i).
  + inv X. destruct o; simpl; [rewrite PTree.gss | rewrite PTree.grs]; auto.
  + destruct o; simpl; [rewrite PTree.gso | rewrite PTree.gro]; auto.
Qed.

(** ** Leaving a function *)

Lemma free_list_effect: forall l m m', Mem.free_list m l = Some m' ->
  (forall b, Mem.valid_block m b -> Mem.valid_block m' b)
  /\ (forall b x k q, Mem.perm m' b x k q -> Mem.perm m b x k q)
  /\ (forall b' b, ptr_in m' b' b -> ptr_in m b' b)
  /\ (forall b lo hi x k q, In (b, lo, hi) l -> lo <= x < hi -> ~ Mem.perm m' b x k q).
Proof.
  induction l as [ | [[b0 lo0] hi0] l]; simpl; intros m m' FL.
- inv FL. repeat split; auto. 
- destruct (Mem.free m b0 lo0 hi0) as [m1 | ] eqn:FR; try discriminate.
  destruct (IHl _ _ FL) as (A & X & C & D). split; [ | split; [ | split]].
  + intros. apply A. eapply Mem.valid_block_free_1; eauto.
  + intros. eapply Mem.perm_free_3; eauto.
  + intros. eapply free_ptr; eauto.
  + intros b lo hi x k q [I | I] R P; [ | eapply D; eauto].
    inv I. apply X in P. eapply Mem.perm_free_2; eauto.
Qed.

Lemma free_list_keeps: forall l m m' b x k q, Mem.free_list m l = Some m' ->
  (forall lo hi, ~ In (b, lo, hi) l) -> Mem.perm m b x k q -> Mem.perm m' b x k q.
Proof.
  induction l as [ | [[b0 lo0] hi0] l]; simpl; intros m m' b x k q FL NI P; [congruence | ].
  destruct (Mem.free m b0 lo0 hi0) as [m1 | ] eqn:FR; try discriminate.
  eapply IHl; eauto. intros lo hi I. eapply NI; eauto.
  eapply Mem.perm_free_1; eauto. left. intros ->. eapply NI; eauto.
Qed.

Lemma leave_keeps: forall e m m' b x k q, Mem.free_list m (blocks_of_env ge e) = Some m' ->
  (forall id ty, e!id <> Some (b, ty)) -> Mem.perm m b x k q -> Mem.perm m' b x k q.
Proof.
  intros * FL NE P. eapply free_list_keeps; eauto. intros lo hi I.
  unfold blocks_of_env in I. apply in_map_iff in I. destruct I as ([id [b1 ty]] & X & I).
  simpl in X. inv X. apply PTree.elements_complete in I. eapply NE; eauto.
Qed.

Lemma alloc_keeps: forall e m vars e' m', alloc_variables ge e m vars e' m' ->
  forall b x k q, Mem.perm m b x k q -> Mem.perm m' b x k q.
Proof. induction 1; intros; eauto. apply IHalloc_variables. eapply Mem.perm_alloc_1; eauto. Qed.

Lemma leave_world: forall L B H m d f e le E optid k m',
  world B H m (Kcall optid f e le k) -> frame_ok L B H m d f e le E ->
  Mem.free_list m (blocks_of_env ge e) = Some m' ->
  world B H m' (call_cont k) /\ unchanged B H m B H m'
  /\ forall b' b, ptr_in m' b' b -> ptr_in m b' b.
Proof.
  intros * W F FL. destruct (free_list_effect _ _ _ FL) as (A & X & C & D).
  split; [ | split]; auto; [ | constructor; auto; tauto].
  constructor.
- intros b' b P. apply C in P. destruct (w_memory _ _ _ _ _ W _ _ P) as (Y1 & Y2 & Y3). auto.
- intros b T. destruct (w_tracked _ _ _ _ _ W _ T); auto.
- intros b T. destruct (w_homes _ _ _ _ _ W _ T) as (V & R). split; auto.
  destruct R as [R | R]; [ | right; intros x P; apply (R x); auto].
  inv R; auto. right. intros x P.
  match goal with Z: e!_ = Some _ |- _ => rename Z into EB end.
  destruct (f_vars _ _ _ _ _ _ _ _ _ _ _ F _ _ _ EB) as (_ & Y & _).
  eapply D; [ | | exact P].
  + unfold blocks_of_env. apply in_map_iff. exists (id, (b, ty)). split; [reflexivity | ].
    apply PTree.elements_correct; eauto.
  + apply Y. auto.
- intros id b Y. destruct (w_globals _ _ _ _ _ W _ _ Y) as (Y1 & Y2 & Y3). auto.
- intros b' b x N P. eapply (w_numbers _ _ _ _ _ W); eauto. eapply free_list_at; eauto.
- apply W.
Qed.

(** ** Primitives *)

(** When a primitive returns a pointer with a handle that acquired its resource, that is
  the pointer's block from then on. *)

Definition learned (L: ledger) (r: option handle) (v: val) (B: block -> option resource) :
    block -> option resource :=
  match v, r with
  | Vptr b _, Some h =>
      if acquired L h then fun b' => if eq_block b' b then Some h else B b' else B
  | _, _ => B
  end.

(** What is known, during a call to a primitive, about the result [res0] that its
  signature announces. The caller's variables will be [E1], and the returned value will
  have the handle [r]. *)

Record pending (L: ledger) (B: block -> option resource) (H: homes) (m: mem)
               (e: env) (E: penv) (sg: fsig) (vargs: list val)
               (res0 r: option handle) (E1: penv) : Prop := {
  p_source: forall b r0, in_source (private H) sg vargs m b -> B b = Some r0 ->
    exists h, res0 = Some h /\ has L h r0;
  p_new: forall h, res0 = Some h -> acquired L h = true -> sig_result sg = ROwned;
  p_out: (sig_out sg = None /\ E1 = E /\ r = res0)
    \/ (exists n id b ty o, sig_out sg = Some n /\ E1 = set_var id res0 E /\ r = None
          /\ e!id = Some (b, ty) /\ nth_error vargs n = Some (Vptr b o))
    \/ (E1 = E /\ r = None /\ sig_out sg <> None /\ forall b, ~ target sg vargs b)
}.

Lemma set_opt_temps: forall optid r E id,
  (ptemps (set_opt optid r E))!id =
  match optid with Some i => if peq id i then r else (ptemps E)!id | None => (ptemps E)!id end.
Proof.
  intros. destruct optid as [i | ]; auto. simpl. destruct (peq id i).
- subst. destruct r; simpl; [apply PTree.gss | apply PTree.grs].
- destruct r; simpl; [apply PTree.gso | apply PTree.gro]; auto.
Qed.

Lemma set_opt_vars: forall optid r E, pvars (set_opt optid r E) = pvars E.
Proof. destruct optid; auto. Qed.

Lemma set_opttemp_get: forall optid v le id,
  (set_opttemp optid v le)!id =
  match optid with Some i => if peq id i then Some v else le!id | None => le!id end.
Proof. intros. destruct optid as [i | ]; simpl; auto. apply PTree.gsspec. Qed.

Lemma primitive_returns:
  forall L B H m optid f e le k E fl fd sg vargs res0 r E1 v m',
  world B H m (Kcall optid f e le k) ->
  frame_ok L B H m (length fl) f e le E ->
  frames L B H m (call_cont k) fl ->
  pending L B H m e E sg vargs res0 r E1 ->
  well_called ge (tracked B) (private H) (places H) fd sg vargs m ->
  respects_pointers (tracked B) (private H) (places H) sg vargs m v m' ->
  (optid <> None -> forall b, echoed sg vargs b -> ~ private H b) ->
  let B' := learned L r v B in
  world B' H m' (Kcall None f e (set_opttemp optid v le) k)
  /\ frame_ok L B' H m' (length fl) f e (set_opttemp optid v le) (set_opt optid r E1)
  /\ frames L B' H m' (call_cont k) fl
  /\ (forall b, Mem.valid_block m b -> B' b = B b)
  /\ (forall b r0, B' b = Some r0 -> B b = Some r0 \/ res L r0 r0).
Proof.
  intros * W F FS PD WC RP EC B'.
  assert (BN: forall b r0, B' b = Some r0 -> B b = Some r0
              \/ (exists o, v = Vptr b o /\ r = Some r0 /\ res L r0 r0
                  /\ ~ Mem.valid_block m b /\ forall b', ~ ptr_in m' b' b)).
  { intros b r0 X. unfold B', learned in X. destruct v as [ | | | | | b0 o0]; auto.
    destruct r as [h | ]; auto. destruct (acquired L h) eqn:AC; auto.
    destruct (eq_block b b0); auto. inv X. right. exists o0.
    destruct (p_out _ _ _ _ _ _ _ _ _ _ _ PD) as [(SO & _ & RE) | [(n & id & b & ty & oo & _ & _ & RE & _) | (_ & RE & _)]];
      [ | discriminate | discriminate].
    destruct (rp_new _ _ _ _ _ _ _ _ RP _ _ eq_refl
               (p_new _ _ _ _ _ _ _ _ _ _ _ PD _ (eq_sym RE) AC) SO) as (N1 & N2).
    repeat split; auto. unfold acquired in AC. unfold res.
    destruct ((handles (own L))!r0) as [[] | ]; try discriminate.
    apply proj_sumbool_true in AC. eexists; split; [reflexivity | auto]. }
  assert (BM: forall b r0, B b = Some r0 -> B' b = Some r0 \/ ~ Mem.valid_block m b).
  { intros b r0 X. destruct (classic (Mem.valid_block m b)); auto. left.
    unfold B', learned. destruct v as [ | | | | | b0 o0]; auto.
    destruct r as [h | ] eqn:RR; auto. destruct (acquired L h) eqn:AC; auto.
    destruct (eq_block b b0); auto. subst b0. exfalso.
    destruct (p_out _ _ _ _ _ _ _ _ _ _ _ PD) as [(SO & _ & RE) | [(n & id & b1 & ty & oo & _ & _ & RE & _) | (_ & RE & _)]];
      [ | discriminate | discriminate].
    destruct (rp_new _ _ _ _ _ _ _ _ RP _ _ eq_refl
               (p_new _ _ _ _ _ _ _ _ _ _ _ PD _ (eq_sym RE) AC) SO) as (N1 & N2). auto. }
  assert (BV: forall b, Mem.valid_block m b -> B' b = B b).
  { intros b V. destruct (B b) as [r0 | ] eqn:X.
    - destruct (BM _ _ X); [auto | contradiction].
    - destruct (B' b) as [r0 | ] eqn:Y; auto.
      destruct (BN _ _ Y) as [Z | (o & _ & _ & _ & Z & _)]; [congruence | contradiction]. }
  assert (BI: forall b' b r0, ptr_in m' b' b -> B' b = Some r0 -> B b = Some r0).
  { intros b' b r0 P X. destruct (BN _ _ X) as [Z | (o & _ & _ & _ & _ & Z)]; auto.
    exfalso; eapply Z; eauto. }
  assert (TP: forall n b, sig_out sg = Some n -> target sg vargs b ->
              private H b \/ forall c, tracked B c -> ~ in_source (private H) sg vargs m c).
  { intros n b SO (n' & o & SO' & N). assert (n' = n) by congruence. subst n'.
    destruct (co_target _ _ _ _ _ _ _ _ WC _ SO) as [Q | (b1 & o1 & _ & _ & _ & _ & _ & N1 & P1 & _)];
      [exfalso; eapply Q; eauto | ].
    assert (b1 = b) by congruence. subst b1. tauto. }
  assert (U: unchanged B H m B' H m').
  { constructor; [intros b V; split; [eapply rp_valid; eauto | auto] | eapply rp_perm; eauto | tauto]. }
  (* a tracked pointer in memory is where it was, or in the variable for the result *)
  assert (PI: forall b' b r0, ptr_in m' b' b -> B' b = Some r0 ->
     ptr_in m b' b \/ (exists n, sig_out sg = Some n /\ target sg vargs b' /\ private H b'
                               /\ exists h, res0 = Some h /\ has L h r0)).
  { intros b' b r0 P X. pose proof (BI _ _ _ P X) as X0.
    destruct (rp_memory _ _ _ _ _ _ _ _ RP _ _ P) as (_ & _ & Y).
    destruct Y as [[_ Y] | [Y1 Y2]]; auto. unfold tracked; congruence.
    right. destruct Y1 as (n & o & SO & N). exists n; split; auto. split. exists n, o; auto.
    split. { destruct (TP _ _ SO (ex_intro _ n (ex_intro _ o (conj SO N)))) as [Q | Q]; auto.
             exfalso. eapply Q; eauto. unfold tracked; congruence. }
    eapply p_source; eauto. }
  split; [ | split; [ | split; [ | split; [exact BV | ]]]];
    [ | | | intros b r0 X; destruct (BN _ _ X) as [ | (o & _ & _ & Y & _)]; auto].
- constructor.
  + intros b' b P. destruct (rp_memory _ _ _ _ _ _ _ _ RP _ _ P) as (X & Y & Z).
    split; auto. split; auto. intros T. unfold tracked in T.
    destruct (B' b) as [r0 | ] eqn:BB; [ | congruence].
    destruct (PI _ _ _ P BB) as [O | (n & SO & TG & PB' & _)].
    * eapply w_memory; eauto. unfold tracked. rewrite (BI _ _ _ P BB). discriminate.
    * exact PB'.
  + intros b T. unfold tracked in T. destruct (B' b) as [r0 | ] eqn:BB; [ | congruence].
    destruct (BN _ _ BB) as [Z | (o & V & _ & _ & NV & _)].
    * destruct (w_tracked _ _ _ _ _ W b) as (V & Y). unfold tracked; congruence.
      split; auto. eapply rp_valid; eauto.
    * split. eapply rp_result; eauto.
      destruct (H b) eqn:HB; auto. exfalso. apply NV. eapply w_homes; eauto. congruence.
  + intros b T. destruct (w_homes _ _ _ _ _ W _ T) as (V & Y). split. eapply rp_valid; eauto.
    destruct Y as [Y | Y]; [left; eapply running_cont; eauto | right].
    intros x P. apply (Y x). eapply rp_perm; eauto.
  + intros id b X. destruct (w_globals _ _ _ _ _ W _ _ X) as (Y1 & Y2 & Y3).
    rewrite BV by auto. split; auto. split; auto. eapply rp_valid; eauto.
  + intros b' b x N P T. eapply (rp_numbers _ _ _ _ _ _ _ _ RP); eauto.
    unfold tracked in *. destruct (B' b) as [r0 | ] eqn:BB; [ | congruence].
    rewrite (BI b' b r0); [discriminate | apply ptr_in_at; eauto | auto].
  + apply W.
- constructor.
  + intros id w X. rewrite set_opt_temps. rewrite set_opttemp_get in X.
    assert (OLD: le!id = Some w -> value_ok L B' H m' w (ptemps E1)!id).
    { intros Y. assert (ptemps E1 = ptemps E) as ->.
      { destruct (p_out _ _ _ _ _ _ _ _ _ _ _ PD) as [(_ & -> & _) | [(n & i & b & ty & oo & _ & -> & _) | (-> & _)]]; auto. }
      eapply value_moves; eauto using moves_refl. eapply f_temps; eauto. }
    destruct optid as [i | ]; auto. destruct (peq id i); auto. inv X.
    intros b o ->. destruct (rp_result _ _ _ _ _ _ _ _ RP _ _ eq_refl) as (Y1 & Y2 & Y3).
    split; auto. split. { intros PB. eapply EC; eauto. discriminate. } intros r0 BB.
    destruct (BN _ _ BB) as [Z | (o' & _ & RE & RR & _)]; [ | exists r0; split; [auto | left; auto]].
    destruct Y3 as (SO & IS). unfold tracked; congruence.
    destruct (p_out _ _ _ _ _ _ _ _ _ _ _ PD) as [(_ & _ & ->) | [(n & i' & b' & ty & oo & SO' & _) | (_ & _ & SO' & _)]];
      [ | congruence | congruence].
    eapply p_source; eauto.
  + intros id b ty X. rewrite set_opt_vars.
    destruct (f_vars _ _ _ _ _ _ _ _ _ _ _ F _ _ _ X) as (F1 & F2 & F3). split; auto. split.
    { intros x P. apply F2. eapply rp_perm; eauto. eapply w_homes; eauto. congruence. }
    intros b' r0 P BB.
    destruct (p_out _ _ _ _ _ _ _ _ _ _ _ PD)
      as [(SO & -> & _) | [(n & i & bt & t & oo & SO & -> & _ & EB & N) | (-> & _ & _ & NT)]].
    * destruct (PI _ _ _ P BB) as [O | (n & SO' & _)]; [ | congruence]. eapply F3; eauto.
    * destruct (f_vars _ _ _ _ _ _ _ _ _ _ _ F _ _ _ EB) as (G1 & _).
      destruct (rp_memory _ _ _ _ _ _ _ _ RP _ _ P) as (_ & _ & Z).
      pose proof (BI _ _ _ P BB) as BB0.
      destruct Z as [[NT O] | [TG IS]]. unfold tracked; congruence.
      { assert (id <> i).
        { intro; subst i. apply NT. exists n, oo. split; auto. congruence. }
        destruct (F3 _ _ O BB0) as (h & Y & Z). exists h; split; auto.
        simpl. destruct res0; simpl; [rewrite PTree.gso | rewrite PTree.gro]; auto. }
      { assert (bt = b) by (destruct TG as (n1 & o1 & SO1 & N1); congruence). subst bt.
        assert (i = id) by congruence. subst i.
        destruct (p_source _ _ _ _ _ _ _ _ _ _ _ PD _ _ IS BB0) as (h & -> & Z).
        exists h; split; auto. simpl. apply PTree.gss. }
    * destruct (PI _ _ _ P BB) as [O | (n & _ & TG & _)]; [ | exfalso; eapply NT; eauto].
      eapply F3; eauto.
  + intros. eapply f_places; eauto.
- eapply frames_move; eauto using moves_refl.
  intros b d id h b' r0 X LT P BB.
  destruct (PI _ _ _ P BB) as [O | (n & SO & TG & _)]; auto.
  destruct TG as (n1 & o1 & SO1 & N). assert (n1 = n) by congruence. subst n1. exfalso.
  destruct (p_out _ _ _ _ _ _ _ _ _ _ _ PD)
    as [(SO' & _) | [(n' & i & bt & t & oo & SO' & _ & _ & EB & N') | (_ & _ & _ & NT)]];
    [congruence | | eapply NT; exists n, o1; eauto].
  destruct (f_vars _ _ _ _ _ _ _ _ _ _ _ F _ _ _ EB) as (G1 & _).
  assert (n' = n) by congruence. subst n'. assert (bt = b) by congruence. subst bt.
  assert (d = length fl) by congruence. lia.
Qed.

Lemma filled_source: forall P sg vargs m b, sig_result sg = ROwned -> fits_result sg = true ->
  in_source P sg vargs m b -> droppable P sg vargs m b.
Proof.
  intros * RO FR IS. pose proof IS as (j & b1 & o & CF & _).
  destruct (comes_from_cases _ _ CF) as [SR | (_ & md & MJ & RN)].
- rewrite RO in SR. discriminate.
- destruct md; try discriminate RN; simpl in RN.
  + exfalso. unfold fits_result, moving in FR, RN. rewrite RO in *. destruct (sig_out sg); try discriminate.
    destruct (nth_error (sig_params sg) n) as [[] | ]; discriminate.
  + apply renewed in IS; auto.
Qed.

(** *** What a primitive leaves in a variable

  The variable [b] holds a new resource [h] when the primitive returns. From then on this is the resource of the
  blocks that it points to, if they are new, or belonged to a resource that the call has
  released: a function that updates a variable may leave the same memory there. Blocks from [nb] on are new. *)

Definition relabel (m: mem) (b nb: block) (h: resource) (B: block -> option resource) :
    block -> option resource :=
  fun c => if ptr_in_dec m b c
           then (if plt c nb then match B c with Some _ => Some h | None => None end else Some h)
           else B c.

Lemma frame_change: forall L B H m B' m' d f e le E,
  frame_ok L B H m d f e le E ->
  (forall id b ty, e!id = Some (b, ty) -> Mem.valid_block m b) ->
  (forall w oh, value_ok L B H m w oh -> value_ok L B' H m' w oh) ->
  (forall b x q, Mem.valid_block m b -> Mem.perm m' b x Max q -> Mem.perm m b x Max q) ->
  (forall id b ty c r, e!id = Some (b, ty) -> ptr_in m' b c -> B' c = Some r ->
     ptr_in m b c /\ exists r0, B c = Some r0 /\ forall h0, has L h0 r0 -> has L h0 r) ->
  frame_ok L B' H m' d f e le E.
Proof.
  intros * F VA VO PE PT. constructor.
- intros id w X. apply VO. eapply f_temps; eauto.
- intros id b ty X. destruct (f_vars _ _ _ _ _ _ _ _ _ _ _ F _ _ _ X) as (F1 & F2 & F3).
  split; auto. split; eauto. intros c r I BC. destruct (PT _ _ _ _ _ X I BC) as (I0 & r0 & B0 & C).
  destruct (F3 _ _ I0 B0) as (h & Y & Z). eauto.
- intros. eapply f_places; eauto.
Qed.

Lemma frames_change: forall L B H m B' m' k fl,
  frames L B H m k fl ->
  (forall b, H b <> None -> Mem.valid_block m b) ->
  (forall w oh, value_ok L B H m w oh -> value_ok L B' H m' w oh) ->
  (forall b x q, Mem.valid_block m b -> Mem.perm m' b x Max q -> Mem.perm m b x Max q) ->
  (forall b d id h c r, H b = Some (d, id, h) -> (d < length fl)%nat -> ptr_in m' b c -> B' c = Some r ->
     ptr_in m b c /\ exists r0, B c = Some r0 /\ forall h0, has L h0 r0 -> has L h0 r) ->
  frames L B' H m' k fl.
Proof.
  intros * F VA VO PE. induction F; intros PT; constructor.
- eapply frame_change; eauto.
  + intros id b ty X. apply VA. apply (f_vars _ _ _ _ _ _ _ _ _ _ _ H0) in X. destruct X; congruence.
  + intros id b ty c r X. eapply PT. eapply f_vars; eauto. simpl; lia.
- apply IHF. intros. eapply PT; eauto. simpl; lia.
Qed.

Lemma packing_returns:
  forall L B H m optid f e le k E fl fd sg vargs id h b ty n v m',
  world B H m (Kcall optid f e le k) ->
  frame_ok L B H m (length fl) f e le E ->
  frames L B H m (call_cont k) fl ->
  (forall c r, B c = Some r -> (live (own L))!r <> None) ->
  well_called ge (tracked B) (private H) (places H) fd sg vargs m ->
  respects_pointers (tracked B) (private H) (places H) sg vargs m v m' ->
  (forall b' c, ptr_in m' b' c -> Mem.valid_block m c \/ target sg vargs b') ->
  (forall c o, v = Vptr c o -> Mem.valid_block m c) ->
  (forall b' c x, places H b' x -> ptr_at m' b' c x -> Mem.valid_block m c) ->
  sig_out sg = Some n -> e!id = Some (b, ty) -> (exists oo, nth_error vargs n = Some (Vptr b oo)) ->
  res L h h ->
  (forall c r, B c = Some r -> is_live (own L) r = true -> ~ in_source (private H) sg vargs m c) ->
  private H b ->
  let B' := relabel m' b (Mem.nextblock m) h B in
  world B' H m' (Kcall None f e (set_opttemp optid v le) k)
  /\ frame_ok L B' H m' (length fl) f e (set_opttemp optid v le) (set_opt optid None (set_var id (Some h) E))
  /\ frames L B' H m' (call_cont k) fl
  /\ (forall c r, B' c = Some r -> B c = Some r \/ r = h)
  /\ (forall c r, B c = Some r -> is_live (own L) r = true -> B' c = Some r).
Proof.
  intros * W F FS KN WC RP FM FV FN SO EB (oo & NA) RH DEAD PB B'.
  assert (TG: forall b', target sg vargs b' <-> b' = b).
  { intros b'. split; [intros (n' & o & SO' & N); congruence | intros ->; exists n, oo; auto]. }
  destruct (f_vars _ _ _ _ _ _ _ _ _ _ _ F _ _ _ EB) as (HB & _).
  assert (KEY: forall c r, B' c = Some r -> (B c = Some r /\ ~ ptr_in m' b c)
     \/ (r = h /\ ptr_in m' b c /\ ((exists r0, B c = Some r0 /\ is_live (own L) r0 = false) \/ ~ Mem.valid_block m c))).
  { intros c r X. unfold B', relabel in X. destruct (ptr_in_dec m' b c) as [I | NI]; auto. right.
    destruct (plt c (Mem.nextblock m)) as [LT | GE]; [ | inv X; auto].
    destruct (B c) as [r0 | ] eqn:BC; inv X. split; auto. split; auto. left. exists r0. split; auto.
    destruct (is_live (own L) r0) eqn:LV; auto. exfalso. eapply DEAD; eauto.
    destruct (rp_memory _ _ _ _ _ _ _ _ RP _ _ I) as (_ & _ & Y).
    destruct Y as [[Y _] | [_ Y]]; auto. unfold tracked; congruence. exfalso. apply Y, TG; auto. }
  assert (CV: forall c r r0 h0, B' c = Some r -> B c = Some r0 -> has L h0 r0 -> has L h0 r).
  { intros c r r0 h0 X X0 HS. destruct (KEY _ _ X) as [[Y _] | (-> & _ & [(r1 & Y & D) | NV])].
    - congruence.
    - assert (r1 = r0) by congruence. subst r1. right. destruct HS as [R | R]; auto. exists r0; eauto.
    - exfalso. apply NV. eapply w_tracked; eauto. unfold tracked; congruence. }
  assert (OLD: forall c r, B' c = Some r -> Mem.valid_block m c -> exists r0, B c = Some r0).
  { intros c r X V. destruct (KEY _ _ X) as [[Y _] | (_ & _ & [(r1 & Y & _) | NV])]; eauto. contradiction. }
  assert (VO: forall w oh, value_ok L B H m w oh -> value_ok L B' H m' w oh).
  { intros w oh V c o E0. destruct (V c o E0) as (V1 & V2 & V3).
    split; [eapply rp_valid; eauto | split; [auto | ]]. intros r X.
    destruct (OLD _ _ X V1) as (r0 & X0). destruct (V3 _ X0) as (h0 & Y & Z). exists h0; split; auto. eapply CV; eauto. }
  (* a tracked pointer that is not in the variable is where it was *)
  assert (PI: forall b' c r, ptr_in m' b' c -> B' c = Some r -> b' <> b ->
     ptr_in m b' c /\ exists r0, B c = Some r0 /\ forall h0, has L h0 r0 -> has L h0 r).
  { intros b' c r I X NE.
    destruct (FM _ _ I) as [V | Y]; [ | apply TG in Y; contradiction].
    destruct (OLD _ _ X V) as (r0 & X0). split; [ | exists r0; split; auto; intros; eapply CV; eauto].
    destruct (rp_memory _ _ _ _ _ _ _ _ RP _ _ I) as (_ & _ & Y).
    destruct Y as [[_ Y] | [Y _]]; auto. unfold tracked; congruence. apply TG in Y; contradiction. }
  assert (IN: forall c r, ptr_in m' b c -> B' c = Some r -> r = h).
  { intros c r I X. destruct (KEY _ _ X) as [[_ Y] | (Y & _)]; auto. contradiction. }
  assert (HN: forall c, ~ Mem.valid_block m c -> H c = None).
  { intros c NV. destruct (H c) eqn:HC; auto. exfalso. apply NV. eapply w_homes; eauto. congruence. }
  split; [ | split; [ | split; [ | split]]].
- constructor.
  + intros b' c I. destruct (rp_memory _ _ _ _ _ _ _ _ RP _ _ I) as (X & Y & _).
    split; auto. split; auto. intros T. unfold tracked in T.
    destruct (B' c) as [r | ] eqn:BC; [ | congruence]. destruct (eq_block b' b) as [-> | NE]; auto.
    destruct (PI _ _ _ I BC NE) as (O & r0 & X0 & _). eapply w_memory; eauto. unfold tracked; congruence.
  + intros c T. unfold tracked in T. destruct (B' c) as [r | ] eqn:BC; [ | congruence].
    destruct (classic (Mem.valid_block m c)) as [V | NV].
    * split; [eapply rp_valid; eauto | ]. destruct (OLD _ _ BC V) as (r0 & X0).
      eapply w_tracked; eauto. unfold tracked; congruence.
    * split; auto. destruct (KEY _ _ BC) as [[Y _] | (_ & I & _)].
      { exfalso. apply NV. eapply w_tracked; eauto. unfold tracked; congruence. }
      eapply rp_memory; eauto.
  + intros c T. destruct (w_homes _ _ _ _ _ W _ T) as (V & Y). split. eapply rp_valid; eauto.
    destruct Y as [Y | Y]; [left; eapply running_cont; eauto | right].
    intros x P. apply (Y x). eapply rp_perm; eauto.
  + intros i c X. destruct (w_globals _ _ _ _ _ W _ _ X) as (Y1 & Y2 & Y3).
    split; [ | split; auto; eapply rp_valid; eauto].
    destruct (B' c) as [r | ] eqn:BC; auto. destruct (OLD _ _ BC Y3) as (r0 & X0). congruence.
  + intros b' c x N P T. unfold tracked in T. destruct (B' c) as [r | ] eqn:BC; [ | congruence].
    destruct (OLD _ _ BC (FN _ _ _ N P)) as (r0 & X0).
    eapply (rp_numbers _ _ _ _ _ _ _ _ RP); eauto. unfold tracked; congruence.
  + apply W.
- constructor.
  + intros i w X. rewrite set_opt_temps. rewrite set_opttemp_get in X.
    assert (OL: le!i = Some w -> value_ok L B' H m' w (ptemps (set_var id (Some h) E))!i).
    { intros Y. apply VO. simpl. eapply f_temps; eauto. }
    destruct optid as [j | ]; auto. destruct (peq i j); auto. inv X.
    intros c o ->. destruct (rp_result _ _ _ _ _ _ _ _ RP _ _ eq_refl) as (Y1 & Y2 & Y3).
    split; auto. split. { intros X. destruct (Y2 X) as (Z & _). congruence. } intros r BC. exfalso.
    destruct (OLD _ _ BC (FV _ _ eq_refl)) as (r0 & X0). destruct Y3 as (Z & _). unfold tracked; congruence. congruence.
  + intros i b' t X. rewrite set_opt_vars.
    destruct (f_vars _ _ _ _ _ _ _ _ _ _ _ F _ _ _ X) as (F1 & F2 & F3). split; auto. split.
    { intros x P. apply F2. eapply rp_perm; eauto. eapply w_homes; eauto. congruence. }
    intros c r I BC. simpl. destruct (peq i id) as [-> | NE].
    * rewrite PTree.gss. exists h; split; auto. assert (b' = b) by congruence. subst b'.
      rewrite (IN _ _ I BC). left; auto.
    * rewrite PTree.gso by auto. destruct (PI _ _ _ I BC) as (O & r0 & X0 & C).
      { intros ->. congruence. }
      destruct (F3 _ _ O X0) as (h0 & Y & Z). eauto.
  + intros. eapply f_places; eauto.
- eapply frames_change; eauto.
  + intros c X. eapply w_homes; eauto.
  + eapply rp_perm; eauto.
  + intros b' d i hh c r X LT I BC. apply PI; auto. intros ->. assert (d = length fl) by congruence. lia.
- intros c r X. destruct (KEY _ _ X) as [[Y _] | (Y & _)]; auto.
- intros c r X LV. unfold B', relabel. destruct (ptr_in_dec m' b c) as [I | ]; auto. exfalso.
  apply (DEAD _ _ X LV). destruct (rp_memory _ _ _ _ _ _ _ _ RP _ _ I) as (_ & _ & Y).
  destruct Y as [[Y _] | [_ Y]]; auto. unfold tracked; congruence. exfalso. apply Y, TG; auto.
Qed.

(** ** The arguments of a call *)

Lemma res_known: forall L h r, inv L -> res L h r -> (live (own L))!r <> None.
Proof.
  intros L h r (R & _) (s & X & <-). apply run_wf in R.
  - eapply R; eauto.
  - split; simpl; intros; rewrite PTree.gempty in *; discriminate.
Qed.

(** A handle that is passed to be used is one of a live resource. *)

Lemma used_was_live: forall m0 oh L oh' L' h r,
  match m0 with
  | PIgnore | POverlap => ret None | PBorrow | PPrune => bind (use oh) (fun _ => ret oh) | PMove => move oh
  | PDrop => bind (drop oh) (fun _ => ret None) end L = Ok (oh', L') ->
  m0 <> PIgnore -> m0 <> POverlap -> oh = Some h -> res L h r -> is_live (own L) r = true.
Proof.
  intros * U NI NO -> (s & A & B).
  destruct m0; try congruence; unfold bind, move, derive in U; simpl in U; rewrite A in U;
  unfold emit in U; destruct (ostep _ _) eqn:S; simpl in U; try discriminate;
  step_inv S; simpl in *;
  repeat match goal with
  | X: negb _ = false |- _ => apply negb_false_iff in X
  | X: _ && _ = true |- _ => apply andb_true_iff in X; destruct X
  | X: proj_sumbool _ = true |- _ => apply proj_sumbool_true in X
  end; subst; simpl in *; congruence.
Qed.

Lemma pass_was_live_each: forall ml hl L hl' L' j md h r, inv L ->
  pass_each ml hl L = Ok (hl', L') -> nth_error ml j = Some md -> md <> PIgnore -> md <> POverlap ->
  nth_error hl j = Some (Some h) -> res L h r -> is_live (own L) r = true.
Proof.
  induction ml as [ | m ml]; intros * I PS MD NI NO N R; [destruct j; discriminate | ].
  destruct hl as [ | oh hl]; [destruct j; discriminate | ].
  simpl in PS. unfold bind at 1 in PS.
  match type of PS with match ?x with _ => _ end = _ =>
    destruct x as [[oh' L1] | ] eqn:X; try discriminate end.
  unfold bind at 1 in PS. destruct (pass_each ml hl L1) as [[rest L2] | ] eqn:Y; try discriminate.
  destruct j; simpl in MD, N.
- inv MD. inv N. eapply used_was_live; eauto.
- assert (KN: (live (own L))!r <> None) by (eapply res_known; eauto).
  destruct (fading_mode _ _ _ _ _ X _ KN) as (_ & Z). apply Z.
  eapply IHml; [ | exact Y | exact MD | exact NI | exact NO | exact N | ].
  + assert (Q: ClightMonitor.safe (match m with
      | PIgnore | POverlap => ret None | PBorrow | PPrune => bind (use oh) (fun _ => ret oh) | PMove => move oh
      | PDrop => bind (drop oh) (fun _ => ret None) end)).
    { destruct m; auto using safe_ret, safe_bind, safe_use, safe_drop, safe_move. }
    specialize (Q L I). rewrite X in Q. exact Q.
  + assert (Q: steady (match m with
      | PIgnore | POverlap => ret None | PBorrow | PPrune => bind (use oh) (fun _ => ret oh) | PMove => move oh
      | PDrop => bind (drop oh) (fun _ => ret None) end)).
    { destruct m; try apply steady_ret; try apply steady_derive;
      apply steady_bind; auto using steady_use, steady_drop, steady_ret. }
    eapply Q; eauto.
Qed.

Lemma overlapping_in: forall ml hl j h, nth_error ml j = Some POverlap -> nth_error hl j = Some h ->
  In h (overlapping ml hl).
Proof.
  induction ml as [ | m ml]; intros [ | oh hl] [ | j] h M N; try discriminate; simpl in M, N.
- inv M. inv N. simpl. auto.
- apply (IHml _ _ _ M) in N. destruct m; simpl; auto.
Qed.

Lemma pass_was_live: forall ml hl L hl' L' j md h r, inv L ->
  pass ml hl L = Ok (hl', L') -> nth_error ml j = Some md -> md <> PIgnore ->
  nth_error hl j = Some (Some h) -> res L h r -> is_live (own L) r = true.
Proof.
  intros * I PS MD NI N R. destruct (pass_split _ _ _ _ _ PS) as (L0 & L1' & U & P0 & O & PR).
  assert (I0: inv L0) by (pose proof (safe_use_all (overlapping ml hl) L I) as X; rewrite U in X; exact X).
  assert (Q: md = POverlap \/ md <> POverlap) by (destruct md; auto; right; discriminate).
  destruct Q as [-> | NO].
- eapply use_all_live; [exact U | eapply overlapping_in; eauto | exact R].
- rewrite <- O. eapply pass_was_live_each; eauto. unfold res in *. rewrite O; auto.
Qed.

Lemma pass_has: forall ml hl L hl' L' j md h r, inv L ->
  pass ml hl L = Ok (hl', L') -> nth_error ml j = Some md -> md <> PIgnore ->
  nth_error hl j = Some (Some h) -> has L h r -> res L h r.
Proof.
  intros * I PS MD NI N [R | (r' & R & _ & D)]; auto.
  rewrite (pass_was_live _ _ _ _ _ _ _ _ _ I PS MD NI N R) in D. discriminate.
Qed.

Lemma eval_arg: forall e le m al tys vargs, eval_exprlist ge e le m al tys vargs ->
  forall i v, nth_error vargs i = Some v -> exists a ty v1,
  nth_error al i = Some a /\ nth_error tys i = Some ty
  /\ eval_expr ge e le m a v1 /\ sem_cast v1 (typeof a) ty m = Some v.
Proof.
  induction 1; intros i v N. destruct i; discriminate.
  destruct i; simpl in N |- *; [inv N; eauto 8 | eauto].
Qed.

Lemma eval_arg': forall e le m al tys vargs, eval_exprlist ge e le m al tys vargs ->
  forall i a ty, nth_error al i = Some a -> nth_error tys i = Some ty -> exists v v1,
  nth_error vargs i = Some v
  /\ eval_expr ge e le m a v1 /\ sem_cast v1 (typeof a) ty m = Some v.
Proof.
  induction 1; intros i x t N T. destruct i; discriminate.
  destruct i; simpl in N, T |- *; [inv N; inv T; eauto 8 | eauto].
Qed.

Lemma open_flat_map: forall hid (g: expr -> list ident) l, open hid (flat_map g l) ->
  forall a, In a l -> open hid (g a).
Proof.
  intros hid g l O a I id J. apply O. apply in_flat_map. eauto.
Qed.

Lemma base_addrs: forall a q id, var_base a = Some q -> In id (addrs true a) -> q = PVar id.
Proof.
  induction a; simpl; intros q id V I; try discriminate; eauto.
  inv V. destruct I as [-> | []]; auto.
Qed.

Lemma addrs_roots: forall a lv id, In id (addrs lv a) -> In (PVar id) (roots lv a).
Proof.
  induction a; simpl; intros lv id I; try contradiction; auto.
- destruct (_ || _); [destruct I as [-> | []]; auto | contradiction].
- destruct (_ || _); [auto | contradiction].
- by_sources b; intuition auto.
- destruct (_ || _) eqn:O; [ | contradiction]. destruct (var_base a) as [q | ] eqn:V; auto.
  destruct (negb lv && counts a t) eqn:N.
  + apply andb_true_iff in N. destruct N as [N1 N2]. apply counts_loads in N2. rewrite N2 in O. destruct lv; discriminate.
  + left. eapply base_addrs; eauto.
Qed.

Lemma cast_value: forall L B H m v oh t1 t2 v',
  value_ok L B H m v oh -> sem_cast v t1 t2 m = Some v' -> value_ok L B H m v' oh.
Proof. intros * V C b o ->. apply cast_ptr in C. eauto. Qed.

Lemma cast_pointer: forall b o t ty a m v,
  sem_cast (Vptr b o) t (Tpointer ty a) m = Some v -> v = Vptr b o.
Proof.
  unfold sem_cast; intros * C.
  destruct t; simpl in C; try destruct i; try destruct f; try destruct Archi.ptr64;
  try discriminate; inv C; auto.
Qed.

Section CALL.

Variables (L: ledger) (B: block -> option resource) (H: homes) (m: mem) (K: cont).
Variables (d: nat) (f: function) (e: env) (le: temp_env) (E: penv).
Hypothesis W: world B H m K.
Hypothesis F: frame_ok L B H m d f e le E.

Variables (al: list expr) (tl: list type) (vargs: list val).
Hypothesis EV: eval_exprlist ge e le m al tl vargs.
Hypothesis OD: open (hidden_of sp f) (flat_map (derefs (number_place ge)) al).
Hypothesis UN: Forall (unique E) al.

(** To a function that is followed. *)

Lemma followed_args: open (hidden_of sp f) (flat_map (addrs false) al) ->
  Forall2 (value_ok L B H m) vargs (firstn (length vargs) (map (handle_of E) al)).
Proof.
  revert OD UN. induction EV; simpl; intros O U OA; constructor;
  apply open_app in O; destruct O; apply open_app in OA; destruct OA; inv U; auto.
  eapply cast_value; eauto. eapply eval_value; eauto.
Qed.

(** To a primitive. *)

Variables (a: expr) (sg: fsig) (tys: list type) (tres: type) (cc: calling_convention).
Variable fd: fundef.
Hypothesis FT: classify_fun (typeof a) = fun_case_f tys tres cc.
Hypothesis TF: type_of_fundef fd = Tfunction tys tres cc.
Hypothesis TL: extends tys tl.

Lemma arg_handle: forall j b1 o b r, nth_error vargs j = Some (Vptr b1 o) ->
  b1 = b \/ (private H b1 /\ ptr_in m b1 b) -> B b = Some r ->
  exists h, nth_error (map (handle_of E) al) j = Some (Some h) /\ has L h r.
Proof.
  intros j b1 o b r N C X.
  destruct (eval_arg _ _ _ _ _ _ EV _ _ N) as (aj & ty & v1 & N1 & _ & EX & CV).
  apply cast_ptr in CV. subst v1.
  pose proof (nth_error_In _ _ N1) as I.
  assert (U: unique E aj) by (rewrite Forall_forall in UN; auto).
  pose proof (open_flat_map _ _ _ OD _ I) as O.
  destruct (proj1 (origin sp ge L B H m K d f e le E W F) _ _ EX O _ _ eq_refl) as (R & A & _).
  assert (Q: exists h, handle_of E aj = Some h /\ has L h r).
  { destruct C as [-> | [P1 P2]].
    - eapply roots_handle; eauto.
    - destruct (A P1) as (id & t & Y1 & Y2).
      destruct (f_vars _ _ _ _ _ _ _ _ _ _ _ F _ _ _ Y2) as (_ & _ & Y3).
      destruct (Y3 _ _ P2 X) as (h & Z1 & Z2). exists h; split; auto.
      apply (U (PVar id)); [ | exact Z1]. apply addrs_roots; auto. }
  destruct Q as (h & HO & RS). exists h. split; auto.
  rewrite nth_error_map, N1. simpl. congruence.
Qed.

Lemma source_handle: forall b r, in_source (private H) sg vargs m b -> B b = Some r ->
  exists j h, comes_from sg j = true
    /\ nth_error (map (handle_of E) al) j = Some (Some h) /\ has L h r.
Proof.
  intros b r (j & b1 & o & SR & N & C) X.
  destruct (arg_handle _ _ _ _ _ N C X) as (h & Y & Z). eauto.
Qed.

Lemma dropped_handle: forall b r, droppable (private H) sg vargs m b -> B b = Some r ->
  exists j h, nth_error (sig_params sg) j = Some PDrop
    /\ nth_error (map (handle_of E) al) j = Some (Some h) /\ has L h r.
Proof.
  intros b r (j & b1 & o & MD & N & C) X.
  destruct (arg_handle _ _ _ _ _ N C X) as (h & Y & Z). eauto.
Qed.

Hypothesis OS: forall n j aj, sig_out sg = Some n -> source (sig_result sg) = Some j ->
  nth_error al j = Some aj -> open (hidden_of sp f) (addrs false aj).
Hypothesis OUT: forall n, sig_out sg = Some n -> no_variable al n = true \/
  exists id, out_var e al n = Some id /\ (hidden_of sp f id = true \/ sources_unfollowed (hidden_of sp f) E sg al = true)
             /\ out_fits ge a al n = true.

Lemma constant_value: forall x v, constant x = true -> eval_expr ge e le m x v ->
  forall b o, v <> Vptr b o.
Proof.
  induction x; simpl; intros v C X b0 o0 ->; try discriminate;
  inv X; try match goal with Y: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Y end.
  match goal with Y: sem_cast _ _ _ _ = _ |- _ => apply cast_ptr in Y; subst end.
  eapply IHx; eauto.
Qed.

Lemma out_target: forall n, sig_out sg = Some n ->
  (no_variable al n = true /\ out_var e al n = None /\ forall b o, nth_error vargs n <> Some (Vptr b o)) \/
  exists id b ty1 o ty att,
  out_var e al n = Some id /\ e!id = Some (b, ty1)
  /\ (hidden_of sp f id = true \/ sources_unfollowed (hidden_of sp f) E sg al = true)
  /\ nth_error vargs n = Some (Vptr b o) /\ nth_error tys n = Some (Tpointer ty att)
  /\ ((o = Ptrofs.zero /\ ty = ty1)
      \/ (is_struct ty || Numbers.is_pointer ty = true /\ Ptrofs.unsigned o + sizeof ge ty <= Ptrofs.max_unsigned
          /\ (forall x, 0 <= x < sizeof ge ty -> number ge ty1 (Ptrofs.unsigned o + x) -> number ge ty x)
          /\ (forall x, 0 <= x < sizeof ge ty1 -> number ge ty1 x \/ 0 <= x - Ptrofs.unsigned o < sizeof ge ty)
          /\ is_struct ty1 = true)).
Proof.
  intros n SO. destruct (OUT _ SO) as [NV | (id & OV & HI & OF)].
  { left. split; auto. unfold no_variable, out_var in *.
    destruct (nth_error al n) as [an | ] eqn:N; [ | discriminate]. split.
    - destruct an; auto; discriminate.
    - intros b o Q. destruct (eval_arg _ _ _ _ _ _ EV _ _ Q) as (aj & ty & v1 & N1 & _ & EX & CV).
      assert (aj = an) by congruence. subst aj. apply cast_ptr in CV. subst v1.
      eapply constant_value; eauto. }
  right.
  unfold out_fits in OF. destruct (typeof a) eqn:TA; try discriminate.
  simpl in FT. inv FT.
  destruct (nth_error al n) as [an | ] eqn:N; [ | discriminate].
  assert (Q: exists q tp, an = Eaddrof q tp) by (destruct an; try discriminate; eauto).
  destruct Q as (q & tp & ->).
  assert (NT: exists att, nth_error tys n = Some (Tpointer (typeof q) att) /\ fills_all ge q = true).
  { destruct (nth_error tys n) as [ty' | ]; [ | discriminate].
    destruct ty'; try discriminate. apply andb_true_iff in OF. destruct OF as [OF FA]. apply proj_sumbool_true in OF. subst. eauto. }
  destruct NT as (att & NT & FA).
  unfold out_var in OV |- *. rewrite N in OV |- *.
  destruct (eval_arg' _ _ _ _ _ _ EV _ _ _ N (TL _ _ NT)) as (v & v1 & N1 & EX & CV).
  inv EX; [ | match goal with X: eval_lvalue _ _ _ _ (Eaddrof _ _) _ _ _ |- _ => inv X end].
  unfold typeof at 1 in CV. apply cast_pointer in CV. subst v.
  match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => rename X into LV end.
  destruct q as [ | | | | iv ty | | | | | | | q0 i0 t0 | | ]; try discriminate OV.
- cbn [var_base] in *. destruct (e!iv) as [[b0 tb] | ] eqn:EI; [ | discriminate]. inv OV.
  inv LV; [ | congruence].
  match goal with X: e!id = Some (_, _), Y: e!id = Some (_, _) |- _ => rewrite X in Y; inv Y end.
  do 6 eexists. split; [reflexivity | ]. split; [eauto | ]. split; [exact HI | ]. split; [exact N1 | ]. split; [exact NT | left; auto].
- destruct (var_base (Efield q0 i0 t0)) as [[iv | iv] | ] eqn:VB; try discriminate OV.
  destruct (e!iv) as [[b0 tb] | ] eqn:EI; [ | discriminate]. inv OV.
  unfold fills_all in FA. destruct (path ge (Efield q0 i0 t0)) as [[[r0 d0] ex0] | ] eqn:PA; [ | discriminate].
  destruct r0 as [ | | | | iv ty | | | | | | | | | ]; try discriminate. rewrite !andb_true_iff in FA. destruct FA as [[S1 S2] ON].
  destruct (path_var _ _ _ _ _ VB PA) as (ty9 & PB). inv PB.
  destruct (path_eval ge e le m _ _ _ _ LV _ _ _ PA) as (_ & o0 & LR & OE).
  inv LR; [ | congruence].
  destruct (path_range ge _ _ _ _ PA) as [R1 R2]. cbn [typeof] in R2.
  assert (RO: sizeof ge ty9 <= Ptrofs.max_unsigned).
  { destruct (path_root ge _ _ _ _ PA) as [[X _] | [X _]]; unfold root_ok in X; apply Z.leb_le in X; exact X. }
  rewrite Ptrofs.unsigned_zero in OE. cbn [typeof] in OE. specialize (OE ltac:(lia)). rewrite Z.add_0_l in OE.
  do 6 eexists. split; [reflexivity | ]. split; [eauto | ]. split; [exact HI | ]. split; [exact N1 | ]. split; [exact NT | right].
  cbn [typeof] in *. rewrite OE. split; [exact S2 | ]. split; [lia | ]. split; [ | split; [ | exact S1]].
  + intros x RX NX. eapply (number_path ge _ _ _ _ _ PA); eauto.
  + intros x RX. destruct (only_in_ok _ _ _ _ _ ON RX); [auto | right; lia].
Qed.

Hypothesis NF: names_function a = true.
Hypothesis NA: number_args ge (hidden_of sp f) E a al = true.

Lemma arg_number: forall i v ty, nth_error vargs i = Some v -> nth_error tys i = Some ty ->
  exists aj v1, nth_error al i = Some aj /\ number_arg ge (hidden_of sp f) E ty aj = true
    /\ eval_expr ge e le m aj v1 /\ sem_cast v1 (typeof aj) ty m = Some v
    /\ open (hidden_of sp f) (derefs (number_place ge) aj) /\ unique E aj.
Proof.
  intros i v ty N NT. destruct (eval_arg _ _ _ _ _ _ EV _ _ N) as (aj & ty' & v1 & N1 & N2 & EX & CV).
  apply TL in NT as NT'. assert (ty' = ty) by congruence. subst ty'. exists aj, v1. split; auto.
  pose proof (nth_error_In _ _ N1) as I. split.
- unfold number_args in NA. unfold names_function in NF.
  destruct (typeof a); try discriminate NF. simpl in FT. inv FT.
  rewrite forallb_forall in NA. apply (NA (ty, aj)). eapply nth_error_In with (n := i).
  clear - NT N1. revert al i N1 NT. induction tys as [ | t0 l0 IH]; intros [ | x l] [ | i] N1 NT; simpl in *; try discriminate; eauto.
  congruence.
- split; auto. split; auto. split; [eapply open_flat_map; eauto | ]. rewrite Forall_forall in UN; auto.
Qed.

Lemma unfollowed_sources: sources_unfollowed (hidden_of sp f) E sg al = true ->
  forall c, tracked B c -> ~ in_source (private H) sg vargs m c.
Proof.
  intros SU c TC (j & b1 & o & CF & N & Q).
  destruct (eval_arg _ _ _ _ _ _ EV _ _ N) as (aj & ty & v1 & N1 & _ & EX & CV).
  unfold sources_unfollowed in SU. rewrite forallb_forall in SU. specialize (SU j).
  rewrite CF, N1 in SU. simpl in SU.
  assert (U: unfollowed (hidden_of sp f) E aj = true).
  { apply SU. apply in_seq. split; [lia | ]. simpl. apply nth_error_Some. congruence. }
  pose proof (nth_error_In _ _ N1) as I. apply cast_ptr in CV.
  destruct (unfollowed_value _ _ _ _ _ _ _ _ _ _ W F _ _ _ _ U (open_flat_map _ _ _ OD _ I) EX CV) as (NT & NP).
  destruct Q as [-> | [PB _]]; auto.
Qed.

Lemma primitive_called: well_called ge (tracked B) (private H) (places H) fd sg vargs m.
Proof.
  constructor.
- eapply w_memory; eauto.
- intros b T. destruct (w_tracked _ _ _ _ _ W _ T). split; auto. intros (d' & id & X). congruence.
- intros b (d' & id & X). eapply w_homes; eauto. congruence.
- intros id b X. split. eapply w_globals; eauto. eapply globals_public; eauto.
- intros i b o N. destruct (eval_arg _ _ _ _ _ _ EV _ _ N) as (aj & ty & v1 & _ & _ & EX & CV).
  apply cast_ptr in CV. eapply (proj1 (eval_valid sp ge L B H m K d f e le E W F)); eauto.
- intros n SO. destruct (out_target _ SO) as [(_ & _ & Q) | (id & b & ty1 & oo & ty & att & _ & EB & HI & N & NT & SPAN)];
  [left; exact Q | right].
  destruct (f_vars _ _ _ _ _ _ _ _ _ _ _ F _ _ _ EB) as (Y1 & Y2 & _).
  exists b, oo, tys, tres, cc, ty, att. split; auto.
  split; [destruct HI as [HI | HI]; [left; rewrite HI in Y1; exists d, id; auto | right; split; [eapply vars_private; eauto | apply unfollowed_sources; auto]] | ].
  split; auto. split; auto.
  assert (NM: forall x, places H b x -> numeric ge ty1 x).
  { intros x X. apply (f_places _ _ _ _ _ _ _ _ _ _ _ F _ _ _ _ EB) in X. tauto. }
  destruct SPAN as [[-> ->] | (S1 & S2 & S3 & S4 & S5)].
  + split; [left; reflexivity | ]. split; [intros NS x _ X; apply NM in X; destruct X; congruence | ]. split.
    * intros x X. left. rewrite Ptrofs.unsigned_zero, Z.sub_0_r. auto.
    * intros x X _. rewrite Ptrofs.unsigned_zero in X. apply NM in X. apply X.
  + split; [right; exact S2 | ]. split.
    { intros NS x RX X. rewrite NS in S1. destruct ty; try discriminate S1. apply NM in X. destruct X as [_ X].
      replace x with (Ptrofs.unsigned oo + (x - Ptrofs.unsigned oo)) in X by lia. apply S3 in X; [ | exact RX]. inv X. discriminate. }
    split.
    * intros x X. apply Y2 in X. destruct (S4 _ X) as [Z | Z]; [right | auto].
      intros PV. apply (f_places _ _ _ _ _ _ _ _ _ _ _ F _ _ _ _ EB). split; [ | split; auto].
      destruct (hidden_of sp f id); auto. exfalso. destruct PV as (? & ? & PV). congruence.
    * intros x X RX. apply NM in X. apply S3; auto. apply X.
- intros n j b o SO SR N. destruct (eval_arg _ _ _ _ _ _ EV _ _ N) as (aj & ty & v1 & N1 & _ & EX & CV).
  apply cast_ptr in CV. pose proof (nth_error_In _ _ N1) as I.
  destruct (proj1 (origin sp ge L B H m K d f e le E W F) _ _ EX
              (open_flat_map _ _ _ OD _ I) _ _ CV) as (_ & A & _).
  eapply open_not_hidden with (2 := OS _ _ _ SO SR N1); eauto. eapply vars_private; eauto.
- intros i b o targs0 tres0 cc0 N TY. destruct (eval_arg _ _ _ _ _ _ EV _ _ N) as (aj & ty & v1 & _ & N2 & _ & CV).
  intros ty' NT. assert (targs0 = tys) by congruence. subst targs0. apply TL in NT.
  assert (ty' = ty) by congruence. subst ty'. eapply cast_points; eauto.
- apply W.
- apply W.
- intros i b o targs0 tres0 cc0 ty N TY NT LG. assert (targs0 = tys) by congruence. subst targs0.
  destruct (arg_number _ _ _ N NT) as (aj & v1 & _ & NB & EX & CV & O & U).
  destruct ty; try discriminate LG. unfold number_arg in NB. apply cast_ptr in CV. subst v1.
  destruct (number_value_ok _ _ _ _ _ _ _ _ _ _ W F _ _ EX O NB _ _ eq_refl). tauto.
- intros i b o targs0 tres0 cc0 ty N PV TY NT ST. assert (targs0 = tys) by congruence. subst targs0.
  destruct (arg_number _ _ _ N NT) as (aj & v1 & _ & NB & EX & CV & O & U).
  apply cast_ptr in CV. subst v1.
  assert (Q: exists p bf, number_place ge p = true /\ alike (pointee ty) (typeof p) = true
               /\ eval_lvalue ge e le m p b o bf).
  { assert (NH: none_hidden (hidden_of sp f) (addrs false aj) = true -> False).
    { intros NH. apply none_hidden_open in NH.
      destruct (eval_value sp ge L B H m K d f e le E W F _ _ EX O U NH _ _ eq_refl) as (_ & NP & _). contradiction. }
    destruct ty; try discriminate ST; [destruct ty; try discriminate ST | ]; cbn [number_arg pointee] in NB |- *;
    apply orb_true_iff in NB; (destruct NB as [NB | NB]; [contradiction | ]).
    - destruct aj; try discriminate NB. apply andb_true_iff in NB. destruct NB as [S1 AK].
      inv EX; [ | match goal with X: eval_lvalue _ _ _ _ (Eaddrof _ _) _ _ _ |- _ => inv X end]. eauto.
    - apply andb_true_iff in NB. destruct NB as [S1 AK].
      assert (AM: access_mode (typeof aj) = By_copy).
      { unfold alike in AK. destruct (typeof aj); try discriminate AK. auto. }
      assert (P2: exists r2 d2 ex2, path ge aj = Some (r2, d2, ex2)).
      { unfold number_place in S1. destruct (path ge aj) as [[[]] | ]; [eauto | discriminate]. }
      destruct P2 as (r2 & d2 & ex2 & P2).
      destruct (path_value _ _ _ _ _ _ _ (or_introl AM) EX _ _ _ P2) as (bf2 & LV2). eauto. }
  destruct Q as (q & bf0 & S1 & AK & LV0).
  destruct (place_numbers sp ge L B H m K d f e le E W F _ _ _ _ S1 LV0 PV) as (Z1 & Z2).
  rewrite (alike_size ge _ _ AK). split; auto. intros x X. apply Z2. eapply alike_number; eauto.
Qed.

(** What may come back in an updated variable is not followed any more. *)

Hypothesis FG: renews sg = true -> forall b, droppable (private H) sg vargs m b -> B b = None.

Lemma primitive_pending: forall L1 L2 hl hl' res0,
  inv L -> fits_result sg = true ->
  (forall i h, nth_error (map (handle_of E) al) i = Some (Some h) -> nth_error hl i = Some (Some h)) ->
  pass (sig_params sg) hl L = Ok (hl', L1) ->
  produce (sig_result sg) hl' L1 = Ok (res0, L2) ->
  pending L2 B H m e E sg vargs res0 (snd (deliver sg E e al res0)) (fst (deliver sg E e al res0)).
Proof.
  intros * I FR AGR PS PR. constructor.
- intros b r IS X. destruct (source_handle _ _ IS X) as (j & h & CF & N & RS). apply AGR in N.
  destruct (comes_from_cases _ _ CF) as [SR | (_ & md & MJ & RN)].
  2: { exfalso. destruct md; try discriminate RN; simpl in RN.
    - unfold fits_result, moving in FR, RN. destruct (sig_result sg); try discriminate; destruct (sig_out sg); try discriminate.
      destruct (nth_error (sig_params sg) n) as [[] | ]; discriminate.
    - apply renewed in IS; auto. rewrite (FG RN _ IS) in X. discriminate. }
  assert (MD: exists m, nth_error (sig_params sg) j = Some m /\ stays m = true).
  { unfold fits_result in FR. destruct (sig_result sg); inv SR;
    destruct (nth_error (sig_params sg) j) as [[] | ]; try discriminate; eauto. }
  assert (RS0: res L h r).
  { destruct MD as (md & MD & ST). eapply pass_has; eauto. intros ->; discriminate. }
  destruct (pass_res _ _ _ _ _ _ _ _ PS MD N RS0) as (h' & N' & RS').
  edestruct produce_res as (h2 & Y1 & Y2); eauto. exists h2; split; [auto | left; auto].
- intros h -> AC. eapply produce_acquired; eauto.
- assert (Q: sig_out sg = None \/ exists n, sig_out sg = Some n)
    by (destruct (sig_out sg); eauto).
  unfold deliver. destruct Q as [SO | (n & SO)]; rewrite SO; [left; auto | right].
  destruct (out_target _ SO) as [(_ & OV & NT) | (id & b & ty1 & oo & ty & att & OV & EB & _ & N & _)].
  { right. rewrite OV. split; auto. split; auto. split; [congruence | ].
    intros b (n' & o & SO' & N). assert (n' = n) by congruence. subst n'. eapply NT; eauto. }
  left. exists n, id, b, ty1, oo. rewrite OV. auto.
Qed.

End CALL.

(** ** The invariant over executions *)

Fixpoint csize (k: cont) : nat :=
  match k with
  | Kstop => O
  | Kseq _ k | Kloop1 _ _ k | Kloop2 _ _ k | Kswitch k | Kcall _ _ _ _ k => S (csize k)
  end.

Lemma csize_call_cont: forall k, (csize (call_cont k) <= csize k)%nat.
Proof. induction k; simpl; lia. Qed.

(** Within a primitive called with continuation [k]. *)

Inductive inside (k: cont) (r: option handle) (fl: list frame) :
    cont -> option handle -> list frame -> Prop :=
  | inside_first: inside k r fl k r fl
  | inside_call: forall optid f e le k1 r1 fl1,
      inside k r fl (call_cont k1) r1 fl1 ->
      inside k r fl (Kcall optid f e le k1) None (Primitive r1 :: fl1).

Lemma inside_size: forall k r fl k1 r1 fl1, inside k r fl k1 r1 fl1 ->
  (csize k <= csize k1)%nat.
Proof. induction 1; auto. simpl. pose proof (csize_call_cont k1). lia. Qed.

(** The permissions [Keep], of blocks of known resources, are there while these are live. *)

Section KEEP.

Variable Keep: block -> resource -> Z -> perm_kind -> permission -> Prop.

Record held (B: block -> option resource) (L: ledger) (m: mem) : Prop := {
  hd_known: forall b r, B b = Some r -> (live (own L))!r <> None;
  hd_keep: forall b r x k q, Keep b r x k q ->
    Mem.valid_block m b /\ (live (own L))!r <> None
    /\ (is_live (own L) r = true -> B b = Some r /\ Mem.perm m b x k q)
}.

Lemma held_moves: forall B L m L' m', held B L m -> fades L L' ->
  (forall b, Mem.valid_block m b -> Mem.valid_block m' b) ->
  (forall b x k q, tracked B b -> Mem.perm m b x k q -> Mem.perm m' b x k q) ->
  held B L' m'.
Proof.
  intros * [K1 K2] FD VA PE. constructor.
- intros b r X. apply FD. eauto.
- intros b r x k q X. destruct (K2 _ _ _ _ _ X) as (V & Y & Z). destruct (FD r Y) as (Y' & Q).
  split; auto. split; auto. intros LV. destruct (Z (Q LV)) as (Z1 & Z2). split; auto.
  apply PE; auto. unfold tracked; congruence.
Qed.

(** Following fewer blocks. *)

Definition less (B' B: block -> option resource) : Prop := forall b r, B' b = Some r -> B b = Some r.

Lemma less_tracked: forall B' B b, less B' B -> tracked B' b -> tracked B b.
Proof.
  unfold tracked; intros * LE T. destruct (B' b) as [r | ] eqn:X; [ | congruence].
  rewrite (LE _ _ X). discriminate.
Qed.

Lemma world_less: forall B' B H m k, less B' B -> world B H m k -> world B' H m k.
Proof.
  intros * LE W. constructor.
- intros b' b P. destruct (w_memory _ _ _ _ _ W _ _ P) as (X & Y & Z).
  split; auto. split; auto. intros T. apply Z. eapply less_tracked; eauto.
- intros b T. apply (w_tracked _ _ _ _ _ W). eapply less_tracked; eauto.
- apply W.
- intros id b X. destruct (w_globals _ _ _ _ _ W _ _ X) as (Y1 & Y2 & Y3). split; auto.
  destruct (B' b) as [r | ] eqn:Q; auto. apply LE in Q. congruence.
- intros b' b x N P T. eapply (w_numbers _ _ _ _ _ W); eauto. eapply less_tracked; eauto.
- apply W.
Qed.

Lemma value_less: forall L B' B H m v oh, less B' B -> value_ok L B H m v oh -> value_ok L B' H m v oh.
Proof. intros * LE V b o E. destruct (V b o E) as (X & Y & Z). auto. Qed.

Lemma frame_less: forall L B' B H m d f e le E, less B' B ->
  frame_ok L B H m d f e le E -> frame_ok L B' H m d f e le E.
Proof.
  intros * LE F. constructor.
- intros id v X. eapply value_less; eauto. eapply f_temps; eauto.
- intros id b ty X. destruct (f_vars _ _ _ _ _ _ _ _ _ _ _ F _ _ _ X) as (Y1 & Y2 & Y3). eauto 6.
- intros. eapply f_places; eauto.
Qed.

Lemma frames_less: forall L B' B H m k fl, less B' B -> frames L B H m k fl -> frames L B' H m k fl.
Proof. intros * LE F. induction F; constructor; auto. eapply frame_less; eauto. Qed.

Lemma held_less: forall B' B L m, less B' B ->
  (forall b r, B b = Some r -> B' b = Some r \/ is_live (own L) r = false) -> held B L m -> held B' L m.
Proof.
  intros * LE GO [K1 K2]. constructor.
- intros b r X. eapply K1; eauto.
- intros b r x k q X. destruct (K2 _ _ _ _ _ X) as (V & Y & Z). split; auto. split; auto.
  intros LV. destruct (Z LV) as (Z1 & Z2). split; auto. destruct (GO _ _ Z1); auto. congruence.
Qed.

(** A call that fills or updates a variable, whose new contents are followed. *)

Definition fill : Type := (ident * block * block)%type.

Record filled (L: ledger) (m: mem) (e: env) (E: penv) (fd: fundef) (sg: fsig) (vargs: list val)
              (r: option handle) (E1: penv) (id: ident) (b: block) (nb: block) (h: handle) (H: homes) : Prop := {
  fl_out: exists n o, sig_out sg = Some n /\ nth_error vargs n = Some (Vptr b o);
  fl_new: sig_result sg = ROwned /\ fits_result sg = true;
  fl_var: exists ty, e!id = Some (b, ty);
  fl_old: nb = Mem.nextblock m;
  fl_env: r = None /\ E1 = set_var id (Some h) E;
  fl_res: res L h h;
  fl_only: fills_only ge fd sg;
  fl_private: private H b
}.

Definition awaits (B: block -> option resource) (H: homes) (L: ledger) (m: mem) (e: env) (E: penv) (fd: fundef)
    (sg: fsig) (vargs: list val) (r: option handle) (E1: penv) (FL: option fill) : Prop :=
  match FL with
  | None => exists res0, pending L B H m e E sg vargs res0 r E1
  | Some (id, b, nb) => exists h, filled L m e E fd sg vargs r E1 id b nb h H
  end.

Inductive safe (B: block -> option resource) (FL: option fill) : mstate -> Prop :=
  | safe_body: forall H f s k e le m E fl al rs L,
      inv L -> world B H m (Kcall None f e le k) ->
      frame_ok L B H m (length fl) f e le E -> frames L B H m (call_cont k) fl ->
      held B L m ->
      safe B FL (State f s k e le m, mk_ghost (Followed E) fl al rs, L)
  | safe_call: forall H f vargs k m fl al rs L,
      inv L -> world B H m k -> is_call_cont k ->
      Forall2 (value_ok L B H m) vargs (firstn (length vargs) al) -> frames L B H m k fl ->
      held B L m ->
      safe B FL (Callstate (Internal f) vargs k m, mk_ghost (Followed penv_empty) fl al rs, L)
  | safe_return: forall H v k m E fl al rs L,
      inv L -> world B H m k -> value_ok L B H m v rs -> frames L B H m k fl ->
      held B L m ->
      safe B FL (Returnstate v k m, mk_ghost (Followed E) fl al rs, L)
  | safe_primitive: forall H m optid f e le k E fl fd sg vargs r E1 s r' fl' al rs L,
      inv L -> world B H m (Kcall optid f e le k) ->
      frame_ok L B H m (length fl) f e le E -> frames L B H m (call_cont k) fl ->
      awaits B H L m e E fd sg vargs r E1 FL ->
      well_called ge (tracked B) (private H) (places H) fd sg vargs m ->
      honest_function ge fd sg ->
      run_to ge (Kcall optid f e le k) (Callstate fd vargs (Kcall optid f e le k) m) s ->
      inside (Kcall optid f e le k) r (Followed E1 :: fl) (call_cont (cont_of s)) r' fl' ->
      held B L m ->
      (forall b r0, B b = Some r0 -> is_live (own L) r0 = true ->
         ~ droppable (private H) sg vargs m b) ->
      (optid <> None -> forall b, echoed sg vargs b -> ~ private H b) ->
      safe B FL (s, mk_ghost (Primitive r') fl' al rs, L).

End KEEP.

(** A function that updates a variable may move the memory that the variable owns, or keep it for
  the new resource, and so for the other arguments that it drops. From then on, that memory is not
  followed. The same is true for what is put into another object. *)

Definition forgets (sg: fsig) : bool :=
  renews sg || match keeper sg with Some _ => true | None => false end.

Definition names (L: ledger) (r: resource) (x: pmode * option handle) : bool :=
  match x with
  | (PDrop, Some h) => match (handles (own L))!h with
                       | Some s => if peq r (status_resource s) then true else false | None => false end
  | _ => false end.

Definition forget (sg: fsig) (E: penv) (al: list expr) (L: ledger)
    (B: block -> option resource) : block -> option resource :=
  if forgets sg then
    fun b => match B b with
             | Some r => if existsb (names L r) (combine (sig_params sg) (map (handle_of E) al))
                         then None else Some r
             | None => None end
  else B.

Lemma forget_less: forall sg E al L B b r, forget sg E al L B b = Some r -> B b = Some r.
Proof.
  unfold forget; intros * X. destruct (forgets sg); auto.
  destruct (B b); auto. destruct (existsb _ _); congruence.
Qed.

Lemma in_combine: forall A C (l: list A) (l': list C) j a c,
  nth_error l j = Some a -> nth_error l' j = Some c -> In (a, c) (combine l l').
Proof.
  induction l as [ | x l IH]; intros [ | y l'] [ | j] a c N1 N2; simpl in *; try discriminate; eauto.
  left; congruence.
Qed.

Lemma combine_in: forall A C (l: list A) (l': list C) a c, In (a, c) (combine l l') ->
  exists j, nth_error l j = Some a /\ nth_error l' j = Some c.
Proof.
  induction l as [ | x l IH]; intros [ | y l'] a c I; simpl in I; try contradiction.
  destruct I as [I | I]; [inv I; exists O; auto | ]. destruct (IH _ _ _ I) as (j & N1 & N2). exists (S j); auto.
Qed.

(** Only resources that the call drops are forgotten. *)

Lemma forget_cases: forall sg E al L B b r, B b = Some r ->
  forget sg E al L B b = Some r
  \/ exists j h, nth_error (sig_params sg) j = Some PDrop
       /\ nth_error (map (handle_of E) al) j = Some (Some h) /\ res L h r.
Proof.
  unfold forget; intros * X. destruct (forgets sg); auto. rewrite X.
  destruct (existsb _ _) eqn:EX; auto. right. apply existsb_exists in EX.
  destruct EX as ([md oh] & I & N). apply combine_in in I. destruct I as (j & N1 & N2).
  unfold names in N. destruct md; try discriminate. destruct oh as [h | ]; try discriminate.
  destruct (_ ! h) as [s | ] eqn:HS; try discriminate. destruct (peq _ _); try discriminate. subst r.
  exists j, h. split; auto. split; auto. exists s; auto.
Qed.

Lemma forget_drops: forall sg E al L B j h b r, forgets sg = true ->
  nth_error (sig_params sg) j = Some PDrop -> nth_error (map (handle_of E) al) j = Some (Some h) ->
  res L h r -> B b = Some r -> forget sg E al L B b = None.
Proof.
  unfold forget; intros * RN N1 N2 (s & HS & SR) X. rewrite RN, X.
  replace (existsb _ _) with true; auto. symmetry. apply existsb_exists.
  exists (PDrop, Some h). split; [eapply in_combine; eauto | ]. simpl. rewrite HS, SR, dec_eq_true. auto.
Qed.

(** What an observer of an execution knows: the resources of the blocks and, during a call of a function
  of [pk] that fills or updates a variable, this variable and the first block that
  did not exist yet. *)

Record seen : Type := mk_seen {
  resource_of :> block -> option resource;
  filling : option fill
}.

Definition filled_var (hid pk: ident -> bool) (sg: fsig) (e: env) (a: expr) (al: list expr) : option (ident * block) :=
  match a, sig_out sg, sig_result sg with
  | Evar f _, Some n, ROwned =>
      if pk f then match out_var e al n with
                   | Some id => match e!id with Some (b, _) => if hid id then Some (id, b) else None | None => None end
                   | None => None end
      else None
  | _, _, _ => None
  end.

Definition learn (pk: ident -> bool) (sp: spec) (ms: mstate) (S: seen) : seen :=
  match ms with
  | (State f (Scall _ a al) _ e _ m, g, L) =>
      match current g, callee sp e a with
      | Followed E, Some sg =>
          match filled_var (hidden_of sp f) pk sg e a al with
          | Some (id, b) => mk_seen S (Some (id, b, Mem.nextblock m))
          | None => mk_seen (forget sg E al L S) None
          end
      | _, _ => S end
  | (Returnstate v _ m, g, L) =>
      match current g, callers g, filling S with
      | Primitive _, Followed E :: _, Some (id, b, nb) =>
          match (pvars E)!id with
          | Some h => mk_seen (relabel m b nb h S) (filling S)
          | None => S end
      | Primitive r, Followed _ :: _, None => mk_seen (learned L r v S) None
      | _, _, _ => S
      end
  | _ => S
  end.

Lemma world_cont: forall B H m k k', world B H m k ->
  (forall b, running k b -> running k' b) -> world B H m k'.
Proof.
  intros * W R. constructor; try (apply W; fail).
  intros b X. destruct (w_homes _ _ _ _ _ W _ X) as (V & [Y | Y]); auto.
Qed.

Lemma unchanged_refl: forall B H m, unchanged B H m B H m.
Proof. constructor; auto; tauto. Qed.

Lemma frame_keeps: forall K L L' B H m d f e le E,
  world B H m K -> frame_ok L B H m d f e le E -> moves L L' -> frame_ok L' B H m d f e le E.
Proof. intros. eapply frame_moves; eauto using unchanged_refl. Qed.

Lemma frames_keep: forall K L L' B H m k fl,
  world B H m K -> frames L B H m k fl -> moves L L' -> frames L' B H m k fl.
Proof. intros. eapply frames_move; eauto using unchanged_refl. Qed.

Lemma steady_ghost_step: forall g s, steady (ghost_step ge sp g s).
Proof.
  intros. unfold ghost_step. destruct (current g); [ | apply steady_ret ].
  unfold followed_step, use_places.
  repeat first
    [ apply steady_ret | apply steady_use_all | apply steady_fetch | apply steady_fetch_all | apply steady_pass | apply steady_produce | apply steady_keep_given
    | apply steady_bind | progress intros
    | match goal with |- steady (match ?x with _ => _ end) => destruct x end ].
Qed.

Lemma fading_ghost_step: forall g s, fading (ghost_step ge sp g s).
Proof.
  intros. unfold ghost_step. destruct (current g); [ | apply fading_ret ].
  unfold followed_step, use_places.
  repeat first
    [ apply fading_ret | apply fading_use_all | apply fading_fetch | apply fading_fetch_all | apply fading_pass | apply fading_produce | apply fading_keep_given
    | apply fading_bind | progress intros
    | match goal with |- fading (match ?x with _ => _ end) => destruct x end ].
Qed.

(** Variables that get a new handle, because what they stood for is not followed any more. *)

Lemma frame_rehomed: forall L0 L B0 B H m d f e le E E', less B B0 ->
  frame_ok L0 B0 H m d f e le E -> frame_ok L B H m d f e le E ->
  (forall p h b r, lookup E' p <> lookup E p -> lookup E p = Some h -> B b = Some r -> has L0 h r -> False) ->
  frame_ok L B H m d f e le E'.
Proof.
  intros * LE F0 F GO.
  assert (DEC: forall (x y: option handle), {x = y} + {x <> y}) by (repeat decide equality).
  constructor.
- intros id v X. change ((ptemps E')!id) with (lookup E' (PTemp id)). destruct (DEC (lookup E' (PTemp id)) (lookup E (PTemp id))) as [Q | Q].
  + rewrite Q. eapply (f_temps _ _ _ _ _ _ _ _ _ _ _ F); eauto.
  + intros b o ->. destruct (f_temps _ _ _ _ _ _ _ _ _ _ _ F _ _ X _ _ eq_refl) as (Y1 & Y2 & _). split; auto. split; auto.
    intros r Z. exfalso. destruct (f_temps _ _ _ _ _ _ _ _ _ _ _ F0 _ _ X _ _ eq_refl) as (_ & _ & Y3).
    destruct (Y3 _ (LE _ _ Z)) as (h & P1 & P2). eapply GO; eauto.
- intros id b ty X. destruct (f_vars _ _ _ _ _ _ _ _ _ _ _ F _ _ _ X) as (Y1 & Y2 & Y3). split; auto. split; auto.
  intros b' r P Z. change ((pvars E')!id) with (lookup E' (PVar id)). destruct (DEC (lookup E' (PVar id)) (lookup E (PVar id))) as [Q | Q].
  + rewrite Q. eapply Y3; eauto.
  + exfalso. destruct (f_vars _ _ _ _ _ _ _ _ _ _ _ F0 _ _ _ X) as (_ & _ & Y4).
    destruct (Y4 _ _ P (LE _ _ Z)) as (h & P1 & P2). eapply GO; eauto.
- intros. eapply f_places; eauto.
Qed.

(** Setting a temporary. *)

Lemma frame_set: forall L B H m d f e le E optid v oh,
  frame_ok L B H m d f e le E -> value_ok L B H m v oh ->
  frame_ok L B H m d f e (set_opttemp optid v le) (set_opt optid oh E).
Proof.
  intros * F V. constructor.
- intros id w X. rewrite set_opt_temps. rewrite set_opttemp_get in X.
  destruct optid as [i | ]; [destruct (peq id i); [inv X; auto | ] | ]; eapply f_temps; eauto.
- intros. rewrite set_opt_vars. eapply f_vars; eauto.
- intros. eapply f_places; eauto.
Qed.

Lemma undef_ok: forall L B H m oh, value_ok L B H m Vundef oh.
Proof. intros L B H m oh b o X; discriminate. Qed.

End STEPS.

(** The function that a primitive's name refers to. *)

Lemma primitive_found: forall sp p e le m a vf fd sg,
  honest sp p -> callee sp e a = Some sg -> names_function a = true ->
  eval_expr (globalenv p) e le m a vf -> Genv.find_funct (globalenv p) vf = Some fd ->
  honest_function (globalenv p) fd sg /\ forall pk, packs pk sp p ->
    match a with Evar id _ => pk id = true | _ => False end -> fills_only (globalenv p) fd sg.
Proof.
  intros * HN CE NF EV FF. destruct a; try discriminate. unfold names_function in NF. simpl in NF, CE.
  destruct t; try discriminate. destruct (e!i) eqn:EI; try discriminate.
  inv EV. match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end. congruence.
  match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end; try discriminate.
  simpl in FF. rewrite dec_eq_true in FF. split; [eapply HN; eauto | ]. intros pk PK Y. eapply PK; eauto.
Qed.

Section EXECUTIONS.

Variables (n: nat) (sp cl: spec) (p: program).
Variable Keep: block -> resource -> Z -> perm_kind -> permission -> Prop.
Hypothesis HN: honest sp p.
Variable pk: ident -> bool.
Hypothesis PK: packs pk sp p.

Notation ge := (globalenv p).
Notation safe := (safe sp ge Keep).
Notation held := (held Keep).
Notation world := (Frames.world ge).
Notation frame_ok := (Frames.frame_ok sp ge).
Notation frames := (Frames.frames sp ge).

Lemma safe_step: forall (S: seen) ms t ms',
  safe S (filling S) ms -> good n sp cl p ms -> good n sp cl p ms' -> mstep sp ge ms t ms' ->
  safe (learn pk sp ms S) (filling (learn pk sp ms S)) ms'.
Proof.
  intros [B FL] * SF G G' S. cbn [resource_of filling] in SF. inv S.
  match goal with X: loose_step _ _ _ _ |- _ => rename X into ST end.
  match goal with X: ghost_step _ _ _ _ _ = _ |- _ => rename X into GS end.
  pose proof (steady_ghost_step sp ge g s _ _ _ GS) as KP.
  pose proof (fading_ghost_step sp ge g s _ _ _ GS) as FD.
  assert (IL: inv L -> inv L').
  { intros I. pose proof (safe_ghost_step ge sp g s L I) as X. rewrite GS in X. exact X. }
  inv SF.
- (* in a function's body *)
  match goal with X: inv L |- _ => pose proof (IL X) as IL'; rename X into IL0 end.
  match goal with X: Frames.world _ _ _ _ _ |- _ => rename X into W end.
  match goal with X: Frames.frame_ok _ _ _ _ _ _ _ _ _ _ _ |- _ => rename X into F end.
  match goal with X: Frames.frames _ _ _ _ _ _ _ _ |- _ => rename X into FS end.
  match goal with X: Escape.held _ _ _ _ |- _ => rename X into HD end.
  assert (HD': held B L' m) by (eapply held_moves; eauto).
  pose proof (good_tight _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ G) as TI.
  assert (MV: moves L L') by (split; auto).
  assert (F': Frames.frame_ok sp ge L' B H m (length fl) f e le E) by (eapply frame_keeps with (L := L); eauto).
  assert (FS': Frames.frames sp ge L' B H m (call_cont k) fl) by (eapply frames_keep with (L := L); eauto).
  assert (RET: forall v oh al1 m', Mem.free_list m (blocks_of_env ge e) = Some m' ->
            value_ok L' B H m v oh ->
            safe B FL (Returnstate v (call_cont k) m', mk_ghost (Followed E) fl al1 oh, L')).
  { intros v oh al1 m1 FR V. destruct (leave_world sp ge _ _ _ _ _ _ _ _ _ _ _ _ W F' FR) as (W' & U & PT).
    eapply safe_return with (H := H); eauto.
    - eapply value_moves; eauto using moves_refl.
    - eapply frames_move; eauto using moves_refl.
    - eapply held_moves; eauto using fades_refl. apply U.
      intros b x k0 q T P. eapply leave_keeps; eauto. intros id ty EB.
      apply (w_tracked _ _ _ _ _ W) in T. apply (f_vars _ _ _ _ _ _ _ _ _ _ _ F) in EB.
      destruct T, EB. congruence. }
  assert (MOVE: forall s' k', call_cont k' = call_cont k ->
            safe B FL (State f s' k' e le m, mk_ghost (Followed E) fl al rs, L')).
  { intros s2 k' CC. eapply safe_body with (H := H); eauto; [ | rewrite CC; auto].
    eapply world_cont; eauto. intros; eapply running_cont; eauto. }
  unfold ghost_step in GS; simpl current in GS; cbv iota beta in GS.
  inv_loose ST; try (match goal with X: _ \/ _ |- _ => destruct X; subst end);
  simpl learn; cbn [resource_of filling];
  try (lazymatch goal with
       | |- context [Callstate] => idtac
       | _ => simpl in GS; unfold bind, ret in GS;
              try (match type of GS with match ?x with _ => _ end = _ =>
                     destruct x as [[? ?] | ]; try discriminate GS end);
              try (match type of GS with match ?x with _ => _ end = _ =>
                     destruct x as [[? ?] | ] eqn:FT; try discriminate GS end);
              inv GS; try (apply MOVE; auto; fail)
       end).
  + (* assign *)
    eapply safe_body with (H := H); eauto.
    * eapply assign_world with (L := L'); eauto.
    * eapply assign_frame with (K := Kcall None f e le k); eauto.
    * eapply assign_frames with (L := L') (E := E) (K := Kcall None f e le k); eauto.
    * match goal with X: assign_loc _ _ _ _ _ _ _ _ |- _ => apply assign_perm in X; destruct X as [PE NX] end.
      eapply held_moves; eauto using fades_refl.
      { unfold Mem.valid_block. rewrite NX. auto. }
      { intros. apply PE; auto. }
  + (* set *)
    destruct TI as (O & _ & U). simpl in O. apply open_app in O. destruct O as [O1 O2].
    eapply safe_body with (H := H); eauto.
    * eapply world_cont; eauto. intros; eapply running_cont; eauto.
    * apply (frame_set _ _ _ _ _ _ _ _ _ _ _ (Some id)); auto. eapply fetched_value; [exact FT | ]. eapply eval_value; eauto.
  + (* call *)
    destruct TI as (O & _ & UN & TC). simpl in O. apply open_app in O. destruct O as [_ O].
    apply open_app in O. destruct O as [OD OA].
    simpl in GS. unfold bind at 1 in GS.
    destruct (use_places E _ L) as [[u L0] | ] eqn:UP; [ | discriminate GS]. unfold bind at 1 in GS.
    destruct (fetch_all E al0 L0) as [[hl0 L1] | ] eqn:FT; [ | discriminate GS].
    destruct (fetched_moves _ _ _ _ _ FT) as [MV0 I1].
    assert (MV1: moves L L1) by (eapply moves_trans; [split; [exact (steady_use_all _ _ _ _ UP) | exact (fading_use_all _ _ _ _ UP)] | exact MV0]).
    pose proof (proj1 MV1) as K1. pose proof (fetched_args _ _ _ _ _ FT) as AGR.
    specialize (I1 ltac:(pose proof (safe_use_all (map (lookup E)
      (uses false a ++ flat_map (uses false) al0)) L IL0) as X; unfold use_places in UP;
      rewrite UP in X; exact X)).
    assert (F1: Frames.frame_ok sp ge L1 B H m (length fl) f e le E) by (eapply frame_keeps with (L := L); eauto).
    destruct (callee sp e a) as [sg | ] eqn:CE.
    * destruct TC as (NF & FR & NMA & OUT). unfold bind at 1 in GS.
      destruct (pass _ _ L1) as [[hl' L2] | ] eqn:PS; [ | discriminate GS].
      unfold bind in GS. destruct (produce _ hl' L2) as [[res0 L3] | ] eqn:PR; [ | discriminate GS].
      destruct (keep_given _ sg E al0 hl0 L3) as [[E0 L4] | ] eqn:KG; [ | discriminate GS].
      pose proof (steady_keep_given _ _ _ _ _ _ _ _ KG) as KG1. pose proof (fading_keep_given _ _ _ _ _ _ _ _ KG) as KG2.
      set (B0 := B) in *.
      match goal with X1: eval_exprlist _ _ _ _ _ _ _, X2: classify_fun _ = _,
        X3: type_of_fundef _ = _, X4: converted_to _ _ _ |- _ =>
          rename X1 into EL, X2 into CF, X3 into TF; pose proof (converted_extends _ _ _ X4) as TLX end.
      assert (OS: forall n0 j aj, sig_out sg = Some n0 -> source (sig_result sg) = Some j ->
                nth_error al0 j = Some aj -> open (hidden_of sp f) (addrs false aj)).
      { intros n0 j aj SO SR N. unfold gives_back in OA. rewrite SO, SR in OA. rewrite N in OA. exact OA. }
      assert (ECH: optid <> None -> forall b, echoed sg vargs b -> ~ private H b).
      { intros OI b (SO & EG & j & o & SR & N). unfold gives_back in OA. rewrite SO, SR, EG in OA.
        destruct optid; [ | congruence].
        destruct (eval_arg _ _ _ _ _ _ _ EL _ _ N) as (aj & ty & v1 & N1 & _ & EX & CV). rewrite N1 in OA.
        apply cast_ptr in CV. pose proof (nth_error_In _ _ N1) as I.
        destruct (proj1 (origin sp ge L B0 H m _ _ f e le E W F) _ _ EX (open_flat_map _ _ _ OD _ I) _ _ CV) as (_ & A & _).
        eapply open_not_hidden with (2 := OA); eauto. eapply vars_private; eauto. }
      assert (HR: forall j h r0, nth_error (sig_params sg) j = Some PDrop ->
                nth_error (map (handle_of E) al0) j = Some (Some h) -> has L h r0 -> res L h r0).
      { intros j h r0 MD N [R | (r1 & R & KN & DD)]; auto. exfalso. apply AGR in N.
        assert (LV: is_live (own L1) r1 = true)
          by (eapply (pass_was_live _ _ _ _ _ j); eauto; discriminate).
        destruct MV1 as [_ FD1]. destruct (FD1 _ KN) as (_ & Z). rewrite Z in DD; auto. discriminate. }
      assert (SP: forall b r0, B0 b = Some r0 -> is_live (own L4) r0 = true ->
                ~ droppable (private H) sg vargs m b).
      { intros b r0 X LV DR.
        edestruct dropped_handle as (j & h & MD & N & RS);
          [exact W | exact F | exact EL | exact OD | exact UN | exact DR | exact X | ].
        apply (HR _ _ _ MD N) in RS. apply K1 in RS.
        assert (KN: (live (own L1))!r0 <> None) by (eapply res_known; eauto).
        pose proof (pass_drops _ _ _ _ _ _ _ _ PS MD (AGR _ _ N) RS KN) as NL.
        destruct (fading_pass _ _ _ _ _ PS _ KN) as (KN2 & _).
        destruct (fading_produce _ _ _ _ _ PR _ KN2) as (KN3 & Z). destruct (KG2 _ KN3) as (_ & Z3).
        rewrite Z in NL; auto. discriminate. }
      assert (L4 = L') by (destruct (deliver sg E0 e al0 res0); inv GS; auto). subst L4.
      assert (FN: honest_function ge fd sg /\ forall pk0, packs pk0 sp p ->
                match a with Evar id _ => pk0 id = true | _ => False end -> fills_only ge fd sg)
        by (eapply primitive_found; eauto).
      destruct FN as [HF FO].
      assert (RC: forall b, running (Kcall None f e le k) b -> running (Kcall optid f e le k) b)
        by (intros; eapply running_cont; eauto).
      pose proof (out_target sp ge m f e le E _ _ _ EL a sg _ _ _ CF TLX OUT) as OT.
      assert (WC0: well_called ge (tracked B0) (private H) (places H) fd sg vargs m)
        by (eapply primitive_called with (L := L1); eauto).
      destruct (filled_var (hidden_of sp f) pk sg e a al0) as [[id b] | ] eqn:FV.
      { (* the variable is followed *)
        cbn [resource_of filling]. clear RET MOVE.
        unfold filled_var in FV. destruct a; try discriminate FV. destruct (sig_out sg) as [n0 | ] eqn:SO; [ | discriminate FV].
        destruct (sig_result sg) eqn:SR; try discriminate FV. destruct (pk i) eqn:PI; [ | discriminate FV].
        unfold keep_given, keeper in KG. rewrite SO in KG. inv KG.
        destruct (out_var e al0 n0) as [id' | ] eqn:OV; [ | discriminate FV].
        destruct (e!id') as [[b' ty] | ] eqn:EB; [ | discriminate FV].
        destruct (hidden_of sp f id') eqn:HID; inv FV.
        assert (NV: exists o0, nth_error vargs n0 = Some (Vptr b o0)).
        { destruct (OT n0 eq_refl) as [(_ & Q & _) | (id2 & b2 & ty2 & o2 & ty3 & att & OV2 & EB2 & _ & N & _)]; [congruence | exists o2; congruence]. }
        destruct NV as (o0 & NV).
        destruct (acquire_res _ _ _ PR) as (h & -> & RS).
        unfold deliver in GS. rewrite SO, OV in GS. inv GS. unfold enter; simpl.
        eapply safe_primitive with (H := H) (optid := optid) (fd := fd) (vargs := vargs) (m := m) (sg := sg) (E := E0); eauto.
        - eapply world_cont; eauto.
        - exists h. constructor; eauto. destruct (f_vars _ _ _ _ _ _ _ _ _ _ _ F _ _ _ EB) as (HPB & _). rewrite HID in HPB. eexists; eexists; exact HPB.
        - apply run_to_refl.
        - simpl. apply inside_first. }
      cbn [resource_of filling]. set (B1 := forget sg E al0 L B0).
      assert (LE: less B1 B0) by (intros b r; apply forget_less).
      assert (GONE: forall b r, B0 b = Some r -> B1 b = Some r \/ is_live (own L') r = false).
      { intros b r X. destruct (forget_cases sg E al0 L _ _ _ X) as [Y | (j & h & MD & N & RS)]; auto.
        right. apply K1 in RS.
        assert (KN: (live (own L1))!r <> None) by (eapply res_known; eauto).
        pose proof (pass_drops _ _ _ _ _ _ _ _ PS MD (AGR _ _ N) RS KN) as NL.
        destruct (fading_pass _ _ _ _ _ PS _ KN) as (KN2 & _).
        destruct (fading_produce _ _ _ _ _ PR _ KN2) as (KN3 & Z). destruct (KG2 _ KN3) as (_ & Z3).
        destruct (is_live (own L') r); auto. rewrite Z in NL; auto. }
      assert (HB: held B1 L' m) by (eapply held_less; eauto).
      assert (FG: renews sg = true -> forall b, droppable (private H) sg vargs m b -> B1 b = None).
      { intros RN b DR. destruct (B1 b) as [r | ] eqn:X; auto. pose proof (LE _ _ X) as X0.
        edestruct dropped_handle as (j & h & MD & N & RS);
          [exact W | exact F | exact EL | exact OD | exact UN | exact DR | exact X0 | ].
        apply (HR _ _ _ MD N) in RS.
        assert (RN': forgets sg = true) by (unfold forgets; rewrite RN; auto).
        unfold B1 in X. rewrite (forget_drops _ _ _ _ _ _ _ _ _ RN' MD N RS X0) in X. discriminate. }
      assert (GO: forall p h b r, lookup E0 p <> lookup E p -> lookup E p = Some h -> B1 b = Some r -> has L h r -> False).
      { intros q h b r NQ LK X HS. destruct (keep_given_lookup _ _ _ _ _ _ _ _ q KG) as [Q | (KP1 & ST1)]; [contradiction | ].
        apply stands_in_true in ST1. destruct ST1 as (h' & LK' & I). replace h' with h in * by congruence.
        apply dropped_args_in in I. destruct I as (j & MD & N). apply (HR _ _ _ MD N) in HS.
        assert (RN': forgets sg = true) by (unfold forgets; destruct (keeper sg); [apply orb_true_r | congruence]).
        unfold B1 in X. rewrite (forget_drops _ _ _ _ _ _ _ _ _ RN' MD N HS (LE _ _ X)) in X. discriminate. }
      pose proof (world_less _ _ _ _ _ _ LE W) as W1. pose proof (frame_less _ _ _ _ _ _ _ _ _ _ _ _ LE F1) as F2.
      assert (F3: Frames.frame_ok sp ge L' B1 H m (length fl) f e le E0) by (eapply frame_rehomed; [exact LE | exact F | exact (frame_less _ _ _ _ _ _ _ _ _ _ _ _ LE F') | exact GO]). pose proof (frames_less _ _ _ _ _ _ _ _ _ LE FS') as FS1.
      clear HD HD' FS FS' MOVE RET GO. clearbody B1.
      assert (PD: pending L' B1 H m e E0 sg vargs res0 (snd (deliver sg E0 e al0 res0))
                          (fst (deliver sg E0 e al0 res0))).
      { assert (PD: pending L3 B1 H m e E sg vargs res0 (snd (deliver sg E e al0 res0))
                            (fst (deliver sg E e al0 res0))) by (eapply primitive_pending with (L := L1) (L1 := L2); eauto).
        destruct (sig_out sg) eqn:SO; [unfold keep_given, keeper in KG; rewrite SO in KG; inv KG; exact PD | ].
        destruct PD as [P1 P2 P3]. constructor.
        - intros b r IS X. destruct (P1 _ _ IS X) as (h & Y1 & Y2). exists h; split; auto.
          eapply has_moves; [split; eauto | exact Y2].
        - intros h Y AC. apply (P2 _ Y). unfold acquired in *.
          destruct ((handles (own L'))!h) as [[r | | | ] | ] eqn:HH; try discriminate.
          rewrite (keep_given_owners _ _ _ _ _ _ _ _ _ _ KG HH). exact AC.
        - left. unfold deliver. rewrite SO. auto. }
      destruct (deliver sg E0 e al0 res0) as [E1 r]. inv GS. unfold enter; simpl. simpl in PD.
      eapply safe_primitive with (H := H) (optid := optid) (fd := fd) (vargs := vargs) (m := m) (sg := sg) (E := E0); eauto.
      { eapply world_cont; eauto. }
      { eexists; eauto. }
      { eapply primitive_called with (L := L1); eauto. }
      { apply run_to_refl. }
      { simpl. apply inside_first. }
    * inv GS. unfold enter in *; simpl in *. inv G'.
      eapply safe_call with (H := H); eauto.
      { eapply world_cont; eauto. intros; eapply running_cont; eauto. }
      { eapply fetched_values; [exact FT | ]. eapply followed_args; eauto. }
      { constructor; auto. }
  + (* builtin *)
    exfalso. inv G. match goal with X: exec _ _ _ _ _ _ _ _ _ = Pass |- _ =>
      simpl in X; apply guard_pass in X; destruct X; discriminate end.
  + (* return *) apply RET; auto. apply undef_ok.
  + (* return a value *)
    destruct TI as (O & _ & U). simpl in O. apply open_app in O. destruct O as [O1 O2].
    apply RET; auto. eapply cast_value; eauto. eapply fetched_value; [exact FT | ]. eapply eval_value; eauto.
  + (* end of the function *)
    match goal with X: is_call_cont _ |- _ => rewrite <- (call_cont_id _ X) end.
    apply RET; auto. apply undef_ok.
  + (* goto *)
    match goal with X: find_label _ _ _ = _ |- _ => apply find_label_call_cont in X;
      apply MOVE; rewrite X; apply call_cont_idem end.
- (* entering a function *)
  match goal with X: Escape.held _ _ _ _ |- _ => rename X into HD end.
  match goal with X: inv L |- _ => pose proof (IL X) as IL'; clear X end.
  match goal with X: Frames.world _ _ _ _ _ |- _ => rename X into W end.
  match goal with X: Frames.frames _ _ _ _ _ _ _ _ |- _ => rename X into FS end.
  match goal with X: Forall2 _ _ _ |- _ => rename X into VA end.
  match goal with X: is_call_cont _ |- _ => rename X into IC end.
  inv_loose ST. inv GS. simpl learn.
  match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end.
  assert (EN: entered ge B H m (length fl) (hidden_of sp f) H empty_env m).
  { constructor; auto using unchanged_refl.
    - apply W. - apply W.
    - intros id b ty X. unfold empty_env in X. rewrite PTree.gempty in X. discriminate.
    - intros b X. destruct (w_homes _ _ _ _ _ W _ X); auto.
    - apply W. - apply W.
    - intros id b ty x X. unfold empty_env in X. rewrite PTree.gempty in X. discriminate. }
  match goal with X: alloc_variables _ _ _ _ _ _, Y: list_norepet (var_names (fn_vars _)) |- _ =>
    destruct (alloc_entered ge B H m (length fl) (hidden_of sp f) _ _ _ _ _ X Y) with (H := H)
      as (H' & EN'); auto end.
  pose proof (en_old _ _ _ _ _ _ _ _ _ EN') as U.
  unfold stay; simpl. eapply safe_body with (H := H'); eauto.
  + constructor.
    * apply EN'.
    * apply EN'.
    * intros b X. destruct (en_homes _ _ _ _ _ _ _ _ _ EN' _ X) as (V & [Y | (id & ty & Y)]);
        split; auto; [ | left; eapply running_here; eauto].
      destruct (u_valid _ _ _ _ _ _ U _ Y) as (_ & _ & Z). rewrite Z in X.
      destruct (w_homes _ _ _ _ _ W _ X) as (_ & [Q | Q]).
      { left. apply running_below. rewrite call_cont_id; auto. }
      { right. intros x P. apply (Q x). eapply u_perm; eauto. }
    * intros id b X. destruct (w_globals _ _ _ _ _ W _ _ X) as (Y1 & Y2 & Y3).
      destruct (u_valid _ _ _ _ _ _ U _ Y3) as (Z1 & _ & Z2). split; auto. split; auto. congruence.
    * apply EN'.
    * apply EN'.
  + constructor.
    * simpl. eapply params_ok; eauto.
      { clear - VA U. induction VA; constructor; auto. eapply value_moves; eauto using moves_refl. }
      { intros id v X. apply undef_temps in X. subst. apply undef_ok. }
    * intros id b ty X. destruct (en_vars _ _ _ _ _ _ _ _ _ EN' _ _ _ X) as (Y1 & Y2 & Y3).
      split; auto. split; auto. intros b' r P. exfalso; eapply Y3; eauto.
    * intros. eapply en_places; eauto.
  + rewrite call_cont_id by auto. eapply frames_move; eauto using moves_refl.
    intros. eapply en_contents; eauto.
  + eapply held_moves; eauto using fades_refl. apply U. intros; eapply alloc_keeps; eauto.
- (* returning from a function *)
  match goal with X: inv L |- _ => pose proof (IL X) as IL'; clear X end.
  match goal with X: Frames.world _ _ _ _ _ |- _ => rename X into W end.
  match goal with X: Frames.frames _ _ _ _ _ _ _ _ |- _ => rename X into FS end.
  inv_loose ST. inv GS. simpl learn. inv FS. unfold leave; simpl.
  eapply safe_body with (H := H); eauto.
  + eapply world_cont; eauto. intros; eapply running_cont; eauto.
  + apply frame_set; auto.
- (* inside a primitive *)
  match goal with X: inv L |- _ => pose proof (IL X) as IL'; rename X into IL0 end.
  match goal with X: inside _ _ _ _ _ _ |- _ => rename X into IN end.
  match goal with X: run_to _ _ _ _ |- _ => rename X into RUN end.
  match goal with X: Escape.held _ _ _ _ |- _ => rename X into HD end.
  match goal with X: forall b r0, _ -> _ -> ~ droppable _ _ _ _ _ |- _ => rename X into SP end.
  assert (GO: ~ returned (Kcall optid f e le k) s ->
     learn pk sp (s, mk_ghost (Primitive r') fl' al rs, L) (mk_seen B FL) = mk_seen B FL ->
     L' = L -> forall r2 fl2 al2 rs2, g' = mk_ghost (Primitive r2) fl2 al2 rs2 ->
     inside (Kcall optid f e le k) r (Followed E1 :: fl) (call_cont (cont_of s')) r2 fl2 ->
     let S1 := learn pk sp (s, mk_ghost (Primitive r') fl' al rs, L) (mk_seen B FL) in
     safe S1 (filling S1) (s', g', L')).
  { intros NR -> -> * -> IN'. cbn. eapply safe_primitive; eauto. eapply run_to_step; eauto. }
  assert (LL: L' = L) by (unfold ghost_step in GS; simpl in GS; inv GS; auto).
  assert (GG: g' = primitive_step (mk_ghost (Primitive r') fl' al rs) s)
    by (unfold ghost_step in GS; simpl in GS; inv GS; auto).
  clear GS KP FD IL IL'.
  assert (NRS: forall f0 s0 k0 e0 le0 m0, ~ returned (Kcall optid f e le k) (State f0 s0 k0 e0 le0 m0))
    by (intros * (? & ? & X); discriminate).
  assert (NRC: forall f0 s0 k0 e0, ~ returned (Kcall optid f e le k) (Callstate f0 s0 k0 e0))
    by (intros * (? & ? & X); discriminate).
  pose proof ST as ST'. inv_loose ST; try (match goal with X: _ \/ _ |- _ => destruct X; subst end);
  simpl in IN;
  try (eapply GO; [auto | auto | auto | reflexivity | simpl; exact IN]).
  + (* call *)
    eapply GO; [auto | auto | auto | reflexivity | ]. simpl. apply inside_call. exact IN.
  + eapply GO; [auto | auto | auto | reflexivity | ]. simpl. rewrite call_cont_idem. exact IN.
  + eapply GO; [auto | auto | auto | reflexivity | ]. simpl. rewrite call_cont_idem. exact IN.
  + eapply GO; [auto | auto | auto | reflexivity | ]. simpl.
    match goal with X: find_label _ _ _ = _ |- _ => apply find_label_call_cont in X;
      rewrite X, call_cont_idem end. exact IN.
  + (* a return *)
    inv IN.
    * (* from the primitive itself *)
      assert (RP: respects_pointers (tracked B) (private H) (places H) sg vargs m v m0)
        by (match goal with X: honest_function _ _ _ |- _ => eapply X; eauto; exact I end).
      match goal with X: awaits _ _ _ _ _ _ _ _ _ _ _ _ _ |- _ => rename X into AW end.
      cbn [learn current callers resource_of filling].
      destruct FL as [[[id b] nb] | ].
      { (* what the primitive left in a variable *)
        destruct AW as (h & [(n0 & oo & SO & NV) (RO & FR0) (ty & EB) -> (-> & ->) RS FO PRV]).
        assert (TPV: forall b0, target sg vargs b0 -> private H b0) by (intros b0 (n1 & o1 & SO1 & NV1); congruence).
        cbn [set_var pvars update]. rewrite PTree.gss. cbn [resource_of filling].
        match goal with X: inv L |- _ => rename X into IL0 end.
        match goal with X: well_called _ _ _ _ _ _ _ _ |- _ => rename X into WC end.
        match goal with X: run_to _ _ _ _ |- _ => rename X into RT end.
        destruct (FO _ _ _ _ _ _ _ (I: is_call_cont (Kcall optid0 f0 e0 le0 k0)) RT (called_nothing _ _ _ _ _ _ _ _ WC) TPV) as (FM & FV & FN).
        assert (DEAD: forall c r0, B c = Some r0 -> is_live (own L) r0 = true ->
                  ~ in_source (private H) sg vargs m c).
        { intros c r0 X LV IS. eapply SP; eauto. eapply filled_source; eauto. }
        assert (KNB: forall c r0, B c = Some r0 -> (live (own L))!r0 <> None) by (intros; eapply hd_known; eauto).
        destruct (packing_returns sp ge L B H m optid0 f0 e0 le0 k0 E fl fd sg vargs id h b ty n0 v m0)
          as (Y1 & Y2 & Y3 & Y4 & Y5); eauto.
        eapply safe_body with (H := H); eauto. constructor.
        { intros c r0 X. destruct (Y4 _ _ X) as [Z | ->]; [eapply hd_known; eauto | eapply res_known; eauto]. }
        { intros c r0 x k2 q X. destruct (hd_keep _ _ _ _ HD _ _ _ _ _ X) as (V & X1 & X2).
          split; [eapply rp_valid; eauto | ]. split; auto. intros LV. destruct (X2 LV) as (X3 & X4).
          split; [apply Y5; auto | ]. eapply rp_frees; eauto. unfold tracked; congruence. } }
      destruct AW as (res0 & AW). cbn [resource_of filling].
      assert (Y: let B' := learned L r' v B in
        world B' H m0 (Kcall None f0 e0 (set_opttemp optid0 v le0) k0)
        /\ frame_ok L B' H m0 (length fl) f0 e0 (set_opttemp optid0 v le0) (set_opt optid0 r' E1)
        /\ frames L B' H m0 (call_cont k0) fl
        /\ (forall b, Mem.valid_block m b -> B' b = B b)
        /\ (forall b r0, B' b = Some r0 -> B b = Some r0 \/ res L r0 r0))
        by (eapply primitive_returns; eauto).
      destruct Y as (Y1 & Y2 & Y3 & Y4 & Y5).
      eapply safe_body with (H := H); eauto. constructor.
      { intros b r0 X. destruct (Y5 _ _ X); [eapply hd_known; eauto | eapply res_known; eauto]. }
      { intros b r0 x k2 q X. destruct (hd_keep _ _ _ _ HD _ _ _ _ _ X) as (V & X1 & X2).
        split; [eapply rp_valid; eauto | ]. split; auto. intros LV. destruct (X2 LV) as (X3 & X4).
        split; [rewrite <- X3; apply Y4; auto | ]. eapply rp_frees; eauto. unfold tracked; congruence. }
    * match goal with X: inside _ _ _ _ _ _ |- _ => rename X into IN end.
      eapply GO; [ | simpl; destruct FL as [[[]] | ]; reflexivity | auto | reflexivity | exact IN].
      intros (v1 & m1 & X). inv X. pose proof (inside_size _ _ _ _ _ _ IN) as Z.
      simpl in Z. pose proof (csize_call_cont k). lia.
Qed.

End EXECUTIONS.

(** ** The theorems *)

(** [observed pk sp p ms B]: some execution of [p] reaches [ms], and [B] maps the blocks that
  primitives returned as new resources, along that execution, to these resources. It does the same for
  the blocks that functions of [pk] left in the variables that they fill or update. *)

Definition unseen : seen := mk_seen (fun _ => None) None.

Inductive observed (pk: ident -> bool) (sp: spec) (p: program) : mstate -> seen -> Prop :=
  | observed_start: forall s,
      initial_state p s -> observed pk sp p (s, ghost_init, ledger_init) unseen
  | observed_step: forall ms B t ms',
      observed pk sp p ms B -> mstep sp (globalenv p) ms t ms' ->
      observed pk sp p ms' (learn pk sp ms B).

Theorem reachable_observed: forall pk sp p t ms, reachable sp p t ms -> exists B, observed pk sp p ms B.
Proof.
  intros pk sp p t ms (s0 & I & S).
  assert (X: forall ms1 t ms2, star (mstep sp) (globalenv p) ms1 t ms2 ->
             forall B, observed pk sp p ms1 B -> exists B', observed pk sp p ms2 B').
  { induction 1; intros; eauto using observed_step. }
  eapply X; eauto. apply observed_start; auto.
Qed.

(** To follow only resources whose pointers are returned, nothing is needed about functions that fill a variable. *)

Definition returned_only (id: ident) : bool := false.

Lemma returned_only_packs: forall sp p, packs returned_only sp p.
Proof. intros sp p id sg b fd PK. discriminate PK. Qed.

(** [accesses ge s b]: executing the statement of [s] reads or writes the block [b]. *)

Definition values_of (s: statement) : list expr :=
  match s with
  | Sset _ a | Sifthenelse a _ _ | Sswitch a _ | Sreturn (Some a) | Sassign _ a => a :: nil
  | Scall _ a al => a :: al
  | _ => nil
  end.

Inductive accesses (ge: genv) : state -> block -> Prop :=
  | reads: forall f s k e le m a a' b o bf,        (**r while evaluating an expression *)
      In a (values_of s) -> In a' (loaded false a) -> eval_lvalue ge e le m a' b o bf ->
      accesses ge (State f s k e le m) b
  | reads_for_target: forall f a1 a2 k e le m a' b o bf,
      In a' (loaded true a1) -> eval_lvalue ge e le m a' b o bf ->
      accesses ge (State f (Sassign a1 a2) k e le m) b
  | writes: forall f a1 a2 k e le m b o bf,
      eval_lvalue ge e le m a1 b o bf ->
      accesses ge (State f (Sassign a1 a2) k e le m) b
  | copies: forall f a1 a2 k e le m v b o,         (**r a structure *)
      copied (typeof a1) = true -> eval_expr ge e le m a2 v ->
      sem_cast v (typeof a2) (typeof a1) m = Some (Vptr b o) ->
      accesses ge (State f (Sassign a1 a2) k e le m) b.

(** [variable_of k fl b h]: the block [b] is a variable of a running function, and its
  handle is [h]. *)

Inductive variable_of : cont -> list frame -> block -> handle -> Prop :=
  | variable_here: forall optid f e le k E fl id b ty h,
      e!id = Some (b, ty) -> (pvars E)!id = Some h ->
      variable_of (Kcall optid f e le k) (Followed E :: fl) b h
  | variable_below: forall optid f e le k F fl b h,
      variable_of (call_cont k) fl b h ->
      variable_of (Kcall optid f e le k) (F :: fl) b h.

Lemma init_mem_valid: forall (p: program) m b' b,
  Genv.init_mem p = Some m -> ptr_in m b' b -> Mem.valid_block m b.
Proof.
  intros * I (o & ofs & q & n & PE & G).
  apply Genv.initmem_inject in I.
  assert (V: Mem.valid_block m b') by (eapply Mem.perm_valid_block; eauto).
  assert (FI: Mem.flat_inj (Mem.nextblock m) b' = Some (b', 0))
    by (unfold Mem.flat_inj; destruct (plt b' (Mem.nextblock m)); auto; contradiction).
  pose proof (Mem.mi_memval _ _ _ (Mem.mi_inj _ _ _ I) _ _ _ _ FI PE) as X.
  rewrite G in X. inv X. match goal with Y: Val.inject _ _ _ |- _ => inv Y end.
  match goal with Y: Mem.flat_inj _ b = _ |- _ =>
    unfold Mem.flat_inj in Y; destruct (plt b (Mem.nextblock m)); [auto | discriminate] end.
Qed.

(** [later pk sp p ms B ms' B']: execution goes on from [ms] to [ms']. *)

Inductive later (pk: ident -> bool) (sp: spec) (p: program) (ms: mstate) (B: seen) : mstate -> seen -> Prop :=
  | later_refl: later pk sp p ms B ms B
  | later_step: forall ms1 B1 t ms2,
      later pk sp p ms B ms1 B1 -> mstep sp (globalenv p) ms1 t ms2 ->
      later pk sp p ms B ms2 (learn pk sp ms1 B1).

Definition nothing_kept: block -> resource -> Z -> perm_kind -> permission -> Prop :=
  fun _ _ _ _ _ => False.

Section ACCEPTED.

Variables (cl sp: spec) (p: program).
Hypothesis CK: check cl sp p = true.
Hypothesis HN: honest sp p.
Variable pk: ident -> bool.
Hypothesis PK: packs pk sp p.

Lemma observed_safe: forall ms B, observed pk sp p ms B ->
  good max_iterations sp cl p ms /\ safe sp (globalenv p) nothing_kept B (filling B) ms.
Proof.
  unfold check in CK. apply andb_true_iff in CK. destruct CK as [CL CM].
  induction 1.
- inv H. assert (D: (prog_defmap p)!(prog_main p) = Some (Gfun f)).
  { apply Genv.find_def_symbol. exists b; split; auto.
    apply Genv.find_funct_ptr_iff; auto. }
  rewrite D in CM. destruct f as [f | ]; try discriminate.
  unfold check_function in CM. apply passes_pass in CM. split.
  + eapply good_call with (i := false) (C := no_context) (R := fun _ _ => Pass) (lp := nil); eauto.
    exact I. constructor. apply rel_init.
  + eapply safe_call with (H := mk_homes (fun _ => None) (fun _ _ => False)).
    * apply inv_init.
    * constructor.
      { intros b' b0 P. split. eapply init_mem_valid; eauto.
        split. intros (d & id & X); discriminate. intros X. exfalso; apply X; auto. }
      { intros b0 X. exfalso; apply X; auto. }
      { intros b0 X. exfalso; apply X; auto. }
      { intros id b0 X. split; auto. split; auto. eapply Genv.find_symbol_not_fresh; eauto. }
      { intros b' b0 x []. }
      { intros b0 x []. }
    * exact I.
    * constructor.
    * constructor.
    * constructor; [intros; discriminate | intros * []].
- destruct IHobserved as [G SF].
  assert (G': good max_iterations sp cl p ms') by (eapply good_step; eauto).
  split; auto. eapply safe_step; eauto.
Qed.

(** What a followed function sees when it is about to execute a statement. *)

Lemma observed_body: forall f s k e le m E fl al rs L B,
  observed pk sp p (State f s k e le m, mk_ghost (Followed E) fl al rs, L) B ->
  exists H, Frames.world (globalenv p) B H m (Kcall None f e le k)
    /\ Frames.frames sp (globalenv p) L B H m (Kcall None f e le k) (Followed E :: fl)
    /\ tight (prog_comp_env p) sp (hidden_of sp f) e E s.
Proof.
  intros * O. destruct (observed_safe _ _ O) as [G SF]. inv SF.
  exists H. split; auto. split. constructor; auto. eapply good_tight; eauto.
Qed.

(** Nothing escapes: every pointer to a tracked resource, in memory or in a temporary of
  the running function, is in a variable whose handle is one of that resource, or of one that has
  been released. The second case is that of an old copy of a pointer to memory that an update has kept. The first
  checker rejects any use of such a copy. *)

Theorem nothing_escapes: forall f s k e le m E fl al rs L B b r,
  observed pk sp p (State f s k e le m, mk_ghost (Followed E) fl al rs, L) B ->
  B b = Some r ->
  (forall b', ptr_in m b' b ->
     exists h, variable_of (Kcall None f e le k) (Followed E :: fl) b' h /\ has L h r)
  /\ (forall id o, le!id = Some (Vptr b o) -> exists h, (ptemps E)!id = Some h /\ has L h r).
Proof.
  intros * O X. destruct (observed_body _ _ _ _ _ _ _ _ _ _ _ _ O) as (H & W & F & _). split.
- intros b' P.
  assert (PV: private H b').
  { destruct (w_memory _ _ _ _ _ W _ _ P) as (_ & _ & Y). apply Y. unfold tracked; congruence. }
  destruct PV as (d & id & PV).
  destruct (w_homes _ _ _ _ _ W b') as (_ & R). congruence.
  destruct R as [R | R].
  + clear O W PV. induction F; inv R.
    * match goal with Y: Frames.frame_ok _ _ _ _ _ _ _ _ _ _ _ |- _ => rename Y into FO end.
      match goal with Y: _!_ = Some (b', _) |- _ => pose proof Y as EB;
        apply (f_vars _ _ _ _ _ _ _ _ _ _ _ FO) in Y; destruct Y as (_ & _ & Y);
        destruct (Y _ _ P X) as (h & Z1 & Z2) end.
      exists h; split; auto. eapply variable_here; eauto.
    * destruct IHF as (h & Z1 & Z2); auto. exists h; split; auto. apply variable_below; auto.
  + exfalso. destruct P as (x & ofs & q & n & PE & _). apply (R x).
    eapply Mem.perm_max, Mem.perm_implies; eauto. constructor.
- intros id o Y. inv F. match goal with Z: Frames.frame_ok _ _ _ _ _ _ _ _ _ _ _ |- _ =>
    destruct (f_temps _ _ _ _ _ _ _ _ _ _ _ Z _ _ Y _ _ eq_refl) as (_ & _ & Q) end. auto.
Qed.

(** Nothing is released behind the monitor's back: while a resource is live in the ledger,
  its block keeps every permission that it had when the program's own code first saw it, or
  at any time since. So a primitive cannot release a resource unless its signature says so. *)

Theorem live_not_released: forall f s k e le m E fl al rs L B f' s' k' e' le' m' E' fl' al' rs' L' B' b r,
  let ms := (State f s k e le m, mk_ghost (Followed E) fl al rs, L) in
  let ms' := (State f' s' k' e' le' m', mk_ghost (Followed E') fl' al' rs', L') in
  observed pk sp p ms B -> later pk sp p ms B ms' B' ->
  B b = Some r -> is_live (own L') r = true ->
  forall x kd q, Mem.perm m b x kd q -> Mem.perm m' b x kd q.
Proof.
  intros * O LT X LV x kd q PE.
  set (Keep := fun b0 r0 x0 k0 q0 => B b0 = Some r0 /\ Mem.perm m b0 x0 k0 q0).
  assert (Y: good max_iterations sp cl p ms' /\ safe sp (globalenv p) Keep B' (filling B') ms').
  { clear LV. induction LT.
    - destruct (observed_safe _ _ O) as [G SF]. split; auto. unfold ms in *. inv SF.
      match goal with Z: held _ _ _ _ |- _ => destruct Z as [K1 _] end.
      eapply safe_body with (H := H); eauto. constructor; auto.
      intros b0 r0 x0 k0 q0 [Z1 Z2]. split; eauto. eapply Mem.perm_valid_block; eauto.
    - destruct IHLT as [G SF].
      assert (G': good max_iterations sp cl p ms2).
      { eapply good_step; eauto. unfold check in CK. apply andb_true_iff in CK. apply CK. }
      split; auto. eapply safe_step; eauto. }
  destruct Y as [_ SF]. unfold ms' in SF. inv SF.
  match goal with Z: held _ _ _ _ |- _ => destruct Z as [_ K2] end.
  destruct (K2 b r x kd q) as (_ & _ & Z); [split; auto | apply Z; auto].
Qed.

(** The resources used by a statement are live. *)

Lemma uses_live: forall E l L u L' q h r,
  use_places E l L = Ok (u, L') -> In q l -> lookup E q = Some h -> has L h r ->
  is_live (own L) r = true /\ res L h r.
Proof.
  intros * U I LK R.
  assert (LV: forall r', res L h r' -> is_live (own L) r' = true).
  { intros. eapply use_all_live; eauto. rewrite <- LK. apply in_map; auto. }
  destruct R as [R | (r' & R & _ & D)]; [auto | ]. rewrite (LV _ R) in D. discriminate.
Qed.

(** No statement of a followed function accesses the memory of a released resource. *)

Theorem no_access_after_release: forall f s k e le m E fl al rs L B b r,
  observed pk sp p (State f s k e le m, mk_ghost (Followed E) fl al rs, L) B ->
  accesses (globalenv p) (State f s k e le m) b ->
  B b = Some r ->
  is_live (own L) r = true.
Proof.
  intros * O AC X.
  destruct (observed_body _ _ _ _ _ _ _ _ _ _ _ _ O) as (H & W & FS & TI).
  destruct (observed_safe _ _ O) as [G _].
  inv FS. match goal with Z: Frames.frame_ok _ _ _ _ _ _ _ _ _ _ _ |- _ => rename Z into F end.
  set (g := mk_ghost (Followed E) fl al rs) in *.
  assert (NB: exists g' L', ghost_step (globalenv p) sp g (State f s k e le m) L = Ok (g', L')).
  { destruct (ghost_step (globalenv p) sp g (State f s k e le m) L) as [[g' L'] | v] eqn:GS; eauto.
    exfalso. eapply good_no_violation; eauto. }
  destruct NB as (g' & L' & GS). unfold ghost_step in GS; simpl in GS.
  assert (T: tracked B b) by (unfold tracked; congruence).
  (* an access through an expression goes through one of its [uses] *)
  assert (LD: forall lv a a' o bf, open (hidden_of sp f) (derefs (number_place (globalenv p)) a) -> regular a = true ->
     In a' (loaded lv a) -> eval_lvalue (globalenv p) e le m a' b o bf ->
     exists q h, In q (uses lv a) /\ lookup E q = Some h /\ has L h r).
  { intros lv a a' o bf OP RG I EV.
    destruct (loads_seen (globalenv p) e le m (tracked B) (private H) (hidden_of sp f)
                (w_memory _ _ _ _ _ W) (temps_public sp _ _ _ _ _ _ _ _ _ _ F)
                (vars_private sp _ _ _ _ _ _ _ _ _ _ _ W F) (globals_public _ _ _ _ _ W) (places_numbers sp _ _ _ _ _ _ _ _ _ _ _ W F)
                a lv OP RG _ _ _ _ I EV T) as (q & Q1 & Q2).
    destruct (holds_handle sp _ _ _ _ _ _ _ _ _ _ F _ _ _ Q2 X) as (h & Q3 & Q4). eauto 6. }
  destruct TI as (OP & RG & TS).
  assert (AT: forall a o bf, open (hidden_of sp f) (derefs (number_place (globalenv p)) a) -> regular a = true ->
     eval_lvalue (globalenv p) e le m a b o bf ->
     exists q h, In q (accessed a) /\ lookup E q = Some h /\ has L h r).
  { intros a o bf OP' RG' EV.
    destruct (access_seen (globalenv p) e le m (tracked B) (private H) (hidden_of sp f)
                (w_memory _ _ _ _ _ W) (temps_public sp _ _ _ _ _ _ _ _ _ _ F)
                (vars_private sp _ _ _ _ _ _ _ _ _ _ _ W F) (globals_public _ _ _ _ _ W) (places_numbers sp _ _ _ _ _ _ _ _ _ _ _ W F)
                a _ _ _ EV OP' RG' T) as (q & Q1 & Q2).
    destruct (holds_handle sp _ _ _ _ _ _ _ _ _ _ F _ _ _ Q2 X) as (h & Q3 & Q4). eauto 6. }
  assert (USE: forall l (c: M ghost), bind (use_places E l) (fun _ => c) L = Ok (g', L') ->
     (exists q h, In q l /\ lookup E q = Some h /\ has L h r) -> is_live (own L) r = true).
  { intros l c BD (q & h & Q1 & Q2 & Q3). unfold bind in BD.
    destruct (use_places E l L) as [[u L1] | ] eqn:U; [ | discriminate].
    eapply uses_live; eauto. }
  inv AC.
- (* reading *)
  match goal with Y1: In _ (values_of _), Y2: In _ (loaded _ _), Y3: eval_lvalue _ _ _ _ _ _ _ _ |- _ =>
    rename Y1 into IA, Y2 into IL, Y3 into EV end.
  destruct s; simpl in IA; try contradiction; simpl in OP, RG.
  + destruct IA as [<- | []]. apply open_app in OP. destruct OP as [_ OP].
    apply open_app in OP. destruct OP as [OP _]. rewrite !andb_true_iff in RG.
    destruct (LD false _ _ _ _ OP (proj1 (proj2 RG)) IL EV) as (q & h & Q1 & Q2 & Q3).
    eapply USE; [exact GS | ]. exists q, h. rewrite !in_app_iff. auto.
  + destruct IA as [<- | []]. apply open_app in OP. destruct OP as [OP _].
    rewrite !andb_true_iff in RG.
    destruct (LD false _ _ _ _ OP (proj1 RG) IL EV) as (q & h & Q1 & Q2 & Q3).
    eapply USE; [exact GS | eauto].
  + apply open_app in OP. destruct OP as [OP1 OP]. apply open_app in OP. destruct OP as [OP2 _].
    apply andb_true_iff in RG. destruct RG as [RG1 RG2].
    eapply USE; [exact GS | ]. destruct IA as [<- | IA].
    * destruct (LD false _ _ _ _ OP1 RG1 IL EV) as (q & h & Q1 & Q2 & Q3).
      exists q, h. rewrite in_app_iff. auto.
    * rewrite forallb_forall in RG2.
      destruct (LD false _ _ _ _ (open_flat_map _ _ _ OP2 _ IA) (RG2 _ IA) IL EV)
        as (q & h & Q1 & Q2 & Q3).
      exists q, h. rewrite in_app_iff, in_flat_map. eauto 8.
  + destruct IA as [<- | []]. rewrite !andb_true_iff in RG.
    destruct (LD false _ _ _ _ OP (proj1 RG) IL EV) as (q & h & Q1 & Q2 & Q3).
    eapply USE; [exact GS | ]. exists q, h. rewrite in_app_iff. auto.
  + destruct o0; simpl in IA; [ | contradiction]. destruct IA as [<- | []].
    apply open_app in OP. destruct OP as [OP _]. simpl in RG. rewrite !andb_true_iff in RG.
    destruct (LD false _ _ _ _ OP (proj1 RG) IL EV) as (q & h & Q1 & Q2 & Q3).
    eapply USE; [exact GS | eauto].
  + destruct IA as [<- | []]. rewrite !andb_true_iff in RG.
    destruct (LD false _ _ _ _ OP (proj1 RG) IL EV) as (q & h & Q1 & Q2 & Q3).
    eapply USE; [exact GS | eauto].
- (* reading to find where to write *)
  simpl in OP, RG. apply open_app in OP. destruct OP as [OP _]. rewrite !andb_true_iff in RG.
  match goal with Y2: In _ (loaded _ _), Y3: eval_lvalue _ _ _ _ _ _ _ _ |- _ =>
    destruct (LD true _ _ _ _ OP (proj1 RG) Y2 Y3) as (q & h & Q1 & Q2 & Q3) end.
  eapply USE; [exact GS | ]. exists q, h. rewrite !in_app_iff. auto.
- (* writing *)
  simpl in OP, RG. apply open_app in OP. destruct OP as [OP _]. rewrite !andb_true_iff in RG.
  match goal with Y3: eval_lvalue _ _ _ _ _ _ _ _ |- _ =>
    destruct (AT _ _ _ OP (proj1 RG) Y3) as (q & h & Q1 & Q2 & Q3) end.
  eapply USE; [exact GS | ]. exists q, h. rewrite !in_app_iff. auto.
- (* copying a structure *)
  destruct TS as (_ & _ & CB & _).
  match goal with Y1: copied _ = true, Y2: eval_expr _ _ _ _ _ _, Y3: sem_cast _ _ _ _ = _ |- _ =>
    rename Y1 into CP, Y2 into EV, Y3 into CV end.
  pose proof (cast_copied _ _ _ _ _ CV CP) as NL. apply cast_ptr in CV.
  simpl in OP. apply open_app in OP. destruct OP as [_ OP]. apply open_app in OP. destruct OP as [OP _].
  destruct (proj1 (origin sp (globalenv p) L B H m _ _ f e le E W F) _ _ EV OP _ _ CV) as (RO & _ & BA).
  destruct (var_base a2) as [q | ] eqn:VB.
  + exfalso. destruct (BA NL _ VB) as (id & _ & [(ty & Y) | (_ & Y & _)]); [ | contradiction].
    apply (vars_private sp (globalenv p) L B H m _ _ f e le E W F) in Y. tauto.
  + destruct (RO T) as (q & Q1 & Q2).
    destruct (holds_handle sp _ _ _ _ _ _ _ _ _ _ F _ _ _ Q2 X) as (h & Q3 & Q4).
    eapply USE; [exact GS | ]. exists q, h. split; auto. rewrite !in_app_iff.
    unfold copied_from, by_address. rewrite CP, VB. simpl. auto.
Qed.

End ACCEPTED.
