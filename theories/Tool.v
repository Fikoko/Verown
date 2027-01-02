(** * What the command-line tool computes

  [report] gives a verdict on each claim and on the program's entry point.
  [report_sound] says what it means when all of them are good. The tool is this
  function, extracted to OCaml, with a parser and a printer around it. *)

From compcert Require Import Coqlib Maps Errors AST Values Globalenvs Smallstep Ctypes Cop Clight.
From Verown Require Import Loose.
From Verown Require Import Ownership ClightMonitor Contract Checker Frames Escape Bodies Filling Inside Trust Leaks Pools.
From Verown Require Frames Promises Untouched Exact Texts Heap Alive Freed Renewals Plain Inlined Rooms Failed Echoes Stored Switches Resized Jumps Copies Once Ends Fields Outcomes Twins Strays Inplace Stores.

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

(** A function that passes the check is rejected all the same if it releases something that never came from a primitive, such as an array: see [Strays]. *)

Definition no_strays (sp cl: spec) (p: program) (f: function) (sg: fsig) (v: verdict) : verdict :=
  match v with
  | Good => match Strays.releases_stray sp cl p f sg with
            | Some (r, s) => Rejected (mk_error r (Some s) penv_empty ledger_init) | None => Good end
  | _ => v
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
          | None => no_strays sp cl p f (snd x) (of_answer (check_body max_iterations sp cl (pointed cl p) f (pinned r lp)
                            (returns r (pinned r lp)) lp (snd (enter_params ml ledger_init))))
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
           then no_strays sp cl p f (mk_fsig nil RNone) (of_answer (check_body max_iterations sp cl (pointed cl p) f None (fun _ _ => Pass) nil ledger_init))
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

Lemma no_strays_good: forall sp cl p f sg v, is_good (no_strays sp cl p f sg v) = true -> is_good v = true.
Proof. destruct v; auto. Qed.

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
  apply no_strays_good, of_answer_good in G. rewrite G. reflexivity.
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
  apply no_strays_good, of_answer_good in G2. exact G2.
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
                                 then mk_fsig_full (sig_params sg) (sig_result sg) (sig_out sg) true (sig_into sg) else sg) sp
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
  tool lists [careless_in]: the functions that are assumed to be careful, not proved. It also lists [only_spaced], [need_different], and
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
  (forall id ty, a = Evar id ty -> In id (need_different sp p) -> singled (globalenv p) (tracked B) fd sg vargs m) ->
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
  - intros id ty targs tres cc -> SI DM TF TW. match goal with X: forall _ _, _ -> In _ (need_different _ _) -> _ |- _ => eapply X; eauto end.
    unfold need_different. apply in_map_iff. exists (id, sg). split; auto.
    apply filter_In. split; [apply PTree.elements_correct; exact SI | ]. cbn [fst snd]. rewrite DM, TF. exact TW.
Qed.

(** ** Functions that get a container

  A claim such as [fill(update v, untracked n)] is about the address of a variable of the caller. The monitor cannot
  follow this variable into the function. So for the monitor these functions are primitives, and [report] gets their
  claims among the trusted signatures [sp]. But nothing is trusted: everything that would be assumed of
  such a function has to be proved, or the claim is rejected. *)

Inductive container_verdict : Type :=
  | Proved
  | ProvedInPlace                       (**r what it does with its own resources follows if the container is read as a variable: see [Inplace] *)
  | ProvedByRun                         (**r what it does with its own resources follows from its run: see [runs_inside] *)
  | ProvedByMemory                      (**r the same, but it calls [malloc] or [free]: see [runs_by_memory] *)
  | NoBody
  | OtherCount                          (**r of parameters *)
  | KeepsCopy (r: Trust.reason)         (**r it may keep a copy of a pointer, or release too much *)
  | UsesReleased (s: option statement)  (**r it may use what is not given to it, or was released *)
  | LosesTrack (s: option statement)    (**r it may leave new memory where its signature does not say *)
  | MayNotRelease                       (**r what its signature says that it releases or gives back *)
  | OwnFault (e: error).                (**r it does not respect the ownership of what it does not get from its caller *)

(** The run of a function without parameters never gets to [malloc] or [free]: see [Exact.stays_inside]. Its resources could still come from a pool of the program,
  and the run does not show that it uses them well. So no function that is called may give one, take one or replace one, by its signature: see [gives_none]. *)

Definition runs_inside (sp: spec) (p: program) (id: ident) : bool :=
  Exact.stays_inside p id
  && match (prog_defmap p)!id with
     | Some (Gfun (Internal f)) => gives_none Exact.most_steps sp p (PTree.empty _) nil (Exact.start Memory.Mem.empty (Internal f))
     | _ => false end.

(** The run of a function without parameters shows that it handles memory correctly, and that its resources are memory from [malloc]. *)

Definition runs_by_memory (sp: spec) (p: program) (id: ident) : bool :=
  match (prog_defmap p)!id with
  | Some (Gfun (Internal f)) =>
      match fn_params f with
      | nil => unique_names p && names_no_pools p id && Alive.runs_right p (only_from_malloc sp p) 14 (Texts.texts_of p) f
      | _ => false end
  | _ => false end.

(** It is proved to release, give back or store what its signature says. If a structure that it clears has several pointers, then it releases one of them at least:
  another could point to memory that the structure does not own. The tool says which ones are not proved to be released: see [Promises.delivery_covers]. *)

Definition kept_by_one (d: Promises.act * nat) (l: list (Promises.act * nat * option Promises.promise)) : bool :=
  existsb (fun x => Promises.same_duty (fst x) d
    && match snd x with Some pr => match Promises.needs pr with nil => true | _ => false end | None => false end) l.

