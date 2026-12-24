(** * Everything that [malloc] returns is freed

  [Leaks] follows the ledger, so it relies on signatures. This file follows memory, and relies
  on none. If [all_freed] accepts a program, then when [main] returns, [free] has taken back every
  block that [malloc] returned: see [everything_freed].

  The check reads every function on its own, and follows one block at a time, from the call that
  made it. It knows which variables hold the pointer, and which structures. Two things are known
  about the functions that are called:
  - what they do with the block, from [Promises];
  - what they cannot do, from [Reach]: a structure whose address they do not get stays as it is. *)

From Stdlib Require Import Program.Equality Classical.
From compcert Require Import Coqlib Maps Errors AST Integers Values Memory Memdata Globalenvs Events.
From compcert Require Import Smallstep Ctypes Cop Clight.
From Verown Require Import Loose.
From Verown Require Import Ownership ClightMonitor Simulation Checker Provenance Frames Runs Primitives
  Inside Leaks Promises Reach.

(** ** The check *)

(** What is known of a call that makes blocks: [false] if all of them are freed when it returns,
  [true] if one may be left, which is then what it returns. *)

Definition modes := ident -> option bool.

Definition mentions (x: ident) (lv: bool) (a: expr) : bool := hot nobody (Pos.eqb x) lv a.

(** [st], and the variables in [old] for which [keep] holds. *)

Definition retain (old: list cell) (keep: ident -> bool) (st: know) : know :=
  mk_know (tmp st)
    (filter (fun c => match c with CVar x => keep x && negb (has_cell st c) | CArg _ => false end) old ++ cells st)
    (gone st).

(** All possibilities for the block that is followed. *)

Definition flow := list know.

Definition add (st: know) (l: flow) : flow :=
  if existsb (entails st) l then l
  else match l with
       | s :: l' => if Nat.leb 12 (length l) then meet st s :: l'
                    else st :: filter (fun s => negb (entails s st)) l
       | nil => st :: nil
       end.

Definition join (a b: flow) : flow := fold_right add b a.

Record ways : Type := ways_out { wn: flow; wb: flow; wc: flow }.

Section CHECK.

Variable ce: composite_env.
Variable facts: ident -> list promise.
Variable left: modes.
Variable calm: type -> bool.     (**r all functions of this type free what they make *)
Variable makes_one: bool.        (**r may the function return a new block? *)
Variable ret: type.
Variable local: ident -> bool.
Variable priv: ident -> bool.    (**r variables whose address nothing keeps *)

(** The promise only says how arguments are read, and this check does not follow any. *)
Local Notation see := (look ce frees local).

Definition assign (a1 a2: expr) (st: know) : know :=
  retain (cells st) (fun x => priv x && negb (mentions x true a1)) (store ce frees local st a1 a2).

Definition after_call (optid: option ident) (a: expr) (al: list expr) (tys: list type) (st: know) : know :=
  retain (cells st) (fun x => priv x && negb (existsb (mentions x false) al))
    (call ce facts frees local st optid a al tys).

Definition live (l: flow) : flow := filter (fun st => negb (gone st)) l.

Definition born (optid: option ident) : know :=
  mk_know (match optid with Some x => PTree.set x Item (PTree.empty _) | None => PTree.empty _ end) nil false.

Definition leaves (a: expr) : option bool :=
  match a with
  | Evar g (Tfunction _ _ _) => if local g then None else left g
  | _ => match classify_fun (typeof a) with
         | fun_case_f tys res cc => if calm (Tfunction tys res cc) then Some false else None
         | _ => None end
  end.

Definition is_truth (a: expr) (x: bool) (st: know) : bool :=
  match truth ce frees local st a with Some y => eqb x y | None => true end.

Definition returned_item (a: expr) (st: know) : bool :=
  makes_one && plain_cast (typeof a) ret && aval_eq (see st false a) Item.

Fixpoint settle (n: nat) (turn: flow -> option (flow * flow)) (I: flow) : option ways :=
  match turn I with
  | None => None
  | Some (out, again) =>
      if forallb (fun st => existsb (entails st) I) again then Some (ways_out out nil nil)
      else match n with O => None | S n => settle n turn (join again I) end
  end.

Definition joined (r1 r2: ways) : ways :=
  ways_out (join (wn r1) (wn r2)) (join (wb r1) (wb r2)) (join (wc r1) (wc r2)).

Fixpoint follow (s: statement) (l: flow) {struct s} : option ways :=
  let next l := Some (ways_out l nil nil) in
  match s with
  | Sskip => next l
  | Sbreak => Some (ways_out nil l nil)
  | Scontinue => Some (ways_out nil nil l)
  | Sreturn None => match l with nil => next nil | _ => None end
  | Sreturn (Some a) => if forallb (returned_item a) l then next nil else None
  | Sset x a => next (map (fun st => mk_know (PTree.set x (see st false a) (tmp st)) (cells st) (gone st)) l)
  | Sassign a1 a2 => next (map (assign a1 a2) l)
  | Scall optid a al =>
      match classify_fun (typeof a), leaves a with
      | fun_case_f tys _ _, Some one =>
          next ((if one then born optid :: nil else nil) ++ live (map (after_call optid a al tys) l))
      | _, _ => None end
  | Ssequence s1 s2 =>
      match follow s1 l with
      | Some r1 => match follow s2 (wn r1) with
                   | Some r2 => Some (ways_out (wn r2) (join (wb r1) (wb r2)) (join (wc r1) (wc r2)))
                   | None => None end
      | None => None end
  | Sifthenelse a s1 s2 =>
      match follow s1 (filter (is_truth a true) l), follow s2 (filter (is_truth a false) l) with
      | Some r1, Some r2 => Some (ways_out (join (wn r1) (wn r2)) (join (wb r1) (wb r2)) (join (wc r1) (wc r2)))
      | _, _ => None end
  | Sloop s1 s2 =>
      settle 10 (fun I =>
        match follow s1 I with
        | Some r1 => match follow s2 (join (wn r1) (wc r1)) with
                     | Some r2 => Some (join (wb r1) (wb r2), wn r2)
                     | None => None end
        | None => None end) l
  | Sswitch _ sl =>
      match follow_entries sl false l with
      | Some r => Some (ways_out (join (wn r) (wb r)) nil (wc r)) | None => None end
  | _ => None
  end
(* like a sequence *)
with follow_cases (sl: labeled_statements) (l: flow) {struct sl} : option ways :=
  match sl with
  | LSnil => Some (ways_out l nil nil)
  | LScons _ s sl =>
      match follow s l with
      | Some r1 => match follow_cases sl (wn r1) with
                   | Some r2 => Some (ways_out (wn r2) (join (wb r1) (wb r2)) (join (wc r1) (wc r2)))
                   | None => None end
      | None => None end
  end
(* from each case on, and from the end if there is no [default] *)
with follow_entries (sl: labeled_statements) (dflt: bool) (l: flow) {struct sl} : option ways :=
  match sl with
  | LSnil => Some (ways_out (if dflt then nil else l) nil nil)
  | LScons o s sl =>
      match match follow s l with
            | Some r1 => match follow_cases sl (wn r1) with
                         | Some r2 => Some (ways_out (wn r2) (join (wb r1) (wb r2)) (join (wc r1) (wc r2)))
                         | None => None end
            | None => None end,
            follow_entries sl (match o with None => true | Some _ => dflt end) l with
      | Some a, Some b => Some (joined a b)
      | _, _ => None end
  end.

Lemma follow_cases_is: forall sl l, follow_cases sl l = follow (seq_of_labeled_statement sl) l.
Proof using. induction sl; simpl; intros; auto. destruct (follow s l) as [r | ]; auto. rewrite IHsl. auto. Qed.

Lemma follow_entries_ok: forall sl l r, follow_entries sl false l = Some r -> forall z,
  exists r1, follow (seq_of_labeled_statement (select_switch z sl)) l = Some r1 /\ part_of joined r1 r.
Proof using.
  intros sl l r E z.
  apply (chosen_entry _ (fun sl => follow (seq_of_labeled_statement sl) l) (fun d sl => follow_entries sl d l) joined); auto.
  intros. simpl. destruct (follow s l) as [r1 | ]; auto. rewrite follow_cases_is. auto.
Qed.

End CHECK.

