(** * Releasing what never came from [malloc], or not the start of it

  [free(buf)] is a mistake if [buf] is an array of the program. The monitor does not notice it: it follows
  the pointers that a primitive has returned, and allows to release any other pointer, as it allows to release [NULL].

  This looks for such mistakes. It follows the function on all its ways, and remembers which temporaries certainly
  hold the address of a variable or a function, a constant, or nothing yet. A string literal is a global variable in Clight. It also remembers
  how far a pointer is from the start of what a function has returned as new, because [free(p + 1)] is a mistake, too.
  On a way where one of these is given to a parameter that is released ([PDrop]), the function is rejected.
  A variable that was never set may not be used in any other way, either: see [unset_use].
  It remembers the same for the fields of structures in the variables of the function, as in [v.data = buf; free(v.data);].
  It also remembers which pointers in these were never set. A function that updates or clears such a variable releases what is there: see [first_use].

  Nothing is proved about this, as for [unknown] in [Checker]. It can only reject more, so the theorems about accepted programs hold as before.
  Where it does not know what a temporary holds, it says nothing. So it can miss a mistake. *)

From compcert Require Import Coqlib Maps Integers AST Ctypes Cop Clight.
From Verown Require Import Ownership ClightMonitor Numbers Checker.
From Verown Require Once.

(** What is known to be in a part of a variable in memory: a number, an address that may never be released, or new memory. [Part x (Some k)]: [k] bytes after the start of [x]. *)

Inductive in_part : Type :=
  | Num (k: Z)
  | Addr (x: ident)
  | Part (x: ident) (k: option Z)
  | Arg (j: nat) (k: option Z)      (**r only for what a called function stores: from what it gets as this argument *)
  | Fresh (native: bool).            (**r [New 0] with [true], and [Own] with [false] *)

Definition in_part_eq (a b: in_part) : {a = b} + {a <> b}.
Proof. repeat decide equality. Defined.

(** What a temporary is known to hold. If nothing is known, it has no entry. *)

Inductive thing : Type :=
  | At (x: ident)        (**r the address of this variable, or function *)
  | Within (x: ident) (k: option Z)
                         (**r an address that was computed from it, and how far it is from the start *)
  | Theirs (j: nat) (k: option Z)
                         (**r in a called function: the same for the address in a variable of the caller that it gets as this argument *)
  | New (d: Z)           (**r [d] bytes after the start of what a function without a body has returned as new, or [NULL] if [d] is 0 *)
  | Own                  (**r what a function of the program has returned as new, or what the caller gives: see [moved] *)
  | Past                 (**r somewhere after the start of one of these *)
  | Number (n: Z)
  | Unset                (**r it was never set *)
  | Lacking (x: ident)   (**r the same, as it was read from this variable in memory, where it was never set *)
  | Stale                (**r it may have been changed between [setjmp] and [longjmp], so it may have no value. [Once] says this of too many variables, so it may be read *)
  | Blank (l: list Z)    (**r for a variable in memory: the numbers at these offsets were never set *)
  | Holds (l: list (Z * Z * in_part))
                         (**r for a variable in memory whose address is nowhere else: the offsets and sizes of the parts of it that are known, and what they hold *)
  | Unwritten (used: bool) (l: list Z).
                         (**r for a variable in memory: the pointers at these offsets were never set. [used]: something else in it was *)

Definition thing_eq (a b: thing) : {a = b} + {a <> b}.
Proof.
  assert (T: forall x y: Z * Z * in_part, {x = y} + {x <> y}) by (repeat decide equality).
  assert (K: forall x y: option Z, {x = y} + {x <> y}) by (repeat decide equality).
  decide equality; auto using peq, Z.eq_dec, Nat.eq_dec, bool_dec, (list_eq_dec Z.eq_dec), (list_eq_dec T).
Defined.

Definition same_thing (a b: thing) : bool := if thing_eq a b then true else false.

(** One way through the function, and all those that end at the same place. *)

Definition way : Type := PTree.t thing.
Definition ways : Type := list way.

(** A parameter whose address is taken is both a temporary and a variable, with the same name. *)

Definition tmp (x: ident) : positive := xO x.
Definition var (x: ident) : positive := xI (xO x).
Definition nums (x: ident) : positive := xI (xI (xO x)).   (**r for the numbers in it that were never set *)
Definition vals (x: ident) : positive := xI (xI (xI x)).   (**r for those that are known *)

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
  | Some Unset | Some (Lacking _) | Some Stale => t
  | Some (Unwritten _ _) | Some (Blank _) | Some (Holds _) | None => None
  | _ => if as_large ty then t else None
  end.

(** An address that is [k] bytes further, if that is known. What a function of the program returns may have something before it, such as its size. So nothing is known
  about [p - 16] then. Moving on twice is only remembered as [Past]: otherwise, there would be no end in a loop. The same goes for [Within]. *)

Definition moved (t: option thing) (k: option Z) : option thing :=
  match t, k with
  | Some (At x), _ => Some (Within x k)
  | Some (Within x o), _ => Some (Within x (match k with Some 0 => o | _ => None end))
  | Some (Theirs j o), _ => Some (Theirs j (match o, k with Some 0, _ => k | _, Some 0 => o | _, _ => None end))
  | Some (New d), Some k =>
      if Z.eqb k 0 then t
      else if Z.eqb d 0 || Z.eqb (d + k) 0 || (Z.ltb 0 d && Z.ltb k 0 && Z.ltb 0 (d + k)) then Some (New (d + k))
      else if Z.ltb 0 d && Z.ltb 0 k then Some Past else None
  | Some Own, Some k => if Z.eqb k 0 then t else if Z.ltb 0 k then Some Past else None
  | Some Past, Some k => if Z.leb 0 k then t else None
  | _, _ => None
  end.

Definition inside (t: option thing) : option thing := moved t None.

(** The same for a field. There is an end to these. *)

Definition field_at (t: option thing) (k: option Z) : option thing :=
  match t, k with
  | Some (Within x (Some d)), Some k => Some (Within x (Some (d + k)))
  | Some (Theirs j (Some d)), Some k => Some (Theirs j (Some (d + k)))
  | _, _ => moved t k end.

Definition address (t: option thing) : bool :=
  match t with Some (At _) | Some (Within _ _) | Some (Theirs _ _) | Some (New _) | Some Own | Some Past => true | _ => false end.

Definition truth_of (t: option thing) : option bool :=
  match t with
  | Some (Number n) => Some (negb (Z.eqb n 0))
  | Some (At _) | Some (Within _ _) | Some (Theirs _ _) => Some true
  | _ => None
  end.

Definition of_truth (b: bool) : thing := Number (if b then 1 else 0).

(** Whether they are equal. About a pointer into a variable, this only says that it is not [NULL], and compares it with others into the same one. *)

Definition same_offset (a b: option Z) : option bool := match a, b with Some m, Some n => Some (Z.eqb m n) | _, _ => None end.

