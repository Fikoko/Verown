(** * The checker on small programs

  The Clight code is written by hand, not produced by [clightgen]. *)

From compcert Require Import Coqlib Maps Integers AST Errors Values.
From compcert Require Import Ctypes Cop Clight.
From Verown Require Import Ownership ClightMonitor Checker Examples Escape Primitives.

Local Open Scope positive_scope.

(** ** Function bodies *)

Definition _main : ident := 20.
Definition _g : ident := 21.           (**r global variable *)
Definition _v : ident := 22.           (**r local variable of type [int *] *)
Definition _ptr : ident := 23.         (**r fields *)
Definition _other : ident := 24.

Fixpoint seq (l: list statement) : statement :=
  match l with nil => Sskip | s :: l' => Ssequence s (seq l') end.

(** As [clightgen] does, a structure is returned through an extra first argument. *)

Definition specs : spec :=
  PTree.set _wrap (mk_fsig_out (PIgnore :: PMove :: nil) (RMoveOf 1) (Some 0%nat)) Examples.specs.

Definition main_fn (l: list statement) : function :=
  mkfunction int_t cc_default nil ((_o, owned_t) :: (_v, ptr_t) :: nil) nil (seq l).

Definition accepts (l: list statement) : bool := check_function specs no_claims (mk_outlook (fun _ => MayReach _main) (PTree.empty composite)) (main_fn l).

Definition s_alloc (id: ident) := Scall (Some id) (fn _mem_alloc) (num 4 :: nil).
Definition s_free (id: ident) := Scall None (fn _mem_free) (temp id :: nil).
Definition s_wrap :=                                               (* wrap(&o, p); *)
  Scall None (Evar _wrap (Tfunction (Tpointer owned_t noattr :: ptr_t :: nil) Tvoid cc_default))
        (addr_o :: temp _p :: nil).
Definition s_borrow := Scall (Some _b) (fn _borrow) (addr_o :: nil).
Definition s_unwrap := Scall (Some _q) (fn _unwrap) (addr_o :: nil).
Definition s_drop := Scall None (fn _drop) (addr_o :: fn _mem_free :: nil).
Definition s_read (id: ident) := Sset _x (deref id).
Definition s_write (id: ident) := Sassign (deref id) (num 0).
Definition s_return := Sreturn (Some (num 0)).
Definition is_null (id: ident) := Eunop Onotbool (temp id) int_t.

(** ** The table of the milestone 1 design *)

Example accept_wrap_borrow_read_drop:
  accepts (s_alloc _p :: s_wrap :: s_borrow :: s_read _b :: s_drop :: s_return :: nil) = true.
Proof. vm_compute. reflexivity. Qed.

Example accept_wrap_unwrap_free:
  accepts (s_alloc _p :: s_wrap :: s_unwrap :: s_free _q :: s_return :: nil) = true.
Proof. vm_compute. reflexivity. Qed.

Example reject_write_after_wrap:
  accepts (s_alloc _p :: s_wrap :: s_write _p :: nil) = false.
Proof. vm_compute. reflexivity. Qed.

Example reject_unwrap_twice:
  accepts (s_alloc _p :: s_wrap :: s_unwrap :: s_unwrap :: nil) = false.
Proof. vm_compute. reflexivity. Qed.

Example reject_drop_twice:
  accepts (s_alloc _p :: s_wrap :: s_drop :: s_drop :: nil) = false.
Proof. vm_compute. reflexivity. Qed.

Example reject_read_dead_borrow:
  accepts (s_alloc _p :: s_wrap :: s_borrow :: s_drop :: s_read _b :: nil) = false.
Proof. vm_compute. reflexivity. Qed.

Example reject_free_after_wrap_and_drop:
  accepts (s_alloc _p :: s_wrap :: s_drop :: s_free _p :: nil) = false.
Proof. vm_compute. reflexivity. Qed.

(** ** Branches *)

(** [if (!p) return 0; *p = 0; mem_free(p);] *)
Example accept_null_check:
  accepts (s_alloc _p :: Sifthenelse (is_null _p) s_return Sskip
           :: s_write _p :: s_free _p :: s_return :: nil) = true.