Definition keeps_word (sp cl: spec) (p: program) (id: ident) (sg: fsig) : bool :=
  fits_result sg
  && negb (keeps_one (sig_result sg) 0 (sig_params sg))
  && (negb (renews sg) || listed id (Renewals.renewed_in sp cl p))
  && forallb (fun x => negb (Pos.eqb (fst x) id)
       || forallb (fun d => kept_by_one (fst d) (snd x)
                            && match snd d with Some pr => match Promises.needs pr with nil => true | _ => false end | None => true end)
            (snd x)) (Promises.delivery sp p).

(** If its claim gives back what is in a container, then the caller releases that. So the function may only store what can be released. The first two searches have a better message,
  and [stores_right] is the one that misses nothing: see [containers_no_strays]. *)

Definition gives_back_new (sg: fsig) : bool := match sig_out sg with Some _ => Inplace.gives_new sg | None => false end.

(** The parameters that each function does not keep, and those that it only reads from. *)

Definition tables_of (p: program) : Stores.tables :=
  Stores.mk_tables (Freed.quiet_in (Freed.quiets p))
    (Freed.quiet_in (Freed.quiets_with (fun ty => match ty with Tpointer _ _ | Tstruct _ _ | Tunion _ _ => true | _ => false end) false p)).

Lemma tables_right: forall p, Stores.right_tables p (tables_of p).
Proof. intros p. split; apply Freed.quiets_with_right. Qed.

Definition stores_right (T: Stores.tables) (sp cl: spec) (p: program) (f: function) (sg: fsig) : bool :=
  negb (gives_back_new sg)
  || (if list_norepet_dec peq (var_names (fn_params f)) then true else false) && Stores.all_released T sp cl (prog_comp_env p) f sg.

Definition stray_in (T: Stores.tables) (sp cl: spec) (p: program) (f: function) (sg: fsig) : option error :=
  match match Strays.releases_stray sp cl p f sg with Some x => Some x | None => Inplace.stores_stray sp cl p f sg end with
  | Some (r, s) => Some (mk_error r (Some s) penv_empty ledger_init)
  | None => if stores_right T sp cl p f sg then None
            else Some (mk_error UnsureStore (Stores.not_released T sp cl (prog_comp_env p) f sg) penv_empty ledger_init) end.

(** Whether another function that [f] calls may leave something new in a variable. The check of the function's own resources takes that for the caller's, if it is
  the caller's variable. So it does not see that a second call loses it, or that the function uses it after releasing it. [Inplace] does, so then that has to pass, too.
  Only a function that never reads a pointer from memory is accepted without it: it cannot use or release what the other function left there. *)

Definition others_fill (sp: spec) (f: function) : bool :=
  existsb (fun a => match a with
    | Evar id _ => match sp!id with Some sg => match sig_out sg with Some _ => Inplace.gives_new sg | None => false end | None => false end
    | _ => true end) (Once.calls (fn_body f)).

Fixpoint fetches (a: expr) : bool :=
  match a with
  | Ederef a ty | Efield a _ ty => is_pointer ty || fetches a
  | Eaddrof a _ | Eunop _ a _ | Ecast a _ => fetches a
  | Ebinop _ a1 a2 _ => fetches a1 || fetches a2
  | _ => false end.

Fixpoint fetches_in (s: statement) : bool :=
  existsb fetches (exprs_of s) ||
  match s with
  | Sbuiltin _ _ _ al => existsb fetches al
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => fetches_in s1 || fetches_in s2
  | Sswitch _ sl => fetches_cases sl
  | Slabel _ s => fetches_in s
  | _ => false end
with fetches_cases (sl: labeled_statements) : bool :=
  match sl with LSnil => false | LScons _ s sl => fetches_in s || fetches_cases sl end.

Definition judge_containers (sp cl: spec) (p: program) (l: list ident) : list (ident * container_verdict) :=
  match l with nil => nil | _ =>
  let spaced := spaced_spec sp cl p in
  let assumed := map fst (all_assumptions sp cl p) in
  let overlapped := only_spaced sp cl p in
  let careless := overlapped ++ careless_in spaced cl p in
  let unsettled := unsettled_in spaced cl p in
  let loose := fill_assumptions sp cl p in
  let fol := followed_in sp cl p in
  let T := tables_of p in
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
             | Pass => match stray_in T sp cl p f sg with
                       | Some e => OwnFault e
                       | None =>
                           if others_fill sp f then
                             match Inplace.check_in_place max_iterations sp cl (pointed cl p) f sg with
                             | Pass => ProvedInPlace
                             | Fail e => if fetches_in (fn_body f) then OwnFault e else Proved
                             | _ => OwnFault (mk_error NoInvariant None penv_empty ledger_init) end
                           else Proved end
             | Fail e =>
                 if passes (Inplace.check_in_place max_iterations sp cl (pointed cl p) f sg)
                 then match stray_in T sp cl p f sg with Some e => OwnFault e | None => ProvedInPlace end
                 else if runs_inside sp p id then match stray_in T sp cl p f sg with Some e => OwnFault e | None => ProvedByRun end else if runs_by_memory sp p id then ProvedByMemory
                 else match Inplace.place_in (prog_comp_env p) f sg, Inplace.check_in_place max_iterations sp cl (pointed cl p) f sg with
                      | Some _, Fail e' => OwnFault e' | _, _ => OwnFault e end
             | _ => OwnFault (mk_error NoInvariant None penv_empty ledger_init)
             end
    | _, _ => NoBody
    end)) l
  end.