Definition equal_things (a b: option thing) : option bool :=
  match a, b with
  | Some (Number m), Some (Number n) => Some (Z.eqb m n)
  | Some (At x), Some (At y) => Some (Pos.eqb x y)
  | Some (At x), Some (Within y k) | Some (Within y k), Some (At x) => if Pos.eqb x y then same_offset (Some 0) k else None
  | Some (Within x k), Some (Within y k') => if Pos.eqb x y then same_offset k k' else None
  | Some (Theirs i k), Some (Theirs j k') => if Nat.eqb i j then same_offset k k' else None
  | Some (At _), Some (Number n) | Some (Number n), Some (At _)
  | Some (Within _ _), Some (Number n) | Some (Number n), Some (Within _ _)
  | Some (Theirs _ _), Some (Number n) | Some (Number n), Some (Theirs _ _) => if Z.eqb n 0 then Some false else None
  | Some (At _), Some (New _ | Own) | Some (New _ | Own), Some (At _) | Some (Within _ (Some _)), Some (New _ | Own) | Some (New _ | Own), Some (Within _ (Some _)) => Some false
  | _, _ => None
  end.

(** Whether one is less than the other. Without negative numbers, it does not matter whether the types have a sign. *)

Definition less (a b: option thing) : option bool :=
  match a, b with
  | Some (Number m), Some (Number n) => if Z.leb 0 m && Z.leb 0 n then Some (Z.ltb m n) else None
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

(** In which variable, or behind which pointer, [a] is, and which bits it is: where they start, and how many they are. The last component is false in a union.
  All places in variables and structures are counted in bits here, so that bit-fields next to each other are different places. Only how far a pointer has moved is counted in bytes. *)

Definition bits_of (ty: type) : Z := 8 * sizeof ce ty.

(** The bit-field [i] of a structure or a union. *)

Definition bit_field (ty: type) (i: ident) : option (Z * Z * bool) :=
  let found r plain := match r with Errors.OK (d, Bits _ _ pos n) => Some (8 * d + pos, n, plain) | _ => None end in
  match ty with
  | Tstruct id _ => match ce!id with Some co => found (field_offset ce i (co_members co)) true | None => None end
  | Tunion id _ => match ce!id with Some co => found (union_field_offset ce i (co_members co)) false | None => None end
  | _ => None end.

Definition where_is (a: expr) : option (expr * Z * Z * bool) :=
  match path ce a with
  | Some (r, d, plain) => Some (r, 8 * d, bits_of (typeof a), plain)
  | None =>
      match a with
      | Efield b i _ =>
          match bit_field (typeof b) i with
          | Some (d', n, plain') => match path ce b with Some (r, d, plain) => Some (r, 8 * d + d', n, plain && plain') | None => None end
          | None => None end
      | _ => None end end.

(** The number that is left of [n] in [a]: a bit-field may have too few bits for it. *)

Definition left_of (a: expr) (n: Z) : Z :=
  match a with
  | Efield b i _ =>
      let cut r := match r with
        | Errors.OK (_, Bits sz sg _ w) =>
            let m := n mod 2 ^ w in
            match sz, sg with IBool, _ | _, Unsigned => m | _, Signed => if Z.ltb m (2 ^ (w - 1)) then m else m - 2 ^ w end
        | _ => n end in
      match typeof b with
      | Tstruct id _ => match ce!id with Some co => cut (field_offset ce i (co_members co)) | None => n end
      | _ => n end
  | _ => n end.

(** The variable of the function that [a] is a part of, and which bits it is. *)

Definition part_of (a: expr) : option (ident * Z * Z) :=
  match where_is a with Some (Evar x _, d, n, _) => Some (x, d, d + n) | _ => None end.

Definition between (lo hi d: Z) : bool := Z.leb lo d && Z.ltb d hi.

(** The variable that [a] is in, if it is in one. This is quick, so what is known about the variable comes first, and only then where [a] is in it. *)

Fixpoint root (a: expr) : option ident :=
  match a with Evar x _ => Some x | Efield a _ _ => root a | _ => None end.

(** The offsets in [a] of the pointers that were never set. *)

Definition unset_in (w: way) (a: expr) : bool * list Z :=
  match root a with
  | Some x => match w!(var x) with
      | Some (Unwritten used l) => match part_of a with
          | Some (_, lo, hi) => (used, map (fun d => d - lo) (filter (between lo hi) l)) | None => (true, nil) end
      | _ => (true, nil) end
  | None => (true, nil) end.

(** The same for the numbers. *)

Definition blank_in (w: way) (a: expr) : list Z :=
  match root a with
  | Some x => match w!(nums x) with
      | Some (Blank l) => match part_of a with Some (_, lo, hi) => map (fun d => d - lo) (filter (between lo hi) l) | None => nil end
      | _ => nil end
  | None => nil end.

(** What is known in a variable, and what it is as a value. *)

Definition as_thing (h: in_part) : thing :=
  match h with Num k => Number k | Addr x => At x | Part x k => Within x k | Arg j k => Theirs j k | Fresh native => if native then New 0 else Own end.

Definition as_held (t: option thing) : option in_part :=
  match t with
  | Some (Number k) => Some (Num k) | Some (At x) => Some (Addr x) | Some (Within x k) => Some (Part x k) | Some (Theirs j k) => Some (Arg j k)
  | Some (New d) => if Z.eqb d 0 then Some (Fresh true) else None | Some Own => Some (Fresh false)
  | _ => None end.

(** The bits of [a] in a variable with known parts, and what they hold. Not in a union, where other fields have the same bits. *)

Definition known_in (w: way) (a: expr) : option (ident * Z * Z * list (Z * Z * in_part)) :=
  match root a with
  | Some x => match w!(vals x) with
      | Some (Holds l) => match where_is a with Some (Evar _ _, d, n, true) => Some (x, d, n, l) | _ => None end
      | _ => None end
  | None => None end.

Definition remembered (w: way) (a: expr) : option thing :=
  match known_in w a with
  | Some (_, d, n, l) =>
      match find (fun x => Z.eqb (fst (fst x)) d && Z.eqb (snd (fst x)) n) l with Some (_, k) => Some (as_thing k) | None => None end
  | None => None end.

(** This is in [a] now. *)

Fixpoint note (d n: Z) (k: in_part) (l: list (Z * Z * in_part)) : list (Z * Z * in_part) :=
  match l with
  | nil => (d, n, k) :: nil
  | (d', n', k') :: l' => if Z.ltb d' d then (d', n', k') :: note d n k l' else (d, n, k) :: (if Z.eqb d' d then l' else l)
  end.

(** What is in [a] after [t] was stored there. *)

Definition kept_in (a: expr) (t: option thing) : option in_part :=
  match as_held (converted (typeof a) t) with Some (Num n) => Some (Num (left_of a n)) | k => k end.

Definition remember (a: expr) (t: option thing) (w: way) : way :=
  match kept_in a t with
  | Some k => match known_in w a with Some (x, d, n, l) => PTree.set (vals x) (Holds (note d n k l)) w | None => w end
  | _ => w end.

Definition loaded (w: way) (a: expr) : option thing :=
  match if is_pointer (typeof a) then snd (unset_in w a) else blank_in w a with nil => remembered w a | _ => Some Unset end.

(** With [lv = true], the address of [a]. *)

Fixpoint what (w: way) (lv: bool) (a: expr) : option thing :=
  match a with
  | Econst_int n _ => Some (Number (Int.signed n))
  | Econst_long n _ => Some (Number (Int64.signed n))
  | Etempvar x _ => w!(tmp x)
  | Evar x ty => if lv then Some (At x) else match access_mode ty with By_reference => Some (At x) | _ => loaded w a end
  | Ederef a ty => if lv then what w false a else match access_mode ty with By_reference => what w false a | _ => None end
  | Efield a i ty =>
      let t := field_at (what w true a) (place_of (typeof a) i) in
      if lv then t else match access_mode ty with By_reference => t | _ => loaded w (Efield a i ty) end
  | Eaddrof a _ => what w true a
  | Ecast a ty => converted ty (what w false a)
  | Eunop Onotbool a _ => option_map (fun b => of_truth (negb b)) (truth_of (what w false a))
  | Ebinop op a b _ =>
      let u := what w false a in let v := what w false b in
      match op with
      | Oeq => option_map of_truth (equal_things u v)
      | One => option_map (fun b => of_truth (negb b)) (equal_things u v)
      | Olt => option_map of_truth (less u v)
      | Ogt => option_map of_truth (less v u)
      | Ole => option_map (fun b => of_truth (negb b)) (less v u)
      | Oge => option_map (fun b => of_truth (negb b)) (less u v)
      | Oadd => if address u then (if address v then None else moved u (steps (typeof a) v)) else moved v (steps (typeof b) u)
      | Osub => if address v then None else moved u (option_map Z.opp (steps (typeof a) v))
      | _ => None
      end
  | _ => None
  end.

(** A variable that is used in [a], but was never set, or has a pointer in it that is read and was never set. Of the variables in memory, the pointers and the numbers are followed, also bit-fields, but no arrays and unions. *)

Fixpoint unset_use (w: way) (lv: bool) (a: expr) : option expr :=
  let here := if lv then None else match a with
    | Evar _ _ | Efield _ _ _ => match loaded w a with
        | Some Unset => match access_mode (typeof a) with By_value _ => Some a | _ => None end | _ => None end
    | _ => None end in
  match here with
  | Some x => Some x
  | None =>
      match a with
      | Etempvar x _ => match w!(tmp x) with Some Unset | Some (Lacking _) => Some a | _ => None end
      | Ederef a _ | Eunop _ a _ | Ecast a _ => unset_use w false a
      | Efield a _ _ | Eaddrof a _ => unset_use w true a
      | Ebinop _ a b _ => match unset_use w false a with Some x => Some x | None => unset_use w false b end
      | _ => None
      end
  end.

(** A copy in another variable is no use yet: [clightgen] makes such copies itself. The copy was never set, either. *)

Definition unset_copy (w: way) (a: expr) : option expr :=
  match what w false a with Some Unset | Some (Lacking _) => None | _ => unset_use w false a end.

(** What is known where [a] is [b], if the way goes there at all. *)

Fixpoint holds (w: way) (a: expr) (b: bool) : option way :=
  match truth_of (what w false a) with
  | Some b' => if Bool.eqb b b' then Some w else None
  | None =>
      Some match a, b with
      | Etempvar x _, false => PTree.set (tmp x) (Number 0) w
      | Eunop Onotbool a _, _ => match holds w a (negb b) with Some w' => w' | None => w end
      | Ebinop Oeq (Etempvar x _) c _, true | Ebinop One (Etempvar x _) c _, false =>
          match what w false c with Some (Within _ _) | Some (Theirs _ _) | Some Unset | Some (Lacking _) | Some Stale | None => w | Some t => PTree.set (tmp x) t w end
      | Evar _ _, false | Efield _ _ _, false => remember a (Some (Number 0)) w
      | Ebinop Oeq ((Evar _ _ | Efield _ _ _) as p) c _, true | Ebinop One ((Evar _ _ | Efield _ _ _) as p) c _, false => remember p (what w false c) w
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

Definition without_numbers (w: way) : way := PTree.map_filter1 (fun t => match t with Blank _ => None | _ => Some t end) w.

Definition has_numbers (w: way) : bool := PTree.fold1 (fun b t => match t with Blank _ => true | _ => b end) w false.

(** What is in variables. That the address of a variable is nowhere else is not forgotten here. *)

Definition without_values (w: way) : way := PTree.map1 (fun t => match t with Holds _ => Holds nil | _ => t end) w.

Definition has_values (w: way) : bool := PTree.fold1 (fun b t => match t with Holds (_ :: _) => true | _ => b end) w false.

(** First, what is known to be in variables is forgotten, and then which of them were never set. *)

Definition few (l: ways) : ways :=
  if Nat.leb (length l) most_ways then l else
  let l := if existsb has_values l then fold_left (fun r w => add_way (without_values w) r) l nil else l in
  if Nat.leb (length l) most_ways then l else
  match if existsb has_numbers l then fold_left (fun r w => add_way (without_numbers w) r) l nil else l with
  | nil => nil
  | w :: l' as l => if Nat.leb (length l) most_ways then l else fold_left common l' w :: nil
  end.

Definition union (a b: ways) : ways := few (fold_left (fun l w => add_way w l) b a).

Definition put (o: option ident) (t: option thing) (w: way) : way :=
  match o with
  | Some x => match t with Some t => PTree.set (tmp x) t w | None => PTree.remove (tmp x) w end
  | None => w
  end.

(** The reason why [t] may not be released, if there is one. A pointer that was moved is only wrong for a function without a body: one of the program may get it, because it
  can move it back. *)

Definition fault (native: bool) (t: option thing) : option reason :=
  match t with
  | Some (At _) | Some (Within _ _) | Some (Theirs _ _) | Some Unset | Some (Lacking _) | Some Stale => Some StrayPointer
  | Some (Number n) => if Z.eqb n 0 then None else Some StrayPointer
  | Some (New d) => if native && negb (Z.eqb d 0) then Some MovedPointer else None
  | Some Past => if native then Some MovedPointer else None
  | Some Own | Some (Unwritten _ _) | Some (Blank _) | Some (Holds _) | None => None
  end.

(** A function can get the address of a structure to release the pointer in it, as in [owned_drop(&o)], or to return it.
  That is so if the type of its parameter points to something with pointers in it. What these are is not followed here. *)

Definition about_content (ce: composite_env) (ty: type) : bool :=
  match ty with Tpointer ty _ => holds_pointer ty && negb (numbers_only ce 20 ty) | _ => false end.

Definition given (ce: composite_env) (w: way) (ty: type) (a: expr) : option thing :=
  let t := what ce w false a in
  match t with
  | Some (At _) | Some (Within _ _) => if about_content ce ty then None else t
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

Fixpoint first_in {A B} (f: A -> option B) (l: list A) : option B :=
  match l with nil => None | x :: l => match f x with Some y => Some y | None => first_in f l end end.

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

(** *** Variables in memory *)

Section WRITTEN.

Variable ce: composite_env.

(** These bits of [x] may have been set, except for what is at the offsets that [stays] says. *)

Definition written_but (stays: bool -> Z -> bool) (x: ident) (lo hi: Z) (w: way) : way :=
  let w := match w!(vals x) with
    | Some (Holds ((_ :: _) as l)) =>
        PTree.set (vals x) (Holds (filter (fun y => let d := fst (fst y) in Z.leb hi d || Z.leb (d + snd (fst y)) lo || (Z.leb lo d && stays false (d - lo))) l)) w
    | _ => w end in
  let w := match w!(nums x) with
    | Some (Blank l) => match filter (fun d => negb (between lo hi d) || stays false (d - lo)) l with
        | nil => PTree.remove (nums x) w
        | l' => PTree.set (nums x) (Blank l') w end
    | _ => w end in
  match w!(var x) with
  | Some (Unwritten _ l) => match filter (fun d => negb (between lo hi d) || stays true (d - lo)) l with
      | nil => PTree.remove (var x) w
      | l' => PTree.set (var x) (Unwritten true l') w end
  | _ => w end.

