(** * Pointers that are replaced again and again

  A function in a loop can release what it stored in a field in the round before:

<<
    for (i = 0; i < n; i++) {
      old = b->data;
      t = malloc(8);
      b->data = t;
      free(old);
    }
>>

  [Leaks] follows variables, but not the memory of the caller. So it does not see that [old] is the [t] of the last round. There are two changes here:

  - After [old = b->data], if the field holds the pointer that [t] holds, the program also does [old = t]. That changes nothing.
  - If the field holds the pointer of [t] at the end of each round, but maybe not before the first one, then the first round is written before the loop. So [for (;;) { s1 s2 }]
    becomes [for (;;) { s1 s2 for (;;) { s1 s2 } break; }].

  What is known about the field stays known when the program calls [malloc] or [free], assigns to other variables, or stores something in another field: see [later]. This is only done for fields
  that are read into a variable, and that get a new pointer more than once: see [renewed].

  The theorem [rounded_covers] says that each run of the program is one of the new one, with the same memory and variables. It assumes nothing. *)

From compcert Require Import Coqlib Maps Errors AST Integers Values Memory Globalenvs Events.
From compcert Require Import Smallstep Linking Ctypes Cop Clight.
From Verown Require Import Loose Plain Numbers Conditions.
From Verown Require Import ClightMonitor Checker Provenance Frames Escape Runs Promises Reach Leaks Failures Failed.
From Verown Require Fields.
From Verown Require Import Echoes.
Import Plain Promises Loose Failures Echoes.
Local Open Scope list_scope.

(** ** The new statements *)

Section ROUNDS.

Variables (ce: composite_env) (defs: PTree.t (globdef (Ctypes.fundef function) type)).
Variable own: ident -> bool.     (**r the variables of the function that are in memory *)
Variable W: list expr.           (**r the fields to look at *)

Definition wanted (q: expr) : bool := existsb (fun a => if expr_eq q a then true else false) W.

(** An assignment to [o] does not change [t], or where [q] is. *)

Definition spares (o: option ident) (q: expr) (t: ident) : bool :=
  match o with Some x => negb (Pos.eqb x t) && negb (Conditions.listed x (Conditions.temps_of q)) | None => true end.

(** An assignment to [a] does not change the pointer [q]: they are different parts of a structure. *)

