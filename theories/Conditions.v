(** * What conditions say

  Two [if]s with the same condition go the same way, if nothing changes the variables in between:

<<
    if (n > 5) p = malloc(n);
    ...
    if (n > 5) free(p);
>>

  [Outcomes] uses this. Here is what is known after a condition, and when another one follows from it. This is only about variables
  whose address is not taken: [clightgen] keeps these apart from memory.

  There is one difficulty: a [long] may hold an address. In the runs of [Loose], a comparison of one has the answer that [answer] gives, always the same one. So
  [n > 5] says something about the next [n > 5], whatever [n] is. But calculations with addresses can have another result each time, so [n + 1 > 5] says
  something about the next one only if [n] is no address. That is so for a variable of an integer type that is smaller than a pointer, as
  [Typed] proves. Of pointers, only whether they are [0] is followed: all comparisons with [0] by [==] and [!=] agree. *)

From compcert Require Import Coqlib Maps AST Integers Floats Values Memory Globalenvs Events.
From compcert Require Import Ctypes Cop Clight.
From Verown Require Import Loose Once.
Local Open Scope list_scope.

(** ** Types and values *)

Definition small (ty: type) : bool := match ty with Tint _ _ _ => true | _ => false end.
Definition wide (ty: type) : bool := match ty with Tlong _ _ | Tpointer _ _ => true | _ => false end.
Definition whole (ty: type) : bool := match ty with Tint _ _ _ | Tlong _ _ => true | _ => false end.
Definition scalar (ty: type) : bool := small ty || wide ty.

(** Whether [v] is not [0]. *)

Definition tells (v: val) (b: bool) : Prop :=
  match v with Vint n => b = negb (Int.eq n Int.zero) | Vlong n => b = negb (Int64.eq n Int64.zero) | Vptr _ _ => b = true | _ => False end.

(** The same, but values that are no numbers do not matter. *)

Definition says (b: bool) (v: val) : Prop :=
  match v with Vint _ | Vlong _ | Vptr _ _ => tells v b | _ => True end.

Definition outcome_of (v: val) : bool :=
  match v with Vint n => negb (Int.eq n Int.zero) | Vlong n => negb (Int64.eq n Int64.zero) | _ => true end.

Lemma outcome_says: forall v, says (outcome_of v) v.
Proof. destruct v; simpl; auto. Qed.

Lemma tells_says: forall v b, tells v b -> says b v.
Proof. destruct v; simpl; tauto. Qed.

Lemma says_tells: forall v b b', says b v -> tells v b' -> b' = b.
Proof. destruct v; simpl; intros; congruence || contradiction. Qed.

Lemma tells_bool: forall b, tells (Val.of_bool b) b.
Proof. destruct b; reflexivity. Qed.

(** Conversions after which a value is [0] only if it was before. *)

Definition keeps (from to: type) : bool :=
  match to with
  | Tint IBool _ _ => scalar from
  | Tint I32 _ _ => small from
  | Tlong _ _ | Tpointer _ _ => scalar from
  | _ => false
  end.

Lemma signed_zero: forall i, Int64.eq (Int64.repr (Int.signed i)) Int64.zero = Int.eq i Int.zero.
Proof.
  intros. pose proof (Int.eq_spec i Int.zero) as Z. destruct (Int.eq i Int.zero); [subst i; reflexivity | ].
  apply Int64.eq_false. intros N. apply Z. apply (f_equal Int64.signed) in N.
  rewrite Int64.signed_repr in N.
- change (Int64.signed Int64.zero) with 0 in N. rewrite <- (Int.repr_signed i), N. reflexivity.
- pose proof (Int.signed_range i) as R. unfold Int.min_signed, Int.max_signed, Int64.min_signed, Int64.max_signed in *.
  change Int.half_modulus with 2147483648 in R. change Int64.half_modulus with 9223372036854775808. lia.
Qed.

Lemma unsigned_zero: forall i, Int64.eq (Int64.repr (Int.unsigned i)) Int64.zero = Int.eq i Int.zero.
Proof.
  intros. pose proof (Int.eq_spec i Int.zero) as Z. destruct (Int.eq i Int.zero); [subst i; reflexivity | ].
  apply Int64.eq_false. intros N. apply Z. apply (f_equal Int64.unsigned) in N.
  rewrite Int64.unsigned_repr in N.
- change (Int64.unsigned Int64.zero) with 0 in N. rewrite <- (Int.repr_unsigned i), N. reflexivity.
- pose proof (Int.unsigned_range i) as R. unfold Int64.max_unsigned.
  change Int.modulus with 4294967296 in R. change Int64.modulus with 18446744073709551616. lia.
Qed.

Lemma cast_keeps: forall v ty ty' m w, sem_cast v ty ty' m = Some w -> keeps ty ty' = true -> exists b, tells v b /\ tells w b.
Proof.
  intros * C K. exists (outcome_of v).
  destruct ty' as [ | [] ? ? | ? ? | | ? ? | | | | ]; try discriminate; destruct ty as [ | [] [] ? | ? ? | | ? ? | | | | ]; try discriminate K;
  unfold sem_cast in C; cbn [classify_cast] in C; try change Archi.ptr64 with true in C; cbn in C;
  destruct v; try discriminate C; try (destruct (Mem.weak_valid_pointer _ _ _)); inv C; cbn; auto;
  try (destruct (Int.eq i Int.zero); split; reflexivity);
  try (destruct (Int64.eq i Int64.zero); split; reflexivity); split; auto; f_equal; symmetry; auto using signed_zero, unsigned_zero.
Qed.

(** ** [0] *)

Fixpoint is_zero (a: expr) : bool :=
  match a with
  | Econst_int n ty => Int.eq n Int.zero && small ty
  | Econst_long n ty => Int64.eq n Int64.zero && wide ty
  | Ecast a ty => is_zero a && keeps (typeof a) ty
  | _ => false
  end.

Lemma null_tells: forall v, a_null v <-> tells v false.
Proof.
  unfold a_null. split.
- intros [-> | ->]; reflexivity.
- destruct v; simpl; try contradiction; try discriminate; intros E; apply (f_equal negb) in E; rewrite negb_involutive in E; symmetry in E.
  + left. f_equal. apply Int.same_if_eq; auto.
  + right. f_equal. apply Int64.same_if_eq; auto.
Qed.

Ltac no_place := match goal with X: Loose.eval_lvalue _ _ _ _ _ _ _ _ |- _ => solve [inv X] end.

Lemma zero_null: forall a, is_zero a = true -> forall ge e le m v, Loose.eval_expr ge e le m a v -> a_null v.
Proof.
  induction a; intros Z ge e le m v E; simpl in Z; try discriminate; apply andb_true_iff in Z; destruct Z as [Z T].
- apply Int.same_if_eq in Z. subst. inv E; [left; reflexivity | no_place].
- apply Int64.same_if_eq in Z. subst. inv E; [right; reflexivity | no_place].
- inv E; [ | no_place].
  match goal with X: Loose.eval_expr _ _ _ _ a ?v, Y: sem_cast _ _ _ _ = _ |- _ =>
    specialize (IHa Z _ _ _ _ _ X); destruct (cast_keeps _ _ _ _ _ Y T) as (b & B1 & B2) end.
  apply null_tells in IHa. apply null_tells. destruct v1; simpl in *; try contradiction; congruence.
Qed.

(** Any comparison with [0] by [==] or [!=] tells whether the other operand is [0]. *)

Definition is_equality (op: binary_operation) : bool := match op with Oeq | One => true | _ => false end.
Definition equal_to (op: binary_operation) (b: bool) : bool := match op with Oeq => negb b | _ => b end.

Definition equality (op: binary_operation) : comparison := match op with Oeq => Ceq | _ => Cne end.

Lemma equality_int: forall op n, is_equality op = true ->
  Int.cmp (equality op) n Int.zero = equal_to op (negb (Int.eq n Int.zero)) /\ Int.cmpu (equality op) n Int.zero = equal_to op (negb (Int.eq n Int.zero)).
Proof. intros. destruct op; try discriminate; simpl; rewrite ?negb_involutive; auto. Qed.

Lemma equality_long: forall op n, is_equality op = true ->
  Int64.cmp (equality op) n Int64.zero = equal_to op (negb (Int64.eq n Int64.zero)) /\ Int64.cmpu (equality op) n Int64.zero = equal_to op (negb (Int64.eq n Int64.zero)).
Proof. intros. destruct op; try discriminate; simpl; rewrite ?negb_involutive; auto. Qed.

Lemma compare_pointer: forall op m v z w, is_equality op = true -> cmp_ptr m (equality op) v z = Some w -> tells z false ->
  exists b, tells v b /\ w = Val.of_bool (equal_to op b).
Proof.
  intros * OP U Z. exists (outcome_of v). unfold cmp_ptr in U. change Archi.ptr64 with true in U. cbv iota in U.
  apply null_tells in Z. destruct Z as [-> | ->]; destruct v; try discriminate; simpl in U.
