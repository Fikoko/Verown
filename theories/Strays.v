(** * Releasing what never came from [malloc], or not the start of it

  [free(buf)] is a mistake if [buf] is an array of the program. The monitor does not notice it: it follows
  the pointers that a primitive has returned, and allows to release any other pointer, as it allows to release [NULL].

  This looks for such mistakes. It follows the function on all its ways, and remembers which temporaries certainly
  hold the address of a variable or a function, a constant, or nothing yet. A string literal is a global variable in Clight. It also remembers
  how far a pointer is from the start of what a function has returned as new, because [free(p + 1)] is a mistake, too.
  On a way where one of these is given to a parameter that is released ([PDrop]), the function is rejected.

  Nothing is proved about this, as for [unknown] in [Checker]. It can only reject more, so the theorems about accepted programs hold as before.
  Where it does not know what a temporary holds, it says nothing. So it can miss a mistake. *)

From compcert Require Import Coqlib Maps Integers AST Ctypes Cop Clight.
From Verown Require Import Ownership ClightMonitor Numbers Checker.

(** What a temporary is known to hold. If nothing is known, it has no entry. *)

Inductive thing : Type :=
  | At (x: ident)        (**r the address of this variable, or function *)
  | Within (x: ident)    (**r an address that was computed from it *)
  | New (d: Z)           (**r [d] bytes after the start of what a function without a body has returned as new, or [NULL] if [d] is 0 *)
  | Own                  (**r what a function of the program has returned as new, or what the caller gives: see [moved] *)
  | Past                 (**r somewhere after the start of one of these *)
  | Number (n: Z)
  | Unset.               (**r it was never set *)

Definition thing_eq (a b: thing) : {a = b} + {a <> b}.
Proof. decide equality; auto using peq, Z.eq_dec. Defined.

Definition same_thing (a b: thing) : bool := if thing_eq a b then true else false.

(** One way through the function, and all those that end at the same place. *)

Definition way : Type := PTree.t thing.
Definition ways : Type := list way.

(** ** Expressions *)

Definition as_large (ty: type) : bool :=
  match ty with Tpointer _ _ | Tlong _ _ | Tarray _ _ _ | Tfunction _ _ _ => true | _ => false end.

(** Small numbers do not change if they are converted, except to [_Bool]. *)

Definition converted (ty: type) (t: option thing) : option thing :=
  match t with
  | Some (Number n) =>
      match ty with
      | Tint IBool _ _ => Some (Number (if Z.eqb n 0 then 0 else 1))
      | Tint _ _ _ => if Z.leb 0 n && Z.leb n 127 then t else None
      | Tpointer _ _ | Tlong _ _ => if Z.leb 0 n && Z.leb n 2147483647 then t else None
      | _ => None
      end
  | Some Unset | None => None
  | _ => if as_large ty then t else None
  end.

(** An address that is [k] bytes further, if that is known. What a function of the program returns may have something before it, such as its size. So nothing is known
  about [p - 16] then. Moving on twice is only remembered as [Past]: otherwise, there would be no end in a loop. *)

Definition moved (t: option thing) (k: option Z) : option thing :=
  match t, k with
  | Some (At x), _ | Some (Within x), _ => Some (Within x)
  | Some (New d), Some k =>
      if Z.eqb k 0 then t
      else if Z.eqb d 0 || Z.eqb (d + k) 0 || (Z.ltb 0 d && Z.ltb k 0 && Z.ltb 0 (d + k)) then Some (New (d + k))
      else if Z.ltb 0 d && Z.ltb 0 k then Some Past else None
  | Some Own, Some k => if Z.eqb k 0 then t else if Z.ltb 0 k then Some Past else None
  | Some Past, Some k => if Z.leb 0 k then t else None
  | _, _ => None
  end.

Definition inside (t: option thing) : option thing := moved t None.

Definition address (t: option thing) : bool :=
  match t with Some (At _) | Some (Within _) | Some (New _) | Some Own | Some Past => true | _ => false end.

Definition truth_of (t: option thing) : option bool :=
  match t with
  | Some (Number n) => Some (negb (Z.eqb n 0))
  | Some (At _) | Some (Within _) => Some true
  | _ => None
  end.

Definition of_truth (b: bool) : thing := Number (if b then 1 else 0).

(** Whether they are equal. Nothing is said about a pointer into a variable, except that it is not [NULL]. *)

