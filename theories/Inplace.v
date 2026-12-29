(** * Functions that change the container of their caller

  A function such as [bool push(struct buffer *b, char c)] stores new memory in [b->data], and releases the old one. The monitor does not follow what is behind a pointer.
  So here the checker reads the function in another way: as if the structure was a local variable [b], that holds something when the function starts, and that is written [b.data] in place of
  [b->data]. Then the checker follows what the function stores there and releases, as for the buffers in a caller. Before each [return], what the variable holds is used once more. So it
  must not have been released.

  The function itself does not change. The monitor only looks at a statement, and never at memory: so it can watch a run through the statements that are written in the other way.
  [watched_in_place] says that in every run of the function, whatever its arguments are, it never sees a violation.

  What the function does with the memory of its caller is proved elsewhere, for the function as it is: see [Bodies], [Inside], [Filling] and [Renewals]. *)

From compcert Require Import Coqlib Maps AST Integers Values Memory Globalenvs Events.
From compcert Require Import Smallstep Ctypes Cop Clight.
From Verown Require Import Loose Outline Frames.
From Verown Require Import Ownership ClightMonitor Numbers Contract Simulation Checker.
From Verown Require Strays Leaks.
Local Open Scope list_scope.

(** ** Writing it in the other way *)

Section REWRITE.

Variable b: ident.               (**r the parameter, and the name of the variable *)
Variable ending: statement.      (**r what is done before each [return] *)

Fixpoint placed (a: expr) : expr :=
  match a with
  | Etempvar x t => if peq x b then match t with Tpointer ty _ => Eaddrof (Evar b ty) t | _ => a end else a
  | Ederef (Etempvar x t1 as a1) t => if peq x b then Evar b t else a
  | Ederef a1 t => Ederef (placed a1) t
  | Eaddrof a1 t => Eaddrof (placed a1) t
  | Eunop op a1 t => Eunop op (placed a1) t
  | Ebinop op a1 a2 t => Ebinop op (placed a1) (placed a2) t
  | Ecast a1 t => Ecast (placed a1) t
  | Efield a1 i t => Efield (placed a1) i t
  | _ => a
  end.

Definition finish (oa: option expr) : statement := Ssequence ending (Sreturn (option_map placed oa)).

Fixpoint rewritten (s: statement) : statement :=
  match s with
  | Sassign a1 a2 => Sassign (placed a1) (placed a2)
  | Sset x a => Sset x (placed a)
  | Scall o a al => Scall o (placed a) (map placed al)
  | Sbuiltin o ef tys al => Sbuiltin o ef tys (map placed al)
  | Ssequence s1 s2 => Ssequence (rewritten s1) (rewritten s2)
  | Sifthenelse a s1 s2 => Sifthenelse (placed a) (rewritten s1) (rewritten s2)
  | Sloop s1 s2 => Sloop (rewritten s1) (rewritten s2)
  | Sreturn oa => finish oa
  | Sswitch a sl => Sswitch (placed a) (rewritten_cases sl)
  | Slabel l s => Slabel l (rewritten s)
  | _ => s
  end
with rewritten_cases (sl: labeled_statements) : labeled_statements :=
  match sl with LSnil => LSnil | LScons o s sl => LScons o (rewritten s) (rewritten_cases sl) end.

(** The other names in the function must not mean the variable, and the parameter must not change. *)

Fixpoint unnamed (a: expr) : bool :=
  match a with
  | Evar x _ => negb (Pos.eqb x b)
  | Ederef a _ | Eaddrof a _ | Eunop _ a _ | Ecast a _ | Efield a _ _ => unnamed a
  | Ebinop _ a1 a2 _ => unnamed a1 && unnamed a2
  | _ => true
  end.

Definition other (o: option ident) : bool := match o with Some x => negb (Pos.eqb x b) | None => true end.

Fixpoint unchanged (s: statement) : bool :=
  forallb unnamed (exprs_of s) &&
  match s with
  | Sset x _ => other (Some x)
  | Scall o _ _ => other o
  | Sbuiltin o _ _ al => other o && forallb unnamed al
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => unchanged s1 && unchanged s2
  | Sswitch _ sl => unchanged_cases sl
  | Slabel _ s => unchanged s
  | _ => true
  end
with unchanged_cases (sl: labeled_statements) : bool :=
  match sl with LSnil => true | LScons _ s sl => unchanged s && unchanged_cases sl end.

Variable ty: type.

Definition function_in_place (f: function) : function :=
  {| fn_return := fn_return f; fn_callconv := fn_callconv f; fn_params := fn_params f; fn_vars := fn_vars f ++ (b, ty) :: nil; fn_temps := fn_temps f;
     fn_body := Ssequence (rewritten (fn_body f)) (finish None) |}.

End REWRITE.