(** *** Functions *)

Definition private_vars (quiet: ident -> list nat) (f: function) : list ident :=
  filter (fun x => mind quiet (declared f) nobody (Pos.eqb x) (fn_body f)) (map fst (fn_vars f)).

Definition among (l: list ident) (x: ident) : bool := existsb (Pos.eqb x) l.

Definition body_frees (ce: composite_env) (facts: ident -> list promise) (quiet: ident -> list nat)
    (left: modes) (calm: type -> bool) (f: function) (one: bool) : bool :=
  let pv := private_vars quiet f in
  mind quiet (declared f) nobody (among pv) (fn_body f)
  && match follow ce facts left calm one (fn_return f) (declared f) (among pv) (fn_body f) nil with
     | Some r => match wn r with nil => true | _ => false end
     | None => false end.

(** *** Programs *)

Definition calm_in (p: program) (left: modes) (ty: type) : bool :=
  forallb (fun x => match snd x with
                    | Gfun fd => negb (type_eq (type_of_fundef fd) ty)
                                 || match left (fst x) with Some false => true | _ => false end
                    | _ => true end) (prog_defs p).

Definition mode_ok (p: program) (facts: ident -> list promise) (quiet: ident -> list nat)
    (left: modes) (fd: fundef) (one: bool) : bool :=
  match fd with
  | Internal f => body_frees (prog_comp_env p) facts quiet left (calm_in p left) f one
  | External EF_malloc _ _ _ => one
  | External _ _ _ _ => true
  end.

Definition modes_ok (p: program) facts quiet (left: modes) : bool :=
  forallb (fun x => match snd x with
                    | Gfun fd => match left (fst x) with Some one => mode_ok p facts quiet left fd one | None => true end
                    | _ => true end) (prog_defs p).

(** Start with the best for every function, and take back what turns out to be wrong. *)

Definition mode_table := PTree.t bool.

