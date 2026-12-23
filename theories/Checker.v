(** * The checker, and its soundness

  The checker accepts programs whose [main] calls only functions that have an
  ownership signature. It runs the monitor of [ClightMonitor] on abstract states
  (see [Simulation]) along every path of [main], and finds an invariant for each
  loop (see [Invariant]).

  [check_sound] proves Theorem A of the milestone 1 design for this checker.

  The checker also rejects code that the monitor cannot follow, such as pointers
  stored in memory. These restrictions are not needed by [check_sound], which is
  relative to what the monitor sees. They are there so that what it does not see
  is not silently accepted, and no theorem states that they are sufficient. *)

From compcert Require Import Coqlib Maps AST Values Memory Globalenvs Smallstep.
From compcert Require Import Ctypes Cop Clight.
From Verown Require Import Ownership ClightMonitor Simulation Invariant.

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

(** The outcome of checking the rest of the function from some point. [Weaken d ps]
  says that the invariant proposed for the loop at depth [d] does not hold, and
  would have to forget the variables [ps]. *)

Inductive answer : Type :=
  | Pass
  | Fail
  | Weaken (d: nat) (ps: list place).

Definition both (a b: answer) : answer := match a with Pass => b | _ => a end.
Definition guard (b: bool) (a: answer) : answer := if b then a else Fail.

Definition check_cont : Type := penv -> ledger -> answer.

Definition fail_cont : check_cont := fun _ _ => Fail.

Definition check_after {A} (r: outcome (A * ledger)) (K: A -> ledger -> answer) : answer :=
  match r with Ok (a, L) => K a L | Bad _ => Fail end.

(** What a call to a primitive does to the ledger, and the handle it returns. *)

Definition call_effect (E: penv) (sg: fsig) (a: expr) (al: list expr) : M (option handle) :=
  bind (use_places E (uses false a ++ flat_map (uses false) al)) (fun _ =>
  bind (pass (sig_params sg) (map (handle_of E) al)) (fun hl =>
  produce (sig_result sg) hl)).

(** Reaching the head of the loop at depth [d], whose invariant is [I]. *)

Definition back (d: nat) (I: penv * ledger) : check_cont := fun E L =>
  let m := match_states E L (fst I) (snd I) in
  match bad m with
  | nil => guard (instance (to_h m) (to_r m) E L (fst I) (snd I)) Pass
  | ps => Weaken d ps
  end.

(** Look for an invariant. [body I] checks the loop body from [I]. *)

Fixpoint iterate (fuel: nat) (d: nat) (body: penv * ledger -> answer)
                 (E: penv) (L: ledger) (I: penv * ledger) : answer :=
  match fuel with
  | O => Fail
  | S fuel' =>
      match both (back d I E L) (body I) with
      | Weaken d' ps =>
          if Nat.eqb d d' then iterate fuel' d body E L (forget ps (fst I) (snd I))
          else Weaken d' ps
      | a => a
      end
  end.

Definition max_iterations : nat := 50.

(** Keep [simpl] from unrolling the search. *)

Arguments iterate : simpl never.

(** [exec n sp e d s K Kb Kc] checks statement [s], at loop depth [d], looking [n]
  times for the invariant of each loop, where [K], [Kb] and [Kc] check what follows its normal end, [break] and [continue]. *)

