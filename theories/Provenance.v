(** * Where pointer values come from

  Two sets of blocks matter here: [T], those of tracked resources, and [P], the local
  variables that may hold pointers to them. A memory is _confined_ if pointers to [T] are
  found only in [P], and pointers to [P] nowhere.

  The main result, [eval_origin], is about evaluating an expression in a confined memory:
  a pointer to [T] comes from one of the expression's [roots], and a pointer to [P] is the
  address of one of its [addrs]. *)

From Stdlib Require Import Program.Equality.
From compcert Require Import Coqlib Maps AST Integers Values Memory Memdata Globalenvs Events.
From compcert Require Import Ctypes Cop Clight.
From Verown Require Import Loose.
From Verown Require Import Numbers Ownership ClightMonitor Checker.

(** ** Pointers in memory *)

(** Block [b'] contains, at an address that can be read, a pointer to [b]. *)

Definition ptr_in (m: mem) (b' b: block) : Prop :=
  exists o ofs q n, Mem.perm m b' o Cur Readable
    /\ ZMap.get o (Mem.mem_contents m)!!b' = Fragment (Vptr b ofs) q n.

(** Memory holds finitely many pointers, so whether a block contains a pointer to another is decidable. *)

Definition unindex (p: positive) : Z :=
  match p with xH => Z0 | xO p => Zpos p | xI p => Zneg p end.

Lemma unindex_index: forall x, unindex (ZIndexed.index x) = x.
Proof. destruct x; auto. Qed.

Lemma ptr_in_dec: forall m b' b, {ptr_in m b' b} + {~ ptr_in m b' b}.
Proof.
  intros m b' b. set (c := (Mem.mem_contents m) !! b').
  set (here := fun o => Mem.perm m b' o Cur Readable /\ exists ofs q n, ZMap.get o c = Fragment (Vptr b ofs) q n).
  assert (D: forall o, {here o} + {~ here o}).
  { intros o. unfold here. destruct (Mem.perm_dec m b' o Cur Readable); [ | right; tauto].
    destruct (ZMap.get o c) as [ | | [ | | | | | b1 o1] q n] eqn:G;
    try (right; intros (_ & ? & ? & ? & X); discriminate).
    destruct (eq_block b1 b); [left; subst; eauto | right; intros (_ & ? & ? & ? & X); congruence]. }
  destruct (Exists_dec here (map (fun x => unindex (fst x)) (PTree.elements (snd c))) D) as [X | X].
- left. apply Exists_exists in X. destruct X as (o & _ & P & ofs & q & n & G). exists o, ofs, q, n. auto.
- right. intros (o & ofs & q & n & P & G). apply X. apply Exists_exists. exists o. split; [ | red; eauto].
  apply in_map_iff.
  assert (DF: fst c = Undef) by (apply Mem.contents_default).
  fold c in G. unfold ZMap.get, PMap.get in G.
  destruct ((snd c)!(ZIndexed.index o)) as [w | ] eqn:Q; [ | congruence].
  exists (ZIndexed.index o, w). split; [apply unindex_index | apply PTree.elements_correct; auto].
Defined.

Definition confined (T P: block -> Prop) (m: mem) : Prop :=
  forall b' b, ptr_in m b' b -> Mem.valid_block m b /\ ~ P b /\ (T b -> P b').

Lemma proj_value_in: forall q vl v, proj_value q vl = v -> v <> Vundef ->
  exists q' n l, vl = Fragment v q' n :: l.
Proof.
  unfold proj_value; intros q vl v H N. destruct vl as [ | [ | | w q' n] l]; try congruence.
  destruct (check_value _ _ _ _); try congruence. subst w. eauto.
Qed.

Lemma decode_ptr: forall chunk vl b ofs, decode_val chunk vl = Vptr b ofs ->
  exists q n l, vl = Fragment (Vptr b ofs) q n :: l.
Proof.
  unfold decode_val; intros chunk vl b ofs H.
  destruct (proj_bytes vl); [destruct chunk; try discriminate; unfold Val.norm_bool in H;
    match type of H with (if ?x then _ else _) = _ => destruct x | match ?x with _ => _ end = _ => destruct x end; discriminate | ].
  assert (X: forall q, Val.load_result chunk (proj_value q vl) = Vptr b ofs ->
             exists q n l, vl = Fragment (Vptr b ofs) q n :: l).
  { intros q L. destruct (proj_value q vl) eqn:V;
    try (destruct chunk; simpl in L; try discriminate; destruct Archi.ptr64; discriminate).
    assert (Vptr b0 i = Vptr b ofs)
      by (destruct chunk; simpl in L; try discriminate; destruct Archi.ptr64; congruence).
    rewrite H0 in V. apply proj_value_in in V; [ | discriminate].
    destruct V as (q' & n & l & ->). eauto. }
  destruct chunk; try discriminate; eauto; destruct Archi.ptr64; try discriminate; eauto.
Qed.

Lemma storev_store: forall chunk m b o v m',
  Mem.storev chunk m (Vptr b o) v = Some m' ->
  Mem.store chunk m b (Ptrofs.unsigned o) v = Some m'.
Proof. unfold Mem.storev; intros. destruct (zle _ _); congruence. Qed.

Lemma loadv_load: forall chunk m b o v,
  Mem.loadv chunk m (Vptr b o) = Some v -> Mem.load chunk m b (Ptrofs.unsigned o) = Some v.
Proof. unfold Mem.loadv; intros. destruct (zle _ _); congruence. Qed.

Lemma load_ptr: forall chunk m b' o b ofs,
  Mem.load chunk m b' o = Some (Vptr b ofs) -> ptr_in m b' b.
Proof.
  intros * L. pose proof (Mem.load_valid_access _ _ _ _ _ L) as [RP _].
  apply Mem.load_result in L. symmetry in L. apply decode_ptr in L.
  destruct L as (q & n & l & L).
  exists o, ofs, q, n; split.
- apply RP. destruct chunk; simpl; lia.
- destruct (size_chunk_nat chunk) eqn:SZ; simpl in L; congruence.
Qed.

Lemma encode_ptr: forall chunk v w q n, In (Fragment w q n) (encode_val chunk v) -> w = v.
Proof.
  assert (B: forall l w q n, ~ In (Fragment w q n) (inj_bytes l)).
  { intros l w q n I. unfold inj_bytes in I. apply in_map_iff in I. destruct I as (x & X & _).
    discriminate. }
  assert (U: forall k w q n, ~ In (Fragment w q n) (repeat Undef k)).
  { intros k w q n I. apply repeat_spec in I. discriminate. }
  assert (V: forall q0 v w q n, In (Fragment w q n) (inj_value q0 v) -> w = v).
  { intros q0 v w q n. unfold inj_value. generalize (size_quantity_nat q0).
    induction n0; simpl; [tauto | intros [X | X]; auto; congruence]. }
  intros chunk v w q n I. unfold encode_val in I.
  destruct v, chunk; try destruct Archi.ptr64;
  first [ eapply V; eauto; fail | exfalso; eapply B; eauto; fail | exfalso; eapply U; eauto ].
Qed.

Lemma setN_cases: forall vl p c q,
  ZMap.get q (Mem.setN vl p c) = ZMap.get q c \/ In (ZMap.get q (Mem.setN vl p c)) vl.
Proof.
  induction vl; simpl; intros; auto.
  destruct (IHvl (p + 1) (ZMap.set p a c) q) as [X | X]; auto.
  rewrite X. rewrite ZMap.gsspec. destruct ZIndexed.eq; auto.
Qed.

Lemma getN_in: forall n p c x, In x (Mem.getN n p c) ->
  exists q, p <= q < p + Z.of_nat n /\ x = ZMap.get q c.
Proof.
  induction n; simpl; intros p c x I; [tauto | ]. destruct I as [X | X].
- exists p; split; auto; lia.
- apply IHn in X. destruct X as (q & Q1 & Q2). exists q; split; auto; lia.
Qed.

(** Bytes [vl] written at [b1], from [o]. *)

Lemma written: forall m1 m2 b1 o vl,
  Mem.mem_contents m2 = PMap.set b1 (Mem.setN vl o (Mem.mem_contents m1)!!b1) (Mem.mem_contents m1) ->
  (forall b o, Mem.perm m2 b o Cur Readable -> Mem.perm m1 b o Cur Readable) ->
  forall b' b, ptr_in m2 b' b ->
  ptr_in m1 b' b \/ (b' = b1 /\ exists ofs q n, In (Fragment (Vptr b ofs) q n) vl).
Proof.
  intros * C PE b' b (x & ofs & q & n & PR & G). rewrite C, PMap.gsspec in G.
  destruct (peq b' b1).
- subst. destruct (setN_cases vl o (Mem.mem_contents m1)!!b1 x) as [X | X]; rewrite G in X.
  + left. exists x, ofs, q, n; auto.
  + right; eauto.
- left. exists x, ofs, q, n; auto.
Qed.

(** The same when everything in [b1] that can be read is overwritten. *)

Lemma overwritten: forall m1 m2 b1 o vl,
  Mem.mem_contents m2 = PMap.set b1 (Mem.setN vl o (Mem.mem_contents m1)!!b1) (Mem.mem_contents m1) ->
  (forall x, Mem.perm m2 b1 x Cur Readable -> o <= x < o + Z.of_nat (length vl)) ->
  forall b, ptr_in m2 b1 b -> exists ofs q n, In (Fragment (Vptr b ofs) q n) vl.
Proof.
  intros * C PE b (x & ofs & q & n & PR & G). rewrite C, PMap.gss in G.
  exists ofs, q, n. rewrite <- G. apply Mem.setN_in. auto.
Qed.

Lemma alloc_ptr: forall m1 lo hi m2 b1 b' b,
  Mem.alloc m1 lo hi = (m2, b1) -> ptr_in m2 b' b -> ptr_in m1 b' b.
Proof.
  intros * A (x & ofs & q & n & PR & G). pose proof A as A'.
  Local Transparent Mem.alloc. unfold Mem.alloc in A'. inv A'. simpl in G.
  rewrite PMap.gsspec in G. destruct (peq b' (Mem.nextblock m1)).
- rewrite ZMap.gi in G. discriminate.
- exists x, ofs, q, n; split; auto. eapply Mem.perm_alloc_4; eauto.
Qed.

Lemma free_ptr: forall m1 b1 lo hi m2 b' b,
  Mem.free m1 b1 lo hi = Some m2 -> ptr_in m2 b' b -> ptr_in m1 b' b.
Proof.
  intros * F (x & ofs & q & n & PR & G). exists x, ofs, q, n; split.
  eapply Mem.perm_free_3; eauto. apply Mem.free_result in F. subst m2. exact G.
Qed.

(** ** Assignments *)

(** The same for each byte: the byte at [x] of [b'] belongs to a pointer to [b]. *)

Definition ptr_at (m: mem) (b' b: block) (x: Z) : Prop :=
  exists ofs q n, Mem.perm m b' x Cur Readable
    /\ ZMap.get x (Mem.mem_contents m)!!b' = Fragment (Vptr b ofs) q n.

Lemma ptr_in_at: forall m b' b, ptr_in m b' b <-> exists x, ptr_at m b' b x.
Proof. intros. unfold ptr_in, ptr_at. split; intros (x & ofs & q & n & A); eauto 6. Qed.

(** What a stored value brings into memory. *)

Definition brings (ce: composite_env) (m: mem) (ty: type) (v: val) (b: block) : Prop :=
  if copied ty then exists b2 o2, v = Vptr b2 o2
    /\ exists y, 0 <= y < sizeof ce ty /\ ptr_at m b2 b (Ptrofs.unsigned o2 + y)
  else exists o, v = Vptr b o.

Lemma by_value_size: forall ce ty chunk,
  access_mode ty = By_value chunk -> size_chunk chunk = sizeof ce ty.
Proof.
  intros ce ty chunk H. destruct ty; simpl in H; try discriminate;
  [ destruct i, s; inv H; reflexivity | inv H; reflexivity | destruct f; inv H; reflexivity
  | inv H; reflexivity ].
Qed.

Lemma assign_perm: forall ce ty m b1 o bf v m', assign_loc ce ty m b1 o bf v m' ->
  (forall b x k q, Mem.perm m' b x k q <-> Mem.perm m b x k q)
  /\ Mem.nextblock m' = Mem.nextblock m.
Proof.
  intros * A. inv A.
- apply storev_store in H0. split; [split; eauto using Mem.perm_store_1, Mem.perm_store_2
                      | eapply Mem.nextblock_store; eauto].
- split; [split; eauto using Mem.perm_storebytes_1, Mem.perm_storebytes_2
         | eapply Mem.nextblock_storebytes; eauto].
- match goal with X: store_bitfield _ _ _ _ _ _ _ _ _ _ |- _ => inv X end.
  match goal with X: Mem.storev _ _ _ _ = _ |- _ => apply storev_store in X; rename X into ST end.
  split; [split; eauto using Mem.perm_store_1, Mem.perm_store_2
         | eapply Mem.nextblock_store; eauto].
Qed.

Lemma assign_ptr: forall ce ty m b1 o bf v m', assign_loc ce ty m b1 o bf v m' ->
  forall b' b, ptr_in m' b' b -> ptr_in m b' b \/ (b' = b1 /\ brings ce m ty v b).
Proof.
  intros * A b' b I. pose proof (assign_perm _ _ _ _ _ _ _ _ A) as [PE _].
  assert (PR: forall b o, Mem.perm m' b o Cur Readable -> Mem.perm m b o Cur Readable)
    by (intros; apply PE; auto).
  unfold brings, copied. inv A.
- rewrite H. apply storev_store in H0.
  destruct (written _ _ _ _ _ (Mem.store_mem_contents _ _ _ _ _ _ H0) PR _ _ I)
    as [X | (-> & ofs & q & n & X)]; auto.
  right; split; auto. apply encode_ptr in X. eauto.
- rewrite H.
  destruct (written _ _ _ _ _ (Mem.storebytes_mem_contents _ _ _ _ _ H4) PR _ _ I)
    as [X | (-> & ofs & q & n & X)]; auto.
  right; split; auto. exists b'0, ofs'; split; auto.
  Local Transparent Mem.loadbytes. unfold Mem.loadbytes in H3.
  destruct (Mem.range_perm_dec _ _ _ _ _ _) as [RP | ]; inv H3.
  apply getN_in in X. destruct X as (x & X1 & X2).
  pose proof (sizeof_pos ce ty). exists (x - Ptrofs.unsigned ofs'). split; [lia | ].
  exists ofs, q, n. replace (Ptrofs.unsigned ofs' + (x - Ptrofs.unsigned ofs')) with x by lia.
  split; auto. apply RP. lia.
- match goal with X: store_bitfield _ _ _ _ _ _ _ _ _ _ |- _ => inv X end.
  match goal with X: Mem.storev _ _ _ _ = _ |- _ => apply storev_store in X; rename X into ST end.
  destruct (written _ _ _ _ _ (Mem.store_mem_contents _ _ _ _ _ _ ST) PR _ _ I)
    as [X | (-> & ofs & q & j & X)]; auto.
  apply encode_ptr in X. discriminate.
Qed.

Lemma assign_whole: forall ce ty m b1 v m', assign_loc ce ty m b1 Ptrofs.zero Full v m' ->
  (forall x, Mem.perm m b1 x Max Nonempty -> 0 <= x < sizeof ce ty) ->
  forall b, ptr_in m' b1 b -> brings ce m ty v b.
Proof.
  intros * A BD b I. pose proof (assign_perm _ _ _ _ _ _ _ _ A) as [PE _].
  assert (PR: forall x, Mem.perm m' b1 x Cur Readable -> 0 <= x < sizeof ce ty).
  { intros x X. apply BD. apply PE. eapply Mem.perm_max, Mem.perm_implies; eauto. constructor. }
  unfold brings, copied. inv A.
- rewrite H. apply storev_store in H0.
  destruct (overwritten _ _ _ _ _ (Mem.store_mem_contents _ _ _ _ _ _ H0)) with (b := b)
    as (ofs & q & n & X); auto.
  + intros x X. apply PR in X. rewrite encode_val_length, <- size_chunk_conv.
    rewrite (by_value_size ce _ _ H). exact X.
  + apply encode_ptr in X. eauto.
- rewrite H.
  assert (LEN: Z.of_nat (length bytes) = sizeof ce ty).
  { apply Mem.loadbytes_length in H3. rewrite H3. apply Z2Nat.id.
    pose proof (sizeof_pos ce ty); lia. }
  destruct (overwritten _ _ _ _ _ (Mem.storebytes_mem_contents _ _ _ _ _ H4)) with (b := b)
    as (ofs & q & n & X); auto.
  + intros x X. apply PR in X. rewrite LEN. exact X.
  + exists b', ofs'; split; auto. unfold Mem.loadbytes in H3.
    destruct (Mem.range_perm_dec _ _ _ _ _ _) as [RP | ]; inv H3.
    apply getN_in in X. destruct X as (x & X1 & X2).
    pose proof (sizeof_pos ce ty). exists (x - Ptrofs.unsigned ofs'). split; [lia | ].
  exists ofs, q, n. replace (Ptrofs.unsigned ofs' + (x - Ptrofs.unsigned ofs')) with x by lia.
  split; auto. apply RP. lia.
Qed.

Lemma load_ptr_at: forall chunk m b' o b ofs,
  Mem.load chunk m b' o = Some (Vptr b ofs) -> ptr_at m b' b o.
Proof.
  intros * L. pose proof (Mem.load_valid_access _ _ _ _ _ L) as [RP _].
  apply Mem.load_result in L. symmetry in L. apply decode_ptr in L.
  destruct L as (q & n & l & L). exists ofs, q, n; split.
- apply RP. destruct chunk; simpl; lia.
- destruct (size_chunk_nat chunk) eqn:SZ; simpl in L; congruence.
Qed.

Lemma written_at: forall m1 m2 b1 o vl,
  Mem.mem_contents m2 = PMap.set b1 (Mem.setN vl o (Mem.mem_contents m1)!!b1) (Mem.mem_contents m1) ->
  (forall b o, Mem.perm m2 b o Cur Readable -> Mem.perm m1 b o Cur Readable) ->
  forall b' b x, ptr_at m2 b' b x ->
  (ptr_at m1 b' b x /\ ~ (b' = b1 /\ o <= x < o + Z.of_nat (length vl)))
  \/ (b' = b1 /\ exists ofs q n, In (Fragment (Vptr b ofs) q n) vl).
Proof.
  intros * C PE b' b x (ofs & q & n & PR & G). rewrite C, PMap.gsspec in G.
  destruct (peq b' b1).
- subst. assert (D: {o <= x < o + Z.of_nat (length vl)} + {~ (o <= x < o + Z.of_nat (length vl))}).
  { destruct (Z_le_dec o x), (Z_lt_dec x (o + Z.of_nat (length vl))); [left | right | right | right]; lia. }
  destruct D as [R | R].
  + right. split; auto. exists ofs, q, n. rewrite <- G. apply Mem.setN_in. auto.
  + left. rewrite Mem.setN_outside in G by lia. split; [exists ofs, q, n; auto | tauto].
- left. split; [exists ofs, q, n; auto | tauto].
Qed.

Lemma assign_at: forall ce ty m b1 o bf v m', assign_loc ce ty m b1 o bf v m' ->
  forall b' b x, ptr_at m' b' b x ->
  (ptr_at m b' b x /\ ~ (b' = b1 /\ bf = Full
     /\ Ptrofs.unsigned o <= x < Ptrofs.unsigned o + sizeof ce ty))
  \/ (b' = b1 /\ brings ce m ty v b).
Proof.
  intros * A b' b x I. pose proof (assign_perm _ _ _ _ _ _ _ _ A) as [PE _].
  assert (PR: forall b o, Mem.perm m' b o Cur Readable -> Mem.perm m b o Cur Readable)
    by (intros; apply PE; auto).
  unfold brings, copied. inv A.
- rewrite H. apply storev_store in H0.
  destruct (written_at _ _ _ _ _ (Mem.store_mem_contents _ _ _ _ _ _ H0) PR _ _ _ I)
    as [[X Y] | (-> & ofs & q & n & X)].
  + left; split; auto. rewrite encode_val_length, <- size_chunk_conv in Y.
    rewrite (by_value_size ce _ _ H) in Y. tauto.
  + right; split; auto. apply encode_ptr in X. eauto.
- rewrite H.
  destruct (written_at _ _ _ _ _ (Mem.storebytes_mem_contents _ _ _ _ _ H4) PR _ _ _ I)
    as [[X Y] | (-> & ofs & q & n & X)].
  + left; split; auto. apply Mem.loadbytes_length in H3. rewrite H3, Z2Nat.id in Y; [tauto | ].
    pose proof (sizeof_pos ce ty); lia.
  + right; split; auto. exists b'0, ofs'; split; auto.
    unfold Mem.loadbytes in H3.
    destruct (Mem.range_perm_dec _ _ _ _ _ _) as [RP | ]; inv H3.
    apply getN_in in X. destruct X as (y & X1 & X2).
    pose proof (sizeof_pos ce ty). exists (y - Ptrofs.unsigned ofs'). split; [lia | ].
    exists ofs, q, n. replace (Ptrofs.unsigned ofs' + (y - Ptrofs.unsigned ofs')) with y by lia.
    split; auto. apply RP. lia.
- match goal with X: store_bitfield _ _ _ _ _ _ _ _ _ _ |- _ => inv X end.
  match goal with X: Mem.storev _ _ _ _ = _ |- _ => apply storev_store in X; rename X into ST end.
  destruct (written_at _ _ _ _ _ (Mem.store_mem_contents _ _ _ _ _ _ ST) PR _ _ _ I)
    as [[X Y] | (-> & ofs & q & j & X)].
  + left; split; auto. intros (_ & Z & _); discriminate.
  + apply encode_ptr in X. discriminate.
Qed.

(** Where a pointer comes from that was just stored. *)

Lemma setN_nth: forall vl o c x, o <= x < o + Z.of_nat (length vl) ->
  ZMap.get x (Mem.setN vl o c) = nth (Z.to_nat (x - o)) vl Undef.
Proof.
  induction vl as [ | v vl]; intros o c x R; simpl length in R; [simpl in R; lia | ].
  rewrite Nat2Z.inj_succ in R. simpl Mem.setN. destruct (zeq x o).
- subst. rewrite Z.sub_diag. simpl. rewrite Mem.setN_outside by lia. apply ZMap.gss.
- rewrite IHvl by lia. replace (Z.to_nat (x - o)) with (S (Z.to_nat (x - (o + 1)))) by lia. reflexivity.
Qed.

Lemma getN_nth: forall n o c k, (k < n)%nat -> nth k (Mem.getN n o c) Undef = ZMap.get (o + Z.of_nat k) c.
Proof.
  induction n; intros o c k L; [lia | ]. simpl. destruct k.
- rewrite Z.add_0_r. auto.
- rewrite IHn by lia. f_equal. lia.
Qed.

Lemma assign_into: forall ce ty m b1 o bf v m', assign_loc ce ty m b1 o bf v m' ->
  forall b' b x, ptr_at m' b' b x -> ptr_at m b' b x
  \/ (b' = b1 /\ Ptrofs.unsigned o <= x < Ptrofs.unsigned o + sizeof ce ty
     /\ if copied ty then exists b2 o2, v = Vptr b2 o2
             /\ ptr_at m b2 b (Ptrofs.unsigned o2 + (x - Ptrofs.unsigned o))
        else exists o2, v = Vptr b o2).
Proof.
  intros * A b' b x I. pose proof (assign_perm _ _ _ _ _ _ _ _ A) as [PE _].
  assert (PR: Mem.perm m b' x Cur Readable) by (destruct I as (? & ? & ? & P & _); apply PE; auto).
  destruct I as (ofs & q & n & _ & G).
  assert (OLD: ZMap.get x (Mem.mem_contents m')!!b' = ZMap.get x (Mem.mem_contents m)!!b' -> ptr_at m b' b x).
  { intros X. exists ofs, q, n. rewrite <- X. auto. }
  pose proof (sizeof_pos ce ty) as SP.
  unfold copied. inv A.
- rewrite H. apply storev_store in H0. rewrite (Mem.store_mem_contents _ _ _ _ _ _ H0), PMap.gsspec in G, OLD.
  destruct (peq b' b1); [subst b' | auto].
  destruct (zle (Ptrofs.unsigned o) x); [ | left; apply OLD; apply Mem.setN_outside; lia].
  destruct (zlt x (Ptrofs.unsigned o + Z.of_nat (length (encode_val chunk v))));
    [ | left; apply OLD; apply Mem.setN_outside; lia].
  right. split; auto. rewrite setN_nth in G by lia.
  assert (IN: In (Fragment (Vptr b ofs) q n) (encode_val chunk v)) by (rewrite <- G; apply nth_In; lia).
  rewrite encode_val_length, <- size_chunk_conv, (by_value_size ce _ _ H) in l0. split; [lia | ].
  apply encode_ptr in IN. destruct IN; eauto.
- rewrite H. rewrite (Mem.storebytes_mem_contents _ _ _ _ _ H4), PMap.gsspec in G, OLD.
  destruct (peq b' b1); [subst b' | auto].
  destruct (zle (Ptrofs.unsigned o) x); [ | left; apply OLD; apply Mem.setN_outside; lia].
  destruct (zlt x (Ptrofs.unsigned o + Z.of_nat (length bytes)));
    [ | left; apply OLD; apply Mem.setN_outside; lia].
  right. split; auto. rewrite setN_nth in G by lia.
  pose proof (Mem.loadbytes_length _ _ _ _ _ H3) as LN. rewrite LN, Z2Nat.id in l0 by lia. split; [lia | ].
  exists b'0, ofs'. split; auto. unfold Mem.loadbytes in H3.
  destruct (Mem.range_perm_dec _ _ _ _ _ _) as [RP | ]; inv H3.
  rewrite getN_nth in G by lia. rewrite Z2Nat.id in G by lia.
  exists ofs, q, n. split; auto. apply RP. lia.
- match goal with X: store_bitfield _ _ _ _ _ _ _ _ _ _ |- _ => inv X end.
  match goal with X: Mem.storev _ _ _ _ = _ |- _ => apply storev_store in X; rename X into ST end.
  rewrite (Mem.store_mem_contents _ _ _ _ _ _ ST), PMap.gsspec in G, OLD.
  destruct (peq b' b1); [subst b' | auto].
  match type of G with ZMap.get _ (Mem.setN ?vl ?p _) = _ =>
    destruct (zle p x); [ | left; apply OLD; apply Mem.setN_outside; lia];
    destruct (zlt x (p + Z.of_nat (length vl))); [ | left; apply OLD; apply Mem.setN_outside; lia];
    exfalso; rewrite setN_nth in G by lia;
    assert (IN: In (Fragment (Vptr b ofs) q n) vl) by (rewrite <- G; apply nth_In; lia) end.
  apply encode_ptr in IN. discriminate.
Qed.

(** ** Operators *)

Lemma cast_ptr: forall v1 t1 t2 m b o,
  sem_cast v1 t1 t2 m = Some (Vptr b o) -> v1 = Vptr b o.
Proof.
  unfold sem_cast; intros * H.
  destruct (classify_cast t1 t2); destruct v1; try discriminate;
  repeat match type of H with
  | match ?x with _ => _ end = _ => destruct x; try discriminate
  | option_map _ ?x = _ => destruct x; try discriminate
  end; congruence.
Qed.

Lemma unary_ptr: forall op v1 t1 m b o, sem_unary_operation op v1 t1 m <> Some (Vptr b o).
Proof.
  intros op v1 t1 m b o H. destruct op; simpl in H;
  unfold sem_notbool, sem_notint, sem_neg, sem_absfloat, option_map, Val.of_bool in H;
  repeat match type of H with
  | match ?x with _ => _ end = _ => destruct x; try discriminate
  | (if ?x then _ else _) = _ => destruct x; try discriminate
  | Some (if ?x then _ else _) = _ => destruct x; try discriminate
  end.
Qed.

Lemma binarith_ptr: forall si sl sf ss v1 t1 v2 t2 m b o,
  (forall s x y, si s x y <> Some (Vptr b o)) -> (forall s x y, sl s x y <> Some (Vptr b o)) ->
  (forall x y, sf x y <> Some (Vptr b o)) -> (forall x y, ss x y <> Some (Vptr b o)) ->
  sem_binarith si sl sf ss v1 t1 v2 t2 m <> Some (Vptr b o).
Proof.
  unfold sem_binarith; intros * A B C D H.
  destruct (sem_cast v1 _ _ _); try discriminate. destruct (sem_cast v2 _ _ _); try discriminate.
  destruct (classify_binarith t1 t2); try discriminate;
  destruct v, v0; try discriminate; [eapply A | eapply B | eapply C | eapply D]; eauto.
Qed.

Lemma shift_ptr: forall si sl v1 t1 v2 t2 b o, sem_shift si sl v1 t1 v2 t2 <> Some (Vptr b o).
Proof.
  unfold sem_shift; intros * H.
  destruct (classify_shift t1 t2); try discriminate; destruct v1, v2; try discriminate;
  match type of H with (if ?x then _ else _) = _ => destruct x; discriminate end.
Qed.

Lemma of_bool_ptr: forall ob b o, option_map Val.of_bool ob <> Some (Vptr b o).
Proof. intros [[] | ] b o H; discriminate. Qed.

Lemma compare_ptr: forall c v1 t1 v2 t2 m b o, sem_cmp c v1 t1 v2 t2 m <> Some (Vptr b o).
Proof.
  assert (BP: forall m c v1 v2 b o, cmp_ptr m c v1 v2 <> Some (Vptr b o)).
  { unfold cmp_ptr; intros * H. destruct Archi.ptr64; eapply of_bool_ptr; eauto. }
  unfold sem_cmp; intros * H. destruct (classify_cmp t1 t2);
  try (destruct v1, v2; try destruct Archi.ptr64; try discriminate; eapply BP; eauto; fail).
  eapply binarith_ptr; [ .. | exact H]; intros; simpl; try discriminate;
  match goal with |- Some (Val.of_bool ?x) <> _ => destruct x; discriminate end.
Qed.

(** A pointer that is computed comes from an operand. *)

Definition computed ce op v1 t1 v2 t2 m (v: val) : Prop :=
  sem_binary_operation ce op v1 t1 v2 t2 m = Some v \/ any_answer op t1 t2 v1 v2 v.

Lemma computed_from: forall ce op v1 t1 v2 t2 m b o, computed ce op v1 t1 v2 t2 m (Vptr b o) ->
  exists o1, In (Vptr b o1) (sources op t1 t2 v1 v2).
Proof.
  intros * [H | H]; [ | eapply answer_ptr; eauto].
  destruct op; simpl in H;
  try (exfalso; eapply compare_ptr; eauto; fail);
  try (exfalso; eapply shift_ptr; eauto; fail);
  try (exfalso; unfold sem_mul, sem_div, sem_mod, sem_and, sem_or, sem_xor in H;
       eapply binarith_ptr; [ .. | exact H]; intros; simpl;
       repeat match goal with |- context [if ?x then _ else _] => destruct x end;
       discriminate); simpl.
- unfold sem_add, sem_add_ptr_int, sem_add_ptr_long in H.
  destruct (classify_add t1 t2); simpl;
  try (destruct v1, v2; try destruct Archi.ptr64; try discriminate; inv H; eauto; fail).
  exfalso. eapply binarith_ptr; [ .. | exact H]; intros; simpl; discriminate.
- unfold sem_sub in H.
  destruct (classify_sub t1 t2); simpl;
  try (destruct v1, v2; try destruct Archi.ptr64;
       repeat match type of H with (if ?x then _ else _) = _ => destruct x end;
       try discriminate; inv H; eauto; fail).
  exfalso. eapply binarith_ptr; [ .. | exact H]; intros; simpl; discriminate.
Qed.

Lemma sources_in: forall {A: Type} op t1 t2 (x1 x2 x: A), In x (sources op t1 t2 x1 x2) -> x = x1 \/ x = x2.
Proof.
  unfold sources; intros * H. destruct op; try contradiction;
  [destruct (classify_add _ _) | destruct (classify_sub _ _) | .. ]; simpl in H; intuition auto.
Qed.

Lemma binary_ptr: forall ce op v1 t1 v2 t2 m b o, computed ce op v1 t1 v2 t2 m (Vptr b o) ->
  (exists o1, v1 = Vptr b o1) \/ (exists o2, v2 = Vptr b o2).
Proof.
  intros * H. apply computed_from in H. destruct H as (o1 & H). apply sources_in in H.
  destruct H as [<- | <-]; eauto.
Qed.

(** What is known of a result, from what is known of the operands that it can come from: [both] if there are two. *)

Definition summed {A: Type} (op: binary_operation) (t1 t2: type) (x1 x2 both none: A) : A :=
  match sources op t1 t2 x1 x2 with nil => none | x :: nil => x | _ => both end.

Lemma summed_ptr: forall {A: Type} (x1 x2 both none: A) ce op v1 t1 v2 t2 m b o,
  computed ce op v1 t1 v2 t2 m (Vptr b o) ->
  ((exists o1, v1 = Vptr b o1)
     /\ (summed op t1 t2 x1 x2 both none = x1 \/ summed op t1 t2 x1 x2 both none = both))
  \/ ((exists o2, v2 = Vptr b o2)
     /\ (summed op t1 t2 x1 x2 both none = x2 \/ summed op t1 t2 x1 x2 both none = both)).
Proof.
  intros * H. apply computed_from in H. destruct H as (o1 & H). unfold summed, sources in *.
  destruct op; try contradiction;
  [destruct (classify_add _ _) | destruct (classify_sub _ _) | .. ]; simpl in H; intuition (subst; eauto 6).
Qed.

(** The value of [a] is never a pointer, as for constants. *)

Fixpoint never (a: expr) : bool :=
  match a with
  | Econst_int _ _ | Econst_long _ _ | Econst_float _ _ | Econst_single _ _
  | Eunop _ _ _ | Esizeof _ _ | Ealignof _ _ => true
  | Ecast a _ => never a
  | Ebinop op a b _ => forallb (fun x => x) (sources op (typeof a) (typeof b) (never a) (never b))
  | _ => false
  end.

Lemma never_ptr: forall ge e le m a v, eval_expr ge e le m a v -> never a = true -> forall b o, v <> Vptr b o.
Proof.
  intros ge e le m. induction a; intros v EV N b0 o ->; try discriminate N;
  inv EV; try (match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end; fail).
- eapply unary_ptr; eauto.
- match goal with X: sem_binary_operation _ _ _ _ _ _ _ = _ |- _ =>
    destruct (computed_from _ _ _ _ _ _ _ _ _ (or_introl X)) as (o1 & I) end.
  simpl in N. by_sources b; rewrite ?andb_true_iff in N;
  intuition (subst; match goal with
    | E: eval_expr _ _ _ _ ?a (Vptr _ _), IH: forall v, eval_expr _ _ _ _ ?a v -> _, N: never ?a = true |- _ => eapply IH; eauto end).
- match goal with X: any_answer _ _ _ _ _ _ |- _ => destruct (answer_ptr _ _ _ _ _ _ _ X) as (o1 & I) end.
  simpl in N. by_sources b; rewrite ?andb_true_iff in N;
  intuition (subst; match goal with
    | E: eval_expr _ _ _ _ ?a (Vptr _ _), IH: forall v, eval_expr _ _ _ _ ?a v -> _, N: never ?a = true |- _ => eapply IH; eauto end).
- match goal with X: sem_cast _ _ _ _ = _ |- _ => apply cast_ptr in X; subst end. eapply IHa; eauto.
Qed.

(** The same for lists of variables that the operands come from. *)

Lemma computed_in: forall {A: Type} (g: val -> A -> Prop) ce op v1 t1 v2 t2 m b o (l1 l2: list A),
  computed ce op v1 t1 v2 t2 m (Vptr b o) ->
  (forall o1, v1 = Vptr b o1 -> exists x, In x l1 /\ g v1 x) ->
  (forall o2, v2 = Vptr b o2 -> exists x, In x l2 /\ g v2 x) ->
  exists x o', In x (concat (sources op t1 t2 l1 l2)) /\ g (Vptr b o') x.
Proof.
  intros * H G1 G2. apply computed_from in H. destruct H as (o1 & H). unfold sources in *.
  destruct op; try contradiction;
  [destruct (classify_add _ _) | destruct (classify_sub _ _) | .. ]; simpl in H |- *; rewrite ?app_nil_r;
  intuition (subst;
    match goal with
    | X: forall o1, Vptr ?b ?o = Vptr _ o1 -> _ |- _ => destruct (X _ eq_refl) as (x & I & Y);
        exists x, o; split; [solve [auto | apply in_app_iff; auto] | exact Y] end).
Qed.

(** The types whose values can be pointers. A 64-bit integer can. *)

Definition may_point (ty: type) : bool :=
  match ty with Tint _ _ _ | Tfloat _ _ => false | _ => true end.

Lemma cast_points: forall v t1 t2 m b o, sem_cast v t1 t2 m = Some (Vptr b o) -> may_point t2 = true.
Proof.
  intros * H. destruct t2; auto; exfalso; unfold sem_cast in H; change Archi.ptr64 with true in H;
  destruct (classify_cast t1 _) eqn:C; destruct v; try discriminate H;
  repeat match type of H with
  | match ?x with _ => _ end = _ => destruct x; try discriminate H
  | option_map _ ?x = _ => destruct x; try discriminate H
  end;
  unfold classify_cast in C; change Archi.ptr64 with true in C;
  destruct t1; try destruct i; try destruct i1; try destruct f; try destruct f0; simpl in C;
  repeat match type of C with context [if ?x then _ else _] => destruct x end; discriminate.
Qed.

Lemma load_points: forall ty chunk m b1 o1 b o, access_mode ty = By_value chunk ->
  Mem.loadv chunk m (Vptr b1 o1) = Some (Vptr b o) -> may_point ty = true.
Proof.
  intros * A L. apply loadv_load, Mem.load_type in L.
  destruct ty; auto; exfalso; simpl in A; [destruct i, s | destruct f]; inv A;
  simpl in L; first [discriminate L | contradiction L].
Qed.

Lemma fits_loads: forall ty v, fits_type ty v -> loads ty = true.
Proof. intros ty v (c & A & _). unfold loads. rewrite A. auto. Qed.

Lemma fits_points: forall ty b o, fits_type ty (Vptr b o) -> may_point ty = true.
Proof.
  intros ty b o (c & A & L). destruct ty; auto; exfalso; simpl in A; [destruct i, s | destruct f]; inv A; discriminate L.
Qed.

(** ** Expressions *)

(** The l-values that are read when [a] is evaluated. *)

Fixpoint loaded (lv: bool) (a: expr) : list expr :=
  match a with
  | Evar _ ty => if lv || negb (loads ty) then nil else a :: nil
  | Ederef a1 ty => (if lv || negb (loads ty) then nil else a :: nil) ++ loaded false a1
  | Efield a1 _ ty => (if lv || negb (loads ty) then nil else a :: nil) ++ loaded true a1
  | Eaddrof a1 _ => loaded true a1
  | Eunop _ a1 _ | Ecast a1 _ => loaded false a1
  | Ebinop _ a1 a2 _ => loaded false a1 ++ loaded false a2
  | _ => nil
  end.

Lemma counts_loads: forall b ty, counts b ty = true -> loads ty = true.
Proof. unfold counts. intros b ty N. destruct ty as [ | [] [] | | [] | | | | | ]; auto; discriminate N. Qed.

Lemma roots_lv: forall a, loads (typeof a) = false -> roots false a = roots true a.
Proof.
  destruct a; simpl; intros H; auto; try (rewrite H; auto; fail).
  destruct (counts a t) eqn:N; [apply counts_loads in N; congruence | ]. rewrite H. auto.
Qed.

Lemma addrs_lv: forall a, loads (typeof a) = false -> addrs false a = addrs true a.
Proof.
  destruct a; simpl; intros H; auto; rewrite H; auto.
Qed.

Section EXPR.

Variables (ge: genv) (e: env) (le: temp_env) (m: mem).
Variables (T P: block -> Prop).
Variable hid: ident -> bool.

Hypothesis MEM: confined T P m.
Hypothesis TEMPS: forall id b o, le!id = Some (Vptr b o) -> ~ P b.
Hypothesis VARS: forall id b ty, e!id = Some (b, ty) -> ~ T b /\ (P b <-> hid id = true).
Hypothesis GLOBALS: forall id b, Genv.find_symbol ge id = Some b -> ~ T b /\ ~ P b.
Hypothesis NUMBERS: forall a loc ofs bf b, eval_lvalue ge e le m a loc ofs bf -> number_place ge a = true ->
  is_long (typeof a) = true -> P loc -> ptr_at m loc b (Ptrofs.unsigned ofs) -> ~ T b.

(** The variable or temporary [q] holds a pointer to [b]. *)

Definition holds (q: place) (b: block) : Prop :=
  match q with
  | PTemp id => exists o, le!id = Some (Vptr b o)
  | PVar id => exists b' ty, e!id = Some (b', ty) /\ ptr_in m b' b
  end.

Definition open (l: list ident) : Prop := forall id, In id l -> hid id = false.

Definition from_roots (l: list place) (b: block) : Prop :=
  T b -> exists q, In q l /\ holds q b.

Definition from_addrs (l: list ident) (b: block) : Prop :=
  P b -> exists id ty, In id l /\ e!id = Some (b, ty).

Definition based (a: expr) (b: block) : Prop :=
  forall q, var_base a = Some q -> exists id, q = PVar id
    /\ ((exists ty, e!id = Some (b, ty)) \/ (e!id = None /\ ~ T b /\ ~ P b)).

Lemma based_not_tracked: forall a b q, based a b -> var_base a = Some q -> ~ T b.
Proof.
  intros a b q B V. destruct (B _ V) as (id & _ & [(ty & X) | (_ & X & _)]); auto.
  apply VARS in X. tauto.
Qed.

Lemma open_app: forall l1 l2, open (l1 ++ l2) -> open l1 /\ open l2.
Proof. unfold open; intros; split; intros; apply H; apply in_app_iff; auto. Qed.

Lemma open_not_hidden: forall l b, open l -> from_addrs l b -> ~ P b.
Proof.
  intros l b O F X. destruct (F X) as (id & ty & I & Y).
  apply VARS in Y. destruct Y as [_ [Y _]]. rewrite (O _ I) in Y. intuition congruence.
Qed.

Theorem eval_origin:
  (forall a v, eval_expr ge e le m a v -> open (derefs (number_place ge) a) -> forall b o, v = Vptr b o ->
     from_roots (roots false a) b /\ from_addrs (addrs false a) b
     /\ (loads (typeof a) = false -> based a b))
  /\ (forall a b o bf, eval_lvalue ge e le m a b o bf -> open (derefs (number_place ge) a) ->
     from_roots (roots true a) b /\ from_addrs (addrs true a) b /\ based a b).
Proof.
  assert (NB: forall a b, var_base a = None -> based a b)
    by (intros a b H q V; congruence).
  assert (BIN: forall op a1 a2 ty v1 v2 b o,
    (open (derefs (number_place ge) a1) -> forall b o, v1 = Vptr b o ->
       from_roots (roots false a1) b /\ from_addrs (addrs false a1) b /\ (loads (typeof a1) = false -> based a1 b)) ->
    (open (derefs (number_place ge) a2) -> forall b o, v2 = Vptr b o ->
       from_roots (roots false a2) b /\ from_addrs (addrs false a2) b /\ (loads (typeof a2) = false -> based a2 b)) ->
    computed ge op v1 (typeof a1) v2 (typeof a2) m (Vptr b o) ->
    open (derefs (number_place ge) (Ebinop op a1 a2 ty)) ->
    from_roots (roots false (Ebinop op a1 a2 ty)) b /\ from_addrs (addrs false (Ebinop op a1 a2 ty)) b
    /\ (loads (typeof (Ebinop op a1 a2 ty)) = false -> based (Ebinop op a1 a2 ty) b)).
  { intros * I1 I2 C H.
    simpl in H. apply open_app in H. destruct H as [O1 O2].
  split; [ | split]; auto.
  + intros X. simpl. eapply (computed_in (fun v q => exists b o, v = Vptr b o /\ holds q b)) in C.
    * destruct C as (q & o' & I & b1 & o1 & EQ & Y). inv EQ. eauto.
    * intros o1 ->. destruct (I1 O1 _ _ eq_refl) as (A & _). destruct (A X) as (q & Q & Y). eauto 6.
    * intros o2 ->. destruct (I2 O2 _ _ eq_refl) as (A & _). destruct (A X) as (q & Q & Y). eauto 6.
  + intros X. simpl. eapply (computed_in (fun v id => exists b o ty, v = Vptr b o /\ e!id = Some (b, ty))) in C.
    * destruct C as (id & o' & I & b1 & o1 & t & EQ & Y). inv EQ. eauto.
    * intros o1 ->. destruct (I1 O1 _ _ eq_refl) as (_ & A & _). destruct (A X) as (id & t & Q & Y). eauto 8.
    * intros o2 ->. destruct (I2 O2 _ _ eq_refl) as (_ & A & _). destruct (A X) as (id & t & Q & Y). eauto 8. }
  apply eval_expr_lvalue_ind; intros; try discriminate.
- (* temporary *)
  subst. split; [ | split]; auto.
  + intros _. exists (PTemp id); simpl; eauto.
  + intros X. exfalso. eapply TEMPS; eauto.
- (* address of *)
  inv H2. destruct (H0 H1) as (A & B & C). split; [ | split]; auto.
- (* unary *)
  subst. exfalso; eapply unary_ptr; eauto.
- (* binary *)
  eapply BIN; eauto. left. subst. eauto.
- (* cast *)
  subst. apply cast_ptr in H1. subst. destruct (H0 H2 _ _ eq_refl) as (A & B & C).
  split; [ | split]; auto.
- (* load *)
  subst. destruct (H0 H2) as (A & B & C). inv H1.
  + (* from memory *)
    match goal with X: Mem.loadv _ _ _ = _ |- _ =>
      pose proof (load_points _ _ _ _ _ _ _ ltac:(eassumption) X) as MP;
      apply loadv_load in X; pose proof (load_ptr_at _ _ _ _ _ _ X) as LA; apply load_ptr in X; rename X into L end.
    assert (LD: loads (typeof a) = true) by (unfold loads; rewrite H3; auto).
    destruct (MEM _ _ L) as (_ & NP & TP).
    split; [ | split].
    * intros X. specialize (TP X).
      pose proof H as LV0. inv H; simpl in LD |- *; rewrite ?LD; simpl.
      { exists (PVar id); simpl; split; auto. exists loc, ty; auto. }
      { exfalso. apply GLOBALS in H4. tauto. }
      { exfalso. simpl in H2. apply open_app in H2. destruct H2 as [O _].
        simpl in B. eapply open_not_hidden; eauto. }
      { simpl in C, H2, MP. unfold based in C. simpl in C. destruct (var_base a0) as [q | ] eqn:VB.
        - destruct (C _ eq_refl) as (x & -> & [(t & Y) | (_ & _ & Y)]); [ | contradiction].
          destruct (counts a0 ty) eqn:NF; [exfalso | exists (PVar x); simpl; split; auto; exists loc, t; auto].
          unfold counts in NF. apply orb_true_iff in NF.
          destruct NF as [NF | NF]; [destruct ty; discriminate | ]. rewrite NF in H2.
          apply andb_true_iff in NF. destruct NF as [NF _].
          destruct (number_place ge (Efield a0 i ty)) eqn:NP'.
          + eapply NUMBERS; [exact LV0 | exact NP' | exact NF | exact TP | exact LA | exact X].
          + apply open_app in H2. destruct H2 as [O _]. apply VARS in Y. destruct Y as [_ Y].
            apply Y in TP. rewrite (O x) in TP by (left; auto). discriminate.
        - exfalso. apply open_app in H2. destruct H2 as [O _].
          simpl in B. eapply open_not_hidden; eauto. }
      { simpl in C, H2, MP. unfold based in C. simpl in C. destruct (var_base a0) as [q | ] eqn:VB.
        - destruct (C _ eq_refl) as (x & -> & [(t & Y) | (_ & _ & Y)]); [ | contradiction].
          destruct (counts a0 ty) eqn:NF; [exfalso | exists (PVar x); simpl; split; auto; exists loc, t; auto].
          unfold counts in NF. apply orb_true_iff in NF.
          destruct NF as [NF | NF]; [destruct ty; discriminate | ]. rewrite NF in H2.
          apply andb_true_iff in NF. destruct NF as [NF _].
          destruct (number_place ge (Efield a0 i ty)) eqn:NP'.
          + eapply NUMBERS; [exact LV0 | exact NP' | exact NF | exact TP | exact LA | exact X].
          + apply open_app in H2. destruct H2 as [O _]. apply VARS in Y. destruct Y as [_ Y].
            apply Y in TP. rewrite (O x) in TP by (left; auto). discriminate.
        - exfalso. apply open_app in H2. destruct H2 as [O _].
          simpl in B. eapply open_not_hidden; eauto. }
    * intros X; contradiction.
    * congruence.
  + assert (LD: loads (typeof a) = false)
      by (unfold loads; match goal with X: access_mode _ = _ |- _ => rewrite X; auto end).
    rewrite roots_lv, addrs_lv; auto.
  + assert (LD: loads (typeof a) = false)
      by (unfold loads; match goal with X: access_mode _ = _ |- _ => rewrite X; auto end).
    rewrite roots_lv, addrs_lv; auto.
  + match goal with X: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv X end.
- (* an answer *)
  eapply BIN; eauto. right. subst. eauto.
- (* from outside *)
  destruct (H0 _ _ H3) as (id & G). apply GLOBALS in G. split; [ | split].
  + intros X. tauto.
  + intros X. tauto.
  + destruct H as (c & AM & _). simpl. unfold loads. rewrite AM. discriminate.
- (* local variable *)
  split; [ | split].
  + intros X. apply VARS in H. tauto.
  + intros X. exists id, ty; simpl; auto.
  + intros q V. simpl in V. inv V. exists id; split; eauto.
- (* global variable *)
  apply GLOBALS in H0. split; [ | split]; try (intro; tauto).
  intros q V. simpl in V. inv V. exists id; split; auto.
- (* pointer *)
  simpl in H1. apply open_app in H1. destruct H1 as [O1 O2].
  destruct (H0 O2 _ _ eq_refl) as (A & B & _). split; [ | split]; auto.
- (* field of a structure *)
  simpl in H4. apply open_app in H4. destruct H4 as [O1 O2].
  assert (LD: loads (typeof a) = false) by (rewrite H1; auto).
  destruct (H0 O2 _ _ eq_refl) as (A & B & C).
  rewrite roots_lv in A by auto. rewrite addrs_lv in B by auto. specialize (C LD).
  split; [ | split]; auto. simpl. destruct (var_base a) as [q | ] eqn:VB; auto.
  intros X. exfalso. eapply based_not_tracked; eauto.
- (* field of a union *)
  simpl in H4. apply open_app in H4. destruct H4 as [O1 O2].
  assert (LD: loads (typeof a) = false) by (rewrite H1; auto).
  destruct (H0 O2 _ _ eq_refl) as (A & B & C).
  rewrite roots_lv in A by auto. rewrite addrs_lv in B by auto. specialize (C LD).
  split; [ | split]; auto. simpl. destruct (var_base a) as [q | ] eqn:VB; auto.
  intros X. exfalso. eapply based_not_tracked; eauto.
Qed.

(** ** Every access is seen *)

Lemma accessed_roots: forall a, regular a = true -> is_lvalue a = true -> var_base a = None ->
  incl (roots true a) (accessed a).
Proof.
  induction a; simpl; intros R L V; try discriminate.
- apply incl_refl.
- apply andb_true_iff in R. destruct R as [R1 R2]. rewrite V. auto.
Qed.

(** An l-value of a tracked block is reached through a variable in [accessed]. *)

Lemma access_seen: forall a b o bf, eval_lvalue ge e le m a b o bf ->
  open (derefs (number_place ge) a) -> regular a = true -> T b ->
  exists q, In q (accessed a) /\ holds q b.
Proof.
  intros * EV O R X. destruct (proj2 eval_origin _ _ _ _ EV O) as (A & _ & C).
  destruct (var_base a) eqn:V.
- exfalso. eapply based_not_tracked; eauto.
- destruct (A X) as (q & Q & H). exists q; split; auto.
  apply accessed_roots; auto. inv EV; auto.
Qed.

Lemma loads_seen: forall a lv, open (derefs (number_place ge) a) -> regular a = true ->
  forall a' b o bf, In a' (loaded lv a) -> eval_lvalue ge e le m a' b o bf -> T b ->
  exists q, In q (uses lv a) /\ holds q b.
Proof.
  induction a; simpl; intros lv O R a' l o bf I EV X; try contradiction.
- (* variable *)
  destruct (lv || negb (loads t)); simpl in I; [contradiction | ].
  destruct I as [<- | []].
  destruct (access_seen _ _ _ _ EV O R X) as (q & Q & H). contradiction.
- (* dereference *)
  apply in_app_iff in I. destruct I as [I | I].
  + destruct (lv || negb (loads t)); simpl in I; [contradiction | ].
    destruct I as [<- | []].
    destruct (access_seen _ _ _ _ EV O R X) as (q & Q & H).
    exists q; split; auto. apply in_app_iff; auto.
  + apply open_app in O. destruct O as [_ O].
    destruct (IHa _ O R _ _ _ _ I EV X) as (q & Q & H).
    exists q; split; auto. apply in_app_iff; auto.
- eauto.
- destruct (IHa _ O R _ _ _ _ I EV X) as (q & Q & H).
  exists q; split; auto. apply in_app_iff; auto.
- apply open_app in O. destruct O as [O1 O2]. apply andb_true_iff in R. destruct R as [R1 R2].
  apply in_app_iff in I. destruct I as [I | I];
  [destruct (IHa1 _ O1 R1 _ _ _ _ I EV X) as (q & Q & H)
  | destruct (IHa2 _ O2 R2 _ _ _ _ I EV X) as (q & Q & H)];
  (exists q; split; auto; rewrite !in_app_iff; auto).
- destruct (IHa _ O R _ _ _ _ I EV X) as (q & Q & H).
  exists q; split; auto. apply in_app_iff; auto.
- (* field *)
  apply in_app_iff in I. destruct I as [I | I].
  + destruct (lv || negb (loads t)); simpl in I; [contradiction | ].
    destruct I as [<- | []].
    destruct (access_seen _ _ _ _ EV O R X) as (q & Q & H).
    exists q; split; auto. apply in_app_iff; auto.
  + apply open_app in O. destruct O as [_ O]. apply andb_true_iff in R. destruct R as [_ R].
    destruct (IHa _ O R _ _ _ _ I EV X) as (q & Q & H).
    exists q; split; auto. apply in_app_iff; auto.
Qed.

End EXPR.