Proof. vm_compute. reflexivity. Qed.

(** Freed on one path only, then used. *)
Example reject_free_on_one_path:
  accepts (s_alloc _p :: Sifthenelse (num 1) (s_free _p) Sskip :: s_read _p :: nil) = false.
Proof. vm_compute. reflexivity. Qed.

(** ** Loops

  [s_while] and [s_for] are what [clightgen] produces for [while] and [for]. *)

Definition s_while (c: expr) (body: statement) : statement :=
  Sloop (Ssequence (Sifthenelse c Sskip Sbreak) body) Sskip.
Definition s_for (body step: statement) : statement :=
  Sloop (Ssequence (Sifthenelse (temp _x) Sskip Sbreak) body) step.
Definition s_set (id1 id2: ident) := Sset id1 (temp id2).

Example accept_empty_loop:
  accepts (Sloop Sbreak Sskip :: nil) = true.
Proof. vm_compute. reflexivity. Qed.

(** [while (x) *p = 0; mem_free(p);] *)
Example accept_use_in_loop:
  accepts (s_alloc _p :: s_while (temp _x) (s_write _p) :: s_free _p :: nil) = true.
Proof. vm_compute. reflexivity. Qed.

(** [while (x) { p = mem_alloc(4); *p = 0; mem_free(p); }] *)
Example accept_alloc_and_free_in_loop:
  accepts (s_while (temp _x) (seq (s_alloc _p :: s_write _p :: s_free _p :: nil)) :: nil) = true.
Proof. vm_compute. reflexivity. Qed.

(** The resource is replaced on each iteration:
  [p = mem_alloc(4); while (x) { mem_free(p); p = mem_alloc(4); } mem_free(p);] *)
Example accept_replace_in_loop:
  accepts (s_alloc _p :: s_while (temp _x) (seq (s_free _p :: s_alloc _p :: nil))
           :: s_free _p :: nil) = true.
Proof. vm_compute. reflexivity. Qed.

(** Two owners trade places on each iteration, and are both freed after it. *)
Example accept_swap_in_loop:
  accepts (s_alloc _p :: s_alloc _q
           :: s_while (temp _x) (seq (s_set _t _p :: s_set _p _q :: s_set _q _t :: nil))
           :: s_free _p :: s_free _q :: nil) = true.
Proof. vm_compute. reflexivity. Qed.

(** Wrap, borrow, read and drop, on each iteration. *)
Example accept_wrapper_in_loop:
  accepts (s_while (temp _x)
             (seq (s_alloc _p :: s_wrap :: s_borrow :: s_read _b :: s_drop :: nil)) :: nil) = true.
Proof. vm_compute. reflexivity. Qed.

(** Leaving with [break] after freeing, skipping the [mem_free] that follows with
  [return], and [continue]. *)
Example accept_break_continue_return:
  accepts (s_alloc _p
           :: s_for (seq (Sifthenelse (deref _p) Scontinue Sskip
                          :: Sifthenelse (num 1) (seq (s_free _p :: s_return :: nil)) Sskip
                          :: Sifthenelse (num 1) Sbreak Sskip :: nil)) (s_read _p)
           :: s_free _p :: nil) = true.
Proof. vm_compute. reflexivity. Qed.

Example accept_nested_loops:
  accepts (s_alloc _p
           :: s_while (temp _x) (seq
                (s_alloc _q :: s_while (temp _x) (seq (s_read _p :: s_write _q :: nil))
                 :: s_free _q :: s_free _p :: s_alloc _p :: nil))
           :: s_free _p :: nil) = true.
Proof. vm_compute. reflexivity. Qed.

(** Freed on every iteration: the second one is a double drop. *)
Example reject_free_in_loop:
  accepts (s_alloc _p :: s_while (temp _x) (s_free _p) :: nil) = false.
Proof. vm_compute. reflexivity. Qed.

(** Wrapped on every iteration: the second one moves a moved pointer. *)
Example reject_move_in_loop:
  accepts (s_alloc _p :: s_while (temp _x) s_wrap :: nil) = false.