Fixpoint exec (n: nat) (sp: spec) (e: env) (d: nat) (s: statement) (K Kb Kc: check_cont) : check_cont :=
  fun E L =>
  match s with
  | Sskip => K E L
  | Sset id a =>
      guard (plain e false a && single E a)
      (check_after (use_places E (uses false a) L)
                   (fun _ => K (set_temp id (handle_of E a) E)))
  | Sassign a1 a2 =>
      guard (plain e true a1 && plain e false a2 && converts (typeof a1) a2
             && single E a2 && store_ok E e a1 a2)
      (check_after (use_places E (accessed a1 ++ uses true a1 ++ uses false a2) L)
                   (fun _ => K (assign_place E e a1 a2)))
  | Scall optid a al =>
      match callee sp e a with
      | None => Fail
      | Some sg =>
          guard (Nat.eqb (length (sig_params sg)) (length al)
                 && forallb (plain e false) al && forallb (single E) al
                 && match sig_out sg with
                    | None => true
                    | Some i => match out_var e al i with Some _ => true | None => false end
                    end)
          (check_after (call_effect E sg a al L)
                       (fun res => K (set_opt optid (snd (deliver sg E e al res))
                                              (fst (deliver sg E e al res)))))
      end
  | Ssequence s1 s2 => exec n sp e d s1 (exec n sp e d s2 K Kb Kc) Kb Kc E L
  | Sifthenelse a s1 s2 =>
      guard (plain e false a)
      (check_after (use_places E (tested a ++ uses false a) L)
                   (fun _ L' => both (exec n sp e d s1 K Kb Kc E L')
                                     (exec n sp e d s2 K Kb Kc E L')))
  | Sloop s1 s2 =>
      iterate n d (fun I =>
        let next := exec n sp e (S d) s2 (back d I) K fail_cont in
        exec n sp e (S d) s1 next K next (fst I) (snd I))
      E L (E, trim E L)
  | Sbreak => Kb E L
  | Scontinue => Kc E L
  | Sreturn None => Pass
  | Sreturn (Some a) =>
      guard (plain e false a)
      (check_after (use_places E (uses false a) L) (fun _ _ => Pass))
  | _ => Fail
  end.

(** The checker only needs to know which variables are local. *)

Fixpoint locals (vars: list (ident * type)) (e: env) : env :=
  match vars with
  | nil => e
  | (id, ty) :: vars' => locals vars' (PTree.set id (1%positive, ty) e)
  end.

Definition check_function (sp: spec) (f: function) : bool :=
  match exec max_iterations sp (locals (fn_vars f) empty_env) O (fn_body f)
             (fun _ _ => Pass) fail_cont fail_cont penv_empty ledger_init with
  | Pass => true
  | _ => false
  end.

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

(** ** The invariant of the soundness proof *)

Section SOUNDNESS.

Variable n: nat.
Variable sp: spec.
Variable e0: env.     (**r the environment used by the checker *)

(** What the checker verified about a loop: from the invariant [I], the body is
  accepted, where [K] is what follows the loop. *)

Definition loop_next (d: nat) (s2: statement) (K: check_cont) (I: penv * ledger) : check_cont :=
  exec n sp e0 (S d) s2 (back d I) K fail_cont.

Definition loop_accepted (d: nat) (s1 s2: statement) (K: check_cont) (I: penv * ledger) : Prop :=
  let next := loop_next d s2 K I in
  exec n sp e0 (S d) s1 next K next (fst I) (snd I) = Pass.

(** [follows k K Kb Kc]: the checks [K], [Kb] and [Kc] cover what continuation [k]
  does after a normal end, a [break] and a [continue]. *)

Inductive follows : cont -> check_cont -> check_cont -> check_cont -> Prop :=
  | follows_stop: forall K,
      follows Kstop K fail_cont fail_cont
  | follows_seq: forall d s k K Kb Kc,
      follows k K Kb Kc ->
      follows (Kseq s k) (exec n sp e0 d s K Kb Kc) Kb Kc
  | follows_loop1: forall d s1 s2 k K Kb Kc I,
      follows k K Kb Kc -> loop_accepted d s1 s2 K I ->
      follows (Kloop1 s1 s2 k) (loop_next d s2 K I) K (loop_next d s2 K I)
  | follows_loop2: forall d s1 s2 k K Kb Kc I,
      follows k K Kb Kc -> loop_accepted d s1 s2 K I ->
      follows (Kloop2 s1 s2 k) (back d I) K fail_cont.

(** The checker's state [(Ea, A)] stands for the real ghost state [(E, L)]. *)

Definition stands_for (Ea: penv) (A: ledger) (E: penv) (L: ledger) : Prop :=
  exists rh rr, rel rh rr A L /\ erel rh A Ea E.

(** While a primitive runs, the ghost frames mirror the pending Clight calls,
  down to the call made by [main]. *)

Inductive nested (L: ledger) : cont -> list frame -> Prop :=
  | nested_main: forall optid f e le k r E Ea A K Kb Kc,
      agree e0 e ->
      call_cont k = Kstop ->
      follows k K Kb Kc ->
      stands_for Ea A (set_opt optid r E) L ->
      K Ea A = Pass ->
      nested L (Kcall optid f e le k) (Primitive r :: Followed E :: nil)
  | nested_call: forall optid f e le k r r' fl,
      nested L (call_cont k) (Primitive r' :: fl) ->
      nested L (Kcall optid f e le k) (Primitive r :: Primitive r' :: fl).

Definition cont_of (s: state) : cont :=
  match s with State _ _ k _ _ _ => k | Callstate _ _ k _ => k | Returnstate _ k _ => k end.

Inductive good : mstate -> Prop :=
  | good_main: forall f s k e le m E al res L Ea A d K Kb Kc,
      agree e0 e ->
      call_cont k = Kstop ->
      follows k K Kb Kc ->
      stands_for Ea A E L ->
      exec n sp e0 d s K Kb Kc Ea A = Pass ->
      good (State f s k e le m, mk_ghost (Followed E) nil al res, L)
  | good_loop: forall f s1 s2 k e le m E al res L d K Kb Kc I,
      agree e0 e ->
      call_cont k = Kstop ->
      follows k K Kb Kc ->
      stands_for (fst I) (snd I) E L ->
      loop_accepted d s1 s2 K I ->
      good (State f (Sloop s1 s2) k e le m, mk_ghost (Followed E) nil al res, L)
  | good_primitive: forall s r fl al res L,
      nested L (call_cont (cont_of s)) (Primitive r :: fl) ->
      good (s, mk_ghost (Primitive r) fl al res, L)
  | good_done: forall v m E al res L,
      good (Returnstate v Kstop m, mk_ghost (Followed E) nil al res, L).

(** ** Reading the checker's answers *)

Lemma guard_pass: forall b a, guard b a = Pass -> b = true /\ a = Pass.
Proof. destruct b; simpl; intros; auto; discriminate. Qed.

Lemma both_pass: forall a b, both a b = Pass -> a = Pass /\ b = Pass.
Proof. destruct a; simpl; intros; auto; discriminate. Qed.

Lemma check_after_pass: forall A (r: outcome (A * ledger)) K,
  check_after r K = Pass -> exists a L, r = Ok (a, L) /\ K a L = Pass.
Proof.
  intros A [[a L] | v] K H; simpl in H; [eauto | discriminate].
Qed.

Lemma back_pass: forall d I Ea A E L,
  back d I Ea A = Pass -> stands_for Ea A E L -> stands_for (fst I) (snd I) E L.
Proof.
  unfold back; intros * B (rh & rr & R & X).
  destruct (bad _); try discriminate. apply guard_pass in B. destruct B as [B _].
  destruct (instance_sound _ _ _ _ _ _ _ _ _ _ B R X) as (rh' & rr' & R' & X').
  exists rh', rr'; auto.
Qed.

Lemma iterate_pass: forall d body E L fuel I, iterate fuel d body E L I = Pass ->
  exists I', back d I' E L = Pass /\ body I' = Pass.
Proof.
  induction fuel; intros I H. discriminate H.
  unfold iterate in H; fold iterate in H. destruct (both (back d I E L) (body I)) as [ | | d' ps] eqn:B; try discriminate.
- apply both_pass in B. eauto.
- destruct (Nat.eqb d d'); try discriminate. eauto.
Qed.

Ltac split_checks :=
  repeat match goal with
  | H: _ && _ = true |- _ => apply andb_true_iff in H; destruct H
  | H: guard _ _ = Pass |- _ => apply guard_pass in H; destruct H
  | H: both _ _ = Pass |- _ => apply both_pass in H; destruct H
  | H: check_after _ _ = Pass |- _ =>
      apply check_after_pass in H; destruct H as (?x & ?A' & ?ABS & H)
  end.

(** ** Simulation of statements *)

Lemma sim_use_places: forall rh rr A L Ea E l,
  rel rh rr A L -> erel rh A Ea E ->
  simulates rh rr A L any (use_places Ea l) (use_places E l).
Proof.
  intros. apply sim_use_all; auto. apply erel_lookups; auto.
Qed.

(** If the abstract uses succeed, so do the real ones. *)

Lemma uses_ok: forall Ea A E L l x A',
  stands_for Ea A E L -> use_places Ea l A = Ok (x, A') ->
  exists L' rh rr, use_places E l L = Ok (tt, L') /\ rel rh rr A' L' /\ erel rh A' Ea E.
Proof.
  intros * (rh & rr & R & X) U.
  destruct (sim_use_places _ _ _ _ _ _ l R X _ _ U) as (rh' & rr' & [] & L' & P & Q & LT & _).
  exists L', rh', rr'; eauto using erel_later.
Qed.

Lemma call_ok: forall Ea A E L sg a al x A',
  stands_for Ea A E L -> forallb (single Ea) al = true ->
  call_effect Ea sg a al A = Ok (x, A') ->
  exists y L' rh rr, call_effect E sg a al L = Ok (y, L')
    /\ rel rh rr A' L' /\ erel rh A' Ea E /\ vrel rh A' x y.
Proof.
  intros * (rh & rr & R & X) S C.
  assert (SIM: simulates rh rr A L vrel (call_effect Ea sg a al) (call_effect E sg a al)).
  { unfold call_effect. eapply sim_bind. eapply sim_use_places; eauto.
    intros. eapply sim_bind. eapply sim_pass; eauto.
    apply vrel_handles; auto. eapply erel_later; eauto.
    intros. eapply sim_produce; eauto. }
  destruct (SIM _ _ C) as (rh' & rr' & y & L' & P & Q & LT & V).
  exists y, L', rh', rr'; eauto using erel_later.
Qed.

Lemma ghost_step_main: forall E fl al res s,
  ghost_step sp (mk_ghost (Followed E) fl al res) s
  = followed_step sp (mk_ghost (Followed E) fl al res) E s.
Proof. reflexivity. Qed.

Lemma ghost_step_primitive: forall r fl al res s,
  ghost_step sp (mk_ghost (Primitive r) fl al res) s
  = ret (primitive_step (mk_ghost (Primitive r) fl al res) s).
Proof. reflexivity. Qed.

Lemma ghost_call: forall g E f optid a al k e le m sg L y L',
  callee sp e a = Some sg ->
  call_effect E sg a al L = Ok (y, L') ->
  followed_step sp g E (State f (Scall optid a al) k e le m) L =
  Ok (enter (stay g (fst (deliver sg E e al y))) (Primitive (snd (deliver sg E e al y))) nil, L').
Proof.
  intros * C P. simpl. rewrite C. unfold call_effect, bind in *.
  destruct (use_places _ _ L) as [[? ?] | ]; try discriminate.
  destruct (pass _ _ _) as [[? ?] | ]; try discriminate.
  rewrite P. destruct (deliver sg E e al y); auto.
Qed.

(** ** In a good state, the next step is not a violation *)

Lemma good_no_violation: forall s g L v,
  good (s, g, L) -> ghost_step sp g s L <> Bad v.
Proof.
  intros s g L v G. inv G;
    [ rewrite ghost_step_main | rewrite ghost_step_main; discriminate
    | rewrite ghost_step_primitive; discriminate
    | rewrite ghost_step_main; discriminate ].
  match goal with X: agree _ _ |- _ => rename X into AG end.
  match goal with X: stands_for _ _ _ _ |- _ => rename X into SF end.
  match goal with X: exec _ _ _ _ _ _ _ _ _ _ = Pass |- _ => rename X into C end.
  destruct s0; simpl in C; try discriminate.
- split_checks. destruct (uses_ok _ _ _ _ _ _ _ SF ABS) as (L' & rh & rr & U & _).
  simpl. unfold bind, ret. rewrite U. discriminate.
- split_checks. destruct (uses_ok _ _ _ _ _ _ _ SF ABS) as (L' & rh & rr & U & _).
  simpl. unfold bind, ret. rewrite U. discriminate.
- destruct (callee sp e0 e1) as [sg | ] eqn:CE; try discriminate.
  rewrite (agree_callee _ _ _ _ AG) in CE. split_checks.
  match goal with S: forallb (single _) _ = true |- _ =>
    destruct (call_ok _ _ _ _ _ _ _ _ _ SF S ABS) as (y & L' & rh & rr & U & _) end.
  rewrite (ghost_call _ _ _ _ _ _ _ _ _ _ _ _ _ _ CE U). discriminate.
- split_checks. destruct (uses_ok _ _ _ _ _ _ _ SF ABS) as (L' & rh & rr & U & _).
  simpl. unfold bind, ret. rewrite U. discriminate.
- destruct o; simpl; [ | discriminate].
  split_checks. destruct (uses_ok _ _ _ _ _ _ _ SF ABS) as (L' & rh & rr & U & _).
  unfold bind, ret. rewrite U. discriminate.
Qed.

(** ** Good states are preserved *)

Lemma good_step: forall ge ms t ms',
  good ms -> mstep sp ge ms t ms' -> good ms'.
Proof.
  intros ge ms t ms' G S. inv S.
  match goal with X: step2 _ _ _ _ |- _ => rename X into ST end.
  match goal with X: ghost_step _ _ _ _ = _ |- _ => rename X into GS end.
  inv G; [ rewrite ghost_step_main in GS | rewrite ghost_step_main in GS
         | rewrite ghost_step_primitive in GS | rewrite ghost_step_main in GS ].
- (* main *)
  match goal with X: agree _ _ |- _ => rename X into AG end.
  match goal with X: stands_for _ _ _ _ |- _ => rename X into SF end.
  match goal with X: follows _ _ _ _ |- _ => rename X into F end.
  match goal with X: exec _ _ _ _ _ _ _ _ _ _ = Pass |- _ => rename X into C end.
  match goal with X: call_cont _ = Kstop |- _ => rename X into CK end.
  inv ST; try (match goal with X: _ \/ _ |- _ => destruct X; subst end);
  simpl in C; try discriminate C.
  + (* assign *)
    split_checks. destruct (uses_ok _ _ _ _ _ _ _ SF ABS) as (L1 & rh & rr & U & R & X).
    simpl in GS. unfold bind, ret in GS. rewrite U in GS. inv GS.
    eapply good_main with (d := d); eauto. exists rh, rr; split; auto.
    rewrite <- (agree_assign_place _ _ _ _ _ AG). apply erel_assign_place; auto.
  + (* set *)
    split_checks. destruct (uses_ok _ _ _ _ _ _ _ SF ABS) as (L1 & rh & rr & U & R & X).
    simpl in GS. unfold bind, ret in GS. rewrite U in GS. inv GS.
    eapply good_main with (d := d); eauto. exists rh, rr; split; auto.
    apply erel_set_temp; auto. apply vrel_handle_of; auto.
  + (* call *)
    destruct (callee sp e0 a) as [sg | ] eqn:CE; try discriminate C.
    rewrite (agree_callee _ _ _ _ AG) in CE. split_checks.
    match goal with S: forallb (single _) _ = true |- _ =>
      destruct (call_ok _ _ _ _ _ _ _ _ _ SF S ABS) as (y & L1 & rh & rr & U & R & X & V) end.
    rewrite (ghost_call _ _ _ _ _ _ _ _ _ _ _ _ _ _ CE U) in GS. inv GS.
    unfold enter; simpl. apply good_primitive. simpl.
    destruct (erel_deliver _ _ sg _ _ e0 al0 _ _ X V) as [V1 V2].
    rewrite <- (agree_deliver _ _ _ _ _ _ AG).
    eapply nested_main; eauto. exists rh, rr; split; auto. apply erel_set_opt; eauto.
  + (* sequence *)
    inv GS. eapply good_main; eauto. constructor; eauto.
  + (* skip; next statement *)
    inv GS. inv F. eapply good_main; eauto.
  + (* continue in a sequence *)
    inv GS. inv F. eapply good_main with (d := d); eauto.
  + (* break in a sequence *)
    inv GS. inv F. eapply good_main with (d := d); eauto.
  + (* if *)
    split_checks. destruct (uses_ok _ _ _ _ _ _ _ SF ABS) as (L1 & rh & rr & U & R & X).
    simpl in GS. unfold bind, ret in GS. rewrite U in GS. inv GS.
    destruct b; (eapply good_main with (d := d); eauto; exists rh, rr; auto).
  + (* loop: enter the body from the invariant *)
    inv GS. apply iterate_pass in C. destruct C as (I & B & C).
    eapply good_main with (d := S d) (Ea := fst I) (A := snd I); eauto.
    econstructor; eauto. eapply back_pass; eauto.
  + (* end of the body *)
    inv GS. inv F. eapply good_main with (d := S d0); eauto. econstructor; eauto.
  + (* continue *)
    inv GS. inv F. eapply good_main with (d := S d0); eauto. econstructor; eauto.
  + (* break out of the body *)
    inv GS. inv F. eapply good_main with (d := d); eauto.
  + (* back to the loop head *)
    inv GS. inv F. eapply good_loop; eauto. eapply back_pass; eauto.
  + (* break out of the increment *)
    inv GS. inv F. eapply good_main with (d := d); eauto.
  + (* return without a value *)
    inv GS. rewrite CK. constructor.
  + (* return with a value *)
    split_checks. destruct (uses_ok _ _ _ _ _ _ _ SF ABS) as (L1 & rh & rr & U & R & X).
    simpl in GS. unfold bind, ret in GS. rewrite U in GS. inv GS. rewrite CK. constructor.
  + (* end of the function *)
    inv GS. match goal with X: is_call_cont _ |- _ => apply call_cont_id in X end.
    replace k with Kstop by congruence. constructor.
  + inv F.
  + inv F.
  + inv F.
- (* at a loop head, in the invariant *)
  inv ST; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end).
  inv GS. eapply good_main with (Ea := fst I) (A := snd I); eauto.
  econstructor; eauto.
- (* inside a primitive *)
  match goal with X: nested _ _ _ |- _ => rename X into N end.
  inv ST; try (match goal with X: _ \/ _ |- _ => destruct X; subst end);
  simpl in GS; inv GS; simpl in N;
  try (apply good_primitive; simpl; exact N).
  + (* call *)
    unfold enter; simpl. apply good_primitive. simpl. apply nested_call; auto.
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
    * eapply good_main with (d := O); eauto.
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

Lemma stands_for_init: stands_for penv_empty ledger_init penv_empty ledger_init.
Proof.
  exists (fun h => h), (fun r => r). split.
- constructor; auto using inv_init, inv_bounded; simpl; intros;
  try (rewrite PTree.gempty in *; discriminate).
- intros [i | i]; simpl; rewrite PTree.gempty; reflexivity.
Qed.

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
  unfold check_function in C. destruct (exec _ _ _ _ _ _ _ _ _ _) eqn:X; try discriminate.
  inv S.
- discriminate V.
- match goal with X: mstep _ _ _ _ _ |- _ => inv X end.
  match goal with X: ghost_step _ _ _ _ = Ok _ |- _ => inv X end.
  match goal with X: step2 _ _ _ _ |- _ => inv X end.
  match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end.
  match goal with X: star _ _ _ _ _ |- _ =>
    eapply good_star with (n := max_iterations) (sp := sp) (e0 := locals (fn_vars f) empty_env) in X end.
  + eapply good_no_violation; eauto.
  + replace (bind_params (fn_params f) nil penv_empty) with penv_empty
      by (destruct (fn_params f) as [ | [? ?] ?]; auto).
    eapply good_main; eauto using stands_for_init. 
    eapply agree_alloc; eauto. intro; tauto.
    apply follows_stop.
Qed.
