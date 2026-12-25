(** * Copies of [va_list]s

  CompCert turns [va_copy(b, a)] into a statement that copies 24 bytes of memory, with the builtin [EF_memcpy 24 4]. The
  checker does not know such statements. But it knows calls of functions without a body, and [clightgen] declares
  [__builtin_va_copy] in every file, which nothing calls. [copied p] is [p] with calls of this function instead, and it says that
  the function does what the statement did. So [va_copy] needs a signature, as [va_start] does.

  Only copies between two [va_list]s are replaced: for the checker, a signature of [__builtin_va_copy] says nothing about other memory.

  The theorem [copied_covers] says that every run of [p] is a run of [copied p], through the same memory. *)

From Stdlib Require Import String.
From compcert Require Import Coqlib Maps AST Integers Values Memory Globalenvs Events.
From compcert Require Import Smallstep Linking Ctypes Cop Clight Clightdefs.
From Verown Require Import Loose Provenance Bodies Plain.
Local Open Scope list_scope.

Definition two_pointers : list type := Tpointer Tvoid noattr :: Tpointer Tvoid noattr :: nil.

Definition copy_name : external_function :=
  EF_builtin "__builtin_va_copy"%string (mksignature (AST.Xptr :: AST.Xptr :: nil) AST.Xvoid cc_default).

Definition copy_bytes : external_function := EF_memcpy 24 4.

(** The function [__builtin_va_copy], as [clightgen] declares it. *)

Definition is_copier (fd: fundef) : bool :=
  match fd with
  | External ef tys ty cc =>
      proj_sumbool (external_function_eq ef copy_name) && proj_sumbool (type_eq (Tfunction tys ty cc) (Tfunction two_pointers Tvoid cc_default))
  | Internal _ => false
  end.

(** No statement calls it by name. *)

Fixpoint silent (t: PTree.t (globdef fundef type)) (s: statement) : bool :=
  match s with
  | Scall _ (Evar x (Tfunction _ _ _)) _ => match t!x with Some (Gfun fd) => negb (is_copier fd) | _ => true end
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => silent t s1 && silent t s2
  | Sswitch _ sl => silent_cases t sl
  | Slabel _ s => silent t s
  | _ => true
  end
with silent_cases (t: PTree.t (globdef fundef type)) (sl: labeled_statements) : bool :=
  match sl with LSnil => true | LScons _ s sl => silent t s && silent_cases t sl end.

(** The name of the function, if the program has it and never calls it. *)

Definition copier (defs: defs_t) : option ident :=
  let t := PTree_Properties.of_list defs in
  match find (fun d => match snd d with Gfun fd => is_copier fd | _ => false end) defs with
  | Some (x, _) =>
      match t!x with
      | Some (Gfun fd) =>
          if is_copier fd && forallb (fun d => match snd d with Gfun (Internal f) => silent t (fn_body f) | _ => true end) defs
          then Some x else None
      | _ => None
      end
  | None => None
  end.

(** ** The program with calls *)

Definition is_list (a: expr) : bool :=
  proj_sumbool (type_eq (typeof a) (Tarray (Tlong Unsigned noattr) 3 noattr))
  || proj_sumbool (type_eq (typeof a) (Tpointer (Tlong Unsigned noattr) noattr)).

Section REPLACE.

Variable x: ident.

Definition copy_builtin (vs: list ident) (o: option ident) (ef: external_function) (tys: list type) (al: list expr) : statement :=
  match o with
  | None =>
      if proj_sumbool (external_function_eq ef copy_bytes) && proj_sumbool (list_eq_dec type_eq tys two_pointers)
         && forallb is_list al && negb (proj_sumbool (in_dec ident_eq x vs))
      then Scall None (Evar x (Tfunction two_pointers Tvoid cc_default)) al
      else Sbuiltin o ef tys al
  | Some _ => Sbuiltin o ef tys al
  end.

