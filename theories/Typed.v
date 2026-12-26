(** * Variables that hold no address

  A variable of type [int], [char] or [_Bool] never holds an address: a conversion of one to these types has no
  meaning in CompCert's semantics, and an address in memory does not fit into four bytes. But the semantics does not check
  the types of variables. So [ints_of] checks that everything that a function puts into these variables has such a type, and [good_step] says
  that this is enough. [clightgen] writes programs for which it is so. *)

From compcert Require Import Coqlib Maps AST Integers Values Memory Globalenvs Events Smallstep.
From compcert Require Import Ctypes Cop Clight.
From Verown Require Import Loose Once Conditions.
Local Open Scope list_scope.

(** Expressions that are not an address. *)

Fixpoint number (I: ids) (a: expr) : bool :=
  small (typeof a) &&
  match a with
  | Econst_int _ _ | Evar _ _ | Ederef _ _ | Efield _ _ _ | Eunop _ _ _ | Ecast _ _ => true
  | Etempvar x _ => mem x I
  | Ebinop op a b _ => comparing op || number I a && number I b
  | _ => false
  end.

Definition result_small (ty: type) : bool :=
  match ty with Tfunction _ t _ | Tpointer (Tfunction _ t _) _ => small t | _ => false end.

Fixpoint fine (I: ids) (s: statement) : bool :=
  match s with
  | Sset x a => negb (mem x I) || number I a
  | Scall (Some x) a _ => negb (mem x I) || result_small (typeof a)
  | Sbuiltin (Some x) _ _ _ => negb (mem x I)
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => fine I s1 && fine I s2
  | Sswitch _ sl => fine_cases I sl
  | Slabel _ s => fine I s
  | _ => true
  end
with fine_cases (I: ids) (sl: labeled_statements) : bool :=
  match sl with LSnil => true | LScons _ s sl => fine I s && fine_cases I sl end.

Definition all_small (I: ids) (l: list (ident * type)) : bool := forallb (fun x => negb (mem (fst x) I) || small (snd x)) l.

(** The results of functions without a body, too. *)

Definition fine_result (fd: fundef) : bool :=
  match fd with
  | External ef _ t _ =>
      negb (small t)
      || match ef with
         | EF_external _ sg | EF_builtin _ sg | EF_runtime _ sg => match sig_res sg with Xbool | Xint8signed | Xint8unsigned | Xint16signed | Xint16unsigned | Xint => true | _ => false end
         | _ => false end
  | _ => true end.

Definition fine_results (defs: list (ident * globdef fundef type)) : bool :=
  forallb (fun d => match snd d with Gfun fd => fine_result fd | _ => true end) defs.

Definition ints_of (ok: bool) (f: function) : ids :=
  let I := ids_of (map fst (filter (fun x => small (snd x)) (fn_params f ++ fn_temps f))) in
  if ok && all_small I (fn_params f) && fine I (fn_body f) then I else PTree.empty _.

Lemma mem_empty: forall x, mem x (PTree.empty _) = false.
Proof. intros. unfold mem. rewrite PTree.gempty. reflexivity. Qed.

Lemma fine_empty: forall s, fine (PTree.empty _) s = true
with fine_cases_empty: forall sl, fine_cases (PTree.empty _) sl = true.
Proof.
- destruct s; simpl; auto; rewrite ?mem_empty, ?fine_empty; auto; destruct o; auto; rewrite mem_empty; auto.
- destruct sl; simpl; auto. rewrite fine_empty, fine_cases_empty. reflexivity.
Qed.

Lemma ints_fine: forall ok f, fine (ints_of ok f) (fn_body f) = true /\ all_small (ints_of ok f) (fn_params f) = true
  /\ forall x, mem x (ints_of ok f) = true -> ok = true.
Proof.
  intros. unfold ints_of. cbv zeta. destruct (_ && fine _ _) eqn:E.
- apply andb_true_iff in E. destruct E as [E ?]. apply andb_true_iff in E. tauto.
- split; [apply fine_empty | split]; [ | intros x X; rewrite mem_empty in X; discriminate].
  unfold all_small. apply forallb_forall. intros. rewrite mem_empty. reflexivity.
Qed.

(** ** Values *)

