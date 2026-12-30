(** * Functions that return 0 if they have stored nothing

  A signature such as [claim fill(out b, untracked) -> owned] says that [fill] stores something new in [*b]. It cannot say that this depends on the result:

<<
    int fill(struct buf *b, int n) {              ok = fill(&b, n);
      b->data = malloc(n);                        if (ok) free(b.data);
      if (!b->data) return 0;
      ...
      return 1;
    }
>>

  So the check for leaks would say that the caller on the right does not release what [fill] has stored if [ok] is 0. This file finds the functions that leave a null
  pointer whenever they return 0. [Failed] writes it into the functions that call them.

  [enter_right] says that this is right, for each run of such a function. Nothing is assumed about the functions that they call. *)

From compcert Require Import Coqlib Maps Errors AST Integers Values Memory Memdata Globalenvs Events.
From compcert Require Import Smallstep Linking Ctypes Cop Clight.
From Verown Require Import Loose.
From Verown Require Import ClightMonitor Checker Provenance Frames Escape Runs Promises Reach Leaks Primitives Untouched.
From Verown Require Primitives.
Local Open Scope list_scope.

(** ** The check *)

(** What is known at a statement: the place holds a null pointer if [nul], and if one of the variables [zs] is 0. *)

Record known_place : Type := at_place { nul: bool; zs: list ident }.

Definition open : known_place := at_place false nil.

Definition has (x: ident) (l: list ident) : bool := existsb (Pos.eqb x) l.

Definition drop (x: ident) (l: list ident) : list ident := filter (fun y => negb (Pos.eqb x y)) l.

Definition both (a b: known_place) : known_place :=
  at_place (nul a && nul b) (filter (fun x => (nul a || has x (zs a)) && (nul b || has x (zs b))) (zs a ++ zs b)).

Definition join (o1 o2: option known_place) : option known_place :=
  match o1, o2 with
  | None, o | o, None => o
  | Some a, Some b => Some (both a b)
  end.

(** Casts that keep 0 and what is not 0. *)

Definition keeps_zero (t1 t2: type) : bool :=
  match t1, t2 with
  | Tint _ _ _, Tint (I32 | IBool) _ _ => true
  | (Tpointer _ _ | Tlong _ _), Tint IBool _ _ => true
  | Tpointer _ _, Tpointer _ _ => true
  | _, _ => false end.

(** Comparisons with 0. *)

Definition with_zero (a1 a2: expr) : bool :=
  is_null a2 && match typeof a1, typeof a2 with
                | Tpointer _ _, (Tpointer _ _ | Tint I32 Signed _) => true
                | Tint _ _ _, Tint I32 _ _ => true
                | _, _ => false end.

Definition is_test (ty: type) : bool := match ty with Tint _ _ _ | Tlong _ _ | Tpointer _ _ => true | _ => false end.

Section CHECK.

Variables (ce: composite_env) (defs: PTree.t (globdef (Ctypes.fundef function) type)).

Section BODY.

(** Whether the function that is given the structure as argument [n] leaves a null pointer at the offset [d] of it if it returns 0. *)

Variable enter: function -> nat -> Z -> bool.

Variable d0: Z.
Variable own: ident -> bool.
Variable res: ident.
Variable ret: type.

(** The offset of the place [a], if it is in the structure. *)

Fixpoint offset (a: expr) : option Z :=
  match a with
  | Ederef (Etempvar r _) _ => if Pos.eqb r res then Some 0 else None
  | Efield a i _ =>
      match offset a, typeof a with
      | Some d, Tstruct id _ =>
          match ce!id with
          | Some co => match field_offset ce i (co_members co) with OK (d', Full) => Some (d + d') | _ => None end
          | None => None end
      | _, _ => None end
  | _ => None
  end.

Definition is_it (a: expr) : bool :=
  is_pointer (typeof a) && match offset a with Some d => Z.eqb d d0 | None => false end.

(** If [a] is true or false, as [b] says, then the place holds a null pointer. *)

Fixpoint tells (st: known_place) (b: bool) (a: expr) : bool :=
  nul st || (negb b && is_it a) ||
  match a with
  | Econst_int n _ => eqb b (Int.eq n Int.zero)
  | Etempvar x _ => negb b && has x (zs st)
  | Eunop Onotbool a _ => is_test (typeof a) && tells st (negb b) a
  | Ebinop Oeq a1 a2 _ => with_zero a1 a2 && tells st (negb b) a1
  | Ebinop One a1 a2 _ => with_zero a1 a2 && tells st b a1
  | Ecast a ty => keeps_zero (typeof a) ty && tells st b a
  | _ => false
  end.

Definition suppose (st: known_place) (b: bool) (a: expr) : known_place :=
  if is_test (typeof a) && tells st b a then at_place true (zs st) else st.

(** Whether writing [n] bytes at the offset [d] leaves the place alone. *)

Definition apart (d n: Z) : bool := (n <=? (d0 - d) mod Ptrofs.modulus) && (8 <=? (d - d0) mod Ptrofs.modulus).

Definition stored (st: known_place) (a1 a2: expr) : known_place :=
  match offset a1 with
  | Some d =>
      if is_it a1 && (is_pointer (typeof a2) || is_null a2) then at_place (is_null a2) (match exact a2 with Some t => t :: nil | None => nil end)
      else if apart d (sizeof ce (typeof a1)) then st else open
  | None => match var_base a1 with Some (PVar y) => if own y then st else open | _ => open end
  end.

(** The argument that is in the structure, and its offset. *)

Definition inner (a: expr) : option Z :=
  match a with
  | Etempvar r _ => if Pos.eqb r res then Some 0 else None
  | Eaddrof q _ => offset q
  | _ => None end.

Definition is_malloc (a: expr) : bool :=
  match a with
  | Evar h (Tfunction _ _ _) => negb (own h) && match defs!h with Some (Gfun (External EF_malloc _ _ _)) => true | _ => false end
  | _ => false end.

Definition fails_there (a: expr) (al: list expr) : bool :=
  match a with
  | Evar h (Tfunction _ _ _) =>
      negb (own h) &&
      match defs!h with
      | Some (Gfun (Internal f)) =>
          existsb (fun x => match inner (snd x) with Some d => enter f (fst x) (d0 - d) | None => false end) (combine (seq O (length al)) al)
      | _ => false end
  | _ => false end.

Definition called (st: known_place) (o: option ident) (a: expr) (al: list expr) : known_place :=
  if is_malloc a then match o with Some x => at_place (nul st) (drop x (zs st)) | None => st end
  else if fails_there a al then at_place false (match o with Some x => x :: nil | None => nil end)
  else open.

Definition is_res (o: option ident) : bool := match o with Some x => Pos.eqb x res | None => false end.

(** [None]: the check fails. [Some None]: the end of the statement is not reached. What is known is forgotten in loops.
  In a [switch], [st0] is known where a case begins, unless the case before it goes on into this one. *)

Fixpoint check (st: known_place) (s: statement) {struct s} : option (option known_place) :=
  match s with
  | Sskip => Some (Some st)
  | Sassign a1 a2 => Some (Some (stored st a1 a2))
  | Sset x a => if Pos.eqb x res then None else Some (Some (at_place (nul st) ((if tells st false a then x :: nil else nil) ++ drop x (zs st))))
  | Scall o a al => if is_res o then None else Some (Some (called st o a al))
  | Sbuiltin o _ _ _ => if is_res o then None else Some (Some open)
  | Ssequence s1 s2 =>
      match check st s1 with
      | Some (Some st1) => check st1 s2
      | r => r end
  | Sifthenelse a s1 s2 =>
      match check (suppose st true a) s1, check (suppose st false a) s2 with
      | Some o1, Some o2 => Some (join o1 o2)
      | _, _ => None end
  | Sloop s1 s2 => match check open s1, check open s2 with Some _, Some _ => Some (Some open) | _, _ => None end
  | Sbreak | Scontinue => Some None
  | Sreturn (Some a) => if keeps_zero (typeof a) ret && tells st false a then Some None else None
  | Sswitch _ sl => if check_cases st st sl then Some (Some open) else None
  | _ => None
  end
