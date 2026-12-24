(** * Comparing addresses

  [overlap] is the test that Canon-C's [mem_copy] does first: do two pieces of memory overlap?
  It compares pointers as numbers. In CompCert's semantics, a run stops at that comparison
  ([no_value]). In the runs that Verown's theorems are about, it goes on, and [overlap] returns
  both 0 and 1 ([both_answers]). So the theorems cover the code after such a call. *)

From compcert Require Import Coqlib Maps AST Integers Values Memory Globalenvs Events Smallstep.
From compcert Require Import Ctypes Cop Clight Clightdefs.
From Verown Require Import Loose.
From VerownTests Require Import overlap.

Definition comparison := Ebinop Ole (Etempvar _ua tulong) (Etempvar _ub tulong) tint.

Theorem no_value: forall ge e le m b1 o1 b2 o2 v,
  le!_ua = Some (Vptr b1 o1) -> le!_ub = Some (Vptr b2 o2) -> ~ Clight.eval_expr ge e le m comparison v.
Proof.
  intros * A B EV. inv EV; [ | match goal with X: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
  repeat match goal with
  | X: Clight.eval_expr _ _ _ _ (Etempvar _ _) _ |- _ => inv X
  | X: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X
  end.
  rewrite A in *. rewrite B in *.
  repeat match goal with X: Some _ = Some _ |- _ => inv X end. discriminate.
Qed.

Ltac value :=
  repeat first [ reflexivity | eapply Clight.eval_Etempvar | eapply Clight.eval_Econst_int | eapply Clight.eval_Econst_long
               | eapply Clight.eval_Eunop | eapply Clight.eval_Ebinop | eapply Clight.eval_Ecast ].

Ltac go := eapply star_step with (t1 := E0) (t2 := E0); [ | | reflexivity].
Ltac plain_step := go; [apply step2_loose; unfold step2 | ].

Theorem both_answers: forall ge b1 o1 b2 o2 n k m (yes: bool),
  Mem.weak_valid_pointer m b1 (Ptrofs.unsigned o1) = true ->
  Mem.weak_valid_pointer m b2 (Ptrofs.unsigned o2) = true ->
  n <> Int64.zero -> is_call_cont k ->
  star loose_step ge (Callstate (Internal f_overlap) (Vptr b1 o1 :: Vptr b2 o2 :: Vlong n :: nil) k m) E0
    (Returnstate (Val.of_bool yes) k m).
Proof.
  intros * V1 V2 NZ KC.
  assert (LT: exists d, Int64.ltu d n = yes).
  { exists (if yes then Int64.zero else Int64.mone). unfold Int64.ltu. destruct yes.
    - rewrite Int64.unsigned_zero. apply zlt_true. pose proof (Int64.unsigned_range n).
      destruct (Z.eq_dec (Int64.unsigned n) 0) as [E | E]; [ | lia].
      exfalso. apply NZ. rewrite <- (Int64.repr_unsigned n), E. reflexivity.
    - rewrite Int64.unsigned_mone. apply zlt_false. pose proof (Int64.unsigned_range n). lia. }
  destruct LT as (d & LT).
  plain_step.
  { eapply step_internal_function. eapply function_entry2_intro.
    - constructor.
    - cbn. repeat (constructor; [cbn; intuition discriminate | ]). constructor.
    - intros x y X Y. cbn in X, Y. intuition (subst; discriminate).
    - constructor.
    - reflexivity. }
  cbn [fn_body f_overlap].
  plain_step. { constructor. }
  plain_step. { constructor. }
  plain_step. { constructor. }
  plain_step. { eapply step_ifthenelse; [value; cbn; unfold sem_notbool, bool_val; cbn; rewrite V1; reflexivity | reflexivity]. }
  cbv iota.
  plain_step. { eapply step_set, Clight.eval_Ecast; [eapply Clight.eval_Eunop; [value | ] | ].
    - cbn. unfold sem_notbool, bool_val; cbn. rewrite V2. reflexivity.
    - reflexivity. }
  plain_step. { constructor. }
  plain_step. { eapply step_ifthenelse; [value | reflexivity]. }
  cbv iota.
  plain_step.
  { eapply step_set, Clight.eval_Ecast; [eapply Clight.eval_Ebinop; [value | value | ] | ].
    - exact (f_equal (fun x => Some (Val.of_bool x)) (Int64.eq_false _ _ NZ)).
    - reflexivity. }
  plain_step. { constructor. }
  plain_step. { eapply step_ifthenelse; [value | reflexivity]. }
  cbv iota.
  plain_step. { constructor. }
  plain_step. { constructor. }
  plain_step. { eapply step_set. value. }
  plain_step. { constructor. }
  plain_step. { constructor. }
  plain_step. { eapply step_set. value. }
  plain_step. { constructor. }
  plain_step. { constructor. }
  (* the comparison: take the answer "yes" *)
  go.
  { eapply loose_state.
    - eapply in_if, reads_answer with (v := Vtrue);
        [apply reads_same | value | apply reads_same | value | reflexivity | split; [left; exact I | auto] | reflexivity].
    - eapply step_ifthenelse; [value | reflexivity]. }
  cbv iota.
  (* the difference: take the number [d] *)
  go.
  { eapply loose_state.
    - eapply in_set, reads_cast, reads_binop; [ | apply reads_same].
      eapply reads_answer with (v := Vlong d);
        [apply reads_same | value | apply reads_same | value | reflexivity | split; [left; exact I | eauto] | reflexivity].
    - eapply step_set with (v := Val.of_bool yes). eapply Clight.eval_Ecast; [eapply Clight.eval_Ebinop; [value | value | ] | ].
      + exact (f_equal (fun x => Some (Val.of_bool x)) LT).
      + destruct yes; reflexivity. }
  plain_step. { constructor. }
  plain_step. { eapply step_return_1 with (v' := Val.of_bool yes); [value | destruct yes; reflexivity | reflexivity]. }
  destruct k; try contradiction; apply star_refl.
Qed.
