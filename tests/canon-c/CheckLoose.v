(** * Comparing addresses

  [overlap] is the test that Canon-C's [mem_copy] does first: do two pieces of memory overlap?
  It compares pointers as numbers. In CompCert's semantics, a run stops at that comparison
  ([no_value]). In the runs that Verown's theorems are about, it goes on, whatever [answer] says about the comparison. [overlap] then subtracts the smaller address from the
  larger one, and what it returns depends on the number that [computed] gives for that ([overlap_goes_on]). So the theorems cover the code after such a call. *)

From compcert Require Import Coqlib Maps AST Integers Values Memory Globalenvs Events Smallstep.
From compcert Require Import Ctypes Cop Clight Clightdefs.
From Verown Require Import Loose Conditions.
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

Theorem overlap_goes_on: forall ge b1 o1 b2 o2 n k m d1 d2,
  Mem.weak_valid_pointer m b1 (Ptrofs.unsigned o1) = true ->
  Mem.weak_valid_pointer m b2 (Ptrofs.unsigned o2) = true ->
  n <> Int64.zero -> is_call_cont k ->
  computed Osub tulong tulong (Vptr b2 o2) (Vptr b1 o1) = Vlong d1 -> computed Osub tulong tulong (Vptr b1 o1) (Vptr b2 o2) = Vlong d2 ->
  exists first_is_less: bool,
  star loose_step ge (Callstate (Internal f_overlap) (Vptr b1 o1 :: Vptr b2 o2 :: Vlong n :: nil) k m) E0
    (Returnstate (Val.of_bool (Int64.ltu (if first_is_less then d1 else d2) n)) k m).
