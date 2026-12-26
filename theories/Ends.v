(** * Functions that do not return

  [exit] and [abort] end the program. No signature can say that, and for CompCert's semantics they are functions without a body
  that return like any other. So the checker would go on after them:

<<
    if (failed) { free(p); exit(1); }                  if (failed) { free(p); exit(1); for (;;); }
    free(p);                               becomes     free(p);
>>

  [ended p] is [p] with an endless loop after each call of such a function by its name. The checker knows that nothing comes after
  the loop.

  That these functions do not return is an assumption. It is part of the runs that the theorem [ended_covers] is about: they have
  no step from inside of one of them. It says that each such run of [p] is a run of [ended p], through the same memory. *)

From Stdlib Require Import String.
From compcert Require Import Coqlib Maps AST Integers Values Memory Globalenvs Events.
From compcert Require Import Smallstep Linking Ctypes Cop Clight.
From Verown Require Import Loose Bodies Plain Once.
Local Open Scope list_scope.

(** From the C standard, POSIX and [<assert.h>] of the GNU C library. *)

Definition is_ender := is_named ("exit" :: "abort" :: "_Exit" :: "_exit" :: "quick_exit" :: "__assert_fail" :: nil)%string.

(** ** The program with loops *)

Definition forever : statement := Sloop Sskip Sskip.

(** [x] is the name of one of these functions. If a local variable has such a name somewhere, nothing is replaced. *)

Definition names_ender (t: PTree.t (globdef fundef type)) (x: ident) : bool :=
  match t!x with Some (Gfun fd) => is_ender fd | _ => false end.

Definition no_variables (defs: defs_t) : bool :=
  let t := PTree_Properties.of_list defs in
  forallb (fun d => match snd d with
    | Gfun (Internal f) => forallb (fun x => negb (names_ender t x)) (var_names (fn_vars f))
    | _ => true end) defs.

Definition enders_of (defs: defs_t) : ident -> bool :=
  let t := PTree_Properties.of_list defs in
  let ok := no_variables defs in
  fun x => ok && names_ender t x.

Section REPLACE.

Variable ends: ident -> bool.

Definition ends_call (a: expr) : bool :=
  match a with Evar x (Tfunction _ _ _) => ends x | _ => false end.

Fixpoint end_stmt (s: statement) : statement :=
  match s with
  | Scall _ a _ => if ends_call a then Ssequence s forever else s
  | Ssequence s1 s2 => Ssequence (end_stmt s1) (end_stmt s2)
  | Sifthenelse a s1 s2 => Sifthenelse a (end_stmt s1) (end_stmt s2)
  | Sloop s1 s2 => Sloop (end_stmt s1) (end_stmt s2)
  | Sswitch a sl => Sswitch a (end_cases sl)
  | Slabel l s => Slabel l (end_stmt s)
  | _ => s
  end
with end_cases (sl: labeled_statements) : labeled_statements :=
  match sl with LSnil => LSnil | LScons n s sl => LScons n (end_stmt s) (end_cases sl) end.

Definition end_function (f: function) : function :=
  {| fn_return := fn_return f; fn_callconv := fn_callconv f; fn_params := fn_params f;
     fn_vars := fn_vars f; fn_temps := fn_temps f; fn_body := end_stmt (fn_body f) |}.

Definition end_fundef (fd: fundef) : fundef :=
  match fd with Internal f => Internal (end_function f) | External _ _ _ _ => fd end.

Fixpoint end_cont (k: cont) : cont :=
  match k with
  | Kstop => Kstop
  | Kseq s k => Kseq (end_stmt s) (end_cont k)
  | Kloop1 s1 s2 k => Kloop1 (end_stmt s1) (end_stmt s2) (end_cont k)
  | Kloop2 s1 s2 k => Kloop2 (end_stmt s1) (end_stmt s2) (end_cont k)
  | Kswitch k => Kswitch (end_cont k)
  | Kcall o f e le k => Kcall o (end_function f) e le (end_cont k)
  end.

Definition end_state (s: state) : state :=
  match s with
  | State f s k e le m => State (end_function f) (end_stmt s) (end_cont k) e le m
  | Callstate fd vl k m => Callstate (end_fundef fd) vl (end_cont k) m
  | Returnstate v k m => Returnstate v (end_cont k) m
  end.

Definition end_mark (x: mark) : mark := mk_mark (m_buf x) (m_res x) (end_cont (m_next x)) (m_temps x).
Definition end_marks (J: marks) : marks := map (map end_mark) J.