Definition all_proved (l: list (ident * container_verdict)) : bool :=
  forallb (fun x => match snd x with Proved | ProvedInPlace | ProvedByRun | ProvedByMemory => true | _ => false end) l.

(** None of these functions is in a list of functions that the theorems above assume something about. So
  they hold without assuming anything of these functions. And they mind their own resources, in every call.

  The check of these is about signatures, and fails for a function that copies a container and then uses both copies. This is right if the elements
  are inside the structure, but the signatures do not say whether they are. If the function has no parameters, its run may show it. If no call of it gets to a
  function without a body, there is no [malloc] and no [free], so there are no resources of its own that it could use wrongly: see [run_stays_inside].
  If its run does call [malloc] or [free], see [run_minds_memory]. *)

Theorem containers_proved: forall sp cl p l,
  accepted (report sp cl p) = true -> all_proved (judge_containers sp cl p l) = true ->
  forall id, In id l ->
  (forall sg, ~ In (id, sg) (all_assumptions sp cl p)) /\ ~ In id (only_spaced sp cl p)
  /\ ~ In id (careless_in (spaced_spec sp cl p) cl p) /\ ~ In id (unsettled_in (spaced_spec sp cl p) cl p) /\ ~ In id (fill_assumptions sp cl p)
  /\ exists sg f, sp!id = Some sg /\ (prog_defmap p)!id = Some (Gfun (Internal f))
     /\ (sig_result sg = ROwned -> sig_out sg <> None -> followed_in sp cl p id = true)
     /\ (minds_its_own sp p f \/ Inplace.watched_in_place sp p f sg \/ Exact.stays_inside p id = true \/ runs_by_memory sp p id = true)
     /\ (others_fill sp f = true -> fetches_in (fn_body f) = true -> Inplace.watched_in_place sp p f sg \/ Exact.stays_inside p id = true \/ runs_by_memory sp p id = true)
     /\ (renews sg = true -> In id (Renewals.renewed_in sp cl p))
     /\ (forall ds d o, In (id, ds) (Promises.delivery sp p) -> In (d, o) ds ->
           (forall pr, o = Some pr -> Promises.needs pr = nil) /\ exists pr, In (d, Some pr) ds /\ Promises.needs pr = nil).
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
  assert (IN: passes (Inplace.check_in_place max_iterations sp cl (pointed cl p) f sg) = true -> Inplace.watched_in_place sp p f sg)
    by (intros; eapply Inplace.check_in_place_sound; eauto).
  assert (W: (minds_its_own sp p f /\ (others_fill sp f = true -> fetches_in (fn_body f) = true -> Inplace.watched_in_place sp p f sg))
    \/ Inplace.watched_in_place sp p f sg \/ Exact.stays_inside p id = true \/ runs_by_memory sp p id = true).
  { destruct (check_own max_iterations sp cl (pointed cl p) f sg) eqn:CO; try discriminate G.
    - left. split; [eapply check_own_sound; eauto; rewrite CO; reflexivity | ]. intros OF FT. rewrite OF, FT in G. apply IN.
      destruct (stray_in _ _ _ _ _ _); [discriminate G | ]. destruct (Inplace.check_in_place _ _ _ _ _ _); [reflexivity | discriminate G ..].
    - right. destruct (passes (Inplace.check_in_place max_iterations sp cl (pointed cl p) f sg)) eqn:IP.
      { left. auto. }
      right. destruct (runs_inside sp p id) eqn:RI; [left; unfold runs_inside in RI; apply andb_true_iff in RI; tauto | right]. destruct (runs_by_memory sp p id); [reflexivity | ].
      destruct (Inplace.place_in _ _ _); [destruct (Inplace.check_in_place _ _ _ _ _ _) | ]; discriminate G. }
  clear G. split; [tauto | ]. split; [tauto | ].
  unfold keeps_word in KW. apply andb_true_iff in KW. destruct KW as [KW K3].
  apply andb_true_iff in KW. destruct KW as [_ K2]. split.
  + intros RN. rewrite RN in K2. simpl in K2. unfold listed in K2. eapply proj_sumbool_true; eauto.
  + intros ds d o ID IO. rewrite forallb_forall in K3. specialize (K3 _ ID). simpl in K3.
    rewrite Pos.eqb_refl in K3. simpl in K3. rewrite forallb_forall in K3. specialize (K3 _ IO). simpl in K3.
    apply andb_true_iff in K3. destruct K3 as [K3 K4]. split.
    { intros pr ->. destruct (Promises.needs pr); auto. discriminate. }
    unfold kept_by_one in K3. apply existsb_exists in K3. destruct K3 as ([d1 o1] & I1 & K3). cbn [fst snd] in K3.
    apply andb_true_iff in K3. destruct K3 as [E K3]. apply Promises.same_duty_ok in E. subst d1.
    destruct o1 as [pr | ]; [ | discriminate]. exists pr. split; auto. destruct (Promises.needs pr); auto. discriminate.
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

(** For the third case, if [Heap.as_in_C] and [Texts.texts_stay] hold: in every call of such a function, what is used is new since the call began, or a global
  variable. What is released is new since then, and is not used later in the call. When the call returns, what it got from [malloc] and [realloc] was released. *)

