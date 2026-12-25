(** * What the command-line tool computes

  [report] gives a verdict on each claim and on the program's entry point.
  [report_sound] says what it means when all of them are good. The tool is this
  function, extracted to OCaml, with a parser and a printer around it. *)

From compcert Require Import Coqlib Maps Errors AST Values Globalenvs Smallstep Ctypes Cop Clight.
From Verown Require Import Loose.
From Verown Require Import Ownership ClightMonitor Contract Checker Frames Escape Bodies Filling Inside Trust Leaks.
From Verown Require Promises Untouched Exact Texts Heap Freed Renewals Plain Jumps Copies Once.

Inductive verdict : Type :=
  | Good
  | NotDefined            (**r no function of that name has a body *)
  | ReturnsStructure      (**r not supported in a claim *)
  | WrongCount            (**r the claim has too few or too many parameters *)
  | IllFormed             (**r the claimed result refers to no fitting parameter *)
  | WrongType             (**r the entry point is not [int f(void)] *)
  | SameName              (**r two definitions have the same name *)
  | Rejected (e: error).

Definition of_answer (a: answer) : verdict :=
  match a with
  | Pass => Good
  | Fail e => Rejected e
  | Weaken _ _ | Arrived _ _ => Rejected (mk_error NoInvariant None penv_empty ledger_init)
  end.

Definition judge_claim (sp cl: spec) (p: program) (x: ident * fsig) : verdict :=
  match (prog_defmap p)!(fst x) with
  | Some (Gfun (Internal f)) =>
      let ml := sig_params (snd x) in
      let r := sig_result (snd x) in
      let lp := fst (enter_params ml ledger_init) in
      match sig_out (snd x) with
      | Some _ => ReturnsStructure
      | None =>
          if negb (Nat.eqb (length ml) (length (fn_params f))) then WrongCount
          else if negb (borrows_well ml r) then IllFormed
          else match strange_result sp cl f r lp with
          | Some s => Rejected (mk_error UnknownPointer (Some s) penv_empty ledger_init)
          | None => of_answer (check_body max_iterations sp cl (pointed cl p) f (pinned r lp)
                            (returns r (pinned r lp)) lp (snd (enter_params ml ledger_init)))
          end
      end
  | _ => NotDefined
  end.

(** CompCert's semantics gives a behavior only to a program whose entry point has type
  [int f(void)]. For any other, "no execution goes wrong" would be true and useless. *)

Definition judge_entry (sp cl: spec) (p: program) : verdict :=
  match (prog_defmap p)!(prog_main p) with
  | Some (Gfun (Internal f)) =>
      if type_eq (type_of_function f) (Tfunction nil type_int32s cc_default)
      then if unique_names p
           then of_answer (check_body max_iterations sp cl (pointed cl p) f None (fun _ _ => Pass) nil ledger_init)
           else SameName
      else WrongType
  | _ => NotDefined
  end.

Definition judge_claims (sp cl: spec) (p: program) : list (ident * verdict) :=
  map (fun x => (fst x, judge_claim sp cl p x)) (PTree.elements cl).

Definition is_good (v: verdict) : bool := match v with Good => true | _ => false end.

Definition all_good (l: list (ident * verdict)) : bool := forallb (fun x => is_good (snd x)) l.

Record result : Type := mk_result {
  on_claims : list (ident * verdict);
  on_entry : verdict
}.

Definition report (sp cl: spec) (p: program) : result :=
  mk_result (judge_claims sp cl p) (judge_entry sp cl p).

Definition accepted (r: result) : bool := all_good (on_claims r) && is_good (on_entry r).

(** ** Soundness *)

Lemma of_answer_good: forall a, is_good (of_answer a) = true -> passes a = true.
Proof. destruct a; simpl; auto. Qed.

Lemma judge_claim_good: forall sp cl p x, is_good (judge_claim sp cl p x) = true ->
  match (prog_defmap p)!(fst x) with
  | Some (Gfun (Internal f)) => check_claim max_iterations sp cl (pointed cl p) f (snd x)
  | _ => false
  end = true.
Proof.
  unfold judge_claim; intros sp cl p x G.
  destruct ((prog_defmap p)!(fst x)) as [[[f | ] | ] | ]; try discriminate G.
  unfold check_claim. destruct (sig_out (snd x)); [discriminate G | ].
  destruct (Nat.eqb _ _); [ | discriminate G]. destruct (borrows_well _ _); [ | discriminate G].
  simpl negb in G; cbv iota in G. destruct (strange_result _ _ _ _ _); [discriminate G | ].
  apply of_answer_good in G. rewrite G. reflexivity.
Qed.

Lemma report_checks: forall sp cl p,
  accepted (report sp cl p) = true -> check cl sp p = true.
Proof.
  unfold accepted, report; simpl; intros sp cl p G. apply andb_true_iff in G. destruct G as [G1 G2].
  assert (U: unique_names p = true).
  { unfold judge_entry in G2. destruct ((prog_defmap p)!(prog_main p)) as [[[f | ] | ] | ]; try discriminate G2.
    destruct (type_eq _ _); [ | discriminate G2]. destruct (unique_names p); [auto | discriminate G2]. }
  unfold check. apply andb_true_iff; split.
- unfold check_claims. rewrite U. apply forallb_forall; intros x IN. apply judge_claim_good.
  unfold all_good, judge_claims in G1. rewrite forallb_forall in G1.
  apply (G1 (fst x, judge_claim sp cl p x)). apply (in_map (fun x => (fst x, judge_claim sp cl p x))).
  exact IN.
- unfold judge_entry in G2.
  destruct ((prog_defmap p)!(prog_main p)) as [[[f | ] | ] | ]; try discriminate G2.
  destruct (type_eq _ _); [ | discriminate G2]. rewrite U in G2.
  apply of_answer_good in G2. exact G2.
Qed.

Theorem report_sound: forall sp cl p,
  accepted (report sp cl p) = true -> obeys sp p.
Proof. intros. apply (check_sound cl). apply report_checks; auto. Qed.

(** With [honest] primitives, an accepted program does not access the memory of a
  released resource: see [Escape]. *)

Theorem report_no_access: forall pk sp cl p f s k e le m E fl al rs L B b r,
  accepted (report sp cl p) = true -> honest sp p -> packs pk sp p ->
  observed pk sp p (State f s k e le m, mk_ghost (Followed E) fl al rs, L) B ->
  accesses (globalenv p) (State f s k e le m) b ->
  B b = Some r ->
  is_live (own L) r = true.
Proof. intros. eapply no_access_after_release with (cl := cl); eauto using report_checks. Qed.

(** What the tool prints about trusted functions: it lists [assumptions], and nothing else is
  assumed about what these functions do with pointers. Resources that the functions of [followed_in] leave in a
  variable are included. For this the tool also lists [fill_assumptions]: functions without a definition, whose
  new memory is assumed to be pointed to only from where their signatures say. *)

Theorem report_no_access_assuming: forall sp cl p f s k e le m E fl al rs L B b r,
  accepted (report sp cl p) = true ->
  (forall id fd sg, In (id, sg) (assumptions sp cl p) -> In (id, Gfun fd) (prog_defs p) ->
     honest_function (globalenv p) fd sg) ->
  (forall id fd x, In id (fill_assumptions sp cl p) -> In (id, Gfun fd) (prog_defs p) ->
     trust_table sp cl p id = Some x -> filling_function (globalenv p) fd x) ->
  observed (followed_in sp cl p) sp p (State f s k e le m, mk_ghost (Followed E) fl al rs, L) B ->
  accesses (globalenv p) (State f s k e le m) b ->
  B b = Some r ->
  is_live (own L) r = true.
Proof. intros. eapply report_no_access; eauto using followed_packs. eapply trust_sound; eauto. Qed.

(** In between, a resource that is live in the ledger is not released, by any function. *)

