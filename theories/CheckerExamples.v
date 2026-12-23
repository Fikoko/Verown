(** * The checker on small programs

  The Clight code is written by hand, not produced by [clightgen]. *)

From compcert Require Import Coqlib Maps Integers AST Errors Values.
From compcert Require Import Ctypes Cop Clight.
From Verown Require Import Ownership ClightMonitor Checker Examples.

Local Open Scope positive_scope.

(** ** Function bodies *)

Definition _main : ident := 20.
Definition _g : ident := 21.           (**r global variable *)
Definition _v : ident := 22.           (**r local variable of type [int *] *)
Definition _ptr : ident := 23.         (**r fields *)
Definition _other : ident := 24.

Fixpoint seq (l: list statement) : statement :=
  match l with nil => Sskip | s :: l' => Ssequence s (seq l') end.

Definition main_fn (l: list statement) : function :=
  mkfunction int_t cc_default nil ((_o, owned_t) :: (_v, ptr_t) :: nil) nil (seq l).

Definition accepts (l: list statement) : bool := check_function specs (main_fn l).

Definition s_alloc (id: ident) := Scall (Some id) (fn _mem_alloc) (num 4 :: nil).
Definition s_free (id: ident) := Scall None (fn _mem_free) (temp id :: nil).
Definition s_wrap := Ssequence (Scall (Some _t) (fn _wrap) (temp _p :: nil))
                               (Sassign (Evar _o owned_t) (Etempvar _t owned_t)).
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

(** [o.ptr = p; o.other = q;] One variable cannot stand for two resources. *)
Example reject_two_in_one_structure:
  let field f := Efield (Evar _o owned_t) f ptr_t in
  accepts (s_alloc _p :: s_alloc _q :: Sassign (field _ptr) (temp _p)
           :: Sassign (field _other) (temp _q) :: nil) = false.
Proof. vm_compute. reflexivity. Qed.

(** ** Correct code that is rejected all the same *)

Example reject_loop:
  accepts (Sloop Sbreak Sskip :: nil) = false.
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
  exists p; split; auto. apply check_sound.
  assert (C: match whole good_body with OK p => check specs p | Error _ => false end = true)
    by (vm_compute; reflexivity).
  rewrite W in C. exact C.
Qed.

Example whole_program_rejected:
  match whole (s_alloc _p :: s_free _p :: s_free _p :: s_return :: nil) with
  | OK p => check specs p = false
  | Error _ => False
  end.
Proof. vm_compute. reflexivity. Qed.
