(** * What a function stores in a container, or returns, can be released

  [Strays] looks for mistakes such as [b->data = "abc"], and says nothing where it does not know what is stored. This is a check in the other direction: it passes only if every pointer that a function
  assigns to memory is surely one that the caller can release, and [stores_sound] proves this.

  It does not follow the ways through the function. It looks for a set of temporaries that only ever get such pointers: [NULL], the result of a function that returns something to release,
  a parameter that the caller gives to release, what is in the container already, or what another of these temporaries holds. So it does not matter in which order the statements are executed, also with [goto].

  The same check is for what a function returns, if its claim says that this is to be released: see [returns_sound].

  What was assigned as a number, or copied by a function like [memcpy], is not part of this. *)

From Stdlib Require Import Classical.
From compcert Require Import Coqlib Maps Integers AST Values Memory Globalenvs Ctypes Cop Clight.
From Verown Require Inplace.
From Verown Require Import Ownership ClightMonitor Loose Numbers Frames Runs Bodies Leaks Strays Checker.

(** ** The check *)

(** [a] without conversions from pointers to pointers, which do not change the value. *)

Fixpoint bare (a: expr) : expr := match a with Ecast a' (Tpointer _ _) => bare a' | _ => a end.

(** A place in a local variable. What is stored there is not for the caller. *)

Fixpoint own_place (e: env) (a: expr) : bool :=
  match a with
  | Evar x _ => is_local e x
  | Efield a _ _ => own_place e a
  | _ => false
  end.

Section CHECK.

Variables (sp cl: spec) (e: env).
Variable plain: type -> bool.    (**r nothing of this type is a pointer *)
Variable gives: bool.    (**r what it returns is to be released *)
Variable home: option (ident * ident * type).    (**r the parameter that points to the container, and its pointer *)

(** The function that is called returns something to release, as its signature or its claim says. *)

Definition promises_owned (a: expr) : bool :=
  match callee sp e a with
  | Some sg => only_passes sg
  | None => match callee cl e a with Some sg => only_passes sg | None => false end
  end.

(** [G] are the temporaries that only get such pointers. *)

