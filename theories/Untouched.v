(** * What stays in a variable

  [Leaks] settles a debt when the program finds that the pointer in a container is null. For that,
  the variable must still have what a primitive has left there. This file proves what [informed] asks:
  - an assignment, or a call, that does not get the address of a variable does not change it. For calls, this is from [Reach];
  - then what is read from a place in the variable is the same pointer as before;
  - the pointer that a primitive leaves in a variable is where its type has a pointer, if the rest of the structure is numbers ([pointer_slot]);
  - a copy of a structure, or of a part of it, takes the pointers along;
  - a function that [clears] accepts leaves no pointer in the structure that it writes, at the offset that it is asked about;
  - memory that a primitive returned is not a variable. This is from [Escape]. Where CompCert gives the comparison of their addresses a meaning, it says that they differ. For the rest,
    this is assumed: [addresses_differ]. *)

From Stdlib Require Import Program.Equality.
From compcert Require Import Coqlib Maps AST Integers Values Memory Memdata Globalenvs Events.
From compcert Require Import Smallstep Ctypes Cop Clight.
From Verown Require Import Loose.
From Verown Require Import Leaks.
From Verown Require Import Ownership ClightMonitor Contract Checker Numbers Provenance Frames Escape Runs Promises Reach.

(** ** Functions that leave an empty structure

  They have variables of their own, which they fill with constants. Then they copy one of them to the structure
  that they get, whole. Or they write its fields one by one: a constant where the pointer would be, and anything
  in the other places. They may call functions that do nothing, and give the structure, or a part of it, to others like them. *)

Section CLEARS.

Variables (ce: composite_env) (defs: PTree.t (globdef (Ctypes.fundef function) type)).

(** A function that does nothing. *)

Definition idle (h: ident) : bool :=
  match defs!h with
  | Some (Gfun (Internal f)) => match fn_vars f, fn_body f with nil, Sskip => true | _, _ => false end
  | _ => false
  end.

Section BODY.

(** What a function does with a structure that it gets. *)

Variable enter: function -> nat -> Z -> Z -> bool -> option bool.

(** Where the pointer would be. In a call that gets a part of the structure, this can be outside of that part. *)

Variable d0: Z.

(** The size of the structure that they get, as the caller sees it. The fields are inside of it, so that their
  addresses do not wrap around. *)

Variable room: Z.

(** [res] holds the address of the structure. [done]: there is no pointer in it. *)

Definition field_set (res: ident) (done: bool) (a1 a2: expr) : option bool :=
  match path ce a1 with
  | Some (Ederef (Etempvar r _) ty, d, _) =>
      let stop := d + sizeof ce (typeof a1) in
      if Pos.eqb r res && (sizeof ce ty <=? room) then
        if constant a2 then Some (done || (d <=? d0) && (d0 + 8 <=? stop))
        else if (stop <=? d0) || (d0 + 8 <=? d) then Some done else None
      else None
  | _ => None end.

(** The argument is the structure, or a part of it: where this is, and its size. *)

Definition part (res: ident) (a: expr) : option (Z * Z) :=
  match a with
  | Etempvar r _ => if Pos.eqb r res then Some (0, room) else None
  | Eaddrof q _ =>
      match path ce q with
      | Some (Ederef (Etempvar r _) ty, d, _) =>
          if Pos.eqb r res && (sizeof ce ty <=? room) then Some (d, sizeof ce (typeof q)) else None
      | _ => None end
  | _ => None end.

Fixpoint given (res: ident) (al: list expr) (n: nat) : option (nat * Z * Z) :=
  match al with
  | nil => None
  | a :: al' => match part res a with Some (d, r) => Some (n, d, r) | None => given res al' (S n) end
  end.

Fixpoint clearing (own: ident -> bool) (res: ident) (done: bool) (s: statement) : option bool :=
  match s with
  | Sskip => Some done
  | Ssequence s1 s2 => match clearing own res done s1 with Some d => clearing own res d s2 | None => None end
  | Sassign a1 a2 =>
      match var_base a1 with
      | Some (PVar y) => if own y && constant a2 then Some done else None
      | _ =>
          match a1, a2 with
          | Ederef (Etempvar r _) ty, Evar y _ =>
              if Pos.eqb r res && copied ty && own y then Some (done || (0 <=? d0) && (d0 + 8 <=? sizeof ce ty)) else None
          | _, _ => field_set res done a1 a2 end
      end
  | Sset x _ => if Pos.eqb x res then None else Some done
  | Scall None (Evar h (Tfunction _ _ _)) al =>
      if own h then None else if idle h then Some done else
      match given res al O, defs!h with
      | Some (n, d, r), Some (Gfun (Internal f)) => enter f n (d0 - d) r done
      | _, _ => None end
  | Sreturn None => if done then Some done else None
  | _ => None
  end.

End BODY.

