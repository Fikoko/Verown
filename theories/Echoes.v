(** * Tests of a pointer that was just stored

  After a pointer has been stored in a field, the program often asks the field whether it is null, and not the variable that the pointer came from:

<<
    t = malloc(n);                         t = malloc(n);
    b->data = t;                           b->data = t;
    if (!b->data) {         becomes        if (!b->data) {
      b->data = old;                         if (t) for (;;) ;
      return 0;                              b->data = old;
    }                                        return 0;
                                           }
>>

  The new loop is never reached. [Leaks] follows variables, but not the memory of the caller. Now it sees that [t] is null there, so nothing is lost.

  This only looks at conditions that come directly after the assignment, or after other such conditions: see [then_known]. The loop is only added in functions that
  put the old pointer back: see [put_back].

  The theorem [echoed_covers] says that each run of the program is one of the new one, with the same memory and variables. It assumes nothing. *)

From compcert Require Import Coqlib Maps Errors AST Integers Values Memory Globalenvs Events.
From compcert Require Import Smallstep Linking Ctypes Cop Clight.
From Verown Require Import Loose Plain Conditions.
From Verown Require Import ClightMonitor Checker Provenance Frames Escape Runs Promises Reach Leaks Failures Failed.
Import Plain Promises Loose Failures.
Local Open Scope list_scope.

(** ** The new statements *)

(** The place [q] holds the pointer that the variable [t] holds. [Never]: the program does not get here. *)

Inductive known : Type :=
  | Never
  | Nothing
  | Echo (q: expr) (t: ident) (ty: type).

Definition known_eq: forall a b: known, {a = b} + {a <> b}.
Proof. decide equality; auto using expr_eq, ident_eq, type_eq. Defined.

(** Places whose address does not depend on what is in memory. *)

Fixpoint simple (q: expr) : bool :=
  match q with
  | Evar _ _ => true
  | Ederef (Etempvar _ _) _ => true
  | Efield q _ _ => simple q && match access_mode (typeof q) with By_copy => true | _ => false end
  | _ => false end.

(** The variable whose pointer [a] is, and its type. *)

Fixpoint kept (a: expr) : option (ident * type) :=
  match a with
  | Etempvar t ty => if is_pointer ty then Some (t, ty) else None
  | Ecast a (Tpointer _ _) => kept a
  | _ => None end.

Definition stores (a1 a2: expr) : known :=
  if simple a1 && is_pointer (typeof a1) then match kept a2 with Some (t, ty) => Echo a1 t ty | None => Nothing end else Nothing.

(** If [a] is true or false, as [b] says, then [q] holds a null pointer. *)

Fixpoint asks (q: expr) (b: bool) (a: expr) : bool :=
  (if expr_eq a q then negb b else false) ||
  match a with
  | Eunop Onotbool a _ => is_test (typeof a) && asks q (negb b) a
  | Ebinop Oeq a1 a2 _ => with_zero a1 a2 && asks q (negb b) a1 || with_zero a2 a1 && asks q (negb b) a2
  | Ebinop One a1 a2 _ => with_zero a1 a2 && asks q b a1 || with_zero a2 a1 && asks q b a2
  | Ecast a ty => keeps_zero (typeof a) ty && asks q b a
  | _ => false
  end.

(** The variables that [q] is read into, as in [old = b->data], and whether one of them is stored in [q] again. The loop is only added in functions that do so. *)

Fixpoint savers (q: expr) (s: statement) : list ident :=
  match s with
  | Sset x a => if expr_eq a q then x :: nil else nil
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => savers q s1 ++ savers q s2
  | Sswitch _ sl => savers_in q sl
  | Slabel _ s => savers q s
  | _ => nil end
with savers_in (q: expr) (sl: labeled_statements) : list ident :=
  match sl with LSnil => nil | LScons _ s sl => savers q s ++ savers_in q sl end.

Fixpoint puts (q: expr) (l: list ident) (s: statement) : bool :=
  match s with
  | Sassign a b => match kept b with Some (x, _) => existsb (Pos.eqb x) l && if expr_eq a q then true else false | None => false end
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => puts q l s1 || puts q l s2
  | Sswitch _ sl => puts_in q l sl
  | Slabel _ s => puts q l s
  | _ => false end
with puts_in (q: expr) (l: list ident) (sl: labeled_statements) : bool :=
  match sl with LSnil => false | LScons _ s sl => puts q l s || puts_in q l sl end.

Definition put_back (s: statement) (q: expr) : bool := match savers q s with nil => false | l => puts q l s end.

Section BACK.

Variable B: expr -> bool.

Definition noted (F: known) (b: bool) (a: expr) (s: statement) : statement :=
  match F with
  | Echo q t ty => if is_test (typeof a) && asks q b a && B q then Ssequence (holds_pointer (Etempvar t ty)) s else s
  | _ => s end.

Definition either (F G: known) : known :=
  match F, G with Never, x | x, Never => x | _, _ => if known_eq F G then F else Nothing end.

(** What is known after [s], if [F] was known before. *)

Fixpoint then_known (F: known) (s: statement) : known :=
  match s with
  | Sskip => F
  | Sassign a1 a2 => stores a1 a2
  | Ssequence s1 s2 => then_known (then_known F s1) s2
  | Sifthenelse _ s1 s2 => either (then_known F s1) (then_known F s2)
  | Sbreak | Scontinue | Sreturn _ | Sgoto _ => Never
  | _ => Nothing end.

