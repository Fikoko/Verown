(** * [switch] as a chain of [if]s

  [Outcomes] follows what an [if] says about a later one. This pass gives it something to follow for a [switch], too:

<<
    switch (state) {                       if (state == 1) p = malloc(10);
      case 1: p = malloc(10); break;       else if (state == 2) { f(); g(); }
      case 2: f();               becomes   else g();
      default: g();
    }                                      if (state == 1) free(p);
    if (state == 1) free(p);
>>

  If a case goes on with the next one, the code of the next one is written twice. [lower] leaves out each [break]: what comes after it is only written on the ways that get there.

  This is only done if it can help: if a condition elsewhere in the function is about the same variables, or about one that is set in the [switch], or if the function sets the variable of the [switch] to a number. Nothing depends on this guess.

  The theorem [chained_covers] says that each run of the program is one of the new one, with the same memory and variables. *)

From compcert Require Import Coqlib Maps AST Integers Values Memory Globalenvs Events.
From compcert Require Import Smallstep Linking Ctypes Cop Clight.
From Verown Require Import Loose Bodies Plain Once Conditions Outcomes.
From Verown Require Fields.
Local Open Scope list_scope.

(** ** The rewriting *)

(** Whether [s] has a [break] that ends what is around it. *)

Fixpoint breaks (s: statement) : bool :=
  match s with
  | Sbreak => true
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 => breaks s1 || breaks s2
  | Slabel _ s => breaks s
  | _ => false
  end.

(** Whether nothing comes after [s]. *)

Fixpoint stops (s: statement) : bool :=
  match s with
  | Sbreak | Scontinue | Sreturn _ => true
  | Ssequence s1 s2 => stops s1 || stops s2
  | Sifthenelse _ s1 s2 => stops s1 && stops s2
  | _ => false
  end.

(** [a == z], for a label [z]. *)

Definition is_label (ty: type) (z: Z) : bool :=
  match ty with
  | Tint _ _ _ => (0 <=? z) && (z <=? Int.max_unsigned)
  | Tlong _ _ => (0 <=? z) && (z <=? Int64.max_unsigned)
  | _ => false
  end.

Definition an_int : type := Tint I32 Signed noattr.

Definition label (ty: type) (z: Z) : expr :=
  match ty with Tlong _ _ => Econst_long (Int64.repr z) (Tlong Signed noattr) | _ => Econst_int (Int.repr z) an_int end.

Definition test (a: expr) (z: Z) : expr := Ebinop Oeq a (label (typeof a) z) an_int.

(** Whether there is a [case]. If there is only a [default], a chain would not read the variables of the [switch]. *)

Fixpoint has_case (sl: labeled_statements) : bool :=
  match sl with LSnil => false | LScons (Some _) _ _ => true | LScons None _ sl => has_case sl end.

Definition atom (s: statement) : bool :=
  match s with Ssequence _ _ | Sifthenelse _ _ _ | Sloop _ _ | Sswitch _ _ | Slabel _ _ | Sgoto _ => false | _ => true end.

Section CHAIN.

(** Which ones are rewritten. *)

Variable wanted: expr -> labeled_statements -> bool.

Definition map2 {A B C} (f: A -> B -> C) (a: option A) (b: option B) : option C :=
  match a, b with Some a, Some b => Some (f a b) | _, _ => None end.

(** [chain n s] is [s] with the [switch]es rewritten. [lower n d l] are the statements [l] of a [switch], up to its end, without a [break]. Code is written
  twice for at most [d] conditions in a row. *)

Fixpoint chain (n: nat) (s: statement) : option statement :=
  match n with
  | O => None
  | S n =>
      match s with
      | Ssequence s1 s2 => map2 Ssequence (chain n s1) (chain n s2)
      | Sifthenelse a s1 s2 => map2 (Sifthenelse a) (chain n s1) (chain n s2)
      | Sloop s1 s2 => map2 Sloop (chain n s1) (chain n s2)
      | Sswitch a sl =>
          match (if wanted a sl && has_case sl then select n a sl sl else None) with
          | Some s' => if weight s' <=? 200 + 4 * weight_cases sl then Some s' else option_map (Sswitch a) (chain_cases n sl)
          | None => option_map (Sswitch a) (chain_cases n sl)
          end
      | _ => if atom s then Some s else None
      end
  end
with chain_cases (n: nat) (sl: labeled_statements) : option labeled_statements :=
  match n with
  | O => None
  | S n => match sl with LSnil => Some LSnil | LScons c s sl => map2 (LScons c) (chain n s) (chain_cases n sl) end
  end
with lower (n d: nat) (l: list statement) : option statement :=
  match n with
  | O => None
  | S n =>
      match l with
      | nil => Some Sskip
      | Sskip :: l => lower n d l
      | Ssequence s1 s2 :: l => lower n d (s1 :: s2 :: l)
      | Sbreak :: _ => Some Sskip
      | Scontinue :: _ => Some Scontinue
      | Sreturn o :: _ => Some (Sreturn o)
      | s :: l =>
          if breaks s || stops s then
            match s with
            | Sifthenelse a s1 s2 =>
                match (if stops s1 || stops s2 then Some d else match d with O => None | S d => Some d end) with
                | Some d => map2 (Sifthenelse a) (lower n d (s1 :: l)) (lower n d (s2 :: l))
                | None => None end
            | _ => None
            end
          else map2 Ssequence (chain n s) (lower n d l)
      end
  end

(** The cases [sl] of [all]. *)