(** Which of them [s] calls. For the messages of the tool. *)

Fixpoint enders_called (s: statement) : list ident :=
  match s with
  | Scall _ (Evar x (Tfunction _ _ _)) _ => if ends x then x :: nil else nil
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => enders_called s1 ++ enders_called s2
  | Sswitch _ sl => enders_called_in sl
  | Slabel _ s => enders_called s
  | _ => nil
  end
with enders_called_in (sl: labeled_statements) : list ident :=
  match sl with LSnil => nil | LScons _ s sl => enders_called s ++ enders_called_in sl end.

End REPLACE.

Definition ended_defs (defs: defs_t) : defs_t := map (transform_program_globdef (end_fundef (enders_of defs))) defs.

Definition ended (p: program) : program :=
  {| prog_defs := ended_defs (prog_defs p);
     prog_public := prog_public p; prog_main := prog_main p; prog_types := prog_types p;
     prog_comp_env := prog_comp_env p; prog_comp_env_eq := prog_comp_env_eq p |}.

(** The functions that are assumed not to return. *)

Definition stopping (defs: defs_t) : list ident :=
  flat_map (fun d => match snd d with Gfun (Internal f) => enders_called (enders_of defs) (fn_body f) | _ => nil end) defs.

(** ** The runs that are covered *)

Definition at_ender (s: state) : bool := match s with Callstate fd _ _ _ => is_ender fd | _ => false end.

Definition ending_step (names: list external_function) (ge: genv) (a: state * marks) (t: trace) (b: state * marks) : Prop :=
  jump_step names ge a t b /\ at_ender (fst a) = false.

(** The states have the same memory and variables. At the end, in a function that does not return, the caller would go on with the
  loop. *)

Definition reaches (ends: ident -> bool) (s c: state) : Prop :=
  c = end_state ends s
  \/ exists fd vl o f e le k m, is_ender fd = true /\ s = Callstate fd vl (Kcall o f e le k) m
       /\ c = Callstate fd vl (Kcall o (end_function ends f) e le (Kseq forever (end_cont ends k))) m.

(** ** The proof *)

Section ENDS.

Variable p: program.
Variable names: list external_function.

Local Notation ge := (globalenv p).
Local Notation tge := (globalenv (ended p)).
Local Notation ends := (enders_of (prog_defs p)).
Local Notation fn := (end_function ends).
Local Notation fdef := (end_fundef ends).
Local Notation stm := (end_stmt ends).
Local Notation con := (end_cont ends).

Lemma progmatch: match_program (fun _ f tf => tf = fdef f) eq (program_of_program p) (program_of_program (ended p)).
Proof. exact (match_transform_program fdef (program_of_program p)). Qed.

Lemma same_symbols: forall x, Genv.find_symbol tge x = Genv.find_symbol ge x.
Proof. exact (Genv.find_symbol_transf progmatch). Qed.

Definition same_eval := keep_eval ge tge eq_refl same_symbols.
Definition same_evals := keep_evals ge tge eq_refl same_symbols.
Definition same_alloc := keep_alloc ge tge eq_refl.
Definition same_assign := keep_assign ge tge eq_refl.

Lemma same_type: forall fd, type_of_fundef (fdef fd) = type_of_fundef fd.
Proof. destruct fd; reflexivity. Qed.

Lemma same_received: forall fd tys vl, received (fdef fd) tys vl = received fd tys vl.
Proof. destruct fd; reflexivity. Qed.

Lemma same_named: forall l fd, is_named l (fdef fd) = is_named l fd.
Proof. destruct fd; reflexivity. Qed.

Lemma same_in: forall fd, is_in names (fdef fd) = is_in names fd.
Proof. destruct fd; reflexivity. Qed.

(** No variable has the name of one of these functions. *)

Definition free_of (e: env) : Prop := forall x, ends x = true -> e!x = None.

Definition fine_body (fd: fundef) : Prop :=
  match fd with Internal f => forall x, ends x = true -> ~ In x (var_names (fn_vars f)) | _ => True end.

Fixpoint fine_cont (k: cont) : Prop :=
  match k with
  | Kstop => True
  | Kseq _ k | Kloop1 _ _ k | Kloop2 _ _ k | Kswitch k => fine_cont k
  | Kcall _ _ e _ k => free_of e /\ fine_cont k
  end.

