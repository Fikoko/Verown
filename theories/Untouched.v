(** * What stays in a variable

  [Leaks] settles a debt when the program finds that the pointer at the start of a container is null. For that,
  the variable must still start with what a primitive has left there. This file proves what [informed] asks:
  - an assignment, or a call, that does not get the address of a variable does not change it. For calls, this is from [Reach];
  - then what is read from the start of the variable is the same pointer as before;
  - the pointer that a primitive leaves in a variable is at its start, if the rest of the structure is numbers. This is
    from [Escape];
  - a function that [clears] accepts leaves no pointer at the start of the structure that it writes;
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
  that they get, whole. They may call functions that do nothing. *)

Section CLEARS.

Variables (ce: composite_env) (defs: PTree.t (globdef (Ctypes.fundef function) type)).

(** A function that does nothing. *)

Definition idle (h: ident) : bool :=
  match defs!h with
  | Some (Gfun (Internal f)) => match fn_vars f, fn_body f with nil, Sskip => true | _, _ => false end
  | _ => false
  end.

(** [res] holds the address of the structure. [done]: it is written. *)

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
              if Pos.eqb r res && copied ty && (8 <=? sizeof ce ty) && own y then Some true else None
          | _, _ => None end
      end
  | Scall None (Evar h (Tfunction _ _ _)) _ => if negb (own h) && idle h then Some done else None
  | Sreturn None => if done then Some done else None
  | _ => None
  end.

