(** * Updates release what they replace

  A function that adds to a vector may move its items to new memory. [Promises] cannot say what
  becomes of the old memory: it is released, or it is still in the vector, and which one depends on
  the run. This file proves that it is one of the two. So the function loses no memory.

  The check follows the old resource along every path, like the one in [Promises], but it knows a list
  of possible states: a call of a function that grows the vector gives one where the resource
  is still in it, and one where it has been released.

  To know that the resource is still in the vector, it must know that nothing overwrites the vector.
  That is the other part of this file, [framed]: a function that gets no pointer to a variable of its caller does
  not change it. [Bodies] shows that the function cannot find such a pointer. For functions without a
  body it follows from what CompCert assumes of them: they do the same whatever is in memory that they cannot
  reach.

  One thing is assumed: a function whose signature is that of [realloc] returns null, or returns the
  pointer that it was given, or has released it. *)

From Stdlib Require Import Program.Equality.
From compcert Require Import Coqlib Maps Errors AST Integers Values Memory Memdata Globalenvs Events.
From compcert Require Import Smallstep Ctypes Cop Clight.
From Verown Require Import Loose.
From Verown Require Import Ownership ClightMonitor Checker Numbers Provenance Frames Runs Primitives
  Bodies Known Trust.
From Verown Require Import Promises.

(** ** What is proved *)

(** In a structure, the pointer is at the offset [d]. *)

Inductive update : Type :=
  | Quiet                  (**r changes no variable that it has no pointer to *)
  | Keep (j: nat) (d: Z)          (**r leaves the pointer in the structure that argument [j] points to *)
  | Detach (j n: nat) (d: Z)      (**r the same, or it moves the pointer to where argument [n] points, and returns 1 *)
  | Renew (j: nat) (d: Z)         (**r leaves the pointer in the structure, or releases the resource *)
  | Move (j: nat).                (**r returns null, or argument [j], or has released it *)

Definition update_eq (x y: update) : {x = y} + {x <> y}. Proof. decide equality; first [apply Nat.eq_dec | apply Z.eq_dec]. Defined.

(** Variables of the caller that no argument points to do not change. *)

