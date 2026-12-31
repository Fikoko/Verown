(** * What a function stores in a container, or returns, can be released

  [Strays] looks for mistakes such as [b->data = "abc"], and says nothing where it does not know what is stored. This is a check in the other direction: it passes only if every pointer that a function
  assigns to memory is surely one that the caller can release, and [stores_sound] proves this.

  It does not follow the ways through the function. It looks for a set of temporaries that only ever get such pointers: [NULL], the result of a function that returns something to release,
  a parameter that the caller gives to release, what is in the container already, or what another of these temporaries holds. So it does not matter in which order the statements are executed, also with [goto].

  The same check is for what a function returns, if its claim says that this is to be released: see [returns_sound].

  What was assigned as a number, or copied by a function like [memcpy], is not part of this. *)

From Stdlib Require Import Classical.
From compcert Require Import Coqlib Maps Integers AST Values Memory Globalenvs Ctypes Cop Clight.
From Verown Require Inplace Promises Provenance Reach Untouched.
From Verown Require Import Ownership ClightMonitor Loose Numbers Frames Runs Bodies Leaks Strays Checker.

(** ** The check *)

(** [a] without conversions from pointers to pointers, which do not change the value. *)

Fixpoint bare (a: expr) : expr := match a with Ecast a' (Tpointer _ _) => bare a' | _ => a end.

(** A place in a local variable. What is stored there is not for the caller. *)

Fixpoint own_place (e: env) (a: expr) : bool :=
  match a with
  | Evar x _ => is_local e x
  | Efield a _ _ => own_place e a
  | _ => false
  end.

Section CHECK.

Variables (sp cl: spec) (e: env).
Variable ce: composite_env.
Variable local: ident -> bool.
Variables quiet reading: ident -> list nat.    (**r the parameters that each function does not keep, and those that it only reads from: see [Reach] *)
Variable plain: type -> bool.    (**r nothing of this type is a pointer *)
Variable gives: bool.    (**r what it returns is to be released *)
Variable home: option (ident * expr).    (**r the parameter that points to the container, and its pointer *)

(** The signature or the claim of the function that is called. *)

Definition signature (a: expr) : option fsig :=
  match callee sp e a with Some sg => Some sg | None => callee cl e a end.

(** A pointer in a local variable: the variable, and where in it the pointer is. *)

Definition place : Type := ident * Z.

Definition place_of (a: expr) : option place :=
  match path ce a with Some (Evar y _, d, _) => if is_local e y then Some (y, d) else None | _ => None end.

