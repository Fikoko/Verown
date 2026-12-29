(** * Functions of the program that call [realloc]

  [realloc] either returns new memory and has released the old one, or it returns [NULL] and has changed nothing. A signature cannot say this. So this pass writes both cases into the program:

<<
                                          if (?) {
                                            q = realloc'(p, n);
    q = realloc(p, n);       becomes        if (q == NULL) for (;;);
                                          } else
                                            q = NULL;
>>

  [?] is any number, and [realloc'] is a second name for the same function. Its signature says that it releases [p] and returns something new.
  In the second case nothing is called, and [p] is still there.

  Functions that are trusted, and those that they call, stay as they are: what is proved about them follows [realloc] itself.

  The theorem [resized_covers] says that each run of the program is one of the new one, with the same memory and variables, if [realloc] does
  what is written above: see [resizes]. *)

From Stdlib Require Import String.
From compcert Require Import Coqlib Maps AST Integers Values Memory Globalenvs Events.
From compcert Require Import Smallstep Linking Ctypes Cop Clight.
From Verown Require Import Loose Bodies Plain Outcomes.
Local Open Scope list_scope.

(** ** The rewriting *)

Definition flag : type := Tint I32 Signed noattr.
Definition null (ty: type) : expr := Ecast (Econst_int Int.zero flag) ty.

Definition tried (x g: ident) (ty tres: type) (al: list expr) : statement :=
  Sifthenelse any_outcome
    (Ssequence (Scall (Some x) (Evar g ty) al)
               (Sifthenelse (Ebinop Oeq (Etempvar x tres) (null tres) flag) (Sloop Sskip Sskip) Sskip))
    (Sset x (null tres)).

Section RESIZE.

(** The second names. *)

Variable rules: ident -> option ident.

Fixpoint resize (s: statement) : statement :=
  match s with
  | Scall (Some x) (Evar f (Tfunction tys (Tpointer t a) cc)) al =>
      match rules f with Some g => tried x g (Tfunction tys (Tpointer t a) cc) (Tpointer t a) al | None => s end
  | Ssequence s1 s2 => Ssequence (resize s1) (resize s2)
  | Sifthenelse a s1 s2 => Sifthenelse a (resize s1) (resize s2)
  | Sloop s1 s2 => Sloop (resize s1) (resize s2)
  | Sswitch a sl => Sswitch a (resize_cases sl)
  | Slabel l s => Slabel l (resize s)
  | _ => s
  end
with resize_cases (sl: labeled_statements) : labeled_statements :=
  match sl with LSnil => LSnil | LScons c s sl => LScons c (resize s) (resize_cases sl) end.

(** No variable has the name of one of these functions. *)

Variable used: list ident.

Definition named_like_it (f: function) : bool :=
  existsb (fun x => proj_sumbool (in_dec peq x used)) (var_names (fn_vars f)).

Definition resize_function (f: function) : function :=
  if named_like_it f then f else
  {| fn_return := fn_return f; fn_callconv := fn_callconv f; fn_params := fn_params f; fn_vars := fn_vars f; fn_temps := fn_temps f; fn_body := resize (fn_body f) |}.

Definition resize_def (own: ident -> bool) (d: ident * globdef fundef type) : ident * globdef fundef type :=
  match d with
  | (id, Gfun (Internal f)) => if own id then (id, Gfun (Internal (resize_function f))) else d
  | _ => d
  end.

End RESIZE.

(** Two names for the same function, one of [names]. *)

Definition twice (names: list string) (d d': option (globdef fundef type)) : bool :=
  match d, d' with
  | Some (Gfun (External (EF_external n sg) tys ty cc)), Some (Gfun (External ef' tys' ty' cc')) =>
      proj_sumbool (in_dec String.string_dec n names) && proj_sumbool (external_function_eq (EF_external n sg) ef')
      && proj_sumbool (type_eq (Tfunction tys ty cc) (Tfunction tys' ty' cc'))
  | _, _ => false
  end.

Definition second_names (names: list string) (pairs: list (ident * ident)) (defs: list (ident * globdef fundef type)) : ident -> option ident :=
  let m := PTree_Properties.of_list pairs in let t := PTree_Properties.of_list defs in
  fun f => match m!f with Some g => if twice names t!f t!g then Some g else None | None => None end.

(** [own] are the functions that are rewritten. *)

Definition resized_defs (names: list string) (pairs: list (ident * ident)) (own: list ident) (defs: list (ident * globdef fundef type)) : list (ident * globdef fundef type) :=
  let rules := second_names names pairs defs in
  let t := PTree_Properties.of_list (map (fun x => (x, tt)) own) in
  map (resize_def rules (map fst pairs ++ map snd pairs) (fun x => match t!x with Some _ => true | None => false end)) defs.

Definition resized (names: list string) (pairs: list (ident * ident)) (own: list ident) (p: program) : program :=
  {| prog_defs := resized_defs names pairs own (prog_defs p); prog_public := prog_public p; prog_main := prog_main p;
     prog_types := prog_types p; prog_comp_env := prog_comp_env p; prog_comp_env_eq := prog_comp_env_eq p |}.

(** The second functions, which the original program has and does not call. *)

Definition with_second (pairs: list (ident * ident)) (defs: list (ident * globdef fundef type)) : list (ident * globdef fundef type) :=
  let t := PTree_Properties.of_list defs in
  defs ++ flat_map (fun x => match t!(fst x) with Some (Gfun (External _ _ _ _ as fd)) => (snd x, Gfun fd) :: nil | _ => nil end) pairs.

(** ** What is assumed of [realloc]

  It returns a pointer, or it returns [NULL] and changes nothing. *)

Definition resizes (name: string) : Prop :=
  forall sg ge args m t v m', external_call (EF_external name sg) ge args m t v m' ->
  v = Vnullptr /\ m' = m \/ exists b o, v = Vptr b o.

(** ** What is the same *)

Section RESIZED.

Variable names: list string.
Hypothesis usual: forall n, In n names -> resizes n.
Variable pairs: list (ident * ident).
Variable own: list ident.
Variable p: program.

Local Notation rules := (second_names names pairs (prog_defs p)).
Local Notation ge := (globalenv p).
Local Notation tge := (globalenv (resized names pairs own p)).

(** [ok] says that the variables have other names. *)

Inductive code (ok: Prop) : statement -> statement -> Prop :=
  | code_same: forall s, code ok s s
  | code_seq: forall s1 s2 s1' s2', code ok s1 s1' -> code ok s2 s2' -> code ok (Ssequence s1 s2) (Ssequence s1' s2')
  | code_if: forall a s1 s2 s1' s2', code ok s1 s1' -> code ok s2 s2' -> code ok (Sifthenelse a s1 s2) (Sifthenelse a s1' s2')
  | code_loop: forall s1 s2 s1' s2', code ok s1 s1' -> code ok s2 s2' -> code ok (Sloop s1 s2) (Sloop s1' s2')
  | code_switch: forall a sl sl', codes ok sl sl' -> code ok (Sswitch a sl) (Sswitch a sl')
  | code_label: forall l s s', code ok s s' -> code ok (Slabel l s) (Slabel l s')
  | code_tried: forall x f g tys t a cc al, ok -> rules f = Some g ->
      code ok (Scall (Some x) (Evar f (Tfunction tys (Tpointer t a) cc)) al) (tried x g (Tfunction tys (Tpointer t a) cc) (Tpointer t a) al)
with codes (ok: Prop) : labeled_statements -> labeled_statements -> Prop :=
  | codes_nil: codes ok LSnil LSnil
  | codes_cons: forall c s sl s' sl', code ok s s' -> codes ok sl sl' -> codes ok (LScons c s sl) (LScons c s' sl').

Lemma resize_code: forall (ok: Prop), ok -> forall s, code ok s (resize rules s)
with resize_codes: forall (ok: Prop), ok -> forall sl, codes ok sl (resize_cases rules sl).
Proof.
- intros ok O. induction s; simpl; try (constructor; auto; fail).
  destruct o; [ | constructor]. destruct e; try constructor. destruct t; try constructor. destruct t; try constructor.
  destruct (rules i0) eqn:R; constructor; auto.
- intros ok O. induction sl; simpl; constructor; auto.
Qed.

Lemma codes_same: forall ok sl, codes ok sl sl.
Proof. induction sl; constructor; auto. constructor. Qed.

(** *** The program *)

Definition like_function (f f': function) : Prop := f' = f \/ f' = resize_function rules (map fst pairs ++ map snd pairs) f.
Definition like_fundef (fd fd': fundef) : Prop :=
  match fd, fd' with Internal f, Internal f' => like_function f f' | _, _ => fd' = fd end.

Lemma progmatch: match_program (fun _ f tf => like_fundef f tf) eq (program_of_program p) (program_of_program (resized names pairs own p)).
Proof.
  split; [ | split; reflexivity]. cbn. unfold resized_defs. cbv zeta.
  match goal with |- context [resize_def _ _ ?w] => generalize w end. intros w.
  match goal with |- list_forall2 ?m _ (map ?h _) => assert (GEN: forall l, list_forall2 m l (map h l)); [ | apply GEN] end.
  induction l as [ | [id d] l IH]; simpl; constructor; auto. split.
- simpl. destruct d as [[f | ] | ]; auto. destruct (w id); auto.
- assert (V: forall v: globvar type, match_globvar eq v v) by (intros []; constructor; auto).
  destruct d as [[f | ef tys ty cc] | v]; simpl; [destruct (w id) | | ]; simpl; econstructor; eauto using linkorder_refl; simpl; unfold like_function; auto.
Qed.

Lemma same_symbols: forall x, Genv.find_symbol tge x = Genv.find_symbol ge x.
Proof. exact (Genv.find_symbol_match progmatch). Qed.

Definition same_eval := keep_eval ge tge eq_refl same_symbols.
Definition same_evals := keep_evals ge tge eq_refl same_symbols.
Definition same_alloc := keep_alloc ge tge eq_refl.
Definition same_assign := keep_assign ge tge eq_refl.

Lemma same_function: forall f f', like_function f f' -> fn_return f' = fn_return f /\ fn_callconv f' = fn_callconv f
  /\ fn_params f' = fn_params f /\ fn_vars f' = fn_vars f /\ fn_temps f' = fn_temps f.
Proof. intros * [-> | ->]; auto 6. unfold resize_function. destruct (named_like_it _ f); auto 6. Qed.

Lemma same_type: forall fd fd', like_fundef fd fd' -> type_of_fundef fd' = type_of_fundef fd.
Proof.
  destruct fd as [f | ], fd' as [f' | ]; simpl; intros L; try congruence. unfold type_of_function. destruct (same_function _ _ L) as (-> & -> & -> & _). reflexivity.
Qed.

Lemma same_received: forall fd fd' tys vl, like_fundef fd fd' -> received fd' tys vl = received fd tys vl.
Proof. destruct fd, fd'; simpl; intros * L; try discriminate; auto. Qed.

Lemma entry_same: forall f f' vargs m e le m1, like_function f f' -> function_entry2 ge f vargs m e le m1 -> function_entry2 tge f' vargs m e le m1.
Proof.
  intros * L E. destruct (same_function _ _ L) as (_ & _ & P & V & T). inv E. constructor; rewrite ?P, ?V, ?T; auto using same_alloc.
Qed.

Lemma reads_to: forall e le m a a', reads ge e le m a a' -> reads tge e le m a a'.
Proof.
  induction 1; try (econstructor; eauto; fail).
- eapply reads_answer; eauto; apply same_eval; auto.
- eapply reads_pointer; eauto; apply same_eval; auto.
Qed.

Lemma reads_list_to: forall e le m al al', list_forall2 (reads ge e le m) al al' -> list_forall2 (reads tge e le m) al al'.
Proof. induction 1; constructor; auto using reads_to. Qed.

Lemma reads_in_to: forall e le m s s1, reads_in ge e le m s s1 -> reads_in tge e le m s s1.
Proof. induction 1; constructor; auto using reads_to, reads_list_to. Qed.

(** *** The two functions *)

Definition hidden (e: env) : Prop := forall f g, rules f = Some g -> e!f = None /\ e!g = None.

Lemma rule_right: forall f g, rules f = Some g -> exists n sg tys ty cc bf bg, In n names
  /\ Genv.find_symbol ge f = Some bf /\ Genv.find_funct ge (Vptr bf Ptrofs.zero) = Some (External (EF_external n sg) tys ty cc)
  /\ Genv.find_symbol ge g = Some bg /\ Genv.find_funct ge (Vptr bg Ptrofs.zero) = Some (External (EF_external n sg) tys ty cc).
Proof.
  intros * R. unfold second_names in R. cbv zeta in R. destruct ((PTree_Properties.of_list pairs)!f) as [g0 | ]; [ | discriminate].
  destruct (twice _ _ _) eqn:T; inv R. unfold twice in T. revert T.
  match goal with |- match ?o with _ => _ end = true -> _ => destruct o as [[[ | [ n sg | | | | | | | | | | | ] tys ty cc] | ] | ] eqn:D1; try (intros T; discriminate T) end.
  match goal with |- match ?o with _ => _ end = true -> _ => destruct o as [[[ | ef' tys' ty' cc'] | ] | ] eqn:D2; try (intros T; discriminate T) end.
  intros T. rewrite !andb_true_iff in T. destruct T as [[T1 T2] T3]. apply proj_sumbool_true in T1, T2, T3. subst ef'. inv T3.
  change ((prog_defmap (program_of_program p))!f = Some (Gfun (External (EF_external n sg) tys' ty' cc'))) in D1.
  change ((prog_defmap (program_of_program p))!g = Some (Gfun (External (EF_external n sg) tys' ty' cc'))) in D2.
  apply Genv.find_def_symbol in D1. destruct D1 as (bf & A1 & B1). apply Genv.find_def_symbol in D2. destruct D2 as (bg & A2 & B2).
  exists n, sg, tys', ty', cc', bf, bg. split; [exact T1 | ].
  split; [exact A1 | ]. split; [apply Genv.find_funct_ptr_iff in B1; exact B1 | ]. split; [exact A2 | apply Genv.find_funct_ptr_iff in B2; exact B2].
Qed.

Lemma alloc_names: forall e m vars e' m', alloc_variables ge e m vars e' m' -> forall x, e!x = None -> ~ In x (var_names vars) -> e'!x = None.
Proof.
  induction 1; intros x N I; auto. simpl in I. apply IHalloc_variables; [ | tauto]. rewrite PTree.gso; auto.
Qed.

(** *** Positions *)

Inductive like_body (ok: Prop) (f f': function) : Prop :=
  | body_like: fn_return f' = fn_return f -> code ok (fn_body f) (fn_body f') -> like_body ok f f'.

Inductive after : Prop -> cont -> cont -> Prop :=
  | after_call: forall ok k k', called k k' -> after ok k k'
  | after_seq: forall ok s k s' k', code ok s s' -> after ok k k' -> after ok (Kseq s k) (Kseq s' k')
  | after_loop1: forall ok s1 s2 k s1' s2' k', code ok s1 s1' -> code ok s2 s2' -> after ok k k' -> after ok (Kloop1 s1 s2 k) (Kloop1 s1' s2' k')
  | after_loop2: forall ok s1 s2 k s1' s2' k', code ok s1 s1' -> code ok s2 s2' -> after ok k k' -> after ok (Kloop2 s1 s2 k) (Kloop2 s1' s2' k')
  | after_switch: forall ok k k', after ok k k' -> after ok (Kswitch k) (Kswitch k')
with called : cont -> cont -> Prop :=
  | called_stop: called Kstop Kstop
  | called_new: forall (ok: Prop) o f f' e le k k', like_body ok f f' -> (ok -> hidden e) -> after ok k k' -> called (Kcall o f e le k) (Kcall o f' e le k').

Inductive related : state -> state -> Prop :=
  | rel_at: forall (ok: Prop) f f' s s' k k' e le m, like_body ok f f' -> (ok -> hidden e) -> code ok s s' -> after ok k k' ->
      related (State f s k e le m) (State f' s' k' e le m)
  | rel_call: forall fd fd' args k k' m, like_fundef fd fd' -> called k k' -> related (Callstate fd args k m) (Callstate fd' args k' m)
  | rel_return: forall v k k' m, called k k' -> related (Returnstate v k m) (Returnstate v k' m)
  (* [realloc] has been called. The new program has not chosen yet. *)
  | rel_choice: forall (ok: Prop) n sg tys ty cc args x g t a tysg ccg al f f' k k' e le m, In n names ->
      like_body ok f f' -> (ok -> hidden e) -> after ok k k' ->
      (forall k1, loose_step tge (State f' (Scall (Some x) (Evar g (Tfunction tysg (Tpointer t a) ccg)) al) k1 e le m) E0
                                 (Callstate (External (EF_external n sg) tys ty cc) args (Kcall (Some x) f' e le k1) m)) ->
      related (Callstate (External (EF_external n sg) tys ty cc) args (Kcall (Some x) f e le k) m)
              (State f' (tried x g (Tfunction tysg (Tpointer t a) ccg) (Tpointer t a) al) k' e le m)
  (* The new program is ahead. *)
  | rel_done: forall (ok: Prop) v x f f' k k' e le m, like_body ok f f' -> (ok -> hidden e) -> after ok k k' ->
      related (Returnstate v (Kcall (Some x) f e le k) m) (State f' Sskip k' e (PTree.set x v le) m).

Lemma after_calls: forall ok k k', after ok k k' -> called (call_cont k) (call_cont k').
Proof. induction 1; simpl; auto. destruct H; simpl; econstructor; eauto. Qed.

Lemma codes_seq: forall ok sl sl', codes ok sl sl' -> code ok (seq_of_labeled_statement sl) (seq_of_labeled_statement sl').
Proof. intros ok. induction sl; intros sl' C; inv C; simpl; constructor; auto. Qed.

Lemma codes_select: forall ok n sl sl', codes ok sl sl' -> codes ok (select_switch n sl) (select_switch n sl').
Proof.
  intros ok n.
  assert (D: forall sl sl', codes ok sl sl' -> codes ok (select_switch_default sl) (select_switch_default sl')).
  { induction sl as [ | c s sl IH]; intros sl' C; inv C; simpl; [constructor | ]. destruct c; [auto | constructor; auto]. }
  assert (Q: forall sl sl', codes ok sl sl' -> match select_switch_case n sl, select_switch_case n sl' with
      | Some x, Some y => codes ok x y | None, None => True | _, _ => False end).
  { induction sl as [ | c s sl IH]; intros sl' C; inv C; cbn; [exact Logic.I | ]. destruct c as [z | ]; [destruct (zeq z n); [constructor; auto | apply IH; auto] | apply IH; auto]. }
  intros * C. unfold select_switch. specialize (Q _ _ C). destruct (select_switch_case n sl), (select_switch_case n sl'); try contradiction; auto.
Qed.

Lemma code_label_at: forall ok l s s' k k', code ok s s' -> after ok k k' ->
  match find_label l s k with
  | Some (s1, k1) => exists s1' k1', find_label l s' k' = Some (s1', k1') /\ code ok s1 s1' /\ after ok k1 k1'
  | None => find_label l s' k' = None end
with codes_label_at: forall ok l sl sl' k k', codes ok sl sl' -> after ok k k' ->
  match find_label_ls l sl k with
  | Some (s1, k1) => exists s1' k1', find_label_ls l sl' k' = Some (s1', k1') /\ code ok s1 s1' /\ after ok k1 k1'
  | None => find_label_ls l sl' k' = None end.
Proof.
- intros ok l.
  assert (SEQ: forall s1 s2 s1' s2',
     (forall k k', after ok k k' -> match find_label l s1 k with Some (s0, k0) => exists s1x k1', find_label l s1' k' = Some (s1x, k1') /\ code ok s0 s1x /\ after ok k0 k1' | None => find_label l s1' k' = None end) ->
     (forall k k', after ok k k' -> match find_label l s2 k with Some (s0, k0) => exists s1x k1', find_label l s2' k' = Some (s1x, k1') /\ code ok s0 s1x /\ after ok k0 k1' | None => find_label l s2' k' = None end) ->
     forall ka ka' kb kb', after ok ka ka' -> after ok kb kb' ->
     match match find_label l s1 ka with Some sk => Some sk | None => find_label l s2 kb end with
     | Some (s0, k0) => exists s1x k1', match find_label l s1' ka' with Some sk => Some sk | None => find_label l s2' kb' end = Some (s1x, k1') /\ code ok s0 s1x /\ after ok k0 k1'
     | None => match find_label l s1' ka' with Some sk => Some sk | None => find_label l s2' kb' end = None end).
  { intros * H1 H2 * A1 A2. specialize (H1 _ _ A1). specialize (H2 _ _ A2). destruct (find_label l s1 ka) as [[] | ].
    - destruct H1 as (x & y & -> & Z). eauto.
    - rewrite H1. exact H2. }
  induction s; intros s' k k' C A; inversion C; subst; simpl; auto.
  all: try (apply SEQ; [intros; apply IHs1; auto; apply code_same | intros; apply IHs2; auto; apply code_same | |];
    repeat first [assumption | apply after_seq | apply after_loop1 | apply after_loop2 | apply code_same]; fail).
  + apply codes_label_at; [apply codes_same | apply after_switch; auto].
  + apply codes_label_at; [assumption | apply after_switch; auto].
  + destruct (ident_eq l l0); [eexists; eexists; split; [reflexivity | split; [constructor | auto]] | apply IHs; auto; apply code_same].
  + destruct (ident_eq l l0); [eexists; eexists; split; [reflexivity | auto] | apply IHs; auto].
- intros ok l. induction sl; intros sl' k k' C A; inv C; simpl; auto.
  match goal with C1: code ok s ?x, C2: codes ok sl ?y |- _ =>
    pose proof (code_label_at ok l s x (Kseq (seq_of_labeled_statement sl) k) (Kseq (seq_of_labeled_statement y) k') C1
      (after_seq _ _ _ _ _ (codes_seq _ _ _ C2) A)) as Y end.
  destruct (find_label l s (Kseq _ k)) as [[] | ].
  + destruct Y as (x & y & -> & Z). eauto.
  + rewrite Y. apply IHsl; auto.
Qed.

Lemma find_like: forall vf fd, Genv.find_funct ge vf = Some fd -> exists fd', Genv.find_funct tge vf = Some fd' /\ like_fundef fd fd'.
Proof. intros * F. destruct (Genv.find_funct_match progmatch _ F) as (cu & fd' & A & B & _). eauto. Qed.

(** *** The new statement *)

Lemma choose_way: forall (b: bool) s1 s2 f k e le m, loose_step tge (State f (Sifthenelse any_outcome s1 s2) k e le m) E0 (State f (if b then s1 else s2) k e le m).
Proof.
  intros. eapply loose_state with (s1 := Sifthenelse (Econst_int (if b then Int.one else Int.zero) (Tint I32 Signed noattr)) _ _).
- apply in_if. apply reads_number with (v := Vint (if b then Int.one else Int.zero)); [ | reflexivity]. exists Mint32; split; destruct b; reflexivity.
- apply full_other; [reflexivity | ]. eapply step_ifthenelse with (b := b); [constructor | ]. destruct b; reflexivity.
Qed.

Lemma null_right: forall ge0 e le m t a, Clight.eval_expr ge0 e le m (null (Tpointer t a)) Vnullptr.
Proof. intros. econstructor; [constructor | reflexivity]. Qed.

Lemma not_null: forall s1 s2 f k e le m x t a b o, le!x = Some (Vptr b o) ->
  loose_step tge (State f (Sifthenelse (Ebinop Oeq (Etempvar x (Tpointer t a)) (null (Tpointer t a)) flag) s1 s2) k e le m) E0 (State f s2 k e le m).
Proof.
  intros * L.
  assert (E1: Clight.eval_expr tge e le m (Etempvar x (Tpointer t a)) (Vptr b o)) by (constructor; auto).
  destruct (sem_binary_operation tge Oeq (Vptr b o) (Tpointer t a) Vnullptr (Tpointer t a) m) as [v | ] eqn:OP.
- assert (v = Vfalse).
  { cbn in OP. unfold sem_cmp, cmp_ptr in OP. cbn in OP. change Archi.ptr64 with true in OP. cbn in OP.
    destruct (_ || _); inv OP. reflexivity. }
  subst v. apply step2_loose. eapply step_ifthenelse with (b := false) (v1 := Vfalse); [ | reflexivity].
  econstructor; [exact E1 | apply null_right | exact OP].
- assert (A: any_answer Oeq (Tpointer t a) (Tpointer t a) (Vptr b o) Vnullptr Vfalse).
  { pose proof (answered Oeq (Tpointer t a) (Tpointer t a) (Vptr b o) Vnullptr eq_refl (or_introl Logic.I)) as A.
    pose proof A as (_ & [Q | (_ & _ & Q)] & _); [rewrite Q in A; exact A | exfalso; apply Q; right; reflexivity]. }
  eapply loose_state with (s1 := Sifthenelse (Econst_int Int.zero flag) s1 s2).
  + apply in_if. eapply reads_answer; [apply reads_same | exact E1 | apply reads_same | apply null_right | exact OP | exact A | reflexivity].
  + apply full_other; [reflexivity | ]. eapply step_ifthenelse with (b := false); [constructor | reflexivity].
Qed.

(** Once [realloc] has returned. *)

Lemma tried_right: forall n sg tys ty cc args x g t a tysg ccg al f' k' e le m tr v m', In n names ->
  (forall k1, loose_step tge (State f' (Scall (Some x) (Evar g (Tfunction tysg (Tpointer t a) ccg)) al) k1 e le m) E0
                             (Callstate (External (EF_external n sg) tys ty cc) args (Kcall (Some x) f' e le k1) m)) ->
  external_call (EF_external n sg) ge args m tr v m' ->
  exists tr', star loose_step tge (State f' (tried x g (Tfunction tysg (Tpointer t a) ccg) (Tpointer t a) al) k' e le m) tr'
    (State f' Sskip k' e (PTree.set x v le) m').
Proof.
  intros * I C X. assert (X': external_call (EF_external n sg) tge args m tr v m') by (eapply external_call_symbols_preserved; [exact (Genv.senv_match progmatch) | exact X]).
  destruct (usual _ I _ _ _ _ _ _ _ X) as [[-> ->] | (b & o & ->)].
- exists E0. eapply star_left; [exact (choose_way false _ _ _ _ _ _ _) | | reflexivity]. apply star_one, step2_loose. constructor. apply null_right.
- exists tr. eapply star_left; [exact (choose_way true _ _ _ _ _ _ _) | | reflexivity].
  eapply star_left; [apply step2_loose; constructor | | reflexivity].
  eapply star_left; [apply C | | reflexivity].
  eapply star_left with (t2 := E0); [apply step2_loose, step_external_function; exact X' | | rewrite E0_right; reflexivity].
  eapply star_left; [apply step2_loose; constructor | | reflexivity]. simpl set_opttemp.
  eapply star_left; [apply step2_loose; constructor | | reflexivity].
  apply star_one. eapply not_null. apply PTree.gss.
Qed.

(** *** Steps *)

Lemma at_step: forall ok f f' s s0 k k' e le m t s', loose_step ge (State f s k e le m) t s' ->
  like_body ok f f' -> (ok -> hidden e) -> code ok s s0 -> after ok k k' ->
  exists t' q, star loose_step tge (State f' s0 k' e le m) t' q /\ related s' q.
Proof.
  intros * H LB HE CO AF. assert (RT: fn_return f' = fn_return f) by (inv LB; auto).
  inversion H as [? ? s1 ? ? ? ? ? ? R FS | | ]; subst.
  inversion FS as [? ? ? ? ? ? ? ? tyargs tyres cconv more vf vl fd CF EF EA FF TF MO | ? ? ? NC ST]; subst.
- apply reads_in_shape in R. destruct R as (a0 & al0 & -> & R1 & R2). destruct (find_like _ _ FF) as (fd' & FF' & LK).
  inv CO.
  + do 2 eexists. split; [apply star_one | apply rel_call with (fd' := fd'); [exact LK | eapply called_new; eauto]].
    eapply loose_state; [apply in_call; [apply reads_to; eauto | apply reads_list_to; eauto] | ].
    rewrite <- (same_received _ _ _ _ LK). eapply full_call with (vf := vf) (more := more); eauto; [apply same_eval; auto | apply same_evals; auto | rewrite (same_type _ _ LK); auto].
  + (* [realloc] *)
    destruct (HE ltac:(assumption) _ _ ltac:(eassumption)) as [N1 N2].
    destruct (rule_right _ _ ltac:(eassumption)) as (n & sg & tys1 & ty1 & cc1 & bf & bg & IN & S1 & F1 & S2 & F2).
    match type of R1 with reads _ _ _ _ ?x ?y => assert (y = x) by (inv R1; reflexivity); subst y end.
    assert (vf = Vptr bf Ptrofs.zero).
    { inv EF. match goal with X: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end; [congruence | ].
      match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end; try discriminate. congruence. }
    subst vf. rewrite F1 in FF. inv FF. simpl in CF. inv CF.
    exists E0. eexists. split; [apply star_refl | ].
    eapply rel_choice; eauto. intros k1.
    destruct (find_like _ _ F2) as (fd2 & FF2 & LK2). simpl in LK2. subst fd2.
    eapply loose_state; [apply in_call; [apply reads_same | apply reads_list_to; eauto] | ].
    match goal with |- full_step _ _ _ (Callstate ?d ?vs _ _) => change vs with (received d tyargs vl) end.
    eapply full_call with (vf := Vptr bg Ptrofs.zero) (more := more); eauto; [reflexivity | | apply same_evals; auto].
    eapply Clight.eval_Elvalue; [apply eval_Evar_global; [exact N2 | rewrite same_symbols; exact S2] | apply deref_loc_reference; reflexivity].
- assert (ONE: forall s3 q, reads_in ge e le m s0 s3 -> calling (State f' s3 k' e le m) = false -> step2 tge (State f' s3 k' e le m) t q -> related s' q ->
    exists t' q, star loose_step tge (State f' s0 k' e le m) t' q /\ related s' q).
  { intros s3 q X Y Z W. exists t, q. split; auto. apply star_one. eapply loose_state; [apply reads_in_to; exact X | apply full_other; assumption]. }
  assert (GO: forall q, step2 tge (State f' s0 k' e le m) t q -> related s' q -> exists t' q, star loose_step tge (State f' s0 k' e le m) t' q /\ related s' q).
  { intros q X Y. exists t, q. split; auto. apply star_one, step2_loose; auto. }
  unfold step2 in ST. inv ST; try discriminate NC;
  apply reads_in_shape in R; cbn beta iota in R.
  + destruct R as (a3 & a4 & -> & R1 & R2). inv CO. eapply ONE; [apply in_assign; eassumption | reflexivity | | ].
    * eapply step_assign; [apply same_eval; eassumption | apply same_eval; eassumption | eassumption | apply same_assign; eassumption].
    * eapply rel_at; eauto. constructor.
  + destruct R as (a3 & -> & R1). inv CO. eapply ONE; [apply in_set; eassumption | reflexivity | apply step_set; apply same_eval; eassumption | ].
    eapply rel_at; eauto. constructor.
  + destruct R as (al3 & -> & R1). inv CO. eapply ONE; [apply in_builtin; eassumption | reflexivity | | ].
    * eapply step_builtin; [apply same_evals; eassumption | ]. eapply external_call_symbols_preserved; [exact (Genv.senv_match progmatch) | eassumption].
    * eapply rel_at; eauto. constructor.
  + subst s. inv CO; (eapply GO; [constructor | ]; eapply rel_at; eauto using code_same, after_seq).
  + subst s. inv CO. inv AF; [match goal with X: called _ _ |- _ => inversion X end | ]. eapply GO; [constructor | ]. eapply rel_at; eauto.
  + subst s. inv CO. inv AF; [match goal with X: called _ _ |- _ => inversion X end | ]. eapply GO; [constructor | ]. eapply rel_at; eauto. constructor.
  + subst s. inv CO. inv AF; [match goal with X: called _ _ |- _ => inversion X end | ]. eapply GO; [constructor | ]. eapply rel_at; eauto. constructor.
  + destruct R as (a3 & -> & R1). inv CO; (eapply ONE; [apply in_if; eassumption | reflexivity | eapply step_ifthenelse; [apply same_eval; eassumption | eassumption] | ];
    destruct b; eapply rel_at; eauto using code_same).
  + subst s. inv CO; (eapply GO; [constructor | ]; eapply rel_at; eauto using code_same, after_loop1).
  + match goal with X: _ \/ _ |- _ => rename X into OR end.
    assert (s1 = s) by (destruct OR; subst; auto). subst s1.
    assert (s0 = s) by (destruct OR; subst; inv CO; auto). subst s0.
    inv AF; [match goal with X: called _ _ |- _ => inversion X end | ]. eapply GO; [apply step_skip_or_continue_loop1; auto | ]. eapply rel_at; eauto using after_loop2.
  + subst s. inv CO. inv AF; [match goal with X: called _ _ |- _ => inversion X end | ]. eapply GO; [apply step_break_loop1 | ]. eapply rel_at; eauto. constructor.
  + subst s. inv CO. inv AF; [match goal with X: called _ _ |- _ => inversion X end | ]. eapply GO; [apply step_skip_loop2 | ]. eapply rel_at; eauto. constructor; auto.
  + subst s. inv CO. inv AF; [match goal with X: called _ _ |- _ => inversion X end | ]. eapply GO; [apply step_break_loop2 | ]. eapply rel_at; eauto. constructor.
  + subst s. inv CO. eapply GO; [apply step_return_0; eassumption | ]. apply rel_return. eapply after_calls; eauto.
  + destruct R as (a3 & -> & R1). inv CO. eapply ONE; [apply in_return; eassumption | reflexivity | eapply step_return_1; [apply same_eval; eassumption | rewrite RT; eassumption | eassumption] | ].
    apply rel_return. eapply after_calls; eauto.
  + subst s. inv CO.
    assert (C: called k k' /\ is_call_cont k').
    { inv AF; try contradiction. split; auto. match goal with X: called _ _ |- _ => inv X; try contradiction; exact Logic.I end. }
    destruct C. eapply GO; [apply step_skip_call; eassumption | ]. apply rel_return. assumption.
  + destruct R as (a3 & -> & R1). pose proof (reads_type _ _ _ _ _ _ R1) as T.
    assert (Y: exists sl', s0 = Sswitch a3 sl' /\ codes ok sl sl') by (inv CO; eauto using codes_same). destruct Y as (sl' & -> & CS).
    eapply ONE; [apply in_switch; eassumption | reflexivity | eapply step_switch; [apply same_eval; eassumption | eassumption] | ].
    eapply rel_at; eauto; [apply codes_seq, codes_select; assumption | apply after_switch; auto].
  + match goal with X: _ \/ _ |- _ => rename X into OR end.
    assert (s1 = s) by (destruct OR; subst; auto). subst s1.
    assert (s0 = s) by (destruct OR; subst; inv CO; auto). subst s0.
    inv AF; [match goal with X: called _ _ |- _ => inversion X end | ]. eapply GO; [apply step_skip_break_switch; auto | ]. eapply rel_at; eauto. constructor.
  + subst s. inv CO. inv AF; [match goal with X: called _ _ |- _ => inversion X end | ]. eapply GO; [apply step_continue_switch | ]. eapply rel_at; eauto. constructor.
  + subst s. inv CO; (eapply GO; [constructor | ]; eapply rel_at; eauto using code_same).
  + subst s. inv CO. inversion LB; subst.
    match goal with X: find_label ?l (fn_body f) (call_cont k) = _, Y: code _ (fn_body f) _ |- _ =>
      pose proof (code_label_at _ l _ _ _ _ Y (after_call _ _ _ (after_calls _ _ _ AF))) as Z; rewrite X in Z; destruct Z as (s1' & k1' & Z1 & Z2 & Z3) end.
    eapply GO; [apply step_goto; exact Z1 | eapply rel_at; eauto].
Qed.

Lemma step_related: forall s t s', loose_step ge s t s' -> forall q, related s q ->
  exists t' q', star loose_step tge q t' q' /\ related s' q'.
Proof.
  intros * H q R. inv R.
- eapply at_step; eauto.
- inversion H as [ | ? ? ? ? ? ? ST | ]; subst. unfold step2 in ST. inv ST.
  + destruct fd' as [f' | ]; [ | discriminate]. match goal with X: like_fundef _ _ |- _ => simpl in X; rename X into LK end. destruct (same_function _ _ LK) as (RT & _).
    match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => rename X into EN end.
    do 2 eexists. split; [apply star_one, step2_loose; apply step_internal_function; eapply entry_same; [exact LK | exact EN] | ].
    assert (Y: exists ok: Prop, code ok (fn_body f) (fn_body f') /\ (ok -> hidden e)).
    { destruct LK as [-> | ->]; [exists False; split; [constructor | tauto] | ]. unfold resize_function. destruct (named_like_it _ f) eqn:NL; [exists False; split; [constructor | tauto] | ].
      exists True. split; [apply resize_code; exact Logic.I | ]. intros _ h g RU. inv EN.
      assert (ND: forall y, In y (map fst pairs ++ map snd pairs) -> e!y = None).
      { intros y RY. eapply alloc_names; [eassumption | apply PTree.gempty | ]. intros IY. unfold named_like_it in NL.
        rewrite <- not_true_iff_false, existsb_exists in NL. apply NL. exists y. split; auto. destruct (in_dec peq y _); auto. }
      unfold second_names in RU. cbv zeta in RU. destruct ((PTree_Properties.of_list pairs)!h) as [g0 | ] eqn:PR; [ | discriminate].
      destruct (twice _ _ _); inv RU. apply PTree_Properties.in_of_list in PR.
      split; apply ND; apply in_or_app; [left; apply (in_map fst) in PR | right; apply (in_map snd) in PR]; exact PR. }
    destruct Y as (ok & CB & HE). eapply rel_at with (ok := ok); eauto; [constructor; auto | constructor; auto].
  + match goal with X: like_fundef _ _ |- _ => simpl in X end. destruct fd'; try discriminate. match goal with X: External _ _ _ _ = _ |- _ => inv X end.
    do 2 eexists. split; [apply star_one, step2_loose; apply step_external_function; eapply external_call_symbols_preserved; [exact (Genv.senv_match progmatch) | eassumption] | ].
    constructor. auto.
- inversion H as [ | | ? ? ? ? ? ST]; subst. unfold step2 in ST. inv ST. match goal with X: called _ _ |- _ => inv X end.
  do 2 eexists. split; [apply star_one, step2_loose; constructor | ]. eapply rel_at; eauto. constructor.
- inversion H as [ | ? ? ? ? ? ? ST | ]; subst. unfold step2 in ST. inv ST.
  match goal with X: external_call _ _ _ _ _ _ _ |- _ => destruct (tried_right _ _ _ _ _ _ _ _ _ _ _ _ _ _ k' _ _ _ _ _ _ ltac:(eassumption) ltac:(eassumption) X) as (tr' & S1) end.
  do 2 eexists. split; [exact S1 | ]. eapply rel_done; eauto.
- inversion H as [ | | ? ? ? ? ? ST]; subst. unfold step2 in ST. inv ST.
  exists E0. eexists. split; [apply star_refl | ]. eapply rel_at; eauto. constructor.
Qed.

Lemma star_related: forall s t s', star loose_step ge s t s' -> forall q, related s q ->
  exists t' q', star loose_step tge q t' q' /\ related s' q'.
Proof.
  induction 1; intros q R; [exists E0, q; split; [constructor | auto] | ].
  destruct (step_related _ _ _ H _ R) as (t1' & q1 & S1 & R1). destruct (IHstar _ R1) as (t2' & q2 & S2 & R2).
  exists (t1' ** t2'), q2. split; auto. eapply star_trans; eauto.
Qed.

(** *** The same state

  The memory and the variables are the same, and so is the next thing to do. While [realloc] runs, it runs in the new program as well, with the same arguments. When it returns,
  its result may be in the variable already. *)

Definition begins (s s': statement) : Prop :=
  match s with
  | Sassign _ _ | Sset _ _ | Sbuiltin _ _ _ _ | Sreturn _ => s' = s
  | Scall o a al => s' = s \/ exists x f g tys t b cc, rules f = Some g /\ o = Some x /\ a = Evar f (Tfunction tys (Tpointer t b) cc)
      /\ s' = tried x g (Tfunction tys (Tpointer t b) cc) (Tpointer t b) al
  | Sifthenelse a _ _ => exists s1 s2, s' = Sifthenelse a s1 s2
  | Sswitch a _ => exists sl, s' = Sswitch a sl
  | _ => True
  end.

Inductive like : state -> state -> Prop :=
  | like_state: forall f f' s s' k k' e le m, begins s s' -> like (State f s k e le m) (State f' s' k' e le m)
  | like_call: forall fd fd' args k k' m, like_fundef fd fd' -> like (Callstate fd args k m) (Callstate fd' args k' m)
  | like_return: forall v k k' m, called k k' -> like (Returnstate v k m) (Returnstate v k' m)
  | like_done: forall v x f f' k k' e le m, like (Returnstate v (Kcall (Some x) f e le k) m) (State f' Sskip k' e (PTree.set x v le) m).

Lemma code_begins: forall ok s s', code ok s s' -> begins s s'.
Proof. intros * C. inv C; simpl; eauto. destruct s'; simpl; eauto. right. do 7 eexists. eauto. Qed.

Lemma related_like: forall s q, related s q -> exists q', star loose_step tge q E0 q' /\ like s q'.
Proof.
  intros * R. destruct R.
- eexists. split; [apply star_refl | constructor; eapply code_begins; eassumption].
- eexists. split; [apply star_refl | constructor; assumption].
- eexists. split; [apply star_refl | constructor; assumption].
- match goal with X: forall k1, loose_step _ _ _ _ |- _ => rename X into C end.
  eexists. split; [ | apply like_call; reflexivity].
  eapply star_left; [exact (choose_way true _ _ _ _ _ _ _) | | reflexivity].
  eapply star_left; [apply step2_loose; constructor | | reflexivity].
  eapply star_left; [apply C | apply star_refl | reflexivity].
- eexists. split; [apply star_refl | constructor].
Qed.

(** Each run of the program is one of the new one. *)

Theorem resized_covers: forall s0 t s, initial_state p s0 -> star loose_step ge s0 t s ->
  exists q0, initial_state (resized names pairs own p) q0 /\ exists t' q, star loose_step tge q0 t' q /\ like s q.
Proof.
  intros * I R. inv I. destruct (Genv.find_funct_ptr_match progmatch _ H1) as (cu & fd' & FF & LK & _).
  exists (Callstate fd' nil Kstop m0). split.
- apply initial_state_intro with (b := b).
  + exact (Genv.init_mem_match progmatch H).
  + change (Genv.find_symbol tge (prog_main p) = Some b). rewrite same_symbols. exact H0.
  + exact FF.
  + rewrite (same_type _ _ LK). exact H2.
- destruct (star_related _ _ _ R (Callstate fd' nil Kstop m0)) as (t' & q & S1 & R1).
  + constructor; [exact LK | constructor].
  + destruct (related_like _ _ R1) as (q' & S2 & L). exists t', q'. split; auto. eapply star_trans; [exact S1 | exact S2 | rewrite E0_right; reflexivity].
Qed.

End RESIZED.