Definition written : ident -> Z -> Z -> way -> way := written_but (fun _ _ => false).

(** The address of [x] may be anywhere now, so nothing is known about [x] any more. *)

Definition out_of_sight (l: list ident) (w: way) : way := fold_left (fun w x => PTree.remove (vals x) (PTree.remove (nums x) (PTree.remove (var x) w))) l w.

(** A copy of a structure holds the same. *)

Definition with_copy (a1 a2: expr) (before w: way) : way :=
  match access_mode (typeof a1), known_in ce before a2, known_in ce w a1 with
  | By_copy, Some (_, d2, n, l2), Some (x, d1, _, l1) =>
      let l := filter (fun y => let d := fst (fst y) in Z.leb d2 d && Z.leb (d + snd (fst y)) (d2 + n)) l2 in
      PTree.set (vals x) (Holds (fold_left (fun r y => match y with (d, m, k) => note (d - d2 + d1) m k r end) l l1)) w
  | _, _, _ => w end.

(** What was never set in [a2] was never set in the copy, either. The address of the copy must be nowhere else: [known_in] says so. If only a part of a variable is copied, something else in it may have been set. *)

Fixpoint among (d: Z) (l: list Z) : list Z :=
  match l with nil => d :: nil | x :: l' => if Z.ltb x d then x :: among d l' else if Z.eqb x d then l else d :: l end.

