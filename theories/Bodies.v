(** * Trusted functions with a body

  [Escape] assumes that primitives are [honest]: they keep no copy of a tracked pointer,
  hand one back only where their signature says, and release only what it says. This file has a second checker, much
  simpler than the first, that proves this for primitives whose body is known.

  Every temporary has a class, for the whole body: which pointers it may hold. So has the
  contents of every local variable. There is nothing to infer for loops. A call through a
  pointer must be right for every function of the program that has the pointer's type. *)

From Stdlib Require Import Program.Equality Classical.
From compcert Require Import Coqlib Maps AST Integers Values Memory Memdata Globalenvs Events.
From compcert Require Import Smallstep Ctypes Cop Clight.
From Verown Require Import Ownership ClightMonitor Simulation Invariant Contract Checker
  Numbers Provenance Frames Escape Primitives Runs.

(** ** Classes *)

(** What is known of a pointer. Tracked blocks, and variables that may point to them, are
  those of the caller. *)

Inductive cls : Type :=
  | Clean               (**r not to a tracked block *)
  | Source              (**r to a tracked block only if the result may come from it *)
  | Inner               (**r to a tracked block only if a [PDrop] argument points to a
                             variable that holds it *)
  | Drop                (**r to a tracked block only if the signature lets it be released *)
  | Lent                (**r to a tracked block only if it was given to be used *)
  | Any                 (**r perhaps to a tracked block *)
  | At (j: nat)         (**r equal to argument [j], which may point to a caller's variable *)
  | Within (j: nat)     (**r into the block of argument [j] *)
  | Local (x: ident)    (**r into the local variable [x] *)
  | Top.                (**r nothing *)

Definition cle (a b: cls) : bool :=
  match a, b with
  | _, Top => true
  | (Clean | Source | Inner | Drop | Lent | Any), Any => true
  | (Clean | Inner | Drop | Lent), Lent => true
  | (Clean | Inner | Drop), Drop => true
  | (Clean | Inner), Inner => true
  | (Clean | Source), Source => true
  | Clean, Clean => true
  | (At i | Within i), Within j => Nat.eqb i j
  | At i, At j => Nat.eqb i j
  | Local x, Local y => Pos.eqb x y
  | _, _ => false
  end.

(** The class after arithmetic. *)

Definition blur (c: cls) : cls := match c with At j => Within j | _ => c end.

Definition join (a b: cls) : cls :=
  match filter (fun c => cle a c && cle b c) (a :: b :: blur a :: Lent :: Any :: nil) with
  | c :: _ => c
  | nil => Top
  end.

Definition flat (c: cls) : cls :=
  match c with Clean | Source | Inner | Drop | Lent | Any => c | _ => Any end.

(** ** The check *)

(** A function of the table: its signature, and whether it is a _helper_. Only bodies checked
  here may call a helper, and they never pass it a pointer to a variable that may hold
  tracked pointers. *)

Definition entry : Type := fsig * bool.

(** What is known of the local variables: the class of what each one holds, and the
  part of a variable that an l-value stands for, as in [Numbers]. *)

Record locals : Type := mk_locals {
  held_class :> ident -> option cls;
  not_struct : ident -> bool;
  part : expr -> option (expr * Z * bool);
  no_pointers : type -> bool           (**r a type of which all bytes are numbers *)
}.

(** The variable is one of the function itself, or argument [j] points to it. *)

Definition root_known (parms: list type) (temps: ident -> cls) (r: expr) : bool :=
  is_struct (typeof r) &&
  match r with
  | Evar _ _ => true
  | Ederef (Etempvar x _) ty =>
      match temps x with
      | At j => match nth_error parms j with
                | Some (Tpointer ty' _) => proj_sumbool (type_eq ty ty') | _ => false end
      | _ => false end
  | _ => false
  end.

Definition find_part (ce: composite_env) (parms: list type) (temps: ident -> cls) (a: expr)
    : option (expr * Z * bool) :=
  match path ce a with
  | Some (r, d, ex) => if root_known parms temps r then Some (r, d, ex) else None
  | None => None
  end.

Section CHECK.

Variable sg: fsig.
Variable helper: bool.
Variable parms: list type.
Variable vars: locals.                 (**r the contents of local variables *)
Variable temps: ident -> cls.
Variable callees: expr -> option (list entry).

Definition is_out (j: nat) : bool :=
  match sig_out sg with Some n => Nat.eqb n j | None => false end.

Definition is_source (j: nat) : bool := comes_from sg j.

(** If the result has a variable of its own, and may come from an argument, another argument could
  point to that variable too. So nothing is known then. *)

Definition apart : bool :=
  match sig_out sg, source (sig_result sg) with
  | Some _, Some _ => false
  | _, _ => negb (renews sg) end.

(** A helper gets no pointers to variables, except to the one for its result. *)

Definition plain (j: nat) : bool := helper && negb (is_out j).

Definition is_drop (j: nat) : bool :=
  match nth_error (sig_params sg) j with Some PDrop => apart | _ => false end.

Definition is_lent (j: nat) : bool :=
  match nth_error (sig_params sg) j with
  | Some (PBorrow | PMove | PDrop) => apart | _ => false end.

(** The class of the tracked pointers that argument [j] gives access to. *)

Definition given (j: nat) : cls :=
  if is_source j then Source else if is_drop j then Inner else if is_lent j then Lent else Any.

(** The same, if [j] could be the pointer itself. *)

Definition passed (j: nat) : cls :=
  if is_source j then Source else if is_lent j then Lent else Any.

(** The class of what is read through a pointer. *)

Definition contents (c: cls) : cls :=
  match c with
  | Local x => match vars x with Some c => flat c | None => Any end
  | At j | Within j => given j
  | Top => Any
  | _ => Clean
  end.

(** The class of an l-value of class [l], or of its contents. Numbers of 32 bits, or fewer, are
  not pointers. *)

Definition got (lv: bool) (ty: type) (l: cls) : cls :=
  if lv || negb (loads ty) then l else if may_point ty then contents l else Clean.

(** A 64-bit integer field of a variable is not a pointer either. *)

Definition number_load (a: expr) : bool :=
  is_long (typeof a) && match part vars a with Some (_, _, true) => true | _ => false end.

Fixpoint class (lv: bool) (a: expr) : cls :=
  match a with
  | Etempvar id _ => temps id
  | Evar x ty =>
      got lv ty (match vars x with Some _ => Local x | None => Clean end)
  | Ederef a ty => got lv ty (class false a)
  | Efield a' _ ty => if negb lv && number_load a then Clean else got lv ty (blur (class false a'))
  | Eaddrof a _ => class true a
  | Ecast a _ => class false a
  | Ebinop op a b _ =>
      summed op (typeof a) (typeof b) (blur (class false a)) (blur (class false b)) Clean
  | _ => Clean
  end.

(** [a] is an argument that refers to a structure of the type [ty], or part of a known variable. *)

Definition given_struct (ty: type) (a: expr) : bool :=
  match class false a with
  | At j => match nth_error parms j with Some t => alike ty (pointee t) | None => false end
  | _ => false end.

Definition known_struct (ty: type) (a: expr) : bool :=
  match part vars a with Some (_, _, true) => alike ty (typeof a) | _ => false end.

(** The class of what [a1 = a2] stores. A structure without pointers brings none, if it comes from a variable. *)

Definition stored (ty: type) (a2: expr) : cls :=
  if copied ty then
    if no_pointers vars ty && (known_struct ty a2 || given_struct ty a2) then Clean else contents (class false a2)
  else class false a2.

Definition store_ok (l c: cls) : bool :=
  match l with
  | Local x => match vars x with Some d => cle c (flat d) | None => false end
  | At j | Within j => cle c Clean || (is_out j && cle c Source)
  | _ => cle c Clean
  end.

(** No tracked pointer is stored in such a field, *)

Definition spares (a1 a2: expr) : bool :=
  cle (stored (typeof a1) a2) Clean ||
  match part vars a1 with
  | Some (_, _, false) => true
  | Some (_, _, true) =>
      if copied (typeof a1)
      then known_struct (typeof a1) a2 || given_struct (typeof a1) a2
      else is_pointer (typeof a1) || is_small (typeof a1)
  | None =>
      match class true a1 with
      | Local x => not_struct vars x
      | At j | Within j =>
          match nth_error parms j with Some (Tpointer ty _) => negb (is_struct ty) | _ => false end
      | _ => false end
  end.

(** and functions that are called can rely on that too. *)

Definition number_ok (ty: type) (a: expr) : bool :=
  match ty with
  | Tlong _ _ => cle (class false a) Clean
  | Tpointer (Tstruct _ _ as t) _ =>
      cle (class false a) Any || given_struct t a
      || match a with Eaddrof p _ => known_struct t p | _ => false end
  | Tstruct _ _ => cle (class false a) Any || given_struct ty a || known_struct ty a
  | _ => true
  end.

Definition numbers_ok (a: expr) (al: list expr) : bool :=
  match classify_fun (typeof a) with
  | fun_case_f targs _ _ => forallb (fun x => number_ok (fst x) (snd x)) (combine targs al)
  | _ => false
  end.

(** Pointers that a call can reach through an argument of class [c]. *)

Definition through (c: cls) : cls :=
  match c with
  | Clean => Clean
  | Source => Source
  | Inner => Inner
  | Drop => Drop
  | Lent => Lent
  | Local x => match vars x with Some c => flat c | None => Any end
  | At j | Within j => passed j
  | _ => Any
  end.

