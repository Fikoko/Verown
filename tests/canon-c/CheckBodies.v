(** * Canon-C's wrappers do what their signatures say

  [CheckFunctions] trusts the signatures of Canon-C's ownership wrappers. The theorems of
  [Escape] also assume that the wrappers are [honest]: they keep no copy of a tracked
  pointer, hand one back only where their signature says, and release a resource only if
  their signature says so. Here this is proved from their bodies, for the unmodified code
  of Canon-C.

  What remains assumed is the same for three functions of the C library, which the wrappers
  call when one of their preconditions fails: [fprintf], [fflush] and [abort]. *)

From Stdlib Require Import String List.
From compcert Require Import Coqlib Maps AST Ctypes Clight Clightdefs Globalenvs Values Memory.
From Verown Require Import Loose.
From Verown Require Import Ownership ClightMonitor Checker Frames Escape Bodies Inside.
From VerownTests Require Import wrappers CheckWrappers CheckFunctions.
From VerownTests Require leaks.
Import ListNotations.
Import Clightdefs.ClightNotations.
Local Open Scope clight_scope.

(** The functions that the wrappers may call. [owned_Widget_drop] calls a function pointer,
  so every function of its type is here: [widget_free] and [widget_consume]. *)

Definition untracked (n: nat) : fsig := mk_fsig (repeat PIgnore n) RNone.

Definition helpers : PTree.t entry := PTree.map1 (fun sg => (sg, true)) (PTree_Properties.of_list
  [ (_widget_free,              mk_fsig [PDrop] RNone);
    (_widget_consume,           mk_fsig [PDrop] RNone);
    (_mem_free,                 mk_fsig [PDrop] RNone);
    (_contract_fail_,           untracked 5);
    (_contract_default_handler, untracked 5);
    (_fprintf,                  untracked 2);
    (_fflush,                   untracked 1);
    (_abort,                    untracked 0) ]).

Definition wrappers_table : table := with_helpers trusted helpers.

Lemma any_entry_point: forall tab main p, bodies_ok tab (starting_at main p) = bodies_ok tab p.
Proof. reflexivity. Qed.

Example wrappers_checked: bodies_ok wrappers_table prog = true.
Proof. vm_compute. reflexivity. Qed.

Example what_is_assumed: unknown wrappers_table prog = [_abort; _fflush; _fprintf].
Proof. vm_compute. reflexivity. Qed.

Theorem wrappers_honest: forall main,
  library_honest wrappers_table (starting_at main prog) -> honest trusted (starting_at main prog).
Proof.
  intros main LIB. apply (bodies_honest trusted helpers).
- rewrite any_entry_point. exact wrappers_checked.
- exact LIB.
Qed.

(** So the programs that [CheckFunctions] accepts never access the memory of a released
  resource, whatever the wrappers do. *)

Definition never_accesses_released (sp: spec) (p: program) : Prop :=
  forall f s k e le m E fl al rs L B b r,
    observed returned_only sp p (State f s k e le m, mk_ghost (Followed E) fl al rs, L) B ->
    accesses (globalenv p) (State f s k e le m) b -> B b = Some r ->
    is_live (own L) r = true.

Lemma checked_programs_safe: forall cl sp p,
  check cl sp p = true -> honest sp p -> never_accesses_released sp p.
Proof. intros cl sp p C H. red. intros. eapply no_access_after_release; eauto using returned_only_packs. Qed.

