(** * Leaks

  The checker of [Checker] never accepts a program that releases a resource twice, or
  uses it too late. It says nothing about a resource that is never released. This file
  adds a check for that, on its own: it does not change what is accepted.

  The check goes through the body of a function along every path, and keeps the list of
  what the function still owes: one _debt_ for each resource that it owns, with the
  variables that hold its pointer. A debt is settled when the resource is released, or
  given to another function. Nothing may be left on return, except what the function's
  claim lets it return.

  A primitive that makes a resource may fail and return [NULL], and then there is
  nothing to release. So a debt is about a pointer to a block: where the program has
  found that one of the variables is null, there is no debt.

  A container that a primitive has filled is a structure, and its pointer is a field of it. A test
  of this field says the same, as long as the field is what the primitive has left there. The search knows
  this if it is told how structures are laid out: see [insight]. Then the pointer can also be read from there, as in [return x.name]: see [carries]. The proof needs more then: that primitives do
  not change a variable that they are not given. It is in [Untouched].

  [nothing_leaks] says what the check guarantees: when [main] returns, the resource of
  every block that a primitive returned has been released, or given to a trusted
  function that keeps it. _Released_ is what the signatures say: that [free], or a
  trusted function with a [drop] parameter, does release is not proved here. *)

From compcert Require Import Coqlib Maps AST Integers Values Memory Events Globalenvs Smallstep.
From compcert Require Import Ctypes Cop Clight.
From Verown Require Import Loose Outline.
From Verown Require Import Ownership ClightMonitor Simulation Contract Invariant Checker Numbers Provenance Frames Escape.

(** ** Debts *)

(** Where a debt comes from. This is only for messages. *)

Inductive origin : Type :=
  | From (s: statement)        (**r the call that made or returned the resource *)
  | Param (id: ident).         (**r a parameter that the claim makes the function own *)

(** A place in a variable: its offset there. *)

Definition slot : Type := (ident * Z)%type.

Definition slot_eq: forall x y: slot, {x = y} + {x <> y}.
Proof. intros. decide equality; [apply zeq | apply peq]. Defined.

(** [slots] are places that still have the pointer, because a primitive has left it there, or the program has stored it.
  [hands] are variables that stand for the resource, but may hold another value than its pointer, as far as is known here: [old]
  after [old = b.data], where nothing is known about what the memory of [b] holds. If such a variable is null, this says nothing
  about the resource. But when it is released, so is the resource. *)

Record debt : Type := mk_debt { names : list place; hands : list place; slots : list slot; since : origin }.

Definition debts := list debt.

Definition among (q: place) (l: list place) : bool := proj_sumbool (in_dec place_eq q l).

Definition map_names (f: list place -> list place) (D: debts) : debts :=
  map (fun d => mk_debt (f (names d)) (f (hands d)) (slots d) (since d)) D.

Definition map_slots (f: list slot -> list slot) (D: debts) : debts :=
  map (fun d => mk_debt (names d) (hands d) (f (slots d)) (since d)) D.

(** [q] stands for the resource. *)

Definition stands (q: place) (d: debt) : bool := among q (names d) || among q (hands d).

Definition mem_slot (x: slot) (l: list slot) : bool := proj_sumbool (in_dec slot_eq x l).

(** [q] is given another value. *)

Definition without (q: place) (D: debts) : debts := map_names (remove place_eq q) D.

(** The resource that [q] holds was never there. *)

Definition settle (q: place) (D: debts) : debts :=
  filter (fun d => negb (among q (names d))) D.

(** The resource that [q] stands for is released or given away. *)

Definition paid (q: place) (D: debts) : debts :=
  filter (fun d => negb (stands q d)) D.

Definition owes_by (q: place) (o: origin) : debt := mk_debt (q :: nil) nil nil o.

(** ** Expressions *)

(** The variable whose handle [a] stands for, if it has one. *)

Definition root (a: expr) : option place :=
  match roots false a with q :: _ => Some q | nil => None end.

(** The temporary that has the same value as [a], when it is a pointer. *)

Fixpoint exact (a: expr) : option ident :=
  match a with
  | Etempvar id _ => Some id
  | Ecast a (Tpointer _ _) => exact a
  | _ => None
  end.

Fixpoint is_null (a: expr) : bool :=
  match a with
  | Econst_int n _ => Int.eq n Int.zero
  | Econst_long n _ => Int64.eq n Int64.zero
  | Ecast a (Tint _ _ _ | Tlong _ _ | Tpointer _ _) => is_null a
  | _ => false
  end.

Definition null_side (a1 a2: expr) : option ident :=
  if is_pointer (typeof a1) && is_null a2 then exact a1 else None.

Definition null_test (a1 a2: expr) : option ident :=
  match null_side a1 a2 with Some id => Some id | None => null_side a2 a1 end.

(** The temporary that holds no pointer when the condition [a] is [b]. *)

Fixpoint null_if (b: bool) (a: expr) : option ident :=
  match a with
  | Eunop Onotbool a _ => null_if (negb b) a
  | Ebinop Oeq a1 a2 _ => if b then null_test a1 a2 else None
  | Ebinop One a1 a2 _ => if b then None else null_test a1 a2
  | _ => if b then None else exact a
  end.

(** *** Addresses of variables

  A buffer is often a variable if it is small, and comes from [malloc] otherwise. Then the program asks [if (p != buf) free(p);]. Memory that a primitive has returned is not a variable,
  so there is no debt where [p] is equal to [buf]. *)

Definition is_place (ty: type) : bool := match ty with Tpointer _ _ | Tarray _ _ _ => true | _ => false end.

Section VARIABLE_ADDRESS.

Variable ce: composite_env.
Variable loc: ident -> bool.     (**r the local variables in memory *)

(** A field of a local variable, such as [s.room], that has at least one byte. Without one, its address could be the one of something else. *)

Definition part_of_local (a: expr) : bool :=
  match path ce a with Some (Evar y _, _, _) => loc y && (0 <? sizeof ce (typeof a)) | _ => false end.

Fixpoint variable_address (a: expr) : bool :=
  match a with
  | Evar _ (Tarray _ _ _) => true
  | Eaddrof (Evar _ _) _ => true
  | Efield _ _ (Tarray _ _ _) => part_of_local a
  | Eaddrof (Efield _ _ _ as q) _ => part_of_local q
  | Ecast a (Tpointer _ _) => variable_address a
  | _ => false
  end.

End VARIABLE_ADDRESS.

Section VARIABLE_TEST.

(** Where the pointer comes from: [exact] finds a temporary, and [slot_of] a place in a variable. *)

Variable A: Type.
Variable address: expr -> bool.
Variable first: expr -> option A.

Definition variable_side (a1 a2: expr) : option A :=
  if is_pointer (typeof a1) && is_place (typeof a2) && address a2 then first a1 else None.

Definition variable_test (a1 a2: expr) : option A :=
  match variable_side a1 a2 with Some id => Some id | None => variable_side a2 a1 end.

(** The temporary or place that holds the address of a variable when the condition [a] is [b]. *)

Fixpoint variable_if (b: bool) (a: expr) : option A :=
  match a with
  | Eunop Onotbool a _ => variable_if (negb b) a
  | Ebinop Oeq a1 a2 _ => if b then variable_test a1 a2 else None
  | Ebinop One a1 a2 _ => if b then None else variable_test a1 a2
  | _ => None
  end.

End VARIABLE_TEST.

Arguments variable_side {A}.
Arguments variable_test {A}.
Arguments variable_if {A}.

(** *** Pointers in structures *)

(** What the search is told: the layout of structures, and which functions never leave a pointer at
  this offset of the structure that they fill, if it has this size. *)

Record insight : Type := mk_insight { layout : composite_env; leaves_nothing : ident -> Z -> Z -> bool }.

(** The place in a variable that the pointer [a] is read from. *)

Definition place_in_variable (ce: composite_env) (a: expr) : option slot :=
  match path ce a with Some (Evar x _, d, _) => Some (x, d) | _ => None end.

Fixpoint slot_of (ce: composite_env) (a: expr) : option slot :=
  match a with
  | Ecast a (Tpointer _ _) => slot_of ce a
  | _ => if is_pointer (typeof a) then place_in_variable ce a else None
  end.

(** As [null_if], for the place that [first] finds. *)

Definition slot_test (first: expr -> option slot) (a1 a2: expr) : option slot :=
  let side a1 a2 := if is_pointer (typeof a1) && is_null a2 then first a1 else None in
  match side a1 a2 with Some id => Some id | None => side a2 a1 end.

Fixpoint null_slot (first: expr -> option slot) (b: bool) (a: expr) : option slot :=
  match a with
  | Eunop Onotbool a _ => null_slot first (negb b) a
  | Ebinop Oeq a1 a2 _ => if b then slot_test first a1 a2 else None
  | Ebinop One a1 a2 _ => if b then None else slot_test first a1 a2
  | _ => if b then None else first a
  end.

(** Without an insight, [slots] says something only before the first assignment and the first call, see [Inplace]. *)

Definition given (ce: composite_env) (w: option insight) (loc: ident -> bool) (b: bool) (a: expr) (D: debts) : debts :=
  let D := match null_if b a with Some id => settle (PTemp id) D | None => D end in
  match w with
  | Some w => let address := variable_address (layout w) loc in
              let D := match variable_if address exact b a with Some id => settle (PTemp id) D | None => D end in
              let D := match variable_if address (slot_of (layout w)) b a with Some x => filter (fun d => negb (mem_slot x (slots d))) D | None => D end in
              match null_slot (slot_of (layout w)) b a with
              | Some x => filter (fun d => negb (mem_slot x (slots d))) D
              | None => D end
  | None => match null_slot (slot_of ce) b a with
              | Some x => filter (fun d => negb (mem_slot x (slots d))) D
              | None => D end end.

(** ** What an expression reads *)

(** The resource of [d] is what [a] stands for: [a] is the same as a temporary that holds it, or reads it from a variable that has it. *)

Definition carries (w: option insight) (a: expr) (d: debt) : bool :=
  match exact a with
  | Some q => among (PTemp q) (names d)
  | None =>
      match w with
      | Some w => match slot_of (layout w) a with
                  | Some x => mem_slot x (slots d) && among (PVar (fst x)) (names d)
                  | None => false end
      | None => false end
  end.

(** It goes where the value of [a] goes. *)

Definition hand_on (w: option insight) (a: expr) (D: debts) : debts := filter (fun d => negb (carries w a d)) D.

(** ** What statements do to debts *)

Definition set_debts (w: option insight) (id: ident) (a: expr) (D: debts) : debts :=
  map (fun d => let l := remove place_eq (PTemp id) (names d) in
                let l' := remove place_eq (PTemp id) (hands d) in
                if carries w a d then mk_debt (PTemp id :: l) l' (slots d) (since d)
                else mk_debt l (if match root a with Some q => stands q d | None => false end then PTemp id :: l' else l') (slots d) (since d)) D.

Definition held_in (oq: option place) (l: list place) : bool :=
  match oq with Some q => among q l | None => false end.

(** What the assignment copies, unless it is a structure at an address. *)

Definition stored_root (a1 a2: expr) : option place := if by_address a1 a2 then None else root a2.

(** If the assignment replaces what the variable held, then the variable is no longer a name for that. *)

Definition assign_debts (ce: composite_env) (e: env) (a1 a2: expr) (D: debts) : debts :=
  match var_base a1 with
  | Some (PVar id) =>
      if is_local e id
      then map_names (fun l =>
             if held_in (stored_root a1 a2) l then PVar id :: remove place_eq (PVar id) l
             else if overwrites ce a1 then remove place_eq (PVar id) l else l) D
      else D
  | _ => D
  end.

(** Can the value of [a], or its address if [lv], be the address of a variable in [V], or what a
  temporary in [X] holds? What is loaded from memory never is. *)

Fixpoint hot (X V: ident -> bool) (lv: bool) (a: expr) : bool :=
  match a with
  | Etempvar x _ => X x
  | Evar x ty => (lv || negb (loads ty)) && V x
  | Ederef a1 ty | Efield a1 _ ty => (lv || negb (loads ty)) && hot X V false a1
  | Eaddrof a1 _ => hot X V true a1
  | Ecast a1 _ => hot X V false a1
  | Ebinop _ a1 a2 _ => hot X V false a1 || hot X V false a2
  | _ => false
  end.

Definition nobody : ident -> bool := fun _ => false.

(** An assignment to [a1] does not change the pointer in [x]: it is to another field. *)

Definition beside (ce: composite_env) (x: slot) (a1: expr) : bool :=
  match place_in_variable ce a1 with
  | Some (y, d) => Pos.eqb (fst x) y && ((d + sizeof ce (typeof a1) <=? snd x) || (snd x + size_chunk AST.Mptr <=? d))
  | _ => false end.

(** A copy of [n] bytes from [(y, d2)] to [(x, d1)] takes the pointer in [z] with it. *)

Definition taken_along (n: Z) (y: ident) (d2: Z) (x: ident) (d1: Z) (z: slot) : option slot :=
  if Pos.eqb (fst z) y && (d2 <=? snd z) && (snd z + size_chunk AST.Mptr <=? d2 + n) then Some (x, d1 + (snd z - d2)) else None.

Definition copied_slots (ce: composite_env) (ok: ident -> bool) (a1 a2: expr) (l: list slot) : list slot :=
  if copied (typeof a1) && copied (typeof a2)
  then match place_in_variable ce a1, place_in_variable ce a2 with
       | Some (x, d1), Some (y, d2) =>
           if ok x && Z.eqb ((d1 - d2) mod align_chunk AST.Mptr) 0
           then flat_map (fun z => match taken_along (sizeof ce (typeof a1)) y d2 x d1 z with Some z' => z' :: nil | None => nil end) l
           else nil
       | _, _ => nil end
  else nil.

(** The places that have the pointer after the assignment, if [l] did before. [hid] are the variables
  whose address is only used to read, write or call, and [loc] the local ones. *)

Definition moved (w: option insight) (hid loc: ident -> bool) (a1 a2: expr) (l: list slot) : list slot :=
  match w with
  | None => nil
  | Some w =>
      copied_slots (layout w) (fun x => hid x && loc x) a1 a2 l
      ++ filter (fun x => negb (hot nobody (Pos.eqb (fst x)) true a1) || beside (layout w) x a1) l
  end.

(** After [x.p = t], [x] has what [t] holds in the place of [p]. *)

Definition arrived (w: option insight) (hid loc: ident -> bool) (a1 a2: expr) (D: debts) : debts :=
  match w with
  | None => D
  | Some w =>
      match slot_of (layout w) a1, exact a2 with
      | Some x, Some t =>
          if hid (fst x) && loc (fst x)
          then map (fun d => if among (PTemp t) (names d) then mk_debt (names d) (hands d) (x :: slots d) (since d) else d) D
          else D
      | _, _ => D
      end
  end.

(** The same as [moved] for a call with these arguments. *)

Definition untouched (w: option insight) (al: list expr) (l: list slot) : list slot :=
  match w with None => nil | Some _ => filter (fun x => negb (existsb (hot nobody (Pos.eqb (fst x)) false) al)) l end.

Definition hands_over (m: pmode) : bool :=
  match m with PMove | PDrop => true | _ => false end.

(** The arguments of a call to a primitive. *)

Fixpoint pay (ml: list pmode) (al: list expr) (D: debts) : debts :=
  match ml, al with
  | m :: ml', a :: al' =>
      let D' := pay ml' al' D in
      if hands_over m then match root a with Some q => paid q D' | None => D' end else D'
  | _, _ => D
  end.

(** The arguments of a call to a function with a claim, which then has the debt. It must
  get the pointer itself. *)

Fixpoint pay_exact (w: option insight) (ml: list pmode) (al: list expr) (tys: list type) (D: debts) : debts :=
  match ml, al, tys with
  | m :: ml', a :: al', ty :: tys' =>
      let D' := pay_exact w ml' al' tys' D in
      if hands_over m && is_pointer ty then hand_on w a D' else D'
  | _, _, _ => D
  end.

Definition arg_types (a: expr) : list type :=
  match typeof a with Tfunction tys _ _ | Tpointer (Tfunction tys _ _) _ => tys | _ => nil end.

(** Whether the result comes with ownership. *)

Definition gains (sg: fsig) : bool :=
  match sig_result sg with ROwned | RMoveOf _ => true | _ => false end.

(** What is owed for the structure [id] that a primitive fills. *)

Definition filled_type (al: list expr) (i: nat) : type :=
  match nth_error al i with Some (Eaddrof q _) => match var_base q with Some _ => whole_type q | None => Tvoid end | _ => Tvoid end.

(** Where in the variable it is, if the call gets a structure in it, and its size. *)

Definition filled_at (ce: composite_env) (al: list expr) (i: nat) : option (Z * Z) :=
  match nth_error al i with
  | Some (Eaddrof q _) => match path ce q with Some (Evar _ _, d, _) => Some (d, sizeof ce (typeof q)) | _ => None end
  | _ => None end.

Definition leaves_there (w: insight) (g: ident) (d: Z) (al: list expr) (i: nat) : bool :=
  match filled_at (layout w) al i with Some (o, n) => (o <=? d) && leaves_nothing w g (d - o) n | None => false end.

Definition arrives (w: option insight) (hid: ident -> bool) (sg: fsig) (a: expr) (al: list expr) (i: nat)
    (id: ident) (o: origin) : debts :=
  if gains sg then
    match sig_result sg, w with
    | ROwned, Some w =>
        match pointer_slot (layout w) (filled_type al i) with
        | Some d =>
            if Nat.ltb i (length (arg_types a)) && hid id then
              if match a with Evar g (Tfunction _ _ _) => leaves_there w g d al i | _ => false end then nil
              else mk_debt (PVar id :: nil) nil ((id, d) :: nil) o :: nil
            else owes_by (PVar id) o :: nil
        | None => owes_by (PVar id) o :: nil end
    | _, _ => owes_by (PVar id) o :: nil
    end
  else nil.

(** ** The check *)

Inductive leak_kind : Type :=
  | StillOwned         (**r on return *)
  | Overwritten        (**r the last variable that holds the resource gets another value *)
  | Ignored            (**r the result of a call *)
  | NotFollowed.       (**r the check could not follow this statement *)

Record leak : Type := mk_leak {
  kind : leak_kind;
  source_of : option origin;
  lost_at : option statement   (**r [None]: the end of the function *)
}.

(** [Again d D]: the loop at depth [d] can also be reached with the debts [D].
  [Reached D]: the end of a statement can be reached with [D], see [meet_after]. *)

Inductive finding : Type :=
  | Fine
  | Leaky (l: leak)
  | Again (d: nat) (D: debts)
  | Reached (D: debts).

Definition next_debts : Type := debts -> finding.

Definition also (a b: finding) : finding := match a with Fine => b | _ => a end.

Definition is_orphan (d: debt) : bool := match names d, hands d with nil, nil => true | _, _ => false end.

(** Every debt must be held by some variable. *)

Definition held_after (s: statement) (D: debts) (K: next_debts) : finding :=
  match find is_orphan D with
  | Some d => Leaky (mk_leak Overwritten (Some (since d)) (Some s))
  | None => K D
  end.

(** The result of the call [s] arrives. [own] says whether it comes with ownership. *)

