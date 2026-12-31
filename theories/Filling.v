(** * New memory stays where the signature says

  When a call returns new memory, the program sees it. When the call leaves it in a variable, the program sees it
  only if nothing else points to it: no other memory, no number in the variable, and not the returned value. Then
  [Escape] can follow what the variable holds.

  This file proves that of functions from their bodies. The pass runs next to the one of [Bodies], with no
  tracked memory, and relies on what that one proves about pointers to variables. Memory that is new
  since the function was called may be pointed to only from its own variables and from those that
  its signature lets it fill. For memory that is new when a callee is called, the callee's signature
  says where it may go. *)

From Stdlib Require Import Classical.
From compcert Require Import Coqlib Maps AST Integers Values Memory Memdata Globalenvs Events.
From compcert Require Import Smallstep Ctypes Cop Clight.
From Verown Require Import Loose.
From Verown Require Import Ownership ClightMonitor Simulation Invariant Contract Checker
  Numbers Provenance Frames Escape Primitives Runs Bodies.

(** ** The contract *)

(** The arguments whose variables may receive new memory: the one for the result, and those that a function that
  moves memory updates. *)

Definition arrives (sg: fsig) (i: nat) : bool :=
  match sig_out sg with Some n => Nat.eqb n i | None => false end
  || (moving sg && match nth_error (sig_params sg) i with Some PMove => true | _ => false end).

Definition receives (sg: fsig) (vargs: list val) (b: block) : Prop :=
  exists i o, arrives sg i = true /\ nth_error vargs i = Some (Vptr b o).

(** The returned pointer may be to new memory. That of [realloc] is, although its signature says that its argument
  comes back. If the signature says nothing about a pointer that is returned, it may be, too. *)

Definition gives_new (sg: fsig) (tr: type) : bool :=
  match sig_result sg, sig_out sg with
  | (ROwned | RMoveOf _), None => true
  | RNone, None => Numbers.is_pointer tr
  | _, _ => false end.

Definition result_type (fd: fundef) : type := match type_of_fundef fd with Tfunction _ tr _ => tr | _ => Tvoid end.

(** These arguments point to variables of the right type. *)

Definition arrival (ge: genv) (P: block -> Prop) (Nu: block -> Z -> Prop) (fd: fundef) (sg: fsig)
                   (vargs: list val) (m: mem) : Prop :=
  forall i, arrives sg i = true ->
    (forall b o, nth_error vargs i <> Some (Vptr b o)) \/
    exists b o targs tres cc ty a, nth_error vargs i = Some (Vptr b o) /\ P b
      /\ type_of_fundef fd = Tfunction targs tres cc
      /\ nth_error targs i = Some (Tpointer ty a)
      /\ holds_only P Nu ge m b o ty.

Record confines (Nu: block -> Z -> Prop) (sg: fsig) (tr: type) (vargs: list val) (m: mem) (v: val) (m': mem) : Prop := {
  cf_memory: forall b' b, ptr_in m' b' b -> Mem.valid_block m b \/ receives sg vargs b';
  cf_result: forall b o, v = Vptr b o -> Mem.valid_block m b \/ gives_new sg tr = true;
  cf_numbers: forall b' b x, Nu b' x -> ptr_at m' b' b x -> Mem.valid_block m b
}.

