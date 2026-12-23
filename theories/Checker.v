(** * A first checker, and its soundness

  The checker accepts programs whose [main] is loop-free and calls only
  functions that have an ownership signature. It runs the monitor of
  [ClightMonitor] along every path of [main], which is possible because the
  ghost state depends on the statements executed and not on memory.

  [check_sound] proves Theorem A of the milestone 1 design for this checker.

  The checker also rejects code that the monitor cannot follow, such as pointers
  stored in memory. These restrictions are not needed by [check_sound], which is
  relative to what the monitor sees. They are there so that what it does not see
  is not silently accepted, and no theorem states that they are sufficient. *)

From compcert Require Import Coqlib Maps AST Values Memory Globalenvs Smallstep.
From compcert Require Import Ctypes Cop Clight.
From Verown Require Import Ownership ClightMonitor.

(** ** Code the monitor can follow *)

Definition holds_pointer (ty: type) : bool :=
  match ty with Tpointer _ _ | Tstruct _ _ | Tunion _ _ => true | _ => false end.

Definition is_local (e: env) (id: ident) : bool :=
  match e!id with Some _ => true | None => false end.

Definition local_base (e: env) (a: expr) : bool :=
  match var_base a with Some (PVar id) => is_local e id | _ => false end.

(** Converting [a] to type [ty] does not make a pointer out of an integer,
  constants excepted. *)

Definition converts (ty: type) (a: expr) : bool :=
  negb (is_pointer ty)
  || match typeof a with Tpointer _ _ | Tarray _ _ _ | Tfunction _ _ _ => true | _ => false end
  || match a with Econst_int _ _ | Econst_long _ _ => true | _ => false end.

(** [plain e lv a]: evaluating [a] loads pointers, and structures that may
  contain pointers, from local variables only. *)

Fixpoint plain (e: env) (lv: bool) (a: expr) : bool :=
  match a with
  | Evar id ty => lv || negb (holds_pointer ty) || is_local e id
  | Ederef a ty => (lv || negb (holds_pointer ty)) && plain e false a
  | Efield a _ ty => (lv || negb (holds_pointer ty) || local_base e a) && plain e true a
  | Eaddrof a _ => plain e true a
  | Eunop _ a _ => plain e false a
  | Ebinop _ a b _ => plain e false a && plain e false b
  | Ecast a ty => converts ty a && plain e false a
  | _ => true
  end.

Definition same_handle (oh1 oh2: option handle) : bool :=
  match oh1, oh2 with Some h1, Some h2 => peq h1 h2 | _, _ => false end.

(** The value of [a] is derived from at most one tracked pointer. *)

Definition single (E: penv) (a: expr) : bool :=
  forallb (fun p => match lookup E p with
                    | None => true
                    | oh => same_handle oh (handle_of E a)
                    end) (roots false a).

(** A tracked pointer is stored only in a local variable, and not beside another
  tracked pointer in the same structure. *)

Definition store_ok (E: penv) (e: env) (a1 a2: expr) : bool :=
  match handle_of E a2 with
  | None => true
  | oh =>
      local_base e a1 &&
      match a1, var_base a1 with
      | Evar _ _, _ => true
      | _, Some p => match lookup E p with None => true | oh' => same_handle oh oh' end
      | _, None => false
      end
  end.

(** ** The checker *)

(** [K E L] tells whether the rest of the function is accepted from there. *)

Definition check_cont : Type := penv -> ledger -> bool.

Definition check_after {A} (r: outcome (A * ledger)) (K: A -> ledger -> bool) : bool :=
  match r with Ok (a, L) => K a L | Bad _ => false end.

(** What a call to a primitive does to the ledger, and the handle it returns. *)

Definition call_effect (E: penv) (sg: fsig) (a: expr) (al: list expr) : M (option handle) :=
  bind (use_places E (uses false a ++ flat_map (uses false) al)) (fun _ =>
  bind (pass (sig_params sg) (map (handle_of E) al)) (fun hl =>
  produce (sig_result sg) hl)).