Definition receive (optid: option ident) (own: bool) (s: statement) (D: debts)
                   (K: next_debts) : finding :=
  match optid with
  | None => if own then Leaky (mk_leak Ignored (Some (From s)) (Some s)) else K D
  | Some id =>
      held_after s (without (PTemp id) D)
        (fun D' => K (if own then owes_by (PTemp id) (From s) :: D' else D'))
  end.

Definition nothing_owed (os: option statement) (D: debts) : finding :=
  match D with
  | nil => Fine
  | d :: _ => Leaky (mk_leak StillOwned (Some (since d)) os)
  end.

(** Loops. *)

Definition within (d d': debt) : bool :=
  forallb (fun q => among q (names d')) (names d) && forallb (fun x => mem_slot x (slots d')) (slots d)
  && forallb (fun q => stands q d') (hands d).

Definition covered (D I: debts) : bool :=
  forallb (fun d => existsb (fun i => within i d) I) D.

(** What stands for the resource in both. *)

Definition common (i d: debt) : list place * list place :=
  (filter (fun q => among q (names d)) (names i),
   filter (fun q => negb (among q (names d))) (filter (fun q => stands q d) (names i)) ++ filter (fun q => stands q d) (hands i)).

Fixpoint absorb (d: debt) (I: debts) : debts :=
  match I with
  | nil => d :: nil
  | i :: I' =>
      if within i d then I
      else match common i d with
           | (nil, nil) => i :: absorb d I'
           | (l, l') => mk_debt l l' (filter (fun x => mem_slot x (slots d)) (slots i)) (since i) :: I'
           end
  end.

Definition head (d: nat) (I: debts) : next_debts := fun D =>
  if covered D I then Fine else Again d D.

Fixpoint search (fuel: nat) (d: nat) (body: debts -> finding) (D I: debts) {struct fuel}
    : finding :=
  match fuel with
  | O => Leaky (mk_leak NotFollowed None None)
  | S fuel' =>
      match also (head d I D) (body I) with
      | Again d' D' =>
          if Nat.eqb d d' then search fuel' d body D (fold_right absorb I D') else Again d' D'
      | a => a
      end
  end.

Arguments search : simpl never.

(** As in the checker, what follows a statement that can end in several ways is checked once if
  possible: see [join] in [Checker]. *)

Definition onto (I: debts) : next_debts := fun D => if covered D I then Fine else Reached D.

Fixpoint meet_at (tries: nat) (f: bool -> next_debts -> finding) (K: next_debts) (I: debts)
    : finding :=
  match f true (onto I) with
  | Fine => K I
  | Reached D => match tries with O => f false K | S tries' => meet_at tries' f K D end
  | a => a
  end.

Definition meet_after (quick: bool) (f: bool -> next_debts -> finding) (K: next_debts) : finding :=
  if quick then f true K else
  match f true Reached with
  | Reached D => meet_at 2 f K D
  | a => a
  end.

Arguments meet_after : simpl never.

Definition stray : next_debts := fun _ => Leaky (mk_leak NotFollowed None None).

Fixpoint all_fine {A} (f: A -> finding) (l: list A) : finding :=
  match l with nil => Fine | x :: l' => also (f x) (all_fine f l') end.

Record setting : Type := mk_setting {
  tries : nat;
  prims : spec;
  known_claims : spec;
  via_pointer : outlook;
  vars : env;
  returns_owned : bool;
  stays_in : list ident;     (**r what these variables hold may stay there on return, see [Inplace] *)
  returned : type;
  sight : option insight;
  hid : ident -> bool
}.

Definition returned_debts (J: setting) (a: expr) (D: debts) : debts :=
  if returns_owned J && is_pointer (returned J) then hand_on (sight J) a D else D.

Definition left_behind (J: setting) (D: debts) : debts :=
  fold_right (fun x => paid (PVar x)) D (stays_in J).

Fixpoint walk (J: setting) (d: nat) (q: bool) (s: statement) (K Kb Kc: next_debts) {struct s} : next_debts :=
  fun D =>
  let e := vars J in
  match s with
  | Sskip => K D
  | Sset id a => held_after s (set_debts (sight J) id a D) K
  | Sassign a1 a2 => held_after s (assign_debts (structures (via_pointer J)) e a1 a2
                                (arrived (sight J) (hid J) (is_local (vars J)) a1 a2
                                  (map_slots (moved (sight J) (hid J) (is_local (vars J)) a1 a2) D))) K
  | Scall optid a al =>
      match callee (prims J) e a with
      | Some sg =>
          let D1 := pay (sig_params sg) al (map_slots (untouched (sight J) al) D) in
          match sig_out sg with
          | None => receive optid (gains sg) s D1 K
          | Some i =>
              match out_var e al i with
              | Some id =>
                  held_after s (without (PVar id) D1) (fun D2 =>
                    receive optid false s (arrives (sight J) (hid J) sg a al i id (From s) ++ D2) K)
              | None =>
                  (* [NULL] instead of a variable: nothing new can be stored there. Or a variable of the
                     caller, for [walk_own]: what is stored there is the caller's. *)
                  match sig_result sg with
                  | RMoveOf _ => Leaky (mk_leak NotFollowed None (Some s))
                  | _ => receive optid false s D1 K
                  end
              end
          end
      | None =>
      match callee (known_claims J) e a with
      | Some sg =>
          if is_function a
          then receive optid (gains sg) s (map_slots (untouched (sight J) al) (pay_exact (sight J) (sig_params sg) al (arg_types a) D)) K
          else Leaky (mk_leak NotFollowed None (Some s))
      | None =>
      match through a with
      | None => Leaky (mk_leak NotFollowed None (Some s))
      | Some ty =>
      match via_pointer J ty with
      | MayReach _ => Leaky (mk_leak NotFollowed None (Some s))
      | Reaches l =>
          meet_after q (fun _ K =>
            all_fine (fun sg => receive optid (gains sg) s
                                  (map_slots (untouched (sight J) al) (pay_exact (sight J) (sig_params sg) al (arg_types a) D)) K) l) K
      end
      end
      end
      end
  | Ssequence s1 s2 => walk J d false s1 (walk J d q s2 K Kb Kc) Kb Kc D
  | Sifthenelse a s1 s2 =>
      meet_after q (fun q' K =>
        also (walk J d q' s1 K Kb Kc (given (structures (via_pointer J)) (sight J) (is_local (vars J)) true a D))
             (walk J d q' s2 K Kb Kc (given (structures (via_pointer J)) (sight J) (is_local (vars J)) false a D))) K
  | Sloop s1 s2 =>
      meet_after q (fun _ K =>
        search (tries J) d (fun I =>
          let next := walk J (S d) true s2 (head d I) K stray in
          walk J (S d) false s1 next K next I) D D) K
  | Sbreak => Kb D
  | Scontinue => Kc D
  | Sreturn None => nothing_owed (Some s) (left_behind J D)
  | Sreturn (Some a) => nothing_owed (Some s) (returned_debts J a (left_behind J D))
  | Sswitch _ sl => meet_after q (fun q' K => walk_entries J d q' sl false K K Kc D) K
  | _ => Leaky (mk_leak NotFollowed None (Some s))
  end

(** As [exec_cases] and [exec_entries]. *)

with walk_cases (J: setting) (d: nat) (q: bool) (sl: labeled_statements) (K Kb Kc: next_debts) {struct sl} : next_debts :=
  match sl with
  | LSnil => fun D => K D
  | LScons _ s sl => fun D => walk J d false s (walk_cases J d q sl K Kb Kc) Kb Kc D
  end

with walk_entries (J: setting) (d: nat) (q: bool) (sl: labeled_statements) (dflt: bool) (K Kb Kc: next_debts) {struct sl} : next_debts :=
  fun D =>
  match sl with
  | LSnil => if dflt then Fine else K D
  | LScons o s sl =>
      let dflt := match o with None => true | Some _ => dflt end in
      let rest := walk_entries J d q sl dflt K Kb Kc D in
      match s, sl with
      | Sskip, LScons _ _ _ => rest
      | _, _ => also (walk J d false s (walk_cases J d q sl K Kb Kc) Kb Kc D) rest
      end
  end.

(** What a function owes from the start. *)

Fixpoint inherited (ml: list pmode) (params: list (ident * type)) : debts :=
  match ml, params with
  | m :: ml', (id, _) :: params' =>
      if hands_over m then owes_by (PTemp id) (Param id) :: inherited ml' params'
      else inherited ml' params'
  | _, _ => nil
  end.

Definition walk_body (w: option insight) (sp cl: spec) (pt: outlook) (own: bool) (ml: list pmode) (f: function) : finding :=
  let J := mk_setting max_iterations sp cl pt (locals (fn_vars f) empty_env) own nil (fn_return f) w (hidden_of sp f) in
  walk J O true (fn_body f) (nothing_owed None) stray stray (inherited ml (fn_params f)).

Definition walk_claim (w: option insight) (sp cl: spec) (pt: outlook) (f: function) (sg: fsig) : finding :=
  walk_body w sp cl pt (gains sg) (sig_params sg) f.

Definition walk_main (w: option insight) (sp cl: spec) (pt: outlook) (f: function) : finding :=
  walk_body w sp cl pt false nil f.

(** For a function that gets a container: see [check_own]. What it gets belongs to the caller. Nothing is known about
  the memory of the caller, so this does without [insight]. *)

Definition walk_own (sp cl: spec) (pt: outlook) (f: function) (sg: fsig) : finding :=
  walk_body None sp cl pt (match own_result sg with ROwned => true | _ => false end) nil f.

Definition is_fine (a: finding) : bool := match a with Fine => true | _ => false end.

Definition claims_fine (w: option insight) (sp cl: spec) (p: program) : bool :=
  forallb (fun x => match (prog_defmap p)!(fst x) with
                    | Some (Gfun (Internal f)) =>
                        is_fine (walk_claim w sp cl (pointed cl p) f (snd x))
                        && Nat.eqb (length (sig_params (snd x))) (length (fn_params f))
                    | _ => false
                    end) (PTree.elements cl).

Definition no_leaks (w: option insight) (sp cl: spec) (p: program) : bool :=
  claims_fine w sp cl p
  && match (prog_defmap p)!(prog_main p) with
     | Some (Gfun (Internal f)) => is_fine (walk_main w sp cl (pointed cl p) f)
     | _ => false
     end.

(** ** Who owns a resource, before and after an operation *)

Definition owner (L: ledger) (h: handle) (r: resource) : Prop :=
  (handles (own L))!h = Some (Owner r).

Definition released (L: ledger) (r: resource) : Prop := (live (own L))!r = Some false.

Lemma released_fades: forall L L' r, fades L L' -> released L r -> released L' r.
Proof.
  unfold released; intros * F D. destruct (F r) as [A B]. congruence.
  unfold is_live in B. rewrite D in B.
  destruct ((live (own L'))!r) as [[] | ]; auto. specialize (B eq_refl); discriminate. congruence.
Qed.

(** An operation through no handle of [r]'s owner leaves it as it is. *)

Definition lasting {A} (m: M A) : Prop := forall L x L' h r,
  m L = Ok (x, L') -> owner L h r -> owner L' h r.

Lemma lasting_ret: forall A (a: A), lasting (ret a).
Proof. intros A a L x L' h r H O; inv H; auto. Qed.

Lemma lasting_bind: forall A B (m: M A) (f: A -> M B),
  lasting m -> (forall a, lasting (f a)) -> lasting (bind m f).
Proof.
  intros A B m f S1 S2 L x L' h r H O. unfold bind in H.
  destruct (m L) as [[a L1] | v] eqn:E; try discriminate.
  exact (S2 _ _ _ _ _ _ H (S1 _ _ _ _ _ E O)).
Qed.

Lemma emit_owner: forall ev nx L L' h r, emit ev nx L = Ok L' ->
  (forall h' r', ev <> EMove h h' r') -> owner L h r -> owner L' h r.
Proof.
  unfold emit, owner; intros * H N O. destruct (ostep (own L) ev) eqn:S; try discriminate. inv H.
  simpl. destruct ev; step_inv S; unfold set_handle, set_live, is_fresh in *; simpl; auto;
  repeat match goal with
  | H: negb _ = false |- _ => apply negb_false_iff in H
  | H: _ && _ = true |- _ => apply andb_true_iff in H; destruct H
  end; try (rewrite PTree.gmap, O; reflexivity); rewrite !PTree.gsspec; repeat destruct (peq h _); subst; auto; try congruence;
  try (rewrite O in *; discriminate).
  exfalso; eapply N; reflexivity.
Qed.

Lemma lasting_use: forall oh, lasting (use oh).
Proof.
  intros [h0 | ] L a L' h r H O; simpl in H; [ | inv H; auto].
  destruct ((handles (own L))!h0); [ | inv H; auto].
  destruct (emit _ _ _) eqn:E; inv H. eapply emit_owner; eauto. discriminate.
Qed.

Lemma lasting_drop: forall oh, lasting (drop oh).
Proof.
  intros [h0 | ] L a L' h r H O; simpl in H; [ | inv H; auto].
  destruct ((handles (own L))!h0); [ | inv H; auto].
  destruct (emit _ _ _) eqn:E; inv H. eapply emit_owner; eauto. discriminate.
Qed.

Lemma lasting_prune: forall oh, lasting (prune oh).
Proof.
  intros [h0 | ] L a L' h r H O; unfold prune in H; [ | inv H; auto].
  destruct ((handles (own L))!h0); [ | inv H; auto].
  destruct (emit _ _ _) eqn:E; inv H. eapply emit_owner; eauto. discriminate.
Qed.

Lemma lasting_prune_all: forall l, lasting (prune_all l).
Proof. induction l; simpl; auto using lasting_ret, lasting_bind, lasting_prune. Qed.

Lemma lasting_borrow: forall oh, lasting (borrow oh).
Proof.
  intros [h0 | ] L a L' h r H O; unfold borrow in H; simpl in H; [ | inv H; auto].
  destruct ((handles (own L))!h0); [ | inv H; auto].
  destruct (emit _ _ _) eqn:E; inv H. eapply emit_owner; eauto. discriminate.
Qed.

Lemma lasting_acquire: lasting acquire.
Proof.
  intros L a L' h r H O. unfold acquire in H. destruct (emit _ _ _) eqn:E; inv H.
  eapply emit_owner; eauto. discriminate.
Qed.

Lemma lasting_use_all: forall l, lasting (use_all l).
Proof. induction l; simpl; auto using lasting_ret, lasting_bind, lasting_use. Qed.

Lemma lasting_fetch_all: forall E al, lasting (fetch_all E al).
Proof.
  induction al; simpl; auto using lasting_ret. apply lasting_bind; auto using lasting_bind, lasting_ret.
  unfold fetch. destruct (read_from false a); auto using lasting_ret, lasting_borrow.
Qed.

Lemma lasting_produce: forall r hl, lasting (produce r hl).
Proof.
  destruct r; simpl; intros; auto using lasting_ret, lasting_acquire, lasting_borrow.
Qed.

Lemma move_owner: forall h0 L x L' h r, move (Some h0) L = Ok (x, L') -> owner L h r ->
  (h <> h0 /\ owner L' h r) \/ (h = h0 /\ exists h', x = Some h' /\ owner L' h' r).
Proof.
  intros * H O. destruct (peq h h0).
- subst h0. right; split; auto. unfold move in H; simpl in H. pose proof O as O'.
  unfold owner in O. rewrite O in H. destruct (emit _ _ _) eqn:E; inv H.
  exists (next L); split; auto. unfold emit in E. destruct (ostep _ _) eqn:S; inv E.
  unfold owner; simpl. step_inv S. simpl. apply PTree.gss.
- left; split; auto. unfold move in H; simpl in H.
  destruct ((handles (own L))!h0); [ | inv H; auto].
  destruct (emit _ _ _) eqn:E; inv H. eapply emit_owner; eauto. congruence.
Qed.

(** After the parameter modes of a primitive have been applied, [r] has been released, or
  its owner is the same, or it has moved with an argument. *)

Lemma pass_owner_each: forall ml hl L hl' L' h r,
  pass_each ml hl L = Ok (hl', L') -> owner L h r ->
  released L' r
  \/ (owner L' h r /\ forall i m, nth_error ml i = Some m -> nth_error hl i = Some (Some h) ->
                                  hands_over m = false)
  \/ (exists i h', nth_error ml i = Some PMove /\ nth_error hl' i = Some (Some h') /\ owner L' h' r).
Proof.
  induction ml as [ | m ml]; intros * P O.
  { inv P. right; left; split; auto. intros [] ? N; discriminate N. }
  destruct hl as [ | oh hl].
  { inv P. right; left; split; auto. intros [] ? ? N; discriminate N. }
  simpl in P. unfold bind at 1 in P.
  match type of P with match ?x with _ => _ end = _ => destruct x as [[x1 L1] | ] eqn:HD end;
    try discriminate.
  unfold bind at 1 in P. destruct (pass_each ml hl L1) as [[rest L2] | ] eqn:TL; try discriminate.
  inv P.
  assert (SAME: owner L1 h r -> (hands_over m = true -> oh <> Some h) ->
    released L' r
    \/ (owner L' h r /\ forall i m0, nth_error (m :: ml) i = Some m0 ->
          nth_error (oh :: hl) i = Some (Some h) -> hands_over m0 = false)
    \/ (exists i h', nth_error (m :: ml) i = Some PMove /\ nth_error (x1 :: rest) i = Some (Some h')
          /\ owner L' h' r)).
  { intros O1 N. destruct (IHml _ _ _ _ _ _ TL O1) as [D | [[O2 X] | (i & h' & X1 & X2 & X3)]]; auto.
    - right; left; split; auto. intros [ | i] m0 Y1 Y2; [ | eapply X; eauto].
      simpl in Y1, Y2. inv Y1. inv Y2. destruct (hands_over m0); auto. exfalso; apply N; auto.
    - right; right. exists (S i), h'; auto. }
  destruct m; simpl in HD.
- inv HD. apply SAME; auto. discriminate.
- unfold bind in HD. destruct (use oh L) as [[u L3] | ] eqn:U; inv HD.
  apply SAME; [eapply lasting_use; eauto | discriminate].
- inv HD. apply SAME; auto. discriminate.
- unfold bind in HD. destruct (use oh L) as [[u L3] | ] eqn:U; inv HD.
  apply SAME; [eapply lasting_use; eauto | discriminate].
- destruct oh as [h0 | ].
  + destruct (move_owner _ _ _ _ _ _ HD O) as [[N O1] | (-> & h' & -> & O1)].
    * apply SAME; auto. congruence.
    * destruct (IHml _ _ _ _ _ _ TL O1) as [D | [[O2 _] | (i & h2 & X1 & X2 & X3)]]; auto.
      { right; right. exists 0%nat, h'; auto. }
      { right; right. exists (S i), h2; auto. }
  + inv HD. apply SAME; auto. discriminate.
- unfold bind in HD. destruct (drop oh L) as [[u L3] | ] eqn:U; inv HD.
  assert (O1: owner L1 h r) by (eapply lasting_drop; eauto).
  destruct oh as [h0 | ]; [ | apply SAME; auto; discriminate].
  destruct (peq h0 h); [ | apply SAME; auto; congruence]. subst h0. left.
  eapply released_fades; [eapply fading_pass_each; eauto | ].
  simpl in U. unfold owner in O. rewrite O in U. destruct (emit _ _ _) eqn:E; inv U.
  unfold emit in E. destruct (ostep _ _) eqn:S; inv E. unfold released; simpl.
  step_inv S. simpl. apply PTree.gss.
Qed.

Lemma pass_owner: forall ml hl L hl' L' h r,
  pass ml hl L = Ok (hl', L') -> owner L h r ->
  released L' r
  \/ (owner L' h r /\ forall i m, nth_error ml i = Some m -> nth_error hl i = Some (Some h) ->
                                  hands_over m = false)
  \/ (exists i h', nth_error ml i = Some PMove /\ nth_error hl' i = Some (Some h') /\ owner L' h' r).
Proof.
  intros * P OW. destruct (pass_split _ _ _ _ _ P) as (L0 & L1 & U & P0 & O & PR).
  assert (OW0: owner L0 h r) by (eapply lasting_use_all; eauto).
  destruct (pass_owner_each _ _ _ _ _ _ _ P0 OW0) as [D | [[O1 X] | (i & h' & X1 & X2 & X3)]].
- left. eapply released_fades; [eapply fading_prune_all; eauto | auto].
- right; left; split; auto. eapply lasting_prune_all; eauto.
- right; right. exists i, h'. repeat split; auto. eapply lasting_prune_all; eauto.
Qed.

Lemma acquire_owner: forall L oh L', acquire L = Ok (oh, L') -> exists h, oh = Some h /\ owner L' h h.
Proof.
  unfold acquire, emit; intros L oh L' A. destruct (ostep _ _) eqn:S; inv A. exists (next L). split; auto.
  unfold owner; simpl. step_inv S; simpl; apply PTree.gss.
Qed.

(** ** Resources given to trusted functions for good *)

(** In the state [ms], a call gives [r] to a primitive whose signature does not say that it
  comes back: it moves in, and is not the result. *)

Inductive handed (sp: spec) : mstate -> resource -> Prop :=
  | handed_intro: forall f optid a al k e le m E fl al0 rs L sg hl0 hl L0 L1 i h r,
      callee sp e a = Some sg ->
      bind (use_places E (uses false a ++ flat_map (uses false) al)) (fun _ => fetch_all E al) L = Ok (hl0, L0) ->
      pass (sig_params sg) hl0 L0 = Ok (hl, L1) ->
      nth_error (sig_params sg) i = Some PMove -> sig_result sg <> RMoveOf i ->
      nth_error hl i = Some (Some h) -> owner L1 h r ->
      handed sp (State f (Scall optid a al) k e le m, mk_ghost (Followed E) fl al0 rs, L) r.

(** Like [observed], where [G] collects these resources. *)

Inductive observed_giving (pk: ident -> bool) (sp: spec) (p: program) :
    mstate -> seen -> (resource -> Prop) -> Prop :=
  | giving_start: forall s, initial_state p s ->
      observed_giving pk sp p (s, ghost_init, ledger_init) unseen (fun _ => False)
  | giving_step: forall ms B G t ms',
      observed_giving pk sp p ms B G -> mstep sp (globalenv p) ms t ms' ->
      observed_giving pk sp p ms' (learn pk sp ms B) (fun r => G r \/ handed sp ms r).

Lemma observed_gives: forall pk sp p ms B, observed pk sp p ms B ->
  exists G, observed_giving pk sp p ms B G.
Proof.
  induction 1. eexists; constructor; auto.
  destruct IHobserved as (G & O). eexists; econstructor; eauto.
Qed.

Lemma giving_observed: forall pk sp p ms B G, observed_giving pk sp p ms B G -> observed pk sp p ms B.
Proof. induction 1; econstructor; eauto. Qed.

(** What is assumed of trusted functions: one that returns a pointer that owns a resource
  returns the pointer of that resource, and not, say, [NULL]. For a new resource there is
  nothing to assume, since its pointer is whatever is returned. *)

Definition gives_back_in (sees: mstate -> seen -> Prop) : Prop :=
  forall v k m h E fl al rs L B b r,
    sees (Returnstate v k m, mk_ghost (Primitive (Some h)) (Followed E :: fl) al rs, L) B ->
    owner L h r -> B b = Some r -> exists o, v = Vptr b o.

(** The same for other resources [Old], each with its block. *)

Definition gives_back_old (sees: mstate -> seen -> Prop) (Old: block -> resource -> Prop) : Prop :=
  forall v k m h E fl al rs L B b r,
    sees (Returnstate v k m, mk_ghost (Primitive (Some h)) (Followed E :: fl) al rs, L) B ->
    owner L h r -> Old b r -> exists o, v = Vptr b o.

Lemma no_old: forall sees, gives_back_old sees (fun _ _ => False).
Proof. intros sees v k m h E fl al rs L B b r _ _ []. Qed.

Definition gives_back (pk: ident -> bool) (sp: spec) (p: program) : Prop := gives_back_in (observed pk sp p).

Lemma call_owner: forall E sg a al L y L' h r,
  call_effect E sg a al L = Ok (y, L') -> owner L h r ->
  released L' r
  \/ (owner L' h r /\ forall i m, nth_error (sig_params sg) i = Some m ->
        nth_error (map (handle_of E) al) i = Some (Some h) -> hands_over m = false)
  \/ (gains sg = true /\ sig_result sg <> ROwned /\ exists h', y = Some h' /\ owner L' h' r)
  \/ (exists hl0 hl L0 L1 i h', bind (use_places E (uses false a ++ flat_map (uses false) al)) (fun _ => fetch_all E al) L = Ok (hl0, L0)
        /\ pass (sig_params sg) hl0 L0 = Ok (hl, L1)
        /\ nth_error (sig_params sg) i = Some PMove /\ sig_result sg <> RMoveOf i
        /\ nth_error hl i = Some (Some h') /\ owner L1 h' r).
Proof.
  unfold call_effect, bind; intros * C O.
  destruct (use_places _ _ L) as [[[] L2] | ] eqn:U; try discriminate.
  destruct (fetch_all E al L2) as [[hl0 L0] | ] eqn:FT; try discriminate.
  destruct (pass _ _ L0) as [[hl L1] | ] eqn:P; try discriminate.
  assert (O0: owner L0 h r) by (eapply lasting_fetch_all; eauto; eapply lasting_use_all; eauto).
  pose proof (fetched_args _ _ _ _ _ FT) as AGR.
  destruct (pass_owner _ _ _ _ _ _ _ P O0) as [D | [[O1 X] | (i & h' & X1 & X2 & X3)]].
- left. eapply released_fades; [eapply fading_produce; eauto | auto].
- right; left; split; eauto. eapply lasting_produce; eauto.
- destruct (sig_result sg) eqn:R;
  try (right; right; right; exists hl0, hl, L0, L1, i, h'; repeat split; auto; congruence).
  destruct (Nat.eq_dec n i).
  + subst n. right; right; left. unfold gains. rewrite R. split; auto. split; [discriminate | ].
    simpl in C. inv C. exists h'; split; auto. eapply nth_error_nth in X2. eauto.
  + right; right; right; exists hl0, hl, L0, L1, i, h'; repeat split; auto; congruence.
Qed.

(** A result that owns something is announced as such. *)

Lemma result_owner: forall E sg a al L h L' r,
  call_effect E sg a al L = Ok (Some h, L') -> owner L' h r -> gains sg = true.
Proof.
  unfold call_effect, bind, gains; intros * C O.
  destruct (use_places _ _ L) as [[[] L2] | ]; try discriminate.
  destruct (fetch_all E al L2) as [[hl0 L0] | ]; try discriminate.
  destruct (pass _ _ L0) as [[hl L1] | ]; try discriminate.
  destruct (sig_result sg); auto; simpl in C. inv C.
  exfalso. unfold borrow, derive in C. destruct (nth n hl None) as [h0 | ]; [ | discriminate].
  destruct ((handles (own L1))!h0); [ | discriminate].
  destruct (emit _ _ _) eqn:EM; inv C. unfold emit in EM. destruct (ostep _ _) eqn:S; inv EM.
  unfold owner in O; simpl in O. step_inv S; simpl in O; rewrite PTree.gss in O; discriminate.
Qed.

(** What the call does after that: variables may get another handle, but not those that stand for an owner that stays. *)

Lemma whole_call: forall ps E sg a al L y E1 L', whole_effect ps E sg a al L = Ok ((y, E1), L') ->
  exists hl L1, call_effect E sg a al L = Ok (y, L1) /\ keep_given ps sg E al hl L1 = Ok (E1, L').
Proof.
  unfold whole_effect, call_effect, bind, ret; intros * H.
  destruct (use_places _ _ L) as [[? ?] | ]; try discriminate.
  destruct (fetch_all _ _ _) as [[hl ?] | ]; try discriminate.
  destruct (pass _ _ _) as [[? ?] | ]; try discriminate.
  destruct (produce _ _ _) as [[? L1] | ]; try discriminate.
  destruct (keep_given _ _ _ _ _ _) as [[? ?] | ] eqn:KG; inv H. eauto.
Qed.

Lemma lasting_rehome: forall pl oh ps E, lasting (rehome pl oh ps E).
Proof.
  induction ps; simpl; intros; [apply lasting_ret | ]. destruct (pl a); auto.
  apply lasting_bind; auto. apply lasting_borrow.
Qed.

Lemma lasting_keep_given: forall ps sg E al hl, lasting (keep_given ps sg E al hl).
Proof. intros. unfold keep_given. destruct (keeper sg); auto using lasting_ret, lasting_rehome. Qed.

Lemma keep_given_same: forall ps sg E al hl L E1 L' h, keep_given ps sg E al hl L = Ok (E1, L') ->
  (forall i m, nth_error (sig_params sg) i = Some m ->
        nth_error (map (handle_of E) al) i = Some (Some h) -> hands_over m = false) ->
  forall q, lookup E q = Some h -> lookup E1 q = Some h.
Proof.
  intros * KG NH q LK. destruct (keep_given_lookup _ _ _ _ _ _ _ _ q KG) as [Q | (_ & ST)]; [congruence | ].
  apply stands_in_true in ST. destruct ST as (h' & LK' & I). replace h' with h in I by congruence.
  apply dropped_args_in in I. destruct I as (j & X & Y). specialize (NH _ _ X Y). discriminate.
Qed.

(** ** Values of expressions *)

(** One of the bytes of a pointer at the offset [d] in the block [b] is part of a pointer to the block [c]. *)

Definition begins (d: Z) (m: mem) (b c: block) : Prop :=
  exists x ofs q n, d <= x < d + size_chunk Mptr /\ Mem.perm m b x Cur Readable
    /\ ZMap.get x (Mem.mem_contents m)!!b = Fragment (Vptr c ofs) q n.

(** A value that is not null. *)

Definition not_null (v: val) : Prop := v = Vundef \/ exists b o, v = Vptr b o.

Section VALUES.

Variables (ge: genv) (e: env) (le: temp_env) (m: mem).

Lemma exact_root: forall a id, exact a = Some id -> roots false a = PTemp id :: nil.
Proof.
  induction a; simpl; intros id X; try discriminate; [inv X; auto | ].
  destruct t; try discriminate; auto.
Qed.

Lemma exact_value: forall a v id b o, eval_expr ge e le m a v -> exact a = Some id ->
  le!id = Some (Vptr b o) -> v = Vptr b o.
Proof.
  induction a; simpl; intros v id b0 o0 EV X Y; try discriminate.
- inv X. inv EV; [congruence | ].
  match goal with Z: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Z end.
- destruct t; try discriminate. inv EV;
    [ | match goal with Z: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Z end].
  match goal with Z: eval_expr _ _ _ _ a _ |- _ => eapply IHa in Z; eauto; subst end.
  eapply cast_pointer; eauto.
Qed.

Lemma null_value: forall a v, eval_expr ge e le m a v -> is_null a = true -> a_null v.
Proof.
  induction a; simpl; intros v EV X; try discriminate;
  (inv EV; [ | match goal with Z: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Z end]).
- apply Int.same_if_eq in X. subst. left; auto.
- apply Int64.same_if_eq in X. subst. right; auto.
- assert (N: a_null v1) by (apply IHa; auto; destruct t; auto; discriminate). clear IHa.
  destruct N as [-> | ->]; destruct t as [ | [] [] ? | [] ? | | | | | | ]; try discriminate X;
  match goal with Z: sem_cast _ _ _ _ = _ |- _ => rename Z into SC end;
  unfold sem_cast, classify_cast in SC; change Archi.ptr64 with true in SC; destruct (typeof a) as [ | [] ? ? | [] ? | [] ? | | | | | ]; simpl in SC;
  try discriminate SC; inv SC; repeat match goal with x: signedness |- _ => destruct x end;
  solve [left; reflexivity | right; reflexivity].
Qed.

Lemma null_not_ptr: forall v b o, a_null v -> v <> Vptr b o.
Proof. intros * [-> | ->]; discriminate. Qed.

Lemma bool_of_bool: forall x ty b, bool_val (Val.of_bool x) ty m = Some b -> b = x.
Proof.
  unfold bool_val; intros x ty b H. destruct x, (classify_bool ty); try discriminate H;
  injection H; intros <-; reflexivity.
Qed.

(** Comparing a pointer to a block with something else than a pointer. *)

Lemma compare_null: forall c b o ty v2 ty2 v,
  is_pointer ty = true -> (forall b' o', v2 <> Vptr b' o') ->
  sem_cmp c (Vptr b o) ty v2 ty2 m = Some v \/ sem_cmp c v2 ty2 (Vptr b o) ty m = Some v ->
  exists x, v = Val.of_bool x /\ Val.cmp_different_blocks c = Some x.
Proof.
  assert (P: forall c b o v2 v, (forall b' o', v2 <> Vptr b' o') ->
    cmp_ptr m c (Vptr b o) v2 = Some v \/ cmp_ptr m c v2 (Vptr b o) = Some v ->
    exists x, v = Val.of_bool x /\ Val.cmp_different_blocks c = Some x).
  { unfold cmp_ptr; intros * N C. change Archi.ptr64 with true in C. cbv iota in C.
    destruct v2; try (exfalso; eapply N; reflexivity); simpl in C; try (destruct C; discriminate).
    destruct C as [C | C]; destruct (_ && _); try discriminate;
    destruct (Val.cmp_different_blocks c) eqn:X; inv C; exists b0; auto. }
  intros * PT N C. destruct ty; try discriminate PT.
  unfold sem_cmp, classify_cmp in C; simpl in C.
  destruct ty2 as [ | [] ? ? | | [] | | | | | ]; simpl in C;
  try (destruct v2; try (exfalso; eapply N; reflexivity));
  try (destruct C; discriminate);
  try (eapply P; [ | exact C]; intros; discriminate).
Qed.

Lemma null_side_absent: forall c a1 a2 v1 v2 v id b o,
  null_side a1 a2 = Some id -> le!id = Some (Vptr b o) ->
  eval_expr ge e le m a1 v1 -> eval_expr ge e le m a2 v2 ->
  sem_cmp c v1 (typeof a1) v2 (typeof a2) m = Some v
    \/ sem_cmp c v2 (typeof a2) v1 (typeof a1) m = Some v ->
  exists x, v = Val.of_bool x /\ Val.cmp_different_blocks c = Some x.
Proof.
  unfold null_side; intros * N LE E1 E2 C.
  destruct (is_pointer (typeof a1)) eqn:PT; [ | discriminate].
  destruct (is_null a2) eqn:NU; [ | discriminate]. simpl in N.
  rewrite (exact_value _ _ _ _ _ E1 N LE) in C.
  eapply compare_null; eauto. intros. eapply null_not_ptr, null_value; eauto.
Qed.

Lemma null_test_absent: forall c a1 a2 v1 v2 v id b o,
  null_test a1 a2 = Some id -> le!id = Some (Vptr b o) ->
  eval_expr ge e le m a1 v1 -> eval_expr ge e le m a2 v2 ->
  sem_cmp c v1 (typeof a1) v2 (typeof a2) m = Some v ->
  exists x, v = Val.of_bool x /\ Val.cmp_different_blocks c = Some x.
Proof.
  unfold null_test; intros. destruct (null_side a1 a2) eqn:N.
- inv H. eapply null_side_absent; eauto.
- eapply null_side_absent with (a1 := a2); eauto.
Qed.

Lemma null_test_answer: forall op t1 t2 a1 a2 v1 v2 v id b o,
  null_test a1 a2 = Some id -> eval_expr ge e le m a1 v1 -> eval_expr ge e le m a2 v2 ->
  any_answer op t1 t2 v1 v2 v -> le!id = Some (Vptr b o) ->
  (op = Oeq -> v = Vfalse) /\ (op = One -> v = Vtrue).
Proof.
  intros * N E1 E2 [_ [A _]] _.
  assert (Z: a_null v1 \/ a_null v2).
  { unfold null_test, null_side in N. destruct (is_null a2) eqn:N2; [right; eapply null_value; eauto | ].
    destruct (is_null a1) eqn:N1; [left; eapply null_value; eauto | ].
    rewrite !andb_false_r in N. discriminate. }
  split; intros ->; destruct A as [A | (_ & A1 & A2)]; auto; tauto.
Qed.

Lemma null_if_absent: forall a x id v b o,
  eval_expr ge e le m a v -> bool_val v (typeof a) m = Some x -> null_if x a = Some id ->
  le!id <> Some (Vptr b o).
Proof.
  assert (PLAIN: forall a x id v b o,
    eval_expr ge e le m a v -> bool_val v (typeof a) m = Some x ->
    (if x then None else exact a) = Some id -> le!id <> Some (Vptr b o)).
  { intros * EV BV N LE. destruct x; try discriminate.
    rewrite (exact_value _ _ _ _ _ EV N LE) in BV. unfold bool_val in BV.
    destruct (classify_bool _); try discriminate; simpl in BV; destruct (Mem.weak_valid_pointer _ _ _);
    discriminate. }
  induction a; intros x id v b0 o0 EV BV N; try (eapply PLAIN; eauto; fail).
- destruct u; try (eapply PLAIN; eauto; fail). simpl in N.
  inv EV; [ | match goal with Z: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Z end].
  match goal with Z: sem_unary_operation _ _ _ _ = _ |- _ => simpl in Z; unfold sem_notbool in Z;
    destruct (bool_val v1 (typeof a) m) eqn:BV1; inv Z end.
  apply bool_of_bool in BV. subst x. rewrite negb_involutive in N. eauto.
- destruct b; try (eapply PLAIN; eauto; fail); simpl in N; destruct x; try discriminate; intros LE;
  (inv EV; [ | match goal with Z: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Z end
             | match goal with A: any_answer _ _ _ _ _ _ |- _ =>
                 destruct (null_test_answer _ _ _ _ _ _ _ _ _ _ _ N ltac:(eassumption) ltac:(eassumption) A LE) as [A1 A2];
                 first [rewrite (A1 eq_refl) in BV; apply (bool_of_bool false) in BV
                       | rewrite (A2 eq_refl) in BV; apply (bool_of_bool true) in BV]; discriminate end]);
  match goal with Z: sem_binary_operation _ _ _ _ _ _ _ = _ |- _ => simpl in Z;
    destruct (null_test_absent _ _ _ _ _ _ _ _ _ N LE ltac:(eassumption) ltac:(eassumption) Z)
      as (y & -> & Y) end;
  apply bool_of_bool in BV; subst y; discriminate.
Qed.

End VALUES.

(** *** What the search needs to know about a step

  Apart from the control flow, that is only a few things about values, and only about those that are a pointer to a block: a copy of a temporary holds the same, a tested
  temporary is not null, and what is passed or returned is what the temporary holds. This is less than [loose_step] says. So it is also true of a run that is
  seen through other expressions: see [Inplace].

  With [strict], it is a step of [loose_step]. An [insight] needs that. *)

Definition copies (le: temp_env) (a: expr) (v: val) : Prop :=
  forall q b o, exact a = Some q -> le!q = Some (Vptr b o) -> v = Vptr b o.

Inductive takes (T: expr -> val -> Prop) : list expr -> list type -> list val -> Prop :=
  | takes_nil: forall al, takes T al nil nil
  | takes_cons: forall a al ty tys v vl, (is_pointer ty = true -> T a v) -> takes T al tys vl -> takes T (a :: al) (ty :: tys) (v :: vl).

Definition told_values (s s': state) : Prop :=
  match s, s' with
  | State _ (Sset id a) _ _ le _, State _ _ _ _ le' _ => exists v, le' = PTree.set id v le /\ copies le a v
  | State _ (Scall _ a al) _ _ le _, Callstate fd vl _ _ =>
      exists tys ty cc tl, classify_fun (typeof a) = fun_case_f tys ty cc /\ converted_to fd tys tl /\ takes (copies le) al tl vl
  | State f (Sreturn (Some a)) _ _ le _, Returnstate v _ _ => is_pointer (fn_return f) = true -> copies le a v
  | _, _ => True
  end.

(** The way that an [if] takes is one that the values allow. [known K m y c]: the place [y] of the call that returns to [K] is known to have a pointer to [c]. *)

Definition nowhere : cont -> mem -> slot -> block -> Prop := fun _ _ _ _ => False.

Definition told_way (strict: Prop) (known: cont -> mem -> slot -> block -> Prop) (ge: genv) (s s': state) : Prop :=
  match s, s' with
  | State _ (Sifthenelse a s1 s2) k e le m, State _ s0 _ _ _ _ =>
      exists x: bool, s0 = (if x then s1 else s2) /\ (forall id b o, null_if x a = Some id -> le!id <> Some (Vptr b o))
        /\ (strict -> exists v, eval_expr ge e le m a v /\ bool_val v (typeof a) m = Some x)
        /\ (forall y c, null_slot (slot_of (genv_cenv ge)) x a = Some y -> ~ known (call_cont k) m y c)
  | _, _ => True
  end.

Definition told (strict: Prop) (known: cont -> mem -> slot -> block -> Prop) (ge: genv) (s s': state) : Prop :=
  outline ge s s' /\ told_values s s' /\ told_way strict known ge s s' /\ (strict -> exists t, loose_step ge s t s').

Lemma eval_takes: forall ge e le m al tl vl, eval_exprlist ge e le m al tl vl -> takes (copies le) al tl vl.
Proof.
  induction 1; constructor; auto. intros PT q b o XA LE.
  match goal with X: eval_expr _ _ _ _ _ _ |- _ => rewrite (exact_value _ _ _ _ _ _ _ _ _ X XA LE) in * end.
  destruct ty; try discriminate PT. eapply cast_pointer; eauto.
Qed.

Theorem loose_told: forall strict ge s t s', loose_step ge s t s' -> told strict nowhere ge s s'.
Proof.
  intros strict ge s t s' ST. split; [eapply loose_outline; eauto | ]. split; [ | split; [ | eauto]]; inv_loose ST; simpl; auto;
    try (match goal with X: _ \/ _ |- _ => destruct X; subst; exact I end).
- eexists. split; [reflexivity | ]. intros q b o XA LE. eapply exact_value; eauto.
- do 4 eexists. split; [eassumption | ]. split; [eassumption | ]. eapply eval_takes; eauto.
- intros PT q b o XA LE.
  match goal with X: eval_expr _ _ _ _ _ _ |- _ => rewrite (exact_value _ _ _ _ _ _ _ _ _ X XA LE) in * end.
  destruct (fn_return f); try discriminate PT. eapply cast_pointer; eauto.
- eexists. split; [reflexivity | ]. split; [ | split; [eauto | intros ? ? _ []]]. intros id b1 o N. eapply null_if_absent; eauto.
Qed.

Section VARIABLES.

Variables (ge: genv) (e: env) (le: temp_env) (m: mem).

(** The same for the address of a variable, or of a byte in it. *)

Definition at_variable (c: block) (o: ptrofs) : Prop :=
  (exists y ty, e!y = Some (c, ty) /\ (o = Ptrofs.zero \/ Ptrofs.unsigned o < sizeof ge ty))
  \/ (exists y, e!y = None /\ Genv.find_symbol ge y = Some c /\ o = Ptrofs.zero).

(** [Vptr b o] is not the address of any variable, and has not the same number either. *)

Definition no_variable (b: block) (o: ptrofs) : Prop := forall c o', at_variable c o' ->
  b <> c /\ forall t1 t2, is_place t1 = true -> is_place t2 = true ->
    Loose.answer Oeq t1 t2 (Vptr b o) (Vptr c o') = false /\ Loose.answer Oeq t1 t2 (Vptr c o') (Vptr b o) = false.

Variable mine: ident -> bool.
Hypothesis LOC: forall x, mine x = true -> e!x <> None.
Notation address := (variable_address (genv_cenv ge) mine).

Lemma part_value: forall a c o bf, eval_lvalue ge e le m a c o bf -> part_of_local (genv_cenv ge) mine a = true -> at_variable c o.
Proof using LOC.
  unfold part_of_local; intros * LV F. destruct (path (genv_cenv ge) a) as [[[r d] ex] | ] eqn:PA; [ | discriminate F].
  destruct r as [ | | | | y t | | | | | | | | | ]; try discriminate F. apply andb_true_iff in F. destruct F as [LO SZ]. apply Z.ltb_lt in SZ.
  destruct (path_eval ge _ _ _ _ _ _ _ LV _ _ _ PA) as (-> & o1 & L1 & OE).
  assert (RO: root_ok (genv_cenv ge) (Evar y t) = true) by (destruct (path_root _ _ _ _ _ PA) as [[Y _] | [Y _]]; exact Y).
  destruct (root_whole ge _ _ _ _ _ _ RO ltac:(eauto) L1) as (-> & B1). specialize (OE B1). rewrite Ptrofs.unsigned_zero in OE.
  pose proof (path_range _ _ _ _ _ PA) as RG. cbn [typeof] in RG. apply LOC in LO.
  left. inv L1; [ | congruence]. exists y, t. split; [assumption | right; lia].
Qed.

Lemma variable_value: forall a v, eval_expr ge e le m a v -> address a = true ->
  exists c o, at_variable c o /\ v = Vptr c o.
Proof using LOC.
  assert (LV: forall y t c o bf, eval_lvalue ge e le m (Evar y t) c o bf -> at_variable c o).
  { intros * X. inv X; [left | right]; eauto 6. }
  induction a; intros v EV V; try discriminate.
- simpl in V. destruct t; try discriminate. inv EV.
  match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => apply LV in X; rename X into AT end.
  match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end; try discriminate; [eauto | match goal with X: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv X end].
- inv EV; [ | match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
  destruct a; try discriminate; cbn [variable_address] in V; eauto using part_value.
- simpl in V. destruct t; try discriminate.
  inv EV; [ | match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
  match goal with X: eval_expr _ _ _ _ a _ |- _ => destruct (IHa _ X V) as (c & o & A & ->) end.
  exists c, o. split; auto. eapply cast_pointer; eauto.
- cbn [variable_address] in V. destruct t; try discriminate. inv EV.
  match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => pose proof (part_value _ _ _ _ X V) as AT end.
  match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end; try discriminate; [eauto | match goal with X: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv X end].
Qed.

Lemma compare_apart: forall op b1 o1 t1 b2 o2 t2 v, b1 <> b2 -> is_place t1 = true -> is_place t2 = true ->
  sem_cmp op (Vptr b1 o1) t1 (Vptr b2 o2) t2 m = Some v ->
  exists x, v = Val.of_bool x /\ Val.cmp_different_blocks op = Some x.
Proof.
  intros * N P1 P2 C. assert (X: cmp_ptr m op (Vptr b1 o1) (Vptr b2 o2) = Some v).
  { destruct t1; try discriminate P1; destruct t2; try discriminate P2; exact C. }
  unfold cmp_ptr in X. change Archi.ptr64 with true in X. cbv iota in X. simpl in X.
  destruct (eq_block b1 b2); [contradiction | ]. destruct (_ && _); [ | discriminate].
  destruct (Val.cmp_different_blocks op) as [x | ]; inv X. exists x; auto.
Qed.

Section FIRST.

Variable A: Type.
Variable first: expr -> option A.
Variables (x: A) (b: block) (o: ptrofs).
Hypothesis FIRST: forall a v, eval_expr ge e le m a v -> first a = Some x -> v = Vptr b o.

Lemma variable_test_sides: forall a1 a2 v1 v2, variable_test address first a1 a2 = Some x ->
  eval_expr ge e le m a1 v1 -> eval_expr ge e le m a2 v2 ->
  is_place (typeof a1) = true /\ is_place (typeof a2) = true
  /\ exists c o', at_variable c o' /\ ((v1 = Vptr b o /\ v2 = Vptr c o') \/ (v1 = Vptr c o' /\ v2 = Vptr b o)).
Proof using FIRST LOC.
  assert (SIDE: forall a1 a2 v1 v2, variable_side address first a1 a2 = Some x ->
    eval_expr ge e le m a1 v1 -> eval_expr ge e le m a2 v2 ->
    is_place (typeof a1) = true /\ is_place (typeof a2) = true /\ v1 = Vptr b o /\ exists c o', at_variable c o' /\ v2 = Vptr c o').
  { unfold variable_side; intros * N E1 E2. destruct (is_pointer (typeof a1)) eqn:P1; [ | discriminate].
    destruct (is_place (typeof a2)) eqn:P2; [ | discriminate]. simpl in N. destruct (address a2) eqn:V; [ | discriminate].
    destruct (variable_value _ _ E2 V) as (c & o' & AV & ->). split; [destruct (typeof a1); auto; discriminate | ].
    split; auto. split; [eapply FIRST; eauto | eauto]. }
  unfold variable_test; intros * N E1 E2. destruct (variable_side address first a1 a2) eqn:X.
- inv N. destruct (SIDE _ _ _ _ X E1 E2) as (P1 & P2 & -> & c & o' & AV & ->). eauto 9.
- destruct (SIDE _ _ _ _ N E2 E1) as (P1 & P2 & -> & c & o' & AV & ->). eauto 9.
Qed.

Lemma variable_if_absent: forall a y v,
  eval_expr ge e le m a v -> bool_val v (typeof a) m = Some y -> variable_if address first y a = Some x -> ~ no_variable b o.
Proof using FIRST LOC.
  induction a; intros z v EV BV N AP; try discriminate.
- destruct u; try discriminate. simpl in N.
  inv EV; [ | match goal with Z: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Z end].
  match goal with Z: sem_unary_operation _ _ _ _ = _ |- _ => simpl in Z; unfold sem_notbool in Z;
    destruct (bool_val v1 (typeof a) m) eqn:BV1; inv Z end.
  apply bool_of_bool in BV. subst z. rewrite negb_involutive in N. eapply IHa; eauto.
- match goal with op: binary_operation |- _ => destruct op end; try discriminate; simpl in N; destruct z; try discriminate;
  (inv EV; [ | match goal with Z: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Z end | ]);
  match goal with E1: eval_expr _ _ _ _ a1 _, E2: eval_expr _ _ _ _ a2 _ |- _ =>
    destruct (variable_test_sides _ _ _ _ N E1 E2) as (P1 & P2 & c & o' & AV & V) end;
  destruct (AP _ _ AV) as [NB AN]; destruct (AN _ _ P1 P2) as [AN1 AN2];
  try (match goal with Z: sem_binary_operation _ _ _ _ _ _ _ = _ |- _ => simpl in Z;
         destruct V as [[-> ->] | [-> ->]]; apply compare_apart in Z; auto; destruct Z as (z & -> & Y); apply bool_of_bool in BV; subst z; discriminate end);
  match goal with X: any_answer _ _ _ _ _ _ |- _ => destruct X as [_ [_ X]]; simpl in X; unfold equal_answer, answer_to in X end;
  destruct V as [[-> ->] | [-> ->]]; rewrite ?AN1, ?AN2 in *; simpl in *; subst v;
  first [apply (bool_of_bool m false) in BV | apply (bool_of_bool m true) in BV]; discriminate.
Qed.

End FIRST.

(** The same for a pointer in a variable. *)

Section STARTS.

Lemma place_evaluated: forall x b ty, e!(fst x) = Some (b, ty) ->
  forall a loc ofs bf, eval_lvalue ge e le m a loc ofs bf -> place_in_variable (genv_cenv ge) a = Some x ->
  loc = b /\ bf = Full /\ Ptrofs.unsigned ofs = snd x /\ 0 <= snd x.
Proof using.
  unfold place_in_variable; intros * VAR * LV F. destruct (path (genv_cenv ge) a) as [[[r d] ex] | ] eqn:PA; [ | discriminate F].
  destruct r as [ | | | | y t | | | | | | | | | ]; try discriminate F. inv F. simpl in *.
  destruct (path_eval ge _ _ _ _ _ _ _ LV _ _ _ PA) as (-> & o1 & L1 & OE).
  assert (RO: root_ok (genv_cenv ge) (Evar y t) = true) by (destruct (path_root _ _ _ _ _ PA) as [[Y _] | [Y _]]; exact Y).
  destruct (root_whole ge _ _ _ _ _ _ RO ltac:(eauto) L1) as (-> & B1). specialize (OE B1). rewrite Ptrofs.unsigned_zero in OE.
  pose proof (path_range _ _ _ _ _ PA) as [RG _]. split; [inv L1; congruence | auto].
Qed.

Lemma place_valued: forall a v, place_in_variable (genv_cenv ge) a <> None -> eval_expr ge e le m a v ->
  exists loc ofs bf, eval_lvalue ge e le m a loc ofs bf /\ deref_loc (typeof a) m loc ofs bf v.
Proof using.
  unfold place_in_variable; intros * P EV. inv EV; try (exfalso; apply P; reflexivity); [do 3 eexists; split; eassumption | exfalso; apply P; simpl; destruct (root_ok _ _); reflexivity].
Qed.

Lemma slot_value: forall x b c o ty, e!(fst x) = Some (b, ty) -> Mem.load Mptr m b (snd x) = Some (Vptr c o) ->
  forall a v, eval_expr ge e le m a v -> slot_of (genv_cenv ge) a = Some x -> v = Vptr c o.
Proof using.
  intros * VAR BE.
  assert (PLAIN: forall a v, eval_expr ge e le m a v ->
    (if is_pointer (typeof a) then place_in_variable (genv_cenv ge) a else None) = Some x -> v = Vptr c o).
  { intros a v EV F. destruct (is_pointer (typeof a)) eqn:PT; [ | discriminate F].
    destruct (place_valued a v ltac:(rewrite F; discriminate) EV) as (loc & ofs & bf & LV & DL).
    destruct (place_evaluated _ _ _ VAR _ _ _ _ LV F) as (-> & -> & OF & _).
    destruct (typeof a); try discriminate PT. inv DL; try discriminate.
    match goal with Z: access_mode _ = _ |- _ => inv Z end.
    match goal with Z: Mem.loadv _ _ _ = _ |- _ => apply loadv_load in Z; rewrite OF in Z; congruence end. }
  induction a; intros v EV F; try (eapply PLAIN; [exact EV | exact F]).
  destruct t; try (eapply PLAIN; [exact EV | exact F]).
  simpl in F. inv EV; [ | match goal with Z: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Z end].
  match goal with Z: eval_expr _ _ _ _ a _ |- _ => pose proof (IHa _ Z F) as -> end.
  eapply cast_pointer; eauto.
Qed.

Lemma compare_not_null: forall k v1 t1 v2 t2 v, is_pointer t1 = true -> not_null v1 -> a_null v2 ->
  sem_cmp k v1 t1 v2 t2 m = Some v \/ sem_cmp k v2 t2 v1 t1 m = Some v ->
  exists y, v = Val.of_bool y /\ Val.cmp_different_blocks k = Some y.
Proof using.
  intros * PT [-> | (b1 & o1 & ->)] N C; [ | eapply compare_null; eauto; intros; apply null_not_ptr; auto].
  exfalso. destruct t1; try discriminate PT. unfold sem_cmp, classify_cmp in C; simpl in C.
  destruct N as [-> | ->]; destruct t2 as [ | [] [] ? | | [] | | | | | ]; simpl in C; destruct C as [C | C];
  try discriminate C; unfold cmp_ptr in C; change Archi.ptr64 with true in C; simpl in C; discriminate C.
Qed.

Variable x: slot.
Variable first: expr -> option slot.
Hypothesis FIRST: forall a v, eval_expr ge e le m a v -> first a = Some x -> not_null v.

Lemma slot_test_sides: forall a1 a2 v1 v2, slot_test first a1 a2 = Some x ->
  eval_expr ge e le m a1 v1 -> eval_expr ge e le m a2 v2 ->
  (is_pointer (typeof a1) = true /\ not_null v1 /\ a_null v2) \/ (is_pointer (typeof a2) = true /\ not_null v2 /\ a_null v1).
Proof using FIRST.
  unfold slot_test; intros * S E1 E2.
  destruct (if is_pointer (typeof a1) && is_null a2 then first a1 else None) as [y | ] eqn:S1.
- inv S. left. destruct (is_pointer (typeof a1)); [ | discriminate]. destruct (is_null a2) eqn:N; [ | discriminate].
  split; auto. split; [eapply FIRST; eauto | eapply null_value; eauto].
- right. destruct (is_pointer (typeof a2)); [ | discriminate]. destruct (is_null a1) eqn:N; [ | discriminate].
  split; auto. split; [eapply FIRST; eauto | eapply null_value; eauto].
Qed.

Lemma null_slot_absent: forall a y v, eval_expr ge e le m a v -> bool_val v (typeof a) m = Some y ->
  null_slot first y a = Some x -> False.
Proof using FIRST.
  assert (PLAIN: forall a y v, eval_expr ge e le m a v -> bool_val v (typeof a) m = Some y ->
    (if y then None else first a) = Some x -> False).
  { intros * EV BV N. destruct y; try discriminate.
    destruct (FIRST _ _ EV N) as [-> | (b1 & o1 & ->)]; unfold bool_val in BV;
    destruct (classify_bool _); try discriminate; simpl in BV; destruct (Mem.weak_valid_pointer _ _ _); discriminate. }
  induction a; intros y v EV BV N; try (eapply PLAIN; eauto; fail).
- destruct u; try (eapply PLAIN; eauto; fail). simpl in N.
  inv EV; [ | match goal with Z: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Z end].
  match goal with Z: sem_unary_operation _ _ _ _ = _ |- _ => simpl in Z; unfold sem_notbool in Z;
    destruct (bool_val v1 (typeof a) m) eqn:BV1; inv Z end.
  apply bool_of_bool in BV. subst y. rewrite negb_involutive in N. eauto.
- match goal with op: binary_operation |- _ => destruct op end; try (eapply PLAIN; eauto; fail); simpl in N; destruct y; try discriminate;
  (inv EV; [ | match goal with Z: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Z end | ]);
  match goal with E1: eval_expr _ _ _ _ a1 _, E2: eval_expr _ _ _ _ a2 _ |- _ =>
    destruct (slot_test_sides _ _ _ _ N E1 E2) as [(P & N1 & N2) | (P & N1 & N2)] end;
  try (match goal with Z: sem_binary_operation _ _ _ _ _ _ _ = _ |- _ => simpl in Z;
         first [destruct (compare_not_null _ _ _ _ _ _ P N1 N2 (or_introl Z)) as (z & -> & Y)
               | destruct (compare_not_null _ _ _ _ _ _ P N1 N2 (or_intror Z)) as (z & -> & Y)] end;
       apply bool_of_bool in BV; subst z; discriminate);
  match goal with A: any_answer _ _ _ _ _ _ |- _ => destruct A as [_ [[A | (_ & A1 & A2)] _]]; [ | tauto] end;
  subst v; first [apply (bool_of_bool m false) in BV | apply (bool_of_bool m true) in BV]; discriminate.
Qed.

End STARTS.

End VARIABLES.

(** ** Debts and the real state *)

Section RETURNED.

(** The pointers that primitives have returned, see [returned_by]. *)

Variable C: block -> ptrofs -> Prop.

(** The variable [q] has the handle [h], and is a pointer to the block [b] as a primitive has returned it if it is a temporary. *)

Definition held_by (E: penv) (le: temp_env) (h: handle) (b: block) (q: place) : Prop :=
  lookup E q = Some h
  /\ match q with PTemp id => exists o, le!id = Some (Vptr b o) /\ C b o | PVar _ => True end.

(** [S x b]: the place [x] has a pointer to [b]. *)

Definition meets (S: slot -> block -> Prop) (E: penv) (le: temp_env) (D: debts) (h: handle) (b: block) : Prop :=
  exists d, In d D /\ (forall q, In q (names d) -> held_by E le h b q) /\ (forall x, In x (slots d) -> S x b)
    /\ (forall q, In q (hands d) -> lookup E q = Some h).

Definition unsure : slot -> block -> Prop := fun _ _ => False.

Lemma among_in: forall q l, among q l = true <-> In q l.
Proof. unfold among; intros. destruct (in_dec place_eq q l); simpl; split; auto; discriminate. Qed.

Lemma mem_slot_in: forall x l, mem_slot x l = true <-> In x l.
Proof. unfold mem_slot; intros. destruct (in_dec slot_eq x l); simpl; split; auto; discriminate. Qed.

Lemma meets_slots: forall (S S': slot -> block -> Prop) f E le D h b,
  (forall l, (forall x, In x l -> S x b) -> forall x, In x (f l) -> S' x b) ->
  meets S E le D h b -> meets S' E le (map_slots f D) h b.
Proof.
  intros * F (d & I & X & Y & Z). exists (mk_debt (names d) (hands d) (f (slots d)) (since d)); split; [ | simpl; eauto].
  unfold map_slots. apply (in_map (fun d => mk_debt (names d) (hands d) (f (slots d)) (since d))); auto.
Qed.

Lemma meets_arrived: forall (S: slot -> block -> Prop) E le D h b w hid loc a1 a2,
  (forall i x t o, w = Some i -> slot_of (layout i) a1 = Some x -> exact a2 = Some t -> hid (fst x) = true -> loc (fst x) = true ->
     le!t = Some (Vptr b o) -> C b o -> S x b) ->
  meets S E le D h b -> meets S E le (arrived w hid loc a1 a2 D) h b.
Proof.
  intros * F M. unfold arrived. destruct w as [i | ]; auto.
  destruct (slot_of _ _) as [x | ] eqn:FO; auto. destruct (exact a2) as [t | ] eqn:EX; auto.
  destruct (_ && _) eqn:HL; auto. apply andb_true_iff in HL. destruct HL as [HI LO].
  destruct M as (d & I & X & Y & Z).
  exists (if among (PTemp t) (names d) then mk_debt (names d) (hands d) (x :: slots d) (since d) else d).
  split; [apply (in_map (fun d => if among (PTemp t) (names d) then mk_debt (names d) (hands d) (x :: slots d) (since d) else d)); auto | ].
  destruct (among (PTemp t) (names d)) eqn:A; [ | auto]. simpl. split; auto. split; auto. intros y [<- | J]; auto.
  apply among_in, X in A. destruct A as [_ (o & LE & CO)]. eapply F; eauto.
Qed.

Lemma meets_same: forall (S S': slot -> block -> Prop) E le D h b, (forall x, S x b -> S' x b) ->
  meets S E le D h b -> meets S' E le D h b.
Proof. intros * F (d & I & X & Y & Z). exists d; auto 6. Qed.

Lemma meets_map: forall S f E le E' le' D h b,
  (forall l, (forall q, In q l -> held_by E le h b q) ->
             (forall q, In q (f l) -> held_by E' le' h b q)) ->
  (forall l, (forall q, In q l -> lookup E q = Some h) -> (forall q, In q (f l) -> lookup E' q = Some h)) ->
  meets S E le D h b -> meets S E' le' (map_names f D) h b.
Proof.
  intros * F F' (d & I & X & Y & Z). exists (mk_debt (f (names d)) (f (hands d)) (slots d) (since d)); split; [ | simpl; eauto].
  unfold map_names. apply (in_map (fun d => mk_debt (f (names d)) (f (hands d)) (slots d) (since d))); auto.
Qed.

Lemma meets_env: forall S E E' le D h b, (forall q, lookup E q = Some h -> lookup E' q = Some h) ->
  meets S E le D h b -> meets S E' le D h b.
Proof. intros * Q (d & I & X & Y & Z). exists d; split; auto. split; auto. intros q J. destruct (X _ J). split; auto. Qed.

Lemma meets_settle: forall S E le D h b q,
  meets S E le D h b -> ~ held_by E le h b q -> meets S E le (settle q D) h b.
Proof.
  intros * (d & I & X & Y) N. exists d; split; auto. unfold settle. apply filter_In; split; auto.
  destruct (among q (names d)) eqn:A; auto. exfalso; apply N, X, among_in; auto.
Qed.

Lemma stands_in: forall S E le D h b q d, In d D -> (forall q, In q (names d) -> held_by E le h b q) /\ (forall x, In x (slots d) -> S x b)
    /\ (forall q, In q (hands d) -> lookup E q = Some h) -> stands q d = true -> lookup E q = Some h.
Proof.
  intros * I (X & Y & Z) A. unfold stands in A. apply orb_true_iff in A. destruct A as [A | A]; apply among_in in A; auto. apply X; auto.
Qed.

Lemma meets_paid: forall S E le D h b q,
  meets S E le D h b -> lookup E q <> Some h -> meets S E le (paid q D) h b.
Proof.
  intros * (d & I & X) N. exists d; split; auto. unfold paid. apply filter_In; split; auto.
  destruct (stands q d) eqn:A; auto. exfalso. apply N. eapply stands_in; eauto.
Qed.

Lemma root_handle: forall E a q h, root a = Some q -> lookup E q = Some h -> handle_of E a = Some h.
Proof.
  unfold root, handle_of; intros * R LK. destruct (roots false a); inv R. simpl. rewrite LK; auto.
Qed.

Lemma exact_handle: forall E a id h, exact a = Some id -> lookup E (PTemp id) = Some h ->
  handle_of E a = Some h.
Proof.
  intros * X LK. apply exact_root in X. eapply root_handle; eauto. unfold root. rewrite X; auto.
Qed.

Lemma meets_given: forall ge e m S E le D h b a x w ce loc, (forall x, loc x = true -> e!x <> None) ->
  (forall id b o, null_if x a = Some id -> le!id <> Some (Vptr b o)) ->
  (forall i, w = Some i -> (exists v, eval_expr ge e le m a v /\ bool_val v (typeof a) m = Some x) /\ layout i = genv_cenv ge /\ (forall y, S y b -> exists b1 ty o, e!(fst y) = Some (b1, ty) /\ Mem.load Mptr m b1 (snd y) = Some (Vptr b o) /\ C b o)
     /\ forall o, C b o -> no_variable ge e b o) ->
  (w = None -> forall y, null_slot (slot_of ce) x a = Some y -> ~ S y b) ->
  meets S E le D h b -> meets S E le (given ce w loc x a D) h b.
Proof.
  unfold given; intros * LOC NN W KN M.
  assert (M': meets S E le (match null_if x a with Some id => settle (PTemp id) D | None => D end) h b).
  { destruct (null_if x a) eqn:N; auto.
    apply meets_settle; auto. intros [_ (o & LE & _)]. eapply NN; eauto. }
  destruct w as [i | ]; cbv iota.
  2: { cbv zeta. destruct (null_slot _ x a) as [y | ] eqn:N; auto. destruct M' as (d & I & X & Y). exists d; split; auto.
       apply filter_In; split; auto. destruct (mem_slot y (slots d)) eqn:MI; auto. exfalso.
       apply mem_slot_in, Y in MI. eapply KN; eauto. }
  clear KN.   destruct (W _ eq_refl) as ((v & EV & BV) & LA & ST & AP). rewrite LA.
  assert (M2: meets S E le (let D := match null_if x a with Some id => settle (PTemp id) D | None => D end in
     match variable_if (variable_address (genv_cenv ge) loc) exact x a with Some id => settle (PTemp id) D | None => D end) h b).
  { cbv zeta. destruct (variable_if _ exact x a) eqn:N; auto.
    apply meets_settle; auto. intros [_ (o & LE & CO)]. eapply (variable_if_absent ge e le m loc LOC _ exact _ b o); eauto. intros; eapply exact_value; eauto. }
  clear M'. cbv zeta in M2. rename M2 into M'.
  assert (M3: meets S E le (let D := match null_if x a with Some id => settle (PTemp id) D | None => D end in
     let D := match variable_if (variable_address (genv_cenv ge) loc) exact x a with Some id => settle (PTemp id) D | None => D end in
     match variable_if (variable_address (genv_cenv ge) loc) (slot_of (genv_cenv ge)) x a with Some y => filter (fun d => negb (mem_slot y (slots d))) D | None => D end) h b).
  { cbv zeta. destruct (variable_if _ (slot_of _) x a) as [y | ] eqn:N; auto. destruct M' as (d & I & X & Y). exists d; split; auto.
    apply filter_In; split; auto. destruct (mem_slot y (slots d)) eqn:MI; auto. exfalso.
    apply mem_slot_in, Y, ST in MI. destruct MI as (b1 & ty & o9 & VA & BE & CO).
    eapply (variable_if_absent ge e le m loc LOC _ (slot_of (genv_cenv ge)) y b o9); eauto. intros; eapply slot_value; eauto. }
  clear M'. cbv zeta in M3. rename M3 into M'.
  destruct (null_slot _ x a) as [y | ] eqn:N; auto. destruct M' as (d & I & X & Y). exists d; split; auto.
  apply filter_In; split; auto. destruct (mem_slot y (slots d)) eqn:MI; auto. exfalso.
  apply mem_slot_in, Y, ST in MI. destruct MI as (b1 & ty & o9 & VA & BE & _). eapply (null_slot_absent ge e le m y (slot_of (genv_cenv ge))); eauto. intros; right; exists b, o9; eapply slot_value; eauto.
Qed.

Lemma held_set: forall E le id oh v h b q, q <> PTemp id -> held_by E le h b q ->
  held_by (set_temp id oh E) (PTree.set id v le) h b q.
Proof.
  intros * N [X Y]. destruct q as [i | i]; split; simpl in *; auto.
- destruct oh; simpl; rewrite ?PTree.gso, ?PTree.gro; auto; congruence.
- rewrite PTree.gso; auto; congruence.
Qed.

Lemma held_new: forall E le id v h b o, v = Vptr b o -> C b o ->
  held_by (set_temp id (Some h) E) (PTree.set id v le) h b (PTemp id).
Proof. intros * -> CO. split; simpl; rewrite PTree.gss; eauto. Qed.

(** What is known about the value [v] of [a]: it is what a temporary holds, or what is in a place of a variable. *)

Definition shown (w: option insight) (S: slot -> block -> Prop) (le: temp_env) (a: expr) (v: val) : Prop :=
  copies le a v /\ (forall i x b, w = Some i -> slot_of (layout i) a = Some x -> S x b -> exists o, v = Vptr b o /\ C b o).

Lemma slot_root: forall ce a x, slot_of ce a = Some x -> root a = Some (PVar (fst x)).
Proof using.
  intros ce.
  assert (BASE: forall a y t d ex, path ce a = Some (Evar y t, d, ex) -> var_base a = Some (PVar y)).
  { induction a; intros y0 ty0 d0 ex0 P; try discriminate P; simpl in P |- *.
    - destruct (root_ok _ _); inv P. reflexivity.
    - destruct (root_ok _ _); discriminate P.
    - destruct (path ce a) as [[[r1 d1] ex1] | ] eqn:PA; [ | discriminate P]. assert (r1 = Evar y0 ty0).
      { destruct (typeof a); try discriminate P; destruct (ce!_); try discriminate P; [ | destruct (union_field_offset _ _ _) as [[d' [ | ]] | ]; try discriminate P; destruct (_ && _); inv P; auto].
        destruct (field_offset _ _ _) as [[d' [ | ]] | ]; try discriminate P. destruct (field_type _ _); try discriminate P. destruct (_ && _); inv P; auto. }
      subst r1. eapply IHa; reflexivity. }
  assert (PLAIN: forall a x, (if is_pointer (typeof a) then place_in_variable ce a else None) = Some x -> root a = Some (PVar (fst x))).
  { intros a x F. destruct (is_pointer (typeof a)) eqn:PT; [ | discriminate F]. unfold place_in_variable in F.
    destruct (path ce a) as [[[r d] ex] | ] eqn:PA; [ | discriminate F]. destruct r; try discriminate F. inv F.
    pose proof (BASE _ _ _ _ _ PA) as VB. destruct a; try discriminate VB; [inv VB; reflexivity | ].
    simpl in VB, PT. unfold root. simpl. rewrite VB. destruct t0; try discriminate PT. reflexivity. }
  induction a; intros x F; try (apply PLAIN; exact F). destruct t; try (apply PLAIN; exact F). simpl in F. apply IHa in F. exact F.
Qed.

Lemma carried_value: forall w S E le h b a v d, shown w S le a v -> carries w a d = true ->
  (forall q, In q (names d) -> held_by E le h b q) -> (forall x, In x (slots d) -> S x b) ->
  handle_of E a = Some h /\ exists o, v = Vptr b o /\ C b o.
Proof using.
  unfold carries; intros * [CP FI] CA X Y. destruct (exact a) as [q | ] eqn:XA.
- apply among_in, X in CA. destruct CA as [A1 (o & A2 & A3)]. split; [eapply exact_handle; eauto | ]. exists o. split; auto. eapply CP; eauto.
- destruct w as [i | ]; [ | discriminate CA]. destruct (slot_of _ _) as [x | ] eqn:FO; [ | discriminate CA].
  apply andb_true_iff in CA. destruct CA as [M A]. apply mem_slot_in, Y in M. apply among_in, X in A. destruct A as [A _].
  split; [eapply root_handle; [eapply slot_root; exact FO | exact A] | eauto].
Qed.

Lemma meets_set: forall w S E le D h b id a v oh,
  shown w S le a v -> (forall h', handle_of E a = Some h' -> oh = Some h') -> meets S E le D h b ->
  meets S (set_temp id oh E) (PTree.set id v le) (set_debts w id a D) h b.
Proof.
  intros * SH KP (d & I & X & Y & Z0). unfold set_debts.
  eexists. split; [apply in_map; exact I | ]. cbv beta zeta.
  assert (OTHER: forall q, In q (remove place_eq (PTemp id) (hands d)) -> lookup (set_temp id oh E) q = Some h).
  { intros q Z. apply in_remove in Z. destruct Z as [Z N]. apply Z0 in Z. destruct q as [i | i]; simpl in *; auto.
    destruct oh; simpl; rewrite ?PTree.gso, ?PTree.gro; auto; congruence. }
  assert (OLD: forall q, In q (remove place_eq (PTemp id) (names d)) ->
    held_by (set_temp id oh E) (PTree.set id v le) h b q).
  { intros q Z. apply in_remove in Z. destruct Z as [Z N]. apply held_set; auto. }
  destruct (carries w a d) eqn:CA; simpl.
  2: { split; [exact OLD | split; [exact Y | ]]. destruct (root a) as [q0 | ] eqn:R; [ | exact OTHER].
       destruct (stands q0 d) eqn:ST; [ | exact OTHER]. intros q [<- | J]; auto.
       eapply stands_in in ST; [ | exact I | split; [exact X | split; [exact Y | exact Z0]]].
       rewrite (KP _ (root_handle _ _ _ _ R ST)). simpl. apply PTree.gss. }
  split; [ | split; [exact Y | exact OTHER]]. intros q [<- | J]; auto.
  destruct (carried_value _ _ _ _ _ _ _ _ _ SH CA X Y) as (HO & o & -> & CO).
  rewrite (KP _ HO). eapply held_new; eauto.
Qed.

Lemma held_var: forall E le id oh h b q, q <> PVar id -> held_by E le h b q ->
  held_by (set_var id oh E) le h b q.
Proof.
  intros * N [X Y]. destruct q as [i | i]; split; simpl in *; auto.
  destruct oh; simpl; rewrite ?PTree.gso, ?PTree.gro; auto; congruence.
Qed.

Lemma held_in_handle: forall E le h b a l, held_in (root a) l = true ->
  (forall q, In q l -> held_by E le h b q) -> handle_of E a = Some h.
Proof.
  unfold held_in; intros * A X. destruct (root a) as [q | ] eqn:R; [ | discriminate].
  apply among_in, X in A. eapply root_handle; eauto. apply A.
Qed.

Lemma held_var_new: forall E le id h b, held_by (set_var id (Some h) E) le h b (PVar id).
Proof. split; simpl; auto. apply PTree.gss. Qed.

Lemma local_some: forall e id, is_local e id = true <-> e!id <> None.
Proof. unfold is_local; intros. destruct (e!id); split; auto; congruence. Qed.

Lemma stored_in_handle: forall E le h b a1 a2 l, held_in (stored_root a1 a2) l = true ->
  (forall q, In q l -> held_by E le h b q) -> stored_handle E a1 a2 = Some h.
Proof.
  unfold stored_root, stored_handle; intros * HI X.
  destruct (by_address a1 a2); [discriminate | eapply held_in_handle; eauto].
Qed.

Lemma meets_assign: forall ce S E e le D h b a1 a2,
  (forall h', stored_handle E a1 a2 = Some h' -> exists id, var_base a1 = Some (PVar id)
     /\ (overwrites ce a1 = true \/ lookup E (PVar id) = None \/ lookup E (PVar id) = Some h')) ->
  meets S E le D h b ->
  meets S (assign_place ce E e a1 a2) le (assign_debts ce e a1 a2 D) h b.
Proof.
  intros * ST M. unfold assign_place, assign_debts.
  destruct (var_base a1) as [[ | id] | ] eqn:VB; auto. unfold is_local. destruct (e!id); auto.
  eapply meets_map; eauto.
  2: { intros l X q I.
       assert (OLD: forall oh, In q (remove place_eq (PVar id) l) -> lookup (set_var id oh E) q = Some h).
       { intros oh J. apply in_remove in J. destruct J as [J N]. apply X in J. destruct q as [i | i]; simpl in *; auto.
         destruct oh; simpl; rewrite ?PTree.gso, ?PTree.gro; auto; congruence. }
       destruct (held_in (stored_root a1 a2) l) eqn:HI.
       - unfold held_in, stored_root in HI. unfold stored_handle in *. destruct (by_address a1 a2); [discriminate HI | ].
         destruct (root a2) as [q0 | ] eqn:R; [ | discriminate HI]. apply among_in, X in HI.
         rewrite (root_handle _ _ _ _ R HI).
         destruct (overwrites ce a1); (destruct I as [<- | I]; [simpl; apply PTree.gss | auto]).
       - destruct (overwrites ce a1) eqn:OV; auto.
         specialize (X _ I). destruct (stored_handle E a1 a2) as [h' | ] eqn:HO; auto.
         destruct (place_eq q (PVar id)); [ | apply OLD, in_in_remove; auto]. subst q.
         destruct (ST _ eq_refl) as (id' & VB' & Y). inv VB'.
         replace h' with h by (destruct Y as [Y | [Y | Y]]; congruence). simpl. apply PTree.gss. }
  intros l X q I.
  assert (OLD: forall oh, In q (remove place_eq (PVar id) l) -> held_by (set_var id oh E) le h b q).
  { intros oh J. apply in_remove in J. destruct J. apply held_var; auto. }
  destruct (held_in (stored_root a1 a2) l) eqn:HI.
- rewrite (stored_in_handle _ _ _ _ _ _ _ HI X).
  destruct (overwrites ce a1); (destruct I as [<- | I]; [apply held_var_new | auto]).
- destruct (overwrites ce a1) eqn:OV; auto.
  specialize (X _ I). destruct (stored_handle E a1 a2) as [h' | ] eqn:HO; auto.
  destruct (place_eq q (PVar id)); [ | apply held_var; auto]. subst q.
  destruct (ST _ eq_refl) as (id' & VB' & Y). inv VB'. destruct X as [X _].
  replace h' with h by (destruct Y as [Y | [Y | Y]]; congruence). apply held_var_new.
Qed.

(** The debts that are left when a primitive is called. *)

Lemma meets_pay: forall S E le h b al ml D,
  (forall i m, nth_error ml i = Some m -> nth_error (map (handle_of E) al) i = Some (Some h) ->
               hands_over m = false) ->
  meets S E le D h b -> meets S E le (pay ml al D) h b.
Proof.
  induction al; destruct ml as [ | m ml]; simpl; intros D X M; auto.
  assert (M': meets S E le (pay ml al D) h b).
  { apply IHal; auto. intros i. apply (X (Datatypes.S i)). }
  destruct (hands_over m) eqn:HM; auto. destruct (root a) eqn:R; auto.
  apply meets_paid; auto. intros LK.
  rewrite (X 0%nat m) in HM; auto. discriminate. simpl. rewrite (root_handle _ _ _ _ R LK). auto.
Qed.

(** When a function with a claim is called, a debt that is gone is one of its arguments. *)

Definition passed (ml: list pmode) (hl: list (option handle)) (vl: list val)
                  (h: handle) (b: block) : Prop :=
  exists i m o, nth_error ml i = Some m /\ hands_over m = true
    /\ nth_error hl i = Some (Some h) /\ nth_error vl i = Some (Vptr b o) /\ C b o.

Lemma passed_more: forall ml hl hl' vl h b,
  (forall i h, nth_error hl i = Some (Some h) -> nth_error hl' i = Some (Some h)) -> passed ml hl vl h b -> passed ml hl' vl h b.
Proof. intros * X (i & m & o & X1 & X2 & X3 & X4). exists i, m, o. auto. Qed.

Lemma meets_pay_exact: forall w S E le h b al tys vl,
  takes (shown w S le) al tys vl -> forall ml D,
  meets S E le D h b ->
  meets S E le (pay_exact w ml al tys D) h b \/ passed ml (map (handle_of E) al) vl h b.
Proof.
  induction 1; intros ml D M; destruct ml as [ | md ml]; simpl; auto; [destruct al; auto | ].
  destruct (IHtakes ml D M) as [M' | (i & m1 & o & X)];
    [ | right; exists (Datatypes.S i), m1, o; exact X].
  destruct (hands_over md && is_pointer ty) eqn:HM; auto.
  apply andb_true_iff in HM. destruct HM as [HM PT].
  destruct M' as (d & I & X & Y & Z). destruct (carries w a d) eqn:A.
- right. destruct (carried_value _ _ _ _ _ _ _ _ _ (H PT) A X Y) as (HO & o & -> & CO).
  exists 0%nat, md, o. simpl. rewrite HO. repeat split; auto.
- left. exists d; split; auto. apply filter_In. rewrite A; auto.
Qed.

(** The result of a call. *)

Definition received (optid: option ident) (own: bool) (s: statement) (D: debts) : debts :=
  match optid with
  | None => D
  | Some id => let D' := without (PTemp id) D in if own then owes_by (PTemp id) (From s) :: D' else D'
  end.

Lemma held_after_fine: forall s D K, held_after s D K = Fine -> K D = Fine.
Proof. unfold held_after; intros. destruct (find _ _); auto; discriminate. Qed.

Lemma receive_fine: forall optid own s D K, receive optid own s D K = Fine ->
  K (received optid own s D) = Fine /\ (own = true -> optid <> None).
Proof.
  unfold receive, received; intros. destruct optid.
- split; [ | congruence]. apply held_after_fine in H. auto.
- destruct own; [discriminate | ]. split; auto; discriminate.
Qed.

Lemma meets_received: forall S E le D h b optid own s oh v,
  meets S E le D h b ->
  meets S (set_opt optid oh E) (set_opttemp optid v le) (received optid own s D) h b.
Proof.
  intros * M. destruct optid as [id | ]; simpl; auto.
  assert (M': meets S (set_temp id oh E) (PTree.set id v le) (without (PTemp id) D) h b).
  { eapply meets_map; eauto; intros l X q I; apply in_remove in I; destruct I; [apply held_set; auto | ].
    apply X in H. destruct q as [i | i]; simpl in *; auto. destruct oh; simpl; rewrite ?PTree.gso, ?PTree.gro; auto; congruence. }
  destruct own; auto. destruct M' as (d & I & X & Y). exists d; simpl; auto.
Qed.

Lemma meets_result: forall S E le D h b optid s o,
  optid <> None -> C b o ->
  meets S (set_opt optid (Some h) E) (set_opttemp optid (Vptr b o) le) (received optid true s D) h b.
Proof.
  intros * N CO. destruct optid as [id | ]; [ | congruence]. simpl.
  exists (owes_by (PTemp id) (From s)); split; [left; auto | split; [ | split; intros ? []]].
  intros q [<- | []]. eapply held_new; eauto.
Qed.

(** What the called function owes at first. *)

Lemma bind_params_other: forall params hl E q,
  ~ In q (map PTemp (var_names params)) -> lookup (bind_params params hl E) q = lookup E q.
Proof.
  induction params as [ | [id ty] params]; simpl; intros; auto. destruct hl; auto.
  rewrite IHparams by tauto. destruct q; simpl; auto.
  destruct o; simpl; rewrite ?PTree.gso, ?PTree.gro; auto; intuition congruence.
Qed.

Lemma bind_values_other: forall params vl le le' id,
  bind_parameter_temps params vl le = Some le' -> ~ In id (var_names params) -> le'!id = le!id.
Proof.
  induction params as [ | [i ty] params]; simpl; intros; destruct vl; try discriminate; [congruence | ].
  rewrite (IHparams _ _ _ _ H) by tauto. apply PTree.gso. intuition congruence.
Qed.

Lemma meets_inherited: forall S h b params ml hl vl E le le',
  bind_parameter_temps params vl le = Some le' -> list_norepet (var_names params) ->
  length ml = length params ->
  passed ml hl vl h b ->
  meets S (bind_params params hl E) le' (inherited ml params) h b.
Proof.
  induction params as [ | [id ty] params]; simpl; intros ml hl vl E le le' BP NR LN PS.
- destruct ml; [ | discriminate]. destruct PS as ([] & m & o & X & _); discriminate X.
- destruct vl as [ | v vl]; [discriminate | ]. destruct ml as [ | md ml]; [discriminate | ].
  inv NR. inv LN.
  assert (TAIL: hl <> nil -> passed ml (tl hl) vl h b ->
    meets S (bind_params ((id, ty) :: params) hl E) le' (inherited (md :: ml) ((id, ty) :: params)) h b).
  { intros NE X. destruct hl as [ | oh hl]; [congruence | ]. simpl.
    eapply IHparams in X; eauto.
    destruct X as (d & I & X & Y). exists d; split; eauto. destruct (hands_over md); simpl; auto. }
  destruct PS as (i & m & o & X1 & X2 & X3 & X4 & X5).
  destruct hl as [ | oh hl]; [destruct i; discriminate | ].
  destruct i as [ | i]; [ | apply TAIL; [discriminate | exists i, m, o; auto]].
  simpl in X1, X3, X4. inv X1. inv X3. inv X4. simpl. rewrite X2.
  exists (owes_by (PTemp id) (Param id)); split; [left; auto | split; [ | split; intros ? []]].
  intros q [<- | []]. split.
  + rewrite bind_params_other. simpl. apply PTree.gss.
    intros I. apply in_map_iff in I. destruct I as (x & Y & I). inv Y. contradiction.
  + exists o. rewrite (bind_values_other _ _ _ _ _ BP) by auto. split; auto. apply PTree.gss.
Qed.

(** Loops. *)

Lemma meets_covered: forall S E le D I h b, covered D I = true -> meets S E le D h b -> meets S E le I h b.
Proof.
  unfold covered; intros * CV (d & J & X & Y & Z). rewrite forallb_forall in CV. apply CV in J.
  apply existsb_exists in J. destruct J as (i & J & W). exists i; split; auto.
  unfold within in W. rewrite !andb_true_iff, !forallb_forall in W. destruct W as [[W1 W2] W3]. split; [ | split].
- intros q Q. apply W1, among_in in Q. auto.
- intros x Q. apply W2, mem_slot_in in Q. auto.
- intros q Q. eapply stands_in with (D := d :: nil); [left; reflexivity | | apply W3; exact Q]. eauto.
Qed.

End RETURNED.

Lemma also_fine: forall a b, also a b = Fine -> a = Fine /\ b = Fine.
Proof. destruct a; simpl; intros; auto; discriminate. Qed.

Lemma search_fine: forall d body D fuel I, search fuel d body D I = Fine ->
  exists I', covered D I' = true /\ body I' = Fine.
Proof.
  induction fuel; intros I H. discriminate H.
  unfold search in H; fold search in H. destruct (also (head d I D) (body I)) eqn:A; try discriminate.
- apply also_fine in A. destruct A as [A1 A2]. unfold head in A1.
  destruct (covered D I) eqn:C; [eauto | discriminate].
- destruct (Nat.eqb d d0); [eauto | discriminate].
Qed.

(** ** What is needed of an insight

  [has_at f e m x c]: the place [x] in a variable of the function [f] has a pointer to [c]. *)

Section PROVIDED.

Variable sees: mstate -> seen -> Prop.

(** A primitive returned the pointer [Vptr b o], together with something that the caller owns then. *)

Definition returned_by (b: block) (o: ptrofs) : Prop :=
  exists k m h E fl al rs L B r, sees (Returnstate (Vptr b o) k m, mk_ghost (Primitive (Some h)) (Followed E :: fl) al rs, L) B /\ owner L h r.

(** Or it left this pointer in a variable that it filled. *)

Definition left_by (b: block) (o: ptrofs) : Prop :=
  exists v optid f e le k m r E fl al rs L B x b1 nb h ty d,
    sees (Returnstate v (Kcall optid f e le k) m, mk_ghost (Primitive r) (Followed E :: fl) al rs, L) B
    /\ filling B = Some (x, b1, nb) /\ (pvars E)!x = Some h /\ e!x = Some (b1, ty) /\ Mem.load Mptr m b1 d = Some (Vptr b o).

Definition provided (b: block) (o: ptrofs) : Prop := returned_by b o \/ left_by b o.

(** The place [x] has such a pointer to [c]. *)

Definition has_at (sp: spec) (f: function) (e: env) (m: mem) (x: slot) (c: block) : Prop :=
  hidden_of sp f (fst x) = true /\ exists b ty o, e!(fst x) = Some (b, ty) /\ Mem.load Mptr m b (snd x) = Some (Vptr c o) /\ provided c o.

End PROVIDED.

(** From [s] on, the call can return with the memory [m]. *)

Definition may_return (ge: genv) (s: state) (K: cont) (m: mem) : Prop :=
  exists v, run_to ge K s (Returnstate v K m).

Record informed (sp: spec) (p: program) (sees: mstate -> seen -> Prop) (i: insight) : Prop := {
  in_layout: layout i = prog_comp_env p;
  in_assign: forall f a1 a2 k e le m E fl al rs L B t m' l c loc,
    sees (State f (Sassign a1 a2) k e le m, mk_ghost (Followed E) fl al rs, L) B ->
    loose_step (globalenv p) (State f (Sassign a1 a2) k e le m) t (State f Sskip k e le m') ->
    (forall y, In y l -> has_at sees sp f e m y c) -> (forall x, loc x = true -> e!x <> None) ->
    forall x, In x (moved (Some i) (hidden_of sp f) loc a1 a2 l) -> has_at sees sp f e m' x c;
  (* a pointer in a variable is assigned *)
  in_arrive: forall f a1 a2 k e le m E fl al rs L B t m' x y c o,
    sees (State f (Sassign a1 a2) k e le m, mk_ghost (Followed E) fl al rs, L) B ->
    loose_step (globalenv p) (State f (Sassign a1 a2) k e le m) t (State f Sskip k e le m') ->
    slot_of (layout i) a1 = Some x -> exact a2 = Some y -> hidden_of sp f (fst x) = true -> e!(fst x) <> None ->
    le!y = Some (Vptr c o) -> provided sees c o -> has_at sees sp f e m' x c;
  (* a call does not change a variable that it does not get *)
  in_call: forall f optid a al k e le m E fl al0 rs L B t s1 m',
    sees (State f (Scall optid a al) k e le m, mk_ghost (Followed E) fl al0 rs, L) B ->
    loose_step (globalenv p) (State f (Scall optid a al) k e le m) t s1 ->
    may_return (globalenv p) s1 (Kcall optid f e le k) m' ->
    forall x c, existsb (hot nobody (Pos.eqb (fst x)) false) al = false -> has_at sees sp f e m x c -> has_at sees sp f e m' x c;
  in_nothing: forall f optid g t1 t2 t3 al k e le m E fl al0 rs L B t s1 sg n x d m',
    sees (State f (Scall optid (Evar g (Tfunction t1 t2 t3)) al) k e le m, mk_ghost (Followed E) fl al0 rs, L) B ->
    loose_step (globalenv p) (State f (Scall optid (Evar g (Tfunction t1 t2 t3)) al) k e le m) t s1 -> callee sp e (Evar g (Tfunction t1 t2 t3)) = Some sg ->
    leaves_there i g d al n = true -> sig_out sg = Some n -> out_var e al n = Some x ->
    pointer_slot (layout i) (filled_type al n) = Some d ->
    may_return (globalenv p) s1 (Kcall optid f e le k) m' -> forall c, ~ has_at sees sp f e m' (x, d) c;
  (* the tracked pointers in the filled variable are where its type has a pointer *)
  in_fill: forall f optid k e le v m r E fl al rs L B x b nb h ty d c,
    sees (Returnstate v (Kcall optid f e le k) m, mk_ghost (Primitive r) (Followed E :: fl) al rs, L) B ->
    filling B = Some (x, b, nb) -> (pvars E)!x = Some h -> e!x = Some (b, ty) ->
    pointer_slot (layout i) ty = Some d -> hidden_of sp f x = true ->
    ptr_in m b c -> relabel m b nb h B c = Some h -> has_at sees sp f e m (x, d) c;
  (* while something is owned, the pointer to it is not the address of a variable *)
  in_apart: forall f s k e le m E fl al rs L B b r h o,
    sees (State f s k e le m, mk_ghost (Followed E) fl al rs, L) B -> B b = Some r ->
    owner L h r -> provided sees b o -> no_variable (globalenv p) e b o
}.

(** ** The invariant of the soundness proof *)

Section SOUNDNESS.

(** As in [Checker], the run starts with a call whose continuation is [Base]. [Own] says whether this call may return
  a resource that it owns, and which variables may still hold one then. *)

Definition terms : Type := (bool * list ident)%type.

Variable Base: cont.
Variable Inner: bool.
Variable Own: terms.

Variables (sp cl: spec) (p: program).
Hypothesis CL: check_claims max_iterations sp cl p = true.
Variable w: option insight.
Hypothesis NC: claims_fine w sp cl p = true.
Variable pk: ident -> bool.
Variable sees: mstate -> seen -> Prop.
Hypothesis GB: gives_back_in sees.
Hypothesis IN: forall i, w = Some i -> informed sp p sees i.

(** Other resources that must not be lost, each with some block. For [Inplace], that is what the container holds at first. *)

Variable Old: block -> resource -> Prop.
Hypothesis OLD: forall b r, Old b r -> w = None.
Hypothesis GO: gives_back_old sees Old.

(** What is known without an insight: see [told_way]. *)

Variable Kn: cont -> mem -> slot -> block -> Prop.

Local Notation ge := (globalenv p).
Local Notation has_at := (has_at sees sp).
Local Notation provided := (provided sees).
Local Notation held_by := (held_by provided).
Local Notation meets := (meets provided).
Local Notation passed := (passed provided).
Local Notation shown := (shown provided).
Local Notation may_return := (may_return ge).
Local Notation told := (told (w <> None) Kn ge).

(** The place [x] in a variable of [f] has a pointer to [c], when [k] is what follows. *)

Definition begun (k: cont) (f: function) (e: env) (m: mem) (x: slot) (c: block) : Prop :=
  match w with Some _ => has_at f e m x c | None => Kn (call_cont k) m x c end.

Lemma begun_with: forall i k f e m x c, w = Some i -> begun k f e m x c = has_at f e m x c.
Proof using. intros * E. unfold begun. rewrite E. reflexivity. Qed.

(** Without [insight], the memory does not matter. *)

Definition may_come (s: state) (K: cont) (m: mem) : Prop := match w with Some _ => may_return s K m | None => True end.

Definition setting_of (f: function) (e: env) (own: terms) : setting :=
  mk_setting max_iterations sp cl (pointed cl p) e (fst own) (snd own) (fn_return f) w (hidden_of sp f).

Definition after_body (J: setting) (d: nat) (s2: statement) (K: next_debts) (I: debts) : next_debts :=
  walk J (S d) true s2 (head d I) K stray.

Definition loop_fine (J: setting) (d: nat) (s1 s2: statement) (K: next_debts) (I: debts) : Prop :=
  let next := after_body J d s2 K I in walk J (S d) false s1 next K next I = Fine.

(** Passing [K'] is enough for [K], maybe with other names for the same debts. *)

Definition brings (K' K: next_debts) : Prop := forall D, K' D = Fine ->
  exists I, K I = Fine /\ forall S E le h b, meets S E le D h b -> meets S E le I h b.

Lemma brings_refl: forall K, brings K K.
Proof. intros K D F. eauto. Qed.

Lemma brings_trans: forall K1 K2 K3, brings K1 K2 -> brings K2 K3 -> brings K1 K3.
Proof.
  intros * X Y D F. destruct (X _ F) as (I1 & F1 & M1). destruct (Y _ F1) as (I2 & F2 & M2).
  exists I2; auto.
Qed.

Lemma meet_after_fine: forall q f K, meet_after q f K = Fine ->
  exists q' K', f q' K' = Fine /\ brings K' K.
Proof.
  assert (AT: forall f K left I, meet_at left f K I = Fine ->
            exists q' K', f q' K' = Fine /\ brings K' K).
  { induction left; intros I H; simpl in H; destruct (f true (onto I)) eqn:F; try discriminate;
    eauto using brings_refl;
    (exists true, (onto I); split; auto; intros D O; exists I; split; auto; unfold onto in O;
     destruct (covered D I) eqn:C; [ | discriminate]; intros; eapply meets_covered; eauto). }
  intros q f K H. unfold meet_after in H. destruct q; [eauto using brings_refl | ].
  destruct (f true Reached) eqn:F; try discriminate; eauto.
  exists true, Reached; split; auto. intros D X. discriminate.
Qed.

Inductive proceeds (J: setting) : cont -> next_debts -> next_debts -> next_debts -> Prop :=
  | proceeds_end: forall k, is_call_cont k -> proceeds J k (nothing_owed None) stray stray
  | proceeds_seq: forall d q s k K Kb Kc,
      proceeds J k K Kb Kc -> proceeds J (Kseq s k) (walk J d q s K Kb Kc) Kb Kc
  | proceeds_loop1: forall d s1 s2 k K Kb Kc I,
      proceeds J k K Kb Kc -> loop_fine J d s1 s2 K I ->
      proceeds J (Kloop1 s1 s2 k) (after_body J d s2 K I) K (after_body J d s2 K I)
  | proceeds_loop2: forall d s1 s2 k K Kb Kc I,
      proceeds J k K Kb Kc -> loop_fine J d s1 s2 K I ->
      proceeds J (Kloop2 s1 s2 k) (head d I) K stray
  | proceeds_switch: forall k K Kb Kc,
      proceeds J k K Kb Kc -> proceeds J (Kswitch k) K K Kc
  | proceeds_meet: forall k K' K Kb Kc,
      proceeds J k K Kb Kc -> brings K' K -> proceeds J k K' Kb Kc.

Lemma proceeds_seq_inv: forall J s k K Kb Kc, proceeds J (Kseq s k) K Kb Kc ->
  exists d q K', proceeds J k K' Kb Kc /\ brings K (walk J d q s K' Kb Kc).
Proof.
  intros * F. remember (Kseq s k) as k0. revert s k Heqk0. induction F; intros s0 k0 EQ; inv EQ.
- contradiction.
- exists d, q, K. split; auto using brings_refl.
- destruct (IHF _ _ eq_refl) as (d & q & K1 & X & Y). exists d, q, K1. split; eauto using brings_trans.
Qed.

Lemma proceeds_loop1_inv: forall J s1 s2 k K Kb Kc, proceeds J (Kloop1 s1 s2 k) K Kb Kc ->
  exists d Kb' Kc' I, proceeds J k Kb Kb' Kc' /\ loop_fine J d s1 s2 Kb I
    /\ brings K (after_body J d s2 Kb I) /\ Kc = after_body J d s2 Kb I.
Proof.
  intros * F. remember (Kloop1 s1 s2 k) as k0. revert s1 s2 k Heqk0.
  induction F; intros s3 s4 k0 EQ; inv EQ.
- contradiction.
- exists d, Kb, Kc, I. auto using brings_refl.
- destruct (IHF _ _ _ eq_refl) as (d & Kb' & Kc' & I & X1 & X2 & X3 & X4).
  exists d, Kb', Kc', I. eauto 6 using brings_trans.
Qed.

Lemma proceeds_loop2_inv: forall J s1 s2 k K Kb Kc, proceeds J (Kloop2 s1 s2 k) K Kb Kc ->
  exists d Kb' Kc' I, proceeds J k Kb Kb' Kc' /\ loop_fine J d s1 s2 Kb I
    /\ brings K (head d I) /\ Kc = stray.
Proof.
  intros * F. remember (Kloop2 s1 s2 k) as k0. revert s1 s2 k Heqk0.
  induction F; intros s3 s4 k0 EQ; inv EQ.
- contradiction.
- exists d, Kb, Kc, I. auto using brings_refl.
- destruct (IHF _ _ _ eq_refl) as (d & Kb' & Kc' & I & X1 & X2 & X3 & X4).
  exists d, Kb', Kc', I. eauto 6 using brings_trans.
Qed.

Lemma proceeds_switch_inv: forall J k K Kb Kc, proceeds J (Kswitch k) K Kb Kc ->
  exists Kb', proceeds J k Kb Kb' Kc /\ brings K Kb.
Proof.
  intros * F. remember (Kswitch k) as k0. revert k Heqk0. induction F; intros k0 EQ; inv EQ.
- contradiction.
- exists Kb. auto using brings_refl.
- destruct (IHF _ eq_refl) as (Kb' & X & Y). exists Kb'. eauto using brings_trans.
Qed.

Lemma walk_cases_is: forall J d q sl K Kb Kc,
  walk_cases J d q sl K Kb Kc = walk J d q (seq_of_labeled_statement sl) K Kb Kc.
Proof. induction sl; intros; [reflexivity | ]. simpl. rewrite IHsl. reflexivity. Qed.

Lemma walk_entries_first: forall J d q o s sl dflt K Kb Kc D,
  walk_entries J d q (LScons o s sl) dflt K Kb Kc D = Fine ->
  walk J d q (Ssequence s (seq_of_labeled_statement sl)) K Kb Kc D = Fine
  /\ walk_entries J d q sl (match o with None => true | Some _ => dflt end) K Kb Kc D = Fine.
Proof.
  intros J d q o s sl. revert o s. induction sl as [ | o1 s1 sl IH]; intros o s dflt K Kb Kc D X.
- assert (Y: also (walk J d false s (walk_cases J d q LSnil K Kb Kc) Kb Kc D)
                  (walk_entries J d q LSnil (match o with None => true | Some _ => dflt end) K Kb Kc D) = Fine)
    by (destruct s; exact X).
  apply also_fine in Y. destruct Y as [Y1 Y2]. rewrite walk_cases_is in Y1. split; [exact Y1 | exact Y2].
- assert (Y: (s = Sskip /\ walk_entries J d q (LScons o1 s1 sl) (match o with None => true | Some _ => dflt end) K Kb Kc D = Fine)
             \/ also (walk J d false s (walk_cases J d q (LScons o1 s1 sl) K Kb Kc) Kb Kc D)
                  (walk_entries J d q (LScons o1 s1 sl) (match o with None => true | Some _ => dflt end) K Kb Kc D) = Fine)
    by (destruct s; auto).
  destruct Y as [[-> Y] | Y].
  + split; [exact (proj1 (IH _ _ _ _ _ _ _ Y)) | exact Y].
  + apply also_fine in Y. destruct Y as [Y1 Y2]. rewrite walk_cases_is in Y1. split; [exact Y1 | exact Y2].
Qed.

Lemma walk_entries_fine: forall J d q sl K Kb Kc D, walk_entries J d q sl false K Kb Kc D = Fine ->
  forall z, walk J d q (seq_of_labeled_statement (select_switch z sl)) K Kb Kc D = Fine.
Proof.
  intros * X z. unfold select_switch.
  assert (A: forall sl dflt sl', walk_entries J d q sl dflt K Kb Kc D = Fine -> select_switch_case z sl = Some sl' ->
            walk J d q (seq_of_labeled_statement sl') K Kb Kc D = Fine).
  { induction sl0 as [ | o s sl0 IH]; simpl select_switch_case; intros dflt sl' Y F; [discriminate | ].
    apply walk_entries_first in Y. destruct Y as [Y1 Y2].
    destruct o; [destruct (zeq _ _); [inv F; exact Y1 | ] | ]; eauto. }
  destruct (select_switch_case z sl) eqn:F; [eauto | ].
  clear A F. induction sl as [ | o s sl IH]; [exact X | ].
  apply walk_entries_first in X. destruct X as [Y1 Y2]. destruct o; simpl; auto.
Qed.

Lemma proceeds_end_inv: forall J k K Kb Kc, proceeds J k K Kb Kc -> is_call_cont k ->
  brings K (nothing_owed None) /\ Kb = stray /\ Kc = stray.
Proof.
  intros * F I. induction F; try contradiction; auto using brings_refl.
  destruct (IHF I) as (X & Y & Z). eauto using brings_trans.
Qed.
(** The functions that wait for a call to return, with what they owe. *)

Definition waiting := list (cont * penv * temp_env * debts).

(** While a call runs: what will hold when it returns. [T K m] says that the call that returns to [K] can still
  return with the memory [m]. *)

Definition later_on (T: cont -> mem -> Prop) (K k: cont) (f: function) (e: env) (x: slot) (c: block) : Prop :=
  forall m', T K m' -> begun k f e m' x c.

Definition after (T: cont -> mem -> Prop) (K: cont) : slot -> block -> Prop :=
  match K with Kcall _ f e _ k => later_on T K k f e | _ => unsure end.

Definition somewhere (T: cont -> mem -> Prop) (W: waiting) (h: handle) (b: block) : Prop :=
  exists K E le D, In (K, E, le, D) W /\ meets (after T K) E le D h b.

(** The function that runs, or one that waits. *)

Definition here (T: cont -> mem -> Prop) (S: slot -> block -> Prop) (E: penv) (le: temp_env) (D: debts) (W: waiting) (h: handle) (b: block) : Prop :=
  meets S E le D h b \/ somewhere T W h b.

Inductive callers_owe : terms -> cont -> list frame -> waiting -> Prop :=
  | owe_main: callers_owe Own Base nil nil
  | owe_call: forall own optid f e0 e le k E fl own' W K Kb Kc s D,
      agree e0 e -> callers_owe own' (call_cont k) fl W ->
      proceeds (setting_of f e0 own') k K Kb Kc ->
      receive optid own s D K = Fine ->
      callers_owe (own, nil) (Kcall optid f e le k) (Followed E :: fl) ((Kcall optid f e le k, E, le, D) :: W).

(** Every block that a primitive returned is accounted for: its resource is released,
  given away, or has an owner that satisfies [X]. *)

Definition accounted (L: ledger) (B: block -> option resource) (G: resource -> Prop)
                     (X: handle -> block -> Prop) : Prop :=
  forall b r, B b = Some r \/ Old b r -> released L r \/ G r \/ exists h, owner L h r /\ X h b.

(** While a variable is being filled, it already has what it will hold, whichever blocks that is. Or the
  function leaves nothing there. *)

Definition arriving (T: mem -> Prop) (L: ledger) (FL: option fill) (f: function) (e: env) (E: penv) (D: debts) : Prop :=
  forall x b nb h, FL = Some (x, b, nb) -> (pvars E)!x = Some h ->
    owner L h h /\ hidden_of sp f x = true
    /\ exists ty, e!x = Some (b, ty)
    /\ ((exists d, In d D /\ names d = PVar x :: nil /\ hands d = nil
          /\ (slots d = nil \/ (exists o, slots d = (x, o) :: nil /\ exists i, w = Some i /\ pointer_slot (layout i) ty = Some o)))
        \/ (exists i o, w = Some i /\ pointer_slot (layout i) ty = Some o /\ forall m' c, T m' -> ~ has_at f e m' (x, o) c)).

Inductive in_primitive (T: cont -> mem -> Prop) (L: ledger) (B: seen) (G: resource -> Prop) :
    cont -> list frame -> Prop :=
  | in_first: forall optid f e0 e le k r0 E fl own own' W K Kb Kc s D,
      agree e0 e -> callers_owe own' (call_cont k) fl W ->
      proceeds (setting_of f e0 own') k K Kb Kc ->
      receive optid own s D K = Fine ->
      (forall h r, r0 = Some h -> owner L h r -> own = true) ->
      accounted L B G (fun h b => here T (later_on T (Kcall optid f e le k) k f e) E le D W h b \/ r0 = Some h) ->
      arriving (T (Kcall optid f e le k)) L (filling B) f e E D ->
      in_primitive T L B G (Kcall optid f e le k) (Primitive r0 :: Followed E :: fl)
  | in_nested: forall optid f e le k r fl,
      in_primitive T L B G (call_cont k) (Primitive r :: fl) ->
      in_primitive T L B G (Kcall optid f e le k) (Primitive None :: Primitive r :: fl).

Inductive settled_at (T: cont -> mem -> Prop) (B: seen) (G: resource -> Prop) : mstate -> Prop :=
  | settled_body: forall f s k e0 e le m E fl al rs L own W d qk K Kb Kc D,
      agree e0 e -> callers_owe own (call_cont k) fl W ->
      proceeds (setting_of f e0 own) k K Kb Kc ->
      walk (setting_of f e0 own) d qk s K Kb Kc D = Fine ->
      accounted L B G (here T (begun k f e m) E le D W) ->
      settled_at T B G (State f s k e le m, mk_ghost (Followed E) fl al rs, L)
  | settled_loop: forall f s1 s2 k e0 e le m E fl al rs L own W d K Kb Kc I,
      agree e0 e -> callers_owe own (call_cont k) fl W ->
      proceeds (setting_of f e0 own) k K Kb Kc ->
      loop_fine (setting_of f e0 own) d s1 s2 K I ->
      accounted L B G (here T (begun k f e m) E le I W) ->
      settled_at T B G (State f (Sloop s1 s2) k e le m, mk_ghost (Followed E) fl al rs, L)
  | settled_call: forall f vargs k m E fl al rs L own W ml,
      is_call_cont k -> callers_owe (own, nil) k fl W ->
      walk_body w sp cl (pointed cl p) own ml f = Fine -> length ml = length (fn_params f) ->
      accounted L B G (fun h b => somewhere T W h b \/ passed ml al vargs h b) ->
      settled_at T B G (Callstate (Internal f) vargs k m, mk_ghost (Followed E) fl al rs, L)
  | settled_return: forall v k m E fl al rs L own W,
      callers_owe (own, nil) k fl W ->
      accounted L B G (fun h b => somewhere T W h b
                                  \/ (own = true /\ rs = Some h /\ exists o, v = Vptr b o /\ provided b o)) ->
      settled_at T B G (Returnstate v k m, mk_ghost (Followed E) fl al rs, L)
  | settled_primitive: forall s r fl al rs L,
      in_primitive T L B G (call_cont (cont_of s)) (Primitive r :: fl) ->
      settled_at T B G (s, mk_ghost (Primitive r) fl al rs, L).

Definition settled (B: seen) (G: resource -> Prop) (ms: mstate) : Prop := settled_at (may_come (fst (fst ms))) B G ms.

(** *** How it is preserved *)

Lemma accounted_imp: forall L B (G G': resource -> Prop) (X X': handle -> block -> Prop),
  accounted L B G X -> (forall r, G r -> G' r) -> (forall h b, X h b -> X' h b) -> accounted L B G' X'.
Proof.
  unfold accounted; intros * A IG IX b r Y. destruct (A _ _ Y) as [Z | [Z | (h & Z1 & Z2)]]; eauto 6.
Qed.

Lemma accounted_known: forall L B (G: resource -> Prop) (X X': handle -> block -> Prop),
  accounted L B G X -> (forall h b r, B b = Some r \/ Old b r -> owner L h r -> X h b -> X' h b) -> accounted L B G X'.
Proof.
  unfold accounted; intros * A IX b r Y. destruct (A _ _ Y) as [Z | [Z | (h & Z1 & Z2)]]; eauto 7.
Qed.

Lemma accounted_less: forall L (B B': block -> option resource) G X,
  (forall b r, B' b = Some r -> B b = Some r) -> accounted L B G X -> accounted L B' G X.
Proof. unfold accounted; intros * LE A b r [X | X]; auto. Qed.

Lemma accounted_lasts: forall A (m: M A) x L L' B G X,
  accounted L B G X -> m L = Ok (x, L') -> lasting m -> fading m -> accounted L' B G X.
Proof.
  unfold accounted; intros * AC H LA FA b r Y. destruct (AC _ _ Y) as [Z | [Z | (h & Z1 & Z2)]]; auto.
- left. eapply released_fades; eauto.
- right; right; eauto.
Qed.

Lemma accounted_uses: forall E l x L L' B G X,
  accounted L B G X -> use_places E l L = Ok (x, L') -> accounted L' B G X.
Proof. intros. eapply accounted_lasts; eauto. apply lasting_use_all. apply fading_use_all. Qed.

Lemma accounted_fetch: forall E a x L L' B G X,
  accounted L B G X -> fetch E a L = Ok (x, L') -> accounted L' B G X.
Proof.
  intros. eapply accounted_lasts; eauto; [ | apply fading_fetch].
  unfold fetch. destruct (read_from false a); auto using lasting_ret, lasting_borrow.
Qed.

Lemma accounted_fetches: forall E al x L L' B G X,
  accounted L B G X -> fetch_all E al L = Ok (x, L') -> accounted L' B G X.
Proof. intros. eapply accounted_lasts; eauto. apply lasting_fetch_all. apply fading_fetch_all. Qed.

(** The deeper of two continuations is not the other. *)

Fixpoint depth (k: cont) : nat :=
  match k with
  | Kstop => O
  | Kseq _ k | Kloop1 _ _ k | Kloop2 _ _ k | Kswitch k | Kcall _ _ _ _ k => S (depth k)
  end.

Lemma call_cont_depth: forall k, (depth (call_cont k) <= depth k)%nat.
Proof. induction k; simpl; lia. Qed.

Lemma callers_below: forall own k fl W, callers_owe own k fl W -> forall K E le D, In (K, E, le, D) W -> (depth K <= depth k)%nat.
Proof using.
  induction 1; intros K0 E0 le0 D0 I; [contradiction | ]. destruct I as [I | I]; [inv I; auto | ].
  apply IHcallers_owe in I. simpl. pose proof (call_cont_depth k). lia.
Qed.

Lemma after_more: forall (T T': cont -> mem -> Prop) K x c, (forall m, T' K m -> T K m) -> after T K x c -> after T' K x c.
Proof using. intros * TT. destruct K; simpl; auto. intros X m Z. apply X, TT, Z. Qed.

Lemma somewhere_more: forall (T T': cont -> mem -> Prop) own k fl W h b, callers_owe own k fl W ->
  (forall K m, (depth K <= depth k)%nat -> T' K m -> T K m) -> somewhere T W h b -> somewhere T' W h b.
Proof using.
  intros * CO TT (K & E & le & D & I & M). exists K, E, le, D. split; auto. eapply meets_same; [ | exact M].
  intros x. apply after_more. intros m. apply TT. eapply callers_below; eauto.
Qed.

Lemma here_more: forall (T T': cont -> mem -> Prop) own k fl S E le D W h b, callers_owe own k fl W ->
  (forall K m, (depth K <= depth k)%nat -> T' K m -> T K m) -> here T S E le D W h b -> here T' S E le D W h b.
Proof using. intros * CO TT [X | X]; [left; exact X | right; eapply somewhere_more; eauto]. Qed.

Lemma in_primitive_more: forall T T' L B (G G': resource -> Prop) k fl,
  in_primitive T L B G k fl -> (forall K m, (depth K <= depth k)%nat -> T' K m -> T K m) ->
  (forall r, G r -> G' r) -> in_primitive T' L B G' k fl.
Proof.
  induction 1; intros TT GG; econstructor; eauto.
- eapply accounted_imp; [eassumption | auto | ]. intros h b [[X | X] | X]; auto; left; [left | right].
  + eapply meets_same; [ | exact X]. intros x Y m' Z. apply Y, TT; auto.
  + eapply somewhere_more; [eassumption | | exact X]. intros K0 m0 Z. apply TT. simpl. pose proof (call_cont_depth k). lia.
- intros x b nb h X Y. match goal with Z: arriving _ _ _ _ _ _ _ |- _ => destruct (Z _ _ _ _ X Y) as (O & HI & ty & EB & Q) end.
  split; auto. split; auto. exists ty. split; auto. destruct Q as [Q | (i & o & Q1 & Q2 & Q3)]; auto. right. exists i, o. split; auto.
- apply IHin_primitive; auto. intros K m0 X. apply TT. simpl. pose proof (call_cont_depth k). lia.
Qed.

Lemma run_first: forall K s1 t s2 s3, ~ Frames.returned K s1 -> loose_step ge s1 t s2 -> run_to ge K s2 s3 -> run_to ge K s1 s3.
Proof.
  induction 3.
- eapply run_to_step; eauto. constructor.
- eapply run_to_step; eauto.
Qed.

Lemma may_return_step: forall s t s' K m, loose_step ge s t s' -> ~ Frames.returned K s -> may_return s' K m -> may_return s K m.
Proof. intros * ST N (v & R). exists v. eapply run_first; eauto. Qed.

Lemma may_come_step: forall s s' K m, told s s' -> ~ Frames.returned K s -> may_come s' K m -> may_come s K m.
Proof.
  unfold may_come; intros * (_ & _ & _ & ST) N R. destruct w as [i | ]; auto. destruct ST as (t & ST); [discriminate | ]. eapply may_return_step; eauto.
Qed.

Lemma comes_now: forall v K m, may_come (Returnstate v K m) K m.
Proof using.
  intros. unfold may_come. generalize w. intros [i | ]; [exists v; constructor | exact I].
Qed.

Lemma in_primitive_goes: forall s s' L B (G G': resource -> Prop) k fl,
  in_primitive (may_come s) L B G k fl -> told s s' -> (forall v m K, s = Returnstate v K m -> (depth k < depth K)%nat) ->
  (forall r, G r -> G' r) -> in_primitive (may_come s') L B G' k fl.
Proof.
  intros * N ST DP GG. eapply in_primitive_more; eauto. intros K m LE R. eapply may_come_step; eauto.
  intros (v & m0 & ->). specialize (DP _ _ _ eq_refl). lia.
Qed.

Lemma settled_more: forall B (G G': resource -> Prop) ms,
  settled B G ms -> (forall r, G r -> G' r) -> settled B G' ms.
Proof.
  unfold settled. intros * S I. inv S; simpl.
- eapply settled_body; eauto using accounted_imp.
- eapply settled_loop; eauto using accounted_imp.
- eapply settled_call; eauto using accounted_imp.
- eapply settled_return; eauto using accounted_imp.
- eapply settled_primitive; eauto using in_primitive_more.
Qed.

Lemma here_same: forall T (S S': slot -> block -> Prop) E le D E' le' D' W h b,
  (meets S E le D h b -> meets S' E' le' D' h b) -> here T S E le D W h b -> here T S' E' le' D' W h b.
Proof. intros * H [X | X]; [left | right]; auto. Qed.

Lemma here_again: forall T k f e le optid m E D W h b, T (Kcall optid f e le k) m ->
  somewhere T ((Kcall optid f e le k, E, le, D) :: W) h b -> here T (begun k f e m) E le D W h b.
Proof.
  intros * R (K0 & E0 & le0 & D0 & [I | I] & X).
- inv I. left. eapply meets_same; [ | exact X]. intros x Y. apply Y, R.
- right. exists K0, E0, le0, D0; auto.
Qed.

Lemma accounted_moves: forall T L B G S E le D D' W,
  (forall S E le h b, meets S E le D h b -> meets S E le D' h b) ->
  accounted L B G (here T S E le D W) -> accounted L B G (here T S E le D' W).
Proof.
  intros * M X. eapply accounted_imp; [exact X | auto | ]. intros h b. apply here_same; auto.
Qed.

Lemma somewhere_tail: forall T x W h b, somewhere T W h b -> somewhere T (x :: W) h b.
Proof. intros * (K & E & le & D & I & X). exists K, E, le, D; split; [right; auto | auto]. Qed.

Lemma no_debts: forall T S E le W h b, here T S E le nil W h b -> somewhere T W h b.
Proof. intros * [(d & [] & _) | X]; auto. Qed.

Lemma nothing_owed_nil: forall os D, nothing_owed os D = Fine -> D = nil.
Proof. destruct D; auto; discriminate. Qed.

Lemma claim_walked: forall e a vf fd sg,
  callee cl e a = Some sg -> is_function a = true ->
  Outline.names (globalenv p) e a vf -> Genv.find_funct (globalenv p) vf = Some fd ->
  exists f, fd = Internal f /\ walk_claim w sp cl (pointed cl p) f sg = Fine
            /\ length (sig_params sg) = length (fn_params f).
Proof.
  intros * CE IF EV FF. destruct a; try discriminate. simpl in IF, CE.
  destruct t; try discriminate. destruct (e!i) eqn:EI; try discriminate.
  destruct (EV _ _ _ _ eq_refl EI) as (loc & FS & ->).
  assert (D: (prog_defmap p)!i = Some (Gfun fd)).
  { apply Genv.find_def_symbol. exists loc; split; auto.
    apply Genv.find_funct_ptr_iff. simpl in FF. rewrite dec_eq_true in FF. exact FF. }
  pose proof NC as NC'. unfold claims_fine in NC'. rewrite forallb_forall in NC'.
  specialize (NC' (i, sg) (PTree.elements_correct _ _ CE)). simpl in NC'.
  rewrite D in NC'. destruct fd as [f | ]; try discriminate.
  apply andb_true_iff in NC'. destruct NC' as [N1 N2]. apply Nat.eqb_eq in N2.
  exists f; split; auto. split; auto. destruct (walk_claim w sp cl (pointed cl p) f sg); auto; discriminate.
Qed.

Lemma walked: forall id f sg, (prog_defmap p)!id = Some (Gfun (Internal f)) -> cl!id = Some sg ->
  walk_claim w sp cl (pointed cl p) f sg = Fine /\ length (sig_params sg) = length (fn_params f).
Proof.
  intros * D CE.
  pose proof NC as NC'. unfold claims_fine in NC'. rewrite forallb_forall in NC'.
  specialize (NC' (id, sg) (PTree.elements_correct _ _ CE)). simpl in NC'.
  rewrite D in NC'. apply andb_true_iff in NC'. destruct NC' as [N1 N2]. apply Nat.eqb_eq in N2.
  split; auto. destruct (walk_claim w sp cl (pointed cl p) f sg); auto; discriminate.
Qed.

Lemma all_fine_each: forall A (f: A -> finding) l, all_fine f l = Fine -> forall x, In x l -> f x = Fine.
Proof.
  induction l; simpl; intros H x I; [contradiction | ]. apply also_fine in H. destruct H as [H1 H2].
  destruct I as [<- | I]; auto.
Qed.

Lemma arg_types_of: forall a tys ty cc,
  classify_fun (typeof a) = fun_case_f tys ty cc -> arg_types a = tys.
Proof.
  intros * C. unfold arg_types. destruct (typeof a); try discriminate; simpl in C; [ | congruence].
  destruct t; try discriminate. congruence.
Qed.

(** The result of a call arrives in the calling function. *)

Lemma settled_after_call: forall T (B: seen) G f e0 e optid le k m E fl al rs L own own' W K Kb Kc s D oh v,
  agree e0 e -> callers_owe own' (call_cont k) fl W ->
  proceeds (setting_of f e0 own') k K Kb Kc ->
  receive optid own s D K = Fine ->
  accounted L B G (fun h b => here T (begun k f e m) E le D W h b
                              \/ (own = true /\ oh = Some h /\ exists o, v = Vptr b o /\ provided b o)) ->
  settled_at T B G (State f Sskip k e (set_opttemp optid v le) m,
               mk_ghost (Followed (set_opt optid oh E)) fl al rs, L).
Proof.
  intros * AG CO PR RC AC. apply receive_fine in RC. destruct RC as [RC OK].
  eapply settled_body with (d := O); eauto. eapply accounted_imp; [exact AC | auto | ].
  intros h b [X | (-> & -> & o & -> & CO1)].
- eapply here_same; [ | exact X]. apply meets_received.
- left. apply meets_result; auto.
Unshelve. all: exact true.
Qed.

Lemma stays_none: forall own x k fl W v m, callers_owe (own, x) k fl W ->
  snd Own = nil \/ (forall v' m', Returnstate v k m <> Returnstate v' Base m') -> x = nil.
Proof using.
  intros * CO N. inversion CO; subst; auto. destruct N as [N | N]; [ | exfalso; eapply N; reflexivity].
  match goal with X: Own = _ |- _ => rewrite X in N end. exact N.
Qed.

Lemma base_local: forall e le m a l o bf x, eval_lvalue ge e le m a l o bf -> var_base a = Some (PVar x) ->
  forall b ty, e!x = Some (b, ty) -> l = b /\ whole_type a = ty.
Proof using.
  induction a; intros l o bf x EL VB b1 ty1 EB; try discriminate VB.
- inv VB. inv EL; [cbn [whole_type typeof]; split; congruence | congruence].
- cbn [var_base] in VB. cbn [whole_type].
  assert (AM: access_mode (typeof a) = By_copy) by (inv EL; match goal with X: typeof a = _ |- _ => rewrite X end; auto).
  assert (Q: exists o', eval_expr ge e le m a (Vptr l o')) by (inv EL; eauto).
  destruct Q as (o' & Q). inv Q; try discriminate VB.
  match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end; try congruence; eauto.
  match goal with X: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv X end.
Qed.

Lemma filled_type_ok: forall e le m al tl vl, eval_exprlist ge e le m al tl vl -> forall i x, out_var e al i = Some x ->
  (i < length tl)%nat -> exists b, e!x = Some (b, filled_type al i).
Proof using.
  unfold out_var, filled_type. induction 1; intros i x O LT; simpl in LT; [lia | ].
  destruct i; [ | apply IHeval_exprlist; auto; lia]. simpl in *.
  destruct a; try discriminate O. destruct (var_base a) as [[y | y] | ] eqn:VB; try discriminate O. destruct (e!y) as [[b ty1] | ] eqn:X; inv O.
  match goal with Z: eval_expr _ _ _ _ _ _ |- _ => inv Z end;
  match goal with Z: eval_lvalue _ _ _ _ (Eaddrof _ _) _ _ _ |- _ => inv Z | _ => idtac end.
  match goal with Z: eval_lvalue _ _ _ _ _ _ _ _ |- _ => destruct (base_local _ _ _ _ _ _ _ _ Z VB _ _ X) as (-> & <-) end. eauto.
Qed.

Lemma filled_local: forall f optid a al k e le m t s tyargs ty cc i x,
  loose_step ge (State f (Scall optid a al) k e le m) t s -> classify_fun (typeof a) = fun_case_f tyargs ty cc ->
  out_var e al i = Some x -> (i < length tyargs)%nat -> exists b, e!x = Some (b, filled_type al i).
Proof using.
  intros * ST CF OV LT. inv_loose ST; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end).
  match goal with X: classify_fun _ = fun_case_f ?a _ _, Y: eval_exprlist _ _ _ _ _ _ _, TY: converted_to _ _ _ |- _ =>
    rewrite CF in X; inv X; eapply filled_type_ok; [exact Y | exact OV | ];
    apply nth_error_Some in LT; destruct (nth_error a i) as [z | ] eqn:NT; [ | congruence];
    apply (converted_extends _ _ _ TY) in NT; apply nth_error_Some; congruence end.
Qed.

(** *** What still has a pointer *)

Lemma still_begun: forall f optid a al k e le m E fl al0 rs L B s1 l c,
  sees (State f (Scall optid a al) k e le m, mk_ghost (Followed E) fl al0 rs, L) B ->
  told (State f (Scall optid a al) k e le m) s1 -> (forall y, In y l -> begun k f e m y c) ->
  forall x, In x (untouched w al l) -> later_on (may_come s1) (Kcall optid f e le k) k f e x c.
Proof using IN NC OLD.
  intros * O (_ & _ & _ & LOOSE) Y x I m1 RT. unfold untouched, may_come, begun in *. destruct w as [i | ]; [ | contradiction].
  apply filter_In in I. destruct I as [I NI]. apply negb_true_iff in NI.
  destruct LOOSE as (t & LS); [discriminate | ]. eapply in_call; eauto.
Qed.


Lemma shown_from: forall k f e m le a v, copies le a v ->
  (w <> None -> eval_expr ge e le m a v \/ exists v0 ty, eval_expr ge e le m a v0 /\ is_pointer ty = true /\ sem_cast v0 (typeof a) ty m = Some v) ->
  shown w (begun k f e m) le a v.
Proof using IN.
  intros * CP EV. split; auto. intros i x b W1 FO X. rewrite (begun_with _ _ _ _ _ _ _ W1) in X.
  destruct X as (_ & b1 & ty & o & VA & LD & PR). exists o. split; auto. rewrite (in_layout _ _ _ _ (IN _ W1)) in FO.
  destruct EV as [EV | (v0 & ty0 & EV & PT & SC)]; [congruence | eapply (slot_value ge); eauto | ].
  pose proof (slot_value ge _ _ _ _ _ _ _ _ VA LD _ _ EV FO) as ->. destruct ty0; try discriminate PT. eapply cast_pointer; eauto.
Qed.

Lemma set_shown: forall f id a k e le m s' v, told (State f (Sset id a) k e le m) s' ->
  (forall f1 s1 k1 e1 le1 m1, s' = State f1 s1 k1 e1 le1 m1 -> le1 = PTree.set id v le) -> copies le a v ->
  shown w (begun k f e m) le a v.
Proof using IN.
  intros * (_ & _ & _ & LOOSE) EQ CP. apply shown_from; auto. intros N. left. destruct (LOOSE N) as (t & LS).
  inv_loose LS; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end).
  specialize (EQ _ _ _ _ _ _ eq_refl). match goal with X: eval_expr _ _ _ _ a ?v1 |- _ => assert (v1 = v); [ | subst; exact X] end.
  apply (f_equal (PTree.get id)) in EQ. rewrite !PTree.gss in EQ. congruence.
Qed.

Lemma return_evaluated: forall ge1 s t s', loose_step ge1 s t s' ->
  match s, s' with
  | State f (Sreturn (Some a)) _ e le m, Returnstate v _ _ => exists v0, eval_expr ge1 e le m a v0 /\ sem_cast v0 (typeof a) (fn_return f) m = Some v
  | _, _ => True
  end.
Proof using.
  intros * ST. inv_loose ST; simpl; eauto; try (match goal with X: _ \/ _ |- _ => destruct X; subst; exact I end).
Qed.

Lemma return_shown: forall f a k e le m v k1 m1, told (State f (Sreturn (Some a)) k e le m) (Returnstate v k1 m1) ->
  is_pointer (fn_return f) = true -> shown w (begun k f e m) le a v.
Proof using IN.
  intros * (_ & VAL & _ & LOOSE) PT. apply shown_from; [exact (VAL PT) | ]. intros N. right. destruct (LOOSE N) as (t & LS).
  apply return_evaluated in LS. destruct LS as (v0 & EV & SC). eauto.
Qed.

Lemma takes_both: forall (T1 T2 T: expr -> val -> Prop) al tl vl, (forall a v, T1 a v -> T2 a v -> T a v) ->
  takes T1 al tl vl -> takes T2 al tl vl -> takes T al tl vl.
Proof using. intros * TT. induction 1; intros X; inv X; constructor; auto. Qed.

Lemma args_evaluated: forall e le m al tl vl, eval_exprlist ge e le m al tl vl ->
  takes (fun a v => exists v0 ty, eval_expr ge e le m a v0 /\ is_pointer ty = true /\ sem_cast v0 (typeof a) ty m = Some v) al tl vl.
Proof using. induction 1; constructor; eauto. Qed.

Lemma call_evaluated: forall ge1 s t s', loose_step ge1 s t s' ->
  match s, s' with
  | State _ (Scall _ a al) _ e le m, Callstate fd vl _ _ =>
      exists tys ty cc tl, classify_fun (typeof a) = fun_case_f tys ty cc /\ converted_to fd tys tl /\ eval_exprlist ge1 e le m al tl vl
  | _, _ => True
  end.
Proof using.
  intros * ST. inv_loose ST; simpl; try exact I; try (match goal with X: _ \/ _ |- _ => destruct X; subst; exact I end).
  do 4 eexists. split; [eassumption | ]. split; eassumption.
Qed.

Lemma args_shown: forall f optid a al k e le m fc vl k1 m1, told (State f (Scall optid a al) k e le m) (Callstate (Internal fc) vl k1 m1) ->
  exists tys ty cc, classify_fun (typeof a) = fun_case_f tys ty cc /\ takes (shown w (begun k f e m) le) al tys vl.
Proof using IN.
  intros * (_ & VAL & _ & LOOSE). destruct VAL as (tys & ty & cc & tl & CFU & CT & TK).
  apply converted_inside in CT; subst tl. exists tys, ty, cc. split; auto.
  assert (D: forall o: option insight, o = None \/ o <> None) by (intros [ | ]; [right; discriminate | left; reflexivity]).
  destruct (D w) as [N | N].
- eapply takes_both; [ | exact TK | exact TK]. intros a0 v0 X _. apply shown_from; [exact X | intros Y; contradiction (Y N)].
- destruct (LOOSE N) as (t & LS). apply call_evaluated in LS. destruct LS as (tys1 & ty1 & cc1 & tl1 & CF1 & CT1 & EL).
  apply converted_inside in CT1; subst tl1. rewrite CFU in CF1. inv CF1. apply args_evaluated in EL.
  eapply takes_both; [ | exact TK | exact EL]. cbv beta. intros a0 v0 X Y. apply shown_from; auto.
Qed.

Lemma settled_step: forall B G s g L s' g' L',
  sees (s, g, L) B -> good_in Base Inner max_iterations sp cl p (s, g, L) ->
  (forall v m, s <> Returnstate v Base m) -> settled B G (s, g, L) ->
  told s s' -> ghost_step ge sp g s L = Ok (g', L') -> (snd Own = nil \/ forall v m, s' <> Returnstate v Base m) ->
  settled (learn pk sp (s, g, L) B) (fun r => G r \/ handed sp (s, g, L) r) (s', g', L').
Proof.
  intros * OB GD NB ST STEP GS LAST.
  assert (MORE: forall ms, settled B G ms ->
    settled B (fun r => G r \/ handed sp (s, g, L) r) ms) by (intros; eapply settled_more; eauto).
  unfold settled in ST; simpl in ST. inv ST; [ rewrite ghost_step_followed in GS | rewrite ghost_step_followed in GS
          | rewrite ghost_step_followed in GS | rewrite ghost_step_followed in GS
          | rewrite ghost_step_primitive in GS ].
- (* in a function's body *)
  match goal with X: agree _ _ |- _ => rename X into AG end.
  match goal with X: callers_owe _ _ _ _ |- _ => rename X into CO end.
  match goal with X: proceeds _ _ _ _ _ |- _ => rename X into PR end.
  match goal with X: walk _ _ _ _ _ _ _ _ = Fine |- _ => rename X into WK end.
  match goal with X: accounted _ _ _ _ |- _ => rename X into AC end.
  assert (AC0: accounted L B G (here (may_come s') (begun k f e m) E le D W)).
  { eapply accounted_imp; [exact AC | auto | ]. intros h b. eapply here_more; [exact CO | ]. intros K1 m1 _. eapply may_come_step; [exact STEP | ].
    intros (v1 & m2 & X1). discriminate X1. }
  clear AC. rename AC0 into AC.
  simpl learn. pose proof STEP as STEP'. destruct STEP as (OUT & VALUES & WAY & LOOSE).
  assert (LS: forall i, w = Some i -> exists t, loose_step ge (State f s0 k e le m) t s') by (intros i W1; apply LOOSE; congruence).
  inv OUT; try (match goal with X: ?z = _ \/ ?z = _ |- _ => destruct X; subst end); simpl in VALUES, WAY;
  simpl in WK; try discriminate WK.
  + (* assign *)
    apply MORE. simpl in GS. unfold bind, ret in GS.
    destruct (use_places _ _ L) as [[u L1] | ] eqn:U; inv GS.
    apply held_after_fine in WK. eapply settled_body with (d := d); eauto.
    eapply accounted_imp; [eapply accounted_uses; eauto | auto | ].
    intros h b X. eapply here_same; [ | exact X].
    intros M. rewrite <- (agree_assign_place _ _ _ _ _ _ AG).
    apply meets_assign.
    { intros h' HO. edestruct good_stored as (id & Y1 & _ & Y2); [exact GD | exact HO | eauto]. }
    apply meets_arrived.
    { intros i x y o W1 FO EX HI LO LE CO1. simpl in W1, HI, LO.
      destruct (LS _ ltac:(first [exact W1 | reflexivity])) as (t & LS1). unfold begun; try rewrite W1. eapply in_arrive; eauto. apply local_some in LO. intros N. apply AG in N. contradiction. }
    eapply meets_slots; [ | exact M]. intros l Y x I. simpl in I. destruct w as [i | ] eqn:W1; [ | contradiction].
    destruct (LS _ ltac:(first [exact W1 | reflexivity])) as (t & LS1). unfold begun in Y |- *; try rewrite W1 in Y |- *. eapply in_assign; eauto. intros z Z. simpl in Z. apply local_some in Z. intros N. apply AG in N. contradiction.
  + (* set *)
    destruct VALUES as (v & -> & CP). apply MORE. simpl in GS. unfold bind, ret in GS.
    destruct (use_places _ _ L) as [[u L1] | ] eqn:U; [ | discriminate GS].
    destruct (fetch E a L1) as [[oh L2] | ] eqn:FT; inv GS.
    apply held_after_fine in WK. eapply settled_body with (d := d); eauto.
    eapply accounted_imp; [eapply accounted_fetch; [eapply accounted_uses; eauto | exact FT] | auto | ].
    intros h b X. eapply here_same; [ | exact X]. intros M. eapply meets_set; eauto using fetched_keeps.
    eapply set_shown; [exact STEP' | | exact CP]. intros * EQ. inv EQ. reflexivity.
  + (* call *)
    destruct (callee sp e0 a) as [sg | ] eqn:CE.
    * (* to a primitive *)
      rewrite (agree_callee _ _ _ _ AG) in CE. rewrite CE.
      set (B1 := match filled_var (hidden_of sp f) pk sg e a al0 with
                 | Some (id, b) => mk_seen B (Some (id, b, Memory.Mem.nextblock m))
                 | None => mk_seen (forget sg E al0 L B) None end).
      assert (FL: forall b r, B1 b = Some r -> B b = Some r).
      { intros b r. unfold B1. destruct (filled_var _ _ _ _ _ _) as [[] | ]; [auto | apply forget_less]. }
      destruct (whole_effect (all_places f) E sg a al0 L) as [[[y E0] L1] | v0] eqn:WF.
      2: { exfalso. simpl in GS. rewrite CE in GS. unfold whole_effect, bind, ret in *.
           destruct (use_places _ _ L) as [[? ?] | ]; try discriminate.
           destruct (fetch_all _ _ _) as [[? ?] | ]; try discriminate.
           destruct (pass _ _ _) as [[? ?] | ]; try discriminate.
           destruct (produce _ _ _) as [[? ?] | ]; try discriminate.
           destruct (keep_given _ _ _ _ _ _) as [[? ?] | ]; discriminate. }
      erewrite ghost_call in GS by eauto. inv GS. cbn [fst snd] in *.
      destruct (whole_call _ _ _ _ _ _ _ _ _ WF) as (hl9 & L1 & CF & KG). clear WF.
      unfold enter; simpl. apply settled_primitive. simpl.
      assert (FA: fades L L').
      { assert (F: fading (call_effect E sg a al0)).
        { unfold call_effect. apply fading_bind; [apply fading_use_all | intros].
          apply fading_bind; [apply fading_fetch_all | intros].
          apply fading_bind; [apply fading_pass | intros; apply fading_produce]. }
        eapply fades_trans; [eapply F; eauto | exact (fading_keep_given _ _ _ _ _ _ _ _ KG)]. }
      match type of STEP' with told _ ?x => pose (s1 := x) end.
      assert (AC': accounted L' B1 (fun r => G r \/ handed sp
          (State f (Scall optid a al0) k e le m, mk_ghost (Followed E) fl al rs, L) r)
          (fun h b => here (may_come s1) (later_on (may_come s1) (Kcall optid f e le k) k f e) E0 le
                             (pay (sig_params sg) al0 (map_slots (untouched w al0) D)) W h b
                      \/ (gains sg = true /\ sig_result sg <> ROwned /\ y = Some h))).
      { intros b r X. assert (X': B b = Some r \/ Old b r) by (destruct X as [X | X]; auto). destruct (AC _ _ X') as [Y | [Y | (h & Y1 & Y2)]]; auto.
        - left. eapply released_fades; eauto.
        - destruct (call_owner _ _ _ _ _ _ _ _ _ CF Y1)
            as [Z | [[Z1 Z2] | [(Z1 & Z0 & h' & Z2 & Z3) | (hl0 & hl & L0 & L2 & i & h' & Z1 & Z2 & Z3 & Z4 & Z5 & Z6)]]].
          + left. eapply released_fades; [exact (fading_keep_given _ _ _ _ _ _ _ _ KG) | exact Z].
          + right; right. exists h; split; [eapply lasting_keep_given; [exact KG | exact Z1] | ]. left. eapply here_same; [ | exact Y2].
            intros M. eapply meets_env; [eapply keep_given_same; [exact KG | exact Z2] | ]. apply meets_pay; auto. eapply meets_slots; [ | exact M].
            intros l Y. eapply still_begun; eauto.
          + right; right. exists h'; split; [eapply lasting_keep_given; [exact KG | exact Z3] | auto].
          + right; left; right. econstructor; eauto. }
      destruct (sig_out sg) as [i | ] eqn:SO.
      { assert (EQ: E0 = E /\ L' = L1) by (unfold keep_given, keeper in KG; rewrite SO in KG; inv KG; auto).
        destruct EQ; subst E0 L'. clear KG.
        destruct (out_var e0 al0 i) as [id | ] eqn:OV.
        2: { rewrite (agree_out_var _ _ _ _ AG) in OV. unfold deliver. rewrite SO, OV. simpl.
             assert (WK': receive optid false (Scall optid a al0) (pay (sig_params sg) al0 (map_slots (untouched w al0) D)) K = Fine
                          /\ forall n, sig_result sg <> RMoveOf n)
               by (destruct (sig_result sg); [ | | discriminate | ]; split; auto; intros; discriminate).
             assert (NF: filling B1 = None).
             { unfold B1, filled_var. destruct a; auto. rewrite SO. destruct (sig_result sg); auto.
               destruct (pk i0); auto. rewrite OV. auto. }
             destruct WK' as [WK' NM]. eapply in_first; eauto; [discriminate | | unfold arriving; intros; congruence].
             eapply accounted_imp; [exact AC' | auto | ]. intros h b [X | (GN & NO & _)]; [left; exact X | ].
             exfalso. unfold gains in GN. destruct (sig_result sg); try discriminate; congruence. }
        rewrite (agree_out_var _ _ _ _ AG) in OV.
        apply held_after_fine in WK. unfold deliver. rewrite SO, OV. simpl.
        eapply in_first; eauto; [discriminate | | ].
        2: { intros id0 b nb h X Y. unfold B1, filled_var in X.
             destruct a; try discriminate X. rewrite SO in X. destruct (sig_result sg) eqn:SR; try discriminate X.
             destruct (pk i0); [ | discriminate X]. rewrite OV in X. destruct (e!id) as [[b1 ty1] | ] eqn:EB; [ | discriminate X].
             destruct (hidden_of sp f id) eqn:HI; [ | discriminate X].
             inv X. unfold call_effect, bind in CF.
             destruct (use_places _ _ L) as [[? ?] | ]; try discriminate CF.
             destruct (fetch_all _ _ _) as [[? ?] | ]; try discriminate CF.
             destruct (pass _ _ _) as [[? L3] | ]; try discriminate CF. rewrite SR in CF. simpl in CF.
             destruct (acquire_owner _ _ _ CF) as (h1 & -> & OW). simpl in Y. rewrite PTree.gss in Y. inv Y.
             split; auto. split; auto. exists ty1. split; auto.
                          unfold arrives, gains. rewrite SR. simpl hid. simpl sight. cbv zeta.
             destruct w as [wi | ] eqn:W1; [ | left; eexists; split; [left; reflexivity | auto]].
             destruct (pointer_slot _ _) as [o1 | ] eqn:OP; [ | left; eexists; split; [left; reflexivity | auto]].
             destruct (Nat.ltb _ _) eqn:LT; [ | left; eexists; split; [left; reflexivity | auto]]. rewrite HI. simpl andb. cbv iota.
             apply Nat.ltb_lt in LT.
             assert (ty1 = filled_type al0 i).
             { destruct VALUES as (tys & ty2 & cc & tl & CFU & _). destruct (LS _ ltac:(first [exact W1 | reflexivity])) as (t0 & LS1).
               destruct (filled_local _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ LS1 CFU OV) as (b2 & EB2); [ | congruence].
               rewrite <- (arg_types_of _ _ _ _ CFU). exact LT. }
             subst ty1.
             destruct (match t with Tfunction _ _ _ => leaves_there wi i0 o1 al0 i | _ => false end) eqn:LN; [right | left].
             - exists wi, o1. split; auto. split; auto. intros m1 c RT. destruct t; try discriminate LN. destruct (LS _ ltac:(first [exact W1 | reflexivity])) as (t0' & LS1). unfold may_come in RT. try rewrite W1 in RT. eapply in_nothing; eauto.
             - eexists; split; [left; reflexivity | ]. simpl. split; auto. split; auto. right. eauto 6. }
        eapply accounted_imp; [exact AC' | auto | ]. intros h b [X | (GN & NO & ->)]; left.
        - eapply here_same; [ | exact X]. intros M.
          assert (M': meets (later_on (may_come s1) (Kcall optid f e le k) k f e) (set_var id y E) le
                        (without (PVar id) (pay (sig_params sg) al0 (map_slots (untouched w al0) D))) h b).
          { eapply meets_map; eauto.
            2: { intros l Z q I. apply in_remove in I. destruct I as [I N]. apply Z in I. destruct q as [i1 | i1]; simpl in *; auto.
                 destruct y; simpl; rewrite ?PTree.gso, ?PTree.gro; auto; congruence. }
            intros l Z q I. apply in_remove in I. destruct I.
            apply held_var; auto. }
          destruct M' as (d0 & I & Z). exists d0. split; auto. apply in_app_iff; auto.
        - left. exists (owes_by (PVar id) (From (Scall optid a al0))). split.
          + apply in_app_iff. left. unfold arrives. rewrite GN. destruct (sig_result sg); try (left; reflexivity). congruence.
          + split; [ | split; intros ? []]. intros q [<- | []]. apply held_var_new. }
      { unfold deliver. rewrite SO. simpl. eapply in_first; eauto.
        - intros h r -> O. eapply result_owner; eauto. eapply keep_given_owners; [exact KG | exact O].
        - eapply accounted_imp; [exact AC' | auto | ]. intros h b [X | (_ & _ & X)]; auto.
        - intros id0 b nb h X. exfalso. unfold B1, filled_var in X.
          destruct a; try discriminate X. rewrite SO in X. discriminate X. }
    * (* to a function with a claim *)
      rewrite (agree_callee _ _ _ _ AG) in CE. rewrite CE.
      assert (CALL: exists fc sg, fd = Internal fc
        /\ walk_claim w sp cl (pointed cl p) fc sg = Fine
        /\ length (sig_params sg) = length (fn_params fc)
        /\ exists K', proceeds (setting_of f e0 own) k K' Kb Kc
        /\ receive optid (gains sg) (Scall optid a al0)
             (map_slots (untouched w al0) (pay_exact w (sig_params sg) al0 (arg_types a) D)) K' = Fine).
      { destruct (callee cl e0 a) as [sg | ] eqn:CC.
        - rewrite (agree_callee _ _ _ _ AG) in CC.
          destruct (is_function a) eqn:IF; try discriminate WK.
          match goal with Y: Outline.names _ _ a _, Z: Genv.find_funct _ _ = _ |- _ =>
            destruct (claim_walked _ _ _ _ _ CC IF Y Z) as (fc & -> & CF & LN) end. eauto 8.
        - destruct (through a) as [ty | ] eqn:TH; [ | discriminate WK].
          destruct (pointed cl p ty) as [sgs | ] eqn:PT; [ | discriminate WK].
          match goal with X: classify_fun _ = _, Y: type_of_fundef _ = _, Z: Genv.find_funct _ _ = _ |- _ =>
            destruct (reached _ _ _ _ CL _ _ _ _ _ _ _ _ TH PT X Y Z)
              as (id & fc & sg & -> & DM & C & I) end.
          destruct (walked _ _ _ DM C) as [W1 W2].
          apply meet_after_fine in WK. destruct WK as (q' & K' & WK & BR).
          exists fc, sg. split; auto. split; auto. split; auto. exists K'.
          split; [eapply proceeds_meet; eauto | exact (all_fine_each _ _ _ WK _ I)]. }
      destruct CALL as (fc & sg & -> & CF & LN & K' & PR' & RC). apply MORE.
      destruct (use_places E (uses false a ++ flat_map (uses false) al0) L) as [[[] L1] | ] eqn:U.
      2: { exfalso. simpl in GS. unfold bind in GS. rewrite U in GS. discriminate. }
      destruct (fetch_all E al0 L1) as [[hl0 L2] | ] eqn:FT.
      2: { exfalso. simpl in GS. unfold bind in GS. rewrite U, FT in GS. discriminate. }
      erewrite ghost_follow in GS by (eauto; unfold bind; rewrite U; exact FT). inv GS.
      unfold enter; simpl. eapply settled_call with (own := gains sg); eauto.
      { econstructor; eauto. }
      eapply accounted_imp; [eapply accounted_fetches; [eapply accounted_uses; eauto | exact FT] | auto | ].
      intros h b [X | X].
      { destruct (args_shown _ _ _ _ _ _ _ _ _ _ _ _ STEP') as (tys & ty2 & cc & CFU & TK).
        rewrite (arg_types_of _ _ _ _ CFU) in RC |- *.
        destruct (meets_pay_exact _ _ _ _ _ _ _ _ _ _ TK (sig_params sg) _ X) as [Y | Y].
        { left. do 4 eexists. split; [left; reflexivity | ]. eapply meets_slots; [ | exact Y]. intros l Y1. eapply still_begun; eauto. }
        right. eapply passed_more; [eapply fetched_args; exact FT | exact Y]. }
      { left. apply somewhere_tail; auto. }
  + (* sequence *)
    apply MORE. inv GS. eapply settled_body; eauto. constructor; eauto.
  + (* skip; next statement *)
    apply MORE. inv GS. apply proceeds_seq_inv in PR. destruct PR as (d1 & q1 & K' & PR & BR).
    destruct (BR _ WK) as (D' & WK' & MV). eapply settled_body; eauto using accounted_moves.
  + (* continue in a sequence *)
    apply MORE. inv GS. apply proceeds_seq_inv in PR. destruct PR as (d1 & q1 & K' & PR & _).
    eapply settled_body with (d := d); eauto.
  + (* break in a sequence *)
    apply MORE. inv GS. apply proceeds_seq_inv in PR. destruct PR as (d1 & q1 & K' & PR & _).
    eapply settled_body with (d := d); eauto.
  + (* if *)
    match goal with |- context [if ?c then _ else _] => rename c into b9 end. destruct WAY as (b & EQ & NN & EV & KN). rewrite EQ in *. apply MORE. simpl in GS. unfold bind, ret in GS.
    destruct (use_places _ _ L) as [[u L1] | ] eqn:U; inv GS.
    apply meet_after_fine in WK. destruct WK as (q' & K' & WK & BR).
    apply also_fine in WK. destruct WK as [WK1 WK2].
    assert (AC': accounted L' B G (here (may_come (State f (if b then s1 else s2) k e le m)) (begun k f e m) E le (given (prog_comp_env p) w (is_local e0) b a D) W)).
    { eapply accounted_uses; [ | eauto]. eapply accounted_known; [exact AC | ].
      intros h b0 r0 Bb OW X. eapply here_same; [ | exact X]. eapply meets_given; eauto.
      { intros x LO N. apply local_some in LO. apply AG in N. contradiction. }
      2: { intros W1 y NS. unfold begun. try rewrite W1. apply KN. exact NS. }
      intros i W1. split; [destruct EV as (v & EV1 & EV2); [congruence | ]; exists v; split; eassumption | ]. split; [exact (in_layout _ _ _ _ (IN _ W1)) | ]. split; [intros y Y; unfold begun in Y; try rewrite W1 in Y; destruct Y as (_ & b1 & ty1 & o1 & Y1 & Y2 & Y3); eauto 9 | ].
      destruct Bb as [Bb | Bb]; [ | apply OLD in Bb; congruence]. intros o CO1. eapply (in_apart _ _ _ _ (IN _ W1)); eauto. }
    assert (PR': proceeds (setting_of f e0 own) k K' Kb Kc) by (eapply proceeds_meet; eauto).
    destruct b; eapply settled_body with (d := d) (K := K'); eauto.
  + (* loop: enter the body from the invariant *)
    apply MORE. inv GS. apply meet_after_fine in WK. destruct WK as (q' & K' & WK & BR).
    apply search_fine in WK. destruct WK as (I & CV & WK).
    assert (PR': proceeds (setting_of f e0 own) k K' Kb Kc) by (eapply proceeds_meet; eauto).
    eapply settled_body with (d := S d) (D := I); eauto.
    econstructor; eauto.
    eapply accounted_imp; [exact AC | auto | ].
    intros h b X. eapply here_same; [ | exact X]. apply meets_covered; auto.
  + (* end of the body *)
    apply MORE. inv GS. apply proceeds_loop1_inv in PR.
    destruct PR as (d1 & Kb' & Kc' & I & PR & LF & BR & ->). destruct (BR _ WK) as (D' & WK' & MV).
    eapply settled_body with (d := S d1); eauto using accounted_moves. econstructor; eauto.
  + (* continue *)
    apply MORE. inv GS. apply proceeds_loop1_inv in PR.
    destruct PR as (d1 & Kb' & Kc' & I & PR & LF & BR & ->).
    eapply settled_body with (d := S d1); eauto. econstructor; eauto.
  + (* break out of the body *)
    apply MORE. inv GS. apply proceeds_loop1_inv in PR.
    destruct PR as (d1 & Kb' & Kc' & I & PR & _). eapply settled_body with (d := d); eauto.
  + (* back to the loop head *)
    apply MORE. inv GS. apply proceeds_loop2_inv in PR.
    destruct PR as (d1 & Kb' & Kc' & I & PR & LF & BR & ->). destruct (BR _ WK) as (D' & WK' & MV).
    unfold head in WK'. destruct (covered D' I) eqn:CV; [ | discriminate].
    eapply settled_loop; eauto. eapply accounted_imp; [exact AC | auto | ].
    intros h b X. eapply here_same; [ | exact X]. intros M. eapply meets_covered; eauto.
  + (* break out of the increment *)
    apply MORE. inv GS. apply proceeds_loop2_inv in PR.
    destruct PR as (d1 & Kb' & Kc' & I & PR & _). eapply settled_body with (d := d); eauto.
  + (* return without a value *)
    apply MORE. inv GS. destruct own as [own x]. pose proof (stays_none _ _ _ _ _ _ _ CO LAST) as ->.
    simpl in WK. apply nothing_owed_nil in WK. unfold left_behind in WK. simpl in WK. subst D.
    eapply settled_return; eauto. eapply accounted_imp; [exact AC | auto | ].
    intros h b X. left. eapply no_debts; eauto.
  + (* return with a value *)
    apply MORE. simpl in GS. unfold bind, ret in GS.
    destruct (use_places _ _ L) as [[u L1] | ] eqn:U; [ | discriminate GS].
    destruct (fetch E a L1) as [[oh L2] | ] eqn:FT; inv GS.
    destruct own as [own x]. pose proof (stays_none _ _ _ _ _ _ _ CO LAST) as ->. simpl in VALUES.
    apply nothing_owed_nil in WK. unfold left_behind in WK. simpl in WK.
    eapply settled_return; eauto.
    eapply accounted_imp; [eapply accounted_fetch; [eapply accounted_uses; eauto | exact FT] | auto | ].
    intros h b [X | X]; [ | left; auto].
    right. unfold returned_debts in WK. simpl in WK.
    destruct own; simpl in WK; [ | subst; destruct X as (? & [] & _)].
    destruct (is_pointer (fn_return f)) eqn:PT; [ | subst; destruct X as (? & [] & _)].
    destruct X as (d0 & I & X & Y & _). destruct (carries w a d0) eqn:A.
    * destruct (carried_value _ _ _ _ _ _ _ _ _ _ (return_shown _ _ _ _ _ _ _ _ _ STEP' PT) A X Y) as (HO & V). split; auto.
      split; [exact (fetched_keeps _ _ _ _ _ _ FT HO) | exact V].
    * exfalso. assert (Z: In d0 (hand_on w a D)) by (apply filter_In; rewrite A; auto). rewrite WK in Z. contradiction.
  + (* end of the function *)
    apply MORE. inv GS. match goal with X: is_call_cont _ |- _ => rename X into IC end.
    destruct (proceeds_end_inv _ _ _ _ _ PR IC) as (BR & _). rewrite <- (call_cont_id _ IC) in LAST.
    destruct own as [own x]. pose proof (stays_none _ _ _ _ _ _ _ CO LAST) as ->.
    destruct (BR _ WK) as (D' & WK' & MV). rewrite (call_cont_id _ IC) in CO.
    apply nothing_owed_nil in WK'. subst D'. apply (accounted_moves _ _ _ _ _ _ _ _ nil) in AC; [ | exact MV].
    eapply settled_return; eauto. eapply accounted_imp; [exact AC | auto | ].
    intros h b X. left. eapply no_debts; eauto.
  + (* switch *)
    apply MORE. simpl in GS. unfold bind, ret in GS.
    destruct (use_places _ _ L) as [[u L1] | ] eqn:U; inv GS.
    apply meet_after_fine in WK. destruct WK as (q' & K' & WK & BR).
    assert (PR': proceeds (setting_of f e0 own) (Kswitch k) K' K' Kc)
      by (eapply proceeds_switch, proceeds_meet; eauto).
    eapply settled_body with (d := d) (K := K') (Kb := K');
      [ .. | eapply walk_entries_fine; exact WK | ]; eauto.
    eapply accounted_imp; [eapply accounted_uses; eauto | auto | auto].
  + (* end of the switch *)
    apply MORE. inv GS. apply proceeds_switch_inv in PR. destruct PR as (Kb' & PR & BR).
    destruct (BR _ WK) as (D' & WK' & MV). eapply settled_body with (d := d); eauto using accounted_moves.
  + (* break out of the switch *)
    apply MORE. inv GS. apply proceeds_switch_inv in PR. destruct PR as (Kb' & PR & BR).
    eapply settled_body with (d := d); eauto.
  + (* continue in a switch *)
    apply MORE. inv GS. apply proceeds_switch_inv in PR. destruct PR as (Kb' & PR & BR).
    eapply settled_body with (d := d); eauto.
- (* at a loop head, in the invariant *)
  match goal with X: accounted _ _ _ _, Y: callers_owe _ _ _ _ |- _ => rename X into AC; rename Y into CO end.
  assert (AC0: accounted L B G (here (may_come s') (begun k f e m) E le I W)).
  { eapply accounted_imp; [exact AC | auto | ]. intros h b. eapply here_more; [exact CO | ]. intros K1 m1 _. eapply may_come_step; [exact STEP | ].
    intros (v1 & m2 & X1). discriminate X1. }
  clear AC. rename AC0 into AC.
  apply MORE. destruct STEP as (OUT & _). inv OUT; try (match goal with X: ?z = _ \/ ?z = _ |- _ => destruct X; discriminate end).
  inv GS. eapply settled_body; eauto. econstructor; eauto.
- (* entering a function *)
  match goal with X: accounted _ _ _ _, Y: callers_owe _ _ _ _ |- _ => rename X into AC; rename Y into CO end.
  assert (AC0: accounted L B G (fun h b => somewhere (may_come s') W h b \/ passed ml al vargs h b)).
  { eapply accounted_imp; [exact AC | auto | ]. intros h b [X | X]; [left | right; exact X]. eapply somewhere_more; [exact CO | | exact X].
    intros K1 m1 _. eapply may_come_step; [exact STEP | ]. intros (v1 & m2 & X1). discriminate X1. }
  clear AC. rename AC0 into AC.
  apply MORE. destruct STEP as (OUT & _). inv OUT. inv GS.
  match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end.
  match goal with X: is_call_cont _ |- _ => rename X into IC end.
  eapply settled_body with (e0 := locals (fn_vars f) empty_env); eauto.
  + eapply agree_alloc; eauto. intro; tauto.
  + rewrite call_cont_id; eauto.
  + apply proceeds_end; auto.
  + match goal with X: walk_body _ _ _ _ _ _ _ = Fine |- _ => exact X end.
  + eapply accounted_imp; [eassumption | auto | ]. intros h b [X | X].
    * right; auto.
    * left. eapply meets_inherited; eauto.
- (* returning from a function *)
  apply MORE. pose proof STEP as STEP'. destruct STEP as (OUT & _). inv OUT. inv GS. match goal with X: callers_owe _ _ _ _ |- _ => inv X end.
  { exfalso. match goal with X: Base = _ |- _ => eapply NB; rewrite X; reflexivity
      | X: _ = Base |- _ => eapply NB; rewrite <- X; reflexivity end. }
  unfold leave; simpl. eapply settled_after_call; eauto.
  match goal with X: callers_owe _ (call_cont k0) _ _ |- _ => rename X into CO end.
  eapply accounted_imp; [eassumption | auto | ]. intros h b [X | X]; [left | right; exact X].
  apply (here_again _ _ _ _ _ _ m) in X; [ | apply comes_now]. eapply here_more; [exact CO | | exact X].
  intros K1 m1 LE. eapply may_come_step; [exact STEP' | ]. intros (v1 & m2 & X1). inv X1. simpl in LE. pose proof (call_cont_depth k0). lia.
- (* inside a primitive *)
  match goal with X: in_primitive _ _ _ _ _ _ |- _ => rename X into N end.
  assert (SAME: L' = L) by (inv GS; auto). subst L'.
  assert (NOT: (forall v k m, s <> Returnstate v k m) -> learn pk sp (s, mk_ghost (Primitive r) fl al rs, L) B = B).
  { intros X. destruct s as [f0 s0 k0 e0 le0 m0 | | ]; [destruct s0; auto | auto | exfalso; eapply X; reflexivity]. }
  pose proof STEP as STEP'. destruct STEP as (OUT & _).
  inv OUT; try (match goal with X: ?z = _ \/ ?z = _ |- _ => destruct X; subst end);
  try (rewrite NOT by discriminate; apply MORE);
  simpl in GS; inv GS; simpl in N;
  try (match type of STEP' with told _ ?s1 => match type of N with in_primitive _ _ _ _ ?k1 ?fl1 =>
         assert (N': in_primitive (may_come s1) L B G k1 fl1)
           by (eapply in_primitive_goes; [exact N | exact STEP' | intros; discriminate | auto]) end end);
  try (apply settled_primitive; simpl; exact N').
  + (* call *)
    unfold enter; simpl. apply settled_primitive. simpl. apply in_nested; auto.
  + (* return without a value *)
    apply settled_primitive; simpl. rewrite call_cont_idem. exact N'.
  + (* return with a value *)
    apply settled_primitive; simpl. rewrite call_cont_idem. exact N'.
  + (* goto *)
    apply settled_primitive; simpl.
    match goal with X: find_label _ _ _ = _ |- _ => apply find_label_call_cont in X;
      rewrite X, call_cont_idem end. exact N'.
  + (* return to the caller *)
    inv N; unfold leave; simpl.
    * eapply settled_after_call; eauto.
      match goal with X: accounted _ _ _ _ |- _ => rename X into AC end.
      match goal with X: forall h r, _ -> _ -> own = true |- _ => rename X into OW end.
      assert (KEPT: forall b r0, B b = Some r0 \/ Old b r0 -> released L r0
        \/ (G r0 \/ handed sp (Returnstate v (Kcall optid f e le k) m,
                       mk_ghost (Primitive r) (Followed E :: fl0) al rs, L) r0)
        \/ exists h, owner L h r0 /\ (here (may_come (State f Sskip k e (set_opttemp optid v le) m)) (begun k f e m) E le D W h b
             \/ (own = true /\ r = Some h /\ exists o, v = Vptr b o /\ provided b o))).
      { intros b r0 X. destruct (AC _ _ X) as [Y | [Y | (h & Y1 & [Y2 | ->])]]; eauto 6.
        { right; right. exists h; split; auto. left.
          match goal with X: callers_owe _ (call_cont k) _ _ |- _ => rename X into CO end.
          eapply here_more; [exact CO | | eapply here_same; [ | exact Y2]; apply meets_same; intros x Z; apply Z; apply comes_now].
          intros K1 m1 LE. eapply may_come_step; [exact STEP' | ]. intros (v1 & m2 & X1). inv X1. simpl in LE. pose proof (call_cont_depth k). lia. }
        right; right. exists h; split; auto. right. split; eauto. split; auto.
        assert (V: exists o, v = Vptr b o) by (destruct X as [X | X]; [eapply GB | eapply GO]; eassumption). destruct V as (o & ->). exists o. split; auto. left. do 10 eexists. split; [exact OB | exact Y1]. }
      match goal with X: arriving _ _ _ _ _ _ _ |- _ => rename X into ARV end.
      destruct (filling B) as [[[id1 b1] nb1] | ] eqn:FB.
      { simpl. destruct ((pvars E)!id1) as [h1 | ] eqn:PV; [ | exact KEPT].
        destruct (ARV _ _ _ _ eq_refl PV) as (OW1 & HI & ty & EB & Q).
        intros c r0 [X | X]; [ | apply KEPT; auto]. simpl in X. destruct (ptr_in_dec m b1 c) as [PI | PI] eqn:PD.
        2: { unfold relabel in X. rewrite PD in X. apply KEPT; left; exact X. }
        assert (Z: r0 = h1).
        { unfold relabel in X. rewrite PD in X. destruct (plt _ _); [destruct (B c); [ | discriminate X] | ]; congruence. }
        subst r0.
        assert (FI: forall i d1, w = Some i -> pointer_slot (layout i) ty = Some d1 -> begun k f e m (id1, d1) c).
        { intros i d1 W1 OP. unfold begun. try rewrite W1. eapply (in_fill _ _ _ _ (IN _ W1)); eauto. }
        right; right. exists h1. split; auto. left. left.
        destruct Q as [(d & ID & NM & HN & ST1) | (i & o1 & W1 & OP & NO)].
        - exists d. split; auto. rewrite NM. split; [intros q [<- | []]; split; auto | ].
          split; [ | rewrite HN; intros ? []]. intros x I. destruct ST1 as [ST1 | (o1 & ST1 & i & W1 & OP)]; rewrite ST1 in I; [contradiction | ].
          destruct I as [<- | []]. eauto.
        - exfalso. eapply NO; [unfold may_come; try rewrite W1; exists v; constructor | pose proof (FI _ _ W1 OP) as FB1; unfold begun in FB1; try rewrite W1 in FB1; exact FB1]. }
      intros b r0 [X | X]; [ | apply KEPT; auto]. simpl in X. unfold learned in X.
      destruct v; try (apply KEPT; left; exact X). destruct r as [h | ]; try (apply KEPT; left; exact X).
      destruct (acquired L h) eqn:AQ; try (apply KEPT; left; exact X).
      destruct (eq_block b b0); [ | apply KEPT; left; exact X]. inv X.
      unfold acquired in AQ. destruct ((handles (ClightMonitor.own L))!r0) as [[r1 | | | ] | ] eqn:H0; try discriminate.
      apply proj_sumbool_true in AQ. subst r1.
      right; right. exists r0; split; auto. right.
      split; [ | split; auto; eexists; split; [reflexivity | left; do 10 eexists; split; [exact OB | exact H0]]].
      eapply OW; [reflexivity | exact H0].
    * apply settled_primitive; simpl. eapply in_primitive_goes; [eassumption | exact STEP' | | auto].
      intros v0 m0 K0 X. inv X. simpl.
      match goal with |- context [call_cont ?x] => pose proof (call_cont_depth x) end. lia.
Unshelve. all: exact true.
Qed.

(** The function that the run starts with is the last to return: only then the continuation is [Base]. *)

Lemma callers_deeper: forall own k fl W, callers_owe own k fl W ->
  (depth Base <= depth k)%nat /\ (k = Base -> fl = nil /\ W = nil /\ own = Own).
Proof.
  induction 1; [split; [lia | auto] | ].
  destruct IHcallers_owe as [DP _]. pose proof (call_cont_depth k). simpl. split; [lia | ].
  intros EQ. rewrite <- EQ in DP. simpl in DP. lia.
Qed.

Lemma primitive_deeper: forall T L B G k fl, in_primitive T L B G k fl -> (depth Base < depth k)%nat.
Proof.
  induction 1; pose proof (call_cont_depth k); simpl.
- match goal with X: callers_owe _ _ _ _ |- _ => apply callers_deeper in X; destruct X end. lia.
- lia.
Qed.

Lemma settled_end: forall B G v m g L b r, settled B G (Returnstate v Base m, g, L) -> is_call_cont Base -> B b = Some r \/ Old b r ->
  released L r \/ G r \/ (fst Own = true /\ exists h o, result g = Some h /\ owner L h r /\ v = Vptr b o).
Proof.
  unfold settled; intros * ST KC X. simpl in ST. inv ST.
- match goal with Y: callers_owe _ _ _ _ |- _ => apply callers_deeper in Y; destruct Y as [_ Y]; destruct (Y eq_refl) as (-> & -> & EO); rewrite <- EO end.
  match goal with Y: accounted _ _ _ _ |- _ =>
    destruct (Y _ _ X) as [Z | [Z | (h & OW & [(K0 & E0 & le & D & [] & _) | (Z & RS & o & V & _)])]]; auto end.
  right; right. split; auto. exists h, o. simpl. auto.
- match goal with Y: in_primitive _ _ _ _ _ _ |- _ => apply primitive_deeper in Y; simpl in Y end.
  rewrite call_cont_id in *; auto. lia.
Qed.

(** Just before the last function returns: all that is left is in the variables that may keep it. *)

Lemma paid_all_nil: forall l D d, fold_right (fun x => paid (PVar x)) D l = nil -> In d D -> exists x, In x l /\ stands (PVar x) d = true.
Proof using.
  intros l D d SE I. destruct (existsb (fun x => stands (PVar x) d) l) eqn:A.
- apply existsb_exists in A. destruct A as (x & I1 & A). eauto.
- exfalso. assert (X: In d (fold_right (fun x => paid (PVar x)) D l)).
  { clear SE. induction l as [ | x l IH]; [exact I | ]. simpl in A |- *. apply orb_false_iff in A. destruct A as [A1 A2]. apply filter_In. rewrite A1. auto. }
  rewrite SE in X. contradiction.
Qed.

Lemma settled_last: forall B G s g L v m b r, settled B G (s, g, L) -> outline ge s (Returnstate v Base m) ->
  is_call_cont Base -> (forall v' m', s <> Returnstate v' Base m') -> fst Own = false -> B b = Some r \/ Old b r ->
  released L r \/ G r \/ exists x E h, In x (snd Own) /\ current g = Followed E /\ lookup E (PVar x) = Some h /\ owner L h r.
Proof using.
  intros * ST OUT KC NB FO X.
  assert (KEEP: forall f e e1 own D os E le m0 k0 W h, callers_owe own Base nil W \/ (own = Own /\ W = nil) ->
    nothing_owed os (left_behind (setting_of f e own) D) = Fine -> current g = Followed E ->
    forall T, here T (begun k0 f e1 m0) E le D W h b -> owner L h r ->
    exists x E h, In x (snd Own) /\ current g = Followed E /\ lookup E (PVar x) = Some h /\ owner L h r).
  { intros * CO NO CG T H OW. assert (E1: own = Own /\ W = nil).
    { destruct CO as [CO | CO]; auto. apply callers_deeper in CO. destruct CO as [_ CO]. destruct (CO eq_refl) as (_ & Y & Z); auto. }
    destruct E1; subst own W.
    destruct H as [(d & I & Y) | (? & ? & ? & ? & [] & _)]. apply nothing_owed_nil in NO. unfold left_behind in NO. simpl in NO.
    destruct (paid_all_nil _ _ _ NO I) as (x & I1 & I2). exists x, E, h. repeat split; auto. eapply stands_in; eauto. }
  unfold settled in ST; simpl in ST. inv ST; try (inv OUT; fail).
- match goal with Y: callers_owe _ _ _ _ |- _ => rename Y into CO end.
  match goal with Y: walk _ _ _ _ _ _ _ _ = Fine |- _ => rename Y into WK end.
  match goal with Y: accounted _ _ _ _ |- _ => destruct (Y _ _ X) as [Z | [Z | (h & OW & Z)]]; auto end. right; right.
  inv OUT; simpl in WK.
  + assert (EB: call_cont k = Base) by assumption.
    rewrite EB in CO. pose proof (callers_deeper _ _ _ _ CO) as [_ Y]. destruct (Y eq_refl) as (F1 & F2 & F3). subst fl. eapply KEEP; [left; exact CO | exact WK | reflexivity | exact Z | exact OW].
  + assert (EB: call_cont k = Base) by assumption.
    rewrite EB in CO. pose proof (callers_deeper _ _ _ _ CO) as [_ Y]. destruct (Y eq_refl) as (F1 & F2 & F3).
    unfold returned_debts in WK. simpl in WK. subst own; rewrite FO in WK. simpl in WK. subst fl. eapply KEEP; [left; exact CO | exact WK | reflexivity | exact Z | exact OW].
  + rewrite (call_cont_id _ KC) in CO. pose proof (callers_deeper _ _ _ _ CO) as [_ Y]. destruct (Y eq_refl) as (F1 & F2 & F3).
    match goal with Y: proceeds _ _ _ _ _ |- _ => destruct (proceeds_end_inv _ _ _ _ _ Y KC) as (BR & _) end.
    destruct (BR _ WK) as (I & NO & MV). apply nothing_owed_nil in NO. subst I. subst W.
    destruct Z as [Z | (? & ? & ? & ? & [] & _)]. apply MV in Z. destruct Z as (? & [] & _).
- match goal with Y: in_primitive _ _ _ _ _ _ |- _ => apply primitive_deeper in Y end.
  exfalso. inv OUT; simpl in *; try congruence; try (rewrite call_cont_id in *; auto; lia).
  all: try (match goal with Y: call_cont _ = Base, D: (_ < depth (call_cont _))%nat |- _ => rewrite Y in D; lia end).
Qed.

End SOUNDNESS.

(** ** For a whole program *)

Section PROGRAM.

Variables (sp cl: spec) (p: program).
Hypothesis CK: check cl sp p = true.
Variable w: option insight.
Hypothesis NL: no_leaks w sp cl p = true.
Variable pk: ident -> bool.
Hypothesis GB: gives_back pk sp p.
Hypothesis IN: forall i, w = Some i -> informed sp p (observed pk sp p) i.

Local Notation settled := (settled Kstop (false, nil) sp cl p w (observed pk sp p) (fun _ _ => False) nowhere).

Lemma giving_settled: forall ms B G, observed_giving pk sp p ms B G ->
  good max_iterations sp cl p ms /\ settled B G ms.
Proof.
  pose proof CK as CK'. unfold check in CK'. apply andb_true_iff in CK'. destruct CK' as [CL CM].
  pose proof NL as NL'. unfold no_leaks in NL'. apply andb_true_iff in NL'. destruct NL' as [NF NM].
  induction 1.
- inv H. assert (D: (prog_defmap p)!(prog_main p) = Some (Gfun f)).
  { apply Genv.find_def_symbol. exists b; split; auto.
    apply Genv.find_funct_ptr_iff; auto. }
  rewrite D in CM, NM. destruct f as [f | ]; try discriminate.
  unfold check_function in CM. apply passes_pass in CM. split.
  + eapply good_call with (i := false) (C := no_context) (R := fun _ _ => Pass) (lp := nil); eauto.
    exact I. constructor. apply rel_init.
  + eapply settled_call with (own := false) (ml := nil) (W := nil).
    * exact I.
    * constructor.
    * unfold walk_main in NM. destruct (walk_body _ _ _ _ _ _); auto; discriminate.
    * match goal with X: type_of_fundef _ = _ |- _ =>
        simpl in X; unfold type_of_function in X; destruct (fn_params f) as [ | [? ?] ?]; auto;
        discriminate X end.
    * intros b0 r [X | []]. discriminate X.
- destruct IHobserved_giving as [GD ST]. split; [eapply good_step; eauto | ].
  match goal with X: mstep _ _ _ _ _ |- _ => inv X end.
  eapply settled_step with (sees := observed pk sp p); eauto using giving_observed, loose_told; try (intros ? ? X; case X; fail); try apply no_old.
  intros v m E. subst. match goal with X: loose_step _ _ _ _ |- _ => inv_loose X end.
Qed.

(** When [main] returns, the resource of every block that a primitive returned as a new
  resource has been released, or given to a primitive that keeps it. *)

Theorem nothing_leaks: forall v m g L B G b r,
  observed_giving pk sp p (Returnstate v Kstop m, g, L) B G -> B b = Some r ->
  released L r \/ G r.
Proof.
  intros * O X. destruct (giving_settled _ _ _ O) as [_ ST].
  edestruct settled_end as [Z | [Z | (Z & _)]]; [exact ST | exact I | left; exact X | auto | auto | discriminate Z].
Qed.

End PROGRAM.

(** ** For one call

  The same for any call of a function that is checked with [check_own] and [walk_own], whatever its arguments and the memory are.
  [own_giving] is like [observed_giving], for runs that start at such a call: [B] maps the blocks that primitives
  returned as new resources during the call. *)

Definition own_start_of (f: function) (vargs: list val) (k: cont) (m: mem) : mstate :=
  (Callstate (Internal f) vargs k m, mk_ghost (Followed penv_empty) nil (map (fun _ => None) (fn_params f)) None, ledger_init).

Inductive own_giving (pk: ident -> bool) (sp: spec) (p: program) (f: function) (k: cont) :
    mstate -> seen -> (resource -> Prop) -> Prop :=
  | own_giving_start: forall vargs m,
      own_giving pk sp p f k (own_start_of f vargs k m) unseen (fun _ => False)
  | own_giving_step: forall ms B G t ms',
      own_giving pk sp p f k ms B G -> (forall v m, fst (fst ms) <> Returnstate v k m) ->
      mstep sp (globalenv p) ms t ms' ->
      own_giving pk sp p f k ms' (learn pk sp ms B) (fun r => G r \/ handed sp ms r).

Definition own_sees (pk: ident -> bool) (sp: spec) (p: program) (f: function) (k: cont) (ms: mstate) (B: seen) : Prop :=
  exists G, own_giving pk sp p f k ms B G.

(** Every run of the call is observed. *)

Lemma own_run_giving: forall pk sp p f k vargs m ms,
  own_run sp (globalenv p) k (own_start_of f vargs k m) ms -> exists B G, own_giving pk sp p f k ms B G.
Proof.
  induction 1.
- do 2 eexists. apply own_giving_start.
- destruct IHown_run as (B & G & O). do 2 eexists. eapply own_giving_step; eauto.
Qed.

Definition may_own (sg: fsig) : bool := match own_result sg with ROwned => true | _ => false end.

Lemma inherits_nothing: forall ps, inherited (map (fun _: ident * type => PIgnore) ps) ps = nil.
Proof. induction ps as [ | [? ?] ps]; simpl; auto. Qed.

Lemma own_settled: forall pk sp cl p f sg k, is_call_cont k ->
  check_claims max_iterations sp cl p = true -> claims_fine None sp cl p = true ->
  passes (check_own max_iterations sp cl (pointed cl p) f sg) = true ->
  walk_own sp cl (pointed cl p) f sg = Fine ->
  gives_back_in (own_sees pk sp p f k) ->
  forall ms B G, own_giving pk sp p f k ms B G ->
  good_in k true max_iterations sp cl p ms /\ settled k (may_own sg, nil) sp cl p None (own_sees pk sp p f k) (fun _ _ => False) nowhere B G ms.
Proof.
  intros * KC CC CF CO WO GB. apply passes_pass in CO. induction 1.
- split.
  + eapply good_call with (i := true) (C := no_context); eauto.
    * constructor.
    * apply rel_init.
    * clear. induction (fn_params f); simpl; constructor; auto. reflexivity.
  + eapply settled_call with (own := may_own sg) (ml := map (fun _ => PIgnore) (fn_params f)) (W := nil).
    * exact KC.
    * constructor.
    * unfold walk_own, walk_body in *. rewrite inherits_nothing. exact WO.
    * apply map_length.
    * intros b r [X | []]. discriminate X.
- destruct IHown_giving as [GD ST]. split; [eapply good_step_in; eauto | ].
  match goal with X: mstep _ _ _ _ _ |- _ => inv X end.
  eapply settled_step with (sees := own_sees pk sp p f k); eauto using loose_told; try discriminate; try (intros ? ? X; case X; fail); try apply no_old; try (exists G; auto; fail).
Qed.

(** When the call returns, the resource of every block that a primitive returned as a new one during the call has been
  released, or given to a primitive that keeps it, or it is what the function returns, if its signature says so. *)

Theorem own_nothing_leaks: forall pk sp cl p f sg k, is_call_cont k ->
  check_claims max_iterations sp cl p = true -> claims_fine None sp cl p = true ->
  passes (check_own max_iterations sp cl (pointed cl p) f sg) = true ->
  walk_own sp cl (pointed cl p) f sg = Fine ->
  gives_back_in (own_sees pk sp p f k) ->
  forall v m g L B G b r, own_giving pk sp p f k (Returnstate v k m, g, L) B G -> B b = Some r ->
  released L r \/ G r
  \/ (own_result sg = ROwned /\ exists h o, result g = Some h /\ owner L h r /\ v = Vptr b o).
Proof.
  intros * KC CC CF CO WO GB * O X. destruct (own_settled _ _ _ _ _ _ _ KC CC CF CO WO GB _ _ _ O) as [_ ST].
  edestruct settled_end as [Z | [Z | (Z & Y)]]; [exact ST | exact KC | left; exact X | auto | auto | ].
  right; right. split; auto. unfold may_own in Z. destruct (own_result sg); auto; discriminate.
Qed.

(** ** Trusted functions that keep what they get *)

Fixpoint keeps_one (r: rmode) (i: nat) (ml: list pmode) : bool :=
  match ml with
  | nil => false
  | m :: ml' =>
      match m, r with
      | PMove, RMoveOf j => negb (Nat.eqb i j)
      | PMove, _ => true
      | _, _ => false
      end || keeps_one r (S i) ml'
  end.

Definition keepers (sp: spec) : list ident :=
  map fst (filter (fun x => keeps_one (sig_result (snd x)) 0 (sig_params (snd x)))
                  (PTree.elements sp)).

Lemma keeps_one_some: forall r ml i j, nth_error ml j = Some PMove -> r <> RMoveOf (i + j) ->
  keeps_one r i ml = true.
Proof.
  induction ml; intros i j N R; destruct j; try discriminate; simpl in N |- *; apply orb_true_iff.
- inv N. left. destruct r; auto. apply negb_true_iff, Nat.eqb_neq. rewrite Nat.add_0_r in R. congruence.
- right. eapply IHml; eauto. rewrite Nat.add_succ_comm. auto.
Qed.

Lemma handed_keeper: forall sp ms r, handed sp ms r -> keepers sp <> nil.
Proof.
  intros * H. inv H. destruct a; try discriminate. simpl in H0. destruct (e!i0); try discriminate.
  assert (Y: In i0 (keepers sp)).
  { unfold keepers. apply in_map_iff. exists (i0, sg); split; auto. apply filter_In; split.
    apply PTree.elements_correct; auto. simpl. eapply keeps_one_some; eauto. }
  intros Z. rewrite Z in Y. contradiction.
Qed.

Lemma nothing_given: forall pk sp p ms B G, observed_giving pk sp p ms B G -> keepers sp = nil ->
  forall r, ~ G r.
Proof.
  induction 1; intros K r; auto. intros [X | X]; [eapply IHobserved_giving; eauto | ].
  eapply handed_keeper; eauto.
Qed.

(** The same for the program's own executions: each one that returns from [main] is observed,
  and has released everything if there are no such trusted functions. *)

Theorem runs_without_leaks: forall pk w sp cl p,
  check cl sp p = true -> no_leaks w sp cl p = true -> gives_back pk sp p ->
  (forall i, w = Some i -> informed sp p (observed pk sp p) i) ->
  forall s0 t v m, initial_state p s0 -> star loose_step (globalenv p) s0 t (Returnstate v Kstop m) ->
  exists g L B G, observed_giving pk sp p (Returnstate v Kstop m, g, L) B G
    /\ (forall b r, B b = Some r -> released L r \/ G r)
    /\ (keepers sp = nil -> forall b r, B b = Some r -> released L r).
Proof.
  intros * CK NL GB IN * I ST.
  destruct (obeys_all_monitored _ _ _ _ _ (check_sound cl _ _ CK) I ST) as (g & L & R).
  destruct (reachable_observed pk _ _ _ _ R) as (B & O). destruct (observed_gives _ _ _ _ _ O) as (G & OG).
  exists g, L, B, G; split; auto.
  assert (N: forall b r, B b = Some r -> released L r \/ G r) by (intros; eapply nothing_leaks; eauto).
  split; auto. intros K b r X. destruct (N _ _ X); auto. exfalso; eapply nothing_given; eauto.
Qed.

(** The same for the program's own executions of such a call: each one that returns is observed. *)

Inductive call_run (ge: genv) (k: cont) (s: state) : state -> Prop :=
  | call_run_start: call_run ge k s s
  | call_run_step: forall s1 t s2, call_run ge k s s1 -> (forall v m, s1 <> Returnstate v k m) ->
      loose_step ge s1 t s2 -> call_run ge k s s2.

Theorem call_without_leaks: forall pk sp cl p f sg,
  check_claims max_iterations sp cl p = true -> claims_fine None sp cl p = true ->
  passes (check_own max_iterations sp cl (pointed cl p) f sg) = true ->
  walk_own sp cl (pointed cl p) f sg = Fine ->
  (forall k, is_call_cont k -> gives_back_in (own_sees pk sp p f k)) ->
  forall k vargs m v m', is_call_cont k ->
  call_run (globalenv p) k (Callstate (Internal f) vargs k m) (Returnstate v k m') ->
  exists g L B G, own_giving pk sp p f k (Returnstate v k m', g, L) B G
    /\ (forall b r, B b = Some r -> released L r \/ G r
          \/ (own_result sg = ROwned /\ exists h o, result g = Some h /\ owner L h r /\ v = Vptr b o))
    /\ (keepers sp = nil -> forall r, ~ G r).
Proof.
  intros * CC CF CO WO GB * KC R.
  assert (X: forall s, call_run (globalenv p) k (Callstate (Internal f) vargs k m) s ->
    exists g L B G, own_giving pk sp p f k (s, g, L) B G).
  { induction 1 as [ | s1 t s2 R1 IH NB ST].
    - do 4 eexists. apply own_giving_start.
    - destruct IH as (g & L & B & G & O).
      destruct (own_settled _ _ _ _ _ _ _ KC CC CF CO WO (GB k KC) _ _ _ O) as [GD _].
      destruct (ghost_step (globalenv p) sp g s1 L) as [[g' L'] | v0] eqn:GS; [ | exfalso; eapply good_no_violation; eauto].
      do 4 eexists. eapply own_giving_step; [exact O | exact NB | econstructor; eauto]. }
  destruct (X _ R) as (g & L & B & G & O). exists g, L, B, G. split; auto. split.
- intros. eapply own_nothing_leaks; eauto.
- intros KN. clear - O KN. induction O; intros r; auto. intros [Y | Y]; [eapply IHO; eauto | eapply handed_keeper; eauto].
Qed.
