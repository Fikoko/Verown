(** * What the checker sees of a program

  The checker does not look at the program [p] of a file, but at [plain p], where two things are written in another way.
  Everything that is proved about [plain p] holds for its runs, and the theorem [plain_covers] says that these cover the
  runs of [p].

  ** Volatile variables

  CompCert turns an access to a [volatile] variable into a call of a builtin. What it does depends on the variable: one
  that is declared [volatile] can be changed by something outside the program, so a read of it gives any number, or the
  address of a public global variable, and a write to it is not seen again. For any other variable these are an ordinary
  read and write. So [plain p] has ordinary statements instead:

<<
    t = <read x>;       becomes    if (?) t = x; else t = ?;
    <write x>(v);       becomes    if (?) x = v;
>>

  where [?] is any value from outside, as [Loose] explains. Both ways of each [if] can be taken from every
  state that reaches it, so an access that [p] tries to make, and that would stop it, is tried in [plain p] as well.
  Any other builtin stays, and the checker rejects the functions that use it.

  ** Functions that are only called by name

  A call through a pointer can reach every function that has the type of the pointer. For a function without a body, such as
  [free], the checker cannot say what such a call does. But most programs never take the address of [free]: they only call
  it by its name. No pointer to it is around then, unless something outside the program provides one. [plain p]
  gives these functions a type of their own, both where they are declared and where they are called. So the checker sees
  that no pointer of the program has their type.

  That nothing outside the program provides such a pointer is an assumption. It is part of [usual_step]. *)

From compcert Require Import Coqlib Maps AST Integers Values Memory Globalenvs Events.
From compcert Require Import Smallstep Linking Ctypes Cop Clight.
From Verown Require Import Loose Checker Provenance Bodies.

(** ** Volatile accesses *)

(** What the pointer [a] points to. *)

Definition place (a: expr) : option expr :=
  match a with
  | Eaddrof l _ => Some l
  | _ => match typeof a with Tpointer ty _ => Some (Ederef a ty) | _ => None end
  end.

Definition accessed_by (ty: type) (chunk: memory_chunk) : bool :=
  match access_mode ty with By_value c => proj_sumbool (chunk_eq c chunk) | _ => false end.

Definition unknown (ty: type) : expr := outside (Tpointer ty noattr) ty.

Definition maybe (s1 s2: statement) : statement :=
  Sifthenelse (unknown (Tint I32 Signed noattr)) s1 s2.

(** [open]: no local variable has the name of a public global variable. *)

Definition plain_builtin (open: bool) (o: option ident) (ef: external_function) (tys: list type) (al: list expr)
    : statement :=
  match o, ef, tys, al with
  | Some x, EF_vload chunk, _ :: nil, a :: nil =>
      match place a with
      | Some l =>
          if accessed_by (typeof l) chunk && (open || negb (proj_sumbool (chunk_eq chunk Mptr)))
          then maybe (Sset x l) (Sset x (unknown (typeof l)))
          else Sbuiltin o ef tys al
      | None => Sbuiltin o ef tys al
      end
  | None, EF_vstore chunk, _ :: ty :: nil, a :: v :: nil =>
      match place a with
      | Some l =>
          if accessed_by (typeof l) chunk && proj_sumbool (type_eq ty (typeof l))
          then maybe (Sassign l v) Sskip
          else Sbuiltin o ef tys al
      | None => Sbuiltin o ef tys al
      end
  | _, _, _, _ => Sbuiltin o ef tys al
  end.

(** ** Functions that are only called by name *)

(** The variables and functions that an expression mentions. *)

Fixpoint mentions (a: expr) : list ident :=
  match a with
  | Evar x _ => x :: nil
  | Ederef a _ | Eaddrof a _ | Eunop _ a _ | Ecast a _ | Efield a _ _ => mentions a
  | Ebinop _ a b _ => mentions a ++ mentions b
  | _ => nil
  end.

(** Those that a statement mentions, except for a function that it calls by name. *)

Fixpoint takes (s: statement) : list ident :=
  match s with
  | Sassign a b => mentions a ++ mentions b
  | Sset _ a | Sreturn (Some a) => mentions a
  | Scall _ a al =>
      match a with Evar _ (Tfunction _ _ _) => nil | _ => mentions a end ++ flat_map mentions al
  | Sbuiltin _ _ _ al => flat_map mentions al
  | Ssequence s1 s2 | Sloop s1 s2 => takes s1 ++ takes s2
  | Sifthenelse a s1 s2 => mentions a ++ takes s1 ++ takes s2
  | Sswitch a sl => mentions a ++ takes_cases sl
  | Slabel _ s => takes s
  | _ => nil
  end
with takes_cases (sl: labeled_statements) : list ident :=
  match sl with LSnil => nil | LScons _ s sl => takes s ++ takes_cases sl end.

Definition defs_t : Type := list (ident * globdef fundef type).

Definition address_taken (defs: defs_t) (main: ident) : PTree.t unit :=
  let l := main :: flat_map (fun d => match snd d with
    | Gfun (Internal f) => takes (fn_body f)
    | Gfun (External _ _ _ _) => nil
    | Gvar v => flat_map (fun i => match i with Init_addrof x _ => x :: nil | _ => nil end) (gvar_init v)
    end) defs in
  fold_left (fun t x => PTree.set x tt t) l (PTree.empty _).

(** The functions without a body whose address is not taken. *)

