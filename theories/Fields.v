(** * Conditions that read memory

  [Outcomes] knows when two conditions agree, but only if they are about variables. This is for conditions that read a field, or anything else in memory:

<<
    if (s->ready) p = malloc(n);
    ...
    if (s->ready) free(p);
>>

  [saved readers p] is [p] with new variables. The first condition above becomes

<<
    if (h) u = s->ready; else { t = s->ready; h = 1; }
    if (t) p = malloc(n);
>>

  and so does the second one. While [h] is [1], [t] is what [s->ready] is. Everything that could change this field sets [h] to [0] first. Nothing uses [u]: the field is only read again because the program does so too, and this can be wrong.
  What it means for [h] to be known is left to [Outcomes], which follows [h] as it follows any other variable.

  Of a field that is a pointer, as in [if (s->name)] or [if (s->name != NULL)], only one thing is saved: whether it is [NULL]. So [t] is a number here, too, and there are no copies of the
  pointer. The first condition becomes

<<
    if (h) u = (s->name == NULL); else { if (s->name == NULL) t = 1; else t = 0; h = 1; }
    if (!t) p = malloc(n);
>>

  An element of an array works in the same way, as in [if (a[i])]. If the variable [i] or [a] is set, then [h] is set to [0], too.

  A comparison of two pointers, as in [if (p == q)], is saved like a number. What it says depends on the memory, even if [p] and [q] are variables: it can change when a block is
  released. So [h] is set to [0] before each call that could do this: see [releases] and [frail].

  What could change the field? Each assignment to memory, except these:

  - to another field of the same structure, or to another global variable. An assignment to [a[j]] can change [a[i]];
  - to memory that the function has got from [malloc] after [t] was set. For this there are two more variables: [w] is [1] as long as
    the function has called no [malloc], and [z] is what [w] was when [t] was set.

  Also each call, except of [malloc], of [free], of the functions without a body that [readers] lists, and of functions that only write to their own variables,
  and to memory that they have got from [malloc] themselves. That the [readers] change nothing is an assumption: see [only_reads]. After [free], the field can be gone, but then the program stops where it reads the field, and so does [saved readers p]. *)

From Stdlib Require Import String.
From compcert Require Import Coqlib Maps AST Integers Values Memory Globalenvs Events.
From compcert Require Import Smallstep Linking Ctypes Cop Clight.
From Verown Require Provenance.
From Verown Require Import Loose Once Conditions Plain Existing.
Local Open Scope list_scope.

(** ** What is saved *)

(** Whether a conversion to this type does the same in every memory. *)

Definition unlimited (ty: type) : bool := match ty with Tint IBool _ _ => false | _ => true end.

(** Expressions that only follow pointers, and calculate where to go on, as in [s->buf[i + 1]], or compare them.
  What [Plain] writes for a [volatile] variable is read from [0], and it is not one of these, either. *)

Fixpoint followed (a: expr) : bool :=
  match a with
  | Etempvar _ _ | Evar _ _ | Econst_int _ _ | Econst_long _ _ => true
  | Ederef (Econst_long _ _) _ => false
  | Ederef a _ | Efield a _ _ => followed a
  | Ebinop _ a b _ => followed a && followed b
  | Ecast a ty => followed a && unlimited ty
  | _ => false
  end.

(** Whether there is a comparison in it. What a comparison of two pointers says can change when memory is released. *)

Fixpoint frail (a: expr) : bool :=
  match a with
  | Ebinop op a b _ => comparing op || frail a || frail b
  | Ederef a _ | Efield a _ _ | Ecast a _ => frail a
  | _ => false
  end.

Definition in_place (a: expr) : bool := match a with Evar _ _ | Ederef _ _ | Efield _ _ _ => true | _ => false end.

(** Those that read a number. *)

Definition loads (a: expr) : bool := in_place a && followed a && whole (typeof a).

(** Those that read a pointer. *)

Definition points (a: expr) : bool := in_place a && followed a && match typeof a with Tpointer _ _ => true | _ => false end.

Definition flag : type := Tint I32 Signed noattr.
Definition is_flag (ty: type) : bool := if type_eq ty flag then true else false.

(** Those that compare two pointers, with [==], [<] or [>]. *)

Definition is_address (ty: type) : bool := match ty with Tpointer _ _ | Tarray _ _ _ => true | _ => false end.

Definition compares_two (a: expr) : bool :=
  match a with
  | Ebinop op b c ty => comparing op && match opposite op with None => true | Some _ => false end && is_address (typeof b) && is_address (typeof c)
      && negb (is_zero b) && negb (is_zero c) && followed a && is_flag ty
  | _ => false
  end.

Definition opposite_test (a: expr) : expr :=
  match a with Ebinop op b c ty => match opposite op with Some op' => Ebinop op' b c ty | None => a end | _ => a end.

(** If [a] only asks whether a pointer is [NULL]: where this pointer is read from, and whether [a] is [1] if it is not [NULL], or if it is.
  If [a] compares two pointers: a comparison, and whether [a] says the opposite. *)

Definition question (a: expr) : option (expr * bool) :=
  match a with
  | Eunop Onotbool b ty => if points b && is_flag ty then Some (b, false) else None
  | Ebinop op b z ty => if points b && is_flag ty && is_zero z && scalar (typeof z) && is_equality op then Some (b, equal_to op true) else
      let b := opposite_test a in if compares_two b then Some (b, match opposite op with Some _ => true | None => false end) else None
  | Ecast b (Tint IBool _ _) => if points b then Some (b, true) else None
  | _ => None
  end.

(** What is read from memory for [a]: the numbers that it computes with, the pointers that it compares with [NULL], and comparisons of two pointers. *)

Fixpoint read_by (a: expr) : list expr :=
  if loads a then a :: nil else
  match question a with
  | Some (b, _) => b :: nil
  | None =>
      match a with
      | Ebinop _ a b _ => read_by a ++ read_by b
      | Eunop _ a _ | Ecast a _ => read_by a
      | _ => nil
      end
  end.

(** The same for a condition, which can be a pointer. *)

Definition test_by (a: expr) : list expr := if points a then a :: nil else read_by a.

(** Whether [Outcomes] can follow what [a] says, if it finds a variable for each number that is read: see [Conditions.steady]. This is a guess. *)

Fixpoint can_follow (a: expr) : bool :=
  loads a || match question a with Some _ => true | None => false end ||
  match a with
  | Etempvar _ _ | Econst_int _ _ | Econst_long _ _ => true
  | Eunop _ a _ | Ecast a _ => can_follow a
  | Ebinop op a b _ => can_follow a && can_follow b && (comparing op || whole (typeof a) && whole (typeof b))
  | _ => false
  end.

Definition asks (a: expr) : list expr := if points a || can_follow a then test_by a else nil.

(** [&&] and [||] make variables of this kind. *)

Definition is_test (a: expr) : bool := match a with Ecast _ (Tint IBool _ _) => true | _ => false end.

(** Variables that decide where the function goes on. A field is often read into one of these first, as in [t = s->owns; if (t) free(s->data);]. [Inlined] writes this
  for [if (owns(s)) free(s->data);]. The variables are those in a condition or a [switch] that asks nothing but what one variable is, and those that are copied to them. *)

Fixpoint decider (a: expr) : list ident :=
  match a with
  | Etempvar x _ => x :: nil
  | Eunop Onotbool a _ | Ecast a _ => decider a
  | Ebinop op a b _ => if comparing op then match b with Econst_int _ _ | Econst_long _ _ => decider a | _ => nil end else nil
  | _ => nil
  end.

Definition decide_by (l: list ident) (T: ids) : ids := fold_left (fun T x => PTree.set x tt T) l T.

Fixpoint deciders (s: statement) (T: ids) : ids :=
  match s with
  | Sset x a => if is_test a || mem x T then decide_by (decider a) T else T
  | Ssequence s1 s2 | Sloop s1 s2 => deciders s1 (deciders s2 T)
  | Sifthenelse a s1 s2 => decide_by (decider a) (deciders s1 (deciders s2 T))
  | Sswitch a sl => decide_by (decider a) (deciders_in sl T)
  | Slabel _ s => deciders s T
  | _ => T
  end
with deciders_in (sl: labeled_statements) (T: ids) : ids :=
  match sl with LSnil => T | LScons _ s sl => deciders s (deciders_in sl T) end.

(** An assignment is mostly before the condition. The second round is for loops. *)

Definition deciders_of (f: function) : ids := deciders (fn_body f) (deciders (fn_body f) (PTree.empty _)).

(** Whether [x = a] is for such a variable. *)

Definition to_decide (T: ids) (x: ident) (a: expr) : bool := is_test a || mem x T && can_follow a.

(** In [asked], [t = (s->data != NULL)] counts as two conditions about [s->data], so this is always saved: [Leaks] learns more from the [if] in [read_into] than from the assignment. *)

Section ASKED.

Variable T: ids.

Fixpoint asked (s: statement) : list expr :=
  match s with
  | Sset x a => if to_decide T x a then asks a ++ (if is_test a then nil else filter points (asks a)) else nil
  | Ssequence s1 s2 | Sloop s1 s2 => asked s1 ++ asked s2
  | Sifthenelse a s1 s2 => asks a ++ asked s1 ++ asked s2
  | Sswitch _ sl => asked_cases sl
  | Slabel _ s => asked s
  | _ => nil
  end
with asked_cases (sl: labeled_statements) : list expr :=
  match sl with LSnil => nil | LScons _ s sl => asked s ++ asked_cases sl end.

End ASKED.

Definition asked_by (f: function) : list expr := asked (deciders_of f) (fn_body f).

Definition among (a: expr) (l: list expr) : bool := existsb (fun b => if expr_eq a b then true else false) l.

(** Those that are there more than once. *)

Fixpoint repeated (once twice: list expr) (l: list expr) : list expr :=
  match l with
  | nil => rev twice
  | a :: l => if among a twice then repeated once twice l else if among a once then repeated once (a :: twice) l else repeated (a :: once) twice l
  end.

Definition wanted (f: function) : list expr := repeated nil nil (asked_by f).

(** An expression, and the variables [t], [h], [z] and [u] for it. *)

Record slot : Type := mk_slot { source : expr; value : ident; held : ident; apart : ident; seen : ident }.

Fixpoint slots (i: ident) (l: list expr) : list slot :=
  match l with nil => nil | a :: l => mk_slot a (i~0~0) (i~0~1) (i~1~0) (i~1~1) :: slots (Pos.succ i) l end%positive.

(** ** What a function can change *)

(** What a call does: anything, or nothing that matters here, or nothing but it returns [0] or a pointer to new memory. *)

Inductive effect : Type := Loud | Quiet | New.

Section EFFECTS.

Variable defs: PTree.t (globdef fundef type).
Variable calm: PTree.t bool.      (**r functions that change no memory but their own, and whether they return new memory *)

Definition effect_of (vs: list ident) (a: expr) : effect :=
  match a with
  | Evar g (Tfunction _ _ _) =>
      if listed g vs then Loud else
      match defs!g with
      | Some (Gfun (External EF_malloc _ _ _)) => New
      | Some (Gfun (External EF_free _ _ _)) => Quiet
      | Some (Gfun (Internal _)) => match calm!g with Some true => New | Some false => Quiet | None => Loud end
      | Some (Gfun (External (EF_external _ _) _ _ _)) => match calm!g with Some false => Quiet | _ => Loud end
      | _ => Loud
      end
  | _ => Loud
  end.

(** Whether this call can release memory, if it is not a loud one. *)

Definition releases (a: expr) : bool :=
  match a with
  | Evar g (Tfunction _ _ _) =>
      match defs!g with Some (Gfun (External EF_malloc _ _ _)) | Some (Gfun (External (EF_external _ _) _ _ _)) => false | _ => true end
  | _ => true
  end.

(** Whether [a] is a place in one of the variables [vs], or in a block that a variable of [A] points to. If [place] is [false], whether the value of [a]
  is an address of such a place, or no address. *)

Definition is_array (ty: type) : bool := match ty with Tarray _ _ _ => true | _ => false end.

Fixpoint mine (A: ids) (vs: list ident) (place: bool) (a: expr) : bool :=
  match a with
  | Evar x ty => (place || is_array ty) && listed x vs
  | Ederef a ty => (place || is_array ty) && mine A vs false a
  | Efield a _ ty => (place || is_array ty) && mine A vs true a
  | Etempvar x _ => negb place && mem x A
  | Ecast a _ => negb place && mine A vs false a
  | Econst_int _ _ | Econst_long _ _ => negb place
  | Ebinop Oadd a b _ => negb place && match classify_add (typeof a) (typeof b) with add_case_pi _ _ | add_case_pl _ => mine A vs false a | _ => false end
  | _ => false
  end.

(** The variables that are given anything else than new memory. *)

Definition is_new (e: effect) : bool := match e with New => true | _ => false end.
Definition is_loud (e: effect) : bool := match e with Loud => true | _ => false end.

Fixpoint others_in (vs: list ident) (A: ids) (s: statement) : list ident :=
  match s with
  | Sset x a => if mem x A && negb (mine A nil false a) then x :: nil else nil
  | Scall (Some x) a _ => if is_new (effect_of vs a) then nil else x :: nil
  | Sbuiltin (Some x) _ _ _ => x :: nil
  | Ssequence s1 s2 | Sloop s1 s2 | Sifthenelse _ s1 s2 => others_in vs A s1 ++ others_in vs A s2
  | Sswitch _ sl => others_cases vs A sl
  | Slabel _ s => others_in vs A s
  | _ => nil
  end
with others_cases (vs: list ident) (A: ids) (sl: labeled_statements) : list ident :=
  match sl with LSnil => nil | LScons _ s sl => others_in vs A s ++ others_cases vs A sl end.

Definition remove_all (l: list ident) (A: ids) : ids := fold_left (fun A x => PTree.remove x A) l A.

Fixpoint shrink (n: nat) (vs: list ident) (s: statement) (A: ids) : ids :=
  match n with
  | O => PTree.empty _
  | S n => match filter (fun x => mem x A) (others_in vs A s) with nil => A | l => shrink n vs s (remove_all l A) end
  end.

(** The variables that only point to memory that the function has got itself. *)

Definition news (f: function) : ids :=
  let A := remove_all (var_names (fn_params f)) (ids_of (var_names (fn_temps f))) in
  shrink (S (length (fn_temps f))) (var_names (fn_vars f)) (fn_body f) A.

(** Whether [s] only changes such memory. *)

Fixpoint calm_in (vs: list ident) (A: ids) (s: statement) : bool :=
  match s with
  | Sassign a _ => mine A vs true a
  | Scall _ a _ => negb (is_loud (effect_of vs a))
  | Sbuiltin _ _ _ _ => false
  | Ssequence s1 s2 | Sloop s1 s2 | Sifthenelse _ s1 s2 => calm_in vs A s1 && calm_in vs A s2
  | Sswitch _ sl => calm_cases vs A sl
  | Slabel _ s => calm_in vs A s
  | _ => true
  end
with calm_cases (vs: list ident) (A: ids) (sl: labeled_statements) : bool :=
  match sl with LSnil => true | LScons _ s sl => calm_in vs A s && calm_cases vs A sl end.

(** Whether all results are such memory. *)

Fixpoint gives_in (A: ids) (s: statement) : bool :=
  match s with
  | Sreturn (Some a) => mine A nil false a
  | Ssequence s1 s2 | Sloop s1 s2 | Sifthenelse _ s1 s2 => gives_in A s1 && gives_in A s2
  | Sswitch _ sl => gives_cases A sl
  | Slabel _ s => gives_in A s
  | _ => true
  end
with gives_cases (A: ids) (sl: labeled_statements) : bool :=
  match sl with LSnil => true | LScons _ s sl => gives_in A s && gives_cases A sl end.

Definition calm_function (b: bool) (f: function) : bool :=
  let A := news f in calm_in (var_names (fn_vars f)) A (fn_body f) && (negb b || gives_in A (fn_body f)).

End EFFECTS.

(** The functions for which this is so. At first they are all supposed to be, and the others are removed until nothing changes. [readers] are names of
  functions without a body. *)

Section CALM.

Variable readers: list string.

Definition is_reader (ef: external_function) : bool := match ef with EF_external name _ => existsb (String.eqb name) readers | _ => false end.

Definition calm_right (defs: PTree.t (globdef fundef type)) (calm: PTree.t bool) (g: ident) (b: bool) : bool :=
  match defs!g with
  | Some (Gfun (Internal f)) => calm_function defs calm b f
  | Some (Gfun (External ef _ _ _)) => negb b && is_reader ef
  | _ => false end.

Definition calmer (defs: PTree.t (globdef fundef type)) (calm: PTree.t bool) : PTree.t bool :=
  PTree.fold (fun t g b =>
    if calm_right defs calm g b then PTree.set g b t else if b && calm_right defs calm g false then PTree.set g false t else t) calm (PTree.empty _).

Definition calm_all (defs: PTree.t (globdef fundef type)) (calm: PTree.t bool) : bool :=
  PTree_Properties.for_all calm (calm_right defs calm).

Fixpoint calm_after (n: nat) (defs: PTree.t (globdef fundef type)) (calm: PTree.t bool) : PTree.t bool :=
  match n with
  | O => PTree.empty _
  | S n => if calm_all defs calm then calm else calm_after n defs (calmer defs calm)
  end.

Definition calm_in_program (l: list (ident * globdef fundef type)) : PTree.t bool :=
  let defs := PTree_Properties.of_list l in
  calm_after 50 defs (fold_left (fun t d => match snd d with
    | Gfun (Internal _) => PTree.set (fst d) true t
    | Gfun (External ef _ _ _) => if is_reader ef then PTree.set (fst d) false t else t
    | _ => t end) l (PTree.empty _)).

End CALM.

(** What is assumed of them. They may get new memory, but what was there before is the same after the call. *)

Definition only_reads (ef: external_function) : Prop :=
  forall ge vl m t v m', external_call ef ge vl m t v m' -> Mem.unchanged_on (fun _ _ => True) m m'.

(** ** Which assignments change other places *)

(** The place [a], as a number of bytes after a variable, or after where a pointer points to. *)

Fixpoint spot (ce: composite_env) (a: expr) : option (bool * expr * Z * bitfield) :=
  match a with
  | Evar x _ => Some (true, Evar x Tvoid, 0, Full)
  | Ederef a _ => Some (false, a, 0, Full)
  | Efield a i _ =>
      match spot ce a, typeof a with
      | Some (v, r, d, Full), Tstruct id _ =>
          match ce!id with
          | Some co => match field_offset ce i (co_members co) with Errors.OK (d', bf) => Some (v, r, d + d', bf) | _ => None end
          | None => None end
      | _, _ => None
      end
  | _ => None
  end.

(** How many bytes it takes. *)

Definition width (ce: composite_env) (ty: type) (bf: bitfield) : Z :=
  match bf with Full => sizeof ce ty | Bits sz _ _ _ => size_chunk (chunk_for_carrier sz) end.

(** The places [a] and [b] have no byte in common. *)

