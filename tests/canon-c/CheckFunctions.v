(** * Checking functions against claims

  In [CheckWrappers], every function that a test calls has a trusted signature.
  Here only C's [malloc] and [free], and Canon-C's ownership wrappers, are trusted.
  The signatures of all other functions, Canon-C's [mem_alloc] and [mem_free]
  included, are claims, checked against the bodies in [wrappers.v]. *)

From Stdlib Require Import String List.
From compcert Require Import Coqlib Maps AST Globalenvs Smallstep Ctypes Clight Clightdefs.
From Verown Require Import Loose.
From Verown Require Import Ownership ClightMonitor Checker Escape Leaks.
From VerownTests Require Import wrappers CheckWrappers.
Import ListNotations.
Import Clightdefs.ClightNotations.
Local Open Scope clight_scope.

Definition trusted : spec := PTree_Properties.of_list
  [ (_malloc,                 mk_fsig [PIgnore] ROwned);
    (_free,                   mk_fsig [PDrop] RNone);
    (_owned_Widget_wrap,      mk_fsig_out [PIgnore; PMove] (RMoveOf 1) (Some 0%nat));
    (_owned_Widget_unwrap,    mk_fsig [PMove] (RMoveOf 0));
    (_owned_Widget_borrow,    mk_fsig [PBorrow] (RBorrowOf 0));
    (_owned_Widget_drop,      mk_fsig [PDrop; PIgnore] RNone);
    (_borrowed_Widget_from,   mk_fsig_out [PIgnore; PBorrow] (RBorrowOf 1) (Some 0%nat));
    (_borrowed_Widget_get,    mk_fsig [PBorrow] (RBorrowOf 0)) ].

Definition claim_list : list (ident * fsig) :=
  [ (_mem_alloc,              mk_fsig [PIgnore] ROwned);
    (_mem_free,               mk_fsig [PDrop] RNone);
    (_widget_new,             mk_fsig [] ROwned);
    (_widget_free,            mk_fsig [PDrop] RNone);
    (_widget_make,            mk_fsig [PIgnore] ROwned);
    (_widget_sum,             mk_fsig [PBorrow; PBorrow] RNone);
    (_widget_same,            mk_fsig [PBorrow] (RBorrowOf 0));
    (_widget_bump,            mk_fsig [PMove] (RMoveOf 0));
    (_widget_consume,         mk_fsig [PDrop] RNone);
    (_widget_countdown,       mk_fsig [PBorrow; PIgnore] RNone);
    (_widget_replace,         mk_fsig [PDrop; PBorrow] RNone) ].

Definition accepts_with (cl: list (ident * fsig)) (main: ident) : bool :=
  check (PTree_Properties.of_list cl) trusted (starting_at main prog).

(** ** Accepted

  The claims do not appear in these theorems: nothing depends on their being right. *)

Lemma accepts_obeys: forall cl main,
  accepts_with cl main = true -> obeys trusted (starting_at main prog).
Proof. intros cl main C. eapply check_sound. exact C. Qed.

Theorem ok_functions_obeys: obeys trusted (starting_at _ok_functions prog).
Proof. apply accepts_obeys with claim_list. vm_compute. reflexivity. Qed.

Theorem ok_replace_obeys: obeys trusted (starting_at _ok_replace prog).
Proof. apply accepts_obeys with claim_list. vm_compute. reflexivity. Qed.

(** The tests of [CheckWrappers], with less to trust. *)

Theorem ok_wrappers_obey:
  Forall (fun main => obeys trusted (starting_at main prog))
    [ _ok_wrap_borrow_drop; _ok_wrap_unwrap_free; _ok_borrowed_wrapper;
      _ok_write_in_loop; _ok_wrap_and_drop_in_loop ].
Proof.
  repeat constructor; apply accepts_obeys with claim_list; vm_compute; reflexivity.
Qed.

(** ** No leaks

  These release every widget before they return, if [owned_Widget_unwrap] returns the pointer
  that was wrapped: see [gives_back]. *)