Definition only_named (defs: defs_t) (main: ident) : list external_function :=
  let taken := address_taken defs main in
  let externals := fun (want: bool) => flat_map (fun d => match snd d with
    | Gfun (External ef _ _ _) =>
        if Bool.eqb want (match taken!(fst d) with Some _ => true | None => false end) then ef :: nil else nil
    | _ => nil end) defs in
  let other := externals true in
  filter (fun ef => negb (proj_sumbool (in_dec external_function_eq ef other))) (externals false).

Definition is_in (l: list external_function) (fd: fundef) : bool :=
  match fd with External ef _ _ _ => proj_sumbool (in_dec external_function_eq ef l) | Internal _ => false end.

(** A type that no pointer in C has: a function without a prototype that returns a structure. [clightgen] never writes both. *)

Definition mark_cc (cc: calling_convention) : calling_convention :=
  {| cc_vararg := cc_vararg cc; cc_unproto := true; cc_structret := true |}.

Definition mark (ty: type) : type :=
  match ty with Tfunction tys t cc => Tfunction tys t (mark_cc cc) | _ => ty end.

(** ** The program that the checker sees *)

(** What to know about the program: its public names, the functions that get a type of their own, and all definitions. *)

Record facts : Type := mk_facts {
  publics : list ident;
  named : list external_function;
  definitions : PTree.t (globdef fundef type)
}.

Definition facts_of (defs: defs_t) (public: list ident) (main: ident) : facts :=
  let dm := PTree_Properties.of_list defs in
  let l := only_named defs main in
  let main_named := match dm!main with Some (Gfun fd) => is_in l fd | _ => false end in
  mk_facts public (if main_named then nil else l) dm.

Lemma main_not_named: forall defs public main fd, (PTree_Properties.of_list defs)!main = Some (Gfun fd) ->
  is_in (named (facts_of defs public main)) fd = false.
Proof.
  intros * D. unfold facts_of. cbv zeta. cbn [named]. rewrite D.
  destruct (is_in (only_named defs main) fd) eqn:IN; [destruct fd; reflexivity | auto].
Qed.

(** What to know about a function: whether no variable has the name of a public one, and the names of its variables. *)

Record scope : Type := mk_scope { open : bool; vars : list ident }.

Definition plain_callee (w: facts) (c: scope) (a: expr) : expr :=
  match a with
  | Evar x (Tfunction _ _ _ as ty) =>
      match (definitions w)!x with
      | Some (Gfun fd) => if is_in (named w) fd && negb (proj_sumbool (in_dec ident_eq x (vars c))) then Evar x (mark ty) else a
      | _ => a
      end
  | _ => a
  end.

Fixpoint plain_stmt (w: facts) (c: scope) (s: statement) : statement :=
  match s with
  | Scall o a al => Scall o (plain_callee w c a) al
  | Sbuiltin o ef tys al => plain_builtin (open c) o ef tys al
  | Ssequence s1 s2 => Ssequence (plain_stmt w c s1) (plain_stmt w c s2)
  | Sifthenelse a s1 s2 => Sifthenelse a (plain_stmt w c s1) (plain_stmt w c s2)
  | Sloop s1 s2 => Sloop (plain_stmt w c s1) (plain_stmt w c s2)
  | Sswitch a sl => Sswitch a (plain_cases w c sl)
  | Slabel l s => Slabel l (plain_stmt w c s)
  | _ => s
  end
with plain_cases (w: facts) (c: scope) (sl: labeled_statements) : labeled_statements :=
  match sl with
  | LSnil => LSnil
  | LScons n s sl => LScons n (plain_stmt w c s) (plain_cases w c sl)
  end.

Definition scope_of (w: facts) (f: function) : scope :=
  mk_scope (forallb (fun v => negb (proj_sumbool (in_dec ident_eq (fst v) (publics w)))) (fn_vars f))
    (var_names (fn_vars f)).

Definition plain_function (w: facts) (f: function) : function :=
  {| fn_return := fn_return f; fn_callconv := fn_callconv f; fn_params := fn_params f;
     fn_vars := fn_vars f; fn_temps := fn_temps f;
     fn_body := plain_stmt w (scope_of w f) (fn_body f) |}.

Definition plain_fundef (w: facts) (fd: fundef) : fundef :=
  match fd with
  | Internal f => Internal (plain_function w f)
  | External ef tys ty cc => External ef tys ty (if is_in (named w) fd then mark_cc cc else cc)
  end.

Definition facts_in (p: program) : facts := facts_of (prog_defs p) (prog_public p) (prog_main p).

Definition plain (p: program) : program :=
  let w := facts_in p in
  {| prog_defs := map (transform_program_globdef (plain_fundef w)) (prog_defs p);
     prog_public := prog_public p; prog_main := prog_main p; prog_types := prog_types p;
     prog_comp_env := prog_comp_env p; prog_comp_env_eq := prog_comp_env_eq p |}.

(** For the messages of the tool: the functions with a type of their own that a pointer in a call would otherwise fit. *)

Fixpoint pointer_calls (s: statement) : list type :=
  match s with
  | Scall _ a _ => match Checker.through a with Some ty => ty :: nil | None => nil end
  | Ssequence s1 s2 | Sloop s1 s2 | Sifthenelse _ s1 s2 => pointer_calls s1 ++ pointer_calls s2
  | Sswitch _ sl => pointer_calls_in sl
  | Slabel _ s => pointer_calls s
  | _ => nil
  end
