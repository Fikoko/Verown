(** * Functions that do not return

  [exit] and [abort] end the program. No signature can say that, and for CompCert's semantics they are functions without a body
  that return like any other. So the checker would go on after them:

<<
    if (failed) { free(p); exit(1); }                  if (failed) { free(p); exit(1); for (;;); }
    free(p);                               becomes     free(p);
>>

  [ended p] is [p] with an endless loop after each call of such a function by its name. The checker knows that nothing comes after
  the loop.

  Functions of the program that never return, such as [static void die(void) { puts("failed"); exit(1); }], get a loop as well. For
  these, nothing is assumed: see [never_returns].

  That [exit] and the others do not return is an assumption. It is part of the runs that the theorem [ended_covers] is about: they have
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

(** *** Functions with a body

  A function of the program does not return either, if every way through its body ends in a call of such a function, or in a
  loop without an end. This is not assumed, but follows from the body.

  How a statement can end: normally, with [break], with [continue], or by returning from the function. All of these may be [true]
  without need. *)

Record ways : Type := mk_ways { goes_on: bool; breaks: bool; continues: bool; returns: bool }.

Definition only_on : ways := mk_ways true false false false.
Definition no_way : ways := mk_ways false false false false.

Definition in_order (a b: ways) : ways :=
  mk_ways (goes_on a && goes_on b) (breaks a || goes_on a && breaks b) (continues a || goes_on a && continues b)
          (returns a || goes_on a && returns b).

Definition either (a b: ways) : ways :=
  mk_ways (goes_on a || goes_on b) (breaks a || breaks b) (continues a || continues b) (returns a || returns b).

Definition around (a b: ways) : ways :=
  let second := goes_on a || continues a in
  mk_ways (breaks a || second && breaks b) false false (returns a || second && returns b).

Fixpoint has_default (sl: labeled_statements) : bool :=
  match sl with LSnil => false | LScons None _ _ => true | LScons (Some _) _ sl => has_default sl end.

Section WAYS.

Variable ends: ident -> bool.

Definition ends_call (a: expr) : bool :=
  match a with Evar x (Tfunction _ _ _) => ends x | _ => false end.

(** For the cases of a [switch]: from the first one on, and from any of them on. *)

Fixpoint ways_of (s: statement) : ways :=
  match s with
  | Scall _ a _ => if ends_call a then no_way else only_on
  | Ssequence s1 s2 => in_order (ways_of s1) (ways_of s2)
  | Sifthenelse _ s1 s2 => either (ways_of s1) (ways_of s2)
  | Sloop s1 s2 => around (ways_of s1) (ways_of s2)
  | Sbreak => mk_ways false true false false
  | Scontinue => mk_ways false false true false
  | Sreturn _ | Sgoto _ => mk_ways false false false true
  | Sswitch _ sl =>
      let w := snd (ways_in sl) in
      mk_ways (goes_on w || breaks w || negb (has_default sl)) false (continues w) (returns w)
  | Slabel _ s => ways_of s
  | _ => only_on
  end
with ways_in (sl: labeled_statements) : ways * ways :=
  match sl with
  | LSnil => (only_on, no_way)
  | LScons _ s sl => let r := ways_in sl in let w := in_order (ways_of s) (fst r) in (w, either w (snd r))
  end.

Definition never_returns (fd: fundef) : bool :=
  match fd with
  | Internal f => let w := ways_of (fn_body f) in negb (goes_on w || returns w)
  | External _ _ _ _ => is_ender fd
  end.

End WAYS.

(** The names of all of them. A name that some local variable has as well is left out. This starts with the functions without a body,
  and adds those that call them, and so on. [consistent] checks what it finds. *)

Definition variable_names (defs: defs_t) : ids :=
  ids_of (flat_map (fun d => match snd d with Gfun (Internal f) => var_names (fn_vars f) | _ => nil end) defs).

Definition right_name (t: PTree.t (globdef fundef type)) (taken found: ids) (x: ident) : bool :=
  negb (mem x taken) && match t!x with Some (Gfun fd) => never_returns (fun y => mem y found) fd | _ => false end.

Definition consistent (t: PTree.t (globdef fundef type)) (taken found: ids) : bool :=
  forallb (fun x => right_name t taken found (fst x)) (PTree.elements found).

Fixpoint grow_ends (n: nat) (t: PTree.t (globdef fundef type)) (taken: ids) (l: list ident) (found: ids) : ids :=
  match n with
  | O => found
  | S n =>
      match filter (fun x => negb (mem x found) && right_name t taken found x) l with
      | nil => found
      | new => grow_ends n t taken l (fold_left (fun t x => PTree.set x tt t) new found)
      end
  end.

Definition found_ends (defs: defs_t) : ids :=
  let t := PTree_Properties.of_list defs in
  let taken := variable_names defs in
  let l := flat_map (fun d => match snd d with Gfun _ => fst d :: nil | _ => nil end) defs in
  let found := grow_ends (length l) t taken l (PTree.empty _) in
  if consistent t taken found then found else PTree.empty _.

Definition enders_of (defs: defs_t) : ident -> bool := let found := found_ends defs in fun x => mem x found.

Section REPLACE.

Variable ends: ident -> bool.

Fixpoint end_stmt (s: statement) : statement :=
  match s with
  | Scall _ a _ => if ends_call ends a then Ssequence s forever else s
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

(** Those that are assumed not to return, if the program calls them, and those that are proved not to. *)

Definition stopping (defs: defs_t) : list ident * list ident :=
  let ends := enders_of defs in
  let t := PTree_Properties.of_list defs in
  let called := flat_map (fun d => match snd d with Gfun (Internal f) => enders_called ends (fn_body f) | _ => nil end) defs in
  partition (fun x => match t!x with Some (Gfun (External _ _ _ _)) => true | _ => false end) called.

(** ** The runs that are covered *)

Definition at_ender (s: state) : bool := match s with Callstate fd _ _ _ => is_ender fd | _ => false end.

Definition ending_step (names: list external_function) (ge: genv) (a: state * marks) (t: trace) (b: state * marks) : Prop :=
  jump_step names ge a t b /\ at_ender (fst a) = false.

(** What can come after a statement in the continuation [k], within the function: whether the function can return if the statement goes
  on, breaks or continues. *)

Definition can_return (w: ways) (k: bool * bool * bool) : bool :=
  match k with (n, b, c) => goes_on w && n || breaks w && b || continues w && c || returns w end.

Fixpoint after (ends: ident -> bool) (k: cont) : bool * bool * bool :=
  match k with
  | Kstop | Kcall _ _ _ _ _ => (true, false, false)
  | Kseq s k => match after ends k with (n, b, c) => (can_return (ways_of ends s) (n, b, c), b, c) end
  | Kloop2 s1 s2 k => match after ends k with (n, b, c) => (can_return (ways_of ends (Sloop s1 s2)) (n, b, c), n, false) end
  | Kloop1 s1 s2 k =>
      match after ends k with (n, b, c) =>
        let second := can_return (ways_of ends s2) (can_return (ways_of ends (Sloop s1 s2)) (n, b, c), n, false) in
        (second, n, second) end
  | Kswitch k => match after ends k with (n, b, c) => (n, n, c) end
  end.

Definition may_end (ends: ident -> bool) (s: statement) (k: cont) : bool := can_return (ways_of ends s) (after ends k).

(** What the functions do next, in both programs. [d] says that the function that is running cannot return. Then its caller goes on
  with the loop. *)

Inductive conts (ends: ident -> bool) : bool -> cont -> cont -> Prop :=
  | conts_stop: conts ends false Kstop Kstop
  | conts_seq: forall d s k K, conts ends d k K -> conts ends d (Kseq s k) (Kseq (end_stmt ends s) K)
  | conts_loop1: forall d s1 s2 k K, conts ends d k K ->
      conts ends d (Kloop1 s1 s2 k) (Kloop1 (end_stmt ends s1) (end_stmt ends s2) K)
  | conts_loop2: forall d s1 s2 k K, conts ends d k K ->
      conts ends d (Kloop2 s1 s2 k) (Kloop2 (end_stmt ends s1) (end_stmt ends s2) K)
  | conts_switch: forall d k K, conts ends d k K -> conts ends d (Kswitch k) (Kswitch K)
  | conts_call: forall d o f e le k K, conts ends d k K -> (may_end ends Sskip k = true -> d = false) ->
      conts ends false (Kcall o f e le k) (Kcall o (end_function ends f) e le K)
  | conts_end: forall d o f e le k K, conts ends d k K ->
      conts ends true (Kcall o f e le k) (Kcall o (end_function ends f) e le (Kseq forever K)).

(** The states have the same memory and variables. *)

Inductive reaches (ends: ident -> bool) : state -> state -> Prop :=
  | reach_state: forall d f s k e le m K, conts ends d k K -> (may_end ends s k = true -> d = false) ->
      reaches ends (State f s k e le m) (State (end_function ends f) (end_stmt ends s) K e le m)
  | reach_call: forall d fd vl k m K, conts ends d k K -> is_call_cont k -> (never_returns ends fd = false -> d = false) ->
      reaches ends (Callstate fd vl k m) (Callstate (end_fundef ends fd) vl K m)
  | reach_return: forall v k m K, conts ends false k K -> is_call_cont k ->
      reaches ends (Returnstate v k m) (Returnstate v K m).

Definition same_mark (ends: ident -> bool) (x y: mark) : Prop :=
  m_buf y = m_buf x /\ m_res y = m_res x /\ m_temps y = m_temps x
  /\ exists d, conts ends d (m_next x) (m_next y) /\ (may_end ends Sskip (m_next x) = true -> d = false).

Definition same_marks (ends: ident -> bool) (J I: marks) : Prop := Forall2 (Forall2 (same_mark ends)) J I.

(** ** How functions end *)

Ltac bools_in H := cbn in H; repeat first [rewrite orb_true_iff in H | rewrite andb_true_iff in H | rewrite negb_true_iff in H].
Ltac bools_out := cbn; repeat first [rewrite orb_true_iff | rewrite andb_true_iff | rewrite negb_true_iff].

Section ENDING.

Variable ends: ident -> bool.

Lemma ways_seq: forall sl, ways_of ends (seq_of_labeled_statement sl) = fst (ways_in ends sl).
Proof. induction sl; simpl; congruence. Qed.

Definition within (a b: ways) : Prop :=
  (goes_on a = true -> goes_on b = true) /\ (breaks a = true -> breaks b = true)
  /\ (continues a = true -> continues b = true) /\ (returns a = true -> returns b = true).

Lemma within_either: forall a b c, a = b \/ within a c -> within a (either b c).
Proof. intros * [-> | (A & B & C & D)]; unfold within; simpl; rewrite ?orb_true_iff; tauto. Qed.

Lemma ways_select: forall n sl, (select_switch n sl = LSnil /\ has_default sl = false)
  \/ within (fst (ways_in ends (select_switch n sl))) (snd (ways_in ends sl)).
Proof.
  intros n sl. unfold select_switch.
  assert (D: (select_switch_default sl = LSnil /\ has_default sl = false)
    \/ within (fst (ways_in ends (select_switch_default sl))) (snd (ways_in ends sl))).
  { induction sl as [ | [k | ] s sl IH]; [left; auto | | right; apply within_either; left; reflexivity].
    destruct IH as [IH | IH]; [left; exact IH | right; apply within_either; right; exact IH]. }
  assert (C: forall c, select_switch_case n sl = Some c -> within (fst (ways_in ends c)) (snd (ways_in ends sl))).
  { clear D. induction sl as [ | [k | ] s sl IH]; intros c E; [discriminate | | ]; cbn in E.
    - destruct (zeq k n); [inv E; apply within_either; left; reflexivity | apply within_either; right; exact (IH _ E)].
    - apply within_either; right; exact (IH _ E). }
  destruct (select_switch_case n sl); auto.
Qed.

Lemma end_switch: forall a n sl k, may_end ends (seq_of_labeled_statement (select_switch n sl)) (Kswitch k) = true ->
  may_end ends (Sswitch a sl) k = true.
Proof.
  unfold may_end; intros a n sl k H. rewrite ways_seq in H. cbn [ways_of after] in *. destruct (after ends k) as [[nk b] c].
  destruct (ways_select n sl) as [[E D] | (A & B & C & D)].
  - rewrite E in H. rewrite D. bools_in H. bools_out. intuition discriminate.
  - destruct (fst (ways_in ends (select_switch n sl))) as [g1 b1 c1 r1], (snd (ways_in ends sl)) as [g2 b2 c2 r2].
    bools_in H. bools_out. simpl in *. tauto.
Qed.

Lemma end_body: forall f k, is_call_cont k -> never_returns ends (Internal f) = false <-> may_end ends (fn_body f) k = true.
Proof.
  intros f k C. unfold may_end. replace (after ends k) with (true, false, false) by (destruct k; simpl in *; tauto).
  simpl. rewrite negb_false_iff. destruct (ways_of ends (fn_body f)) as [[] [] [] []]; simpl; tauto.
Qed.

Lemma end_end: forall k, is_call_cont k -> may_end ends Sskip k = true.
Proof. destruct k; simpl; tauto. Qed.

Lemma end_part: forall k s1 s2, may_end ends s1 (Kseq s2 k) = true -> may_end ends (Ssequence s1 s2) k = true.
Proof.
  unfold may_end; intros k s1 s2 H. cbn [ways_of after] in *. destruct (after ends k) as [[n b] c].
  destruct (ways_of ends s1), (ways_of ends s2). bools_in H. bools_out. tauto.
Qed.

Lemma end_loop: forall k s1 s2, may_end ends s1 (Kloop1 s1 s2 k) = true -> may_end ends (Sloop s1 s2) k = true.
Proof.
  unfold may_end; intros k s1 s2 H. cbn [ways_of after] in *. destruct (after ends k) as [[n b] c].
  destruct (ways_of ends s1) as [g1 b1 c1 r1], (ways_of ends s2) as [g2 b2 c2 r2].
  bools_in H. bools_out. intuition discriminate.
Qed.

End ENDING.

Ltac easy_ways :=
  unfold may_end; cbn [ways_of after];
  repeat match goal with |- context [after ?e ?k] => destruct (after e k) as [[[] []] []] end;
  repeat match goal with |- context [ways_of ?e ?s] => destruct (ways_of e s) as [[] [] [] []] end;
  intros; first [reflexivity | discriminate].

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
Local Notation conts := (conts ends).
Local Notation may_end := (may_end ends).
Local Notation reaches := (reaches ends).
Local Notation same_marks := (same_marks ends).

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

(** What is known about the names. *)

Lemma right_found: forall t taken found x, consistent t taken found = true -> mem x found = true -> right_name t taken found x = true.
Proof.
  unfold consistent, mem; intros * C E. rewrite forallb_forall in C. destruct (found!x) as [u | ] eqn:X; [ | discriminate].
  apply PTree.elements_correct in X. exact (C _ X).
Qed.

Lemma name_right: forall x, ends x = true ->
  (forall y f, In (y, Gfun (Internal f)) (prog_defs p) -> ~ In x (var_names (fn_vars f)))
  /\ exists fd, (PTree_Properties.of_list (prog_defs p))!x = Some (Gfun fd) /\ never_returns ends fd = true.
Proof.
  intros x E.
  assert (R: right_name (PTree_Properties.of_list (prog_defs p)) (variable_names (prog_defs p)) (found_ends (prog_defs p)) x = true).
  { change (mem x (found_ends (prog_defs p)) = true) in E. unfold found_ends in *. cbv zeta in *.
    match type of E with mem _ (if ?c then _ else _) = _ => destruct c eqn:C end; [ | unfold mem in E; rewrite PTree.gempty in E; discriminate].
    apply right_found; assumption. }
  unfold right_name in R. apply andb_true_iff in R. destruct R as [T C]. split.
- intros y f I J. apply negb_true_iff in T. enough (mem x (variable_names (prog_defs p)) = true) by congruence.
  unfold variable_names. apply mem_ids. apply in_flat_map. eexists; split; [exact I | exact J].
- match type of C with match ?z with _ => _ end = _ => destruct z as [[fd | ] | ] eqn:D end; try discriminate. exists fd. split; [exact D | exact C].
Qed.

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
Proof. intros x [f | ] I; simpl; auto. intros y E. exact (proj1 (name_right _ E) _ _ I). Qed.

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

(** The continuations. *)

Lemma conts_callers: forall d k K, conts d k K -> conts d (call_cont k) (call_cont K).
Proof. induction 1; simpl; auto; econstructor; eauto. Qed.

Lemma conts_is_call: forall d k K, conts d k K -> is_call_cont k -> is_call_cont K.
Proof. intros * C I. inv C; simpl in *; auto. Qed.

Lemma conts_same: forall d k K, conts d k K -> is_call_cont k -> call_cont K = K.
Proof. intros * C I. inv C; simpl in *; auto; contradiction. Qed.

Lemma end_label: forall l d s k K, conts d k K ->
  match find_label l s k with
  | Some (s', k') => exists K', find_label l (stm s) K = Some (stm s', K') /\ conts d k' K'
  | None => find_label l (stm s) K = None end
with end_label_cases: forall l d sl k K, conts d k K ->
  match find_label_ls l sl k with
  | Some (s', k') => exists K', find_label_ls l (end_cases ends sl) K = Some (stm s', K') /\ conts d k' K'
  | None => find_label_ls l (end_cases ends sl) K = None end.
Proof.
- intros l d. induction s; intros k K C; simpl; auto.
  + destruct (ends_call ends e); reflexivity.
  + pose proof (IHs1 _ _ (conts_seq _ _ s2 _ _ C)) as Y. destruct (find_label l s1 _) as [[] | ].
    * destruct Y as (K' & -> & Y). eauto.
    * rewrite Y. apply IHs2; auto.
  + pose proof (IHs1 _ _ C) as Y. destruct (find_label l s1 _) as [[] | ].
    * destruct Y as (K' & -> & Y). eauto.
    * rewrite Y. apply IHs2; auto.
  + pose proof (IHs1 _ _ (conts_loop1 _ _ s1 s2 _ _ C)) as Y. destruct (find_label l s1 _) as [[] | ].
    * destruct Y as (K' & -> & Y). eauto.
    * rewrite Y. apply IHs2. constructor; auto.
  + apply end_label_cases. constructor; auto.
  + destruct (ident_eq l l0); [eexists; split; [reflexivity | exact C] | apply IHs; exact C].
- intros l d. induction sl; intros k K C; simpl; auto. rewrite <- end_seq.
  pose proof (end_label l d s _ _ (conts_seq _ _ (seq_of_labeled_statement sl) _ _ C)) as Y. destruct (find_label l s _) as [[] | ].
  + destruct Y as (K' & -> & Y). eauto.
  + rewrite Y. apply IHsl; auto.
Qed.

(** A call that gets a loop reaches one of these functions. *)

Lemma ender_reached: forall a e le m vf fd, ends_call ends a = true -> free_of e ->
  Clight.eval_expr ge e le m a vf -> Genv.find_funct ge vf = Some fd -> never_returns ends fd = true.
Proof.
  intros * E FR EV FF. destruct a as [ | | | | x ty | | | | | | | | | ]; try discriminate. destruct ty; try discriminate. simpl in E.
  pose proof (name_found p _ _ _ _ _ _ _ _ _ (FR _ E) EV FF) as D. unfold Plain.facts_in, Plain.facts_of in D. cbn [definitions] in D.
  destruct (name_right _ E) as [_ (fd1 & D1 & N)].
  assert (X: Some (Gfun fd) = Some (Gfun fd1)) by (rewrite <- D; exact D1). injection X as ->. exact N.
Qed.

(** ** Steps *)

Local Notation steps := (star (jump_step names) tge).

Lemma one: forall c t c' I, full_step tge c t c' -> proper t -> by_name names c c' -> at_longjmp c = false ->
  steps (c, I) t (c', track c c' I).
Proof. intros. apply star_one. apply jump_own; [split; auto | assumption]. Qed.

Lemma track_marks: forall s s' J, fine s -> fine_marks J -> fine_marks (track s s' J).
Proof.
  intros s s' J F M. destruct s as [f s k e le m | fd vl k m | v k m]; destruct s' as [f' s' k' e' le' m' | fd' vl' k' m' | v' k' m']; auto.
- destruct s; auto.
- destruct s; auto. simpl. destruct (is_setjmp fd'); auto. destruct J; auto. inv M. constructor; auto. constructor; auto. apply F.
- destruct s; destruct J; simpl; auto; inv M; auto.
- constructor; auto.
Qed.

Lemma lands_same: forall vb k J m mk f e le J' m', lands ge vb k J m mk f e le J' m' ->
  forall d K I, conts d k K -> same_marks J I ->
  exists mk' I', lands tge vb K I m mk' (fn f) e le I' m' /\ same_mark ends mk mk' /\ same_marks J' I'.
Proof.
  assert (OTHER: forall vb l l', Forall2 (same_mark ends) l l' -> (forall x, In x l -> m_buf x <> vb) -> forall x, In x l' -> m_buf x <> vb).
  { induction 1; intros N z I; [contradiction | ]. destruct I as [<- | I]; [ | apply IHForall2; auto; intros; apply N; right; auto].
    destruct H as (-> & _). apply N. left; auto. }
  induction 1; intros d K I C M.
- inv M. match goal with X: Forall2 _ (l1 ++ mk :: l2) _ |- _ => pose proof X as MM; apply Forall2_app_inv_l in X; destruct X as (l1' & l3 & M1 & M2 & ->) end.
  inv M2. eexists _, _. split; [ | split; [eassumption | constructor; eassumption]].
  assert (B: m_buf y = m_buf mk) by (match goal with X: same_mark _ mk y |- _ => exact (proj1 X) end).
  inv C; (eapply lands_here; [eapply OTHER; eauto | exact B]).
- inv M. inv C.
  + match goal with X: conts _ k _ |- _ => destruct (IHlands _ _ _ (conts_callers _ _ _ X) ltac:(eassumption)) as (mk' & I' & A & B & D) end.
    exists mk', I'. split; auto. eapply lands_below; eauto.
  + match goal with X: conts _ k _ |- _ => destruct (IHlands _ _ _ (conts_callers _ _ _ X) ltac:(eassumption)) as (mk' & I' & A & B & D) end.
    exists mk', I'. split; auto. eapply lands_below; eauto.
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

Lemma setjmp_returns: forall fd, never_returns ends fd = true -> is_setjmp fd = false /\ is_longjmp fd = false.
Proof.
  destruct fd as [f | ef tys ty cc]; [split; reflexivity | ]. intros E. cbn [never_returns] in E. split;
  unfold is_ender, is_setjmp, is_longjmp, is_named in *; destruct ef; auto; apply proj_sumbool_true in E;
  destruct (in_dec _ _ _) as [J | J]; auto; exfalso; simpl in E, J; intuition (subst; discriminate).
Qed.

Lemma marks_tail: forall J I, same_marks J I -> same_marks (tl J) (tl I).
Proof. intros * M. inv M; simpl; auto. constructor. Qed.

Lemma single: forall s' c t c' I M, full_step tge c t c' -> by_name names c c' -> at_longjmp c = false -> proper t ->
  reaches s' c' -> same_marks M (track c c' I) ->
  exists c' I', steps (c, I) t (c', I') /\ reaches s' c' /\ same_marks M I'.
Proof. intros. eexists _, _. split; [apply one; eassumption | split; assumption]. Qed.

Theorem ended_step: forall s J t s' J', ending_step names ge (s, J) t (s', J') -> fine s -> fine_marks J ->
  forall c I, reaches s c -> same_marks J I ->
  fine s' /\ fine_marks J' /\ exists c' I', steps (c, I) t (c', I') /\ reaches s' c' /\ same_marks J' I'.
Proof.
  intros s J t s' J' [ST AE] G M c I R MI. inv ST.
- match goal with X: own_step _ _ _ _ _ |- _ => destruct X as (ST & PR & BN) end.
  split; [eapply step_fine; eauto | split; [apply track_marks; auto | ]].
  match goal with X: at_longjmp _ = false |- _ => rename X into LJ end. cbn [fst] in AE.
  inv_full ST; simpl in G; repeat match goal with Y: _ /\ _ |- _ => destruct Y end; inv R;
  try (match goal with X: conts _ _ _ |- _ => rename X into CT end); try (match goal with X: _ = _ -> _ = false |- _ => rename X into OK end).
  3: { (* a call *)
    match goal with X: Genv.find_funct _ ?vf = Some _, Y: type_of_fundef _ = _ |- _ =>
      pose proof (Genv.find_funct_transf progmatch _ X) as FF; pose proof Y as TY; rewrite <- same_type in TY end.
    assert (C: forall K1, full_step tge (State (fn f) (Scall optid a al) K1 e le m) E0
                 (Callstate (fdef fd) (received fd tyargs vl) (Kcall optid (fn f) e le K1) m)).
    { intros K1. rewrite <- (same_received fd).
      eapply full_call; [eassumption | apply same_eval; eassumption | apply same_evals; eassumption | exact FF | exact TY | assumption]. }
    assert (BN1: forall K1, by_name names (State (fn f) (Scall optid a al) K1 e le m) (Callstate (fdef fd) (received fd tyargs vl) (Kcall optid (fn f) e le K1) m)).
    { intros K1. simpl in *. rewrite same_in. exact BN. }
    cbn [end_stmt track]. destruct (ends_call ends a) eqn:EC.
    - assert (E: never_returns ends fd = true) by (eapply ender_reached; eauto). destruct (setjmp_returns _ E) as [NS NL]. rewrite NS.
      eexists _, I. split; [ | split; [eapply reach_call; [eapply conts_end; exact CT | exact Logic.I | congruence] | exact MI]].
      eapply star_two with (t1 := E0) (t2 := E0); [ | | reflexivity].
      + apply (jump_own names tge _ E0 (State (fn f) (Scall optid a al) (Kseq forever K) e le m) I); [ | reflexivity].
        split; [apply step2_full; constructor | split; [constructor | exact Logic.I]].
      + pose proof (jump_own names tge (State (fn f) (Scall optid a al) (Kseq forever K) e le m) E0
          (Callstate (fdef fd) (received fd tyargs vl) (Kcall optid (fn f) e le (Kseq forever K)) m) I) as X.
        cbn [track] in X. unfold is_setjmp in X, NS. rewrite same_named, NS in X. apply X; [ | reflexivity].
        split; [apply C | split; [constructor | apply BN1]].
    - assert (SK: may_end Sskip k = true -> d = false).
      { intros Y. apply OK. unfold Ends.may_end in *. cbn [ways_of] in *. rewrite EC. exact Y. }
      eexists _, _. split; [apply one; [apply C | constructor | apply BN1 | reflexivity] | ].
      split; [eapply reach_call; [eapply conts_call; [exact CT | exact SK] | exact Logic.I | reflexivity] | ].
      cbn [track]. unfold is_setjmp. rewrite same_named. destruct (is_named _ fd); [ | exact MI].
      inv MI; constructor; auto. constructor; auto. split; [reflexivity | split; [reflexivity | split; [reflexivity | ]]]. exists d. auto. }
  (* the others *)
  all: try (match goal with X: ?x = Sskip \/ ?x = _ |- _ => destruct X; subst x end).
  all: cbn [end_stmt] in *.
  all: try (match goal with X: conts _ (Kseq _ _) _ |- _ => inv X | X: conts _ (Kloop1 _ _ _) _ |- _ => inv X
                          | X: conts _ (Kloop2 _ _ _) _ |- _ => inv X | X: conts _ (Kswitch _) _ |- _ => inv X
                          | X: conts false (Kcall _ _ _ _ _) _ |- _ => inv X end).
  all: lazymatch goal with
  | FL: find_label ?l _ _ = Some _ |- _ =>
      assert (d = false) by (apply OK; easy_ways); subst d;
      pose proof (end_label l _ (fn_body f) _ _ (conts_callers _ _ _ CT)) as Y; rewrite FL in Y; destruct Y as (K' & Y & CT');
      eapply single; [apply step2_full; apply step_goto; exact Y | exact Logic.I | reflexivity | assumption
        | eapply reach_state; [exact CT' | reflexivity] | exact MI]
  | X: function_entry2 _ _ _ _ _ _ _ |- _ =>
      inv X; eapply single;
      [ apply step2_full; apply step_internal_function; constructor; try eassumption; apply same_alloc; eassumption
      | exact Logic.I | reflexivity | assumption
      | eapply reach_state; [exact CT | intros Y; apply OK; apply (proj2 (end_body _ _ _ ltac:(eassumption))); exact Y]
      | cbn [track]; constructor; [constructor | exact MI] ]
  | _ => idtac end.
  all: eapply single; [first [apply step2_full | idtac] | exact Logic.I | first [reflexivity | exact LJ | idtac] | assumption | | first [exact MI | apply marks_tail; exact MI | constructor; [constructor | exact MI] | idtac]].
  all: cbn [end_stmt end_fundef].
  (* the steps *)
  all: try (match goal with |- step2 _ _ _ _ => first
    [ econstructor; [apply same_eval; eassumption | apply same_eval; eassumption | eassumption | apply same_assign; eassumption]
    | constructor; apply same_eval; eassumption
    | econstructor; [apply same_evals; eassumption | eapply external_call_symbols_preserved; [exact (Genv.senv_transf progmatch) | eassumption]]
    | econstructor; [apply same_eval; eassumption | eassumption | eassumption]
    | econstructor; [apply same_eval; eassumption | eassumption]
    | apply step_break_loop1 | apply step_break_loop2 | apply step_skip_loop2 | apply step_continue_switch
    | apply step_skip_or_continue_loop1; auto
    | apply step_skip_break_switch; auto
    | apply step_skip_call; [eapply conts_is_call; eassumption | eassumption]
    | apply step_external_function; eapply external_call_symbols_preserved; [exact (Genv.senv_transf progmatch) | eassumption]
    | apply step_internal_function; match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end; constructor; auto; apply same_alloc; auto
    | constructor; eassumption
    | constructor ] end).
  all: try (match goal with |- same_marks _ _ => cbn [track]; first [exact MI | apply marks_tail; exact MI | constructor; [constructor | exact MI] | destruct s0; exact MI | destruct s1; exact MI] end).
  all: try (match goal with |- reaches (State _ (if ?b then _ else _) _ _ _ _) _ => destruct b end).
  all: try (match goal with |- reaches (State _ _ _ _ _ _) _ => 
         eapply reach_state; [first [eassumption | econstructor; eassumption] | first [assumption | intros Y; apply OK; revert Y; easy_ways]] end).
  all: try (match goal with |- reaches (Returnstate _ (call_cont _) _) _ =>
         assert (d = false) by (apply OK; easy_ways); subst d; apply reach_return; [apply conts_callers; assumption | apply ends_in_call] end).
  + (* the end of a function *) assert (d = false) by (apply OK, end_end; assumption). subst d. apply reach_return; assumption.
  + (* a switch *) rewrite <- end_select, <- end_seq.
    eapply reach_state; [apply conts_switch; exact CT | intros Y; apply OK; eapply end_switch; exact Y].
  + (* a function without a body *) assert (d = false) by (apply OK; exact AE). subst d. apply reach_return; assumption.
- (* a jump *) destruct G as [_ G]. inv R.
  match goal with X: lands _ _ _ _ _ _ _ _ _ _ _ |- _ =>
    destruct (lands_fine _ _ _ _ _ _ _ _ _ _ X G M) as (A & B & D);
    destruct (lands_same _ _ _ _ _ _ _ _ _ _ X _ _ _ ltac:(eassumption) MI) as (mk' & I' & L & SM & MI') end.
  split; [split; auto | split; [exact D | ]]. destruct SM as (B1 & B2 & B3 & d1 & CT & OK).
  eexists _, I'. split; [apply star_one | split; [eapply reach_state; [exact CT | exact OK] | exact MI']].
  replace (fdef fd) with fd by (destruct fd; [discriminate | reflexivity]). cbn [end_stmt].
  rewrite <- B2. eapply (jump_back names tge fd vb n K I m mk'); [assumption | exact L | rewrite B3; assumption].
Qed.

(** ** Each run *)

Lemma ended_star: forall a t b, star (ending_step names) ge a t b -> fine (fst a) -> fine_marks (snd a) ->
  forall c I, reaches (fst a) c -> same_marks (snd a) I ->
  exists c' I', steps (c, I) t (c', I') /\ reaches (fst b) c' /\ same_marks (snd b) I'.
Proof.
  induction 1; intros G M c I R MI; [exists c, I; split; [apply star_refl | auto] | ]. subst t.
  destruct s1 as [s1 J1], s2 as [s2 J2]. cbn [fst snd] in *.
  destruct (ended_step _ _ _ _ _ H G M _ _ R MI) as (G2 & M2 & c1 & I1 & A & R1 & MI1).
  destruct (IHstar G2 M2 _ _ R1 MI1) as (c2 & I2 & B & R2 & MI2).
  exists c2, I2. split; [eapply star_trans; eauto | auto].
Qed.

Theorem ended_covers: forall s0 t s J, initial_state p s0 -> star (ending_step names) ge (s0, nil) t (s, J) ->
  exists c0, initial_state (ended p) c0
  /\ exists c I, steps (c0, nil) t (c, I) /\ reaches s c /\ same_marks J I.
Proof.
  intros * I0 R. inv I0. exists (Callstate (fdef f) nil Kstop m0). split.
- apply initial_state_intro with (b := b).
  + exact (Genv.init_mem_transf progmatch H).
  + change (Genv.find_symbol tge (prog_main p) = Some b). rewrite same_symbols. exact H0.
  + exact (Genv.find_funct_ptr_transf progmatch _ H1).
  + rewrite same_type. exact H2.
- apply (ended_star _ _ _ R); [ | constructor | | constructor].
  + split; [ | exact I]. destruct (Genv.find_funct_ptr_inversion _ _ H1) as (y & J1). exact (defined_fine _ _ J1).
  + eapply reach_call; [apply conts_stop | exact I | reflexivity].
Qed.

End ENDS.
