(** * Trusted functions with a body

  [Escape] assumes that primitives are [honest]: they keep no copy of a tracked pointer,
  hand one back only where their signature says, and release only what it says. This file has a second checker, much
  simpler than the first, that proves this for primitives whose body is known.

  Every temporary has a class, for the whole body: which pointers it may hold. So has the
  contents of every local variable. There is nothing to infer for loops. A call through a
  pointer must be right for every function of the program that has the pointer's type. *)

From Stdlib Require Import Program.Equality Classical.
From compcert Require Import Coqlib Maps AST Integers Values Memory Memdata Globalenvs Events.
From compcert Require Import Smallstep Ctypes Cop Clight.
From Verown Require Import Loose.
From Verown Require Import Ownership ClightMonitor Simulation Invariant Contract Checker
  Numbers Provenance Frames Escape Primitives Runs.

(** ** Classes *)

(** What is known of a pointer. Tracked blocks, and variables that may point to them, are
  those of the caller. *)

Inductive cls : Type :=
  | Clean               (**r not to a tracked block *)
  | Source              (**r to a tracked block only if the result may come from it *)
  | Inner               (**r to a tracked block only if a [PDrop] argument points to a
                             variable that holds it *)
  | Drop                (**r to a tracked block only if the signature lets it be released *)
  | Lent                (**r to a tracked block only if it was given to be used *)
  | Any                 (**r perhaps to a tracked block *)
  | At (j: nat)         (**r equal to argument [j], which may point to a caller's variable *)
  | Within (j: nat)     (**r into the block of argument [j] *)
  | Echo (j: nat)       (**r into the block of argument [j], or to a tracked block only if the result
                             may come from it *)
  | Mixed (j: nat)      (**r into the block of argument [j], or to a tracked block only if the result
                             may come from it, or it was given to be used *)
  | Local (x: ident)    (**r into the local variable [x] *)
  | Top.                (**r nothing *)

Definition cle (a b: cls) : bool :=
  match a, b with
  | _, Top => true
  | (Clean | Source | Inner | Drop | Lent | Any), Any => true
  | (Clean | Inner | Drop | Lent), Lent => true
  | (Clean | Inner | Drop), Drop => true
  | (Clean | Inner), Inner => true
  | (Clean | Source), Source => true
  | Clean, Clean => true
  | (At i | Within i), Within j => Nat.eqb i j
  | (At i | Within i | Echo i), Echo j => Nat.eqb i j
  | (Clean | Source), Echo _ => true
  | (At i | Within i | Echo i | Mixed i), Mixed j => Nat.eqb i j
  | (Clean | Source | Inner | Drop | Lent), Mixed _ => true
  | At i, At j => Nat.eqb i j
  | Local x, Local y => Pos.eqb x y
  | _, _ => false
  end.

(** The class after arithmetic. *)

Definition blur (c: cls) : cls := match c with At j => Within j | _ => c end.

Definition echo (c: cls) : cls := match c with At j | Within j => Echo j | _ => c end.
Definition mix (c: cls) : cls := match c with At j | Within j | Echo j => Mixed j | _ => c end.

Definition join (a b: cls) : cls :=
  match filter (fun c => cle a c && cle b c) (a :: b :: blur a :: Lent :: Any :: echo a :: echo b :: mix a :: mix b :: nil) with
  | c :: _ => c
  | nil => Top
  end.

Definition flat (c: cls) : cls :=
  match c with Clean | Source | Inner | Drop | Lent | Any => c | _ => Any end.

(** ** The check *)

(** A function of the table: its signature, and whether it is a _helper_. Only bodies checked
  here may call a helper, and they never pass it a pointer to a variable that may hold
  tracked pointers. *)

Definition entry : Type := fsig * bool.

(** What is known of the local variables: the class of what each one holds, and the
  part of a variable that an l-value stands for, as in [Numbers]. *)

Record locals : Type := mk_locals {
  held_class :> ident -> option cls;
  not_struct : ident -> bool;
  part : expr -> option (expr * Z * bool);
  no_pointers : type -> bool;          (**r a type of which all bytes are numbers *)
  rest_numbers : type -> Z -> type -> bool  (**r all but the part of the last type at this offset are numbers *)
}.

(** The variable is one of the function itself, or argument [j] points to it. *)

Definition root_known (parms: list type) (temps: ident -> cls) (r: expr) : bool :=
  is_struct (typeof r) &&
  match r with
  | Evar _ _ => true
  | Ederef (Etempvar x _) ty =>
      match temps x with
      | At j => match nth_error parms j with
                | Some (Tpointer ty' _) => proj_sumbool (type_eq ty ty') | _ => false end
      | _ => false end
  | _ => false
  end.

Definition find_part (ce: composite_env) (parms: list type) (temps: ident -> cls) (a: expr)
    : option (expr * Z * bool) :=
  match path ce a with
  | Some (r, d, ex) => if root_known parms temps r then Some (r, d, ex) else None
  | None => None
  end.

Section CHECK.

Variable sg: fsig.
Variable helper: bool.
Variable parms: list type.
Variable vars: locals.                 (**r the contents of local variables *)
Variable temps: ident -> cls.
Variable callees: expr -> option (list entry).

Definition is_out (j: nat) : bool :=
  match sig_out sg with Some n => Nat.eqb n j | None => false end.

Definition is_source (j: nat) : bool := comes_from sg j.

(** If the result has a variable of its own, and may come from an argument, another argument could
  point to that variable too. So nothing is known then. *)

Definition apart : bool :=
  match sig_out sg, source (sig_result sg) with
  | Some _, Some _ => false
  | _, _ => negb (renews sg || moving sg) end.

(** A helper gets no pointers to variables, except to the one for its result. *)

Definition plain (j: nat) : bool := helper && negb (is_out j).

Definition is_drop (j: nat) : bool :=
  match nth_error (sig_params sg) j with Some PDrop => apart | _ => false end.

Definition is_lent (j: nat) : bool :=
  match nth_error (sig_params sg) j with
  | Some (PBorrow | POverlap | PPrune | PMove | PDrop) => apart || renews sg || moving sg | _ => false end.

(** The class of the tracked pointers that argument [j] gives access to. *)

Definition given (j: nat) : cls :=
  if is_source j then Source else if is_drop j then Inner else if is_lent j then Lent else Any.

(** The same, if [j] could be the pointer itself. *)

Definition passed (j: nat) : cls :=
  if is_source j then Source else if is_lent j then Lent else Any.

(** The same, for a variable that first holds argument [j], and then may hold a pointer that the
  function is to replace. *)

Definition reused (j: nat) : cls :=
  if is_lent j && (renews sg || moving sg) then Lent else Any.

(** The same, if otherwise it holds only what the result may come from. *)

Definition echoes (j: nat) : cls := if sig_echo sg && is_source j then Source else reused j.

(** The class of what is read through a pointer. *)

Definition contents (c: cls) : cls :=
  match c with
  | Local x => match vars x with Some c => flat c | None => Any end
  | At j | Within j => given j
  | Echo j => echoes j
  | Mixed j => reused j
  | Top => Any
  | _ => Clean
  end.

(** The class of an l-value of class [l], or of its contents. Numbers of 32 bits, or fewer, are
  not pointers. *)

Definition got (lv: bool) (ty: type) (l: cls) : cls :=
  if lv || negb (loads ty) then l else if may_point ty then contents l else Clean.

(** A 64-bit integer field of a variable is not a pointer either. *)

Definition number_load (a: expr) : bool :=
  is_long (typeof a) && match part vars a with Some (_, _, true) => true | _ => false end.

Fixpoint class (lv: bool) (a: expr) : cls :=
  match a with
  | Etempvar id _ => temps id
  | Evar x ty =>
      got lv ty (match vars x with Some _ => Local x | None => Clean end)
  | Ederef a ty => got lv ty (class false a)
  | Efield a' _ ty => if negb lv && number_load a then Clean else got lv ty (blur (class false a'))
  | Eaddrof a _ => class true a
  | Ecast a _ => class false a
  | Ebinop op a b _ =>
      let c := blur (class false a) in let d := blur (class false b) in
      summed op (typeof a) (typeof b) c d (if never b then c else if never a then d else join c d) Clean
  | _ => Clean
  end.

(** [a] is an argument that refers to a structure of the type [ty], or part of a known variable. *)

Definition given_struct (ty: type) (a: expr) : bool :=
  match class false a with
  | At j => match nth_error parms j with Some t => alike ty (pointee t) | None => false end
  | _ => false end.

Definition known_struct (ty: type) (a: expr) : bool :=
  match part vars a with Some (_, _, true) => alike ty (typeof a) | _ => false end.

(** The class of what [a1 = a2] stores. A structure without pointers brings none, if it comes from a variable. *)

Definition stored (ty: type) (a2: expr) : cls :=
  if copied ty then
    if no_pointers vars ty && (known_struct ty a2 || given_struct ty a2) then Clean else contents (class false a2)
  else class false a2.

Definition store_ok (l c: cls) : bool :=
  match l with
  | Local x => match vars x with Some d => cle c (flat d) | None => false end
  | At j | Within j => cle c Clean || (is_out j && cle c Source)
  | _ => cle c Clean
  end.

(** No tracked pointer is stored in such a field. If a parameter points to a pointer, then this can be a field of a structure, so the function may only store something exactly there, *)

Definition spares (a1 a2: expr) : bool :=
  cle (stored (typeof a1) a2) Clean ||
  match part vars a1 with
  | Some (_, _, false) => true
  | Some (_, _, true) =>
      if copied (typeof a1)
      then known_struct (typeof a1) a2 || given_struct (typeof a1) a2
      else is_pointer (typeof a1) || is_small (typeof a1)
  | None =>
      match class true a1 with
      | Local x => not_struct vars x
      | At j => match nth_error parms j with Some (Tpointer ty _) => is_pointer ty && is_pointer (typeof a1) | _ => false end
      | _ => false end
  end.

(** and functions that are called can rely on that too. *)

Definition number_ok (ty: type) (a: expr) : bool :=
  match ty with
  | Tlong _ _ => cle (class false a) Clean
  | Tpointer (Tstruct _ _ as t) _ =>
      cle (class false a) Any || given_struct t a
      || match a with Eaddrof p _ => known_struct t p | _ => false end
  | Tstruct _ _ => cle (class false a) Any || given_struct ty a || known_struct ty a
  | _ => true
  end.

Definition numbers_ok (a: expr) (al: list expr) : bool :=
  match classify_fun (typeof a) with
  | fun_case_f targs _ _ => forallb (fun x => number_ok (fst x) (snd x)) (combine targs al)
  | _ => false
  end.

(** Pointers that a call can reach through an argument of class [c]. *)

Definition through (c: cls) : cls :=
  match c with
  | Clean => Clean
  | Source => Source
  | Inner => Inner
  | Drop => Drop
  | Lent => Lent
  | Local x => match vars x with Some c => flat c | None => Any end
  | At j | Within j => passed j
  | Echo j => echoes j
  | Mixed j => reused j
  | _ => Any
  end.

