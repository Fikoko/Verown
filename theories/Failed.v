(** * What is known after a function has failed

  [Failures.entering] finds functions that leave a null pointer in a structure of the caller whenever they return 0. This pass writes that into the functions that call them:

<<
    ok = fill(&b, n);     becomes     ok = fill(&b, n);  if (ok) ; else if (b.data) for (;;) ;
>>

  The loop is never reached. [Leaks] sees that [b.data] is null after the condition, so nothing is lost there, and [Outcomes] follows both ways up to the next condition about [ok].

  The theorem [told_covers] says that each run of the program is one of the new one, with the same memory and variables. It assumes nothing. *)

From compcert Require Import Coqlib Maps Errors AST Integers Values Memory Memdata Globalenvs Events.
From compcert Require Import Smallstep Linking Ctypes Cop Clight.
From Verown Require Import Loose Plain.
From Verown Require Import ClightMonitor Checker Provenance Frames Escape Runs Promises Reach Leaks Untouched Failures.
Import Plain Promises Loose Untouched Failures.
Local Open Scope list_scope.

(** ** The new statements *)

Definition holds_pointer (a: expr) : statement := Sifthenelse a (Sloop Sskip Sskip) Sskip.

Fixpoint nulls (l: list expr) : statement :=
  match l with nil => Sskip | a :: nil => holds_pointer a | a :: l => Ssequence (holds_pointer a) (nulls l) end.

Definition after_failure (x: ident) (t: type) (l: list expr) : statement := Sifthenelse (Etempvar x t) Sskip (nulls l).

Section TELL.

Variables (ce: composite_env) (defs: PTree.t (globdef (Ctypes.fundef function) type)).

(** The pointers in the place [q], each with its offset. *)

Fixpoint places (n: nat) (q: expr) (d: Z) : list (expr * Z) :=
  match n with
  | O => nil
  | S n =>
      match typeof q with
      | Tpointer _ _ => (q, d) :: nil
      | Tstruct id _ =>
          match ce!id with
          | Some co =>
              flat_map (fun mb => match mb with
                                  | Member_plain i ty => match field_offset ce i (co_members co) with OK (d', Full) => places n (Efield q i ty) (d + d') | _ => nil end
                                  | _ => nil end) (co_members co)
          | None => nil end
      | _ => nil end
  end.

(** A variable of the function, or a field of one. *)

Fixpoint own_place (own: ident -> bool) (q: expr) : bool :=
  match q with Evar y _ => own y | Efield q _ _ => own_place own q | _ => false end.

(** The places that hold a null pointer if the call returns 0. *)

Definition told (own: ident -> bool) (a: expr) (al: list expr) : list expr :=
  match a with
  | Evar h (Tfunction _ t _) =>
      if own h || negb (an_answer t) then nil else
      match defs!h with
      | Some (Gfun (Internal g)) =>
          flat_map (fun x => match snd x with
                             | Eaddrof q _ => if own_place own q then map fst (filter (fun y => entering ce defs 6 g (fst x) (snd y)) (places 6 q 0)) else nil
                             | _ => nil end) (combine (seq O (length al)) al)
      | _ => nil end
  | _ => nil end.

Definition answer_type (a: expr) : type := match typeof a with Tfunction _ t _ => t | _ => Tvoid end.

Fixpoint tell (own: ident -> bool) (s: statement) {struct s} : statement :=
  match s with
  | Scall (Some x) a al => match told own a al with nil => s | l => Ssequence s (after_failure x (answer_type a) l) end
  | Ssequence s1 s2 => Ssequence (tell own s1) (tell own s2)
  | Sifthenelse a s1 s2 => Sifthenelse a (tell own s1) (tell own s2)
  | Sloop s1 s2 => Sloop (tell own s1) (tell own s2)
  | Sswitch a sl => Sswitch a (tell_cases own sl)
  | Slabel l s => Slabel l (tell own s)
  | _ => s
  end
with tell_cases (own: ident -> bool) (sl: labeled_statements) {struct sl} : labeled_statements :=
  match sl with LSnil => LSnil | LScons c s sl => LScons c (tell own s) (tell_cases own sl) end.

Definition tell_function (f: function) : function :=
  {| fn_return := fn_return f; fn_callconv := fn_callconv f; fn_params := fn_params f; fn_vars := fn_vars f; fn_temps := fn_temps f; fn_body := tell (declared f) (fn_body f) |}.

Definition tell_fundef (fd: fundef) : fundef := match fd with Internal f => Internal (tell_function f) | _ => fd end.

End TELL.

Definition told_all (p: program) : program :=
  let defs := prog_defmap p in
  {| prog_defs := map (transform_program_globdef (tell_fundef (prog_comp_env p) defs)) (prog_defs p);
     prog_public := prog_public p; prog_main := prog_main p; prog_types := prog_types p;
     prog_comp_env := prog_comp_env p; prog_comp_env_eq := prog_comp_env_eq p |}.

(** ** Each run *)

Section TOLD.

Variable p: program.

Local Notation ge := (globalenv p).
Local Notation tge := (globalenv (told_all p)).
Local Notation ce := (prog_comp_env p).
Local Notation defs := (prog_defmap p).
Local Notation fdef := (tell_fundef ce defs).
Local Notation new := (tell_function ce defs).

Lemma progmatch: match_program (fun _ f tf => tf = fdef f) eq (program_of_program p) (program_of_program (told_all p)).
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

(** *** Statements *)

