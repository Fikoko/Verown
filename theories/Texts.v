(** * String literals

  Whether a function calls [malloc] can depend on a text: [cstr_alloc_sub("hello", 5, 1)] does not, because "hello" has five letters.
  [Exact] runs a function. Here, that run starts in a memory that has the string literals of the program, which nothing can write to.

  In a real run they are in memory, too, from the start of the program to its end, if no function without a body takes them away. C says that none does,
  but CompCert's semantics does not, so [texts_stay] is an assumption. *)

From compcert Require Import Coqlib Maps Errors AST Integers Values Memory Memdata Globalenvs Events.
From compcert Require Import Smallstep Ctypes Cop Clight.
From Verown Require Import Loose.
From Verown Require Import Ownership ClightMonitor Checker Frames Runs Provenance Promises Reach Exact.
From Verown Require Untouched.

(** ** A memory with the string literals *)

Fixpoint letters (l: list init_data) : option (list memval) :=
  match l with
  | nil => Some nil
  | Init_int8 n :: l => option_map (fun r => inj_bytes (encode_int 1%nat (Int.unsigned n)) ++ r) (letters l)
  | _ => None
  end.

(** This is only for arrays of bytes that are not very large. *)

Definition text (v: globvar type) : option (list memval) :=
  if gvar_readonly v && negb (gvar_volatile v) then
    match letters (gvar_init v) with
    | Some l => if zle (Z.of_nat (length l)) 65536 then Some l else None
    | None => None end
  else None.

Definition size (l: list memval) : Z := Z.of_nat (length l).

Definition add_text (a: PTree.t block * mem) (x: ident * globdef (Ctypes.fundef function) type) : PTree.t block * mem :=
  match snd x with
  | Gvar v =>
      match text v, (fst a)!(fst x) with
      | Some l, None =>
          let (m1, b) := Mem.alloc (snd a) 0 (size l) in
          match Mem.storebytes m1 b 0 l with
          | Some m2 =>
              match Mem.drop_perm m2 b 0 (size l) Readable with
              | Some m3 => (PTree.set (fst x) b (fst a), m3)
              | None => a end
          | None => a end
      | _, _ => a end
  | _ => a
  end.

Definition texts_of (p: program) : PTree.t block * mem := fold_left add_text (prog_defs p) (PTree.empty _, Mem.empty).

(** The functions in [l] that do not call [malloc] then. *)

Definition memoryless_with (p: program) (l: list ident) : PTree.t unit := among p (texts_of p) l.

(** ** What is assumed

  A function without a body lets everyone go on reading what nobody can write to. *)

Definition texts_stay (p: program) : Prop :=
  forall ef args m t v m', external_call ef (globalenv p) args m t v m' ->
  forall b ofs, Mem.perm m b ofs Cur Readable -> ~ Mem.perm m b ofs Max Writable -> Mem.perm m' b ofs Cur Readable.

(** ** A block that holds a text *)

Record holds (m: mem) (b: block) (l: list memval) : Prop := mk_holds {
  holds_valid: Mem.valid_block m b;
  holds_perm: forall ofs k q, Mem.perm m b ofs k q <-> 0 <= ofs < size l /\ perm_order Readable q;
  holds_bytes: Mem.loadbytes m b 0 (size l) = Some l
}.

Lemma holds_more: forall m m' b l, holds m b l -> (Mem.valid_block m b -> Mem.valid_block m' b) ->
  (forall ofs k q, Mem.perm m' b ofs k q -> Mem.perm m b ofs k q) -> Mem.loadbytes m' b 0 (size l) = Some l -> holds m' b l.
Proof.
  intros * [V P L] V' P' L'. constructor; auto. intros ofs k q. split; [intros H; apply P with k; auto | ].
  intros [R O]. apply Mem.loadbytes_range_perm in L'. eapply Mem.perm_implies; [ | exact O]. apply Mem.perm_cur. apply L'. lia.
Qed.

Lemma holds_no_write: forall m b l ofs k, holds m b l -> ~ Mem.perm m b ofs k Writable.
Proof. intros * [_ P _] H. apply P in H. destruct H as [_ H]. inv H. Qed.

Lemma size_pos: forall l, 0 <= size l.
Proof. intros. unfold size. lia. Qed.

Lemma holds_alloc: forall m b l lo hi m' b', holds m b l -> Mem.alloc m lo hi = (m', b') -> holds m' b l.
Proof.
  intros * H A. assert (N: b <> b').
  { intros ->. eapply Mem.fresh_block_alloc; eauto. apply H. }
  eapply holds_more; [exact H | intros; eapply Mem.valid_block_alloc; eauto | intros; eapply Mem.perm_alloc_4; eauto | ].
  rewrite (Mem.loadbytes_alloc_unchanged _ _ _ _ _ A) by apply H. apply H.
Qed.

Lemma holds_storebytes: forall m b l b' ofs bytes m', holds m b l -> Mem.storebytes m b' ofs bytes = Some m' -> holds m' b l.
Proof.
  intros * H A. eapply holds_more; [exact H | intros; eapply Mem.storebytes_valid_block_1; eauto | intros; eapply Mem.perm_storebytes_2; eauto | ].
  apply (Mem.loadbytes_unchanged_on (fun b1 _ => b1 = b) m); auto; [ | apply H].
  eapply Mem.storebytes_unchanged_on; [exact A | ]. intros i R ->.
  apply Mem.storebytes_range_perm in A. eapply holds_no_write; [exact H | apply A; exact R].
Qed.

Lemma holds_storev: forall m b l chunk a v m', holds m b l -> Mem.storev chunk m a v = Some m' -> holds m' b l.
Proof.
  intros * H A. destruct a; try discriminate. simpl in A. destruct (zle _ _); [ | discriminate].
  eapply holds_more; [exact H | intros; eapply Mem.store_valid_block_1; eauto | intros; eapply Mem.perm_store_2; eauto | ].
  apply (Mem.loadbytes_unchanged_on (fun b1 _ => b1 = b) m); auto; [ | apply H].
  eapply Mem.store_unchanged_on; [exact A | ]. intros x R ->.
  apply Mem.store_valid_access_3 in A. destruct A as [A _]. eapply holds_no_write; [exact H | apply A; exact R].
Qed.

Lemma holds_free: forall m b l b' lo hi m', holds m b l -> Mem.free m b' lo hi = Some m' -> holds m' b l.
Proof.
  intros * H A. eapply holds_more; [exact H | intros; eapply Mem.valid_block_free_1; eauto | intros; eapply Mem.perm_free_3; eauto | ].
  rewrite (Mem.loadbytes_free _ _ _ _ _ A); [apply H | ]. destruct (eq_block b b') as [<- | ]; auto. right. left.
  destruct (zlt lo hi); [ | lia]. exfalso. apply Mem.free_range_perm in A. eapply holds_no_write; [exact H | ].
  eapply Mem.perm_implies; [apply (A lo); lia | constructor].
Qed.

Lemma holds_free_list: forall l m b w m', holds m b w -> Mem.free_list m l = Some m' -> holds m' b w.
Proof.
  induction l as [ | [[b1 lo] hi] l]; simpl; intros * H A. inv A; auto.
  destruct (Mem.free m b1 lo hi) eqn:F; [ | discriminate]. eauto using holds_free.
Qed.

Lemma holds_variables: forall ge e m vars e' m' b l, holds m b l -> alloc_variables ge e m vars e' m' -> holds m' b l.
Proof. intros * H A. induction A; auto. eauto using holds_alloc. Qed.

Lemma holds_drop: forall m b l b' lo hi q m', holds m b l -> b <> b' -> Mem.drop_perm m b' lo hi q = Some m' -> holds m' b l.
Proof.
  intros * H N A. eapply holds_more; [exact H | intros; eapply Mem.drop_perm_valid_block_1; eauto | intros; eapply Mem.perm_drop_4; eauto | ].
  rewrite (Mem.loadbytes_drop _ _ _ _ _ _ A); [apply H | auto].
Qed.

(** ** A run of the program *)

Section RUN.

Variable p: program.
Let ge := globalenv p.
Hypothesis STAY: texts_stay p.

Lemma holds_external: forall ef args m t v m' b l, holds m b l -> external_call ef ge args m t v m' -> holds m' b l.
Proof using STAY.
  intros * H C.
  assert (L: exists w, Mem.loadbytes m' b 0 (size l) = Some w).
  { destruct (Mem.range_perm_loadbytes m' b 0 (size l)) as (w & L); [ | eauto]. intros i R.
    eapply STAY; [exact C | apply H; split; [lia | constructor] | eapply holds_no_write; eauto]. }
  destruct L as (w & L).
  assert (w = l).
  { assert (X: Mem.loadbytes m b 0 (size l) = Some w).
    { eapply external_call_readonly; [exact C | apply H | exact L | ]. intros. eapply holds_no_write; eauto. }
    rewrite (holds_bytes _ _ _ H) in X. congruence. }
  subst w. eapply holds_more; [exact H | eapply external_call_valid_block; eauto | | exact L].
  intros ofs k q P. apply Mem.perm_max in P. eapply external_call_max_perm in P; [ | exact C | apply H].
  apply H in P. apply H. exact P.
Qed.

Definition mem_of (s: state) : mem :=
  match s with State _ _ _ _ _ m | Callstate _ _ _ m | Returnstate _ _ m => m end.

Lemma holds_step: forall s t s' b l, loose_step ge s t s' -> holds (mem_of s) b l -> holds (mem_of s') b l.
Proof using STAY.
  intros * ST H. inv_loose ST; simpl in *; eauto using holds_free_list, holds_external;
  try (match goal with X: assign_loc _ _ _ _ _ _ _ _ |- _ => inv X end; eauto using holds_storev, holds_storebytes;
       match goal with X: store_bitfield _ _ _ _ _ _ _ _ _ _ |- _ => inv X end; eauto using holds_storev);
  match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end; eauto using holds_variables.
Qed.

Definition ends (s: state) : Prop :=
  match s with State _ _ _ _ _ _ => True | Callstate _ _ k _ | Returnstate _ k _ => is_call_cont k end.

Lemma ends_step: forall s t s', loose_step ge s t s' -> ends s -> ends s'.
Proof using.
  intros * ST E. inv_loose ST; simpl in *; auto using call_cont_is.
Qed.

Lemma star_keeps: forall s t s', star loose_step ge s t s' -> ends s ->
  ends s' /\ (forall b l, holds (mem_of s) b l -> holds (mem_of s') b l).
Proof using STAY.
  induction 1; intros E; [auto | ]. destruct IHstar as [A B]; [eapply ends_step; eauto | ]. split; auto.
  intros. apply B. eapply holds_step; eauto.
Qed.

Lemma star_runs_older: forall s t s', star loose_step ge s t s' -> older (memory s) (memory s').
Proof using. induction 1; [apply older_refl | ]. eapply older_trans; [exact (older_step _ _ _ _ H) | assumption]. Qed.

(** When the program starts, each literal is there. *)

Lemma letters_are: forall l w, letters l = Some w -> Genv.bytes_of_init_data_list ge l = w /\ init_data_list_size l = size w.
Proof using.
  induction l as [ | d l IH]; simpl; intros w E. inv E; auto. destruct d; try discriminate.
  destruct (letters l) as [r | ]; inv E. destruct (IH _ eq_refl) as [<- S1]. split; [reflexivity | ].
  unfold size in *. rewrite length_app, Nat2Z.inj_add, <- S1. unfold inj_bytes. rewrite length_map, encode_int_length. reflexivity.
Qed.

Lemma starts_with: forall m0 x v l b, Genv.init_mem p = Some m0 -> (prog_defmap p)!x = Some (Gvar v) -> text v = Some l ->
  Genv.find_symbol ge x = Some b -> holds m0 b l.
Proof using.
  intros * IM D T F. apply Genv.find_def_symbol in D. destruct D as (b1 & F1 & D1).
  assert (b1 = b) by (assert (Some b1 = Some b) by (rewrite <- F, <- F1; reflexivity); congruence). subst b1.
  unfold text in T. destruct (gvar_readonly v) eqn:RO; [ | discriminate]. destruct (gvar_volatile v) eqn:VO; [discriminate | ]. simpl in T.
  destruct (letters (gvar_init v)) as [w | ] eqn:L; [ | discriminate]. destruct (zle _ _); inv T.
  destruct (letters_are _ _ L) as [BY SZ].
  apply Genv.find_var_info_iff in D1. destruct (Genv.init_mem_characterization _ _ D1 IM) as (P1 & P2 & _ & P3).
  assert (PG: Genv.perm_globvar v = Readable) by (unfold Genv.perm_globvar; rewrite VO, RO; reflexivity).
  rewrite PG, SZ in *. constructor.
- eapply Genv.find_symbol_not_fresh; eauto.
- intros ofs k q. split; [apply P2 | ]. intros [R O]. eapply Mem.perm_implies; [apply Mem.perm_cur, P1; exact R | exact O].
- rewrite (P3 VO). f_equal. exact BY.
Qed.

(** ** The memory here is related to it *)

Hypothesis UNIQUE: list_norepet (map fst (prog_defs p)).

Definition good (a: PTree.t block * mem) : Prop :=
  (forall x b, (fst a)!x = Some b -> exists v l, (prog_defmap p)!x = Some (Gvar v) /\ text v = Some l /\ holds (snd a) b l)
  /\ (forall x y b, (fst a)!x = Some b -> (fst a)!y = Some b -> x = y).

Lemma add_good: forall a x, good a -> In x (prog_defs p) -> good (add_text a x).
Proof using UNIQUE.
  intros [t m] [x d] G I. unfold add_text. simpl. destruct d as [ | v]; auto.
  destruct (text v) as [l | ] eqn:T; auto. destruct (t!x) eqn:TX; auto.
  destruct (Mem.alloc m 0 (size l)) as [m1 b] eqn:A. destruct (Mem.storebytes m1 b 0 l) as [m2 | ] eqn:SB; auto.
  destruct (Mem.drop_perm m2 b 0 (size l) Readable) as [m3 | ] eqn:DP; auto.
  destruct G as [G1 G2]. simpl in G1, G2.
  assert (NEW: forall y b1, t!y = Some b1 -> b1 <> b).
  { intros y b1 Y ->. destruct (G1 _ _ Y) as (? & ? & _ & _ & H). eapply Mem.fresh_block_alloc; [exact A | apply H]. }
  split; simpl.
- intros y b1. rewrite PTree.gsspec. destruct (peq y x) as [-> | N]; intros Y.
  + inv Y. exists v, l. split; [apply prog_defmap_norepet; auto | ]. split; [exact T | ]. constructor.
    * eapply Mem.drop_perm_valid_block_1; eauto. eapply Mem.storebytes_valid_block_1; eauto. eapply Mem.valid_new_block; eauto.
    * intros ofs k q. split.
      -- intros P. assert (R: 0 <= ofs < size l).
         { eapply Mem.perm_alloc_3; [exact A | ]. eapply Mem.perm_storebytes_2; [exact SB | ]. eapply Mem.perm_drop_4; eauto. }
         split; [exact R | ]. eapply Mem.perm_drop_2; eauto.
      -- intros [R O]. eapply Mem.perm_implies; [eapply Mem.perm_drop_1; eauto | exact O].
    * rewrite (Mem.loadbytes_drop _ _ _ _ _ _ DP) by (right; right; right; constructor). eapply Mem.loadbytes_storebytes_same; eauto.
  + destruct (G1 _ _ Y) as (v1 & l1 & D1 & T1 & H). exists v1, l1. split; auto. split; auto.
    eapply holds_drop; [ | eapply NEW; eauto | exact DP]. eauto using holds_storebytes, holds_alloc.
- intros y z b1. rewrite !PTree.gsspec. destruct (peq y x), (peq z x); subst; auto; intros Y Z.
  + inv Y. exfalso. eapply NEW; eauto.
  + inv Z. exfalso. eapply NEW; eauto.
  + eauto.
Qed.

Lemma texts_good: good (texts_of p).
Proof using UNIQUE.
  unfold texts_of. assert (X: forall l a, good a -> incl l (prog_defs p) -> good (fold_left add_text l a)).
  { induction l; simpl; auto. intros a0 G I. apply IHl; [apply add_good; auto; apply I; left; auto | intros y Y; apply I; right; auto]. }
  apply X; [ | apply incl_refl]. split; simpl; intros *; rewrite PTree.gempty; discriminate.
Qed.

(** Each literal here goes to the one of the program. *)

Definition onto (t: PTree.t block) : meminj := fun b =>
  match find (fun x => eq_block (snd x) b) (PTree.elements t) with
  | Some (x, _) => match Genv.find_symbol ge x with Some b' => Some (b', 0) | None => None end
  | None => None
  end.

Lemma onto_inv: forall t b b' d, onto t b = Some (b', d) -> exists x, t!x = Some b /\ Genv.find_symbol ge x = Some b' /\ d = 0.
Proof using.
  unfold onto; intros * O. destruct (find _ _) as [[x b1] | ] eqn:F; [ | discriminate].
  apply find_some in F. destruct F as [I E]. simpl in E. destruct (eq_block b1 b); [subst b1 | discriminate].
  destruct (Genv.find_symbol ge x) eqn:FS; inv O. exists x. split; [apply PTree.elements_complete; auto | auto].
Qed.

Lemma onto_is: forall t m x b, good (t, m) -> t!x = Some b -> exists b', Genv.find_symbol ge x = Some b' /\ onto t b = Some (b', 0).
Proof using.
  intros * [G1 G2] T. simpl in *. destruct (G1 _ _ T) as (v & l & D & _). apply Genv.find_def_symbol in D. destruct D as (b' & F & _).
  exists b'. split; [exact F | ]. unfold onto. destruct (find _ _) as [[y b1] | ] eqn:FI.
- apply find_some in FI. destruct FI as [I E]. simpl in E. destruct (eq_block b1 b); [subst b1 | discriminate].
  apply PTree.elements_complete in I. rewrite (G2 _ _ _ I T). replace (Genv.find_symbol ge x) with (Some b') by (symmetry; exact F). reflexivity.
- apply PTree.elements_correct in T. eapply find_none in FI; [ | exact T]. simpl in FI. destruct (eq_block b b); [discriminate | congruence].
Qed.

Lemma letters_plain: forall l w, letters l = Some w -> forall v, In v w -> exists y, v = Byte y.
Proof using.
  induction l as [ | d l IH]; simpl; intros w E v I. inv E; contradiction. destruct d; try discriminate.
  destruct (letters l) as [r | ]; inv E. apply in_app_or in I. destruct I as [I | I]; [ | eauto].
  apply in_map_iff in I. destruct I as (y & <- & _). eauto.
Qed.

Lemma holds_at: forall m b l ofs, holds m b l -> 0 <= ofs < size l -> ZMap.get ofs (Mem.mem_contents m)!!b = nth (Z.to_nat ofs) l Undef.
Proof using.
  Local Transparent Mem.loadbytes.
  intros * [_ _ L] R. unfold Mem.loadbytes in L. destruct (Mem.range_perm_dec _ _ _ _ _ _); [ | discriminate].
  assert (X: Mem.getN (Z.to_nat (size l)) 0 (Mem.mem_contents m)!!b = l) by congruence.
  transitivity (nth (Z.to_nat (ofs - 0)) (Mem.getN (Z.to_nat (size l)) 0 (Mem.mem_contents m)!!b) Undef).
- rewrite Untouched.getN_at by lia. reflexivity.
- rewrite X. f_equal. f_equal. lia.
Qed.

Lemma texts_inject: forall m, (forall x v l b, (prog_defmap p)!x = Some (Gvar v) -> text v = Some l -> Genv.find_symbol ge x = Some b -> holds m b l) ->
  Mem.inject (onto (fst (texts_of p))) (snd (texts_of p)) m.
Proof using UNIQUE.
  intros m H. pose proof texts_good as G. destruct (texts_of p) as [t m0]. simpl.
  assert (B: forall b b' d, onto t b = Some (b', d) -> d = 0 /\ exists v l, text v = Some l /\ holds m0 b l /\ holds m b' l).
  { intros * O. apply onto_inv in O. destruct O as (x & T & F & ->). split; auto. destruct (proj1 G _ _ T) as (v & l & D & TV & H0). eauto 8. }
  constructor.
- constructor.
  + intros * J P. destruct (B _ _ _ J) as (-> & v & l & _ & H0 & H1). rewrite Z.add_0_r. apply H1. apply H0 in P. exact P.
  + intros * J _ _. destruct (B _ _ _ J) as (-> & _). apply Z.divide_0_r.
  + intros * J P. destruct (B _ _ _ J) as (-> & v & l & T & H0 & H1). rewrite Z.add_0_r. apply H0 in P. destruct P as [R _].
    rewrite (holds_at _ _ _ _ H0 R), (holds_at _ _ _ _ H1 R). unfold text in T. destruct (_ && _); [ | discriminate].
    destruct (letters _) as [w | ] eqn:L; [ | discriminate]. destruct (zle _ _); inv T.
    destruct (letters_plain _ _ L (nth (Z.to_nat ofs) l Undef)) as (y & ->); [apply nth_In; unfold size in R; lia | constructor].
- intros b N. destruct (onto t b) as [[b' d] | ] eqn:J; auto. destruct (B _ _ _ J) as (_ & v & l & _ & H0 & _). exfalso. apply N, H0.
- intros * J. destruct (B _ _ _ J) as (_ & v & l & _ & _ & H1). apply H1.
- intros b1 b1' d1 b2 b2' d2 o1 o2 N J1 J2 _ _. left. intros <-. apply onto_inv in J1. apply onto_inv in J2.
  destruct J1 as (x & T1 & F1 & _), J2 as (y & T2 & F2 & _). destruct (peq x y) as [<- | NE]; [congruence | ].
  exact (Genv.global_addresses_distinct ge NE F1 F2 eq_refl).
- intros * J P. destruct (B _ _ _ J) as (-> & v & l & T & H0 & _). split; [lia | ]. rewrite Z.add_0_r. apply Ptrofs.unsigned_range_2.
- intros * J P. destruct (B _ _ _ J) as (-> & v & l & _ & H0 & H1). rewrite Z.add_0_r in P. left. apply H0. apply H1 in P. exact P.
- intros * J _ _. apply (B _ _ _ J).
Qed.

(** Whenever the program gets to a call of one of these functions, the call does not reach [malloc]. *)

Theorem memoryless_with_right: forall l g, idle_in (memoryless_with p l) g = true ->
  forall fd, (prog_defmap p)!g = Some (Gfun fd) -> forall s0 t0 args k m, initial_state p s0 -> star loose_step ge s0 t0 (Callstate fd args k m) ->
  forall i r, runs ge k i (Callstate fd args k m) r -> ~ calls_malloc r.
Proof using STAY UNIQUE.
  intros * H fd D * IS S0 i r R. apply among_right in H. destruct H as (f & D1 & E). assert (fd = Internal f) by congruence. subst fd.
  destruct (star_keeps _ _ _ S0) as [KK HO]; [inv IS; exact Logic.I | ].
  eapply exact_right; [apply idlers_ok | exact KK | exact E | | | | apply texts_inject | exact R].
- intros x b T. pose proof texts_good as G. destruct (texts_of p) as [t m0]. eapply onto_is; eauto.
- intros b b' d x O F. apply onto_inv in O. destruct O as (y & T & F1 & _). destruct (peq x y) as [-> | NE]; [exact T | ].
  exfalso. exact (Genv.global_addresses_distinct ge NE F F1 eq_refl).
- intros x b F. destruct (star_runs_older _ _ _ S0) as [V _]. apply V. inv IS. eapply Genv.find_symbol_not_fresh; eauto.
- intros * D2 T F. apply HO. inv IS. eapply starts_with; eauto.
Qed.

End RUN.
