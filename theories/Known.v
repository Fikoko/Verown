(** * What is known inside a trusted function

  The check that [Inside] proves sound. It follows the order of statements, and remembers what may
  have been released so far, and which pointers are certainly valid.

  How much may have been released is one of three things: nothing, only what the variables of [PDrop]
  arguments held, or anything. It uses the classes that [Bodies] found. *)

From Stdlib Require Import Program.Equality Classical.
From compcert Require Import Coqlib Maps AST Integers Values Memory Memdata Globalenvs Events.
From compcert Require Import Smallstep Ctypes Cop Clight.
From Verown Require Import Loose.
From Verown Require Import Ownership ClightMonitor Simulation Invariant Contract Checker
  Provenance Frames Escape Primitives Runs Bodies.
From Verown Require Leaks.

Inductive mode : Type := Whole | InnerGone | Gone.

Definition mle (a b: mode) : bool :=
  match a, b with
  | Whole, _ | _, Gone | InnerGone, InnerGone => true
  | _, _ => false
  end.

Definition mmax (a b: mode) : mode := if mle a b then b else a.

Lemma mle_refl: forall a, mle a a = true. Proof. destruct a; auto. Qed.
Lemma mle_trans: forall a b c, mle a b = true -> mle b c = true -> mle a c = true.
Proof. destruct a, b, c; auto. Qed.
Lemma mmax_l: forall a b, mle a (mmax a b) = true. Proof. destruct a, b; auto. Qed.
Lemma mmax_r: forall a b, mle b (mmax a b) = true. Proof. destruct a, b; auto. Qed.

(** ** What is known at a point of the body

  If something may have been released, some pointers can still be known to be _valid_: if they point to a
  tracked block, it has not been released since the function was called. That is what a function relies on
  after it moved the memory of a container.

  A function can also move the memory out of a container with a helper that writes the old pointer to a
  variable of the function. The function then releases what that variable holds. Three facts say that
  this does not release anything that the container still holds.

  A function may be given a pointer to use, along with a container that it updates. The first checker rejects a
  call where that pointer refers to the memory that is replaced. So the function may use it at any time,
  as long as it knows that a variable holds this pointer and not another.

  A structure can hold several pointers. A function that releases one of them can still use the others only if they
  are different pointers. *)

Inductive fact : Type :=
  | Bare                (**r the variable for the result holds no tracked pointer *)
  | Emptied             (**r in a helper: neither does the structure that the pointers were moved from *)
  | Split (x: ident)    (**r the variable [x] of this function or that for the result holds none *)
  | Lasts (x: ident)    (**r the temporary [x] holds a pointer to memory that the function does not release *)
  | Ours (x: ident)     (**r the temporary [x] holds no tracked pointer: it may hold one to memory that the function has allocated *)
  | Distinct            (**r no two fields of the variable for the result hold the same tracked pointer *)
  | Fresh (i: Z * Z).   (**r these bytes of the variable for the result hold no tracked pointer: what the function stored there is new, or [NULL] *)

Definition fact_eq: forall a b: fact, {a = b} + {a <> b}.
Proof. decide equality; try apply peq. decide equality; apply Z.eq_dec. Defined.

Record know : Type := mk_know {
  rel : mode;                  (**r how much may have been released *)
  valid : list ident;          (**r temporaries that hold valid pointers *)
  sound : list (Z * Z);        (**r bytes of the variable for the result that hold valid pointers *)
  spared : option ident;       (**r if this temporary holds no pointer, nothing has been released *)
  notes : list fact
}.

Definition start : know := mk_know Whole nil nil None nil.

Definition noted (l: list fact) (K: know) : know := mk_know (rel K) (valid K) (sound K) (spared K) l.
Definition has (l: list fact) (c: fact) : bool := existsb (fun d => proj_sumbool (fact_eq c d)) l.

Lemma has_true: forall l c, has l c = true <-> In c l.
Proof.
  unfold has; intros. rewrite existsb_exists. split.
- intros (y & I & E). apply proj_sumbool_true in E. subst; auto.
- intros I. exists c. split; auto. destruct (fact_eq c c); auto.
Qed.

Definition whole_in (K: know) : bool := match rel K with Whole => true | _ => false end.
Definition id_in (l: list ident) (x: ident) : bool := existsb (Pos.eqb x) l.
Definition range_in (l: list (Z * Z)) (i: Z * Z) : bool :=
  existsb (fun j => (fst i =? fst j) && (snd i =? snd j)) l.

(** [a] says at least as much as [b]. *)

Definition kle (a b: know) : bool :=
  forallb (has (notes a)) (notes b) &&
  (whole_in a
  || (mle (rel a) (rel b) && forallb (id_in (valid a)) (valid b) && forallb (range_in (sound a)) (sound b)
      && match spared b, spared a with
         | None, _ => true | Some x, Some y => Pos.eqb x y | Some _, None => false end)).

(** What holds on both of two paths. *)

Definition kjoin (a b: know) : know :=
  noted (filter (has (notes b)) (notes a))
  (if whole_in a then b else if whole_in b then a else
  mk_know (mmax (rel a) (rel b)) (filter (id_in (valid b)) (valid a)) (filter (range_in (sound b)) (sound a))
    (match spared a, spared b with Some x, Some y => if Pos.eqb x y then Some x else None | _, _ => None end) nil).

Definition omax (a b: option know) : option know :=
  match a, b with Some a, Some b => Some (kjoin a b) | None, x | x, None => x end.

Definition ole (a: option know) (b: know) : bool :=
  match a with Some a => kle a b | None => true end.

Lemma id_in_true: forall l x, id_in l x = true <-> In x l.
Proof.
  unfold id_in; intros. rewrite existsb_exists. split.
- intros (y & I & E). apply Pos.eqb_eq in E. subst; auto.
- intros I. exists x. split; auto. apply Pos.eqb_refl.
Qed.

Lemma range_in_true: forall l i, range_in l i = true <-> In i l.
Proof.
  unfold range_in; intros l [x y]. rewrite existsb_exists. split.
- intros ([x1 y1] & I & E). simpl in E. rewrite andb_true_iff, !Z.eqb_eq in E. destruct E; subst; auto.
- intros I. exists (x, y). split; auto. simpl. rewrite !Z.eqb_refl. reflexivity.
Qed.