Fixpoint echo (F: known) (s: statement) {struct s} : statement :=
  match s with
  | Ssequence s1 s2 => Ssequence (echo F s1) (echo (then_known F s1) s2)
  | Sifthenelse a s1 s2 => Sifthenelse a (noted F true a (echo F s1)) (noted F false a (echo F s2))
  | Sloop s1 s2 => Sloop (echo Nothing s1) (echo Nothing s2)
  | Sswitch a sl => Sswitch a (echo_cases sl)
  | Slabel l s => Slabel l (echo Nothing s)
  | _ => s end
with echo_cases (sl: labeled_statements) {struct sl} : labeled_statements :=
  match sl with LSnil => LSnil | LScons c s sl => LScons c (echo Nothing s) (echo_cases sl) end.

End BACK.

Definition echo_function (f: function) : function :=
  {| fn_return := fn_return f; fn_callconv := fn_callconv f; fn_params := fn_params f; fn_vars := fn_vars f; fn_temps := fn_temps f; fn_body := echo (put_back (fn_body f)) Nothing (fn_body f) |}.

Definition echo_fundef (fd: fundef) : fundef := match fd with Internal f => Internal (echo_function f) | _ => fd end.

Definition echoed (p: program) : program :=
  {| prog_defs := map (transform_program_globdef echo_fundef) (prog_defs p);
     prog_public := prog_public p; prog_main := prog_main p; prog_types := prog_types p;
     prog_comp_env := prog_comp_env p; prog_comp_env_eq := prog_comp_env_eq p |}.

(** ** Each run *)

Section ECHOED.

Variable p: program.

Local Notation ge := (globalenv p).
Local Notation tge := (globalenv (echoed p)).
Local Notation fdef := echo_fundef.
Local Notation new := echo_function.

Lemma progmatch: match_program (fun _ f tf => tf = fdef f) eq (program_of_program p) (program_of_program (echoed p)).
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

Lemma entry_same: forall f vargs m e le m1, function_entry2 ge f vargs m e le m1 -> function_entry2 tge (new f) vargs m e le m1.
Proof. intros * E. inv E. constructor; auto using same_alloc. Qed.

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

(** *** What is known is true *)

Definition a_word (v: val) : Prop := match v with Vptr _ _ | Vlong _ => True | _ => False end.

Definition holds (F: known) (e: env) (le: temp_env) (m: mem) : Prop :=
  match F with
  | Never => False
  | Nothing => True
  | Echo q t ty => is_pointer ty = true /\ exists v, le!t = Some v /\ a_word v /\ forall w, eval_expr ge e le m q w -> w = v
  end.

Lemma simple_one: forall e le m1 m2 q, simple q = true -> forall b1 o1 bf1 b2 o2 bf2,
  eval_lvalue ge e le m1 q b1 o1 bf1 -> eval_lvalue ge e le m2 q b2 o2 bf2 -> b1 = b2 /\ o1 = o2 /\ bf1 = bf2.
Proof.
  intros e le m1 m2. induction q; intros SI * L1 L2; try discriminate SI; simpl in SI.
- inv L1; inv L2; try congruence; repeat split; congruence.
- destruct q; try discriminate SI. inv L1; inv L2.
  repeat match goal with X: eval_expr _ _ _ _ (Etempvar _ _) _ |- _ => inv X; [ | match goal with Y: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Y end] end.
  repeat split; congruence.
- apply andb_true_iff in SI. destruct SI as [SI AM]. destruct (access_mode (typeof q)) eqn:A; try discriminate AM.
  assert (X: forall b1 o1 b2 o2, eval_expr ge e le m1 q (Vptr b1 o1) -> eval_expr ge e le m2 q (Vptr b2 o2) -> b1 = b2 /\ o1 = o2).
  { assert (Y: forall m b o, eval_expr ge e le m q (Vptr b o) -> exists bf, eval_lvalue ge e le m q b o bf).
    { intros * EV. inv EV; try discriminate SI. match goal with Z: deref_loc _ _ _ _ _ _ |- _ => inv Z; try congruence end; eauto.
      match goal with Z: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv Z end; simpl in *; congruence. }
    intros * E1 E2. destruct (Y _ _ _ E1) as (x1 & Y1). destruct (Y _ _ _ E2) as (x2 & Y2). destruct (IHq SI _ _ _ _ _ _ Y1 Y2) as (? & ? & _). auto. }
  inv L1; inv L2; try congruence;
  match goal with E1: eval_expr _ _ _ m1 q _, E2: eval_expr _ _ _ m2 q _ |- _ => destruct (X _ _ _ _ E1 E2); subst end; repeat split; congruence.
Qed.

Lemma pointer_cast: forall v t1 t2 m w, is_pointer t1 = true -> is_pointer t2 = true -> sem_cast v t1 t2 m = Some w -> w = v /\ a_word v.
Proof.
  intros * P1 P2 C. destruct t1; try discriminate P1; destruct t2; try discriminate P2. unfold sem_cast in C; cbn in C. change Archi.ptr64 with true in C; cbn in C.
  destruct v; try discriminate C; inv C; split; simpl; auto.
Qed.

Lemma kept_value: forall e le m a t ty v, kept a = Some (t, ty) -> eval_expr ge e le m a v -> is_pointer ty = true /\ is_pointer (typeof a) = true /\ le!t = Some v.
Proof.
  induction a; intros * K EV; try discriminate K; simpl in K.