Definition equal_things (a b: option thing) : option bool :=
  match a, b with
  | Some (Number m), Some (Number n) => Some (Z.eqb m n)
  | Some (At x), Some (At y) => Some (Pos.eqb x y)
  | Some (At _), Some (Number n) | Some (Number n), Some (At _)
  | Some (Within _), Some (Number n) | Some (Number n), Some (Within _) => if Z.eqb n 0 then Some false else None
  | Some (At _), Some (New _) | Some (New _), Some (At _) => Some false
  | _, _ => None
  end.

Section EXPRESSIONS.

Variable ce: composite_env.

(** By how many bytes a pointer of type [ty] moves if [t] is added, and where a field is. *)

Definition steps (ty: type) (t: option thing) : option Z :=
  match t, ty with
  | Some (Number n), Tpointer ty _ | Some (Number n), Tarray ty _ _ => Some (n * sizeof ce ty)
  | Some (Number n), Tlong _ _ => Some n
  | _, _ => None
  end.

Definition place_of (ty: type) (i: ident) : option Z :=
  match ty with
  | Tstruct id _ => match ce!id with
      | Some co => match field_offset ce i (co_members co) with Errors.OK (d, Full) => Some d | _ => None end
      | None => None end
  | Tunion _ _ => Some 0
  | _ => None
  end.

(** With [lv = true], the address of [a]. *)

Fixpoint what (w: way) (lv: bool) (a: expr) : option thing :=
  match a with
  | Econst_int n _ => Some (Number (Int.signed n))
  | Econst_long n _ => Some (Number (Int64.signed n))
  | Etempvar x _ => w!x
  | Evar x ty => if lv then Some (At x) else match access_mode ty with By_reference => Some (At x) | _ => None end
  | Ederef a ty => if lv then what w false a else match access_mode ty with By_reference => what w false a | _ => None end
  | Efield a i ty =>
      let t := moved (what w true a) (place_of (typeof a) i) in
      if lv then t else match access_mode ty with By_reference => t | _ => None end
  | Eaddrof a _ => what w true a
  | Ecast a ty => converted ty (what w false a)
  | Eunop Onotbool a _ => option_map (fun b => of_truth (negb b)) (truth_of (what w false a))
  | Ebinop op a b _ =>
      let u := what w false a in let v := what w false b in
      match op with
      | Oeq => option_map of_truth (equal_things u v)
      | One => option_map (fun b => of_truth (negb b)) (equal_things u v)
      | Oadd => if address u then (if address v then None else moved u (steps (typeof a) v)) else moved v (steps (typeof b) u)
      | Osub => if address v then None else moved u (option_map Z.opp (steps (typeof a) v))
      | _ => None
      end
  | _ => None
  end.

(** What is known where [a] is [b], if the way goes there at all. *)

Fixpoint holds (w: way) (a: expr) (b: bool) : option way :=
  match truth_of (what w false a) with
  | Some b' => if Bool.eqb b b' then Some w else None
  | None =>
      Some match a, b with
      | Etempvar x _, false => PTree.set x (Number 0) w
      | Eunop Onotbool a _, _ => match holds w a (negb b) with Some w' => w' | None => w end
      | Ebinop Oeq (Etempvar x _) c _, true | Ebinop One (Etempvar x _) c _, false =>
          match what w false c with Some (Within _) | Some Unset | None => w | Some t => PTree.set x t w end
      | _, _ => w
      end
  end.

End EXPRESSIONS.

(** ** Statements *)

Definition same_way (a b: way) : bool := PTree.beq same_thing a b.

Fixpoint add_way (w: way) (l: ways) : ways :=
  match l with nil => w :: nil | w' :: l' => if same_way w w' then l else w' :: add_way w l' end.

(** Too many ways are taken for one, where only that is known which holds on all of them. *)

Definition most_ways : nat := 24.

Definition common (a b: way) : way :=
  PTree.combine (fun x y => match x, y with Some s, Some t => if thing_eq s t then x else None | _, _ => None end) a b.

Definition few (l: ways) : ways :=
  match l with
  | nil => nil
  | w :: l' => if Nat.leb (length l) most_ways then l else fold_left common l' w :: nil
  end.

Definition union (a b: ways) : ways := few (fold_left (fun l w => add_way w l) b a).