Definition fine (s: state) : Prop :=
  match s with
  | State _ _ k e _ _ => free_of e /\ fine_cont k
  | Callstate fd _ k _ => fine_body fd /\ fine_cont k
  | Returnstate _ k _ => fine_cont k
  end.

Definition fine_marks (J: marks) : Prop := Forall (Forall (fun x => fine_cont (m_next x))) J.

Lemma defined_fine: forall x fd, In (x, Gfun fd) (prog_defs p) -> fine_body fd.
Proof.
  intros x [f | ] I; simpl; auto. intros y E J. unfold enders_of in E. apply andb_true_iff in E. destruct E as [N E].
  unfold no_variables in N. cbv zeta in N. rewrite forallb_forall in N. specialize (N _ I). simpl in N.
  rewrite forallb_forall in N. specialize (N _ J). rewrite E in N. discriminate.
Qed.

Lemma fine_call: forall k, fine_cont k -> fine_cont (call_cont k).
Proof. induction k; simpl; auto. Qed.

Lemma fine_label: forall l s k s' k', find_label l s k = Some (s', k') -> fine_cont k -> fine_cont k'
with fine_label_cases: forall l sl k s' k', find_label_ls l sl k = Some (s', k') -> fine_cont k -> fine_cont k'.
Proof.
- intros l. induction s; intros k s' k' F Q; simpl in F; try discriminate.
  + destruct (find_label l s1 _) as [[] | ] eqn:Y; [inv F; eapply IHs1 | eapply IHs2]; eauto.
  + destruct (find_label l s1 _) as [[] | ] eqn:Y; [inv F; eapply IHs1 | eapply IHs2]; eauto.
  + destruct (find_label l s1 _) as [[] | ] eqn:Y; [inv F; eapply IHs1 | eapply IHs2]; eauto.
  + eapply fine_label_cases; eauto.
  + destruct (ident_eq l l0); [inv F; auto | eauto].
- intros l. induction sl; intros k s' k' F Q; simpl in F; try discriminate.
  destruct (find_label l s _) as [[] | ] eqn:Y; [inv F; eapply fine_label | eapply IHsl]; eauto.
Qed.

Lemma end_call: forall k, call_cont (con k) = con (call_cont k).
Proof. induction k; simpl; auto. Qed.

Lemma end_is_call: forall k, is_call_cont k -> is_call_cont (con k).
Proof. destruct k; simpl; auto. Qed.

Lemma end_seq: forall sl, stm (seq_of_labeled_statement sl) = seq_of_labeled_statement (end_cases ends sl).
Proof. induction sl; simpl; congruence. Qed.

Lemma end_select: forall n sl, end_cases ends (select_switch n sl) = select_switch n (end_cases ends sl).
Proof.
  intros n sl. unfold select_switch.
  assert (D: end_cases ends (select_switch_default sl) = select_switch_default (end_cases ends sl)).
  { induction sl as [ | [k | ] s sl IH]; simpl; auto. }
  assert (C: select_switch_case n (end_cases ends sl) = option_map (end_cases ends) (select_switch_case n sl)).
  { clear D. induction sl as [ | [k | ] s sl IH]; [reflexivity | | exact IH]. cbn. destruct (zeq k n); [reflexivity | exact IH]. }
  rewrite C. destruct (select_switch_case n sl); simpl; auto.
Qed.

Definition moved (y: option (statement * cont)) : option (statement * cont) :=
  match y with Some (s, k) => Some (stm s, con k) | None => None end.

Lemma end_label: forall l s k, find_label l (stm s) (con k) = moved (find_label l s k)
with end_label_cases: forall l sl k, find_label_ls l (end_cases ends sl) (con k) = moved (find_label_ls l sl k).
Proof.
- intros l. induction s; intros k; simpl; auto.
  + destruct (ends_call ends e); reflexivity.
  + pose proof (IHs1 (Kseq s2 k)) as Y. cbn [end_cont] in Y. rewrite Y. clear Y.
    destruct (find_label l s1 _) as [[] | ]; simpl; auto.
  + rewrite IHs1. destruct (find_label l s1 _) as [[] | ]; simpl; auto.
  + pose proof (IHs1 (Kloop1 s1 s2 k)) as Y. cbn [end_cont] in Y. rewrite Y. clear Y.
    destruct (find_label l s1 _) as [[] | ]; simpl; auto. exact (IHs2 (Kloop2 s1 s2 k)).
  + exact (end_label_cases l l0 (Kswitch k)).
  + destruct (ident_eq l l0); auto.