(** The structure, and its pointer. *)

Definition pointer_in (ce: composite_env) (ty: type) : option (ident * type) :=
  match ty with
  | Tstruct id _ => match ce!id with
      | Some co => match filter (fun m => is_pointer (type_member m)) (co_members co) with m :: _ => Some (name_member m, type_member m) | nil => None end
      | None => None end
  | _ => None
  end.

Record place_of_caller : Type := mk_place { called: ident; struct: type; held: expr }.

Definition place_in (ce: composite_env) (f: function) (sg: fsig) : option place_of_caller :=
  match sig_out sg with
  | None => None
  | Some n => match nth_error (fn_params f) n with
      | Some (b, Tpointer ty _) =>
          match pointer_in ce ty with
          | Some (x, tx) =>
              if unchanged b (fn_body f) && forallb (fun y => negb (Pos.eqb (fst y) b)) (fn_vars f)
              then Some (mk_place b ty (Efield (Evar b ty) x tx)) else None
          | None => None end
      | _ => None end
  end.

Definition byte : type := Tint I8 Signed noattr.

(** This uses what the variable holds. *)

Definition still_there (w: place_of_caller) : statement := Sifthenelse (Ederef (held w) byte) Sskip Sskip.

Definition seen_function (w: place_of_caller) (f: function) : function := function_in_place (called w) (still_there w) (struct w) f.

(** What the variable holds in the beginning. With [out], that is nothing. *)

Definition held_at_first (w: place_of_caller) (sg: fsig) : penv * ledger :=
  match sig_out sg with
  | Some n => match nth_error (sig_params sg) n with
      | Some PDrop => match acquire ledger_init with Ok (h, L) => (set_var (called w) h penv_empty, L) | Bad _ => (penv_empty, ledger_init) end
      | _ => (penv_empty, ledger_init) end
  | None => (penv_empty, ledger_init) end.