Proof. vm_compute. reflexivity. Qed.

(** Each iteration reads what the previous one freed:
  [while (x) { x = *q; q = mem_alloc(4); mem_free(q); }] *)
Example reject_use_of_previous_iteration:
  accepts (s_alloc _q :: s_while (temp _x)
             (seq (s_read _q :: s_alloc _q :: s_free _q :: nil)) :: nil) = false.
Proof. vm_compute. reflexivity. Qed.

(** The error appears only on the third iteration, as [p] is freed, and then
  copied from variable to variable until it is read. *)
Example reject_error_after_several_iterations:
  accepts (s_alloc _p :: s_alloc _q :: s_alloc _t :: s_free _p
           :: s_while (temp _x) (seq (s_read _t :: s_set _t _q :: s_set _q _p :: nil))
           :: nil) = false.
Proof. vm_compute. reflexivity. Qed.

(** Freed in the loop on one path, then used after it. *)
Example reject_use_after_loop:
  accepts (s_alloc _p :: s_while (temp _x) (seq (s_free _p :: Sbreak :: nil))
           :: s_read _p :: nil) = false.
Proof. vm_compute. reflexivity. Qed.

(** The borrow survives the loop, but its owner may have been replaced. *)
Example reject_borrow_across_replacement:
  accepts (s_alloc _p :: s_wrap :: s_borrow
           :: s_while (temp _x) (seq (s_drop :: s_alloc _p :: s_wrap :: nil))
           :: s_read _b :: nil) = false.
Proof. vm_compute. reflexivity. Qed.

(** The last rejections are for the final or repeated use: without it, the same
  loops are accepted. *)
Example accept_without_the_error:
  forallb accepts
    ((s_alloc _q :: s_while (temp _x) (seq (s_alloc _q :: s_free _q :: nil)) :: nil)
     :: (s_alloc _p :: s_alloc _q :: s_alloc _t :: s_free _p
         :: s_while (temp _x) (seq (s_set _t _q :: s_set _q _p :: nil)) :: nil)
     :: (s_alloc _p :: s_while (temp _x) (seq (s_free _p :: Sbreak :: nil)) :: nil)
     :: (s_alloc _p :: s_wrap :: s_borrow
         :: s_while (temp _x) (seq (s_drop :: s_alloc _p :: s_wrap :: nil)) :: nil)
     :: nil) = true.
Proof. vm_compute. reflexivity. Qed.

(** Freed in the step of a [for] loop, reached through [continue]. *)
Example reject_free_in_step:
  accepts (s_alloc _p :: s_for Scontinue (s_free _p) :: nil) = false.
Proof. vm_compute. reflexivity. Qed.

(** ** Code the monitor cannot follow

  Each of these hides a use after free from the monitor. *)

(** [*pp = p; mem_free(p); q = *pp; x = *q;] The monitor alone accepts this:
  see [escape_through_memory]. *)
Example reject_escape_through_memory:
  let pp := Ederef (Etempvar _pp (Tpointer ptr_t noattr)) ptr_t in
  accepts (s_alloc _p :: Sassign pp (temp _p) :: s_free _p
           :: Sset _q pp :: s_read _q :: nil) = false.
Proof. vm_compute. reflexivity. Qed.

(** [g = p;] with [g] a global variable. *)
Example reject_escape_to_global:
  accepts (s_alloc _p :: Sassign (Evar _g ptr_t) (temp _p) :: nil) = false.
Proof. vm_compute. reflexivity. Qed.

(** [pp = &v; v = p; q = *pp;] *)
Example reject_load_through_address:
  accepts (s_alloc _p :: Sset _pp (Eaddrof (Evar _v ptr_t) (Tpointer ptr_t noattr))
           :: Sassign (Evar _v ptr_t) (temp _p)
           :: Sset _q (Ederef (Etempvar _pp (Tpointer ptr_t noattr)) ptr_t) :: nil) = false.
Proof. vm_compute. reflexivity. Qed.