with select (n: nat) (a: expr) (all sl: labeled_statements) : option statement :=
  match n with
  | O => None
  | S n =>
      match sl with
      | LSnil => lower n 8%nat (seq_of_labeled_statement (select_switch_default all) :: nil)
      | LScons None _ sl => select n a all sl
      | LScons (Some z) _ sl' =>
          if is_label (typeof a) z then map2 (Sifthenelse (test a z)) (lower n 8%nat (seq_of_labeled_statement sl :: nil)) (select n a all sl') else None
      end
  end.

End CHAIN.

(** *** Where it can help *)

Fixpoint names_of (a: expr) : list ident :=
  match a with
  | Evar x _ | Etempvar x _ => x :: nil
  | Ederef a _ | Eaddrof a _ | Eunop _ a _ | Ecast a _ | Efield a _ _ => names_of a
  | Ebinop _ a b _ => names_of a ++ names_of b
  | _ => nil
  end.

(** [t = a == 1], as in [a == 1 && b]. *)

Fixpoint asks (a: expr) : bool :=
  match a with
  | Ebinop op _ _ _ => comparing op
  | Eunop Onotbool _ _ => true
  | Ecast a _ => asks a
  | _ => false
  end.

Fixpoint conditions (s: statement) : list expr :=
  match s with
  | Ssequence s1 s2 | Sloop s1 s2 => conditions s1 ++ conditions s2
  | Sset _ a => if asks a then a :: nil else nil
  | Sifthenelse a s1 s2 => a :: conditions s1 ++ conditions s2
  | Sswitch a sl => a :: conditions_in sl
  | Slabel _ s => conditions s
  | _ => nil
  end
with conditions_in (sl: labeled_statements) : list expr :=
  match sl with LSnil => nil | LScons _ s sl => conditions s ++ conditions_in sl end.

Definition about_one (l: list ident) (a: expr) : bool := existsb (fun x => listed x l) (names_of a).

(** The condition of the [switch] itself is in [l], too. *)

Definition helps (told: list ident) (l: list expr) (a: expr) (sl: labeled_statements) : bool :=
  Nat.leb 2 (length (filter (about_one (names_of a)) l)) || existsb (about_one (set_cases sl)) l || about_one told a.

(** The variables that are set to a number, as in [t = 2; switch (t)], or to something that a condition is about, as in [t = s->kind; switch (t)]. *)

Definition is_told (l: list expr) (a: expr) : bool :=
  match literal_of a, a with
  | Some _, _ => true
  | None, Etempvar x _ => existsb (about_one (x :: nil)) l
  | None, _ => existsb (fun c => Fields.among a (Fields.read_by c)) l end.

Fixpoint told (l: list expr) (s: statement) : list ident :=
  match s with
  | Sset x a => if is_told l a then x :: nil else nil
  | Ssequence s1 s2 | Sloop s1 s2 | Sifthenelse _ s1 s2 => told l s1 ++ told l s2
  | Sswitch _ sl => told_in l sl
  | Slabel _ s => told l s
  | _ => nil
  end
with told_in (l: list expr) (sl: labeled_statements) : list ident :=
  match sl with LSnil => nil | LScons _ s sl => told l s ++ told_in l sl end.

Definition chain_function (f: function) : function :=
  let l := conditions (fn_body f) in match chain (helps (told l (fn_body f)) l) (4 * size (fn_body f) + 8) (fn_body f) with
  | Some s => {| fn_return := fn_return f; fn_callconv := fn_callconv f; fn_params := fn_params f; fn_vars := fn_vars f; fn_temps := fn_temps f; fn_body := s |}
  | None => f
  end.

Definition chain_fundef (fd: fundef) : fundef := match fd with Internal f => Internal (chain_function f) | _ => fd end.

Definition chained (p: program) : program :=
  {| prog_defs := map (transform_program_globdef chain_fundef) (prog_defs p);
     prog_public := prog_public p; prog_main := prog_main p; prog_types := prog_types p;
     prog_comp_env := prog_comp_env p; prog_comp_env_eq := prog_comp_env_eq p |}.

(** ** What is the same

  [code s s']: [s'] is [s] with some of its [switch]es rewritten. [ends l s']: [s'] does what the statements [l] do in a [switch], up to its end. *)

Inductive code : statement -> statement -> Prop :=
  | code_atom: forall s, atom s = true -> code s s
  | code_seq: forall s1 s2 s1' s2', code s1 s1' -> code s2 s2' -> code (Ssequence s1 s2) (Ssequence s1' s2')
  | code_if: forall a s1 s2 s1' s2', code s1 s1' -> code s2 s2' -> code (Sifthenelse a s1 s2) (Sifthenelse a s1' s2')
  | code_loop: forall s1 s2 s1' s2', code s1 s1' -> code s2 s2' -> code (Sloop s1 s2) (Sloop s1' s2')
  | code_switch: forall a sl sl', codes sl sl' -> code (Sswitch a sl) (Sswitch a sl')
  | code_chain: forall a sl s', has_case sl = true -> links a sl sl s' -> code (Sswitch a sl) s'
with codes : labeled_statements -> labeled_statements -> Prop :=
  | codes_nil: codes LSnil LSnil
  | codes_cons: forall c s sl s' sl', code s s' -> codes sl sl' -> codes (LScons c s sl) (LScons c s' sl')
with ends : list statement -> statement -> Prop :=
  | ends_nil: ends nil Sskip
  | ends_skip: forall l s', ends l s' -> ends (Sskip :: l) s'
  | ends_seq: forall s1 s2 l s', ends (s1 :: s2 :: l) s' -> ends (Ssequence s1 s2 :: l) s'
  | ends_break: forall l, ends (Sbreak :: l) Sskip
  | ends_continue: forall l, ends (Scontinue :: l) Scontinue
  | ends_return: forall o l, ends (Sreturn o :: l) (Sreturn o)
  | ends_if: forall a s1 s2 l s1' s2', ends (s1 :: l) s1' -> ends (s2 :: l) s2' -> ends (Sifthenelse a s1 s2 :: l) (Sifthenelse a s1' s2')
  | ends_one: forall s l s1' s2', breaks s = false -> code s s1' -> ends l s2' -> ends (s :: l) (Ssequence s1' s2')
with links : expr -> labeled_statements -> labeled_statements -> statement -> Prop :=
  | links_nil: forall a all s', ends (seq_of_labeled_statement (select_switch_default all) :: nil) s' -> links a all LSnil s'
  | links_default: forall a all s sl s', links a all sl s' -> links a all (LScons None s sl) s'
  | links_case: forall a all z s sl s1' s2', is_label (typeof a) z = true -> ends (seq_of_labeled_statement (LScons (Some z) s sl) :: nil) s1' ->
      links a all sl s2' -> links a all (LScons (Some z) s sl) (Sifthenelse (test a z) s1' s2').

Lemma map2_some: forall A B C (f: A -> B -> C) a b c, map2 f a b = Some c -> exists x y, a = Some x /\ b = Some y /\ c = f x y.
Proof. unfold map2. intros. destruct a, b; try discriminate. inv H. eauto. Qed.

Lemma chain_right: forall wanted n,
  (forall s s', chain wanted n s = Some s' -> code s s')
  /\ (forall sl sl', chain_cases wanted n sl = Some sl' -> codes sl sl')
  /\ (forall d l s', lower wanted n d l = Some s' -> ends l s')
  /\ (forall a all sl s', select wanted n a all sl = Some s' -> links a all sl s').
Proof.
  intros wanted. induction n as [ | n (IH1 & IH2 & IH3 & IH4)]; [repeat split; intros; discriminate | ].
  assert (ONE: forall d s l s', breaks s = false -> map2 Ssequence (chain wanted n s) (lower wanted n d l) = Some s' -> ends (s :: l) s').
  { intros * B M. apply map2_some in M. destruct M as (x & y & X & Y & ->). apply ends_one; eauto. }
  repeat split.
- intros s s' C. destruct s as [ | | | | | s1 s2 | a s1 s2 | s1 s2 | | | | e l | | ]; cbn [chain] in C; try (cbn in C; inv C; apply code_atom; reflexivity); try discriminate C.
  + apply map2_some in C. destruct C as (x & y & X & Y & ->). apply code_seq; auto.
  + apply map2_some in C. destruct C as (x & y & X & Y & ->). apply code_if; auto.
  + apply map2_some in C. destruct C as (x & y & X & Y & ->). apply code_loop; auto.
  + assert (OLD: option_map (Sswitch e) (chain_cases wanted n l) = Some s' -> code (Sswitch e l) s').
    { intros O. destruct (chain_cases wanted n l) eqn:X; inv O. apply code_switch; auto. }
    destruct (if wanted e l && has_case l then _ else _) as [x | ] eqn:X; [ | auto]. destruct (weight x <=? _); [ | auto]. inv C.
    destruct (wanted e l); [ | discriminate X]. destruct (has_case l) eqn:HC; [ | discriminate X]. apply code_chain; auto.
- intros sl sl' C. cbn [chain_cases] in C. destruct sl; [inv C; constructor | ]. apply map2_some in C. destruct C as (x & y & X & Y & ->). constructor; auto.
- intros d l s' L. cbn [lower] in L. destruct l as [ | s l]; [inv L; constructor | ].
  destruct s as [ | | | | | s1 s2 | e s1 s2 | s1 s2 | | | | e sl | l0 s | ]; try (eapply (ONE d); [reflexivity | exact L]); try (inv L; constructor; auto; fail); try discriminate L.
  + constructor. eauto.
  + (* a sequence *) constructor. eauto.
  + (* a condition *) destruct (breaks (Sifthenelse e s1 s2) || stops (Sifthenelse e s1 s2)) eqn:B.
    * destruct (if stops s1 || stops s2 then _ else _); [ | discriminate L]. apply map2_some in L. destruct L as (x & y & X & Y & ->). apply ends_if; eauto.
    * apply orb_false_iff in B. eapply ONE; [exact (proj1 B) | exact L].
  + (* a label *) cbn [stops] in L. rewrite orb_false_r in L. destruct (breaks (Slabel l0 s)) eqn:B; [discriminate L | ]. eapply ONE; eauto.
- intros a all sl s' L. cbn [select] in L. destruct sl as [ | [z | ] s sl]; [constructor; eauto | | constructor; auto].
  destruct (is_label (typeof a) z) eqn:I; [ | discriminate L]. apply map2_some in L. destruct L as (x & y & X & Y & ->). apply links_case; eauto.
Qed.

Lemma chain_body: forall f, chain_function f = f \/ code (fn_body f) (fn_body (chain_function f)).
Proof. intros. unfold chain_function. destruct (chain _ _ _) eqn:C; auto. right. eapply (proj1 (chain_right _ _)); eauto. Qed.

(** *** The tests *)

Lemma number_test: forall ce v ty n z m, sem_switch_arg v ty = Some n -> is_label ty z = true ->
  exists c, label ty z = (match ty with Tlong _ _ => Econst_long (Int64.repr z) (Tlong Signed noattr) | _ => Econst_int (Int.repr z) an_int end)
    /\ (forall ge e le, Clight.eval_expr ge e le m (label ty z) c)
    /\ sem_binary_operation ce Oeq v ty c (typeof (label ty z)) m = Some (Val.of_bool (if zeq z n then true else false)).
Proof.
  intros * A L. unfold label. destruct ty as [ | sz sg a | sg a | | | | | | ]; try discriminate L; simpl in L; apply andb_true_iff in L; destruct L as [L1 L2]; apply Z.leb_le in L1, L2;
  destruct v; try discriminate A; cbn in A; inv A.
- exists (Vint (Int.repr z)). split; [reflexivity | split; [constructor | ]].
  assert (E: Int.eq i (Int.repr z) = if zeq z (Int.unsigned i) then true else false).
  { unfold Int.eq. rewrite Int.unsigned_repr by lia. destruct (zeq (Int.unsigned i) z), (zeq z (Int.unsigned i)); congruence. }
  destruct sz, sg; cbn; unfold sem_binarith, sem_cast; cbn; change Archi.ptr64 with true; cbn; rewrite E; reflexivity.
- exists (Vlong (Int64.repr z)). split; [reflexivity | split; [constructor | ]].
  assert (E: Int64.eq i (Int64.repr z) = if zeq z (Int64.unsigned i) then true else false).
  { unfold Int64.eq. rewrite Int64.unsigned_repr by lia. destruct (zeq (Int64.unsigned i) z), (zeq z (Int64.unsigned i)); congruence. }
  destruct sg; cbn; unfold sem_binarith, sem_cast; cbn; change Archi.ptr64 with true; cbn; rewrite E; reflexivity.
Qed.

(** ** Each run *)

Section CHAINED.

Variable p: program.

Local Notation ge := (globalenv p).
Local Notation tge := (globalenv (chained p)).
Local Notation fdef := chain_fundef.
Local Notation new := chain_function.

Lemma progmatch: match_program (fun _ f tf => tf = fdef f) eq (program_of_program p) (program_of_program (chained p)).
Proof. exact (match_transform_program fdef (program_of_program p)). Qed.

Lemma same_symbols: forall x, Genv.find_symbol tge x = Genv.find_symbol ge x.
Proof. exact (Genv.find_symbol_transf progmatch). Qed.

Definition same_eval := keep_eval ge tge eq_refl same_symbols.
Definition same_evals := keep_evals ge tge eq_refl same_symbols.
Definition same_alloc := keep_alloc ge tge eq_refl.
Definition same_assign := keep_assign ge tge eq_refl.

Lemma same_function: forall f, fn_return (new f) = fn_return f /\ fn_callconv (new f) = fn_callconv f
  /\ fn_params (new f) = fn_params f /\ fn_vars (new f) = fn_vars f /\ fn_temps (new f) = fn_temps f.
Proof. intros. unfold chain_function. destruct (chain _ _ _); auto 6. Qed.

Lemma same_type: forall fd, type_of_fundef (fdef fd) = type_of_fundef fd.
Proof.
  destruct fd as [f | ]; [ | reflexivity]. simpl. unfold type_of_function. destruct (same_function f) as (-> & -> & -> & _). reflexivity.
Qed.

Lemma same_received: forall fd tys vl, received (fdef fd) tys vl = received fd tys vl.
Proof. destruct fd; reflexivity. Qed.

Lemma entry_same: forall f vargs m e le m1, function_entry2 ge f vargs m e le m1 -> function_entry2 tge (new f) vargs m e le m1.
Proof.
  intros * E. destruct (same_function f) as (_ & _ & P & V & T). inv E. constructor; rewrite ?P, ?V, ?T; auto using same_alloc.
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

(** *** Positions

  In [after b k k'], a [break] may come if [b] says so. In code that is not in a [switch] any more, there is none. *)

Inductive after : bool -> cont -> cont -> Prop :=
  | after_call: forall b k k', called k k' -> after b k k'
  | after_seq: forall b s k s' k', code s s' -> b = true \/ breaks s = false -> after b k k' -> after b (Kseq s k) (Kseq s' k')
  | after_loop1: forall b b1 s1 s2 k s1' s2' k', code s1 s1' -> code s2 s2' -> after b1 k k' -> after b (Kloop1 s1 s2 k) (Kloop1 s1' s2' k')
  | after_loop2: forall b b1 s1 s2 k s1' s2' k', code s1 s1' -> code s2 s2' -> after b1 k k' -> after b (Kloop2 s1 s2 k) (Kloop2 s1' s2' k')
  | after_switch: forall b b1 k k', after b1 k k' -> after b (Kswitch k) (Kswitch k')
  | after_ends: forall b1 l k s' k', ends l s' -> after b1 k k' -> after false (app_cont l (Kswitch k)) (Kseq s' k')
with called : cont -> cont -> Prop :=
  | called_stop: called Kstop Kstop
  | called_new: forall b o f f' e le k k', fn_return f' = fn_return f -> after b k k' -> called (Kcall o f e le k) (Kcall o f' e le k')
  | called_same: forall o f e le k k', same k k' -> called (Kcall o f e le k) (Kcall o f e le k')

(** In a function that is not changed. *)

with same : cont -> cont -> Prop :=
  | same_call: forall k k', called k k' -> same k k'
  | same_seq: forall s k k', same k k' -> same (Kseq s k) (Kseq s k')
  | same_loop1: forall s1 s2 k k', same k k' -> same (Kloop1 s1 s2 k) (Kloop1 s1 s2 k')
  | same_loop2: forall s1 s2 k k', same k k' -> same (Kloop2 s1 s2 k) (Kloop2 s1 s2 k')
  | same_switch: forall k k', same k k' -> same (Kswitch k) (Kswitch k').

Inductive related : state -> state -> Prop :=
  | rel_at: forall b f f' s s' k k' e le m, fn_return f' = fn_return f -> code s s' -> b = true \/ breaks s = false -> after b k k' ->
      related (State f s k e le m) (State f' s' k' e le m)
  | rel_ends: forall b f f' s l s' k k' e le m, fn_return f' = fn_return f -> ends (s :: l) s' -> after b k k' ->
      related (State f s (app_cont l (Kswitch k)) e le m) (State f' s' k' e le m)
  | rel_same: forall f s k k' e le m, same k k' -> related (State f s k e le m) (State f s k' e le m)
  | rel_call: forall fd args k k' m, called k k' -> related (Callstate fd args k m) (Callstate (fdef fd) args k' m)
  | rel_return: forall v k k' m, called k k' -> related (Returnstate v k m) (Returnstate v k' m).

Lemma after_calls: forall b k k', after b k k' -> called (call_cont k) (call_cont k').
Proof.
  induction 1; simpl; auto. 
- destruct H; simpl; [apply called_stop | eapply called_new; eauto | apply called_same; auto].
- rewrite call_app. exact IHafter.
Qed.

Lemma same_calls: forall k k', same k k' -> called (call_cont k) (call_cont k').
Proof. induction 1; simpl; auto. destruct H; simpl; [apply called_stop | eapply called_new; eauto | apply called_same; auto]. Qed.

Lemma find_same: forall vf fd, Genv.find_funct ge vf = Some fd -> Genv.find_funct tge vf = Some (fdef fd).
Proof. intros * F. exact (Genv.find_funct_transf progmatch _ F). Qed.

Lemma call_same: forall f' o a al a' al' k' e le m tyargs tyres cconv more vf vl fd,
  reads ge e le m a a' -> list_forall2 (reads ge e le m) al al' ->
  classify_fun (typeof a') = fun_case_f tyargs tyres cconv -> Clight.eval_expr ge e le m a' vf ->
  Clight.eval_exprlist ge e le m al' (tyargs ++ more) vl -> Genv.find_funct ge vf = Some fd ->
  type_of_fundef fd = Tfunction tyargs tyres cconv -> more = nil \/ cc_vararg cconv <> None ->
  loose_step tge (State f' (Scall o a al) k' e le m) E0 (Callstate (fdef fd) (received fd tyargs vl) (Kcall o f' e le k') m).
Proof.
  intros. eapply loose_state; [apply in_call; [apply reads_to; eauto | apply reads_list_to; eauto] | ].
  rewrite <- (same_received fd). eapply full_call with (vf := vf) (more := more); eauto using find_same; [apply same_eval; auto | apply same_evals; auto | rewrite same_type; auto].
Qed.

Lemma same_label: forall l s k k', same k k' ->
  match find_label l s k with
  | Some (s1, k1) => exists k1', find_label l s k' = Some (s1, k1') /\ same k1 k1'
  | None => find_label l s k' = None end
with same_label_cases: forall l sl k k', same k k' ->
  match find_label_ls l sl k with
  | Some (s1, k1) => exists k1', find_label_ls l sl k' = Some (s1, k1') /\ same k1 k1'
  | None => find_label_ls l sl k' = None end.
Proof.
- intros l. induction s; intros k k' C; simpl; auto.
  + pose proof (IHs1 _ _ (same_seq s2 _ _ C)) as Y. destruct (find_label l s1 (Kseq s2 k)) as [[] | ].
    * destruct Y as (K' & Z & Y). exists K'. rewrite Z. split; [reflexivity | exact Y].
    * rewrite Y. exact (IHs2 _ _ C).
  + pose proof (IHs1 _ _ C) as Y. destruct (find_label l s1 k) as [[] | ].
    * destruct Y as (K' & Z & Y). exists K'. rewrite Z. split; [reflexivity | exact Y].
    * rewrite Y. exact (IHs2 _ _ C).
  + pose proof (IHs1 _ _ (same_loop1 s1 s2 _ _ C)) as Y. destruct (find_label l s1 (Kloop1 s1 s2 k)) as [[] | ].
    * destruct Y as (K' & Z & Y). exists K'. rewrite Z. split; [reflexivity | exact Y].
    * rewrite Y. exact (IHs2 _ _ (same_loop2 s1 s2 _ _ C)).
  + exact (same_label_cases l l0 _ _ (same_switch _ _ C)).
  + destruct (ident_eq l l0); [eauto | exact (IHs _ _ C)].
- intros l. induction sl; intros k k' C; simpl; auto.
  pose proof (same_label l s _ _ (same_seq (seq_of_labeled_statement sl) _ _ C)) as Y. destruct (find_label l s (Kseq _ k)) as [[] | ].
  + destruct Y as (K' & Z & Y). exists K'. rewrite Z. split; [reflexivity | exact Y].
  + rewrite Y. exact (IHsl _ _ C).
Qed.

Lemma same_step: forall f s k e le m t s' k', loose_step ge (State f s k e le m) t s' -> same k k' ->
  exists q, star loose_step tge (State f s k' e le m) t q /\ related s' q.
Proof.
  intros * H SK. inversion H as [? ? s1 ? ? ? ? ? ? R FS | | ]; subst; clear H.
  assert (ONE: forall q, full_step tge (State f s1 k' e le m) t q -> related s' q -> exists q, star loose_step tge (State f s k' e le m) t q /\ related s' q).
  { intros q X Y. exists q. split; auto. apply star_one. eapply loose_state; [apply reads_in_to; eauto | exact X]. }
  inversion FS as [ | ? ? ? NC ST]; subst; clear FS.
- apply reads_in_shape in R. destruct R as (a0 & al0 & -> & R1 & R2). eexists. split; [apply star_one; eapply call_same; eauto | ].
  apply rel_call. apply called_same; auto.
- assert (GO: forall s2, step2 tge (State f s1 k' e le m) t s2 -> related s' s2 -> exists q, star loose_step tge (State f s k' e le m) t q /\ related s' q).
  { intros s2 X Y. eapply ONE; [apply full_other; [exact NC | exact X] | exact Y]. }
  assert (CC: is_call_cont k -> called k k' /\ is_call_cont k').
  { intros I. destruct SK; try contradiction I. split; auto. destruct H; try contradiction I; exact Logic.I. }
  clear ONE R. unfold step2 in ST. inv ST; try discriminate NC;
  try (match goal with X: _ \/ _ |- _ => destruct X; subst end);
  try (match type of SK with same (_ _ _) _ => idtac | same (_ _) _ => idtac end; inversion SK; subst; clear SK;
       [match goal with X: called _ _ |- _ => inversion X end | ]);
  try (eapply GO; [solve [econstructor; eauto using same_assign; first [apply same_eval; eassumption | apply same_evals; eassumption]] | constructor; auto; constructor; auto]; fail).
  + eapply GO; [ | apply rel_same; eassumption]. econstructor; [apply same_evals; eassumption | ].
    eapply external_call_symbols_preserved; [exact (Genv.senv_transf progmatch) | eassumption].
  + eapply GO; [apply step_return_0; eassumption | constructor; apply same_calls; auto].
  + eapply GO; [eapply step_return_1; [apply same_eval; eassumption | eassumption | eassumption] | constructor; apply same_calls; auto].
  + destruct CC as [C1 C2]; [assumption | ]. eapply GO; [apply step_skip_call; eassumption | constructor; eassumption].
  + match goal with X: find_label ?l ?b (call_cont k) = _ |- _ =>
      pose proof (same_label l b _ _ (same_call _ _ (same_calls _ _ SK))) as Y; rewrite X in Y; destruct Y as (k1' & Y1 & Y2) end.
    eapply GO; [apply step_goto; exact Y1 | apply rel_same; auto].
Qed.


(** In a function that is changed. *)

Lemma codes_select: forall n sl sl', codes sl sl' -> codes (select_switch n sl) (select_switch n sl').
Proof.
  intros n.
  assert (D: forall sl sl', codes sl sl' -> codes (select_switch_default sl) (select_switch_default sl')).
  { induction sl as [ | c s sl IH]; intros sl' C; inv C; simpl; [constructor | ]. destruct c; [auto | constructor; auto]. }
  assert (Q: forall sl sl', codes sl sl' -> match select_switch_case n sl, select_switch_case n sl' with
      | Some x, Some y => codes x y | None, None => True | _, _ => False end).
  { induction sl as [ | c s sl IH]; intros sl' C; inv C; cbn; [exact Logic.I | ]. destruct c as [z | ]; [destruct (zeq z n); [constructor; auto | apply IH; auto] | apply IH; auto]. }
  intros * C. unfold select_switch. specialize (Q _ _ C). destruct (select_switch_case n sl), (select_switch_case n sl'); try contradiction; auto.
Qed.

Lemma codes_seq: forall sl sl', codes sl sl' -> code (seq_of_labeled_statement sl) (seq_of_labeled_statement sl').
Proof. induction sl; intros sl' C; inv C; simpl; [apply code_atom; reflexivity | apply code_seq; auto]. Qed.

Lemma links_go: forall f' k' e le m a a3 v n all, reads ge e le m a a3 -> Clight.eval_expr ge e le m a3 v -> sem_switch_arg v (typeof a) = Some n ->
  forall sl s', links a all sl s' ->
  select_switch n all = match select_switch_case n sl with Some c => c | None => select_switch_default all end ->
  exists t, star loose_step tge (State f' s' k' e le m) E0 (State f' t k' e le m) /\ ends (seq_of_labeled_statement (select_switch n all) :: nil) t.
Proof.
  intros * RA EV AR. induction sl as [ | c s sl IH]; intros s' L E; inv L.
- simpl in E. rewrite E. eexists. split; [apply star_refl | assumption].
- apply IH; auto.
- match goal with X: is_label _ _ = true |- _ => destruct (number_test ge _ _ _ _ m AR X) as (cv & _ & EC & OP) end.
  assert (ST: star loose_step tge (State f' (Sifthenelse (test a z) s1' s2') k' e le m) E0 (State f' (if (if zeq z n then true else false) then s1' else s2') k' e le m)).
  { apply star_one. eapply loose_state; [apply in_if, reads_binop; [apply reads_to; exact RA | apply reads_same] | apply full_other; [reflexivity | ]].
    unfold step2. eapply step_ifthenelse with (v1 := Val.of_bool (if zeq z n then true else false)).
    - econstructor; [apply same_eval; exact EV | apply EC | ]. rewrite (reads_type _ _ _ _ _ _ RA). exact OP.
    - destruct (zeq z n); reflexivity. }
  cbn [select_switch_case] in E. destruct (zeq z n) as [Z | Z].
  + rewrite E. eexists. split; [exact ST | assumption].
  + match goal with X: links _ _ sl _ |- _ => destruct (IH _ X E) as (t & S1 & EN) end.
    exists t. split; [eapply star_trans; [exact ST | exact S1 | reflexivity] | exact EN].
Qed.

Lemma app_seq_inv: forall l k0 s k, app_cont l (Kswitch k0) = Kseq s k -> exists l', l = s :: l' /\ k = app_cont l' (Kswitch k0).
Proof. intros * E. destruct l; simpl in E; inv E; eauto. Qed.

Lemma app_other_inv: forall l k0 k, app_cont l (Kswitch k0) = k -> (forall s k1, k <> Kseq s k1) -> l = nil /\ k = Kswitch k0.
Proof. intros * E N. destruct l; simpl in E; [auto | exfalso; eapply N; eauto]. Qed.

Ltac here := eapply rel_at; [eassumption | first [eassumption | apply code_atom; reflexivity | apply code_loop; assumption] | | eassumption]; auto.

Lemma at_step: forall b f f' s s0 k k' e le m t s', loose_step ge (State f s k e le m) t s' ->
  fn_return f' = fn_return f -> code s s0 -> b = true \/ breaks s = false -> after b k k' ->
  exists q, star loose_step tge (State f' s0 k' e le m) t q /\ related s' q.
Proof.
  intros * H RT CO BR AF. inversion H as [? ? s1 ? ? ? ? ? ? R FS | | ]; subst.
  inversion FS as [? ? ? ? ? ? ? ? tyargs tyres cconv more vf vl fd CF EF EA FF TF MO | ? ? ? NC ST]; subst.
- apply reads_in_shape in R. destruct R as (a0 & al0 & -> & R1 & R2). inv CO.
  eexists. split; [apply star_one; eapply call_same; eauto | ]. apply rel_call. eapply called_new; eauto.
- assert (ONE: forall s3 q, reads_in ge e le m s0 s3 -> calling (State f' s3 k' e le m) = false -> step2 tge (State f' s3 k' e le m) t q -> related s' q ->
    exists q, star loose_step tge (State f' s0 k' e le m) t q /\ related s' q).
  { intros s3 q X Y Z W. exists q. split; auto. apply star_one. eapply loose_state; [apply reads_in_to; exact X | apply full_other; assumption]. }
  assert (GO: forall q, step2 tge (State f' s0 k' e le m) t q -> related s' q -> exists q, star loose_step tge (State f' s0 k' e le m) t q /\ related s' q).
  { intros q X Y. exists q. split; auto. apply star_one, step2_loose; auto. }
  unfold step2 in ST. inv ST; try discriminate NC; try (match goal with X: _ \/ _ |- _ => match type of X with _ = Sskip \/ _ = _ => destruct X; subst | _ = Sbreak \/ _ => destruct X; subst end end);
  apply reads_in_shape in R; cbn beta iota in R.
  + destruct R as (a3 & a4 & -> & R1 & R2). inv CO. eapply ONE; [apply in_assign; eassumption | reflexivity | | ].
    * eapply step_assign; [apply same_eval; eassumption | apply same_eval; eassumption | eassumption | apply same_assign; eassumption].
    * here.
  + destruct R as (a3 & -> & R1). inv CO. eapply ONE; [apply in_set; eassumption | reflexivity | apply step_set; apply same_eval; eassumption | ].
    here.
  + destruct R as (al3 & -> & R1). inv CO. eapply ONE; [apply in_builtin; eassumption | reflexivity | | ].
    * eapply step_builtin; [apply same_evals; eassumption | ]. eapply external_call_symbols_preserved; [exact (Genv.senv_transf progmatch) | eassumption].
    * here.
  + (* a sequence *) subst s. inv CO; [discriminate | ]. simpl in BR. rewrite orb_false_iff in BR.
    eapply GO; [constructor | ]. eapply rel_at with (b := b); eauto; [tauto | ]. apply after_seq; auto. tauto.
  + (* [Sskip] before a statement *) subst s. inv CO. inv AF; [match goal with X: called _ _ |- _ => inversion X end | | ].
    * eapply GO; [constructor | ]. here.
    * match goal with X: app_cont _ _ = _ |- _ => apply app_seq_inv in X; destruct X as (l' & -> & ->) end. eapply GO; [constructor | ]. eapply rel_ends; eauto.
  + (* [Scontinue] before a statement *) subst s. inv CO. inv AF; [match goal with X: called _ _ |- _ => inversion X end | | ].
    * eapply GO; [constructor | ]. here.
    * match goal with X: app_cont _ _ = _ |- _ => apply app_seq_inv in X; destruct X as (l' & -> & ->) end. eapply GO; [constructor | ]. eapply rel_ends; eauto. constructor.
  + (* [Sbreak] before a statement *) subst s. inv CO. inv AF; [match goal with X: called _ _ |- _ => inversion X end | | destruct BR; discriminate].
    eapply GO; [constructor | ]. here.
  + (* a condition *) destruct R as (a3 & -> & R1). inv CO; [discriminate | ]. simpl in BR. rewrite orb_false_iff in BR.
    eapply ONE; [apply in_if; eassumption | reflexivity | eapply step_ifthenelse; [apply same_eval; eassumption | eassumption] | ].
    destruct b0; eapply rel_at with (b := b); eauto; tauto.
  + (* a loop *) subst s. inv CO; [discriminate | ]. eapply GO; [constructor | ]. eapply rel_at with (b := true); eauto. eapply after_loop1; eauto.
  + subst s. inv CO. inv AF; [match goal with X: called _ _ |- _ => inversion X end | | match goal with X: app_cont _ _ = _ |- _ => apply app_other_inv in X; [destruct X; discriminate | intros; discriminate] end].
    eapply GO; [apply step_skip_or_continue_loop1; auto | ]. eapply rel_at with (b := true); eauto. eapply after_loop2; eauto.
  + subst s. inv CO. inv AF; [match goal with X: called _ _ |- _ => inversion X end | | match goal with X: app_cont _ _ = _ |- _ => apply app_other_inv in X; [destruct X; discriminate | intros; discriminate] end].
    eapply GO; [apply step_skip_or_continue_loop1; auto | ]. eapply rel_at with (b := true); eauto. eapply after_loop2; eauto.
  + subst s. inv CO. inv AF; [match goal with X: called _ _ |- _ => inversion X end | | match goal with X: app_cont _ _ = _ |- _ => apply app_other_inv in X; [destruct X; discriminate | intros; discriminate] end].
    eapply GO; [apply step_break_loop1 | ]. here.
  + subst s. inv CO. inv AF; [match goal with X: called _ _ |- _ => inversion X end | | match goal with X: app_cont _ _ = _ |- _ => apply app_other_inv in X; [destruct X; discriminate | intros; discriminate] end].
    eapply GO; [apply step_skip_loop2 | ]. here.
  + subst s. inv CO. inv AF; [match goal with X: called _ _ |- _ => inversion X end | | match goal with X: app_cont _ _ = _ |- _ => apply app_other_inv in X; [destruct X; discriminate | intros; discriminate] end].
    eapply GO; [apply step_break_loop2 | ]. here.
  + subst s. inv CO. eapply GO; [apply step_return_0; eassumption | ]. apply rel_return. eapply after_calls; eauto.
  + destruct R as (a3 & -> & R1). inv CO. eapply ONE; [apply in_return; eassumption | reflexivity | eapply step_return_1; [apply same_eval; eassumption | rewrite RT; eassumption | eassumption] | ].
    apply rel_return. eapply after_calls; eauto.
  + (* the end *) subst s. inv CO.
    assert (C: called k k' /\ is_call_cont k').
    { inv AF; try contradiction; [split; auto; match goal with X: called _ _ |- _ => inv X; try contradiction; exact Logic.I end | ].
      match goal with X: is_call_cont (app_cont ?l _) |- _ => destruct l; contradiction end. }
    destruct C. eapply GO; [apply step_skip_call; eassumption | ]. apply rel_return. assumption.
  + (* a [switch] *) destruct R as (a3 & -> & R1). pose proof (reads_type _ _ _ _ _ _ R1) as T. inv CO; [discriminate | | ].
    * eapply ONE; [apply in_switch; eassumption | reflexivity | eapply step_switch; [apply same_eval; eassumption | eassumption] | ].
      eapply rel_at with (b := true); eauto; [apply codes_seq, codes_select; assumption | eapply after_switch; eauto].
    * match goal with X: sem_switch_arg _ _ = _ |- _ => rewrite T in X; destruct (links_go f' k' _ _ _ _ _ _ _ _ R1 ltac:(eassumption) X _ _ ltac:(eassumption) eq_refl) as (t1 & S1 & EN) end.
      eexists. split; [exact S1 | ]. exact (rel_ends _ _ _ _ nil _ _ _ _ _ _ RT EN AF).
  + subst s. inv CO. inv AF; [match goal with X: called _ _ |- _ => inversion X end | | ].
    * eapply GO; [apply step_skip_break_switch; auto | ]. here.
    * match goal with X: app_cont _ _ = _ |- _ => apply app_other_inv in X; [destruct X as [-> X]; inv X | intros; discriminate] end.
      match goal with X: ends nil _ |- _ => inv X end. eapply GO; [constructor | ]. here.
  + subst s. inv CO. inv AF; [match goal with X: called _ _ |- _ => inversion X end | | destruct BR; discriminate].
    eapply GO; [apply step_skip_break_switch; auto | ]. here.
  + subst s. inv CO. inv AF; [match goal with X: called _ _ |- _ => inversion X end | | ].
    * eapply GO; [apply step_continue_switch | ]. here.
    * match goal with X: app_cont _ _ = _ |- _ => apply app_other_inv in X; [destruct X as [-> X]; inv X | intros; discriminate] end.
      eapply GO; [constructor | ]. here.
  + subst s. inv CO. discriminate.
  + subst s. inv CO. discriminate.
Qed.

Lemma reads_from: forall e le m s s1, reads_in ge e le m s s1 ->
  match s with
  | Sreturn (Some a) => exists a', s1 = Sreturn (Some a') /\ reads ge e le m a a'
  | Sifthenelse a x y => exists a', s1 = Sifthenelse a' x y /\ reads ge e le m a a'
  | Sskip | Ssequence _ _ | Sbreak | Scontinue | Sreturn None => s1 = s
  | _ => True
  end.
Proof. intros * R. inv R; auto; [destruct s1 | | ]; eauto using reads_same. destruct o; eauto using reads_same. Qed.

Lemma ends_step: forall b f f' s l s0 k k' e le m t s', loose_step ge (State f s (app_cont l (Kswitch k)) e le m) t s' ->
  fn_return f' = fn_return f -> ends (s :: l) s0 -> after b k k' ->
  exists q, star loose_step tge (State f' s0 k' e le m) t q /\ related s' q.
Proof.
  intros * H RT EN AF.
  assert (ONE: forall s3, breaks s = false -> code s s3 -> forall s4, ends l s4 ->
    exists q, star loose_step tge (State f' (Ssequence s3 s4) k' e le m) t q /\ related s' q).
  { intros s3 B C s4 E. destruct (at_step false f f' s s3 _ (Kseq s4 k') e le m t s' H RT C (or_intror B) (after_ends _ _ _ _ _ E AF)) as (q & S1 & R1).
    exists q. split; auto. eapply star_left; [apply step2_loose; constructor | exact S1 | reflexivity]. }
  inv EN; [ | | | | | | eapply ONE; eauto];
  (inversion H as [? ? sr ? ? ? ? ? ? R FS | | ]; subst; inversion FS as [? ? ? ? ? ? ? ? tyargs tyres cconv more vf vl fd CF EF EA FF TF MO | ? ? ? NC ST]; subst;
   [apply reads_in_shape in R; first [discriminate R | destruct R as (? & ? & R & _); discriminate R] | ]).
- (* [Sskip] *) apply reads_from in R. simpl in R. subst sr. unfold step2 in ST. inv ST; try (match goal with X: _ \/ _ |- _ => destruct X; try discriminate end).
  + match goal with X: Kseq _ _ = app_cont _ _ |- _ => symmetry in X; apply app_seq_inv in X; destruct X as (l' & -> & ->) end.
    eexists. split; [apply star_refl | eapply rel_ends; eauto].
  + match goal with X: _ = app_cont _ _ |- _ => symmetry in X; apply app_other_inv in X; [destruct X; discriminate | intros; discriminate] end.
  + match goal with X: _ = app_cont _ _ |- _ => symmetry in X; apply app_other_inv in X; [destruct X; discriminate | intros; discriminate] end.
  + destruct l; contradiction.
  + match goal with X: _ = app_cont _ _ |- _ => symmetry in X; apply app_other_inv in X; [destruct X as [-> X]; inv X | intros; discriminate] end.
    match goal with X: ends nil _ |- _ => inv X end. eexists. split; [apply star_refl | ]. here.
- (* a sequence *) apply reads_from in R. simpl in R. subst sr. unfold step2 in ST. inv ST; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end).
  eexists. split; [apply star_refl | ]. match goal with |- related (State _ ?x (Kseq ?y (app_cont ?l _)) _ _ _) _ => apply (rel_ends b f f' x (y :: l)); auto end.
- (* [Sbreak] *) apply reads_from in R. simpl in R. subst sr. unfold step2 in ST. inv ST; try (match goal with X: _ \/ _ |- _ => destruct X; try discriminate end).
  + match goal with X: Kseq _ _ = app_cont _ _ |- _ => symmetry in X; apply app_seq_inv in X; destruct X as (l' & -> & ->) end.
    eexists. split; [apply star_refl | eapply rel_ends; eauto; constructor].
  + match goal with X: _ = app_cont _ _ |- _ => symmetry in X; apply app_other_inv in X; [destruct X; discriminate | intros; discriminate] end.
  + match goal with X: _ = app_cont _ _ |- _ => symmetry in X; apply app_other_inv in X; [destruct X; discriminate | intros; discriminate] end.
  + match goal with X: _ = app_cont _ _ |- _ => symmetry in X; apply app_other_inv in X; [destruct X as [-> X]; inv X | intros; discriminate] end.
    eexists. split; [apply star_refl | ]. here.
- (* [Scontinue] *) apply reads_from in R. simpl in R. subst sr. unfold step2 in ST. inv ST; try (match goal with X: _ \/ _ |- _ => destruct X; try discriminate end).
  + match goal with X: Kseq _ _ = app_cont _ _ |- _ => symmetry in X; apply app_seq_inv in X; destruct X as (l' & -> & ->) end.
    eexists. split; [apply star_refl | eapply rel_ends; eauto; constructor].
  + match goal with X: _ = app_cont _ _ |- _ => symmetry in X; apply app_other_inv in X; [destruct X; discriminate | intros; discriminate] end.
  + match goal with X: _ = app_cont _ _ |- _ => symmetry in X; apply app_other_inv in X; [destruct X as [-> X]; inv X | intros; discriminate] end.
    eexists. split; [apply star_refl | ]. here.
- (* [Sreturn] *) destruct o as [a | ].
  + apply reads_from in R. cbn beta iota in R. destruct R as (a3 & -> & R1). unfold step2 in ST. inv ST; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end).
    eexists. split; [apply star_one; eapply loose_state; [apply in_return, reads_to; eassumption | apply full_other; [reflexivity | ]] | ].
    * unfold step2. eapply step_return_1; [apply same_eval; eassumption | rewrite RT; eassumption | eassumption].
    * apply rel_return. rewrite call_app. simpl. eapply after_calls; eauto.
  + apply reads_from in R. cbn beta iota in R. subst sr. unfold step2 in ST. inv ST; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end).
    eexists. split; [apply star_one, step2_loose; apply step_return_0; eassumption | ]. apply rel_return. rewrite call_app. simpl. eapply after_calls; eauto.
- (* a condition *) apply reads_from in R. cbn beta iota in R. destruct R as (a3 & -> & R1). unfold step2 in ST. inv ST; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end).
  eexists. split; [apply star_one; eapply loose_state; [apply in_if, reads_to; eassumption | apply full_other; [reflexivity | ]] | ].
  + unfold step2. eapply step_ifthenelse; [apply same_eval; eassumption | eassumption].
  + match goal with |- related (State _ (if ?x then _ else _) _ _ _ _) _ => destruct x end; eapply rel_ends; eauto.
Qed.

Lemma step_related: forall s t s', loose_step ge s t s' -> forall q, related s q ->
  exists q', star loose_step tge q t q' /\ related s' q'.
Proof.
  intros * H q R. inv R.
- eapply at_step; eauto.
- eapply ends_step; eauto.
- eapply same_step; eauto.
- inversion H as [ | ? ? ? ? ? ? ST | ]; subst. unfold step2 in ST. inv ST.
  + destruct (same_function f) as (RT & _).
    match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => rename X into EN end.
    eexists. split; [apply star_one, step2_loose; apply step_internal_function; apply entry_same; exact EN | ].
    destruct (chain_body f) as [E | C].
    * rewrite E. apply rel_same. constructor; auto.
    * eapply (rel_at true); auto. constructor. auto.
  + eexists. split; [apply star_one, step2_loose; apply step_external_function; eapply external_call_symbols_preserved; [exact (Genv.senv_transf progmatch) | eassumption] | ].
    constructor. auto.
- inversion H as [ | | ? ? ? ? ? ST]; subst. unfold step2 in ST. inv ST.
  match goal with X: called _ _ |- _ => inv X end.
  + eexists. split; [apply star_one, step2_loose; constructor | ]. eapply rel_at; [eassumption | apply code_atom; reflexivity | right; reflexivity | eassumption].
  + eexists. split; [apply star_one, step2_loose; constructor | ]. apply rel_same; auto.
Qed.

Lemma star_related: forall s t s', star loose_step ge s t s' -> forall q, related s q ->
  exists q', star loose_step tge q t q' /\ related s' q'.
Proof.
  induction 1; intros q R; [exists q; split; [constructor | auto] | ].
  destruct (step_related _ _ _ H _ R) as (q1 & S1 & R1). destruct (IHstar _ R1) as (q2 & S2 & R2).
  exists q2. split; auto. eapply star_trans; eauto.
Qed.

(** *** The same state

  The memory and the variables are the same, and so is the next thing to do. The first condition of a chain reads the same variables as the [switch]. *)

Definition begins (s s': statement) : Prop :=
  match s with
  | Sassign _ _ | Sset _ _ | Scall _ _ _ | Sbuiltin _ _ _ _ | Sreturn _ => s' = s
  | Sifthenelse a _ _ => exists s1 s2, s' = Sifthenelse a s1 s2
  | Sswitch a _ => (exists sl, s' = Sswitch a sl) \/ exists z s1 s2, s' = Sifthenelse (test a z) s1 s2
  | _ => True
  end.

Inductive like : state -> state -> Prop :=
  | like_state: forall f f' s s' k k' e le m, begins s s' -> like (State f s k e le m) (State f' s' k' e le m)
  | like_call: forall fd args k k' m, like (Callstate fd args k m) (Callstate (fdef fd) args k' m)
  | like_return: forall v k k' m, called k k' -> like (Returnstate v k m) (Returnstate v k' m).

Lemma links_begin: forall a all sl s', links a all sl s' -> has_case sl = true -> exists z s1 s2, s' = Sifthenelse (test a z) s1 s2.
Proof. induction 1; simpl; intros C; [discriminate | auto | eauto]. Qed.

Lemma code_begins: forall s s', code s s' -> begins s s'.
Proof. intros * C. inv C; simpl; eauto using links_begin. destruct s'; simpl; eauto; discriminate. Qed.

Lemma related_like: forall s q, related s q -> exists q', star loose_step tge q E0 q' /\ like s q'.
Proof.
  intros * R. destruct R.
- eexists. split; [apply star_refl | constructor; apply code_begins; assumption].
- match goal with X: ends _ _ |- _ => inv X end;
  try (eexists; split; [apply star_refl | constructor; simpl; eauto]; fail).
  eexists. split; [apply star_one, step2_loose; constructor | constructor; apply code_begins; assumption].
- eexists. split; [apply star_refl | ]. constructor. destruct s; simpl; eauto.
- eexists. split; [apply star_refl | ]. constructor.
- eexists. split; [apply star_refl | ]. constructor. auto.
Qed.

(** Each run of the program is one of the new one. *)

Theorem chained_covers: forall s0 t s, initial_state p s0 -> star loose_step ge s0 t s ->
  exists q0, initial_state (chained p) q0 /\ exists q, star loose_step tge q0 t q /\ like s q.
Proof.
  intros * I R. inv I. exists (Callstate (fdef f) nil Kstop m0). split.
- apply initial_state_intro with (b := b).
  + exact (Genv.init_mem_transf progmatch H).
  + change (Genv.find_symbol tge (prog_main p) = Some b). rewrite same_symbols. exact H0.
  + exact (Genv.find_funct_ptr_transf progmatch _ H1).
  + rewrite same_type. exact H2.
- destruct (star_related _ _ _ R (Callstate (fdef f) nil Kstop m0)) as (q & S1 & R1).
  + constructor. constructor.
  + destruct (related_like _ _ R1) as (q' & S2 & L). exists q'. split; auto. eapply star_trans; [exact S1 | exact S2 | rewrite E0_right; reflexivity].
Qed.

End CHAINED.
