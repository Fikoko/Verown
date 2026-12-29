(** * The monitor on small examples

  These run [ghost_step] on hand-written Clight statements and check the verdict
  by computation. They test the definitions, including every row of the table in
  the milestone 1 design. They are not produced by [clightgen], and they show
  what the monitor says about a given sequence of states, not that a Clight
  execution goes through it. *)

From compcert Require Import Coqlib Maps Integers AST Values Memory.
From compcert Require Import Ctypes Cop Clight.
From Verown Require Import Ownership ClightMonitor.

Local Open Scope positive_scope.

(** ** Names, types and signatures *)

Definition _mem_alloc : ident := 1.
Definition _mem_free : ident := 2.
Definition _wrap : ident := 3.
Definition _unwrap : ident := 4.
Definition _borrow : ident := 5.
Definition _drop : ident := 6.
Definition _release : ident := 7.      (**r an ordinary function, no signature *)
Definition _owned_T : ident := 8.
Definition _o : ident := 10.           (**r local variable of type [owned_T] *)
Definition _p : ident := 11.
Definition _q : ident := 12.
Definition _b : ident := 13.
Definition _t : ident := 14.
Definition _x : ident := 15.
Definition _pp : ident := 16.

(** As [clightgen] does, a structure is returned through an extra first argument. *)

Definition specs : spec :=
  PTree.set _mem_alloc (mk_fsig (PIgnore :: nil) ROwned)
  (PTree.set _mem_free (mk_fsig (PDrop :: nil) RNone)
  (PTree.set _wrap (mk_fsig_out (PIgnore :: PMove :: nil) (RMoveOf 1) (Some 0%nat))
  (PTree.set _unwrap (mk_fsig (PMove :: nil) (RMoveOf 0))
  (PTree.set _borrow (mk_fsig (PBorrow :: nil) (RBorrowOf 0))
  (PTree.set _drop (mk_fsig (PDrop :: PIgnore :: nil) RNone)
  (PTree.empty _)))))).

Definition int_t : type := Tint I32 Signed noattr.
Definition ptr_t : type := Tpointer int_t noattr.
Definition owned_t : type := Tstruct _owned_T noattr.
Definition fun_t : type := Tfunction nil Tvoid cc_default.

Definition temp (id: ident) : expr := Etempvar id ptr_t.
Definition fn (id: ident) : expr := Evar id fun_t.
Definition num (n: Z) : expr := Econst_int (Int.repr n) int_t.
Definition addr_o : expr := Eaddrof (Evar _o owned_t) (Tpointer owned_t noattr).
Definition deref (id: ident) : expr := Ederef (temp id) int_t.

(** ** Running the monitor on straight-line code *)

Definition f0 : function :=
  mkfunction Tvoid cc_default nil ((_o, owned_t) :: nil) nil Sskip.
Definition release_fn : function :=
  mkfunction Tvoid cc_default ((_x, ptr_t) :: nil) nil nil Sskip.
Definition e0 : env := PTree.set _o (1, owned_t) empty_env.
Definition le0 : temp_env := PTree.empty val.

Definition at_stmt (s: statement) : state := State f0 s Kstop e0 le0 Mem.empty.
Definition returning (optid: option ident) : state :=
  Returnstate Vundef (Kcall optid f0 e0 le0 Kstop) Mem.empty.

(** A primitive call, from the call to its return. *)
Definition call (optid: option ident) (id: ident) (al: list expr) : list state :=
  at_stmt (Scall optid (fn id) al) :: returning optid :: nil.

Definition stmt (s: statement) : list state := at_stmt s :: nil.

Fixpoint drive (l: list state) (g: ghost) : M ghost :=
  match l with
  | nil => ret g
  | s :: l' => bind (ghost_step (PTree.empty _) specs g s) (drive l')
  end.

Inductive verdict : Type := Accept | Reject (v: violation).

Definition verdict_of (l: list (list state)) : verdict :=
  match drive (concat l) ghost_init ledger_init with
  | Ok _ => Accept
  | Bad v => Reject v
  end.

(** Fragments of C. *)

Definition alloc_p := call (Some _p) _mem_alloc (num 4 :: nil).    (* p = mem_alloc(4); *)
Definition wrap_p := call None _wrap (addr_o :: temp _p :: nil).   (* wrap(&o, p); *)
Definition borrow_o := call (Some _b) _borrow (addr_o :: nil).     (* b = borrow(&o); *)
Definition unwrap_o := call (Some _q) _unwrap (addr_o :: nil).     (* q = unwrap(&o); *)
Definition drop_o := call None _drop (addr_o :: fn _mem_free :: nil). (* drop(&o, mem_free); *)
Definition free (id: ident) := call None _mem_free (temp id :: nil).
Definition read (id: ident) := stmt (Sset _x (deref id)).          (* x = *id; *)
Definition write (id: ident) := stmt (Sassign (deref id) (num 0)). (* *id = 0; *)

