(** * Functions that release everything, because of their numbers

  A container can release its memory without a call that always does: [dynvec_int_shrink_to_fit(&v)] calls [free] if the container is empty.
  Whether it is depends on numbers. [Exact] runs a function on CompCert's own values and memory, but stops at [malloc]. Here the run goes on: it
  has the memory from [malloc] and [realloc] as well, and knows which blocks still have to be released.

  Such a call can fail, and some conditions are not known. Then the run goes both ways. [releases_all] is true if all these runs get to the end of the function,
  and nothing is left there.

  [realloc], [memcpy] and a few others have no body, and CompCert says nothing about them. That they do what C says is assumed: see [as_in_C]. *)

From compcert Require Import Coqlib Maps Errors AST Integers Values Memory Memdata Globalenvs Events.
From compcert Require Import Smallstep Ctypes Cop Clight.
From Stdlib Require Import String Classical_Prop.
From Verown Require Import Loose.
From Verown Require Import Ownership ClightMonitor Checker Frames Runs Provenance Promises Reach Exact Texts.

Local Open Scope string_scope.
Local Open Scope Z_scope.

(** ** What the functions without a body do *)

Definition header : Z := size_chunk Mptr.

(** Like [malloc] in CompCert: the size is stored before the block. *)

Definition give (m: mem) (sz: ptrofs) : option (mem * block) :=
  let (m1, b) := Mem.alloc m (- header) (Ptrofs.unsigned sz) in
  match Mem.store Mptr m1 b (- header) (Vptrofs sz) with Some m2 => Some (m2, b) | None => None end.

Definition as_size (v: val) : option ptrofs :=
  match v with
  | Vlong n => if Archi.ptr64 then Some (Ptrofs.of_int64 n) else None
  | Vint n => if Archi.ptr64 then None else Some (Ptrofs.of_int n)
  | _ => None end.

Definition size_of (m: mem) (b: block) : option ptrofs :=
  match Mem.load Mptr m b (- header) with Some v => as_size v | None => None end.

Definition release (m: mem) (b: block) : option mem :=
  match size_of m b with Some sz => Mem.free m b (- header) (Ptrofs.unsigned sz) | None => None end.

(** [realloc]: a new block with the old contents, and the old block is released. *)

Definition renew (m: mem) (b: block) (sz: ptrofs) : option (mem * block) :=
  match size_of m b, give m sz with
  | Some old, Some (m1, b1) =>
      match Mem.loadbytes m b 0 (Z.min (Ptrofs.unsigned old) (Ptrofs.unsigned sz)) with
      | Some l =>
          match Mem.storebytes m1 b1 0 l with
          | Some m2 => match release m2 b with Some m3 => Some (m3, b1) | None => None end
          | None => None end
      | None => None end
  | _, _ => None end.

(** [memcpy] and [memmove]. *)

Definition copy (m: mem) (b: block) (o: ptrofs) (b1: block) (o1: ptrofs) (n: ptrofs) : option mem :=
  match Mem.loadbytes m b1 (Ptrofs.unsigned o1) (Ptrofs.unsigned n) with
  | Some l => Mem.storebytes m b (Ptrofs.unsigned o) l
  | None => None end.

(** [strlen]: the number of characters before the first zero, if it is less than [n]. *)

Fixpoint text_length (n: nat) (m: mem) (b: block) (i: Z) : option Z :=
  match n with
  | O => None
  | S n => match Mem.load Mint8unsigned m b i with
           | Some (Vint x) => if Int.eq x Int.zero then Some 0 else option_map Z.succ (text_length n m b (i + 1))
           | _ => None end
  end.

Definition longest : nat := 1024.

Definition is_name (s: string) (l: list string) : bool := existsb (String.eqb s) l.

(** These change nothing in the memory that is followed here. *)

Definition readers : list string :=
  "strcmp" :: "strncmp" :: "memcmp" :: "strlen" :: "printf" :: "fprintf" :: "puts" :: "fputs" :: "putchar" :: "fflush" :: nil.

Definition copiers : list string := "memcpy" :: "memmove" :: nil.

(** These do not return. *)

Definition enders : list string := "abort" :: "exit" :: nil.

Definition known_functions : list string := "realloc" :: enders ++ copiers ++ readers.

(** ** Running it *)

Section RUN.

Variables (p: program) (texts: PTree.t block).

(** A state, the blocks that still have to be released, and the open calls: the functions and their arguments. *)

Record node : Type := mk_node { at_state: state; live: list block; calls: list (ident * list val) }.

(** What must hold in every state. The theorems do not need it. *)

Variable check: node -> bool.

Definition without (b: block) (l: list block) : list block := remove eq_block b l.

Definition outcomes (ef: external_function) (args: list val) (m: mem) (l: list block) : option (list (val * mem * list block)) :=
  let nothing := (Vnullptr, m, l) in
  match ef with
  | EF_malloc =>
      match args with
      | v :: _ => match as_size v with
                  | Some sz => match give m sz with
                               | Some (m1, b) => Some ((Vptr b Ptrofs.zero, m1, b :: l) :: nothing :: nil)
                               | None => None end
                  | None => None end
      | nil => None end
  | EF_free =>
      match args with
      | Vptr b o :: _ =>
          if Ptrofs.eq_dec o Ptrofs.zero then
            if in_dec eq_block b l then
            match release m b with Some m1 => Some ((Vundef, m1, without b l) :: nil) | None => None end
            else None else None
      | v :: _ => if Val.eq v Vnullptr then Some ((Vundef, m, l) :: nil) else None
      | nil => None end
  | EF_external name _ =>
      if String.eqb name "realloc" then
        match args with
        | v :: v1 :: _ =>
            match as_size v1 with
            | Some sz =>
                if Ptrofs.eq_dec sz Ptrofs.zero then None else
                match v with
                | Vptr b o =>
                    if Ptrofs.eq_dec o Ptrofs.zero then
                      if in_dec eq_block b l then
                      match renew m b sz with
                      | Some (m1, b1) => Some ((Vptr b1 Ptrofs.zero, m1, b1 :: without b l) :: nothing :: nil)
                      | None => None end
                      else None else None
                | _ => if Val.eq v Vnullptr then
                         match give m sz with
                         | Some (m1, b1) => Some ((Vptr b1 Ptrofs.zero, m1, b1 :: l) :: nothing :: nil)
                         | None => None end
                       else None
                end
            | None => None end
        | _ => None end
      else if is_name name copiers then
        match args with
        | Vptr b o :: Vptr b1 o1 :: v :: _ =>
            match as_size v with
            | Some n => match copy m b o b1 o1 n with Some m1 => Some ((Vptr b o, m1, l) :: nil) | None => None end
            | None => None end
        | _ => None end
      else if is_name name readers then
        let v := match args with
                 | Vptr b o :: _ => if String.eqb name "strlen" then
                                      match text_length longest m b (Ptrofs.unsigned o) with
                                      | Some n => Vptrofs (Ptrofs.repr n)
                                      | None => Vundef end
                                    else Vundef
                 | _ => Vundef end in
        Some ((v, m, l) :: nil)
      else if is_name name enders then Some nil
      else None
  | _ => None
  end.

(** A call of a function that does not return. *)

Definition ends_here (e: env) (s: statement) : bool :=
  match s with
  | Scall _ (Evar g (Tfunction _ _ _)) _ =>
      match e!g, (prog_defmap p)!g with
      | None, Some (Gfun (External (EF_external name _) _ _ _)) => is_name name enders
      | _, _ => false end
  | _ => false
  end.

Definition calls_after (s: state) (c: list (ident * list val)) : list (ident * list val) :=
  match s with
  | State _ (Scall _ (Evar g (Tfunction tys _ _)) al) _ e le m => (g, arguments p texts e le m al tys) :: c
  | Returnstate _ _ _ => tl c
  | _ => c
  end.

(** All states that can come next, or nothing if that is not known. At the end of the function nothing comes next, and nothing may be left.
  Nothing comes next, either, for a call after which the program ends: this run never gets to the end of the function, whatever is called. *)

