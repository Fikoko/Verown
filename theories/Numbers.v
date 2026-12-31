(** * Where structures hold numbers

  In Clight, a variable of a 64-bit integer type can hold a pointer: [(size_t) p] is [p] itself. So
  the length that a container keeps next to its items could be a pointer to them, as far as
  the semantics goes. The proofs exclude this with an invariant: the 64-bit integer fields of
  a variable never hold a pointer to a tracked resource.

  The same is known of all other bytes that are not part of a pointer: smaller numbers, which cannot
  hold one anyway, and the unused bytes between fields. So a structure with no pointers in it can be copied
  freely.

  This file defines the bytes of a structure that this is about, and a way to see
  from an expression which part of a variable it stands for. *)

From compcert Require Import Coqlib Maps AST Integers Values Memory Memdata Globalenvs Events.
From compcert Require Import Ctypes Cop Clight.
From Verown Require Import Loose.
From Stdlib Require Import Classical.

Definition is_long (ty: type) : bool := match ty with Tlong _ _ => true | _ => false end.
(** A smaller number, or one with a fraction. The semantics never lets it be a pointer. *)
Definition is_small (ty: type) : bool := match ty with Tint _ _ _ | Tfloat _ _ => true | _ => false end.
Definition is_struct (ty: type) : bool := match ty with Tstruct _ _ => true | _ => false end.
Definition is_pointer (ty: type) : bool := match ty with Tpointer _ _ => true | _ => false end.

(** A parameter of this type refers to a variable of type [pointee ty]: a structure is passed by
  reference in Clight, and copied by the callee. *)

Definition pointee (ty: type) : type := match ty with Tpointer ty _ => ty | _ => ty end.

Section NUMBERS.

Variable ce: composite_env.

(** Byte [x] of a value of type [ty] belongs to a number, or to none of the fields. Nothing is known of
  unions, and of what is next to a bit-field. *)

Inductive number : type -> Z -> Prop :=
  | number_long: forall s a x, 0 <= x < sizeof ce (Tlong s a) -> number (Tlong s a) x
  | number_small: forall ty x, is_small ty = true -> 0 <= x < sizeof ce ty -> number ty x
  | number_array: forall ty n a k x, 0 <= k < n -> number ty x -> number (Tarray ty n a) (sizeof ce ty * k + x)
  | number_gap: forall id a co x, ce!id = Some co -> 0 <= x < sizeof ce (Tstruct id a) ->
      (forall i d bf ty, field_offset ce i (co_members co) = Errors.OK (d, bf) ->
         field_type i (co_members co) = Errors.OK ty -> bf = Full /\ ~ (d <= x < d + sizeof ce ty)) ->
      number (Tstruct id a) x
  | number_field: forall id a co i d ty x,
      ce!id = Some co -> field_offset ce i (co_members co) = Errors.OK (d, Full) ->
      field_type i (co_members co) = Errors.OK ty ->
      0 <= d -> d + sizeof ce ty <= sizeof ce (Tstruct id a) ->
      number ty x -> number (Tstruct id a) (d + x).

(** The same for a variable. A variable that is itself a number may hold anything. *)

Definition numeric (ty: type) (x: Z) : Prop := is_struct ty = true /\ number ty x.

Lemma number_range: forall ty x, number ty x -> 0 <= x < sizeof ce ty.
Proof.
  induction 1; auto; [ | lia]. simpl. rewrite Z.max_r by lia.
  pose proof (sizeof_pos ce ty). nia.
Qed.

(** All bytes of the type are like that. *)

