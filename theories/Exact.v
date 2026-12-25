(** * Functions that never call [malloc]

  Some functions could need memory, but do not, because of the numbers in them: a container that keeps its first four elements in the
  structure itself calls [malloc] only for the fifth. This file runs such a function on CompCert's own values and memory, starting with an empty
  memory, and follows every call into its body. What is not known is [Vundef]. [exact] is true if this run ends without reaching [malloc].

  If the run gets to a condition that is not known, to a function without a body, or to anything else that this does not support, it stops there.
  The function is still accepted if nothing that can come after that calls [malloc], whatever happens: see [still].

  Rocq itself cannot compute this, because CompCert's memory does not compute there. The extracted tool can.

  [exact_right] says that then no run of the function, in any memory, calls [malloc]. The memory of the run here and the one of a real run
  are related by CompCert's memory injections, which are made for this.

  [stays_inside] asks for more: the run gets to the end of the function without a call to any function without a body. *)

From compcert Require Import Coqlib Maps Errors AST Integers Values Memory Memdata Globalenvs Events.
From compcert Require Import Smallstep Ctypes Cop Clight.
From Verown Require Import Loose.
From Verown Require Import Ownership ClightMonitor Checker Frames Runs Provenance Promises Reach.

(** ** Running it *)

Definition known (o: option val) : val := match o with Some v => v | None => Vundef end.

Section RUN.

(** [texts] says where the string literals are, if they are known: see [add_text]. *)

Variables (p: program) (texts: PTree.t block).
Let ce := prog_comp_env p.

Definition place : Type := (block * ptrofs * bitfield)%type.

Definition load (ty: type) (m: mem) (pl: option place) : val :=
  match pl with
  | Some (b, ofs, Full) =>
      match access_mode ty with
      | By_value chunk => known (Mem.loadv chunk m (Vptr b ofs))
      | By_reference | By_copy => Vptr b ofs
      | By_nothing => Vundef end
  | _ => Vundef
  end.

Definition at_pointer (v: val) : option place :=
  match v with Vptr b ofs => Some (b, ofs, Full) | _ => None end.

(** Where an expression is, if it is somewhere, and its value. *)

Fixpoint both (e: env) (le: temp_env) (m: mem) (a: expr) : option place * val :=
  let value a := snd (both e le m a) in
  let loaded pl ty := (pl, load ty m pl) in
  match a with
  | Econst_int n _ => (None, Vint n)
  | Econst_long n _ => (None, Vlong n)
  | Econst_float x _ => (None, Vfloat x)
  | Econst_single x _ => (None, Vsingle x)
  | Etempvar x _ => (None, known le!x)
  | Eaddrof a _ => (None, match fst (both e le m a) with Some (b, ofs, Full) => Vptr b ofs | _ => Vundef end)
  | Eunop op a _ => (None, known (sem_unary_operation op (value a) (typeof a) m))
  | Ebinop op a1 a2 _ => (None, known (sem_binary_operation ce op (value a1) (typeof a1) (value a2) (typeof a2) m))
  | Ecast a ty => (None, known (sem_cast (value a) (typeof a) ty m))
  | Esizeof ty _ => (None, Vptrofs (Ptrofs.repr (sizeof ce ty)))
  | Ealignof ty _ => (None, Vptrofs (Ptrofs.repr (alignof ce ty)))
  | Evar x ty => loaded (match e!x, texts!x with
                          | Some (b, _), _ | None, Some b => Some (b, Ptrofs.zero, Full)
                          | None, None => None end) ty
  | Ederef a ty => loaded (at_pointer (value a)) ty
  | Efield a i ty =>
      loaded (match value a, typeof a with
              | Vptr b ofs, Tstruct id _ =>
                  match ce!id with
                  | Some co => match field_offset ce i (co_members co) with
                               | OK (d, bf) => Some (b, Ptrofs.add ofs (Ptrofs.repr d), bf)
                               | Error _ => None end
                  | None => None end
              | _, _ => None end) ty
  end.

Definition value (e: env) (le: temp_env) (m: mem) (a: expr) : val := snd (both e le m a).

Definition converted (e: env) (le: temp_env) (m: mem) (a: expr) (ty: type) : val :=
  known (sem_cast (value e le m a) (typeof a) ty m).

Fixpoint arguments (e: env) (le: temp_env) (m: mem) (al: list expr) (tys: list type) : list val :=
  match al, tys with
  | a :: al, ty :: tys => converted e le m a ty :: arguments e le m al tys
  | _, _ => nil
  end.

Definition assign (ty: type) (m: mem) (b: block) (ofs: ptrofs) (v: val) : option mem :=
  match access_mode ty with
  | By_value chunk => Mem.storev chunk m (Vptr b ofs) v
  | By_copy =>
      match v with
      | Vptr b' ofs' =>
          match Mem.loadbytes m b' (Ptrofs.unsigned ofs') (sizeof ce ty) with
          | Some bytes => Mem.storebytes m b (Ptrofs.unsigned ofs) bytes
          | None => None end
      | _ => None end
  | _ => None
  end.

(** Variables are not followed if they are very large. *)

Fixpoint variables (vars: list (ident * type)) (e: env) (m: mem) : option (env * mem) :=
  match vars with
  | nil => Some (e, m)
  | (x, ty) :: vars =>
      if zle (sizeof ce ty) 65536 then
        let (m1, b) := Mem.alloc m 0 (sizeof ce ty) in variables vars (PTree.set x (b, ty) e) m1
      else None
  end.

Definition blocks (e: env) : list (block * Z * Z) :=
  map (fun x => match x with (_, (b, ty)) => (b, 0, sizeof ce ty) end) (PTree.elements e).

Definition return_ (v: val) (k: cont) (e: env) (m: mem) : option state :=
  option_map (Returnstate v (call_cont k)) (Mem.free_list m (blocks e)).

(** A global variable that is not in the memory here. What is assigned to it is lost: its value is never known. *)

Definition elsewhere (e: env) (a: expr) : bool :=
  match a with Evar x _ => match e!x, texts!x with None, None => true | _, _ => false end | _ => false end.

(** One step, or nothing if it is not known what happens. *)

Definition next (s: state) : option state :=
  match s with
  | State f s k e le m =>
      match s with
      | Sskip =>
          match k with
          | Kseq s k => Some (State f s k e le m)
          | Kloop1 s1 s2 k => Some (State f s2 (Kloop2 s1 s2 k) e le m)
          | Kloop2 s1 s2 k => Some (State f (Sloop s1 s2) k e le m)
          | Kswitch k => Some (State f Sskip k e le m)
          | Kstop | Kcall _ _ _ _ _ => return_ Vundef k e m
          end
      | Sassign a1 a2 =>
          match fst (both e le m a1) with
          | Some (b, ofs, Full) =>
              option_map (State f Sskip k e le) (assign (typeof a1) m b ofs (converted e le m a2 (typeof a1)))
          | _ => if elsewhere e a1 then Some (State f Sskip k e le m) else None end
      | Sset x a => Some (State f Sskip k e (PTree.set x (value e le m a) le) m)
      | Scall optid (Evar g (Tfunction tys _ _)) al =>
          match e!g, (prog_defmap p)!g with
          | None, Some (Gfun (Internal f1)) =>
              Some (Callstate (Internal f1) (arguments e le m al tys) (Kcall optid f e le k) m)
          | _, _ => None end
      | Ssequence s1 s2 => Some (State f s1 (Kseq s2 k) e le m)
      | Sifthenelse a s1 s2 =>
          match bool_val (value e le m a) (typeof a) m with
          | Some b => Some (State f (if b then s1 else s2) k e le m)
          | None => None end
      | Sloop s1 s2 => Some (State f s1 (Kloop1 s1 s2 k) e le m)
      | Sbreak =>
          match k with
          | Kseq _ k => Some (State f Sbreak k e le m)
          | Kloop1 _ _ k | Kloop2 _ _ k | Kswitch k => Some (State f Sskip k e le m)
          | _ => None end
      | Scontinue =>
          match k with
          | Kseq _ k | Kswitch k => Some (State f Scontinue k e le m)
          | Kloop1 s1 s2 k => Some (State f s2 (Kloop2 s1 s2 k) e le m)
          | _ => None end
      | Sreturn None => return_ Vundef k e m
      | Sreturn (Some a) => return_ (converted e le m a (fn_return f)) k e m
      | Sswitch a sl =>
          match sem_switch_arg (value e le m a) (typeof a) with
          | Some n => Some (State f (seq_of_labeled_statement (select_switch n sl)) (Kswitch k) e le m)
          | None => None end
      | Slabel _ s => Some (State f s k e le m)
      | _ => None
      end
  | Callstate (Internal f) args k m =>
      match variables (fn_vars f) empty_env m, bind_parameter_temps (fn_params f) args (create_undef_temps (fn_temps f)) with
      | Some (e, m1), Some le => Some (State f (fn_body f) k e le m1)
      | _, _ => None end
  | Callstate _ _ _ _ => None
  | Returnstate v (Kcall optid f e le k) m => Some (State f Sskip k e (set_opttemp optid v le) m)
  | Returnstate _ _ _ => None
  end.

