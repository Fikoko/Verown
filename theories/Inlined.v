(** * Small functions as a part of their callers

  A function that says what it owns with a number in the structure is often released like this:

<<
    void drop(struct view *h) { if (h->owns) free(h->data); }

    drop(&h);            becomes            if (h.owns) free(h.data);
>>

  No signature can say this: [drop] releases [h->data] only if [h->owns] is not 0, and the caller knows whether it is. So this pass writes the body of such a function into its callers.
  The parameter [h] stands for [&h] there, and [*h] for [h]. Other variables of the function get new names.

  The command-line tool says which functions these are: those without a signature. This pass only accepts a function if its body is easy to put there. It has no variables in memory, no [goto] and no
  [return] in a loop, and it never reads a variable that it has not set: see [ren] and [flat].

  The theorem [inlined_covers] says that each run of the program is one of the new one, with the same memory and variables. It assumes nothing.
  A function of the program can call another one. So the pass is repeated, with other new names each time: see [inlined_all]. *)

From compcert Require Import Coqlib Maps Errors AST Integers Values Memory Globalenvs Events.
From compcert Require Import Smallstep Linking Ctypes Cop Clight.
From Verown Require Import Loose Plain.
Import Plain Loose.
Local Open Scope list_scope.

(** ** Arguments *)

(** What stands for a variable of the function: a variable of the caller, or an expression whose value does not change. *)

Inductive slot : Type :=
  | Renamed (x: ident)
  | Replaced (a: expr).

Definition slots : Type := PTree.t slot.

(** Values of these types do not change if they are converted to the same type. *)

Definition keeps (ty: type) : bool :=
  match ty with Tpointer _ _ | Tlong _ _ | Tint I32 _ _ => true | _ => false end.

(** A place whose address does not depend on what is in memory, and an expression whose value does not. *)

Fixpoint steady_place (q: expr) : bool :=
  match q with
  | Evar _ _ => true
  | Ederef (Etempvar _ _) _ => true
  | Efield q _ _ => steady_place q && match access_mode (typeof q) with By_copy => true | _ => false end
  | _ => false end.

Fixpoint steady (a: expr) : bool :=
  match a with
  | Econst_int _ _ | Econst_long _ _ | Etempvar _ _ => true
  | Eaddrof q _ => steady_place q
  | Evar _ ty | Ederef _ ty | Efield _ _ ty => match access_mode ty with By_reference => steady_place a | _ => false end   (**r the address of an array *)
  | Ecast a ty => steady a && keeps ty
  | _ => false end.

(** [a], converted to the type [ty]. *)

Definition coerced (a: expr) (ty: type) : expr :=
  if type_eq (typeof a) ty && keeps ty then a else
  match a with
  | Econst_int n t => match sem_cast (Vint n) t ty Mem.empty, ty with Some (Vint k), Tint _ _ _ => Econst_int k ty | _, _ => Ecast a ty end
  | _ => Ecast a ty end.

(** ** The body *)

Section BODY.

Variable V: list ident.         (**r the variables in memory of the caller *)
Variable M: slots.

Definition is_in (x: ident) (l: list ident) : bool := existsb (Pos.eqb x) l.

(** The variables [A] are set. *)

Fixpoint fine (A: list ident) (a: expr) : bool :=
  match a with
  | Etempvar y ty => is_in y A && match M!y with Some (Renamed _) => true | Some (Replaced e) => if type_eq (typeof e) ty then true else false | None => false end
  | Evar x _ => negb (is_in x V)
  | Ederef (Econst_long _ _) _ => false
  | Ederef a _ | Efield a _ _ | Eaddrof a _ | Eunop _ a _ | Ecast a _ => fine A a
  | Ebinop _ a b _ => fine A a && fine A b
  | _ => true end.

Fixpoint sub (a: expr) : expr :=
  match a with
  | Etempvar y ty => match M!y with Some (Renamed x) => Etempvar x ty | Some (Replaced e) => e | None => a end
  | Ederef a ty =>
      let d := Ederef (sub a) ty in
      match a with
      | Etempvar y _ => match M!y with Some (Replaced (Eaddrof q _)) => if type_eq (typeof q) ty then q else d | _ => d end
      | _ => d end
  | Efield a i ty => Efield (sub a) i ty
  | Eaddrof a ty => Eaddrof (sub a) ty
  | Eunop op a ty => Eunop op (sub a) ty
  | Ecast a ty => Ecast (sub a) ty
  | Ebinop op a b ty => Ebinop op (sub a) (sub b) ty
  | _ => a end.

Definition target (o: option ident) : option (option ident) :=
  match o with
  | None => Some None
  | Some x => match M!x with Some (Renamed x') => Some (Some x') | _ => None end end.

Definition more (o: option ident) (A: list ident) : list ident := match o with Some x => x :: A | None => A end.

Definition inter (A B: list ident) : list ident := filter (fun x => is_in x B) A.

(** A statement without [return], and the variables that are set after it. [b] and [c]: it may have [break] and [continue]. *)

Fixpoint ren (b c: bool) (A: list ident) (s: statement) : option (statement * list ident) :=
  match s with
  | Sskip => Some (s, A)
  | Sbreak => if b then Some (s, A) else None
  | Scontinue => if c then Some (s, A) else None
  | Sassign a1 a2 => if fine A a1 && fine A a2 then Some (Sassign (sub a1) (sub a2), A) else None
  | Sset x a => match target (Some x) with Some (Some x') => if fine A a then Some (Sset x' (sub a), x :: A) else None | _ => None end
  | Scall o g al => match target o with Some o' => if fine A g && forallb (fine A) al then Some (Scall o' (sub g) (map sub al), more o A) else None | None => None end
  | Sbuiltin o ef tys al => match target o with Some o' => if forallb (fine A) al then Some (Sbuiltin o' ef tys (map sub al), more o A) else None | None => None end
  | Ssequence s1 s2 => match ren b c A s1 with
      | Some (s1', A1) => match ren b c A1 s2 with Some (s2', A2) => Some (Ssequence s1' s2', A2) | None => None end
      | None => None end
  | Sifthenelse a s1 s2 => if fine A a then match ren b c A s1, ren b c A s2 with
      | Some (s1', A1), Some (s2', A2) => Some (Sifthenelse (sub a) s1' s2', inter A1 A2) | _, _ => None end else None
  | Sloop s1 s2 => match ren true true A s1, ren true true A s2 with Some (s1', _), Some (s2', _) => Some (Sloop s1' s2', A) | _, _ => None end
  | Sswitch a sl => if fine A a then match ren_cases c A sl with Some sl' => Some (Sswitch (sub a) sl', A) | None => None end else None
  | _ => None end
with ren_cases (c: bool) (A: list ident) (sl: labeled_statements) : option labeled_statements :=
  match sl with
  | LSnil => Some LSnil
  | LScons n s sl => match ren true c A s, ren_cases c A sl with Some (s', _), Some sl' => Some (LScons n s' sl') | _, _ => None end
  end.

Variable o: option ident.       (**r what gets the result *)
Variable ret: type.

(** [s], and after it the statements [rest], until the function returns. What comes after a condition with a [return] is written into both of its branches. *)

Fixpoint flat (n: nat) (A: list ident) (s: statement) (rest: list statement) : option statement :=
  match n with
  | O => None
  | S n =>
      match ren false false A s with
      | Some (s', A') => match rest with
          | nil => match o with None => Some s' | Some _ => None end
          | r :: rest => match flat n A' r rest with Some t => Some (Ssequence s' t) | None => None end end
      | None => match s with
          | Ssequence s1 s2 => flat n A s1 (s2 :: rest)
          | Sifthenelse a s1 s2 => if fine A a then match flat n A s1 rest, flat n A s2 rest with Some t1, Some t2 => Some (Sifthenelse (sub a) t1 t2) | _, _ => None end else None
          | Sreturn None => match o with None => Some Sskip | Some _ => None end
          | Sreturn (Some a) => if fine A a then match o with None => Some Sskip | Some x => Some (Sset x (coerced (sub a) ret)) end else None
          | _ => None end
      end
  end.

End BODY.

(** ** Calls *)

Fixpoint assigned_in (s: statement) : list ident :=
  match s with
  | Sset x _ => x :: nil
  | Scall (Some x) _ _ | Sbuiltin (Some x) _ _ _ => x :: nil
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => assigned_in s1 ++ assigned_in s2
  | Sswitch _ sl => assigned_in_cases sl
  | Slabel _ s => assigned_in s
  | _ => nil end
with assigned_in_cases (sl: labeled_statements) : list ident :=
  match sl with LSnil => nil | LScons _ s sl => assigned_in s ++ assigned_in_cases sl end.

(** The new names of a function's variables. *)

Definition names : Type := list (ident * ident).

Fixpoint new_name (N: names) (x: ident) : option ident :=
  match N with nil => None | (y, y') :: N => if peq x y then Some y' else new_name N x end.

(** What stands for the parameters [ps] if the arguments are [al], and the assignments that are needed before the body. [W]: the variables that the function changes. *)

Fixpoint bind (W: list ident) (N: names) (ps: list (ident * type)) (al: list expr) : option (slots * list (ident * expr)) :=
  match ps, al with
  | nil, nil => Some (fold_right (fun x M => PTree.set (fst x) (Renamed (snd x)) M) (PTree.empty _) N, nil)
  | (y, ty) :: ps, a :: al =>
      match bind W N ps al with
      | Some (M, l) =>
          if steady (coerced a ty) && negb (is_in y W) then Some (PTree.set y (Replaced (coerced a ty)) M, l)
          else match new_name N y with Some y' => Some (M, (y', coerced a ty) :: l) | None => None end
      | None => None end
  | _, _ => None end.

Definition setting (l: list (ident * expr)) (s: statement) : statement := fold_right (fun x s => Ssequence (Sset (fst x) (snd x)) s) s l.

(** The functions of a round, with the names. *)

Definition table : Type := PTree.t (function * names).

Definition inline (T: table) (V: list ident) (o: option ident) (g: ident) (al: list expr) : option statement :=
  if is_in g V then None else
  match T!g with
  | Some (f, N) =>
      match bind (assigned_in (fn_body f)) N (fn_params f) al with
      | Some (M, l) => option_map (setting l) (flat V M o (fn_return f) 100 (var_names (fn_params f)) (fn_body f) nil)
      | None => None end
  | None => None end.

Section REWRITE.

Variable T: table.
Variable V: list ident.

Fixpoint inl (s: statement) : statement :=
  match s with
  | Scall o (Evar g (Tfunction _ _ _)) al => match inline T V o g al with Some t => t | None => s end
  | Ssequence s1 s2 => Ssequence (inl s1) (inl s2)
  | Sifthenelse a s1 s2 => Sifthenelse a (inl s1) (inl s2)
  | Sloop s1 s2 => Sloop (inl s1) (inl s2)
  | Sswitch a sl => Sswitch a (inl_cases sl)
  | Slabel l s => Slabel l (inl s)
  | _ => s end
with inl_cases (sl: labeled_statements) : labeled_statements :=
  match sl with LSnil => LSnil | LScons c s sl => LScons c (inl s) (inl_cases sl) end.

(** The functions that are called in [s]. *)

Fixpoint calls_to (s: statement) : list ident :=
  match s with
  | Scall o (Evar g (Tfunction _ _ _)) al => match inline T V o g al with Some _ => g :: nil | None => nil end
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => calls_to s1 ++ calls_to s2
  | Sswitch _ sl => calls_to_in sl
  | Slabel _ s => calls_to s
  | _ => nil end
with calls_to_in (sl: labeled_statements) : list ident :=
  match sl with LSnil => nil | LScons _ s sl => calls_to s ++ calls_to_in sl end.

End REWRITE.

Definition new_temps (T: table) (g: ident) : list (ident * type) :=
  match T!g with
  | Some (f, N) => flat_map (fun x => match new_name N (fst x) with Some x' => (x', snd x) :: nil | None => nil end) (fn_params f ++ fn_temps f)
  | None => nil end.

Definition inline_function (T: table) (f: function) : function :=
  let V := var_names (fn_vars f) in
  {| fn_return := fn_return f; fn_callconv := fn_callconv f; fn_params := fn_params f; fn_vars := fn_vars f;
     fn_temps := fn_temps f ++ flat_map (new_temps T) (nodup peq (calls_to T V (fn_body f))); fn_body := inl T V (fn_body f) |}.

Definition inline_fundef (T: table) (fd: fundef) : fundef := match fd with Internal f => Internal (inline_function T f) | _ => fd end.

(** ** New names

  The program may not have them yet. *)

Section MENTIONS.

Variable N: PTree.t unit.

Definition is_new (x: ident) : bool := match N!x with Some _ => true | None => false end.

Fixpoint mentions (a: expr) : bool :=
  match a with
  | Etempvar x _ => is_new x
  | Ederef a _ | Efield a _ _ | Eaddrof a _ | Eunop _ a _ | Ecast a _ => mentions a
  | Ebinop _ a b _ => mentions a || mentions b
  | _ => false end.

Definition sets_new (o: option ident) : bool := match o with Some x => is_new x | None => false end.

Fixpoint mentioned (s: statement) : bool :=
  match s with
  | Sassign a b => mentions a || mentions b
  | Sset x a => is_new x || mentions a
  | Scall o g al => sets_new o || mentions g || existsb mentions al
  | Sbuiltin o _ _ al => sets_new o || existsb mentions al
  | Ssequence s1 s2 | Sloop s1 s2 => mentioned s1 || mentioned s2
  | Sifthenelse a s1 s2 => mentions a || mentioned s1 || mentioned s2
  | Sswitch a sl => mentions a || mentioned_in sl
  | Slabel _ s => mentioned s
  | Sreturn (Some a) => mentions a
  | _ => false end
with mentioned_in (sl: labeled_statements) : bool :=
  match sl with LSnil => false | LScons _ s sl => mentioned s || mentioned_in sl end.

Definition old_function (f: function) : bool :=
  forallb (fun x => negb (is_new (fst x))) (fn_params f) && negb (mentioned (fn_body f)).

End MENTIONS.

Definition round : Type := list (ident * names).

Definition new_in (r: round) : PTree.t unit :=
  fold_left (fun t x => fold_left (fun t y => PTree.set (snd y) tt t) (snd x) t) r (PTree.empty _).

Definition table_of (p: program) (r: round) : table :=
  let defs := prog_defmap p in
  fold_right (fun x t => match defs!(fst x) with
    | Some (Gfun (Internal f)) =>
        match fn_vars f with
        | nil => if list_norepet_dec peq (map snd (snd x)) then PTree.set (fst x) (f, snd x) t else t
        | _ => t end
    | _ => t end) (PTree.empty _) r.

Definition all_old (r: round) (p: program) : bool :=
  let N := new_in r in
  forallb (fun x => match snd x with Gfun (Internal f) => old_function N f | _ => true end) (prog_defs p).

Definition with_table (T: table) (p: program) : program :=
  {| prog_defs := map (transform_program_globdef (inline_fundef T)) (prog_defs p);
     prog_public := prog_public p; prog_main := prog_main p; prog_types := prog_types p;
     prog_comp_env := prog_comp_env p; prog_comp_env_eq := prog_comp_env_eq p |}.

Definition inlined (r: round) (p: program) : program :=
  match r with nil => p | _ => if all_old r p then with_table (table_of p r) p else p end.

Definition inlined_all (l: list round) (p: program) : program := fold_left (fun p r => inlined r p) l p.

(** ** Each run *)

(** *** Values *)

Section VALUES.

Variables (ge tge: genv) (N: PTree.t unit).
Hypothesis CENV: genv_cenv tge = genv_cenv ge.
Hypothesis SYMBOLS: forall x, Genv.find_symbol tge x = Genv.find_symbol ge x.

(** The variables of the caller are the same, but for the new ones. *)