Fixpoint numbers_only (n: nat) (ty: type) : bool :=
  match n with
  | O => false
  | S n =>
      match ty with
      | Tint _ _ _ | Tlong _ _ | Tfloat _ _ => true
      | Tarray ty _ _ => numbers_only n ty
      | Tstruct id a =>
          match ce!id with
          | Some co =>
              forallb (fun m =>
                match field_offset ce (name_member m) (co_members co), field_type (name_member m) (co_members co) with
                | Errors.OK (d, Full), Errors.OK ty' =>
                    (0 <=? d) && (d + sizeof ce ty' <=? sizeof ce (Tstruct id a)) && numbers_only n ty'
                | _, _ => false end) (co_members co)
          | None => false end
      | _ => false end
  end.

Lemma field_member: forall i ms ty, field_type i ms = Errors.OK ty -> exists m, In m ms /\ name_member m = i.
Proof.
  induction ms; simpl; intros ty F; [discriminate | ].
  destruct (ident_eq i (name_member a)); [eauto | ]. destruct (IHms _ F) as (m & A & B); eauto.
Qed.

Lemma numbers_only_ok: forall n ty x, numbers_only n ty = true -> 0 <= x < sizeof ce ty -> number ty x.
Proof.
  induction n; intros ty x N R; [discriminate | ]. destruct ty; try discriminate N.
- apply number_small; auto.
- apply number_long; auto.
- apply number_small; auto.
- simpl in N, R. pose proof (sizeof_pos ce ty) as SP.
  assert (S0: sizeof ce ty > 0) by nia. assert (Z0: 0 < z) by (destruct (Z_lt_dec 0 z); auto; rewrite Z.max_l in R by lia; lia).
  rewrite Z.max_r in R by lia.
  rewrite (Z_div_mod_eq_full x (sizeof ce ty)). pose proof (Z_mod_lt x _ S0) as ML.
  apply number_array; [ | apply IHn; auto].
  split; [apply Z.div_pos; lia | apply Z.div_lt_upper_bound; lia].
- cbn [numbers_only] in N. destruct (ce!i) as [co | ] eqn:CO; [ | discriminate].
  rewrite forallb_forall in N.
  assert (Q: forall j d bf ty, field_offset ce j (co_members co) = Errors.OK (d, bf) ->
    field_type j (co_members co) = Errors.OK ty ->
    bf = Full /\ 0 <= d /\ d + sizeof ce ty <= sizeof ce (Tstruct i a) /\ numbers_only n ty = true).
  { intros j d bf ty FO FT. destruct (field_member _ _ _ FT) as (mb & I & <-). specialize (N _ I). simpl in N.
    rewrite FO, FT in N. destruct bf; [ | discriminate]. rewrite !andb_true_iff, !Z.leb_le in N. tauto. }
  destruct (classic (exists j d bf ty, field_offset ce j (co_members co) = Errors.OK (d, bf)
    /\ field_type j (co_members co) = Errors.OK ty /\ d <= x < d + sizeof ce ty)) as [(j & d & bf & ty & FO & FT & RX) | NO].
  + destruct (Q _ _ _ _ FO FT) as (-> & Q1 & Q2 & Q3). replace x with (d + (x - d)) by lia.
    eapply number_field; eauto. apply IHn; auto. lia.
  + eapply number_gap; eauto. intros j d bf ty FO FT. split; [apply (Q _ _ _ _ FO FT) | ].
    intros RX. apply NO. eauto 8.
Qed.

(** The same, except for one pointer, which is at [lo]. *)

Fixpoint sole (n: nat) (ty: type) (lo: Z) : bool :=
  match n with
  | O => false
  | S n =>
      match ty with
      | Tpointer _ _ => lo =? 0
      | Tstruct id a =>
          match ce!id with
          | Some co =>
              forallb (fun m =>
                match field_offset ce (name_member m) (co_members co), field_type (name_member m) (co_members co) with
                | Errors.OK (d, Full), Errors.OK ty' =>
                    (0 <=? d) && (d + sizeof ce ty' <=? sizeof ce (Tstruct id a)) && (numbers_only n ty' || sole n ty' (lo - d))
                | _, _ => false end) (co_members co)
          | None => false end
      | _ => false end
  end.

Lemma sole_ok: forall n ty lo x, sole n ty lo = true -> 0 <= x < sizeof ce ty ->
  number ty x \/ lo <= x < lo + 8.
Proof.
  induction n; intros ty lo x N R; [discriminate | ]. destruct ty; try discriminate N.
- simpl in N, R. change Archi.ptr64 with true in R. apply Z.eqb_eq in N. right. lia.
- cbn [sole] in N. destruct (ce!i) as [co | ] eqn:CO; [ | discriminate].
  rewrite forallb_forall in N.
  assert (Q: forall j d bf ty, field_offset ce j (co_members co) = Errors.OK (d, bf) ->
    field_type j (co_members co) = Errors.OK ty ->
    bf = Full /\ 0 <= d /\ d + sizeof ce ty <= sizeof ce (Tstruct i a)
    /\ numbers_only n ty || sole n ty (lo - d) = true).
  { intros j d bf ty FO FT. destruct (field_member _ _ _ FT) as (mb & I & <-). specialize (N _ I). simpl in N.
    rewrite FO, FT in N. destruct bf; [ | discriminate]. rewrite !andb_true_iff, !Z.leb_le in N. tauto. }
  destruct (classic (exists j d bf ty, field_offset ce j (co_members co) = Errors.OK (d, bf)
    /\ field_type j (co_members co) = Errors.OK ty /\ d <= x < d + sizeof ce ty)) as [(j & d & bf & ty & FO & FT & RX) | NO].
  + destruct (Q _ _ _ _ FO FT) as (-> & Q1 & Q2 & Q3).
    assert (Z: number ty (x - d) \/ lo - d <= x - d < lo - d + 8).
    { apply orb_true_iff in Q3. destruct Q3 as [Q3 | Q3]; [left; eapply numbers_only_ok; eauto; lia | apply (IHn _ _ _ Q3); lia]. }
    destruct Z as [Z | Z]; [left | right; lia]. replace x with (d + (x - d)) by lia. eapply number_field; eauto.
  + left. eapply number_gap; eauto. intros j d bf ty FO FT. split; [apply (Q _ _ _ _ FO FT) | ].
    intros RX. apply NO. eauto 8.
Qed.

(** The part of a variable that [a] stands for: the expression for the whole variable, and an
  offset. The last component is false if the part is inside a union. *)

Definition root_ok (r: expr) : bool := sizeof ce (typeof r) <=? Ptrofs.max_unsigned.

Fixpoint path (a: expr) : option (expr * Z * bool) :=
  match a with
  | Evar _ _ | Ederef _ _ => if root_ok a then Some (a, 0, true) else None
  | Efield a i ty =>
      match path a with
      | Some (r, d, ex) =>
          match typeof a with
          | Tstruct id _ =>
              match ce!id with
              | Some co =>
                  match field_offset ce i (co_members co), field_type i (co_members co) with
                  | Errors.OK (d', Full), Errors.OK ty' =>
                      if type_eq ty ty' && (0 <=? d') && (d' + sizeof ce ty <=? sizeof ce (typeof a))
                      then Some (r, d + d', ex) else None
                  | _, _ => None end
              | None => None end
          | Tunion id _ =>
              match ce!id with
              | Some co =>
                  match union_field_offset ce i (co_members co) with
                  | Errors.OK (d', Full) =>
                      if (0 <=? d') && (d' + sizeof ce ty <=? sizeof ce (typeof a))
                      then Some (r, d + d', false) else None
                  | _ => None end
              | None => None end
          | _ => None end
      | None => None end
  | _ => None
  end.

Lemma path_root: forall a r d ex, path a = Some (r, d, ex) ->
  root_ok r = true /\ (exists x ty, r = Evar x ty) \/ root_ok r = true /\ (exists p ty, r = Ederef p ty).
Proof.
  induction a; simpl; intros r d ex P; try discriminate.
- destruct (root_ok _) eqn:R; inv P. left; eauto.
- destruct (root_ok _) eqn:R; inv P. right; eauto.
- destruct (path a) as [[[r0 d0] ex0] | ]; [ | discriminate].
  assert (r = r0).
  { destruct (typeof a); try discriminate; destruct (ce!_); try discriminate.
    - destruct (field_offset _ _ _) as [[d' []] | ]; try discriminate.
      destruct (field_type _ _); try discriminate. destruct (_ && _); inv P; auto.
    - destruct (union_field_offset _ _ _) as [[d' []] | ]; try discriminate.
      destruct (_ && _); inv P; auto. }
  subst; eauto.
Qed.

Lemma path_range: forall a r d ex, path a = Some (r, d, ex) ->
  0 <= d /\ d + sizeof ce (typeof a) <= sizeof ce (typeof r).
Proof.
  induction a; simpl; intros r d ex P; try discriminate.
- destruct (root_ok _); inv P. simpl. lia.
- destruct (root_ok _); inv P. simpl. lia.
- destruct (path a) as [[[r0 d0] ex0] | ]; [ | discriminate]. destruct (IHa _ _ _ eq_refl).
  destruct (typeof a) eqn:TA; try discriminate; destruct (ce!_); try discriminate.
  + destruct (field_offset _ _ _) as [[d' []] | ]; try discriminate.
    destruct (field_type _ _); try discriminate. destruct (_ && _) eqn:C; inv P.
    rewrite !andb_true_iff, !Z.leb_le in C. lia.
  + destruct (union_field_offset _ _ _) as [[d' []] | ]; try discriminate.
    destruct (_ && _) eqn:C; inv P. rewrite !andb_true_iff, !Z.leb_le in C. lia.
Qed.

(** The numbers of the part are numbers of the whole. *)

Lemma path_number: forall a r d ex x, path a = Some (r, d, ex) -> ex = true ->
  number (typeof a) x -> number (typeof r) (d + x).
Proof.
  induction a; simpl; intros r d ex x P X N; try discriminate.
- destruct (root_ok _); inv P. exact N.
- destruct (root_ok _); inv P. exact N.
- destruct (path a) as [[[r0 d0] ex0] | ]; [ | discriminate].
  destruct (typeof a) eqn:TA; try discriminate; destruct (ce!_) as [co | ] eqn:CO; try discriminate.
  + destruct (field_offset _ _ _) as [[d' []] | ] eqn:FO; try discriminate.
    destruct (field_type _ _) as [ty' | ] eqn:FT; try discriminate.
    destruct (_ && _) eqn:C; [ | discriminate]. inv P. rewrite !andb_true_iff, !Z.leb_le in C.
    destruct C as [[C1 C2] C3]. apply proj_sumbool_true in C1. subst ty'.
    rewrite <- Z.add_assoc. eapply IHa; eauto. eapply number_field; eauto.
  + destruct (union_field_offset _ _ _) as [[d' []] | ]; try discriminate.
    destruct (_ && _); inv P. discriminate.
Qed.

(** The numbers of the whole that are in the part are numbers of the part. *)

Lemma number_path: forall a r d ex x, path a = Some (r, d, ex) ->
  0 <= x < sizeof ce (typeof a) -> number (typeof r) (d + x) -> ex = true /\ number (typeof a) x.
Proof.
  induction a; simpl; intros r d ex x P R N; try discriminate.
- destruct (root_ok _); inv P. auto.
- destruct (root_ok _); inv P. auto.
- destruct (path a) as [[[r0 d0] ex0] | ]; [ | discriminate].
  destruct (typeof a) eqn:TA; try discriminate; destruct (ce!_) as [co | ] eqn:CO; try discriminate.
  + destruct (field_offset _ _ _) as [[d' []] | ] eqn:FO; try discriminate.
    destruct (field_type _ _) as [ty' | ] eqn:FT; try discriminate.
    destruct (_ && _) eqn:C; [ | discriminate]. inv P. rewrite !andb_true_iff, !Z.leb_le in C.
    destruct C as [[C1 C2] C3]. apply proj_sumbool_true in C1. subst ty'.
    rewrite <- Z.add_assoc in N. destruct (IHa _ _ _ (d' + x) eq_refl) as (EX & M); [lia | exact N | ].
    split; auto. inv M; [discriminate | exfalso | ]; assert (co0 = co) by congruence; subst co0.
    { match goal with Y: forall _ _ _ _, _ -> _ -> _ |- _ => destruct (Y _ _ _ _ FO FT) as [_ Z]; apply Z; lia end. }
    match goal with Y: number ?t ?y |- _ => pose proof (number_range _ _ Y) as RY end.
    destruct (peq i1 i).
    * subst i1. assert (d = d') by congruence. assert (ty = t) by congruence. subst.
      match goal with Y: number ?t ?y |- number _ ?z => replace z with y by lia; auto end.
    * exfalso.
      match goal with F1: field_offset _ i1 _ = _, F2: field_type i1 _ = _ |- _ =>
        destruct (field_offset_no_overlap _ _ _ _ _ _ _ _ _ _ F1 F2 FO FT ltac:(auto)) as [Q | Q] end;
      unfold layout_start, layout_width, bitsizeof in Q; lia.
  + destruct (union_field_offset _ _ _) as [[d' []] | ]; try discriminate.
    destruct (_ && _) eqn:C; [ | discriminate]. inv P. rewrite !andb_true_iff, !Z.leb_le in C.
    exfalso. rewrite <- Z.add_assoc in N. destruct (IHa _ _ _ (d' + x) eq_refl) as (_ & M); [lia | exact N | ].
    inv M; discriminate.
Qed.

(** An assignment to [a] replaces every pointer in the variable that [a] is a part of. So it is as good as an assignment
  to the whole variable. *)

Definition overwrites (a: expr) : bool :=
  match a with
  | Evar _ _ => true
  | Efield _ _ _ =>
      match path a with
      | Some (Evar _ ty, d, true) => is_struct ty && is_pointer (typeof a) && sole 20 ty d
      | _ => false end
  | _ => false
  end.

(** The part [a] of a structure is a number. *)

Definition number_place (a: expr) : bool :=
  match path a with Some (Evar _ ty, _, true) => is_struct ty | _ => false end.

(** Two types with their numbers at the same places. *)

Definition alike (t1 t2: type) : bool :=
  match t1, t2 with Tstruct i _, Tstruct j _ => proj_sumbool (peq i j) | _, _ => false end.

Lemma alike_number: forall t1 t2 x, alike t1 t2 = true -> number t1 x -> number t2 x.
Proof.
  unfold alike; intros t1 t2 x A N. destruct t1; try discriminate. destruct t2; try discriminate.
  apply proj_sumbool_true in A. subst. inv N; [discriminate | eapply number_gap | eapply number_field]; eauto.
Qed.

Lemma alike_size: forall t1 t2, alike t1 t2 = true -> sizeof ce t1 = sizeof ce t2.
Proof.
  unfold alike; intros t1 t2 A. destruct t1; try discriminate. destruct t2; try discriminate.
  apply proj_sumbool_true in A. subst. reflexivity.
Qed.

Lemma alike_sym: forall t1 t2, alike t1 t2 = alike t2 t1.
Proof.
  unfold alike. destruct t1, t2; auto. destruct (peq i i0), (peq i0 i); simpl; congruence.
Qed.

End NUMBERS.

(** ** Evaluation *)

Section EVAL.

Variables (ge: genv) (e: env) (le: temp_env) (m: mem).

Lemma path_value: forall a loc ofs, access_mode (typeof a) = By_copy \/ access_mode (typeof a) = By_reference ->
  eval_expr ge e le m a (Vptr loc ofs) -> forall r d ex, path ge a = Some (r, d, ex) ->
  exists bf, eval_lvalue ge e le m a loc ofs bf.
Proof.
  intros a loc ofs AM EV r d ex P. inv EV; try discriminate P.
  2: match goal with X: fits_type _ _ |- _ => destruct X as (c & Y & _) end; destruct AM; simpl in *; congruence.
  match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end;
  try (destruct AM; congruence); eauto.
  match goal with X: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv X end.
Qed.

Lemma path_eval: forall a loc ofs bf, eval_lvalue ge e le m a loc ofs bf ->
  forall r d ex, path ge a = Some (r, d, ex) ->
  bf = Full /\ exists o0, eval_lvalue ge e le m r loc o0 Full
    /\ (Ptrofs.unsigned o0 + sizeof ge (typeof r) <= Ptrofs.max_unsigned ->
        Ptrofs.unsigned ofs = Ptrofs.unsigned o0 + d).
Proof.
  induction a; intros loc ofs bf LV r d ex P; try discriminate.
- simpl in P. destruct (root_ok _ _); inv P. assert (bf = Full) by (inv LV; auto). subst.
  split; auto. exists ofs. split; auto. lia.
- simpl in P. destruct (root_ok _ _); inv P. assert (bf = Full) by (inv LV; auto). subst.
  split; auto. exists ofs. split; auto. lia.
- pose proof (path_range ge _ _ _ _ P) as RG. simpl in P, RG.
  destruct (path ge a) as [[[r0 d0] ex0] | ] eqn:PA; [ | discriminate].
  pose proof (path_range ge _ _ _ _ PA) as RA.
  pose proof (sizeof_pos ge t) as SP.
  assert (ADD: forall ofs0 o0 d', Ptrofs.unsigned o0 + sizeof ge (typeof r0) <= Ptrofs.max_unsigned ->
     Ptrofs.unsigned ofs0 = Ptrofs.unsigned o0 + d0 -> 0 <= d' ->
     d0 + d' + sizeof ge t <= sizeof ge (typeof r0) ->
     Ptrofs.unsigned (Ptrofs.add ofs0 (Ptrofs.repr d')) = Ptrofs.unsigned o0 + (d0 + d')).
  { intros ofs0 o0 d' B1 B2 B3 B4. pose proof (Ptrofs.unsigned_range_2 o0).
    unfold Ptrofs.add. rewrite (Ptrofs.unsigned_repr d') by lia. rewrite Ptrofs.unsigned_repr; lia. }
  inv LV; match goal with X: typeof a = _ |- _ => rewrite X in P; rename X into TA end;
  match goal with X: eval_expr _ _ _ _ a _ |- _ =>
    destruct (path_value _ _ _ ltac:(rewrite TA; auto) X _ _ _ PA) as (bf0 & LA) end;
  destruct (IHa _ _ _ LA _ _ _ eq_refl) as (_ & o0 & L0 & O0);
  match goal with X: _ ! _ = Some _ |- _ => rewrite X in P end;
  match goal with X: _ = Errors.OK _ |- _ => rewrite X in P end;
  destruct bf; try discriminate.
  + destruct (field_type _ _); try discriminate. destruct (_ && _) eqn:C; inv P.
    rewrite !andb_true_iff, !Z.leb_le in C. split; auto. exists o0. split; auto.
    intros B. apply ADD; auto; lia.
  + destruct (_ && _) eqn:C; inv P.
    rewrite !andb_true_iff, !Z.leb_le in C. split; auto. exists o0. split; auto.
    intros B. apply ADD; auto; lia.
Qed.

End EVAL.

(** ** Structures with one pointer *)

(** The offset of the only pointer in the type, which can be in a structure inside. All else there is numbers. *)

Fixpoint pointer_within (n: nat) (ce: composite_env) (ty: type) : option Z :=
  match n with
  | O => None
  | S n =>
      match ty with
      | Tpointer _ _ => Some 0
      | Tstruct id a =>
          match ce!id with
          | Some co =>
              let ms := co_members co in
              match find (fun m => negb (numbers_only ce 20 (type_member m))) ms with
              | None => None
              | Some m0 =>
                  match field_offset ce (name_member m0) ms, pointer_within n ce (type_member m0) with
                  | Errors.OK (d0, Full), Some d1 =>
                      if (0 <=? d0) && (d0 + sizeof ce (type_member m0) <=? sizeof ce ty) && forallb (fun m =>
                        match field_offset ce (name_member m) ms, field_type (name_member m) ms with
                        | Errors.OK (d, Full), Errors.OK ty' =>
                            Z.eqb d d0 && proj_sumbool (type_eq ty' (type_member m0))
                            || (0 <=? d) && (d + sizeof ce ty' <=? sizeof ce ty) && numbers_only ce 20 ty'
                        | _, _ => false end) ms
                      then Some (d0 + d1) else None
                  | _, _ => None end
              end
          | None => None end
      | _ => None
      end
  end.

Definition pointer_slot : composite_env -> type -> option Z := pointer_within 20.

Lemma pointer_within_size: forall n ce ty d, pointer_within n ce ty = Some d -> 0 <= d /\ d + 8 <= sizeof ce ty.
Proof.
  induction n; intros ce ty d O; [discriminate O | ]. cbn [pointer_within] in O.
  destruct ty; try discriminate; [inv O; change (sizeof ce (Tpointer _ _)) with 8; lia | ]. destruct (ce!i); try discriminate.
  destruct (find _ _) as [m0 | ]; try discriminate. destruct (field_offset _ _ _) as [[d0 [ | ]] | ]; try discriminate.
  destruct (pointer_within n ce (type_member m0)) as [d1 | ] eqn:P; try discriminate. apply IHn in P.
  destruct (_ && _) eqn:Q; inv O. rewrite !andb_true_iff, !Z.leb_le in Q. lia.
Qed.

Lemma pointer_slot_size: forall ce ty d, pointer_slot ce ty = Some d -> 0 <= d /\ d + 8 <= sizeof ce ty.
Proof. intros. eapply pointer_within_size; eauto. Qed.

Lemma pointer_within_rest: forall n ce ty d x, pointer_within n ce ty = Some d -> 0 <= x < sizeof ce ty -> x < d \/ d + 8 <= x -> number ce ty x.
Proof.
  induction n; intros ce ty dp x O R BE; [discriminate O | ]. cbn [pointer_within] in O.
  destruct ty; try discriminate; [inv O; change (sizeof ce (Tpointer _ _)) with 8 in R; lia | ]. destruct (ce!i) as [co | ] eqn:CO; try discriminate.
  set (ms := co_members co) in *.
  destruct (find _ ms) as [m0 | ] eqn:FI; try discriminate. destruct (field_offset ce (name_member m0) ms) as [[d0 [ | ]] | ]; try discriminate.
  destruct (pointer_within n ce (type_member m0)) as [d1 | ] eqn:P; try discriminate.
  destruct (_ && _) eqn:Q; inv O. rewrite !andb_true_iff, !Z.leb_le in Q. destruct Q as [[Q1 Q2] Q]. rewrite forallb_forall in Q.
  set (covers := fun m => match field_offset ce (name_member m) ms, field_type (name_member m) ms with
                          | Errors.OK (d, _), Errors.OK ty' => (d <=? x) && (x <? d + sizeof ce ty')
                          | _, _ => false end).
  destruct (existsb covers ms) eqn:EX.
- apply existsb_exists in EX. destruct EX as (m & I & C). specialize (Q _ I). unfold covers in C.
  destruct (field_offset ce (name_member m) ms) as [[d2 [ | ]] | ] eqn:FO1; try discriminate.
  destruct (field_type (name_member m) ms) as [ty1 | ] eqn:FT1; try discriminate.
  apply andb_true_iff in C. destruct C as [C1 C2]. apply Z.leb_le in C1. apply Z.ltb_lt in C2.
  replace x with (d2 + (x - d2)) by lia. apply orb_true_iff in Q. destruct Q as [Q | Q].
  + apply andb_true_iff in Q. destruct Q as [Q3 Q4]. apply Z.eqb_eq in Q3. apply proj_sumbool_true in Q4. subst d2 ty1.
    eapply number_field; eauto. eapply IHn; [exact P | lia | lia].
  + rewrite !andb_true_iff, !Z.leb_le in Q. destruct Q as [[O1 O2] O3].
    eapply number_field; eauto. eapply numbers_only_ok; eauto. lia.
- eapply number_gap; eauto. intros i1 d2 bf1 ty1 FO1 FT1.
  destruct (field_member _ _ _ FT1) as (m & I & <-).
  specialize (Q _ I). fold ms in FO1, FT1. rewrite FO1, FT1 in Q. destruct bf1; try discriminate. split; auto. intros X.
  assert (Y: existsb covers ms = true); [ | congruence].
  apply existsb_exists. exists m; split; auto. unfold covers. rewrite FO1, FT1.
  apply andb_true_iff. split; [apply Z.leb_le | apply Z.ltb_lt]; lia.
Qed.

Lemma pointer_slot_rest: forall ce ty d x, pointer_slot ce ty = Some d -> 0 <= x < sizeof ce ty -> x < d \/ d + 8 <= x -> numeric ce ty x.
Proof.
  intros * O R BE. split; [ | eapply pointer_within_rest; eauto].
  destruct ty; try discriminate O; [ | reflexivity]. inv O. change (sizeof ce (Tpointer _ _)) with 8 in R. lia.
Qed.

(** *** Structures with several pointers

  The offsets of all pointers in the type, also in the structures inside. All else there is numbers. *)

Fixpoint pointers_within (n: nat) (ce: composite_env) (ty: type) : option (list Z) :=
  match n with
  | O => None
  | S n =>
      if numbers_only ce 20 ty then Some nil else
      match ty with
      | Tpointer _ _ => Some (0 :: nil)
      | Tstruct id a =>
          match ce!id with
          | Some co => (fix go (ms: members) : option (list Z) :=
              match ms with
              | nil => Some nil
              | m :: ms =>
                  match field_offset ce (name_member m) (co_members co), field_type (name_member m) (co_members co), go ms with
                  | Errors.OK (d, Full), Errors.OK ty', Some l =>
                      if (0 <=? d) && (d + sizeof ce ty' <=? sizeof ce (Tstruct id a))
                      then match pointers_within n ce ty' with Some l' => Some (map (Z.add d) l' ++ l) | None => None end else None
                  | _, _, _ => None end
              end) (co_members co)
          | None => None end
      | _ => None end
  end.

Definition pointer_slots : composite_env -> type -> option (list Z) := pointers_within 20.

Lemma pointers_within_rest: forall n ce ty l x, pointers_within n ce ty = Some l -> 0 <= x < sizeof ce ty ->
  (forall d, In d l -> x < d \/ d + 8 <= x) -> number ce ty x.
Proof.
  induction n; intros ce ty l x O R BE; [discriminate O | ]. cbn [pointers_within] in O.
  destruct (numbers_only ce 20 ty) eqn:NO; [eapply numbers_only_ok; eauto | ]. clear NO.
  destruct ty; try discriminate; [inv O; change (sizeof ce (Tpointer _ _)) with 8 in R; specialize (BE 0 (or_introl eq_refl)); lia | ].
  destruct (ce!i) as [co | ] eqn:CO; try discriminate.
  match type of O with ?g _ = _ => set (go := g) in O end.
  assert (Q: forall ms l0, go ms = Some l0 -> forall m, In m ms -> exists d ty' l', field_offset ce (name_member m) (co_members co) = Errors.OK (d, Full)
     /\ field_type (name_member m) (co_members co) = Errors.OK ty' /\ 0 <= d /\ d + sizeof ce ty' <= sizeof ce (Tstruct i a)
     /\ pointers_within n ce ty' = Some l' /\ incl (map (Z.add d) l') l0).
  { induction ms as [ | m0 ms IH]; intros l0 G m I; [contradiction | ]. cbn in G. fold go in G.
    destruct (field_offset ce (name_member m0) _) as [[d [ | ]] | ] eqn:FO; try discriminate G.
    destruct (field_type (name_member m0) _) as [ty' | ] eqn:FT; try discriminate G.
    destruct (go ms) as [l1 | ]; try discriminate G. destruct (_ && _) eqn:B; [ | discriminate G].
    destruct (pointers_within n ce ty') as [l' | ] eqn:P; inv G. rewrite andb_true_iff, !Z.leb_le in B.
    destruct I as [<- | I].
    - exists d, ty', l'. repeat split; auto; try tauto. apply incl_appl, incl_refl.
    - destruct (IH _ eq_refl _ I) as (d1 & ty1 & l2 & A1 & A2 & A3 & A4 & A5 & A6).
      exists d1, ty1, l2. repeat split; auto. apply incl_appr; auto. }
  destruct (classic (exists j d bf ty, field_offset ce j (co_members co) = Errors.OK (d, bf)
    /\ field_type j (co_members co) = Errors.OK ty /\ d <= x < d + sizeof ce ty)) as [(j & d & bf & ty & FO & FT & RX) | NN].
- destruct (field_member _ _ _ FT) as (m & I & <-). destruct (Q _ _ O _ I) as (d1 & ty1 & l' & A1 & A2 & A3 & A4 & A5 & A6).
  assert (d1 = d /\ bf = Full) as [-> ->] by (split; congruence). assert (ty1 = ty) by congruence. subst ty1.
  replace x with (d + (x - d)) by lia. eapply number_field; eauto. eapply IHn; [exact A5 | lia | ].
  intros d2 I2. specialize (BE (d + d2) (A6 _ (in_map _ _ _ I2))). lia.
- eapply number_gap; eauto. intros j d bf ty FO FT. destruct (field_member _ _ _ FT) as (m & I & <-).
  destruct (Q _ _ O _ I) as (d1 & ty1 & l' & A1 & _). split; [congruence | ]. intros RX. apply NN. eauto 8.
Qed.

(** *** A part of a variable that a call fills

  [n] bytes at the offset [d] of a structure contain all of its pointers. *)

Definition only_in (ce: composite_env) (ty: type) (d n: Z) : bool :=
  numbers_only ce 20 ty
  || match pointer_slot ce ty with Some d' => (d <=? d') && (d' + 8 <=? d + n) | None => false end.

Lemma only_in_ok: forall ce ty d n x, only_in ce ty d n = true -> 0 <= x < sizeof ce ty -> number ce ty x \/ d <= x < d + n.
Proof.
  unfold only_in; intros * O R. apply orb_true_iff in O. destruct O as [O | O]; [left; eapply numbers_only_ok; eauto | ].
  destruct (pointer_slot ce ty) as [d' | ] eqn:PS; [ | discriminate]. rewrite andb_true_iff, !Z.leb_le in O.
  destruct (zlt x d'); [left; eapply pointer_within_rest; eauto | ].
  destruct (zlt x (d' + 8)); [right; lia | left; eapply pointer_within_rest; eauto; lia].
Qed.

(** What a call fills is a whole variable, or a structure or a pointer in one that has numbers everywhere else. *)

Definition fills_all (ce: composite_env) (q: expr) : bool :=
  match q with
  | Evar _ _ => true
  | _ => match path ce q with
         | Some (Evar _ ty, d, _) => is_struct ty && (is_struct (typeof q) || is_pointer (typeof q)) && only_in ce ty d (sizeof ce (typeof q))
         | _ => false end
  end.