Proof.
  intros * V1 V2 NZ KC D1 D2.
  destruct (decided_bool Ole eq_refl tulong tulong (Vptr b1 o1) (Vptr b2 o2)) as (z & D). exists z.
  set (yes := Int64.ltu (if z then d1 else d2) n).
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
  (* the comparison *)
  destruct z.
  all: go;
  [ eapply loose_state;
    [ match type of D with _ = Val.of_bool ?z =>
        eapply in_if, reads_answer with (v := Val.of_bool z);
          [apply reads_same | value | apply reads_same | value | reflexivity
           | rewrite <- D; apply answered; [reflexivity | left; exact I] | reflexivity] end
    | apply step2_full; eapply step_ifthenelse; [value | reflexivity] ]
  | cbv iota ].
  (* the difference *)
  all: go;
  [ eapply loose_state;
    [ eapply in_set, reads_cast, reads_binop; [ | apply reads_same];
      match type of D with _ = Val.of_bool ?z => eapply reads_answer with (v := Vlong (if z then d1 else d2)) end;
        [apply reads_same | value | apply reads_same | value | reflexivity
         | split; [left; exact I | split; [eauto | symmetry; assumption]] | reflexivity]
    | apply step2_full; eapply step_set with (v := Val.of_bool yes); eapply Clight.eval_Ecast; [eapply Clight.eval_Ebinop; [value | value | ] | ];
      [ exact (eq_refl (Some (Val.of_bool yes))) | destruct yes; reflexivity ] ]
  | go; [apply step2_loose; unfold step2; constructor | ];
    go; [apply step2_loose; unfold step2; eapply step_return_1 with (v' := Val.of_bool yes); [value | destruct yes; reflexivity | reflexivity] | ] ].
  all: destruct k; try contradiction; apply star_refl.
Qed.

(** *** An aligned pointer

  After [q = (char * ) (((uintptr_t) p + 15) & ~15)], [q] is what [computed] gives, and that can be any pointer to the block of [p]. So the theorems are about runs that go on and use it.
  CompCert's semantics stops at the addition. *)

Definition align_16 (p: ident) : expr :=
  Ecast (Ebinop Oand
           (Ebinop Oadd (Ecast (Etempvar p (tptr tschar)) tulong) (Econst_int (Int.repr 15) tint) tulong)
           (Eunop Onotint (Ecast (Econst_int (Int.repr 15) tint) tulong) tulong) tulong) (tptr tschar).

Theorem aligned_goes_on: forall ge f p q k e le m b o o1 o', le!p = Some (Vptr b o) ->
  computed Oadd tulong tint (Vptr b o) (Vint (Int.repr 15)) = Vptr b o1 ->
  computed Oand tulong tulong (Vptr b o1) (Vlong (Int64.not (Int64.repr 15))) = Vptr b o' ->
  loose_step ge (State f (Sset q (align_16 p)) k e le m) E0
    (State f Sskip k e (PTree.set q (Vptr b o') le) m).
Proof.
  intros * LP C1 C2.
  assert (EP: Clight.eval_expr ge e le m (Ecast (Etempvar p (tptr tschar)) tulong) (Vptr b o))
    by (econstructor; [constructor; exact LP | reflexivity]).
  assert (SH: forall a ty b1 o1 o2, Clight.eval_expr ge e le m a (Vptr b1 o1) ->
    Clight.eval_expr ge e le m (shifted a (Ptrofs.to_int64 (Ptrofs.sub o2 o1)) ty) (Vptr b1 o2)).
  { intros. unfold shifted. econstructor; [constructor; constructor; eauto | constructor | ].
    simpl. unfold sem_add, sem_add_ptr_long. simpl. rewrite Ptrofs.mul_commut, Ptrofs.mul_one, Ptrofs.of_int64_to_int64 by reflexivity.
    rewrite Ptrofs.sub_add_opp, (Ptrofs.add_commut o2), <- Ptrofs.add_assoc, Ptrofs.add_neg_zero, Ptrofs.add_zero_l. reflexivity. }
  eapply loose_state.
- apply in_set, reads_cast. eapply reads_pointer with (v := Vptr b o') (n := Ptrofs.to_int64 (Ptrofs.sub o' o1)).
  + eapply reads_pointer with (v := Vptr b o1) (n := Ptrofs.to_int64 (Ptrofs.sub o1 o));
      [constructor | exact EP | constructor | constructor | reflexivity | simpl; left; reflexivity | apply SH; exact EP | ].
    split; [left; exact I | split; [right; exists b, o, o1; split; [left; reflexivity | reflexivity] | symmetry; exact C1]].
  + apply SH. exact EP.
  + constructor.
  + econstructor; [econstructor; [constructor | reflexivity] | reflexivity].
  + reflexivity.
  + simpl; left; reflexivity.
  + apply SH, SH, EP.
  + split; [left; exact I | split; [right; exists b, o1, o'; split; [left; reflexivity | reflexivity] | symmetry; exact C2]].
- apply step2_full. constructor. econstructor; [apply SH, SH, EP | reflexivity].
Qed.

(** A call with more arguments than the function's type lists, such as [printf("%d", x)]. CompCert's semantics has no step
  there, and [full_step] has one. *)

Example more_arguments_stuck: forall ge f o a ty res cc a1 a2 k e le m t s, typeof a = Tfunction (ty :: nil) res cc ->
  ~ Clight.step2 ge (State f (Scall o a (a1 :: a2 :: nil)) k e le m) t s.
Proof.
  intros * TA ST. unfold Clight.step2 in ST. inversion ST; subst; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end).
  match goal with X: classify_fun _ = _ |- _ => rewrite TA in X; simpl in X; inversion X; subst end.
  match goal with X: Clight.eval_exprlist _ _ _ _ _ _ _ |- _ => inversion X; subst end.
  match goal with X: Clight.eval_exprlist _ _ _ _ (_ :: nil) nil _ |- _ => inversion X end.
Qed.

Example more_arguments_go_on: forall ge f o a ty res cc a1 a2 ty2 v1 w1 v2 w2 vf ef k e le m,
  typeof a = Tfunction (ty :: nil) res cc -> cc_vararg cc <> None ->
  Clight.eval_expr ge e le m a vf -> Genv.find_funct ge vf = Some (External ef (ty :: nil) res cc) ->
  Clight.eval_expr ge e le m a1 v1 -> sem_cast v1 (typeof a1) ty m = Some w1 ->
  Clight.eval_expr ge e le m a2 v2 -> sem_cast v2 (typeof a2) ty2 m = Some w2 ->
  full_step ge (State f (Scall o a (a1 :: a2 :: nil)) k e le m) E0
    (Callstate (External ef (ty :: nil) res cc) (w1 :: w2 :: nil) (Kcall o f e le k) m).
Proof.
  intros * TA VA EF FF E1 C1 E2 C2.
  apply (full_call ge f o a _ k e le m (ty :: nil) res cc (ty2 :: nil) vf (w1 :: w2 :: nil) (External ef (ty :: nil) res cc));
    [rewrite TA; reflexivity | exact EF | | exact FF | reflexivity | right; exact VA].
  repeat (econstructor; eauto).
Qed.

(** *** A bit-field in new memory

  In memory that has just been allocated, no number has a value. CompCert's semantics has no step at [h.owns = n;] there ([new_bits_stuck]), and the runs of the theorems go on ([new_bits_go_on]).
  Both are about any bit-field that lies in the memory. *)

Example new_bits_stuck: forall ce ty m lo hi m1 b ofs sz sg pos width v m2, Mem.alloc m lo hi = (m1, b) ->
  ~ Clight.assign_loc ce ty m1 b ofs (Bits sz sg pos width) v m2.
Proof.
  intros * A X. inv X. match goal with X: Cop.store_bitfield _ _ _ _ _ _ _ _ _ _ |- _ => inv X end.
  match goal with X: Mem.loadv _ _ _ = Some _ |- _ => simpl in X; destruct (zle _ _); [ | discriminate X]; apply (Mem.load_alloc_same _ _ _ _ _ A) in X; discriminate X end.
Qed.

Theorem new_bits_go_on: forall ge f a1 a2 k e le m lo hi m1 b ofs sz sg1 attr sg pos width v n, Mem.alloc m lo hi = (m1, b) ->
  Clight.eval_lvalue ge e le m1 a1 b ofs (Bits sz sg pos width) -> typeof a1 = Tint sz sg1 attr ->
  Clight.eval_expr ge e le m1 a2 v -> sem_cast v (typeof a2) (typeof a1) m1 = Some (Vint n) ->
  lo <= Ptrofs.unsigned ofs -> Ptrofs.unsigned ofs + size_chunk (chunk_for_carrier sz) <= hi -> Ptrofs.unsigned ofs + size_chunk (chunk_for_carrier sz) <= Ptrofs.modulus ->
  (align_chunk (chunk_for_carrier sz) | Ptrofs.unsigned ofs) ->
  0 <= pos -> 0 < width <= bitsize_intsize sz -> pos + width <= bitsize_carrier sz -> sg1 = (if zlt width (bitsize_intsize sz) then Signed else sg) ->
  exists m2, loose_step ge (State f (Sassign a1 a2) k e le m1) E0 (State f Sskip k e le m2).
Proof.
  intros * A LV T EV C LO HI MO AL P W L SG.
  assert (PE: forall o, Ptrofs.unsigned ofs <= o < Ptrofs.unsigned ofs + size_chunk (chunk_for_carrier sz) -> Mem.perm m1 b o Cur Freeable) by (intros; eapply Mem.perm_alloc_2; eauto; lia).
  destruct (Mem.range_perm_loadbytes m1 b (Ptrofs.unsigned ofs) (size_chunk (chunk_for_carrier sz))) as [old LB].
  { intros o O. eapply Mem.perm_implies; [apply PE; exact O | constructor]. }
  assert (N: exists c, carrier_in (chunk_for_carrier sz) m1 (Vptr b ofs) c).
  { assert (U: forall x, In x old -> x = Undef) by (intros x; eapply Mem.loadbytes_alloc_same; eauto). pose proof (Mem.loadbytes_length _ _ _ _ _ LB) as LE.
    assert (F: list_forall2 filled old (repeat Byte.zero (length old))).
    { clear - U. induction old; simpl; constructor; [rewrite (U a) by (left; auto); constructor | apply IHold; intros; apply U; right; auto]. }
    destruct sz; simpl in LE; change (Z.to_nat _) with 1%nat in LE || change (Z.to_nat _) with 2%nat in LE || change (Z.to_nat _) with 4%nat in LE;
      rewrite LE in F; eexists; eapply carrier_new; eauto; reflexivity. }
  destruct N as [c N].
  destruct (Mem.valid_access_store m1 (chunk_for_carrier sz) b (Ptrofs.unsigned ofs) (Vint (Int.bitfield_insert (first_bit sz pos width) width c n))) as [m2 ST].
  { split; auto. intros o O. eapply Mem.perm_implies; [apply PE; exact O | constructor]. }
  exists m2. apply step2_loose. eapply step_assign; eauto. rewrite T. eapply assign_loc_bitfield. econstructor; eauto. simpl. rewrite zle_true by lia. exact ST.
Qed.