- inv U. split; [reflexivity | ]. rewrite (proj2 (equality_long _ i OP)). reflexivity.
- split; [reflexivity | ]. change (Int64.eq Int64.zero Int64.zero) with true in U. cbn [andb] in U.
  destruct (_ || _); try discriminate. destruct op; try discriminate; inv U; reflexivity.
Qed.

Lemma binary_type: forall ty ty', scalar ty = true -> scalar ty' = true -> classify_cmp ty ty' = cmp_default ->
  small ty = true /\ small ty' = true /\ (exists sg, classify_binarith ty ty' = bin_case_i sg)
  \/ exists sg, classify_binarith ty ty' = bin_case_l sg.
Proof.
  intros * T T' C.
  destruct ty as [ | [] [] ? | [] ? | | ? ? | | | | ]; try discriminate T; destruct ty' as [ | [] [] ? | [] ? | | ? ? | | | | ]; try discriminate T';
  try discriminate C; solve [left; split; [reflexivity | split; [reflexivity | eexists; reflexivity]] | right; eexists; reflexivity].
Qed.

Lemma compare_null: forall ce op v ty z ty' m w, sem_binary_operation ce op v ty z ty' m = Some w ->
  scalar ty = true -> scalar ty' = true -> a_null z -> is_equality op = true ->
  exists b, tells v b /\ w = Val.of_bool (equal_to op b).
Proof.
  intros * U T T' Z OP. apply null_tells in Z.
  assert (U': sem_cmp (equality op) v ty z ty' m = Some w) by (destruct op; try discriminate OP; exact U). clear U.
  unfold sem_cmp in U'. destruct (classify_cmp ty ty') eqn:C.
- eapply compare_pointer; eauto.
- destruct z; try discriminate U'; try discriminate Z.
  eapply compare_pointer; eauto. simpl in Z. apply (f_equal negb) in Z. rewrite negb_involutive in Z. symmetry in Z. apply Int.same_if_eq in Z. subst i. destruct si; reflexivity.