Definition releases_everything (p: program) : Prop :=
  forall s0 t v m, initial_state p s0 -> star loose_step (globalenv p) s0 t (Returnstate v Kstop m) ->
  exists g L B, observed returned_only trusted p (Returnstate v Kstop m, g, L) B
    /\ forall b r, B b = Some r -> released L r.

Definition no_leaks_with (cl: list (ident * fsig)) (main: ident) : bool :=
  no_leaks None trusted (PTree_Properties.of_list cl) (starting_at main prog).

Lemma none_kept: keepers trusted = nil.
Proof. vm_compute. reflexivity. Qed.

Lemma no_leaks_releases: forall cl main,
  accepts_with cl main && no_leaks_with cl main = true ->
  gives_back returned_only trusted (starting_at main prog) -> releases_everything (starting_at main prog).
Proof.
  intros cl main C GB s0 t v m I ST. apply andb_true_iff in C. destruct C as [C N].
  destruct (runs_without_leaks _ _ _ _ _ C N GB ltac:(discriminate) _ _ _ _ I ST) as (g & L & B & G & O & _ & R).
  exists g, L, B. split; [eapply giving_observed; eauto | exact (R none_kept)].
Qed.

Theorem ok_functions_release_everything:
  Forall (fun main => gives_back returned_only trusted (starting_at main prog) ->
                      releases_everything (starting_at main prog))
    [ _ok_functions; _ok_wrap_borrow_drop; _ok_wrap_unwrap_free; _ok_borrowed_wrapper;
      _ok_write_in_loop; _ok_wrap_and_drop_in_loop ].
Proof.
  repeat constructor; apply no_leaks_releases with claim_list; vm_compute; reflexivity.
Qed.

(** This one does not: if only one of its two widgets could be allocated, it returns without
  releasing it. *)

Example ok_replace_leaks:
  no_leaks_with claim_list _ok_replace = false.
Proof. vm_compute. reflexivity. Qed.

(** ** Rejected, because of the caller *)

Example bad_callers_rejected:
  map (accepts_with claim_list)
    [ _bad_use_after_consume; _bad_dead_borrow_from_function; _bad_give_and_lend;
      _bad_write_after_wrap; _bad_unwrap_twice; _bad_drop_twice; _bad_read_dead_borrow;
      _bad_dead_borrowed_wrapper; _bad_free_after_wrap_and_drop;
      _bad_free_through_borrow; _bad_drop_in_loop ]
  = repeat false 11.
Proof. vm_compute. reflexivity. Qed.

(** ** Rejected, because of a wrong claim

  Each caller is correct if the claim is right. *)

Definition peek_reads := (_widget_peek, mk_fsig [PBorrow] RNone) :: claim_list.
Definition stale_returns := (_widget_stale, mk_fsig [PMove] (RMoveOf 0)) :: claim_list.

Example wrong_claims_rejected:
  accepts_with peek_reads _bad_claim_peek = false
  /\ accepts_with stale_returns _bad_claim_stale = false.
Proof. split; vm_compute; reflexivity. Qed.

(** If the same signatures are trusted instead, both callers are accepted. *)

Definition trusting (id: ident) (sg: fsig) (main: ident) : bool :=
  check (PTree_Properties.of_list claim_list) (PTree.set id sg trusted) (starting_at main prog).

Example wrong_signatures_must_not_be_trusted:
  trusting _widget_peek (mk_fsig [PBorrow] RNone) _bad_claim_peek = true
  /\ trusting _widget_stale (mk_fsig [PMove] (RMoveOf 0)) _bad_claim_stale = true.
Proof. split; vm_compute; reflexivity. Qed.

(** What the two functions really do can be claimed, and then the callers are
  rejected. *)

Example right_claims_reject_callers:
  let cl := (_widget_peek, mk_fsig [PDrop] RNone) :: claim_list in
  accepts_with cl _ok_functions = true /\ accepts_with cl _bad_claim_peek = false.
Proof. split; vm_compute; reflexivity. Qed.