Definition from_source (sg': fsig) (al: list expr) : cls :=
  match source (sig_result sg') with
  | None =>
      fold_right (fun x c => if hands_over sg' (fst x) then join (through (class false (snd x))) c else c)
        Clean (combine (sig_params sg') al)
  | Some j => match nth_error al j with Some a => through (class false a) | None => Clean end
  end.

(** What the result of a call may be. *)

Definition result_of (sg': fsig) (al: list expr) : cls :=
  match sig_echo sg', source (sig_result sg') with
  | true, Some j => match nth_error al j with
                    | Some a => join (blur (class false a)) (from_source sg' al) | None => Clean end
  | _, _ => from_source sg' al
  end.

(** What this function may return. *)

Definition returned_class : cls :=
  match sig_out sg, sig_echo sg, source (sig_result sg) with
  | Some _, _, _ => Clean
  | None, true, Some j => Echo j
  | None, _, _ => Source
  end.

(** The result may be written to a local variable, or to the variable of this function's own result.
  The variable has the type that the callee expects. *)

Definition to_local (targs: list type) (n: nat) (an: expr) (c: cls) : bool :=
  match an with
  | Eaddrof (Evar x ty) _ =>
      match vars x, nth_error targs n with
      | Some d, Some (Tpointer ty' _) => proj_sumbool (type_eq ty ty') && cle c (flat d)
      | _, _ => false end
  | _ => false end.

(** What the call leaves in the variable [n] is new, or was in it already: nothing else is given to the callee for that. So nothing is copied, whatever the
  signature of this function says. *)

Definition only_itself (sg': fsig) (n: nat) : bool :=
  match source (sig_result sg') with
  | None => forallb (fun j => negb (comes_from sg' j) || Nat.eqb j n) (seq O (length (sig_params sg')))
  | Some _ => false end.

(** What the call may write to the variable of this function's own result. *)

Definition may_leave (sg': fsig) (al: list expr) (n: nat) : bool := cle (from_source sg' al) Source || only_itself sg' n.

Definition to_own (targs: list type) (n: nat) (an: expr) (left: bool) : bool :=
  match class false an with
  | At k =>
      match nth_error targs n, nth_error parms k with
      | Some (Tpointer ty _), Some (Tpointer ty' _) => proj_sumbool (type_eq ty ty')
      | _, _ => false end
      && is_out k && left
  | _ => false end.

(** The same for a part of such a variable, if the rest of the variable holds only numbers. *)

Definition to_inner (targs: list type) (n: nat) (an: expr) (c: cls) (left: bool) : bool :=
  match an with
  | Eaddrof q _ =>
      match part vars q, nth_error targs n with
      | Some (r, d, _), Some (Tpointer ty _) =>
          proj_sumbool (type_eq (typeof q) ty) && (is_struct ty || is_pointer ty) && rest_numbers vars (typeof r) d ty
          && match r with
             | Evar x _ => match vars x with Some c' => cle c (flat c') | None => false end
             | Ederef (Etempvar x _) _ => match temps x with At k => is_out k && left | _ => false end
             | _ => false end
      | _, _ => false end
  | _ => false end.

Definition call_ok (optid: option ident) (a: expr) (al: list expr) (sg': fsig) : bool :=
  match sig_out sg' with
  | None =>
      match optid with Some id => cle (result_of sg' al) (temps id) | None => true end
  | Some n =>
      match nth_error al n, typeof a with
      | Some an, Tfunction targs _ _ =>
          to_local targs n an (from_source sg' al) || to_own targs n an (may_leave sg' al n)
          || to_inner targs n an (from_source sg' al) (may_leave sg' al n)
      | _, _ => false
      end
      && match source (sig_result sg') with
         | Some j => match nth_error al j with
                     | Some a => cle (class false a) Any | None => true end
         | None => true
         end
      && match optid with Some id => cle Clean (temps id) | None => true end
  end.

(** What the callee may release, this function may release. *)

Definition release_ok (a: expr) : bool :=
  match class false a with
  | At j | Within j => is_drop j || (renews sg && is_source j)
  | c => cle (through c) Drop || (renews sg && cle (through c) Source) end.

(** A function that only fills the variable of its result with something new is given nothing that it could store there. So what it has stored
  there is its own, and it may release that again, for example if a later step fails. *)

Definition fills_new : bool :=
  match sig_out sg, source (sig_result sg) with
  | Some _, None => forallb (fun j => negb (comes_from sg j)) (seq O (length (sig_params sg)))
  | _, _ => false end.

(** Whether the fields of such a function were stored before is checked by [writes], in the order of the statements. *)

Definition releases_ok (al: list expr) (sg': fsig) : bool :=
  fills_new || forallb (fun x => match fst x with PDrop => release_ok (snd x) | _ => true end) (combine (sig_params sg') al).

Definition args_ok (al: list expr) (x: entry) : bool :=
  negb (snd x) || forallb (fun y => match sig_out (fst x) with Some n => Nat.eqb n (fst y) | None => false end
                                    || cle (class false (snd y)) Any) (combine (seq O (length al)) al).

(** Such a function can also read what it has stored there, as in [old = *b], and keep that in a variable that holds no pointer of the caller.
  Whether it was stored before is checked by [writes], too. *)

Definition set_ok (id: ident) (a: expr) : bool :=
  cle (class false a) (temps id) || fills_new && cle Clean (temps id) && cle (class false a) Any.

Fixpoint body_ok (s: statement) : bool :=
  match s with
  | Sskip | Sbreak | Scontinue | Sreturn None => true
  | Sassign a1 a2 => store_ok (class true a1) (stored (typeof a1) a2) && spares a1 a2
  | Sset id a => set_ok id a
  | Scall optid a al =>
      numbers_ok a al &&
      match callees a with Some l => forallb (fun x => call_ok optid a al (fst x) && args_ok al x
                                         && releases_ok al (fst x)) l | None => false end
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => body_ok s1 && body_ok s2
  | Sreturn (Some a) =>
      cle (class false a) returned_class
  | Sswitch _ sl => cases_ok sl
  | _ => false
  end
with cases_ok (sl: labeled_statements) : bool :=
  match sl with LSnil => true | LScons _ s sl => body_ok s && cases_ok sl end.

(** The variable that the result is written to must be written completely before the function returns:
  otherwise it could keep an old pointer. It is written as a whole or field by field, so what is
  followed is which of its bytes have been written: all of them, or at least those in some ranges.
  Bytes that are known to hold no tracked pointer count as written: those of numbers, and those of a
  pointer that a test shows to be null.

  [vp] is the parameter that points to that variable, if the body never assigns it. Where a test
  shows that it is null, there is no such variable, and nothing remains to be written. *)

Inductive written_part : Type :=
  | All
  | Part (l: list (Z * Z))
         (c: option (ident * (Z * Z))).   (**r these too, if this temporary is zero *)

Definition covers (x: Z) (i: Z * Z) : bool := (fst i <=? x) && (x <? snd i).
Definition within (l: list (Z * Z)) (i: Z * Z) : bool :=
  existsb (fun j => (fst j <=? fst i) && (snd i <=? snd j)) l.

Definition same_range (i j: Z * Z) : bool := (fst i =? fst j) && (snd i =? snd j).

Definition same_note (c1 c2: option (ident * (Z * Z))) : option (ident * (Z * Z)) :=
  match c1, c2 with
  | Some (x, i), Some (y, j) => if Pos.eqb x y && same_range i j then c1 else None
  | _, _ => None end.

(** What is written on both of two paths. *)

Definition meet (a b: written_part) : written_part :=
  match a, b with
  | All, _ => b
  | _, All => a
  | Part l1 c1, Part l2 c2 =>
      Part (filter (within l2) l1 ++ filter (fun i => within l1 i && negb (within (filter (within l2) l1) i)) l2)
        (same_note c1 c2)
  end.

(** The first byte from [x] on that is in none of the ranges. *)

Fixpoint reach (n: nat) (l: list (Z * Z)) (x: Z) : Z :=
  match n with
  | O => x
  | S n => match find (covers x) l with Some i => reach n l (snd i) | None => x end
  end.

Section WRITTEN.

Variable ce: composite_env.
Variable vp: option ident.

Definition base (w: written_part) : written_part := match w with All => All | Part _ _ => Part nil None end.

Definition whole (a1: expr) : bool :=
  match a1 with
  | Ederef a ty =>
      match class false a with
      | At n => is_out n && match nth_error parms n with
                            | Some (Tpointer ty' _) => proj_sumbool (type_eq ty ty')
                            | _ => false end
      | _ => false
      end
  | _ => false
  end.

(** The bytes of a field of the variable, which can be in a structure inside, and whether the ranges cover all of the variable. *)

Definition field (a1: expr) : option ((Z * Z) * type) :=
  match path ce a1 with
  | Some (Ederef a ty, d, _) =>
      match class false a with
      | At n =>
          match is_out n, nth_error parms n with
          | true, Some (Tpointer ty' _) => if type_eq ty ty' then Some ((d, d + sizeof ce (typeof a1)), ty') else None
          | _, _ => None end
      | _ => None end
  | _ => None
  end.

(** [a] is a field that was written, or the whole variable. *)

Fixpoint filled (w: written_part) (a: expr) : bool :=
  match a with
  | Ecast a _ => filled w a
  | Efield _ _ ty => is_pointer ty && match field a with
                                      | Some (r, _) => match w with All => true | Part l _ => within l r end
                                      | None => false end
  | Ederef _ ty => is_pointer ty && whole a && match w with All => true | _ => false end
  | _ => false
  end.

Definition reads_now (w: written_part) (id: ident) (a: expr) : bool := cle (class false a) (temps id) || filled w a.

Definition releases_now (w: written_part) (a: expr) (al: list expr) : bool :=
  negb fills_new ||
  match callees a with
  | Some l => forallb (fun x => forallb (fun y => match fst y with PDrop => release_ok (snd y) || filled w (snd y) | _ => true end)
                                        (combine (sig_params (fst x)) al)) l
  | None => true end.

(** The fields that are numbers. *)

Definition number_fields (ty: type) : list (Z * Z) :=
  match ty with
  | Tstruct id _ =>
      match ce!id with
      | Some co => flat_map (fun x =>
          match field_offset ce (name_member x) (co_members co), field_type (name_member x) (co_members co) with
          | Errors.OK (d, Full), Errors.OK ty' =>
              if (0 <=? d) && (d + sizeof ce ty' <=? sizeof ce ty) && numbers_only ce 20 ty'
              then (d, d + sizeof ce ty') :: nil else nil
          | _, _ => nil end) (co_members co)
      | None => nil end
  | _ => nil
  end.

Definition full (l: list (Z * Z)) (ty: type) : bool :=
  (let l := l ++ number_fields ty in sizeof ce ty <=? reach (S (length l)) l 0)
  || match pointer_slot ce ty with Some d => existsb (fun i => (fst i <=? d) && (d + 8 <=? snd i)) l | None => false end
  || is_struct ty && match pointer_slots ce ty with Some ds => forallb (fun d => existsb (fun i => (fst i <=? d) && (d + 8 <=? snd i)) l) ds | None => false end.

(** The type of the variable. *)

Definition out_type : option type :=
  match sig_out sg with
  | Some n => match nth_error parms n with Some (Tpointer ty _) => Some ty | _ => None end
  | None => None end.

Definition cover_more (i: Z * Z) (w: written_part) : written_part :=
  match w, out_type with
  | Part l c, Some ty => if full (i :: l) ty then All else Part (i :: l) c
  | _, _ => w
  end.

(** The field that [a] is, if [a] is zero only if that field is a null pointer. *)

Fixpoint null_field (a: expr) : option (Z * Z) :=
  match a with
  | Efield _ _ ty => if is_pointer ty then option_map fst (field a) else None
  | Ecast a ty => if is_pointer ty || is_bool ty then null_field a else None
  | _ => None
  end.

(** The field that is null if the condition [a] is [v]. *)

Fixpoint shown_null (c: option (ident * (Z * Z))) (v: bool) (a: expr) : option (Z * Z) :=
  match a with
  | Etempvar x ty =>
      match c with
      | Some (y, r) => if negb v && Pos.eqb x y && match ty with Tint _ _ _ | Tpointer _ _ => true | _ => false end
                       then Some r else None
      | None => None end
  | Eunop Cop.Onotbool a _ => shown_null c (negb v) a
  | _ => if v then None else null_field a
  end.

Definition refine (v: bool) (a: expr) (w: written_part) : written_part :=
  match w with
  | All => All
  | Part _ c => match shown_null c v a with Some r => cover_more r w | None => w end
  end.

Definition note_set (id: ident) (a: expr) (w: written_part) : written_part :=
  match w with
  | All => All
  | Part l c => Part l (match null_field a with
                        | Some r => Some (id, r)
                        | None => match c with Some (x, _) => if Pos.eqb x id then None else c | None => None end end)
  end.

Definition add_store (a1: expr) (w: written_part) : written_part :=
  match w with
  | All => All
  | Part _ _ => if whole a1 then All else match field a1 with Some r => cover_more (fst r) w | None => w end
  end.

(** What [a] is as a condition, if [vp] is not null. *)

Fixpoint tested (a: expr) : option bool :=
  match a with
  | Etempvar x _ => match vp with Some y => if Pos.eqb x y then Some true else None | None => None end
  | Eunop Cop.Onotbool a _ => option_map negb (tested a)
  | _ => None
  end.

Definition may_set (id: ident) : bool :=
  match vp with Some y => negb (Pos.eqb id y) | None => true end.

(** The call gives the variable to functions that write their own result to it, and leave nothing there that this function may not leave. *)

Definition fills_own (a: expr) (al: list expr) : bool :=
  match callees a, typeof a with
  | Some l, Tfunction targs _ _ =>
      forallb (fun x => cle (from_source (fst x) al) Source && match sig_out (fst x) with
                        | Some n => match nth_error al n, nth_error targs n, vp with
                                    | Some (Etempvar x (Tpointer _ _)), Some (Tpointer _ _), Some y => Pos.eqb x y
                                    | Some (Eaddrof q (Tpointer _ _)), Some (Tpointer _ _), Some y =>
                                        match path ce q with
                                        | Some (Ederef (Etempvar x _) _, _, _) => Pos.eqb x y | _ => false end
                                    | _, _, _ => false end
                        | None => false end) l
  | _, _ => false end.

(** The callee is [malloc] or [free], which do not write to the variable. *)

Variable still: expr -> bool.

(** [still] looks at the whole program, so it is only used where it matters. *)

Definition after_call (a: expr) (w: written_part) : written_part :=
  match w with
  | All => All
  | Part nil _ => Part nil None
  | Part l _ => if still a then Part l None else Part nil None end.

(** What is written after [s], if [w] was before. A called function could write to the variable too,
  so parts do not count after a call, except for those of [still]. In a loop each iteration starts with what was written before
  the loop.

  The end of a [switch] is reached from the end of its cases and with [break]. If the variable is written completely by then,
  this is remembered: [all] says that each [break] must have that. Otherwise, what the cases write does not count. *)

Definition enough (all: bool) (w: written_part) : bool :=
  negb all || match w with All => true | _ => false end.

Fixpoint writes (all: bool) (s: statement) (w: written_part) {struct s} : option written_part :=
  match s with
  | Sskip => Some w
  | Sset id a => if may_set id && reads_now w id a then Some (note_set id a w) else None
  | Sassign a1 _ => Some (add_store a1 w)
  | Scall optid a al => if match optid with Some id => may_set id | None => true end && releases_now w a al
                        then Some (if fills_own a al then All else after_call a w) else None
  | Ssequence s1 s2 => match writes all s1 w with Some w1 => writes all s2 w1 | None => None end
  | Sifthenelse a s1 s2 =>
      match writes all s1 (match tested a with Some false => All | _ => refine true a w end),
            writes all s2 (match tested a with Some true => All | _ => refine false a w end) with
      | Some w1, Some w2 => Some (meet w1 w2)
      | _, _ => None end
  | Sloop s1 s2 =>
      match writes false s1 (base w), writes false s2 (base w) with Some _, Some _ => Some (base w) | _, _ => None end
  | Sbreak => if all then match w with All => Some All | _ => None end else Some All
  | Scontinue => Some All
  | Sreturn _ => match w with All => Some All | _ => None end
  | Sswitch _ sl =>
      if writes_entries true sl false w then Some All
      else if writes_entries false sl false w then Some (base w) else None
  | _ => None
  end
with writes_cases (all: bool) (sl: labeled_statements) (w: written_part) {struct sl} : option written_part :=
  match sl with
  | LSnil => Some w
  | LScons _ s sl => match writes all s w with Some w1 => writes_cases all sl w1 | None => None end
  end
(* from each of the cases on, and from the end if there is no [default] *)
with writes_entries (all: bool) (sl: labeled_statements) (dflt: bool) (w: written_part) {struct sl} : bool :=
  match sl with
  | LSnil => dflt || enough all w
  | LScons o s sl =>
      match writes all s w with
      | Some w1 => match writes_cases all sl w1 with Some w2 => enough all w2 | None => false end
      | None => false end
      && writes_entries all sl (match o with None => true | Some _ => dflt end) w
  end.

Definition writes_all (s: statement) : bool :=
  match writes false s (match sig_out sg with Some _ => if renews sg || moving sg then All else Part nil None | None => All end) with Some All => true | _ => false end.

Lemma add_all: forall a, add_store a All = All.
Proof using. reflexivity. Qed.

Lemma writes_from_all: forall all s w, writes all s All = Some w -> w = All.
Proof using.
  intros all s; revert all. induction s; simpl; intros all w W; try discriminate; try (inv W; auto; fail).
- destruct (_ && _); inv W; auto.
- destruct (_ && _); inv W; destruct (fills_own _ _); auto.
- destruct (writes all s1 All) as [w1 | ] eqn:W1; [ | discriminate]. rewrite (IHs1 _ _ W1) in W. eauto.
- replace (match tested e with Some false => All | _ => All end) with All in W by (destruct (tested e) as [[] | ]; auto).
  replace (match tested e with Some true => All | _ => All end) with All in W by (destruct (tested e) as [[] | ]; auto).
  destruct (writes all s1 All) as [w1 | ] eqn:W1; [ | discriminate]. destruct (writes all s2 All) as [w2 | ] eqn:W2; [ | discriminate].
  rewrite (IHs1 _ _ W1), (IHs2 _ _ W2) in W. inv W. auto.
- destruct (writes false s1 All); [ | discriminate]. destruct (writes false s2 All); inv W. auto.
- destruct all; inv W; auto.
- destruct (writes_entries true l false All); [inv W; auto | ]. destruct (writes_entries false l false All); inv W. auto.
Qed.

Lemma writes_cases_is: forall all sl w, writes_cases all sl w = writes all (seq_of_labeled_statement sl) w.
Proof using. induction sl; simpl; intros; auto. destruct (writes all s w); auto. Qed.

Lemma writes_chosen: forall all z sl w, writes_entries all sl false w = true ->
  exists w1, writes all (seq_of_labeled_statement (select_switch z sl)) w = Some w1 /\ enough all w1 = true.
Proof using.
  intros all z sl w W.
  assert (FST: forall o s sl d, writes_entries all (LScons o s sl) d w = true ->
            (exists w1, writes all (seq_of_labeled_statement (LScons o s sl)) w = Some w1 /\ enough all w1 = true)
            /\ writes_entries all sl (match o with None => true | Some _ => d end) w = true).
  { clear. intros o s sl d W. simpl in W. apply andb_true_iff in W. destruct W as [W1 W2]. split; auto. simpl.
    destruct (writes all s w) as [w1 | ]; [ | discriminate]. rewrite writes_cases_is in W1.
    destruct (writes all _ w1); [eauto | discriminate]. }
  unfold select_switch. destruct (select_switch_case z sl) eqn:F.
- revert W F. generalize false as d. revert l. induction sl; simpl select_switch_case; intros l d W F; [discriminate | ].
  apply FST in W. destruct W as [W1 W2]. destruct o; [destruct (zeq _ _); [inv F; exact W1 | ] | ]; eauto.
- clear F. induction sl; [simpl; eauto | ]. apply FST in W. destruct W as [W1 W2]. destruct o; simpl; auto.
Qed.

End WRITTEN.

(** Parameters start as arguments. The one that the result comes from is not the address
  of a variable if the result has a variable of its own. *)

Definition param_ok (j: nat) (id: ident) (ty: type) : bool :=
  negb (may_point ty) || (is_long ty && cle Clean (temps id)) || cle (At j) (temps id)
  || (is_source j && (plain j || match sig_out sg, source (sig_result sg) with Some _, Some _ => true | _, _ => false end)
      && cle Source (temps id))
  || (is_drop j && plain j && cle Drop (temps id))
  || (is_lent j && plain j && cle Lent (temps id))
  || (plain j && cle Any (temps id)).

Fixpoint params_checked (j: nat) (l: list (ident * type)) : bool :=
  match l with
  | nil => true
  | (id, ty) :: l => param_ok j id ty && params_checked (S j) l
  end.

End CHECK.

(** ** What the classes mean *)

Lemma load_at: forall chunk m b' ofs b o, Mem.loadv chunk m (Vptr b' ofs) = Some (Vptr b o) ->
  ptr_at m b' b (Ptrofs.unsigned ofs).
Proof.
  intros * L. apply loadv_load in L. pose proof (Mem.load_valid_access _ _ _ _ _ L) as [RP _].
  apply Mem.load_result in L. symmetry in L. apply decode_ptr in L. destruct L as (q & n & l & L).
  exists o, q, n; split.
- apply RP. destruct chunk; simpl; lia.
- destruct (size_chunk_nat chunk) eqn:SZ; simpl in L; congruence.
Qed.

Section CLASSES.

Variables (ge: genv) (T P: block -> Prop).
Variables (sg: fsig) (vargs: list val) (m0: mem).
Variable vars: locals.
Variable temps: ident -> cls.
Variable e: env.

Definition own_var (b: block) : Prop := exists x ty, e!x = Some (b, ty).
Definition may_return (b: block) : Prop := in_source P sg vargs m0 b.
Definition may_drop (b: block) : Prop := droppable P sg vargs m0 b.
Definition was_lent (b: block) : Prop := lent P sg vargs m0 b.
Definition inner (b: block) : Prop :=
  exists j b1 o, nth_error (sig_params sg) j = Some PDrop /\ nth_error vargs j = Some (Vptr b1 o)
    /\ P b1 /\ ptr_in m0 b1 b.

Lemma inner_drop: forall b, inner b -> may_drop b.
Proof. intros b (j & b1 & o & A & B & C). exists j, b1, o. auto. Qed.

Lemma drop_lent: forall b, may_drop b -> was_lent b.
Proof. intros b (j & b1 & o & A & B & C). exists j, PDrop, b1, o. split; auto. split; auto. discriminate. Qed.

Definition allows (c: cls) (b: block) : Prop :=
  match c with Clean => ~ T b | Source => T b -> may_return b
  | Inner => T b -> inner b
  | Drop => T b -> may_drop b
  | Lent => T b -> was_lent b
  | _ => True end.

Definition fits (c: cls) (b: block) (o: ptrofs) : Prop :=
  match c with
  | Clean | Source | Inner | Drop | Lent | Any => ~ P b /\ ~ own_var b /\ allows c b
  | At j => nth_error vargs j = Some (Vptr b o)
  | Within j => exists o', nth_error vargs j = Some (Vptr b o')
  | Echo j => (exists o', nth_error vargs j = Some (Vptr b o'))
      \/ (~ P b /\ ~ own_var b /\ (T b -> may_return b))
  | Mixed j => (exists o', nth_error vargs j = Some (Vptr b o'))
      \/ (~ P b /\ ~ own_var b /\ (T b -> may_return b \/ was_lent b))
  | Local x => exists ty, e!x = Some (b, ty)
  | Top => True
  end.

Lemma cle_fits: forall a c b o, cle a c = true -> fits a b o -> fits c b o.
Proof using. clear vars temps.
  intros a c b o LE F. pose proof (inner_drop b). pose proof (drop_lent b).
  destruct a, c; simpl in LE; try discriminate; simpl in *; auto; try tauto;
  try (apply Nat.eqb_eq in LE; subst; first [solve [eauto] | tauto]; fail);
  try (apply Pos.eqb_eq in LE; subst; eauto; fail).
Qed.

(** What a variable gets by [set_ok]. *)

Lemma set_fits: forall id a b o, set_ok sg vars temps id a = true -> fits (class sg vars temps false a) b o ->
  (fills_new sg = true -> cle (class sg vars temps false a) (temps id) = true \/ ~ T b) ->
  fits (temps id) b o.
Proof using.
  intros id a b o SO F Z. unfold set_ok in SO. rewrite !orb_true_iff, !andb_true_iff in SO.
  destruct SO as [SO | [[FN C1] C2]]; [eapply cle_fits; eauto | ].
  destruct (Z FN) as [L | NT]; [eapply cle_fits; eauto | ].
  apply (cle_fits _ _ _ _ C2) in F. eapply cle_fits; [exact C1 | ]. simpl in *. tauto.
Qed.

Lemma cle_allows: forall a c b, cle a (flat c) = true -> allows a b -> allows (flat c) b.
Proof.
  intros a c b LE A. pose proof (inner_drop b). pose proof (drop_lent b).
  destruct a, c; simpl in *; try discriminate; tauto.
Qed.

Lemma le_allows: forall a c b, cle a c = true -> allows a b -> allows c b.
Proof.
  intros a c b LE A. pose proof (inner_drop b). pose proof (drop_lent b).
  destruct a, c; simpl in *; try discriminate; auto; tauto.
Qed.

Lemma join_allows: forall a c b, allows a b \/ allows c b -> allows (join a c) b.
Proof.
  intros a c b F. unfold join.
  destruct (filter _ _) as [ | x l] eqn:X; [exact I | ].
  assert (Y: In x (x :: l)) by (left; auto). rewrite <- X in Y. apply filter_In in Y.
  destruct Y as [_ Y]. apply andb_true_iff in Y. destruct Y as [Y1 Y2].
  destruct F as [F | F]; [exact (le_allows _ _ _ Y1 F) | exact (le_allows _ _ _ Y2 F)].
Qed.

Lemma blur_fits: forall c b o o', fits c b o -> fits (blur c) b o'.
Proof. destruct c; simpl; eauto. Qed.

Lemma join_fits: forall a c b o, fits a b o \/ fits c b o -> fits (join a c) b o.
Proof.
  intros a c b o F. unfold join.
  destruct (filter _ _) as [ | x l] eqn:X; [exact I | ].
  assert (Y: In x (x :: l)) by (left; auto). rewrite <- X in Y. apply filter_In in Y.
  destruct Y as [_ Y]. apply andb_true_iff in Y. destruct Y as [Y1 Y2].
  destruct F as [F | F]; [exact (cle_fits _ _ _ _ Y1 F) | exact (cle_fits _ _ _ _ Y2 F)].
Qed.

(** *** What holds while the body runs *)

Hypothesis VARS: forall x, e!x = None <-> vars x = None.

(** The numbers in the caller's variables, and in those of the function. *)

Variable Nu: block -> Z -> Prop.

Definition numbers_here (b: block) (x: Z) : Prop :=
  Nu b x \/ exists y ty, e!y = Some (b, ty) /\ numeric ge ty x.

Record memory_ok (m: mem) : Prop := {
  mo_valid: forall b, Mem.valid_block m0 b -> Mem.valid_block m b;
  mo_perm: forall b x q, Mem.valid_block m0 b -> Mem.perm m b x Max q -> Mem.perm m0 b x Max q;
  mo_points: forall b' b, ptr_in m b' b -> Mem.valid_block m b /\ ~ P b /\ ~ own_var b;
  mo_outside: forall b' b, ptr_in m b' b -> T b -> ~ own_var b' ->
    ptr_in m0 b' b \/ (target sg vargs b' /\ may_return b);
  mo_vars: forall x b ty c, e!x = Some (b, ty) -> vars x = Some c ->
    Mem.valid_block m b /\ (forall o, Mem.perm m b o Max Nonempty -> 0 <= o < sizeof ge ty)
    /\ forall b1, ptr_in m b b1 -> allows (flat c) b1;
  mo_frees: forall b x k q, T b -> ~ may_drop b -> Mem.perm m0 b x k q -> Mem.perm m b x k q;
  mo_numbers: numbers_clean T numbers_here m
}.

Definition temps_ok (m: mem) (le: temp_env) : Prop := forall id b o,
  le!id = Some (Vptr b o) -> Mem.valid_block m b /\ fits (temps id) b o.

(** The variable for the result holds only what it should. *)

Definition written_ok (m: mem) : Prop := forall b' b,
  target sg vargs b' -> ptr_in m b' b -> T b -> may_return b.

Definition written_bytes (l: list (Z * Z)) (m: mem) : Prop :=
  forall b' o b x, target_at sg vargs b' o -> existsb (covers x) l = true ->
    ptr_at m b' b (Ptrofs.unsigned o + x) -> T b -> may_return b.

Lemma at_target: forall b o, target_at sg vargs b o -> target sg vargs b.
Proof using. intros b o (n & A). exists n, o. exact A. Qed.

Definition zero (v: val) : Prop := v = Vint Int.zero \/ v = Vlong Int64.zero.

Definition written_in (w: written_part) (m: mem) (le: temp_env) : Prop :=
  match w with
  | All => written_ok m
  | Part l c => written_bytes l m
      /\ forall x i v, c = Some (x, i) -> le!x = Some v -> zero v -> written_bytes (i :: nil) m
  end.

Lemma written_ok_bytes: forall l m, written_ok m -> written_bytes l m.
Proof. intros l m WO b' o b x TG _ I TB. eapply WO; eauto; [eapply at_target; eauto | apply ptr_in_at; eauto]. Qed.

Lemma written_ok_in: forall w m le, written_ok m -> written_in w m le.
Proof. intros [ | l c] m le WO; auto. split; intros; apply written_ok_bytes; auto. Qed.

Lemma within_covers: forall l i x, within l i = true -> covers x i = true -> existsb (covers x) l = true.
Proof.
  unfold within, covers. intros l i x W C. apply existsb_exists in W. destruct W as (j & I & J).
  apply existsb_exists. exists j. split; auto.
  rewrite andb_true_iff, !Z.leb_le in J. rewrite andb_true_iff, Z.leb_le, Z.ltb_lt in *. lia.
Qed.

Lemma same_note_true: forall c1 c2 r, same_note c1 c2 = Some r -> c1 = Some r /\ c2 = Some r.
Proof.
  unfold same_note, same_range. intros [[x [a b]] | ] [[y [a' b']] | ] r E; try discriminate. simpl in E.
  destruct (_ && _) eqn:Q; inv E. rewrite !andb_true_iff, !Z.eqb_eq in Q. destruct Q as [Q [Q1 Q2]].
  apply Pos.eqb_eq in Q. subst. auto.
Qed.

Lemma written_meet: forall w1 w2 m le, written_in w1 m le \/ written_in w2 m le -> written_in (meet w1 w2) m le.
Proof.
  intros [ | l1 c1] [ | l2 c2] m le [WO | WO]; cbn [meet]; auto;
  try (apply (written_ok_in (Part _ _)); exact WO);
  destruct WO as [WO NO]; split;
  try (intros x i v E; apply same_note_true in E; destruct E; eapply NO; eauto; fail);
  intros b' o b x TG C; revert TG; apply existsb_exists in C; destruct C as (i & I & C);
  apply in_app_or in I; destruct I as [I | I]; apply filter_In in I; destruct I as [I J];
  try (apply andb_true_iff in J; destruct J as [J _]); intros TG; apply (WO b' o b x TG);
  first [eapply within_covers; eauto; fail | apply existsb_exists; exists i; split; auto].
Qed.

Lemma written_nothing: forall m le, written_in (Part nil None) m le.
Proof. intros m le. split; [intros b' o b x _ C | intros x i v C]; discriminate. Qed.

Lemma written_base: forall w m le, written_in w m le -> written_in (base w) m le.
Proof. intros [ | l c] m le WO; auto. apply written_nothing. Qed.

Lemma reach_covers: forall n l x y, x <= y < reach n l x -> existsb (covers y) l = true.
Proof.
  induction n; simpl; intros l x y R; [lia | ].
  destruct (find _ _) as [i | ] eqn:F; [ | lia]. apply find_some in F. destruct F as [I C].
  destruct (Z_lt_dec y (snd i)); [ | eapply IHn; split; [ | apply R]; lia].
  apply existsb_exists. exists i. split; auto. unfold covers in *.
  rewrite andb_true_iff, Z.leb_le, Z.ltb_lt in *. lia.
Qed.

Variable fd: fundef.
Hypothesis WC: well_called ge T P Nu fd sg vargs m0.
Hypothesis FRESH: forall b, own_var b -> ~ Mem.valid_block m0 b.

Hypothesis APART: forall x y b tx ty, e!x = Some (b, tx) -> e!y = Some (b, ty) -> x = y.

(** [part] is right. *)

Definition part_right : Prop :=
  (forall ty x, no_pointers vars ty = true -> 0 <= x < sizeof ge ty -> number ge ty x)
  /\ (forall ty d ty1 x, rest_numbers vars ty d ty1 = true -> 0 <= x < sizeof ge ty ->
        d <= x < d + sizeof ge ty1 \/ number ge ty x)
  /\ forall a r d ex, part vars a = Some (r, d, ex) ->
  path ge a = Some (r, d, ex) /\ is_struct (typeof r) = true
  /\ ((exists x ty, r = Evar x ty) \/ exists x ty' ty j targs tres cc att,
        r = Ederef (Etempvar x ty') ty /\ temps x = At j
        /\ type_of_fundef fd = Tfunction targs tres cc /\ nth_error targs j = Some (Tpointer ty att)).

Hypothesis PARTS: part_right.
Hypothesis SIMPLE: forall x b ty, not_struct vars x = true -> e!x = Some (b, ty) -> is_struct ty = false.

Variable f: function.
Hypothesis BODY: type_of_fundef fd = type_of_function f.
Notation parms := (type_of_params (fn_params f)).

Lemma target_follows: forall b, target sg vargs b -> P b \/ ~ T b /\ forall c, T c -> ~ may_return c.
Proof.
  intros b (n & o & S & N). destruct (co_target _ _ _ _ _ _ _ _ WC _ S)
    as [Q | (b1 & o1 & targs & tres & cc & ty & a & N1 & P1 & _)]; [exfalso; eapply Q; eauto | ].
  assert (b1 = b) by congruence. subst b1. exact P1.
Qed.

Lemma target_private: forall b c, target sg vargs b -> T c -> may_return c -> P b.
Proof. intros b c TG TC R. destruct (target_follows _ TG) as [X | [_ X]]; auto. exfalso. eapply X; eauto. Qed.

Lemma target_untracked: forall b, target sg vargs b -> ~ T b.
Proof.
  intros b TG TB. destruct (target_follows _ TG) as [X | [X _]]; auto. eapply co_tracked in TB; eauto. tauto.
Qed.

Lemma target_valid: forall b, target sg vargs b -> Mem.valid_block m0 b.
Proof. intros b (n & o & S & N). eapply co_args; eauto. Qed.

Lemma arg_outside: forall j b o, nth_error vargs j = Some (Vptr b o) -> ~ own_var b.
Proof. intros j b o N V. eapply FRESH; eauto. eapply co_args; eauto. Qed.

Lemma apart_true: forall b1 b, apart sg = true -> target sg vargs b1 -> may_return b -> False.
Proof using.
  unfold apart; intros b1 b A (n & o & X & _) (j & b2 & o2 & Y & _). rewrite X in A.
  apply comes_from_cases in Y. destruct Y as [Y | (Y & md & _ & RN)]; rewrite Y in A; [discriminate | ].
  destruct md; try discriminate RN; simpl in RN; rewrite RN in A; rewrite ?orb_true_r in A; discriminate.
Qed.

Lemma is_drop_true: forall j, is_drop sg j = true ->
  nth_error (sig_params sg) j = Some PDrop /\ apart sg = true.
Proof using.
  unfold is_drop; intros j D. destruct (nth_error _ j) as [[] | ]; try discriminate. auto.
Qed.

Lemma is_lent_true: forall j, is_lent sg j = true ->
  (exists md, nth_error (sig_params sg) j = Some md /\ md <> PIgnore)
  /\ (apart sg = true \/ (source (sig_result sg) = None /\ (renews sg = true \/ moving sg = true))).
Proof using.
  unfold is_lent; intros j D.
  assert (X: apart sg || renews sg || moving sg = true) by (destruct (nth_error _ j) as [[] | ]; auto; discriminate).
  split; [destruct (nth_error _ j) as [[] | ]; try discriminate; eexists; split; try reflexivity; discriminate | ].
  rewrite !orb_true_iff in X. destruct X as [[X | X] | X]; auto; right.
- destruct (renews_out _ X) as (n & _ & RO & _). rewrite RO. auto.
- destruct (moving_out _ X) as (n & _ & RO & _). rewrite RO. auto.
Qed.

(** What the variable for the result may hold of the caller was given to this function. *)

Lemma return_lent: forall b1 b, (apart sg = true \/ (source (sig_result sg) = None /\ (renews sg = true \/ moving sg = true))) ->
  target sg vargs b1 -> may_return b -> was_lent b.
Proof using.
  intros b1 b [A | (SN & _)] TG R; [exfalso; eapply apart_true; eauto | ].
  destruct R as (j & b2 & o & C & N & X). apply comes_from_cases in C.
  destruct C as [C | (_ & md & M & HO)]; [congruence | ].
  exists j, md, b2, o. split; auto. split; auto. intros ->. discriminate.
Qed.

Lemma reused_lent: forall b, renews sg || moving sg = true -> may_return b -> was_lent b.
Proof using.
  intros b M R. destruct R as (j & b2 & o & C & N & X). apply comes_from_cases in C.
  destruct C as [C | (_ & md & Q & HO)].
- exfalso. apply orb_true_iff in M. destruct M as [M | M].
  + destruct (renews_out _ M) as (n & _ & RO & _). rewrite RO in C. discriminate.
  + destruct (moving_out _ M) as (n & _ & RO & _). rewrite RO in C. discriminate.
- exists j, md, b2, o. split; auto. split; auto. intros ->. discriminate.
Qed.

(** What is read through a pointer. *)

Lemma contents_ok: forall m c b o b1, memory_ok m -> fits c b o -> ptr_in m b b1 ->
  Mem.valid_block m b1 /\ forall o1, fits (contents sg vars c) b1 o1.
Proof.
  intros m c b o b1 MO F I. destruct (mo_points _ MO _ _ I) as (V & NP & NL). split; auto.
  assert (Y: forall d, allows (flat d) b1 -> forall o1, fits (flat d) b1 o1)
    by (intros d A o1; destruct d; simpl in *; auto).
  assert (OUT: ~ P b -> ~ own_var b -> ~ T b1).
  { intros N1 N2 TB. destruct (mo_outside _ MO _ _ I TB N2) as [O | [TG R]].
    - destruct (co_memory _ _ _ _ _ _ _ _ WC _ _ O) as (_ & _ & Z). auto.
    - apply N1. eapply target_private; eauto. }
  assert (ARG: forall j o', nth_error vargs j = Some (Vptr b o') -> forall o1, fits (given sg j) b1 o1).
  { intros j o' N o1.
    assert (Z: T b1 -> (ptr_in m0 b b1 /\ P b) \/ (target sg vargs b /\ may_return b1)).
    { intros TB. destruct (mo_outside _ MO _ _ I TB (arg_outside _ _ _ N)) as [O | [TG R]]; auto.
      left. split; auto. eapply co_memory; eauto. }
    unfold given. destruct (is_source sg j) eqn:SR;
      [ | destruct (is_drop sg j) eqn:DR; [ | destruct (is_lent sg j) eqn:LN]];
    simpl; split; auto; split; auto; intros TB; destruct (Z TB) as [[O PB] | [TG R]]; auto.
    - exists j, b, o'; auto.
    - apply is_drop_true in DR. destruct DR. exists j, b, o'; auto.
    - apply is_drop_true in DR. destruct DR as [_ DR]. exfalso; eapply apart_true; eauto.
    - apply is_lent_true in LN. destruct LN as [(md & A & B) _]. exists j, md, b, o'; tauto.
    - apply is_lent_true in LN. destruct LN as [_ LN]. eapply return_lent; eauto. }
  assert (MXD: forall j, fits (Mixed j) b o -> forall o1, fits (reused sg j) b1 o1).
  { clear F. intros j F. simpl in F. unfold reused.
  destruct (is_lent sg j && _) eqn:LN; intros o1; simpl; split; auto; split; auto.
  intros TB. apply andb_true_iff in LN. destruct LN as [LN RM].
  destruct F as [(o' & N) | (N1 & N2 & _)]; [ | exfalso; eapply OUT; eauto].
  destruct (mo_outside _ MO _ _ I TB (arg_outside _ _ _ N)) as [O | [TG R]]; [ | apply reused_lent; auto].
  apply is_lent_true in LN. destruct LN as [(md & A & B) _]. exists j, md, b, o'.
  split; auto. split; auto. split; auto. right. split; auto. eapply co_memory; eauto. }
  destruct c; simpl in F |- *;
    try (intros; split; auto; split; auto; apply OUT; tauto).
- eapply ARG; eauto.
- destruct F as (o' & N). eapply ARG; eauto.
- intros o1. unfold echoes. destruct (sig_echo sg && is_source sg j) eqn:ES.
  { simpl. split; auto. split; auto. intros TB. apply andb_true_iff in ES. destruct ES as [_ ES].
    destruct F as [(o' & N) | (N1 & N2 & _)]; [ | exfalso; eapply OUT; eauto].
    destruct (mo_outside _ MO _ _ I TB (arg_outside _ _ _ N)) as [O | [TG R]]; auto.
    exists j, b, o'. split; auto. split; auto. right. split; auto. eapply co_memory; eauto. }
  revert o1. apply MXD. destruct F as [F | (N1 & N2 & F)]; [left; exact F | right; auto].
- apply MXD. exact F.
- destruct F as (ty & EX). destruct (vars x) as [d | ] eqn:VX.
  + apply Y. eapply mo_vars; eauto.
  + apply VARS in VX. congruence.
Qed.

(** *** Numbers *)

(** What [part] says of an l-value: in the variable [loc], or in memory that is not private, the
  variable that it is part of starts at [o0]. *)

Lemma part_ok: forall m le a loc ofs bf r d ex, temps_ok m le ->
  eval_lvalue ge e le m a loc ofs bf -> part vars a = Some (r, d, ex) ->
  bf = Full /\ path ge a = Some (r, d, ex)
  /\ ((~ P loc /\ ~ own_var loc) \/ exists o0, Ptrofs.unsigned ofs = o0 + d /\ 0 <= o0
      /\ o0 + sizeof ge (typeof r) <= Ptrofs.max_unsigned
      /\ (forall x, number ge (typeof r) x -> numbers_here loc (o0 + x))
      /\ (own_var loc \/ (exists x ty' ty j, r = Ederef (Etempvar x ty') ty /\ temps x = At j /\ sig_out sg = Some j)
          -> forall x, 0 <= x < sizeof ge (typeof r) -> numbers_here loc (o0 + x) -> number ge (typeof r) x)).
Proof.
  intros m le a loc ofs bf r d ex TO LV PA. destruct (proj2 (proj2 PARTS) _ _ _ _ PA) as (PT & ST & RK).
  destruct (path_eval _ _ _ _ _ _ _ _ LV _ _ _ PT) as (-> & o0 & LR & OE).
  split; auto. split; auto.
  assert (RO: root_ok ge r = true) by (destruct (path_root _ _ _ _ _ PT) as [[X _] | [X _]]; exact X).
  destruct RK as [(x & ty & ->) | (x & ty' & ty & j & targs & tres & cc & att & -> & TA & FT & NT)].
- destruct (root_whole _ _ _ _ _ _ _ RO ltac:(eauto) LR) as (-> & B1). specialize (OE B1).
  rewrite Ptrofs.unsigned_zero in *. simpl in *. inv LR.
  + right. exists 0. split; auto. split; [lia | ]. split; auto.
    match goal with X: e!x = Some _ |- _ => rename X into EX end.
    split. { intros y N. right. exists x, ty. split; auto. split; auto. }
    intros _ y _ NY. change (0 + y) with y in NY. destruct NY as [N | (x' & t' & EX' & _ & N)].
    * exfalso. eapply FRESH. exists x, ty; eauto. eapply co_private; eauto. eapply co_places; eauto.
    * assert (x' = x) by (eapply APART; eauto). subst x'. congruence.
  + left. match goal with X: Genv.find_symbol _ _ = Some _ |- _ => destruct (co_globals _ _ _ _ _ _ _ _ WC _ _ X) as (V & _ & NP) end.
    split; auto. intros L. eapply FRESH; eauto.
- simpl in *. inv LR.
  match goal with X: eval_expr _ _ _ _ _ _ |- _ => inv X end;
    [ | match goal with X: eval_lvalue _ _ _ _ (Etempvar _ _) _ _ _ |- _ => inv X end].
  match goal with X: le!x = Some _ |- _ => destruct (TO _ _ _ X) as (_ & F) end. rewrite TA in F. simpl in F.
  destruct (classic (P loc)) as [PL | NP]; [ | left; split; auto; intros L; eapply FRESH; eauto; eapply co_args; eauto].
  right. destruct (co_fields _ _ _ _ _ _ _ _ WC _ _ _ _ _ _ _ F PL FT NT ST) as (B1 & N1). cbn [pointee] in B1, N1.
  exists (Ptrofs.unsigned o0). split; [auto | ]. split; [apply Ptrofs.unsigned_range_2 | ]. split; auto.
  split. { intros y N. left. auto. }
  intros [L | TG]. { exfalso. eapply FRESH; eauto. eapply co_args; eauto. }
  destruct TG as (y & t1 & t2 & i & Q & TI & SO). inv Q. assert (i = j) by congruence. subst i.
  destruct (co_target _ _ _ _ _ _ _ _ WC _ SO)
    as [Q | (b1 & o1 & targs' & tres' & cc' & ty1 & a1 & M1 & _ & M2 & M3 & _ & _ & _ & M4)]; [exfalso; eapply Q; eauto | ].
  assert (targs' = targs) by congruence. subst targs'. rewrite NT in M3. inv M3. rewrite F in M1. inv M1.
  intros z RZ [N | (x' & t' & EX' & _)]; [apply M4; auto | ].
  exfalso. eapply FRESH; [exists x', t'; eauto | ]. eapply co_args; eauto.
Qed.

(** A number that is loaded from such a place. *)

Lemma number_loaded: forall m le a loc ofs bf r d v, memory_ok m -> temps_ok m le ->
  eval_lvalue ge e le m a loc ofs bf -> part vars a = Some (r, d, true) -> is_long (typeof a) = true ->
  deref_loc (typeof a) m loc ofs bf v -> forall b o, v = Vptr b o ->
  Mem.valid_block m b /\ ~ P b /\ ~ own_var b /\ ~ T b.
Proof.
  intros m le a loc ofs bf r d v MO TO LV PA LG DL b o ->.
  destruct (part_ok _ _ _ _ _ _ _ _ _ TO LV PA) as (-> & PT & W).
  destruct (typeof a) as [ | | s a' | | | | | | ] eqn:TA; try discriminate LG. inv DL; try discriminate.
  match goal with X: access_mode _ = _ |- _ => inv X end.
  match goal with X: Mem.loadv _ _ _ = _ |- _ => apply loadv_load in X; pose proof (load_ptr_at _ _ _ _ _ _ X) as I end.
  assert (IN: ptr_in m loc b) by (apply ptr_in_at; eauto).
  destruct (mo_points _ MO _ _ IN) as (V & NP & NL). split; auto. split; auto. split; auto. intros TB.
  destruct W as [[N1 N2] | (o0 & OE & _ & _ & N1 & _)].
- destruct (mo_outside _ MO _ _ IN TB N2) as [O | [TG R]].
  + destruct (co_memory _ _ _ _ _ _ _ _ WC _ _ O) as (_ & _ & Z). auto.
  + apply N1. eapply target_private; eauto.
- eapply (mo_numbers _ MO); [ | exact I | exact TB].
  rewrite OE. apply N1. replace d with (d + 0) by lia. apply (path_number _ _ _ _ _ _ PT eq_refl).
  rewrite TA. apply number_long. change (sizeof ge (Tlong s a')) with 8. lia.
Qed.

(** *** Expressions *)

Section EXPR.

Variables (m: mem) (le: temp_env).
Hypothesis MO: memory_ok m.
Hypothesis TO: temps_ok m le.

Lemma global_ok: forall x b, Genv.find_symbol ge x = Some b ->
  Mem.valid_block m b /\ forall o, fits Clean b o.
Proof.
  intros x b S. destruct (co_globals _ _ _ _ _ _ _ _ WC _ _ S) as (V & NT & NP).
  split. eapply mo_valid; eauto. simpl. split; auto. split; auto. intros L. eapply FRESH; eauto.
Qed.

Theorem class_ok:
  (forall a v, eval_expr ge e le m a v -> forall b o, v = Vptr b o ->
     Mem.valid_block m b /\ fits (class sg vars temps false a) b o)
  /\ (forall a b o bf, eval_lvalue ge e le m a b o bf ->
     Mem.valid_block m b /\ fits (class sg vars temps true a) b o).
Proof.
  assert (BIN: forall op a1 a2 ty v1 v2 b o, eval_expr ge e le m a1 v1 -> eval_expr ge e le m a2 v2 ->
    (forall b o, v1 = Vptr b o -> Mem.valid_block m b /\ fits (class sg vars temps false a1) b o) ->
    (forall b o, v2 = Vptr b o -> Mem.valid_block m b /\ fits (class sg vars temps false a2) b o) ->
    computed ge op v1 (typeof a1) v2 (typeof a2) m (Vptr b o) ->
    Mem.valid_block m b /\ fits (class sg vars temps false (Ebinop op a1 a2 ty)) b o).
  { intros * E1 E2 I1 I2 C. simpl.
    set (c := blur (class sg vars temps false a1)). set (d := blur (class sg vars temps false a2)).
    apply (summed_ptr c d (if never a2 then c else if never a1 then d else join c d) Clean) in C.
    destruct C as [((o1 & ->) & Z) | ((o2 & ->) & Z)];
    [destruct (I1 _ _ eq_refl) as (V & F) | destruct (I2 _ _ eq_refl) as (V & F)];
    (split; [exact V | ]); apply blur_fits with (o' := o) in F;
    (destruct Z as [-> | ->]; [exact F | ]);
    (destruct (never a2) eqn:N2; [first [exact F | exfalso; eapply (never_ptr _ _ _ _ _ _ E2 N2); reflexivity] | ]);
    (destruct (never a1) eqn:N1; [first [exact F | exfalso; eapply (never_ptr _ _ _ _ _ _ E1 N1); reflexivity] | ]);
    auto using join_fits. }
  apply eval_expr_lvalue_ind; intros; try discriminate.
- (* temporary *) subst. apply TO; auto.
- (* address *) inv H1. auto.
- (* unary *) subst. exfalso. eapply unary_ptr; eauto.
- (* binary *)
  subst. eapply BIN; eauto. left; eauto.
- (* cast *) subst. apply cast_ptr in H1. auto.
- (* l-value *)
  subst. destruct H0 as (V & F). destruct (number_load vars a) eqn:NL.
  { assert (CL: class sg vars temps false a = Clean).
    { inv H; simpl; unfold number_load in NL; simpl in NL; destruct (is_long _) eqn:LG; try discriminate NL; simpl in NL;
      try (destruct (part vars _) as [[[r d] []] | ] eqn:PA; try discriminate NL; destruct (proj2 (proj2 PARTS) _ _ _ _ PA) as (PT & ST & _);
           simpl in PT; destruct (root_ok _ _); inv PT; simpl in ST; destruct ty; discriminate);
      unfold number_load; simpl; rewrite LG; simpl; rewrite NL; reflexivity. }
    rewrite CL. unfold number_load in NL. apply andb_true_iff in NL. destruct NL as [LG NL].
    destruct (part vars a) as [[[r d] []] | ] eqn:PA; try discriminate NL.
    destruct (number_loaded _ _ _ _ _ _ _ _ _ MO TO H PA LG H1 _ _ eq_refl) as (X1 & X2 & X3 & X4).
    split; auto. simpl. auto. }
  assert (X: exists ty l, typeof a = ty /\ class sg vars temps true a = l
             /\ class sg vars temps false a = if loads ty then if may_point ty then contents sg vars l else Clean else l).
  { inv H; simpl; do 2 eexists; split; try reflexivity; split; try reflexivity;
    rewrite ?NL; unfold got; destruct (loads ty); reflexivity. }
  destruct X as (ty & l & X1 & X2 & X3). rewrite X3. rewrite X2 in F. rewrite X1 in H1.
  unfold loads. inv H1; match goal with X: access_mode _ = _ |- _ => rewrite X | _ => idtac end; auto.
  + match goal with X: Mem.loadv _ _ _ = _ |- _ => 
      rewrite (load_points _ _ _ _ _ _ _ ltac:(eassumption) X); apply loadv_load, load_ptr in X; rename X into LP end.
    destruct (contents_ok _ _ _ _ _ MO F LP); auto.
  + exfalso. match goal with X: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv X end.
- (* an answer *) subst. eapply BIN; eauto. right; eauto.
- (* from outside *)
  destruct (H0 _ _ H2) as (id & G). destruct (global_ok _ _ G) as (V & F). split; auto.
  replace (class sg vars temps false (Ederef (Econst_long Int64.zero ty0) ty)) with Clean; auto.
  simpl. unfold got. simpl. destruct (loads ty), (may_point ty); reflexivity.
- (* local variable *)
  simpl. destruct (vars id) eqn:VX; [ | apply VARS in VX; congruence].
  split; [ | simpl; eauto]. eapply mo_vars; eauto.
- (* global variable *)
  simpl. apply VARS in H. rewrite H. assert (X: Mem.valid_block m l /\ forall o, fits Clean l o) by (eapply global_ok; eauto).
  destruct X as [V F]. split; auto.
- (* dereference *) simpl. auto.
- (* field of a structure *)
  simpl. destruct (H0 _ _ eq_refl) as (V & F). split; auto. eapply blur_fits; eauto.
- (* field of a union *)
  simpl. destruct (H0 _ _ eq_refl) as (V & F). split; auto. eapply blur_fits; eauto.
Qed.

End EXPR.

Lemma allows_untracked: forall c b, ~ T b -> allows c b.
Proof. destruct c; simpl; tauto. Qed.

Lemma fits_flat: forall c d b o, cle c (flat d) = true -> fits c b o ->
  ~ P b /\ ~ own_var b /\ allows (flat d) b.
Proof. intros c d b o L F. apply (cle_fits _ _ _ _ L) in F. destruct d; simpl in *; tauto. Qed.

Lemma return_drop: forall b, renews sg = true -> may_return b -> may_drop b.
Proof using. clear. intros b R M. apply renewed; auto. Qed.

Lemma is_out_true: forall j, is_out sg j = true -> sig_out sg = Some j.
Proof using.
  unfold is_out; intros j S. destruct (sig_out sg); [ | discriminate].
  apply Nat.eqb_eq in S; congruence.
Qed.

Lemma var_contents: forall x b ty, e!x = Some (b, ty) -> exists c, vars x = Some c.
Proof.
  intros x b ty X. destruct (vars x) eqn:V; eauto. apply VARS in V. congruence.
Qed.

(** *** Assignments *)

Lemma store_fits: forall l c loc ofs b o,
  store_ok sg vars l c = true -> fits l loc ofs -> fits c b o ->
  ~ P b /\ ~ own_var b /\ (T b ->
    (exists x ty d, e!x = Some (loc, ty) /\ vars x = Some d /\ allows (flat d) b)
    \/ (target sg vargs loc /\ may_return b)).
Proof.
  intros l c loc ofs b o SO FL FC.
  assert (CL: cle c Clean = true -> ~ P b /\ ~ own_var b /\ ~ T b).
  { intros X. apply (cle_fits _ _ _ _ X) in FC. exact FC. }
  assert (AR: forall j, cle c Clean || (is_out sg j && cle c Source) = true ->
    (exists o', nth_error vargs j = Some (Vptr loc o')) ->
    ~ P b /\ ~ own_var b /\ (T b -> target sg vargs loc /\ may_return b)).
  { intros j X (o' & N). apply orb_true_iff in X. destruct X as [X | X].
    - destruct (CL X) as (A & B & C). tauto.
    - apply andb_true_iff in X. destruct X as [X1 X2]. apply is_out_true in X1.
      apply (cle_fits _ _ _ _ X2) in FC. destruct FC as (A & B & C).
      split; auto. split; auto. intros TB. split; auto. exists j, o'; auto. }
  destruct l; simpl in SO, FL; try (destruct (CL SO) as (A & B & C); tauto).
- destruct (AR j SO) as (A & B & C); eauto.
- destruct (AR j SO FL) as (A & B & C). tauto.
- destruct (vars x) as [d | ] eqn:VX; [ | discriminate]. destruct FL as (ty & X).
  destruct (fits_flat _ _ _ _ SO FC) as (A & B & C). split; auto. split; auto.
  intros _. left. eauto 6.
Qed.

Lemma given_ok: forall m le ty a b o, memory_ok m -> temps_ok m le -> eval_expr ge e le m a (Vptr b o) ->
  given_struct sg parms vars temps ty a = true ->
  ~ P b /\ ~ own_var b \/ (P b /\ Ptrofs.unsigned o + sizeof ge ty <= Ptrofs.max_unsigned)
    /\ forall x, number ge ty x -> Nu b (Ptrofs.unsigned o + x).
Proof.
  intros m le ty a b o MO TO EV G. unfold given_struct in G.
  destruct (proj1 (class_ok m le MO TO) _ _ EV _ _ eq_refl) as (_ & F).
  destruct (class sg vars temps false a); try discriminate G. simpl in F.
  destruct (nth_error parms j) as [t | ] eqn:NP; [ | discriminate G].
  destruct (classic (P b)) as [PB | NB]; [right | left; split; auto; eapply arg_outside; eauto].
  destruct (co_fields _ _ _ _ _ _ _ _ WC _ _ _ _ _ _ _ F PB BODY NP) as (B1 & B2).
  { unfold alike in G. destruct ty; try discriminate G. destruct (pointee t); try discriminate G. auto. }
  rewrite (alike_size ge _ _ G). split; auto. intros x X. apply B2. eapply alike_number; eauto.
Qed.

(** Copying such a structure brings no tracked pointers where its numbers are. *)

Lemma number_brought: forall m le ty a2 b2 o2 b x, memory_ok m -> temps_ok m le ->
  eval_expr ge e le m a2 (Vptr b2 o2) ->
  known_struct vars ty a2 || given_struct sg parms vars temps ty a2 = true ->
  ptr_at m b2 b (Ptrofs.unsigned o2 + x) -> number ge ty x -> ~ T b.
Proof.
  intros m le ty a2 b2 o2 b x MO TO EV SP Q N1 TB.
  assert (I: ptr_in m b2 b) by (apply ptr_in_at; eauto).
  assert (OUT: ~ P b2 -> ~ own_var b2 -> False).
  { intros M1 M2. destruct (mo_outside _ MO _ _ I TB M2) as [O | [TG R]].
    - destruct (co_memory _ _ _ _ _ _ _ _ WC _ _ O) as (_ & _ & Z). auto.
    - apply M1. eapply target_private; eauto. }
  apply orb_true_iff in SP. destruct SP as [SP | SP].
- unfold known_struct in SP. destruct (part vars a2) as [[[r2 d2] []] | ] eqn:PA2; try discriminate SP.
  assert (AM: access_mode (typeof a2) = By_copy).
  { unfold alike in SP. destruct ty; try discriminate SP. destruct (typeof a2); try discriminate SP. auto. }
  destruct (proj2 (proj2 PARTS) _ _ _ _ PA2) as (PT2 & _).
  destruct (path_value _ _ _ _ _ _ _ (or_introl AM) EV _ _ _ PT2) as (bf2 & LV2).
  destruct (part_ok _ _ _ _ _ _ _ _ _ TO LV2 PA2) as (_ & _ & W2).
  destruct W2 as [[M1 M2] | (o0 & OE2 & _ & _ & FW & _)]; [auto | ].
  eapply (mo_numbers _ MO); [ | exact Q | exact TB].
  rewrite OE2, <- Z.add_assoc. apply FW. apply (path_number _ _ _ _ _ _ PT2 eq_refl).
  eapply alike_number; eauto.
- destruct (given_ok _ _ _ _ _ _ MO TO EV SP) as [M | [(M1 & M2) M3]]; [destruct M; auto | ].
  eapply (mo_numbers _ MO); [ | exact Q | exact TB]. left. apply M3. exact N1.
Qed.

Lemma stored_ok: forall m le a2 v2 ty v b,
  memory_ok m -> temps_ok m le -> eval_expr ge e le m a2 v2 ->
  sem_cast v2 (typeof a2) ty m = Some v -> brings ge m ty v b ->
  Mem.valid_block m b /\ exists o, fits (stored sg parms vars temps ty a2) b o.
Proof.
  intros * MO TO EV CV BR. unfold brings in BR. unfold stored. destruct (copied ty).
- destruct BR as (b2 & o2 & -> & y & RY & Q). apply cast_ptr in CV.
  assert (I: ptr_in m b2 b) by (apply ptr_in_at; eauto).
  destruct (proj1 (class_ok m le MO TO) _ _ EV _ _ CV) as (_ & F).
  destruct (contents_ok _ _ _ _ _ MO F I). split; auto. exists Ptrofs.zero.
  destruct (no_pointers vars ty && _) eqn:NP; [ | auto].
  apply andb_true_iff in NP. destruct NP as [NP KS]. subst v2.
  destruct (mo_points _ MO _ _ I) as (_ & X1 & X2).
  assert (NT: ~ T b) by (eapply number_brought; eauto; apply (proj1 PARTS); auto).
  simpl. auto.
- destruct BR as (o & ->). apply cast_ptr in CV.
  destruct (proj1 (class_ok m le MO TO) _ _ EV _ _ CV); eauto.
Qed.

Lemma stored_through: forall l c j b o, store_ok sg vars l c = true -> l = At j \/ l = Within j ->
  fits c b o -> T b -> sig_out sg = Some j.
Proof.
  intros l c j b o SO L FC TB.
  assert (X: cle c Clean || is_out sg j && cle c Source = true) by (destruct L; subst l; exact SO).
  apply orb_true_iff in X. destruct X as [X | X].
- apply (cle_fits _ _ _ _ X) in FC. simpl in FC. tauto.
- apply andb_true_iff in X. apply is_out_true. tauto.
Qed.

Lemma class_part: forall x ty' ty j, temps x = At j -> forall a d ex,
  path ge a = Some (Ederef (Etempvar x ty') ty, d, ex) ->
  class sg vars temps true a = At j \/ class sg vars temps true a = Within j.
Proof.
  intros x ty' ty j TX. induction a; simpl; intros d ex PT; try discriminate.
- destruct (root_ok _ _); inv PT.
- destruct (root_ok _ _); inv PT. simpl. auto.
- destruct (path ge a) as [[[r0 d0] ex0] | ] eqn:PA; [ | discriminate].
  assert (Q: r0 = Ederef (Etempvar x ty') ty /\ loads (typeof a) = false /\ is_long (typeof a) = false).
  { destruct (typeof a); try discriminate PT; destruct (_ ! _); try discriminate PT; unfold loads; simpl.
    - destruct (field_offset _ _ _) as [[d' []] | ]; try discriminate PT.
      destruct (field_type _ _); try discriminate PT. destruct (_ && _); inv PT; auto.
    - destruct (union_field_offset _ _ _) as [[d' []] | ]; try discriminate PT.
      destruct (_ && _); inv PT; auto. }
  destruct Q as (-> & NL & LG). specialize (IHa _ _ eq_refl).
  assert (E: class sg vars temps false a = class sg vars temps true a).
  { destruct a; simpl in *; try discriminate PA; unfold number_load, got; simpl; rewrite ?NL, ?LG; reflexivity. }
  unfold got. simpl. rewrite E. destruct IHa as [-> | ->]; auto.
Qed.

Lemma numbers_kept: forall m le a1 a2 loc ofs bf v2 v m',
  memory_ok m -> temps_ok m le ->
  eval_lvalue ge e le m a1 loc ofs bf -> eval_expr ge e le m a2 v2 ->
  sem_cast v2 (typeof a2) (typeof a1) m = Some v ->
  assign_loc ge (typeof a1) m loc ofs bf v m' ->
  store_ok sg vars (class sg vars temps true a1) (stored sg parms vars temps (typeof a1) a2) = true ->
  spares sg parms vars temps a1 a2 = true -> numbers_clean T numbers_here m'.
Proof.
  intros * MO TO LV EV CV AL SO SP b' b x N P1 TB.
  destruct (assign_into _ _ _ _ _ _ _ _ AL _ _ _ P1) as [O | (-> & RG & BR)].
  { eapply (mo_numbers _ MO); eauto. }
  assert (BR': brings ge m (typeof a1) v b).
  { unfold brings. destruct (copied (typeof a1)); auto. destruct BR as (b2 & o2 & VE & Q).
    exists b2, o2. split; auto. exists (x - Ptrofs.unsigned ofs). split; [lia | exact Q]. }
  destruct (stored_ok _ _ _ _ _ _ _ MO TO EV CV BR') as (_ & o & FC).
  destruct (proj2 (class_ok m le MO TO) _ _ _ _ LV) as (_ & FL).
  destruct (store_fits _ _ _ _ _ _ SO FL FC) as (_ & _ & WH). specialize (WH TB).
  unfold spares in SP. apply orb_true_iff in SP. destruct SP as [SP | SP].
  { apply (cle_fits _ _ _ _ SP) in FC. simpl in FC. tauto. }
  destruct (part vars a1) as [[[r1 d1] ex1] | ] eqn:PA1.
- destruct (part_ok _ _ _ _ _ _ _ _ _ TO LV PA1) as (-> & PT1 & W1).
  destruct W1 as [[N1 N2] | (o1 & OE & _ & _ & _ & BK)].
  { destruct WH as [(x0 & ty & d & X & _) | [X R]]; [apply N2; exists x0, ty; auto | ].
    apply N1. eapply target_private; eauto. }
  specialize (BK) as BK0. clear BK. assert (BK: forall x, 0 <= x < sizeof ge (typeof r1) -> numbers_here loc (o1 + x) -> number ge (typeof r1) x).
  { apply BK0. clear BK0. destruct WH as [(x0 & ty & d & X & _) | [X R]]; [left; exists x0, ty; auto | right].
    destruct (proj2 (proj2 PARTS) _ _ _ _ PA1) as (_ & _ & [(x0 & ty & ->) | (x0 & ty' & ty & j & _ & _ & _ & _ & -> & TA & _)]).
    - exfalso. destruct (path_eval _ _ _ _ _ _ _ _ LV _ _ _ PT1) as (_ & o0 & LR & _).
      apply (target_private _ _ X TB) in R. rename R into PX. inv LR.
      + eapply FRESH; [exists x0, ty; eauto | ]. eapply co_private; eauto.
      + match goal with Y: Genv.find_symbol _ _ = Some _ |- _ => destruct (co_globals _ _ _ _ _ _ _ _ WC _ _ Y) as (_ & _ & NP) end. auto.
    - exists x0, ty', ty, j. split; auto. split; auto.
      eapply stored_through; eauto. eapply class_part; eauto. }
  assert (RX: 0 <= x - Ptrofs.unsigned ofs < sizeof ge (typeof a1)) by lia.
  pose proof (path_range ge _ _ _ _ PT1) as RG1.
  replace x with (o1 + (d1 + (x - Ptrofs.unsigned ofs))) in N by lia. apply BK in N; [ | lia].
  destruct (number_path _ _ _ _ _ _ PT1 RX N) as (-> & N1).
  destruct (copied (typeof a1)) eqn:CP.
  2: { destruct BR as (o2 & VE). rewrite VE in CV. apply cast_points in CV.
       destruct (typeof a1); try discriminate SP; try discriminate CV; inv N1; discriminate. }
  destruct BR as (b2 & o2 & -> & Q). apply cast_ptr in CV. subst v2.
  exact (number_brought _ _ _ _ _ _ _ _ MO TO EV SP Q N1 TB).
- assert (THR: forall j, class sg vars temps true a1 = At j ->
    match nth_error parms j with Some (Tpointer ty _) => is_pointer ty && is_pointer (typeof a1) | _ => false end = true -> False).
  { intros j CL X. pose proof (stored_through _ _ _ _ _ SO (or_introl CL) FC TB) as SOJ.
    pose proof FL as F. rewrite CL in F. simpl in F. destruct N as [N | (y & ty & EY & _)]; [ | eapply arg_outside; eauto; exists y, ty; eauto].
    destruct (co_target _ _ _ _ _ _ _ _ WC _ SOJ)
      as [Q | (b1 & o1 & targs & tres & cc & ty1 & a' & M1 & _ & M2 & M3 & _ & M4 & _)]; [eapply Q; eauto | ].
    rewrite BODY in M2. unfold type_of_function in M2. inv M2. rewrite M3 in X.
    rewrite F in M1. inv M1. apply andb_true_iff in X. destruct X as [X1 X2].
    destruct ty1; try discriminate X1. destruct (typeof a1) as [ | | | | t a0 | | | | ]; try discriminate X2. eapply M4; [reflexivity | | exact N]. change (sizeof ge (Tpointer t a0)) with (sizeof ge (Tpointer ty1 a)) in RG. lia. }
  destruct (class sg vars temps true a1) eqn:CL; try discriminate SP; try (eapply THR; eauto; fail).
  simpl in FL. destruct FL as (ty & EX). pose proof (SIMPLE _ _ _ SP EX) as NS.
  destruct N as [N | (y & ty' & EY & ST & _)].
  + eapply FRESH; [exists x0, ty; eauto | ]. eapply co_private; eauto. eapply co_places; eauto.
  + assert (y = x0) by (eapply APART; eauto). subst y. congruence.
Qed.

Lemma assign_keeps: forall m le a1 a2 loc ofs bf v2 v m',
  memory_ok m -> temps_ok m le ->
  eval_lvalue ge e le m a1 loc ofs bf -> eval_expr ge e le m a2 v2 ->
  sem_cast v2 (typeof a2) (typeof a1) m = Some v ->
  assign_loc ge (typeof a1) m loc ofs bf v m' ->
  store_ok sg vars (class sg vars temps true a1) (stored sg parms vars temps (typeof a1) a2) = true ->
  spares sg parms vars temps a1 a2 = true ->
  memory_ok m' /\ temps_ok m' le /\ (written_ok m -> written_ok m').
Proof.
  intros * MO TO LV EV CV AL SO SP.
  destruct (assign_perm _ _ _ _ _ _ _ _ AL) as [PE NB].
  assert (VA: forall b, Mem.valid_block m' b <-> Mem.valid_block m b)
    by (intros; unfold Mem.valid_block; rewrite NB; tauto).
  destruct (proj2 (class_ok m le MO TO) _ _ _ _ LV) as (_ & FL).
  assert (ST: forall b' b, ptr_in m' b' b -> ptr_in m b' b \/ (b' = loc
    /\ Mem.valid_block m b /\ ~ P b /\ ~ own_var b /\ (T b ->
    (exists x ty d, e!x = Some (loc, ty) /\ vars x = Some d /\ allows (flat d) b)
    \/ (target sg vargs loc /\ may_return b)))).
  { intros b' b I. destruct (assign_ptr _ _ _ _ _ _ _ _ AL _ _ I) as [O | [-> BR]]; auto.
    right. split; auto. destruct (stored_ok _ _ _ _ _ _ _ MO TO EV CV BR) as (V & o & FC).
    split; auto. eapply store_fits; eauto. }
  split; [ | split].
- constructor.
  + intros. apply VA. eapply mo_valid; eauto.
  + intros b x q V X. eapply mo_perm; eauto. apply PE; auto.
  + intros b' b I. rewrite VA. destruct (ST _ _ I) as [O | (_ & X)]; [ | tauto].
    eapply mo_points; eauto.
  + intros b' b I TB NL. destruct (ST _ _ I) as [O | (-> & _ & _ & _ & X)].
    * eapply mo_outside; eauto.
    * destruct (X TB) as [(x & ty & d & Y & _) | Y]; auto. exfalso. apply NL. exists x, ty; auto.
  + intros x b ty c X VX. destruct (mo_vars _ MO _ _ _ _ X VX) as (Y1 & Y2 & Y3).
    split. apply VA; auto. split. { intros o Z. apply Y2. apply PE; auto. }
    intros b1 I. destruct (ST _ _ I) as [O | (-> & _ & _ & _ & Z)]; auto.
    destruct (classic (T b1)) as [TB | NT]; [ | apply allows_untracked; auto].
    destruct (Z TB) as [(x' & ty' & d & Q1 & Q2 & Q3) | [Q _]].
    * assert (x = x') by (eapply APART; eauto). subst x'. congruence.
    * exfalso. eapply FRESH. exists x, ty; eauto. apply target_valid; auto.
  + intros. apply PE. eapply mo_frees; eauto.
  + eapply numbers_kept; eauto.
- intros id b o X. rewrite VA. apply TO; auto.
- intros WO b' b TG I TB. destruct (ST _ _ I) as [O | (-> & _ & _ & _ & Z)]; [eapply WO; eauto | ].
  destruct (Z TB) as [(x' & ty' & d & Q1 & _) | [_ Q]]; auto.
  exfalso. eapply FRESH. exists x', ty'; eauto. apply target_valid; auto.
Qed.

(** Where the variable for the result holds a tracked pointer. *)

Lemma target_spot: forall m b' b x o ty, memory_ok m ->
  out_type sg (type_of_params (fn_params f)) = Some ty -> target_at sg vargs b' o ->
  ptr_at m b' b x -> T b ->
  0 <= x - Ptrofs.unsigned o < sizeof ge ty
  /\ (is_struct ty = true -> ~ number ge ty (x - Ptrofs.unsigned o)).
Proof.
  unfold out_type. intros m b' b x o ty MO OT TA I TB. pose proof (at_target _ _ TA) as TG.
  destruct TA as (n & SO & NV). rewrite SO in OT.
  destruct (nth_error _ n) as [[ | | | | ty' a' | | | | ] | ] eqn:NT; inv OT.
  assert (PB: P b').
  { destruct (mo_outside _ MO b' b) as [O | [_ R]]; auto.
    - apply ptr_in_at; eauto.
    - intros L. eapply FRESH; eauto. apply target_valid; auto.
    - eapply co_memory; eauto.
    - eapply target_private; eauto. }
  assert (NN: ~ Nu b' x) by (intros N; eapply (mo_numbers _ MO); [left; exact N | exact I | exact TB]).
  destruct (co_target _ _ _ _ _ _ _ _ WC _ SO)
    as [Q | (b1 & o1 & targs & tres & cc & ty1 & a'' & N1 & P1 & TY & N2 & _ & _ & BD & _)]; [exfalso; eapply Q; eauto | ].
  pose proof TY as TY'. rewrite BODY in TY. unfold type_of_function in TY. inv TY.
  assert (ty1 = ty) by congruence. subst ty1. assert (b' = b1 /\ o = o1) as [-> ->] by (split; congruence).
  destruct (BD x) as [RG | Z]; [ | | exfalso; auto].
  { eapply mo_perm; eauto. apply target_valid; auto.
    destruct I as (ofs' & q & n0 & PE & _). eapply Mem.perm_max, Mem.perm_implies; eauto; constructor. }
  split; auto. intros IS X. destruct (co_fields _ _ _ _ _ _ _ _ WC _ _ _ _ _ _ _ N1 PB TY' N2 IS) as [_ Y].
  apply NN. replace x with (Ptrofs.unsigned o1 + (x - Ptrofs.unsigned o1)) by lia. apply Y. exact X.
Qed.

Lemma whole_written: forall m le a1 a2 loc ofs bf v2 v m',
  memory_ok m -> temps_ok m le ->
  eval_lvalue ge e le m a1 loc ofs bf -> eval_expr ge e le m a2 v2 ->
  sem_cast v2 (typeof a2) (typeof a1) m = Some v ->
  assign_loc ge (typeof a1) m loc ofs bf v m' -> memory_ok m' ->
  store_ok sg vars (class sg vars temps true a1) (stored sg parms vars temps (typeof a1) a2) = true ->
  whole sg (type_of_params (fn_params f)) vars temps a1 = true ->
  written_ok m'.
Proof.
  intros * MO TO LV EV CV AL MO' SO WH b' b TG I TB.
  destruct a1; try discriminate. simpl in WH.
  destruct (class sg vars temps false a1) eqn:CL; try discriminate.
  apply andb_true_iff in WH. destruct WH as [W1 W2]. apply is_out_true in W1.
  destruct (nth_error _ j) as [[ | | | | ty' a | | | | ] | ] eqn:NT; try discriminate.
  apply proj_sumbool_true in W2. subst ty'.
  pose proof (proj2 (class_ok m le MO TO) _ _ _ _ LV) as (_ & FL). simpl in FL. rewrite CL in FL.
  destruct (co_target _ _ _ _ _ _ _ _ WC _ W1)
    as [Q | (b1 & o1 & targs & tres & cc & ty & a' & N1 & P1 & TY & N2 & BD)].
  { exfalso. destruct TG as (n & o & Q1 & Q2). assert (n = j) by congruence. subst n. eapply Q; eauto. }
  rewrite BODY in TY. unfold type_of_function in TY. inv TY.
  assert (ty = t) by congruence. subst ty.
  simpl in FL. rewrite N1 in FL. inv FL.
  destruct TG as (n & o & Q1 & Q2). assert (n = j) by congruence. subst n.
  assert (b' = loc) by congruence. subst b'.
  assert (bf = Full) by (inv LV; auto). subst bf.
  assert (BR: brings ge m t v b).
  { assert (OT: out_type sg (type_of_params (fn_params f)) = Some t) by (unfold out_type; rewrite W1, NT; reflexivity).
    apply ptr_in_at in I. destruct I as (x & I).
    destruct (target_spot _ _ _ _ _ _ MO' OT ltac:(exists j; split; eauto) I TB) as [RG _].
    destruct (assign_at _ _ _ _ _ _ _ _ AL _ _ _ I) as [[_ NR] | [_ B]]; [ | exact B].
    exfalso. apply NR. split; auto. split; auto. simpl. lia. }
  destruct (stored_ok _ _ _ _ _ _ _ MO TO EV CV BR) as (V & o' & FC).
  simpl in SO. rewrite CL in SO. simpl in SO. rewrite orb_true_iff in SO. destruct SO as [SO | SO].
- apply (cle_fits _ _ _ _ SO) in FC. simpl in FC. tauto.
- apply andb_true_iff in SO. destruct SO as [_ SO].
  apply (cle_fits _ _ _ _ SO) in FC. simpl in FC. tauto.
Qed.

Definition private_here (b: block) : Prop := P b \/ own_var b.

(** A part of a variable of this function, or of one that an argument points to. The rest of that variable holds only numbers. *)

Lemma inner_holds: forall m le q loc ofs bf r d ex ty targs tres cc, memory_ok m -> temps_ok m le ->
  eval_lvalue ge e le m q loc ofs bf -> part vars q = Some (r, d, ex) -> typeof q = ty -> is_struct ty || is_pointer ty = true ->
  rest_numbers vars (typeof r) d ty = true -> (forall x t, r = Evar x t -> vars x <> None) ->
  type_of_fundef fd = Tfunction targs tres cc ->
  (exists x t, r = Evar x t /\ e!x = Some (loc, t) /\ holds_only private_here numbers_here ge m loc ofs ty)
  \/ (exists x t' t k o att, r = Ederef (Etempvar x t') t /\ temps x = At k /\ nth_error vargs k = Some (Vptr loc o)
        /\ nth_error targs k = Some (Tpointer t att)
        /\ (holds_only P Nu ge m0 loc o t -> holds_only private_here numbers_here ge m loc ofs ty)).
Proof.
  intros m le q loc ofs bf r d ex ty targs tres cc MO TO LV PA TQ ST RN VR FT.
  destruct (proj2 (proj2 PARTS) _ _ _ _ PA) as (PT & SR & RK).
  destruct (path_eval _ _ _ _ _ _ _ _ LV _ _ _ PT) as (-> & o0 & LR & OE).
  pose proof (path_range ge _ _ _ _ PT) as RG. rewrite TQ in RG.
  assert (RO: root_ok ge r = true) by (destruct (path_root _ _ _ _ _ PT) as [[X _] | [X _]]; exact X).
  assert (NP: forall x, is_struct ty = false -> number ge ty x -> False).
  { intros x NS N. rewrite NS in ST. destruct ty; try discriminate ST. inv N. discriminate. }
  assert (NM: forall x, 0 <= x < sizeof ge ty -> number ge (typeof r) (d + x) -> number ge ty x).
  { intros x RX N. rewrite <- TQ in *. eapply number_path; eauto. }
  destruct RK as [(x & t & ->) | (x & t' & t & j & targs1 & tres1 & cc1 & att & -> & TA & FT1 & NT)].
- left. exists x, t. split; auto. cbn [typeof] in *. unfold root_ok in RO. simpl in RO. apply Z.leb_le in RO.
  inv LR; [ | exfalso; eapply VR; [reflexivity | ]; apply VARS; auto].
  match goal with X: e!x = Some _ |- _ => rename X into EX end. split; auto.
  rewrite Ptrofs.unsigned_zero in OE. simpl in OE. specialize (OE RO).
  destruct (var_contents _ _ _ EX) as (c & VX). destruct (mo_vars _ MO _ _ _ _ EX VX) as (_ & BD & _).
  assert (OWN: forall y, numbers_here loc y -> number ge t y).
  { intros y [N | (x' & t1 & EX' & _ & N)].
    - exfalso. eapply FRESH. exists x, t; eauto. eapply co_private; eauto. eapply co_places; eauto.
    - assert (x' = x) by (eapply APART; eauto). subst x'. congruence. }
  assert (H9: forall y, numbers_here loc (Ptrofs.unsigned ofs + y) -> 0 <= y < sizeof ge (typeof q) -> number ge (typeof q) y).
  { intros y N RY. apply OWN in N. apply NM; auto. rewrite <- OE. exact N. }
  split; [right; lia | ]. split.
  { intros NS y RY N. apply (NP (y - Ptrofs.unsigned ofs) NS). apply H9; [ | exact RY]. rewrite Zplus_minus. exact N. }
  split; [ | exact H9].
  intros y PE. apply BD in PE. destruct (proj1 (proj2 PARTS) _ _ _ _ RN PE) as [C | N]; [left; lia | right; intros _].
    right. exists x, t. split; auto. split; auto.
- right. cbn [typeof] in *. inv LR.
  match goal with X: eval_expr _ _ _ _ _ _ |- _ => inv X end;
    [ | match goal with X: eval_lvalue _ _ _ _ (Etempvar _ _) _ _ _ |- _ => inv X end].
  match goal with X: le!x = Some _ |- _ => destruct (TO _ _ _ X) as (_ & F) end. rewrite TA in F. simpl in F.
  assert (targs1 = targs) by congruence. subst targs1.
  exists x, t', t, j, o0, att. split; auto. split; auto. split; auto. split; auto.
  intros (H1 & _ & H3 & H4). unfold root_ok in RO. simpl in RO. apply Z.leb_le in RO.
  assert (B1: Ptrofs.unsigned o0 + sizeof ge t <= Ptrofs.max_unsigned)
    by (destruct H1 as [-> | H1]; [rewrite Ptrofs.unsigned_zero; lia | exact H1]).
  specialize (OE B1).
  assert (NO: ~ own_var loc) by (intros L; eapply FRESH; eauto; eapply co_args; eauto).
  assert (H9: forall y, numbers_here loc (Ptrofs.unsigned ofs + y) -> 0 <= y < sizeof ge (typeof q) -> number ge (typeof q) y).
  { intros y [N | (x' & t1 & EX' & _)] RY; [ | exfalso; apply NO; exists x', t1; auto].
    apply NM; auto. apply H4; [rewrite Z.add_assoc, <- OE; exact N | lia]. }
  split; [right; lia | ]. split.
  { intros NS y RY N. apply (NP (y - Ptrofs.unsigned ofs) NS). apply H9; [ | exact RY]. rewrite Zplus_minus. exact N. }
  split; [ | exact H9].
  intros y PE. destruct (H3 y) as [C | N]; [eapply mo_perm; eauto; eapply co_args; eauto | | right].
  + destruct (proj1 (proj2 PARTS) _ _ _ _ RN C) as [C1 | N]; [left; lia | right].
      intros [PL | L]; [ | contradiction]. left.
      destruct (co_fields _ _ _ _ _ _ _ _ WC _ _ _ _ _ _ _ F PL FT NT SR) as (_ & N1). cbn [pointee] in N1.
      replace y with (Ptrofs.unsigned o0 + (y - Ptrofs.unsigned o0)) by lia. auto.
  + intros [PL | L]; [left; auto | contradiction].
Qed.

(** What [field] says. *)

Lemma field_at: forall m le a r, memory_ok m -> temps_ok m le ->
  field sg (type_of_params (fn_params f)) vars temps ge a = Some r ->
  forall loc ofs bf b' o, eval_lvalue ge e le m a loc ofs bf -> target_at sg vargs b' o ->
     b' = loc /\ bf = Full /\ exists d, fst r = (d, d + sizeof ge (typeof a)) /\ Ptrofs.unsigned ofs = Ptrofs.unsigned o + d.
Proof.
  intros m le a r MO TO FD. unfold field in FD. destruct (path ge a) as [[[q d] ex] | ] eqn:PA; [ | discriminate].
  destruct q as [ | | | | | | a1 ty | | | | | | | ]; try discriminate.
  destruct (class sg vars temps false a1) eqn:CL; try discriminate.
  destruct (is_out sg j) eqn:W1; try discriminate. apply is_out_true in W1.
  destruct (nth_error _ j) as [[ | | | | ty' a' | | | | ] | ] eqn:NT; try discriminate.
  destruct (type_eq _ ty') as [E | ]; try discriminate. inv FD. cbn [fst snd].
  intros loc ofs bf b' o LV (n & Q1 & Q2). assert (n = j) by congruence. subst n.
  assert (NO: Ptrofs.unsigned o = 0 \/ Ptrofs.unsigned o + sizeof ge ty' <= Ptrofs.max_unsigned).
  { destruct (co_target _ _ _ _ _ _ _ _ WC _ W1) as [Q | (b1 & o1 & targs & tres & cc & ty & a'' & N1 & _ & FT & N3 & H1 & _)];
    [exfalso; eapply Q; eauto | ].
    rewrite BODY in FT. unfold type_of_function in FT. inv FT. rewrite NT in N3. inv N3. rewrite Q2 in N1. inv N1.
    destruct H1 as [-> | H1]; [left; apply Ptrofs.unsigned_zero | auto]. }
  destruct (path_eval ge e le m _ _ _ _ LV _ _ _ PA) as (-> & o0 & LR & OE). inv LR.
  match goal with X: eval_expr _ _ _ _ a1 _ |- _ =>
    destruct (proj1 (class_ok m le MO TO) _ _ X _ _ eq_refl) as (_ & F) end.
  rewrite CL in F. simpl in F. rewrite Q2 in F. inv F. split; auto. split; auto.
  assert (RO: root_ok ge (Ederef a1 ty') = true) by (destruct (path_root _ _ _ _ _ PA) as [[X _] | [X _]]; exact X).
  unfold root_ok in RO. apply Z.leb_le in RO. exists d. split; auto. apply OE. cbn [typeof] in RO |- *. lia.
Qed.

Lemma number_fields_ok: forall ty i x, In i (number_fields ge ty) -> covers x i = true -> number ge ty x.
Proof using.
  unfold number_fields; intros ty i x I C. destruct ty; try contradiction.
  destruct (_ ! i0) as [co | ] eqn:CO; [ | contradiction]. apply in_flat_map in I. destruct I as (mb & _ & I).
  destruct (field_offset _ _ _) as [[d []] | ] eqn:FO; try contradiction.
  destruct (field_type _ _) as [ty' | ] eqn:FT; [ | contradiction].
  destruct (_ && _) eqn:Q; [ | contradiction]. rewrite !andb_true_iff, !Z.leb_le in Q. destruct Q as [[Q1 Q2] Q3].
  destruct I as [<- | []]. unfold covers in C. simpl in C. rewrite andb_true_iff, Z.leb_le, Z.ltb_lt in C.
  replace x with (d + (x - d)) by lia. eapply number_field; eauto. eapply numbers_only_ok; eauto. lia.
Qed.

Lemma full_covers: forall l ty x, full ge l ty = true -> 0 <= x < sizeof ge ty ->
  existsb (covers x) l = true \/ (is_struct ty = true /\ number ge ty x).
Proof using.
  unfold full; intros l ty x F R. apply orb_true_iff in F. destruct F as [F | F].
  2: { apply andb_true_iff in F. destruct F as [ST F]. destruct (pointer_slots ge ty) as [ds | ] eqn:PS; [ | discriminate].
    destruct (existsb (covers x) l) eqn:C; [left; reflexivity | right]. split; [exact ST | ].
    eapply pointers_within_rest; [exact PS | exact R | ]. intros d I. rewrite forallb_forall in F. specialize (F _ I).
    apply existsb_exists in F. destruct F as (i & J & F). rewrite andb_true_iff, !Z.leb_le in F.
    assert (N: covers x i = false). { destruct (covers x i) eqn:E; auto. assert (existsb (covers x) l = true) by (apply existsb_exists; eauto). congruence. }
    unfold covers in N. apply andb_false_iff in N. rewrite Z.leb_gt, Z.ltb_ge in N. lia. }
  apply orb_true_iff in F. destruct F as [F | F].
- apply Z.leb_le in F. assert (C: existsb (covers x) (l ++ number_fields ge ty) = true).
  { eapply reach_covers. split; [ | eapply Z.lt_le_trans; [ | exact F]]; apply R. }
  rewrite existsb_app in C. apply orb_true_iff in C. destruct C as [C | C]; auto. right.
  apply existsb_exists in C. destruct C as (j & J & C). split; [ | eapply number_fields_ok; eauto].
  unfold number_fields in J. destruct ty; auto; contradiction.
- destruct (pointer_slot ge ty) as [d | ] eqn:PS; [ | discriminate]. apply existsb_exists in F. destruct F as (i & I & F).
  rewrite andb_true_iff, !Z.leb_le in F. destruct (covers x i) eqn:C; [left; apply existsb_exists; eauto | right].
  assert (X: x < d \/ d + 8 <= x).
  { unfold covers in C. apply andb_false_iff in C. rewrite Z.leb_gt, Z.ltb_ge in C. lia. }
  destruct (pointer_slot_rest _ _ _ _ PS R X) as [NN NU]. split; auto.
Qed.

Lemma cover_written: forall m le i w, memory_ok m ->
  written_in w m le -> written_bytes (i :: nil) m ->
  written_in (cover_more sg (type_of_params (fn_params f)) ge i w) m le.
Proof.
  intros m le i [ | l c] MO WI WB; [exact WI | ]. unfold cover_more.
  destruct (out_type _ _) as [ty | ] eqn:OT; [ | exact WI]. destruct WI as [WI NO].
  assert (NEW: written_bytes (i :: l) m).
  { intros b' o b x TG C. simpl in C. apply orb_true_iff in C. destruct C as [C | C]; [ | eapply WI; eauto].
    eapply WB; eauto. simpl. rewrite C. reflexivity. }
  destruct (full _ _ _) eqn:FU; [ | split; auto].
  intros b' b TG I TB. destruct TG as (n & o & SO & NV). assert (TA: target_at sg vargs b' o) by (exists n; auto).
  apply ptr_in_at in I. destruct I as (x & I). destruct (target_spot _ _ _ _ _ _ MO OT TA I TB) as [RG NN].
  destruct (full_covers _ _ _ FU RG) as [C | [ST C]]; [ | exfalso; apply NN; auto].
  eapply NEW; [exact TA | exact C | | exact TB].
  replace (Ptrofs.unsigned o + (x - Ptrofs.unsigned o)) with x by lia. exact I.
Qed.

Lemma store_written: forall m le a1 a2 loc ofs bf v2 v m' w,
  memory_ok m -> temps_ok m le ->
  eval_lvalue ge e le m a1 loc ofs bf -> eval_expr ge e le m a2 v2 ->
  sem_cast v2 (typeof a2) (typeof a1) m = Some v ->
  assign_loc ge (typeof a1) m loc ofs bf v m' ->
  store_ok sg vars (class sg vars temps true a1) (stored sg parms vars temps (typeof a1) a2) = true ->
  spares sg parms vars temps a1 a2 = true ->
  written_in w m le -> written_in (add_store sg (type_of_params (fn_params f)) vars temps ge a1 w) m' le.
Proof.
  intros * MO TO LV EV CV AL SO SP WI.
  destruct w as [ | l c].
  { unfold add_store. eapply assign_keeps; eauto. }
  unfold add_store. destruct (whole _ _ _ _ a1) eqn:WH; [exact (whole_written _ _ _ _ _ _ _ _ _ _ MO TO LV EV CV AL (proj1 (assign_keeps _ _ _ _ _ _ _ _ _ _ MO TO LV EV CV AL SO SP)) SO WH) | ].
  assert (BR: forall b, target sg vargs loc -> brings ge m (typeof a1) v b -> T b -> may_return b).
  { intros b TG B TB. destruct (stored_ok _ _ _ _ _ _ _ MO TO EV CV B) as (V & o & FC).
    destruct (proj2 (class_ok m le MO TO) _ _ _ _ LV) as (_ & FL).
    destruct (store_fits _ _ _ _ _ _ SO FL FC) as (_ & _ & Z).
    destruct (Z TB) as [(x' & ty' & d & Q1 & _) | [_ Q]]; auto.
    exfalso. eapply FRESH. exists x', ty'; eauto. apply target_valid; auto. }
  assert (OLD: forall l, written_bytes l m -> written_bytes l m').
  { intros l' WB b' o b x TG C I TB. destruct (assign_at _ _ _ _ _ _ _ _ AL _ _ _ I) as [[O _] | [-> B]]; eauto using at_target. }
  assert (OLD': written_in (Part l c) m' le).
  { destruct WI as [WI NO]. split; auto. intros x i v0 E L Z. apply OLD. eapply NO; eauto. }
  destruct (field _ _ _ _ _ a1) as [r | ] eqn:FD; [ | exact OLD'].
  destruct (assign_keeps _ _ _ _ _ _ _ _ _ _ MO TO LV EV CV AL SO SP) as (MO' & TO' & _).
  eapply cover_written; eauto. pose proof (field_at _ _ _ _ MO TO FD) as AT.
  intros b' o b x TG C I TB. destruct (AT _ _ _ _ _ LV TG) as (-> & -> & d & E & OE).
  destruct (assign_at _ _ _ _ _ _ _ _ AL _ _ _ I) as [[O NR] | [_ B]]; [ | apply BR; auto; eapply at_target; eauto].
  exfalso. apply NR. split; auto. split; auto. rewrite E in C. simpl in C. unfold covers in C. simpl in C.
  rewrite orb_false_r, andb_true_iff, Z.leb_le, Z.ltb_lt in C. lia.
Qed.

(** A pointer that is zero is null, so its bytes hold no pointer. *)

Lemma load_zero: forall m b' o v b x, Mem.load Mptr m b' o = Some v -> zero v ->
  o <= x < o + size_chunk Mptr -> ~ ptr_at m b' b x.
Proof using.
  intros m b' o v b x L Z R (ofs & q & n & _ & G). apply Mem.load_result in L.
  assert (I: In (Fragment (Vptr b ofs) q n) (Mem.getN (size_chunk_nat Mptr) o (Mem.mem_contents m)!!b')).
  { rewrite <- G. rewrite size_chunk_conv in R. revert R. generalize (Mem.mem_contents m)!!b' (size_chunk_nat Mptr).
    clear. intros c k. revert o. induction k; intros o R; [lia | ]. cbn [Mem.getN].
    destruct (Z.eq_dec o x) as [-> | NE]; [left; auto | right; apply IHk; lia]. }
  revert I L. generalize (Mem.getN (size_chunk_nat Mptr) o (Mem.mem_contents m)!!b'). intros vl I L.
  replace Mptr with Mint64 in L by reflexivity. unfold decode_val in L.
  destruct (proj_bytes vl) as [bl | ] eqn:PB.
- clear L. revert bl PB I. clear. induction vl as [ | h vl IH]; simpl; intros bl PB I; [contradiction | ].
  destruct h; try discriminate. destruct (proj_bytes vl) eqn:Q; [ | discriminate].
  destruct I as [I | I]; [discriminate | eapply IH; eauto].
- assert (X: v = Val.load_result Mint64 (proj_value Q64 vl)) by (rewrite L; reflexivity). clear L.
  destruct vl as [ | h l]; [contradiction | ]. unfold proj_value in X.
  destruct h as [ | bt | u q' k]; try (subst v; destruct Z; discriminate).
  destruct (check_value _ _ _ _) eqn:CV; [ | subst v; destruct Z; discriminate].
  assert (U: u = Vptr b ofs).
  { revert CV I. generalize (size_quantity_nat Q64) (Fragment u q' k :: l). clear.
    intros k l. revert k. induction l as [ | h l IH]; intros k CV I; [contradiction | ].
    destruct k; simpl in CV; [discriminate | ]. destruct h; try discriminate.
    rewrite !andb_true_iff in CV. destruct CV as [[[C1 _] _] C2]. destruct I as [I | I]; [ | eapply IH; eauto].
    inv I. apply proj_sumbool_true in C1. auto. }
  subst u v. destruct Z; discriminate.
Qed.

Lemma long_zero: forall s i, cast_int_long s i = Int64.zero -> i = Int.zero.
Proof using.
  intros s i Q. unfold cast_int_long in Q. destruct s.
  - rewrite <- (Int.repr_signed i). apply (f_equal Int64.signed) in Q.
    rewrite Int64.signed_zero, Int64.signed_repr in Q; [rewrite Q; reflexivity | ].
    pose proof (Int.signed_range i) as H. change Int64.min_signed with (-9223372036854775808).
    change Int64.max_signed with 9223372036854775807. change Int.min_signed with (-2147483648) in H.
    change Int.max_signed with 2147483647 in H. lia.
  - rewrite <- (Int.repr_unsigned i). apply (f_equal Int64.unsigned) in Q.
    rewrite Int64.unsigned_zero, Int64.unsigned_repr in Q; [rewrite Q; reflexivity | ].
    pose proof (Int.unsigned_range_2 i) as H. change Int64.max_unsigned with 18446744073709551615.
    change Int.max_unsigned with 4294967295 in H. lia.
Qed.
Lemma cast_zero: forall v t1 t2 m v', is_pointer t1 || is_bool t1 = true -> is_pointer t2 || is_bool t2 = true ->
  sem_cast v t1 t2 m = Some v' -> zero v' -> zero v.
Proof using.
  intros v t1 t2 m v' T1 T2 C Z. unfold zero in *.
  destruct t1 as [ | [] ? ? | | | ? ? | | | | ]; try discriminate T1;
  destruct t2 as [ | [] ? ? | | | ? ? | | | | ]; try discriminate T2;
  unfold sem_cast in C; simpl in C; change Archi.ptr64 with true in C; cbv iota in C; destruct v; try discriminate C; auto;
  try (destruct (Mem.weak_valid_pointer _ _ _); inv C; destruct Z; discriminate);
  try (injection C as <-; destruct Z as [Z | Z]; discriminate Z).
  all: try (injection C as <-; destruct Z as [Z | Z]; [discriminate Z | injection Z as Z];
            left; f_equal; eapply long_zero; eassumption).
  all: try (injection C as <-; exact Z).
  all: try (destruct (Int.eq i Int.zero) eqn:E; [left; f_equal; apply Int.same_if_eq; auto | ];
            injection C as <-; destruct Z as [Z | Z]; discriminate Z).
  all: try (destruct (Int64.eq i Int64.zero) eqn:E; [right; f_equal; apply Int64.same_if_eq; auto | ];
            injection C as <-; destruct Z as [Z | Z]; discriminate Z).
Qed.

Lemma null_field_ok: forall m le a v r, memory_ok m -> temps_ok m le ->
  eval_expr ge e le m a v -> null_field sg (type_of_params (fn_params f)) vars temps ge a = Some r -> zero v ->
  written_bytes (r :: nil) m.
Proof.
  intros m le a v r MO TO. revert v. induction a; intros v EV NF Z; simpl in NF; try discriminate.
- destruct (is_pointer _ || is_bool _) eqn:TY; [ | discriminate].
  inv EV; [ | match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
  assert (T1: is_pointer (typeof a) || is_bool (typeof a) = true).
  { destruct a; simpl in NF; try discriminate; simpl;
    match type of NF with (if ?c then _ else _) = _ => destruct c eqn:Q; [ | discriminate] end; auto.
    all: rewrite Q; auto. }
  match goal with X: eval_expr _ _ _ _ a _, C: sem_cast _ _ _ _ = _ |- _ =>
    exact (IHa _ X NF (cast_zero _ _ _ _ _ T1 TY C Z)) end.
- destruct (is_pointer t) eqn:TY; [ | discriminate]. fold (field sg (type_of_params (fn_params f)) vars temps ge (Efield a i t)) in NF.
  destruct (field _ _ _ _ _ _) as [[r' ty'] | ] eqn:FD; inv NF. cbn [fst].
  inv EV. match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => rename X into LV end.
  pose proof (field_at _ _ _ _ MO TO FD) as AT. cbn [fst] in AT.
  intros b' o b x TG C I TB. exfalso. destruct (AT _ _ _ _ _ LV TG) as (-> & -> & d & E & OE).
  destruct t; try discriminate TY.
  match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end;
  match goal with X: access_mode _ = _ |- _ => simpl in X; inv X end.
  match goal with X: Mem.loadv _ _ _ = _ |- _ => apply loadv_load in X; eapply (load_zero _ _ _ _ b (Ptrofs.unsigned o + x) X Z); eauto end.
  simpl in C. unfold covers in C. simpl in C.
  rewrite orb_false_r, andb_true_iff, Z.leb_le, Z.ltb_lt in C. change (size_chunk Mptr) with 8. change Archi.ptr64 with true in C. cbv iota in C. lia.
Qed.

(** The variable of a field that is followed is that of the result. *)

Lemma field_target: forall m le a r, memory_ok m -> temps_ok m le ->
  field sg (type_of_params (fn_params f)) vars temps ge a = Some r ->
  forall loc ofs bf, eval_lvalue ge e le m a loc ofs bf -> exists o, target_at sg vargs loc o.
Proof.
  intros m le a r MO TO FD loc ofs bf LV. unfold field in FD. destruct (path ge a) as [[[q d] ex] | ] eqn:PA; [ | discriminate].
  destruct q as [ | | | | | | a1 ty | | | | | | | ]; try discriminate.
  destruct (class sg vars temps false a1) eqn:CL; try discriminate.
  destruct (is_out sg j) eqn:W1; try discriminate. apply is_out_true in W1.
  destruct (path_eval ge e le m _ _ _ _ LV _ _ _ PA) as (_ & o0 & LR & _). inv LR.
  match goal with X: eval_expr _ _ _ _ a1 _ |- _ =>
    destruct (proj1 (class_ok m le MO TO) _ _ X _ _ eq_refl) as (_ & F) end.
  rewrite CL in F. exists o0, j. auto.
Qed.

(** What is read from a field that was written may be returned, and so it is not a pointer of the caller if there is nothing to return. *)

Lemma filled_right: forall m le w a, memory_ok m -> temps_ok m le -> written_in w m le ->
  filled sg (type_of_params (fn_params f)) vars temps ge w a = true ->
  forall b o, eval_expr ge e le m a (Vptr b o) -> ~ P b /\ ~ own_var b /\ (T b -> may_return b).
Proof.
  intros m le w a MO TO WI. induction a; intros FI b1 o EV; simpl in FI; try discriminate.
- rewrite !andb_true_iff in FI. destruct FI as [[TY WH] FI]. destruct w; [ | discriminate].
  inv EV; [ | exfalso; unfold class in WH; simpl in WH; try destruct ty0; discriminate WH].
  match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => pose proof (proj2 (class_ok m le MO TO) _ _ _ _ X) as (_ & FL); inv X end.
  simpl in FL, WH. destruct (class sg vars temps false a) eqn:CL; try discriminate.
  apply andb_true_iff in WH. destruct WH as [W1 _]. apply is_out_true in W1. simpl in FL.
  destruct t; try discriminate TY.
  match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end;
  match goal with X: access_mode _ = _ |- _ => simpl in X; inv X end.
  match goal with X: Mem.loadv _ _ _ = _ |- _ => apply load_at in X; rename X into PT end.
  assert (PI: ptr_in m loc b1) by (apply ptr_in_at; eauto). destruct (mo_points _ MO _ _ PI) as (_ & NP & NO). split; auto. split; auto. intros TB.
  eapply WI; [exists j, ofs; split; [exact W1 | exact FL] | exact PI | exact TB].
- inv EV; [ | match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
  match goal with X: sem_cast _ _ _ _ = _ |- _ => apply cast_ptr in X; subst end. eauto.
- apply andb_true_iff in FI. destruct FI as [TY FI]. destruct t; try discriminate TY.
  destruct (field _ _ _ _ _ _) as [[r ty'] | ] eqn:FD; [ | discriminate].
  inv EV. match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => rename X into LV end.
  destruct (field_target _ _ _ _ MO TO FD _ _ _ LV) as (o1 & TA).
  destruct (field_at _ _ _ _ MO TO FD _ _ _ _ _ LV TA) as (_ & -> & d & E & OE). simpl in E, OE. subst r.
  match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end;
  match goal with X: access_mode _ = _ |- _ => simpl in X; inv X end.
  match goal with X: Mem.loadv _ _ _ = _ |- _ => apply load_at in X; rename X into PT end.
  assert (PI: ptr_in m loc b1) by (apply ptr_in_at; eauto). destruct (mo_points _ MO _ _ PI) as (_ & NP & NO). split; auto. split; auto. intros TB.
  destruct w as [ | l c]; [eapply WI; eauto using at_target | ].
  eapply (proj1 WI) with (x := d); [exact TA | eapply within_covers; [exact FI | ] | rewrite <- OE; exact PT | exact TB].
  unfold covers. simpl. change Archi.ptr64 with true. cbv iota. rewrite andb_true_iff, Z.leb_le, Z.ltb_lt. lia.
Qed.

Lemma fills_new_true: fills_new sg = true -> forall b, ~ may_return b.
Proof using.
  unfold fills_new; intros FO b (j & b1 & o & CS & _). destruct (sig_out sg); [ | discriminate].
  destruct (comes_from_cases _ _ CS) as [SR | (SR & md & MD & _)]; rewrite SR in FO; [discriminate | ].
  rewrite forallb_forall in FO. specialize (FO j). rewrite CS in FO. simpl in FO.
  assert (X: false = true); [ | discriminate]. apply FO, in_seq. split; [lia | ]. simpl. apply nth_error_Some. congruence.
Qed.

Lemma bool_zero: forall v ty m, bool_val v ty m = Some false ->
  match ty with Tint _ _ _ | Tpointer _ _ => true | _ => is_pointer ty || is_bool ty end = true -> zero v.
Proof using.
  intros v ty m BV TY. unfold zero. destruct ty; try discriminate TY; unfold bool_val in BV; simpl in BV.
- destruct i; simpl in BV; destruct v; try discriminate BV; try (destruct (Archi.ptr64); discriminate BV);
  left; destruct (Int.eq i Int.zero) eqn:E; try discriminate BV; f_equal; apply Int.same_if_eq; auto.
- destruct v; try discriminate BV; try (destruct (Mem.weak_valid_pointer _ _ _); discriminate BV).
  right. destruct (Int64.eq i Int64.zero) eqn:E; try discriminate BV. f_equal; apply Int64.same_if_eq; auto.
Qed.

(** Where a field is tested. *)

Lemma shown_null_ok: forall m le c l, memory_ok m -> temps_ok m le -> written_in (Part l c) m le ->
  forall a v b r, eval_expr ge e le m a v -> bool_val v (typeof a) m = Some b ->
  shown_null sg (type_of_params (fn_params f)) vars temps ge c b a = Some r ->
  written_bytes (r :: nil) m.
Proof.
  intros m le c l MO TO [_ WI].
  assert (NF: forall a v (b: bool) r, eval_expr ge e le m a v -> bool_val v (typeof a) m = Some b ->
    (if b then None else null_field sg (type_of_params (fn_params f)) vars temps ge a) = Some r ->
    written_bytes (r :: nil) m).
  { intros a v [] r EV BV N; [discriminate | ].
    assert (TY: is_pointer (typeof a) || is_bool (typeof a) = true).
    { destruct a; simpl in N; try discriminate; simpl;
      match type of N with (if ?c then _ else _) = _ => destruct c eqn:Q; [ | discriminate] end; auto. }
    apply (null_field_ok _ _ _ _ _ MO TO EV N).
    eapply bool_zero; eauto. destruct (typeof a); auto. }
  induction a; intros v b0 r EV BV SN; simpl in SN; try (eapply NF; eauto; fail).
- destruct c as [[y r'] | ]; [ | discriminate]. destruct (_ && _) eqn:Q; inv SN.
  rewrite !andb_true_iff in Q. destruct Q as [[Q1 Q2] Q3]. destruct b0; [discriminate | ]. apply Pos.eqb_eq in Q2. subst y.
  inv EV; [ | match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
  eapply WI; eauto. eapply bool_zero; eauto. simpl. destruct t; auto; discriminate.
- destruct u; try (eapply NF; eauto; fail).
  inv EV; [ | match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
  match goal with X: sem_unary_operation _ _ _ _ = _ |- _ => simpl in X; unfold sem_notbool in X;
    destruct (bool_val v1 (typeof a) m) as [b2 | ] eqn:B2; inv X end.
  apply (IHa v1 (negb b0) r); auto. rewrite B2. f_equal.
  unfold bool_val in BV. destruct b2; simpl in BV; destruct (classify_bool t); simpl in BV; try discriminate BV;
  injection BV as <-; reflexivity.
Qed.

(** Where the parameter [vp] is tested. *)

Lemma tested_ok: forall vp m le a v b c,
  (forall x, vp = Some x -> forall b o, target_at sg vargs b o -> le!x = Some (Vptr b o)) ->
  eval_expr ge e le m a v -> bool_val v (typeof a) m = Some b -> tested vp a = Some c ->
  (exists b', target sg vargs b') -> b = c.
Proof.
  intros vp m le a v b c VP EV BV TS (b' & TG). revert v b c EV BV TS.
  induction a; simpl; intros v b0 c EV BV TS; try discriminate.
- destruct vp as [y | ]; try discriminate. destruct (Pos.eqb_spec i y); inv TS.
  destruct TG as (n9 & o & TA). assert (L: le!y = Some (Vptr b' o)) by (apply VP; auto; exists n9; exact TA). inv EV; [ | match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
  assert (v = Vptr b' o) by congruence. subst v.
  unfold bool_val in BV. destruct (classify_bool t); try discriminate BV; simpl in BV;
  destruct (Mem.weak_valid_pointer _ _ _); inv BV; auto.
- destruct u; try discriminate. destruct (tested vp a) as [c1 | ] eqn:T1; inv TS.
  inv EV; [ | match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
  match goal with X: sem_unary_operation _ _ _ _ = _ |- _ => simpl in X; unfold sem_notbool in X;
    destruct (bool_val v1 (typeof a) m) as [b2 | ] eqn:B2; inv X end.
  rewrite (IHa _ _ _ ltac:(eassumption) B2 eq_refl) in *.
  unfold bool_val in BV. destruct (classify_bool t), c1; simpl in BV; inv BV; auto.
Qed.

Lemma note_set_ok: forall m le id a v w, memory_ok m -> temps_ok m le -> eval_expr ge e le m a v ->
  written_in w m le ->
  written_in (note_set sg (type_of_params (fn_params f)) vars temps ge id a w) m (PTree.set id v le).
Proof.
  intros m le id a v [ | l c] MO TO EV WI; [exact WI | ]. destruct WI as [WI NO]. split; auto.
  intros x i v0 C L Z. destruct (null_field _ _ _ _ _ a) as [r | ] eqn:NF.
- inv C. rewrite PTree.gss in L. inv L. eapply null_field_ok; eauto.
- destruct c as [[y j] | ]; [ | discriminate]. destruct (Pos.eqb_spec y id); inv C.
  rewrite PTree.gso in L by auto. eapply NO; eauto.
Qed.

Lemma refine_ok: forall m le a v b w, memory_ok m -> temps_ok m le -> eval_expr ge e le m a v ->
  bool_val v (typeof a) m = Some b -> written_in w m le ->
  written_in (refine sg (type_of_params (fn_params f)) vars temps ge b a w) m le.
Proof.
  intros m le a v b [ | l c] MO TO EV BV WI; [exact WI | ]. unfold refine.
  destruct (shown_null _ _ _ _ _ _ _ _) as [r | ] eqn:SN; [ | exact WI].
  apply cover_written; auto. eapply shown_null_ok; eauto.
Qed.

Lemma refine_all: forall b a, refine sg (type_of_params (fn_params f)) vars temps ge b a All = All.
Proof using. reflexivity. Qed.

(** *** Calls *)

Section CALL.

Variables (m: mem) (le: temp_env) (optid: option ident) (a: expr) (al: list expr).
Variables (tys tl: list type) (tres: type) (cc: calling_convention) (args: list val).
Variables (fd': fundef) (sg': fsig).
Hypothesis MO: memory_ok m.
Hypothesis TO: temps_ok m le.
Hypothesis CF: classify_fun (typeof a) = fun_case_f tys tres cc.
Hypothesis EA: eval_exprlist ge e le m al tl args.
Hypothesis TL: extends tys tl.
Hypothesis TF: type_of_fundef fd' = Tfunction tys tres cc.
Hypothesis CO: call_ok sg (type_of_params (fn_params f)) vars temps optid a al sg' = true.
Hypothesis NK: numbers_ok sg (type_of_params (fn_params f)) vars temps a al = true.

Lemma arg_class: forall j b o, nth_error args j = Some (Vptr b o) -> exists aj,
  nth_error al j = Some aj /\ Mem.valid_block m b /\ fits (class sg vars temps false aj) b o.
Proof.
  intros j b o N. destruct (eval_arg _ _ _ _ _ _ _ EA _ _ N) as (aj & ty & v1 & N1 & _ & EX & CV).
  apply cast_ptr in CV. destruct (proj1 (class_ok m le MO TO) _ _ EX _ _ CV). eauto.
Qed.

Lemma number_arg: forall j b o ty, nth_error args j = Some (Vptr b o) -> nth_error tys j = Some ty ->
  exists aj, eval_expr ge e le m aj (Vptr b o) /\ fits (class sg vars temps false aj) b o
    /\ number_ok sg (type_of_params (fn_params f)) vars temps ty aj = true.
Proof.
  intros j b o ty N NT. destruct (eval_arg _ _ _ _ _ _ _ EA _ _ N) as (aj & ty' & v1 & N1 & N2 & EX & CV).
  apply cast_ptr in CV. subst v1. pose proof (TL _ _ NT) as NT'. assert (ty' = ty) by congruence. subst ty'.
  exists aj. split; auto. split. { apply (proj1 (class_ok m le MO TO) _ _ EX _ _ eq_refl). }
  unfold numbers_ok in NK. rewrite CF in NK. rewrite forallb_forall in NK.
  apply (NK (ty, aj)). clear - N1 NT. rename NT into N2. revert j al N1 N2.
  induction tys as [ | x l IH]; intros [ | j] [ | y l'] N1 N2; try discriminate; simpl in *; [left; congruence | right; eauto].
Qed.

(** A pointer in an argument of ours was there at the start. *)

Lemma arg_inside: forall i b1 o b, nth_error vargs i = Some (Vptr b1 o) ->
  b1 = b \/ (private_here b1 /\ ptr_in m b1 b) -> T b ->
  (b1 = b \/ (P b1 /\ ptr_in m0 b1 b)) \/ (target sg vargs b1 /\ may_return b).
Proof.
  intros i b1 o b N [-> | [PB PI]] TB; auto.
  pose proof (arg_outside _ _ _ N) as NO. destruct PB as [PB | PB]; [ | contradiction].
  destruct (mo_outside _ MO _ _ PI TB NO); auto.
Qed.

(** The pointers that an argument gives access to. *)

Lemma class_cases: forall c, (exists i, c = At i \/ c = Within i) \/ (forall i, c <> At i /\ c <> Within i).
Proof using. destruct c; eauto; right; intros; split; discriminate. Qed.

Lemma through_ok: forall j aj b1 o b, nth_error args j = Some (Vptr b1 o) -> nth_error al j = Some aj ->
  b1 = b \/ (private_here b1 /\ ptr_in m b1 b) -> T b ->
  allows (through sg vars (class sg vars temps false aj)) b.
Proof.
  intros j aj b1 o b N NA R TB. destruct (arg_class _ _ _ N) as (aj' & NA' & V & F).
  assert (aj' = aj) by congruence. subst aj'. clear NA NA'.
  set (c := class sg vars temps false aj) in *.
  assert (NO: ~ own_var b).
  { intros L. eapply FRESH; eauto. eapply co_tracked; eauto. }
  assert (GV: forall i o', nth_error vargs i = Some (Vptr b1 o') -> allows (passed sg i) b).
  { intros i o' N1. pose proof (arg_inside _ _ _ _ N1 R TB) as IA.
    unfold passed. destruct (is_source sg i) eqn:SR; [ | destruct (is_lent sg i) eqn:DR];
      simpl; auto; intros _.
    - destruct IA as [IA | [_ IA]]; auto. exists i, b1, o'. auto.
    - apply is_lent_true in DR. destruct DR as [(md & A & B) SO].
      destruct IA as [IA | [X Y]]; [ | eapply return_lent; eauto]. exists i, md, b1, o'; auto. }
  assert (MX: forall i, fits (Mixed i) b1 o -> allows (reused sg i) b).
  { intros i X. unfold reused. destruct (is_lent sg i && _) eqn:LN; simpl; auto. intros _.
    apply andb_true_iff in LN. destruct LN as [LN RM]. simpl in X. destruct X as [(o' & N1) | (N1 & N2 & X)].
    - destruct (arg_inside _ _ _ _ N1 R TB) as [IA | [_ Y]]; [ | apply reused_lent; auto].
      apply is_lent_true in LN. destruct LN as [(md & A & B) _]. exists i, md, b1, o'; auto.
    - destruct R as [-> | [PB _]]; [ | exfalso; unfold private_here in PB; tauto].
      destruct (X TB); auto. apply reused_lent; auto. }
  assert (EX: forall i, fits (Echo i) b1 o -> allows (echoes sg i) b).
  { intros i X. unfold echoes. destruct (sig_echo sg && is_source sg i) eqn:ES.
    2: { apply MX. simpl in X |- *. destruct X as [X | (N1 & N2 & X)]; [left; exact X | right; auto]. }
    apply andb_true_iff in ES. destruct ES as [_ ES]. simpl. intros _.
    simpl in X. destruct X as [(o' & N1) | (N1 & N2 & X)].
    - destruct (arg_inside _ _ _ _ N1 R TB) as [IA | [_ Y]]; auto. exists i, b1, o'. auto.
    - destruct R as [-> | [PB _]]; [auto | exfalso; unfold private_here in PB; tauto]. }
  assert (FA: forall d, fits d b Ptrofs.zero -> flat d = d -> allows d b).
  { intros d X Y. destruct d; try discriminate Y; simpl in *; tauto. }
  assert (CT: ptr_in m b1 b -> flat (contents sg vars c) = contents sg vars c ->
              allows (contents sg vars c) b).
  { intros PI Y. destruct (contents_ok _ _ _ _ _ MO F PI) as (_ & Z). auto. }
  destruct (class_cases c) as [(i & CA) | CA].
{ assert (F': exists o', nth_error vargs i = Some (Vptr b1 o'))
    by (destruct CA as [CA | CA]; rewrite CA in F; simpl in F; eauto).
  destruct F' as (o' & F'). destruct CA as [-> | ->]; simpl; eauto. }
  destruct R as [-> | [PB PI]].
- destruct c; try (exfalso; first [eapply (proj1 (CA _)); reflexivity | eapply (proj2 (CA _)); reflexivity]);
    try (apply (EX _ F)); try (apply (MX _ F)); simpl in F |- *; try tauto; eauto.
  destruct F as (ty & X). exfalso. apply NO. exists x, ty; auto.
- specialize (CT PI). unfold private_here in PB.
  destruct c; try (exfalso; first [eapply (proj1 (CA _)); reflexivity | eapply (proj2 (CA _)); reflexivity]);
    try (apply (EX _ F)); try (apply (MX _ F)); simpl in F, CT |- *; try tauto.
  apply CT. destruct (vars x) as [[] | ]; auto.
Qed.

(** What the callee may release. *)

Definition release_right : Prop := forall aj, In (PDrop, aj) (combine (sig_params sg') al) ->
  release_ok sg vars temps aj = true
  \/ fills_new sg = true /\ exists w, written_in w m le /\ filled sg (type_of_params (fn_params f)) vars temps ge w aj = true.

(** What the signature does not let it release is its own. *)

Lemma released_own: release_right -> forall j aj b1 o b,
  nth_error (sig_params sg') j = Some PDrop -> nth_error args j = Some (Vptr b1 o) -> nth_error al j = Some aj ->
  release_ok sg vars temps aj = false -> (b1 = b \/ (private_here b1 /\ ptr_in m b1 b)) -> T b -> False.
Proof.
  intros RO j aj b1 o b MD N NA RF R TB.
  assert (I: In (PDrop, aj) (combine (sig_params sg') al)).
  { clear - MD NA. revert j al MD NA. induction (sig_params sg') as [ | x l IH]; intros j al MD NA;
      [destruct j; discriminate | ].
    destruct al; [destruct j; discriminate | ]. destruct j; simpl in *; [left; congruence | right; eauto]. }
  destruct (RO _ I) as [X | (FO & w & WI & FI)]; [congruence | ].
  destruct (eval_arg _ _ _ _ _ _ _ EA _ _ N) as (aj' & ty & v1 & N1 & _ & EX & CV). apply cast_ptr in CV. subst v1.
  assert (aj' = aj) by congruence. subst aj'.
  destruct (filled_right _ _ _ _ MO TO WI FI _ _ EX) as (X1 & X2 & X3).
  destruct R as [-> | [PB _]]; [eapply fills_new_true; eauto | destruct PB; auto].
Qed.

Lemma releases: release_right -> forall b, droppable private_here sg' args m b -> T b ->
  may_drop b.
Proof.
  intros RO b (j & b1 & o & MD & N & R) TB.
  destruct (arg_class _ _ _ N) as (aj & NA & _).
  pose proof (through_ok _ _ _ _ _ N NA R TB) as A.
  assert (I: In (PDrop, aj) (combine (sig_params sg') al)).
  { clear - MD NA. revert j al MD NA. induction (sig_params sg') as [ | x l IH]; intros j al MD NA;
      [destruct j; discriminate | ].
    destruct al; [destruct j; discriminate | ]. destruct j; simpl in *; [left; congruence | right; eauto]. }
  destruct (release_ok sg vars temps aj) eqn:RF; [ | exfalso; eapply released_own; eauto].
  clear RO I. rename RF into RO. unfold release_ok in RO. pose proof (inner_drop b) as ID.
  assert (SRC: forall c, renews sg && cle c Source = true -> allows c b -> may_drop b).
  { intros c LE AL. apply andb_true_iff in LE. destruct LE as [RN LE]. apply return_drop; auto.
    apply (le_allows _ _ _ LE AL TB). }
  destruct (class_cases (class sg vars temps false aj)) as [(i & CA) | CA].
- assert (DI: is_drop sg i || renews sg && is_source sg i = true) by (destruct CA as [CA | CA]; rewrite CA in RO; exact RO).
  apply orb_true_iff in DI. destruct DI as [DI | DI].
  2: { apply andb_true_iff in DI. destruct DI as [RN SI]. apply return_drop; auto.
       assert (A': allows (passed sg i) b) by (destruct CA as [CA | CA]; rewrite CA in A; exact A).
       unfold passed in A'. rewrite SI in A'. exact (A' TB). }
  destruct (arg_class _ _ _ N) as (aj' & NA' & _ & F). assert (aj' = aj) by congruence. subst aj'.
  assert (F': exists o', nth_error vargs i = Some (Vptr b1 o'))
    by (destruct CA as [CA | CA]; rewrite CA in F; simpl in F; eauto).
  destruct F' as (o' & F'). apply is_drop_true in DI. destruct DI as [DI SO].
  destruct (arg_inside _ _ _ _ F' R TB) as [IA | [X Y]]; [ | exfalso; eapply apart_true; eauto].
  exists i, b1, o'; auto.
- assert (LE: cle (through sg vars (class sg vars temps false aj)) Drop
              || renews sg && cle (through sg vars (class sg vars temps false aj)) Source = true).
  { destruct (class sg vars temps false aj); auto; exfalso;
      first [eapply (proj1 (CA _)); reflexivity | eapply (proj2 (CA _)); reflexivity]. }
  apply orb_true_iff in LE. destruct LE as [LE | LE]; [ | eapply SRC; eauto].
  exact (le_allows _ _ _ LE A TB).
Qed.

Lemma from_source_ok: forall b, in_source private_here sg' args m b -> T b ->
  allows (from_source sg vars temps sg' al) b.
Proof.
  intros b (j & b1 & o & CS & N & R) TB. unfold from_source.
  destruct (arg_class _ _ _ N) as (aj & NA & _). apply comes_from_cases in CS.
  destruct CS as [S | (S & md & MD & HO)]; rewrite S.
- rewrite NA. eapply through_ok; eauto.
- pose proof (through_ok _ _ _ _ _ N NA R TB) as A.
  clear - MD NA A HO. revert j al MD NA. induction (sig_params sg') as [ | x l IH]; intros j al MD NA;
    [destruct j; discriminate | ].
  destruct al as [ | a l']; [destruct j; discriminate | ]. destruct j; simpl in MD, NA |- *.
  + inv MD. inv NA. rewrite HO. apply join_allows; auto.
  + destruct (hands_over sg' x); eauto. apply join_allows; eauto.
Qed.

Lemma itself: forall n b o c, only_itself sg' n = true -> nth_error args n = Some (Vptr b o) -> ~ T b -> T c ->
  in_source private_here sg' args m c -> private_here b /\ ptr_in m b c.
Proof using.
  intros n b o c OI N NT TC (j & b1 & o1 & CS & NJ & R). unfold only_itself in OI.
  destruct (comes_from_cases _ _ CS) as [SR | (SR & md & MD & _)]; rewrite SR in OI; [discriminate | ].
  rewrite forallb_forall in OI. specialize (OI j). rewrite CS in OI. simpl in OI.
  assert (j = n) by (apply Nat.eqb_eq, OI, in_seq; split; [lia | ]; simpl; apply nth_error_Some; congruence). subst j.
  rewrite N in NJ. inv NJ. destruct R as [-> | R]; [contradiction | exact R].
Qed.

(** What the callee leaves in the variable of this function's result. *)

Lemma may_leave_ok: forall n b o c, may_leave sg vars temps sg' al n = true -> nth_error args n = Some (Vptr b o) -> ~ T b -> T c ->
  in_source private_here sg' args m c -> may_return c \/ (private_here b /\ ptr_in m b c).
Proof.
  intros n b o c ML N NT TC IS. unfold may_leave in ML. apply orb_true_iff in ML. destruct ML as [LE | OI].
- left. exact (le_allows _ _ _ LE (from_source_ok _ IS TC) TC).
- right. eapply itself; eauto.
Qed.

(** The variable that the result is written to is one of this function, or that of its own result. *)

Definition fresh_var (b: block) (d: cls) : Prop := exists x ty, e!x = Some (b, ty) /\ vars x = Some d.

Lemma call_target: forall n b o, sig_out sg' = Some n -> nth_error args n = Some (Vptr b o) ->
  (private_here b \/ ~ T b /\ forall c, T c -> ~ in_source private_here sg' args m c)
  /\ (exists ty att, nth_error tys n = Some (Tpointer ty att)
      /\ holds_only private_here numbers_here ge m b o ty)
  /\ ((exists d, fresh_var b d /\ cle (from_source sg vars temps sg' al) (flat d) = true)
      \/ (target sg vargs b /\ may_leave sg vars temps sg' al n = true)).
Proof.
  intros n b o SO NB. unfold call_ok in CO. rewrite SO in CO. rewrite !andb_true_iff in CO.
  destruct CO as [[C1 _] _]. clear CO.
  destruct (nth_error al n) as [an | ] eqn:N; [ | discriminate].
  destruct (typeof a) eqn:TA; try discriminate. simpl in CF. inv CF.
  destruct (arg_class _ _ _ NB) as (an' & N' & _ & F).
  assert (an' = an) by congruence. subst an'. rewrite !orb_true_iff in C1. destruct C1 as [[C1 | C1] | C1].
- unfold to_local in C1. destruct an; try discriminate. destruct an; try discriminate.
  destruct (vars i) as [d | ] eqn:VX; [ | discriminate].
  destruct (nth_error tys n) as [ty' | ] eqn:NT; [ | discriminate].
  destruct ty'; try discriminate. rewrite !andb_true_iff in C1. destruct C1 as [D1 D2].
  apply proj_sumbool_true in D1. subst t0.
  destruct (eval_arg' _ _ _ _ _ _ _ EA _ _ _ N (TL _ _ NT)) as (v & v1 & N1 & EX & CV).
  inv EX; [ | match goal with X: eval_lvalue _ _ _ _ (Eaddrof _ _) _ _ _ |- _ => inv X end].
  match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end;
    [ | match goal with X: e!_ = None |- _ => apply VARS in X; congruence end].
  apply cast_pointer in CV. subst v. rewrite NB in N1. inv N1.
  match goal with X: e!i = Some (?l, ?t) |- _ =>
    assert (NM: forall z, numbers_here l z -> numeric ge t z) by
     (intros z [Z | (y & t' & EY & NY)];
     [exfalso; eapply FRESH; [exists i, t; eauto | ]; eapply co_private; eauto; eapply co_places; eauto |
      assert (y = i) by (eapply APART; eauto); subst y; congruence]);
    split; [left; right; exists i, t; auto | ]; split;
    [exists t; eexists; split; [reflexivity | ];
     split; [left; reflexivity | split; [intros NS z _ Z; apply NM in Z; destruct Z; congruence | split]];
     [intros z Z; left; rewrite Ptrofs.unsigned_zero, Z.sub_0_r; eapply mo_vars; eauto |
      intros z Z _; rewrite Ptrofs.unsigned_zero in Z; apply NM in Z; apply Z] | ];
    left; exists d; split; auto; exists i, t; auto end.
- unfold to_own in C1. destruct (class sg vars temps false an); try discriminate. simpl in F.
  rewrite !andb_true_iff in C1. destruct C1 as [[C2 C1] C3]. apply is_out_true in C1.
  destruct (nth_error tys n) as [[ | | | | ty att | | | | ] | ]; try discriminate.
  destruct (nth_error _ j) as [[ | | | | ty' att' | | | | ] | ] eqn:NP; try discriminate.
  apply proj_sumbool_true in C2. subst ty'.
  destruct (co_target _ _ _ _ _ _ _ _ WC _ C1)
    as [Q | (b1 & o1 & targs & tres1 & cc1 & ty1 & a1 & N1 & P1 & TY & N2 & H1 & H2 & H3 & H4)]; [exfalso; eapply Q; eauto | ].
  rewrite F in N1. inv N1. rewrite BODY in TY. unfold type_of_function in TY. inv TY.
  rewrite NP in N2. inv N2.
  split; [destruct P1 as [P1 | P1]; [left; left; auto | ] | ].
  { destruct (classic (private_here b1)) as [PH | NPH]; [left; exact PH | right].
    destruct P1 as [P0 P1]. split; auto. intros c TC IS.
    destruct (may_leave_ok _ _ _ _ C3 NB P0 TC IS) as [X | [X _]]; [exact (P1 _ TC X) | exact (NPH X)]. }
  split.
  + assert (NO: ~ own_var b1) by (intros L; eapply FRESH; eauto; eapply co_args; eauto).
    assert (NM: forall z, numbers_here b1 z -> Nu b1 z)
      by (intros z [Z | (y & t' & EY & _)]; [exact Z | exfalso; apply NO; exists y, t'; auto]).
    exists ty1, att. split; auto. split; auto. split; [intros NS z RZ Z; eapply H2; eauto | ]. split; [ | intros; apply H4; auto].
    intros z PE. destruct (H3 z) as [Z | Z]; [eapply mo_perm; eauto; eapply co_args; eauto | auto | right].
    intros [PL | L]; [left; auto | contradiction].
  + right. split; auto. exists j, o1. auto.
- unfold to_inner in C1. destruct an; try discriminate.
  destruct (part vars an) as [[[r d] ex] | ] eqn:PA; [ | discriminate].
  destruct (nth_error tys n) as [ty' | ] eqn:NT; [ | discriminate].
  destruct ty'; try discriminate. rewrite !andb_true_iff in C1. destruct C1 as [[[D1 D2] D3] D4].
  apply proj_sumbool_true in D1.
  destruct (eval_arg _ _ _ _ _ _ _ EA _ _ NB) as (aj & ty0 & v1 & NA & _ & EX & CV).
  assert (aj = Eaddrof an t) by congruence. subst aj. apply cast_ptr in CV. subst v1.
  inv EX; [ | match goal with X: eval_lvalue _ _ _ _ (Eaddrof _ _) _ _ _ |- _ => inv X end].
  match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => rename X into LV end.
  destruct (inner_holds _ _ _ _ _ _ _ _ _ _ _ _ _ MO TO LV PA eq_refl D2 D3 ltac:(intros x t2 ->; destruct (vars x); congruence)
              ltac:(rewrite BODY; reflexivity))
    as [(x & t2 & -> & EX & H) | (x & t1 & t2 & k & o1 & att & -> & TK & NVK & NPK & H)].
  + destruct (vars x) as [c' | ] eqn:VX; [ | discriminate]. split; [left; right; exists x, t2; auto | ].
    split; [eexists _, _; split; [reflexivity | exact H] | ]. left. exists c'. split; auto. exists x, t2; auto.
  + rewrite TK in D4. apply andb_true_iff in D4. destruct D4 as [D4 LE]. apply is_out_true in D4.
    destruct (co_target _ _ _ _ _ _ _ _ WC _ D4)
      as [Q | (b1 & o2 & targs & tres1 & cc1 & ty1 & a1 & N1 & P1 & TY & N2 & H1)]; [exfalso; eapply Q; eauto | ].
    rewrite NVK in N1. inv N1. rewrite BODY in TY. unfold type_of_function in TY. inv TY. rewrite NPK in N2. inv N2.
    split; [destruct P1 as [P1 | [P0 P1]]; [left; left; auto | ] | ].
    { destruct (classic (private_here b1)) as [PH | NPH]; [left; exact PH | right]. split; auto. intros c TC IS.
      destruct (may_leave_ok _ _ _ _ LE NB P0 TC IS) as [X | [X _]]; [exact (P1 _ TC X) | exact (NPH X)]. }
    split; [eexists _, _; split; [reflexivity | exact (H H1)] | ].
    right. split; auto. exists k, o2. auto.
Qed.

Lemma call_outside: forall n, sig_out sg' = Some n ->
  (forall j aj, source (sig_result sg') = Some j -> nth_error al j = Some aj ->
     cle (class sg vars temps false aj) Any = true)
  /\ match optid with Some id => cle Clean (temps id) = true | None => True end.
Proof.
  intros n SO. unfold call_ok in CO. rewrite SO in CO. rewrite !andb_true_iff in CO.
  destruct CO as [[_ C1] C2]. split; [ | destruct optid; auto].
  intros j aj S N. rewrite S, N in C1. exact C1.
Qed.

Lemma callee_called: well_called ge T private_here numbers_here fd' sg' args m.
Proof.
  constructor.
- intros b' b I. destruct (mo_points _ MO _ _ I) as (V & NP & NL).
  split; auto. split; [unfold private_here; tauto | ]. intros TB.
  destruct (classic (own_var b')) as [L | L]; [right; auto | left].
  destruct (mo_outside _ MO _ _ I TB L) as [O | [TG R]].
  + eapply co_memory; eauto.
  + eapply target_private; eauto.
- intros b TB. destruct (co_tracked _ _ _ _ _ _ _ _ WC _ TB) as (V & NP).
  split. eapply mo_valid; eauto. intros [X | X]; auto. eapply FRESH; eauto.
- intros b [X | X].
  + eapply mo_valid; eauto. eapply co_private; eauto.
  + destruct X as (x & ty & X). destruct (var_contents _ _ _ X) as (c & VX).
    eapply mo_vars; eauto.
- intros id b X. destruct (co_globals _ _ _ _ _ _ _ _ WC _ _ X) as (V & NT & NP).
  split. eapply mo_valid; eauto. split; auto. intros [Y | Y]; auto. eapply FRESH; eauto.
- intros i b o N. destruct (arg_class _ _ _ N) as (aj & _ & V & _). exact V.
- intros n SO. destruct (nth_error args n) as [v | ] eqn:N; [ | left; congruence].
  destruct (classic (exists b o, v = Vptr b o)) as [(b & o & ->) | NV]; [right | left; intros b o X; apply NV; inv X; eauto].
  destruct (call_target _ _ _ SO N) as (PH & (ty & att & NT & HO) & _).
  exists b, o, tys, tres, cc, ty, att. auto 8.
- intros n j b o SO SR N. destruct (call_outside _ SO) as (Z & _).
  destruct (arg_class _ _ _ N) as (aj & N1 & _ & F).
  apply (cle_fits _ _ _ _ (Z _ _ SR N1)) in F. unfold private_here. simpl in F. tauto.
- intros i b o targs0 tres0 cc0 N TY. destruct (eval_arg _ _ _ _ _ _ _ EA _ _ N) as (aj & ty & v1 & _ & N2 & _ & CV).
  intros ty' NT. assert (targs0 = tys) by congruence. subst targs0. apply TL in NT.
  assert (ty' = ty) by congruence. subst ty'. eapply cast_points; eauto.
- exact (mo_numbers _ MO).
- intros b x [N | (y & ty & EY & _)]; [left; eapply co_places; eauto | right; exists y, ty; auto].
- intros i b o targs0 tres0 cc0 ty N TY NT LG. assert (targs0 = tys) by congruence. subst targs0. clear TY.
  destruct (number_arg _ _ _ _ N NT) as (aj & EX & F & OK). destruct ty; try discriminate LG. simpl in OK.
  apply (cle_fits _ _ _ _ OK) in F. simpl in F. unfold private_here. tauto.
- intros i b o targs0 tres0 cc0 ty N PB TY NT ST. assert (targs0 = tys) by congruence. subst targs0. clear TY.
  destruct (number_arg _ _ _ _ N NT) as (aj & EX & F & OK).
  assert (Q: given_struct sg (type_of_params (fn_params f)) vars temps (pointee ty) aj = true
             \/ exists q bf0, known_struct vars (pointee ty) q = true /\ eval_lvalue ge e le m q b o bf0).
  { assert (NA: cle (class sg vars temps false aj) Any = true -> False).
    { intros X. apply (cle_fits _ _ _ _ X) in F. simpl in F. unfold private_here in PB. tauto. }
    destruct ty; try discriminate ST; [destruct ty; try discriminate ST | ]; cbn [number_ok pointee] in OK |- *;
    rewrite !orb_true_iff in OK; (destruct OK as [[OK | OK] | OK]; [contradiction | left; exact OK | right]).
    - destruct aj; try discriminate OK.
      inv EX; [ | match goal with X: eval_lvalue _ _ _ _ (Eaddrof _ _) _ _ _ |- _ => inv X end]. eauto.
    - unfold known_struct in OK. destruct (part vars aj) as [[[r d] []] | ] eqn:PA; try discriminate OK.
      destruct (proj2 (proj2 PARTS) _ _ _ _ PA) as (PT & _).
      assert (AM: access_mode (typeof aj) = By_copy).
      { unfold alike in OK. destruct (typeof aj); try discriminate OK. auto. }
      destruct (path_value _ _ _ _ _ _ _ (or_introl AM) EX _ _ _ PT) as (bf2 & LV2).
      exists aj, bf2. split; auto. unfold known_struct. rewrite PA. exact OK. }
  destruct Q as [G | (q & bf0 & KS & LV)].
  + destruct (given_ok _ _ _ _ _ _ MO TO EX G) as [M | [(M1 & M2) M3]]; [unfold private_here in PB; tauto | ].
    split; auto. intros x X. left. auto.
  + unfold known_struct in KS. destruct (part vars q) as [[[r d] []] | ] eqn:PA; try discriminate KS.
    destruct (part_ok _ _ _ _ _ _ _ _ _ TO LV PA) as (_ & PT & W).
    destruct W as [[W1 W2] | (o0 & OE & O1 & O2 & FW & _)]; [unfold private_here in PB; tauto | ].
    pose proof (path_range ge _ _ _ _ PT). rewrite (alike_size ge _ _ KS). split; [lia | ].
    intros x NX. rewrite OE, <- Z.add_assoc. apply FW. apply (path_number _ _ _ _ _ _ PT eq_refl).
    eapply alike_number; eauto.
Qed.

Hypothesis RL: forall b, droppable private_here sg' args m b -> T b -> may_drop b.

Lemma call_keeps: forall v m1, respects_pointers T private_here numbers_here sg' args m v m1 ->
  memory_ok m1 /\ temps_ok m1 (set_opttemp optid v le) /\ (written_ok m -> written_ok m1)
  /\ (cle (from_source sg vars temps sg' al) Source = true -> (forall b', target sg vargs b' -> target sg' args b') -> written_ok m1).
Proof.
  intros v m1 RP. pose proof call_outside as CO1.
  assert (TG': forall b', target sg' args b' ->
      (exists d, fresh_var b' d /\ cle (from_source sg vars temps sg' al) (flat d) = true)
      \/ (target sg vargs b' /\ forall c, T c -> in_source private_here sg' args m c -> may_return c \/ ptr_in m b' c)).
  { intros b' (n & o & SO & N). destruct (call_target _ _ _ SO N) as (_ & _ & [X | [X Y]]); [left; exact X | right].
    split; auto. intros c TC IS. destruct (may_leave_ok _ _ _ _ Y N (target_untracked _ X) TC IS); tauto. }
  assert (NL': forall b' x ty, target sg vargs b' -> e!x = Some (b', ty) -> False).
  { intros b' x ty TG X. eapply FRESH. exists x, ty; eauto. apply target_valid; auto. }
  split; [ | split; [ | split]].
- constructor.
  + intros. eapply rp_valid; eauto. eapply mo_valid; eauto.
  + intros. eapply mo_perm; eauto. eapply rp_perm; eauto. eapply mo_valid; eauto.
  + intros b' b I. destruct (rp_memory _ _ _ _ _ _ _ _ RP _ _ I) as (V & NP & _).
    unfold private_here in NP. tauto.
  + intros b' b I TB NL. destruct (rp_memory _ _ _ _ _ _ _ _ RP _ _ I) as (_ & _ & Z).
    destruct (Z TB) as [[_ O] | [TG SR]].
    * eapply mo_outside; eauto.
    * destruct (TG' _ TG) as [(d & (x & ty & X & _) & _) | [TG1 LE]]; [exfalso; apply NL; exists x, ty; auto | ].
      destruct (LE _ TB SR) as [Y | Y]; [right; auto | eapply mo_outside; eauto].
  + intros x b ty c X VX. destruct (mo_vars _ MO _ _ _ _ X VX) as (Y1 & Y2 & Y3).
    split. eapply rp_valid; eauto. split.
    { intros o Y. apply Y2. eapply rp_perm; eauto. }
    intros b1 I. destruct (classic (T b1)) as [TB | NT]; [ | apply allows_untracked; auto].
    destruct (rp_memory _ _ _ _ _ _ _ _ RP _ _ I) as (_ & _ & Z).
    destruct (Z TB) as [[_ O] | [TG SR]]; auto.
    destruct (TG' _ TG) as [(d & (x' & ty' & X' & VX') & LE) | [TG1 _]]; [ | exfalso; eauto].
    assert (x = x') by (eapply APART; eauto). subst x'. assert (c = d) by congruence. subst d.
    eapply cle_allows; eauto. apply from_source_ok; auto.
  + intros b x kd q TB ND PE. eapply rp_frees; eauto.
    eapply mo_frees; eauto.
  + exact (rp_numbers _ _ _ _ _ _ _ _ RP).
- intros id b o X. rewrite set_opttemp_get in X.
  assert (OLD: le!id = Some (Vptr b o) -> Mem.valid_block m1 b /\ fits (temps id) b o).
  { intros Y. destruct (TO _ _ _ Y). split; auto. eapply rp_valid; eauto. }
  destruct optid as [i | ]; auto. destruct (peq id i); auto. subst i. inv X.
  destruct (rp_result _ _ _ _ _ _ _ _ RP _ _ eq_refl) as (V & NP & Z). split; auto.
  destruct (sig_out sg') as [n | ] eqn:SO.
  + assert (NP': ~ private_here b) by (intros PH; destruct (NP PH); congruence). clear NP. rename NP' into NP.
    unfold private_here in NP. destruct (CO1 _ eq_refl) as (_ & LE).
    eapply cle_fits; eauto. simpl. split; [tauto | ]. split; [tauto | ].
    intros TB. destruct (Z TB). discriminate.
  + pose proof CO as CO'. unfold call_ok in CO'. rewrite SO in CO'.
    eapply cle_fits; [exact CO' | ].
    assert (A: allows (from_source sg vars temps sg' al) b).
    { destruct (classic (T b)) as [TB | NT]; [ | apply allows_untracked; auto].
      apply from_source_ok; auto. apply Z; auto. }
    assert (C: flat (from_source sg vars temps sg' al) = from_source sg vars temps sg' al).
    { unfold from_source. assert (HN: forall m, hands_over sg' m = false)
        by (intros []; simpl; unfold renews, moving; rewrite ?SO; auto).
      destruct (source _); [ | induction (combine (sig_params sg') al); simpl; rewrite ?HN; auto].
      destruct (nth_error al n); auto.
      destruct (class _ _ _ _ _); simpl; auto; unfold passed;
      try (destruct (is_source sg j), (is_lent sg j); auto); try (unfold echoes; destruct (sig_echo sg && _); [reflexivity | ]); try (unfold reused; destruct (is_lent sg j && _); auto; fail).
      destruct (vars x) as [[] | ]; auto. }
    assert (FR: ~ private_here b -> fits (from_source sg vars temps sg' al) b o).
    { unfold private_here. intros NP'.
      destruct (from_source sg vars temps sg' al); try discriminate C; simpl in *; tauto. }
    destruct (classic (private_here b)) as [PH | NH].
    * destruct (NP PH) as (_ & EG & j & o1 & SR & N). unfold result_of. rewrite EG, SR.
      destruct (arg_class _ _ _ N) as (aj & NA & _ & FJ). rewrite NA. apply join_fits. left. eapply blur_fits; eauto.
    * specialize (FR NH). unfold result_of. destruct (sig_echo sg'); auto.
      destruct (source (sig_result sg')) as [j | ] eqn:SR; auto.
      destruct (nth_error al j) as [aj | ] eqn:NA; [apply join_fits; auto | ].
      unfold from_source in FR. rewrite SR, NA in FR. exact FR.
- intros WO b' b TG I TB. destruct (rp_memory _ _ _ _ _ _ _ _ RP _ _ I) as (_ & _ & Z).
  destruct (Z TB) as [[_ O] | [TG1 SR]]; [eapply WO; eauto | ].
  destruct (TG' _ TG1) as [(d & (x & ty & X & _) & _) | [_ LE]]; [exfalso; eauto | ].
  destruct (LE _ TB SR); [auto | eapply WO; eauto].
- intros LE ALL b' b TG I TB. destruct (rp_memory _ _ _ _ _ _ _ _ RP _ _ I) as (_ & _ & Z).
  destruct (Z TB) as [[NT _] | [TG1 SR]]; [exfalso; auto | ].
  apply (le_allows _ _ _ LE (from_source_ok _ SR TB) TB).
Qed.

End CALL.

(** *** The end of the body *)

Lemma body_ends: forall m v m',
  memory_ok m -> written_ok m ->
  (sig_out sg = None -> sig_result sg = ROwned -> forall b o, v = Vptr b o ->
     ~ Mem.valid_block m0 b /\ forall b', ~ ptr_in m' b' b) ->
  Mem.free_list m (blocks_of_env ge e) = Some m' ->
  (forall b o, v = Vptr b o -> Mem.valid_block m b
     /\ fits (returned_class sg) b o) ->
  respects_pointers T P Nu sg vargs m0 v m'.
Proof.
  intros m v m' MO WO NR FL RV. destruct (free_list_effect _ _ _ FL) as (A & X & C & D).
  assert (GONE: forall b' b, ptr_in m' b' b -> ~ own_var b').
  { intros b' b (o & ofs & q & n & PE & _) (x & ty & EX).
    destruct (var_contents _ _ _ EX) as (c & VX).
    destruct (mo_vars _ MO _ _ _ _ EX VX) as (_ & Y & _).
    eapply D; [ | | exact PE].
    - unfold blocks_of_env. apply in_map_iff. exists (x, (b', ty)). split; [reflexivity | ].
      apply PTree.elements_correct; eauto.
    - apply Y. eapply Mem.perm_max, Mem.perm_implies; [apply X; exact PE | constructor]. }
  constructor.
- intros. apply A. eapply mo_valid; eauto.
- intros. eapply mo_perm; eauto.
- intros b' b I. pose proof (GONE _ _ I) as NL. apply C in I.
  destruct (mo_points _ MO _ _ I) as (V & NP & _). split; auto. split; auto. intros TB.
  destruct (classic (target sg vargs b')) as [TG | NT].
  + right. split; auto. eapply WO; eauto.
  + left. split; auto. destruct (mo_outside _ MO _ _ I TB NL) as [O | [TG _]]; auto. contradiction.
- intros b o ->. destruct (RV _ _ eq_refl) as (V & F). split; auto.
  unfold returned_class in F.
  assert (SRC: fits Source b o -> (P b -> echoed sg vargs b) /\ (T b -> may_return b)) by (simpl; tauto).
  destruct (sig_out sg) eqn:SO; [simpl in F; split; try tauto; intros TB; tauto | ].
  destruct (sig_echo sg) eqn:EG; [ | destruct (SRC F) as [F1 F2]; split; [exact F1 | intros TB; split; [reflexivity | exact (F2 TB)]]].
  destruct (source (sig_result sg)) as [j | ] eqn:SR; [ | destruct (SRC F) as [F1 F2]; split; [exact F1 | intros TB; split; [reflexivity | exact (F2 TB)]]].
  destruct F as [(o' & N) | F]; [ | destruct (SRC F) as [F1 F2]; split; [exact F1 | intros TB; split; [reflexivity | exact (F2 TB)]]].
  split; [intros _; split; auto; split; auto; exists j, o'; auto | ].
  intros TB. split; auto. exists j, b, o'. split; auto. unfold comes_from. rewrite SR. apply Nat.eqb_refl.
- intros b o E RO SO. eapply NR; eauto.
- intros b x k q TB ND PE. eapply leave_keeps; eauto; [ | eapply mo_frees; eauto].
  intros id ty EX. eapply FRESH. exists id, ty; eauto. eapply co_tracked; eauto.
- intros b' b x N Y. eapply (mo_numbers _ MO); [left; exact N | ]. eapply free_list_at; eauto.
Qed.

End CLASSES.

(** ** Running a body *)

Section RUN.

Variable ge: genv.

(** Honest in every run of at most [n] steps. *)

Definition plain_args (P: block -> Prop) (sg: fsig) (vargs: list val) : Prop :=
  forall j b o, nth_error vargs j = Some (Vptr b o) -> is_out sg j = false -> ~ P b.

Definition honest_for (n: nat) (fd: fundef) (x: entry) : Prop :=
  forall T P Nu k vargs m v m' j, (j <= n)%nat -> is_call_cont k ->
    runs ge k j (Callstate fd vargs k m) (Returnstate v k m') ->
    well_called ge T P Nu fd (fst x) vargs m -> (snd x = true -> plain_args P (fst x) vargs) ->
    respects_pointers T P Nu (fst x) vargs m v m'.

Variables (T P: block -> Prop) (Nu: block -> Z -> Prop) (sg: fsig) (vargs: list val) (m0: mem).
Variable vars: locals.
Variable temps: ident -> cls.
Variable callees: expr -> option (list entry).
Variables (fd: fundef) (f: function) (e: env) (K: cont) (N: nat).

Hypothesis VARS: forall x, e!x = None <-> vars x = None.
Hypothesis WC: well_called ge T P Nu fd sg vargs m0.
Hypothesis FRESH: forall b, own_var e b -> ~ Mem.valid_block m0 b.
Hypothesis APART: forall x y b tx ty, e!x = Some (b, tx) -> e!y = Some (b, ty) -> x = y.
Hypothesis PARTS: part_right ge vars temps fd.
Hypothesis SIMPLE: forall x b ty, not_struct vars x = true -> e!x = Some (b, ty) -> is_struct ty = false.
Hypothesis BODY: type_of_fundef fd = type_of_function f.
Hypothesis KC: is_call_cont K.

Hypothesis CALLEES: forall a l le m vf fd' tys tres cc,
  callees a = Some l -> eval_expr ge e le m a vf -> Genv.find_funct ge vf = Some fd' ->
  classify_fun (typeof a) = fun_case_f tys tres cc -> type_of_fundef fd' = Tfunction tys tres cc ->
  exists x, In x l /\ honest_for N fd' x.

Local Notation ok := (body_ok sg (type_of_params (fn_params f)) vars temps callees).
Variable vp: option ident.
Variable still: expr -> bool.
Hypothesis STILL: forall a le m vf fd', still a = true -> eval_expr ge e le m a vf -> Genv.find_funct ge vf = Some fd' ->
  exists ef targs tres cc, fd' = External ef targs tres cc /\ (ef = EF_malloc \/ ef = EF_free).
Local Notation wr := (writes sg (type_of_params (fn_params f)) vars temps callees ge vp still).
Local Notation holds := (written_in T P sg vargs m0).

Inductive cont_ok : cont -> Prop :=
  | cont_end: cont_ok K
  | cont_seq: forall s k, ok s = true -> cont_ok k -> cont_ok (Kseq s k)
  | cont_loop1: forall s1 s2 k, ok s1 = true -> ok s2 = true -> cont_ok k -> cont_ok (Kloop1 s1 s2 k)
  | cont_loop2: forall s1 s2 k, ok s1 = true -> ok s2 = true -> cont_ok k -> cont_ok (Kloop2 s1 s2 k)
  | cont_switch: forall k, cont_ok k -> cont_ok (Kswitch k).

Lemma cont_over: forall k, cont_ok k -> over K k.
Proof. induction 1; constructor; auto. Qed.

Lemma cont_call_cont: forall k, cont_ok k -> call_cont k = K.
Proof. induction 1; auto. apply call_cont_id; auto. Qed.

Lemma cont_is_call: forall k, cont_ok k -> is_call_cont k -> k = K.
Proof. intros k C I. inv C; auto; contradiction. Qed.

Lemma cont_inside: forall k, cont_ok k ->
  match k with
  | Kseq s k => ok s = true /\ cont_ok k
  | Kloop1 s1 s2 k | Kloop2 s1 s2 k => ok s1 = true /\ ok s2 = true /\ cont_ok k
  | Kswitch k => cont_ok k
  | _ => True
  end.
Proof. destruct 1; auto. destruct K; auto; contradiction. Qed.

(** What the rest of the function relies on. [w] is what is written when [k] continues normally, and
  [j] is what was written before the innermost loop, which is all that counts after a [break]. *)

Definition le_base (j w: written_part) : Prop := w = All \/ j = Part nil None.

Fixpoint due (all: bool) (j w: written_part) (k: cont) : Prop :=
  match k with
  | Kseq s k => exists w1 w2, wr all s w = Some w1 /\ (forall m le, holds w1 m le -> holds w2 m le)
                  /\ le_base j w2 /\ due all j w2 k
  | Kloop1 s1 s2 k | Kloop2 s1 s2 k =>
      wr false s1 j <> None /\ wr false s2 j <> None /\ base j = j
      /\ exists all' j' w, le_base j' j /\ le_base j' w /\ (forall m le, holds j m le -> holds w m le) /\ due all' j' w k
  | Kswitch k => exists all' j' w', le_base j' j /\ le_base j' w'
                 /\ (if all then w = All else forall m le, holds j m le -> holds w' m le) /\ due all' j' w' k
  | _ => w = All
  end.

Definition jumps (s: statement) : bool := match s with Sbreak | Scontinue => true | _ => false end.

Definition written_so_far (s: statement) (k: cont) (m: mem) (le: temp_env) : Prop :=
  exists all j w w1 w2, holds w m le /\ le_base j w
    /\ (jumps s = false -> wr all s w = Some w1) /\ (forall m le, holds w1 m le -> holds w2 m le)
    /\ le_base j w2 /\ due all j w2 k /\ (s = Sbreak -> all = true -> w = All).

Lemma break_all: forall all s w w1, wr all s w = Some w1 -> s = Sbreak -> all = true -> w = All.
Proof. intros * W -> ->. simpl in W. destruct w; [auto | discriminate]. Qed.

Lemma le_base_writes: forall all j w s w1, le_base j w -> wr all s w = Some w1 -> le_base j w1.
Proof. intros all j w s w1 [-> | ->] W; [left; eapply writes_from_all; eauto | right; auto]. Qed.

Lemma le_base_holds: forall j w m le, le_base j w -> holds w m le -> holds j m le.
Proof.
  intros j w m le [-> | ->] H; [apply written_ok_in; auto | apply written_nothing].
Qed.

Lemma base_base: forall w, base (base w) = base w.
Proof. destruct w; auto. Qed.

Lemma base_low: forall w, le_base (base w) w.
Proof. destruct w; [left | right]; auto. Qed.

(** One normal step, from [s] to [s1]. *)

Lemma written_next: forall s k m le s1 m1 le1, written_so_far s k m le -> jumps s = false ->
  (forall all w w1, wr all s w = Some w1 -> holds w m le -> exists w0, holds w0 m1 le1 /\ (w = All -> w0 = All)
     /\ exists w1', wr all s1 w0 = Some w1' /\ (forall m le, holds w1' m le -> holds w1 m le)) ->
  written_so_far s1 k m1 le1.
Proof.
  intros s k m le s1 m1 le1 (all & j & w & w1 & w2 & H & LB & W & IMP & LB2 & D & _) JU ST.
  destruct (ST _ _ _ (W JU) H) as (w0 & H0 & A0 & w1' & W1 & IMP1).
  exists all, j, w0, w1', w2. split; auto. split.
  { destruct LB as [-> | ->]; [left; auto | right; auto]. }
  repeat (split; auto). eapply break_all; eauto.
Qed.

(** The normal end of a statement, before [s]. *)

Lemma written_pop: forall s k m le, written_so_far Sskip (Kseq s k) m le -> written_so_far s k m le.
Proof.
  intros s k m le (all & j & w & w1 & w2 & H & LB & W & IMP & LB2 & (w3 & w4 & D1 & D2 & D3 & D4) & _).
  specialize (W eq_refl). inv W.
  exists all, j, w2, w3, w4. repeat (split; auto). eapply break_all; eauto.
Qed.

Lemma written_skip_loop: forall s1 s2 k k' s m le, written_so_far s k' m le ->
  k' = Kloop1 s1 s2 k \/ k' = Kloop2 s1 s2 k ->
  written_so_far s2 (Kloop2 s1 s2 k) m le /\ written_so_far Sskip k m le
  /\ written_so_far (Sloop s1 s2) k m le.
Proof.
  intros s1 s2 k k' s m le (all & j & w & w1 & w2 & H & LB & _ & _ & _ & D & _) KK.
  assert (D': due all j w2 (Kloop1 s1 s2 k)) by (destruct KK; subst; exact D). clear D. simpl in D'.
  destruct D' as (N1 & N2 & BB & all' & j' & w' & LJ' & LJ & IJ & D).
  destruct (wr false s1 j) as [x1 | ] eqn:W1; [ | congruence]. destruct (wr false s2 j) as [x2 | ] eqn:W2; [ | congruence].
  assert (HJ: holds j m le) by (eapply le_base_holds; eauto).
  assert (RJ: le_base j j) by (destruct j as [ | l c]; [left; auto | right; auto]).
  split; [ | split].
- exists false, j, j, x2, x2. split; auto. split; auto. split; auto. split; auto. split; [eapply le_base_writes; eauto | ].
  split; [ | discriminate].
  simpl. rewrite W1, W2. split; [discriminate | ]. split; [discriminate | ]. split; auto. exists all', j', w'. auto.
- exists all', j', w', w', w'. simpl. repeat (split; auto). discriminate.
- exists all', j', j, j, w'. split; auto. split; [exact LJ' | ].
  split. { intros _. simpl. rewrite BB, W1, W2. auto. } repeat (split; auto). discriminate.
Qed.

Lemma written_enter_loop: forall s1 s2 k m le, written_so_far (Sloop s1 s2) k m le ->
  written_so_far s1 (Kloop1 s1 s2 k) m le.
Proof.
  intros s1 s2 k m le (all & j & w & w1 & w2 & H & LB & W & IMP & LB2 & D & _). specialize (W eq_refl). simpl in W.
  destruct (wr false s1 (base w)) as [x1 | ] eqn:W1; [ | discriminate].
  destruct (wr false s2 (base w)) as [x2 | ] eqn:W2; inv W.
  assert (HB: holds (base w) m le) by (apply written_base; auto).
  assert (RB: le_base (base w) (base w)) by (destruct w; [left | right]; auto).
  exists false, (base w), (base w), x1, x1. split; auto. split; auto. split; auto. split; auto.
  split; [eapply le_base_writes; eauto | ]. split; [ | discriminate].
  simpl. rewrite W1, W2, base_base. split; [discriminate | ]. split; [discriminate | ]. split; auto.
  exists all, j, w2. split; auto. destruct LB as [-> | ->]; [left | right]; auto.
Qed.

Lemma written_enter_switch: forall a sl k m le z, written_so_far (Sswitch a sl) k m le ->
  written_so_far (seq_of_labeled_statement (select_switch z sl)) (Kswitch k) m le.
Proof.
  intros a sl k m le z (all & j & w & w1 & w2 & H & LB & W & IMP & LB2 & D & _). specialize (W eq_refl). simpl in W.
  assert (LJ: le_base j (base w)) by (destruct LB as [-> | ->]; [left | right]; auto).
  assert (X: exists all1 x, wr all1 (seq_of_labeled_statement (select_switch z sl)) w = Some x
            /\ (if all1 then x = All else forall m le, holds (base w) m le -> holds w2 m le)).
  { match type of W with (if ?c then _ else _) = _ => destruct c eqn:WE end.
    - inv W. destruct (writes_chosen _ _ _ _ _ _ _ _ true z _ _ WE) as (x & WX & EN). exists true, x. split; auto.
      destruct x; [auto | discriminate].
    - match type of W with (if ?c then _ else _) = _ => destruct c eqn:WE2 end; inv W.
      destruct (writes_chosen _ _ _ _ _ _ _ _ false z _ _ WE2) as (x & WX & _). exists false, x. auto. }
  destruct X as (all1 & x & WX & EN).
  exists all1, (base w), w, x, x. split; auto. split; [apply base_low | ]. split; auto. split; auto.
  split; [eapply le_base_writes; [apply base_low | eauto] | ]. split; [ | eapply break_all; eauto].
  exists all, j, w2. auto.
Qed.

(** After the [switch], or in a loop around it. *)

Lemma written_leave_switch: forall s k m le, written_so_far s (Kswitch k) m le -> s = Sskip \/ s = Sbreak ->
  written_so_far Sskip k m le.
Proof.
  intros s k m le (all & j & w & w1 & w2 & H & LB & W & IMP & _ & (all' & j' & w' & LJ' & LJ & IJ & D) & BR) S.
  exists all', j', w', w', w'. split.
  { destruct all; [ | apply IJ; eapply le_base_holds; eauto].
    apply written_ok_in. destruct S as [-> | ->].
    - specialize (W eq_refl). inv W. exact (IMP _ _ H).
    - rewrite (BR eq_refl eq_refl) in H. exact H. }
  repeat (split; auto). discriminate.
Qed.

Lemma written_continue_switch: forall k m le, written_so_far Scontinue (Kswitch k) m le -> written_so_far Scontinue k m le.
Proof.
  intros k m le (all & j & w & w1 & w2 & H & LB & W & IMP & _ & (all' & j' & w' & LJ' & LJ & IJ & D) & BR).
  assert (HJ: holds j m le) by (eapply le_base_holds; eauto).
  assert (X: exists w0, holds w0 m le /\ le_base j' w0).
  { destruct LJ' as [-> | ->]; [exists w'; split; [apply written_ok_in; exact HJ | auto] | ].
    exists (Part nil None). split; [apply written_nothing | right; auto]. }
  destruct X as (w0 & H0 & L0). exists all', j', w0, w', w'. repeat (split; auto); discriminate.
Qed.

Lemma written_jump: forall s0 s k m le, written_so_far s0 (Kseq s k) m le -> jumps s0 = true -> written_so_far s0 k m le.
Proof.
  intros s0 s k m le (all & j & w & w1 & w2 & H & LB & _ & _ & LB2 & (w3 & w4 & D1 & D2 & D3 & D4) & BR) JU.
  exists all, j, w, w4, w4. split; auto. split; auto. split; [congruence | ]. auto.
Qed.

Lemma written_return: forall a k m le, written_so_far (Sreturn a) k m le -> written_ok T P sg vargs m0 m.
Proof.
  intros a k m le (all & j & w & w1 & w2 & H & _ & W & _). specialize (W eq_refl). simpl in W.
  destruct w; [exact H | discriminate].
Qed.

(** [vp] still has the value of the argument. *)

Definition param_kept (le: temp_env) : Prop :=
  forall x, vp = Some x -> forall b o, target_at sg vargs b o -> le!x = Some (Vptr b o).

(** One step of the function itself. *)

Lemma written_step: forall s k le m t s2, loose_step ge (State f s k e le m) t s2 ->
  ok s = true -> cont_ok k ->
  memory_ok ge T P sg vargs m0 vars e Nu m -> temps_ok T P sg vargs m0 temps e m le ->
  param_kept le -> written_so_far s k m le ->
  forall s1 k1 le1 m1, s2 = State f s1 k1 e le1 m1 -> param_kept le1 /\ written_so_far s1 k1 m1 le1.
Proof.
  intros s k le m t s2 ST OK CK MO TO PK WO. inv_loose ST; simpl in OK; try discriminate; intros s1' k1' le1' m1' E2; try discriminate E2; injection E2 as <- <- <- <-; (split; [try exact PK | ]);
    try (exact (written_pop _ _ _ _ WO)); try (eapply written_jump; [exact WO | reflexivity]).
- (* assignment *)
  apply andb_true_iff in OK. destruct OK as [OK SPA].
  eapply written_next; [exact WO | reflexivity | ]. simpl. intros all w w1 W HW. inv W.
  exists (add_store sg (type_of_params (fn_params f)) vars temps ge a1 w). split.
  { eapply store_written; [exact VARS | exact WC | exact FRESH | exact APART | exact PARTS | exact SIMPLE | exact BODY | exact MO | exact TO | eauto ..]. }
  split; [intros ->; reflexivity | ]. eauto.
- (* set *)
  destruct WO as (all & j & w & w1 & w2 & _ & _ & W & _). specialize (W eq_refl). simpl in W.
  destruct (may_set vp id) eqn:MS; [ | discriminate]. clear W. intros x E. rewrite PTree.gso; auto.
  unfold may_set in MS. rewrite E in MS. intros <-. rewrite Pos.eqb_refl in MS. discriminate.
- eapply written_next; [exact WO | reflexivity | ]. simpl. intros all w w1 W HW.
  destruct (may_set vp id && _); inv W. eexists. split; [eapply note_set_ok; eauto | ].
  split; [intros ->; reflexivity | eauto].
- (* sequence *)
  destruct WO as (all & j & w & w1 & w2 & H1 & H2 & W & H4 & H5 & H6 & _). specialize (W eq_refl). simpl in W.
  destruct (wr all s1 w) as [w3 | ] eqn:W1; [ | discriminate].
  exists all, j, w, w3, w3. split; auto. split; auto. split; auto. split; auto.
  split; [eapply le_base_writes; [exact H2 | exact W1] | ]. split; [ | eapply break_all; eauto].
  exists w1, w2. auto.
- (* if *)
  eapply written_next; [exact WO | reflexivity | ]. simpl. intros all w w1 W HW.
  destruct (wr all s1 _) as [x1 | ] eqn:W1; [ | discriminate].
  destruct (wr all s0 _) as [x2 | ] eqn:W2; inv W.
  assert (NO: forall c, tested vp a = Some c -> c <> b -> written_ok T P sg vargs m0 m).
  { intros c TE NE b' b0 TG. exfalso. apply NE. symmetry.
    eapply tested_ok; eauto. }
  assert (HR: holds (refine sg (type_of_params (fn_params f)) vars temps ge b a w) m le) by (eapply refine_ok; eauto).
  set (wb := refine sg (type_of_params (fn_params f)) vars temps ge b a w) in *.
  exists (match tested vp a with Some c => if Bool.eqb c b then wb else All | None => wb end). split; [ | split].
  + destruct (tested vp a) as [c | ]; auto. destruct (Bool.eqb c b) eqn:Q; auto.
    apply (NO c); auto. intros ->. rewrite eqb_reflx in Q. discriminate.
  + intros ->. subst wb. destruct (tested vp a) as [c | ]; auto. destruct (Bool.eqb c b); auto.
  + destruct b.
    * exists x1. split; [ | intros; apply written_meet; auto].
      rewrite <- W1. destruct (tested vp a) as [[] | ]; auto.
    * exists x2. split; [ | intros; apply written_meet; auto].
      rewrite <- W2. destruct (tested vp a) as [[] | ]; auto.
- apply written_enter_loop; auto.
- eapply written_skip_loop; eauto.
- eapply written_skip_loop; eauto.
- eapply written_skip_loop; eauto.
- eapply written_skip_loop; eauto.
- eapply written_enter_switch; eauto.
- eapply written_leave_switch; eauto.
- apply written_continue_switch; auto.
Qed.

(** What a call may release was stored by this function, or the signature lets it be released. *)

Lemma written_releases: forall optid a al k m le l sg' h, written_so_far (Scall optid a al) k m le ->
  callees a = Some l -> In (sg', h) l -> releases_ok sg vars temps al sg' = true ->
  release_right ge T P sg vargs m0 vars temps f m le al sg'.
Proof.
  intros * (all & j & w & w1 & w2 & HW & _ & W & _) CE IN RO aj I. specialize (W eq_refl). simpl in W.
  destruct (_ && _) eqn:RN in W; [clear W | discriminate]. apply andb_true_iff in RN. destruct RN as [_ RN].
  unfold releases_now in RN. unfold releases_ok in RO. rewrite CE in RN. destruct (fills_new sg); simpl in RN, RO.
- rewrite forallb_forall in RN. specialize (RN _ IN). rewrite forallb_forall in RN. specialize (RN _ I). simpl in RN.
  apply orb_true_iff in RN. destruct RN as [RN | RN]; [left; exact RN | right; eauto].
- left. rewrite forallb_forall in RO. exact (RO _ I).
Qed.

(** What a variable gets. *)

Lemma written_set: forall id a k m le b o, written_so_far (Sset id a) k m le -> set_ok sg vars temps id a = true ->
  memory_ok ge T P sg vargs m0 vars e Nu m -> temps_ok T P sg vargs m0 temps e m le ->
  eval_expr ge e le m a (Vptr b o) -> Mem.valid_block m b /\ fits T P sg vargs m0 e (temps id) b o.
Proof.
  intros * (all & j & w & w1 & w2 & HW & _ & W & _) SO MO TO EV. specialize (W eq_refl). simpl in W.
  destruct (_ && _) eqn:RN in W; [clear W | discriminate]. apply andb_true_iff in RN. destruct RN as [_ RN].
  destruct (proj1 (class_ok ge T P sg vargs m0 vars temps e VARS Nu fd WC FRESH APART PARTS m le MO TO) _ _ EV _ _ eq_refl) as [V F].
  split; auto. eapply set_fits; [exact SO | exact F | ]. intros FN.
  unfold reads_now in RN. apply orb_true_iff in RN. destruct RN as [RN | RN]; [left; exact RN | ].
  right. intros TB.
  edestruct filled_right as (_ & _ & X); [.. | exact HW | exact RN | exact EV | eapply fills_new_true; [exact FN | exact (X TB)]]; eauto.
Qed.

(** After a call. *)

Lemma written_called: forall optid a al k m le l sg' h vf fd' tys tl tres cc args cnt k1 v m1,
  written_so_far (Scall optid a al) k m le -> param_kept le ->
  callees a = Some l -> In (sg', h) l -> eval_expr ge e le m a vf -> Genv.find_funct ge vf = Some fd' ->
  classify_fun (typeof a) = fun_case_f tys tres cc -> eval_exprlist ge e le m al tl args -> extends tys tl ->
  is_call_cont k1 -> runs ge k1 cnt (Callstate fd' args k1 m) (Returnstate v k1 m1) ->
  (written_ok T P sg vargs m0 m -> written_ok T P sg vargs m0 m1) ->
  (cle (from_source sg vars temps sg' al) Source = true -> (forall b', target sg vargs b' -> target sg' args b') ->
     written_ok T P sg vargs m0 m1) ->
  param_kept (set_opttemp optid v le) /\ written_so_far Sskip k m1 (set_opttemp optid v le).
Proof.
  intros * WO PK CE IN EF FF CF EA XT KC1 R1 C D. split.
- destruct WO as (all & j & w & w1 & w2 & _ & _ & W & _). specialize (W eq_refl). simpl in W.
  destruct (_ && _) eqn:RN in W; [clear W | discriminate]. apply andb_true_iff in RN. destruct RN as [RN _].
  destruct optid as [i | ]; auto.
  intros x E. simpl. rewrite PTree.gso; auto.
  unfold may_set in RN. rewrite E in RN. intros <-. rewrite Pos.eqb_refl in RN. discriminate.
- eapply written_next; [exact WO | reflexivity | ]. simpl. intros all w w1 W HW.
  destruct (_ && _) in W; inv W.
    exists (if fills_own sg vars temps callees ge vp a al then All else after_call still a w). split.
    { destruct (fills_own sg vars temps callees ge vp a al) eqn:FO.
      2: { destruct w as [ | l0 c0]; [apply C; exact HW | ]. destruct l0 as [ | r0 l0]; [apply written_nothing | ].
        cbn [after_call]. destruct (still a) eqn:SA; [ | apply written_nothing]. split; [ | discriminate]. intros b' o b x TG CX PA TB.
        edestruct STILL as (ef & ta & tr & cc9 & FE & EF9); [exact SA | eassumption | eassumption | ]. rewrite FE in R1.
        apply (proj1 HW b' o b x TG CX); [ | exact TB].
        eapply primitive_at; [exact EF9 | eapply runs_run_to; exact R1 | exact PA]. }
      unfold fills_own in FO. rewrite CE in FO.
      destruct (typeof a) as [ | | | | | | targs tres0 cc0 | | ] eqn:TA; try discriminate. simpl in CF. inv CF.
      rewrite forallb_forall in FO. specialize (FO _ IN). cbn [fst] in FO. apply andb_true_iff in FO. destruct FO as [FS FO].
      apply D; [exact FS | ]. intros b' TG.
      destruct (sig_out sg') as [n | ] eqn:SO; [ | discriminate].
      destruct (nth_error al n) as [[ | | | | | y ty0 | | q ty0 | | | | | | ] | ] eqn:AN; try discriminate.
      2: {
        destruct ty0 as [ | | | | ty0 at0 | | | | ]; try discriminate.
        destruct (nth_error tys n) as [[ | | | | ty att | | | | ] | ] eqn:TN; try discriminate. apply XT in TN.
        destruct vp as [z | ] eqn:VP; [ | discriminate].
        destruct (path ge q) as [[[r d] ex] | ] eqn:PT; [ | discriminate].
        destruct r as [ | | | | | | r t1 | | | | | | | ]; try discriminate. destruct r as [ | | | | | y t2 | | | | | | | | ]; try discriminate.
        apply Pos.eqb_eq in FO. subst z. destruct TG as (n9 & o3 & TX).
        assert (LY: le!y = Some (Vptr b' o3)) by (apply PK; auto; exists n9; exact TX).
        destruct (eval_arg' _ _ _ _ _ _ _ EA _ _ _ AN TN) as (v2 & v3 & N2 & EX & CV).
        inv EX; [ | match goal with X: eval_lvalue _ _ _ _ (Eaddrof _ _) _ _ _ |- _ => inv X end].
        match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ =>
          destruct (path_eval ge e le m _ _ _ _ X _ _ _ PT) as (_ & o4 & LR & _) end.
        inv LR. match goal with X: eval_expr _ _ _ _ _ _ |- _ => inv X end;
          [ | match goal with X: eval_lvalue _ _ _ _ (Etempvar _ _) _ _ _ |- _ => inv X end].
        match goal with X: _ ! y = Some _ |- _ => rewrite LY in X; inv X end.
        exists n, ofs. split; auto. rewrite N2. f_equal.
        unfold sem_cast in CV; simpl in CV; destruct Archi.ptr64; inv CV; reflexivity. }
      destruct ty0 as [ | | | | ty0 at0 | | | | ]; try discriminate.
      destruct (nth_error tys n) as [[ | | | | ty att | | | | ] | ] eqn:TN; try discriminate. apply XT in TN.
      destruct vp as [z | ] eqn:VP; [ | discriminate]. apply Pos.eqb_eq in FO. subst z.
      destruct TG as (n9 & o3 & TX).
        assert (LY: le!y = Some (Vptr b' o3)) by (apply PK; auto; exists n9; exact TX). exists n, o3. split; auto.
      clear - EA AN TN LY. revert n AN TN. induction EA; intros [ | n] AN TN; simpl in *; try discriminate; eauto.
      inv AN. inv TN. match goal with X: eval_expr _ _ _ _ _ _ |- _ => inv X end;
        [ | match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
      match goal with X: _ ! y = Some _ |- _ => rewrite LY in X; inv X end.
      match goal with X: sem_cast _ _ _ _ = _ |- _ => unfold sem_cast in X; simpl in X; destruct Archi.ptr64; inv X end; reflexivity. }
    split; [intros ->; destruct (fills_own _ _ _ _ _ _ _ _); reflexivity | eauto].
Qed.

Theorem body_runs: forall n, (n <= N)%nat -> forall s k le m v m',
  runs ge K n (State f s k e le m) (Returnstate v K m') ->
  ok s = true -> cont_ok k ->
  memory_ok ge T P sg vargs m0 vars e Nu m -> temps_ok T P sg vargs m0 temps e m le ->
  param_kept le -> written_so_far s k m le ->
  (sig_out sg = None -> sig_result sg = ROwned -> forall b o, v = Vptr b o ->
     ~ Mem.valid_block m0 b /\ forall b', ~ ptr_in m' b' b) ->
  respects_pointers T P Nu sg vargs m0 v m'.
Proof.
  induction n as [n IH] using (well_founded_induction lt_wf).
  intros LN s k le m v m' R OK CK MO TO PK WO NEW. inv R.
  match goal with X: loose_step _ _ _ _ |- _ => rename X into ST end.
  match goal with X: runs _ _ _ _ _ |- _ => rename X into R end.
  assert (GO: forall s1 k1 le1 m1, s2 = State f s1 k1 e le1 m1 ->
    ok s1 = true -> cont_ok k1 ->
    memory_ok ge T P sg vargs m0 vars e Nu m1 -> temps_ok T P sg vargs m0 temps e m1 le1 ->
    respects_pointers T P Nu sg vargs m0 v m').
  { intros. subst s2. destruct (written_step _ _ _ _ _ _ ST OK CK MO TO PK WO _ _ _ _ eq_refl). eapply IH; eauto; lia. }
  assert (END: forall v1 m1, s2 = Returnstate v1 K m1 -> written_ok T P sg vargs m0 m ->
    Mem.free_list m (blocks_of_env ge e) = Some m1 ->
    (forall b o, v1 = Vptr b o -> Mem.valid_block m b
      /\ fits T P sg vargs m0 e (returned_class sg) b o) ->
    respects_pointers T P Nu sg vargs m0 v m').
  { intros v1 m1 -> WK FL RV. apply runs_returned in R. inv R.
    eapply body_ends; eauto. }
  inv_loose ST; simpl in OK; try discriminate.
- (* assignment *)
  apply andb_true_iff in OK. destruct OK as [OK SPA].
  edestruct assign_keeps as (A & B & C);
    [exact VARS | exact WC | exact FRESH | exact APART | exact PARTS | exact SIMPLE | exact BODY | exact MO | exact TO | eauto .. | ].
  eapply GO; eauto.
- (* set *)
  eapply GO; eauto.
  intros i b o X. rewrite PTree.gsspec in X. destruct (peq i id); auto.
  inv X. eapply written_set; eauto.
- (* call *)
  apply andb_true_iff in OK. destruct OK as [NKO OK].
  destruct (callees a) as [l | ] eqn:CE; [ | discriminate].
  edestruct CALLEES as ([sg' h] & IN & HF); eauto.
  rewrite forallb_forall in OK. specialize (OK _ IN). simpl in OK.
  rewrite !andb_true_iff in OK. destruct OK as [[OK AO] RO].
  destruct (runs_split ge K _ _ _ _ R optid f e le k) as (n1 & n2 & v1 & m1 & R1 & R2 & LEN).
  { apply cont_over; auto. } { constructor. }
  assert (RP: respects_pointers T (private_here P e) (numbers_here ge e Nu) sg' vargs0 m v1 m1).
  { eapply HF; [ | | exact R1 | | ]. lia. exact I. simpl. eapply callee_called; eauto.
    intros HE. simpl in HE. subst h. unfold args_ok in AO. simpl in AO.
    rewrite forallb_forall in AO. intros j b o NA NO.
    edestruct arg_class as (aj & N1 & _ & F1);
      [exact VARS | exact WC | exact FRESH | exact APART | exact PARTS | exact MO | exact TO | eauto | exact NA | ].
    assert (I: In (j, aj) (combine (seq O (length al)) al)).
    { eapply in_combine; [ | exact N1]. rewrite nth_error_seq.
      replace (Nat.ltb j (length al)) with true; auto. symmetry. apply Nat.ltb_lt. apply nth_error_Some. congruence. }
    apply AO in I. simpl in I. unfold is_out in NO. simpl in NO. rewrite NO in I. simpl in I. rename I into N1'. clear N1. rename N1' into N1. apply (cle_fits _ _ _ _ _ _ _ _ _ _ N1) in F1.
    unfold private_here. simpl in F1. tauto. }
  pose proof (written_releases _ _ _ _ _ _ _ _ _ WO CE IN RO) as RR.
  edestruct (call_keeps ge T P sg vargs m0 vars temps e) with (m := m) (le := le) as (A & B & C & D);
    [.. | eapply releases; eauto | exact RP | ]; eauto.
  destruct (runs_return _ _ _ _ _ _ _ _ _ _ _ _ R2 (cont_over _ CK)) as (n3 & -> & X3).
  edestruct written_called as (PK1 & WO1); [exact WO | exact PK | exact CE | exact IN | eassumption | eassumption | eassumption | eassumption | eapply converted_extends; eassumption | | exact R1 | exact C | exact D | ]. { exact I. }
  eapply IH; [ | | exact X3 | | | | | | | ]; eauto; lia.
- (* sequence *)
  apply andb_true_iff in OK. destruct OK as [O1 O2].
  eapply GO; eauto. constructor; auto.
- apply cont_inside in CK; decompose [and] CK; clear CK. eapply GO; eauto.
- apply cont_inside in CK; decompose [and] CK; clear CK. eapply GO; eauto.
- apply cont_inside in CK; decompose [and] CK; clear CK. eapply GO; eauto.
- (* if *)
  apply andb_true_iff in OK. destruct OK as [O1 O2].
  eapply GO; eauto. destruct b; auto.
- (* loop *)
  apply andb_true_iff in OK. destruct OK as [O1 O2].
  eapply GO; eauto. constructor; auto.
- apply cont_inside in CK; decompose [and] CK; clear CK. eapply GO; eauto. constructor; auto.
- apply cont_inside in CK; decompose [and] CK; clear CK. eapply GO; eauto.
- apply cont_inside in CK; decompose [and] CK; clear CK. eapply GO; eauto.
  simpl. apply andb_true_iff; auto.
- apply cont_inside in CK; decompose [and] CK; clear CK. eapply GO; eauto.
- (* return *)
  eapply END; eauto. rewrite (cont_call_cont _ CK). reflexivity.
  eapply written_return; eauto. intros; discriminate.
- eapply END; eauto. rewrite (cont_call_cont _ CK). reflexivity. eapply written_return; eauto.
  intros b o ->. match goal with X: sem_cast _ _ _ _ = _ |- _ => apply cast_ptr in X; subst end.
  match goal with X: eval_expr _ _ _ _ _ _ |- _ =>
    destruct (proj1 (class_ok ge T P sg vargs m0 vars temps e VARS Nu fd WC FRESH APART PARTS m le MO TO) _ _ X _ _ eq_refl) end.
  split; auto. eapply cle_fits; eauto.
- (* the end of the body *)
  assert (k = K) by (apply cont_is_call; auto). subst k.
  eapply END; eauto; [ | intros; discriminate].
  destruct WO as (all & j & w & w1 & w2 & H1 & H2 & W & H4 & H5 & H6 & _). specialize (W eq_refl). inv W.
  assert (w2 = All) by (destruct K; try contradiction; exact H6). subst w2. apply (H4 _ _ H1).
- (* switch *)
  eapply GO; eauto; [ | constructor; auto].
  apply (select_switch_all (fun s => ok s = true)); auto.
  + intros s1 s3 X Y. simpl. rewrite X; auto.
  + revert OK. clear. induction sl; simpl; intros OK; auto. apply andb_true_iff in OK. destruct OK; auto.
- apply cont_inside in CK. eapply GO; eauto.
- apply cont_inside in CK. eapply GO; eauto.
Qed.

End RUN.

(** ** Functions that return new memory

  If a function returns memory that it allocated, its caller may count on it that the block did not
  exist before and that no other pointer to it is left. This second, simpler pass proves that. Some
  temporaries, [nw], hold only new memory: results of calls that allocate, and copies of these. Their
  value is never stored in memory, and only such a value is returned. *)

Section NEWMEM.

Variable nw: ident -> bool.
Variable callees: expr -> option (list entry).

(** Whether the value of [a], or its address if [lv], may point to that memory. *)

Fixpoint may_new (lv: bool) (a: expr) : bool :=
  match a with
  | Etempvar x _ => nw x
  | Ederef a ty => if lv || negb (loads ty) then may_new false a else false
  | Efield a _ ty => if lv || negb (loads ty) then may_new false a else false
  | Eaddrof a _ => may_new true a
  | Eunop _ _ _ => false
  | Ebinop _ a1 a2 _ => may_new false a1 || may_new false a2
  | Ecast a _ => may_new false a
  | _ => false
  end.

(** The value of [a] is not a pointer to anything else. *)

Fixpoint only_new (a: expr) : bool :=
  match a with
  | Etempvar x _ => nw x
  | Ecast a _ => only_new a
  | Econst_int _ _ | Econst_long _ _ => true
  | _ => false
  end.

Definition is_owned (r: rmode) : bool := match r with ROwned => true | _ => false end.

Definition new_call (optid: option ident) (tys: list type) (al: list expr) (sg: fsig) : bool :=
  match sig_out sg with Some _ => false | None => true end
  && forallb (fun x => negb (may_new false (snd (snd x)))
                       || negb (is_long (fst (snd x))) && (negb (comes_from sg (fst x)) || is_owned (sig_result sg)
                              || match optid with None => true | Some _ => false end))
       (combine (seq O (length al)) (combine tys al))
  && forallb (fun j => Nat.ltb j (length tys) || negb (comes_from sg j)) (seq O (length al))
  && match optid with Some x => negb (nw x) || is_owned (sig_result sg) | None => true end.

Fixpoint returns_new (s: statement) : bool :=
  match s with
  | Sskip | Sbreak | Scontinue | Sreturn None => true
  | Sreturn (Some a) => only_new a
  | Sset x a => if nw x then only_new a else negb (may_new false a)
  | Sassign _ a => negb (may_new false a)
  | Scall optid a al =>
      match callees a, classify_fun (typeof a) with
      | Some l, fun_case_f tys _ _ => forallb (fun x => new_call optid tys al (fst x)) l
      | _, _ => false end
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => returns_new s1 && returns_new s2
  | Sswitch _ sl => cases_new sl
  | _ => false
  end
with cases_new (sl: labeled_statements) : bool :=
  match sl with LSnil => true | LScons _ s sl => returns_new s && cases_new sl end.

Variable ge: genv.
Variables (m0: mem) (e: env) (f: function) (K: cont) (N: nat).

Hypothesis KC: is_call_cont K.
Hypothesis FRESH: forall b, own_var e b -> ~ Mem.valid_block m0 b.
Hypothesis GLOB: forall id b, Genv.find_symbol ge id = Some b -> Mem.valid_block m0 b.
Hypothesis CALLEES: forall a l le m vf fd' tys tres cc,
  callees a = Some l -> eval_expr ge e le m a vf -> Genv.find_funct ge vf = Some fd' ->
  classify_fun (typeof a) = fun_case_f tys tres cc -> type_of_fundef fd' = Tfunction tys tres cc ->
  exists x, In x l /\ honest_for ge N fd' x.

(** [F] is the new memory. *)

Record new_ok (F: block -> Prop) (m: mem) (le: temp_env) : Prop := {
  nm_old: forall b, Mem.valid_block m0 b -> Mem.valid_block m b;
  nm_new: forall b, F b -> Mem.valid_block m b /\ ~ Mem.valid_block m0 b;
  nm_mem: forall b' b, ptr_in m b' b -> Mem.valid_block m b /\ ~ F b;
  nm_env: forall b, own_var e b -> Mem.valid_block m b /\ ~ F b;
  nm_temps: forall x b o, le!x = Some (Vptr b o) -> Mem.valid_block m b /\ (if nw x then F b else ~ F b)
}.

Lemma new_eval: forall F m le, new_ok F m le ->
  (forall a v, eval_expr ge e le m a v -> forall b o, v = Vptr b o ->
     Mem.valid_block m b /\ (may_new false a = false -> ~ F b))
  /\ (forall a b o bf, eval_lvalue ge e le m a b o bf ->
     Mem.valid_block m b /\ (may_new true a = false -> ~ F b)).
Proof using GLOB.
  intros F m le OK. apply eval_expr_lvalue_ind; intros; try discriminate.
- subst v. destruct (nm_temps _ _ _ OK _ _ _ H) as [V X]. split; auto. simpl. intros E. rewrite E in X. auto.
- inv H1. auto.
- subst v. exfalso. eapply unary_ptr; eauto.
- subst v. destruct (binary_ptr _ _ _ _ _ _ _ _ _ (or_introl H3)) as [(o1 & ->) | (o2 & ->)]; simpl;
  [destruct (H0 _ _ eq_refl) | destruct (H2 _ _ eq_refl)]; split; auto; intros E; apply orb_false_iff in E; tauto.
- subst v. apply cast_ptr in H1. subst v1. simpl. eauto.
- subst v. destruct H0 as [V X]. destruct (loads (typeof a)) eqn:LD.
  + assert (I: exists b1, ptr_in m b1 b).
    { inv H1; try (unfold loads in LD;
        match goal with X: access_mode _ = _ |- _ => rewrite X in LD; discriminate end).
      match goal with X: Mem.loadv _ _ _ = _ |- _ => apply loadv_load, load_ptr in X; eauto end.
      match goal with X: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv X end. }
    destruct I as (b1 & I). destruct (nm_mem _ _ _ OK _ _ I). auto.
  + assert (loc = b).
    { inv H1; auto; [unfold loads in LD;
        match goal with X: access_mode _ = _ |- _ => rewrite X in LD; discriminate end | 
        match goal with X: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv X end]. }
    subst loc. split; auto. intros E. apply X. destruct a; simpl in *; auto; rewrite LD in E; exact E.
- subst v. destruct (binary_ptr ge _ _ _ _ _ m _ _ (or_intror H4)) as [(o1 & ->) | (o2 & ->)]; simpl;
  [destruct (H0 _ _ eq_refl) | destruct (H2 _ _ eq_refl)]; split; auto; intros E; apply orb_false_iff in E; tauto.
- destruct (H0 _ _ H2) as (id & G). pose proof (GLOB _ _ G) as V. split; [eapply nm_old; eauto | ].
  intros _ X. apply (nm_new _ _ _ OK) in X. tauto.
- assert (L: own_var e l) by (exists id, ty; auto). destruct (nm_env _ _ _ OK _ L). auto.
- pose proof (GLOB _ _ H0) as V. split; [eapply nm_old; eauto | ]. intros _ X. apply (nm_new _ _ _ OK) in X. tauto.
- destruct (H0 _ _ eq_refl). auto.
- destruct (H0 _ _ eq_refl). auto.
- destruct (H0 _ _ eq_refl). auto.
Qed.

Lemma only_new_ok: forall F m le, new_ok F m le -> forall a v b o, eval_expr ge e le m a v -> only_new a = true ->
  v = Vptr b o -> F b.
Proof using.
  intros F m le OK. induction a; intros v b0 o EV ON E; try discriminate ON; subst v;
  inv EV; try (match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end).
- match goal with X: le!_ = _ |- _ => destruct (nm_temps _ _ _ OK _ _ _ X) as [_ Y] end.
  simpl in ON. rewrite ON in Y. exact Y.
- match goal with X: sem_cast _ _ _ _ = _ |- _ => apply cast_ptr in X; subst end. eauto.
Qed.

Inductive cont_new : cont -> Prop :=
  | new_end: cont_new K
  | new_seq: forall s k, returns_new s = true -> cont_new k -> cont_new (Kseq s k)
  | new_loop1: forall s1 s2 k, returns_new s1 = true -> returns_new s2 = true -> cont_new k -> cont_new (Kloop1 s1 s2 k)
  | new_loop2: forall s1 s2 k, returns_new s1 = true -> returns_new s2 = true -> cont_new k -> cont_new (Kloop2 s1 s2 k)
  | new_switch: forall k, cont_new k -> cont_new (Kswitch k).

Lemma new_over: forall k, cont_new k -> over K k.
Proof using. induction 1; constructor; auto. Qed.

Lemma new_call_cont: forall k, cont_new k -> call_cont k = K.
Proof using KC. induction 1; auto. apply call_cont_id; auto. Qed.

Lemma new_inside: forall k, cont_new k ->
  match k with
  | Kseq s k => returns_new s = true /\ cont_new k
  | Kloop1 s1 s2 k | Kloop2 s1 s2 k => returns_new s1 = true /\ returns_new s2 = true /\ cont_new k
  | Kswitch k => cont_new k
  | _ => True
  end.
Proof using KC. destruct 1; auto. destruct K; auto; contradiction. Qed.

Definition nowhere (b: block) (x: Z) : Prop := False.

(** A call. *)

Lemma new_after: forall F m le optid tys tl al sg' h fd' vargs v m1 tres cc,
  new_ok F m le -> eval_exprlist ge e le m al tl vargs -> extends tys tl -> type_of_fundef fd' = Tfunction tys tres cc ->
  new_call optid tys al sg' = true ->
  (well_called ge F nothing nowhere fd' sg' vargs m -> (h = true -> plain_args nothing sg' vargs) ->
     respects_pointers F nothing nowhere sg' vargs m v m1) ->
  exists F', new_ok F' m1 (set_opttemp optid v le).
Proof using GLOB FRESH.
  intros * OK EA TL TF NC HF. unfold new_call in NC. rewrite !andb_true_iff in NC. destruct NC as [[[SO AO] MO] RO].
  assert (SO': sig_out sg' = None) by (destruct (sig_out sg'); auto; discriminate). clear SO.
  assert (ARG: forall j b o, nth_error vargs j = Some (Vptr b o) -> Mem.valid_block m b
    /\ (forall ty, nth_error tys j = Some ty -> may_point ty = true /\ (F b -> is_long ty = false))
    /\ (F b -> comes_from sg' j = true -> sig_result sg' = ROwned \/ optid = None)).
  { intros j b o NA. destruct (eval_arg _ _ _ _ _ _ _ EA _ _ NA) as (aj & ty & v1 & N1 & N2 & EX & CV).
    pose proof (cast_ptr _ _ _ _ _ _ CV) as E1.
    destruct (proj1 (new_eval _ _ _ OK) _ _ EX _ _ E1) as [V NF]. split; auto.
    assert (LJ: (j < length al)%nat) by (apply nth_error_Some; congruence).
    destruct (nth_error tys j) as [ty' | ] eqn:NT.
    2: { split; [intros ? X; discriminate | ]. intros _ CF. exfalso.
      rewrite forallb_forall in MO. specialize (MO j). rewrite in_seq, CF in MO.
      apply nth_error_None in NT. apply Nat.ltb_ge in NT. rewrite NT in MO. discriminate MO. lia. }
    assert (ty' = ty) by (apply TL in NT; congruence). subst ty'.
    assert (Q: F b -> is_long ty = false /\ (comes_from sg' j = true -> sig_result sg' = ROwned \/ optid = None)).
    2: { split; [intros ? X; inv X; split; [eapply cast_points; eauto | intros FB; apply (Q FB)] | intros FB; apply (Q FB)]. }
    intros FB. clear N2. rename NT into N2.
    rewrite forallb_forall in AO.
    assert (I: In (j, (ty, aj)) (combine (seq O (length al)) (combine tys al))).
    { apply in_combine with (j := j).
      - rewrite nth_error_seq. replace (Nat.ltb j (length al)) with true; auto. symmetry. apply Nat.ltb_lt.
        apply nth_error_Some. congruence.
      - revert N1 N2. clear. revert j tys. induction al as [ | a al IH]; intros [ | j] [ | t tys] A B; simpl in *;
        try discriminate; [congruence | auto]. }
    apply AO in I. simpl in I. destruct (may_new false aj); [ | exfalso; apply NF; auto]. simpl in I.
    apply andb_true_iff in I. destruct I as [I1 I2]. split; [destruct (is_long ty); auto; discriminate | ].
    intros CF. rewrite CF in I2. simpl in I2. apply orb_true_iff in I2. destruct I2 as [I2 | I2].
    - left. destruct (sig_result sg'); auto; discriminate.
    - right. destruct optid; auto; discriminate. }
  assert (RP: respects_pointers F nothing nowhere sg' vargs m v m1).
  { apply HF; [ | intros _ j b o _ _ []]. constructor; try (intros; contradiction).
    - intros b' b I. destruct (nm_mem _ _ _ OK _ _ I). split; [auto | split; [intros [] | tauto]].
    - intros b FB. split; [apply (nm_new _ _ _ OK _ FB) | intros []].
    - intros id b X. pose proof (GLOB _ _ X) as V. split; [eapply nm_old; eauto | ]. split; [ | intros []].
      intros Y. apply (nm_new _ _ _ OK) in Y. tauto.
    - intros i b o NA. apply (ARG _ _ _ NA).
    - intros n X. congruence.
    - intros n j b o _ _ _ [].
    - intros i b o targs tres' cc' NA TY ty NT. destruct (ARG _ _ _ NA) as (_ & X & _). apply X. congruence.
    - intros b' b x [].
    - intros i b o targs tres' cc' ty NA TY NT LG. split; [ | intros []]. intros FB.
      destruct (ARG _ _ _ NA) as (_ & X & _). destruct (X ty) as [_ Y]; [congruence | ]. rewrite (Y FB) in LG. discriminate. }
  assert (RES: forall b o, v = Vptr b o -> Mem.valid_block m1 b /\
    (F b -> sig_result sg' <> ROwned /\ optid = None)).
  { intros b o E. destruct (rp_result _ _ _ _ _ _ _ _ RP _ _ E) as (V & _ & X). split; auto. intros FB.
    assert (NR: sig_result sg' <> ROwned).
    { intros R. destruct (rp_new _ _ _ _ _ _ _ _ RP _ _ E R SO') as [Y _]. apply Y, (nm_new _ _ _ OK _ FB). }
    split; auto. destruct (X FB) as (_ & j & b1 & o1 & CF & NA & [-> | [[] _]]).
    destruct (ARG _ _ _ NA) as (_ & _ & Y). destruct (Y FB CF); tauto. }
  assert (MEM: forall b' b, ptr_in m1 b' b -> Mem.valid_block m1 b /\ ~ F b).
  { intros b' b I. destruct (rp_memory _ _ _ _ _ _ _ _ RP _ _ I) as (V & _ & X). split; auto. intros FB.
    destruct (X FB) as [[_ Y] | [(n & o & Y & _) _]]; [ | congruence]. apply (nm_mem _ _ _ OK) in Y. tauto. }
  pose proof (rp_valid _ _ _ _ _ _ _ _ RP) as VA.
  destruct (match optid with Some x => nw x | None => false end) eqn:NX.
- destruct optid as [x | ]; [ | discriminate]. rewrite NX in RO. simpl in RO.
  assert (R: sig_result sg' = ROwned) by (destruct (sig_result sg'); auto; discriminate).
  assert (NB: forall b o, v = Vptr b o -> ~ Mem.valid_block m b /\ forall b', ~ ptr_in m1 b' b)
    by (intros; eapply rp_new; eauto).
  exists (fun b => F b \/ exists o, v = Vptr b o). constructor.
  + intros. apply VA. eapply nm_old; eauto.
  + intros b [FB | (o & E)]; [destruct (nm_new _ _ _ OK _ FB); auto | ].
    split; [apply (RES _ _ E) | ]. intros V. apply (NB _ _ E). eapply nm_old; eauto.
  + intros b' b I. destruct (MEM _ _ I). split; auto. intros [? | (o & E)]; auto. apply (NB _ _ E) in I. auto.
  + intros b L. destruct (nm_env _ _ _ OK _ L) as [V NF]. split; auto. intros [? | (o & E)]; auto.
    apply (NB _ _ E). auto.
  + intros y b o L. simpl in L. rewrite PTree.gsspec in L. destruct (peq y x).
    * subst y. rewrite NX. inv L. split; [eapply RES; eauto | eauto].
    * destruct (nm_temps _ _ _ OK _ _ _ L) as [V X]. split; auto. destruct (nw y); auto.
      intros [? | (o1 & E)]; auto. apply (NB _ _ E). auto.
- exists F. constructor; auto.
  + intros. apply VA. eapply nm_old; eauto.
  + intros b FB. destruct (nm_new _ _ _ OK _ FB); auto.
  + intros b L. destruct (nm_env _ _ _ OK _ L); auto.
  + assert (OLD: forall y b o, le!y = Some (Vptr b o) -> Mem.valid_block m1 b /\ (if nw y then F b else ~ F b)).
    { intros y b o L. destruct (nm_temps _ _ _ OK _ _ _ L); auto. }
    intros y b o L. destruct optid as [x | ]; simpl in L; eauto. rewrite PTree.gsspec in L. destruct (peq y x); eauto.
    subst y. rewrite NX. inv L. destruct (RES _ _ eq_refl) as [V X]. split; auto. intros FB.
    destruct (X FB). discriminate.
Qed.

Theorem new_runs: forall n, (n <= N)%nat -> forall F s k le m v m',
  runs ge K n (State f s k e le m) (Returnstate v K m') ->
  returns_new s = true -> cont_new k -> new_ok F m le ->
  forall b o, v = Vptr b o -> ~ Mem.valid_block m0 b /\ forall b', ~ ptr_in m' b' b.
Proof using KC FRESH GLOB CALLEES.
  induction n as [n IH] using (well_founded_induction lt_wf).
  intros LN F s k le m v m' R RN CK OK. inv R.
  match goal with X: loose_step _ _ _ _ |- _ => rename X into ST end.
  match goal with X: runs _ _ _ _ _ |- _ => rename X into R end.
  assert (GO: forall F1 s1 k1 le1 m1, s2 = State f s1 k1 e le1 m1 ->
    returns_new s1 = true -> cont_new k1 -> new_ok F1 m1 le1 ->
    forall b o, v = Vptr b o -> ~ Mem.valid_block m0 b /\ forall b', ~ ptr_in m' b' b).
  { intros until 1. subst s2. eapply IH; eauto; lia. }
  assert (END: forall v1 m1, s2 = Returnstate v1 K m1 -> Mem.free_list m (blocks_of_env ge e) = Some m1 ->
    (forall b o, v1 = Vptr b o -> F b) ->
    forall b o, v = Vptr b o -> ~ Mem.valid_block m0 b /\ forall b', ~ ptr_in m' b' b).
  { intros v1 m1 -> FL RV b o E. apply runs_returned in R. inv R. specialize (RV _ _ eq_refl).
    split; [apply (nm_new _ _ _ OK _ RV) | ]. intros b' I.
    destruct (free_list_effect _ _ _ FL) as (_ & _ & C & _). apply C in I. apply (nm_mem _ _ _ OK) in I. tauto. }
  inv_loose ST; simpl in RN; try discriminate.
- (* assignment *)
  eapply GO with (F1 := F); eauto. apply negb_true_iff in RN.
  match goal with X: assign_loc _ _ _ _ _ _ _ ?m2 |- _ => rename X into AL; rename m2 into m1 end.
  destruct (assign_perm _ _ _ _ _ _ _ _ AL) as [_ NB].
  assert (VA: forall b, Mem.valid_block m1 b <-> Mem.valid_block m b)
    by (intros; unfold Mem.valid_block; rewrite NB; tauto).
  destruct OK as [Q1 Q2 Q3 Q4 Q5]. pose proof (Build_new_ok _ _ _ Q1 Q2 Q3 Q4 Q5) as OK.
  constructor; intros; rewrite ?VA; eauto.
  match goal with X: ptr_in m1 _ _ |- _ => destruct (assign_ptr _ _ _ _ _ _ _ _ AL _ _ X) as [I | [_ BR]]; eauto end.
  unfold brings in BR. destruct (copied _).
  + destruct BR as (b2 & o2 & _ & y & _ & I). apply (Q3 b2). apply ptr_in_at; eauto.
  + destruct BR as (o & ->).
    match goal with X: sem_cast _ _ _ _ = _ |- _ => apply cast_ptr in X; subst end.
    match goal with X: eval_expr _ _ _ _ _ _ |- _ => destruct (proj1 (new_eval _ _ _ OK) _ _ X _ _ eq_refl); auto end.
- (* set *)
  eapply GO with (F1 := F); eauto. destruct OK as [Q1 Q2 Q3 Q4 Q5]. pose proof (Build_new_ok _ _ _ Q1 Q2 Q3 Q4 Q5) as OK.
  constructor; auto. intros x b o X. rewrite PTree.gsspec in X. destruct (peq x id); eauto. inv X.
  match goal with X: eval_expr _ _ _ _ _ _ |- _ => destruct (proj1 (new_eval _ _ _ OK) _ _ X _ _ eq_refl); rename X into EV end.
  split; auto. destruct (nw id); [eapply only_new_ok; eauto | apply negb_true_iff in RN; auto].
- (* call *)
  destruct (callees a) as [l | ] eqn:CE; [ | discriminate].
  match goal with X: classify_fun _ = _ |- _ => rewrite X in RN; rename X into CF end.
  edestruct CALLEES as ([sg' h] & IN & HF); eauto.
  rewrite forallb_forall in RN. specialize (RN _ IN). simpl in RN.
  destruct (runs_split ge K _ _ _ _ R optid f e le k) as (n1 & n2 & v1 & m1 & R1 & R2 & LEN).
  { apply new_over; auto. } { constructor. }
  edestruct new_after with (F := F) (v := v1) (m1 := m1) (h := h) as (F' & OK'); eauto.
  { intros WC PA. eapply HF; [ | | exact R1 | exact WC | exact PA]. lia. exact I. }
  destruct (runs_return _ _ _ _ _ _ _ _ _ _ _ _ R2 (new_over _ CK)) as (n3 & -> & X3).
  eapply IH; [ | | exact X3 | | | exact OK']; auto; try lia.
- apply andb_true_iff in RN. destruct RN. eapply GO with (F1 := F); eauto. constructor; auto.
- apply new_inside in CK; decompose [and] CK. eapply GO with (F1 := F); eauto.
- apply new_inside in CK; decompose [and] CK. eapply GO with (F1 := F); eauto.
- apply new_inside in CK; decompose [and] CK. eapply GO with (F1 := F); eauto.
- apply andb_true_iff in RN. destruct RN. eapply GO with (F1 := F); eauto. destruct b; auto.
- apply andb_true_iff in RN. destruct RN. eapply GO with (F1 := F); eauto. constructor; auto.
- apply new_inside in CK; decompose [and] CK. eapply GO with (F1 := F); eauto. constructor; auto.
- apply new_inside in CK; decompose [and] CK. eapply GO with (F1 := F); eauto.
- apply new_inside in CK; decompose [and] CK. eapply GO with (F1 := F); eauto. simpl. apply andb_true_iff; auto.
- apply new_inside in CK; decompose [and] CK. eapply GO with (F1 := F); eauto.
- eapply END; eauto. rewrite (new_call_cont _ CK). reflexivity. intros; discriminate.
- eapply END; eauto. rewrite (new_call_cont _ CK). reflexivity. intros b o ->.
  match goal with X: sem_cast _ _ _ _ = _ |- _ => apply cast_ptr in X; subst end. eapply only_new_ok; eauto.
- assert (k = K) by (pose proof (new_call_cont _ CK) as X; rewrite call_cont_id in X; auto). subst k.
  eapply END; eauto. intros; discriminate.
- eapply GO with (F1 := F); eauto; [ | constructor; auto].
  apply (select_switch_all (fun s => returns_new s = true)); auto.
  + intros s1 s3 X Y. simpl. rewrite X; auto.
  + revert RN. clear. induction sl; simpl; intros RN; auto. apply andb_true_iff in RN. destruct RN; auto.
- apply new_inside in CK. eapply GO with (F1 := F); eauto.
- apply new_inside in CK. eapply GO with (F1 := F); eauto.
Qed.

End NEWMEM.

(** Which temporaries these are is found from the returned values. *)

Fixpoint copy_of (a: expr) : option ident :=
  match a with Etempvar x _ => Some x | Ecast a _ => copy_of a | _ => None end.

Fixpoint find_new (s: statement) (t: PTree.t unit) : PTree.t unit :=
  let add a t := match copy_of a with Some x => PTree.set x tt t | None => t end in
  match s with
  | Sreturn (Some a) => add a t
  | Sset x a => match t!x with Some _ => add a t | None => t end
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => find_new s1 (find_new s2 t)
  | Sswitch _ sl => find_cases sl t
  | _ => t
  end
with find_cases (sl: labeled_statements) (t: PTree.t unit) : PTree.t unit :=
  match sl with LSnil => t | LScons _ s sl => find_new s (find_cases sl t) end.

Definition new_temps (f: function) : ident -> bool :=
  let t := Nat.iter 3 (find_new (fn_body f)) (PTree.empty unit) in
  fun x => match t!x with Some _ => true | None => false end.

Definition new_result (callees: expr -> option (list entry)) (f: function) : bool :=
  let nw := new_temps f in
  returns_new nw callees (fn_body f) && forallb (fun x => negb (nw (fst x))) (fn_params f).

(** ** The whole program *)

(** The signatures of the functions that [a] may be: the one it names, or all those of
  its type. [None] if one of them has no signature. *)

Definition functions_of (p: program) (ty: type) : list ident :=
  flat_map (fun x => match snd x with
                     | Gfun fd => if type_eq (type_of_fundef fd) ty then fst x :: nil else nil
                     | _ => nil end) (prog_defs p).

Definition table := ident -> option entry.

Fixpoint signatures (tab: table) (l: list ident) : option (list entry) :=
  match l with
  | nil => Some nil
  | id :: l => match tab id, signatures tab l with
               | Some sg, Some r => Some (sg :: r) | _, _ => None end
  end.

Definition callees_in (tab: table) (p: program) (vars: ident -> option cls) (a: expr)
    : option (list entry) :=
  match a with
  | Evar id (Tfunction _ _ _) => match vars id with None => signatures tab (id :: nil) | _ => None end
  | _ => match classify_fun (typeof a) with
         | fun_case_f tys tres cc => signatures tab (functions_of p (Tfunction tys tres cc))
         | _ => None end
  end.

(** *** Finding the classes

  Nothing is proved about this part: [body_ok] checks what it finds. *)

Definition classes := PTree.t cls.

Definition raise_class (id: ident) (c: cls) (t: classes) : classes :=
  PTree.set id (join c (match t!id with Some d => d | None => Clean end)) t.

Definition get_vars (st: classes * classes) (id: ident) : option cls := (fst st)!id.
Definition get_temp (st: classes * classes) (id: ident) : cls :=
  match (snd st)!id with Some c => c | None => Clean end.

Definition not_a_struct (l: list (ident * type)) (x: ident) : bool :=
  forallb (fun y => negb (Pos.eqb x (fst y)) || negb (is_struct (snd y))) l.

Definition known (ce: composite_env) (f: function) (st: classes * classes) : locals :=
  mk_locals (get_vars st) (not_a_struct (fn_vars f))
    (find_part ce (type_of_params (fn_params f)) (get_temp st)) (numbers_only ce 20)
    (fun ty d ty1 => full ce ((d, d + sizeof ce ty1) :: nil) ty).

Section INFER.

Variable sg: fsig.
Variable helper: bool.
Variable ce: composite_env.
Variable f: function.
Variable callees: (ident -> option cls) -> expr -> option (list entry).
Variable own: ident -> bool.   (**r these only get what the function has stored in the variable for its result *)

(** The variable that [q] is, or is a part of. *)

Fixpoint var_part (q: expr) : option ident :=
  match q with Evar x _ => Some x | Efield q _ _ => var_part q | _ => None end.

Definition infer_call (optid: option ident) (al: list expr) (st: classes * classes) (x: entry) :=
  let sg' := fst x in
  let c := from_source sg (known ce f st) (get_temp st) sg' al in
  match sig_out sg' with
  | None => match optid with
            | Some id => (fst st, raise_class id (result_of sg (known ce f st) (get_temp st) sg' al) (snd st))
            | None => st end
  | Some n => match nth_error al n with
              | Some (Eaddrof q _) => match var_part q with Some x => (raise_class x c (fst st), snd st) | None => st end
              | _ => st end
  end.

Fixpoint infer (s: statement) (st: classes * classes) : classes * classes :=
  match s with
  | Sset id a =>
      let c := class sg (known ce f st) (get_temp st) false a in
      (fst st, raise_class id (if own id && cle c Any then Clean else c) (snd st))
  | Sassign a1 a2 =>
      match class sg (known ce f st) (get_temp st) true a1 with
      | Local x => (raise_class x (flat (stored sg (type_of_params (fn_params f)) (known ce f st) (get_temp st) (typeof a1) a2)) (fst st), snd st)
      | _ => st
      end
  | Scall optid a al =>
      match callees (get_vars st) a with
      | Some l => fold_left (infer_call optid al) l st | None => st end
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => infer s2 (infer s1 st)
  | Sswitch _ sl => infer_cases sl st
  | _ => st
  end
with infer_cases (sl: labeled_statements) (st: classes * classes) : classes * classes :=
  match sl with LSnil => st | LScons _ s sl => infer_cases sl (infer s st) end.

Fixpoint infer_params (j: nat) (l: list (ident * type)) (t: classes) : classes :=
  match l with
  | nil => t
  | (id, ty) :: l =>
      let c := if negb (may_point ty) || is_long ty then Clean else if is_source sg j && (plain sg helper j || match sig_out sg, source (sig_result sg) with Some _, Some _ => true | _, _ => false end)
               then Source else if plain sg helper j
               then (if is_drop sg j then Drop else if is_lent sg j then Lent else Any) else At j in
      infer_params (S j) l (PTree.set id c t)
  end.

Definition infer_all : classes * classes :=
  let st0 := (fold_left (fun t x => PTree.set (fst x) Clean t) (fn_vars f) (PTree.empty cls),
              infer_params O (fn_params f) (PTree.empty cls)) in
  Nat.iter 5 (infer (fn_body f)) st0.

End INFER.

(** *** The check of a function, and of a table of signatures *)

Definition out_param (sg: fsig) (f: function) : option ident :=
  match sig_out sg with
  | Some n => option_map fst (nth_error (fn_params f) n)
  | None => None
  end.

Definition plain_primitive (p: program) (vars: ident -> option cls) (a: expr) : bool :=
  match a with
  | Evar id (Tfunction _ _ _) =>
      match vars id, (prog_defmap p)!id with
      | None, Some (Gfun (External (EF_malloc | EF_free) _ _ _)) => true
      | _, _ => false end
  | _ => false end.

Definition fully_written (sg: fsig) (vars: locals) (temps: ident -> cls) (callees: expr -> option (list entry))
    (p: program) (f: function) : bool :=
  let ps := type_of_params (fn_params f) in
  let ce := prog_comp_env p in
  writes_all sg ps vars temps callees ce (out_param sg f) (plain_primitive p vars) (fn_body f)
  || writes_all sg ps vars temps callees ce None (plain_primitive p vars) (fn_body f).

(** Variables that something other than a new pointer is read into. *)

Fixpoint read_into (c: expr -> cls) (s: statement) : list ident :=
  match s with
  | Sset id a => if cle (c a) Clean then nil else if cle (c a) Any then id :: nil else nil
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => read_into c s1 ++ read_into c s2
  | Sswitch _ sl => read_into_cases c sl
  | _ => nil end
with read_into_cases (c: expr -> cls) (sl: labeled_statements) : list ident :=
  match sl with LSnil => nil | LScons _ s sl => read_into c s ++ read_into_cases c sl end.

(** The classes. In a function that [fills_new] accepts, a variable only counts as [own] if [writes] finds that all it gets was stored before. *)

Definition infer_function (sg: fsig) (helper: bool) (p: program) (f: function)
    (callees: (ident -> option cls) -> expr -> option (list entry)) : classes * classes :=
  let ce := prog_comp_env p in
  let st0 := infer_all sg helper ce f callees (fun _ => false) in
  if fills_new sg then
    let ids := nodup peq (read_into (class sg (known ce f st0) (get_temp st0) false) (fn_body f)) in
    snd (fold_left (fun x id =>
        let own := id :: fst x in
        let st := infer_all sg helper ce f callees (fun y => existsb (Pos.eqb y) own) in
        let vars := known ce f st in
        if fully_written sg vars (get_temp st) (callees (get_vars st)) p f then (own, st) else x) ids (nil, st0))
  else st0.

Definition function_ok (tab: table) (p: program) (x: entry) (f: function) : bool :=
  let (sg, helper) := x in
  let st := infer_function sg helper p f (callees_in tab p) in
  let vars := known (prog_comp_env p) f st in
  let temps := get_temp st in
  body_ok sg (type_of_params (fn_params f)) vars temps (callees_in tab p vars) (fn_body f)
  && params_checked sg helper temps O (fn_params f)
  && fully_written sg vars temps (callees_in tab p vars) p f
  && match sig_result sg, sig_out sg with ROwned, None => new_result (callees_in tab p vars) f | _, _ => true end
  && forallb (fun x => match vars (fst x) with Some _ => true | None => false end) (fn_vars f)
  && forallb (fun x => existsb (fun y => Pos.eqb (fst x) (fst y)) (fn_vars f)) (PTree.elements (fst st)).

(** Functions of the table that remain assumptions: those without a body, except [malloc]
  and [free]. *)

Definition definition_ok (tab: table) (p: program) (x: ident * globdef fundef type) : bool :=
  match snd x, tab (fst x) with
  | Gfun fd, Some (sg, h) =>
      match fd with
      | Internal f => function_ok tab p (sg, h) f
      | External EF_malloc _ _ _ => proj_sumbool (fsig_eq sg malloc_sig)
      | External EF_free _ _ _ => proj_sumbool (fsig_eq sg free_sig)
      | External _ _ _ _ => true
      end
  | _, _ => true
  end.

(** Functions in [assumed] are not checked. *)

Definition ok_except (assumed: ident -> bool) (tab: table) (p: program) : bool :=
  forallb (fun x => assumed (fst x) || definition_ok tab p x) (prog_defs p).

Definition bodies_ok : table -> program -> bool := ok_except (fun _ => false).

Definition is_library (fd: fundef) : bool :=
  match fd with
  | Internal _ | External EF_malloc _ _ _ | External EF_free _ _ _ => false
  | _ => true
  end.

Definition unknown (tab: table) (p: program) : list ident :=
  flat_map (fun x => match snd x, tab (fst x) with
                     | Gfun fd, Some _ => if is_library fd then fst x :: nil else nil
                     | _, _ => nil end) (prog_defs p).

(** What is still assumed. *)

Definition honest_except (assumed: ident -> bool) (tab: table) (p: program) : Prop :=
  forall id fd x, In (id, Gfun fd) (prog_defs p) -> tab id = Some x ->
    assumed id || is_library fd = true -> honest_function (globalenv p) fd (fst x).

Definition library_honest : table -> program -> Prop := honest_except (fun _ => false).

(** *** Its proof *)

Lemma signatures_in: forall tab l r id, signatures tab l = Some r -> In id l ->
  exists sg, tab id = Some sg /\ In sg r.
Proof.
  induction l as [ | i l]; simpl; intros r id S I; [contradiction | ].
  destruct (tab i) as [sg | ] eqn:T; [ | discriminate].
  destruct (signatures tab l) as [r' | ]; [ | discriminate]. inv S.
  destruct I as [-> | I]; [exists sg; simpl; auto | ].
  destruct (IHl _ _ eq_refl I) as (sg' & A & B). exists sg'; simpl; auto.
Qed.

Lemma callees_found: forall tab p vars e, (forall x, e!x = None <-> vars x = None) ->
  forall a l le m vf fd tys tres cc,
  callees_in tab p vars a = Some l -> eval_expr (globalenv p) e le m a vf ->
  Genv.find_funct (globalenv p) vf = Some fd ->
  classify_fun (typeof a) = fun_case_f tys tres cc -> type_of_fundef fd = Tfunction tys tres cc ->
  exists id sg, In (id, Gfun fd) (prog_defs p) /\ tab id = Some sg /\ In sg l.
Proof.
  intros * V * C EV FF CF TF.
  assert (BYTYPE: signatures tab (functions_of p (Tfunction tys tres cc)) = Some l ->
    exists id sg, In (id, Gfun fd) (prog_defs p) /\ tab id = Some sg /\ In sg l).
  { intros S. destruct vf; try discriminate. simpl in FF.
    destruct (Ptrofs.eq_dec i Ptrofs.zero); [ | discriminate].
    destruct (Genv.find_funct_ptr_inversion p _ FF) as (id & I).
    destruct (signatures_in _ _ _ id S) as (sg & A & B); [ | eauto].
    apply in_flat_map. exists (id, Gfun fd). split; auto. simpl. rewrite TF.
    destruct (type_eq _ _); [left; auto | congruence]. }
  unfold callees_in in C.
  destruct a; try (rewrite CF in C; apply BYTYPE; exact C).
  destruct t; try (rewrite CF in C; apply BYTYPE; exact C).
  clear BYTYPE CF.
  destruct (vars i) eqn:VX; [discriminate | ].
  destruct (signatures_in _ _ _ i C) as (sg & A & B); [simpl; auto | ].
  exists i, sg. split; auto. apply V in VX.
  inv EV. match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end; [congruence | ].
  match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end; try discriminate.
  simpl in FF. rewrite dec_eq_true in FF. apply (in_prog_defmap (program_of_program p)).
  apply Genv.find_def_symbol. exists loc; split; auto. apply Genv.find_funct_ptr_iff; auto.
Qed.

Lemma alloc_names: forall ge e m vars e' m', alloc_variables ge e m vars e' m' ->
  forall x, e'!x = None <-> (e!x = None /\ ~ In x (var_names vars)).
Proof.
  induction 1; simpl; intros x; [tauto | ]. rewrite IHalloc_variables, PTree.gsspec.
  destruct (peq x id); [subst | ]; split; try tauto; intros (A & B); try discriminate;
  try tauto; try (exfalso; apply B; auto; fail).
  split; auto. intros [C | C]; auto.
Qed.

Lemma alloc_types: forall ge e m vars e' m', alloc_variables ge e m vars e' m' ->
  forall x b ty, e'!x = Some (b, ty) -> e!x = Some (b, ty) \/ In (x, ty) vars.
Proof.
  induction 1; simpl; intros x b ty0 X; auto. destruct (IHalloc_variables _ _ _ X) as [Y | Y]; auto.
  rewrite PTree.gsspec in Y. destruct (peq x id); auto. inv Y. auto.
Qed.

(** What the check knows of the parts of variables is right. *)

Lemma known_right: forall ge f st fd, type_of_fundef fd = type_of_function f ->
  part_right ge (known ge f st) (get_temp st) fd.
Proof.
  intros ge f st fd BODY. split. { intros ty x. apply numbers_only_ok. }
  split.
  { intros ty d ty1 x F R. destruct (full_covers _ _ _ _ F R) as [C | [_ C]]; [left | right; exact C].
    simpl in C. unfold covers in C. simpl in C. rewrite orb_false_r, andb_true_iff, Z.leb_le, Z.ltb_lt in C. exact C. }
  intros a r d ex PA. unfold known, part, find_part in PA.
  destruct (path ge a) as [[[r0 d0] ex0] | ]; [ | discriminate].
  destruct (root_known _ _ r0) eqn:RK; inv PA. split; auto. unfold root_known in RK.
  apply andb_true_iff in RK. destruct RK as [ST RK]. split; auto.
  destruct r; try discriminate; eauto. destruct r; try discriminate.
  destruct (get_temp st i) eqn:TA; try discriminate.
  destruct (nth_error _ j) as [[ | | | | ty' att | | | | ] | ] eqn:NT; try discriminate.
  apply proj_sumbool_true in RK. subst ty'. right. unfold type_of_function in BODY. eauto 12.
Qed.

Lemma alloc_facts: forall ge T P Nu fd sg vargs m0 vars e m1,
  well_called ge T P Nu fd sg vargs m0 ->
  alloc_variables ge empty_env m0 vars e m1 -> list_norepet (var_names vars) ->
  (forall b, own_var e b -> ~ Mem.valid_block m0 b)
  /\ (forall x y b tx ty, e!x = Some (b, tx) -> e!y = Some (b, ty) -> x = y)
  /\ (forall b, Mem.valid_block m0 b -> Mem.valid_block m1 b)
  /\ (forall b x q, Mem.valid_block m0 b -> Mem.perm m1 b x Max q -> Mem.perm m0 b x Max q)
  /\ (forall b' b, ptr_in m1 b' b -> ptr_in m0 b' b)
  /\ (forall x b ty, e!x = Some (b, ty) -> Mem.valid_block m1 b
      /\ (forall o, Mem.perm m1 b o Max Nonempty -> 0 <= o < sizeof ge ty)
      /\ forall b1, ~ ptr_in m1 b b1).
Proof.
  intros * WC AL ND.
  destruct (alloc_entered ge (fun _ => None) (mk_homes (fun _ => None) (fun _ _ => False)) m0 O (fun _ => true)
              _ _ _ _ _ AL ND) with (H := mk_homes (fun _ => None) (fun _ _ => False)) as (H' & EN).
  { intros. apply PTree.gempty. }
  { constructor.
    - intros b' b I. destruct (co_memory _ _ _ _ _ _ _ _ WC _ _ I) as (V & _). split; auto.
      split. intros (d & i & X); discriminate. intros X. exfalso. apply X; auto.
    - intros b X. exfalso. apply X; auto.
    - intros id b ty X. unfold empty_env in X. rewrite PTree.gempty in X. discriminate.
    - intros b X. contradiction.
    - apply unchanged_refl.
    - auto.
    - intros b' b x [].
    - intros b x [].
    - intros id b ty x X. unfold empty_env in X. rewrite PTree.gempty in X. discriminate. }
  destruct EN as [E1 E2 E3 E4 U E6 _ _ _]. destruct U as [U1 U2 _].
  assert (FR: forall b, own_var e b -> ~ Mem.valid_block m0 b).
  { intros b (x & ty & X) V. destruct (U1 _ V) as (_ & _ & Y). destruct (E3 _ _ _ X) as (Z & _).
    simpl in Y. congruence. }
  repeat split; auto.
- intros x y b tx ty X Y. destruct (E3 _ _ _ X) as (X1 & _). destruct (E3 _ _ _ Y) as (Y1 & _).
  congruence.
- intros b V. apply U1; auto.
- destruct (E3 _ _ _ H) as (X1 & _). eapply E4. congruence.
- destruct (E3 _ _ _ H) as (_ & X2 & _). eapply X2; eauto.
- destruct (E3 _ _ _ H) as (_ & X2 & _). eapply X2; eauto.
- intros b1. eapply E3; eauto.
Qed.

Lemma param_type: forall l i x t, nth_error l i = Some (x, t) -> nth_error (type_of_params l) i = Some t.
Proof. induction l as [ | [y s] l]; intros [ | i] x t N; simpl in *; try discriminate; eauto. inv N; auto. Qed.

Section TABLE.

Variables (tab: table) (p: program).
Let ge := globalenv p.

Lemma params_fit: forall T P Nu fd sg helper vargs m0 temps e m,
  well_called ge T P Nu fd sg vargs m0 -> (helper = true -> plain_args P sg vargs) ->
  (forall b, own_var e b -> ~ Mem.valid_block m0 b) ->
  (forall b, Mem.valid_block m0 b -> Mem.valid_block m b) ->
  forall params j rest le0 le,
  (forall i x t b o, nth_error params i = Some (x, t) -> nth_error vargs (j + i) = Some (Vptr b o) ->
     may_point t = true) ->
  (forall i x t b o, is_long t = true -> nth_error params i = Some (x, t) ->
     nth_error vargs (j + i) = Some (Vptr b o) -> ~ T b /\ ~ P b) ->
  params_checked sg helper temps j params = true ->
  bind_parameter_temps params rest le0 = Some le ->
  (forall i, nth_error rest i = nth_error vargs (j + i)) ->
  temps_ok T P sg vargs m0 temps e m le0 -> temps_ok T P sg vargs m0 temps e m le.
Proof.
  intros * WC PA FR VA. induction params as [ | [id ty] params]; simpl; intros j rest le0 le SM NU PC BP N TO.
- destruct rest; inv BP. auto.
- destruct rest as [ | v rest]; [discriminate | ]. apply andb_true_iff in PC. destruct PC as [P1 P2].
  eapply IHparams; eauto.
  { intros i x t b o X Y. apply (SM (S i) x t b o); auto. rewrite <- Y. f_equal. lia. }
  { intros i x t b o LG X Y. apply (NU (S i) x t b o); auto. rewrite <- Y. f_equal. lia. }
  { intros i. replace (S j + i)%nat with (j + S i)%nat by lia. rewrite <- N. reflexivity. }
  intros i b o X. rewrite PTree.gsspec in X. destruct (peq i id); [ | apply TO; auto].
  inv X. assert (A: nth_error vargs j = Some (Vptr b o)).
  { rewrite <- (Nat.add_0_r j). rewrite <- N. reflexivity. }
  split. { apply VA. eapply co_args; eauto. }
  assert (NL: ~ own_var e b) by (intros L; eapply FR; eauto; eapply co_args; eauto).
  assert (SM': may_point ty = true).
  { apply (SM O id ty b o); auto. rewrite Nat.add_0_r. auto. }
  assert (PL: plain sg helper j = true -> ~ P b).
  { intros X. unfold plain in X. apply andb_true_iff in X. destruct X as [X1 X2].
    eapply PA; eauto. destruct (is_out sg j); auto; discriminate. }
  unfold param_ok in P1. rewrite SM' in P1. cbn [negb orb] in P1. rewrite !orb_true_iff in P1. destruct P1 as [[[[[P1 | P1] | P1] | P1] | P1] | P1].
  + apply andb_true_iff in P1. destruct P1 as [LG P1].
    destruct (NU _ _ _ _ _ ltac:(exact LG) (eq_refl : nth_error ((id, ty) :: params) O = _) ltac:(rewrite Nat.add_0_r; exact A)) as [Q1 Q2].
    eapply cle_fits; [exact P1 | ]. simpl. auto.
  + eapply cle_fits; [exact P1 | exact A].
  + rewrite !andb_true_iff in P1. destruct P1 as [[S1 S2] S3].
    eapply cle_fits; eauto. simpl. split.
    { apply orb_true_iff in S2. destruct S2 as [S2 | S2]; [eapply PL; eauto | ].
      destruct (sig_out sg) as [n | ] eqn:SO; [ | discriminate].
      destruct (source (sig_result sg)) as [j' | ] eqn:SR; [ | discriminate].
unfold is_source, comes_from in S1. rewrite SR in S1.
      apply Nat.eqb_eq in S1. subst j'. eapply co_source; eauto. }
    split; auto. intros _. exists j, b, o. auto.
  + rewrite !andb_true_iff in P1. destruct P1 as [[S1 S2] S3]. apply is_drop_true in S1.
    eapply cle_fits; eauto. simpl. split; [eapply PL; eauto | ].
    split; auto. intros _. exists j, b, o. tauto.
  + rewrite !andb_true_iff in P1. destruct P1 as [[S1 S2] S3]. apply is_lent_true in S1.
    destruct S1 as [(md & S1 & S4) _].
    eapply cle_fits; eauto. simpl. split; [eapply PL; eauto | ].
    split; auto. intros _. exists j, md, b, o. auto.
  + apply andb_true_iff in P1. destruct P1 as [S1 S2].
    eapply cle_fits; eauto. simpl. auto.
Qed.

Lemma bind_other: forall params vargs le0 le x,
  bind_parameter_temps params vargs le0 = Some le -> ~ In x (var_names params) -> le!x = le0!x.
Proof.
  induction params as [ | [y ty] l IH]; intros [ | v vl] le0 le x B NI; simpl in B; try discriminate; [congruence | ].
  rewrite (IH _ _ _ _ B). apply PTree.gso. intros ->. apply NI. left; auto. intros I. apply NI. right; auto.
Qed.

Lemma bind_param: forall params vargs le0 le n x ty,
  bind_parameter_temps params vargs le0 = Some le -> list_norepet (var_names params) ->
  nth_error params n = Some (x, ty) -> le!x = nth_error vargs n.
Proof.
  induction params as [ | [y s] l IH]; intros [ | v vl] le0 le n x ty B NR N; simpl in B;
  try (destruct n; discriminate); try discriminate.
  inv NR. destruct n; simpl in N |- *; [ | eapply IH; eauto].
  inv N. rewrite (bind_other _ _ _ _ _ B); auto. apply PTree.gss.
Qed.

(** What holds at the start. *)

Lemma plain_primitive_right: forall vars e, (forall x, e!x = None <-> vars x = None) ->
  forall a le m vf fd', plain_primitive p vars a = true -> eval_expr ge e le m a vf -> Genv.find_funct ge vf = Some fd' ->
  exists ef targs tres cc, fd' = External ef targs tres cc /\ (ef = EF_malloc \/ ef = EF_free).
Proof.
  intros vars e V a le1 m2 vf fd' PP EV FF. unfold plain_primitive in PP. destruct a; try discriminate PP. destruct t; try discriminate PP.
  destruct (vars i) eqn:VX; [discriminate | ]. apply V in VX.
  destruct ((prog_defmap p)!i) as [[[f0 | ef ta tr cc] | ] | ] eqn:DM; try discriminate PP.
  assert (fd' = External ef ta tr cc) as ->.
  { inv EV. match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end; [congruence | ].
    match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end; try discriminate.
    simpl in FF. rewrite dec_eq_true in FF.
    assert (DN: (prog_defmap p)!i = Some (Gfun fd')).
    { apply Genv.find_def_symbol. exists loc; split; auto. apply Genv.find_funct_ptr_iff; auto. }
    congruence. }
  exists ef, ta, tr, cc. split; auto. destruct ef; try discriminate PP; auto.
Qed.

Lemma param_first: forall vp sg f vargs le0 le, vp = None \/ vp = out_param sg f -> list_norepet (var_names (fn_params f)) ->
  bind_parameter_temps (fn_params f) vargs le0 = Some le -> param_kept sg vargs vp le.
Proof.
  intros vp sg f vargs le0 le VP NR BP x E b o (n0 & SO & N0). destruct VP as [-> | ->]; [discriminate | ].
  unfold out_param in E. rewrite SO in E. destruct (nth_error _ n0) as [[y ty] | ] eqn:NP; inv E.
  match goal with X: bind_parameter_temps _ _ _ = _ |- _ => rewrite (bind_param _ _ _ _ _ _ _ X ltac:(auto) NP); auto end.
Qed.

Lemma written_first: forall T P Nu fd sg vargs m m1 f vars temps callees vp same k le,
  well_called ge T P Nu fd sg vargs m -> (forall b' b, ptr_in m1 b' b -> ptr_in m b' b) -> is_call_cont k ->
  writes_all sg (type_of_params (fn_params f)) vars temps callees ge vp same (fn_body f) = true ->
  written_so_far ge T P sg vargs m vars temps callees f vp same (fn_body f) k m1 le.
Proof.
  intros * WC PT KC W.
  unfold writes_all in W. set (w := match sig_out sg with Some _ => if renews sg || moving sg then All else Part nil None | None => All end) in *.
  destruct (writes _ _ _ _ _ _ _ _ _ _ w) as [[ | l c] | ] eqn:WR; try discriminate.
  exists false, (Part nil None), w, All, All. split.
  { unfold w. destruct (sig_out sg) as [n0 | ] eqn:SO; [destruct (renews sg || moving sg) eqn:RN; [ | apply written_nothing] | ].
    { intros b' b TG I TB. destruct (co_memory _ _ _ _ _ _ _ _ WC _ _ (PT _ _ I)) as (_ & _ & PB). specialize (PB TB).
      destruct TG as (n2 & o & Y3 & Y4). exists n2, b', o. split; [ | auto].
      unfold comes_from. apply orb_true_iff in RN. destruct RN as [RN | RN];
      [destruct (renews_out _ RN) as (n1 & Y1 & RO & Y2) | destruct (moving_out _ RN) as (n1 & Y1 & RO & Y2)];
      assert (n1 = n2) by congruence; subst n1; rewrite RO, Y2; exact RN. }
    intros b' b (n0 & o & X & _). congruence. }
  split; [right; auto | ]. split; auto. split; auto. split; [left; auto | ]. split; [ | discriminate].
  destruct k; try contradiction; simpl; auto.
Qed.

Lemma body_honest: forall N x f,
  (forall id fd x, In (id, Gfun fd) (prog_defs p) -> tab id = Some x -> honest_for ge N fd x) ->
  function_ok tab p x f = true -> honest_for ge (S N) (Internal f) x.
Proof.
  intros N [sg helper] f IH OK T P Nu k vargs m v m' j LJ KC R WC PA. simpl in WC, PA |- *.
  unfold function_ok in OK. set (st := infer_function sg helper p f (callees_in tab p)) in *.
  set (vars := known (prog_comp_env p) f st) in *. set (temps := get_temp st) in *.
  rewrite !andb_true_iff in OK. destruct OK as [[[[[O1 O2] O3] O4] O5] O6].
  inv R. match goal with X: loose_step _ _ _ _ |- _ => inv_loose X end.
  match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end.
  match goal with X: alloc_variables _ _ _ _ _ _ |- _ => rename X into AL end.
  destruct (alloc_facts _ _ _ _ _ _ _ _ _ _ _ WC AL) as (FR & AP & VA & PE & PT & VS); auto.
  assert (V: forall x, e!x = None <-> vars x = None).
  { intros x. rewrite (alloc_names _ _ _ _ _ _ AL). unfold empty_env. rewrite PTree.gempty.
    rewrite forallb_forall in O5, O6. split.
    - intros [_ NI]. destruct (vars x) as [c | ] eqn:VX; auto. exfalso. apply NI.
      unfold vars, known, get_vars in VX. simpl in VX. apply PTree.elements_correct in VX. apply O6 in VX.
      apply existsb_exists in VX. destruct VX as ([y ty] & IN & EQ). simpl in EQ.
      apply Pos.eqb_eq in EQ. subst y. apply (in_map fst) in IN. exact IN.
    - intros VX. split; auto. intros IN. unfold var_names in IN. apply in_map_iff in IN.
      destruct IN as ([y ty] & EQ & IN). simpl in EQ. subst y. apply O5 in IN. simpl in IN.
      change (vars x) with (get_vars st x) in VX. rewrite VX in IN. discriminate. }
  assert (W: exists vp, writes_all sg (type_of_params (fn_params f)) vars temps (callees_in tab p vars) ge vp (plain_primitive p vars) (fn_body f) = true
               /\ (vp = None \/ vp = out_param sg f)).
  { unfold fully_written in O3. apply orb_true_iff in O3. destruct O3 as [O3 | O3]; eauto. }
  destruct W as (vp & W & VP).
  assert (CL: forall a l le1 m2 vf fd' tys tres cc,
    callees_in tab p vars a = Some l -> eval_expr ge e le1 m2 a vf -> Genv.find_funct ge vf = Some fd' ->
    classify_fun (typeof a) = fun_case_f tys tres cc -> type_of_fundef fd' = Tfunction tys tres cc ->
    exists x, In x l /\ honest_for ge N fd' x).
  { intros a l le1 m2 vf fd' tys tres cc C EV FF CF TF.
    destruct (callees_found _ _ _ _ V _ _ _ _ _ _ _ _ _ C EV FF CF TF) as (id & sg' & A & B & D).
    exists sg'; split; auto. eapply IH; eauto. }
  eapply (body_runs ge T P Nu sg vargs m vars temps (callees_in tab p vars) (Internal f) f e k N)
    with (n := n) (vp := vp) (still := plain_primitive p vars); eauto.
- apply known_right. reflexivity.
- intros x b ty NS X. simpl in NS. unfold not_a_struct in NS. rewrite forallb_forall in NS.
  destruct (alloc_types _ _ _ _ _ _ AL _ _ _ X) as [Y | Y]; [unfold empty_env in Y; rewrite PTree.gempty in Y; discriminate | ].
  apply NS in Y. simpl in Y. rewrite Pos.eqb_refl in Y. simpl in Y. apply negb_true_iff in Y. exact Y.
- eapply plain_primitive_right; eauto.
- lia.
- constructor.
- constructor; auto.
  + intros b' b I. destruct (co_memory _ _ _ _ _ _ _ _ WC _ _ (PT _ _ I)) as (X & Y & _).
    split; auto. split; auto. intros L. eapply FR; eauto.
  + intros x b ty c EX VX. destruct (VS _ _ _ EX) as (Y1 & Y2 & Y3). split; auto. split; auto.
    intros b1 I. exfalso. eapply Y3; eauto.
  + intros. eapply alloc_keeps; eauto.
  + intros b' b x [N0 | (y & ty & EY & _)] I.
    * eapply (co_numbers _ _ _ _ _ _ _ _ WC); [exact N0 | ]. eapply alloc_variables_at; eauto.
    * exfalso. destruct (VS _ _ _ EY) as (_ & _ & Y3). eapply Y3. apply ptr_in_at; eauto.
- eapply params_fit; eauto.
  { intros i x t b o X Y. eapply (co_types _ _ _ _ _ _ _ _ WC); [exact Y | reflexivity | ].
    apply (param_type _ _ _ _ X). }
  { intros i x t b o LG X Y. eapply (co_number _ _ _ _ _ _ _ _ WC); eauto. reflexivity.
    apply (param_type _ _ _ _ X). }
  intros id b o X. apply undef_temps in X. discriminate.
- eapply param_first; eauto.
- eapply written_first; eauto.
- intros SO RO. rewrite RO, SO in O4. unfold new_result in O4. apply andb_true_iff in O4. destruct O4 as [O4 O7].
  eapply new_runs with (n := n) (N := N) (F := nothing); eauto; try lia.
  + intros id b X. apply (co_globals _ _ _ _ _ _ _ _ WC _ _ X).
  + constructor.
  + constructor; auto.
    * intros b [].
    * intros b' b I. destruct (co_memory _ _ _ _ _ _ _ _ WC _ _ (PT _ _ I)) as (X & _). split; [apply VA; exact X | intros []].
    * intros b (x & ty & EX). split; [apply (VS _ _ _ EX) | intros []].
    * match goal with X: bind_parameter_temps _ _ _ = _ |- _ => rename X into BP end.
      intros x b o L. destruct (in_dec peq x (var_names (fn_params f))) as [I | NI].
      { apply in_map_iff in I. destruct I as ([y ty] & E & I). simpl in E. subst y.
        rewrite forallb_forall in O7. pose proof (O7 _ I) as NN. simpl in NN. apply negb_true_iff in NN. rewrite NN.
        apply In_nth_error in I. destruct I as (i & I). rewrite (bind_param _ _ _ _ _ _ _ BP ltac:(auto) I) in L.
        split; [ | intros []]. apply VA. eapply co_args; eauto. }
      { rewrite (bind_other _ _ _ _ _ BP NI) in L. apply undef_temps in L. discriminate. }
Qed.

Variable assumed: ident -> bool.
Hypothesis OK: ok_except assumed tab p = true.
Hypothesis LIB: honest_except assumed tab p.

Lemma all_honest: forall N id fd x,
  In (id, Gfun fd) (prog_defs p) -> tab id = Some x -> honest_for ge N fd x.
Proof.
  induction N as [ | N IH]; intros id fd [sg h] IN TB.
- intros T P Nu k vargs m v m' j LJ KC R. replace j with O in R by lia. inv R.
- pose proof OK as OK'. unfold ok_except in OK'. rewrite forallb_forall in OK'.
  specialize (OK' _ IN). simpl in OK'.
  assert (H: honest_function ge fd sg -> honest_for ge (S N) fd (sg, h)).
  { intros HF T P Nu k vargs m v m' j LJ KC R WC _. simpl in *. eapply HF; eauto. eapply runs_run_to; eauto. }
  destruct (assumed id || is_library fd) eqn:AS; [apply H; apply (LIB _ _ _ IN TB AS) | ].
  apply orb_false_iff in AS. destruct AS as [AS LB]. rewrite AS in OK'. simpl in OK'.
  unfold definition_ok in OK'. simpl in OK'. rewrite TB in OK'.
  destruct fd as [f | ef targs tres cc]; [apply body_honest; auto | ].
  destruct ef; try discriminate LB; apply proj_sumbool_true in OK'; subst sg; apply H;
  [apply malloc_honest | apply free_honest].
Qed.

Theorem table_honest: forall id sg b fd,
  tab id = Some (sg, false) -> Genv.find_symbol ge id = Some b ->
  Genv.find_funct_ptr ge b = Some fd -> honest_function ge fd sg.
Proof.
  intros id sg b fd TB FS FP T P Nu k vargs m v m' KC R WC. apply run_to_runs in R.
  destruct R as (n & R). eapply (all_honest n id fd (sg, false)); eauto; [ | discriminate].
  apply (in_prog_defmap (program_of_program p)). apply Genv.find_def_symbol.
  exists b; split; auto. apply Genv.find_funct_ptr_iff; auto.
Qed.

End TABLE.

(** The primitives that the first checker trusts, and helpers. *)

Definition with_helpers (sp: spec) (helpers: PTree.t entry) : table := fun id =>
  match sp!id with Some sg => Some (sg, false) | None => helpers!id end.

Theorem bodies_honest: forall sp helpers p,
  bodies_ok (with_helpers sp helpers) p = true -> library_honest (with_helpers sp helpers) p ->
  honest sp p.
Proof.
  intros sp helpers p OK LIB id sg b fd SP FS FP. eapply table_honest with (assumed := fun _ => false); eauto.
  unfold with_helpers. rewrite SP. reflexivity.
Qed.