with pointer_calls_in (sl: labeled_statements) : list type :=
  match sl with LSnil => nil | LScons _ s sl => pointer_calls s ++ pointer_calls_in sl end.

Definition left_out (defs: defs_t) (public: list ident) (main: ident) : list ident :=
  let w := facts_of defs public main in
  let tys := flat_map (fun d => match snd d with Gfun (Internal f) => pointer_calls (fn_body f) | _ => nil end) defs in
  flat_map (fun d => match snd d with
    | Gfun fd => if is_in (named w) fd && proj_sumbool (in_dec type_eq (type_of_fundef fd) tys) then fst d :: nil else nil
    | _ => nil end) defs.

(** ** The runs that are covered *)

(** A [volatile] variable of type [bool] is read as 0 or 1. C gives no meaning to a program that reads another
  value there. *)

Definition proper_event (ev: event) : Prop :=
  match ev with
  | Event_vload Mbool _ _ (EVint n) => Int.zero_ext 8 n = Int.zero \/ Int.zero_ext 8 n = Int.one
  | _ => True
  end.

Definition proper (t: trace) : Prop := Forall proper_event t.

(** A call reaches a function that is only called by name if it names it. *)

Definition by_name (l: list external_function) (s s': state) : Prop :=
  match s, s' with
  | State _ (Scall _ a _) _ e _ _, Callstate fd _ _ _ =>
      is_in l fd = true -> exists x tys ty cc, a = Evar x (Tfunction tys ty cc) /\ e!x = None
  | _, _ => True
  end.

(** A step for which both hold. It is one of CompCert's semantics, or a call with more arguments than the function's type lists:
  see [Loose.full_step]. [l] are the functions that are only called by name. *)

Definition own_step (l: list external_function) (ge: genv) (s: state) (t: trace) (s': state) : Prop :=
  full_step ge s t s' /\ proper t /\ by_name l s s'.

(** [Once] writes programs that make a choice. Such statements do not occur in others: without these steps, the run would stop
  there. *)

Inductive chooses : state -> state -> Prop :=
  | choose_branch: forall f s1 s2 k e le m (b: bool),
      chooses (State f (maybe s1 s2) k e le m) (State f (if b then s1 else s2) k e le m)
  | choose_number: forall f x n k e le m,
      chooses (State f (Sset x (unknown (Tint I32 Signed noattr))) k e le m) (State f Sskip k e (PTree.set x (Vint n) le) m).

Definition usual_step (l: list external_function) (ge: genv) (s: state) (t: trace) (s': state) : Prop :=
  own_step l ge s t s' \/ (t = E0 /\ chooses s s').

(** ** Its states *)

(** Two programs with the same structures, and with their variables and functions at the same places. *)

Section SAME.

Variables ge tge: genv.
Hypothesis CENV: genv_cenv tge = genv_cenv ge.
Hypothesis SYMBOLS: forall x, Genv.find_symbol tge x = Genv.find_symbol ge x.

Lemma keep_eval: forall e le m,
  (forall a v, Clight.eval_expr ge e le m a v -> Clight.eval_expr tge e le m a v)
  /\ (forall a b o bf, Clight.eval_lvalue ge e le m a b o bf -> Clight.eval_lvalue tge e le m a b o bf).
Proof.
  intros e le m. apply Clight.eval_expr_lvalue_ind; intros;
    repeat match goal with X: context [genv_cenv ge] |- _ => lazymatch type of X with _ = genv_cenv ge => fail | _ => rewrite <- CENV in X end end;
    rewrite <- ?CENV; try (econstructor; eauto; fail).
  apply Clight.eval_Evar_global; auto. rewrite SYMBOLS; auto.
Qed.

Lemma keep_evals: forall e le m al tys vl, Clight.eval_exprlist ge e le m al tys vl ->
  Clight.eval_exprlist tge e le m al tys vl.
Proof. induction 1; econstructor; eauto. apply keep_eval; auto. Qed.

Lemma keep_alloc: forall e m l e' m', alloc_variables ge e m l e' m' -> alloc_variables tge e m l e' m'.
Proof. induction 1; econstructor; eauto. rewrite CENV; eauto. Qed.

Lemma keep_assign: forall ty m b o bf v m', assign_loc ge ty m b o bf v m' -> assign_loc tge ty m b o bf v m'.
Proof.
  intros * A. inv A; [eapply assign_loc_value | eapply assign_loc_copy | eapply assign_loc_bitfield]; rewrite ?CENV; eauto.
Qed.

End SAME.

Section PLAIN.

Variable p: program.

Local Notation ge := (globalenv p).
Local Notation tge := (globalenv (plain p)).
Local Notation w := (facts_in p).
Local Notation scope_of := (scope_of w).
Local Notation fn := (plain_function w).
Local Notation fdef := (plain_fundef w).

Definition nowhere : scope := mk_scope true nil.

Fixpoint plain_cont (o: scope) (k: cont) : cont :=
  match k with
  | Kstop => Kstop
  | Kseq s k => Kseq (plain_stmt w o s) (plain_cont o k)
  | Kloop1 s1 s2 k => Kloop1 (plain_stmt w o s1) (plain_stmt w o s2) (plain_cont o k)
  | Kloop2 s1 s2 k => Kloop2 (plain_stmt w o s1) (plain_stmt w o s2) (plain_cont o k)
  | Kswitch k => Kswitch (plain_cont o k)
  | Kcall x f e le k => Kcall x (fn f) e le (plain_cont (scope_of f) k)
  end.

(** The memory and the variables stay the same. *)

Definition plain_state (s: state) : state :=
  match s with
  | State f s k e le m => State (fn f) (plain_stmt w (scope_of f) s) (plain_cont (scope_of f) k) e le m
  | Callstate fd vl k m => Callstate (fdef fd) vl (plain_cont nowhere k) m
  | Returnstate v k m => Returnstate v (plain_cont nowhere k) m
  end.

(** Variables of functions that are running are those that the functions declare. *)

Definition declared (f: function) (e: env) : Prop :=
  forall x, e!x = None <-> ~ In x (var_names (fn_vars f)).

Fixpoint declares (k: cont) : Prop :=
  match k with
  | Kstop => True
  | Kseq _ k | Kloop1 _ _ k | Kloop2 _ _ k | Kswitch k => declares k
  | Kcall _ f e _ k => declared f e /\ declares k
  end.

Definition fine (s: state) : Prop :=
  match s with
  | State f _ k e _ _ => declared f e /\ declares k
  | Callstate _ _ k _ | Returnstate _ k _ => is_call_cont k /\ declares k
  end.

Lemma progmatch: match_program (fun _ f tf => tf = fdef f) eq (program_of_program p) (program_of_program (plain p)).
Proof. exact (match_transform_program fdef (program_of_program p)). Qed.

Lemma same_symbols: forall x, Genv.find_symbol tge x = Genv.find_symbol ge x.
Proof. exact (Genv.find_symbol_transf progmatch). Qed.

Definition same_eval := keep_eval ge tge eq_refl same_symbols.
Definition same_evals := keep_evals ge tge eq_refl same_symbols.
Definition same_alloc := keep_alloc ge tge eq_refl.
Definition same_assign := keep_assign ge tge eq_refl.

Lemma same_free: forall e, blocks_of_env tge e = blocks_of_env ge e.
Proof. reflexivity. Qed.

Lemma plain_type: forall fd, type_of_fundef (fdef fd) = if is_in (named w) fd then mark (type_of_fundef fd) else type_of_fundef fd.
Proof. destruct fd as [f | ef tys ty cc]; [reflexivity | ]. simpl. destruct (in_dec _ _ _); reflexivity. Qed.

Lemma plain_call_cont: forall k o o', plain_cont o (call_cont k) = plain_cont o' (call_cont k).
Proof. induction k; simpl; auto. Qed.

Lemma call_cont_plain: forall k o, call_cont (plain_cont o k) = plain_cont o (call_cont k).
Proof. induction k; simpl; auto. Qed.

Lemma plain_is_call: forall k o, is_call_cont k -> is_call_cont (plain_cont o k).
Proof. destruct k; simpl; auto. Qed.

Lemma plain_only_call: forall k o o', is_call_cont k -> plain_cont o k = plain_cont o' k.
Proof. destruct k; simpl; intros; tauto. Qed.

Lemma ends_in_call: forall k, is_call_cont (call_cont k).
Proof. induction k; simpl; auto. Qed.

Lemma call_declares: forall k, declares k -> declares (call_cont k).
Proof. induction k; simpl; auto. Qed.

Lemma plain_seq: forall o sl, plain_stmt w o (seq_of_labeled_statement sl) = seq_of_labeled_statement (plain_cases w o sl).
Proof. induction sl; simpl; congruence. Qed.

Lemma plain_select: forall o n sl, plain_cases w o (select_switch n sl) = select_switch n (plain_cases w o sl).
Proof.
  intros o n sl. unfold select_switch.
  assert (D: plain_cases w o (select_switch_default sl) = select_switch_default (plain_cases w o sl)).
  { induction sl as [ | [k | ] s sl IH]; simpl; auto. }
  assert (C: select_switch_case n (plain_cases w o sl) = option_map (plain_cases w o) (select_switch_case n sl)).
  { clear D. induction sl as [ | [k | ] s sl IH]; [reflexivity | | exact IH]. cbn. destruct (zeq k n); [reflexivity | exact IH]. }
  rewrite C. destruct (select_switch_case n sl); simpl; auto.
Qed.

Lemma plain_builtin_label: forall o l x ef tys al k, find_label l (plain_builtin o x ef tys al) k = None.
Proof.
  intros. unfold plain_builtin.
  repeat match goal with |- context [match ?x with _ => _ end] => destruct x; try reflexivity end.
Qed.

Definition moved (o: scope) (x: option (statement * cont)) : option (statement * cont) :=
  match x with Some (s, k) => Some (plain_stmt w o s, plain_cont o k) | None => None end.

Lemma plain_label: forall o l s k,
  find_label l (plain_stmt w o s) (plain_cont o k) = moved o (find_label l s k)
with plain_label_cases: forall o l sl k,
  find_label_ls l (plain_cases w o sl) (plain_cont o k) = moved o (find_label_ls l sl k).
Proof.
- intros o l. induction s; intros k; simpl; auto.
  + apply plain_builtin_label.
  + pose proof (IHs1 (Kseq s2 k)) as X. cbn [plain_cont] in X. rewrite X.
    destruct (find_label l s1 _) as [[] | ]; simpl; auto.
  + rewrite IHs1. destruct (find_label l s1 _) as [[] | ]; simpl; auto.
  + pose proof (IHs1 (Kloop1 s1 s2 k)) as X. cbn [plain_cont] in X. rewrite X.
    destruct (find_label l s1 _) as [[] | ]; simpl; auto. exact (IHs2 (Kloop2 s1 s2 k)).
  + exact (plain_label_cases o l l0 (Kswitch k)).
  + destruct (ident_eq l l0); auto.
- intros o l. induction sl; intros k; simpl; auto.
  rewrite <- plain_seq. pose proof (plain_label o l s (Kseq (seq_of_labeled_statement sl) k)) as X.
  cbn [plain_cont] in X. rewrite X.
  destruct (find_label l s _) as [[] | ]; simpl; auto.
Qed.

Lemma label_declares: forall l s k s' k', find_label l s k = Some (s', k') -> declares k -> declares k'
with label_cases_declares: forall l sl k s' k', find_label_ls l sl k = Some (s', k') -> declares k -> declares k'.
Proof.
- intros l. induction s; intros k s' k' F D; simpl in F; try discriminate.
  + destruct (find_label l s1 _) as [[] | ] eqn:X; [inv F; eapply IHs1 | eapply IHs2]; eauto.
  + destruct (find_label l s1 _) as [[] | ] eqn:X; [inv F; eapply IHs1 | eapply IHs2]; eauto.
  + destruct (find_label l s1 _) as [[] | ] eqn:X; [inv F; eapply IHs1 | eapply IHs2]; eauto.
  + eapply label_cases_declares; eauto.
  + destruct (ident_eq l l0); [inv F; auto | eauto].
- intros l. induction sl; intros k s' k' F D; simpl in F; try discriminate.
  destruct (find_label l s _) as [[] | ] eqn:X; [inv F; eapply label_declares | eapply IHsl]; eauto.
Qed.

(** ** Values from outside *)

Section VALUES.

Variables (e: env) (le: temp_env) (m: mem).

Lemma any_number: forall ty v c, fits_type ty v -> literal v ty = Some c ->
  reads tge e le m (unknown ty) c /\ Clight.eval_expr tge e le m c v.
Proof.
  intros * F L. split; [eapply reads_number; eauto | ].
  destruct v; inv L; constructor.
Qed.

Lemma any_address: forall ty x b o, access_mode ty = By_value Mptr -> e!x = None ->
  Genv.find_symbol ge x = Some b ->
  exists c, reads tge e le m (unknown ty) c /\ Clight.eval_expr tge e le m c (Vptr b o).
Proof.
  intros * A N G. exists (shifted (address_of x) (Ptrofs.to_int64 o) ty).
  split; [apply reads_address; auto | ].
  unfold shifted. econstructor.
  - constructor. apply eval_Ederef. constructor. apply eval_Evar_global; auto. rewrite same_symbols; eauto.
  - constructor.
  - simpl. unfold sem_binary_operation, sem_add. simpl. do 2 f_equal.
    rewrite Ptrofs.add_zero_l.
    transitivity (Ptrofs.mul Ptrofs.one (Ptrofs.of_int64 (Ptrofs.to_int64 o))); [reflexivity | ].
    rewrite Ptrofs.mul_commut, Ptrofs.mul_one. apply Ptrofs.of_int64_to_int64. reflexivity.
Qed.

Lemma volatile_value: forall f ty chunk ev v, declared f e ->
  access_mode ty = By_value chunk -> open (scope_of f) || negb (proj_sumbool (chunk_eq chunk Mptr)) = true ->
  eventval_match ge ev (type_of_chunk chunk) v ->
  (forall n, chunk = Mbool -> v = Vint n -> Int.zero_ext 8 n = Int.zero \/ Int.zero_ext 8 n = Int.one) ->
  exists c, reads tge e le m (unknown ty) c /\ Clight.eval_expr tge e le m c (Val.load_result chunk v).
Proof.
  intros * D A O M B.
  assert (F: Val.load_result chunk (Val.load_result chunk v) = Val.load_result chunk v).
  { destruct chunk, v; try reflexivity; simpl; rewrite ?Int.sign_ext_idem, ?Int.zero_ext_idem by lia; auto.
    destruct (B _ eq_refl eq_refl) as [-> | ->]; reflexivity. }
  assert (FT: fits_type ty (Val.load_result chunk v)) by (exists chunk; auto).
  assert (NUM: (exists c, literal (Val.load_result chunk v) ty = Some c) ->
    exists c, reads tge e le m (unknown ty) c /\ Clight.eval_expr tge e le m c (Val.load_result chunk v)).
  { intros (c & L). exists c. eapply any_number; eauto. }
  inv M; try (apply NUM; destruct chunk; try discriminate; simpl; eauto; fail).
  - apply NUM. destruct chunk; try discriminate; simpl; eauto. destruct (B _ eq_refl eq_refl) as [-> | ->]; eexists; reflexivity.
  - assert (chunk = Mptr) by (destruct chunk; try discriminate; reflexivity). subst chunk.
    apply orb_true_iff in O. destruct O as [O | O]; [ | discriminate O].
    apply (any_address ty id); [exact A | | exact H2].
    destruct (e!id) eqn:E; auto. exfalso.
    assert (I: In id (var_names (fn_vars f))) by (destruct (in_dec ident_eq id (var_names (fn_vars f))) as [I | I]; [exact I | apply D in I; congruence]).
    unfold var_names in I. apply in_map_iff in I. destruct I as (x & <- & I).
    unfold scope_of in O. cbn [open] in O. rewrite forallb_forall in O. specialize (O _ I).
    unfold proj_sumbool in O. match type of O with context [in_dec ?a ?b ?c] => destruct (in_dec a b c) as [Y | Y] end; [discriminate O | ]. apply Y.
    simpl in H0. unfold Genv.public_symbol in H0. destruct (Genv.find_symbol _ _); [ | discriminate].
    apply proj_sumbool_true in H0. rewrite Genv.globalenv_public in H0. exact H0.
Qed.

(** Both ways of [maybe] can be taken. *)

Lemma maybe_step: forall f s1 s2 k (b: bool),
  loose_step tge (State f (maybe s1 s2) k e le m) E0 (State f (if b then s1 else s2) k e le m).
Proof.
  intros. unfold maybe.
  assert (F: fits_type (Tint I32 Signed noattr) (Val.of_bool b)) by (exists Mint32; destruct b; auto).
  destruct (any_number _ _ (Econst_int (if b then Int.one else Int.zero) (Tint I32 Signed noattr)) F) as [R V];
  [destruct b; reflexivity | ].
  eapply loose_state; [apply in_if; exact R | ].
  apply step2_full, step_ifthenelse with (v1 := Val.of_bool b); [exact V | ]. destruct b; reflexivity.
Qed.

Lemma place_ok: forall a l b o, place a = Some l -> Clight.eval_expr ge e le m a (Vptr b o) ->
  Clight.eval_lvalue tge e le m l b o Full.
Proof.
  intros a l b o P V.
  assert (X: match typeof a with Tpointer ty _ => Some (Ederef a ty) | _ => None end = Some l ->
    Clight.eval_lvalue tge e le m l b o Full).
  { intros Y. destruct (typeof a); inv Y. constructor. apply same_eval; auto. }
  destruct a; auto. inv P. inv V; [apply same_eval; auto | match goal with X: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
Qed.

End VALUES.

(** ** Each step *)

Lemma accessed_by_true: forall ty chunk, accessed_by ty chunk = true -> access_mode ty = By_value chunk.
Proof.
  unfold accessed_by; intros ty chunk A. destruct (access_mode ty); try discriminate.
  apply proj_sumbool_true in A. congruence.
Qed.

Lemma builtin_step: forall f x ef tys al k e le m vl t v m', declared f e ->
  Clight.eval_exprlist ge e le m al tys vl -> external_call ef ge vl m t v m' -> proper t ->
  exists t', star loose_step tge
    (State (fn f) (plain_builtin (open (scope_of f)) x ef tys al) k e le m) t'
    (State (fn f) Sskip k e (set_opttemp x v le) m').
Proof.
  intros * D EV EC PR.
  assert (SAME: exists t', star loose_step tge
    (State (fn f) (Sbuiltin x ef tys al) k e le m) t' (State (fn f) Sskip k e (set_opttemp x v le) m')).
  { exists t. apply star_one, step2_loose. eapply step_builtin; [apply same_evals; eauto | ].
    eapply external_call_symbols_preserved; [exact (Genv.senv_transf progmatch) | eauto]. }
  assert (THEN: forall s1 s2 (b: bool) s', loose_step tge (State (fn f) (if b then s1 else s2) k e le m) E0 s' ->
    exists t', star loose_step tge (State (fn f) (maybe s1 s2) k e le m) t' s').
  { intros * ST. exists E0. eapply star_two; [apply (maybe_step e le m _ _ _ _ b) | exact ST | reflexivity]. }
  unfold plain_builtin.
  destruct x as [x | ], ef as [ | | | chunk | chunk | | | | | | | ]; try exact SAME.
- (* a read *)
  destruct tys as [ | ty1 [ | ? ?]], al as [ | a [ | ? ?]]; try exact SAME.
  destruct (place a) as [l | ] eqn:PL; [ | exact SAME].
  destruct (accessed_by (typeof l) chunk && _) eqn:C; [ | exact SAME]. clear SAME.
  apply andb_true_iff in C. destruct C as [A O]. apply accessed_by_true in A.
  inv EV. match goal with X: Clight.eval_exprlist _ _ _ _ nil _ _ |- _ => inv X end.
  simpl in EC. inv EC.
  match goal with X: sem_cast _ _ _ _ = _ |- _ => apply cast_ptr in X; subst end.
  match goal with X: volatile_load _ _ _ _ _ _ _ |- _ => inv X end.
  + destruct (volatile_value e le m' f (typeof l) chunk ev v0) as (c & R & V); auto.
    { intros n -> ->. inv PR. match goal with X: proper_event _ |- _ => simpl in X end.
      match goal with X: eventval_match _ _ _ _ |- _ => inv X end. assumption. }
    apply (THEN (Sset x l) _ false). eapply loose_state; [apply in_set; exact R | ]. apply step2_full. constructor. exact V.
  + apply (THEN _ (Sset x (unknown (typeof l))) true). apply step2_loose. constructor.
    eapply Clight.eval_Elvalue; [eapply place_ok; eauto | ]. eapply deref_loc_value; eauto.
- (* a write *)
  destruct tys as [ | ty1 [ | ty [ | ? ?]]], al as [ | a [ | v0 [ | ? ?]]]; try exact SAME.
  destruct (place a) as [l | ] eqn:PL; [ | exact SAME].
  destruct (accessed_by (typeof l) chunk && _) eqn:C; [ | exact SAME]. clear SAME.
  apply andb_true_iff in C. destruct C as [A O]. apply accessed_by_true in A. apply proj_sumbool_true in O. subst ty.
  inv EV. match goal with X: Clight.eval_exprlist _ _ _ _ (_ :: nil) _ _ |- _ => inv X end.
  match goal with X: Clight.eval_exprlist _ _ _ _ nil _ _ |- _ => inv X end.
  simpl in EC. inv EC.
  match goal with X: sem_cast _ _ _ _ = Some (Vptr _ _) |- _ => apply cast_ptr in X; subst end.
  match goal with X: volatile_store _ _ _ _ _ _ _ _ |- _ => inv X end.
  + exists E0. apply star_one. apply (maybe_step e le m' _ _ _ _ false).
  + apply (THEN _ Sskip true). apply step2_loose. econstructor; eauto using place_ok.
    * apply same_eval; eauto.
    * eapply assign_loc_value; eauto.
Qed.

(** What a function name in a call refers to. *)

Lemma name_found: forall e le m x tys ty cc vf fd, e!x = None ->
  Clight.eval_expr ge e le m (Evar x (Tfunction tys ty cc)) vf -> Genv.find_funct ge vf = Some fd ->
  (definitions w)!x = Some (Gfun fd).
Proof.
  intros * N EV FF. inv EV. match goal with X: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end; [congruence | ].
  match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end; try discriminate.
  simpl in FF. rewrite dec_eq_true in FF.
  change ((prog_defmap (program_of_program p))!x = Some (Gfun fd)).
  apply Genv.find_def_symbol. exists loc; split; auto. apply Genv.find_funct_ptr_iff; auto.
Qed.

Lemma same_received: forall fd tys vl, received (fdef fd) tys vl = received fd tys vl.
Proof. destruct fd; reflexivity. Qed.

Lemma call_step: forall f a e le m vf fd tys ty cc, declared f e ->
  classify_fun (typeof a) = fun_case_f tys ty cc -> Clight.eval_expr ge e le m a vf ->
  Genv.find_funct ge vf = Some fd -> type_of_fundef fd = Tfunction tys ty cc ->
  (is_in (named w) fd = true -> exists x tys ty cc, a = Evar x (Tfunction tys ty cc) /\ e!x = None) ->
  exists cc', classify_fun (typeof (plain_callee w (scope_of f) a)) = fun_case_f tys ty cc'
    /\ Clight.eval_expr tge e le m (plain_callee w (scope_of f) a) vf
    /\ type_of_fundef (fdef fd) = Tfunction tys ty cc' /\ cc_vararg cc' = cc_vararg cc.
Proof.
  intros * D CF EV FF TF BN. rewrite plain_type, TF.
  destruct (is_in (named w) fd) eqn:IN.
- destruct (BN eq_refl) as (x & tys1 & ty1 & cc1 & -> & N). simpl in CF. inv CF.
  unfold plain_callee. rewrite (name_found _ _ _ _ _ _ _ _ _ N EV FF), IN.
  destruct (in_dec ident_eq x (Plain.vars (scope_of f))) as [I | I]; [exfalso; apply (proj1 (D x)) in N; exact (N I) | ].
  exists (mark_cc cc). split; [reflexivity | ]. split; [ | split; reflexivity].
  apply (proj1 (same_eval _ _ _)) in EV. inv EV.
  match goal with X: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end; [congruence | ].
  match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end; try discriminate.
  eapply Clight.eval_Elvalue; [apply eval_Evar_global; eassumption | apply deref_loc_reference; reflexivity].
- exists cc. assert (X: plain_callee w (scope_of f) a = a).
  { destruct a; try reflexivity. destruct t; try reflexivity. unfold plain_callee.
    destruct (in_dec ident_eq i (Plain.vars (scope_of f))) as [I | I]; [destruct ((definitions w)!i) as [[fd1 | ] | ]; try reflexivity;
      rewrite andb_false_r; reflexivity | ].
    rewrite (name_found _ _ _ _ _ _ _ _ _ (proj2 (D i) I) EV FF), IN. reflexivity. }
  rewrite X. split; auto. split; auto. apply same_eval; auto.
Qed.

Lemma entered: forall f vl m e le m', function_entry2 ge f vl m e le m' ->
  declared f e /\ function_entry2 tge (fn f) vl m e le m'.
Proof.
  intros * E. inv E. split.
- intros x. match goal with A: alloc_variables _ _ _ _ _ _ |- _ => rewrite (alloc_names _ _ _ _ _ _ A x) end.
  split; [tauto | auto].
- constructor; auto. apply same_alloc; auto.
Qed.

Lemma chosen_step: forall s s', chooses s s' -> fine s ->
  fine s' /\ loose_step tge (plain_state s) E0 (plain_state s').
Proof.
  intros * C G. inv C; (split; [exact G | ]); cbn [plain_state plain_stmt].
- replace (plain_stmt w (scope_of f) (if b then s1 else s2))
    with (if b then plain_stmt w (scope_of f) s1 else plain_stmt w (scope_of f) s2) by (destruct b; reflexivity).
  apply maybe_step.
- destruct (any_number e le m (Tint I32 Signed noattr) (Vint n) (Econst_int n (Tint I32 Signed noattr))) as [A B];
    [exists Mint32; auto | reflexivity | ].
  eapply loose_state; [apply in_set; exact A | ]. apply step2_full. constructor. exact B.
Qed.

Theorem plain_step: forall s t s', full_step ge s t s' -> fine s -> proper t -> by_name (named w) s s' ->
  fine s' /\ exists t', star loose_step tge (plain_state s) t' (plain_state s').
Proof.
  assert (ONE: forall s t s', full_step tge s t s' -> exists t', star loose_step tge s t' s').
  { intros. exists t. apply star_one, full_loose; auto. }
  intros s t s' ST. inv_full ST; intros G PR BN; simpl in G;
  repeat match goal with X: _ /\ _ |- _ => destruct X end;
  match goal with X: external_call ?ef _ _ _ _ _ _ |- context [Sbuiltin _ ?ef _ _] => idtac | _ =>
    split; [simpl; auto | eapply ONE; cbn [plain_state plain_stmt plain_cont]] end;
  try (apply full_other; [reflexivity | ]).
- econstructor; try (apply same_eval; eassumption); [eassumption | apply same_assign; assumption].
- constructor. apply same_eval; auto.
- destruct (call_step f a e le m vf fd tyargs tyres cconv) as (cc' & C1 & C2 & C3 & C4); auto.
  rewrite <- (same_received fd tyargs vl).
  eapply full_call; [exact C1 | exact C2 | apply same_evals; eassumption
    | apply (Genv.find_funct_transf progmatch); eassumption | exact C3 | rewrite C4; assumption].
- (* a builtin *) split; [simpl; auto | ]. eapply builtin_step; eauto.
- constructor.
- constructor.
- constructor.
- constructor.
- replace (plain_stmt w (scope_of f) (if b then s1 else s2))
    with (if b then plain_stmt w (scope_of f) s1 else plain_stmt w (scope_of f) s2) by (destruct b; reflexivity).
  econstructor; [apply same_eval; eassumption | assumption].
- constructor.
- match goal with X: _ \/ _ |- _ => destruct X as [-> | ->] end; (apply full_other; [reflexivity | constructor; auto]).
- constructor.
- constructor.
- constructor.
- split; [apply ends_in_call | apply call_declares; auto].
- rewrite (plain_call_cont k nowhere (scope_of f)), <- call_cont_plain. constructor. exact H.
- split; [apply ends_in_call | apply call_declares; auto].
- rewrite (plain_call_cont k nowhere (scope_of f)), <- call_cont_plain. econstructor; [apply same_eval; eassumption | eassumption | exact H1].
- rewrite (plain_only_call k nowhere (scope_of f)) by assumption. constructor; [apply plain_is_call; auto | exact H0].
- rewrite plain_seq, plain_select. econstructor; [apply same_eval; eassumption | assumption].
- match goal with X: _ \/ _ |- _ => destruct X as [-> | ->] end; (apply full_other; [reflexivity | constructor; auto]).
- constructor.
- constructor.
- split; auto. eapply label_declares; [eassumption | apply call_declares; auto].
- constructor. rewrite call_cont_plain. cbn [fn_body plain_function]. rewrite plain_label, H. reflexivity.
- split; auto. eapply entered; eauto.
- rewrite (plain_only_call k (scope_of f) nowhere) by assumption. constructor. eapply entered; eauto.
- constructor. eapply external_call_symbols_preserved; [exact (Genv.senv_transf progmatch) | eassumption].
- constructor.
Qed.

(** ** Each run *)

Lemma plain_star: forall s t s', star (usual_step (named w)) ge s t s' -> fine s ->
  exists t', star loose_step tge (plain_state s) t' (plain_state s').
Proof.
  induction 1; intros G; [exists E0; constructor | ]. subst t.
  assert (X: fine s2 /\ exists t', star loose_step tge (plain_state s1) t' (plain_state s2)).
  { destruct H as [(ST & PR & BN) | (_ & C)]; [exact (plain_step _ _ _ ST G PR BN) | ].
    destruct (chosen_step _ _ C G) as [G' C']. split; [exact G' | exists E0; apply star_one, C']. }
  destruct X as (G' & t3 & S1). destruct (IHstar G') as (t4 & S2).
  exists (t3 ** t4). eapply star_trans; eauto.
Qed.

Theorem plain_covers: forall s0 t s, initial_state p s0 -> star (usual_step (named w)) ge s0 t s ->
  initial_state (plain p) (plain_state s0)
  /\ exists t', star loose_step tge (plain_state s0) t' (plain_state s).
Proof.
  intros * I R. inv I. split.
  - simpl. apply initial_state_intro with (b := b).
    + exact (Genv.init_mem_transf progmatch H).
    + change (Genv.find_symbol tge (prog_main p) = Some b). rewrite same_symbols. exact H0.
    + exact (Genv.find_funct_ptr_transf progmatch _ H1).
    + rewrite plain_type. assert (NM: is_in (named w) f = false); [apply main_not_named | rewrite NM; exact H2].
      change ((prog_defmap (program_of_program p))!(prog_main p) = Some (Gfun f)).
      apply Genv.find_def_symbol. exists b; split; auto. apply Genv.find_funct_ptr_iff; auto.
  - eapply plain_star; eauto. simpl; auto.
Qed.

End PLAIN.