- destruct v; try discriminate U'.
  destruct (compare_pointer _ _ _ _ _ OP U' Z) as (b & B & W). exists b. split; auto. simpl. simpl in B.
  destruct si; unfold ptrofs_of_int in B; [unfold Ptrofs.of_ints in B; pose proof (signed_zero i) as X | unfold Ptrofs.of_intu in B; pose proof (unsigned_zero i) as X].
  all: rewrite <- X; unfold Vptrofs in B; change Archi.ptr64 with true in B; simpl in B; rewrite B; f_equal; f_equal;
    match goal with |- Ptrofs.to_int64 (?f ?x) = Int64.repr ?z => change (f x) with (Ptrofs.repr z); apply Ptrofs.agree64_to_int_eq, Ptrofs.agree64_repr; reflexivity end.
- destruct z; try discriminate U'; try discriminate Z. eapply compare_pointer; eauto.
  simpl in Z. unfold Vptrofs. change Archi.ptr64 with true. simpl. rewrite Ptrofs.to_int64_of_int64 by reflexivity; auto.
- destruct v; try discriminate U'; [ | exact (compare_pointer _ _ _ _ _ OP U' Z)].
  destruct (compare_pointer _ _ _ _ _ OP U' Z) as (b & B & W). exists b. split; auto.
  unfold Vptrofs in B. change Archi.ptr64 with true in B. simpl in B. rewrite Ptrofs.to_int64_of_int64 in B by reflexivity; auto.
- unfold sem_binarith in U'. destruct (sem_cast v ty _ m) as [v1 | ] eqn:C1; try discriminate. destruct (sem_cast z ty' _ m) as [z1 | ] eqn:C2; try discriminate.
  destruct (binary_type _ _ T T' C) as [(S1 & S2 & sg & B) | (sg & B)]; rewrite B in *; cbn [binarith_type] in *.
  + destruct (cast_keeps _ _ _ _ _ C1 S1) as (b1 & A1 & A2). destruct (cast_keeps _ _ _ _ _ C2 S2) as (b2 & A3 & A4).
    destruct v1; try discriminate. destruct z1; try discriminate. exists b1. split; auto.
    assert (b2 = false) by (destruct z; simpl in *; try contradiction; congruence). subst b2.
    apply null_tells in A4. destruct A4 as [A4 | A4]; inv A4. simpl in A2. subst b1. destruct (equality_int op i OP) as [E1 E2].
    destruct sg; inv U'; congruence.
  + destruct (cast_keeps _ _ _ _ _ C1 T) as (b1 & A1 & A2). destruct (cast_keeps _ _ _ _ _ C2 T') as (b2 & A3 & A4).
    destruct v1; try discriminate. destruct z1; try discriminate. exists b1. split; auto.
    assert (b2 = false) by (destruct z; simpl in *; try contradiction; congruence). subst b2.
    apply null_tells in A4. destruct A4 as [A4 | A4]; inv A4. simpl in A2. subst b1. destruct (equality_long op i OP) as [E1 E2].
    destruct sg; inv U'; congruence.
Qed.

Lemma equal_loose: forall ge e le m op a z ty w, Loose.eval_expr ge e le m (Ebinop op a z ty) w ->
  scalar (typeof a) = true -> scalar (typeof z) = true -> is_zero z = true -> is_equality op = true ->
  exists v b, Loose.eval_expr ge e le m a v /\ tells v b /\ w = Val.of_bool (equal_to op b).
Proof.
  intros * E T T' Z OP. inv E; [ | no_place | ].
- match goal with X: Loose.eval_expr _ _ _ _ z _ |- _ => apply (zero_null _ Z) in X end.
  match goal with X: sem_binary_operation _ _ _ _ _ _ _ = _ |- _ => destruct (compare_null _ _ _ _ _ _ _ _ X T T') as (b & B1 & B2); auto end. eauto.
- match goal with X: Loose.eval_expr _ _ _ _ z _ |- _ => apply (zero_null _ Z) in X; rename X into N end.
  match goal with X: any_answer _ _ _ _ _ _ |- _ => destruct X as [PV [AN _]] end.
  destruct PV as [PV | PV]; [ | destruct N; subst; contradiction]. destruct v1; try contradiction.
  exists (Vptr b i), true. split; auto. split; [reflexivity | ].
  destruct op; try discriminate OP; simpl in *; destruct AN as [-> | (-> & _ & NN)]; auto; contradiction.
Qed.

(** ** Numbers

  [ints] are the variables that are known to hold no address. *)

Definition typed (ints: ids) (le: temp_env) : Prop := forall x v, mem x ints = true -> le!x = Some v -> ~ a_pointer v.

(** Expressions whose value is never an address. *)

Fixpoint no_address (ints: ids) (a: expr) : bool :=
  whole (typeof a) &&
  match a with
  | Etempvar x _ => mem x ints
  | Econst_int _ _ | Econst_long _ _ => true
  | Eunop (Onotbool | Onotint | Oneg) a _ => true
  | Ebinop op a b _ => whole (typeof a) && whole (typeof b) && (comparing op || no_address ints a && no_address ints b)
  | Ecast a _ => no_address ints a
  | _ => false
  end.

(** Expressions that only compute with variables, so that their value only depends on these. *)

Fixpoint steady (ints: ids) (a: expr) : bool :=
  whole (typeof a) &&
  match a with
  | Etempvar _ _ | Econst_int _ _ | Econst_long _ _ => true
  | Eunop (Onotbool | Onotint | Oneg) a _ => steady ints a
  | Ebinop op a b _ => steady ints a && steady ints b && (comparing op || no_address ints a && no_address ints b)
  | Ecast a _ => steady ints a
  | _ => false
  end.

Lemma steady_whole: forall I a, steady I a = true -> whole (typeof a) = true.
Proof. destruct a; simpl; intros; try discriminate; apply andb_true_iff in H; tauto. Qed.

Lemma small_cast: forall ty, small ty = true -> forall sg a v m, sem_cast v ty (Tint I32 sg a) m = match v with Vint n => Some (Vint n) | _ => None end.
Proof. intros. destruct ty as [ | [] [] ? | | | | | | | ]; try discriminate; destruct v; reflexivity. Qed.

Lemma small_binary: forall ty ty', small ty = true -> small ty' = true -> exists sg, classify_binarith ty ty' = bin_case_i sg.
Proof.
  intros. destruct ty as [ | [] [] ? | | | | | | | ]; try discriminate; destruct ty' as [ | [] [] ? | | | | | | | ]; try discriminate; eexists; reflexivity.
Qed.

Lemma small_types: forall ty ty', small ty = true -> small ty' = true ->
  classify_add ty ty' = add_default /\ classify_sub ty ty' = sub_default /\ classify_cmp ty ty' = cmp_default
  /\ exists sg, classify_shift ty ty' = shift_case_ii sg.
Proof.
  intros. destruct ty as [ | [] [] ? | | | | | | | ]; try discriminate; destruct ty' as [ | [] [] ? | | | | | | | ]; try discriminate;
  (split; [reflexivity | split; [reflexivity | split; [reflexivity | eexists; reflexivity]]]).
Qed.

(** Operations on them do not depend on memory, and their result is a number. *)

Lemma small_operation: forall op ty ty', small ty = true -> small ty' = true ->
  exists f, (forall n n' v, f n n' = Some v -> exists i, v = Vint i)
    /\ forall ce v v' m, sem_binary_operation ce op v ty v' ty' m = match v, v' with Vint n, Vint n' => f n n' | _, _ => None end.
Proof.
  intros * T T'. destruct (small_types _ _ T T') as (A & U & C & sh & H). destruct (small_binary _ _ T T') as (sg & B).
  destruct op; cbn [sem_binary_operation];
  unfold sem_add, sem_sub, sem_mul, sem_div, sem_mod, sem_and, sem_or, sem_xor, sem_shl, sem_shr, sem_shift, sem_cmp; rewrite ?A, ?U, ?C, ?H;
  try (eexists; split; [ | intros ce v v' m; unfold sem_binarith; rewrite B; cbn [binarith_type]; rewrite !(small_cast _ T), !(small_cast _ T');
         destruct v; [reflexivity | | reflexivity | reflexivity | reflexivity | reflexivity]; destruct v'; try reflexivity;
         match goal with |- ?l = ?f ?a ?b => pattern a, b in l; match l with ?g _ _ => instantiate (1 := g); reflexivity end end];
       cbv beta; intros n n' v E; repeat (match type of E with (if ?c then _ else _) = _ => destruct c | match ?c with _ => _ end = _ => destruct c end; try discriminate);
       inv E; unfold Val.of_bool; repeat match goal with |- context [if ?c then _ else _] => destruct c end; eexists; reflexivity).
- exists (fun n n' => if Int.ltu n' Int.iwordsize then Some (Vint (Int.shl n n')) else None). split.
  + intros n n' v E. destruct (Int.ltu _ _); inv E. eauto.
  + intros ce v v' m. destruct v; [ | destruct sh | destruct sh ..]; reflexivity.
- exists (fun n n' => if Int.ltu n' Int.iwordsize then Some (Vint (match sh with Signed => Int.shr n n' | Unsigned => Int.shru n n' end)) else None). split.
  + intros n n' v E. destruct (Int.ltu _ _); inv E. eauto.
  + intros ce v v' m. destruct v; reflexivity.
Qed.

(** The same for integers that can be addresses: what an operation does does not depend on memory. Only casts to [bool] and [!] stop at an address in some memories. *)

Lemma whole_cast: forall ty, whole ty = true -> forall sg v m m',
  sem_cast v ty (Tint I32 sg noattr) m = sem_cast v ty (Tint I32 sg noattr) m' /\ sem_cast v ty (Tlong sg noattr) m = sem_cast v ty (Tlong sg noattr) m'.
Proof. intros. destruct ty as [ | [] ? ? | ? ? | | | | | | ]; try discriminate; destruct v; split; reflexivity. Qed.

Lemma whole_types: forall ty ty', whole ty = true -> whole ty' = true ->
  classify_add ty ty' = add_default /\ classify_sub ty ty' = sub_default /\ classify_cmp ty ty' = cmp_default
  /\ exists sg, classify_binarith ty ty' = bin_case_i sg \/ classify_binarith ty ty' = bin_case_l sg.
Proof.
  intros. destruct ty as [ | [] [] ? | [] ? | | | | | | ]; try discriminate; destruct ty' as [ | [] [] ? | [] ? | | | | | | ]; try discriminate;
  (split; [reflexivity | split; [reflexivity | split; [reflexivity | eexists; first [left; reflexivity | right; reflexivity]]]]).
Qed.

Lemma whole_operation: forall op ty ty', whole ty = true -> whole ty' = true ->
  forall ce ce' v v' m m', sem_binary_operation ce op v ty v' ty' m = sem_binary_operation ce' op v ty v' ty' m'.
Proof.
  intros * T T' ce ce' v v' m m'. destruct (whole_types _ _ T T') as (A & U & C & sg & B).
  assert (BI: forall fi fl ff fs, sem_binarith fi fl ff fs v ty v' ty' m = sem_binarith fi fl ff fs v ty v' ty' m').
  { intros. unfold sem_binarith. destruct (whole_cast _ T sg v m m') as [X1 X2]. destruct (whole_cast _ T' sg v' m m') as [Y1 Y2].
    destruct B as [B | B]; rewrite B; cbn [binarith_type]; rewrite ?X1, ?X2, ?Y1, ?Y2; reflexivity. }
  destruct op; cbn [sem_binary_operation]; unfold sem_add, sem_sub, sem_mul, sem_div, sem_mod, sem_and, sem_or, sem_xor, sem_cmp; rewrite ?A, ?U, ?C; auto.
Qed.

Lemma whole_result: forall op ty ty' ce v v' m w, whole ty = true -> whole ty' = true ->
  sem_binary_operation ce op v ty v' ty' m = Some w -> ~ a_pointer w.
Proof.
  intros * T T' E P. destruct (whole_types _ _ T T') as (A & U & C & sg & B). destruct w; try contradiction. clear P.
  assert (BI: forall fi fl ff fs, sem_binarith fi fl ff fs v ty v' ty' m = Some (Vptr b i) ->
    (exists n n', fi sg n n' = Some (Vptr b i)) \/ (exists n n', fl sg n n' = Some (Vptr b i))).
  { intros * X. unfold sem_binarith in X. destruct (sem_cast v _ _ _) as [x | ]; try discriminate. destruct (sem_cast v' _ _ _) as [y | ]; try discriminate.
    destruct B as [B | B]; rewrite B in X; destruct x; try discriminate; destruct y; try discriminate; eauto. }
  destruct op; cbn [sem_binary_operation] in E; unfold sem_add, sem_sub, sem_mul, sem_div, sem_mod, sem_and, sem_or, sem_xor, sem_shl, sem_shr, sem_shift, sem_cmp in E; rewrite ?A, ?U, ?C in E;
  try (apply BI in E; cbv beta in E; destruct E as [(n & n' & E) | (n & n' & E)];
       repeat (match type of E with (if ?c then _ else _) = _ => destruct c | match ?c with _ => _ end = _ => destruct c end; try discriminate);
       unfold Val.of_bool in E; repeat (match type of E with context [if ?c then _ else _] => destruct c end); discriminate);
  (destruct (classify_shift ty ty'); try discriminate; destruct v; try discriminate; destruct v'; try discriminate;
   match type of E with (if ?c then _ else _) = _ => destruct c end; discriminate).
Qed.

Lemma whole_unary: forall op v ty m m' w w', whole ty = true -> (op = Onotbool \/ op = Onotint \/ op = Oneg) ->
  sem_unary_operation op v ty m = Some w -> sem_unary_operation op v ty m' = Some w' -> w' = w /\ ~ a_pointer w.
Proof.
  intros * T O U U'. destruct ty as [ | [] [] ? | ? ? | | | | | | ]; try discriminate T; destruct O as [-> | [-> | ->]];
  destruct v; try discriminate U; cbn in U, U'; unfold sem_notbool, bool_val in U, U'; cbn [classify_bool typeconv remove_attributes change_attributes] in U, U'; try change Archi.ptr64 with true in U; try change Archi.ptr64 with true in U'; cbn in U, U';
  try (destruct (Mem.weak_valid_pointer m _ _); try discriminate U); try (destruct (Mem.weak_valid_pointer m' _ _); try discriminate U');
  cbn in U, U'; inv U; inv U'; (split; [reflexivity | ]); unfold Val.of_bool; repeat match goal with |- context [if ?c then _ else _] => destruct c end; simpl; auto.
Qed.

Lemma whole_casts: forall ty ty', whole ty = true -> whole ty' = true -> forall v m m' w w', sem_cast v ty ty' m = Some w -> sem_cast v ty ty' m' = Some w' ->
  w' = w /\ (~ a_pointer v -> ~ a_pointer w).
Proof.
  intros * T T' v m m' w w' C C'. destruct ty as [ | [] [] ? | ? ? | | | | | | ]; try discriminate T; destruct ty' as [ | [] [] ? | ? ? | | | | | | ]; try discriminate T';
  destruct v; try discriminate C; unfold sem_cast in C, C'; cbn [classify_cast] in C, C'; try change Archi.ptr64 with true in C; try change Archi.ptr64 with true in C'; cbn in C, C';
  try (destruct (Mem.weak_valid_pointer m _ _); try discriminate C); try (destruct (Mem.weak_valid_pointer m' _ _); try discriminate C');
  inv C; inv C'; (split; [reflexivity | simpl; auto]).
Qed.

Lemma decided_bool: forall op, comparing op = true -> forall t1 t2 v1 v2, exists b, decided op t1 t2 v1 v2 = Val.of_bool b.
Proof. destruct op; intros; try discriminate; eexists; reflexivity. Qed.

Lemma no_address_right: forall I le, typed I le -> forall a, no_address I a = true -> forall ge e m v, Loose.eval_expr ge e le m a v -> ~ a_pointer v.
Proof.
  intros I le TY. induction a; intros S ge e m v0 E; simpl in S; try (rewrite andb_false_r in S; discriminate S);
  apply andb_true_iff in S; destruct S as [W S]; (inv E; try no_place); try (simpl; tauto).
- eapply TY; eauto.
- match goal with X: sem_unary_operation _ _ _ _ = _ |- _ => rename X into U end. intros P. destruct v0; try contradiction.
  destruct u; try discriminate S; cbn in U; unfold sem_notbool, sem_notint, sem_neg in U;
  [destruct (bool_val _ _ _) as [[] | ]; discriminate U | destruct (classify_notint _); destruct v1; discriminate U | destruct (classify_neg _); destruct v1; discriminate U].
- apply andb_true_iff in S. destruct S as [T _]. apply andb_true_iff in T. destruct T as [T1 T2]. match goal with X: sem_binary_operation _ _ _ _ _ _ _ = _ |- _ => exact (whole_result _ _ _ _ _ _ _ _ T1 T2 X) end.
- apply andb_true_iff in S. destruct S as [_ S]. match goal with X: any_answer _ _ _ _ _ _ |- _ => destruct X as [PV [_ D]] end.
  destruct (comparing b) eqn:C.
  + destruct (decided_bool _ C (typeof a1) (typeof a2) v1 v2) as (r & R). rewrite D, R by auto. destruct r; simpl; auto.
  + simpl in S. apply andb_true_iff in S. destruct S. exfalso. destruct PV; [eapply IHa1 | eapply IHa2]; eauto.
- assert (W': whole (typeof a) = true) by (destruct a; simpl in *; apply andb_true_iff in S; tauto).
  match goal with X: sem_cast _ _ _ _ = _ |- _ => destruct (whole_casts _ _ W' W _ _ _ _ _ X X) as [_ N]; apply N end. eauto.
Qed.

(** These expressions have one value, in any memory. *)

Lemma steady_one: forall I le, typed I le -> forall a, steady I a = true -> forall ge e m v, Loose.eval_expr ge e le m a v ->
  forall ge' e' m' v', Loose.eval_expr ge' e' le m' a v' -> v' = v.
Proof.
  intros I le TY. induction a; intros S ge e m v0 E ge1 e1 m1 v3 E'; simpl in S; try (rewrite andb_false_r in S; discriminate S);
  apply andb_true_iff in S; destruct S as [W S].
- inv E; [ | no_place]. inv E'; [auto | no_place].
- inv E; [ | no_place]. inv E'; [auto | no_place].
- inv E; [ | no_place]. inv E'; [congruence | no_place].
- assert (S1: steady I a = true) by (destruct u; try discriminate; auto).
  assert (O: u = Onotbool \/ u = Onotint \/ u = Oneg) by (destruct u; try discriminate; auto).
  inversion E as [ | | | | | | ? ? ? w1 ? E1 U1 | | | | | | | ]; subst; [ | no_place]. inversion E' as [ | | | | | | ? ? ? w2 ? E2 U2 | | | | | | | ]; subst; [ | no_place].
  rewrite (IHa S1 _ _ _ _ E1 _ _ _ _ E2) in *. exact (proj1 (whole_unary _ _ _ _ _ _ _ (steady_whole _ _ S1) O U1 U2)).
- apply andb_true_iff in S. destruct S as [S N]. apply andb_true_iff in S. destruct S as [S1 S2].
  pose proof (steady_whole _ _ S1) as W1. pose proof (steady_whole _ _ S2) as W2.
  assert (X: exists x1 x2, Loose.eval_expr ge e le m a1 x1 /\ Loose.eval_expr ge e le m a2 x2
    /\ (sem_binary_operation ge b x1 (typeof a1) x2 (typeof a2) m = Some v0
        \/ sem_binary_operation ge b x1 (typeof a1) x2 (typeof a2) m = None /\ any_answer b (typeof a1) (typeof a2) x1 x2 v0)) by (inv E; [eauto 6 | no_place | eauto 7]).
  assert (Y: exists x1 x2, Loose.eval_expr ge1 e1 le m1 a1 x1 /\ Loose.eval_expr ge1 e1 le m1 a2 x2
    /\ (sem_binary_operation ge1 b x1 (typeof a1) x2 (typeof a2) m1 = Some v3
        \/ sem_binary_operation ge1 b x1 (typeof a1) x2 (typeof a2) m1 = None /\ any_answer b (typeof a1) (typeof a2) x1 x2 v3)) by (inv E'; [eauto 6 | no_place | eauto 7]).
  destruct X as (x1 & x2 & X1 & X2 & X). destruct Y as (y1 & y2 & Y1 & Y2 & Y).
  rewrite (IHa1 S1 _ _ _ _ X1 _ _ _ _ Y1), (IHa2 S2 _ _ _ _ X2 _ _ _ _ Y2) in Y.
  rewrite (whole_operation b _ _ W1 W2 ge1 ge _ _ m1 m) in Y.
  destruct X as [X | [X [XP [_ XD]]]]; destruct Y as [Y | [Y [_ [_ YD]]]]; try congruence.
  destruct (comparing b); [rewrite XD, YD; auto | ]. simpl in N. apply andb_true_iff in N. destruct N as [N1 N2].
  exfalso. destruct XP as [XP | XP]; [exact (no_address_right _ _ TY a1 N1 _ _ _ _ X1 XP) | exact (no_address_right _ _ TY a2 N2 _ _ _ _ X2 XP)].
- inversion E as [ | | | | | | | | ? ? w1 ? E1 U1 | | | | | ]; subst; [ | no_place]. inversion E' as [ | | | | | | | | ? ? w2 ? E2 U2 | | | | | ]; subst; [ | no_place].
  rewrite (IHa S _ _ _ _ E1 _ _ _ _ E2) in *. exact (proj1 (whole_casts _ _ (steady_whole _ _ S) W _ _ _ _ _ U1 U2)).
Qed.

(** ** Facts

  [known a b] says whether [a] is [0], and [same x a] that [x] has a value of [a]. Of the comparisons, only [==], [<] and [>] are written
  down, as each other one is the opposite of one of them. *)

Inductive fact : Type :=
  | known (a: expr) (b: bool)
  | same (x: ident) (a: expr).

Definition facts : Type := list fact.

Definition name (x: ident) : expr := Etempvar x Tvoid.

Definition fact_holds (le: temp_env) (f: fact) : Prop :=
  match f with
  | known a b => forall ge e m v, Loose.eval_expr ge e le m a v -> says b v
  | same x a => forall v, le!x = Some v -> exists ge e m, Loose.eval_expr ge e le m a v
  end.

Definition holds (F: facts) (le: temp_env) : Prop := forall f, In f F -> fact_holds le f.

Definition expr_eq: forall a b: expr, {a = b} + {a <> b}.
Proof.
  assert (U: forall a b: unary_operation, {a = b} + {a <> b}) by decide equality.
  assert (B: forall a b: binary_operation, {a = b} + {a <> b}) by decide equality.
  decide equality; auto using type_eq, ident_eq, Int.eq_dec, Int64.eq_dec, Float.eq_dec, Float32.eq_dec.
Defined.

Definition fact_eq: forall a b: fact, {a = b} + {a <> b}.
Proof. decide equality; auto using expr_eq, ident_eq, bool_dec. Defined.

Fixpoint find (F: facts) (a: expr) : option bool :=
  match F with
  | known a' b :: F => if expr_eq a' a then Some b else find F a
  | _ :: F => find F a
  | nil => None
  end.

Fixpoint copied (F: facts) (x: ident) : option expr :=
  match F with
  | same y a :: F => if peq y x then Some a else copied F x
  | _ :: F => copied F x
  | nil => None
  end.

Definition opposite (op: binary_operation) : option binary_operation :=
  match op with One => Some Oeq | Oge => Some Olt | Ole => Some Ogt | _ => None end.

Definition first_of (a b: option bool) : option bool := match a with Some _ => a | None => b end.

Section TRUTH.

Variable I: ids.
Variable F: facts.

(** What is known about a comparison. *)

Definition recall (op: binary_operation) (a b: expr) (ty: type) : option bool :=
  if steady I (Ebinop op a b ty) then
    match opposite op with
    | Some op' => option_map negb (find F (Ebinop op' a b ty))
    | None => find F (Ebinop op a b ty) end
  else None.

(** What [a op 0] says, if [b] says whether [a] is not [0], and if it follows from that. *)

Definition ordered (op: binary_operation) (b: bool) : bool := match op with Ogt => b | Ole => negb b | Olt => false | _ => true end.

(** The result of a comparison with [0], if it is known whether the other operand is [0]. *)

Definition compared (op: binary_operation) (nosign: bool) (x: option bool) : option bool :=
  match x with
  | Some b => if is_equality op then Some (equal_to op b) else if comparing op && (negb b || nosign) then Some (ordered op b) else None
  | None => None
  end.

Section LOOK.

Variable look: ident -> option bool.

Fixpoint truth_by (a: expr) : option bool :=
  match a with
  | Etempvar x _ => look x
  | Econst_int n _ => Some (negb (Int.eq n Int.zero))
  | Econst_long n _ => Some (negb (Int64.eq n Int64.zero))
  | Ecast a ty => if keeps (typeof a) ty then truth_by a else None
  | Eunop Onotbool a _ => if scalar (typeof a) then option_map negb (truth_by a) else None
  | Eunop Oneg a _ => if small (typeof a) then truth_by a else None
  | Ebinop op a b ty =>
      first_of (if is_zero b && scalar (typeof a) && scalar (typeof b) && (is_equality op || whole (typeof a) && whole (typeof b)) then compared op (without_sign (typeof a) (typeof b)) (truth_by a) else None)
               (recall op a b ty)
  | _ => None
  end.

End LOOK.

Fixpoint look (n: nat) (x: ident) : option bool :=
  match find F (name x) with
  | Some b => Some b
  | None => match n, copied F x with S n, Some a => truth_by (look n) a | _, _ => None end
  end.

Definition truth : expr -> option bool := truth_by (look 3).

End TRUTH.

(** ** What a condition teaches *)

Definition noted (I: ids) (a: expr) (b: bool) : facts :=
  if steady I a then
    match a with
    | Ebinop op a1 a2 ty => match opposite op with Some op' => known (Ebinop op' a1 a2 ty) (negb b) :: nil | None => known a b :: nil end
    | _ => known a b :: nil
    end
  else nil.

Fixpoint derive (I: ids) (a: expr) (b: bool) : facts :=
  match a with
  | Etempvar x _ => known (name x) b :: nil
  | Eunop Onotbool a1 _ => if scalar (typeof a1) then derive I a1 (negb b) else nil
  | Ecast a1 ty => if keeps (typeof a1) ty then derive I a1 b else nil
  | Ebinop op a1 a2 _ =>
      noted I a b ++
      if is_zero a2 && scalar (typeof a1) && scalar (typeof a2) then
        if is_equality op then derive I a1 (equal_to op b)
        else if comparing op && whole (typeof a1) && whole (typeof a2) then
          if negb (eqb b (ordered op false)) then derive I a1 true
          else if without_sign (typeof a1) (typeof a2) && negb (eqb b (ordered op true)) then derive I a1 false else nil
        else nil
      else nil
  | _ => noted I a b
  end.

(** If this is about a variable that has the value of another expression, it teaches something about this one, too. *)

Definition passed_on (I: ids) (F l: facts) : facts :=
  flat_map (fun f => match f with
    | known (Etempvar x _) b => match copied F x with Some a => derive I a b | None => nil end
    | _ => nil end) l.

Definition taught (I: ids) (F: facts) (a: expr) (b: bool) : facts :=
  let l1 := derive I a b in let l2 := passed_on I F l1 in l1 ++ l2 ++ passed_on I F l2.

(** The other way round: variables whose value is known now, as they have that of an expression. *)

Definition settled (I: ids) (F: facts) : facts :=
  flat_map (fun f => match f with
    | same x a => match find F (name x), truth I F a with None, Some b => known (name x) b :: nil | _, _ => nil end
    | _ => nil end) F.

Definition learned (I: ids) (F: facts) (a: expr) (b: bool) : facts :=
  let l := taught I F a b in l ++ settled I (l ++ F).
(** ** They are right *)

Lemma find_in: forall a b F, find F a = Some b -> In (known a b) F.
Proof.
  induction F as [ | [a' b' | x a'] F IH]; simpl; intros E; try discriminate; auto. destruct (expr_eq a' a); [inv E; auto | auto].
Qed.

Lemma copied_in: forall x a F, copied F x = Some a -> In (same x a) F.
Proof.
  induction F as [ | [a' b' | y a'] F IH]; simpl; intros E; try discriminate; auto. destruct (peq y x); [inv E; auto | auto].
Qed.

Lemma small_compare: forall ty ty', small ty = true -> small ty' = true -> exists sg, forall c v v' m,
  sem_cmp c v ty v' ty' m = match v, v' with
    | Vint n, Vint n' => Some (Val.of_bool (match sg with Signed => Int.cmp c n n' | Unsigned => Int.cmpu c n n' end)) | _, _ => None end.
Proof.
  intros * T T'. destruct (small_types _ _ T T') as (_ & _ & C & _). destruct (small_binary _ _ T T') as (sg & B). exists sg. intros.
  unfold sem_cmp. rewrite C. unfold sem_binarith. rewrite B. cbn [binarith_type]. rewrite !(small_cast _ T), !(small_cast _ T'). destruct v, v'; reflexivity.
Qed.

Definition comparison_of (op: binary_operation) : comparison :=
  match op with Oeq => Ceq | One => Cne | Olt => Clt | Ogt => Cgt | Ole => Cle | _ => Cge end.

Lemma compares: forall op, comparing op = true -> forall ce v ty v' ty' m, sem_binary_operation ce op v ty v' ty' m = sem_cmp (comparison_of op) v ty v' ty' m.
Proof. destruct op; intros; try discriminate; reflexivity. Qed.

Lemma whole_compare: forall ty ty', whole ty = true -> whole ty' = true -> forall c v v' m,
  sem_cmp (negate_comparison c) v ty v' ty' m = option_map Val.notbool (sem_cmp c v ty v' ty' m).
Proof.
  intros * T T' c v v' m. destruct (whole_types _ _ T T') as (_ & _ & C & sg & B). unfold sem_cmp. rewrite C. unfold sem_binarith.
  destruct (sem_cast v ty _ m) as [x | ]; [ | reflexivity]. destruct (sem_cast v' ty' _ m) as [y | ]; [ | reflexivity].
  destruct B as [B | B]; rewrite B; destruct x; try reflexivity; destruct y; try reflexivity;
  destruct sg; cbn [option_map]; rewrite ?Int.negate_cmp, ?Int.negate_cmpu, ?Int64.negate_cmp, ?Int64.negate_cmpu;
  match goal with |- context [negb ?z] => destruct z end; reflexivity.
Qed.

Lemma compare_bool: forall ty ty', whole ty = true -> whole ty' = true -> forall c v v' m w, sem_cmp c v ty v' ty' m = Some w -> exists r, w = Val.of_bool r.
Proof.
  intros * T T' c v v' m w E. destruct (whole_types _ _ T T') as (_ & _ & C & sg & B). unfold sem_cmp in E. rewrite C in E. unfold sem_binarith in E.
  destruct (sem_cast v ty _ m) as [x | ]; [ | discriminate]. destruct (sem_cast v' ty' _ m) as [y | ]; [ | discriminate].
  destruct B as [B | B]; rewrite B in E; destruct x; try discriminate; destruct y; try discriminate; inv E; eauto.
Qed.

Lemma opposite_decided: forall op op' t1 t2 v1 v2, opposite op = Some op' ->
  exists r, decided op' t1 t2 v1 v2 = Val.of_bool r /\ decided op t1 t2 v1 v2 = Val.of_bool (negb r).
Proof. intros * O. destruct op; inv O; eexists; split; reflexivity. Qed.

Lemma opposite_right: forall I le ge e m op op' a b ty v, steady I (Ebinop op a b ty) = true -> opposite op = Some op' ->
  Loose.eval_expr ge e le m (Ebinop op a b ty) v ->
  exists r, Loose.eval_expr ge e le m (Ebinop op' a b ty) (Val.of_bool r) /\ v = Val.of_bool (negb r).
Proof.
  intros * S O E. simpl in S. apply andb_true_iff in S. destruct S as [_ S]. apply andb_true_iff in S. destruct S as [S _]. apply andb_true_iff in S. destruct S as [S1 S2].
  apply steady_whole in S1. apply steady_whole in S2.
  assert (C: comparing op = true) by (destruct op; try discriminate O; reflexivity). assert (C': comparing op' = true) by (destruct op; inv O; reflexivity).
  assert (NC: comparison_of op = negate_comparison (comparison_of op')) by (destruct op; inv O; reflexivity).
  assert (NC': comparison_of op' = negate_comparison (comparison_of op)) by (destruct op; inv O; reflexivity).
  inv E; [ | no_place | ].
- match goal with X: sem_binary_operation _ _ _ _ _ _ _ = _ |- _ => rename X into U end. rewrite compares in U by auto.
  destruct (compare_bool _ _ S1 S2 _ _ _ _ _ U) as (r & ->). exists (negb r). split.
  + eapply value_binop; eauto. rewrite compares, NC', whole_compare, U by auto. destruct r; reflexivity.
  + rewrite negb_involutive. reflexivity.
- match goal with X: any_answer _ _ _ _ _ _ |- _ => destruct X as [P [_ D]] end. match goal with X: sem_binary_operation _ _ _ _ _ _ _ = _ |- _ => rename X into U end.
  destruct (opposite_decided _ _ (typeof a) (typeof b) v1 v2 O) as (r & R1 & R2). exists r. split; [ | rewrite D by auto; exact R2].
  rewrite <- R1. eapply value_answer; eauto using answered. rewrite compares in U |- * by auto. rewrite NC', whole_compare, U by auto. reflexivity.
Qed.

Lemma steady_opposite: forall I op op' a b ty, comparing op = comparing op' -> steady I (Ebinop op a b ty) = steady I (Ebinop op' a b ty).
Proof. intros * E. simpl. rewrite E. reflexivity. Qed.

Lemma says_bool: forall b r, says b (Val.of_bool r) -> b = r.
Proof. intros b [] S; simpl in S; exact S. Qed.

Lemma recall_right: forall I F le op a b ty r, typed I le -> holds F le -> recall I F op a b ty = Some r ->
  forall ge e m v, Loose.eval_expr ge e le m (Ebinop op a b ty) v -> says r v.
Proof.
  unfold recall. intros * TY H R ge e m v E. destruct (steady I (Ebinop op a b ty)) eqn:S; try discriminate. destruct (opposite op) as [op' | ] eqn:O.
- destruct (find F _) as [r' | ] eqn:FI; inv R. apply find_in, H in FI.
  destruct (opposite_right _ _ _ _ _ _ _ _ _ _ _ S O E) as (q & E' & ->). apply FI, says_bool in E'. subst. apply tells_says, tells_bool.
- apply find_in, H in R. eapply R; eauto.
Qed.

Lemma bool_tells: forall v ty m b, bool_val v ty m = Some b -> scalar ty = true -> tells v b.
Proof.
  intros * B T. destruct ty as [ | [] ? ? | ? ? | | ? ? | | | | ]; try discriminate T; unfold bool_val in B; cbn in B; destruct v; try discriminate B;
  try (destruct (Mem.weak_valid_pointer _ _ _)); inv B; reflexivity.
Qed.

Lemma neg_zero: forall i, Int.eq (Int.neg i) Int.zero = Int.eq i Int.zero.
Proof.
  intros. pose proof (Int.eq_spec i Int.zero) as Z. destruct (Int.eq i Int.zero); [subst; reflexivity | ].
  apply Int.eq_false. intros N. apply Z. rewrite <- (Int.neg_involutive i), N. reflexivity.
Qed.

Lemma equal_twice: forall op b, equal_to op (equal_to op b) = b.
Proof. intros. destruct op, b; reflexivity. Qed.

(** A comparison of integers with [0] by [<], [>], [<=] or [>=]. If they have no sign, [>] and [<=] tell whether the integer is [0]. *)

Lemma order_loose: forall ge e le m op a z ty w, Loose.eval_expr ge e le m (Ebinop op a z ty) w ->
  whole (typeof a) = true -> whole (typeof z) = true -> is_zero z = true -> comparing op = true -> is_equality op = false ->
  exists v b, Loose.eval_expr ge e le m a v /\ tells v b /\ (b = false \/ without_sign (typeof a) (typeof z) = true -> w = Val.of_bool (ordered op b)).
Proof.
  intros * E T T' Z OP NE. destruct (whole_types _ _ T T') as (_ & _ & C & sg & B). inv E; [ | no_place | ];
  (match goal with X: Loose.eval_expr _ _ _ _ z _ |- _ => apply (zero_null _ Z), null_tells in X; rename X into N end);
  (match goal with X: sem_binary_operation _ _ _ _ _ _ _ = _ |- _ => rename X into U; rewrite compares in U by auto end).
- unfold sem_cmp in U. rewrite C in U. unfold sem_binarith in U. unfold without_sign. rewrite C.
  destruct (sem_cast v1 _ _ m) as [x | ] eqn:C1; [ | discriminate]. destruct (sem_cast v2 _ _ m) as [y | ] eqn:C2; [ | discriminate].
  destruct B as [B | B]; rewrite B in *; cbn [binarith_type] in C1, C2;
  (eapply cast_keeps in C1; [ | destruct (typeof a) as [ | [] [] ? | [] ? | | | | | | ]; try discriminate T; destruct (typeof z) as [ | [] [] ? | [] ? | | | | | | ]; try discriminate T'; try discriminate B; reflexivity];
   eapply cast_keeps in C2; [ | destruct (typeof a) as [ | [] [] ? | [] ? | | | | | | ]; try discriminate T; destruct (typeof z) as [ | [] [] ? | [] ? | | | | | | ]; try discriminate T'; try discriminate B; reflexivity]);
  destruct C1 as (b1 & A1 & A2); destruct C2 as (b2 & A3 & A4);
  (assert (b2 = false) by (destruct v2; simpl in N, A3; try contradiction; congruence)); subst b2;
  (destruct x; try discriminate); (destruct y; try discriminate); apply null_tells in A4; destruct A4 as [A4 | A4]; inv A4;
  exists v1, b1; (split; [assumption | split; [assumption | ]]); intros H; simpl in A2; subst b1;
  match goal with i: int |- _ => pose proof (Int.eq_spec i Int.zero) as Q; destruct (Int.eq i Int.zero) eqn:Q0
                | i: int64 |- _ => pose proof (Int64.eq_spec i Int64.zero) as Q; destruct (Int64.eq i Int64.zero) eqn:Q0 end;
  try (subst; destruct op; try discriminate; destruct sg; inv U; reflexivity);
  (destruct H as [H | H]; [discriminate H | ]); destruct sg; try discriminate H; inv U; f_equal.
  + assert (P: Int.unsigned i <> 0) by (intros X; apply Q; rewrite <- (Int.repr_unsigned i), X; reflexivity).
    pose proof (Int.unsigned_range i) as R.
    destruct op; try discriminate; simpl; unfold Int.ltu; rewrite Int.unsigned_zero;
    match goal with |- context [zlt ?x ?y] => destruct (zlt x y) end; simpl; auto; lia.
  + assert (P: Int64.unsigned i <> 0) by (intros X; apply Q; rewrite <- (Int64.repr_unsigned i), X; reflexivity).
    pose proof (Int64.unsigned_range i) as R.
    destruct op; try discriminate; simpl; unfold Int64.ltu; rewrite Int64.unsigned_zero;
    match goal with |- context [zlt ?x ?y] => destruct (zlt x y) end; simpl; auto; lia.
- match goal with X: any_answer _ _ _ _ _ _ |- _ => destruct X as [PV [_ D]] end.
  destruct PV as [PV | PV]; [ | destruct v2; try contradiction; discriminate N]. destruct v1; try contradiction.
  eexists _, true. split; [eassumption | split; [reflexivity | ]]. intros [H | H]; [discriminate H | ].
  rewrite D by auto. apply null_tells in N. apply zero_value_right in N.
  destruct op; try discriminate; simpl; unfold less_answer; rewrite H, N; reflexivity.
Qed.

Section RIGHT.

Variables (I: ids) (F: facts) (le: temp_env).
Hypothesis TY: typed I le.
Hypothesis HO: holds F le.

Lemma truth_by_right: forall lk, (forall x b v, lk x = Some b -> le!x = Some v -> says b v) ->
  forall a b, truth_by I F lk a = Some b -> forall ge e m v, Loose.eval_expr ge e le m a v -> says b v.
Proof.
  intros lk L. induction a; intros bb T ge e m v0 E; cbn [truth_by] in T; try discriminate.
- inv T. inv E; [reflexivity | no_place].
- inv T. inv E; [reflexivity | no_place].
- inv E; [eapply L; eauto | no_place].
- destruct u; try discriminate T.
  + destruct (scalar (typeof a)) eqn:SC; try discriminate T. destruct (truth_by I F lk a) as [b1 | ]; inv T. inv E; [ | no_place].
    match goal with X: Loose.eval_expr _ _ _ _ a _ |- _ => specialize (IHa _ eq_refl _ _ _ _ X) end.
    match goal with X: sem_unary_operation _ _ _ _ = _ |- _ => simpl in X; unfold sem_notbool in X; destruct (bool_val _ _ _) as [b2 | ] eqn:B; inv X end.
    apply bool_tells in B; auto. rewrite (says_tells _ _ _ IHa B). apply tells_says, tells_bool.
  + destruct (small (typeof a)) eqn:SC; try discriminate T. inv E; [ | no_place].
    match goal with X: Loose.eval_expr _ _ _ _ a _ |- _ => specialize (IHa _ T _ _ _ _ X) end.
    match goal with X: sem_unary_operation _ _ _ _ = _ |- _ => rename X into U end.
    destruct (typeof a) as [ | [] [] ? | | | | | | | ]; try discriminate SC; destruct v1; try discriminate U; inv U; simpl in *; rewrite neg_zero; auto.
- destruct (is_zero a2 && scalar (typeof a1) && scalar (typeof a2) && (is_equality b || whole (typeof a1) && whole (typeof a2))) eqn:G;
    [ | simpl in T; eapply recall_right; eauto].
  destruct (compared b _ (truth_by I F lk a1)) as [r | ] eqn:CO; [ | simpl in T; eapply recall_right; eauto]. inv T.
  repeat (apply andb_true_iff in G; destruct G as [G ?]).
  match goal with X: _ || _ = true |- _ => rename X into G4 end.
  unfold compared in CO. destruct (truth_by I F lk a1) as [t1 | ]; [ | discriminate].
  destruct (is_equality b) eqn:EQ.
  + destruct (equal_loose _ _ _ _ _ _ _ _ _ E) as (w & b1 & E1 & T1 & ->); auto.
    rewrite (says_tells _ _ _ (IHa1 _ eq_refl _ _ _ _ E1) T1). inv CO. apply tells_says, tells_bool.
  + simpl in G4. apply andb_true_iff in G4. destruct G4 as [S1 S2]. destruct (comparing b) eqn:CM; [ | discriminate]. cbn [andb] in CO.
    destruct (order_loose _ _ _ _ _ _ _ _ _ E) as (w & b1 & E1 & T1 & W); auto.
    pose proof (says_tells _ _ _ (IHa1 _ eq_refl _ _ _ _ E1) T1). subst b1.
    destruct (negb t1 || _) eqn:Q in CO; inv CO. rewrite W; [apply tells_says, tells_bool | ].
    apply orb_true_iff in Q. destruct Q as [Q | Q]; [left; apply negb_true_iff; auto | auto].
- destruct (keeps (typeof a) t) eqn:K; try discriminate T. inv E; [ | no_place].
  match goal with X: Loose.eval_expr _ _ _ _ a _, Y: sem_cast _ _ _ _ = _ |- _ => specialize (IHa _ T _ _ _ _ X); destruct (cast_keeps _ _ _ _ _ Y K) as (b1 & B1 & B2) end.
  rewrite <- (says_tells _ _ _ IHa B1). apply tells_says. auto.
Qed.

Lemma look_right: forall n x b v, look I F n x = Some b -> le!x = Some v -> says b v.
Proof.
  assert (DI: forall x b v, find F (name x) = Some b -> le!x = Some v -> says b v).
  { intros * FI E. apply find_in, HO in FI. eapply (FI (Build_genv (Genv.empty_genv fundef type nil) (PTree.empty _)) empty_env Mem.empty). constructor. auto. }
  induction n as [ | n IH]; intros x b v L E; simpl in L; destruct (find F (name x)) as [b1 | ] eqn:FI; try discriminate; try (inv L; eapply DI; eauto; fail).
  destruct (copied F x) as [a | ] eqn:C; try discriminate. apply copied_in, HO in C. destruct (C _ E) as (ge & e & m & EV).
  match goal with X: truth_by _ _ _ _ = _ |- _ => exact (truth_by_right _ IH _ _ X _ _ _ _ EV) end.
Qed.

Theorem truth_right: forall a b, truth I F a = Some b -> forall ge e m v, Loose.eval_expr ge e le m a v -> says b v.
Proof. unfold truth. intros * T. eapply truth_by_right; eauto using look_right. Qed.

Definition sure (f: fact) : Prop :=
  fact_holds le f /\ match f with known (Etempvar x _) b => exists v, le!x = Some v /\ tells v b | _ => True end.

Lemma noted_right: forall a b ge e m v, Loose.eval_expr ge e le m a v -> tells v b -> (forall x ty, a <> Etempvar x ty) ->
  forall f, In f (noted I a b) -> sure f.
Proof.
  unfold noted. intros * E T NT f IN. destruct (steady I a) eqn:S; try contradiction.
  assert (D: f = known a b -> sure f).
  { intros ->. split; [ | destruct a; auto; exfalso; eapply NT; eauto].
    intros ge1 e1 m1 v1 E1. pose proof (steady_one _ _ TY _ S _ _ _ _ E) as O. rewrite (O _ _ _ _ E1). apply tells_says; auto. }
  destruct a; try (simpl in IN; destruct IN as [<- | []]; auto; fail).
  destruct (opposite b0) as [op' | ] eqn:OP; destruct IN as [<- | []]; auto. clear D. split; [ | exact Logic.I].
  destruct (opposite_right _ _ _ _ _ _ _ _ _ _ _ S OP E) as (r & E' & ->).
  assert (b = negb r) by (destruct r; exact T). subst b. rewrite negb_involutive.
  intros ge1 e1 m1 v1 E1. pose proof (steady_one _ _ TY (Ebinop op' a1 a2 t)) as O. rewrite <- (steady_opposite I b0 op') in O by (destruct b0; inv OP; reflexivity). specialize (O S _ _ _ _ E'). rewrite (O _ _ _ _ E1). apply tells_says, tells_bool.
Qed.

Lemma derive_right: forall a b ge e m v, Loose.eval_expr ge e le m a v -> tells v b -> forall f, In f (derive I a b) -> sure f.
Proof.
  induction a; intros bb ge e m v0 E T fa IN;
  try (cbn [derive] in IN; eapply noted_right in IN; eauto; intros; discriminate); cbn [derive] in IN.
- destruct IN as [<- | []]. inv E; [ | no_place]. split; [ | simpl; eauto].
  intros ge1 e1 m1 v1 E1. inv E1; [ | no_place]. assert (v1 = v0) by congruence. subst. apply tells_says; auto.
- destruct u; try (eapply noted_right in IN; eauto; intros; discriminate). destruct (scalar (typeof a)) eqn:SC; try contradiction.
  inv E; [ | no_place]. match goal with X: sem_unary_operation _ _ _ _ = _ |- _ => simpl in X; unfold sem_notbool in X; destruct (bool_val _ _ _) as [b2 | ] eqn:B; inv X end.
  apply bool_tells in B; auto. assert (bb = negb b2) by (destruct b2; exact T). subst bb. rewrite negb_involutive in IN. eauto.
- apply in_app_or in IN. destruct IN as [IN | IN]; [eapply noted_right in IN; eauto; intros; discriminate | ].
  destruct (is_zero a2 && scalar (typeof a1) && scalar (typeof a2)) eqn:G; try contradiction. repeat (apply andb_true_iff in G; destruct G as [G ?]).
  destruct (is_equality b) eqn:EQ.
  + destruct (equal_loose _ _ _ _ _ _ _ _ _ E) as (w & b1 & E1 & T1 & ->); auto.
    assert (bb = equal_to b b1) by (destruct (equal_to b b1); exact T). subst bb. rewrite equal_twice in IN. eauto.
  + destruct (comparing b && whole (typeof a1) && whole (typeof a2)) eqn:S; try contradiction. apply andb_true_iff in S. destruct S as [S S2]. apply andb_true_iff in S. destruct S as [CM S1].
    destruct (order_loose _ _ _ _ _ _ _ _ _ E) as (w & b1 & E1 & T1 & W); auto.
    destruct (eqb bb (ordered b false)) eqn:Q1; cbn [negb] in IN.
    * destruct (without_sign (typeof a1) (typeof a2)) eqn:NS; [ | contradiction]. cbn [andb] in IN.
      destruct (eqb bb (ordered b true)) eqn:Q2; [contradiction | ]. cbn [negb] in IN. rewrite W in T by auto.
      assert (bb = ordered b b1) by (destruct (ordered b b1); exact T). subst bb. destruct b1; [rewrite eqb_reflx in Q2; discriminate | eauto].
    * destruct b1; [eauto | ]. rewrite W in T by auto.
      assert (bb = ordered b false) by (destruct (ordered b false); exact T). subst bb. rewrite eqb_reflx in Q1. discriminate.
- destruct (keeps (typeof a) t) eqn:K; try contradiction. inv E; [ | no_place].
  match goal with X: sem_cast _ _ _ _ = _ |- _ => destruct (cast_keeps _ _ _ _ _ X K) as (b1 & B1 & B2) end.
  rewrite (says_tells _ _ _ (tells_says _ _ B2) T) in IN. eauto.
Qed.

Lemma passed_right: forall l, (forall f, In f l -> sure f) -> forall f, In f (passed_on I F l) -> sure f.
Proof.
  unfold passed_on. intros l S f IN. apply in_flat_map in IN. destruct IN as (g & J & IN). apply S in J. destruct J as [_ J].
  destruct g as [[] b | ]; try contradiction. destruct (copied F _) as [a | ] eqn:C; try contradiction. destruct J as (v & E & T).
  apply copied_in, HO in C. destruct (C _ E) as (ge & e & m & EV). eapply derive_right; eauto.
Qed.

Lemma taught_right: forall a b ge e m v, Loose.eval_expr ge e le m a v -> tells v b -> holds (taught I F a b ++ F) le.
Proof.
  intros * E T f IN. apply in_app_or in IN. destruct IN as [IN | IN]; auto. unfold taught in IN. cbv zeta in IN.
  pose proof (derive_right _ _ _ _ _ _ E T) as D. pose proof (passed_right _ D) as D2. pose proof (passed_right _ D2) as D3.
  repeat (apply in_app_or in IN; destruct IN as [IN | IN]); [apply D | apply D2 | apply D3]; auto.
Qed.

End RIGHT.

Lemma settled_right: forall I F le, typed I le -> holds F le -> holds (settled I F) le.
Proof.
  unfold settled. intros * TY HO f IN. apply in_flat_map in IN. destruct IN as (g & J & IN). destruct g as [ | x a]; try contradiction.
  destruct (find F (name x)); try contradiction. destruct (truth I F a) as [b | ] eqn:T; [ | contradiction]. destruct IN as [<- | []].
  intros ge e m v E. inv E; [ | no_place]. match goal with X: le!x = Some v |- _ => destruct (HO _ J _ X) as (ge1 & e1 & m1 & EV) end.
  eapply truth_right; eauto.
Qed.

Theorem learned_right: forall I F le, typed I le -> holds F le ->
  forall a b ge e m v, Loose.eval_expr ge e le m a v -> tells v b -> holds (learned I F a b ++ F) le.
Proof.
  intros * TY HO a b ge e m v E T. pose proof (taught_right _ _ _ TY HO _ _ _ _ _ _ E T) as H. pose proof (settled_right _ _ _ TY H) as H2.
  unfold learned. intros f IN. apply in_app_or in IN. destruct IN as [IN | IN]; auto. apply in_app_or in IN. destruct IN as [IN | IN]; auto.
  apply H, in_or_app. auto.
Qed.
(** ** When variables change *)

Fixpoint temps_of (a: expr) : list ident :=
  match a with
  | Etempvar x _ => x :: nil
  | Ederef a _ | Eaddrof a _ | Eunop _ a _ | Ecast a _ | Efield a _ _ => temps_of a
  | Ebinop _ a b _ => temps_of a ++ temps_of b
  | _ => nil
  end.

Definition about (f: fact) : list ident := match f with known a _ => temps_of a | same x a => x :: temps_of a end.

Definition listed (x: ident) (l: list ident) : bool := existsb (Pos.eqb x) l.

Definition drop (x: ident) (F: facts) : facts := filter (fun f => negb (listed x (about f))) F.
Definition forget (o: option ident) (F: facts) : facts := match o with Some x => drop x F | None => F end.
Definition learn (o: option ident) (b: bool) (F: facts) : facts := match o with Some x => known (name x) b :: F | None => F end.

(** Setting [o] leaves these facts alone. *)

Definition spares (o: option ident) (F: facts) : bool :=
  match o with Some x => forallb (fun f => negb (listed x (about f))) F | None => true end.

(** Values of which it matters where they come from. *)

Fixpoint relates (a: expr) : bool :=
  match a with
  | Etempvar _ _ => true
  | Ecast a _ => relates a
  | Eunop Onotbool _ _ => true
  | Ebinop op _ _ _ => comparing op
  | _ => false
  end.

Definition after_set (I: ids) (F: facts) (x: ident) (a: expr) : facts :=
  match truth I F a with
  | Some b => known (name x) b :: drop x F
  | None => if relates a && negb (listed x (temps_of a)) then same x a :: drop x F else drop x F
  end.

Lemma listed_not: forall x l, listed x l = false -> forall y, In y l -> y <> x.
Proof.
  unfold listed. intros * L y J ->. enough (existsb (Pos.eqb x) l = true) by congruence. apply existsb_exists. exists x. split; auto. apply Pos.eqb_refl.
Qed.

Lemma eval_agree: forall ge e m le le',
  (forall a v, Loose.eval_expr ge e le m a v -> (forall x, In x (temps_of a) -> le'!x = le!x) -> Loose.eval_expr ge e le' m a v)
  /\ (forall a b o bf, Loose.eval_lvalue ge e le m a b o bf -> (forall x, In x (temps_of a) -> le'!x = le!x) -> Loose.eval_lvalue ge e le' m a b o bf).
Proof.
  intros. apply eval_expr_lvalue_ind; intros; simpl in *;
  try (econstructor; eauto using in_or_app; fail).
- constructor. rewrite H0; auto.
Qed.

Lemma holds_agree: forall F le le', holds F le -> (forall f, In f F -> forall x, In x (about f) -> le'!x = le!x) -> holds F le'.
Proof.
  intros * H A f IN. specialize (H _ IN). specialize (A _ IN). destruct f as [a b | x a]; simpl in *.
- intros ge e m v E. eapply (H ge e m). eapply (proj1 (eval_agree _ _ _ le' le)); eauto. intros. symmetry. auto.
- intros v E. rewrite A in E by auto. destruct (H _ E) as (ge & e & m & EV). exists ge, e, m. eapply (proj1 (eval_agree _ _ _ le le')); eauto.
Qed.

Lemma holds_app: forall F G le, holds F le -> holds G le -> holds (F ++ G) le.
Proof. intros * H1 H2 f IN. apply in_app_or in IN. destruct IN; auto. Qed.

Lemma holds_none: forall le, holds nil le.
Proof. intros le f []. Qed.

Lemma holds_drop: forall F le x v, holds F le -> holds (drop x F) (PTree.set x v le).
Proof.
  intros * H. eapply holds_agree; [intros f IN; apply filter_In in IN; apply H; tauto | ].
  intros f IN y J. apply filter_In in IN. destruct IN as [_ IN]. apply negb_true_iff in IN. rewrite PTree.gso; auto. eapply listed_not; eauto.
Qed.

Lemma holds_forget: forall F le o v, holds F le -> holds (forget o F) (set_opttemp o v le).
Proof. intros. destruct o; simpl; auto using holds_drop. Qed.

Lemma holds_spared: forall F le o v, holds F le -> spares o F = true -> holds F (set_opttemp o v le).
Proof.
  intros * H S. destruct o as [x | ]; simpl; auto. simpl in S. rewrite forallb_forall in S. eapply holds_agree; eauto.
  intros f IN y J. apply S, negb_true_iff in IN. rewrite PTree.gso; auto. eapply listed_not; eauto.
Qed.

Lemma known_name: forall x v b le, says b v -> fact_holds (PTree.set x v le) (known (name x) b).
Proof.
  intros * S ge e m w E. inv E; [ | no_place]. match goal with X: _ = Some w |- _ => rewrite PTree.gss in X; inv X end. auto.
Qed.

Lemma holds_learn: forall F o b v le, holds F le -> says b v -> holds (learn o b (forget o F)) (set_opttemp o v le).
Proof. intros * H S. destruct o as [x | ]; simpl; auto. intros f [<- | IN]; [apply known_name; auto | eapply holds_drop; eauto]. Qed.

Lemma holds_after: forall I F le x a ge e m v, typed I le -> holds F le -> Loose.eval_expr ge e le m a v -> holds (after_set I F x a) (PTree.set x v le).
Proof.
  unfold after_set. intros * TY H E. destruct (truth I F a) as [b | ] eqn:T.
- intros f [<- | IN]; [apply known_name; eapply truth_right; eauto | eapply holds_drop; eauto].
- destruct (relates a && negb (listed x (temps_of a))) eqn:R; [ | apply holds_drop; auto].
  apply andb_true_iff in R. destruct R as [_ R]. apply negb_true_iff in R.
  intros f [<- | IN]; [ | eapply holds_drop; eauto]. intros w W. rewrite PTree.gss in W. inv W. exists ge, e, m.
  eapply (proj1 (eval_agree _ _ _ le _)); eauto. intros y J. apply PTree.gso. eapply listed_not; eauto.
Qed.

(** The facts that stay true while a piece of code runs that only sets the variables [l]. *)

Definition staying (l: list ident) (F: facts) : facts := filter (fun f => negb (existsb (fun x => listed x (about f)) l)) F.

Definition part_of (F G: facts) : bool := forallb (fun f => existsb (fun g => if fact_eq f g then true else false) G) F.

Lemma part_holds: forall F G le, part_of F G = true -> holds G le -> holds F le.
Proof.
  unfold part_of. intros * P H f IN. rewrite forallb_forall in P. apply P, existsb_exists in IN. destruct IN as (g & J & E). destruct (fact_eq f g); [subst; auto | discriminate].
Qed.