- intros l. induction sl; intros k; simpl; auto.
  rewrite <- end_seq. pose proof (end_label l s (Kseq (seq_of_labeled_statement sl) k)) as Y.
  cbn [end_cont] in Y. rewrite Y. clear Y. destruct (find_label l s _) as [[] | ]; simpl; auto.
Qed.

(** A call that gets a loop reaches one of these functions. *)

Lemma ender_reached: forall a e le m vf fd, ends_call ends a = true -> free_of e ->
  Clight.eval_expr ge e le m a vf -> Genv.find_funct ge vf = Some fd -> is_ender fd = true.
Proof.
  intros * E FR EV FF. destruct a as [ | | | | x ty | | | | | | | | | ]; try discriminate. destruct ty; try discriminate. simpl in E.
  pose proof (name_found p _ _ _ _ _ _ _ _ _ (FR _ E) EV FF) as D. unfold Plain.facts_in, Plain.facts_of in D. cbn [definitions] in D.
  unfold enders_of in E. apply andb_true_iff in E. destruct E as [_ E]. unfold names_ender in E. rewrite D in E. exact E.
Qed.

Lemma ender_other: forall fd, is_ender fd = true -> is_setjmp fd = false /\ is_longjmp fd = false /\ fdef fd = fd.
Proof.
  destruct fd as [f | ef tys ty cc]; [discriminate | ]. intros E. repeat split; auto;
  unfold is_ender, is_setjmp, is_longjmp, is_named in *; destruct ef; auto; apply proj_sumbool_true in E;
  destruct (in_dec _ _ _) as [J | J]; auto; exfalso; simpl in E, J; intuition (subst; discriminate).
Qed.

(** ** Steps *)

Local Notation steps := (star (jump_step names) tge).
Local Notation st := (end_state ends).
Local Notation js := (end_marks ends).

(** One step that is a step of the semantics. *)

Lemma one: forall s t s' J, full_step tge (st s) t (st s') -> proper t -> by_name names (st s) (st s') -> at_longjmp s = false ->
  track (st s) (st s') (js J) = js (track s s' J) -> steps (st s, js J) t (st s', js (track s s' J)).
Proof.
  intros * F P B L T. apply star_one. rewrite <- T. apply jump_own; [split; auto | ].
  destruct s; auto. simpl in *. unfold is_longjmp. rewrite same_named. exact L.
Qed.