(** ** What cannot call [malloc], whatever happens *)

Variable idle: ident -> bool.

Definition calm (ty: type) : bool :=
  forallb (fun x => match snd x with
                    | Gfun fd => negb (type_eq (type_of_fundef fd) ty) || idle (fst x)
                    | _ => true end) (prog_defs p).

Definition call_still (local: ident -> bool) (a: expr) : bool :=
  match a with
  | Evar g (Tfunction _ _ _) => negb (local g) && idle g
  | _ => match classify_fun (typeof a) with fun_case_f tys res cc => calm (Tfunction tys res cc) | _ => true end
  end.

Fixpoint still (local: ident -> bool) (s: statement) : bool :=
  match s with
  | Scall _ a _ => call_still local a
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => still local s1 && still local s2
  | Sswitch _ sl => all_still local sl
  | Slabel _ s => still local s
  | Sgoto _ => false
  | _ => true
  end
with all_still (local: ident -> bool) (sl: labeled_statements) : bool :=
  match sl with LSnil => true | LScons _ s sl => still local s && all_still local sl end.

Definition in_env (e: env) (x: ident) : bool := match e!x with Some _ => true | None => false end.

Fixpoint cont_still (local: ident -> bool) (k: cont) : bool :=
  match k with
  | Kstop => true
  | Kseq s k => still local s && cont_still local k
  | Kloop1 s1 s2 k | Kloop2 s1 s2 k => still local s1 && still local s2 && cont_still local k
  | Kswitch k => cont_still local k
  | Kcall _ _ e _ k => cont_still (in_env e) k
  end.

Definition function_still (fd: fundef) : bool :=
  match fd with
  | Internal f => still (declared f) (fn_body f)
  | External EF_malloc _ _ _ => false
  | External _ _ _ _ => true
  end.

Definition state_still (s: state) : bool :=
  match s with
  | State _ s k e _ _ => still (in_env e) s && cont_still (in_env e) k
  | Callstate fd _ k _ => function_still fd && cont_still (fun _ => false) k
  | Returnstate _ k _ => cont_still (fun _ => false) k
  end.

Definition idle_ok : bool :=
  forallb (fun x => match snd x with Gfun fd => negb (idle (fst x)) || function_still fd | _ => true end) (prog_defs p).

(** ** The check *)

Fixpoint follow_up (n: nat) (s: state) : bool :=
  match next s with
  | None => state_still s
  | Some s1 => match n with O => false | S n => follow_up n s1 end
  end.

Definition start (m: mem) (fd: fundef) : state :=
  Callstate fd (match fd with Internal f => map (fun _ => Vundef) (fn_params f) | _ => nil end) Kstop m.

Definition exact (m: mem) (n: nat) (fd: fundef) : bool := follow_up n (start m fd).

(** The run gets to its end. So it calls no function without a body. *)

Fixpoint gets_to_end (n: nat) (s: state) : bool :=
  match next s with
  | None => match s with Returnstate _ Kstop _ => true | _ => false end
  | Some s1 => match n with O => false | S n => gets_to_end n s1 end
  end.

End RUN.

(** The functions that cannot call [malloc]: start with all, and take back what turns out to be wrong. *)

Definition idle_in (t: PTree.t unit) (g: ident) : bool := match t!g with Some _ => true | None => false end.

Fixpoint prune_idle (n: nat) (p: program) (t: PTree.t unit) : PTree.t unit :=
  if idle_ok p (idle_in t) then t
  else match n with
       | O => PTree.empty _
       | S n => prune_idle n p (fold_left (fun t1 x =>
           match snd x with
           | Gfun fd => if idle_in t (fst x) && function_still p (idle_in t) fd then PTree.set (fst x) tt t1 else t1
           | _ => t1 end) (prog_defs p) (PTree.empty _))
       end.

Definition idlers (p: program) : PTree.t unit :=
  prune_idle (S (length (prog_defs p))) p
    (fold_left (fun t x => match snd x with Gfun _ => PTree.set (fst x) tt t | _ => t end) (prog_defs p) (PTree.empty _)).

Lemma idlers_ok: forall p, idle_ok p (idle_in (idlers p)) = true.
Proof.
  intros p. unfold idlers. set (n := S _). set (t := fold_left _ _ _). clearbody n t. revert t.
  induction n; intros t; simpl; destruct (idle_ok p (idle_in t)) eqn:OK; auto;
  unfold idle_ok; apply forallb_forall; intros [g [fd | ]] _; simpl; auto; unfold idle_in; rewrite PTree.gempty; reflexivity.
Qed.

(** ** The proof *)

Section PROOF.

Variables (p: program) (texts: PTree.t block) (idle: ident -> bool).
Hypothesis IDLE: idle_ok p idle = true.
Let ge := globalenv p.
Variable K: cont.
Hypothesis KK: is_call_cont K.

(** *** Related states: on the left the run here, on the right a real one *)

Definition same_env (j: meminj) (e e': env) : Prop :=
  forall x, match e!x, e'!x with
            | Some (b, ty), Some (b', ty') => ty = ty' /\ j b = Some (b', 0)
            | None, None => True
            | _, _ => False end.