Definition agree (le le': temp_env) : Prop := forall x, is_new N x = false -> le'!x = le!x.

Lemma old_eval: forall e le le' m, agree le le' ->
  (forall a v, Clight.eval_expr ge e le m a v -> mentions N a = false -> Clight.eval_expr tge e le' m a v)
  /\ (forall a b o bf, Clight.eval_lvalue ge e le m a b o bf -> mentions N a = false -> Clight.eval_lvalue tge e le' m a b o bf).
Proof.
  intros e le le' m AG. apply Clight.eval_expr_lvalue_ind; intros; simpl in *;
    repeat match goal with X: _ || _ = false |- _ => apply orb_false_iff in X; destruct X end;
    repeat match goal with X: context [genv_cenv ge] |- _ => lazymatch type of X with _ = genv_cenv ge => fail | _ => rewrite <- CENV in X end end;
    rewrite <- ?CENV; try (econstructor; eauto; fail).
- constructor. rewrite AG; auto.
- apply Clight.eval_Evar_global; auto. rewrite SYMBOLS; auto.
Qed.

Lemma old_evals: forall e le le' m al tys vl, agree le le' -> Clight.eval_exprlist ge e le m al tys vl -> existsb (mentions N) al = false ->
  Clight.eval_exprlist tge e le' m al tys vl.
Proof.
  intros * AG E. induction E; intros M; simpl in M; [constructor | ]. apply orb_false_iff in M. destruct M. econstructor; eauto.
  eapply old_eval; eauto.
Qed.

Lemma old_reads: forall e le le' m a a', agree le le' -> reads ge e le m a a' -> mentions N a = false -> reads tge e le' m a a' /\ mentions N a' = false.
Proof.
  intros * AG R.
  assert (SH: forall a n ty, mentions N a = false -> mentions N (shifted a n ty) = false) by (intros; simpl; rewrite H; reflexivity).
  induction R; intros M; simpl in M; try (apply orb_false_iff in M; destruct M as [M1 M2]; destruct (IHR1 M1), (IHR2 M2));
    try (destruct (IHR M); split; [econstructor; eauto | auto]; fail).
- split; [constructor | exact M].
- split; [ | unfold constant in H3; destruct v; inv H3; reflexivity]. eapply reads_answer; rewrite ?CENV; eauto; eapply old_eval; eauto.
- assert (MA: mentions N a = false).
  { unfold sources in H2. destruct op; try contradiction;
    [destruct (classify_add _ _) | destruct (classify_sub _ _) | | | ]; simpl in H2; try contradiction; intuition (subst; auto). }
  split; [ | auto]. eapply reads_pointer; rewrite ?CENV; eauto; eapply old_eval; eauto.
- split; [econstructor; eauto | destruct v; inv H0; reflexivity].
- split; [apply reads_address; auto | reflexivity].
- split; [apply reads_binop; auto | simpl; apply orb_false_iff; auto].
Qed.

Lemma old_reads_list: forall e le le' m al al', agree le le' -> list_forall2 (reads ge e le m) al al' -> existsb (mentions N) al = false ->
  list_forall2 (reads tge e le' m) al al' /\ existsb (mentions N) al' = false.
Proof.
  intros * AG R. induction R; intros M; simpl in M; [split; [constructor | reflexivity] | ]. apply orb_false_iff in M. destruct M as [M1 M2].
  destruct (old_reads _ _ _ _ _ _ AG H M1), (IHR M2). split; [constructor; auto | simpl; apply orb_false_iff; auto].
Qed.

(** Conversions that do not look at the memory. *)

Lemma keeps_cast: forall v ty m w, keeps ty = true -> sem_cast v ty ty m = Some w -> w = v.
Proof.
  intros * K C. unfold sem_cast in C. destruct ty as [ | [] [] | | | | | | | ]; try discriminate K; cbn in C; change Archi.ptr64 with true in C; cbn in C;
  destruct v; try discriminate C; inv C; reflexivity.
Qed.

Lemma keeps_steady: forall v t ty m m', keeps ty = true -> sem_cast v t ty m = sem_cast v t ty m'.
Proof.
  intros * K. unfold sem_cast. destruct (classify_cast t ty) eqn:C; auto.
  exfalso. unfold classify_cast in C. destruct ty as [ | [] ? | | | | | | | ]; try discriminate K; destruct t as [ | [] ? | | [] | | | | | ]; cbn in C; try discriminate C; change Archi.ptr64 with true in C; discriminate C.
Qed.

Lemma int_cast: forall n t ty m m', sem_cast (Vint n) t ty m = sem_cast (Vint n) t ty m'.
Proof. intros. unfold sem_cast. destruct (classify_cast t ty); reflexivity. Qed.

Lemma coerced_type: forall a ty, typeof (coerced a ty) = ty.
Proof.
  intros. unfold coerced. destruct (_ && _) eqn:C; [apply andb_true_iff in C; destruct C as [C _]; destruct (type_eq _ _); [auto | discriminate C] | ].
  destruct a; try reflexivity. destruct (sem_cast _ _ _ _) as [[] | ]; try reflexivity. destruct ty; reflexivity.
Qed.

Lemma coerced_value: forall g e le m a v ty w, Clight.eval_expr g e le m a v -> sem_cast v (typeof a) ty m = Some w -> Clight.eval_expr g e le m (coerced a ty) w.
Proof.
  intros * E C. unfold coerced. destruct (_ && _) eqn:K.
- apply andb_true_iff in K. destruct K as [K1 K2]. destruct (type_eq _ _) as [T | ]; [ | discriminate K1]. rewrite T in C. apply keeps_cast in C; auto. subst. exact E.
- assert (D: Clight.eval_expr g e le m (Ecast a ty) w) by (econstructor; eauto).
  destruct a; auto. inv E; [ | match goal with X: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end]. simpl typeof in C. rewrite (int_cast _ _ _ m Mem.empty) in C. rewrite C.
  destruct w; auto. destruct ty; auto. constructor.
Qed.

Lemma coerced_reads: forall g e le m a a' v ty w, reads g e le m a a' -> Clight.eval_expr g e le m a' v -> sem_cast v (typeof a) ty m = Some w ->
  exists c, reads g e le m (coerced a ty) c /\ Clight.eval_expr g e le m c w.
Proof.
  intros * R E C. pose proof (reads_type _ _ _ _ _ _ R) as T.
  assert (D: coerced a ty = a /\ typeof a = ty /\ keeps ty = true \/ coerced a ty = Ecast a ty \/ exists n t, a = Econst_int n t).
  { unfold coerced. destruct (_ && _) eqn:K; [ | destruct a; eauto]. apply andb_true_iff in K. destruct K as [K1 K2]. destruct (type_eq _ _); [auto | discriminate K1]. }
  destruct D as [(D & Y & K) | [D | (n & t & ->)]].
- exists a'. rewrite D. split; auto. rewrite Y in C. apply keeps_cast in C; auto. subst. exact E.
- exists (Ecast a' ty). rewrite D. split; [constructor; auto | econstructor; [eauto | rewrite T; exact C]].
- inv R. exists (coerced (Econst_int n t) ty). split; [constructor | ]. eapply coerced_value; eauto.
Qed.

(** An expression that is [steady] keeps its value. *)

Lemma steady_keeps: forall e le le' m m', agree le le' ->
  (forall a v, Clight.eval_expr ge e le m a v -> mentions N a = false ->
     (steady a = true -> Clight.eval_expr tge e le' m' a v)
     /\ (steady_place a = true -> access_mode (typeof a) = By_copy \/ access_mode (typeof a) = By_reference -> Clight.eval_expr tge e le' m' a v))
  /\ (forall a b o bf, Clight.eval_lvalue ge e le m a b o bf -> mentions N a = false -> steady_place a = true -> Clight.eval_lvalue tge e le' m' a b o bf).
Proof.
  intros e le le' m m' AG. apply Clight.eval_expr_lvalue_ind; intros; simpl in *; try (split; intros; discriminate);
    try (split; intros SX; [ | discriminate SX]); try (econstructor; eauto; fail); try discriminate.
- constructor. rewrite AG; auto.
- apply andb_true_iff in SX. destruct SX as [S1 S2]. destruct (H0 H2) as [X _]. econstructor; eauto. erewrite keeps_steady; eauto.
- specialize (H0 H2).
  assert (BOTH: steady_place a = true -> access_mode (typeof a) = By_copy \/ access_mode (typeof a) = By_reference -> Clight.eval_expr tge e le' m' a v).
  { intros SX AM. inv H1; try (destruct AM; congruence).
    - eapply Clight.eval_Elvalue; [auto | apply deref_loc_reference; auto].
    - eapply Clight.eval_Elvalue; [auto | apply deref_loc_copy; auto].
    - exfalso. match goal with X: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv X end. match goal with X: _ = typeof a |- _ => rewrite <- X in AM end. unfold access_mode in AM.
      destruct sz; repeat match goal with X: signedness |- _ => destruct X end; try destruct (zlt _ _) in AM; destruct AM; discriminate. }
  split; [ | exact BOTH]. intros SX. destruct a; simpl in SX; try discriminate SX; try (inv H; fail);
  (destruct (access_mode _) eqn:AM in SX; try discriminate SX; apply BOTH; [exact SX | right; exact AM]).
- apply Clight.eval_Evar_global; auto. rewrite SYMBOLS; auto.
- destruct a; try discriminate. inv H; [ | match goal with X: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
  constructor. constructor. rewrite AG; auto.
- apply andb_true_iff in H5. destruct H5 as [S1 S2]. destruct (access_mode (typeof a)) eqn:AM; try discriminate S2. destruct (H0 H4) as [_ X].
  rewrite <- CENV in *. eapply Clight.eval_Efield_struct; eauto.
- apply andb_true_iff in H5. destruct H5 as [S1 S2]. destruct (access_mode (typeof a)) eqn:AM; try discriminate S2. destruct (H0 H4) as [_ X].
  rewrite <- CENV in *. eapply Clight.eval_Efield_union; eauto.
Qed.

(** *** The expressions of the function *)

Section SUB.

Variables (V: list ident) (M: slots) (e: env).
Hypothesis OUT: forall x, is_in x V = false -> e!x = None.

Definition stands (le': temp_env) (s: option slot) (v: option val) : Prop :=
  match s with
  | Some (Renamed x) => le'!x = v
  | Some (Replaced a) => exists w, v = Some w /\ forall m, Clight.eval_expr tge e le' m a w
  | None => False end.

(** [le] has the variables of the function, and [le'] those of the caller in the new program. *)

Definition inside (A: list ident) (le le': temp_env) : Prop := forall y, In y A -> stands le' (M!y) (le!y).

Lemma is_in_right: forall x l, is_in x l = true <-> In x l.
Proof.
  intros. unfold is_in. rewrite existsb_exists. split; [intros (y & I & E); apply Pos.eqb_eq in E; subst; auto | intros I; exists x; split; auto; apply Pos.eqb_refl].
Qed.

Lemma sub_type: forall A a, fine V M A a = true -> typeof (sub M a) = typeof a.
Proof.
  intros A. destruct a; intros F; try reflexivity; simpl in *.
- apply andb_true_iff in F. destruct F as [_ F]. destruct (M!i) as [[x | a] | ]; try reflexivity. destruct (type_eq _ _); [auto | discriminate F].
- destruct a; try reflexivity. destruct (M!i) as [[x | []] | ]; try reflexivity. destruct (type_eq _ _); auto.
Qed.

Lemma sub_eval: forall A le le' m, inside A le le' ->
  (forall a v, Clight.eval_expr ge empty_env le m a v -> fine V M A a = true -> Clight.eval_expr tge e le' m (sub M a) v)
  /\ (forall a b o bf, Clight.eval_lvalue ge empty_env le m a b o bf -> fine V M A a = true -> Clight.eval_lvalue tge e le' m (sub M a) b o bf).
Proof.
  intros A le le' m IN. apply Clight.eval_expr_lvalue_ind; intros.
- constructor.
- constructor.
- constructor.
- constructor.
- simpl in *. apply andb_true_iff in H0. destruct H0 as [I F]. apply is_in_right in I. pose proof (IN _ I) as X. unfold stands in X. rewrite H in X.
  destruct (M!id) as [[x | a] | ]; [constructor; exact X | | contradiction]. destruct X as (w & E & X). inv E. apply X.
- simpl. constructor. apply H0. exact H1.
- simpl in *. pose proof (sub_type _ _ H2) as T. econstructor; eauto. rewrite T. exact H1.
- simpl in *. apply andb_true_iff in H4. destruct H4 as [F1 F2]. pose proof (sub_type _ _ F1) as T1. pose proof (sub_type _ _ F2) as T2. econstructor; eauto. rewrite T1, T2, CENV. exact H3.
- simpl in *. pose proof (sub_type _ _ H2) as T. econstructor; eauto. rewrite T. exact H1.
- simpl. rewrite <- CENV. constructor.
- simpl. rewrite <- CENV. constructor.
- pose proof (sub_type _ _ H2) as T. eapply Clight.eval_Elvalue; [apply H0; exact H2 | rewrite T; exact H1].
- unfold empty_env in H. rewrite PTree.gempty in H. discriminate H.
- simpl in *. apply Clight.eval_Evar_global; [apply OUT; apply negb_true_iff; exact H1 | rewrite SYMBOLS; exact H0].
- assert (F: fine V M A a = true) by (simpl in H1; destruct a; auto; discriminate H1). specialize (H0 F).
  assert (D: Clight.eval_lvalue tge e le' m (Ederef (sub M a) ty) l ofs Full) by (constructor; exact H0).
  cbn [sub]. destruct a; auto. destruct (M!i) as [[x | []] | ] eqn:MI; auto. destruct (type_eq _ _); auto.
  simpl in H0. rewrite MI in H0. inv H0; [assumption | ]. match goal with X: Clight.eval_lvalue _ _ _ _ (Eaddrof _ _) _ _ _ |- _ => inv X end.
- simpl in H4. pose proof (sub_type _ _ H4) as T. simpl. rewrite <- CENV in *. eapply Clight.eval_Efield_struct; eauto. rewrite T. eassumption.
- simpl in H4. pose proof (sub_type _ _ H4) as T. simpl. rewrite <- CENV in *. eapply Clight.eval_Efield_union; eauto. rewrite T. eassumption.
Qed.

Lemma sub_reads: forall A le le' m a a', inside A le le' -> reads ge empty_env le m a a' -> fine V M A a = true ->
  exists a1, reads tge e le' m (sub M a) a1
    /\ (forall v, Clight.eval_expr ge empty_env le m a' v -> Clight.eval_expr tge e le' m a1 v)
    /\ (forall b o bf, Clight.eval_lvalue ge empty_env le m a' b o bf -> Clight.eval_lvalue tge e le' m a1 b o bf).
Proof.
  intros * IN R.
  assert (LV: forall a a1, typeof a1 = typeof a -> (forall b o bf, Clight.eval_lvalue ge empty_env le m a b o bf -> Clight.eval_lvalue tge e le' m a1 b o bf) ->
    forall v, (exists b o bf, Clight.eval_lvalue ge empty_env le m a b o bf /\ deref_loc (typeof a) m b o bf v) -> Clight.eval_expr tge e le' m a1 v).
  { intros a0 a1 T L v (b & o & bf & X & Y). eapply Clight.eval_Elvalue; eauto. rewrite T. exact Y. }
  assert (CO: forall v ty c w, constant v ty = Some c -> Clight.eval_expr ge empty_env le m c w -> Clight.eval_expr tge e le' m c w).
  { intros * C E. unfold constant in C. destruct v; inv C; inv E; try constructor; match goal with X: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end. }
  induction R; intros F.
- exists (sub M a). split; [constructor | ]. destruct (sub_eval A le le' m IN) as [X Y]. split; auto.
- simpl in F. apply andb_true_iff in F. destruct F as [F1 F2]. destruct (IHR1 F1) as (b1 & S1 & E1 & _). destruct (IHR2 F2) as (b2 & S2 & E2 & _).
  exists c. split; [ | split; [intros; eapply CO; eauto | intros * X; unfold constant in H3; destruct v; inv H3; inv X]].
  simpl. eapply reads_answer; [exact S1 | eauto | exact S2 | eauto | rewrite (sub_type _ _ F1), (sub_type _ _ F2), CENV; eassumption | rewrite (sub_type _ _ F1), (sub_type _ _ F2); eassumption | assumption].
- simpl in F. apply andb_true_iff in F. destruct F as [F1 F2]. destruct (IHR1 F1) as (b1 & S1 & E1 & _). destruct (IHR2 F2) as (b2 & S2 & E2 & _).
  assert (X: exists b, In b (sources op (typeof a1) (typeof a2) b1 b2) /\ (forall v, Clight.eval_expr ge empty_env le m a v -> Clight.eval_expr tge e le' m b v)).
  { unfold sources in H2 |- *. destruct op; try contradiction;
    [destruct (classify_add _ _) | destruct (classify_sub _ _) | | | ]; simpl in H2; try contradiction; intuition (subst; simpl; eauto 6). }
  destruct X as (b & I & EB).
  assert (SE: forall v, Clight.eval_expr ge empty_env le m (shifted a n ty) v -> Clight.eval_expr tge e le' m (shifted b n ty) v).
  { unfold shifted. intros w X. inv X; [ | match goal with Z: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Z end].
    match goal with Z: Clight.eval_expr _ _ _ _ (Eaddrof _ _) _ |- _ => inv Z; [ | match goal with Y: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Y end] end.
    match goal with Z: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Z end.
    match goal with Z: Clight.eval_expr _ _ _ _ (Econst_long _ _) _ |- _ => inv Z; [ | match goal with Y: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Y end] end.
    econstructor; [constructor; constructor; eauto | constructor | rewrite CENV; eassumption]. }
  exists (shifted b n ty). split; [ | split; [exact SE | intros * X; inv X]].
  simpl. eapply reads_pointer; [exact S1 | eauto | exact S2 | eauto | rewrite (sub_type _ _ F1), (sub_type _ _ F2), CENV; eassumption | rewrite (sub_type _ _ F1), (sub_type _ _ F2); exact I | apply SE; eassumption | rewrite (sub_type _ _ F1), (sub_type _ _ F2); eassumption].
- discriminate F.
- discriminate F.
- simpl in F. apply andb_true_iff in F. destruct F as [F1 F2]. destruct (IHR1 F1) as (b1 & S1 & E1 & _). destruct (IHR2 F2) as (b2 & S2 & E2 & _).
  exists (Ebinop op b1 b2 ty). split; [apply reads_binop; auto | ]. split; [ | intros * X; inv X].
  intros w X. inv X; [ | match goal with Z: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Z end]. econstructor; eauto.
  rewrite (reads_type _ _ _ _ _ _ S1), (reads_type _ _ _ _ _ _ S2), (sub_type _ _ F1), (sub_type _ _ F2), CENV, <- (reads_type _ _ _ _ _ _ R1), <- (reads_type _ _ _ _ _ _ R2). assumption.
- simpl in F. destruct (IHR F) as (b1 & S1 & E1 & _). exists (Eunop op b1 ty). split; [apply reads_unop; auto | ]. split; [ | intros * X; inv X].
  intros w X. inv X; [ | match goal with Z: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Z end]. econstructor; eauto.
  rewrite (reads_type _ _ _ _ _ _ S1), (sub_type _ _ F), <- (reads_type _ _ _ _ _ _ R). assumption.
- simpl in F. destruct (IHR F) as (b1 & S1 & E1 & _). exists (Ecast b1 ty). split; [apply reads_cast; auto | ]. split; [ | intros * X; inv X].
  intros w X. inv X; [ | match goal with Z: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Z end]. econstructor; eauto.
  rewrite (reads_type _ _ _ _ _ _ S1), (sub_type _ _ F), <- (reads_type _ _ _ _ _ _ R). assumption.
- simpl in F. destruct (IHR F) as (b1 & S1 & _ & E1). exists (Eaddrof b1 ty). split; [apply reads_addrof; auto | ]. split; [ | intros * X; inv X].
  intros w X. inv X; [ | match goal with Z: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Z end]. constructor; auto.
- assert (F1: fine V M A a = true) by (simpl in F; destruct a; auto; discriminate F).
  destruct (IHR F1) as (b1 & S1 & E1 & _).
  assert (D: exists a1, reads tge e le' m (sub M (Ederef a ty)) a1 /\ typeof a1 = ty /\ forall b o bf, Clight.eval_lvalue ge empty_env le m (Ederef a' ty) b o bf -> Clight.eval_lvalue tge e le' m a1 b o bf).
  { assert (D1: reads tge e le' m (Ederef (sub M a) ty) (Ederef b1 ty)) by (apply reads_deref; auto).
    assert (D2: forall b o bf, Clight.eval_lvalue ge empty_env le m (Ederef a' ty) b o bf -> Clight.eval_lvalue tge e le' m (Ederef b1 ty) b o bf) by (intros * X; inv X; constructor; auto).
    cbn [sub]. destruct a; try (exists (Ederef b1 ty); auto; fail). destruct (M!i) as [[x | q] | ] eqn:MI; try (exists (Ederef b1 ty); auto; fail). destruct q as [ | | | | | | | q t1 | | | | | | ]; try (exists (Ederef b1 ty); auto; fail). destruct (type_eq _ _) as [T | ]; [ | exists (Ederef b1 ty); auto].
    exists q. split; [constructor | split; [exact T | ]]. intros * X. inv R. destruct (sub_eval A le le' m IN) as [_ Y].
    specialize (Y _ _ _ _ X F). cbn [sub] in Y. rewrite MI in Y. destruct (type_eq _ _); [exact Y | contradiction]. }
  destruct D as (a1 & D1 & D2 & D3). exists a1. split; [exact D1 | split; [ | exact D3]].
  intros v X. apply (LV (Ederef a' ty)); auto. inv X. eauto.
- simpl in F. destruct (IHR F) as (b1 & S1 & E1 & _). exists (Efield b1 i ty). split; [apply reads_field; auto | ].
  assert (L: forall b o bf, Clight.eval_lvalue ge empty_env le m (Efield a' i ty) b o bf -> Clight.eval_lvalue tge e le' m (Efield b1 i ty) b o bf).
  { assert (T: typeof b1 = typeof a') by (rewrite (reads_type _ _ _ _ _ _ S1), (sub_type _ _ F), <- (reads_type _ _ _ _ _ _ R); reflexivity).
    intros * X. inv X; rewrite <- CENV in *; [eapply Clight.eval_Efield_struct | eapply Clight.eval_Efield_union]; eauto; rewrite T; eassumption. }
  split; [ | exact L]. intros v X. apply (LV (Efield a' i ty)); auto. inv X. eauto.
Qed.

Lemma sub_reads_list: forall A le le' m al al' tys vl, inside A le le' -> list_forall2 (reads ge empty_env le m) al al' -> forallb (fine V M A) al = true ->
  Clight.eval_exprlist ge empty_env le m al' tys vl ->
  exists al1, list_forall2 (reads tge e le' m) (map (sub M) al) al1 /\ Clight.eval_exprlist tge e le' m al1 tys vl.
Proof.
  intros * IN R. revert tys vl. induction R; intros tys vl F E; simpl in F; [inv E; exists nil; split; constructor | ].
  apply andb_true_iff in F. destruct F as [F1 F2]. inv E. destruct (IHR _ _ F2 ltac:(eassumption)) as (cl & X & Y). destruct (sub_reads _ _ _ _ _ _ IN H F1) as (b0 & S1 & E1 & _).
  exists (b0 :: cl). split; [constructor; auto | ]. econstructor; eauto. rewrite (reads_type _ _ _ _ _ _ S1), (sub_type _ _ F1), <- (reads_type _ _ _ _ _ _ H). assumption.
Qed.

End SUB.

End VALUES.

(** *** Names *)

Lemma new_name_in: forall Nm y x, new_name Nm y = Some x -> In (y, x) Nm.
Proof. induction Nm as [ | [y0 x0] Nm IH]; simpl; intros y x E; [discriminate | ]. destruct (peq y y0); [inv E; auto | right; auto]. Qed.

Lemma new_name_one: forall Nm, list_norepet (map snd Nm) -> forall y1 y2 x, new_name Nm y1 = Some x -> new_name Nm y2 = Some x -> y1 = y2.
Proof.
  intros Nm R y1 y2 x E1 E2. apply new_name_in in E1. apply new_name_in in E2. induction Nm as [ | [y0 x0] Nm IH]; [contradiction | ].
  simpl in R. inv R. destruct E1 as [E1 | E1], E2 as [E2 | E2]; try (inv E1); try (inv E2); auto;
  exfalso; match goal with X: ~ In _ _ |- _ => apply X end; [apply (in_map snd) in E2; exact E2 | apply (in_map snd) in E1; exact E1].
Qed.

Lemma base_slots: forall Nm y, (fold_right (fun x M => PTree.set (fst x) (Renamed (snd x)) M) (PTree.empty _) Nm)!y = option_map Renamed (new_name Nm y).
Proof. induction Nm as [ | [y0 x0] Nm IH]; simpl; intros y; [apply PTree.gempty | ]. rewrite PTree.gsspec. destruct (peq y y0); auto. Qed.

Lemma coerced_old: forall N a ty, mentions N a = false -> mentions N (coerced a ty) = false.
Proof.
  intros. unfold coerced. destruct (_ && _); auto. destruct a; auto. destruct (sem_cast _ _ _ _) as [[] | ]; auto. destruct ty; auto.
Qed.

(** What stands for the variables of a function: different new names, or expressions of the caller. *)

Record right (N: PTree.t unit) (M: slots) : Prop := mk_right {
  one_name: forall y1 y2 x, M!y1 = Some (Renamed x) -> M!y2 = Some (Renamed x) -> y1 = y2;
  name_new: forall y x, M!y = Some (Renamed x) -> is_new N x = true;
  value_old: forall y a, M!y = Some (Replaced a) -> mentions N a = false /\ steady a = true
}.

Lemma bind_slots: forall W Nm ps al M l, bind W Nm ps al = Some (M, l) ->
  forall N, existsb (mentions N) al = false ->
  (forall y x, M!y = Some (Renamed x) -> new_name Nm y = Some x) /\ (forall y a, M!y = Some (Replaced a) -> mentions N a = false /\ steady a = true).
Proof.
  induction ps as [ | [y ty] ps IH]; intros [ | a al] M l B N O; try discriminate B; simpl in B.
- inv B. split; intros * E; rewrite base_slots in E; destruct (new_name Nm y); inv E; auto.
- simpl in O. apply orb_false_iff in O. destruct O as [O1 O2]. destruct (bind W Nm ps al) as [[M0 l0] | ] eqn:B0; [ | discriminate B].
  destruct (IH _ _ _ B0 _ O2) as [X Y]. destruct (_ && _) eqn:C.
  + apply andb_true_iff in C. destruct C as [C _]. inv B. split; intros y1 z E; rewrite PTree.gsspec in E; destruct (peq y1 y); eauto; inv E. split; [apply coerced_old; auto | auto].
  + destruct (new_name Nm y); inv B. auto.
Qed.

Lemma bind_right: forall W Nm ps al M l N, bind W Nm ps al = Some (M, l) -> existsb (mentions N) al = false ->
  list_norepet (map snd Nm) -> (forall y x, In (y, x) Nm -> is_new N x = true) -> right N M.
Proof.
  intros * B O R NW. destruct (bind_slots _ _ _ _ _ _ B _ O) as [X Y]. split; auto.
- intros * E1 E2. eapply new_name_one; eauto.
- intros * E. eapply NW, new_name_in; eauto.
Qed.

(** *** No labels *)

Lemma ren_label: forall V M l s b c A s' A' k, ren V M b c A s = Some (s', A') -> find_label l s' k = None
with ren_cases_label: forall V M l sl c A sl' k, ren_cases V M c A sl = Some sl' -> find_label_ls l sl' k = None.
Proof.
- intros V M l. induction s; intros * E; simpl in E; try discriminate E;
  repeat match type of E with
  | (if ?x then _ else _) = _ => destruct x; try discriminate E
  | match ren _ _ _ _ ?A ?s with _ => _ end = _ => let R := fresh "R" in destruct (ren V M _ _ A s) as [[] | ] eqn:R; try discriminate E
  | match ren_cases _ _ _ _ _ with _ => _ end = _ => let R := fresh "R" in destruct (ren_cases V M _ _ _) as [ | ] eqn:R; try discriminate E
  | match ?x with _ => _ end = _ => destruct x; try discriminate E
  end; inv E; simpl; auto.
  + erewrite IHs1 by eauto. eauto.
  + erewrite IHs1 by eauto. eauto.
  + erewrite IHs1 by eauto. eauto.
  + eapply ren_cases_label; eauto.
- intros V M l. induction sl; intros * E; simpl in E; [inv E; reflexivity | ].
  destruct (ren V M true c A s) as [[] | ] eqn:R; [ | discriminate E]. destruct (ren_cases V M c A sl) eqn:R2; [ | discriminate E]. inv E.
  simpl. erewrite ren_label by eauto. eauto.
Qed.

Lemma flat_label: forall V M o ret l n A s rest t k, flat V M o ret n A s rest = Some t -> find_label l t k = None.
Proof.
  intros V M o ret l. induction n; intros * E; simpl in E; [discriminate E | ]. destruct (ren V M false false A s) as [[s' A'] | ] eqn:R.
- destruct rest as [ | r rest]; [destruct o; inv E; eapply ren_label; eauto | ]. destruct (flat V M o ret n A' r rest) eqn:F; inv E. simpl. erewrite ren_label by eauto. eauto.
- destruct s; try discriminate E; eauto.
  + destruct (fine _ _ _ _); [ | discriminate E]. destruct (flat V M o ret n A s1 rest) eqn:F1; [ | discriminate E]. destruct (flat V M o ret n A s2 rest) eqn:F2; inv E.
    simpl. erewrite IHn by eauto. eauto.
  + destruct o0; [destruct (fine _ _ _ _); [ | discriminate E] | ]; destruct o; inv E; reflexivity.
Qed.

Lemma inline_label: forall T V o g al t l k, inline T V o g al = Some t -> find_label l t k = None.
Proof.
  unfold inline. intros * E. destruct (is_in g V); [discriminate E | ]. destruct (T!g) as [[f Nm] | ]; [ | discriminate E]. destruct (bind _ _ _ _) as [[M x] | ]; [ | discriminate E].
  destruct (flat _ _ _ _ _ _ _ _) eqn:F; [ | discriminate E]. inv E. unfold setting. induction x as [ | y x IH]; simpl; [eapply flat_label; eauto | exact IH].
Qed.

(** *** The program *)

Section INLINED.

Variable p: program.
Variable T: table.
Variable N: PTree.t unit.

Hypothesis OLD: forall id f, In (id, Gfun (Internal f)) (prog_defs p) -> old_function N f = true.
Hypothesis TABLE: forall g f Nm, T!g = Some (f, Nm) ->
  (prog_defmap p)!g = Some (Gfun (Internal f)) /\ fn_vars f = nil /\ list_norepet (map snd Nm) /\ forall y x, In (y, x) Nm -> is_new N x = true.

Local Notation ge := (globalenv p).
Local Notation tge := (globalenv (with_table T p)).
Local Notation fdef := (inline_fundef T).
Local Notation new := (inline_function T).

Lemma progmatch: match_program (fun _ f tf => tf = fdef f) eq (program_of_program p) (program_of_program (with_table T p)).
Proof. exact (match_transform_program fdef (program_of_program p)). Qed.

Lemma same_symbols: forall x, Genv.find_symbol tge x = Genv.find_symbol ge x.
Proof. exact (Genv.find_symbol_transf progmatch). Qed.

Definition same_alloc := keep_alloc ge tge eq_refl.
Definition same_assign := keep_assign ge tge eq_refl.

Lemma same_type: forall fd, type_of_fundef (fdef fd) = type_of_fundef fd.
Proof. destruct fd; reflexivity. Qed.

Lemma same_received: forall fd tys vl, received (fdef fd) tys vl = received fd tys vl.
Proof. destruct fd; reflexivity. Qed.

Lemma find_same: forall vf fd, Genv.find_funct ge vf = Some fd -> Genv.find_funct tge vf = Some (fdef fd).
Proof. intros * F. exact (Genv.find_funct_transf progmatch _ F). Qed.

Definition vars_of (f: function) : list ident := var_names (fn_vars f).

(** The variables in memory are those of the function. *)

Definition outer (f: function) (e: env) : Prop := forall x, is_in x (vars_of f) = false -> e!x = None.

Lemma alloc_outer: forall g e m l e' m', alloc_variables g e m l e' m' -> forall x, is_in x (var_names l) = false -> e'!x = e!x.
Proof.
  induction 1; intros x I; auto. simpl in I. apply orb_false_iff in I. destruct I as [I1 I2]. apply Pos.eqb_neq in I1.
  rewrite IHalloc_variables by auto. apply PTree.gso. auto.
Qed.

Lemma undef_temps_old: forall l1 l2 x, (forall y, In y (map fst l2) -> is_new N y = true) -> is_new N x = false ->
  (create_undef_temps (l1 ++ l2))!x = (create_undef_temps l1)!x.
Proof.
  induction l1 as [ | [y ty] l1 IH]; intros l2 x NW O; simpl.
- rewrite PTree.gempty. induction l2 as [ | [y ty] l2 IH2]; simpl; [apply PTree.gempty | ]. rewrite PTree.gso; [apply IH2; intros; apply NW; simpl; auto | ].
  intros <-. rewrite (NW x) in O; [discriminate O | simpl; auto].
- rewrite !PTree.gsspec. destruct (peq x y); auto.
Qed.

Lemma bind_temps_agree: forall ps vl le le1 le2, bind_parameter_temps ps vl le = Some le1 -> agree N le le2 ->
  exists le3, bind_parameter_temps ps vl le2 = Some le3 /\ agree N le1 le3.
Proof.
  induction ps as [ | [y ty] ps IH]; intros [ | v vl] * B A; simpl in *; try discriminate B; [inv B; eauto | ].
  eapply IH; [exact B | ]. intros x O. rewrite !PTree.gsspec. destruct (peq x y); auto.
Qed.

Lemma new_temps_new: forall V s y, In y (map fst (flat_map (new_temps T) (nodup peq (calls_to T V s)))) -> is_new N y = true.
Proof.
  intros * I. apply in_map_iff in I. destruct I as ([y1 ty] & <- & I). apply in_flat_map in I. destruct I as (g & _ & I). unfold new_temps in I.
  destruct (T!g) as [[f Nm] | ] eqn:TG; [ | contradiction]. apply in_flat_map in I. destruct I as ([z tz] & _ & I). simpl in I.
  destruct (new_name Nm z) eqn:NN; [ | contradiction]. destruct I as [I | []]. inv I. destruct (TABLE _ _ _ TG) as (_ & _ & _ & X). eapply X, new_name_in; eauto.
Qed.

Lemma entry_agree: forall f vargs m e le m1, old_function N f = true -> function_entry2 ge f vargs m e le m1 ->
  exists le', function_entry2 tge (new f) vargs m e le' m1 /\ agree N le le' /\ outer f e.
Proof.
  intros * O E. inv E. unfold old_function in O. apply andb_true_iff in O. destruct O as [O _]. rewrite forallb_forall in O.
  match goal with X: bind_parameter_temps _ _ _ = Some _ |- _ => eapply bind_temps_agree with (le2 := create_undef_temps (fn_temps (new f))) in X end.
  - match goal with X: exists _, _ |- _ => destruct X as (le' & B & AG) end. exists le'. split; [ | split; [exact AG | ]].
    + constructor; auto; [ | apply same_alloc; auto]. simpl. intros x y I1 I2 <-. unfold var_names in I2. rewrite map_app in I2. apply in_app_or in I2.
      destruct I2 as [I2 | I2]; [match goal with X: list_disjoint _ _ |- _ => exact (X x x I1 I2 eq_refl) end | ].
      apply new_temps_new in I2. apply in_map_iff in I1. destruct I1 as (z & <- & I1). specialize (O _ I1). rewrite I2 in O. discriminate O.
    + intros x I. erewrite alloc_outer by eauto. apply PTree.gempty.
  - intros x OX. simpl. apply undef_temps_old; auto. intros y I. eapply new_temps_new; eauto.
Qed.

(** *** What comes next *)

Definition stack (l: list statement) (k: cont) : cont := fold_right Kseq k l.

(** In the body of a function that is written into its caller: [k0] is what comes after the call, and [k1] is what comes after it in the new program. *)

Definition renamed (V: list ident) (M: slots) (b c: bool) (A: list ident) (s s': statement) (A': list ident) : Prop :=
  ren V M b c A s = Some (s', A')
  \/ b = true /\ A' = A /\ exists sl sl', ren_cases V M c A sl = Some sl' /\ s = seq_of_labeled_statement sl /\ s' = seq_of_labeled_statement sl'.

(** [inner b c A D k k']: [k] goes on where the variables [A] are set. After [break] and [continue], those of [D] are needed. *)

Inductive inner (V: list ident) (M: slots) (o: option ident) (ret: type) (k0 k1: cont) : bool -> bool -> list ident -> list ident -> cont -> cont -> Prop :=
  | in_end: forall A, o = None -> inner V M o ret k0 k1 false false A nil k0 k1
  | in_rest: forall n A r rest t, flat V M o ret n A r rest = Some t -> inner V M o ret k0 k1 false false A nil (Kseq r (stack rest k0)) (Kseq t k1)
  | in_seq: forall b c A D s s' A1 A2 k k', renamed V M b c A s s' A1 -> incl A2 A1 -> incl D A -> inner V M o ret k0 k1 b c A2 D k k' -> inner V M o ret k0 k1 b c A D (Kseq s k) (Kseq s' k')
  | in_loop1: forall b c A B D s1 s2 s1' s2' A1 A2 k k', ren V M true true A s1 = Some (s1', A1) -> ren V M true true A s2 = Some (s2', A2) -> incl D A -> incl B A -> inner V M o ret k0 k1 b c B D k k' ->
      inner V M o ret k0 k1 true true A A (Kloop1 s1 s2 k) (Kloop1 s1' s2' k')
  | in_loop2: forall b c A B D s1 s2 s1' s2' A1 A2 k k', ren V M true true A s1 = Some (s1', A1) -> ren V M true true A s2 = Some (s2', A2) -> incl D A -> incl B A -> inner V M o ret k0 k1 b c B D k k' ->
      inner V M o ret k0 k1 true true A A (Kloop2 s1 s2 k) (Kloop2 s1' s2' k')
  | in_switch: forall b c A B D k k', incl D A -> incl B A -> inner V M o ret k0 k1 b c B D k k' -> inner V M o ret k0 k1 true c A A (Kswitch k) (Kswitch k').

Definition goes_on (s: statement) (A1 A2: list ident) : Prop := s = Sbreak \/ s = Scontinue \/ incl A2 A1.

Inductive after : list ident -> cont -> cont -> Prop :=
  | after_stop: forall V, after V Kstop Kstop
  | after_seq: forall V s k k', after V k k' -> after V (Kseq s k) (Kseq (inl T V s) k')
  | after_loop1: forall V s1 s2 k k', after V k k' -> after V (Kloop1 s1 s2 k) (Kloop1 (inl T V s1) (inl T V s2) k')
  | after_loop2: forall V s1 s2 k k', after V k k' -> after V (Kloop2 s1 s2 k) (Kloop2 (inl T V s1) (inl T V s2) k')
  | after_switch: forall V k k', after V k k' -> after V (Kswitch k) (Kswitch k')
  | after_call: forall V o f e le le' k k', outer f e -> agree N le le' -> after (vars_of f) k k' -> after V (Kcall o f e le k) (Kcall o (new f) e le' k')
  | after_inside: forall V o2 o2' g leg ki ki' M o f e le le' k k' b c A A1 D, outer f e -> agree N le le' -> right N M -> after (vars_of f) k k' ->
      target M o2 = Some o2' -> incl A1 (more o2 A) -> incl D A -> inside tge M e A leg le' ->
      inner (vars_of f) M o (fn_return g) (Kcall o f e le k) k' b c A1 D ki ki' ->
      after V (Kcall o2 g empty_env leg ki) (Kcall o2' (new f) e le' ki').

Inductive related : state -> state -> Prop :=
  | rel_at: forall f s k k' e le le' m, outer f e -> agree N le le' -> after (vars_of f) k k' ->
      related (State f s k e le m) (State (new f) (inl T (vars_of f) s) k' e le' m)
  | rel_enter: forall f o g gf Nm al al' tys vl t k k' e le le' m, outer f e -> agree N le le' -> after (vars_of f) k k' ->
      T!g = Some (gf, Nm) -> inline T (vars_of f) o g al = Some t -> existsb (mentions N) al = false ->
      list_forall2 (reads ge e le m) al al' -> Clight.eval_exprlist ge e le m al' tys vl -> tys = map snd (fn_params gf) ->
      related (Callstate (Internal gf) vl (Kcall o f e le k) m) (State (new f) t k' e le' m)
  | rel_ren: forall f g s s' ki ki' leg M o k k' e le le' m b c A A1 A2 D, outer f e -> agree N le le' -> right N M -> after (vars_of f) k k' ->
      renamed (vars_of f) M b c A s s' A1 -> goes_on s A1 A2 -> incl D A -> inside tge M e A leg le' ->
      inner (vars_of f) M o (fn_return g) (Kcall o f e le k) k' b c A2 D ki ki' ->
      related (State g s ki empty_env leg m) (State (new f) s' ki' e le' m)
  | rel_flat: forall f g s rest t leg M o k k' e le le' m n A, outer f e -> agree N le le' -> right N M -> after (vars_of f) k k' ->
      flat (vars_of f) M o (fn_return g) n A s rest = Some t -> inside tge M e A leg le' ->
      related (State g s (stack rest (Kcall o f e le k)) empty_env leg m) (State (new f) t k' e le' m)
  | rel_back: forall f v o k k' e le le' m, outer f e -> agree N (set_opttemp o v le) le' -> after (vars_of f) k k' ->
      related (Returnstate v (Kcall o f e le k) m) (State (new f) Sskip k' e le' m)
  | rel_call: forall fd args k k' m, (match fd with Internal f => old_function N f = true | _ => True end) -> (forall V, after V k k') -> related (Callstate fd args k m) (Callstate (fdef fd) args k' m)
  | rel_return: forall v k k' m, (forall V, after V k k') -> related (Returnstate v k m) (Returnstate v k' m).

(** The statements that wait are old, too. *)

Inductive old_cont : cont -> Prop :=
  | old_stop: old_cont Kstop
  | old_seq: forall s k, mentioned N s = false -> old_cont k -> old_cont (Kseq s k)
  | old_loop1: forall s1 s2 k, mentioned N s1 = false -> mentioned N s2 = false -> old_cont k -> old_cont (Kloop1 s1 s2 k)
  | old_loop2: forall s1 s2 k, mentioned N s1 = false -> mentioned N s2 = false -> old_cont k -> old_cont (Kloop2 s1 s2 k)
  | old_switch: forall k, old_cont k -> old_cont (Kswitch k)
  | old_call: forall o f e le k, sets_new N o = false -> mentioned N (fn_body f) = false -> old_cont k -> old_cont (Kcall o f e le k).

Definition old_state (s: state) : Prop :=
  match s with
  | State f s k _ _ _ => mentioned N s = false /\ mentioned N (fn_body f) = false /\ old_cont k
  | Callstate (Internal f) _ k _ => mentioned N (fn_body f) = false /\ old_cont k
  | Callstate _ _ k _ | Returnstate _ k _ => old_cont k end.

Lemma old_cases: forall sl, mentioned_in N sl = false -> mentioned N (seq_of_labeled_statement sl) = false.
Proof. induction sl; simpl; intros O; auto. apply orb_false_iff in O. destruct O as [O1 O2]. rewrite O1. auto. Qed.

Lemma old_select: forall n sl, mentioned_in N sl = false -> mentioned_in N (select_switch n sl) = false.
Proof.
  intros n sl O.
  assert (D: mentioned_in N (select_switch_default sl) = false).
  { revert O. induction sl as [ | [c | ] s sl IH]; simpl; auto. intros O. apply orb_false_iff in O. tauto. }
  assert (Q: forall sl', select_switch_case n sl = Some sl' -> mentioned_in N sl' = false).
  { clear D. revert O. induction sl as [ | [c | ] s sl IH]; simpl; intros O sl' E; try discriminate E; pose proof O as O'; apply orb_false_iff in O'; destruct O'; auto.
    destruct (zeq c n); [inv E; exact O | auto]. }
  unfold select_switch. destruct (select_switch_case n sl); auto.
Qed.

Lemma old_call_cont: forall k, old_cont k -> old_cont (call_cont k).
Proof. induction 1; simpl; auto; constructor; auto. Qed.

Lemma old_label: forall l s k s1 k1, mentioned N s = false -> old_cont k -> find_label l s k = Some (s1, k1) -> mentioned N s1 = false /\ old_cont k1
with old_label_cases: forall l sl k s1 k1, mentioned_in N sl = false -> old_cont k -> find_label_ls l sl k = Some (s1, k1) -> mentioned N s1 = false /\ old_cont k1.
Proof.
- intros l. induction s; intros * O K F; simpl in O, F; try discriminate F;
  repeat match goal with X: _ || _ = false |- _ => apply orb_false_iff in X; destruct X end.
  + destruct (find_label l s1 (Kseq s2 k)) as [[] | ] eqn:F1; [inv F; eapply IHs1; [ | | exact F1]; auto; constructor; auto | eapply IHs2; eauto].
  + destruct (find_label l s1 k) as [[] | ] eqn:F1; [inv F; eapply IHs1; eauto | eapply IHs2; eauto].
  + destruct (find_label l s1 (Kloop1 s1 s2 k)) as [[] | ] eqn:F1; [inv F; eapply IHs1; [ | | exact F1]; auto; constructor; auto | eapply IHs2; [ | | exact F]; auto; constructor; auto].
  + eapply old_label_cases; [ | | exact F]; auto. constructor; auto.
  + destruct (ident_eq l l0); [inv F; auto | eapply IHs; eauto].
- intros l. induction sl; intros * O K F; simpl in O, F; [discriminate F | ]. apply orb_false_iff in O. destruct O as [O1 O2].
  destruct (find_label l s (Kseq (seq_of_labeled_statement sl) k)) as [[] | ] eqn:F1; [inv F; eapply old_label; [ | | exact F1]; auto; constructor; auto using old_cases | eapply IHsl; eauto].
Qed.

Lemma find_old: forall vf f, Genv.find_funct ge vf = Some (Internal f) -> old_function N f = true.
Proof. intros * F. apply Genv.find_funct_inversion in F. destruct F as (id & F). eapply OLD; eauto. Qed.

Lemma old_body: forall f, old_function N f = true -> mentioned N (fn_body f) = false.
Proof. unfold old_function. intros f O. apply andb_true_iff in O. apply negb_true_iff. tauto. Qed.

Lemma old_step: forall s t s', loose_step ge s t s' -> old_state s -> old_state s'.
Proof.
  intros * H O. inversion H as [? ? s1 ? ? ? ? ? ? R FS | ? ? ? ? ? ? ST | ? ? ? ? ? ST]; subst.
- inversion FS as [? ? ? ? ? ? ? ? tyargs tyres cconv mo vf vl fd CF EF EA FF TF MO | ? ? ? NC ST]; subst.
  + apply reads_in_shape in R. destruct R as (a0 & al0 & -> & _ & _). destruct O as (O1 & O2 & O3). simpl in O1. rewrite !orb_false_iff in O1.
    simpl. destruct fd; [split; [eapply old_body, find_old; eauto | ] | ]; constructor; tauto.
  + unfold step2 in ST. destruct O as (O1 & O2 & O3).
    inv ST; try discriminate NC; apply reads_in_shape in R; cbn beta iota in R;
    repeat match type of R with exists _, _ => destruct R as [? R] | _ /\ _ => destruct R as [R _] end; subst; simpl in O1 |- *; rewrite ?orb_false_iff in O1;
    try (match goal with X: old_cont (_ _) |- _ => inv X end);
    repeat match goal with X: _ /\ _ |- _ => destruct X end; simpl; auto 7 using old_cont, old_call_cont.
    * destruct b; auto.
    * split; [apply orb_false_iff; auto | auto].
    * split; [apply old_cases, old_select; auto | ]. auto using old_cont.
    * match goal with X: find_label _ _ _ = _ |- _ => apply old_label in X; auto using old_call_cont end. tauto.
- unfold step2 in ST. inv ST; simpl in O |- *; [destruct O; auto | auto].
- unfold step2 in ST. inv ST. simpl in O |- *. inv O. auto.
Qed.

(** *** Inside a function that is written into its caller *)

Lemma inside_less: forall M e A B le le', inside tge M e A le le' -> incl B A -> inside tge M e B le le'.
Proof. intros * I L y IY. auto. Qed.

Lemma inter_less: forall A B, incl (inter A B) A /\ incl (inter A B) B.
Proof. intros. unfold inter. split; intros x I; apply filter_In in I; destruct I as [I1 I2]; auto. apply is_in_right; auto. Qed.

Lemma inside_old: forall M e A leg le1 le2, right N M -> agree N le1 le2 -> (forall y x, M!y = Some (Renamed x) -> In y A -> le2!x = le1!x) ->
  inside tge M e A leg le1 -> inside tge M e A leg le2.
Proof.
  intros * R AG S I y IY. specialize (I y IY). unfold stands in *. destruct (M!y) as [[x | a] | ] eqn:MY; auto.
  - rewrite (S _ _ MY IY). exact I.
  - destruct I as (w & E & I). exists w. split; auto. intros m. eapply (proj1 (old_eval tge tge N eq_refl (fun _ => eq_refl) e le1 le2 m AG)); [apply I | eapply value_old; eauto].
Qed.

Lemma inside_set: forall M e A leg le' o o' v, right N M -> target M o = Some o' -> inside tge M e A leg le' ->
  inside tge M e (more o A) (set_opttemp o v leg) (set_opttemp o' v le').
Proof.
  intros * R TA I. destruct o as [x | ]; simpl in TA; [ | inv TA; exact I]. destruct (M!x) as [[x' | ] | ] eqn:MX; inv TA. simpl.
  intros y IY. unfold stands. rewrite PTree.gsspec. destruct (peq y x).
  - subst y. rewrite MX. apply PTree.gss.
  - destruct IY as [-> | IY]; [contradiction | ]. specialize (I y IY). unfold stands in I. destruct (M!y) as [[z | a] | ] eqn:MY; auto.
    + rewrite PTree.gso; auto. intros ->. apply n. eapply one_name; eauto.
    + destruct I as (w & E & I). exists w. split; auto. intros m. eapply (proj1 (old_eval tge tge N eq_refl (fun _ => eq_refl) e le' _ m _)); [apply I | eapply value_old; eauto].
      Unshelve. intros z O. apply PTree.gso. intros ->. rewrite (name_new _ _ R _ _ MX) in O. discriminate O.
Qed.

Lemma agree_set: forall M le le' o o' v, right N M -> target M o = Some o' -> agree N le le' -> agree N le (set_opttemp o' v le').
Proof.
  intros * R TA AG. destruct o as [x | ]; simpl in TA; [ | inv TA; exact AG]. destruct (M!x) as [[x' | ] | ] eqn:MX; inv TA. simpl.
  intros z O. rewrite PTree.gso; auto. intros ->. rewrite (name_new _ _ R _ _ MX) in O. discriminate O.
Qed.

Lemma ren_grows: forall V M s b c A s' A', ren V M b c A s = Some (s', A') -> incl A A'.
Proof.
  intros V M. induction s; intros * E; simpl in E; try discriminate E;
  repeat match type of E with
  | (if ?x then _ else _) = _ => destruct x; try discriminate E
  | match ren _ _ _ _ ?A ?s with _ => _ end = _ => let R := fresh "R" in destruct (ren V M _ _ A s) as [[] | ] eqn:R; try discriminate E
  | match ?x with _ => _ end = _ => destruct x; try discriminate E
  end; inv E; auto using incl_refl; try (apply incl_tl, incl_refl); try (destruct o; simpl; [apply incl_tl, incl_refl | apply incl_refl]).
  - eapply incl_tran; eauto.
  - intros x I. unfold inter. apply filter_In. split; [eapply IHs1; eauto | apply is_in_right; eapply IHs2; eauto].
Qed.

Lemma ren_select: forall V M c A n sl sl', ren_cases V M c A sl = Some sl' -> ren_cases V M c A (select_switch n sl) = Some (select_switch n sl').
Proof.
  intros * E.
  assert (D: ren_cases V M c A (select_switch_default sl) = Some (select_switch_default sl')).
  { revert sl' E. induction sl as [ | l s sl IH]; intros sl' E; pose proof E as E0; simpl in E; [inv E; reflexivity | ].
    destruct (ren V M true c A s) as [[] | ] eqn:R; [ | discriminate E]. destruct (ren_cases V M c A sl) eqn:R2; inv E. destruct l; simpl; auto. }
  assert (Q: match select_switch_case n sl, select_switch_case n sl' with Some x, Some y => ren_cases V M c A x = Some y | None, None => True | _, _ => False end).
  { clear D. revert sl' E. induction sl as [ | l s sl IH]; intros sl' E; pose proof E as E0; simpl in E; [inv E; exact Logic.I | ].
    destruct (ren V M true c A s) as [[] | ] eqn:R; [ | discriminate E]. destruct (ren_cases V M c A sl) eqn:R2; inv E. destruct l; simpl; [destruct (zeq z n); [exact E0 | ] | ]; first [exact (IH _ eq_refl) | exact (IH _ R2)]. }
  unfold select_switch. destruct (select_switch_case n sl), (select_switch_case n sl'); auto; contradiction.
Qed.

Definition runs_to (q: state) (s: state) : Prop := exists t q', star loose_step tge q t q' /\ related s q'.

Lemma one_way: forall q t q' s, loose_step tge q t q' -> related s q' -> runs_to q s.
Proof. intros * S R. exists t, q'. split; auto. apply star_one. exact S. Qed.

Lemma plain_way: forall q t q' s, step2 tge q t q' -> related s q' -> runs_to q s.
Proof. intros * X R. exact (one_way _ _ _ _ (step2_loose _ _ _ _ X) R). Qed.

Lemma free_none: forall m, Mem.free_list m (blocks_of_env ge empty_env) = Some m.
Proof. reflexivity. Qed.

Ltac by_inner := match goal with X: inner _ _ _ _ _ _ _ _ _ _ _ _ |- _ => exact X end.

Lemma at_ren0: forall g s ki leg m t s2, loose_step ge (State g s ki empty_env leg m) t s2 ->
  forall f s' ki' M o k k' e le le' b c A A1 A2 D, outer f e -> agree N le le' -> right N M -> after (vars_of f) k k' ->
  ren (vars_of f) M b c A s = Some (s', A1) -> goes_on s A1 A2 -> incl D A -> inside tge M e A leg le' ->
  inner (vars_of f) M o (fn_return g) (Kcall o f e le k) k' b c A2 D ki ki' -> runs_to (State (new f) s' ki' e le' m) s2.
Proof.
  intros * H * OU AG RI AF RE L0 LD I IN.
  pose proof (ren_grows _ _ _ _ _ _ _ _ RE) as GR.
  assert (L: s <> Sbreak -> s <> Scontinue -> incl A2 A1) by (destruct L0 as [L0 | [L0 | L0]]; auto; contradiction).
  inversion H as [? ? s1 ? ? ? ? ? ? R FS | | ]; subst.
  inversion FS as [? ? ? ? ? ? ? ? tyargs tyres cconv mo vf vl fd CF EF EA FF TF MO | ? ? ? NC ST]; subst.
- apply reads_in_shape in R. destruct R as (a0 & al0 & -> & R1 & R2). simpl in RE. destruct (target M optid) as [o' | ] eqn:TA; [ | discriminate RE].
  destruct (fine _ _ _ a0 && _) eqn:F; inv RE. apply andb_true_iff in F. destruct F as [F1 F2].
  destruct (sub_reads ge tge eq_refl same_symbols _ M e OU _ _ _ _ _ _ I R1 F1) as (a1 & S1 & E1 & _).
  destruct (sub_reads_list ge tge eq_refl same_symbols _ M e OU _ _ _ _ _ _ _ _ I R2 F2 EA) as (al1 & S2 & E2).
  apply (one_way _ E0 (Callstate (fdef fd) (received fd tyargs vl) (Kcall o' (new f) e le' ki') m)).
  + eapply loose_state; [apply in_call; [exact S1 | exact S2] | ]. rewrite <- (same_received fd). eapply full_call with (vf := vf) (more := mo); rewrite ?same_type; eauto using find_same.
    rewrite (reads_type _ _ _ _ _ _ S1), (sub_type _ _ _ _ F1), <- (reads_type _ _ _ _ _ _ R1). exact CF.
  + apply rel_call; [destruct fd; auto; eapply find_old; eauto | ]. intros V. eapply after_inside with (A := A) (A1 := A2); eauto. apply L; discriminate.
- assert (ONE: forall s3 q, reads_in tge e le' m s' s3 -> calling (State (new f) s3 ki' e le' m) = false -> step2 tge (State (new f) s3 ki' e le' m) t q -> related s2 q ->
    runs_to (State (new f) s' ki' e le' m) s2).
  { intros s3 q X Y Z W. exact (one_way _ _ _ _ (loose_state _ _ _ _ _ _ _ _ _ _ X (full_other _ _ _ _ Y Z)) W). }
  assert (SKIP: forall o1 o1' v, target M o1 = Some o1' -> A1 = more o1 A -> incl A2 A1 -> forall m1, related (State g Sskip ki empty_env (set_opttemp o1 v leg) m1) (State (new f) Sskip ki' e (set_opttemp o1' v le') m1)).
  { intros * TA -> L1 m1. eapply rel_ren with (A := more o1 A) (A1 := more o1 A) (b := b) (c := c) (D := D); [exact OU | eapply agree_set; eauto | exact RI | exact AF | left; reflexivity | right; right; exact L1 | destruct o1; simpl; auto using incl_tl | eapply inside_set; eauto | exact IN]. }
  assert (GO: forall m1, A1 = A -> incl A2 A1 -> related (State g Sskip ki empty_env leg m1) (State (new f) Sskip ki' e le' m1)).
  { intros m1 -> L1. eapply rel_ren with (A := A) (A1 := A) (b := b) (c := c); [exact OU | exact AG | exact RI | exact AF | left; reflexivity | right; right; exact L1 | exact LD | exact I | exact IN]. }
  unfold step2 in ST. inv ST; try discriminate NC;
  apply reads_in_shape in R; cbn beta iota in R.
  + destruct R as (x1 & x2 & -> & R1 & R2). simpl in RE. destruct (fine _ _ _ x1 && _) eqn:F; inv RE. apply andb_true_iff in F. destruct F as [F1 F2].
    destruct (sub_reads ge tge eq_refl same_symbols _ M e OU _ _ _ _ _ _ I R1 F1) as (b1 & S1 & _ & E1).
    destruct (sub_reads ge tge eq_refl same_symbols _ M e OU _ _ _ _ _ _ I R2 F2) as (b2 & S2 & E2 & _).
    assert (T1: typeof b1 = typeof a1) by (rewrite (reads_type _ _ _ _ _ _ S1), (sub_type _ _ _ _ F1), <- (reads_type _ _ _ _ _ _ R1); reflexivity).
    assert (T2: typeof b2 = typeof a2) by (rewrite (reads_type _ _ _ _ _ _ S2), (sub_type _ _ _ _ F2), <- (reads_type _ _ _ _ _ _ R2); reflexivity).
    eapply ONE; [apply in_assign; eassumption | reflexivity | eapply step_assign; [apply E1; eassumption | apply E2; eassumption | rewrite T1, T2; eassumption | rewrite T1; apply same_assign; eassumption] | ].
    apply GO; [reflexivity | apply L; discriminate].
  + destruct R as (x1 & -> & R1). simpl in RE. destruct (M!id) as [[x' | ] | ] eqn:MX; try discriminate RE. destruct (fine _ _ _ x1) eqn:F; inv RE.
    destruct (sub_reads ge tge eq_refl same_symbols _ M e OU _ _ _ _ _ _ I R1 F) as (b1 & S1 & E1 & _).
    eapply ONE; [apply in_set; eassumption | reflexivity | apply step_set; apply E1; eassumption | ].
    apply (SKIP (Some id) (Some x')); [simpl; rewrite MX; reflexivity | reflexivity | apply L; discriminate].
  + destruct R as (al3 & -> & R1). simpl in RE. destruct (target M optid) as [o' | ] eqn:TA; [ | discriminate RE]. destruct (forallb _ al3) eqn:F; inv RE.
    destruct (sub_reads_list ge tge eq_refl same_symbols _ M e OU _ _ _ _ _ _ _ _ I R1 F ltac:(eassumption)) as (bl & S2 & E2).
    eapply ONE; [apply in_builtin; eassumption | reflexivity | eapply step_builtin; [exact E2 | eapply external_call_symbols_preserved; [exact (Genv.senv_transf progmatch) | eassumption]] | ].
    apply SKIP; auto. apply L; discriminate.
  + subst s. simpl in RE. destruct (ren _ M b c A s0) as [[s1' B1] | ] eqn:R1; [ | discriminate RE]. destruct (ren _ M b c B1 s3) as [[s2' B2] | ] eqn:R2; inv RE.
    eapply plain_way; [constructor | ]. eapply rel_ren with (A2 := B1); [exact OU | exact AG | exact RI | exact AF | left; exact R1 | right; right; apply incl_refl | exact LD | exact I | ].
    eapply in_seq; [left; exact R2 | apply L; discriminate | eapply incl_tran; [exact LD | eapply ren_grows; eauto] | exact IN].
  + subst s. inv RE. assert (LA: incl A2 A1) by (apply L; discriminate). inv IN.
    * eapply plain_way; [constructor | ]. eapply rel_flat; [exact OU | exact AG | exact RI | exact AF | eassumption | eapply inside_less; eauto].
    * eapply plain_way; [constructor | ]. eapply rel_ren; [exact OU | exact AG | exact RI | exact AF | eassumption | right; right; eassumption | eassumption | eapply inside_less; eauto | eassumption].
  + subst s. simpl in RE. destruct c eqn:CB; inv RE. inv IN. eapply plain_way; [constructor | ].
    eapply rel_ren with (A := A1) (c := true); [exact OU | exact AG | exact RI | exact AF | left; reflexivity | right; left; reflexivity | | exact I | eassumption]. exact LD.
  + subst s. simpl in RE. destruct b eqn:CB; inv RE. inv IN. eapply plain_way; [constructor | ].
    eapply rel_ren with (A := A1) (b := true); [exact OU | exact AG | exact RI | exact AF | left; reflexivity | left; reflexivity | | exact I | eassumption]. exact LD.
  + destruct R as (x1 & -> & R1). simpl in RE. destruct (fine _ _ _ x1) eqn:F; [ | discriminate RE].
    destruct (ren _ M b c A s0) as [[s1' B1] | ] eqn:Q1; [ | discriminate RE]. destruct (ren _ M b c A s3) as [[s2' B2] | ] eqn:Q2; inv RE.
    destruct (sub_reads ge tge eq_refl same_symbols _ M e OU _ _ _ _ _ _ I R1 F) as (b2 & S1 & E1 & _). destruct (inter_less B1 B2) as [L1 L2].
    assert (LA: incl A2 (inter B1 B2)) by (apply L; discriminate).
    eapply ONE; [apply in_if; eassumption | reflexivity | eapply step_ifthenelse; [apply E1; eassumption | ] | ].
    { rewrite (reads_type _ _ _ _ _ _ S1), (sub_type _ _ _ _ F), <- (reads_type _ _ _ _ _ _ R1). eassumption. }
    match goal with |- related (State _ (if ?x then _ else _) _ _ _ _) _ => destruct x end;
      (eapply rel_ren; [exact OU | exact AG | exact RI | exact AF | left; eassumption | right; right; eapply incl_tran; eassumption | exact LD | exact I | exact IN]).
  + subst s. simpl in RE. destruct (ren _ M true true A s0) as [[s1' B1] | ] eqn:Q1; [ | discriminate RE]. destruct (ren _ M true true A s3) as [[s2' B2] | ] eqn:Q2; inv RE.
    assert (LA: incl A2 A1) by (apply L; discriminate).
    eapply plain_way; [constructor | ]. eapply rel_ren with (A2 := A1); [exact OU | exact AG | exact RI | exact AF | left; exact Q1 | right; right; eapply ren_grows; exact Q1 | apply incl_refl | exact I | ].
    eapply in_loop1; [exact Q1 | exact Q2 | exact LD | exact LA | exact IN].
  + match goal with X: _ \/ _ |- _ => rename X into OR end.
    assert (s1 = s) by (destruct OR; subst; auto). subst s1.
    assert (X: s' = s /\ A1 = A) by (destruct OR; subst; simpl in RE; [ | destruct c]; inv RE; auto). destruct X as [-> ->]. inv IN.
    eapply plain_way; [apply step_skip_or_continue_loop1; exact OR | ]. eapply rel_ren with (A := D) (b := true) (c := true); [exact OU | exact AG | exact RI | exact AF | left; eassumption | right; right; eapply ren_grows; eassumption | | eapply inside_less; eassumption | eapply in_loop2; [ | | | | by_inner]; eassumption].
    apply incl_refl.
  + subst s. simpl in RE. destruct b; inv RE. inv IN. eapply plain_way; [apply step_break_loop1 | ].
    eapply rel_ren with (A := D) (A1 := D); [ | | | | | | | | by_inner]; [exact OU | exact AG | exact RI | exact AF | left; reflexivity | right; right; eassumption | eassumption | eapply inside_less; eassumption].
  + subst s. inv RE. inv IN. eapply plain_way; [apply step_skip_loop2 | ].
    eapply rel_ren with (A := D) (A1 := D); [ | | | | | | | | by_inner]; [exact OU | exact AG | exact RI | exact AF | left | right; right; eassumption | eassumption | eapply inside_less; eassumption].
    simpl. match goal with X: ren _ _ _ _ _ s0 = _, Y: ren _ _ _ _ _ s3 = _ |- _ => rewrite X, Y end. reflexivity.
  + subst s. simpl in RE. destruct b; inv RE. inv IN. eapply plain_way; [apply step_break_loop2 | ].
    eapply rel_ren with (A := D) (A1 := D); [ | | | | | | | | by_inner]; [exact OU | exact AG | exact RI | exact AF | left; reflexivity | right; right; eassumption | eassumption | eapply inside_less; eassumption].
  + subst s. discriminate RE.
  + destruct R as (x1 & -> & R1). discriminate RE.
  + subst s. inv RE. inv IN; try contradiction. rewrite free_none in *. match goal with X: Some _ = Some _ |- _ => inv X end.
    exists E0. eexists. split; [apply star_refl | ]. apply rel_back; auto.
  + destruct R as (x1 & -> & R1). simpl in RE. destruct (fine _ _ _ x1) eqn:F; [ | discriminate RE]. destruct (ren_cases _ M c A sl) as [sl1 | ] eqn:RC; inv RE.
    destruct (sub_reads ge tge eq_refl same_symbols _ M e OU _ _ _ _ _ _ I R1 F) as (b2 & S1 & E1 & _).
    assert (LA: incl A2 A1) by (apply L; discriminate).
    eapply ONE; [apply Loose.in_switch; eassumption | reflexivity | eapply step_switch; [apply E1; eassumption | ] | ].
    { rewrite (reads_type _ _ _ _ _ _ S1), (sub_type _ _ _ _ F), <- (reads_type _ _ _ _ _ _ R1). eassumption. }
    eapply rel_ren with (b := true) (A := A1) (A1 := A1); [exact OU | exact AG | exact RI | exact AF | | right; right; apply incl_refl | | exact I | eapply in_switch; [exact LD | exact LA | exact IN]]; [ | apply incl_refl].
    right. split; [reflexivity | split; [reflexivity | ]]. exists (select_switch n sl), (select_switch n sl1). split; [apply ren_select; exact RC | auto].
  + match goal with X: _ \/ _ |- _ => rename X into OR end.
    assert (s1 = s) by (destruct OR; subst; auto). subst s1.
    assert (X: s' = s /\ A1 = A) by (destruct OR; subst; simpl in RE; [ | destruct b]; inv RE; auto). destruct X as [-> ->]. inv IN.
    eapply plain_way; [apply step_skip_break_switch; exact OR | ].
    eapply rel_ren with (A := D) (A1 := D); [ | | | | | | | | by_inner]; [exact OU | exact AG | exact RI | exact AF | left; reflexivity | right; right; eassumption | eassumption | eapply inside_less; eassumption].
  + subst s. simpl in RE. destruct c eqn:CB; inv RE. inv IN. eapply plain_way; [apply step_continue_switch | ].
    eapply rel_ren with (A := D) (A1 := D) (c := true); [ | | | | | | | | by_inner]; [exact OU | exact AG | exact RI | exact AF | left; reflexivity | right; left; reflexivity | eassumption | eapply inside_less; eassumption].
  + subst s. discriminate RE.
  + subst s. discriminate RE.
Qed.

Lemma at_ren: forall g s ki leg m t s2, loose_step ge (State g s ki empty_env leg m) t s2 ->
  forall f s' ki' M o k k' e le le' b c A A1 A2 D, outer f e -> agree N le le' -> right N M -> after (vars_of f) k k' ->
  renamed (vars_of f) M b c A s s' A1 -> goes_on s A1 A2 -> incl D A -> inside tge M e A leg le' ->
  inner (vars_of f) M o (fn_return g) (Kcall o f e le k) k' b c A2 D ki ki' -> runs_to (State (new f) s' ki' e le' m) s2.
Proof.
  intros * H * OU AG RI AF RE L0 LD I IN.
  (* in a [switch], first the statements are taken apart *)
  destruct RE as [RE | (-> & -> & sl & sl' & RC & -> & ->)]; [eapply at_ren0; eauto | ].
  { destruct sl as [ | n s sl]; simpl in RC.
       - inv RC. simpl in H |- *. eapply at_ren0; [exact H | eassumption ..| reflexivity | exact L0 | exact LD | exact I | exact IN].
       - destruct (ren (vars_of f) M true c A s) as [[s0 A0] | ] eqn:R0; [ | discriminate RC]. destruct (ren_cases (vars_of f) M c A sl) as [sl0 | ] eqn:R1; inv RC.
         simpl in H |- *. inversion H as [? ? s1 ? ? ? ? ? ? R FS | | ]; subst. inversion FS as [? ? ? ? ? ? ? ? tyargs tyres cconv mo vf vl fd CF EF EA FF TF MO | ? ? ? NC ST]; subst; apply reads_in_shape in R; simpl in R;
         [destruct R as (? & ? & R & _); discriminate R | ]. unfold step2 in ST. inv ST; try discriminate NC;
           try (repeat match type of R with exists _, _ => destruct R as [? R] end; first [discriminate R | decompose [and] R; discriminate]; fail);
           try (match goal with X: _ \/ _ |- _ => destruct X; subst; discriminate R end).
         inv R. eapply plain_way; [constructor | ]. eapply rel_ren; [exact OU | exact AG | exact RI | exact AF | left; exact R0 | right; right; eapply ren_grows; exact R0 | exact LD | exact I | ].
         eapply in_seq; [right; split; [reflexivity | split; [reflexivity | exists sl, sl0; auto]] | | exact LD | exact IN].
         destruct L0 as [L0 | [L0 | L0]]; [discriminate L0 | discriminate L0 | exact L0]. }
Qed.

Lemma at_flat: forall g s rest leg m t s2 f o k e le, loose_step ge (State g s (stack rest (Kcall o f e le k)) empty_env leg m) t s2 ->
  forall n A s' M k' le', outer f e -> agree N le le' -> right N M -> after (vars_of f) k k' ->
  flat (vars_of f) M o (fn_return g) n A s rest = Some s' -> inside tge M e A leg le' -> runs_to (State (new f) s' k' e le' m) s2.
Proof.
  intros * H * OU AG RI AF FL I. destruct n as [ | n]; [discriminate FL | ]. simpl in FL.
  destruct (ren (vars_of f) M false false A s) as [[s0 A0] | ] eqn:RE.
  { destruct rest as [ | r rest].
    - destruct o; [discriminate FL | ]. inv FL. eapply at_ren; [exact H | exact OU | exact AG | exact RI | exact AF | left; exact RE | right; right; apply incl_refl | | exact I | apply in_end; reflexivity]. intros x [].
    - destruct (flat (vars_of f) M o (fn_return g) n A0 r rest) as [t0 | ] eqn:F0; inv FL.
      destruct (at_ren _ _ _ _ _ _ _ H f s0 (Kseq t0 k') M o k k' e le le' false false A A0 A0 nil OU AG RI AF (or_introl RE) (or_intror (or_intror (incl_refl _))) (incl_nil_l _) I (in_rest _ _ _ _ _ _ _ _ _ _ _ F0)) as (t1 & q & S1 & R1).
      exists (E0 ** t1), q. split; auto. eapply star_left; [apply step2_loose; constructor | exact S1 | reflexivity]. }
  assert (CC: forall l, call_cont (stack l (Kcall o f e le k)) = Kcall o f e le k) by (induction l; simpl; auto).
  inversion H as [? ? s1 ? ? ? ? ? ? R FS | | ]; subst.
  inversion FS as [? ? ? ? ? ? ? ? tyargs tyres cconv mo vf vl fd CF EF EA FF TF MO | ? ? ? NC ST]; subst; apply reads_in_shape in R; cbn beta iota in R.
  { destruct R as (? & ? & -> & _). discriminate FL. }
  unfold step2 in ST. inv ST; try discriminate NC; cbn beta iota in R.
  - destruct R as (? & ? & -> & _). discriminate FL.
  - destruct R as (? & -> & _). discriminate FL.
  - destruct R as (? & -> & _). discriminate FL.
  - subst s. eexists E0, _. split; [apply star_refl | ]. eapply rel_flat with (rest := s3 :: rest); eauto.
  - subst s. discriminate RE.
  - subst s. discriminate FL.
  - subst s. discriminate FL.
  - destruct R as (x1 & -> & R1). destruct (fine (vars_of f) M A x1) eqn:F; [ | discriminate FL].
    destruct (flat _ M o _ n A s0 rest) as [t1 | ] eqn:Q1; [ | discriminate FL]. destruct (flat _ M o _ n A s3 rest) as [t2 | ] eqn:Q2; inv FL.
    destruct (sub_reads ge tge eq_refl same_symbols _ M e OU _ _ _ _ _ _ I R1 F) as (b2 & S1 & E1 & _).
    eapply one_way; [eapply loose_state; [apply in_if; exact S1 | apply full_other; [reflexivity | eapply step_ifthenelse; [apply E1; eassumption | ]]] | ].
    { rewrite (reads_type _ _ _ _ _ _ S1), (sub_type _ _ _ _ F), <- (reads_type _ _ _ _ _ _ R1). eassumption. }
    destruct b; eapply rel_flat; eauto.
  - subst s. discriminate FL.
  - exfalso. match goal with X: _ \/ _ |- _ => destruct X; subst; [subst s; discriminate RE | subst s; discriminate FL] end.
  - subst s. discriminate FL.
  - subst s. discriminate RE.
  - subst s. discriminate FL.
  - subst s. rewrite free_none in *. match goal with X: Some _ = Some _ |- _ => inv X end. destruct o; inv FL. rewrite CC.
    eexists E0, _. split; [apply star_refl | ]. apply rel_back; auto.
  - destruct R as (x1 & -> & R1). rewrite free_none in *. match goal with X: Some _ = Some _ |- _ => inv X end. rewrite CC. destruct (fine (vars_of f) M A x1) eqn:F; [ | discriminate FL]. destruct o as [x | ]; inv FL.
    + destruct (sub_reads ge tge eq_refl same_symbols _ M e OU _ _ _ _ _ _ I R1 F) as (b2 & S1 & E1 & _).
      destruct (coerced_reads tge e le' m' _ _ _ (fn_return g) v' S1 (E1 _ ltac:(eassumption))) as (c & S2 & E2).
      { rewrite (sub_type _ _ _ _ F), <- (reads_type _ _ _ _ _ _ R1). eassumption. }
      eapply one_way; [eapply loose_state; [apply in_set; exact S2 | apply full_other; [reflexivity | apply step_set; exact E2]] | ].
      apply rel_back; auto. intros z O. simpl. rewrite !PTree.gsspec. destruct (peq z x); auto.
    + eexists E0, _. split; [apply star_refl | ]. apply rel_back; auto.
  - exfalso. subst s. discriminate RE.
  - destruct R as (? & -> & _). discriminate FL.
  - exfalso. match goal with X: _ \/ _ |- _ => destruct X; subst; [subst s; discriminate RE | subst s; discriminate FL] end.
  - subst s. discriminate FL.
  - subst s. discriminate FL.
  - subst s. discriminate FL.
Qed.

(** *** Arguments *)

Lemma steady_reads: forall g e le m a c, reads g e le m a c -> (steady a = true -> c = a) /\ (steady_place a = true -> c = a).
Proof.
  assert (ANY: forall ty (b: bool), match access_mode ty with By_reference => b | _ => false end = true -> b = true) by (intros ty b; destruct (access_mode ty); congruence).
  induction 1; simpl; split; intros X; try (apply ANY in X); try discriminate X; auto;
  try (apply andb_true_iff in X; destruct X, IHreads; f_equal; auto; fail); try (destruct IHreads; f_equal; auto; fail);
  destruct a; try discriminate X; inv H; reflexivity.
Qed.

Lemma bind_keeps: forall W Nm ps al M l y, bind W Nm ps al = Some (M, l) -> ~ In y (var_names ps) -> M!y = option_map Renamed (new_name Nm y).
Proof.
  induction ps as [ | [z ty] ps IH]; intros [ | a al] M l y B NI; try discriminate B; simpl in B; [inv B; apply base_slots | ].
  simpl in NI. destruct (bind W Nm ps al) as [[M0 l0] | ] eqn:B0; [ | discriminate B].
  assert (X: M0!y = option_map Renamed (new_name Nm y)) by (eapply IH; eauto). destruct (_ && _); [inv B; rewrite PTree.gso; auto | ]. destruct (new_name Nm z); inv B. exact X.
Qed.

Lemma bind_run: forall Nm W, list_norepet (map snd Nm) -> (forall y x, In (y, x) Nm -> is_new N x = true) ->
  forall ps al M l, bind W Nm ps al = Some (M, l) -> list_norepet (var_names ps) -> existsb (mentions N) al = false ->
  forall f e le m al' vl leg, list_forall2 (reads ge e le m) al al' -> Clight.eval_exprlist ge e le m al' (map snd ps) vl ->
  list_forall2 (fun x v => leg!(fst x) = Some v) ps vl ->
  forall s k le', agree N le le' ->
  exists le2, star loose_step tge (State f (setting l s) k e le' m) E0 (State f s k e le2 m) /\ agree N le le2
    /\ (forall x, (forall y, In y (var_names ps) -> new_name Nm y <> Some x) -> le2!x = le'!x)
    /\ inside tge M e (var_names ps) leg le2.
Proof.
  intros Nm W NR NW. induction ps as [ | [y ty] ps IH]; intros [ | a al] M l B NP O * R E LG s k le' AG; try discriminate B; simpl in B.
- inv B. exists le'. split; [apply star_refl | split; [exact AG | split; [auto | intros z []]]].
- destruct (bind W Nm ps al) as [[M0 l0] | ] eqn:B0; [ | discriminate B]. inv R. inv E. inv LG. simpl in NP. inv NP. simpl in O. apply orb_false_iff in O. destruct O as [O1 O2].
  match goal with X: reads _ _ _ _ a _ |- _ => rename X into RA end.
  match goal with X: Clight.eval_expr _ _ _ _ _ _, C: sem_cast _ _ _ _ = Some _ |- _ => rename X into EA; rename C into SC end.
  rewrite (reads_type _ _ _ _ _ _ RA) in SC.
  destruct (coerced_reads ge e le m a _ _ ty _ RA EA SC) as (c & R1 & E1).
  destruct (_ && _) eqn:ST.
  + inv B. apply andb_true_iff in ST. destruct ST as [ST _].
    match goal with X: list_forall2 _ ps _, Y: list_forall2 (reads _ _ _ _) _ _, Z: Clight.eval_exprlist _ _ _ _ _ _ _ |- _ => destruct (IH _ _ _ B0 ltac:(assumption) O2 f e le m _ _ leg Y Z X s k le' AG) as (le2 & S1 & AG2 & SA & IN) end.
    exists le2. split; [exact S1 | split; [exact AG2 | split]].
    * intros x NI. apply SA. intros z IZ. apply NI. right; auto.
    * intros z IZ. unfold stands. rewrite PTree.gsspec. destruct (peq z y); [subst z | apply IN; destruct IZ as [<- | IZ]; [contradiction | exact IZ]].
      eexists. split; [eassumption | ]. intros m1.
      assert (c = coerced a ty) by (apply (proj1 (steady_reads _ _ _ _ _ _ R1)); exact ST).
      subst c. destruct (steady_keeps ge tge N eq_refl same_symbols e le le2 m m1 AG2) as [KE _]. destruct (KE _ _ E1 (coerced_old N a ty O1)) as [KF _]. auto.
  + destruct (new_name Nm y) as [y' | ] eqn:NN; inv B.
    assert (YN: is_new N y' = true) by (eapply NW, new_name_in; eauto).
    destruct (old_reads ge tge N eq_refl same_symbols e le le' m _ _ AG R1 (coerced_old N a ty O1)) as [R2 OC].
    pose proof (proj1 (old_eval ge tge N eq_refl same_symbols e le le' m AG) _ _ E1 OC) as E2.
    match goal with X: list_forall2 _ ps _, Y: list_forall2 (reads _ _ _ _) _ _, Z: Clight.eval_exprlist _ _ _ _ _ _ _ |- _ => destruct (IH _ _ _ B0 ltac:(assumption) O2 f e le m _ _ leg Y Z X s k (PTree.set y' v2 le')) as (le2 & S1 & AG2 & SA & IN) end.
    { intros x OX. rewrite PTree.gso; auto. congruence. }
    exists le2. split; [ | split; [exact AG2 | split]].
    * simpl. eapply star_left; [apply step2_loose; constructor | | reflexivity].
      eapply star_left; [eapply loose_state; [apply in_set; exact R2 | apply full_other; [reflexivity | apply step_set; exact E2]] | | reflexivity].
      eapply star_left; [apply step2_loose; constructor | exact S1 | reflexivity].
    * intros x NI. rewrite SA; [ | intros z IZ; apply NI; right; auto]. apply PTree.gso. intros ->. apply (NI y); [left; reflexivity | exact NN].
    * intros z1 [<- | IZ]; [ | apply IN; exact IZ]. cbn [fst]. unfold stands. rewrite (bind_keeps _ _ _ _ _ _ y B0 ltac:(assumption)), NN. simpl.
      rewrite SA; [rewrite PTree.gss; symmetry; assumption | ]. intros z0 IZ NZ. assert (z0 = y) by (eapply new_name_one; eauto). subst z0. contradiction.
Qed.

(** *** The caller *)

Lemma inl_seq: forall V sl, seq_of_labeled_statement (inl_cases T V sl) = inl T V (seq_of_labeled_statement sl).
Proof. induction sl; simpl; congruence. Qed.

Lemma inl_select: forall V n sl, select_switch n (inl_cases T V sl) = inl_cases T V (select_switch n sl).
Proof.
  intros V n sl.
  assert (D: select_switch_default (inl_cases T V sl) = inl_cases T V (select_switch_default sl)) by (induction sl as [ | [] s sl IH]; simpl; auto).
  assert (Q: select_switch_case n (inl_cases T V sl) = option_map (inl_cases T V) (select_switch_case n sl)) by (clear D; induction sl as [ | [z | ] s sl IH]; simpl; auto; destruct (zeq z n); auto).
  unfold select_switch. rewrite Q. destruct (select_switch_case n sl); simpl; auto.
Qed.

Lemma after_calls: forall V k k', after V k k' -> forall W, after W (call_cont k) (call_cont k').
Proof. induction 1; intros W; simpl; auto; [constructor | econstructor; eauto | eapply after_inside; eauto]. Qed.

Lemma inl_call_label: forall V o g al l k, find_label l (inl T V (Scall o g al)) k = None.
Proof. intros. destruct g; simpl; auto. destruct t; auto. destruct (inline T V o i al) eqn:IL; [eapply inline_label; eauto | reflexivity]. Qed.

Lemma inl_label: forall V l s k k', after V k k' ->
  match find_label l s k with
  | Some (s1, k1) => exists k1', find_label l (inl T V s) k' = Some (inl T V s1, k1') /\ after V k1 k1'
  | None => find_label l (inl T V s) k' = None end
with inl_label_cases: forall V l sl k k', after V k k' ->
  match find_label_ls l sl k with
  | Some (s1, k1) => exists k1', find_label_ls l (inl_cases T V sl) k' = Some (inl T V s1, k1') /\ after V k1 k1'
  | None => find_label_ls l (inl_cases T V sl) k' = None end.
Proof.
- intros V l. induction s; intros k k' AF; try reflexivity; try (rewrite inl_call_label; reflexivity); simpl.
  + pose proof (IHs1 _ _ (after_seq V s2 _ _ AF)) as X. destruct (find_label l s1 (Kseq s2 k)) as [[] | ]; [destruct X as (k1 & -> & X); eauto | rewrite X; apply IHs2; auto].
  + pose proof (IHs1 _ _ AF) as X. destruct (find_label l s1 k) as [[] | ]; [destruct X as (k1 & -> & X); eauto | rewrite X; apply IHs2; auto].
  + pose proof (IHs1 _ _ (after_loop1 V s1 s2 _ _ AF)) as X. destruct (find_label l s1 (Kloop1 s1 s2 k)) as [[] | ]; [destruct X as (k1 & -> & X); eauto | rewrite X; apply IHs2; constructor; auto].
  + apply inl_label_cases. constructor; auto.
  + destruct (ident_eq l l0); [eauto | apply IHs; auto].
- intros V l. induction sl; intros k k' AF; [reflexivity | ]. simpl. rewrite inl_seq.
  pose proof (inl_label V l s _ _ (after_seq V (seq_of_labeled_statement sl) _ _ AF)) as X.
  destruct (find_label l s (Kseq (seq_of_labeled_statement sl) k)) as [[] | ]; [destruct X as (k1 & -> & X); eauto | rewrite X; apply IHsl; auto].
Qed.

Lemma agree_both: forall o v le le', agree N le le' -> agree N (set_opttemp o v le) (set_opttemp o v le').
Proof. intros o v le le' AG x O. destruct o; simpl; auto. rewrite !PTree.gsspec. destruct (peq x i); auto. Qed.

Lemma bind_length: forall W Nm ps al M l, bind W Nm ps al = Some (M, l) -> length al = length ps.
Proof.
  induction ps as [ | [y ty] ps IH]; intros [ | a al] M l B; try discriminate B; auto. simpl in B. destruct (bind W Nm ps al) as [[] | ] eqn:B0; [ | discriminate B]. simpl. f_equal. eauto.
Qed.

Lemma at_at: forall f s k k' e le le' m t s2, loose_step ge (State f s k e le m) t s2 -> outer f e -> agree N le le' -> after (vars_of f) k k' -> mentioned N s = false ->
  runs_to (State (new f) (inl T (vars_of f) s) k' e le' m) s2.
Proof.
  intros * H OU AG AF O.
  assert (IC: (exists o g t1 t2 t3 al t0, s = Scall o (Evar g (Tfunction t1 t2 t3)) al /\ inline T (vars_of f) o g al = Some t0)
    \/ (forall o g al, s = Scall o g al -> inl T (vars_of f) s = s)).
  { destruct s; try (right; intros; discriminate). destruct e0; try (right; intros * X; inv X; reflexivity). destruct t0; try (right; intros * X; inv X; reflexivity). simpl. destruct (inline T (vars_of f) o i l) eqn:IL; [left; eauto 9 | right; auto]. }
  destruct IC as [(o & g & t1 & t2 & t3 & al & t0 & -> & IL) | IC].
  { replace (inl T (vars_of f) (Scall o (Evar g (Tfunction t1 t2 t3)) al)) with t0 by (simpl; rewrite IL; reflexivity).
    inversion H as [? ? s1 ? ? ? ? ? ? R FS | | ]; subst. apply reads_in_both in R.
    inversion FS as [? ? ? ? ? ? ? ? tyargs tyres cconv mo vf vl fd CF EF EA FF TF MO | ? ? ? NC ST]; subst; [ | exfalso; destruct s1; try discriminate NC; simpl in R; try discriminate R; destruct R; discriminate].
    destruct R as (-> & R1 & R2). simpl in O. rewrite !orb_false_iff in O. destruct O as ((_ & _) & O2).
    pose proof IL as IL0. unfold inline in IL. destruct (is_in g (vars_of f)) eqn:IV; [discriminate IL | ].
    destruct (T!g) as [[gf Nm] | ] eqn:TG; [ | discriminate IL].
    destruct (bind (assigned_in (fn_body gf)) Nm (fn_params gf) al) as [[M l] | ] eqn:B; [ | discriminate IL].
    destruct (TABLE _ _ _ TG) as (DM & _). inv R1.
    assert (FG: fd = Internal gf).
    { pose proof (proj1 (Genv.find_def_symbol (program_of_program p) g _) DM) as (b & FS1 & FD1).
      inv EF. match goal with X: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end; [rewrite (OU _ IV) in *; discriminate | ].
      match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end; try (match goal with X: access_mode _ = _ |- _ => discriminate X end).
      match goal with X: Genv.find_symbol _ g = Some _ |- _ => unfold fundef in X; change (Genv.find_symbol (Genv.globalenv (program_of_program p)) g = Some loc) in X; rewrite FS1 in X; inv X end.
      simpl in FF. destruct (Ptrofs.eq_dec _ _); [ | discriminate FF]. apply Genv.find_funct_ptr_iff in FF. pose proof (eq_trans (eq_sym FF) FD1) as X. inv X. reflexivity. }
    subst fd. simpl in TF. unfold type_of_function, type_of_params in TF. inv TF.
    assert (LE: mo = nil).
    { apply bind_length in B. apply list_forall2_length in R2.
      assert (Q: forall al tys vl, Clight.eval_exprlist ge e le m al tys vl -> length al = length tys) by (induction 1; simpl; auto).
      apply Q in EA. rewrite length_app, length_map in EA. destruct mo; auto. simpl in EA. lia. }
    subst mo. rewrite app_nil_r in EA.
    assert (RV: received (Internal gf) (map snd (fn_params gf)) vl = vl).
    { simpl. apply firstn_all2. assert (Q: forall al tys vl, Clight.eval_exprlist ge e le m al tys vl -> length vl = length tys) by (induction 1; simpl; auto). rewrite (Q _ _ _ EA). lia. }
    rewrite RV. eexists E0, _. split; [apply star_refl | ]. eapply rel_enter; eauto. }
  inversion H as [? ? s1 ? ? ? ? ? ? R FS | | ]; subst.
  inversion FS as [? ? ? ? ? ? ? ? tyargs tyres cconv mo vf vl fd CF EF EA FF TF MO | ? ? ? NC ST]; subst; apply reads_in_shape in R; cbn beta iota in R.
  { destruct R as (a0 & al0 & -> & R1 & R2). rewrite (IC _ _ _ eq_refl). simpl in O. rewrite !orb_false_iff in O. destruct O as ((_ & O1) & O2).
    destruct (old_reads ge tge N eq_refl same_symbols e le le' m _ _ AG R1 O1) as [S1 Q1]. destruct (old_reads_list ge tge N eq_refl same_symbols e le le' m _ _ AG R2 O2) as [S2 Q2].
    apply (one_way _ E0 (Callstate (fdef fd) (received fd tyargs vl) (Kcall optid (new f) e le' k') m)).
    - eapply loose_state; [apply in_call; eassumption | ]. rewrite <- (same_received fd). eapply full_call with (vf := vf) (more := mo); rewrite ?same_type; eauto using find_same.
      + apply (proj1 (old_eval ge tge N eq_refl same_symbols e le le' m AG)); auto.
      + apply (old_evals ge tge N eq_refl same_symbols e le le' m _ _ _ AG); auto.
    - apply rel_call; [destruct fd; auto; eapply find_old; eauto | ]. intros V. apply after_call; auto. }
  clear IC. assert (ONE: forall s0 s3 q, inl T (vars_of f) s = s0 -> reads_in tge e le' m s0 s3 -> calling (State (new f) s3 k' e le' m) = false -> step2 tge (State (new f) s3 k' e le' m) t q -> related s2 q ->
    runs_to (State (new f) (inl T (vars_of f) s) k' e le' m) s2).
  { intros s0 s3 q <- X Y Z W. exact (one_way _ _ _ _ (loose_state _ _ _ _ _ _ _ _ _ _ X (full_other _ _ _ _ Y Z)) W). }
  pose proof (fun a v => proj1 (old_eval ge tge N eq_refl same_symbols e le le' m AG) a v) as OE. pose proof (fun a b o bf => proj2 (old_eval ge tge N eq_refl same_symbols e le le' m AG) a b o bf) as OL.
  pose proof (fun a a' => old_reads ge tge N eq_refl same_symbols e le le' m a a' AG) as OR.
  unfold step2 in ST. inv ST; try discriminate NC; cbn beta iota in R.
  - destruct R as (x1 & x2 & -> & R1 & R2). simpl in O. rewrite !orb_false_iff in O. destruct O as [O1 O2]. destruct (OR _ _ R1 O1), (OR _ _ R2 O2).
    eapply ONE; [reflexivity | apply in_assign; eassumption | reflexivity | eapply step_assign; [apply OL; eassumption | apply OE; eassumption | eassumption | apply same_assign; eassumption] | ].
    apply rel_at with (s := Sskip); auto.
  - destruct R as (x1 & -> & R1). simpl in O. rewrite !orb_false_iff in O. destruct O as [O1 O2]. destruct (OR _ _ R1 O2).
    eapply ONE; [reflexivity | apply in_set; eassumption | reflexivity | apply step_set; apply OE; eassumption | ].
    apply rel_at with (s := Sskip); auto. apply (agree_both (Some id)); auto.
  - destruct R as (al3 & -> & R1). simpl in O. rewrite !orb_false_iff in O. destruct O as [O1 O2]. destruct (old_reads_list ge tge N eq_refl same_symbols e le le' m _ _ AG R1 O2) as [S2 Q2].
    eapply ONE; [reflexivity | apply in_builtin; eassumption | reflexivity | eapply step_builtin; [apply (old_evals ge tge N eq_refl same_symbols e le le' m _ _ _ AG); eassumption | eapply external_call_symbols_preserved; [exact (Genv.senv_transf progmatch) | eassumption]] | ].
    apply rel_at with (s := Sskip); auto. apply agree_both; auto.
  - subst s. eapply plain_way; [constructor | ]. apply rel_at; auto. constructor; auto.
  - subst s. inv AF. eapply plain_way; [constructor | ]. apply rel_at; auto.
  - subst s. inv AF. eapply plain_way; [constructor | ]. apply rel_at with (s := Scontinue); auto.
  - subst s. inv AF. eapply plain_way; [constructor | ]. apply rel_at with (s := Sbreak); auto.
  - destruct R as (x1 & -> & R1). simpl in O. rewrite !orb_false_iff in O. destruct O as ((O1 & _) & _). destruct (OR _ _ R1 O1).
    eapply ONE; [reflexivity | apply in_if; eassumption | reflexivity | eapply step_ifthenelse; [apply OE; eassumption | eassumption] | ].
    destruct b; apply rel_at; auto.
  - subst s. eapply plain_way; [constructor | ]. apply rel_at; auto. constructor; auto.
  - assert (X: s1 = s) by (match goal with X: _ \/ _ |- _ => destruct X; subst; auto end). subst s1. inv AF. eapply ONE; [reflexivity | apply in_same | | apply step_skip_or_continue_loop1 | ].
    + match goal with X: _ \/ _ |- _ => destruct X; subst; reflexivity end.
    + match goal with X: _ \/ _ |- _ => destruct X; subst; auto end.
    + apply rel_at; auto. constructor; auto.
  - subst s. inv AF. eapply plain_way; [apply step_break_loop1 | ]. apply rel_at with (s := Sskip); auto.
  - subst s. inv AF. eapply plain_way; [apply step_skip_loop2 | ]. apply rel_at with (s := Sloop s0 s3); auto.
  - subst s. inv AF. eapply plain_way; [apply step_break_loop2 | ]. apply rel_at with (s := Sskip); auto.
  - subst s. eapply plain_way; [apply step_return_0; eassumption | ]. apply rel_return. eapply after_calls; eauto.
  - destruct R as (x1 & -> & R1). simpl in O. destruct (OR _ _ R1 O).
    eapply ONE; [reflexivity | apply in_return; eassumption | reflexivity | eapply step_return_1; [apply OE; eassumption | eassumption | eassumption] | ].
    apply rel_return. eapply after_calls; eauto.
  - subst s. eapply plain_way; [apply step_skip_call; [inv AF; auto | eassumption] | ]. apply rel_return. intros V. pose proof (after_calls _ _ _ AF V) as X.
    inv AF; try contradiction; exact X.
  - destruct R as (x1 & -> & R1). simpl in O. rewrite !orb_false_iff in O. destruct O as [O1 _]. destruct (OR _ _ R1 O1).
    eapply ONE; [reflexivity | apply Loose.in_switch; eassumption | reflexivity | eapply step_switch; [apply OE; eassumption | eassumption] | ].
    change (related (State f (seq_of_labeled_statement (select_switch n sl)) (Kswitch k) e le m) (State (new f) (seq_of_labeled_statement (select_switch n (inl_cases T (vars_of f) sl))) (Kswitch k') e le' m)).
    rewrite inl_select, inl_seq. apply rel_at; auto. constructor; auto.
  - assert (X: s1 = s) by (match goal with X: _ \/ _ |- _ => destruct X; subst; auto end). subst s1. inv AF. eapply ONE; [reflexivity | apply in_same | | apply step_skip_break_switch | ].
    + match goal with X: _ \/ _ |- _ => destruct X; subst; reflexivity end.
    + match goal with X: _ \/ _ |- _ => destruct X; subst; auto end.
    + apply rel_at with (s := Sskip); auto.
  - subst s. inv AF. eapply plain_way; [apply step_continue_switch | ]. apply rel_at with (s := Scontinue); auto.
  - subst s. eapply plain_way; [constructor | ]. apply rel_at; auto.
  - subst s. pose proof (inl_label (vars_of f) lbl (fn_body f) _ _ (after_calls _ _ _ AF (vars_of f))) as X. match goal with Y: find_label _ _ _ = _ |- _ => rewrite Y in X end.
    destruct X as (k1 & X & AF1). eapply plain_way; [apply step_goto; exact X | ]. apply rel_at; auto.
Qed.

Lemma at_enter: forall f o g gf Nm al al' vl t k k' e le le' m t1 s2, loose_step ge (Callstate (Internal gf) vl (Kcall o f e le k) m) t1 s2 ->
  outer f e -> agree N le le' -> after (vars_of f) k k' ->
  T!g = Some (gf, Nm) -> inline T (vars_of f) o g al = Some t -> existsb (mentions N) al = false ->
  list_forall2 (reads ge e le m) al al' -> Clight.eval_exprlist ge e le m al' (map snd (fn_params gf)) vl ->
  runs_to (State (new f) t k' e le' m) s2.
Proof.
  intros * H OU AG AF TG IL O R E. inversion H as [ | ? ? ? ? ? ? ST | ]; subst. inv ST.
  match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end.
  destruct (TABLE _ _ _ TG) as (_ & FV & NR & NW). unfold inline in IL. destruct (is_in g (vars_of f)); [discriminate IL | ]. rewrite TG in IL.
  destruct (bind (assigned_in (fn_body gf)) Nm (fn_params gf) al) as [[M l] | ] eqn:B; [ | discriminate IL].
  destruct (flat (vars_of f) M o (fn_return gf) 100 _ _ nil) as [s0 | ] eqn:FL; inv IL.
  match goal with X: alloc_variables _ _ _ _ _ _ |- _ => rewrite FV in X; inv X end.
  match goal with X: bind_parameter_temps _ _ _ = Some ?z |- _ => rename z into le1 end.
  assert (LG: list_forall2 (fun x v => le1!(fst x) = Some v) (fn_params gf) vl).
  { match goal with X: bind_parameter_temps _ _ _ = Some le1, Y: list_norepet (var_names (fn_params gf)) |- _ => revert X Y end. clear.
    generalize (create_undef_temps (fn_temps gf)). generalize (fn_params gf). intros ps. revert vl. induction ps as [ | [y ty] ps IH]; intros [ | v vl] le0 B NR; try discriminate B; [constructor | ].
    simpl in B. simpl in NR. inv NR. constructor; [ | eapply IH; eauto]. simpl.
    assert (K: forall ps vl le0 y, bind_parameter_temps ps vl le0 = Some le1 -> ~ In y (var_names ps) -> le1!y = le0!y).
    { clear. induction ps as [ | [z tz] ps IH]; intros [ | v vl] le0 y B NI; try discriminate B; [inv B; auto | ]. simpl in B, NI. rewrite (IH _ _ _ B) by auto. apply PTree.gso. auto. }
    rewrite (K _ _ _ _ B) by auto. apply PTree.gss. }
  destruct (bind_run Nm _ NR NW _ _ _ _ B ltac:(eassumption) O (new f) e le _ _ _ le1 R E LG s0 k' le' AG) as (le2 & S1 & AG2 & _ & I).
  exists E0. eexists. split; [exact S1 | ]. eapply rel_flat with (rest := nil) (A := var_names (fn_params gf)); eauto. eapply bind_right; eauto.
Qed.

Lemma at_return: forall v k k' m t s2, loose_step ge (Returnstate v k m) t s2 -> (forall V, after V k k') -> runs_to (Returnstate v k' m) s2.
Proof.
  intros * H AF. inversion H as [ | | ? ? ? ? ? ST]; subst. inv ST. specialize (AF nil). inv AF; (eapply plain_way; [constructor | ]).
- apply rel_at with (s := Sskip); auto. apply agree_both; auto.
- eapply rel_ren with (A1 := more optid A) (A := more optid A) (D := D); [eassumption | eapply agree_set; eauto | eassumption | eassumption | left; reflexivity | right; right; eassumption | | eapply inside_set; eauto | eassumption].
  destruct optid; simpl; auto using incl_tl.
Qed.

Lemma related_step: forall s t s' q, loose_step ge s t s' -> old_state s -> related s q -> runs_to q s'.
Proof.
  intros * H O R. inv R.
- eapply at_at; eauto. apply O.
- eapply at_enter; eauto.
- eapply at_ren; eauto.
- eapply at_flat; eauto.
- inversion H as [ | | ? ? ? ? ? ST]; subst. inv ST. eexists E0, _. split; [apply star_refl | ]. apply rel_at with (s := Sskip); auto.
- inversion H as [ | ? ? ? ? ? ? ST | ]; subst. inv ST.
  + match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => destruct (entry_agree _ _ _ _ _ _ ltac:(eassumption) X) as (le' & X1 & AG & OU) end.
    eapply plain_way; [apply step_internal_function; exact X1 | ]. apply rel_at; auto.
  + eapply plain_way; [apply step_external_function; eapply external_call_symbols_preserved; [exact (Genv.senv_transf progmatch) | eassumption] | ]. apply rel_return; auto.
- eapply at_return; eauto.
Qed.

Lemma star_related: forall s t s', star loose_step ge s t s' -> old_state s -> forall q, related s q -> exists t' q', star loose_step tge q t' q' /\ related s' q'.
Proof.
  induction 1; intros O q R; [exists E0, q; split; [apply star_refl | auto] | ].
  destruct (related_step _ _ _ _ H O R) as (t3 & q1 & S1 & R1). destruct (IHstar (old_step _ _ _ H O) _ R1) as (t4 & q2 & S2 & R2).
  exists (t3 ** t4), q2. split; auto. eapply star_trans; eauto.
Qed.

(** ** The same memory and values *)

(** The states of the two programs. The memory is the same. In the caller, the old variables are the same. In a function that is written into its caller, [stands] says where the values of its variables are. *)

Inductive like : state -> state -> Prop :=
  | like_caller: forall f s k k' e le le' m, agree N le le' -> like (State f s k e le m) (State (new f) (inl T (vars_of f) s) k' e le' m)
  | like_inside: forall f g s s' k k' leg e le' m V M A, right N M -> inside tge M e A leg le' ->
      (exists b c A', renamed V M b c A s s' A') \/ (exists n o rest, flat V M o (fn_return g) n A s rest = Some s') ->
      like (State g s k empty_env leg m) (State (new f) s' k' e le' m)
  | like_enter: forall f g gf Nm vl t k k' e le' m, T!g = Some (gf, Nm) -> like (Callstate (Internal gf) vl k m) (State (new f) t k' e le' m)
  | like_back: forall f v k k' e le' m, k <> Kstop -> like (Returnstate v k m) (State (new f) Sskip k' e le' m)
  | like_call: forall fd args k k' m, like (Callstate fd args k m) (Callstate (fdef fd) args k' m)
  | like_return: forall v k k' m, (k = Kstop -> k' = Kstop) -> like (Returnstate v k m) (Returnstate v k' m).

Lemma related_like: forall s q, related s q -> like s q.
Proof.
  intros * R. inv R.
- constructor; auto.
- econstructor; eauto.
- eapply like_inside; eauto 6.
- eapply like_inside; eauto 6.
- apply like_back. discriminate.
- constructor.
- constructor. intros ->. match goal with X: forall V, after V _ _ |- _ => specialize (X nil); inv X end. reflexivity.
Qed.

Theorem with_table_covers: forall s0 t s, initial_state p s0 -> star loose_step ge s0 t s ->
  exists q0, initial_state (with_table T p) q0 /\ exists t' q, star loose_step tge q0 t' q /\ like s q.
Proof.
  intros * I R. inv I. exists (Callstate (fdef f) nil Kstop m0). split.
- apply initial_state_intro with (b := b).
  + exact (Genv.init_mem_transf progmatch H).
  + change (Genv.find_symbol tge (prog_main p) = Some b). rewrite same_symbols. exact H0.
  + exact (Genv.find_funct_ptr_transf progmatch _ H1).
  + rewrite same_type. exact H2.
- assert (OF: match f with Internal f => old_function N f = true | _ => True end).
  { destruct f; auto. apply (find_old (Vptr b Ptrofs.zero)). simpl. destruct (Ptrofs.eq_dec _ _); [exact H1 | contradiction]. }
  destruct (star_related _ _ _ R) with (q := Callstate (fdef f) nil Kstop m0) as (t' & q & S1 & R1).
  + destruct f; simpl; [split; [apply old_body; exact OF | ] | ]; constructor.
  + apply rel_call; auto. intros V. constructor.
  + exists t', q. split; auto. apply related_like; auto.
Qed.

End INLINED.

(** ** The table *)

Lemma new_in_all: forall r g Nm y x, In (g, Nm) r -> In (y, x) Nm -> is_new (new_in r) x = true.
Proof.
  assert (K: forall (l: names) t x, t!x = Some tt -> (fold_left (fun t y => PTree.set (snd y) tt t) l t)!x = Some tt).
  { induction l as [ | [y z] l IH]; simpl; intros; auto. apply IH. rewrite PTree.gsspec. destruct (peq x z); auto. }
  assert (KK: forall (r: round) t x, t!x = Some tt -> (fold_left (fun t x => fold_left (fun t y => PTree.set (snd y) tt t) (snd x) t) r t)!x = Some tt).
  { induction r as [ | [g l] r IH]; simpl; intros; auto. }
  intros r g Nm y x I1 I2. unfold is_new, new_in. generalize (PTree.empty unit). induction r as [ | [g0 l] r IH]; [contradiction | ]. intros t. destruct I1 as [I1 | I1]; [ | apply IH; auto].
  inv I1. simpl. rewrite KK; auto. clear IH KK. revert t. induction Nm as [ | [y0 x0] l IH]; [contradiction | ]. intros t. destruct I2 as [I2 | I2]; [ | apply IH; auto]. inv I2. simpl. apply K, PTree.gss.
Qed.

Lemma table_right: forall p r g f Nm, (table_of p r)!g = Some (f, Nm) ->
  (prog_defmap p)!g = Some (Gfun (Internal f)) /\ fn_vars f = nil /\ list_norepet (map snd Nm) /\ forall y x, In (y, x) Nm -> is_new (new_in r) x = true.
Proof.
  intros p r g f Nm E.
  assert (X: In (g, Nm) r /\ (prog_defmap p)!g = Some (Gfun (Internal f)) /\ fn_vars f = nil /\ list_norepet (map snd Nm)).
  { unfold table_of in E. induction r as [ | [g0 l] r IH]; simpl in E; [rewrite PTree.gempty in E; discriminate E | ].
    assert (D: forall P: Prop, (In (g, Nm) r /\ P) -> In (g, Nm) ((g0, l) :: r) /\ P) by (simpl; tauto).
    destruct ((prog_defmap p)!g0) as [[[f0 | ] | ] | ] eqn:DM; auto. destruct (fn_vars f0) eqn:FV; auto. destruct (list_norepet_dec _ _) as [NR | ]; auto.
    rewrite PTree.gsspec in E. destruct (peq g g0) as [-> | ]; auto. inv E. simpl. auto. }
  destruct X as (I & A & B & C). repeat split; auto. intros y x IN. eapply new_in_all; eauto.
Qed.

Lemma all_old_right: forall r p, all_old r p = true -> forall id f, In (id, Gfun (Internal f)) (prog_defs p) -> old_function (new_in r) f = true.
Proof. unfold all_old. intros * A id f I. rewrite forallb_forall in A. exact (A _ I). Qed.

(** ** Rounds *)

Definition like_in (r: round) (p: program) (s q: state) : Prop := (inlined r p = p /\ s = q) \/ like p (table_of p r) (new_in r) s q.

Theorem inlined_covers: forall r p s0 t s, initial_state p s0 -> star loose_step (globalenv p) s0 t s ->
  exists q0, initial_state (inlined r p) q0 /\ exists t' q, star loose_step (globalenv (inlined r p)) q0 t' q /\ like_in r p s q.
Proof.
  intros * I R. assert (D: inlined r p = p \/ inlined r p = with_table (table_of p r) p /\ all_old r p = true).
  { unfold inlined. destruct r; auto. destruct (all_old _ _); auto. }
  destruct D as [D | [D A]].
- rewrite D. exists s0. split; [exact I | ]. exists t, s. split; [exact R | left; auto].
- destruct (with_table_covers p _ (new_in r) (all_old_right _ _ A) (table_right p r) _ _ _ I R) as (q0 & I0 & t' & q & R0 & L).
  rewrite D. exists q0. split; [exact I0 | ]. exists t', q. split; [exact R0 | right; exact L].
Qed.

Fixpoint likes (l: list round) (p: program) (s q: state) : Prop :=
  match l with nil => s = q | r :: l => exists u, like_in r p s u /\ likes l (inlined r p) u q end.

(** Each run of the program is one of the new one. *)

Theorem inlined_all_covers: forall l p s0 t s, initial_state p s0 -> star loose_step (globalenv p) s0 t s ->
  exists q0, initial_state (inlined_all l p) q0 /\ exists t' q, star loose_step (globalenv (inlined_all l p)) q0 t' q /\ likes l p s q.
Proof.
  induction l as [ | r l IH]; intros * I R; [exists s0; split; [exact I | exists t, s; split; [exact R | reflexivity]] | ].
  destruct (inlined_covers r _ _ _ _ I R) as (u0 & I1 & t1 & u & R1 & L1). destruct (IH _ _ _ _ I1 R1) as (q0 & I2 & t2 & q & R2 & L2).
  exists q0. split; [exact I2 | ]. exists t2, q. split; [exact R2 | exists u; auto].
Qed.