Definition from_source (sg': fsig) (al: list expr) : cls :=
  match source (sig_result sg') with
  | None => if renews sg' then
      fold_right (fun x c => match fst x with PDrop => join (through (class false (snd x))) c | _ => c end)
        Clean (combine (sig_params sg') al)
      else Clean
  | Some j => match nth_error al j with Some a => through (class false a) | None => Clean end
  end.

(** The result may be written to a local variable, or to the variable of this function's own result.
  The variable has the type that the callee expects. *)

Definition to_local (targs: list type) (n: nat) (an: expr) (c: cls) : bool :=
  match an with
  | Eaddrof (Evar x ty) _ =>
      match vars x, nth_error targs n with
      | Some d, Some (Tpointer ty' _) => proj_sumbool (type_eq ty ty') && cle c (flat d)
      | _, _ => false end
  | _ => false end.

Definition to_own (targs: list type) (n: nat) (an: expr) (c: cls) : bool :=
  match class false an with
  | At k =>
      match nth_error targs n, nth_error parms k with
      | Some (Tpointer ty _), Some (Tpointer ty' _) => proj_sumbool (type_eq ty ty')
      | _, _ => false end
      && is_out k && cle c Source
  | _ => false end.

Definition call_ok (optid: option ident) (a: expr) (al: list expr) (sg': fsig) : bool :=
  match sig_out sg' with
  | None =>
      match optid with Some id => cle (from_source sg' al) (temps id) | None => true end
  | Some n =>
      match nth_error al n, typeof a with
      | Some an, Tfunction targs _ _ =>
          to_local targs n an (from_source sg' al) || to_own targs n an (from_source sg' al)
      | _, _ => false
      end
      && match source (sig_result sg') with
         | Some j => match nth_error al j with
                     | Some a => cle (class false a) Any | None => true end
         | None => true
         end
      && match optid with Some id => cle Clean (temps id) | None => true end
  end.

(** What the callee may release, this function may release. *)

Definition releases_ok (al: list expr) (sg': fsig) : bool :=
  forallb (fun x => match fst x with
                    | PDrop => match class false (snd x) with
                               | At j | Within j => is_drop j || (renews sg && is_source j)
                               | c => cle (through c) Drop || (renews sg && cle (through c) Source) end
                    | _ => true end) (combine (sig_params sg') al).

Definition args_ok (al: list expr) (x: entry) : bool :=
  negb (snd x) || forallb (fun y => match sig_out (fst x) with Some n => Nat.eqb n (fst y) | None => false end
                                    || cle (class false (snd y)) Any) (combine (seq O (length al)) al).

Fixpoint body_ok (s: statement) : bool :=
  match s with
  | Sskip | Sbreak | Scontinue | Sreturn None => true
  | Sassign a1 a2 => store_ok (class true a1) (stored (typeof a1) a2) && spares a1 a2
  | Sset id a => cle (class false a) (temps id)
  | Scall optid a al =>
      numbers_ok a al &&
      match callees a with Some l => forallb (fun x => call_ok optid a al (fst x) && args_ok al x
                                         && releases_ok al (fst x)) l | None => false end
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => body_ok s1 && body_ok s2
  | Sreturn (Some a) =>
      cle (class false a) (match sig_out sg with None => Source | Some _ => Clean end)
  | _ => false
  end.

(** The variable that the result is written to must be written completely before the function returns:
  otherwise it could keep an old pointer. It is written as a whole or field by field, so what is
  followed is which of its bytes have been written: all of them, or at least those in some ranges.

  [vp] is the parameter that points to that variable, if the body never assigns it. Where a test
  shows that it is null, there is no such variable, and nothing remains to be written. *)

Inductive written_part : Type :=
  | All
  | Part (l: list (Z * Z)).

Definition covers (x: Z) (i: Z * Z) : bool := (fst i <=? x) && (x <? snd i).
Definition within (l: list (Z * Z)) (i: Z * Z) : bool :=
  existsb (fun j => (fst j <=? fst i) && (snd i <=? snd j)) l.

(** What is written on both of two paths. *)

Definition meet (a b: written_part) : written_part :=
  match a, b with
  | All, _ => b
  | _, All => a
  | Part l1, Part l2 =>
      Part (filter (within l2) l1 ++ filter (fun i => within l1 i && negb (within (filter (within l2) l1) i)) l2)
  end.

(** The first byte from [x] on that is in none of the ranges. *)

Fixpoint reach (n: nat) (l: list (Z * Z)) (x: Z) : Z :=
  match n with
  | O => x
  | S n => match find (covers x) l with Some i => reach n l (snd i) | None => x end
  end.

Section WRITTEN.

Variable ce: composite_env.
Variable vp: option ident.

Definition base (w: written_part) : written_part := match w with All => All | Part _ => Part nil end.

Definition whole (a1: expr) : bool :=
  match a1 with
  | Ederef a ty =>
      match class false a with
      | At n => is_out n && match nth_error parms n with
                            | Some (Tpointer ty' _) => proj_sumbool (type_eq ty ty')
                            | _ => false end
      | _ => false
      end
  | _ => false
  end.

(** The bytes of a field of the variable, and whether the ranges cover all of the variable. *)

Definition field (a1: expr) : option ((Z * Z) * type) :=
  match a1 with
  | Efield a i ty =>
      match class false a, typeof a with
      | At n, Tstruct id _ =>
          match is_out n, nth_error parms n, ce!id with
          | true, Some (Tpointer ty' _), Some co =>
              if type_eq (typeof a) ty' then
                match field_offset ce i (co_members co) with
                | Errors.OK (d, Full) =>
                    let o := Ptrofs.unsigned (Ptrofs.add Ptrofs.zero (Ptrofs.repr d)) in
                    Some ((o, o + sizeof ce ty), ty')
                | _ => None end
              else None
          | _, _, _ => None end
      | _, _ => None end
  | _ => None
  end.

Definition full (l: list (Z * Z)) (ty: type) : bool := sizeof ce ty <=? reach (S (length l)) l 0.

Definition add_store (a1: expr) (w: written_part) : written_part :=
  match w with
  | All => All
  | Part l => if whole a1 then All else
      match field a1 with
      | Some (i, ty) => if full (i :: l) ty then All else Part (i :: l)
      | None => w end
  end.

(** What [a] is as a condition, if [vp] is not null. *)

Fixpoint tested (a: expr) : option bool :=
  match a with
  | Etempvar x _ => match vp with Some y => if Pos.eqb x y then Some true else None | None => None end
  | Eunop Cop.Onotbool a _ => option_map negb (tested a)
  | _ => None
  end.

Definition may_set (id: ident) : bool :=
  match vp with Some y => negb (Pos.eqb id y) | None => true end.

(** What is written after [s], if [w] was before. A called function could write to the variable too,
  so parts do not count after a call. In a loop each iteration starts with what was written before
  the loop. *)

Fixpoint writes (s: statement) (w: written_part) : option written_part :=
  match s with
  | Sskip => Some w
  | Sset id _ => if may_set id then Some w else None
  | Sassign a1 _ => Some (add_store a1 w)
  | Scall optid _ _ => if match optid with Some id => may_set id | None => true end then Some (base w) else None
  | Ssequence s1 s2 => match writes s1 w with Some w1 => writes s2 w1 | None => None end
  | Sifthenelse a s1 s2 =>
      match writes s1 (match tested a with Some false => All | _ => w end),
            writes s2 (match tested a with Some true => All | _ => w end) with
      | Some w1, Some w2 => Some (meet w1 w2)
      | _, _ => None end
  | Sloop s1 s2 =>
      match writes s1 (base w), writes s2 (base w) with Some _, Some _ => Some (base w) | _, _ => None end
  | Sbreak | Scontinue => Some All
  | Sreturn _ => match w with All => Some All | _ => None end
  | _ => None
  end.

Definition writes_all (s: statement) : bool :=
  match writes s (match sig_out sg with Some _ => if renews sg then All else Part nil | None => All end) with Some All => true | _ => false end.

Lemma add_all: forall a, add_store a All = All.
Proof using. reflexivity. Qed.

Lemma writes_from_all: forall s w, writes s All = Some w -> w = All.
Proof using.
  induction s; simpl; intros w W; try discriminate; try (inv W; auto; fail).
- destruct (may_set i); inv W; auto.
- destruct o as [i | ]; [destruct (may_set i) | ]; inv W; auto.
- destruct (writes s1 All) as [w1 | ]; [ | discriminate]. rewrite (IHs1 _ eq_refl) in W. auto.
- replace (match tested e with Some false => All | _ => All end) with All in W by (destruct (tested e) as [[] | ]; auto).
  replace (match tested e with Some true => All | _ => All end) with All in W by (destruct (tested e) as [[] | ]; auto).
  destruct (writes s1 All) as [w1 | ]; [ | discriminate]. destruct (writes s2 All) as [w2 | ]; [ | discriminate].
  rewrite (IHs1 _ eq_refl), (IHs2 _ eq_refl) in W. inv W. auto.
- destruct (writes s1 All); [ | discriminate]. destruct (writes s2 All); inv W. auto.
Qed.

End WRITTEN.

(** Parameters start as arguments. The one that the result comes from is not the address
  of a variable if the result has a variable of its own. *)

Definition param_ok (j: nat) (id: ident) (ty: type) : bool :=
  negb (may_point ty) || (is_long ty && cle Clean (temps id)) || cle (At j) (temps id)
  || (is_source j && (plain j || match sig_out sg, source (sig_result sg) with Some _, Some _ => true | _, _ => false end)
      && cle Source (temps id))
  || (is_drop j && plain j && cle Drop (temps id))
  || (is_lent j && plain j && cle Lent (temps id))
  || (plain j && cle Any (temps id)).

Fixpoint params_checked (j: nat) (l: list (ident * type)) : bool :=
  match l with
  | nil => true
  | (id, ty) :: l => param_ok j id ty && params_checked (S j) l
  end.

End CHECK.

(** ** What the classes mean *)

Section CLASSES.

Variables (ge: genv) (T P: block -> Prop).
Variables (sg: fsig) (vargs: list val) (m0: mem).
Variable vars: locals.
Variable temps: ident -> cls.
Variable e: env.

Definition own_var (b: block) : Prop := exists x ty, e!x = Some (b, ty).
Definition may_return (b: block) : Prop := in_source P sg vargs m0 b.
Definition may_drop (b: block) : Prop := droppable P sg vargs m0 b.
Definition was_lent (b: block) : Prop := lent P sg vargs m0 b.
Definition inner (b: block) : Prop :=
  exists j b1 o, nth_error (sig_params sg) j = Some PDrop /\ nth_error vargs j = Some (Vptr b1 o)
    /\ P b1 /\ ptr_in m0 b1 b.

Lemma inner_drop: forall b, inner b -> may_drop b.
Proof. intros b (j & b1 & o & A & B & C). exists j, b1, o. auto. Qed.

Lemma drop_lent: forall b, may_drop b -> was_lent b.
Proof. intros b (j & b1 & o & A & B & C). exists j, PDrop, b1, o. split; auto. split; auto. discriminate. Qed.

Definition allows (c: cls) (b: block) : Prop :=
  match c with Clean => ~ T b | Source => T b -> may_return b
  | Inner => T b -> inner b
  | Drop => T b -> may_drop b
  | Lent => T b -> was_lent b
  | _ => True end.

Definition fits (c: cls) (b: block) (o: ptrofs) : Prop :=
  match c with
  | Clean | Source | Inner | Drop | Lent | Any => ~ P b /\ ~ own_var b /\ allows c b
  | At j => nth_error vargs j = Some (Vptr b o)
  | Within j => exists o', nth_error vargs j = Some (Vptr b o')
  | Local x => exists ty, e!x = Some (b, ty)
  | Top => True
  end.

Lemma cle_fits: forall a c b o, cle a c = true -> fits a b o -> fits c b o.
Proof using. clear vars temps.
  intros a c b o LE F. pose proof (inner_drop b). pose proof (drop_lent b).
  destruct a, c; simpl in LE; try discriminate; simpl in *; auto; try tauto;
  try (apply Nat.eqb_eq in LE; subst; eauto; fail);
  try (apply Pos.eqb_eq in LE; subst; eauto; fail).
Qed.

Lemma cle_allows: forall a c b, cle a (flat c) = true -> allows a b -> allows (flat c) b.
Proof.
  intros a c b LE A. pose proof (inner_drop b). pose proof (drop_lent b).
  destruct a, c; simpl in *; try discriminate; tauto.
Qed.

Lemma le_allows: forall a c b, cle a c = true -> allows a b -> allows c b.
Proof.
  intros a c b LE A. pose proof (inner_drop b). pose proof (drop_lent b).
  destruct a, c; simpl in *; try discriminate; auto; tauto.
Qed.

Lemma join_allows: forall a c b, allows a b \/ allows c b -> allows (join a c) b.
Proof.
  intros a c b F. unfold join.
  destruct (filter _ _) as [ | x l] eqn:X; [exact I | ].
  assert (Y: In x (x :: l)) by (left; auto). rewrite <- X in Y. apply filter_In in Y.
  destruct Y as [_ Y]. apply andb_true_iff in Y. destruct Y as [Y1 Y2].
  destruct F as [F | F]; [exact (le_allows _ _ _ Y1 F) | exact (le_allows _ _ _ Y2 F)].
Qed.

Lemma blur_fits: forall c b o o', fits c b o -> fits (blur c) b o'.
Proof. destruct c; simpl; eauto. Qed.

Lemma join_fits: forall a c b o, fits a b o \/ fits c b o -> fits (join a c) b o.
Proof.
  intros a c b o F. unfold join.
  destruct (filter _ _) as [ | x l] eqn:X; [exact I | ].
  assert (Y: In x (x :: l)) by (left; auto). rewrite <- X in Y. apply filter_In in Y.
  destruct Y as [_ Y]. apply andb_true_iff in Y. destruct Y as [Y1 Y2].
  destruct F as [F | F]; [exact (cle_fits _ _ _ _ Y1 F) | exact (cle_fits _ _ _ _ Y2 F)].
Qed.

(** *** What holds while the body runs *)

Hypothesis VARS: forall x, e!x = None <-> vars x = None.

(** The numbers in the caller's variables, and in those of the function. *)

Variable Nu: block -> Z -> Prop.

Definition numbers_here (b: block) (x: Z) : Prop :=
  Nu b x \/ exists y ty, e!y = Some (b, ty) /\ numeric ge ty x.

Record memory_ok (m: mem) : Prop := {
  mo_valid: forall b, Mem.valid_block m0 b -> Mem.valid_block m b;
  mo_perm: forall b x q, Mem.valid_block m0 b -> Mem.perm m b x Max q -> Mem.perm m0 b x Max q;
  mo_points: forall b' b, ptr_in m b' b -> Mem.valid_block m b /\ ~ P b /\ ~ own_var b;
  mo_outside: forall b' b, ptr_in m b' b -> T b -> ~ own_var b' ->
    ptr_in m0 b' b \/ (target sg vargs b' /\ may_return b);
  mo_vars: forall x b ty c, e!x = Some (b, ty) -> vars x = Some c ->
    Mem.valid_block m b /\ (forall o, Mem.perm m b o Max Nonempty -> 0 <= o < sizeof ge ty)
    /\ forall b1, ptr_in m b b1 -> allows (flat c) b1;
  mo_frees: forall b x k q, T b -> ~ may_drop b -> Mem.perm m0 b x k q -> Mem.perm m b x k q;
  mo_numbers: numbers_clean T numbers_here m
}.

Definition temps_ok (m: mem) (le: temp_env) : Prop := forall id b o,
  le!id = Some (Vptr b o) -> Mem.valid_block m b /\ fits (temps id) b o.

(** The variable for the result holds only what it should. *)

Definition written_ok (m: mem) : Prop := forall b' b,
  target sg vargs b' -> ptr_in m b' b -> T b -> may_return b.

Definition written_in (w: written_part) (m: mem) : Prop :=
  match w with
  | All => written_ok m
  | Part l => forall b' b x, target sg vargs b' -> existsb (covers x) l = true -> ptr_at m b' b x ->
      T b -> may_return b
  end.

Lemma written_ok_in: forall w m, written_ok m -> written_in w m.
Proof.
  intros [ | l] m WO; auto. intros b' b x TG _ I TB. eapply WO; eauto. apply ptr_in_at; eauto.
Qed.

Lemma within_covers: forall l i x, within l i = true -> covers x i = true -> existsb (covers x) l = true.
Proof.
  unfold within, covers. intros l i x W C. apply existsb_exists in W. destruct W as (j & I & J).
  apply existsb_exists. exists j. split; auto.
  rewrite andb_true_iff, !Z.leb_le in J. rewrite andb_true_iff, Z.leb_le, Z.ltb_lt in *. lia.
Qed.

Lemma written_meet: forall w1 w2 m, written_in w1 m \/ written_in w2 m -> written_in (meet w1 w2) m.
Proof.
  intros [ | l1] [ | l2] m [WO | WO]; simpl; auto;
  try (apply (written_ok_in (Part _)); exact WO);
  intros b' b x TG C; revert TG; apply existsb_exists in C; destruct C as (i & I & C);
  apply in_app_or in I; destruct I as [I | I]; apply filter_In in I; destruct I as [I J];
  try (apply andb_true_iff in J; destruct J as [J _]); intros TG; apply (WO b' b x TG);
  first [eapply within_covers; eauto; fail | apply existsb_exists; exists i; split; auto].
Qed.

Lemma written_base: forall w m, written_in w m -> written_in (base w) m.
Proof. intros [ | l] m WO; auto. intros b' b x _ C. discriminate. Qed.

Lemma reach_covers: forall n l x y, x <= y < reach n l x -> existsb (covers y) l = true.
Proof.
  induction n; simpl; intros l x y R; [lia | ].
  destruct (find _ _) as [i | ] eqn:F; [ | lia]. apply find_some in F. destruct F as [I C].
  destruct (Z_lt_dec y (snd i)); [ | eapply IHn; split; [ | apply R]; lia].
  apply existsb_exists. exists i. split; auto. unfold covers in *.
  rewrite andb_true_iff, Z.leb_le, Z.ltb_lt in *. lia.
Qed.

Variable fd: fundef.
Hypothesis WC: well_called ge T P Nu fd sg vargs m0.
Hypothesis FRESH: forall b, own_var b -> ~ Mem.valid_block m0 b.

Hypothesis APART: forall x y b tx ty, e!x = Some (b, tx) -> e!y = Some (b, ty) -> x = y.

(** [part] is right. *)

Definition part_right : Prop :=
  (forall ty x, no_pointers vars ty = true -> 0 <= x < sizeof ge ty -> number ge ty x)
  /\ forall a r d ex, part vars a = Some (r, d, ex) ->
  path ge a = Some (r, d, ex) /\ is_struct (typeof r) = true
  /\ ((exists x ty, r = Evar x ty) \/ exists x ty' ty j targs tres cc att,
        r = Ederef (Etempvar x ty') ty /\ temps x = At j
        /\ type_of_fundef fd = Tfunction targs tres cc /\ nth_error targs j = Some (Tpointer ty att)).

Hypothesis PARTS: part_right.
Hypothesis SIMPLE: forall x b ty, not_struct vars x = true -> e!x = Some (b, ty) -> is_struct ty = false.

Variable f: function.
Hypothesis BODY: type_of_fundef fd = type_of_function f.
Notation parms := (type_of_params (fn_params f)).

Lemma target_private: forall b, target sg vargs b -> P b.
Proof.
  intros b (n & o & S & N). destruct (co_target _ _ _ _ _ _ _ _ WC _ S)
    as [Q | (b1 & targs & tres & cc & ty & a & N1 & P1 & _)]; [exfalso; eapply Q; eauto | congruence].
Qed.

Lemma arg_outside: forall j b o, nth_error vargs j = Some (Vptr b o) -> ~ own_var b.
Proof. intros j b o N V. eapply FRESH; eauto. eapply co_args; eauto. Qed.

Lemma apart_true: forall b1 b, apart sg = true -> target sg vargs b1 -> may_return b -> False.
Proof using.
  unfold apart; intros b1 b A (n & o & X & _) (j & b2 & o2 & Y & _). rewrite X in A.
  apply comes_from_cases in Y. destruct Y as [Y | (Y & RN & _)]; rewrite Y in A; [ | rewrite RN in A]; discriminate.
Qed.

Lemma is_drop_true: forall j, is_drop sg j = true ->
  nth_error (sig_params sg) j = Some PDrop /\ apart sg = true.
Proof using.
  unfold is_drop; intros j D. destruct (nth_error _ j) as [[] | ]; try discriminate. auto.
Qed.

Lemma is_lent_true: forall j, is_lent sg j = true ->
  (exists md, nth_error (sig_params sg) j = Some md /\ md <> PIgnore) /\ apart sg = true.
Proof using.
  unfold is_lent; intros j D. destruct (nth_error _ j) as [[] | ]; try discriminate;
  (split; auto; eexists; split; [reflexivity | discriminate]).
Qed.

(** What is read through a pointer. *)

Lemma contents_ok: forall m c b o b1, memory_ok m -> fits c b o -> ptr_in m b b1 ->
  Mem.valid_block m b1 /\ forall o1, fits (contents sg vars c) b1 o1.
Proof.
  intros m c b o b1 MO F I. destruct (mo_points _ MO _ _ I) as (V & NP & NL). split; auto.
  assert (Y: forall d, allows (flat d) b1 -> forall o1, fits (flat d) b1 o1)
    by (intros d A o1; destruct d; simpl in *; auto).
  assert (OUT: ~ P b -> ~ own_var b -> ~ T b1).
  { intros N1 N2 TB. destruct (mo_outside _ MO _ _ I TB N2) as [O | [TG _]].
    - destruct (co_memory _ _ _ _ _ _ _ _ WC _ _ O) as (_ & _ & Z). auto.
    - apply target_private in TG. auto. }
  assert (ARG: forall j o', nth_error vargs j = Some (Vptr b o') -> forall o1, fits (given sg j) b1 o1).
  { intros j o' N o1.
    assert (Z: T b1 -> (ptr_in m0 b b1 /\ P b) \/ (target sg vargs b /\ may_return b1)).
    { intros TB. destruct (mo_outside _ MO _ _ I TB (arg_outside _ _ _ N)) as [O | [TG R]]; auto.
      left. split; auto. eapply co_memory; eauto. }
    unfold given. destruct (is_source sg j) eqn:SR;
      [ | destruct (is_drop sg j) eqn:DR; [ | destruct (is_lent sg j) eqn:LN]];
    simpl; split; auto; split; auto; intros TB; destruct (Z TB) as [[O PB] | [TG R]]; auto.
    - exists j, b, o'; auto.
    - apply is_drop_true in DR. destruct DR. exists j, b, o'; auto.
    - apply is_drop_true in DR. destruct DR as [_ DR]. exfalso; eapply apart_true; eauto.
    - apply is_lent_true in LN. destruct LN as [(md & A & B) _]. exists j, md, b, o'; tauto.
    - apply is_lent_true in LN. destruct LN as [_ LN]. exfalso; eapply apart_true; eauto. }
  destruct c; simpl in F |- *;
    try (intros; split; auto; split; auto; apply OUT; tauto).
- eapply ARG; eauto.
- destruct F as (o' & N). eapply ARG; eauto.
- destruct F as (ty & EX). destruct (vars x) as [d | ] eqn:VX.
  + apply Y. eapply mo_vars; eauto.
  + apply VARS in VX. congruence.
Qed.

(** *** Numbers *)

(** What [part] says of an l-value: in the variable [loc], or in memory that is not private, the
  variable that it is part of starts at [o0]. *)

Lemma part_ok: forall m le a loc ofs bf r d ex, temps_ok m le ->
  eval_lvalue ge e le m a loc ofs bf -> part vars a = Some (r, d, ex) ->
  bf = Full /\ path ge a = Some (r, d, ex)
  /\ ((~ P loc /\ ~ own_var loc) \/ exists o0, Ptrofs.unsigned ofs = o0 + d /\ 0 <= o0
      /\ o0 + sizeof ge (typeof r) <= Ptrofs.max_unsigned
      /\ (forall x, number ge (typeof r) x -> numbers_here loc (o0 + x))
      /\ (own_var loc \/ (exists x ty' ty j, r = Ederef (Etempvar x ty') ty /\ temps x = At j /\ sig_out sg = Some j)
          -> o0 = 0 /\ forall x, numbers_here loc x -> number ge (typeof r) x)).
Proof.
  intros m le a loc ofs bf r d ex TO LV PA. destruct (proj2 PARTS _ _ _ _ PA) as (PT & ST & RK).
  destruct (path_eval _ _ _ _ _ _ _ _ LV _ _ _ PT) as (-> & o0 & LR & OE).
  split; auto. split; auto.
  assert (RO: root_ok ge r = true) by (destruct (path_root _ _ _ _ _ PT) as [[X _] | [X _]]; exact X).
  destruct RK as [(x & ty & ->) | (x & ty' & ty & j & targs & tres & cc & att & -> & TA & FT & NT)].
- destruct (root_whole _ _ _ _ _ _ _ RO ltac:(eauto) LR) as (-> & B1). specialize (OE B1).
  rewrite Ptrofs.unsigned_zero in *. simpl in *. inv LR.
  + right. exists 0. split; auto. split; [lia | ]. split; auto.
    match goal with X: e!x = Some _ |- _ => rename X into EX end.
    split. { intros y N. right. exists x, ty. split; auto. split; auto. }
    intros _. split; auto. intros y [N | (x' & t' & EX' & _ & N)].
    * exfalso. eapply FRESH. exists x, ty; eauto. eapply co_private; eauto. eapply co_places; eauto.
    * assert (x' = x) by (eapply APART; eauto). subst x'. congruence.
  + left. match goal with X: Genv.find_symbol _ _ = Some _ |- _ => destruct (co_globals _ _ _ _ _ _ _ _ WC _ _ X) as (V & _ & NP) end.
    split; auto. intros L. eapply FRESH; eauto.
- simpl in *. inv LR.
  match goal with X: eval_expr _ _ _ _ _ _ |- _ => inv X end;
    [ | match goal with X: eval_lvalue _ _ _ _ (Etempvar _ _) _ _ _ |- _ => inv X end].
  match goal with X: le!x = Some _ |- _ => destruct (TO _ _ _ X) as (_ & F) end. rewrite TA in F. simpl in F.
  destruct (classic (P loc)) as [PL | NP]; [ | left; split; auto; intros L; eapply FRESH; eauto; eapply co_args; eauto].
  right. destruct (co_fields _ _ _ _ _ _ _ _ WC _ _ _ _ _ _ _ F PL FT NT ST) as (B1 & N1). cbn [pointee] in B1, N1.
  exists (Ptrofs.unsigned o0). split; [auto | ]. split; [apply Ptrofs.unsigned_range_2 | ]. split; auto.
  split. { intros y N. left. auto. }
  intros [L | TG]. { exfalso. eapply FRESH; eauto. eapply co_args; eauto. }
  destruct TG as (y & t1 & t2 & i & Q & TI & SO). inv Q. assert (i = j) by congruence. subst i.
  destruct (co_target _ _ _ _ _ _ _ _ WC _ SO)
    as [Q | (b1 & targs' & tres' & cc' & ty1 & a1 & M1 & _ & M2 & M3 & _ & M4)]; [exfalso; eapply Q; eauto | ].
  assert (targs' = targs) by congruence. subst targs'. rewrite NT in M3. inv M3. rewrite F in M1. inv M1.
  rewrite Ptrofs.unsigned_zero. split; auto. intros z [N | (x' & t' & EX' & _)]; [apply M4; auto | ].
  exfalso. eapply FRESH; [exists x', t'; eauto | ]. eapply co_args; eauto.
Qed.

(** A number that is loaded from such a place. *)

Lemma number_loaded: forall m le a loc ofs bf r d v, memory_ok m -> temps_ok m le ->
  eval_lvalue ge e le m a loc ofs bf -> part vars a = Some (r, d, true) -> is_long (typeof a) = true ->
  deref_loc (typeof a) m loc ofs bf v -> forall b o, v = Vptr b o ->
  Mem.valid_block m b /\ ~ P b /\ ~ own_var b /\ ~ T b.
Proof.
  intros m le a loc ofs bf r d v MO TO LV PA LG DL b o ->.
  destruct (part_ok _ _ _ _ _ _ _ _ _ TO LV PA) as (-> & PT & W).
  destruct (typeof a) as [ | | s a' | | | | | | ] eqn:TA; try discriminate LG. inv DL; try discriminate.
  match goal with X: access_mode _ = _ |- _ => inv X end.
  match goal with X: Mem.loadv _ _ _ = _ |- _ => apply loadv_load in X; pose proof (load_ptr_at _ _ _ _ _ _ X) as I end.
  assert (IN: ptr_in m loc b) by (apply ptr_in_at; eauto).
  destruct (mo_points _ MO _ _ IN) as (V & NP & NL). split; auto. split; auto. split; auto. intros TB.
  destruct W as [[N1 N2] | (o0 & OE & _ & _ & N1 & _)].
- destruct (mo_outside _ MO _ _ IN TB N2) as [O | [TG _]].
  + destruct (co_memory _ _ _ _ _ _ _ _ WC _ _ O) as (_ & _ & Z). auto.
  + apply target_private in TG. auto.
- eapply (mo_numbers _ MO); [ | exact I | exact TB].
  rewrite OE. apply N1. replace d with (d + 0) by lia. apply (path_number _ _ _ _ _ _ PT eq_refl).
  rewrite TA. apply number_long. change (sizeof ge (Tlong s a')) with 8. lia.
Qed.

(** *** Expressions *)

Section EXPR.

Variables (m: mem) (le: temp_env).
Hypothesis MO: memory_ok m.
Hypothesis TO: temps_ok m le.

Lemma global_ok: forall x b, Genv.find_symbol ge x = Some b ->
  Mem.valid_block m b /\ forall o, fits Clean b o.
Proof.
  intros x b S. destruct (co_globals _ _ _ _ _ _ _ _ WC _ _ S) as (V & NT & NP).
  split. eapply mo_valid; eauto. simpl. split; auto. split; auto. intros L. eapply FRESH; eauto.
Qed.

Theorem class_ok:
  (forall a v, eval_expr ge e le m a v -> forall b o, v = Vptr b o ->
     Mem.valid_block m b /\ fits (class sg vars temps false a) b o)
  /\ (forall a b o bf, eval_lvalue ge e le m a b o bf ->
     Mem.valid_block m b /\ fits (class sg vars temps true a) b o).
Proof.
  apply eval_expr_lvalue_ind; intros; try discriminate.
- (* temporary *) subst. apply TO; auto.
- (* address *) inv H1. auto.
- (* unary *) subst. exfalso. eapply unary_ptr; eauto.
- (* binary *)
  subst. simpl. eapply summed_ptr in H3. destruct H3 as [((o1 & ->) & ->) | ((o2 & ->) & ->)];
  [destruct (H0 _ _ eq_refl) as (V & F) | destruct (H2 _ _ eq_refl) as (V & F)];
  (split; [exact V | ]); eapply blur_fits; eauto.
- (* cast *) subst. apply cast_ptr in H1. auto.
- (* l-value *)
  subst. destruct H0 as (V & F). destruct (number_load vars a) eqn:NL.
  { assert (CL: class sg vars temps false a = Clean).
    { inv H; simpl; unfold number_load in NL; simpl in NL; destruct (is_long _) eqn:LG; try discriminate NL; simpl in NL;
      try (destruct (part vars _) as [[[r d] []] | ] eqn:PA; try discriminate NL; destruct (proj2 PARTS _ _ _ _ PA) as (PT & ST & _);
           simpl in PT; destruct (root_ok _ _); inv PT; simpl in ST; destruct ty; discriminate);
      unfold number_load; simpl; rewrite LG; simpl; rewrite NL; reflexivity. }
    rewrite CL. unfold number_load in NL. apply andb_true_iff in NL. destruct NL as [LG NL].
    destruct (part vars a) as [[[r d] []] | ] eqn:PA; try discriminate NL.
    destruct (number_loaded _ _ _ _ _ _ _ _ _ MO TO H PA LG H1 _ _ eq_refl) as (X1 & X2 & X3 & X4).
    split; auto. simpl. auto. }
  assert (X: exists ty l, typeof a = ty /\ class sg vars temps true a = l
             /\ class sg vars temps false a = if loads ty then if may_point ty then contents sg vars l else Clean else l).
  { inv H; simpl; do 2 eexists; split; try reflexivity; split; try reflexivity;
    rewrite ?NL; unfold got; destruct (loads ty); reflexivity. }
  destruct X as (ty & l & X1 & X2 & X3). rewrite X3. rewrite X2 in F. rewrite X1 in H1.
  unfold loads. inv H1; match goal with X: access_mode _ = _ |- _ => rewrite X | _ => idtac end; auto.
  + match goal with X: Mem.loadv _ _ _ = _ |- _ => 
      rewrite (load_points _ _ _ _ _ _ _ ltac:(eassumption) X); apply loadv_load, load_ptr in X; rename X into LP end.
    destruct (contents_ok _ _ _ _ _ MO F LP); auto.
  + exfalso. match goal with X: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv X end.
- (* local variable *)
  simpl. destruct (vars id) eqn:VX; [ | apply VARS in VX; congruence].
  split; [ | simpl; eauto]. eapply mo_vars; eauto.
- (* global variable *)
  simpl. apply VARS in H. rewrite H. assert (X: Mem.valid_block m l /\ forall o, fits Clean l o) by (eapply global_ok; eauto).
  destruct X as [V F]. split; auto.
- (* dereference *) simpl. auto.
- (* field of a structure *)
  simpl. destruct (H0 _ _ eq_refl) as (V & F). split; auto. eapply blur_fits; eauto.
- (* field of a union *)
  simpl. destruct (H0 _ _ eq_refl) as (V & F). split; auto. eapply blur_fits; eauto.
Qed.

End EXPR.

Lemma allows_untracked: forall c b, ~ T b -> allows c b.
Proof. destruct c; simpl; tauto. Qed.

Lemma fits_flat: forall c d b o, cle c (flat d) = true -> fits c b o ->
  ~ P b /\ ~ own_var b /\ allows (flat d) b.
Proof. intros c d b o L F. apply (cle_fits _ _ _ _ L) in F. destruct d; simpl in *; tauto. Qed.

Lemma return_drop: forall b, renews sg = true -> may_return b -> may_drop b.
Proof using. clear. intros b R M. apply renewed; auto. Qed.

Lemma is_out_true: forall j, is_out sg j = true -> sig_out sg = Some j.
Proof using.
  unfold is_out; intros j S. destruct (sig_out sg); [ | discriminate].
  apply Nat.eqb_eq in S; congruence.
Qed.

Lemma var_contents: forall x b ty, e!x = Some (b, ty) -> exists c, vars x = Some c.
Proof.
  intros x b ty X. destruct (vars x) eqn:V; eauto. apply VARS in V. congruence.
Qed.

(** *** Assignments *)

Lemma store_fits: forall l c loc ofs b o,
  store_ok sg vars l c = true -> fits l loc ofs -> fits c b o ->
  ~ P b /\ ~ own_var b /\ (T b ->
    (exists x ty d, e!x = Some (loc, ty) /\ vars x = Some d /\ allows (flat d) b)
    \/ (target sg vargs loc /\ may_return b)).
Proof.
  intros l c loc ofs b o SO FL FC.
  assert (CL: cle c Clean = true -> ~ P b /\ ~ own_var b /\ ~ T b).
  { intros X. apply (cle_fits _ _ _ _ X) in FC. exact FC. }
  assert (AR: forall j, cle c Clean || (is_out sg j && cle c Source) = true ->
    (exists o', nth_error vargs j = Some (Vptr loc o')) ->
    ~ P b /\ ~ own_var b /\ (T b -> target sg vargs loc /\ may_return b)).
  { intros j X (o' & N). apply orb_true_iff in X. destruct X as [X | X].
    - destruct (CL X) as (A & B & C). tauto.
    - apply andb_true_iff in X. destruct X as [X1 X2]. apply is_out_true in X1.
      apply (cle_fits _ _ _ _ X2) in FC. destruct FC as (A & B & C).
      split; auto. split; auto. intros TB. split; auto. exists j, o'; auto. }
  destruct l; simpl in SO, FL; try (destruct (CL SO) as (A & B & C); tauto).
- destruct (AR j SO) as (A & B & C); eauto.
- destruct (AR j SO FL) as (A & B & C). tauto.
- destruct (vars x) as [d | ] eqn:VX; [ | discriminate]. destruct FL as (ty & X).
  destruct (fits_flat _ _ _ _ SO FC) as (A & B & C). split; auto. split; auto.
  intros _. left. eauto 6.
Qed.

Lemma given_ok: forall m le ty a b o, memory_ok m -> temps_ok m le -> eval_expr ge e le m a (Vptr b o) ->
  given_struct sg parms vars temps ty a = true ->
  ~ P b /\ ~ own_var b \/ (P b /\ Ptrofs.unsigned o + sizeof ge ty <= Ptrofs.max_unsigned)
    /\ forall x, number ge ty x -> Nu b (Ptrofs.unsigned o + x).
Proof.
  intros m le ty a b o MO TO EV G. unfold given_struct in G.
  destruct (proj1 (class_ok m le MO TO) _ _ EV _ _ eq_refl) as (_ & F).
  destruct (class sg vars temps false a); try discriminate G. simpl in F.
  destruct (nth_error parms j) as [t | ] eqn:NP; [ | discriminate G].
  destruct (classic (P b)) as [PB | NB]; [right | left; split; auto; eapply arg_outside; eauto].
  destruct (co_fields _ _ _ _ _ _ _ _ WC _ _ _ _ _ _ _ F PB BODY NP) as (B1 & B2).
  { unfold alike in G. destruct ty; try discriminate G. destruct (pointee t); try discriminate G. auto. }
  rewrite (alike_size ge _ _ G). split; auto. intros x X. apply B2. eapply alike_number; eauto.
Qed.

(** Copying such a structure brings no tracked pointers where its numbers are. *)

Lemma number_brought: forall m le ty a2 b2 o2 b x, memory_ok m -> temps_ok m le ->
  eval_expr ge e le m a2 (Vptr b2 o2) ->
  known_struct vars ty a2 || given_struct sg parms vars temps ty a2 = true ->
  ptr_at m b2 b (Ptrofs.unsigned o2 + x) -> number ge ty x -> ~ T b.
Proof.
  intros m le ty a2 b2 o2 b x MO TO EV SP Q N1 TB.
  assert (I: ptr_in m b2 b) by (apply ptr_in_at; eauto).
  assert (OUT: ~ P b2 -> ~ own_var b2 -> False).
  { intros M1 M2. destruct (mo_outside _ MO _ _ I TB M2) as [O | [TG _]].
    - destruct (co_memory _ _ _ _ _ _ _ _ WC _ _ O) as (_ & _ & Z). auto.
    - apply target_private in TG. auto. }
  apply orb_true_iff in SP. destruct SP as [SP | SP].
- unfold known_struct in SP. destruct (part vars a2) as [[[r2 d2] []] | ] eqn:PA2; try discriminate SP.
  assert (AM: access_mode (typeof a2) = By_copy).
  { unfold alike in SP. destruct ty; try discriminate SP. destruct (typeof a2); try discriminate SP. auto. }
  destruct (proj2 PARTS _ _ _ _ PA2) as (PT2 & _).
  destruct (path_value _ _ _ _ _ _ _ (or_introl AM) EV _ _ _ PT2) as (bf2 & LV2).
  destruct (part_ok _ _ _ _ _ _ _ _ _ TO LV2 PA2) as (_ & _ & W2).
  destruct W2 as [[M1 M2] | (o0 & OE2 & _ & _ & FW & _)]; [auto | ].
  eapply (mo_numbers _ MO); [ | exact Q | exact TB].
  rewrite OE2, <- Z.add_assoc. apply FW. apply (path_number _ _ _ _ _ _ PT2 eq_refl).
  eapply alike_number; eauto.
- destruct (given_ok _ _ _ _ _ _ MO TO EV SP) as [M | [(M1 & M2) M3]]; [destruct M; auto | ].
  eapply (mo_numbers _ MO); [ | exact Q | exact TB]. left. apply M3. exact N1.
Qed.

Lemma stored_ok: forall m le a2 v2 ty v b,
  memory_ok m -> temps_ok m le -> eval_expr ge e le m a2 v2 ->
  sem_cast v2 (typeof a2) ty m = Some v -> brings ge m ty v b ->
  Mem.valid_block m b /\ exists o, fits (stored sg parms vars temps ty a2) b o.
Proof.
  intros * MO TO EV CV BR. unfold brings in BR. unfold stored. destruct (copied ty).
- destruct BR as (b2 & o2 & -> & y & RY & Q). apply cast_ptr in CV.
  assert (I: ptr_in m b2 b) by (apply ptr_in_at; eauto).
  destruct (proj1 (class_ok m le MO TO) _ _ EV _ _ CV) as (_ & F).
  destruct (contents_ok _ _ _ _ _ MO F I). split; auto. exists Ptrofs.zero.
  destruct (no_pointers vars ty && _) eqn:NP; [ | auto].
  apply andb_true_iff in NP. destruct NP as [NP KS]. subst v2.
  destruct (mo_points _ MO _ _ I) as (_ & X1 & X2).
  assert (NT: ~ T b) by (eapply number_brought; eauto; apply (proj1 PARTS); auto).
  simpl. auto.
- destruct BR as (o & ->). apply cast_ptr in CV.
  destruct (proj1 (class_ok m le MO TO) _ _ EV _ _ CV); eauto.
Qed.

Lemma stored_through: forall l c j b o, store_ok sg vars l c = true -> l = At j \/ l = Within j ->
  fits c b o -> T b -> sig_out sg = Some j.
Proof.
  intros l c j b o SO L FC TB.
  assert (X: cle c Clean || is_out sg j && cle c Source = true) by (destruct L; subst l; exact SO).
  apply orb_true_iff in X. destruct X as [X | X].
- apply (cle_fits _ _ _ _ X) in FC. simpl in FC. tauto.
- apply andb_true_iff in X. apply is_out_true. tauto.
Qed.

Lemma class_part: forall x ty' ty j, temps x = At j -> forall a d ex,
  path ge a = Some (Ederef (Etempvar x ty') ty, d, ex) ->
  class sg vars temps true a = At j \/ class sg vars temps true a = Within j.
Proof.
  intros x ty' ty j TX. induction a; simpl; intros d ex PT; try discriminate.
- destruct (root_ok _ _); inv PT.
- destruct (root_ok _ _); inv PT. simpl. auto.
- destruct (path ge a) as [[[r0 d0] ex0] | ] eqn:PA; [ | discriminate].
  assert (Q: r0 = Ederef (Etempvar x ty') ty /\ loads (typeof a) = false /\ is_long (typeof a) = false).
  { destruct (typeof a); try discriminate PT; destruct (_ ! _); try discriminate PT; unfold loads; simpl.
    - destruct (field_offset _ _ _) as [[d' []] | ]; try discriminate PT.
      destruct (field_type _ _); try discriminate PT. destruct (_ && _); inv PT; auto.
    - destruct (union_field_offset _ _ _) as [[d' []] | ]; try discriminate PT.
      destruct (_ && _); inv PT; auto. }
  destruct Q as (-> & NL & LG). specialize (IHa _ _ eq_refl).
  assert (E: class sg vars temps false a = class sg vars temps true a).
  { destruct a; simpl in *; try discriminate PA; unfold number_load, got; simpl; rewrite ?NL, ?LG; reflexivity. }
  unfold got. simpl. rewrite E. destruct IHa as [-> | ->]; auto.
Qed.

Lemma numbers_kept: forall m le a1 a2 loc ofs bf v2 v m',
  memory_ok m -> temps_ok m le ->
  eval_lvalue ge e le m a1 loc ofs bf -> eval_expr ge e le m a2 v2 ->
  sem_cast v2 (typeof a2) (typeof a1) m = Some v ->
  assign_loc ge (typeof a1) m loc ofs bf v m' ->
  store_ok sg vars (class sg vars temps true a1) (stored sg parms vars temps (typeof a1) a2) = true ->
  spares sg parms vars temps a1 a2 = true -> numbers_clean T numbers_here m'.
Proof.
  intros * MO TO LV EV CV AL SO SP b' b x N P1 TB.
  destruct (assign_into _ _ _ _ _ _ _ _ AL _ _ _ P1) as [O | (-> & RG & BR)].
  { eapply (mo_numbers _ MO); eauto. }
  assert (BR': brings ge m (typeof a1) v b).
  { unfold brings. destruct (copied (typeof a1)); auto. destruct BR as (b2 & o2 & VE & Q).
    exists b2, o2. split; auto. exists (x - Ptrofs.unsigned ofs). split; [lia | exact Q]. }
  destruct (stored_ok _ _ _ _ _ _ _ MO TO EV CV BR') as (_ & o & FC).
  destruct (proj2 (class_ok m le MO TO) _ _ _ _ LV) as (_ & FL).
  destruct (store_fits _ _ _ _ _ _ SO FL FC) as (_ & _ & WH). specialize (WH TB).
  unfold spares in SP. apply orb_true_iff in SP. destruct SP as [SP | SP].
  { apply (cle_fits _ _ _ _ SP) in FC. simpl in FC. tauto. }
  destruct (part vars a1) as [[[r1 d1] ex1] | ] eqn:PA1.
- destruct (part_ok _ _ _ _ _ _ _ _ _ TO LV PA1) as (-> & PT1 & W1).
  destruct W1 as [[N1 N2] | (o1 & OE & _ & _ & _ & BK)].
  { destruct WH as [(x0 & ty & d & X & _) | [X _]]; [apply N2; exists x0, ty; auto | ].
    apply target_private in X. auto. }
  destruct BK as [-> BK].
  { destruct WH as [(x0 & ty & d & X & _) | [X _]]; [left; exists x0, ty; auto | right].
    destruct (proj2 PARTS _ _ _ _ PA1) as (_ & _ & [(x0 & ty & ->) | (x0 & ty' & ty & j & _ & _ & _ & _ & -> & TA & _)]).
    - exfalso. destruct (path_eval _ _ _ _ _ _ _ _ LV _ _ _ PT1) as (_ & o0 & LR & _).
      apply target_private in X. inv LR.
      + eapply FRESH; [exists x0, ty; eauto | ]. eapply co_private; eauto.
      + match goal with Y: Genv.find_symbol _ _ = Some _ |- _ => destruct (co_globals _ _ _ _ _ _ _ _ WC _ _ Y) as (_ & _ & NP) end. auto.
    - exists x0, ty', ty, j. split; auto. split; auto.
      eapply stored_through; eauto. eapply class_part; eauto. }
  apply BK in N. replace x with (d1 + (x - Ptrofs.unsigned ofs)) in N by lia.
  assert (RX: 0 <= x - Ptrofs.unsigned ofs < sizeof ge (typeof a1)) by lia.
  destruct (number_path _ _ _ _ _ _ PT1 RX N) as (-> & N1).
  destruct (copied (typeof a1)) eqn:CP.
  2: { destruct BR as (o2 & VE). rewrite VE in CV. apply cast_points in CV.
       destruct (typeof a1); try discriminate SP; try discriminate CV; inv N1; discriminate. }
  destruct BR as (b2 & o2 & -> & Q). apply cast_ptr in CV. subst v2.
  exact (number_brought _ _ _ _ _ _ _ _ MO TO EV SP Q N1 TB).
- assert (THR: forall j, class sg vars temps true a1 = At j \/ class sg vars temps true a1 = Within j ->
    match nth_error parms j with Some (Tpointer ty _) => negb (is_struct ty) | _ => false end = true -> False).
  { intros j CL X. pose proof (stored_through _ _ _ _ _ SO CL FC TB) as SOJ.
    assert (F: exists o', nth_error vargs j = Some (Vptr loc o'))
      by (destruct CL as [CL | CL]; rewrite CL in FL; simpl in FL; eauto).
    destruct F as (o' & F). destruct N as [N | (y & ty & EY & _)]; [ | eapply arg_outside; eauto; exists y, ty; eauto].
    destruct (co_target _ _ _ _ _ _ _ _ WC _ SOJ)
      as [Q | (b1 & targs & tres & cc & ty1 & a' & M1 & _ & M2 & M3 & _ & M4)]; [eapply Q; eauto | ].
    rewrite BODY in M2. unfold type_of_function in M2. inv M2. rewrite M3 in X.
    rewrite F in M1. inv M1. destruct (M4 _ N) as (ST & _). rewrite ST in X. discriminate. }
  destruct (class sg vars temps true a1) eqn:CL; try discriminate SP; try (eapply THR; eauto; fail).
  simpl in FL. destruct FL as (ty & EX). pose proof (SIMPLE _ _ _ SP EX) as NS.
  destruct N as [N | (y & ty' & EY & ST & _)].
  + eapply FRESH; [exists x0, ty; eauto | ]. eapply co_private; eauto. eapply co_places; eauto.
  + assert (y = x0) by (eapply APART; eauto). subst y. congruence.
Qed.

Lemma assign_keeps: forall m le a1 a2 loc ofs bf v2 v m',
  memory_ok m -> temps_ok m le ->
  eval_lvalue ge e le m a1 loc ofs bf -> eval_expr ge e le m a2 v2 ->
  sem_cast v2 (typeof a2) (typeof a1) m = Some v ->
  assign_loc ge (typeof a1) m loc ofs bf v m' ->
  store_ok sg vars (class sg vars temps true a1) (stored sg parms vars temps (typeof a1) a2) = true ->
  spares sg parms vars temps a1 a2 = true ->
  memory_ok m' /\ temps_ok m' le /\ (written_ok m -> written_ok m').
Proof.
  intros * MO TO LV EV CV AL SO SP.
  destruct (assign_perm _ _ _ _ _ _ _ _ AL) as [PE NB].
  assert (VA: forall b, Mem.valid_block m' b <-> Mem.valid_block m b)
    by (intros; unfold Mem.valid_block; rewrite NB; tauto).
  destruct (proj2 (class_ok m le MO TO) _ _ _ _ LV) as (_ & FL).
  assert (ST: forall b' b, ptr_in m' b' b -> ptr_in m b' b \/ (b' = loc
    /\ Mem.valid_block m b /\ ~ P b /\ ~ own_var b /\ (T b ->
    (exists x ty d, e!x = Some (loc, ty) /\ vars x = Some d /\ allows (flat d) b)
    \/ (target sg vargs loc /\ may_return b)))).
  { intros b' b I. destruct (assign_ptr _ _ _ _ _ _ _ _ AL _ _ I) as [O | [-> BR]]; auto.
    right. split; auto. destruct (stored_ok _ _ _ _ _ _ _ MO TO EV CV BR) as (V & o & FC).
    split; auto. eapply store_fits; eauto. }
  split; [ | split].
- constructor.
  + intros. apply VA. eapply mo_valid; eauto.
  + intros b x q V X. eapply mo_perm; eauto. apply PE; auto.
  + intros b' b I. rewrite VA. destruct (ST _ _ I) as [O | (_ & X)]; [ | tauto].
    eapply mo_points; eauto.
  + intros b' b I TB NL. destruct (ST _ _ I) as [O | (-> & _ & _ & _ & X)].
    * eapply mo_outside; eauto.
    * destruct (X TB) as [(x & ty & d & Y & _) | Y]; auto. exfalso. apply NL. exists x, ty; auto.
  + intros x b ty c X VX. destruct (mo_vars _ MO _ _ _ _ X VX) as (Y1 & Y2 & Y3).
    split. apply VA; auto. split. { intros o Z. apply Y2. apply PE; auto. }
    intros b1 I. destruct (ST _ _ I) as [O | (-> & _ & _ & _ & Z)]; auto.
    destruct (classic (T b1)) as [TB | NT]; [ | apply allows_untracked; auto].
    destruct (Z TB) as [(x' & ty' & d & Q1 & Q2 & Q3) | [Q _]].
    * assert (x = x') by (eapply APART; eauto). subst x'. congruence.
    * exfalso. eapply FRESH. exists x, ty; eauto. apply target_private in Q.
      eapply co_private; eauto.
  + intros. apply PE. eapply mo_frees; eauto.
  + eapply numbers_kept; eauto.
- intros id b o X. rewrite VA. apply TO; auto.
- intros WO b' b TG I TB. destruct (ST _ _ I) as [O | (-> & _ & _ & _ & Z)]; [eapply WO; eauto | ].
  destruct (Z TB) as [(x' & ty' & d & Q1 & _) | [_ Q]]; auto.
  exfalso. eapply FRESH. exists x', ty'; eauto. apply target_private in TG.
  eapply co_private; eauto.
Qed.

Lemma whole_written: forall m le a1 a2 loc ofs bf v2 v m',
  memory_ok m -> temps_ok m le ->
  eval_lvalue ge e le m a1 loc ofs bf -> eval_expr ge e le m a2 v2 ->
  sem_cast v2 (typeof a2) (typeof a1) m = Some v ->
  assign_loc ge (typeof a1) m loc ofs bf v m' ->
  store_ok sg vars (class sg vars temps true a1) (stored sg parms vars temps (typeof a1) a2) = true ->
  whole sg (type_of_params (fn_params f)) vars temps a1 = true ->
  written_ok m'.
Proof.
  intros * MO TO LV EV CV AL SO WH b' b TG I TB.
  destruct a1; try discriminate. simpl in WH.
  destruct (class sg vars temps false a1) eqn:CL; try discriminate.
  apply andb_true_iff in WH. destruct WH as [W1 W2]. apply is_out_true in W1.
  destruct (nth_error _ j) as [[ | | | | ty' a | | | | ] | ] eqn:NT; try discriminate.
  apply proj_sumbool_true in W2. subst ty'.
  pose proof (proj2 (class_ok m le MO TO) _ _ _ _ LV) as (_ & FL). simpl in FL. rewrite CL in FL.
  destruct (co_target _ _ _ _ _ _ _ _ WC _ W1)
    as [Q | (b1 & targs & tres & cc & ty & a' & N1 & P1 & TY & N2 & BD)].
  { exfalso. destruct TG as (n & o & Q1 & Q2). assert (n = j) by congruence. subst n. eapply Q; eauto. }
  rewrite BODY in TY. unfold type_of_function in TY. inv TY.
  assert (ty = t) by congruence. subst ty.
  simpl in FL. rewrite N1 in FL. inv FL.
  destruct TG as (n & o & Q1 & Q2). assert (n = j) by congruence. subst n.
  assert (b' = loc) by congruence. subst b'.
  assert (bf = Full) by (inv LV; auto). subst bf.
  assert (BR: brings ge m t v b).
  { eapply assign_whole; eauto. intros x X. apply BD. eapply mo_perm; eauto.
    eapply co_private; eauto. }
  destruct (stored_ok _ _ _ _ _ _ _ MO TO EV CV BR) as (V & o' & FC).
  simpl in SO. rewrite CL in SO. simpl in SO. rewrite orb_true_iff in SO. destruct SO as [SO | SO].
- apply (cle_fits _ _ _ _ SO) in FC. simpl in FC. tauto.
- apply andb_true_iff in SO. destruct SO as [_ SO].
  apply (cle_fits _ _ _ _ SO) in FC. simpl in FC. tauto.
Qed.

Lemma store_written: forall ce m le a1 a2 loc ofs bf v2 v m' w,
  ce = genv_cenv ge ->
  memory_ok m -> temps_ok m le ->
  eval_lvalue ge e le m a1 loc ofs bf -> eval_expr ge e le m a2 v2 ->
  sem_cast v2 (typeof a2) (typeof a1) m = Some v ->
  assign_loc ge (typeof a1) m loc ofs bf v m' ->
  store_ok sg vars (class sg vars temps true a1) (stored sg parms vars temps (typeof a1) a2) = true ->
  spares sg parms vars temps a1 a2 = true ->
  written_in w m -> written_in (add_store sg (type_of_params (fn_params f)) vars temps ce a1 w) m'.
Proof.
  intros * -> MO TO LV EV CV AL SO SP WI.
  destruct w as [ | l].
  { unfold add_store. eapply assign_keeps; eauto. }
  unfold add_store. destruct (whole _ _ _ _ a1) eqn:WH; [eapply whole_written; eauto | ].
  assert (BR: forall b, target sg vargs loc -> brings ge m (typeof a1) v b -> T b -> may_return b).
  { intros b TG B TB. destruct (stored_ok _ _ _ _ _ _ _ MO TO EV CV B) as (V & o & FC).
    destruct (proj2 (class_ok m le MO TO) _ _ _ _ LV) as (_ & FL).
    destruct (store_fits _ _ _ _ _ _ SO FL FC) as (_ & _ & Z).
    destruct (Z TB) as [(x' & ty' & d & Q1 & _) | [_ Q]]; auto.
    exfalso. eapply FRESH. exists x', ty'; eauto. apply target_private in TG.
    eapply co_private; eauto. }
  assert (OLD: written_in (Part l) m').
  { intros b' b x TG C I TB. destruct (assign_at _ _ _ _ _ _ _ _ AL _ _ _ I) as [[O _] | [-> B]]; eauto. }
  destruct (field _ _ _ _ _ a1) as [[i ty] | ] eqn:FD; [ | exact OLD].
  assert (NEW: written_in (Part (i :: l)) m'
     /\ forall b' x, target sg vargs b' -> Mem.perm m b' x Max Nonempty -> 0 <= x < sizeof ge ty).
  { unfold field in FD. destruct a1; try discriminate.
    destruct (class sg vars temps false a1) eqn:CL; try discriminate.
    destruct (typeof a1) as [ | | | | | | | si sa | ] eqn:TA; try discriminate.
    destruct (is_out sg j) eqn:W1; try discriminate. apply is_out_true in W1.
    destruct (nth_error _ j) as [[ | | | | ty' a' | | | | ] | ] eqn:NT; try discriminate.
    destruct (_ ! si) as [co | ] eqn:CO; try discriminate.
    destruct (type_eq _ ty') as [E | ]; try discriminate.
    destruct (field_offset _ _ _) as [[d []] | ] eqn:FO; try discriminate. inv FD.
    destruct (co_target _ _ _ _ _ _ _ _ WC _ W1)
      as [Q | (b1 & targs & tres & cc & ty & a'' & N1 & P1 & TY & N2 & BD)].
    { split; [ | intros b' x (n & o & Q1 & Q2); exfalso; assert (n = j) by congruence; subst n; eapply Q; eauto].
      intros b' b x (n & o & Q1 & Q2). exfalso. assert (n = j) by congruence. subst n. eapply Q; eauto. }
    rewrite BODY in TY. unfold type_of_function in TY. inv TY.
    assert (ty = Tstruct si sa) by congruence. subst ty.
    assert (ONE: forall b', target sg vargs b' -> b' = b1).
    { intros b' (n & o & Q1 & Q2). assert (n = j) by congruence. subst n. congruence. }
    split.
    + intros b' b x TG C I TB. simpl in C. apply orb_true_iff in C. destruct C as [C | C]; [ | eapply OLD; eauto].
      destruct (assign_at _ _ _ _ _ _ _ _ AL _ _ _ I) as [[O NR] | [-> B]]; eauto.
      exfalso. apply NR. rewrite (ONE _ TG).
      inv LV; [ | congruence].
      match goal with X: eval_expr _ _ _ _ a1 _ |- _ =>
        destruct (proj1 (class_ok m le MO TO) _ _ X _ _ eq_refl) as (_ & F) end.
      rewrite CL in F. simpl in F. rewrite N1 in F. inv F.
      match goal with X: typeof a1 = Tstruct _ _ |- _ => rewrite TA in X; inv X end.
      match goal with X: _ ! _ = Some co0 |- _ => simpl in X end.
      assert (co0 = co) by congruence. subst co0.
      match goal with X: field_offset _ _ _ = Errors.OK (?d', bf) |- _ => rewrite FO in X; inv X end.
      split; auto. split; auto. unfold covers in C. simpl in C.
      rewrite andb_true_iff, Z.leb_le, Z.ltb_lt in C. exact C.
    + intros b' x TG X. rewrite (ONE _ TG) in X. apply BD. eapply mo_perm; eauto.
      eapply co_private; eauto. }
  destruct NEW as [NEW BD]. destruct (full _ _ _) eqn:FU; [ | exact NEW].
  intros b' b TG I TB. apply ptr_in_at in I. destruct I as (x & I).
  eapply NEW; eauto. apply Z.leb_le in FU. eapply reach_covers.
  split; [ | eapply Z.lt_le_trans; [ | exact FU]]; apply (BD b' x TG);
  destruct I as (ofs' & q & n & PE & _); apply (assign_perm _ _ _ _ _ _ _ _ AL);
  eapply Mem.perm_max, Mem.perm_implies; eauto; constructor.
Qed.

(** Where the parameter [vp] is tested. *)

Lemma tested_ok: forall vp m le a v b c,
  (forall x, vp = Some x -> forall b, target sg vargs b -> exists o, le!x = Some (Vptr b o)) ->
  eval_expr ge e le m a v -> bool_val v (typeof a) m = Some b -> tested vp a = Some c ->
  (exists b', target sg vargs b') -> b = c.
Proof.
  intros vp m le a v b c VP EV BV TS (b' & TG). revert v b c EV BV TS.
  induction a; simpl; intros v b0 c EV BV TS; try discriminate.
- destruct vp as [y | ]; try discriminate. destruct (Pos.eqb_spec i y); inv TS.
  destruct (VP _ eq_refl _ TG) as (o & L). inv EV; [ | match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
  assert (v = Vptr b' o) by congruence. subst v.
  unfold bool_val in BV. destruct (classify_bool t); try discriminate BV; simpl in BV;
  destruct (Mem.weak_valid_pointer _ _ _); inv BV; auto.
- destruct u; try discriminate. destruct (tested vp a) as [c1 | ] eqn:T1; inv TS.
  inv EV; [ | match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
  match goal with X: sem_unary_operation _ _ _ _ = _ |- _ => simpl in X; unfold sem_notbool in X;
    destruct (bool_val v1 (typeof a) m) as [b2 | ] eqn:B2; inv X end.
  rewrite (IHa _ _ _ ltac:(eassumption) B2 eq_refl) in *.
  unfold bool_val in BV. destruct (classify_bool t), c1; simpl in BV; inv BV; auto.
Qed.

(** *** Calls *)

Definition private_here (b: block) : Prop := P b \/ own_var b.

Section CALL.

Variables (m: mem) (le: temp_env) (optid: option ident) (a: expr) (al: list expr).
Variables (tys: list type) (tres: type) (cc: calling_convention) (args: list val).
Variables (fd': fundef) (sg': fsig).
Hypothesis MO: memory_ok m.
Hypothesis TO: temps_ok m le.
Hypothesis CF: classify_fun (typeof a) = fun_case_f tys tres cc.
Hypothesis EA: eval_exprlist ge e le m al tys args.
Hypothesis TF: type_of_fundef fd' = Tfunction tys tres cc.
Hypothesis CO: call_ok sg (type_of_params (fn_params f)) vars temps optid a al sg' = true.
Hypothesis NK: numbers_ok sg (type_of_params (fn_params f)) vars temps a al = true.

Lemma arg_class: forall j b o, nth_error args j = Some (Vptr b o) -> exists aj,
  nth_error al j = Some aj /\ Mem.valid_block m b /\ fits (class sg vars temps false aj) b o.
Proof.
  intros j b o N. destruct (eval_arg _ _ _ _ _ _ _ EA _ _ N) as (aj & ty & v1 & N1 & _ & EX & CV).
  apply cast_ptr in CV. destruct (proj1 (class_ok m le MO TO) _ _ EX _ _ CV). eauto.
Qed.

Lemma number_arg: forall j b o ty, nth_error args j = Some (Vptr b o) -> nth_error tys j = Some ty ->
  exists aj, eval_expr ge e le m aj (Vptr b o) /\ fits (class sg vars temps false aj) b o
    /\ number_ok sg (type_of_params (fn_params f)) vars temps ty aj = true.
Proof.
  intros j b o ty N NT. destruct (eval_arg _ _ _ _ _ _ _ EA _ _ N) as (aj & ty' & v1 & N1 & N2 & EX & CV).
  apply cast_ptr in CV. subst v1. assert (ty' = ty) by congruence. subst ty'.
  exists aj. split; auto. split. { apply (proj1 (class_ok m le MO TO) _ _ EX _ _ eq_refl). }
  unfold numbers_ok in NK. rewrite CF in NK. rewrite forallb_forall in NK.
  apply (NK (ty, aj)). clear - N1 N2. revert j al N1 N2.
  induction tys as [ | x l IH]; intros [ | j] [ | y l'] N1 N2; try discriminate; simpl in *; [left; congruence | right; eauto].
Qed.

(** A pointer in an argument of ours was there at the start. *)

Lemma arg_inside: forall i b1 o b, nth_error vargs i = Some (Vptr b1 o) ->
  b1 = b \/ (private_here b1 /\ ptr_in m b1 b) -> T b ->
  (b1 = b \/ (P b1 /\ ptr_in m0 b1 b)) \/ (target sg vargs b1 /\ may_return b).
Proof.
  intros i b1 o b N [-> | [PB PI]] TB; auto.
  pose proof (arg_outside _ _ _ N) as NO. destruct PB as [PB | PB]; [ | contradiction].
  destruct (mo_outside _ MO _ _ PI TB NO); auto.
Qed.

(** The pointers that an argument gives access to. *)

Lemma class_cases: forall c, (exists i, c = At i \/ c = Within i) \/ (forall i, c <> At i /\ c <> Within i).
Proof using. destruct c; eauto; right; intros; split; discriminate. Qed.

Lemma through_ok: forall j aj b1 o b, nth_error args j = Some (Vptr b1 o) -> nth_error al j = Some aj ->
  b1 = b \/ (private_here b1 /\ ptr_in m b1 b) -> T b ->
  allows (through sg vars (class sg vars temps false aj)) b.
Proof.
  intros j aj b1 o b N NA R TB. destruct (arg_class _ _ _ N) as (aj' & NA' & V & F).
  assert (aj' = aj) by congruence. subst aj'. clear NA NA'.
  set (c := class sg vars temps false aj) in *.
  assert (NO: ~ own_var b).
  { intros L. eapply FRESH; eauto. eapply co_tracked; eauto. }
  assert (GV: forall i o', nth_error vargs i = Some (Vptr b1 o') -> allows (passed sg i) b).
  { intros i o' N1. pose proof (arg_inside _ _ _ _ N1 R TB) as IA.
    unfold passed. destruct (is_source sg i) eqn:SR; [ | destruct (is_lent sg i) eqn:DR];
      simpl; auto; intros _.
    - destruct IA as [IA | [_ IA]]; auto. exists i, b1, o'. auto.
    - apply is_lent_true in DR. destruct DR as [(md & A & B) SO].
      destruct IA as [IA | [X Y]]; [ | exfalso; eapply apart_true; eauto]. exists i, md, b1, o'; auto. }
  assert (FA: forall d, fits d b Ptrofs.zero -> flat d = d -> allows d b).
  { intros d X Y. destruct d; try discriminate Y; simpl in *; tauto. }
  assert (CT: ptr_in m b1 b -> flat (contents sg vars c) = contents sg vars c ->
              allows (contents sg vars c) b).
  { intros PI Y. destruct (contents_ok _ _ _ _ _ MO F PI) as (_ & Z). auto. }
  destruct (class_cases c) as [(i & CA) | CA].
{ assert (F': exists o', nth_error vargs i = Some (Vptr b1 o'))
    by (destruct CA as [CA | CA]; rewrite CA in F; simpl in F; eauto).
  destruct F' as (o' & F'). destruct CA as [-> | ->]; simpl; eauto. }
  destruct R as [-> | [PB PI]].
- destruct c; try (exfalso; first [eapply (proj1 (CA _)); reflexivity | eapply (proj2 (CA _)); reflexivity]);
    simpl in F |- *; try tauto; eauto.
  destruct F as (ty & X). exfalso. apply NO. exists x, ty; auto.
- specialize (CT PI). unfold private_here in PB.
  destruct c; try (exfalso; first [eapply (proj1 (CA _)); reflexivity | eapply (proj2 (CA _)); reflexivity]);
    simpl in F, CT |- *; try tauto.
  apply CT. destruct (vars x) as [[] | ]; auto.
Qed.

(** What the callee may release. *)

Hypothesis RO: releases_ok sg vars temps al sg' = true.

Lemma releases: forall b, droppable private_here sg' args m b -> T b ->
  may_drop b.
Proof.
  intros b (j & b1 & o & MD & N & R) TB.
  destruct (arg_class _ _ _ N) as (aj & NA & _).
  pose proof (through_ok _ _ _ _ _ N NA R TB) as A.
  unfold releases_ok in RO. rewrite forallb_forall in RO.
  assert (I: In (PDrop, aj) (combine (sig_params sg') al)).
  { clear - MD NA. revert j al MD NA. induction (sig_params sg') as [ | x l IH]; intros j al MD NA;
      [destruct j; discriminate | ].
    destruct al; [destruct j; discriminate | ]. destruct j; simpl in *; [left; congruence | right; eauto]. }
  specialize (RO _ I). simpl in RO. pose proof (inner_drop b) as ID.
  assert (SRC: forall c, renews sg && cle c Source = true -> allows c b -> may_drop b).
  { intros c LE AL. apply andb_true_iff in LE. destruct LE as [RN LE]. apply return_drop; auto.
    apply (le_allows _ _ _ LE AL TB). }
  destruct (class_cases (class sg vars temps false aj)) as [(i & CA) | CA].
- assert (DI: is_drop sg i || renews sg && is_source sg i = true) by (destruct CA as [CA | CA]; rewrite CA in RO; exact RO).
  apply orb_true_iff in DI. destruct DI as [DI | DI].
  2: { apply andb_true_iff in DI. destruct DI as [RN SI]. apply return_drop; auto.
       assert (A': allows (passed sg i) b) by (destruct CA as [CA | CA]; rewrite CA in A; exact A).
       unfold passed in A'. rewrite SI in A'. exact (A' TB). }
  destruct (arg_class _ _ _ N) as (aj' & NA' & _ & F). assert (aj' = aj) by congruence. subst aj'.
  assert (F': exists o', nth_error vargs i = Some (Vptr b1 o'))
    by (destruct CA as [CA | CA]; rewrite CA in F; simpl in F; eauto).
  destruct F' as (o' & F'). apply is_drop_true in DI. destruct DI as [DI SO].
  destruct (arg_inside _ _ _ _ F' R TB) as [IA | [X Y]]; [ | exfalso; eapply apart_true; eauto].
  exists i, b1, o'; auto.
- assert (LE: cle (through sg vars (class sg vars temps false aj)) Drop
              || renews sg && cle (through sg vars (class sg vars temps false aj)) Source = true).
  { destruct (class sg vars temps false aj); auto; exfalso;
      first [eapply (proj1 (CA _)); reflexivity | eapply (proj2 (CA _)); reflexivity]. }
  apply orb_true_iff in LE. destruct LE as [LE | LE]; [ | eapply SRC; eauto].
  exact (le_allows _ _ _ LE A TB).
Qed.

Lemma from_source_ok: forall b, in_source private_here sg' args m b -> T b ->
  allows (from_source sg vars temps sg' al) b.
Proof.
  intros b (j & b1 & o & CS & N & R) TB. unfold from_source.
  destruct (arg_class _ _ _ N) as (aj & NA & _). apply comes_from_cases in CS.
  destruct CS as [S | (S & RN & MD)]; rewrite S.
- rewrite NA. eapply through_ok; eauto.
- rewrite RN. pose proof (through_ok _ _ _ _ _ N NA R TB) as A.
  clear - MD NA A. revert j al MD NA. induction (sig_params sg') as [ | x l IH]; intros j al MD NA;
    [destruct j; discriminate | ].
  destruct al as [ | a l']; [destruct j; discriminate | ]. destruct j; simpl in MD, NA |- *.
  + inv MD. inv NA. apply join_allows; auto.
  + destruct x; eauto. apply join_allows; eauto.
Qed.

(** The variable that the result is written to is one of this function, or that of its own result. *)

Definition fresh_var (b: block) (d: cls) : Prop := exists x ty, e!x = Some (b, ty) /\ vars x = Some d.

Lemma call_target: forall n b o, sig_out sg' = Some n -> nth_error args n = Some (Vptr b o) ->
  o = Ptrofs.zero /\ private_here b
  /\ (exists ty att, nth_error tys n = Some (Tpointer ty att)
      /\ (forall o, Mem.perm m b o Max Nonempty -> 0 <= o < sizeof ge ty)
      /\ forall x, numbers_here b x -> numeric ge ty x)
  /\ ((exists d, fresh_var b d /\ cle (from_source sg vars temps sg' al) (flat d) = true)
      \/ (target sg vargs b /\ cle (from_source sg vars temps sg' al) Source = true)).
Proof.
  intros n b o SO NB. unfold call_ok in CO. rewrite SO in CO. rewrite !andb_true_iff in CO.
  destruct CO as [[C1 _] _]. clear CO.
  destruct (nth_error al n) as [an | ] eqn:N; [ | discriminate].
  destruct (typeof a) eqn:TA; try discriminate. simpl in CF. inv CF.
  destruct (arg_class _ _ _ NB) as (an' & N' & _ & F).
  assert (an' = an) by congruence. subst an'. apply orb_true_iff in C1. destruct C1 as [C1 | C1].
- unfold to_local in C1. destruct an; try discriminate. destruct an; try discriminate.
  destruct (vars i) as [d | ] eqn:VX; [ | discriminate].
  destruct (nth_error tys n) as [ty' | ] eqn:NT; [ | discriminate].
  destruct ty'; try discriminate. rewrite !andb_true_iff in C1. destruct C1 as [D1 D2].
  apply proj_sumbool_true in D1. subst t0.
  destruct (eval_arg' _ _ _ _ _ _ _ EA _ _ N) as (v & ty & v1 & N1 & N2 & EX & CV).
  rewrite NT in N2. inv N2. inv EX; [ | match goal with X: eval_lvalue _ _ _ _ (Eaddrof _ _) _ _ _ |- _ => inv X end].
  match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end;
    [ | match goal with X: e!_ = None |- _ => apply VARS in X; congruence end].
  apply cast_pointer in CV. subst v. rewrite NB in N1. inv N1.
  match goal with X: e!i = Some (?l, ?t) |- _ =>
    split; auto; split; [right; exists i, t; auto | ]; split;
    [exists t; eexists; split; [reflexivity | ]; split; [eapply mo_vars; eauto | ];
     intros z [Z | (y & t' & EY & NY)];
     [exfalso; eapply FRESH; [exists i, t; eauto | ]; eapply co_private; eauto; eapply co_places; eauto |
      assert (y = i) by (eapply APART; eauto); subst y; congruence] | ];
    left; exists d; split; auto; exists i, t; auto end.
- unfold to_own in C1. destruct (class sg vars temps false an); try discriminate. simpl in F.
  rewrite !andb_true_iff in C1. destruct C1 as [[C2 C1] C3]. apply is_out_true in C1.
  destruct (nth_error tys n) as [[ | | | | ty att | | | | ] | ]; try discriminate.
  destruct (nth_error _ j) as [[ | | | | ty' att' | | | | ] | ] eqn:NP; try discriminate.
  apply proj_sumbool_true in C2. subst ty'.
  destruct (co_target _ _ _ _ _ _ _ _ WC _ C1)
    as [Q | (b1 & targs & tres1 & cc1 & ty1 & a1 & N1 & P1 & TY & N2 & BD & NB1)]; [exfalso; eapply Q; eauto | ].
  rewrite F in N1. inv N1. rewrite BODY in TY. unfold type_of_function in TY. inv TY.
  rewrite NP in N2. inv N2.
  split; auto. split; [left; auto | ]. split.
  + exists ty1, att. split; auto. split. { intros o1 PE. apply BD. eapply mo_perm; eauto. eapply co_private; eauto. }
    intros z [Z | (y & t' & EY & _)]; auto.
    exfalso. eapply FRESH; [exists y, t'; eauto | ]. eapply co_private; eauto.
  + right. split; auto. exists j, Ptrofs.zero. auto.
Qed.

Lemma call_outside: forall n, sig_out sg' = Some n ->
  (forall j aj, source (sig_result sg') = Some j -> nth_error al j = Some aj ->
     cle (class sg vars temps false aj) Any = true)
  /\ match optid with Some id => cle Clean (temps id) = true | None => True end.
Proof.
  intros n SO. unfold call_ok in CO. rewrite SO in CO. rewrite !andb_true_iff in CO.
  destruct CO as [[_ C1] C2]. split; [ | destruct optid; auto].
  intros j aj S N. rewrite S, N in C1. exact C1.
Qed.

Lemma callee_called: well_called ge T private_here numbers_here fd' sg' args m.
Proof.
  constructor.
- intros b' b I. destruct (mo_points _ MO _ _ I) as (V & NP & NL).
  split; auto. split; [unfold private_here; tauto | ]. intros TB.
  destruct (classic (own_var b')) as [L | L]; [right; auto | left].
  destruct (mo_outside _ MO _ _ I TB L) as [O | [TG _]].
  + eapply co_memory; eauto.
  + apply target_private; auto.
- intros b TB. destruct (co_tracked _ _ _ _ _ _ _ _ WC _ TB) as (V & NP).
  split. eapply mo_valid; eauto. intros [X | X]; auto. eapply FRESH; eauto.
- intros b [X | X].
  + eapply mo_valid; eauto. eapply co_private; eauto.
  + destruct X as (x & ty & X). destruct (var_contents _ _ _ X) as (c & VX).
    eapply mo_vars; eauto.
- intros id b X. destruct (co_globals _ _ _ _ _ _ _ _ WC _ _ X) as (V & NT & NP).
  split. eapply mo_valid; eauto. split; auto. intros [Y | Y]; auto. eapply FRESH; eauto.
- intros i b o N. destruct (arg_class _ _ _ N) as (aj & _ & V & _). exact V.
- intros n SO. destruct (nth_error args n) as [v | ] eqn:N; [ | left; congruence].
  destruct (classic (exists b o, v = Vptr b o)) as [(b & o & ->) | NV]; [right | left; intros b o X; apply NV; inv X; eauto].
  destruct (call_target _ _ _ SO N) as (-> & PH & (ty & att & NT & BD & BN) & _).
  exists b, tys, tres, cc, ty, att. auto 8.
- intros n j b o SO SR N. destruct (call_outside _ SO) as (Z & _).
  destruct (arg_class _ _ _ N) as (aj & N1 & _ & F).
  apply (cle_fits _ _ _ _ (Z _ _ SR N1)) in F. unfold private_here. simpl in F. tauto.
- intros i b o targs0 tres0 cc0 N TY. destruct (eval_arg _ _ _ _ _ _ _ EA _ _ N) as (aj & ty & v1 & _ & N2 & _ & CV).
  exists ty. split; [congruence | eapply cast_points; eauto].
- exact (mo_numbers _ MO).
- intros b x [N | (y & ty & EY & _)]; [left; eapply co_places; eauto | right; exists y, ty; auto].
- intros i b o targs0 tres0 cc0 ty N TY NT LG. assert (targs0 = tys) by congruence. subst targs0. clear TY.
  destruct (number_arg _ _ _ _ N NT) as (aj & EX & F & OK). destruct ty; try discriminate LG. simpl in OK.
  apply (cle_fits _ _ _ _ OK) in F. simpl in F. unfold private_here. tauto.
- intros i b o targs0 tres0 cc0 ty N PB TY NT ST. assert (targs0 = tys) by congruence. subst targs0. clear TY.
  destruct (number_arg _ _ _ _ N NT) as (aj & EX & F & OK).
  assert (Q: given_struct sg (type_of_params (fn_params f)) vars temps (pointee ty) aj = true
             \/ exists q bf0, known_struct vars (pointee ty) q = true /\ eval_lvalue ge e le m q b o bf0).
  { assert (NA: cle (class sg vars temps false aj) Any = true -> False).
    { intros X. apply (cle_fits _ _ _ _ X) in F. simpl in F. unfold private_here in PB. tauto. }
    destruct ty; try discriminate ST; [destruct ty; try discriminate ST | ]; cbn [number_ok pointee] in OK |- *;
    rewrite !orb_true_iff in OK; (destruct OK as [[OK | OK] | OK]; [contradiction | left; exact OK | right]).
    - destruct aj; try discriminate OK.
      inv EX; [ | match goal with X: eval_lvalue _ _ _ _ (Eaddrof _ _) _ _ _ |- _ => inv X end]. eauto.
    - unfold known_struct in OK. destruct (part vars aj) as [[[r d] []] | ] eqn:PA; try discriminate OK.
      destruct (proj2 PARTS _ _ _ _ PA) as (PT & _).
      assert (AM: access_mode (typeof aj) = By_copy).
      { unfold alike in OK. destruct (typeof aj); try discriminate OK. auto. }
      destruct (path_value _ _ _ _ _ _ _ (or_introl AM) EX _ _ _ PT) as (bf2 & LV2).
      exists aj, bf2. split; auto. unfold known_struct. rewrite PA. exact OK. }
  destruct Q as [G | (q & bf0 & KS & LV)].
  + destruct (given_ok _ _ _ _ _ _ MO TO EX G) as [M | [(M1 & M2) M3]]; [unfold private_here in PB; tauto | ].
    split; auto. intros x X. left. auto.
  + unfold known_struct in KS. destruct (part vars q) as [[[r d] []] | ] eqn:PA; try discriminate KS.
    destruct (part_ok _ _ _ _ _ _ _ _ _ TO LV PA) as (_ & PT & W).
    destruct W as [[W1 W2] | (o0 & OE & O1 & O2 & FW & _)]; [unfold private_here in PB; tauto | ].
    pose proof (path_range ge _ _ _ _ PT). rewrite (alike_size ge _ _ KS). split; [lia | ].
    intros x NX. rewrite OE, <- Z.add_assoc. apply FW. apply (path_number _ _ _ _ _ _ PT eq_refl).
    eapply alike_number; eauto.
Qed.

Lemma call_keeps: forall v m1, respects_pointers T private_here numbers_here sg' args m v m1 ->
  memory_ok m1 /\ temps_ok m1 (set_opttemp optid v le) /\ (written_ok m -> written_ok m1).
Proof.
  intros v m1 RP. pose proof call_outside as CO1.
  assert (TG': forall b', target sg' args b' ->
      (exists d, fresh_var b' d /\ cle (from_source sg vars temps sg' al) (flat d) = true)
      \/ (target sg vargs b' /\ cle (from_source sg vars temps sg' al) Source = true)).
  { intros b' (n & o & SO & N). apply (call_target _ _ _ SO N). }
  assert (NL': forall b' x ty, target sg vargs b' -> e!x = Some (b', ty) -> False).
  { intros b' x ty TG X. eapply FRESH. exists x, ty; eauto.
    apply target_private in TG. eapply co_private; eauto. }
  split; [ | split].
- constructor.
  + intros. eapply rp_valid; eauto. eapply mo_valid; eauto.
  + intros. eapply mo_perm; eauto. eapply rp_perm; eauto. eapply mo_valid; eauto.
  + intros b' b I. destruct (rp_memory _ _ _ _ _ _ _ _ RP _ _ I) as (V & NP & _).
    unfold private_here in NP. tauto.
  + intros b' b I TB NL. destruct (rp_memory _ _ _ _ _ _ _ _ RP _ _ I) as (_ & _ & Z).
    destruct (Z TB) as [[_ O] | [TG SR]].
    * eapply mo_outside; eauto.
    * destruct (TG' _ TG) as [(d & (x & ty & X & _) & _) | [TG1 LE]]; [exfalso; apply NL; exists x, ty; auto | ].
      right. split; auto. apply (le_allows _ _ _ LE (from_source_ok _ SR TB) TB).
  + intros x b ty c X VX. destruct (mo_vars _ MO _ _ _ _ X VX) as (Y1 & Y2 & Y3).
    split. eapply rp_valid; eauto. split.
    { intros o Y. apply Y2. eapply rp_perm; eauto. }
    intros b1 I. destruct (classic (T b1)) as [TB | NT]; [ | apply allows_untracked; auto].
    destruct (rp_memory _ _ _ _ _ _ _ _ RP _ _ I) as (_ & _ & Z).
    destruct (Z TB) as [[_ O] | [TG SR]]; auto.
    destruct (TG' _ TG) as [(d & (x' & ty' & X' & VX') & LE) | [TG1 _]]; [ | exfalso; eauto].
    assert (x = x') by (eapply APART; eauto). subst x'. assert (c = d) by congruence. subst d.
    eapply cle_allows; eauto. apply from_source_ok; auto.
  + intros b x kd q TB ND PE. eapply rp_frees; eauto.
    { intros DR. apply ND. apply releases; auto. }
    eapply mo_frees; eauto.
  + exact (rp_numbers _ _ _ _ _ _ _ _ RP).
- intros id b o X. rewrite set_opttemp_get in X.
  assert (OLD: le!id = Some (Vptr b o) -> Mem.valid_block m1 b /\ fits (temps id) b o).
  { intros Y. destruct (TO _ _ _ Y). split; auto. eapply rp_valid; eauto. }
  destruct optid as [i | ]; auto. destruct (peq id i); auto. subst i. inv X.
  destruct (rp_result _ _ _ _ _ _ _ _ RP _ _ eq_refl) as (V & NP & Z). split; auto.
  unfold private_here in NP.
  destruct (sig_out sg') as [n | ] eqn:SO.
  + destruct (CO1 _ eq_refl) as (_ & LE).
    eapply cle_fits; eauto. simpl. split; [tauto | ]. split; [tauto | ].
    intros TB. destruct (Z TB). discriminate.
  + pose proof CO as CO'. unfold call_ok in CO'. rewrite SO in CO'.
    eapply cle_fits; eauto.
    assert (A: allows (from_source sg vars temps sg' al) b).
    { destruct (classic (T b)) as [TB | NT]; [ | apply allows_untracked; auto].
      apply from_source_ok; auto. apply Z; auto. }
    assert (C: flat (from_source sg vars temps sg' al) = from_source sg vars temps sg' al).
    { unfold from_source. replace (renews sg') with false by (unfold renews; rewrite SO; auto).
      destruct (source _); auto. destruct (nth_error al n); auto.
      destruct (class _ _ _ _ _); simpl; auto; unfold passed;
      try (destruct (is_source sg j), (is_lent sg j); auto).
      destruct (vars x) as [[] | ]; auto. }
    destruct (from_source sg vars temps sg' al); try discriminate C; simpl in *; tauto.
- intros WO b' b TG I TB. destruct (rp_memory _ _ _ _ _ _ _ _ RP _ _ I) as (_ & _ & Z).
  destruct (Z TB) as [[_ O] | [TG1 SR]]; [eapply WO; eauto | ].
  destruct (TG' _ TG1) as [(d & (x & ty & X & _) & _) | [_ LE]]; [exfalso; eauto | ].
  apply (le_allows _ _ _ LE (from_source_ok _ SR TB) TB).
Qed.

End CALL.

(** *** The end of the body *)

Lemma body_ends: forall m v m',
  memory_ok m -> written_ok m -> (sig_out sg = None -> sig_result sg <> ROwned) ->
  Mem.free_list m (blocks_of_env ge e) = Some m' ->
  (forall b o, v = Vptr b o -> Mem.valid_block m b
     /\ fits (match sig_out sg with None => Source | Some _ => Clean end) b o) ->
  respects_pointers T P Nu sg vargs m0 v m'.
Proof.
  intros m v m' MO WO NR FL RV. destruct (free_list_effect _ _ _ FL) as (A & X & C & D).
  assert (GONE: forall b' b, ptr_in m' b' b -> ~ own_var b').
  { intros b' b (o & ofs & q & n & PE & _) (x & ty & EX).
    destruct (var_contents _ _ _ EX) as (c & VX).
    destruct (mo_vars _ MO _ _ _ _ EX VX) as (_ & Y & _).
    eapply D; [ | | exact PE].
    - unfold blocks_of_env. apply in_map_iff. exists (x, (b', ty)). split; [reflexivity | ].
      apply PTree.elements_correct; eauto.
    - apply Y. eapply Mem.perm_max, Mem.perm_implies; [apply X; exact PE | constructor]. }
  constructor.
- intros. apply A. eapply mo_valid; eauto.
- intros. eapply mo_perm; eauto.
- intros b' b I. pose proof (GONE _ _ I) as NL. apply C in I.
  destruct (mo_points _ MO _ _ I) as (V & NP & _). split; auto. split; auto. intros TB.
  destruct (classic (target sg vargs b')) as [TG | NT].
  + right. split; auto. eapply WO; eauto.
  + left. split; auto. destruct (mo_outside _ MO _ _ I TB NL) as [O | [TG _]]; auto. contradiction.
- intros b o ->. destruct (RV _ _ eq_refl) as (V & F). split; auto.
  destruct (sig_out sg); simpl in F; split; try tauto; intros TB; tauto.
- intros. exfalso. apply NR; auto.
- intros b x k q TB ND PE. eapply leave_keeps; eauto; [ | eapply mo_frees; eauto].
  intros id ty EX. eapply FRESH. exists id, ty; eauto. eapply co_tracked; eauto.
- intros b' b x N Y. eapply (mo_numbers _ MO); [left; exact N | ]. eapply free_list_at; eauto.
Qed.

End CLASSES.

(** ** Running a body *)

Section RUN.

Variable ge: genv.

(** Honest in every run of at most [n] steps. *)

Definition plain_args (P: block -> Prop) (sg: fsig) (vargs: list val) : Prop :=
  forall j b o, nth_error vargs j = Some (Vptr b o) -> is_out sg j = false -> ~ P b.

Definition honest_for (n: nat) (fd: fundef) (x: entry) : Prop :=
  forall T P Nu k vargs m v m' j, (j <= n)%nat -> is_call_cont k ->
    runs ge k j (Callstate fd vargs k m) (Returnstate v k m') ->
    well_called ge T P Nu fd (fst x) vargs m -> (snd x = true -> plain_args P (fst x) vargs) ->
    respects_pointers T P Nu (fst x) vargs m v m'.

Variables (T P: block -> Prop) (Nu: block -> Z -> Prop) (sg: fsig) (vargs: list val) (m0: mem).
Variable vars: locals.
Variable temps: ident -> cls.
Variable callees: expr -> option (list entry).
Variables (fd: fundef) (f: function) (e: env) (K: cont) (N: nat).

Hypothesis VARS: forall x, e!x = None <-> vars x = None.
Hypothesis WC: well_called ge T P Nu fd sg vargs m0.
Hypothesis FRESH: forall b, own_var e b -> ~ Mem.valid_block m0 b.
Hypothesis APART: forall x y b tx ty, e!x = Some (b, tx) -> e!y = Some (b, ty) -> x = y.
Hypothesis PARTS: part_right ge vars temps fd.
Hypothesis SIMPLE: forall x b ty, not_struct vars x = true -> e!x = Some (b, ty) -> is_struct ty = false.
Hypothesis BODY: type_of_fundef fd = type_of_function f.
Hypothesis KC: is_call_cont K.
Hypothesis NEW: sig_out sg = None -> sig_result sg <> ROwned.

Hypothesis CALLEES: forall a l le m vf fd' tys tres cc,
  callees a = Some l -> eval_expr ge e le m a vf -> Genv.find_funct ge vf = Some fd' ->
  classify_fun (typeof a) = fun_case_f tys tres cc -> type_of_fundef fd' = Tfunction tys tres cc ->
  exists x, In x l /\ honest_for N fd' x.

Local Notation ok := (body_ok sg (type_of_params (fn_params f)) vars temps callees).
Variable vp: option ident.
Local Notation wr := (writes sg (type_of_params (fn_params f)) vars temps ge vp).
Local Notation holds := (written_in T P sg vargs m0).

Inductive cont_ok : cont -> Prop :=
  | cont_end: cont_ok K
  | cont_seq: forall s k, ok s = true -> cont_ok k -> cont_ok (Kseq s k)
  | cont_loop1: forall s1 s2 k, ok s1 = true -> ok s2 = true -> cont_ok k -> cont_ok (Kloop1 s1 s2 k)
  | cont_loop2: forall s1 s2 k, ok s1 = true -> ok s2 = true -> cont_ok k -> cont_ok (Kloop2 s1 s2 k).

Lemma cont_over: forall k, cont_ok k -> over K k.
Proof. induction 1; constructor; auto. Qed.

Lemma cont_call_cont: forall k, cont_ok k -> call_cont k = K.
Proof. induction 1; auto. apply call_cont_id; auto. Qed.

Lemma cont_is_call: forall k, cont_ok k -> is_call_cont k -> k = K.
Proof. intros k C I. inv C; auto; contradiction. Qed.

Lemma cont_inside: forall k, cont_ok k ->
  match k with
  | Kseq s k => ok s = true /\ cont_ok k
  | Kloop1 s1 s2 k | Kloop2 s1 s2 k => ok s1 = true /\ ok s2 = true /\ cont_ok k
  | Kswitch _ => False
  | _ => True
  end.
Proof. destruct 1; auto. destruct K; auto; contradiction. Qed.

(** What the rest of the function relies on. [w] is what is written when [k] continues normally, and
  [j] is what was written before the innermost loop, which is all that counts after a [break]. *)

Definition le_base (j w: written_part) : Prop := w = All \/ j = Part nil.

Fixpoint due (j w: written_part) (k: cont) : Prop :=
  match k with
  | Kseq s k => exists w1 w2, wr s w = Some w1 /\ (forall m, holds w1 m -> holds w2 m)
                  /\ le_base j w2 /\ due j w2 k
  | Kloop1 s1 s2 k | Kloop2 s1 s2 k =>
      wr s1 j <> None /\ wr s2 j <> None /\ base j = j
      /\ exists j' w, le_base j' j /\ le_base j' w /\ (forall m, holds j m -> holds w m) /\ due j' w k
  | Kswitch _ => True
  | _ => w = All
  end.

Definition jumps (s: statement) : bool := match s with Sbreak | Scontinue => true | _ => false end.

Definition written_so_far (s: statement) (k: cont) (m: mem) : Prop :=
  exists j w w1 w2, holds w m /\ le_base j w
    /\ (jumps s = false -> wr s w = Some w1) /\ (forall m, holds w1 m -> holds w2 m)
    /\ le_base j w2 /\ due j w2 k.

Lemma le_base_writes: forall j w s w1, le_base j w -> wr s w = Some w1 -> le_base j w1.
Proof. intros j w s w1 [-> | ->] W; [left; eapply writes_from_all; eauto | right; auto]. Qed.

Lemma le_base_holds: forall j w m, le_base j w -> holds w m -> holds j m.
Proof.
  intros j w m [-> | ->] H; [apply written_ok_in; auto | ].
  intros b' b x _ C. discriminate.
Qed.

Lemma base_base: forall w, base (base w) = base w.
Proof. destruct w; auto. Qed.

(** One normal step, from [s] to [s1]. *)

Lemma written_next: forall s k m s1 m1, written_so_far s k m -> jumps s = false ->
  (forall w w1, wr s w = Some w1 -> holds w m -> exists w0, holds w0 m1 /\ (w = All -> w0 = All)
     /\ exists w1', wr s1 w0 = Some w1' /\ (forall m, holds w1' m -> holds w1 m)) ->
  written_so_far s1 k m1.
Proof.
  intros s k m s1 m1 (j & w & w1 & w2 & H & LB & W & IMP & LB2 & D) JU ST.
  destruct (ST _ _ (W JU) H) as (w0 & H0 & A0 & w1' & W1 & IMP1).
  exists j, w0, w1', w2. split; auto. split.
  { destruct LB as [-> | ->]; [left; auto | right; auto]. }
  split; auto.
Qed.

(** The normal end of a statement, before [s]. *)

Lemma written_pop: forall s k m, written_so_far Sskip (Kseq s k) m -> written_so_far s k m.
Proof.
  intros s k m (j & w & w1 & w2 & H & LB & W & IMP & LB2 & w3 & w4 & D1 & D2 & D3 & D4). specialize (W eq_refl). inv W.
  exists j, w2, w3, w4. auto 8.
Qed.

Lemma written_skip_loop: forall s1 s2 k k' s m, written_so_far s k' m ->
  k' = Kloop1 s1 s2 k \/ k' = Kloop2 s1 s2 k ->
  written_so_far s2 (Kloop2 s1 s2 k) m /\ written_so_far Sskip k m
  /\ written_so_far (Sloop s1 s2) k m.
Proof.
  intros s1 s2 k k' s m (j & w & w1 & w2 & H & LB & _ & _ & _ & D) KK.
  assert (D': due j w2 (Kloop1 s1 s2 k)) by (destruct KK; subst; exact D). clear D. simpl in D'.
  destruct D' as (N1 & N2 & BB & j' & w' & LJ' & LJ & IJ & D).
  destruct (wr s1 j) as [x1 | ] eqn:W1; [ | congruence]. destruct (wr s2 j) as [x2 | ] eqn:W2; [ | congruence].
  assert (HJ: holds j m) by (eapply le_base_holds; eauto).
  assert (RJ: le_base j j) by (destruct j as [ | []]; [left | right | inv BB]; auto).
  split; [ | split].
- exists j, j, x2, x2. split; auto. split; auto. split; auto. split; auto. split; [eapply le_base_writes; eauto | ].
  simpl. rewrite W1, W2. split; [discriminate | ]. split; [discriminate | ]. eauto 8.
- exists j', w', w', w'. simpl. auto 8.
- exists j', j, j, w'. split; auto. split; [exact LJ' | ]. split; [ | auto]. intros _. simpl. rewrite BB, W1, W2. auto.
Qed.

Lemma written_enter_loop: forall s1 s2 k m, written_so_far (Sloop s1 s2) k m ->
  written_so_far s1 (Kloop1 s1 s2 k) m.
Proof.
  intros s1 s2 k m (j & w & w1 & w2 & H & LB & W & IMP & LB2 & D). specialize (W eq_refl). simpl in W.
  destruct (wr s1 (base w)) as [x1 | ] eqn:W1; [ | discriminate].
  destruct (wr s2 (base w)) as [x2 | ] eqn:W2; inv W.
  assert (HB: holds (base w) m) by (apply written_base; auto).
  assert (RB: le_base (base w) (base w)) by (destruct w; [left | right]; auto).
  exists (base w), (base w), x1, x1. split; auto. split; auto. split; auto. split; auto.
  split; [eapply le_base_writes; eauto | ].
  simpl. rewrite W1, W2, base_base. split; [discriminate | ]. split; [discriminate | ]. split; auto.
  exists j, w2. split; auto. destruct LB as [-> | ->]; [left | right]; auto.
Qed.

Lemma written_jump: forall s0 s k m, written_so_far s0 (Kseq s k) m -> jumps s0 = true -> written_so_far s0 k m.
Proof.
  intros s0 s k m (j & w & w1 & w2 & H & LB & _ & _ & LB2 & w3 & w4 & D1 & D2 & D3 & D4) JU.
  exists j, w, w4, w4. split; auto. split; auto. split; [congruence | ]. auto.
Qed.

Lemma written_return: forall a k m, written_so_far (Sreturn a) k m -> written_ok T P sg vargs m0 m.
Proof.
  intros a k m (j & w & w1 & w2 & H & _ & W & _). specialize (W eq_refl). simpl in W.
  destruct w; [exact H | discriminate].
Qed.

(** [vp] still has the value of the argument. *)

Definition param_kept (le: temp_env) : Prop :=
  forall x, vp = Some x -> forall b, target sg vargs b -> exists o, le!x = Some (Vptr b o).

Theorem body_runs: forall n, (n <= N)%nat -> forall s k le m v m',
  runs ge K n (State f s k e le m) (Returnstate v K m') ->
  ok s = true -> cont_ok k ->
  memory_ok ge T P sg vargs m0 vars e Nu m -> temps_ok T P sg vargs m0 temps e m le ->
  param_kept le -> written_so_far s k m ->
  respects_pointers T P Nu sg vargs m0 v m'.
Proof.
  induction n as [n IH] using (well_founded_induction lt_wf).
  intros LN s k le m v m' R OK CK MO TO PK WO. inv R.
  match goal with X: step2 _ _ _ _ |- _ => rename X into ST end.
  match goal with X: runs _ _ _ _ _ |- _ => rename X into R end.
  assert (GO: forall s1 k1 le1 m1, s2 = State f s1 k1 e le1 m1 ->
    ok s1 = true -> cont_ok k1 ->
    memory_ok ge T P sg vargs m0 vars e Nu m1 -> temps_ok T P sg vargs m0 temps e m1 le1 ->
    param_kept le1 -> written_so_far s1 k1 m1 ->
    respects_pointers T P Nu sg vargs m0 v m').
  { intros. subst s2. eapply IH; eauto; lia. }
  assert (END: forall v1 m1, s2 = Returnstate v1 K m1 -> written_ok T P sg vargs m0 m ->
    Mem.free_list m (blocks_of_env ge e) = Some m1 ->
    (forall b o, v1 = Vptr b o -> Mem.valid_block m b
      /\ fits T P sg vargs m0 e (match sig_out sg with None => Source | Some _ => Clean end) b o) ->
    respects_pointers T P Nu sg vargs m0 v m').
  { intros v1 m1 -> WK FL RV. apply runs_returned in R. inv R.
    eapply body_ends; eauto. }
  unfold step2 in ST. inv ST; simpl in OK; try discriminate.
- (* assignment *)
  apply andb_true_iff in OK. destruct OK as [OK SPA].
  edestruct assign_keeps as (A & B & C);
    [exact VARS | exact WC | exact FRESH | exact APART | exact PARTS | exact SIMPLE | exact BODY | exact MO | exact TO | eauto .. | ].
  eapply GO; eauto. eapply written_next; [exact WO | reflexivity | ]. simpl. intros w w1 W HW. inv W.
  exists (add_store sg (type_of_params (fn_params f)) vars temps ge a1 w). split.
  { eapply store_written; [exact VARS | exact WC | exact FRESH | exact APART | exact PARTS | exact SIMPLE | exact BODY | reflexivity | exact MO | exact TO | eauto ..]. }
  split; [intros ->; reflexivity | ]. eauto.
- (* set *)
  eapply GO; eauto.
  + intros i b o X. rewrite PTree.gsspec in X. destruct (peq i id); auto.
    inv X. match goal with X: eval_expr _ _ _ _ _ _ |- _ =>
      destruct (proj1 (class_ok ge T P sg vargs m0 vars temps e VARS Nu fd WC FRESH APART PARTS m le MO TO) _ _ X _ _ eq_refl) end.
    split; auto. eapply cle_fits; eauto.
  + destruct WO as (j & w & w1 & w2 & _ & _ & W & _). specialize (W eq_refl). simpl in W.
    destruct (may_set vp id) eqn:MS; [ | discriminate]. intros x E. rewrite PTree.gso; auto.
    unfold may_set in MS. rewrite E in MS. intros <-. rewrite Pos.eqb_refl in MS. discriminate.
  + eapply written_next; [exact WO | reflexivity | ]. simpl. intros w w1 W HW.
    destruct (may_set vp id); inv W. exists w1. eauto 6.
- (* call *)
  apply andb_true_iff in OK. destruct OK as [NKO OK].
  destruct (callees a) as [l | ] eqn:CE; [ | discriminate].
  edestruct CALLEES as ([sg' h] & IN & HF); eauto.
  rewrite forallb_forall in OK. specialize (OK _ IN). simpl in OK.
  rewrite !andb_true_iff in OK. destruct OK as [[OK AO] RO].
  destruct (runs_split ge K _ _ _ _ R optid f e le k) as (n1 & n2 & v1 & m1 & R1 & R2 & LEN).
  { apply cont_over; auto. } { constructor. }
  assert (RP: respects_pointers T (private_here P e) (numbers_here ge e Nu) sg' vargs0 m v1 m1).
  { eapply HF; [ | | exact R1 | | ]. lia. exact I. simpl. eapply callee_called; eauto.
    intros HE. simpl in HE. subst h. unfold args_ok in AO. simpl in AO.
    rewrite forallb_forall in AO. intros j b o NA NO.
    edestruct arg_class as (aj & N1 & _ & F1);
      [exact VARS | exact WC | exact FRESH | exact APART | exact PARTS | exact MO | exact TO | eauto | exact NA | ].
    assert (I: In (j, aj) (combine (seq O (length al)) al)).
    { eapply in_combine; [ | exact N1]. rewrite nth_error_seq.
      replace (Nat.ltb j (length al)) with true; auto. symmetry. apply Nat.ltb_lt. apply nth_error_Some. congruence. }
    apply AO in I. simpl in I. unfold is_out in NO. simpl in NO. rewrite NO in I. simpl in I. rename I into N1'. clear N1. rename N1' into N1. apply (cle_fits _ _ _ _ _ _ _ _ _ _ N1) in F1.
    unfold private_here. simpl in F1. tauto. }
  edestruct (call_keeps ge T P sg vargs m0 vars temps e) with (m := m) (le := le) as (A & B & C); eauto.
  destruct (runs_return _ _ _ _ _ _ _ _ _ _ _ _ R2 (cont_over _ CK)) as (n3 & -> & X3).
  eapply IH; [ | | exact X3 | | | | | | ]; eauto; try lia.
  + destruct WO as (j & w & w1 & w2 & _ & _ & W & _). specialize (W eq_refl). simpl in W.
    destruct optid as [i | ]; auto. destruct (may_set vp i) eqn:MS; [ | discriminate].
    intros x E. simpl. rewrite PTree.gso; auto.
    unfold may_set in MS. rewrite E in MS. intros <-. rewrite Pos.eqb_refl in MS. discriminate.
  + eapply written_next; [exact WO | reflexivity | ]. simpl. intros w w1 W HW.
    destruct (match optid with Some id => may_set vp id | None => true end); inv W.
    exists (base w). split. { destruct w; [apply C; exact HW | intros b' b x _ Y; discriminate]. }
    split; [intros ->; reflexivity | eauto].
- (* sequence *)
  apply andb_true_iff in OK. destruct OK as [O1 O2].
  eapply GO; eauto. constructor; auto.
  destruct WO as (j & w & w1 & w2 & H1 & H2 & W & H4 & H5 & H6). specialize (W eq_refl). simpl in W.
  destruct (wr s1 w) as [w3 | ] eqn:W1; [ | discriminate].
  exists j, w, w3, w3. split; auto. split; auto. split; auto. split; auto.
  split; [eapply le_base_writes; [exact H2 | exact W1] | ].
  exists w1, w2. auto.
- apply cont_inside in CK; decompose [and] CK; clear CK. eapply GO; eauto. apply written_pop; auto.
- apply cont_inside in CK; decompose [and] CK; clear CK. eapply GO; eauto. eapply written_jump; eauto.
- apply cont_inside in CK; decompose [and] CK; clear CK. eapply GO; eauto. eapply written_jump; eauto.
- (* if *)
  apply andb_true_iff in OK. destruct OK as [O1 O2].
  eapply GO; eauto. destruct b; auto.
  eapply written_next; [exact WO | reflexivity | ]. simpl. intros w w1 W HW.
  destruct (wr s1 _) as [x1 | ] eqn:W1; [ | discriminate].
  destruct (wr s0 _) as [x2 | ] eqn:W2; inv W.
  assert (NO: forall c, tested vp a = Some c -> c <> b -> written_ok T P sg vargs m0 m).
  { intros c TE NE b' b0 TG. exfalso. apply NE. symmetry.
    eapply tested_ok; eauto. }
  exists (match tested vp a with Some c => if Bool.eqb c b then w else All | None => w end). split; [ | split].
  + destruct (tested vp a) as [c | ]; auto. destruct (Bool.eqb c b) eqn:Q; auto.
    apply (NO c); auto. intros ->. rewrite eqb_reflx in Q. discriminate.
  + intros ->. destruct (tested vp a) as [c | ]; auto. destruct (Bool.eqb c b); auto.
  + destruct b.
    * exists x1. split; [ | intros; apply written_meet; auto].
      rewrite <- W1. destruct (tested vp a) as [[] | ]; auto.
    * exists x2. split; [ | intros; apply written_meet; auto].
      rewrite <- W2. destruct (tested vp a) as [[] | ]; auto.
- (* loop *)
  apply andb_true_iff in OK. destruct OK as [O1 O2].
  eapply GO; eauto. constructor; auto. apply written_enter_loop; auto.
- apply cont_inside in CK; decompose [and] CK; clear CK. eapply GO; eauto. constructor; auto.
  eapply written_skip_loop; eauto.
- apply cont_inside in CK; decompose [and] CK; clear CK. eapply GO; eauto.
  eapply written_skip_loop; eauto.
- apply cont_inside in CK; decompose [and] CK; clear CK. eapply GO; eauto.
  simpl. apply andb_true_iff; auto. eapply written_skip_loop; eauto.
- apply cont_inside in CK; decompose [and] CK; clear CK. eapply GO; eauto.
  eapply written_skip_loop; eauto.
- (* return *)
  eapply END; eauto. rewrite (cont_call_cont _ CK). reflexivity.
  eapply written_return; eauto. intros; discriminate.
- eapply END; eauto. rewrite (cont_call_cont _ CK). reflexivity. eapply written_return; eauto.
  intros b o ->. match goal with X: sem_cast _ _ _ _ = _ |- _ => apply cast_ptr in X; subst end.
  match goal with X: eval_expr _ _ _ _ _ _ |- _ =>
    destruct (proj1 (class_ok ge T P sg vargs m0 vars temps e VARS Nu fd WC FRESH APART PARTS m le MO TO) _ _ X _ _ eq_refl) end.
  split; auto. eapply cle_fits; eauto.
- (* the end of the body *)
  assert (k = K) by (apply cont_is_call; auto). subst k.
  eapply END; eauto; [ | intros; discriminate].
  destruct WO as (j & w & w1 & w2 & H1 & H2 & W & H4 & H5 & H6). specialize (W eq_refl). inv W.
  assert (w2 = All) by (destruct K; try contradiction; exact H6). subst w2. apply (H4 _ H1).
- apply cont_inside in CK. contradiction.
- apply cont_inside in CK. contradiction.
Qed.

End RUN.

(** ** The whole program *)

(** The signatures of the functions that [a] may be: the one it names, or all those of
  its type. [None] if one of them has no signature. *)

Definition functions_of (p: program) (ty: type) : list ident :=
  flat_map (fun x => match snd x with
                     | Gfun fd => if type_eq (type_of_fundef fd) ty then fst x :: nil else nil
                     | _ => nil end) (prog_defs p).

Definition table := ident -> option entry.

Fixpoint signatures (tab: table) (l: list ident) : option (list entry) :=
  match l with
  | nil => Some nil
  | id :: l => match tab id, signatures tab l with
               | Some sg, Some r => Some (sg :: r) | _, _ => None end
  end.

Definition callees_in (tab: table) (p: program) (vars: ident -> option cls) (a: expr)
    : option (list entry) :=
  match a with
  | Evar id (Tfunction _ _ _) => match vars id with None => signatures tab (id :: nil) | _ => None end
  | _ => match classify_fun (typeof a) with
         | fun_case_f tys tres cc => signatures tab (functions_of p (Tfunction tys tres cc))
         | _ => None end
  end.

(** *** Finding the classes

  Nothing is proved about this part: [body_ok] checks what it finds. *)

Definition classes := PTree.t cls.

Definition raise_class (id: ident) (c: cls) (t: classes) : classes :=
  PTree.set id (join c (match t!id with Some d => d | None => Clean end)) t.

Definition get_vars (st: classes * classes) (id: ident) : option cls := (fst st)!id.
Definition get_temp (st: classes * classes) (id: ident) : cls :=
  match (snd st)!id with Some c => c | None => Clean end.

Definition not_a_struct (l: list (ident * type)) (x: ident) : bool :=
  forallb (fun y => negb (Pos.eqb x (fst y)) || negb (is_struct (snd y))) l.

Definition known (ce: composite_env) (f: function) (st: classes * classes) : locals :=
  mk_locals (get_vars st) (not_a_struct (fn_vars f))
    (find_part ce (type_of_params (fn_params f)) (get_temp st)) (numbers_only ce 20).

Section INFER.

Variable sg: fsig.
Variable helper: bool.
Variable ce: composite_env.
Variable f: function.
Variable callees: (ident -> option cls) -> expr -> option (list entry).


Definition infer_call (optid: option ident) (al: list expr) (st: classes * classes) (x: entry) :=
  let sg' := fst x in
  let c := from_source sg (known ce f st) (get_temp st) sg' al in
  match sig_out sg' with
  | None => match optid with Some id => (fst st, raise_class id c (snd st)) | None => st end
  | Some n => match nth_error al n with
              | Some (Eaddrof (Evar x _) _) => (raise_class x c (fst st), snd st)
              | _ => st end
  end.

Fixpoint infer (s: statement) (st: classes * classes) : classes * classes :=
  match s with
  | Sset id a => (fst st, raise_class id (class sg (known ce f st) (get_temp st) false a) (snd st))
  | Sassign a1 a2 =>
      match class sg (known ce f st) (get_temp st) true a1 with
      | Local x => (raise_class x (flat (stored sg (type_of_params (fn_params f)) (known ce f st) (get_temp st) (typeof a1) a2)) (fst st), snd st)
      | _ => st
      end
  | Scall optid a al =>
      match callees (get_vars st) a with
      | Some l => fold_left (infer_call optid al) l st | None => st end
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => infer s2 (infer s1 st)
  | _ => st
  end.

Fixpoint infer_params (j: nat) (l: list (ident * type)) (t: classes) : classes :=
  match l with
  | nil => t
  | (id, ty) :: l =>
      let c := if negb (may_point ty) || is_long ty then Clean else if is_source sg j && (plain sg helper j || match sig_out sg, source (sig_result sg) with Some _, Some _ => true | _, _ => false end)
               then Source else if plain sg helper j
               then (if is_drop sg j then Drop else if is_lent sg j then Lent else Any) else At j in
      infer_params (S j) l (PTree.set id c t)
  end.

Definition infer_function : classes * classes :=
  let st0 := (fold_left (fun t x => PTree.set (fst x) Clean t) (fn_vars f) (PTree.empty cls),
              infer_params O (fn_params f) (PTree.empty cls)) in
  Nat.iter 5 (infer (fn_body f)) st0.

End INFER.

(** *** The check of a function, and of a table of signatures *)

Definition out_param (sg: fsig) (f: function) : option ident :=
  match sig_out sg with
  | Some n => option_map fst (nth_error (fn_params f) n)
  | None => None
  end.

Definition fully_written (sg: fsig) (vars: locals) (temps: ident -> cls)
    (p: program) (f: function) : bool :=
  let ps := type_of_params (fn_params f) in
  let ce := prog_comp_env p in
  writes_all sg ps vars temps ce (out_param sg f) (fn_body f)
  || writes_all sg ps vars temps ce None (fn_body f).

Definition function_ok (tab: table) (p: program) (x: entry) (f: function) : bool :=
  let (sg, helper) := x in
  let st := infer_function sg helper (prog_comp_env p) f (callees_in tab p) in
  let vars := known (prog_comp_env p) f st in
  let temps := get_temp st in
  body_ok sg (type_of_params (fn_params f)) vars temps (callees_in tab p vars) (fn_body f)
  && params_checked sg helper temps O (fn_params f)
  && fully_written sg vars temps p f
  && match sig_result sg, sig_out sg with ROwned, None => false | _, _ => true end
  && forallb (fun x => match vars (fst x) with Some _ => true | None => false end) (fn_vars f)
  && forallb (fun x => existsb (fun y => Pos.eqb (fst x) (fst y)) (fn_vars f)) (PTree.elements (fst st)).

(** Functions of the table that remain assumptions: those without a body, except [malloc]
  and [free]. *)

Definition definition_ok (tab: table) (p: program) (x: ident * globdef fundef type) : bool :=
  match snd x, tab (fst x) with
  | Gfun fd, Some (sg, h) =>
      match fd with
      | Internal f => function_ok tab p (sg, h) f
      | External EF_malloc _ _ _ => proj_sumbool (fsig_eq sg malloc_sig)
      | External EF_free _ _ _ => proj_sumbool (fsig_eq sg free_sig)
      | External _ _ _ _ => true
      end
  | _, _ => true
  end.

(** Functions in [assumed] are not checked. *)

Definition ok_except (assumed: ident -> bool) (tab: table) (p: program) : bool :=
  forallb (fun x => assumed (fst x) || definition_ok tab p x) (prog_defs p).

Definition bodies_ok : table -> program -> bool := ok_except (fun _ => false).

Definition is_library (fd: fundef) : bool :=
  match fd with
  | Internal _ | External EF_malloc _ _ _ | External EF_free _ _ _ => false
  | _ => true
  end.

Definition unknown (tab: table) (p: program) : list ident :=
  flat_map (fun x => match snd x, tab (fst x) with
                     | Gfun fd, Some _ => if is_library fd then fst x :: nil else nil
                     | _, _ => nil end) (prog_defs p).

(** What is still assumed. *)

Definition honest_except (assumed: ident -> bool) (tab: table) (p: program) : Prop :=
  forall id fd x, In (id, Gfun fd) (prog_defs p) -> tab id = Some x ->
    assumed id || is_library fd = true -> honest_function (globalenv p) fd (fst x).

Definition library_honest : table -> program -> Prop := honest_except (fun _ => false).

(** *** Its proof *)

Lemma signatures_in: forall tab l r id, signatures tab l = Some r -> In id l ->
  exists sg, tab id = Some sg /\ In sg r.
Proof.
  induction l as [ | i l]; simpl; intros r id S I; [contradiction | ].
  destruct (tab i) as [sg | ] eqn:T; [ | discriminate].
  destruct (signatures tab l) as [r' | ]; [ | discriminate]. inv S.
  destruct I as [-> | I]; [exists sg; simpl; auto | ].
  destruct (IHl _ _ eq_refl I) as (sg' & A & B). exists sg'; simpl; auto.
Qed.

Lemma callees_found: forall tab p vars e, (forall x, e!x = None <-> vars x = None) ->
  forall a l le m vf fd tys tres cc,
  callees_in tab p vars a = Some l -> eval_expr (globalenv p) e le m a vf ->
  Genv.find_funct (globalenv p) vf = Some fd ->
  classify_fun (typeof a) = fun_case_f tys tres cc -> type_of_fundef fd = Tfunction tys tres cc ->
  exists id sg, In (id, Gfun fd) (prog_defs p) /\ tab id = Some sg /\ In sg l.
Proof.
  intros * V * C EV FF CF TF.
  assert (BYTYPE: signatures tab (functions_of p (Tfunction tys tres cc)) = Some l ->
    exists id sg, In (id, Gfun fd) (prog_defs p) /\ tab id = Some sg /\ In sg l).
  { intros S. destruct vf; try discriminate. simpl in FF.
    destruct (Ptrofs.eq_dec i Ptrofs.zero); [ | discriminate].
    destruct (Genv.find_funct_ptr_inversion p _ FF) as (id & I).
    destruct (signatures_in _ _ _ id S) as (sg & A & B); [ | eauto].
    apply in_flat_map. exists (id, Gfun fd). split; auto. simpl. rewrite TF.
    destruct (type_eq _ _); [left; auto | congruence]. }
  unfold callees_in in C.
  destruct a; try (rewrite CF in C; apply BYTYPE; exact C).
  destruct t; try (rewrite CF in C; apply BYTYPE; exact C).
  clear BYTYPE CF.
  destruct (vars i) eqn:VX; [discriminate | ].
  destruct (signatures_in _ _ _ i C) as (sg & A & B); [simpl; auto | ].
  exists i, sg. split; auto. apply V in VX.
  inv EV. match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end; [congruence | ].
  match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end; try discriminate.
  simpl in FF. rewrite dec_eq_true in FF. apply (in_prog_defmap (program_of_program p)).
  apply Genv.find_def_symbol. exists loc; split; auto. apply Genv.find_funct_ptr_iff; auto.
Qed.

Lemma alloc_names: forall ge e m vars e' m', alloc_variables ge e m vars e' m' ->
  forall x, e'!x = None <-> (e!x = None /\ ~ In x (var_names vars)).
Proof.
  induction 1; simpl; intros x; [tauto | ]. rewrite IHalloc_variables, PTree.gsspec.
  destruct (peq x id); [subst | ]; split; try tauto; intros (A & B); try discriminate;
  try tauto; try (exfalso; apply B; auto; fail).
  split; auto. intros [C | C]; auto.
Qed.

Lemma alloc_types: forall ge e m vars e' m', alloc_variables ge e m vars e' m' ->
  forall x b ty, e'!x = Some (b, ty) -> e!x = Some (b, ty) \/ In (x, ty) vars.
Proof.
  induction 1; simpl; intros x b ty0 X; auto. destruct (IHalloc_variables _ _ _ X) as [Y | Y]; auto.
  rewrite PTree.gsspec in Y. destruct (peq x id); auto. inv Y. auto.
Qed.

(** What the check knows of the parts of variables is right. *)

Lemma known_right: forall ge f st fd, type_of_fundef fd = type_of_function f ->
  part_right ge (known ge f st) (get_temp st) fd.
Proof.
  intros ge f st fd BODY. split. { intros ty x. apply numbers_only_ok. }
  intros a r d ex PA. unfold known, part, find_part in PA.
  destruct (path ge a) as [[[r0 d0] ex0] | ]; [ | discriminate].
  destruct (root_known _ _ r0) eqn:RK; inv PA. split; auto. unfold root_known in RK.
  apply andb_true_iff in RK. destruct RK as [ST RK]. split; auto.
  destruct r; try discriminate; eauto. destruct r; try discriminate.
  destruct (get_temp st i) eqn:TA; try discriminate.
  destruct (nth_error _ j) as [[ | | | | ty' att | | | | ] | ] eqn:NT; try discriminate.
  apply proj_sumbool_true in RK. subst ty'. right. unfold type_of_function in BODY. eauto 12.
Qed.

Lemma alloc_facts: forall ge T P Nu fd sg vargs m0 vars e m1,
  well_called ge T P Nu fd sg vargs m0 ->
  alloc_variables ge empty_env m0 vars e m1 -> list_norepet (var_names vars) ->
  (forall b, own_var e b -> ~ Mem.valid_block m0 b)
  /\ (forall x y b tx ty, e!x = Some (b, tx) -> e!y = Some (b, ty) -> x = y)
  /\ (forall b, Mem.valid_block m0 b -> Mem.valid_block m1 b)
  /\ (forall b x q, Mem.valid_block m0 b -> Mem.perm m1 b x Max q -> Mem.perm m0 b x Max q)
  /\ (forall b' b, ptr_in m1 b' b -> ptr_in m0 b' b)
  /\ (forall x b ty, e!x = Some (b, ty) -> Mem.valid_block m1 b
      /\ (forall o, Mem.perm m1 b o Max Nonempty -> 0 <= o < sizeof ge ty)
      /\ forall b1, ~ ptr_in m1 b b1).
Proof.
  intros * WC AL ND.
  destruct (alloc_entered ge (fun _ => None) (mk_homes (fun _ => None) (fun _ _ => False)) m0 O (fun _ => true)
              _ _ _ _ _ AL ND) with (H := mk_homes (fun _ => None) (fun _ _ => False)) as (H' & EN).
  { intros. apply PTree.gempty. }
  { constructor.
    - intros b' b I. destruct (co_memory _ _ _ _ _ _ _ _ WC _ _ I) as (V & _). split; auto.
      split. intros (d & i & X); discriminate. intros X. exfalso. apply X; auto.
    - intros b X. exfalso. apply X; auto.
    - intros id b ty X. unfold empty_env in X. rewrite PTree.gempty in X. discriminate.
    - intros b X. contradiction.
    - apply unchanged_refl.
    - auto.
    - intros b' b x [].
    - intros b x [].
    - intros id b ty x X. unfold empty_env in X. rewrite PTree.gempty in X. discriminate. }
  destruct EN as [E1 E2 E3 E4 U E6 _ _ _]. destruct U as [U1 U2 _].
  assert (FR: forall b, own_var e b -> ~ Mem.valid_block m0 b).
  { intros b (x & ty & X) V. destruct (U1 _ V) as (_ & _ & Y). destruct (E3 _ _ _ X) as (Z & _).
    simpl in Y. congruence. }
  repeat split; auto.
- intros x y b tx ty X Y. destruct (E3 _ _ _ X) as (X1 & _). destruct (E3 _ _ _ Y) as (Y1 & _).
  congruence.
- intros b V. apply U1; auto.
- destruct (E3 _ _ _ H) as (X1 & _). eapply E4. congruence.
- destruct (E3 _ _ _ H) as (_ & X2 & _). eapply X2; eauto.
- destruct (E3 _ _ _ H) as (_ & X2 & _). eapply X2; eauto.
- intros b1. eapply E3; eauto.
Qed.

Lemma param_type: forall l i x t, nth_error l i = Some (x, t) -> nth_error (type_of_params l) i = Some t.
Proof. induction l as [ | [y s] l]; intros [ | i] x t N; simpl in *; try discriminate; eauto. inv N; auto. Qed.

Section TABLE.

Variables (tab: table) (p: program).
Let ge := globalenv p.

Lemma params_fit: forall T P Nu fd sg helper vargs m0 temps e m,
  well_called ge T P Nu fd sg vargs m0 -> (helper = true -> plain_args P sg vargs) ->
  (forall b, own_var e b -> ~ Mem.valid_block m0 b) ->
  (forall b, Mem.valid_block m0 b -> Mem.valid_block m b) ->
  forall params j rest le0 le,
  (forall i x t b o, nth_error params i = Some (x, t) -> nth_error vargs (j + i) = Some (Vptr b o) ->
     may_point t = true) ->
  (forall i x t b o, is_long t = true -> nth_error params i = Some (x, t) ->
     nth_error vargs (j + i) = Some (Vptr b o) -> ~ T b /\ ~ P b) ->
  params_checked sg helper temps j params = true ->
  bind_parameter_temps params rest le0 = Some le ->
  (forall i, nth_error rest i = nth_error vargs (j + i)) ->
  temps_ok T P sg vargs m0 temps e m le0 -> temps_ok T P sg vargs m0 temps e m le.
Proof.
  intros * WC PA FR VA. induction params as [ | [id ty] params]; simpl; intros j rest le0 le SM NU PC BP N TO.
- destruct rest; inv BP. auto.
- destruct rest as [ | v rest]; [discriminate | ]. apply andb_true_iff in PC. destruct PC as [P1 P2].
  eapply IHparams; eauto.
  { intros i x t b o X Y. apply (SM (S i) x t b o); auto. rewrite <- Y. f_equal. lia. }
  { intros i x t b o LG X Y. apply (NU (S i) x t b o); auto. rewrite <- Y. f_equal. lia. }
  { intros i. replace (S j + i)%nat with (j + S i)%nat by lia. rewrite <- N. reflexivity. }
  intros i b o X. rewrite PTree.gsspec in X. destruct (peq i id); [ | apply TO; auto].
  inv X. assert (A: nth_error vargs j = Some (Vptr b o)).
  { rewrite <- (Nat.add_0_r j). rewrite <- N. reflexivity. }
  split. { apply VA. eapply co_args; eauto. }
  assert (NL: ~ own_var e b) by (intros L; eapply FR; eauto; eapply co_args; eauto).
  assert (SM': may_point ty = true).
  { apply (SM O id ty b o); auto. rewrite Nat.add_0_r. auto. }
  assert (PL: plain sg helper j = true -> ~ P b).
  { intros X. unfold plain in X. apply andb_true_iff in X. destruct X as [X1 X2].
    eapply PA; eauto. destruct (is_out sg j); auto; discriminate. }
  unfold param_ok in P1. rewrite SM' in P1. cbn [negb orb] in P1. rewrite !orb_true_iff in P1. destruct P1 as [[[[[P1 | P1] | P1] | P1] | P1] | P1].
  + apply andb_true_iff in P1. destruct P1 as [LG P1].
    destruct (NU _ _ _ _ _ ltac:(exact LG) (eq_refl : nth_error ((id, ty) :: params) O = _) ltac:(rewrite Nat.add_0_r; exact A)) as [Q1 Q2].
    eapply cle_fits; [exact P1 | ]. simpl. auto.
  + eapply cle_fits; [exact P1 | exact A].
  + rewrite !andb_true_iff in P1. destruct P1 as [[S1 S2] S3].
    eapply cle_fits; eauto. simpl. split.
    { apply orb_true_iff in S2. destruct S2 as [S2 | S2]; [eapply PL; eauto | ].
      destruct (sig_out sg) as [n | ] eqn:SO; [ | discriminate].
      destruct (source (sig_result sg)) as [j' | ] eqn:SR; [ | discriminate].
unfold is_source, comes_from in S1. rewrite SR in S1.
      apply Nat.eqb_eq in S1. subst j'. eapply co_source; eauto. }
    split; auto. intros _. exists j, b, o. auto.
  + rewrite !andb_true_iff in P1. destruct P1 as [[S1 S2] S3]. apply is_drop_true in S1.
    eapply cle_fits; eauto. simpl. split; [eapply PL; eauto | ].
    split; auto. intros _. exists j, b, o. tauto.
  + rewrite !andb_true_iff in P1. destruct P1 as [[S1 S2] S3]. apply is_lent_true in S1.
    destruct S1 as [(md & S1 & S4) _].
    eapply cle_fits; eauto. simpl. split; [eapply PL; eauto | ].
    split; auto. intros _. exists j, md, b, o. auto.
  + apply andb_true_iff in P1. destruct P1 as [S1 S2].
    eapply cle_fits; eauto. simpl. auto.
Qed.

Lemma bind_other: forall params vargs le0 le x,
  bind_parameter_temps params vargs le0 = Some le -> ~ In x (var_names params) -> le!x = le0!x.
Proof.
  induction params as [ | [y ty] l IH]; intros [ | v vl] le0 le x B NI; simpl in B; try discriminate; [congruence | ].
  rewrite (IH _ _ _ _ B). apply PTree.gso. intros ->. apply NI. left; auto. intros I. apply NI. right; auto.
Qed.

Lemma bind_param: forall params vargs le0 le n x ty,
  bind_parameter_temps params vargs le0 = Some le -> list_norepet (var_names params) ->
  nth_error params n = Some (x, ty) -> le!x = nth_error vargs n.
Proof.
  induction params as [ | [y s] l IH]; intros [ | v vl] le0 le n x ty B NR N; simpl in B;
  try (destruct n; discriminate); try discriminate.
  inv NR. destruct n; simpl in N |- *; [ | eapply IH; eauto].
  inv N. rewrite (bind_other _ _ _ _ _ B); auto. apply PTree.gss.
Qed.

Lemma body_honest: forall N x f,
  (forall id fd x, In (id, Gfun fd) (prog_defs p) -> tab id = Some x -> honest_for ge N fd x) ->
  function_ok tab p x f = true -> honest_for ge (S N) (Internal f) x.
Proof.
  intros N [sg helper] f IH OK T P Nu k vargs m v m' j LJ KC R WC PA. simpl in WC, PA |- *.
  unfold function_ok in OK. set (st := infer_function sg helper (prog_comp_env p) f (callees_in tab p)) in *.
  set (vars := known (prog_comp_env p) f st) in *. set (temps := get_temp st) in *.
  rewrite !andb_true_iff in OK. destruct OK as [[[[[O1 O2] O3] O4] O5] O6].
  inv R. match goal with X: step2 _ _ _ _ |- _ => unfold step2 in X; inv X end.
  match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end.
  match goal with X: alloc_variables _ _ _ _ _ _ |- _ => rename X into AL end.
  destruct (alloc_facts _ _ _ _ _ _ _ _ _ _ _ WC AL) as (FR & AP & VA & PE & PT & VS); auto.
  assert (V: forall x, e!x = None <-> vars x = None).
  { intros x. rewrite (alloc_names _ _ _ _ _ _ AL). unfold empty_env. rewrite PTree.gempty.
    rewrite forallb_forall in O5, O6. split.
    - intros [_ NI]. destruct (vars x) as [c | ] eqn:VX; auto. exfalso. apply NI.
      unfold vars, known, get_vars in VX. simpl in VX. apply PTree.elements_correct in VX. apply O6 in VX.
      apply existsb_exists in VX. destruct VX as ([y ty] & IN & EQ). simpl in EQ.
      apply Pos.eqb_eq in EQ. subst y. apply (in_map fst) in IN. exact IN.
    - intros VX. split; auto. intros IN. unfold var_names in IN. apply in_map_iff in IN.
      destruct IN as ([y ty] & EQ & IN). simpl in EQ. subst y. apply O5 in IN. simpl in IN.
      change (vars x) with (get_vars st x) in VX. rewrite VX in IN. discriminate. }
  assert (W: exists vp, writes_all sg (type_of_params (fn_params f)) vars temps ge vp (fn_body f) = true
               /\ (vp = None \/ vp = out_param sg f)).
  { unfold fully_written in O3. apply orb_true_iff in O3. destruct O3 as [O3 | O3]; eauto. }
  destruct W as (vp & W & VP).
  eapply (body_runs ge T P Nu sg vargs m vars temps (callees_in tab p vars) (Internal f) f e k N)
    with (n := n) (vp := vp); eauto.
- apply known_right. reflexivity.
- intros x b ty NS X. simpl in NS. unfold not_a_struct in NS. rewrite forallb_forall in NS.
  destruct (alloc_types _ _ _ _ _ _ AL _ _ _ X) as [Y | Y]; [unfold empty_env in Y; rewrite PTree.gempty in Y; discriminate | ].
  apply NS in Y. simpl in Y. rewrite Pos.eqb_refl in Y. simpl in Y. apply negb_true_iff in Y. exact Y.
- intros SO RO. rewrite RO, SO in O4. discriminate.
- intros a l le1 m2 vf fd' tys tres cc C EV FF CF TF.
  destruct (callees_found _ _ _ _ V _ _ _ _ _ _ _ _ _ C EV FF CF TF) as (id & sg' & A & B & D).
  exists sg'; split; auto. eapply IH; eauto.
- lia.
- constructor.
- constructor; auto.
  + intros b' b I. destruct (co_memory _ _ _ _ _ _ _ _ WC _ _ (PT _ _ I)) as (X & Y & _).
    split; auto. split; auto. intros L. eapply FR; eauto.
  + intros x b ty c EX VX. destruct (VS _ _ _ EX) as (Y1 & Y2 & Y3). split; auto. split; auto.
    intros b1 I. exfalso. eapply Y3; eauto.
  + intros. eapply alloc_keeps; eauto.
  + intros b' b x [N0 | (y & ty & EY & _)] I.
    * eapply (co_numbers _ _ _ _ _ _ _ _ WC); [exact N0 | ]. eapply alloc_variables_at; eauto.
    * exfalso. destruct (VS _ _ _ EY) as (_ & _ & Y3). eapply Y3. apply ptr_in_at; eauto.
- eapply params_fit; eauto.
  { intros i x t b o X Y. destruct (co_types _ _ _ _ _ _ _ _ WC _ _ _ _ _ _ Y eq_refl) as (t' & Z1 & Z2).
    simpl in Z1. rewrite (param_type _ _ _ _ X) in Z1. congruence. }
  { intros i x t b o LG X Y. eapply (co_number _ _ _ _ _ _ _ _ WC); eauto. reflexivity.
    apply (param_type _ _ _ _ X). }
  intros id b o X. apply undef_temps in X. discriminate.
- intros x E b (n0 & o & SO & N0). destruct VP as [-> | ->]; [discriminate | ].
  unfold out_param in E. rewrite SO in E. destruct (nth_error _ n0) as [[y ty] | ] eqn:NP; inv E.
  exists o. match goal with X: bind_parameter_temps _ _ _ = _ |- _ => rewrite (bind_param _ _ _ _ _ _ _ X ltac:(auto) NP); auto end.
- unfold writes_all in W. set (w := match sig_out sg with Some _ => if renews sg then All else Part nil | None => All end) in *.
  destruct (writes _ _ _ _ _ _ _ w) as [[ | l] | ] eqn:WR; try discriminate.
  exists (Part nil), w, All, All. split.
  { unfold w. destruct (sig_out sg) as [n0 | ] eqn:SO; [destruct (renews sg) eqn:RN; [ | intros b' b x _ C; discriminate] | ].
    { intros b' b TG I TB. apply renewed; auto. pose proof (target_private _ _ _ _ _ _ _ _ WC _ TG) as PB.
      destruct (renews_out _ RN) as (n1 & Y1 & _ & Y2). destruct TG as (n2 & o & Y3 & Y4).
      exists n1, b', o. split; auto. split; [congruence | ]. right. split; auto. }
    intros b' b (n0 & o & X & _). congruence. }
  split; [right; auto | ]. split; auto. split; auto. split; [left; auto | ].
  destruct k; try contradiction; simpl; auto.
Qed.

Variable assumed: ident -> bool.
Hypothesis OK: ok_except assumed tab p = true.
Hypothesis LIB: honest_except assumed tab p.

Lemma all_honest: forall N id fd x,
  In (id, Gfun fd) (prog_defs p) -> tab id = Some x -> honest_for ge N fd x.
Proof.
  induction N as [ | N IH]; intros id fd [sg h] IN TB.
- intros T P Nu k vargs m v m' j LJ KC R. replace j with O in R by lia. inv R.
- pose proof OK as OK'. unfold ok_except in OK'. rewrite forallb_forall in OK'.
  specialize (OK' _ IN). simpl in OK'.
  assert (H: honest_function ge fd sg -> honest_for ge (S N) fd (sg, h)).
  { intros HF T P Nu k vargs m v m' j LJ KC R WC _. simpl in *. eapply HF; eauto. eapply runs_run_to; eauto. }
  destruct (assumed id || is_library fd) eqn:AS; [apply H; apply (LIB _ _ _ IN TB AS) | ].
  apply orb_false_iff in AS. destruct AS as [AS LB]. rewrite AS in OK'. simpl in OK'.
  unfold definition_ok in OK'. simpl in OK'. rewrite TB in OK'.
  destruct fd as [f | ef targs tres cc]; [apply body_honest; auto | ].
  destruct ef; try discriminate LB; apply proj_sumbool_true in OK'; subst sg; apply H;
  [apply malloc_honest | apply free_honest].
Qed.

Theorem table_honest: forall id sg b fd,
  tab id = Some (sg, false) -> Genv.find_symbol ge id = Some b ->
  Genv.find_funct_ptr ge b = Some fd -> honest_function ge fd sg.
Proof.
  intros id sg b fd TB FS FP T P Nu k vargs m v m' KC R WC. apply run_to_runs in R.
  destruct R as (n & R). eapply (all_honest n id fd (sg, false)); eauto; [ | discriminate].
  apply (in_prog_defmap (program_of_program p)). apply Genv.find_def_symbol.
  exists b; split; auto. apply Genv.find_funct_ptr_iff; auto.
Qed.

End TABLE.

(** The primitives that the first checker trusts, and helpers. *)

Definition with_helpers (sp: spec) (helpers: PTree.t entry) : table := fun id =>
  match sp!id with Some sg => Some (sg, false) | None => helpers!id end.

Theorem bodies_honest: forall sp helpers p,
  bodies_ok (with_helpers sp helpers) p = true -> library_honest (with_helpers sp helpers) p ->
  honest sp p.
Proof.
  intros sp helpers p OK LIB id sg b fd SP FS FP. eapply table_honest with (assumed := fun _ => false); eauto.
  unfold with_helpers. rewrite SP. reflexivity.
Qed.