Inductive code (f0: function) : statement -> statement -> Prop :=
  | code_same: forall s, code f0 s s
  | code_seq: forall s1 s2 s1' s2', code f0 s1 s1' -> code f0 s2 s2' -> code f0 (Ssequence s1 s2) (Ssequence s1' s2')
  | code_if: forall a s1 s2 s1' s2', code f0 s1 s1' -> code f0 s2 s2' -> code f0 (Sifthenelse a s1 s2) (Sifthenelse a s1' s2')
  | code_loop: forall s1 s2 s1' s2', code f0 s1 s1' -> code f0 s2 s2' -> code f0 (Sloop s1 s2) (Sloop s1' s2')
  | code_switch: forall a sl sl', codes f0 sl sl' -> code f0 (Sswitch a sl) (Sswitch a sl')
  | code_label: forall l s s', code f0 s s' -> code f0 (Slabel l s) (Slabel l s')
  | code_told: forall x a al l, l = told ce defs (declared f0) a al -> l <> nil ->
      code f0 (Scall (Some x) a al) (Ssequence (Scall (Some x) a al) (after_failure x (answer_type a) l))
with codes (f0: function) : labeled_statements -> labeled_statements -> Prop :=
  | codes_nil: codes f0 LSnil LSnil
  | codes_cons: forall c s sl s' sl', code f0 s s' -> codes f0 sl sl' -> codes f0 (LScons c s sl) (LScons c s' sl').

Lemma tell_code: forall f0 s, code f0 s (tell ce defs (declared f0) s)
with tell_codes: forall f0 sl, codes f0 sl (tell_cases ce defs (declared f0) sl).
Proof.
- intros f0. induction s; simpl; try (constructor; auto; fail).
  destruct o; [ | constructor]. destruct (told _ _ _ _ _) eqn:T; [constructor | ]. rewrite <- T. constructor; [auto | congruence].
- intros f0. induction sl; simpl; constructor; auto.
Qed.

Lemma codes_same: forall f0 sl, codes f0 sl sl.
Proof. induction sl; constructor; auto. constructor. Qed.

Lemma codes_seq: forall f0 sl sl', codes f0 sl sl' -> code f0 (seq_of_labeled_statement sl) (seq_of_labeled_statement sl').
Proof. intros f0. induction sl; intros sl' C; inv C; simpl; constructor; auto. Qed.

Lemma codes_select: forall f0 n sl sl', codes f0 sl sl' -> codes f0 (select_switch n sl) (select_switch n sl').
Proof.
  intros f0 n.
  assert (D: forall sl sl', codes f0 sl sl' -> codes f0 (select_switch_default sl) (select_switch_default sl')).
  { induction sl as [ | c s sl IH]; intros sl' C; inv C; simpl; [constructor | ]. destruct c; [auto | constructor; auto]. }
  assert (Q: forall sl sl', codes f0 sl sl' -> match select_switch_case n sl, select_switch_case n sl' with
      | Some x, Some y => codes f0 x y | None, None => True | _, _ => False end).
  { induction sl as [ | c s sl IH]; intros sl' C; inv C; cbn; [exact Logic.I | ]. destruct c as [z | ]; [destruct (zeq z n); [constructor; auto | apply IH; auto] | apply IH; auto]. }
  intros * C. unfold select_switch. specialize (Q _ _ C). destruct (select_switch_case n sl), (select_switch_case n sl'); try contradiction; auto.
Qed.

(** *** The new tests *)

Lemma no_label: forall lbl x t l k, find_label lbl (after_failure x t l) k = None.
Proof.
  intros. unfold after_failure. simpl. revert k. induction l as [ | a [ | b l] IH]; intros k; auto. cbn [nulls find_label holds_pointer]. apply IH.
Qed.

Definition is_null_at (e: env) (m: mem) (a: expr) : Prop := forall ge1 le, genv_cenv ge1 = ce -> Clight.eval_expr ge1 e le m a Vnullptr /\ is_pointer (typeof a) = true.

Lemma nulls_run: forall f k e le m l, (forall a, In a l -> is_null_at e m a) -> star loose_step tge (State f (nulls l) k e le m) E0 (State f Sskip k e le m).
Proof.
  assert (ONE: forall f k e le m a, is_null_at e m a -> loose_step tge (State f (holds_pointer a) k e le m) E0 (State f Sskip k e le m)).
  { intros * N. destruct (N tge le eq_refl) as [EV PT]. apply step2_loose. eapply step_ifthenelse with (b := false); [exact EV | ]. destruct (typeof a); try discriminate PT. reflexivity. }
  intros. induction l as [ | a [ | b l] IH]; [apply star_refl | apply star_one, ONE, H; left; auto | ].
  change (nulls (a :: b :: l)) with (Ssequence (holds_pointer a) (nulls (b :: l))).
  eapply star_left; [apply step2_loose; constructor | | reflexivity]. eapply star_left; [apply ONE, H; left; auto | | reflexivity].
  eapply star_left; [apply step2_loose; constructor | apply IH; intros; apply H; right; auto | reflexivity].
Qed.

Lemma failure_run: forall f k e le m x t l n, le!x = Some (Vint n) -> an_answer t = true -> (Int.eq n Int.zero = true -> forall a, In a l -> is_null_at e m a) ->
  star loose_step tge (State f (after_failure x t l) k e le m) E0 (State f Sskip k e le m).
Proof.
  intros * X AN N. eapply star_left with (s2 := State f (if negb (Int.eq n Int.zero) then Sskip else nulls l) k e le m).
- apply step2_loose. eapply step_ifthenelse; [constructor; exact X | ]. destruct t as [ | [] ? ? | | | | | | | ]; try discriminate AN; reflexivity.
- destruct (Int.eq n Int.zero); simpl; [apply nulls_run; auto | apply star_refl].
- reflexivity.
Qed.

(** *** The places *)

Lemma own_eval: forall own ge1 ge2 e le1 le2 m1 m2 q, genv_cenv ge1 = genv_cenv ge2 -> (forall y, own y = true -> e!y <> None) -> own_place own q = true -> forall b o bf,
  Clight.eval_lvalue ge1 e le1 m1 q b o bf -> Clight.eval_lvalue ge2 e le2 m2 q b o bf.
Proof.
  intros * CE OW. induction q; intros OP l0 o bf LV; try discriminate OP; simpl in OP.
- inv LV; [constructor; auto | exfalso; eapply OW; eauto].
- assert (X: forall l1 o1, Clight.eval_expr ge1 e le1 m1 q (Vptr l1 o1) -> access_mode (typeof q) = By_copy -> Clight.eval_expr ge2 e le2 m2 q (Vptr l1 o1)).
  { intros * EV AM. inv EV; try discriminate OP. match goal with Y: deref_loc _ _ _ _ _ _ |- _ => inv Y; try congruence end;
      try (match goal with Z: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv Z end). eapply eval_Elvalue; [apply IHq; eauto | apply deref_loc_copy; auto]. }
  inv LV; [eapply eval_Efield_struct | eapply eval_Efield_union]; eauto; try (apply X; [eassumption | match goal with Y: typeof q = _ |- _ => rewrite Y; reflexivity end]); try (rewrite <- CE; eassumption); eassumption.
Qed.

Lemma own_reads: forall own ge1 e le m q, own_place own q = true -> forall q', reads ge1 e le m q q' -> q' = q.
Proof. intros * O. induction q; try discriminate O; intros q' R; inv R; auto. f_equal. auto. Qed.

Lemma places_there: forall n ge1 e le m q d b oz, genv_cenv ge1 = ce -> Clight.eval_lvalue ge1 e le m q b (Ptrofs.add oz (Ptrofs.repr d)) Full ->
  forall a d', In (a, d') (places ce n q d) -> Clight.eval_lvalue ge1 e le m a b (Ptrofs.add oz (Ptrofs.repr d')) Full /\ is_pointer (typeof a) = true.
Proof.
  induction n as [ | n IH]; intros * CE LV a d' I; [contradiction | ]. simpl in I. destruct (typeof q) eqn:T; try contradiction.
- destruct I as [I | []]. inv I. rewrite T. auto.
- destruct (ce!i) as [co | ] eqn:CO; [ | contradiction]. apply in_flat_map in I. destruct I as (mb & _ & I). destruct mb as [i1 ty | ]; [ | contradiction].
  destruct (field_offset ce i1 (co_members co)) as [[d1 [ | ]] | ] eqn:FO; try contradiction.
  eapply IH; [exact CE | | exact I].
  replace (Ptrofs.add oz (Ptrofs.repr (d + d1))) with (Ptrofs.add (Ptrofs.add oz (Ptrofs.repr d)) (Ptrofs.repr d1)).
  + eapply eval_Efield_struct; [eapply eval_Elvalue; [exact LV | apply deref_loc_copy; rewrite T; reflexivity] | exact T | rewrite CE; exact CO | rewrite CE; exact FO].
  + rewrite Ptrofs.add_assoc. f_equal. apply Ptrofs.eqm_samerepr. apply Ptrofs.eqm_sym, Ptrofs.eqm_add; apply Ptrofs.eqm_unsigned_repr.
Qed.

Lemma places_own: forall own n q d a d', own_place own q = true -> In (a, d') (places ce n q d) -> own_place own a = true.
Proof.
  induction n as [ | n IH]; intros * O I; [contradiction | ]. simpl in I. destruct (typeof q); try contradiction.
- destruct I as [I | []]. inv I. auto.
- destruct (ce!i) as [co | ]; [ | contradiction]. apply in_flat_map in I. destruct I as (mb & _ & I). destruct mb as [i1 ty | ]; [ | contradiction].
  destruct (field_offset _ _ _) as [[d1 [ | ]] | ]; try contradiction. eapply IH; [ | exact I]. exact O.
Qed.

Lemma loads_null: forall m b o ty a, Mem.load Mptr m b (Ptrofs.unsigned o) = Some Vnullptr -> deref_loc (Tpointer ty a) m b o Full Vnullptr.
Proof.
  intros * L. eapply deref_loc_value; [reflexivity | ]. unfold Mem.loadv. destruct (zle _ _) as [ | G]; [exact L | exfalso].
  apply Mem.load_valid_access in L. destruct L as [_ (z & Z)]. pose proof (Ptrofs.unsigned_range o) as RG. change (align_chunk Mptr) with 8 in Z. change (size_chunk Mptr) with 8 in G.
  change Ptrofs.modulus with (2305843009213693952 * 8) in *. lia.
Qed.

(** *** Positions

  [s] is the state of the program. Each call that is followed by new statements has not returned yet, and its run so far leads to [s]. *)

Definition framed (f: function) (e: env) (m: mem) : Prop := Reach.names f e /\ forall y b ty, e!y = Some (b, ty) -> Mem.valid_block m b.

(** What makes the places [l] null if the call returns 0. *)

Definition promised (g: function) (args: list val) (e: env) (m: mem) (l: list expr) : Prop :=
  forall a, In a l -> exists n d b1 oz, entering ce defs 6 g n d = true /\ nth_error args n = Some (Vptr b1 oz) /\ Mem.valid_block m b1 /\ is_pointer (typeof a) = true
    /\ forall ge1 le m1, genv_cenv ge1 = ce -> Clight.eval_lvalue ge1 e le m1 a b1 (Ptrofs.add oz (Ptrofs.repr d)) Full.

Inductive after (s: state) : function -> cont -> cont -> Prop :=
  | after_call: forall f0 k k', called s k k' -> after s f0 k k'
  | after_seq: forall f0 s1 k s1' k', code f0 s1 s1' -> after s f0 k k' -> after s f0 (Kseq s1 k) (Kseq s1' k')
  | after_loop1: forall f0 s1 s2 k s1' s2' k', code f0 s1 s1' -> code f0 s2 s2' -> after s f0 k k' -> after s f0 (Kloop1 s1 s2 k) (Kloop1 s1' s2' k')
  | after_loop2: forall f0 s1 s2 k s1' s2' k', code f0 s1 s1' -> code f0 s2 s2' -> after s f0 k k' -> after s f0 (Kloop2 s1 s2 k) (Kloop2 s1' s2' k')
  | after_switch: forall f0 k k', after s f0 k k' -> after s f0 (Kswitch k) (Kswitch k')
with called (s: state) : cont -> cont -> Prop :=
  | called_stop: called s Kstop Kstop
  | called_new: forall o f e le k k', framed f e (mem_in s) -> after s f k k' -> called s (Kcall o f e le k) (Kcall o (new f) e le k')
  | called_told: forall x t l g args m0 f e le k k', l <> nil -> framed f e (mem_in s) -> after s f k k' -> an_answer t = true -> promised g args e m0 l ->
      run_to ge (Kcall (Some x) f e le k) (Callstate (Internal g) args (Kcall (Some x) f e le k) m0) s ->
      called s (Kcall (Some x) f e le k) (Kcall (Some x) (new f) e le (Kseq (after_failure x t l) k')).

Scheme after_both := Minimality for after Sort Prop
  with called_both := Minimality for called Sort Prop.
Combined Scheme after_called_ind from after_both, called_both.

Lemma framed_step: forall s t s' f e, loose_step ge s t s' -> framed f e (mem_in s) -> framed f e (mem_in s').
Proof. intros * ST [N V]. split; auto. intros. eapply valid_step; eauto. Qed.

(** A step of the program that does not come back from one of these calls. *)

Lemma positions_step: forall s t s', loose_step ge s t s' -> forall j, (forall K, Frames.returned K s -> (j < height K)%nat) ->
  (forall f0 k k', after s f0 k k' -> (height k <= j)%nat -> after s' f0 k k') /\ (forall k k', called s k k' -> (height k <= j)%nat -> called s' k k').
Proof.
  intros * ST j NR. apply after_called_ind; intros; simpl in *; try (constructor; auto; match goal with X: _ -> _ |- _ => apply X; lia end; fail).
- constructor; [eapply framed_step; eauto | ]. match goal with X: _ -> after s' _ _ _ |- _ => apply X; lia end.
- econstructor; eauto; [eapply framed_step; eauto | match goal with X: _ -> after s' _ _ _ |- _ => apply X; lia end | ].
  eapply run_to_step; eauto. intros RT. apply NR in RT. simpl in RT. lia.
Qed.
Lemma code_label_at: forall st f0 l s s' k k', code f0 s s' -> after st f0 k k' ->
  match find_label l s k with
  | Some (s1, k1) => exists s1' k1', find_label l s' k' = Some (s1', k1') /\ code f0 s1 s1' /\ after st f0 k1 k1'
  | None => find_label l s' k' = None end
with codes_label_at: forall st f0 l sl sl' k k', codes f0 sl sl' -> after st f0 k k' ->
  match find_label_ls l sl k with
  | Some (s1, k1) => exists s1' k1', find_label_ls l sl' k' = Some (s1', k1') /\ code f0 s1 s1' /\ after st f0 k1 k1'
  | None => find_label_ls l sl' k' = None end.
Proof.
- intros st f0 l.
  assert (SEQ: forall s1 s2 s1' s2',
     (forall k k', after st f0 k k' -> match find_label l s1 k with Some (s0, k0) => exists s1x k1', find_label l s1' k' = Some (s1x, k1') /\ code f0 s0 s1x /\ after st f0 k0 k1' | None => find_label l s1' k' = None end) ->
     (forall k k', after st f0 k k' -> match find_label l s2 k with Some (s0, k0) => exists s1x k1', find_label l s2' k' = Some (s1x, k1') /\ code f0 s0 s1x /\ after st f0 k0 k1' | None => find_label l s2' k' = None end) ->
     forall ka ka' kb kb', after st f0 ka ka' -> after st f0 kb kb' ->
     match match find_label l s1 ka with Some sk => Some sk | None => find_label l s2 kb end with
     | Some (s0, k0) => exists s1x k1', match find_label l s1' ka' with Some sk => Some sk | None => find_label l s2' kb' end = Some (s1x, k1') /\ code f0 s0 s1x /\ after st f0 k0 k1'
     | None => match find_label l s1' ka' with Some sk => Some sk | None => find_label l s2' kb' end = None end).
  { intros * H1 H2 * A1 A2. specialize (H1 _ _ A1). specialize (H2 _ _ A2). destruct (find_label l s1 ka) as [[] | ].
    - destruct H1 as (x & y & -> & Z). eauto.
    - rewrite H1. exact H2. }
  induction s; intros s' k k' C A; inversion C; subst; simpl; auto.
  all: try (apply SEQ; [intros; apply IHs1; auto; apply code_same | intros; apply IHs2; auto; apply code_same | |];
    repeat first [assumption | apply after_seq | apply after_loop1 | apply after_loop2 | apply code_same]; fail).
  + match goal with |- find_label _ (nulls ?l1) _ = None => exact (no_label l x (answer_type e) l1 k') end.
  + apply codes_label_at; [apply codes_same | apply after_switch; auto].
  + apply codes_label_at; [assumption | apply after_switch; auto].
  + destruct (ident_eq l l0); [eexists; eexists; split; [reflexivity | split; [constructor | auto]] | apply IHs; auto; apply code_same].
  + destruct (ident_eq l l0); [eexists; eexists; split; [reflexivity | auto] | apply IHs; auto].
- intros st f0 l. induction sl; intros sl' k k' C A; inv C; simpl; auto.
  match goal with C1: code f0 s ?x, C2: codes f0 sl ?y |- _ =>
    pose proof (code_label_at st f0 l s x (Kseq (seq_of_labeled_statement sl) k) (Kseq (seq_of_labeled_statement y) k') C1
      (after_seq _ _ _ _ _ _ (codes_seq _ _ _ C2) A)) as Y end.
  destruct (find_label l s (Kseq _ k)) as [[] | ].
  + destruct Y as (x & y & -> & Z). eauto.
  + rewrite Y. apply IHsl; auto.
Qed.


Lemma calls_after: forall s f0 k k', after s f0 k k' -> called s (call_cont k) (call_cont k').
Proof. induction 1; simpl; auto. match goal with X: called _ _ _ |- _ => pose proof X as Y; inv X; exact Y end. Qed.

Lemma positions_on: forall s t s', loose_step ge s t s' -> (forall v k m, s <> Returnstate v k m) ->
  (forall f0 k k', after s f0 k k' -> after s' f0 k k') /\ (forall k k', called s k k' -> called s' k k').
Proof.
  intros * ST NR. split; intros.
- destruct (positions_step _ _ _ ST (height k)) as [X _]; [intros K (v & m & E); destruct (NR _ _ _ E) | apply X; auto].
- destruct (positions_step _ _ _ ST (height k)) as [_ X]; [intros K (v & m & E); destruct (NR _ _ _ E) | apply X; auto].
Qed.

Inductive related : state -> state -> Prop :=
  | rel_at: forall f s s0 k k' e le m, framed f e m -> code f s s0 -> after (State f s k e le m) f k k' -> related (State f s k e le m) (State (new f) s0 k' e le m)
  | rel_call: forall fd args k k' m, called (Callstate fd args k m) k k' -> related (Callstate fd args k m) (Callstate (fdef fd) args k' m)
  | rel_return: forall v k k' m, called (Returnstate v k m) k k' -> related (Returnstate v k m) (Returnstate v k' m).

Lemma find_same: forall vf fd, Genv.find_funct ge vf = Some fd -> Genv.find_funct tge vf = Some (fdef fd).
Proof. intros * F. exact (Genv.find_funct_transf progmatch _ F). Qed.

(** *** The call of such a function *)

Lemma arg_here: forall e le m al tys vl, Clight.eval_exprlist ge e le m al tys vl -> forall n a ty, nth_error al n = Some a -> nth_error tys n = Some ty ->
  exists v w, Clight.eval_expr ge e le m a v /\ sem_cast v (typeof a) ty m = Some w /\ nth_error vl n = Some w.
Proof.
  induction 1 as [ | a bl ty tyl v1 v2 vl EA SC EL IH]; intros n x t N T; [destruct n; discriminate T | ].
  destruct n; simpl in N, T; [ | exact (IH _ _ _ N T)]. inv N. inv T. exists v1, v2. auto.
Qed.

Lemma first_there: forall (A: Type) (l: list A) k n, (n < k)%nat -> nth_error (firstn k l) n = nth_error l n.
Proof. induction l as [ | a l IH]; intros k n LT; [rewrite firstn_nil; auto | ]. destruct k; [lia | ]. destruct n; simpl; auto. apply IH. lia. Qed.

Lemma reads_there: forall e le m al al', list_forall2 (reads ge e le m) al al' -> forall n a, nth_error al n = Some a -> exists a', nth_error al' n = Some a' /\ reads ge e le m a a'.
Proof. induction 1; intros n a N; [destruct n; discriminate | ]. destruct n; simpl in *; [inv N; eauto | eauto]. Qed.

Lemma own_block: forall own e le m q, (forall y, own y = true -> e!y <> None) -> own_place own q = true -> forall b o bf, Clight.eval_lvalue ge e le m q b o bf ->
  exists y ty, e!y = Some (b, ty).
Proof.
  intros * OW. induction q; intros OP l0 o bf LV; try discriminate OP; simpl in OP.
- inv LV; [eauto | exfalso; eapply OW; eauto].
- assert (X: forall o1, Clight.eval_expr ge e le m q (Vptr l0 o1) -> access_mode (typeof q) = By_copy -> exists y ty, e!y = Some (l0, ty)).
  { intros * EV AM. inv EV; try discriminate OP. match goal with Y: deref_loc _ _ _ _ _ _ |- _ => inv Y; try congruence end;
    try (match goal with Z: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv Z end). eauto. }
  inv LV; eapply X; try eassumption; match goal with Y: typeof q = _ |- _ => rewrite Y; reflexivity end.
Qed.

Lemma told_right: forall f e le m a a' al al' tyargs tyres cconv more vf vl fd, framed f e m -> told ce defs (declared f) a al <> nil ->
  reads ge e le m a a' -> list_forall2 (reads ge e le m) al al' ->
  classify_fun (typeof a') = fun_case_f tyargs tyres cconv -> Clight.eval_expr ge e le m a' vf ->
  Clight.eval_exprlist ge e le m al' (tyargs ++ more) vl -> Genv.find_funct ge vf = Some fd -> type_of_fundef fd = Tfunction tyargs tyres cconv ->
  exists g, fd = Internal g /\ an_answer (answer_type a) = true /\ promised g (received fd tyargs vl) e m (told ce defs (declared f) a al).
Proof.
  intros * [NM VB] NE R1 R2 CF EF EA FF TF. unfold told in *. destruct a as [ | | | | h ty | | | | | | | | | ]; try congruence. destruct ty as [ | | | | | | tys t cc | | ]; try congruence.
  destruct (_ || _) eqn:OA in NE; [congruence | ]. rewrite OA. apply orb_false_iff in OA. destruct OA as [OA AN]. apply negb_false_iff in AN.
  destruct (defs!h) as [[[g | ] | ] | ] eqn:D; try congruence.
  assert (a' = Evar h (Tfunction tys t cc)) by (inv R1; reflexivity). subst a'.
  assert (fd = Internal g).
  { inv EF. match goal with X: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end.
    { exfalso. assert (declared f h = true) by (apply NM; congruence). congruence. }
    match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end; try discriminate.
    match goal with X: Genv.find_symbol _ _ = Some ?l |- _ => pose proof (defined _ _ _ _ D X) as D1 end. simpl in FF.
    destruct (Ptrofs.eq_dec _ _); [ | discriminate].
    match type of D1 with Genv.find_funct_ptr _ ?l = _ => change (Genv.find_funct_ptr (globalenv p) l = Some fd) in FF end. congruence. }
  subst fd. exists g. split; [reflexivity | ]. split; [exact AN | ].
  intros a I. apply in_flat_map in I. destruct I as ([n x] & IA & I). cbn [fst snd] in I. destruct x as [ | | | | | | | q tq | | | | | | ]; try contradiction.
  destruct (own_place _ q) eqn:OP; [ | contradiction]. apply in_map_iff in I. destruct I as ([a1 d] & E & I). simpl in E. subst a1. apply filter_In in I. destruct I as [I EN]. cbn [snd] in EN.
  apply numbered in IA. destruct IA as [_ NL]. rewrite Nat.sub_0_r in NL.
  assert (PP: exists y pt, nth_error (fn_params g) n = Some (y, pt) /\ is_pointer pt = true).
  { cbn [entering] in EN. destruct (nth_error (fn_params g) n) as [[y pt] | ]; [ | discriminate].
    apply andb_true_iff in EN. destruct EN as [EN _]. apply andb_true_iff in EN. exists y, pt. tauto. }
  destruct PP as (y & pt & NP & PT). simpl in TF. unfold type_of_function in TF. inv TF. apply param_type in NP.
  assert (LT: (n < length (type_of_params (fn_params g)))%nat) by (apply nth_error_Some; congruence).
  destruct (reads_there _ _ _ _ _ R2 _ _ NL) as (x' & NL' & RX).
  assert (x' = Eaddrof q tq) by (inv RX; [reflexivity | f_equal; eapply own_reads; eauto]). subst x'.
  destruct (arg_here _ _ _ _ _ _ EA n _ pt NL') as (v0 & w & EV & SC & NW); [rewrite nth_error_app1; auto | ].
  inv EV; [ | match goal with X: Clight.eval_lvalue _ _ _ _ (Eaddrof _ _) _ _ _ |- _ => inv X end].
  match goal with X: Clight.eval_lvalue _ _ _ _ q ?b ?o _ |- _ => rename X into LV; set (b1 := b) in *; set (oz := o) in * end.
  destruct pt; try discriminate PT. apply cast_pointer in SC. subst w.
  assert (OW: forall y, declared f y = true -> e!y <> None) by (intros ? X; apply NM; exact X).
  assert (LV0: Clight.eval_lvalue ge e le m q b1 (Ptrofs.add oz (Ptrofs.repr 0)) Full) by (change (Ptrofs.repr 0) with Ptrofs.zero; rewrite Ptrofs.add_zero; exact LV).
  destruct (places_there 6 ge e le m q 0 b1 oz eq_refl LV0 a d I) as [LA PA].
  exists n, d, b1, oz. split; [exact EN | ]. split; [simpl; rewrite first_there by exact LT; exact NW | ].
  split; [destruct (own_block _ _ _ _ _ OW OP _ _ _ LV) as (y1 & ty1 & Y); eapply VB; eauto | ]. split; [exact PA | ].
  intros ge1 le1 m1 CE. eapply own_eval with (own := declared f) (ge1 := ge); [exact (eq_sym CE) | exact OW | eapply places_own; eauto | exact LA].
Qed.

Lemma call_same: forall f' o a al a' al' k' e le m tyargs tyres cconv more vf vl fd,
  reads ge e le m a a' -> list_forall2 (reads ge e le m) al al' ->
  classify_fun (typeof a') = fun_case_f tyargs tyres cconv -> Clight.eval_expr ge e le m a' vf ->
  Clight.eval_exprlist ge e le m al' (tyargs ++ more) vl -> Genv.find_funct ge vf = Some fd ->
  type_of_fundef fd = Tfunction tyargs tyres cconv -> more = nil \/ cc_vararg cconv <> None ->
  loose_step tge (State f' (Scall o a al) k' e le m) E0 (Callstate (fdef fd) (received fd tyargs vl) (Kcall o f' e le k') m).
Proof.
  intros. eapply loose_state; [apply in_call; [apply reads_to; eauto | apply reads_list_to; eauto] | ].
  rewrite <- (same_received fd). eapply full_call with (vf := vf) (more := more); eauto using find_same; [apply same_eval; auto | apply same_evals; auto | rewrite same_type; auto].
Qed.

(** *** Steps *)

Lemma at_step: forall f s s0 k k' e le m t s', loose_step ge (State f s k e le m) t s' ->
  framed f e m -> code f s s0 -> after (State f s k e le m) f k k' ->
  exists t' q, star loose_step tge (State (new f) s0 k' e le m) t' q /\ related s' q.
Proof.
  intros * H FR CO AF0.
  assert (AF: after s' f k k') by (eapply positions_on; [exact H | discriminate | exact AF0]).
  assert (FR': framed f e (mem_in s')) by (eapply framed_step; [exact H | exact FR]). clear AF0.
  inversion H as [? ? s1 ? ? ? ? ? ? R FS | | ]; subst.
  inversion FS as [? ? ? ? ? ? ? ? tyargs tyres cconv more vf vl fd CF EF EA FF TF MO | ? ? ? NC ST]; subst.
- apply reads_in_shape in R. destruct R as (a0 & al0 & -> & R1 & R2). inv CO.
  + do 2 eexists. split; [apply star_one; eapply call_same; eauto | ]. apply rel_call. apply called_new; auto.
  + match goal with X: told _ _ _ _ _ <> nil |- _ => rename X into NE end.
    destruct (told_right _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ FR NE R1 R2 CF EF EA FF TF) as (g & -> & AN & PR).
    do 2 eexists. split; [eapply star_left; [apply step2_loose; constructor | apply star_one; eapply call_same; eauto | reflexivity] | ].
    apply rel_call. eapply called_told; eauto. apply run_to_refl.
- assert (ONE: forall s3 q, reads_in ge e le m s0 s3 -> calling (State (new f) s3 k' e le m) = false -> step2 tge (State (new f) s3 k' e le m) t q -> related s' q ->
    exists t' q, star loose_step tge (State (new f) s0 k' e le m) t' q /\ related s' q).
  { intros s3 q X Y Z W. exists t, q. split; auto. apply star_one. eapply loose_state; [apply reads_in_to; exact X | apply full_other; assumption]. }
  assert (GO: forall q, step2 tge (State (new f) s0 k' e le m) t q -> related s' q -> exists t' q, star loose_step tge (State (new f) s0 k' e le m) t' q /\ related s' q).
  { intros q X Y. exists t, q. split; auto. apply star_one, step2_loose; auto. }
  unfold step2 in ST. inv ST; try discriminate NC;
  apply reads_in_shape in R; cbn beta iota in R; cbn [mem_in] in FR'.
  + destruct R as (a3 & a4 & -> & R1 & R2). inv CO. eapply ONE; [apply in_assign; eassumption | reflexivity | | ].
    * eapply step_assign; [apply same_eval; eassumption | apply same_eval; eassumption | eassumption | apply same_assign; eassumption].
    * apply rel_at; auto. constructor.
  + destruct R as (a3 & -> & R1). inv CO. eapply ONE; [apply in_set; eassumption | reflexivity | apply step_set; apply same_eval; eassumption | ].
    apply rel_at; auto. constructor.
  + destruct R as (al3 & -> & R1). inv CO. eapply ONE; [apply in_builtin; eassumption | reflexivity | | ].
    * eapply step_builtin; [apply same_evals; eassumption | ]. eapply external_call_symbols_preserved; [exact (Genv.senv_transf progmatch) | eassumption].
    * apply rel_at; auto. constructor.
  + subst s. inv CO; (eapply GO; [constructor | ]; apply rel_at; auto using code_same, after_seq).
  + subst s. inv CO. inv AF; [match goal with X: called _ _ _ |- _ => inversion X end | ]. eapply GO; [constructor | ]. apply rel_at; auto.
  + subst s. inv CO. inv AF; [match goal with X: called _ _ _ |- _ => inversion X end | ]. eapply GO; [constructor | ]. apply rel_at; auto. constructor.
  + subst s. inv CO. inv AF; [match goal with X: called _ _ _ |- _ => inversion X end | ]. eapply GO; [constructor | ]. apply rel_at; auto. constructor.
  + destruct R as (a3 & -> & R1). inv CO; (eapply ONE; [apply in_if; eassumption | reflexivity | eapply step_ifthenelse; [apply same_eval; eassumption | eassumption] | ];
    destruct b; apply rel_at; auto using code_same).
  + subst s. inv CO; (eapply GO; [constructor | ]; apply rel_at; auto using code_same, after_loop1).
  + match goal with X: _ \/ _ |- _ => rename X into OR end.
    assert (s1 = s) by (destruct OR; subst; auto). subst s1.
    assert (s0 = s) by (destruct OR; subst; inv CO; auto). subst s0.
    inv AF; [match goal with X: called _ _ _ |- _ => inversion X end | ]. eapply GO; [apply step_skip_or_continue_loop1; auto | ]. apply rel_at; auto using after_loop2.
  + subst s. inv CO. inv AF; [match goal with X: called _ _ _ |- _ => inversion X end | ]. eapply GO; [apply step_break_loop1 | ]. apply rel_at; auto. constructor.
  + subst s. inv CO. inv AF; [match goal with X: called _ _ _ |- _ => inversion X end | ]. eapply GO; [apply step_skip_loop2 | ]. apply rel_at; auto. constructor; auto.
  + subst s. inv CO. inv AF; [match goal with X: called _ _ _ |- _ => inversion X end | ]. eapply GO; [apply step_break_loop2 | ]. apply rel_at; auto. constructor.
  + subst s. inv CO. eapply GO; [apply step_return_0; eassumption | ]. apply rel_return. eapply calls_after; eauto.
  + destruct R as (a3 & -> & R1). inv CO. eapply ONE; [apply in_return; eassumption | reflexivity | eapply step_return_1; [apply same_eval; eassumption | eassumption | eassumption] | ].
    apply rel_return. eapply calls_after; eauto.
  + subst s. inv CO.
    match goal with X: Mem.free_list _ _ = Some ?m1 |- _ => assert (C: called (Returnstate Vundef k m1) k k' /\ is_call_cont k') end.
    { inv AF; try contradiction. split; auto. match goal with X: called _ _ _ |- _ => inv X; try contradiction; exact Logic.I end. }
    destruct C. eapply GO; [apply step_skip_call; eassumption | ]. apply rel_return. assumption.
  + destruct R as (a3 & -> & R1). pose proof (reads_type _ _ _ _ _ _ R1) as T.
    assert (Y: exists sl', s0 = Sswitch a3 sl' /\ codes f sl sl') by (inv CO; eauto using codes_same). destruct Y as (sl' & -> & CS).
    eapply ONE; [apply in_switch; eassumption | reflexivity | eapply step_switch; [apply same_eval; eassumption | eassumption] | ].
    apply rel_at; auto; [apply codes_seq, codes_select; assumption | apply after_switch; auto].
  + match goal with X: _ \/ _ |- _ => rename X into OR end.
    assert (s1 = s) by (destruct OR; subst; auto). subst s1.
    assert (s0 = s) by (destruct OR; subst; inv CO; auto). subst s0.
    inv AF; [match goal with X: called _ _ _ |- _ => inversion X end | ]. eapply GO; [apply step_skip_break_switch; auto | ]. apply rel_at; auto. constructor.
  + subst s. inv CO. inv AF; [match goal with X: called _ _ _ |- _ => inversion X end | ]. eapply GO; [apply step_continue_switch | ]. apply rel_at; auto. constructor.
  + subst s. inv CO; (eapply GO; [constructor | ]; apply rel_at; auto using code_same).
  + subst s. inv CO.
    match goal with X: find_label ?l (fn_body f) (call_cont k) = _ |- _ =>
      pose proof (code_label_at _ f l _ _ _ _ (tell_code f (fn_body f)) (after_call _ f _ _ (calls_after _ _ _ _ AF))) as Z; rewrite X in Z; destruct Z as (s1' & k1' & Z1 & Z2 & Z3) end.
    eapply GO; [apply step_goto; exact Z1 | apply rel_at; auto].
Qed.

Lemma step_related: forall s t s', loose_step ge s t s' -> forall q, related s q ->
  exists t' q', star loose_step tge q t' q' /\ related s' q'.
Proof.
  intros * H q R. inv R.
- eapply at_step; eauto.
- match goal with X: called _ k k' |- _ => apply (proj2 (positions_on _ _ _ H ltac:(discriminate))) in X; rename X into CA end.
  inversion H as [ | ? ? ? ? ? ? ST | ]; subst. unfold step2 in ST. inv ST.
  + match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => rename X into EN end.
    do 2 eexists. split; [apply star_one, step2_loose; apply step_internal_function; eapply entry_same; exact EN | ].
    apply rel_at; [ | apply tell_code | apply after_call; exact CA].
    inv EN. match goal with X: alloc_variables _ _ _ _ _ _ |- _ => rename X into AL end. split; [exact (Reach.names_alloc p (fun _ => true) _ _ _ _ AL) | ].
    destruct (alloc_vars _ _ _ _ _ _ AL) as (_ & _ & A3 & _). intros y b t0 Y. destruct (A3 _ _ _ Y) as [Z | [_ Z]]; [unfold empty_env in Z; rewrite PTree.gempty in Z; discriminate | exact Z].
  + do 2 eexists. split; [apply star_one, step2_loose; apply step_external_function; eapply external_call_symbols_preserved; [exact (Genv.senv_transf progmatch) | eassumption] | ].
    constructor. auto.
- match goal with X: called _ _ _ |- _ => rename X into CA end. inversion H as [ | | ? ? ? ? ? ST]; subst. unfold step2 in ST. inv ST.
  match type of H with loose_step _ (Returnstate _ (Kcall _ _ _ _ ?k1) _) _ _ => destruct (positions_step _ _ _ H (height k1)) as [ON _]; [intros K (v1 & m1 & E); inv E; simpl; lia | ] end.
  inv CA.
  + match goal with X: framed _ _ _ |- _ => rename X into FR end. do 2 eexists. split; [apply star_one, step2_loose; constructor | ]. apply rel_at; [exact FR | constructor | apply ON; auto].
  + match goal with X: framed _ _ _ |- _ => rename X into FR end. match goal with X: promised _ _ _ _ _ |- _ => rename X into PR end.
    match goal with X: run_to _ _ _ _ |- _ => apply run_to_runs in X; destruct X as (n & RN) end.
    assert (LN: forall n1 d b1 oz, entering ce defs 6 g n1 d = true -> nth_error args n1 = Some (Vptr b1 oz) -> Mem.valid_block m0 b1 -> left_null d b1 oz v m).
    { intros * EN NA VB. eapply (enter_right p (S n) n ltac:(lia)); [exact EN | | exact NA | exact VB | exact RN]. exact Logic.I. }
    assert (VI: exists i, v = Vint i).
    { destruct l as [ | a l]; [congruence | ]. destruct (PR a (or_introl eq_refl)) as (n1 & d & b1 & oz & EN & NA & VB & _). destruct (LN _ _ _ _ EN NA VB) as [X _]. exact X. }
    destruct VI as (i & ->).
    do 2 eexists. split; [ | apply rel_at; [exact FR | constructor | apply ON; [eassumption | auto]]].
    eapply star_left; [apply step2_loose; constructor | | reflexivity]. eapply star_left; [apply step2_loose; constructor | | reflexivity].
    eapply failure_run; [simpl; apply PTree.gss | assumption | ]. intros Z a I ge1 le1 CE.
    destruct (PR a I) as (n1 & d & b1 & oz & EN & NA & VB & PT & LV). destruct (LN _ _ _ _ EN NA VB) as [_ X]. split; [ | exact PT].
    eapply eval_Elvalue; [apply LV; exact CE | ]. destruct (typeof a); try discriminate PT. apply loads_null. apply X. exact Z.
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
  | Sassign _ _ | Sset _ _ | Sbuiltin _ _ _ _ | Sreturn _ => s' = s
  | Scall _ _ _ => s' = s \/ exists s2, s' = Ssequence s s2
  | Sifthenelse a _ _ => exists s1 s2, s' = Sifthenelse a s1 s2
  | Sswitch a _ => exists sl, s' = Sswitch a sl
  | _ => True
  end.

Inductive like : state -> state -> Prop :=
  | like_state: forall f f' s s' k k' e le m, begins s s' -> like (State f s k e le m) (State f' s' k' e le m)
  | like_call: forall fd args k k' m, like (Callstate fd args k m) (Callstate (fdef fd) args k' m)
  | like_return: forall v k k' m, (k = Kstop -> k' = Kstop) -> like (Returnstate v k m) (Returnstate v k' m).

Lemma code_begins: forall f s s', code f s s' -> begins s s'.
Proof. intros * C. inv C; simpl; eauto. destruct s'; simpl; eauto. Qed.

Lemma related_like: forall s q, related s q -> like s q.
Proof. intros * R. inv R; constructor; [eapply code_begins; eauto | ]. intros ->. match goal with X: called _ _ _ |- _ => inv X end. reflexivity. Qed.

(** Each run of the program is one of the new one. *)

Theorem told_covers: forall s0 t s, initial_state p s0 -> star loose_step ge s0 t s ->
  exists q0, initial_state (told_all p) q0 /\ exists t' q, star loose_step tge q0 t' q /\ like s q.
Proof.
  intros * I R. inv I. exists (Callstate (fdef f) nil Kstop m0). split.
- apply initial_state_intro with (b := b).
  + exact (Genv.init_mem_transf progmatch H).
  + change (Genv.find_symbol tge (prog_main p) = Some b). rewrite same_symbols. exact H0.
  + exact (Genv.find_funct_ptr_transf progmatch _ H1).
  + rewrite same_type. exact H2.
- destruct (star_related _ _ _ R (Callstate (fdef f) nil Kstop m0)) as (t' & q & S1 & R1); [constructor; constructor | ].
  exists t', q. split; auto. apply related_like; auto.
Qed.

End TOLD.