Definition fills_for (ge: genv) (n: nat) (fd: fundef) (x: entry) : Prop :=
  forall P Nu k vargs m v m' j, (j <= n)%nat -> is_call_cont k ->
    runs ge k j (Callstate fd vargs k m) (Returnstate v k m') ->
    well_called ge nothing P Nu fd (fst x) vargs m -> (snd x = true -> plain_args P (fst x) vargs) ->
    arrival ge P Nu fd (fst x) vargs m -> confines Nu (fst x) (result_type fd) vargs m v m'.

(** What [Escape] needs follows. *)

Lemma fills_enough: forall ge fd sg, moving sg = false -> sig_out sg <> None ->
  (forall n, fills_for ge n fd (sg, false)) -> fills_only ge fd sg.
Proof.
  intros * NM SO H P Nu k vargs m v m' KC R WC TPV. apply run_to_runs in R. destruct R as (n & R).
  assert (AO: forall i, arrives sg i = true -> sig_out sg = Some i).
  { unfold arrives. rewrite NM. intros i A. destruct (sig_out sg) as [n0 | ]; [ | discriminate].
    simpl in A. rewrite orb_false_r in A. apply Nat.eqb_eq in A. congruence. }
  destruct (H n P Nu k vargs m v m' n) as [C1 C2 C3]; auto; simpl.
- discriminate.
- intros i A. pose proof (AO _ A) as SOI.
  destruct (co_target _ _ _ _ _ _ _ _ WC _ SOI) as [Q | (b & o & targs & tres & cc & ty & a & N & _ & Q)]; [left; exact Q | right].
  exists b, o, targs, tres, cc, ty, a. split; [exact N | ]. split; [ | exact Q]. apply TPV. exists i, o. auto.
- split; [ | split]; auto.
  + intros b' b I. destruct (C1 _ _ I) as [V | (i & o & A & N)]; auto. right. exists i, o; auto.
  + intros b o E. destruct (C2 _ _ E) as [V | G]; auto. unfold gives_new in G. simpl in G.
    destruct (sig_out sg); [ | congruence]. destruct (sig_result sg); discriminate.
Qed.

(** ** The check *)

Section CHECK.

Variable sg: fsig.
Variable parms: list type.
Variable ret: type.
Variable vars: locals.
Variable temps: ident -> cls.
Variable dirty: ident -> bool.         (**r variables and temporaries that may point to new memory *)
Variable callees: expr -> option (list entry).

Notation class := (class sg vars temps).

(** The place holds no pointers to new memory. It is neither in a variable nor in an argument's variable, or in a
  variable that never does, or the function fills nothing. *)

Definition clean_place (c: cls) : bool :=
  cle c Any || match c with
               | Local x => negb (dirty x)
               | At _ | Within _ => match sig_out sg with None => true | Some _ => false end
               | _ => false end.

(** The value of [a], or its address if [lv], does not point to new memory. *)

Definition load_old (a: expr) : bool :=
  negb (may_point (typeof a)) || number_load vars a || clean_place (class true a).

Fixpoint old (lv: bool) (a: expr) : bool :=
  match class lv a with At _ | Within _ => true | _ => false end ||
  match a with
  | Etempvar x _ => negb (dirty x)
  | Evar x ty =>
      if lv || negb (loads ty) then match vars x with Some _ => false | None => true end else load_old a
  | Ederef a1 ty => if lv || negb (loads ty) then old false a1 else load_old a
  | Efield a1 _ ty => if lv || negb (loads ty) then old false a1 else load_old a
  | Eaddrof a1 _ => old true a1
  | Ecast a1 _ => old false a1
  | Ebinop op a1 a2 _ => let x := old false a1 in let y := old false a2 in
      summed op (typeof a1) (typeof a2) x y (x && y) true
  | _ => true
  end.

Definition known_numbers (ty: type) (a: expr) : bool :=
  known_struct vars ty a || given_struct sg parms vars temps ty a.

Definition brings_old (ty: type) (a2: expr) : bool :=
  if copied ty then clean_place (class false a2) || no_pointers vars ty && known_numbers ty a2 else old false a2.

Definition fillable (a1: expr) : bool :=
  match class true a1 with Local x => dirty x | At j | Within j => arrives sg j | _ => false end.

Definition spares_new (a1 a2: expr) : bool :=
  match part vars a1 with
  | Some (_, _, false) => true
  | Some (_, _, true) =>
      if copied (typeof a1) then known_numbers (typeof a1) a2
      else is_pointer (typeof a1) || is_small (typeof a1)
  | None =>
      match class true a1 with
      | Local x => not_struct vars x
      | At j => match nth_error parms j with Some (Tpointer ty _) => is_pointer ty && is_pointer (typeof a1) | _ => false end
      | _ => false end
  end.

Definition fill_assign (a1 a2: expr) : bool :=
  brings_old (typeof a1) a2 || (fillable a1 && spares_new a1 a2).

(** A variable of this function, or one that it may fill itself, is given to be filled. *)

Definition arrival_ok (tys: list type) (i: nat) (an: expr) : bool :=
  match an with
  | Eaddrof (Evar x ty) _ =>
      match vars x, nth_error tys i with
      | Some _, Some (Tpointer ty' _) => dirty x && proj_sumbool (type_eq ty ty') | _, _ => false end
  | _ => false end
  || match class false an with
     | At k => arrives sg k && match nth_error tys i, nth_error parms k with
                               | Some (Tpointer ty _), Some (Tpointer ty' _) => proj_sumbool (type_eq ty ty')
                               | _, _ => false end
     | _ => false end
  || match an with
     | Eaddrof q _ =>
         match part vars q, nth_error tys i with
         | Some (r, d, _), Some (Tpointer ty _) =>
             proj_sumbool (type_eq (typeof q) ty) && (is_struct ty || is_pointer ty) && rest_numbers vars (typeof r) d ty
             && match r with
                | Evar x _ => match vars x with Some _ => dirty x | None => false end
                | Ederef (Etempvar x _) _ => match temps x with At k => arrives sg k | _ => false end
                | _ => false end
         | _, _ => false end
     | _ => false end.

Definition result_old (al: list expr) (sg': fsig) (tr: type) : bool :=
  match sig_out sg', sig_result sg' with
  | Some _, _ => true
  | _, RNone => negb (Numbers.is_pointer tr)
  | _, (ROwned | RMoveOf _) => false
  | _, RBorrowOf j =>
      match nth_error al j with
      | Some a => clean_place (class false a) && (old false a || match class false a with Local _ => negb (sig_echo sg') | _ => false end)
      | None => true end
  end.

Definition fill_call (optid: option ident) (tys: list type) (tr: type) (al: list expr) (sg': fsig) : bool :=
  forallb (fun x => negb (is_long (fst x)) || old false (snd x)) (combine tys al)
  && forallb (fun x => negb (arrives sg' (fst x)) || arrival_ok tys (fst x) (snd x)) (combine (seq O (length al)) al)
  && match optid with Some x => dirty x || result_old al sg' tr | None => true end.

Fixpoint fill_ok (s: statement) : bool :=
  match s with
  | Sskip | Sbreak | Scontinue | Sreturn None => true
  | Sassign a1 a2 => fill_assign a1 a2
  | Sset x a => dirty x || old false a
  | Scall optid a al =>
      match callees a, classify_fun (typeof a) with
      | Some l, fun_case_f tys tr _ => forallb (fun x => fill_call optid tys tr al (fst x)) l
      | _, _ => false end
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => fill_ok s1 && fill_ok s2
  | Sreturn (Some a) => gives_new sg ret || old false a
  | Sswitch _ sl => cases_fill sl
  | _ => false
  end
with cases_fill (sl: labeled_statements) : bool :=
  match sl with LSnil => true | LScons _ s sl => fill_ok s && cases_fill sl end.

End CHECK.

(** ** Running a body *)

Section RUN.

Variable ge: genv.
Variables (P: block -> Prop) (Nu: block -> Z -> Prop) (sg: fsig) (vargs: list val) (m0: mem).
Variable vars: locals.
Variable temps: ident -> cls.
Variable dirty: ident -> bool.
Variable callees: expr -> option (list entry).
Variable filling: expr -> option (list entry).      (**r those that are proved to do this too *)
Variables (fd: fundef) (f: function) (e: env) (K: cont) (N: nat).

Hypothesis VARS: forall x, e!x = None <-> vars x = None.
Hypothesis WC: well_called ge nothing P Nu fd sg vargs m0.
Hypothesis ARR: arrival ge P Nu fd sg vargs m0.
Hypothesis FRESH: forall b, own_var e b -> ~ Mem.valid_block m0 b.
Hypothesis APART: forall x y b tx ty, e!x = Some (b, tx) -> e!y = Some (b, ty) -> x = y.
Hypothesis PARTS: part_right ge vars temps fd.
Hypothesis SIMPLE: forall x b ty, not_struct vars x = true -> e!x = Some (b, ty) -> is_struct ty = false.
Hypothesis BODY: type_of_fundef fd = type_of_function f.
Hypothesis KC: is_call_cont K.

Hypothesis FILLING: forall a l, filling a = Some l -> callees a = Some l.
Hypothesis CALLEES: forall a l le m vf fd' tys tres cc,
  filling a = Some l -> eval_expr ge e le m a vf -> Genv.find_funct ge vf = Some fd' ->
  classify_fun (typeof a) = fun_case_f tys tres cc -> type_of_fundef fd' = Tfunction tys tres cc ->
  exists x, In x l /\ honest_for ge N fd' x /\ fills_for ge N fd' x.

Notation parms := (type_of_params (fn_params f)).
Notation class := (class sg vars temps).
Notation mem_ok := (memory_ok ge nothing P sg vargs m0 vars e Nu).
Notation tmp_ok := (temps_ok nothing P sg vargs m0 temps e).
Notation nums := (numbers_here ge e Nu).
Notation old := (old sg vars temps dirty).
Notation was := (Mem.valid_block m0).

Definition allowed (b: block) : Prop := own_var e b \/ receives sg vargs b.

Record fresh_ok (m: mem) (le: temp_env) : Prop := {
  fo_mem: forall b' b, ptr_in m b' b -> was b \/ allowed b';
  fo_num: forall b' b x, nums b' x -> ptr_at m b' b x -> was b;
  fo_vars: forall x b ty b1, e!x = Some (b, ty) -> dirty x = false -> ptr_in m b b1 -> was b1;
  fo_temps: forall x b o, le!x = Some (Vptr b o) -> dirty x = false -> was b
}.

Lemma receives_private: forall b, receives sg vargs b -> P b.
Proof using ARR.
  intros b (i & o & A & N0). destruct (ARR _ A) as [Q | (b1 & o1 & targs & tres & cc & ty & a & N1 & P1 & _)];
  [exfalso; eapply Q; eauto | congruence].
Qed.

Lemma allowed_private: forall b, allowed b -> private_here P e b.
Proof using ARR. intros b [L | R]; [right; auto | left; apply receives_private; auto]. Qed.

Lemma outer_old: forall m le c b o b1, fresh_ok m le -> clean_place sg dirty c = true ->
  fits nothing P sg vargs m0 e c b o -> ptr_in m b b1 -> was b1.
Proof.
  intros m le c b o b1 FO LE F I. unfold clean_place in LE. apply orb_true_iff in LE. destruct LE as [LE | LE].
  2: { destruct c; try discriminate LE; simpl in F.
       1, 2: destruct (sig_out sg) eqn:SO; [discriminate LE | ];
         destruct (fo_mem _ _ FO _ _ I) as [V | [L | (i & o1 & A & _)]]; auto; exfalso;
         [ | unfold arrives, moving in A; rewrite SO in A; discriminate A]; eapply FRESH; [exact L | ].
       - eapply co_args; eauto.
       - destruct F as (o' & F). eapply co_args; eauto.
       - destruct F as (ty & F). apply negb_true_iff in LE. eapply fo_vars; eauto. }
  apply (cle_fits _ _ _ _ _ _ _ _ _ _ LE) in F. simpl in F.
  destruct (fo_mem _ _ FO _ _ I) as [V | A]; auto. apply allowed_private in A. unfold private_here in A. tauto.
Qed.

(** *** Places of numbers *)

Lemma number_old: forall m le a loc ofs bf r d v, fresh_ok m le -> tmp_ok m le ->
  eval_lvalue ge e le m a loc ofs bf -> part vars a = Some (r, d, true) -> is_long (typeof a) = true ->
  deref_loc (typeof a) m loc ofs bf v -> forall b o, v = Vptr b o -> was b.
Proof.
  intros m le a loc ofs bf r d v FO TO LV PA LG DL b o ->.
  edestruct part_ok as (BE & PT & W);
    [exact WC | exact FRESH | exact APART | exact PARTS | exact TO | exact LV | exact PA | ]. subst bf.
  destruct (typeof a) as [ | | s a' | | | | | | ] eqn:TA; try discriminate LG. inv DL; try discriminate.
  match goal with X: access_mode _ = _ |- _ => inv X end.
  match goal with X: Mem.loadv _ _ _ = _ |- _ => apply loadv_load in X; pose proof (load_ptr_at _ _ _ _ _ _ X) as I end.
  destruct W as [[N1 N2] | (o0 & OE & _ & _ & N1 & _)].
- destruct (fo_mem _ _ FO loc b) as [V | A]; [apply ptr_in_at; eauto | exact V | ].
  apply allowed_private in A. unfold private_here in A. tauto.
- eapply (fo_num _ _ FO); [ | exact I].
  rewrite OE. apply N1. replace d with (d + 0) by lia. apply (path_number _ _ _ _ _ _ PT eq_refl).
  rewrite TA. apply number_long. change (sizeof ge (Tlong s a')) with 8. lia.
Qed.

Lemma numbers_old: forall m le ty a2 b2 o2 b x, mem_ok m -> fresh_ok m le -> tmp_ok m le ->
  eval_expr ge e le m a2 (Vptr b2 o2) -> known_numbers sg parms vars temps ty a2 = true ->
  ptr_at m b2 b (Ptrofs.unsigned o2 + x) -> number ge ty x -> was b.
Proof.
  intros m le ty a2 b2 o2 b x MO FO TO EV SP Q N1.
  assert (OUT: ~ P b2 -> ~ own_var e b2 -> was b).
  { intros M1 M2. destruct (fo_mem _ _ FO b2 b) as [V | A]; [apply ptr_in_at; eauto | exact V | ].
    apply allowed_private in A. unfold private_here in A. tauto. }
  apply orb_true_iff in SP. destruct SP as [SP | SP].
- unfold known_struct in SP. destruct (part vars a2) as [[[r2 d2] []] | ] eqn:PA2; try discriminate SP.
  assert (AM: access_mode (typeof a2) = By_copy).
  { unfold alike in SP. destruct ty; try discriminate SP. destruct (typeof a2); try discriminate SP. auto. }
  destruct (proj2 (proj2 PARTS) _ _ _ _ PA2) as (PT2 & _).
  destruct (path_value _ _ _ _ _ _ _ (or_introl AM) EV _ _ _ PT2) as (bf2 & LV2).
  edestruct part_ok as (_ & _ & W2);
    [exact WC | exact FRESH | exact APART | exact PARTS | exact TO | exact LV2 | exact PA2 | ].
  destruct W2 as [[M1 M2] | (o0 & OE2 & _ & _ & FW & _)]; [auto | ].
  eapply (fo_num _ _ FO); [ | exact Q].
  rewrite OE2, <- Z.add_assoc. apply FW. apply (path_number _ _ _ _ _ _ PT2 eq_refl).
  eapply alike_number; eauto.
- edestruct given_ok as [M | [(M1 & M2) M3]];
    [exact VARS | exact WC | exact FRESH | exact APART | exact PARTS | exact BODY | exact MO | exact TO | exact EV | exact SP | destruct M; auto | ].
  eapply (fo_num _ _ FO); [ | exact Q]. left. apply M3. exact N1.
Qed.

(** *** Expressions *)

Lemma arg_was: forall c b o, fits nothing P sg vargs m0 e c b o ->
  match c with At _ | Within _ => true | _ => false end = true -> was b.
Proof using WC.
  intros c b o F A. destruct c; try discriminate; simpl in F.
- eapply co_args; eauto.
- destruct F as (o' & F). eapply co_args; eauto.
Qed.

Lemma old_ok: forall m le, mem_ok m -> tmp_ok m le -> fresh_ok m le ->
  (forall a v, eval_expr ge e le m a v -> forall b o, v = Vptr b o -> old false a = true -> was b)
  /\ (forall a b o bf, eval_lvalue ge e le m a b o bf -> old true a = true -> was b).
Proof.
  intros m le MO TO FO.
  destruct (class_ok ge nothing P sg vargs m0 vars temps e VARS Nu fd WC FRESH APART PARTS m le MO TO) as [CE CL].
  assert (VAL: forall a v b o, eval_expr ge e le m a v -> v = Vptr b o ->
    match class false a with At _ | Within _ => true | _ => false end = true -> was b).
  { intros a v b o EV E A. destruct (CE _ _ EV _ _ E) as (_ & F). eapply arg_was; eauto. }
  assert (ADR: forall a b o bf, eval_lvalue ge e le m a b o bf ->
    match class true a with At _ | Within _ => true | _ => false end = true -> was b).
  { intros a b o bf EV A. destruct (CL _ _ _ _ EV) as (_ & F). eapply arg_was; eauto. }
  assert (BIN: forall op a1 a2 ty v1 v2 b o,
    eval_expr ge e le m (Ebinop op a1 a2 ty) (Vptr b o) ->
    (forall b o, v1 = Vptr b o -> old false a1 = true -> was b) ->
    (forall b o, v2 = Vptr b o -> old false a2 = true -> was b) ->
    computed ge op v1 (typeof a1) v2 (typeof a2) m (Vptr b o) ->
    old false (Ebinop op a1 a2 ty) = true -> was b).
  { intros * EV I1 I2 C A. cbn [Filling.old] in A. apply orb_true_iff in A. destruct A as [A | A].
    { eapply VAL; [exact EV | reflexivity | exact A]. }
    apply (summed_ptr (old false a1) (old false a2) (old false a1 && old false a2) true) in C.
    destruct C as [((o1 & ->) & [SB | SB]) | ((o2 & ->) & [SB | SB])]; rewrite SB in A;
    try (apply andb_true_iff in A; destruct A); eauto. }
  apply eval_expr_lvalue_ind; intros; try discriminate.
- (* temporary *)
  subst v. cbn [Filling.old] in *. apply orb_true_iff in H1. destruct H1 as [A | A].
  + eapply VAL; [ | | exact A]; [constructor; eauto | reflexivity].
  + apply negb_true_iff in A. eapply fo_temps; eauto.
- (* address *)
  inv H1. cbn [Filling.old] in H2. apply orb_true_iff in H2. destruct H2 as [A | A]; [ | eauto].
  eapply VAL; [ | | exact A]; [constructor; eauto | reflexivity].
- (* unary *) subst. exfalso. eapply unary_ptr; eauto.
- (* binary *)
  subst v. apply (BIN op a1 a2 ty v1 v2 b o); [eapply value_binop; eauto | eauto | eauto | left; eauto | auto].
- (* cast *)
  subst v. cbn [Filling.old] in H3. apply orb_true_iff in H3. destruct H3 as [A | A].
  { eapply VAL; [ | | exact A]; [econstructor; eauto | reflexivity]. }
  apply cast_ptr in H1. eauto.
- (* l-value *)
  subst v.
  assert (Q: match class false a with At _ | Within _ => true | _ => false end = true
             \/ (loads (typeof a) = true /\ load_old sg vars temps dirty a = true)
             \/ (loads (typeof a) = false /\ old true a = true)).
  { inv H; cbn [Filling.old typeof] in H3 |- *; apply orb_true_iff in H3; destruct H3 as [A | A]; auto; right;
    destruct (loads ty) eqn:LD; simpl in A; auto; right; split; auto; apply orb_true_iff; auto. }
  destruct Q as [A | [[LD A] | [LD A]]].
  + eapply VAL; [ | | exact A]; [econstructor; eauto | reflexivity].
  + unfold load_old in A. rewrite !orb_true_iff in A. destruct A as [[A | A] | A].
    * exfalso. apply negb_true_iff in A.
      inv H1; try (unfold loads in LD; match goal with X: access_mode _ = _ |- _ => rewrite X in LD; discriminate end).
      match goal with X: Mem.loadv _ _ _ = _ |- _ => rewrite (load_points _ _ _ _ _ _ _ ltac:(eassumption) X) in A; discriminate end.
      match goal with X: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv X end.
    * unfold number_load in A. apply andb_true_iff in A. destruct A as [LG A].
      destruct (part vars a) as [[[r d] []] | ] eqn:PA; try discriminate A.
      eapply number_old; eauto.
    * destruct (CL _ _ _ _ H) as (_ & F). eapply outer_old; eauto.
      inv H1; try (unfold loads in LD; match goal with X: access_mode _ = _ |- _ => rewrite X in LD; discriminate end).
      match goal with X: Mem.loadv _ _ _ = _ |- _ => apply loadv_load, load_ptr in X; exact X end.
      match goal with X: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv X end.
  + inv H1; eauto; [unfold loads in LD;
        match goal with X: access_mode _ = _ |- _ => rewrite X in LD; discriminate end |
        match goal with X: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv X end].
- (* an answer *) subst v. apply (BIN op a1 a2 ty v1 v2 b o); [eapply value_answer; eauto | eauto | eauto | right; eauto | auto].
- (* from outside *) destruct (H0 _ _ H2) as (id & G). eapply co_globals; eauto.
- (* local variable *)
  cbn [Filling.old] in H0. apply orb_true_iff in H0. destruct H0 as [A | A].
  { eapply ADR; [ | exact A]; apply place_local; eauto. }
  simpl in A. destruct (vars id) eqn:VX; [discriminate | ]. apply VARS in VX. congruence.
- (* global variable *) eapply co_globals; eauto.
- (* dereference *)
  cbn [Filling.old] in H1. apply orb_true_iff in H1. destruct H1 as [A | A]; [ | eauto].
  eapply ADR; [ | exact A]; constructor; eauto.
- (* field of a structure *)
  cbn [Filling.old] in H4. apply orb_true_iff in H4. destruct H4 as [A | A]; [ | eauto].
  eapply ADR; [ | exact A]; eapply place_struct; eauto.
- (* field of a union *)
  cbn [Filling.old] in H4. apply orb_true_iff in H4. destruct H4 as [A | A]; [ | eauto].
  eapply ADR; [ | exact A]; eapply place_union; eauto.
Qed.

(** *** Assignments *)

Lemma fillable_ok: forall m le a loc ofs bf, mem_ok m -> tmp_ok m le ->
  eval_lvalue ge e le m a loc ofs bf -> fillable sg vars temps dirty a = true ->
  (exists x ty, e!x = Some (loc, ty) /\ dirty x = true)
  \/ exists j o, (class true a = At j \/ class true a = Within j) /\ arrives sg j = true
                 /\ nth_error vargs j = Some (Vptr loc o).
Proof.
  intros * MO TO LV FA. unfold fillable in FA.
  destruct (proj2 (class_ok ge nothing P sg vargs m0 vars temps e VARS Nu fd WC FRESH APART PARTS m le MO TO) _ _ _ _ LV) as (_ & F).
  destruct (class true a) eqn:CL; try discriminate; simpl in F.
- right. exists j, ofs. auto.
- right. destruct F as (o' & F). exists j, o'. auto.
- left. destruct F as (ty & F). exists x, ty; auto.
Qed.

(** An l-value that is part of such a variable: where it is, and where the variable holds numbers. *)

Lemma place_exact: forall m le a loc ofs bf r d ex, tmp_ok m le ->
  eval_lvalue ge e le m a loc ofs bf -> part vars a = Some (r, d, ex) ->
  own_var e loc \/ (exists j o, (class true a = At j \/ class true a = Within j) /\ arrives sg j = true
                               /\ nth_error vargs j = Some (Vptr loc o)) ->
  path ge a = Some (r, d, ex) /\ exists o1, Ptrofs.unsigned ofs = o1 + d
    /\ forall x, 0 <= x < sizeof ge (typeof r) -> nums loc (o1 + x) -> number ge (typeof r) x.
Proof.
  intros m le a loc ofs bf r d ex TO LV PA AL.
  destruct (proj2 (proj2 PARTS) _ _ _ _ PA) as (PT & ST & RK). split; auto.
  destruct (path_eval _ _ _ _ _ _ _ _ LV _ _ _ PT) as (-> & o0 & LR & OE).
  assert (RO: root_ok ge r = true) by (destruct (path_root _ _ _ _ _ PT) as [[X _] | [X _]]; exact X).
  assert (PL: private_here P e loc).
  { destruct AL as [L | (j & o & _ & A & N0)]; [right; auto | left]. apply receives_private. exists j, o; auto. }
  destruct RK as [(x & ty & ->) | (x & ty' & ty & j & targs & tres & cc & att & -> & TA & FT & NT)].
- destruct (root_whole _ _ _ _ _ _ _ RO ltac:(eauto) LR) as (-> & B1). specialize (OE B1).
  rewrite Ptrofs.unsigned_zero in *. simpl in *. inv LR.
  + exists 0. split; auto. match goal with X: e!x = Some _ |- _ => rename X into EX end.
    intros y _ NY. change (0 + y) with y in NY. destruct NY as [N0 | (x' & t' & EX' & _ & N0)].
    * exfalso. eapply FRESH. exists x, ty; eauto. eapply co_private; eauto. eapply co_places; eauto.
    * assert (x' = x) by (eapply APART; eauto). subst x'. congruence.
  + exfalso. match goal with X: Genv.find_symbol _ _ = Some _ |- _ => destruct (co_globals _ _ _ _ _ _ _ _ WC _ _ X) as (V & _ & NP) end.
    destruct PL as [PL | PL]; auto. eapply FRESH; eauto.
- simpl in *. inv LR.
  match goal with X: eval_expr _ _ _ _ _ _ |- _ => inv X end;
    [ | match goal with X: eval_lvalue _ _ _ _ (Etempvar _ _) _ _ _ |- _ => inv X end].
  match goal with X: le!x = Some _ |- _ => destruct (TO _ _ _ X) as (_ & F) end. rewrite TA in F. simpl in F.
  assert (NL: ~ own_var e loc) by (intros L; eapply FRESH; eauto; eapply co_args; eauto).
  destruct AL as [L | (i & o & CL & AR & N0)]; [contradiction | ].
  assert (i = j).
  { destruct (class_part ge sg vars temps x ty' ty j TA _ _ _ PT) as [Q | Q]; destruct CL as [CL | CL]; congruence. }
  subst i.
  destruct (ARR _ AR) as [Q | (b1 & o1 & targs' & tres' & cc' & ty1 & a1 & M1 & _ & M2 & M3 & _ & _ & _ & M4)]; [exfalso; eapply Q; eauto | ].
  assert (targs' = targs) by congruence. subst targs'. rewrite NT in M3. inv M3. rewrite F in M1. inv M1.
  destruct (co_fields _ _ _ _ _ _ _ _ WC _ _ _ _ _ _ _ F (receives_private _ ltac:(eexists _, _; eauto)) FT NT ST) as (B1 & _).
  cbn [pointee] in B1. exists (Ptrofs.unsigned o1). split; [apply OE; lia | ].
  intros z RZ [Z1 | (x' & t' & EX' & _)]; [apply M4; auto | ]. exfalso. apply NL. exists x', t'; auto.
Qed.

Lemma brought_old: forall m le ty a2 v2 v b, mem_ok m -> tmp_ok m le -> fresh_ok m le ->
  eval_expr ge e le m a2 v2 -> sem_cast v2 (typeof a2) ty m = Some v ->
  brings_old sg parms vars temps dirty ty a2 = true -> brings ge m ty v b -> was b.
Proof.
  intros * MO TO FO EV CV BO BR. unfold brings_old in BO. unfold brings in BR. destruct (copied ty).
- destruct BR as (b2 & o2 & -> & y & RY & Q). apply cast_ptr in CV. subst v2.
  apply orb_true_iff in BO. destruct BO as [BO | BO].
  + destruct (proj1 (class_ok ge nothing P sg vargs m0 vars temps e VARS Nu fd WC FRESH APART PARTS m le MO TO) _ _ EV _ _ eq_refl) as (_ & F).
    eapply outer_old; eauto. apply ptr_in_at; eauto.
  + apply andb_true_iff in BO. destruct BO as [NP KS]. eapply numbers_old; eauto. apply (proj1 PARTS); auto.
- destruct BR as (o & ->). apply cast_ptr in CV. eapply (proj1 (old_ok _ _ MO TO FO)); eauto.
Qed.

Lemma assign_fresh: forall m le a1 a2 loc ofs bf v2 v m', mem_ok m -> tmp_ok m le -> fresh_ok m le ->
  eval_lvalue ge e le m a1 loc ofs bf -> eval_expr ge e le m a2 v2 ->
  sem_cast v2 (typeof a2) (typeof a1) m = Some v ->
  assign_loc ge (typeof a1) m loc ofs bf v m' ->
  fill_assign sg parms vars temps dirty a1 a2 = true -> fresh_ok m' le.
Proof.
  intros * MO TO FO LV EV CV AL FA. unfold fill_assign in FA. apply orb_true_iff in FA.
  assert (BR': forall b x, (if copied (typeof a1) then exists b2 o2, v = Vptr b2 o2
             /\ ptr_at m b2 b (Ptrofs.unsigned o2 + (x - Ptrofs.unsigned ofs)) else exists o2, v = Vptr b o2) ->
             Ptrofs.unsigned ofs <= x < Ptrofs.unsigned ofs + sizeof ge (typeof a1) -> brings ge m (typeof a1) v b).
  { intros b x BR RG. unfold brings. destruct (copied (typeof a1)); auto. destruct BR as (b2 & o2 & VE & Q).
    exists b2, o2. split; auto. exists (x - Ptrofs.unsigned ofs). split; [lia | exact Q]. }
  constructor.
- intros b' b I. destruct (assign_ptr _ _ _ _ _ _ _ _ AL _ _ I) as [O | [-> BR]]; [eapply fo_mem; eauto | ].
  destruct FA as [FA | FA]; [left; eapply brought_old; eauto | right].
  apply andb_true_iff in FA. destruct FA as [FA _].
  destruct (fillable_ok _ _ _ _ _ _ MO TO LV FA) as [(y & ty & L & _) | (j & o & _ & A & N0)]; [left; exists y, ty; auto | right; exists j, o; auto].
- intros b' b x N0 I. destruct (assign_into _ _ _ _ _ _ _ _ AL _ _ _ I) as [O | (-> & RG & BR)]; [eapply fo_num; eauto | ].
  destruct FA as [FA | FA]; [eapply brought_old; eauto | ].
  apply andb_true_iff in FA. destruct FA as [FA SP].
  assert (PL: own_var e loc \/ exists j o, (class true a1 = At j \/ class true a1 = Within j) /\ arrives sg j = true
                /\ nth_error vargs j = Some (Vptr loc o)).
  { destruct (fillable_ok _ _ _ _ _ _ MO TO LV FA) as [(y & ty & L & _) | Q]; auto. left; exists y, ty; auto. }
  unfold spares_new in SP.
  destruct (part vars a1) as [[[r1 d1] ex1] | ] eqn:PA1.
  + destruct (place_exact _ _ _ _ _ _ _ _ _ TO LV PA1 PL) as (PT1 & o1 & OE & BK).
    assert (RX: 0 <= x - Ptrofs.unsigned ofs < sizeof ge (typeof a1)) by lia.
    pose proof (path_range ge _ _ _ _ PT1) as RG1.
    replace x with (o1 + (d1 + (x - Ptrofs.unsigned ofs))) in N0 by lia. apply BK in N0; [ | lia].
    destruct (number_path _ _ _ _ _ _ PT1 RX N0) as (-> & N1).
    destruct (copied (typeof a1)) eqn:CP.
    2: { exfalso. destruct BR as (o2 & VE). rewrite VE in CV. apply cast_points in CV.
         destruct (typeof a1); try discriminate SP; try discriminate CV; inv N1; discriminate. }
    destruct BR as (b2 & o2 & -> & Q). apply cast_ptr in CV. subst v2. eapply numbers_old; eauto.
  + exfalso. destruct PL as [(y & ty & EY) | (j & o & CL & AR & NA)].
    * destruct (proj2 (class_ok ge nothing P sg vargs m0 vars temps e VARS Nu fd WC FRESH APART PARTS m le MO TO) _ _ _ _ LV) as (_ & F).
      assert (NG: forall j o, nth_error vargs j <> Some (Vptr loc o)).
      { intros j o NA. eapply FRESH; [exists y, ty; eauto | eapply co_args; eauto]. }
      destruct (class true a1) eqn:CL; try discriminate SP; simpl in F.
      { eapply NG; eauto. }
      destruct F as (ty0 & EX). pose proof (SIMPLE _ _ _ SP EX) as NS.
      destruct N0 as [N0 | (z & ty' & EZ & ST & _)].
      { eapply FRESH; [exists x0, ty0; eauto | ]. eapply co_private; eauto. eapply co_places; eauto. }
      assert (z = x0) by (eapply APART; eauto). subst z. congruence.
    * assert (CL': class true a1 = At j).
      { destruct CL as [CL | CL]; auto. rewrite CL in SP. discriminate SP. }
      rewrite CL' in SP.
      assert (NA': nth_error vargs j = Some (Vptr loc ofs)).
      { destruct (proj2 (class_ok ge nothing P sg vargs m0 vars temps e VARS Nu fd WC FRESH APART PARTS m le MO TO) _ _ _ _ LV) as (_ & F). rewrite CL' in F. exact F. }
      destruct N0 as [N0 | (y & ty & EY & _)]; [ | eapply FRESH; [exists y, ty; eauto | eapply co_args; eauto]].
      destruct (ARR _ AR) as [Q | (b1 & o1 & targs & tres & cc & ty1 & a' & M1 & _ & M2 & M3 & _ & M4 & _)]; [eapply Q; eauto | ].
      rewrite BODY in M2. unfold type_of_function in M2. inv M2. rewrite M3 in SP.
      rewrite NA' in M1. inv M1. apply andb_true_iff in SP. destruct SP as [X1 X2].
      destruct ty1; try discriminate X1. destruct (typeof a1) as [ | | | | t9 a9 | | | | ]; try discriminate X2.
      eapply M4; [reflexivity | | exact N0]. match goal with |- _ <= _ < sizeof _ ?t => change (sizeof ge (Tpointer t9 a9)) with (sizeof ge t) in RG end. lia.
- intros x b' ty b EX D I. destruct (assign_ptr _ _ _ _ _ _ _ _ AL _ _ I) as [O | [-> BR]]; [eapply fo_vars; eauto | ].
  destruct FA as [FA | FA]; [eapply brought_old; eauto | exfalso].
  apply andb_true_iff in FA. destruct FA as [FA _].
  destruct (fillable_ok _ _ _ _ _ _ MO TO LV FA) as [(y & ty' & L & DY) | (j & o & _ & A & N0)].
  + assert (x = y) by (eapply APART; eauto). subst y. congruence.
  + eapply FRESH; [exists x, ty; eauto | eapply co_args; eauto].
- intros. eapply fo_temps; eauto.
Qed.

(** *** Calls *)

Section CALL.

Variables (m: mem) (le: temp_env) (optid: option ident) (a: expr) (al: list expr).
Variables (tys tl: list type) (tres: type) (cc: calling_convention) (args: list val).
Variables (fd': fundef) (sg': fsig).
Hypothesis MO: mem_ok m.
Hypothesis TO: tmp_ok m le.
Hypothesis FO: fresh_ok m le.
Hypothesis EA: eval_exprlist ge e le m al tl args.
Hypothesis TL: extends tys tl.
Hypothesis TF: type_of_fundef fd' = Tfunction tys tres cc.
Hypothesis WC': well_called ge nothing (private_here P e) nums fd' sg' args m.
Hypothesis FC: fill_call sg parms vars temps dirty optid tys tres al sg' = true.

(** The memory that is new since this function was called. *)

Definition recent (b: block) : Prop := Mem.valid_block m b /\ ~ was b /\ ~ own_var e b.

Lemma arrival_arg: forall i b o, arrives sg' i = true -> nth_error args i = Some (Vptr b o) ->
  allowed b /\ (forall x ty, e!x = Some (b, ty) -> dirty x = true) /\ exists ty att, nth_error tys i = Some (Tpointer ty att)
      /\ holds_only (private_here P e) nums ge m b o ty.
Proof.
  intros i b o AR NB. unfold fill_call in FC. rewrite !andb_true_iff in FC. destruct FC as [[_ AO] _]. clear FC.
  destruct (eval_arg _ _ _ _ _ _ _ EA _ _ NB) as (an & ty0 & v1 & N1 & N2 & EX & CV).
  assert (I: In (i, an) (combine (seq O (length al)) al)).
  { eapply in_combine; [ | exact N1]. rewrite nth_error_seq.
    replace (Nat.ltb i (length al)) with true; auto. symmetry. apply Nat.ltb_lt. apply nth_error_Some. congruence. }
  rewrite forallb_forall in AO. specialize (AO _ I). simpl in AO. rewrite AR in AO. simpl in AO.
  unfold arrival_ok in AO. rewrite !orb_true_iff in AO. destruct AO as [[C1 | C1] | C1].
- destruct an; try discriminate. destruct an; try discriminate.
  destruct (vars i0) as [d | ] eqn:VX; [ | discriminate].
  destruct (nth_error tys i) as [ty' | ] eqn:NT; [ | discriminate].
  destruct ty'; try discriminate. apply andb_true_iff in C1. destruct C1 as [DI C1]. apply proj_sumbool_true in C1. subst t0. pose proof (TL _ _ NT) as NT'. rewrite N2 in NT'. inv NT'.
  inv EX; [ | match goal with X: eval_lvalue _ _ _ _ (Eaddrof _ _) _ _ _ |- _ => inv X end].
  match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end;
    [ | match goal with X: e!_ = None |- _ => apply VARS in X; congruence end].
  apply cast_pointer in CV. inv CV.
  match goal with X: e!i0 = Some (?l, ?t) |- _ => rename X into EX end.
  split; [left; eexists _, _; eauto | ].
  split; [intros y ty1 EY; assert (y = i0) by (eapply APART; eauto); congruence | ]. eexists _, _. split; [reflexivity | ].
  match goal with X: e!i0 = Some (_, ?t9) |- _ => assert (NM: forall z, nums loc z -> numeric ge t9 z) end.
  { intros z [Z | (y & t' & EY & NY)].
    { exfalso; eapply FRESH; [eexists _, _; eauto | ]; eapply co_private; eauto; eapply co_places; eauto. }
    assert (y = i0) by (eapply APART; eauto). subst y. congruence. }
  split; [left; reflexivity | ]. split; [intros NS z _ Z; apply NM in Z; destruct Z; congruence | ]. split.
  { intros z Z. left. rewrite Ptrofs.unsigned_zero, Z.sub_0_r. eapply mo_vars; eauto. }
  intros z Z _. rewrite Ptrofs.unsigned_zero in Z. apply NM in Z. apply Z.
- destruct (class false an) eqn:CL; try discriminate.
  apply cast_ptr in CV. subst v1.
  destruct (proj1 (class_ok ge nothing P sg vargs m0 vars temps e VARS Nu fd WC FRESH APART PARTS m le MO TO) _ _ EX _ _ eq_refl) as (_ & F).
  rewrite CL in F. simpl in F. apply andb_true_iff in C1. destruct C1 as [C1 C2].
  destruct (nth_error tys i) as [[ | | | | ty att | | | | ] | ]; try discriminate.
  destruct (nth_error _ j) as [[ | | | | ty' att' | | | | ] | ] eqn:NP; try discriminate.
  apply proj_sumbool_true in C2. subst ty'.
  destruct (ARR _ C1) as [Q | (b1 & o1 & targs & tres1 & cc1 & ty1 & a1 & M1 & P1 & TY & M2 & H1 & H2 & H3 & H4)]; [exfalso; eapply Q; eauto | ].
  rewrite F in M1. inv M1. rewrite BODY in TY. unfold type_of_function in TY. inv TY.
  rewrite NP in M2. inv M2.
  split; [right; exists j, o1; auto | ].
  split; [intros y t' EY; exfalso; eapply FRESH; [exists y, t'; eauto | eapply co_args; eauto] | ]. eexists _, _. split; [reflexivity | ].
  assert (NO: ~ own_var e b1) by (intros L; eapply FRESH; eauto; eapply co_private; eauto).
  assert (NM: forall z, nums b1 z -> Nu b1 z)
    by (intros z [Z | (y & t' & EY & _)]; [exact Z | exfalso; apply NO; exists y, t'; auto]).
  split; auto. split; [intros NS z RZ Z; eapply H2; eauto | ]. split; [ | intros; apply H4; auto].
  intros z PE. destruct (H3 z) as [Z | Z]; [eapply mo_perm; eauto; eapply co_private; eauto | auto | right].
  intros [PL | L]; [left; auto | contradiction].
- destruct an; try discriminate.
  destruct (part vars an) as [[[r d] ex] | ] eqn:PA; [ | discriminate].
  destruct (nth_error tys i) as [ty' | ] eqn:NT; [ | discriminate].
  destruct ty'; try discriminate. rewrite !andb_true_iff in C1. destruct C1 as [[[D1 D2] D3] D4].
  apply proj_sumbool_true in D1. apply cast_ptr in CV. subst v1.
  inv EX; [ | match goal with X: eval_lvalue _ _ _ _ (Eaddrof _ _) _ _ _ |- _ => inv X end].
  match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => rename X into LV end.
  destruct (inner_holds ge nothing P sg vargs m0 vars temps e VARS Nu fd WC FRESH APART PARTS m le an _ _ _ _ _ _ _ _ _ _ MO TO LV PA eq_refl D2 D3
              ltac:(intros x t2 ->; destruct (vars x); congruence) ltac:(rewrite BODY; reflexivity))
    as [(x & t2 & -> & EX & H) | (x & t1 & t2 & k & o1 & att & -> & TA & NVK & NPK & H)].
  + destruct (vars x) as [c' | ] eqn:VX; [ | discriminate]. split; [left; exists x, t2; auto | ].
    split; [intros y t' EY; assert (y = x) by (eapply APART; eauto); congruence | ].
    eexists _, _; split; [reflexivity | exact H].
  + rewrite TA in D4.
    destruct (ARR _ D4) as [Q | (b1 & o2 & targs & tres1 & cc1 & ty1 & a1 & N3 & P1 & TY & N4 & H1)]; [exfalso; eapply Q; eauto | ].
    rewrite NVK in N3. inv N3. rewrite BODY in TY. unfold type_of_function in TY. inv TY. rewrite NPK in N4. inv N4.
    split; [right; exists k, o2; auto | ].
    split; [intros y t' EY; exfalso; eapply FRESH; [exists y, t'; eauto | eapply co_args; eauto] | ].
    eexists _, _; split; [reflexivity | exact (H H1)].
Qed.

Lemma callee_arrival: arrival ge (private_here P e) nums fd' sg' args m.
Proof.
  intros i AR. destruct (nth_error args i) as [v | ] eqn:N0; [ | left; congruence].
  destruct (classic (exists b o, v = Vptr b o)) as [(b & o & ->) | NV]; [right | left; intros b o X; apply NV; inv X; eauto].
  destruct (arrival_arg _ _ _ AR N0) as (AL & _ & ty & att & NT & HO).
  exists b, o, tys, tres, cc, ty, att. split; auto. split; [apply allowed_private; auto | ]. auto.
Qed.

Lemma recent_called: well_called ge recent (private_here P e) nums fd' sg' args m.
Proof.
  pose proof FC as FC0. unfold fill_call in FC0. rewrite !andb_true_iff in FC0. destruct FC0 as [[LG _] _].
  constructor; try (apply WC'; fail).
- intros b' b I. destruct (co_memory _ _ _ _ _ _ _ _ WC' _ _ I) as (V & NP & _). split; auto. split; auto.
  intros (_ & NW & _). destruct (fo_mem _ _ FO _ _ I) as [W | A]; [contradiction | apply allowed_private; auto].
- intros b (V & NW & NL). split; auto. intros [PB | L]; auto. apply NW. eapply co_private; eauto.
- intros id b X. destruct (co_globals _ _ _ _ _ _ _ _ WC _ _ X) as (V & _).
  destruct (co_globals _ _ _ _ _ _ _ _ WC' _ _ X) as (V' & _ & NP). split; auto. split; auto.
  intros (_ & NW & _); auto.
- intros n SO. destruct (callee_arrival n) as [Q | (b & o & targs & tres1 & cc1 & ty & a1 & N0 & PB & Q)];
    [unfold arrives; rewrite SO, Nat.eqb_refl; reflexivity | left; exact Q | right].
  exists b, o, targs, tres1, cc1, ty, a1. auto.
- intros b' b x N0 I (_ & NW & _). apply NW. eapply fo_num; eauto.
- intros i b o targs0 tres0 cc0 ty N0 TY NT LO. split; [ | eapply (co_number _ _ _ _ _ _ _ _ WC'); eauto].
  intros (_ & NW & _). apply NW. assert (targs0 = tys) by congruence. subst targs0.
  destruct (eval_arg _ _ _ _ _ _ _ EA _ _ N0) as (aj & ty' & v1 & N1 & N2 & EX & CV).
  apply cast_ptr in CV. pose proof (TL _ _ NT) as NT'. assert (ty' = ty) by congruence. subst ty'.
  rewrite forallb_forall in LG. specialize (LG (ty, aj)). simpl in LG. rewrite LO in LG. simpl in LG.
  eapply (proj1 (old_ok _ _ MO TO FO)); eauto. apply LG. clear - N1 NT. rename NT into N2.
  revert i al N1 N2. induction tys as [ | x l IH]; intros [ | i] [ | y l'] N1 N2; try discriminate; simpl in *;
  [left; congruence | right; eauto].
Qed.

Lemma call_fresh: forall v m1,
  respects_pointers recent (private_here P e) nums sg' args m v m1 -> confines nums sg' tres args m v m1 ->
  fresh_ok m1 (set_opttemp optid v le).
Proof.
  intros v m1 RP CF.
  assert (RC: forall b', receives sg' args b' -> allowed b')
    by (intros b' (i & o & AR & N0); eapply arrival_arg; eauto).
  assert (TR: forall b', target sg' args b' -> receives sg' args b').
  { intros b' (n & o & SO & N0). exists n, o. split; auto. unfold arrives. rewrite SO, Nat.eqb_refl. auto. }
  assert (NW: forall b' b, ptr_in m1 b' b -> was b \/ ~ Mem.valid_block m b \/ recent b).
  { intros b' b I. destruct (rp_memory _ _ _ _ _ _ _ _ RP _ _ I) as (_ & NP & _). unfold recent.
    destruct (classic (was b)); auto. destruct (classic (Mem.valid_block m b)); auto. right; right.
    split; auto. split; auto. intros L. apply NP. right; auto. }
  constructor.
- intros b' b I. destruct (NW _ _ I) as [W | [NV | RB]]; auto.
  + destruct (cf_memory _ _ _ _ _ _ _ CF _ _ I) as [V | R]; [contradiction | right; eauto].
  + destruct (rp_memory _ _ _ _ _ _ _ _ RP _ _ I) as (_ & _ & X). destruct (X RB) as [[_ O] | [TG _]].
    * eapply fo_mem; eauto.
    * right; eauto.
- intros b' b x N0 I. assert (I': ptr_in m1 b' b) by (apply ptr_in_at; eauto).
  destruct (NW _ _ I') as [W | [NV | RB]]; auto.
  + exfalso. apply NV. eapply cf_numbers; eauto.
  + exfalso. eapply (rp_numbers _ _ _ _ _ _ _ _ RP); eauto.
- intros x b' ty b EX D I. destruct (NW _ _ I) as [W | [NV | RB]]; auto; exfalso.
  + destruct (cf_memory _ _ _ _ _ _ _ CF _ _ I) as [V | (i & o & AR & N0)]; [contradiction | ].
    destruct (arrival_arg _ _ _ AR N0) as (_ & DX & _). specialize (DX _ _ EX). congruence.
  + destruct (rp_memory _ _ _ _ _ _ _ _ RP _ _ I) as (_ & _ & X). destruct (X RB) as [[_ O] | [TG _]].
    * destruct RB as (_ & W & _). apply W. eapply fo_vars; eauto.
    * destruct (TR _ TG) as (i & o & AR & N0).
      destruct (arrival_arg _ _ _ AR N0) as (_ & DX & _). specialize (DX _ _ EX). congruence.
- intros x b o X D. rewrite set_opttemp_get in X.
  destruct optid as [y | ]; [ | eapply fo_temps; eauto]. destruct (peq x y); [ | eapply fo_temps; eauto].
  subst y. inv X. unfold fill_call in FC. rewrite !andb_true_iff in FC. destruct FC as [_ RO]. rewrite D in RO. simpl in RO.
  destruct (rp_result _ _ _ _ _ _ _ _ RP _ _ eq_refl) as (_ & NP & Z).
  destruct (classic (was b)) as [W | W]; auto. exfalso.
  assert (NG: gives_new sg' tres = false).
  { unfold gives_new. unfold result_old in RO. destruct (sig_out sg'); destruct (sig_result sg'); auto; try discriminate; apply negb_true_iff in RO; auto. }
  destruct (cf_result _ _ _ _ _ _ _ CF _ _ eq_refl) as [V | G]; [ | congruence].
  destruct (classic (private_here P e b)) as [PH | PH].
  { destruct (NP PH) as (SO & EG & j & o1 & SR & N0). unfold result_old in RO. rewrite SO in RO.
    destruct (eval_arg _ _ _ _ _ _ _ EA _ _ N0) as (aj & ty & v1 & N1 & _ & EX & CV). apply cast_ptr in CV. subst v1.
    assert (Q: clean_place sg dirty (class false aj)
               && (old false aj || match class false aj with Local _ => negb (sig_echo sg') | _ => false end) = true)
      by (destruct (sig_result sg'); inv SR; try discriminate RO; rewrite N1 in RO; exact RO).
  apply andb_true_iff in Q. destruct Q as [_ Q2]. rewrite EG in Q2.
    assert (O: old false aj = true) by (destruct (old false aj); auto; destruct (class false aj); discriminate Q2).
    apply W. eapply (proj1 (old_ok _ _ MO TO FO)); eauto. }
  clear NP. rename PH into NP.
  destruct Z as (SO & j & b1 & o1 & CS & N0 & R).
  { split; auto. split; auto. intros L. apply NP. right; auto. }
  assert (SR: source (sig_result sg') = Some j).
  { destruct (comes_from_cases _ _ CS) as [SR | (_ & md & _ & HO)]; auto. exfalso.
    destruct md; try discriminate HO; simpl in HO; unfold renews, moving in HO; rewrite SO in HO; discriminate. }
  unfold result_old in RO. rewrite SO in RO.
  destruct (eval_arg _ _ _ _ _ _ _ EA _ _ N0) as (aj & ty & v1 & N1 & _ & EX & CV). apply cast_ptr in CV. subst v1.
  assert (Q: clean_place sg dirty (class false aj)
             && (old false aj || match class false aj with Local _ => negb (sig_echo sg') | _ => false end) = true)
    by (destruct (sig_result sg'); inv SR; try discriminate RO; rewrite N1 in RO; exact RO).
  apply andb_true_iff in Q. destruct Q as [Q1 Q2]. destruct R as [-> | [PB I]].
  + apply orb_true_iff in Q2. destruct Q2 as [Q2 | Q2]; [apply W; eapply (proj1 (old_ok _ _ MO TO FO)); eauto | ].
    destruct (proj1 (class_ok ge nothing P sg vargs m0 vars temps e VARS Nu fd WC FRESH APART PARTS m le MO TO) _ _ EX _ _ eq_refl) as (_ & F).
    destruct (class false aj); try discriminate Q2. destruct F as (ty1 & F). apply NP. right. exists x0, ty1; auto.
  + destruct (proj1 (class_ok ge nothing P sg vargs m0 vars temps e VARS Nu fd WC FRESH APART PARTS m le MO TO) _ _ EX _ _ eq_refl) as (_ & F).
    apply W. eapply outer_old; eauto.
Qed.

End CALL.

(** *** The body *)

Local Notation ok := (body_ok sg parms vars temps callees).
Local Notation filled_ok := (fill_ok sg parms (fn_return f) vars temps dirty filling).

Inductive cont_fill : cont -> Prop :=
  | fill_end: cont_fill K
  | fill_seq: forall s k, ok s = true -> filled_ok s = true -> cont_fill k -> cont_fill (Kseq s k)
  | fill_loop1: forall s1 s2 k, ok (Sloop s1 s2) = true -> filled_ok (Sloop s1 s2) = true -> cont_fill k ->
      cont_fill (Kloop1 s1 s2 k)
  | fill_loop2: forall s1 s2 k, ok (Sloop s1 s2) = true -> filled_ok (Sloop s1 s2) = true -> cont_fill k ->
      cont_fill (Kloop2 s1 s2 k)
  | fill_switch: forall k, cont_fill k -> cont_fill (Kswitch k).

Lemma fill_over: forall k, cont_fill k -> Runs.over K k.
Proof using. induction 1; constructor; auto. Qed.

Lemma fill_call_cont: forall k, cont_fill k -> call_cont k = K.
Proof using KC. induction 1; auto. apply call_cont_id; auto. Qed.

Lemma fill_inside: forall k, cont_fill k ->
  match k with
  | Kseq s k => ok s = true /\ filled_ok s = true /\ cont_fill k
  | Kloop1 s1 s2 k | Kloop2 s1 s2 k => ok (Sloop s1 s2) = true /\ filled_ok (Sloop s1 s2) = true /\ cont_fill k
  | Kswitch k => cont_fill k
  | _ => True
  end.
Proof using KC. destruct 1; auto. destruct K; auto; contradiction. Qed.

Lemma fill_ends: forall m le v m', mem_ok m -> fresh_ok m le ->
  Mem.free_list m (blocks_of_env ge e) = Some m' ->
  (forall b o, v = Vptr b o -> was b \/ gives_new sg (fn_return f) = true) -> confines Nu sg (fn_return f) vargs m0 v m'.
Proof.
  intros m le v m' MO FO FL RV. destruct (free_list_effect _ _ _ FL) as (_ & X & C & D).
  constructor; auto.
- intros b' b I. destruct (fo_mem _ _ FO _ _ (C _ _ I)) as [W | [(x & ty & EX) | R]]; auto. exfalso.
  destruct I as (o & ofs & q & n & PE & _). destruct (var_contents _ _ VARS _ _ _ EX) as (c & VX).
  destruct (mo_vars _ _ _ _ _ _ _ _ _ _ MO _ _ _ _ EX VX) as (_ & Y & _).
  eapply D; [ | | exact PE].
  + unfold blocks_of_env. apply in_map_iff. exists (x, (b', ty)). split; [reflexivity | ].
    apply PTree.elements_correct; eauto.
  + apply Y. eapply Mem.perm_max, Mem.perm_implies; [apply X; exact PE | constructor].
- intros b' b x N0 I. eapply fo_num; [exact FO | left; exact N0 | eapply free_list_at; eauto].
Qed.

Theorem fill_runs: forall n, (n <= N)%nat -> forall s k le m v m',
  runs ge K n (State f s k e le m) (Returnstate v K m') ->
  ok s = true -> filled_ok s = true -> cont_fill k -> mem_ok m -> tmp_ok m le -> fresh_ok m le ->
  confines Nu sg (fn_return f) vargs m0 v m'.
Proof.
  induction n as [n IH] using (well_founded_induction lt_wf).
  intros LN s k le m v m' R OK FI CK MO TO FO. inv R.
  match goal with X: loose_step _ _ _ _ |- _ => rename X into ST end.
  match goal with X: runs _ _ _ _ _ |- _ => rename X into R end.
  assert (GO: forall s1 k1 le1 m1, s2 = State f s1 k1 e le1 m1 ->
    ok s1 = true -> filled_ok s1 = true -> cont_fill k1 -> mem_ok m1 -> tmp_ok m1 le1 -> fresh_ok m1 le1 ->
    confines Nu sg (fn_return f) vargs m0 v m').
  { intros. subst s2. eapply IH; eauto; lia. }
  assert (END: forall v1 m1, s2 = Returnstate v1 K m1 ->
    Mem.free_list m (blocks_of_env ge e) = Some m1 ->
    (forall b o, v1 = Vptr b o -> was b \/ gives_new sg (fn_return f) = true) -> confines Nu sg (fn_return f) vargs m0 v m').
  { intros v1 m1 -> FL RV. apply runs_returned in R. inv R. eapply fill_ends; eauto. }
  assert (LOOPS: forall s1 s2, ok (Sloop s1 s2) = true -> filled_ok (Sloop s1 s2) = true ->
    ok s1 = true /\ ok s2 = true /\ filled_ok s1 = true /\ filled_ok s2 = true).
  { intros a1 a2 X Y. simpl in X, Y. apply andb_true_iff in X, Y. tauto. }
  inv_loose ST; try discriminate.
- (* assignment *)
  simpl in OK, FI. apply andb_true_iff in OK. destruct OK as [OK SPA].
  edestruct assign_keeps as (A & B & _);
    [exact VARS | exact WC | exact FRESH | exact APART | exact PARTS | exact SIMPLE | exact BODY | exact MO | exact TO | eauto .. | ].
  eapply GO; eauto. eapply assign_fresh with (m := m); eauto.
- (* set *)
  simpl in OK, FI. eapply GO; eauto.
  + intros i b o X. rewrite PTree.gsspec in X. destruct (peq i id); auto.
    inv X. match goal with X: eval_expr _ _ _ _ _ _ |- _ =>
      destruct (proj1 (class_ok ge nothing P sg vargs m0 vars temps e VARS Nu fd WC FRESH APART PARTS m le MO TO) _ _ X _ _ eq_refl) end.
    split; auto. eapply cle_fits; eauto.
  + constructor; try (apply FO). intros x b o X D. rewrite PTree.gsspec in X. destruct (peq x id); [ | eapply fo_temps; eauto].
    subst x. inv X. rewrite D in FI. simpl in FI. eapply (proj1 (old_ok _ _ MO TO FO)); eauto.
- (* call *)
  simpl in OK, FI. apply andb_true_iff in OK. destruct OK as [NKO OK].
  destruct (filling a) as [l | ] eqn:CE; [ | discriminate]. rewrite (FILLING _ _ CE) in OK.
  match goal with X: classify_fun _ = _ |- _ => rewrite X in FI end.
  edestruct CALLEES as ([sg' h] & IN & HF & FF); eauto.
  match goal with X: type_of_fundef fd0 = Tfunction _ ?t _ |- _ =>
    assert (TR: result_type fd0 = t) by (unfold result_type; rewrite X; auto); rewrite <- TR in * end.
  rewrite forallb_forall in OK, FI. specialize (OK _ IN). specialize (FI _ IN). simpl in OK, FI.
  rewrite !andb_true_iff in OK. destruct OK as [[OK AO] RO].
  match goal with X: eval_exprlist _ _ _ _ _ _ ?w |- _ => rename X into EL; rename w into args0 end.
  assert (WC': well_called ge nothing (private_here P e) nums fd0 sg' args0 m)
    by (eapply callee_called with (fd := fd); eauto).
  assert (PA: h = true -> plain_args (private_here P e) sg' args0).
  { intros HE. subst h. unfold args_ok in AO. simpl in AO.
    rewrite forallb_forall in AO. intros j b o NA NO.
    edestruct arg_class as (aj & N1 & _ & F1);
      [exact VARS | exact WC | exact FRESH | exact APART | exact PARTS | exact MO | exact TO | exact EL | exact NA | ].
    assert (Q: In (j, aj) (combine (seq O (length al)) al)).
    { eapply in_combine; [ | exact N1]. rewrite nth_error_seq.
      replace (Nat.ltb j (length al)) with true; auto. symmetry. apply Nat.ltb_lt. apply nth_error_Some. congruence. }
    apply AO in Q. simpl in Q. unfold is_out in NO. rewrite NO in Q. simpl in Q.
    apply (cle_fits _ _ _ _ _ _ _ _ _ _ Q) in F1. unfold private_here. simpl in F1. tauto. }
  destruct (runs_split ge K _ _ _ _ R optid f e le k) as (n1 & n2 & v1 & m1 & R1 & R2 & LEN).
  { apply fill_over; auto. } { constructor. }
  assert (LN1: (n1 <= N)%nat) by lia.
  assert (RP: respects_pointers nothing (private_here P e) nums sg' args0 m v1 m1).
  { eapply HF; [exact LN1 | | exact R1 | exact WC' | exact PA]. exact I. }
  assert (RN: respects_pointers (recent m) (private_here P e) nums sg' args0 m v1 m1).
  { eapply HF; [exact LN1 | | exact R1 | | exact PA]. exact I. eapply recent_called; eauto. }
  assert (CF: confines nums sg' (result_type fd0) args0 m v1 m1).
  { eapply FF; [exact LN1 | | exact R1 | exact WC' | exact PA | ]. exact I. eapply callee_arrival; eauto. }
  edestruct (call_keeps ge nothing P sg vargs m0 vars temps e) with (m := m) (le := le) (f := f) as (A & B & _); eauto; [intros ? _ [] | ].
  destruct (runs_return _ _ _ _ _ _ _ _ _ _ _ _ R2 (fill_over _ CK)) as (n3 & -> & X3).
  eapply IH; [ | | exact X3 | | | | exact A | exact B | eapply call_fresh with (m := m); eauto]; auto; lia.
- (* sequence *)
  simpl in OK, FI. apply andb_true_iff in OK, FI. destruct OK, FI. eapply GO; eauto. constructor; auto.
- apply fill_inside in CK; decompose [and] CK. eapply GO; eauto.
- apply fill_inside in CK; decompose [and] CK. eapply GO; eauto.
- apply fill_inside in CK; decompose [and] CK. eapply GO; eauto.
- (* if *)
  simpl in OK, FI. apply andb_true_iff in OK, FI. destruct OK, FI. eapply GO; eauto; destruct b; auto.
- (* loop *)
  destruct (LOOPS _ _ OK FI) as (A1 & A2 & A3 & A4). eapply GO; eauto. constructor; auto.
- apply fill_inside in CK. destruct CK as (O1 & F1 & CK). destruct (LOOPS _ _ O1 F1) as (A1 & A2 & A3 & A4).
  eapply GO; eauto. constructor; auto.
- apply fill_inside in CK; decompose [and] CK. eapply GO; eauto.
- apply fill_inside in CK. destruct CK as (O1 & F1 & CK). eapply GO; eauto.
- apply fill_inside in CK; decompose [and] CK. eapply GO; eauto.
- eapply END; eauto. rewrite (fill_call_cont _ CK). reflexivity. intros; discriminate.
- eapply END; eauto. rewrite (fill_call_cont _ CK). reflexivity. intros b o ->.
  match goal with X: sem_cast _ _ _ _ = _ |- _ => apply cast_ptr in X; subst end.
  simpl in FI. apply orb_true_iff in FI. destruct FI as [G | O1]; auto. left.
  eapply (proj1 (old_ok _ _ MO TO FO)); eauto.
- assert (k = K) by (pose proof (fill_call_cont _ CK) as X; rewrite call_cont_id in X; auto). subst k.
  eapply END; eauto. intros; discriminate.
- (* switch *)
  eapply GO; eauto; [ | | constructor; auto].
  + apply (select_switch_all (fun s => ok s = true)); auto.
    * intros s1 s3 X Y. simpl. rewrite X; auto.
    * simpl in OK. revert OK. clear. induction sl; simpl; intros OK; auto. apply andb_true_iff in OK. destruct OK; auto.
  + apply (select_switch_all (fun s => filled_ok s = true)); auto.
    * intros s1 s3 X Y. simpl. rewrite X; auto.
    * simpl in FI. revert FI. clear. induction sl; simpl; intros OK; auto. apply andb_true_iff in OK. destruct OK; auto.
- apply fill_inside in CK. eapply GO; eauto.
- apply fill_inside in CK. eapply GO; eauto.
Qed.

End RUN.

(** ** Functions *)

(** [malloc] and [free] do this. *)

Lemma malloc_fills: forall ge n targs tres cc h, fills_for ge n (External EF_malloc targs tres cc) (malloc_sig, h).
Proof.
  intros ge n targs tres cc h P Nu k vargs m v m' j _ KC R WC _ _. simpl fst in *.
  apply runs_run_to, external_run in R. destruct R as (t & X). simpl in X. inv X.
  match goal with Y: Mem.alloc _ _ _ = _ |- _ => rename Y into AL end.
  match goal with Y: Mem.store _ _ _ _ _ = _ |- _ => rename Y into ST end.
  assert (PT: forall b' b0, ptr_in m' b' b0 -> ptr_in m b' b0).
  { intros b' b0 Y.
    destruct (written _ _ _ _ _ (Mem.store_mem_contents _ _ _ _ _ _ ST)
                (fun b o => Mem.perm_store_2 _ _ _ _ _ _ ST b o Cur Readable) _ _ Y)
      as [Z | (_ & ofs & q & n0 & Z)].
    - eapply alloc_ptr; eauto.
    - apply encode_ptr in Z. unfold Vptrofs in Z. destruct Archi.ptr64; discriminate. }
  assert (OLD: forall b' b0, ptr_in m' b' b0 -> Mem.valid_block m b0)
    by (intros b' b0 Y; apply PT in Y; eapply (co_memory _ _ _ _ _ _ _ _ WC); eauto).
  constructor; [left; eauto | right; reflexivity | ].
  intros b' b0 x _ Y. eapply OLD. apply ptr_in_at; eauto.
Qed.

Lemma free_fills: forall ge n targs tres cc h, fills_for ge n (External EF_free targs tres cc) (free_sig, h).
Proof.
  intros ge n targs tres cc h P Nu k vargs m v m' j _ KC R WC _ _. simpl fst in *.
  apply runs_run_to, external_run in R. destruct R as (t & X). simpl in X.
  assert (E: v = Vundef /\ (forall b' b, ptr_in m' b' b -> ptr_in m b' b)).
  { inv X; [ | auto]. split; auto. intros. eapply free_ptr; eauto. }
  destruct E as (-> & PT).
  assert (OLD: forall b' b0, ptr_in m' b' b0 -> Mem.valid_block m b0)
    by (intros b' b0 Y; apply PT in Y; eapply (co_memory _ _ _ _ _ _ _ _ WC); eauto).
  constructor; [left; eauto | intros; discriminate | ].
  intros b' b0 x _ Y. eapply OLD. apply ptr_in_at; eauto.
Qed.

(** What is assumed of a function without a definition: new memory that it makes is pointed to only from where its
  signature says. *)

Definition filling_function (ge: genv) (fd: fundef) (x: entry) : Prop := forall n, fills_for ge n fd x.

(** *** Temporaries that may point to new memory

  Nothing is proved about how these are found: [fill_ok] checks them. *)

Section DIRTY.

Variable sg: fsig.
Variable parms: list type.
Variable vars: locals.
Variable temps: ident -> cls.
Variable callees: expr -> option (list entry).

Fixpoint dirtied (dirty: PTree.t unit) (s: statement) : PTree.t unit :=
  let is x := match dirty!x with Some _ => true | None => false end in
  match s with
  | Sassign a1 a2 =>
      match class sg vars temps true a1 with
      | Local x => if is x || brings_old sg parms vars temps is (typeof a1) a2 then dirty else PTree.set x tt dirty
      | _ => dirty end
  | Sset x a => if is x || old sg vars temps is false a then dirty else PTree.set x tt dirty
  | Scall optid a al =>
      match callees a, classify_fun (typeof a) with
      | Some l, fun_case_f _ tr _ =>
          let fill d y := fold_left (fun d z =>
              match snd z with
              | Eaddrof q _ => match var_part q with None => d | Some x => if arrives (fst y) (fst z) && negb (is x) then PTree.set x tt d else d end
              | _ => d end) (combine (seq O (length al)) al) d in
          let dirty := fold_left fill l dirty in
          match optid with
          | Some x => if is x || forallb (fun y => result_old sg vars temps is al (fst y) tr) l then dirty
                      else PTree.set x tt dirty
          | None => dirty end
      | _, _ => dirty end
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => dirtied (dirtied dirty s1) s2
  | Sswitch _ sl => dirtied_cases dirty sl
  | _ => dirty
  end
with dirtied_cases (dirty: PTree.t unit) (sl: labeled_statements) : PTree.t unit :=
  match sl with LSnil => dirty | LScons _ s sl => dirtied_cases (dirtied dirty s) sl end.

Fixpoint find_dirty (n: nat) (s: statement) (dirty: PTree.t unit) : PTree.t unit :=
  match n with
  | O => dirty
  | S n => let next := dirtied dirty s in
           if PTree.beq (fun _ _ => true) dirty next then dirty else find_dirty n s next
  end.

End DIRTY.

Definition only (fol: ident -> bool) (tab: table) : table := fun id => if fol id then tab id else None.

(** What the check of [Bodies] found about a function, and where the check of this file fails. *)

Record found := mk_found { fd_vars: locals; fd_temps: ident -> cls; fd_dirty: ident -> bool }.

Definition find_new (fol: ident -> bool) (tab: table) (p: program) (x: entry) (f: function) : found :=
  let (sg, helper) := x in
  let st := infer_function sg helper (prog_comp_env p) f (callees_in tab p) in
  let vars := known (prog_comp_env p) f st in
  let dirty := find_dirty sg (type_of_params (fn_params f)) vars (get_temp st) (callees_in (only fol tab) p vars)
                 (S (length (fn_params f) + length (fn_temps f) + length (fn_vars f))) (fn_body f) (PTree.empty _) in
  mk_found vars (get_temp st) (fun y => match dirty!y with Some _ => true | None => false end).

Definition fill_statement (fol: ident -> bool) (tab: table) (p: program) (x: entry) (f: function) : statement -> bool :=
  let d := find_new fol tab p x f in
  fill_ok (fst x) (type_of_params (fn_params f)) (fn_return f) (fd_vars d) (fd_temps d) (fd_dirty d)
    (callees_in (only fol tab) p (fd_vars d)).

Definition fill_function (fol: ident -> bool) (tab: table) (p: program) (x: entry) (f: function) : bool :=
  function_ok tab p x f && fill_statement fol tab p x f (fn_body f).

Definition fill_definition (fol: ident -> bool) (tab: table) (p: program) (x: ident * globdef fundef type) : bool :=
  match snd x, tab (fst x) with
  | Gfun fd, Some (sg, h) =>
      match fd with
      | Internal f => fill_function fol tab p (sg, h) f
      | External EF_malloc _ _ _ => proj_sumbool (fsig_eq sg malloc_sig)
      | External EF_free _ _ _ => proj_sumbool (fsig_eq sg free_sig)
      | External _ _ _ _ => true
      end
  | _, _ => true
  end.

(** All functions of [fol] pass. *)

Definition fills_ok (fol: ident -> bool) (tab: table) (p: program) : bool :=
  forallb (fun x => negb (fol (fst x)) || fill_definition fol tab p x) (prog_defs p).

(** Those of them that are assumed to do this. *)

Definition fills_library (fol: ident -> bool) (tab: table) (p: program) : Prop :=
  forall id fd x, In (id, Gfun fd) (prog_defs p) -> fol id = true -> tab id = Some x -> is_library fd = true ->
    filling_function (globalenv p) fd x.

Lemma signatures_only: forall fol tab l r, signatures (only fol tab) l = Some r -> signatures tab l = Some r.
Proof.
  induction l as [ | i l]; simpl; intros r S; auto. unfold only at 1 in S.
  destruct (fol i); [ | discriminate]. destruct (tab i); [ | discriminate].
  destruct (signatures (only fol tab) l); [ | discriminate]. rewrite (IHl _ eq_refl). exact S.
Qed.

Lemma callees_only: forall fol tab p vars a l,
  callees_in (only fol tab) p vars a = Some l -> callees_in tab p vars a = Some l.
Proof.
  intros * C. unfold callees_in in *.
  destruct a; try (destruct (classify_fun _); try discriminate; apply signatures_only in C; exact C).
  destruct t; try (destruct (classify_fun _); try discriminate; apply signatures_only in C; exact C).
  destruct (vars i); try discriminate. apply signatures_only in C. exact C.
Qed.

Section TABLE.

Variables (tab: table) (p: program) (fol: ident -> bool).
Let ge := globalenv p.

Lemma body_fills: forall N x f,
  (forall id fd x, In (id, Gfun fd) (prog_defs p) -> tab id = Some x -> honest_for ge N fd x) ->
  (forall id fd x, In (id, Gfun fd) (prog_defs p) -> fol id = true -> tab id = Some x -> fills_for ge N fd x) ->
  fill_function fol tab p x f = true -> fills_for ge (S N) (Internal f) x.
Proof.
  intros N [sg helper] f IH IF OK P Nu k vargs m v m' j LJ KC R WC PA AR. simpl in WC, PA, AR |- *.
  unfold fill_function in OK. apply andb_true_iff in OK. destruct OK as [OK FI].
  unfold fill_statement in FI. cbn [fst] in FI.
  assert (FV: fd_vars (find_new fol tab p (sg, helper) f)
    = known (prog_comp_env p) f (infer_function sg helper (prog_comp_env p) f (callees_in tab p))) by reflexivity.
  assert (FT: fd_temps (find_new fol tab p (sg, helper) f)
    = get_temp (infer_function sg helper (prog_comp_env p) f (callees_in tab p))) by reflexivity.
  rewrite FV, FT in FI. clear FV FT.
  set (dirty := fd_dirty _) in FI. clearbody dirty.
  unfold function_ok in OK. set (st := infer_function sg helper (prog_comp_env p) f (callees_in tab p)) in *.
  set (vars := known (prog_comp_env p) f st) in *. set (temps := get_temp st) in *.
  rewrite !andb_true_iff in OK. destruct OK as [[[[[O1 O2] _] _] O5] O6].
  inv R. match goal with X: loose_step _ _ _ _ |- _ => inv_loose X end.
  match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end.
  match goal with X: alloc_variables _ _ _ _ _ _ |- _ => rename X into AL end.
  destruct (alloc_facts _ _ _ _ _ _ _ _ _ _ _ WC AL) as (FR & AP & VA & PE & PT & VS); auto.
  assert (V: forall x, e!x = None <-> vars x = None).
  { intros x. rewrite (alloc_names _ _ _ _ _ _ AL). unfold empty_env. rewrite PTree.gempty.
    rewrite forallb_forall in O5, O6. split.
    - intros [_ NI]. destruct (vars x) as [c | ] eqn:VX; auto. exfalso. apply NI.
      unfold vars, known, get_vars in VX. simpl in VX. apply PTree.elements_correct in VX. apply O6 in VX.
      apply existsb_exists in VX. destruct VX as ([y ty] & IN & EQ). simpl in EQ.
      apply Pos.eqb_eq in EQ. subst y. apply (in_map fst) in IN. exact IN.
    - intros VX. split; auto. intros IN. unfold var_names in IN. apply in_map_iff in IN.
      destruct IN as ([y ty] & EQ & IN). simpl in EQ. subst y. apply O5 in IN. simpl in IN.
      change (vars x) with (get_vars st x) in VX. rewrite VX in IN. discriminate. }
  assert (OLD: forall b' b, ptr_in m1 b' b -> Mem.valid_block m b)
    by (intros b' b I; eapply (co_memory _ _ _ _ _ _ _ _ WC); eauto).
  eapply (fill_runs ge P Nu sg vargs m vars temps dirty (callees_in tab p vars) (callees_in (only fol tab) p vars)
            (Internal f) f e k N) with (n := n); eauto.
- apply known_right. reflexivity.
- intros x b ty NS X. simpl in NS. unfold not_a_struct in NS. rewrite forallb_forall in NS.
  destruct (alloc_types _ _ _ _ _ _ AL _ _ _ X) as [Y | Y]; [unfold empty_env in Y; rewrite PTree.gempty in Y; discriminate | ].
  apply NS in Y. simpl in Y. rewrite Pos.eqb_refl in Y. simpl in Y. apply negb_true_iff in Y. exact Y.
- apply callees_only.
- intros a l le1 m2 vf fd' tys tres cc C EV FF CF TF.
  destruct (callees_found _ _ _ _ V _ _ _ _ _ _ _ _ _ C EV FF CF TF) as (id & sg' & A & B & D).
  unfold only in B. destruct (fol id) eqn:FO; [ | discriminate].
  exists sg'; split; auto. split; [eapply IH | eapply IF]; eauto.
- lia.
- constructor.
- constructor; auto.
  + intros b' b I. destruct (co_memory _ _ _ _ _ _ _ _ WC _ _ (PT _ _ I)) as (X & Y & _).
    split; auto. split; auto. intros L. eapply FR; eauto.
  + intros x b ty c EX VX. destruct (VS _ _ _ EX) as (Y1 & Y2 & Y3). split; auto. split; auto.
    intros b1 I. exfalso. eapply Y3; eauto.
  + intros. eapply alloc_keeps; eauto.
  + intros b' b x _ _ [].
- eapply params_fit; eauto.
  { intros i x t b o X Y. eapply (co_types _ _ _ _ _ _ _ _ WC); [exact Y | reflexivity | ].
    apply (param_type _ _ _ _ X). }
  { intros i x t b o LG X Y. eapply (co_number _ _ _ _ _ _ _ _ WC); eauto. reflexivity.
    apply (param_type _ _ _ _ X). }
  intros id b o X. apply undef_temps in X. discriminate.
- match goal with X: bind_parameter_temps _ _ _ = _ |- _ => rename X into BP end.
  constructor; eauto.
  + intros b' b x _ I. eapply OLD. apply ptr_in_at; eauto.
  + intros x b o L _. destruct (in_dec peq x (var_names (fn_params f))) as [I | NI].
    * apply in_map_iff in I. destruct I as ([y ty] & E & I). simpl in E. subst y.
      apply In_nth_error in I. destruct I as (i & I). rewrite (bind_param _ _ _ _ _ _ _ BP ltac:(auto) I) in L.
      eapply co_args; eauto.
    * rewrite (bind_other _ _ _ _ _ BP NI) in L. apply undef_temps in L. discriminate.
Qed.

Variable assumed: ident -> bool.
Hypothesis OK: ok_except assumed tab p = true.
Hypothesis LIB: honest_except assumed tab p.
Hypothesis FILL: fills_ok fol tab p = true.
Hypothesis FLIB: fills_library fol tab p.

Lemma all_fill: forall N id fd x,
  In (id, Gfun fd) (prog_defs p) -> fol id = true -> tab id = Some x -> fills_for ge N fd x.
Proof.
  induction N as [ | N IH]; intros id fd [sg h] IN FO TB.
- intros P Nu k vargs m v m' j LJ KC R. replace j with O in R by lia. inv R.
- pose proof FILL as F. unfold fills_ok in F. rewrite forallb_forall in F. specialize (F _ IN). simpl in F.
  rewrite FO in F. simpl in F. unfold fill_definition in F. simpl in F. rewrite TB in F.
  destruct (is_library fd) eqn:LB; [exact (FLIB _ _ _ IN FO TB LB _) | ].
  destruct fd as [f | ef targs tres cc].
  + apply body_fills; auto. intros. eapply all_honest; eauto.
  + destruct ef; try discriminate LB; apply proj_sumbool_true in F; subst sg; [apply malloc_fills | apply free_fills].
Qed.

End TABLE.

(** ** The functions that programs call *)

(** They fill a variable. *)

Definition packing_sig (sg: fsig) : bool :=
  match sig_out sg with Some _ => negb (moving sg) | None => false end.

Definition followed (fol: ident -> bool) (sp: spec) (id: ident) : bool :=
  fol id && match sp!id with Some sg => packing_sig sg | None => false end.

Theorem fills_packs: forall sp helpers p fol assumed, let tab := with_helpers sp helpers in
  ok_except assumed tab p = true -> honest_except assumed tab p ->
  fills_ok fol tab p = true -> fills_library fol tab p -> packs (followed fol sp) sp p.
Proof.
  intros * OK LIB FI FL id sg b fd PK SP FS FP. unfold followed in PK. rewrite SP in PK.
  apply andb_true_iff in PK. destruct PK as [FO PS]. unfold packing_sig in PS.
  destruct (sig_out sg) eqn:SO; [ | discriminate]. apply negb_true_iff in PS.
  apply fills_enough; [exact PS | congruence | ]. intros N. eapply all_fill; eauto.
- apply (in_prog_defmap (program_of_program p)). apply Genv.find_def_symbol.
  exists b; split; auto. apply Genv.find_funct_ptr_iff; auto.
- unfold tab, with_helpers. rewrite SP. auto.
Qed.