Fixpoint copy_stmt (vs: list ident) (s: statement) : statement :=
  match s with
  | Sbuiltin o ef tys al => copy_builtin vs o ef tys al
  | Ssequence s1 s2 => Ssequence (copy_stmt vs s1) (copy_stmt vs s2)
  | Sifthenelse a s1 s2 => Sifthenelse a (copy_stmt vs s1) (copy_stmt vs s2)
  | Sloop s1 s2 => Sloop (copy_stmt vs s1) (copy_stmt vs s2)
  | Sswitch a sl => Sswitch a (copy_cases vs sl)
  | Slabel l s => Slabel l (copy_stmt vs s)
  | _ => s
  end
with copy_cases (vs: list ident) (sl: labeled_statements) : labeled_statements :=
  match sl with LSnil => LSnil | LScons n s sl => LScons n (copy_stmt vs s) (copy_cases vs sl) end.

Definition copy_function (f: function) : function :=
  {| fn_return := fn_return f; fn_callconv := fn_callconv f; fn_params := fn_params f;
     fn_vars := fn_vars f; fn_temps := fn_temps f; fn_body := copy_stmt (var_names (fn_vars f)) (fn_body f) |}.

Definition copy_fundef (fd: fundef) : fundef :=
  match fd with
  | Internal f => Internal (copy_function f)
  | External _ tys ty cc => if is_copier fd then External copy_bytes tys ty cc else fd
  end.

Fixpoint copy_cont (vs: list ident) (k: cont) : cont :=
  match k with
  | Kstop => Kstop
  | Kseq s k => Kseq (copy_stmt vs s) (copy_cont vs k)
  | Kloop1 s1 s2 k => Kloop1 (copy_stmt vs s1) (copy_stmt vs s2) (copy_cont vs k)
  | Kloop2 s1 s2 k => Kloop2 (copy_stmt vs s1) (copy_stmt vs s2) (copy_cont vs k)
  | Kswitch k => Kswitch (copy_cont vs k)
  | Kcall o f e le k => Kcall o (copy_function f) e le (copy_cont (var_names (fn_vars f)) k)
  end.

End REPLACE.

Definition copied_defs (defs: defs_t) : defs_t :=
  match copier defs with Some x => map (transform_program_globdef (copy_fundef x)) defs | None => defs end.

Definition copied (p: program) : program :=
  {| prog_defs := copied_defs (prog_defs p);
     prog_public := prog_public p; prog_main := prog_main p; prog_types := prog_types p;
     prog_comp_env := prog_comp_env p; prog_comp_env_eq := prog_comp_env_eq p |}.

(** The memory and the variables stay the same. *)

Definition copy_state (o: option ident) (s: state) : state :=
  match o with
  | None => s
  | Some x =>
      match s with
      | State f s k e le m => let vs := var_names (fn_vars f) in State (copy_function x f) (copy_stmt x vs s) (copy_cont x vs k) e le m
      | Callstate fd vl k m => Callstate (copy_fundef x fd) vl (copy_cont x nil k) m
      | Returnstate v k m => Returnstate v (copy_cont x nil k) m
      end
  end.

(** In the original program, [__builtin_va_copy] is one more function that is only called by name. *)

Definition also_named (p: program) : list external_function :=
  match copier (prog_defs p) with Some _ => copy_name :: nil | None => nil end.

(** ** The proof *)

Lemma is_copier_true: forall fd, is_copier fd = true -> fd = External copy_name two_pointers Tvoid cc_default.
Proof.
  destruct fd as [f | ef tys ty cc]; simpl; [discriminate | ]. intros C. apply andb_true_iff in C. destruct C as [A B].
  apply proj_sumbool_true in A. apply proj_sumbool_true in B. congruence.
Qed.

Lemma silent_call: forall t y fd o tys ty cc al, t!y = Some (Gfun fd) ->
  silent t (Scall o (Evar y (Tfunction tys ty cc)) al) = true -> is_copier fd = false.