Lemma kle_cases: forall a b, kle a b = true ->
  rel a = Whole \/ (rel a <> Whole /\ mle (rel a) (rel b) = true /\ (forall x, In x (valid b) -> In x (valid a))
    /\ (forall i, In i (sound b) -> In i (sound a)) /\ (forall x, spared b = Some x -> spared a = Some x)).
Proof.
  unfold kle, whole_in; intros a b L. apply andb_true_iff in L. destruct L as [_ L].
  destruct (rel a) eqn:R; auto; right; simpl orb in L;
  rewrite !andb_true_iff, !forallb_forall in L; destruct L as [[[L1 L2] L3] L4];
  (split; [discriminate | ]); (split; [exact L1 | ]);
  (split; [intros x I; apply id_in_true, L2; auto | ]);
  (split; [intros i I; apply range_in_true, L3; auto | ]);
  intros x E; rewrite E in L4; destruct (spared a); try discriminate; apply Pos.eqb_eq in L4; congruence.
Qed.

Lemma kle_notes: forall a b, kle a b = true -> forall c, In c (notes b) -> In c (notes a).
Proof.
  unfold kle; intros a b L c I. apply andb_true_iff in L. destruct L as [L _].
  rewrite forallb_forall in L. apply has_true; auto.
Qed.

Lemma kle_intro: forall a b, (forall c, In c (notes b) -> In c (notes a)) -> rel a = Whole \/ (mle (rel a) (rel b) = true /\ (forall x, In x (valid b) -> In x (valid a))
    /\ (forall i, In i (sound b) -> In i (sound a)) /\ (forall x, spared b = Some x -> spared a = Some x)) ->
  kle a b = true.
Proof.
  unfold kle, whole_in; intros a b LN L. apply andb_true_iff. split.
  { apply forallb_forall. intros c I. apply has_true; auto. }
  destruct L as [-> | (L1 & L2 & L3 & L4)]; auto. apply orb_true_iff. right.
  rewrite !andb_true_iff, !forallb_forall. repeat split; auto.
- intros x I. apply id_in_true; auto.
- intros x I. apply range_in_true; auto.
- destruct (spared b) as [x | ]; auto. rewrite (L4 _ eq_refl). apply Pos.eqb_refl.
Qed.

Lemma kle_refl: forall a, kle a a = true.
Proof. intros. apply kle_intro; auto. right. auto using mle_refl. Qed.

Lemma kle_trans: forall a b c, kle a b = true -> kle b c = true -> kle a c = true.
Proof.
  intros a b c X Y. apply kle_intro.
  { intros d I. eapply kle_notes; eauto. eapply kle_notes; eauto. }
  apply kle_cases in X. destruct X as [X | (X & X1 & X2 & X3 & X4)]; auto.
  apply kle_cases in Y. destruct Y as [Y | (Y & Y1 & Y2 & Y3 & Y4)].
- exfalso. rewrite Y in X1. destruct (rel a); try discriminate; congruence.
- right. split; [exact (mle_trans _ _ _ X1 Y1) | ]. split; [intros x I; apply X2, Y2, I | ].
  split; [intros x I; apply X3, Y3, I | intros x I; apply X4, Y4, I].
Qed.

Lemma kjoin_l: forall a b, kle a (kjoin a b) = true.
Proof.
  intros. apply kle_intro. { intros c I. apply filter_In in I. tauto. } unfold kjoin, noted, whole_in. destruct (rel a) eqn:R; auto; right;
  (destruct (rel b) eqn:Q; [rewrite R; repeat split; auto using mle_refl | | ]);
  (split; [reflexivity | ]); (split; [intros x I; simpl in I; apply filter_In in I; tauto | ]);
  (split; [intros x I; simpl in I; apply filter_In in I; tauto | ]);
  intros x E; simpl in E; destruct (spared a), (spared b); try discriminate;
  destruct (Pos.eqb _ _); congruence.
Qed.

Lemma kjoin_r: forall a b, kle b (kjoin a b) = true.
Proof.
  intros. apply kle_intro. { intros c I. apply filter_In in I. apply has_true; tauto. } unfold kjoin, noted, whole_in. destruct (rel b) eqn:R; auto; right;
  (destruct (rel a) eqn:Q; [rewrite R; repeat split; auto using mle_refl | | ]);
  (split; [reflexivity | ]);
  (split; [intros x I; simpl in I; apply filter_In in I; destruct I as [_ I]; apply id_in_true; auto | ]);
  (split; [intros x I; simpl in I; apply filter_In in I; destruct I as [_ I]; apply range_in_true; auto | ]);
  intros x E; simpl in E; destruct (spared a), (spared b); try discriminate;
  destruct (Pos.eqb _ _) eqn:X; try discriminate; apply Pos.eqb_eq in X; congruence.
Qed.

(** What is known in the states in which a statement can end: normally, with [break], with [continue]. *)

Record outcome : Type := ends { nrm : option know; brk : option know; cnt : option know }.

Definition both (a b: outcome) : outcome :=
  ends (omax (nrm a) (nrm b)) (omax (brk a) (brk b)) (omax (cnt a) (cnt b)).

(** ** What a function leaves behind

  The signature says what a function may release. These facts say what is still valid when it returns. *)

(** The function releases its argument, or returns it. An example is [realloc]. *)

Definition either (sg: fsig) : bool :=
  match sig_result sg, sig_out sg with
  | RMoveOf j, None => match nth_error (sig_params sg) j with Some PDrop => true | _ => false end
  | _, _ => false
  end.

(** The bytes of the fields of a structure that are pointers, also in the structures inside. *)

Fixpoint inner_slots (n: nat) (ce: composite_env) (ty: type) (d0: Z) : list (Z * Z) :=
  match n, ty with
  | S n, Tstruct id _ =>
      match ce!id with
      | Some co => flat_map (fun x => match x with
          | Member_plain i t =>
              match field_offset ce i (co_members co), t with
              | Errors.OK (d, Full), Tpointer _ _ =>
                  let o := Ptrofs.unsigned (Ptrofs.add Ptrofs.zero (Ptrofs.repr (d0 + d))) in
                  (o, o + sizeof ce t) :: nil
              | Errors.OK (d, Full), Tstruct _ _ => inner_slots n ce t (d0 + d)
              | _, _ => nil end
          | _ => nil end) (co_members co)
      | None => nil end
  | _, _ => nil
  end.