Definition nexts (x: node) : option (list node) :=
  let s := at_state x in
  let to s1 := mk_node s1 (live x) (calls_after s (calls x)) in
  if check x then
    match next p texts s with
    | Some s1 => Some (to s1 :: nil)
    | None =>
        match s with
        | State f (Sifthenelse a s1 s2) k e le m => Some (to (State f s1 k e le m) :: to (State f s2 k e le m) :: nil)
        | State f (Scall optid a al) k e le m =>
            if match k with Kseq s _ => ends_here e s | _ => false end then Some nil else
            match a with
            | Evar g (Tfunction tys _ _) =>
                match e!g, (prog_defmap p)!g with
                | None, Some (Gfun (External _ _ _ _ as fd)) =>
                    Some (to (Callstate fd (arguments p texts e le m al tys) (Kcall optid f e le k) m) :: nil)
                | _, _ => None end
            | _ => None end
        | Callstate (External ef _ _ _) args k m =>
            option_map (map (fun o => match o with (v, m1, l) => mk_node (Returnstate v k m1) l (calls x) end)) (outcomes ef args m (live x))
        | Returnstate _ Kstop _ => match live x with nil => Some nil | _ => None end
        | _ => None
        end
    end
  else None.

(** [go n] takes up to [2^n] steps. *)

Definition one_step (w: list node) : option (list node) :=
  match w with
  | nil => Some nil
  | x :: w => match nexts x with Some l => Some (app l w) | None => None end
  end.

Fixpoint go (n: nat) (w: list node) : option (list node) :=
  match n with
  | O => one_step w
  | S n => match go n w with
           | Some ((_ :: _) as w1) => go n w1
           | r => r end
  end.

Definition releases_all (n: nat) (m: mem) (f: function) : bool :=
  match go n (mk_node (start m (Internal f)) nil nil :: nil) with Some nil => true | _ => false end.

End RUN.

(** ** What is assumed

  The functions without a body that are followed here do what C says. In [readers], [printf] and its relatives are meant without [%n]. *)