Fixpoint exec (sp: spec) (e: env) (s: statement) (K: check_cont) : check_cont :=
  fun E L =>
  match s with
  | Sskip => K E L
  | Sset id a =>
      plain e false a && single E a &&
      check_after (use_places E (uses false a) L)
                  (fun _ => K (set_temp id (handle_of E a) E))
  | Sassign a1 a2 =>
      plain e true a1 && plain e false a2 && converts (typeof a1) a2
      && single E a2 && store_ok E e a1 a2 &&
      check_after (use_places E (accessed a1 ++ uses true a1 ++ uses false a2) L)
                  (fun _ => K (assign_place E e a1 a2))
  | Scall optid a al =>
      match callee sp e a with
      | None => false
      | Some sg =>
          Nat.eqb (length (sig_params sg)) (length al)
          && forallb (plain e false) al && forallb (single E) al &&
          match sig_out sg with
          | None => true
          | Some n => match out_var e al n with Some _ => true | None => false end
          end &&
          check_after (call_effect E sg a al L)
                      (fun res => let (E', r) := deliver sg E e al res in
                                  K (set_opt optid r E'))
      end
  | Ssequence s1 s2 => exec sp e s1 (exec sp e s2 K) E L
  | Sifthenelse a s1 s2 =>
      plain e false a &&
      check_after (use_places E (tested a ++ uses false a) L)
                  (fun _ L' => exec sp e s1 K E L' && exec sp e s2 K E L')
  | Sreturn None => true
  | Sreturn (Some a) =>
      plain e false a && check_after (use_places E (uses false a) L) (fun _ _ => true)
  | _ => false
  end.

(** The checker only needs to know which variables are local. *)

Fixpoint locals (vars: list (ident * type)) (e: env) : env :=
  match vars with
  | nil => e
  | (id, ty) :: vars' => locals vars' (PTree.set id (1%positive, ty) e)
  end.

Definition check_function (sp: spec) (f: function) : bool :=
  exec sp (locals (fn_vars f) empty_env) (fn_body f) (fun _ _ => true)
       penv_empty ledger_init.

Definition check (sp: spec) (p: program) : bool :=
  match (prog_defmap p)!(prog_main p) with
  | Some (Gfun (Internal f)) => check_function sp f
  | _ => false
  end.

(** ** Environments that agree on which variables are local *)

Definition agree (e e': env) : Prop := forall id, e!id = None <-> e'!id = None.

Lemma agree_set: forall e e' id x y, agree e e' -> agree (PTree.set id x e) (PTree.set id y e').
Proof.
  intros e e' id x y A i. rewrite !PTree.gsspec. destruct peq; [ | apply A].
  split; discriminate.
Qed.

Lemma agree_alloc: forall ge vars e e' m e1 m1,
  alloc_variables ge e m vars e1 m1 -> agree e' e -> agree (locals vars e') e1.
Proof.
  intros ge vars e e' m e1 m1 H. revert e'.
  induction H; simpl; intros; auto using agree_set.
Qed.

Lemma agree_callee: forall sp e e' a, agree e e' -> callee sp e a = callee sp e' a.
Proof.
  intros sp e e' a A. destruct a; auto. simpl. specialize (A i).
  destruct (e!i), (e'!i); auto; exfalso; intuition discriminate.
Qed.

Lemma agree_assign_place: forall E e e' a1 a2,
  agree e e' -> assign_place E e a1 a2 = assign_place E e' a1 a2.
Proof.
  intros E e e' a1 a2 A. unfold assign_place.
  assert (X: forall id T (x y: T),
    match e!id with Some _ => x | None => y end = match e'!id with Some _ => x | None => y end).
  { intros. specialize (A id). destruct (e!id), (e'!id); auto; exfalso; intuition discriminate. }
  destruct a1; auto; destruct (var_base _) as [[] | ]; auto.
Qed.

Lemma agree_deliver: forall sg E e e' al res,
  agree e e' -> deliver sg E e al res = deliver sg E e' al res.
Proof.
  intros sg E e e' al res A. unfold deliver, out_var.
  destruct (sig_out sg); auto. destruct (nth_error al n) as [[] | ]; auto.
  destruct e0; auto. specialize (A i).
  destruct (e!i), (e'!i); auto; exfalso; intuition discriminate.
Qed.

(** ** Continuations *)

Lemma find_label_call_cont: forall lbl s k s' k',
  find_label lbl s k = Some (s', k') -> call_cont k' = call_cont k
with find_label_ls_call_cont: forall lbl sl k s' k',
  find_label_ls lbl sl k = Some (s', k') -> call_cont k' = call_cont k.
Proof.
- induction s; simpl; intros k s' k' H; try discriminate;
  repeat match type of H with
  | match find_label ?l ?s ?k with _ => _ end = _ =>
      let F := fresh "F" in destruct (find_label l s k) as [[? ?] | ] eqn:F; [inv H | ]
  end;
  try (match goal with IH: forall k s' k', find_label _ ?s k = _ -> _,
         F: find_label _ ?s _ = Some _ |- _ => apply IH in F; exact F end).
  + apply find_label_ls_call_cont in H. exact H.
  + destruct ident_eq; [inv H; auto | eauto].
- induction sl; simpl; intros k s' k' H; try discriminate.
  destruct (find_label lbl s (Kseq (seq_of_labeled_statement sl) k)) as [[? ?] | ] eqn:F.
  + inv H. apply find_label_call_cont in F. exact F.
  + eauto.
Qed.

Lemma call_cont_idem: forall k, call_cont (call_cont k) = call_cont k.
Proof. induction k; simpl; auto. Qed.

Lemma call_cont_id: forall k, is_call_cont k -> call_cont k = k.
Proof. destruct k; simpl; intros; auto; contradiction. Qed.

(** ** The invariant *)

Section SOUNDNESS.

Variable sp: spec.
Variable e0: env.     (**r the environment used by the checker *)

(** What the checker verified about the rest of [main]. *)

Fixpoint check_k (k: cont) : check_cont :=
  match k with
  | Kstop => fun _ _ => true
  | Kseq s k' => exec sp e0 s (check_k k')
  | _ => fun _ _ => false
  end.

(** While a primitive runs, the ghost frames mirror the pending Clight calls,
  down to the call made by [main]. *)

Inductive nested (L: ledger) : cont -> list frame -> Prop :=
  | nested_main: forall optid f e le k r E,
      agree e0 e ->
      call_cont k = Kstop ->
      check_k k (set_opt optid r E) L = true ->
      nested L (Kcall optid f e le k) (Primitive r :: Followed E :: nil)
  | nested_call: forall optid f e le k r r' fl,
      nested L (call_cont k) (Primitive r' :: fl) ->
      nested L (Kcall optid f e le k) (Primitive r :: Primitive r' :: fl).

Definition cont_of (s: state) : cont :=
  match s with State _ _ k _ _ _ => k | Callstate _ _ k _ => k | Returnstate _ k _ => k end.

Inductive good : mstate -> Prop :=
  | good_main: forall f s k e le m E al res L,
      agree e0 e ->
      call_cont k = Kstop ->
      exec sp e0 s (check_k k) E L = true ->
      good (State f s k e le m, mk_ghost (Followed E) nil al res, L)
  | good_primitive: forall s r fl al res L,
      nested L (call_cont (cont_of s)) (Primitive r :: fl) ->
      good (s, mk_ghost (Primitive r) fl al res, L)
  | good_done: forall v m E al res L,
      good (Returnstate v Kstop m, mk_ghost (Followed E) nil al res, L).

Lemma check_after_true: forall A (r: outcome (A * ledger)) K,
  check_after r K = true -> exists a L, r = Ok (a, L) /\ K a L = true.
Proof.
  intros A [[a L] | v] K H; simpl in H; [eauto | discriminate].
Qed.

Ltac split_checks :=
  repeat match goal with
  | H: _ && _ = true |- _ => apply andb_true_iff in H; destruct H
  | H: check_after _ _ = true |- _ =>
      apply check_after_true in H; destruct H as (? & ? & ? & ?)
  end.

Lemma ghost_step_main: forall E fl al res s,
  ghost_step sp (mk_ghost (Followed E) fl al res) s
  = followed_step sp (mk_ghost (Followed E) fl al res) E s.
Proof. reflexivity. Qed.

Lemma ghost_step_primitive: forall r fl al res s,
  ghost_step sp (mk_ghost (Primitive r) fl al res) s
  = ret (primitive_step (mk_ghost (Primitive r) fl al res) s).
Proof. reflexivity. Qed.

Lemma ghost_call: forall g E f optid a al k e le m sg,
  callee sp e a = Some sg ->
  followed_step sp g E (State f (Scall optid a al) k e le m) =
  bind (call_effect E sg a al) (fun res =>
    let (E', r) := deliver sg E e al res in
    ret (enter (stay g E') (Primitive r) nil)).
Proof.
  intros. simpl. rewrite H. unfold call_effect, bind.
  apply FunctionalExtensionality.functional_extensionality; intro L.
  destruct (use_places _ _ L) as [[? ?] | ]; auto.
  destruct (pass _ _ _) as [[? ?] | ]; auto.
Qed.

(** In a good state, the next step is not a violation. *)

Lemma good_no_violation: forall s g L v,
  good (s, g, L) -> ghost_step sp g s L <> Bad v.
Proof.
  intros s g L v G. inv G;
    [ rewrite ghost_step_main | rewrite ghost_step_primitive; discriminate
    | rewrite ghost_step_main; discriminate ].
  match goal with X: agree _ _ |- _ => rename X into A end.
  match goal with X: exec _ _ _ _ _ _ = true |- _ => rename X into C end.
  destruct s0; simpl in C; try discriminate.
- simpl. split_checks. unfold bind, ret. rewrite H0. discriminate.
- simpl. split_checks. unfold bind, ret. rewrite H0. discriminate.
- destruct (callee sp e0 e1) as [sg | ] eqn:CE; try discriminate.
  rewrite (agree_callee _ _ _ _ A) in CE. rewrite (ghost_call _ _ _ _ _ _ _ _ _ _ _ CE).
  split_checks. unfold bind, ret. rewrite H0.
  destruct (deliver sg E e l x) as [E' r']. intro X; discriminate X.
- simpl. split_checks. unfold bind, ret. rewrite H0. discriminate.
- destruct o; simpl; [ | discriminate].
  split_checks. unfold bind, ret. rewrite H0. discriminate.
Qed.

Lemma good_step: forall ge ms t ms',
  good ms -> mstep sp ge ms t ms' -> good ms'.
Proof.
  intros ge ms t ms' G S. inv S.
  match goal with X: step2 _ _ _ _ |- _ => rename X into ST end.
  match goal with X: ghost_step _ _ _ _ = _ |- _ => rename X into GS end.
  inv G; [ rewrite ghost_step_main in GS | rewrite ghost_step_primitive in GS
         | rewrite ghost_step_main in GS ].
- (* main *)
  match goal with X: agree _ _ |- _ => rename X into A end.
  match goal with X: exec _ _ _ _ _ _ = true |- _ => rename X into C end.
  match goal with X: call_cont _ = Kstop |- _ => rename X into CK end.
  inv ST; try (simpl in C; discriminate C).
  + (* assign *)
    simpl in GS, C. split_checks. unfold bind, ret in GS. rewrite H0 in GS. inv GS.
    constructor; auto. simpl. rewrite <- (agree_assign_place _ _ _ _ _ A). auto.
  + (* set *)
    simpl in GS, C. split_checks. unfold bind, ret in GS. rewrite H0 in GS. inv GS.
    constructor; auto.
  + (* call *)
    simpl in C. destruct (callee sp e0 a) as [sg | ] eqn:CE; try discriminate C.
    rewrite (agree_callee _ _ _ _ A) in CE.
    rewrite (ghost_call _ _ _ _ _ _ _ _ _ _ _ CE) in GS.
    split_checks. unfold bind, ret in GS. rewrite H0 in GS.
    rewrite <- (agree_deliver _ _ _ _ _ _ A) in GS.
    destruct (deliver sg E e0 al0 x) as [E' r'] eqn:DE. inv GS.
    unfold enter; simpl. apply good_primitive. simpl. constructor; auto.
  + (* sequence *)
    inv GS. constructor; auto.
  + (* skip; next statement *)
    inv GS. constructor; auto.
  + (* if *)
    simpl in GS, C. split_checks. unfold bind, ret in GS. rewrite H0 in GS. inv GS.
    constructor; auto. destruct b; auto.
  + (* loop continuations are not accepted *)
    match goal with X: _ \/ _ |- _ => destruct X; subst; simpl in C; discriminate end.
  + (* return without a value *)
    inv GS. rewrite CK. constructor.
  + (* return with a value *)
    simpl in GS, C. split_checks. unfold bind, ret in GS. rewrite H0 in GS. inv GS. rewrite CK. constructor.
  + (* end of the function *)
    inv GS. match goal with X: is_call_cont _ |- _ => apply call_cont_id in X end.
    replace k with Kstop by congruence. constructor.
  + (* switch continuations are not accepted *)
    match goal with X: _ \/ _ |- _ => destruct X; subst; simpl in C; discriminate end.
- (* inside a primitive *)
  match goal with X: nested _ _ _ |- _ => rename X into N end.
  inv ST; try (match goal with X: _ \/ _ |- _ => destruct X; subst end);
  simpl in GS; inv GS; simpl in N;
  try (apply good_primitive; simpl; exact N).
  + (* call *)
    unfold enter; simpl. apply good_primitive. simpl. constructor; auto.
  + (* return without a value *)
    apply good_primitive; simpl. rewrite call_cont_idem. exact N.
  + (* return with a value *)
    apply good_primitive; simpl. rewrite call_cont_idem. exact N.
  + (* goto *)
    apply good_primitive; simpl.
    match goal with X: find_label _ _ _ = _ |- _ => apply find_label_call_cont in X;
      rewrite X, call_cont_idem end. exact N.
  + (* return to the caller *)
    inv N; unfold leave; simpl.
    * apply good_main; auto.
    * apply good_primitive; simpl. auto.
- (* main has returned *)
  inv ST.
Qed.

Lemma good_star: forall ge ms t ms',
  star (mstep sp) ge ms t ms' -> good ms -> good ms'.
Proof.
  induction 1; intros; auto. eauto using good_step.
Qed.

End SOUNDNESS.

(** ** Soundness *)

(** Theorem A for [check]: no execution of an accepted program, observed by the
  monitor, reaches a violation. *)

Theorem check_sound: sound check.
Proof.
  intros sp p C v (t & s & g & L & (s0 & I & S) & V).
  inv I. unfold check in C.
  assert (D: (prog_defmap p)!(prog_main p) = Some (Gfun f)).
  { apply Genv.find_def_symbol. exists b; split; auto.
    apply Genv.find_funct_ptr_iff; auto. }
  rewrite D in C. destruct f as [f | ]; try discriminate.
  inv S.
- discriminate V.
- match goal with X: mstep _ _ _ _ _ |- _ => inv X end.
  match goal with X: ghost_step _ _ _ _ = Ok _ |- _ => inv X end.
  match goal with X: step2 _ _ _ _ |- _ => inv X end.
  match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end.
  match goal with X: star _ _ _ _ _ |- _ =>
    eapply good_star with (sp := sp) (e0 := locals (fn_vars f) empty_env) in X end.
  + eapply good_no_violation; eauto.
  + replace (bind_params (fn_params f) nil penv_empty) with penv_empty
      by (destruct (fn_params f) as [ | [? ?] ?]; auto).
    apply good_main; auto.
    eapply agree_alloc; eauto. intro; tauto.
Qed.