Theorem run_minds_memory: forall sp p id, runs_by_memory sp p id = true -> Heap.as_in_C p -> Texts.texts_stay p ->
  exists f, (prog_defmap p)!id = Some (Gfun (Internal f)) /\ fn_params f = nil /\
  forall s0 t0 args k m, initial_state p s0 -> star loose_step (globalenv p) s0 t0 (Callstate (Internal f) args k m) ->
  forall s1, Heap.during (globalenv p) k (Callstate (Internal f) args k m) s1 ->
  (forall b, Alive.uses (globalenv p) s1 b -> ~ Memory.Mem.valid_block m b \/ exists y, Genv.find_symbol (globalenv p) y = Some b)
  /\ forall s2, ~ Frames.returned k s1 -> Heap.may_step (globalenv p) s1 s2 ->
     (forall b, Alive.releases s1 s2 b -> ~ Memory.Mem.valid_block m b /\ forall s3, Heap.during (globalenv p) k s2 s3 -> ~ Alive.uses (globalenv p) s3 b)
     /\ (forall b v m', Heap.gives s1 s2 b -> Heap.during (globalenv p) k s2 (Returnstate v k m') -> Promises.freed m' b Integers.Ptrofs.zero).
Proof.
  unfold runs_by_memory. intros sp p id H AC STAY. destruct ((prog_defmap p)!id) as [[[f | ] | ] | ] eqn:D; try discriminate.
  destruct (fn_params f) eqn:NP; [ | discriminate]. rewrite !andb_true_iff in H. destruct H as [[UN _] R].
  unfold unique_names in UN. apply distinct_norepet in UN. exists f. split; auto. split; auto.
  intros * IS S0. exact (Alive.runs_right_right _ _ _ _ AC STAY (proj1 UN) R _ _ _ _ _ IS S0).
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

(** The same for the functions that are [ProvedInPlace]. *)

Definition leaks_of_place (sp cl: spec) (p: program) (id: ident) : finding :=
  match sp!id, (prog_defmap p)!id with
  | Some sg, Some (Gfun (Internal f)) => Inplace.leaks_in_place sp cl p f sg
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
  left in a variable, has been released, or given to a trusted function whose signature does not say that it comes back.

  [Untouched.leaves_pointers] is about what these functions leave in a variable: a pointer is stored there as a whole, and not byte by byte.
  [Untouched.addresses_differ] is about [if (p != buf) free(p)]: memory that is owned does not have the address of a variable, also if it has no bytes. *)

Theorem report_no_leaks: forall sp cl p,
  accepted (report sp cl p) = true -> leak_free (find_leaks sp cl p) = true ->
  (forall id fd sg, In (id, sg) (assumptions sp cl p) -> In (id, Gfun fd) (prog_defs p) ->
     honest_function (globalenv p) fd sg) ->
  (forall id fd x, In id (fill_assumptions sp cl p) -> In (id, Gfun fd) (prog_defs p) ->
     trust_table sp cl p id = Some x -> filling_function (globalenv p) fd x) ->
  gives_back (followed_in sp cl p) sp p -> Untouched.leaves_pointers sp p (followed_in sp cl p) -> Untouched.addresses_differ sp p (followed_in sp cl p) ->
  forall s0 t v m, initial_state p s0 -> star loose_step (globalenv p) s0 t (Returnstate v Kstop m) ->
  exists g L B G, observed_giving (followed_in sp cl p) sp p (Returnstate v Kstop m, g, L) B G
    /\ (forall b r, B b = Some r -> released L r \/ G r)
    /\ (keepers sp = nil -> forall b r, B b = Some r -> released L r).
Proof.
  intros * A F HF FF GB LP AD * I ST. eapply runs_without_leaks; eauto using report_checks, report_leak_free.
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
  destruct (passes (Inplace.check_in_place _ _ _ _ _ _)); [destruct (stray_in _ _ _ _ _ _); discriminate G | ].
  destruct (runs_inside sp p id); [destruct (stray_in _ _ _ _ _ _); discriminate G | destruct (runs_by_memory sp p id)]; try discriminate G.
  destruct (Inplace.place_in _ _ _); [destruct (Inplace.check_in_place _ _ _ _ _ _) | ]; discriminate G.
Qed.

(** The same for the functions that store in a container themselves, and are read as if it was a variable. What they do not release may also stay in the container, if the
  claim gives it back. If it changes what its caller owns there, then [Renewals.renewals_sound] says that what was there at first is still there, or has been released. *)

Theorem place_no_leaks: forall sp cl p l,
  accepted (report sp cl p) = true ->
  forallb (fun x => is_fine (snd x)) (leaks_of_claims None sp cl p) = true ->
  forall id, In (id, ProvedInPlace) (judge_containers sp cl p l) -> leaks_of_place sp cl p id = Fine ->
  exists sg f, sp!id = Some sg /\ (prog_defmap p)!id = Some (Gfun (Internal f)) /\ Inplace.nothing_lost sp p f sg
  /\ (renews sg = true -> In id (Renewals.renewed_in sp cl p)).
