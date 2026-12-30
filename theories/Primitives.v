(** * [malloc] and [free] respect their signatures

  [Escape] assumes that primitives are [honest]. For [malloc] and [free], as CompCert
  defines them, this is a theorem. [Bodies] proves it for primitives that have a body. *)

From compcert Require Import Coqlib Maps AST Integers Values Memory Memdata Globalenvs Events.
From compcert Require Import Smallstep Ctypes Cop Clight.
From Verown Require Import Loose.
From Verown Require Import Ownership ClightMonitor Simulation Invariant Contract Checker
  Provenance Frames Escape.

Definition malloc_sig : fsig := mk_fsig (PIgnore :: nil) ROwned.
Definition free_sig : fsig := mk_fsig (PDrop :: nil) RNone.

Lemma external_run: forall ge k ef targs tres cc vargs m v m',
  run_to ge k (Callstate (External ef targs tres cc) vargs k m) (Returnstate v k m') ->
  exists t, external_call ef ge vargs m t v m'.
Proof.
  intros * R.
  assert (X: forall s, run_to ge k (Callstate (External ef targs tres cc) vargs k m) s ->
             s = Callstate (External ef targs tres cc) vargs k m
             \/ exists t v m', external_call ef ge vargs m t v m' /\ s = Returnstate v k m').
  { clear R. intros s RS. remember (Callstate (External ef targs tres cc) vargs k m) as s0.
    induction RS; auto. destruct (IHRS Heqs0) as [-> | (t0 & v0 & m0 & _ & ->)].
    - rewrite Heqs0 in H0. inv_loose H0. right. eauto 6.
    - exfalso. apply H. exists v0, m0; auto. }
  destruct (X _ R) as [Y | (t & v0 & m0 & Y & Z)]; [discriminate | inv Z; eauto].
Qed.

Theorem malloc_honest: forall ge targs tres cc,
  honest_function ge (External EF_malloc targs tres cc) malloc_sig.
Proof.
  intros ge targs tres cc T P Nu k vargs m v m' _ R C.
  apply external_run in R. destruct R as (t & X). simpl in X. inv X.
  match goal with Y: Mem.alloc _ _ _ = _ |- _ => rename Y into AL end.
  match goal with Y: Mem.store _ _ _ _ _ = _ |- _ => rename Y into ST end.
  assert (NV: ~ Mem.valid_block m b) by (eapply Mem.fresh_block_alloc; eauto).
  assert (VA: forall b0, Mem.valid_block m b0 -> Mem.valid_block m' b0)
    by (intros; eapply Mem.store_valid_block_1; eauto; eapply Mem.valid_block_alloc; eauto).
  assert (PT: forall b' b0, ptr_in m' b' b0 -> ptr_in m b' b0).
  { intros b' b0 Y.
    destruct (written _ _ _ _ _ (Mem.store_mem_contents _ _ _ _ _ _ ST)
                (fun b o => Mem.perm_store_2 _ _ _ _ _ _ ST b o Cur Readable) _ _ Y)
      as [Z | (_ & ofs & q & n & Z)].
    - eapply alloc_ptr; eauto.
    - apply encode_ptr in Z. unfold Vptrofs in Z. destruct Archi.ptr64; discriminate. }
  constructor; auto.
- intros b0 x q V Y. pose proof (Mem.perm_store_2 _ _ _ _ _ _ ST _ _ _ _ Y).
  eapply Mem.perm_alloc_4; eauto.
  intro; subst; contradiction.
- intros b' b0 Y. apply PT in Y. destruct (co_memory _ _ _ _ _ _ _ _ C _ _ Y) as (Z1 & Z2 & _).
  split; auto. split; auto. intros _. left. split; auto. intros (n & o & N & _). discriminate.
- intros b0 o E. inv E. split; [ | split].
  + eapply Mem.store_valid_block_1; eauto. eapply Mem.valid_new_block; eauto.
  + intros Y. exfalso. apply NV. eapply co_private; eauto.
  + intros Y. exfalso. apply NV. eapply co_tracked; eauto.
- intros b0 o E _ _. inv E. split; auto. intros b' Y. apply PT in Y.
  destruct (co_memory _ _ _ _ _ _ _ _ C _ _ Y); auto.
- intros. eapply Mem.perm_store_1; eauto. eapply Mem.perm_alloc_1; eauto.
- intros b' b0 x N Y. eapply co_numbers; eauto.
  destruct (written_at _ _ _ _ _ (Mem.store_mem_contents _ _ _ _ _ _ ST)
              (fun b o => Mem.perm_store_2 _ _ _ _ _ _ ST b o Cur Readable) _ _ _ Y)
    as [[Z _] | (_ & ofs & q & n & Z)].
  + eapply alloc_at; eauto.
  + apply encode_ptr in Z. unfold Vptrofs in Z. destruct Archi.ptr64; discriminate.
Qed.

Theorem free_honest: forall ge targs tres cc,
  honest_function ge (External EF_free targs tres cc) free_sig.
Proof.
  intros ge targs tres cc T P Nu k vargs m v m' _ R C.
  apply external_run in R. destruct R as (t & X). simpl in X.
  assert (FR: forall b x k q, T b -> ~ droppable P free_sig vargs m b ->
                Mem.perm m b x k q -> Mem.perm m' b x k q).
  { intros b x kd q _ ND PE. inv X; auto. eapply Mem.perm_free_1; eauto. left.
    intros ->. apply ND. exists O, b0; eexists; simpl; split; [reflexivity | split; [reflexivity | auto]]. }
  assert (E: v = Vundef
    /\ (forall b, Mem.valid_block m b -> Mem.valid_block m' b)
    /\ (forall b x k q, Mem.perm m' b x k q -> Mem.perm m b x k q)
    /\ (forall b' b, ptr_in m' b' b -> ptr_in m b' b)).
  { inv X; [ | auto 6]. split; auto. split; [ | split]; intros.
    eapply Mem.valid_block_free_1; eauto. eapply Mem.perm_free_3; eauto. eapply free_ptr; eauto. }
  assert (NC: numbers_clean T Nu m').
  { intros b' b x N Y. eapply co_numbers; eauto. inv X; auto.
    match goal with Z: Mem.free _ ?b1 ?lo ?hi = Some _ |- _ => apply (free_list_at ((b1, lo, hi) :: nil) m m');
      [simpl; rewrite Z; reflexivity | exact Y] end. }
  destruct E as (-> & VA & PE & PT). constructor; eauto; try (intros; discriminate).
  intros b' b0 Y. apply PT in Y. destruct (co_memory _ _ _ _ _ _ _ _ C _ _ Y) as (Z1 & Z2 & _).
  split; auto. split; auto. intros _. left. split; auto. intros (n & o & N & _). discriminate.
Qed.

(** They put no pointer anywhere. *)

Lemma primitive_at: forall ge k ef targs tres cc vargs m v m', ef = EF_malloc \/ ef = EF_free ->
  run_to ge k (Callstate (External ef targs tres cc) vargs k m) (Returnstate v k m') ->
  forall b' b x, ptr_at m' b' b x -> ptr_at m b' b x.
Proof.
  intros * E R b' b0 x Y. apply external_run in R. destruct R as (t & X). destruct E as [-> | ->]; simpl in X.
- inv X. match goal with Y: Mem.alloc _ _ _ = _ |- _ => rename Y into AL end.
  match goal with Y: Mem.store _ _ _ _ _ = _ |- _ => rename Y into ST end.
  destruct (written_at _ _ _ _ _ (Mem.store_mem_contents _ _ _ _ _ _ ST)
              (fun b o => Mem.perm_store_2 _ _ _ _ _ _ ST b o Cur Readable) _ _ _ Y)
    as [[Z _] | (_ & ofs & q & n & Z)].
  + eapply alloc_at; eauto.
  + apply encode_ptr in Z. unfold Vptrofs in Z. destruct Archi.ptr64; discriminate.
- inv X; auto. match goal with Z: Mem.free _ ?b1 ?lo ?hi = Some _ |- _ => apply (free_list_at ((b1, lo, hi) :: nil) m m');
    [simpl; rewrite Z; reflexivity | exact Y] end.
Qed.

(** So nothing is assumed about a program whose only primitives are these two. *)

Definition only_malloc_free (sp: spec) (p: program) : bool :=
  forallb (fun x =>
    match (prog_defmap p)!(fst x) with
    | Some (Gfun (External EF_malloc _ _ _)) => proj_sumbool (fsig_eq (snd x) malloc_sig)
    | Some (Gfun (External EF_free _ _ _)) => proj_sumbool (fsig_eq (snd x) free_sig)
    | Some (Gfun _) => false
    | _ => true
    end) (PTree.elements sp).

Theorem only_malloc_free_honest: forall sp p, only_malloc_free sp p = true -> honest sp p.
Proof.
  unfold only_malloc_free; intros sp p A id sg b fd SP FS FP.
  rewrite forallb_forall in A. specialize (A _ (PTree.elements_correct _ _ SP)). simpl in A.
  assert (D: (prog_defmap p)!id = Some (Gfun fd)).
  { apply Genv.find_def_symbol. exists b; split; auto. apply Genv.find_funct_ptr_iff; auto. }
  rewrite D in A. destruct fd as [f | ef targs tres cc]; try discriminate.
  destruct ef; try discriminate; apply proj_sumbool_true in A; subst sg;
  [apply malloc_honest | apply free_honest].
Qed.