Lemma track_marks: forall s s' J, fine s -> fine_marks J -> fine_marks (track s s' J).
Proof.
  intros s s' J F M. destruct s as [f s k e le m | fd vl k m | v k m]; destruct s' as [f' s' k' e' le' m' | fd' vl' k' m' | v' k' m']; auto.
- destruct s; auto.
- destruct s; auto. simpl. destruct (is_setjmp fd'); auto. destruct J; auto. inv M. constructor; auto. constructor; auto. apply F.
- destruct s; destruct J; simpl; auto; inv M; auto.
- constructor; auto.
Qed.

Lemma lands_same: forall vb k J m mk f e le J' m', lands ge vb k J m mk f e le J' m' ->
  lands tge vb (con k) (js J) m (end_mark ends mk) (fn f) e le (js J') m'.
Proof.
  induction 1.
- simpl. rewrite map_app. simpl. apply lands_here; auto. intros x I. apply in_map_iff in I. destruct I as (y & <- & I). simpl. auto.
- simpl. eapply lands_below; [ | exact H0 | rewrite end_call; exact IHlands].
  intros x I. apply in_map_iff in I. destruct I as (y & <- & I). simpl. auto.
Qed.

Lemma lands_fine: forall vb k J m mk f e le J' m', lands ge vb k J m mk f e le J' m' -> fine_cont k -> fine_marks J ->
  free_of e /\ fine_cont (m_next mk) /\ fine_marks J'.
Proof.
  induction 1; simpl; intros [A B] M.
- split; [exact A | split; [ | exact M]]. inv M. apply Forall_app in H3. destruct H3 as [_ X]. inv X. auto.
- inv M. apply IHlands; auto using fine_call.
Qed.

Lemma step_fine: forall s t s', full_step ge s t s' -> fine s -> fine s'.
Proof.
  intros s t s' ST. inv_full ST; intros G; simpl in G; repeat match goal with Y: _ /\ _ |- _ => destruct Y end;
  simpl; auto using fine_call.
- split; auto. destruct (Genv.find_funct_inversion _ _ H2) as (y & J). exact (defined_fine _ _ J).
- split; auto. eapply fine_label; eauto using fine_call.
- inv H. split; auto. intros y E. destruct (e!y) as [v | ] eqn:V; auto. exfalso. apply (H0 y E).
  match goal with A: alloc_variables _ _ _ _ _ _ |- _ => pose proof (alloc_names _ _ _ _ _ _ A y) as Z end.
  destruct (in_dec ident_eq y (var_names (fn_vars f))) as [I | N]; auto. exfalso.
  assert (W: e!y = None) by (apply Z; auto using PTree.gempty). congruence.
Qed.

Theorem ended_step: forall s J t s' J', ending_step names ge (s, J) t (s', J') -> fine s -> fine_marks J ->
  fine s' /\ fine_marks J' /\ exists c, steps (st s, js J) t (c, js J') /\ reaches ends s' c.
Proof.
  intros s J t s' J' [ST AE] G M. inv ST.
- match goal with X: own_step _ _ _ _ _ |- _ => destruct X as (ST & PR & BN) end.
  split; [eapply step_fine; eauto | split; [apply track_marks; auto | ]].
  match goal with X: at_longjmp _ = false |- _ => rename X into LJ end. cbn [fst] in AE.
  inv_full ST; simpl in G; repeat match goal with Y: _ /\ _ |- _ => destruct Y end.
  1: { eexists; split; [ | left; reflexivity]. apply one; auto. simpl. apply step2_full.
       econstructor; try (apply same_eval; eassumption); [eassumption | apply same_assign; eassumption]. }
  1: { eexists; split; [ | left; reflexivity]. apply one; auto. simpl. apply step2_full. constructor. apply same_eval; auto. }
  1: { (* a call *)
    match goal with X: Genv.find_funct _ ?vf = Some _, Y: type_of_fundef _ = _ |- _ =>
      pose proof (Genv.find_funct_transf progmatch _ X) as FF; pose proof Y as TY; rewrite <- same_type in TY end.
    assert (C: full_step tge (State (fn f) (Scall optid a al) (con k) e le m) E0
                 (st (Callstate fd (received fd tyargs vl) (Kcall optid f e le k) m))).
    { cbn [end_state end_cont]. rewrite <- (same_received fd).
      eapply full_call; [eassumption | apply same_eval; eassumption | apply same_evals; eassumption | exact FF | exact TY | assumption]. }
    destruct (ends_call ends a) eqn:EC.
    - assert (E: is_ender fd = true) by (eapply ender_reached; eauto). destruct (ender_other _ E) as (NS & NL & SF).
      rewrite SF in *.
      exists (Callstate fd (received fd tyargs vl) (Kcall optid (fn f) e le (Kseq forever (con k))) m). split; [ | right; do 8 eexists; split; [exact E | split; reflexivity]].
      cbn [end_state end_stmt track]. rewrite EC, NS.
      eapply star_two with (t1 := E0) (t2 := E0); [ | | reflexivity].
      + apply (jump_own names tge _ E0 (State (fn f) (Scall optid a al) (Kseq forever (con k)) e le m)); [ | reflexivity].
        split; [apply step2_full; constructor | split; [constructor | exact I]].
      + pose proof (jump_own names tge (State (fn f) (Scall optid a al) (Kseq forever (con k)) e le m) E0
          (Callstate fd (received fd tyargs vl) (Kcall optid (fn f) e le (Kseq forever (con k))) m) (js J)) as X.
        cbn [track] in X. rewrite NS in X. apply X; [ | reflexivity].
        split; [ | split; [constructor | exact BN]].
        eapply full_call; [eassumption | apply same_eval; eassumption | apply same_evals; eassumption | exact FF | exact TY | assumption].
    - eexists; split; [ | left; reflexivity].
      assert (ES: st (State f (Scall optid a al) k e le m) = State (fn f) (Scall optid a al) (con k) e le m)
        by (cbn [end_state end_stmt]; rewrite EC; reflexivity).
      apply one; auto; rewrite ES; [exact C | | ].
      + simpl in *. rewrite same_in. exact BN.
      + simpl. unfold is_setjmp. rewrite same_named. destruct (is_named _ fd); auto. destruct J; reflexivity. }
  all: eexists; (split; [ | left; reflexivity]); apply one; auto; try (destruct J; reflexivity);
    try (match goal with Y: _ \/ _ |- by_name _ _ _ => destruct Y; subst; exact I | Y: _ \/ _ |- track _ _ _ = _ => destruct Y; subst; reflexivity end);
    apply step2_full; cbn [end_state end_stmt end_cont].
  + econstructor; [apply same_evals; eassumption | eapply external_call_symbols_preserved; [exact (Genv.senv_transf progmatch) | eassumption]].
  + constructor.
  + constructor.
  + constructor.
  + constructor.
  + replace (stm (if b then s1 else s2)) with (if b then stm s1 else stm s2) by (destruct b; reflexivity).
    econstructor; [apply same_eval; eassumption | assumption].
  + constructor.
  + match goal with Y: _ \/ _ |- _ => destruct Y; subst end; (apply step_skip_or_continue_loop1; auto).
  + apply step_break_loop1.
  + apply step_skip_loop2.
  + apply step_break_loop2.
  + rewrite <- end_call. constructor. assumption.
  + rewrite <- end_call. econstructor; [apply same_eval; eassumption | eassumption | assumption].
  + apply step_skip_call; [apply end_is_call; auto | assumption].
  + rewrite end_seq, end_select. econstructor; [apply same_eval; eassumption | assumption].
  + match goal with Y: _ \/ _ |- _ => destruct Y; subst end; (apply step_skip_break_switch; auto).
  + apply step_continue_switch.
  + constructor.
  + constructor. rewrite end_call. cbn [fn_body end_function]. rewrite end_label.
    match goal with X: find_label _ _ _ = _ |- _ => rewrite X end. reflexivity.
  + apply step_internal_function. match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end. constructor; auto. apply same_alloc; auto.
  + apply step_external_function. eapply external_call_symbols_preserved; [exact (Genv.senv_transf progmatch) | eassumption].
  + constructor.
- (* a jump *) destruct G as [_ G].
  match goal with X: lands _ _ _ _ _ _ _ _ _ _ _ |- _ => destruct (lands_fine _ _ _ _ _ _ _ _ _ _ X G M) as (A & B & C); apply lands_same in X end.
  split; [split; auto | split; [exact C | ]]. eexists; split; [ | left; reflexivity]. apply star_one.
  cbn [end_state end_stmt]. replace (fdef fd) with fd by (destruct fd; [discriminate | reflexivity]).
  eapply (jump_back names tge fd vb n (con k) (js J) m (end_mark ends mk)); eassumption.
Qed.

(** ** Each run *)

Lemma ended_star: forall a t b, star (ending_step names) ge a t b -> fine (fst a) -> fine_marks (snd a) ->
  exists c, steps (st (fst a), js (snd a)) t (c, js (snd b)) /\ reaches ends (fst b) c.
Proof.
  induction 1; intros G M; [eexists; split; [apply star_refl | left; reflexivity] | ]. subst t.
  destruct s1 as [s1 J1], s2 as [s2 J2]. cbn [fst snd] in *.
  destruct (ended_step _ _ _ _ _ H G M) as (G2 & M2 & c & A & R).
  destruct R as [-> | R].
- destruct (IHstar G2 M2) as (c2 & B & R2). exists c2. split; auto. eapply star_trans; eauto.
- (* there is no next step *) destruct R as (fd & vl & o & f & e & le & k & m & E & -> & ->).
  assert (X: t2 = E0 /\ s3 = (Callstate fd vl (Kcall o f e le k) m, J2)).
  { inv H0; auto. match goal with Y: ending_step _ _ _ _ _ |- _ => destruct Y as [_ Y]; simpl in Y; congruence end. }
  destruct X as [-> ->]. rewrite E0_right. eexists; split; [exact A | right; exists fd, vl, o, f, e, le, k, m; auto].
Qed.

Theorem ended_covers: forall s0 t s J, initial_state p s0 -> star (ending_step names) ge (s0, nil) t (s, J) ->
  initial_state (ended p) (st s0) /\ exists c, steps (st s0, nil) t (c, js J) /\ reaches ends s c.
Proof.
  intros * I0 R. inv I0. split.
- simpl. apply initial_state_intro with (b := b).
  + exact (Genv.init_mem_transf progmatch H).
  + change (Genv.find_symbol tge (prog_main p) = Some b). rewrite same_symbols. exact H0.
  + exact (Genv.find_funct_ptr_transf progmatch _ H1).
  + rewrite same_type. exact H2.
- apply (ended_star _ _ _ R); [ | constructor]. split; [ | exact I].
  destruct (Genv.find_funct_ptr_inversion _ _ H1) as (y & J1). exact (defined_fine _ _ J1).
Qed.

End ENDS.