(** The [n]th parameter is the structure's address. *)

Definition clears (f: function) (n: nat) : bool :=
  match nth_error (fn_params f) n with
  | Some (res, Tpointer _ _) =>
      match clearing (declared f) res false (fn_body f) with Some true => true | _ => false end
  | _ => false
  end.

End CLEARS.

Definition insight_of (sp: spec) (p: program) : insight :=
  let defs := prog_defmap p in
  mk_insight (prog_comp_env p) (fun g =>
    match sp!g, defs!g with
    | Some sg, Some (Gfun (Internal f)) =>
        match sig_out sg with Some n => clears (prog_comp_env p) defs f n | None => false end
    | _, _ => false end).

(** ** Memory *)

Definition only (b: block) : block -> bool := fun b1 => proj_sumbool (eq_block b1 b).

Lemma only_self: forall b, only b b = true.
Proof. intros. unfold only. destruct (eq_block b b); auto. Qed.

Lemma only_other: forall b b1, b1 <> b -> only b b1 = false.
Proof. intros. unfold only. destruct (eq_block b1 b); auto. contradiction. Qed.

Lemma begins_at_start: forall m b c, begins m b c <-> exists x, 0 <= x < 8 /\ ptr_at m b c x.
Proof.
  intros; split.
- intros (x & o & q & n & R & P & G). exists x. split; [exact R | exists o, q, n; auto].
- intros (x & R & o & q & n & P & G). exists x, o, q, n. auto.
Qed.

Lemma load_begins: forall m b c o, Mem.load Mptr m b 0 = Some (Vptr c o) -> begins m b c.
Proof. intros * L. apply begins_at_start. exists 0. split; [lia | eapply load_ptr_at; eauto]. Qed.

Lemma same_back: forall b c m m', same (only b) m m' -> Mem.valid_block m b -> begins m' b c -> begins m b c.
Proof.
  intros * S V B. apply begins_at_start in B. destruct B as (x & R & o & q & n & P & G). apply begins_at_start.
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

(** What is written after the first pointer leaves it alone. *)

Lemma assign_beside: forall ce ty m b1 o v m' w, assign_loc ce ty m b1 o Full v m' -> size_chunk Mptr <= Ptrofs.unsigned o ->
  Mem.load Mptr m b1 0 = Some w -> Mem.load Mptr m' b1 0 = Some w.
Proof using.
  intros * A LT LD. rewrite <- LD. inv A.
- match goal with X: Mem.storev _ _ _ _ = _ |- _ => apply storev_store in X; eapply Mem.load_store_other; [exact X | right; left; lia] end.
- match goal with X: Mem.storebytes _ _ _ _ = _ |- _ => eapply Mem.load_storebytes_other; [exact X | right; left; lia] end.
Qed.

Lemma store_starts: forall ce t a m b1 b o m', assign_loc ce (Tpointer t a) m b1 Ptrofs.zero Full (Vptr b o) m' -> Mem.load Mptr m' b1 0 = Some (Vptr b o).
Proof using.
  intros * A. inv A; try discriminate. match goal with X: access_mode _ = _ |- _ => inv X end.
  match goal with X: Mem.storev _ _ _ _ = _ |- _ => apply storev_store in X; rename X into ST end.
  rewrite Ptrofs.unsigned_zero in ST. apply Mem.load_store_same in ST. exact ST.
Qed.

(** A structure is copied, with its first bytes. *)

Lemma copy_starts: forall ce ty m b1 v m' b2, assign_loc ce ty m b1 Ptrofs.zero Full v m' ->
  copied ty = true -> 8 <= sizeof ce ty -> v = Vptr b2 Ptrofs.zero ->
  forall w, Mem.load Mptr m b2 0 = Some w -> Mem.load Mptr m' b1 0 = Some w.
Proof.
  intros * A CP SZ -> w LD. unfold copied in CP. inv A; try (match goal with H: access_mode ty = _ |- _ => rewrite H in CP end; discriminate).
  rewrite Ptrofs.unsigned_zero in *.
  match goal with X: Mem.loadbytes _ _ _ _ = Some _ |- _ => rename X into LB end.
  match goal with X: Mem.storebytes _ _ _ _ = Some _ |- _ => rename X into SB end.
  assert (LEN: Z.of_nat (length bytes) = sizeof ce ty) by (apply Mem.loadbytes_length in LB; rewrite LB; lia).
  pose proof (Mem.loadbytes_storebytes_same _ _ _ _ _ SB) as LB'. rewrite LEN in LB'.
  change (size_chunk Mptr) with 8 in *.
  replace (sizeof ce ty) with (8 + (sizeof ce ty - 8)) in LB, LB' by lia.
  apply Mem.loadbytes_split in LB; [ | lia | lia]. destruct LB as (l1 & l2 & X1 & _ & E1).
  apply Mem.loadbytes_split in LB'; [ | lia | lia]. destruct LB' as (l3 & l4 & X3 & _ & E3).
  assert (l3 = l1).
  { apply Mem.loadbytes_length in X1. apply Mem.loadbytes_length in X3. rewrite E1 in E3.
    apply (f_equal (firstn (length l1))) in E3. rewrite firstn_app, Nat.sub_diag, firstn_all, app_nil_r in E3.
    replace (length l1) with (length l3) in E3 by congruence. rewrite firstn_app, Nat.sub_diag, firstn_all, app_nil_r in E3. auto. }
  subst l3. apply Mem.load_valid_access in LD as AL. destruct AL as [_ AL].
  destruct (Mem.load_loadbytes _ _ _ _ _ LD) as (l5 & X5 & ->). change (size_chunk Mptr) with 8 in X5.
  assert (l5 = l1) by congruence. subst l5. apply (Mem.loadbytes_load Mptr); [exact X3 | exact AL].
Qed.

(** Nothing else is there afterwards. *)

Lemma copy_brings: forall ce ty m b1 v m' c, assign_loc ce ty m b1 Ptrofs.zero Full v m' ->
  copied ty = true -> 8 <= sizeof ce ty -> begins m' b1 c -> exists b2 o2, v = Vptr b2 o2 /\ ptr_in m b2 c.
Proof.
  intros * A CP SZ B. pose proof (assign_perm _ _ _ _ _ _ _ _ A) as [PE _].
  assert (PR: forall b o, Mem.perm m' b o Cur Readable -> Mem.perm m b o Cur Readable) by (intros; apply PE; auto).
  unfold copied in CP. inv A; try (match goal with H: access_mode ty = _ |- _ => rewrite H in CP end; discriminate).
  apply begins_at_start in B. destruct B as (x & R & P). rewrite Ptrofs.unsigned_zero in *.
  match goal with X: Mem.loadbytes _ _ _ _ = Some _ |- _ => rename X into LB end.
  match goal with X: Mem.storebytes _ _ _ _ = Some _ |- _ => rename X into SB end.
  assert (LEN: Z.of_nat (length bytes) = sizeof ce ty) by (apply Mem.loadbytes_length in LB; rewrite LB; lia).
  destruct (written_at _ _ _ _ _ (Mem.storebytes_mem_contents _ _ _ _ _ SB) PR _ _ _ P) as [[_ N] | (_ & ofs & q & n & I)].
- exfalso. apply N. split; auto. lia.
- unfold Mem.loadbytes in LB. destruct (Mem.range_perm_dec m _ _ _ _ _) as [RP | ]; inv LB.
  apply getN_in in I. destruct I as (y & Y1 & Y2). do 2 eexists. split; [reflexivity | ].
  exists y, ofs, q, n. split; auto. apply RP. lia.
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

(** ** Structures with one pointer *)

Lemma one_pointer_size: forall ce ty, one_pointer ce ty = true -> 8 <= sizeof ce ty /\ copied ty = true.
Proof.
  unfold one_pointer; intros ce ty O. destruct ty; try discriminate. destruct (ce!i); try discriminate.
  destruct (co_members c); try discriminate. destruct (field_offset _ _ _) as [[[ | | ] [ | ]] | ]; try discriminate.
  destruct (field_type _ _) as [[] | ]; try discriminate. apply andb_true_iff in O. destruct O as [O _].
  apply Z.leb_le in O. auto.
Qed.

Lemma one_pointer_rest: forall ce ty x, one_pointer ce ty = true -> 8 <= x < sizeof ce ty -> numeric ce ty x.
Proof.
  unfold one_pointer; intros ce ty x O R. destruct ty; try discriminate. destruct (ce!i) as [co | ] eqn:CO; try discriminate.
  split; auto. destruct (co_members co) as [ | m0 ms] eqn:MS; try discriminate.
  destruct (field_offset ce (name_member m0) (m0 :: ms)) as [[[ | | ] [ | ]] | ] eqn:FO; try discriminate.
  destruct (field_type (name_member m0) (m0 :: ms)) as [[] | ] eqn:FT; try discriminate.
  apply andb_true_iff in O. destruct O as [_ O]. rewrite forallb_forall in O.
  set (covers := fun m => match field_offset ce (name_member m) (m0 :: ms), field_type (name_member m) (m0 :: ms) with
                          | Errors.OK (d, _), Errors.OK ty' => (d <=? x) && (x <? d + sizeof ce ty')
                          | _, _ => false end).
  destruct (existsb covers ms) eqn:EX.
- apply existsb_exists in EX. destruct EX as (m & I & C). specialize (O _ I). unfold covers in C.
  destruct (field_offset ce (name_member m) (m0 :: ms)) as [[d1 [ | ]] | ] eqn:FO1; try discriminate.
  destruct (field_type (name_member m) (m0 :: ms)) as [ty1 | ] eqn:FT1; try discriminate.
  rewrite !andb_true_iff in O. destruct O as [[O1 O2] O3]. apply Z.leb_le in O1. apply Z.leb_le in O2.
  apply andb_true_iff in C. destruct C as [C1 C2]. apply Z.leb_le in C1. apply Z.ltb_lt in C2.
  replace x with (d1 + (x - d1)) by lia. eapply number_field; eauto; try (rewrite MS; eauto).
  eapply numbers_only_ok; eauto. lia.
- eapply number_gap; eauto; [lia | ]. rewrite MS. intros i1 d1 bf1 ty1 FO1 FT1.
  destruct (field_member _ _ _ FT1) as (m & [-> | I] & <-).
  + rewrite FO in FO1. rewrite FT in FT1. inv FO1. inv FT1. split; auto. change (sizeof ce (Tpointer _ _)) with 8. lia.
  + specialize (O _ I). rewrite FO1, FT1 in O. destruct bf1; try discriminate. split; auto. intros X.
    assert (Y: existsb covers ms = true); [ | congruence].
    apply existsb_exists. exists m; split; auto. unfold covers. rewrite FO1, FT1.
    apply andb_true_iff. split; [apply Z.leb_le | apply Z.ltb_lt]; lia.
Qed.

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

(** ** Runs of the functions that [clears] accepts *)

Section CLEARED.

Variables (p: program) (f: function) (res: ident).
Variables (b1: block) (K: cont).
Hypothesis KC: is_call_cont K.

Local Notation ge := (globalenv p).

Definition empty (m: mem) : Prop := forall c, ~ begins m b1 c.

Record tidy (done: bool) (e: env) (le: temp_env) (m: mem) : Prop := {
  ti_names: Reach.names f e;
  ti_vars: forall y b ty, e!y = Some (b, ty) -> b <> b1 /\ forall c, ~ ptr_in m b c;
  ti_res: le!res = Some (Vptr b1 Ptrofs.zero);
  ti_valid: Mem.valid_block m b1;
  ti_done: done = true -> empty m
}.

Inductive rest : bool -> cont -> Prop :=
  | rest_end: rest true K
  | rest_seq: forall d s k d', clearing (prog_comp_env p) (prog_defmap p) (declared f) res d s = Some d' -> rest d' k -> rest d (Kseq s k).

Definition idle_fun (h: function) : Prop := fn_vars h = nil /\ fn_body h = Sskip.

Inductive cleared : state -> Prop :=
  | cleared_body: forall d d' s k e le m, tidy d e le m -> clearing (prog_comp_env p) (prog_defmap p) (declared f) res d s = Some d' -> rest d' k ->
      cleared (State f s k e le m)
  | cleared_call: forall h args d k e le m, idle_fun h -> tidy d e le m -> rest d k ->
      cleared (Callstate (Internal h) args (Kcall None f e le k) m)
  | cleared_in: forall h le0 d k e le m, tidy d e le m -> rest d k ->
      cleared (State h Sskip (Kcall None f e le k) empty_env le0 m)
  | cleared_back: forall v d k e le m, tidy d e le m -> rest d k ->
      cleared (Returnstate v (Kcall None f e le k) m)
  | cleared_end: forall v m, empty m -> cleared (Returnstate v K m).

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

(** An assignment to a variable of the function. *)

Lemma tidy_other: forall d e le m m' loc ty ofs bf v, tidy d e le m -> assign_loc ge ty m loc ofs bf v m' ->
  loc <> b1 -> (forall c, ~ brings ge m ty v c) -> tidy d e le m'.
Proof using.
  intros * [N V R B D] AS NE NB. pose proof (assign_other _ _ _ _ _ _ _ _ AS (only b1) (only_other _ _ NE)) as SM.
  constructor; auto.
- intros y b t Y. destruct (V _ _ _ Y) as [V1 V2]. split; auto. intros c P.
  destruct (assign_ptr _ _ _ _ _ _ _ _ AS _ _ P) as [Q | [_ Q]]; [eapply V2; eauto | eapply NB; eauto].
- unfold Mem.valid_block in *. rewrite (proj2 (assign_perm _ _ _ _ _ _ _ _ AS)). auto.
- intros X c Y. eapply (D X). eapply same_back; eauto.
Qed.

Lemma cleared_start: forall n args m, clears (prog_comp_env p) (prog_defmap p) f n = true -> nth_error (map fst (fn_params f)) n = Some res ->
  (forall w, nth_error args n = Some w -> w = Vptr b1 Ptrofs.zero) -> Mem.valid_block m b1 ->
  forall t s, loose_step ge (Callstate (Internal f) args K m) t s -> cleared s.
Proof using.
  intros * C NR NA V t s ST. unfold clears in C. rewrite nth_error_map in NR.
  destruct (nth_error (fn_params f) n) as [[r ty] | ] eqn:NP; [ | discriminate]. inv NR.
  destruct ty; try discriminate. destruct (clearing _ _ _ _ _ _) as [[ | ] | ] eqn:CL; try discriminate.
  inv_loose ST. match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end.
  match goal with X: alloc_variables _ _ _ _ _ _ |- _ => rename X into AL end.
  match goal with X: bind_parameter_temps _ _ _ = Some _ |- _ => rename X into BP end.
  match goal with X: list_norepet (var_names (fn_params f)) |- _ => rename X into NR end.
  econstructor; [ | exact CL | constructor].
  destruct (alloc_vars _ _ _ _ _ _ AL) as (A1 & A2 & A3 & A4). constructor.
- eapply names_alloc; eauto. exact none.
- intros y b t0 Y. destruct (A3 _ _ _ Y) as [Z | [Z1 Z2]]; [unfold empty_env in Z; rewrite PTree.gempty in Z; discriminate | ].
  split; [congruence | ]. intros c P. apply A2 in P. destruct P as (o & q & n1 & P1 & P & _). apply Z1. eapply Mem.perm_valid_block; eauto.
- assert (NA': nth_error args n = Some (Vptr b1 Ptrofs.zero)).
  { assert (LN: forall l a le1, bind_parameter_temps l a le1 = Some le -> length a = length l).
    { induction l as [ | [x1 t1] l]; intros [ | w a1] le1 X; simpl in *; try discriminate; eauto. }
    apply LN in BP. destruct (nth_error args n) as [w | ] eqn:Z; [f_equal; auto | ].
    apply nth_error_None in Z. assert (n < length (fn_params f))%nat by (apply nth_error_Some; congruence). lia. }
  clear NA. rename NA' into NA. clear - NR BP NP NA. revert args NA BP. generalize (create_undef_temps (fn_temps f)).
  revert n NP NR. induction (fn_params f) as [ | [x t1] l]; intros n NP NR le0 args NA BP; [destruct n; discriminate | ].
  destruct args as [ | w args]; [destruct n; discriminate | ]. simpl in BP. simpl in NR. inv NR.
  destruct n; simpl in NP, NA; [ | eapply IHl; eauto]. inv NP. inv NA.
  match goal with X: ~ In _ _ |- _ => rename X into NI end. clear IHl.
  assert (KEEP: forall l args le1, ~ In res (var_names l) -> bind_parameter_temps l args le1 = Some le -> le!res = le1!res).
  { induction l0 as [ | [x1 t2] l0]; intros args1 le1 N1 B1; simpl in B1; destruct args1; try discriminate; [congruence | ].
    simpl in N1. rewrite (IHl0 _ _ (fun X => N1 (or_intror X)) B1). apply PTree.gso. intros ->. apply N1; auto. }
  rewrite (KEEP _ _ _ NI BP). apply PTree.gss.
- auto.
- discriminate.
Qed.

Lemma rest_depth: forall d k, rest d k -> (Leaks.depth K <= Leaks.depth k)%nat.
Proof using. induction 1; simpl; lia. Qed.

Lemma cleared_return: forall d e le m m', tidy d e le m -> d = true ->
  Mem.free_list m (blocks_of_env ge e) = Some m' -> empty m'.
Proof using.
  intros * T -> F c X. destruct (free_vars _ _ _ F) as (_ & _ & SM). destruct T as [_ V _ B D].
  eapply (D eq_refl). eapply same_back; [ | exact B | exact X]. apply SM.
  intros b lo hi I. unfold blocks_of_env, block_of_binding in I. apply in_map_iff in I. destruct I as ([y [b2 ty]] & E & I). inv E.
  apply PTree.elements_complete in I. apply only_other. apply (proj1 (V _ _ _ I)).
Qed.

Lemma tidy_temps: forall d e le m, tidy d e le m -> tidy d e (set_opttemp None Vundef le) m.
Proof using. auto. Qed.

Lemma rest_call_cont: forall d k, rest d k -> call_cont k = K.
Proof using KC. induction 1; simpl; auto. apply call_cont_id; auto. Qed.

(** One assignment. *)

Lemma tidy_assign: forall d d' a1 a2 e le m m' loc ofs bf v2 v, tidy d e le m ->
  clearing (prog_comp_env p) (prog_defmap p) (declared f) res d (Sassign a1 a2) = Some d' ->
  eval_lvalue ge e le m a1 loc ofs bf -> eval_expr ge e le m a2 v2 ->
  sem_cast v2 (typeof a2) (typeof a1) m = Some v -> assign_loc ge (typeof a1) m loc ofs bf v m' ->
  tidy d' e le m'.
Proof using.
  intros * T CL LV EV SC AS. simpl in CL. destruct (var_base a1) as [[y | y] | ] eqn:VB; try (destruct a1; discriminate).
- destruct (declared f y && constant a2) eqn:G; inv CL. apply andb_true_iff in G. destruct G as [G1 G2].
  apply (ti_names _ _ _ _ T) in G1. destruct (base_block _ _ _ _ _ VB G1 _ _ _ LV) as (ty & VA).
  eapply tidy_other; [exact T | exact AS | exact (proj1 (ti_vars _ _ _ _ T _ _ _ VA)) | ].
  intros c X. assert (Y: exists b o, v = Vptr b o).
  { unfold brings in X. destruct (copied _); [destruct X as (b2 & o2 & X & _) | destruct X as (o2 & X)]; eauto. }
  destruct Y as (b & o & ->). apply cast_ptr in SC. eapply constant_value; eauto.
- destruct a1; try discriminate. destruct a1; try discriminate. destruct a2; try discriminate.
  destruct (_ && _) eqn:G; inv CL. rewrite !andb_true_iff in G. destruct G as [[[G1 G2] G3] G4].
  apply Pos.eqb_eq in G1. subst i. apply Z.leb_le in G3. apply (ti_names _ _ _ _ T) in G4.
  destruct T as [N V R B D]. simpl typeof in *. inv LV.
  match goal with X: eval_expr _ _ _ _ (Etempvar _ _) _ |- _ => inv X end;
    [ | match goal with X: eval_lvalue _ _ _ _ (Etempvar _ _) _ _ _ |- _ => inv X end].
  match goal with X: le!res = Some (Vptr loc ofs) |- _ => rewrite R in X; inv X end.
  destruct (e!i0) as [[b2 t2] | ] eqn:VA; [ | contradiction]. destruct (V _ _ _ VA) as [V1 V2].
  constructor; auto.
  + intros y b t3 Y. destruct (V _ _ _ Y) as [Y1 Y2]. split; auto. intros c P.
    destruct (assign_ptr _ _ _ _ _ _ _ _ AS _ _ P) as [Q | [Q _]]; [eapply Y2; eauto | contradiction].
  + unfold Mem.valid_block in *. rewrite (proj2 (assign_perm _ _ _ _ _ _ _ _ AS)). auto.
  + intros _ c X. destruct (copy_brings _ _ _ _ _ _ _ AS G2 G3 X) as (b3 & o3 & -> & P).
    apply cast_ptr in SC. subst v2. inv EV.
    match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end; [ | congruence].
    match goal with X: e!i0 = Some (?l, _), Y: e!i0 = Some (b2, _) |- _ => assert (l = b2) by congruence; subst l end.
    match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end.
    * match goal with X: Mem.loadv _ _ _ = _ |- _ => apply loadv_load in X; apply load_ptr in X; eapply V2; eauto end.
    * eapply V2; eauto.
    * eapply V2; eauto.
Qed.

Lemma cleared_step: forall s t s', cleared s -> ~ Frames.returned K s -> loose_step ge s t s' -> cleared s'.
Proof using KC.
  intros * C NR ST. inv C.
- match goal with X: tidy _ _ _ _ |- _ => rename X into T end.
  match goal with X: clearing _ _ _ _ _ _ = Some _ |- _ => rename X into CL end.
  match goal with X: rest _ _ |- _ => rename X into RS end.
  destruct s0; try discriminate CL.
  + (* skip *)
    simpl in CL. inv CL.
    inv_loose ST; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end);
    inv RS; try contradiction; try (match goal with X: K = _ |- _ => rewrite X in KC; contradiction end);
    try (econstructor; eauto; fail).
    apply cleared_end. eapply cleared_return; eauto.
  + (* assign *)
    apply assign_step in ST. destruct ST as (l1 & ofs & bf & v2 & v & m1 & LV & EV & SC & AS & ->).
    eapply cleared_body with (d := d') (d' := d'); [eapply tidy_assign; eauto | reflexivity | exact RS].
  + (* call *)
    simpl in CL. destruct o; try discriminate. destruct e0; try discriminate. destruct t0; try discriminate.
    destruct (negb (declared f i) && idle (prog_defmap p) i) eqn:G; inv CL. apply andb_true_iff in G. destruct G as [G1 G2].
    apply negb_true_iff in G1. unfold idle in G2.
    destruct ((prog_defmap p)!i) as [[[h | ] | ] | ] eqn:D; try discriminate.
    apply call_step in ST. destruct ST as (vf & fd & tys & rs & cc & tl & args & _ & EV & FF & _ & _ & _ & ->).
    inv EV. match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end.
    { exfalso. assert (declared f i = true) by (apply (ti_names _ _ _ _ T); congruence). congruence. }
    match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end; try discriminate.
    match goal with X: Genv.find_symbol _ _ = Some ?l |- _ => pose proof (defined _ _ _ _ D X) as D1 end. simpl in FF.
    destruct (Ptrofs.eq_dec _ _); [ | discriminate].
    match type of D1 with Genv.find_funct_ptr _ ?l = _ => change (Genv.find_funct_ptr (globalenv p) l = Some fd) in FF end.
    assert (fd = Internal h) by congruence. subst fd. econstructor; eauto.
    unfold idle_fun. destruct (fn_vars h); [ | discriminate]. destruct (fn_body h); try discriminate. auto.
  + (* sequence *)
    simpl in CL. destruct (clearing _ _ _ _ _ s0_1) as [d1 | ] eqn:C1; [ | discriminate].
    inv_loose ST; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end).
    econstructor; eauto. econstructor; eauto.
  + (* return *)
    simpl in CL. destruct o; try discriminate. destruct d; inv CL.
    inv_loose ST; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end).
    rewrite (rest_call_cont _ _ RS). apply cleared_end. eapply cleared_return; eauto.