Lemma cast_number: forall v ty ty' m w, sem_cast v ty ty' m = Some w -> small ty' = true -> ~ a_pointer w.
Proof.
  intros * C T. destruct ty' as [ | sz sg ? | | | | | | | ]; try discriminate T. unfold sem_cast in C.
  destruct (classify_cast ty (Tint sz sg a)) eqn:CC; try discriminate C;
  try (destruct ty as [ | ? ? ? | ? ? | [] ? | ? ? | ? ? ? | ? ? ? | ? ? | ? ? ]; destruct sz; cbn in CC; change Archi.ptr64 with true in CC; discriminate CC);
  destruct v; try discriminate C; try change Archi.ptr64 with true in C; try discriminate C;
  repeat (match type of C with match ?c with _ => _ end = _ => destruct c end; try discriminate C); inv C; unfold Val.of_bool;
  repeat match goal with |- context [if ?c then _ else _] => destruct c end; simpl; auto.
Qed.

Lemma unary_number: forall op v ty m w, sem_unary_operation op v ty m = Some w -> ~ a_pointer w.
Proof.
  intros * U. destruct op; cbn [sem_unary_operation] in U.
- unfold sem_notbool in U. destruct (bool_val v ty m) as [[] | ]; inv U; simpl; auto.
- unfold sem_notint in U. destruct (classify_notint ty); try discriminate U; destruct v; inv U; simpl; auto.
- unfold sem_neg in U. destruct (classify_neg ty); try discriminate U; destruct v; inv U; simpl; auto.
- unfold sem_absfloat in U. destruct (classify_neg ty); try discriminate U; destruct v; inv U; simpl; auto.
Qed.

Lemma bool_number: forall b, ~ a_pointer (Val.of_bool b).
Proof. destruct b; simpl; auto. Qed.