Definition same_temps (j: meminj) (le le': temp_env) : Prop :=
  forall x v, le'!x = Some v -> Val.inject j (known le!x) v.

Inductive same_cont (j: meminj) : cont -> cont -> Prop :=
  | same_stop: same_cont j Kstop K
  | same_seq: forall s k k', same_cont j k k' -> same_cont j (Kseq s k) (Kseq s k')
  | same_loop1: forall s1 s2 k k', same_cont j k k' -> same_cont j (Kloop1 s1 s2 k) (Kloop1 s1 s2 k')
  | same_loop2: forall s1 s2 k k', same_cont j k k' -> same_cont j (Kloop2 s1 s2 k) (Kloop2 s1 s2 k')
  | same_switch: forall k k', same_cont j k k' -> same_cont j (Kswitch k) (Kswitch k')
  | same_call: forall o f e e' le le' k k', same_env j e e' -> same_temps j le le' -> same_cont j k k' ->
      same_cont j (Kcall o f e le k) (Kcall o f e' le' k').

Inductive same (j: meminj) : state -> state -> Prop :=
  | same_state: forall f s k k' e e' le le' m m', same_cont j k k' -> same_env j e e' -> same_temps j le le' ->
      Mem.inject j m m' -> same j (State f s k e le m) (State f s k' e' le' m')
  | same_callstate: forall fd args args' k k' m m', same_cont j k k' -> list_forall2 (Val.inject j) args args' ->
      Mem.inject j m m' -> same j (Callstate fd args k m) (Callstate fd args' k' m')
  | same_return: forall v v' k k' m m', same_cont j k k' -> Val.inject j v v' -> Mem.inject j m m' ->
      same j (Returnstate v k m) (Returnstate v' k' m').

(** The string literals are where the program has them. *)

Definition seen (j: meminj) : Prop :=
  forall x b, texts!x = Some b -> exists b', Genv.find_symbol ge x = Some b' /\ j b = Some (b', 0).

(** Nothing else that the program has a name for is in the memory here. *)

Definition clear (j: meminj) : Prop :=
  forall b b' d x, j b = Some (b', d) -> Genv.find_symbol ge x = Some b' -> texts!x = Some b.

Definition symbols_valid (m: mem) : Prop := forall x b, Genv.find_symbol ge x = Some b -> Mem.valid_block m b.

Lemma seen_more: forall j j', inject_incr j j' -> seen j -> seen j'.
Proof. intros * I H x b T. destruct (H x b T) as (b' & F & J). eauto. Qed.

Lemma same_env_more: forall j j' e e', inject_incr j j' -> same_env j e e' -> same_env j' e e'.
Proof.
  intros * I H x. specialize (H x). destruct e!x as [[b ty] | ], e'!x as [[b' ty'] | ]; auto. destruct H; auto.
Qed.

Lemma same_temps_more: forall j j' le le', inject_incr j j' -> same_temps j le le' -> same_temps j' le le'.
Proof. intros * I H x v E. eapply val_inject_incr; eauto. Qed.

Lemma same_cont_more: forall j j' k k', inject_incr j j' -> same_cont j k k' -> same_cont j' k k'.
Proof. induction 2; constructor; eauto using same_env_more, same_temps_more. Qed.

Lemma same_call_cont: forall j k k', same_cont j k k' -> same_cont j (call_cont k) (call_cont k').
Proof.
  induction 1; simpl; auto; try (constructor; auto; fail).
  rewrite call_cont_id by exact KK. constructor.
Qed.

(** *** Expressions *)

Lemma known_inject: forall j o v, (forall w, o = Some w -> Val.inject j w v) -> Val.inject j (known o) v.
Proof. intros. destruct o; simpl; auto. Qed.

Section EVAL.

Variables (j: meminj) (e e': env) (le le': temp_env) (m m': mem).
Hypothesis SE: same_env j e e'.
Hypothesis ST: same_temps j le le'.
Hypothesis SM: Mem.inject j m m'.
Hypothesis TX: seen j.

Lemma deref_same: forall ty b ofs b' ofs' v, Val.inject j (Vptr b ofs) (Vptr b' ofs') ->
  deref_loc ty m' b' ofs' Full v -> Val.inject j (load ty m (Some (b, ofs, Full))) v.
Proof.
  intros * I D. unfold load. inv D; match goal with X: access_mode _ = _ |- _ => rewrite X end; auto.
  apply known_inject. intros w L. destruct (Mem.loadv_inject _ _ _ _ _ _ _ SM L I) as (v2 & L2 & I2). congruence.
Qed.

Lemma both_ok:
  (forall a v, eval_expr ge e' le' m' a v -> Val.inject j (value p texts e le m a) v)
  /\ (forall a b' ofs' bf', eval_lvalue ge e' le' m' a b' ofs' bf' ->
       match fst (both p texts e le m a) with
       | Some (b, ofs, bf) => Val.inject j (Vptr b ofs) (Vptr b' ofs') /\ bf = bf'
       | None => True end).
Proof.
  apply eval_expr_lvalue_ind; intros; unfold value in *; simpl in *; auto.
- (* address *) destruct (fst (both p texts e le m a)) as [[[b1 o1] bf1] | ]; auto. destruct H0 as [I ->]. auto.
- (* unary *) apply known_inject. intros w E.
  destruct (sem_unary_operation_inject _ _ _ _ _ _ _ _ E H0 SM) as (v2 & E2 & I2). congruence.
- (* binary *) apply known_inject. intros w E.
  destruct (sem_binary_operation_inject _ _ _ _ _ _ _ _ _ _ _ _ E H0 H2 SM) as (v3 & E2 & I2).
  change (genv_cenv ge) with (prog_comp_env p) in H3. congruence.
- (* cast *) apply known_inject. intros w E.
  destruct (sem_cast_inject _ _ _ _ _ _ _ _ E H0 SM) as (v2 & E2 & I2). congruence.
- (* load *)
  destruct a; try (inv H; fail); simpl in *.
  all: match type of H0 with match ?x with _ => _ end => destruct x as [[[b1 o1] bf1] | ]; [ | exact (Val.val_inject_undef _ _)] end.
  all: destruct H0 as [I ->]; destruct bf; [eapply deref_same; eauto | exact (Val.val_inject_undef _ _)].
- (* no meaning *) apply known_inject. intros w E.
  destruct (sem_binary_operation_inject _ _ _ _ _ _ _ _ _ _ _ _ E H0 H2 SM) as (v3 & E2 & I2).
  change (genv_cenv ge) with (prog_comp_env p) in H3. congruence.
- (* local *) specialize (SE id). rewrite H in SE. destruct (e!id) as [[b1 ty1] | ]; [ | contradiction]. destruct SE as [_ J].
  split; [ | reflexivity]. econstructor; eauto.
- (* global *) specialize (SE id). rewrite H in SE. destruct (e!id) as [[b1 ty1] | ]; [contradiction | ].
  destruct (texts!id) as [b1 | ] eqn:TI; [ | exact I]. destruct (TX _ _ TI) as (b2 & F & J). assert (Y: Some l = Some b2) by (rewrite <- H0; exact F). inv Y.
  split; [ | reflexivity]. econstructor; eauto.
- (* pointer *) destruct (snd (both p texts e le m a)); simpl; auto.
- (* field *) destruct (snd (both p texts e le m a)) as [ | | | | | b1 o1]; auto. rewrite H1.
  change (genv_cenv ge) with (prog_comp_env p) in *. rewrite H2, H3. split; auto.
  inv H0. econstructor; eauto. rewrite !Ptrofs.add_assoc. f_equal. apply Ptrofs.add_commut.
- (* union *) destruct (snd (both p texts e le m a)) as [ | | | | | b1 o1]; auto. rewrite H1. exact I.
Qed.

Lemma value_same: forall a v, eval_expr ge e' le' m' a v -> Val.inject j (value p texts e le m a) v.
Proof. exact (proj1 both_ok). Qed.

Lemma converted_same: forall a v ty w, eval_expr ge e' le' m' a v -> sem_cast v (typeof a) ty m' = Some w ->
  Val.inject j (converted p texts e le m a ty) w.
Proof.
  intros * E C. apply known_inject. intros w1 C1.
  destruct (sem_cast_inject _ _ _ _ _ _ _ _ C1 (value_same _ _ E) SM) as (v2 & E2 & I2). congruence.
Qed.

Lemma arguments_same: forall al tys vl, eval_exprlist ge e' le' m' al tys vl ->
  list_forall2 (Val.inject j) (arguments p texts e le m al tys) vl.
Proof.
  induction 1; simpl. destruct al; constructor. constructor; auto. eapply converted_same; eauto.
Qed.

Lemma assign_same: forall ty b ofs b' ofs' v v' m1 m1', Val.inject j (Vptr b ofs) (Vptr b' ofs') -> Val.inject j v v' ->
  assign p ty m b ofs v = Some m1 -> assign_loc ge ty m' b' ofs' Full v' m1' -> Mem.inject j m1 m1'.
Proof.
  intros * IP IV A AL. unfold assign in A. inv AL; match goal with X: access_mode _ = _ |- _ => rewrite X in A end.
- destruct (Mem.storev_mapped_inject _ _ _ _ _ _ _ _ _ SM A IP IV) as (m2 & S2 & I2). congruence.
- destruct v as [ | | | | | b1 o1]; try discriminate.
  destruct (Mem.loadbytes _ _ _ _) as [bytes1 | ] eqn:LB; [ | discriminate].
  destruct (zlt 0 (sizeof (prog_comp_env p) ty)) as [POS | ZERO].
  + assert (R: forall m b ofs n bytes, Mem.loadbytes m b (Ptrofs.unsigned ofs) n = Some bytes -> 0 < n ->
                Mem.perm m b (Ptrofs.unsigned ofs) Cur Nonempty).
    { intros * L P. apply Mem.loadbytes_range_perm in L. eapply Mem.perm_implies; [apply L; lia | constructor]. }
    assert (LEN: Z.of_nat (length bytes1) = sizeof (prog_comp_env p) ty).
    { rewrite (Mem.loadbytes_length _ _ _ _ _ LB). apply Z2Nat.id. lia. }
    assert (R2: Mem.perm m b (Ptrofs.unsigned ofs) Cur Nonempty).
    { apply Mem.storebytes_range_perm in A. eapply Mem.perm_implies; [apply A; lia | constructor]. }
    inv IP. inv IV.
    assert (E1: Ptrofs.unsigned (Ptrofs.add ofs (Ptrofs.repr delta)) = Ptrofs.unsigned ofs + delta)
      by (eapply Mem.address_inject; eauto).
    assert (E2: Ptrofs.unsigned (Ptrofs.add o1 (Ptrofs.repr delta0)) = Ptrofs.unsigned o1 + delta0)
      by (eapply Mem.address_inject; eauto).
    edestruct Mem.loadbytes_inject as (bytes2 & L2 & I2); [exact SM | exact LB | eassumption | ].
    edestruct Mem.storebytes_mapped_inject as (m2 & S2 & I3); [exact SM | exact A | eassumption | exact I2 | ].
    match goal with X: Mem.loadbytes m' _ _ _ = Some bytes |- _ => rewrite E2 in X;
      change (genv_cenv ge) with (prog_comp_env p) in X end.
    match goal with X: Mem.storebytes m' _ _ bytes = Some _ |- _ => rewrite E1 in X end.
    congruence.
  + assert (NIL: forall m b ofs bytes, Mem.loadbytes m b ofs (sizeof (prog_comp_env p) ty) = Some bytes -> bytes = nil).
    { intros * L. apply Mem.loadbytes_length in L. rewrite Z_to_nat_neg in L by lia. destruct bytes0; auto; discriminate. }
    apply NIL in LB. subst bytes1.
    match goal with X: Mem.loadbytes m' _ _ _ = Some bytes |- _ => apply NIL in X; subst bytes end.
    inv IP. eapply Mem.storebytes_empty_inject; eauto.
Qed.

End EVAL.

(** *** Entering and leaving a function *)

(** Only blocks that are new in the real run are added, and one for each. *)

Definition only_new (j j1: meminj) (m: mem) : Prop :=
  forall b b' d, j1 b = Some (b', d) -> j b = Some (b', d) \/ (~ Mem.valid_block m b' /\ forall b1 d1, j1 b1 = Some (b', d1) -> b1 = b).

Lemma variables_same: forall vars e e' m m' e1 m1 e1' m1' j, same_env j e e' -> Mem.inject j m m' ->
  variables p vars e m = Some (e1, m1) -> alloc_variables ge e' m' vars e1' m1' ->
  exists j1, inject_incr j j1 /\ only_new j j1 m'
    /\ same_env j1 e1 e1' /\ Mem.inject j1 m1 m1'.
Proof.
  induction vars as [ | [x ty] vars]; simpl; intros * E M V A; inv A.
- inv V. exists j. split; [apply inject_incr_refl | ]. split; [intros ? ? ? ?; left; assumption | auto].
- destruct (zle _ _); [ | discriminate]. destruct (Mem.alloc m 0 _) as [ma ba] eqn:AL.
  match goal with X: Mem.alloc m' _ _ = _ |- _ => rename X into AL' end.
  change (genv_cenv ge) with (prog_comp_env p) in AL'.
  destruct (Mem.alloc_parallel_inject _ _ _ _ _ _ _ _ _ M AL (Z.le_refl _) (Z.le_refl _)) as (j2 & mb & bb & A2 & M2 & IN & J & OT).
  rewrite AL' in A2. inv A2.
  edestruct IHvars as (j1 & I1 & NW & E1 & M1); [ | exact M2 | exact V | eassumption | ].
  + intros y. rewrite !PTree.gsspec. destruct (peq y x); [auto | ]. exact (same_env_more _ _ _ _ IN E y).
  + exists j1. split; [eapply inject_incr_trans; eauto | ]. split; auto. intros b b1 d J1.
    destruct (NW _ _ _ J1) as [J2 | [N O]].
    * destruct (eq_block b ba) as [-> | NE]; [ | left; rewrite <- (OT _ NE); exact J2].
      right. rewrite J in J2. inv J2. assert (FR: ~ Mem.valid_block m' b1) by (eapply Mem.fresh_block_alloc; eauto). split; [exact FR | ].
      intros b2 d2 J3. destruct (NW _ _ _ J3) as [J4 | [N _]]; [ | destruct N; eapply Mem.valid_new_block; eauto].
      destruct (eq_block b2 ba) as [ | NE]; [auto | ]. rewrite (OT _ NE) in J4. destruct FR. eapply Mem.valid_block_inject_2; eauto.
    * right. split; [ | exact O]. intros V1. apply N. eapply Mem.valid_block_alloc; eauto.
Qed.

Lemma bind_same: forall j params args args' le le' le1 le1', list_forall2 (Val.inject j) args args' -> same_temps j le le' ->
  bind_parameter_temps params args le = Some le1 -> bind_parameter_temps params args' le' = Some le1' -> same_temps j le1 le1'.
Proof.
  induction params as [ | [x ty] params]; simpl; intros * A T B B'.
- inv A; try discriminate. inv B; inv B'. auto.
- inv A; try discriminate. eapply IHparams; [eassumption | | exact B | exact B'].
  intros y v. rewrite !PTree.gsspec. destruct (peq y x); [ | apply T]. intros X; inv X. auto.
Qed.

Lemma undef_same: forall j temps, same_temps j (create_undef_temps temps) (create_undef_temps temps).
Proof.
  intros j temps x v H.
  assert (v = Vundef).
  { induction temps as [ | [y ty] temps]; simpl in H. rewrite PTree.gempty in H; discriminate.
    rewrite PTree.gsspec in H. destruct (peq x y); [congruence | auto]. }
  rewrite H. subst. simpl. auto.
Qed.

Lemma free_same: forall j l l', list_forall2 (fun x y => snd x = snd y /\ snd (fst x) = snd (fst y) /\ j (fst (fst x)) = Some (fst (fst y), 0)) l l' ->
  forall m m' m1 m1', Mem.inject j m m' -> Mem.free_list m l = Some m1 -> Mem.free_list m' l' = Some m1' -> Mem.inject j m1 m1'.
Proof.
  induction 1 as [ | [[b lo] hi] l [[b' lo'] hi'] l' (E1 & E2 & J) L IH]; simpl in *; intros * M F F'.
- congruence.
- subst. destruct (Mem.free m b _ _) as [m2 | ] eqn:F1; [ | discriminate]. destruct (Mem.free m' b' _ _) as [m2' | ] eqn:F2; [ | discriminate].
  destruct (Mem.free_parallel_inject _ _ _ _ _ _ _ _ _ M F1 J) as (m3 & F3 & M3). rewrite !Z.add_0_r in F3.
  eapply IH; [ | exact F | exact F']. congruence.
Qed.

Lemma blocks_same: forall j e e', same_env j e e' ->
  list_forall2 (fun x y => snd x = snd y /\ snd (fst x) = snd (fst y) /\ j (fst (fst x)) = Some (fst (fst y), 0))
    (blocks p e) (blocks_of_env ge e').
Proof.
  intros * E. unfold blocks, blocks_of_env.
  assert (L: list_forall2 (fun x y => fst x = fst y /\ (snd (snd x) = snd (snd y) /\ j (fst (snd x)) = Some (fst (snd y), 0)))
               (PTree.elements e) (PTree.elements e')).
  { apply PTree.elements_canonical_order with (R := fun x y => snd x = snd y /\ j (fst x) = Some (fst y, 0)).
    - intros x [b ty] X. specialize (E x). change (e!x = Some (b, ty)) in X. rewrite X in E.
      destruct (e'!x) as [[b' ty'] | ] eqn:X'; [ | contradiction]. exists (b', ty'). split; auto.
    - intros x [b ty] X. specialize (E x). change (e'!x = Some (b, ty)) in X. rewrite X in E.
      destruct (e!x) as [[b' ty'] | ] eqn:X'; [ | contradiction]. exists (b', ty'). split; auto. }
  induction L as [ | [x [b ty]] l [x' [b' ty']] l' (E1 & E2 & J) L IH]; simpl in *; constructor; auto.
  simpl. subst. auto.
Qed.

Lemma return_same: forall j v v' k k' e e' m m' m1' s, same_cont j k k' -> same_env j e e' -> Mem.inject j m m' -> Val.inject j v v' ->
  return_ p v k e m = Some s -> Mem.free_list m' (blocks_of_env ge e') = Some m1' ->
  same j s (Returnstate v' (call_cont k') m1').
Proof.
  unfold return_; intros * C E M V R F. destruct (Mem.free_list m (blocks p e)) as [m1 | ] eqn:F1; inv R.
  constructor; auto. apply same_call_cont; auto. eapply free_same; eauto using blocks_same.
Qed.

(** *** One step *)

(** [K] is the end of a call. *)

Definition memory (s: state) : mem :=
  match s with State _ _ _ _ _ m | Callstate _ _ _ m | Returnstate _ _ m => m end.

Ltac not_K :=
  try (exfalso; match goal with X: _ = K |- _ => generalize KK; rewrite <- X; simpl; tauto
                              | X: K = _ |- _ => generalize KK; rewrite X; simpl; tauto end);
  try contradiction.

Ltac step_of ST :=
  inv_loose ST; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end).

Lemma next_same_new: forall j s s1 r r1 t, seen j -> clear j -> symbols_valid (memory r) -> same j s r -> next p texts s = Some s1 -> ~ returned K r -> loose_step ge r t r1 ->
  exists j1, inject_incr j j1 /\ clear j1 /\ same j1 s1 r1 /\ only_new j j1 (memory r).
Proof.
  intros * TX CL UP SA NX NR ST. inv SA.
- (* a statement *)
  rename H into C, H0 into E, H1 into T, H2 into M. destruct s0; simpl in NX; try discriminate.
  + (* skip *)
    assert (LEAVE: forall m1', return_ p Vundef k e m = Some s1 -> is_call_cont k' ->
      Mem.free_list m' (blocks_of_env ge e') = Some m1' -> same j s1 (Returnstate Vundef k' m1')).
    { intros * R CC F. rewrite <- (call_cont_id k' CC). eapply return_same; [exact C | exact E | exact M | | exact R | exact F]. auto. }
    inv C.
    * step_of ST; not_K; exists j; split; [apply inject_incr_refl | split; [exact CL | split; [ | intros ? ? ? ?; left; assumption]]]; eapply LEAVE; eauto.
    * inv NX. step_of ST; not_K. exists j; split; [apply inject_incr_refl | split; [exact CL | split; [ | intros ? ? ? ?; left; assumption]]]. constructor; auto.
    * inv NX. step_of ST; not_K. exists j; split; [apply inject_incr_refl | split; [exact CL | split; [ | intros ? ? ? ?; left; assumption]]]. constructor; auto. constructor; auto.
    * inv NX. step_of ST; not_K. exists j; split; [apply inject_incr_refl | split; [exact CL | split; [ | intros ? ? ? ?; left; assumption]]]. constructor; auto.
    * inv NX. step_of ST; not_K. exists j; split; [apply inject_incr_refl | split; [exact CL | split; [ | intros ? ? ? ?; left; assumption]]]. constructor; auto.
    * step_of ST; not_K; exists j; split; [apply inject_incr_refl | split; [exact CL | split; [ | intros ? ? ? ?; left; assumption]]]; eapply LEAVE; eauto.
  + (* assignment *)
    assert (OTHER: elsewhere texts e e0 = true -> Some (State f Sskip k e le m) = Some s1 ->
      exists j1, inject_incr j j1 /\ clear j1 /\ same j1 s1 r1 /\ only_new j j1 m').
    { intros EW N. inv N. destruct e0; try discriminate. simpl in EW. destruct (e!i) eqn:EI; [discriminate | ].
      destruct (texts!i) eqn:TI; [discriminate | ]. step_of ST. exists j. split; [apply inject_incr_refl | ]. split; [exact CL | ]. split; [ | intros ? ? ? ?; left; assumption].
      constructor; auto. match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end.
      { specialize (E i). rewrite EI in E. match goal with X: e'!i = Some _ |- _ => rewrite X in E end. contradiction. }
      match goal with X: Genv.find_symbol _ i = Some ?l |- _ => assert (OUT: forall b d, j b <> Some (l, d)) end.
      { intros b d J. match goal with X: Genv.find_symbol _ i = Some _ |- _ => pose proof (CL _ _ _ _ J X) end. congruence. }
      match goal with X: assign_loc _ _ _ _ _ _ _ _ |- _ => inv X end.
      - match goal with X: Mem.storev _ _ _ _ = Some _ |- _ => simpl in X; destruct (zle _ _); [ | discriminate X] end.
        eapply Mem.store_outside_inject; eauto. intros * J. exfalso. eapply OUT; eauto.
      - eapply Mem.storebytes_outside_inject; eauto. intros * J. exfalso. eapply OUT; eauto. }
    destruct (fst (both p texts e le m e0)) as [[[b ofs] bf] | ] eqn:PL;
      [ | destruct (elsewhere texts e e0) eqn:EW; [exact (OTHER eq_refl NX) | discriminate]].
    destruct bf; [ | destruct (elsewhere texts e e0) eqn:EW; [exact (OTHER eq_refl NX) | discriminate]]. clear OTHER.
    step_of ST.
    match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => pose proof (proj2 (both_ok _ _ _ _ _ _ _ E T M TX) _ _ _ _ X) as IP end.
    rewrite PL in IP. destruct IP as [IP <-].
    destruct (assign _ _ _ _ _ _) as [m1 | ] eqn:AS; inv NX. exists j; split; [apply inject_incr_refl | split; [exact CL | split; [ | intros ? ? ? ?; left; assumption]]]. constructor; auto.
    eapply assign_same; [exact M | exact IP | | exact AS | eassumption]. eapply converted_same; eauto.
  + (* set *)
    inv NX. step_of ST. exists j; split; [apply inject_incr_refl | split; [exact CL | split; [ | intros ? ? ? ?; left; assumption]]]. constructor; auto. intros x w. rewrite !PTree.gsspec.
    destruct (peq x i); [ | apply T]. intros X; inv X. eapply value_same; eauto.
  + (* call *)
    destruct e0; try discriminate. destruct t0; try discriminate.
    destruct (e!i) as [ | ] eqn:EI; [discriminate | ].
    destruct ((prog_defmap p)!i) as [[[f1 | ] | ] | ] eqn:D; inv NX.
    step_of ST.
    match goal with X: classify_fun _ = _ |- _ => simpl in X; inv X end.
    match goal with X: eval_expr _ _ _ _ _ ?v, F: Genv.find_funct _ ?v = Some ?fd |- _ =>
      assert (FD: fd = Internal f1); [ | subst fd] end.
    { match goal with X: eval_expr _ _ _ _ _ _ |- _ => inv X end.
      match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end.
      { specialize (E i). rewrite EI in E. match goal with X: e'!i = Some _ |- _ => rewrite X in E end. contradiction. }
      match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end; try discriminate.
      match goal with X: Genv.find_funct _ _ = Some _ |- _ => rename X into FF end.
      simpl in FF. destruct (Ptrofs.eq_dec _ _); [ | discriminate].
      apply Genv.find_def_symbol in D. destruct D as (b1 & D1 & D2).
      match goal with X: Genv.find_symbol _ i = Some ?b2 |- _ =>
        assert (b2 = b1) by (assert (Z: Genv.find_symbol ge i = Some b1) by exact D1; congruence); subst b2 end.
      apply Genv.find_funct_ptr_iff in FF.
      assert (Z: Genv.find_def (globalenv p) b1 = Some (Gfun (Internal f1))) by exact D2.
      assert (Z1: Genv.find_def (globalenv p) b1 = Some (Gfun fd)) by exact FF. congruence. }
    match goal with X: converted_to (Internal _) _ _ |- _ => apply converted_inside in X; subst end.
    exists j; split; [apply inject_incr_refl | split; [exact CL | split; [ | intros ? ? ? ?; left; assumption]]]. constructor; auto. constructor; auto. eapply arguments_same; eauto.
  + (* sequence *) inv NX. step_of ST. exists j; split; [apply inject_incr_refl | split; [exact CL | split; [ | intros ? ? ? ?; left; assumption]]]. constructor; auto. constructor; auto.
  + (* if *)
    destruct (bool_val _ _ _) as [b | ] eqn:BV; inv NX. step_of ST.
    match goal with X: eval_expr _ _ _ _ _ _ |- _ => pose proof (value_same _ _ _ _ _ _ _ E T M TX _ _ X) as V end.
    pose proof (bool_val_inject _ _ _ _ _ _ _ BV V M) as BV2.
    match goal with X: bool_val _ _ m' = Some ?b2 |- _ => assert (b2 = b) by congruence; subst b2 end.
    exists j; split; [apply inject_incr_refl | split; [exact CL | split; [ | intros ? ? ? ?; left; assumption]]]. constructor; auto.
  + (* loop *) inv NX. step_of ST. exists j; split; [apply inject_incr_refl | split; [exact CL | split; [ | intros ? ? ? ?; left; assumption]]]. constructor; auto. constructor; auto.
  + (* break *) inv C; inv NX; step_of ST; not_K; try (exists j; split; [apply inject_incr_refl | split; [exact CL | split; [ | intros ? ? ? ?; left; assumption]]]; constructor; auto; fail).
  + (* continue *) inv C; inv NX; step_of ST; not_K; try (exists j; split; [apply inject_incr_refl | split; [exact CL | split; [ | intros ? ? ? ?; left; assumption]]]; constructor; auto; fail);
    exists j; split; [apply inject_incr_refl | split; [exact CL | split; [ | intros ? ? ? ?; left; assumption]]]; constructor; auto; constructor; auto.
  + (* return *)
    destruct o as [a | ]; step_of ST; (exists j; split; [apply inject_incr_refl | split; [exact CL | split;
      [eapply return_same; [exact C | exact E | exact M | | exact NX | eassumption] | intros ? ? ? ?; left; assumption]]]).
    * eapply converted_same; eauto.
    * auto.
  + (* switch *)
    destruct (sem_switch_arg _ _) as [n | ] eqn:SW; inv NX. step_of ST.
    match goal with X: eval_expr _ _ _ _ _ _ |- _ => pose proof (value_same _ _ _ _ _ _ _ E T M TX _ _ X) as V end.
    match goal with X: sem_switch_arg ?v _ = Some ?n2 |- _ => assert (n2 = n) end.
    { unfold sem_switch_arg in *. match type of V with Val.inject _ ?w _ => destruct w end;
      destruct (classify_switch _); try discriminate; inv V; congruence. }
    subst. exists j; split; [apply inject_incr_refl | split; [exact CL | split; [ | intros ? ? ? ?; left; assumption]]]. constructor; auto. constructor; auto.
  + (* label *) inv NX. step_of ST. exists j; split; [apply inject_incr_refl | split; [exact CL | split; [ | intros ? ? ? ?; left; assumption]]]. constructor; auto.
- (* entering a function *)
  rename H into C, H0 into A, H1 into M. destruct fd as [f | ]; simpl in NX; try discriminate.
  destruct (variables p _ _ _) as [[e m1] | ] eqn:V; [ | discriminate].
  destruct (bind_parameter_temps _ _ _) as [le | ] eqn:B; inv NX. step_of ST.
  match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end.
  edestruct variables_same as (j1 & IN & NW & E1 & M1); [ | exact M | exact V | eassumption | ].
  { intros x. unfold empty_env. rewrite PTree.gempty. exact I. }
  exists j1. split; [exact IN | ]. split.
  { intros b b1 d x J1 F. destruct (NW _ _ _ J1) as [J | [N _]]; [eapply CL; eauto | ]. exfalso. apply N. eapply UP; eauto. }
  split; [ | exact NW].
  constructor; auto. eapply same_cont_more; eauto.
  eapply bind_same; [ | | exact B | eassumption]; [ | apply undef_same].
  eapply list_forall2_imply; [exact A | intros; eapply val_inject_incr; eauto].
- (* returning to a caller *)
  rename H into C, H0 into V, H1 into M. destruct k; simpl in NX; try discriminate. inv NX. inv C.
  step_of ST. exists j; split; [apply inject_incr_refl | split; [exact CL | split; [ | intros ? ? ? ?; left; assumption]]]. constructor; auto. destruct o as [x | ]; simpl; auto.
  intros y w. rewrite !PTree.gsspec. destruct (peq y x); auto. intros X; inv X. exact V.
Qed.

Lemma next_same: forall j s s1 r r1 t, seen j -> clear j -> symbols_valid (memory r) -> same j s r -> next p texts s = Some s1 -> ~ returned K r -> loose_step ge r t r1 ->
  exists j1, inject_incr j j1 /\ clear j1 /\ same j1 s1 r1.
Proof. intros. edestruct next_same_new as (j1 & ? & ? & ? & _); eauto. Qed.

(** *** When something is not known *)

Definition calls_malloc (s: state) : Prop :=
  match s with Callstate (External EF_malloc _ _ _) _ _ _ => True | _ => False end.

Inductive quiet_cont : (ident -> bool) -> cont -> Prop :=
  | quiet_end: forall l, quiet_cont l K
  | quiet_seq: forall l s k, still p idle l s = true -> quiet_cont l k -> quiet_cont l (Kseq s k)
  | quiet_loop1: forall l s1 s2 k, still p idle l s1 = true -> still p idle l s2 = true -> quiet_cont l k -> quiet_cont l (Kloop1 s1 s2 k)
  | quiet_loop2: forall l s1 s2 k, still p idle l s1 = true -> still p idle l s2 = true -> quiet_cont l k -> quiet_cont l (Kloop2 s1 s2 k)
  | quiet_switch: forall l k, quiet_cont l k -> quiet_cont l (Kswitch k)
  | quiet_call: forall l o f e le k l1, (forall x, e!x <> None -> l1 x = true) -> quiet_cont l1 k -> quiet_cont l (Kcall o f e le k).

Inductive quiet_state : state -> Prop :=
  | quiet_at: forall f s k e le m l, (forall x, e!x <> None -> l x = true) -> still p idle l s = true -> quiet_cont l k ->
      quiet_state (State f s k e le m)
  | quiet_callstate: forall fd args k m, function_still p idle fd = true -> (forall l, quiet_cont l k) -> quiet_state (Callstate fd args k m)
  | quiet_return: forall v k m, (forall l, quiet_cont l k) -> quiet_state (Returnstate v k m).

Lemma quiet_call_cont: forall l k, quiet_cont l k -> forall l1, quiet_cont l1 (call_cont k).
Proof.
  induction 1; intros; simpl; eauto.
- rewrite call_cont_id by exact KK. constructor.
- econstructor; eauto.
Qed.

Lemma still_chosen: forall l sl n, all_still p idle l sl = true -> still p idle l (seq_of_labeled_statement (select_switch n sl)) = true.
Proof.
  intros l. assert (SEQ: forall sl, all_still p idle l sl = true -> still p idle l (seq_of_labeled_statement sl) = true).
  { induction sl; simpl; auto. intros H. apply andb_true_iff in H. destruct H. rewrite H. auto. }
  assert (DF: forall sl, all_still p idle l sl = true -> all_still p idle l (select_switch_default sl) = true).
  { induction sl as [ | [c | ] s sl]; simpl; auto. intros H. apply andb_true_iff in H. apply IHsl, H. }
  assert (CA: forall n sl sl1, all_still p idle l sl = true -> select_switch_case n sl = Some sl1 -> all_still p idle l sl1 = true).
  { induction sl as [ | [c | ] s sl]; simpl; try discriminate; intros sl1 H X; pose proof H as H0; apply andb_true_iff in H; destruct H.
    destruct (zeq c n); [inv X; simpl; auto | eauto]. eauto. }
  intros * H. apply SEQ. unfold select_switch. destruct (select_switch_case n sl) eqn:X; eauto.
Qed.

Lemma function_is_still: forall g fd, In (g, Gfun fd) (prog_defs p) -> idle g = true -> function_still p idle fd = true.
Proof.
  intros * I G. unfold idle_ok in IDLE. rewrite forallb_forall in IDLE. specialize (IDLE _ I). simpl in IDLE.
  rewrite G in IDLE. exact IDLE.
Qed.

Lemma named: forall g b1 fd, Genv.find_symbol ge g = Some b1 -> Genv.find_funct_ptr ge b1 = Some fd -> In (g, Gfun fd) (prog_defs p).
Proof using.
  intros * F P. change (In (g, Gfun fd) (AST.prog_defs (program_of_program p))).
  apply in_prog_defmap. apply Genv.find_def_symbol. exists b1. split; [exact F | ].
  apply Genv.find_funct_ptr_iff. exact P.
Qed.

Lemma called_is_still: forall l e le m a vf fd tys res cc, (forall x, e!x <> None -> l x = true) -> call_still p idle l a = true ->
  eval_expr ge e le m a vf -> Genv.find_funct ge vf = Some fd ->
  classify_fun (typeof a) = fun_case_f tys res cc -> type_of_fundef fd = Tfunction tys res cc ->
  function_still p idle fd = true.
Proof.
  intros * L CS EV FF CF TF.
  assert (ANY: calm p idle (Tfunction tys res cc) = true -> function_still p idle fd = true).
  { intros C. pose proof FF as F1. apply Genv.find_funct_inversion in F1. destruct F1 as (g1 & I1).
    unfold calm in C. rewrite forallb_forall in C. specialize (C _ I1). simpl in C.
    destruct (type_eq _ _); [simpl in C | congruence]. eapply function_is_still; eauto. }
  destruct a; simpl in CS, CF; try discriminate CF; try (rewrite CF in CS; auto; fail).
  destruct t; try discriminate CF; try (simpl in CF, CS; rewrite CF in CS; auto; fail).
  apply andb_true_iff in CS. destruct CS as [NL G].
  inv EV. match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end.
- assert (l i = true) by (apply L; congruence). rewrite H in NL. discriminate.
- match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end; try discriminate.
  simpl in FF. destruct (Ptrofs.eq_dec _ _); [ | discriminate].
  eapply function_is_still; [ | exact G]. eapply named; eauto.
Qed.

Lemma quiet_step: forall s t s1, quiet_state s -> ~ returned K s -> loose_step ge s t s1 -> quiet_state s1.
Proof.
  intros * Q NR ST. inv Q.
- rename H into L, H0 into SS, H1 into C.
  destruct s0; simpl in SS; try discriminate; try (apply andb_true_iff in SS; destruct SS as [S1 S2]).
  + step_of ST.
    all: try (inv C; not_K; eapply quiet_at; [eassumption | simpl; repeat (apply andb_true_iff; split); auto | try constructor; auto]; fail).
    econstructor. intros l1. eapply quiet_call_cont in C. rewrite call_cont_id in C by auto. exact C.
  + step_of ST. econstructor; eauto.
  + step_of ST. econstructor; eauto.
  + step_of ST. econstructor. eapply called_is_still; eauto. intros. econstructor; eauto.
  + step_of ST. econstructor; eauto.
  + step_of ST. econstructor; eauto. constructor; auto.
  + step_of ST. econstructor; eauto. destruct b; auto.
  + step_of ST. econstructor; eauto. constructor; auto.
  + step_of ST; inv C; not_K; (eapply quiet_at; [eassumption | auto | auto]).
  + step_of ST; inv C; not_K; (eapply quiet_at; [eassumption | auto | try constructor; auto]).
  + destruct o; step_of ST; constructor; intros l1; exact (quiet_call_cont _ _ C l1).
  + step_of ST. econstructor; eauto. apply still_chosen; auto. constructor; auto.
  + step_of ST. econstructor; eauto.
- step_of ST; [ | econstructor; eauto].
  match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end.
  econstructor; [ | exact H | apply H0].
  intros x X. eapply Reach.names_alloc; eauto.
- step_of ST. specialize (H (fun _ => false)). inv H; [exfalso; apply NR; rewrite H1; eexists _, _; reflexivity | ].
  econstructor; eauto.
Qed.

Lemma quiet_no_malloc: forall s, quiet_state s -> ~ calls_malloc s.
Proof.
  intros * Q M. destruct s as [ | [ | ef targs tres cc] args k m | ]; try contradiction. inv Q. destruct ef; try contradiction.
  discriminate.
Qed.

Lemma in_env_ok: forall j e e', same_env j e e' -> forall x, e'!x <> None -> in_env e x = true.
Proof.
  intros * E x N. specialize (E x). unfold in_env. destruct (e!x); auto. destruct (e'!x); [contradiction | congruence].
Qed.

Lemma cont_quiet: forall j k k', same_cont j k k' -> forall l, cont_still p idle l k = true -> quiet_cont l k'.
Proof.
  induction 1; simpl; intros l S; rewrite ?andb_true_iff in S; try (constructor; tauto || (apply IHsame_cont; tauto)).
  apply quiet_call with (l1 := in_env e); [eapply in_env_ok; eauto | apply IHsame_cont; exact S].
Qed.

Lemma cont_still_any: forall k l, is_call_cont k -> cont_still p idle l k = true -> forall l1, cont_still p idle l1 k = true.
Proof using. destruct k; simpl; intros; auto; contradiction. Qed.

(** *** Every run *)

Definition at_end (s: state) : Prop :=
  match s with State _ _ _ _ _ _ => True | Callstate _ _ k _ | Returnstate _ k _ => is_call_cont k end.

Lemma stopped_quiet: forall j s r, same j s r -> at_end s ->
  state_still p idle s = true -> quiet_state r.
Proof.
  unfold at_end; intros * SA CC ST. inv SA; simpl in ST, CC; try apply andb_true_iff in ST.
- destruct ST as [S1 S2]. econstructor; [eapply in_env_ok; eauto | exact S1 | eapply cont_quiet; eauto].
- destruct ST as [S1 S2]. constructor; auto. intros l. eapply cont_quiet; eauto using cont_still_any.
- constructor. intros l. eapply cont_quiet; eauto using cont_still_any.
Qed.


(** Every state that a run gets to is related to one here, or nothing can call [malloc] any more. *)

Definition fine (r: state) : Prop :=
  quiet_state r \/ exists n j s, seen j /\ clear j /\ symbols_valid (memory r) /\ same j s r /\ follow_up p texts idle n s = true
    /\ at_end s.

Lemma call_cont_is: forall k, is_call_cont (call_cont k).
Proof using. induction k; simpl; auto. Qed.

Lemma next_cont: forall s s1, next p texts s = Some s1 -> at_end s -> at_end s1.
Proof using.
  assert (RET: forall v k e m s1, return_ p v k e m = Some s1 -> at_end s1).
  { unfold return_; intros * R. destruct (Mem.free_list _ _); inv R. apply call_cont_is. }
  intros s s1 N C. destruct s as [f s k e le m | [f | ] args k m | v k m]; simpl in N; try discriminate.
- destruct s; simpl in N; try discriminate; try (inv N; exact I);
  try (match type of N with match ?x with _ => _ end = _ => destruct x; inv N; exact I end).
  + destruct k; try (inv N; exact I); eapply RET; exact N.
  + destruct (fst (both p texts e le m e0)) as [[[b ofs] []] | ];
      try (destruct (elsewhere _ _ _); inv N; exact I). destruct (assign _ _ _ _ _ _); inv N. exact I.
  + destruct e0; try discriminate. destruct t; try discriminate. destruct (e!i); try discriminate.
    destruct ((prog_defmap p)!i) as [[[ | ] | ] | ]; inv N. exact I.
  + destruct o; eapply RET; exact N.
- destruct (variables _ _ _ _) as [[e m1] | ]; [ | discriminate]. destruct (bind_parameter_temps _ _ _); inv N. exact I.
- destruct k; inv N. exact I.
Qed.

Lemma fine_step: forall r t r1, fine r -> ~ returned K r -> loose_step ge r t r1 -> fine r1.
Proof.
  intros * [Q | (n & j & s & TX & CL & UP & SA & F & CC)] NR ST; [left; eapply quiet_step; eauto | ].
  destruct (next p texts s) as [s1 | ] eqn:NX.
- destruct (next_same _ _ _ _ _ _ TX CL UP SA NX NR ST) as (j1 & IN & CL1 & SA1).
  destruct n; simpl in F; rewrite NX in F; [discriminate | ].
  right. exists n, j1, s1. split; [eapply seen_more; eauto | ]. split; [exact CL1 | ].
  split; [intros x b FS; exact (proj1 (older_step _ _ _ _ ST) _ (UP _ _ FS)) | ]. split; auto. split; auto. eapply next_cont; eauto.
- left. eapply quiet_step; [ | exact NR | exact ST]. eapply stopped_quiet; eauto.
  destruct n; simpl in F; rewrite NX in F; exact F.
Qed.

Lemma fine_no_malloc: forall r, fine r -> ~ calls_malloc r.
Proof.
  intros * [Q | (n & j & s & TX & CL & UP & SA & F & CC)]; [apply quiet_no_malloc; auto | ].
  intros M. inv SA; try contradiction. destruct fd as [ | ef targs tres cc]; try contradiction. destruct ef; try contradiction.
  destruct n; discriminate F.
Qed.

Lemma empty_inject: forall m, Mem.inject (fun _ => None) Mem.empty m.
Proof using.
  intros. constructor; try (intros; discriminate); auto.
- constructor; intros; discriminate.
Qed.

Lemma bind_length: forall params args le le1, bind_parameter_temps params args le = Some le1 -> length args = length params.
Proof using.
  induction params as [ | [x ty] params]; destruct args; simpl; intros; try discriminate; auto. f_equal. eauto.
Qed.

Theorem exact_right: forall m0 j n f args m, exact p texts idle m0 n (Internal f) = true ->
  seen j -> clear j -> symbols_valid m -> Mem.inject j m0 m ->
  forall i r, runs ge K i (Callstate (Internal f) args K m) r -> ~ calls_malloc r.
Proof.
  intros * E TX CL UP MI * R.
  assert (LEN: length args = length (fn_params f) \/ r = Callstate (Internal f) args K m).
  { inv R; auto. left. match goal with X: loose_step _ _ _ _ |- _ => inv_loose X end.
    match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end. eapply bind_length; eauto. }
  destruct LEN as [LEN | ->]; [ | exact (fun X => X)].
  assert (F: fine (Callstate (Internal f) args K m)).
  { right. exists n, j, (start m0 (Internal f)). split; [exact TX | ]. split; [exact CL | ]. split; [exact UP | ]. split; [ | split; [exact E | exact I]].
    constructor; [constructor | | ].
    - revert LEN. generalize (fn_params f). clear. induction args; destruct l; simpl; intros; try discriminate; constructor; auto.
    - exact MI. }
  apply fine_no_malloc. revert F. clear - R IDLE KK. remember (Callstate (Internal f) args K m) as s0. clear Heqs0.
  induction R; auto. intros. apply IHR. eapply fine_step; eauto.
Qed.

(** *** Runs that get to their end *)

(** A function without a body runs next, such as [malloc] or [free], or one that the compiler has built in. *)

Definition goes_outside (s: state) : Prop :=
  match s with Callstate (External _ _ _ _) _ _ _ | State _ (Sbuiltin _ _ _ _) _ _ _ _ => True | _ => False end.

Definition followed (r: state) : Prop :=
  exists n j s, seen j /\ clear j /\ symbols_valid (memory r) /\ same j s r /\ gets_to_end p texts n s = true.

Lemma followed_step: forall r t r1, followed r -> ~ returned K r -> loose_step ge r t r1 -> followed r1.
Proof using KK.
  intros * (n & j & s & TX & CL & UP & SA & F) NR ST. destruct (next p texts s) as [s1 | ] eqn:NX.
- destruct (next_same _ _ _ _ _ _ TX CL UP SA NX NR ST) as (j1 & IN & CL1 & SA1).
  destruct n; simpl in F; rewrite NX in F; [discriminate | ].
  exists n, j1, s1. split; [eapply seen_more; eauto | ]. split; [exact CL1 | ].
  split; [intros x b FS; exact (proj1 (older_step _ _ _ _ ST) _ (UP _ _ FS)) | ]. auto.
- exfalso. destruct n; simpl in F; rewrite NX in F; (destruct s as [ | | v k m]; try discriminate; destruct k; try discriminate;
  inv SA; match goal with X: same_cont _ Kstop _ |- _ => inv X end; apply NR; eexists _, _; reflexivity).
Qed.

Lemma followed_inside: forall r, followed r -> ~ goes_outside r.
Proof using.
  intros * (n & j & s & TX & CL & UP & SA & F) O. inv SA; try contradiction.
- destruct s0; try contradiction. destruct n; discriminate F.
- destruct fd; try contradiction. destruct n; discriminate F.
Qed.

Theorem end_right: forall m0 j n f m, gets_to_end p texts n (start m0 (Internal f)) = true -> fn_params f = nil ->
  seen j -> clear j -> symbols_valid m -> Mem.inject j m0 m ->
  forall i r, runs ge K i (Callstate (Internal f) nil K m) r -> ~ goes_outside r.
Proof using KK.
  intros * E NP TX CL UP MI * R. apply followed_inside.
  assert (F: followed (Callstate (Internal f) nil K m)).
  { exists n, j, (start m0 (Internal f)). split; [exact TX | ]. split; [exact CL | ]. split; [exact UP | ]. split; [ | exact E].
    unfold start. rewrite NP. constructor; [constructor | constructor | exact MI]. }
  revert F. clear - R KK. remember (Callstate (Internal f) nil K m) as s0. clear Heqs0.
  induction R; auto. intros. apply IHR. eapply followed_step; eauto.
Qed.

End PROOF.

(** ** Functions that stay inside the program

  No call of these ever gets to a function without a body. So no memory is allocated or released while they run, except for variables:
  they cannot use a resource after its release, or release it twice, unless it was released before the call. *)

(** The number of steps is limited, so that this always ends soon. *)

Definition most_steps : nat := 4096.

Definition stays_inside (p: program) (g: ident) : bool :=
  match (prog_defmap p)!g with
  | Some (Gfun (Internal f)) =>
      match fn_params f with nil => gets_to_end p (PTree.empty _) most_steps (start Mem.empty (Internal f)) | _ => false end
  | _ => false end.

Theorem stays_inside_right: forall p g, stays_inside p g = true ->
  exists f, (prog_defmap p)!g = Some (Gfun (Internal f)) /\ fn_params f = nil /\
  forall K m i r, is_call_cont K -> symbols_valid p m -> runs (globalenv p) K i (Callstate (Internal f) nil K m) r -> ~ goes_outside r.
Proof.
  unfold stays_inside. intros p g H. destruct ((prog_defmap p)!g) as [[[f | ] | ] | ]; try discriminate.
  destruct (fn_params f) eqn:NP; [ | discriminate]. exists f. split; auto. split; auto. intros * KK UP R.
  eapply end_right; eauto using empty_inject.
- intros x b T. rewrite PTree.gempty in T. discriminate.
- intros b b' d x J. discriminate.
Qed.

(** ** The functions of a program that never call [malloc] *)

Definition never_calls (p: program) (g: ident) : Prop :=
  forall fd, In (g, Gfun fd) (prog_defs p) -> forall K, is_call_cont K ->
  forall args m i r, symbols_valid p m -> runs (globalenv p) K i (Callstate fd args K m) r -> ~ calls_malloc r.

(** Among the functions in [l]. The number of steps is limited here too. *)

Definition among (p: program) (tm: PTree.t block * mem) (l: list ident) : PTree.t unit :=
  let idle := idle_in (idlers p) in
  fold_left (fun t g =>
    match (prog_defmap p)!g with
    | Some (Gfun (Internal f)) => if exact p (fst tm) idle (snd tm) most_steps (Internal f) then PTree.set g tt t else t
    | _ => t end) l (PTree.empty _).

Lemma among_right: forall p tm l g, idle_in (among p tm l) g = true -> exists f, (prog_defmap p)!g = Some (Gfun (Internal f)) /\
  exact p (fst tm) (idle_in (idlers p)) (snd tm) most_steps (Internal f) = true.
Proof.
  intros p tm l g. unfold among. set (idle := idle_in (idlers p)).
  set (good := exists f, (prog_defmap p)!g = Some (Gfun (Internal f)) /\ exact p (fst tm) idle (snd tm) most_steps (Internal f) = true).
  assert (G: forall l t, (idle_in t g = true -> good) ->
    idle_in (fold_left (fun t g => match (prog_defmap p)!g with
      | Some (Gfun (Internal f)) => if exact p (fst tm) idle (snd tm) most_steps (Internal f) then PTree.set g tt t else t
      | _ => t end) l t) g = true -> good).
  { induction l0 as [ | g1 l0 IH]; simpl; auto. intros t H. apply IH.
    destruct ((prog_defmap p)!g1) as [[[f | ] | ] | ] eqn:D; auto. destruct (exact _ _ _ _ _ _) eqn:E; auto.
    unfold idle_in at 1. rewrite PTree.gsspec. destruct (peq g g1); [ | exact H]. subst g1. intros _. exists f. auto. }
  apply G. unfold idle_in. rewrite PTree.gempty. discriminate.
Qed.

Definition memoryless (p: program) (l: list ident) : PTree.t unit := among p (PTree.empty _, Mem.empty) l.

Theorem memoryless_right: forall p l g, list_norepet (map fst (prog_defs p)) -> idle_in (memoryless p l) g = true -> never_calls p g.
Proof.
  intros * NR H. apply among_right in H. destruct H as (f & D & E). simpl in E. intros fd I K KK args m i r UP R.
  assert (D1: (prog_defmap p)!g = Some (Gfun fd)) by (apply prog_defmap_norepet; auto).
  assert (fd = Internal f) by congruence. subst fd. eapply exact_right; eauto using empty_inject.
- apply idlers_ok.
- intros x b T. rewrite PTree.gempty in T. discriminate.
- intros b b' d x J. discriminate.
Qed.