Definition same_place (q q': place) : bool := Pos.eqb (fst q) (fst q') && Z.eqb (snd q) (snd q').

Definition held (P: list place) (a: expr) : bool :=
  match place_of a with Some q => existsb (same_place q) P | None => false end.

(** [G] are the temporaries and [P] the places in local variables that only get such pointers. *)

Definition certain (G: ident -> bool) (P: list place) (a: expr) : bool :=
  is_null a || match typeof (bare a) with Tpointer _ _ => held P (bare a) | _ => false end || match bare a with
    | Etempvar x (Tpointer _ _) => G x
    | Efield _ _ (Tpointer _ _) as a' => match home with Some (_, h) => Inplace.same_field a' h | None => false end
    | Ederef _ (Tpointer _ _) as a' => match home with Some (_, h) => Inplace.same_field a' h | None => false end
    | _ => false end.

(** The pointer in [a], if there is one. *)

Definition inner : expr -> option expr := Inplace.inner_at ce 20.

(** What is stored if [a] is assigned. For a structure with one pointer, this is the pointer. *)

Definition carried (a: expr) : expr := match inner a with Some a' => a' | None => a end.

(** What a function with signature [sg] returns or leaves in a variable is to be released: it is new, or it is what an argument gave to it. *)

Definition releasable (G: ident -> bool) (P: list place) (sg: fsig) (al: list expr) : bool :=
  match sig_result sg with
  | ROwned => true
  | RMoveOf i => match nth_error al i with
      | Some a => match inner a with Some a' => certain G P a' | None => false end
      | None => false end
  | _ => false
  end.

Definition result_right (G: ident -> bool) (P: list place) (a: expr) (al: list expr) : bool :=
  match signature a with
  | Some sg => match sig_out sg with None => releasable G P sg al | Some _ => false end
  | None => false end.

(** The type of the function has the argument [n]. *)

Definition expects (a: expr) (n: nat) : bool :=
  match classify_fun (typeof a) with fun_case_f tys _ _ => match nth_error tys n with Some _ => true | None => false end | _ => false end.

(** The place that a call fills, with something to release. *)

Definition filled (G: ident -> bool) (P: list place) (a: expr) (al: list expr) : option place :=
  match signature a with
  | Some sg => match sig_out sg with
      | Some n => match nth_error al n with
          | Some (Eaddrof q _) => if expects a n && releasable G P sg al && match var_base q with Some _ => true | None => false end then match inner q with Some a' => place_of a' | None => None end else None
          | _ => None end
      | None => None end
  | None => None end.

(** After [s], there still is such a pointer in the place [q]. The address of the variable is only used to read, to write, and in calls of functions that only read from it, or that fill it. *)

Definition ptr_size : Z := size_chunk Mptr.

Definition puts (G: ident -> bool) (P: list place) (q: place) (a1 a2: expr) : bool :=
  match place_of a1 with
  | Some (y, d) => Pos.eqb (fst q) y &&
      ((d + sizeof ce (typeof a1) <=? snd q) || (snd q + ptr_size <=? d)
       || match typeof a1 with Tpointer _ _ => Z.eqb d (snd q) && certain G P a2 | _ => false end
       || copied (typeof a1) && (d <=? snd q) && (snd q + ptr_size <=? d + sizeof ce (typeof a1)) &&
          match place_of a2 with
          | Some (y2, d2) => copied (typeof a2) && Z.eqb ((d2 - d) mod align_chunk Mptr) 0 && existsb (same_place (y2, d2 + (snd q - d))) P
          | None => false end)
  | None => false end.

Definition keeps (G: ident -> bool) (P: list place) (s: statement) (q: place) : bool :=
  let clean := fun a => negb (hot nobody (Pos.eqb (fst q)) false a) in
  match s with
  | Sassign a1 a2 => (copied (typeof a1) || clean a2) && (negb (hot nobody (Pos.eqb (fst q)) true a1) || puts G P q a1 a2)
  | Sset _ a => clean a
  | Scall _ a al => forallb clean al || Reach.args_mind reading local nobody (Pos.eqb (fst q)) a O al
      || Reach.args_mind quiet local nobody (Pos.eqb (fst q)) a O al && match filled G P a al with Some q' => same_place q q' | None => false end
  | Sbuiltin _ _ _ al => forallb clean al
  | _ => true
  end.

(** The parameter keeps its value. *)

Definition spares (x: ident) : bool := match home with Some (b, _) => negb (peq x b) | None => true end.

Definition fits (G: ident -> bool) (P: list place) (s: statement) : bool :=
  forallb (keeps G P s) P &&
  match s with
  | Sset x a => spares x && (negb (G x) || certain G P a)
  | Scall (Some x) a al => spares x && (negb (G x) || result_right G P a al)
  | Sbuiltin (Some x) _ _ _ => spares x && negb (G x)
  | Sassign a1 a2 => plain (typeof a1) || own_place e a1 || certain G P (carried a2)
  | Sreturn (Some a) => negb gives || certain G P a
  | _ => true
  end.

Fixpoint every (q: statement -> bool) (s: statement) : bool :=
  q s && match s with
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => every q s1 && every q s2
  | Sswitch _ sl => every_case q sl
  | Slabel _ s => every q s
  | _ => true
  end
with every_case (q: statement -> bool) (sl: labeled_statements) : bool :=
  match sl with LSnil => true | LScons _ s sl => every q s && every_case q sl end.

(** The temporaries of [G] that may get something else. *)

Fixpoint losers (G: ident -> bool) (P: list place) (s: statement) : list ident :=
  match s with
  | Sset x a => if certain G P a then nil else x :: nil
  | Scall (Some x) a al => if result_right G P a al then nil else x :: nil
  | Sbuiltin (Some x) _ _ _ => x :: nil
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => losers G P s1 ++ losers G P s2
  | Sswitch _ sl => losers_case G P sl
  | Slabel _ s => losers G P s
  | _ => nil
  end
with losers_case (G: ident -> bool) (P: list place) (sl: labeled_statements) : list ident :=
  match sl with LSnil => nil | LScons _ s sl => losers G P s ++ losers_case G P sl end.

(** The pointers in a variable of type [ty] that starts at [d]. *)

Fixpoint pointers_in (n: nat) (ty: type) (d: Z) : list Z :=
  match n, ty with
  | S _, Tpointer _ _ => d :: nil
  | S n, Tstruct id _ => match ce!id with
      | Some co => flat_map (fun m => match field_offset ce (name_member m) (co_members co) with
          | Errors.OK (d', Full) => pointers_in n (type_member m) (d + d') | _ => nil end) (co_members co)
      | None => nil end
  | _, _ => nil
  end.

End CHECK.

Local Arguments fits : simpl never.
Local Arguments keeps : simpl never.
Local Arguments certain : simpl never.
Local Arguments inner : simpl never.
Local Arguments Inplace.only_member : simpl never.
Local Arguments carried : simpl never.

Definition member (G: PTree.t unit) (x: ident) : bool := match G!x with Some _ => true | None => false end.

(** The parameters that the caller gives to release, but not the container itself. *)

Fixpoint given_ones (out: option nat) (n: nat) (params: list (ident * type)) (ml: list pmode) : list ident :=
  match params, ml with
  | (x, _) :: params, m :: ml =>
      let l := given_ones out (S n) params ml in
      match m with PDrop => if match out with Some i => Nat.eqb i n | None => false end then l else x :: l | _ => l end
  | _, _ => nil
  end.

(** A temporary or place that is lost can make others lost. If this takes too long, then the check fails: [all_released] does not take the result for granted. *)

Definition sure_ones : Type := PTree.t unit * list place.

Fixpoint settle_down (n: nat) (lost: sure_ones -> list ident) (stays: sure_ones -> place -> bool) (g: sure_ones) : sure_ones :=
  match n with
  | O => g
  | S n =>
      let l := filter (member (fst g)) (lost g) in
      let P := filter (stays g) (snd g) in
      if Nat.eqb (length l) 0 && Nat.eqb (length P) (length (snd g)) then g
      else settle_down n lost stays (fold_left (fun G x => PTree.remove x G) l (fst g), P)
  end.

Definition home_of (ce: composite_env) (f: function) (sg: fsig) : option (ident * expr) :=
  match sig_out sg with
  | Some n => match nth_error (fn_params f) n with
      | Some (b, Tpointer ty at1) =>
          if Inplace.unchanged b (fn_body f) then option_map (pair b) (Inplace.container_pointer ce b ty at1) else None
      | _ => None end
  | None => None end.

(** For each function, the parameters that it does not keep, and those that it only reads from. *)

Record tables : Type := mk_tables { t_quiet: ident -> list nat; t_reading: ident -> list nat }.

Definition right_tables (p: program) (T: tables) : Prop := Reach.quiet_ok true p (t_quiet T) /\ Reach.quiet_ok false p (t_reading T).

Section TABLES.

Variable T: tables.

Definition fits_in (f: function) (sp cl: spec) (ce: composite_env) (plain: type -> bool) (gives: bool) (home: option (ident * expr)) (g: sure_ones) : statement -> bool :=
  fits sp cl (locals (fn_vars f) empty_env) ce (Promises.declared f) (t_quiet T) (t_reading T) plain gives home (member (fst g)) (snd g).

Definition surely (ce: composite_env) (sp cl: spec) (f: function) (sg: fsig) : sure_ones :=
  let G0 := fold_left (fun G x => PTree.set x tt G) (given_ones (sig_out sg) 0 (fn_params f) (sig_params sg) ++ map fst (fn_temps f)) (PTree.empty _) in
  let P0 := flat_map (fun x => map (pair (fst x)) (pointers_in ce 5 (snd x) 0)) (fn_vars f) in
  let e := locals (fn_vars f) empty_env in
  let h := home_of ce f sg in
  settle_down 50 (fun g => losers sp cl e ce h (member (fst g)) (snd g) (fn_body f))
    (fun g q => every (fun s => keeps sp cl e ce (Promises.declared f) (t_quiet T) (t_reading T) h (member (fst g)) (snd g) s q) (fn_body f)) (G0, P0).

(** The parameters in [G] must be among those that are given. *)

Definition all_released_but (ce: composite_env) (plain: type -> bool) (gives: bool) (sp cl: spec) (f: function) (sg: fsig) : bool :=
  let g := surely ce sp cl f sg in
  let given := given_ones (sig_out sg) 0 (fn_params f) (sig_params sg) in
  forallb (fun x => negb (member (fst g) (fst x)) || existsb (Pos.eqb (fst x)) given) (fn_params f)
  && every (fits_in f sp cl ce plain gives (home_of ce f sg) g) (fn_body f).

Definition all_released (sp cl: spec) (ce: composite_env) : function -> fsig -> bool := all_released_but ce (numbers_only ce 20) false sp cl.

(** The same for what the function returns. Here, it does not matter what it assigns to memory. *)

Definition returns_pointer (f: function) : bool := match fn_return f with Tpointer _ _ => true | _ => false end.

Definition result_released (sp cl: spec) (ce: composite_env) (f: function) (sg: fsig) : bool :=
  returns_pointer f && all_released_but ce (fun _ => true) true sp cl f sg.

(** The first assignment or [return] that does not pass, to show it. *)

Fixpoint first_not (q: statement -> bool) (s: statement) : option statement :=
  match s with
  | Sassign _ _ | Sreturn _ => if q s then None else Some s
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => first_of (first_not q s1) (first_not q s2)
  | Sswitch _ sl => first_case q sl
  | Slabel _ s => first_not q s
  | _ => None
  end
with first_case (q: statement -> bool) (sl: labeled_statements) : option statement :=
  match sl with LSnil => None | LScons _ s sl => first_of (first_not q s) (first_case q sl) end.

Definition not_released (sp cl: spec) (ce: composite_env) (f: function) (sg: fsig) : option statement :=
  first_not (fits_in f sp cl ce (numbers_only ce 20) false (home_of ce f sg) (surely ce sp cl f sg)) (fn_body f).

Definition not_returned (sp cl: spec) (ce: composite_env) (f: function) (sg: fsig) : option statement :=
  first_not (fits_in f sp cl ce (fun _ => true) true (home_of ce f sg) (surely ce sp cl f sg)) (fn_body f).

End TABLES.

(** It assigns a pointer itself, or something that may have one. *)

Definition stores_pointer (ce: composite_env) (f: function) : bool :=
  negb (every (fun s => match s with
    | Sassign a1 _ => numbers_only ce 20 (typeof a1) || own_place (locals (fn_vars f) empty_env) a1 | _ => true end) (fn_body f)).

(** *** Memory *)

Section PLACES.

Variable ce: composite_env.

Lemma value_size: forall ty c, access_mode ty = By_value c -> size_chunk c = sizeof ce ty.
Proof.
  intros ty c A. destruct ty as [ | [] [] | [] | [] | | | | | ]; simpl in A; inv A; reflexivity.
Qed.

(** An assignment before or after the place. *)

Lemma assign_disjoint: forall ty m b o v m' d, assign_loc ce ty m b o Full v m' ->
  Ptrofs.unsigned o + sizeof ce ty <= d \/ d + ptr_size <= Ptrofs.unsigned o -> Mem.load Mptr m' b d = Mem.load Mptr m b d.
Proof.
  intros * A R. unfold ptr_size in R. inv A.
- match goal with X: Mem.storev _ _ _ _ = _ |- _ => apply Provenance.storev_store in X; eapply Mem.load_store_other; [exact X | ] end.
  match goal with X: access_mode ty = _ |- _ => rewrite (value_size _ _ X) end. lia.
- match goal with X: Mem.storebytes _ _ _ _ = Some _ |- _ => eapply Mem.load_storebytes_other; [exact X | ] end.
  match goal with X: Mem.loadbytes _ _ _ _ = Some _ |- _ => apply Mem.loadbytes_length in X; rewrite X end.
  pose proof (sizeof_pos ce ty). rewrite Z2Nat.id by lia. lia.
Qed.

Lemma assign_exactly: forall t at1 m b o v m', assign_loc ce (Tpointer t at1) m b o Full v m' ->
  Mem.load Mptr m' b (Ptrofs.unsigned o) = Some (Val.load_result Mptr v).
Proof.
  intros * A. inv A; [ | discriminate]. match goal with X: access_mode _ = _ |- _ => inv X end.
  match goal with X: Mem.storev _ _ _ _ = _ |- _ => apply Provenance.storev_store in X; eapply Mem.load_store_same; exact X end.
Qed.

(** A copy that includes the place. *)

Lemma assign_copy: forall ty m b o b2 o2 m' d v, assign_loc ce ty m b o Full (Vptr b2 o2) m' -> copied ty = true ->
  Ptrofs.unsigned o <= d -> d + ptr_size <= Ptrofs.unsigned o + sizeof ce ty -> (align_chunk Mptr | Ptrofs.unsigned o2 - Ptrofs.unsigned o) ->
  Mem.load Mptr m' b d = Some v -> Mem.load Mptr m b2 (Ptrofs.unsigned o2 + (d - Ptrofs.unsigned o)) = Some v.
Proof.
  intros * A CP R1 R2 AL LD. unfold ptr_size in R2. unfold copied in CP. inv A; [match goal with X: access_mode _ = _ |- _ => rewrite X in CP; discriminate end | ].
  match goal with X: Mem.loadbytes _ _ _ _ = Some _ |- _ => rename X into LB end.
  match goal with X: Mem.storebytes _ _ _ _ = Some _ |- _ => rename X into SB end.
  assert (LEN: Z.of_nat (length bytes) = sizeof ce ty) by (apply Mem.loadbytes_length in LB; rewrite LB; pose proof (sizeof_pos ce ty); lia).
  apply Mem.loadbytes_storebytes_same in SB. rewrite LEN in SB.
  pose proof (Mem.load_valid_access _ _ _ _ _ LD) as [_ AD].
  apply Mem.load_loadbytes in LD. destruct LD as (bs & LD & ->).
  set (x := d - Ptrofs.unsigned o) in *. pose proof (size_chunk_pos Mptr) as SP.
  replace (sizeof ce ty) with (x + (size_chunk Mptr + (sizeof ce ty - x - size_chunk Mptr))) in SB, LB by lia.
  apply Mem.loadbytes_split in SB; [ | lia | lia]. destruct SB as (p1 & p2 & P1 & P2 & P3).
  apply Mem.loadbytes_split in LB; [ | lia | lia]. destruct LB as (q1 & q2 & Q1 & Q2 & Q3).
  apply Mem.loadbytes_split in P2; [ | lia | lia]. destruct P2 as (p3 & p4 & P4 & _ & P5).
  apply Mem.loadbytes_split in Q2; [ | lia | lia]. destruct Q2 as (q3 & q4 & Q4 & _ & Q5).
  replace (Ptrofs.unsigned o + x) with d in P4 by lia. assert (Y: p3 = bs) by congruence. clear LD. rename P4 into LD.
  assert (Q: p1 ++ p3 ++ p4 = q1 ++ q3 ++ q4) by congruence.
  assert (L1: length p1 = length q1) by (apply Mem.loadbytes_length in P1; apply Mem.loadbytes_length in Q1; congruence).
  assert (L2: length p3 = length q3) by (apply Mem.loadbytes_length in LD; apply Mem.loadbytes_length in Q4; congruence).
  assert (EQ: p3 = q3).
  { clear - Q L1 L2. assert (X: p3 ++ p4 = q3 ++ q4).
    { revert q1 L1 Q. induction p1; intros [ | ? q1] L1 Q; simpl in *; try discriminate; auto. inv Q. eauto. }
    clear - X L2. revert q3 L2 X. induction p3; intros [ | ? q3] L2 X; simpl in *; try discriminate; auto. inv X. f_equal; eauto. }
  rewrite <- Y, EQ. apply Mem.loadbytes_load; auto. replace (Ptrofs.unsigned o2 + x) with ((Ptrofs.unsigned o2 - Ptrofs.unsigned o) + d) by lia. apply Z.divide_add_r; auto.
Qed.

End PLACES.

Lemma same_loads: forall b m m' d, Reach.same (Untouched.only b) m m' -> Mem.valid_block m b -> Mem.load Mptr m' b d = Mem.load Mptr m b d.
Proof. intros * S V. eapply Mem.load_unchanged_on_1; eauto. intros. apply Untouched.only_self. Qed.

(** The variables of a function that starts. *)

Lemma alloc_new: forall ge e m vars e' m', alloc_variables ge e m vars e' m' ->
  (forall x b ty, e!x = Some (b, ty) -> Mem.valid_block m b) -> (forall x y b t1 t2, e!x = Some (b, t1) -> e!y = Some (b, t2) -> x = y) ->
  (forall x b ty o v, e!x = Some (b, ty) -> Mem.load Mptr m b o = Some v -> v = Vundef) ->
  (forall x b ty, e'!x = Some (b, ty) -> Mem.valid_block m' b) /\ (forall x y b t1 t2, e'!x = Some (b, t1) -> e'!y = Some (b, t2) -> x = y)
  /\ (forall x b ty o v, e'!x = Some (b, ty) -> Mem.load Mptr m' b o = Some v -> v = Vundef).
Proof.
  induction 1 as [ | e m id ty vars m1 b1 m2 e2 A R IH]; intros V I C; auto. apply IH; clear IH.
- intros x b t X. rewrite PTree.gsspec in X. destruct (peq x id); [inv X; eapply Mem.valid_new_block; eauto | eapply Mem.valid_block_alloc; eauto].
- intros x y b t1 t2 X Y. rewrite PTree.gsspec in X, Y. destruct (peq x id), (peq y id); subst; auto; [inv X | inv Y | eauto];
    exfalso; eapply Mem.fresh_block_alloc; eauto.
- intros x b t o v X L. rewrite PTree.gsspec in X. destruct (peq x id); [inv X; eapply Mem.load_alloc_same; eauto | ].
  erewrite Mem.load_alloc_unchanged in L; eauto.
Qed.

(** ** What it means *)

Section MEANING.

Variables (sp cl: spec) (p: program) (f: function) (sg: fsig).
Variables (K: cont) (vargs: list val) (m0: mem).
Hypothesis KC: is_call_cont K.

Local Notation ge := (globalenv p).
Local Notation start := (Callstate (Internal f) vargs K m0).

(** [v] is [NULL], or exactly the pointer that the caller gave to release, that was in the container at some time of this call, or that a call returned, or left in a variable, which the function has made since.
  The signature or claim of the function that was called says that this is to be released: it is new, or an argument that is to be released itself. *)

Inductive to_release : val -> Prop :=
  | is_nothing: forall v, a_null v -> to_release v
  | was_given: forall n v, nth_error vargs n = Some v -> nth_error (sig_params sg) n = Some PDrop -> sig_out sg <> Some n -> to_release v
  | was_there: forall n b ty at1 a s k e le m v,
      sig_out sg = Some n -> nth_error (fn_params f) n = Some (b, Tpointer ty at1) -> Inplace.container_pointer (prog_comp_env p) b ty at1 = Some a ->
      run_to ge K start (State f s k e le m) -> call_cont k = K -> le!b = nth_error vargs n ->
      eval_expr ge e le m a v -> to_release v
  | was_returned: forall x a al k e le m t s v m1 sg1, let k1 := Kcall (Some x) f e le k in
      run_to ge K start (State f (Scall (Some x) a al) k e le m) -> call_cont k = K ->
      loose_step ge (State f (Scall (Some x) a al) k e le m) t s -> run_to ge k1 s (Returnstate v k1 m1) ->
      signature sp cl e a = Some sg1 -> sig_out sg1 = None ->
      (sig_result sg1 = ROwned \/ exists i a1 a', sig_result sg1 = RMoveOf i /\ nth_error al i = Some a1 /\ inner (prog_comp_env p) a1 = Some a'
        /\ forall w, eval_expr ge e le m a' w -> w = Vundef \/ to_release w) -> to_release v
  | was_left: forall o a al k e le m t s v0 m1 sg1 n y q ty1 a2 v, let k1 := Kcall o f e le k in
      run_to ge K start (State f (Scall o a al) k e le m) -> call_cont k = K ->
      loose_step ge (State f (Scall o a al) k e le m) t s -> run_to ge k1 s (Returnstate v0 k1 m1) ->
      signature sp cl e a = Some sg1 -> sig_out sg1 = Some n -> nth_error al n = Some (Eaddrof q ty1) -> var_base q = Some (PVar y) -> e!y <> None ->
      (sig_result sg1 = ROwned \/ exists i a1 a', sig_result sg1 = RMoveOf i /\ nth_error al i = Some a1 /\ inner (prog_comp_env p) a1 = Some a'
        /\ forall w, eval_expr ge e le m a' w -> w = Vundef \/ to_release w) ->
      inner (prog_comp_env p) q = Some a2 -> eval_expr ge e le m1 a2 v -> to_release v.

(** In a run of a program, no pointer in memory is to a block that does not exist yet, except perhaps in blocks that nothing points to: see [Tool.calls_calm]. *)

Definition calm (vargs: list val) (m0: mem) : Prop :=
  exists J, Reach.world ge (fun _ => false) J m0 /\ forall a, In a vargs -> Reach.value_ok (fun _ => false) J m0 false a.

(** ** The proof *)

Variable plain: type -> bool.
Variable gives: bool.
Notation home := (home_of (prog_comp_env p) f sg).
Variables (quiet reading: ident -> list nat).
Hypothesis QUIET: Reach.quiet_ok true p quiet.
Hypothesis READING: Reach.quiet_ok false p reading.
Variable G: ident -> bool.
Variable P: list place.
Local Notation e0 := (locals (fn_vars f) empty_env).
Local Notation ce := (prog_comp_env p).
Local Notation q := (fits sp cl e0 ce (Promises.declared f) quiet reading plain gives home G P).
Local Notation cert := (certain e0 ce home G P).
Local Notation ok := (every q).

Hypothesis BODY: ok (fn_body f) = true.
Hypothesis POINTER: gives = true -> returns_pointer f = true.

Definition sure (le: temp_env) : Prop :=
  (forall x v, G x = true -> le!x = Some v -> v = Vundef \/ to_release v)
  /\ (forall n b ty, sig_out sg = Some n -> nth_error (fn_params f) n = Some (b, ty) -> home <> None -> le!b = nth_error vargs n).

(** The variable with a place in [P] is only reached by its name, and the place has a pointer to release. *)

Local Notation only := Untouched.only.
Local Notation loads_ok m b d := (forall v, Mem.load Mptr m b d = Some v -> v = Vundef \/ to_release v).

Definition alone (y: ident) (b: block) (e: env) (le: temp_env) (m: mem) : Prop :=
  exists J, Reach.world ge (only b) J m /\ Reach.env_ok (only b) J m (Pos.eqb y) e /\ Reach.temps_ok (only b) J m nobody le.

Definition kept (e: env) (le: temp_env) (m: mem) : Prop :=
  forall y d b ty, In (y, d) P -> e!y = Some (b, ty) -> alone y b e le m /\ loads_ok m b d.

Inductive ours : cont -> Prop :=
  | ours_end: ours K
  | ours_seq: forall s k, ok s = true -> ours k -> ours (Kseq s k)
  | ours_loop1: forall s1 s2 k, ok s1 = true -> ok s2 = true -> ours k -> ours (Kloop1 s1 s2 k)
  | ours_loop2: forall s1 s2 k, ok s1 = true -> ok s2 = true -> ours k -> ours (Kloop2 s1 s2 k)
  | ours_switch: forall k, ours k -> ours (Kswitch k).

Lemma ours_call_cont: forall k, ours k -> call_cont k = K.
Proof using KC. induction 1; simpl; auto using call_cont_id. Qed.

Inductive inside_run : state -> Prop :=
  | in_itself: forall s k e le m, ok s = true -> sure le -> kept e le m -> Reach.names f e -> ours k -> agree e0 e -> inside_run (State f s k e le m)
  | in_call: forall o a al k e le m t s1 s, q (Scall o a al) = true -> sure le -> kept e le m -> Reach.names f e -> ours k -> agree e0 e ->
      run_to ge K start (State f (Scall o a al) k e le m) -> loose_step ge (State f (Scall o a al) k e le m) t s1 ->
      run_to ge (Kcall o f e le k) s1 s -> over (Kcall o f e le k) (cont_in s) -> inside_run s
  | at_end: forall v m, (gives = true -> v = Vundef \/ to_release v) -> inside_run (Returnstate v K m).

Lemma every_itself: forall s, ok s = true -> q s = true.
Proof using. intros s X. destruct s; exact (proj1 (andb_prop (q _) _ X)). Qed.

Lemma ok_parts: forall s, ok s = true -> match s with
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => ok s1 && ok s2 = true
  | Sswitch _ sl => every_case q sl = true | Slabel _ s => ok s = true | _ => True end.
Proof using. intros s X. destruct s; auto; exact (proj2 (andb_prop (q _) _ X)). Qed.

(** Statements that do nothing themselves. *)

Lemma q_idle: forall s, match s with Sassign _ _ | Sset _ _ | Scall _ _ _ | Sbuiltin _ _ _ _ | Sreturn _ => False | _ => True end -> q s = true.
Proof using. intros s X. unfold fits. apply andb_true_iff. split; [ | destruct s; auto; contradiction]. apply forallb_forall. intros z _. destruct s; auto; contradiction. Qed.

Lemma ok_skip: ok Sskip = true. Proof using. simpl. rewrite q_idle; simpl; auto. Qed.
Lemma ok_break: ok Sbreak = true. Proof using. simpl. rewrite q_idle; simpl; auto. Qed.
Lemma ok_continue: ok Scontinue = true. Proof using. simpl. rewrite q_idle; simpl; auto. Qed.

Lemma ok_loop: forall s1 s2, ok s1 = true -> ok s2 = true -> ok (Sloop s1 s2) = true.
Proof using. intros s1 s2 A B. simpl. rewrite q_idle, A, B; simpl; auto. Qed.

Lemma every_seq: forall sl, every_case q sl = true -> ok (seq_of_labeled_statement sl) = true.
Proof using. induction sl; simpl; intros U; auto using ok_skip. apply andb_true_iff in U. destruct U as [U1 U2]. rewrite U1, q_idle; simpl; auto. Qed.

Lemma every_select: forall z sl, every_case q sl = true -> every_case q (select_switch z sl) = true.
Proof using.
  intros z sl U. unfold select_switch.
  assert (C: forall sl sl', every_case q sl = true -> select_switch_case z sl = Some sl' -> every_case q sl' = true).
  { induction sl0 as [ | [ | ] ? ? IH]; simpl; intros sl' U0 E; try discriminate; pose proof U0 as U1; apply andb_true_iff in U1; destruct U1 as [_ U1]; eauto.
    destruct (zeq _ _); [inv E; exact U0 | eauto]. }
  destruct (select_switch_case z sl) eqn:E; [eauto | ]. clear C E.
  induction sl as [ | [ | ] ? ? IH]; simpl in *; auto. apply andb_true_iff in U. tauto.
Qed.

Lemma find_label_ours: forall lbl s k s' k', ours k -> ok s = true -> find_label lbl s k = Some (s', k') -> ok s' = true /\ ours k'
with find_label_ours_cases: forall lbl sl k s' k', ours k -> every_case q sl = true -> find_label_ls lbl sl k = Some (s', k') -> ok s' = true /\ ours k'.
Proof using.
- destruct s; intros k s' k' O U E; apply ok_parts in U; simpl in U, E; try discriminate.
  + apply andb_true_iff in U. destruct U as [U1 U2].
    destruct (find_label lbl s1 (Kseq s2 k)) as [[? ?] | ] eqn:F1; [inv E; eapply find_label_ours; [ | exact U1 | exact F1]; constructor; auto | eauto].
  + apply andb_true_iff in U. destruct U as [U1 U2].
    destruct (find_label lbl s1 k) as [[? ?] | ] eqn:F1; [inv E; eapply find_label_ours; [exact O | exact U1 | exact F1] | eauto].
  + apply andb_true_iff in U. destruct U as [U1 U2].
    destruct (find_label lbl s1 (Kloop1 s1 s2 k)) as [[? ?] | ] eqn:F1; [inv E; eapply find_label_ours; [ | exact U1 | exact F1]; constructor; auto | ].
    eapply find_label_ours; [ | exact U2 | exact E]; constructor; auto.
  + eapply find_label_ours_cases; [ | exact U | exact E]. constructor; auto.
  + destruct (ident_eq lbl l); [inv E; auto | eauto].
- destruct sl as [ | o s sl]; intros k s' k' O U E; simpl in U, E; try discriminate.
  apply andb_true_iff in U. destruct U as [U1 U2].
  destruct (find_label lbl s (Kseq (seq_of_labeled_statement sl) k)) as [[? ?] | ] eqn:F1;
    [inv E; eapply find_label_ours; [ | exact U1 | exact F1]; constructor; auto using every_seq | eauto].
Qed.

Lemma bare_value: forall e le m a v, eval_expr ge e le m a v -> (exists t at1, typeof (bare a) = Tpointer t at1) ->
  eval_expr ge e le m (bare a) v /\ exists t at1, typeof a = Tpointer t at1.
Proof using.
  induction a; intros v EV PT; simpl in PT |- *; auto. destruct t; auto.
  split; [ | eauto]. inv EV; [ | match goal with Z: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Z end].
  match goal with Z: eval_expr _ _ _ _ a ?v1 |- _ => destruct (IHa _ Z PT) as (E & t1 & at1 & T) end. rewrite T in *.
  match goal with Z: sem_cast _ _ _ _ = _ |- _ => unfold sem_cast in Z; simpl in Z; destruct v1; try discriminate Z; inv Z; exact E end.
Qed.

(** *** Places in local variables *)

Lemma place_lvalue: forall e le m a y d loc ofs bf, agree e0 e -> place_of e0 ce a = Some (y, d) -> eval_lvalue ge e le m a loc ofs bf ->
  bf = Full /\ (exists ty, e!y = Some (loc, ty)) /\ Ptrofs.unsigned ofs = d /\ 0 <= d /\ d + sizeof ce (typeof a) <= Ptrofs.max_unsigned.
Proof using.
  unfold place_of; intros * AG PL LV. destruct (path ce a) as [[[r1 d1] ex] | ] eqn:PA; [ | discriminate].
  destruct r1; try discriminate. destruct (is_local e0 i) eqn:IL; inv PL.
  destruct (path_eval ge _ _ _ _ _ _ _ LV _ _ _ PA) as (-> & o1 & L1 & OE). split; auto.
  destruct (path_root _ _ _ _ _ PA) as [[RO _] | [_ (p1 & t1 & X)]]; [ | discriminate X].
  destruct (root_whole ge _ _ _ _ _ _ RO ltac:(eauto) L1) as (-> & B1). specialize (OE B1). rewrite Ptrofs.unsigned_zero in OE.
  pose proof (path_range _ _ _ _ _ PA) as [RG1 RG2]. unfold root_ok in RO. apply Z.leb_le in RO.
  split; [ | split; [exact OE | split; [exact RG1 | lia]]].
  inv L1; [eauto | ]. exfalso. unfold is_local in IL. destruct (e0!y) eqn:E; [ | discriminate IL]. assert (e0!y = None) by (apply AG; assumption). congruence.
Qed.

Lemma same_place_true: forall q1 q2, same_place q1 q2 = true -> q1 = q2.
Proof using. intros [y d] [y2 d2] E. unfold same_place in E. simpl in E. apply andb_true_iff in E. destruct E as [E1 E2]. apply Pos.eqb_eq in E1. apply Z.eqb_eq in E2. congruence. Qed.

Lemma held_in: forall a, held e0 ce P a = true -> exists y d, place_of e0 ce a = Some (y, d) /\ In (y, d) P.
Proof using.
  unfold held; intros a E. destruct (place_of e0 ce a) as [[y d] | ]; [ | discriminate]. apply existsb_exists in E. destruct E as (q1 & I & E).
  apply same_place_true in E. subst q1. eauto.
Qed.

Lemma place_value: forall e le m a y d v, agree e0 e -> place_of e0 ce a = Some (y, d) -> (exists t at1, typeof a = Tpointer t at1) ->
  eval_expr ge e le m a v -> exists b ty, e!y = Some (b, ty) /\ Mem.load Mptr m b d = Some v.
Proof using.
  intros * AG PL (t & at1 & TY) EV.
  assert (X: exists loc ofs bf, eval_lvalue ge e le m a loc ofs bf /\ deref_loc (typeof a) m loc ofs bf v).
  { inv EV; try discriminate PL; try (unfold place_of in PL; simpl path in PL; destruct (root_ok _ _); discriminate PL). do 3 eexists. split; eassumption. }
  destruct X as (loc & ofs & bf & LV & DL). destruct (place_lvalue _ _ _ _ _ _ _ _ _ AG PL LV) as (-> & (ty & V) & <- & _).
  exists loc, ty. split; auto. rewrite TY in DL. inv DL; try discriminate. match goal with X: access_mode _ = _ |- _ => inv X end.
  apply Provenance.loadv_load. assumption.
Qed.

Lemma held_value: forall e le m a v, agree e0 e -> kept e le m -> held e0 ce P a = true -> (exists t at1, typeof a = Tpointer t at1) ->
  eval_expr ge e le m a v -> v = Vundef \/ to_release v.
Proof using.
  intros * AG KE H TY EV. destruct (held_in _ H) as (y & d & PL & I). destruct (place_value _ _ _ _ _ _ _ AG PL TY EV) as (b & ty & V & L).
  destruct (KE _ _ _ _ I V) as [_ X]. eauto.
Qed.

Lemma certain_value: forall s k e le m a v, run_to ge K start (State f s k e le m) -> call_cont k = K -> agree e0 e -> kept e le m ->
  eval_expr ge e le m a v -> cert a = true -> sure le -> v = Vundef \/ to_release v.
Proof using BODY.
  unfold certain; intros * R CK AG KE EV C [SU HO]. rewrite !orb_true_iff in C. destruct C as [[C | C] | C].
- right. apply is_nothing. eapply null_value; eauto.
- assert (PT: exists t at1, typeof (bare a) = Tpointer t at1) by (destruct (typeof (bare a)); try discriminate C; eauto).
  destruct (bare_value _ _ _ _ _ EV PT) as [E _]. eapply held_value; eauto. destruct PT as (t & at1 & PT). rewrite PT in C. exact C.
- assert (PT: exists t at1, typeof (bare a) = Tpointer t at1).
  { destruct (bare a); try discriminate C; simpl; repeat match type of C with match ?x with _ => _ end = _ => destruct x; try discriminate C end; eauto. }
  destruct (bare_value _ _ _ _ _ EV PT) as [E _]. clear EV PT. destruct (bare a) as [ | | | | | x ty | a1 ty | | | | | a1 x ty | | ]; try discriminate C.
  1: destruct ty; try discriminate C; inv E; [ | match goal with Z: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Z end]; eapply SU; eauto.
  all: destruct ty; try discriminate C; destruct home as [[b' h] | ] eqn:HM; [ | discriminate C];
    apply Inplace.same_field_eq in C; subst h; unfold home_of in HM;
    (destruct (sig_out sg) as [n | ] eqn:SO; [ | discriminate HM]); (destruct (nth_error (fn_params f) n) as [[c tc] | ] eqn:NP; [ | discriminate HM]);
    destruct tc; try discriminate HM; (destruct (Inplace.unchanged _ _); [ | discriminate HM]); (destruct (Inplace.container_pointer _ _ _ _) eqn:OP; [ | discriminate HM]); simpl in HM; inv HM;
    right; eapply was_there; [exact SO | exact NP | exact OP | exact R | exact CK | eapply HO; [reflexivity | exact NP | discriminate] | exact E].
Qed.

Lemma null_cast: forall v ty t at1 m v', a_null v -> sem_cast v ty (Tpointer t at1) m = Some v' -> a_null v'.
Proof using.
  intros * N C. unfold sem_cast in C. destruct N as [-> | ->]; destruct ty as [ | [] [] | [] | [] | | | | | ]; simpl in C; try discriminate C; inv C; unfold a_null; auto.
Qed.

Lemma certain_type: forall e le m a v, eval_expr ge e le m a v -> cert a = true -> is_null a = false -> exists t at1, typeof a = Tpointer t at1.
Proof using BODY.
  unfold certain; intros * EV C N. rewrite N in C. simpl in C. eapply proj2, bare_value; [exact EV | ].
  apply orb_true_iff in C. destruct C as [C | C]; [destruct (typeof (bare a)); try discriminate C; eauto | ].
  destruct (bare a); try discriminate C; simpl; repeat match type of C with match ?x with _ => _ end = _ => destruct x; try discriminate C end; eauto.
Qed.

Lemma certain_cast: forall s k e le m a v t at1 v', run_to ge K start (State f s k e le m) -> call_cont k = K -> agree e0 e -> kept e le m ->
  eval_expr ge e le m a v -> sem_cast v (typeof a) (Tpointer t at1) m = Some v' -> cert a = true -> sure le -> v' = Vundef \/ to_release v'.
Proof using BODY.
  intros * R CK AG KE EV CA C SU. destruct (is_null a) eqn:N.
- right. apply is_nothing. eapply null_cast; eauto. eapply null_value; eauto.
- destruct (certain_type _ _ _ _ _ EV C N) as (t1 & at2 & T). rewrite T in CA.
  assert (v' = v) as -> by (unfold sem_cast in CA; simpl in CA; destruct v; try discriminate CA; inv CA; auto).
  eapply certain_value; eauto.
Qed.

(** What is returned is converted to the type of the function. *)

Lemma certain_result: forall s k e le m a v v', run_to ge K start (State f s k e le m) -> call_cont k = K -> agree e0 e -> kept e le m ->
  eval_expr ge e le m a v -> sem_cast v (typeof a) (fn_return f) m = Some v' -> gives = true -> cert a = true -> sure le -> v' = Vundef \/ to_release v'.
Proof using BODY POINTER.
  intros * R CK AG KE EV CA GI C SU. specialize (POINTER GI). unfold returns_pointer in POINTER. destruct (fn_return f) as [ | | | | t at1 | | | | ]; try discriminate POINTER.
  eapply certain_cast; eauto.
Qed.

(** *** What the statements do to the places *)

Lemma q_keeps: forall s y d, q s = true -> In (y, d) P -> keeps sp cl e0 ce (Promises.declared f) quiet reading home G P s (y, d) = true.
Proof using. intros * Q I. unfold fits in Q. apply andb_true_iff in Q. destruct Q as [Q _]. rewrite forallb_forall in Q. auto. Qed.

Lemma kept_set: forall e le m x a v, kept e le m -> q (Sset x a) = true -> eval_expr ge e le m a v -> kept e (PTree.set x v le) m.
Proof using.
  intros * KE Q EV y d b ty I V. destruct (KE _ _ _ _ I V) as [(J & W & E & T) L]. split; auto. exists J. split; auto. split; auto.
  apply Reach.set_temps; auto. pose proof (q_keeps _ _ _ Q I) as KP. unfold keeps in KP. simpl in KP. apply negb_true_iff in KP.
  destruct (Reach.eval_hot _ _ _ _ _ _ _ _ W T E) as [HV _]. specialize (HV _ _ EV). rewrite KP in HV. exact HV.
Qed.

Lemma alone_valid: forall y b e le m, alone y b e le m -> Mem.valid_block m b.
Proof using. intros * (J & W & _). apply (Reach.w_vars _ _ _ _ W b). apply Untouched.only_self. Qed.

Lemma kept_builtin: forall e le m o ef tl al vargs1 t v m', kept e le m -> q (Sbuiltin o ef tl al) = true ->
  eval_exprlist ge e le m al tl vargs1 -> Events.external_call ef ge vargs1 m t v m' -> kept e (set_opttemp o v le) m'.
Proof using.
  intros * KE Q EL EC y d b ty I V. destruct (KE _ _ _ _ I V) as [A L]. pose proof A as (J & W & E & T).
  pose proof (q_keeps _ _ _ Q I) as KP. unfold keeps in KP. simpl in KP. rewrite forallb_forall in KP.
  edestruct Reach.external_world as (J' & GR & W' & VO & SM); [exact W | exact EC | | ].
  { intros a IA. apply In_nth_error in IA. destruct IA as (j & N). destruct (Reach.args_ok _ _ _ _ _ _ _ _ W E T _ _ _ EL _ _ N) as (a1 & N1 & Z).
    eapply Reach.value_ok_more; [exact Z | ]. intros H. specialize (KP _ (nth_error_In _ _ N1)). rewrite H in KP. discriminate. }
  split.
- exists J'. split; auto. split; [eapply Reach.grown_env; eauto | ].
  destruct o; simpl; [ | eapply Reach.grown_temps; eauto]. apply Reach.set_temps; auto. eapply Reach.grown_temps; eauto.
- intros v1 L1. rewrite (same_loads _ _ _ _ SM (alone_valid _ _ _ _ _ A)) in L1. auto.
Qed.

Lemma kept_assign: forall s k e le m a1 a2 loc ofs bf v2 v m', run_to ge K start (State f s k e le m) -> call_cont k = K -> agree e0 e -> sure le ->
  kept e le m -> q (Sassign a1 a2) = true ->
  eval_lvalue ge e le m a1 loc ofs bf -> eval_expr ge e le m a2 v2 -> sem_cast v2 (typeof a2) (typeof a1) m = Some v ->
  assign_loc ge (typeof a1) m loc ofs bf v m' -> kept e le m'.
Proof using BODY.
  intros * R CK AG SU KE Q LV EV SC AS y d b ty I V. destruct (KE _ _ _ _ I V) as [A L]. pose proof A as (J & W & E & T).
  pose proof (q_keeps _ _ _ Q I) as KP. unfold keeps in KP. cbn [fst] in KP. apply andb_true_iff in KP. destruct KP as [K1 K2].
  destruct (Reach.eval_hot _ _ _ _ _ _ _ _ W T E) as [HV HL]. destruct (HL _ _ _ _ LV) as [HA _]. destruct (HA _ _ eq_refl) as (_ & NJ & HB).
  assert (GR: Reach.grows J m J m').
  { apply Reach.grows_same. unfold Mem.valid_block. rewrite (proj2 (Provenance.assign_perm _ _ _ _ _ _ _ _ AS)). auto. }
  split.
- exists J. split; [ | split; [eapply Reach.grown_env; eauto | eapply Reach.grown_temps; eauto]].
  eapply Reach.assign_world; [exact W | exact NJ | exact AS | ]. eapply Reach.value_ok_cast; [ | exact SC]. eapply Reach.value_ok_more; [apply HV; exact EV | ].
  intros H. rewrite H in K1. rewrite orb_false_r in K1. exact K1.
- destruct (hot nobody (Pos.eqb y) true a1) eqn:HOT.
  2: { intros v1 L1. rewrite (same_loads b m) in L1; auto; [ | eapply alone_valid; eauto]. eapply Reach.assign_other; [exact AS | ].
       apply not_true_iff_false. intros X. discriminate (HB X). }
  simpl in K2. unfold puts in K2. cbn [fst snd] in K2. destruct (place_of e0 ce a1) as [[y1 d1] | ] eqn:PL; [ | discriminate K2].
  apply andb_true_iff in K2. destruct K2 as [K2 K3]. apply Pos.eqb_eq in K2. subst y1.
  destruct (place_lvalue _ _ _ _ _ _ _ _ _ AG PL LV) as (-> & (ty1 & V1) & OF & _). assert (loc = b) by congruence. subst loc.
  rewrite !orb_true_iff in K3. destruct K3 as [[[K3 | K3] | K3] | K3].
  + apply Z.leb_le in K3. intros v1 L1. erewrite assign_disjoint in L1; [exact (L _ L1) | exact AS | left; change (sizeof ge) with (sizeof ce); lia].
  + apply Z.leb_le in K3. intros v1 L1. erewrite assign_disjoint in L1; [exact (L _ L1) | exact AS | right; lia].
  + destruct (typeof a1) as [ | | | | t at1 | | | | ] eqn:TY; try discriminate K3. apply andb_true_iff in K3. destruct K3 as [K3 K4]. apply Z.eqb_eq in K3.
    intros v1 L1. rewrite <- K3, <- OF, (assign_exactly _ _ _ _ _ _ _ _ AS) in L1. inv L1.
    destruct (certain_cast _ _ _ _ _ _ _ _ _ _ R CK AG KE EV SC K4 SU) as [-> | X]; [left; reflexivity | ].
    assert (Y: Val.load_result Mptr v = v \/ Val.load_result Mptr v = Vundef) by (unfold Mptr; destruct Archi.ptr64, v; simpl; auto).
    destruct Y as [Y | Y]; rewrite Y; auto.
  + rewrite !andb_true_iff in K3. destruct K3 as [[[CP K3] K4] K5]. apply Z.leb_le in K3. apply Z.leb_le in K4.
    destruct (place_of e0 ce a2) as [[y2 d2] | ] eqn:PL2; [ | discriminate K5]. rewrite !andb_true_iff in K5. destruct K5 as [[CP2 K5] K6].
    apply Z.eqb_eq in K5. apply existsb_exists in K6. destruct K6 as (q1 & I2 & X). apply same_place_true in X. subst q1.
    assert (X: exists b2 o2, v = Vptr b2 o2).
    { unfold copied in CP. inv AS; [match goal with X: access_mode _ = _ |- _ => rewrite X in CP; discriminate CP end | eauto]. }
    destruct X as (b2 & o2 & ->). apply Provenance.cast_ptr in SC. subst v2.
    assert (X: exists ofs2 bf2, eval_lvalue ge e le m a2 b2 ofs2 bf2 /\ ofs2 = o2).
    { unfold copied in CP2. inv EV; try discriminate PL2; try (unfold place_of in PL2; simpl path in PL2; destruct (root_ok _ _); discriminate PL2). match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end;
        try (match goal with X: access_mode _ = _ |- _ => rewrite X in CP2; discriminate CP2 end); eauto.
      match goal with X: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv X end. }
    destruct X as (ofs2 & bf2 & LV2 & ->). destruct (place_lvalue _ _ _ _ _ _ _ _ _ AG PL2 LV2) as (_ & (ty2 & V2) & OF2 & _).
    destruct (KE _ _ _ _ I2 V2) as [_ L2]. intros v1 L1.
    apply L2. rewrite <- OF2, <- OF. eapply assign_copy; [exact AS | exact CP | lia | change (sizeof ge) with (sizeof ce); lia | | exact L1].
    rewrite OF, OF2. apply Z.mod_divide; [ | exact K5]. pose proof (align_chunk_pos Mptr). lia.
Qed.

(** *** Calls *)

Lemma signature_same: forall e a, agree e0 e -> signature sp cl e0 a = signature sp cl e a.
Proof using. intros e a AG. unfold signature. rewrite (agree_callee sp _ _ a AG), (agree_callee cl _ _ a AG). auto. Qed.

(** An argument that gives something to release. *)

Lemma releasable_means: forall s k e le m sg1 al, run_to ge K start (State f s k e le m) -> call_cont k = K -> agree e0 e -> kept e le m -> sure le ->
  releasable e0 ce home G P sg1 al = true ->
  sig_result sg1 = ROwned \/ exists i a1 a', sig_result sg1 = RMoveOf i /\ nth_error al i = Some a1 /\ inner ce a1 = Some a'
    /\ forall w, eval_expr ge e le m a' w -> w = Vundef \/ to_release w.
Proof using BODY.
  unfold releasable; intros * R CK AG KE SU C. destruct (sig_result sg1) as [ | | i | ]; try discriminate C; auto. right.
  destruct (nth_error al i) as [a1 | ] eqn:N; [ | discriminate C]. destruct (inner ce a1) as [a' | ] eqn:IN; [ | discriminate C].
  exists i, a1, a'. repeat (split; auto). intros w EV. eapply certain_value; eauto.
Qed.

(** The pointer that is in the variable. *)

Lemma inner_inside: forall n a a', Inplace.inner_at ce n a = Some a' -> Inplace.inside a a' /\ exists t at1, typeof a' = Tpointer t at1.
Proof using.
  induction n; intros a a' IN; cbn [Inplace.inner_at] in IN; destruct (typeof a) eqn:TY; try discriminate IN; try (inv IN; split; [constructor | eauto]; fail).
  destruct (Inplace.only_member _ _); [ | discriminate IN]. destruct (ce!_) as [co | ]; [ | discriminate IN]. destruct (field_type _ _); [ | discriminate IN].
  apply IHn in IN. destruct IN as [IN PT]. split; auto. eapply Inplace.inside_trans; [ | exact IN]. repeat constructor.
Qed.

Lemma inside_lvalue: forall e le m y ty b a', Inplace.inside (Evar y ty) a' -> e!y = Some (b, ty) -> forall r d ex, path ce a' = Some (r, d, ex) ->
  exists o, eval_lvalue ge e le m a' b o Full.
Proof using.
  intros * I V. induction I; intros r d ex PP; [eexists; constructor; exact V | ].
  simpl in PP. destruct (path ce h) as [[[r1 d1] ex1] | ] eqn:PA; [ | discriminate PP]. destruct (IHI _ _ _ eq_refl) as (o & LV).
  destruct (typeof h) eqn:TY; try discriminate PP; destruct (ce!_) as [co | ] eqn:CO; try discriminate PP.
- destruct (field_offset _ _ _) as [[d' [ | ]] | ] eqn:FO; try discriminate PP.
  eexists. eapply place_struct; [ | exact TY | exact CO | exact FO]. eapply value_load; [exact LV | rewrite TY; apply deref_loc_copy; reflexivity].
- destruct (union_field_offset _ _ _) as [[d' [ | ]] | ] eqn:FO; try discriminate PP.
  eexists. eapply place_union; [ | exact TY | exact CO | exact FO]. eapply value_load; [exact LV | rewrite TY; apply deref_loc_copy; reflexivity].
Qed.

Lemma inner_place: forall y ty a' y1 d, inner ce (Evar y ty) = Some a' -> place_of e0 ce a' = Some (y1, d) ->
  y1 = y /\ is_local e0 y = true /\ exists ex, path ce a' = Some (Evar y ty, d, ex).
Proof using.
  unfold place_of; intros * IN PL. unfold inner in IN; apply inner_inside in IN. destruct IN as [IN _].
  destruct (path ce a') as [[[r d1] ex] | ] eqn:PA; [ | discriminate PL]. pose proof (Inplace.inside_root _ _ _ _ IN _ _ _ PA) as ->.
  destruct (is_local e0 y) eqn:LO; inv PL. eauto.
Qed.

Lemma inside_base: forall a a' y, Inplace.inside a a' -> var_base a = Some (PVar y) -> var_base a' = Some (PVar y) /\ whole_type a' = whole_type a.
Proof using. induction 1; auto. Qed.

Lemma base_inside: forall a y, var_base a = Some (PVar y) -> Inplace.inside (Evar y (whole_type a)) a.
Proof using. induction a; simpl; intros y V; try discriminate; [inv V; constructor | constructor; auto]. Qed.

Lemma part_place: forall q y a' y1 d, inner ce q = Some a' -> var_base q = Some (PVar y) -> place_of e0 ce a' = Some (y1, d) ->
  y1 = y /\ is_local e0 y = true.
Proof using.
  intros * IN VB PL. unfold inner in IN; apply inner_inside in IN. destruct IN as [IN _].
  destruct (inside_base _ _ _ IN VB) as [VB' _]. pose proof (base_inside _ _ VB') as IN'.
  unfold place_of in PL. destruct (path ce a') as [[[r d1] ex] | ] eqn:PA; [ | discriminate PL].
  pose proof (Inplace.inside_root _ _ _ _ IN' _ _ _ PA) as ->. destruct (is_local e0 y) eqn:LO; inv PL. auto.
Qed.

(** The same in a part of a variable. *)

Lemma part_eval: forall e le m q y a' y1 d b v, inner ce q = Some a' -> var_base q = Some (PVar y) -> agree e0 e -> place_of e0 ce a' = Some (y1, d) ->
  e!y = Some (b, whole_type q) -> y1 = y /\ is_local e0 y = true /\ (Mem.load Mptr m b d = Some v -> eval_expr ge e le m a' v).
Proof using.
  intros * IN VB AG PL V. unfold inner in IN; apply inner_inside in IN. destruct IN as [IN (t & at1 & PT)].
  destruct (inside_base _ _ _ IN VB) as [VB' WT]. pose proof (base_inside _ _ VB') as IN'. rewrite WT in IN'.
  pose proof PL as PL0. unfold place_of in PL0. destruct (path ce a') as [[[r d1] ex] | ] eqn:PA; [ | discriminate PL0].
  pose proof (Inplace.inside_root _ _ _ _ IN' _ _ _ PA) as ->. destruct (is_local e0 y) eqn:LO; inv PL0. split; auto. split; auto.
  destruct (inside_lvalue _ le m _ _ _ _ IN' V _ _ _ PA) as (o & LV). destruct (place_lvalue _ _ _ _ _ _ _ _ _ AG PL LV) as (_ & _ & OF & RG1 & RG2).
  intros LD. eapply value_load; [exact LV | ]. rewrite PT in RG2 |- *. eapply deref_loc_value; [reflexivity | ].
  unfold Mem.loadv. rewrite OF. change (sizeof ce (Tpointer t at1)) with (size_chunk Mptr) in RG2. destruct (zle _ _); [exact LD | unfold Ptrofs.max_unsigned in RG2; lia].
Qed.

Lemma inner_eval: forall e le m y ty a' y1 d b v, inner ce (Evar y ty) = Some a' -> agree e0 e -> place_of e0 ce a' = Some (y1, d) -> e!y = Some (b, ty) ->
  y1 = y /\ (Mem.load Mptr m b d = Some v -> eval_expr ge e le m a' v).
Proof using.
  intros * IN AG PL V. destruct (inner_place _ _ _ _ _ IN PL) as (-> & _ & ex & PA). unfold inner in IN; apply inner_inside in IN. destruct IN as [IN (t & at1 & PT)].
  destruct (inside_lvalue _ le m _ _ _ _ IN V _ _ _ PA) as (o & LV). destruct (place_lvalue _ _ _ _ _ _ _ _ _ AG PL LV) as (_ & _ & OF & RG1 & RG2).
  split; [reflexivity | ].
  intros LD. eapply value_load; [exact LV | ]. rewrite PT in RG2 |- *. eapply deref_loc_value; [reflexivity | ].
  unfold Mem.loadv. rewrite OF. change (sizeof ce (Tpointer t at1)) with (size_chunk Mptr) in RG2. destruct (zle _ _); [exact LD | unfold Ptrofs.max_unsigned in RG2; lia].
Qed.

Lemma kept_call: forall o a al k e le m t s1 v m1, run_to ge K start (State f (Scall o a al) k e le m) -> call_cont k = K -> agree e0 e -> Reach.names f e -> sure le ->
  kept e le m -> q (Scall o a al) = true -> loose_step ge (State f (Scall o a al) k e le m) t s1 -> run_to ge (Kcall o f e le k) s1 (Returnstate v (Kcall o f e le k) m1) ->
  kept e (set_opttemp o v le) m1.
Proof using BODY QUIET READING.
  intros * R CK AG NM SU KE Q ST RT y d b ty I V. destruct (KE _ _ _ _ I V) as [A L]. pose proof A as (J & W & E & T).
  pose proof (q_keeps _ _ _ Q I) as KP. unfold keeps in KP. cbn [fst] in KP.
  pose proof ST as ST0. apply Untouched.call_step in ST0. destruct ST0 as (vf & fd & tys & res & cc & tl & args & CF & EF & FF & _ & CV & EL & S1).
  pose proof RT as RT0. rewrite S1 in RT0. apply run_to_runs in RT0. destruct RT0 as (n & RN).
  assert (DONE: forall J', Reach.grows J m J' m1 -> Reach.world ge (only b) J' m1 -> Reach.value_ok (only b) J' m1 false v -> alone y b e (set_opttemp o v le) m1).
  { intros J' GR W' VO. exists J'. split; auto. split; [eapply Reach.grown_env; eauto | ].
    destruct o; simpl; [ | eapply Reach.grown_temps; eauto]. apply Reach.set_temps; auto. eapply Reach.grown_temps; eauto. }
  rewrite !orb_true_iff in KP. destruct KP as [[KP | KP] | KP].
- rewrite forallb_forall in KP.
  destruct (Reach.call_reach true p quiet QUIET (only b) false (Kcall o f e le k) Logic.I J n fd args m v m1 (fun _ => false) W) as (J' & GR & W' & VO & SM); [ | left; auto | exact RN | ].
  { intros j w N. destruct (Reach.args_ok _ _ _ _ _ _ _ _ W E T _ _ _ EL _ _ N) as (a1 & N1 & Z).
    eapply Reach.value_ok_more; [exact Z | ]. intros H. specialize (KP _ (nth_error_In _ _ N1)). rewrite H in KP. discriminate. }
  split; [eauto | ]. intros v1 L1. rewrite (same_loads _ _ _ _ (SM (or_introl eq_refl)) (alone_valid _ _ _ _ _ A)) in L1. auto.
- destruct (Reach.args_hot false p reading READING (only b) true _ _ _ _ _ _ _ _ _ _ _ _ _ eq_refl W NM E T KP EF EL FF) as (h & H1 & H2).
  destruct (Reach.call_reach false p reading READING (only b) true (Kcall o f e le k) Logic.I J n fd args m v m1 h W H1 H2 RN) as (J' & GR & W' & VO & SM).
  split; [eauto | ]. intros v1 L1. rewrite (same_loads _ _ _ _ (SM (or_intror eq_refl)) (alone_valid _ _ _ _ _ A)) in L1. auto.
- apply andb_true_iff in KP. destruct KP as [KP FI].
  destruct (Reach.args_hot true p quiet QUIET (only b) true _ _ _ _ _ _ _ _ _ _ _ _ _ eq_refl W NM E T KP EF EL FF) as (h & H1 & H2).
  destruct (Reach.call_reach true p quiet QUIET (only b) true (Kcall o f e le k) Logic.I J n fd args m v m1 h W H1 H2 RN) as (J' & GR & W' & VO & _).
  split; [eauto | ]. intros v1 L1. right.
  destruct (filled _ _ _ _ _ _ _ _ _) as [q1 | ] eqn:FL; [ | discriminate FI]. apply same_place_true in FI. subst q1.
  unfold filled in FL. rewrite (signature_same e) in FL by auto. destruct (signature sp cl e a) as [sg1 | ] eqn:SG; [ | discriminate FL].
  destruct (sig_out sg1) as [i | ] eqn:SO; [ | discriminate FL]. destruct (nth_error al i) as [a1 | ] eqn:N; [ | discriminate FL].
  destruct a1 as [ | | | | | | | a1 ty1 | | | | | | ]; try discriminate FL. 
  destruct (_ && _) eqn:RL; [ | discriminate FL]. rewrite !andb_true_iff in RL. destruct RL as [[XP RL] VB0]. destruct (inner ce a1) as [a' | ] eqn:IN; [ | discriminate FL].
  destruct (var_base a1) as [[y1 | y1] | ] eqn:VB; [exfalso; clear - VB; induction a1; simpl in VB; try discriminate; auto | | discriminate VB0].
  assert (LO: is_local e0 y1 = true) by (destruct (part_place _ _ _ _ _ IN VB FL); auto).
  assert (LV: e!y1 <> None).
  { intros X. apply AG in X. unfold is_local in LO. rewrite X in LO. discriminate LO. }
  assert (V1: exists b1, e!y1 = Some (b1, whole_type a1)).
  { unfold expects in XP. rewrite CF in XP. destruct (nth_error tys i) as [ty3 | ] eqn:NT; [ | discriminate XP]. apply (converted_extends _ _ _ CV) in NT.
    clear - EL N VB LV NT. revert i N NT. induction EL; intros [ | i] N NT; simpl in N, NT; try discriminate; [ | eauto]. inv N.
    match goal with X: eval_expr _ _ _ _ (Eaddrof _ _) _ |- _ => inv X; [ | match goal with Y: eval_lvalue _ _ _ _ (Eaddrof _ _) _ _ _ |- _ => inv Y end] end.
    match goal with X: eval_lvalue _ _ _ _ a1 _ _ _ |- _ => rename X into LV1 end.
    destruct (e!y1) as [[b1 ty4] | ] eqn:EY; [ | congruence]. destruct (Leaks.base_local _ _ _ _ _ _ _ _ _ LV1 VB _ _ EY) as (-> & <-). eauto. }
  destruct V1 as (b1 & V1). destruct (part_eval e le m1 _ _ _ _ _ _ v1 IN VB AG FL V1) as [<- [_ EV]]. assert (b1 = b) by congruence. subst b1.
  eapply was_left with (o := o) (y := y) (a2 := a'); [exact R | exact CK | exact ST | exact RT | exact SG | exact SO | exact N | exact VB | exact LV | | exact IN | exact (EV L1)].
  eapply releasable_means; eauto.
Qed.

(** *** The run *)

Lemma sure_set: forall le x v, sure le -> spares home x = true -> (G x = true -> v = Vundef \/ to_release v) -> sure (PTree.set x v le).
Proof using BODY.
  intros * [SU HO] SP N. split.
- intros y v1 GY LE. rewrite PTree.gsspec in LE. destruct (peq y x); [inv LE; auto | eauto].
- intros n b ty O NP H. rewrite PTree.gso; [eauto | ]. intros <-. unfold spares in SP. destruct home as [[b' h] | ] eqn:HM; [ | congruence].
  unfold home_of in HM. rewrite O, NP in HM. destruct ty; try discriminate HM. destruct (Inplace.unchanged _ _); [ | discriminate HM]. destruct (Inplace.container_pointer _ _ _ _); inv HM. destruct (peq b' b'); [discriminate | congruence].
Qed.

Lemma ours_over: forall k, ours k -> over K k.
Proof using. induction 1; constructor; auto. Qed.

Ltac no_end :=
  exfalso; pose proof KC as KC1;
  match goal with X: K = _ |- _ => rewrite X in KC1; exact KC1 | X: _ = K |- _ => rewrite <- X in KC1; exact KC1 end.

Lemma inside_step: forall s t s', run_to ge K start s -> inside_run s -> ~ Frames.returned K s -> loose_step ge s t s' -> inside_run s'.
Proof using KC BODY POINTER QUIET READING.
  intros * R IR NR ST. inv IR.
- match goal with X: ours _ |- _ => rename X into OW end. match goal with X: ok _ = true |- _ => rename X into U end.
  match goal with X: sure _ |- _ => rename X into SU end. match goal with X: agree _ _ |- _ => rename X into AG end.
  match goal with X: kept _ _ _ |- _ => rename X into KE end. match goal with X: Reach.names _ _ |- _ => rename X into NM end.
  pose proof ST as ST0. pose proof (every_itself _ U) as Q. apply ok_parts in U.
  inv_loose ST; simpl in U; rewrite ?andb_true_iff in U; repeat match goal with X: _ /\ _ |- _ => destruct X end;
  try (apply in_itself; auto using ok_skip, ok_break, ok_continue; constructor; auto; fail).
  all: try (apply in_itself; auto; inversion OW; subst; try no_end; auto using ok_loop, ok_skip, ok_break, ok_continue; try (constructor; auto; fail); fail).
  + apply in_itself; auto using ok_skip. eapply kept_assign; eauto using ours_call_cont.
  + pose proof (kept_set _ _ _ _ _ _ KE Q ltac:(eassumption)) as KE1.
    apply in_itself; auto using ok_skip. unfold fits in Q. rewrite !andb_true_iff in Q. destruct Q as [_ [Q1 Q]]. apply sure_set; auto. intros GX. rewrite GX in Q. simpl in Q.
    eapply certain_value; eauto using ours_call_cont.
  + eapply in_call; [exact Q | exact SU | exact KE | exact NM | exact OW | exact AG | exact R | exact ST0 | constructor | constructor].
  + pose proof (kept_builtin _ _ _ _ _ _ _ _ _ _ _ KE Q ltac:(eassumption) ltac:(eassumption)) as KE1.
    apply in_itself; auto using ok_skip. unfold fits in Q. destruct optid as [x | ]; simpl; auto.
    rewrite !andb_true_iff in Q. destruct Q as [_ [Q1 Q]]. apply sure_set; auto. intros GX. rewrite GX in Q. discriminate.
  + apply in_itself; auto. destruct b; auto.
  + rewrite (ours_call_cont _ OW). apply at_end; auto.
  + rewrite (ours_call_cont _ OW). apply at_end. intros GI. unfold fits in Q. rewrite GI in Q. apply andb_true_iff in Q. destruct Q as [_ Q]. simpl in Q. eapply certain_result; eauto using ours_call_cont.
  + match goal with X: is_call_cont _ |- _ => apply call_cont_id in X; rewrite <- X end. rewrite (ours_call_cont _ OW). apply at_end; auto.
  + apply in_itself; auto using every_seq, every_select. constructor; auto.
  + match goal with X: find_label _ _ _ = _ |- _ => rewrite (ours_call_cont _ OW) in X; destruct (find_label_ours _ _ _ _ _ ours_end BODY X) end.
    apply in_itself; auto.
- match goal with X: run_to ge (Kcall _ _ _ _ _) _ _ |- _ => rename X into R1 end.
  destruct (classic (Frames.returned (Kcall o f e le k) s)) as [(v & m1 & ->) | N1].
  + match goal with X: q _ = true |- _ => rename X into Q end.
    pose proof (kept_call _ _ _ _ _ _ _ _ _ _ _ ltac:(eassumption) ltac:(eauto using ours_call_cont) ltac:(eassumption) ltac:(eassumption) ltac:(eassumption) ltac:(eassumption) Q ltac:(eassumption) R1) as KE1.
    inv_loose ST. apply in_itself; auto using ok_skip. destruct o as [x | ]; simpl; auto.
    pose proof Q as Q0. unfold fits in Q. rewrite !andb_true_iff in Q. destruct Q as [_ [X1 Q]].
    apply sure_set; auto. intros GX. right. rewrite GX in Q. simpl in Q. unfold result_right in Q. rewrite (signature_same e) in Q by auto.
    destruct (signature sp cl e a) as [sg1 | ] eqn:SG; [ | discriminate Q]. destruct (sig_out sg1) eqn:SO; [discriminate Q | ].
    eapply was_returned with (sg1 := sg1); eauto; [apply ours_call_cont; auto | ]. eapply releasable_means; eauto using ours_call_cont.
  + eapply in_call; eauto; [eapply run_to_step; eauto | eapply step_over; eauto].
- exfalso. apply NR. exists v, m. reflexivity.
Qed.

Hypothesis PARAMS: forall x ty, In (x, ty) (fn_params f) -> G x = true ->
  exists n, nth_error (fn_params f) n = Some (x, ty) /\ nth_error (sig_params sg) n = Some PDrop /\ sig_out sg <> Some n.
Hypothesis CALM: calm vargs m0.

(** When the function starts, nothing points to its variables. *)

Lemma kept_start: forall e le m, alloc_variables ge empty_env m0 (fn_vars f) e m -> bind_parameter_temps (fn_params f) vargs (create_undef_temps (fn_temps f)) = Some le ->
  kept e le m.
Proof using CALM.
  intros * AL BP y d b ty _ V. destruct CALM as (J & W & AR).
  destruct (alloc_new _ _ _ _ _ _ AL) as (A1 & A2 & A3); try (intros * X; unfold empty_env in X; rewrite PTree.gempty in X; discriminate X).
  destruct (Reach.alloc_vars _ _ _ _ _ _ AL) as (B1 & B2 & B3 & _).
  assert (FR: ~ Mem.valid_block m0 b).
  { destruct (B3 _ _ _ V) as [X | [X _]]; auto. unfold empty_env in X. rewrite PTree.gempty in X. discriminate X. }
  assert (OFF: forall b1, Mem.valid_block m0 b1 -> only b b1 = false) by (intros b1 X; apply Untouched.only_other; congruence).
  split; [ | intros v L; left; eapply A3; eauto]. exists J. split; [ | split].
- constructor.
  + intros b' b1 X. apply B2 in X. destruct (Reach.w_mem _ _ _ _ W _ _ X) as [Y | (Y1 & Y2 & _)]; auto.
  + intros b1 X. apply B1. eapply Reach.w_junk; eauto.
  + intros b1 X. unfold Untouched.only in X. apply proj_sumbool_true in X. subst b1. split; [eauto | ].
    destruct (J b) eqn:JB; auto. exfalso. apply FR. eapply Reach.w_junk; eauto.
  + intros id b1 X. destruct (Reach.w_globals _ _ _ _ W _ _ X) as (Y1 & Y2 & _). auto.
- intros x b1 t X. split; [eauto | ]. split.
  + destruct (J b1) eqn:JB; auto. exfalso. destruct (B3 _ _ _ X) as [Y | [Y _]]; [unfold empty_env in Y; rewrite PTree.gempty in Y; discriminate Y | ].
    apply Y. eapply Reach.w_junk; eauto.
  + intros X1. unfold Untouched.only in X1. apply proj_sumbool_true in X1. subst b1. apply Pos.eqb_eq. eauto.
- eapply (Reach.params_ok (only b) J m (fun _ => false) _ O); [exact BP | intros x X; exfalso; clear - X | | apply Reach.undef_temps].
  + revert X. generalize O. induction (fn_params f) as [ | [z t] l]; simpl; intros; [discriminate | eauto].
  + intros j v N b1 o ->. destruct (AR _ (nth_error_In _ _ N) _ _ eq_refl) as (X1 & X2 & _). split; auto. split; auto. rewrite OFF by auto. discriminate.
Qed.

Lemma inside_all: forall s, run_to ge K start s -> s = start \/ inside_run s.
Proof using KC BODY POINTER PARAMS QUIET READING CALM.
  intros s R. remember start as s0 eqn:E in R. induction R; [left; auto | ]. right. specialize (IHR E). subst s1.
  destruct IHR as [-> | IR]; [ | eapply inside_step; eauto].
  match goal with X: loose_step _ _ _ _ |- _ => inv_loose X end.
  match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end.
  apply in_itself; [exact BODY | | eapply kept_start; eauto | eapply Reach.names_alloc; eauto | constructor | ].
  - split; [ | intros n b ty OUT N HM; match goal with X: bind_parameter_temps _ _ _ = _ |- _ => exact (bind_param _ _ _ _ _ _ _ X ltac:(auto) N) end].
    intros x v GX LE. destruct (in_dec peq x (var_names (fn_params f))) as [I | NI].
    + unfold var_names in I. apply in_map_iff in I. destruct I as ([y ty] & <- & I). simpl in *.
      destruct (PARAMS _ _ I GX) as (n & N & D & O).
      match goal with X: bind_parameter_temps _ _ _ = _ |- _ => rewrite (bind_param _ _ _ _ _ _ _ X ltac:(auto) N) in LE end.
      right. eapply was_given; eauto.
    + match goal with X: bind_parameter_temps _ _ _ = _ |- _ => rewrite (bind_other _ _ _ _ _ X NI) in LE end.
      left. eapply Escape.undef_temps; eauto.
  - eapply agree_alloc; eauto. intros x. rewrite !PTree.gempty. tauto.
Qed.

(** An assignment of this call, and not of another call of [f] that it makes. *)

Lemma at_itself: forall s k e le m, run_to ge K start (State f s k e le m) -> call_cont k = K -> ok s = true /\ sure le /\ kept e le m /\ agree e0 e.
Proof using KC BODY POINTER PARAMS QUIET READING CALM.
  intros * R CK. destruct (inside_all _ R) as [E | IR]; [discriminate E | ]. inv IR; [auto 6 | ].
  exfalso. match goal with X: over _ (cont_in _) |- _ => simpl in X; apply over_call_cont in X; [ | exact I]; rename X into OV end.
  match goal with X: ours _ |- _ => apply ours_over, over_height in X; rename X into OW end.
  apply over_height in OV. rewrite CK in OV. simpl in OV. lia.
Qed.

Lemma at_return: forall v m, gives = true -> run_to ge K start (Returnstate v K m) -> v = Vundef \/ to_release v.
Proof using KC BODY POINTER PARAMS QUIET READING CALM.
  intros * GI R. destruct (inside_all _ R) as [E | IR]; [discriminate E | ]. inv IR; [ | auto].
  exfalso. match goal with X: over _ (cont_in _) |- _ => simpl in X; rename X into OV end.
  match goal with X: ours _ |- _ => apply ours_over, over_height in X; rename X into OW end.
  apply over_height in OV. simpl in OV. lia.
Qed.

End MEANING.

(** Whatever the arguments and the memory are, if no pointer is to a block that does not exist yet: a pointer that this function assigns to memory, except to its own variables and to numbers, is to be released.
  This is also so for the only pointer of a structure that it assigns: see [carried]. *)

Definition stores_released_but (plain: type -> bool) (sp cl: spec) (p: program) (f: function) (sg: fsig) : Prop :=
  forall K vargs m0, is_call_cont K -> calm p vargs m0 ->
  forall a1 a2 k e le m v,
  run_to (globalenv p) K (Callstate (Internal f) vargs K m0) (State f (Sassign a1 a2) k e le m) -> call_cont k = K ->
  plain (typeof a1) = false -> own_place e a1 = false ->
  eval_expr (globalenv p) e le m (carried (prog_comp_env p) a2) v -> v = Vundef \/ to_release sp cl p f sg K vargs m0 v.

Definition stores_released (sp cl: spec) (p: program) : function -> fsig -> Prop := stores_released_but (numbers_only (prog_comp_env p) 20) sp cl p.

Lemma given_params: forall out params ml n x, In x (given_ones out n params ml) ->
  exists i ty, nth_error params i = Some (x, ty) /\ nth_error ml i = Some PDrop /\ out <> Some (n + i)%nat.
Proof.
  induction params as [ | [y ty] params IH]; intros ml n x I; [contradiction | ]. destruct ml as [ | m0 ml]; [contradiction | ].
  assert (R: In x (given_ones out (S n) params ml) -> exists i ty0, nth_error ((y, ty) :: params) i = Some (x, ty0) /\ nth_error (m0 :: ml) i = Some PDrop /\ out <> Some (n + i)%nat).
  { intros J. destruct (IH _ _ _ J) as (i & t & A & B & C). exists (S i), t. rewrite Nat.add_succ_r. auto. }
  simpl in I. destruct m0; auto.
  destruct (match out with Some i => Nat.eqb i n | None => false end) eqn:E; auto.
  destruct I as [<- | I]; auto. exists O, ty. rewrite Nat.add_0_r. repeat split; auto. intros ->. rewrite Nat.eqb_refl in E. discriminate.
Qed.

Lemma own_place_same: forall e e' a, agree e e' -> own_place e a = own_place e' a.
Proof.
  induction a; simpl; intros A; auto. unfold is_local. specialize (A i). destruct (e!i), (e'!i); auto; exfalso; intuition discriminate.
Qed.

Lemma given_right: forall T ce plain gives sp cl f sg, list_norepet (var_names (fn_params f)) -> all_released_but T ce plain gives sp cl f sg = true ->
  forall x ty, In (x, ty) (fn_params f) -> member (fst (surely T ce sp cl f sg)) x = true ->
  exists n, nth_error (fn_params f) n = Some (x, ty) /\ nth_error (sig_params sg) n = Some PDrop /\ sig_out sg <> Some n.
Proof.
  intros * NR C x ty I M. unfold all_released_but in C. apply andb_true_iff in C. destruct C as [C1 C2]. rewrite forallb_forall in C1.
  specialize (C1 _ I). simpl in C1. rewrite M in C1. simpl in C1. apply existsb_exists in C1. destruct C1 as (y & J & E).
  apply Pos.eqb_eq in E. subst y. destruct (given_params _ _ _ _ _ J) as (i & t & A & B & D). exists i. split; auto. rewrite A.
  apply nth_error_In in A. f_equal. f_equal. clear - NR I A. revert NR I A. generalize (fn_params f). induction l as [ | [z u] l IH]; simpl; [tauto | ].
  intros N [E | I] [E1 | I1]; inv N; try congruence; auto; exfalso; match goal with X: ~ In _ _ |- _ => apply X end.
- inv E. apply (in_map fst) in I1. exact I1.
- inv E1. apply (in_map fst) in I. exact I.
Qed.

Lemma certain_store: forall sp cl e e0 ce local quiet reading plain gives home G P a1 a2, agree e0 e -> plain (typeof a1) = false -> own_place e a1 = false ->
  fits sp cl e0 ce local quiet reading plain gives home G P (Sassign a1 a2) = true -> certain e0 ce home G P (carried ce a2) = true.
Proof.
  intros * AG NU OP Q. unfold fits in Q. rewrite NU, (own_place_same _ _ _ AG), OP in Q. apply andb_true_iff in Q. exact (proj2 Q).
Qed.

Lemma stores_sound_but: forall T plain sp cl p f sg, right_tables p T -> list_norepet (var_names (fn_params f)) ->
  all_released_but T (prog_comp_env p) plain false sp cl f sg = true -> stores_released_but plain sp cl p f sg.
Proof.
  intros * [TQ TR] NR C K vargs m0 KC CA * R CK NU OP EV. pose proof (given_right _ _ _ _ _ _ _ _ NR C) as PA.
  unfold all_released_but in C. apply andb_true_iff in C. destruct C as [_ C2].
  revert PA C2. generalize (surely T (prog_comp_env p) sp cl f sg). intros g PA C2.
  destruct (at_itself sp cl p f sg K vargs m0 KC _ false _ _ TQ TR _ _ C2 ltac:(discriminate) PA CA _ _ _ _ _ R CK) as (Q & SU & KE & AG).
  apply every_itself, (certain_store _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ AG NU OP) in Q.
  exact (certain_value sp cl p f sg K vargs m0 _ _ _ _ _ _ C2 _ _ _ _ _ _ _ R CK AG KE EV Q SU).
Qed.

Theorem stores_sound: forall T sp cl p f sg, right_tables p T -> list_norepet (var_names (fn_params f)) ->
  all_released T sp cl (prog_comp_env p) f sg = true -> stores_released sp cl p f sg.
Proof. intros T sp cl p f sg RT NR C. exact (stores_sound_but _ _ _ _ _ _ _ RT NR C). Qed.

(** What the function returns is to be released. *)

Definition returns_released (sp cl: spec) (p: program) (f: function) (sg: fsig) : Prop :=
  forall K vargs m0 v m, is_call_cont K -> calm p vargs m0 ->
  run_to (globalenv p) K (Callstate (Internal f) vargs K m0) (Returnstate v K m) -> v = Vundef \/ to_release sp cl p f sg K vargs m0 v.

Theorem returns_sound: forall T sp cl p f sg, right_tables p T -> list_norepet (var_names (fn_params f)) ->
  result_released T sp cl (prog_comp_env p) f sg = true -> returns_released sp cl p f sg.
Proof.
  intros * [TQ TR] NR C K vargs m0 v m KC CA R. unfold result_released in C. apply andb_true_iff in C. destruct C as [RP C]. pose proof (given_right _ _ _ _ _ _ _ _ NR C) as PA.
  unfold all_released_but in C. apply andb_true_iff in C. destruct C as [_ C2].
  revert PA C2. generalize (surely T (prog_comp_env p) sp cl f sg). intros g PA C2.
  exact (at_return sp cl p f sg K vargs m0 KC _ true _ _ TQ TR _ _ C2 (fun _ => RP) PA CA _ _ eq_refl R).
Qed.