Lemma compare_number: forall ce op v ty v' ty' m w, comparing op = true -> sem_binary_operation ce op v ty v' ty' m = Some w -> ~ a_pointer w.
Proof.
  intros * C U. rewrite compares in U by auto.
  assert (P: forall c x y z, cmp_ptr m c x y = Some z -> ~ a_pointer z).
  { unfold cmp_ptr. intros * X. destruct (if Archi.ptr64 then _ else _) as [b | ]; inv X. apply bool_number. }
  unfold sem_cmp in U. destruct (classify_cmp ty ty');
  [eapply P; exact U | destruct v'; try discriminate U | destruct v; try discriminate U | destruct v'; try discriminate U | destruct v; try discriminate U | ];
  try (change Archi.ptr64 with true in U; cbv iota in U; try discriminate U; eapply P; exact U).
  unfold sem_binarith in U. destruct (sem_cast v ty _ m) as [v1 | ]; try discriminate U. destruct (sem_cast v' ty' _ m) as [v2 | ]; try discriminate U.
  destruct (classify_binarith ty ty'); try discriminate U; destruct v1; try discriminate U; destruct v2; try discriminate U; inv U; apply bool_number.
Qed.

Lemma load_number: forall ty m b o bf v, deref_loc ty m b o bf v -> small ty = true -> ~ a_pointer v.
Proof.
  intros * D T. inv D.
- match goal with L: Mem.loadv _ _ _ = _ |- _ => simpl in L; destruct (zle _ _); try discriminate L; apply Mem.load_type in L; rename L into X end.
  assert (Y: Val.has_type v AST.Tint).
  { destruct ty as [ | [] [] ? | | | | | | | ]; try discriminate T; match goal with A: access_mode _ = _ |- _ => inv A end; exact X. }
  clear X. rename Y into X.
  destruct v; simpl in *; auto; change (true = false) in X; discriminate X.
- destruct ty as [ | [] [] ? | | | | | | | ]; discriminate.
- destruct ty as [ | [] [] ? | | | | | | | ]; discriminate.
- match goal with L: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv L end. simpl; auto.
Qed.

Lemma eval_number: forall I ge e le m a v, typed I le -> number I a = true -> Loose.eval_expr ge e le m a v -> ~ a_pointer v.
Proof.
  intros * TY N E. revert v E. induction a; intros v0 E; simpl in N; try (rewrite andb_false_r in N; discriminate N); apply andb_true_iff in N; destruct N as [SM N];
  inv E; try no_place; try (eapply load_number; eauto; fail); try (simpl; auto; fail).
- eapply TY; eauto.
- match goal with X: fits_type _ _ |- _ => destruct X as (chunk & AC & FT) end.
  destruct t as [ | [] [] ? | | | | | | | ]; try discriminate SM; inv AC; destruct v0; simpl; auto; discriminate FT.
- eapply unary_number; eauto.
- destruct (comparing b) eqn:C; [eapply compare_number; eauto | ]. simpl in N. apply andb_true_iff in N. destruct N as [N1 N2].
  assert (S1: small (typeof a1) = true) by (destruct a1; simpl in *; apply andb_true_iff in N1; tauto).
  assert (S2: small (typeof a2) = true) by (destruct a2; simpl in *; apply andb_true_iff in N2; tauto).
  destruct (small_operation b _ _ S1 S2) as (f & F1 & F2). match goal with X: sem_binary_operation _ _ _ _ _ _ _ = _ |- _ => rewrite F2 in X; rename X into U end.
  destruct v1; try discriminate U. destruct v2; try discriminate U. destruct (F1 _ _ _ U) as (i1 & ->). simpl; auto.
- match goal with X: any_answer _ _ _ _ _ _ |- _ => destruct X as [PV [AN _]] end.
  destruct (comparing b) eqn:C.
  + destruct b; try discriminate C; simpl in AN; intros P; destruct v0; simpl in P; auto; unfold Vtrue, Vfalse in AN; intuition discriminate.
  + simpl in N. apply andb_true_iff in N. destruct N as [N1 N2]. exfalso. destruct PV as [PV | PV]; [eapply IHa1 | eapply IHa2]; eauto.
- eapply cast_number; eauto.
Qed.

(** ** Runs *)

Fixpoint given (tys: list type) (vl: list val) : Prop :=
  match tys, vl with ty :: tys, v :: vl => (small ty = true -> ~ a_pointer v) /\ given tys vl | _, _ => True end.

Lemma evals_given: forall ge e le m al tys vl, Clight.eval_exprlist ge e le m al tys vl -> given tys vl.
Proof. induction 1; simpl; auto. split; auto. intros. eapply cast_number; eauto. Qed.

Lemma given_first: forall tys more vl, given (tys ++ more) vl -> given tys (firstn (length tys) vl).
Proof. induction tys as [ | ty tys IH]; intros more [ | v vl] G; simpl in *; auto. destruct G; split; eauto. Qed.

Lemma typed_empty: forall le, typed (PTree.empty _) le.
Proof. intros le x v M. rewrite mem_empty in M. discriminate. Qed.

Lemma typed_set: forall I le x v, typed I le -> (mem x I = true -> ~ a_pointer v) -> typed I (PTree.set x v le).
Proof. intros * T N y w M E. rewrite PTree.gsspec in E. destruct (peq y x); [inv E; auto | eauto]. Qed.

Lemma typed_undef: forall I l, typed I (create_undef_temps l).
Proof.
  induction l as [ | [x t] l IH]; simpl; [intros x v _ E; rewrite PTree.gempty in E; discriminate | ].
  apply typed_set; auto.
Qed.

Lemma typed_bind: forall I params vl le le', bind_parameter_temps params vl le = Some le' -> all_small I params = true ->
  given (type_of_params params) vl -> typed I le -> typed I le'.
Proof.
  induction params as [ | [x t] params IH]; intros [ | v vl] le le' B A G T; simpl in *; try discriminate; [inv B; auto | ].
  apply andb_true_iff in A. destruct A as [A1 A2]. destruct G as [G1 G2]. eapply IH; eauto. apply typed_set; auto.
  intros M. rewrite M in A1. auto.
Qed.

Section RUNS.

Variable p: program.
Variable ok: bool.
Hypothesis OK: ok = true -> fine_results (prog_defs p) = true.

Local Notation ge := (globalenv p).
Local Notation ints := (ints_of ok).

Definition result_of (fd: fundef) : type := match fd with Internal f => fn_return f | External _ _ t _ => t end.

(** [ty] is the type of what the running function returns, and [I] its variables. *)

Inductive fine_cont : type -> ids -> cont -> Prop :=
  | fine_stop: forall ty I, fine_cont ty I Kstop
  | fine_seq: forall ty I s k, fine I s = true -> fine_cont ty I k -> fine_cont ty I (Kseq s k)
  | fine_loop1: forall ty I s1 s2 k, fine I s1 = true -> fine I s2 = true -> fine_cont ty I k -> fine_cont ty I (Kloop1 s1 s2 k)
  | fine_loop2: forall ty I s1 s2 k, fine I s1 = true -> fine I s2 = true -> fine_cont ty I k -> fine_cont ty I (Kloop2 s1 s2 k)
  | fine_switch: forall ty I k, fine_cont ty I k -> fine_cont ty I (Kswitch k)
  | fine_call: forall ty I o f e le k, (forall x, o = Some x -> mem x (ints f) = true -> small ty = true /\ ok = true) ->
      typed (ints f) le -> fine_cont (fn_return f) (ints f) k -> fine_cont ty I (Kcall o f e le k).

Inductive good : state -> Prop :=
  | good_at: forall f s k e le m, fine (ints f) s = true -> typed (ints f) le -> fine_cont (fn_return f) (ints f) k -> good (State f s k e le m)
  | good_call: forall fd args k m, (ok = true -> fine_result fd = true) ->
      match fd with Internal f => given (type_of_params (fn_params f)) args | _ => True end ->
      (forall I, fine_cont (result_of fd) I k) -> good (Callstate fd args k m)
  | good_return: forall ty v k m, (ok = true -> small ty = true -> ~ a_pointer v) -> (forall I, fine_cont ty I k) -> good (Returnstate v k m).

Lemma fine_call_cont: forall ty I k, fine_cont ty I k -> forall I', fine_cont ty I' (call_cont k).
Proof. induction 1; intros; simpl; auto; constructor; auto. Qed.

Lemma fine_label: forall l ty I s k, fine I s = true -> fine_cont ty I k ->
  forall s1 k1, find_label l s k = Some (s1, k1) -> fine I s1 = true /\ fine_cont ty I k1
with fine_label_cases: forall l ty I sl k, fine_cases I sl = true -> fine_cont ty I k ->
  forall s1 k1, find_label_ls l sl k = Some (s1, k1) -> fine I s1 = true /\ fine_cont ty I k1.
Proof.
- intros l ty I. induction s; intros k S K s3 k3 F; simpl in F, S; try discriminate; try (apply andb_true_iff in S; destruct S as [S1 S2]).
  + destruct (find_label l s1 _) as [[] | ] eqn:E; [inv F; eapply IHs1; [ | | exact E]; auto; constructor; auto | eapply IHs2; eauto].
  + destruct (find_label l s1 _) as [[] | ] eqn:E; [inv F; eapply IHs1; [ | | exact E]; auto | eapply IHs2; eauto].
  + destruct (find_label l s1 _) as [[] | ] eqn:E; [inv F; eapply IHs1; [ | | exact E]; auto; constructor; auto | eapply IHs2; [ | | exact F]; auto; constructor; auto].
  + eapply fine_label_cases; [ | | exact F]; auto; constructor; auto.
  + destruct (ident_eq l l0); [inv F; auto | eapply IHs; eauto].
- intros l ty I. induction sl as [ | c s sl IH]; intros k S K s3 k3 F; simpl in F, S; try discriminate. apply andb_true_iff in S; destruct S as [S1 S2].
  assert (Q: forall sl, fine_cases I sl = true -> fine I (seq_of_labeled_statement sl) = true).
  { clear. induction sl; simpl; auto. intros A. apply andb_true_iff in A. destruct A. rewrite H, IHsl; auto. }
  destruct (find_label l s _) as [[] | ] eqn:E; [inv F; eapply fine_label; [ | | exact E]; auto; constructor; auto | eapply IH; eauto].
Qed.

Lemma fine_seq_cases: forall I sl, fine_cases I sl = true -> fine I (seq_of_labeled_statement sl) = true.
Proof. induction sl; simpl; auto. intros A. apply andb_true_iff in A. destruct A as [A B]. rewrite A, IHsl; auto. Qed.

Lemma fine_select: forall I n sl, fine_cases I sl = true -> fine_cases I (select_switch n sl) = true.
Proof.
  intros I n sl A. unfold select_switch.
  assert (D: fine_cases I (select_switch_default sl) = true).
  { induction sl as [ | [] s sl IH]; simpl in *; auto. apply andb_true_iff in A. apply IH; tauto. }
  destruct (select_switch_case n sl) as [x | ] eqn:E; auto. clear D. revert x E.
  induction sl as [ | [] s sl IH]; simpl in *; intros x E; try discriminate; (apply andb_true_iff in A; destruct A as [A B]); auto.
  destruct (zeq z n); [inv E; simpl; rewrite A, B; auto | auto].
Qed.

Lemma defined_result: forall vf fd, Genv.find_funct ge vf = Some fd -> ok = true -> fine_result fd = true.
Proof.
  intros * F O. destruct (Genv.find_funct_inversion _ _ F) as (x & J). apply OK in O. unfold fine_results in O. rewrite forallb_forall in O.
  exact (O _ J).
Qed.

Theorem good_step: forall s t s', good s -> loose_step ge s t s' -> good s'.
Proof.
  intros * G H. inversion H as [? ? s1 ? ? ? ? ? ? R FS | ? ? ? ? ? ? ST | ? ? ? ? ? ST]; subst; clear H.
- inv G. match goal with X: fine _ s0 = true |- _ => rename X into FI end. match goal with X: typed _ _ |- _ => rename X into TY end.
  match goal with X: fine_cont _ _ _ |- _ => rename X into K end.
  inversion FS as [? ? ? ? ? ? ? ? tyargs tyres cconv more vf vl fd CF EF EA FF TF MO | ? ? ? NC ST]; subst; clear FS.
  + apply reads_in_shape in R. destruct R as (a0 & al0 & -> & R1 & R2). constructor.
    * intros. eapply defined_result; eauto.
    * destruct fd as [f0 | ]; auto. simpl in TF. unfold type_of_function in TF. inv TF. simpl. eapply given_first, evals_given; eauto.
    * intros I. constructor; auto. intros x -> M. assert (result_of fd = tyres) by (destruct fd; simpl in *; [unfold type_of_function in TF | ]; congruence). subst tyres.
      split; [ | eapply ints_fine; eauto]. simpl in FI. rewrite M in FI. simpl in FI. rewrite (reads_type _ _ _ _ _ _ R1) in CF.
      destruct (typeof a0) as [ | ? ? ? | | | [ | ? ? ? | | | | | | | ] ? | | | | ]; try discriminate CF; inv CF; auto.
  + unfold step2 in ST. inv ST; try discriminate NC; apply reads_in_shape in R; cbn beta iota in R;
    repeat (match type of R with exists _, _ => let x := fresh "a" in destruct R as [x R] | _ = _ /\ _ => let E := fresh in destruct R as [E R] end); subst; simpl in FI;
    try (apply andb_true_iff in FI; destruct FI as [FI1 FI2]);
    try (match goal with X: _ \/ _ |- _ => destruct X; subst end; simpl in FI);
    try (match type of K with fine_cont _ _ ?kk => tryif is_var kk then fail else (inversion K; subst; clear K) end);
    try (constructor; auto; try (constructor; auto); simpl; rewrite ?FI1, ?FI2; auto; fail).
    * constructor; auto. apply typed_set; auto. intros M. rewrite M in FI. simpl in FI. eapply eval_number; eauto. eapply reads_eval; eauto.
    * constructor; auto. destruct optid; simpl; auto. apply typed_set; auto. intros M. rewrite M in FI. discriminate.
    * constructor; auto. destruct b; auto.
    * constructor; auto. simpl. repeat match goal with X: fine _ _ = true |- _ => rewrite X; clear X end. reflexivity.
    * econstructor; [ | eapply fine_call_cont; eauto]. simpl; auto.
    * econstructor; [ | eapply fine_call_cont; eauto]. intros _ T. eapply cast_number; eauto.
    * econstructor; [simpl; auto | ]. intros I. apply fine_call_cont with (I' := I) in K. destruct k; try contradiction; exact K.
    * constructor; auto; [apply fine_seq_cases, fine_select; auto | constructor; auto].
    * destruct (ints_fine ok f) as (B & _). pose proof (fine_call_cont _ _ _ K) as K'.
      match goal with X: find_label _ _ _ = _ |- _ => destruct (fine_label _ _ _ _ _ B (K' _) _ _ X); constructor; auto end.
- inv G. unfold step2 in ST. inv ST.
  + match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end. destruct (ints_fine ok f) as (B & A & _). constructor; auto.
    eapply typed_bind; eauto using typed_undef.
  + econstructor; [ | eassumption]. intros O T. simpl in *. match goal with X: ok = true -> _ |- _ => specialize (X O); rewrite T in X; simpl in X; rename X into FR end.
    match goal with X: external_call _ _ _ _ _ _ _ |- _ => apply external_call_well_typed in X; rename X into W end.
    destruct ef; try discriminate FR; simpl in W; unfold proj_sig_res in W; destruct (sig_res sg); try discriminate FR;
    destruct vres; simpl; auto; change (true = false) in W; discriminate W.
- inv G. unfold step2 in ST. inv ST. match goal with X: forall I, fine_cont _ I _ |- _ => specialize (X (PTree.empty _)); inv X end. constructor; auto.
  destruct optid as [x | ]; simpl; auto. apply typed_set; auto. intros M. match goal with X: forall x, Some _ = Some x -> _ |- _ => destruct (X _ eq_refl M) end. auto.
Qed.

Lemma good_initial: forall s, initial_state p s -> good s.
Proof.
  intros * I. inv I. constructor.
- intros. eapply defined_result; eauto. rewrite Genv.find_funct_find_funct_ptr. eassumption.
- destruct f; simpl; auto. destruct (type_of_params _); exact Logic.I.
- constructor.
Qed.

End RUNS.