with check_cases (st0 st: known_place) (sl: labeled_statements) {struct sl} : bool :=
  match sl with
  | LSnil => true
  | LScons _ s sl => match check st s with Some None => check_cases st0 st0 sl | Some (Some st1) => check_cases st0 (both st1 st0) sl | None => false end end.

End BODY.

Definition an_answer (ty: type) : bool := match ty with Tint (I32 | IBool) _ _ => true | _ => false end.

(** The first number says how deep the calls may go. *)

Fixpoint entering (j: nat) (f: function) (n: nat) (d: Z) : bool :=
  match j with
  | O => false
  | S j =>
      match nth_error (fn_params f) n with
      | Some (res, ty) =>
          is_pointer ty && an_answer (fn_return f)
          && match check (entering j) d (declared f) res (fn_return f) open (fn_body f) with Some None => true | _ => false end
      | None => false end
  end.

End CHECK.

(** ** It is right *)

Lemma drop_in: forall x y l, In y (drop x l) -> In y l /\ y <> x.
Proof. unfold drop. intros * I. apply filter_In in I. destruct I as [I N]. split; auto. intros ->. rewrite Pos.eqb_refl in N. discriminate. Qed.

Lemma has_in: forall x l, has x l = true -> In x l.
Proof. unfold has. intros * H. apply existsb_exists in H. destruct H as (y & I & E). apply Pos.eqb_eq in E. subst; auto. Qed.

Lemma null_ptr: Vnullptr = Vlong Int64.zero.
Proof. reflexivity. Qed.

Lemma zero_of_bool: forall b, zero_value (Val.of_bool b) = negb b.
Proof. destruct b; reflexivity. Qed.

Lemma cast_zero: forall v t1 t2 m w, keeps_zero t1 t2 = true -> sem_cast v t1 t2 m = Some w -> zero_value w = zero_value v.
Proof.
  intros * K C. destruct t1; try discriminate K; destruct t2 as [ | [] ? ? | | | | | | | ]; try discriminate K;
  unfold sem_cast in C; cbn in C; change Archi.ptr64 with true in C; cbn in C;
  destruct v; try discriminate C; try (inv C; cbn; auto; fail);
  try (destruct (Mem.weak_valid_pointer _ _ _) in C; inv C; reflexivity);
  inv C; cbn; auto; match goal with |- context [if ?c then _ else _] => destruct c; reflexivity end.
Qed.

Lemma bool_zero: forall v ty m b, is_test ty = true -> bool_val v ty m = Some b -> zero_value v = negb b.
Proof.
  intros * T B. destruct ty as [ | [] ? ? | | | | | | | ]; try discriminate T; unfold bool_val in B; cbn in B; try change Archi.ptr64 with true in B; cbn in B;
  destruct v; try discriminate B; try (inv B; cbn; rewrite negb_involutive; reflexivity);
  destruct (Mem.weak_valid_pointer _ _ _) in B; inv B; reflexivity.
Qed.

Lemma null_kinds: forall ge e le m a v, eval_expr ge e le m a v -> is_null a = true -> a_null v.
Proof. intros. eapply null_value; eauto. Qed.

Lemma equal_zero: forall ge t1 t2 v1 v2 m v, (forall a1 a2, typeof a1 = t1 -> typeof a2 = t2 -> is_null a2 = true -> with_zero a1 a2 = true) ->
  (exists a2, typeof a2 = t2 /\ is_null a2 = true) -> a_null v2 -> forall eq: bool,
  sem_binary_operation ge (if eq then Oeq else One) v1 t1 v2 t2 m = Some v
  \/ sem_binary_operation ge (if eq then Oeq else One) v1 t1 v2 t2 m = None /\ any_answer (if eq then Oeq else One) t1 t2 v1 v2 v ->
  zero_value v = if eq then negb (zero_value v1) else zero_value v1.
Proof.
  intros * W (a2 & T2 & N2) N eq H. specialize (W (Econst_int Int.zero t1) a2 eq_refl T2 N2).
  assert (P2: ~ a_pointer v2) by (destruct N as [-> | ->]; exact (fun x => x)).
  destruct H as [H | [_ (P & A & _)]].
  2: { destruct P as [P | P]; [ | contradiction]. destruct v1; try contradiction. destruct eq; destruct A as [-> | (-> & _ & X)]; try reflexivity; contradiction. }
  unfold with_zero in W. rewrite N2 in W. cbn [andb typeof] in W. rewrite T2 in W. clear N2 T2 a2 P2.
  destruct t1; try discriminate W; destruct t2 as [ | [] [] ? | | | | | | | ]; try discriminate W;
  destruct eq; destruct N as [-> | ->]; cbn -[Int.eq Int64.eq] in H; unfold sem_cmp, cmp_ptr, sem_binarith, sem_cast in H; cbn -[Int.eq Int64.eq] in H; change Archi.ptr64 with true in H; cbn -[Int.eq Int64.eq] in H;
  try (destruct i; destruct s; cbn -[Int.eq Int64.eq] in H); destruct v1; cbn -[Int.eq Int64.eq] in H; try discriminate H; try (destruct (_ || _) in H; inv H; reflexivity);
  change (Vptrofs (Ptrofs.of_ints Int.zero)) with (Vlong Int64.zero) in H; change (Vptrofs (Ptrofs.of_intu Int.zero)) with (Vlong Int64.zero) in H; change Archi.ptr64 with true in H;
  cbn -[Int.eq Int64.eq] in H; inv H; rewrite ?zero_of_bool, ?negb_involutive; reflexivity.
Qed.

Section RIGHT.

Variable p: program.

Local Notation ge := (globalenv p).
Local Notation ce := (prog_comp_env p).
Local Notation defs := (prog_defmap p).
Local Notation enter := (entering ce defs).

(** Blocks do not go away. *)

Definition mem_in (s: state) : mem := match s with State _ _ _ _ _ m | Callstate _ _ _ m | Returnstate _ _ m => m end.