Definition framed (P: block -> Prop) (vargs: list val) (m m': mem) : Prop :=
  forall b c ofs v, P b -> (forall j o, nth_error vargs j <> Some (Vptr b o)) ->
    Mem.load c m b ofs = Some v -> Mem.load c m' b ofs = Some v.

(** The resource is where the function expects it: in a variable of the caller. *)

Definition in_box (P: block -> Prop) (vargs: list val) (m: mem) (j: nat) (d: Z) (b: block) (o: ptrofs) : Prop :=
  exists b1 o1, nth_error vargs j = Some (Vptr b1 o1) /\ P b1 /\ Mem.loadv Mptr m (ahead d (Vptr b1 o1)) = Some (Vptr b o).

(** No other argument points to the same variable. The checker rejects the calls that break this in our tests, but
  there is no theorem that says so. *)

Definition alone (vargs: list val) (j: nat) : Prop :=
  forall i b1 o1 b2 o2, i <> j -> nth_error vargs i = Some (Vptr b1 o1) -> nth_error vargs j = Some (Vptr b2 o2) ->
  b1 <> b2.

Definition ready (u: update) (P: block -> Prop) (vargs: list val) (m: mem) (b: block) (o: ptrofs) : Prop :=
  match u with
  | Quiet => False
  | Keep j d | Renew j d => in_box P vargs m j d b o /\ alone vargs j
  | Detach j n d => in_box P vargs m j d b o /\ alone vargs j
      /\ (exists b1 o1, nth_error vargs n = Some (Vptr b1 o1) /\ P b1) /\ alone vargs n
  | Move j => nth_error vargs j = Some (Vptr b o)
  end.

Definition held (vargs: list val) (m: mem) (j: nat) (d: Z) (b: block) (o: ptrofs) : Prop :=
  exists a, nth_error vargs j = Some a /\ Mem.loadv Mptr m (ahead d a) = Some (Vptr b o).

Definition result (u: update) (vargs: list val) (v: val) (m': mem) (b: block) (o: ptrofs) : Prop :=
  match u with
  | Quiet => True
  | Keep j d => held vargs m' j d b o
  | Detach j n d => held vargs m' j d b o \/ (held vargs m' n 0 b o /\ v = Vone)
  | Renew j d => freed m' b o \/ held vargs m' j d b o
  | Move j => v = Vnullptr \/ v = Vptr b o \/ freed m' b o
  end.

(** For complete runs of at most [N] steps. *)

Definition upholds (ge: genv) (N: nat) (fd: fundef) (x: entry) (u: update) : Prop :=
  forall T P Nu k vargs m v m' i, (i <= N)%nat -> is_call_cont k ->
    runs ge k i (Callstate fd vargs k m) (Returnstate v k m') ->
    well_called ge T P Nu fd (fst x) vargs m -> (snd x = true -> plain_args P (fst x) vargs) ->
    match u with
    | Quiet => framed P vargs m m'
    | _ => forall b o, Mem.valid_block m b -> ready u P vargs m b o -> result u vargs v m' b o end.

(** ** The check *)

(** Possible states when a statement ends normally, with [break], with [continue]. *)

Record endings : Type := mk_endings { e_nrm: list know; e_brk: list know; e_cnt: list know }.

(** Two states that agree on where the resource is, or that it is gone. Merging others would lose this. *)

Definition alike (a b: know) : bool :=
  Bool.eqb (gone a) (gone b) && forallb (has_cell b) (cells a) && forallb (has_cell a) (cells b).

Fixpoint gather (s: know) (l: list know) : list know :=
  match l with
  | nil => s :: nil
  | s' :: l => if alike s s' then meet s' s :: l else s' :: gather s l end.

Definition meet_all (l: list know) : list know := fold_right gather nil l.

(** Without states that say more than another one, and not too many. *)

Definition tidy (l: list know) : list know :=
  let l := fold_right (fun s l => if existsb (entails s) l then l
                                  else s :: filter (fun s' => negb (entails s' s)) l) nil l in
  if Nat.leb (length l) 12 then l else meet_all l.

Section CHECK.

Variable sg: fsig.
Variable parms: list type.
Variable vars: locals.
Variable temps: ident -> cls.
Variable ce: composite_env.
Variable facts: ident -> list promise.
Variable updates: ident -> list update.
Variable u: update.                        (**r what to check *)
Variable ret: type.
Variable local: ident -> bool.

(** The part that [Promises] understands. *)

Definition plainly : promise :=
  match u with
  | Quiet => mk_promise Returns O Direct nil
  | Keep j d | Renew j d => mk_promise Keeps j (Boxed d) nil
  | Detach j n d => mk_promise (Stores n 0) j (Boxed d) nil
  | Move j => mk_promise Returns j Direct nil
  end.

Local Notation look := (look ce plainly local).

Definition mine (c: cell) : bool := match c with CVar _ _ => true | CArg i _ => known plainly i end.

(** Two arguments that point to different variables. *)

Definition distinct (i j: nat) : bool :=
  negb (Nat.eqb i j) && (known plainly i || known plainly j).

Definition differ (c d: cell) : bool :=
  match c, d with
  | CVar x _, CVar y _ => negb (Pos.eqb x y)
  | CArg i _, CArg j _ => distinct i j
  | _, _ => true end.

(** A pointer of class [l] does not point to the variable [c]. *)

Definition away (l: cls) (c: cell) : bool :=
  match l with
  | Local y => differ (CVar y 0) c
  | At i | Within i | Echo i | Mixed i => differ (CArg i 0) c
  | Top => false
  | _ => true end.

Definition tame (lv: bool) (a: expr) : bool :=
  match class sg vars temps lv a with Top => false | _ => true end.

(** [a] is a field of the same structure as [c], but not at the same place. *)

Definition beyond (st: know) (a: expr) (c: cell) : bool :=
  match path ce a, part vars a with
  | Some (r, d, _), Some _ =>
      match look st true r with
      | Addr c0 => match between c0 c with
          | Some k => mine c0 && (0 <=? k) && (k + size_chunk Mptr <=? sizeof ce (typeof r))
                      && ((k + size_chunk Mptr <=? d) || (d + sizeof ce (typeof a) <=? k))
          | None => false end
      | _ => false end
  | _, _ => false end.

(** [a] is inside a structure that is so small that no offset overflows. *)

Definition steady (st: know) (a: expr) : bool :=
  match path ce a, part vars a with
  | Some (r, d, _), Some _ =>
      (d + sizeof ce (typeof a) <=? sizeof ce (typeof r)) && match look st true r with Addr c => mine c | _ => false end
  | _, _ => false end.

(** The places in the copy, if [a2] is a structure and the pointer is inside. [store] knows this for some of them. *)

Definition brought (a1 a2: expr) (st: know) : list cell :=
  match typeof a1, typeof a2, look st true a1, look st true a2 with
  | Tstruct _ _, Tstruct _ _, Addr c1, Addr c2 =>
      if mine c1 && aligned ce (typeof a1) && steady st a1 && steady st a2 then
        flat_map (fun c => match between c2 c with
          | Some k => if (0 <=? k) && (k + size_chunk Mptr <=? sizeof ce (typeof a1)) && Zdivide_dec (align_chunk Mptr) k then further k c1 :: nil else nil
          | None => nil end) (cells st)
      else nil
  | _, _, _, _ => nil end.

Definition with_cells (st: know) (l: list cell) : know :=
  mk_know (tmp st) (l ++ filter (fun c => negb (proj_sumbool (in_dec cell_eq c l))) (filter mine (cells st)))
          (gone st).

Definition after_assign (a1 a2: expr) (st: know) : know :=
  with_cells (store ce plainly local st a1 a2)
    (brought a1 a2 st ++ filter (fun c => away (class sg vars temps true a1) c || beyond st a1 c) (cells st)).

Definition after_set (x: ident) (a: expr) (st: know) : know :=
  mk_know (PTree.set x (look st false a) (tmp st)) (cells st) (gone st).

(** *** Calls *)

Definition result_is (optid: option ident) (a: aval) (st: know) : know :=
  mk_know (match optid with Some x => PTree.set x a (tmp st) | None => tmp st end) (cells st) (gone st).

Definition with_cell (c: cell) (st: know) : know :=
  if has_cell st c then st else mk_know (tmp st) (c :: cells st) (gone st).

Definition was_freed (st: know) : know := mk_know (tmp st) nil true.

(** The argument [j] points to a variable that holds the resource, at the offset [d]. *)

Definition holder (st: know) (al: list expr) (tys: list type) (j: nat) (d: Z) : option cell :=
  match arg ce plainly local st al tys j with
  | Addr c => if has_cell st (further d c) && mine c then Some (further d c) else None
  | _ => None end.

(** No other argument than [j] points to [c]. *)

Definition only (al: list expr) (j: nat) (c: cell) : bool :=
  forallb (fun x => Nat.eqb (fst x) j || away (class sg vars temps false (snd x)) c)
    (combine (seq O (length al)) al).

(** What an update by the callee leads to, if it applies: [st] is known before the call, and [st'] after it. *)

Definition cases (optid: option ident) (al: list expr) (tys: list type) (st st': know) (q: update)
    : option (list know) :=
  match q with
  | Quiet => None
  | Keep j d =>
      match holder st al tys j d with
      | Some c => if only al j c then Some (with_cell c st' :: nil) else None
      | None => None end
  | Renew j d =>
      match holder st al tys j d with
      | Some c => if only al j c then Some (with_cell c st' :: was_freed st' :: nil) else None
      | None => None end
  | Detach j n d0 =>
      match holder st al tys j d0, arg ce plainly local st al tys n with
      | Some c, Addr d =>
          if mine d && only al j c && only al n d
          then Some (with_cell c st' :: result_is optid Yes (with_cell d st') :: nil) else None
      | _, _ => None end
  | Move j =>
      if aval_eq (arg ce plainly local st al tys j) Item
      then Some (result_is optid Null st' :: result_is optid Item st' :: was_freed st' :: nil) else None
  end.

Fixpoint first_case (optid: option ident) (al: list expr) (tys: list type) (st st': know) (l: list update)
    : list know :=
  match l with
  | nil => st' :: nil
  | q :: l => match cases optid al tys st st' q with Some r => r | None => first_case optid al tys st st' l end
  end.

Definition after_call (optid: option ident) (a: expr) (al: list expr) (tys: list type) (st: know) : list know :=
  let st' := with_cells (call ce facts plainly local st optid a al tys)
    (filter (fun c => forallb (fun x => away (class sg vars temps false x) c) al) (cells st)) in
  if gone st' then st' :: nil else
  match a with
  | Evar g (Tfunction _ _ _) => if local g then st' :: nil else first_case optid al tys st st' (updates g)
  | _ => st' :: nil end.

(** *** Statements *)

Definition settled (st: know) (r: aval) : bool :=
  match u with
  | Quiet => true
  | Keep j d => has_cell st (CArg j d)
  | Detach j n d => has_cell st (CArg j d) || (has_cell st (CArg n 0) && proj_sumbool (aval_eq r Yes))
  | Renew j d => gone st || has_cell st (CArg j d)
  | Move j => gone st || proj_sumbool (aval_eq r Item) || proj_sumbool (aval_eq r Null)
  end.

Definition returned_value (st: know) (a: expr) : aval :=
  if plain_cast (typeof a) ret then look st false a
  else if is_int (typeof a) && is_int ret && proj_sumbool (aval_eq (look st false a) Yes) then Yes else Unk.

Definition can_be (b: bool) (a: expr) (st: know) : bool :=
  match truth ce plainly local st a with Some b' => Bool.eqb b b' | None => true end.

Fixpoint iterate (n: nat) (turn: list know -> option (list know * list know)) (I: list know) : option endings :=
  match turn I with
  | None => None
  | Some (out, back) =>
      if forallb (fun s => existsb (entails s) I) back then Some (mk_endings out nil nil)
      else match n with
           | O => None
           | S n => iterate n turn (if Nat.leb 4 n then tidy (I ++ back) else meet_all (I ++ back)) end
  end.

Definition joined (r1 r2: endings) : endings :=
  mk_endings (tidy (e_nrm r1 ++ e_nrm r2)) (tidy (e_brk r1 ++ e_brk r2)) (tidy (e_cnt r1 ++ e_cnt r2)).

Fixpoint follow (s: statement) (l: list know) {struct s} : option endings :=
  match l with
  | nil => Some (mk_endings nil nil nil)
  | _ =>
    match s with
    | Sskip => Some (mk_endings l nil nil)
    | Sbreak => Some (mk_endings nil l nil)
    | Scontinue => Some (mk_endings nil nil l)
    | Sreturn None => if forallb (fun st => settled st Unk) l then Some (mk_endings nil nil nil) else None
    | Sreturn (Some a) =>
        if forallb (fun st => settled st (returned_value st a)) l then Some (mk_endings nil nil nil) else None
    | Sset x a => Some (mk_endings (tidy (map (after_set x a) l)) nil nil)
    | Sassign a1 a2 =>
        if tame true a1 then Some (mk_endings (tidy (map (after_assign a1 a2) l)) nil nil) else None
    | Scall optid a al =>
        match classify_fun (typeof a) with
        | fun_case_f tys _ _ =>
            if forallb (tame false) al
            then Some (mk_endings (tidy (flat_map (after_call optid a al tys) l)) nil nil) else None
        | _ => None end
    | Ssequence s1 s2 =>
        match follow s1 l with
        | Some r1 => match follow s2 (e_nrm r1) with
                     | Some r2 => Some (mk_endings (e_nrm r2) (tidy (e_brk r1 ++ e_brk r2)) (tidy (e_cnt r1 ++ e_cnt r2)))
                     | None => None end
        | None => None end
    | Sifthenelse a s1 s2 =>
        match follow s1 (filter (can_be true a) l), follow s2 (filter (can_be false a) l) with
        | Some r1, Some r2 =>
            Some (mk_endings (tidy (e_nrm r1 ++ e_nrm r2)) (tidy (e_brk r1 ++ e_brk r2)) (tidy (e_cnt r1 ++ e_cnt r2)))
        | _, _ => None end
    | Sloop s1 s2 =>
        iterate 6 (fun I =>
          match follow s1 I with
          | Some r1 => match follow s2 (tidy (e_nrm r1 ++ e_cnt r1)) with
                       | Some r2 => Some (tidy (e_brk r1 ++ e_brk r2), e_nrm r2)
                       | None => None end
          | None => None end) l
    | Sswitch _ sl =>
        match follow_entries sl false l with
        | Some r => Some (mk_endings (tidy (e_nrm r ++ e_brk r)) nil (e_cnt r)) | None => None end
    | _ => None
    end
  end
(* like a sequence *)
with follow_cases (sl: labeled_statements) (l: list know) {struct sl} : option endings :=
  match l with
  | nil => Some (mk_endings nil nil nil)
  | _ =>
    match sl with
    | LSnil => Some (mk_endings l nil nil)
    | LScons _ s sl =>
        match follow s l with
        | Some r1 => match follow_cases sl (e_nrm r1) with
                     | Some r2 => Some (mk_endings (e_nrm r2) (tidy (e_brk r1 ++ e_brk r2)) (tidy (e_cnt r1 ++ e_cnt r2)))
                     | None => None end
        | None => None end
    end
  end
(* from each case on, and from the end if there is no [default] *)
with follow_entries (sl: labeled_statements) (dflt: bool) (l: list know) {struct sl} : option endings :=
  match sl with
  | LSnil => Some (mk_endings (if dflt then nil else l) nil nil)
  | LScons o s sl =>
      match match l with nil => Some (mk_endings nil nil nil) | _ =>
        match follow s l with
        | Some r1 => match follow_cases sl (e_nrm r1) with
                     | Some r2 => Some (mk_endings (e_nrm r2) (tidy (e_brk r1 ++ e_brk r2)) (tidy (e_cnt r1 ++ e_cnt r2)))
                     | None => None end
        | None => None end end,
            follow_entries sl (match o with None => true | Some _ => dflt end) l with
      | Some a, Some b => Some (joined a b)
      | _, _ => None end
  end.

Lemma follow_cases_is: forall sl l, follow_cases sl l = follow (seq_of_labeled_statement sl) l.
Proof using.
  induction sl; intros [ | st l]; auto. simpl. destruct (follow s (st :: l)) as [r | ]; auto. rewrite IHsl. auto.
Qed.

Lemma follow_entries_ok: forall sl l r, follow_entries sl false l = Some r -> forall z,
  exists r1, follow (seq_of_labeled_statement (select_switch z sl)) l = Some r1 /\ part_of joined r1 r.
Proof using.
  intros sl l r E z.
  apply (chosen_entry _ (fun sl => follow (seq_of_labeled_statement sl) l) (fun d sl => follow_entries sl d l) joined); auto.
- destruct l; auto.
- intros. simpl. destruct l as [ | st l]; auto. destruct (follow s (st :: l)) as [r1 | ]; auto. rewrite follow_cases_is. auto.
Qed.

Definition first_states (l: list (ident * type)) : list know :=
  match u with Quiet => mk_know (PTree.empty _) nil false :: nil | _ => first_know plainly l :: nil end.

End CHECK.

(** ** Memory that a function cannot reach *)

(** Everything but the block [b0] stays where it is. *)

Definition hide (m: mem) (b0: block) : meminj :=
  fun b => if peq b b0 then None else if plt b (Mem.nextblock m) then Some (b, 0) else None.

Lemma hide_some: forall m b0 b b' d, hide m b0 b = Some (b', d) ->
  b <> b0 /\ Mem.valid_block m b /\ b' = b /\ d = 0.
Proof. unfold hide; intros. destruct (peq b b0); [discriminate | ]. destruct (plt _ _); inv H; auto. Qed.

Lemma hide_other: forall m b0 b, b <> b0 -> Mem.valid_block m b -> hide m b0 b = Some (b, 0).
Proof. unfold hide; intros. rewrite peq_false by auto. rewrite pred_dec_true by auto. reflexivity. Qed.

Lemma hide_inject: forall m b0,
  (forall b' b, ptr_in m b' b -> Mem.valid_block m b /\ b <> b0) -> Mem.inject (hide m b0) m m.
Proof.
  intros m b0 M. constructor.
- constructor.
  + intros * F PE. apply hide_some in F. destruct F as (_ & _ & -> & ->). rewrite Z.add_0_r. auto.
  + intros * F _ _. apply hide_some in F. destruct F as (_ & _ & _ & ->). apply Z.divide_0_r.
  + intros * F PE. apply hide_some in F. destruct F as (N & V & -> & ->). rewrite Z.add_0_r.
    destruct (ZMap.get ofs (Mem.mem_contents m) !! b1) eqn:G; constructor.
    destruct v; try constructor. destruct (M b1 b) as [V1 N1]. { exists ofs, i, q, n. auto. }
    econstructor; [apply hide_other; auto | ]. rewrite Ptrofs.add_zero. auto.
- intros b NV. destruct (hide m b0 b) as [[b' d] | ] eqn:F; auto. apply hide_some in F. tauto.
- intros * F. apply hide_some in F. destruct F as (_ & V & -> & _). exact V.
- intros b1 b1' d1 b2 b2' d2 o1 o2 N F1 F2 _ _. apply hide_some in F1. apply hide_some in F2.
  destruct F1 as (_ & _ & -> & _). destruct F2 as (_ & _ & -> & _). auto.
- intros * F _. apply hide_some in F. destruct F as (_ & _ & _ & ->).
  pose proof (Ptrofs.unsigned_range_2 ofs). lia.
- intros * F PE. apply hide_some in F. destruct F as (_ & _ & -> & ->). rewrite Z.add_0_r in PE. auto.
- intros * F _ _. apply hide_some in F. tauto.
Qed.

(** A function without a body, whatever it is. *)

Lemma external_framed: forall ge T P Nu ef targs tres cc sg vargs m t v m',
  well_called ge T P Nu (External ef targs tres cc) sg vargs m ->
  external_call ef ge vargs m t v m' -> framed P vargs m m'.
Proof.
  intros * WC EC b0 c ofs v0 PB NA L.
  assert (INJ: Mem.inject (hide m b0) m m).
  { apply hide_inject. intros b' b I. destruct (co_memory _ _ _ _ _ _ _ _ WC _ _ I) as (V & NP & _).
    split; auto. congruence. }
  assert (GLOB: forall id b, Genv.find_symbol ge id = Some b -> hide m b0 b = Some (b, 0)).
  { intros id b S. destruct (co_globals _ _ _ _ _ _ _ _ WC _ _ S) as (V & _ & NP).
    apply hide_other; auto. congruence. }
  assert (SI: symbols_inject (hide m b0) ge ge).
  { repeat split; auto.
    - apply hide_some in H. tauto.
    - apply hide_some in H. destruct H as (_ & _ & -> & _). auto.
    - intros id b1 _ S. exists b1. split; auto. exact (GLOB id b1 S).
    - intros b1 b2 d F. apply hide_some in F. destruct F as (_ & _ & -> & _). auto. }
  assert (VI: Val.inject_list (hide m b0) vargs vargs).
  { assert (Q: forall w, In w vargs -> Val.inject (hide m b0) w w).
    { intros w IN. destruct w; constructor || idtac. apply In_nth_error in IN. destruct IN as (j & N).
      econstructor; [apply hide_other | rewrite Ptrofs.add_zero; auto].
      - intros ->. eapply NA; eauto.
      - eapply co_args; eauto. }
    clear - Q. induction vargs; constructor; auto. apply Q; left; auto. apply IHvargs. intros; apply Q; right; auto. }
  destruct (@ec_mem_inject _ _ (external_call_spec ef) _ _ _ _ _ _ _ _ _ _ SI EC INJ VI) as (f1 & v1 & m1 & _ & _ & _ & U & _).
  eapply Mem.load_unchanged_on; [exact U | | exact L]. intros i _. unfold loc_unmapped, hide.
  rewrite peq_true. auto.
Qed.

(** *** Storing somewhere else *)

Lemma load_other_block: forall ce ty m loc ofs bf v m' c b o v1, assign_loc ce ty m loc ofs bf v m' ->
  b <> loc -> Mem.load c m b o = Some v1 -> Mem.load c m' b o = Some v1.
Proof.
  intros * A N L. inv A.
- apply storev_store in H0. erewrite Mem.load_store_other; eauto.
- erewrite Mem.load_storebytes_other; eauto.
- match goal with X: store_bitfield _ _ _ _ _ _ _ _ _ _ |- _ => inv X end.
  match goal with X: Mem.storev _ _ _ _ = _ |- _ => apply storev_store in X end. erewrite Mem.load_store_other; eauto.
Qed.

Lemma load_before: forall ce ty m loc ofs v m' c b o v1, assign_loc ce ty m loc ofs Full v m' ->
  o + size_chunk c <= Ptrofs.unsigned ofs -> Mem.load c m b o = Some v1 -> Mem.load c m' b o = Some v1.
Proof.
  intros * A N L. inv A.
- apply storev_store in H0. erewrite Mem.load_store_other; eauto.
- erewrite Mem.load_storebytes_other; eauto.
Qed.

Lemma load_after: forall ce ty m loc ofs v m' c b o v1, assign_loc ce ty m loc ofs Full v m' ->
  Ptrofs.unsigned ofs + sizeof ce ty <= o -> Mem.load c m b o = Some v1 -> Mem.load c m' b o = Some v1.
Proof.
  intros * A N L. inv A.
- apply storev_store in H0. pose proof (by_value_size ce _ _ H) as SZ. erewrite Mem.load_store_other; eauto. right. right. lia.
- erewrite Mem.load_storebytes_other; eauto. right. right.
  match goal with X: Mem.loadbytes _ _ _ _ = Some _ |- _ => rewrite (Mem.loadbytes_length _ _ _ _ _ X) end.
  pose proof (sizeof_pos ce ty). rewrite Z2Nat.id by lia. lia.
Qed.

Lemma in_pairs: forall A B (l1: list A) (l2: list B) j x y,
  nth_error l1 j = Some x -> nth_error l2 j = Some y -> In (x, y) (combine l1 l2).
Proof.
  induction l1; intros [ | b l2] [ | j] * X Y; try discriminate; simpl in *; [inv X; inv Y; auto | right; eauto].
Qed.

(** ** What the check finds is true *)

Section RUN.

Variables (p: program) (facts: ident -> list promise) (updates: ident -> list update) (u: update).
Let ge := globalenv p.
Variables (T P: block -> Prop) (Nu: block -> Z -> Prop) (sg: fsig) (vargs: list val) (m0: mem).
Variable vars: locals.
Variable temps: ident -> cls.
Variable callees: expr -> option (list entry).
Variables (f: function) (e: env) (K: cont) (N: nat) (b: block) (o: ptrofs).

Let fd := Internal f.
Let pr := plainly u.
Hypothesis VARS: forall x, e!x = None <-> vars x = None.
Hypothesis WC: well_called ge T P Nu fd sg vargs m0.
Hypothesis FRESH: forall b, own_var e b -> ~ Mem.valid_block m0 b.
Hypothesis APART: forall x y b tx ty, e!x = Some (b, tx) -> e!y = Some (b, ty) -> x = y.
Hypothesis PARTS: part_right ge vars temps fd.
Hypothesis SIMPLE: forall x b ty, not_struct vars x = true -> e!x = Some (b, ty) -> is_struct ty = false.
Hypothesis KC: is_call_cont K.
Hypothesis CALLEES: forall a l le m vf fd' tys tres cc,
  callees a = Some l -> eval_expr ge e le m a vf -> Genv.find_funct ge vf = Some fd' ->
  classify_fun (typeof a) = fun_case_f tys tres cc -> type_of_fundef fd' = Tfunction tys tres cc ->
  exists x, In x l /\ honest_for ge N fd' x /\ upholds ge N fd' x Quiet.
Hypothesis UPDATES: forall g t1 t2 t3 l le m vf fd' q x,
  let a := Evar g (Tfunction t1 t2 t3) in
  callees a = Some l -> eval_expr ge e le m a vf -> Genv.find_funct ge vf = Some fd' ->
  declared f g = false -> In q (updates g) -> In x l -> upholds ge N fd' x q.
Hypothesis FACTS: forall g b1 q, In q (facts g) -> Genv.find_symbol ge g = Some b1 ->
  exists fd, Genv.find_funct_ptr ge b1 = Some fd /\ kept_for ge N fd q.
Hypothesis LOCAL: forall x, declared f x = true <-> e!x <> None.
Hypothesis VB: Mem.valid_block m0 b.
Hypothesis MINE: forall i, known pr i = true ->
  exists b1 o1, nth_error vargs i = Some (Vptr b1 o1) /\ P b1.
Hypothesis DISTINCT: forall i j b1 o1 b2 o2, distinct u i j = true ->
  nth_error vargs i = Some (Vptr b1 o1) -> nth_error vargs j = Some (Vptr b2 o2) -> b1 <> b2.

Local Notation ps := (type_of_params (fn_params f)).
Local Notation ce := (prog_comp_env p).
Local Notation ok := (body_ok sg ps vars temps callees).
Local Notation mem_ok := (memory_ok ge T P sg vargs m0 vars e Nu).
Local Notation tmp_ok := (temps_ok T P sg vargs m0 temps e).
Local Notation fit := (fits T P sg vargs m0 e).
Local Notation cl := (class sg vars temps).
Local Notation look := (look ce pr (declared f)).
Local Notation true_in := (true_in vargs m0 b o e).
Local Notation at_cell := (at_cell vargs e).
Local Notation is_val := (is_val vargs b o e).
Local Notation argv := (arg ce pr (declared f)).
Local Notation follows := (follow sg vars temps ce facts updates u (fn_return f) (declared f)).
Local Notation mine := (mine u).
Local Notation differ := (differ u).

Lemma known_valid: forall i, known pr i = true ->
  exists b1 o1, nth_error vargs i = Some (Vptr b1 o1) /\ Mem.valid_block m0 b1.
Proof.
  intros i KN. destruct (MINE _ KN) as (b1 & o1 & A & B). exists b1, o1. split; auto. eapply co_private; eauto.
Qed.

Lemma no_needs: given_frees ge N (needs pr) vargs.
Proof. intros x I. unfold pr, plainly in I. destruct u; contradiction. Qed.

(** The states of a list, one of which is right. *)

Definition holds (st: know) (le: temp_env) (m: mem) : Prop :=
  true_in st le m /\ forall c, In c (cells st) -> mine c = true.

Definition may (l: list know) (le: temp_env) (m: mem) : Prop := exists st, In st l /\ holds st le m.

Lemma holds_meet_l: forall a c le m, holds a le m -> holds (meet a c) le m.
Proof.
  intros * [A B]. split. apply true_meet_l; auto. simpl. intros c0 I. apply filter_In in I. apply B; tauto.
Qed.

Lemma holds_meet_r: forall a c le m, holds c le m -> holds (meet a c) le m.
Proof.
  intros * [A B]. split. apply true_meet_r; auto. simpl. intros c0 I. apply filter_In in I.
  destruct I as [_ I]. apply has_cell_in in I. auto.
Qed.

Lemma holds_entails: forall st1 st2 le m, entails st1 st2 = true -> holds st1 le m -> holds st2 le m.
Proof.
  intros * E [A B]. split. eapply true_entails; eauto. intros c I. apply B.
  unfold entails in E. rewrite !andb_true_iff in E. destruct E as [[_ E] _]. rewrite forallb_forall in E.
  apply has_cell_in; auto.
Qed.

Lemma may_gather: forall s l le m, holds s le m \/ may l le m -> may (gather s l) le m.
Proof.
  intros s l le m. induction l as [ | s' l]; simpl; intros H.
- destruct H as [H | (st & [] & _)]. exists s. split; [left; auto | auto].
- destruct (alike s s').
  + destruct H as [H | (st & [<- | I] & H)].
    * eexists. split; [left; reflexivity | apply holds_meet_r; auto].
    * eexists. split; [left; reflexivity | apply holds_meet_l; auto].
    * exists st. split; [right; auto | auto].
  + destruct H as [H | (st & [<- | I] & H)].
    * destruct IHl as (st & I & H'); [left; auto | ]. exists st. split; [right; auto | auto].
    * exists s'. split; [left; auto | auto].
    * destruct IHl as (st' & I' & H'); [right; exists st; auto | ]. exists st'. split; [right; auto | auto].
Qed.

Lemma may_meet_all: forall l le m, may l le m -> may (meet_all l) le m.
Proof.
  intros l le m (st & I & H). induction l as [ | s l]; [contradiction | ]. simpl. apply may_gather.
  destruct I as [-> | I]; auto.
Qed.

Lemma may_tidy: forall l le m, may l le m -> may (tidy l) le m.
Proof.
  intros l le m M. unfold tidy.
  match goal with |- may (if Nat.leb (length ?l') _ then _ else _) _ _ => assert (X: may l' le m) end.
  2: { destruct (Nat.leb _ _); auto. apply may_meet_all; auto. }
  destruct M as (st & I & H). induction l as [ | s l]; [contradiction | ]. simpl.
  destruct (existsb _ _) eqn:EX.
  - destruct I as [-> | I]; auto. apply existsb_exists in EX. destruct EX as (s' & I' & E).
    exists s'. split; auto. eapply holds_entails; eauto.
  - destruct I as [-> | I]; [exists st; split; [left |]; auto | ].
    destruct (IHl I) as (s' & I' & H'). destruct (entails s' s) eqn:E.
    + exists s. split; [left; auto | eapply holds_entails; eauto].
    + exists s'. split; auto. right. apply filter_In. rewrite E. auto.
Qed.

Lemma may_app: forall l1 l2 le m, may l1 le m \/ may l2 le m -> may (l1 ++ l2) le m.
Proof. intros * [(s & I & H) | (s & I & H)]; exists s; split; auto; apply in_app_iff; auto. Qed.

(** *** Places *)

Lemma mine_place: forall c, mine c = true -> forall v, at_cell c v ->
  exists b1 o1, v = Vptr b1 o1 /\ private_here P e b1.
Proof.
  intros c MI v AC. destruct c as [x d | i d]; simpl in *.
- destruct AC as (b1 & ty & X & ->). do 2 eexists. split; [reflexivity | ]. right. exists x, ty; auto.
- destruct (MINE _ MI) as (b1 & o1 & A & B). rewrite A in AC. inv AC. do 2 eexists. split; [reflexivity | left; auto].
Qed.

Lemma arg_old: forall i b1 o1, nth_error vargs i = Some (Vptr b1 o1) -> ~ own_var e b1.
Proof. intros i b1 o1 A L. eapply FRESH; eauto. eapply co_args; eauto. Qed.

Lemma cell_arg: forall i d b1 o1, at_cell (CArg i d) (Vptr b1 o1) -> exists o0, nth_error vargs i = Some (Vptr b1 o0).
Proof.
  simpl; intros * A. destruct (nth_error vargs i) as [v | ]; [ | discriminate]. injection A as A. apply ahead_ptr in A. destruct A as (o0 & ->). eauto.
Qed.

Lemma differ_ok: forall c d b1 o1 b2 o2, differ c d = true ->
  at_cell c (Vptr b1 o1) -> at_cell d (Vptr b2 o2) -> b1 <> b2.
Proof.
  intros * D A B E. subst b2. destruct c as [x dx | i di], d as [y dy | j dj]; try (apply cell_arg in A; destruct A as (? & A)); try (apply cell_arg in B; destruct B as (? & B)); simpl in *.
- destruct A as (? & ? & A & EA). destruct B as (? & ? & B & EB). inv EA. inv EB.
  assert (x = y) by (eapply APART; eauto). subst. rewrite Pos.eqb_refl in D. discriminate.
- destruct A as (? & ? & A & EA). inv EA. eapply arg_old; eauto. eexists _, _; eauto.
- destruct B as (? & ? & B & EB). inv EB. eapply arg_old; eauto. eexists _, _; eauto.
- eapply DISTINCT; eauto.
Qed.

Lemma differ_from_block: forall i b1 o1 c b2 o2, differ (CArg i 0) c = true ->
  nth_error vargs i = Some (Vptr b1 o1) -> at_cell c (Vptr b2 o2) -> b1 <> b2.
Proof. intros * D A C. eapply (differ_ok (CArg i 0) c); [exact D | apply at_first; exact A | exact C]. Qed.

Lemma away_ok: forall l b1 o1 c b2 o2, fit l b1 o1 -> away u l c = true ->
  at_cell c (Vptr b2 o2) -> private_here P e b2 -> b1 <> b2.
Proof.
  intros * F A C PH. destruct l; simpl in F, A; try discriminate;
  try (intros ->; unfold private_here in PH; tauto).
- eapply differ_from_block; eauto.
- destruct F as (o' & F). eapply differ_from_block; eauto.
- destruct F as [(o' & F) | (N1 & N2 & _)]; [eapply differ_from_block; eauto | ].
  intros ->. unfold private_here in PH. tauto.
- destruct F as [(o' & F) | (N1 & N2 & _)]; [eapply differ_from_block; eauto | ].
  intros ->. unfold private_here in PH. tauto.
- destruct F as (ty & X). assert (Y: at_cell (CVar x 0) (Vptr b1 Ptrofs.zero)) by (exists b1, ty; auto).
  exact (differ_ok (CVar x 0) c _ _ _ _ A Y C).
Qed.

(** A variable of the caller that no argument points to. *)

Lemma unknown_place: forall l b1 o1 b2, fit l b1 o1 -> l <> Top -> P b2 ->
  (forall j o, nth_error vargs j <> Some (Vptr b2 o)) -> b1 <> b2.
Proof.
  intros * F NT PB NA ->. destruct l; simpl in F; try tauto; try congruence.
- eapply NA; eauto.
- destruct F as (o' & F). eapply NA; eauto.
- destruct F as [(o' & F) | (N1 & _)]; [eapply NA; eauto | contradiction].
- destruct F as [(o' & F) | (N1 & _)]; [eapply NA; eauto | contradiction].
- destruct F as (ty & X). eapply FRESH; [exists x, ty; eauto | eapply co_private; eauto].
Qed.

Lemma tame_true: forall lv a, tame sg vars temps lv a = true -> cl lv a <> Top.
Proof using. unfold tame; intros * T1 E. rewrite E in T1. discriminate. Qed.

Section STATE.

Variables (le: temp_env) (m: mem).
Hypothesis MO: mem_ok m.
Hypothesis TO: tmp_ok m le.

Lemma mine_further: forall k c, mine (further k c) = mine c.
Proof using. destruct c; reflexivity. Qed.

Lemma rooted: forall st a c0 loc ofs bf r d ex x, true_in st le m -> path ce a = Some (r, d, ex) -> part vars a = Some x ->
  look st true r = Addr c0 -> mine c0 = true -> eval_lvalue ge e le m a loc ofs bf ->
  bf = Full /\ exists o1, at_cell c0 (Vptr loc o1) /\ Ptrofs.unsigned o1 + sizeof ge (typeof r) <= Ptrofs.max_unsigned
    /\ Ptrofs.unsigned ofs = Ptrofs.unsigned o1 + d.
Proof.
  intros st a c0 loc ofs bf r d ex [[r1 d1] ex1] TI PA PT LK MI LV.
  destruct (proj2 (proj2 PARTS) _ _ _ _ PT) as (PA' & ST & RK).
  change (genv_cenv ge) with ce in PA'. assert (r1 = r /\ d1 = d /\ ex1 = ex) as (-> & -> & ->) by (repeat split; congruence).
  destruct (path_eval ge e le m _ _ _ _ LV _ _ _ PA') as (-> & o1 & LR & OE). split; auto.
  assert (AC: at_cell c0 (Vptr loc o1)).
  { destruct (proj2 (look_ok p pr f vargs m0 b o e N LOCAL known_valid no_needs st le m TI) _ _ _ _ LR) as [X _].
    fold pr in X. rewrite LK in X. exact X. }
  exists o1. split; auto.
  assert (RO: root_ok ge r = true) by (destruct (path_root _ _ _ _ _ PA') as [[X _] | [X _]]; exact X).
  assert (BD: Ptrofs.unsigned o1 + sizeof ge (typeof r) <= Ptrofs.max_unsigned).
  { destruct RK as [(x & ty & ->) | (x & ty' & ty & j & targs & tres & cc & att & -> & TA & FT & NT)].
    - unfold root_ok in RO. apply Z.leb_le in RO. inv LR; rewrite Ptrofs.unsigned_zero; lia.
    - inv LR. match goal with X: eval_expr _ _ _ _ _ _ |- _ => inv X end;
        [ | match goal with X: eval_lvalue _ _ _ _ (Etempvar _ _) _ _ _ |- _ => inv X end].
      match goal with X: le!x = Some _ |- _ => destruct (TO _ _ _ X) as (_ & F) end. rewrite TA in F. simpl in F.
      destruct (mine_place _ MI _ AC) as (b2 & o2 & E & [PB | OV]); [ | exfalso; inv E; eapply arg_old; eauto].
      inv E. destruct (co_fields _ _ _ _ _ _ _ _ WC _ _ _ _ _ _ _ F PB FT NT ST) as (X & _). exact X. }
  split; auto.
Qed.

Lemma beyond_ok: forall st a c loc ofs bf v, true_in st le m -> beyond vars ce u (declared f) st a c = true ->
  eval_lvalue ge e le m a loc ofs bf -> at_cell c v ->
  bf = Full /\ exists o1, v = Vptr loc o1
    /\ (Ptrofs.unsigned o1 + size_chunk Mptr <= Ptrofs.unsigned ofs \/ Ptrofs.unsigned ofs + sizeof ce (typeof a) <= Ptrofs.unsigned o1).
Proof.
  unfold beyond; intros * TI BY LV AC. fold pr in BY.
  destruct (path ce a) as [[[r d] ex] | ] eqn:PA; [ | discriminate].
  destruct (part vars a) as [x | ] eqn:PT; [ | discriminate].
  destruct (look st true r) as [ | c0 | | | | ] eqn:LK; try discriminate.
  destruct (between c0 c) as [k | ] eqn:BT; [ | discriminate]. apply between_further in BT. subst c.
  rewrite !andb_true_iff in BY. destruct BY as [[[MI B1] B2] B3]. apply Z.leb_le in B1. apply Z.leb_le in B2.
  destruct (rooted _ _ _ _ _ _ _ _ _ _ TI PA PT LK MI LV) as (-> & o1 & A1 & BD & OF). split; auto.
  pose proof (at_cell_fun _ _ _ _ _ AC (at_further _ _ _ k _ A1)) as ->. simpl. eexists. split; [reflexivity | ].
  change (genv_cenv ge) with ce in BD. pose proof (Ptrofs.unsigned_range o1) as R. change (size_chunk Mptr) with 8 in *.
  assert (KK: Ptrofs.unsigned (Ptrofs.add o1 (Ptrofs.repr k)) = Ptrofs.unsigned o1 + k).
  { unfold Ptrofs.add. rewrite (Ptrofs.unsigned_repr k) by lia. apply Ptrofs.unsigned_repr. lia. }
  rewrite KK, OF. apply orb_true_iff in B3. rewrite !Z.leb_le in B3. lia.
Qed.

Lemma steady_ok: forall st a loc ofs bf, true_in st le m -> steady vars ce u (declared f) st a = true ->
  eval_lvalue ge e le m a loc ofs bf -> Ptrofs.unsigned ofs + sizeof ce (typeof a) <= Ptrofs.max_unsigned.
Proof.
  unfold steady; intros * TI SY LV. fold pr in SY.
  destruct (path ce a) as [[[r d] ex] | ] eqn:PA; [ | discriminate].
  destruct (part vars a) as [x | ] eqn:PT; [ | discriminate]. apply andb_true_iff in SY. destruct SY as [S1 S2]. apply Z.leb_le in S1.
  destruct (look st true r) as [ | c0 | | | | ] eqn:LK; try discriminate.
  destruct (rooted _ _ _ _ _ _ _ _ _ _ TI PA PT LK S2 LV) as (_ & o1 & _ & BD & OF).
  change (genv_cenv ge) with ce in BD. lia.
Qed.

(** *** Assignment *)

Lemma with_cells_ok: forall st l le1 m1, true_in st le1 m1 ->
  (forall c, In c l -> mine c = true /\ exists v, at_cell c v /\ Mem.loadv Mptr m1 v = Some (Vptr b o)) ->
  holds (with_cells u st l) le1 m1.
Proof.
  intros * TI L. unfold with_cells. split.
- destruct TI. constructor; simpl; auto. intros c I. apply in_app_iff in I. destruct I as [I | I].
  apply L; auto. apply filter_In in I. destruct I as [I _]. apply filter_In in I. apply t_cells; tauto.
- simpl. intros c I. apply in_app_iff in I. destruct I as [I | I]. apply L; auto.
  apply filter_In in I. destruct I as [I _]. apply filter_In in I. tauto.
Qed.

Lemma brought_ok: forall st a1 a2 loc ofs bf v2 v m' c, true_in st le m ->
  eval_lvalue ge e le m a1 loc ofs bf -> eval_expr ge e le m a2 v2 ->
  sem_cast v2 (typeof a2) (typeof a1) m = Some v -> assign_loc ge (typeof a1) m loc ofs bf v m' ->
  In c (brought vars ce u (declared f) a1 a2 st) -> mine c = true /\ exists w, at_cell c w /\ Mem.loadv Mptr m' w = Some (Vptr b o).
Proof.
  unfold brought; intros * TI LV EV CV AS I. fold pr in I.
  destruct (typeof a1) as [ | | | | | | | i1 at1 | ] eqn:T1; try contradiction.
  destruct (typeof a2) as [ | | | | | | | i2 at2 | ] eqn:T2; try contradiction.
  destruct (look st true a1) as [ | c1 | | | | ] eqn:L1; try contradiction.
  destruct (look st true a2) as [ | c2 | | | | ] eqn:L2; try contradiction.
  destruct (_ && _) eqn:CK; [ | contradiction]. rewrite !andb_true_iff in CK. destruct CK as [[[MC AL] S1] S2].
  apply in_flat_map in I. destruct I as (c0 & I & J). destruct (between c2 c0) as [k | ] eqn:BT; [ | contradiction].
  apply between_further in BT. subst c0. destruct (_ && _) eqn:CK in J; [ | contradiction]. destruct J as [<- | []].
  rewrite !andb_true_iff in CK. destruct CK as [[K0 K1] K2]. apply Z.leb_le in K0. apply Z.leb_le in K1. apply proj_sumbool_true in K2.
  split; [rewrite mine_further; exact MC | ].
  destruct (proj2 (look_ok p pr f vargs m0 b o e N LOCAL known_valid no_needs st le m TI) _ _ _ _ LV) as [A F]. rewrite L1 in A, F.
  rewrite F in AS by discriminate. clear F.
  destruct (proj1 (look_ok p pr f vargs m0 b o e N LOCAL known_valid no_needs st le m TI) _ _ EV) as [_ V2]. rewrite T2, L2 in V2.
  destruct (t_cells _ _ _ _ _ _ _ _ TI _ I) as (w & C1 & L).
  assert (v = v2). { unfold sem_cast in CV; simpl in CV. destruct v2; try discriminate. destruct (ident_eq i2 i1); congruence. } subst v2.
  inv AS; try discriminate. exists (Vptr loc (Ptrofs.add ofs (Ptrofs.repr k))). split; [exact (at_further _ _ _ k _ A) | ].
  pose proof (at_cell_fun _ _ _ _ _ C1 (at_further _ _ _ k _ V2)); subst w. simpl in L.
  assert (LV2: exists bf2, eval_lvalue ge e le m a2 b' ofs' bf2).
  { assert (PN: path ce a2 <> None) by (unfold steady in S2; intros X; rewrite X in S2; discriminate S2).
    destruct a2; try (exfalso; apply PN; reflexivity);
    (inv EV; first [ match goal with X: deref_loc ?t _ _ _ _ _ |- _ => assert (ZZ: t = Tstruct i2 at2) by exact T2; rewrite ZZ in X; inv X; try discriminate end;
                     try (match goal with X: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv X end); eauto
                   | match goal with X: fits_type _ _ |- _ => destruct X as (ch & X & _); simpl in T2; subst; discriminate X end ]). }
  destruct LV2 as (bf2 & LV2). pose proof (steady_ok _ _ _ _ _ TI S1 LV) as B1. pose proof (steady_ok _ _ _ _ _ TI S2 LV2) as B2.
  rewrite T1 in B1. rewrite T2 in B2.
  assert (SZ: sizeof ce (Tstruct i2 at2) = sizeof ce (Tstruct i1 at1)).
  { unfold sem_cast in CV; simpl in CV. destruct (ident_eq i2 i1); [subst; reflexivity | discriminate]. }
  rewrite SZ in B2. change (genv_cenv ge) with ce in *. set (n := sizeof ce (Tstruct i1 at1)) in *.
  assert (PZ: size_chunk Mptr = 8) by reflexivity. assert (MM: Ptrofs.max_unsigned = Ptrofs.modulus - 1) by reflexivity.
  assert (OFF: forall o0, Ptrofs.unsigned o0 + n <= Ptrofs.max_unsigned -> Ptrofs.unsigned (Ptrofs.add o0 (Ptrofs.repr k)) = Ptrofs.unsigned o0 + k).
  { intros o0 B0. pose proof (Ptrofs.unsigned_range o0). unfold Ptrofs.add. rewrite (Ptrofs.unsigned_repr k) by lia. apply Ptrofs.unsigned_repr. lia. }
  unfold aligned in AL. apply andb_true_iff in AL. destruct AL as [A1 A2]. apply proj_sumbool_true in A2.
  assert (D: (align_chunk Mptr | Ptrofs.unsigned ofs)).
  { eapply Z.divide_trans; [exact A2 | ]. match goal with X: _ -> (_ | Ptrofs.unsigned ofs) |- _ => apply X end. lia. }
  unfold Mem.loadv in *. rewrite (OFF _ B1). rewrite (OFF _ B2) in L. rewrite zle_true by lia.
  match type of L with context [zle ?x ?y] => destruct (zle x y); [ | discriminate L] end.
  eapply load_after_storebytes_at; eauto. apply Z.divide_add_r; auto.
Qed.

Lemma assign_ok: forall st a1 a2 loc ofs bf v2 v m', holds st le m ->
  eval_lvalue ge e le m a1 loc ofs bf -> eval_expr ge e le m a2 v2 ->
  sem_cast v2 (typeof a2) (typeof a1) m = Some v -> assign_loc ge (typeof a1) m loc ofs bf v m' ->
  holds (after_assign sg vars temps ce u (declared f) a1 a2 st) le m'.
Proof.
  intros * [TI MI] LV EV CV AL. apply with_cells_ok.
- eapply (store_ok p pr f vargs m0 b o e N VB LOCAL known_valid no_needs); eauto.
- intros c I. apply in_app_iff in I. destruct I as [I | I]; [eapply brought_ok; eauto | ]. apply filter_In in I. destruct I as [I W]. split; auto.
  destruct (t_cells _ _ _ _ _ _ _ _ TI _ I) as (w & AC & L). exists w. split; auto.
  destruct (mine_place _ (MI _ I) _ AC) as (b1 & o1 & -> & PH).
  assert (L': Mem.load Mptr m b1 (Ptrofs.unsigned o1) = Some (Vptr b o)) by (apply loadv_load; exact L).
  unfold Mem.loadv in *. destruct (zle _ _); [ | discriminate]. apply orb_true_iff in W. destruct W as [W | W].
  + destruct (proj2 (class_ok ge T P sg vargs m0 vars temps e VARS Nu fd WC FRESH APART PARTS m le MO TO) _ _ _ _ LV) as (_ & F).
    eapply load_other_block; eauto. apply not_eq_sym. eapply away_ok; eauto.
  + destruct (beyond_ok _ _ _ _ _ _ _ TI W LV AC) as (-> & o2 & E & LE). inv E.
    destruct LE; [eapply load_before | eapply load_after]; eauto.
Qed.

Lemma framed_assign: forall a1 loc ofs bf v m', framed P vargs m0 m -> tame sg vars temps true a1 = true ->
  eval_lvalue ge e le m a1 loc ofs bf -> assign_loc ge (typeof a1) m loc ofs bf v m' -> framed P vargs m0 m'.
Proof.
  intros * FR TM LV AL b1 c ofs1 v1 PB NA L.
  destruct (proj2 (class_ok ge T P sg vargs m0 vars temps e VARS Nu fd WC FRESH APART PARTS m le MO TO) _ _ _ _ LV) as (_ & F).
  eapply load_other_block; eauto. apply not_eq_sym. eapply unknown_place; eauto using tame_true.
Qed.

(** *** Calls *)

Variables (optid: option ident) (a: expr) (al: list expr) (tys tl: list type) (tres: type) (cc: calling_convention).
Variables (args: list val) (vf: val) (fd': fundef) (sg': fsig) (h: bool) (n: nat) (k: cont) (v: val) (m1: mem).
Hypothesis EF: eval_expr ge e le m a vf.
Hypothesis EA: eval_exprlist ge e le m al tl args.
Hypothesis TL: extends tys tl.
Hypothesis FF: Genv.find_funct ge vf = Some fd'.
Hypothesis LN: (n <= N)%nat.
Hypothesis KK: is_call_cont k.
Hypothesis R: runs ge k n (Callstate fd' args k m) (Returnstate v k m1).
Hypothesis WC': well_called ge T (private_here P e) (numbers_here ge e Nu) fd' sg' args m.
Hypothesis PA: h = true -> plain_args (private_here P e) sg' args.

Lemma framed_call: framed P vargs m0 m -> forallb (tame sg vars temps false) al = true ->
  framed (private_here P e) args m m1 -> framed P vargs m0 m1.
Proof.
  intros FR TM FC b1 c ofs1 v1 PB NA L. eapply FC; [left; exact PB | | eapply FR; eauto].
  intros j o1 X. edestruct arg_class as (aj & N1 & _ & F1);
    [exact VARS | exact WC | exact FRESH | exact APART | exact PARTS | exact MO | exact TO | exact EA | exact X | ].
  rewrite forallb_forall in TM. eapply unknown_place; [exact F1 | | exact PB | exact NA | reflexivity].
  apply tame_true. apply TM. eapply nth_error_In; eauto.
Qed.

Lemma holder_ok: forall st j d c, holds st le m -> holder ce u (declared f) st al tys j d = Some c ->
  mine c = true /\ exists b1 o1, nth_error args j = Some (Vptr b1 o1) /\ at_cell c (ahead d (Vptr b1 o1))
    /\ in_box (private_here P e) args m j d b o.
Proof.
  unfold holder; intros st j d c [TI MI] H. fold pr in H.
  destruct (argv st al tys j) as [ | c' | | | | ] eqn:AV; try discriminate.
  destruct (has_cell st (further d c')) eqn:HC; [ | discriminate]. destruct (mine c') eqn:MC; inv H.
  edestruct arg_ok as (x & NA & V); [exact LOCAL | exact known_valid | exact no_needs | exact TI | exact EA | exact TL | rewrite AV; discriminate | ].
  rewrite AV in V. simpl in V. apply has_cell_in in HC. destruct (t_cells _ _ _ _ _ _ _ _ TI _ HC) as (x1 & C1 & L).
  pose proof (at_further _ _ _ d _ V) as V'. rewrite (at_cell_fun _ _ _ _ _ C1 V') in L. destruct (mine_place _ MC _ V) as (b1 & o1 & -> & PH).
  split; [rewrite mine_further; auto | ]. exists b1, o1. split; auto. split; auto. exists b1, o1. auto.
Qed.

Lemma only_ok: forall j c b1 o1, only sg vars temps u al j c = true -> mine c = true ->
  at_cell c (Vptr b1 o1) -> forall o0, nth_error args j = Some (Vptr b1 o0) -> alone args j.
Proof.
  unfold only; intros j c b1 o1 OA MC AC o0 NJ i b2 o2 b3 o3 NE NI NJ'. assert (b3 = b1) by congruence. subst b3.
  edestruct arg_class as (aj & N1 & _ & F1);
    [exact VARS | exact WC | exact FRESH | exact APART | exact PARTS | exact MO | exact TO | exact EA | exact NI | ].
  destruct (mine_place _ MC _ AC) as (b4 & o4 & E & PH). inv E.
  rewrite forallb_forall in OA. assert (Q: In (i, aj) (combine (seq 0%nat (length al)) al)).
  { eapply in_pairs; [ | exact N1]. rewrite nth_error_seq.
    replace (Nat.ltb i (length al)) with true; auto. symmetry. apply Nat.ltb_lt. apply nth_error_Some. congruence. }
  apply OA in Q. simpl in Q. apply orb_true_iff in Q. destruct Q as [Q | Q]; [apply Nat.eqb_eq in Q; congruence | ].
  eapply away_ok; [exact F1 | exact Q | exact AC | exact PH].
Qed.

Lemma with_cell_ok: forall st c w le1, holds st le1 m1 -> mine c = true -> at_cell c w ->
  Mem.loadv Mptr m1 w = Some (Vptr b o) -> holds (with_cell c st) le1 m1.
Proof.
  unfold with_cell; intros * H MC AC L. destruct (has_cell st c); auto. destruct H as [TI MI]. split.
- destruct TI. constructor; simpl; auto. intros c' [<- | I]; eauto.
- simpl. intros c' [<- | I]; auto.
Qed.

Lemma was_freed_ok: forall st le1, holds st le1 m1 -> freed m1 b o -> holds (was_freed st) le1 m1.
Proof. intros * [TI MI] F. split; [ | intros c []]. destruct TI. constructor; simpl; auto. contradiction. Qed.

Lemma result_ok: forall st x, holds st (set_opttemp optid v le) m1 -> is_val x v ->
  holds (result_is optid x st) (set_opttemp optid v le) m1.
Proof.
  intros * [TI MI] V. split; auto. destruct TI. constructor; simpl; auto.
  intros y w LE. unfold get; simpl. destruct optid as [i | ]; simpl in *; [ | apply t_tmp; auto].
  rewrite PTree.gsspec in *. destruct (peq y i); [ | apply t_tmp; auto; rewrite PTree.gso; auto].
  inv LE. exact V.
Qed.

Lemma held_ok: forall j d c b1 o1, nth_error args j = Some (Vptr b1 o1) -> at_cell c (ahead d (Vptr b1 o1)) ->
  held args m1 j d b o -> exists w, at_cell c w /\ Mem.loadv Mptr m1 w = Some (Vptr b o).
Proof. intros * NA AC (w & A & L). exists (ahead d w). split; auto. congruence. Qed.

Lemma cases_ok: forall st st' q l, holds st le m -> holds st' (set_opttemp optid v le) m1 ->
  upholds ge N fd' (sg', h) q -> cases sg vars temps ce u (declared f) optid al tys st st' q = Some l ->
  may l (set_opttemp optid v le) m1.
Proof.
  intros * H H' UP CS. assert (VB': Mem.valid_block m b) by (eapply t_old; [exact (proj1 H) | exact VB]).
  specialize (UP _ _ _ _ _ _ _ _ _ LN KK R WC' PA). destruct q as [ | j d1 | j n0 d1 | j d1 | j]; simpl in CS; try discriminate.
- destruct (holder _ _ _ _ _ _ j d1) as [c | ] eqn:HO; [ | discriminate].
  destruct (only _ _ _ _ _ _ _) eqn:ON; inv CS.
  destruct (holder_ok _ _ _ _ H HO) as (MC & b1 & o1 & NA & AC & IB).
  destruct (held_ok _ _ _ _ _ NA AC (UP b o VB' (conj IB (only_ok _ _ _ _ ON MC AC _ NA)))) as (w & A & L).
  eexists. split; [left; reflexivity | eapply with_cell_ok; eauto].
- destruct (holder _ _ _ _ _ _ j d1) as [c | ] eqn:HO; [ | discriminate].
  destruct (holder_ok _ _ _ _ H HO) as (MC & b1 & o1 & NA & AC & IB).
  fold pr in CS. destruct (argv st al tys n0) as [ | d | | | | ] eqn:AV; try discriminate.
  destruct (mine d) eqn:MD; [ | discriminate]. destruct (only _ _ _ _ _ _ c) eqn:ON1; [ | discriminate].
  destruct (only _ _ _ _ _ _ d) eqn:ON2; inv CS.
  edestruct arg_ok as (x & NA2 & V); [exact LOCAL | exact known_valid | exact no_needs | exact (proj1 H) | exact EA | exact TL | rewrite AV; discriminate | ].
  rewrite AV in V. simpl in V. destruct (mine_place _ MD _ V) as (b2 & o2 & -> & PH2).
  assert (V': at_cell d (ahead 0 (Vptr b2 o2))) by (rewrite ahead_0; exact V).
  assert (RD: ready (Detach j n0 d1) (private_here P e) args m b o).
  { split; auto. split; [exact (only_ok _ _ _ _ ON1 MC AC _ NA) | ].
    split; [exists b2, o2; auto | exact (only_ok _ _ _ _ ON2 MD V _ NA2)]. }
  destruct (UP b o VB' RD) as [HE | [HE V1]].
  + destruct (held_ok _ _ _ _ _ NA AC HE) as (w & A & L).
    eexists. split; [left; reflexivity | eapply with_cell_ok; eauto].
  + destruct (held_ok _ _ _ _ _ NA2 V' HE) as (w & A & L).
    eexists. split; [right; left; reflexivity | ]. apply result_ok; [eapply with_cell_ok; eauto | exact V1].
- destruct (holder _ _ _ _ _ _ j d1) as [c | ] eqn:HO; [ | discriminate].
  destruct (only _ _ _ _ _ _ _) eqn:ON; inv CS.
  destruct (holder_ok _ _ _ _ H HO) as (MC & b1 & o1 & NA & AC & IB).
  destruct (UP b o VB' (conj IB (only_ok _ _ _ _ ON MC AC _ NA))) as [FR | HE].
  + eexists. split; [right; left; reflexivity | apply was_freed_ok; auto].
  + destruct (held_ok _ _ _ _ _ NA AC HE) as (w & A & L).
    eexists. split; [left; reflexivity | eapply with_cell_ok; eauto].
- fold pr in CS. destruct (aval_eq (argv st al tys j) Item) as [AV | ]; [ | discriminate]. inv CS.
  edestruct arg_ok as (x & NA & V); [exact LOCAL | exact known_valid | exact no_needs | exact (proj1 H) | exact EA | exact TL | rewrite AV; discriminate | ].
  rewrite AV in V. simpl in V. subst x. destruct (UP b o VB' NA) as [X | [X | X]].
  + eexists. split; [left; reflexivity | apply result_ok; auto].
  + eexists. split; [right; left; reflexivity | apply result_ok; auto].
  + eexists. split; [right; right; left; reflexivity | apply was_freed_ok; auto].
Qed.

Lemma after_call_ok: forall st, holds st le m -> framed (private_here P e) args m m1 ->
  (forall g t1 t2 t3 q, a = Evar g (Tfunction t1 t2 t3) -> declared f g = false -> In q (updates g) ->
     upholds ge N fd' (sg', h) q) ->
  may (after_call sg vars temps ce facts updates u (declared f) optid a al tys st) (set_opttemp optid v le) m1.
Proof.
  intros st H FC UP. unfold after_call. set (st' := with_cells _ _ _).
  assert (H': holds st' (set_opttemp optid v le) m1).
  { apply with_cells_ok.
    - eapply (Promises.call_ok p facts pr f vargs m0 b o e N VB LOCAL known_valid no_needs FACTS); eauto. exact (proj1 H).
    - intros c I. apply filter_In in I. destruct I as [I W]. destruct H as [TI MI]. split; auto.
      destruct (t_cells _ _ _ _ _ _ _ _ TI _ I) as (w & AC & L). exists w. split; auto.
      destruct (mine_place _ (MI _ I) _ AC) as (b1 & o1 & -> & PH).
      unfold Mem.loadv in *. destruct (zle _ _); [ | discriminate]. eapply FC; [exact PH | | exact L].
      intros j o2 X. edestruct arg_class as (aj & N1 & _ & F1);
        [exact VARS | exact WC | exact FRESH | exact APART | exact PARTS | exact MO | exact TO | exact EA | exact X | ].
      rewrite forallb_forall in W. eapply away_ok; [exact F1 | apply W; eapply nth_error_In; eauto | exact AC | exact PH | reflexivity]. }
  assert (ONE: may (st' :: nil) (set_opttemp optid v le) m1) by (exists st'; split; [left |]; auto).
  destruct (gone st'); auto. destruct a; auto. destruct t; auto. destruct (declared f i) eqn:DC; auto.
  assert (UP': forall q, In q (updates i) -> upholds ge N fd' (sg', h) q) by (intros; eapply UP; eauto).
  clear UP. induction (updates i) as [ | q l1 IH]; simpl; auto.
  destruct (cases _ _ _ _ _ _ _ _ _ _ _ q) eqn:CS.
- eapply cases_ok; eauto. apply UP'; left; auto.
- apply IH. intros; apply UP'; right; auto.
Qed.

End STATE.

(** *** Statements *)

Definition over (m': mem) (v: val) : Prop := framed P vargs m0 m' /\ result u vargs v m' b o.

Lemma at_return: forall st le m rv v m', holds st le m -> framed P vargs m0 m -> is_val rv v ->
  settled u st rv = true -> Mem.free_list m (blocks_of_env ge e) = Some m' -> over m' v.
Proof.
  intros * [T1 MI] FR V SE FL.
  assert (OUT: forall b1, Mem.valid_block m0 b1 -> forall lo hi, ~ In (b1, lo, hi) (blocks_of_env ge e)).
  { intros b1 V1 lo hi I. unfold blocks_of_env in I. apply in_map_iff in I.
    destruct I as ([x [b2 ty]] & E1 & I). apply PTree.elements_complete in I.
    unfold block_of_binding in E1. inv E1. eapply FRESH; [exists x, ty; exact I | exact V1]. }
  assert (CELL: forall i d, has_cell st (CArg i d) = true -> held vargs m' i d b o).
  { intros i d HC. apply has_cell_in in HC. destruct (t_cells _ _ _ _ _ _ _ _ T1 _ HC) as (a & A & L).
    destruct (MINE _ (MI _ HC)) as (b1 & o1 & A1 & V1). simpl in A. rewrite A1 in A. inv A.
    exists (Vptr b1 o1). split; auto. simpl. simpl in L. unfold Mem.loadv in *.
    destruct (zle _ _); [ | discriminate]. eapply load_after_free_list; eauto. apply OUT. eapply co_private; eauto. }
  assert (GONE: gone st = true -> freed m' b o).
  { intros G. eapply older_freed; [eapply older_free_list; eauto | eapply t_old; eauto | eapply t_gone; eauto]. }
  split.
- intros b1 c ofs v1 PB NA L. eapply load_after_free_list; eauto. apply OUT. eapply co_private; eauto.
- unfold settled in SE. unfold result. destruct u as [ | j d | j n d | j d | j]; auto.
  + apply orb_true_iff in SE. destruct SE as [SE | SE]; auto. apply andb_true_iff in SE. destruct SE as [S1 S2].
    apply proj_sumbool_true in S2. subst rv. auto.
  + apply orb_true_iff in SE. destruct SE as [SE | SE]; auto.
  + rewrite !orb_true_iff in SE. destruct SE as [[SE | SE] | SE]; auto;
    apply proj_sumbool_true in SE; subst rv; auto.
Qed.

(** Running [s] and then [k] from one of the states [l] ends as it should. *)

Definition good (n: nat) (l: list know) (s: statement) (k: cont) : Prop :=
  forall i le m v m', (i <= n)%nat -> mem_ok m -> tmp_ok m le -> framed P vargs m0 m -> may l le m ->
    runs ge K i (State f s k e le m) (Returnstate v K m') -> over m' v.

Lemma good_may: forall n l l' s k, good n l s k -> (forall le m, may l' le m -> may l le m) -> good n l' s k.
Proof. intros * G H i le m v m' LI MO TO FR M. eapply G; eauto. Qed.

Lemma good_less: forall n n' l s k, good n l s k -> (n' <= n)%nat -> good n' l s k.
Proof. intros * G L i le m v m' LI. eapply G; lia. Qed.

Lemma good_none: forall n s k, good n nil s k.
Proof. intros n s k i le m v m' _ _ _ _ (st & [] & _). Qed.

Lemma may_joined: forall l1 l2 le m, may l1 le m \/ may l2 le m -> may (tidy (l1 ++ l2)) le m.
Proof. intros. apply may_tidy, may_app; auto. Qed.

Lemma iterate_found: forall turn n I0 r, iterate n turn I0 = Some r ->
  exists I out back, turn I = Some (out, back) /\ r = mk_endings out nil nil
    /\ (forall le m, may back le m -> may I le m) /\ (forall le m, may I0 le m -> may I le m).
Proof.
  assert (STOP: forall back I, forallb (fun s => existsb (entails s) I) back = true ->
    forall le m, may back le m -> may I le m).
  { intros back I F le m (s & J & H). rewrite forallb_forall in F. specialize (F _ J).
    apply existsb_exists in F. destruct F as (s' & J' & E). exists s'. split; auto. eapply holds_entails; eauto. }
  induction n; intros I0 r IT; simpl in IT; destruct (turn I0) as [[out back] | ] eqn:TU; try discriminate;
  destruct (forallb _ back) eqn:F; try discriminate;
  try (inv IT; exists I0, out, back; split; [exact TU | split; [reflexivity | split; [eapply STOP; eauto | auto]]]; fail).
  apply IHn in IT. destruct IT as (I & out1 & back1 & A & B & C & D). exists I, out1, back1.
  split; [exact A | split; [exact B | split; [exact C | ]]]. intros le m M. apply D.
  match goal with |- may (if ?c then _ else _) _ _ => destruct c end;
  [apply may_tidy | apply may_meet_all]; apply may_app; auto.
Qed.

Local Arguments iterate : simpl never.

Ltac first_step R :=
  inv R; match goal with X: loose_step _ _ _ _ |- _ => inv_loose X end;
  try match goal with X: is_call_cont _ |- _ => exact (False_ind _ X) end;
  try match goal with X: _ = Sskip \/ _ |- _ => destruct X; try discriminate end;
  try match goal with X: _ = Sbreak \/ _ |- _ => destruct X; try discriminate end.

Ltac again := match goal with X: runs _ _ _ _ _ |- _ => exact X end.

Definition fine (s: statement) : Prop := forall n k l r, (n <= N)%nat -> ok s = true -> follows s l = Some r ->
  Runs.over K k -> call_cont k = K ->
  good n (e_nrm r) Sskip k -> good n (e_brk r) Sbreak k -> good n (e_cnt r) Scontinue k ->
  good n l s k.

Lemma fine_seq: forall s1 s2, fine s1 -> fine s2 -> fine (Ssequence s1 s2).
Proof.
  unfold fine; intros s1 s2 IHs1 IHs2 n k ss r LN OK EX OV CC G1 G2 G3; (destruct ss as [ | st0 ss0]; [apply good_none | ]);
  cbn [follow] in EX; set (ss := st0 :: ss0) in *; clearbody ss; clear st0 ss0.
  simpl in OK. apply andb_true_iff in OK. destruct OK as [O1 O2].
  destruct (follows s1 ss) as [r1 | ] eqn:E1; [ | discriminate].
  destruct (follows s2 (e_nrm r1)) as [r2 | ] eqn:E2; inv EX. simpl in *.
  intros j le m v m' LJ MO TO FR M R. first_step R.
  eapply (IHs1 n) with (k := Kseq s2 k); [auto | exact O1 | exact E1 | constructor; auto | auto | | | | | exact MO | exact TO | exact FR | exact M | again]; [ | | | lia].
  + intros j1 le1 m1 v1 m2 L1 MO1 TO1 FR1 M1 R1. first_step R1.
    eapply (IHs2 n) with (k := k); [auto | exact O2 | exact E2 | auto | auto | auto | | | | exact MO1 | exact TO1 | exact FR1 | exact M1 | again]; [ | | lia].
    eapply good_may; [exact G2 | intros; apply may_joined; auto].
    eapply good_may; [exact G3 | intros; apply may_joined; auto].
  + intros j1 le1 m1 v1 m2 L1 MO1 TO1 FR1 M1 R1. first_step R1.
    eapply G2; [ | exact MO1 | exact TO1 | exact FR1 | | again]; [lia | apply may_joined; auto].
  + intros j1 le1 m1 v1 m2 L1 MO1 TO1 FR1 M1 R1. first_step R1.
    eapply G3; [ | exact MO1 | exact TO1 | exact FR1 | | again]; [lia | apply may_joined; auto].
Qed.

Lemma fine_chosen: forall z sl, every fine sl -> fine (seq_of_labeled_statement (select_switch z sl)).
Proof.
  intros. apply select_switch_all; auto using fine_seq.
  unfold fine; intros n k [ | st l] r LN OK EX OV CC G1 G2 G3; [apply good_none | ]. inv EX. exact G1.
Qed.

Lemma may_part: forall r1 r, part_of joined r1 r -> forall le m,
  (may (e_nrm r1) le m -> may (e_nrm r) le m) /\ (may (e_brk r1) le m -> may (e_brk r) le m) /\ (may (e_cnt r1) le m -> may (e_cnt r) le m).
Proof.
  induction 1; intros le m; [auto | | ]; destruct (IHpart_of le m) as (A & B & C); unfold joined; simpl;
  repeat split; intros; apply may_joined; auto.
Qed.

Theorem follow_ok: forall s, fine s.
Proof.
  induction s using statement_deep_ind;
  try (apply fine_seq; assumption); unfold fine in *; intros n k ss r LN OK EX OV CC G1 G2 G3; (destruct ss as [ | st0 ss0]; [apply good_none | ]);
  cbn [follow] in EX; set (ss := st0 :: ss0) in *; clearbody ss; clear st0 ss0; try discriminate.
- (* skip *) inv EX. exact G1.
- (* assignment *)
  destruct (tame _ _ _ _ _) eqn:TM; [ | discriminate]. inv EX. simpl in OK. apply andb_true_iff in OK. destruct OK as [O1 O2].
  intros j le m v m' LJ MO TO FR (st & I & H) R. first_step R.
  edestruct assign_keeps as (A & B & _);
    [exact VARS | exact WC | exact FRESH | exact APART | exact PARTS | exact SIMPLE | reflexivity | exact MO | exact TO | eauto .. | ].
  eapply G1; [ | exact A | exact B | eapply framed_assign with (m := m); eauto | | again]; [lia | ].
  simpl. apply may_tidy. eexists. split; [apply in_map; exact I | eapply assign_ok with (m := m); eauto].
- (* set *)
  inv EX. simpl in OK. intros j le m v m' LJ MO TO FR (st & I & H) R. first_step R.
  eapply G1; [ | exact MO | | exact FR | | again]; [lia | | ].
  { intros x b0 o0 X. rewrite PTree.gsspec in X. destruct (peq x i); auto. inv X.
    match goal with X: eval_expr _ _ _ _ _ _ |- _ =>
      destruct (proj1 (class_ok ge T P sg vargs m0 vars temps e VARS Nu fd WC FRESH APART PARTS m le MO TO) _ _ X _ _ eq_refl) end.
    split; auto. eapply cle_fits; eauto. }
  simpl. apply may_tidy. eexists. split; [apply in_map; exact I | ]. destruct H as [TI MI]. split; auto.
  match goal with X: eval_expr _ _ _ _ _ _ |- _ =>
    destruct (proj1 (look_ok p pr f vargs m0 b o e N LOCAL known_valid no_needs st le m TI) _ _ X) as [V _] end.
  destruct TI. constructor; auto. intros x w. unfold get; simpl. rewrite !PTree.gsspec.
  destruct (peq x i); [ | apply t_tmp]. intros X; inv X. exact V.
- (* call *)
  destruct (classify_fun (typeof e0)) as [tys tres cc | ] eqn:CF; [ | discriminate].
  destruct (forallb _ _) eqn:TM; [ | discriminate]. inv EX.
  simpl in OK. apply andb_true_iff in OK. destruct OK as [NKO OK]. destruct (callees e0) as [lc | ] eqn:CE; [ | discriminate].
  intros j le m v m' LJ MO TO FR (st & I & H) R. first_step R.
  match goal with X: classify_fun _ = fun_case_f _ _ _ |- _ => rewrite CF in X; inv X end.
  match goal with X: runs _ _ _ _ _ |- _ => rename X into R end.
  edestruct CALLEES as ([sg' h] & IN & HF & QU); eauto.
  rewrite forallb_forall in OK. specialize (OK _ IN). simpl in OK. rewrite !andb_true_iff in OK. destruct OK as [[OK AO] RO].
  match goal with X: eval_exprlist _ _ _ _ _ _ ?w |- _ => rename X into EL; rename w into args0 end.
  assert (WC': well_called ge T (private_here P e) (numbers_here ge e Nu) fd0 sg' args0 m)
    by (eapply callee_called with (fd := fd); eauto; reflexivity).
  assert (PA: h = true -> plain_args (private_here P e) sg' args0).
  { intros HE. subst h. unfold args_ok in AO. simpl in AO.
    rewrite forallb_forall in AO. intros j0 b0 o1 NA NO.
    edestruct arg_class as (aj & N1 & _ & F1);
      [exact VARS | exact WC | exact FRESH | exact APART | exact PARTS | exact MO | exact TO | exact EL | exact NA | ].
    assert (Q: In (j0, aj) (combine (seq O (length l)) l)).
    { eapply in_pairs; [ | exact N1]. rewrite nth_error_seq.
      replace (Nat.ltb j0 (length l)) with true; auto. symmetry. apply Nat.ltb_lt. apply nth_error_Some. congruence. }
    apply AO in Q. simpl in Q. unfold is_out in NO. rewrite NO in Q. simpl in Q.
    apply (cle_fits _ _ _ _ _ _ _ _ _ _ Q) in F1. unfold private_here. simpl in F1. tauto. }
  destruct (runs_split ge K _ _ _ _ R o0 f e le k OV) as (n1 & n2 & v1 & m1 & R1 & R2 & LEN).
  { constructor. }
  destruct (runs_return _ _ _ _ _ _ _ _ _ _ _ _ R2 OV) as (n3 & -> & R3).
  assert (LN1: (n1 <= N)%nat) by lia.
  assert (RP: respects_pointers T (private_here P e) (numbers_here ge e Nu) sg' args0 m v1 m1).
  { eapply HF; [exact LN1 | | exact R1 | exact WC' | exact PA]. exact Logic.I. }
  assert (FC: framed (private_here P e) args0 m m1).
  { eapply QU; [exact LN1 | | exact R1 | exact WC' | exact PA]. exact Logic.I. }
  edestruct (call_keeps ge T P sg vargs m0 vars temps e) with (m := m) (le := le) (f := f) as (A & B & _); eauto.
  eapply G1; [ | exact A | exact B | eapply framed_call with (m := m) (le := le); eauto | | exact R3]; [lia | ].
  simpl. apply may_tidy.
  assert (AC: may (after_call sg vars temps ce facts updates u (declared f) o0 e0 l tyargs st) (set_opttemp o0 v1 le) m1).
  { eapply after_call_ok with (m := m) (args := args0) (n := n1) (k := Kcall o0 f e le k) (sg' := sg') (h := h); eauto.
    exact Logic.I. intros * -> DC IQ. eapply UPDATES; eauto. }
  destruct AC as (s' & I' & H'). exists s'. split; auto. apply in_flat_map. exists st; auto.
- (* if *)
  simpl in OK. apply andb_true_iff in OK. destruct OK as [O1 O2].
  destruct (follows s1 _) as [r1 | ] eqn:E1; [ | discriminate].
  destruct (follows s2 _) as [r2 | ] eqn:E2; inv EX. simpl in *.
  intros j le m v m' LJ MO TO FR (st & I & H) R. first_step R.
  assert (CB: can_be ce u (declared f) b0 e0 st = true).
  { unfold can_be. destruct (truth _ _ _ st e0) as [y | ] eqn:TR; auto.
    replace y with b0; [destruct b0; reflexivity | ].
    eapply (truth_ok p pr f vargs m0 b o e N LOCAL known_valid no_needs st le m (proj1 H)); eauto. }
  destruct b0.
  + eapply (IHs1 n) with (k := k); [auto | exact O1 | exact E1 | auto | auto | | | | | exact MO | exact TO | exact FR | | again]; [ | | | lia | exists st; split; auto; apply filter_In; auto];
    (eapply good_may; [eassumption | intros; apply may_joined; auto]).
  + eapply (IHs2 n) with (k := k); [auto | exact O2 | exact E2 | auto | auto | | | | | exact MO | exact TO | exact FR | | again]; [ | | | lia | exists st; split; auto; apply filter_In; auto];
    (eapply good_may; [eassumption | intros; apply may_joined; auto]).
- (* loop *)
  simpl in OK. apply andb_true_iff in OK. destruct OK as [O1 O2].
  destruct (iterate_found _ _ _ _ EX) as (I & out & back & TU & -> & BACK & INIT). simpl in *.
  clear EX G2 G3. eapply good_may with (l := I); [ | exact INIT]. clear INIT.
  destruct (follows s1 I) as [r1 | ] eqn:E1; [ | discriminate].
  destruct (follows s2 _) as [r2 | ] eqn:E2; [ | discriminate]. inv TU.
  assert (LOOP: forall n', (n' <= n)%nat -> good n' I (Sloop s1 s2) k); [ | apply LOOP; auto].
  induction n' as [ | n' IHn]; intros LE j le m v m' LJ MO TO FR M R; [replace j with O in R by lia; inv R | ].
  first_step R.
  assert (OUT: forall j1 le1 m1 v1 m2, (j1 <= n')%nat -> mem_ok m1 -> tmp_ok m1 le1 -> framed P vargs m0 m1 ->
    may (e_brk r1) le1 m1 \/ may (e_brk r2) le1 m1 ->
    runs ge K j1 (State f Sskip k e le1 m1) (Returnstate v1 K m2) -> over m2 v1).
  { intros. eapply G1; [ | | | | | eassumption]; auto; [lia | apply may_joined; auto]. }
  assert (SECOND: good n' (tidy (e_nrm r1 ++ e_cnt r1)) s2 (Kloop2 s1 s2 k)).
  { eapply IHs2; [lia | exact O2 | exact E2 | constructor; auto | auto | | | ].
    - intros j1 le1 m1 v1 m2 L1 MO1 TO1 FR1 T1 R1. first_step R1.
      eapply IHn; [lia | | exact MO1 | exact TO1 | exact FR1 | | again]; [lia | auto].
    - intros j1 le1 m1 v1 m2 L1 MO1 TO1 FR1 T1 R1. first_step R1.
      eapply OUT; [ | exact MO1 | exact TO1 | exact FR1 | right; exact T1 | again]. lia.
    - intros j1 le1 m1 v1 m2 L1 MO1 TO1 FR1 T1 R1. first_step R1. }
  eapply (IHs1 n') with (k := Kloop1 s1 s2 k); [lia | exact O1 | exact E1 | constructor; auto | auto | | | | | exact MO | exact TO | exact FR | exact M | again]; [ | | | lia].
  + intros j1 le1 m1 v1 m2 L1 MO1 TO1 FR1 T1 R1. first_step R1.
    eapply SECOND; [ | exact MO1 | exact TO1 | exact FR1 | apply may_joined; auto | again]. lia.
  + intros j1 le1 m1 v1 m2 L1 MO1 TO1 FR1 T1 R1. first_step R1.
    eapply OUT; [ | exact MO1 | exact TO1 | exact FR1 | left; exact T1 | again]. lia.
  + intros j1 le1 m1 v1 m2 L1 MO1 TO1 FR1 T1 R1. first_step R1.
    eapply SECOND; [ | exact MO1 | exact TO1 | exact FR1 | apply may_joined; auto | again]. lia.
- (* break *) inv EX. exact G2.
- (* continue *) inv EX. exact G3.
- (* return *)
  destruct o0 as [a | ]; intros j le m v m' LJ MO TO FR (st & I & H) R; first_step R;
  match goal with X: runs _ _ _ _ _ |- _ => rename X into R end; rewrite CC in R;
  apply runs_returned in R; inv R;
  (destruct (forallb _ ss) eqn:FA; [ | discriminate]); rewrite forallb_forall in FA; specialize (FA _ I).
  + eapply at_return; [exact H | exact FR | | exact FA | eassumption].
    match goal with X: eval_expr _ _ _ _ _ _ |- _ =>
      destruct (proj1 (look_ok p pr f vargs m0 b o e N LOCAL known_valid no_needs st le m (proj1 H)) _ _ X) as [V _] end.
    unfold returned_value. fold pr. destruct (plain_cast (typeof a) (fn_return f)) eqn:PC.
    { match goal with X: sem_cast _ _ _ _ = _ |- _ => rewrite (plain_cast_same _ _ _ _ _ PC X) end. exact V. }
    destruct (_ && _ && _) eqn:Y; [ | exact Logic.I]. rewrite !andb_true_iff in Y. destruct Y as [[Y1 Y2] Y3].
    apply proj_sumbool_true in Y3. rewrite Y3 in V. simpl in V. subst.
    match goal with X: sem_cast Vone _ _ _ = _ |- _ => exact (cast_one _ _ _ _ Y1 Y2 X) end.
  + eapply at_return; [exact H | exact FR | | exact FA | eassumption]. exact Logic.I.
- (* switch *)
  match type of EX with match ?a with _ => _ end = _ =>
    change a with (follow_entries sg vars temps ce facts updates u (fn_return f) (declared f) sl false ss) in EX end.
  destruct (follow_entries sg vars temps ce facts updates u (fn_return f) (declared f) sl false ss) as [r1 | ] eqn:EE; [injection EX as <- | discriminate].
  cbn [e_nrm e_brk e_cnt] in *.
  intros j le m v m' LJ MO TO FR M R. first_step R.
  match goal with X: sem_switch_arg _ _ = Some ?y |- _ => set (z := y) in *; clearbody z end.
  edestruct follow_entries_ok with (z := z) as (r2 & E2 & PO); [exact EE | ].
  pose proof (fine_chosen z _ H) as FS.
  assert (OK': ok (seq_of_labeled_statement (select_switch z sl)) = true).
  { apply (select_switch_all (fun s => ok s = true)); auto.
    - intros s1 s2 X Y. simpl. rewrite X; auto.
    - simpl in OK. revert OK. clear. induction sl; simpl; intros OK; auto. apply andb_true_iff in OK. destruct OK; auto. }
  pose proof (may_part _ _ PO) as MP.
  eapply (FS n) with (k := Kswitch k); [auto | exact OK' | exact E2 | constructor; auto | auto | | | | | exact MO | exact TO | exact FR | exact M | again]; [ | | | lia].
  + intros j1 le1 m1 v1 m2 L1 MO1 TO1 FR1 M1 R1. first_step R1.
    eapply G1; [ | exact MO1 | exact TO1 | exact FR1 | | again]; [lia | apply may_joined; left; apply (MP le1 m1); exact M1].
  + intros j1 le1 m1 v1 m2 L1 MO1 TO1 FR1 M1 R1. first_step R1.
    eapply G1; [ | exact MO1 | exact TO1 | exact FR1 | | again]; [lia | apply may_joined; right; apply (MP le1 m1); exact M1].
  + intros j1 le1 m1 v1 m2 L1 MO1 TO1 FR1 M1 R1. first_step R1.
    eapply G3; [ | exact MO1 | exact TO1 | exact FR1 | | again]; [lia | apply (MP le1 m1); exact M1].
Qed.

End RUN.