Proof.
  intros sp cl p l A F id I LK.
  assert (CC: check_claims max_iterations sp cl p = true).
  { apply report_checks in A. unfold check in A. apply andb_true_iff in A. tauto. }
  pose proof (report_claims_fine _ _ _ _ A F) as CF.
  unfold leaks_of_place in LK. destruct (sp!id) as [sg | ] eqn:SP; [ | discriminate].
  destruct ((prog_defmap p)!id) as [[[f | ] | ] | ] eqn:D; try discriminate.
  exists sg, f. split; auto. split; auto. pose proof I as J. split.
  2: { unfold judge_containers in J. destruct l as [ | i0 l0]; [contradiction | ]. cbv zeta in J.
       apply in_map_iff in J. destruct J as (id1 & G & _). injection G as -> G. rewrite SP, D in G.
       destruct (keeps_word sp cl p id sg) eqn:KW.
       - unfold keeps_word in KW. rewrite !andb_true_iff in KW. destruct KW as [[_ KW] _]. intros RN. rewrite RN in KW. simpl in KW.
         unfold listed in KW. eapply proj_sumbool_true; exact KW.
       - simpl negb in G. repeat match type of G with (if ?x then _ else _) = _ => destruct x; try discriminate G end. }
  apply Inplace.leaks_in_place_sound with (cl := cl); auto.
  unfold judge_containers in I. destruct l as [ | i0 l0]; [contradiction | ]. cbv zeta in I.
  apply in_map_iff in I. destruct I as (id1 & G & _). injection G as -> G. rewrite SP, D in G.
  repeat match type of G with (if ?x then _ else _) = _ => destruct x eqn:?; try discriminate G end.
  destruct (check_own max_iterations sp cl (pointed cl p) f sg); try discriminate G.
  - destruct (stray_in _ _ _ _ _ _); [discriminate G | ]. destruct (others_fill sp f); [ | discriminate G].
    destruct (Inplace.check_in_place _ _ _ _ _ _); [reflexivity | destruct (fetches_in _); discriminate G | discriminate G ..].
  - destruct (passes (Inplace.check_in_place _ _ _ _ _ _)) eqn:IP; [reflexivity | ].
    destruct (runs_inside sp p id); [destruct (stray_in _ _ _ _ _ _); discriminate G | destruct (runs_by_memory sp p id)]; try discriminate G.
    destruct (Inplace.place_in _ _ _); [destruct (Inplace.check_in_place _ _ _ _ _ _) | ]; discriminate G.
Qed.

(** *** What stays in a container

  If the claim of a function gives back what is in a container, then the caller releases that. In each call of such a function, whatever its arguments and the memory are, if this can be in a run of a program (see [calls_calm]), every pointer that it
  assigns to memory, and not to its own variables, is [NULL], or was given to it to be released, or was in the container already, or was returned by a function, or left in a variable by it, whose signature or claim
  says that this is something to release. *)

Theorem calls_calm: forall p s0 t fd args k m, initial_state p s0 -> star loose_step (globalenv p) s0 t (Callstate fd args k m) -> Stores.calm p args m.
Proof.
  intros * IS S0. destruct (Freed.star_runs _ _ _ _ S0) as (n0 & R0).
  destruct (Reach.fine_runs true p (fun _ => nil) (Untouched.quiet_none p) (fun _ => false) false Kstop Logic.I _ _ _ R0 (fun _ => false)) as (J & _ & F & _).
  { inv IS. econstructor; [apply Freed.start_world; auto | | left; intros; reflexivity | exact Logic.I | constructor].
    intros j w NA. destruct j; discriminate NA. }
  inv F. exists J. split; auto. intros a IA. apply In_nth_error in IA. destruct IA as (j & NA).
  match goal with X: forall j v, nth_error args j = Some v -> _ |- _ => pose proof (X _ _ NA) as Y end.
  intros b1 o1 V. destruct (Y _ _ V) as (? & ? & _). split; [assumption | split; [assumption | discriminate]].
Qed.

Theorem containers_no_strays: forall sp cl p l id v, In (id, v) (judge_containers sp cl p l) -> In v (Proved :: ProvedInPlace :: ProvedByRun :: nil) ->
  exists sg f, sp!id = Some sg /\ (prog_defmap p)!id = Some (Gfun (Internal f))
  /\ (sig_result sg = ROwned -> sig_out sg <> None -> Stores.stores_released sp cl p f sg).
Proof.
  intros sp cl p l id v I V. unfold judge_containers in I. destruct l as [ | i0 l0]; [contradiction | ]. cbv zeta in I.
  apply in_map_iff in I. destruct I as (id1 & G & _). injection G as -> G.
  destruct (sp!id) as [sg | ] eqn:SP; [ | rewrite <- G in V; simpl in V; clear - V; repeat destruct V as [V | V]; first [discriminate V | contradiction]].
  destruct ((prog_defmap p)!id) as [[[f | ] | ] | ] eqn:D; try (rewrite <- G in V; simpl in V; clear - V; repeat destruct V as [V | V]; first [discriminate V | contradiction]).
  exists sg, f. split; auto. split; auto. intros RO OUT.
  assert (N: stray_in (tables_of p) sp cl p f sg = None).
  { destruct (stray_in (tables_of p) sp cl p f sg) eqn:E; auto. exfalso.
    repeat match type of G with (match ?x with _ => _ end) = _ => destruct x end; rewrite <- G in V; simpl in V; clear - V; repeat destruct V as [V | V]; first [discriminate V | contradiction]. }
  assert (R: stores_right (tables_of p) sp cl p f sg = true).
  { unfold stray_in in N. destruct (stores_right (tables_of p) sp cl p f sg); [reflexivity | ].
    repeat match type of N with (match ?x with _ => _ end) = _ => destruct x end; discriminate N. }
  unfold stores_right, gives_back_new, Inplace.gives_new in R. rewrite RO in R. destruct (sig_out sg); [ | congruence]. simpl in R.
  apply andb_true_iff in R. destruct R as [R1 R2]. destruct (list_norepet_dec _ _) as [NR | ]; [ | discriminate R1].
  eapply Stores.stores_sound; eauto using tables_right.
Qed.

(** *** What a function returns

  If the claim or signature of a function of the program says that its result is to be released, then this looks for a proof that no call returns a wrong pointer. [Some false] means that there is none.
  This is not a reason to reject the function: it may return a pointer that is not at the start of the memory that it got, because it has something before it, and another function
  of the program that moves back before it calls [free]. *)

Definition owned_result (T: Stores.tables) (sp cl: spec) (p: program) (id: ident) : option bool :=
  match match cl!id with Some sg => Some sg | None => sp!id end, (prog_defmap p)!id with
  | Some sg, Some (Gfun (Internal f)) =>
      if Strays.only_passes sg
      then Some ((if list_norepet_dec peq (var_names (fn_params f)) then true else false) && Stores.result_released T sp cl (prog_comp_env p) f sg)
      else None
  | _, _ => None end.