Lemma valid_step: forall s t s' b, loose_step ge s t s' -> Mem.valid_block (mem_in s) b -> Mem.valid_block (mem_in s') b.
Proof.
  intros * ST V. inv_loose ST; simpl in *; auto; unfold Mem.valid_block in *;
  try (match goal with X: assign_loc _ _ _ _ _ _ _ _ |- _ => rewrite (proj2 (assign_perm _ _ _ _ _ _ _ _ X)); auto end; fail);
  try (match goal with X: external_call _ _ _ _ _ _ _ |- _ => apply external_call_nextblock in X; eapply Plt_Ple_trans; eauto end; fail);
  try (match goal with X: Mem.free_list _ _ = _ |- _ => exact (proj1 (free_list_effect _ _ _ X) _ V) end; fail);
  match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end;
  match goal with X: alloc_variables _ _ _ _ _ _ |- _ => destruct (alloc_vars _ _ _ _ _ _ X) as (A1 & _); apply A1; auto end.
Qed.

Lemma valid_runs: forall K n s s' b, runs ge K n s s' -> Mem.valid_block (mem_in s) b -> Mem.valid_block (mem_in s') b.
Proof. induction 1; intros V; eauto using valid_step. Qed.

(** *** One function *)

Section FUNCTION.

Variables (j: nat) (d0: Z) (f: function) (res: ident) (e: env) (b1: block) (oz: ptrofs) (K: cont).
Hypothesis NAMES: Reach.names f e.
Hypothesis VARS: forall y b ty, e!y = Some (b, ty) -> b <> b1.
Hypothesis KC: is_call_cont K.

Local Notation chk := (check ce defs (enter j) d0 (declared f) res (fn_return f)).
Local Notation spot := (Ptrofs.add oz (Ptrofs.repr d0)).

Definition is_nul (m: mem) : Prop := Mem.load Mptr m b1 (Ptrofs.unsigned spot) = Some Vnullptr.

Definition holds (st: known_place) (le: temp_env) (m: mem) : Prop :=
  (nul st = true -> is_nul m) /\ forall x v, In x (zs st) -> le!x = Some v -> zero_value v = true -> is_nul m.

Lemma holds_open: forall le m, holds open le m.
Proof. split; [discriminate | intros ? ? []]. Qed.

Lemma offset_right: forall le m a d, offset ce res a = Some d -> le!res = Some (Vptr b1 oz) -> forall b o bf, eval_lvalue ge e le m a b o bf ->
  b = b1 /\ o = Ptrofs.add oz (Ptrofs.repr d) /\ bf = Full.
Proof.
  induction a; intros d O R l0 o bf LV; try discriminate O; simpl in O.
- destruct a; try discriminate O. destruct (Pos.eqb i res) eqn:E; inv O. apply Pos.eqb_eq in E. subst i.
  inv LV. match goal with X: eval_expr _ _ _ _ (Etempvar _ _) _ |- _ => inv X end; [ | match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
  match goal with X: le!res = Some (Vptr l0 o) |- _ => rewrite R in X; inv X end. change (Ptrofs.repr 0) with Ptrofs.zero. rewrite Ptrofs.add_zero. auto.
- destruct (offset ce res a) as [d1 | ] eqn:O1; [ | discriminate O]. destruct (typeof a) eqn:T; try discriminate O.
  destruct (ce!i0) as [co | ] eqn:CO; [ | discriminate O]. destruct (field_offset ce i (co_members co)) as [[d2 [ | ]] | ] eqn:FO; inv O.
  assert (X: forall l1 o1, eval_expr ge e le m a (Vptr l1 o1) -> l1 = b1 /\ o1 = Ptrofs.add oz (Ptrofs.repr d1)).
  { intros * EV. inv EV; try discriminate O1; try discriminate T.
    match goal with Y: eval_lvalue _ _ _ _ _ _ _ _ |- _ => destruct (IHa _ eq_refl R _ _ _ Y) as (-> & -> & ->) end.
    match goal with Y: deref_loc _ _ _ _ _ _ |- _ => rewrite T in Y; inv Y; try discriminate; auto end. }
  inv LV; [ | congruence]. match goal with Y: eval_expr _ _ _ _ a _ |- _ => apply X in Y; destruct Y as [-> ->] end.
  split; auto. match goal with Y: typeof a = Tstruct ?i1 _, Z: (genv_cenv _)!?i1 = Some ?c |- _ => assert (c = co) by (rewrite T in Y; inv Y; change (genv_cenv ge) with ce in Z; congruence); subst c end.
  match goal with Y: field_offset _ i (co_members co) = OK (delta, bf) |- _ => pose proof (eq_trans (eq_sym FO) Y) as Q; inv Q end.
  split; auto. rewrite Ptrofs.add_assoc. f_equal. apply Ptrofs.eqm_samerepr. apply Ptrofs.eqm_add; apply Ptrofs.eqm_sym, Ptrofs.eqm_unsigned_repr.
Qed.

Lemma it_read: forall le m a v, is_it ce d0 res a = true -> le!res = Some (Vptr b1 oz) -> eval_expr ge e le m a v ->
  Mem.load Mptr m b1 (Ptrofs.unsigned spot) = Some v.
Proof.
  unfold is_it. intros * I R EV. apply andb_true_iff in I. destruct I as [PT I]. destruct (offset _ _ a) as [d | ] eqn:O; [ | discriminate]. apply Z.eqb_eq in I. subst d.
  assert (X: exists l o bf, eval_lvalue ge e le m a l o bf /\ deref_loc (typeof a) m l o bf v).
  { destruct a; try discriminate O; inv EV; eauto. simpl in O. discriminate O. }
  destruct X as (l & o & bf & LV & DL). destruct (offset_right _ _ _ _ O R _ _ _ LV) as (-> & -> & ->).
  destruct (typeof a); try discriminate PT. inv DL; try discriminate. match goal with X: access_mode _ = _ |- _ => inv X end.
  match goal with X: Mem.loadv _ _ _ = _ |- _ => exact (loadv_load _ _ _ _ _ X) end.
Qed.

Lemma load_zero: forall m b o v, Mem.load Mptr m b o = Some v -> zero_value v = true -> v = Vnullptr.
Proof.
  intros * L Z. apply Mem.load_type in L. destruct v; try discriminate Z; [contradiction L | ]. simpl in Z. apply Int64.same_if_eq in Z. subst; auto.
Qed.

Lemma tells_right: forall st le m, holds st le m -> le!res = Some (Vptr b1 oz) -> forall a b v, tells ce d0 res st b a = true -> eval_expr ge e le m a v ->
  zero_value v = negb b -> is_nul m.
Proof.
  intros * [H1 H2] R.
  assert (BASE: forall a b v, nul st || (negb b && is_it ce d0 res a) = true -> eval_expr ge e le m a v -> zero_value v = negb b -> is_nul m).
  { intros * T EV Z. apply orb_true_iff in T. destruct T as [T | T]; auto. apply andb_true_iff in T. destruct T as [B I]. rewrite B in Z.
    pose proof (it_read _ _ _ _ I R EV) as L. pose proof (load_zero _ _ _ _ L Z). subst v. exact L. }
  induction a; intros q v T EV Z; cbn [tells] in T; apply orb_true_iff in T; destruct T as [T | T]; try (eapply BASE; eauto; fail); try discriminate T.
- inv EV; [ | match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end]. simpl in Z. apply eqb_prop in T. subst q. destruct (Int.eq i Int.zero); discriminate Z.
- apply andb_true_iff in T. destruct T as [B T]. rewrite B in Z. apply has_in in T.
  inv EV; [ | match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end]. eauto.
- destruct u; try discriminate T. apply andb_true_iff in T. destruct T as [T0 T].
  inv EV; [ | match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
  match goal with X: sem_unary_operation _ _ _ _ = _ |- _ => simpl in X; unfold sem_notbool in X; destruct (bool_val v1 (typeof a) m) as [y | ] eqn:BV; inv X end.
  apply (bool_zero _ _ _ _ T0) in BV. rewrite zero_of_bool, negb_involutive in Z. eapply IHa; [exact T | eassumption | ]. rewrite BV, Z. auto.
- assert (OP: forall eq: bool, match (if eq then Oeq else One) with Oeq => with_zero a1 a2 && tells ce d0 res st (negb q) a1 | One => with_zero a1 a2 && tells ce d0 res st q a1 | _ => false end = true ->
     b = (if eq then Oeq else One) -> is_nul m).
  { intros eq T' ->. assert (W: with_zero a1 a2 = true) by (destruct eq; apply andb_true_iff in T'; tauto).
    assert (N2: is_null a2 = true) by (unfold with_zero in W; apply andb_true_iff in W; tauto).
    assert (X: exists v1 v2, eval_expr ge e le m a1 v1 /\ eval_expr ge e le m a2 v2 /\
       (sem_binary_operation ge (if eq then Oeq else One) v1 (typeof a1) v2 (typeof a2) m = Some v
        \/ sem_binary_operation ge (if eq then Oeq else One) v1 (typeof a1) v2 (typeof a2) m = None /\ any_answer (if eq then Oeq else One) (typeof a1) (typeof a2) v1 v2 v)).
    { inv EV; [ | match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end | ]; do 2 eexists; split; [eassumption | split; [eassumption | auto] | eassumption | split; [eassumption | auto]]. }
    destruct X as (v1 & v2 & E1 & E2 & X).
    apply equal_zero in X; [ | | eauto | eapply null_kinds; eauto].
    2: { intros a3 a4 T3 T4 N4. unfold with_zero in *. rewrite N2 in W. rewrite T3, T4, N4. exact W. }
    destruct eq; apply andb_true_iff in T'; destruct T' as [_ T'].
    - eapply IHa1; [exact T' | exact E1 | ]. rewrite X in Z. rewrite <- Z. rewrite negb_involutive. reflexivity.
    - eapply IHa1; [exact T' | exact E1 | ]. congruence. }
  destruct b; try discriminate T; [apply (OP true) | apply (OP false)]; auto.
- apply andb_true_iff in T. destruct T as [T0 T]. inv EV; [ | match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
  eapply IHa; [exact T | eassumption | ]. erewrite <- cast_zero; eauto.
Qed.

Lemma suppose_right: forall st le m a b v, holds st le m -> le!res = Some (Vptr b1 oz) -> eval_expr ge e le m a v -> bool_val v (typeof a) m = Some b ->
  holds (suppose ce d0 res st b a) le m.
Proof.
  intros * H R EV BV. unfold suppose. destruct (_ && _) eqn:T; auto. apply andb_true_iff in T. destruct T as [T0 T].
  assert (X: is_nul m) by (eapply tells_right; eauto; eapply bool_zero; eauto). split; auto.
Qed.

(** *** What changes memory *)

Lemma holds_kept: forall st le m m', holds st le m -> (is_nul m -> is_nul m') -> holds st le m'.
Proof. intros * [H1 H2] KP. split; eauto. Qed.

Lemma assign_elsewhere: forall ty m b o bf v m', assign_loc ge ty m b o bf v m' -> b <> b1 -> is_nul m -> is_nul m'.
Proof.
  unfold is_nul. intros * A N L. rewrite <- L. inv A.
- match goal with X: Mem.storev _ _ _ _ = _ |- _ => apply storev_store in X; eapply Mem.load_store_other; [exact X | auto] end.
- match goal with X: Mem.storebytes _ _ _ _ = _ |- _ => eapply Mem.load_storebytes_other; [exact X | auto] end.
- match goal with X: store_bitfield _ _ _ _ _ _ _ _ _ _ |- _ => inv X end.
  match goal with X: Mem.storev _ _ _ _ = _ |- _ => apply storev_store in X; eapply Mem.load_store_other; [exact X | auto] end.
Qed.

(** Two places in the structure that are apart, wherever the structure is. *)

Lemma apart_right: forall d n, 0 <= n -> apart d0 d n = true ->
  Ptrofs.unsigned (Ptrofs.add oz (Ptrofs.repr d)) + n <= Ptrofs.unsigned spot \/ Ptrofs.unsigned spot + size_chunk Mptr <= Ptrofs.unsigned (Ptrofs.add oz (Ptrofs.repr d)).
Proof.
  unfold apart. intros * N A. apply andb_true_iff in A. rewrite !Z.leb_le in A. destruct A as [A1 A2]. change (size_chunk Mptr) with 8.
  assert (E: forall x, Ptrofs.unsigned (Ptrofs.add oz (Ptrofs.repr x)) = (Ptrofs.unsigned oz + x) mod Ptrofs.modulus).
  { intros. rewrite Ptrofs.add_unsigned, Ptrofs.unsigned_repr_eq, Ptrofs.unsigned_repr_eq. apply Zplus_mod_idemp_r. }
  rewrite !E. pose proof Ptrofs.modulus_pos as M.
  set (A := (Ptrofs.unsigned oz + d) mod Ptrofs.modulus). set (B := (Ptrofs.unsigned oz + d0) mod Ptrofs.modulus).
  assert (RA: 0 <= A < Ptrofs.modulus) by (apply Z.mod_pos_bound; lia). assert (RB: 0 <= B < Ptrofs.modulus) by (apply Z.mod_pos_bound; lia).
  assert (D1: (B - A) mod Ptrofs.modulus = (d0 - d) mod Ptrofs.modulus) by (unfold A, B; rewrite <- Zminus_mod; f_equal; lia).
  assert (D2: (A - B) mod Ptrofs.modulus = (d - d0) mod Ptrofs.modulus) by (unfold A, B; rewrite <- Zminus_mod; f_equal; lia).
  destruct (zle A B); [left; rewrite Z.mod_small in D1 by lia; lia | right; rewrite Z.mod_small in D2 by lia; lia].
Qed.

Lemma stored_right: forall st le m a1 a2 loc ofs bf v2 v m', holds st le m -> le!res = Some (Vptr b1 oz) ->
  eval_lvalue ge e le m a1 loc ofs bf -> eval_expr ge e le m a2 v2 -> sem_cast v2 (typeof a2) (typeof a1) m = Some v ->
  assign_loc ge (typeof a1) m loc ofs bf v m' -> holds (stored ce d0 (declared f) res st a1 a2) le m'.
Proof.
  intros * H R LV EV SC AS. unfold stored. destruct (offset ce res a1) as [d | ] eqn:O.
- destruct (offset_right _ _ _ _ O R _ _ _ LV) as (-> & -> & ->).
  destruct (_ && _) eqn:I.
  + apply andb_true_iff in I. destruct I as [I PT2]. unfold is_it in I. rewrite O in I. apply andb_true_iff in I. destruct I as [PT I]. apply Z.eqb_eq in I. subst d.
    assert (X: zero_value v2 = true -> is_nul m').
    { intros Z. destruct (typeof a1) as [ | | | | t1 a0 | | | | ]; try discriminate PT.
      assert (v = Vnullptr).
      { apply orb_true_iff in PT2. destruct PT2 as [PT2 | PT2].
        - destruct (typeof a2); try discriminate PT2. unfold sem_cast in SC. cbn in SC. destruct v2; try discriminate Z; cbn in SC; change Archi.ptr64 with true in SC; inv SC. simpl in Z. apply Int64.same_if_eq in Z. subst. reflexivity.
        - pose proof (null_kinds _ _ _ _ _ _ EV PT2) as N. unfold sem_cast in SC.
          destruct N as [-> | ->]; destruct (typeof a2) as [ | ? [] ? | [] ? | [] ? | | | | | ]; cbn in SC; change Archi.ptr64 with true in SC; cbn in SC; try discriminate SC; inv SC; reflexivity. }
      subst v. inv AS; try discriminate. match goal with X: access_mode _ = _ |- _ => inv X end.
      match goal with X: Mem.storev _ _ _ _ = _ |- _ => apply storev_store in X; unfold is_nul; rewrite (Mem.load_store_same _ _ _ _ _ _ X) end. reflexivity. }
    split; cbn [nul zs].
    * intros N. apply X, zero_value_right. eapply null_kinds; eauto.
    * intros x w I L Z. destruct (exact a2) as [t | ] eqn:EX; [ | contradiction]. destruct I as [<- | []].
      apply X. clear X. revert v2 EV SC. assert (Y: forall a v2, exact a = Some t -> eval_expr ge e le m a v2 -> zero_value v2 = true).
      { induction a; intros v2 EX1 EV1; try discriminate EX1.
        - inv EX1. inv EV1; [congruence | match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
        - simpl in EX1. destruct t0; try discriminate EX1. inv EV1; [ | match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
          match goal with X: eval_expr _ _ _ _ a _ |- _ => pose proof (IHa _ EX1 X) as Z1 end.
          match goal with X: sem_cast ?v0 ?ty _ _ = Some v2 |- _ => clear - X Z1; unfold sem_cast in X; destruct ty as [ | [] [] ? | [] ? | [] ? | | | | | ]; cbn in X; change Archi.ptr64 with true in X; cbn in X;
            destruct v0; try discriminate X; try discriminate Z1; inv X; cbn in *; auto; apply Int.same_if_eq in Z1; subst; reflexivity end. }
      intros v2 EV _. eapply Y; eauto.
  + destruct (apart _ _ _) eqn:AP; [ | apply holds_open]. eapply holds_kept; [exact H | ]. unfold is_nul. intros L.
    erewrite assign_beside; [exact L | exact AS | ]. apply apart_right; [ | exact AP]. pose proof (sizeof_pos ge (typeof a1)). lia.
- destruct (var_base a1) as [[ | y] | ] eqn:VB; try apply holds_open. destruct (declared f y) eqn:DY; [ | apply holds_open].
  apply NAMES in DY. eapply holds_kept; [exact H | ]. eapply assign_elsewhere; [exact AS | ].
  destruct (base_block p _ _ _ _ _ VB DY _ _ _ LV) as (ty & Y). eapply VARS; eauto.
Qed.

(** *** What comes next *)

Definition weaker (o o': option known_place) : Prop :=
  match o, o' with
  | None, _ => True
  | Some a, Some b => forall le m, holds a le m -> holds b le m
  | _, _ => False end.

Lemma weaker_same: forall o, weaker o o.
Proof. destruct o; simpl; auto. Qed.

Lemma weaker_trans: forall o1 o2 o3, weaker o1 o2 -> weaker o2 o3 -> weaker o1 o3.
Proof. destruct o1, o2, o3; simpl; intros; try contradiction; auto. Qed.

Lemma join_holds: forall a b le m, holds a le m \/ holds b le m ->
  holds (both a b) le m.
Proof.
  intros * H. unfold both. split; cbn [nul zs].
- intros N. apply andb_true_iff in N. destruct N. destruct H as [[H _] | [H _]]; auto.
- intros x v I L Z. apply filter_In in I. destruct I as [_ I]. apply andb_true_iff in I. rewrite !orb_true_iff in I. destruct I as [IA IB].
  destruct H as [[H1 H2] | [H1 H2]]; [destruct IA as [I | I] | destruct IB as [I | I]]; auto; apply has_in in I; eauto.
Qed.

Lemma weaker_l: forall o1 o2, weaker o1 (join o1 o2).
Proof. destruct o1, o2; simpl; auto. intros. apply join_holds; auto. Qed.

Lemma weaker_r: forall o1 o2, weaker o2 (join o1 o2).
Proof. destruct o1, o2; simpl; auto. intros. apply join_holds; auto. Qed.

Inductive fits : option known_place -> cont -> Prop :=
  | fits_end: fits None K
  | fits_seq: forall st s k o o', chk st s = Some o -> weaker o o' -> fits o' k -> fits (Some st) (Kseq s k)
  | fits_dead: forall s k o, fits o k -> fits None (Kseq s k)
  | fits_loop1: forall o o' s1 s2 k, chk open s1 <> None -> chk open s2 <> None -> weaker (Some open) o' -> fits o' k -> fits o (Kloop1 s1 s2 k)
  | fits_loop2: forall o o' s1 s2 k, chk open s1 <> None -> chk open s2 <> None -> weaker (Some open) o' -> fits o' k -> fits o (Kloop2 s1 s2 k)
  | fits_switch: forall o o' k, weaker (Some open) o' -> fits o' k -> fits o (Kswitch k)
  | fits_cases: forall o o' st0 st sl k, check_cases ce defs (enter j) d0 (declared f) res (fn_return f) st0 st sl = true -> weaker o (Some st) -> weaker (Some open) o' -> fits o' k ->
      fits o (Kseq (seq_of_labeled_statement sl) (Kswitch k)).

Lemma fits_over: forall o k, fits o k -> over K k.
Proof. induction 1; repeat constructor; auto. Qed.

Lemma fits_call_cont: forall o k, fits o k -> call_cont k = K.
Proof. induction 1; simpl; auto. destruct K; try contradiction; reflexivity. Qed.

Inductive at_body : state -> Prop :=
  | at_stmt: forall st s o o' k le m, holds st le m -> chk st s = Some o -> weaker o o' -> fits o' k -> at_body (State f s k e le m)
  | at_cases: forall st0 st sl o' k le m, holds st le m -> check_cases ce defs (enter j) d0 (declared f) res (fn_return f) st0 st sl = true -> weaker (Some open) o' -> fits o' k ->
      at_body (State f (seq_of_labeled_statement sl) (Kswitch k) e le m).

Lemma chosen_cases: forall n st0 sl st, check_cases ce defs (enter j) d0 (declared f) res (fn_return f) st0 st sl = true ->
  forall le m, holds st0 le m -> holds st le m -> exists st1, check_cases ce defs (enter j) d0 (declared f) res (fn_return f) st0 st1 (select_switch n sl) = true /\ holds st1 le m.
Proof.
  intros n st0 sl st C le m H0 H. unfold select_switch.
  assert (NEXT: forall c s l st1, check_cases ce defs (enter j) d0 (declared f) res (fn_return f) st0 st1 (LScons c s l) = true ->
    exists st2, check_cases ce defs (enter j) d0 (declared f) res (fn_return f) st0 st2 l = true /\ holds st2 le m).
  { intros * X. cbn in X. match type of X with match ?x with _ => _ end = _ => destruct x as [[ | ] | ]; [ | | discriminate X] end; eauto using join_holds. }
  destruct (select_switch_case n sl) as [sl' | ] eqn:SC.
- revert st C H SC. induction sl as [ | c s sl IH]; intros st C H SC; [discriminate SC | ]. cbn in SC. destruct (NEXT _ _ _ _ C) as (st2 & C2 & H2).
  destruct c; [destruct (zeq _ _); [inv SC; eauto | ] | ]; eapply IH; eauto.
- clear SC. revert st C H. induction sl as [ | c s sl IH]; intros st C H; [eauto | ]. destruct (NEXT _ _ _ _ C) as (st2 & C2 & H2). cbn. destruct c; [eapply IH; eauto | eauto].
Qed.

(** What the call returns, and what it leaves. *)

Definition outcome (v: val) (m: mem) : Prop := (exists n, v = Vint n) /\ (zero_value v = true -> is_nul m).

Lemma cast_answer: forall v t1 t2 m w, keeps_zero t1 t2 = true -> an_answer t2 = true -> sem_cast v t1 t2 m = Some w -> exists n, w = Vint n.
Proof.
  intros * K0 A C. destruct t1; try discriminate K0; destruct t2 as [ | [] ? ? | | | | | | | ]; try discriminate K0; try discriminate A;
  unfold sem_cast in C; cbn in C; change Archi.ptr64 with true in C; cbn in C;
  destruct v; try discriminate C; try (destruct (Mem.weak_valid_pointer _ _ _) in C); inv C; eauto;
  (destruct (intsize_eq IBool IBool); [cbn; unfold Vone; eauto | congruence]).
Qed.

(** A step that is not a call. *)

Ltac fin F := inv F; try (match goal with X: K = _ |- _ => exfalso; pose proof KC as KK; rewrite X in KK; exact KK end).

Lemma loop_open: forall s1 s2, chk open s1 <> None -> chk open s2 <> None -> chk open (Sloop s1 s2) = Some (Some open).
Proof.
  intros * H1 H2. cbn [check]. match goal with |- match ?c with _ => _ end = _ => destruct c eqn:C1; [ | congruence] end.
  match goal with |- match ?c with _ => _ end = _ => destruct c eqn:C2; [reflexivity | congruence] end.
Qed.

Ltac ran s C := match goal with X: ?c <> None |- _ => match c with check _ _ _ _ _ _ _ _ s => destruct c eqn:C; [ | contradiction] end end.
Ltac seen H C := match type of H with match ?c with _ => _ end = _ => destruct c eqn:C; [ | discriminate H] end.

Lemma body_step: forall s t s', at_body s -> (forall le m, match s with State _ _ _ _ le0 m0 => le0 = le -> m0 = m -> le!res = Some (Vptr b1 oz) | _ => True end) ->
  an_answer (fn_return f) = true -> calling s = false -> loose_step ge s t s' ->
  (at_body s' /\ exists g st k e' le m, s' = State g st k e' le m /\ le!res = Some (Vptr b1 oz)) \/ exists v m, s' = Returnstate v K m /\ outcome v m.
Proof.
  intros s t s' AT RES AN NC ST. inv AT.
2: { (* the next statements of a [switch] *)
  specialize (RES le m eq_refl eq_refl). left. destruct sl as [ | c s sl]; simpl in ST.
  - inv_loose ST; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end); try contradiction.
    split; [eapply at_stmt with (st := open); [apply holds_open | reflexivity | eassumption | assumption] | do 6 eexists; split; [reflexivity | exact RES]].
  - inv_loose ST; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end). split; [ | do 6 eexists; split; [reflexivity | exact RES]].
    match goal with X: check_cases _ _ _ _ _ _ _ _ _ _ = true |- _ => cbn in X; match type of X with match ?x with _ => _ end = _ => destruct x as [[st2 | ] | ] eqn:C1; [ | | discriminate X] end end.
    + eapply at_stmt; [eassumption | exact C1 | apply weaker_same | eapply fits_cases with (st := both st2 st0); [eassumption | intros le1 m1 X; apply join_holds; left; exact X | eassumption | eassumption]].
    + eapply at_stmt; [eassumption | exact C1 | apply weaker_same | apply fits_dead with (o := None); eapply fits_switch; eauto]. }
  match goal with X: holds _ _ _ |- _ => rename X into H end. match goal with X: check _ _ _ _ _ _ _ _ _ = _ |- _ => rename X into C end.
  match goal with X: weaker _ _ |- _ => rename X into W end. match goal with X: fits _ _ |- _ => rename X into F end.
  specialize (RES le m eq_refl eq_refl).
  assert (GO: forall st1 o1 s1 k1 le1 m1, holds st1 le1 m1 -> chk st1 s1 = Some o1 -> (exists o2, weaker o1 o2 /\ fits o2 k1) -> le1!res = Some (Vptr b1 oz) ->
    (at_body (State f s1 k1 e le1 m1) /\ exists g st k e' le m, State f s1 k1 e le1 m1 = State g st k e' le m /\ le!res = Some (Vptr b1 oz)) \/ exists v m, State f s1 k1 e le1 m1 = Returnstate v K m /\ outcome v m).
  { intros * H1 C1 (o2 & W1 & F1) R1. left. split; [eapply at_stmt; eauto | do 6 eexists; split; [reflexivity | exact R1]]. }
  destruct s0; try discriminate NC.
- (* skip *)
  simpl in C. inv C. inv_loose ST; try (match goal with X: _ \/ _ |- _ => destruct X; try discriminate end).
  + fin F.
    * eapply GO; [apply W; exact H | eassumption | eauto | exact RES].
    * contradiction W.
    * left. split; [match goal with Y: weaker ?o1 (Some _), Z: weaker (Some st) ?o1 |- _ => eapply at_cases; [exact (weaker_trans _ _ _ Z Y _ _ H) | eassumption | eassumption | assumption] end | do 6 eexists; split; [reflexivity | exact RES]].
  + fin F. ran s2 C2.
    eapply GO; [apply holds_open | exact C2 | eexists; split; [apply weaker_same | eapply fits_loop2; eauto] | exact RES].
    rewrite C2. discriminate.
  + fin F. eapply GO; [apply holds_open | apply loop_open; assumption | eexists; split; [eassumption | eassumption] | exact RES].
  + exfalso. fin F; try contradiction. 
  + fin F. eapply GO; [apply holds_open | reflexivity | eauto | exact RES].
- (* assign *)
  apply assign_step in ST. destruct ST as (l1 & ofs & bf & v2 & v & m1 & LV & EV & SC & AS & ->). simpl in C. inv C.
  eapply GO; [eapply stored_right; eauto | reflexivity | eauto | exact RES].
- (* set *)
  simpl in C. destruct (Pos.eqb i res) eqn:NE; inv C. apply Pos.eqb_neq in NE.
  inv_loose ST; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end).
  eapply GO; [ | reflexivity | eauto | rewrite PTree.gso; auto]. destruct H as [H1 H2]. split; auto. cbn [zs]. intros x w I L Z.
  apply in_app_or in I. destruct I as [I | I].
  + destruct (tells _ _ _ _ _ _) eqn:T; [ | contradiction]. destruct I as [<- | []]. rewrite PTree.gss in L. inv L.
    eapply tells_right; [split; [exact H1 | exact H2] | exact RES | exact T | eassumption | exact Z].
  + apply drop_in in I. destruct I. rewrite PTree.gso in L by auto. eauto.
- (* builtin *)
  simpl in C. destruct (is_res _ o0) eqn:NE; inv C. inv_loose ST; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end).
  eapply GO; [apply holds_open | reflexivity | eauto | ]. destruct o0; simpl in *; auto. apply Pos.eqb_neq in NE. rewrite PTree.gso; auto.
- (* sequence *)
  cbn [check] in C. inv_loose ST; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end).
  seen C C1. destruct o0 as [st1 | ].
  + eapply GO; [exact H | exact C1 | eexists; split; [apply weaker_same | eapply fits_seq; eauto] | exact RES].
  + eapply GO; [exact H | exact C1 | eexists; split; [apply weaker_same | eapply fits_dead; eauto] | exact RES].
- (* condition *)
  cbn [check] in C. seen C C1. seen C C2. inv C.
  inv_loose ST; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end).
  match goal with X: bool_val _ _ _ = Some ?b |- _ => destruct b end.
  + eapply GO; [eapply suppose_right; eauto | exact C1 | eexists; split; [eapply weaker_trans; [apply weaker_l | exact W] | exact F] | exact RES].
  + eapply GO; [eapply suppose_right; eauto | exact C2 | eexists; split; [eapply weaker_trans; [apply weaker_r | exact W] | exact F] | exact RES].
- (* loop *)
  cbn [check] in C. seen C C1. seen C C2. inv C.
  inv_loose ST; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end).
  eapply GO; [apply holds_open | exact C1 | eexists; split; [apply weaker_same | eapply fits_loop1; eauto; congruence] | exact RES].
- (* break *)
  simpl in C. inv C. inv_loose ST; try (match goal with X: _ \/ _ |- _ => destruct X; try discriminate end); fin F;
  first [ eapply GO; [exact H | reflexivity | eexists; split; [ | eassumption]; exact Logic.I | exact RES]
        | eapply GO; [exact H | reflexivity | exists None; split; [exact Logic.I | eapply fits_switch; eauto] | exact RES]
        | eapply GO; [apply holds_open | reflexivity | eauto | exact RES] ].
- (* continue *)
  simpl in C. inv C. inv_loose ST; try (match goal with X: _ \/ _ |- _ => destruct X; try discriminate end); fin F;
  first [ eapply GO; [exact H | reflexivity | eexists; split; [ | eassumption]; exact Logic.I | exact RES]
        | eapply GO; [exact H | reflexivity | exists None; split; [exact Logic.I | eapply fits_switch; eauto] | exact RES]
        | ran s2 C2; eapply GO; [apply holds_open | exact C2 | eexists; split; [apply weaker_same | eapply fits_loop2; eauto; congruence] | exact RES] ].
- (* return *)
  simpl in C. destruct o0 as [a | ]; [ | discriminate C]. destruct (_ && _) eqn:G; inv C. apply andb_true_iff in G. destruct G as [G1 G2].
  inv_loose ST; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end).
  right. rewrite (fits_call_cont _ _ F). do 2 eexists. split; [reflexivity | ].
  match goal with X: sem_cast _ _ _ _ = Some _ |- _ => rename X into SC end. split; [eapply cast_answer; eauto | ].
  rewrite (cast_zero _ _ _ _ _ G1 SC). intros Z.
  assert (N: is_nul m) by (eapply tells_right; eauto). unfold is_nul in *.
  match goal with X: Mem.free_list _ _ = _ |- _ => destruct (free_vars _ _ _ X) as (_ & _ & SM) end.
  eapply same_load; [ | | exact N].
  + apply SM with (B := only b1). intros b lo hi I. unfold blocks_of_env, block_of_binding in I. apply in_map_iff in I. destruct I as ([y [b2 ty]] & E & I). inv E.
    apply PTree.elements_complete in I. apply only_other. eapply VARS; eauto.
  + apply only_self.
- (* switch *)
  cbn [check] in C. match type of C with (if ?c then _ else _) = _ => destruct c eqn:CS end; inv C. inv_loose ST; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end).
  match goal with |- context [select_switch ?n0 l] => destruct (chosen_cases n0 _ _ _ CS _ _ H H) as (st1 & CS1 & HS1) end.
  left. split; [eapply at_cases; [exact HS1 | exact CS1 | exact W | exact F] | do 6 eexists; split; [reflexivity | exact RES]].
- discriminate C.
- discriminate C.
Qed.

End FUNCTION.

(** *** A whole call *)

Lemma param_type: forall (l: list (ident * type)) n x ty, nth_error l n = Some (x, ty) -> nth_error (type_of_params l) n = Some ty.
Proof. induction l as [ | [y q] l1]; intros [ | n] * NP; simpl in *; try discriminate; [congruence | eauto]. Qed.

Lemma bound_there: forall l args le0 le n x ty w, list_norepet (var_names l) -> bind_parameter_temps l args le0 = Some le ->
  nth_error l n = Some (x, ty) -> nth_error args n = Some w -> le!x = Some w.
Proof.
  induction l as [ | [y t1] l]; intros * NR BP NP NA; [destruct n; discriminate | ].
  destruct args as [ | w1 args]; [destruct n; discriminate | ]. simpl in BP. simpl in NR. inv NR.
  destruct n; simpl in NP, NA; [ | eapply IHl; eauto]. inv NP. inv NA.
  rewrite (bind_values_other (fun _ _ => True) _ _ _ _ _ BP) by auto. apply PTree.gss.
Qed.

Lemma numbered: forall (A: Type) n (a: A) l i, In (n, a) (combine (seq i (length l)) l) -> (i <= n)%nat /\ nth_error l (n - i) = Some a.
Proof.
  induction l as [ | x l IL]; intros i I; [contradiction | ]. destruct I as [I | I]; [inv I; rewrite Nat.sub_diag; auto | ].
  apply IL in I. destruct I as [I1 I2]. split; [lia | ]. replace (n - i)%nat with (S (n - S i)) by lia. exact I2.
Qed.

(** The place [d] bytes after [oz]. *)

Definition left_null (d: Z) (b1: block) (oz: ptrofs) (v: val) (m: mem) : Prop :=
  (exists n, v = Vint n) /\ (zero_value v = true -> Mem.load Mptr m b1 (Ptrofs.unsigned (Ptrofs.add oz (Ptrofs.repr d))) = Some Vnullptr).

Definition right_upto (n0: nat) : Prop := forall n1, (n1 < n0)%nat -> forall j f n d args m v m' K b1 oz,
  enter j f n d = true -> is_call_cont K -> nth_error args n = Some (Vptr b1 oz) -> Mem.valid_block m b1 ->
  runs ge K n1 (Callstate (Internal f) args K m) (Returnstate v K m') -> left_null d b1 oz v m'.

Lemma body_right: forall n0, right_upto n0 -> forall n1, (n1 < n0)%nat -> forall j d0 f res e b1 oz K, Reach.names f e -> (forall y b ty, e!y = Some (b, ty) -> b <> b1) ->
  is_call_cont K -> an_answer (fn_return f) = true -> forall s v m', runs ge K n1 s (Returnstate v K m') -> at_body j d0 f res e b1 oz K s ->
  Mem.valid_block (mem_in s) b1 -> (forall le m, match s with State _ _ _ _ le0 m0 => le0 = le -> m0 = m -> le!res = Some (Vptr b1 oz) | _ => True end) ->
  left_null d0 b1 oz v m'.
Proof.
  intros n0 IH. induction n1 as [n1 IN] using lt_wf_ind. intros LT * NAMES VARS KC AN * R AT V RES.
  inversion R as [ | n2 ? t s2 ? NR ST R2]; subst; [inv AT | ].
  destruct (calling s) eqn:CA.
2: { destruct (body_step _ _ _ _ _ _ _ _ NAMES VARS KC _ _ _ AT RES AN CA ST) as [[AT2 (g & st & k & e' & le & m & -> & RES2)] | (v1 & m1 & -> & O)].
  - eapply (IN n2 ltac:(lia) ltac:(lia)); [exact NAMES | exact VARS | exact KC | exact AN | exact R2 | exact AT2 | eapply valid_step; eauto | ].
    intros ? ? <- _. exact RES2.
  - apply runs_returned in R2. inv R2. exact O. }
  destruct s as [f1 s k e1 le m | | ]; try discriminate. destruct s; try discriminate. pose proof (RES le m eq_refl eq_refl) as RS. simpl in V.
  assert (AB: exists st o1 o2, holds d0 b1 oz st le m /\ check ce defs (enter j) d0 (declared f) res (fn_return f) st (Scall o e0 l) = Some o1 /\ weaker d0 b1 oz o1 o2 /\ fits j d0 f res b1 oz K o2 k
    /\ f1 = f /\ e1 = e).
  { inv AT; [do 3 eexists; eauto 10 | ]. exfalso. destruct sl; discriminate. }
  destruct AB as (st & o1 & o2 & H & C & W & F & -> & ->). clear AT. simpl in C. destruct (is_res res o) eqn:NE; inv C.
  assert (NE2: forall v0, (set_opttemp o v0 le)!res = Some (Vptr b1 oz)).
  { intros. destruct o; simpl in *; auto. apply Pos.eqb_neq in NE. rewrite PTree.gso; auto. }
  destruct (call_step _ _ _ _ _ _ _ _ _ _ _ ST) as (vf & fd & tys & rs & cc & tl & args & _ & EV & FF & TF & CV & EL & ->).
  destruct (runs_split ge _ _ _ _ _ R2 o f e le k (fits_over _ _ _ _ _ _ _ _ _ F) (over_same _)) as (na & nb & v1 & m1 & RA & RB & NN).
  destruct (runs_return ge _ _ _ _ _ _ _ _ _ _ _ RB (fits_over _ _ _ _ _ _ _ _ _ F)) as (nc & -> & RC).
  assert (V1: Mem.valid_block m1 b1) by (exact (valid_runs _ _ _ _ _ RA V)).
  assert (NEXT: holds d0 b1 oz (called ce defs (enter j) d0 (declared f) res st o e0 l) (set_opttemp o v1 le) m1).
  { unfold called.
    assert (FD: forall h t1 t2 t3 d1, e0 = Evar h (Tfunction t1 t2 t3) -> declared f h = false -> defs!h = Some (Gfun d1) -> fd = d1).
    { intros * -> DH D. inv EV. match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end.
      { exfalso. assert (declared f h = true) by (apply NAMES; congruence). congruence. }
      match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end; try discriminate.
      match goal with X: Genv.find_symbol _ _ = Some ?l |- _ => pose proof (defined _ _ _ _ D X) as D1 end. simpl in FF.
      destruct (Ptrofs.eq_dec _ _); [ | discriminate].
      match type of D1 with Genv.find_funct_ptr _ ?l = _ => change (Genv.find_funct_ptr (globalenv p) l = Some fd) in FF end. congruence. }
    destruct (is_malloc _ _ e0) eqn:IM.
    - (* malloc *)
      unfold is_malloc in IM. destruct e0; try discriminate IM. destruct t0; try discriminate IM. apply andb_true_iff in IM. destruct IM as [DH IM]. apply negb_true_iff in DH.
      destruct (defs!i) as [[[ | [] t1 t2 t3] | ] | ] eqn:D; try discriminate IM. specialize (FD _ _ _ _ _ eq_refl DH D). subst fd.
      apply runs_run_to, Primitives.external_run in RA. destruct RA as (tr & X). simpl in X.
      assert (KP: is_nul d0 b1 oz m -> is_nul d0 b1 oz m1).
      { unfold is_nul. intros L. inv X. match goal with Y: Mem.alloc _ _ _ = _ |- _ => rename Y into AL end. match goal with Y: Mem.store _ _ _ _ _ = Some _ |- _ => rename Y into STO end.
        rewrite (Mem.load_store_other _ _ _ _ _ _ STO); [rewrite (Mem.load_alloc_unchanged _ _ _ _ _ AL); assumption | ]. left. intros <-. exact (Mem.fresh_block_alloc _ _ _ _ _ AL V). }
      assert (H': holds d0 b1 oz st le m1) by (eapply holds_kept; eauto). destruct H' as [H1 H2].
      destruct o as [x | ]; [ | split; auto]. split; cbn [nul zs]; auto. intros y w I L Z. apply drop_in in I. destruct I. simpl in L. rewrite PTree.gso in L by auto. eauto.
    - destruct (fails_there _ _ _ _ _ _ e0 l) eqn:FT; [ | apply holds_open].
      unfold fails_there in FT. destruct e0; try discriminate FT. destruct t0; try discriminate FT. apply andb_true_iff in FT. destruct FT as [DH FT]. apply negb_true_iff in DH.
      destruct (defs!i) as [[[h | ] | ] | ] eqn:D; try discriminate FT. specialize (FD _ _ _ _ _ eq_refl DH D). subst fd.
      apply existsb_exists in FT. destruct FT as ([n a] & IA & FT). cbn [fst snd] in FT. destruct (inner ce res a) as [d | ] eqn:IR; [ | discriminate FT].
      apply converted_inside in CV. subst tl.
      assert (NL: nth_error l n = Some a).
      { apply numbered in IA. destruct IA as [_ Y]. rewrite Nat.sub_0_r in Y. exact Y. }
      assert (PP: exists x pt, nth_error (fn_params h) n = Some (x, pt) /\ is_pointer pt = true).
      { destruct j; [discriminate FT | ]. simpl in FT. destruct (nth_error (fn_params h) n) as [[x pt] | ]; [ | discriminate].
        apply andb_true_iff in FT. destruct FT as [FT _]. apply andb_true_iff in FT. exists x, pt. tauto. }
      destruct PP as (x & pt & NP & PT). simpl in TF. unfold type_of_function in TF. inv TF.
      destruct (arg_there _ _ _ _ _ _ _ EL _ _ _ NL (param_type _ _ _ _ NP)) as (v0 & w & EA & SC & NW).
      assert (VA: v0 = Vptr b1 (Ptrofs.add oz (Ptrofs.repr d))).
      { destruct a; try discriminate IR; simpl in IR.
        - destruct (Pos.eqb _ _) eqn:E; inv IR. apply Pos.eqb_eq in E. subst. inv EA; [ | match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
          change (Ptrofs.repr 0) with Ptrofs.zero. rewrite Ptrofs.add_zero. congruence.
        - inv EA; [ | match goal with X: eval_lvalue _ _ _ _ (Eaddrof _ _) _ _ _ |- _ => inv X end].
          match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => eapply offset_right in X; eauto; destruct X as (-> & -> & _) end. reflexivity. }
      subst v0. destruct pt; try discriminate PT. apply cast_pointer in SC. subst w.
      assert (KK: is_call_cont (Kcall o f e le k)) by exact Logic.I.
      destruct (IH na ltac:(lia) _ _ _ _ _ _ _ _ _ _ _ FT KK NW V RA) as [_ OU].
      assert (E: Ptrofs.add (Ptrofs.add oz (Ptrofs.repr d)) (Ptrofs.repr (d0 - d)) = Ptrofs.add oz (Ptrofs.repr d0)).
      { rewrite Ptrofs.add_assoc. f_equal. apply Ptrofs.eqm_samerepr. replace d0 with (d + (d0 - d)) at 2 by lia. apply Ptrofs.eqm_add; apply Ptrofs.eqm_sym, Ptrofs.eqm_unsigned_repr. }
      rewrite E in OU. split; [discriminate | ]. cbn [zs]. intros y w I L Z. destruct o as [x1 | ]; [ | contradiction]. destruct I as [<- | []]. simpl in L. rewrite PTree.gss in L. inv L. exact (OU Z). }
  destruct o2 as [st2 | ]; [ | contradiction W].
  eapply (IN nc ltac:(lia) ltac:(lia)); [exact NAMES | exact VARS | exact KC | exact AN | exact RC | | exact V1 | intros ? ? <- _; apply NE2].
  eapply at_stmt; [apply W; exact NEXT | reflexivity | apply weaker_same | exact F].
Qed.

Theorem enter_right: forall n0, right_upto n0.
Proof.
  induction n0 as [ | n0 IH]; intros n1 LT; [lia | ]. intros * EN KC NA V R.
  destruct j; [discriminate EN | ]. simpl in EN. destruct (nth_error (fn_params f) n) as [[res ty] | ] eqn:NP; [ | discriminate].
  rewrite !andb_true_iff in EN. destruct EN as [[_ AN] CK].
  destruct (check _ _ _ _ _ _ _ _ _) as [[ | ] | ] eqn:C in CK; try discriminate CK.
  inversion R as [ | n2 ? t s2 ? NR ST R2]; subst. inv_loose ST. match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end.
  match goal with X: alloc_variables _ _ _ _ _ _ |- _ => rename X into AL end.
  destruct (alloc_vars _ _ _ _ _ _ AL) as (A1 & A2 & A3 & A4).
  assert (RS: le!res = Some (Vptr b1 oz)) by (eapply bound_there; eauto).
  assert (VR: forall y b t0, e!y = Some (b, t0) -> b <> b1).
  { intros y b t0 Y. destruct (A3 _ _ _ Y) as [Z | [Z1 Z2]]; [unfold empty_env in Z; rewrite PTree.gempty in Z; discriminate | congruence]. }
  assert (NM: Reach.names f e) by (exact (Reach.names_alloc p (fun _ => true) _ _ _ _ AL)).
  eapply (body_right n0 IH n2 ltac:(lia) j d f res e b1 oz K NM VR KC AN _ _ _ R2); [ | apply A1; exact V | intros ? ? <- _; exact RS].
  eapply at_stmt; [apply holds_open | exact C | exact Logic.I | constructor].
Qed.

End RIGHT.