Definition nothing_else (p: program) (m m': mem) : Prop :=
  Mem.unchanged_on (fun b _ => forall x v, Genv.find_symbol (globalenv p) x = Some b -> (prog_defmap p)!x = Some (Gvar v) -> text v <> None) m m'.

Record as_in_C (p: program) : Prop := {
  ending: forall name sg args m t v m', is_name name enders = true -> ~ external_call (EF_external name sg) (globalenv p) args m t v m';
  reading: forall name sg args m t v m', is_name name readers = true ->
    external_call (EF_external name sg) (globalenv p) args m t v m' -> nothing_else p m m';
  measuring: forall sg b o more m t v m' n k, external_call (EF_external "strlen" sg) (globalenv p) (Vptr b o :: more) m t v m' ->
    text_length n m b (Ptrofs.unsigned o) = Some k -> v = Vptrofs (Ptrofs.repr k);
  copying: forall name sg b o b1 o1 n more m t v m', is_name name copiers = true ->
    external_call (EF_external name sg) (globalenv p) (Vptr b o :: Vptr b1 o1 :: Vptrofs n :: more) m t v m' ->
    copy m b o b1 o1 n = Some m' /\ v = Vptr b o;
  renewing: forall sg v sz more m t v' m', sz <> Ptrofs.zero ->
    external_call (EF_external "realloc" sg) (globalenv p) (v :: Vptrofs sz :: more) m t v' m' ->
    (v' = Vnullptr /\ m' = m) \/
    exists b1, v' = Vptr b1 Ptrofs.zero /\
      match v with Vptr b o => o = Ptrofs.zero /\ renew m b sz = Some (m', b1) | _ => give m sz = Some (m', b1) end
}.

(** In CompCert, [malloc] always finds memory. Here it may also return [NULL]. *)

Inductive may_step (ge: genv) : state -> state -> Prop :=
  | may_loose: forall s t s', loose_step ge s t s' -> may_step ge s s'
  | may_fail: forall targs tres cc args k m,
      may_step ge (Callstate (External EF_malloc targs tres cc) args k m) (Returnstate Vnullptr k m).

Inductive during (ge: genv) (K: cont) : state -> state -> Prop :=
  | during_none: forall s, during ge K s s
  | during_more: forall s1 s2 s3, ~ returned K s1 -> may_step ge s1 s2 -> during ge K s2 s3 -> during ge K s1 s3.

(** This step returns new memory. *)

Definition gives (s s': state) (b: block) : Prop :=
  match s, s' with
  | Callstate (External ef _ _ _) _ _ _, Returnstate (Vptr b1 _) _ _ =>
      b1 = b /\ (ef = EF_malloc \/ exists sg, ef = EF_external "realloc" sg)
  | _, _ => False end.

(** ** The proof *)

(** *** Memory operations here and in a real run *)

Lemma longest_more: longest = S (pred longest). Proof. reflexivity. Qed.

Local Opaque longest.

Lemma as_size_is: forall v sz, as_size v = Some sz -> v = Vptrofs sz.
Proof.
  unfold as_size, Vptrofs; intros. destruct v; try discriminate; destruct Archi.ptr64 eqn:A; inv H; f_equal; symmetry; first [apply Ptrofs.to_int64_of_int64; exact A | apply Ptrofs.to_int_of_int; exact A].
Qed.

Lemma size_as: forall sz, as_size (Vptrofs sz) = Some sz.
Proof.
  unfold as_size, Vptrofs; intros. destruct Archi.ptr64 eqn:A; f_equal; [apply Ptrofs.of_int64_to_int64 | apply Ptrofs.of_int_to_int]; auto.
Qed.

Lemma size_inject: forall j sz v, Val.inject j (Vptrofs sz) v -> v = Vptrofs sz.
Proof. unfold Vptrofs; intros. destruct Archi.ptr64; inv H; auto. Qed.

Lemma null_inject: forall j v, Val.inject j Vnullptr v -> v = Vnullptr.
Proof. unfold Vnullptr; intros. destruct Archi.ptr64; inv H; auto. Qed.

Lemma malloc_gives: forall ge args sz m t v m', extcall_malloc_sem ge args m t v m' -> hd_error args = Some (Vptrofs sz) ->
  exists b, give m sz = Some (m', b) /\ v = Vptr b Ptrofs.zero.
Proof.
  intros * EC H. destruct EC as [sz1 m ma b mc AL ST]. cbn [hd_error] in H.
  assert (X: as_size (Vptrofs sz1) = as_size (Vptrofs sz)) by congruence. rewrite !size_as in X. assert (sz1 = sz) by congruence. subst sz1.
  exists b. split; auto. unfold give, header. rewrite AL, ST. reflexivity.
Qed.

Lemma free_releases: forall ge args b m t v m', extcall_free_sem ge args m t v m' -> hd_error args = Some (Vptr b Ptrofs.zero) ->
  release m b = Some m' /\ v = Vundef.
Proof.
  intros * EC H. destruct EC as [b1 sz m m1 L F | m]; cbn [hd_error] in H.
- assert (b1 = b) by congruence. subst b1. split; auto. unfold release, size_of, header. rewrite L, size_as. exact F.
- unfold Vnullptr in H. destruct Archi.ptr64; discriminate.
Qed.

Lemma free_null: forall ge args m t v m', extcall_free_sem ge args m t v m' -> hd_error args = Some Vnullptr -> m' = m.
Proof.
  intros * EC H. destruct EC as [b1 sz m m1 L F | m]; cbn [hd_error] in H; auto.
  unfold Vnullptr in H. destruct Archi.ptr64; discriminate.
Qed.

Lemma give_same: forall j m m' sz m1 b m1' b', Mem.inject j m m' -> give m sz = Some (m1, b) -> give m' sz = Some (m1', b') ->
  exists j1, inject_incr j j1 /\ j1 b = Some (b', 0) /\ (forall x, x <> b -> j1 x = j x) /\ ~ Mem.valid_block m b /\ ~ Mem.valid_block m' b'
    /\ Mem.inject j1 m1 m1'.
Proof.
  unfold give; intros * I G G'. destruct (Mem.alloc m _ _) as [ma ba] eqn:A. destruct (Mem.alloc m' _ _) as [ma' ba'] eqn:A'.
  destruct (Mem.store _ ma _ _ _) as [m2 | ] eqn:ST; inv G. destruct (Mem.store _ ma' _ _ _) as [m2' | ] eqn:ST'; inv G'.
  destruct (Mem.alloc_parallel_inject _ _ _ _ _ _ _ _ _ I A (Z.le_refl _) (Z.le_refl _)) as (j1 & mb & bb & A2 & M2 & IN & J & OT).
  rewrite A' in A2. inv A2. exists j1. do 5 (split; [eauto using Mem.fresh_block_alloc | ]).
  edestruct Mem.store_mapped_inject with (v2 := Vptrofs sz) as (n & S2 & I2); [exact M2 | exact ST | exact J | | ].
  - unfold Vptrofs. destruct Archi.ptr64; constructor.
  - rewrite Z.add_0_r in S2. pose proof (eq_trans (eq_sym S2) ST') as X. inv X. exact I2.
Qed.

Lemma size_same: forall j m m' b b' sz sz', Mem.inject j m m' -> j b = Some (b', 0) -> size_of m b = Some sz -> size_of m' b' = Some sz' -> sz' = sz.
Proof.
  unfold size_of; intros * I J L L'. destruct (Mem.load _ m _ _) as [v | ] eqn:E; [ | discriminate].
  destruct (Mem.load_inject _ _ _ _ _ _ _ _ _ I E J) as (v2 & E2 & I2). rewrite Z.add_0_r in E2. rewrite E2 in L'.
  apply as_size_is in L. subst v. apply size_inject in I2. subst v2. rewrite size_as in L'. congruence.
Qed.

Lemma release_same: forall j m m' b b' m1 m1', Mem.inject j m m' -> j b = Some (b', 0) -> release m b = Some m1 -> release m' b' = Some m1' ->
  Mem.inject j m1 m1'.
Proof.
  unfold release; intros * I J R R'. destruct (size_of m b) as [sz | ] eqn:Z1; [ | discriminate]. destruct (size_of m' b') as [sz' | ] eqn:Z2; [ | discriminate].
  assert (sz' = sz) by (eapply size_same; eauto). subst sz'.
  destruct (Mem.free_parallel_inject _ _ _ _ _ _ _ _ _ I R J) as (n & F & I2). rewrite !Z.add_0_r in F. congruence.
Qed.

Lemma header_pos: 0 < header. Proof. unfold header. rewrite size_chunk_Mptr. destruct Archi.ptr64; lia. Qed.

Lemma release_freed: forall m b m1, release m b = Some m1 -> freed m1 b Ptrofs.zero.
Proof.
  unfold release, freed; intros * R. destruct (size_of m b) as [sz | ]; [ | discriminate]. change (Ptrofs.unsigned Ptrofs.zero) with 0.
  eapply Mem.perm_free_2; eauto. pose proof header_pos. unfold header in *. pose proof (Ptrofs.unsigned_range sz). lia.
Qed.

Lemma renew_freed: forall m b sz m1 b1, renew m b sz = Some (m1, b1) -> freed m1 b Ptrofs.zero.
Proof.
  unfold renew; intros * R. destruct (size_of m b); [ | discriminate]. destruct (give m sz) as [[ma ba] | ]; [ | discriminate].
  destruct (Mem.loadbytes _ _ _ _); [ | discriminate]. destruct (Mem.storebytes _ _ _ _) as [m2 | ]; [ | discriminate].
  destruct (release m2 b) eqn:F; inv R. eapply release_freed; eauto.
Qed.

Lemma renew_same: forall j m m' b b' sz m1 b1 m1' b1', Mem.inject j m m' -> j b = Some (b', 0) ->
  renew m b sz = Some (m1, b1) -> renew m' b' sz = Some (m1', b1') ->
  exists j1, inject_incr j j1 /\ j1 b1 = Some (b1', 0) /\ (forall x, x <> b1 -> j1 x = j x) /\ ~ Mem.valid_block m b1 /\ ~ Mem.valid_block m' b1'
    /\ Mem.inject j1 m1 m1'.
Proof.
  unfold renew; intros * I J R R'.
  destruct (size_of m b) as [old | ] eqn:Z1; [ | discriminate]. destruct (size_of m' b') as [old' | ] eqn:Z2; [ | discriminate].
  assert (old' = old) by (eapply size_same; eauto). subst old'.
  destruct (give m sz) as [[ma ba] | ] eqn:G; [ | discriminate]. destruct (give m' sz) as [[ma' ba'] | ] eqn:G'; [ | discriminate].
  destruct (Mem.loadbytes m _ _ _) as [l | ] eqn:L; [ | discriminate]. destruct (Mem.loadbytes m' _ _ _) as [l' | ] eqn:L'; [ | discriminate].
  destruct (Mem.storebytes ma _ _ _) as [m2 | ] eqn:W; [ | discriminate]. destruct (Mem.storebytes ma' _ _ _) as [m2' | ] eqn:W'; [ | discriminate].
  destruct (release m2 b) eqn:F; inv R. destruct (release m2' b') eqn:F'; inv R'.
  destruct (give_same _ _ _ _ _ _ _ _ I G G') as (j1 & IN & J1 & OT & N & N' & I1).
  destruct (Mem.loadbytes_inject _ _ _ _ _ _ _ _ _ I L J) as (l2 & L2 & V). rewrite Z.add_0_l in L2. rewrite L' in L2. inv L2.
  edestruct Mem.storebytes_mapped_inject as (n & W2 & I2); [exact I1 | exact W | exact J1 | | ].
  { eapply list_forall2_imply; [exact V | ]. intros. eapply memval_inject_incr; eauto. }
  rewrite Z.add_0_l in W2. rewrite W' in W2. inv W2.
  exists j1. do 5 (split; [auto | ]). exact (release_same _ _ _ _ _ _ _ I2 (IN _ _ _ J) F F').
Qed.

Lemma copy_same: forall j m m' b o b' o' b1 o1 b1' o1' n m1 m1', Mem.inject j m m' -> Val.inject j (Vptr b o) (Vptr b' o') ->
  Val.inject j (Vptr b1 o1) (Vptr b1' o1') -> copy m b o b1 o1 n = Some m1 -> copy m' b' o' b1' o1' n = Some m1' -> Mem.inject j m1 m1'.
Proof.
  unfold copy; intros * SM IP IV A A'.
  destruct (Mem.loadbytes m _ _ _) as [bytes1 | ] eqn:LB; [ | discriminate]. destruct (Mem.loadbytes m' _ _ _) as [bytes | ] eqn:LB'; [ | discriminate].
  destruct (zlt 0 (Ptrofs.unsigned n)) as [POS | ZERO].
- assert (R: Mem.perm m b1 (Ptrofs.unsigned o1) Cur Nonempty).
  { apply Mem.loadbytes_range_perm in LB. eapply Mem.perm_implies; [apply LB; lia | constructor]. }
  assert (LEN: Z.of_nat (List.length bytes1) = Ptrofs.unsigned n).
  { rewrite (Mem.loadbytes_length _ _ _ _ _ LB). apply Z2Nat.id. lia. }
  assert (R2: Mem.perm m b (Ptrofs.unsigned o) Cur Nonempty).
  { apply Mem.storebytes_range_perm in A. eapply Mem.perm_implies; [apply A; lia | constructor]. }
  inv IP. inv IV.
  assert (E1: Ptrofs.unsigned (Ptrofs.add o (Ptrofs.repr delta)) = Ptrofs.unsigned o + delta) by (eapply Mem.address_inject; eauto).
  assert (E2: Ptrofs.unsigned (Ptrofs.add o1 (Ptrofs.repr delta0)) = Ptrofs.unsigned o1 + delta0) by (eapply Mem.address_inject; eauto).
  edestruct Mem.loadbytes_inject as (bytes2 & L2 & I2); [exact SM | exact LB | eassumption | ].
  edestruct Mem.storebytes_mapped_inject as (m2 & S2 & I3); [exact SM | exact A | eassumption | exact I2 | ].
  rewrite E2 in LB'. rewrite E1 in A'. congruence.
- assert (NIL: forall m b ofs bytes, Mem.loadbytes m b ofs (Ptrofs.unsigned n) = Some bytes -> bytes = nil).
  { intros * L. apply Mem.loadbytes_length in L. rewrite Z_to_nat_neg in L by lia. destruct bytes0; auto; discriminate. }
  apply NIL in LB. apply NIL in LB'. subst. inv IP. eapply Mem.storebytes_empty_inject; eauto.
Qed.

Lemma text_length_same: forall j m m' b b' d, Mem.inject j m m' -> j b = Some (b', d) ->
  forall n i k, text_length n m b i = Some k -> text_length n m' b' (i + d) = Some k.
Proof.
  intros * I J. induction n; simpl; intros i k L; [discriminate | ].
  destruct (Mem.load _ m _ _) as [v | ] eqn:E; [ | discriminate].
  destruct (Mem.load_inject _ _ _ _ _ _ _ _ _ I E J) as (v2 & E2 & I2). rewrite E2. destruct v; try discriminate. inv I2.
  destruct (Int.eq i0 Int.zero); auto. destruct (text_length n m b (i + 1)) as [k1 | ] eqn:T; [ | discriminate].
  apply IHn in T. replace (i + d + 1) with (i + 1 + d) by lia. rewrite T. exact L.
Qed.

Lemma unchanged_inject: forall j P m1 m2 m2', Mem.inject j m1 m2 -> Mem.unchanged_on P m2 m2' ->
  (forall b b' d ofs, j b = Some (b', d) -> P b' ofs) -> Mem.inject j m1 m2'.
Proof.
  intros * I U H. destruct I as [[I1 I2 I3] F M N R PI]. destruct U as [UN UP UC].
  assert (V: forall b, Mem.valid_block m2 b -> Mem.valid_block m2' b) by (unfold Mem.valid_block; intros; extlia).
  constructor; auto.
- constructor; auto.
  + intros * J X. apply UP; eauto.
  + intros * J X. rewrite UC; eauto.
- eauto.
- intros * J X. eapply PI; eauto. apply UP; eauto.
Qed.

(** *** One step *)

Section PROOF.

Variables (p: program) (texts: PTree.t block) (check: node -> bool).
Let ge := globalenv p.
Hypothesis C: as_in_C p.
Hypothesis TG: forall x b, texts!x = Some b -> exists v, (prog_defmap p)!x = Some (Gvar v) /\ text v <> None.
Variable K: cont.
Hypothesis KK: is_call_cont K.

(** Such a call never returns. *)

Definition lost (r: state) : Prop :=
  (exists o f e le s k, ends_here p e s = true /\ (height K <= height k)%nat /\ over (Kcall o f e le (Kseq s k)) (cont_in r))
  \/ match r with
     | State _ s k e _ _ =>
         (ends_here p e s = true /\ (height K <= height k)%nat)
         \/ (s = Sskip /\ exists s1 k1, k = Kseq s1 k1 /\ ends_here p e s1 = true /\ (height K <= height k1)%nat)
     | Callstate (External (EF_external name _) _ _ _) _ _ _ => is_name name enders = true
     | _ => False end.

Lemma lost_returned: forall r, lost r -> ~ returned K r.
Proof.
  intros r L (v & m & ->). destruct L as [(o & f & e & le & s & k & _ & H & O) | []]. simpl in O. apply over_height in O. simpl in O. lia.
Qed.

Lemma callee_is: forall e le m g ty1 ty2 cc v fd fd1, e!g = None -> (prog_defmap p)!g = Some (Gfun fd1) ->
  eval_expr ge e le m (Evar g (Tfunction ty1 ty2 cc)) v -> Genv.find_funct ge v = Some fd -> fd = fd1.
Proof using.
  intros * E D V FF. inv V. match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end; [congruence | ].
  match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end; try discriminate.
  simpl in FF. destruct (Ptrofs.eq_dec _ _); [ | discriminate].
  apply Genv.find_def_symbol in D. destruct D as (b1 & D1 & D2).
  match goal with X: Genv.find_symbol _ g = Some ?b2 |- _ =>
    assert (b2 = b1) by (assert (Z: Genv.find_symbol ge g = Some b1) by exact D1; congruence); subst b2 end.
  apply Genv.find_funct_ptr_iff in FF.
  assert (Z: Genv.find_def (globalenv p) b1 = Some (Gfun fd1)) by exact D2.
  assert (Z1: Genv.find_def (globalenv p) b1 = Some (Gfun fd)) by exact FF. congruence.
Qed.

Lemma lost_step: forall r r1, lost r -> may_step ge r r1 -> lost r1.
Proof using C.
  intros r r1 L ST. destruct ST as [r t r1 ST | ].
- destruct L as [(o & f & e & le & s & k & E & H & O) | L].
  + destruct (classic (returned (Kcall o f e le (Kseq s k)) r)) as [(v & m & ->) | NR].
    * inv_loose ST. right. right. split; auto. exists s, k. auto.
    * left. exists o, f, e, le, s, k. split; [exact E | ]. split; [exact H | ]. eapply step_over; eauto.
  + destruct r as [f s k e le m | fd args k m | ]; [ | | contradiction].
    * destruct L as [[E H] | (-> & s1 & k1 & -> & E & H)].
      -- destruct s; try discriminate. simpl in E. destruct e0; try discriminate. destruct t0; try discriminate.
         destruct (e!i) eqn:EI; [discriminate | ]. destruct ((prog_defmap p)!i) as [[[ | ef t2 t3 c2] | ] | ] eqn:D; try discriminate.
         destruct ef; try discriminate.
         inv_loose ST; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end).
         match goal with X: eval_expr _ _ _ _ _ _ |- _ => eapply callee_is in X; eauto end. subst. right. exact E.
      -- inv_loose ST; try contradiction. right. left. auto.
    * destruct fd as [ | [ | | | | | | | | | | | ] ? ? ?]; try contradiction.
      inv_loose ST. exfalso. eapply (ending _ C); eauto.
- left. destruct L as [L | []]. exact L.
Qed.

(** The arguments of a call of a function without a body: a real call may have more. *)

Definition begins (j: meminj) (args args': list val) : Prop :=
  exists l more, args' = (l ++ more)%list /\ list_forall2 (Val.inject j) args l.

Definition covers (j: meminj) (s r: state) : Prop :=
  match s with
  | Callstate (External _ _ _ _ as fd) args k m =>
      match r with
      | Callstate fd' args' k' m' => fd' = fd /\ same_cont K j k k' /\ begins j args args' /\ Mem.inject j m m'
      | _ => False end
  | _ => same K j s r
  end.

Lemma arguments_begin: forall j e e' le le' m m', same_env j e e' -> same_temps j le le' -> Mem.inject j m m' -> seen p texts j ->
  forall al tl vl, eval_exprlist ge e' le' m' al tl vl -> forall tys, extends tys tl -> begins j (arguments p texts e le m al tys) vl.
Proof.
  intros * E T M TX. induction 1; intros tys1 X.
- destruct tys1 as [ | ty1 tys1]; [ | specialize (X O ty1 eq_refl); discriminate].
  exists nil, nil. split; auto. destruct al; constructor.
- destruct tys1 as [ | ty1 tys1]; [exists nil; eexists; split; [reflexivity | constructor] | ].
  pose proof (X O ty1 eq_refl) as Y. inv Y. destruct (IHeval_exprlist tys1) as (l & more & -> & L).
  { intros i ty2 Z. exact (X (S i) ty2 Z). }
  exists (v2 :: l), more. split; auto. simpl. constructor; auto. eapply converted_same; eauto.
Qed.

Lemma image: forall j b b' d, seen p texts j -> clear p texts j -> j b = Some (b', d) ->
  forall x v, Genv.find_symbol ge x = Some b' -> (prog_defmap p)!x = Some (Gvar v) -> text v <> None.
Proof using TG.
  intros * _ CL J x v F D. pose proof (CL _ _ _ _ J F) as T. destruct (TG _ _ T) as (v1 & D1 & N). congruence.
Qed.

Definition owned (j: meminj) (l: list block) : Prop := forall b, In b l -> exists b', j b = Some (b', 0).

(** What is known after a call of a function without a body. *)

Lemma outcome_same: forall ef tys res cc args args' j m m' k k' t v' m1' l r,
  outcomes ef args m l = Some r -> begins j args args' -> Mem.inject j m m' -> seen p texts j -> clear p texts j -> symbols_valid p m' -> owned j l ->
  external_call ef ge args' m' t v' m1' ->
  exists v m1 l1 j1, In (v, m1, l1) r /\ inject_incr j j1 /\ clear p texts j1 /\ Val.inject j1 v v' /\ Mem.inject j1 m1 m1' /\ owned j1 l1
    /\ (forall b b', In b l -> j b = Some (b', 0) -> In b l1 \/ freed m1' b' Ptrofs.zero)
    /\ (forall b', gives (Callstate (External ef tys res cc) args' k' m') (Returnstate v' k m1') b' -> exists b, In b l1 /\ j1 b = Some (b', 0)).
Proof using C TG.
  intros * O (a1 & more & -> & A) M TX CL UP OW EC.
  (* a new block *)
  assert (NEW: forall j1 b b' (l0: list block), inject_incr j j1 -> j1 b = Some (b', 0) -> (forall x, x <> b -> j1 x = j x) -> ~ Mem.valid_block m' b' ->
    (forall x, In x l0 -> In x l) -> clear p texts j1 /\ owned j1 (b :: l0)).
  { intros * IN J1 OT N SUB. split.
    - intros x x' d y J F. destruct (eq_block x b) as [-> | NE]; [ | rewrite OT in J by exact NE; eapply CL; eauto].
      exfalso. apply N. rewrite J1 in J. inv J. eapply UP; eauto.
    - intros x [<- | I]; [eauto | ]. destruct (OW x) as (x' & J); auto. exists x'. auto. }
  assert (SAME: exists j1, j1 = j) by eauto. destruct SAME as (j0 & E0).
  assert (REMOVED: forall b b' m2, j b = Some (b', 0) -> freed m2 b' Ptrofs.zero ->
    forall x x', In x l -> j x = Some (x', 0) -> In x (without b l) \/ freed m2 x' Ptrofs.zero).
  { intros * J F x x' I J'. destruct (eq_block x b) as [-> | NE]; [right; congruence | left; apply in_in_remove; auto]. }
  assert (SUB: forall b x, In x (without b l) -> In x l) by (intros b x I; apply in_remove in I; apply I).
  assert (FAIL: v' = Vnullptr -> m1' = m' -> In (Vnullptr, m, l) r -> exists v m1 l1 j1, In (v, m1, l1) r /\ inject_incr j j1 /\ clear p texts j1 /\ Val.inject j1 v v' /\ Mem.inject j1 m1 m1' /\ owned j1 l1
    /\ (forall b b', In b l -> j b = Some (b', 0) -> In b l1 \/ freed m1' b' Ptrofs.zero)
    /\ (forall b', gives (Callstate (External ef tys res cc) (a1 ++ more) k' m') (Returnstate v' k m1') b' -> exists b, In b l1 /\ j1 b = Some (b', 0))).
  { intros -> -> I. exists Vnullptr, m, l, j. split; [exact I | ]. split; [apply inject_incr_refl | ]. split; [exact CL | ].
    split; [unfold Vnullptr; destruct Archi.ptr64; constructor | ]. split; [exact M | ]. split; [exact OW | ]. split; [auto | ].
    intros b' G. unfold gives, Vnullptr in G. destruct Archi.ptr64; contradiction. }
  assert (GIVEN: forall sz mb b b', give m sz = Some (mb, b) -> give m' sz = Some (m1', b') -> v' = Vptr b' Ptrofs.zero -> In (Vptr b Ptrofs.zero, mb, b :: l) r ->
    exists v m1 l1 j1, In (v, m1, l1) r /\ inject_incr j j1 /\ clear p texts j1 /\ Val.inject j1 v v' /\ Mem.inject j1 m1 m1' /\ owned j1 l1
    /\ (forall b b', In b l -> j b = Some (b', 0) -> In b l1 \/ freed m1' b' Ptrofs.zero)
    /\ (forall b', gives (Callstate (External ef tys res cc) (a1 ++ more) k' m') (Returnstate v' k m1') b' -> exists b, In b l1 /\ j1 b = Some (b', 0))).
  { intros * G G' -> I. destruct (give_same _ _ _ _ _ _ _ _ M G G') as (j1 & IN & J1 & OT & _ & N & I1).
    destruct (NEW j1 b b' l IN J1 OT N (fun x H => H)) as [N1 N2].
    exists (Vptr b Ptrofs.zero), mb, (b :: l), j1. split; [exact I | ]. split; [exact IN | ]. split; [exact N1 | ].
    split; [econstructor; eauto | ]. split; [exact I1 | ]. split; [exact N2 | ]. split; [simpl; auto | ].
    intros b1 [-> _]. exists b. split; [left; auto | exact J1]. }
  assert (STAYS: forall v mb, r = (v, mb, l) :: nil -> Val.inject j v v' -> Mem.inject j mb m1' -> ef <> EF_malloc -> (forall sg, ef <> EF_external "realloc" sg) ->
    exists v m1 l1 j1, In (v, m1, l1) r /\ inject_incr j j1 /\ clear p texts j1 /\ Val.inject j1 v v' /\ Mem.inject j1 m1 m1' /\ owned j1 l1
    /\ (forall b b', In b l -> j b = Some (b', 0) -> In b l1 \/ freed m1' b' Ptrofs.zero)
    /\ (forall b', gives (Callstate (External ef tys res cc) (a1 ++ more) k' m') (Returnstate v' k m1') b' -> exists b, In b l1 /\ j1 b = Some (b', 0))).
  { intros * -> V MB N1 N2. exists v, mb, l, j. split; [left; auto | ]. split; [apply inject_incr_refl | ]. do 5 (split; [auto | ]).
    intros b' G. destruct v'; try contradiction. destruct G as [_ [G | (sg & G)]]; [contradiction | destruct (N2 _ G)]. }
  clear j0 E0.
  destruct ef; cbn [outcomes] in O; try discriminate O.
- (* a function of the C library *)
  destruct (String.eqb name "realloc") eqn:RE; [apply String.eqb_eq in RE; subst name | ].
  + inv A; [discriminate | ]. match goal with X: list_forall2 _ _ _ |- _ => inv X end; [discriminate | ].
    match goal with X: Val.inject j a1 b1 |- _ => rename X into V1 | X: Val.inject j a0 b1 |- _ => rename X into V1 end.
    match type of O with match as_size ?w with _ => _ end = _ => destruct (as_size w) as [sz | ] eqn:Z1; [ | discriminate]; apply as_size_is in Z1; subst w end.
    match goal with X: Val.inject j (Vptrofs sz) _ |- _ => apply size_inject in X; subst end.
    destruct (Ptrofs.eq_dec sz Ptrofs.zero) as [ | NZ]; [discriminate | ].
    destruct (renewing _ C _ _ _ _ _ _ _ _ NZ EC) as [[-> ->] | (b2 & -> & RN)].
    * apply FAIL; auto. destruct a0; repeat (match type of O with (if ?x then _ else _) = _ => destruct x; try discriminate | match ?x with _ => _ end = _ => destruct x as [[? ?] | ]; try discriminate end); inv O; simpl; auto.
    * assert (NUL: a0 = Vnullptr -> (match give m sz with Some (m1, b1) => Some ((Vptr b1 Ptrofs.zero, m1, b1 :: l) :: (Vnullptr, m, l) :: nil) | None => None end) = Some r -> 
        exists b mb, give m sz = Some (mb, b) /\ In (Vptr b Ptrofs.zero, mb, b :: l) r).
      { intros _ X. destruct (give m sz) as [[mb b] | ]; inv X. exists b, mb. simpl. auto. }
      destruct (Val.eq a0 Vnullptr) as [EN | NN].
      { assert (X: exists b mb, give m sz = Some (mb, b) /\ In (Vptr b Ptrofs.zero, mb, b :: l) r).
        { apply NUL; auto. subst a0. unfold Vnullptr in *. destruct Archi.ptr64; exact O. }
        destruct X as (b & mb & G & I). subst a0. apply null_inject in V1. subst b1.
        assert (G': give m' sz = Some (m1', b2)) by (unfold Vnullptr in RN; destruct Archi.ptr64; exact RN).
        eapply GIVEN; eauto. }
      destruct a0; try discriminate. destruct (Ptrofs.eq_dec i Ptrofs.zero) as [-> | ]; [ | discriminate].
      destruct (in_dec eq_block b l) as [IL | ]; [ | discriminate]. destruct (renew m b sz) as [[mb bn] | ] eqn:R; inv O.
      destruct (OW _ IL) as (b' & J). inv V1. rewrite J in *. match goal with X: Some _ = Some _ |- _ => inv X end.
      destruct RN as [_ RN]. destruct (renew_same _ _ _ _ _ _ _ _ _ _ M J R RN) as (j1 & IN & J1 & OT & _ & N & I1).
      destruct (NEW j1 bn b2 (without b l) IN J1 OT N (SUB b)) as [N1 N2].
      exists (Vptr bn Ptrofs.zero), mb, (bn :: without b l), j1. split; [left; auto | ]. split; [exact IN | ]. split; [exact N1 | ].
      split; [econstructor; eauto | ]. split; [exact I1 | ]. split; [exact N2 | ]. split.
      { intros x x' I J'. destruct (REMOVED _ _ _ J (renew_freed _ _ _ _ _ RN) _ _ I J'); simpl; auto. }
      intros b1 [-> _]. exists bn. split; [left; auto | exact J1].
  + assert (NR: forall sg0, EF_external name sg <> EF_external "realloc" sg0) by (intros sg0 X; inv X; discriminate RE).
    destruct (is_name name copiers) eqn:CO.
    * destruct args as [ | [ | | | | | b o] [ | [ | | | | | b2 o2] [ | w args]]]; try discriminate.
      destruct (as_size w) as [n | ] eqn:Z1; [ | discriminate]. apply as_size_is in Z1. subst w.
      destruct (copy m b o b2 o2 n) as [mb | ] eqn:CP; inv O.
      inv A. match goal with X: list_forall2 _ _ _ |- _ => inv X end. match goal with X: list_forall2 _ _ _ |- _ => inv X end.
      match goal with X: Val.inject j (Vptrofs n) _ |- _ => apply size_inject in X; subst end.
      match goal with X: Val.inject j (Vptr b o) ?w |- _ => rename X into V1; assert (P1: exists b' o', w = Vptr b' o') by (inv V1; eauto); destruct P1 as (b' & o' & ->) end.
      match goal with X: Val.inject j (Vptr b2 o2) ?w |- _ => rename X into V2; assert (P1: exists b' o', w = Vptr b' o') by (inv V2; eauto); destruct P1 as (b2' & o2' & ->) end.
      destruct (copying _ C _ _ _ _ _ _ _ _ _ _ _ _ CO EC) as [CP' ->].
      eapply STAYS; [reflexivity | exact V1 | exact (copy_same _ _ _ _ _ _ _ _ _ _ _ _ _ _ M V1 V2 CP CP') | discriminate | exact NR].
    * destruct (is_name name readers) eqn:RD.
      -- inv O. assert (MI: Mem.inject j m m1').
         { eapply unchanged_inject; [exact M | eapply reading; eauto | ]. simpl. intros * J x v. eapply image; eauto. }
         eapply STAYS; [reflexivity | | exact MI | discriminate | exact NR].
         destruct args as [ | [ | | | | | b o] args]; auto. destruct (String.eqb name "strlen") eqn:SL; auto.
         apply String.eqb_eq in SL. subst name. destruct (text_length longest m b (Ptrofs.unsigned o)) as [n | ] eqn:TL; auto.
         inv A. match goal with X: Val.inject j (Vptr b o) _ |- _ => inv X end.
         assert (AD: Ptrofs.unsigned (Ptrofs.add o (Ptrofs.repr delta)) = Ptrofs.unsigned o + delta).
         { eapply Mem.address_inject; [exact M | | eassumption]. rewrite longest_more in TL. cbn [text_length] in TL.
           destruct (Mem.load Mint8unsigned m b (Ptrofs.unsigned o)) eqn:LD; [ | discriminate].
           apply Mem.load_valid_access in LD. destruct LD as [LD _]. eapply Mem.perm_implies; [apply LD; simpl; lia | constructor]. }
         rewrite (measuring _ C _ _ _ _ _ _ _ _ longest n EC).
         { unfold Vptrofs. destruct Archi.ptr64; constructor. }
         rewrite AD. eapply text_length_same; eauto.
      -- destruct (is_name name enders) eqn:EN; [ | discriminate]. exfalso. eapply (ending _ C); eauto.
- (* malloc *)
  destruct args as [ | w args]; [discriminate | ]. destruct (as_size w) as [sz | ] eqn:Z1; [ | discriminate]. apply as_size_is in Z1. subst w.
  inv A. match goal with X: Val.inject j (Vptrofs sz) _ |- _ => apply size_inject in X; subst end.
  destruct (give m sz) as [[mb b] | ] eqn:G; inv O. destruct (malloc_gives _ _ _ _ _ _ _ EC eq_refl) as (b' & G' & ->).
  eapply GIVEN; [exact G | exact G' | reflexivity | left; reflexivity].
- (* free *)
  destruct args as [ | w args]; [discriminate | ]. inv A. match goal with X: Val.inject j w _ |- _ => rename X into V1 end.
  destruct (Val.eq w Vnullptr) as [EN | NN].
  { assert (r = (Vundef, m, l) :: nil) by (subst w; unfold Vnullptr in O; destruct Archi.ptr64; congruence). subst w r.
    apply null_inject in V1. subst. apply free_null in EC; [ | reflexivity]. subst m1'.
    eapply STAYS; [reflexivity | auto | exact M | discriminate | discriminate]. }
  destruct w; try discriminate. destruct (Ptrofs.eq_dec i Ptrofs.zero) as [-> | ]; [ | discriminate].
  destruct (in_dec eq_block b l) as [IL | ]; [ | discriminate]. destruct (release m b) as [mb | ] eqn:R; inv O.
  destruct (OW _ IL) as (b' & J). inv V1. rewrite J in *. match goal with X: Some _ = Some _ |- _ => inv X end.
  destruct (free_releases _ _ _ _ _ _ _ EC eq_refl) as [R' ->].
  exists Vundef, mb, (without b l), j. split; [left; auto | ]. split; [apply inject_incr_refl | ]. split; [exact CL | ]. split; [auto | ].
  split; [eapply release_same; eauto | ]. split; [intros x I; apply OW; eauto | ]. split; [ | intros ? []].
  intros x x' I J'. eapply REMOVED; eauto. eapply release_freed; eauto.
Qed.

Lemma covers_same: forall j s r, same K j s r -> covers j s r.
Proof using.
  intros * SA. destruct s as [ | [f | ] args k m | ]; try exact SA. inv SA. simpl. do 2 (split; [auto | ]). split; auto.
  exists args', nil. rewrite app_nil_r. auto.
Qed.

Lemma covers_inside: forall j s r, covers j s r -> match s with Callstate (External _ _ _ _) _ _ _ => False | _ => True end -> same K j s r.
Proof using. intros * CV N. destruct s as [ | [f | ] args k m | ]; try exact CV. contradiction. Qed.

Lemma same_height: forall j k k', same_cont K j k k' -> (height K <= height k')%nat.
Proof using. induction 1; simpl; lia. Qed.

Lemma stops: forall j k, same_cont K j k K -> k = Kstop.
Proof using.
  assert (X: forall j k k', same_cont K j k k' -> k' = K -> k = Kstop); [ | eauto].
  destruct 1 as [ | s k k' S1 | s1 s2 k k' S1 | s1 s2 k k' S1 | k k' S1 | o f e e' le le' k k' _ _ S1]; intros E; auto;
  apply same_height in S1; rewrite <- E in S1; simpl in S1; lia.
Qed.

Lemma same_external: forall j s fd args k m, same K j s (Callstate fd args k m) -> exists args1 k1 m1, s = Callstate fd args1 k1 m1.
Proof using. intros * SA. inversion SA; subst; eauto. Qed.

Lemma ends_same: forall j e e' s, same_env j e e' -> ends_here p e s = true -> ends_here p e' s = true.
Proof using.
  intros * E H. destruct s; try discriminate. simpl in *. destruct e0; try discriminate. destruct t; try discriminate.
  specialize (E i). destruct (e!i) as [ | ]; [discriminate | ]. destruct (e'!i); [contradiction | exact H].
Qed.

(** Where a real run is, if it is not [lost]. *)

Record at_node (x: node) (j: meminj) (r: state) : Prop := {
  a_seen: seen p texts j;
  a_clear: clear p texts j;
  a_valid: symbols_valid p (memory r);
  a_covers: covers j (at_state x) r;
  a_owned: owned j (live x)
}.

Lemma may_older: forall r r1, may_step ge r r1 -> older (memory r) (memory r1).
Proof using. intros * ST. destruct ST; [exact (older_step _ _ _ _ H) | apply older_refl]. Qed.

Lemma node_step: forall x l j r r1, nexts p texts check x = Some l -> at_node x j r -> ~ returned K r -> may_step ge r r1 ->
  lost r1 \/ exists x1 j1, In x1 l /\ inject_incr j j1 /\ at_node x1 j1 r1
    /\ (forall b b', In b (live x) -> j b = Some (b', 0) -> In b (live x1) \/ freed (memory r1) b' Ptrofs.zero)
    /\ (forall b', gives r r1 b' -> exists b, In b (live x1) /\ j1 b = Some (b', 0)).
Proof using C TG KK.
  intros * N [TX CL UP CV OW] NR ST.
  assert (UP1: symbols_valid p (memory r1)) by (intros y b F; exact (proj1 (may_older _ _ ST) _ (UP _ _ F))).
  unfold nexts in N. destruct (check x); [ | discriminate].
  assert (MOVE: forall s1 c j1, In (mk_node s1 (live x) c) l -> inject_incr j j1 -> clear p texts j1 -> covers j1 s1 r1 -> (forall b', ~ gives r r1 b') ->
    lost r1 \/ exists x1 j1, In x1 l /\ inject_incr j j1 /\ at_node x1 j1 r1
    /\ (forall b b', In b (live x) -> j b = Some (b', 0) -> In b (live x1) \/ freed (memory r1) b' Ptrofs.zero)
    /\ (forall b', gives r r1 b' -> exists b, In b (live x1) /\ j1 b = Some (b', 0))).
  { intros * I IN CL1 CV1 G. right. exists (mk_node s1 (live x) c), j1. split; [exact I | ]. split; [exact IN | ]. split; [ | split; [auto | intros b' X; destruct (G b' X)]].
    constructor; auto; [eapply seen_more; eauto | ]. intros b B. destruct (OW _ B) as (b' & J). exists b'. auto. }
  destruct (next p texts (at_state x)) as [s1 | ] eqn:NX.
- inv N. assert (IS: match at_state x with Callstate (External _ _ _ _) _ _ _ => False | _ => True end).
  { destruct (at_state x) as [ | [ | ] | ]; auto. discriminate NX. }
  apply covers_inside in CV; [ | exact IS].
  assert (LS: exists t, loose_step ge r t r1).
  { destruct ST as [? t ? ST | ]; [eauto | ]. apply same_external in CV. destruct CV as (? & ? & ? & E). rewrite E in IS. contradiction. }
  destruct LS as (t & LS). destruct (next_same _ _ _ KK _ _ _ _ _ _ TX CL UP CV NX NR LS) as (j1 & IN & CL1 & SA1).
  eapply MOVE; [left; reflexivity | exact IN | exact CL1 | apply covers_same; exact SA1 | ].
  intros b' G. unfold gives in G. destruct r as [ | [ | ] | ]; try contradiction. apply same_external in CV. destruct CV as (? & ? & ? & E). rewrite E in IS. contradiction.
- destruct (at_state x) as [f s k e le m | fd args k m | v k m] eqn:AS; [ | | ].
  + inversion CV as [f0 s0 k0 k' e0 e' le0 le' m0 m' SC SE SL SM Q1 Q2 | | ]; subst; clear CV.
    assert (LS: exists t, loose_step ge (State f s k' e' le' m') t r1) by (inv ST; eauto). destruct LS as (t & LS).
    assert (NG: forall b', ~ gives (State f s k' e' le' m') r1 b') by (intros b' []).
    destruct s; try discriminate.
    * (* a call *)
      destruct (match k with Kseq s _ => ends_here p e s | _ => false end) eqn:EH.
      { left. destruct k; try discriminate. inv SC. 
        inv_loose LS; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end).
        left. eexists _, _, _, _, _, _. split; [eapply ends_same; eauto | ]. split; [eapply same_height; eauto | ]. apply over_same. }
      destruct e0; try discriminate. destruct t0; try discriminate.
      destruct (e!i) as [ | ] eqn:EI; [discriminate | ]. destruct ((prog_defmap p)!i) as [[[ | ef t2 t3 c2] | ] | ] eqn:D; inv N.
      inv_loose LS; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end).
      match goal with X: classify_fun _ = _ |- _ => simpl in X; inv X end.
      assert (E'I: e'!i = None) by (specialize (SE i); rewrite EI in SE; destruct (e'!i); [contradiction | auto]).
      match goal with X: eval_expr _ _ _ _ _ _ |- _ => eapply callee_is in X; [ | exact E'I | exact D | eassumption] end. subst.
      eapply MOVE; [left; reflexivity | apply inject_incr_refl | exact CL | | exact NG].
      simpl. split; [auto | ]. split; [constructor; auto | ]. split; [ | exact SM]. eapply arguments_begin; eauto.
    * (* a condition that is not known *)
      inv N. inv_loose LS; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end).
      match goal with |- context [State f (if ?b then _ else _)] => destruct b end;
      [eapply MOVE; [left; reflexivity | apply inject_incr_refl | exact CL | constructor; auto | exact NG]
      | eapply MOVE; [right; left; reflexivity | apply inject_incr_refl | exact CL | constructor; auto | exact NG]].
  + destruct fd as [ | ef tys res cc]; [discriminate | ]. destruct (outcomes ef args m (live x)) as [rs | ] eqn:O; [ | discriminate]. cbn [option_map] in N. inv N.
    destruct r as [ | fd' args' k' m' | ]; try contradiction. destruct CV as (-> & SC & A & SM).
    assert (X: exists v m1 l1 j1 v' m1', r1 = Returnstate v' k' m1' /\ In (v, m1, l1) rs /\ inject_incr j j1 /\ clear p texts j1 /\ Val.inject j1 v v' /\ Mem.inject j1 m1 m1' /\ owned j1 l1
      /\ (forall b b', In b (live x) -> j b = Some (b', 0) -> In b l1 \/ freed m1' b' Ptrofs.zero)
      /\ (forall b', gives (Callstate (External ef tys res cc) args' k' m') (Returnstate v' k' m1') b' -> exists b, In b l1 /\ j1 b = Some (b', 0))).
    { inversion ST as [s t s' LS | ]; subst.
      - inv_loose LS. match goal with X: external_call _ _ _ _ _ _ _ |- _ => rename X into EC end.
        destruct (outcome_same _ tys res cc _ _ _ _ _ k' k' _ _ _ _ _ O A SM TX CL UP OW EC) as (v & m1 & l1 & j1 & X). exists v, m1, l1, j1. eauto.
      - cbn [outcomes] in O. destruct args as [ | w args]; [discriminate | ]. destruct (as_size w); [ | discriminate]. destruct (give m _) as [[mb b] | ]; inv O.
        exists Vnullptr, m, (live x), j, Vnullptr, m'. split; [auto | ]. split; [right; left; auto | ]. split; [apply inject_incr_refl | ].
        split; [exact CL | ]. split; [unfold Vnullptr; destruct Archi.ptr64; constructor | ]. split; [exact SM | ]. split; [exact OW | ]. split; [auto | ].
        intros b' G. unfold gives, Vnullptr in G. destruct Archi.ptr64; contradiction. }
    destruct X as (v & m1 & l1 & j1 & v' & m1' & -> & I & IN & CL1 & V & M1 & OW1 & R & G).
    right. exists (mk_node (Returnstate v k m1) l1 (calls x)), j1. split; [apply in_map_iff; exists (v, m1, l1); auto | ]. split; [exact IN | ].
    split; [ | split; [exact R | exact G]]. constructor; auto; [eapply seen_more; eauto | ]. simpl. constructor; auto. eapply same_cont_more; eauto.
  + exfalso. destruct k; try discriminate. inversion CV as [ | | v0 v' k0 k' m0 m' SC V M]; subst. inv SC. apply NR. eexists _, _. reflexivity.
Qed.

(** *** All steps *)

(** Everything that can come after [x] was looked at. *)

Inductive looked_at : node -> Prop :=
  | looked: forall x l, nexts p texts check x = Some l -> (forall y, In y l -> looked_at y) -> looked_at x.

Lemma step_looked: forall w w1, one_step p texts check w = Some w1 -> (forall y, In y w1 -> looked_at y) -> forall y, In y w -> looked_at y.
Proof using.
  intros [ | x w] w1 O H y I; [contradiction | ]. simpl in O. destruct (nexts p texts check x) as [l | ] eqn:N; inv O.
  destruct I as [<- | I]; [econstructor; eauto using in_or_app | ]. apply H. apply in_or_app. auto.
Qed.

Lemma go_looked: forall n w w1, go p texts check n w = Some w1 -> (forall y, In y w1 -> looked_at y) -> forall y, In y w -> looked_at y.
Proof using.
  induction n; simpl; intros w w1 G H; [eapply step_looked; eauto | ].
  destruct (go p texts check n w) as [[ | z w2] | ] eqn:G1; [inv G; exact (IHn _ _ G1 H) | | discriminate]. exact (IHn _ _ G1 (IHn _ _ G H)).
Qed.

(** One block that the run got. *)

Definition followed (x: node) (j: meminj) (r: state) (b': block) : Prop :=
  Mem.valid_block (memory r) b' /\ (freed (memory r) b' Ptrofs.zero \/ exists b, In b (live x) /\ j b = Some (b', 0)).

Lemma during_looked: forall r r2, during ge K r r2 -> forall x j, looked_at x -> at_node x j r ->
  lost r2 \/ exists x2 j2, looked_at x2 /\ at_node x2 j2 r2 /\ (forall b', followed x j r b' -> followed x2 j2 r2 b').
Proof using C TG KK.
  assert (LO: forall r r2, during ge K r r2 -> lost r -> lost r2).
  { induction 1; auto. intros L. apply IHduring. eapply lost_step; eauto. }
  induction 1 as [r | r r1 r2 NR ST D IH]; intros x j L A; [right; eauto 6 | ].
  inversion L as [x0 l N H]; subst. destruct (node_step _ _ _ _ _ N A NR ST) as [LR | (x1 & j1 & I & IN & A1 & R & _)]; [left; eauto | ].
  destruct (IH x1 j1 (H _ I) A1) as [LR | (x2 & j2 & L2 & A2 & F)]; [auto | ]. right. exists x2, j2. split; auto. split; auto.
  intros b' [V X]. apply F. split; [exact (proj1 (may_older _ _ ST) _ V) | ]. destruct X as [X | (b & B & J)].
- left. eapply older_freed; eauto using may_older.
- destruct (R _ _ B J); [right; exists b; auto | left; auto].
Qed.

Lemma at_the_end: forall x j r, looked_at x -> at_node x j r -> returned K r -> live x = nil.
Proof using KK.
  intros * L A (v & m & ->). inversion L as [x0 l N _]; subst. destruct A as [_ _ _ CV _].
  assert (X: exists v0 m0, at_state x = Returnstate v0 Kstop m0).
  { destruct (at_state x) as [ | [ | ] | v0 k0 m0]; simpl in CV; try contradiction; inversion CV as [ | | ? ? ? ? ? ? SC]; subst.
    apply stops in SC. subst. eauto. }
  destruct X as (v0 & m0 & E). unfold nexts in N. rewrite E in N. simpl in N. destruct (check x); [ | discriminate]. destruct (live x); [auto | discriminate].
Qed.

End PROOF.

(** ** What this shows

  Whenever the program gets to a call of such a function: what [malloc] and [realloc] return during the call has been released when the call returns, even if
  they fail at other times. *)

Theorem releases_all_right: forall p check n f, as_in_C p -> texts_stay p -> list_norepet (map fst (prog_defs p)) ->
  releases_all p (fst (texts_of p)) check n (snd (texts_of p)) f = true ->
  forall s0 t0 args k m, initial_state p s0 -> star loose_step (globalenv p) s0 t0 (Callstate (Internal f) args k m) ->
  forall s1 s2 b v m', during (globalenv p) k (Callstate (Internal f) args k m) s1 -> ~ returned k s1 -> may_step (globalenv p) s1 s2 -> gives s1 s2 b ->
  during (globalenv p) k s2 (Returnstate v k m') -> freed m' b Ptrofs.zero.
Proof.
  intros * C STAY UNIQUE RA * IS S0 * D1 NR ST G D2.
  destruct (star_keeps _ STAY _ _ _ S0) as [KK HO]; [inv IS; exact Logic.I | ].
  pose proof (texts_good _ UNIQUE) as GOOD.
  assert (TG: forall x b, (fst (texts_of p))!x = Some b -> exists v, (prog_defmap p)!x = Some (Gvar v) /\ text v <> None).
  { intros x b1 T. destruct (proj1 GOOD _ _ T) as (v1 & l & D & T1 & _). exists v1. split; [exact D | congruence]. }
  assert (LEN: List.length args = List.length (fn_params f)).
  { inversion D1 as [ | a b1 c0 _ FS _]; subst; [contradiction | ]. inversion FS as [a t b2 LS | ]; subst. inv_loose LS.
    match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end. eapply bind_length; eauto. }
  assert (L: looked_at p (fst (texts_of p)) check (mk_node (start (snd (texts_of p)) (Internal f)) nil nil)).
  { unfold releases_all in RA. destruct (go _ _ _ _ _) as [[ | ] | ] eqn:GO; try discriminate.
    eapply go_looked; [exact GO | intros y [] | left; reflexivity]. }
  assert (A: at_node p (fst (texts_of p)) k (mk_node (start (snd (texts_of p)) (Internal f)) nil nil) (onto p (fst (texts_of p))) (Callstate (Internal f) args k m)).
  { constructor.
    - intros x b1 T. destruct (texts_of p) as [t m0]. eapply onto_is; eauto.
    - intros b1 b' d x O F. apply onto_inv in O. destruct O as (y & T & F1 & _). destruct (peq x y) as [-> | NE]; [exact T | ].
      exfalso. exact (Genv.global_addresses_distinct (globalenv p) NE F F1 eq_refl).
    - intros x b1 F. destruct (star_runs_older _ _ _ _ S0) as [V _]. apply V. inv IS. eapply Genv.find_symbol_not_fresh; eauto.
    - simpl. constructor; [constructor | | apply texts_inject; auto].
      + clear - LEN. revert LEN. generalize (fn_params f). induction args; destruct l; simpl; intros; try discriminate; constructor; auto.
      + intros * D2' T F. apply HO. inv IS. eapply starts_with; eauto.
    - intros b1 []. }
  destruct (during_looked _ _ _ C TG _ KK _ _ D1 _ _ L A) as [LR | (x1 & j1 & L1 & A1 & _)].
- exfalso. apply (lost_step _ C _ _ _ LR) in ST. clear - ST D2 C KK.
  assert (LO: forall r r2, during (globalenv p) k r r2 -> lost p k r -> lost p k r2).
  { induction 1; auto. intros L. apply IHduring. eapply lost_step; eauto. }
  eapply lost_returned; [eapply LO; [exact D2 | exact ST] | eexists _, _; reflexivity].
- inversion L1 as [x l N H]; subst. destruct (node_step _ _ _ C TG _ KK _ _ _ _ _ N A1 NR ST) as [LR | (x2 & j2 & I & IN & A2 & _ & GV)].
  + exfalso. clear - LR D2 C KK.
    assert (LO: forall r r2, during (globalenv p) k r r2 -> lost p k r -> lost p k r2).
    { induction 1; auto. intros L. apply IHduring. eapply lost_step; eauto. }
    eapply lost_returned; [eapply LO; [exact D2 | exact LR] | eexists _, _; reflexivity].
  + destruct (GV _ G) as (b0 & B & J).
    destruct (during_looked _ _ _ C TG _ KK _ _ D2 _ _ (H _ I) A2) as [LR | (x3 & j3 & L3 & A3 & F)].
    * exfalso. eapply lost_returned; [exact LR | eexists _, _; reflexivity].
    * assert (E: live x3 = nil) by (eapply at_the_end; eauto; eexists _, _; reflexivity).
      destruct (F b) as [_ [X | (b3 & B3 & _)]]; [ | exact X | rewrite E in B3; contradiction].
      split; [ | right; eauto]. pose proof (a_covers _ _ _ _ _ _ A2) as CV.
      assert (MI: exists m0, Mem.inject j2 m0 (memory s2)).
      { destruct (at_state x2) as [ | [ | ] | ]; simpl in CV; try (inversion CV; subst; simpl; eauto; fail).
        destruct s2; try contradiction. destruct CV as (_ & _ & _ & X). eauto. }
      destruct MI as (m0 & MI). eapply Mem.valid_block_inject_2; eauto.
Qed.