Proof. intros * D S. simpl in S. rewrite D in S. destruct (is_copier fd); [discriminate | reflexivity]. Qed.

Lemma copier_some: forall defs x, copier defs = Some x -> let t := PTree_Properties.of_list defs in
  (exists fd, t!x = Some (Gfun fd) /\ is_copier fd = true)
  /\ forall y f, In (y, Gfun (Internal f)) defs -> silent t (fn_body f) = true.
Proof.
  intros defs x C. cbv zeta. unfold copier in C. cbv zeta in C.
  destruct (find _ _) as [[y d] | ]; [ | discriminate].
  destruct ((PTree_Properties.of_list defs)!y) as [[fd | ] | ] eqn:D; try discriminate.
  match type of C with (if ?b then _ else _) = _ => destruct b eqn:B end; [ | discriminate]. inv C.
  apply andb_true_iff in B. destruct B as [B1 B2].
  split; [eauto | ]. intros z f I. rewrite forallb_forall in B2. exact (B2 _ I).
Qed.

Section COPIES.

Variable p: program.
Variable x: ident.
Hypothesis X: copier (prog_defs p) = Some x.
Variable names: list external_function.

Local Notation ge := (globalenv p).
Local Notation tge := (globalenv (copied p)).
Local Notation t := (PTree_Properties.of_list (prog_defs p)).
Local Notation fn := (copy_function x).
Local Notation fdef := (copy_fundef x).

Lemma progmatch: match_program (fun _ f tf => tf = fdef f) eq (program_of_program p) (program_of_program (copied p)).
Proof.
  replace (program_of_program (copied p)) with (transform_program fdef (program_of_program p)).
  - apply match_transform_program.
  - unfold copied, copied_defs, transform_program, program_of_program. cbn. rewrite X. reflexivity.
Qed.

Lemma same_symbols: forall y, Genv.find_symbol tge y = Genv.find_symbol ge y.
Proof. exact (Genv.find_symbol_transf progmatch). Qed.

Definition same_eval := keep_eval ge tge eq_refl same_symbols.
Definition same_evals := keep_evals ge tge eq_refl same_symbols.
Definition same_alloc := keep_alloc ge tge eq_refl.
Definition same_assign := keep_assign ge tge eq_refl.

Lemma same_type: forall fd, type_of_fundef (fdef fd) = type_of_fundef fd.
Proof. destruct fd as [f | ef tys ty cc]; [reflexivity | ]. unfold copy_fundef. destruct (is_copier _); reflexivity. Qed.

Lemma facts: (exists fd, t!x = Some (Gfun fd) /\ is_copier fd = true)
  /\ forall y f, In (y, Gfun (Internal f)) (prog_defs p) -> silent t (fn_body f) = true.
Proof.
  exact (copier_some _ _ X).
Qed.

Fixpoint quiet (k: cont) : Prop :=
  match k with
  | Kstop => True
  | Kseq s k => silent t s = true /\ quiet k
  | Kloop1 s1 s2 k | Kloop2 s1 s2 k => silent t s1 = true /\ silent t s2 = true /\ quiet k
  | Kswitch k => quiet k
  | Kcall _ f e _ k => declared f e /\ silent t (fn_body f) = true /\ quiet k
  end.

Definition fine (s: state) : Prop :=
  match s with
  | State f s k e _ _ => declared f e /\ silent t (fn_body f) = true /\ silent t s = true /\ quiet k
  | Callstate fd _ k _ => is_call_cont k /\ quiet k /\ is_copier fd = false
      /\ match fd with Internal f => silent t (fn_body f) = true | _ => True end
  | Returnstate _ k _ => is_call_cont k /\ quiet k
  end.

Lemma quiet_call: forall k, quiet k -> quiet (call_cont k).
Proof. induction k; simpl; tauto. Qed.

Lemma quiet_seq: forall sl, silent_cases t sl = true -> silent t (seq_of_labeled_statement sl) = true.
Proof. induction sl; simpl; auto. rewrite !andb_true_iff. tauto. Qed.