Definition with_unset (a1 a2: expr) (before w: way) : way :=
  match access_mode (typeof a1) with
  | By_copy =>
      let (used, l) := unset_in ce before a2 in
      let b := blank_in ce before a2 in
      match l, b with nil, nil => w | _, _ =>
      match known_in ce w a1 with
      | Some (x, d, _, _) =>
          let add l old := fold_left (fun r y => among (d + y) r) l old in
          let w := match l with nil => w | _ =>
            let old := match w!(var x) with Some (Unwritten _ old) => old | _ => nil end in
            let whole := match a1 with Evar _ _ => true | _ => false end in
            PTree.set (var x) (Unwritten (used || negb whole) (add l old)) w end in
          match b with nil => w | _ => PTree.set (nums x) (Blank (add b match w!(nums x) with Some (Blank old) => old | _ => nil end)) w end
      | None => w end end
  | _ => w end.

(** A copy of a structure does not give away its address. *)

Definition assigned (a1 a2: expr) (w: way) : way :=
  let w' := match access_mode (typeof a1) with By_copy => w | _ => out_of_sight (addrs false a2) w end in
  match part_of ce a1 with
  | Some (x, lo, hi) => with_unset a1 a2 w (with_copy a1 a2 w (remember ce a1 (what ce w false a2) (written x lo hi w')))
  | None => out_of_sight (addrs true a1) w' end.

(** The parts of variables whose addresses a call gets, and what else it gets. [stays i (Some d)]: the function does not set what is at [d] bits after its argument [i].
  [stays i None]: it does not store or return this argument, so the address is nowhere else after the call. *)

Definition handed_over (stays: nat -> option Z -> bool) (al: list expr) (w: way) : way :=
  (fix go i al w := match al with
    | nil => w
    | a :: al => go (S i) al match a with
        | Eaddrof q _ => match part_of ce q with Some (x, lo, hi) =>
            let w := match w!(vals x) with Some _ => if stays i None then w else PTree.remove (vals x) w | None => w end in
            written_but (fun _ d => stays i (Some d)) x lo hi w | None => out_of_sight (addrs true q) w end
        | _ => out_of_sight (addrs false a) w end end) O al w.

End WRITTEN.

(** *** What a function does not set

  The function gets the address of a structure in its parameter [b]. This says that it certainly does not set what is at offset [d]. It may do so if it does
  anything with the address but use it for a field, or give it to another function that does not set this, either.
  Without an offset, it says that the function does nothing else with the address, but it may set something. *)

Section LEAVES.

Variable ce: composite_env.
Variable b: ident.
Variable d: option Z.

Definition hit (lo hi: Z) : bool := match d with Some d => between lo hi d | None => false end.

(** The value of [a], or with [lv = true] its address, may be a pointer into the structure. The result of a comparison is none. *)

Fixpoint exposes (lv: bool) (a: expr) : bool :=
  let loaded ty := negb lv && match access_mode ty with By_reference => false | _ => true end in
  match a with
  | Etempvar x _ => if peq x b then true else false
  | Ederef a ty => if loaded ty then false else exposes false a
  | Efield a _ ty => if loaded ty then false else exposes true a
  | Eaddrof a _ => exposes true a
  | Eunop _ a _ | Ecast a _ => exposes false a
  | Ebinop _ a1 a2 ty => match ty with Tint _ _ _ => false | _ => exposes false a1 || exposes false a2 end
  | _ => false
  end.

Definition place_in (a: expr) : option (Z * Z) :=
  match where_is ce a with
  | Some (Ederef (Etempvar x _) _, o, n, _) => if peq x b then Some (o, o + n) else None
  | _ => None end.

Variable inside_call: expr -> nat -> option Z -> bool.

Fixpoint args_leave (g: expr) (i: nat) (al: list expr) : bool :=
  match al with
  | nil => true
  | a :: al =>
      match match a with
        | Etempvar x (Tpointer ty _) => if peq x b then Some (0, bits_of ce ty) else None
        | Eaddrof q _ => place_in q
        | _ => None end with
      | Some (lo, hi) => match d with None => inside_call g i None | Some d => if between lo hi d then inside_call g i (Some (d - lo)) else true end
      | None => negb (exposes false a) end && args_leave g (S i) al
  end.

Definition not_b (o: option ident) : bool := match o with Some x => if peq x b then false else true | None => true end.

Fixpoint leaves (s: statement) : bool :=
  match s with
  | Sskip | Sbreak | Scontinue | Sgoto _ | Sreturn None => true
  | Sset x a => not_b (Some x) && negb (exposes false a)
  | Sassign a1 a2 => negb (exposes false a2) && match place_in a1 with Some (lo, hi) => negb (hit lo hi) | None => negb (exposes true a1) end
  | Scall o g al => not_b o && negb (exposes false g) && args_leave g O al
  | Sbuiltin o _ _ al => not_b o && negb (existsb (exposes false) al)
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => leaves s1 && leaves s2
  | Sswitch _ sl => cases_leave sl
  | Slabel _ s => leaves s
  | Sreturn (Some a) => negb (exposes false a)
  end
with cases_leave (sl: labeled_statements) : bool :=
  match sl with LSnil => true | LScons _ s sl => leaves s && cases_leave sl end.

End LEAVES.

(** The same for a call. Nothing is known about a function without a body. *)

Fixpoint call_leaves (n: nat) (ce: composite_env) (defs: PTree.t (globdef fundef type)) (g: expr) (i: nat) (d: option Z) : bool :=
  match n, g with
  | S n, Evar f _ =>
      match defs!f with
      | Some (Gfun (Internal fd)) =>
          match nth_error (fn_params fd) i with
          | Some (b, _) => leaves ce b d (call_leaves n ce defs) (fn_body fd)
          | None => false end
      | _ => false end
  | _, _ => false
  end.

(** *** Which numbers and addresses a function stores

  After [init(&o)], the caller can test [o.has]. This finds the constants that a function has certainly stored in the structure at [b] when it returns. It is only used if the function
  does nothing else with [b], as [leaves] says without an offset. So nothing else than an assignment through [b] can change the structure.
  The same goes for an address that it gets, as in [point_to(&o, buf)].
  [vl] is what the arguments hold, so [init(&o, 0)] may store its second one, and [if (!b) return;] does not return. After a loop or a [switch], what these could have changed is forgotten. *)

Definition numbers : Type := list (Z * Z * in_part).

(** What the temporaries hold, and what is in the structure. [None]: the function does not get here. *)

Definition inner : Type := option (way * numbers).

Definition same_number (x y: Z * Z * in_part) : bool :=
  let (dn, k) := x in let (dn', k') := y in let (d, n) := dn in let (d', n') := dn' in Z.eqb d d' && Z.eqb n n' && (if in_part_eq k k' then true else false).

Definition both_ways (a b: inner) : inner :=
  match a, b with
  | Some (w, l), Some (w', l') => Some (common w w', filter (fun x => existsb (same_number x) l') l)
  | None, x | x, None => x end.

(** The numbers of [l] that are not in these bits. *)

Definition outside (lo hi: Z) (l: numbers) : numbers := filter (fun x => let d := fst (fst x) in Z.leb hi d || Z.leb (d + snd (fst x)) lo) l.

Fixpoint jumps (s: statement) : bool :=
  match s with
  | Sgoto _ | Slabel _ _ => true
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => jumps s1 || jumps s2
  | Sswitch _ sl => jumps_in sl
  | _ => false end
with jumps_in (sl: labeled_statements) : bool :=
  match sl with LSnil => false | LScons _ s sl => jumps s || jumps_in sl end.

Section STORES.

Variable ce: composite_env.
Variable b: ident.
Variable leaves_there: expr -> nat -> option Z -> bool.
Variable stores_there: expr -> nat -> list (option thing) -> numbers.

(** The first argument of a call that is a part of the structure, and which bits it is. *)

Fixpoint part_given (i: nat) (al: list expr) : option (nat * Z * Z) :=
  match al with
  | nil => None
  | a :: al =>
      match match a with
        | Etempvar x (Tpointer ty _) => if peq x b then Some (0, bits_of ce ty) else None
        | Eaddrof q _ => place_in ce b q
        | _ => None end with
      | Some (lo, hi) => Some (i, lo, hi)
      | None => part_given (S i) al end
  end.

(** What is known at the end of [s], and wherever it returns. *)

Fixpoint stores (s: statement) (h: inner) : inner * inner :=
  match h with
  | None => (None, None)
  | Some (w, l) =>
      let forget := let k := Some (PTree.empty thing, filter (fun x => leaves ce b (Some (fst (fst x))) leaves_there s) l) in (k, k) in
      match s with
      | Sset x a => (Some (put (Some x) (what ce w false a) w, l), None)
      | Sassign a1 a2 =>
          match where_is ce a1 with
          | Some (Ederef (Etempvar x _) _, d, n, plain) =>
              if peq x b then
                let l' := outside d (d + n) l in
                (Some (w, match kept_in ce a1 (what ce w false a2), access_mode (typeof a1), plain with Some k, By_value _, true => note d n k l' | _, _, _ => l' end), None)
              else (h, None)
          | _ => (h, None) end
      | Scall o g al =>
          let w' := put o None w in
          match part_given O al with
          | None => (Some (w', l), None)
          | Some (i, lo, hi) =>
              match part_given (S i) (skipn (S i) al) with
              | Some _ => (Some (w', nil), None)
              | None =>
                  let l1 := filter (fun x => let d := fst (fst x) in negb (between lo hi d) || leaves_there g i (Some (d - lo))) l in
                  (Some (w', fold_left (fun l x => match x with (d, n, k) => note (d + lo) n k (outside (d + lo) (d + lo + n) l) end) (stores_there g i (map (what ce w false) al)) l1), None) end end
      | Sbuiltin o _ _ _ => (Some (put o None w, l), None)
      | Ssequence s1 s2 => let (h1, r1) := stores s1 h in let (h2, r2) := stores s2 h1 in (h2, both_ways r1 r2)
      | Sifthenelse a s1 s2 =>
          match truth_of (what ce w false a) with
          | Some c => if c then stores s1 h else stores s2 h
          | None => let (h1, r1) := stores s1 h in let (h2, r2) := stores s2 h in (both_ways h1 h2, both_ways r1 r2) end
      | Sreturn _ => (None, h)
      | Sskip => (h, None)
      | _ => forget
      end
  end.

End STORES.

(** What the function gets as argument [j], and what this is for the caller. Only the caller knows which variable it is. The address of a variable of the function itself is not used. *)

Definition as_given (j: nat) (t: option thing) : option thing :=
  match t with Some (Number _) => t | Some (At _) | Some (Within _ _) | Some (Theirs _ _) => Some (Theirs j (Some 0)) | _ => None end.

Definition for_caller (own: list ident) (vl: list (option thing)) (h: in_part) : option in_part :=
  match h with
  | Num _ | Fresh _ => Some h
  | Addr x | Part x _ => if in_dec peq x own then None else Some h
  | Arg j k => match k with Some d => as_held (field_at (nth j vl None) (Some d)) | None => as_held (inside (nth j vl None)) end
  end.

Fixpoint params_hold (j: nat) (params: list (ident * type)) (vl: list (option thing)) (w: way) : way :=
  match params, vl with
  | (y, ty) :: params, v :: vl =>
      params_hold (S j) params vl (match as_given j (converted ty v) with Some t => PTree.set (tmp y) t w | None => w end)
  | _, _ => w end.

(** What the call [g] stores in its argument [i], if the arguments hold [vl]. *)

Fixpoint call_stores (n: nat) (ce: composite_env) (defs: PTree.t (globdef fundef type)) (g: expr) (i: nat) (vl: list (option thing)) : numbers :=
  match n, g with
  | S n, Evar f _ =>
      match defs!f with
      | Some (Gfun (Internal fd)) =>
          match nth_error (fn_params fd) i with
          | Some (b, _) =>
              if jumps (fn_body fd) || negb (leaves ce b None (call_leaves n ce defs) (fn_body fd)) then nil else
              let w := PTree.set (tmp b) (At b) (params_hold O (fn_params fd) vl (PTree.empty _)) in
              let (h, r) := stores ce b (call_leaves n ce defs) (call_stores n ce defs) (fn_body fd) (Some (w, nil)) in
              match both_ways h r with
              | Some (_, l) => flat_map (fun x => match for_caller (map fst (fn_params fd ++ fn_vars fd)) vl (snd x) with Some k => (fst x, k) :: nil | None => nil end) l
              | None => nil end
          | None => nil end
      | _ => nil end
  | _, _ => nil
  end.

(** The variables that [a] reads, or whose addresses it has. *)

Fixpoint looks_at (a: expr) : list ident :=
  match a with
  | Evar x _ => x :: nil
  | Ederef a _ | Efield a _ _ | Eaddrof a _ | Eunop _ a _ | Ecast a _ => looks_at a
  | Ebinop _ a1 a2 _ => looks_at a1 ++ looks_at a2
  | _ => nil
  end.

(** What the caller knows after the call. The address of a variable that is given twice can be used in two ways, so nothing is learned about it. *)

Definition learned (ce: composite_env) (there: nat -> list (option thing) -> numbers) (al: list expr) (before w: way) : way :=
  (fix go i l w := match l with
    | nil => w
    | a :: l => go (S i) l match a with
        | Eaddrof q _ =>
            match known_in ce w q with
            | Some (x, lo, n, _) =>
                if Nat.eqb (length (filter (fun y => if peq x y then true else false) (flat_map looks_at al))) 1 then
                  fold_left (fun w y => match y with (d, m, k) =>
                    match w!(vals x) with Some (Holds l) => if Z.leb 0 d && Z.leb (d + m) n then PTree.set (vals x) (Holds (note (lo + d) m k l)) w else w | _ => w end end) (there i (map (what ce before false) al)) w
                else w
            | None => w end
        | _ => w end end) O al w.

(** *** Conditions about other fields

  After [o.has = 0; if (c) { o.has = 1; o.value = n; }], the function may look at [o.has] to know whether [o.value] was set. The ways do not say what is in [o.has].
  So where something in [o] is read, what only some of the ways have set counts as set. What no way has set does not.
  A pointer that is only read into a temporary, as in [q = o.value;], says nothing yet. If [o.has] is looked at after that, then [q] counts as set, too. *)

Definition unset_at (k: positive) (w: way) : list Z :=
  match w!k with Some (Blank l) | Some (Unwritten _ l) => l | _ => nil end.

Definition without_lacking (k: positive) (w: way) : way :=
  PTree.map_filter1 (fun t => match t with Lacking x => if peq (var x) k then None else Some t | _ => Some t end) w.

Definition agreed (k: positive) (l: ways) : ways :=
  match l with
  | nil | _ :: nil => l
  | w0 :: l' =>
      let first := unset_at k w0 in
      if forallb (fun w => if list_eq_dec Z.eq_dec (unset_at k w) first then true else false) l' then l else
      let all := filter (fun d => forallb (fun w => if in_dec Z.eq_dec d (unset_at k w) then true else false) l') first in
      fold_left (fun r w => add_way (without_lacking k match w!k, all with
        | Some (Blank _), nil | Some (Unwritten _ _), nil => PTree.remove k w
        | Some (Blank _), _ => PTree.set k (Blank all) w
        | Some (Unwritten u _), _ => PTree.set k (Unwritten u all) w
        | _, _ => w end) r) l nil
  end.

Definition looked_at (al: list expr) (l: ways) : ways :=
  fold_left (fun l x => agreed (nums x) (agreed (var x) l)) (nodup peq (flat_map looks_at al)) l.

(** A pointer that is read from a variable in memory, and what a temporary holds then. *)

Definition reads_pointer (a: expr) : option ident :=
  let fix plain a := match a with Ecast a _ => plain a | _ => a end in
  let b := plain a in if is_pointer (typeof b) then match access_mode (typeof b) with By_value _ => root b | _ => None end else None.

Definition read_thing (a: expr) (t: option thing) : option thing :=
  match t, reads_pointer a with Some Unset, Some x => Some (Lacking x) | _, _ => t end.

(** If it is known on all the ways what [a] is, then the function learns nothing from it. *)

Definition decided (f: way -> bool) (al: list expr) (l: ways) : ways := if forallb f l then l else looked_at al l.

(** Whether [switch (a)] can go to the case [c], if it has the cases [all]. [None] is [default:], or what comes after the [switch] if it has none. *)

Definition reaches (ce: composite_env) (a: expr) (all: list Z) (c: option Z) (w: way) : bool :=
  match what ce w false a with
  | Some (Number n) =>
      let is k := match typeof a with Tint _ _ _ => Int.eq (Int.repr n) (Int.repr k) | _ => Int64.eq (Int64.repr n) (Int64.repr k) end in
      match c with Some k => is k | None => negb (existsb is all) end
  | _ => true end.

Fixpoint cases_of (sl: labeled_statements) : list Z :=
  match sl with LSnil => nil | LScons (Some c) _ sl => c :: cases_of sl | LScons None _ sl => cases_of sl end.

(** *** What a function does first with a pointer that it can reach

  The function gets the address of a structure in its parameter [b], and there is a pointer at offset [d] that was never set. If the function reads it, that is a mistake.
  If it sets it first, that is fine. If it looks at something else in the structure before, as in [if (o->has_value) free(o->value);], then the caller may have said
  there that the pointer is not set. So nothing is said then, unless the caller has set nothing at all. *)

Record use : Type := mk_use {
  reads : bool;                     (**r it may read the pointer as the first thing *)
  tests : bool;                     (**r it may look at something else before *)
  next : option (list ident)        (**r it may go on without any of these; and the temporaries with something from the structure *)
}.

Definition stop : use := mk_use false false None.
Definition a_read : use := mk_use true false None.
Definition a_test : use := mk_use false true None.
Definition go_on (l: list ident) : use := mk_use false false (Some l).

Definition join (a b: use) : use :=
  mk_use (reads a || reads b) (tests a || tests b) (match next a, next b with Some l, Some l' => Some (l ++ l') | Some l, None | None, Some l => Some l | None, None => None end).

Section FIRST_USE.

Variable ce: composite_env.
Variable b: ident.
Variable d: Z.

(** Where in the structure [a] is, as an l-value. *)

Definition spot (a: expr) : option (Z * Z) :=
  match where_is ce a with
  | Some (Ederef (Etempvar x _) _, o, n, _) => if peq x b then Some (o, o + n) else None
  | _ => None end.

(** What an expression reads: the pointer, or something else that the function finds in the structure. Copies of a part of it are not followed. *)

Definition reads_here (a: expr) : bool * bool :=
  match access_mode (typeof a), spot a with
  | By_value _, Some (lo, hi) => if between lo hi d then (true, false) else (false, true)
  | By_copy, Some _ => (false, true)
  | _, _ => (false, false) end.

Definition both (x y: bool * bool) : bool * bool := (fst x || fst y, snd x || snd y).

Fixpoint sees (known: list ident) (lv: bool) (a: expr) : bool * bool :=
  both (if lv then (false, false) else reads_here a)
  match a with
  | Etempvar x _ => (false, if in_dec peq x known then true else false)
  | Ederef a _ => sees known false a
  | Efield a _ _ | Eaddrof a _ => sees known true a
  | Eunop _ a _ | Ecast a _ => sees known false a
  | Ebinop _ a1 a2 _ => both (sees known false a1) (sees known false a2)
  | _ => (false, false)
  end.

(** The part of the structure whose address [a] is. *)

Definition points_at (a: expr) : option (Z * Z) :=
  match a with
  | Etempvar x (Tpointer ty _) => if peq x b then Some (0, bits_of ce ty) else None
  | Eaddrof q _ => spot q
  | _ => None end.

(** Whether a pointer into the structure is in [a], outside of the comparison with another. *)

Fixpoint has_address (a: expr) : bool :=
  match a with
  | Etempvar x _ => if peq x b then true else false
  | Eaddrof q _ => match spot q with Some _ => true | None => false end
  | Ecast a _ | Eunop _ a _ => has_address a
  | Ebinop _ a1 a2 _ => has_address a1 || has_address a2
  | _ => match access_mode (typeof a), spot a with By_reference, Some _ => true | _, _ => false end
  end.

(** What another function does with it, which gets its address as this argument. *)

Variable inside_call: expr -> nat -> Z -> use.

Fixpoint in_args (known: list ident) (g: expr) (i: nat) (al: list expr) : use :=
  match al with
  | nil => go_on known
  | a :: al =>
      let u := match points_at a with
        | Some (lo, hi) => if between lo hi d then inside_call g i (d - lo) else go_on known
        | None => if has_address a then a_test else go_on known end in
      match next u with None => u | Some _ => in_args known g (S i) al end
  end.

Fixpoint first_use (known: list ident) (s: statement) : use :=
  match s with
  | Sskip => go_on known
  | Sset x a =>
      let r := sees known false a in
      if fst r then a_read else if has_address a then a_test else go_on (if snd r then x :: known else known)
  | Sassign a1 a2 =>
      let r := both (sees known true a1) (sees known false a2) in
      if fst r then a_read else if has_address a2 then a_test
      else match spot a1 with Some (lo, hi) => if between lo hi d then stop else go_on known | None => go_on known end
  | Scall _ g al => if existsb (fun a => fst (sees known false a)) al then a_read else in_args known g O al
  | Sbuiltin _ _ _ al => if existsb (fun a => fst (sees known false a)) al then a_read else if existsb has_address al then a_test else go_on known
  | Ssequence s1 s2 =>
      let u := first_use known s1 in
      match next u with None => u | Some l => let v := first_use l s2 in mk_use (reads u || reads v) (tests u || tests v) (next v) end
  | Sifthenelse a s1 s2 =>
      let r := sees known false a in
      if fst r then a_read else if snd r then a_test else join (first_use known s1) (first_use known s2)
  | Sloop s1 s2 => let u := first_use known s1 in mk_use (reads u) (tests u) None
  | Sswitch a _ => let r := sees known false a in if fst r then a_read else if snd r then a_test else stop
  | Sreturn (Some a) => if fst (sees known false a) then a_read else stop
  | Slabel _ s => first_use known s
  | Sreturn None | Sbreak | Scontinue | Sgoto _ => stop
  end.

End FIRST_USE.

(** The same for a call. A function without a body is taken at its word: if it updates or clears the structure, then it reads the pointer.
  [pointer]: there is a pointer at [d], and not a number. *)

Fixpoint use_in_call (pointer: bool) (n: nat) (sp cl: spec) (ce: composite_env) (defs: PTree.t (globdef fundef type)) (g: expr) (i: nat) (d: Z) : use :=
  match n, g with
  | S n, Evar f _ =>
      match defs!f with
      | Some (Gfun (Internal fd)) =>
          match nth_error (fn_params fd) i with
          | Some (b, _) => let u := first_use ce b d (use_in_call pointer n sp cl ce defs) nil (fn_body fd) in mk_use (reads u) (tests u) None
          | None => stop end
      | _ => match match sp!f with Some sg => Some sg | None => cl!f end with
          | Some sg => match sig_out sg, nth_error (sig_params sg) i with
              | Some j, Some PDrop => if pointer && Nat.eqb i j then a_read else stop
              | _, _ => stop end
          | None => stop end
      end
  | _, _ => stop
  end.

(** *** What a function certainly releases

  A function that clears a structure may release the pointer at offset [d] in it. If this is the address of an array, that is a mistake. This says that the function certainly does so, if
  the pointer is not [NULL]. If it only does so after another condition, as in [if (o->owned) free(o->data);], then nothing is said. *)

Section FREES.

Variable ce: composite_env.
Variable b: ident.
Variable d: Z.
Variable modes: expr -> list pmode.
Variable inside_call: expr -> nat -> Z -> bool.

(** The temporaries that have the pointer, and whether it is still in the structure. *)

Definition places : Type := (list ident * bool)%type.

Fixpoint is_it (k: places) (a: expr) : bool :=
  match a with
  | Etempvar x _ => if in_dec peq x (fst k) then true else false
  | Ecast a _ => is_it k a
  | Ederef _ _ | Efield _ _ _ => snd k && match access_mode (typeof a), spot ce b a with By_value _, Some (lo, _) => Z.eqb lo d | _, _ => false end
  | _ => false end.

Definition zero_literal (a: expr) : bool :=
  match a with Econst_int n _ | Ecast (Econst_int n _) _ => Int.eq n Int.zero | Econst_long n _ | Ecast (Econst_long n _) _ => Int64.eq n Int64.zero | _ => false end.

Fixpoint answer (k: places) (a: expr) : option bool :=
  match a with
  | Eunop Onotbool a _ => option_map negb (answer k a)
  | Ebinop Oeq a1 a2 _ => if is_it k a1 && zero_literal a2 then Some false else None
  | Ebinop One a1 a2 _ => if is_it k a1 && zero_literal a2 then Some true else None
  | Etempvar x _ => if peq x b then Some true else if is_it k a then Some true else None
  | _ => if is_it k a then Some true else None end.

Fixpoint released_in (k: places) (ml: list pmode) (al: list expr) : bool :=
  match ml, al with
  | PDrop :: ml, a :: al => is_it k a || released_in k ml al
  | _ :: ml, _ :: al => released_in k ml al
  | _, _ => false end.

Fixpoint handed (g: expr) (i: nat) (al: list expr) : option bool :=
  match al with
  | nil => None
  | a :: al => match points_at ce b a with
      | Some (lo, hi) => if between lo hi d then Some (inside_call g i (d - lo)) else handed g (S i) al
      | None => if has_address ce b a then Some false else handed g (S i) al end
  end.

Definition forgotten (o: option ident) (k: places) : places :=
  match o with Some x => (filter (fun y => if peq x y then false else true) (fst k), snd k) | None => k end.

(** Whether it is released, and what is known where the function goes on. *)

Fixpoint frees (s: statement) (k: places) : bool * option places :=
  match s with
  | Sskip => (false, Some k)
  | Sset x a => if has_address ce b a then (false, None) else
      let k' := forgotten (Some x) k in (false, Some (if is_it k a then (x :: fst k', snd k') else k'))
  | Sassign a1 a2 => if has_address ce b a2 then (false, None) else
      (false, Some (match spot ce b a1 with Some (lo, hi) => if between lo hi d then (fst k, false) else k | None => k end))
  | Scall o g al =>
      if released_in k (modes g) al then (true, None) else
      match handed g O al with Some r => (r, None) | None => (false, Some (forgotten o k)) end
  | Sbuiltin o _ _ al => if existsb (has_address ce b) al then (false, None) else (false, Some (forgotten o k))
  | Ssequence s1 s2 => match frees s1 k with (false, Some k) => frees s2 k | r => r end
  | Sifthenelse a s1 s2 =>
      match answer k a with
      | Some c => if c then frees s1 k else frees s2 k
      | None => match frees s1 k, frees s2 k with
          | (true, _), (true, _) => (true, None)
          | (false, Some (l, t)), (false, Some (l', t')) => (false, Some (filter (fun x => if in_dec peq x l' then true else false) l, t && t'))
          | _, _ => (false, None) end end
  | _ => (false, None)
  end.

End FREES.

(** The same for a call. If there is no body, this is what a claim with [clear] says. *)

Fixpoint frees_in_call (n: nat) (sp cl: spec) (ce: composite_env) (defs: PTree.t (globdef fundef type)) (g: expr) (i: nat) (d: Z) : bool :=
  match n, g with
  | S n, Evar f _ =>
      let sig f := match sp!f with Some sg => Some sg | None => cl!f end in
      match defs!f with
      | Some (Gfun (Internal fd)) =>
          match nth_error (fn_params fd) i with
          | Some (b, _) => fst (frees ce b d (fun g => match g with Evar f _ => match sig f with Some sg => sig_params sg | None => nil end | _ => nil end)
                                      (frees_in_call n sp cl ce defs) (fn_body fd) (nil, true))
          | None => false end
      | _ => match sig f with
          | Some sg => match sig_out sg, nth_error (sig_params sg) i, sig_result sg with Some j, Some PDrop, RNone => Nat.eqb i j | _, _, _ => false end
          | None => false end
      end
  | _, _ => false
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
Variable first_by: bool -> expr -> nat -> Z -> use.
Variable freed_by: expr -> nat -> Z -> bool.
Variable left_by: expr -> nat -> option Z -> bool.
Variable stored_by: expr -> nat -> list (option thing) -> numbers.
Variable strict: bool.   (**r also look for other uses of what was never set *)

Definition unset_in_way (look: way -> option expr) (l: ways) (s: statement) : option (reason * statement) :=
  if strict then option_map (fun x => (NeverSet x, s)) (first_in look l) else None.

Definition unset_in_some (al: list expr) (w: way) : option expr := first_in (unset_use ce w false) al.

(** The function gets the address of a variable, and may read something there first that was never set. *)

Definition read_by_callee (g: expr) (al: list expr) (w: way) : option expr :=
  (fix go n al := match al with
    | nil => None
    | Eaddrof q _ :: al =>
        if existsb (fun d => reads (first_by true g n d)) (snd (unset_in ce w q))
           || existsb (fun d => reads (first_by false g n d)) (blank_in ce w q) then Some q else go (S n) al
    | _ :: al => go (S n) al end) O al.

(** The call updates or clears a variable that has a pointer that was never set, and reads that pointer. *)

Definition updates_unset (sg: fsig) (a: expr) (al: list expr) (w: way) : option reason :=
  match sig_out sg with
  | Some n => match nth_error (sig_params sg) n, nth_error al n with
      | Some PDrop, Some (Eaddrof q _) =>
          let (used, l) := unset_in ce w q in
          if existsb (fun d => let u := first_by true a n d in reads u || (negb used && tests u)) l then Some StrayPointer else None
      | _, _ => None end
  | None => None end.

(** The call releases what is in a variable, and this is an address that may not be released. *)

Definition clears_stray (a: expr) (al: list expr) (w: way) : option reason :=
  (fix go n al := match al with
    | nil => None
    | Eaddrof q _ :: al => match known_in ce w q with
        | Some (_, lo, m, l) =>
            if existsb (fun y => let d := fst (fst y) in match snd y with Num _ | Fresh _ => false | _ => Z.leb lo d && Z.ltb d (lo + m) && freed_by a n (d - lo) end) l
            then Some StrayPointer else go (S n) al
        | None => go (S n) al end
    | _ :: al => go (S n) al end) O al.

Fixpoint follow (s: statement) (l: ways) : ends :=
  match l with nil => nowhere | _ =>
  match s with
  | Sset x a => mk_ends (few (fold_left (fun r w => add_way (put (Some x) (read_thing a (what ce w false a)) (out_of_sight (addrs false a) w)) r)
      (match reads_pointer a with Some _ => l | None => decided (fun w => match what ce w false a with Some (Number _) => true | _ => false end) (a :: nil) l end) nil)) nil nil (unset_in_way (fun w => unset_copy ce w a) l s)
  | Scall o a al =>
      let sg := described sp cl e a in
      let native := match a with Evar f _ => without_body f | _ => false end in
      let bad := match sg with Some sg => first_in (fun w => first_of (drops_stray native (sig_params sg) (all_given ce w a al)) (first_of (updates_unset sg a al w) (clears_stray a al w))) l | None => None end in
      mk_ends (few (fold_left (fun r w => add_way (put o (returned native sg (all_given ce w a al)) (learned ce (stored_by a) al w (handed_over ce (left_by a) al w))) r) (looked_at al l) nil)) nil nil (first_of (option_map (fun r => (r, s)) bad) (first_of (unset_in_way (unset_in_some (a :: al)) l s)
        (if strict && negb native then option_map (fun q => (ReadsUnset q, s)) (first_in (read_by_callee a al) l) else None)))
  | Sbuiltin o _ _ al => mk_ends (few (fold_left (fun r w => add_way (put o None (out_of_sight (flat_map (addrs false) al) w)) r) l nil)) nil nil (unset_in_way (unset_in_some al) l s)
  | Sassign a1 a2 => mk_ends (few (fold_left (fun r w => add_way (assigned ce a1 a2 w) r) l nil)) nil nil
      (unset_in_way (fun w => match unset_use ce w true a1 with None => unset_use ce w false a2 | x => x end) l s)
  | Ssequence a b =>
      let r1 := follow a l in let r2 := follow b (on r1) in
      mk_ends (on r2) (union (broken r1) (broken r2)) (union (continued r1) (continued r2)) (first_of (mistake r1) (mistake r2))
  | Sifthenelse a s1 s2 =>
      let l' := decided (fun w => match truth_of (what ce w false a) with Some _ => true | None => false end) (a :: nil) l in
      let side b := fold_left (fun r w => match holds ce w a b with Some w => add_way w r | None => r end) l' nil in
      let r1 := follow s1 (side true) in let r2 := follow s2 (side false) in
      mk_ends (union (on r1) (on r2)) (union (broken r1) (broken r2)) (union (continued r1) (continued r2))
        (first_of (unset_in_way (fun w => unset_use ce w false a) l (Sifthenelse a Sskip Sskip)) (first_of (mistake r1) (mistake r2)))
  | Sloop s1 s2 =>
      let r := rounds 12 (fun l =>
        let r1 := follow s1 l in let r2 := follow s2 (union (on r1) (continued r1)) in
        mk_ends (on r2) (union (broken r1) (broken r2)) nil (first_of (mistake r1) (mistake r2))) l in
      mk_ends (broken r) nil nil (mistake r)
  | Sswitch a sl =>
      let l' := decided (fun w => match what ce w false a with Some (Number _) => true | _ => false end) (a :: nil) l in
      let to c := filter (reaches ce a (cases_of sl) c) l' in
      let r := follow_cases to sl nil in
      mk_ends (union (union (on r) (broken r)) (if has_default sl then nil else to None)) nil (continued r)
        (first_of (unset_in_way (fun w => unset_use ce w false a) l (Sswitch a LSnil)) (mistake r))
  | Slabel _ s => follow s (PTree.empty _ :: nil)
  | Sbreak => mk_ends nil l nil None
  | Scontinue => mk_ends nil nil l None
  | Sreturn (Some a) => mk_ends nil nil nil 
      (first_of (if owned then option_map (fun r => (r, s)) (first_in (fun w => fault false (what ce w false a)) l) else None) (unset_in_way (fun w => unset_use ce w false a) l s))
  | Sreturn None | Sgoto _ => nowhere
  | Sskip => mk_ends l nil nil None
  end end

(** [to c] are the ways to the case [c], and [thru] those that come from the case before. *)

with follow_cases (to: option Z -> ways) (sl: labeled_statements) (thru: ways) : ends :=
  match sl with
  | LSnil => mk_ends thru nil nil None
  | LScons c s sl =>
      let r1 := follow s (union (to c) thru) in let r2 := follow_cases to sl (on r1) in
      mk_ends (on r2) (union (broken r1) (broken r2)) (union (continued r1) (continued r2)) (first_of (mistake r1) (mistake r2))
  end.

End FUNCTION.

(** A store to something [volatile] is written as one that may not happen: see [Plain.plain_builtin]. So nothing is said about these. *)

Definition is_volatile (ty: type) : bool := attr_volatile (attr_of_type ty).

Fixpoint has_volatile (n: nat) (ce: composite_env) (ty: type) : bool :=
  is_volatile ty ||
  match n, ty with
  | S n, Tstruct id _ => match ce!id with
      | Some co => existsb (fun m => match field_type (name_member m) (co_members co) with Errors.OK ty' => has_volatile n ce ty' | _ => false end) (co_members co)
      | None => false end
  | _, _ => false end.

(** Where the numbers in a variable are. *)

Fixpoint number_slots (n: nat) (ce: composite_env) (ty: type) : list Z :=
  if is_volatile ty then nil else
  match n, ty with
  | S n, (Tint _ _ _ | Tlong _ _ | Tfloat _ _) => 0 :: nil
  | S n, Tstruct id _ => match ce!id with
      | Some co => flat_map (fun m => if member_is_padding m then nil else
          match field_offset ce (name_member m) (co_members co), field_type (name_member m) (co_members co) with
          | Errors.OK (d, Full), Errors.OK ty' => map (Z.add (8 * d)) (number_slots n ce ty')
          | Errors.OK (d, Bits _ _ pos _), Errors.OK ty' => if is_volatile ty' then nil else 8 * d + pos :: nil
          | _, _ => nil end) (co_members co)
      | None => nil end
  | _, _ => nil end.

(** Where the pointers are. A bit-field is none. [None]: there is a union or an array of pointers in it. *)

Fixpoint pointer_places (n: nat) (ce: composite_env) (ty: type) : option (list Z) :=
  match n with
  | O => None
  | S n =>
      if numbers_only ce 20 ty then Some nil else
      match ty with
      | Tpointer _ _ => Some (0 :: nil)
      | Tstruct id _ =>
          match ce!id with
          | Some co => fold_right (fun m r => if member_is_padding m then r else
              match field_offset ce (name_member m) (co_members co), field_type (name_member m) (co_members co), r with
              | Errors.OK (d, Full), Errors.OK ty', Some l => option_map (fun l' => map (Z.add (8 * d)) l' ++ l) (pointer_places n ce ty')
              | Errors.OK (_, Bits _ _ _ _), _, _ => r
              | _, _, _ => None end) (Some nil) (co_members co)
          | None => None end
      | _ => None end
  end.

(** The first statement of [f] that releases something that never came from a primitive, or returns it although the caller is told to release it.
  At the start, no variable is set, and the caller gives [Own] to the parameters that are released. *)

Fixpoint at_start (params: list (ident * type)) (ml: list pmode) (w: way) : way :=
  match params, ml with
  | (x, ty) :: params, PDrop :: ml => at_start params ml (if is_pointer ty then PTree.set (tmp x) Own w else w)
  | _ :: params, _ :: ml => at_start params ml w
  | _, _ => w
  end.

(** The table of the program is large, so it is only made once. *)

Definition no_body (p: program) : ident -> bool :=
  let defs := prog_defmap p in fun f =>
  match defs!f with Some (Gfun (External _ _ _ _)) => true | _ => false end.

Definition releases_stray_to (strict: bool) (without_body: ident -> bool) (sp cl: spec) (p: program) (f: function) (sg: fsig) : option (reason * statement) :=
  let ce := prog_comp_env p in
  let defs := prog_defmap p in
  let temps := fold_left (fun w x => PTree.set (tmp (fst x)) (if peq (fst x) Once.stale then Stale else Unset) w) (fn_temps f) (PTree.empty _) in
  let w := fold_left (fun w x => match if has_volatile 20 ce (snd x) then None else pointer_places 20 ce (snd x) with
                                 | Some (d :: l) => PTree.set (var (fst x)) (Unwritten false (d :: l)) w | _ => w end) (fn_vars f) temps in
  let w := if strict then fold_left (fun w x => match number_slots 20 ce (snd x) with nil => w | l => PTree.set (nums (fst x)) (Blank l) w end) (fn_vars f) w else w in
  let w := fold_left (fun w x => match snd x with
    | Tint _ _ _ | Tlong _ _ | Tpointer _ _ | Tstruct _ _ => if has_volatile 20 ce (snd x) then w else PTree.set (vals (fst x)) (Holds nil) w | _ => w end) (fn_vars f) w in
  mistake (follow sp cl ce (locals (fn_vars f) empty_env) without_body (only_passes sg) (fun pointer => use_in_call pointer 8 sp cl ce defs) (frees_in_call 8 sp cl ce defs) (call_leaves 8 ce defs) (call_stores 4 ce defs) strict (fn_body f)
    (at_start (fn_params f) (sig_params sg) w :: nil)).

Definition releases_stray (sp cl: spec) (p: program) : function -> fsig -> option (reason * statement) := releases_stray_to true (no_body p) sp cl p.