Definition put (o: option ident) (t: option thing) (w: way) : way :=
  match o with
  | Some x => match t with Some t => PTree.set x t w | None => PTree.remove x w end
  | None => w
  end.

(** The reason why [t] may not be released, if there is one. A pointer that was moved is only wrong for a function without a body: one of the program may get it, because it
  can move it back. *)

Definition fault (native: bool) (t: option thing) : option reason :=
  match t with
  | Some (At _) | Some (Within _) | Some Unset => Some StrayPointer
  | Some (Number n) => if Z.eqb n 0 then None else Some StrayPointer
  | Some (New d) => if native && negb (Z.eqb d 0) then Some MovedPointer else None
  | Some Past => if native then Some MovedPointer else None
  | Some Own | None => None
  end.

(** A function can get the address of a structure to release the pointer in it, as in [owned_drop(&o)], or to return it.
  That is so if the type of its parameter points to something with pointers in it. What these are is not followed here. *)

Definition about_content (ce: composite_env) (ty: type) : bool :=
  match ty with Tpointer ty _ => holds_pointer ty && negb (numbers_only ce 20 ty) | _ => false end.

Definition given (ce: composite_env) (w: way) (ty: type) (a: expr) : option thing :=
  let t := what ce w false a in
  match t with
  | Some (At _) | Some (Within _) => if about_content ce ty then None else t
  | _ => t
  end.

Definition all_given (ce: composite_env) (w: way) (a: expr) (al: list expr) : list (option thing) :=
  let tys := match typeof a with Tfunction tys _ _ => tys | _ => nil end in
  map (fun x => given ce w (fst x) (snd x)) (combine tys al).

Definition first_of {A} (a b: option A) : option A := match a with Some _ => a | None => b end.

Fixpoint drops_stray (native: bool) (ml: list pmode) (l: list (option thing)) : option reason :=
  match ml, l with
  | m :: ml, t :: l => first_of (match m with PDrop => fault native t | _ => None end) (drops_stray native ml l)
  | _, _ => None
  end.

Definition first_in {A B} (f: A -> option B) (l: list A) : option B := fold_right (fun x r => first_of (f x) r) None l.

(** What the call returns, if it is one of the arguments, or points into it. If it writes its result to a variable, what it returns is something else. *)

Definition returned (native: bool) (sg: option fsig) (l: list (option thing)) : option thing :=
  let arg n := nth n l None in
  match sg with
  | Some sg => match sig_result sg, sig_out sg with RMoveOf n, None => arg n | RBorrowOf n, None => inside (arg n) | ROwned, None => Some (if native then New 0 else Own) | _, _ => None end
  | None => None
  end.

(** The claim of a function of the program may say that it takes two pointers and returns one to release, if it returns one of the two: [p ? p : other].
  Then it releases none of them, and may get anything. So nothing is said about such a call. *)

Definition only_passes (sg: fsig) : bool := match sig_result sg, sig_out sg with ROwned, None => true | _, _ => false end.

Definition described (sp cl: spec) (e: env) (a: expr) : option fsig :=
  match callee sp e a, callee cl e a with
  | Some sg, _ => Some sg
  | None, Some sg => if only_passes sg then None else Some sg
  | None, None => None
  end.

(** The ways that reach the end of a statement, its [break], and its [continue]; and the first mistake. *)

Record ends : Type := mk_ends { on : ways; broken : ways; continued : ways; mistake : option (reason * statement) }.

Definition nowhere : ends := mk_ends nil nil nil None.

(** Loops are followed until nothing new comes in, or else as if nothing was known. *)

Definition all_in (a b: ways) : bool := forallb (fun w => existsb (same_way w) b) a.

Fixpoint rounds (n: nat) (f: ways -> ends) (l: ways) : ends :=
  let r := f l in
  match n with
  | O => f (PTree.empty _ :: nil)
  | S n => if all_in (on r) l then r else rounds n f (union l (on r))
  end.

(** Without a [default], a [switch] may do nothing. *)

Fixpoint has_default (sl: labeled_statements) : bool :=
  match sl with LSnil => false | LScons None _ _ => true | LScons _ _ sl => has_default sl end.

Section FUNCTION.

Variables (sp cl: spec) (ce: composite_env) (e: env).
Variable without_body: ident -> bool.
Variable owned: bool.    (**r it says that it returns something to release *)