Lemma quiet_select: forall n sl, silent_cases t sl = true -> silent_cases t (select_switch n sl) = true.
Proof.
  intros n sl S. unfold select_switch.
  assert (D: silent_cases t (select_switch_default sl) = true).
  { induction sl as [ | [k | ] s sl IH]; auto. cbn in S. apply andb_true_iff in S. exact (IH (proj2 S)). }
  assert (C: forall c, select_switch_case n sl = Some c -> silent_cases t c = true).
  { clear D. induction sl as [ | [k | ] s sl IH]; intros c E; [discriminate | | ];
      pose proof S as S'; cbn in S'; apply andb_true_iff in S'; cbn in E.
    - destruct (zeq k n); [inv E; exact S | exact (IH (proj2 S') _ E)].
    - exact (IH (proj2 S') _ E). }
  destruct (select_switch_case n sl); auto.
Qed.

Lemma quiet_label: forall l s k s' k', find_label l s k = Some (s', k') -> silent t s = true -> quiet k ->
  silent t s' = true /\ quiet k'
with quiet_label_cases: forall l sl k s' k', find_label_ls l sl k = Some (s', k') -> silent_cases t sl = true -> quiet k ->
  silent t s' = true /\ quiet k'.
Proof.
- intros l. induction s; intros k s' k' F S Q; simpl in F; try discriminate; simpl in S; try (apply andb_true_iff in S; destruct S).
  + destruct (find_label l s1 _) as [[] | ] eqn:Y; [inv F; eapply IHs1 | eapply IHs2]; eauto. simpl; auto.
  + destruct (find_label l s1 _) as [[] | ] eqn:Y; [inv F; eapply IHs1 | eapply IHs2]; eauto.
  + destruct (find_label l s1 _) as [[] | ] eqn:Y; [inv F; eapply IHs1 | eapply IHs2]; eauto; simpl; auto.
  + eapply quiet_label_cases; eauto.
  + destruct (ident_eq l l0); [inv F; auto | eauto].
- intros l. induction sl; intros k s' k' F S Q; simpl in F; try discriminate. simpl in S. apply andb_true_iff in S. destruct S.
  destruct (find_label l s _) as [[] | ] eqn:Y; [inv F; eapply quiet_label | eapply IHsl]; eauto.
  simpl. auto using quiet_seq.
Qed.

Lemma call_copy: forall k vs vs', copy_cont x vs (call_cont k) = copy_cont x vs' (call_cont k).
Proof. induction k; simpl; auto. Qed.

Lemma copy_call: forall k vs, call_cont (copy_cont x vs k) = copy_cont x vs (call_cont k).
Proof. induction k; simpl; auto. Qed.

Lemma copy_is_call: forall k vs, is_call_cont k -> is_call_cont (copy_cont x vs k).
Proof. destruct k; simpl; auto. Qed.

Lemma copy_only_call: forall k vs vs', is_call_cont k -> copy_cont x vs k = copy_cont x vs' k.
Proof. destruct k; simpl; tauto. Qed.

Lemma copy_seq: forall vs sl, copy_stmt x vs (seq_of_labeled_statement sl) = seq_of_labeled_statement (copy_cases x vs sl).
Proof. induction sl; simpl; congruence. Qed.

Lemma copy_select: forall vs n sl, copy_cases x vs (select_switch n sl) = select_switch n (copy_cases x vs sl).
Proof.
  intros vs n sl. unfold select_switch.
  assert (D: copy_cases x vs (select_switch_default sl) = select_switch_default (copy_cases x vs sl)).
  { induction sl as [ | [k | ] s sl IH]; simpl; auto. }
  assert (C: select_switch_case n (copy_cases x vs sl) = option_map (copy_cases x vs) (select_switch_case n sl)).
  { clear D. induction sl as [ | [k | ] s sl IH]; [reflexivity | | exact IH]. cbn. destruct (zeq k n); [reflexivity | exact IH]. }
  rewrite C. destruct (select_switch_case n sl); simpl; auto.
Qed.

Definition moved (vs: list ident) (y: option (statement * cont)) : option (statement * cont) :=
  match y with Some (s, k) => Some (copy_stmt x vs s, copy_cont x vs k) | None => None end.

Lemma copy_label: forall vs l s k, find_label l (copy_stmt x vs s) (copy_cont x vs k) = moved vs (find_label l s k)
with copy_label_cases: forall vs l sl k,
  find_label_ls l (copy_cases x vs sl) (copy_cont x vs k) = moved vs (find_label_ls l sl k).
Proof.
- intros vs l. induction s; intros k; simpl; auto.
  + unfold copy_builtin. destruct o; [reflexivity | ]. match goal with |- context [if ?b then _ else _] => destruct b end; reflexivity.
  + pose proof (IHs1 (Kseq s2 k)) as Y. cbn [copy_cont] in Y. rewrite Y. clear Y.
    destruct (find_label l s1 _) as [[] | ]; simpl; auto.
  + rewrite IHs1. destruct (find_label l s1 _) as [[] | ]; simpl; auto.
  + pose proof (IHs1 (Kloop1 s1 s2 k)) as Y. cbn [copy_cont] in Y. rewrite Y. clear Y.
    destruct (find_label l s1 _) as [[] | ]; simpl; auto. exact (IHs2 (Kloop2 s1 s2 k)).
  + exact (copy_label_cases vs l l0 (Kswitch k)).
  + destruct (ident_eq l l0); auto.
- intros vs l. induction sl; intros k; simpl; auto.
  rewrite <- copy_seq. pose proof (copy_label vs l s (Kseq (seq_of_labeled_statement sl) k)) as Y.
  cbn [copy_cont] in Y. rewrite Y. clear Y. destruct (find_label l s _) as [[] | ]; simpl; auto.
Qed.

Local Notation steps := (star (usual_step names) tge).

Lemma one: forall c t c', step2 tge c t c' -> proper t -> by_name names c c' -> steps c t c'.
Proof. intros. apply star_one. left. split; [apply step2_full; assumption | auto]. Qed.

Lemma one_full: forall c t c', full_step tge c t c' -> proper t -> by_name names c c' -> steps c t c'.
Proof. intros. apply star_one. left. split; auto. Qed.

Lemma same_received: forall fd tys vl, received (fdef fd) tys vl = received fd tys vl.
Proof. destruct fd; [reflexivity | ]. unfold copy_fundef. destruct (is_copier _); reflexivity. Qed.

(** The function that the new calls reach. *)

Lemma copier_found: exists b, Genv.find_symbol tge x = Some b
  /\ Genv.find_funct tge (Vptr b Ptrofs.zero) = Some (External copy_bytes two_pointers Tvoid cc_default).
Proof.
  destruct facts as [(fd & D & C) _]. apply is_copier_true in C. subst fd.
  change ((prog_defmap (program_of_program p))!x = Some (Gfun (External copy_name two_pointers Tvoid cc_default))) in D.
  apply Genv.find_def_symbol in D. destruct D as (b & A & B). exists b. split; [rewrite same_symbols; exact A | ].
  apply Genv.find_funct_ptr_iff in B. exact (Genv.find_funct_transf progmatch (Vptr b Ptrofs.zero) B).
Qed.

Lemma copy_step: forall f o ef tys al k e le m vl tr v m', declared f e ->
  Clight.eval_exprlist ge e le m al tys vl -> external_call ef ge vl m tr v m' -> proper tr ->
  steps (State (fn f) (copy_builtin x (var_names (fn_vars f)) o ef tys al) k e le m) tr
    (State (fn f) Sskip k e (set_opttemp o v le) m').
Proof.
  intros * D EV EC PR. apply same_evals in EV.
  assert (EC': external_call ef tge vl m tr v m')
    by (eapply external_call_symbols_preserved; [exact (Genv.senv_transf progmatch) | eassumption]).
  assert (SAME: steps (State (fn f) (Sbuiltin o ef tys al) k e le m) tr (State (fn f) Sskip k e (set_opttemp o v le) m')).
  { apply one; [econstructor; eassumption | assumption | exact I]. }
  unfold copy_builtin. destruct o; [exact SAME | ]. match goal with |- context [if ?b then _ else _] => destruct b eqn:C end; [ | exact SAME]. clear SAME.
  rewrite !andb_true_iff in C. destruct C as [[[A B] _] N].
  apply proj_sumbool_true in A. apply proj_sumbool_true in B. subst ef tys.
  assert (N': e!x = None). { apply D. destruct (in_dec ident_eq x (var_names (fn_vars f))); [discriminate | assumption]. }
  destruct copier_found as (b & S & F).
  eapply star_left with (t1 := E0) (t2 := tr); [ | | reflexivity].
  { left. split; [ | split; [constructor | ]].
    - apply step2_full. eapply step_call; [reflexivity | | exact EV | exact F | reflexivity].
      eapply Clight.eval_Elvalue; [apply eval_Evar_global; eassumption | apply deref_loc_reference; reflexivity].
    - simpl. intros _. do 4 eexists. split; [reflexivity | exact N']. }
  eapply star_two; [ | | symmetry; apply E0_right].
  - left. split; [apply step2_full, step_external_function; exact EC' | split; [assumption | exact I]].
  - left. split; [apply step2_full, step_returnstate | split; [constructor | exact I]].
Qed.

Lemma fewer: forall s s', by_name (copy_name :: names) s s' -> by_name names s s'.
Proof.
  unfold by_name; intros s s' B. destruct s; auto. destruct s; auto. destruct s'; auto.
  intros I. apply B. destruct fd; simpl in *; [discriminate | ].
  destruct (external_function_eq _ _); [reflexivity | ]. destruct (in_dec _ _ _); [reflexivity | discriminate].
Qed.

(** The original program does not reach the function. *)

Lemma not_reached: forall f o a al k e le m vf fd vl k' m', silent t (Scall o a al) = true ->
  Clight.eval_expr ge e le m a vf -> Genv.find_funct ge vf = Some fd ->
  by_name (copy_name :: names) (State f (Scall o a al) k e le m) (Callstate fd vl k' m') -> is_copier fd = false.
Proof.
  intros * S EV FF B. destruct (is_copier fd) eqn:C; auto. exfalso. pose proof C as C'. apply is_copier_true in C'. simpl in B.
  destruct B as (y & tys & ty & cc & -> & N).
  { subst fd. simpl. destruct (external_function_eq copy_name copy_name); [reflexivity | congruence]. }
  pose proof (name_found p _ _ _ _ _ _ _ _ _ N EV FF) as D. unfold facts_in, facts_of in D. cbn [definitions] in D.
  pose proof (silent_call _ _ _ _ _ _ _ _ D S). congruence.
Qed.

Theorem copied_step: forall s tr s', own_step (copy_name :: names) ge s tr s' -> fine s ->
  fine s' /\ steps (copy_state (Some x) s) tr (copy_state (Some x) s').
Proof.
  intros s tr s' (ST & PR & BN). inv_full ST; intros G; cbn [fine silent] in G;
  repeat match goal with Y: _ /\ _ |- _ => destruct Y end;
  repeat match goal with Y: _ && _ = true |- _ => apply andb_true_iff in Y; destruct Y end;
  cbn [copy_state copy_stmt copy_cont].
- split; [simpl; auto | ]. apply one; [ | assumption | exact I].
  econstructor; try (apply same_eval; eassumption); [eassumption | apply same_assign; eassumption].
- split; [simpl; auto | ]. apply one; [ | assumption | exact I]. constructor. apply same_eval; auto.
- (* a call *) assert (NR: is_copier fd = false) by (eapply not_reached; eauto).
  split.
  + simpl. repeat (split; auto). destruct fd as [f1 | ]; auto.
    destruct (Genv.find_funct_inversion _ _ H2) as (y & J). eapply (proj2 facts); exact J.
  + rewrite <- (same_received fd). apply one_full; [ | assumption | ].
    * eapply full_call; [eassumption | apply same_eval; eassumption | apply same_evals; eassumption
        | apply (Genv.find_funct_transf progmatch); eassumption | rewrite same_type; eassumption | assumption].
    * apply fewer in BN. simpl in *. replace (is_in names (fdef fd)) with (is_in names fd); [exact BN | ].
      destruct fd; [reflexivity | ]. unfold copy_fundef. rewrite NR. reflexivity.
- (* a builtin *) split; [simpl; auto | ]. eapply copy_step; eauto.
- split; [simpl; auto | ]. apply one; [constructor | assumption | exact I].
- simpl in *. split; [tauto | ]. apply one; [constructor | assumption | exact I].
- simpl in *. split; [tauto | ]. apply one; [constructor | assumption | exact I].
- simpl in *. split; [tauto | ]. apply one; [constructor | assumption | exact I].
- split; [destruct b; simpl; auto | ].
  replace (copy_stmt x (var_names (fn_vars f)) (if b then s1 else s2))
    with (if b then copy_stmt x (var_names (fn_vars f)) s1 else copy_stmt x (var_names (fn_vars f)) s2) by (destruct b; reflexivity).
  apply one; [ | assumption | exact I]. econstructor; [apply same_eval; eassumption | assumption].
- split; [simpl; auto 6 | ]. apply one; [constructor | assumption | exact I].
- simpl in *. split; [tauto | ]. match goal with Y: _ \/ _ |- _ => destruct Y; subst end;
    (apply one; [apply step_skip_or_continue_loop1; auto | assumption | exact I]).
- simpl in *. split; [tauto | ]. apply one; [apply step_break_loop1 | assumption | exact I].
- simpl in *. rewrite andb_true_iff. split; [tauto | ]. apply one; [apply step_skip_loop2 | assumption | exact I].
- simpl in *. split; [tauto | ]. apply one; [apply step_break_loop2 | assumption | exact I].
- split; [split; [apply ends_in_call | apply quiet_call; auto] | ].
  rewrite (call_copy k nil (var_names (fn_vars f))), <- copy_call. apply one; [ | assumption | exact I]. constructor. exact H.
- split; [split; [apply ends_in_call | apply quiet_call; auto] | ].
  rewrite (call_copy k nil (var_names (fn_vars f))), <- copy_call. apply one; [ | assumption | exact I].
  econstructor; [apply same_eval; eassumption | eassumption | exact H1].
- split; [simpl; auto | ]. rewrite (copy_only_call k nil (var_names (fn_vars f))) by assumption.
  apply one; [ | assumption | exact I]. apply step_skip_call; [apply copy_is_call; auto | exact H0].
- split; [simpl; auto 6 using quiet_seq, quiet_select | ]. rewrite copy_seq, copy_select.
  apply one; [ | assumption | exact I]. econstructor; [apply same_eval; eassumption | assumption].
- simpl in *. split; [tauto | ]. match goal with Y: _ \/ _ |- _ => destruct Y; subst end;
    (apply one; [apply step_skip_break_switch; auto | assumption | exact I]).
- simpl in *. split; [tauto | ]. apply one; [apply step_continue_switch | assumption | exact I].
- split; [simpl; auto | ]. apply one; [constructor | assumption | exact I].
- assert (Q: silent t s'0 = true /\ quiet k') by (eapply quiet_label; eauto using quiet_call).
  destruct Q. split; [simpl; auto | ]. apply one; [ | assumption | exact I].
  constructor. rewrite copy_call. cbn [fn_body copy_function]. rewrite copy_label, H. reflexivity.
- inv H. split.
  + simpl. split; [ | auto]. intros y. match goal with A: alloc_variables _ _ _ _ _ _ |- _ => rewrite (alloc_names _ _ _ _ _ _ A y) end.
    split; [tauto | auto].
  + rewrite (copy_only_call k (var_names (fn_vars f)) nil) by assumption. apply one; [ | assumption | exact I].
    apply step_internal_function. constructor; auto. apply same_alloc; auto.
- split; [simpl; auto | ]. unfold copy_fundef. rewrite H2. apply one; [ | assumption | exact I].
  apply step_external_function. eapply external_call_symbols_preserved; [exact (Genv.senv_transf progmatch) | eassumption].
- simpl in *. split; [tauto | ]. apply one; [constructor | assumption | exact I].
Qed.

Lemma copied_choice: forall s s', chooses s s' -> fine s ->
  fine s' /\ steps (copy_state (Some x) s) E0 (copy_state (Some x) s').
Proof.
  intros * C G. inv C; cbn [fine silent maybe] in G.
- repeat match goal with Y: _ /\ _ |- _ => destruct Y end.
  match goal with Y: _ && _ = true |- _ => apply andb_true_iff in Y; destruct Y end.
  split; [destruct b; simpl; auto | ]. cbn [copy_state copy_stmt maybe].
  replace (copy_stmt x (var_names (fn_vars f)) (if b then s1 else s2))
    with (if b then copy_stmt x (var_names (fn_vars f)) s1 else copy_stmt x (var_names (fn_vars f)) s2) by (destruct b; reflexivity).
  apply star_one. right. split; [reflexivity | apply choose_branch].
- split; [exact G | ]. apply star_one. right. split; [reflexivity | apply choose_number].
Qed.

Lemma copied_star: forall s tr s', star (usual_step (copy_name :: names)) ge s tr s' -> fine s ->
  steps (copy_state (Some x) s) tr (copy_state (Some x) s').
Proof.
  induction 1; intros G; [apply star_refl | ].
  assert (Y: fine s2 /\ steps (copy_state (Some x) s1) t1 (copy_state (Some x) s2)).
  { destruct H as [H | [-> H]]; [exact (copied_step _ _ _ H G) | exact (copied_choice _ _ H G)]. }
  destruct Y as [G' A]. eapply star_trans; eauto.
Qed.

Lemma copied_start: forall s, initial_state p s -> fine s /\ initial_state (copied p) (copy_state (Some x) s).
Proof.
  intros s I0. inv I0. split.
  - simpl. repeat split; auto.
    + destruct (is_copier f) eqn:C; auto. apply is_copier_true in C. subst f. discriminate.
    + destruct f; auto. destruct (Genv.find_funct_ptr_inversion _ _ H1) as (y & J). eapply (proj2 facts); exact J.
  - apply initial_state_intro with (b := b).
    + exact (Genv.init_mem_transf progmatch H).
    + change (Genv.find_symbol tge (prog_main p) = Some b). rewrite same_symbols. exact H0.
    + exact (Genv.find_funct_ptr_transf progmatch _ H1).
    + rewrite same_type. exact H2.
Qed.

End COPIES.

(** ** Each run *)

Theorem copied_covers: forall p names s0 tr s, initial_state p s0 ->
  star (usual_step (also_named p ++ names)) (globalenv p) s0 tr s ->
  let st := copy_state (copier (prog_defs p)) in
  initial_state (copied p) (st s0) /\ star (usual_step names) (globalenv (copied p)) (st s0) tr (st s).
Proof.
  intros p names s0 tr s I R. cbv zeta. unfold also_named in R. destruct (copier (prog_defs p)) as [x | ] eqn:X.
- destruct (copied_start p x X _ I) as [G I']. split; auto. eapply copied_star; eauto.
- assert (E: copied p = p).
  { unfold copied, copied_defs. rewrite X. destruct p; reflexivity. }
  rewrite E. simpl. auto.
Qed.