Definition certain (G: ident -> bool) (a: expr) : bool :=
  is_null a || match bare a with
    | Etempvar x (Tpointer _ _) => G x
    | Efield (Ederef (Etempvar b _) ty) x (Tpointer _ _) =>
        match home with Some (b', x', ty') => peq b b' && peq x x' && type_eq ty ty' | None => false end
    | _ => false end.

(** The parameter keeps its value. *)

Definition spares (x: ident) : bool := match home with Some (b, _, _) => negb (peq x b) | None => true end.

Definition fits (G: ident -> bool) (s: statement) : bool :=
  match s with
  | Sset x a => spares x && (negb (G x) || certain G a)
  | Scall (Some x) a _ => spares x && (negb (G x) || promises_owned a)
  | Sbuiltin (Some x) _ _ _ => spares x && negb (G x)
  | Sassign a1 a2 => plain (typeof a1) || own_place e a1 || certain G a2
  | Sreturn (Some a) => negb gives || certain G a
  | _ => true
  end.

Fixpoint every (q: statement -> bool) (s: statement) : bool :=
  q s && match s with
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => every q s1 && every q s2
  | Sswitch _ sl => every_case q sl
  | Slabel _ s => every q s
  | _ => true
  end
with every_case (q: statement -> bool) (sl: labeled_statements) : bool :=
  match sl with LSnil => true | LScons _ s sl => every q s && every_case q sl end.

(** The temporaries of [G] that may get something else. *)

Fixpoint losers (G: ident -> bool) (s: statement) : list ident :=
  match s with
  | Sset x a => if certain G a then nil else x :: nil
  | Scall (Some x) a _ => if promises_owned a then nil else x :: nil
  | Sbuiltin (Some x) _ _ _ => x :: nil
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => losers G s1 ++ losers G s2
  | Sswitch _ sl => losers_case G sl
  | Slabel _ s => losers G s
  | _ => nil
  end
with losers_case (G: ident -> bool) (sl: labeled_statements) : list ident :=
  match sl with LSnil => nil | LScons _ s sl => losers G s ++ losers_case G sl end.

End CHECK.

Local Arguments fits : simpl never.

Definition member (G: PTree.t unit) (x: ident) : bool := match G!x with Some _ => true | None => false end.

(** The parameters that the caller gives to release, but not the container itself. *)

Fixpoint given_ones (out: option nat) (n: nat) (params: list (ident * type)) (ml: list pmode) : list ident :=
  match params, ml with
  | (x, _) :: params, m :: ml =>
      let l := given_ones out (S n) params ml in
      match m with PDrop => if match out with Some i => Nat.eqb i n | None => false end then l else x :: l | _ => l end
  | _, _ => nil
  end.

(** A temporary that is lost can make others lost. If this takes too long, then the check fails: [all_released] does not take the result for granted. *)

Fixpoint settle_down (n: nat) (f: PTree.t unit -> list ident) (G: PTree.t unit) : PTree.t unit :=
  match n with
  | O => G
  | S n => match filter (member G) (f G) with nil => G | l => settle_down n f (fold_left (fun G x => PTree.remove x G) l G) end
  end.

Definition home_of (ce: composite_env) (f: function) (sg: fsig) : option (ident * ident * type) :=
  match sig_out sg with
  | Some n => match nth_error (fn_params f) n with
      | Some (b, Tpointer ty _) =>
          if Inplace.unchanged b (fn_body f) then option_map (fun x => (b, x, ty)) (Inplace.only_pointer ce ty) else None
      | _ => None end
  | None => None end.

Definition surely (ce: composite_env) (sp cl: spec) (f: function) (sg: fsig) : PTree.t unit :=
  let G0 := fold_left (fun G x => PTree.set x tt G) (given_ones (sig_out sg) 0 (fn_params f) (sig_params sg) ++ map fst (fn_temps f)) (PTree.empty _) in
  settle_down 50 (fun G => losers sp cl (locals (fn_vars f) empty_env) (home_of ce f sg) (member G) (fn_body f)) G0.

(** The parameters in [G] must be among those that are given. *)

Definition all_released_but (ce: composite_env) (plain: type -> bool) (gives: bool) (sp cl: spec) (f: function) (sg: fsig) : bool :=
  let G := surely ce sp cl f sg in
  let given := given_ones (sig_out sg) 0 (fn_params f) (sig_params sg) in
  forallb (fun x => negb (member G (fst x)) || existsb (Pos.eqb (fst x)) given) (fn_params f)
  && every (fits sp cl (locals (fn_vars f) empty_env) plain gives (home_of ce f sg) (member G)) (fn_body f).

Definition all_released (sp cl: spec) (ce: composite_env) : function -> fsig -> bool := all_released_but ce (numbers_only ce 20) false sp cl.

(** The same for what the function returns. Here, it does not matter what it assigns to memory. *)

Definition returns_pointer (f: function) : bool := match fn_return f with Tpointer _ _ => true | _ => false end.

Definition result_released (sp cl: spec) (ce: composite_env) (f: function) (sg: fsig) : bool :=
  returns_pointer f && all_released_but ce (fun _ => true) true sp cl f sg.

(** The first assignment or [return] that does not pass, to show it. *)

Fixpoint first_not (q: statement -> bool) (s: statement) : option statement :=
  match s with
  | Sassign _ _ | Sreturn _ => if q s then None else Some s
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => first_of (first_not q s1) (first_not q s2)
  | Sswitch _ sl => first_case q sl
  | Slabel _ s => first_not q s
  | _ => None
  end
with first_case (q: statement -> bool) (sl: labeled_statements) : option statement :=
  match sl with LSnil => None | LScons _ s sl => first_of (first_not q s) (first_case q sl) end.

Definition not_released (sp cl: spec) (ce: composite_env) (f: function) (sg: fsig) : option statement :=
  first_not (fits sp cl (locals (fn_vars f) empty_env) (numbers_only ce 20) false (home_of ce f sg) (member (surely ce sp cl f sg))) (fn_body f).

Definition not_returned (sp cl: spec) (ce: composite_env) (f: function) (sg: fsig) : option statement :=
  first_not (fits sp cl (locals (fn_vars f) empty_env) (fun _ => true) true (home_of ce f sg) (member (surely ce sp cl f sg))) (fn_body f).

(** It assigns a pointer itself, or something that may have one. *)

Definition stores_pointer (ce: composite_env) (f: function) : bool :=
  negb (every (fun s => match s with
    | Sassign a1 _ => numbers_only ce 20 (typeof a1) || own_place (locals (fn_vars f) empty_env) a1 | _ => true end) (fn_body f)).

(** ** What it means *)

Section MEANING.

Variables (sp cl: spec) (p: program) (f: function) (sg: fsig).
Variables (K: cont) (vargs: list val) (m0: mem).
Hypothesis KC: is_call_cont K.

Local Notation ge := (globalenv p).
Local Notation start := (Callstate (Internal f) vargs K m0).

(** [v] is [NULL], or exactly the pointer that the caller gave to release, that was in the container at some time of this call, or that a call returned which the function has made since. The signature or claim of the function that was called says that
  its result is to be released. *)

Inductive to_release : val -> Prop :=
  | is_nothing: forall v, a_null v -> to_release v
  | was_given: forall n v, nth_error vargs n = Some v -> nth_error (sig_params sg) n = Some PDrop -> sig_out sg <> Some n -> to_release v
  | was_there: forall n b x ty at1 t1 t2 at2 s k e le m v,
      sig_out sg = Some n -> nth_error (fn_params f) n = Some (b, Tpointer ty at1) -> Inplace.only_pointer (prog_comp_env p) ty = Some x ->
      run_to ge K start (State f s k e le m) -> call_cont k = K -> le!b = nth_error vargs n ->
      eval_expr ge e le m (Efield (Ederef (Etempvar b t1) ty) x (Tpointer t2 at2)) v -> to_release v
  | was_returned: forall x a al k e le m t s v m1, let k1 := Kcall (Some x) f e le k in
      run_to ge K start (State f (Scall (Some x) a al) k e le m) -> call_cont k = K ->
      loose_step ge (State f (Scall (Some x) a al) k e le m) t s -> run_to ge k1 s (Returnstate v k1 m1) ->
      promises_owned sp cl e a = true -> to_release v.

(** ** The proof *)

Variable plain: type -> bool.
Variable gives: bool.
Notation home := (home_of (prog_comp_env p) f sg).
Variable G: ident -> bool.
Local Notation e0 := (locals (fn_vars f) empty_env).
Local Notation q := (fits sp cl e0 plain gives home G).
Local Notation ok := (every q).

Hypothesis BODY: ok (fn_body f) = true.
Hypothesis POINTER: gives = true -> returns_pointer f = true.

Definition sure (le: temp_env) : Prop :=
  (forall x v, G x = true -> le!x = Some v -> v = Vundef \/ to_release v)
  /\ (forall n b ty, sig_out sg = Some n -> nth_error (fn_params f) n = Some (b, ty) -> home <> None -> le!b = nth_error vargs n).

Inductive ours : cont -> Prop :=
  | ours_end: ours K
  | ours_seq: forall s k, ok s = true -> ours k -> ours (Kseq s k)
  | ours_loop1: forall s1 s2 k, ok s1 = true -> ok s2 = true -> ours k -> ours (Kloop1 s1 s2 k)
  | ours_loop2: forall s1 s2 k, ok s1 = true -> ok s2 = true -> ours k -> ours (Kloop2 s1 s2 k)
  | ours_switch: forall k, ours k -> ours (Kswitch k).

Lemma ours_call_cont: forall k, ours k -> call_cont k = K.
Proof using KC. induction 1; simpl; auto using call_cont_id. Qed.

Inductive inside_run : state -> Prop :=
  | in_itself: forall s k e le m, ok s = true -> sure le -> ours k -> agree e0 e -> inside_run (State f s k e le m)
  | in_call: forall o a al k e le m t s1 s, q (Scall o a al) = true -> sure le -> ours k -> agree e0 e ->
      run_to ge K start (State f (Scall o a al) k e le m) -> loose_step ge (State f (Scall o a al) k e le m) t s1 ->
      run_to ge (Kcall o f e le k) s1 s -> over (Kcall o f e le k) (cont_in s) -> inside_run s
  | at_end: forall v m, (gives = true -> v = Vundef \/ to_release v) -> inside_run (Returnstate v K m).

Lemma every_itself: forall s, ok s = true -> q s = true.
Proof using. intros s X. destruct s; exact (proj1 (andb_prop (q _) _ X)). Qed.

Lemma every_seq: forall sl, every_case q sl = true -> ok (seq_of_labeled_statement sl) = true.
Proof using. induction sl; simpl; intros U; auto. apply andb_true_iff in U. destruct U as [U1 U2]. rewrite U1. simpl. auto. Qed.

Lemma every_select: forall z sl, every_case q sl = true -> every_case q (select_switch z sl) = true.
Proof using.
  intros z sl U. unfold select_switch.
  assert (C: forall sl sl', every_case q sl = true -> select_switch_case z sl = Some sl' -> every_case q sl' = true).
  { induction sl0 as [ | [ | ] ? ? IH]; simpl; intros sl' U0 E; try discriminate; pose proof U0 as U1; apply andb_true_iff in U1; destruct U1 as [_ U1]; eauto.
    destruct (zeq _ _); [inv E; exact U0 | eauto]. }
  destruct (select_switch_case z sl) eqn:E; [eauto | ]. clear C E.
  induction sl as [ | [ | ] ? ? IH]; simpl in *; auto. apply andb_true_iff in U. tauto.
Qed.

Lemma find_label_ours: forall lbl s k s' k', ours k -> ok s = true -> find_label lbl s k = Some (s', k') -> ok s' = true /\ ours k'
with find_label_ours_cases: forall lbl sl k s' k', ours k -> every_case q sl = true -> find_label_ls lbl sl k = Some (s', k') -> ok s' = true /\ ours k'.
Proof using.
- destruct s; intros k s' k' O U E; simpl in U, E; try discriminate.
  + apply andb_true_iff in U. destruct U as [U1 U2].
    destruct (find_label lbl s1 (Kseq s2 k)) as [[? ?] | ] eqn:F1; [inv E; eapply find_label_ours; [ | exact U1 | exact F1]; constructor; auto | eauto].
  + apply andb_true_iff in U. destruct U as [U1 U2].
    destruct (find_label lbl s1 k) as [[? ?] | ] eqn:F1; [inv E; eapply find_label_ours; [exact O | exact U1 | exact F1] | eauto].
  + apply andb_true_iff in U. destruct U as [U1 U2].
    destruct (find_label lbl s1 (Kloop1 s1 s2 k)) as [[? ?] | ] eqn:F1; [inv E; eapply find_label_ours; [ | exact U1 | exact F1]; constructor; auto | ].
    eapply find_label_ours; [ | exact U2 | exact E]; constructor; auto.
  + eapply find_label_ours_cases; [ | exact U | exact E]. constructor; auto.
  + destruct (ident_eq lbl l); [inv E; auto | eauto].
- destruct sl as [ | o s sl]; intros k s' k' O U E; simpl in U, E; try discriminate.
  apply andb_true_iff in U. destruct U as [U1 U2].
  destruct (find_label lbl s (Kseq (seq_of_labeled_statement sl) k)) as [[? ?] | ] eqn:F1;
    [inv E; eapply find_label_ours; [ | exact U1 | exact F1]; constructor; auto using every_seq | eauto].
Qed.

Lemma bare_value: forall e le m a v, eval_expr ge e le m a v -> (exists t at1, typeof (bare a) = Tpointer t at1) ->
  eval_expr ge e le m (bare a) v /\ exists t at1, typeof a = Tpointer t at1.
Proof using.
  induction a; intros v EV P; simpl in P |- *; auto. destruct t; auto.
  split; [ | eauto]. inv EV; [ | match goal with Z: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Z end].
  match goal with Z: eval_expr _ _ _ _ a ?v1 |- _ => destruct (IHa _ Z P) as (E & t1 & at1 & T) end. rewrite T in *.
  match goal with Z: sem_cast _ _ _ _ = _ |- _ => unfold sem_cast in Z; simpl in Z; destruct v1; try discriminate Z; inv Z; exact E end.
Qed.

Lemma certain_value: forall s k e le m a v, run_to ge K start (State f s k e le m) -> call_cont k = K ->
  eval_expr ge e le m a v -> certain home G a = true -> sure le -> v = Vundef \/ to_release v.
Proof using BODY.
  unfold certain; intros * R CK EV C [SU HO]. apply orb_true_iff in C. destruct C as [C | C].
- right. apply is_nothing. eapply null_value; eauto.
- assert (P: exists t at1, typeof (bare a) = Tpointer t at1).
  { destruct (bare a); try discriminate C; simpl; repeat match type of C with match ?x with _ => _ end = _ => destruct x; try discriminate C end; eauto. }
  destruct (bare_value _ _ _ _ _ EV P) as [E _]. clear EV P. destruct (bare a) as [ | | | | | x ty | | | | | | a1 x ty | | ]; try discriminate C.
  + destruct ty; try discriminate C. inv E; [ | match goal with Z: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Z end]. eapply SU; eauto.
  + destruct a1 as [ | | | | | | a1 ty1 | | | | | | | ]; try discriminate C. destruct a1 as [ | | | | | b tb | | | | | | | | ]; try discriminate C.
    destruct ty; try discriminate C. destruct home as [[[b' x'] ty'] | ] eqn:HM; [ | discriminate C].
    destruct (peq b b'); [ | discriminate C]. destruct (peq x x'); [ | discriminate C]. destruct (type_eq ty1 ty'); [ | discriminate C]. subst b' x' ty'.
    unfold home_of in HM.
    destruct (sig_out sg) as [n | ] eqn:SO; [ | discriminate HM]. destruct (nth_error (fn_params f) n) as [[c tc] | ] eqn:NP; [ | discriminate HM].
    destruct tc; try discriminate HM. destruct (Inplace.unchanged _ _); [ | discriminate HM]. destruct (Inplace.only_pointer _ _) eqn:OP; [ | discriminate HM]. simpl in HM. inv HM.
    right. eapply was_there; [exact SO | exact NP | exact OP | exact R | exact CK | eapply HO; [reflexivity | exact NP | discriminate] | exact E].
Qed.

Lemma null_cast: forall v ty t at1 m v', a_null v -> sem_cast v ty (Tpointer t at1) m = Some v' -> a_null v'.
Proof using.
  intros * N C. unfold sem_cast in C. destruct N as [-> | ->]; destruct ty as [ | [] [] | [] | [] | | | | | ]; simpl in C; try discriminate C; inv C; unfold a_null; auto.
Qed.

(** What is returned is converted to the type of the function. *)

Lemma certain_result: forall s k e le m a v v', run_to ge K start (State f s k e le m) -> call_cont k = K ->
  eval_expr ge e le m a v -> sem_cast v (typeof a) (fn_return f) m = Some v' -> gives = true -> certain home G a = true -> sure le -> v' = Vundef \/ to_release v'.
Proof using BODY POINTER.
  intros * R CK EV CA GI C SU. specialize (POINTER GI). unfold returns_pointer in POINTER. destruct (fn_return f) as [ | | | | t at1 | | | | ]; try discriminate POINTER.
  destruct (is_null a) eqn:N.
- right. apply is_nothing. eapply null_cast; eauto. eapply null_value; eauto.
- assert (T: exists t at1, typeof a = Tpointer t at1).
  { unfold certain in C. rewrite N in C. simpl in C. eapply proj2, bare_value; [exact EV | ].
    destruct (bare a); try discriminate C; simpl; repeat match type of C with match ?x with _ => _ end = _ => destruct x; try discriminate C end; eauto. }
  destruct T as (t1 & at2 & T). rewrite T in CA. assert (v' = v) as -> by (unfold sem_cast in CA; simpl in CA; destruct v; try discriminate CA; inv CA; auto).
  eapply certain_value; eauto.
Qed.

Lemma sure_set: forall le x v, sure le -> spares home x = true -> (G x = true -> v = Vundef \/ to_release v) -> sure (PTree.set x v le).
Proof using BODY.
  intros * [SU HO] SP N. split.
- intros y v1 GY LE. rewrite PTree.gsspec in LE. destruct (peq y x); [inv LE; auto | eauto].
- intros n b ty O NP H. rewrite PTree.gso; [eauto | ]. intros <-. unfold spares in SP. destruct home as [[[b' x'] ty'] | ] eqn:HM; [ | congruence].
  unfold home_of in HM. rewrite O, NP in HM. destruct ty; try discriminate HM. destruct (Inplace.unchanged _ _); [ | discriminate HM]. destruct (Inplace.only_pointer _ _); inv HM. destruct (peq b' b'); [discriminate | congruence].
Qed.

Lemma ours_over: forall k, ours k -> over K k.
Proof using. induction 1; constructor; auto. Qed.

Lemma ok_loop: forall s1 s2, ok s1 = true -> ok s2 = true -> ok (Sloop s1 s2) = true.
Proof using. intros s1 s2 A B. change (true && (ok s1 && ok s2) = true). rewrite A, B. auto. Qed.

Lemma promises_same: forall e a, agree e0 e -> promises_owned sp cl e0 a = promises_owned sp cl e a.
Proof using. intros e a AG. unfold promises_owned. rewrite (agree_callee sp _ _ a AG), (agree_callee cl _ _ a AG). auto. Qed.

Ltac no_end :=
  exfalso; pose proof KC as KC1;
  match goal with X: K = _ |- _ => rewrite X in KC1; exact KC1 | X: _ = K |- _ => rewrite <- X in KC1; exact KC1 end.

Lemma inside_step: forall s t s', run_to ge K start s -> inside_run s -> ~ Frames.returned K s -> loose_step ge s t s' -> inside_run s'.
Proof using KC BODY POINTER.
  intros * R IR NR ST. inv IR.
- match goal with X: ours _ |- _ => rename X into OW end. match goal with X: ok _ = true |- _ => rename X into U end.
  match goal with X: sure _ |- _ => rename X into SU end. match goal with X: agree _ _ |- _ => rename X into AG end.
  pose proof ST as ST0. pose proof (every_itself _ U) as Q.
  inv_loose ST; simpl in U, Q; rewrite ?andb_true_iff in U; repeat match goal with X: _ /\ _ |- _ => destruct X end;
  try (apply in_itself; simpl; auto; constructor; auto; fail).
  all: try (apply in_itself; auto; inversion OW; subst; try no_end; auto using ok_loop; try (constructor; auto; fail); fail).
  + apply in_itself; auto. unfold fits in Q. apply andb_true_iff in Q. destruct Q as [Q1 Q]. apply sure_set; auto. intros GX. rewrite GX in Q. simpl in Q.
    eapply certain_value; eauto using ours_call_cont.
  + eapply in_call; [exact Q | exact SU | exact OW | exact AG | exact R | exact ST0 | constructor | constructor].
  + apply in_itself; auto. unfold fits in Q. destruct optid as [x | ]; simpl; auto.
    apply andb_true_iff in Q. destruct Q as [Q1 Q]. apply sure_set; auto. intros GX. rewrite GX in Q. discriminate.
  + apply in_itself; auto. destruct b; auto.
  + rewrite (ours_call_cont _ OW). apply at_end; auto.
  + rewrite (ours_call_cont _ OW). apply at_end. intros GI. unfold fits in Q. rewrite GI in Q. simpl in Q. eapply certain_result; eauto using ours_call_cont.
  + match goal with X: is_call_cont _ |- _ => apply call_cont_id in X; rewrite <- X end. rewrite (ours_call_cont _ OW). apply at_end; auto.
  + apply in_itself; auto using every_seq, every_select. constructor; auto.
  + match goal with X: find_label _ _ _ = _ |- _ => rewrite (ours_call_cont _ OW) in X; destruct (find_label_ours _ _ _ _ _ ours_end BODY X) end.
    apply in_itself; auto.
- match goal with X: run_to ge (Kcall _ _ _ _ _) _ _ |- _ => rename X into R1 end.
  destruct (classic (Frames.returned (Kcall o f e le k) s)) as [(v & m1 & ->) | N1].
  + inv_loose ST. apply in_itself; auto. destruct o as [x | ]; simpl; auto.
    match goal with X: q _ = true |- _ => unfold fits in X; apply andb_true_iff in X; destruct X as [X1 X]; rename X into Q end.
    apply sure_set; auto. intros GX. right. rewrite GX in Q. simpl in Q. rewrite (promises_same e) in Q by auto.
    eapply was_returned; eauto. apply ours_call_cont; auto.
  + eapply in_call; eauto; [eapply run_to_step; eauto | eapply step_over; eauto].
- exfalso. apply NR. exists v, m. reflexivity.
Qed.

Hypothesis PARAMS: forall x ty, In (x, ty) (fn_params f) -> G x = true ->
  exists n, nth_error (fn_params f) n = Some (x, ty) /\ nth_error (sig_params sg) n = Some PDrop /\ sig_out sg <> Some n.

Lemma inside_all: forall s, run_to ge K start s -> s = start \/ inside_run s.
Proof using KC BODY POINTER PARAMS.
  intros s R. remember start as s0 eqn:E in R. induction R; [left; auto | ]. right. specialize (IHR E). subst s1.
  destruct IHR as [-> | IR]; [ | eapply inside_step; eauto].
  match goal with X: loose_step _ _ _ _ |- _ => inv_loose X end.
  match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end.
  apply in_itself; [exact BODY | | constructor | ].
  - split; [ | intros n b ty OUT N HM; match goal with X: bind_parameter_temps _ _ _ = _ |- _ => exact (bind_param _ _ _ _ _ _ _ X ltac:(auto) N) end].
    intros x v GX LE. destruct (in_dec peq x (var_names (fn_params f))) as [I | NI].
    + unfold var_names in I. apply in_map_iff in I. destruct I as ([y ty] & <- & I). simpl in *.
      destruct (PARAMS _ _ I GX) as (n & N & D & O).
      match goal with X: bind_parameter_temps _ _ _ = _ |- _ => rewrite (bind_param _ _ _ _ _ _ _ X ltac:(auto) N) in LE end.
      right. eapply was_given; eauto.
    + match goal with X: bind_parameter_temps _ _ _ = _ |- _ => rewrite (bind_other _ _ _ _ _ X NI) in LE end.
      left. eapply Escape.undef_temps; eauto.
  - eapply agree_alloc; eauto. intros x. rewrite !PTree.gempty. tauto.
Qed.

(** An assignment of this call, and not of another call of [f] that it makes. *)

Lemma at_itself: forall s k e le m, run_to ge K start (State f s k e le m) -> call_cont k = K -> ok s = true /\ sure le /\ agree e0 e.
Proof using KC BODY POINTER PARAMS.
  intros * R CK. destruct (inside_all _ R) as [E | IR]; [discriminate E | ]. inv IR; [auto | ].
  exfalso. match goal with X: over _ (cont_in _) |- _ => simpl in X; apply over_call_cont in X; [ | exact I]; rename X into OV end.
  match goal with X: ours _ |- _ => apply ours_over, over_height in X; rename X into OW end.
  apply over_height in OV. rewrite CK in OV. simpl in OV. lia.
Qed.

Lemma at_return: forall v m, gives = true -> run_to ge K start (Returnstate v K m) -> v = Vundef \/ to_release v.
Proof using KC BODY POINTER PARAMS.
  intros * GI R. destruct (inside_all _ R) as [E | IR]; [discriminate E | ]. inv IR; [ | auto].
  exfalso. match goal with X: over _ (cont_in _) |- _ => simpl in X; rename X into OV end.
  match goal with X: ours _ |- _ => apply ours_over, over_height in X; rename X into OW end.
  apply over_height in OV. simpl in OV. lia.
Qed.

End MEANING.

(** Whatever the arguments and the memory are: a pointer that this function assigns to memory, except to its own variables and to numbers, is to be released. *)

Definition stores_released_but (plain: type -> bool) (sp cl: spec) (p: program) (f: function) (sg: fsig) : Prop :=
  forall K vargs m0, is_call_cont K ->
  forall a1 a2 k e le m v,
  run_to (globalenv p) K (Callstate (Internal f) vargs K m0) (State f (Sassign a1 a2) k e le m) -> call_cont k = K ->
  plain (typeof a1) = false -> own_place e a1 = false ->
  eval_expr (globalenv p) e le m a2 v -> v = Vundef \/ to_release sp cl p f sg K vargs m0 v.

Definition stores_released (sp cl: spec) (p: program) : function -> fsig -> Prop := stores_released_but (numbers_only (prog_comp_env p) 20) sp cl p.

Lemma given_params: forall out params ml n x, In x (given_ones out n params ml) ->
  exists i ty, nth_error params i = Some (x, ty) /\ nth_error ml i = Some PDrop /\ out <> Some (n + i)%nat.
Proof.
  induction params as [ | [y ty] params IH]; intros ml n x I; [contradiction | ]. destruct ml as [ | m0 ml]; [contradiction | ].
  assert (R: In x (given_ones out (S n) params ml) -> exists i ty0, nth_error ((y, ty) :: params) i = Some (x, ty0) /\ nth_error (m0 :: ml) i = Some PDrop /\ out <> Some (n + i)%nat).
  { intros J. destruct (IH _ _ _ J) as (i & t & A & B & C). exists (S i), t. rewrite Nat.add_succ_r. auto. }
  simpl in I. destruct m0; auto.
  destruct (match out with Some i => Nat.eqb i n | None => false end) eqn:E; auto.
  destruct I as [<- | I]; auto. exists O, ty. rewrite Nat.add_0_r. repeat split; auto. intros ->. rewrite Nat.eqb_refl in E. discriminate.
Qed.

Lemma own_place_same: forall e e' a, agree e e' -> own_place e a = own_place e' a.
Proof.
  induction a; simpl; intros A; auto. unfold is_local. specialize (A i). destruct (e!i), (e'!i); auto; exfalso; intuition discriminate.
Qed.

Lemma given_right: forall ce plain gives sp cl f sg, list_norepet (var_names (fn_params f)) -> all_released_but ce plain gives sp cl f sg = true ->
  forall x ty, In (x, ty) (fn_params f) -> member (surely ce sp cl f sg) x = true ->
  exists n, nth_error (fn_params f) n = Some (x, ty) /\ nth_error (sig_params sg) n = Some PDrop /\ sig_out sg <> Some n.
Proof.
  intros * NR C x ty I M. unfold all_released_but in C. apply andb_true_iff in C. destruct C as [C1 C2]. rewrite forallb_forall in C1.
  specialize (C1 _ I). simpl in C1. rewrite M in C1. simpl in C1. apply existsb_exists in C1. destruct C1 as (y & J & E).
  apply Pos.eqb_eq in E. subst y. destruct (given_params _ _ _ _ _ J) as (i & t & A & B & D). exists i. split; auto. rewrite A.
  apply nth_error_In in A. f_equal. f_equal. clear - NR I A. revert NR I A. generalize (fn_params f). induction l as [ | [z u] l IH]; simpl; [tauto | ].
  intros N [E | I] [E1 | I1]; inv N; try congruence; auto; exfalso; match goal with X: ~ In _ _ |- _ => apply X end.
- inv E. apply (in_map fst) in I1. exact I1.
- inv E1. apply (in_map fst) in I. exact I.
Qed.

Lemma stores_sound_but: forall plain sp cl p f sg, list_norepet (var_names (fn_params f)) ->
  all_released_but (prog_comp_env p) plain false sp cl f sg = true -> stores_released_but plain sp cl p f sg.
Proof.
  intros * NR C K vargs m0 KC * R CK NU OP EV. pose proof (given_right _ _ _ _ _ _ _ NR C) as PA.
  unfold all_released_but in C. apply andb_true_iff in C. destruct C as [_ C2].
  destruct (at_itself sp cl p f sg K vargs m0 KC _ false _ C2 ltac:(discriminate) PA _ _ _ _ _ R CK) as (Q & SU & AG).
  apply every_itself in Q. unfold fits in Q. rewrite NU in Q. rewrite (own_place_same _ _ _ AG), OP in Q. simpl in Q.
  eapply certain_value; eauto.
Qed.

Theorem stores_sound: forall sp cl p f sg, list_norepet (var_names (fn_params f)) ->
  all_released sp cl (prog_comp_env p) f sg = true -> stores_released sp cl p f sg.
Proof. intros sp cl p f sg NR C. exact (stores_sound_but _ _ _ _ _ _ NR C). Qed.

(** What the function returns is to be released. *)

Definition returns_released (sp cl: spec) (p: program) (f: function) (sg: fsig) : Prop :=
  forall K vargs m0 v m, is_call_cont K ->
  run_to (globalenv p) K (Callstate (Internal f) vargs K m0) (Returnstate v K m) -> v = Vundef \/ to_release sp cl p f sg K vargs m0 v.

Theorem returns_sound: forall sp cl p f sg, list_norepet (var_names (fn_params f)) ->
  result_released sp cl (prog_comp_env p) f sg = true -> returns_released sp cl p f sg.
Proof.
  intros * NR C K vargs m0 v m KC R. unfold result_released in C. apply andb_true_iff in C. destruct C as [RP C]. pose proof (given_right _ _ _ _ _ _ _ NR C) as PA.
  unfold all_released_but in C. apply andb_true_iff in C. destruct C as [_ C2].
  exact (at_return sp cl p f sg K vargs m0 KC _ true _ C2 (fun _ => RP) PA _ _ eq_refl R).
Qed.