(** The [n]th parameter is the structure's address. The first number says how deep the calls may go. *)

Fixpoint entering (depth: nat) (f: function) (n: nat) (d0 room: Z) (done: bool) : option bool :=
  match depth with
  | O => None
  | S j =>
      match nth_error (fn_params f) n with
      | Some (res, Tpointer _ _) => clearing (entering j) d0 room (declared f) res done (fn_body f)
      | _ => None
      end
  end.

Definition clears (d0 room: Z) (f: function) (n: nat) : bool :=
  match entering 8 f n d0 room false with Some true => true | _ => false end.

End CLEARS.

Definition insight_of (sp: spec) (p: program) : insight :=
  let defs := prog_defmap p in
  mk_insight (prog_comp_env p) (fun g d room =>
    match sp!g, defs!g with
    | Some sg, Some (Gfun (Internal f)) =>
        match sig_out sg with Some n => clears (prog_comp_env p) defs d room f n | None => false end
    | _, _ => false end).

(** ** Memory *)

Definition only (b: block) : block -> bool := fun b1 => proj_sumbool (eq_block b1 b).

Lemma only_self: forall b, only b b = true.
Proof. intros. unfold only. destruct (eq_block b b); auto. Qed.

Lemma only_other: forall b b1, b1 <> b -> only b b1 = false.
Proof. intros. unfold only. destruct (eq_block b1 b); auto. contradiction. Qed.

Lemma begins_in: forall d m b c, begins d m b c <-> exists x, d <= x < d + 8 /\ ptr_at m b c x.
Proof.
  intros; split.
- intros (x & o & q & n & R & P & G). exists x. split; [exact R | exists o, q, n; auto].
- intros (x & R & o & q & n & P & G). exists x, o, q, n. auto.
Qed.

Lemma load_begins: forall d m b c o, Mem.load Mptr m b d = Some (Vptr c o) -> begins d m b c.
Proof. intros * L. apply begins_in. exists d. split; [lia | eapply load_ptr_at; eauto]. Qed.

Lemma same_back: forall d b c m m', same (only b) m m' -> Mem.valid_block m b -> begins d m' b c -> begins d m b c.
Proof.
  intros * S V B. apply begins_in in B. destruct B as (x & R & o & q & n & P & G). apply begins_in.
  exists x; split; auto. exists o, q, n.
  assert (P1: Mem.perm m b x Cur Readable) by (eapply Mem.perm_unchanged_on_2; eauto; apply only_self).
  split; auto. rewrite <- G. symmetry. eapply Mem.unchanged_on_contents; eauto. apply only_self.
Qed.

Local Transparent Mem.loadbytes.

Lemma getN_at: forall c n o x, o <= x < o + Z.of_nat n -> nth (Z.to_nat (x - o)) (Mem.getN n o c) Undef = ZMap.get x c.
Proof.
  induction n; intros o x R; [lia | ]. simpl Mem.getN. destruct (zeq x o) as [-> | N].
- replace (o - o) with 0 by lia. reflexivity.
- replace (Z.to_nat (x - o)) with (S (Z.to_nat (x - (o + 1)))) by lia. simpl. apply IHn. lia.
Qed.

Lemma value_size: forall ce ty c, access_mode ty = By_value c -> size_chunk c = sizeof ce ty.
Proof.
  intros ce ty c A. destruct ty; simpl in A; try discriminate A; try (inv A; reflexivity).
- destruct i, s; inv A; reflexivity.
- destruct f; inv A; reflexivity.
Qed.

(** What is written beside a pointer leaves it alone. *)

Lemma assign_beside: forall ce ty m b1 o v m' d, assign_loc ce ty m b1 o Full v m' ->
  Ptrofs.unsigned o + sizeof ce ty <= d \/ d + size_chunk Mptr <= Ptrofs.unsigned o -> Mem.load Mptr m' b1 d = Mem.load Mptr m b1 d.
Proof using.
  intros * A R. inv A.
- match goal with X: Mem.storev _ _ _ _ = _ |- _ => apply storev_store in X; eapply Mem.load_store_other; [exact X | ] end.
  match goal with X: access_mode ty = _ |- _ => apply (value_size ce) in X; rewrite X end. lia.
- match goal with X: Mem.storebytes _ _ _ _ = _ |- _ => eapply Mem.load_storebytes_other; [exact X | ] end.
  match goal with X: Mem.loadbytes _ _ _ _ = Some _ |- _ => apply Mem.loadbytes_length in X; rewrite X end.
  pose proof (sizeof_pos ce ty). rewrite Z2Nat.id by lia. lia.
Qed.

Lemma store_there: forall ce t a m b1 d b o m', assign_loc ce (Tpointer t a) m b1 d Full (Vptr b o) m' -> Mem.load Mptr m' b1 (Ptrofs.unsigned d) = Some (Vptr b o).
Proof using.
  intros * A. inv A; try discriminate. match goal with X: access_mode _ = _ |- _ => inv X end.
  match goal with X: Mem.storev _ _ _ _ = _ |- _ => apply storev_store in X; rename X into ST end.
  apply Mem.load_store_same in ST. exact ST.
Qed.

(** A copy takes the pointers in it along. *)

Lemma copy_along: forall ce ty m b1 o1 b2 o2 m' d, assign_loc ce ty m b1 o1 Full (Vptr b2 o2) m' -> copied ty = true ->
  Ptrofs.unsigned o2 <= d -> d + size_chunk Mptr <= Ptrofs.unsigned o2 + sizeof ce ty -> (align_chunk Mptr | Ptrofs.unsigned o1 - Ptrofs.unsigned o2) ->
  forall w, Mem.load Mptr m b2 d = Some w -> Mem.load Mptr m' b1 (Ptrofs.unsigned o1 + (d - Ptrofs.unsigned o2)) = Some w.
Proof using.
  intros * A CP R1 R2 AL w LD. unfold copied in CP. inv A; [match goal with X: access_mode _ = _ |- _ => rewrite X in CP; discriminate end | ].
  match goal with X: Mem.loadbytes _ _ _ _ = Some _ |- _ => rename X into LB end.
  match goal with X: Mem.storebytes _ _ _ _ = Some _ |- _ => rename X into SB end.
  assert (LEN: Z.of_nat (length bytes) = sizeof ce ty) by (apply Mem.loadbytes_length in LB; rewrite LB; pose proof (sizeof_pos ce ty); lia).
  apply Mem.loadbytes_storebytes_same in SB. rewrite LEN in SB.
  pose proof (Mem.load_valid_access _ _ _ _ _ LD) as [_ AD]. pose proof (size_chunk_pos Mptr) as SP.
  apply Mem.load_loadbytes in LD. destruct LD as (bs & LD & ->).
  apply (loadbytes_part _ _ _ _ (d - Ptrofs.unsigned o2) (size_chunk Mptr)) in LB; [ | lia | lia | lia].
  apply (loadbytes_part _ _ _ _ (d - Ptrofs.unsigned o2) (size_chunk Mptr)) in SB; [ | lia | lia | lia].
  replace (Ptrofs.unsigned o2 + (d - Ptrofs.unsigned o2)) with d in LB by lia.
  assert (E: bs = firstn (Z.to_nat (size_chunk Mptr)) (skipn (Z.to_nat (d - Ptrofs.unsigned o2)) bytes)) by congruence. rewrite E.
  apply Mem.loadbytes_load; [exact SB | ].
  replace (Ptrofs.unsigned o1 + (d - Ptrofs.unsigned o2)) with ((Ptrofs.unsigned o1 - Ptrofs.unsigned o2) + d) by lia. apply Z.divide_add_r; auto.
Qed.

(** What is there beside a write was there before. *)

Lemma beside_at: forall ce ty m b1 o v m' c x, assign_loc ce ty m b1 o Full v m' ->
  ~ (Ptrofs.unsigned o <= x < Ptrofs.unsigned o + sizeof ce ty) -> ptr_at m' b1 c x -> ptr_at m b1 c x.
Proof using.
  intros * A N P. pose proof (assign_perm _ _ _ _ _ _ _ _ A) as [PE _].
  assert (U: Mem.unchanged_on (fun b y => b = b1 /\ y = x) m m').
  { inv A.
  - match goal with X: Mem.storev _ _ _ _ = _ |- _ => apply storev_store in X; eapply Mem.store_unchanged_on; [exact X | ] end.
    match goal with X: access_mode ty = _ |- _ => apply (value_size ce) in X; rewrite X end. intros i I [_ ->]. auto.
  - match goal with X: Mem.storebytes _ _ _ _ = _ |- _ => eapply Mem.storebytes_unchanged_on; [exact X | ] end.
    match goal with X: Mem.loadbytes _ _ _ _ = Some _ |- _ => apply Mem.loadbytes_length in X; rewrite X end.
    pose proof (sizeof_pos ce ty). rewrite Z2Nat.id by lia. intros i I [_ ->]. auto. }
  destruct P as (ofs & q & n & P & G). exists ofs, q, n. assert (P1: Mem.perm m b1 x Cur Readable) by (apply PE; auto).
  split; auto. rewrite <- G. symmetry. eapply Mem.unchanged_on_contents; eauto. simpl. auto.
Qed.

(** ** The variable of a function that runs *)

Definition none : block -> bool := fun _ => false.

Section HERE.

Variables (sp: spec) (ge: genv).
Variables (L: ledger) (B: block -> option resource) (H: homes) (m: mem) (K: cont) (d: nat) (f: function) (e: env) (le: temp_env) (E: penv).
Hypothesis W: Frames.world ge B H m K.
Hypothesis F: frame_ok sp ge L B H m d f e le E.
Variables (x: ident) (b: block) (ty: type).
Hypothesis VAR: e!x = Some (b, ty).
Hypothesis HI: hidden_of sp f x = true.

Lemma here_private: private H b.
Proof using All. destruct (f_vars _ _ _ _ _ _ _ _ _ _ _ F _ _ _ VAR) as (X & _). rewrite HI in X. exists d, x. exact X. Qed.

Lemma here_valid: Mem.valid_block m b.
Proof using All.
  destruct here_private as (d1 & id1 & X). apply (w_homes _ _ _ _ _ W). congruence.
Qed.

Lemma alone: Reach.world ge (only b) none m /\ env_ok (only b) none m (Pos.eqb x) e /\ temps_ok (only b) none m nobody le.
Proof using All.
  assert (OFF: forall b1, ~ private H b1 -> only b b1 = false).
  { intros b1 N. apply only_other. intros ->. apply N, here_private. }
  split; [ | split].
- constructor.
  + intros b' b1 P. right. destruct (Frames.w_memory _ _ _ _ _ W _ _ P) as (V & N & _). auto.
  + discriminate.
  + intros b1 O. unfold only in O. apply proj_sumbool_true in O. subst b1. split; auto using here_valid.
  + intros id b1 G. destruct (Frames.w_globals _ _ _ _ _ W _ _ G) as (_ & N & V). split; auto. split; auto.
    apply OFF. intros (d1 & id1 & X). congruence.
- intros y b1 t Y. destruct (f_vars _ _ _ _ _ _ _ _ _ _ _ F _ _ _ Y) as (X & _).
  split; [apply (w_homes _ _ _ _ _ W); congruence | split; [reflexivity | ]].
  intros O. unfold only in O. apply proj_sumbool_true in O. subst b1.
  destruct (f_vars _ _ _ _ _ _ _ _ _ _ _ F _ _ _ VAR) as (X' & _). apply Pos.eqb_eq. congruence.
- intros y v Y b1 o ->. destruct (f_temps _ _ _ _ _ _ _ _ _ _ _ F _ _ Y _ _ eq_refl) as (V & N & _).
  split; auto. split; [reflexivity | ]. rewrite OFF by auto. discriminate.
Qed.

End HERE.

(** ** Steps, taken apart *)

Lemma assign_step: forall ge f a1 a2 k e le m t s1, loose_step ge (State f (Sassign a1 a2) k e le m) t s1 ->
  exists loc ofs bf v2 v m', eval_lvalue ge e le m a1 loc ofs bf /\ eval_expr ge e le m a2 v2
    /\ sem_cast v2 (typeof a2) (typeof a1) m = Some v /\ assign_loc ge (typeof a1) m loc ofs bf v m'
    /\ s1 = State f Sskip k e le m'.
Proof. intros * ST. inv_loose ST; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end). eauto 12. Qed.

Lemma call_step: forall ge f optid a al k e le m t s1, loose_step ge (State f (Scall optid a al) k e le m) t s1 ->
  exists vf fd tys res cc tl args, classify_fun (typeof a) = fun_case_f tys res cc
    /\ eval_expr ge e le m a vf /\ Genv.find_funct ge vf = Some fd
    /\ type_of_fundef fd = Tfunction tys res cc /\ converted_to fd tys tl
    /\ eval_exprlist ge e le m al tl args /\ s1 = Callstate fd args (Kcall optid f e le k) m.
Proof.
  intros * ST. inv_loose ST; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end).
  do 7 eexists. repeat (split; [eassumption | ]). reflexivity.
Qed.

(** ** Runs of the functions that [clears] accepts

  They can call each other. All of them write to one variable of the caller, [b1], and [A] is where its pointer would be. *)

Section CLEARED.

Variables (p: program) (b1: block) (A: Z) (K: cont).
Hypothesis KC: is_call_cont K.

Local Notation ge := (globalenv p).
Local Notation enter := (entering (prog_comp_env p) (prog_defmap p)).
Local Notation clear j d0 room f := (clearing (prog_comp_env p) (prog_defmap p) (enter j) d0 room (declared f)).

Definition empty (m: mem) : Prop := forall c, ~ begins A m b1 c.

(** The variable, and the memory outside of it, which gets no pointers. *)

Definition fine (d: bool) (m: mem) : Prop := Mem.valid_block m b1 /\ (d = true -> empty m).

Definition calm (m m': mem) : Prop := forall b c, b <> b1 -> ptr_in m' b c -> ptr_in m b c.

(** One of the functions, while it runs. *)

Record framed (f: function) (res: ident) (d0 room: Z) (e: env) (le: temp_env) (m: mem) : Prop := {
  fr_names: Reach.names f e;
  fr_vars: forall y b ty, e!y = Some (b, ty) -> b <> b1 /\ forall c, ~ ptr_in m b c;
  fr_res: exists oz, le!res = Some (Vptr b1 oz) /\ Ptrofs.unsigned oz + d0 = A /\ Ptrofs.unsigned oz + room <= Ptrofs.max_unsigned
}.

(** What is left of it to do. *)

Inductive rest (j: nat) (f: function) (res: ident) (d0 room: Z) (k0: cont) : bool -> cont -> bool -> Prop :=
  | rest_end: forall d, rest j f res d0 room k0 d k0 d
  | rest_seq: forall d s k d1 d2, clear j d0 room f res d s = Some d1 -> rest j f res d0 room k0 d1 k d2 ->
      rest j f res d0 room k0 d (Kseq s k) d2.

(** Those that wait for a call. *)

Inductive stack (m: mem) : bool -> cont -> Prop :=
  | stack_end: stack m true K
  | stack_call: forall j f res d0 room e le k k0 d d', framed f res d0 room e le m -> rest j f res d0 room k0 d k d' -> stack m d' k0 ->
      stack m d (Kcall None f e le k).

Definition idle_fun (h: function) : Prop := fn_vars h = nil /\ fn_body h = Sskip.

Inductive cleared : state -> Prop :=
  | cleared_body: forall j f res d0 room d d1 d2 s k k0 e le m, framed f res d0 room e le m -> fine d m -> clear j d0 room f res d s = Some d1 ->
      rest j f res d0 room k0 d1 k d2 -> stack m d2 k0 -> cleared (State f s k e le m)
  | cleared_enter: forall j h n d0 room d d' args oz k m, enter j h n d0 room d = Some d' -> nth_error args n = Some (Vptr b1 oz) ->
      Ptrofs.unsigned oz + d0 = A -> Ptrofs.unsigned oz + room <= Ptrofs.max_unsigned -> fine d m -> stack m d' k ->
      cleared (Callstate (Internal h) args k m)
  | cleared_idle: forall h args d k m, idle_fun h -> fine d m -> stack m d k -> cleared (Callstate (Internal h) args k m)
  | cleared_in: forall h le0 d k m, fine d m -> stack m d k -> cleared (State h Sskip k empty_env le0 m)
  | cleared_back: forall v d k m, fine d m -> stack m d k -> cleared (Returnstate v k m).

Lemma stack_call_cont: forall m d k, stack m d k -> is_call_cont k.
Proof using KC. intros * ST. inv ST; simpl; auto. Qed.

Lemma rest_call_cont: forall j f res d0 room k0 d k d', rest j f res d0 room k0 d k d' -> is_call_cont k0 -> call_cont k = k0.
Proof using. induction 1; simpl; auto. apply call_cont_id. Qed.

Lemma stack_depth: forall m d k, stack m d k -> (Leaks.depth K <= Leaks.depth k)%nat.
Proof using.
  assert (R: forall j f res d0 room k0 d k d', rest j f res d0 room k0 d k d' -> (Leaks.depth k0 <= Leaks.depth k)%nat) by (induction 1; simpl; lia).
  induction 1; simpl; [lia | ]. match goal with X: rest _ _ _ _ _ _ _ _ _ |- _ => apply R in X end. lia.
Qed.

Lemma stack_top: forall m d, stack m d K -> d = true.
Proof using.
  intros m d ST. inversion ST as [ | j f res d0 room e le k k0 d1 d' FR RS ST' E1 E2]; auto. exfalso.
  assert (R: forall j f res d0 room k0 d k d', rest j f res d0 room k0 d k d' -> (Leaks.depth k0 <= Leaks.depth k)%nat) by (induction 1; simpl; lia).
  apply stack_depth in ST'. apply R in RS. rewrite <- E2 in ST' at 1. simpl in ST'. lia.
Qed.

(** Once the structure is empty, it stays empty. *)

Lemma field_keeps: forall d0 room res a1 a2 d', field_set (prog_comp_env p) d0 room res true a1 a2 = Some d' -> d' = true.
Proof using.
  unfold field_set; intros * F. destruct (path _ _) as [[[r dz] ex] | ]; [ | discriminate].
  destruct r; try discriminate. destruct r; try discriminate. cbv zeta in F. destruct (_ && _); [ | discriminate].
  destruct (constant a2); [ | destruct (_ || _) in F]; inv F; auto.
Qed.

Lemma clearing_keeps: forall en d0 room own res, (forall g n d r d', en g n d r true = Some d' -> d' = true) ->
  forall s d', clearing (prog_comp_env p) (prog_defmap p) en d0 room own res true s = Some d' -> d' = true.
Proof using.
  intros * EN. induction s; simpl; intros d' C; try discriminate; try (inv C; auto; fail).
- destruct (var_base e) as [[y | y] | ].
  + destruct e; try (eapply field_keeps; exact C). destruct e; try (eapply field_keeps; exact C). destruct e0; try (eapply field_keeps; exact C).
    destruct (_ && _); inv C; auto.
  + destruct (_ && _); inv C; auto.
  + destruct e; try (eapply field_keeps; exact C). destruct e; try (eapply field_keeps; exact C). destruct e0; try (eapply field_keeps; exact C).
    destruct (_ && _); inv C; auto.
- destruct (Pos.eqb _ _); inv C; auto.
- destruct o; try discriminate. destruct e; try discriminate. destruct t; try discriminate.
  destruct (own i); [discriminate | ]. destruct (idle _ i); [inv C; auto | ].
  destruct (given _ _ _ _ _) as [[[n d] r] | ]; [ | discriminate].
  destruct ((prog_defmap p)!i) as [[[h | ] | ] | ]; try discriminate. eapply EN; exact C.
- destruct (clearing _ _ _ _ _ _ _ _ s1) as [d1 | ] eqn:C1; [ | discriminate]. rewrite (IHs1 _ eq_refl) in C. auto.
- destruct o; inv C; auto.
Qed.

Lemma entering_keeps: forall j g n d r d', enter j g n d r true = Some d' -> d' = true.
Proof using.
  induction j; intros * E; simpl in E; [discriminate | ].
  destruct (nth_error _ _) as [[x ty] | ]; [ | discriminate]. destruct ty; try discriminate. eapply clearing_keeps; eauto.
Qed.

Lemma rest_keeps: forall j f res d0 room k0 d k d', rest j f res d0 room k0 d k d' -> d = true -> d' = true.
Proof using. induction 1; intros ->; auto. apply IHrest. eapply clearing_keeps; eauto using entering_keeps. Qed.

(** A calm change of the memory leaves the functions as they are. *)

Lemma framed_calm: forall f res d0 room e le m m', framed f res d0 room e le m -> calm m m' -> framed f res d0 room e le m'.
Proof using.
  intros * [N V R] C. constructor; auto. intros y b ty Y. destruct (V _ _ _ Y) as [V1 V2]. split; auto. intros c P. eapply V2, C; eauto.
Qed.

Lemma stack_calm: forall m d k, stack m d k -> forall m', calm m m' -> stack m' d k.
Proof using. induction 1; intros m' C; [constructor | econstructor; eauto using framed_calm]. Qed.

Lemma constant_value: forall e le m a v, constant a = true -> eval_expr ge e le m a v -> forall b o, v <> Vptr b o.
Proof using.
  induction a; intros v C EV b0 o0 ->; try discriminate C; inv EV;
    try (match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end).
  match goal with X: sem_cast _ _ _ _ = Some _ |- _ => apply cast_ptr in X; subst end. eapply IHa; eauto.
Qed.

Lemma base_block: forall e le m a y, var_base a = Some (PVar y) -> e!y <> None -> forall b o bf, eval_lvalue ge e le m a b o bf ->
  exists ty, e!y = Some (b, ty).
Proof using.
  induction a; simpl; intros y V N l0 o0 bf0 LV; try discriminate.
- inv V. inv LV; [eauto | congruence].
- assert (AM: access_mode (typeof a) = By_copy) by (inv LV; match goal with X: typeof a = _ |- _ => rewrite X end; auto).
  assert (EV: exists o1, eval_expr ge e le m a (Vptr l0 o1)) by (inv LV; eauto). destruct EV as (o1 & EV).
  destruct a; try discriminate V; inv EV;
    match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X; try congruence end;
    try (match goal with X: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv X end); eapply IHa; eauto.
Qed.

(** An assignment that brings no pointer. If it covers the place of the pointer, there is none afterwards. *)

Lemma nothing_brought: forall m m' loc ty ofs bf v d, assign_loc ge ty m loc ofs bf v m' -> (forall c, ~ brings ge m ty v c) -> fine d m ->
  calm m m' /\ forall hit, (hit = true -> loc = b1 /\ bf = Full /\ Ptrofs.unsigned ofs <= A /\ A + 8 <= Ptrofs.unsigned ofs + sizeof ge ty) -> fine (d || hit) m'.
Proof using.
  intros * AS NB [V D]. split.
- intros b c _ P. destruct (assign_ptr _ _ _ _ _ _ _ _ AS _ _ P) as [Q | [_ Q]]; [exact Q | destruct (NB _ Q)].
- intros hit HIT. split; [unfold Mem.valid_block in *; rewrite (proj2 (assign_perm _ _ _ _ _ _ _ _ AS)); auto | ].
  intros DH c X. apply begins_in in X. destruct X as (x & RG & P).
  destruct (assign_at _ _ _ _ _ _ _ _ AS _ _ _ P) as [[P0 NI] | [_ X]]; [ | destruct (NB _ X)].
  apply orb_true_iff in DH. destruct DH as [DH | DH]; [apply (D DH c), begins_in; eauto | ].
  destruct (HIT DH) as (-> & -> & H1 & H2). apply NI. repeat split; lia.
Qed.

Lemma constant_brings: forall e le m m0 a v2 v ty, constant a = true -> eval_expr ge e le m a v2 -> sem_cast v2 (typeof a) ty m = Some v ->
  forall c, ~ brings ge m0 ty v c.
Proof using.
  intros * CO EV SC c X. assert (Y: exists b o, v = Vptr b o).
  { unfold brings in X. destruct (copied _); [destruct X as (b2 & o2 & X & _) | destruct X as (o2 & X)]; eauto. }
  destruct Y as (b & o & ->). apply cast_ptr in SC. eapply constant_value; eauto.
Qed.

(** A place in the structure. *)

Lemma root_eval: forall f res d0 room e le m a1 loc ofs bf t0 ty dz ex, framed f res d0 room e le m ->
  eval_lvalue ge e le m a1 loc ofs bf -> path (prog_comp_env p) a1 = Some (Ederef (Etempvar res t0) ty, dz, ex) ->
  sizeof (prog_comp_env p) ty <= room ->
  loc = b1 /\ bf = Full /\ Ptrofs.unsigned ofs + d0 = A + dz /\ 0 <= dz /\ dz + sizeof ge (typeof a1) <= room
  /\ exists oz, le!res = Some (Vptr b1 oz) /\ Ptrofs.unsigned ofs = Ptrofs.unsigned oz + dz /\ Ptrofs.unsigned oz + room <= Ptrofs.max_unsigned.
Proof using.
  intros * [_ _ (oz & R & R1 & R2)] LV PA G2. pose proof (path_range _ _ _ _ _ PA) as [P1 P2]. simpl typeof in P2.
  destruct (path_eval ge e le m _ _ _ _ LV _ _ _ PA) as (-> & o0 & LR & OE).
  assert (Q: loc = b1 /\ o0 = oz).
  { inv LR. match goal with X: eval_expr _ _ _ _ (Etempvar _ _) _ |- _ => inv X end;
      [ | match goal with X: eval_lvalue _ _ _ _ (Etempvar _ _) _ _ _ |- _ => inv X end].
    match goal with X: le!res = Some (Vptr loc _) |- _ => rewrite R in X; inv X end. auto. }
  destruct Q as [-> ->]. simpl typeof in OE. specialize (OE ltac:(change (sizeof ge ty) with (sizeof (prog_comp_env p) ty); lia)).
  change (sizeof ge (typeof a1)) with (sizeof (prog_comp_env p) (typeof a1)).
  repeat (split; [first [reflexivity | lia] | ]). exists oz. auto.
Qed.

(** One field of the structure. *)

Lemma field_assign: forall f res d0 room d d' a1 a2 e le m m' loc ofs bf v2 v, framed f res d0 room e le m -> fine d m ->
  field_set (prog_comp_env p) d0 room res d a1 a2 = Some d' ->
  eval_lvalue ge e le m a1 loc ofs bf -> eval_expr ge e le m a2 v2 ->
  sem_cast v2 (typeof a2) (typeof a1) m = Some v -> assign_loc ge (typeof a1) m loc ofs bf v m' ->
  calm m m' /\ fine d' m'.
Proof using.
  intros * T FI CL LV EV SC AS. unfold field_set in CL.
  destruct (path (prog_comp_env p) a1) as [[[r0 dz] ex] | ] eqn:PA; [ | discriminate].
  destruct r0 as [ | | | | | | r1 ty | | | | | | | ]; try discriminate. destruct r1 as [ | | | | | r t0 | | | | | | | | ]; try discriminate. cbv zeta in CL.
  destruct (_ && _) eqn:G; [ | discriminate]. apply andb_true_iff in G. destruct G as [G1 G2].
  apply Pos.eqb_eq in G1. subst r. apply Z.leb_le in G2.
  destruct (root_eval _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ T LV PA G2) as (-> & -> & OE & _).
  change (sizeof (prog_comp_env p) (typeof a1)) with (sizeof ge (typeof a1)) in CL.
  destruct (constant a2) eqn:CO.
- injection CL as <-. destruct (nothing_brought _ _ _ _ _ _ _ _ AS (constant_brings _ _ _ _ _ _ _ _ CO EV SC) FI) as [C1 C2].
  split; auto. apply C2. intros H. apply andb_true_iff in H. rewrite !Z.leb_le in H.
  change (sizeof (prog_comp_env p) (typeof a1)) with (sizeof ge (typeof a1)) in H. repeat split; lia.
- destruct (_ || _) eqn:BE in CL; [injection CL as <- | discriminate CL]. apply orb_true_iff in BE. rewrite !Z.leb_le in BE.
  change (sizeof (prog_comp_env p) (typeof a1)) with (sizeof ge (typeof a1)) in BE. destruct FI as [V D]. split; [ | split].
  + intros b c NE P. destruct (assign_ptr _ _ _ _ _ _ _ _ AS _ _ P) as [Q | [Q _]]; [exact Q | contradiction].
  + unfold Mem.valid_block in *. rewrite (proj2 (assign_perm _ _ _ _ _ _ _ _ AS)). auto.
  + intros DD c X. apply (D DD c). apply begins_in in X. destruct X as (x & RG & P). apply begins_in. exists x. split; auto.
    eapply beside_at; [exact AS | | exact P]. lia.
Qed.

(** One assignment. *)

Lemma one_assign: forall j f res d0 room d d' a1 a2 e le m m' loc ofs bf v2 v, framed f res d0 room e le m -> fine d m ->
  clear j d0 room f res d (Sassign a1 a2) = Some d' ->
  eval_lvalue ge e le m a1 loc ofs bf -> eval_expr ge e le m a2 v2 ->
  sem_cast v2 (typeof a2) (typeof a1) m = Some v -> assign_loc ge (typeof a1) m loc ofs bf v m' ->
  calm m m' /\ fine d' m'.
Proof using.
  intros * T FI CL LV EV SC AS. simpl in CL. destruct (var_base a1) as [[y | y] | ] eqn:VB; [exfalso; clear - VB; induction a1; simpl in VB; try discriminate; auto | | ].
- destruct (declared f y && constant a2) eqn:G; inv CL. apply andb_true_iff in G. destruct G as [G1 G2].
  destruct (nothing_brought _ _ _ _ _ _ _ _ AS (constant_brings _ _ _ _ _ _ _ _ G2 EV SC) FI) as [C1 C2].
  split; auto. replace d' with (d' || false) by (destruct d'; auto). apply C2. discriminate.
- destruct a1; try (eapply field_assign; eassumption). destruct a1; try (eapply field_assign; eassumption). destruct a2; try (eapply field_assign; eassumption).
  destruct (_ && declared f i0) eqn:G; inv CL. rewrite !andb_true_iff in G. destruct G as [[G1 G2] G4].
  apply Pos.eqb_eq in G1. subst i. apply (fr_names _ _ _ _ _ _ _ T) in G4.
  destruct T as [N V (oz & R & R1 & R2)]. simpl typeof in *. inv LV.
  match goal with X: eval_expr _ _ _ _ (Etempvar _ _) _ |- _ => inv X end;
    [ | match goal with X: eval_lvalue _ _ _ _ (Etempvar _ _) _ _ _ |- _ => inv X end].
  match goal with X: le!res = Some (Vptr loc ofs) |- _ => rewrite R in X; inv X end.
  destruct (e!i0) as [[b2 t2] | ] eqn:VA; [ | contradiction]. destruct (V _ _ _ VA) as [V1 V2].
  assert (NB: forall c, ~ brings ge m t v c).
  { intros c X. unfold brings in X. rewrite G2 in X. destruct X as (b3 & o3 & -> & y & _ & P). assert (PI: ptr_in m b3 c) by (apply ptr_in_at; eauto). clear P.
    apply cast_ptr in SC. subst v2. inv EV.
    match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end; [ | congruence].
    match goal with X: e!i0 = Some (?l, _), Y: e!i0 = Some (b2, _) |- _ => assert (l = b2) by congruence; subst l end.
    match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end.
    * match goal with X: Mem.loadv _ _ _ = _ |- _ => apply loadv_load in X; apply load_ptr in X; eapply V2; eauto end.
    * eapply V2; eauto.
    * eapply V2; eauto. }
  destruct (nothing_brought _ _ _ _ _ _ _ _ AS NB FI) as [C1 C2]. split; auto. apply C2.
  intros H. apply andb_true_iff in H. rewrite !Z.leb_le in H. repeat split; try lia.
  change (sizeof ge t) with (sizeof (prog_comp_env p) t). lia.
Qed.

(** The start of a call. *)

Lemma cleared_start: forall j h n d0 room d d' args oz k m t s, enter j h n d0 room d = Some d' -> nth_error args n = Some (Vptr b1 oz) ->
  Ptrofs.unsigned oz + d0 = A -> Ptrofs.unsigned oz + room <= Ptrofs.max_unsigned -> fine d m -> stack m d' k ->
  loose_step ge (Callstate (Internal h) args k m) t s -> cleared s.
Proof using.
  intros * C NA O1 O2 [V D] SK ST. destruct j; [discriminate | ]. simpl in C.
  destruct (nth_error (fn_params h) n) as [[res ty] | ] eqn:NP; [ | discriminate].
  destruct ty; try discriminate.
  inv_loose ST. match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end.
  match goal with X: alloc_variables _ _ _ _ _ _ |- _ => rename X into AL end.
  match goal with X: bind_parameter_temps _ _ _ = Some _ |- _ => rename X into BP end.
  match goal with X: list_norepet (var_names (fn_params h)) |- _ => rename X into NR end.
  destruct (alloc_vars _ _ _ _ _ _ AL) as (A1 & A2 & A3 & A4).
  eapply cleared_body; [ | | exact C | constructor | eapply stack_calm; [exact SK | intros b c _ P; auto]].
- constructor.
  + eapply names_alloc; eauto.
  + intros y b t0 Y. destruct (A3 _ _ _ Y) as [Z | [Z1 Z2]]; [unfold empty_env in Z; rewrite PTree.gempty in Z; discriminate | ].
    split; [congruence | ]. intros c P. apply A2 in P. destruct P as (o & q & n1 & P1 & P & _). apply Z1. eapply Mem.perm_valid_block; eauto.
  + exists oz. split; auto. clear - NR BP NP NA. revert args NA BP. generalize (create_undef_temps (fn_temps h)).
    revert n NP NR. induction (fn_params h) as [ | [x t1] l]; intros n NP NR le0 args NA BP; [destruct n; discriminate | ].
    destruct args as [ | w args]; [destruct n; discriminate | ]. simpl in BP. simpl in NR. inv NR.
    destruct n; simpl in NP, NA; [ | eapply IHl; eauto]. inv NP. inv NA.
    match goal with X: ~ In _ _ |- _ => rename X into NI end. clear IHl.
    assert (KEEP: forall l args le1, ~ In res (var_names l) -> bind_parameter_temps l args le1 = Some le -> le!res = le1!res).
    { induction l0 as [ | [x1 t2] l0]; intros args1 le1 N1 B1; simpl in B1; destruct args1; try discriminate; [congruence | ].
      simpl in N1. rewrite (IHl0 _ _ (fun X => N1 (or_intror X)) B1). apply PTree.gso. intros ->. apply N1; auto. }
    rewrite (KEEP _ _ _ NI BP). apply PTree.gss.
- split; auto. intros X c B. eapply (D X c). eapply same_back; [apply A4 | exact V | exact B].
Qed.

(** The end of one. *)

Lemma cleared_return: forall f res d0 room d e le m m', framed f res d0 room e le m -> fine d m ->
  Mem.free_list m (blocks_of_env ge e) = Some m' -> calm m m' /\ fine d m'.
Proof using.
  intros * T [B D] F. destruct (free_vars _ _ _ F) as (V1 & P1 & SM). destruct T as [_ V _].
  split; [intros b c _ P; auto | ]. split; auto. intros X c Y.
  eapply (D X). eapply same_back; [ | exact B | exact Y]. apply SM.
  intros b lo hi I. unfold blocks_of_env, block_of_binding in I. apply in_map_iff in I. destruct I as ([y [b2 ty]] & E & I). inv E.
  apply PTree.elements_complete in I. apply only_other. apply (proj1 (V _ _ _ I)).
Qed.

(** The argument that gets the structure. *)

Lemma given_nth: forall room res al n0 n d r, given (prog_comp_env p) room res al n0 = Some (n, d, r) ->
  exists i a, n = (n0 + i)%nat /\ nth_error al i = Some a /\ part (prog_comp_env p) room res a = Some (d, r).
Proof using.
  induction al as [ | a al]; intros * G; [discriminate | ]. simpl in G. destruct (part _ _ _ a) as [[d1 r1] | ] eqn:P.
- inv G. exists O, a. rewrite Nat.add_0_r. auto.
- destruct (IHal _ _ _ _ G) as (i & a1 & -> & N & Q). exists (S i), a1. split; [lia | auto].
Qed.

Lemma arg_there: forall e le m al tys args, eval_exprlist ge e le m al tys args ->
  forall n a ty, nth_error al n = Some a -> nth_error tys n = Some ty -> exists v w, eval_expr ge e le m a v /\ sem_cast v (typeof a) ty m = Some w /\ nth_error args n = Some w.
Proof using.
  induction 1 as [ | a bl ty tyl v1 v2 vl EA SC EL IH]; intros n x t N T; [destruct n; discriminate T | ].
  destruct n; simpl in N, T; [ | exact (IH _ _ _ N T)]. inv N. inv T. exists v1, v2. auto.
Qed.

Lemma part_there: forall f res d0 room e le m a d r v, framed f res d0 room e le m -> part (prog_comp_env p) room res a = Some (d, r) ->
  eval_expr ge e le m a v -> exists o, v = Vptr b1 o /\ Ptrofs.unsigned o + (d0 - d) = A /\ Ptrofs.unsigned o + r <= Ptrofs.max_unsigned.
Proof using.
  intros * T P EV. destruct a; try discriminate; simpl in P.
- destruct (Pos.eqb i res) eqn:E; inv P. apply Pos.eqb_eq in E. subst i. destruct (fr_res _ _ _ _ _ _ _ T) as (oz & R & R1 & R2).
  inv EV; [ | match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
  match goal with X: le!res = Some v |- _ => rewrite R in X; inv X end. exists oz. split; auto. split; lia.
- destruct (path (prog_comp_env p) a) as [[[r0 dz] ex] | ] eqn:PA; [ | discriminate].
  destruct r0 as [ | | | | | | r1 ty | | | | | | | ]; try discriminate. destruct r1 as [ | | | | | r2 t0 | | | | | | | | ]; try discriminate.
  destruct (_ && _) eqn:G; inv P. apply andb_true_iff in G. destruct G as [G1 G2]. apply Pos.eqb_eq in G1. subst r2. apply Z.leb_le in G2.
  inv EV; [ | match goal with X: eval_lvalue _ _ _ _ (Eaddrof _ _) _ _ _ |- _ => inv X end].
  match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => destruct (root_eval _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ T X PA G2) as (-> & _ & O1 & D1 & D2 & oz & _ & O2 & O3) end.
  change (sizeof ge (typeof a)) with (sizeof (prog_comp_env p) (typeof a)) in D2. eexists. split; [reflexivity | ]. split; lia.
Qed.

Lemma cleared_step: forall s t s', cleared s -> ~ Frames.returned K s -> loose_step ge s t s' -> cleared s'.
Proof using KC.
  intros * C NR ST. inv C.
- match goal with X: framed _ _ _ _ _ _ _ |- _ => rename X into T end.
  match goal with X: fine _ _ |- _ => rename X into FI end.
  match goal with X: clearing _ _ _ _ _ _ _ _ _ = Some _ |- _ => rename X into CL end.
  match goal with X: rest _ _ _ _ _ _ _ _ _ |- _ => rename X into RS end.
  match goal with X: stack _ _ _ |- _ => rename X into SK end. pose proof (stack_call_cont _ _ _ SK) as CC.
  destruct s0; try discriminate CL.
  + (* skip *)
    simpl in CL. inv CL.
    inv_loose ST; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end);
    inv RS; try contradiction; try (eapply cleared_body; eauto; fail).
    destruct (cleared_return _ _ _ _ _ _ _ _ _ T FI ltac:(eassumption)) as [C1 C2]. eapply cleared_back; [exact C2 | eapply stack_calm; eauto].
  + (* assign *)
    apply assign_step in ST. destruct ST as (l1 & ofs & bf & v2 & v & m1 & LV & EV & SC & AS & ->).
    destruct (one_assign _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ T FI CL LV EV SC AS) as [C1 C2].
    eapply cleared_body; [eapply framed_calm; eauto | exact C2 | reflexivity | exact RS | eapply stack_calm; eauto].
  + (* set *)
    simpl in CL. destruct (Pos.eqb i res) eqn:NE; inv CL. apply Pos.eqb_neq in NE.
    inv_loose ST; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end).
    all: eapply cleared_body; [ | exact FI | reflexivity | exact RS | exact SK]; destruct T as [N V R]; constructor; auto; rewrite PTree.gso; auto.
  + (* call *)
    simpl in CL. destruct o; try discriminate. destruct e0; try discriminate. destruct t0; try discriminate.
    destruct (declared f i) eqn:G1; [discriminate | ].
    assert (INT: exists h, (prog_defmap p)!i = Some (Gfun (Internal h)) /\ (idle_fun h /\ d1 = d \/
      exists n dz r, given (prog_comp_env p) room res l 0 = Some (n, dz, r) /\ enter j h n (d0 - dz) r d = Some d1)).
    { destruct (idle (prog_defmap p) i) eqn:G2.
    - unfold idle in G2. destruct ((prog_defmap p)!i) as [[[h | ] | ] | ] eqn:D; try discriminate. exists h. split; auto. left.
      unfold idle_fun. destruct (fn_vars h); [ | discriminate]. destruct (fn_body h); try discriminate. inv CL. auto.
    - destruct (given _ _ _ _ _) as [[[n dz] r] | ] eqn:GI; [ | discriminate].
      destruct ((prog_defmap p)!i) as [[[h | ] | ] | ] eqn:D; try discriminate. exists h. split; auto. right. eauto 6. }
    clear CL. destruct INT as (h & D & INT).
    apply call_step in ST. destruct ST as (vf & fd & tys & rs & cc & tl & args & _ & EV & FF & TF & CV & EL & ->).
    inv EV. match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end.
    { exfalso. assert (declared f i = true) by (apply (fr_names _ _ _ _ _ _ _ T); congruence). congruence. }
    match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end; try discriminate.
    match goal with X: Genv.find_symbol _ _ = Some ?l |- _ => pose proof (defined _ _ _ _ D X) as D1 end. simpl in FF.
    destruct (Ptrofs.eq_dec _ _); [ | discriminate].
    match type of D1 with Genv.find_funct_ptr _ ?l = _ => change (Genv.find_funct_ptr (globalenv p) l = Some fd) in FF end.
    assert (fd = Internal h) by congruence. subst fd.
    destruct INT as [[I1 ->] | (n & dz & r & GI & EN)]; [eapply cleared_idle; [exact I1 | exact FI | econstructor; eauto] | ].
    apply converted_inside in CV. subst tl. destruct (given_nth _ _ _ _ _ _ _ GI) as (n' & a & -> & NL & PT). simpl in EN.
    assert (PP: exists pt pa, nth_error (type_of_params (fn_params h)) n' = Some (Tpointer pt pa)).
    { destruct j; [discriminate EN | ]. simpl in EN. destruct (nth_error (fn_params h) n') as [[x pt] | ] eqn:NP; [ | discriminate].
      destruct pt as [ | | | | pt pa | | | | ]; try discriminate. exists pt, pa.
      clear - NP. revert n' NP. induction (fn_params h) as [ | [y q] l1]; intros [ | n] NP; simpl in *; try discriminate; [congruence | eauto]. }
    destruct PP as (pt & pa & PP). simpl in TF. unfold type_of_function in TF. inv TF.
    destruct (arg_there _ _ _ _ _ _ EL _ _ _ NL PP) as (v & w & EA & SC & NW).
    destruct (part_there _ _ _ _ _ _ _ _ _ _ _ T PT EA) as (oz & -> & O1 & O2).
    apply cast_pointer in SC.
    subst w. eapply cleared_enter; [exact EN | exact NW | exact O1 | exact O2 | exact FI | econstructor; eauto].
  + (* sequence *)
    simpl in CL. destruct (clearing _ _ _ _ _ _ _ _ s0_1) as [d3 | ] eqn:C1; [ | discriminate].
    inv_loose ST; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end).
    eapply cleared_body; eauto. econstructor; eauto.
  + (* return *)
    simpl in CL. destruct o; try discriminate. destruct d; inv CL.
    inv_loose ST; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end).
    rewrite (rest_call_cont _ _ _ _ _ _ _ _ _ RS CC). rewrite (rest_keeps _ _ _ _ _ _ _ _ _ RS eq_refl) in SK.
    destruct (cleared_return _ _ _ _ _ _ _ _ _ T FI ltac:(eassumption)) as [C1 C2]. eapply cleared_back; [exact C2 | eapply stack_calm; eauto].
- eapply cleared_start; eauto.
- match goal with X: idle_fun _ |- _ => destruct X as [I1 I2] end.
  inv_loose ST. match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end.
  match goal with X: alloc_variables _ _ _ _ _ _ |- _ => rewrite I1 in X; inv X end.
  rewrite I2. eapply cleared_in; eauto.
- match goal with X: stack _ _ _ |- _ => pose proof (stack_call_cont _ _ _ X) as CC end.
  inv_loose ST; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end); try contradiction.
  match goal with X: Mem.free_list _ _ = _ |- _ => simpl in X; inv X end. eapply cleared_back; eauto.
- match goal with X: stack _ _ _ |- _ => inv X end; [exfalso; apply NR; do 2 eexists; reflexivity | ].
  inv_loose ST. eapply cleared_body; eauto. reflexivity.
Qed.

Lemma cleared_run: forall d0 room h n args oz m, clears (prog_comp_env p) (prog_defmap p) d0 room h n = true -> nth_error args n = Some (Vptr b1 oz) ->
  Ptrofs.unsigned oz + d0 = A -> Ptrofs.unsigned oz + room <= Ptrofs.max_unsigned -> Mem.valid_block m b1 ->
  forall v m', run_to ge K (Callstate (Internal h) args K m) (Returnstate v K m') -> empty m'.
Proof using KC.
  intros * C NA O1 O2 V v m' R. unfold clears in C. destruct (enter 8 h n d0 room false) as [[ | ] | ] eqn:EN; try discriminate.
  assert (X: forall s, run_to ge K (Callstate (Internal h) args K m) s -> cleared s).
  { intros s R1. remember (Callstate (Internal h) args K m) as s0 eqn:E0.
    induction R1 as [ | s1 s2 t s3 R1 IH NT ST]; [subst | eapply cleared_step; eauto].
    eapply cleared_enter; [exact EN | exact NA | exact O1 | exact O2 | split; [exact V | discriminate] | constructor]. }
  specialize (X _ R). inv X. match goal with X: stack _ _ _ |- _ => apply stack_top in X; subst end.
  match goal with X: fine _ _ |- _ => exact (proj2 X eq_refl) end.
Qed.

End CLEARED.

(** ** What [informed] asks *)

Section INFORMED.

Variables (cl sp: spec) (p: program).
Hypothesis CK: check cl sp p = true.
Hypothesis HN: honest sp p.
Variable pk: ident -> bool.
Hypothesis PK: packs pk sp p.

Local Notation ge := (globalenv p).
Local Notation sees := (observed pk sp p).

Lemma quiet_none: quiet_ok true p (fun _ => nil).
Proof using. intros g N. contradiction. Qed.

(** In the function that runs. *)

Lemma body_here: forall f s k e le m E fl al rs L B, sees (State f s k e le m, mk_ghost (Followed E) fl al rs, L) B ->
  exists H, Frames.world ge B H m (Kcall None f e le k) /\ frame_ok sp ge L B H m (length fl) f e le E.
Proof using CK HN PK.
  intros * O. destruct (observed_safe _ _ _ CK HN _ PK _ _ O) as [_ SF]. inv SF. eauto.
Qed.

Lemma assign_stays: forall f a1 a2 k e le m E fl al rs L B t m' l c loc,
  sees (State f (Sassign a1 a2) k e le m, mk_ghost (Followed E) fl al rs, L) B ->
  loose_step ge (State f (Sassign a1 a2) k e le m) t (State f Sskip k e le m') ->
  (forall y, In y l -> has_at sees sp f e m y c) -> (forall x, loc x = true -> e!x <> None) ->
  forall x, In x (moved (Some (insight_of sp p)) (hidden_of sp f) loc a1 a2 l) -> has_at sees sp f e m' x c.
Proof using CK HN PK.
  intros * O ST BE LO x I. destruct (body_here _ _ _ _ _ _ _ _ _ _ _ _ O) as (H & W & F).
  apply assign_step in ST. destruct ST as (l1 & ofs & bf & v2 & v & m1 & LV & EV & SC & AS & ES). inv ES.
  unfold moved in I. apply in_app_iff in I. destruct I as [I | I].
- (* a copy *)
  change (layout (insight_of sp p)) with (genv_cenv ge) in I. unfold copied_slots in I. destruct (copied (typeof a1) && copied (typeof a2)) eqn:CP; [ | contradiction].
  apply andb_true_iff in CP. destruct CP as [CP CP2].
  destruct (place_in_variable _ a1) as [[x1 d1] | ] eqn:P1; [ | contradiction]. destruct (place_in_variable _ a2) as [[y2 d2] | ] eqn:P2; [ | contradiction].
  destruct (_ && _) eqn:G; [ | contradiction]. rewrite !andb_true_iff in G. destruct G as [[HI LC] AL]. apply Z.eqb_eq in AL.
  apply in_flat_map in I. destruct I as (z & Z1 & I). unfold taken_along in I. destruct (_ && _) eqn:G; [ | contradiction]. destruct I as [<- | []].
  rewrite !andb_true_iff, !Z.leb_le in G. destruct G as [[G1 G2] G3]. apply Pos.eqb_eq in G1.
  destruct (BE _ Z1) as (_ & b2 & ty2 & o2 & VA2 & BG & PR). apply LO in LC. destruct (e!x1) as [[b1 ty1] | ] eqn:VA1; [ | contradiction].
  destruct (place_evaluated ge e le m (x1, d1) _ _ VA1 _ _ _ _ LV P1) as (-> & -> & OF1 & _).
  assert (V: exists b3 o3, v = Vptr b3 o3).
  { unfold copied in CP. inv AS; [match goal with X: access_mode _ = _ |- _ => rewrite X in CP; discriminate CP end | eauto]. }
  destruct V as (b3 & o3 & ->). apply cast_ptr in SC. subst v2.
  destruct (place_valued ge e le m a2 _ ltac:(rewrite P2; discriminate) EV) as (l2 & of2 & bf2 & LV2 & DL).
  rewrite <- G1 in P2. destruct (place_evaluated ge e le m (fst z, d2) _ _ VA2 _ _ _ _ LV2 P2) as (-> & -> & OF2 & _).
  assert (X: b3 = b2 /\ o3 = of2).
  { unfold copied in CP2. inv DL; try (match goal with X: access_mode _ = _ |- _ => rewrite X in CP2; discriminate CP2 end); auto. }
  destruct X as [-> ->]. simpl in OF1, OF2. split; [exact HI | ]. exists b1, ty1, o2. split; [exact VA1 | ]. split; [ | exact PR].
  simpl snd. rewrite <- OF1, <- OF2. eapply copy_along; [exact AS | exact CP | lia | change (sizeof ge) with (sizeof (genv_cenv ge)); lia | | exact BG].
  rewrite OF1, OF2. apply Z.mod_divide; [ | exact AL]. pose proof (align_chunk_pos Mptr). lia.
- apply filter_In in I. destruct I as [J NH].
  destruct (BE _ J) as (HI & b & ty & o0 & VA & BG & PR). split; auto. exists b, ty, o0. split; auto. split; auto.
  apply orb_true_iff in NH. destruct NH as [NH | NH].
  2: { change (layout (insight_of sp p)) with (genv_cenv ge) in NH. unfold beside in NH. destruct (place_in_variable _ a1) as [[y d] | ] eqn:PA; [ | discriminate].
       apply andb_true_iff in NH. destruct NH as [XY LD]. apply Pos.eqb_eq in XY. rewrite <- XY in PA.
       destruct (place_evaluated ge e le m (fst x, d) _ _ VA _ _ _ _ LV PA) as (-> & -> & OF & _). simpl in OF.
       erewrite assign_beside; [exact BG | exact AS | ]. rewrite OF. apply orb_true_iff in LD. rewrite !Z.leb_le in LD. exact LD. }
  apply negb_true_iff in NH.
  destruct (alone _ _ _ _ _ _ _ _ _ _ _ _ W F _ _ _ VA HI) as (W1 & E1 & T1).
  destruct (eval_hot _ _ _ _ _ _ _ _ W1 T1 E1) as [_ HL]. destruct (HL _ _ _ _ LV) as [A _].
  destruct (A _ _ eq_refl) as (_ & _ & Z). eapply same_load; [ | apply only_self | exact BG].
  eapply assign_other; [exact AS | ]. apply not_true_iff_false. intros X. enough (Q: false = true) by discriminate Q. rewrite <- NH. exact (Z X).
Qed.

(** An assignment to a pointer in a variable. *)

Lemma assign_arrives: forall f a1 a2 k e le m E fl al rs L B t m' x y c o,
  sees (State f (Sassign a1 a2) k e le m, mk_ghost (Followed E) fl al rs, L) B ->
  loose_step ge (State f (Sassign a1 a2) k e le m) t (State f Sskip k e le m') ->
  slot_of (layout (insight_of sp p)) a1 = Some x -> exact a2 = Some y -> hidden_of sp f (fst x) = true -> e!(fst x) <> None ->
  le!y = Some (Vptr c o) -> provided sees c o -> has_at sees sp f e m' x c.
Proof using.
  intros * _ ST FO EX HI LO LE PR. split; auto.
  apply assign_step in ST. destruct ST as (l1 & ofs & bf & v2 & v & m1 & LV & EV & SC & AS & ES). inv ES.
  pose proof (exact_value _ _ _ _ _ _ _ _ _ EV EX LE) as V2. subst v2.
  change (layout (insight_of sp p)) with (genv_cenv ge) in FO.
  destruct (e!(fst x)) as [[b ty] | ] eqn:VA; [ | contradiction].
  assert (FO': is_pointer (typeof a1) = true /\ place_in_variable (genv_cenv ge) a1 = Some x).
  { destruct a1; simpl in FO; try (destruct (is_pointer _); [auto | discriminate FO]). inv LV. }
  destruct FO' as [PT PV]. destruct (place_evaluated ge e le m x _ _ VA _ _ _ _ LV PV) as (-> & -> & OF & _).
  destruct (typeof a1); try discriminate PT. apply cast_pointer in SC. subst v.
  exists b, ty, o. split; [first [exact VA | reflexivity] | ]. split; [ | exact PR]. pose proof (store_there _ _ _ _ _ _ _ _ _ AS) as Q. rewrite OF in Q. exact Q.
Qed.

(** A call that does not get the address of a variable does not change it. *)

Lemma call_stays: forall f optid a al k e le m E fl al0 rs L B t s1 m' x c,
  sees (State f (Scall optid a al) k e le m, mk_ghost (Followed E) fl al0 rs, L) B ->
  loose_step ge (State f (Scall optid a al) k e le m) t s1 ->
  may_return ge s1 (Kcall optid f e le k) m' ->
  existsb (hot nobody (Pos.eqb (fst x)) false) al = false -> has_at sees sp f e m x c -> has_at sees sp f e m' x c.
Proof using CK HN PK.
  intros * O ST (v & R) NH (HI & b & ty & o0 & VA & BG & PR).
  destruct (body_here _ _ _ _ _ _ _ _ _ _ _ _ O) as (H & W & F).
  apply call_step in ST. destruct ST as (vf & fd & tys & res & cc & tl & args & _ & _ & _ & _ & _ & EL & ->).
  destruct (alone _ _ _ _ _ _ _ _ _ _ _ _ W F _ _ _ VA HI) as (W1 & E1 & T1).
  apply run_to_runs in R. destruct R as (n & R). split; auto. exists b, ty, o0. split; auto. split; auto.
  destruct (call_reach true p _ quiet_none (only b) false (Kcall optid f e le k) Logic.I none n fd args m v m' (fun _ => false) W1)
    as (J' & _ & _ & _ & SM); [ | left; auto | exact R | eapply same_load; [exact (SM (or_introl eq_refl)) | apply only_self | exact BG]].
  intros j w N. destruct (args_ok _ _ _ _ _ _ _ _ W1 E1 T1 _ _ _ EL _ _ N) as (a1 & N1 & Z).
  eapply value_ok_more; [exact Z | ]. intros H1. exfalso.
  assert (Y: existsb (hot nobody (Pos.eqb (fst x)) false) al = true); [ | congruence].
  apply existsb_exists. exists a1; split; [eapply nth_error_In; eauto | exact H1].
Qed.

(** What a primitive leaves in a variable.

  It is assumed that it stores the pointer to something new as a whole, and not, say, byte by byte: then a pointer can also be read from there. This is like [gives_back] for what it returns. *)

Definition leaves_pointers : Prop := forall f optid k e le v m r E fl al rs L B x b nb h ty d c,
  sees (Returnstate v (Kcall optid f e le k) m, mk_ghost (Primitive r) (Followed E :: fl) al rs, L) B ->
  filling B = Some (x, b, nb) -> (pvars E)!x = Some h -> e!x = Some (b, ty) ->
  pointer_slot (prog_comp_env p) ty = Some d -> begins d m b c -> relabel m b nb h B c = Some h ->
  exists o, Mem.load Mptr m b d = Some (Vptr c o).

Hypothesis LP: leaves_pointers.

Lemma fill_there: forall f optid k e le v m r E fl al rs L (B: seen) x b nb h ty d c,
  sees (Returnstate v (Kcall optid f e le k) m, mk_ghost (Primitive r) (Followed E :: fl) al rs, L) B ->
  filling B = Some (x, b, nb) -> (pvars E)!x = Some h -> e!x = Some (b, ty) ->
  pointer_slot (prog_comp_env p) ty = Some d -> hidden_of sp f x = true ->
  ptr_in m b c -> relabel m b nb h B c = Some h -> has_at sees sp f e m (x, d) c.
Proof using CK HN PK LP.
  intros * O FB PV VA OP HI P RL.
  destruct (observed_safe _ _ _ CK HN _ PK _ _ O) as [G _].
  assert (ST: loose_step ge (Returnstate v (Kcall optid f e le k) m) E0 (State f Sskip k e (set_opttemp optid v le) m))
    by (constructor; constructor).
  destruct (ghost_step (globalenv p) sp (mk_ghost (Primitive r) (Followed E :: fl) al rs) (Returnstate v (Kcall optid f e le k) m) L)
    as [[g' L'] | v0] eqn:GS; [ | exfalso; eapply good_no_violation; eauto].
  assert (O2: sees (State f Sskip k e (set_opttemp optid v le) m, g', L') (learn pk sp (Returnstate v (Kcall optid f e le k) m,
     mk_ghost (Primitive r) (Followed E :: fl) al rs, L) B)) by (eapply observed_step; [exact O | econstructor; eauto]).
  rewrite ghost_step_primitive in GS. simpl in GS. inv GS.
  simpl in O2. rewrite FB, PV in O2.
  destruct (body_here _ _ _ _ _ _ _ _ _ _ _ _ O2) as (H & W & F).
  assert (BE: begins d m b c); [ | split; auto; destruct (LP _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ O FB PV VA OP BE RL) as (o & LD);
    exists b, ty, o; split; auto; split; auto; right; do 20 eexists; split; [exact O | eauto]].
  apply begins_in.
  apply ptr_in_at in P. destruct P as (y & P). exists y. split; auto.
  destruct (f_vars _ _ _ _ _ _ _ _ _ _ _ F _ _ _ VA) as (_ & BD & _).
  assert (R: 0 <= y < sizeof ge ty).
  { apply BD. destruct P as (o & q & n & P & _). eapply Mem.perm_max, Mem.perm_implies; eauto. constructor. }
  destruct (pointer_slot_size _ _ _ OP) as [DP _].
  destruct (zlt y d) as [LT | GE]; [ | destruct (zlt y (d + 8)); [lia | ]]; exfalso.
  all: eapply (w_numbers _ _ _ _ _ W); [eapply (f_places _ _ _ _ _ _ _ _ _ _ _ F); eauto; split; auto; eapply pointer_slot_rest; eauto; lia | exact P | ].
  all: unfold tracked; simpl; rewrite RL; discriminate.
Qed.

(** Functions that leave an empty structure. *)

Lemma exprlist_length: forall e le m al tys args, eval_exprlist ge e le m al tys args -> length args = length tys.
Proof using. induction 1; simpl; congruence. Qed.

Lemma exprlist_nth: forall e le m al tys args, eval_exprlist ge e le m al tys args ->
  forall n w, nth_error args n = Some w -> exists a ty v, nth_error al n = Some a /\ nth_error tys n = Some ty
    /\ eval_expr ge e le m a v /\ sem_cast v (typeof a) ty m = Some w.
Proof using.
  induction 1; intros n w N; destruct n; simpl in *; try discriminate; eauto.
  inv N. do 3 eexists. split; [reflexivity | ]. split; [reflexivity | ]. eauto.
Qed.

Lemma init_empties: forall f optid g t1 t2 t3 al k e le m E fl al0 rs L B t s1 sg n x d m',
  sees (State f (Scall optid (Evar g (Tfunction t1 t2 t3)) al) k e le m, mk_ghost (Followed E) fl al0 rs, L) B ->
  loose_step ge (State f (Scall optid (Evar g (Tfunction t1 t2 t3)) al) k e le m) t s1 ->
  ClightMonitor.callee sp e (Evar g (Tfunction t1 t2 t3)) = Some sg ->
  leaves_there (insight_of sp p) g d al n = true -> sig_out sg = Some n -> out_var e al n = Some x -> 0 <= d ->
  may_return ge s1 (Kcall optid f e le k) m' -> forall c, ~ has_at sees sp f e m' (x, d) c.
Proof using CK HN PK.
  intros * O ST CE LT SO OV _ (v & R) c (HI & b & ty & o0 & VA & BG & _).
  unfold leaves_there in LT. destruct (filled_at _ _ _) as [[off room] | ] eqn:FA; [ | discriminate].
  apply andb_true_iff in LT. destruct LT as [DP LN]. apply Z.leb_le in DP. assert (DP': 0 <= d - off) by lia. simpl in HI, VA, BG. apply load_begins in BG.
  destruct (body_here _ _ _ _ _ _ _ _ _ _ _ _ O) as (H & W & F).
  simpl in CE. destruct (e!g) eqn:EG; [discriminate | ]. simpl in LN. rewrite CE in LN.
  destruct ((prog_defmap p)!g) as [[[h | ] | ] | ] eqn:D; try discriminate. rewrite SO in LN.
  apply call_step in ST. destruct ST as (vf & fd & tys & rs1 & cc & tl & args & _ & EV & FF & TF & CV & EL & ->).
  assert (fd = Internal h).
  { inv EV. match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end; [congruence | ].
    match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end; try discriminate.
    match goal with X: Genv.find_symbol _ _ = Some ?l |- _ => pose proof (defined _ _ _ _ D X) as D1 end. simpl in FF.
    destruct (Ptrofs.eq_dec _ _); [ | discriminate].
    match type of D1 with Genv.find_funct_ptr _ ?l = _ => change (Genv.find_funct_ptr (globalenv p) l = Some fd) in FF end.
    congruence. }
  subst fd. apply converted_inside in CV. subst tl.
  pose proof LN as LN'. unfold clears in LN'. cbn [entering] in LN'. destruct (nth_error (fn_params h) n) as [[res pt] | ] eqn:NP; [ | discriminate].
  destruct pt as [ | | | | pt pa | | | | ]; try discriminate. clear LN'.
  assert (AT: forall w, nth_error args n = Some w -> exists o1, w = Vptr b o1 /\ Ptrofs.unsigned o1 = off /\ off + room <= Ptrofs.max_unsigned).
  { intros w NA. destruct (exprlist_nth _ _ _ _ _ _ EL _ _ NA) as (a & ty1 & v1 & N1 & N2 & EA & SC).
    simpl in TF. unfold type_of_function in TF. inv TF.
    assert (ty1 = Tpointer pt pa).
    { clear - N2 NP. revert n NP N2. induction (fn_params h) as [ | [y q] l]; intros [ | n] NP N2; simpl in *; try discriminate; [congruence | eauto]. }
    subst ty1. unfold filled_at in FA. unfold out_var in OV. rewrite N1 in OV, FA. destruct a as [ | | | | | | | q pq | | | | | | ]; try discriminate.
    inv EA; [ | match goal with X: eval_lvalue _ _ _ _ (Eaddrof _ _) _ _ _ |- _ => inv X end].
    match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => rename X into LV end.
    unfold typeof at 1 in SC. apply cast_pointer in SC. subst w. exists ofs.
    destruct (var_base q) as [[y | y] | ] eqn:VB; try discriminate OV. destruct (e!y) eqn:EY; inv OV.
    edestruct base_block with (e := e) as (ty2 & VA2); [exact VB | congruence | exact LV | ]. assert (loc = b) by congruence. subst loc.
    split; auto. match type of FA with context [path ?c ?a] => change c with (prog_comp_env p) in FA; destruct (path (prog_comp_env p) a) as [[[r0 d1] ex] | ] eqn:PA end; [ | discriminate].
    destruct (Escape.path_var (globalenv p) _ _ _ _ _ VB PA) as (t7 & ->). injection FA as -> <-.
    pose proof (path_range _ _ _ _ _ PA) as RG.
    destruct (path_eval ge e le m _ _ _ _ LV _ _ _ PA) as (_ & o2 & LR & OE).
    assert (RK: sizeof (prog_comp_env p) (typeof (Evar x t7)) <= Ptrofs.max_unsigned).
    { destruct (path_root _ _ _ _ _ PA) as [[X _] | [X _]]; unfold root_ok in X; apply Z.leb_le in X; exact X. }
    inv LR; [ | congruence]. rewrite Ptrofs.unsigned_zero in OE. split; [rewrite OE; [lia | exact RK] | ].
    unfold layout, insight_of. lia. }
  destruct (nth_error args n) as [w | ] eqn:NW.
  2: { exfalso. assert (X: length args = length (fn_params h)).
       { simpl in TF. unfold type_of_function in TF. inv TF. rewrite (exprlist_length _ _ _ _ _ _ EL). clear. induction (fn_params h) as [ | [? ?] l]; simpl; congruence. }
       apply nth_error_None in NW. assert (n < length (fn_params h))%nat by (apply nth_error_Some; congruence). lia. }
  destruct (AT _ eq_refl) as (o1 & -> & OE & RM).
  eapply (cleared_run p b d (Kcall optid f e le k) Logic.I (d - off) room h n args o1 m);
    [exact LN | exact NW | lia | rewrite OE; exact RM | eauto using here_valid | exact R | exact BG].
Qed.

(** ** Pointers to variables

  While the program owns something, the pointer that a primitive returned for it is not equal to the address of a variable. In C this is so for all objects
  that exist at the same time. CompCert's semantics says it, too, if there is a byte at both addresses. There is none after [malloc(0)]. Then the answer
  is given by [answer], which nothing is known about otherwise. *)

Definition addresses_differ : Prop := forall f s k e le m E fl al rs L B b r x h o y c t1 t2,
  sees (State f s k e le m, mk_ghost (Followed E) fl al rs, L) B -> B b = Some r ->
  (ptemps E)!x = Some h -> owner L h r -> le!x = Some (Vptr b o) -> provided sees b o ->
  Leaks.at_variable ge e y c -> b <> c -> is_place t1 = true -> is_place t2 = true ->
  Loose.answer Oeq t1 t2 (Vptr b o) (Vptr c Ptrofs.zero) = false /\ Loose.answer Oeq t1 t2 (Vptr c Ptrofs.zero) (Vptr b o) = false.

Hypothesis AD: addresses_differ.

Lemma owned_apart: forall f s k e le m E fl al rs L B b r x h o,
  sees (State f s k e le m, mk_ghost (Followed E) fl al rs, L) B -> B b = Some r ->
  (ptemps E)!x = Some h -> owner L h r -> le!x = Some (Vptr b o) -> provided sees b o -> Leaks.no_variable ge e b o.
Proof using CK HN PK AD.
  intros * O BB PT OW LE RB y c V. destruct (body_here _ _ _ _ _ _ _ _ _ _ _ _ O) as (H & W & F).
  assert (N: b <> c).
  { intros <-. destruct V as [(ty & V) | [_ V]].
    - destruct (f_vars _ _ _ _ _ _ _ _ _ _ _ F _ _ _ V) as (X & _).
      destruct (w_tracked _ _ _ _ _ W b) as [_ Y]; [unfold tracked; rewrite BB; discriminate | rewrite Y in X; discriminate X].
    - edestruct Frames.w_globals as (X & _); [exact W | exact V | ]. clear - X BB. congruence. }
  split; auto. intros. eapply AD; eauto.
Qed.

(** ** The result *)

Theorem insight_right: informed sp p sees (insight_of sp p).
Proof using CK HN PK LP AD.
  constructor.
- reflexivity.
- intros. eapply assign_stays; eauto.
- intros. eapply assign_arrives; eauto.
- intros. eapply call_stays; eauto.
- intros. eapply init_empties; eauto. eapply pointer_slot_size; eauto.
- intros. eapply fill_there; eauto.
- intros. eapply owned_apart; eauto.
Qed.

End INFORMED.