Definition misses (ce: composite_env) (vs: list ident) (a b: expr) : bool :=
  match spot ce a, spot ce b with
  | Some (v, r, d, bf), Some (v', r', d', bf') =>
      if Bool.eqb v v' && proj_sumbool (expr_eq r r') then
        (0 <? width ce (typeof a) bf) && (0 <=? d) && (0 <=? d') && (d + width ce (typeof a) bf <=? Ptrofs.modulus) && (d' + width ce (typeof b) bf' <=? Ptrofs.modulus)
        && ((d + width ce (typeof a) bf <=? d') || (d' + width ce (typeof b) bf' <=? d))
      else
        match v, r, v', r' with true, Evar x _, true, Evar y _ => negb (Pos.eqb x y) && negb (listed x vs) && negb (listed y vs) | _, _, _, _ => false end
  | _, _ => false
  end.

(** The places [a] and [b] are bit-fields in the same bytes, and have no bit in common. *)

Definition other_bits (ce: composite_env) (a b: expr) : bool :=
  match spot ce a, spot ce b with
  | Some (v, r, d, Bits sz _ pos w), Some (v', r', d', Bits sz' _ pos' w') =>
      Bool.eqb v v' && proj_sumbool (expr_eq r r') && (d =? d') && proj_sumbool (intsize_eq sz sz') && ((pos + w <=? pos') || (pos' + w' <=? pos))
  | _, _ => false
  end.

(** The same for all places that the value of [b] is read from. *)

Definition in_memory (ty: type) : bool := match access_mode ty with By_value _ => true | _ => false end.

Fixpoint misses_all (ce: composite_env) (vs: list ident) (a b: expr) : bool :=
  (negb (in_memory (typeof b)) || negb (in_place b) || misses ce vs a b || other_bits ce a b) &&
  match b with Ederef b _ | Efield b _ _ | Ecast b _ => misses_all ce vs a b | Ebinop _ b c _ => misses_all ce vs a b && misses_all ce vs a c | _ => true end.

(** ** The new program *)

Definition set_flag (x: ident) (n: int) : statement := Sset x (Econst_int n flag).

(** [l], and then [s]. *)

Definition before (l: list statement) (s: statement) : statement := fold_right Ssequence s l.

Section SAVE.

Variable defs: PTree.t (globdef fundef type).
Variable calm: PTree.t bool.
Variable ce: composite_env.
Variable w: ident.
Variable L: list slot.      (**r what this function saves *)
Variable vs: list ident.      (**r its variables that are in memory *)
Variable A: ids.      (**r those that only point to new memory *)
Variable T: ids.      (**r the variables that decide something *)
Variable all: list expr.      (**r all that the function asks *)
Variable own: bool.      (**r whether [w] and [z] are used *)

(** What is saved: the number itself, or whether the pointer is [NULL]. *)

Definition null : expr := Ecast (Econst_int Int.zero flag) (Tpointer Tvoid noattr).
Definition as_number (a: expr) : expr := if whole (typeof a) then a else Ebinop Oeq a null flag.
Definition number_type (a: expr) : type := if whole (typeof a) then typeof a else flag.

(** The address of a variable, or of a part of one. *)

Fixpoint in_variable (a: expr) : bool := match a with Evar _ _ => true | Efield a _ _ => in_variable a | _ => false end.

Fixpoint variable_place (a: expr) : bool :=
  match a with
  | Evar _ (Tarray _ _ _) | Eaddrof (Evar _ _) _ => true
  | Efield b _ (Tarray _ _ _) | Eaddrof (Efield b _ _) _ => in_variable b
  | Ecast a (Tpointer _ _) => variable_place a
  | _ => false
  end.

Definition with_variable (a: expr) : bool := match a with Ebinop _ b c _ => variable_place b || variable_place c | _ => false end.

Definition to_variable (a: expr) : bool := compares_two a && with_variable a.

(** For a pointer this is an [if], as [Leaks] learns more from it than from an assignment. The same is so for a comparison with the address of a variable, as in [if (p != buf)]. *)

Definition read_into (t: ident) (a: expr) : statement :=
  if whole (typeof a) && negb (to_variable a) then Sset t a else Sifthenelse (as_number a) (set_flag t Int.one) (set_flag t Int.zero).

(** If [t] already says whether [p] is equal to [buf], [Leaks] still has to see it. So this asks again. The answer is the same, so the loops are never reached. *)

Definition forever : statement := Sloop Sskip Sskip.

Definition confirm (t: ident) (a: expr) : statement :=
  Sifthenelse (Etempvar t flag) (Sifthenelse a Sskip forever) (Sifthenelse a forever Sskip).

(** Reads the memory, if that is needed. *)

Definition fetch (x: slot) : statement :=
  Sifthenelse (Etempvar (held x) flag) (if to_variable (source x) then confirm (value x) (source x) else Sset (seen x) (as_number (source x)))
    (Ssequence (read_into (value x) (source x))
       (if own then Ssequence (Sset (apart x) (Etempvar w flag)) (set_flag (held x) Int.one) else set_flag (held x) Int.one)).

Definition slot_of (a: expr) : option slot := List.find (fun x => if expr_eq (source x) a then true else false) L.

Definition fetches (l: list expr) : list statement :=
  map fetch (filter (fun x => among (source x) l) L).

(** The test [a] of a pointer, if [t] is [1] where the pointer is [NULL]. *)

Definition tested_by (t: ident) (yes: bool) (a: expr) : expr :=
  if yes then let b := Eunop Onotbool (Etempvar t flag) flag in match a with Ecast _ ty => Ecast b ty | _ => b end
  else Etempvar t flag.

(** [a], with the variables. *)

Fixpoint with_slots (a: expr) : expr :=
  if loads a then match slot_of a with Some x => Etempvar (value x) (typeof a) | None => a end else
  match question a with
  | Some (b, yes) => match slot_of b with Some x => tested_by (value x) yes a | None => a end
  | None =>
      match a with
      | Ebinop op a b ty => Ebinop op (with_slots a) (with_slots b) ty
      | Eunop op a ty => Eunop op (with_slots a) ty
      | Ecast a ty => Ecast (with_slots a) ty
      | _ => a
      end
  end.

Definition test_slots (a: expr) : expr :=
  if points a then match slot_of a with Some x => Eunop Onotbool (Etempvar (value x) flag) flag | None => a end else with_slots a.

Definition lose (x: slot) : statement := set_flag (held x) Int.zero.

Definition lose_new (x: slot) : statement := Sifthenelse (Etempvar (apart x) flag) Sskip (lose x).

(** What an assignment to [a] can change. *)

Definition lost_by (a: expr) : list statement :=
  let l := filter (fun x => negb (misses_all ce vs a (source x))) L in
  if own && mine A nil true a then map lose_new l else map lose l.

(** What depends on the variable [o]. *)

Definition lost_with (o: option ident) : list statement :=
  match o with Some x => map lose (filter (fun s => listed x (temps_of (source s))) L) | None => nil end.

Definition lost_all : list statement := map lose L.

(** What depends on a comparison, if [a] is called. *)

Definition lost_calling (a: expr) : list statement := if releases defs a then map lose (filter (fun x => frail (source x)) L) else nil.

(** There is new memory. *)

Definition got (o: option ident) : list statement :=
  match o with Some x => if own && mem x A then set_flag w Int.zero :: nil else nil | None => nil end.

(** Whether [s] can change [x]. *)

Fixpoint loses (x: slot) (s: statement) : bool :=
  match s with
  | Sassign a _ => negb (misses_all ce vs a (source x))
  | Sset y _ => listed y (temps_of (source x))
  | Scall o a _ => is_loud (effect_of defs calm vs a) || releases defs a && frail (source x) || match o with Some y => listed y (temps_of (source x)) | None => false end
  | Sbuiltin _ _ _ _ => true
  | Ssequence s1 s2 | Sloop s1 s2 | Sifthenelse _ s1 s2 => loses x s1 || loses x s2
  | Sswitch _ sl => loses_in x sl
  | Slabel _ s => loses x s
  | _ => false
  end
with loses_in (x: slot) (sl: labeled_statements) : bool :=
  match sl with LSnil => false | LScons _ s sl => loses x s || loses_in x sl end.

(** At the beginning of the body of a loop, nothing is known about [h] if the body sets it. So it is set to [0] there if the body can change the memory, or if
  only the body reads it. This is a guess: it is always right to set [h] to [0]. *)

Definition times (a: expr) (l: list expr) : nat := length (filter (fun b => if expr_eq a b then true else false) l).

Definition again (s: statement) : list statement :=
  let l := asked T s in map lose (filter (fun x => loses x s || Nat.eqb (times (source x) l) (times (source x) all)) L).

Fixpoint save (s: statement) : statement :=
  match s with
  | Sassign a b => before (lost_by a) s
  | Sset x a => if to_decide T x a then before (fetches (read_by a) ++ lost_with (Some x)) (Sset x (with_slots a)) else before (lost_with (Some x)) s
  | Scall o a _ => if is_loud (effect_of defs calm vs a) then before lost_all s else before (lost_with o ++ lost_calling a ++ got o) s
  | Sbuiltin _ _ _ _ => before lost_all s
  | Ssequence s1 s2 => Ssequence (save s1) (save s2)
  | Sifthenelse a s1 s2 => before (fetches (test_by a)) (Sifthenelse (test_slots a) (save s1) (save s2))
  | Sloop s1 s2 => Sloop (before (again s) (save s1)) (save s2)
  | Sswitch a sl => Sswitch a (save_cases sl)
  | Slabel l s => Slabel l (save s)
  | _ => s
  end
with save_cases (sl: labeled_statements) : labeled_statements :=
  match sl with LSnil => LSnil | LScons c s sl => LScons c (save s) (save_cases sl) end.

(** Whether [w] and [z] are of any use. *)

Fixpoint new_changes (s: statement) : bool :=
  match s with
  | Sassign a _ => mine A nil true a && existsb (fun x => negb (misses_all ce vs a (source x))) L
  | Ssequence s1 s2 | Sloop s1 s2 | Sifthenelse _ s1 s2 => new_changes s1 || new_changes s2
  | Sswitch _ sl => new_changes_in sl
  | Slabel _ s => new_changes s
  | _ => false
  end
with new_changes_in (sl: labeled_statements) : bool :=
  match sl with LSnil => false | LScons _ s sl => new_changes s || new_changes_in sl end.

Definition start : list statement :=
  lost_all ++ (if own then map (fun x => set_flag (apart x) Int.zero) L ++ set_flag w Int.one :: nil else nil).

Definition more_temps : list (ident * type) :=
  flat_map (fun x => (value x, number_type (source x)) :: (seen x, number_type (source x)) :: (held x, flag) :: (if own then (apart x, flag) :: nil else nil)) L
  ++ (if own then (w, flag) :: nil else nil).

End SAVE.

(** All variables of the functions that get new ones are smaller than these. *)

Fixpoint names_in (s: statement) : list ident :=
  match s with
  | Sassign a b => temps_of a ++ temps_of b
  | Sset x a => x :: temps_of a
  | Scall o a al => match o with Some x => x :: nil | None => nil end ++ temps_of a ++ flat_map temps_of al
  | Sbuiltin o _ _ al => match o with Some x => x :: nil | None => nil end ++ flat_map temps_of al
  | Ssequence s1 s2 | Sloop s1 s2 => names_in s1 ++ names_in s2
  | Sifthenelse a s1 s2 => temps_of a ++ names_in s1 ++ names_in s2
  | Sswitch a sl => temps_of a ++ names_cases sl
  | Slabel _ s => names_in s
  | Sreturn (Some a) => temps_of a
  | _ => nil
  end
with names_cases (sl: labeled_statements) : list ident :=
  match sl with LSnil => nil | LScons _ s sl => names_in s ++ names_cases sl end.

Definition names_of (f: function) : list ident := var_names (fn_params f) ++ var_names (fn_temps f) ++ names_in (fn_body f).

(** What is known about a program. *)

Record info : Type := mk_info {
  by_name : PTree.t (globdef fundef type);
  calm_ones : PTree.t bool;
  types_in : composite_env;
  first : ident;
  all_slots : list slot }.

Definition slots_in (i: info) (f: function) : list slot :=
  match wanted f with
  | nil => nil
  | l => if forallb (fun x => Pos.ltb x (first i)) (names_of f) then filter (fun x => among (source x) l) (all_slots i) else nil end.

(** The variable [w]. *)

Definition nothing_got (i: info) : ident := (first i)~1~1%positive.

Definition save_function (i: info) (f: function) : function :=
  match slots_in i f with
  | nil => f
  | L =>
      let vs := var_names (fn_vars f) in
      let A := news (by_name i) (calm_ones i) f in
      let w := nothing_got i in
      let own := new_changes (types_in i) L vs A (fn_body f) in
      mkfunction (fn_return f) (fn_callconv f) (fn_params f) (fn_vars f) (fn_temps f ++ more_temps w L own)
        (before (start w L own) (save (by_name i) (calm_ones i) (types_in i) w L vs A (deciders_of f) (asked_by f) own (fn_body f)))
  end.

Definition save_fundef (i: info) (fd: fundef) : fundef :=
  match fd with Internal f => Internal (save_function i f) | External _ _ _ _ => fd end.

Definition info_of (readers: list string) (p: program) : info :=
  let bodies := flat_map (fun d => match snd d with Gfun (Internal f) => f :: nil | _ => nil end) (prog_defs p) in
  let next := Pos.succ (fold_left (fun m f => match wanted f with nil => m | _ => fold_left Pos.max (names_of f) m end) bodies 1%positive) in
  let l := nodup expr_eq (flat_map wanted bodies) in
  {| by_name := PTree_Properties.of_list (prog_defs p); calm_ones := match l with nil => PTree.empty _ | _ => calm_in_program readers (prog_defs p) end;
     types_in := prog_comp_env p; first := next; all_slots := slots (Pos.succ next) l |}.

Definition saved (readers: list string) (p: program) : program :=
  let i := info_of readers p in
  {| prog_defs := map (transform_program_globdef (save_fundef i)) (prog_defs p); prog_public := prog_public p; prog_main := prog_main p;
     prog_types := prog_types p; prog_comp_env := prog_comp_env p; prog_comp_env_eq := prog_comp_env_eq p |}.

(** How the new variables are shown. *)

Definition saved_names (readers: list string) (p: program) : list (ident * expr) := flat_map (fun x => (value x, source x) :: (seen x, source x) :: nil) (all_slots (info_of readers p)).

(** ** Calculations

  Apart from comparisons, and conversions to [bool], what an operation says does not depend on the memory. *)

Lemma unlimited_cast: forall ty, unlimited ty = true -> forall v ty1 m m', sem_cast v ty1 ty m = sem_cast v ty1 ty m'.
Proof.
  intros * U *. destruct ty as [ | [] ? ? | ? ? | [] ? | ? ? | ? ? ? | ? ? ? | ? ? | ? ? ]; try discriminate U;
  destruct ty1 as [ | [] ? ? | ? ? | [] ? | ? ? | ? ? ? | ? ? ? | ? ? | ? ? ]; destruct v; reflexivity.
Qed.

Lemma calculates: forall op, comparing op = false -> forall ce v ty v' ty' m m',
  sem_binary_operation ce op v ty v' ty' m = sem_binary_operation ce op v ty v' ty' m'.
Proof.
  intros op C ce v ty v' ty' m m'.
  assert (BI: forall fi fl ff fs, sem_binarith fi fl ff fs v ty v' ty' m = sem_binarith fi fl ff fs v ty v' ty' m').
  { intros. unfold sem_binarith. assert (U: unlimited (binarith_type (classify_binarith ty ty')) = true) by (destruct (classify_binarith ty ty'); reflexivity).
    rewrite (unlimited_cast _ U v ty m m'), (unlimited_cast _ U v' ty' m m'). reflexivity. }
  destruct op; try discriminate C; cbn [sem_binary_operation]; auto;
  [unfold sem_add; destruct (classify_add _ _) | unfold sem_sub; destruct (classify_sub _ _) | ..]; auto; apply BI.
Qed.

(** [v] is what [op] says about [v1] and [v2]. *)

Definition result (ce: composite_env) (m: Mem.mem) (op: binary_operation) (ty1 ty2: type) (v1 v2 v: val) : Prop :=
  sem_binary_operation ce op v1 ty1 v2 ty2 m = Some v \/ (sem_binary_operation ce op v1 ty1 v2 ty2 m = None /\ any_answer op ty1 ty2 v1 v2 v).

Lemma result_same: forall op, comparing op = false -> forall ce m m' ty1 ty2 v1 v2 v, result ce m op ty1 ty2 v1 v2 v -> result ce m' op ty1 ty2 v1 v2 v.
Proof. unfold result. intros op C ce m m' * [H | [H A]]; [left | right]; rewrite (calculates op C ce v1 ty1 v2 ty2 m' m); auto. Qed.

(** [v] is a number, or a pointer into one of the blocks [Q]. *)

Definition into (Q: block -> Prop) (v: val) : Prop := match v with Vptr b _ => Q b | _ => True end.

(** The same addresses in the blocks [P] can be used. *)

Definition stays (P: block -> Prop) (m m': Mem.mem) : Prop := forall b o, P b -> Mem.valid_pointer m' b o = Mem.valid_pointer m b o.

Lemma compares_same: forall P m m' op, comparing op = true -> stays P m m' -> forall ce v ty v' ty', into P v -> into P v' ->
  sem_binary_operation ce op v ty v' ty' m' = sem_binary_operation ce op v ty v' ty' m.
Proof.
  intros * C ST ce v ty v' ty' I I'. rewrite !compares by auto.
  assert (BI: forall fi fl ff fs, sem_binarith fi fl ff fs v ty v' ty' m' = sem_binarith fi fl ff fs v ty v' ty' m).
  { intros. unfold sem_binarith. assert (U: unlimited (binarith_type (classify_binarith ty ty')) = true) by (destruct (classify_binarith ty ty'); reflexivity).
    rewrite (unlimited_cast _ U v ty m' m), (unlimited_cast _ U v' ty' m' m). reflexivity. }
  assert (PT: forall c x y, into P x -> into P y -> cmp_ptr m' c x y = cmp_ptr m c x y).
  { intros c x y X Y. unfold cmp_ptr. f_equal. change Archi.ptr64 with true. cbv iota. destruct x, y; simpl in *; auto; rewrite ?ST by auto; reflexivity. }
  unfold sem_cmp. destruct (classify_cmp ty ty'); auto; [destruct v' | destruct v | destruct v' | destruct v]; auto; try (destruct Archi.ptr64; auto); apply PT; auto; exact Logic.I.
Qed.

Lemma result_stays: forall op P m m' v1 v2, stays P m m' \/ comparing op = false -> comparing op = false \/ (into P v1 /\ into P v2) ->
  forall ce ty1 ty2 v, result ce m op ty1 ty2 v1 v2 v -> result ce m' op ty1 ty2 v1 v2 v.
Proof.
  intros * ST C ce ty1 ty2 v R. destruct (comparing op) eqn:CO; [ | eapply result_same; eauto]. destruct ST as [ST | ST]; [ | discriminate ST]. destruct C as [C | [I1 I2]]; [discriminate C | ].
  unfold result in *. rewrite (compares_same _ _ _ _ CO ST ce v1 ty1 v2 ty2 I1 I2). exact R.
Qed.

Lemma result_one: forall ce m op ty1 ty2 v1 v2 v w, result ce m op ty1 ty2 v1 v2 v -> result ce m op ty1 ty2 v1 v2 w -> w = v.
Proof. intros * [H | [H (_ & _ & A)]] [K | [K (_ & _ & B)]]; congruence. Qed.

Lemma answer_or_not: forall op ty1 ty2 v1 v2, (exists v, any_answer op ty1 ty2 v1 v2 v) \/ (forall v, ~ any_answer op ty1 ty2 v1 v2 v).
Proof.
  intros *.
  assert (P: (a_pointer v1 \/ a_pointer v2) \/ ~ (a_pointer v1 \/ a_pointer v2)) by (destruct v1, v2; simpl; tauto).
  destruct (comparing op) eqn:C; [destruct P as [P | P]; [left; eexists; apply answered; auto | right; intros v (Q & _); contradiction] | ]. unfold any_answer.
  destruct P as [P | P]; [ | right; intros v (Q & _); contradiction].
  set (l := sources op ty1 ty2 v1 v2). set (c := decided op ty1 ty2 v1 v2).
  assert (Q: ((exists n, c = Vlong n) \/ exists b o o', In (Vptr b o) l /\ c = Vptr b o') \/ ~ ((exists n, c = Vlong n) \/ exists b o o', In (Vptr b o) l /\ c = Vptr b o')).
  { destruct c as [ | ? | n | ? | ? | b o']; try (right; intros [(? & X) | (? & ? & ? & _ & X)]; discriminate X); [left; eauto | ].
    assert (D: (exists o, In (Vptr b o) l) \/ ~ exists o, In (Vptr b o) l).
    { induction l as [ | x l [(o & I) | N]]; [right; intros (o & []) | left; exists o; right; auto | ].
      destruct x as [ | ? | ? | ? | ? | b1 o1]; try (right; intros (o & [X | X]); [discriminate X | apply N; eauto]).
      destruct (eq_block b1 b) as [-> | NE]; [left; exists o1; left; auto | right; intros (o & [X | X]); [inv X; contradiction | apply N; eauto]]. }
    destruct D as [(o & I) | N]; [left; right; eauto 6 | right]. intros [(? & X) | (b1 & o & o1 & I & X)]; [discriminate X | inv X; apply N; eauto]. }
  destruct Q as [Q | Q]; [left; exists c | right; intros v (_ & X & Y)]; destruct op; try discriminate C; simpl in *; try (split; [exact P | split; [exact Q | reflexivity]]); apply Q; subst v; exact X.
Qed.

(** The value of an operation is a [result] of the values of its operands, and that of a conversion comes from the value that is converted. *)

Lemma value_result: forall ge e le m op a b ty v1 v2 v, Loose.eval_expr ge e le m a v1 -> Loose.eval_expr ge e le m b v2 -> result ge m op (typeof a) (typeof b) v1 v2 v ->
  Loose.eval_expr ge e le m (Ebinop op a b ty) v.
Proof. intros * E1 E2 [R | [N R]]; [eapply value_binop | eapply value_answer]; eauto. Qed.

Lemma result_of_sum: forall ge e le m op a b ty v, Loose.eval_expr ge e le m (Ebinop op a b ty) v ->
  exists v1 v2, Loose.eval_expr ge e le m a v1 /\ Loose.eval_expr ge e le m b v2 /\ result ge m op (typeof a) (typeof b) v1 v2 v.
Proof. unfold result. intros * E. inv E; [ | match goal with X: Loose.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end | ]; eauto 7. Qed.

Lemma value_of_cast: forall ge e le m a ty v, Loose.eval_expr ge e le m (Ecast a ty) v -> exists v1, Loose.eval_expr ge e le m a v1 /\ sem_cast v1 (typeof a) ty m = Some v.
Proof. intros * E. inv E; [eauto | match goal with X: Loose.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end]. Qed.

(** ** What an expression still means

  [still e le P m a v]: the value of [a] was [v], and whatever has happened to the memory since then, [a] now has either the same value, or none. [P] are blocks that contain
  all places that [a] reads. *)

(** The number that a bit-field is a part of has a value, if it can be read at all. Without this, the first assignment to another part would give this one some value: see [carrier_in]. *)

Definition settled (m: Mem.mem) (b: block) (o: ptrofs) (bf: bitfield) : Prop :=
  match bf with Full => True | Bits sz _ _ _ => Mem.load (chunk_for_carrier sz) m b (Ptrofs.unsigned o) <> Some Vundef end.

Section STILL.

Variable ge: genv.
Variable e: env.
Local Notation ce := (genv_cenv ge).

Inductive still (le: temp_env) (P: block -> Prop) (m: Mem.mem) : expr -> val -> Prop :=
  | still_temp: forall x ty v, le!x = Some v -> still le P m (Etempvar x ty) v
  | still_int: forall n ty, still le P m (Econst_int n ty) (Vint n)
  | still_long: forall n ty, still le P m (Econst_long n ty) (Vlong n)
  | still_sum: forall op a b ty v1 v2 v, still le P m a v1 -> still le P m b v2 -> comparing op = false \/ (into P v1 /\ into P v2) -> result ge m op (typeof a) (typeof b) v1 v2 v -> still le P m (Ebinop op a b ty) v
  | still_cast: forall a ty v1 v, still le P m a v1 -> unlimited ty = true -> sem_cast v1 (typeof a) ty m = Some v -> still le P m (Ecast a ty) v
  | still_read: forall a b o bf v, stands le P m a b o bf -> (in_memory (typeof a) = true -> P b /\ settled m b o bf) ->
      (forall w, deref_loc (typeof a) m b o bf w -> w = v) -> still le P m a v
with stands (le: temp_env) (P: block -> Prop) (m: Mem.mem) : expr -> block -> ptrofs -> bitfield -> Prop :=
  | stands_local: forall x b ty, e!x = Some (b, ty) -> stands le P m (Evar x ty) b Ptrofs.zero Full
  | stands_global: forall x b ty, e!x = None -> Genv.find_symbol ge x = Some b -> stands le P m (Evar x ty) b Ptrofs.zero Full
  | stands_deref: forall a ty b o, still le P m a (Vptr b o) -> stands le P m (Ederef a ty) b o Full
  | stands_struct: forall a i ty b o id co att d bf, still le P m a (Vptr b o) -> typeof a = Tstruct id att -> ce!id = Some co ->
      field_offset ge i (co_members co) = Errors.OK (d, bf) -> stands le P m (Efield a i ty) b (Ptrofs.add o (Ptrofs.repr d)) bf
  | stands_union: forall a i ty b o id co att d bf, still le P m a (Vptr b o) -> typeof a = Tunion id att -> ce!id = Some co ->
      union_field_offset ge i (co_members co) = Errors.OK (d, bf) -> stands le P m (Efield a i ty) b (Ptrofs.add o (Ptrofs.repr d)) bf.

Scheme still_two := Minimality for still Sort Prop with stands_two := Minimality for stands Sort Prop.
Combined Scheme still_both from still_two, stands_two.

(** Reading from [m'] gives what reading from [m] gave, or nothing. *)

Definition kept (P: block -> Prop) (m m': Mem.mem) : Prop :=
  forall chunk b o v, P b -> Mem.load chunk m' b o = Some v -> Mem.load chunk m b o = Some v.

Lemma deref_same: forall ty m m' b o bf w, deref_loc ty m' b o bf w ->
  (in_memory ty = true -> forall chunk v, size_chunk chunk = width ce ty bf -> Mem.load chunk m' b (Ptrofs.unsigned o) = Some v -> Mem.load chunk m b (Ptrofs.unsigned o) = Some v) ->
  deref_loc ty m b o bf w.
Proof.
  intros * D H. unfold in_memory in H. inv D.
- rewrite H0 in H. eapply deref_loc_value; eauto. simpl in *. destruct (zle _ _); try discriminate. apply H; auto. simpl. destruct ty as [ | [] [] ? | ? ? | [] ? | ? ? | ? ? ? | ? ? ? | ? ? | ? ? ]; inv H0; reflexivity.
- apply deref_loc_reference; auto.
- apply deref_loc_copy; auto.
- inv H0. apply deref_loc_bitfield. econstructor; eauto. simpl in *.
  destruct (zle _ _); try discriminate. apply H; auto. destruct sz; try reflexivity; destruct (zlt width0 _), sg; reflexivity.
Qed.

Lemma deref_kept: forall P ty m m' b o bf w, kept P m m' -> (in_memory ty = true -> P b) -> deref_loc ty m' b o bf w -> deref_loc ty m b o bf w.
Proof. intros. eapply deref_same; eauto. Qed.

Lemma into_more: forall (P P': block -> Prop) v, (forall b, P b -> P' b) -> into P v -> into P' v.
Proof. intros * S. destruct v; simpl; auto. Qed.

Lemma still_change: forall le le' P P' m m', kept P m m' -> (forall b, P b -> P' b) ->
  (forall a v, still le P m a v -> (forall x, In x (temps_of a) -> le'!x = le!x) -> stays P m m' \/ frail a = false -> still le' P' m' a v)
  /\ (forall a b o bf, stands le P m a b o bf -> (forall x, In x (temps_of a) -> le'!x = le!x) -> stays P m m' \/ frail a = false -> stands le' P' m' a b o bf).
Proof.
  intros * K S. apply still_both; intros; simpl in *; try (econstructor; eauto; fail).
- constructor. rewrite H0; auto.
- rewrite !orb_false_iff in H6. eapply still_sum; [apply H0 | apply H2 | | eapply result_stays; [ | exact H3 | exact H4]]; try (intros; apply H5, in_or_app; auto); try tauto.
  destruct H3 as [H3 | [H3 H7]]; eauto using into_more.
- eapply still_cast; eauto. rewrite <- H2. apply unlimited_cast. auto.
- econstructor; eauto.
  + intros T. destruct (H1 T) as [PB SE]. split; auto. destruct bf; [exact Logic.I | ]. intros X. apply SE. eapply K; eauto.
  + intros. eapply H2, deref_kept; eauto. intros T. apply (H1 T).
Qed.

(** What it means now, if anything. *)

Lemma still_one: forall le P m a, followed a = true ->
  (forall v v', still le P m a v -> Loose.eval_expr ge e le m a v' -> v' = v)
  /\ (forall b o bf b' o' bf', stands le P m a b o bf -> Loose.eval_lvalue ge e le m a b' o' bf' -> b' = b /\ o' = o /\ bf' = bf).
Proof.
  intros le P m.
  assert (UP: forall a, followed a = true -> in_place a = true ->
    (forall b o bf b' o' bf', stands le P m a b o bf -> Loose.eval_lvalue ge e le m a b' o' bf' -> b' = b /\ o' = o /\ bf' = bf) ->
    forall v v', still le P m a v -> Loose.eval_expr ge e le m a v' -> v' = v).
  { intros a F N H v v' S E. inv S; try discriminate N. inv E; try discriminate F; try discriminate N.
    match goal with X: Loose.eval_lvalue _ _ _ _ _ _ _ _, Y: stands _ _ _ _ _ _ _ |- _ => destruct (H _ _ _ _ _ _ Y X) as (-> & -> & ->) end. auto. }
  induction a; intros F; simpl in F; try discriminate F;
  try (split; intros * S E; inv S; [ | match goal with X: stands _ _ _ _ _ _ _ |- _ => inv X end]; inv E; [auto | match goal with X: Loose.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end]; fail).
- assert (Q: forall b o bf b' o' bf', stands le P m (Evar i t) b o bf -> Loose.eval_lvalue ge e le m (Evar i t) b' o' bf' -> b' = b /\ o' = o /\ bf' = bf).
  { intros * S E. inv S; inv E; try congruence; repeat split; congruence. }
  split; [apply UP; auto | exact Q].
- split; [ | intros * S E; inv S]. intros * S E. inv S; [ | match goal with X: stands _ _ _ _ _ _ _ |- _ => inv X end].
  inv E; [congruence | match goal with X: Loose.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
- assert (F': followed a = true) by (destruct a; auto; discriminate F). destruct (IHa F') as [IH _].
  assert (Q: forall b o bf b' o' bf', stands le P m (Ederef a t) b o bf -> Loose.eval_lvalue ge e le m (Ederef a t) b' o' bf' -> b' = b /\ o' = o /\ bf' = bf).
  { intros * S E. inv S; inv E.
    match goal with X: still _ _ _ _ _, Y: Loose.eval_expr _ _ _ _ _ _ |- _ => specialize (IH _ _ X Y); inv IH end. auto. }
  split; [ | exact Q]. apply UP; auto.
- apply andb_true_iff in F. destruct F as [F1 F2]. destruct (IHa1 F1) as [IH1 _]. destruct (IHa2 F2) as [IH2 _].
  split; [ | intros * S E; inv S]. intros * S E. inv S; [ | match goal with X: stands _ _ _ _ _ _ _ |- _ => inv X end].
  apply result_of_sum in E. destruct E as (w1 & w2 & E1 & E2 & R).
  match goal with X: still _ _ _ a1 _, Y: still _ _ _ a2 _ |- _ => rewrite (IH1 _ _ X E1), (IH2 _ _ Y E2) in R end. eapply result_one; eauto.
- apply andb_true_iff in F. destruct F as [F _]. destruct (IHa F) as [IH _]. split; [ | intros * S E; inv S]. intros * S E.
  inv S; [ | match goal with X: stands _ _ _ _ _ _ _ |- _ => inv X end]. apply value_of_cast in E. destruct E as (w1 & E1 & C).
  match goal with X: still _ _ _ a _ |- _ => rewrite (IH _ _ X E1) in C end. congruence.
- destruct (IHa F) as [IH _].
  assert (Q: forall b o bf b' o' bf', stands le P m (Efield a i t) b o bf -> Loose.eval_lvalue ge e le m (Efield a i t) b' o' bf' -> b' = b /\ o' = o /\ bf' = bf).
  { intros * S E. inv S; inv E; try congruence;
    match goal with X: still _ _ _ _ _, Y: Loose.eval_expr _ _ _ _ _ _ |- _ => specialize (IH _ _ X Y); inv IH end;
    repeat (match goal with X: ?t = _, Y: ?t = _ |- _ => rewrite X in Y; inv Y end); auto. }
  split; [ | exact Q]. apply UP; auto.
Qed.

(** After an expression has been read, it still has its value. *)

Lemma still_now: forall le (P: block -> Prop) m, (forall b, Mem.valid_block m b -> P b) -> (forall a b o, Loose.eval_expr ge e le m a (Vptr b o) -> P b) -> forall a, followed a = true ->
  (forall v, Loose.eval_expr ge e le m a v -> still le P m a v)
  /\ (forall b o bf, Loose.eval_lvalue ge e le m a b o bf -> stands le P m a b o bf).
Proof.
  intros le P m V W.
  assert (LV: forall chunk b o v, Mem.load chunk m b o = Some v -> P b).
  { intros * X. apply V. apply Mem.load_valid_access in X. destruct X as [X _].
    apply Mem.perm_valid_block with (ofs := o) (k := Cur) (p := Readable). apply X. pose proof (size_chunk_pos chunk). lia. }
  assert (UP: forall a, followed a = true -> in_place a = true ->
    (forall b o bf, Loose.eval_lvalue ge e le m a b o bf -> stands le P m a b o bf) -> forall v, Loose.eval_expr ge e le m a v -> still le P m a v).
  { intros a F N H v E. inv E; try discriminate F; try discriminate N.
    econstructor; [apply H; eassumption | | intros w D; symmetry; eapply deref_one; eauto].
    unfold in_memory. intros T. destruct (access_mode (typeof a)) eqn:AM; try discriminate T.
    match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end; try congruence; [ | match goal with X: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv X end];
    match goal with X: Mem.loadv _ _ _ = _ |- _ => simpl in X; destruct (zle _ _); try discriminate X; split; [exact (LV _ _ _ _ X) | simpl; try (rewrite X; discriminate); auto] end. }
  induction a; intros F; simpl in F; try discriminate F;
  try (split; intros * E; inv E; [constructor; auto | match goal with X: Loose.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end]; fail).
- assert (Q: forall b o bf, Loose.eval_lvalue ge e le m (Evar i t) b o bf -> stands le P m (Evar i t) b o bf) by (intros * E; inv E; constructor; auto).
  split; [apply UP; auto | exact Q].
- assert (F': followed a = true) by (destruct a; auto; discriminate F).
  destruct (IHa F') as [IH _]. assert (Q: forall b o bf, Loose.eval_lvalue ge e le m (Ederef a t) b o bf -> stands le P m (Ederef a t) b o bf) by (intros * E; inv E; constructor; auto).
  split; [apply UP; auto | exact Q].
- apply andb_true_iff in F. destruct F as [F1 F2]. destruct (IHa1 F1) as [IH1 _]. destruct (IHa2 F2) as [IH2 _].
  split; [ | intros * E; inv E]. intros v E. apply result_of_sum in E. destruct E as (v1 & v2 & E1 & E2 & R). eapply still_sum; eauto.
  right. split; [destruct v1 | destruct v2]; simpl; eauto.
- apply andb_true_iff in F. destruct F as [F U]. destruct (IHa F) as [IH _]. split; [ | intros * E; inv E].
  intros v E. apply value_of_cast in E. destruct E as (v1 & E1 & C). eapply still_cast; eauto.
- destruct (IHa F) as [IH _]. assert (Q: forall b o bf, Loose.eval_lvalue ge e le m (Efield a i t) b o bf -> stands le P m (Efield a i t) b o bf).
  { intros * E; inv E; [eapply stands_struct | eapply stands_union]; eauto. }
  split; [apply UP; auto | exact Q].
Qed.

(** So it only has one. *)

Lemma loose_one: forall le m a, followed a = true ->
  (forall v w, Loose.eval_expr ge e le m a v -> Loose.eval_expr ge e le m a w -> w = v)
  /\ (forall b o bf b' o' bf', Loose.eval_lvalue ge e le m a b o bf -> Loose.eval_lvalue ge e le m a b' o' bf' -> b' = b /\ o' = o /\ bf' = bf).
Proof.
  intros * F. destruct (still_now le (fun _ => True) m (fun _ _ => Logic.I) (fun _ _ _ _ => Logic.I) a F) as [N1 N2]. destruct (still_one le (fun _ => True) m a F) as [O1 O2]. split; intros; eauto.
Qed.

(** ** Assignments *)

Lemma size_width: forall ty chunk, access_mode ty = By_value chunk -> size_chunk chunk = sizeof ce ty.
Proof. intros * A. destruct ty as [ | [] [] ? | ? ? | [] ? | ? ? | ? ? ? | ? ? ? | ? ? | ? ? ]; inv A; reflexivity. Qed.

Lemma width_of: forall ty sz sg pos w, width ce ty (Bits sz sg pos w) = size_chunk (chunk_for_carrier sz).
Proof. reflexivity. Qed.

(** An assignment only changes these bytes. *)

Lemma assign_other: forall ty m b o bf v m', assign_loc ce ty m b o bf v m' ->
  Mem.nextblock m' = Mem.nextblock m /\ forall chunk b' o', b' <> b \/ o' + size_chunk chunk <= Ptrofs.unsigned o \/ Ptrofs.unsigned o + width ce ty bf <= o' ->
    Mem.load chunk m' b' o' = Mem.load chunk m b' o'.
Proof.
  intros * A. inv A; [ | | match goal with X: store_bitfield _ _ _ _ _ _ _ _ _ _ |- _ => inv X end];
  try (match goal with X: Mem.storev _ _ _ _ = _ |- _ => simpl in X; destruct (zle _ _); try discriminate X; rename X into ST end;
       split; [eapply Mem.nextblock_store; eauto | intros * D; eapply Mem.load_store_other; eauto; rewrite ?width_of in D; simpl in D; rewrite <- ?(size_width _ _ H) in D; tauto]; fail).
  split; [eapply Mem.nextblock_storebytes; eauto | intros * D]. eapply Mem.load_storebytes_other; eauto.
  match goal with X: Mem.loadbytes _ _ _ _ = _ |- _ => apply Mem.loadbytes_length in X; rewrite X end.
  pose proof (sizeof_pos ce ty). rewrite Z2Nat.id by lia. simpl in D. tauto.
Qed.

Lemma stays_perm: forall (P: block -> Prop) m m', (forall b o, P b -> Mem.perm m' b o Cur Nonempty <-> Mem.perm m b o Cur Nonempty) -> stays P m m'.
Proof.
  intros * H b o PB. specialize (H b o PB). unfold Mem.valid_pointer. destruct (Mem.perm_dec m' b o Cur Nonempty), (Mem.perm_dec m b o Cur Nonempty); simpl; tauto.
Qed.

Lemma stays_assign: forall P ty m b o bf v m', assign_loc ce ty m b o bf v m' -> stays P m m'.
Proof. intros * A. apply stays_perm. intros b' o' _. apply (Provenance.assign_perm _ _ _ _ _ _ _ _ A). Qed.

(** What is read from a bit-field only depends on its own bits. *)

Lemma extract_same: forall sz sg pos w x y, 0 <= pos -> 0 < w -> pos + w <= Int.zwordsize -> (forall i, pos <= i < pos + w -> Int.testbit x i = Int.testbit y i) ->
  bitfield_extract sz sg pos w x = bitfield_extract sz sg pos w y.
Proof.
  intros * P W L H. unfold bitfield_extract, first_bit. change Archi.big_endian with false. cbv iota.
  destruct (_ || _); apply Int.same_bits_eq; intros i I; rewrite ?Int.bits_unsigned_bitfield_extract, ?Int.bits_signed_bitfield_extract by lia;
  destruct (zlt i w); auto; apply H; lia.
Qed.

(** What the bytes hold after [n] was stored in the bits from [pos] on. *)

Lemma carrier_bits: forall sz pos w c n, 0 <= pos -> 0 < w -> pos + w <= bitsize_carrier sz ->
  exists x, Val.load_result (chunk_for_carrier sz) (Vint (Int.bitfield_insert (first_bit sz pos w) w c n)) = Vint x
  /\ forall i, 0 <= i < bitsize_carrier sz -> Int.testbit x i = if zle pos i && zlt i (pos + w) then Int.testbit n (i - pos) else Int.testbit c i.
Proof.
  intros * P W L. unfold first_bit. change Archi.big_endian with false. cbv iota. change Int.zwordsize with 32 in *.
  destruct sz; simpl in L |- *; (eexists; split; [reflexivity | ]); intros i I; rewrite ?Int.bits_zero_ext by lia; rewrite ?zlt_true by lia;
  apply Int.bits_bitfield_insert; change Int.zwordsize with 32; lia.
Qed.

Lemma carrier_size: forall sz, bitsize_carrier sz <= Int.zwordsize.
Proof. destruct sz; discriminate. Qed.

(** The number that was stored, cut to the size of the bit-field. *)

Lemma extract_stored: forall sz sg pos w c n x, 0 <= pos -> 0 < w -> pos + w <= bitsize_carrier sz ->
  Val.load_result (chunk_for_carrier sz) (Vint (Int.bitfield_insert (first_bit sz pos w) w c n)) = Vint x ->
  bitfield_extract sz sg pos w x = bitfield_normalize sz sg w n.
Proof.
  intros * P W L E. destruct (carrier_bits sz pos w c n P W L) as (y & E1 & B). rewrite E in E1. inv E1. pose proof (carrier_size sz).
  unfold bitfield_extract, bitfield_normalize, first_bit. change Archi.big_endian with false. cbv iota.
  assert (IN: forall i, 0 <= i < w -> Int.testbit y (i + pos) = Int.testbit n i).
  { intros i I. rewrite B by lia. unfold proj_sumbool. rewrite zle_true, zlt_true by lia. simpl. f_equal. lia. }
  destruct (_ || _); apply Int.same_bits_eq; intros i I.
- rewrite Int.bits_unsigned_bitfield_extract, Int.bits_zero_ext by lia. destruct (zlt i w); auto. apply IN. lia.
- rewrite Int.bits_signed_bitfield_extract, Int.bits_sign_ext by lia. destruct (zlt i w); apply IN; lia.
Qed.

(** Another bit-field in the same bytes stays the same. *)

Lemma extract_other: forall sz sg pos w pos' w' c n x, 0 <= pos -> 0 < w -> pos + w <= bitsize_carrier sz -> 0 <= pos' -> 0 < w' -> pos' + w' <= bitsize_carrier sz ->
  pos + w <= pos' \/ pos' + w' <= pos ->
  Val.load_result (chunk_for_carrier sz) (Vint (Int.bitfield_insert (first_bit sz pos w) w c n)) = Vint x ->
  bitfield_extract sz sg pos' w' x = bitfield_extract sz sg pos' w' c.
Proof.
  intros * P W L P' W' L' A E. destruct (carrier_bits sz pos w c n P W L) as (y & E1 & B). rewrite E in E1. inv E1. pose proof (carrier_size sz).
  apply extract_same; try lia. intros i I. rewrite B by lia. unfold proj_sumbool. destruct (zle pos i); simpl; auto. rewrite zlt_false by lia. reflexivity.
Qed.

(** Where the place [a] is. *)

Definition root_at (le: temp_env) (m: Mem.mem) (v: bool) (r: expr) (b: block) (o: ptrofs) : Prop :=
  match v, r with
  | true, Evar x _ => o = Ptrofs.zero /\ ((exists ty, e!x = Some (b, ty)) \/ (e!x = None /\ Genv.find_symbol ge x = Some b))
  | true, _ => False
  | false, _ => Loose.eval_expr ge e le m r (Vptr b o)
  end.

Definition root_still (le: temp_env) (P: block -> Prop) (m: Mem.mem) (v: bool) (r: expr) (b: block) (o: ptrofs) : Prop :=
  match v, r with
  | true, Evar x _ => o = Ptrofs.zero /\ ((exists ty, e!x = Some (b, ty)) \/ (e!x = None /\ Genv.find_symbol ge x = Some b))
  | true, _ => False
  | false, _ => still le P m r (Vptr b o)
  end.

Lemma add_zero: forall o, o = Ptrofs.add o (Ptrofs.repr 0).
Proof. intros. symmetry. apply Ptrofs.add_zero. Qed.

Lemma add_twice: forall o d d', Ptrofs.add (Ptrofs.add o (Ptrofs.repr d)) (Ptrofs.repr d') = Ptrofs.add o (Ptrofs.repr (d + d')).
Proof.
  intros. rewrite Ptrofs.add_assoc. f_equal. rewrite Ptrofs.add_unsigned. apply Ptrofs.eqm_samerepr.
  apply Ptrofs.eqm_add; apply Ptrofs.eqm_sym, Ptrofs.eqm_unsigned_repr.
Qed.

Lemma copied_place: forall le m a id att v r d b o, spot ce a = Some (v, r, d, Full) -> typeof a = Tstruct id att -> Loose.eval_expr ge e le m a (Vptr b o) ->
  exists bf, Loose.eval_lvalue ge e le m a b o bf.
Proof.
  intros * SP T E. inv E; try discriminate SP.
- match goal with D: deref_loc _ _ _ _ _ _ |- _ => rewrite T in D; inv D end; try discriminate; eauto. match goal with X: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv X end.
- cbn [typeof] in T. subst. match goal with X: fits_type _ _ |- _ => destruct X as (chunk & X & _); discriminate X end.
Qed.

Lemma spot_at: forall le m a v r d bf, spot ce a = Some (v, r, d, bf) -> forall b o bf', Loose.eval_lvalue ge e le m a b o bf' ->
  bf' = bf /\ exists o0, root_at le m v r b o0 /\ o = Ptrofs.add o0 (Ptrofs.repr d).
Proof.
  intros le m. induction a; intros * SP; cbn [spot] in SP; try discriminate SP; intros * E.
- inv SP. inv E; (split; [reflexivity | ]); exists Ptrofs.zero; simpl; eauto 7.
- inv SP. inv E. split; [reflexivity | ]. exists o. split; [assumption | apply add_zero].
- destruct (spot ce a) as [[[[v0 r0] d0] [ | ]] | ] eqn:S0; try discriminate SP. destruct (typeof a) eqn:T; try discriminate SP.
  destruct (ce!i0) as [co | ] eqn:CO; try discriminate SP. destruct (field_offset ce i (co_members co)) as [[d' bf0] | ] eqn:FO; inv SP.
  inv E; try congruence. match goal with X: typeof a = Tstruct _ _ |- _ => rewrite T in X; inv X end.
  match goal with X: Loose.eval_expr _ _ _ _ _ _ |- _ => destruct (copied_place _ _ _ _ _ _ _ _ _ _ S0 T X) as (bf1 & X1) end.
  destruct (IHa _ _ _ _ eq_refl _ _ _ X1) as (_ & o1 & R1 & ->). split; [congruence | ]. exists o1. split; auto. rewrite add_twice. congruence.
Qed.

Lemma spot_stands: forall le P m a v r d bf, spot ce a = Some (v, r, d, bf) -> forall b o bf', stands le P m a b o bf' ->
  bf' = bf /\ exists o0, root_still le P m v r b o0 /\ o = Ptrofs.add o0 (Ptrofs.repr d).
Proof.
  intros le P m. induction a; intros * SP; cbn [spot] in SP; try discriminate SP; intros * E.
- inv SP. inv E; (split; [reflexivity | ]); exists Ptrofs.zero; simpl; eauto 7.
- inv SP. inv E. split; [reflexivity | ]. exists o. split; [assumption | apply add_zero].
- destruct (spot ce a) as [[[[v0 r0] d0] [ | ]] | ] eqn:S0; try discriminate SP. destruct (typeof a) eqn:T; try discriminate SP.
  destruct (ce!i0) as [co | ] eqn:CO; try discriminate SP. destruct (field_offset ce i (co_members co)) as [[d' bf0] | ] eqn:FO; inv SP.
  inv E; try congruence. match goal with X: typeof a = Tstruct _ _ |- _ => rewrite T in X; inv X end.
  match goal with X: still _ _ _ _ _ |- _ => inversion X as [ | | | | | a9 b9 o9 bf9 v9 SD PB D]; subst; try discriminate S0 end.
  destruct (IHa _ _ _ _ eq_refl _ _ _ SD) as (-> & o2 & R1 & ->). rewrite T in D.
  pose proof (D _ (deref_loc_copy (Tstruct id att) m b9 (Ptrofs.add o2 (Ptrofs.repr d0)) eq_refl)) as Z. inv Z.
  split; [congruence | ]. exists o2. split; auto. rewrite add_twice. congruence.
Qed.

Lemma far: forall o d d' w w', 0 <= d -> 0 <= d' -> 0 < w -> 0 < w' -> d + w <= Ptrofs.modulus -> d' + w' <= Ptrofs.modulus -> d + w <= d' ->
  let x := Ptrofs.unsigned (Ptrofs.add o (Ptrofs.repr d)) in let y := Ptrofs.unsigned (Ptrofs.add o (Ptrofs.repr d')) in
  x + w <= y \/ y + w' <= x.
Proof.
  intros. subst x y. rewrite !Ptrofs.add_unsigned, !Ptrofs.unsigned_repr_eq.
  pose proof (Ptrofs.unsigned_range o) as RO. set (z := Ptrofs.unsigned o) in *. clearbody z. pose proof Ptrofs.modulus_pos as MP.
  rewrite (Z.mod_small d), (Z.mod_small d') by lia. set (M := Ptrofs.modulus) in *. clearbody M.
  assert (X: forall t, 0 <= t < 2 * M -> t mod M = t \/ t mod M = t - M /\ M <= t).
  { intros t T. destruct (zlt t M); [left; apply Z.mod_small; lia | right; split; [ | lia]].
    symmetry. apply Z.mod_unique with (q := 1); lia. }
  destruct (X (z + d)) as [-> | [-> ?]]; [lia | | ]; destruct (X (z + d')) as [-> | [-> ?]]; lia.
Qed.

(** Two places after the same root are in the same block only if they start at the same address. *)

Lemma same_root: forall le P m a' v r d' bf1' b o1 b' o2, spot ce a' = Some (v, r, d', bf1') -> followed a' = true -> root_at le m v r b o1 -> root_still le P m v r b' o2 ->
  b' = b /\ o2 = o1 \/ b' <> b.
Proof.
  intros * S2 F R1 R2.
  destruct v; simpl in *.
- destruct r; try contradiction. destruct R1 as [-> R1], R2 as [-> R2]. left. split; auto. destruct R1 as [(ty1 & R1) | [N R1]], R2 as [(ty2 & R2) | [N' R2]]; congruence.
- assert (Fr: followed r = true).
  { clear - S2 F. revert r d' bf1' S2. induction a'; intros; simpl in S2, F; try discriminate; [inv S2; destruct r; auto; discriminate F | ].
    destruct (spot ce a') as [[[[? ?] ?] []] | ]; try discriminate. destruct (typeof a'); try discriminate. destruct (ce!i0); try discriminate.
    destruct (field_offset _ _ _) as [[? ?] | ]; inv S2. eauto. }
  pose proof (proj1 (still_one le P m r Fr) _ _ R2 R1) as Z. inv Z. auto.
Qed.

Variable vs: list ident.
Hypothesis LOCAL: forall x b ty, e!x = Some (b, ty) -> listed x vs = true.

Lemma misses_right: forall le P m a a' b o bf b' o' bf', misses ce vs a a' = true -> followed a' = true ->
  Loose.eval_lvalue ge e le m a b o bf -> stands le P m a' b' o' bf' -> 0 < width ce (typeof a') bf' ->
  b' <> b \/ Ptrofs.unsigned o' + width ce (typeof a') bf' <= Ptrofs.unsigned o \/ Ptrofs.unsigned o + width ce (typeof a) bf <= Ptrofs.unsigned o'.
Proof.
  unfold misses. intros * M F E ST W'. destruct (spot ce a) as [[[[v r] d] bf1] | ] eqn:S1; try discriminate M. destruct (spot ce a') as [[[[v' r'] d'] bf1'] | ] eqn:S2; try discriminate M.
  destruct (spot_at _ _ _ _ _ _ _ S1 _ _ _ E) as (-> & o1 & R1 & ->). destruct (spot_stands _ _ _ _ _ _ _ _ S2 _ _ _ ST) as (-> & o2 & R2 & ->).
  destruct (Bool.eqb v v' && proj_sumbool (expr_eq r r')) eqn:Q.
- apply andb_true_iff in Q. destruct Q as [Q1 Q2]. apply eqb_prop in Q1. apply proj_sumbool_true in Q2. subst v' r'.
  repeat (match type of M with _ && _ = true => apply andb_true_iff in M; destruct M as [M ?] end).
  repeat match goal with X: (_ <=? _) = true |- _ => apply Z.leb_le in X | X: (_ <? _) = true |- _ => apply Z.ltb_lt in X; rename X into W end.
  pose proof (same_root _ _ _ _ _ _ _ _ _ _ _ _ S2 F R1 R2) as Z.
  destruct Z as [[-> ->] | Z]; [ | auto].
  match goal with X: _ || _ = true |- _ => apply orb_true_iff in X; destruct X as [X | X]; apply Z.leb_le in X end;
  [pose proof (far o1 d d' _ _ ltac:(assumption) ltac:(assumption) W W' ltac:(assumption) ltac:(assumption) ltac:(assumption)) as K
  | pose proof (far o1 d' d _ _ ltac:(assumption) ltac:(assumption) W' W ltac:(assumption) ltac:(assumption) ltac:(assumption)) as K]; cbv zeta in K; tauto.
- destruct v; try discriminate M. destruct r; try discriminate M. destruct v'; try discriminate M. destruct r'; try discriminate M.
  apply andb_true_iff in M. destruct M as [M N2]. apply andb_true_iff in M. destruct M as [M N1].
  apply negb_true_iff in M, N1, N2. apply Pos.eqb_neq in M. simpl in R1, R2.
  destruct R1 as [-> [(ty1 & R1) | [N R1]]]; [apply LOCAL in R1; congruence | ]. destruct R2 as [-> [(ty2 & R2) | [N' R2]]]; [apply LOCAL in R2; congruence | ].
  left. intros ->. apply M. eapply Genv.genv_vars_inj; eauto.
Qed.

(** The number that is written back is the one that could be read. *)

Lemma number_settled: forall sz m b o c v m', carrier_in (chunk_for_carrier sz) m (Vptr b o) c -> Mem.storev (chunk_for_carrier sz) m (Vptr b o) v = Some m' ->
  Mem.load (chunk_for_carrier sz) m b (Ptrofs.unsigned o) <> Some Vundef -> Mem.loadv (chunk_for_carrier sz) m (Vptr b o) = Some (Vint c).
Proof.
  intros * N SV U. inversion N as [addr c1 L | b1 o1 old new c1 LB F D]; subst; auto. simpl in *. destruct (zle _ _); try discriminate SV.
  destruct (Mem.valid_access_load m (chunk_for_carrier sz) b (Ptrofs.unsigned o)) as [w L].
  { eapply Mem.valid_access_implies; [eapply Mem.store_valid_access_3; eauto | constructor]. }
  destruct (Mem.load_loadbytes _ _ _ _ _ L) as (old' & LB' & W). rewrite LB in LB'. inv LB'. rewrite L in U |- *. f_equal. rewrite <- D.
  assert (X: old' = map Byte new); [ | rewrite X; reflexivity].
  destruct (proj_bytes old') as [bl | ] eqn:PB; [ | exfalso; apply U; unfold decode_val; rewrite PB; destruct sz; reflexivity].
  clear - F PB. revert bl PB. induction F; intros; simpl in *; auto. destruct H; try discriminate PB. destruct (proj_bytes al); try discriminate PB. f_equal. eauto.
Qed.

(** A bit-field after an assignment to another one. *)

Lemma other_bits_right: forall le P m a c b o bf v m' b' o' bf' w, other_bits ce a c = true -> followed c = true ->
  Loose.eval_lvalue ge e le m a b o bf -> assign_loc ce (typeof a) m b o bf v m' -> stands le P m c b' o' bf' -> (in_memory (typeof c) = true -> settled m b' o' bf') -> deref_loc (typeof c) m' b' o' bf' w -> deref_loc (typeof c) m b' o' bf' w.
Proof.
  unfold other_bits. intros * M F E AS ST SE D. destruct (spot ce a) as [[[[v0 r] d] [ | sz sg pos w0]] | ] eqn:S1; try discriminate M.
  destruct (spot ce c) as [[[[v' r'] d'] [ | sz' sg' pos' w']] | ] eqn:S2; try discriminate M.
  destruct (spot_at _ _ _ _ _ _ _ S1 _ _ _ E) as (-> & o1 & R1 & ->). destruct (spot_stands _ _ _ _ _ _ _ _ S2 _ _ _ ST) as (-> & o2 & R2 & ->).
  rewrite !andb_true_iff in M. destruct M as ((((M1 & M2) & M3) & M4) & M5). apply eqb_prop in M1. apply proj_sumbool_true in M2, M4. apply Z.eqb_eq in M3. subst v' r' d' sz'.
  destruct (same_root _ _ _ _ _ _ _ _ _ _ _ _ S2 F R1 R2) as [[-> ->] | NE].
  2: { eapply deref_same; [exact D | ]. intros. rewrite <- (proj2 (assign_other _ _ _ _ _ _ _ AS)); auto. }
  inv AS. match goal with X: store_bitfield _ _ _ _ _ _ _ _ _ _ |- _ => inv X end. inv D. match goal with X: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv X end.
  match goal with X: Mem.storev _ _ _ _ = _, Y: Mem.loadv _ m' _ = _, Z: carrier_in _ m _ _ |- _ => rename X into SV; rename Y into LV; rename Z into LO end.
  assert (T: in_memory (typeof c) = true).
  { match goal with X: Tint _ _ _ = typeof c |- _ => rewrite <- X end. clear. destruct sz; try reflexivity; match goal with |- context [Tint _ ?s _] => destruct s; reflexivity | |- context [Tint _ (if ?b then _ else ?s) _] => destruct b, s; reflexivity end. }
  apply (number_settled _ _ _ _ _ _ _ LO SV) in SE; auto. clear LO. rename SE into LO.
  assert (LR: Val.load_result (chunk_for_carrier sz) (Vint (Int.bitfield_insert (first_bit sz pos w0) w0 c0 n)) = Vint c1).
  { simpl in SV, LV. destruct (zle _ _); try discriminate SV. apply Mem.load_store_same in SV. congruence. }
  apply deref_loc_bitfield. rewrite (extract_other sz sg' pos w0 pos' w' c0 n c1); auto; try lia.
  econstructor; eauto.
Qed.

Lemma other_bits_settled: forall le P m a c b o bf v m' b' o' bf', other_bits ce a c = true -> followed c = true ->
  Loose.eval_lvalue ge e le m a b o bf -> assign_loc ce (typeof a) m b o bf v m' -> stands le P m c b' o' bf' -> settled m b' o' bf' -> settled m' b' o' bf'.
Proof.
  unfold other_bits. intros * M F E AS ST SE. destruct (spot ce a) as [[[[v0 r] d] [ | sz sg pos w0]] | ] eqn:S1; try discriminate M.
  destruct (spot ce c) as [[[[v' r'] d'] [ | sz' sg' pos' w']] | ] eqn:S2; try discriminate M.
  destruct (spot_at _ _ _ _ _ _ _ S1 _ _ _ E) as (-> & o1 & R1 & ->). destruct (spot_stands _ _ _ _ _ _ _ _ S2 _ _ _ ST) as (-> & o2 & R2 & ->).
  rewrite !andb_true_iff in M. destruct M as ((((M1 & M2) & M3) & M4) & M5). apply eqb_prop in M1. apply proj_sumbool_true in M2, M4. apply Z.eqb_eq in M3. subst v' r' d' sz'.
  destruct (same_root _ _ _ _ _ _ _ _ _ _ _ _ S2 F R1 R2) as [[-> ->] | NE].
  2: { simpl in *. rewrite (proj2 (assign_other _ _ _ _ _ _ _ AS)); auto. }
  inv AS. match goal with X: store_bitfield _ _ _ _ _ _ _ _ _ _ |- _ => inv X end.
  match goal with X: Mem.storev _ _ _ _ = _ |- _ => rename X into SV end.
  simpl in SV |- *. destruct (zle _ _); try discriminate SV. apply Mem.load_store_same in SV. rewrite SV. destruct sz; discriminate.
Qed.

Lemma still_assigned: forall le P m a b o bf v m', Loose.eval_lvalue ge e le m a b o bf -> assign_loc ce (typeof a) m b o bf v m' ->
  forall c, misses_all ce vs a c = true -> followed c = true ->
  (forall w, still le P m c w -> still le P m' c w) /\ (forall b' o' bf', stands le P m c b' o' bf' -> stands le P m' c b' o' bf').
Proof.
  intros * E AS. destruct (assign_other _ _ _ _ _ _ _ AS) as [_ OT]. pose proof (stays_assign P _ _ _ _ _ _ _ AS) as SA.
  assert (UP: forall c, (negb (in_memory (typeof c)) || negb (in_place c) || misses ce vs a c || other_bits ce a c) = true -> followed c = true -> in_place c = true ->
    (forall b' o' bf', stands le P m c b' o' bf' -> stands le P m' c b' o' bf') -> forall w, still le P m c w -> still le P m' c w).
  { intros c M F N H w ST. inv ST; try discriminate N.
    assert (LDS: in_memory (typeof c) = true -> forall chunk v1, other_bits ce a c = false -> size_chunk chunk = width ce (typeof c) bf0 -> Mem.load chunk m' b0 (Ptrofs.unsigned o0) = Some v1 -> Mem.load chunk m b0 (Ptrofs.unsigned o0) = Some v1). 
    { intros IM chunk v1 OB SZ LD. rewrite <- LD. symmetry. apply OT. rewrite OB, orb_false_r, IM, N in M. cbn [negb orb] in M. rewrite SZ.
      match goal with X: stands _ _ _ _ _ _ _ |- _ => pose proof (misses_right _ _ _ _ _ _ _ _ _ _ _ M F E X) as K end;
      apply K; rewrite <- SZ; pose proof (size_chunk_pos chunk); lia. }
    econstructor; eauto.
    { intros IM. destruct (H1 IM) as [PB SE]. split; auto. destruct bf0 as [ | sz sg pos w0]; simpl; auto. intros X.
      destruct (other_bits ce a c) eqn:OB; [ | apply SE; apply LDS; auto].
      match goal with Y: stands _ _ _ _ _ _ _ |- _ => exact (other_bits_settled _ _ _ _ _ _ _ _ _ _ _ _ _ OB F E AS Y SE X) end. }
    intros w1 D. apply H2.
    destruct (other_bits ce a c) eqn:OB; [eapply other_bits_right; try eassumption; intros IM; apply (H1 IM) | ]. eapply deref_same; [exact D | ]. eauto. }
  induction c; intros M F; simpl in F; try discriminate F; cbn [misses_all] in M; apply andb_true_iff in M; destruct M as [M1 M2];
  try (split; intros * X; inv X; [constructor; auto | match goal with X: stands _ _ _ _ _ _ _ |- _ => inv X end]; fail).
- assert (Q: forall b' o' bf', stands le P m (Evar i t) b' o' bf' -> stands le P m' (Evar i t) b' o' bf') by (intros * X; inv X; constructor; auto).
  split; [apply UP; auto | exact Q].
- assert (F': followed c = true) by (destruct c; auto; discriminate F).
  destruct (IHc M2 F') as [IH _]. assert (Q: forall b' o' bf', stands le P m (Ederef c t) b' o' bf' -> stands le P m' (Ederef c t) b' o' bf') by (intros * X; inv X; constructor; auto).
  split; [apply UP; auto | exact Q].
- apply andb_true_iff in F. destruct F as [F1 F2]. apply andb_true_iff in M2. destruct M2 as [M2 M3].
  destruct (IHc1 M2 F1) as [IH1 _]. destruct (IHc2 M3 F2) as [IH2 _].
  split; intros * X; inv X; [eapply still_sum; eauto; eapply result_stays; [left; exact SA | | ]; eauto | match goal with X: stands _ _ _ _ _ _ _ |- _ => inv X end].
- apply andb_true_iff in F. destruct F as [F U]. destruct (IHc M2 F) as [IH _].
  split; intros * X; inv X; [eapply still_cast; eauto; erewrite unlimited_cast; eauto | match goal with X: stands _ _ _ _ _ _ _ |- _ => inv X end].
- destruct (IHc M2 F) as [IH _]. assert (Q: forall b' o' bf', stands le P m (Efield c i t) b' o' bf' -> stands le P m' (Efield c i t) b' o' bf').
  { intros * X; inv X; [eapply stands_struct | eapply stands_union]; eauto. }
  split; [apply UP; auto | exact Q].
Qed.

(** ** Memory of the function itself *)

Variable A: ids.

Lemma mine_right: forall l Q le m, (forall x v, mem x A = true -> le!x = Some v -> into Q v) ->
  (forall x, listed x l = true -> exists b ty, e!x = Some (b, ty) /\ Q b) ->
  forall a, (forall v, mine A l false a = true -> Loose.eval_expr ge e le m a v -> into Q v)
    /\ (forall b o bf, mine A l true a = true -> Loose.eval_lvalue ge e le m a b o bf -> Q b).
Proof.
  intros * TA VA.
  assert (AR: forall a v, is_array (typeof a) = true -> match a with Evar _ _ | Ederef _ _ | Efield _ _ _ => True | _ => False end -> Loose.eval_expr ge e le m a v ->
     exists b o bf, Loose.eval_lvalue ge e le m a b o bf /\ v = Vptr b o).
  { intros a v AR N E. inv E; try contradiction.
    - match goal with D: deref_loc _ _ _ _ _ _ |- _ => destruct (typeof a); try discriminate AR; inv D end; try discriminate; eauto 6.
      match goal with X: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv X end.
    - simpl in AR. destruct ty; try discriminate AR. match goal with X: fits_type _ _ |- _ => destruct X as (chunk & X & _); discriminate X end. }
  assert (CP: forall a b o, (exists id att, typeof a = Tstruct id att) \/ (exists id att, typeof a = Tunion id att) -> mine A l true a = true -> Loose.eval_expr ge e le m a (Vptr b o) ->
     exists bf, Loose.eval_lvalue ge e le m a b o bf).
  { intros a b o T M E. assert (AC: access_mode (typeof a) = By_copy) by (destruct T as [(? & ? & ->) | (? & ? & ->)]; reflexivity).
    inv E; try discriminate M; try (destruct op; discriminate M).
    - match goal with D: deref_loc _ _ _ _ _ _ |- _ => inv D end; try congruence; eauto.
      destruct (typeof a); try discriminate AC; match goal with X: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv X end.
    - simpl in AC. match goal with X: fits_type _ _ |- _ => destruct X as (chunk & X & _); congruence end. }
  assert (AL: forall a v ty, typeof a = ty -> is_array ty = true -> match a with Evar _ _ | Ederef _ _ | Efield _ _ _ => True | _ => False end ->
     (forall b o bf, Loose.eval_lvalue ge e le m a b o bf -> Q b) -> Loose.eval_expr ge e le m a v -> into Q v).
  { intros a v ty <- AY N H E. destruct (AR _ _ AY N E) as (b1 & o1 & bf1 & E1 & ->). simpl. eauto. }
  induction a; cbn [mine negb orb andb]; try (split; intros * M E; discriminate M).
- split; intros * M E; [ | inv E]. inv E; [exact Logic.I | match goal with X: Loose.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
- split; intros * M E; [ | inv E]. inv E; [exact Logic.I | match goal with X: Loose.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
- assert (L: forall b o bf, listed i l = true -> Loose.eval_lvalue ge e le m (Evar i t) b o bf -> Q b).
  { intros * M E. destruct (VA _ M) as (b2 & ty2 & X1 & X2). inv E; congruence. }
  split; intros * M E; [ | eauto]. apply andb_true_iff in M. destruct M as [AY M]. match type of E with Loose.eval_expr _ _ _ _ ?x _ => refine (AL x v t eq_refl AY Logic.I _ E) end; eauto.
- split; intros * M E; [ | discriminate M]. inv E; [eauto | match goal with X: Loose.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
- destruct IHa as [IH _]. assert (L: forall b o bf, mine A l false a = true -> Loose.eval_lvalue ge e le m (Ederef a t) b o bf -> Q b).
  { intros * M E. inv E. match goal with X: Loose.eval_expr _ _ _ _ _ _ |- _ => exact (IH _ M X) end. }
  split; intros * M E; [ | eauto]. apply andb_true_iff in M. destruct M as [AY M]. match type of E with Loose.eval_expr _ _ _ _ ?x _ => refine (AL x v t eq_refl AY Logic.I _ E) end; eauto.
- destruct IHa1 as [IH _]. destruct b; try (split; intros * M E; discriminate M). split; intros * M E; [ | discriminate M].
  assert (C: (exists sz sg, classify_add (typeof a1) (typeof a2) = add_case_pi sz sg) \/ exists sz, classify_add (typeof a1) (typeof a2) = add_case_pl sz) by (destruct (classify_add _ _); try discriminate M; eauto).
  assert (M1: mine A l false a1 = true) by (destruct (classify_add _ _); try discriminate M; auto).
  destruct v; try exact Logic.I. inv E; [ | match goal with X: Loose.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end | ].
  + match goal with X: sem_binary_operation _ _ _ _ _ _ _ = _ |- _ => cbn [sem_binary_operation] in X; unfold sem_add in X; rename X into U end.
    match goal with X: Loose.eval_expr _ _ _ _ a1 _ |- _ => pose proof (IH _ M1 X) as K end.
    destruct C as [(sz & sg & C) | (sz & C)]; rewrite C in U; [unfold sem_add_ptr_int in U | unfold sem_add_ptr_long in U];
    change Archi.ptr64 with true in U; destruct v1; try discriminate U; destruct v2; try discriminate U; inv U; exact K.
  + match goal with X: any_answer _ _ _ _ _ _ |- _ => destruct (answer_ptr _ _ _ _ _ _ _ X) as (o1 & J) end.
    unfold sources in J. destruct C as [(sz & sg & C) | (sz & C)]; rewrite C in J; destruct J as [-> | []];
    match goal with X: Loose.eval_expr _ _ _ _ a1 _ |- _ => exact (IH _ M1 X) end.
- destruct IHa as [IH _]. split; intros * M E; [ | discriminate M]. destruct v; try exact Logic.I.
  inv E; [ | match goal with X: Loose.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
  match goal with X: sem_cast _ _ _ _ = _ |- _ => apply Provenance.cast_ptr in X; subst end.
  match goal with X: Loose.eval_expr _ _ _ _ _ _ |- _ => exact (IH _ M X) end.
- destruct IHa as [_ IH]. assert (L: forall b o bf, mine A l true a = true -> Loose.eval_lvalue ge e le m (Efield a i t) b o bf -> Q b).
  { intros * M E. inv E; match goal with X: Loose.eval_expr _ _ _ _ _ _ |- _ => apply CP in X; eauto; destruct X as (bf1 & X); eauto end. }
  split; intros * M E; [ | eauto]. apply andb_true_iff in M. destruct M as [AY M]. match type of E with Loose.eval_expr _ _ _ _ ?x _ => refine (AL x v t eq_refl AY Logic.I _ E) end; eauto.
Qed.


End STILL.

(** ** New variables *)

Lemma among_in: forall a l, among a l = true <-> In a l.
Proof.
  intros. unfold among. rewrite existsb_exists. split; [intros (b & I & E); destruct (expr_eq a b); [subst; auto | discriminate] | intros I].
  exists a. split; auto. destruct (expr_eq a a); congruence.
Qed.

Lemma listed_in: forall x l, listed x l = true <-> In x l.
Proof.
  intros. unfold listed. rewrite existsb_exists. split; [intros (y & I & E); apply Pos.eqb_eq in E; subst; auto | intros I; exists x; split; auto; apply Pos.eqb_refl].
Qed.

(** The variables of two slots are different. *)

Definition numbered (first: ident) (x: slot) : Prop :=
  exists j, (first < j)%positive /\ value x = (j~0~0)%positive /\ held x = (j~0~1)%positive /\ apart x = (j~1~0)%positive /\ seen x = (j~1~1)%positive.

Lemma slots_numbered: forall l i first, (first < i)%positive -> forall x, In x (slots i l) ->
  numbered first x /\ (i~0~1 <= held x)%positive /\ In (source x) l.
Proof.
  induction l as [ | a l IH]; intros i first F x I; [destruct I | ]; destruct I as [<- | I].
- split; [exists i; auto | ]. split; [apply Pos.le_refl | left; auto].
- apply (IH (Pos.succ i) first) in I; [ | lia]. destruct I as (N & H & J). split; auto. split; [lia | right; auto].
Qed.

Lemma slots_apart: forall l i, NoDup l -> forall x y, In x (slots i l) -> In y (slots i l) -> held x = held y \/ source x = source y -> x = y.
Proof.
  induction l as [ | a l IH]; intros i ND x y I J E; [destruct I | ]. inv ND.
  destruct I as [<- | I]; destruct J as [<- | J]; auto.
- exfalso. destruct (slots_numbered l (Pos.succ i) 1%positive ltac:(lia) _ J) as (_ & H & K). simpl in E. destruct E as [E | E]; [lia | congruence].
- exfalso. destruct (slots_numbered l (Pos.succ i) 1%positive ltac:(lia) _ I) as (_ & H & K). simpl in E. destruct E as [E | E]; [lia | congruence].
- eapply IH; eauto.
Qed.

(** ** What is saved of a value *)

(** Of the value [v], [u] is saved: [v] itself, or, if [v] is a pointer, whether it is [NULL]. *)

Definition shown (ty: type) (v u: val) : Prop := if whole ty then u = v else exists b, tells v b /\ u = Val.of_bool (negb b).

Definition reading (a: expr) : Prop := loads a = true \/ points a = true \/ compares_two a = true.

Lemma compares_two_is: forall a, compares_two a = true -> exists op b c, a = Ebinop op b c flag /\ comparing op = true /\ opposite op = None
  /\ is_address (typeof b) = true /\ is_address (typeof c) = true /\ followed a = true.
Proof.
  intros a H. destruct a; try discriminate H. unfold compares_two in H. rewrite !andb_true_iff in H. destruct H as [[[[[[[C O] T1] T2] _] _] F] FL].
  unfold is_flag in FL. destruct (type_eq t flag) as [-> | ]; [ | discriminate FL]. destruct (opposite b) eqn:OP; [discriminate O | ]. exists b, a1, a2. auto 6.
Qed.

Lemma reading_followed: forall a, reading a -> followed a = true.
Proof.
  unfold loads, points. intros a [H | [H | H]]; [ | | destruct (compares_two_is _ H) as (? & ? & ? & _ & _ & _ & _ & _ & F); exact F];
  apply andb_true_iff in H; destruct H as [H _]; apply andb_true_iff in H; tauto.
Qed.

Lemma compares_whole: forall a, compares_two a = true -> whole (typeof a) = true.
Proof. intros a H. destruct (compares_two_is _ H) as (? & ? & ? & -> & _). reflexivity. Qed.

Lemma loads_whole: forall a, loads a = true -> whole (typeof a) = true.
Proof. intros a H. destruct a; try discriminate H; apply andb_true_iff in H; tauto. Qed.

Lemma points_type: forall a, points a = true -> exists ty att, typeof a = Tpointer ty att.
Proof. intros a H. destruct a; try discriminate H; apply andb_true_iff in H; destruct H as [_ H]; destruct (typeof _); try discriminate H; eauto. Qed.

Lemma points_whole: forall a, points a = true -> whole (typeof a) = false /\ scalar (typeof a) = true.
Proof. intros a H. destruct (points_type _ H) as (ty & att & ->). split; reflexivity. Qed.

Lemma shown_one: forall ty v u u', shown ty v u -> shown ty v u' -> u' = u.
Proof.
  unfold shown. intros * H H'. destruct (whole ty); [congruence | ]. destruct H as (b & T & ->), H' as (b' & T' & ->). rewrite (says_tells _ _ _ (tells_says _ _ T) T'). reflexivity.
Qed.

Lemma tells_or_not: forall v, (exists b, tells v b) \/ (forall b, ~ tells v b).
Proof. destruct v; simpl; eauto; right; intros b []. Qed.

Lemma null_scalar: is_zero null = true /\ scalar (typeof null) = true.
Proof. split; reflexivity. Qed.

Lemma null_value: forall ge e le m, Clight.eval_expr ge e le m null (Vlong Int64.zero).
Proof. intros. econstructor; [constructor | reflexivity]. Qed.

Section TESTS.

Variables (ge: genv) (e: env) (le: temp_env) (m: Mem.mem).

(** Pointers are not made of 32 bits. *)

Lemma pointer_size: forall a v, points a = true -> Loose.eval_expr ge e le m a v -> forall n, v <> Vint n.
Proof.
  intros a v P E n ->. destruct (points_type _ P) as (ty & att & T). inv E; try discriminate P. rewrite T in *.
  match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end; try discriminate.
- match goal with X: access_mode _ = _ |- _ => inv X end. simpl in *. destruct (zle _ _); try discriminate.
  match goal with X: Mem.load _ _ _ _ = _ |- _ => apply Mem.load_type in X; exact X end.
- match goal with X: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv X end.
Qed.

(** The value of an expression that is followed is the value of one without operations that have no meaning. *)

Lemma shifted_to: forall a ty b o o', Clight.eval_expr ge e le m a (Vptr b o) -> Clight.eval_expr ge e le m (shifted a (Ptrofs.to_int64 (Ptrofs.sub o' o)) ty) (Vptr b o').
Proof.
  intros. unfold shifted. econstructor; [constructor; constructor; eauto | constructor | ].
  simpl. unfold sem_add, sem_add_ptr_long. simpl. rewrite Ptrofs.mul_commut, Ptrofs.mul_one, Ptrofs.of_int64_to_int64 by reflexivity.
  rewrite Ptrofs.sub_add_opp, (Ptrofs.add_commut o'), <- Ptrofs.add_assoc, Ptrofs.add_neg_zero, Ptrofs.add_zero_l. reflexivity.
Qed.

Lemma source_reads: forall op ty1 ty2 a1 a2 v1 v2 b o, In (Vptr b o) (sources op ty1 ty2 v1 v2) -> Clight.eval_expr ge e le m a1 v1 -> Clight.eval_expr ge e le m a2 v2 ->
  exists a, In a (sources op ty1 ty2 a1 a2) /\ Clight.eval_expr ge e le m a (Vptr b o).
Proof.
  intros * I E1 E2. unfold sources in *. destruct op; try contradiction; [destruct (classify_add _ _) | destruct (classify_sub _ _) | .. ]; simpl in *;
  repeat match goal with X: _ \/ _ |- _ => destruct X end; try contradiction; subst; eauto.
Qed.

Lemma loose_reads: forall a, followed a = true ->
  (forall v, Loose.eval_expr ge e le m a v -> exists a', reads ge e le m a a' /\ Clight.eval_expr ge e le m a' v)
  /\ (forall b o bf, Loose.eval_lvalue ge e le m a b o bf -> exists a', reads ge e le m a a' /\ Clight.eval_lvalue ge e le m a' b o bf).
Proof.
  assert (UP: forall a, followed a = true -> in_place a = true ->
    (forall b o bf, Loose.eval_lvalue ge e le m a b o bf -> exists a', reads ge e le m a a' /\ Clight.eval_lvalue ge e le m a' b o bf) ->
    forall v, Loose.eval_expr ge e le m a v -> exists a', reads ge e le m a a' /\ Clight.eval_expr ge e le m a' v).
  { intros a F N H v E. inv E; try discriminate F; try discriminate N.
    match goal with X: Loose.eval_lvalue _ _ _ _ _ _ _ _ |- _ => destruct (H _ _ _ X) as (a' & R & L) end. exists a'. split; auto.
    econstructor; [exact L | rewrite (reads_type _ _ _ _ _ _ R); assumption]. }
  induction a; intros F; simpl in F; try discriminate F;
  try (split; intros * E; inv E; [eexists; split; constructor; auto | match goal with X: Loose.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end]; fail).
- assert (Q: forall b o bf, Loose.eval_lvalue ge e le m (Evar i t) b o bf -> exists a', reads ge e le m (Evar i t) a' /\ Clight.eval_lvalue ge e le m a' b o bf).
  { intros * E. exists (Evar i t). split; [constructor | ]. inv E; [apply eval_Evar_local | apply eval_Evar_global]; auto. }
  split; [apply UP; auto | exact Q].
- assert (F': followed a = true) by (destruct a; auto; discriminate F). destruct (IHa F') as [IH _].
  assert (Q: forall b o bf, Loose.eval_lvalue ge e le m (Ederef a t) b o bf -> exists a', reads ge e le m (Ederef a t) a' /\ Clight.eval_lvalue ge e le m a' b o bf).
  { intros * E. inv E. match goal with X: Loose.eval_expr _ _ _ _ _ _ |- _ => destruct (IH _ X) as (a' & R & E') end. exists (Ederef a' t). split; [apply reads_deref; auto | constructor; auto]. }
  split; [apply UP; auto | exact Q].
- apply andb_true_iff in F. destruct F as [F1 F2]. destruct (IHa1 F1) as [IH1 _]. destruct (IHa2 F2) as [IH2 _].
  split; [ | intros * E; inv E]. intros v E. apply result_of_sum in E. destruct E as (v1 & v2 & E1 & E2 & R).
  destruct (IH1 _ E1) as (a1' & R1 & S1). destruct (IH2 _ E2) as (a2' & R2 & S2). destruct R as [R | [R A]].
  + exists (Ebinop b a1' a2' t). split; [apply reads_binop; auto | ]. econstructor; eauto. rewrite (reads_type _ _ _ _ _ _ R1), (reads_type _ _ _ _ _ _ R2). exact R.
  + destruct (comparing b) eqn:NC.
    { assert (B: exists n, v = Vint n) by (destruct A as (_ & A & _); destruct b; try discriminate NC; unfold Vtrue, Vfalse in A; intuition eauto).
      destruct B as (n & ->). exists (Econst_int n t). split; [eapply reads_answer; eauto; reflexivity | constructor]. }
    assert (Q: (exists n, v = Vlong n) \/ exists b1 o o', In (Vptr b1 o) (sources b (typeof a1) (typeof a2) v1 v2) /\ v = Vptr b1 o') by (destruct A as (_ & A & _); destruct b; try discriminate NC; exact A).
    destruct Q as [(n & ->) | (b1 & o & o' & I & ->)].
    * exists (Econst_long n t). split; [eapply reads_answer; eauto; reflexivity | constructor].
    * destruct (source_reads _ _ _ _ _ _ _ _ _ I S1 S2) as (c & J & EC). pose proof (shifted_to c t b1 o o' EC) as SH. eexists. split; [eapply reads_pointer; eauto | exact SH].
- apply andb_true_iff in F. destruct F as [F U]. destruct (IHa F) as [IH _]. split; [ | intros * E; inv E].
  intros v E. apply value_of_cast in E. destruct E as (v1 & E1 & C). destruct (IH _ E1) as (a' & R & E').
  exists (Ecast a' t). split; [apply reads_cast; auto | ]. econstructor; eauto. rewrite (reads_type _ _ _ _ _ _ R). exact C.
- destruct (IHa F) as [IH _].
  assert (Q: forall b o bf, Loose.eval_lvalue ge e le m (Efield a i t) b o bf -> exists a', reads ge e le m (Efield a i t) a' /\ Clight.eval_lvalue ge e le m a' b o bf).
  { intros * E. inv E; match goal with X: Loose.eval_expr _ _ _ _ _ _ |- _ => destruct (IH _ X) as (a' & R & E') end; exists (Efield a' i t); (split; [apply reads_field; auto | ]);
    pose proof (reads_type _ _ _ _ _ _ R) as TY; [eapply eval_Efield_struct | eapply eval_Efield_union]; eauto; rewrite TY; eassumption. }
  split; [apply UP; auto | exact Q].
Qed.

(** What is saved can be computed. *)

Lemma number_value: forall a v u, reading a -> Loose.eval_expr ge e le m a v -> shown (typeof a) v u ->
  exists c, reads ge e le m (as_number a) c /\ Clight.eval_expr ge e le m c u /\ typeof c = number_type a.
Proof.
  unfold shown, as_number, number_type. intros a v u R E SH. destruct (proj1 (loose_reads a (reading_followed _ R)) _ E) as (a' & RA & EA). pose proof (reads_type _ _ _ _ _ _ RA) as TA.
  destruct (whole (typeof a)) eqn:W; [subst; eauto | ].
  destruct R as [R | [R | R]]; [apply loads_whole in R; congruence | | apply compares_whole in R; congruence]. destruct SH as (b & T & ->). destruct (points_type _ R) as (ty & att & TY).
  pose proof (pointer_size _ _ R E) as NI.
  destruct (sem_binary_operation ge Oeq v (typeof a) (Vlong Int64.zero) (typeof null) m) as [r | ] eqn:O.
- exists (Ebinop Oeq a' null flag). split; [apply reads_binop; [exact RA | constructor] | ]. split; [ | reflexivity]. econstructor; [exact EA | apply null_value | ]. rewrite TA.
  destruct (compare_null _ _ _ _ _ _ _ _ O) as (b' & T' & ->); try reflexivity; [rewrite TY; reflexivity | right; reflexivity | ].
  rewrite O. rewrite (says_tells _ _ _ (tells_says _ _ T) T'). reflexivity.
- rewrite TY in O. destruct v as [ | n | n | x | x | b0 o]; simpl in T; try contradiction; [destruct (NI n); reflexivity | cbn in O; discriminate O | ]. subst b.
  exists (Econst_int Int.zero flag). split; [ | split; [constructor | reflexivity]].
  eapply reads_answer with (v := Vint Int.zero); [exact RA | exact EA | constructor | apply null_value | rewrite TY; exact O | | reflexivity].
  split; [left; exact Logic.I | ]. split; [left; reflexivity | ]. simpl. unfold equal_answer. simpl. rewrite andb_false_r. reflexivity.
Qed.

Lemma number_only: forall a u, reading a -> Loose.eval_expr ge e le m (as_number a) u -> exists v, Loose.eval_expr ge e le m a v /\ shown (typeof a) v u.
Proof.
  unfold shown, as_number. intros a u R E. destruct (whole (typeof a)) eqn:W; [eauto | ].
  destruct R as [R | [R | R]]; [apply loads_whole in R; congruence | | apply compares_whole in R; congruence]. apply equal_loose in E; try reflexivity; [ | apply points_whole; auto].
  destruct E as (v & b & E & T & ->). exists v. eauto.
Qed.

(** What a test says. *)

(** A comparison of two pointers says [true] or [false], and the opposite one says the opposite. *)

Lemma address_compare: forall c v ty v' ty', is_address ty = true -> is_address ty' = true -> sem_cmp c v ty v' ty' m = cmp_ptr m c v v'.
Proof. intros * T T'. destruct ty; try discriminate T; destruct ty'; try discriminate T'; reflexivity. Qed.

Lemma address_opposite: forall c v v', cmp_ptr m (negate_comparison c) v v' = option_map Val.notbool (cmp_ptr m c v v').
Proof.
  intros. unfold cmp_ptr. change Archi.ptr64 with true. cbv iota. rewrite Val.negate_cmplu_bool. destruct (Val.cmplu_bool _ c v v') as [[] | ]; reflexivity.
Qed.

Lemma address_bool: forall c v v' w, cmp_ptr m c v v' = Some w -> exists r, w = Val.of_bool r.
Proof. unfold cmp_ptr. intros * E. destruct (if Archi.ptr64 then _ else _) as [r | ]; inv E. eauto. Qed.

Lemma compared_bool: forall op a b ty v, comparing op = true -> is_address (typeof a) = true -> is_address (typeof b) = true -> Loose.eval_expr ge e le m (Ebinop op a b ty) v ->
  exists r, v = Val.of_bool r.
Proof.
  intros * C T1 T2 E. apply result_of_sum in E. destruct E as (v1 & v2 & _ & _ & [R | [_ (_ & A & _)]]).
- rewrite compares, address_compare in R by auto. eapply address_bool; eauto.
- destruct op; try discriminate C; unfold Vtrue, Vfalse in A; intuition; subst; try (exists true; reflexivity); try (exists false; reflexivity).
Qed.

Lemma still_bool: forall P a v, compares_two a = true -> still ge e le P m a v -> exists r, v = Val.of_bool r.
Proof.
  intros * CT S. destruct (compares_two_is _ CT) as (op & b & c & -> & C & _ & T1 & T2 & _).
  inv S; [ | match goal with X: stands _ _ _ _ _ (Ebinop _ _ _ _) _ _ _ |- _ => inv X end].
  match goal with X: result _ _ _ _ _ _ _ _ |- _ => destruct X as [R | [_ (_ & A & _)]] end.
- rewrite compares, address_compare in R by auto. eapply address_bool; eauto.
- destruct op; try discriminate C; unfold Vtrue, Vfalse in A; intuition; subst; try (exists true; reflexivity); try (exists false; reflexivity).
Qed.

Lemma compared_opposite: forall op op' a b ty v, opposite op = Some op' -> is_address (typeof a) = true -> is_address (typeof b) = true -> Loose.eval_expr ge e le m (Ebinop op a b ty) v ->
  exists r, Loose.eval_expr ge e le m (Ebinop op' a b ty) (Val.of_bool r) /\ v = Val.of_bool (negb r).
Proof.
  intros * O T1 T2 E.
  assert (C: comparing op = true) by (destruct op; try discriminate O; reflexivity). assert (C': comparing op' = true) by (destruct op; inv O; reflexivity).
  assert (NC: comparison_of op = negate_comparison (comparison_of op')) by (destruct op; inv O; reflexivity).
  apply result_of_sum in E. destruct E as (v1 & v2 & E1 & E2 & R). unfold result in R. rewrite compares, address_compare, NC, address_opposite in R by auto.
  destruct (cmp_ptr m (comparison_of op') v1 v2) as [w | ] eqn:U; simpl in R.
- destruct R as [R | [R _]]; [inv R | discriminate R]. destruct (address_bool _ _ _ _ U) as (r & ->). exists r. split; [ | destruct r; reflexivity].
  eapply value_binop; eauto. rewrite compares, address_compare by auto. exact U.
- destruct R as [R | [_ (P & _ & D)]]; [discriminate R | ]. destruct (opposite_decided _ _ (typeof a) (typeof b) v1 v2 O) as (r & R1 & R2). exists r. split; [ | congruence].
  rewrite <- R1. eapply value_answer; eauto using answered. rewrite compares, address_compare by auto. exact U.
Qed.

Lemma opposite_test_is: forall op b c ty, compares_two (opposite_test (Ebinop op b c ty)) = true ->
  ty = flag /\ comparing op = true /\ is_address (typeof b) = true /\ is_address (typeof c) = true
  /\ (opposite op = None /\ opposite_test (Ebinop op b c ty) = Ebinop op b c ty \/ exists op', opposite op = Some op' /\ opposite_test (Ebinop op b c ty) = Ebinop op' b c ty).
Proof.
  intros * H. cbn [opposite_test] in *. destruct (opposite op) as [op' | ] eqn:O; destruct (compares_two_is _ H) as (o1 & b1 & c1 & X & C & _ & T1 & T2 & _); inv X;
  (split; [reflexivity | split; [first [exact C | destruct op; try discriminate O; reflexivity] | eauto 7]]).
Qed.

Lemma question_reads: forall a b yes, question a = Some (b, yes) -> reading b /\ loads b = false /\ incl (temps_of b) (temps_of a).
Proof.
  assert (PL: forall b, points b = true -> loads b = false).
  { intros b P. destruct (loads b) eqn:L; auto. apply loads_whole in L. destruct (points_type _ P) as (? & ? & T). rewrite T in L. discriminate L. }
  intros * N. destruct a; try discriminate N; cbn [question] in N.
- destruct u; try discriminate N. destruct (points a && is_flag t) eqn:G; inv N. apply andb_true_iff in G. split; [right; left; tauto | split; [apply PL; tauto | apply incl_refl]].
- destruct (points a1 && is_flag t && is_zero a2 && scalar (typeof a2) && is_equality b0) eqn:G.
  + inv N. rewrite !andb_true_iff in G. split; [right; left; tauto | split; [apply PL; tauto | apply incl_appl, incl_refl]].
  + cbv zeta in N. remember (opposite_test (Ebinop b0 a1 a2 t)) as q eqn:EQ. destruct (compares_two q) eqn:G2; inv N. split; [right; right; exact G2 | ].
    destruct (opposite_test_is _ _ _ _ G2) as (_ & _ & _ & _ & [(_ & ->) | (op' & _ & ->)]); split; try reflexivity; apply incl_refl.
- destruct t as [ | [] ? ? | | | | | | | ]; try discriminate N. destruct (points a) eqn:G; inv N. split; [right; left; auto | split; [auto | apply incl_refl]].
Qed.

Lemma question_value: forall a b yes, question a = Some (b, yes) -> forall v, Loose.eval_expr ge e le m a v ->
  exists w c, Loose.eval_expr ge e le m b w /\ shown (typeof b) w (Val.of_bool (negb c)) /\ v = Val.of_bool (if yes then c else negb c).
Proof.
  assert (SH: forall b w c, points b = true -> tells w c -> shown (typeof b) w (Val.of_bool (negb c))).
  { intros * P T. unfold shown. rewrite (proj1 (points_whole _ P)). eauto. }
  intros * N v E. destruct a; try discriminate N; cbn [question] in N.
- destruct u; try discriminate N. destruct (points a && is_flag t) eqn:G; inv N. apply andb_true_iff in G. destruct G as [G _].
  inv E; [ | match goal with X: Loose.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
  match goal with X: sem_unary_operation _ _ _ _ = _ |- _ => simpl in X; unfold sem_notbool in X; destruct (bool_val _ _ _) as [c | ] eqn:B; inv X end.
  apply bool_tells in B; [ | apply points_whole; auto]. eauto 6.
- destruct (points a1 && is_flag t && is_zero a2 && scalar (typeof a2) && is_equality b0) eqn:G.
  + inv N. rewrite !andb_true_iff in G. destruct G as [[[[G _] Z] SC] EQ].
    apply equal_loose in E; auto; [ | apply points_whole; auto]. destruct E as (w & c & E & T & ->). exists w, c. split; auto. split; auto.
    destruct b0; try discriminate EQ; destruct c; reflexivity.
  + cbv zeta in N. remember (opposite_test (Ebinop b0 a1 a2 t)) as q eqn:EQ. destruct (compares_two q) eqn:G2; inv N.
    destruct (opposite_test_is _ _ _ _ G2) as (_ & C & T1 & T2 & [(O & X) | (op' & O & X)]); rewrite X, O.
    * destruct (compared_bool _ _ _ _ _ C T1 T2 E) as (r & ->). exists (Val.of_bool r), (negb r). rewrite negb_involutive. split; auto. split; auto.
      unfold shown. rewrite <- X, (compares_whole _ G2). reflexivity.
    * destruct (compared_opposite _ _ _ _ _ _ O T1 T2 E) as (r & E2 & ->). exists (Val.of_bool r), (negb r). rewrite negb_involutive. split; auto. split; auto.
      unfold shown. rewrite <- X, (compares_whole _ G2). reflexivity.
- destruct t as [ | [] ? ? | | | | | | | ]; try discriminate N. destruct (points a) eqn:G; inv N.
  inv E; [ | match goal with X: Loose.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
  destruct (points_type _ G) as (ty & att & TY). match goal with X: sem_cast _ _ _ _ = _ |- _ => rename X into C end. rewrite TY in C. unfold sem_cast in C. cbn [classify_cast] in C. change Archi.ptr64 with true in C. cbv iota in C.
  match goal with X: Loose.eval_expr _ _ _ _ _ ?w |- _ => exists w; destruct w; try discriminate C end.
  + inv C. match goal with X: Loose.eval_expr _ _ _ _ _ (Vlong ?n) |- _ => exists (negb (Int64.eq n Int64.zero)) end. split; auto. split; [apply SH; [auto | reflexivity] | ]. destruct (Int64.eq _ _); reflexivity.
  + destruct (Mem.weak_valid_pointer _ _ _); inv C. exists true. split; [assumption | split; [apply SH; [auto | reflexivity] | reflexivity]].
Qed.

Lemma tested_type: forall a b yes t, question a = Some (b, yes) -> typeof (tested_by t yes a) = typeof a.
Proof.
  intros * N. unfold tested_by. destruct a; try discriminate N; cbn [question] in N.
- destruct u; try discriminate N. unfold is_flag in N. destruct (type_eq t0 flag) as [-> | ]; [ | rewrite andb_false_r in N; discriminate]. destruct (_ && _); inv N. reflexivity.
- destruct (points a1 && is_flag t0 && is_zero a2 && scalar (typeof a2) && is_equality b0) eqn:G.
  + inv N. rewrite !andb_true_iff in G. destruct G as [[[[_ G] _] _] _]. unfold is_flag in G. destruct (type_eq t0 flag) as [-> | ]; [ | discriminate G]. destruct (equal_to b0 true); reflexivity.
  + cbv zeta in N. destruct (compares_two (opposite_test (Ebinop b0 a1 a2 t0))) eqn:G2; inv N. destruct (opposite_test_is _ _ _ _ G2) as (-> & _). destruct (opposite b0); reflexivity.
- destruct t0 as [ | [] ? ? | | | | | | | ]; try discriminate N. destruct (points a); inv N. reflexivity.
Qed.

Lemma tested_value: forall a b yes t c, question a = Some (b, yes) -> le!t = Some (Val.of_bool (negb c)) ->
  Clight.eval_expr ge e le m (tested_by t yes a) (Val.of_bool (if yes then c else negb c)).
Proof.
  intros * N T. assert (NB: Clight.eval_expr ge e le m (Eunop Onotbool (Etempvar t flag) flag) (Val.of_bool c)).
  { econstructor; [constructor; exact T | destruct c; reflexivity]. }
  unfold tested_by. destruct yes; [ | constructor; exact T]. destruct a; try discriminate N; auto.
  cbn [question] in N. destruct t0 as [ | [] ? ? | | | | | | | ]; try discriminate N. econstructor; [exact NB | destruct c; reflexivity].
Qed.

End TESTS.

(** ** Reading in the new program *)

Section READING.

Variables ge tge: genv.
Hypothesis CENV: genv_cenv tge = genv_cenv ge.
Hypothesis SYMBOLS: forall x, Genv.find_symbol tge x = Genv.find_symbol ge x.

(** Variables that the program does not have. *)

Variable new: ident -> Prop.

Definition agree (le le': temp_env) : Prop := forall x, ~ new x -> le'!x = le!x.
Definition low (l: list ident) : Prop := forall x, In x l -> ~ new x.

Variables (e: env) (le le': temp_env) (m: Mem.mem).
Hypothesis AG: agree le le'.

Lemma low_eval:
  (forall a v, Clight.eval_expr ge e le m a v -> low (temps_of a) -> Clight.eval_expr tge e le' m a v)
  /\ (forall a b o bf, Clight.eval_lvalue ge e le m a b o bf -> low (temps_of a) -> Clight.eval_lvalue tge e le' m a b o bf).
Proof.
  apply Clight.eval_expr_lvalue_ind; intros; simpl in *;
    repeat match goal with X: context [genv_cenv ge] |- _ => lazymatch type of X with _ = genv_cenv ge => fail | _ => rewrite <- CENV in X end end;
    rewrite <- ?CENV;
    repeat match goal with X: low (_ ++ _) -> _ |- _ => clear X end;
    try match goal with X: low (?l ++ ?l') |- _ => assert (low l) by (intros z Z; apply X, in_or_app; auto); assert (low l') by (intros z Z; apply X, in_or_app; auto) end;
    try (econstructor; eauto; fail).
- constructor. rewrite AG; auto. apply H0. left; auto.
- apply Clight.eval_Evar_global; auto. rewrite SYMBOLS; auto.
Qed.

Lemma low_loose:
  (forall a v, Loose.eval_expr ge e le m a v -> low (temps_of a) -> Loose.eval_expr tge e le' m a v)
  /\ (forall a b o bf, Loose.eval_lvalue ge e le m a b o bf -> low (temps_of a) -> Loose.eval_lvalue tge e le' m a b o bf).
Proof.
  apply Loose.eval_expr_lvalue_ind; intros; simpl in *;
    repeat match goal with X: context [genv_cenv ge] |- _ => lazymatch type of X with _ = genv_cenv ge => fail | _ => rewrite <- CENV in X end end;
    rewrite <- ?CENV;
    try match goal with X: low (?l ++ ?l') |- _ => assert (low l) by (intros z Z; apply X, in_or_app; auto); assert (low l') by (intros z Z; apply X, in_or_app; auto) end;
    try (econstructor; eauto; fail).
- constructor. rewrite AG; auto. apply H0. left; auto.
- apply value_outside; auto. intros b o ->. destruct (H0 b o eq_refl) as (id & S). exists id. rewrite SYMBOLS. exact S.
- apply place_global; auto. rewrite SYMBOLS; auto.
Qed.

Definition low_value := proj1 low_eval.
Definition low_place := proj2 low_eval.

Lemma low_evals: forall al tys vl, Clight.eval_exprlist ge e le m al tys vl -> low (flat_map temps_of al) -> Clight.eval_exprlist tge e le' m al tys vl.
Proof.
  induction 1; intros LO; econstructor; eauto.
- apply low_value; auto. intros z Z. apply LO. simpl. apply in_or_app; auto.
- apply IHeval_exprlist. intros z Z. apply LO. simpl. apply in_or_app; auto.
Qed.

Lemma constant_low: forall v ty c, constant v ty = Some c -> temps_of c = nil.
Proof. intros * C. destruct v; inv C; reflexivity. Qed.

Lemma literal_low: forall v ty c, literal v ty = Some c -> temps_of c = nil.
Proof. intros * C. destruct v; inv C; reflexivity. Qed.

Lemma low_app: forall l l', low (l ++ l') <-> low l /\ low l'.
Proof. unfold low. intros. split; [intros H; split; intros; apply H, in_or_app; auto | intros [H H'] x I; apply in_app_or in I; destruct I; auto]. Qed.

Lemma low_reads: forall a a', reads ge e le m a a' -> low (temps_of a) -> reads tge e le' m a a' /\ low (temps_of a').
Proof.
  induction 1; intros LO; simpl in LO; try (apply low_app in LO; destruct LO as [LO1 LO2]);
  try (destruct (IHreads LO)); try (destruct (IHreads1 LO1); destruct (IHreads2 LO2)); try (split; [econstructor; eauto; fail | simpl; auto; try (apply low_app; auto); fail]).
- split; [ | rewrite (constant_low _ _ _ H5); intros z []]. eapply reads_answer; eauto; first [eapply low_value; eassumption | rewrite CENV; exact H3].
- assert (J: a = a1' \/ a = a2') by (unfold sources in H4; destruct op; try contradiction; [destruct (classify_add _ _) | destruct (classify_sub _ _) | .. ]; simpl in H4; intuition).
  assert (LA: low (temps_of (shifted a n ty))) by (simpl; rewrite app_nil_r; destruct J as [-> | ->]; auto).
  split; [ | exact LA]. eapply reads_pointer; eauto; first [eapply low_value; eassumption | rewrite CENV; exact H3].
- split; [eapply reads_number; eauto | rewrite (literal_low _ _ _ H0); intros z []].
Qed.

Lemma low_reads_list: forall al al', list_forall2 (reads ge e le m) al al' -> low (flat_map temps_of al) ->
  list_forall2 (reads tge e le' m) al al' /\ low (flat_map temps_of al').
Proof.
  induction 1; intros LO; [split; [constructor | auto] | ]. simpl in *. apply low_app in LO. destruct LO as [LO1 LO2].
  destruct (low_reads _ _ H LO1). destruct (IHlist_forall2 LO2). split; [constructor; auto | apply low_app; auto].
Qed.

(** *** With the variables of the slots *)

Variable L: list slot.

Lemma slot_of_some: forall a x, slot_of L a = Some x -> In x L /\ source x = a.
Proof. unfold slot_of. intros * F. apply List.find_some in F. destruct F as [I E]. destruct (expr_eq _ _); [auto | discriminate]. Qed.

Lemma with_slots_type: forall a, typeof (with_slots L a) = typeof a.
Proof.
  intros a. destruct (loads a) eqn:LD; [destruct a; cbn [with_slots]; rewrite LD; destruct (slot_of _ _); reflexivity | ].
  destruct (question a) as [[b yes] | ] eqn:N; [ | destruct a; cbn [with_slots]; rewrite LD, N; reflexivity].
  assert (X: with_slots L a = match slot_of L b with Some x => tested_by (value x) yes a | None => a end) by (destruct a; cbn [with_slots]; rewrite LD, N; reflexivity).
  rewrite X. destruct (slot_of L b); [eapply tested_type; eauto | reflexivity].
Qed.

(** What is read has a value that can be saved. *)

Definition valued (b: expr) : Prop := exists w u, Loose.eval_expr ge e le m b w /\ shown (typeof b) w u.

Lemma read_value: forall a v, Loose.eval_expr ge e le m a v -> forall b, In b (read_by a) -> valued b.
Proof.
  assert (HERE: forall a v b, loads a = true -> Loose.eval_expr ge e le m a v -> In b (a :: nil) -> valued b).
  { intros * LD E [<- | []]. exists v, v. split; auto. unfold shown. rewrite (loads_whole _ LD). reflexivity. }
  assert (TEST: forall a c yes v b, question a = Some (c, yes) -> Loose.eval_expr ge e le m a v -> In b (c :: nil) -> valued b).
  { intros * N E [<- | []]. destruct (question_value _ _ _ _ _ _ _ N _ E) as (w & x & EW & T & _). exists w, (Val.of_bool (negb x)). auto. }
  induction a; intros v E c I; cbn [read_by] in I;
  match type of I with In _ (if ?t then _ else _) => destruct t eqn:LD; [eapply HERE; eauto | ] end;
  match type of I with In _ (match ?t with _ => _ end) => destruct t as [[tb ty] | ] eqn:NT; [eapply TEST; eauto | ] end; try (destruct I; fail); clear HERE TEST.
- inv E; [eauto | match goal with X: Loose.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
- apply in_app_or in I. inv E; [ | match goal with X: Loose.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end | ]; destruct I; eauto.
- inv E; [eauto | match goal with X: Loose.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
Qed.

Definition ready_for (l: list expr) : Prop := forall x v, In x L -> In (source x) l -> Loose.eval_expr ge e le m (source x) v -> exists u, le'!(value x) = Some u /\ shown (typeof (source x)) v u.

Lemma ready_app: forall l l', ready_for (l ++ l') -> ready_for l /\ ready_for l'.
Proof. unfold ready_for. intros. split; intros; eapply H; eauto using in_or_app. Qed.

Lemma shifted_other: forall a a2 n ty v w, Clight.eval_expr ge e le m a w -> Clight.eval_expr tge e le' m a2 w -> Clight.eval_expr ge e le m (shifted a n ty) v ->
  Clight.eval_expr tge e le' m (shifted a2 n ty) v.
Proof.
  unfold shifted. intros * E E2 X. inv X; [ | match goal with Z: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Z end].
  match goal with Z: Clight.eval_expr _ _ _ _ (Eaddrof _ _) _ |- _ => inv Z end;
    [ | match goal with Z: Clight.eval_lvalue _ _ _ _ (Eaddrof _ _) _ _ _ |- _ => inv Z end].
  match goal with Z: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Z end.
  match goal with Z: Clight.eval_expr _ _ _ _ a _ |- _ => pose proof (eval_one _ _ _ _ _ _ _ E Z) as Y; subst w end.
  econstructor; [econstructor; constructor; exact E2 | | rewrite CENV; eassumption].
  match goal with Z: Clight.eval_expr _ _ _ _ (Econst_long _ _) _ |- _ => inv Z; [constructor | match goal with Z: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Z end] end.
Qed.

Lemma slots_read: forall a a' v, reads ge e le m a a' -> Clight.eval_expr ge e le m a' v -> low (temps_of a) -> ready_for (read_by a) ->
  exists a2, reads tge e le' m (with_slots L a) a2 /\ Clight.eval_expr tge e le' m a2 v.
Proof.
  assert (SAME: forall a a' v, reads ge e le m a a' -> Clight.eval_expr ge e le m a' v -> low (temps_of a) ->
    exists a2, reads tge e le' m a a2 /\ Clight.eval_expr tge e le' m a2 v).
  { intros * R E LO. destruct (low_reads _ _ R LO) as [R2 LO2]. exists a'. split; auto. apply low_value; auto. }
  assert (HERE: forall a a' v, loads a = true -> reads ge e le m a a' -> Clight.eval_expr ge e le m a' v -> low (temps_of a) -> ready_for (a :: nil) ->
    exists a2, reads tge e le' m (match slot_of L a with Some x => Etempvar (value x) (typeof a) | None => a end) a2 /\ Clight.eval_expr tge e le' m a2 v).
  { intros * LD R E LO RD. destruct (slot_of L a) as [x | ] eqn:SL; [ | eauto]. apply slot_of_some in SL. destruct SL as [IN SR].
    exists (Etempvar (value x) (typeof a)). split; [constructor | ]. constructor.
    destruct (RD x v IN) as (u & U & SH); rewrite ?SR in *; [left; auto | eapply reads_eval; eauto | ]. unfold shown in SH. rewrite (loads_whole _ LD) in SH. congruence. }
  assert (TEST: forall a a' v b yes, question a = Some (b, yes) -> reads ge e le m a a' -> Clight.eval_expr ge e le m a' v -> low (temps_of a) -> ready_for (b :: nil) ->
    exists a2, reads tge e le' m (match slot_of L b with Some x => tested_by (value x) yes a | None => a end) a2 /\ Clight.eval_expr tge e le' m a2 v).
  { intros * N R E LO RD. destruct (slot_of L b) as [x | ] eqn:SL; [ | eauto]. apply slot_of_some in SL. destruct SL as [IN SR].
    destruct (question_value ge e le m _ _ _ N v) as (w & c & EW & T & ->); [eapply reads_eval; eauto | ].
    exists (tested_by (value x) yes a). split; [constructor | ]. destruct (RD x w IN) as (u & U & SH); rewrite ?SR in *; [left; auto | auto | ].
    rewrite (shown_one _ _ _ _ T SH) in U. eapply tested_value; eauto. }
  induction a; intros a' v R E LO RD; cbn [with_slots read_by] in *;
  match goal with |- context [if ?t then _ else _] => destruct t eqn:LD; [apply (HERE _ _ _ LD R E LO RD) | ] end;
  match type of RD with ready_for (match ?t with _ => _ end) => destruct t as [[tb yes] | ] eqn:NT; [apply (TEST _ _ _ _ _ NT R E LO RD) | ] end;
  try (apply (SAME _ _ _ R E LO)); clear HERE TEST.
- assert (X: exists a1', reads ge e le m a a1' /\ a' = Eunop u a1' t) by (inv R; eauto using reads_same). destruct X as (a1' & R1 & ->).
  inv E; [ | match goal with X: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
  match goal with X: Clight.eval_expr _ _ _ _ a1' _ |- _ => destruct (IHa _ _ R1 X LO RD) as (a2 & R2 & E2) end.
  exists (Eunop u a2 t). split; [constructor; auto | ]. econstructor; eauto. rewrite (reads_type _ _ _ _ _ _ R2), with_slots_type, <- (reads_type _ _ _ _ _ _ R1). auto.
- simpl in LO. apply low_app in LO. destruct LO as [LO1 LO2]. apply ready_app in RD. destruct RD as [RD1 RD2].
  assert (BIN: forall a1' a2' v1 v2, reads ge e le m a1 a1' -> reads ge e le m a2 a2' -> Clight.eval_expr ge e le m a1' v1 -> Clight.eval_expr ge e le m a2' v2 ->
    exists b1 b2, reads tge e le' m (with_slots L a1) b1 /\ reads tge e le' m (with_slots L a2) b2 /\ Clight.eval_expr tge e le' m b1 v1 /\ Clight.eval_expr tge e le' m b2 v2).
  { intros * R1 R2 E1 E2. destruct (IHa1 _ _ R1 E1 LO1 RD1) as (b1 & ? & ?). destruct (IHa2 _ _ R2 E2 LO2 RD2) as (b2 & ? & ?). exists b1, b2. auto. }
  assert (SEM: forall v1 v2, sem_binary_operation tge b v1 (typeof (with_slots L a1)) v2 (typeof (with_slots L a2)) m = sem_binary_operation ge b v1 (typeof a1) v2 (typeof a2) m).
  { intros. rewrite !with_slots_type, CENV. reflexivity. }
  assert (GO: forall a1' a2', reads ge e le m a1 a1' -> reads ge e le m a2 a2' -> a' = Ebinop b a1' a2' t ->
    exists b1, reads tge e le' m (Ebinop b (with_slots L a1) (with_slots L a2) t) b1 /\ Clight.eval_expr tge e le' m b1 v).
  { intros * R1 R2 ->. inv E; [ | match goal with X: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
    match goal with X: Clight.eval_expr _ _ _ _ a1' _, Y: Clight.eval_expr _ _ _ _ a2' _ |- _ => destruct (BIN _ _ _ _ R1 R2 X Y) as (b1 & b2 & S1 & S2 & F1 & F2) end.
    exists (Ebinop b b1 b2 t). split; [constructor; auto | ]. econstructor; eauto. rewrite (reads_type _ _ _ _ _ _ S1), (reads_type _ _ _ _ _ _ S2), SEM.
    rewrite <- (reads_type _ _ _ _ _ _ R1), <- (reads_type _ _ _ _ _ _ R2). auto. }
  inv R; [eapply GO; eauto using reads_same | | | eapply GO; eauto].
  + match goal with X: Clight.eval_expr _ _ _ _ a1' _, Y: Clight.eval_expr _ _ _ _ a2' _, R1: reads _ _ _ _ a1 _, R2: reads _ _ _ _ a2 _ |- _ =>
      destruct (BIN _ _ _ _ R1 R2 X Y) as (b1 & b2 & S1 & S2 & F1 & F2) end.
    exists a'. split; [eapply reads_answer; eauto; rewrite ?SEM, ?with_slots_type; auto | ].
    apply low_value; auto. match goal with X: constant _ _ = Some _ |- _ => rewrite (constant_low _ _ _ X) end. intros z [].
  + match goal with X: Clight.eval_expr _ _ _ _ a1' _, Y: Clight.eval_expr _ _ _ _ a2' _, R1: reads _ _ _ _ a1 _, R2: reads _ _ _ _ a2 _ |- _ =>
      destruct (BIN _ _ _ _ R1 R2 X Y) as (b1 & b2 & S1 & S2 & F1 & F2) end.
    assert (J: exists c w, In c (sources b (typeof (with_slots L a1)) (typeof (with_slots L a2)) b1 b2) /\ Clight.eval_expr ge e le m a w /\ Clight.eval_expr tge e le' m c w).
    { rewrite !with_slots_type. unfold sources in *. destruct b; try contradiction; [destruct (classify_add _ _) | destruct (classify_sub _ _) | .. ]; simpl in *;
      repeat match goal with X: _ \/ _ |- _ => destruct X end; try contradiction; subst; eauto 7. }
    destruct J as (c & w & J & W1 & W2). assert (Z: Clight.eval_expr tge e le' m (shifted c n t) v) by (eapply shifted_other; eauto).
    exists (shifted c n t). split; [ | exact Z]. match goal with X: any_answer _ _ _ _ _ ?v0, Y: Clight.eval_expr ge e le m (shifted a n t) ?v0 |- _ => pose proof (eval_one _ _ _ _ _ _ _ Y E); subst v0 end.
    eapply reads_pointer; eauto; rewrite ?SEM, ?with_slots_type; auto.
- assert (X: exists a1', reads ge e le m a a1' /\ a' = Ecast a1' t) by (inv R; eauto using reads_same). destruct X as (a1' & R1 & ->).
  inv E; [ | match goal with X: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
  match goal with X: Clight.eval_expr _ _ _ _ a1' _ |- _ => destruct (IHa _ _ R1 X LO RD) as (a2 & R2 & E2) end.
  exists (Ecast a2 t). split; [constructor; auto | ]. econstructor; eauto. rewrite (reads_type _ _ _ _ _ _ R2), with_slots_type, <- (reads_type _ _ _ _ _ _ R1). auto.
Qed.

(** The same for conditions. *)

Lemma test_value: forall a v b, Loose.eval_expr ge e le m a v -> bool_val v (typeof a) m = Some b -> forall c, In c (test_by a) -> valued c.
Proof.
  unfold test_by. intros * E B c I. destruct (points a) eqn:P; [ | eapply read_value; eauto]. destruct I as [<- | []]. destruct (points_whole _ P) as [W SC].
  exists v, (Val.of_bool (negb b)). split; auto. unfold shown. rewrite W. eauto using bool_tells.
Qed.

Lemma test_read: forall a a' v b, reads ge e le m a a' -> Clight.eval_expr ge e le m a' v -> bool_val v (typeof a') m = Some b -> low (temps_of a) -> ready_for (test_by a) ->
  exists a2 v2, reads tge e le' m (test_slots L a) a2 /\ Clight.eval_expr tge e le' m a2 v2 /\ bool_val v2 (typeof a2) m = Some b.
Proof.
  unfold test_by, test_slots. intros * R E B LO RD. pose proof (reads_type _ _ _ _ _ _ R) as TY.
  destruct (points a) eqn:P.
- destruct (slot_of L a) as [x | ] eqn:SL; [ | destruct (low_reads _ _ R LO) as [R2 LO2]; exists a', v; split; auto; split; [apply low_value; auto | exact B]].
  apply slot_of_some in SL. destruct SL as [IN SR]. destruct (points_whole _ P) as [W SC]. rewrite TY in B.
  destruct (RD x v IN) as (u & U & SH); rewrite ?SR in *; [left; auto | eapply reads_eval; eauto | ]. unfold shown in SH. rewrite W in SH. destruct SH as (c & T & ->).
  apply bool_tells in B; auto. pose proof (says_tells _ _ _ (tells_says _ _ B) T). subst c.
  exists (Eunop Onotbool (Etempvar (value x) flag) flag), (Val.of_bool b). split; [constructor | ]. split; [ | destruct b; reflexivity].
  econstructor; [constructor; exact U | destruct b; reflexivity].
- destruct (slots_read _ _ _ R E LO RD) as (a2 & R2 & E2). exists a2, v. split; auto. split; auto.
  rewrite (reads_type _ _ _ _ _ _ R2), with_slots_type, <- TY. exact B.
Qed.

End READING.

(** ** What holds all the time *)

Definition switch (v: option val) : Prop := v = Some (Vint Int.zero) \/ v = Some (Vint Int.one).

(** The new statements only set variables. *)

Section RUNNING.

Variable tge: genv.

Definition does (l: list statement) (e: env) (m: Mem.mem) (le1 le2: temp_env) : Prop :=
  forall f s k, star loose_step tge (State f (before l s) k e le1 m) E0 (State f s k e le2 m).

Lemma does_nil: forall e m le, does nil e m le le.
Proof. intros e m le f s k. constructor. Qed.

Lemma before_app: forall l l' s, before (l ++ l') s = before l (before l' s).
Proof. intros. apply fold_right_app. Qed.

Lemma does_app: forall l l' e m le1 le2 le3, does l e m le1 le2 -> does l' e m le2 le3 -> does (l ++ l') e m le1 le3.
Proof. intros * D D' f s k. rewrite before_app. eapply star_trans; [apply D | apply D' | reflexivity]. Qed.

Lemma does_cons: forall a l' e m le1 le2 le3, does (a :: nil) e m le1 le2 -> does l' e m le2 le3 -> does (a :: l') e m le1 le3.
Proof. intros * D D'. exact (does_app (a :: nil) l' _ _ _ _ _ D D'). Qed.

Definition finishes (a: statement) (e: env) (m: Mem.mem) (le1 le2: temp_env) : Prop :=
  forall f k, star loose_step tge (State f a k e le1 m) E0 (State f Sskip k e le2 m).

Lemma does_one: forall a e m le1 le2, finishes a e m le1 le2 -> does (a :: nil) e m le1 le2.
Proof.
  intros * F f s k. eapply star_left; [apply step2_loose; constructor | | reflexivity].
  eapply star_trans; [apply F | apply star_one, step2_loose; constructor | reflexivity].
Qed.

Lemma finishes_seq: forall a b e m le1 le2 le3, finishes a e m le1 le2 -> finishes b e m le2 le3 -> finishes (Ssequence a b) e m le1 le3.
Proof.
  intros * F F' f k. eapply star_left; [apply step2_loose; constructor | | reflexivity]. eapply star_trans; [apply F | | reflexivity].
  eapply star_left; [apply step2_loose; constructor | apply F' | reflexivity].
Qed.

Lemma finishes_set: forall x a e m le v, Clight.eval_expr tge e le m a v -> finishes (Sset x a) e m le (PTree.set x v le).
Proof. intros * E f k. apply star_one, step2_loose. constructor. exact E. Qed.

Lemma finishes_flag: forall x n e m le, finishes (set_flag x n) e m le (PTree.set x (Vint n) le).
Proof. intros. apply finishes_set. constructor. Qed.

Lemma finishes_if: forall x a b e m le le2, switch (le!x) -> (le!x = Some (Vint Int.one) -> finishes a e m le le2) -> (le!x = Some (Vint Int.zero) -> finishes b e m le le2) ->
  finishes (Sifthenelse (Etempvar x flag) a b) e m le le2.
Proof.
  intros * [Z | Z] O N f k.
- eapply star_left; [apply step2_loose; eapply step_ifthenelse with (b := false); [constructor; exact Z | reflexivity] | apply N; auto | reflexivity].
- eapply star_left; [apply step2_loose; eapply step_ifthenelse with (b := true); [constructor; exact Z | reflexivity] | apply O; auto | reflexivity].
Qed.

Lemma finishes_unless: forall x s e m le1 le2, switch (le1!x) -> (le1!x = Some (Vint Int.one) -> le2 = le1) -> (le1!x = Some (Vint Int.zero) -> finishes s e m le1 le2) ->
  finishes (Sifthenelse (Etempvar x flag) Sskip s) e m le1 le2.
Proof.
  intros * [Z | Z] O N f k.
- apply finishes_if with (a := Sskip); [left; auto | rewrite Z; discriminate | auto].
- rewrite O by auto. apply star_one, step2_loose. eapply step_ifthenelse with (b := true) (s1 := Sskip); [constructor; exact Z | reflexivity].
Qed.

End RUNNING.

(** All pointers that the program can compute now point to blocks that exist or have existed: see [Existing]. *)

Definition existing (ge: genv) (e: env) (le: temp_env) (m: Mem.mem) : Prop := forall a b o, Loose.eval_expr ge e le m a (Vptr b o) -> Mem.valid_block m b.

Section FACTS.

Variables ge tge: genv.
Hypothesis CENV: genv_cenv tge = genv_cenv ge.
Hypothesis SYMBOLS: forall x, Genv.find_symbol tge x = Genv.find_symbol ge x.

Variable first: ident.
Variable L: list slot.
Variable vs: list ident.
Variable A: ids.
Variable own: bool.
Local Notation w := (first~1~1)%positive.

Definition added (x: ident) : Prop := (exists s, In s L /\ (x = value s \/ x = held s \/ x = apart s \/ x = seen s)) \/ (L <> nil /\ x = w).

Hypothesis NUMBERED: forall x, In x L -> numbered first x.
Hypothesis DIFFERENT: forall x y, In x L -> In y L -> held x = held y -> x = y.
Hypothesis LOW: forall x, In x L -> low added (temps_of (source x)).
Hypothesis LOADS: forall x, In x L -> reading (source x).

Definition dead (le': temp_env) (x: slot) : Prop := le'!(held x) = Some (Vint Int.zero).

Definition fact (e: env) (le le': temp_env) (m: Mem.mem) (N: block) (x: slot) : Prop :=
  dead le' x
  \/ (le'!(held x) = Some (Vint Int.one) /\ exists P v, (exists u, le'!(value x) = Some u /\ shown (typeof (source x)) v u) /\ still ge e le P m (source x) v /\ (forall b, P b -> Plt b N)
      /\ (own = true -> le'!(apart x) = Some (Vint Int.one) -> forall y u, mem y A = true -> le!y = Some u -> into (fun b => ~ P b) u)).

Record holds_all (e: env) (le le': temp_env) (m: Mem.mem) (N: block) : Prop := {
  all_facts: forall x, In x L -> fact e le le' m N x;
  all_apart: own = true -> forall x, In x L -> switch (le'!(apart x));
  all_got: own = true -> L <> nil -> le'!w = Some (Vint Int.zero)
    \/ (le'!w = Some (Vint Int.one) /\ forall y u, mem y A = true -> le!y = Some u -> into (fun _ => False) u) }.

Ltac other_names :=
  repeat match goal with I: In ?x L |- _ => destruct (NUMBERED _ I) as (? & ? & ? & ? & ?); revert I end; intros;
  repeat match goal with X: _ = _ |- _ => rewrite X in * end.

Lemma held_other: forall x y, In x L -> In y L -> value y <> held x /\ apart y <> held x /\ w <> held x /\ value y <> apart x /\ held y <> apart x /\ w <> apart x /\ held y <> value x /\ apart y <> value x /\ w <> value x.
Proof.
  intros x y I J. destruct (NUMBERED _ I) as (j & _ & -> & -> & -> & _). destruct (NUMBERED _ J) as (j' & _ & -> & -> & -> & _). repeat split; discriminate.
Qed.

Lemma seen_other: forall x y, In x L -> In y L -> value y <> seen x /\ apart y <> seen x /\ held y <> seen x /\ w <> seen x.
Proof.
  intros x y I J. destruct (NUMBERED _ I) as (j & J1 & _ & _ & _ & ->). destruct (NUMBERED _ J) as (j' & _ & -> & -> & -> & _). repeat split; try discriminate. intros E. inv E. lia.
Qed.

Lemma value_other: forall x y, In x L -> In y L -> x <> y -> value x <> value y /\ held x <> held y /\ apart x <> apart y.
Proof.
  intros x y I J N. assert (H: held x <> held y) by (intros E; apply N; auto).
  destruct (NUMBERED _ I) as (j & _ & X1 & X2 & X3 & _). destruct (NUMBERED _ J) as (j' & _ & Y1 & Y2 & Y3 & _). rewrite X1, X2, X3, Y1, Y2, Y3 in *.
  repeat split; congruence.
Qed.

Lemma added_held: forall x, In x L -> added (held x). Proof. intros. left. eauto. Qed.
Lemma added_value: forall x, In x L -> added (value x). Proof. intros. left. eauto. Qed.
Lemma added_apart: forall x, In x L -> added (apart x). Proof. intros. left. eauto 6. Qed.
Lemma added_seen: forall x, In x L -> added (seen x). Proof. intros. left. eauto 7. Qed.

Lemma agree_set: forall le le' x v, agree added le le' -> added x -> agree added le (PTree.set x v le').
Proof. intros * AG AD y N. rewrite PTree.gso; auto. intros ->. contradiction. Qed.

Lemma agree_both: forall le le' x v, agree added le le' -> agree added (PTree.set x v le) (PTree.set x v le').
Proof. intros * AG y N. rewrite !PTree.gsspec. destruct (peq y x); auto. Qed.

(** *** Forgetting *)

Lemma fact_same: forall e le le1 le2 m N x, fact e le le1 m N x -> le2!(held x) = le1!(held x) -> le2!(value x) = le1!(value x) -> le2!(apart x) = le1!(apart x) -> fact e le le2 m N x.
Proof. unfold fact, dead. intros * F -> -> ->. exact F. Qed.

Lemma holds_lose: forall e le le' m N x, In x L -> holds_all e le le' m N -> holds_all e le (PTree.set (held x) (Vint Int.zero) le') m N.
Proof.
  intros * I [F Z G]. constructor.
- intros y J. destruct (peq (held y) (held x)) as [E | E].
  + left. unfold dead. rewrite E, PTree.gss. reflexivity.
  + destruct (held_other x y I J) as (? & ? & _). eapply fact_same; [apply F; auto | ..]; rewrite PTree.gso; auto.
- intros O y J. destruct (held_other x y I J) as (? & ? & _). rewrite PTree.gso; auto.
- intros O NN. destruct (held_other x x I I) as (_ & _ & ? & _). rewrite PTree.gso; auto.
Qed.

Lemma does_lose: forall e le m N l le1, incl l L -> agree added le le1 -> holds_all e le le1 m N ->
  exists le2, does tge (map lose l) e m le1 le2 /\ agree added le le2 /\ holds_all e le le2 m N /\ (forall x, In x l -> dead le2 x)
    /\ (forall x, In x L -> dead le1 x -> dead le2 x) /\ le2!w = le1!w /\ (forall x, In x L -> le2!(apart x) = le1!(apart x) /\ le2!(value x) = le1!(value x)).
Proof.
  induction l as [ | x l IH]; intros le1 IN AG H.
- exists le1. split; [apply does_nil | ]. repeat split; auto; try apply H; intros x [].
- assert (I: In x L) by (apply IN; left; auto). destruct (IH (PTree.set (held x) (Vint Int.zero) le1)) as (le2 & D & AG2 & H2 & D1 & D2 & W & AP).
  + intros y J. apply IN. right; auto.
  + apply agree_set; auto using added_held.
  + apply holds_lose; auto.
  + assert (DX: dead (PTree.set (held x) (Vint Int.zero) le1) x) by (unfold dead; apply PTree.gss).
    exists le2. split; [simpl; eapply does_cons; [apply does_one, finishes_flag | exact D] | ]. split; auto. split; auto. split; [ | split; [ | split]].
    * intros y [<- | J]; auto.
    * intros y J DY. apply D2; auto. unfold dead. rewrite PTree.gsspec. destruct (peq (held y) (held x)); auto.
    * rewrite W. apply PTree.gso. apply (held_other x x I I).
    * intros y J. destruct (AP y J) as [-> ->]. rewrite !PTree.gso; auto; apply (held_other x y I J).
Qed.

Lemma does_lose_new: forall e le m N l le1, own = true -> incl l L -> agree added le le1 -> holds_all e le le1 m N ->
  exists le2, does tge (map lose_new l) e m le1 le2 /\ agree added le le2 /\ holds_all e le le2 m N /\ (forall x, In x l -> dead le2 x \/ le2!(apart x) = Some (Vint Int.one))
    /\ (forall x, In x L -> dead le1 x -> dead le2 x) /\ le2!w = le1!w /\ (forall x, In x L -> le2!(apart x) = le1!(apart x) /\ le2!(value x) = le1!(value x)).
Proof.
  intros * O. revert le1. induction l as [ | x l IH]; intros le1 IN AG H.
- exists le1. split; [apply does_nil | ]. repeat split; auto; try apply H; intros x [].
- assert (I: In x L) by (apply IN; left; auto). assert (IN': incl l L) by (intros y J; apply IN; right; auto).
  destruct (all_apart _ _ _ _ _ H O _ I) as [Z | Z].
  + destruct (IH (PTree.set (held x) (Vint Int.zero) le1) IN' ltac:(apply agree_set; auto using added_held) ltac:(apply holds_lose; auto)) as (le2 & D & AG2 & H2 & D1 & D2 & W & AP).
    assert (DX: dead (PTree.set (held x) (Vint Int.zero) le1) x) by (unfold dead; apply PTree.gss).
    exists le2. split; [simpl; eapply does_cons; [apply does_one, finishes_unless; [left; exact Z | rewrite Z; discriminate | intros _; apply finishes_flag] | exact D] | ].
    split; auto. split; auto. split; [ | split; [ | split]].
    * intros y [<- | J]; auto.
    * intros y J DY. apply D2; auto. unfold dead. rewrite PTree.gsspec. destruct (peq (held y) (held x)); auto.
    * rewrite W. apply PTree.gso. apply (held_other x x I I).
    * intros y J. destruct (AP y J) as [-> ->]. rewrite !PTree.gso; auto; apply (held_other x y I J).
  + destruct (IH le1 IN' AG H) as (le2 & D & AG2 & H2 & D1 & D2 & W & AP).
    exists le2. split; [simpl; eapply does_cons; [apply does_one, finishes_unless; [right; exact Z | intros _; reflexivity | rewrite Z; discriminate] | exact D] | ].
    split; auto. split; auto. split; [ | auto]. intros y [<- | J]; auto. right. rewrite (proj1 (AP x I)); auto.
Qed.

(** *** Reading *)

Lemma holds_seen: forall e le le' m N x v, In x L -> holds_all e le le' m N -> holds_all e le (PTree.set (seen x) v le') m N.
Proof.
  intros * I [F Z G]. constructor.
- intros y J. destruct (seen_other x y I J) as (? & ? & ? & ?). eapply fact_same; [apply F; auto | ..]; rewrite PTree.gso; auto.
- intros O y J. destruct (seen_other x y I J) as (? & ? & ? & ?). rewrite PTree.gso; auto.
- intros O NN. destruct (seen_other x x I I) as (_ & _ & _ & ?). rewrite PTree.gso; auto.
Qed.

Lemma finishes_loose: forall x a a' e m le v, reads tge e le m a a' -> Clight.eval_expr tge e le m a' v -> finishes tge (Sset x a) e m le (PTree.set x v le).
Proof. intros * R E f k. apply star_one. eapply loose_state; [apply in_set; exact R | ]. apply full_other; [reflexivity | ]. constructor. exact E. Qed.

Lemma finishes_read: forall x a e m le v u, reading a -> Loose.eval_expr tge e le m a v -> shown (typeof a) v u -> finishes tge (read_into x a) e m le (PTree.set x u le).
Proof.
  unfold read_into. intros * R E SH. destruct (number_value _ _ _ _ _ _ _ R E SH) as (c & R1 & E1 & T1). unfold as_number, number_type, shown in *.
  destruct (whole (typeof a)) eqn:W.
  { destruct (to_variable a) eqn:CT; [ | cbn [andb negb]; eapply finishes_loose; eauto].
    apply andb_true_iff in CT. destruct CT as [CT _]. destruct (compares_two_is _ CT) as (op & b & c0 & -> & CO & _ & A1 & A2 & _).
    destruct (compared_bool _ _ _ _ _ _ _ _ _ CO A1 A2 E) as (z & ->). subst u. cbn [andb negb]. intros f k.
    eapply star_left with (t1 := E0) (t2 := E0); [eapply loose_state; [apply in_if; exact R1 | apply full_other; [reflexivity | ]] | | reflexivity].
    - eapply step_ifthenelse with (b := z); [exact E1 | rewrite T1; destruct z; reflexivity].
    - destruct z; apply finishes_flag. }
  cbn [andb]. destruct SH as (b & T & ->). intros f k.
  eapply star_left with (t1 := E0) (t2 := E0); [eapply loose_state; [apply in_if; exact R1 | apply full_other; [reflexivity | ]] | | reflexivity].
- eapply step_ifthenelse with (v1 := Val.of_bool (negb b)) (b := negb b); [exact E1 | rewrite T1; destruct b; reflexivity].
- destruct b; apply finishes_flag.
Qed.

Lemma finishes_confirm: forall x a e m le v, reading a -> to_variable a = true -> Loose.eval_expr tge e le m a v -> le!x = Some v -> finishes tge (confirm x a) e m le le.
Proof.
  unfold confirm. intros * R CT E X. destruct (number_value _ _ _ _ _ _ v R E) as (c & R1 & E1 & T1).
  { apply andb_true_iff in CT. unfold shown. rewrite (compares_whole _ (proj1 CT)). reflexivity. }
  apply andb_true_iff in CT. destruct CT as [CT _]. destruct (compares_two_is _ CT) as (op & b & c0 & -> & CO & _ & A1 & A2 & _).
  destruct (compared_bool _ _ _ _ _ _ _ _ _ CO A1 A2 E) as (z & ->). intros f k. unfold as_number, number_type in R1, T1. simpl in R1, T1.
  eapply star_left; [apply step2_loose; eapply step_ifthenelse with (b := z); [constructor; exact X | destruct z; reflexivity] | | reflexivity].
  destruct z; (apply star_one; eapply loose_state; [apply in_if; exact R1 | apply full_other; [reflexivity | ]]);
  [eapply step_ifthenelse with (b := true) | eapply step_ifthenelse with (b := false)]; try exact E1; rewrite T1; reflexivity.
Qed.

Lemma does_fetch: forall e le m x le1 v u, existing ge e le m -> In x L -> agree added le le1 -> holds_all e le le1 m (Mem.nextblock m) -> Loose.eval_expr ge e le m (source x) v ->
  shown (typeof (source x)) v u ->
  exists le2, does tge (fetch w own x :: nil) e m le1 le2 /\ agree added le le2 /\ holds_all e le le2 m (Mem.nextblock m) /\ le2!(value x) = Some u
    /\ (forall y, In y L -> y <> x -> le2!(value y) = le1!(value y)).
Proof.
  intros * EX I AG H E SH. pose proof (reading_followed _ (LOADS _ I)) as FO.
  assert (EV: Loose.eval_expr tge e le1 m (source x) v) by (eapply low_loose; eauto).
  destruct (all_facts _ _ _ _ _ H _ I) as [D | (D & P & v1 & (u1 & V1 & SH1) & ST & _)].
- destruct (held_other x x I I) as (N1 & N2 & N3 & N4 & N5 & N6 & N7 & N8 & N9).
  pose (lv := PTree.set (value x) u le1).
  pose (z := match le1!w with Some z => z | None => Vundef end).
  pose (la := if own then PTree.set (apart x) z lv else lv).
  assert (AGv: agree added le lv) by (apply agree_set; auto using added_value).
  assert (AGa: agree added le la) by (unfold la; destruct own; [apply agree_set; auto using added_apart | auto]).
  assert (NN: L <> nil) by (intros E0; rewrite E0 in I; destruct I).
  exists (PTree.set (held x) (Vint Int.one) la). split; [ | split; [apply agree_set; auto using added_held | split; [ | split]]].
  + apply does_one, finishes_if; [left; exact D | unfold dead in D; rewrite D; discriminate | intros _].
    eapply finishes_seq; [eapply finishes_read; eauto | ]. fold lv. unfold la.
    destruct own eqn:O; [ | apply finishes_flag]. eapply finishes_seq; [apply finishes_set | apply finishes_flag].
    constructor. unfold lv. rewrite PTree.gso by auto. unfold z. destruct (all_got _ _ _ _ _ H O NN) as [G | [G _]]; rewrite G; reflexivity.
  + assert (OT: forall y, In y L -> y <> x -> forall n, n = value y \/ n = held y \/ n = apart y -> (PTree.set (held x) (Vint Int.one) la)!n = le1!n).
    { intros y J NE n C. destruct (value_other _ _ J I NE) as (M1 & M2 & M3). destruct (held_other x y I J) as (K1 & K2 & K3 & K4 & K5 & K6 & K7 & K8 & K9).
      rewrite PTree.gso by (destruct C as [-> | [-> | ->]]; auto). unfold la, lv. destruct own; rewrite ?PTree.gso; auto; destruct C as [-> | [-> | ->]]; auto. }
    constructor.
    * intros y J. destruct (peq (held y) (held x)) as [EQ | NE].
      -- apply DIFFERENT in EQ; auto. subst y. right. rewrite PTree.gss. split; auto. exists (Mem.valid_block m), v. split; [exists u; split; [ | exact SH] | split; [ | split]].
         ++ rewrite PTree.gso by auto. unfold la, lv. destruct own; [rewrite PTree.gso by auto | ]; apply PTree.gss.
         ++ apply still_now; auto.
         ++ auto.
         ++ intros O Z. rewrite PTree.gso in Z by auto. unfold la in Z. rewrite O, PTree.gss in Z. unfold z in Z.
            destruct (all_got _ _ _ _ _ H O NN) as [G | [G G']]; [rewrite G in Z; discriminate | ]. intros y u2 M U. specialize (G' _ _ M U). destruct u2; simpl in *; auto.
      -- assert (NE': y <> x) by congruence. eapply fact_same; [apply (all_facts _ _ _ _ _ H); auto | ..]; apply (OT y); auto.
    * intros O y J. destruct (peq (held y) (held x)) as [EQ | NE].
      -- apply DIFFERENT in EQ; auto. subst y. rewrite PTree.gso by auto. unfold la. rewrite O, PTree.gss. unfold z, switch.
         destruct (all_got _ _ _ _ _ H O NN) as [G | [G _]]; rewrite G; auto.
      -- rewrite (OT y); [apply (all_apart _ _ _ _ _ H); auto | auto | congruence | auto].
    * intros O _. assert (W: (PTree.set (held x) (Vint Int.one) la)!w = le1!w) by (rewrite PTree.gso by auto; unfold la, lv; destruct own; rewrite ?PTree.gso; auto).
      rewrite W. apply (all_got _ _ _ _ _ H); auto.
  + rewrite PTree.gso by auto. unfold la, lv. destruct own; [rewrite PTree.gso by auto | ]; apply PTree.gss.
  + intros y J NE. destruct (value_other _ _ J I NE) as (M1 & M2 & M3). destruct (held_other x y I J) as (K1 & K2 & K3 & K4 & K5 & K6 & K7 & K8 & K9).
    rewrite PTree.gso by auto. unfold la, lv. destruct own; rewrite ?PTree.gso; auto.
- destruct (to_variable (source x)) eqn:TV.
  { assert (v = v1) by (eapply still_one; eauto). subst v1. assert (u1 = u) by (eapply shown_one; eauto). subst u1.
    assert (u = v). { pose proof TV as TV'. apply andb_true_iff in TV'. unfold shown in SH. rewrite (compares_whole _ (proj1 TV')) in SH. exact SH. }
    subst u. exists le1. split; [ | auto].
    apply does_one, finishes_if; [right; exact D | intros _; rewrite TV; eapply finishes_confirm; eauto | rewrite D; discriminate]. }
  destruct (number_value _ _ _ _ _ _ _ (LOADS _ I) EV SH) as (c & R1 & E1 & _).
  exists (PTree.set (seen x) u le1). split; [apply does_one, finishes_if; [right; exact D | intros _; rewrite TV; eapply finishes_loose; eauto | rewrite D; discriminate] | ].
  split; [apply agree_set; auto using added_seen | ]. split; [apply holds_seen; auto | ].
  split; [ | intros y J NE; destruct (seen_other x y I J) as (? & _); apply PTree.gso; auto].
  rewrite PTree.gso by apply (seen_other x x I I). rewrite V1. f_equal.
  assert (v = v1) by (eapply still_one; eauto). subst v1. eapply shown_one; eauto.
Qed.

Lemma does_fetches: forall e le m l le1, existing ge e le m -> NoDup l -> incl l L -> agree added le le1 -> holds_all e le le1 m (Mem.nextblock m) -> (forall x, In x l -> valued ge e le m (source x)) ->
  exists le2, does tge (map (fetch w own) l) e m le1 le2 /\ agree added le le2 /\ holds_all e le le2 m (Mem.nextblock m)
    /\ (forall x v, In x l -> Loose.eval_expr ge e le m (source x) v -> exists u, le2!(value x) = Some u /\ shown (typeof (source x)) v u)
    /\ (forall x, In x L -> ~ In x l -> le2!(value x) = le1!(value x)).
Proof.
  intros e le m. induction l as [ | x l IH]; intros le1 EX ND IN AG H E.
- exists le1. split; [apply does_nil | ]. split; auto. split; auto. split; [intros x v [] | auto].
- inv ND. assert (I: In x L) by (apply IN; left; auto). destruct (E x) as (v & u & EV & SH); [left; auto | ].
  destruct (does_fetch _ _ _ _ _ _ _ EX I AG H EV SH) as (le2 & D & AG2 & H2' & V & O).
  destruct (IH le2 EX ltac:(auto) ltac:(intros y J; apply IN; right; auto) AG2 H2' ltac:(intros; apply E; right; auto)) as (le3 & D' & AG3 & H3' & V' & O').
  exists le3. split; [simpl; eapply does_cons; eauto | ]. split; auto. split; auto. split.
  + intros y v' [<- | J] EV'; [ | auto]. rewrite O' by auto. exists u. split; auto. replace v' with v; auto.
    pose proof (reading_followed _ (LOADS _ I)) as FO. eapply (proj1 (loose_one _ _ _ _ _ FO)); eauto.
  + intros y J N. rewrite O'; auto; [apply O; auto; intros ->; apply N; left; auto | intros K; apply N; right; auto].
Qed.

(** *** Changes *)

Lemma holds_dead: forall e le le' m N le1 m1 N1, holds_all e le le' m N -> (forall x, In x L -> dead le' x) ->
  (own = true -> forall y u, mem y A = true -> le1!y = Some u -> le!y = Some u) -> holds_all e le1 le' m1 N1.
Proof.
  intros * [F Z G] D T. constructor; auto.
- intros. left. auto.
- intros O NN. destruct (G O NN) as [X | [X Y]]; [auto | right; split; eauto].
Qed.

Lemma holds_kept: forall e le le' m N m1 N1, holds_all e le le' m N -> kept (fun b => Plt b N) m m1 ->
  stays (fun b => Plt b N) m m1 \/ (forall x, In x L -> frail (source x) = true -> dead le' x) -> Ple N N1 -> holds_all e le le' m1 N1.
Proof.
  intros * [F Z G] K ST0 LE. constructor; auto. intros x I. destruct (F x I) as [D | (D & P & v & V & ST & PN & AP)]; [left; auto | right; split; auto].
  exists P, v. split; auto. split; [ | split; [intros b PB; eapply Plt_Ple_trans; eauto | auto]].
  assert (Q: dead le' x \/ (stays P m m1 \/ frail (source x) = false)).
  { destruct ST0 as [ST0 | ST0]; [right; left; intros b o PB; apply ST0; auto | ]. destruct (frail (source x)) eqn:FR; auto. }
  destruct Q as [Q | Q]; [exfalso; unfold dead in Q; rewrite Q in *; discriminate | ].
  eapply (proj1 (still_change ge e le le P P m m1 ltac:(intros c b o u PB; apply K; auto) ltac:(auto))); eauto.
Qed.

Lemma holds_set: forall e le le' m N x v, holds_all e le le' m N -> ~ added x -> (forall s, In s L -> In x (temps_of (source s)) -> dead le' s) ->
  (mem x A = true -> own = true -> (forall Q: block -> Prop, (forall y u, mem y A = true -> le!y = Some u -> into Q u) -> into Q v)
     \/ (le'!w = Some (Vint Int.zero) /\ into (fun b => ~ Plt b N) v)) ->
  holds_all e (PTree.set x v le) (PTree.set x v le') m N.
Proof.
  intros * [F Z G] NX D AV.
  assert (SM: forall n, added n -> (PTree.set x v le')!n = le'!n) by (intros n AD; apply PTree.gso; intros ->; contradiction).
  constructor.
- intros s I. destruct (F s I) as [DD | (DD & P & u & V & ST & PN & AP)]; [left; unfold dead; rewrite SM; auto using added_held | ].
  destruct (in_dec peq x (temps_of (source s))) as [T | T]; [left; unfold dead; rewrite SM; auto using added_held; apply D; auto | ].
  right. rewrite !SM by auto using added_held, added_value, added_apart. split; auto. exists P, u. split; auto. split; [ | split; auto].
  + eapply (proj1 (still_change ge e le (PTree.set x v le) P P m m ltac:(intros c b o w0 PB; auto) ltac:(auto))); eauto; [ | left; intros b o _; reflexivity]. intros y J. apply PTree.gso. intros ->. contradiction.
  + intros O A1 y u1 M U. rewrite PTree.gsspec in U. destruct (peq y x); [inv U | eapply AP; eauto].
    destruct (AV M O) as [Q | [_ Q]]; [apply Q; eapply AP; eauto | destruct u1; simpl in *; auto].
- intros O s I. rewrite SM by auto using added_apart. auto.
- intros O NN. rewrite SM by (right; auto). destruct (G O NN) as [W | [W T]]; [auto | right; split; auto].
  intros y u M U. rewrite PTree.gsspec in U. destruct (peq y x); [inv U | eapply T; eauto].
  destruct (AV M O) as [Q | [Q _]]; [apply Q; auto | rewrite W in Q; discriminate Q].
Qed.

Lemma holds_assign: forall e le le' m a b o bf v m1, (forall x b ty, e!x = Some (b, ty) -> listed x vs = true) -> holds_all e le le' m (Mem.nextblock m) ->
  Loose.eval_lvalue ge e le m a b o bf -> assign_loc (genv_cenv ge) (typeof a) m b o bf v m1 ->
  (forall x, In x L -> dead le' x \/ misses_all (genv_cenv ge) vs a (source x) = true \/ (own = true /\ mine A nil true a = true /\ le'!(apart x) = Some (Vint Int.one))) ->
  holds_all e le le' m1 (Mem.nextblock m1).
Proof.
  intros * LO [F Z G] E AS C. destruct (assign_other _ _ _ _ _ _ _ _ AS) as [NB OT]. rewrite NB. constructor; auto.
  intros x I. destruct (F x I) as [D | (D & P & u & V & ST & PN & AP)]; [left; auto | ].
  destruct (C x I) as [D' | [MI | (O & MN & A1)]]; [left; auto | right; split; auto; exists P, u; split; auto; split; auto .. ].
- eapply (proj1 (still_assigned _ _ _ LO _ _ _ _ _ _ _ _ _ E AS _ MI (reading_followed _ (LOADS _ I)))); auto.
- assert (NP: ~ P b).
  { eapply (proj2 (mine_right ge e A nil (fun b => ~ P b) le m ltac:(intros; eapply AP; eauto) ltac:(intros y Y; discriminate Y) a)); eauto. }
  eapply (proj1 (still_change ge e le le P P m m1 ltac:(intros c b' o' w0 PB LD; rewrite <- LD; symmetry; apply OT; left; intros ->; contradiction) ltac:(auto))); eauto.
  left. eapply stays_assign; eauto.
Qed.

End FACTS.

(** ** What can be read *)

Lemma deref_or_not: forall ty m b o bf, (exists v, deref_loc ty m b o bf v) \/ (forall v, ~ deref_loc ty m b o bf v).
Proof.
  intros. destruct bf as [ | sz sg pos width].
- destruct (access_mode ty) as [ch | | | ] eqn:A.
  + destruct (Mem.loadv ch m (Vptr b o)) as [v | ] eqn:L; [left; exists v; eapply deref_loc_value; eauto | right; intros v D; inv D; congruence].
  + left. eexists. apply deref_loc_reference; auto.
  + left. eexists. apply deref_loc_copy; auto.
  + right. intros v D. inv D; congruence.
- destruct ty as [ | sz1 sg1 at1 | | | | | | | ]; try (right; intros v D; inv D; match goal with X: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv X end; fail).
  assert (C: {sz1 = sz /\ 0 <= pos /\ 0 < width <= bitsize_intsize sz /\ pos + width <= bitsize_carrier sz /\ sg1 = (if zlt width (bitsize_intsize sz) then Signed else sg)}
    + {~ (sz1 = sz /\ 0 <= pos /\ 0 < width <= bitsize_intsize sz /\ pos + width <= bitsize_carrier sz /\ sg1 = (if zlt width (bitsize_intsize sz) then Signed else sg))}).
  { destruct (intsize_eq sz1 sz); [ | right; intros (? & ? & ? & ? & ?); first [contradiction | lia]]. destruct (zle 0 pos); [ | right; intros (? & ? & ? & ? & ?); first [contradiction | lia]]. destruct (zlt 0 width); [ | right; intros (? & ? & ? & ? & ?); first [contradiction | lia]].
    destruct (zle width (bitsize_intsize sz)); [ | right; intros (? & ? & ? & ? & ?); first [contradiction | lia]]. destruct (zle (pos + width) (bitsize_carrier sz)); [ | right; intros (? & ? & ? & ? & ?); first [contradiction | lia]].
    assert (Q: {sg1 = (if zlt width (bitsize_intsize sz) then Signed else sg)} + {sg1 <> (if zlt width (bitsize_intsize sz) then Signed else sg)}) by apply signedness_eq.
    destruct Q; [left; auto | right; tauto]. }
  destruct C as [(-> & P & W & PW & SG) | C]; [ | right; intros v D; inv D; match goal with X: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv X end; apply C; auto].
  destruct (Mem.loadv (chunk_for_carrier sz) m (Vptr b o)) as [[] | ] eqn:L;
    try (right; intros v D; inv D; match goal with X: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv X end; congruence).
  left. eexists. apply deref_loc_bitfield. econstructor; eauto.
Qed.

Lemma value_or_not: forall ge e le m a, followed a = true ->
  ((exists v, Loose.eval_expr ge e le m a v) \/ (forall v, ~ Loose.eval_expr ge e le m a v))
  /\ ((exists b o bf, Loose.eval_lvalue ge e le m a b o bf) \/ (forall b o bf, ~ Loose.eval_lvalue ge e le m a b o bf)).
Proof.
  intros ge e le m.
  assert (UP: forall a, in_place a = true -> followed a = true ->
    ((exists b o bf, Loose.eval_lvalue ge e le m a b o bf) \/ (forall b o bf, ~ Loose.eval_lvalue ge e le m a b o bf)) ->
    (exists v, Loose.eval_expr ge e le m a v) \/ (forall v, ~ Loose.eval_expr ge e le m a v)).
  { intros a N F [(b & o & bf & L) | L].
    - destruct (deref_or_not (typeof a) m b o bf) as [(v & D) | D]; [left; exists v; eapply value_load; eauto | right].
      intros v E. inv E; try discriminate F; try discriminate N.
      match goal with X: Loose.eval_lvalue _ _ _ _ _ ?b1 ?o1 ?bf1, Y: deref_loc _ _ _ _ _ _ |- _ =>
        destruct (proj2 (loose_one _ _ _ _ _ F) _ _ _ _ _ _ L X) as (-> & -> & ->); exact (D _ Y) end.
    - right. intros v E. inv E; try discriminate F; try discriminate N. eapply L; eauto. }
  assert (PT: forall a, followed a = true -> (exists v, Loose.eval_expr ge e le m a v) \/ (forall v, ~ Loose.eval_expr ge e le m a v) ->
    (exists b o, Loose.eval_expr ge e le m a (Vptr b o)) \/ (forall b o, ~ Loose.eval_expr ge e le m a (Vptr b o))).
  { intros a F [(v & E) | N]; [ | right; auto]. destruct v; [right; intros b o E'; pose proof (proj1 (loose_one _ _ _ _ _ F) _ _ E E'); discriminate .. | left; eauto]. }
  induction a; intros F; simpl in F; try discriminate F.
- split; [left; eexists; constructor | right; intros * E; inv E].
- split; [left; eexists; constructor | right; intros * E; inv E].
- assert (Q: (exists b o bf, Loose.eval_lvalue ge e le m (Evar i t) b o bf) \/ (forall b o bf, ~ Loose.eval_lvalue ge e le m (Evar i t) b o bf)).
  { destruct (e!i) as [[b ty] | ] eqn:X.
    - destruct (type_eq ty t) as [-> | NE]; [left; do 3 eexists; apply place_local; eauto | right; intros * E; inv E; congruence].
    - destruct (Genv.find_symbol ge i) as [b | ] eqn:Y; [left; do 3 eexists; apply place_global; eauto | right; intros * E; inv E; congruence]. }
  split; [apply UP; auto | exact Q].
- split; [ | right; intros * E; inv E]. destruct (le!i) as [v | ] eqn:X; [left; exists v; constructor; auto | right].
  intros v E. inv E; [congruence | match goal with X: Loose.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
- assert (F': followed a = true) by (destruct a; auto; discriminate F). destruct (IHa F') as [IH _]. apply PT in IH; auto.
  assert (Q: (exists b o bf, Loose.eval_lvalue ge e le m (Ederef a t) b o bf) \/ (forall b o bf, ~ Loose.eval_lvalue ge e le m (Ederef a t) b o bf)).
  { destruct IH as [(b & o & E) | N]; [left; do 3 eexists; constructor; exact E | right; intros * E; inv E; eapply N; eauto]. }
  split; [apply UP; auto | exact Q].
- apply andb_true_iff in F. destruct F as [F1 F2]. destruct (IHa1 F1) as [IH1 _]. destruct (IHa2 F2) as [IH2 _].
  split; [ | right; intros * E; inv E].
  destruct IH1 as [(v1 & E1) | N]; [ | right; intros v E; apply result_of_sum in E; destruct E as (v1 & v2 & E1 & _); eapply N; eauto].
  destruct IH2 as [(v2 & E2) | N]; [ | right; intros v E; apply result_of_sum in E; destruct E as (w1 & v2 & _ & E2 & _); eapply N; eauto].
  assert (R: (exists v, result ge m b (typeof a1) (typeof a2) v1 v2 v) \/ (forall v, ~ result ge m b (typeof a1) (typeof a2) v1 v2 v)).
  { unfold result. destruct (sem_binary_operation ge b v1 (typeof a1) v2 (typeof a2) m) as [v | ]; [left; eauto | ].
    destruct (answer_or_not b (typeof a1) (typeof a2) v1 v2) as [(v & A) | N]; [left; eauto | right]. intros v [X | [_ X]]; [discriminate X | eapply N; eauto]. }
  destruct R as [(v & R) | N]; [left; exists v; eapply value_result; eauto | right].
  intros v E. apply result_of_sum in E. destruct E as (w1 & w2 & E1' & E2' & R).
  rewrite (proj1 (loose_one _ _ _ _ _ F1) _ _ E1 E1'), (proj1 (loose_one _ _ _ _ _ F2) _ _ E2 E2') in R. exact (N _ R).
- apply andb_true_iff in F. destruct F as [F _]. destruct (IHa F) as [IH _]. split; [ | right; intros * E; inv E].
  destruct IH as [(v1 & E1) | N]; [ | right; intros v E; apply value_of_cast in E; destruct E as (v1 & E1 & _); eapply N; eauto].
  destruct (sem_cast v1 (typeof a) t m) as [v | ] eqn:C; [left; exists v; eapply value_cast; eauto | right].
  intros v E. apply value_of_cast in E. destruct E as (w1 & E1' & C'). rewrite (proj1 (loose_one _ _ _ _ _ F) _ _ E1 E1') in C'. congruence.
- destruct (IHa F) as [IH _]. apply PT in IH; auto.
  assert (Q: (exists b o bf, Loose.eval_lvalue ge e le m (Efield a i t) b o bf) \/ (forall b o bf, ~ Loose.eval_lvalue ge e le m (Efield a i t) b o bf)).
  { destruct IH as [(b & o & E) | N]; [ | right; intros * E; inv E; eapply N; eauto].
    destruct (typeof a) as [ | | | | | | | id att | id att] eqn:T; try (right; intros * E'; inv E'; congruence);
    (destruct ((genv_cenv ge)!id) as [co | ] eqn:CO; [ | right; intros * E'; inv E'; congruence]).
    - destruct (field_offset (genv_cenv ge) i (co_members co)) as [[d bf] | ] eqn:FO; [left; do 3 eexists; eapply place_struct; eauto | right; intros * E'; inv E'; congruence].
    - destruct (union_field_offset (genv_cenv ge) i (co_members co)) as [[d bf] | ] eqn:FO; [left; do 3 eexists; eapply place_union; eauto | right; intros * E'; inv E'; congruence]. }
  split; [apply UP; auto | exact Q].
Qed.

(** ** What does not change the memory of others *)

Definition always (b: block) : Prop := True.

Lemma kept_less: forall (P P': block -> Prop) m m', kept P m m' -> (forall b, P' b -> P b) -> kept P' m m'.
Proof. intros * K H c b o v PB. apply K. auto. Qed.

Lemma kept_two: forall P m m1 m2, kept P m m1 -> kept P m1 m2 -> kept P m m2.
Proof. intros * K K' c b o v PB L. apply K; auto. Qed.

Lemma kept_free: forall m b lo hi m', Mem.free m b lo hi = Some m' -> kept always m m'.
Proof. intros * F c b' o v _ L. eapply Mem.load_free_2; eauto. Qed.

Lemma kept_free_list: forall l m m', Mem.free_list m l = Some m' -> kept always m m' /\ Mem.nextblock m' = Mem.nextblock m.
Proof.
  induction l as [ | [[b lo] hi] l IH]; intros m m' F; simpl in F; [inv F; split; [intros c b o v _ L; auto | auto] | ].
  destruct (Mem.free m b lo hi) as [m1 | ] eqn:F1; try discriminate. destruct (IH _ _ F) as [K N].
  split; [eapply kept_two; [eapply kept_free; eauto | auto] | rewrite N; eapply Mem.nextblock_free; eauto].
Qed.

Lemma kept_alloc: forall m lo hi m' b, Mem.alloc m lo hi = (m', b) -> kept (fun b => Plt b (Mem.nextblock m)) m m'.
Proof. intros * AL c b' o v PB L. rewrite <- (Mem.load_alloc_unchanged _ _ _ _ _ AL c b' o PB). exact L. Qed.

Lemma kept_variables: forall ge e m l e' m', alloc_variables ge e m l e' m' ->
  kept (fun b => Plt b (Mem.nextblock m)) m m' /\ Ple (Mem.nextblock m) (Mem.nextblock m')
  /\ forall x b ty, e'!x = Some (b, ty) -> e!x = Some (b, ty) \/ Ple (Mem.nextblock m) b.
Proof.
  induction 1; [split; [intros c b o v _ L; auto | split; [apply Ple_refl | auto]] | ].
  destruct IHalloc_variables as (K & N & E). pose proof (Mem.nextblock_alloc _ _ _ _ _ H) as NB. pose proof (Mem.alloc_result _ _ _ _ _ H) as AR.
  assert (L: Ple (Mem.nextblock m) (Mem.nextblock m1)) by (rewrite NB; apply Ple_succ).
  split; [ | split; [eapply Ple_trans; eauto | ]].
- eapply kept_two; [eapply kept_alloc; eauto | eapply kept_less; [exact K | ]]. intros b PB. eapply Plt_Ple_trans; eauto.
- intros x b ty0 X. destruct (E _ _ _ X) as [Y | Y]; [ | right; eapply Ple_trans; eauto].
  rewrite PTree.gsspec in Y. destruct (peq x id); [inv Y; right; apply Ple_refl | auto].
Qed.

Lemma stays_two: forall P m m1 m2, stays P m m1 -> stays P m1 m2 -> stays P m m2.
Proof. intros * S1 S2 b o PB. rewrite S2, S1; auto. Qed.

Lemma stays_unchanged: forall m m', Mem.unchanged_on (fun _ _ => True) m m' -> stays (fun b => Plt b (Mem.nextblock m)) m m'.
Proof. intros * U. apply stays_perm. intros b o V. symmetry. apply (Mem.unchanged_on_perm _ _ _ U); [exact Logic.I | exact V]. Qed.

Lemma stays_alloc: forall m lo hi m' b, Mem.alloc m lo hi = (m', b) -> stays (fun b => Plt b (Mem.nextblock m)) m m'.
Proof. intros * AL. apply stays_unchanged. eapply Mem.alloc_unchanged_on; eauto. Qed.

Lemma stays_variables: forall ge e m l e' m', alloc_variables ge e m l e' m' -> stays (fun b => Plt b (Mem.nextblock m)) m m'.
Proof.
  induction 1; [intros b o _; reflexivity | ]. eapply stays_two; [eapply stays_alloc; eauto | ].
  intros b o V. apply IHalloc_variables. rewrite (Mem.nextblock_alloc _ _ _ _ _ H). apply Plt_trans_succ. exact V.
Qed.

Lemma malloc_does: forall ge vl m t v m', extcall_malloc_sem ge vl m t v m' ->
  kept (fun b => Plt b (Mem.nextblock m)) m m' /\ Ple (Mem.nextblock m) (Mem.nextblock m') /\ into (fun b => Ple (Mem.nextblock m) b) v
  /\ stays (fun b => Plt b (Mem.nextblock m)) m m'.
Proof.
  intros * E. inv E. pose proof (Mem.alloc_result _ _ _ _ _ H) as AR. pose proof (Mem.nextblock_alloc _ _ _ _ _ H) as NB. split; [ | split; [ | split]].
- eapply kept_two; [eapply kept_alloc; eauto | ]. intros c b' o v PB L. rewrite <- L. symmetry. eapply Mem.load_store_other; eauto. left. intros ->. subst b. eapply Plt_strict; eauto.
- rewrite (Mem.nextblock_store _ _ _ _ _ _ H0), NB. apply Ple_succ.
- subst b. simpl. apply Ple_refl.
- eapply stays_two; [eapply stays_alloc; eauto | ]. apply stays_perm. intros b' o _. split; [eapply Mem.perm_store_2; eauto | eapply Mem.perm_store_1; eauto].
Qed.

Lemma free_does: forall ge vl m t v m', extcall_free_sem ge vl m t v m' -> kept always m m' /\ Mem.nextblock m' = Mem.nextblock m.
Proof. intros * E. inv E; [split; [eapply kept_free; eauto | eapply Mem.nextblock_free; eauto] | split; [intros c b o v _ L; auto | auto]]. Qed.

Lemma reader_does: forall ef, only_reads ef -> forall ge vl m t v m', external_call ef ge vl m t v m' ->
  kept (fun b => Plt b (Mem.nextblock m)) m m' /\ Ple (Mem.nextblock m) (Mem.nextblock m') /\ stays (fun b => Plt b (Mem.nextblock m)) m m'.
Proof.
  intros ef O * E. pose proof (O _ _ _ _ _ _ E) as U. split; [ | split; [exact (external_call_nextblock _ _ _ _ _ _ _ E) | apply stays_unchanged; exact U]].
  intros c b o w PB L. rewrite <- L. symmetry. eapply Mem.load_unchanged_on_1; [exact U | exact PB | intros; exact Logic.I].
Qed.

(** ** The program *)

Lemma set_all: forall tge e m n (g: slot -> ident) l le1, exists le2, does tge (map (fun x => set_flag (g x) n) l) e m le1 le2
  /\ (forall x, In x l -> le2!(g x) = Some (Vint n)) /\ (forall z, (forall x, In x l -> z <> g x) -> le2!z = le1!z).
Proof.
  induction l as [ | x l IH]; intros le1.
- exists le1. split; [apply does_nil | split; [intros x [] | auto]].
- destruct (IH (PTree.set (g x) (Vint n) le1)) as (le2 & D & Y & Z). exists le2. split; [simpl; eapply does_cons; [apply does_one, finishes_flag | exact D] | ]. split.
  + intros y [<- | I]; auto. destruct (in_dec peq (g x) (map g l)) as [J | J].
    * apply in_map_iff in J. destruct J as (y & E & I). rewrite <- E. auto.
    * rewrite Z; [apply PTree.gss | ]. intros y I E. apply J. rewrite E. apply in_map; auto.
  + intros z N. rewrite Z by (intros y I; apply N; right; auto). apply PTree.gso. apply N. left; auto.
Qed.

Lemma calm_after_right: forall readers n defs calm g b, (calm_after readers n defs calm)!g = Some b -> calm_right readers defs (calm_after readers n defs calm) g b = true.
Proof.
  induction n; intros * H; simpl in *; [rewrite PTree.gempty in H; discriminate | ].
  destruct (calm_all readers defs calm) eqn:C; [ | auto]. unfold calm_all in C. rewrite PTree_Properties.for_all_correct in C. auto.
Qed.

Lemma asked_loads: forall T s a, In a (asked T s) -> reading a /\ incl (temps_of a) (names_in s)
with asked_loads_cases: forall T sl a, In a (asked_cases T sl) -> reading a /\ incl (temps_of a) (names_cases sl).
Proof.
  assert (R: forall a b, In b (read_by a) -> reading b /\ incl (temps_of b) (temps_of a)).
  { induction a; intros b0 I; cbn [read_by] in I; (match type of I with In _ (if ?t then _ else _) => destruct t eqn:LD end;
    [destruct I as [<- | []]; split; [left; exact LD | apply incl_refl] | ]);
    (match type of I with In _ (match ?t with _ => _ end) => destruct t as [[tb yes] | ] eqn:NT end;
    [destruct I as [<- | []]; apply question_reads in NT; tauto | ]); try (destruct I; fail).
    - destruct (IHa _ I). split; auto.
    - apply in_app_or in I. destruct I as [I | I]; [destruct (IHa1 _ I) | destruct (IHa2 _ I)]; (split; [auto | simpl; auto using incl_appl, incl_appr]).
    - destruct (IHa _ I). split; auto. }
  assert (Q: forall a b, In b (asks a) -> reading b /\ incl (temps_of b) (temps_of a)).
  { unfold asks, test_by. intros a b I. destruct (points a || can_follow a); [ | destruct I]. destruct (points a) eqn:P; [ | eauto].
    destruct I as [<- | []]. split; [right; left; auto | apply incl_refl]. }
- intros T. induction s; intros a I; simpl in I |- *; try (destruct I; fail).
  + destruct (to_decide T i e); [ | destruct I]. assert (I': In a (asks e)) by (apply in_app_or in I; destruct I as [I | I]; [exact I | destruct (is_test e); [destruct I | apply filter_In in I; apply I]]).
    destruct (Q _ _ I'). split; auto using incl_tl.
  + apply in_app_or in I. destruct I as [I | I]; [destruct (IHs1 _ I) | destruct (IHs2 _ I)]; auto using incl_appl, incl_appr.
  + rewrite !in_app_iff in I. destruct I as [I | [I | I]]; [destruct (Q _ _ I) | destruct (IHs1 _ I) | destruct (IHs2 _ I)]; auto using incl_appl, incl_appr.
  + apply in_app_or in I. destruct I as [I | I]; [destruct (IHs1 _ I) | destruct (IHs2 _ I)]; auto using incl_appl, incl_appr.
  + destruct (asked_loads_cases _ _ _ I). auto using incl_appr.
  + auto.
- intros T. induction sl; intros a I; simpl in I |- *; [destruct I | ]. apply in_app_or in I. destruct I as [I | I]; [destruct (asked_loads _ _ _ I) | destruct (IHsl _ I)]; auto using incl_appl, incl_appr.
Qed.

Lemma repeated_in: forall l once twice a, In a (repeated once twice l) -> In a once \/ In a twice \/ In a l.
Proof.
  induction l as [ | b l IH]; intros * I; simpl in I; [apply in_rev in I; auto | ].
  destruct (among b twice); [apply IH in I; simpl; tauto | ]. destruct (among b once); apply IH in I; simpl in *; tauto.
Qed.

Lemma wanted_asked: forall f a, In a (wanted f) -> In a (asked_by f).
Proof. unfold wanted. intros * I. apply repeated_in in I. destruct I as [[] | [[] | I]]; auto. Qed.

Section NONE.

Variable defs: PTree.t (globdef fundef type).
Variable calm: PTree.t bool.
Variable ce: composite_env.
Variable w: ident.

(** Nothing to save. *)

Lemma with_none: forall a, with_slots nil a = a.
Proof.
  induction a; cbn [with_slots]; (match goal with |- context [if ?c then _ else _] => destruct c end; [reflexivity | ]);
  (match goal with |- (match ?t with _ => _ end) = _ => destruct t as [[tb yes] | ] end; [reflexivity | ]); congruence.
Qed.

Lemma test_none: forall a, test_slots nil a = a.
Proof. intros. unfold test_slots. rewrite with_none. destruct (points a); reflexivity. Qed.

Lemma save_none: forall vs A T all s, save defs calm ce w nil vs A T all false s = s
with save_none_cases: forall vs A T all sl, save_cases defs calm ce w nil vs A T all false sl = sl.
Proof.
- intros vs A T all. induction s; simpl; auto; try congruence.
  + destruct (to_decide T i e); [rewrite with_none | ]; reflexivity.
  + destruct (is_loud _); [reflexivity | ]. unfold lost_calling. destruct (releases defs e), o; reflexivity.
  + rewrite IHs1, IHs2, test_none. reflexivity.
- intros vs A T all. induction sl; simpl; congruence.
Qed.

Lemma changes_none: forall vs A s, new_changes ce nil vs A s = false
with changes_none_cases: forall vs A sl, new_changes_in ce nil vs A sl = false.
Proof.
- intros vs A. induction s; simpl; auto; try (rewrite IHs1, IHs2; reflexivity). apply andb_false_r.
- intros vs A. induction sl; simpl; auto. rewrite changes_none, IHsl. reflexivity.
Qed.

End NONE.

Section SAVED.

Variable readers: list string.
Hypothesis readers_read: forall name sg, In name readers -> only_reads (EF_external name sg).

Variable p: program.

Local Notation ge := (globalenv p).
Local Notation tge := (globalenv (saved readers p)).
Local Notation inf := (info_of readers p).
Local Notation fdef := (save_fundef inf).
Local Notation defs := (by_name inf).
Local Notation calm := (calm_ones inf).
Local Notation ce := (prog_comp_env p).
Local Notation w := (nothing_got inf).

Lemma all_slots_are: exists l, NoDup l /\ all_slots inf = slots (Pos.succ (first inf)) l.
Proof. eexists. split; [ | reflexivity]. apply NoDup_nodup. Qed.

(** Functions that change no memory of others. *)

Lemma calm_is: forall g b, calm!g = Some b ->
  (exists f, defs!g = Some (Gfun (Internal f)) /\ calm_function defs calm b f = true)
  \/ (exists ef tys ty cc, defs!g = Some (Gfun (External ef tys ty cc)) /\ b = false /\ only_reads ef).
Proof.
  intros g b H. assert (R: calm_right readers defs calm g b = true).
  { revert H. unfold info_of. cbn [calm_ones by_name]. destruct (nodup _ _); [rewrite PTree.gempty; discriminate | ]. apply calm_after_right. }
  unfold calm_right in R. destruct (defs!g) as [[[f | ef tys ty cc] | ] | ]; try discriminate R; [eauto | ].
  apply andb_true_iff in R. destruct R as [B R]. right. exists ef, tys, ty, cc. split; auto. split; [destruct b; auto; discriminate B | ].
  destruct ef; try discriminate R. apply readers_read. simpl in R. apply existsb_exists in R. destruct R as (n & I & E). apply String.eqb_eq in E. subst n. exact I.
Qed.

Lemma defs_are: defs = PTree_Properties.of_list (prog_defs p).
Proof. reflexivity. Qed.

Lemma types_are: types_in inf = ce.
Proof. reflexivity. Qed.

Opaque info_of.

(** The parts of a function. *)

Definition Lf (f: function) : list slot := slots_in inf f.
Definition vf (f: function) : list ident := var_names (fn_vars f).
Definition Af (f: function) : ids := news defs calm f.
Definition of (f: function) : bool := new_changes ce (Lf f) (vf f) (Af f) (fn_body f).
Definition sv (f: function) : statement -> statement := save defs calm ce w (Lf f) (vf f) (Af f) (deciders_of f) (asked_by f) (of f).
Definition svs (f: function) : labeled_statements -> labeled_statements := save_cases defs calm ce w (Lf f) (vf f) (Af f) (deciders_of f) (asked_by f) (of f).
Definition fn (f: function) : function :=
  mkfunction (fn_return f) (fn_callconv f) (fn_params f) (fn_vars f) (fn_temps f ++ more_temps w (Lf f) (of f)) (before (start w (Lf f) (of f)) (sv f (fn_body f))).

Lemma save_is: forall f, save_function inf f = fn f.
Proof.
  intros f. unfold save_function, fn, sv, of, Lf. destruct (slots_in inf f) eqn:E; [ | reflexivity].
  rewrite changes_none, save_none. simpl. rewrite app_nil_r. destruct f; reflexivity.
Qed.

(** What is known about the slots of a function. *)

Lemma Lf_in: forall f x, In x (Lf f) -> In x (all_slots inf) /\ In (source x) (wanted f) /\ forall y, In y (names_of f) -> (y < first inf)%positive.
Proof.
  unfold Lf, slots_in. intros f x I. destruct (wanted f) as [ | a l] eqn:W; [destruct I | ].
  destruct (forallb (fun y => Pos.ltb y (first inf)) (names_of f)) eqn:F; [ | destruct I]. apply filter_In in I. destruct I as [I J]. split; auto. split; [apply among_in; auto | ].
  rewrite forallb_forall in F. intros y Y. apply Pos.ltb_lt. auto.
Qed.

Lemma Lf_numbered: forall f x, In x (Lf f) -> numbered (first inf) x.
Proof.
  intros f x I. apply Lf_in in I. destruct I as [I _]. destruct all_slots_are as (l & _ & E). rewrite E in I.
  apply (slots_numbered _ _ (first inf) (Pos.lt_succ_diag_r _) _ I).
Qed.

Lemma Lf_different: forall f x y, In x (Lf f) -> In y (Lf f) -> held x = held y -> x = y.
Proof.
  intros f x y I J H. apply Lf_in in I. apply Lf_in in J. destruct I as [I _], J as [J _]. destruct all_slots_are as (l & N & E). rewrite E in I, J.
  eapply slots_apart; eauto.
Qed.

Lemma slots_once: forall l i, NoDup (slots i l).
Proof.
  assert (X: forall l i j x, In x (slots i l) -> (j < i)%positive -> held x <> (j~0~1)%positive).
  { intros * I J E. destruct (slots_numbered l i 1%positive) with (x := x) as (_ & H & _); [lia | auto | ]. rewrite E in H. lia. }
  induction l as [ | a l IH]; intros i; simpl; constructor; auto. intros I. eapply X; [exact I | apply Pos.lt_succ_diag_r | reflexivity].
Qed.

Lemma Lf_once: forall f, NoDup (Lf f).
Proof.
  intros f. unfold Lf, slots_in. destruct (wanted f); [constructor | ]. destruct (forallb (fun y => Pos.ltb y (first inf)) (names_of f)); [ | constructor].
  destruct all_slots_are as (l0 & _ & ->). apply NoDup_filter, slots_once.
Qed.

Lemma added_high: forall f x, added (first inf) (Lf f) x -> (first inf < x)%positive.
Proof.
  intros f x [(s & I & E) | [_ ->]]; [ | lia]. destruct (Lf_numbered _ _ I) as (j & J & E1 & E2 & E3 & E4).
  destruct E as [-> | [-> | [-> | ->]]]; rewrite ?E1, ?E2, ?E3, ?E4; lia.
Qed.

Lemma names_low: forall f, low (added (first inf) (Lf f)) (names_of f).
Proof.
  intros f x I AD. assert (NN: exists s, In s (Lf f)) by (destruct AD as [(s & I' & _) | [N _]]; [eauto | destruct (Lf f) as [ | s l]; [congruence | exists s; left; auto]]).
  destruct NN as (s & J). apply Lf_in in J. destruct J as (_ & _ & J). apply J in I. apply added_high in AD. lia.
Qed.

Lemma body_low: forall f, low (added (first inf) (Lf f)) (names_in (fn_body f)).
Proof. intros f x I. apply names_low. unfold names_of. rewrite !in_app_iff. auto. Qed.

Lemma Lf_low: forall f x, In x (Lf f) -> low (added (first inf) (Lf f)) (temps_of (source x)).
Proof.
  intros f x I y J. apply body_low. apply Lf_in in I. destruct I as (_ & I & _). apply wanted_asked, asked_loads in I. apply I. exact J.
Qed.

Lemma Lf_loads: forall f x, In x (Lf f) -> reading (source x).
Proof. intros f x I. apply Lf_in in I. destruct I as (_ & I & _). apply wanted_asked, asked_loads in I. tauto. Qed.

Lemma progmatch: match_program (fun _ f tf => tf = fdef f) eq (program_of_program p) (program_of_program (saved readers p)).
Proof. exact (match_transform_program fdef (program_of_program p)). Qed.

Lemma same_symbols: forall x, Genv.find_symbol tge x = Genv.find_symbol ge x.
Proof. exact (Genv.find_symbol_transf progmatch). Qed.

Lemma same_type: forall fd, type_of_fundef (fdef fd) = type_of_fundef fd.
Proof. destruct fd as [f | ]; [ | reflexivity]. simpl. rewrite save_is. reflexivity. Qed.

Lemma same_received: forall fd tys vl, received (fdef fd) tys vl = received fd tys vl.
Proof. destruct fd; reflexivity. Qed.

(** The variables that point to new memory are never given anything else. *)

Lemma mem_empty: forall x, mem x (PTree.empty unit) = false.
Proof. intros. unfold mem. rewrite PTree.gempty. reflexivity. Qed.

Lemma mem_remove: forall l A x, mem x (remove_all l A) = true -> mem x A = true /\ ~ In x l.
Proof.
  unfold remove_all. induction l as [ | y l IH]; intros A x M; simpl in M; [split; auto | ]. apply IH in M. destruct M as [M N].
  unfold mem in *. destruct (peq x y) as [-> | NE]; [rewrite PTree.grs in M; discriminate | ]. rewrite PTree.gro in M by auto. split; auto. intros [E | E]; auto.
Qed.

Lemma shrink_right: forall n vs s A, (forall x, In x (others_in defs calm vs (shrink defs calm n vs s A) s) -> mem x (shrink defs calm n vs s A) = false)
  /\ forall x, mem x (shrink defs calm n vs s A) = true -> mem x A = true.
Proof.
  induction n; intros vs s A; simpl; [split; intros; [apply mem_empty | rewrite mem_empty in *; discriminate] | ].
  destruct (filter _ _) as [ | y l] eqn:F.
- split; auto. intros x I. destruct (mem x A) eqn:M; auto. assert (X: In x nil) by (rewrite <- F; apply filter_In; auto). destruct X.
- destruct (IHn vs s (remove_all (y :: l) A)) as [IH1 IH2]. split; [exact IH1 | ]. intros x M. apply IH2, mem_remove in M. tauto.
Qed.

Lemma Af_right: forall f x, In x (others_in defs calm (vf f) (Af f) (fn_body f)) -> mem x (Af f) = false.
Proof. intros f. unfold Af, news. apply shrink_right. Qed.

Lemma Af_params: forall f x, mem x (Af f) = true -> ~ In x (var_names (fn_params f)).
Proof. intros f x M. unfold Af, news in M. apply shrink_right, mem_remove in M. tauto. Qed.

(** ** Before each statement

  The new statements before a statement come to their end, and what is known about the slots stays true. *)

Definition ag (f: function) : temp_env -> temp_env -> Prop := agree (added (first inf) (Lf f)).
Definition holds (f: function) := holds_all ge (first inf) (Lf f) (Af f) (of f).

Lemma own_some: forall f, of f = true -> Lf f <> nil.
Proof. unfold of. intros f O N. rewrite N, changes_none in O. discriminate. Qed.

Definition lose_right f := does_lose ge tge (first inf) (Lf f) (Af f) (of f) (Lf_numbered f).
Definition lose_new_right f := does_lose_new ge tge (first inf) (Lf f) (Af f) (of f) (Lf_numbered f).
Definition fetches_right f := does_fetches ge tge eq_refl same_symbols (first inf) (Lf f) (Af f) (of f) (Lf_numbered f) (Lf_different f) (Lf_low f) (Lf_loads f).

Lemma in_filter_or: forall {T} (q: T -> bool) l x, In x l -> In x (filter q l) \/ q x = false.
Proof. intros. destruct (q x) eqn:E; auto. left. apply filter_In; auto. Qed.

Lemma before_assign: forall f a e le m N le1, ag f le le1 -> holds f e le le1 m N ->
  exists le2, does tge (lost_by ce (Lf f) (vf f) (Af f) (of f) a) e m le1 le2 /\ ag f le le2 /\ holds f e le le2 m N
    /\ forall x, In x (Lf f) -> dead le2 x \/ misses_all ce (vf f) a (source x) = true \/ (of f = true /\ mine (Af f) nil true a = true /\ le2!(apart x) = Some (Vint Int.one)).
Proof.
  intros * AG H. unfold lost_by. destruct (of f && mine (Af f) nil true a) eqn:Q.
- apply andb_true_iff in Q. destruct Q as [O M].
  destruct (lose_new_right f e le m N (filter (fun x => negb (misses_all ce (vf f) a (source x))) (Lf f)) le1 O (incl_filter _ _) AG H) as (le2 & D & AG2 & H2 & Z & _).
  exists le2. split; auto. split; auto. split; auto. intros x I. destruct (in_filter_or (fun x => negb (misses_all ce (vf f) a (source x))) _ _ I) as [J | J].
  + destruct (Z _ J) as [X | X]; auto.
  + apply negb_false_iff in J. auto.
- destruct (lose_right f e le m N (filter (fun x => negb (misses_all ce (vf f) a (source x))) (Lf f)) le1 (incl_filter _ _) AG H) as (le2 & D & AG2 & H2 & Z & _).
  exists le2. split; auto. split; auto. split; auto. intros x I. destruct (in_filter_or (fun x => negb (misses_all ce (vf f) a (source x))) _ _ I) as [J | J]; auto.
  apply negb_false_iff in J. auto.
Qed.

Definition without (f: function) (o: option ident) (le': temp_env) : Prop :=
  forall x, o = Some x -> forall s, In s (Lf f) -> In x (temps_of (source s)) -> dead le' s.

Lemma before_with: forall f o e le m N le1, ag f le le1 -> holds f e le le1 m N ->
  exists le2, does tge (lost_with (Lf f) o) e m le1 le2 /\ ag f le le2 /\ holds f e le le2 m N /\ without f o le2 /\ forall x, In x (Lf f) -> le2!(value x) = le1!(value x).
Proof.
  intros * AG H. destruct o as [x | ].
- destruct (lose_right f e le m N (filter (fun s => listed x (temps_of (source s))) (Lf f)) le1 (incl_filter _ _) AG H) as (le2 & D & AG2 & H2 & Z & _ & _ & V).
  exists le2. split; [exact D | ]. split; auto. split; auto. split; [ | intros; apply V; auto]. intros y E s I T. inv E. apply Z, filter_In. split; auto. apply listed_in; auto.
- exists le1. split; [apply does_nil | ]. split; auto. split; auto. split; auto. intros y E. discriminate E.
Qed.

Lemma before_all: forall f e le m N le1, ag f le le1 -> holds f e le le1 m N ->
  exists le2, does tge (lost_all (Lf f)) e m le1 le2 /\ ag f le le2 /\ holds f e le le2 m N /\ forall x, In x (Lf f) -> dead le2 x.
Proof.
  intros * AG H. destruct (lose_right f e le m N (Lf f) le1 (incl_refl _) AG H) as (le2 & D & AG2 & H2 & Z & _). eauto 6.
Qed.

Lemma before_calling: forall f a e le m N le1, ag f le le1 -> holds f e le le1 m N ->
  exists le2, does tge (lost_calling defs (Lf f) a) e m le1 le2 /\ ag f le le2 /\ holds f e le le2 m N /\ (forall x, In x (Lf f) -> dead le1 x -> dead le2 x)
    /\ (releases defs a = true -> forall x, In x (Lf f) -> frail (source x) = true -> dead le2 x).
Proof.
  intros * AG H. unfold lost_calling. destruct (releases defs a).
- destruct (lose_right f e le m N (filter (fun s => frail (source s)) (Lf f)) le1 (incl_filter _ _) AG H) as (le2 & D & AG2 & H2 & Z & K & _).
  exists le2. split; [exact D | ]. split; auto. split; auto. split; auto. intros _ x I F. apply Z, filter_In. auto.
- exists le1. split; [apply does_nil | ]. split; auto. split; auto. split; auto. discriminate.
Qed.

Lemma before_got: forall f o e le m N le1, ag f le le1 -> holds f e le le1 m N ->
  exists le2, does tge (got w (Af f) (of f) o) e m le1 le2 /\ ag f le le2 /\ holds f e le le2 m N
    /\ (forall x, In x (Lf f) -> dead le1 x -> dead le2 x) /\ forall x, o = Some x -> mem x (Af f) = true -> of f = true -> le2!w = Some (Vint Int.zero).
Proof.
  intros * AG H. assert (NO: (forall x, o = Some x -> mem x (Af f) = true -> of f = true -> False) -> got w (Af f) (of f) o = nil).
  { unfold got. destruct o as [x | ]; auto. destruct (of f) eqn:O, (mem x (Af f)) eqn:M; simpl; auto. intros X. destruct (X x); auto. }
  destruct o as [x | ]; [destruct (of f) eqn:O; [destruct (mem x (Af f)) eqn:M | ] | ].
- unfold got. rewrite M. cbn [andb]. exists (PTree.set w (Vint Int.zero) le1).
  assert (OT: forall y, In y (Lf f) -> value y <> w /\ held y <> w /\ apart y <> w).
  { intros y I. destruct (held_other _ _ (Lf_numbered f) y y I I) as (_ & _ & A1 & _ & _ & A2 & _ & _ & A3). auto. }
  split; [apply does_one, finishes_flag | ]. split; [apply agree_set; auto; right; split; auto; apply own_some; auto | ].
  destruct H as [F Z G]. split; [constructor | split].
  + intros y I. destruct (OT y I) as (A1 & A2 & A3). eapply fact_same; [apply F; auto | ..]; apply PTree.gso; auto.
  + intros O' y I. destruct (OT y I) as (A1 & A2 & A3). rewrite PTree.gso; auto.
  + intros _ _. left. apply PTree.gss.
  + intros y I D. destruct (OT y I) as (A1 & A2 & A3). unfold dead. rewrite PTree.gso; auto.
  + intros. apply PTree.gss.
- rewrite NO by (intros; congruence). exists le1. split; [apply does_nil | ]. repeat split; auto; try apply H. intros. congruence.
- rewrite NO by (intros; congruence). exists le1. split; [apply does_nil | ]. repeat split; auto; try apply H. intros. congruence.
- exists le1. split; [apply does_nil | ]. repeat split; auto; try apply H. intros. congruence.
Qed.

(** The values that a condition reads. If one of them does not exist, or is a pointer that cannot be compared with [NULL], then the next step of [s] needs it. *)

Definition stops (e: env) (le: temp_env) (m: Mem.mem) (l: list expr) (s: statement) : Prop :=
  exists b, In b l /\ ~ valued ge e le m b /\ ((exists t, s = Sset t (as_number b)) \/ exists s1 s2, s = Sifthenelse (as_number b) s1 s2).

Lemma one_value: forall e le m a v w, reading a -> Loose.eval_expr ge e le m a v -> Loose.eval_expr ge e le m a w -> w = v.
Proof. intros * L. apply (proj1 (loose_one ge e le m a (reading_followed _ L))). Qed.

(** The variables of the slots have the values of what they stand for, if that is one of [r]. *)

Definition filled (l: list slot) (e: env) (le le': temp_env) (m: Mem.mem) (r: list expr) : Prop :=
  forall x, In x l -> In (source x) r -> exists v u, Loose.eval_expr ge e le m (source x) v /\ le'!(value x) = Some u /\ shown (typeof (source x)) v u.

Lemma filled_ready: forall f e le le' m r, filled (Lf f) e le le' m r -> ready_for ge e le le' m (Lf f) r.
Proof.
  intros * F x v I J E. destruct (F x I J) as (v' & u & E' & V & SH). exists u. split; auto. replace v with v'; auto.
  eapply one_value; [exact (Lf_loads _ _ I) | exact E | exact E'].
Qed.

Lemma valued_or_not: forall e le m a, reading a -> valued ge e le m a \/ ~ valued ge e le m a.
Proof.
  intros * R. destruct (proj1 (value_or_not ge e le m a (reading_followed _ R))) as [(v & E) | N].
- assert (ONE: forall w, Loose.eval_expr ge e le m a w -> w = v) by (intros w E'; eapply one_value; eauto).
  unfold valued, shown. destruct (whole (typeof a)); [left; exists v, v; auto | ]. destruct (tells_or_not v) as [(b & T) | T].
  + left. exists v, (Val.of_bool (negb b)). split; [auto | eauto].
  + right. intros (w & u & E' & b & T' & _). rewrite (ONE _ E') in T'. exact (T _ T').
- right. intros (w & u & E & _). exact (N _ E).
Qed.

Lemma first_without: forall e le m l, (forall x, In x l -> reading (source x)) ->
  (forall x, In x l -> valued ge e le m (source x))
  \/ exists l1 x l2, l = l1 ++ x :: l2 /\ (forall y, In y l1 -> valued ge e le m (source y)) /\ ~ valued ge e le m (source x).
Proof.
  induction l as [ | x l IH]; intros LD; [left; intros x [] | ].
  destruct (valued_or_not e le m (source x) (LD x (or_introl eq_refl))) as [E | N].
- destruct IH as [H | (l1 & y & l2 & -> & H & N)]; [intros; apply LD; right; auto | left | right].
  + intros y [<- | I]; auto.
  + exists (x :: l1), y, l2. split; [reflexivity | ]. split; auto. intros z [<- | I]; auto.
- right. exists nil, x, l. split; [reflexivity | ]. split; auto. intros y [].
Qed.

Lemma before_read: forall f r e le m le1, existing ge e le m -> ag f le le1 -> holds f e le le1 m (Mem.nextblock m) ->
  (exists le2, does tge (fetches w (Lf f) (of f) r) e m le1 le2 /\ ag f le le2 /\ holds f e le le2 m (Mem.nextblock m) /\ filled (Lf f) e le le2 m r)
  \/ ((exists b, In b r /\ ~ valued ge e le m b) /\ forall g s k, exists s1 k1 le2,
      star loose_step tge (State g (before (fetches w (Lf f) (of f) r) s) k e le1 m) E0 (State g s1 k1 e le2 m) /\ ag f le le2 /\ stops e le m r s1).
Proof.
  intros * EX AG H. unfold fetches. set (l := filter (fun x => among (source x) r) (Lf f)).
  assert (IN: forall x, In x l -> In x (Lf f) /\ In (source x) r).
  { intros x I. apply filter_In in I. destruct I as [I J]. apply among_in in J. auto. }
  assert (ND: NoDup l) by (apply NoDup_filter, Lf_once).
  destruct (first_without e le m l) as [V | (l1 & x & l2 & E & V & N)]; [intros x I; apply (Lf_loads f), IN; auto | left | right].
- destruct (fetches_right f e le m l le1 EX ND (fun x I => proj1 (IN x I)) AG H V) as (le2 & D & AG2 & H2 & R & _).
  exists le2. split; [exact D | ]. split; auto. split; auto. intros x I J.
  assert (K: In x l) by (apply filter_In; split; auto; apply among_in; auto). destruct (V x K) as (v & _ & E & _). destruct (R x v K E) as (u & U & SH). exists v, u. auto.
- assert (K: In x l) by (rewrite E; apply in_or_app; right; left; auto). destruct (IN x K) as [K1 K2].
  split; [eauto | ].
  intros g s k. rewrite E in ND. assert (ND1: NoDup l1) by (eapply NoDup_app_remove_r; eauto).
  destruct (fetches_right f e le m l1 le1 EX ND1) as (le2 & D & AG2 & H2 & _); auto; [intros y I; apply IN; rewrite E; apply in_or_app; auto | ].
  rewrite E, map_app, before_app. cbn [map].
  destruct (all_facts _ _ _ _ _ _ _ _ _ _ H2 x K1) as [F | [F (P & v1 & (u1 & V1 & SH1) & ST & _)]].
  + do 3 eexists. split; [eapply star_trans; [apply D | | reflexivity] | split; [exact AG2 | ]].
    * eapply star_left; [apply step2_loose; constructor | | reflexivity]. eapply star_left; [apply step2_loose; eapply step_ifthenelse with (b := false); [constructor; exact F | reflexivity] | | reflexivity].
      apply star_one, step2_loose. constructor.
    * exists (source x). split; auto. split; auto. unfold read_into, as_number. destruct (whole (typeof (source x))); cbn [andb]; [destruct (negb _) | ]; eauto.
  + destruct (to_variable (source x)) eqn:TV.
    * pose proof TV as TV'. apply andb_true_iff in TV'. destruct TV' as [CT _].
      assert (Z: exists z, u1 = Val.of_bool z).
      { unfold shown in SH1. rewrite (compares_whole _ CT) in SH1. subst u1. eapply still_bool; eauto. }
      destruct Z as (z & ->).
      exists (if z then Sifthenelse (source x) Sskip forever else Sifthenelse (source x) forever Sskip). do 2 eexists.
      split; [eapply star_trans; [apply D | | reflexivity] | split; [exact AG2 | ]].
      -- eapply star_left; [apply step2_loose; constructor | | reflexivity].
         eapply star_left; [apply step2_loose; eapply step_ifthenelse with (b := true); [constructor; exact F | reflexivity] | | reflexivity].
         apply star_one, step2_loose. rewrite TV. unfold confirm. destruct z;
         [eapply step_ifthenelse with (b := true) | eapply step_ifthenelse with (b := false)]; try (constructor; exact V1); reflexivity.
      -- exists (source x). split; auto. split; auto. right. unfold as_number. rewrite (compares_whole _ CT). destruct z; eauto.
    * do 3 eexists. split; [eapply star_trans; [apply D | | reflexivity] | split; [exact AG2 | ]].
      -- eapply star_left; [apply step2_loose; constructor | | reflexivity]. apply star_one, step2_loose. eapply step_ifthenelse with (b := true); [constructor; exact F | reflexivity].
      -- rewrite TV. exists (source x). eauto 6.
Qed.

(** ** Both programs together

  A function that is called where flags of the caller must stay as they are changes no memory that was there before. A [guard] says so for a running function: if [must] is
  [true], it only changes blocks from [floor] on. If [fresh] is [true], and its result is a pointer, it points to one of these. If [firm] is [true], it releases no memory that was there before, either. *)

Record guard : Type := mk_guard { must : bool; floor : block; fresh : bool; firm : bool }.

Definition above (N: block) (v: val) : Prop := into (fun b => Ple N b) v.

Definition right (f: function) (g: guard) (names others: list ident) (calm gives: bool) : Prop :=
  low (added (first inf) (Lf f)) names /\ (forall x, In x others -> mem x (Af f) = false) /\ (must g = true -> calm = true) /\ (fresh g = true -> gives = true).

Definition fits (f: function) (g: guard) (s: statement) : Prop :=
  right f g (names_in s) (others_in defs calm (vf f) (Af f) s) (calm_in defs calm (vf f) (Af f) s) (gives_in (Af f) s).

Definition fits_cases (f: function) (g: guard) (sl: labeled_statements) : Prop :=
  right f g (names_cases sl) (others_cases defs calm (vf f) (Af f) sl) (calm_cases defs calm (vf f) (Af f) sl) (gives_cases (Af f) sl).

Lemma right_two: forall f g n1 n2 o1 o2 c1 c2 g1 g2, right f g (n1 ++ n2) (o1 ++ o2) (c1 && c2) (g1 && g2) <-> right f g n1 o1 c1 g1 /\ right f g n2 o2 c2 g2.
Proof.
  unfold right. intros. rewrite low_app, !andb_true_iff. split.
- intros ((A1 & A2) & B & C & D). split; (split; [auto | split; [intros; apply B, in_or_app; auto | split; intros X; [apply C in X | apply D in X]; tauto]]).
- intros ((A1 & B1 & C1 & D1) & (A2 & B2 & C2 & D2)). split; auto. split; [intros x I; apply in_app_or in I; destruct I; auto | auto].
Qed.

Lemma right_names: forall f g n1 n o c gi, right f g (n1 ++ n) o c gi <-> low (added (first inf) (Lf f)) n1 /\ right f g n o c gi.
Proof. unfold right. intros. rewrite low_app. tauto. Qed.

Lemma fits_none: forall f g, right f g nil nil true true.
Proof. intros. split; [intros x [] | split; [intros x [] | auto]]. Qed.

Lemma fits_seq: forall f g s1 s2, fits f g (Ssequence s1 s2) <-> fits f g s1 /\ fits f g s2.
Proof. intros. apply right_two. Qed.

Lemma fits_loop: forall f g s1 s2, fits f g (Sloop s1 s2) <-> fits f g s1 /\ fits f g s2.
Proof. intros. apply right_two. Qed.

Lemma fits_if: forall f g a s1 s2, fits f g (Sifthenelse a s1 s2) <-> low (added (first inf) (Lf f)) (temps_of a) /\ fits f g s1 /\ fits f g s2.
Proof. intros. unfold fits. simpl. rewrite right_names, right_two. tauto. Qed.

Lemma fits_more: forall f g c s sl, fits_cases f g (LScons c s sl) <-> fits f g s /\ fits_cases f g sl.
Proof. intros. apply right_two. Qed.

Lemma fits_switch: forall f g a sl, fits f g (Sswitch a sl) <-> low (added (first inf) (Lf f)) (temps_of a) /\ fits_cases f g sl.
Proof. intros. apply right_names. Qed.

Lemma fits_list: forall f g sl, fits_cases f g sl -> fits f g (seq_of_labeled_statement sl).
Proof. induction sl; intros F; [apply fits_none | ]. apply fits_more in F. simpl. apply fits_seq. tauto. Qed.

Lemma fits_select: forall f g n sl, fits_cases f g sl -> fits_cases f g (select_switch n sl).
Proof.
  intros f g n sl F. unfold select_switch.
  assert (D: fits_cases f g (select_switch_default sl)) by (induction sl as [ | [k | ] s sl IH]; simpl; auto; apply fits_more in F; tauto).
  destruct (select_switch_case n sl) as [sl' | ] eqn:E; auto. revert E F. clear D.
  induction sl as [ | [k | ] s sl IH]; simpl; intros E F; [discriminate | destruct (zeq k n); [inv E; auto | ] | ]; apply fits_more in F; tauto.
Qed.

(** What is known about the function that is running. *)

Record frame (f: function) (g: guard) (e: env) (le: temp_env) : Prop := {
  frame_env: declared f e;
  frame_blocks: must g = true -> forall x b ty, e!x = Some (b, ty) -> Ple (floor g) b;
  frame_new: must g = true -> forall x v, mem x (Af f) = true -> le!x = Some v -> above (floor g) v;
  frame_body: fits f g (fn_body f);
  frame_fresh: fresh g = true -> must g = true;
  frame_firm: firm g = false }.

Definition bd (f: function) (s s2: statement) : statement := before (again defs calm ce (Lf f) (vf f) (deciders_of f) (asked_by f) (Sloop s s2)) (sv f s).

Section CONTS.

Variable m: Mem.mem.

Inductive conts : function -> guard -> cont -> cont -> Prop :=
  | conts_stop: forall f g, conts f g Kstop Kstop
  | conts_seq: forall f g s k k', fits f g s -> conts f g k k' -> conts f g (Kseq s k) (Kseq (sv f s) k')
  | conts_loop1: forall f g s1 s2 k k', fits f g s1 -> fits f g s2 -> conts f g k k' -> conts f g (Kloop1 s1 s2 k) (Kloop1 (bd f s1 s2) (sv f s2) k')
  | conts_loop2: forall f g s1 s2 k k', fits f g s1 -> fits f g s2 -> conts f g k k' -> conts f g (Kloop2 s1 s2 k) (Kloop2 (bd f s1 s2) (sv f s2) k')
  | conts_switch: forall f g k k', conts f g k k' -> conts f g (Kswitch k) (Kswitch k')
  | conts_call: forall f g o f1 g1 e le le' k k' N, conts f1 g1 k k' -> frame f1 g1 e le -> ag f1 le le' -> holds f1 e le le' m N ->
      (must g = true -> Ple N (floor g) /\ (must g1 = true -> Ple (floor g1) (floor g))) ->
      (must g = false -> must g1 = false /\ forall x, In x (Lf f1) -> dead le' x) ->
      firm g = true \/ (forall x, In x (Lf f1) -> frail (source x) = true -> dead le' x) ->
      without f1 o le' ->
      (forall x, o = Some x -> ~ added (first inf) (Lf f1) x /\ (mem x (Af f1) = true -> fresh g = true /\ (of f1 = true -> le'!w = Some (Vint Int.zero)))) ->
      (fresh g = true -> must g = true) ->
      conts f g (Kcall o f1 e le k) (Kcall o (fn f1) e le' k').

End CONTS.

Lemma conts_any: forall m f f1 g k k', conts m f g k k' -> is_call_cont k -> conts m f1 g k k'.
Proof. intros * C I. inv C; try destruct I; [constructor | econstructor; eauto]. Qed.

Lemma conts_is_call: forall m f g k k', conts m f g k k' -> is_call_cont k -> is_call_cont k'.
Proof. intros * C I. inv C; try destruct I; exact Logic.I. Qed.

Lemma conts_call_cont: forall m f g k k', conts m f g k k' -> conts m f g (call_cont k) (call_cont k').
Proof. induction 1; simpl; auto; econstructor; eauto. Qed.

(** The memory changes. *)

Lemma conts_change: forall m m1 f g k k', conts m f g k k' -> (must g = true -> kept (fun b => Plt b (floor g)) m m1) ->
  (firm g = true -> stays (fun b => Plt b (floor g)) m m1) -> conts m1 f g k k'.
Proof.
  induction 1; intros K ST; try (econstructor; eauto; fail).
  assert (NF: firm g1 = true -> stays (fun b => Plt b (floor g1)) m m1) by (rewrite (frame_firm _ _ _ _ H0); discriminate).
  destruct (must g) eqn:MU.
- destruct (H3 eq_refl) as [N1 N2]. econstructor; eauto; try congruence.
  + apply IHconts; [ | exact NF]. intros M1. eapply kept_less; [apply K; auto | ]. intros b B. eapply Plt_Ple_trans; eauto.
  + eapply holds_kept; [exact H2 | | | apply Ple_refl]; [eapply kept_less; [apply K; auto | ]; intros b B; eapply Plt_Ple_trans; eauto | ].
    destruct H5 as [FI | FI]; [left | right; exact FI]. intros b o3 B. apply ST; auto. eapply Plt_Ple_trans; eauto.
- destruct (H4 eq_refl) as [N1 N2]. eapply conts_call with (N := N); eauto; try congruence.
  + apply IHconts; [congruence | exact NF].
  + eapply holds_dead; eauto.
Qed.

Lemma conts_kept: forall m m1 f g k k', conts m f g k k' -> kept always m m1 -> firm g = false -> conts m1 f g k k'.
Proof. intros * C K FI. eapply conts_change; eauto; [ | congruence]. intros _. eapply kept_less; [exact K | ]. intros; exact Logic.I. Qed.

(** *** Shapes *)

Lemma save_seq: forall f sl, sv f (seq_of_labeled_statement sl) = seq_of_labeled_statement (svs f sl).
Proof. unfold sv, svs. induction sl; simpl; congruence. Qed.

Lemma save_select: forall f n sl, svs f (select_switch n sl) = select_switch n (svs f sl).
Proof.
  intros f n sl. unfold select_switch.
  assert (D: svs f (select_switch_default sl) = select_switch_default (svs f sl)).
  { unfold svs. induction sl as [ | [k | ] s sl IH]; simpl; auto. }
  assert (C: select_switch_case n (svs f sl) = option_map (svs f) (select_switch_case n sl)).
  { clear D. unfold svs. induction sl as [ | [k | ] s sl IH]; [reflexivity | | exact IH]. cbn. destruct (zeq k n); [reflexivity | exact IH]. }
  rewrite C. destruct (select_switch_case n sl); simpl; auto.
Qed.

Definition plain_ones (l: list statement) : Prop := forall s, In s l -> forall lb k, find_label lb s k = None.

Lemma label_before: forall lb l s k, plain_ones l -> find_label lb (before l s) k = find_label lb s k.
Proof.
  induction l as [ | a l IH]; intros s k P; [reflexivity | ]. simpl. rewrite (P a) by (left; auto). apply IH. intros b I. apply P. right; auto.
Qed.

Lemma plain_map: forall {T} (h: T -> statement) l, (forall x lb k, find_label lb (h x) k = None) -> plain_ones (map h l).
Proof. intros * H s I. apply in_map_iff in I. destruct I as (x & <- & _). auto. Qed.

Lemma plain_app: forall l l', plain_ones l -> plain_ones l' -> plain_ones (l ++ l').
Proof. intros * H H' s I. apply in_app_or in I. destruct I; auto. Qed.

Lemma plain_fetches: forall f a, plain_ones (fetches w (Lf f) (of f) a).
Proof. intros. apply plain_map. intros. unfold fetch, read_into. destruct (whole _ && _), (of f), (to_variable _); reflexivity. Qed.

Lemma plain_lost: forall f a, plain_ones (lost_by ce (Lf f) (vf f) (Af f) (of f) a).
Proof. intros. unfold lost_by. destruct (_ && _); apply plain_map; reflexivity. Qed.

Lemma plain_with: forall f o, plain_ones (lost_with (Lf f) o).
Proof. intros. destruct o; [apply plain_map; reflexivity | intros s []]. Qed.

Lemma plain_calling: forall f a, plain_ones (lost_calling defs (Lf f) a).
Proof. intros. unfold lost_calling. destruct (releases defs a); [apply plain_map; reflexivity | intros s []]. Qed.

Lemma plain_got: forall f o, plain_ones (got w (Af f) (of f) o).
Proof. intros. unfold got. destruct o; [destruct (_ && _) | ]; intros s I; [destruct I as [<- | []]; reflexivity | destruct I | destruct I]. Qed.

Lemma plain_all: forall f, plain_ones (lost_all (Lf f)).
Proof. intros. apply plain_map. reflexivity. Qed.

Lemma plain_again: forall f s, plain_ones (again defs calm ce (Lf f) (vf f) (deciders_of f) (asked_by f) s).
Proof. intros. apply plain_map. reflexivity. Qed.

Lemma plain_start: forall f, plain_ones (start w (Lf f) (of f)).
Proof.
  intros. unfold start. apply plain_app; [apply plain_all | ]. destruct (of f); [ | intros s []].
  apply plain_app; [apply plain_map; reflexivity | intros s [<- | []]; reflexivity].
Qed.

#[local] Hint Resolve plain_fetches plain_lost plain_with plain_calling plain_got plain_all plain_again plain_start plain_app : core.

(** What [goto] finds. *)

Definition finds (m: Mem.mem) (f: function) (g: guard) (x y: option (statement * cont)) : Prop :=
  match x with
  | Some (s, k) => exists k', y = Some (sv f s, k') /\ fits f g s /\ conts m f g k k'
  | None => y = None end.

Lemma save_label: forall m f g lb s k k', fits f g s -> conts m f g k k' -> finds m f g (find_label lb s k) (find_label lb (sv f s) k')
with save_label_cases: forall m f g lb sl k k', fits_cases f g sl -> conts m f g k k' -> finds m f g (find_label_ls lb sl k) (find_label_ls lb (svs f sl) k').
Proof.
- intros m f g lb. induction s; intros k k' F C; try reflexivity; unfold sv; cbn [save]; fold (sv f); fold (svs f).
  + rewrite label_before by auto. reflexivity.
  + destruct (to_decide (deciders_of f) i e); rewrite label_before by auto; reflexivity.
  + destruct (is_loud _); rewrite label_before by auto; reflexivity.
  + rewrite label_before by auto. reflexivity.
  + apply fits_seq in F. destruct F as [F1 F2]. pose proof (IHs1 (Kseq s2 k) (Kseq (sv f s2) k') F1 ltac:(constructor; auto)) as X. simpl.
    destruct (find_label lb s1 _) as [[s' k1] | ]; simpl in X.
    * destruct X as (k2 & X & Y). change (save defs calm ce w (Lf f) (vf f) (Af f) (deciders_of f) (asked_by f) (of f)) with (sv f). rewrite X. simpl. eauto.
    * change (save defs calm ce w (Lf f) (vf f) (Af f) (deciders_of f) (asked_by f) (of f)) with (sv f). rewrite X. apply IHs2; auto.
  + rewrite label_before by auto. apply fits_if in F. destruct F as (_ & F1 & F2). pose proof (IHs1 k k' F1 C) as X. simpl.
    destruct (find_label lb s1 _) as [[s' k1] | ]; simpl in X.
    * destruct X as (k2 & X & Y). change (save defs calm ce w (Lf f) (vf f) (Af f) (deciders_of f) (asked_by f) (of f)) with (sv f). rewrite X. simpl. eauto.
    * change (save defs calm ce w (Lf f) (vf f) (Af f) (deciders_of f) (asked_by f) (of f)) with (sv f). rewrite X. apply IHs2; auto.
  + apply fits_loop in F. destruct F as [F1 F2]. pose proof (IHs1 (Kloop1 s1 s2 k) (Kloop1 (bd f s1 s2) (sv f s2) k') F1 ltac:(constructor; auto)) as X. simpl.
    match goal with |- finds _ _ _ _ ?y => change y with (match find_label lb (bd f s1 s2) (Kloop1 (bd f s1 s2) (sv f s2) k') with Some sk => Some sk | None => find_label lb (sv f s2) (Kloop2 (bd f s1 s2) (sv f s2) k') end) end.
    assert (E: find_label lb (bd f s1 s2) (Kloop1 (bd f s1 s2) (sv f s2) k') = find_label lb (sv f s1) (Kloop1 (bd f s1 s2) (sv f s2) k')) by (apply label_before; auto). rewrite E.
    destruct (find_label lb s1 _) as [[s' k1] | ]; simpl in X.
    * destruct X as (k2 & X & Y). rewrite X. simpl. eauto.
    * rewrite X. apply IHs2; auto. constructor; auto.
  + apply fits_switch in F. simpl. apply save_label_cases; [tauto | constructor; auto].
  + simpl. destruct (ident_eq lb l); [simpl; eauto | apply IHs; auto].
- intros m f g lb. induction sl; intros k k' F C; [reflexivity | ]. apply fits_more in F. destruct F as [F1 F2].
  change (svs f (LScons o s sl)) with (LScons o (sv f s) (svs f sl)). cbn [find_label_ls]. rewrite <- save_seq.
  pose proof (save_label m f g lb s (Kseq (seq_of_labeled_statement sl) k) (Kseq (sv f (seq_of_labeled_statement sl)) k') F1 ltac:(constructor; auto using fits_list)) as X.
  destruct (find_label lb s _) as [[s' k1] | ]; simpl in X.
  + destruct X as (k2 & X & Y). rewrite X. simpl. eauto.
  + rewrite X. apply IHsl; auto.
Qed.

(** *** States *)

Definition callee_ok (g: guard) (fd: fundef) : Prop :=
  match fd with
  | Internal f => (must g = true -> calm_function defs calm (fresh g) f = true) /\ firm g = false
  | External ef _ _ _ => (must g = true -> ef = EF_malloc \/ ((ef = EF_free /\ firm g = false \/ only_reads ef) /\ fresh g = false)) /\ (firm g = true -> must g = true)
  end.

Inductive sim : state -> state -> Prop :=
  | sim_state: forall f s k e le m k' le' g, conts m f g k k' -> frame f g e le -> fits f g s -> ag f le le' -> holds f e le le' m (Mem.nextblock m) ->
      (must g = true -> Ple (floor g) (Mem.nextblock m)) -> sim (State f s k e le m) (State (fn f) (sv f s) k' e le' m)
  | sim_call: forall f fd args k k' m g, conts m f g k k' -> is_call_cont k -> callee_ok g fd -> (fresh g = true -> must g = true) ->
      (must g = true -> Ple (floor g) (Mem.nextblock m)) -> sim (Callstate fd args k m) (Callstate (fdef fd) args k' m)
  | sim_return: forall f v k k' m g, conts m f g k k' -> is_call_cont k -> (fresh g = true -> above (floor g) v) ->
      (must g = true -> Ple (floor g) (Mem.nextblock m)) -> sim (Returnstate v k m) (Returnstate v k' m).

Lemma locals: forall f e, declared f e -> forall x b ty, e!x = Some (b, ty) -> listed x (vf f) = true.
Proof.
  intros f e D x b ty E. destruct (listed x (vf f)) eqn:X; auto. assert (N: e!x = None) by (apply D; intros I; apply listed_in in I; unfold vf in X; congruence). congruence.
Qed.

Lemma own_block: forall f g e le m a b o bf, frame f g e le -> must g = true -> mine (Af f) (vf f) true a = true -> Loose.eval_lvalue ge e le m a b o bf -> Ple (floor g) b.
Proof.
  intros * [D B N _ _] MU M E. refine (proj2 (mine_right ge e (Af f) (vf f) (fun b => Ple (floor g) b) le m _ _ a) b o bf M E).
- intros. eapply N; eauto.
- intros x L. destruct (e!x) as [[b1 ty1] | ] eqn:X; [eauto | ]. apply D in X. apply listed_in in L. contradiction.
Qed.

Lemma own_value: forall f e le m a v (Q: block -> Prop), (forall x u, mem x (Af f) = true -> le!x = Some u -> into Q u) -> mine (Af f) nil false a = true -> Loose.eval_expr ge e le m a v -> into Q v.
Proof. intros * N M E. refine (proj1 (mine_right ge e (Af f) nil Q le m N _ a) v M E). intros x L. discriminate L. Qed.

Lemma effect_right: forall f e le m a a' v fd N, declared f e -> reads ge e le m a a' -> Clight.eval_expr ge e le m a' v -> Genv.find_funct ge v = Some fd ->
  is_loud (effect_of defs calm (vf f) a) = false -> callee_ok (mk_guard true N (is_new (effect_of defs calm (vf f) a)) (negb (releases defs a))) fd.
Proof.
  intros * D R E FF L. destruct a; try discriminate L. destruct t; try discriminate L. inv R. unfold effect_of, releases in *.
  destruct (listed i (vf f)) eqn:LI; try discriminate L.
  assert (EN: e!i = None) by (apply D; intros I; apply listed_in in I; unfold vf in LI; congruence).
  pose proof (name_found p _ _ _ _ _ _ _ _ _ EN E FF) as X. change (definitions (facts_in p)) with (PTree_Properties.of_list (prog_defs p)) in X. rewrite <- defs_are in X. rewrite X in *.
  destruct fd as [f1 | ef tys ty cc].
- destruct (calm!i) as [b | ] eqn:CA; try discriminate L. destruct (calm_is _ _ CA) as [(f2 & Y & Z) | (ef & tys & ty & cc & Y & _)]; rewrite X in Y; inv Y. simpl. split; [intros _; destruct b; exact Z | reflexivity].
- destruct ef; try discriminate L; simpl; [ | auto | auto 8]. destruct (calm!i) as [[ | ] | ] eqn:CA; try discriminate L.
  destruct (calm_is _ _ CA) as [(f2 & Y & Z) | (ef & tys1 & ty1 & cc1 & Y & _ & Z)]; rewrite X in Y; inv Y. simpl. auto.
Qed.

Ltac by_calm F MU := let X := fresh "CM" in assert (X := proj1 (proj2 (proj2 F)) MU); cbn [calm_in] in X.

Lemma star_then: forall l s f k e m le1 le2 t q, does tge l e m le1 le2 -> star loose_step tge (State f s k e le2 m) t q -> star loose_step tge (State f (before l s) k e le1 m) t q.
Proof. intros. eapply star_trans; eauto. Qed.

Lemma frame_set: forall f g e le x v, frame f g e le -> (must g = true -> mem x (Af f) = true -> above (floor g) v) -> frame f g e (PTree.set x v le).
Proof.
  intros * [D B N BO FS] V. constructor; auto. intros MU y u M U. rewrite PTree.gsspec in U. destruct (peq y x); [inv U; auto | eauto].
Qed.

Lemma low_one: forall f g s x, fits f g s -> In x (names_in s) -> ~ added (first inf) (Lf f) x.
Proof. intros * F I. apply F. exact I. Qed.

Lemma step_assign: forall f g a1 a2 a1' a2' k e le m b o bf v2 v m' k' le', reads ge e le m a1 a1' -> reads ge e le m a2 a2' ->
  Clight.eval_lvalue ge e le m a1' b o bf -> Clight.eval_expr ge e le m a2' v2 -> sem_cast v2 (typeof a2') (typeof a1') m = Some v -> assign_loc ge (typeof a1') m b o bf v m' ->
  conts m f g k k' -> frame f g e le -> fits f g (Sassign a1 a2) -> ag f le le' -> holds f e le le' m (Mem.nextblock m) -> (must g = true -> Ple (floor g) (Mem.nextblock m)) ->
  exists q', star loose_step tge (State (fn f) (sv f (Sassign a1 a2)) k' e le' m) E0 q' /\ sim (State f Sskip k e le m') q'.
Proof.
  intros * R1 R2 E1 E2 CA AS C FR F AG H FL.
  destruct (before_assign f a1 _ _ _ _ _ AG H) as (le2 & D & AG2 & H2 & X).
  destruct (low_app (added (first inf) (Lf f)) (temps_of a1) (temps_of a2)) as [LA _]. destruct (LA (proj1 F)) as [L1 L2]. clear LA.
  destruct (low_reads ge tge eq_refl same_symbols _ _ _ _ _ AG2 _ _ R1 L1) as [S1 M1]. destruct (low_reads ge tge eq_refl same_symbols _ _ _ _ _ AG2 _ _ R2 L2) as [S2 M2].
  pose proof (proj2 (reads_eval _ _ _ _ _ _ R1) _ _ _ E1) as LV. rewrite (reads_type _ _ _ _ _ _ R1) in AS. destruct (assign_other _ _ _ _ _ _ _ _ AS) as [NB OT].
  eexists. split.
- change (sv f (Sassign a1 a2)) with (before (lost_by ce (Lf f) (vf f) (Af f) (of f) a1) (Sassign a1 a2)). eapply star_then; [exact D | ].
  apply star_one. eapply loose_state; [apply in_assign; eauto | ]. apply full_other; [reflexivity | ]. econstructor.
  + eapply (low_place ge tge eq_refl same_symbols); eauto.
  + eapply (low_value ge tge eq_refl same_symbols); eauto.
  + exact CA.
  + rewrite (reads_type _ _ _ _ _ _ R1). apply (keep_assign ge tge eq_refl). exact AS.
- change Sskip with (sv f Sskip) at 2. econstructor.
  + eapply conts_change; [exact C | | rewrite (frame_firm _ _ _ _ FR); discriminate]. intros MU c b' o' v' PB LD. rewrite <- LD. symmetry. apply OT. left. intros ->.
    by_calm F MU. pose proof (own_block _ _ _ _ _ _ _ _ _ FR MU CM LV). eapply Plt_strict. eapply Plt_Ple_trans; eauto.
  + exact FR.
  + apply fits_none.
  + exact AG2.
  + eapply holds_assign; eauto using (Lf_loads f). eapply locals. apply FR.
  + intros MU. rewrite NB. auto.
Qed.

Lemma new_given: forall f g x a, fits f g (Sset x a) -> mem x (Af f) = true -> mine (Af f) nil false a = true.
Proof.
  intros * F M. destruct F as (_ & O & _). cbn [others_in] in O. rewrite M in O. destruct (mine (Af f) nil false a); auto. exfalso.
  rewrite (O x (or_introl eq_refl)) in M. discriminate M.
Qed.

Lemma step_set: forall f g x a a' k e le m v k' le', existing ge e le m -> reads ge e le m a a' -> Clight.eval_expr ge e le m a' v ->
  conts m f g k k' -> frame f g e le -> fits f g (Sset x a) -> ag f le le' -> holds f e le le' m (Mem.nextblock m) -> (must g = true -> Ple (floor g) (Mem.nextblock m)) ->
  exists q', star loose_step tge (State (fn f) (sv f (Sset x a)) k' e le' m) E0 q' /\ sim (State f Sskip k e (PTree.set x v le) m) q'.
Proof.
  intros * EX R E C FR F AG H FL.
  assert (LO: low (added (first inf) (Lf f)) (temps_of a)) by (intros y I; apply F; right; exact I).
  assert (NX: ~ added (first inf) (Lf f) x) by (apply (low_one _ _ _ _ F); left; auto).
  pose proof (proj1 (reads_eval _ _ _ _ _ _ R) _ E) as LV.
  assert (DONE: forall le2, ag f le le2 -> holds f e le le2 m (Mem.nextblock m) -> without f (Some x) le2 ->
    sim (State f Sskip k e (PTree.set x v le) m) (State (fn f) (sv f Sskip) k' e (PTree.set x v le2) m)).
  { intros le2 AG2 H2 W. econstructor; eauto.
    - apply frame_set; auto. intros MU M. eapply own_value; [intros; eapply (frame_new _ _ _ _ FR); eauto | eapply new_given; eauto | exact LV].
    - apply fits_none.
    - apply agree_both; auto.
    - apply holds_set; auto; [intros; eapply W; eauto | ]. intros M _. left. intros Q N. eapply own_value; [exact N | eapply new_given; eauto | exact LV]. }
  unfold sv. cbn [save]. destruct (to_decide (deciders_of f) x a).
- destruct (before_read f (read_by a) _ _ _ _ EX AG H) as [(le2 & D & AG2 & H2 & FI) | [(b & I & N) _]]; [ | destruct N; eapply read_value; eauto].
  destruct (before_with f (Some x) _ _ _ _ _ AG2 H2) as (le3 & D3 & AG3 & H3 & W & V).
  assert (FI3: filled (Lf f) e le le3 m (read_by a)) by (intros y I J; rewrite V by auto; apply FI; auto).
  destruct (slots_read ge tge eq_refl same_symbols _ _ _ _ _ AG3 (Lf f) _ _ _ R E LO (filled_ready _ _ _ _ _ _ FI3)) as (a2 & R2 & E2).
  eexists. split; [eapply star_then; [eapply does_app; eauto | ] | apply DONE; eauto].
  apply star_one. eapply loose_state; [apply in_set; eauto | ]. apply full_other; [reflexivity | ]. constructor; auto.
- destruct (before_with f (Some x) _ _ _ _ _ AG H) as (le3 & D3 & AG3 & H3 & W & V).
  destruct (low_reads ge tge eq_refl same_symbols _ _ _ _ _ AG3 _ _ R LO) as [R2 M2].
  eexists. split; [eapply star_then; [exact D3 | ] | apply DONE; eauto].
  apply star_one. eapply loose_state; [apply in_set; eauto | ]. apply full_other; [reflexivity | ]. constructor.
  eapply (low_value ge tge eq_refl same_symbols); eauto.
Qed.

Lemma step_if: forall f g a a' s1 s2 b k e le m v k' le', existing ge e le m -> reads ge e le m a a' -> Clight.eval_expr ge e le m a' v -> bool_val v (typeof a') m = Some b ->
  conts m f g k k' -> frame f g e le -> fits f g (Sifthenelse a s1 s2) -> ag f le le' -> holds f e le le' m (Mem.nextblock m) -> (must g = true -> Ple (floor g) (Mem.nextblock m)) ->
  exists q', star loose_step tge (State (fn f) (sv f (Sifthenelse a s1 s2)) k' e le' m) E0 q' /\ sim (State f (if b then s1 else s2) k e le m) q'.
Proof.
  intros * EX R E BV C FR F AG H FL. apply fits_if in F. destruct F as (LO & F1 & F2).
  pose proof (proj1 (reads_eval _ _ _ _ _ _ R) _ E) as LV.
  destruct (before_read f (test_by a) _ _ _ _ EX AG H) as [(le2 & D & AG2 & H2 & FI) | [(c & I & N) _]];
    [ | destruct N; eapply test_value; eauto; rewrite <- (reads_type _ _ _ _ _ _ R); exact BV].
  destruct (test_read ge tge eq_refl same_symbols _ _ _ _ _ AG2 (Lf f) _ _ _ _ R E BV LO (filled_ready _ _ _ _ _ _ FI)) as (a2 & v2 & R2 & E2 & B2).
  exists (State (fn f) (sv f (if b then s1 else s2)) k' e le2 m). split; [ | econstructor; eauto; destruct b; auto].
  change (sv f (Sifthenelse a s1 s2)) with (before (fetches w (Lf f) (of f) (test_by a)) (Sifthenelse (test_slots (Lf f) a) (sv f s1) (sv f s2))).
  eapply star_then; [exact D | ]. apply star_one. eapply loose_state; [apply in_if; eauto | ]. apply full_other; [reflexivity | ].
  replace (sv f (if b then s1 else s2)) with (if b then sv f s1 else sv f s2) by (destruct b; reflexivity). econstructor; eauto.
Qed.

Lemma step_loop: forall f g s1 s2 k e le m k' le', 
  conts m f g k k' -> frame f g e le -> fits f g (Sloop s1 s2) -> ag f le le' -> holds f e le le' m (Mem.nextblock m) -> (must g = true -> Ple (floor g) (Mem.nextblock m)) ->
  exists q', star loose_step tge (State (fn f) (sv f (Sloop s1 s2)) k' e le' m) E0 q' /\ sim (State f s1 (Kloop1 s1 s2 k) e le m) q'.
Proof.
  intros * C FR F AG H FL. apply fits_loop in F. destruct F as [F1 F2].
  edestruct (lose_right f e le m) as (le2 & D & AG2 & H2 & _); [eapply incl_filter | exact AG | exact H | ].
  exists (State (fn f) (sv f s1) (Kloop1 (bd f s1 s2) (sv f s2) k') e le2 m). split; [ | econstructor; eauto; constructor; auto].
  change (sv f (Sloop s1 s2)) with (Sloop (bd f s1 s2) (sv f s2)). eapply star_left; [apply step2_loose; constructor | | reflexivity].
  unfold bd at 1, again. exact (D (fn f) (sv f s1) _).
Qed.

Lemma step_builtin: forall f g o ef tys al al' k e le m vl t v m' k' le', list_forall2 (reads ge e le m) al al' -> Clight.eval_exprlist ge e le m al' tys vl ->
  external_call ef ge vl m t v m' ->
  conts m f g k k' -> frame f g e le -> fits f g (Sbuiltin o ef tys al) -> ag f le le' -> holds f e le le' m (Mem.nextblock m) ->
  exists q', star loose_step tge (State (fn f) (sv f (Sbuiltin o ef tys al)) k' e le' m) t q' /\ sim (State f Sskip k e (set_opttemp o v le) m') q'.
Proof.
  intros * R E EC C FR F AG H.
  assert (MU: must g = false) by (destruct (must g) eqn:MU; auto; by_calm F MU; discriminate CM).
  destruct (before_all f _ _ _ _ _ AG H) as (le2 & D & AG2 & H2 & Z).
  destruct (proj1 (low_app (added (first inf) (Lf f)) _ _) (proj1 F)) as [_ LO].
  destruct (low_reads_list ge tge eq_refl same_symbols _ _ _ _ _ AG2 _ _ R LO) as [R2 M2].
  exists (State (fn f) (sv f Sskip) k' e (set_opttemp o v le2) m'). split.
- change (sv f (Sbuiltin o ef tys al)) with (before (lost_all (Lf f)) (Sbuiltin o ef tys al)). eapply star_then; [exact D | ].
  apply star_one. eapply loose_state; [apply in_builtin; eauto | ]. apply full_other; [reflexivity | ]. econstructor.
  + eapply (low_evals ge tge eq_refl same_symbols); eauto.
  + eapply external_call_symbols_preserved; [exact (Genv.senv_transf progmatch) | exact EC].
- assert (H3: holds f e le le2 m' (Mem.nextblock m')) by (eapply holds_dead; eauto).
  econstructor.
  + eapply conts_change; [exact C | congruence | rewrite (frame_firm _ _ _ _ FR); discriminate].
  + destruct o; simpl; auto. apply frame_set; auto. congruence.
  + apply fits_none.
  + destruct o; simpl; auto. apply agree_both; auto.
  + destruct o as [x | ]; simpl; auto. apply holds_set; auto.
    * apply (low_one _ _ _ _ F). left; auto.
    * intros M. rewrite (proj1 (proj2 F) x (or_introl eq_refl)) in M. discriminate M.
  + congruence.
Qed.

Lemma step_call: forall f g o a al a' al' k e le m vf vl fd tys tyres cconv more k' le', reads ge e le m a a' -> list_forall2 (reads ge e le m) al al' ->
  classify_fun (typeof a') = fun_case_f tys tyres cconv -> Clight.eval_expr ge e le m a' vf -> Clight.eval_exprlist ge e le m al' (tys ++ more) vl ->
  Genv.find_funct ge vf = Some fd -> type_of_fundef fd = Tfunction tys tyres cconv -> more = nil \/ cc_vararg cconv <> None ->
  conts m f g k k' -> frame f g e le -> fits f g (Scall o a al) -> ag f le le' -> holds f e le le' m (Mem.nextblock m) -> (must g = true -> Ple (floor g) (Mem.nextblock m)) ->
  exists q', star loose_step tge (State (fn f) (sv f (Scall o a al)) k' e le' m) E0 q' /\ sim (Callstate fd (received fd tys vl) (Kcall o f e le k) m) q'.
Proof.
  intros * R RL CF E EL FF TF MO C FR F AG H FL.
  assert (LO: low (added (first inf) (Lf f)) (temps_of a) /\ low (added (first inf) (Lf f)) (flat_map temps_of al)).
  { pose proof (proj1 F) as X. cbn [names_in] in X. rewrite !low_app in X. tauto. }
  destruct LO as [L1 L2].
  assert (GO: forall le2 g2, ag f le le2 -> does tge (if is_loud (effect_of defs calm (vf f) a) then lost_all (Lf f) else lost_with (Lf f) o ++ lost_calling defs (Lf f) a ++ got w (Af f) (of f) o) e m le' le2 ->
    callee_ok g2 fd -> (must g2 = true -> Ple (floor g2) (Mem.nextblock m)) -> (fresh g2 = true -> must g2 = true) ->
    conts m f g2 (Kcall o f e le k) (Kcall o (fn f) e le2 k') ->
    exists q', star loose_step tge (State (fn f) (sv f (Scall o a al)) k' e le' m) E0 q' /\ sim (Callstate fd (received fd tys vl) (Kcall o f e le k) m) q').
  { intros le2 g2 AG2 D CO FL2 FS C2.
    destruct (low_reads ge tge eq_refl same_symbols _ _ _ _ _ AG2 _ _ R L1) as [S1 M1]. destruct (low_reads_list ge tge eq_refl same_symbols _ _ _ _ _ AG2 _ _ RL L2) as [S2 M2].
    exists (Callstate (fdef fd) (received fd tys vl) (Kcall o (fn f) e le2 k') m). split; [ | econstructor; eauto; exact Logic.I].
    replace (sv f (Scall o a al)) with (before (if is_loud (effect_of defs calm (vf f) a) then lost_all (Lf f) else lost_with (Lf f) o ++ lost_calling defs (Lf f) a ++ got w (Af f) (of f) o) (Scall o a al))
      by (unfold sv; cbn [save]; destruct (is_loud _); reflexivity).
    eapply star_then; [exact D | ]. apply star_one. eapply loose_state; [apply in_call; eauto | ]. rewrite <- (same_received fd tys vl). eapply full_call.
    - exact CF.
    - eapply (low_value ge tge eq_refl same_symbols); eauto.
    - eapply (low_evals ge tge eq_refl same_symbols); eauto.
    - apply (Genv.find_funct_transf progmatch). exact FF.
    - rewrite same_type. exact TF.
    - exact MO. }
  assert (OT: forall x, o = Some x -> mem x (Af f) = true -> is_new (effect_of defs calm (vf f) a) = true).
  { intros x -> M. pose proof (proj1 (proj2 F)) as X. cbn [others_in] in X. destruct (is_new _); auto. rewrite (X x (or_introl eq_refl)) in M. discriminate M. }
  assert (NX: forall x, o = Some x -> ~ added (first inf) (Lf f) x) by (intros x ->; apply (low_one _ _ _ _ F); left; auto).
  destruct (is_loud (effect_of defs calm (vf f) a)) eqn:LD.
- assert (MU: must g = false) by (destruct (must g) eqn:MU; auto; by_calm F MU; rewrite LD in CM; discriminate CM).
  destruct (before_all f _ _ _ _ _ AG H) as (le2 & D & AG2 & H2 & Z).
  apply (GO le2 (mk_guard false 1%positive false false)); auto; try (simpl; congruence); [destruct fd; simpl; split; auto; congruence | ].
  eapply conts_call; eauto; try (simpl; congruence).
  + intros x _ s I _. auto.
  + intros x X. split; auto. intros M. specialize (OT x X M). destruct (effect_of _ _ _ _); discriminate.
- destruct (before_with f o _ _ _ _ _ AG H) as (le1 & D1 & AG1 & H1 & W1 & _). destruct (before_calling f a _ _ _ _ _ AG1 H1) as (le3 & D3 & AG3 & H3 & Z3 & FZ).
  destruct (before_got f o _ _ _ _ _ AG3 H3) as (le2 & D2 & AG2 & H2 & Z & G).
  apply (GO le2 (mk_guard true (Mem.nextblock m) (is_new (effect_of defs calm (vf f) a)) (negb (releases defs a)))); auto.
  + eapply does_app; [exact D1 | eapply does_app; eauto].
  + eapply effect_right; eauto. apply FR.
  + intros _. apply Ple_refl.
  + eapply conts_call; eauto; try (simpl; congruence).
    * intros _. split; [apply Ple_refl | auto].
    * cbn [firm]. destruct (releases defs a); auto.
    * intros x X s I T. apply Z; auto. apply Z3; auto. eapply W1; eauto.
    * intros x X. split; auto. intros M. split; [simpl; eauto | intros O; eauto].
Qed.

(** *** The beginning of a function *)

Lemma undef_temps: forall l x v, (create_undef_temps l)!x = Some v -> v = Vundef.
Proof.
  induction l as [ | [y t] l IH]; intros x v E; simpl in E; [rewrite PTree.gempty in E; discriminate | ].
  rewrite PTree.gsspec in E. destruct (peq x y); [inv E; auto | eauto].
Qed.

Lemma more_undef: forall l l' x, ~ In x (var_names l') -> (create_undef_temps (l ++ l'))!x = (create_undef_temps l)!x.
Proof.
  induction l as [ | [y t] l IH]; intros l' x N; simpl; [ | rewrite !PTree.gsspec, IH; auto].
  rewrite PTree.gempty. induction l' as [ | [y t] l' IH']; simpl in *; [apply PTree.gempty | ]. rewrite PTree.gso by (intros ->; apply N; auto). apply IH'. tauto.
Qed.

Lemma bind_same: forall l vl le le1, bind_parameter_temps l vl le = Some le1 -> forall x, ~ In x (var_names l) -> le1!x = le!x.
Proof.
  induction l as [ | [y t] l IH]; intros vl le le1 B x N; destruct vl; simpl in *; try discriminate; [inv B; auto | ].
  rewrite (IH _ _ _ B) by tauto. apply PTree.gso. intros ->. apply N. auto.
Qed.

Lemma bind_both: forall new l vl le le1 le', bind_parameter_temps l vl le = Some le1 -> agree new le le' -> exists le1', bind_parameter_temps l vl le' = Some le1' /\ agree new le1 le1'.
Proof.
  induction l as [ | [y t] l IH]; intros vl le le1 le' B AG; destruct vl; simpl in *; try discriminate; [inv B; eauto | ].
  eapply IH; eauto. intros x N. rewrite !PTree.gsspec. destruct (peq x y); auto.
Qed.

Lemma more_added: forall f x, In x (var_names (more_temps w (Lf f) (of f))) -> added (first inf) (Lf f) x.
Proof.
  intros f x I. unfold more_temps, var_names in I. rewrite map_app in I. apply in_app_or in I. destruct I as [I | I].
- apply in_map_iff in I. destruct I as ([y t] & <- & I). apply in_flat_map in I. destruct I as (s & J & I). left. exists s. split; auto. simpl in *.
  destruct (of f); simpl in I; repeat (destruct I as [I | I]; [inv I; auto | ]); destruct I.
- destruct (of f) eqn:O; [ | destruct I]. destruct I as [<- | []]. right. split; [apply own_some; auto | reflexivity].
Qed.

Lemma entry: forall f vl m e le m1, function_entry2 ge f vl m e le m1 -> exists le', function_entry2 tge (fn f) vl m e le' m1 /\ ag f le le'
  /\ declared f e /\ (forall x v, mem x (Af f) = true -> le!x = Some v -> into (fun _ => False) v)
  /\ kept (fun b => Plt b (Mem.nextblock m)) m m1 /\ Ple (Mem.nextblock m) (Mem.nextblock m1) /\ (forall x b ty, e!x = Some (b, ty) -> Ple (Mem.nextblock m) b).
Proof.
  intros * E. inv E.
  assert (A0: ag f (create_undef_temps (fn_temps f)) (create_undef_temps (fn_temps f ++ more_temps w (Lf f) (of f)))).
  { intros x N. apply more_undef. intros I. apply N, more_added; auto. }
  match goal with B: bind_parameter_temps _ _ _ = Some _ |- _ => destruct (bind_both _ _ _ _ _ _ B A0) as (le' & B' & AG); rename B into BP end.
  match goal with X: alloc_variables _ _ _ _ _ _ |- _ => rename X into AL end.
  destruct (kept_variables _ _ _ _ _ _ AL) as (K & N & EB).
  exists le'. split; [ | split; [exact AG | split; [ | split; [ | split; [exact K | split; [exact N | ]]]]]].
- constructor; auto.
  + cbn [fn_temps fn_params fn]. unfold var_names in *. rewrite map_app. intros x y I J ->. apply in_app_or in J. destruct J as [J | J]; [eapply H1; eauto | ].
    apply (names_low f y); [unfold names_of; apply in_or_app; left; exact I | apply more_added; exact J].
  + apply (keep_alloc ge tge eq_refl). exact AL.
- intros x. rewrite (Bodies.alloc_names _ _ _ _ _ _ AL x). split; [tauto | intros X; split; [apply PTree.gempty | exact X]].
- intros x v M X. rewrite (bind_same _ _ _ _ BP x (Af_params _ _ M)) in X. apply undef_temps in X. subst v. exact Logic.I.
- intros x b ty X. destruct (EB _ _ _ X) as [Y | Y]; auto. rewrite PTree.gempty in Y. discriminate Y.
Qed.

Lemma before_start: forall f e le m N le1, ag f le le1 -> (forall x v, mem x (Af f) = true -> le!x = Some v -> into (fun _ => False) v) ->
  exists le2, does tge (start w (Lf f) (of f)) e m le1 le2 /\ ag f le le2 /\ holds f e le le2 m N.
Proof.
  intros * AG NP. destruct (set_all tge e m Int.zero held (Lf f) le1) as (le2 & D & Y & Z). change (map (fun x => set_flag (held x) Int.zero) (Lf f)) with (lost_all (Lf f)) in D.
  assert (AG2: ag f le le2) by (intros x N0; rewrite Z; [apply AG; auto | intros s I ->; apply N0, added_held; auto]).
  unfold start. destruct (of f) eqn:O.
- destruct (set_all tge e m Int.zero apart (Lf f) le2) as (le3 & D3 & Y3 & Z3).
  assert (OT: forall y, In y (Lf f) -> held y <> w /\ apart y <> w).
  { intros y I. destruct (held_other _ _ (Lf_numbered f) y y I I) as (_ & _ & A1 & _ & _ & A2 & _). auto. }
  assert (HA: forall x y, In x (Lf f) -> In y (Lf f) -> held x <> apart y) by (intros x y I J; apply (held_other _ _ (Lf_numbered f) y x J I)).
  exists (PTree.set w (Vint Int.one) le3). split; [eapply does_app; [exact D | eapply does_app; [exact D3 | apply does_one, finishes_flag]] | ]. split.
  + apply agree_set; [ | right; split; auto; apply own_some; auto]. intros x N0. rewrite Z3; [apply AG2; auto | intros s I ->; apply N0, added_apart; auto].
  + constructor.
    * intros x I. left. unfold dead. rewrite PTree.gso by (apply OT; auto). rewrite Z3; auto.
    * intros _ x I. left. rewrite PTree.gso by (apply OT; auto). auto.
    * intros _ _. right. split; [apply PTree.gss | auto].
- exists le2. rewrite app_nil_r. split; auto. split; auto. constructor; [intros x I; left; apply Y; auto | congruence | congruence].
Qed.

Lemma step_enter: forall f0 f g vl k k' m e le m1, function_entry2 ge f vl m e le m1 -> conts m f0 g k k' -> is_call_cont k -> callee_ok g (Internal f) -> (fresh g = true -> must g = true) ->
  (must g = true -> Ple (floor g) (Mem.nextblock m)) ->
  exists q', star loose_step tge (Callstate (fdef (Internal f)) vl k' m) E0 q' /\ sim (State f (fn_body f) k e le m1) q'.
Proof.
  intros * E C IC CO FS FL. destruct CO as [CO FI]. destruct (entry _ _ _ _ _ _ E) as (le' & E' & AG & D & NP & K & N & EB).
  destruct (before_start f e le m1 (Mem.nextblock m1) le' AG NP) as (le2 & D2 & AG2 & H2).
  exists (State (fn f) (sv f (fn_body f)) k' e le2 m1). split.
- simpl. rewrite save_is. eapply star_left; [apply loose_call; constructor; exact E' | | reflexivity]. exact (D2 (fn f) (sv f (fn_body f)) k').
- assert (F: fits f g (fn_body f)).
  { split; [apply body_low | split; [apply Af_right | ]]. simpl in CO. unfold calm_function in CO. split; [intros MU | intros FR; pose proof (FS FR) as MU];
    specialize (CO MU); apply andb_true_iff in CO; destruct CO as [C1 C2]; [exact C1 | rewrite FR in C2; exact C2]. }
  econstructor; eauto.
  + eapply conts_any; [ | exact IC]. eapply conts_change; [exact C | | congruence]. intros MU. eapply kept_less; [exact K | ]. intros b B. eapply Plt_Ple_trans; eauto.
  + constructor; auto.
    * intros MU x b ty X. eapply Ple_trans; [apply FL; auto | eauto].
    * intros MU x v M X. specialize (NP _ _ M X). destruct v; simpl in *; tauto.
  + intros MU. eapply Ple_trans; eauto.
Qed.

Lemma step_external: forall f0 ef tys ty cc g vl k k' m t v m1, external_call ef ge vl m t v m1 -> conts m f0 g k k' -> is_call_cont k -> callee_ok g (External ef tys ty cc) -> (fresh g = true -> must g = true) ->
  (must g = true -> Ple (floor g) (Mem.nextblock m)) ->
  exists q', star loose_step tge (Callstate (fdef (External ef tys ty cc)) vl k' m) t q' /\ sim (Returnstate v k m1) q'.
Proof.
  intros * E C IC CO FS FL. exists (Returnstate v k' m1). split.
- apply star_one, loose_call. constructor. eapply external_call_symbols_preserved; [exact (Genv.senv_transf progmatch) | exact E].
- simpl in CO. destruct CO as [CO FM]. destruct (must g) eqn:MU.
  + assert (LS: stays (fun b => Plt b (Mem.nextblock m)) m m1 -> firm g = true -> stays (fun b => Plt b (floor g)) m m1).
    { intros S0 _ b o B. apply S0. eapply Plt_Ple_trans; eauto. }
    destruct (CO eq_refl) as [-> | [[[-> FI] | OR] FR]].
    * destruct (malloc_does _ _ _ _ _ _ E) as (K & N & V & SS). econstructor; eauto.
      -- eapply conts_change; [exact C | | auto]. intros _. eapply kept_less; [exact K | ]. intros b B. eapply Plt_Ple_trans; eauto.
      -- intros _. destruct v; simpl in *; auto. eapply Ple_trans; eauto.
      -- intros _. eapply Ple_trans; eauto.
    * destruct (free_does _ _ _ _ _ _ E) as (K & N). econstructor; eauto; [eapply conts_kept; eauto | congruence | rewrite N; auto].
    * destruct (reader_does _ OR _ _ _ _ _ _ E) as (K & N & SS). apply (sim_return f0 v k k' m1 g); auto; [ | intros X; congruence | intros _; eapply Ple_trans; eauto].
      eapply conts_change; [exact C | | auto]. intros _. eapply kept_less; [exact K | ]. intros b B. eapply Plt_Ple_trans; eauto.
  + econstructor; eauto; [eapply conts_change; [exact C | congruence | intros FI; discriminate (FM FI)] | intros FR; discriminate (FS FR) | congruence].
Qed.

Lemma step_back: forall f0 g v o f e le k q' m, conts m f0 g (Kcall o f e le k) q' -> (fresh g = true -> above (floor g) v) -> (must g = true -> Ple (floor g) (Mem.nextblock m)) ->
  exists q1, star loose_step tge (Returnstate v q' m) E0 q1 /\ sim (State f Sskip k e (set_opttemp o v le) m) q1.
Proof.
  intros * C V FL. inversion C as [ | | | | | f9 g9 o9 f1 g1 e9 le9 le' k9 k' N C1 FR AG H M1 M0 FI W X FS]; subst.
  exists (State (fn f) (sv f Sskip) k' e (set_opttemp o v le') m). split; [apply star_one, loose_return; constructor | ].
  assert (SET: holds f e (set_opttemp o v le) (set_opttemp o v le') m (Mem.nextblock m)).
  { destruct (must g) eqn:MU.
    - destruct (M1 eq_refl) as [N1 _]. apply holds_kept with (m := m) (N := N); [ | intros c b o' u _ L; exact L | left; intros b o' _; reflexivity | eapply Ple_trans; eauto].
      destruct o as [x | ]; simpl; auto. destruct (X x eq_refl) as [NX XA]. apply holds_set; auto; [intros; eapply W; eauto | ].
      intros M O. right. destruct (XA M) as [FG WZ]. split; auto. specialize (V FG). destruct v; simpl in *; auto. intros PL. eapply Plt_strict. eapply Plt_Ple_trans; [exact PL | eapply Ple_trans; eauto].
    - destruct (M0 eq_refl) as [_ Z]. assert (H1: holds f e le le' m (Mem.nextblock m)) by (eapply holds_dead; eauto).
      destruct o as [x | ]; simpl; auto. destruct (X x eq_refl) as [NX XA]. apply holds_set; auto. intros M O. destruct (XA M) as [FG _]. discriminate (FS FG). }
  assert (UP: must g1 = true -> must g = true /\ Ple (floor g1) (floor g)).
  { intros U. destruct (must g) eqn:MU; [split; auto; apply M1; auto | destruct (M0 eq_refl); congruence]. }
  econstructor; eauto.
- destruct o as [x | ]; simpl; auto. destruct (X x eq_refl) as [NX XA]. apply frame_set; auto. intros U M. destruct (UP U) as [_ UF]. destruct (XA M) as [FG _].
  specialize (V FG). destruct v; simpl in *; auto. eapply Ple_trans; eauto.
- apply fits_none.
- destruct o; simpl; auto. apply agree_both; auto.
- intros U. destruct (UP U) as [U1 U2]. eapply Ple_trans; eauto.
Qed.

(** *** Every step *)

Theorem sim_step: forall s t s' q, good p s -> loose_step ge s t s' -> sim s q -> exists q', star loose_step tge q t q' /\ sim s' q'.
Proof.
  assert (ONE: forall q t q', step2 tge q t q' -> star loose_step tge q t q') by (intros; apply star_one, step2_loose; auto).
  intros * GD ST SM. inversion ST as [f s0 s1 k e le m t0 s2 RD FS | fd args k m t0 s2 CS | v k m t0 s2 RS]; subst; clear ST.
- pose proof (good_values _ _ _ _ _ _ _ GD) as EX. change (existing ge e le m) in EX. clear GD.
  inversion SM as [f9 s9 k9 e9 le9 m9 k' le' g C FR F AG H FL | | ]; subst; clear SM. pose proof (frame_firm _ _ _ _ FR) as FI. inv_full FS; apply reads_in_shape in RD; cbn beta iota in RD.
  + destruct RD as (b1 & b2 & -> & R1 & R2). eapply step_assign; eauto.
  + destruct RD as (b & -> & R). eapply step_set; eauto.
  + destruct RD as (b & bl & -> & R & RL). eapply step_call; eauto.
  + destruct RD as (bl & -> & RL). eapply step_builtin; eauto.
  + subst s0. apply fits_seq in F. destruct F as [F1 F2]. eexists. split; [apply ONE; constructor | ]. econstructor; eauto. constructor; auto.
  + subst s0. inv C. eexists. split; [apply ONE; constructor | ]. econstructor; eauto.
  + subst s0. inv C. eexists. split; [apply ONE; constructor | ]. econstructor; eauto.
  + subst s0. inv C. eexists. split; [apply ONE; constructor | ]. econstructor; eauto.
  + destruct RD as (b1 & -> & R). eapply step_if; eauto.
  + subst s0. eapply step_loop; eauto.
  + assert (s0 = s1) by (match goal with X: _ \/ _ |- _ => destruct X as [-> | ->] end; exact RD). subst s0. inv C.
    exists (State (fn f) (sv f s3) (Kloop2 (bd f s2 s3) (sv f s3) k'0) e le' m). split; [ | econstructor; eauto; constructor; auto].
    apply ONE. match goal with X: _ \/ _ |- _ => destruct X as [-> | ->] end; constructor; auto.
  + subst s0. inv C. eexists. split; [apply ONE; apply step_break_loop1 | ]. change Sskip with (sv f Sskip) at 2. econstructor; eauto; apply fits_none.
  + subst s0. inv C. eexists. split; [apply ONE; apply step_skip_loop2 | ]. match goal with |- sim (State _ (Sloop ?a ?b) _ _ _ _) _ => change (Sloop (bd f a b) (sv f b)) with (sv f (Sloop a b)) end. econstructor; eauto. apply fits_loop; auto.
  + subst s0. inv C. eexists. split; [apply ONE; apply step_break_loop2 | ]. change Sskip with (sv f Sskip) at 2. econstructor; eauto; apply fits_none.
  + subst s0. match goal with X: Mem.free_list _ _ = Some _ |- _ => destruct (kept_free_list _ _ _ X) as [K N]; rename X into FE end.
    eexists. split; [apply ONE; apply step_return_0; exact FE | ]. eapply sim_return; [eapply conts_kept; [apply conts_call_cont; exact C | exact K | exact FI] | apply ends_in_call | intros _; exact Logic.I | rewrite N; auto].
  + destruct RD as (b & -> & R). match goal with X: Mem.free_list _ _ = Some _ |- _ => destruct (kept_free_list _ _ _ X) as [K N]; rename X into FE end.
    destruct (low_reads ge tge eq_refl same_symbols _ _ _ _ _ AG _ _ R (proj1 F)) as [R2 M2].
    match goal with X: Clight.eval_expr _ _ _ _ _ _ |- _ => rename X into E end. match goal with X: sem_cast _ _ _ _ = Some _ |- _ => rename X into CA end.
    eexists. split; [apply star_one; eapply loose_state; [apply in_return; exact R2 | apply full_other; [reflexivity | eapply step_return_1; [eapply (low_value ge tge eq_refl same_symbols); eauto | exact CA | exact FE]]] | ].
    eapply sim_return; [eapply conts_kept; [apply conts_call_cont; exact C | exact K | exact FI] | apply ends_in_call | | rewrite N; auto].
    intros FG. pose proof (proj2 (proj2 (proj2 F)) FG) as GI. cbn [gives_in] in GI.
    match goal with |- above _ ?v => destruct v; try exact Logic.I end. apply Provenance.cast_ptr in CA. subst.
    eapply own_value with (Q := fun b => Ple (floor g) b); [intros; eapply (frame_new _ _ _ _ FR); eauto; apply (frame_fresh _ _ _ _ FR); auto | exact GI | eapply (proj1 (reads_eval _ _ _ _ _ _ R)); exact E].
  + subst s0. match goal with X: Mem.free_list _ _ = Some _ |- _ => destruct (kept_free_list _ _ _ X) as [K N]; rename X into FE end.
    match goal with X: is_call_cont _ |- _ => rename X into IC end.
    eexists. split; [apply ONE; apply step_skip_call; [eapply conts_is_call; eauto | exact FE] | ]. eapply sim_return; [eapply conts_kept; [exact C | exact K | exact FI] | exact IC | intros _; exact Logic.I | rewrite N; auto].
  + destruct RD as (b & -> & R). apply fits_switch in F. destruct F as [LO F].
    destruct (low_reads ge tge eq_refl same_symbols _ _ _ _ _ AG _ _ R LO) as [R2 M2].
    match goal with X: Clight.eval_expr _ _ _ _ _ _ |- _ => rename X into E end. match goal with X: sem_switch_arg _ _ = Some _ |- _ => rename X into SA end.
    match type of SA with _ = Some ?n => exists (State (fn f) (seq_of_labeled_statement (select_switch n (svs f sl))) (Kswitch k') e le' m) end. split; [apply star_one; eapply loose_state; [apply in_switch; exact R2 | apply full_other; [reflexivity | eapply step_switch; [eapply (low_value ge tge eq_refl same_symbols); eauto | exact SA]]] | ].
    rewrite <- save_select, <- save_seq. econstructor; eauto; [constructor; auto | apply fits_list, fits_select; auto].
  + assert (X: s0 = s1) by (match goal with X: _ \/ _ |- _ => destruct X as [-> | ->] end; exact RD). subst s0. inv C.
    exists (State (fn f) (sv f Sskip) k'0 e le' m). split; [ | econstructor; eauto; apply fits_none].
    apply ONE. match goal with X: _ \/ _ |- _ => destruct X as [-> | ->] end; apply step_skip_break_switch; auto.
  + subst s0. inv C. eexists. split; [apply ONE; apply step_continue_switch | ]. change Scontinue with (sv f Scontinue) at 2. econstructor; eauto.
  + subst s0. eexists. split; [apply ONE; apply step_label | ]. econstructor; eauto.
  + subst s0. match goal with X: find_label _ _ _ = Some _ |- _ => rename X into LB end.
    pose proof (save_label m f g lbl (fn_body f) (call_cont k) (call_cont k') (frame_body _ _ _ _ FR) (conts_call_cont _ _ _ _ _ C)) as X. rewrite LB in X. destruct X as (k2 & X & F2 & C2).
    eexists. split; [apply ONE; apply step_goto; cbn [fn_body fn]; rewrite label_before by apply plain_start; exact X | ]. econstructor; eauto.
- inversion SM as [ | f0 fd9 args9 k9 k' m9 g C IC CO FS FL | ]; subst; clear SM. unfold step2 in CS. inv CS.
  + eapply step_enter; eauto.
  + eapply step_external; eauto.
- inversion SM as [ | | f0 v9 k9 k' m9 g C IC V FL]; subst; clear SM. unfold step2 in RS. inv RS. eapply step_back; eauto.
Qed.

(** ** The same state

  The memory is the same, and so are all variables that the function has. The next thing to do is also the same, except for a condition: there, variables of the slots can stand for
  what they have been read from. They have the same values, or, for pointers, say whether these are [NULL]. Or [a] reads something that has no value, or a pointer
  that is neither [NULL] nor an address. Then the program stops, and the new one is about to read it too. *)

Definition begins (e: env) (le le': temp_env) (m: Mem.mem) (s s': statement) : Prop :=
  match s with
  | Sassign _ _ | Scall _ _ _ | Sbuiltin _ _ _ _ | Sreturn _ | Sbreak | Scontinue => s' = s
  | Sset x a => s' = s \/ (exists l, s' = Sset x (with_slots l a) /\ filled l e le le' m (read_by a)) \/ stops e le m (read_by a) s'
  | Sifthenelse a _ _ => (exists l s1 s2, s' = Sifthenelse (test_slots l a) s1 s2 /\ filled l e le le' m (test_by a)) \/ stops e le m (test_by a) s'
  | _ => True
  end.

Inductive like : state -> state -> Prop :=
  | like_state: forall f f' s s' k k' e le le' m, (forall x, In x (names_of f) -> le'!x = le!x) -> begins e le le' m s s' ->
      like (State f s k e le m) (State f' s' k' e le' m)
  | like_call: forall fd args k k' m, like (Callstate fd args k m) (Callstate (fdef fd) args k' m)
  | like_return: forall v k k' m, like (Returnstate v k m) (Returnstate v k' m).

Lemma sim_like: forall s q, good p s -> sim s q -> exists q', star loose_step tge q E0 q' /\ like s q'.
Proof.
  intros * GD SM. destruct SM as [f s k e le m k' le' g C FR F AG H FL | | ]; [pose proof (good_values _ _ _ _ _ _ _ GD) as EX; change (existing ge e le m) in EX | eexists; split; [apply star_refl | constructor] | eexists; split; [apply star_refl | constructor]].
  assert (OLD: forall le2, ag f le le2 -> forall x, In x (names_of f) -> le2!x = le!x).
  { intros le2 AG2 x X. apply AG2. apply names_low. exact X. }
  assert (DO: forall l s' le2, sv f s = before l s' -> does tge l e m le' le2 -> ag f le le2 -> begins e le le2 m s s' ->
    exists q', star loose_step tge (State (fn f) (sv f s) k' e le' m) E0 q' /\ like (State f s k e le m) q').
  { intros l s' le2 E D AG2 B. rewrite E. exists (State (fn f) s' k' e le2 m). split; [apply D | constructor; auto; eapply OLD; eauto]. }
  assert (ANY: begins e le le' m s (sv f s) -> exists q', star loose_step tge (State (fn f) (sv f s) k' e le' m) E0 q' /\ like (State f s k e le m) q').
  { intros B. eexists. split; [apply star_refl | constructor; auto; eapply OLD; eauto]. }
  destruct s; try (apply ANY; first [exact Logic.I | reflexivity]).
- destruct (before_assign f e0 _ _ _ _ _ AG H) as (le2 & D & AG2 & _). eapply DO; [reflexivity | eauto | auto | reflexivity].
- destruct (to_decide (deciders_of f) i e0) eqn:T.
  + destruct (before_read f (read_by e0) _ _ _ _ EX AG H) as [(le2 & D & AG2 & H2 & FI) | [_ X]].
    * destruct (before_with f (Some i) _ _ _ _ _ AG2 H2) as (le3 & D3 & AG3 & H3 & W & V). eapply DO; [unfold sv; cbn [save]; rewrite T; reflexivity | eapply does_app; eauto | auto | ].
      right. left. exists (Lf f). split; [reflexivity | ]. intros y I J. rewrite V by auto. apply FI; auto.
    * unfold sv. cbn [save]. rewrite T, before_app. destruct (X (fn f) (before (lost_with (Lf f) (Some i)) (Sset i (with_slots (Lf f) e0))) k') as (s1 & k1 & le2 & D & AG2 & ST).
      eexists. split; [exact D | ]. constructor; [eapply OLD; eauto | right; right; exact ST].
  + destruct (before_with f (Some i) _ _ _ _ _ AG H) as (le3 & D3 & AG3 & _). eapply DO; [unfold sv; cbn [save]; rewrite T; reflexivity | eauto | auto | left; reflexivity].
- destruct (is_loud (effect_of defs calm (vf f) e0)) eqn:LD.
  + destruct (before_all f _ _ _ _ _ AG H) as (le2 & D & AG2 & _). eapply DO; [unfold sv; cbn [save]; rewrite LD; reflexivity | eauto | auto | reflexivity].
  + destruct (before_with f o _ _ _ _ _ AG H) as (le1 & D1 & AG1 & H1 & _). destruct (before_calling f e0 _ _ _ _ _ AG1 H1) as (le3 & D3 & AG3 & H3 & _).
    destruct (before_got f o _ _ _ _ _ AG3 H3) as (le2 & D2 & AG2 & _).
    eapply DO; [unfold sv; cbn [save]; rewrite LD; reflexivity | eapply does_app; [exact D1 | eapply does_app; eauto] | auto | reflexivity].
- destruct (before_all f _ _ _ _ _ AG H) as (le2 & D & AG2 & _). eapply DO; [reflexivity | eauto | auto | reflexivity].
- destruct (before_read f (test_by e0) _ _ _ _ EX AG H) as [(le2 & D & AG2 & H2 & FI) | [_ X]].
  + eapply DO; [reflexivity | exact D | auto | ]. left. do 3 eexists. split; [reflexivity | exact FI].
  + destruct (X (fn f) (Sifthenelse (test_slots (Lf f) e0) (sv f s1) (sv f s2)) k') as (s3 & k1 & le2 & D & AG2 & ST).
    eexists. split; [exact D | ]. constructor; [eapply OLD; eauto | right; exact ST].
Qed.

(** ** Each run of the program is one of the new one. *)

Lemma sim_star: forall s t s', star loose_step ge s t s' -> good p s -> forall q, sim s q -> good p s' /\ exists q', star loose_step tge q t q' /\ sim s' q'.
Proof.
  induction 1; intros GD q SM; [split; auto; exists q; split; [constructor | auto] | ]. destruct (sim_step _ _ _ _ GD H SM) as (q1 & S1 & SM1).
  destruct (IHstar (good_step _ _ _ _ GD H) _ SM1) as (GD2 & q2 & S2 & SM2). split; auto. exists q2. split; auto. eapply star_trans; eauto.
Qed.

Theorem saved_covers: forall s0 t s, initial_state p s0 -> star loose_step ge s0 t s ->
  exists q0, initial_state (saved readers p) q0 /\ exists q, star loose_step tge q0 t q /\ like s q.
Proof.
  intros * I R. pose proof (good_initial _ _ I) as GD. inv I. exists (Callstate (fdef f) nil Kstop m0). split.
- apply initial_state_intro with (b := b).
  + exact (Genv.init_mem_transf progmatch H).
  + change (Genv.find_symbol tge (prog_main p) = Some b). rewrite same_symbols. exact H0.
  + exact (Genv.find_funct_ptr_transf progmatch _ H1).
  + rewrite same_type. exact H2.
- destruct (sim_star _ _ _ R GD (Callstate (fdef f) nil Kstop m0)) as (GD2 & q & S1 & SM).
  + apply sim_call with (f := mkfunction Tvoid cc_default nil nil nil Sskip) (g := mk_guard false 1%positive false false); try (simpl; congruence); [constructor | exact Logic.I | destruct f; simpl; split; auto; congruence].
  + destruct (sim_like _ _ GD2 SM) as (q' & S2 & L). exists q'. split; auto. eapply star_trans; [exact S1 | exact S2 | rewrite E0_right; reflexivity].
Qed.

End SAVED.
