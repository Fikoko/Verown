(** * Canon-C's wrappers do what they promise

  [CheckBodies] proves that Canon-C's ownership wrappers do nothing that their signatures do
  not allow. Here it is proved that they do what their signatures promise, if they return:
  - [owned_Widget_wrap] stores the pointer in its result;
  - [owned_Widget_unwrap] returns the pointer that was in the structure;
  - [owned_Widget_drop] releases it, if the function that it is given releases what it gets.

  No signature is assumed, not even for [abort]. The wrappers only call it when a precondition
  fails, and with a pointer in the structure none does. For CompCert's axioms about functions
  without a body, see [Promises]. *)

From Stdlib Require Import String List.
From compcert Require Import Coqlib Maps AST Integers Values Memory Globalenvs Ctypes Clight Clightdefs.
From Verown Require Import Loose.
From Verown Require Import Ownership ClightMonitor Frames Promises.
From VerownTests Require Import wrappers CheckWrappers CheckFunctions.
From VerownTests Require leaks.
Import ListNotations.
Import Clightdefs.ClightNotations.
Local Open Scope clight_scope.

Local Notation ge := (globalenv prog).

(** A call of [f] returns [v]. *)

Definition returns_from (f: function) (args: list val) (m: mem) (v: val) (m': mem) : Prop :=
  exists k, is_call_cont k /\ run_to ge k (Callstate (Internal f) args k m) (Returnstate v k m').

(** The structure at [w] holds the pointer to the resource. *)

Definition holds_pointer (m: mem) (w: val) (b: block) (o: ptrofs) : Prop :=
  Mem.loadv Mptr m w = Some (Vptr b o).

Definition promised (id: ident) (pr: promise) : bool :=
  proj_sumbool (in_dec promise_eq pr (facts_in (promises prog) id)).

Lemma holds_pointer_at_0: forall m w b o, holds_pointer m w b o -> Mem.loadv Mptr m (ahead 0 w) = Some (Vptr b o).
Proof. intros. rewrite ahead_0. assumption. Qed.

Lemma promised_in: forall id pr, promised id pr = true -> In pr (facts_in (promises prog) id).
Proof. unfold promised; intros * P. eapply proj_sumbool_true; eauto. Qed.

(** ** What the check finds *)

Example wrapper_promises:
  promised _owned_Widget_wrap     (mk_promise (Stores 0 0) 1 Direct [])
  && promised _owned_Widget_unwrap   (mk_promise Returns 0 (Boxed 0) [])
  && promised _owned_Widget_borrow   (mk_promise Returns 0 (Boxed 0) [])
  && promised _owned_Widget_borrow   (mk_promise Keeps 0 (Boxed 0) [])
  && promised _owned_Widget_drop     (mk_promise Releases 0 (Boxed 0) [1%nat])
  && promised _borrowed_Widget_from  (mk_promise (Stores 0 0) 1 Direct [])
  && promised _borrowed_Widget_get   (mk_promise Returns 0 (Boxed 0) [])
  && promised _widget_free           frees
  && promised _widget_consume        frees
  && promised _mem_free              frees = true.
Proof. vm_compute. reflexivity. Qed.

Ltac found := apply promised_in; vm_compute; reflexivity.

(** ** What that means *)

Theorem wrap_stores: forall r p b o m v m',
  returns_from f_owned_Widget_wrap [r; p] m v m' ->
  p = Vptr b o -> Mem.valid_block m b ->
  (exists br o1, r = Vptr br o1 /\ Mem.valid_block m br) ->
  holds_pointer m' r b o.
Proof.
  intros * (k & KC & R) -> VB (br & o1 & -> & VR).
  assert (P: keeps ge (Internal f_owned_Widget_wrap) (mk_promise (Stores 0 0) 1 Direct [])).
  { apply promises_kept_by with (id := _owned_Widget_wrap); [found | reflexivity]. }
  destruct (P k _ m v m' (Vptr b o) b o KC R eq_refl eq_refl VB) as (a & A & L).
- exists br, o1; split; auto.
- intros x [].
- inv A. rewrite ahead_0 in L. exact L.
Qed.

Theorem unwrap_returns: forall w b o m v m',
  returns_from f_owned_Widget_unwrap [w] m v m' ->
  holds_pointer m w b o -> Mem.valid_block m b ->
  v = Vptr b o.
Proof.
  intros * (k & KC & R) H VB.
  assert (P: keeps ge (Internal f_owned_Widget_unwrap) (mk_promise Returns 0 (Boxed 0) [])).
  { apply promises_kept_by with (id := _owned_Widget_unwrap); [found | reflexivity]. }
  exact (P k _ m v m' w b o KC R eq_refl (holds_pointer_at_0 _ _ _ _ H) VB I (fun x F => False_ind _ F)).
Qed.

Theorem drop_releases: forall w f fd b o m v m',
  returns_from f_owned_Widget_drop [w; f] m v m' ->
  holds_pointer m w b o -> Mem.valid_block m b ->
  Genv.find_funct ge f = Some fd -> releases_first ge fd ->
  freed m' b o.
Proof.
  intros * (k & KC & R) H VB FF RF.
  assert (P: keeps ge (Internal f_owned_Widget_drop) (mk_promise Releases 0 (Boxed 0) [1%nat])).
  { apply promises_kept_by with (id := _owned_Widget_drop); [found | reflexivity]. }
  refine (P k _ m v m' w b o KC R eq_refl (holds_pointer_at_0 _ _ _ _ H) VB I _).
  intros x [<- | []]. exists f, fd. auto.
Qed.

(** The tests pass [widget_free] to it, which does release what it gets. *)

Theorem widget_free_releases: releases_first ge (Internal f_widget_free).
Proof.
  destruct (has_symbol prog _widget_free (Internal f_widget_free) eq_refl) as (b & S & F).
  apply promises_free with (id := _widget_free) (b1 := b); auto. found.
Qed.

Corollary drop_with_widget_free_releases: forall w bf b o m v m',
  Genv.find_symbol ge _widget_free = Some bf ->
  returns_from f_owned_Widget_drop [w; Vptr bf Ptrofs.zero] m v m' ->
  holds_pointer m w b o -> Mem.valid_block m b ->
  freed m' b o.
Proof.
  intros * S R H VB.
  destruct (has_symbol prog _widget_free (Internal f_widget_free) eq_refl) as (b1 & S1 & F1).
  assert (b1 = bf) by congruence. subst b1.
  refine (drop_releases w _ (Internal f_widget_free) b o m v m' R H VB _ widget_free_releases).
  rewrite Genv.find_funct_find_funct_ptr. exact F1.
Qed.

(** ** Wrappers that do not keep their promise *)

Definition broken (sp: spec) (p: program) : list ident :=
  map fst (filter (fun x => existsb (fun y => match snd y with None => true | Some _ => false end) (snd x))
             (delivery sp p)).

Definition forgetful : spec := PTree_Properties.of_list
  [ (leaks._free,              mk_fsig [PDrop] RNone);
    (leaks._fine_wrap,         mk_fsig_out [PIgnore; PMove] (RMoveOf 1) (Some 0%nat));
    (leaks._fine_unwrap,       mk_fsig [PMove] (RMoveOf 0));
    (leaks._fine_drop,         mk_fsig [PDrop] RNone);
    (leaks._fine_last,         mk_fsig [PDrop] RNone);
    (leaks._leaks_unwrap,      mk_fsig [PMove; PBorrow] (RMoveOf 0));
    (leaks._forgets_drop,      mk_fsig [PDrop] RNone);
    (leaks._forgets_sometimes, mk_fsig [PDrop; PIgnore] RNone);
    (leaks._forgets_unwrap,    mk_fsig [PMove] (RMoveOf 0));
    (leaks._forgets_wrap,      mk_fsig_out [PIgnore; PMove] (RMoveOf 1) (Some 0%nat)) ].

Definition same (l1 l2: list ident) : bool :=
  forallb (fun x => existsb (Pos.eqb x) l2) l1 && forallb (fun x => existsb (Pos.eqb x) l1) l2.

Example forgetful_found:
  same (broken forgetful leaks.prog)
    [ leaks._leaks_unwrap; leaks._forgets_drop; leaks._forgets_sometimes;
      leaks._forgets_unwrap; leaks._forgets_wrap ] = true.
Proof. vm_compute. reflexivity. Qed.

Example wrappers_not_broken: broken trusted prog = [].
Proof. vm_compute. reflexivity. Qed.