Definition check_in_place (n: nat) (sp cl: spec) (pt: outlook) (f: function) (sg: fsig) : answer :=
  match place_in (structures pt) f sg with
  | None => Fail (mk_error UnknownPointer None penv_empty ledger_init)
  | Some w =>
      let f' := seen_function w f in
      let e := locals (fn_vars f') empty_env in
      let start := held_at_first w sg in
      let R := returns RNone None in
      exec (mk_job n sp cl pt e (all_places f') (hidden_in sp e (fn_body f')) true
                   (marks_of sp cl e (fn_body f') (param_marks (fn_params f') nil)) None R)
           O true (fn_body f') (fun _ => R None) fail_cont fail_cont (fst start) (snd start)
  end.

(** ** Other searches

  Nothing is proved about these. They look for two more mistakes in the functions that [check_in_place] accepts. *)

(** The only field that is a pointer, if all others are numbers. *)

Definition only_pointer (ce: composite_env) (ty: type) : option ident :=
  match ty with
  | Tstruct id _ => match ce!id with
      | Some co => match filter (fun m => negb (numbers_only ce 20 (type_member m))) (co_members co) with
                   | m :: nil => if is_pointer (type_member m) then Some (name_member m) else None | _ => None end
      | None => None end
  | _ => None
  end.

Definition container_field (ce: composite_env) (f: function) (n: nat) : option (ident * ident) :=
  match nth_error (fn_params f) n with
  | Some (b, Tpointer ty _) => option_map (fun x => (b, x)) (only_pointer ce ty)
  | _ => None end.

(** A name that nothing else has. *)

Definition fresh_name (sp cl: spec) (f: function) : ident :=
  let top := fold_left (fun m (x: ident) => Pos.max m x) in
  Pos.succ (top (map fst (PTree.elements sp)) (top (map fst (PTree.elements cl)) (top (map fst (fn_params f ++ fn_vars f ++ fn_temps f)) 1%positive))).

Definition taking (g: ident) (a: expr) : statement :=
  Scall None (Evar g (Tfunction (typeof a :: nil) Tvoid cc_default)) (a :: nil).

(** What is stored in the container is for the caller to release. So it must be possible to release it: not a string literal, or [t + 1].
  In place of [b->data = a] this says [taking g a], for [Strays]. *)

Fixpoint handed (b x g: ident) (s: statement) : statement :=
  match s with
  | Sassign (Efield (Ederef (Etempvar b' _) _) x' _) a => if peq b' b && peq x' x then taking g a else s
  | Ssequence s1 s2 => Ssequence (handed b x g s1) (handed b x g s2)
  | Sifthenelse a s1 s2 => Sifthenelse a (handed b x g s1) (handed b x g s2)
  | Sloop s1 s2 => Sloop (handed b x g s1) (handed b x g s2)
  | Sswitch a sl => Sswitch a (handed_cases b x g sl)
  | Slabel l s => Slabel l (handed b x g s)
  | _ => s
  end
with handed_cases (b x g: ident) (sl: labeled_statements) : labeled_statements :=
  match sl with LSnil => LSnil | LScons o s sl => LScons o (handed b x g s) (handed_cases b x g sl) end.

Definition with_body (f: function) (vars: list (ident * type)) (temps: list (ident * type)) (s: statement) : function :=
  {| fn_return := fn_return f; fn_callconv := fn_callconv f; fn_params := fn_params f; fn_vars := vars; fn_temps := temps; fn_body := s |}.

Definition gives_new (sg: fsig) : bool := match sig_result sg with ROwned => true | _ => false end.

Definition stores_stray (sp cl: spec) (p: program) (f: function) (sg: fsig) : option (reason * statement) :=
  match sig_out sg with
  | Some n => match container_field (prog_comp_env p) f n with
      | Some (b, x) =>
          if gives_new sg then
            let g := fresh_name sp cl f in
            Strays.releases_stray_to (fun x => peq x g || Strays.no_body p x) (PTree.set g (mk_fsig (PDrop :: nil) RNone) sp) cl p
              (with_body f (fn_vars f) (fn_temps f) (handed b x g (fn_body f))) sg
          else None
      | None => None end
  | None => None end.

(** What the function allocates, and does not release or leave in the container, is a leak. For this search, the container holds something new at first if the
  function gets something in it. If the caller gets something back, a [return] gives it away. *)

Definition leaks_in_place (sp cl: spec) (p: program) (f: function) (sg: fsig) : Leaks.finding :=
  match place_in (prog_comp_env p) f sg with
  | None => Leaks.Leaky (Leaks.mk_leak Leaks.NotFollowed None None)
  | Some w =>
      let g := fresh_name sp cl f in let g1 := Pos.succ g in let t := Pos.succ g1 in
      let ty := typeof (held w) in
      let sp' := PTree.set g (mk_fsig (PDrop :: nil) RNone) (PTree.set g1 (mk_fsig nil ROwned) sp) in
      let ending := if gives_new sg then taking g (held w) else Sskip in
      let first := match sig_out sg with
        | Some n => match nth_error (sig_params sg) n with
            | Some PDrop => Ssequence (Scall (Some t) (Evar g1 (Tfunction nil ty cc_default)) nil) (Sassign (held w) (Etempvar t ty))
            | _ => Sskip end
        | None => Sskip end in
      let f' := function_in_place (called w) ending (struct w) f in
      Leaks.walk_own sp' cl (pointed cl p) (with_body f (fn_vars f') ((t, ty) :: fn_temps f) (Ssequence first (fn_body f'))) sg
  end.

(** ** Watching a run in this way *)

(** Steps of the monitor, along the control flow only. *)

Inductive watched (sp: spec) (ge: genv) : mstate -> mstate -> Prop :=
  | watched_refl: forall ms, watched sp ge ms ms
  | watched_step: forall s g L s1 g1 L1 ms, outline ge s s1 -> ghost_step ge sp g s L = Ok (g1, L1) ->
      watched sp ge (s1, g1, L1) ms -> watched sp ge (s, g, L) ms.

Lemma watched_trans: forall sp ge a b c, watched sp ge a b -> watched sp ge b c -> watched sp ge a c.
Proof. induction 1; auto. intros. econstructor; eauto. Qed.

Section SEEN.

Variable Base: cont.             (**r what comes after the call *)
Hypothesis BASE: is_call_cont Base.
Variable w: place_of_caller.
Variable f: function.

Local Notation b := (called w).
Local Notation f' := (seen_function w f).
Local Notation put := (placed b).
Local Notation re := (rewritten b (still_there w)).
Local Notation last := (finish b (still_there w) None).

Definition with_place (e: env) : env := PTree.set b (1%positive, struct w) e.

(** What is left of the function itself, and what is left while it calls another one. *)

Inductive rest : cont -> cont -> Prop :=
  | rest_end: rest Base (Kseq last Base)
  | rest_seq: forall s k k', rest k k' -> rest (Kseq s k) (Kseq (re s) k')
  | rest_loop1: forall s1 s2 k k', rest k k' -> rest (Kloop1 s1 s2 k) (Kloop1 (re s1) (re s2) k')
  | rest_loop2: forall s1 s2 k k', rest k k' -> rest (Kloop2 s1 s2 k) (Kloop2 (re s1) (re s2) k')
  | rest_switch: forall k k', rest k k' -> rest (Kswitch k) (Kswitch k').

Inductive above : cont -> cont -> Prop :=
  | above_first: forall o e le k k', rest k k' -> above (Kcall o f e le k) (Kcall o f' (with_place e) le k')
  | above_call: forall o g e le k k', above k k' -> above (Kcall o g e le k) (Kcall o g e le k')
  | above_seq: forall s k k', above k k' -> above (Kseq s k) (Kseq s k')
  | above_loop1: forall s1 s2 k k', above k k' -> above (Kloop1 s1 s2 k) (Kloop1 s1 s2 k')
  | above_loop2: forall s1 s2 k k', above k k' -> above (Kloop2 s1 s2 k) (Kloop2 s1 s2 k')
  | above_switch: forall k k', above k k' -> above (Kswitch k) (Kswitch k').

Inductive seen_as : state -> state -> Prop :=
  | seen_here: forall s k k' e le m, rest k k' -> seen_as (State f s k e le m) (State f' (re s) k' (with_place e) le m)
  | seen_above: forall g s k k' e le m, above k k' -> seen_as (State g s k e le m) (State g s k' e le m)
  | seen_call: forall fd vl k k' m, above k k' -> seen_as (Callstate fd vl k m) (Callstate fd vl k' m)
  | seen_return: forall v k k' m, above k k' -> seen_as (Returnstate v k m) (Returnstate v k' m)
  | seen_done: forall v v' m, seen_as (Returnstate v Base m) (Returnstate v' Base m).

(** *** Continuations *)

Lemma rest_call_cont: forall k k', rest k k' -> call_cont k = Base /\ call_cont k' = Base.
Proof using BASE. induction 1; simpl; auto using call_cont_id. Qed.

Lemma above_call_cont: forall k k', above k k' -> above (call_cont k) (call_cont k').
Proof using. induction 1; simpl; auto; constructor; auto. Qed.

Lemma above_is_call: forall k k', above k k' -> is_call_cont k -> is_call_cont k'.
Proof using. destruct 1; simpl; auto. Qed.

Fixpoint depth (k: cont) : nat :=
  match k with Kstop => O | Kseq _ k | Kloop1 _ _ k | Kloop2 _ _ k | Kswitch k | Kcall _ _ _ _ k => S (depth k) end.

Lemma rest_deeper: forall k k', rest k k' -> (depth Base < depth k')%nat.
Proof using. induction 1; simpl; lia. Qed.

Lemma above_deeper: forall k k', above k k' -> (depth Base < depth k')%nat.
Proof using. induction 1; simpl; try lia. match goal with X: rest _ _ |- _ => apply rest_deeper in X end. lia. Qed.

Lemma above_not_base: forall k k', above k k' -> k' <> Base.
Proof using. intros * A E. apply above_deeper in A. rewrite E in A. lia. Qed.

(** The same label is found, or no label. *)

Definition both (R: statement -> statement) (S: cont -> cont -> Prop) (o o': option (statement * cont)) : Prop :=
  match o, o' with
  | Some (s, k), Some (s', k') => s' = R s /\ S k k'
  | None, None => True
  | _, _ => False end.

Lemma find_label_above: forall lbl s k k', above k k' ->
  both (fun s => s) above (find_label lbl s k) (find_label lbl s k')
with find_label_above_cases: forall lbl sl k k', above k k' ->
  both (fun s => s) above (find_label_ls lbl sl k) (find_label_ls lbl sl k').
Proof using.
- destruct s; intros k k' A; simpl; auto.
  + pose proof (find_label_above lbl s1 _ _ (above_seq s2 _ _ A)) as X. pose proof (find_label_above lbl s2 _ _ A).
    destruct (find_label lbl s1 (Kseq s2 k)) as [[? ?] | ], (find_label lbl s1 (Kseq s2 k')) as [[? ?] | ]; simpl in X; auto; contradiction.
  + pose proof (find_label_above lbl s1 _ _ A) as X. pose proof (find_label_above lbl s2 _ _ A).
    destruct (find_label lbl s1 k) as [[? ?] | ], (find_label lbl s1 k') as [[? ?] | ]; simpl in X; auto; contradiction.
  + pose proof (find_label_above lbl s1 _ _ (above_loop1 s1 s2 _ _ A)) as X.
    pose proof (find_label_above lbl s2 _ _ (above_loop2 s1 s2 _ _ A)).
    destruct (find_label lbl s1 (Kloop1 s1 s2 k)) as [[? ?] | ], (find_label lbl s1 (Kloop1 s1 s2 k')) as [[? ?] | ]; simpl in X; auto; contradiction.
  + apply find_label_above_cases. constructor. exact A.
  + destruct (ident_eq lbl l); [simpl; auto | apply find_label_above; exact A].
- destruct sl as [ | o s sl]; intros k k' A; simpl; auto.
  pose proof (find_label_above lbl s _ _ (above_seq (seq_of_labeled_statement sl) _ _ A)) as X.
  pose proof (find_label_above_cases lbl sl _ _ A).
  destruct (find_label lbl s (Kseq (seq_of_labeled_statement sl) k)) as [[? ?] | ],
           (find_label lbl s (Kseq (seq_of_labeled_statement sl) k')) as [[? ?] | ]; simpl in X; auto; contradiction.
Qed.

Lemma rewritten_seq: forall sl,
  seq_of_labeled_statement (rewritten_cases b (still_there w) sl) = re (seq_of_labeled_statement sl).
Proof using. induction sl; simpl; congruence. Qed.

Lemma find_label_rest: forall lbl s k k', rest k k' ->
  both re rest (find_label lbl s k) (find_label lbl (re s) k')
with find_label_rest_cases: forall lbl sl k k', rest k k' ->
  both re rest (find_label_ls lbl sl k) (find_label_ls lbl (rewritten_cases b (still_there w) sl) k').
Proof using.
- destruct s; intros k k' A; simpl; auto.
  + pose proof (find_label_rest lbl s1 _ _ (rest_seq s2 _ _ A)) as X. pose proof (find_label_rest lbl s2 _ _ A).
    destruct (find_label lbl s1 (Kseq s2 k)) as [[? ?] | ], (find_label lbl (re s1) (Kseq (re s2) k')) as [[? ?] | ]; simpl in X; auto; contradiction.
  + pose proof (find_label_rest lbl s1 _ _ A) as X. pose proof (find_label_rest lbl s2 _ _ A).
    destruct (find_label lbl s1 k) as [[? ?] | ], (find_label lbl (re s1) k') as [[? ?] | ]; simpl in X; auto; contradiction.
  + pose proof (find_label_rest lbl s1 _ _ (rest_loop1 s1 s2 _ _ A)) as X.
    pose proof (find_label_rest lbl s2 _ _ (rest_loop2 s1 s2 _ _ A)).
    destruct (find_label lbl s1 (Kloop1 s1 s2 k)) as [[? ?] | ], (find_label lbl (re s1) (Kloop1 (re s1) (re s2) k')) as [[? ?] | ]; simpl in X; auto; contradiction.
  + apply find_label_rest_cases. constructor. exact A.
  + destruct (ident_eq lbl l); [simpl; auto | apply find_label_rest; exact A].
- destruct sl as [ | o s sl]; intros k k' A; simpl; auto.
  pose proof (find_label_rest lbl s _ _ (rest_seq (seq_of_labeled_statement sl) _ _ A)) as X. rewrite <- rewritten_seq in X.
  pose proof (find_label_rest_cases lbl sl _ _ A).
  destruct (find_label lbl s (Kseq (seq_of_labeled_statement sl) k)) as [[? ?] | ],
           (find_label lbl (re s) (Kseq (seq_of_labeled_statement (rewritten_cases b (still_there w) sl)) k')) as [[? ?] | ]; simpl in X; auto; contradiction.
Qed.

Lemma select_rewritten: forall z sl,
  select_switch z (rewritten_cases b (still_there w) sl) = rewritten_cases b (still_there w) (select_switch z sl).
Proof using.
  intros z sl. unfold select_switch.
  assert (C: select_switch_case z (rewritten_cases b (still_there w) sl)
             = option_map (rewritten_cases b (still_there w)) (select_switch_case z sl)).
  { induction sl as [ | [ | ] ? ? IH]; simpl; auto. destruct (zeq _ _); auto. }
  rewrite C. destruct (select_switch_case z sl); simpl; auto.
  induction sl as [ | [ | ] ? ? IH]; simpl; auto. apply IH. simpl in C. destruct (zeq _ _); [discriminate | exact C].
Qed.

Lemma typeof_placed: forall a, typeof (put a) = typeof a.
Proof using.
  destruct a; simpl; auto.
- destruct (peq i b); auto. destruct t; auto.
- destruct a; simpl; auto. destruct (peq i b); auto.
Qed.

Lemma names_placed: forall ge e a vf, names ge e a vf -> names ge (with_place e) (put a) vf.
Proof using.
  intros * N i l t c E L. unfold with_place in L. rewrite PTree.gsspec in L. destruct (peq i b) as [ | NE]; [discriminate | ].
  apply (N i l t c); auto. destruct a; simpl in E; try discriminate; auto.
- destruct (peq i0 b); [destruct t0 | ]; discriminate.
- destruct a; try discriminate. destruct (peq i0 b); [inv E; congruence | discriminate].
Qed.

(** *** Steps *)

(** One or more steps of the other run. *)

Inductive more (ge: genv) : state -> state -> Prop :=
  | more_one: forall s s1, outline ge s s1 -> more ge s s1
  | more_then: forall s s1 s2, outline ge s s1 -> (forall v m, s1 <> Returnstate v Base m) -> more ge s1 s2 -> more ge s s2.

Lemma ending_steps: forall ge oa k' e le m v m', call_cont k' = Base ->
  (oa = None -> v = Vundef) ->
  more ge (State f' (finish b (still_there w) oa) k' e le m) (Returnstate v Base m').
Proof using.
  intros * CC V. unfold finish, still_there.
  eapply more_then; [apply out_seq | discriminate | ].
  eapply more_then; [apply (out_if ge f' _ Sskip Sskip _ e le m true) | discriminate | ].
  eapply more_then; [apply out_skip_seq | discriminate | ].
  apply more_one. rewrite <- CC. destruct oa; simpl; [constructor | rewrite (V eq_refl); constructor].
Qed.

Ltac left_of RS := inv RS;
  try (exfalso; pose proof BASE as NC; match goal with E: Base = _ |- _ => rewrite E in NC end; contradiction).

Lemma seen_step: forall ge s s1 s', seen_as s s' -> outline ge s s1 -> (forall v m, s <> Returnstate v Base m) ->
  exists s1', more ge s' s1' /\ seen_as s1 s1'.
Proof using BASE.
  assert (ONE: forall ge s s1 s1', outline ge s s1' -> seen_as s1 s1' -> exists s1', more ge s s1' /\ seen_as s1 s1').
  { intros. eexists. split; [apply more_one; eassumption | assumption]. }
  intros * SA ST NB. inv SA.
- match goal with X: rest _ _ |- _ => rename X into RS end.
  inv ST; simpl; try (eapply ONE; [solve [econstructor; eauto] | solve [repeat constructor; auto]]; fail).
  + eapply ONE; [eapply out_call; eauto using names_placed; rewrite typeof_placed; eassumption | ].
    constructor. constructor. exact RS.
  + left_of RS. eapply ONE; [apply out_skip_seq | constructor; auto].
  + left_of RS. eapply ONE; [apply out_continue_seq | apply (seen_here Scontinue); auto].
  + left_of RS. eapply ONE; [apply out_break_seq | apply (seen_here Sbreak); auto].
  + match goal with |- context [if ?c then _ else _] => eapply ONE; [apply (out_if ge f' _ _ _ _ _ _ _ c) | destruct c; constructor; auto] end.
  + left_of RS. eapply ONE; [ | apply seen_here; constructor; eassumption].
    match goal with X: _ \/ _ |- _ => destruct X; subst end; simpl; apply out_skip_or_continue_loop1; auto.
  + left_of RS. eapply ONE; [apply out_break_loop1 | apply (seen_here Sskip); auto].
  + left_of RS. eapply ONE; [apply out_skip_loop2 | apply (seen_here (Sloop _ _)); auto].
  + left_of RS. eapply ONE; [apply out_break_loop2 | apply (seen_here Sskip); auto].
  + destruct (rest_call_cont _ _ RS) as [C1 C2]. rewrite C1.
    eexists; split; [apply (ending_steps ge None) with (v := Vundef); auto | apply seen_done].
  + destruct (rest_call_cont _ _ RS) as [C1 C2]. rewrite C1.
    eexists; split; [apply (ending_steps ge (Some a)) with (v := v); auto; discriminate | apply seen_done].
  + assert (k = Base /\ k' = Kseq last Base) as [-> ->] by (inv RS; try contradiction; auto).
    eexists; split; [ | apply seen_done].
    eapply more_then; [apply out_skip_seq | discriminate | ].
    apply (ending_steps ge None) with (v := Vundef); auto using call_cont_id.
  + eapply ONE; [apply out_switch | ]. rewrite select_rewritten, rewritten_seq. constructor. constructor. auto.
  + left_of RS. eapply ONE; [ | apply (seen_here Sskip); eassumption].
    match goal with X: _ \/ _ |- _ => destruct X; subst end; simpl; apply out_skip_break_switch; auto.
  + left_of RS. eapply ONE; [apply out_continue_switch | apply (seen_here Scontinue); auto].
  + destruct (rest_call_cont _ _ RS) as [C1 C2].
    match goal with X: find_label _ _ _ = _ |- _ => rename X into FL end. rewrite C1 in FL.
    pose proof (find_label_rest lbl (fn_body f) _ _ rest_end) as X. rewrite FL in X.
    destruct (find_label lbl (re (fn_body f)) (Kseq last Base)) as [[s2 k2] | ] eqn:F2; [ | contradiction].
    destruct X as [-> X]. eapply ONE; [ | apply seen_here; exact X]. apply out_goto. rewrite C2. simpl. rewrite F2. reflexivity.
- match goal with X: above _ _ |- _ => rename X into AB end.
  inv ST; try (eapply ONE; [solve [econstructor; eauto] | solve [apply seen_above; repeat constructor; auto]]; fail);
    try (inv AB; eapply ONE; [solve [econstructor; eauto] | solve [apply seen_above; repeat constructor; auto]]; fail).
  + eapply ONE; [eapply out_call; eauto | ]. constructor. constructor. exact AB.
  + eapply ONE; [apply out_return_0 | ]. constructor. apply above_call_cont. exact AB.
  + eapply ONE; [apply out_return_1 | ]. constructor. apply above_call_cont. exact AB.
  + eapply ONE; [apply out_skip_call; eapply above_is_call; eauto | constructor; exact AB].
  + match goal with X: find_label _ _ _ = _ |- _ => rename X into FL end.
    pose proof (find_label_above lbl (fn_body g) _ _ (above_call_cont _ _ AB)) as X. rewrite FL in X.
    destruct (find_label lbl (fn_body g) (call_cont k')) as [[s2 k2] | ] eqn:F2; [ | contradiction].
    destruct X as [-> X]. eapply ONE; [apply out_goto; exact F2 | apply seen_above; exact X].
- match goal with X: above _ _ |- _ => rename X into AB end.
  inv ST; (eapply ONE; [solve [econstructor; eauto] | solve [constructor; auto]]).
- match goal with X: above _ _ |- _ => rename X into AB end.
  inv ST. inv AB; (eapply ONE; [apply out_returnstate | ]).
  + apply (seen_here Sskip). auto.
  + apply seen_above. auto.
- exfalso. eapply NB; reflexivity.
Qed.

End SEEN.

(** ** No run is seen to go wrong *)

Definition first_ghost (sg: fsig) (w: place_of_caller) : ghost := mk_ghost (Followed (fst (held_at_first w sg))) nil nil None.

(** Every run of a call of [f] can be watched in this way, until the call returns: and then the next step is not a violation, either. *)

Definition watched_in_place (sp: spec) (p: program) (f: function) (sg: fsig) : Prop :=
  exists w, place_in (prog_comp_env p) f sg = Some w /\
  forall k vargs m s, is_call_cont k -> run_to (globalenv p) k (Callstate (Internal f) vargs k m) s ->
    s = Callstate (Internal f) vargs k m \/
    exists e le m1 s' g L, function_entry2 (globalenv p) f vargs m e le m1
      /\ watched sp (globalenv p)
           (State (seen_function w f) (fn_body (seen_function w f)) k (with_place w e) le m1, first_ghost sg w, snd (held_at_first w sg))
           (s', g, L)
      /\ seen_as k w f s s'
      /\ forall v, ghost_step (globalenv p) sp g s' L <> Bad v.

Lemma locals_app: forall l1 l2 e, locals (l1 ++ l2) e = locals l2 (locals l1 e).
Proof. induction l1 as [ | [x t] l1 IH]; simpl; auto. Qed.

Lemma held_at_first_ok: forall w sg, exists rh rr,
  rel no_context rh rr (snd (held_at_first w sg)) (snd (held_at_first w sg))
  /\ erel rh (snd (held_at_first w sg)) (fst (held_at_first w sg)) (fst (held_at_first w sg)).
Proof.
  assert (NONE: exists rh rr, rel no_context rh rr ledger_init ledger_init /\ erel rh ledger_init penv_empty penv_empty).
  { do 2 eexists. split; [apply rel_init | ]. intros [i | i]; simpl; rewrite PTree.gempty; reflexivity. }
  intros. unfold held_at_first. destruct (sig_out sg) as [j | ]; [ | exact NONE].
  destruct (nth_error (sig_params sg) j) as [[] | ]; try exact NONE.
  destruct (acquire ledger_init) as [[h L] | v] eqn:AC; [ | exact NONE].
  destruct (sim_acquire _ _ _ _ _ rel_init _ _ AC) as (rh & rr & y & L' & AC' & R & _ & _ & V).
  assert (y = h /\ L' = L) as [-> ->] by (split; congruence). exists rh, rr. split; auto. simpl.
  apply erel_set_var; auto. intros [i | i]; simpl; rewrite PTree.gempty; reflexivity.
Qed.

Section WATCH.

Variable Base: cont.
Hypothesis BASE: is_call_cont Base.
Variable n: nat.
Variables (sp cl: spec).
Variable p: program.
Hypothesis CLAIMS: check_claims n sp cl p = true.

Local Notation good := (good_in Base true n sp cl p).
Local Notation ge := (globalenv p).

Lemma more_watched: forall s s1, more Base ge s s1 -> forall g L, good (s, g, L) -> (forall v m, s <> Returnstate v Base m) ->
  exists g1 L1, watched sp ge (s, g, L) (s1, g1, L1) /\ good (s1, g1, L1).
Proof using CLAIMS.
  assert (ONE: forall s s1 g L, outline ge s s1 -> good (s, g, L) -> (forall v m, s <> Returnstate v Base m) ->
            exists g1 L1, ghost_step ge sp g s L = Ok (g1, L1) /\ good (s1, g1, L1)).
  { intros * ST G NB. destruct (ghost_step ge sp g s L) as [[g1 L1] | v] eqn:GS.
    - do 2 eexists. split; eauto. eapply good_outline; eauto.
    - exfalso. eapply good_no_violation; eauto. }
  induction 1; intros * G NB.
- destruct (ONE _ _ _ _ H G NB) as (g1 & L1 & GS & G1). do 2 eexists. split; [ | exact G1].
  eapply watched_step; eauto. constructor.
- destruct (ONE _ _ _ _ H G NB) as (g1 & L1 & GS & G1). destruct (IHmore _ _ G1 H0) as (g2 & L2 & W & G2).
  do 2 eexists. split; [ | exact G2]. eapply watched_step; eauto.
Qed.

Lemma seen_not_done: forall w f s s', seen_as Base w f s s' -> (forall v m, s <> Returnstate v Base m) ->
  forall v m, s' <> Returnstate v Base m.
Proof using.
  intros * SA NB v m E. subst s'. inv SA.
- match goal with X: above _ _ _ _ _ |- _ => apply above_not_base in X end. congruence.
- eapply NB; reflexivity.
Qed.

End WATCH.

Theorem check_in_place_sound: forall n sp cl p f sg, check_claims n sp cl p = true ->
  passes (check_in_place n sp cl (pointed cl p) f sg) = true -> watched_in_place sp p f sg.
Proof.
  intros n sp cl p f sg CC CK. apply passes_pass in CK. unfold check_in_place in CK.
  change (structures (pointed cl p)) with (prog_comp_env p) in CK.
  destruct (place_in (prog_comp_env p) f sg) as [w | ] eqn:PL; [ | discriminate].
  exists w. split; auto. intros k vargs m s KC R.
  assert (X: s = Callstate (Internal f) vargs k m \/
    exists e le m1 s' g L, function_entry2 (globalenv p) f vargs m e le m1
      /\ watched sp (globalenv p)
           (State (seen_function w f) (fn_body (seen_function w f)) k (with_place w e) le m1, first_ghost sg w, snd (held_at_first w sg))
           (s', g, L)
      /\ seen_as k w f s s' /\ good_in k true n sp cl p (s', g, L)).
  { remember (Callstate (Internal f) vargs k m) as s0 eqn:S0. induction R as [ | s1 s2 t s3 R IH NR ST]; auto.
    right. apply loose_outline in ST.
    assert (NB: forall v m, s2 <> Returnstate v k m) by (intros v m0 E; apply NR; do 2 eexists; exact E).
    destruct (IH S0) as [-> | (e & le & m1 & s' & g & L & EN & W & SA & G)].
    - subst s1. inv ST. exists e, le, m1.
      assert (G0: good_in k true n sp cl p
        (State (seen_function w f) (fn_body (seen_function w f)) k (with_place w e) le m1, first_ghost sg w, snd (held_at_first w sg))).
      { destruct (held_at_first_ok w sg) as (rh & rr & RL & EL).
        eapply good_body with (i := true) (C := no_context) (R := returns RNone None) (d := O) (q := true)
          (e0 := locals (fn_vars (seen_function w f)) empty_env); [ | | | | exact CK].
        - simpl. rewrite locals_app. simpl. apply agree_set.
          match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end.
          eapply agree_alloc; eauto. intro; tauto.
        - rewrite call_cont_id by auto. constructor.
        - apply follows_end. auto.
        - exists rh, rr. split; auto. }
      assert (M: more k (globalenv p)
        (State (seen_function w f) (fn_body (seen_function w f)) k (with_place w e) le m1)
        (State (seen_function w f) (rewritten (called w) (still_there w) (fn_body f)) (Kseq (finish (called w) (still_there w) None) k) (with_place w e) le m1)).
      { apply more_one. apply out_seq. }
      destruct (more_watched k n sp cl p CC _ _ M _ _ G0 ltac:(discriminate)) as (g1 & L1 & W1 & G1).
      do 3 eexists. split; [eassumption | ]. split; [exact W1 | ]. split; auto. constructor. constructor.
    - destruct (seen_step k KC w f _ _ _ _ SA ST NB) as (s1' & M & SA').
      destruct (more_watched k n sp cl p CC _ _ M _ _ G (seen_not_done _ _ _ _ _ SA NB)) as (g1 & L1 & W1 & G1).
      exists e, le, m1, s1', g1, L1. split; [exact EN | ]. split; [eapply watched_trans; eauto | ]. split; auto. }
  destruct X as [X | (e & le & m1 & s' & g & L & X1 & X2 & X3 & X4)]; [left; exact X | right].
  exists e, le, m1, s', g, L. split; [exact X1 | ]. split; [exact X2 | ]. split; [exact X3 | ]. intros v. eapply good_no_violation; eauto.
Qed.