Definition apart (q a: expr) : bool :=
  match path ce q, path ce a with
  | Some (r, d, _), Some (r', d', _) =>
      (if expr_eq r r' then true else false) && simple r
      && match access_mode (typeof a) with By_value _ => true | _ => false end
      && ((d + 8 <=? d') || (d' + sizeof ce (typeof a) <=? d))
  | _, _ => false end.

Definition calm (a: expr) : bool :=
  match a with
  | Evar g (Tfunction _ _ _) => negb (own g) && match defs!g with Some (Gfun (External (EF_malloc | EF_free) _ _ _)) => true | _ => false end
  | _ => false end.

Definition still (F: known) (c: expr -> ident -> bool) : known := match F with Echo q t _ => if c q t then F else Nothing | _ => F end.

(** What is known after [s], if [F] was known before. *)

Fixpoint later (F: known) (s: statement) : known :=
  match s with
  | Sskip => F
  | Sassign a1 a2 => if wanted a1 then stores a1 a2 else still F (fun q _ => apart q a1)
  | Sset x _ => still F (spares (Some x))
  | Scall o a _ => still F (fun q t => calm a && spares o q t)
  | Ssequence s1 s2 => later (later F s1) s2
  | Sifthenelse _ s1 s2 => either (later F s1) (later F s2)
  | Sbreak | Scontinue | Sreturn _ | Sgoto _ => Never
  | _ => Nothing end.

(** What is known where [s] goes on with [continue]. *)

Fixpoint skips (F: known) (s: statement) : known :=
  match s with
  | Scontinue => F
  | Ssequence s1 s2 => either (skips F s1) (skips (later F s1) s2)
  | Sifthenelse _ s1 s2 => either (skips F s1) (skips F s2)
  | Sswitch _ sl => skips_in sl
  | Slabel _ s => skips Nothing s
  | _ => Never end
with skips_in (sl: labeled_statements) : known :=
  match sl with LSnil => Never | LScons _ s sl => either (skips Nothing s) (skips_in sl) end.

(** In a round of a loop: between the two parts, and at the end. *)

Definition middle (F: known) (s1: statement) : known := either (later F s1) (skips F s1).
Definition around (F: known) (s1 s2: statement) : known := later (middle F s1) s2.

Definition lessb (G F: known) : bool := match F with Never => true | _ => if known_eq G F then true else false end.

(** Whether [G] is known before each round but the first one. *)

Definition lasting (G: known) (s1 s2: statement) : bool :=
  match G with Echo q _ _ => match savers q s1 with nil => false | _ => wanted q && lessb G (around G s1 s2) end | _ => false end.

Definition told_too (F: known) (x: ident) (a: expr) : statement :=
  match F with
  | Echo q t ty => if (if expr_eq a q then true else false) && wanted q && spares (Some x) q t then Ssequence (Sset x a) (Sset x (Etempvar t ty)) else Sset x a
  | _ => Sset x a end.

Fixpoint round (F: known) (s: statement) {struct s} : statement :=
  match s with
  | Sset x a => told_too F x a
  | Ssequence s1 s2 => Ssequence (round F s1) (round (later F s1) s2)
  | Sifthenelse a s1 s2 => Sifthenelse a (round F s1) (round F s2)
  | Sloop s1 s2 =>
      let G := around F s1 s2 in
      if lasting G s1 s2
      then Sloop (round F s1) (Ssequence (round (middle F s1) s2) (Ssequence (Sloop (round G s1) (round (middle G s1) s2)) Sbreak))
      else Sloop (round Nothing s1) (round Nothing s2)
  | Sswitch a sl => Sswitch a (round_cases sl)
  | Slabel l s => Slabel l (round Nothing s)
  | _ => s end
with round_cases (sl: labeled_statements) {struct sl} : labeled_statements :=
  match sl with LSnil => LSnil | LScons c s sl => LScons c (round Nothing s) (round_cases sl) end.

End ROUNDS.

(** The fields that [s] stores a variable in. In a loop, that counts twice. *)

Fixpoint stored (s: statement) : list expr :=
  match s with
  | Sassign a1 a2 => match stores a1 a2 with Echo q _ _ => q :: nil | _ => nil end
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 => stored s1 ++ stored s2
  | Sloop s1 s2 => let l := stored s1 ++ stored s2 in l ++ l
  | Sswitch _ sl => stored_in sl
  | Slabel _ s => stored s
  | _ => nil end
with stored_in (sl: labeled_statements) : list expr :=
  match sl with LSnil => nil | LScons _ s sl => stored s ++ stored_in sl end.

Fixpoint twice (l: list expr) : list expr :=
  match l with nil => nil | a :: l => if existsb (fun b => if expr_eq a b then true else false) l then a :: twice l else twice l end.

Definition renewed (s: statement) : list expr := nodup expr_eq (filter (fun q => match savers q s with nil => false | _ => true end) (nodup expr_eq (twice (stored s)))).

Section PROGRAM.

Variables (ce: composite_env) (defs: PTree.t (globdef (Ctypes.fundef function) type)).

Definition round_function (f: function) : function :=
  {| fn_return := fn_return f; fn_callconv := fn_callconv f; fn_params := fn_params f; fn_vars := fn_vars f; fn_temps := fn_temps f;
     fn_body := round ce defs (declared f) (renewed (fn_body f)) Nothing (fn_body f) |}.

Definition round_fundef (fd: fundef) : fundef := match fd with Internal f => Internal (round_function f) | _ => fd end.

End PROGRAM.

Definition rounded (p: program) : program :=
  let defs := prog_defmap p in
  {| prog_defs := map (transform_program_globdef (round_fundef (prog_comp_env p) defs)) (prog_defs p);
     prog_public := prog_public p; prog_main := prog_main p; prog_types := prog_types p;
     prog_comp_env := prog_comp_env p; prog_comp_env_eq := prog_comp_env_eq p |}.

(** ** Each run *)

Section ROUNDED.

Variable p: program.

Local Notation ge := (globalenv p).
Local Notation tge := (globalenv (rounded p)).
Local Notation ce := (prog_comp_env p).
Local Notation defs := (prog_defmap p).
Local Notation fdef := (round_fundef ce defs).
Local Notation new := (round_function ce defs).

Lemma progmatch: match_program (fun _ f tf => tf = fdef f) eq (program_of_program p) (program_of_program (rounded p)).
Proof. exact (match_transform_program fdef (program_of_program p)). Qed.

Lemma same_symbols: forall x, Genv.find_symbol tge x = Genv.find_symbol ge x.
Proof. exact (Genv.find_symbol_transf progmatch). Qed.

Definition same_eval := keep_eval ge tge eq_refl same_symbols.
Definition same_evals := keep_evals ge tge eq_refl same_symbols.
Definition same_alloc := keep_alloc ge tge eq_refl.
Definition same_assign := keep_assign ge tge eq_refl.

Lemma same_type: forall fd, type_of_fundef (fdef fd) = type_of_fundef fd.
Proof. destruct fd; reflexivity. Qed.

Lemma same_received: forall fd tys vl, received (fdef fd) tys vl = received fd tys vl.
Proof. destruct fd; reflexivity. Qed.

Lemma entry_same: forall f vargs m e le m1, function_entry2 ge f vargs m e le m1 -> function_entry2 tge (new f) vargs m e le m1.
Proof. intros * E. inv E. constructor; auto using same_alloc. Qed.

Lemma reads_to: forall e le m a a', reads ge e le m a a' -> reads tge e le m a a'.
Proof.
  induction 1; try (econstructor; eauto; fail).
- eapply reads_answer; eauto; apply same_eval; auto.
- eapply reads_pointer; eauto; apply same_eval; auto.
Qed.

Lemma reads_list_to: forall e le m al al', list_forall2 (reads ge e le m) al al' -> list_forall2 (reads tge e le m) al al'.
Proof. induction 1; constructor; auto using reads_to. Qed.

Lemma reads_in_to: forall e le m s s1, reads_in ge e le m s s1 -> reads_in tge e le m s s1.
Proof. induction 1; constructor; auto using reads_to, reads_list_to. Qed.

(** *** What is known is true *)

Definition holds (F: known) (e: env) (le: temp_env) (m: mem) : Prop :=
  match F with
  | Never => False
  | Nothing => True
  | Echo q t ty => is_pointer ty = true /\ simple q = true /\ access_mode (typeof q) = By_value Mptr /\ exists v b o m1, le!t = Some v /\ a_word v
      /\ eval_lvalue ge e le m1 q b o Full /\ Plt b (Mem.nextblock m) /\ forall w, Mem.load Mptr m b (Ptrofs.unsigned o) = Some w -> w = v
  end.

Lemma simple_lvalue: forall e le m q v, simple q = true -> eval_expr ge e le m q v -> exists b o bf, eval_lvalue ge e le m q b o bf /\ deref_loc (typeof q) m b o bf v.
Proof. intros * SI EV. inv EV; try discriminate SI; eauto. Qed.

(** So a variable that gets the pointer in [q] has what [t] has. *)

Lemma holds_value: forall q t ty e le m w, holds (Echo q t ty) e le m -> eval_expr ge e le m q w -> le!t = Some w.
Proof.
  intros * (_ & SI & AM & v & b & o & m1 & T & _ & LV & _ & L) EV. destruct (simple_lvalue _ _ _ _ _ SI EV) as (b1 & o1 & bf & LV1 & DL).
  destruct (simple_one _ _ _ _ _ _ SI _ _ _ _ _ _ LV LV1) as (-> & -> & <-).
  inv DL; try congruence. rewrite AM in *. match goal with X: By_value _ = By_value _ |- _ => inv X end.
  match goal with X: Mem.loadv _ _ _ = _ |- _ => apply loadv_load in X; apply L in X end. congruence.
Qed.

Lemma stores_hold: forall e le m a1 a2 loc ofs bf v2 v m', eval_lvalue ge e le m a1 loc ofs bf -> eval_expr ge e le m a2 v2 ->
  sem_cast v2 (typeof a2) (typeof a1) m = Some v -> assign_loc ge (typeof a1) m loc ofs bf v m' -> holds (stores a1 a2) e le m'.
Proof.
  intros * LV EV SC AL. unfold stores. destruct (_ && _) eqn:C; [ | exact Logic.I]. apply andb_true_iff in C. destruct C as [SI PT].
  destruct (kept a2) as [[t ty] | ] eqn:K; [ | exact Logic.I]. destruct (kept_value p _ _ _ _ _ _ _ K EV) as (P1 & P2 & T).
  destruct (pointer_cast _ _ _ _ _ P2 PT SC) as [-> X]. destruct (typeof a1) eqn:TA; try discriminate PT.
  inv AL; try discriminate; [ | match goal with X: store_bitfield _ _ _ _ _ _ _ _ _ _ |- _ => inv X end].
  repeat match goal with X: access_mode _ = _ |- _ => inv X end.
  match goal with X: Mem.storev _ _ _ _ = _ |- _ => apply storev_store in X; rename X into ST end.
  split; [exact P1 | split; [exact SI | split; [rewrite TA; reflexivity | ]]]. exists v2, loc, ofs, m. split; [exact T | split; [exact X | split; [exact LV | split]]].
- rewrite (Mem.nextblock_store _ _ _ _ _ _ ST). apply Mem.store_valid_access_3 in ST. eapply Mem.valid_access_valid_block. eapply Mem.valid_access_implies; [exact ST | constructor].
- intros w LD. rewrite (Mem.load_store_same _ _ _ _ _ _ ST) in LD. inv LD. destruct v2; try contradiction; reflexivity.
Qed.

Lemma holds_set: forall q t ty e le m x v, holds (Echo q t ty) e le m -> spares (Some x) q t = true -> holds (Echo q t ty) e (PTree.set x v le) m.
Proof.
  intros * (P1 & SI & AM & v0 & b & o & m1 & T & A & LV & N & L) SP. simpl in SP. apply andb_true_iff in SP. destruct SP as [NT NQ].
  apply negb_true_iff in NT, NQ. apply Pos.eqb_neq in NT.
  split; [exact P1 | split; [exact SI | split; [exact AM | ]]]. exists v0, b, o, m1. split; [rewrite PTree.gso; auto | ]. split; [exact A | split; [ | split; [exact N | exact L]]].
  eapply (proj2 (eval_agree ge e m1 le _)); [exact LV | ]. intros y I. apply PTree.gso. eapply listed_not; eauto.
Qed.

Lemma holds_opt: forall q t ty e le m o v, holds (Echo q t ty) e le m -> spares o q t = true -> holds (Echo q t ty) e (set_opttemp o v le) m.
Proof. intros * H SP. destruct o; [ | exact H]. eapply holds_set; eauto. Qed.

Lemma holds_kept: forall F e le m m', holds F e le m -> Fields.kept (fun b => Plt b (Mem.nextblock m)) m m' -> Ple (Mem.nextblock m) (Mem.nextblock m') -> holds F e le m'.
Proof.
  intros * H K N. destruct F; auto. destruct H as (P1 & SI & AM & v0 & b & o & m1 & T & A & LV & V & L).
  split; [exact P1 | split; [exact SI | split; [exact AM | ]]]. exists v0, b, o, m1. split; [exact T | split; [exact A | split; [exact LV | split; [eapply Plt_Ple_trans; eauto | ]]]]. intros w LD. apply L. eapply K; eauto.
Qed.

Lemma less_known: forall F G e le m, less G F -> holds F e le m -> holds G e le m.
Proof. intros * [-> | [-> | ->]] H; auto; [contradiction | exact Logic.I]. Qed.

(** Another field *)

Lemma path_at: forall e le m a b o bf, eval_lvalue ge e le m a b o bf -> forall r d ex, path ce a = Some (r, d, ex) ->
  bf = Full /\ exists o0, eval_lvalue ge e le m r b o0 Full /\ o = Ptrofs.add o0 (Ptrofs.repr d).
Proof.
  intros e le m. induction a; intros l o bf LV r d ex P; try discriminate P; simpl in P.
- destruct (root_ok _ _); inv P. assert (bf = Full) by (inv LV; auto). subst. split; auto. exists o. split; auto. change (Ptrofs.repr 0) with Ptrofs.zero. rewrite Ptrofs.add_zero. auto.
- destruct (root_ok _ _); inv P. assert (bf = Full) by (inv LV; auto). subst. split; auto. exists o. split; auto. change (Ptrofs.repr 0) with Ptrofs.zero. rewrite Ptrofs.add_zero. auto.
- destruct (path ce a) as [[[r0 d0] ex0] | ] eqn:PA; [ | discriminate].
  assert (LA: forall o1, eval_expr ge e le m a (Vptr l o1) -> access_mode (typeof a) = By_copy -> exists o0, eval_lvalue ge e le m r0 l o0 Full /\ o1 = Ptrofs.add o0 (Ptrofs.repr d0)).
  { intros o1 EV AM. destruct (path_value ge e le m a l o1 (or_introl AM) EV _ _ _ PA) as (bf0 & LX). destruct (IHa _ _ _ LX _ _ _ eq_refl) as (_ & Z). exact Z. }
  assert (AD: forall o0 x y, Ptrofs.add (Ptrofs.add o0 (Ptrofs.repr x)) (Ptrofs.repr y) = Ptrofs.add o0 (Ptrofs.repr (x + y))).
  { intros. rewrite Ptrofs.add_assoc. f_equal. apply Ptrofs.eqm_samerepr. apply Ptrofs.eqm_add; apply Ptrofs.eqm_sym, Ptrofs.eqm_unsigned_repr. }
  inv LV; match goal with X: typeof a = _ |- _ => rename X into TA end; rewrite TA in P; change (genv_cenv ge) with ce in *;
  match goal with X: ce!_ = Some _ |- _ => rewrite X in P end;
  match goal with X: eval_expr _ _ _ _ a _ |- _ => destruct (LA _ X) as (o0 & L0 & ->); [rewrite TA; reflexivity | ] end.
  + match goal with X: field_offset _ _ _ = _ |- _ => rewrite X in P end. destruct bf; [ | discriminate P].
    destruct (field_type _ _); [ | discriminate P]. destruct (_ && _); inv P. split; auto. exists o0. split; auto.
  + match goal with X: union_field_offset _ _ _ = _ |- _ => rewrite X in P end. destruct bf; [ | discriminate P].
    destruct (_ && _); inv P. split; auto. exists o0. split; auto.
Qed.

Lemma offsets_apart: forall o d d' n s, 0 <= d -> 0 <= d' -> d + 8 <= s -> d' + n <= s -> 0 <= n -> s <= Ptrofs.max_unsigned -> d + 8 <= d' \/ d' + n <= d ->
  Ptrofs.unsigned (Ptrofs.add o (Ptrofs.repr d)) + 8 <= Ptrofs.unsigned (Ptrofs.add o (Ptrofs.repr d')) \/ Ptrofs.unsigned (Ptrofs.add o (Ptrofs.repr d')) + n <= Ptrofs.unsigned (Ptrofs.add o (Ptrofs.repr d)).
Proof.
  intros * A B C D N M E. pose proof (Ptrofs.unsigned_range o) as R. unfold Ptrofs.max_unsigned in M.
  rewrite !Ptrofs.add_unsigned, (Ptrofs.unsigned_repr d), (Ptrofs.unsigned_repr d') by (unfold Ptrofs.max_unsigned; lia). rewrite !Ptrofs.unsigned_repr_eq.
  set (u := Ptrofs.unsigned o) in *. set (z := Ptrofs.modulus) in *.
  assert (Z: forall x, 0 <= x < z -> (u + x) mod z = u + x \/ (u + x) mod z = u + x - z).
  { intros x X. destruct (zlt (u + x) z); [left; apply Z.mod_small; lia | right]. symmetry. apply (Z.mod_unique_pos _ _ 1); lia. }
  assert (Z': forall x, 0 <= (u + x) mod z < z) by (intros; apply Z.mod_pos_bound; lia).
  pose proof (Z' d). pose proof (Z' d'). destruct (Z d ltac:(lia)) as [X1 | X1]; destruct (Z d' ltac:(lia)) as [X2 | X2]; rewrite X1, X2 in *; lia.
Qed.

Lemma holds_apart: forall q t ty e le m a1 loc ofs bf v m', holds (Echo q t ty) e le m -> apart ce q a1 = true -> eval_lvalue ge e le m a1 loc ofs bf ->
  assign_loc ge (typeof a1) m loc ofs bf v m' -> holds (Echo q t ty) e le m'.
Proof.
  intros * (P1 & SI & AM & v0 & b & o & m1 & T & A & LV & V & L) AP LV1 AL. unfold apart in AP.
  destruct (path ce q) as [[[r d] x] | ] eqn:PQ; [ | discriminate]. destruct (path ce a1) as [[[r' d'] x'] | ] eqn:PA; [ | discriminate].
  rewrite !andb_true_iff, orb_true_iff, !Z.leb_le in AP. destruct AP as [[[RR SR] BV] D]. destruct (expr_eq r r'); [subst r' | discriminate RR].
  destruct (access_mode (typeof a1)) as [ch | | | ] eqn:AM1; try discriminate BV.
  destruct (path_at _ _ _ _ _ _ _ LV _ _ _ PQ) as (_ & o1 & L1 & ->). destruct (path_at _ _ _ _ _ _ _ LV1 _ _ _ PA) as (-> & o2 & L2 & ->).
  destruct (simple_one _ _ _ _ _ _ SR _ _ _ _ _ _ L1 L2) as (<- & <- & _).
  inv AL; try congruence. match goal with X: access_mode _ = By_value _ |- _ => rewrite AM1 in X; inv X end.
  match goal with X: Mem.storev _ _ _ _ = _ |- _ => apply storev_store in X; rename X into ST end.
  split; [exact P1 | split; [exact SI | split; [exact AM | ]]]. eexists v0, b, _, m1. split; [exact T | split; [exact A | split; [exact LV | split]]].
- rewrite (Mem.nextblock_store _ _ _ _ _ _ ST). exact V.
- intros w LD. apply L. rewrite <- LD. symmetry. eapply Mem.load_store_other; [exact ST | right].
  destruct (path_range _ _ _ _ _ PQ) as [Q1 Q2]. destruct (path_range _ _ _ _ _ PA) as [A1 A2].
  assert (SZ: forall ty c, access_mode ty = By_value c -> sizeof ce ty = size_chunk c) 
    by (intros ty0 c X; destruct ty0; simpl in X; try discriminate X; repeat match type of X with match ?z with _ => _ end = _ => destruct z end; inv X; reflexivity).
  rewrite (SZ _ _ AM) in Q2. rewrite (SZ _ _ AM1) in A2, D.
  change (size_chunk Mptr) with 8 in *. assert (RO: root_ok ce r = true) by (destruct (path_root _ _ _ _ _ PQ) as [[X _] | [X _]]; exact X). apply Z.leb_le in RO.
  pose proof (offsets_apart o1 d d' (size_chunk chunk) (sizeof ce (typeof r))) as Z. pose proof (size_chunk_pos chunk). lia.
Qed.

(** *** Statements *)

Local Notation R f := (round ce defs (declared f) (renewed (fn_body f))).
Local Notation Rs f := (round_cases ce defs (declared f) (renewed (fn_body f))).
Local Notation lat f := (later ce defs (declared f) (renewed (fn_body f))).
Local Notation skp f := (skips ce defs (declared f) (renewed (fn_body f))).
Local Notation skps f := (skips_in ce defs (declared f) (renewed (fn_body f))).
Local Notation mid f := (middle ce defs (declared f) (renewed (fn_body f))).

(** [code f F s s' G X]: in [f], [s'] is written for [s] where [F] is known. [G] is known after it, and [X] where it goes on with [continue]. *)

Inductive code (f: function) : known -> statement -> statement -> known -> known -> Prop :=
  | code_round: forall F s, code f F s (R f F s) (lat f F s) (skp f F s)
  | code_case: forall c s sl, code f Nothing (Ssequence s (seq_of_labeled_statement sl)) (Ssequence (R f Nothing s) (seq_of_labeled_statement (Rs f sl))) Nothing (skps f (LScons c s sl)).

(** [G] is known before each round, and [M] between its two parts. *)

Definition turns (f: function) (G M: known) (s1 s2: statement) : Prop := less M (lat f G s1) /\ less M (skp f G s1) /\ less G (lat f M s2).

Lemma lessb_less: forall G F, lessb G F = true -> less G F.
Proof. unfold lessb, less. intros G [ | | q t ty] L; auto; destruct (known_eq _ _); auto; discriminate. Qed.

Lemma lasting_turns: forall f G s1 s2, lasting ce defs (declared f) (renewed (fn_body f)) G s1 s2 = true -> turns f G (mid f G s1) s1 s2.
Proof.
  intros * L. unfold lasting in L. destruct G; try discriminate. destruct (savers _ _); [discriminate | ]. apply andb_true_iff in L. destruct L as [_ L].
  unfold turns, middle. destruct (less_either (lat f (Echo q t ty) s1) (skp f (Echo q t ty) s1)). split; [auto | split; [auto | ]]. apply lessb_less. exact L.
Qed.

Lemma nothing_turns: forall f s1 s2, turns f Nothing Nothing s1 s2.
Proof. intros. unfold turns, less. auto. Qed.

Lemma less_nothing: forall F, less Nothing F. Proof. unfold less; auto. Qed.
Lemma less_never: forall F, less F Never. Proof. unfold less; auto. Qed.
Hint Resolve less_nothing less_never less_same : core.

Lemma codes_seq: forall f sl, code f Nothing (seq_of_labeled_statement sl) (seq_of_labeled_statement (Rs f sl)) Nothing (skps f sl).
Proof. destruct sl; [exact (code_round f Nothing Sskip) | apply code_case]. Qed.

Lemma cases_select: forall f n sl, select_switch n (Rs f sl) = Rs f (select_switch n sl).
Proof.
  intros.
  assert (D: forall sl, select_switch_default (Rs f sl) = Rs f (select_switch_default sl)).
  { induction sl0 as [ | [c | ] s sl0 IH]; simpl; auto. }
  assert (Q: forall sl, select_switch_case n (Rs f sl) = option_map (Rs f) (select_switch_case n sl)).
  { induction sl0 as [ | [c | ] s sl0 IH]; simpl; auto. destruct (zeq c n); auto. }
  unfold select_switch. rewrite Q, D. destruct (select_switch_case n sl); reflexivity.
Qed.

Lemma skips_select: forall f n sl, less (skps f sl) (skps f (select_switch n sl)).
Proof.
  intros.
  assert (S: forall c s sl, less (skps f (LScons c s sl)) (skps f sl)) by (intros; cbn [skips_in]; apply less_either).
  assert (D: forall sl, less (skps f sl) (skps f (select_switch_default sl))).
  { induction sl0 as [ | [c | ] s sl0 IH]; [simpl; auto | | simpl; auto]. cbn [select_switch_default]. eapply less_trans; [apply S | exact IH]. }
  assert (Q: forall sl sl', select_switch_case n sl = Some sl' -> less (skps f sl) (skps f sl')).
  { induction sl0 as [ | [c | ] s sl0 IH]; intros sl' E; cbn [select_switch_case] in E; try discriminate.
    - destruct (zeq c n); [inv E; auto | ]. eapply less_trans; [apply S | auto].
    - eapply less_trans; [apply S | auto]. }
  unfold select_switch. destruct (select_switch_case n sl) eqn:E; auto.
Qed.

(** Where the new program goes on after a loop. In the new loop that comes after the first round, there is still the [break] of the outer one. *)

Inductive out (k: cont) : cont -> Prop :=
  | out_here: out k k
  | out_loop: forall x y, out k (Kseq Sbreak (Kloop2 x y k)).

Lemma out_steps: forall k kk f e le m, out k kk -> star loose_step tge (State f Sskip kk e le m) E0 (State f Sskip k e le m).
Proof.
  intros * O. inv O; [apply star_refl | ]. eapply star_left; [apply step2_loose; constructor | | reflexivity]. apply star_one, step2_loose. constructor.
Qed.

Lemma out_call: forall k kk, out k kk -> call_cont kk = call_cont k.
Proof. intros * O. inv O; reflexivity. Qed.

(** [after f F C k k']: [k'] is written for [k]. [F] is known where that goes on, or [C] if the program does [continue]. *)

Inductive after : function -> known -> known -> cont -> cont -> Prop :=
  | after_stop: forall f F C, after f F C Kstop Kstop
  | after_call: forall f F C D o g e le k k', Reach.names g e -> after g Nothing D k k' -> after f F C (Kcall o g e le k) (Kcall o (new g) e le k')
  | after_seq: forall f F C D G H X s k s' k', less G F -> code f G s s' H X -> less D C -> less D X -> after f H D k k' -> after f F C (Kseq s k) (Kseq s' k')
  | after_loop1: forall f F C D G M s1 s2 k k' kk, turns f G M s1 s2 -> less M F -> less M C -> after f Nothing D k k' -> out k' kk ->
      after f F C (Kloop1 s1 s2 k) (Kloop1 (R f G s1) (R f M s2) kk)
  | after_loop2: forall f F C D G M s1 s2 k k' kk, turns f G M s1 s2 -> less G F -> after f Nothing D k k' -> out k' kk ->
      after f F C (Kloop2 s1 s2 k) (Kloop2 (R f G s1) (R f M s2) kk)
  | after_first1: forall f F C D G M M1 s1 s2 x k k', turns f G M s1 s2 -> less M1 F -> less M1 C -> less G (lat f M1 s2) -> after f Nothing D k k' ->
      after f F C (Kloop1 s1 s2 k) (Kloop1 x (Ssequence (R f M1 s2) (Ssequence (Sloop (R f G s1) (R f M s2)) Sbreak)) k')
  | after_first2: forall f F C D G M s1 s2 x y k k', turns f G M s1 s2 -> less G F -> after f Nothing D k k' ->
      after f F C (Kloop2 s1 s2 k) (Kseq (Ssequence (Sloop (R f G s1) (R f M s2)) Sbreak) (Kloop2 x y k'))
  | after_switch: forall f F C D k k', less D C -> after f Nothing D k k' -> after f F C (Kswitch k) (Kswitch k').

Lemma after_more: forall f F C F' C' k k', after f F C k k' -> less F F' -> less C C' -> after f F' C' k k'.
Proof.
  intros * A L1 L2. inv A; [apply after_stop | eapply after_call | eapply after_seq | eapply after_loop1 | eapply after_loop2 | eapply after_first1 | eapply after_first2 | eapply after_switch];
  try match goal with |- less _ _ => idtac | _ => eassumption end;
  first [assumption | eapply less_trans; [ | first [exact L1 | exact L2]]; assumption].
Qed.

Lemma calls_after: forall f F C k k', after f F C k k' -> forall g F' C', after g F' C' (call_cont k) (call_cont k').
Proof. induction 1; intros; simpl; try match goal with X: out _ _ |- _ => rewrite (out_call _ _ X) end; auto; [apply after_stop | eapply after_call; eassumption]. Qed.

Lemma no_label: forall f l s F k k', find_label l s k = None -> find_label l (R f F s) k' = None
with no_label_in: forall f l sl k k', find_label_ls l sl k = None -> find_label_ls l (Rs f sl) k' = None.
Proof.
- intros f l. induction s; intros F k k' N; cbn [round find_label] in *; auto.
  + unfold told_too. destruct F; auto. destruct (_ && _); auto.
  + destruct (find_label l s1 _) eqn:N1; [discriminate | ]. rewrite (IHs1 _ _ _ N1). eauto.
  + destruct (find_label l s1 _) eqn:N1; [discriminate | ]. rewrite (IHs1 _ _ _ N1). eauto.
  + destruct (find_label l s1 _) eqn:N1; [discriminate | ]. destruct (lasting _ _ _ _ _ _ _); cbn [find_label]; rewrite !(IHs1 _ _ _ N1), ?(IHs2 _ _ _ N); reflexivity.
  + eapply no_label_in; eauto.
  + destruct (ident_eq _ _); [discriminate | eauto].
- intros f l. induction sl; intros k k' N; cbn [round_cases find_label_ls] in *; auto.
  destruct (find_label l s _) eqn:N1; [discriminate | ]. rewrite (no_label f l s Nothing _ _ N1). eauto.
Qed.

Definition found (f: function) (x y: option (statement * cont)) : Prop :=
  match x with
  | Some (s1, k1) => exists k1' D, y = Some (R f Nothing s1, k1') /\ after f (lat f Nothing s1) D k1 k1' /\ less D (skp f Nothing s1)
  | None => y = None end.

Lemma found_seq: forall f x x' y y', found f x y -> found f x' y' -> found f (match x with Some z => Some z | None => x' end) (match y with Some z => Some z | None => y' end).
Proof. intros * A B. destruct x as [[] | ]; simpl in A. - destruct A as (k & D & -> & Z). simpl. eauto. - subst y. exact B. Qed.

Lemma round_label: forall f l s F D k k', after f (lat f F s) D k k' -> less D (skp f F s) -> found f (find_label l s k) (find_label l (R f F s) k')
with cases_label: forall f l sl D k k', after f Nothing D k k' -> less D (skps f sl) -> found f (find_label_ls l sl k) (find_label_ls l (Rs f sl) k').
Proof.
- intros f l. induction s; intros F D k k' A L; cbn [round later skips find_label] in *; try reflexivity.
  + unfold told_too. destruct F; try reflexivity. destruct (_ && _); reflexivity.
  + destruct (less_either (skp f F s1) (skp f (lat f F s1) s2)). apply found_seq; [eapply IHs1 with (D := D) | eapply IHs2 with (D := D)]; [ | eapply less_trans; eassumption | exact A | eapply less_trans; eassumption].
    eapply after_seq; [apply less_same | apply code_round | apply less_same | eapply less_trans; eassumption | exact A].
  + destruct (less_either (skp f F s1) (skp f F s2)). destruct (less_either (lat f F s1) (lat f F s2)).
    apply found_seq; [eapply IHs1 with (D := D) | eapply IHs2 with (D := D)]; first [eapply less_trans; eassumption | eapply after_more; [exact A | assumption | apply less_same]].
  + destruct (lasting _ _ _ _ _ _ _) eqn:LA; cbn [find_label].
    * apply lasting_turns in LA. destruct (less_either (lat f F s1) (skp f F s1)) as [E1 E2]. fold (mid f F s1) in E1, E2.
      set (X := find_label l s2 (Kloop2 s1 s2 k)).
      assert (Y: found f X (find_label l (R f (mid f F s1) s2) (Kseq (Ssequence (Sloop (R f (around ce defs (declared f) (renewed (fn_body f)) F s1 s2) s1)
         (R f (mid f (around ce defs (declared f) (renewed (fn_body f)) F s1 s2) s1) s2)) Sbreak) (Kloop2 (R f F s1) (Ssequence (R f (mid f F s1) s2) (Ssequence (Sloop (R f (around ce defs (declared f) (renewed (fn_body f)) F s1 s2) s1)
         (R f (mid f (around ce defs (declared f) (renewed (fn_body f)) F s1 s2) s1) s2)) Sbreak)) k')))).
      { eapply IHs2 with (D := Nothing); [ | auto]. eapply after_first2; [exact LA | apply less_same | exact A]. }
      assert (Z: found f (find_label l s1 (Kloop1 s1 s2 k)) (find_label l (R f F s1) (Kloop1 (R f F s1) (Ssequence (R f (mid f F s1) s2) (Ssequence (Sloop (R f (around ce defs (declared f) (renewed (fn_body f)) F s1 s2) s1)
         (R f (mid f (around ce defs (declared f) (renewed (fn_body f)) F s1 s2) s1) s2)) Sbreak)) k'))).
      { eapply IHs1 with (D := mid f F s1); [ | exact E2]. eapply after_first1; [exact LA | exact E1 | apply less_same | apply less_same | exact A]. }
      destruct (find_label l s1 (Kloop1 s1 s2 k)) as [[] | ] eqn:E.
      { destruct Z as (kx & Dx & -> & Z). simpl. eauto. }
      simpl in Z. rewrite Z. fold X. destruct X as [[] | ] eqn:EX.
      { destruct Y as (kx & Dx & -> & Y). simpl. eauto. }
      simpl in Y |- *. rewrite Y, !(no_label _ _ _ _ _ _ E), !(no_label _ _ _ _ _ _ EX). reflexivity.
    * apply found_seq; [eapply IHs1 with (D := Nothing) | eapply IHs2 with (D := Nothing)]; auto; econstructor; eauto using nothing_turns, out_here.
  + eapply cases_label; [ | exact L]. eapply after_switch; [apply less_same | exact A].
  + assert (A': after f (lat f Nothing s) D k k') by (eapply after_more; [exact A | apply less_nothing | apply less_same]).
    destruct (ident_eq l l0); [ | eapply IHs; eassumption].
    simpl. exists k', D. split; [reflexivity | split; [exact A' | exact L]].
- intros f l. induction sl; intros D k k' A L; cbn [round_cases skips_in find_label_ls] in *; [reflexivity | ].
  destruct (less_either (skp f Nothing s) (skps f sl)). apply found_seq; [ | eapply IHsl; [exact A | eapply less_trans; eassumption]].
  eapply round_label with (D := D); [ | eapply less_trans; eassumption]. eapply after_seq; [apply less_nothing | apply codes_seq | apply less_same | eapply less_trans; eassumption | exact A].
Qed.

(** *** Related states *)

Definition spared (fd: fundef) : Prop := match fd with External (EF_malloc | EF_free) _ _ _ => True | _ => False end.

Definition spares_in (G: known) (o: option ident) : Prop := match G with Echo q t _ => spares o q t = true | _ => True end.

Inductive related : state -> state -> Prop :=
  | rel_at: forall f s s0 k k' e le m F G X D, Reach.names f e -> holds F e le m -> code f F s s0 G X -> less D X -> after f G D k k' ->
      related (State f s k e le m) (State (new f) s0 k' e le m)
  | rel_loop: forall f s1 s2 k k' kk e le m G M D, Reach.names f e -> holds G e le m -> turns f G M s1 s2 -> after f Nothing D k k' -> out k' kk ->
      related (State f (Sloop s1 s2) k e le m) (State (new f) (Sloop (R f G s1) (R f M s2)) kk e le m)
  | rel_call: forall fd args k k' m, (forall f F C, after f F C k k') -> related (Callstate fd args k m) (Callstate (fdef fd) args k' m)
  | rel_return: forall v k k' m, (forall f F C, after f F C k k') -> related (Returnstate v k m) (Returnstate v k' m)
  | rel_spared: forall fd args o f e le k k' m G D, Reach.names f e -> holds G e le m -> spared fd -> spares_in G o -> after f G D k k' ->
      related (Callstate fd args (Kcall o f e le k) m) (Callstate (fdef fd) args (Kcall o (new f) e le k') m)
  | rel_back: forall v o f e le k k' m G D, Reach.names f e -> holds G e le m -> spares_in G o -> after f G D k k' ->
      related (Returnstate v (Kcall o f e le k) m) (Returnstate v (Kcall o (new f) e le k') m).

Lemma find_same: forall vf fd, Genv.find_funct ge vf = Some fd -> Genv.find_funct tge vf = Some (fdef fd).
Proof. intros * F. exact (Genv.find_funct_transf progmatch _ F). Qed.

Lemma calm_spared: forall f e le m a a' vf fd, Reach.names f e -> calm defs (declared f) a = true -> reads ge e le m a a' ->
  Clight.eval_expr ge e le m a' vf -> Genv.find_funct ge vf = Some fd -> spared fd.
Proof.
  intros * NM CA R1 EF FF. unfold calm in CA. destruct a as [ | | | | h ty | | | | | | | | | ]; try discriminate CA. destruct ty as [ | | | | | | tys t cc | | ]; try discriminate CA.
  apply andb_true_iff in CA. destruct CA as [OA CA]. apply negb_true_iff in OA.
  assert (a' = Evar h (Tfunction tys t cc)) by (inv R1; reflexivity). subst a'.
  destruct (defs!h) as [[g | ] | ] eqn:DE; try discriminate CA. assert (g = fd).
  { inv EF. match goal with X: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end.
    { exfalso. assert (declared f h = true) by (apply NM; congruence). congruence. }
    match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end; try discriminate.
    match goal with X: Genv.find_symbol _ _ = Some ?l |- _ => pose proof (defined _ _ _ _ DE X) as D1 end. simpl in FF.
    destruct (Ptrofs.eq_dec _ _); [ | discriminate].
    match type of D1 with Genv.find_funct_ptr _ ?l = _ => change (Genv.find_funct_ptr (globalenv p) l = Some fd) in FF end. congruence. }
  subst g. destruct fd as [ | [] ]; try discriminate CA; exact Logic.I.
Qed.

(** *** Steps *)

Lemma at_round: forall f s k k' e le m F D, Reach.names f e -> holds F e le m -> after f (lat f F s) D k k' -> less D (skp f F s) ->
  related (State f s k e le m) (State (new f) (R f F s) k' e le m).
Proof. intros. eapply rel_at; [assumption | eassumption | apply code_round | eassumption | assumption]. Qed.

Lemma at_skip: forall f F D k k' e le m, Reach.names f e -> holds F e le m -> after f F D k k' -> related (State f Sskip k e le m) (State (new f) Sskip k' e le m).
Proof. intros * N H A. eapply (at_round f Sskip k k' e le m F D N H A). apply less_never. Qed.

Lemma still_holds: forall F c e le m, holds (still F c) e le m -> holds F e le m -> still F c = Nothing \/ exists q t ty, F = Echo q t ty /\ c q t = true /\ still F c = F.
Proof. intros * _ H. destruct F; [contradiction | auto | ]. simpl. destruct (c q t) eqn:C; [right; eauto 8 | auto]. Qed.

Lemma still_or: forall F c, F <> Never -> still F c = Nothing \/ exists q t ty, F = Echo q t ty /\ c q t = true /\ still F c = F.
Proof. intros * N. destruct F; [contradiction | auto | ]. simpl. destruct (c q t) eqn:C; [right; eauto 8 | auto]. Qed.

Lemma holds_not: forall F e le m, holds F e le m -> F <> Never.
Proof. intros * H ->. exact H. Qed.

Lemma told_run: forall f F x a k k' D e le m a3 v, Reach.names f e -> holds F e le m -> reads ge e le m a a3 -> Clight.eval_expr ge e le m a3 v ->
  after f (lat f F (Sset x a)) D k k' ->
  exists t' q, star loose_step tge (State (new f) (R f F (Sset x a)) k' e le m) t' q /\ related (State f Sskip k e (PTree.set x v le) m) q.
Proof.
  intros * NM H R1 EV A. pose proof (proj1 (reads_eval _ _ _ _ _ _ R1) _ EV) as EL.
  assert (SET: forall k0, loose_step tge (State (new f) (Sset x a) k0 e le m) E0 (State (new f) Sskip k0 e (PTree.set x v le) m)).
  { intros. eapply loose_state; [apply in_set; apply reads_to; exact R1 | apply full_other; [reflexivity | apply step_set; apply same_eval; exact EV]]. }
  assert (H': holds (lat f F (Sset x a)) e (PTree.set x v le) m).
  { cbn [later]. destruct (still_or F (spares (Some x)) (holds_not _ _ _ _ H)) as [-> | (q & t & ty & -> & C & ->)]; [exact Logic.I | apply holds_set; assumption]. }
  assert (PLAIN: exists t' q, star loose_step tge (State (new f) (Sset x a) k' e le m) t' q /\ related (State f Sskip k e (PTree.set x v le) m) q).
  { do 2 eexists. split; [apply star_one, SET | eapply at_skip; eassumption]. }
  cbn [round]. unfold told_too. destruct F as [ | | q t ty]; auto. destruct (_ && _) eqn:C; auto. rewrite !andb_true_iff in C. destruct C as [[EQ _] SP].
  destruct (expr_eq a q); [subst a | discriminate EQ]. pose proof (holds_value _ _ _ _ _ _ _ H EL) as T.
  assert (NT: t <> x) by (simpl in SP; apply andb_true_iff in SP; destruct SP as [SP _]; apply negb_true_iff, Pos.eqb_neq in SP; auto).
  do 2 eexists. split; [ | eapply at_skip; [exact NM | exact H' | exact A]].
  eapply star_left; [apply step2_loose; constructor | | reflexivity]. eapply star_left; [apply SET | | reflexivity].
  eapply star_left; [apply step2_loose; constructor | | reflexivity]. apply star_one.
  assert (Z: loose_step tge (State (new f) (Sset x (Etempvar t ty)) k' e (PTree.set x v le) m) E0 (State (new f) Sskip k' e (PTree.set x v (PTree.set x v le)) m)).
  { apply step2_loose, step_set. constructor. rewrite PTree.gso; auto. }
  rewrite PTree.set2 in Z. exact Z.
Qed.

Lemma at_step: forall f s s0 k k' e le m t s' F G X D, loose_step ge (State f s k e le m) t s' ->
  Reach.names f e -> holds F e le m -> code f F s s0 G X -> less D X -> after f G D k k' ->
  exists t' q, star loose_step tge (State (new f) s0 k' e le m) t' q /\ related s' q.
Proof.
  intros * H NM HO CO LD AF.
  inversion H as [? ? s1 ? ? ? ? ? ? R FS | | ]; subst.
  inversion FS as [? ? ? ? ? ? ? ? tyargs tyres cconv more vf vl fd CF EF EA FF TF MO | ? ? ? NC ST]; subst.
- apply reads_in_shape in R. destruct R as (a0 & al0 & -> & R1 & R2). inv CO.
  exists E0, (Callstate (fdef fd) (received fd tyargs vl) (Kcall optid (new f) e le k') m). split.
  + apply star_one. eapply loose_state; [apply in_call; [apply reads_to; eauto | apply reads_list_to; eauto] | ].
    rewrite <- (same_received fd). eapply full_call with (vf := vf) (more := more); eauto using find_same; [apply same_eval; auto | apply same_evals; auto | rewrite same_type; auto].
  + cbn [later] in AF. destruct (still_or F (fun q t => calm defs (declared f) a0 && spares optid q t) (holds_not _ _ _ _ HO)) as [E | (q & t & ty & -> & C & E)]; rewrite E in AF.
    * apply rel_call. intros. eapply after_call; [exact NM | exact AF].
    * apply andb_true_iff in C. destruct C as [C1 C2]. eapply rel_spared; [exact NM | exact HO | eapply calm_spared; eauto | exact C2 | exact AF].
- assert (ONE: forall s3 q, reads_in ge e le m s0 s3 -> calling (State (new f) s3 k' e le m) = false -> step2 tge (State (new f) s3 k' e le m) t q -> related s' q ->
    exists t' q, star loose_step tge (State (new f) s0 k' e le m) t' q /\ related s' q).
  { intros s3 q X1 Y Z W. exists t, q. split; auto. apply star_one. eapply loose_state; [apply reads_in_to; exact X1 | apply full_other; assumption]. }
  assert (GO: forall q, step2 tge (State (new f) s0 k' e le m) t q -> related s' q -> exists t' q, star loose_step tge (State (new f) s0 k' e le m) t' q /\ related s' q).
  { intros q X1 Y. exists t, q. split; auto. apply star_one, step2_loose; auto. }
  unfold step2 in ST. inv ST; try discriminate NC;
  apply reads_in_shape in R; cbn beta iota in R.
  + destruct R as (a3 & a4 & -> & R1 & R2). inv CO. eapply ONE; [apply in_assign; eassumption | reflexivity | | ].
    * eapply step_assign; [apply same_eval; eassumption | apply same_eval; eassumption | eassumption | apply same_assign; eassumption].
    * rewrite (reads_type _ _ _ _ _ _ R1), ?(reads_type _ _ _ _ _ _ R2) in *. eapply at_skip; [exact NM | | exact AF].
      match goal with X: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => pose proof (proj2 (reads_eval _ _ _ _ _ _ R1) _ _ _ X) as LV end.
      cbn [later]. destruct (wanted _ a3); [eapply stores_hold; [exact LV | eapply (proj1 (reads_eval _ _ _ _ _ _ R2)); eassumption | eassumption | eassumption] | ].
      destruct (still_or F (fun q _ => apart ce q a3) (holds_not _ _ _ _ HO)) as [-> | (q & t & ty & -> & C & ->)]; [exact Logic.I | eapply holds_apart; eauto].
  + destruct R as (a3 & -> & R1). inv CO. eapply told_run; eassumption.
  + destruct R as (al3 & -> & R1). inv CO. eapply ONE; [apply in_builtin; eassumption | reflexivity | | ].
    * eapply step_builtin; [apply same_evals; eassumption | ]. eapply external_call_symbols_preserved; [exact (Genv.senv_transf progmatch) | eassumption].
    * eapply at_skip; [exact NM | exact (Logic.I: holds Nothing e _ _) | exact AF].
  + subst s. inv CO.
    * cbn [skips] in LD. destruct (less_either (skp f F s2) (skp f (lat f F s2) s3)). eapply GO; [constructor | ]. eapply at_round with (D := D); [exact NM | exact HO | | eapply less_trans; eassumption].
      eapply after_seq; [apply less_same | apply code_round | apply less_same | eapply less_trans; eassumption | exact AF].
    * cbn [skips_in] in LD. destruct (less_either (skp f Nothing s2) (skps f sl)). eapply GO; [constructor | ]. eapply at_round with (D := D); [exact NM | exact HO | | eapply less_trans; eassumption].
      eapply after_seq; [apply less_nothing | apply codes_seq | apply less_same | eapply less_trans; eassumption | exact AF].
  + subst s. inv CO. inv AF. eapply GO; [constructor | ]. eapply rel_at; [exact NM | eapply less_known; [ | first [exact HN | exact HO]]; eassumption | eassumption | | eassumption]; assumption.
  + subst s. inv CO. inv AF. eapply GO; [constructor | ]. eapply (at_round f Scontinue _ _ e le m F D); [exact NM | exact HO | eapply after_more; [eassumption | apply less_never | eassumption] | exact LD].
  + subst s. inv CO. inv AF. eapply GO; [constructor | ]. eapply (at_round f Sbreak _ _ e le m F _); [exact NM | exact HO | eapply after_more; [eassumption | apply less_never | apply less_same] | apply less_never].
  + destruct R as (a3 & -> & R1). inv CO. pose proof (reads_type _ _ _ _ _ _ R1) as T.
    match goal with X: bool_val _ _ _ = Some _ |- _ => pose proof X as BV; rewrite T in BV end. cbn [later skips] in *.
    destruct (less_either (lat f F s2) (lat f F s3)). destruct (less_either (skp f F s2) (skp f F s3)).
    eapply ONE; [apply in_if; eassumption | reflexivity | eapply step_ifthenelse; [apply same_eval; eassumption | eassumption] | ].
    destruct b; (eapply at_round with (D := D); [exact NM | exact HO | eapply after_more; [exact AF | assumption | apply less_same] | eapply less_trans; eassumption]).
  + subst s. inv CO. cbn [round] in GO |- *. destruct (lasting _ _ _ _ _ _ _) eqn:LA.
    * apply lasting_turns in LA. destruct (less_either (lat f F s2) (skp f F s2)) as [E1 E2]. eapply GO; [constructor | ].
      eapply at_round with (D := mid f F s2); [exact NM | exact HO | | exact E2]. eapply after_first1; [exact LA | exact E1 | apply less_same | apply less_same | exact AF].
    * eapply GO; [constructor | ]. eapply at_round with (D := Nothing); [exact NM | exact (Logic.I: holds Nothing e le m) | | apply less_nothing].
      eapply after_loop1; [apply nothing_turns | apply less_nothing | apply less_nothing | exact AF | apply out_here].
  + (* the end of the first part of a round *)
    match goal with X: _ \/ _ |- _ => rename X into OR end.
    assert (s1 = s) by (destruct OR; subst; auto). subst s1.
    assert (s0 = s) by (destruct OR; subst; inv CO; auto). subst s0.
    assert (N: exists N, less N F /\ after f N N (Kloop1 s2 s3 k0) k').
    { assert (Z: forall C, after f G D (Kloop1 s2 s3 k0) k' -> less D C -> G = F \/ C = F /\ G = Never -> exists N, less N F /\ after f N N (Kloop1 s2 s3 k0) k').
      { intros C A L OF. inv A.
        - match goal with X: less ?M G, Y: less ?M D |- _ => exists M; split; [destruct OF as [<- | [<- _]]; [exact X | eapply less_trans; eassumption] | ] end.
          eapply after_loop1; try eassumption; apply less_same.
        - match goal with X: less ?M G, Y: less ?M D |- _ => exists M; split; [destruct OF as [<- | [<- _]]; [exact X | eapply less_trans; eassumption] | ] end.
          eapply after_first1; try eassumption; apply less_same. }
      eapply Z; [exact AF | exact LD | ]. destruct OR; subst s; inv CO; auto. }
    clear AF. destruct N as (N & NF & AF). pose proof (less_known _ _ _ _ _ NF HO) as HN. inv AF.
    * eapply GO; [apply step_skip_or_continue_loop1; auto | ]. eapply at_round with (D := Nothing); [exact NM | eapply less_known; [ | first [exact HN | exact HO]]; eassumption | | apply less_nothing].
      match goal with X: turns _ _ _ _ _ |- _ => pose proof X as TU; destruct X as (T1 & T2 & T3) end. eapply after_loop2; [exact TU | exact T3 | eassumption | assumption].
    * exists (E0 ** E0). eexists. split.
      { eapply star_left; [apply step2_loose, step_skip_or_continue_loop1; auto | | reflexivity]. apply star_one, step2_loose. constructor. }
      eapply at_round with (D := Nothing); [exact NM | eapply less_known; [ | first [exact HN | exact HO]]; eassumption | | apply less_nothing]. eapply after_first2; eassumption.
  + subst s. inv CO. inv AF.
    * match goal with X: out _ _ |- _ => rename X into OU end. exists (E0 ** E0). eexists. split; [eapply star_left; [apply step2_loose, step_break_loop1 | apply out_steps; exact OU | reflexivity] | ].
      eapply at_skip; [exact NM | exact (Logic.I: holds Nothing e le m) | eassumption].
    * eapply GO; [apply step_break_loop1 | ]. eapply at_skip; [exact NM | exact (Logic.I: holds Nothing e le m) | eassumption].
  + subst s. inv CO. inv AF.
    * eapply GO; [apply step_skip_loop2 | ]. eapply rel_loop; [exact NM | eapply less_known; [ | first [exact HN | exact HO]]; eassumption | eassumption | eassumption | assumption].
    * exists (E0 ** E0). eexists. split; [eapply star_left; [apply step2_loose; constructor | apply star_one, step2_loose; constructor | reflexivity] | ].
      eapply rel_loop; [exact NM | eapply less_known; [ | first [exact HN | exact HO]]; eassumption | eassumption | eassumption | apply out_loop].
  + subst s. inv CO. inv AF.
    * match goal with X: out _ _ |- _ => rename X into OU end. exists (E0 ** E0). eexists. split; [eapply star_left; [apply step2_loose, step_break_loop2 | apply out_steps; exact OU | reflexivity] | ].
      eapply at_skip; [exact NM | exact (Logic.I: holds Nothing e le m) | eassumption].
    * exists (E0 ** E0). eexists. split; [eapply star_left; [apply step2_loose, step_break_seq | apply star_one, step2_loose, step_break_loop2 | reflexivity] | ].
      eapply at_skip; [exact NM | exact (Logic.I: holds Nothing e le m) | eassumption].
  + subst s. inv CO. eapply GO; [apply step_return_0; eassumption | ]. apply rel_return. intros. eapply calls_after; eauto.
  + destruct R as (a3 & -> & R1). inv CO. eapply ONE; [apply in_return; eassumption | reflexivity | eapply step_return_1; [apply same_eval; eassumption | eassumption | eassumption] | ].
    apply rel_return. intros. eapply calls_after; eauto.
  + subst s. inv CO.
    assert (C: (forall g F' C', after g F' C' k k') /\ is_call_cont k') by (inv AF; try contradiction; split; try exact Logic.I; intros; [apply after_stop | eapply after_call; eassumption]).
    destruct C. eapply GO; [apply step_skip_call; eassumption | ]. apply rel_return. assumption.
  + destruct R as (a3 & -> & R1). inv CO.
    eapply ONE; [apply in_switch; eassumption | reflexivity | eapply step_switch; [apply same_eval; eassumption | eassumption] | ].
    change (related (State f (seq_of_labeled_statement (select_switch n sl)) (Kswitch k) e le m) (State (new f) (seq_of_labeled_statement (select_switch n (Rs f sl))) (Kswitch k') e le m)).
    rewrite cases_select. eapply rel_at with (D := D); [exact NM | exact (Logic.I: holds Nothing e le m) | apply codes_seq | eapply less_trans; [exact LD | apply skips_select] | eapply after_switch; [apply less_same | exact AF]].
  + match goal with X: _ \/ _ |- _ => rename X into OR end.
    assert (s1 = s) by (destruct OR; subst; auto). subst s1.
    assert (s0 = s) by (destruct OR; subst; inv CO; auto). subst s0. inv AF. eapply GO; [apply step_skip_break_switch; auto | ].
    eapply at_skip; [exact NM | exact (Logic.I: holds Nothing e le m) | eassumption].
  + subst s. inv CO. inv AF. eapply GO; [apply step_continue_switch | ]. eapply (at_round f Scontinue _ _ e le m F D); [exact NM | exact HO | eapply after_more; [eassumption | apply less_nothing | eassumption] | exact LD].
  + subst s. inv CO. eapply GO; [constructor | ]. eapply at_round with (D := D); [exact NM | exact (Logic.I: holds Nothing e le m) | eapply after_more; [exact AF | apply less_nothing | apply less_same] | exact LD].
  + subst s. inv CO.
    match goal with X: find_label ?l (fn_body f) (call_cont k) = _ |- _ =>
      pose proof (round_label f l (fn_body f) Nothing Nothing _ _ (calls_after _ _ _ _ _ AF _ _ _) (less_nothing _)) as Z; rewrite X in Z; destruct Z as (k1' & D1 & Z1 & Z2 & Z3) end.
    eapply GO; [apply step_goto; exact Z1 | eapply at_round; [exact NM | exact (Logic.I: holds Nothing e le m) | exact Z2 | exact Z3]].
Qed.

Lemma spared_does: forall fd args k m t s', loose_step ge (Callstate fd args k m) t s' -> spared fd ->
  exists v m', s' = Returnstate v k m' /\ (forall k', step2 tge (Callstate (fdef fd) args k' m) t (Returnstate v k' m')) /\ Fields.kept (fun b => Plt b (Mem.nextblock m)) m m' /\ Ple (Mem.nextblock m) (Mem.nextblock m').
Proof.
  intros * H SP. inversion H as [ | ? ? ? ? ? ? ST | ]; subst. unfold step2 in ST. inv ST; [contradiction | ]. do 2 eexists. split; [reflexivity | ].
  match goal with X: external_call _ _ _ _ _ _ _ |- _ => rename X into EC end. split.
- intros k'. apply step_external_function; eapply external_call_symbols_preserved; [exact (Genv.senv_transf progmatch) | exact EC].
- destruct ef; try contradiction; simpl in EC.
  + destruct (Fields.malloc_does _ _ _ _ _ _ EC) as (A & B & _). auto.
  + destruct (Fields.free_does _ _ _ _ _ _ EC) as (A & B). split; [eapply Fields.kept_less; [exact A | intros; exact Logic.I] | rewrite B; apply Ple_refl].
Qed.

Lemma step_related: forall s t s', loose_step ge s t s' -> forall q, related s q ->
  exists t' q', star loose_step tge q t' q' /\ related s' q'.
Proof.
  intros * H q R. inv R.
- eapply at_step; eauto.
- inversion H as [? ? s3 ? ? ? ? ? ? Q FS | | ]; subst. inversion FS as [? ? ? ? ? ? ? ? tyargs tyres cconv more vf vl fd CF EF EA FF TF MO | ? ? ? NC ST]; subst.
  { apply reads_in_shape in Q. destruct Q as (a0 & al0 & X & _). discriminate X. }
  unfold step2 in ST. inv ST; apply reads_in_shape in Q; cbn beta iota in Q;
  try (repeat match goal with X: exists _, _ |- _ => destruct X end; repeat match goal with X: _ /\ _ |- _ => destruct X end; congruence);
  try (match goal with X: _ \/ _ |- _ => destruct X; subst; discriminate end).
  inv Q. match goal with X: turns _ _ _ _ _ |- _ => pose proof X as TU; destruct X as (T1 & T2 & T3) end.
  do 2 eexists. split; [apply star_one, step2_loose; constructor | ].
  eapply at_round with (D := M); [eassumption | eassumption | | exact T2]. eapply after_loop1; [exact TU | exact T1 | apply less_same | eassumption | assumption].
- inversion H as [ | ? ? ? ? ? ? ST | ]; subst. unfold step2 in ST. inv ST.
  + do 2 eexists. split; [apply star_one, step2_loose; apply step_internal_function; eapply entry_same; eassumption | ].
    match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => rename X into EN end. inversion EN; subst.
    match goal with X: alloc_variables _ _ _ _ _ _ |- _ => rename X into AL end.
    eapply at_round with (D := Nothing); [exact (Reach.names_alloc p (fun _ => true) _ _ _ _ AL) | exact (Logic.I: holds Nothing e _ _) | | apply less_nothing].
    match goal with X: forall f F C, after f F C k k' |- _ => apply X end.
  + do 2 eexists. split; [apply star_one, step2_loose; apply step_external_function; eapply external_call_symbols_preserved; [exact (Genv.senv_transf progmatch) | eassumption] | ].
    constructor. auto.
- inversion H as [ | | ? ? ? ? ? ST]; subst. unfold step2 in ST. inv ST.
  match goal with X: forall f F C, after f F C _ _ |- _ => pose proof (X f Nothing Nothing) as Y; inv Y end.
  do 2 eexists. split; [apply star_one, step2_loose; constructor | ]. eapply at_skip; [eassumption | exact (Logic.I: holds Nothing e _ _) | eassumption].
- destruct (spared_does _ _ _ _ _ _ H) as (v & m' & -> & ST & K & N); [assumption | ]. do 2 eexists. split; [apply star_one, step2_loose; apply ST | ].
  eapply rel_back; [assumption | eapply holds_kept; eassumption | assumption | eassumption].
- inversion H as [ | | ? ? ? ? ? ST]; subst. unfold step2 in ST. inv ST.
  do 2 eexists. split; [apply star_one, step2_loose; constructor | ]. eapply at_skip; [assumption | | eassumption].
  destruct G; [contradiction | exact Logic.I | apply holds_opt; assumption].
Qed.

Lemma star_related: forall s t s', star loose_step ge s t s' -> forall q, related s q ->
  exists t' q', star loose_step tge q t' q' /\ related s' q'.
Proof.
  induction 1; intros q R; [exists E0, q; split; [constructor | auto] | ].
  destruct (step_related _ _ _ H _ R) as (t1' & q1 & S1 & R1). destruct (IHstar _ R1) as (t2' & q2 & S2 & R2).
  exists (t1' ** t2'), q2. split; auto. eapply star_trans; eauto.
Qed.

(** *** The same state

  The memory and the variables are the same, and so is the next thing to do. *)

Definition begins (s s': statement) : Prop :=
  match s with
  | Sassign _ _ | Sset _ _ | Scall _ _ _ | Sbuiltin _ _ _ _ | Sreturn _ => s' = s
  | Sifthenelse a _ _ => exists s1 s2, s' = Sifthenelse a s1 s2
  | Sswitch a _ => exists sl, s' = Sswitch a sl
  | _ => True
  end.

Inductive like : state -> state -> Prop :=
  | like_state: forall f f' s s' k k' e le m, begins s s' -> like (State f s k e le m) (State f' s' k' e le m)
  | like_call: forall fd args k k' m, like (Callstate fd args k m) (Callstate (fdef fd) args k' m)
  | like_return: forall v k k' m, (k = Kstop -> k' = Kstop) -> like (Returnstate v k m) (Returnstate v k' m).

Lemma related_like: forall s q, related s q -> exists q', star loose_step tge q E0 q' /\ like s q'.
Proof.
  intros * R. inv R.
- match goal with X: code _ _ _ _ _ _ |- _ => inv X end; [ | eexists; split; [apply star_refl | constructor; exact Logic.I]].
  destruct s0; try (eexists; split; [apply star_refl | constructor; simpl; eauto; fail]).
  cbn [round]. unfold told_too. destruct F as [ | | q t ty]; try (eexists; split; [apply star_refl | constructor; reflexivity]).
  destruct (_ && _); [ | eexists; split; [apply star_refl | constructor; reflexivity]].
  eexists. split; [apply star_one, step2_loose; constructor | constructor; reflexivity].
- eexists. split; [apply star_refl | constructor; exact Logic.I].
- eexists. split; [apply star_refl | constructor].
- eexists. split; [apply star_refl | constructor]. intros ->. match goal with X: forall f F C, after f F C _ _, f: function |- _ => pose proof (X f Nothing Nothing) as Y; inv Y; reflexivity | X: forall f F C, after f F C _ _ |- _ => rename X into Y end.
  assert (Z: function) by (exact {| fn_return := Tvoid; fn_callconv := cc_default; fn_params := nil; fn_vars := nil; fn_temps := nil; fn_body := Sskip |}). specialize (Y Z Nothing Nothing). inv Y. reflexivity.
- eexists. split; [apply star_refl | constructor].
- eexists. split; [apply star_refl | constructor]. discriminate.
Qed.

(** Each run of the program is one of the new one. *)

Theorem rounded_covers: forall s0 t s, initial_state p s0 -> star loose_step ge s0 t s ->
  exists q0, initial_state (rounded p) q0 /\ exists t' q, star loose_step tge q0 t' q /\ like s q.
Proof.
  intros * I R. inv I. exists (Callstate (fdef f) nil Kstop m0). split.
- apply initial_state_intro with (b := b).
  + exact (Genv.init_mem_transf progmatch H).
  + change (Genv.find_symbol tge (prog_main p) = Some b). rewrite same_symbols. exact H0.
  + exact (Genv.find_funct_ptr_transf progmatch _ H1).
  + rewrite same_type. exact H2.
- destruct (star_related _ _ _ R (Callstate (fdef f) nil Kstop m0)) as (t' & q & S1 & R1); [constructor; intros; constructor | ].
  destruct (related_like _ _ R1) as (q' & S2 & L). exists (t' ** E0), q'. split; auto. eapply star_trans; eauto.
Qed.

End ROUNDED.