- destruct (is_pointer t) eqn:P; inv K. inv EV; [auto | ]. match goal with Y: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Y end.
- destruct t; try discriminate K. inv EV; [ | match goal with Y: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Y end].
  match goal with X: eval_expr _ _ _ _ a _ |- _ => destruct (IHa _ _ _ K X) as (A & B & C) end.
  match goal with X: sem_cast _ _ _ _ = _ |- _ => apply pointer_cast in X; auto; destruct X as [-> _] end. auto.
Qed.

Lemma stores_holds: forall e le m a1 a2 loc ofs bf v2 v m', eval_lvalue ge e le m a1 loc ofs bf -> eval_expr ge e le m a2 v2 ->
  sem_cast v2 (typeof a2) (typeof a1) m = Some v -> assign_loc ge (typeof a1) m loc ofs bf v m' -> holds (stores a1 a2) e le m'.
Proof.
  intros * LV EV SC AL. unfold stores. destruct (_ && _) eqn:C; [ | exact Logic.I]. apply andb_true_iff in C. destruct C as [SI PT].
  destruct (kept a2) as [[t ty] | ] eqn:K; [ | exact Logic.I]. destruct (kept_value _ _ _ _ _ _ _ K EV) as (P1 & P2 & T).
  destruct (pointer_cast _ _ _ _ _ P2 PT SC) as [-> W]. split; [exact P1 | ]. exists v2. split; [exact T | split; [exact W | ]]. intros w EW.
  assert (X: exists b o bf1, eval_lvalue ge e le m' a1 b o bf1 /\ deref_loc (typeof a1) m' b o bf1 w).
  { destruct a1; try discriminate SI; inv EW; eauto. simpl in SI. discriminate SI. }
  destruct X as (b & o & bf1 & LW & DL). destruct (simple_one _ _ _ _ _ SI _ _ _ _ _ _ LV LW) as (-> & -> & ->).
  destruct (typeof a1); try discriminate PT. inv DL; try discriminate; [ | match goal with X: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv X end]. inv AL; try discriminate.
  repeat match goal with X: access_mode _ = _ |- _ => inv X end.
  match goal with X: Mem.storev _ _ _ _ = _ |- _ => apply storev_store in X; apply Mem.load_store_same in X end.
  match goal with X: Mem.loadv _ _ _ = _ |- _ => apply loadv_load in X end.
  assert (E: Val.load_result Mptr v2 = v2) by (destruct v2; try contradiction; reflexivity). congruence.
Qed.

(** As [equal_zero], with the 0 on the left. *)

Lemma zero_equal: forall t1 t2 v1 v2 m v, (forall a1 a2, typeof a1 = t1 -> typeof a2 = t2 -> is_null a2 = true -> with_zero a1 a2 = true) ->
  (exists a2, typeof a2 = t2 /\ is_null a2 = true) -> a_null v2 -> forall eq: bool,
  sem_binary_operation ge (if eq then Oeq else One) v2 t2 v1 t1 m = Some v
  \/ sem_binary_operation ge (if eq then Oeq else One) v2 t2 v1 t1 m = None /\ any_answer (if eq then Oeq else One) t2 t1 v2 v1 v ->
  zero_value v = if eq then negb (zero_value v1) else zero_value v1.
Proof.
  intros * W (a2 & T2 & N2) N eq H. specialize (W (Econst_int Int.zero t1) a2 eq_refl T2 N2).
  assert (P2: ~ a_pointer v2) by (destruct N as [-> | ->]; exact (fun x => x)).
  destruct H as [H | [_ (P & A & _)]].
  2: { destruct P as [P | P]; [contradiction | ]. destruct v1; try contradiction. destruct eq; destruct A as [-> | (-> & X & _)]; try reflexivity; contradiction. }
  unfold with_zero in W. rewrite N2 in W. cbn [andb typeof] in W. rewrite T2 in W. clear N2 T2 a2 P2.
  destruct t1; try discriminate W; destruct t2 as [ | [] [] ? | | | | | | | ]; try discriminate W;
  destruct eq; destruct N as [-> | ->]; cbn -[Int.eq Int64.eq] in H; unfold sem_cmp, cmp_ptr, sem_binarith, sem_cast in H; cbn -[Int.eq Int64.eq] in H; change Archi.ptr64 with true in H; cbn -[Int.eq Int64.eq] in H;
  try (destruct i; destruct s; cbn -[Int.eq Int64.eq] in H); destruct v1; cbn -[Int.eq Int64.eq] in H; try discriminate H; try (destruct (_ || _) in H; inv H; reflexivity);
  change (Vptrofs (Ptrofs.of_ints Int.zero)) with (Vlong Int64.zero) in H; change (Vptrofs (Ptrofs.of_intu Int.zero)) with (Vlong Int64.zero) in H; change Archi.ptr64 with true in H;
  cbn -[Int.eq Int64.eq] in H;
  try (rewrite Int64.eq_true in H; cbn -[Mem.valid_pointer] in H; change Archi.ptr64 with true in H; cbn -[Mem.valid_pointer] in H;
    destruct (Mem.valid_pointer _ _ _ || Mem.valid_pointer _ _ _) in H; inv H; reflexivity);
  inv H; rewrite ?zero_of_bool, ?negb_involutive; rewrite ?(Int.eq_sym Int.zero), ?(Int64.eq_sym Int64.zero); reflexivity.
Qed.

Lemma asks_right: forall e le m q v0, (forall w, eval_expr ge e le m q w -> w = v0) -> forall a b v, asks q b a = true -> eval_expr ge e le m a v ->
  zero_value v = negb b -> zero_value v0 = true.