(** In each call that can be in a run of a program, whatever its arguments and the memory are: what it returns is [NULL], or was given to it to be released, or was returned to it, or left in a variable, by a function whose
  signature or claim says that this is to be released. *)

Theorem results_right: forall sp cl p id, owned_result (tables_of p) sp cl p id = Some true ->
  exists sg f, (cl!id = Some sg \/ sp!id = Some sg) /\ (prog_defmap p)!id = Some (Gfun (Internal f)) /\ Stores.returns_released sp cl p f sg.
Proof.
  unfold owned_result; intros sp cl p id E.
  assert (X: exists sg, match cl!id with Some sg => Some sg | None => sp!id end = Some sg /\ (cl!id = Some sg \/ sp!id = Some sg)).
  { destruct (cl!id) as [sg | ]; [eauto | ]. destruct (sp!id) as [sg | ]; [eauto | discriminate E]. }
  destruct X as (sg & X & Y). rewrite X in E. destruct ((prog_defmap p)!id) as [[[f | ] | ] | ]; try discriminate E.
  destruct (Strays.only_passes sg); [ | discriminate E]. injection E as E. apply andb_true_iff in E. destruct E as [E1 E2].
  destruct (list_norepet_dec _ _) as [N | ]; [ | discriminate E1]. exists sg, f. split; auto. split; auto. eapply Stores.returns_sound; eauto using tables_right.
Qed.