(** [v = p; x = *(long * )&v; free(p); free(x);] The pointer is loaded as an integer. *)
Example reject_load_as_integer:
  accepts (s_alloc _p :: Sassign (Evar _v ptr_t) (temp _p)
           :: Sset _x (Ederef (Ecast (Eaddrof (Evar _v ptr_t) (Tpointer ptr_t noattr))
                                     (Tpointer (Tlong Signed noattr) noattr))
                              (Tlong Signed noattr))
           :: s_free _p :: Scall None (fn _mem_free) (Etempvar _x (Tlong Signed noattr) :: nil)
           :: nil) = false.
Proof. vm_compute. reflexivity. Qed.

(** [o.ptr = p; o.other = q;] One variable cannot stand for two resources. *)
Example reject_two_in_one_structure:
  let field f := Efield (Evar _o owned_t) f ptr_t in
  accepts (s_alloc _p :: s_alloc _q :: Sassign (field _ptr) (temp _p)
           :: Sassign (field _other) (temp _q) :: nil) = false.
Proof. vm_compute. reflexivity. Qed.

(** ** Correct code that is rejected all the same *)

(** The first iteration frees [p] and leaves the loop at once, but the checker
  does not know the value of the condition. *)
Example reject_loop_that_runs_once:
  accepts (s_alloc _p :: s_while (num 1) (s_free _p) :: nil) = false.
Proof. vm_compute. reflexivity. Qed.

Example reject_call_without_signature:
  accepts (Scall None (fn _release) nil :: nil) = false.
Proof. vm_compute. reflexivity. Qed.

(** ** A whole program

<<
    int main(void) {
      int *p = mem_alloc(4);
      if (!p) return 0;
      *p = 0;
      mem_free(p);
      return 0;
    }
>>
  Here [mem_alloc] and [mem_free] are CompCert's [malloc] and [free]. *)

Definition whole (l: list statement) : res program :=
  make_program nil
    ((_mem_alloc, Gfun (External EF_malloc (Tlong Unsigned noattr :: nil) (Tpointer Tvoid noattr) cc_default))
     :: (_mem_free, Gfun (External EF_free (Tpointer Tvoid noattr :: nil) Tvoid cc_default))
     :: (_main, Gfun (Internal (mkfunction int_t cc_default nil nil nil (seq l)))) :: nil)
    (_main :: nil) _main.

Definition good_body :=
  s_alloc _p :: Sifthenelse (is_null _p) s_return Sskip
  :: s_write _p :: s_free _p :: s_return :: nil.

Example whole_program_obeys:
  exists p, whole good_body = OK p /\ obeys specs p.
Proof.
  destruct (whole good_body) as [p | msg] eqn:W; [ | discriminate W].
  exists p; split; auto. apply (check_sound no_claims).
  assert (C: match whole good_body with OK p => check no_claims specs p | Error _ => false end = true)
    by (vm_compute; reflexivity).
  rewrite W in C. exact C.
Qed.

(** The primitives of this program are [honest], so the theorems of [Escape] apply to it
  without any assumption. *)

Example whole_program_safe:
  exists p, whole good_body = OK p /\
  forall f s k e le m E fl al rs L B b r,
    observed specs p (State f s k e le m, mk_ghost (Followed E) fl al rs, L) B ->
    accesses (globalenv p) (State f s k e le m) b ->
    B b = Some r ->
    is_live (own L) r = true.
Proof.
  destruct (whole good_body) as [p | msg] eqn:W; [ | discriminate W].
  exists p; split; auto.
  assert (C: match whole good_body with
             | OK p => check no_claims specs p && only_malloc_free specs p
             | Error _ => false end = true) by (vm_compute; reflexivity).
  rewrite W in C. apply andb_true_iff in C. destruct C as [C1 C2].
  intros. eapply no_access_after_release with (cl := no_claims); eauto.
  apply only_malloc_free_honest; auto.
Qed.

Example whole_program_rejected:
  match whole (s_alloc _p :: s_free _p :: s_free _p :: s_return :: nil) with
  | OK p => check no_claims specs p = false
  | Error _ => False
  end.
Proof. vm_compute. reflexivity. Qed.