Proof.
  intros * Q.
  assert (BASE: forall a b v, (if expr_eq a q then negb b else false) = true -> eval_expr ge e le m a v -> zero_value v = negb b -> zero_value v0 = true).
  { intros * T EV Z. destruct (expr_eq a q); [ | discriminate T]. subst a. rewrite <- (Q _ EV). congruence. }
  induction a; intros r v T EV Z; cbn [asks] in T; apply orb_true_iff in T; destruct T as [T | T]; try (eapply BASE; eauto; fail); try discriminate T.
- destruct u; try discriminate T. apply andb_true_iff in T. destruct T as [T0 T].
  inv EV; [ | match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
  match goal with X: sem_unary_operation _ _ _ _ = _ |- _ => simpl in X; unfold sem_notbool in X; destruct (bool_val v1 (typeof a) m) as [y | ] eqn:BV; inv X end.
  apply (bool_zero _ _ _ _ T0) in BV. rewrite zero_of_bool, negb_involutive in Z. eapply IHa; [exact T | eassumption | ]. rewrite BV, Z. auto.
- assert (OP: forall eq: bool, with_zero a1 a2 && asks q (if eq then negb r else r) a1 || with_zero a2 a1 && asks q (if eq then negb r else r) a2 = true ->
     b = (if eq then Oeq else One) -> zero_value v0 = true).
  { intros eq T' ->.
    assert (X: exists v1 v2, eval_expr ge e le m a1 v1 /\ eval_expr ge e le m a2 v2 /\
       (sem_binary_operation ge (if eq then Oeq else One) v1 (typeof a1) v2 (typeof a2) m = Some v
        \/ sem_binary_operation ge (if eq then Oeq else One) v1 (typeof a1) v2 (typeof a2) m = None /\ any_answer (if eq then Oeq else One) (typeof a1) (typeof a2) v1 v2 v)).
    { inv EV; [ | match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end | ]; do 2 eexists; split; [eassumption | split; [eassumption | auto] | eassumption | split; [eassumption | auto]]. }
    destruct X as (v1 & v2 & E1 & E2 & X). apply orb_true_iff in T'. destruct T' as [T' | T']; apply andb_true_iff in T'; destruct T' as [W T'];
    pose proof (proj1 (proj1 (andb_true_iff _ _) W)) as N.
    - apply equal_zero in X; [ | | eauto | eapply null_kinds; eauto].
      2: { intros a3 a4 T3 T4 N4. unfold with_zero in *. rewrite N in W. rewrite T3, T4, N4. exact W. }
      eapply IHa1; [exact T' | exact E1 | ]. destruct eq; [rewrite <- Z, X, negb_involutive; reflexivity | congruence].
    - apply zero_equal in X; [ | | eauto | eapply null_kinds; eauto].
      2: { intros a3 a4 T3 T4 N4. unfold with_zero in *. rewrite N in W. rewrite T3, T4, N4. exact W. }
      eapply IHa2; [exact T' | exact E2 | ]. destruct eq; [rewrite <- Z, X, negb_involutive; reflexivity | congruence]. }
  destruct b; try discriminate T; [apply (OP true) | apply (OP false)]; auto.
- apply andb_true_iff in T. destruct T as [T0 T]. inv EV; [ | match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
  eapply IHa; [exact T | eassumption | ]. erewrite <- cast_zero; eauto.
Qed.

(** So the new loop is not reached. *)

Lemma noted_run: forall B F f k e le m a v b s, holds F e le m -> eval_expr ge e le m a v -> bool_val v (typeof a) m = Some b ->
  star loose_step tge (State f (noted B F b a s) k e le m) E0 (State f s k e le m).
Proof.
  intros * H EV BV. destruct F as [ | | q t ty]; try apply star_refl. unfold noted. destruct (_ && _) eqn:C; [ | apply star_refl].
  rewrite !andb_true_iff in C. destruct C as [[T A] _]. destruct H as (PT & v0 & LT & W & Q).
  pose proof (asks_right _ _ _ _ _ Q _ _ _ A EV (bool_zero _ _ _ _ T BV)) as Z.
  assert (v0 = Vlong Int64.zero) by (destruct v0; try contradiction W; try discriminate Z; simpl in Z; apply Int64.same_if_eq in Z; subst; auto). subst v0.
  assert (ONE: loose_step tge (State f (holds_pointer (Etempvar t ty)) (Kseq s k) e le m) E0 (State f Sskip (Kseq s k) e le m)).
  { apply step2_loose. eapply step_ifthenelse with (b := false); [constructor; exact LT | ]. destruct ty; try discriminate PT. reflexivity. }
  eapply star_left; [apply step2_loose; constructor | | reflexivity].
  eapply star_left; [exact ONE | | reflexivity]. apply star_one, step2_loose. constructor.
Qed.

(** *** Statements

  [code F s s' G]: [s'] is written for [s] where [F] is known, and [G] is known after it. *)

Inductive code (B: expr -> bool) : known -> statement -> statement -> known -> Prop :=
  | code_echo: forall F s, code B F s (echo B F s) (then_known F s)
  | code_case: forall s sl, code B Nothing (Ssequence s (seq_of_labeled_statement sl)) (Ssequence (echo B Nothing s) (seq_of_labeled_statement (echo_cases B sl))) Nothing.

(** [G] says less than [F]. *)

Definition less (G F: known) : Prop := F = Never \/ G = Nothing \/ G = F.

Lemma less_same: forall F, less F F.
Proof. unfold less; auto. Qed.

Lemma less_trans: forall F G H, less F G -> less G H -> less F H.
Proof. unfold less. intros * [-> | [-> | ->]] [-> | [X | X]]; subst; auto; try discriminate. Qed.

Lemma less_holds: forall F G e le m, less G F -> holds F e le m -> holds G e le m.
Proof. intros * [-> | [-> | ->]] H; auto; [contradiction | exact Logic.I]. Qed.

Lemma less_either: forall F G, less (either F G) F /\ less (either F G) G.
Proof.
  intros. unfold either. destruct F; destruct G; try (split; unfold less; auto; fail);
  destruct (known_eq _ _) as [E | ]; try (split; unfold less; auto; fail); try discriminate E; inv E; split; unfold less; auto.
Qed.

Lemma codes_seq: forall B sl, code B Nothing (seq_of_labeled_statement sl) (seq_of_labeled_statement (echo_cases B sl)) Nothing.
Proof. destruct sl; [exact (code_echo B Nothing Sskip) | apply code_case]. Qed.

Lemma cases_select: forall B n sl, select_switch n (echo_cases B sl) = echo_cases B (select_switch n sl).
Proof.
  intros.
  assert (D: forall sl, select_switch_default (echo_cases B sl) = echo_cases B (select_switch_default sl)).
  { induction sl0 as [ | [c | ] s sl0 IH]; simpl; auto. }
  assert (Q: forall sl, select_switch_case n (echo_cases B sl) = option_map (echo_cases B) (select_switch_case n sl)).
  { induction sl0 as [ | [c | ] s sl0 IH]; simpl; auto. destruct (zeq c n); auto. }
  unfold select_switch. rewrite Q, D. destruct (select_switch_case n sl); reflexivity.
Qed.

(** [after F k k']: [k'] is written for [k], which goes on where [F] is known. *)

Inductive after : (expr -> bool) -> known -> cont -> cont -> Prop :=
  | after_stop: forall B F, after B F Kstop Kstop
  | after_call: forall B F o f e le k k', after (put_back (fn_body f)) Nothing k k' -> after B F (Kcall o f e le k) (Kcall o (new f) e le k')
  | after_seq: forall B F G H s k s' k', less G F -> code B G s s' H -> after B H k k' -> after B F (Kseq s k) (Kseq s' k')
  | after_loop1: forall B F s1 s2 k k', after B Nothing k k' -> after B F (Kloop1 s1 s2 k) (Kloop1 (echo B Nothing s1) (echo B Nothing s2) k')
  | after_loop2: forall B F s1 s2 k k', after B Nothing k k' -> after B F (Kloop2 s1 s2 k) (Kloop2 (echo B Nothing s1) (echo B Nothing s2) k')
  | after_switch: forall B F k k', after B Nothing k k' -> after B F (Kswitch k) (Kswitch k').

Lemma after_more: forall B F G k k', after B F k k' -> less F G -> after B G k k'.
Proof. intros * A L. inv A; try (constructor; auto; fail). eapply after_seq; [eapply less_trans; eassumption | eassumption | assumption]. Qed.

Lemma after_never: forall B F k k', after B F k k' -> after B Never k k'.
Proof. intros. eapply after_more; eauto. left; auto. Qed.

Lemma calls_after: forall B F k k', after B F k k' -> forall C G, after C G (call_cont k) (call_cont k').
Proof. induction 1; intros; simpl; auto; constructor; auto. Qed.

Lemma noted_label: forall l B F b a s k, find_label l (noted B F b a s) k = find_label l s k.
Proof. intros. destruct F; auto. simpl. destruct (_ && _); reflexivity. Qed.

Lemma echo_label_at: forall B l s F k k', after B (then_known F s) k k' ->
  match find_label l s k with
  | Some (s1, k1) => exists k1', find_label l (echo B F s) k' = Some (echo B Nothing s1, k1') /\ after B (then_known Nothing s1) k1 k1'
  | None => find_label l (echo B F s) k' = None end
with cases_label_at: forall B l sl k k', after B Nothing k k' ->
  match find_label_ls l sl k with
  | Some (s1, k1) => exists k1', find_label_ls l (echo_cases B sl) k' = Some (echo B Nothing s1, k1') /\ after B (then_known Nothing s1) k1 k1'
  | None => find_label_ls l (echo_cases B sl) k' = None end.
Proof.
- intros B l.
  assert (SEQ: forall s1 s2 F1 F2 k1 k1' k2 k2',
     (forall F k k', after B (then_known F s1) k k' -> match find_label l s1 k with Some (s0, k0) => exists kx, find_label l (echo B F s1) k' = Some (echo B Nothing s0, kx) /\ after B (then_known Nothing s0) k0 kx | None => find_label l (echo B F s1) k' = None end) ->
     (forall F k k', after B (then_known F s2) k k' -> match find_label l s2 k with Some (s0, k0) => exists kx, find_label l (echo B F s2) k' = Some (echo B Nothing s0, kx) /\ after B (then_known Nothing s0) k0 kx | None => find_label l (echo B F s2) k' = None end) ->
     after B (then_known F1 s1) k1 k1' -> after B (then_known F2 s2) k2 k2' ->
     match match find_label l s1 k1 with Some sk => Some sk | None => find_label l s2 k2 end with
     | Some (s0, k0) => exists kx, match find_label l (echo B F1 s1) k1' with Some sk => Some sk | None => find_label l (echo B F2 s2) k2' end = Some (echo B Nothing s0, kx) /\ after B (then_known Nothing s0) k0 kx
     | None => match find_label l (echo B F1 s1) k1' with Some sk => Some sk | None => find_label l (echo B F2 s2) k2' end = None end).
  { intros * H1 H2 A1 A2. specialize (H1 _ _ _ A1). specialize (H2 _ _ _ A2). destruct (find_label l s1 k1) as [[] | ].
    - destruct H1 as (x & -> & Z). eauto.
    - rewrite H1. exact H2. }
  induction s; intros F k k' A; cbn [echo then_known] in *; cbn [find_label]; auto.
  + apply SEQ; auto. eapply after_seq; [apply less_same | apply code_echo | exact A].
  + rewrite !noted_label. destruct (less_either (then_known F s1) (then_known F s2)). apply SEQ; auto; eapply after_more; eauto.
  + apply SEQ; auto; constructor; auto.
  + apply cases_label_at. constructor. auto.
  + destruct (ident_eq l l0); [ | apply IHs; eapply after_more; [exact A | right; left; reflexivity]].
    eexists. split; [reflexivity | ]. eapply after_more; [exact A | right; left; reflexivity].
- intros B l. induction sl; intros k k' A; cbn [echo_cases find_label_ls]; auto.
  pose proof (echo_label_at B l s Nothing (Kseq (seq_of_labeled_statement sl) k) (Kseq (seq_of_labeled_statement (echo_cases B sl)) k')
    (after_seq _ _ Nothing Nothing _ _ _ _ (or_intror (or_introl eq_refl)) (codes_seq B sl) A)) as Y.
  destruct (find_label l s (Kseq _ k)) as [[] | ].
  + destruct Y as (x & -> & Z). eauto.
  + rewrite Y. apply IHsl; auto.
Qed.

Inductive related : state -> state -> Prop :=
  | rel_at: forall f s s0 k k' e le m F G, holds F e le m -> code (put_back (fn_body f)) F s s0 G -> after (put_back (fn_body f)) G k k' -> related (State f s k e le m) (State (new f) s0 k' e le m)
  | rel_call: forall fd args k k' m, (forall B G, after B G k k') -> related (Callstate fd args k m) (Callstate (fdef fd) args k' m)
  | rel_return: forall v k k' m, (forall B G, after B G k k') -> related (Returnstate v k m) (Returnstate v k' m).

Lemma find_same: forall vf fd, Genv.find_funct ge vf = Some fd -> Genv.find_funct tge vf = Some (fdef fd).
Proof. intros * F. exact (Genv.find_funct_transf progmatch _ F). Qed.

(** *** Steps *)

Lemma at_echo: forall f s k k' e le m F, holds F e le m -> after (put_back (fn_body f)) (then_known F s) k k' -> related (State f s k e le m) (State (new f) (echo (put_back (fn_body f)) F s) k' e le m).
Proof. intros. eapply rel_at; [eassumption | apply code_echo | assumption]. Qed.

(** Where nothing is known about the statement [s], which has no parts. *)

Lemma at_skip: forall f k k' e le m, after (put_back (fn_body f)) Nothing k k' -> related (State f Sskip k e le m) (State (new f) Sskip k' e le m).
Proof. intros. exact (at_echo f Sskip k k' e le m Nothing Logic.I H). Qed.

Lemma at_step: forall f s s0 k k' e le m t s' F G, loose_step ge (State f s k e le m) t s' ->
  holds F e le m -> code (put_back (fn_body f)) F s s0 G -> after (put_back (fn_body f)) G k k' ->
  exists t' q, star loose_step tge (State (new f) s0 k' e le m) t' q /\ related s' q.
Proof.
  intros * H HO CO AF.
  inversion H as [? ? s1 ? ? ? ? ? ? R FS | | ]; subst.
  inversion FS as [? ? ? ? ? ? ? ? tyargs tyres cconv more vf vl fd CF EF EA FF TF MO | ? ? ? NC ST]; subst.
- apply reads_in_shape in R. destruct R as (a0 & al0 & -> & R1 & R2). inv CO.
  exists E0, (Callstate (fdef fd) (received fd tyargs vl) (Kcall optid (new f) e le k') m). split.
  + apply star_one. eapply loose_state; [apply in_call; [apply reads_to; eauto | apply reads_list_to; eauto] | ].
    rewrite <- (same_received fd). eapply full_call with (vf := vf) (more := more); eauto using find_same; [apply same_eval; auto | apply same_evals; auto | rewrite same_type; auto].
  + apply rel_call. intros. constructor. exact AF.
- assert (ONE: forall s3 q, reads_in ge e le m s0 s3 -> calling (State (new f) s3 k' e le m) = false -> step2 tge (State (new f) s3 k' e le m) t q -> related s' q ->
    exists t' q, star loose_step tge (State (new f) s0 k' e le m) t' q /\ related s' q).
  { intros s3 q X Y Z W. exists t, q. split; auto. apply star_one. eapply loose_state; [apply reads_in_to; exact X | apply full_other; assumption]. }
  assert (GO: forall q, step2 tge (State (new f) s0 k' e le m) t q -> related s' q -> exists t' q, star loose_step tge (State (new f) s0 k' e le m) t' q /\ related s' q).
  { intros q X Y. exists t, q. split; auto. apply star_one, step2_loose; auto. }
  unfold step2 in ST. inv ST; try discriminate NC;
  apply reads_in_shape in R; cbn beta iota in R.
  + destruct R as (a3 & a4 & -> & R1 & R2). inv CO. eapply ONE; [apply in_assign; eassumption | reflexivity | | ].
    * eapply step_assign; [apply same_eval; eassumption | apply same_eval; eassumption | eassumption | apply same_assign; eassumption].
    * rewrite (reads_type _ _ _ _ _ _ R1), ?(reads_type _ _ _ _ _ _ R2) in *.
      apply (at_echo f Sskip k k' e le _ (stores a3 a4)); [ | exact AF].
      eapply stores_holds; [eapply (proj2 (reads_eval _ _ _ _ _ _ R1)); eassumption | eapply (proj1 (reads_eval _ _ _ _ _ _ R2)); eassumption | eassumption | eassumption].
  + destruct R as (a3 & -> & R1). inv CO. eapply ONE; [apply in_set; eassumption | reflexivity | apply step_set; apply same_eval; eassumption | ].
    apply at_skip. exact AF.
  + destruct R as (al3 & -> & R1). inv CO. eapply ONE; [apply in_builtin; eassumption | reflexivity | | ].
    * eapply step_builtin; [apply same_evals; eassumption | ]. eapply external_call_symbols_preserved; [exact (Genv.senv_transf progmatch) | eassumption].
    * apply at_skip. exact AF.
  + subst s. inv CO.
    * eapply GO; [constructor | ]. apply at_echo; [exact HO | ]. eapply after_seq; [apply less_same | apply code_echo | exact AF].
    * eapply GO; [constructor | ]. apply at_echo; [exact HO | ]. eapply after_seq; [right; left; reflexivity | apply codes_seq | exact AF].
  + subst s. inv CO. cbn [then_known] in AF. inv AF. eapply GO; [constructor | ]. eapply rel_at; [eapply less_holds; eauto | eassumption | assumption].
  + subst s. inv CO. inv AF. eapply GO; [constructor | ]. apply (at_echo f Scontinue _ _ e le m Nothing Logic.I). eapply after_never; eauto.
  + subst s. inv CO. inv AF. eapply GO; [constructor | ]. apply (at_echo f Sbreak _ _ e le m Nothing Logic.I). eapply after_never; eauto.
  + destruct R as (a3 & -> & R1). inv CO. pose proof (reads_type _ _ _ _ _ _ R1) as T. pose proof (proj1 (reads_eval _ _ _ _ _ _ R1) _ ltac:(eassumption)) as EV.
    match goal with X: bool_val _ _ _ = Some _ |- _ => pose proof X as BV; rewrite T in BV end.
    destruct (less_either (then_known F s2) (then_known F s3)) as [L1 L2]. cbn [then_known] in AF.
    exists (E0 ** E0). eexists. split.
    * eapply star_left; [ | | reflexivity].
      { eapply loose_state; [apply reads_in_to; apply in_if; eassumption | ]. apply full_other; [reflexivity | ]. eapply step_ifthenelse; [apply same_eval; eassumption | eassumption]. }
      instantiate (1 := State (new f) (echo (put_back (fn_body f)) F (if b then s2 else s3)) k' e le m). destruct b; eapply noted_run; eassumption.
    * apply at_echo; [exact HO | ]. destruct b; eapply after_more; eauto.
  + subst s. inv CO. eapply GO; [constructor | ]. apply (at_echo f s2 _ _ e le m Nothing Logic.I). constructor. exact AF.
  + match goal with X: _ \/ _ |- _ => rename X into OR end.
    assert (s1 = s) by (destruct OR; subst; auto). subst s1.
    assert (s0 = s) by (destruct OR; subst; inv CO; auto). subst s0.
    assert (AF': after (put_back (fn_body f)) Never (Kloop1 s2 s3 k0) k') by (eapply after_never; exact AF). clear AF. inv AF'. eapply GO; [apply step_skip_or_continue_loop1; auto | ].
    apply (at_echo f s3 _ _ e le m Nothing Logic.I). constructor. assumption.
  + subst s. inv CO. inv AF. eapply GO; [apply step_break_loop1 | ]. apply at_skip. assumption.
  + subst s. inv CO. inv AF. eapply GO; [apply step_skip_loop2 | ]. apply (at_echo f (Sloop s2 s3) _ _ e le m Nothing Logic.I). assumption.
  + subst s. inv CO. inv AF. eapply GO; [apply step_break_loop2 | ]. apply at_skip. assumption.
  + subst s. inv CO. eapply GO; [apply step_return_0; eassumption | ]. apply rel_return. intros. eapply calls_after; eauto.
  + destruct R as (a3 & -> & R1). inv CO. eapply ONE; [apply in_return; eassumption | reflexivity | eapply step_return_1; [apply same_eval; eassumption | eassumption | eassumption] | ].
    apply rel_return. intros. eapply calls_after; eauto.
  + subst s. inv CO.
    assert (C: (forall C G0, after C G0 k k') /\ is_call_cont k') by (inv AF; try contradiction; split; try exact Logic.I; intros; constructor; auto).
    destruct C. eapply GO; [apply step_skip_call; eassumption | ]. apply rel_return. assumption.
  + destruct R as (a3 & -> & R1). inv CO.
    eapply ONE; [apply in_switch; eassumption | reflexivity | eapply step_switch; [apply same_eval; eassumption | eassumption] | ].
    change (related (State f (seq_of_labeled_statement (select_switch n sl)) (Kswitch k) e le m) (State (new f) (seq_of_labeled_statement (select_switch n (echo_cases (put_back (fn_body f)) sl))) (Kswitch k') e le m)).
    rewrite cases_select. eapply rel_at; [exact (Logic.I: holds Nothing e le m) | apply codes_seq | apply after_switch; exact AF].
  + match goal with X: _ \/ _ |- _ => rename X into OR end.
    assert (s1 = s) by (destruct OR; subst; auto). subst s1.
    assert (s0 = s) by (destruct OR; subst; inv CO; auto). subst s0.
    assert (AF': after (put_back (fn_body f)) Never (Kswitch k0) k') by (eapply after_never; exact AF). clear AF. inv AF'. eapply GO; [apply step_skip_break_switch; auto | ]. apply at_skip. assumption.
  + subst s. inv CO. inv AF. eapply GO; [apply step_continue_switch | ]. apply (at_echo f Scontinue _ _ e le m Nothing Logic.I). eapply after_never; eauto.
  + subst s. inv CO. eapply GO; [constructor | ]. apply (at_echo f _ _ _ e le m Nothing Logic.I). eapply after_more; [exact AF | right; left; reflexivity].
  + subst s. inv CO.
    match goal with X: find_label ?l (fn_body f) (call_cont k) = _ |- _ =>
      pose proof (echo_label_at (put_back (fn_body f)) l (fn_body f) Nothing _ _ (calls_after _ _ _ _ AF _ _)) as Z; rewrite X in Z; destruct Z as (k1' & Z1 & Z2) end.
    eapply GO; [apply step_goto; exact Z1 | apply (at_echo f _ _ _ e le m Nothing Logic.I); exact Z2].
Qed.

Lemma step_related: forall s t s', loose_step ge s t s' -> forall q, related s q ->
  exists t' q', star loose_step tge q t' q' /\ related s' q'.
Proof.
  intros * H q R. inv R.
- eapply at_step; eauto.
- inversion H as [ | ? ? ? ? ? ? ST | ]; subst. unfold step2 in ST. inv ST.
  + do 2 eexists. split; [apply star_one, step2_loose; apply step_internal_function; eapply entry_same; eassumption | ].
    apply (at_echo f (fn_body f) _ _ e le _ Nothing Logic.I).
    match goal with X: forall B G, after B G k k' |- _ => apply X end.
  + do 2 eexists. split; [apply star_one, step2_loose; apply step_external_function; eapply external_call_symbols_preserved; [exact (Genv.senv_transf progmatch) | eassumption] | ].
    constructor. auto.
- inversion H as [ | | ? ? ? ? ? ST]; subst. unfold step2 in ST. inv ST.
  match goal with X: forall B G, after B G _ _ |- _ => specialize (X (fun _ => false) Nothing); inv X end.
  do 2 eexists. split; [apply star_one, step2_loose; constructor | ]. apply at_skip. assumption.
Qed.

Lemma star_related: forall s t s', star loose_step ge s t s' -> forall q, related s q ->
  exists t' q', star loose_step tge q t' q' /\ related s' q'.
Proof.
  induction 1; intros q R; [exists E0, q; split; [constructor | auto] | ].
  destruct (step_related _ _ _ H _ R) as (t1' & q1 & S1 & R1). destruct (IHstar _ R1) as (t2' & q2 & S2 & R2).
  exists (t1' ** t2'), q2. split; auto. eapply star_trans; eauto.
Qed.

(** *** The same state

  The memory and the variables are the same, and so is the next thing to do. *)

Definition begins (s s': statement) : Prop :=
  match s with
  | Sassign _ _ | Sset _ _ | Scall _ _ _ | Sbuiltin _ _ _ _ | Sreturn _ => s' = s
  | Sifthenelse a _ _ => exists s1 s2, s' = Sifthenelse a s1 s2
  | Sswitch a _ => exists sl, s' = Sswitch a sl
  | _ => True
  end.

Inductive like : state -> state -> Prop :=
  | like_state: forall f f' s s' k k' e le m, begins s s' -> like (State f s k e le m) (State f' s' k' e le m)
  | like_call: forall fd args k k' m, like (Callstate fd args k m) (Callstate (fdef fd) args k' m)
  | like_return: forall v k k' m, (k = Kstop -> k' = Kstop) -> like (Returnstate v k m) (Returnstate v k' m).

Lemma related_like: forall s q, related s q -> like s q.
Proof.
  intros * R. inv R; constructor.
- match goal with X: code _ _ _ _ _ |- _ => inv X end; [destruct s0; simpl; eauto | exact Logic.I].
- intros ->. match goal with X: forall B G, after B G _ _ |- _ => specialize (X (fun _ => false) Nothing); inv X end. reflexivity.
Qed.

(** Each run of the program is one of the new one. *)

Theorem echoed_covers: forall s0 t s, initial_state p s0 -> star loose_step ge s0 t s ->
  exists q0, initial_state (echoed p) q0 /\ exists t' q, star loose_step tge q0 t' q /\ like s q.
Proof.
  intros * I R. inv I. exists (Callstate (fdef f) nil Kstop m0). split.
- apply initial_state_intro with (b := b).
  + exact (Genv.init_mem_transf progmatch H).
  + change (Genv.find_symbol tge (prog_main p) = Some b). rewrite same_symbols. exact H0.
  + exact (Genv.find_funct_ptr_transf progmatch _ H1).
  + rewrite same_type. exact H2.
- destruct (star_related _ _ _ R (Callstate (fdef f) nil Kstop m0)) as (t' & q & S1 & R1); [constructor; intros; constructor | ].
  exists t', q. split; auto. apply related_like; auto.
Qed.

End ECHOED.