(** *** Reports that are wrong

  The search for leaks follows the ledger, so it does not know that a function returned [NULL], or left nothing in a structure. [Freed]
  follows memory. If it proves that a call of a function always frees what [malloc] returns to it, then a report about this function is wrong,
  if its resources come from [malloc]. The rest of this section decides that. A resource can also come from a function without a body like [fopen],
  or from a pool that the program has itself, and [Freed] does not know about these.

  So [comes_from_malloc] in [Pools] looks at every trusted function that can be called and that has a new resource as its result. It must be one of these, or [no_pools] applies:
  - [malloc];
  - a function with a body that leaves a block of [malloc] where its result is, by [Freed];
  - a function with a body that, like everything it calls, has no pointers except those from [malloc] or its caller: see [no_other_pointers]. *)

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
      && (let try parts := Heap.releases_all p (fst tm) (only_from_malloc sp p) true f parts 16 (snd tm) in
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
  assert (X: exists parts, Heap.releases_all p (fst (Texts.texts_of p)) (only_from_malloc sp p) true f parts 16 (snd (Texts.texts_of p)) = true).
  { cbv zeta in F. destruct (parts_after sp (fn_body f)); [eauto | ]. apply orb_true_iff in F. destruct F; eauto. }
  clear F. destruct X as (parts & F).
  subst o. eapply (Heap.releases_all_right p _ _ _ f parts AC STAY (proj1 UN) F _ _ _ _ _ IS S0); [eapply runs_during; exact R1 | | eapply Heap.may_loose; exact ST | | eapply runs_during; exact R2].
  + intros (v1 & m3 & X). discriminate X.
  + simpl. auto.
Qed.

(** ** Making a program from what the parser read

  The tool does not check the program [p] of the file, but another one: with a loop after each call of [exit], as in [Ends.ended],
  without the jumps of [longjmp], as in [Once.once], without [goto]s where [Jumps.jumpless] can replace them, with calls for
  [va_copy], as in [Copies.copied], written as [Plain.plain] says, with the bodies of some small functions in their callers, as in [Inlined.inlined_all], with fields that can hold the address of an array in the same structure in variables of their own, as in [Rooms.roomed], with a test after each call of a function that leaves a null pointer if it returns 0, as in [Failed.told_all], with a test after some conditions about a pointer that was just stored, as in [Echoes.echoed], with a test after some assignments of numbers and answers and after [memset], as in [Stored.stored], with chains of [if]s for some [switch]es, as in [Switches.chained], with both outcomes of [realloc], as in [Resized.resized], with fields in variables, as in [Fields.saved], with the results of functions that change nothing and return one of several arguments, as in [Twins.twinned],
  with both outcomes of the functions that [rules] lists, and with both ways of repeated conditions, as in [Outcomes.tried].
  The functions of [Outcomes.with_taken], [Twins.with_twins] and [Resized.with_second] are added, which [p] never calls. If the functions without a body that [readers] lists change no memory ([Fields.only_reads]),
  and those that [resizers] lists change nothing when they return [NULL] ([Resized.resizes]), its runs cover those of [p], with their jumps, in which
  [exit] and [abort] do not return, and nothing outside the program gives it a pointer to a function of [left_out]: see
  [Ends.ending_step] and [Plain.usual_step]. This needs that [Once.not_once] finds nothing: the command-line tool stops otherwise. It also needs [Rooms.kept_apart], if [Rooms.roomed] changes anything, and [Stored.cleared_well], if [Stored.stored] writes a test after a [memset]: the command-line tool prints both.
  The states have the same memory and variables, except for what [Once] does with a variable that has changed since [setjmp]: see
  [Ends.reaches], [Once.follows], [Jumps.matches], [Copies.copy_state], [Plain.plain_state], [Inlined.likes], [Rooms.likes], [Failed.like], [Echoes.like], [Stored.like], [Switches.like], [Resized.like], [Fields.like], [Twins.like] and [Outcomes.like]. *)

Definition program_of (rules: list (ident * Outcomes.rule)) (parts: list Inlined.round) (readers resizers: list String.string) (seconds: list (ident * ident)) (own: list ident) (pairs: list (ident * ident)) (types: list composite_definition)
    (defs: list (ident * globdef fundef type)) (public: list ident) (main: ident)
    : option program :=
  match make_program types (Outcomes.with_taken rules (Twins.with_twins pairs (Resized.with_second seconds defs))) public main with
  | OK p => Some (Outcomes.tried rules (Twins.twinned readers pairs (Fields.saved readers (Resized.resized resizers seconds own (Switches.chained (Stored.stored (Echoes.echoed (Failed.told_all (Rooms.roomed (Inlined.inlined_all parts (Plain.plain (Copies.copied (Jumps.jumpless (Once.once (Ends.ended p)))))))))))))))
  | Error _ => None end.

(** The program that the first round of [parts] changes. The command-line tool looks here for what it can put into [parts]. *)

Definition before_parts (rules: list (ident * Outcomes.rule)) (seconds pairs: list (ident * ident)) (types: list composite_definition)
    (defs: list (ident * globdef fundef type)) (public: list ident) (main: ident) : option program :=
  match make_program types (Outcomes.with_taken rules (Twins.with_twins pairs (Resized.with_second seconds defs))) public main with
  | OK p => Some (Plain.plain (Copies.copied (Jumps.jumpless (Once.once (Ends.ended p)))))
  | Error _ => None end.

(** A number that no variable or function of the program has. *)

Definition next_name (p: program) : ident :=
  Pos.succ (fold_left (fun n x => match snd x with
    | Gfun (Internal f) => fold_left (fun n y => Pos.max n (fst y)) (fn_params f ++ fn_vars f ++ fn_temps f) (Pos.max n (fst x))
    | _ => Pos.max n (fst x) end) (prog_defs p) 1%positive).

(** The fields that [Rooms.roomed] puts into variables of their own, with the functions. The theorems say nothing about the program if [Rooms.kept_apart] does not hold for it. *)

Definition roomy_fields (rules: list (ident * Outcomes.rule)) (parts: list Inlined.round) (seconds pairs: list (ident * ident)) (types: list composite_definition)
    (defs: list (ident * globdef fundef type)) (public: list ident) (main: ident) : list (ident * Rooms.room) :=
  match before_parts rules seconds pairs types defs public main with Some p => Rooms.changed (Inlined.inlined_all parts p) | None => nil end.

(** The numbers that have a test after a [memset], with the functions. The theorems say nothing about the program if there are any and [Stored.leaves_zero] does not hold. *)

Definition zero_fields (rules: list (ident * Outcomes.rule)) (parts: list Inlined.round) (seconds pairs: list (ident * ident)) (types: list composite_definition)
    (defs: list (ident * globdef fundef type)) (public: list ident) (main: ident) : list (ident * expr) :=
  match before_parts rules seconds pairs types defs public main with
  | Some p => Stored.zeroed_numbers (Echoes.echoed (Failed.told_all (Rooms.roomed (Inlined.inlined_all parts p))))
  | None => nil end.

(** What is in the variables that [Fields.saved] adds. *)

Definition new_names (rules: list (ident * Outcomes.rule)) (parts: list Inlined.round) (readers resizers: list String.string) (seconds: list (ident * ident)) (own: list ident) (pairs: list (ident * ident)) (types: list composite_definition)
    (defs: list (ident * globdef fundef type)) (public: list ident) (main: ident) : list (ident * expr) :=
  match make_program types (Outcomes.with_taken rules (Twins.with_twins pairs (Resized.with_second seconds defs))) public main with
  | OK p => Fields.saved_names readers (Resized.resized resizers seconds own (Switches.chained (Stored.stored (Echoes.echoed (Failed.told_all (Rooms.roomed (Inlined.inlined_all parts (Plain.plain (Copies.copied (Jumps.jumpless (Once.once (Ends.ended p))))))))))))
  | Error _ => nil end.

(** What is not supported about [rules]. The command-line tool stops if there is anything. *)

Definition not_tried (rules: list (ident * Outcomes.rule)) (parts: list Inlined.round) (readers resizers: list String.string) (seconds: list (ident * ident)) (own: list ident) (pairs: list (ident * ident)) (types: list composite_definition)
    (defs: list (ident * globdef fundef type)) (public: list ident) (main: ident) : list ident :=
  match make_program types (Outcomes.with_taken rules (Twins.with_twins pairs (Resized.with_second seconds defs))) public main with
  | OK p => Outcomes.untried rules (prog_defs (Twins.twinned readers pairs (Fields.saved readers (Resized.resized resizers seconds own (Switches.chained (Stored.stored (Echoes.echoed (Failed.told_all (Rooms.roomed (Inlined.inlined_all parts (Plain.plain (Copies.copied (Jumps.jumpless (Once.once (Ends.ended p))))))))))))))) main
  | Error _ => nil end.

(** The functions of [pairs] whose calls are replaced, as in [Twins], with what they can return. *)

Definition twins_of (rules: list (ident * Outcomes.rule)) (parts: list Inlined.round) (readers resizers: list String.string) (seconds: list (ident * ident)) (own: list ident) (pairs: list (ident * ident)) (types: list composite_definition)
    (defs: list (ident * globdef fundef type)) (public: list ident) (main: ident) : list (ident * Twins.twin) :=
  match make_program types (Outcomes.with_taken rules (Twins.with_twins pairs (Resized.with_second seconds defs))) public main with
  | OK p => Twins.twins_in readers pairs (Fields.saved readers (Resized.resized resizers seconds own (Switches.chained (Stored.stored (Echoes.echoed (Failed.told_all (Rooms.roomed (Inlined.inlined_all parts (Plain.plain (Copies.copied (Jumps.jumpless (Once.once (Ends.ended p)))))))))))))
  | Error _ => nil end.

Definition left_out (defs: list (ident * globdef fundef type)) (public: list ident) (main: ident) : list ident :=
  Plain.left_out (Copies.copied_defs (Jumps.jumpless_defs (Once.once_defs (Ends.ended_defs defs)))) public main.

Theorem program_of_covers: forall rules parts readers resizers seconds own pairs types defs public main q,
  (forall name sg, In name readers -> Fields.only_reads (EF_external name sg)) ->
  (forall name, In name resizers -> Resized.resizes name) ->
  program_of rules parts readers resizers seconds own pairs types defs public main = Some q ->
  exists p, make_program types (Outcomes.with_taken rules (Twins.with_twins pairs (Resized.with_second seconds defs))) public main = OK p /\
    let pe := Ends.ended p in
    let p0 := Once.once pe in
    let p1 := Jumps.jumpless p0 in
    let p2 := Copies.copied p1 in
    let pi := Inlined.inlined_all parts (Plain.plain p2) in
    let pr := Rooms.roomed pi in
    let p3 := Switches.chained (Stored.stored (Echoes.echoed (Failed.told_all pr))) in
    let p4 := Resized.resized resizers seconds own p3 in
    let names := Copies.also_named p1 ++ Plain.named (Plain.facts_in p2) in
    Once.not_once (prog_defs pe) = nil ->
    Rooms.kept_apart pi ->
    Stored.cleared_well (Echoes.echoed (Failed.told_all pr)) ->
    forall s0 t s J, initial_state p s0 -> star (Ends.ending_step names) (globalenv p) (s0, nil) t (s, J) ->
      exists q0, initial_state q q0
      /\ exists c I s1 s2 t' si sr sf se sn s3 s4 s5 s6 s7, Ends.reaches (Ends.enders_of (prog_defs p)) s c /\ Ends.same_marks (Ends.enders_of (prog_defs p)) J I
        /\ Once.follows pe (c, I) s1 /\ Jumps.matches s1 s2
        /\ Inlined.likes parts (Plain.plain p2) (Plain.plain_state p2 (Copies.copy_state (Copies.copier (prog_defs p1)) s2)) si
        /\ Rooms.likes (Rooms.wanted pi) pi si sr
        /\ Failed.like pr sr sf
        /\ Echoes.like sf se
        /\ Stored.like (Echoes.echoed (Failed.told_all pr)) se sn
        /\ Switches.like sn s3
        /\ Resized.like resizers seconds p3 s3 s4
        /\ Fields.like readers p4 s4 s5
        /\ Twins.like readers pairs (Fields.saved readers p4) s5 s6
        /\ Outcomes.like rules (Twins.twinned readers pairs (Fields.saved readers p4)) s6 s7
        /\ star loose_step (globalenv q) q0 t' s7.
Proof.
  unfold program_of; intros rules parts readers resizers seconds own pairs types defs public main q RR RZ Q.
  destruct (make_program types _ public main) as [p | ]; inv Q. exists p. split; auto.
  cbv zeta. intros N KA CW s0 t s J I0 R0. destruct (Ends.ended_covers _ _ _ _ _ _ I0 R0) as (i0 & I00 & c & I' & R00 & RE & MK).
  destruct (Once.once_covers _ _ N _ _ _ _ I00 R00) as (b0 & I & b & R & F).
  destruct (Jumps.jumpless_covers (Once.once (Ends.ended p)) _ _ _ _ I R) as (c0 & I1 & s1 & R1 & M).
  destruct (Copies.copied_covers _ _ _ _ _ I1 R1) as (I2 & R2).
  destruct (Plain.plain_covers _ _ _ _ I2 R2) as (I3 & t' & R3).
  destruct (Inlined.inlined_all_covers parts _ _ _ _ I3 R3) as (w0 & Iw & tw & w1 & Rw & LW).
  destruct (Rooms.roomed_covers _ _ _ _ KA Iw Rw) as (r0 & Ir & r1 & Rr & LR).
  destruct (Failed.told_covers _ _ _ _ Ir Rr) as (y0 & Iy & ty & y1 & Ry & LY).
  destruct (Echoes.echoed_covers _ _ _ _ Iy Ry) as (x0 & Ix & tx & x1 & Rx & LX).
  destruct (Stored.stored_covers _ CW _ _ _ Ix Rx) as (n0 & In' & tn & n1 & Rn & LN).
  destruct (Switches.chained_covers _ _ _ _ In' Rn) as (h0 & I3' & h1 & R3' & LS).
  destruct (Resized.resized_covers resizers RZ seconds own _ _ _ _ I3' R3') as (z0 & I3'' & t'' & z1 & R3'' & LZ).
  destruct (Fields.saved_covers readers RR _ _ _ _ I3'' R3'') as (f0 & I4 & f1 & R4 & LF).
  destruct (Twins.twinned_covers readers RR pairs _ _ _ _ I4 R4) as (g0 & I5 & g1 & R5 & LT).
  destruct (Outcomes.tried_covers rules _ _ _ _ I5 R5) as (q0 & I6 & q1 & R6 & LK).
  exists q0. split; [exact I6 | ]. do 14 eexists. exists q1.
  split; [exact RE | split; [exact MK | split; [exact F | split; [exact M | split; [exact LW | split; [exact LR | split; [exact LY | split; [exact LX | split; [exact LN | split; [exact LS | split; [exact LZ | split; [exact LF | split; [exact LT | split; [exact LK | exact R6]]]]]]]]]]]]]].
Qed.
