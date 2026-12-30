(** * Trusted functions do what they promise

  [Bodies] and [Inside] prove what a trusted function does not do: keep copies, release what it
  should not, use what it has released. This file proves what it does do. If it returns,
  - it has released the resource that it took as [PDrop];
  - it has returned the pointer that it promised, or stored it in the caller's structure.

  A check follows one resource through the body, along every path. It knows which variables hold
  the pointer, and which structures. The pointer is not null, so it also knows that a branch like
  [if (p == NULL) fail();] is not taken, and need not know what [fail] does.

  No signature of any function is assumed. What is assumed of functions without a body is what
  CompCert assumes: they respect its memory model, so memory that was freed does not come back.
  These are the axioms [external_functions_properties] and [inline_assembly_properties].

  The check looks for everything that the functions of a program can promise, and does not read
  their signatures. *)

From Stdlib Require Import Program.Equality.
From compcert Require Import Coqlib Maps Errors AST Integers Values Memory Memdata Globalenvs Events.
From compcert Require Import Smallstep Ctypes Cop Clight.
From Verown Require Import Loose.
From Verown Require Import Ownership ClightMonitor Checker Provenance Frames Runs Primitives
  Inside Leaks.

(** ** Promises *)

(** An argument is the pointer to the resource, or points to a structure that has it at the offset [d]. *)

Inductive form : Type := Direct | Boxed (d: Z).

(** A pointer, moved by [d] bytes. *)

Definition ahead (d: Z) (v: val) : val := match v with Vptr b o => Vptr b (Ptrofs.add o (Ptrofs.repr d)) | v => v end.

Lemma ahead_0: forall v, ahead 0 v = v.
Proof. destruct v; simpl; auto. change (Ptrofs.repr 0) with Ptrofs.zero. rewrite Ptrofs.add_zero. auto. Qed.

Lemma add_repr: forall x y, Ptrofs.add (Ptrofs.repr x) (Ptrofs.repr y) = Ptrofs.repr (x + y).
Proof. intros. unfold Ptrofs.add. apply Ptrofs.eqm_samerepr. apply Ptrofs.eqm_add; apply Ptrofs.eqm_sym, Ptrofs.eqm_unsigned_repr. Qed.

Lemma ahead_ahead: forall x y v, ahead y (ahead x v) = ahead (x + y) v.
Proof. destruct v; simpl; auto. rewrite Ptrofs.add_assoc, add_repr. auto. Qed.

Lemma ahead_ptr: forall d v b o, ahead d v = Vptr b o -> exists o1, v = Vptr b o1.
Proof. intros * S. destruct v; try discriminate S. inv S. eauto. Qed.

Inductive act : Type :=
  | Releases            (**r releases the resource *)
  | Returns             (**r returns the pointer *)
  | Stores (n: nat) (d: Z)   (**r stores the pointer [d] bytes after where parameter [n] points to *)
  | Keeps               (**r leaves the pointer in the structure *)
  | Leaves.             (**r changes no memory: what can still be read in the end was there before *)

(** [does] is about the resource of the argument [param]. It only holds if the arguments [needs]
  point to functions that release the resource of their first argument. *)

Record promise : Type := mk_promise { does: act; param: nat; how: form; needs: list nat }.

Definition frees : promise := mk_promise Releases 0 Direct nil.

Definition leaves : promise := mk_promise Leaves 0 Direct nil.

Definition carries (h: form) (m: mem) (v: val) (b: block) (o: ptrofs) : Prop :=
  match h with Direct => v = Vptr b o | Boxed d => Mem.loadv Mptr m (ahead d v) = Some (Vptr b o) end.

Definition offset_in (h: form) : Z := match h with Direct => 0 | Boxed d => d end.

(** [free] has taken the resource: the header that [malloc] puts before it does not exist
  any more. Memory never comes back, so this stays true, and [free] cannot take it again. *)

Definition freed (m: mem) (b: block) (o: ptrofs) : Prop :=
  ~ Mem.perm m b (Ptrofs.unsigned o - size_chunk Mptr) Max Nonempty.

