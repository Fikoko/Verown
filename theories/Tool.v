(** * What the command-line tool computes

  [report] gives a verdict on each claim and on the program's entry point.
  [report_sound] says what it means when all of them are good. The tool is this
  function, extracted to OCaml, with a parser and a printer around it. *)

From compcert Require Import Coqlib Maps Errors AST Values Globalenvs Smallstep Ctypes Clight.
From Verown Require Import Loose.
From Verown Require Import Ownership ClightMonitor Contract Checker Frames Escape Bodies Filling Inside Trust Leaks.
From Verown Require Promises.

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

(** While a call of a trusted function runs, it and the functions it calls touch the memory of
  a resource only if it was live when the call began, and has not been released since. The
  tool lists [careless_in]: the functions that are assumed to be careful, not proved. It also lists
  [unsettled_in]: the functions that are assumed to leave valid pointers behind. *)

Theorem report_touches_only_live: forall sp cl p,
  accepted (report sp cl p) = true ->
  (forall id fd sg, In (id, sg) (assumptions sp cl p) -> In (id, Gfun fd) (prog_defs p) ->
     honest_function (globalenv p) fd sg) ->
  (forall id fd x, In id (careless_in sp cl p) -> In (id, Gfun fd) (prog_defs p) ->
     trust_table sp cl p id = Some x -> careful_function (trust_table sp cl p) p fd x) ->
  (forall id fd x, In id (unsettled_in sp cl p) -> In (id, Gfun fd) (prog_defs p) ->
     trust_table sp cl p id = Some x -> settled_function p fd x) ->
  (forall id fd x, In id (fill_assumptions sp cl p) -> In (id, Gfun fd) (prog_defs p) ->
     trust_table sp cl p id = Some x -> filling_function (globalenv p) fd x) ->
  forall f optid a al k e le m E fl al0 rs L B sg t fd vargs s b r,
  let k' := Kcall optid f e le k in
  observed (followed_in sp cl p) sp p (State f (Scall optid a al) k e le m, mk_ghost (Followed E) fl al0 rs, L) B ->
  callee sp e a = Some sg ->
  loose_step (globalenv p) (State f (Scall optid a al) k e le m) t (Callstate fd vargs k' m) ->
  run_to (globalenv p) k' (Callstate fd vargs k' m) s ->
  touches (trust_table sp cl p) p s b -> B b = Some r ->
  is_live (own L) r = true /\ kept m (mem_of s) b.
Proof.
  intros sp cl p A H C SE F. intros.
  eapply touches_only_live with (cl := cl); eauto using report_checks, followed_packs.
  - eapply trust_sound; eauto.
  - eapply trust_careful; eauto.
Qed.

(** ** Leaks

  These do not count for [accepted]: a program that leaks respects the discipline. *)

Definition leaks_of_claim (sp cl: spec) (p: program) (x: ident * fsig) : finding :=
  match (prog_defmap p)!(fst x) with
  | Some (Gfun (Internal f)) => walk_claim sp cl (pointed cl p) f (snd x)
  | _ => Leaky (mk_leak NotFollowed None None)
  end.

Definition leaks_of_entry (sp cl: spec) (p: program) : finding :=
  match (prog_defmap p)!(prog_main p) with
  | Some (Gfun (Internal f)) => walk_main sp cl (pointed cl p) f
  | _ => Leaky (mk_leak NotFollowed None None)
  end.

Record leak_report : Type := mk_leak_report {
  in_claims : list (ident * finding);
  in_entry : finding
}.

Definition find_leaks (sp cl: spec) (p: program) : leak_report :=
  mk_leak_report (map (fun x => (fst x, leaks_of_claim sp cl p x)) (PTree.elements cl))
                 (leaks_of_entry sp cl p).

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

Lemma report_leak_free: forall sp cl p,
  accepted (report sp cl p) = true -> leak_free (find_leaks sp cl p) = true ->
  no_leaks sp cl p = true.
Proof.
  intros sp cl p A F. apply report_checks in A. unfold check, check_claims in A.
  apply andb_true_iff in A. destruct A as [A _]. apply andb_true_iff in A. destruct A as [_ A].
  rewrite forallb_forall in A.
  unfold leak_free, find_leaks in F; simpl in F. apply andb_true_iff in F. destruct F as [F1 F2].
  rewrite forallb_forall in F1. unfold no_leaks. apply andb_true_iff; split.
- apply forallb_forall. intros x IN. specialize (A x IN).
  specialize (F1 _ (in_map (fun x => (fst x, leaks_of_claim sp cl p x)) _ _ IN)). simpl in F1.
  unfold leaks_of_claim in F1. destruct x as [id sg]; simpl in *. revert A F1.
  destruct ((prog_defmap p)!id) as [[[f | ] | ] | ]; try discriminate. intros A F1.
  rewrite F1. unfold check_claim in A. rewrite !andb_true_iff in A. simpl. tauto.
- unfold leaks_of_entry in F2. revert F2. destruct ((prog_defmap p)!(prog_main p)) as [[[f | ] | ] | ];
  auto; discriminate.
Qed.

(** An accepted program in which the tool finds no leak: whenever [main] returns, the
  resource of every block that a trusted function returned as a new resource, or that one of [followed_in]
  left in a variable, has been released, or given to a trusted function whose signature does not say that it comes back. *)

Theorem report_no_leaks: forall sp cl p,
  accepted (report sp cl p) = true -> leak_free (find_leaks sp cl p) = true ->
  gives_back (followed_in sp cl p) sp p ->
  forall s0 t v m, initial_state p s0 -> star loose_step (globalenv p) s0 t (Returnstate v Kstop m) ->
  exists g L B G, observed_giving (followed_in sp cl p) sp p (Returnstate v Kstop m, g, L) B G
    /\ (forall b r, B b = Some r -> released L r \/ G r)
    /\ (keepers sp = nil -> forall b r, B b = Some r -> released L r).
Proof.
  intros. eapply runs_without_leaks; eauto using report_checks, report_leak_free.
Qed.

(** ** Making a program from what the parser read *)

Definition program_of (types: list composite_definition)
    (defs: list (ident * globdef fundef type)) (public: list ident) (main: ident)
    : option program :=
  match make_program types defs public main with OK p => Some p | Error _ => None end.