Theorem report_live_not_released: forall sp cl p,
  accepted (report sp cl p) = true ->
  (forall id fd sg, In (id, sg) (assumptions sp cl p) -> In (id, Gfun fd) (prog_defs p) ->
     honest_function (globalenv p) fd sg) ->
  (forall id fd x, In id (fill_assumptions sp cl p) -> In (id, Gfun fd) (prog_defs p) ->
     trust_table sp cl p id = Some x -> filling_function (globalenv p) fd x) ->
  forall f s k e le m E fl al rs L B f' s' k' e' le' m' E' fl' al' rs' L' B' b r,
  let ms := (State f s k e le m, mk_ghost (Followed E) fl al rs, L) in
  let ms' := (State f' s' k' e' le' m', mk_ghost (Followed E') fl' al' rs', L') in
  observed (followed_in sp cl p) sp p ms B -> later (followed_in sp cl p) sp p ms B ms' B' ->
  B b = Some r -> is_live (own L') r = true ->
  forall x kd q, Memory.Mem.perm m b x kd q -> Memory.Mem.perm m' b x kd q.
Proof.
  intros sp cl p A H F. intros. eapply live_not_released with (cl := cl); eauto using report_checks, followed_packs.
  eapply trust_sound; eauto.
Qed.

(** Some functions with an [overlap] parameter may only be proved careful for calls where this argument does not
  point into what they release. [report_touches_only_live] uses their signatures without [overlap], and says nothing
  about the other calls of these functions. *)

Definition listed (id: ident) (l: list ident) : bool := proj_sumbool (in_dec peq id l).

Definition space (l: list ident) (sp: spec) : spec :=
  match l with
  | nil => sp
  | _ => PTree.map (fun id sg => if listed id l then spaced sg else sg) sp
  end.

(** Another function can pass its own [overlap] argument to one of these. So the search goes on until it finds no more. *)

Fixpoint find_spaced (n: nat) (sp cl: spec) (p: program) (l: list ident) : list ident :=
  match n with
  | O => l
  | S n =>
      let sp' := space l sp in
      match filter (fun id => match sp'!id with
                    | Some sg => existsb (fun m => match m with POverlap => true | _ => false end) (sig_params sg)
                    | None => false end) (careless_in sp' cl p) with
      | nil => l
      | l' => find_spaced n sp cl p (l' ++ l)
      end
  end.

Definition only_spaced (sp cl: spec) (p: program) : list ident := find_spaced (S (length (prog_defs p))) sp cl p nil.

Definition spaced_spec (sp cl: spec) (p: program) : spec := space (only_spaced sp cl p) sp.

(** Which functions may return a pointer into an argument itself, such as [memcpy], also if this is the address of
  a variable. The user does not say this. It is assumed of functions without a body, and of those that cannot be proved
  not to. Then the proofs follow no variable that such a result may point into: see [gives_back]. Any choice is sound,
  because the theorems hold for all signatures. *)

Definition may_echo (sg: fsig) : bool :=
  match sig_result sg, sig_out sg with RBorrowOf _, None => negb (sig_echo sg) | _, _ => false end.

Definition with_echo (l: list ident) (sp: spec) : spec :=
  match l with
  | nil => sp
  | _ => PTree.map (fun id sg => if listed id l
                                 then mk_fsig_full (sig_params sg) (sig_result sg) (sig_out sg) true else sg) sp
  end.

Fixpoint find_echoes (n: nat) (sp cl: spec) (p: program) : spec :=
  match n with
  | O => sp
  | S n =>
      (* Finding the assumptions takes longer than this. *)
      if existsb (fun x => may_echo (snd x)) (PTree.elements sp) then
        match map fst (filter (fun x => may_echo (snd x)) (assumptions sp cl p)) with
        | nil => sp
        | l => find_echoes n (with_echo l sp) cl p
        end
      else sp
  end.

Definition echoing (sp cl: spec) (p: program) : spec :=
  let library := flat_map (fun x => match snd x, sp!(fst x) with
                                    | Gfun fd, Some sg => if is_library fd && may_echo sg then fst x :: nil else nil
                                    | _, _ => nil end) (prog_defs p) in
  find_echoes (S (length (prog_defs p))) (with_echo library sp) cl p.

(** The variables of [f] that are not followed for this reason only. *)

Definition not_followed (sp: spec) (f: function) : list ident :=
  let strict := PTree.map (fun _ sg => mk_fsig_out (sig_params sg) (sig_result sg) (sig_out sg)) sp in
  filter (fun id => negb (hidden_of sp f id) && hidden_of strict f id) (map fst (fn_vars f)).

(** Why it is one of them: a statement that fails if this function keeps its signature. *)

Definition explain_overlap (sp cl: spec) (p: program) (id: ident) : option statement :=
  explain_inside (space (remove peq id (only_spaced sp cl p)) sp) cl p id.

Definition all_assumptions (sp cl: spec) (p: program) : list (ident * fsig) :=
  match only_spaced sp cl p with
  | nil => assumptions sp cl p
  | _ => assumptions sp cl p ++ assumptions (spaced_spec sp cl p) cl p
  end.

Lemma spaced_get: forall sp cl p id sg, sp!id = Some sg ->
  (spaced_spec sp cl p)!id = Some sg \/ In id (only_spaced sp cl p) /\ (spaced_spec sp cl p)!id = Some (spaced sg).
Proof.
  unfold spaced_spec, space; intros sp cl p id sg X. destruct (only_spaced sp cl p) as [ | i l]; auto.
  rewrite PTree.gmap, X. simpl option_map. unfold listed. destruct (in_dec peq id (i :: l)); auto.
Qed.

Lemma all_assumed: forall sp cl p x, In x (assumptions sp cl p) \/ In x (assumptions (spaced_spec sp cl p) cl p) ->
  In x (all_assumptions sp cl p).
Proof.
  unfold all_assumptions, spaced_spec, space; intros sp cl p x I. destruct (only_spaced sp cl p); [tauto | ].
  apply in_app_iff. exact I.
Qed.

(** While a call of a trusted function runs, it and the functions it calls touch the memory of
  a resource only if it was live when the call began, and has not been released since. The
  tool lists [careless_in]: the functions that are assumed to be careful, not proved. It also lists [only_spaced], and
  [unsettled_in]: the functions that are assumed to leave valid pointers behind. *)

Theorem report_touches_only_live: forall sp cl p,
  accepted (report sp cl p) = true ->
  (forall id fd sg, In (id, sg) (all_assumptions sp cl p) -> In (id, Gfun fd) (prog_defs p) ->
     honest_function (globalenv p) fd sg) ->
  (forall id fd x, In id (careless_in (spaced_spec sp cl p) cl p) -> In (id, Gfun fd) (prog_defs p) ->
     trust_table (spaced_spec sp cl p) cl p id = Some x ->
     careful_function (trust_table (spaced_spec sp cl p) cl p) p fd x) ->
  (forall id fd x, In id (unsettled_in (spaced_spec sp cl p) cl p) -> In (id, Gfun fd) (prog_defs p) ->
     trust_table (spaced_spec sp cl p) cl p id = Some x -> settled_function p fd x) ->
  (forall id fd x, In id (fill_assumptions sp cl p) -> In (id, Gfun fd) (prog_defs p) ->
     trust_table sp cl p id = Some x -> filling_function (globalenv p) fd x) ->
  forall f optid a al k e le m E fl al0 rs L B sg t fd vargs s b r,
  let k' := Kcall optid f e le k in
  observed (followed_in sp cl p) sp p (State f (Scall optid a al) k e le m, mk_ghost (Followed E) fl al0 rs, L) B ->
  callee sp e a = Some sg ->
  loose_step (globalenv p) (State f (Scall optid a al) k e le m) t (Callstate fd vargs k' m) ->
  run_to (globalenv p) k' (Callstate fd vargs k' m) s ->
  (forall id ty, a = Evar id ty -> In id (only_spaced sp cl p) -> spaced_out B sg vargs m) ->
  touches (trust_table (spaced_spec sp cl p) cl p) p s b -> B b = Some r ->
  is_live (own L) r = true /\ kept m (mem_of s) b.
Proof.
  intros sp cl p A H C SE F. intros.
  assert (HA1: forall id fd sg, In (id, sg) (assumptions sp cl p) -> In (id, Gfun fd) (prog_defs p) ->
    honest_function (globalenv p) fd sg) by (intros; eapply H; eauto using all_assumed).
  assert (HA2: forall id fd sg, In (id, sg) (assumptions (spaced_spec sp cl p) cl p) -> In (id, Gfun fd) (prog_defs p) ->
    honest_function (globalenv p) fd sg) by (intros; eapply H; eauto using all_assumed).
  eapply touches_only_live with (cl := cl) (some := fun id => In id (only_spaced sp cl p));
    eauto using report_checks, followed_packs.
  - eapply trust_sound; eauto.
  - intros id fd0 sg0 X IN. destruct (spaced_get _ cl p _ _ X) as [Y | [I Y]]; [left | right; split; auto];
    eapply trust_careful; eauto.
Qed.

(** ** Functions that get a container

  A claim such as [fill(update v, untracked n)] is about the address of a variable of the caller. The monitor cannot
  follow this variable into the function. So for the monitor these functions are primitives, and [report] gets their
  claims among the trusted signatures [sp]. But nothing is trusted: everything that would be assumed of
  such a function has to be proved, or the claim is rejected. *)

Inductive container_verdict : Type :=
  | Proved
  | ProvedByRun                         (**r what it does with its own resources follows from its run: see [Exact.stays_inside] *)
  | NoBody
  | OtherCount                          (**r of parameters *)
  | KeepsCopy (r: Trust.reason)         (**r it may keep a copy of a pointer, or release too much *)
  | UsesReleased (s: option statement)  (**r it may use what is not given to it, or was released *)
  | LosesTrack (s: option statement)    (**r it may leave new memory where its signature does not say *)
  | MayNotRelease                       (**r what its signature says that it releases or gives back *)
  | OwnFault (e: error).                (**r it does not respect the ownership of what it does not get from its caller *)

(** It is proved to release, give back or store what its signature says. *)

Definition keeps_word (sp cl: spec) (p: program) (id: ident) (sg: fsig) : bool :=
  fits_result sg
  && negb (keeps_one (sig_result sg) 0 (sig_params sg))
  && (negb (renews sg) || listed id (Renewals.renewed_in sp cl p))
  && forallb (fun x => negb (Pos.eqb (fst x) id)
       || forallb (fun d => match snd d with Some pr => match Promises.needs pr with nil => true | _ => false end
                                        | None => false end) (snd x)) (Promises.delivery sp p).

Definition judge_containers (sp cl: spec) (p: program) (l: list ident) : list (ident * container_verdict) :=
  match l with nil => nil | _ =>
  let spaced := spaced_spec sp cl p in
  let assumed := map fst (all_assumptions sp cl p) in
  let overlapped := only_spaced sp cl p in
  let careless := overlapped ++ careless_in spaced cl p in
  let unsettled := unsettled_in spaced cl p in
  let loose := fill_assumptions sp cl p in
  let fol := followed_in sp cl p in
  map (fun id => (id,
    match sp!id, (prog_defmap p)!id with
    | Some sg, Some (Gfun (Internal f)) =>
        if negb (Nat.eqb (length (sig_params sg)) (length (fn_params f))) then OtherCount
        else if listed id assumed then KeepsCopy (explain sp cl p id)
        else if listed id careless || listed id unsettled then
          UsesReleased (if listed id overlapped then explain_overlap sp cl p id else explain_inside spaced cl p id)
        else if listed id loose
                || (match sig_result sg, sig_out sg with ROwned, Some _ => negb (fol id) | _, _ => false end)
             then LosesTrack (explain_filling sp cl p id)
        else if negb (keeps_word sp cl p id sg) then MayNotRelease
        else match check_own max_iterations sp cl (pointed cl p) f sg with
             | Pass => Proved
             | Fail e => if Exact.stays_inside p id then ProvedByRun else OwnFault e
             | _ => OwnFault (mk_error NoInvariant None penv_empty ledger_init)
             end
    | _, _ => NoBody
    end)) l
  end.

Definition all_proved (l: list (ident * container_verdict)) : bool :=
  forallb (fun x => match snd x with Proved | ProvedByRun => true | _ => false end) l.

(** None of these functions is in a list of functions that the theorems above assume something about. So
  they hold without assuming anything of these functions. And they mind their own resources, in every call.

  The check of these is about signatures, and fails for a function that copies a container and then uses both copies. This is right if the elements
  are inside the structure, but the signatures do not say whether they are. If the function has no parameters, its run may show it. If no call of it gets to a
  function without a body, there is no [malloc] and no [free], so there are no resources of its own that it could use wrongly: see [run_stays_inside]. *)

Theorem containers_proved: forall sp cl p l,
  accepted (report sp cl p) = true -> all_proved (judge_containers sp cl p l) = true ->
  forall id, In id l ->
  (forall sg, ~ In (id, sg) (all_assumptions sp cl p)) /\ ~ In id (only_spaced sp cl p)
  /\ ~ In id (careless_in (spaced_spec sp cl p) cl p) /\ ~ In id (unsettled_in (spaced_spec sp cl p) cl p) /\ ~ In id (fill_assumptions sp cl p)
  /\ exists sg f, sp!id = Some sg /\ (prog_defmap p)!id = Some (Gfun (Internal f))
     /\ (sig_result sg = ROwned -> sig_out sg <> None -> followed_in sp cl p id = true)
     /\ (minds_its_own sp p f \/ Exact.stays_inside p id = true)
     /\ (renews sg = true -> In id (Renewals.renewed_in sp cl p))
     /\ (forall ds d o, In (id, ds) (Promises.delivery sp p) -> In (d, o) ds ->
           exists pr, o = Some pr /\ Promises.needs pr = nil).
Proof.
  intros sp cl p l A G id I.
  assert (CC: check_claims max_iterations sp cl p = true).
  { apply report_checks in A. unfold check in A. apply andb_true_iff in A. tauto. }
  assert (NL: forall l, listed id l = false -> ~ In id l).
  { unfold listed; intros l0 X Y. destruct (in_dec peq id l0); [discriminate | contradiction]. }
  unfold all_proved in G. rewrite forallb_forall in G. unfold judge_containers in G.
  destruct l as [ | i0 l0]; [contradiction | ]. cbv zeta in G.
  specialize (G _ (in_map _ _ _ I)). cbn [snd] in G.
  destruct (sp!id) as [sg | ] eqn:SP; [ | discriminate].
  destruct ((prog_defmap p)!id) as [[[f | ] | ] | ] eqn:D; try discriminate.
  destruct (Nat.eqb _ _); [ | discriminate].
  destruct (listed id (map fst _)) eqn:L1; [discriminate | ].
  destruct (listed id (_ ++ _) || _) eqn:L2; [discriminate | ]. apply orb_false_iff in L2. destruct L2 as [L2 L3].
  destruct (listed id (fill_assumptions sp cl p) || _) eqn:L4; [discriminate | ]. apply orb_false_iff in L4. destruct L4 as [L4 L5].
  split. { intros sg0 X. apply (NL _ L1). apply (in_map fst) in X. exact X. }
  assert (N2: ~ In id (only_spaced sp cl p ++ careless_in (spaced_spec sp cl p) cl p)) by auto.
  rewrite in_app_iff in N2.
  split; [tauto | ]. split; [tauto | ]. split; [auto | ]. split; [auto | ]. exists sg, f. split; auto. split; auto. split.
- intros RO SO. rewrite RO in L5. destruct (sig_out sg); [ | congruence]. apply negb_false_iff in L5. exact L5.
- destruct (keeps_word sp cl p id sg) eqn:KW; [ | discriminate]. simpl negb in G. cbv iota in G.
  split.
  { destruct (check_own max_iterations sp cl (pointed cl p) f sg) eqn:CO; try discriminate G.
    - left. eapply check_own_sound; eauto. rewrite CO. reflexivity.
    - right. destruct (Exact.stays_inside p id); [reflexivity | discriminate G]. }
  clear G.
  unfold keeps_word in KW. apply andb_true_iff in KW. destruct KW as [KW K3].
  apply andb_true_iff in KW. destruct KW as [_ K2]. split.
  + intros RN. rewrite RN in K2. simpl in K2. unfold listed in K2. eapply proj_sumbool_true; eauto.
  + intros ds d o ID IO. rewrite forallb_forall in K3. specialize (K3 _ ID). simpl in K3.
    rewrite Pos.eqb_refl in K3. simpl in K3. rewrite forallb_forall in K3. specialize (K3 _ IO). simpl in K3.
    destruct o as [pr | ]; [ | discriminate]. exists pr. split; auto. destruct (Promises.needs pr); auto. discriminate.
Qed.

(** For the second case: in no run of the program does a call of such a function get to a function without a body, or to one that the compiler has built in. *)

Theorem run_stays_inside: forall p id, Exact.stays_inside p id = true ->
  exists f, (prog_defmap p)!id = Some (Gfun (Internal f)) /\ fn_params f = nil /\
  forall s0 t0 args k m n r, initial_state p s0 -> star loose_step (globalenv p) s0 t0 (Callstate (Internal f) args k m) ->
  is_call_cont k -> Runs.runs (globalenv p) k n (Callstate (Internal f) args k m) r -> ~ Exact.goes_outside r.
Proof.
  intros p id H. destruct (Exact.stays_inside_right p id H) as (f & D & NP & R). exists f. split; auto. split; auto.
  intros * IS S0 KK RU.
  assert (UP: Exact.symbols_valid p m).
  { intros x b F. destruct (Texts.star_runs_older p _ _ _ S0) as [V _]. apply V. inv IS. eapply Genv.find_symbol_not_fresh; eauto. }
  destruct args as [ | v args]; [exact (R _ _ _ _ KK UP RU) | ]. inv RU; [exact (fun X => X) | ].
  match goal with X: loose_step _ _ _ _ |- _ => inv_loose X end.
  match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end.
  match goal with X: bind_parameter_temps _ _ _ = Some _ |- _ => rewrite NP in X; discriminate X end.
Qed.

(** ** Leaks

  These do not count for [accepted]: a program that leaks respects the discipline. *)

Definition leaks_of_claim (w: option insight) (sp cl: spec) (p: program) (x: ident * fsig) : finding :=
  match (prog_defmap p)!(fst x) with
  | Some (Gfun (Internal f)) => walk_claim w sp cl (pointed cl p) f (snd x)
  | _ => Leaky (mk_leak NotFollowed None None)
  end.

Definition leaks_of_entry (w: option insight) (sp cl: spec) (p: program) : finding :=
  match (prog_defmap p)!(prog_main p) with
  | Some (Gfun (Internal f)) => walk_main w sp cl (pointed cl p) f
  | _ => Leaky (mk_leak NotFollowed None None)
  end.

(** Whether a function that gets a container leaks what it does not get from its caller. *)

Definition leaks_of_container (sp cl: spec) (p: program) (id: ident) : finding :=
  match sp!id, (prog_defmap p)!id with
  | Some sg, Some (Gfun (Internal f)) => walk_own sp cl (pointed cl p) f sg
  | _, _ => Leaky (mk_leak NotFollowed None None)
  end.

Record leak_report : Type := mk_leak_report {
  in_claims : list (ident * finding);
  in_entry : finding
}.

Definition leaks_of_claims (w: option insight) (sp cl: spec) (p: program) : list (ident * finding) :=
  map (fun x => (fst x, leaks_of_claim w sp cl p x)) (PTree.elements cl).

Definition find_leaks (sp cl: spec) (p: program) : leak_report :=
  let w := Some (Untouched.insight_of sp p) in
  mk_leak_report (leaks_of_claims w sp cl p) (leaks_of_entry w sp cl p).

Definition leak_free (r: leak_report) : bool :=
  forallb (fun x => is_fine (snd x)) (in_claims r) && is_fine (in_entry r).

(** The trusted functions of the program that promise to return a pointer they were given to
  own. That they do is assumed: see [gives_back]. *)

Definition promising (sp: spec) (p: program) : list ident :=
  map fst (filter (fun x => match sig_result (snd x), sig_out (snd x), (prog_defmap p)!(fst x) with
                            | RMoveOf _, None, Some (Gfun _) => fits_result (snd x)
                            | _, _, _ => false
                            end) (PTree.elements sp)).

(** The trusted functions of the program that change what a variable owns. [renewed_in] lists those that are proved to
  release what they replace: see [Renewals]. For the others this is assumed. *)

Definition updating (sp: spec) (p: program) : list ident :=
  map fst (filter (fun x => renews (snd x)
                            && match (prog_defmap p)!(fst x) with Some (Gfun _) => true | _ => false end)
                  (PTree.elements sp)).

(** The trusted functions of the program that leave something new inside a structure. The theorems
  learn where a new resource is from the pointer that is returned, or, for the functions of [followed_in], from the
  variable that they fill. For the others, [report_no_access], [report_live_not_released] and
  [report_touches_only_live] say nothing about these resources. *)

Definition packing (sp: spec) (p: program) : list ident :=
  map fst (filter (fun x => match sig_result (snd x), sig_out (snd x), (prog_defmap p)!(fst x) with
                            | ROwned, Some _, Some (Gfun _) => true
                            | _, _, _ => false end)
                  (PTree.elements sp)).

(** Do any functions without a body, other than [malloc], return new resources? What
  [everything_freed] says is only about [malloc]. *)

Definition other_sources (sp: spec) (p: program) : bool :=
  existsb (fun x => match sig_result (snd x), (prog_defmap p)!(fst x) with
                    | ROwned, Some (Gfun (External EF_malloc _ _ _)) => false
                    | ROwned, Some (Gfun (External _ _ _ _)) => true
                    | _, _ => false
                    end) (PTree.elements sp).

Lemma report_claims_fine: forall w sp cl p,
  accepted (report sp cl p) = true ->
  forallb (fun x => is_fine (snd x)) (leaks_of_claims w sp cl p) = true -> claims_fine w sp cl p = true.
Proof.
  intros w sp cl p A F1. apply report_checks in A. unfold check, check_claims in A.
  apply andb_true_iff in A. destruct A as [A _]. apply andb_true_iff in A. destruct A as [_ A].
  rewrite forallb_forall in A. rewrite forallb_forall in F1.
  apply forallb_forall. intros x IN. specialize (A x IN).
  specialize (F1 _ (in_map (fun x => (fst x, leaks_of_claim w sp cl p x)) _ _ IN)). simpl in F1.
  unfold leaks_of_claim in F1. destruct x as [id sg]; simpl in *. revert A F1.
  destruct ((prog_defmap p)!id) as [[[f | ] | ] | ]; try discriminate. intros A F1.
  rewrite F1. unfold check_claim in A. rewrite !andb_true_iff in A. simpl. tauto.
Qed.

Lemma report_leak_free: forall sp cl p,
  accepted (report sp cl p) = true -> leak_free (find_leaks sp cl p) = true ->
  no_leaks (Some (Untouched.insight_of sp p)) sp cl p = true.
Proof.
  intros sp cl p A F. unfold leak_free in F. apply andb_true_iff in F. destruct F as [F1 F2].
  unfold no_leaks. apply andb_true_iff; split; [apply report_claims_fine; auto | ].
  unfold find_leaks in F2. cbn [in_entry] in F2. unfold leaks_of_entry in F2. revert F2. destruct ((prog_defmap p)!(prog_main p)) as [[[f | ] | ] | ];
  auto; discriminate.
Qed.

(** An accepted program in which the tool finds no leak: whenever [main] returns, the
  resource of every block that a trusted function returned as a new resource, or that one of [followed_in]
  left in a variable, has been released, or given to a trusted function whose signature does not say that it comes back. *)

Theorem report_no_leaks: forall sp cl p,
  accepted (report sp cl p) = true -> leak_free (find_leaks sp cl p) = true ->
  (forall id fd sg, In (id, sg) (assumptions sp cl p) -> In (id, Gfun fd) (prog_defs p) ->
     honest_function (globalenv p) fd sg) ->
  (forall id fd x, In id (fill_assumptions sp cl p) -> In (id, Gfun fd) (prog_defs p) ->
     trust_table sp cl p id = Some x -> filling_function (globalenv p) fd x) ->
  gives_back (followed_in sp cl p) sp p ->
  forall s0 t v m, initial_state p s0 -> star loose_step (globalenv p) s0 t (Returnstate v Kstop m) ->
  exists g L B G, observed_giving (followed_in sp cl p) sp p (Returnstate v Kstop m, g, L) B G
    /\ (forall b r, B b = Some r -> released L r \/ G r)
    /\ (keepers sp = nil -> forall b r, B b = Some r -> released L r).
Proof.
  intros * A F HF FF GB * I ST. eapply runs_without_leaks; eauto using report_checks, report_leak_free.
  intros i E. inv E. eapply Untouched.insight_right; eauto using report_checks, followed_packs, trust_sound.
Qed.

(** The same for each call of a function that gets a container: when it returns, whatever its arguments and the memory
  are, it has released what trusted functions returned to it as new, or given it to a trusted function that keeps it, or
  returns it, if its claim says so. [keepers] lists the trusted functions that keep something. *)

Theorem container_no_leaks: forall sp cl p l,
  accepted (report sp cl p) = true -> all_proved (judge_containers sp cl p l) = true ->
  forallb (fun x => is_fine (snd x)) (leaks_of_claims None sp cl p) = true ->
  forall id, In (id, Proved) (judge_containers sp cl p l) -> leaks_of_container sp cl p id = Fine ->
  exists sg f, sp!id = Some sg /\ (prog_defmap p)!id = Some (Gfun (Internal f))
  /\ ((forall k, is_call_cont k -> gives_back_in (own_sees (followed_in sp cl p) sp p f k)) ->
     forall k vargs m v m', is_call_cont k ->
     call_run (globalenv p) k (Callstate (Internal f) vargs k m) (Returnstate v k m') ->
     exists g L B G, own_giving (followed_in sp cl p) sp p f k (Returnstate v k m', g, L) B G
       /\ (forall b r, B b = Some r -> released L r \/ G r
             \/ (own_result sg = ROwned /\ exists h o, ClightMonitor.result g = Some h /\ owner L h r /\ v = Vptr b o))
       /\ (keepers sp = nil -> forall r, ~ G r)).
Proof.
  intros sp cl p l A G F id I LK.
  assert (CC: check_claims max_iterations sp cl p = true).
  { apply report_checks in A. unfold check in A. apply andb_true_iff in A. tauto. }
  pose proof (report_claims_fine _ _ _ _ A F) as CF.
  unfold leaks_of_container in LK. destruct (sp!id) as [sg | ] eqn:SP; [ | discriminate].
  destruct ((prog_defmap p)!id) as [[[f | ] | ] | ] eqn:D; try discriminate.
  exists sg, f. split; auto. split; auto. intros GB. eapply call_without_leaks; eauto.
  unfold judge_containers in I. destruct l as [ | i0 l0]; [contradiction | ]. cbv zeta in I.
  apply in_map_iff in I. clear G. destruct I as (id1 & G & _). injection G as -> G. rewrite SP, D in G.
  repeat match type of G with (if ?x then _ else _) = _ => destruct x; try discriminate G end.
  destruct (check_own max_iterations sp cl (pointed cl p) f sg); try discriminate G; [reflexivity | ].
  destruct (Exact.stays_inside p id); discriminate G.
Qed.

(** *** Reports that are wrong

  The search for leaks follows the ledger, so it does not know that a function returned [NULL], or left nothing in a structure. [Freed]
  follows memory. If it proves that a call of a function always frees what [malloc] returns to it, then a report about this function is wrong,
  if its resources come from [malloc]. The rest of this section decides that. A resource can also come from a function without a body like [fopen],
  or from a pool that the program has itself, and [Freed] does not know about these.

  So [comes_from_malloc] looks at every trusted function that can be called and that has a new resource as its result. It must be one of these, or [no_pools] applies:
  - [malloc];
  - a function with a body that leaves a block of [malloc] where its result is, by [Freed];
  - a function with a body that, like everything it calls, has no pointers except those from [malloc] or its caller: see [no_other_pointers]. *)

(** A function without a body whose result is no resource. [realloc] can return a new one, although its signature says that it returns the one that it got. *)

Definition gives_nothing (sg: fsig) : bool :=
  match sig_result sg with RNone | RBorrowOf _ => true | ROwned | RMoveOf _ => false end.

Section NO_OTHER_POINTERS.

Variable p: program.
Variable sp: spec.
Variable local: ident -> bool.

Definition function_type (ty: type) : bool :=
  match ty with Tfunction _ _ _ | Tpointer (Tfunction _ _ _) _ => true | _ => false end.

Definition plain_type (ty: type) : bool :=
  match ty with Tvoid | Tint _ _ _ | Tlong _ _ | Tfloat _ _ => true | _ => function_type ty end.

(** Something in a local variable. *)

Fixpoint inside_local (a: expr) : bool :=
  match a with
  | Evar x _ => local x
  | Efield a _ _ => inside_local a
  | Ederef (Eaddrof a _) _ => inside_local a
  | _ => false
  end.

(** Like the text of a string literal. *)

Definition constant (x: ident) : bool :=
  negb (local x) && match (prog_defmap p)!x with Some (Gvar v) => gvar_readonly v | _ => false end.

(** The value is no pointer to an object, or it is null, or a variable of the function has it already,
  or it points to a variable of the function or to a constant. *)

Fixpoint nothing_new (a: expr) : bool :=
  match a with
  | Econst_int _ _ | Econst_long _ _ | Econst_float _ _ | Econst_single _ _ | Esizeof _ _ | Ealignof _ _ | Etempvar _ _ => true
  | Ecast a _ => nothing_new a
  | Eunop _ a _ => nothing_new a
  | Ebinop _ a1 a2 ty => negb (is_pointer ty) && nothing_new a1 && nothing_new a2
  | Eaddrof a _ => inside_local a
  | Evar x (Tarray _ _ _) => inside_local a || constant x
  | Evar _ ty | Efield _ _ ty | Ederef _ ty => inside_local a || plain_type ty
  end.

(** A function without a body returns no pointer, or its signature says that the pointer is not to a new resource. Those with a variable
  number of arguments are like [printf]: they do not store pointers. Neither do the others, except for those like [memcpy] with parameters
  of type [void *]: so only parameters like [FILE *] can get any pointer. *)

Fixpoint fine_arguments (al: list expr) (tys: list type) : bool :=
  match al, tys with
  | a :: al, ty :: tys =>
      (nothing_new a || match ty with Tpointer (Tstruct _ _) _ => true | _ => false end) && fine_arguments al tys
  | _, _ => forallb nothing_new al
  end.

Definition call_brings_nothing (a: expr) (al: list expr) : bool :=
  match classify_fun (typeof a) with
  | fun_case_f tys res cc =>
      let args := forallb nothing_new al in
      match a with
      | Evar g (Tfunction _ _ _) =>
          negb (local g) &&
          match (prog_defmap p)!g with
          | Some (Gfun (Internal _)) => args
          | Some (Gfun (External EF_malloc _ _ _)) => true
          | Some (Gfun (External _ _ _ _)) =>
              (plain_type res || match sp!g with Some sg => gives_nothing sg | None => false end)
              && (fine_arguments al tys || match cc_vararg cc with Some _ => true | None => false end)
          | _ => false end
      | _ => plain_type res && args end
  | _ => false
  end.

Fixpoint brings_nothing (s: statement) : bool :=
  match s with
  | Sskip | Sbreak | Scontinue | Sreturn None => true
  | Sassign _ a | Sset _ a | Sreturn (Some a) => nothing_new a
  | Scall _ a al => call_brings_nothing a al
  | Ssequence s1 s2 | Sloop s1 s2 => brings_nothing s1 && brings_nothing s2
  | Sifthenelse _ s1 s2 => brings_nothing s1 && brings_nothing s2
  | Sswitch _ sl => all_bring_nothing sl
  | _ => false
  end
with all_bring_nothing (sl: labeled_statements) : bool :=
  match sl with LSnil => true | LScons _ s sl => brings_nothing s && all_bring_nothing sl end.

End NO_OTHER_POINTERS.

(** Everything that a function mentions, and what that mentions. *)

Fixpoint names_in (a: expr) : list ident :=
  match a with
  | Evar x _ => x :: nil
  | Ecast a _ | Eunop _ a _ | Eaddrof a _ | Ederef a _ | Efield a _ _ => names_in a
  | Ebinop _ a1 a2 _ => names_in a1 ++ names_in a2
  | _ => nil
  end.

Fixpoint names_of (s: statement) : list ident :=
  match s with
  | Sassign a1 a2 => names_in a1 ++ names_in a2
  | Sset _ a | Sreturn (Some a) => names_in a
  | Scall _ a al => names_in a ++ flat_map names_in al
  | Sbuiltin _ _ _ al => flat_map names_in al
  | Ssequence s1 s2 | Sloop s1 s2 => names_of s1 ++ names_of s2
  | Sifthenelse a s1 s2 => names_in a ++ names_of s1 ++ names_of s2
  | Sswitch a sl => names_in a ++ names_of_cases sl
  | Slabel _ s => names_of s
  | _ => nil
  end
with names_of_cases (sl: labeled_statements) : list ident :=
  match sl with LSnil => nil | LScons _ s sl => names_of s ++ names_of_cases sl end.

Definition addresses_in (l: list init_data) : list ident :=
  flat_map (fun x => match x with Init_addrof id _ => id :: nil | _ => nil end) l.

Definition mentioned (p: program) (id: ident) : list ident :=
  match (prog_defmap p)!id with
  | Some (Gfun (Internal f)) => names_of (fn_body f)
  | Some (Gvar v) => addresses_in (gvar_init v)
  | _ => nil
  end.

Fixpoint all_mentioned (n: nat) (p: program) (l: list ident) (seen: PTree.t unit) : PTree.t unit :=
  match n with
  | O => seen
  | S n =>
      let new := filter (fun id => match seen!id with Some _ => false | None => true end) (nodup peq l) in
      match new with
      | nil => seen
      | _ => all_mentioned n p (flat_map (mentioned p) new) (fold_left (fun t id => PTree.set id tt t) new seen)
      end
  end.

Definition no_other_pointers (sp: spec) (p: program) (id: ident) : bool :=
  forallb (fun x => match (prog_defmap p)!(fst x) with
                    | Some (Gfun (Internal f)) => brings_nothing p sp (Promises.declared f) (fn_body f)
                    | _ => true end)
    (PTree.elements (all_mentioned (S (length (prog_defs p))) p (id :: nil) (PTree.empty _))).

(** Or the function has no parameters, and nothing that it calls gets at a pool: such a pool would be in a global variable, or a function without a
  body would give a pointer to it. [no_pools] says that nothing in the list uses such a variable, except as the argument of a function without a body,
  like [stderr], that the functions without a body give no resources, and that functions called through a pointer return no pointer.
  The function can also have a pool in its own variables. So each function that gives a new resource must leave it in a structure, and get no other
  pointer than that to the structure. *)

Definition holds_pool (p: program) (x: ident) : bool :=
  match (prog_defmap p)!x with
  | Some (Gvar v) => negb (gvar_readonly v || plain_type (gvar_info v))
  | _ => false end.

Definition without_body (p: program) (a: expr) : bool :=
  match a with
  | Evar g _ => match (prog_defmap p)!g with Some (Gfun (External _ _ _ _)) => true | _ => false end
  | _ => false end.

Definition stream (a: expr) : bool := match a with Evar _ (Tpointer (Tstruct _ _) _) => true | _ => false end.

Fixpoint uses_no_pools (p: program) (local: ident -> bool) (s: statement) : bool :=
  let fine a := forallb (fun x => local x || negb (holds_pool p x)) (names_in a) in
  match s with
  | Sassign a1 a2 => fine a1 && fine a2
  | Sset _ a | Sreturn (Some a) => fine a
  | Scall _ a al =>
      match a with
      | Evar _ (Tfunction _ _ _) => true
      | _ => match classify_fun (typeof a) with fun_case_f _ res _ => plain_type res | _ => false end end
      && fine a && forallb (fun a1 => fine a1 || without_body p a && stream a1) al
  | Sbuiltin _ _ _ al => forallb fine al
  | Ssequence s1 s2 | Sloop s1 s2 => uses_no_pools p local s1 && uses_no_pools p local s2
  | Sifthenelse a s1 s2 => fine a && uses_no_pools p local s1 && uses_no_pools p local s2
  | Sswitch a sl => fine a && cases_use_no_pools p local sl
  | Slabel _ s => uses_no_pools p local s
  | _ => true
  end
with cases_use_no_pools (p: program) (local: ident -> bool) (sl: labeled_statements) : bool :=
  match sl with LSnil => true | LScons _ s sl => uses_no_pools p local s && cases_use_no_pools p local sl end.

Definition fills_only (i: nat) (params: list (ident * type)) : bool :=
  forallb (fun j => Nat.eqb i j || match nth_error params j with Some (_, ty) => plain_type ty | None => true end) (seq 0 (length params)).

Definition no_pools (sp: spec) (p: program) (l: list ident) : bool :=
  forallb (fun g => match (prog_defmap p)!g with
    | Some (Gfun (Internal f)) =>
        uses_no_pools p (Promises.declared f) (fn_body f)
        && match sp!g with
           | Some sg => match sig_result sg, sig_out sg with
                        | ROwned, Some i => fills_only i (fn_params f)
                        | ROwned, None => false
                        | _, _ => true end
           | None => true end
    | Some (Gfun (External EF_malloc _ _ _)) => true
    | Some (Gfun (External _ _ res _)) =>
        match sp!g with
        | Some sg => gives_nothing sg
        | None => plain_type res end
    | _ => true end) l.

(** Nothing in the list gets at a pool of the program, or gets a pointer from a function without a body other than [malloc]. *)

Definition touches_no_pool (sp: spec) (p: program) (l: list ident) : bool :=
  forallb (fun g => match (prog_defmap p)!g with
    | Some (Gfun (Internal f)) => uses_no_pools p (Promises.declared f) (fn_body f)
    | Some (Gfun (External EF_malloc _ _ _)) => true
    | Some (Gfun (External _ _ res _)) => match sp!g with Some sg => gives_nothing sg | None => plain_type res end
    | _ => true end) l.

(** That [Freed] follows a block from [malloc] to the result does not say that the result is always such a block. So the function must not get at
  a pool, either. *)

Definition comes_from_malloc (sp: spec) (p: program) (t: Freed.fates) (id: ident) : bool :=
  let reached := all_mentioned (S (length (prog_defs p))) p (id :: nil) (PTree.empty _) in
  let l := map fst (PTree.elements reached) in
  let clean := touches_no_pool sp p l in
  match (prog_defmap p)!id with Some (Gfun (Internal f)) => Nat.eqb (length (fn_params f)) 0 && no_pools sp p l | _ => false end
  || forallb (fun g =>
    match sp!g, (prog_defmap p)!g with
    | Some sg, Some (Gfun fd) =>
        match sig_result sg, fd with
        | ROwned, External EF_malloc _ _ _ => true
        | ROwned, Internal _ =>
            (clean || touches_no_pool sp p (map fst (PTree.elements (all_mentioned (S (length (prog_defs p))) p (g :: nil) (PTree.empty _)))))
            && existsb (fun q => match Freed.nulls q with nil => true | _ => false end
                              && match sig_out sg with
                                 | Some i => match Freed.into q with Some j => Nat.eqb i j | None => false end
                                 | None => Freed.one q end) (t g)
            || no_other_pointers sp p g
        | ROwned, _ => false
        | _, _ => true end
    | _, _ => true end) l.

(** For a function without parameters, there is another way, if [Exact] runs it to its end. No function without a body is called then, so a pool could only
  be in a global variable, which [uses_no_pools] excludes, or in the function's own variables. A pointer to those is known in this run. So the functions
  whose signatures say that they give a new resource must leave no pointer where the resource would be, or only one to a block in [l], which comes from
  [malloc] or [realloc]. *)

Definition into_only (l: list block) (v: val) : bool :=
  match v with Vptr b o => existsb (Pos.eqb b) l && Integers.Ptrofs.eq o Integers.Ptrofs.zero | _ => true end.

Definition gave_only (l: list block) (sp: spec) (p: program) (g: ident) (args: list val) (v: val) (m: Memory.Mem.mem) : bool :=
  match sp!g, (prog_defmap p)!g with
  | Some sg, Some (Gfun (Internal f)) =>
      match sig_result sg, sig_out sg with
      | ROwned, None => match v with Vint n => Integers.Int.eq n Integers.Int.zero | Vlong n => Integers.Int64.eq n Integers.Int64.zero | Vptr _ _ => into_only l v | _ => false end
      | ROwned, Some i =>
          match nth_error args i, nth_error (fn_params f) i with
          | Some (Vptr b ofs), Some (_, Tpointer ty _) =>
              match Memory.Mem.loadbytes m b (Integers.Ptrofs.unsigned ofs) (sizeof (prog_comp_env p) ty) with
              | Some bytes => forallb (fun x => match x with Memdata.Fragment w _ _ => into_only l w | _ => true end) bytes
              | None => false end
          | Some w, _ => if Val.eq w Vnullptr then true else false       (**r there is nothing to leave it in *)
          | _, _ => false end
      | _, _ => true end
  | _, _ => true
  end.

(** [calls] are the open calls: the functions and their arguments. *)

Fixpoint gives_none (n: nat) (sp: spec) (p: program) (texts: PTree.t block) (calls: list (ident * list val)) (s: state) : bool :=
  match n with
  | O => false
  | S n =>
      let here := match s, calls with
                  | Returnstate v _ m, (g, args) :: _ => gave_only nil sp p g args v m
                  | _, _ => true end in
      let calls1 := match s with
                    | State _ (Scall _ (Evar g (Tfunction tys _ _)) al) _ e le m => (g, Exact.arguments p texts e le m al tys) :: calls
                    | Returnstate _ _ _ => tl calls
                    | _ => calls end in
      if here then
        match Exact.next p texts s with
        | Some s1 => gives_none n sp p texts calls1 s1
        | None => match s with Returnstate _ Kstop _ => true | _ => false end
        end
      else false
  end.

Definition names_no_pools (p: program) (id: ident) : bool :=
  forallb (fun x => match (prog_defmap p)!(fst x) with
                    | Some (Gfun (Internal f1)) => uses_no_pools p (Promises.declared f1) (fn_body f1)
                    | _ => true end)
    (PTree.elements (all_mentioned (S (length (prog_defs p))) p (id :: nil) (PTree.empty _))).

Definition runs_without_pools (sp: spec) (p: program) (tm: PTree.t block * Memory.Mem.mem) (id: ident) : bool :=
  match (prog_defmap p)!id with
  | Some (Gfun (Internal f)) =>
      Nat.eqb (length (fn_params f)) 0
      && gives_none Exact.most_steps sp p (fst tm) nil (Exact.start (snd tm) (Internal f))
      && names_no_pools p id
  | _ => false end.

(** The same for a function that [Heap] runs, up to [2^16] steps. *)

Definition only_from_malloc (sp: spec) (p: program) (x: Heap.node) : bool :=
  match Heap.at_state x, Heap.calls x with
  | Returnstate v _ m, (g, args) :: _ => gave_only (Heap.live x) sp p g args v m
  | _, _ => true end.

(** The run is cut after calls that release something by their signature. This is only a guess of good places: any others would do. *)

Definition releasing (sp: spec) (g: ident) : bool :=
  match sp!g with
  | Some sg => existsb (fun x => match x with PDrop => true | _ => false end) (sig_params sg)
  | None => false end.

Fixpoint ends_with_release (sp: spec) (s: statement) : bool :=
  match s with
  | Ssequence _ s2 => ends_with_release sp s2
  | Scall _ (Evar g _) _ => releasing sp g
  | _ => false end.

Fixpoint parts_after (sp: spec) (s: statement) : list statement :=
  match s with
  | Ssequence s1 s2 => (if ends_with_release sp s1 then s2 :: nil else nil) ++ parts_after sp s2
  | _ => nil end.

Definition releases_by_numbers (sp: spec) (p: program) (tm: PTree.t block * Memory.Mem.mem) (id: ident) : bool :=
  match (prog_defmap p)!id with
  | Some (Gfun (Internal f)) =>
      Nat.eqb (length (fn_params f)) 0 && names_no_pools p id
      && (let try parts := Heap.releases_all p (fst tm) (only_from_malloc sp p) f parts 16 (snd tm) in
          match parts_after sp (fn_body f) with nil => try nil | parts => try parts || try nil end)
  | _ => false end.

(** [everything] says that no report about the program is right. Otherwise [cleared] lists the functions about which a report is wrong.
  What a function was given to release is not made during the call, so [Freed] says nothing about it. *)

Record memory_proof : Type := mk_memory_proof {
  main_frees: bool;             (**r [everything_freed] applies *)
  everything: bool;
  cleared: list ident;
  by_texts: list ident;         (**r those of [cleared] for which [Texts.texts_stay] is assumed *)
  by_numbers: list ident        (**r those for which [Heap.as_in_C] is assumed as well *)
}.

(** The functions that [Exact] finds, among those that [Freed] does not accept without it. *)

Definition found_exact (p: program) : PTree.t unit :=
  let t := Freed.fates_in (Freed.fates_of p) in
  if unique_names p then Exact.memoryless p (map fst (filter (fun x => negb (existsb Freed.is_best (t (fst x)))) (prog_defs p)))
  else PTree.empty _.

Definition never_malloc (p: program) : ident -> bool := let t := found_exact p in fun g => Exact.idle_in t g.

Lemma never_malloc_right: forall p, Freed.right p (never_malloc p).
Proof.
  intros p g. unfold never_malloc, found_exact. destruct (unique_names p) eqn:UN.
- apply Exact.memoryless_right. unfold unique_names in UN. apply distinct_norepet in UN. apply UN.
- unfold Exact.idle_in. rewrite PTree.gempty. discriminate.
Qed.

(** The functions among [l] that call no [malloc] because of what is in string literals. They are only used for reports about
  the functions themselves: what [Freed] finds, also about their callers, does not depend on the texts. *)

Definition found_by_text (p: program) (l: list ident) : PTree.t unit :=
  match l with nil => PTree.empty _ | _ => if unique_names p then Texts.memoryless_with p l else PTree.empty _ end.

Definition from_memory (sp cl: spec) (p: program) : memory_proof :=
  let t := Freed.fates_in (Freed.fates_with (never_malloc p) p) in
  let frees id := existsb Freed.is_best (t id) in
  let main := frees (prog_main p) in
  let given sg := existsb hands_over (sig_params sg) in
  let own := prog_main p :: map fst (filter (fun x => negb (given (snd x))) (PTree.elements cl)) in
  let l1 := filter (fun id => frees id && comes_from_malloc sp p t id) (own ++ map fst (PTree.elements sp)) in
  let l2 := filter (fun id => negb (frees id)) own in
  let found := found_by_text p l2 in
  let tm := Texts.texts_of p in
  let l3 := filter (fun id => Exact.idle_in found id && runs_without_pools sp p tm id) l2 in
  let l4 := if unique_names p then filter (fun id => negb (existsb (Pos.eqb id) l3) && releases_by_numbers sp p tm id)
    (filter (fun id => negb (existsb (Pos.eqb id) l1)) own) else nil in
  mk_memory_proof main (main && comes_from_malloc sp p t (prog_main p)) (l1 ++ l3 ++ l4) l3 l4.

Theorem main_frees_all: forall sp cl p, main_frees (from_memory sp cl p) = true ->
  forall s0 t1 targs tres cc args k1 m1 t2 b o k2 m2 t3 v m,
  initial_state p s0 ->
  star loose_step (globalenv p) s0 t1 (Callstate (External EF_malloc targs tres cc) args k1 m1) ->
  loose_step (globalenv p) (Callstate (External EF_malloc targs tres cc) args k1 m1) t2 (Returnstate (Vptr b o) k2 m2) ->
  star loose_step (globalenv p) (Returnstate (Vptr b o) k2 m2) t3 (Returnstate v Kstop m) ->
  Promises.freed m b o.
Proof. intros sp cl p H. apply (Freed.everything_freed_with (never_malloc p) p (never_malloc_right p) H). Qed.

Lemma runs_during: forall ge k n s s1, Runs.runs ge k n s s1 -> Heap.during ge k s s1.
Proof. induction 1; [constructor | econstructor; eauto using Heap.may_step]. Qed.

(** What is proved about a function for which a report is dropped. For those of [by_numbers], [Heap.releases_all_right] says more: also what [realloc]
  returns is released, and [malloc] may fail. *)

Theorem cleared_frees: forall sp cl p id fd, In id (cleared (from_memory sp cl p)) -> (prog_defmap p)!id = Some (Gfun fd) ->
  (In id (by_texts (from_memory sp cl p)) -> Texts.texts_stay p) ->
  (In id (by_numbers (from_memory sp cl p)) -> Texts.texts_stay p /\ Heap.as_in_C p) ->
  forall s0 t0 args k m, initial_state p s0 -> star loose_step (globalenv p) s0 t0 (Callstate fd args k m) ->
  forall n1 targs tres cc args1 k1 m1 t b o k2 m2 n2 v m',
  Runs.runs (globalenv p) k n1 (Callstate fd args k m) (Callstate (External EF_malloc targs tres cc) args1 k1 m1) ->
  loose_step (globalenv p) (Callstate (External EF_malloc targs tres cc) args1 k1 m1) t (Returnstate (Vptr b o) k2 m2) ->
  Runs.runs (globalenv p) k n2 (Returnstate (Vptr b o) k2 m2) (Returnstate v k m') ->
  Promises.freed m' b o.
Proof.
  intros sp cl p id fd I D. unfold from_memory in *. cbv zeta in *.
  cbn [cleared by_texts by_numbers] in *. intros TS HS. apply in_app_or in I. destruct I as [I | I]; [ | apply in_app_or in I; destruct I as [I | I]].
- assert (FR: existsb Freed.is_best (Freed.fates_in (Freed.fates_with (never_malloc p) p) id) = true).
  { apply filter_In in I. destruct I as [_ I]. apply andb_true_iff in I. exact (proj1 I). }
  apply Freed.call_frees with (id := id) (1 := never_malloc_right p); [ | exact D]. unfold Freed.freeing.
  assert (X: exists l, (Freed.fates_with (never_malloc p) p)!id = Some l).
  { destruct ((Freed.fates_with (never_malloc p) p)!id) as [l | ] eqn:L; [eauto | ]. unfold Freed.fates_in in FR. rewrite L in FR. discriminate. }
  destruct X as (l & L). apply PTree.elements_correct in L. apply in_map_iff. exists (id, l). split; auto.
  apply filter_In. split; auto.
- intros * IS S0 * R1 ST R2. exfalso.
  assert (STAY: Texts.texts_stay p) by exact (TS I).
  apply filter_In in I. destruct I as [_ F]. apply andb_true_iff in F. destruct F as [F _]. unfold found_by_text in F.
  match type of F with context [match ?l with nil => _ | _ => _ end] => destruct l end; [unfold Exact.idle_in in F; rewrite PTree.gempty in F; discriminate | ].
  destruct (unique_names p) eqn:UN; [ | unfold Exact.idle_in in F; rewrite PTree.gempty in F; discriminate].
  refine (Texts.memoryless_with_right p STAY _ _ _ F _ D _ _ _ _ _ IS S0 _ _ R1 Logic.I).
  unfold unique_names in UN. apply distinct_norepet in UN. exact (proj1 UN).
- intros * IS S0 * R1 ST R2. destruct (HS I) as [STAY AC].
  destruct (unique_names p) eqn:UN; [ | contradiction]. unfold unique_names in UN. apply distinct_norepet in UN.
  apply filter_In in I. destruct I as [_ F]. apply andb_true_iff in F. destruct F as [_ F]. unfold releases_by_numbers in F. rewrite D in F.
  destruct fd as [f | ]; [ | discriminate]. apply andb_true_iff in F. destruct F as [_ F].
  assert (Z: o = Integers.Ptrofs.zero).
  { inv_loose ST. match goal with X: Events.external_call EF_malloc _ _ _ _ _ _ |- _ => inversion X; reflexivity end. }
  assert (X: exists parts, Heap.releases_all p (fst (Texts.texts_of p)) (only_from_malloc sp p) f parts 16 (snd (Texts.texts_of p)) = true).
  { cbv zeta in F. destruct (parts_after sp (fn_body f)); [eauto | ]. apply orb_true_iff in F. destruct F; eauto. }
  clear F. destruct X as (parts & F).
  subst o. eapply (Heap.releases_all_right p _ _ f parts AC STAY (proj1 UN) F _ _ _ _ _ IS S0); [eapply runs_during; exact R1 | | eapply Heap.may_loose; exact ST | | eapply runs_during; exact R2].
  + intros (v1 & m3 & X). discriminate X.
  + simpl. auto.
Qed.

(** ** Making a program from what the parser read

  The tool does not check the program [p] of the file, but another one: without the jumps of [longjmp], as in [Once.once], without
  [goto]s where [Jumps.jumpless] can replace them, with calls for [va_copy], as in [Copies.copied], and written as [Plain.plain]
  says. Its runs cover those of [p], with their jumps, in which nothing outside the program gives it a pointer to a function of
  [left_out]: see [Plain.usual_step]. This needs that [Once.not_once] finds nothing: the command-line tool stops otherwise. The
  states have the same memory and variables, except for what [Once] does with a variable that has changed since [setjmp]: see
  [Once.follows], [Jumps.matches], [Copies.copy_state] and [Plain.plain_state]. *)

Definition program_of (types: list composite_definition)
    (defs: list (ident * globdef fundef type)) (public: list ident) (main: ident)
    : option program :=
  match make_program types defs public main with OK p => Some (Plain.plain (Copies.copied (Jumps.jumpless (Once.once p)))) | Error _ => None end.

Definition left_out (defs: list (ident * globdef fundef type)) (public: list ident) (main: ident) : list ident :=
  Plain.left_out (Copies.copied_defs (Jumps.jumpless_defs (Once.once_defs defs))) public main.

Theorem program_of_covers: forall types defs public main q,
  program_of types defs public main = Some q ->
  exists p, make_program types defs public main = OK p /\
    let p0 := Once.once p in
    let p1 := Jumps.jumpless p0 in
    let p2 := Copies.copied p1 in
    let names := Copies.also_named p1 ++ Plain.named (Plain.facts_in p2) in
    Once.not_once (prog_defs p) = nil ->
    forall s0 t s J, initial_state p s0 -> star (Once.jump_step names) (globalenv p) (s0, nil) t (s, J) ->
      exists q0, initial_state q q0
      /\ exists s1 s2 t', Once.follows p (s, J) s1 /\ Jumps.matches s1 s2
        /\ star loose_step (globalenv q) q0 t' (Plain.plain_state p2 (Copies.copy_state (Copies.copier (prog_defs p1)) s2)).
Proof.
  unfold program_of; intros types defs public main q Q.
  destruct (make_program types defs public main) as [p | ]; inv Q. exists p. split; auto.
  cbv zeta. intros N s0 t s J I0 R0. destruct (Once.once_covers _ _ N _ _ _ _ I0 R0) as (b0 & I & b & R & F).
  destruct (Jumps.jumpless_covers (Once.once p) _ _ _ _ I R) as (c0 & I1 & s1 & R1 & M).
  destruct (Copies.copied_covers _ _ _ _ _ I1 R1) as (I2 & R2).
  destruct (Plain.plain_covers _ _ _ _ I2 R2) as (I3 & t' & R3). eauto 10.
Qed.