(** ** The table of the milestone 1 design *)

Example wrap_borrow_read_drop:
  verdict_of (alloc_p :: wrap_p :: borrow_o :: read _b :: drop_o :: nil) = Accept.
Proof. vm_compute. reflexivity. Qed.

Example wrap_unwrap_free:
  verdict_of (alloc_p :: wrap_p :: unwrap_o :: free _q :: nil) = Accept.
Proof. vm_compute. reflexivity. Qed.

(** Not a stuck state in Clight. *)
Example write_after_wrap:
  exists h, verdict_of (alloc_p :: wrap_p :: write _p :: nil) = Reject (UseAfterMove h).
Proof. eexists. vm_compute. reflexivity. Qed.

Example unwrap_twice:
  exists h, verdict_of (alloc_p :: wrap_p :: unwrap_o :: unwrap_o :: nil)
            = Reject (MoveAfterMove h).
Proof. eexists. vm_compute. reflexivity. Qed.

(** Not a stuck state in Clight. *)
Example drop_twice:
  exists h, verdict_of (alloc_p :: wrap_p :: drop_o :: drop_o :: nil)
            = Reject (DoubleDrop h).
Proof. eexists. vm_compute. reflexivity. Qed.

Example read_dead_borrow:
  exists h, verdict_of (alloc_p :: wrap_p :: borrow_o :: drop_o :: read _b :: nil)
            = Reject (UseAfterDrop h).
Proof. eexists. vm_compute. reflexivity. Qed.

Example free_after_wrap_and_drop:
  exists h, verdict_of (alloc_p :: wrap_p :: drop_o :: free _p :: nil)
            = Reject (DropAfterMove h).
Proof. eexists. vm_compute. reflexivity. Qed.

(** ** Other cases *)

(** Holding a dead borrow is allowed, as long as it is not used. *)
Example hold_dead_borrow:
  verdict_of (alloc_p :: wrap_p :: borrow_o :: drop_o
              :: stmt (Sset _q (temp _b)) :: nil) = Accept.
Proof. vm_compute. reflexivity. Qed.

(** A copy stands for the same handle, so it is moved along with the original. *)
Example copy_then_move:
  exists h, verdict_of (alloc_p :: stmt (Sset _q (temp _p)) :: wrap_p
                        :: read _q :: nil) = Reject (UseAfterMove h).
Proof. eexists. vm_compute. reflexivity. Qed.

Example free_a_borrow:
  exists h, verdict_of (alloc_p :: wrap_p :: borrow_o :: free _b :: nil)
            = Reject (DropOfBorrow h).
Proof. eexists. vm_compute. reflexivity. Qed.

(** Comparing a freed pointer with [NULL] is a use. *)
Example test_after_free:
  exists h, verdict_of (alloc_p :: free _p
                        :: stmt (Sifthenelse (temp _p) Sskip Sskip) :: nil)
            = Reject (UseAfterDrop h).
Proof. eexists. vm_compute. reflexivity. Qed.

(** A function without a signature is followed:
  [void release(int *x) { mem_free(x); }] *)
Definition release_p : list state :=
  at_stmt (Scall None (fn _release) (temp _p :: nil))
  :: Callstate (Internal release_fn) nil Kstop Mem.empty
  :: call None _mem_free (temp _x :: nil)
  ++ returning None :: nil.

Example free_inside_function:
  exists h, verdict_of (alloc_p :: release_p :: read _p :: nil)
            = Reject (UseAfterDrop h).
Proof. eexists. vm_compute. reflexivity. Qed.

(** ** A known gap

  A pointer stored in memory through another pointer, then loaded back, is no
  longer tracked. This use after free is stuck in Clight, but not reported here:
  [*pp = p; mem_free(p); q = *pp; x = *q;] *)
Example escape_through_memory:
  let pp := Ederef (Etempvar _pp (Tpointer ptr_t noattr)) ptr_t in
  verdict_of (alloc_p :: stmt (Sassign pp (temp _p)) :: free _p
              :: stmt (Sset _q pp) :: read _q :: nil) = Accept.
Proof. vm_compute. reflexivity. Qed.