Definition done (pr: promise) (vargs: list val) (v: val) (m': mem) (b: block) (o: ptrofs) : Prop :=
  match does pr with
  | Releases => freed m' b o
  | Returns => v = Vptr b o
  | Stores n d => exists a, nth_error vargs n = Some a /\ Mem.loadv Mptr m' (ahead d a) = Some (Vptr b o)
  | Keeps => exists a, nth_error vargs (param pr) = Some a /\ Mem.loadv Mptr m' (ahead (offset_in (how pr)) a) = Some (Vptr b o)
  | Leaves => True
  end.

(** The place to store the pointer exists. *)

Definition target_ok (pr: promise) (vargs: list val) (m: mem) : Prop :=
  match does pr with
  | Stores n _ => exists b o, nth_error vargs n = Some (Vptr b o) /\ Mem.valid_block m b
  | _ => True
  end.

(** For complete runs of at most [N] steps. *)

Definition kept_if (ge: genv) (N: nat) (fd: fundef) (pr: promise) (H: list val -> Prop) : Prop :=
  forall i k vargs m v m' a b o, (i <= N)%nat -> is_call_cont k ->
    runs ge k i (Callstate fd vargs k m) (Returnstate v k m') ->
    nth_error vargs (param pr) = Some a -> carries (how pr) m a b o -> Mem.valid_block m b ->
    target_ok pr vargs m -> H vargs -> done pr vargs v m' b o.

Definition given_frees (ge: genv) (N: nat) (xs: list nat) (vargs: list val) : Prop :=
  forall x, In x xs -> exists v fd, nth_error vargs x = Some v /\ Genv.find_funct ge v = Some fd
    /\ kept_if ge N fd frees (fun _ => True).

Definition frames (ge: genv) (N: nat) (fd: fundef) : Prop :=
  forall i k vargs m v m', (i <= N)%nat -> is_call_cont k ->
    runs ge k i (Callstate fd vargs k m) (Returnstate v k m') ->
  forall c a w, Mem.loadv c m' a = Some w -> Mem.loadv c m a = Some w.

Definition kept_for (ge: genv) (N: nat) (fd: fundef) (pr: promise) : Prop :=
  kept_if ge N fd pr (given_frees ge N (needs pr)) /\ (does pr = Leaves -> frames ge N fd).

(** ** The check *)

(** Where the pointer can be: [d] bytes after the start of a local variable, or after what an argument points to. *)

Inductive cell : Type := CVar (x: ident) (d: Z) | CArg (i: nat) (d: Z).

Definition further (k: Z) (c: cell) : cell := match c with CVar x d => CVar x (d + k) | CArg i d => CArg i (d + k) end.

(** How far [c'] is after [c], in the same variable. *)

Definition between (c c': cell) : option Z :=
  match c, c' with
  | CVar x d, CVar y d' => if peq x y then Some (d' - d) else None
  | CArg i d, CArg j d' => if Nat.eq_dec i j then Some (d' - d) else None
  | _, _ => None end.

Lemma between_further: forall c c' k, between c c' = Some k -> c' = further k c.
Proof.
  intros [x d | i d] [y d' | j d'] k B; simpl in *; try discriminate; [destruct (peq x y) | destruct (Nat.eq_dec i j)]; inv B; f_equal; lia.
Qed.

(** [Yes] is the number 1, such as a test of a pointer that is not null, kept in a variable. [No] is the
  number 0, and [Null] the null pointer. *)

Inductive aval : Type := Item | Addr (c: cell) | Yes | No | Null | Unk.

Definition cell_eq (x y: cell) : {x = y} + {x <> y}.
Proof. decide equality; first [apply peq | apply Nat.eq_dec | apply Z.eq_dec]. Defined.
Definition aval_eq (x y: aval) : {x = y} + {x <> y}.
Proof. decide equality. apply cell_eq. Defined.
Definition form_eq (x y: form) : {x = y} + {x <> y}. Proof. decide equality; apply Z.eq_dec. Defined.
Definition act_eq (x y: act) : {x = y} + {x <> y}. Proof. decide equality; first [apply Nat.eq_dec | apply Z.eq_dec]. Defined.
Definition promise_eq (x y: promise) : {x = y} + {x <> y}.
Proof. decide equality; [apply (list_eq_dec Nat.eq_dec) | apply form_eq | apply Nat.eq_dec | apply act_eq]. Defined.

(** What is known: the variables that hold the pointer or an address, the places that hold the
  pointer, and whether the resource has been released.

  If [free] is called with a pointer that the function has read from a structure, then the memory of that structure could be
  what it releases, as far as this check knows. But if the function reads another pointer from there later, it is still the same: [softs] are
  these places. *)

Record know : Type := Know { tmp: PTree.t aval; cells: list cell; gone: bool; softs: list cell }.

Definition mk_know (t: PTree.t aval) (l: list cell) (g: bool) : know := Know t l g nil.

Definition get (st: know) (x: ident) : aval := match (tmp st)!x with Some a => a | None => Unk end.
Definition has_cell (st: know) (c: cell) : bool := proj_sumbool (in_dec cell_eq c (cells st)).

Definition can_have (st: know) (c: cell) : bool := has_cell st c || proj_sumbool (in_dec cell_eq c (softs st)).

Definition entails (st1 st2: know) : bool :=
  forallb (fun x => proj_sumbool (aval_eq (get st1 (fst x)) (get st2 (fst x)))) (PTree.elements (tmp st2))
  && forallb (has_cell st1) (cells st2) && forallb (can_have st1) (softs st2)
  && implb (gone st2) (gone st1).

Definition meet (a b: know) : know :=
  Know (PTree.combine (fun x y => match x, y with
             | Some x, Some y => if aval_eq x y then Some x else None | _, _ => None end) (tmp a) (tmp b))
    (filter (has_cell b) (cells a)) (gone a && gone b)
    (filter (fun c => can_have b c && negb (has_cell a c && has_cell b c)) (cells a ++ softs a)).

Definition omeet (a b: option know) : option know :=
  match a, b with Some a, Some b => Some (meet a b) | None, x | x, None => x end.

(** If the promise is to release the resource, then it is kept as soon as that has happened, whatever comes next. So where a path that has released it meets another one, only what is known on
  the other one matters: [merge] uses this. *)

Definition releasing (pr: promise) : bool := act_eq (does pr) Releases.

Definition merge (pr: promise) (a b: know) : know :=
  if releasing pr && gone a then b else if releasing pr && gone b then a else meet a b.

Definition omerge (pr: promise) (a b: option know) : option know :=
  match a, b with Some a, Some b => Some (merge pr a b) | None, x | x, None => x end.

Definition implies (pr: promise) (a b: know) : bool := releasing pr && gone a || entails a b.

(** What is known when a statement ends normally, with [break], with [continue]. *)

Record ending : Type := ends { nrm: option know; brk: option know; cnt: option know }.

Definition is_function (ty: type) : bool := match ty with Tfunction _ _ _ => true | _ => false end.
Definition plain_cast (t1 t2: type) : bool := (is_pointer t1 || is_function t1) && is_pointer t2.

Section CHECK.

Variable ce: composite_env.
Variable facts: ident -> list promise.     (**r promises of the functions that can be called *)
Variable pr: promise.                      (**r the promise to check *)
Variable ret: type.
Variable local: ident -> bool.

Definition known (i: nat) : bool :=
  match how pr with Boxed _ => Nat.eqb i (param pr) | Direct => false end
  || match does pr with Stores n _ => Nat.eqb i n | _ => false end.

Definition needed (i: nat) : bool := existsb (Nat.eqb i) (needs pr).

Definition where_is (id f: ident) : option Z :=
  match ce!id with
  | Some co => match field_offset ce f (co_members co) with OK (d, Full) => Some d | _ => None end
  | None => None
  end.

(** The value is a pointer, and not null. *)

Definition solid (v: aval) : bool :=
  match v with
  | Item | Addr (CVar _ _) => true
  | Addr (CArg i _) => known i || needed i
  | Yes | No | Null | Unk => false end.

Definition is_bool (ty: type) : bool := match ty with Tint IBool _ _ => true | _ => false end.
Definition is_int (ty: type) : bool := match ty with Tint _ _ _ => true | _ => false end.

Definition is_zero (a: expr) : bool :=
  match a with Econst_int i (Tint _ _ _) => Int.eq i Int.zero | _ => false end.

(** The value of [a], or its address if [lv]. *)

Fixpoint look (st: know) (lv: bool) (a: expr) : aval :=
  let at_ (ty: type) (ad: aval) :=
    if lv then ad
    else match ad with Addr c => if is_pointer ty && can_have st c then Item else Unk | _ => Unk end in
  match a with
  | Etempvar x _ => if lv then Unk else get st x
  | Ecast a1 ty =>
      if lv then Unk
      else if plain_cast (typeof a1) ty then look st false a1
      else if is_pointer (typeof a1) && is_bool ty && solid (look st false a1) then Yes
      else if is_int (typeof a1) && is_int ty && aval_eq (look st false a1) Yes then Yes
      else if is_int (typeof a1) && is_int ty && aval_eq (look st false a1) No then No
      else if is_pointer ty && is_zero a1 then Null else Unk
  | Econst_int i _ => if lv then Unk else if Int.eq i Int.one then Yes else if Int.eq i Int.zero then No else Unk
  | Eunop Onotbool a1 _ =>
      if lv || negb (is_int (typeof a1)) then Unk
      else match look st false a1 with Yes => No | No => Yes | _ => Unk end
  | Eaddrof a1 _ => if lv then Unk else look st true a1
  | Evar x ty => at_ ty (if local x then Addr (CVar x 0) else Unk)
  | Ederef a1 ty =>
      at_ ty (match look st false a1 with
              | Addr (CArg i d) => if known i then Addr (CArg i d) else Unk
              | Addr c => Addr c
              | _ => Unk end)
  | Efield a1 f ty =>
      at_ ty (match typeof a1 with
                | Tstruct id _ => match where_is id f, look st true a1 with Some d, Addr c => Addr (further d c) | _, _ => Unk end
                | _ => Unk end)
  | _ => Unk
  end.

Definition nonnull (st: know) (a: expr) : bool :=
  is_pointer (typeof a) && solid (look st false a).

Definition is_yes (st: know) (a: expr) : bool :=
  is_int (typeof a) && proj_sumbool (aval_eq (look st false a) Yes).

Definition is_no (st: know) (a: expr) : bool :=
  is_int (typeof a) && proj_sumbool (aval_eq (look st false a) No).

Definition is_none (st: know) (a: expr) : bool :=
  is_pointer (typeof a) && proj_sumbool (aval_eq (look st false a) Null).

(** What a condition is, if that is known. *)

Fixpoint truth (st: know) (a: expr) : option bool :=
  let test a1 a2 := (nonnull st a1 && is_null a2) || (nonnull st a2 && is_null a1) in
  match a with
  | Eunop Onotbool a1 _ => option_map negb (truth st a1)
  | Ebinop Oeq a1 a2 _ => if test a1 a2 then Some false else if is_none st a1 && is_none st a2 then Some true else None
  | Ebinop One a1 a2 _ => if test a1 a2 then Some true else if is_none st a1 && is_none st a2 then Some false else None
  | _ => if nonnull st a || is_yes st a then Some true else if is_none st a || is_no st a then Some false else None
  end.

Definition aligned (ty: type) : bool :=
  zle (size_chunk Mptr) (sizeof ce ty) && Zdivide_dec (align_chunk Mptr) (alignof_blockcopy ce ty).

(** Whether [c] is a place in a variable that is not so far from its start that the offset could overflow. *)

Definition near_start (c: cell) (n: Z) : bool := match c with CVar _ d => zle 0 d && zle (d + n) Ptrofs.modulus | _ => false end.

(** The place in a copy at [c] of the structure at [c2] that has what is at [c0]. *)

Definition copy_places (ty: type) (c c2 c0: cell) : list cell :=
  match between c2 c0 with
  | Some k => if aligned ty && zle 0 k && zle (k + size_chunk Mptr) (sizeof ce ty) && Zdivide_dec (align_chunk Mptr) k
                 && (zeq k 0 || near_start c (sizeof ce ty) && near_start c2 (sizeof ce ty))
              then further k c :: nil else nil
  | None => nil end.

(** The place [c] is before or after a place at [c0] with the type [ty], and not far from it. It need not be in the same structure: a caller
  may give the function a part of a larger one. *)

Definition clear_of (c0: cell) (ty: type) (c: cell) : bool :=
  let sz := sizeof ce ty in
  let far := 4294967296 in
  match between c0 c with
  | Some k => (sz <=? far) && (((sz <=? k) && (k <=? far)) || ((k + size_chunk Mptr <=? 0) && (- far <=? k)))
  | None => false end.

(** After storing, only the place that was written is still known to hold the pointer, and those beside it. *)

Definition store (st: know) (a1 a2: expr) : know :=
  Know (tmp st)
    match look st true a1 with
    | Addr c =>
        filter (clear_of c (typeof a1)) (cells st) ++
        if is_pointer (typeof a1) then
          if plain_cast (typeof a2) (typeof a1) && aval_eq (look st false a2) Item then c :: nil else nil
        else match typeof a1, typeof a2, look st true a2 with
             | Tstruct _ _, Tstruct _ _, Addr c2 => flat_map (copy_places (typeof a1) c c2) (cells st)
             | _, _, _ => nil end
    | _ => nil
    end (gone st)
    match look st true a1 with Addr c => filter (clear_of c (typeof a1)) (softs st) | _ => nil end.

(** *** Calls *)

Definition callee (st: know) (a: expr) : list promise :=
  match a with
  | Evar g (Tfunction _ _ _) => if local g then nil else facts g
  | _ => match look st false a with Addr (CArg i 0) => if needed i then frees :: nil else nil | _ => nil end
  end.

(** What the callee gets for argument [j]. *)

Definition arg (st: know) (al: list expr) (tys: list type) (j: nat) : aval :=
  match nth_error al j, nth_error tys j with
  | Some a, Some ty => if plain_cast (typeof a) ty then look st false a else Unk
  | _, _ => Unk
  end.

Definition arg_frees (st: know) (al: list expr) (tys: list type) (j: nat) : bool :=
  match nth_error al j, nth_error tys j with
  | Some a, Some ty => plain_cast (typeof a) ty && in_dec promise_eq frees (callee st a)
  | _, _ => false
  end.

Definition writable (a: aval) : option cell :=
  match a with
  | Addr (CVar x d) => Some (CVar x d)
  | Addr (CArg i d) => if known i then Some (CArg i d) else None
  | _ => None
  end.

Definition applies (st: know) (al: list expr) (tys: list type) (q: promise) : bool :=
  match how q with
  | Direct => proj_sumbool (aval_eq (arg st al tys (param q)) Item)
  | Boxed d => match arg st al tys (param q) with Addr c => has_cell st (further d c) | _ => false end
  end
  && forallb (arg_frees st al tys) (needs q)
  && match does q with
     | Stores n _ => match writable (arg st al tys n) with Some _ => true | None => false end
     | _ => true end.

Definition call (st: know) (optid: option ident) (a: expr) (al: list expr) (tys: list type) : know :=
  let qs := filter (applies st al tys) (callee st a) in
  Know
    match optid with
    | Some x => PTree.set x (if existsb (fun q => act_eq (does q) Returns) qs then Item else Unk) (tmp st)
    | None => tmp st end
    (flat_map (fun q => match does q with
                        | Stores n d => match writable (arg st al tys n) with Some c => further d c :: nil | None => nil end
                        | Keeps => match how q, arg st al tys (param q) with
                                   | Boxed d, Addr c => further d c :: nil | _, _ => nil end
                        | _ => nil end) qs)
    (gone st || existsb (fun q => act_eq (does q) Releases) qs)
    (if existsb (fun q => act_eq (does q) Leaves) (callee st a) then cells st ++ softs st else nil).

(** *** Statements *)

(** When the function returns [r]. *)

Definition fulfilled (st: know) (r: aval) : bool :=
  match does pr with
  | Releases => gone st
  | Returns => proj_sumbool (aval_eq r Item)
  | Stores n d => has_cell st (CArg n d)
  | Keeps => match how pr with Boxed d => has_cell st (CArg (param pr) d) | Direct => false end
  | Leaves => false
  end.

(** [turn I] is what is known when a loop ends, and when it starts again, if [I] is known at
  its start. *)

Fixpoint repeat_until (n: nat) (turn: know -> option (option know * option know)) (I: know) : option ending :=
  match turn I with
  | None => None
  | Some (out, None) => Some (ends out None None)
  | Some (out, Some again) =>
      if implies pr again I then Some (ends out None None)
      else match n with O => None | S n => repeat_until n turn (merge pr I again) end
  end.

Definition joined (r1 r2: ending) : ending :=
  ends (omerge pr (nrm r1) (nrm r2)) (omerge pr (brk r1) (brk r2)) (omerge pr (cnt r1) (cnt r2)).

Fixpoint exec (s: statement) (st: know) {struct s} : option ending :=
  let next st := Some (ends (Some st) None None) in
  match s with
  | Sskip => next st
  | Sbreak => Some (ends None (Some st) None)
  | Scontinue => Some (ends None None (Some st))
  | Sreturn None => if fulfilled st Unk then Some (ends None None None) else None
  | Sreturn (Some a) =>
      if fulfilled st (if plain_cast (typeof a) ret then look st false a else Unk)
      then Some (ends None None None) else None
  | Sset x a => next (Know (PTree.set x (look st false a) (tmp st)) (cells st) (gone st) (softs st))
  | Sassign a1 a2 => next (store st a1 a2)
  | Scall optid a al =>
      match classify_fun (typeof a) with
      | fun_case_f tys _ _ => next (call st optid a al tys)
      | _ => None end
  | Ssequence s1 s2 =>
      match exec s1 st with
      | Some r1 =>
          match nrm r1 with
          | None => Some r1
          | Some st1 => match exec s2 st1 with
                        | Some r2 => Some (ends (nrm r2) (omerge pr (brk r1) (brk r2)) (omerge pr (cnt r1) (cnt r2)))
                        | None => None end
          end
      | None => None
      end
  | Sifthenelse a s1 s2 =>
      match truth st a with
      | Some true => exec s1 st
      | Some false => exec s2 st
      | None =>
          match exec s1 st, exec s2 st with
          | Some r1, Some r2 =>
              Some (ends (omerge pr (nrm r1) (nrm r2)) (omerge pr (brk r1) (brk r2)) (omerge pr (cnt r1) (cnt r2)))
          | _, _ => None end
      end
  | Sloop s1 s2 =>
      repeat_until 5 (fun I =>
        match exec s1 I with
        | None => None
        | Some r1 =>
            match omerge pr (nrm r1) (cnt r1) with
            | None => Some (brk r1, None)
            | Some M => match exec s2 M with
                        | Some r2 => Some (omerge pr (brk r1) (brk r2), nrm r2)
                        | None => None end
            end
        end) st
  | Sswitch _ sl =>
      match exec_entries sl false st with
      | Some r => Some (ends (omerge pr (nrm r) (brk r)) None (cnt r))
      | None => None end
  | _ => None
  end
(* like a sequence *)
with exec_cases (sl: labeled_statements) (st: know) {struct sl} : option ending :=
  match sl with
  | LSnil => Some (ends (Some st) None None)
  | LScons _ s sl =>
      match exec s st with
      | Some r1 =>
          match nrm r1 with
          | None => Some r1
          | Some st1 => match exec_cases sl st1 with
                        | Some r2 => Some (ends (nrm r2) (omerge pr (brk r1) (brk r2)) (omerge pr (cnt r1) (cnt r2)))
                        | None => None end
          end
      | None => None
      end
  end
(* from each case on, and from the end if there is no [default] *)
with exec_entries (sl: labeled_statements) (dflt: bool) (st: know) {struct sl} : option ending :=
  match sl with
  | LSnil => Some (ends (if dflt then None else Some st) None None)
  | LScons o s sl =>
      match match exec s st with
            | Some r1 =>
                match nrm r1 with
                | None => Some r1
                | Some st1 => match exec_cases sl st1 with
                              | Some r2 => Some (ends (nrm r2) (omerge pr (brk r1) (brk r2)) (omerge pr (cnt r1) (cnt r2)))
                              | None => None end
                end
            | None => None
            end, exec_entries sl (match o with None => true | Some _ => dflt end) st with
      | Some a, Some b => Some (joined a b)
      | _, _ => None end
  end.

Lemma exec_cases_is: forall sl st, exec_cases sl st = exec (seq_of_labeled_statement sl) st.
Proof using.
  induction sl; simpl; intros; auto. destruct (exec s st) as [r | ]; auto. destruct (nrm r); auto. rewrite IHsl. auto.
Qed.

Lemma entries_ok: forall sl st r, exec_entries sl false st = Some r -> forall z,
  exists r1, exec (seq_of_labeled_statement (select_switch z sl)) st = Some r1 /\ part_of joined r1 r.
Proof using.
  intros sl st r E z.
  apply (chosen_entry _ (fun sl => exec (seq_of_labeled_statement sl) st) (fun d sl => exec_entries sl d st) joined); auto.
  intros. simpl. destruct (exec s st) as [r1 | ]; auto. destruct (nrm r1); auto. rewrite exec_cases_is. auto.
Qed.

(** *** Parameters *)

Definition first_value (i: nat) : aval :=
  match how pr with Direct => if Nat.eqb i (param pr) then Item else Addr (CArg i 0) | Boxed _ => Addr (CArg i 0) end.

Fixpoint start (i: nat) (l: list (ident * type)) (t: PTree.t aval) : PTree.t aval :=
  match l with nil => t | (x, _) :: l => start (S i) l (PTree.set x (first_value i) t) end.

Definition first_know (l: list (ident * type)) : know :=
  mk_know (start O l (PTree.empty _)) (match how pr with Boxed d => CArg (param pr) d :: nil | Direct => nil end) false.

End CHECK.

Definition declared (f: function) (x: ident) : bool := existsb (fun y => Pos.eqb x (fst y)) (fn_vars f).

Definition keeps_promise (ce: composite_env) (facts: ident -> list promise) (f: function) (pr: promise) : bool :=
  match exec ce facts pr (fn_return f) (declared f) (fn_body f) (first_know pr (fn_params f)) with
  | Some r =>
      match nrm r with Some st => fulfilled pr st Unk | None => true end
      && match brk r with Some _ => false | None => true end
      && match cnt r with Some _ => false | None => true end
  | None => false
  end.

(** ** All promises of a program *)

Definition promise_ok (p: program) (facts: ident -> list promise) (id: ident) (pr: promise) : bool :=
  match (prog_defmap p)!id with
  | Some (Gfun (Internal f)) => negb (act_eq (does pr) Leaves) && keeps_promise (prog_comp_env p) facts f pr
  | Some (Gfun (External EF_free _ _ _)) => promise_eq pr frees || promise_eq pr leaves
  | _ => false
  end.

Definition facts_in (t: PTree.t (list promise)) (id: ident) : list promise :=
  match t!id with Some l => l | None => nil end.

Definition all_ok (p: program) (t: PTree.t (list promise)) : bool :=
  forallb (fun x => forallb (promise_ok p (facts_in t) (fst x)) (snd x)) (PTree.elements t).

Fixpoint prune_promises (n: nat) (p: program) (t: PTree.t (list promise)) : PTree.t (list promise) :=
  if all_ok p t then t
  else match n with
       | O => PTree.empty _
       | S n => prune_promises n p (PTree.map (fun id l => filter (promise_ok p (facts_in t) id) l) t)
       end.

(** What a function could promise, from the types of its parameters. If a structure has only one pointer, then that is the one. Otherwise, this looks at its start. *)

Definition slot_in (ce: composite_env) (ty: type) : Z :=
  match ty with Tpointer t _ => match Numbers.pointer_slot ce t with Some d => d | None => 0 end | _ => 0 end.

Definition slot_of_arg (ce: composite_env) (tys: list type) (j: nat) : Z :=
  match nth_error tys j with Some ty => slot_in ce ty | None => 0 end.

(** A structure with several pointers has more of them. *)

Definition slots_of_arg (ce: composite_env) (tys: list type) (j: nat) : list Z :=
  match nth_error tys j with
  | Some (Tpointer t _) => match Numbers.pointer_slots ce t with Some l => l | None => nil end | _ => nil end.

Definition more_slots (ce: composite_env) (tys: list type) (j: nat) : list Z :=
  filter (fun d => negb (Z.eqb d (slot_of_arg ce tys j))) (slots_of_arg ce tys j).

(** A function can be given a part of a structure, such as [&d->at], and the pointer is in another part. Then it is at some
  distance from the place that the function gets. These are the distances that the calls in the program lead to: [((g, j), k)] says that a pointer
  can be [k] bytes after what argument [j] of [g] points to, where [k] may be negative. It is only what to try, so nothing has to be proved of it. *)

Definition distance : Type := (ident * nat) * Z.
Definition distance_eq (x y: distance) : {x = y} + {x <> y}.
Proof. decide equality; [apply Z.eq_dec | decide equality; [apply Nat.eq_dec | apply peq]]. Defined.

Fixpoint passes (s: statement) : list (ident * list expr) :=
  match s with
  | Scall _ (Evar g (Tfunction _ _ _)) al => (g, al) :: nil
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => passes s1 ++ passes s2
  | Sswitch _ sl => passes_in sl
  | Slabel _ s => passes s
  | _ => nil
  end
with passes_in (sl: labeled_statements) : list (ident * list expr) :=
  match sl with LSnil => nil | LScons _ s sl => passes s ++ passes_in sl end.

Definition param_distances (id: ident) (f: function) (l: list distance) (x: ident) : list Z :=
  flat_map (fun y : distance => if Pos.eqb (fst (fst y)) id
                     && match nth_error (fn_params f) (snd (fst y)) with Some z => Pos.eqb (fst z) x | None => false end
                     then snd y :: nil else nil) l.

Definition arg_distances (ce: composite_env) (id: ident) (f: function) (l: list distance) (a: expr) : list Z :=
  let whole r := match r with Ederef (Etempvar x _) _ => param_distances id f l x | _ => nil end in
  match a with
  | Etempvar x _ => param_distances id f l x
  | Eaddrof q _ | Efield _ _ _ as q =>
      match Numbers.path ce q with
      | Some (r, d, _) => map (fun k => k - d) (match Numbers.pointer_slot ce (typeof r) with Some s => s :: nil | None => nil end ++ whole r)
      | None => nil end
  | _ => nil end.

Definition more_distances (p: program) (l: list distance) : list distance :=
  nodup distance_eq (l ++ flat_map (fun x => match snd x with
    | Gfun (Internal f) =>
        flat_map (fun c => flat_map (fun y => map (fun k => ((fst c, fst y), k)) (arg_distances (prog_comp_env p) (fst x) f l (snd y)))
                             (combine (seq O (length (snd c))) (snd c))) (passes (fn_body f))
    | _ => nil end) (prog_defs p)).

Definition distances (p: program) : list distance := more_distances p (more_distances p (more_distances p nil)).

Definition distances_to (id: ident) (l: list distance) : list (nat * Z) :=
  flat_map (fun y => if Pos.eqb (fst (fst y)) id then (snd (fst y), snd y) :: nil else nil) l.

(** What to try for one function. *)

Definition candidates (ce: composite_env) (away: list (nat * Z)) (fd: fundef) : list promise :=
  match fd with
  | External EF_free _ _ _ => frees :: leaves :: nil
  | External _ _ _ _ => nil
  | Internal f =>
      let tys := map snd (fn_params f) in
      let at_ (test: type -> bool) := filter (fun j => match nth_error tys j with Some ty => test ty | None => false end)
                                       (seq 0 (length tys)) in
      let fptr ty := match ty with Tpointer t _ => is_function t | _ => false end in
      let data := at_ (fun ty => is_pointer ty && negb (fptr ty)) in
      let functions := at_ fptr in
      flat_map (fun j =>
        flat_map (fun h =>
          flat_map (fun a => mk_promise a j h nil ::
                             match functions with nil => nil | _ => mk_promise a j h functions :: nil end)
            (Releases :: match fn_return f with Tpointer _ _ => Returns :: nil | _ => nil end
             ++ match h with Boxed _ => Keeps :: nil | Direct => nil end
             ++ map (fun n => Stores n (slot_of_arg ce tys n)) (filter (fun n => negb (Nat.eqb n j)) data)))
          (Direct :: Boxed (slot_of_arg ce tys j) :: nil)) data
      ++ flat_map (fun j => flat_map (fun d => mk_promise Releases j (Boxed d) nil ::
           match functions with nil => nil | _ => mk_promise Releases j (Boxed d) functions :: nil end) (more_slots ce tys j)) data
      ++ flat_map (fun j => map (fun d => mk_promise Keeps j (Boxed d) nil)
           (filter (fun d => negb (existsb (fun x => Nat.eqb (fst x) j && Z.eqb (snd x) d) away)) (more_slots ce tys j))) data
      ++ map (fun x => mk_promise Keeps (fst x) (Boxed (snd x)) nil)
           (filter (fun x => existsb (Nat.eqb (fst x)) data && negb (Z.eqb (snd x) (slot_of_arg ce tys (fst x)))) away)
  end.

Definition promises (p: program) : PTree.t (list promise) :=
  let far := distances p in
  let t := fold_left (fun t x => match snd x with Gfun fd => PTree.set (fst x) (candidates (prog_comp_env p) (distances_to (fst x) far) fd) t | _ => t end)
             (prog_defs p) (PTree.empty _) in
  prune_promises (S (length (flat_map snd (PTree.elements t)))) p t.

(** ** What the check finds is true *)

(** *** Memory that is gone stays gone *)

Definition older (m m': mem) : Prop :=
  (forall b, Mem.valid_block m b -> Mem.valid_block m' b)
  /\ forall b x q, Mem.valid_block m b -> Mem.perm m' b x Max q -> Mem.perm m b x Max q.

Lemma older_refl: forall m, older m m. Proof. split; auto. Qed.
Lemma older_trans: forall a b c, older a b -> older b c -> older a c.
Proof. intros * [A1 A2] [B1 B2]. split; auto. Qed.

Lemma older_store: forall c m b o v m', Mem.store c m b o v = Some m' -> older m m'.
Proof. split; intros. eapply Mem.store_valid_block_1; eauto. eapply Mem.perm_store_2; eauto. Qed.

Lemma older_assign: forall ce ty m b o bf v m', assign_loc ce ty m b o bf v m' -> older m m'.
Proof.
  intros * A. inv A.
- unfold Mem.storev in *. destruct (zle _ _); [ | discriminate]. eapply older_store; eauto.
- split; intros. eapply Mem.storebytes_valid_block_1; eauto. eapply Mem.perm_storebytes_2; eauto.
- match goal with Z: store_bitfield _ _ _ _ _ _ _ _ _ _ |- _ => inv Z end.
  unfold Mem.storev in *. destruct (zle _ _); [ | discriminate]. eapply older_store; eauto.
Qed.

Lemma older_free: forall m b lo hi m', Mem.free m b lo hi = Some m' -> older m m'.
Proof. split; intros. eapply Mem.valid_block_free_1; eauto. eapply Mem.perm_free_3; eauto. Qed.

Lemma older_free_list: forall l m m', Mem.free_list m l = Some m' -> older m m'.
Proof.
  induction l as [ | [[b lo] hi] l]; simpl; intros m m' F. inv F; apply older_refl.
  destruct (Mem.free m b lo hi) eqn:FR; [ | discriminate].
  eapply older_trans; [eapply older_free | ]; eauto.
Qed.

Lemma older_alloc: forall ge e m vars e' m', alloc_variables ge e m vars e' m' -> older m m'.
Proof.
  induction 1. apply older_refl. eapply older_trans; [ | eauto]. split; intros.
  eapply Mem.valid_block_alloc; eauto. eapply Mem.perm_alloc_4; eauto.
  intros ->. eapply Mem.fresh_block_alloc; eauto.
Qed.

Lemma older_external: forall ef ge vargs m t v m', external_call ef ge vargs m t v m' -> older m m'.
Proof.
  split; intros. eapply external_call_valid_block; eauto. eapply external_call_max_perm; eauto.
Qed.

Lemma older_step: forall ge s t s', loose_step ge s t s' -> older (mem_of s) (mem_of s').
Proof.
  intros * ST. inv_loose ST; simpl; try apply older_refl;
  try (eapply older_assign; eauto; fail); try (eapply older_external; eauto; fail);
  try (eapply older_free_list; eauto; fail).
  match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end. eapply older_alloc; eauto.
Qed.

Lemma older_runs: forall ge k n s s', runs ge k n s s' -> older (mem_of s) (mem_of s').
Proof.
  induction 1. apply older_refl. eapply older_trans; eauto. eapply older_step; eauto.
Qed.

Lemma older_freed: forall m m' b o, older m m' -> Mem.valid_block m b -> freed m b o -> freed m' b o.
Proof. intros * [_ P] V F X. apply F. eauto. Qed.

(** *** Loading what was stored *)

Lemma loadv_valid: forall m v b o, Mem.loadv Mptr m v = Some (Vptr b o) ->
  exists b1 o1, v = Vptr b1 o1 /\ Mem.valid_block m b1.
Proof.
  unfold Mem.loadv; intros * L. destruct v; try discriminate. exists b0, i; split; auto.
  destruct (zle _ _); [ | discriminate].
  apply Mem.load_valid_access in L. eapply Mem.valid_access_valid_block.
  eapply Mem.valid_access_implies; eauto. constructor.
Qed.

Lemma load_after_storebytes: forall m b1 o1 n bytes b2 o2 m' v,
  Mem.loadbytes m b1 o1 n = Some bytes -> Mem.storebytes m b2 o2 bytes = Some m' ->
  size_chunk Mptr <= n -> (align_chunk Mptr | o2) ->
  Mem.load Mptr m b1 o1 = Some v -> Mem.load Mptr m' b2 o2 = Some v.
Proof.
  intros * LB SB SZ AL L. pose proof (size_chunk_pos Mptr) as SP.
  destruct (Mem.load_loadbytes _ _ _ _ _ L) as (l1 & A & ->).
  assert (LEN: Z.of_nat (length bytes) = n).
  { rewrite (Mem.loadbytes_length _ _ _ _ _ LB). apply Z2Nat.id. lia. }
  pose proof (Mem.loadbytes_storebytes_same _ _ _ _ _ SB) as LB'. rewrite LEN in LB'.
  replace n with (size_chunk Mptr + (n - size_chunk Mptr)) in LB, LB' by lia.
  apply Mem.loadbytes_split in LB; try lia. destruct LB as (x1 & x2 & B1 & B2 & B3).
  apply Mem.loadbytes_split in LB'; try lia. destruct LB' as (y1 & y2 & C1 & C2 & C3).
  rewrite A in B1. inv B1.
  assert (E: x1 = y1).
  { apply Mem.loadbytes_length in A. apply Mem.loadbytes_length in C1.
    assert (forall (a b c d: list memval), length a = length c -> a ++ b = c ++ d -> a = c) as INJ.
    { clear. induction a; destruct c; simpl; intros; try discriminate; auto. inv H0.
      f_equal. eapply IHa; eauto. }
    eapply INJ; eauto. congruence. }
  subst y1. apply Mem.loadbytes_load; auto.
Qed.

Lemma loadbytes_part: forall m b o n x k l, Mem.loadbytes m b o n = Some l -> 0 <= x -> 0 <= k -> x + k <= n ->
  Mem.loadbytes m b (o + x) k = Some (firstn (Z.to_nat k) (skipn (Z.to_nat x) l)).
Proof.
  intros * L X K N. replace n with (x + (k + (n - x - k))) in L by lia.
  apply Mem.loadbytes_split in L; [ | lia | lia]. destruct L as (p1 & p2 & P1 & P2 & ->).
  apply Mem.loadbytes_split in P2; [ | lia | lia]. destruct P2 as (p3 & p4 & P3 & _ & ->).
  rewrite P3. f_equal. apply Mem.loadbytes_length in P1. apply Mem.loadbytes_length in P3. rewrite <- P1, <- P3.
  rewrite skipn_app, skipn_all, Nat.sub_diag. simpl. rewrite firstn_app, firstn_all, Nat.sub_diag. simpl. rewrite app_nil_r. reflexivity.
Qed.

Lemma load_after_storebytes_at: forall m b1 o1 n bytes b2 o2 m' v k,
  Mem.loadbytes m b1 o1 n = Some bytes -> Mem.storebytes m b2 o2 bytes = Some m' ->
  0 <= k -> k + size_chunk Mptr <= n -> (align_chunk Mptr | o2 + k) ->
  Mem.load Mptr m b1 (o1 + k) = Some v -> Mem.load Mptr m' b2 (o2 + k) = Some v.
Proof.
  intros * LB SB K0 SZ AL L. pose proof (size_chunk_pos Mptr) as SP.
  pose proof (Mem.loadbytes_length _ _ _ _ _ LB) as LN.
  pose proof (Mem.loadbytes_storebytes_same _ _ _ _ _ SB) as LB'. rewrite LN, Z2Nat.id in LB' by lia.
  destruct (Mem.load_loadbytes _ _ _ _ _ L) as (l & A & ->).
  rewrite (loadbytes_part _ _ _ _ k (size_chunk Mptr) _ LB) in A by lia. injection A as <-.
  apply Mem.loadbytes_load; auto. apply loadbytes_part with (n := n); auto; lia.
Qed.

Lemma load_after_free_list: forall l m m' c b o v, Mem.free_list m l = Some m' ->
  (forall lo hi, ~ In (b, lo, hi) l) -> Mem.load c m b o = Some v -> Mem.load c m' b o = Some v.
Proof.
  induction l as [ | [[b1 lo] hi] l]; simpl; intros * F N L. congruence.
  destruct (Mem.free m b1 lo hi) eqn:FR; [ | discriminate].
  apply (IHl _ _ _ _ _ _ F).
- intros lo1 hi1 I. eapply N; right; eauto.
- erewrite Mem.load_free; eauto. left. intros ->. eapply N; left; reflexivity.
Qed.

Lemma alloc_load: forall ge e m vars e' m', alloc_variables ge e m vars e' m' ->
  forall c b o v, Mem.valid_block m b -> Mem.load c m b o = Some v -> Mem.load c m' b o = Some v.
Proof.
  induction 1; intros c b o v V L; auto. apply IHalloc_variables.
  eapply Mem.valid_block_alloc; eauto. erewrite Mem.load_alloc_unchanged; eauto.
Qed.

Lemma plain_cast_same: forall t1 t2 v m v', plain_cast t1 t2 = true ->
  sem_cast v t1 t2 m = Some v' -> v' = v.
Proof.
  unfold plain_cast; intros * P C. apply andb_true_iff in P. destruct P as [P1 P2].
  destruct t2; try discriminate P2. destruct t1; try discriminate P1;
  unfold sem_cast in C; simpl in C; change Archi.ptr64 with true in C; destruct v; simpl in C; congruence.
Qed.

(** *** Storing beside it *)

Lemma load_before: forall ce ty m loc ofs v m' c b o v1, assign_loc ce ty m loc ofs Full v m' ->
  o + size_chunk c <= Ptrofs.unsigned ofs -> Mem.load c m b o = Some v1 -> Mem.load c m' b o = Some v1.
Proof.
  intros * A N L. inv A.
- apply storev_store in H0. erewrite Mem.load_store_other; eauto.
- erewrite Mem.load_storebytes_other; eauto.
Qed.

Lemma load_after: forall ce ty m loc ofs v m' c b o v1, assign_loc ce ty m loc ofs Full v m' ->
  Ptrofs.unsigned ofs + sizeof ce ty <= o -> Mem.load c m b o = Some v1 -> Mem.load c m' b o = Some v1.
Proof.
  intros * A N L. inv A.
- apply storev_store in H0. pose proof (by_value_size ce _ _ H) as SZ. erewrite Mem.load_store_other; eauto. right. right. lia.
- erewrite Mem.load_storebytes_other; eauto. right. right.
  match goal with X: Mem.loadbytes _ _ _ _ = Some _ |- _ => rewrite (Mem.loadbytes_length _ _ _ _ _ X) end.
  pose proof (sizeof_pos ce ty). rewrite Z2Nat.id by lia. lia.
Qed.

Lemma unload_before: forall ce ty m loc ofs v m' c b o v1, assign_loc ce ty m loc ofs Full v m' ->
  o + size_chunk c <= Ptrofs.unsigned ofs -> Mem.load c m' b o = Some v1 -> Mem.load c m b o = Some v1.
Proof.
  intros * A N L. inv A.
- apply storev_store in H0. erewrite Mem.load_store_other in L; eauto.
- erewrite Mem.load_storebytes_other in L; eauto.
Qed.

Lemma unload_after: forall ce ty m loc ofs v m' c b o v1, assign_loc ce ty m loc ofs Full v m' ->
  Ptrofs.unsigned ofs + sizeof ce ty <= o -> Mem.load c m' b o = Some v1 -> Mem.load c m b o = Some v1.
Proof.
  intros * A N L. inv A.
- apply storev_store in H0. pose proof (by_value_size ce _ _ H) as SZ. erewrite Mem.load_store_other in L; eauto. right. right. lia.
- erewrite Mem.load_storebytes_other in L; eauto. right. right.
  match goal with X: Mem.loadbytes _ _ _ _ = Some _ |- _ => rewrite (Mem.loadbytes_length _ _ _ _ _ X) end.
  pose proof (sizeof_pos ce ty). rewrite Z2Nat.id by lia. lia.
Qed.

(** *** One call *)

Section RUN.

Variables (p: program) (facts: ident -> list promise) (pr: promise) (f: function).
Let ge := globalenv p.
Variables (vargs: list val) (m0: mem) (b: block) (o: ptrofs) (e: env) (K: cont) (N: nat).

Hypothesis VB: Mem.valid_block m0 b.
Hypothesis FRESH: forall x b1 ty, e!x = Some (b1, ty) -> ~ Mem.valid_block m0 b1.
Hypothesis VARS: forall x, declared f x = true <-> e!x <> None.
Hypothesis KC: is_call_cont K.
Hypothesis KNOWN: forall i, known pr i = true ->
  exists b1 o1, nth_error vargs i = Some (Vptr b1 o1) /\ Mem.valid_block m0 b1.
Hypothesis NEEDED: given_frees ge N (needs pr) vargs.
Hypothesis FACTS: forall g b1 q, In q (facts g) -> Genv.find_symbol ge g = Some b1 ->
  exists fd, Genv.find_funct_ptr ge b1 = Some fd /\ kept_for ge N fd q.

Local Notation look := (look (prog_comp_env p) pr (declared f)).
Local Notation truth := (truth (prog_comp_env p) pr (declared f)).
Local Notation nonnull := (nonnull (prog_comp_env p) pr (declared f)).
Local Notation exec := (exec (prog_comp_env p) facts pr (fn_return f) (declared f)).
Local Notation repeat_until := (repeat_until pr).
Local Notation joined := (joined pr).

Definition at_cell (c: cell) (v: val) : Prop :=
  match c with
  | CVar x d => exists b1 ty, e!x = Some (b1, ty) /\ v = Vptr b1 (Ptrofs.repr d)
  | CArg i d => option_map (ahead d) (nth_error vargs i) = Some v
  end.

Definition is_val (a: aval) (v: val) : Prop :=
  match a with Item => v = Vptr b o | Addr c => at_cell c v | Yes => v = Vone | No => v = Vzero | Null => v = Vnullptr | Unk => True end.

Record true_in (st: know) (le: temp_env) (m: mem) : Prop := {
  t_tmp: forall x v, le!x = Some v -> is_val (get st x) v;
  t_cells: forall c, In c (cells st) -> exists v, at_cell c v /\ Mem.loadv Mptr m v = Some (Vptr b o);
  t_gone: gone st = true -> freed m b o;
  t_old: forall b1, Mem.valid_block m0 b1 -> Mem.valid_block m b1;
  t_vars: forall x b1 ty, e!x = Some (b1, ty) -> Mem.valid_block m b1;
  t_soft: forall c, In c (softs st) -> forall v w, at_cell c v -> Mem.loadv Mptr m v = Some w -> w = Vptr b o
}.

Lemma at_cell_fun: forall c v1 v2, at_cell c v1 -> at_cell c v2 -> v1 = v2.
Proof.
  destruct c; simpl; intros.
- destruct H as (? & ? & A & ->). destruct H0 as (? & ? & B & ->). congruence.
- congruence.
Qed.

Lemma at_first: forall i v, at_cell (CArg i 0) v <-> nth_error vargs i = Some v.
Proof. intros. simpl. destruct (nth_error vargs i); simpl; [rewrite ahead_0 | ]; tauto. Qed.

Lemma at_further: forall c d v, at_cell c v -> at_cell (further d c) (ahead d v).
Proof.
  intros [x d0 | i d0] d v A; simpl in *.
- destruct A as (b1 & ty & X & ->). exists b1, ty. split; auto. simpl. rewrite add_repr. auto.
- destruct (nth_error vargs i); [ | discriminate]. inv A. simpl. rewrite ahead_ahead. auto.
Qed.

Lemma has_cell_in: forall st c, has_cell st c = true <-> In c (cells st).
Proof. unfold has_cell; intros. destruct (in_dec _ _ _); simpl; split; auto; discriminate. Qed.

Lemma can_have_in: forall st le m c, can_have st c = true -> true_in st le m ->
  forall v w, at_cell c v -> Mem.loadv Mptr m v = Some w -> w = Vptr b o.
Proof.
  unfold can_have; intros st le m c H T v w A L. apply orb_true_iff in H. destruct H as [H | H].
- apply has_cell_in in H. destruct (t_cells _ _ _ T _ H) as (v1 & C1 & L1). rewrite (at_cell_fun _ _ _ A C1) in L. congruence.
- apply proj_sumbool_true in H. eapply t_soft; eauto.
Qed.

Lemma where_field: forall id fd co d, where_is (prog_comp_env p) id fd = Some d ->
  (genv_cenv ge)!id = Some co -> forall delta bf, field_offset ge fd (co_members co) = OK (delta, bf) ->
  delta = d /\ bf = Full.
Proof.
  unfold where_is; intros * S CO * FO. change (genv_cenv ge) with (prog_comp_env p) in *. rewrite CO in S.
  rewrite FO in S. destruct bf; inv S. auto.
Qed.

Section EXPR.

Variables (st: know) (le: temp_env) (m: mem).
Hypothesis TI: true_in st le m.

Lemma solid_ok: forall a v, solid pr a = true -> is_val a v -> exists b1 o1, v = Vptr b1 o1.
Proof using KNOWN NEEDED.
  intros a v NN A. destruct a as [ | [x d | i d] | | | | ]; try discriminate; simpl in A; eauto.
- destruct A as (? & ? & _ & ->); eauto.
- simpl in NN. apply orb_true_iff in NN. destruct NN as [NN | NN].
  + destruct (KNOWN _ NN) as (b1 & o1 & X & _). rewrite X in A. inv A. simpl. eauto.
  + unfold needed in NN. apply existsb_exists in NN. destruct NN as (x & IN & E).
    apply Nat.eqb_eq in E. subst x. destruct (NEEDED _ IN) as (v1 & fd & X & FF & _).
    rewrite X in A. inv A. apply Genv.find_funct_inv in FF. destruct FF as (b1 & ->). simpl. eauto.
Qed.

Lemma cast_yes: forall t1 t2 b1 o1 v, is_pointer t1 = true -> is_bool t2 = true ->
  sem_cast (Vptr b1 o1) t1 t2 m = Some v -> v = Vone.
Proof using.
  intros * P1 P2 C. destruct t1; try discriminate P1. destruct t2 as [ | [] | | | | | | | ]; try discriminate P2.
  unfold sem_cast in C; simpl in C; change Archi.ptr64 with true in C; simpl in C;
  destruct (Mem.weak_valid_pointer _ _ _); inv C; reflexivity.
Qed.

Lemma cast_one: forall t1 t2 v, is_int t1 = true -> is_int t2 = true ->
  sem_cast Vone t1 t2 m = Some v -> v = Vone.
Proof using.
  intros * P1 P2 C. destruct t1; try discriminate P1. destruct t2 as [ | [] [] | | | | | | | ]; try discriminate P2;
  unfold sem_cast in C; simpl in C; destruct i, s; simpl in C; try discriminate C; inv C; reflexivity.
Qed.

Lemma cast_no: forall t1 t2 v, is_int t1 = true -> is_int t2 = true ->
  sem_cast Vzero t1 t2 m = Some v -> v = Vzero.
Proof using.
  intros * P1 P2 C. destruct t1; try discriminate P1. destruct t2 as [ | [] [] | | | | | | | ]; try discriminate P2;
  unfold sem_cast in C; simpl in C; destruct i, s; simpl in C; try discriminate C; inv C; reflexivity.
Qed.

Lemma cast_zero: forall a ty v v', eval_expr ge e le m a v -> is_zero a = true -> is_pointer ty = true ->
  sem_cast v (typeof a) ty m = Some v' -> v' = Vnullptr.
Proof using.
  intros * EV Z P C. destruct a; try discriminate Z. simpl in Z. destruct t; try discriminate Z.
  apply Int.same_if_eq in Z. subst. inv EV. 2: match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end.
  destruct ty; try discriminate P. unfold sem_cast in C. simpl in C.
  change Archi.ptr64 with true in C. destruct i0, s; simpl in C; inv C; reflexivity.
Qed.

(** What a statement evaluates to. *)

Lemma look_ok:
  (forall a v, eval_expr ge e le m a v -> is_val (look st false a) v
     /\ (match typeof a with Tstruct _ _ => is_val (look st true a) v | _ => True end))
  /\ (forall a b1 o1 bf, eval_lvalue ge e le m a b1 o1 bf ->
       is_val (look st true a) (Vptr b1 o1) /\ (look st true a <> Unk -> bf = Full)).
Proof.
  assert (LOADED: forall ty ad b1 o1 bf v, is_val ad (Vptr b1 o1) -> (ad <> Unk -> bf = Full) ->
    deref_loc ty m b1 o1 bf v ->
    is_val (match ad with Addr c => if is_pointer ty && can_have st c then Item else Unk | _ => Unk end) v).
  { intros * A F D. destruct ad as [ | c | | | | ]; simpl; auto. destruct (is_pointer ty) eqn:PT; simpl; auto.
    destruct (can_have st c) eqn:HC; simpl; auto. pose proof (can_have_in _ _ _ _ HC TI _ v A) as L.
    rewrite F in D by discriminate. destruct ty; try discriminate PT.
    inv D; try discriminate. match goal with X: access_mode _ = _ |- _ => inv X end.
    change Mint64 with Mptr in *. auto. }
  apply eval_expr_lvalue_ind; intros; simpl; auto;
  try (split; auto; destruct ty; auto; fail).
- split; [ | destruct ty; auto]. destruct (Int.eq n Int.one) eqn:E; [apply Int.same_if_eq in E; subst; reflexivity | ].
  destruct (Int.eq n Int.zero) eqn:E0; simpl; auto; apply Int.same_if_eq in E0; subst; reflexivity.
- split; [eapply t_tmp; eauto | destruct ty; auto].
- (* address of *) destruct H0 as [A _]. split; auto. destruct ty; auto.
- (* not *)
  split; [ | destruct op; destruct ty; simpl; auto]. destruct op; simpl; auto. destruct (is_int (typeof a)) eqn:IT; simpl; auto.
  destruct H0 as [A _]. simpl in H1. unfold sem_notbool, bool_val in H1.
  destruct (typeof a); try discriminate IT.
  destruct (look st false a); simpl in A |- *; auto; subst v1; simpl in H1; destruct i; inv H1; reflexivity.
- (* cast *)
  split; [ | destruct ty; auto]. destruct (plain_cast (typeof a) ty) eqn:PC.
  { rewrite (plain_cast_same _ _ _ _ _ PC H1). apply H0. }
  destruct H0 as [A _]. destruct (is_pointer (typeof a) && _ && _) eqn:Y.
  { rewrite !andb_true_iff in Y. destruct Y as [[Y1 Y2] Y3].
    destruct (solid_ok _ _ Y3 A) as (b1 & o1 & ->). eapply cast_yes; eauto. }
  clear Y. destruct (is_int (typeof a) && _ && _) eqn:Y.
  { rewrite !andb_true_iff in Y. destruct Y as [[Y1 Y2] Y3]. apply proj_sumbool_true in Y3.
    rewrite Y3 in A. simpl in A. subst v1. simpl. exact (cast_one _ _ _ Y1 Y2 H1). }
  clear Y. destruct (is_int (typeof a) && _ && _) eqn:Y.
  { rewrite !andb_true_iff in Y. destruct Y as [[Y1 Y2] Y3]. apply proj_sumbool_true in Y3.
    rewrite Y3 in A. simpl in A. subst v1. simpl. exact (cast_no _ _ _ Y1 Y2 H1). }
  clear Y. destruct (is_pointer ty && is_zero a) eqn:Y; [ | exact I].
  apply andb_true_iff in Y. destruct Y as [Y1 Y2]. simpl. eapply cast_zero; eauto.
- (* load *)
  destruct H0 as [A F]. split.
  + destruct a; try (inv H; fail); exact (LOADED _ _ _ _ _ _ A F H1).
  + destruct (typeof a) eqn:TY; auto. inv H1; try discriminate. exact A.
    match goal with X: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv X end.
- (* local variable *)
  split; auto. destruct (declared f id); simpl; eauto.
- (* global variable *)
  split; auto. destruct (declared f id) eqn:D; simpl; auto. apply VARS in D. contradiction.
- (* pointer *)
  split; auto. destruct H0 as [A _]. destruct (look st false a) as [ | [x d | i d] | | | | ]; simpl in *; auto.
  destruct (known pr i); simpl; auto.
- (* field *)
  destruct H0 as [_ A]. rewrite H1 in *.
  destruct (where_is (prog_comp_env p) id i) as [d | ] eqn:SF; [ | split; simpl; auto; congruence].
  destruct (where_field _ _ _ _ SF H2 _ _ H3) as [-> ->].
  destruct (look st true a) as [ | c | | | | ]; try (split; [exact I | congruence]). split; auto.
  exact (at_further _ d _ A).
- rewrite H1. simpl. split; auto. congruence.
Qed.

Lemma nonnull_ok: forall a v, eval_expr ge e le m a v -> nonnull st a = true ->
  is_pointer (typeof a) = true /\ exists b1 o1, v = Vptr b1 o1.
Proof.
  unfold Promises.nonnull; intros a v EV NN. apply andb_true_iff in NN. destruct NN as [PT NN]. split; auto.
  destruct (proj1 look_ok _ _ EV) as [A _].
  eapply solid_ok; eauto.
Qed.

Lemma truth_ok: forall a v x y, eval_expr ge e le m a v -> bool_val v (typeof a) m = Some x ->
  truth st a = Some y -> x = y.
Proof.
  set (none := is_none (prog_comp_env p) pr (declared f) st).
  assert (NONE: forall a v, eval_expr ge e le m a v -> none a = true -> is_pointer (typeof a) = true /\ v = Vnullptr).
  { unfold none, is_none. intros a v EV N1. apply andb_true_iff in N1. destruct N1 as [N1 N2]. split; auto.
    apply proj_sumbool_true in N2. destruct (proj1 look_ok _ _ EV) as [A _]. rewrite N2 in A. exact A. }
  assert (SAME: forall c a1 a2 v1 v2 v, none a1 && none a2 = true ->
    eval_expr ge e le m a1 v1 -> eval_expr ge e le m a2 v2 ->
    sem_cmp c v1 (typeof a1) v2 (typeof a2) m = Some v -> v = Val.of_bool (Int64.cmpu c Int64.zero Int64.zero)).
  { intros * NN E1 E2 C. apply andb_true_iff in NN. destruct NN as [N1 N2].
    destruct (NONE _ _ E1 N1) as [P1 ->]. destruct (NONE _ _ E2 N2) as [P2 ->].
    destruct (typeof a1); try discriminate P1. destruct (typeof a2); try discriminate P2.
    unfold sem_cmp in C. simpl in C. unfold cmp_ptr in C. change Archi.ptr64 with true in C. simpl in C.
    inv C. reflexivity. }
  assert (PLAIN: forall a v x y, eval_expr ge e le m a v -> bool_val v (typeof a) m = Some x ->
    (if nonnull st a || is_yes (prog_comp_env p) pr (declared f) st a then Some true
     else if none a || is_no (prog_comp_env p) pr (declared f) st a then Some false else None) = Some y -> x = y).
  { intros * EV BV T. destruct (nonnull st a) eqn:NN; simpl in T.
    2: { destruct (is_yes _ _ _ _ _) eqn:YS.
      2: { destruct (none a) eqn:NO; simpl in T.
           { inv T. destruct (NONE _ _ EV NO) as [P1 ->].
             destruct (typeof a); try discriminate P1. unfold bool_val in BV. simpl in BV. inv BV. reflexivity. }
           destruct (is_no _ _ _ _ _) eqn:ZE; inv T. unfold is_no in ZE. apply andb_true_iff in ZE.
           destruct ZE as [Y1 Y2]. apply proj_sumbool_true in Y2. destruct (proj1 look_ok _ _ EV) as [A _].
           rewrite Y2 in A. simpl in A. subst v.
           destruct (typeof a); try discriminate Y1. unfold bool_val in BV. simpl in BV. destruct i; inv BV; reflexivity. }
      inv T. unfold is_yes in YS. apply andb_true_iff in YS. destruct YS as [Y1 Y2].
      apply proj_sumbool_true in Y2. destruct (proj1 look_ok _ _ EV) as [A _]. rewrite Y2 in A. simpl in A. subst v.
      destruct (typeof a); try discriminate Y1. unfold bool_val in BV. simpl in BV. destruct i; inv BV; reflexivity. }
    inv T.
    destruct (nonnull_ok _ _ EV NN) as (PT & b1 & o1 & ->).
    unfold bool_val in BV. destruct (classify_bool _); try discriminate; simpl in BV;
    destruct (Mem.weak_valid_pointer _ _ _); inv BV; reflexivity. }
  assert (TEST: forall c a1 a2 v1 v2 v,
    (nonnull st a1 && is_null a2) || (nonnull st a2 && is_null a1) = true ->
    eval_expr ge e le m a1 v1 -> eval_expr ge e le m a2 v2 ->
    sem_cmp c v1 (typeof a1) v2 (typeof a2) m = Some v ->
    exists x, v = Val.of_bool x /\ Val.cmp_different_blocks c = Some x).
  { intros * T E1 E2 C. apply orb_true_iff in T. destruct T as [T | T];
    apply andb_true_iff in T; destruct T as [NN NU].
    - destruct (nonnull_ok _ _ E1 NN) as (PT & b1 & o1 & ->). eapply compare_null; eauto.
      intros. eapply null_not_ptr, null_value; eauto.
    - destruct (nonnull_ok _ _ E2 NN) as (PT & b1 & o1 & ->). eapply compare_null; eauto.
      intros. eapply null_not_ptr, null_value; eauto. }
  assert (ANSWER: forall op t1 t2 a1 a2 v1 v2 v,
    (nonnull st a1 && is_null a2) || (nonnull st a2 && is_null a1) = true \/ none a1 && none a2 = true ->
    eval_expr ge e le m a1 v1 -> eval_expr ge e le m a2 v2 -> any_answer op t1 t2 v1 v2 v ->
    (op = Oeq -> v = Vfalse) /\ (op = One -> v = Vtrue)
    /\ (none a1 && none a2 = true -> False)).
  { intros * T E1 E2 [PV [A _]].
    assert (NB: none a1 && none a2 = true -> False).
    { intros X. apply andb_true_iff in X. destruct X as [N1 N2].
      destruct (NONE _ _ E1 N1) as [_ ->]. destruct (NONE _ _ E2 N2) as [_ ->]. destruct PV as [[] | []]. }
    assert (Z: a_null v1 \/ a_null v2).
    { destruct T as [T | T]; [ | tauto]. apply orb_true_iff in T.
      destruct T as [T | T]; apply andb_true_iff in T; destruct T as [_ T]; [right | left]; eapply null_value; eauto. }
    split; [ | split; auto]; intros ->; destruct A as [A | (_ & A1 & A2)]; auto; tauto. }
  induction a; intros w x y EV BV T; try (eapply PLAIN; eauto; fail).
- destruct u; try (eapply PLAIN; eauto; fail). simpl in T.
  inv EV; [ | match goal with Z: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Z end].
  match goal with Z: sem_unary_operation _ _ _ _ = _ |- _ => simpl in Z; unfold sem_notbool in Z;
    destruct (bool_val v1 (typeof a) m) eqn:BV1; inv Z end.
  apply bool_of_bool in BV. subst x. destruct (truth st a) eqn:TA; inv T. f_equal. eauto.
- destruct b0; try (eapply PLAIN; eauto; fail); simpl in T;
  fold none in T; destruct (_ || _) eqn:TT in T;
  try (destruct (none a1 && none a2) eqn:NN; [ | discriminate]); inv T;
  (inv EV; [ | match goal with Z: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Z end
             | match goal with A: any_answer _ _ _ _ _ _ |- _ =>
                 first [ destruct (ANSWER _ _ _ _ _ _ _ _ (or_introl TT) ltac:(eassumption) ltac:(eassumption) A) as (A1 & A2 & _);
                         first [rewrite (A1 eq_refl) in BV; apply (bool_of_bool _ false) in BV; exact BV
                               | rewrite (A2 eq_refl) in BV; apply (bool_of_bool _ true) in BV; exact BV]
                       | exfalso; destruct (ANSWER _ _ _ _ _ _ _ _ (or_intror NN) ltac:(eassumption) ltac:(eassumption) A) as (_ & _ & A3); auto ] end]);
  match goal with Z: sem_binary_operation _ _ _ _ _ _ _ = _ |- _ => simpl in Z;
    first [ destruct (TEST _ _ _ _ _ _ TT ltac:(eassumption) ltac:(eassumption) Z) as (z & -> & Z1);
            apply bool_of_bool in BV; subst; simpl in Z1; congruence
          | rewrite (SAME _ _ _ _ _ _ NN ltac:(eassumption) ltac:(eassumption) Z) in BV;
            apply bool_of_bool in BV; exact BV ] end.
Qed.

End EXPR.

(** *** Combining what is known *)

Lemma true_entails: forall st1 st2 le m, entails st1 st2 = true -> true_in st1 le m -> true_in st2 le m.
Proof.
  unfold entails; simpl; intros * E T. rewrite !andb_true_iff in E. destruct E as [[[E1 E2] E4] E3].
  rewrite forallb_forall in E1, E2, E4. pose proof T as T0. destruct T. constructor; auto.
- intros x v LE. unfold get. destruct ((tmp st2)!x) as [a | ] eqn:G; [ | exact I].
  apply PTree.elements_correct in G as G'. apply E1 in G'. apply proj_sumbool_true in G'. simpl in G'.
  unfold get in G' at 2. rewrite G in G'. rewrite <- G'. auto.
- intros c I. apply t_cells0. apply has_cell_in. auto.
- intros G. rewrite G in E3. simpl in E3. auto.
- intros c I. eapply can_have_in; eauto.
Qed.

Lemma true_meet_l: forall a c le m, true_in a le m -> true_in (meet a c) le m.
Proof.
  intros * T. pose proof T as T0. destruct T. constructor; auto; simpl.
- intros x v LE. unfold get; simpl. rewrite PTree.gcombine by auto.
  specialize (t_tmp0 _ _ LE). unfold get in t_tmp0.
  destruct ((tmp a)!x), ((tmp c)!x); simpl; auto. destruct (aval_eq _ _); simpl; auto.
- intros c0 I. apply filter_In in I. apply t_cells0; tauto.
- intros G. apply andb_true_iff in G. tauto.
- intros c0 I. apply filter_In in I. destruct I as [I _]. eapply can_have_in; [ | exact T0]. unfold can_have. apply orb_true_iff.
  apply in_app_iff in I. destruct I as [I | I]; [left; apply has_cell_in; exact I | right; destruct (in_dec _ _ _); auto].
Qed.

Lemma true_meet_r: forall a c le m, true_in c le m -> true_in (meet a c) le m.
Proof.
  intros * T. pose proof T as T0. destruct T. constructor; auto; simpl.
- intros x v LE. unfold get; simpl. rewrite PTree.gcombine by auto.
  specialize (t_tmp0 _ _ LE). unfold get in t_tmp0.
  destruct ((tmp a)!x), ((tmp c)!x); simpl; auto. destruct (aval_eq _ _); simpl; subst; auto.
- intros c0 I. apply filter_In in I. destruct I as [_ I]. apply t_cells0. apply has_cell_in; auto.
- intros G. apply andb_true_iff in G. tauto.
- intros c0 I. apply filter_In in I. destruct I as [_ I]. apply andb_true_iff in I. eapply can_have_in; [apply I | exact T0].
Qed.

(** The promise is kept already, or this is known. *)

Definition finished (m: mem) : Prop := releasing pr = true /\ freed m b o /\ Mem.valid_block m b.

Definition holds (st: know) (le: temp_env) (m: mem) : Prop := finished m \/ true_in st le m.

Lemma holds_implies: forall st1 st2 le m, implies pr st1 st2 = true -> holds st1 le m -> holds st2 le m.
Proof.
  unfold implies; intros * E [F | T]; [left; exact F | ]. apply orb_true_iff in E. destruct E as [E | E].
- apply andb_true_iff in E. destruct E as [E1 E2]. left. split; auto. split; [eapply t_gone; eauto | eapply t_old; eauto].
- right. eapply true_entails; [ | exact T]. exact E.
Qed.

Lemma holds_merge: forall a c le m, holds a le m \/ holds c le m -> holds (merge pr a c) le m.
Proof.
  unfold merge; intros a c le m H.
  assert (G: forall st, holds st le m -> releasing pr && gone st = true -> finished m).
  { intros st [F | T] E; [exact F | ]. apply andb_true_iff in E. destruct E. split; auto. split; [eapply t_gone; eauto | eapply t_old; eauto]. }
  destruct (releasing pr && gone a) eqn:A; [destruct H as [H | H]; [left; eauto | exact H] | ].
  destruct (releasing pr && gone c) eqn:C; [destruct H as [H | H]; [exact H | left; eauto] | ].
  destruct H as [[F | T] | [F | T]]; try (left; exact F); right; [apply true_meet_l | apply true_meet_r]; exact T.
Qed.

Definition may (st: option know) (le: temp_env) (m: mem) : Prop :=
  match st with Some st => holds st le m | None => False end.

Lemma may_l: forall a c le m, may a le m -> may (omerge pr a c) le m.
Proof. destruct a, c; simpl; intros; auto; try contradiction. apply holds_merge; auto. Qed.
Lemma may_r: forall a c le m, may c le m -> may (omerge pr a c) le m.
Proof. destruct a, c; simpl; intros; auto; try contradiction. apply holds_merge; auto. Qed.

(** The state of the memory only gets older. *)

Lemma true_older: forall st le m m', true_in st le m -> older m m' ->
  true_in (mk_know (tmp st) nil (gone st)) le m'.
Proof.
  intros * T O. destruct T. constructor; simpl; auto; try contradiction.
- intros. eapply older_freed; eauto.
- intros. apply O; auto.
- intros. apply O; eauto.
Qed.

(** *** Assignment *)

Lemma clear_ok: forall c0 ty c b1 ofs v, clear_of (prog_comp_env p) c0 ty c = true -> at_cell c0 (Vptr b1 ofs) -> at_cell c v ->
  exists o1, v = Vptr b1 o1
    /\ (Ptrofs.unsigned o1 + size_chunk Mptr <= Ptrofs.unsigned ofs \/ Ptrofs.unsigned ofs + sizeof (prog_comp_env p) ty <= Ptrofs.unsigned o1).
Proof.
  unfold clear_of; intros * BY A AC.
  destruct (between c0 c) as [k | ] eqn:BT; [ | discriminate]. apply between_further in BT. subst c.
  pose proof (at_cell_fun _ _ _ AC (at_further _ k _ A)) as ->. simpl. eexists. split; [reflexivity | ].
  change (size_chunk Mptr) with 8 in *. pose proof (sizeof_pos (prog_comp_env p) ty) as SP.
  pose proof (Ptrofs.unsigned_range ofs) as R. unfold Ptrofs.add. rewrite Ptrofs.unsigned_repr_eq.
  change Ptrofs.modulus with 18446744073709551616 in *.
  rewrite andb_true_iff, orb_true_iff, !andb_true_iff, !Z.leb_le in BY. destruct BY as [B1 B2].
  assert (KK: Ptrofs.unsigned (Ptrofs.repr k) = k \/ (k < 0 /\ Ptrofs.unsigned (Ptrofs.repr k) = k + 18446744073709551616)).
  { rewrite Ptrofs.unsigned_repr_eq. change Ptrofs.modulus with 18446744073709551616. destruct (zlt k 0).
    - right. split; auto. symmetry. apply Z.mod_unique with (-1); lia.
    - left. apply Z.mod_small. lia. }
  assert (MM: forall x, 0 <= x < 2 * 18446744073709551616 ->
    x mod 18446744073709551616 = x \/ x mod 18446744073709551616 = x - 18446744073709551616 /\ x >= 18446744073709551616).
  { intros x X. destruct (zlt x 18446744073709551616); [left; apply Z.mod_small; lia | ].
    right. split; [symmetry; apply Z.mod_unique with 1; lia | lia]. }
  pose proof (Ptrofs.unsigned_range (Ptrofs.repr k)) as RK. change Ptrofs.modulus with 18446744073709551616 in RK.
  specialize (MM (Ptrofs.unsigned ofs + Ptrofs.unsigned (Ptrofs.repr k)) ltac:(lia)). lia.
Qed.

Lemma store_ok: forall st le m a1 a2 loc ofs bf v2 v m', true_in st le m ->
  eval_lvalue ge e le m a1 loc ofs bf -> eval_expr ge e le m a2 v2 ->
  sem_cast v2 (typeof a2) (typeof a1) m = Some v ->
  assign_loc ge (typeof a1) m loc ofs bf v m' ->
  true_in (store (prog_comp_env p) pr (declared f) st a1 a2) le m'.
Proof.
  intros * T EL EV CA AS. pose proof (true_older _ _ _ _ T (older_assign _ _ _ _ _ _ _ _ AS)) as T'.
  destruct (proj2 (look_ok _ _ _ T) _ _ _ _ EL) as [A F].
  destruct (proj1 (look_ok _ _ _ T) _ _ EV) as [V1 V2].
  unfold store. destruct (look st true a1) as [ | c | | | | ]; try exact T'.
  assert (ONE: Mem.loadv Mptr m' (Vptr loc ofs) = Some (Vptr b o) ->
    true_in (mk_know (tmp st) (c :: nil) (gone st)) le m').
  { intros L. destruct T'. constructor; auto. simpl. intros c0 [<- | []]. eauto. }
  rewrite F in AS by discriminate. clear F.
  match goal with |- true_in (Know _ (_ ++ ?l) _ _) _ _ => assert (WR: true_in (mk_know (tmp st) l (gone st)) le m') end.
  2: { destruct WR. constructor; auto; simpl in *.
    2: { intros c1 IC v1 w C1 L. apply filter_In in IC. destruct IC as [IC CL].
      destruct (clear_ok _ _ _ _ _ _ CL A C1) as (o1 & -> & LE). eapply (t_soft _ _ _ T); [exact IC | exact C1 | ].
      unfold Mem.loadv in L |- *. match type of L with context [zle ?x ?y] => destruct (zle x y); [ | discriminate L] end.
      destruct LE; [eapply unload_before | eapply unload_after]; eauto. }
    intros c1 IC. apply in_app_iff in IC. destruct IC as [IC | IC]; [ | auto].
    apply filter_In in IC. destruct IC as [IC CL]. destruct (t_cells _ _ _ T _ IC) as (v1 & C1 & L).
    destruct (clear_ok _ _ _ _ _ _ CL A C1) as (o1 & -> & LE). exists (Vptr loc o1). split; auto.
    unfold Mem.loadv in L |- *. match type of L with context [zle ?x ?y] => destruct (zle x y); [ | discriminate L] end.
    destruct LE; [eapply load_before | eapply load_after]; eauto. }
  destruct (is_pointer (typeof a1)) eqn:PT.
- destruct (plain_cast (typeof a2) (typeof a1)) eqn:PC; [ | exact T']. simpl.
  destruct (aval_eq (look st false a2) Item) as [IT | ]; [ | exact T']. apply ONE.
  rewrite IT in V1. simpl in V1. rewrite (plain_cast_same _ _ _ _ _ PC CA) in AS. subst v2.
  destruct (typeof a1); try discriminate PT. inv AS; try discriminate.
  match goal with X: access_mode _ = _ |- _ => inv X end.
  match goal with X: Mem.storev _ _ _ _ = _ |- _ => unfold Mem.storev in X;
    destruct (zle _ _) as [ZL | ]; [ | discriminate X];
    apply Mem.load_store_same in X; unfold Mem.loadv; rewrite zle_true by exact ZL; exact X end.
- destruct (typeof a1) as [ | | | | | | | i1 at1 | ] eqn:T1; try exact T'.
  destruct (typeof a2) as [ | | | | | | | i2 at2 | ] eqn:T2; try exact T'.
  destruct (look st true a2) as [ | c2 | | | | ]; try exact T'.
  assert (v = v2). { unfold sem_cast in CA; simpl in CA. destruct v2; try discriminate.
    destruct (ident_eq i2 i1); congruence. } subst v2.
  destruct T'. constructor; auto. simpl. intros c1 IC. apply in_flat_map in IC. destruct IC as (c0 & IC & CP).
  destruct (t_cells _ _ _ T _ IC) as (v1 & C1 & L).
  inv AS; try discriminate. exists (Vptr loc (Ptrofs.add ofs (Ptrofs.repr (match between c2 c0 with Some k => k | None => 0 end)))).
  unfold copy_places in CP. destruct (between c2 c0) as [k | ] eqn:BT; [ | contradiction]. apply between_further in BT. subst c0.
  destruct (aligned _ _) eqn:AL; [ | contradiction]. destruct (zle 0 k) as [K0 | ]; [ | contradiction]. destruct (zle (k + _) _) as [K1 | ]; [ | contradiction].
  destruct (Zdivide_dec _ k) as [K2 | ]; [ | contradiction]. simpl in CP. destruct (_ || _) eqn:NR; [ | contradiction]. destruct CP as [<- | []].
  split; [exact (at_further _ k _ A) | ]. pose proof (at_cell_fun _ _ _ C1 (at_further _ k _ V2)); subst v1. simpl in L.
  unfold aligned in AL. apply andb_true_iff in AL. destruct AL as [A1 A2]. apply proj_sumbool_true in A1. apply proj_sumbool_true in A2.
  change (genv_cenv ge) with (prog_comp_env p) in *. set (n := sizeof (prog_comp_env p) (Tstruct i1 at1)) in *.
  assert (PZ: 0 < size_chunk Mptr) by reflexivity.
  assert (D: (align_chunk Mptr | Ptrofs.unsigned ofs)).
  { eapply Z.divide_trans; [exact A2 | ]. match goal with X: _ -> (_ | Ptrofs.unsigned ofs) |- _ => apply X end. lia. }
  assert (OF: Ptrofs.unsigned (Ptrofs.add ofs (Ptrofs.repr k)) = Ptrofs.unsigned ofs + k
              /\ Ptrofs.unsigned (Ptrofs.add ofs' (Ptrofs.repr k)) = Ptrofs.unsigned ofs' + k).
  { apply orb_true_iff in NR. destruct NR as [NR | NR].
    - apply proj_sumbool_true in NR. subst k. change (Ptrofs.repr 0) with Ptrofs.zero. rewrite !Ptrofs.add_zero. lia.
    - apply andb_true_iff in NR. destruct NR as [N1 N2].
      assert (NEAR: forall c0 b0 o0, near_start c0 n = true -> at_cell c0 (Vptr b0 o0) -> Ptrofs.unsigned (Ptrofs.add o0 (Ptrofs.repr k)) = Ptrofs.unsigned o0 + k).
      { intros [x d | ] b0 o0 NE AC; [ | discriminate]. simpl in NE, AC. apply andb_true_iff in NE. destruct NE as [E1 E2].
        apply proj_sumbool_true in E1. apply proj_sumbool_true in E2. destruct AC as (? & ? & _ & E). inv E. rewrite add_repr.
        change (size_chunk Mptr) with 8 in *. rewrite !Ptrofs.unsigned_repr; unfold Ptrofs.max_unsigned; lia. }
      split; [exact (NEAR _ _ _ N1 A) | ]. eapply (NEAR c2); eauto. }
  destruct OF as [O1 O2]. unfold Mem.loadv in *. match type of L with context [zle ?x ?y] => destruct (zle x y); [ | discriminate L] end.
  assert (FIT: Ptrofs.unsigned (Ptrofs.add ofs (Ptrofs.repr k)) + size_chunk Mptr <= Ptrofs.modulus).
  { pose proof (Ptrofs.unsigned_range (Ptrofs.add ofs (Ptrofs.repr k))) as R.
    assert (D1: (align_chunk Mptr | Ptrofs.unsigned (Ptrofs.add ofs (Ptrofs.repr k)))) by (rewrite O1; apply Z.divide_add_r; auto).
    destruct D1 as (q & D1). change (align_chunk Mptr) with 8 in D1. change (size_chunk Mptr) with 8.
    assert (M: Ptrofs.modulus = 2305843009213693952 * 8) by reflexivity. lia. }
  rewrite zle_true by exact FIT. rewrite O1. rewrite O2 in L.
  eapply load_after_storebytes_at; eauto. apply Z.divide_add_r; auto.
Qed.

(** *** Calls *)

Lemma nth_args: forall le m al tys args, eval_exprlist ge e le m al tys args ->
  forall j a ty, nth_error al j = Some a -> nth_error tys j = Some ty ->
  exists v v', eval_expr ge e le m a v /\ sem_cast v (typeof a) ty m = Some v' /\ nth_error args j = Some v'.
Proof.
  induction 1; intros j a0 ty0 A T; destruct j; simpl in *; try discriminate; eauto.
  inv A. inv T. eauto.
Qed.

Lemma callee_ok: forall st le m a vf q, true_in st le m -> eval_expr ge e le m a vf ->
  In q (callee (prog_comp_env p) facts pr (declared f) st a) ->
  exists fd, Genv.find_funct ge vf = Some fd /\ kept_for ge N fd q.
Proof.
  intros * T EV I.
  assert (OTHER: In q (match look st false a with Addr (CArg i 0) => if needed pr i then frees :: nil else nil
                                                | _ => nil end) ->
    exists fd, Genv.find_funct ge vf = Some fd /\ kept_for ge N fd q).
  { destruct (proj1 (look_ok _ _ _ T) _ _ EV) as [A _].
    destruct (look st false a) as [ | [x d | i d] | | | | ]; try contradiction. destruct d; try contradiction.
    destruct (needed pr i) eqn:NE; [ | contradiction]. intros [<- | []]. apply at_first in A.
    unfold needed in NE. apply existsb_exists in NE. destruct NE as (x & IN & E).
    apply Nat.eqb_eq in E. subst x. destruct (NEEDED _ IN) as (v1 & fd & X & FF & KI).
    replace vf with v1 by congruence. exists fd; split; auto.
    split; [ | discriminate]. intros j k args m1 v m2 a1 b2 o2 LJ KK R NA CA V TO _. eapply KI; eauto. }
  unfold callee in I. destruct a; try (apply OTHER; exact I). destruct t; try (apply OTHER; exact I).
  destruct (declared f i) eqn:D; [contradiction | ].
  inv EV. match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end.
- assert (declared f i = true) by (apply VARS; congruence). congruence.
- match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end; try discriminate.
  match goal with X: Genv.find_symbol _ _ = Some _ |- _ => destruct (FACTS _ _ _ I X) as (fd & A & B) end.
  exists fd; split; auto.
Qed.

Lemma arg_ok: forall st le m al tys tl args j, true_in st le m -> eval_exprlist ge e le m al tl args -> extends tys tl ->
  arg (prog_comp_env p) pr (declared f) st al tys j <> Unk ->
  exists v, nth_error args j = Some v /\ is_val (arg (prog_comp_env p) pr (declared f) st al tys j) v.
Proof.
  unfold arg; intros * T EV TL NU. destruct (nth_error al j) as [a | ] eqn:A; [ | congruence].
  destruct (nth_error tys j) as [ty | ] eqn:TY; [ | congruence].
  destruct (plain_cast (typeof a) ty) eqn:PC; [ | congruence].
  destruct (nth_args _ _ _ _ _ EV _ _ _ A (TL _ _ TY)) as (v & v' & E1 & C & NA).
  exists v'; split; auto. rewrite (plain_cast_same _ _ _ _ _ PC C). eapply look_ok; eauto.
Qed.

Lemma arg_frees_ok: forall st le m al tys tl args j, true_in st le m -> eval_exprlist ge e le m al tl args -> extends tys tl ->
  arg_frees (prog_comp_env p) facts pr (declared f) st al tys j = true ->
  exists v fd, nth_error args j = Some v /\ Genv.find_funct ge v = Some fd
    /\ kept_if ge N fd frees (fun _ => True).
Proof.
  unfold arg_frees; intros * T EV TL AF. destruct (nth_error al j) as [a | ] eqn:A; [ | discriminate].
  destruct (nth_error tys j) as [ty | ] eqn:TY; [ | discriminate].
  apply andb_true_iff in AF. destruct AF as [PC AF].
  destruct (in_dec _ _ _) as [IN | ]; [ | discriminate].
  destruct (nth_args _ _ _ _ _ EV _ _ _ A (TL _ _ TY)) as (v & v' & E1 & C & NA).
  rewrite (plain_cast_same _ _ _ _ _ PC C) in NA.
  destruct (callee_ok _ _ _ _ _ _ T E1 IN) as (fd & FF & KF). exists v, fd; split; auto. split; auto.
  intros i k args1 m1 v1 m2 a1 b2 o2 LJ KK R N1 CA V TO _. eapply (proj1 KF); eauto. intros x [].
Qed.

Lemma writable_ok: forall st le m a c v, true_in st le m -> writable pr a = Some c -> is_val a v ->
  a = Addr c /\ exists b1 o1, v = Vptr b1 o1 /\ Mem.valid_block m b1.
Proof.
  unfold writable; intros * T W V. destruct a as [ | [x d | i d] | | | | ]; try discriminate.
- inv W. split; auto. destruct V as (b1 & ty & E1 & ->). do 2 eexists; split; eauto. eapply t_vars; eauto.
- destruct (known pr i) eqn:KN; inv W. split; auto. destruct (KNOWN _ KN) as (b1 & o1 & N1 & V1).
  simpl in V. rewrite N1 in V. inv V. exists b1, (Ptrofs.add o1 (Ptrofs.repr d)). split; [reflexivity | eapply t_old; eauto].
Qed.

Local Notation use := (applies (prog_comp_env p) facts pr (declared f)).
Local Notation argv := (arg (prog_comp_env p) pr (declared f)).

(** A promise of the callee that applies is kept. *)

Lemma promise_applies: forall st le m a al tys tl args vf fd q n k v m1, true_in st le m ->
  eval_expr ge e le m a vf -> eval_exprlist ge e le m al tl args -> extends tys tl -> Genv.find_funct ge vf = Some fd ->
  In q (callee (prog_comp_env p) facts pr (declared f) st a) -> use st al tys q = true ->
  (n <= N)%nat -> is_call_cont k -> runs ge k n (Callstate fd args k m) (Returnstate v k m1) ->
  done q args v m1 b o.
Proof.
  intros * T EF EA TL FF IN AP LN KK R.
  destruct (callee_ok _ _ _ _ _ _ T EF IN) as (fd' & FF' & KF).
  assert (fd' = fd) by congruence. subst fd'.
  unfold applies in AP. rewrite !andb_true_iff in AP. destruct AP as [[A1 A2] A3].
  assert (C: exists x, nth_error args (param q) = Some x /\ carries (how q) m x b o).
  { destruct (how q).
    - apply proj_sumbool_true in A1.
      edestruct arg_ok as (x & NA & V); [exact T | exact EA | exact TL | rewrite A1; discriminate | ].
      rewrite A1 in V. exists x; auto.
    - destruct (argv st al tys (param q)) as [ | c | | | | ] eqn:AV; try discriminate.
      edestruct arg_ok as (x & NA & V); [exact T | exact EA | exact TL | rewrite AV; discriminate | ].
      rewrite AV in V. apply has_cell_in in A1. destruct (t_cells _ _ _ T _ A1) as (x1 & C1 & L).
      exists x; split; auto. simpl. rewrite (at_cell_fun _ _ _ (at_further _ d _ V) C1). exact L. }
  destruct C as (x & NA & C). eapply (proj1 KF); eauto.
- eapply t_old; eauto.
- unfold target_ok. destruct (does q) as [ | | n0 d0 | | ]; auto.
  destruct (writable pr (argv st al tys n0)) as [c | ] eqn:W; [ | discriminate].
  edestruct arg_ok as (x0 & NA0 & V); [exact T | exact EA | exact TL | | ].
  { intros X. rewrite X in W. discriminate. }
  destruct (writable_ok _ _ _ _ _ _ T W V) as (_ & b1 & o1 & -> & VV). eauto.
- intros i I. rewrite forallb_forall in A2. eapply arg_frees_ok; eauto.
Qed.

Lemma call_ok: forall st le m a al tys tl args vf fd optid n k v m1, true_in st le m ->
  eval_expr ge e le m a vf -> eval_exprlist ge e le m al tl args -> extends tys tl -> Genv.find_funct ge vf = Some fd ->
  (n <= N)%nat -> is_call_cont k -> runs ge k n (Callstate fd args k m) (Returnstate v k m1) ->
  true_in (call (prog_comp_env p) facts pr (declared f) st optid a al tys) (set_opttemp optid v le) m1.
Proof.
  intros * T EF EA TL FF LN KK R.
  pose proof (older_runs _ _ _ _ _ R) as OL. simpl in OL.
  destruct (true_older _ _ _ _ T OL) as [T1 T2 T3 T4 T5]. simpl in *.
  assert (AP: forall q, In q (filter (use st al tys) (callee (prog_comp_env p) facts pr (declared f) st a)) ->
    use st al tys q = true /\ done q args v m1 b o).
  { intros q I. apply filter_In in I. destruct I as [I1 I2]. split; auto. eapply promise_applies; eauto. }
  constructor; auto; unfold call; simpl.
- intros x v1. destruct optid as [y | ]; simpl; [ | apply T1].
  rewrite PTree.gsspec. unfold get; simpl. rewrite PTree.gsspec. destruct (peq x y); [ | apply T1].
  intros X. inv X. destruct (existsb _ _) eqn:EX; simpl; auto.
  apply existsb_exists in EX. destruct EX as (q & I & D). apply proj_sumbool_true in D.
  apply AP in I. destruct I as [_ I]. unfold done in I. rewrite D in I. exact I.
- intros c I. apply in_flat_map in I. destruct I as (q & I & J). apply AP in I. destruct I as [U D].
  unfold done in D. destruct (does q) as [ | | n0 d0 | | ] eqn:DQ; try contradiction.
  + destruct (writable pr (argv st al tys n0)) as [c1 | ] eqn:W; [ | contradiction].
    destruct J as [<- | []]. edestruct arg_ok as (x0 & NA0 & V); [exact T | exact EA | exact TL | | ].
    { intros X. rewrite X in W. discriminate. }
    destruct (writable_ok _ _ _ _ _ _ T W V) as (AE & _). rewrite AE in V.
    destruct D as (x1 & NA1 & L). assert (x1 = x0) by congruence. subst x1. eexists; split; [exact (at_further _ d0 _ V) | exact L].
  + destruct (how q) as [ | d0]; [contradiction | ].
    destruct (argv st al tys (param q)) as [ | c1 | | | | ] eqn:AV; try contradiction.
    destruct J as [<- | []]. edestruct arg_ok as (x0 & NA0 & V); [exact T | exact EA | exact TL | rewrite AV; discriminate | ].
    rewrite AV in V. destruct D as (x1 & NA1 & L). assert (x1 = x0) by congruence. subst x1. eexists; split; [exact (at_further _ d0 _ V) | exact L].
- intros G. apply orb_true_iff in G. destruct G as [G | G]; auto.
  apply existsb_exists in G. destruct G as (q & I & D). apply proj_sumbool_true in D.
  apply AP in I. destruct I as [_ I]. unfold done in I. rewrite D in I. exact I.
- intros c I v1 w C1 L. destruct (existsb _ _) eqn:EX; [ | contradiction]. apply existsb_exists in EX. destruct EX as (q & IQ & D). apply proj_sumbool_true in D.
  destruct (callee_ok _ _ _ _ _ _ T EF IQ) as (fd' & FF' & KF). pose proof (eq_trans (eq_sym FF') FF) as E9. injection E9 as ->.
  apply (proj2 KF D _ _ _ _ _ _ LN KK R) in L. eapply can_have_in; [ | exact T | exact C1 | exact L].
  unfold can_have. apply orb_true_iff. apply in_app_iff in I. destruct I as [I | I]; [left; apply has_cell_in; exact I | right; destruct (in_dec _ _ _); auto].
Qed.

(** *** Statements *)

Lemma at_return: forall st le m rv v m', true_in st le m -> is_val rv v -> fulfilled pr st rv = true ->
  Mem.free_list m (blocks_of_env ge e) = Some m' -> done pr vargs v m' b o.
Proof.
  intros * T V FU FL.
  assert (CELL: forall i d, known pr i = true -> has_cell st (CArg i d) = true ->
    exists a, nth_error vargs i = Some a /\ Mem.loadv Mptr m' (ahead d a) = Some (Vptr b o)).
  { intros i d KN HC. apply has_cell_in in HC. destruct (t_cells _ _ _ T _ HC) as (a & A & L).
    destruct (KNOWN _ KN) as (b1 & o1 & A1 & V1). simpl in A. rewrite A1 in A. inv A.
    exists (Vptr b1 o1); split; auto. simpl. simpl in L. unfold Mem.loadv in *.
    destruct (zle _ _); [ | discriminate]. eapply load_after_free_list; eauto.
    intros lo hi I. unfold blocks_of_env in I. apply in_map_iff in I.
    destruct I as ([x [b2 ty]] & E1 & I). apply PTree.elements_complete in I.
    unfold block_of_binding in E1. inv E1. eapply FRESH; eauto. }
  unfold fulfilled in FU. unfold done. destruct (does pr) as [ | | n d | | ] eqn:D.
- eapply older_freed; [eapply older_free_list; eauto | eapply t_old; eauto | eapply t_gone; eauto].
- apply proj_sumbool_true in FU. subst rv. exact V.
- apply CELL; auto. unfold known. rewrite D, Nat.eqb_refl. apply orb_true_r.
- destruct (how pr) as [ | d] eqn:H; [discriminate | ]. simpl. apply CELL; auto. unfold known. rewrite H, Nat.eqb_refl. auto.
- discriminate.
Qed.

(** Running [s] and then [k] from what is known keeps the promise. *)

Definition good (n: nat) (st: option know) (s: statement) (k: cont) : Prop :=
  forall i le m v m', (i <= n)%nat -> may st le m ->
    runs ge K i (State f s k e le m) (Returnstate v K m') -> done pr vargs v m' b o.

(** Memory that was released stays released, so nothing can break the promise then. *)

Lemma good_true: forall n st s k, (forall i le m v m', (i <= n)%nat -> true_in st le m ->
    runs ge K i (State f s k e le m) (Returnstate v K m') -> done pr vargs v m' b o) -> good n (Some st) s k.
Proof.
  intros * G i le m v m' LI [(F & FR & V) | T] R; [ | eauto].
  unfold releasing in F. apply proj_sumbool_true in F. unfold done. rewrite F.
  eapply older_freed; [exact (older_runs _ _ _ _ _ R) | exact V | exact FR].
Qed.

Lemma good_less: forall n n' st s k, good n st s k -> (n' <= n)%nat -> good n' st s k.
Proof. intros * G L i le m v m' LI. eapply G; lia. Qed.

Lemma good_may: forall n st st' s k, good n st s k -> (forall le m, may st' le m -> may st le m) ->
  good n st' s k.
Proof. intros * G H i le m v m' LI M. eapply G; eauto. Qed.

Lemma repeat_until_found: forall turn n I0 r, repeat_until n turn I0 = Some r ->
  exists I out back, turn I = Some (out, back) /\ r = ends out None None
    /\ (forall le m, may back le m -> holds I le m)
    /\ (forall le m, holds I0 le m -> holds I le m).
Proof.
  assert (X: forall turn n I0 r, repeat_until n turn I0 = Some r ->
    exists out back, turn I0 = Some (out, back) /\
      (r = ends out None None /\ (back = None \/ exists again, back = Some again /\ implies pr again I0 = true)
       \/ exists again n', back = Some again /\ n = S n' /\ repeat_until n' turn (merge pr I0 again) = Some r)).
  { intros * R. destruct n; simpl in R; destruct (turn I0) as [[out [again | ]] | ]; try discriminate;
    exists out; eexists; (split; [reflexivity | ]); try (inv R; left; split; auto; fail);
    destruct (implies pr again I0) eqn:EN; try discriminate;
    try (inv R; left; split; eauto; fail). right; eauto. }
  induction n as [n IH] using (well_founded_induction lt_wf). intros I0 r R.
  destruct (X _ _ _ _ R) as (out & back & TU & [[-> B] | (again & n' & -> & -> & R')]).
- exists I0, out, back. split; [exact TU | split; [reflexivity | split; [ | auto]]]. intros le m M.
  destruct B as [-> | (again & -> & EN)]; [contradiction | ]. eapply holds_implies; eauto.
- destruct (IH n' ltac:(lia) _ _ R') as (I & out1 & back & A & B & C & D).
  exists I, out1, back. split; [exact A | split; [exact B | split; [exact C | ]]].
  intros. apply D. apply holds_merge; auto.
Qed.

Local Arguments Promises.repeat_until : simpl never.

Ltac first_step R :=
  inv R; match goal with X: loose_step _ _ _ _ |- _ => inv_loose X end;
  try match goal with X: is_call_cont _ |- _ => exact (False_ind _ X) end;
  try match goal with X: _ = Sskip \/ _ |- _ => destruct X; try discriminate end;
  try match goal with X: _ = Sbreak \/ _ |- _ => destruct X; try discriminate end.

Definition fine (s: statement) : Prop := forall n k st r, (n <= N)%nat -> exec s st = Some r ->
  over K k -> call_cont k = K ->
  good n (nrm r) Sskip k -> good n (brk r) Sbreak k -> good n (cnt r) Scontinue k ->
  good n (Some st) s k.

Lemma fine_seq: forall s1 s2, fine s1 -> fine s2 -> fine (Ssequence s1 s2).
Proof.
  unfold fine; intros s1 s2 IHs1 IHs2 n k st r LN EX OV CC G1 G2 G3; simpl in EX.
  destruct (exec s1 st) as [r1 | ] eqn:E1; [ | discriminate].
  intros j le m v m' LJ T R. first_step R.
  destruct (nrm r1) as [st1 | ] eqn:N1.
  + destruct (exec s2 st1) as [r2 | ] eqn:E2; inv EX. simpl in *.
    eapply (IHs1 n) with (k := Kseq s2 k); [auto | exact E1 | constructor; auto | auto | | | | | exact T | eassumption]; [ | | | lia].
    * rewrite N1. intros j1 le1 m1 v1 m2 L1 T1 R1. first_step R1.
      eapply (IHs2 n) with (k := k); [auto | exact E2 | auto | auto | auto | | | | exact T1 | eassumption]; [ | | lia].
      eapply good_may; [exact G2 | intros; apply may_r; auto].
      eapply good_may; [exact G3 | intros; apply may_r; auto].
    * intros j1 le1 m1 v1 m2 L1 T1 R1. first_step R1.
      eapply G2; [ | | eassumption]; [lia | apply may_l; exact T1].
    * intros j1 le1 m1 v1 m2 L1 T1 R1. first_step R1.
      eapply G3; [ | | eassumption]; [lia | apply may_l; exact T1].
  + inv EX.
    eapply (IHs1 n) with (k := Kseq s2 k); [auto | exact E1 | constructor; auto | auto | | | | | exact T | eassumption]; [ | | | lia].
    * rewrite N1. intros ? ? ? ? ? ? [].
    * intros j1 le1 m1 v1 m2 L1 T1 R1. first_step R1. eapply G2; [ | exact T1 | eassumption]. lia.
    * intros j1 le1 m1 v1 m2 L1 T1 R1. first_step R1. eapply G3; [ | exact T1 | eassumption]. lia.
Qed.

Lemma fine_chosen: forall z sl, every fine sl -> fine (seq_of_labeled_statement (select_switch z sl)).
Proof.
  intros. apply select_switch_all; auto using fine_seq.
  unfold fine; intros n k st r LN EX OV CC G1 G2 G3. inv EX. exact G1.
Qed.

Lemma may_part: forall r1 r, part_of joined r1 r -> forall le m,
  (may (nrm r1) le m -> may (nrm r) le m) /\ (may (brk r1) le m -> may (brk r) le m) /\ (may (cnt r1) le m -> may (cnt r) le m).
Proof.
  induction 1; intros le m; [auto | | ]; destruct (IHpart_of le m) as (A & B & C); unfold joined; simpl;
  auto 6 using may_l, may_r.
Qed.

Theorem exec_ok: forall s, fine s.
Proof.
  induction s using statement_deep_ind;
  try (apply fine_seq; assumption); unfold fine in *; intros n k st r LN EX OV CC G1 G2 G3; simpl in EX; try discriminate.
- (* skip *) inv EX. exact G1.
- (* assignment *)
  inv EX. apply good_true. intros j le m v m' LJ T R. first_step R. eapply G1; [ | | eassumption]; [lia | ].
  simpl. right. eapply store_ok; eauto.
- (* set *)
  inv EX. apply good_true. intros j le m v m' LJ T R. first_step R. eapply G1; [ | | eassumption]; [lia | ].
  simpl. right. destruct (proj1 (look_ok _ _ _ T) _ _ ltac:(eassumption)) as [V _].
  destruct T. constructor; auto. intros x w. unfold get; simpl. rewrite !PTree.gsspec.
  destruct (peq x i); [ | apply t_tmp0]. intros X; inv X. exact V.
- (* call *)
  destruct (classify_fun (typeof e0)) as [tys tres cc | ] eqn:CF; inv EX.
  apply good_true. intros j le m v m' LJ T R. first_step R.
  match goal with X: classify_fun _ = fun_case_f _ _ _ |- _ => rewrite CF in X; inv X end.
  match goal with X: runs _ _ _ _ _ |- _ => rename X into R end.
  destruct (runs_split ge K _ _ _ _ R o0 f e le k OV) as (n1 & n2 & v1 & m1 & R1 & R2 & LEN).
  { constructor. }
  destruct (runs_return _ _ _ _ _ _ _ _ _ _ _ _ R2 OV) as (n3 & -> & R3).
  eapply G1; [ | | exact R3]; [lia | ]. simpl. right. eapply call_ok with (n := n1) (k := Kcall o0 f e le k); eauto; [lia | exact I].
- (* if *)
  apply good_true. intros j le m v m' LJ T R. first_step R.
  assert (B1: truth st e0 = None \/ truth st e0 = Some b0).
  { destruct (truth st e0) eqn:TR; auto. right. f_equal. symmetry. eapply truth_ok; eauto. }
  destruct B1 as [B1 | B1]; rewrite B1 in EX.
  + destruct (exec s1 st) as [r1 | ] eqn:E1; [ | discriminate].
    destruct (exec s2 st) as [r2 | ] eqn:E2; inv EX. simpl in *. destruct b0.
    * eapply (IHs1 n) with (k := k); [auto | exact E1 | auto | auto | | | | | right; exact T | eassumption]; [ | | | lia];
      (eapply good_may; [eassumption | intros; apply may_l; auto]).
    * eapply (IHs2 n) with (k := k); [auto | exact E2 | auto | auto | | | | | right; exact T | eassumption]; [ | | | lia];
      (eapply good_may; [eassumption | intros; apply may_r; auto]).
  + destruct b0.
    * eapply (IHs1 n) with (k := k); [auto | exact EX | auto | auto | auto | auto | auto | | right; exact T | eassumption]. lia.
    * eapply (IHs2 n) with (k := k); [auto | exact EX | auto | auto | auto | auto | auto | | right; exact T | eassumption]. lia.
- (* loop *)
  destruct (repeat_until_found _ _ _ _ EX) as (I & out & back & TU & -> & BACK & INIT). simpl in *.
  clear EX G2 G3. eapply good_may with (st := Some I); [ | exact INIT]. clear INIT.
  destruct (exec s1 I) as [r1 | ] eqn:E1; [ | discriminate].
  assert (LOOP: forall n', (n' <= n)%nat -> good n' (Some I) (Sloop s1 s2) k); [ | apply LOOP; auto].
  induction n' as [ | n' IHn]; intros LE j le m v m' LJ T R; [replace j with O in R by lia; inv R | ].
  first_step R.
  assert (OUT: forall j1 le1 m1 v1 m2, (j1 <= n')%nat -> may out le1 m1 ->
    runs ge K j1 (State f Sskip k e le1 m1) (Returnstate v1 K m2) -> done pr vargs v1 m2 b o).
  { intros. eapply G1; [ | | eassumption]; [lia | auto]. }
  assert (SECOND: forall M r2, omerge pr (nrm r1) (cnt r1) = Some M -> exec s2 M = Some r2 ->
    out = omerge pr (brk r1) (brk r2) -> back = nrm r2 -> good n' (Some M) s2 (Kloop2 s1 s2 k)).
  { intros M r2 OM E2 -> ->.
    eapply IHs2; [lia | exact E2 | constructor; auto | auto | | | ].
    - intros j1 le1 m1 v1 m2 L1 T1 R1. first_step R1.
      eapply IHn; [lia | | | eassumption]; [lia | ]. simpl. auto.
    - intros j1 le1 m1 v1 m2 L1 T1 R1. first_step R1. eapply OUT; [ | | eassumption]; [lia | apply may_r; auto].
    - intros j1 le1 m1 v1 m2 L1 T1 R1. first_step R1. }
  assert (AFTER: forall s0 le1 m1 v1 m2 j1, (s0 = Sskip /\ may (nrm r1) le1 m1 \/ s0 = Scontinue /\ may (cnt r1) le1 m1) ->
    (j1 <= n')%nat -> runs ge K j1 (State f s0 (Kloop1 s1 s2 k) e le1 m1) (Returnstate v1 K m2) ->
    done pr vargs v1 m2 b o).
  { intros * M1 L1 R1.
    assert (M2: may (omerge pr (nrm r1) (cnt r1)) le1 m1).
    { destruct M1 as [[_ M1] | [_ M1]]; [apply may_l | apply may_r]; auto. }
    destruct (omerge pr (nrm r1) (cnt r1)) as [M | ] eqn:OM; [ | contradiction].
    destruct (exec s2 M) as [r2 | ] eqn:E2; inv TU.
    assert (X: exists j2, (j2 <= n')%nat /\ runs ge K j2 (State f s2 (Kloop2 s1 s2 k) e le1 m1) (Returnstate v1 K m2)).
    { destruct M1 as [[-> _] | [-> _]]; first_step R1; eexists; (split; [ | eassumption]); lia. }
    destruct X as (j2 & L2 & R2). eapply (SECOND M r2); eauto. }
  assert (OB: forall le1 m1, may (brk r1) le1 m1 -> may out le1 m1).
  { intros. destruct (omerge pr (nrm r1) (cnt r1)) as [M | ]; [ | congruence].
    destruct (exec s2 M) as [r2 | ]; inv TU. apply may_l; auto. }
  eapply (IHs1 n') with (k := Kloop1 s1 s2 k); [lia | exact E1 | constructor; auto | auto | | | | | exact T | eassumption]; [ | | | lia].
  + intros j1 le1 m1 v1 m2 L1 T1 R1. eapply AFTER; eauto.
  + intros j1 le1 m1 v1 m2 L1 T1 R1. first_step R1. eapply OUT; [ | | eassumption]; [lia | auto].
  + intros j1 le1 m1 v1 m2 L1 T1 R1. eapply AFTER; eauto.
- (* break *) inv EX. exact G2.
- (* continue *) inv EX. exact G3.
- (* return *)
  destruct o0 as [a | ]; apply good_true; intros j le m v m' LJ T R; first_step R;
  match goal with X: runs _ _ _ _ _ |- _ => rename X into R end; rewrite CC in R;
  apply runs_returned in R; inv R.
  + destruct (fulfilled _ _ _) eqn:FU in EX; inv EX. eapply at_return; [exact T | | exact FU | eassumption].
    destruct (plain_cast (typeof a) (fn_return f)) eqn:PC; [ | exact I].
    match goal with X: sem_cast _ _ _ _ = _ |- _ => rewrite (plain_cast_same _ _ _ _ _ PC X) end.
    apply (proj1 (look_ok _ _ _ T)); auto.
  + destruct (fulfilled _ _ _) eqn:FU in EX; inv EX. eapply at_return; [exact T | | exact FU | eassumption]. exact I.
- (* switch *)
  destruct (Promises.exec_entries (prog_comp_env p) facts pr (fn_return f) (declared f) sl false st) as [r1 | ] eqn:EE; inv EX. simpl in *.
  intros j le m v m' LJ T R. first_step R.
  match goal with X: sem_switch_arg _ _ = Some ?y |- _ => set (z := y) in *; clearbody z end.
  edestruct entries_ok with (z := z) as (r2 & E2 & PO); [exact EE | ].
  pose proof (fine_chosen z _ H) as FS.
  pose proof (may_part _ _ PO) as MP.
  eapply (FS n) with (k := Kswitch k); [auto | exact E2 | constructor; auto | auto | | | | | exact T | eassumption]; [ | | | lia].
  + intros j1 le1 m1 v1 m2 L1 T1 R1. first_step R1.
    eapply G1; [ | | eassumption]; [lia | apply may_l; apply (MP le1 m1); exact T1].
  + intros j1 le1 m1 v1 m2 L1 T1 R1. first_step R1.
    eapply G1; [ | | eassumption]; [lia | apply may_r; apply (MP le1 m1); exact T1].
  + intros j1 le1 m1 v1 m2 L1 T1 R1. first_step R1.
    eapply G3; [ | | eassumption]; [lia | apply (MP le1 m1); exact T1].
Qed.

End RUN.

(** *** A function *)

Lemma start_ok: forall pr vargs b o e,
  (forall a, nth_error vargs (param pr) = Some a -> how pr = Direct -> a = Vptr b o) ->
  forall params i rest le0 le t, bind_parameter_temps params rest le0 = Some le ->
  (forall j, nth_error rest j = nth_error vargs (i + j)) ->
  (forall x v a, le0!x = Some v -> t!x = Some a -> is_val vargs b o e a v) ->
  (forall x v a, le!x = Some v -> (start pr i params t)!x = Some a -> is_val vargs b o e a v).
Proof.
  intros pr vargs b o e IT. induction params as [ | [x ty] params]; simpl; intros i rest le0 le t B N H.
- destruct rest; inv B. exact H.
- destruct rest as [ | v rest]; [discriminate | ].
  assert (A: nth_error vargs i = Some v) by (rewrite <- (Nat.add_0_r i), <- N; reflexivity).
  eapply IHparams; [exact B | | ].
  + intros j. replace (S i + j)%nat with (i + S j)%nat by lia. rewrite <- N. reflexivity.
  + intros y w a. rewrite !PTree.gsspec. destruct (peq y x); [ | apply H].
    intros X Y. inv X. inv Y. unfold first_value.
    destruct (how pr) eqn:HP; [ | apply at_first; exact A]. destruct (Nat.eqb i (param pr)) eqn:E; [ | apply at_first; exact A].
    apply Nat.eqb_eq in E. subst i. simpl. auto.
Qed.

Theorem function_keeps: forall p facts N f pr,
  (forall g b1 q, In q (facts g) -> Genv.find_symbol (globalenv p) g = Some b1 ->
     exists fd, Genv.find_funct_ptr (globalenv p) b1 = Some fd /\ kept_for (globalenv p) N fd q) ->
  does pr <> Leaves -> keeps_promise (prog_comp_env p) facts f pr = true -> kept_for (globalenv p) (S N) (Internal f) pr.
Proof.
  intros * FACTS NL KP. split; [ | congruence]. intros i k vargs m v m' a b o LI KC R NA CA VB TO NEED. unfold keeps_promise in KP.
  destruct (exec _ _ _ _ _ _ _) as [r | ] eqn:EX; [ | discriminate].
  rewrite !andb_true_iff in KP. destruct KP as [[K1 K2] K3].
  inv R. match goal with X: loose_step _ _ _ _ |- _ => inv_loose X end.
  match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end.
  match goal with X: alloc_variables _ _ _ _ _ _ |- _ => rename X into AL end.
  pose proof (older_alloc _ _ _ _ _ _ AL) as OL.
  assert (FR: forall vars e0 m2 e1 m3, alloc_variables (globalenv p) e0 m2 vars e1 m3 ->
    forall x b1 ty, e1!x = Some (b1, ty) ->
    e0!x = Some (b1, ty) \/ (~ Mem.valid_block m2 b1 /\ Mem.valid_block m3 b1)).
  { induction 1 as [ | e0 m2 i0 t0 l0 m3 b2 m4 e2 A0 A1 IH]; intros x b0 ty0 X; auto.
    pose proof (older_alloc _ _ _ _ _ _ A1) as [O1 _].
    destruct (IH _ _ _ X) as [Y | [Y Z]].
    - rewrite PTree.gsspec in Y. destruct (peq x i0); auto. inv Y. right. split.
      eapply Mem.fresh_block_alloc; eauto. apply O1. eapply Mem.valid_new_block; eauto.
    - right; split; auto. intros V. apply Y. eapply Mem.valid_block_alloc; eauto. }
  assert (FRESH: forall x b1 ty, e!x = Some (b1, ty) -> ~ Mem.valid_block m b1 /\ Mem.valid_block m1 b1).
  { intros x b1 ty X. destruct (FR _ _ _ _ _ AL _ _ _ X) as [Y | Y]; auto.
    unfold empty_env in Y. rewrite PTree.gempty in Y. discriminate. }
  assert (KNOWN: forall j, known pr j = true ->
    exists b1 o1, nth_error vargs j = Some (Vptr b1 o1) /\ Mem.valid_block m b1).
  { unfold known; intros j KN. apply orb_true_iff in KN. destruct KN as [KN | KN].
    - destruct (how pr); [discriminate | ]. apply Nat.eqb_eq in KN. subst j. simpl in CA.
      destruct (loadv_valid _ _ _ _ CA) as (b1 & o1 & SH & V). apply ahead_ptr in SH. destruct SH as (o2 & ->). eauto.
    - unfold target_ok in TO. destruct (does pr); try discriminate. apply Nat.eqb_eq in KN. subst j. auto. }
  assert (GOOD: forall s, (s = Sskip \/ s = Sbreak \/ s = Scontinue) -> forall st,
    (s = Sskip -> forall st0, st = Some st0 -> fulfilled pr st0 Unk = true) ->
    (s <> Sskip -> st = None) ->
    good p pr f vargs m b o e k N st s k).
  { intros s S st F1 F2 j le1 m2 v1 m3 LJ M R1.
    destruct st as [st | ]; [ | contradiction].
    assert (s = Sskip) as ->. { destruct S as [S | [S | S]]; auto; specialize (F2 ltac:(congruence)); discriminate. }
    inv R1. match goal with X: loose_step _ _ _ _ |- _ => inv_loose X end; try contradiction.
    match goal with X: runs _ _ _ _ _ |- _ => apply runs_returned in X; inv X end.
    destruct M as [(F & FD & V9) | M].
    { unfold releasing in F. apply proj_sumbool_true in F. unfold done. rewrite F.
      eapply older_freed; [eapply older_free_list; eauto | exact V9 | exact FD]. }
    eapply at_return with (rv := Unk); eauto. intros; eapply FRESH; eauto. exact I. }
  assert (NE: given_frees (globalenv p) N (needs pr) vargs).
  { intros x IN. destruct (NEED _ IN) as (v0 & fd & A & B & C). exists v0, fd; split; auto. split; auto.
    intros i0 k0 args1 m2 v1 m3 a1 b2 o2 LJ. apply C. lia. }
  eapply (exec_ok p facts pr f vargs m b o e k N) with (n := N) (k := k) (st := first_know pr (fn_params f));
    [ | | | exact KNOWN | exact NE | exact FACTS | | exact EX | constructor | apply call_cont_id; auto | | | | | | eassumption]; auto; try lia.
- intros; eapply FRESH; eauto.
- intros x. rewrite (Bodies.alloc_names _ _ _ _ _ _ AL). unfold declared, empty_env. rewrite PTree.gempty.
  rewrite existsb_exists. unfold var_names. rewrite in_map_iff. split.
  + intros ([y ty] & IN & E) [_ C]. apply Pos.eqb_eq in E. apply C. exists (y, ty); auto.
  + intros C. destruct (in_dec peq x (map fst (fn_vars f))) as [IN | NI].
    * apply in_map_iff in IN. destruct IN as (y & E & IN). exists y; split; auto. apply Pos.eqb_eq; auto.
    * exfalso. apply C. split; auto. rewrite <- in_map_iff. exact NI.
- apply GOOD; auto. intros _ st0 E. rewrite E in K1. auto. congruence.
- apply GOOD; auto. discriminate. intros _. destruct (brk r); auto; discriminate.
- apply GOOD; auto. discriminate. intros _. destruct (cnt r); auto; discriminate.
- simpl. right. constructor; simpl; try discriminate.
  + intros x w LE. unfold get; simpl. destruct ((start pr O (fn_params f) (PTree.empty aval))!x) eqn:ST; [ | exact I].
    eapply (start_ok pr vargs b o e) with (le0 := create_undef_temps (fn_temps f)) (i := O); eauto.
    * intros a1 N1 HP. rewrite HP in CA. simpl in CA. congruence.
    * intros y w0 a1 _ Y. rewrite PTree.gempty in Y. discriminate.
  + intros c IN. destruct (how pr) eqn:HP; [contradiction | ]. destruct IN as [<- | []].
    exists (ahead d a); split; [simpl; rewrite NA; reflexivity | ]. simpl in CA. destruct (loadv_valid _ _ _ _ CA) as (b1 & o1 & SH & V). rewrite SH in *.
    unfold Mem.loadv in *. destruct (zle _ _); [ | discriminate]. eapply alloc_load; eauto.
  + apply OL.
  + intros; eapply FRESH; eauto.
  + intros c [].
Qed.

(** *** The whole program *)

(** The promise, for every run and without counting steps. *)

Definition releases_first (ge: genv) (fd: fundef) : Prop :=
  forall k rest m v m' b o, is_call_cont k ->
    run_to ge k (Callstate fd (Vptr b o :: rest) k m) (Returnstate v k m') ->
    Mem.valid_block m b -> freed m' b o.

Definition keeps (ge: genv) (fd: fundef) (pr: promise) : Prop :=
  forall k vargs m v m' a b o, is_call_cont k ->
    run_to ge k (Callstate fd vargs k m) (Returnstate v k m') ->
    nth_error vargs (param pr) = Some a -> carries (how pr) m a b o -> Mem.valid_block m b ->
    target_ok pr vargs m ->
    (forall x, In x (needs pr) -> exists f fd', nth_error vargs x = Some f
       /\ Genv.find_funct ge f = Some fd' /\ releases_first ge fd') ->
    done pr vargs v m' b o.

Lemma free_kept: forall ge N targs tres cc, kept_for ge N (External EF_free targs tres cc) frees.
Proof.
  intros ge N targs tres cc. split; [ | discriminate]. intros i k vargs m v m' a b o _ _ R NA CA VB _ _.
  apply runs_run_to in R. apply external_run in R. destruct R as (t & X). simpl in *. subst a.
  destruct vargs as [ | a rest]; inv NA. inv X. intros P.
  eapply Mem.perm_free_2 with (ofs := - size_chunk Mptr); eauto.
  pose proof (Ptrofs.unsigned_range sz). change (size_chunk Mptr) with 8. lia.
Qed.

Lemma free_leaves: forall ge N targs tres cc, kept_for ge N (External EF_free targs tres cc) leaves.
Proof.
  intros ge N targs tres cc. split; [intros i k vargs m v m' a b o _ _ _ _ _ _ _ _; exact I | ].
  intros _ i k vargs m v m' _ _ R c a w L. apply runs_run_to in R. apply external_run in R. destruct R as (t & X). simpl in X.
  inv X; auto. unfold Mem.loadv in *. destruct a; try discriminate. destruct (zle _ _); [ | discriminate].
  eapply Mem.load_free_2; eauto.
Qed.

Lemma defined: forall (p: program) id fd b1, (prog_defmap p)!id = Some (Gfun fd) ->
  Genv.find_symbol (globalenv p) id = Some b1 -> Genv.find_funct_ptr (globalenv p) b1 = Some fd.
Proof.
  intros * D S. apply Genv.find_def_symbol in D. destruct D as (b2 & S2 & D).
  change (Genv.find_symbol (Genv.globalenv p) id = Some b1) in S.
  change (Genv.find_funct_ptr (Genv.globalenv p) b1 = Some fd).
  apply Genv.find_funct_ptr_iff. congruence.
Qed.

Theorem all_kept: forall p t, all_ok p t = true -> forall N id b1 q, In q (facts_in t id) ->
  Genv.find_symbol (globalenv p) id = Some b1 ->
  exists fd, Genv.find_funct_ptr (globalenv p) b1 = Some fd /\ kept_for (globalenv p) N fd q.
Proof.
  intros * OK.
  assert (EACH: forall id q, In q (facts_in t id) -> promise_ok p (facts_in t) id q = true).
  { unfold facts_in at 1; intros id q I. destruct (t!id) as [l | ] eqn:T; [ | contradiction].
    apply PTree.elements_correct in T. unfold all_ok in OK. rewrite forallb_forall in OK.
    specialize (OK _ T). simpl in OK. rewrite forallb_forall in OK. auto. }
  induction N as [ | N IH]; intros id b1 q I FS; pose proof (EACH _ _ I) as PO; unfold promise_ok in PO;
  destruct ((prog_defmap p)!id) as [[fd | ] | ] eqn:D; try discriminate;
  pose proof (defined _ _ _ _ D FS) as FP; exists fd; split; auto.
- split; [intros j k vargs m v m' a b o LJ KC R | intros _ j k vargs m v m' LJ KC R]; replace j with O in R by lia; inv R.
- destruct fd as [f | ef targs tres cc].
  { apply andb_true_iff in PO. destruct PO as [NL PO]. apply function_keeps with (facts := facts_in t); eauto. intros E. rewrite E in NL. discriminate. }
  destruct ef; try discriminate. apply orb_true_iff in PO. destruct PO as [PO | PO]; apply proj_sumbool_true in PO; subst q; [apply free_kept | apply free_leaves].
Qed.

Lemma prune_ok: forall n p t, all_ok p (prune_promises n p t) = true.
Proof.
  induction n; intros; simpl; destruct (all_ok p t) eqn:OK; auto.
Qed.

(** Every promise that is found is kept. *)

Theorem promises_kept: forall p id b1 fd pr, In pr (facts_in (promises p) id) ->
  Genv.find_symbol (globalenv p) id = Some b1 -> Genv.find_funct_ptr (globalenv p) b1 = Some fd ->
  keeps (globalenv p) fd pr.
Proof.
  intros * I FS FP k vargs m v m' a b o KC R NA CA VB TO NE. apply run_to_runs in R. destruct R as (n & R).
  destruct (all_kept p (promises p) (prune_ok _ _ _) n _ _ _ I FS) as (fd' & FP' & KF).
  assert (fd' = fd) by congruence. subst fd'. eapply (proj1 KF); eauto.
  intros x IN. destruct (NE _ IN) as (f & fd' & A & B & C). exists f, fd'; split; auto. split; auto.
  intros j k1 args m1 v1 m2 a1 b2 o2 _ KC1 R1 N1 C1 V1 _ _. simpl in *. subst a1.
  destruct args as [ | a1 rest]; inv N1. unfold done; simpl. eapply C; eauto. eapply runs_run_to; eauto.
Qed.

Lemma has_symbol: forall (p: program) id fd, (prog_defmap p)!id = Some (Gfun fd) ->
  exists b1, Genv.find_symbol (globalenv p) id = Some b1
    /\ Genv.find_funct_ptr (globalenv p) b1 = Some fd.
Proof.
  intros * D. pose proof D as D'. apply Genv.find_def_symbol in D. destruct D as (b1 & S & _).
  exists b1; split; [exact S | ]. eapply defined; eauto.
Qed.

Corollary promises_kept_by: forall p id fd pr, In pr (facts_in (promises p) id) ->
  (prog_defmap p)!id = Some (Gfun fd) -> keeps (globalenv p) fd pr.
Proof. intros * I D. destruct (has_symbol _ _ _ D) as (b1 & A & B). eapply promises_kept; eauto. Qed.

Corollary promises_free: forall p id b1 fd, In frees (facts_in (promises p) id) ->
  Genv.find_symbol (globalenv p) id = Some b1 -> Genv.find_funct_ptr (globalenv p) b1 = Some fd ->
  releases_first (globalenv p) fd.
Proof.
  intros * I FS FP k rest m v m' b o KC R VB.
  exact (promises_kept _ _ _ _ _ I FS FP k (Vptr b o :: rest) m v m' (Vptr b o) b o KC R eq_refl eq_refl VB
           Logic.I (fun x F => False_ind _ F)).
Qed.

(** ** What signatures promise *)

(** What a signature says that a function does: release its [PDrop] parameters, and give back what
  its result owns.

  A function that changes what a variable owns, such as one that adds to a vector, drops the old
  resource and puts a new one into the same variable. It need not release anything: the new
  resource may be the same memory. *)

(** One that releases its argument or gives it back, such as [realloc], promises neither. *)

Definition duties (sg: fsig) : list (act * nat) :=
  if negb (fits_result sg) then nil else
  flat_map (fun j => if updates sg j then nil else
                     match nth_error (sig_params sg) j with Some PDrop => (Releases, j) :: nil | _ => nil end)
    (seq 0 (length (sig_params sg)))
  ++ match sig_result sg with
     | RMoveOf j => (match sig_out sg with Some n => Stores n 0 | None => Returns end, j) :: nil
     | _ => nil end.

(** The place in the structure does not matter. *)

Definition same_act (x y: act) : bool := match x, y with Stores n _, Stores n' _ => Nat.eqb n n' | _, _ => act_eq x y end.

Definition fulfills (d: act * nat) (pr: promise) : bool :=
  same_act (does pr) (fst d) && Nat.eqb (param pr) (snd d).

(** The promise for a duty, preferably one that needs nothing. *)

Definition promise_for (l: list promise) (d: act * nat) : option promise :=
  match find (fun pr => fulfills d pr && match needs pr with nil => true | _ => false end) l with
  | Some pr => Some pr
  | None => find (fulfills d) l
  end.

(** A function that clears a structure with several pointers has to release all of them. So there is a promise for each. If it is
  not known where the pointers are, there is none. *)

Definition at_place (x: Z) (pr: promise) : bool := match how pr with Boxed y => Z.eqb x y | Direct => false end.

Definition promises_for (ce: composite_env) (fd: fundef) (sg: fsig) (l: list promise) (d: act * nat) : list (option promise) :=
  match fst d, sig_out sg, type_of_fundef fd with
  | Releases, Some n, Tfunction targs _ _ =>
      if Nat.eqb n (snd d) then
        match nth_error targs n with
        | Some (Tpointer (Tstruct _ _ as t) _) =>
            match Numbers.pointer_slots ce t with
            | Some ((_ :: _ :: _) as ds) => map (fun x => promise_for (filter (at_place x) l) d) ds
            | _ => promise_for l d :: nil end
        | _ => promise_for l d :: nil end
      else promise_for l d :: nil
  | _, _, _ => promise_for l d :: nil end.

Lemma promise_for_in: forall l d pr, promise_for l d = Some pr -> In pr l /\ fulfills d pr = true.
Proof.
  unfold promise_for; intros l d pr PF. destruct (find _ _) as [q | ] eqn:F in PF.
- injection PF as ->. apply find_some in F. destruct F as [F1 F2]. apply andb_true_iff in F2. tauto.
- apply find_some in PF. exact PF.
Qed.

Lemma promises_for_in: forall ce fd sg l d pr, In (Some pr) (promises_for ce fd sg l d) -> In pr l /\ fulfills d pr = true.
Proof.
  intros * I. assert (ONE: In (Some pr) (promise_for l d :: nil) -> In pr l /\ fulfills d pr = true).
  { intros [E | []]. apply promise_for_in; auto. }
  unfold promises_for in I.
  repeat match type of I with In _ (match ?x with _ => _ end) => destruct x; auto end;
    try (destruct I as [I | []]; discriminate).
  apply in_map_iff in I. destruct I as (x & E & _). apply promise_for_in in E. destruct E as [E F]. apply filter_In in E. tauto.
Qed.

(** For each trusted function that is in the program and has duties: each duty, and its promise. *)

Definition same_duty (d1 d2: act * nat) : bool := act_eq (fst d1) (fst d2) && Nat.eqb (snd d1) (snd d2).

Lemma same_duty_ok: forall d1 d2, same_duty d1 d2 = true -> d1 = d2.
Proof.
  unfold same_duty; intros [a1 n1] [a2 n2] H. apply andb_true_iff in H. destruct H as [H1 H2].
  apply proj_sumbool_true in H1. apply Nat.eqb_eq in H2. simpl in *. congruence.
Qed.

Definition delivery (sp: spec) (p: program) : list (ident * list (act * nat * option promise)) :=
  let t := promises p in
  flat_map (fun x =>
    match (prog_defmap p)!(fst x), duties (snd x) with
    | Some (Gfun fd), d :: ds =>
        (fst x, flat_map (fun d => map (pair d) (promises_for (prog_comp_env p) fd (snd x) (facts_in t (fst x)) d)) (d :: ds)) :: nil
    | _, _ => nil end) (PTree.elements sp).

(** Everything in this list that has a promise is proved. *)

Theorem delivery_sound: forall sp p id l d pr b1 fd, In (id, l) (delivery sp p) -> In (d, Some pr) l ->
  Genv.find_symbol (globalenv p) id = Some b1 -> Genv.find_funct_ptr (globalenv p) b1 = Some fd ->
  same_act (does pr) (fst d) = true /\ param pr = snd d /\ keeps (globalenv p) fd pr.
Proof.
  unfold delivery; intros * I J FS FP. apply in_flat_map in I. destruct I as ([id1 sg] & _ & I). simpl in I.
  destruct ((prog_defmap p)!id1) as [[fd1 | ] | ]; try contradiction.
  destruct (duties sg) as [ | d1 ds]; [contradiction | ]. destruct I as [E | []].
  apply pair_equal_spec in E. destruct E as [-> E]. rewrite <- E in J. clear E.
  change (In (d, Some pr) (flat_map (fun d => map (pair d) (promises_for (prog_comp_env p) fd1 sg (facts_in (promises p) id) d)) (d1 :: ds))) in J.
  apply in_flat_map in J. destruct J as (d0 & _ & J). apply in_map_iff in J. destruct J as (o & E & PF). injection E as -> ->.
  pose proof (promises_for_in _ _ _ _ _ _ PF) as X.
  destruct X as [X F]. unfold fulfills in F. apply andb_true_iff in F. destruct F as [F1 F2].
  apply Nat.eqb_eq in F2. split; [exact F1 | split; [exact F2 | ]].
  eapply promises_kept; eauto.
Qed.

(** If a function clears a structure with several pointers, this list has a promise for each of them, or says that one is missing. *)

Theorem delivery_covers: forall sp p id l sg fd n targs tres cc sid a a' x ds,
  In (id, l) (delivery sp p) -> sp!id = Some sg -> (prog_defmap p)!id = Some (Gfun fd) ->
  In (Releases, n) (duties sg) -> sig_out sg = Some n -> type_of_fundef fd = Tfunction targs tres cc ->
  nth_error targs n = Some (Tpointer (Tstruct sid a) a') ->
  Numbers.pointer_slots (prog_comp_env p) (Tstruct sid a) = Some ds -> (1 < length ds)%nat -> In x ds ->
  exists o, In ((Releases, n), o) l /\ forall pr, o = Some pr -> how pr = Boxed x.
Proof.
  unfold delivery; intros * I SP DM DU SO TF NT PS LE IX. apply in_flat_map in I. destruct I as ([id1 sg1] & I1 & I). cbn [fst snd] in I.
  destruct ((prog_defmap p)!id1) as [[fd1 | ] | ] eqn:DM1; try contradiction.
  destruct (duties sg1) as [ | d1 ds1] eqn:D1; [contradiction | ]. destruct I as [E | []].
  apply pair_equal_spec in E. destruct E as [-> <-]. apply PTree.elements_complete in I1.
  assert (sg1 = sg) by congruence. assert (fd1 = fd) by congruence. subst. rewrite <- D1.
  exists (promise_for (filter (at_place x) (facts_in (promises p) id)) (Releases, n)). split.
- apply in_flat_map. exists (Releases, n). split; [exact DU | ]. apply in_map.
  unfold promises_for. cbn [fst snd]. rewrite SO, TF, Nat.eqb_refl, NT, PS.
  destruct ds as [ | d2 [ | d3 ds]]; simpl in LE; try lia. exact (in_map (fun x => promise_for (filter (at_place x) (facts_in (promises p) id)) (Releases, n)) (d2 :: d3 :: ds) x IX).
- intros pr PF. apply promise_for_in in PF. destruct PF as [PF _]. apply filter_In in PF. destruct PF as [_ AP].
  unfold at_place in AP. destruct (how pr); [discriminate | ]. apply Z.eqb_eq in AP. congruence.
Qed.

(** The functions that calls of [g] pass as the arguments [xs], and whether they are proved to
  release what they get. [None] is an argument that does not name a function. *)

Fixpoint passed (t: PTree.t (list promise)) (g: ident) (xs: list nat) (s: statement) : list (option ident * bool) :=
  match s with
  | Scall _ (Evar h _) al =>
      if Pos.eqb h g then
        map (fun x => match nth_error al x with
                      | Some (Evar f (Tfunction _ _ _)) =>
                          (Some f, proj_sumbool (in_dec promise_eq frees (facts_in t f)))
                      | _ => (None, false) end) xs
      else nil
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => passed t g xs s1 ++ passed t g xs s2
  | Slabel _ s => passed t g xs s
  | Sswitch _ sl => passed_cases t g xs sl
  | _ => nil
  end
with passed_cases (t: PTree.t (list promise)) (g: ident) (xs: list nat) (sl: labeled_statements) : list (option ident * bool) :=
  match sl with LSnil => nil | LScons _ s sl => passed t g xs s ++ passed_cases t g xs sl end.

Definition passed_in (p: program) (g: ident) (xs: list nat) : list (option ident * bool) :=
  let t := promises p in
  flat_map (fun x => match snd x with Gfun (Internal f) => passed t g xs (fn_body f) | _ => nil end) (prog_defs p).