Fixpoint follow (s: statement) (l: ways) : ends :=
  match l with nil => nowhere | _ =>
  match s with
  | Sset x a => mk_ends (few (fold_left (fun r w => add_way (put (Some x) (what ce w false a) w) r) l nil)) nil nil None
  | Scall o a al =>
      let sg := described sp cl e a in
      let native := match a with Evar f _ => without_body f | _ => false end in
      let bad := match sg with Some sg => first_in (fun w => drops_stray native (sig_params sg) (all_given ce w a al)) l | None => None end in
      mk_ends (few (fold_left (fun r w => add_way (put o (returned native sg (all_given ce w a al)) w) r) l nil)) nil nil (option_map (fun r => (r, s)) bad)
  | Sbuiltin o _ _ _ => mk_ends (few (fold_left (fun r w => add_way (put o None w) r) l nil)) nil nil None
  | Ssequence a b =>
      let r1 := follow a l in let r2 := follow b (on r1) in
      mk_ends (on r2) (union (broken r1) (broken r2)) (union (continued r1) (continued r2)) (first_of (mistake r1) (mistake r2))
  | Sifthenelse a s1 s2 =>
      let side b := fold_left (fun r w => match holds ce w a b with Some w => add_way w r | None => r end) l nil in
      let r1 := follow s1 (side true) in let r2 := follow s2 (side false) in
      mk_ends (union (on r1) (on r2)) (union (broken r1) (broken r2)) (union (continued r1) (continued r2)) (first_of (mistake r1) (mistake r2))
  | Sloop s1 s2 =>
      let r := rounds 12 (fun l =>
        let r1 := follow s1 l in let r2 := follow s2 (union (on r1) (continued r1)) in
        mk_ends (on r2) (union (broken r1) (broken r2)) nil (first_of (mistake r1) (mistake r2))) l in
      mk_ends (broken r) nil nil (mistake r)
  | Sswitch _ sl =>
      let r := follow_cases sl l nil in
      mk_ends (union (union (on r) (broken r)) (if has_default sl then nil else l)) nil (continued r) (mistake r)
  | Slabel _ s => follow s (PTree.empty _ :: nil)
  | Sbreak => mk_ends nil l nil None
  | Scontinue => mk_ends nil nil l None
  | Sreturn (Some a) => mk_ends nil nil nil (if owned then option_map (fun r => (r, s)) (first_in (fun w => fault false (what ce w false a)) l) else None)
  | Sreturn None | Sgoto _ => nowhere
  | Sskip | Sassign _ _ => mk_ends l nil nil None
  end end

(** [l] are the ways to the [switch], and [thru] those that come from the case before. *)

with follow_cases (sl: labeled_statements) (l thru: ways) : ends :=
  match sl with
  | LSnil => mk_ends thru nil nil None
  | LScons _ s sl =>
      let r1 := follow s (union l thru) in let r2 := follow_cases sl l (on r1) in
      mk_ends (on r2) (union (broken r1) (broken r2)) (union (continued r1) (continued r2)) (first_of (mistake r1) (mistake r2))
  end.

End FUNCTION.

(** The first statement of [f] that releases something that never came from a primitive, or returns it although the caller is told to release it.
  At the start, no variable is set, and the caller gives [Own] to the parameters that are released. *)

Fixpoint at_start (params: list (ident * type)) (ml: list pmode) (w: way) : way :=
  match params, ml with
  | (x, ty) :: params, PDrop :: ml => at_start params ml (if is_pointer ty then PTree.set x Own w else w)
  | _ :: params, _ :: ml => at_start params ml w
  | _, _ => w
  end.

Definition no_body (p: program) (f: ident) : bool :=
  match (prog_defmap p)!f with Some (Gfun (External _ _ _ _)) => true | _ => false end.

Definition releases_stray_to (without_body: ident -> bool) (sp cl: spec) (p: program) (f: function) (sg: fsig) : option (reason * statement) :=
  let w := fold_left (fun w x => PTree.set (fst x) Unset w) (fn_temps f) (PTree.empty _) in
  mistake (follow sp cl (prog_comp_env p) (locals (fn_vars f) empty_env) without_body (only_passes sg) (fn_body f)
    (at_start (fn_params f) (sig_params sg) w :: nil)).

Definition releases_stray (sp cl: spec) (p: program) : function -> fsig -> option (reason * statement) := releases_stray_to (no_body p) sp cl p.