Definition next_modes (p: program) facts quiet (t: mode_table) : mode_table :=
  fold_left (fun t' x =>
    match snd x, t!(fst x) with
    | Gfun fd, Some one =>
        if mode_ok p facts quiet (fun id => t!id) fd one then PTree.set (fst x) one t'
        else if negb one then PTree.set (fst x) true t' else t'
    | _, _ => t' end) (prog_defs p) (PTree.empty _).

Fixpoint find_modes (n: nat) (p: program) facts quiet (t: mode_table) : mode_table :=
  if modes_ok p facts quiet (fun id => t!id) then t
  else match n with O => PTree.empty _ | S n => find_modes n p facts quiet (next_modes p facts quiet t) end.

Definition first_modes (p: program) : mode_table :=
  fold_left (fun t x => match snd x with
                        | Gfun (External EF_malloc _ _ _) => PTree.set (fst x) true t
                        | Gfun _ => PTree.set (fst x) false t
                        | _ => t end) (prog_defs p) (PTree.empty _).

(** The parameters that functions do not keep. *)

Definition quiet_in (t: PTree.t (list nat)) (g: ident) : list nat :=
  match t!g with Some l => l | None => nil end.

Definition quiet_fine (p: program) (t: PTree.t (list nat)) (g: ident) (js: list nat) : bool :=
  match js, (prog_defmap p)!g with
  | nil, _ => true
  | _, Some (Gfun (Internal f)) => keeps_quiet (quiet_in t) f js
  | _, _ => false end.

Definition quiets_ok (p: program) (t: PTree.t (list nat)) : bool :=
  forallb (fun x => quiet_fine p t (fst x) (snd x)) (PTree.elements t).

Fixpoint prune_quiet (n: nat) (p: program) (t: PTree.t (list nat)) : PTree.t (list nat) :=
  if quiets_ok p t then t
  else match n with
       | O => PTree.empty _
       | S n => prune_quiet n p (PTree.map (fun g js => filter (fun j => quiet_fine p t g (j :: nil)) js) t)
       end.

Definition quiets (p: program) : PTree.t (list nat) :=
  let t := fold_left (fun t x => match snd x with
             | Gfun (Internal f) =>
                 PTree.set (fst x) (filter (fun j => match nth_error (fn_params f) j with
                                                     | Some (_, ty) => is_pointer ty | None => false end)
                                      (seq 0 (length (fn_params f)))) t
             | _ => t end) (prog_defs p) (PTree.empty _) in
  prune_quiet (S (length (flat_map snd (PTree.elements t)))) p t.

Definition modes_of (p: program) : mode_table :=
  find_modes (S (2 * length (prog_defs p))) p (facts_in (promises p)) (quiet_in (quiets p)) (first_modes p).

Definition all_freed (p: program) : bool :=
  match (modes_of p)!(prog_main p) with Some false => true | _ => false end.

(** ** Runs in which [malloc] makes a block *)

Definition calls_malloc (s: state) : Prop :=
  match s with Callstate (External EF_malloc _ _ _) _ _ _ => True | _ => False end.

Section MAKES.

Variable ge: genv.
Variables (b: block) (o: ptrofs).

(** As [runs], and one of the steps is a call of [malloc] that returns the block. *)

Inductive makes (k: cont) : nat -> state -> state -> Prop :=
  | makes_now: forall n s1 t k1 m1 s2, calls_malloc s1 -> ~ Frames.returned k s1 ->
      loose_step ge s1 t (Returnstate (Vptr b o) k1 m1) ->
      runs ge k n (Returnstate (Vptr b o) k1 m1) s2 -> makes k (S n) s1 s2
  | makes_later: forall n s1 t s2 s3,
      ~ Frames.returned k s1 -> loose_step ge s1 t s2 -> makes k n s2 s3 -> makes k (S n) s1 s3.

Lemma makes_returned: forall k n v m s, ~ makes k n (Returnstate v k m) s.
Proof. intros * M. inv M; apply H0 || apply H; exists v, m; auto. Qed.

Lemma makes_return: forall K0 n v1 o1 f e le k m1 s, makes K0 n (Returnstate v1 (Kcall o1 f e le k) m1) s ->
  exists n', n = S n' /\ makes K0 n' (State f Sskip k e (set_opttemp o1 v1 le) m1) s.
Proof.
  intros * M. inv M. contradiction.
  match goal with X: loose_step _ _ _ _ |- _ => inv_loose X end. eauto.
Qed.

Lemma makes_valid: forall k n s s', makes k n s s' -> Mem.valid_block (mem_of s') b.
Proof.
  induction 1; auto. pose proof (older_runs _ _ _ _ _ H2) as [V _]. apply V. simpl.
  destruct s1 as [ | [ | ef targs tres cc] args k0 m0 | ]; try contradiction. destruct ef; try contradiction.
  inv_loose H1. match goal with X: external_call _ _ _ _ _ _ _ |- _ => simpl in X; inv X end.
  eapply Mem.store_valid_block_1; eauto. eapply Mem.valid_new_block; eauto.
Qed.

Lemma makes_runs: forall k n s s', makes k n s s' -> exists n', runs ge k n' s s'.
Proof. induction 1; [ | destruct IHmakes as (n' & R)]; eexists; eapply runs_more; eauto. Qed.

(** The block is made in the inner call, or after it. *)

Lemma makes_split: forall K0 n s1 v m, makes K0 n s1 (Returnstate v K0 m) ->
  forall o1 f e le k, let K := Kcall o1 f e le k in
  over K0 k -> over K (cont_in s1) ->
  exists n1 n2 v1 m1, (n1 + n2 = n)%nat
    /\ ((makes K n1 s1 (Returnstate v1 K m1) /\ runs ge K0 n2 (Returnstate v1 K m1) (Returnstate v K0 m))
        \/ (runs ge K n1 s1 (Returnstate v1 K m1) /\ makes K0 n2 (Returnstate v1 K m1) (Returnstate v K0 m))).
Proof.
  intros * M. remember (Returnstate v K0 m) as s3. induction M; intros * OK OS.
- subst s2. assert (NR: ~ Frames.returned K s1) by (intros (v1 & m2 & ->); contradiction).
  destruct (runs_split ge K0 _ _ _ _ H2 o1 f e le k OK) as (n1 & n2 & v1 & m2 & A & B & C).
  { eapply step_over; eauto. }
  exists (S n1), n2, v1, m2. split; [lia | ]. left. split; auto. eapply makes_now; eauto.
- destruct (classic (Frames.returned K s1)) as [(v1 & m1 & ->) | NR].
  + exists O, (S n), v1, m1. split; auto. right. split; [constructor | eapply makes_later; eauto].
  + destruct (IHM Heqs3 o1 f e le k) as (n1 & n2 & v1 & m1 & A & B); auto.
    { eapply step_over; eauto. }
    exists (S n1), n2, v1, m1. split; [lia | ].
    destruct B as [[B C] | [B C]]; [left | right]; split; auto; [eapply makes_later | eapply runs_more]; eauto.
Qed.

End MAKES.

Definition none : block -> bool := fun _ => false.

(** What a mode means, for complete runs of at most [N] steps. *)

Definition settled (ge: genv) (N: nat) (fd: fundef) (one: bool) : Prop :=
  forall i k args m v m' J b o, (i <= N)%nat -> is_call_cont k ->
    makes ge b o k i (Callstate fd args k m) (Returnstate v k m') ->
    world ge none J m -> (forall a, In a args -> value_ok none J m false a) ->
    freed m' b o \/ (one = true /\ v = Vptr b o).

(** ** One body *)

Section BODY.

Variables (p: program) (facts: ident -> list promise) (quiet: ident -> list nat).
Variables (left: modes) (one: bool) (f: function) (pv: list ident).
Let ge := globalenv p.
Variables (e: env) (K: cont) (N: nat) (b: block) (o: ptrofs).

Hypothesis KC: is_call_cont K.
Hypothesis QUIET: quiet_ok p quiet.
Hypothesis NAMES: names f e.
Hypothesis INJ: forall x y b1 t1 t2, e!x = Some (b1, t1) -> e!y = Some (b1, t2) -> x = y.
Hypothesis FACTS: forall g b1 q, In q (facts g) -> Genv.find_symbol ge g = Some b1 ->
  exists fd, Genv.find_funct_ptr ge b1 = Some fd /\ kept_for ge N fd q.
Hypothesis LEFT: forall g b1 fd md, left g = Some md -> Genv.find_symbol ge g = Some b1 ->
  Genv.find_funct_ptr ge b1 = Some fd -> settled ge N fd md.
Hypothesis CALM: forall vf fd, calm_in p left (type_of_fundef fd) = true ->
  Genv.find_funct ge vf = Some fd -> settled ge N fd false.

Local Notation priv := (among pv).

(** The private variables. *)

Definition owned (b1: block) : bool :=
  existsb (fun x => among pv (fst x) && eq_block (fst (snd x)) b1) (PTree.elements e).

Lemma owned_iff: forall b1, owned b1 = true <-> exists x ty, e!x = Some (b1, ty) /\ priv x = true.
Proof.
  unfold owned; intros. rewrite existsb_exists. split.
- intros ([x [b2 ty]] & I & H). apply andb_true_iff in H. destruct H as [H1 H2].
  apply proj_sumbool_true in H2. simpl in *. subst. exists x, ty; split; auto. apply PTree.elements_complete; auto.
- intros (x & ty & E & P). exists (x, (b1, ty)). split; [apply PTree.elements_correct; auto | ]. simpl.
  rewrite P. simpl. destruct (eq_block b1 b1); auto.
Qed.

(** What always holds. *)

Record sane (J: block -> bool) (le: temp_env) (m: mem) : Prop := {
  s_world: world ge owned J m;
  s_env: env_ok owned J m priv e;
  s_temps: temps_ok owned J m nobody le
}.

Definition knows (st: know) (le: temp_env) (m: mem) : Prop :=
  Mem.valid_block m b /\ true_in nil m b o e st le m.

Lemma rebase: forall m0 st le m, true_in nil m0 b o e st le m -> true_in nil m b o e st le m.
Proof. intros * T. destruct T; constructor; auto. Qed.

Definition some (l: flow) (le: temp_env) (m: mem) : Prop := exists st, In st l /\ knows st le m.

Lemma add_some: forall st l le m, (knows st le m \/ some l le m) -> some (add st l) le m.
Proof.
  unfold add; intros * H. destruct (existsb (entails st) l) eqn:EX.
- destruct H as [[V H] | H]; auto. apply existsb_exists in EX. destruct EX as (s & I & E).
  exists s; split; auto. split; auto. eapply true_entails; eauto.
- destruct l as [ | s l].
  { destruct H as [H | (s & [] & _)]. exists st; split; auto. left; auto. }
  destruct (Nat.leb 12 (length (s :: l))).
  + destruct H as [[V H] | (s1 & [<- | I] & V & H)].
    * exists (meet st s); split; [left; auto | split; auto]. apply true_meet_l; auto.
    * exists (meet st s); split; [left; auto | split; auto]. apply true_meet_r; auto.
    * exists s1; split; [right; auto | split; auto].
  + destruct H as [H | (s1 & I & V & H)].
    * exists st; split; [left; auto | auto].
    * destruct (entails s1 st) eqn:E.
      { exists st; split; [left; auto | split; auto]. eapply true_entails; eauto. }
      { exists s1; split; [right | split; auto]. apply filter_In. rewrite E. auto. }
Qed.

Lemma join_r: forall a c le m, some c le m -> some (join a c) le m.
Proof. induction a; simpl; intros; auto. apply add_some; auto. Qed.

Lemma join_l: forall a c le m, some a le m -> some (join a c) le m.
Proof.
  induction a; simpl; intros c le m (s & I & H); [contradiction | ]. apply add_some.
  destruct I as [<- | I]; auto. right. apply IHa. exists s; auto.
Qed.

(** The hypotheses of [Promises], which are trivial here. *)

Lemma no_known: forall m i, known frees i = true ->
  exists b1 o1, nth_error (@nil val) i = Some (Vptr b1 o1) /\ Mem.valid_block m b1.
Proof. intros m i H. discriminate. Qed.

Lemma no_needs: given_frees ge N (needs frees) nil.
Proof. intros x []. Qed.

(** One private variable. *)

Lemma one_var: forall J le m x bx ty, sane J le m -> e!x = Some (bx, ty) -> priv x = true ->
  let B1 := fun b1 => proj_sumbool (eq_block b1 bx) in
  world ge B1 J m /\ env_ok B1 J m (Pos.eqb x) e /\ temps_ok B1 J m nobody le.
Proof.
  intros * [W E T] X P B1.
  assert (SUB: forall b1, B1 b1 = true -> owned b1 = true).
  { unfold B1; intros b1 H. apply proj_sumbool_true in H. subst. apply owned_iff; eauto. }
  assert (OFF: forall b1, owned b1 = false -> B1 b1 = false).
  { intros b1 H. destruct (B1 b1) eqn:Z; auto. rewrite SUB in H by auto. discriminate. }
  split; [ | split].
- destruct W. constructor; auto.
  + intros b' b1 I. destruct (w_mem _ _ I) as [? | (? & ? & ?)]; auto.
  + intros id b1 F. destruct (w_globals _ _ F) as (? & ? & ?); auto.
- intros y b1 t Y. destruct (E _ _ _ Y) as (? & ? & _). split; auto. split; auto.
  unfold B1; intros H1. apply proj_sumbool_true in H1. subst b1. apply Pos.eqb_eq. eauto.
- intros y v Y b1 o1 V. destruct (T _ _ Y _ _ V) as (? & ? & H1). split; auto.
Qed.

(** Keeping what is known of variables that did not change. *)

Lemma retain_ok: forall st st' le le' m m' keep, true_in nil m b o e st le m -> true_in nil m b o e st' le' m' ->
  (forall x bx ty, keep x = true -> e!x = Some (bx, ty) ->
     forall c z w, Mem.load c m bx z = Some w -> Mem.load c m' bx z = Some w) ->
  true_in nil m b o e (retain (cells st) keep st') le' m'.
Proof.
  intros * T T' H. destruct T'. constructor; auto. simpl. intros c I. apply in_app_iff in I.
  destruct I as [I | I]; auto. apply filter_In in I. destruct I as [I KP].
  destruct c as [x | ]; [ | discriminate]. apply andb_true_iff in KP. destruct KP as [KP _].
  destruct (Promises.t_cells _ _ _ _ _ _ _ _ T _ I) as (v & A & L). exists v; split; auto.
  destruct A as (bx & ty & X & ->). unfold Mem.loadv in *. destruct (zle _ _); [ | discriminate].
  eapply H; eauto.
Qed.

(** *** Assignment *)

Lemma assign_sane: forall J le m a1 a2 loc ofs bf v2 v m', sane J le m ->
  mind quiet (declared f) nobody priv (Sassign a1 a2) = true ->
  eval_lvalue ge e le m a1 loc ofs bf -> eval_expr ge e le m a2 v2 ->
  sem_cast v2 (typeof a2) (typeof a1) m = Some v -> assign_loc ge (typeof a1) m loc ofs bf v m' ->
  sane J le m'.
Proof.
  intros * [W E T] M EL EV CA AS. destruct (eval_hot _ _ _ _ _ _ _ _ W T E) as [HE HL].
  destruct (HL _ _ _ _ EL) as [A _]. destruct (A _ _ eq_refl) as (_ & NJ & _).
  assert (G: grows J m J m').
  { apply grows_same. unfold Mem.valid_block. rewrite (proj2 (Provenance.assign_perm _ _ _ _ _ _ _ _ AS)). auto. }
  constructor; [ | eapply grown_env; eauto | eapply grown_temps; eauto].
  eapply assign_world; eauto. eapply value_ok_cast; [ | eauto]. eapply value_ok_more; [eauto | ].
  intros H. simpl in M. rewrite H, orb_false_r in M. exact M.
Qed.

Lemma assign_knows: forall st J le m a1 a2 loc ofs bf v2 v m', sane J le m -> knows st le m ->
  eval_lvalue ge e le m a1 loc ofs bf -> eval_expr ge e le m a2 v2 ->
  sem_cast v2 (typeof a2) (typeof a1) m = Some v -> assign_loc ge (typeof a1) m loc ofs bf v m' ->
  knows (assign (prog_comp_env p) (declared f) priv a1 a2 st) le m'.
Proof.
  intros * SA [VB T] EL EV CA AS. split.
{ unfold Mem.valid_block. rewrite (proj2 (Provenance.assign_perm _ _ _ _ _ _ _ _ AS)). auto. }
  apply rebase with (m0 := m). eapply retain_ok; [exact T | | ].
- eapply store_ok with (N := N); eauto using no_known, no_needs.
- intros x bx ty KP X c z w L. apply andb_true_iff in KP. destruct KP as [P NM].
  destruct (one_var _ _ _ _ _ _ SA X P) as (W1 & E1 & T1).
  destruct (eval_hot _ _ _ _ _ _ _ _ W1 T1 E1) as [_ HL].
  destruct (HL _ _ _ _ EL) as [A _]. destruct (A _ _ eq_refl) as (_ & _ & H).
  erewrite assign_other; eauto. intros <-.
  unfold mentions in NM. rewrite H in NM; [discriminate | ]. destruct (eq_block bx bx); auto.
Qed.

(** *** Calls *)

Lemma set_opt_temps: forall B J m X le optid v, temps_ok B J m X le -> value_ok B J m false v ->
  temps_ok B J m X (set_opttemp optid v le).
Proof.
  intros. destruct optid; simpl; auto. apply set_temps; auto. eapply value_ok_more; eauto. discriminate.
Qed.

Section CALL.

Variables (J: block -> bool) (le: temp_env) (m: mem) (optid: option ident) (a: expr) (al: list expr).
Variables (tys tl: list type) (args: list val) (vf: val) (fd: fundef) (n: nat) (k: cont) (v: val) (m1: mem).
Hypothesis SA: sane J le m.
Hypothesis EF: eval_expr ge e le m a vf.
Hypothesis EL: eval_exprlist ge e le m al tl args.
Hypothesis TL: extends tys tl.
Hypothesis FF: Genv.find_funct ge vf = Some fd.
Hypothesis KK: is_call_cont k.
Hypothesis R: runs ge k n (Callstate fd args k m) (Returnstate v k m1).

Lemma call_sane: args_mind quiet (declared f) nobody priv a O al = true ->
  exists J', sane J' (set_opttemp optid v le) m1.
Proof.
  intros M. destruct SA as [W E T].
  destruct (args_hot p quiet QUIET owned true _ _ _ _ _ _ _ _ _ _ _ _ _ eq_refl W NAMES E T M EF EL FF) as (h & H1 & H2).
  destruct (call_reach p quiet QUIET owned true k KK _ _ _ _ _ _ _ _ W H1 H2 R) as (J' & G & W' & V' & _).
  exists J'. constructor; auto. eapply grown_env; eauto. apply set_opt_temps; auto. eapply grown_temps; eauto.
Qed.

Lemma call_knows: forall st, knows st le m -> (n <= N)%nat ->
  knows (after_call (prog_comp_env p) facts (declared f) priv optid a al tys st) (set_opttemp optid v le) m1.
Proof.
  intros st [VB T] LN. pose proof (older_runs _ _ _ _ _ R) as [OV _]. simpl in OV. split; auto.
  apply rebase with (m0 := m). eapply retain_ok; [exact T | | ].
- eapply call_ok with (N := N); eauto using no_known, no_needs.
- intros x bx ty KP X c z w L. apply andb_true_iff in KP. destruct KP as [P NM].
  destruct (one_var _ _ _ _ _ _ SA X P) as (W1 & E1 & T1).
  pose proof (fun A H => call_reach p quiet QUIET _ false k KK _ _ _ _ _ _ _ (fun _ => false) W1 A H R) as CR.
  destruct CR as (J' & _ & _ & _ & SM).
  + intros j w1 NA. destruct (args_ok p _ _ _ _ _ _ _ W1 E1 T1 _ _ _ EL _ _ NA) as (a1 & N1 & Z).
    eapply value_ok_more; [exact Z | ]. intros H. exfalso.
    assert (Y: existsb (mentions x false) al = true)
      by (apply existsb_exists; exists a1; split; [eapply nth_error_In; eauto | exact H]).
    rewrite Y in NM. discriminate.
  + left; auto.
  + eapply SM; eauto. destruct (eq_block bx bx); auto. eapply (Promises.t_vars _ _ _ _ _ _ _ _ T); eauto.
Qed.

End CALL.

Lemma born_knows: forall J optid le m, sane J (set_opttemp optid (Vptr b o) le) m -> Mem.valid_block m b ->
  knows (born optid) (set_opttemp optid (Vptr b o) le) m.
Proof.
  intros * [_ E _] V. split; auto. constructor; simpl; try discriminate; try contradiction; auto.
- intros x v. unfold get, born; simpl. destruct optid as [y | ]; simpl.
  + rewrite !PTree.gsspec. destruct (peq x y); [intros X; inv X; reflexivity | ].
    rewrite PTree.gempty. simpl; auto.
  + auto.
- intros. eapply E; eauto.
Qed.

Lemma leaves_ok: forall le m a vf fd md tys res cc, leaves left (calm_in p left) (declared f) a = Some md ->
  eval_expr ge e le m a vf -> Genv.find_funct ge vf = Some fd ->
  classify_fun (typeof a) = fun_case_f tys res cc -> type_of_fundef fd = Tfunction tys res cc ->
  settled ge N fd md.
Proof.
  intros * LV EV FF CF TF.
  assert (OTHER: match classify_fun (typeof a) with
         | fun_case_f tys res cc => if calm_in p left (Tfunction tys res cc) then Some false else None
         | _ => None end = Some md -> settled ge N fd md).
  { rewrite CF, <- TF. destruct (calm_in _ _ _) eqn:C; intros H; inv H. eauto. }
  destruct a; try (apply OTHER; exact LV). destruct t; try (apply OTHER; exact LV). simpl in LV.
  destruct (declared f i) eqn:D; [discriminate | ].
  inv EV. match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end.
- assert (declared f i = true) by (apply NAMES; congruence). congruence.
- match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end; try discriminate.
  simpl in FF. destruct (Ptrofs.eq_dec _ _); [ | discriminate]. eapply LEFT; eauto.
Qed.

(** *** Statements

  Before the block is made, [seen] is [false]; then it is followed. *)

Definition going (seen: bool) (n: nat) (s s': state) : Prop :=
  if seen then runs ge K n s s' else makes ge b o K n s s'.

Definition aim (v: val) (m': mem) : Prop := freed m' b o \/ (one = true /\ v = Vptr b o).

Definition good (n: nat) (l: flow) (s: statement) (k: cont) : Prop :=
  forall seen i J le m v m', (i <= n)%nat -> sane J le m -> (seen = true -> some l le m) ->
    going seen i (State f s k e le m) (Returnstate v K m') -> aim v m'.

Lemma going_step: forall seen n s k le m v m',
  going seen n (State f s k e le m) (Returnstate v K m') ->
  exists n' t s2, n = S n' /\ loose_step ge (State f s k e le m) t s2 /\ going seen n' s2 (Returnstate v K m').
Proof. intros * G. destruct seen; simpl in *; inv G; try contradiction; eauto 8. Qed.

Lemma going_returned: forall seen n v m v' m', going seen n (Returnstate v K m) (Returnstate v' K m') ->
  seen = true /\ v = v' /\ m = m'.
Proof.
  intros * G. destruct seen; simpl in G; [ | exfalso; eapply makes_returned; eauto].
  apply runs_returned in G. inv G. auto.
Qed.

Lemma good_some: forall n l l' s k, good n l s k -> (forall le m, some l' le m -> some l le m) -> good n l' s k.
Proof. intros * G H seen i J le m v m' LI SA M. eapply G; eauto. Qed.

Lemma settle_found: forall turn n I0 r, settle n turn I0 = Some r ->
  exists I out back, turn I = Some (out, back) /\ r = ways_out out nil nil
    /\ (forall le m, some back le m -> some I le m) /\ (forall le m, some I0 le m -> some I le m).
Proof.
  induction n; intros I0 r R; simpl in R; destruct (turn I0) as [[out again] | ] eqn:TU; try discriminate;
  destruct (forallb _ again) eqn:CO; try discriminate;
  try (inv R; exists I0, out, again; split; [exact TU | split; [reflexivity | split; [ | auto]]];
       intros le m (st & I & V & T); rewrite forallb_forall in CO; specialize (CO _ I);
       apply existsb_exists in CO; destruct CO as (s & I1 & E); exists s; split; auto; split; auto;
       eapply true_entails; eauto; fail).
  destruct (IHn _ _ R) as (I & out1 & back & A & B & C & D). exists I, out1, back.
  split; [exact A | split; [exact B | split; [exact C | ]]]. intros. apply D. apply join_r; auto.
Qed.

Local Arguments settle : simpl never.

Local Notation follow := (follow (prog_comp_env p) facts left (calm_in p left) one (fn_return f) (declared f) priv).
Local Notation careful := (mind quiet (declared f) nobody priv).

Ltac first G :=
  apply going_step in G; destruct G as (?i & ?t & ?s & -> & ?ST & G);
  match goal with X: loose_step _ _ _ _ |- _ => inv_loose X end;
  try (exfalso; exact KC);
  try match goal with X: is_call_cont (_ _) |- _ => exact (False_ind _ X)
                 | X: is_call_cont (_ _ _) |- _ => exact (False_ind _ X)
                 | X: is_call_cont (_ _ _ _) |- _ => exact (False_ind _ X) end;
  try match goal with X: _ = Sskip \/ _ |- _ => destruct X; try discriminate end;
  try match goal with X: _ = Sbreak \/ _ |- _ => destruct X; try discriminate end.

Definition fine (s: statement) : Prop := forall n k l r, (n <= N)%nat -> follow s l = Some r -> careful s = true ->
  over K k -> call_cont k = K ->
  good n (wn r) Sskip k -> good n (wb r) Sbreak k -> good n (wc r) Scontinue k ->
  good n l s k.

Lemma fine_seq: forall s1 s2, fine s1 -> fine s2 -> fine (Ssequence s1 s2).
Proof.
  unfold fine; intros s1 s2 IHs1 IHs2 n k fl r LN EX CM OV CC G1 G2 G3; simpl in EX.
  simpl in CM. apply andb_true_iff in CM. destruct CM as [CM1 CM2].
  destruct (follow s1 fl) as [r1 | ] eqn:E1; [ | discriminate].
  destruct (follow s2 (wn r1)) as [r2 | ] eqn:E2; inv EX. simpl in *.
  intros seen j J le m v m' LJ SA M G. first G.
  eapply (IHs1 n) with (k := Kseq s2 k); [auto | exact E1 | exact CM1 | constructor; auto | auto | | | | | exact SA | exact M | exact G]; [ | | | lia].
  + intros seen1 j1 J1 le1 m1 v1 m2 L1 SA1 M1 H1. first H1.
    eapply (IHs2 n) with (k := k); [auto | exact E2 | exact CM2 | auto | auto | exact G1 | | | | exact SA1 | exact M1 | exact H1]; [ | | lia].
    eapply good_some; [exact G2 | intros; apply join_r; auto].
    eapply good_some; [exact G3 | intros; apply join_r; auto].
  + intros seen1 j1 J1 le1 m1 v1 m2 L1 SA1 M1 H1. first H1.
    eapply G2; [ | exact SA1 | intros S; apply join_l; exact (M1 S) | exact H1]. lia.
  + intros seen1 j1 J1 le1 m1 v1 m2 L1 SA1 M1 H1. first H1.
    eapply G3; [ | exact SA1 | intros S; apply join_l; exact (M1 S) | exact H1]. lia.
Qed.

Lemma fine_chosen: forall z sl, every fine sl -> fine (seq_of_labeled_statement (select_switch z sl)).
Proof.
  intros. apply select_switch_all; auto using fine_seq.
  unfold fine; intros n k fl r LN EX CM OV CC G1 G2 G3. inv EX. exact G1.
Qed.

Lemma some_part: forall r1 r, part_of joined r1 r -> forall le m,
  (some (wn r1) le m -> some (wn r) le m) /\ (some (wb r1) le m -> some (wb r) le m) /\ (some (wc r1) le m -> some (wc r) le m).
Proof.
  induction 1; intros le m; [auto | | ]; destruct (IHpart_of le m) as (A & B & C); unfold joined; simpl;
  auto 6 using join_l, join_r.
Qed.

Theorem follow_ok: forall s, fine s.
Proof.
  induction s using statement_deep_ind;
  try (apply fine_seq; assumption); unfold fine in *; intros n k fl r LN EX CM OV CC G1 G2 G3; simpl in EX; try discriminate.
- (* skip *) inv EX. exact G1.
- (* assignment *)
  inv EX. intros seen j J le m v m' LJ SA M G. first G.
  eapply (G1 seen) with (J := J); [ | | | exact G]; [lia | eapply assign_sane; eauto | ].
  intros S. destruct (M S) as (st & I & KN). exists (assign (prog_comp_env p) (declared f) priv e0 e1 st).
  split; [apply in_map_iff; eauto | eapply assign_knows; eauto].
- (* set *)
  inv EX. intros seen j J le m v m' LJ SA M G. first G.
  match goal with X: eval_expr _ _ _ _ _ _ |- _ => rename X into EV end.
  eapply (G1 seen) with (J := J); [ | | | exact G]; [lia | | ].
  + destruct SA as [W E T]. constructor; auto. apply set_temps; auto.
    eapply value_ok_more; [eapply eval_hot; eauto | ]. intros H. simpl in CM. rewrite H in CM. exact CM.
  + intros S. destruct (M S) as (st & I & VB & T). eexists. split; [apply in_map_iff; eexists; split; [reflexivity | exact I] | ].
    split; auto. destruct (proj1 (look_ok p frees f nil m b o e N NAMES (no_known m) no_needs _ _ _ T) _ _ EV) as [V _].
    destruct T. constructor; auto. intros x w. unfold get; simpl. rewrite !PTree.gsspec.
    destruct (peq x i); [ | apply t_tmp]. intros X; inv X. exact V.
- (* call *)
  destruct (classify_fun (typeof e0)) as [tys tres cc | ] eqn:CF; [ | discriminate].
  destruct (leaves _ _ _ e0) as [md | ] eqn:LV; inv EX. simpl in G1.
  intros seen j J le m v m' LJ SA M G. first G.
  match goal with X: classify_fun _ = fun_case_f _ _ _ |- _ => rewrite CF in X; inv X end.
  match goal with X: eval_expr _ _ _ _ _ _ |- _ => rename X into EF end.
  match goal with X: eval_exprlist _ _ _ _ _ _ _ |- _ => rename X into EL end.
  match goal with X: Genv.find_funct _ _ = _ |- _ => rename X into FF end.
  match goal with X: type_of_fundef _ = _ |- _ => rename X into TF end.
  match goal with X: converted_to _ _ _ |- _ => pose proof (converted_extends _ _ _ X) as TLX end.
  set (K1 := Kcall o0 f e le k) in *. assert (KK: is_call_cont K1) by exact Logic.I.
  destruct seen; simpl in G.
  + destruct (runs_split ge K _ _ _ _ G o0 f e le k OV) as (n1 & n2 & v1 & m1 & R1 & R2 & LEN); [constructor | ].
    fold K1 in R1, R2. destruct (call_sane _ _ _ o0 _ _ _ _ _ _ _ _ _ _ SA EF EL FF KK R1 CM) as (J' & SA').
    destruct (M eq_refl) as (st & I & KN).
    pose proof (call_knows _ _ _ o0 _ _ _ _ _ _ _ _ _ _ _ SA EF EL TLX FF KK R1 _ KN ltac:(lia)) as KN'.
    destruct (runs_return _ _ _ _ _ _ _ _ _ _ _ _ R2 OV) as (n3 & -> & R3).
    destruct (gone (after_call (prog_comp_env p) facts (declared f) priv o0 e0 l tyargs st)) eqn:GO.
    { left. destruct KN' as [VB T]. pose proof (Promises.t_gone _ _ _ _ _ _ _ _ T GO) as FR.
      eapply older_freed; [exact (older_runs _ _ _ _ _ R3) | exact VB | exact FR]. }
    eapply (G1 true) with (J := J'); [ | exact SA' | | exact R3]; [lia | ].
    intros _. eexists. split; [ | exact KN']. apply in_app_iff. right. apply filter_In. rewrite GO.
    split; auto. apply in_map_iff; eauto.
  + destruct (makes_split ge b o K _ _ _ _ G o0 f e le k OV) as (n1 & n2 & v1 & m1 & LEN & [[R1 R2] | [R1 R2]]); [constructor | | ];
    fold K1 in R1, R2.
    * assert (R0: exists n0, runs ge K1 n0 (Callstate fd vargs K1 m) (Returnstate v1 K1 m1)) by (eapply makes_runs; eauto).
      destruct R0 as (n0 & R0).
      destruct (call_sane _ _ _ o0 _ _ _ _ _ _ _ _ _ _ SA EF EL FF KK R0 CM) as (J' & SA').
      pose proof (makes_valid _ _ _ _ _ _ _ R1) as VB. simpl in VB.
      destruct (runs_return _ _ _ _ _ _ _ _ _ _ _ _ R2 OV) as (n3 & -> & R3).
      assert (X: freed m1 b o \/ (md = true /\ v1 = Vptr b o)).
      { eapply (leaves_ok _ _ _ _ _ _ _ _ _ LV EF FF CF TF n1 K1 vargs m v1 m1 J b o); [lia | exact KK | exact R1 | | ].
        - destruct SA as [W _ _]. destruct W. constructor; auto.
          + intros b' b1 I. destruct (w_mem _ _ I) as [? | (? & ? & _)]; auto.
          + intros b1 H; discriminate.
          + intros id b1 F. destruct (w_globals _ _ F) as (? & ? & _); auto.
        - intros a I. apply In_nth_error in I. destruct I as (j1 & NA). destruct SA as [W E T].
          destruct (args_ok p _ _ _ _ _ _ _ W E T _ _ _ EL _ _ NA) as (a1 & _ & Z).
          intros b1 o1 ->. destruct (Z _ _ eq_refl) as (? & ? & _). split; auto. }
      destruct X as [X | [-> ->]].
      { left. eapply older_freed; [exact (older_runs _ _ _ _ _ R3) | exact VB | exact X]. }
      eapply (G1 true) with (J := J'); [ | exact SA' | | exact R3]; [lia | ].
      intros _. exists (born o0). split; [left; auto | eapply born_knows; eauto].
    * destruct (call_sane _ _ _ o0 _ _ _ _ _ _ _ _ _ _ SA EF EL FF KK R1 CM) as (J' & SA').
      destruct (makes_return _ _ _ _ _ _ _ _ _ _ _ _ _ R2) as (n3 & -> & R3).
      eapply (G1 false) with (J := J'); [ | exact SA' | | exact R3]; [lia | discriminate].
- (* if *)
  simpl in CM. apply andb_true_iff in CM. destruct CM as [CM1 CM2].
  destruct (follow s1 _) as [r1 | ] eqn:E1; [ | discriminate].
  destruct (follow s2 _) as [r2 | ] eqn:E2; inv EX. simpl in *.
  intros seen j J le m v m' LJ SA M G. first G.
  assert (M1: seen = true -> some (filter (is_truth (prog_comp_env p) (declared f) e0 b0) fl) le m).
  { intros S. destruct (M S) as (st & I & VB & T). exists st. split; [ | split; auto]. apply filter_In. split; auto.
    unfold is_truth. destruct (truth _ _ _ st e0) as [y | ] eqn:TR; auto.
    assert (b0 = y) as ->; [ | destruct y; auto].
    eapply (truth_ok p frees f nil m b o e N NAMES (no_known m) no_needs); eauto. }
  destruct b0.
  + eapply (IHs1 n) with (k := k); [auto | exact E1 | exact CM1 | auto | auto | | | | | exact SA | exact M1 | exact G]; [ | | | lia];
    (eapply good_some; [eassumption | intros; apply join_l; auto]).
  + eapply (IHs2 n) with (k := k); [auto | exact E2 | exact CM2 | auto | auto | | | | | exact SA | exact M1 | exact G]; [ | | | lia];
    (eapply good_some; [eassumption | intros; apply join_r; auto]).
- (* loop *)
  simpl in CM. apply andb_true_iff in CM. destruct CM as [CM1 CM2].
  destruct (settle_found _ _ _ _ EX) as (I & out & back & TU & -> & BACK & INIT). simpl in *.
  clear EX G2 G3. eapply good_some with (l := I); [ | exact INIT]. clear INIT.
  destruct (follow s1 I) as [r1 | ] eqn:E1; [ | discriminate].
  destruct (follow s2 _) as [r2 | ] eqn:E2; inv TU.
  assert (LOOP: forall n', (n' <= n)%nat -> good n' I (Sloop s1 s2) k); [ | apply LOOP; auto].
  induction n' as [ | n' IHn]; intros LE seen j J le m v m' LJ SA M G; first G; [lia | ].
  assert (SECOND: good n' (join (wn r1) (wc r1)) s2 (Kloop2 s1 s2 k)).
  { eapply IHs2; [lia | exact E2 | exact CM2 | constructor; auto | auto | | | ].
    - intros seen1 j1 J1 le1 m1 v1 m2 L1 SA1 M1 H1. first H1.
      eapply IHn; [lia | | exact SA1 | intros S; apply BACK; exact (M1 S) | exact H1]. lia.
    - intros seen1 j1 J1 le1 m1 v1 m2 L1 SA1 M1 H1. first H1.
      eapply G1; [ | exact SA1 | intros S; apply join_r; exact (M1 S) | exact H1]. lia.
    - intros seen1 j1 J1 le1 m1 v1 m2 L1 SA1 M1 H1. first H1. }
  eapply (IHs1 n') with (k := Kloop1 s1 s2 k); [lia | exact E1 | exact CM1 | constructor; auto | auto | | | | | exact SA | exact M | exact G]; [ | | | lia].
  + intros seen1 j1 J1 le1 m1 v1 m2 L1 SA1 M1 H1. first H1.
    eapply SECOND; [ | exact SA1 | intros S; apply join_l; exact (M1 S) | exact H1]. lia.
  + intros seen1 j1 J1 le1 m1 v1 m2 L1 SA1 M1 H1. first H1.
    eapply G1; [ | exact SA1 | intros S; apply join_l; exact (M1 S) | exact H1]. lia.
  + intros seen1 j1 J1 le1 m1 v1 m2 L1 SA1 M1 H1. first H1.
    eapply SECOND; [ | exact SA1 | intros S; apply join_r; exact (M1 S) | exact H1]. lia.
- (* break *) inv EX. exact G2.
- (* continue *) inv EX. exact G3.
- (* return *)
  destruct o0 as [a | ]; intros seen j J le m v m' LJ SA M G; first G; rewrite CC in G;
  apply going_returned in G; destruct G as (-> & <- & <-); destruct (M eq_refl) as (st & I & VB & T).
  + destruct (forallb _ fl) eqn:FA; [ | discriminate]. rewrite forallb_forall in FA. specialize (FA _ I).
    unfold returned_item in FA. rewrite !andb_true_iff in FA. destruct FA as [[F1 F2] F3].
    apply proj_sumbool_true in F3. right. split; auto.
    match goal with X: sem_cast _ _ _ _ = _ |- _ => rewrite (plain_cast_same _ _ _ _ _ F2 X) end.
    match goal with X: eval_expr _ _ _ _ _ _ |- _ =>
      destruct (proj1 (look_ok p frees f nil m b o e N NAMES (no_known m) no_needs _ _ _ T) _ _ X) as [V _] end.
    rewrite F3 in V. exact V.
  + destruct fl; [contradiction | discriminate].
- (* switch *)
  destruct (follow_entries (prog_comp_env p) facts left (calm_in p left) one (fn_return f) (declared f) priv sl false fl) as [r1 | ] eqn:EE; inv EX. simpl in *.
  intros seen j J le m v m' LJ SA M G. first G.
  match goal with X: sem_switch_arg _ _ = Some ?y |- _ => set (z := y) in *; clearbody z end.
  edestruct follow_entries_ok with (z := z) as (r2 & E2 & PO); [exact EE | ].
  pose proof (fine_chosen z _ H) as FS.
  assert (CM': careful (seq_of_labeled_statement (select_switch z sl)) = true) by (apply mind_chosen; exact CM).
  pose proof (some_part _ _ PO) as MP.
  eapply (FS n) with (k := Kswitch k); [auto | exact E2 | exact CM' | constructor; auto | auto | | | | | exact SA | exact M | exact G]; [ | | | lia].
  + intros seen1 j1 J1 le1 m1 v1 m2 L1 SA1 M1 H1. first H1.
    eapply G1; [ | exact SA1 | intros S; apply join_l; apply (MP le1 m1); exact (M1 S) | exact H1]. lia.
  + intros seen1 j1 J1 le1 m1 v1 m2 L1 SA1 M1 H1. first H1.
    eapply G1; [ | exact SA1 | intros S; apply join_r; apply (MP le1 m1); exact (M1 S) | exact H1]. lia.
  + intros seen1 j1 J1 le1 m1 v1 m2 L1 SA1 M1 H1. first H1.
    eapply G3; [ | exact SA1 | intros S; apply (MP le1 m1); exact (M1 S) | exact H1]. lia.
Qed.

End BODY.

(** ** One function *)

Lemma alloc_inj: forall ge e m vars e' m', alloc_variables ge e m vars e' m' ->
  (forall x b t, e!x = Some (b, t) -> Mem.valid_block m b) ->
  (forall x y b t1 t2, e!x = Some (b, t1) -> e!y = Some (b, t2) -> x = y) ->
  forall x y b t1 t2, e'!x = Some (b, t1) -> e'!y = Some (b, t2) -> x = y.
Proof.
  induction 1 as [ | e m id ty vars m1 b1 m2 e2 A R IH]; intros V I; auto. apply IH.
- intros x b t. rewrite PTree.gsspec. destruct (peq x id); intros X.
  + inv X. eapply Mem.valid_new_block; eauto.
  + eapply Mem.valid_block_alloc; eauto.
- pose proof (Mem.fresh_block_alloc _ _ _ _ _ A) as FR.
  intros x y b t1 t2. rewrite !PTree.gsspec. destruct (peq x id), (peq y id); intros X Y; subst; auto.
  + inv X. exfalso. eauto.
  + inv Y. exfalso. eauto.
  + eauto.
Qed.

Lemma param_temps_none: forall l i x, param_temps (fun _ => false) i l x = false.
Proof. induction l as [ | [y ty] l]; simpl; intros; auto. Qed.

Theorem body_settles: forall p facts quiet left N f one, quiet_ok p quiet ->
  (forall g b1 q, In q (facts g) -> Genv.find_symbol (globalenv p) g = Some b1 ->
     exists fd, Genv.find_funct_ptr (globalenv p) b1 = Some fd /\ kept_for (globalenv p) N fd q) ->
  (forall g b1 fd md, left g = Some md -> Genv.find_symbol (globalenv p) g = Some b1 ->
     Genv.find_funct_ptr (globalenv p) b1 = Some fd -> settled (globalenv p) N fd md) ->
  (forall vf fd, calm_in p left (type_of_fundef fd) = true ->
     Genv.find_funct (globalenv p) vf = Some fd -> settled (globalenv p) N fd false) ->
  body_frees (prog_comp_env p) facts quiet left (calm_in p left) f one = true ->
  settled (globalenv p) (S N) (Internal f) one.
Proof.
  intros * Q FA LE CA BF i k args m v m' J b o LI KC M W AR. unfold body_frees in BF.
  set (pv := private_vars quiet f) in *. apply andb_true_iff in BF. destruct BF as [B1 B2].
  destruct (follow _ _ _ _ _ _ _ _ _ _) as [r | ] eqn:FO; [ | discriminate].
  destruct (wn r) eqn:WN; [ | discriminate].
  inv M; [contradiction | ]. match goal with X: loose_step _ _ _ _ |- _ => inv_loose X end.
  match goal with X: makes _ _ _ _ _ _ _ |- _ => rename X into M end.
  match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end.
  match goal with X: alloc_variables _ _ _ _ _ _ |- _ => rename X into AL end.
  match goal with X: bind_parameter_temps _ _ _ = _ |- _ => rename X into BP end.
  destruct (alloc_vars _ _ _ _ _ _ AL) as (A1 & A2 & A3 & _).
  assert (FR: forall x b1 ty, e!x = Some (b1, ty) -> ~ Mem.valid_block m b1 /\ Mem.valid_block m1 b1).
  { intros x b1 ty X. destruct (A3 _ _ _ X) as [Y | Y]; auto. unfold empty_env in Y.
    rewrite PTree.gempty in Y. discriminate. }
  assert (INJ: forall x y b1 t1 t2, e!x = Some (b1, t1) -> e!y = Some (b1, t2) -> x = y).
  { eapply alloc_inj; eauto; unfold empty_env; intros *; rewrite PTree.gempty; discriminate. }
  assert (NEW: forall b1, Mem.valid_block m b1 -> owned pv e b1 = false).
  { intros b1 V. destruct (owned pv e b1) eqn:O; auto. apply owned_iff in O. destruct O as (x & ty & X & _).
    apply FR in X. tauto. }
  assert (G: grows J m J m1) by (apply grows_same; auto).
  assert (SA: sane p pv e J le m1).
  { destruct W. constructor.
    - constructor.
      + intros b' b1 I. destruct (w_mem _ _ (A2 _ _ I)) as [? | (? & ? & _)]; auto.
      + auto.
      + intros b1 O. apply owned_iff in O. destruct O as (x & ty & X & _). apply FR in X. split; [tauto | ].
        destruct (J b1) eqn:JJ; auto. apply w_junk in JJ. tauto.
      + intros id b1 F. destruct (w_globals _ _ F) as (? & ? & _); auto.
    - intros x b1 ty X. pose proof (FR _ _ _ X) as [N1 N2]. split; auto. split.
      + destruct (J b1) eqn:JJ; auto. apply w_junk in JJ. tauto.
      + intros O. apply owned_iff in O. destruct O as (y & t & Y & P). replace x with y by eauto. auto.
    - eapply params_ok with (h := fun _ => false) (i := O); [exact BP | | | apply undef_temps].
      + intros x. rewrite param_temps_none. discriminate.
      + intros j w NA b1 o1 ->. apply nth_error_In in NA. destruct (AR _ NA _ _ eq_refl) as (V & JJ & _).
        split; auto. split; auto. rewrite NEW by auto. discriminate. }
  assert (END: forall s, s = Sskip \/ s = Sbreak \/ s = Scontinue -> forall l, (s = Sskip -> l = nil) ->
    good p one f pv e k b o N l s k).
  { intros s SK l L seen j J1 le1 m2 v1 m3 LJ SA1 M1 GO.
    apply going_step in GO. destruct GO as (n1 & t1 & s1 & -> & ST & GO).
    destruct SK as [-> | [-> | ->]]; inv_loose ST; try contradiction KC.
    apply going_returned in GO. destruct GO as (-> & _). destruct (M1 eq_refl) as (st & I & _).
    rewrite L in I by auto. contradiction. }
  eapply (follow_ok p facts quiet left one f pv e k N b o Q) with (n := N) (k := k) (seen := false);
    [ | exact INJ | exact FA | exact LE | exact CA | | exact FO | exact B1 | constructor | apply call_cont_id; auto
      | | | | | exact SA | discriminate | exact M]; auto; try lia.
- eapply names_alloc; eauto.
- apply END; auto. discriminate.
- apply END; auto. discriminate.
Qed.

(** ** All functions *)

Lemma external_settles: forall ge N ef targs tres cc one,
  (match ef with EF_malloc => one | _ => true end = true) ->
  settled ge N (External ef targs tres cc) one.
Proof.
  intros * O i k args m v m' J b o _ KC M _ _. inv M.
- destruct ef; try contradiction.
  match goal with X: loose_step _ _ _ _ |- _ => inv_loose X end.
  match goal with X: runs _ _ _ _ _ |- _ => apply runs_returned in X; inv X end. auto.
- match goal with X: loose_step _ _ _ _ |- _ => inv_loose X end.
  exfalso. eapply makes_returned; eauto.
Qed.

Section PROGRAM.

Variables (p: program) (t: PTree.t (list promise)) (quiet: ident -> list nat) (left: modes).
Hypothesis PROMISES: all_ok p t = true.
Hypothesis QUIET: quiet_ok p quiet.
Hypothesis MODES: modes_ok p (facts_in t) quiet left = true.

Lemma named: forall g b1 fd, Genv.find_symbol (globalenv p) g = Some b1 ->
  Genv.find_funct_ptr (globalenv p) b1 = Some fd -> In (g, Gfun fd) (prog_defs p).
Proof.
  intros * F P. change (In (g, Gfun fd) (AST.prog_defs (program_of_program p))).
  apply in_prog_defmap. apply Genv.find_def_symbol. exists b1. split; [exact F | ].
  apply Genv.find_funct_ptr_iff. exact P.
Qed.

Theorem all_settled: forall N g fd md, In (g, Gfun fd) (prog_defs p) -> left g = Some md ->
  settled (globalenv p) N fd md.
Proof.
  assert (EACH: forall g fd md, In (g, Gfun fd) (prog_defs p) -> left g = Some md ->
    mode_ok p (facts_in t) quiet left fd md = true).
  { intros * I L. unfold modes_ok in MODES. rewrite forallb_forall in MODES. specialize (MODES _ I).
    simpl in MODES. rewrite L in MODES. exact MODES. }
  induction N as [ | N IH]; intros * I L; pose proof (EACH _ _ _ I L) as OK.
- intros i k args m v m' J b o LI _ M. replace i with O in M by lia. inv M.
- destruct fd as [f | ef targs tres cc]; simpl in OK.
  + eapply body_settles; eauto.
    * intros. eapply all_kept; eauto.
    * intros g1 b1 fd1 md1 L1 F1 P1. eapply IH; eauto. eapply named; eauto.
    * intros vf fd1 C F1. apply Genv.find_funct_inversion in F1. destruct F1 as (g1 & I1).
      unfold calm_in in C. rewrite forallb_forall in C. specialize (C _ I1). simpl in C.
      destruct (type_eq _ _); [simpl in C | congruence]. destruct (left g1) as [[ | ] | ] eqn:L1; try discriminate.
      eapply IH; eauto.
  + apply external_settles. destruct ef; auto.
Qed.

End PROGRAM.

(** ** What the tables contain is right *)

Lemma find_modes_ok: forall n p facts quiet t0,
  modes_ok p facts quiet (fun id => (find_modes n p facts quiet t0)!id) = true.
Proof.
  assert (E: forall p facts quiet, modes_ok p facts quiet (fun id => (PTree.empty bool)!id) = true).
  { intros. unfold modes_ok. apply forallb_forall. intros [id [fd | ]] _; simpl; auto. }
  induction n; intros; simpl; destruct (modes_ok p facts quiet (fun id => t0!id)) eqn:OK; auto.
Qed.

Lemma prune_quiet_ok: forall n p t, quiets_ok p (prune_quiet n p t) = true.
Proof. induction n; intros; simpl; destruct (quiets_ok p t) eqn:OK; auto. Qed.

Lemma quiets_right: forall p, quiet_ok p (quiet_in (quiets p)).
Proof.
  intros p. unfold quiets. set (n := S _). set (t0 := fold_left _ _ _). clearbody n t0.
  pose proof (prune_quiet_ok n p t0) as OK. set (t := prune_quiet n p t0) in *. clearbody t.
  intros g NE. unfold quiet_in in NE. destruct (t!g) as [js | ] eqn:G; [ | congruence].
  apply PTree.elements_correct in G as I. unfold quiets_ok in OK. rewrite forallb_forall in OK.
  specialize (OK _ I). unfold quiet_fine in OK. simpl in OK. destruct js as [ | j js]; [congruence | ].
  destruct ((prog_defmap p)!g) as [[[f | ] | ] | ]; try discriminate. exists f. split; auto.
  unfold quiet_in at 2. rewrite G. exact OK.
Qed.

(** ** The whole program *)

Lemma star_runs: forall (ge: genv) s tr s', star loose_step ge s tr s' -> exists n, runs ge Kstop n s s'.
Proof.
  induction 1 as [s | s1 t1 s2 t2 s3 tr ST R (n & IH) E]; [exists O; constructor | ].
  exists (S n). econstructor; eauto. intros (v & m & ->). inv_loose ST.
Qed.

Lemma runs_makes: forall ge b o k n s s1, runs ge k n s s1 -> forall n1 s2, makes ge b o k n1 s1 s2 ->
  exists n2, makes ge b o k n2 s s2.
Proof.
  induction 1; intros n1 s4 M; eauto. destruct (IHruns _ _ M) as (n2 & M2). exists (S n2).
  eapply makes_later; eauto.
Qed.

(** When [main] returns, [free] has taken back every block that a call of [malloc] returned
  during the run. No signature is involved. *)

Theorem everything_freed: forall p, all_freed p = true ->
  forall s0 t1 targs tres cc args k1 m1 t2 b o k2 m2 t3 v m,
  initial_state p s0 ->
  star loose_step (globalenv p) s0 t1 (Callstate (External EF_malloc targs tres cc) args k1 m1) ->
  loose_step (globalenv p) (Callstate (External EF_malloc targs tres cc) args k1 m1) t2
    (Returnstate (Vptr b o) k2 m2) ->
  star loose_step (globalenv p) (Returnstate (Vptr b o) k2 m2) t3 (Returnstate v Kstop m) ->
  freed m b o.
Proof.
  intros p AF * IS S1 ST S2. unfold all_freed in AF.
  destruct ((modes_of p)!(prog_main p)) as [[ | ] | ] eqn:L; try discriminate.
  destruct (star_runs _ _ _ _ S1) as (n1 & R1). destruct (star_runs _ _ _ _ S2) as (n2 & R2).
  assert (M: exists n, makes (globalenv p) b o Kstop n s0 (Returnstate v Kstop m)).
  { eapply runs_makes; eauto. eapply makes_now; eauto. exact Logic.I. intros (v1 & m3 & X). discriminate. }
  destruct M as (n & M). inv IS.
  assert (SE: settled (globalenv p) n f false).
  { eapply all_settled with (t := promises p) (quiet := quiet_in (quiets p)) (left := fun id => (modes_of p)!id); eauto.
    - apply prune_ok.
    - apply quiets_right.
    - apply find_modes_ok.
    - eapply named; eauto. }
  destruct (SE n Kstop nil m0 v m (fun _ => false) b o) as [X | [X _]]; auto; try discriminate.
- exact Logic.I.
- constructor; try discriminate.
  + intros b' b1 I. right. split; auto. eapply Escape.init_mem_valid; eauto.
  + intros id b1 F. split; auto. eapply Genv.find_symbol_not_fresh; eauto.
- intros a [].
Qed.