- match goal with X: idle_fun _ |- _ => destruct X as [I1 I2] end.
  inv_loose ST. match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end.
  match goal with X: alloc_variables _ _ _ _ _ _ |- _ => rewrite I1 in X; inv X end.
  rewrite I2. eapply cleared_in; eauto.
- inv_loose ST; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end).
  match goal with X: Mem.free_list _ _ = _ |- _ => simpl in X; inv X end. eapply cleared_back; eauto.
- inv_loose ST. eapply cleared_body with (d := d) (d' := d); [ | reflexivity | auto]. assumption.
- exfalso. apply NR. do 2 eexists; reflexivity.
Qed.

Lemma cleared_run: forall n args m, clears (prog_comp_env p) (prog_defmap p) f n = true -> nth_error (map fst (fn_params f)) n = Some res ->
  (forall w, nth_error args n = Some w -> w = Vptr b1 Ptrofs.zero) -> Mem.valid_block m b1 ->
  forall v m', run_to ge K (Callstate (Internal f) args K m) (Returnstate v K m') -> empty m'.
Proof using KC.
  intros * C NR NA V v m' R.
  assert (X: forall s, run_to ge K (Callstate (Internal f) args K m) s -> s = Callstate (Internal f) args K m \/ cleared s).
  { intros s R1. remember (Callstate (Internal f) args K m) as s0 eqn:E0.
    induction R1 as [ | s1 s2 t s3 R1 IH NT ST]; auto. right.
    destruct (IH E0 R) as [-> | IH']; [subst s1; eapply cleared_start; eauto | eapply cleared_step; eauto]. }
  destruct (X _ R) as [Y | Y]; [discriminate | ]. remember (Returnstate v K m') as s. destruct Y; inv Heqs; auto.
  exfalso. match goal with Z: rest _ _, Q: Kcall _ _ _ _ _ = K |- _ => apply rest_depth in Z; rewrite <- Q in Z; simpl in Z end. lia.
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
  (forall y, In y l -> begins_at sees sp f e m y c) -> (forall x, loc x = true -> e!x <> None) ->
  forall x, In x (moved (Some (insight_of sp p)) (hidden_of sp f) loc a1 a2 l) -> begins_at sees sp f e m' x c.
Proof using CK HN PK.
  intros * O ST BE LO x I. destruct (body_here _ _ _ _ _ _ _ _ _ _ _ _ O) as (H & W & F).
  apply assign_step in ST. destruct ST as (l1 & ofs & bf & v2 & v & m1 & LV & EV & SC & AS & ES). inv ES.
  assert (KEPT: In x (filter (fun x => negb (hot nobody (Pos.eqb x) true a1) || beside (prog_comp_env p) x a1) l) -> begins_at sees sp f e m1 x c).
  { intros J. apply filter_In in J. destruct J as [J NH].
    destruct (BE _ J) as (HI & b & ty & o0 & VA & BG & PR). split; auto. exists b, ty, o0. split; auto. split; auto.
    apply orb_true_iff in NH. destruct NH as [NH | NH].
    2: { unfold beside in NH. destruct (path (prog_comp_env p) a1) as [[[r d] ex] | ] eqn:PA; [ | discriminate].
         destruct r; try discriminate. apply andb_true_iff in NH. destruct NH as [XY LD]. apply Pos.eqb_eq in XY. subst i. apply Z.leb_le in LD.
         destruct (path_eval ge _ _ _ _ _ _ _ LV _ _ _ PA) as (-> & o1 & L1 & OE).
         assert (RO: root_ok (prog_comp_env p) (Evar x t0) = true) by (destruct (path_root _ _ _ _ _ PA) as [[Y _] | [Y _]]; exact Y).
         destruct (root_whole ge _ _ _ _ _ _ RO ltac:(eauto) L1) as (-> & B1). specialize (OE B1).
         rewrite Ptrofs.unsigned_zero in OE. simpl in OE.
         assert (l1 = b) by (inv L1; congruence). subst l1. eapply assign_beside; eauto. lia. }
    apply negb_true_iff in NH.
    destruct (alone _ _ _ _ _ _ _ _ _ _ _ _ W F _ _ _ VA HI) as (W1 & E1 & T1).
    destruct (eval_hot _ _ _ _ _ _ _ _ W1 T1 E1) as [_ HL]. destruct (HL _ _ _ _ LV) as [A _].
    destruct (A _ _ eq_refl) as (_ & _ & Z). eapply same_load; [ | apply only_self | exact BG].
    eapply assign_other; [exact AS | ]. apply not_true_iff_false. intros X. rewrite (Z X) in NH. discriminate. }
  unfold moved in I. destruct a1; auto. destruct a2; auto.
  destruct (_ && mem_id i0 l) eqn:G; auto. destruct I as [<- | I]; auto.
  rewrite !andb_true_iff in G. destruct G as [[[OP TE] [HI LC]] ML]. apply proj_sumbool_true in TE. subst t0.
  apply mem_id_in in ML. destruct (BE _ ML) as (_ & b2 & ty2 & o2 & VA2 & BG & PR).
  destruct OP as [CP SZ]. apply Z.leb_le in SZ. simpl in SZ, CP. simpl typeof in *.
  inv LV; [ | exfalso; eapply LO; eauto].
  split; auto. exists l1, t1, o2. split; auto. split; auto.
  assert (V: v = Vptr b2 Ptrofs.zero).
  { assert (CC: access_mode t1 = By_copy) by (unfold copied in CP; destruct (access_mode t1); auto; discriminate).
    assert (AV: exists b3 o3, v = Vptr b3 o3) by (inv AS; try congruence; eauto).
    destruct AV as (b3 & o3 & ->). apply cast_ptr in SC. subst v2.
    inv EV. match goal with X: eval_lvalue _ _ _ _ (Evar i0 t1) _ _ _ |- _ => inv X end; [ | congruence].
    match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end; simpl in *; try congruence. }
  eapply copy_starts; eauto.
Qed.

(** An assignment to the first field. *)

Lemma assign_arrives: forall f a1 a2 k e le m E fl al rs L B t m' x y c o,
  sees (State f (Sassign a1 a2) k e le m, mk_ghost (Followed E) fl al rs, L) B ->
  loose_step ge (State f (Sassign a1 a2) k e le m) t (State f Sskip k e le m') ->
  first_of (layout (insight_of sp p)) a1 = Some x -> exact a2 = Some y -> hidden_of sp f x = true -> e!x <> None ->
  le!y = Some (Vptr c o) -> provided sees c o -> begins_at sees sp f e m' x c.
Proof using.
  intros * _ ST FO EX HI LO LE PR. split; auto.
  apply assign_step in ST. destruct ST as (l1 & ofs & bf & v2 & v & m1 & LV & EV & SC & AS & ES). inv ES.
  pose proof (exact_value _ _ _ _ _ _ _ _ _ EV EX LE) as V2. subst v2.
  change (layout (insight_of sp p)) with (prog_comp_env p) in FO.
  destruct a1 as [ | | | | | | | | | | a1 t0 | a1 g t0 | | ]; try discriminate FO; [destruct t0; try discriminate FO; inv LV | ].
  destruct a1 as [ | | | | z t1 | | | | | | | | | ]; try discriminate FO. destruct t0 as [ | | | | tp ap | | | | ]; try discriminate FO.
  cbn [first_of typeof] in FO. destruct t1 as [ | | | | | | | sid sa | ]; try discriminate FO.
  match type of FO with context [PTree.get ?i ?t] => destruct (PTree.get i t) as [co | ] eqn:CO; [ | discriminate FO] end.
  destruct (field_offset _ _ _) as [[[ | | ] []] | ] eqn:OF; try discriminate FO. inv FO.
  simpl typeof in *. apply cast_pointer in SC. subst v.
  inv LV; match goal with X: typeof _ = _ |- _ => simpl in X; inv X end.
  match goal with X: _ ! _ = Some ?c0, Y: field_offset _ _ (co_members ?c0) = _ |- _ =>
    change (genv_cenv ge) with (prog_comp_env p) in X, Y; assert (c0 = co) by congruence; subst c0; rewrite OF in Y; inv Y end.
  match goal with X: eval_expr _ _ _ _ (Evar _ _) _ |- _ => inv X end.
  match goal with X: eval_lvalue _ _ _ _ (Evar _ _) _ _ _ |- _ => inv X end; [ | congruence].
  match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end; try discriminate.
  do 3 eexists. split; [eassumption | ]. split; [eapply store_starts; exact AS | exact PR].
Qed.

(** A call that does not get the address of a variable does not change it. *)

Lemma call_stays: forall f optid a al k e le m E fl al0 rs L B t s1 m' x c,
  sees (State f (Scall optid a al) k e le m, mk_ghost (Followed E) fl al0 rs, L) B ->
  loose_step ge (State f (Scall optid a al) k e le m) t s1 ->
  may_return ge s1 (Kcall optid f e le k) m' ->
  existsb (hot nobody (Pos.eqb x) false) al = false -> begins_at sees sp f e m x c -> begins_at sees sp f e m' x c.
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
  assert (Y: existsb (hot nobody (Pos.eqb x) false) al = true); [ | congruence].
  apply existsb_exists. exists a1; split; [eapply nth_error_In; eauto | exact H1].
Qed.

(** What a primitive leaves in a variable.

  It is assumed that it stores the pointer to something new as a whole, and not, say, byte by byte: then a pointer can also be read from there. This is like [gives_back] for what it returns. *)

Definition leaves_pointers : Prop := forall f optid k e le v m r E fl al rs L B x b nb h ty c,
  sees (Returnstate v (Kcall optid f e le k) m, mk_ghost (Primitive r) (Followed E :: fl) al rs, L) B ->
  filling B = Some (x, b, nb) -> (pvars E)!x = Some h -> e!x = Some (b, ty) ->
  one_pointer (prog_comp_env p) ty = true -> begins m b c -> relabel m b nb h B c = Some h ->
  exists o, Mem.load Mptr m b 0 = Some (Vptr c o).

Hypothesis LP: leaves_pointers.

Lemma fill_starts: forall f optid k e le v m r E fl al rs L (B: seen) x b nb h ty c,
  sees (Returnstate v (Kcall optid f e le k) m, mk_ghost (Primitive r) (Followed E :: fl) al rs, L) B ->
  filling B = Some (x, b, nb) -> (pvars E)!x = Some h -> e!x = Some (b, ty) ->
  one_pointer (prog_comp_env p) ty = true -> hidden_of sp f x = true ->
  ptr_in m b c -> relabel m b nb h B c = Some h -> begins_at sees sp f e m x c.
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
  assert (BE: begins m b c); [ | split; auto; destruct (LP _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ O FB PV VA OP BE RL) as (o & LD);
    exists b, ty, o; split; auto; split; auto; right; do 19 eexists; split; [exact O | eauto]].
  apply begins_at_start.
  apply ptr_in_at in P. destruct P as (y & P). exists y. split; auto.
  destruct (f_vars _ _ _ _ _ _ _ _ _ _ _ F _ _ _ VA) as (_ & BD & _).
  assert (R: 0 <= y < sizeof ge ty).
  { apply BD. destruct P as (o & q & n & P & _). eapply Mem.perm_max, Mem.perm_implies; eauto. constructor. }
  destruct (zlt y 8); [lia | ]. exfalso.
  eapply (w_numbers _ _ _ _ _ W); [ | exact P | ].
- eapply (f_places _ _ _ _ _ _ _ _ _ _ _ F); eauto. split; auto. apply one_pointer_rest; auto. lia.
- unfold tracked. simpl. rewrite RL. discriminate.
Qed.

(** Functions that leave an empty structure. *)

Lemma exprlist_nth: forall e le m al tys args, eval_exprlist ge e le m al tys args ->
  forall n w, nth_error args n = Some w -> exists a ty v, nth_error al n = Some a /\ nth_error tys n = Some ty
    /\ eval_expr ge e le m a v /\ sem_cast v (typeof a) ty m = Some w.
Proof using.
  induction 1; intros n w N; destruct n; simpl in *; try discriminate; eauto.
  inv N. do 3 eexists. split; [reflexivity | ]. split; [reflexivity | ]. eauto.
Qed.

Lemma init_empties: forall f optid g t1 t2 t3 al k e le m E fl al0 rs L B t s1 sg n x m',
  sees (State f (Scall optid (Evar g (Tfunction t1 t2 t3)) al) k e le m, mk_ghost (Followed E) fl al0 rs, L) B ->
  loose_step ge (State f (Scall optid (Evar g (Tfunction t1 t2 t3)) al) k e le m) t s1 ->
  ClightMonitor.callee sp e (Evar g (Tfunction t1 t2 t3)) = Some sg ->
  leaves_nothing (insight_of sp p) g = true -> sig_out sg = Some n -> out_var e al n = Some x ->
  may_return ge s1 (Kcall optid f e le k) m' -> forall c, ~ begins_at sees sp f e m' x c.
Proof using CK HN PK.
  intros * O ST CE LN SO OV (v & R) c (HI & b & ty & o0 & VA & BG & _). apply load_begins in BG.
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
  pose proof LN as LN'. unfold clears in LN'. destruct (nth_error (fn_params h) n) as [[res pt] | ] eqn:NP; [ | discriminate].
  destruct pt as [ | | | | pt pa | | | | ]; try discriminate. clear LN'.
  assert (EM: empty b m').
  { eapply (cleared_run p h res b (Kcall optid f e le k) Logic.I n args m); eauto using here_valid.
    - rewrite nth_error_map, NP. reflexivity.
    - intros w NA. destruct (exprlist_nth _ _ _ _ _ _ EL _ _ NA) as (a & ty1 & v1 & N1 & N2 & EA & SC).
      simpl in TF. unfold type_of_function in TF. inv TF.
      assert (ty1 = Tpointer pt pa).
      { clear - N2 NP. revert n NP N2. induction (fn_params h) as [ | [y q] l]; intros [ | n] NP N2; simpl in *; try discriminate; [congruence | eauto]. }
      subst ty1. unfold out_var in OV. rewrite N1 in OV. destruct a; try discriminate. destruct a; try discriminate.
      destruct (e!i) eqn:EI; inv OV.
      inv EA; [ | match goal with X: eval_lvalue _ _ _ _ (Eaddrof _ _) _ _ _ |- _ => inv X end].
      match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end; [ | congruence].
      match goal with X: e!x = Some (?l, _) |- _ => assert (l = b) by congruence; subst l end.
      eapply cast_pointer; eauto. }
  eapply EM; eauto.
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
- intros. eapply init_empties; eauto.
- intros. eapply fill_starts; eauto.
- intros. eapply owned_apart; eauto.
Qed.

End INFORMED.