Definition never_releases_live (sp: spec) (p: program) : Prop :=
  forall f s k e le m E fl al rs L B f' s' k' e' le' m' E' fl' al' rs' L' B' b r,
    let ms := (State f s k e le m, mk_ghost (Followed E) fl al rs, L) in
    let ms' := (State f' s' k' e' le' m', mk_ghost (Followed E') fl' al' rs', L') in
    observed returned_only sp p ms B -> later returned_only sp p ms B ms' B' ->
    B b = Some r -> is_live (own L') r = true ->
    forall x kd q, Mem.perm m b x kd q -> Mem.perm m' b x kd q.

Lemma checked_programs_keep_live: forall cl sp p,
  check cl sp p = true -> honest sp p -> never_releases_live sp p.
Proof. intros cl sp p C H. red. intros. eapply live_not_released; eauto using returned_only_packs. Qed.

Lemma accepted_checks: forall cl main, accepts_with cl main = true ->
  check (PTree_Properties.of_list cl) trusted (starting_at main prog) = true.
Proof. intros cl main A. exact A. Qed.

Theorem accepted_programs_safe: forall cl main,
  accepts_with cl main = true ->
  library_honest wrappers_table (starting_at main prog) ->
  never_accesses_released trusted (starting_at main prog).
Proof.
  intros cl main A LIB.
  exact (checked_programs_safe _ _ _ (accepted_checks _ _ A) (wrappers_honest _ LIB)).
Qed.

(** And while a resource is live according to the signatures, no function releases it. *)

Theorem accepted_programs_keep_live: forall cl main,
  accepts_with cl main = true ->
  library_honest wrappers_table (starting_at main prog) ->
  never_releases_live trusted (starting_at main prog).
Proof.
  intros cl main A LIB.
  exact (checked_programs_keep_live _ _ _ (accepted_checks _ _ A) (wrappers_honest _ LIB)).
Qed.

(** ** Inside the wrappers

  They access a resource only if it is given to them to use, and not after releasing it. So
  no wrapper touches a released resource, in a program that is accepted: while a call of a
  wrapper runs, a resource is only touched if it was live when the call began and has not
  been released since. *)

Example wrappers_careful: careless (fun _ => false) wrappers_table prog = [].
Proof. vm_compute. reflexivity. Qed.

(** What is assumed of functions without a definition: that they leave valid pointers behind. *)

Definition library_settled : table -> program -> Prop := settled_except (fun _ => false).

Lemma table_all_careful: forall sp helpers p,
  let tab := with_helpers sp helpers in
  bodies_ok tab p = true -> library_honest tab p -> library_settled tab p ->
  careless (fun _ => false) tab p = [] ->
  forall id fd sg, sp!id = Some sg -> In (id, Gfun fd) (prog_defs p) ->
  careful_function tab p fd (sg, false).
Proof.
  intros sp helpers p tab OK LIB SE NC id fd sg SP IN.
  apply table_careful with (assumed := fun _ => false) (id := id); auto.
- intros id' fd' x I. rewrite NC in I. contradiction.
- unfold tab, with_helpers. rewrite SP. reflexivity.
Qed.

Definition touches_only_live_resources (sp: spec) (tab: table) (p: program) : Prop :=
  forall f optid a al k e le m E fl al0 rs L B sg t fd vargs s b r,
    let k' := Kcall optid f e le k in
    observed returned_only sp p (State f (Scall optid a al) k e le m, mk_ghost (Followed E) fl al0 rs, L) B ->
    callee sp e a = Some sg ->
    loose_step (globalenv p) (State f (Scall optid a al) k e le m) t (Callstate fd vargs k' m) ->
    run_to (globalenv p) k' (Callstate fd vargs k' m) s ->
    touches tab p s b -> B b = Some r ->
    is_live (own L) r = true /\ kept m (mem_of s) b.

Lemma checked_programs_careful: forall cl sp helpers p,
  let tab := with_helpers sp helpers in
  check cl sp p = true -> bodies_ok tab p = true -> library_honest tab p -> library_settled tab p ->
  careless (fun _ => false) tab p = [] -> need_different sp p = [] -> touches_only_live_resources sp tab p.
Proof.
  intros cl sp helpers p tab CK OK LIB SE NC ND. red. intros.
  eapply touches_only_live with (cl := cl) (some := fun _ => False); eauto using returned_only_packs.
- apply (bodies_honest sp helpers); auto.
- left. eapply table_all_careful; eauto.
- intros _ _ _ [].
- intros id ty targs tres cc -> SI DM TF TW. exfalso. assert (I: In id (need_different sp p)); [ | rewrite ND in I; exact I].
  unfold need_different. apply in_map_iff. exists (id, sg). split; auto.
  apply filter_In. split; [apply PTree.elements_correct; exact SI | ]. cbn [fst snd]. rewrite DM, TF. exact TW.
Qed.

Lemma careless_anywhere: forall tab main p,
  careless (fun _ => false) tab (starting_at main p) = careless (fun _ => false) tab p.
Proof. reflexivity. Qed.

(** None of these functions releases what a structure with several pointers holds. *)

Lemma none_need_different: forall main, need_different trusted (starting_at main prog) = [].
Proof. intros main. change (need_different trusted (starting_at main prog)) with (need_different trusted prog). vm_compute. reflexivity. Qed.

Theorem accepted_programs_careful: forall cl main,
  accepts_with cl main = true ->
  library_honest wrappers_table (starting_at main prog) ->
  library_settled wrappers_table (starting_at main prog) ->
  touches_only_live_resources trusted wrappers_table (starting_at main prog).
Proof.
  intros cl main A LIB SE.
  exact (checked_programs_careful _ _ _ _ (accepted_checks _ _ A)
    (eq_trans (any_entry_point _ _ _) wrappers_checked) LIB SE
    (eq_trans (careless_anywhere _ _ _) wrappers_careful) (none_need_different _)).
Qed.

(** ** Wrappers that must be rejected *)

Definition leaks_trusted : spec := PTree_Properties.of_list
  [ (leaks._malloc,       mk_fsig [PIgnore] ROwned);
    (leaks._free,         mk_fsig [PDrop] RNone);
    (leaks._fine_wrap,    mk_fsig_out [PIgnore; PMove] (RMoveOf 1) (Some 0%nat));
    (leaks._fine_unwrap,  mk_fsig [PMove] (RMoveOf 0));
    (leaks._leaks_wrap,   mk_fsig_out [PIgnore; PMove] (RMoveOf 1) (Some 0%nat));
    (leaks._leaks_borrow, mk_fsig [PBorrow; PBorrow] (RBorrowOf 0));
    (leaks._leaks_unwrap, mk_fsig [PMove; PBorrow] (RMoveOf 0));
    (leaks._leaks_fill,   mk_fsig_out [PIgnore; PMove] (RMoveOf 1) (Some 0%nat));
    (leaks._leaks_number, mk_fsig [PDrop] RNone);
    (leaks._leaks_drop,   mk_fsig [PDrop; PIgnore] RNone);
    (leaks._fine_drop,    mk_fsig [PDrop] RNone);
    (leaks._fine_last,    mk_fsig [PDrop] RNone);
    (leaks._fine_sum,     mk_fsig [PBorrow; PIgnore] RNone);
    (leaks._misuses_read,      mk_fsig [PDrop] RNone);
    (leaks._misuses_write,     mk_fsig [PDrop] RNone);
    (leaks._misuses_twice,     mk_fsig [PDrop] RNone);
    (leaks._misuses_loop,      mk_fsig [PDrop; PIgnore] RNone);
    (leaks._misuses_untracked, mk_fsig [PIgnore] RNone);
    (leaks._misuses_call,      mk_fsig [PDrop] RNone);
    (leaks._frees_borrowed, mk_fsig [PBorrow] RNone);
    (leaks._frees_moved,    mk_fsig [PMove] (RMoveOf 0));
    (leaks._frees_other,    mk_fsig [PDrop; PBorrow] RNone);
    (leaks._frees_wrapped,  mk_fsig_out [PIgnore; PMove] (RMoveOf 1) (Some 0%nat)) ].

Definition rejected (tab: table) (p: program) : list ident :=
  map fst (filter (fun x => negb (definition_ok tab p x)) (prog_defs p)).

Example leaks_rejected:
  rejected (with_helpers leaks_trusted (PTree.empty _)) leaks.prog
  = [ leaks._leaks_wrap; leaks._leaks_borrow; leaks._leaks_unwrap; leaks._leaks_fill;
      leaks._leaks_number; leaks._leaks_drop; leaks._frees_borrowed; leaks._frees_moved;
      leaks._frees_other; leaks._frees_wrapped; leaks._misuses_call ].
Proof. vm_compute. reflexivity. Qed.

(** With a signature for [keep], [leaks_drop] is right, and [keep] is rejected instead.
  [misuses_call] also needs one for the function that it calls. *)

Definition leaks_helpers : PTree.t entry := PTree.map1 (fun sg => (sg, true)) (PTree_Properties.of_list
  [ (leaks._keep, mk_fsig [PDrop] RNone); (leaks._peek, untracked 1) ]).

Example keep_rejected:
  rejected (with_helpers leaks_trusted leaks_helpers) leaks.prog
  = [ leaks._leaks_wrap; leaks._leaks_borrow; leaks._leaks_unwrap; leaks._leaks_fill;
      leaks._leaks_number; leaks._keep; leaks._frees_borrowed; leaks._frees_moved;
      leaks._frees_other; leaks._frees_wrapped ].
Proof. vm_compute. reflexivity. Qed.

(** The [misuses_] functions pass that check, but not the one of what they do inside. What
  [misuses_call] does wrong is in the function that it calls. *)

Example misuses_rejected:
  let tab := with_helpers leaks_trusted leaks_helpers in
  let failed := fun id => existsb (Pos.eqb id) (rejected tab leaks.prog) in
  filter (fun id => negb (failed id)) (careless failed tab leaks.prog)
  = [ leaks._misuses_read; leaks._misuses_write; leaks._misuses_twice; leaks._misuses_loop;
      leaks._misuses_untracked; leaks._peek ].
Proof. vm_compute. reflexivity. Qed.