(** If the variable is a pointer itself, as for a parameter [char **s], then these are its own bytes. *)

Definition slots (ce: composite_env) (ty: type) : list (Z * Z) :=
  match ty with Tpointer _ _ => (0, sizeof ce ty) :: nil | _ => inner_slots 20 ce ty 0 end.

(** The structure that the pointers are moved from: the first argument that points to one. *)

Definition partner (sg: fsig) (tys: list type) : option nat :=
  match sig_out sg with
  | Some n => find (fun j => negb (Nat.eqb j n) && match nth_error tys j with Some (Tpointer (Tstruct _ _) _) => true | _ => false end)
                (seq 0 (length tys))
  | None => None end.

(** [b] has every permission in [m'] that it had in [m]: it has not been released. *)

Definition kept (m m': mem) (b: block) : Prop :=
  forall x k q, Mem.perm m b x k q -> Mem.perm m' b x k q.

Lemma kept_trans: forall m1 m2 m3 b, kept m1 m2 b -> kept m2 m3 b -> kept m1 m3 b.
Proof. unfold kept; auto. Qed.

(** The structure whose pointers the function may release does not hold the same tracked pointer twice. *)

Definition singled (ge: genv) (T: block -> Prop) (fd: fundef) (sg: fsig) (vargs: list val) (m: mem) : Prop :=
  forall n targs tres cc ty a b' o i j x y b, sig_out sg = Some n -> nth_error (sig_params sg) n = Some PDrop ->
    type_of_fundef fd = Tfunction targs tres cc -> nth_error targs n = Some (Tpointer ty a) ->
    nth_error vargs n = Some (Vptr b' o) -> In i (slots ge ty) -> In j (slots ge ty) -> i <> j ->
    covers x i = true -> covers y j = true ->
    ptr_at m b' b (Ptrofs.unsigned o + x) -> ptr_at m b' b (Ptrofs.unsigned o + y) -> ~ T b.

(** That is only a condition for functions that may release what a structure with several pointers holds. *)

Definition several (ce: composite_env) (ty: type) : bool := Nat.ltb 1 (length (slots ce ty)).
Definition drops_at (sg: fsig) (n: nat) : bool := match nth_error (sig_params sg) n with Some PDrop => true | _ => false end.

Definition twofold (ce: composite_env) (sg: fsig) (targs: list type) : bool :=
  match sig_out sg with
  | Some n => drops_at sg n && match nth_error targs n with Some (Tpointer ty _) => several ce ty | _ => false end
  | None => false end.

Lemma one_slot: forall ce ty i j, several ce ty = false -> In i (slots ce ty) -> In j (slots ce ty) -> i = j.
Proof.
  unfold several; intros ce ty i j S. destruct (slots ce ty) as [ | a [ | b l]]; simpl; try discriminate; intuition congruence.
Qed.

Lemma singled_one: forall (ge: genv) T fd sg vargs m, (forall targs tres cc, type_of_fundef fd = Tfunction targs tres cc -> twofold ge sg targs = false) ->
  singled ge T fd sg vargs m.
Proof.
  intros * H n targs tres cc ty a b' o i j x y b SO PD TF NT _ I J NE. exfalso. apply NE.
  specialize (H _ _ _ TF). unfold twofold, drops_at in H. rewrite SO, PD, NT in H. eapply one_slot; eauto.
Qed.

Record settles (ge: genv) (T P: block -> Prop) (fd: fundef) (sg: fsig) (vargs: list val)
    (m: mem) (v: val) (m': mem) : Prop := {
  (* the pointers in the variable that it updates are valid *)
  se_sound: forall n b' o targs tres cc ty a i x b, renews sg = true -> sig_out sg = Some n ->
    nth_error vargs n = Some (Vptr b' o) ->
    type_of_fundef fd = Tfunction targs tres cc -> nth_error targs n = Some (Tpointer ty a) ->
    In i (slots ge ty) -> covers x i = true ->
    ptr_at m' b' b (Ptrofs.unsigned o + x) -> T b -> kept m m' b;
  (* a pointer that it gives back is valid, and if it returns null, it has released nothing *)
  se_result: either sg = true -> forall b o, v = Vptr b o -> T b -> kept m m' b;
  se_null: either sg = true -> (forall b o, v <> Vptr b o) -> forall b, T b -> kept m m' b;
  (* it moves no pointers in variables that it was not given to use *)
  se_still: forall b' b x, P b' -> ~ target sg vargs b' ->
    (forall j o, nth_error vargs j = Some (Vptr b' o) -> nth_error (sig_params sg) j = Some PIgnore) ->
    ptr_at m' b' b x -> T b -> ptr_at m b' b x;
  (* if it moved tracked pointers to the variable for the result, the structure holds none *)
  se_split: forall n b1 o1 j b2 o2 targs tres cc ty a, moving sg = true -> sig_out sg = Some n ->
    nth_error vargs n = Some (Vptr b1 o1) -> type_of_fundef fd = Tfunction targs tres cc ->
    partner sg targs = Some j -> nth_error targs j = Some (Tpointer ty a) ->
    nth_error vargs j = Some (Vptr b2 o2) ->
    (forall b x, ptr_at m' b1 b x -> ~ T b)
    \/ (forall b x, Ptrofs.unsigned o2 <= x < Ptrofs.unsigned o2 + sizeof ge ty -> ptr_at m' b2 b x -> ~ T b)
}.

(** ** The check *)

(** No argument but [j] is a [PDrop]. *)

Definition sole (sg: fsig) (j: nat) : bool :=
  forallb (fun i => match nth_error (sig_params sg) i with Some PDrop => Nat.eqb i j | _ => true end)
    (seq 0 (length (sig_params sg))).

Section FLOW.

Variable sg: fsig.
Variable parms: list type.
Variable vars: locals.
Variable temps: ident -> cls.
Variable ce: composite_env.
Variable callees: expr -> option (list entry).

(** The parameter that points to the variable for the result, if the body never assigns it. *)
Variable vp: option ident.

(** The calls of functions that only use what their arguments point to: see [Direct]. *)
Variable direct: expr -> bool.

(** Argument [j] is given to be used, and a call would be rejected if an argument that the function may release
  gave access to the same resource. The monitor looks at the arguments from left to right, so that one comes first. *)

Definition untaken (j: nat) : bool :=
  match nth_error (sig_params sg) j with
  | Some PBorrow => forallb (fun i => match nth_error (sig_params sg) i with Some PDrop => Nat.ltb i j | _ => true end)
                      (seq 0 (length (sig_params sg)))
  | _ => false end.

Definition usable (j: nat) : bool :=
  match nth_error (sig_params sg) j with Some (PBorrow | POverlap | PPrune | PMove | PDrop) => true | _ => false end.

Definition source_usable : bool :=
  match source (sig_result sg) with Some j => usable j | None => true end.

(** What the variable for the result gets from the caller's memory was already there when the call began. So another
  argument that points to this variable gives access to nothing new. *)

Definition separate : bool :=
  match sig_out sg with
  | None => true
  | Some n => forallb (fun j => negb (comes_from sg j) || Nat.eqb j n) (seq 0 (length (sig_params sg))) &&
              match source (sig_result sg) with Some j => Nat.eqb j n | None => true end
  end.

(** [a] is read from memory that an argument points to, and which the function may use but not release. *)

Definition from_lent (a: expr) : bool :=
  separate && match class sg vars temps true a with At k | Within k => untaken k | _ => false end.

(** The value of [a], or its address if [lv], is a pointer to memory that the function does not release. *)

Fixpoint lasts (l: list fact) (lv: bool) (a: expr) : bool :=
  match a with
  | Etempvar x _ => has l (Lasts x)
  | Ederef b ty | Efield b _ ty => if lv || negb (loads ty) then lasts l false b else from_lent a
  | Eaddrof b _ => lasts l true b
  | Ecast b _ => lasts l false b
  | Ebinop op b c _ => summed op (typeof b) (typeof c) (lasts l false b) (lasts l false c) (lasts l false b && lasts l false c) false
  | _ => false end.

(** The value of [a], or its address if [lv], is not a tracked pointer. It may be one to memory that this function has allocated and stored in a field
  of the variable for the result. *)

Definition stored_fresh (l: list fact) (a: expr) : bool :=
  match field sg parms vars temps ce a with Some (i, _) => has l Bare || has l (Fresh i) | None => false end.

Fixpoint mine (l: list fact) (lv: bool) (a: expr) : bool :=
  cle (class sg vars temps lv a) Clean ||
  match a with
  | Etempvar x _ => has l (Ours x)
  | Ederef b ty | Efield b _ ty => if lv || negb (loads ty) then mine l false b else stored_fresh l a
  | Eaddrof b _ => mine l true b
  | Ecast b _ => mine l false b
  | Ebinop op b c _ => summed op (typeof b) (typeof c) (mine l false b) (mine l false c) (mine l false b && mine l false c) false
  | _ => false end.

(** The value of [a], or its address if [lv], is a valid pointer. *)

Fixpoint alive (K: know) (lv: bool) (a: expr) : bool :=
  cle (class sg vars temps lv a) Clean || lasts (notes K) lv a ||
  match a with
  | Etempvar x _ => id_in (valid K) x || has (notes K) (Lasts x)
  | Ederef b ty => (lv || negb (loads ty)) && alive K false b
  | Efield b _ ty =>
      if lv || negb (loads ty) then alive K false b
      else match field sg parms vars temps ce a with Some (i, _) => range_in (sound K) i | None => false end
  | Eaddrof b _ => alive K true b
  | Ecast b _ => alive K false b
  | Ebinop op b c _ => summed op (typeof b) (typeof c) (alive K false b) (alive K false c) (alive K false b && alive K false c) false
  | _ => false
  end.

(** Memory that a pointer of class [c] points to may be accessed. *)

Definition access_ok (M: mode) (c: cls) : bool :=
  match c with
  | Clean | Local _ => true
  | At j | Within j =>
      is_out sg j || untaken j || match M with
                     | Whole => usable j | InnerGone => usable j && sole sg j | Gone => false end
  | Inner | Drop | Lent => match M with Whole => true | _ => false end
  | Source => match M with Whole => source_usable | _ => false end
  | Echo j | Mixed j => match M with Whole => usable j && source_usable | _ => false end
  | Any | Top => false
  end.

Definition allowed (K: know) (lv: bool) (a: expr) : bool :=
  let c := class sg vars temps lv a in access_ok (rel K) c || (access_ok Whole c && alive K lv a) || mine (notes K) lv a.

Definition reads_ok (K: know) (lv: bool) (a: expr) : bool := forallb (allowed K true) (loaded lv a).

(** What the callee may use must be usable here. *)

Definition gives (a: expr) : cls := through sg vars (class sg vars temps false a).

(** [a] is released although the signature does not let the function release what it may point to. Then [Bodies] has proved that the function
  stored it itself, in a field of the variable for the result: see [releases_now]. So it is not tracked. *)

Definition self_stored (a: expr) : bool := fills_new sg && negb (release_ok sg vars temps a).
Definition dropped (a: expr) : cls := if self_stored a then Clean else gives a.

(** All pointers in the variable for the result are valid. *)

Definition firm (K: know) : bool :=
  match sig_out sg with
  | Some n => match nth_error parms n with Some (Tpointer ty _) => full ce (sound K) ty | _ => false end
  | None => true end.

(** What [a] gives access to can be used now. The variable for the result can be given to another function that
  updates it, as long as all pointers in it are valid: also after an earlier update. *)

Definition lent_still (K: know) (a: expr) : bool :=
  access_ok Whole (gives a) && firm K &&
  match class sg vars temps false a with
  | At j | Within j => untaken j || is_out sg j
  | Echo j | Mixed j => untaken j && alive K false a
  | _ => false end.

Definition hands_ok (K: know) (al: list expr) (sg': fsig) : bool :=
  forallb (fun x => match fst x with
                    | PIgnore => true
                    | md => match md with PDrop => self_stored (snd x) | _ => false end || access_ok (rel K) (gives (snd x))
                           || (access_ok Whole (gives (snd x)) && cle (class sg vars temps false (snd x)) Any
                               && alive K false (snd x))
                           || lent_still K (snd x)
                           || (cle (class sg vars temps false (snd x)) Any && mine (notes K) false (snd x)) end)
    (combine (sig_params sg') al).

(** A function that only uses what the arguments themselves point to can also be given a part of a structure whose
  pointers may not be used now. *)

Definition drops_any (sg': fsig) : bool := existsb (fun m => match m with PDrop => true | _ => false end) (sig_params sg').

Definition given_ok (K: know) (a: expr) (al: list expr) (sg': fsig) : bool :=
  hands_ok K al sg' || (direct a && negb (drops_any sg') && forallb (allowed K false) al).

(** If the callee may release what an argument gives access to, a later argument that it may use gives no access to that. *)

Definition drops_before (sg': fsig) (j: nat) : bool :=
  existsb (fun i => match nth_error (sig_params sg') i with Some PDrop => true | _ => false end) (seq 0 j).

Definition parts_ok (K: know) (al: list expr) (sg': fsig) : bool :=
  forallb (fun x => match nth_error (sig_params sg') (fst x) with
                    | Some PBorrow =>
                        negb (drops_before sg' (fst x)) || cle (gives (snd x)) Clean
                        || (cle (class sg vars temps false (snd x)) Any && (lasts (notes K) false (snd x) || mine (notes K) false (snd x)))
                        || match class sg vars temps false (snd x) with
                           | At k | Within k =>
                               untaken k && separate
                           | _ => false end
                    | _ => true end) (combine (seq 0 (length al)) al).

(** Only what the caller lets this function use is given to the callee to use. *)

Definition passes_ok (al: list expr) (sg': fsig) : bool :=
  forallb (fun x => match nth_error (sig_params sg') (fst x) with
                    | Some PIgnore => true
                    | _ => match class sg vars temps false (snd x) with
                           | At k | Within k | Echo k | Mixed k => usable k || is_out sg k
                           | Top => false
                           | _ => true end end) (combine (seq 0 (length al)) al).

Definition freed (M: mode) (al: list expr) (sg': fsig) : mode :=
  fold_right (fun x M => match fst x with
                         | PDrop => match dropped (snd x) with
                                    | Clean => M | Inner => mmax InnerGone M | _ => Gone end
                         | _ => M end) M (combine (sig_params sg') al).

Definition freed_all (M: mode) (al: list expr) (l: list entry) : mode :=
  fold_right (fun x M' => mmax (freed M al (fst x)) M') M l.

(** The callee cannot change the variable for the result. *)

Definition calm (al: list expr) (sg': fsig) : bool :=
  forallb (fun x => match class sg vars temps false (snd x) with
                    | At _ | Within _ =>
                        match nth_error (sig_params sg') (fst x), sig_out sg' with
                        | Some PIgnore, Some n => negb (Nat.eqb n (fst x))
                        | Some PIgnore, None => true
                        | _, _ => false end
                    | Echo _ | Mixed _ | Top => false
                    | _ => true end) (combine (seq 0 (length al)) al).

(** It releases nothing, or only what is not tracked, such as memory that this function allocated. *)

Definition releases_none (al: list expr) (sg': fsig) : bool :=
  forallb (fun x => match fst x with PDrop => cle (dropped (snd x)) Clean | _ => true end) (combine (sig_params sg') al).

Definition not_set (optid: option ident) (x: ident) : bool :=
  match optid with Some y => negb (Pos.eqb x y) | None => true end.

(** The bytes that are valid after [sg'] updated the variable. *)

Definition renewed_slots (a: expr) (al: list expr) (sg': fsig) : list (Z * Z) :=
  match sig_out sg', typeof a with
  | Some n, Tfunction targs _ _ =>
      match nth_error al n, nth_error targs n, vp with
      | Some (Etempvar x (Tpointer _ _)), Some (Tpointer ty _), Some y => if Pos.eqb x y then slots ce ty else nil
      | Some (Eaddrof q (Tpointer _ _)), Some (Tpointer ty _), Some y =>
          match Numbers.path ce q, out_type sg parms with
          | Some (Ederef (Etempvar x _) t, d, _), Some t' =>
              if Pos.eqb x y && proj_sumbool (type_eq t t') then map (fun i => (fst i + d, snd i + d)) (slots ce ty) else nil
          | _, _ => nil end
      | _, _, _ => nil end
  | _, _ => nil end.

(** Whether the callee leaves a fact as it is. *)

Definition stays (optid: option ident) (al: list expr) (sg': fsig) (c: fact) : bool :=
  let far (ok: ident -> bool) := match sig_out sg' with
    | None => true
    | Some n => match nth_error al n with
                | Some an => match class sg vars temps false an with Local y => ok y | _ => false end
                | None => false end end in
  match c with
  | Bare => far (fun _ => true)
  | Split x => far (fun y => negb (Pos.eqb x y))
  | Emptied => calm al sg'
  | Lasts x | Ours x => not_set optid x
  | Distinct | Fresh _ => calm al sg'
  end.

(** The callee moved pointers from the variable for the result of this function to one of its own. *)

Definition splits (a: expr) (al: list expr) (sg': fsig) : list fact :=
  match moving sg', sig_out sg', typeof a with
  | true, Some n, Tfunction targs _ _ =>
      match nth_error al n, nth_error targs n, partner sg' targs with
      | Some (Eaddrof (Evar x _) (Tpointer _ _)), Some (Tpointer _ _), Some j =>
          match nth_error al j, nth_error targs j, out_type sg parms, vars x, vp with
          | Some (Etempvar y (Tpointer _ _)), Some (Tpointer ty _), Some ty', Some _, Some z =>
              if Pos.eqb y z && proj_sumbool (type_eq ty ty')
                 && match temps y with At k => is_out sg k | _ => false end then Split x :: nil else nil
          | _, _, _, _, _ => nil end
      | _, _, _ => nil end
  | _, _, _ => nil end.

(** The callee writes the variable for its result, and what it leaves there comes from none of its arguments: it clears a container,
  or fills one with new memory. [Bodies] proves that no tracked pointer is left there. *)

Definition refreshes (sg': fsig) : bool :=
  match sig_out sg', source (sig_result sg') with
  | Some _, None => forallb (fun m => negb (hands_over sg' m)) (sig_params sg') | _, _ => false end.

(** The bytes of the variable that this function updates that must hold valid pointers in the end. *)

Definition own_slots : list (Z * Z) :=
  match sig_out sg with
  | Some n => match nth_error parms n with Some (Tpointer ty _) => slots ce ty | _ => nil end
  | None => nil end.

(** After such a call, the variable for the result of this function holds no tracked pointer, so none twice. *)

Definition parts_again (a: expr) (al: list expr) (sg': fsig) : list fact :=
  if refreshes sg' && Nat.ltb 1 (length own_slots) && forallb (range_in (renewed_slots a al sg')) own_slots then Distinct :: nil else nil.

Definition fresh_again (a: expr) (al: list expr) (sg': fsig) : list fact :=
  if refreshes sg' then map Fresh (renewed_slots a al sg') else nil.

Definition notes_call (optid: option ident) (a: expr) (al: list expr) (l: list entry) (K: know) : list fact :=
  match l with (sg', _) :: nil => splits a al sg' ++ parts_again a al sg' ++ fresh_again a al sg' | _ => nil end
  ++ filter (fun c => forallb (fun x => stays optid al (fst x) c) l) (notes K).

(** All that the callee releases is what the variable [x] holds. *)

Definition drops_only (al: list expr) (sg': fsig) (x: ident) : bool :=
  match sig_out sg', vars x with None, Some _ => true | _, _ => false end
  && forallb (fun y => match fst y with
                       | PDrop => match snd y with Evar z ty => Pos.eqb x z && loads ty | _ => false end
                       | _ => true end) (combine (sig_params sg') al).

(** Then what the variable for the result holds is still valid. *)

Definition unharmed (al: list expr) (sg': fsig) (K: know) : bool :=
  whole_in K && existsb (fun c => match c with Split x => drops_only al sg' x | _ => false end) (notes K).

Definition lasting (l: list fact) : list ident := flat_map (fun c => match c with Lasts x => x :: nil | _ => nil end) l.

Definition and_valid (l: list ident) (K: know) : know := mk_know (rel K) (l ++ valid K) (sound K) (spared K) (notes K).

(** The bytes of the variable for the result that hold no tracked pointer. So nothing that is released changes what is known of them: after [old = b->data; b->data = t; free(old)],
  the variable does not hold what was released. *)

Definition untracked (l: list fact) : list (Z * Z) :=
  (if has l Bare then own_slots else nil) ++ flat_map (fun c => match c with Fresh i => i :: nil | _ => nil end) l.

Definition and_sound (l: list (Z * Z)) (K: know) : know := mk_know (rel K) (valid K) (l ++ sound K) (spared K) (notes K).

(** The callee gets no variable for its result, so it moves no pointers into that of this function. *)

Definition no_out (sg': fsig) : bool := match sig_out sg' with None => true | Some _ => false end.

Definition refreshed (a: expr) (al: list expr) (l: list entry) : list (Z * Z) :=
  match l with (sg', _) :: nil => if refreshes sg' then renewed_slots a al sg' else nil | _ => nil end.

Definition disjoint (i j: Z * Z) : bool := (snd i <=? fst j) || (snd j <=? fst i).

(** The callee releases one of the pointers in the variable for the result. *)

Definition released_slot (al: list expr) (sg': fsig) (K: know) : option (Z * Z) :=
  if has (notes K) Distinct && no_out sg' && calm al sg' then
    match filter (fun y => match fst y with PDrop => true | _ => false end) (combine (sig_params sg') al) with
    | (_, y) :: nil =>
        if cle (class sg vars temps false y) Any && loads (typeof y) then
          match y, field sg parms vars temps ce y with
          | Efield _ _ _, Some (i, _) => if range_in own_slots i then Some i else None
          | _, _ => None end
        else None
    | _ => None end
  else None.

(** Then the other pointers are still valid. *)

Definition others_left (al: list expr) (sg': fsig) (K: know) : list (Z * Z) :=
  match released_slot al sg' K with
  | Some i => filter (fun j => disjoint i j && range_in own_slots j) (if whole_in K then own_slots else sound K)
  | None => nil end.

(** The part of the variable for the result that the argument [an] points to, and where its pointers are. *)

Definition own_place (an: expr) (ty: type) : list (Z * Z) :=
  match an with
  | Etempvar x (Tpointer _ _) => match temps x with At k => if is_out sg k then slots ce ty else nil | _ => nil end
  | Eaddrof q (Tpointer _ _) =>
      match Numbers.path ce q, out_type sg parms with
      | Some (Ederef (Etempvar x _) t, d, _), Some t' =>
          match temps x with
          | At k => if is_out sg k && proj_sumbool (type_eq t t') then map (fun i => (fst i + d, snd i + d)) (slots ce ty) else nil
          | _ => nil end
      | _, _ => nil end
  | _ => nil end.

(** If the callee may release what a structure with several pointers holds, these are different pointers. *)

Definition apart_ok (K: know) (a: expr) (al: list expr) (sg': fsig) : bool :=
  match Cop.classify_fun (typeof a), sig_out sg' with
  | Cop.fun_case_f targs _ _, Some n =>
      negb (twofold ce sg' targs) ||
      match nth_error al n, nth_error targs n with
      | Some an, Some (Tpointer ty _) =>
          let c := class sg vars temps false an in
          cle c Any
          || match c with Local x => match vars x with Some c' => cle (flat c') Clean | None => false end | _ => false end
          || (has (notes K) Distinct && match own_place an ty with nil => false | l => forallb (range_in own_slots) l end)
      | _, _ => false end
  | _, _ => true end.

Definition after_call (optid: option ident) (a: expr) (al: list expr) (l: list entry) (K: know) : know :=
  let M := freed_all (rel K) al l in
  let N := notes_call optid a al l K in
  noted N (and_sound (untracked N) (and_valid (lasting N)
  (if forallb (fun x => releases_none al (fst x)) l then
    mk_know M (filter (not_set optid) (valid K)) ((if forallb (fun x => calm al (fst x)) l
         || (match sig_out sg with Some _ => true | None => false end && firm K && forallb (fun x => no_out (fst x)) l) then sound K else nil)
         ++ refreshed a al l)
      (match spared K with Some x => if not_set optid x then Some x else None | None => None end) nil
  else match l with
  | (sg', _) :: nil =>
      if either sg' then
        match optid with
        | Some x => mk_know M (x :: nil) nil (if whole_in K then Some x else None) nil
        | None => mk_know M nil nil None nil end
      else mk_know M nil (if renews sg' || refreshes sg' then renewed_slots a al sg'
                          else if unharmed al sg' K then own_slots else others_left al sg' K) None nil
  | _ => mk_know M nil nil None nil
  end))).

(** What is stored is certainly not a tracked pointer. *)

Definition tidy (l: list fact) (a1 a2: expr) : bool :=
  negb (copied (typeof a1)) && mine l false a2.

(** [a1] is the only field of the structure that can hold a pointer. *)

Definition empties (a1: expr) : bool :=
  match a1 with
  | Efield a i ty =>
      match class sg vars temps false a, typeof a, partner sg parms with
      | At j, Tstruct id at1, Some j' =>
          Nat.eqb j j' &&
          match nth_error parms j, ce!id with
          | Some (Tpointer ty' _), Some co =>
              proj_sumbool (type_eq (Tstruct id at1) ty') &&
              match field_offset ce i (co_members co) with
              | Errors.OK (d, Full) => (0 <=? d) && (d + sizeof ce ty <=? sizeof ce ty')
                                       && full ce ((d, d + sizeof ce ty) :: nil) ty'
              | _ => false end
          | _, _ => false end
      | _, _, _ => false end
  | _ => false
  end.

Definition fresh_store (a1: expr) (l: list fact) : list fact :=
  match field sg parms vars temps ce a1 with
  | Some (i, _) => if is_pointer (typeof a1) && negb (has l (Fresh i)) then Fresh i :: nil else nil
  | None => nil end.

Definition notes_assign (a1 a2: expr) (K: know) : list fact :=
  if tidy (notes K) a1 a2 then
    (if whole sg parms vars temps a1 then Bare :: nil else nil)
    ++ (if empties a1 then Emptied :: nil else nil)
    ++ fresh_store a1 (notes K)
    ++ match a1 with Evar x _ => match vars x with Some _ => Split x :: nil | None => nil end | _ => nil end
    ++ notes K
  else filter (fun c => match class sg vars temps true a1 with
                        | At _ | Within _ | Echo _ | Mixed _ | Top => match c with Lasts _ | Ours _ => true | _ => false end
                        | Local y => match c with Split x => negb (Pos.eqb x y) | _ => true end
                        | _ => true end) (notes K).

Definition after_assign (a1 a2: expr) (K: know) : know :=
  noted (notes_assign a1 a2 K)
  match class sg vars temps true a1 with
  | At _ | Within _ | Echo _ | Mixed _ | Top =>
      let good := negb (copied (typeof a1)) && (alive K false a2 || mine (notes K) false a2) in
      let bytes := match field sg parms vars temps ce a1 with
                   | Some (i, _) => if good then i :: sound K else filter (disjoint i) (sound K)
                   | None => if good then sound K else nil end in
      mk_know (rel K) (valid K) bytes (spared K) nil
  | _ => K
  end.

Definition notes_set (id: ident) (a: expr) (l: list fact) : list fact :=
  (if lasts l false a then Lasts id :: nil else nil)
  ++ (if mine l false a && negb (cle (temps id) Clean) then Ours id :: nil else nil)
  ++ filter (fun c => match c with Lasts x | Ours x => negb (Pos.eqb x id) | _ => true end) l.

Definition after_set (id: ident) (a: expr) (K: know) : know :=
  let old := filter (fun x => negb (Pos.eqb x id)) (valid K) in
  mk_know (rel K) (if alive K false a then id :: old else old) (sound K)
    (match spared K with
     | Some x => match Leaks.exact a with
                 | Some y => if Pos.eqb x y then Some id else if Pos.eqb x id then None else Some x
                 | None => if Pos.eqb x id then None else Some x end
     | None => None end) (notes_set id a (notes K)).

(** What the condition [a] says if it is [b]. *)

Definition after_test (b: bool) (a: expr) (K: know) : know :=
  match Leaks.null_if b a, spared K with
  | Some x, Some y => if Pos.eqb x y then noted (notes K) start else K
  | _, _ => K
  end.

(** Whether [own_slots] has every pointer in the variable. Otherwise nothing would be asked of the others. *)

Definition own_all : bool :=
  match sig_out sg with
  | Some n => match nth_error parms n with
      | Some (Tpointer ty _) => match Numbers.pointer_slots ce ty with
          | Some ds => forallb (fun d => existsb (fun i => (fst i <=? d) && (d + size_chunk Mptr <=? snd i)) own_slots) ds | None => false end
      | _ => false end
  | None => false end.

(** When the function returns, the variable that it updates must hold valid pointers. *)

Definition done (K: know) : bool :=
  (negb (renews sg) || whole_in K || own_all && forallb (range_in (sound K)) own_slots)
  && (negb (moving sg) || match partner sg parms with None => true | Some _ => has (notes K) Bare || has (notes K) Emptied end).

Definition ends_loop (I: know) (r1 r2: outcome) : option outcome :=
  if ole (nrm r2) I then Some (ends (omax (brk r1) (brk r2)) None None) else None.

(** What is known at the start of the second part of a loop. *)

Definition middle (r: outcome) : know :=
  match omax (nrm r) (cnt r) with Some m => m | None => start end.

Definition is_ours (c: fact) : bool := match c with Ours _ => true | _ => false end.
Definition is_fresh (c: fact) : bool := match c with Fresh _ | Ours _ => true | _ => false end.

(** If the loop does not keep them, what is known of the new pointers is given up first: that of the variables of this function, and then that of the fields. *)

Definition without (which: fact -> bool) (K: know) : know := noted (filter (fun c => negb (which c)) (notes K)) K.
Definition older : know -> know := without is_fresh.

Fixpoint flow (s: statement) (M: know) {struct s} : option outcome :=
  let on (b: bool) (r: outcome) := if b then Some r else None in
  match s with
  | Sskip => Some (ends (Some M) None None)
  | Sbreak => Some (ends None (Some M) None)
  | Scontinue => Some (ends None None (Some M))
  | Sreturn None => on (done M) (ends None None None)
  | Sreturn (Some a) => on (reads_ok M false a && done M) (ends None None None)
  | Sset id a => on (reads_ok M false a && may_set vp id) (ends (Some (after_set id a M)) None None)
  | Sassign a1 a2 =>
      on (reads_ok M true a1 && reads_ok M false a2 && allowed M true a1
          && (negb (copied (typeof a1)) || allowed M false a2))
         (ends (Some (after_assign a1 a2 M)) None None)
  | Scall optid a al =>
      match callees a with
      | Some l => on (forallb (reads_ok M false) (a :: al)
                      && forallb (fun x => given_ok M a al (fst x) && passes_ok al (fst x) && parts_ok M al (fst x) && apart_ok M a al (fst x)) l
                      && match optid with Some id => may_set vp id | None => true end)
                     (ends (Some (after_call optid a al l M)) None None)
      | None => None
      end
  | Ssequence s1 s2 =>
      match flow s1 M with
      | Some r1 =>
          match nrm r1 with
          | None => Some r1
          | Some M1 => match flow s2 M1 with
                       | Some r2 => Some (both (ends None (brk r1) (cnt r1)) r2)
                       | None => None end
          end
      | None => None
      end
  | Sifthenelse a s1 s2 =>
      if reads_ok M false a
      then match flow s1 (after_test true a M), flow s2 (after_test false a M) with
           | Some r1, Some r2 => Some (both r1 r2) | _, _ => None end
      else None
  | Sloop s1 s2 =>
      let try (I: know) :=
        if kle M I
        then match flow s1 I with
             | Some r1 => match flow s2 (middle r1) with
                          | Some r2 => ends_loop I r1 r2 | None => None end
             | None => None end
        else None in
      match try M with
      | Some r => Some r
      | None => match (if existsb is_ours (notes M) then try (without is_ours M) else None) with
      | Some r => Some r
      | None => match (if existsb is_fresh (notes M) then try (older M) else None) with
      | Some r => Some r
      | None => let M := older M in match try (mk_know InnerGone nil nil None (notes M)) with
      | Some r => Some r
      | None => match try (mk_know InnerGone nil own_slots None (notes M)) with
      | Some r => Some r
      | None => match try (mk_know Gone (valid M) (sound M) None (notes M)) with
      | Some r => Some r
      | None => match try (mk_know Gone nil own_slots None (notes M)) with
      | Some r => Some r
      | None => try (mk_know Gone nil nil None nil) end end end end end end
      end
  | Sswitch a sl =>
      if reads_ok M false a
      then match flow_entries sl false M with
           | Some r => Some (ends (omax (nrm r) (brk r)) None (cnt r)) | None => None end
      else None
  | _ => None
  end
(* like a sequence *)
with flow_cases (sl: labeled_statements) (M: know) {struct sl} : option outcome :=
  match sl with
  | LSnil => Some (ends (Some M) None None)
  | LScons _ s sl =>
      match flow s M with
      | Some r1 =>
          match nrm r1 with
          | None => Some r1
          | Some M1 => match flow_cases sl M1 with
                       | Some r2 => Some (both (ends None (brk r1) (cnt r1)) r2)
                       | None => None end
          end
      | None => None
      end
  end
(* from each case on, and from the end if there is no [default] *)
with flow_entries (sl: labeled_statements) (dflt: bool) (M: know) {struct sl} : option outcome :=
  match sl with
  | LSnil => Some (ends (if dflt then None else Some M) None None)
  | LScons o s sl =>
      match match flow s M with
            | Some r1 =>
                match nrm r1 with
                | None => Some r1
                | Some M1 => match flow_cases sl M1 with
                             | Some r2 => Some (both (ends None (brk r1) (cnt r1)) r2)
                             | None => None end
                end
            | None => None
            end, flow_entries sl (match o with None => true | Some _ => dflt end) M with
      | Some a, Some b => Some (both a b)
      | _, _ => None end
  end.

Lemma flow_switch: forall a sl M, flow (Sswitch a sl) M =
  if reads_ok M false a
  then match flow_entries sl false M with
       | Some r => Some (ends (omax (nrm r) (brk r)) None (cnt r)) | None => None end
  else None.
Proof using. reflexivity. Qed.

Lemma flow_cases_is: forall sl M, flow_cases sl M = flow (seq_of_labeled_statement sl) M.
Proof using.
  induction sl; simpl; intros; auto. destruct (flow s M) as [r | ]; auto. destruct (nrm r); auto. rewrite IHsl. auto.
Qed.

Lemma flow_entries_ok: forall sl M r, flow_entries sl false M = Some r -> forall z,
  exists r1, flow (seq_of_labeled_statement (select_switch z sl)) M = Some r1 /\ part_of both r1 r.
Proof using.
  intros sl M r E z.
  apply (chosen_entry _ (fun sl => flow (seq_of_labeled_statement sl) M) (fun d sl => flow_entries sl d M) both); auto.
  intros. simpl. destruct (flow s M) as [r1 | ]; auto. destruct (nrm r1); auto. rewrite flow_cases_is. auto.
Qed.

(** What is known when the body starts: the parameters hold the arguments. *)

Definition first_notes (params: list (ident * type)) : list fact :=
  flat_map (fun x => if untaken (fst x) then Lasts (fst (snd x)) :: nil else nil) (combine (seq 0 (length params)) params)
  ++ (if twofold ce sg parms then Distinct :: nil else nil).

Definition first_know (params: list (ident * type)) : know := noted (first_notes params) start.

End FLOW.

Lemma done_down: forall sg parms ce K K', kle K K' = true -> done sg parms ce K' = true -> done sg parms ce K = true.
Proof.
  unfold done; intros * L D. rewrite andb_true_iff in D. destruct D as [D D2]. apply andb_true_iff. split.
  2: { rewrite orb_true_iff in *. destruct D2 as [D2 | D2]; auto. right. destruct (partner _ _); auto.
       rewrite !orb_true_iff, !has_true in *. destruct D2; eauto using kle_notes. }
  clear D2. rewrite !orb_true_iff in *. apply kle_cases in L.
  destruct D as [[D | D] | D]; auto.
- destruct L as [L | (N & L & _)]; [unfold whole_in; rewrite L; auto | ].
  unfold whole_in in D. destruct (rel K'); try discriminate. destruct (rel K); try discriminate. congruence.
- destruct L as [L | (_ & _ & _ & L & _)]; [unfold whole_in; rewrite L; auto | ].
  right. rewrite andb_true_iff in *. destruct D as [D0 D]. split; [exact D0 | ]. rewrite forallb_forall in *. intros i I. apply range_in_true, L, range_in_true, D, I.
Qed.
