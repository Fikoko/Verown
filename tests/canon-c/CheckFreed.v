(** * Programs that use Canon-C's wrappers free everything

  For these programs it is proved that when they return, [free] has taken back every block that
  [malloc] returned. No signature is trusted, neither of a wrapper nor of any other function: the
  proof covers the bodies of the wrappers, and what is in the structures. *)

From Stdlib Require Import List.
From compcert Require Import Coqlib Maps AST Integers Values Memory Smallstep Ctypes Clight.
From Verown Require Import Loose.
From Verown Require Import Ownership ClightMonitor Promises Reach Freed.
From VerownTests Require Import wrappers CheckWrappers.
From VerownTests Require leaks.
Import ListNotations.

(** When [p] returns, what [malloc] returned during the run has been freed. *)

Definition frees_everything (p: Clight.program) : Prop :=
  forall s0 t1 targs tres cc args k1 m1 t2 b o k2 m2 t3 v m,
  initial_state p s0 ->
  star loose_step (globalenv p) s0 t1 (Callstate (External EF_malloc targs tres cc) args k1 m1) ->
  loose_step (globalenv p) (Callstate (External EF_malloc targs tres cc) args k1 m1) t2
    (Returnstate (Vptr b o) k2 m2) ->
  star loose_step (globalenv p) (Returnstate (Vptr b o) k2 m2) t3 (Returnstate v Kstop m) ->
  freed m b o.

Lemma all_freed_from: forall p l, forallb (fun main => all_freed (starting_at main p)) l = true ->
  forall main, In main l -> frees_everything (starting_at main p).
Proof.
  intros p l C main I. rewrite forallb_forall in C. exact (everything_freed _ (C _ I)).
Qed.

Definition proved_programs : list ident :=
  [_ok_wrap_borrow_drop; _ok_wrap_unwrap_free; _ok_borrowed_wrapper; _ok_write_in_loop;
   _ok_wrap_and_drop_in_loop; _ok_functions].

Theorem all_free_everything: forall main, In main proved_programs -> frees_everything (starting_at main prog).
Proof. apply all_freed_from. vm_compute. reflexivity. Qed.

(** This one wraps a new widget on each iteration, and drops it through a function pointer. *)

Theorem wrap_and_drop_in_loop_frees: frees_everything (starting_at _ok_wrap_and_drop_in_loop prog).
Proof. apply all_free_everything. simpl; tauto. Qed.

(** [ok_replace] respects ownership, but it leaks one widget if there is no memory for the other. *)

Example replace_not_proved: all_freed (starting_at _ok_replace prog) = false.
Proof. vm_compute. reflexivity. Qed.

(** A function that returns the block that it made is not a program that frees everything. *)

Example new_returns_one: fates_in (fates_of prog) _widget_new = mk_fate true None nil :: nil.
Proof. vm_compute. reflexivity. Qed.

(** The signatures in [leaks.sig] say that this program releases everything, but one of them is
  wrong: [leaks_drop] is given a function that does not release. So it is not proved. *)

Example wrong_signature_not_proved: all_freed leaks.prog = false.
Proof. vm_compute. reflexivity. Qed.
