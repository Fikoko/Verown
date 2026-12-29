(** * Conditions that belong together

  This pass writes parts of a function twice, so that the checker sees which paths there are. There are two reasons.

  ** Functions that take something only if they succeed

  [push(list, item)] may fail, for example if there is no memory. Then the item is still the caller's. The result tells
  which one it is:

<<
    if (!push(list, item)) { free(item); return; }
    item->value = 2;
>>

  A signature says what a call does, but not what it does depending on its result. So the program is written with both outcomes. For
  the checker, the call itself uses the item and leaves it with the caller. If it succeeded, a function [taken]
  gets the item after it. This function does nothing, but its signature says that it takes the item:

<<
    ok = push(list, item);
    if (?) { taken(list, item); item->value = 2; }
    else { free(item); return; }
>>

  [?] is any number, as in [Plain]. So both ways are checked, whatever [ok] is. In the first one, [ok] is not [0], and in the second one it is.

  ** Two [if]s with the same condition

<<
    if (n > 5) p = malloc(n);              if (n > 5) { p = malloc(n); f(n); free(p); }
    f(n);                       becomes    else { f(n); }
    if (n > 5) free(p);
>>

  ** How it is done

  [Conditions] says what is known after a condition or a call, and when the way that an [if] goes follows from that. The rest of the function is written twice, up to the last
  statement that depends on what differs, and each [if] whose condition is known then is replaced by the way that it goes. Before a loop or [switch], what is known about variables that it does
  not set stays known, in it and after it.

  The theorem [tried_covers] says that each run of the program is one of the new one, with the same memory and variables. There, [taken] is called in the runs
  where the result is not [0], as [G_try] says, or where it is [0], if the signature says that. *)

From Stdlib Require Import String.
From compcert Require Import Coqlib Maps AST Integers Values Memory Globalenvs Events.
From compcert Require Import Smallstep Linking Ctypes Cop Clight.
From Verown Require Import Loose Bodies Plain Once Conditions.
Local Open Scope list_scope.

Definition int_type (ty: type) : bool := match ty with Tint I32 _ _ | Tint IBool _ _ => true | _ => false end.

(** What is known after a condition. *)

Definition knowing (F: facts) (a: expr) (b: bool) : facts := if scalar (typeof a) then learned F a b ++ F else F.

(** ** The call of [taken] *)

Definition any_pointer : type := Tpointer Tvoid noattr.
Definition taken_type (n: nat) : type := Tfunction (repeat any_pointer n) Tvoid cc_default.
Definition any_outcome : expr := outside (Tpointer (Tint I32 Signed noattr) noattr) (Tint I32 Signed noattr).

(** What the signature of a function says: the name of its function [taken], the arguments that this one gets, and whether [taken] is
  called if the result is not [0], or if it is. *)

Record rule : Type := mk_rule { taken : ident; passed : list nat; when : bool }.
Definition rule_for (t: ident) (l: list nat) (b: bool) : rule := mk_rule t l b.

Definition is_ptr (ty: type) : bool := match ty with Tpointer _ _ => true | _ => false end.

(** An expression that has the same value before and after the call, which sets [o]. *)

Fixpoint stable (o: option ident) (a: expr) : bool :=
  match a with
  | Etempvar x ty => is_ptr ty && match o with Some y => negb (Pos.eqb x y) | None => true end
  | Ecast a ty => is_ptr ty && stable o a
  | Eaddrof (Evar _ _) ty => is_ptr ty
  | _ => false
  end.

Definition stays (o: option ident) (tys: list type) (al: list expr) (a: expr) : Prop :=
  exists i ty, nth_error al i = Some a /\ nth_error tys i = Some ty /\ is_ptr ty = true /\ stable o a = true.

Definition call_taken (r: rule) (l: list expr) : statement := Scall None (Evar (taken r) (taken_type (length l))) l.

Definition then_do (s1 s2: statement) : statement := match s2 with Sskip => s1 | _ => Ssequence s1 s2 end.

(** ** Which programs are the same

  [flat s l] are the statements of [s] in order, and then [l]. [covers G F l s']: the statement [s'] does what the statements [l] do one after the other, if [F] holds at the beginning.
  [G] holds all the time: no statement of [l] sets a variable that it is about. *)

Fixpoint flat (s: statement) (l: list statement) : list statement :=
  match s with Sskip => l | Ssequence s1 s2 => flat s1 (flat s2 l) | _ => s :: l end.

Section COVERS.

Variable rules: ident -> option rule.

Inductive covers : facts -> facts -> list statement -> statement -> Prop :=
  | G_nil: forall G F, covers G F nil Sskip
  | G_cut: forall G G1 F l1 l2 s1 s2, part_of G G1 = true -> part_of G1 (F ++ G) = true ->
      covers G1 F l1 s1 -> covers G G1 l2 s2 -> covers G F (l1 ++ l2) (Ssequence s1 s2)
  | G_one: forall G F s l s', starts G F s l s' -> covers G F (s :: l) s'

(** The same for the statement [s] and those after it, where [s'] begins with what [s] does. *)

with starts : facts -> facts -> statement -> list statement -> statement -> Prop :=
  | G_assign: forall G F a1 a2 l s', covers G F l s' -> starts G F (Sassign a1 a2) l (Ssequence (Sassign a1 a2) s')
  | G_set: forall G F x a l s', spares (Some x) G = true -> covers G (after_set F x a) l s' -> starts G F (Sset x a) l (Ssequence (Sset x a) s')
  | G_builtin: forall G F o ef tys al l s', spares o G = true -> covers G (forget o F) l s' ->
      starts G F (Sbuiltin o ef tys al) l (Ssequence (Sbuiltin o ef tys al) s')
  | G_call: forall G F o a al l s', spares o G = true -> covers G (forget o F) l s' -> starts G F (Scall o a al) l (Ssequence (Scall o a al) s')
  | G_try: forall G F o f tys tres cc al l r l' yes no, spares o G = true ->
      rules f = Some r -> length l' = length (passed r) -> (forall a, In a l' -> stays o tys al a) ->
      covers G (learn o true (forget o F)) l yes -> covers G (learn o false (forget o F)) l no ->
      starts G F (Scall o (Evar f (Tfunction tys tres cc)) al) l
        (Ssequence (Scall o (Evar f (Tfunction tys tres cc)) al)
          (Sifthenelse any_outcome (if when r then Ssequence (call_taken r l') yes else yes)
                                   (if when r then no else Ssequence (call_taken r l') no)))
  | G_known: forall G F a s1 s2 l s' b, truth F a = Some b -> scalar (typeof a) = true ->
      covers G F (flat (if b then s1 else s2) l) s' -> starts G F (Sifthenelse a s1 s2) l s'
  | G_if: forall G F a s1 s2 l s1' s2', covers G (knowing F a true) (flat s1 l) s1' -> covers G (knowing F a false) (flat s2 l) s2' ->
      starts G F (Sifthenelse a s1 s2) l (Sifthenelse a s1' s2')
  | G_loop: forall G G1 F s1 s2 s1' s2', part_of G G1 = true -> part_of G1 (F ++ G) = true ->
      covers G1 G1 (flat s1 nil) s1' -> covers G1 G1 (flat s2 nil) s2' ->
      starts G F (Sloop s1 s2) nil (Sloop s1' s2')
  | G_switch: forall G G1 F a sl sl', part_of G G1 = true -> part_of G1 (F ++ G) = true ->
      cover_cases G1 sl sl' -> starts G F (Sswitch a sl) nil (Sswitch a sl')
  | G_break: forall G F l, starts G F Sbreak l Sbreak
  | G_continue: forall G F l, starts G F Scontinue l Scontinue
  | G_return: forall G F o l, starts G F (Sreturn o) l (Sreturn o)
with cover_cases : facts -> labeled_statements -> labeled_statements -> Prop :=
  | cases_nil: forall G, cover_cases G LSnil LSnil
  | cases_cons: forall G c s sl s' sl', covers G G (flat s nil) s' -> cover_cases G sl sl' ->
      cover_cases G (LScons c s sl) (LScons c s' sl').

End COVERS.

(** ** Writing the program *)

Section TRY.

Variable rules: ident -> option rule.

(** The arguments for [taken]. *)

Fixpoint chosen (o: option ident) (tys: list type) (al: list expr) (l: list nat) : option (list expr) :=
  match l with
  | nil => Some nil
  | i :: l =>
      match nth_error al i, nth_error tys i, chosen o tys al l with
      | Some a, Some ty, Some l' => if is_ptr ty && stable o a then Some (a :: l') else None
      | _, _, _ => None
      end
  end.

Definition attempt (s: statement) : option (rule * list expr) :=
  match s with
  | Scall o (Evar f (Tfunction tys tres _)) al =>
      match rules f with
      | Some r => if int_type tres then option_map (pair r) (chosen o tys al (passed r)) else None
      | None => None end
  | _ => None
  end.

(** Whether there is a call of one of these functions. *)

Definition asks (a: expr) : bool := match a with Evar f _ => match rules f with Some _ => true | None => false end | _ => false end.

Fixpoint tries (s: statement) : bool :=
  match s with
  | Scall _ a _ => asks a
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => tries s1 || tries s2
  | Sswitch _ sl => tries_in sl
  | Slabel _ s => tries s
  | _ => false
  end
with tries_in (sl: labeled_statements) : bool :=
  match sl with LSnil => false | LScons _ s sl => tries s || tries_in sl end.

(** The variables that a statement reads and sets. *)

Fixpoint read_in (s: statement) : list ident :=
  match s with
  | Sassign a b => temps_of a ++ temps_of b
  | Sset _ a | Sreturn (Some a) => temps_of a
  | Scall _ a al => temps_of a ++ flat_map temps_of al
  | Sbuiltin _ _ _ al => flat_map temps_of al
  | Ssequence s1 s2 | Sloop s1 s2 => read_in s1 ++ read_in s2
  | Sifthenelse a s1 s2 => temps_of a ++ read_in s1 ++ read_in s2
  | Sswitch a sl => temps_of a ++ read_cases sl
  | Slabel _ s => read_in s
  | _ => nil
  end
with read_cases (sl: labeled_statements) : list ident :=
  match sl with LSnil => nil | LScons _ s sl => read_in s ++ read_cases sl end.

Definition of_opt (o: option ident) : list ident := match o with Some x => x :: nil | None => nil end.

(** The variables that a statement sets. *)

Fixpoint set_in (s: statement) : list ident :=
  match s with
  | Sset x _ => x :: nil
  | Scall o _ _ | Sbuiltin o _ _ _ => of_opt o
  | Ssequence s1 s2 | Sloop s1 s2 | Sifthenelse _ s1 s2 => set_in s1 ++ set_in s2
  | Sswitch _ sl => set_cases sl
  | Slabel _ s => set_in s
  | _ => nil
  end
with set_cases (sl: labeled_statements) : list ident :=
  match sl with LSnil => nil | LScons _ s sl => set_in s ++ set_cases sl end.

Definition add_all (l: list ident) (t: ids) : ids := fold_left (fun t x => PTree.set x tt t) l t.

(** The statements up to the last one that reads one of the variables [live], and the others. *)

Fixpoint region (live: ids) (l: list statement) : list statement * list statement :=
  match l with
  | nil => (nil, nil)
  | s :: l' =>
      let uses := existsb (fun x => mem x live) (read_in s) in
      let live' := if uses then add_all (set_in s) live else live in
      let (a, b) := region live' l' in
      match uses, a with
      | false, nil => (nil, l)
      | _, _ => (s :: a, b)
      end
  end.

(** *** How far

  Which statements are written twice after an [if]? This follows two lists of facts through the statements after it: [F] is what may be
  known if the [if] is written together with them, and [B] is what is known anyway. They go together up to the last [if] whose condition is
  only known with [F]. This is a guess, and nothing depends on it: the proof below holds for any choice. *)

Definition in_facts (F: facts) (f: fact) : bool := existsb (fun g => if fact_eq f g then true else false) F.
Definition union (F1 F2: facts) : facts := F1 ++ filter (fun f => negb (in_facts F1 f)) F2.

Definition paths : Type := option (facts * facts).

Definition both_paths (a b: paths) : paths :=
  match a, b with
  | Some (F1, B1), Some (F2, B2) => Some (union F1 F2, filter (in_facts B2) B1)
  | Some x, None | None, Some x => Some x
  | None, None => None
  end.

(** The variables that a statement sets if the facts [G] hold all the time. *)

Fixpoint live_sets (G: facts) (s: statement) : list ident :=
  match s with
  | Ssequence s1 s2 | Sloop s1 s2 => live_sets G s1 ++ live_sets G s2
  | Sifthenelse a s1 s2 =>
      match (if scalar (typeof a) then truth G a else None) with
      | Some b => live_sets G (if b then s1 else s2)
      | None => live_sets G s1 ++ live_sets G s2 end
  | Sswitch _ sl => live_cases G sl
  | Slabel _ s => live_sets G s
  | _ => set_in s
  end
with live_cases (G: facts) (sl: labeled_statements) : list ident :=
  match sl with LSnil => nil | LScons _ s sl => live_sets G s ++ live_cases G sl end.

(** What stays known while the statements [l] run again and again. If this is not found soon, all variables are left out that [l] sets. *)

Fixpoint lasting (n: nat) (l: list statement) (F: facts) : facts :=
  match n with
  | O => staying (flat_map set_in l) F
  | S n => let F1 := staying (flat_map (live_sets F) l) F in if Nat.eqb (length F1) (length F) then F else lasting n l F1
  end.

Definition known_now (F: facts) (a: expr) : bool :=
  match scalar (typeof a), truth F a with true, Some _ => true | _, _ => false end.

Fixpoint scan (p: facts * facts) (s: statement) : bool * paths :=
  let (F, B) := p in
  match s with
  | Sset x a => (false, Some (after_set F x a, after_set B x a))
  | Scall o _ _ | Sbuiltin o _ _ _ => (false, Some (forget o F, forget o B))
  | Ssequence s1 s2 =>
      match scan p s1 with
      | (b, Some q) => let (b', r) := scan q s2 in (b || b', r)
      | x => x end
  | Sifthenelse a s1 s2 =>
      match (if scalar (typeof a) then truth B a else None) with
      | Some true => scan p s1
      | Some false => scan p s2
      | None =>
      let (b1, r1) := scan p s1 in let (b2, r2) := scan p s2 in
      (known_now F a || b1 || b2, both_paths r1 r2)
      end
  | Sloop s1 s2 =>
      let q := (lasting 4 (s :: nil) F, lasting 4 (s :: nil) B) in
      (fst (scan q s1) || fst (scan q s2), Some q)
  | Sswitch _ sl => let q := (lasting 4 (s :: nil) F, lasting 4 (s :: nil) B) in (scan_cases q sl, Some q)
  | Slabel _ s => scan p s
  | Sbreak | Scontinue | Sreturn _ | Sgoto _ => (false, None)
  | _ => (false, Some p)
  end
with scan_cases (p: facts * facts) (sl: labeled_statements) : bool :=
  match sl with LSnil => false | LScons _ s sl => fst (scan p s) || scan_cases p sl end.

Fixpoint reach (p: facts * facts) (l: list statement) : list statement * list statement :=
  match l with
  | nil => (nil, nil)
  | s :: l' =>
      if part_of (fst p) (snd p) then (nil, l) else
      let (u, r) := scan p s in
      let (a, b) := match r with Some q => reach q l' | None => (nil, l') end in
      match u, a with
      | false, nil => (nil, l)
      | _, _ => (s :: a, b)
      end
  end.

(** What may be known after an [if], with every [if] in it, and what is still known if what follows is not written together with
  the [if]: only what was known before it. *)

Fixpoint outcomes (p: facts * facts) (s: statement) : paths :=
  let (F, B) := p in
  match s with
  | Ssequence s1 s2 => match outcomes p s1 with Some q => outcomes q s2 | None => None end
  | Sifthenelse a s1 s2 =>
      match (if scalar (typeof a) then truth B a else None) with
      | Some true => outcomes p s1
      | Some false => outcomes p s2
      | None =>
          match outcomes (knowing F a true, knowing B a true) s1, outcomes (knowing F a false, knowing B a false) s2 with
          | Some (F1, _), Some (F2, _) => Some (union F1 F2, staying (set_in s1 ++ set_in s2) B)
          | Some (F1, _), None | None, Some (F1, _) => Some (F1, staying (set_in s1 ++ set_in s2) B)
          | None, None => None
          end
      end
  | _ => snd (scan p s)
  end.

Definition ways (F: facts) (a: expr) (s1 s2: statement) : paths := outcomes (F, F) (Sifthenelse a s1 s2).

(** How many [if]s of a chain [if (a == 1) .. else if (a == 2) .. else if (a == 3) ..] follow the first one. *)

Definition same_test (a b: expr) : bool :=
  match a, b with
  | Ebinop Oeq a1 c1 _, Ebinop Oeq a2 c2 _ =>
      match literal_of c1, literal_of c2 with Some _, Some _ => if expr_eq a1 a2 then true else false | _, _ => false end
  | _, _ => false end.

Fixpoint links (a: expr) (s: statement) : nat :=
  match s with Sifthenelse b _ s2 => if same_test a b then S (links a s2) else O | _ => O end.

(** Parts are not written more often than [2 ^ d] times. *)

Definition most_deep : nat := 8.

(** The statements that are written together with [s], and the others. *)

Definition together (d: nat) (F: facts) (s: statement) (l: list statement) : list statement * list statement :=
  match s with
  | Scall o a _ => if asks a then match d with O => (nil, l) | S _ => region (add_all (of_opt o) (PTree.empty _)) l end else (l, nil)
  | Sifthenelse a s1 s2 =>
      if known_now F a then (l, nil) else
      match d with
      | O => (nil, l)
      | S _ =>
          if tries s then region (add_all (set_in s) (PTree.empty _)) l else
          match ways F a s1 s2 with Some p => reach p l | None => (nil, l) end
      end
  | Sloop _ _ | Sswitch _ _ => (nil, l)
  | _ => (l, nil)
  end.

(** Whether there is any reason to write something twice. *)

Fixpoint repeats (n: nat) (F: facts) (l: list statement) : bool :=
  match n, l with
  | S n, s :: l =>
      match s with
      | Sifthenelse a s1 s2 =>
          match l with nil => false | _ => match ways F a s1 s2 with Some p => match reach p l with (_ :: _, _) => true | _ => false end | None => false end end
          || match reach (knowing F a true, F) (flat s1 nil) with (_ :: _, _) => true | _ => false end
          || match reach (knowing F a false, F) (flat s2 nil) with (_ :: _, _) => true | _ => false end
          || repeats n (knowing F a true) (flat s1 nil) || repeats n (knowing F a false) (flat s2 nil)
      | Sloop s1 s2 => let G := lasting 4 (s :: nil) F in repeats n G (flat s1 nil) || repeats n G (flat s2 nil)
      | Sswitch _ sl => repeats_in n (lasting 4 (s :: nil) F) sl
      | _ => false
      end
      || repeats n (match scan (F, F) s with (_, Some (F1, _)) => F1 | _ => nil end) l
  | _, _ => false
  end
with repeats_in (n: nat) (F: facts) (sl: labeled_statements) : bool :=
  match n, sl with
  | S n, LScons _ s sl => repeats n F (flat s nil) || repeats_in n F sl
  | _, _ => false
  end.

(** What stays known while the statements [l] run. *)

Definition frame (G F: facts) (l: list statement) : facts :=
  let G1 := lasting 4 l F in if part_of G G1 then G1 else G.

Definition both_ways (f: statement -> statement -> statement) (a b: option statement) : option statement :=
  match a, b with Some a, Some b => Some (f a b) | _, _ => None end.

Definition unless (b: bool) (s: option statement) : option statement := if b then s else None.

(** [c] is for a chain: for so many more [if]s, [d] has been made smaller already. What follows a chain of [n] [if]s is written at most [n + 1] times, and not [2 ^ n] times. *)

Fixpoint write (n c d: nat) (G F: facts) (l: list statement) : option statement :=
  match n with
  | O => None
  | S n =>
  match l with
  | nil => Some Sskip
  | s :: l =>
      match (match c with O => together d F s l | S _ => (l, nil) end) with
      | (l1, (_ :: _) as l2) =>
          let G1 := frame G F (s :: l1) in both_ways Ssequence (write n O d G1 F (s :: l1)) (write n O d G G1 l2)
      | (_, nil) =>
          let d' := match l with nil => d | _ => pred d end in
          match s with
          | Scall o a al =>
              unless (spares o G)
              match attempt s with
              | Some (r, l') =>
                  both_ways (fun yes no => Ssequence s
                      (Sifthenelse any_outcome (if when r then Ssequence (call_taken r l') yes else yes)
                                               (if when r then no else Ssequence (call_taken r l') no)))
                    (write n O d' G (learn o true (forget o F)) l) (write n O d' G (learn o false (forget o F)) l)
              | None => if asks a then None else option_map (Ssequence s) (write n O d G (forget o F) l)
              end
          | Sassign _ _ => option_map (Ssequence s) (write n O d G F l)
          | Sset x a => unless (spares (Some x) G) (option_map (Ssequence s) (write n O d G (after_set F x a) l))
          | Sbuiltin o _ _ _ => unless (spares o G) (option_map (Ssequence s) (write n O d G (forget o F) l))
          | Sifthenelse a s1 s2 =>
              match (if scalar (typeof a) then truth F a else None) with
              | Some b => write n (if b then O else pred c) d G F (flat (if b then s1 else s2) l)
              | None =>
                  let more := match c with O => links a s2 | S c => c end in
                  let d1 := match c, l with O, _ :: _ => (d - Nat.log2_up (S (S more)))%nat | _, _ => d end in
                  both_ways (Sifthenelse a) (write n O d1 G (knowing F a true) (flat s1 l)) (write n more d1 G (knowing F a false) (flat s2 l))
              end
          | Sloop s1 s2 =>
              match l with
              | nil => let G1 := frame G F (s :: nil) in both_ways Sloop (write n O d G1 G1 (flat s1 nil)) (write n O d G1 G1 (flat s2 nil))
              | _ => None
              end
          | Sswitch a sl =>
              match l with
              | nil => option_map (Sswitch a) (write_cases n d (frame G F (s :: nil)) sl)
              | _ => None
              end
          | Sbreak | Scontinue | Sreturn _ => Some s
          | _ => None
          end
      end
  end
  end
with write_cases (n d: nat) (G: facts) (sl: labeled_statements) : option labeled_statements :=
  match n with
  | O => None
  | S n =>
  match sl with
  | LSnil => Some LSnil
  | LScons c s sl =>
      match write n O d G G (flat s nil), write_cases n d G sl with
      | Some s', Some sl' => Some (LScons c s' sl')
      | _, _ => None end
  end
  end.

Fixpoint size (s: statement) : nat :=
  match s with
  | Ssequence s1 s2 | Sloop s1 s2 | Sifthenelse _ s1 s2 => S (size s1 + size s2)
  | Sswitch _ sl => S (size_cases sl)
  | Slabel _ s => S (size s)
  | _ => 1
  end%nat
with size_cases (sl: labeled_statements) : nat :=
  match sl with LSnil => 1%nat | LScons _ s sl => S (size s + size_cases sl) end.

(** The same as a number of type [Z], which is faster for large ones. *)

Fixpoint weight (s: statement) : Z :=
  match s with
  | Ssequence s1 s2 | Sloop s1 s2 | Sifthenelse _ s1 s2 => 1 + weight s1 + weight s2
  | Sswitch _ sl => weight_cases sl
  | Slabel _ s => weight s
  | _ => 1
  end
with weight_cases (sl: labeled_statements) : Z :=
  match sl with LSnil => 1 | LScons _ s sl => weight s + weight_cases sl end.

End TRY.

Section FUNCTIONS.

Variable rules: ident -> option rule.

(** If the new body is very large, less is written twice. *)

Definition most_statements : Z := 20000.

Fixpoint write_within (d: nat) (f: function) : option statement :=
  let n := size (fn_body f) in
  let s := write rules (4 * n + 8) O d nil nil (flat (fn_body f) nil) in
  match d, s with
  | S d, Some x => if weight x <=? most_statements then s else write_within d f
  | _, _ => s
  end.

Definition written (f: function) : option statement := write_within most_deep f.

Definition changes (f: function) : bool :=
  tries rules (fn_body f) || repeats (4 * size (fn_body f)) nil (flat (fn_body f) nil).

Definition try_function (f: function) : function :=
  if changes f then
    match written f with
    | Some s => mkfunction (fn_return f) (fn_callconv f) (fn_params f) (fn_vars f) (fn_temps f) s
    | None => f end
  else f.

(** Functions for which this does not work. *)

Definition untried_body (f: function) : bool := tries rules (fn_body f) && match written f with None => true | Some _ => false end.

Definition try_fundef (fd: fundef) : fundef :=
  match fd with Internal f => Internal (try_function f) | External _ _ _ _ => fd end.

End FUNCTIONS.

Definition rules_of (l: list (ident * rule)) : ident -> option rule :=
  let t := PTree_Properties.of_list l in fun x => t!x.

(** The function [taken]. It gets a pointer for each argument. *)

Fixpoint numbered (i: ident) (l: list nat) : list (ident * type) :=
  match l with nil => nil | _ :: l => (i, any_pointer) :: numbered (Pos.succ i) l end.

Definition taken_def (r: rule) : ident * globdef fundef type :=
  (taken r, Gfun (Internal (mkfunction Tvoid cc_default (numbered 1%positive (passed r)) nil nil Sskip))).

Definition with_taken (l: list (ident * rule)) (defs: list (ident * globdef fundef type)) : list (ident * globdef fundef type) :=
  defs ++ map (fun x => taken_def (snd x)) l.

Definition is_taken (n: nat) (fd: fundef) : bool :=
  match fd with
  | Internal f =>
      match fn_vars f, fn_temps f, fn_body f with
      | nil, nil, Sskip => proj_sumbool (type_eq (type_of_fundef fd) (taken_type n))
                           && proj_sumbool (list_norepet_dec peq (var_names (fn_params f)))
      | _, _, _ => false end
  | _ => false
  end.

Definition variables_in (defs: list (ident * globdef fundef type)) : ids :=
  add_all (flat_map (fun d => match snd d with Gfun (Internal f) => var_names (fn_vars f) | _ => nil end) defs) (PTree.empty _).

(** The functions [taken] are there, and no variable has the name of one. *)

Definition ready (l: list (ident * rule)) (defs: list (ident * globdef fundef type)) : bool :=
  let t := PTree_Properties.of_list defs in
  let vars := variables_in defs in
  forallb (fun x => let r := snd x in
    negb (mem (taken r) vars)
    && match t!(taken r) with Some (Gfun fd) => is_taken (length (passed r)) fd | _ => false end) l.

(** Without them, nothing is changed. *)

Definition usable (l: list (ident * rule)) (defs: list (ident * globdef fundef type)) : list (ident * rule) :=
  if ready l defs then l else nil.

Definition tried_defs (l: list (ident * rule)) (defs: list (ident * globdef fundef type)) : list (ident * globdef fundef type) :=
  map (transform_program_globdef (try_fundef (rules_of (usable l defs)))) defs.

(** What is not supported: the bodies that are not changed though they should be, and functions with a rule whose address is taken. The
  command-line tool stops if there are any. *)

Definition untried (l: list (ident * rule)) (defs: list (ident * globdef fundef type)) (main: ident) : list ident :=
  let rules := rules_of l in
  let taken := address_taken defs main in
  let ok := ready l defs in
  flat_map (fun d => match snd d with
    | Gfun (Internal f) => if untried_body rules f || (negb ok && tries rules (fn_body f)) then fst d :: nil else nil | _ => nil end) defs
  ++ filter (fun x => match taken!x with Some _ => true | None => false end) (map fst l).

(** ** What is written is the same *)

Section WRITTEN.

Variable rules: ident -> option rule.

Lemma region_app: forall l live a b, region live l = (a, b) -> l = a ++ b.
Proof.
  induction l as [ | s l IHl]; intros live a0 b E; cbn [region] in E; [inv E; reflexivity | ].
  destruct (region _ l) as [a1 b1] eqn:R in E. apply IHl in R.
  destruct (existsb _ _); [inv E; reflexivity | ]. destruct a1; inv E; reflexivity.
Qed.

Lemma reach_app: forall l p a b, reach p l = (a, b) -> l = a ++ b.
Proof.
  induction l as [ | s l IHl]; intros p a0 b E; cbn [reach] in E; [inv E; reflexivity | ].
  destruct (part_of _ _); [inv E; reflexivity | ]. destruct (scan p s) as [u r].
  destruct (match r with Some q => reach q l | None => (nil, l) end) as [a1 b1] eqn:R.
  assert (Q: l = a1 ++ b1) by (destruct r; [eauto | inv R; reflexivity]).
  destruct u; [inv E; reflexivity | ]. destruct a1; inv E; reflexivity.
Qed.

Lemma together_app: forall d F s l a b, together rules d F s l = (a, b) -> l = a ++ b.
Proof.
  unfold together; intros * E. destruct s; try (inv E; rewrite ?app_nil_r; reflexivity).
- destruct (asks rules e); [ | inv E; rewrite app_nil_r; reflexivity]. destruct d; [inv E; reflexivity | eapply region_app; eauto].
- destruct (known_now F e); [inv E; rewrite app_nil_r; reflexivity | ]. destruct d; [inv E; reflexivity | ].
  destruct (tries _ _); [eapply region_app; eauto | ]. destruct (ways _ _ _ _); [eapply reach_app; eauto | inv E; reflexivity].
Qed.

Lemma chosen_stays: forall o tys al l l', chosen o tys al l = Some l' ->
  length l' = length l /\ forall a, In a l' -> stays o tys al a.
Proof.
  induction l as [ | i l IHl]; intros l' E; simpl in E; [inv E; split; [reflexivity | intros a []] | ].
  destruct (nth_error al i) as [x | ] eqn:N1; try discriminate. destruct (nth_error tys i) as [ty | ] eqn:N2; try discriminate.
  destruct (chosen o tys al l) as [l1 | ]; try discriminate. destruct (is_ptr ty && stable o x) eqn:Q; inv E.
  apply andb_true_iff in Q. destruct Q. destruct (IHl _ eq_refl) as [L IN]. split; [simpl; congruence | ].
  intros y [<- | J]; [exists i, ty; auto | auto].
Qed.

Lemma both_some: forall f a b s, both_ways f a b = Some s -> exists x y, a = Some x /\ b = Some y /\ s = f x y.
Proof. intros. destruct a, b; inv H; eauto. Qed.

Lemma map_some: forall A B (f: A -> B) a s, option_map f a = Some s -> exists x, a = Some x /\ s = f x.
Proof. intros. destruct a; inv H; eauto. Qed.

Lemma unless_some: forall b s x, unless b s = Some x -> b = true /\ s = Some x.
Proof. intros. destruct b; inv H; auto. Qed.

Lemma part_of_in: forall F G, (forall f, In f F -> In f G) -> part_of F G = true.
Proof.
  intros * H. unfold part_of. apply forallb_forall. intros f IN. apply existsb_exists. exists f. split; auto. destruct (fact_eq f f); congruence.
Qed.

Lemma staying_in: forall l F f, In f (staying l F) -> In f F.
Proof. unfold staying. intros * IN. apply filter_In in IN. tauto. Qed.

Lemma lasting_in: forall n l F f, In f (lasting n l F) -> In f F.
Proof. induction n; cbn [lasting]; intros l F f IN; [eapply staying_in; eauto | ]. cbv zeta in IN. destruct (Nat.eqb _ _); eauto using staying_in. Qed.

Lemma frame_right: forall G F l, part_of G (frame G F l) = true /\ part_of (frame G F l) (F ++ G) = true.
Proof.
  intros. unfold frame. cbv zeta. destruct (part_of G (lasting _ _ _)) eqn:P.
- split; auto. apply part_of_in. intros f IN. apply lasting_in in IN. apply in_or_app. tauto.
- split; apply part_of_in; intros; auto using in_or_app.
Qed.

Lemma write_cons: forall n d G c s sl, write_cases rules (S n) d G (LScons c s sl) =
  match write rules n O d G G (flat s nil), write_cases rules n d G sl with Some s', Some sl' => Some (LScons c s' sl') | _, _ => None end.
Proof. reflexivity. Qed.

Lemma write_covers: forall n,
  (forall c d G F l s', write rules n c d G F l = Some s' -> covers rules G F l s')
  /\ (forall d G sl sl', write_cases rules n d G sl = Some sl' -> cover_cases rules G sl sl').
Proof.
  induction n as [ | n [IH IHc]]; [split; intros; discriminate | ]. split.
- intros c d G F l s' W. cbn [write] in W. destruct l as [ | s l]; [inv W; constructor | ].
  destruct (match c with O => _ | S _ => _ end) as [lx [ | ax ly]] eqn:T.
  2: { destruct c; [ | discriminate T]. apply together_app in T. subst l. apply both_some in W. destruct W as (x & y & X & Y & ->).
    destruct (frame_right G F (s :: lx)) as [P1 P2]. apply (G_cut _ _ _ _ (s :: lx) (ax :: ly) _ _ P1 P2); eauto. }
  clear T. cbv zeta in W. set (d' := match l with nil => d | _ => pred d end) in *. clearbody d'. apply G_one.
  destruct s; try discriminate W.
  + apply map_some in W. destruct W as (x & X & ->). apply G_assign; eauto.
  + apply unless_some in W. destruct W as [SP W]. apply map_some in W. destruct W as (x & X & ->). apply G_set; eauto.
  + apply unless_some in W. destruct W as [SP W]. destruct (attempt rules _) as [[r l'] | ] eqn:A.
    * unfold attempt in A. destruct e; try discriminate.
      match type of A with match ?t with _ => _ end = _ => destruct t; try discriminate end. destruct (rules i) as [r0 | ] eqn:R; try discriminate.
      match type of A with (if ?t then _ else _) = _ => destruct t; try discriminate end. apply map_some in A. destruct A as (l3 & CH & A). inv A.
      apply chosen_stays in CH. destruct CH as [CN CH]. apply both_some in W. destruct W as (x & y & X & Y & ->).
      apply G_try; eauto.
    * destruct (asks rules e); try discriminate. apply map_some in W. destruct W as (x & X & ->). apply G_call; eauto.
  + apply unless_some in W. destruct W as [SP W]. apply map_some in W. destruct W as (x & X & ->). apply G_builtin; eauto.
  + destruct (if scalar (typeof e) then truth F e else None) as [b | ] eqn:K.
    * destruct (scalar (typeof e)) eqn:IT; try discriminate. eapply G_known; eauto.
    * apply both_some in W. destruct W as (x & y & X & Y & ->). apply G_if; [exact (IH _ _ _ _ _ _ X) | exact (IH _ _ _ _ _ _ Y)].
  + destruct l; try discriminate W. apply both_some in W. destruct W as (x & y & X & Y & ->).
    destruct (frame_right G F (Sloop s1 s2 :: nil)) as [P1 P2]. eapply G_loop; eauto.
  + inv W. constructor.
  + inv W. constructor.
  + inv W. constructor.
  + destruct l; try discriminate W. apply map_some in W. destruct W as (x & X & ->).
    destruct (frame_right G F (Sswitch e l0 :: nil)) as [P1 P2]. eapply G_switch; eauto.
- intros d G sl sl' W. destruct sl as [ | c s sl]; [inv W; constructor | rewrite write_cons in W].
  destruct (write rules n O d G G (flat s nil)) eqn:X; try discriminate.
  destruct (write_cases rules n d G sl) eqn:Y; inv W. constructor; eauto.
Qed.

End WRITTEN.

(** ** Runs *)

Definition tried (l: list (ident * rule)) (p: program) : program :=
  {| prog_defs := tried_defs l (prog_defs p); prog_public := prog_public p; prog_main := prog_main p;
     prog_types := prog_types p; prog_comp_env := prog_comp_env p; prog_comp_env_eq := prog_comp_env_eq p |}.

(** The source goes on with the statements [l] and then [k]. *)

Definition app_cont (l: list statement) (k: cont) : cont := fold_right Kseq k l.
Definition flats (l: list statement) : list statement := fold_right flat nil l.

Lemma flat_app: forall s l1 l2, flat s (l1 ++ l2) = flat s l1 ++ l2.
Proof. induction s; intros; simpl; auto. rewrite IHs2, IHs1. reflexivity. Qed.

Lemma call_app: forall l k, call_cont (app_cont l k) = call_cont k.
Proof. induction l; simpl; auto. Qed.

(** *** After an [if] *)

Lemma knowing_right: forall F le a b v m ge e, holds F le -> Loose.eval_expr ge e le m a v -> bool_val v (typeof a) m = Some b ->
  holds (knowing F a b) le.
Proof.
  unfold knowing. intros * H E B. destruct (scalar (typeof a)) eqn:S; auto. eapply learned_right; eauto. eapply bool_tells; eauto.
Qed.

Lemma holds_frame: forall F G G1 le, part_of G1 (F ++ G) = true -> holds F le -> holds G le -> holds G1 le.
Proof. intros. eapply part_holds; eauto using holds_app. Qed.

(** *** The runs of the new program *)

Section TRIED.

Variable all_rules: list (ident * rule).
Variable p: program.

Local Notation rules := (rules_of (usable all_rules (prog_defs p))).
Local Notation ge := (globalenv p).
Local Notation tge := (globalenv (tried all_rules p)).
Local Notation fdef := (try_fundef rules).
Local Notation new := (try_function rules).
Local Notation covers := (covers rules).
Local Notation starts := (starts rules).
Local Notation cover_cases := (cover_cases rules).

Lemma progmatch: match_program (fun _ f tf => tf = fdef f) eq (program_of_program p) (program_of_program (tried all_rules p)).
Proof. exact (match_transform_program fdef (program_of_program p)). Qed.

Lemma same_symbols: forall x, Genv.find_symbol tge x = Genv.find_symbol ge x.
Proof. exact (Genv.find_symbol_transf progmatch). Qed.

Definition same_eval := keep_eval ge tge eq_refl same_symbols.
Definition same_evals := keep_evals ge tge eq_refl same_symbols.
Definition same_alloc := keep_alloc ge tge eq_refl.
Definition same_assign := keep_assign ge tge eq_refl.

Lemma same_function: forall f, fn_return (new f) = fn_return f /\ fn_callconv (new f) = fn_callconv f
  /\ fn_params (new f) = fn_params f /\ fn_vars (new f) = fn_vars f /\ fn_temps (new f) = fn_temps f.
Proof. intros. unfold try_function. destruct (changes _ _); auto 6. destruct (written _ f); auto 6. Qed.

Lemma same_type: forall fd, type_of_fundef (fdef fd) = type_of_fundef fd.
Proof.
  destruct fd as [f | ]; [ | reflexivity]. simpl. unfold type_of_function. destruct (same_function f) as (-> & -> & -> & _). reflexivity.
Qed.

Lemma same_received: forall fd tys vl, received (fdef fd) tys vl = received fd tys vl.
Proof. destruct fd; reflexivity. Qed.

Lemma body_covers: forall f, new f = f \/ covers nil nil (flat (fn_body f) nil) (fn_body (new f)).
Proof.
  intros f. unfold try_function. destruct (changes _ _); auto. destruct (written _ f) as [s | ] eqn:W; auto.
  right. unfold written in W. revert W. generalize most_deep as d. induction d as [ | d IH]; cbn [write_within]; cbv zeta; intros W; [apply write_covers in W; exact W | ].
  destruct (write _ _ _ _ _ _ _) as [x | ] eqn:X; [ | discriminate W]. destruct (weight x <=? most_statements); [inv W; apply write_covers in X; exact X | auto].
Qed.

Lemma reads_to: forall e le m a a', reads ge e le m a a' -> reads tge e le m a a'.
Proof.
  induction 1; try (econstructor; eauto; fail).
- eapply reads_answer; eauto; apply same_eval; auto.
- eapply reads_pointer; eauto; apply same_eval; auto.
Qed.

Lemma reads_list_to: forall e le m al al', list_forall2 (reads ge e le m) al al' -> list_forall2 (reads tge e le m) al al'.
Proof. induction 1; constructor; auto using reads_to. Qed.

(** *** The functions [taken] *)

Definition free_of (e: env) : Prop := forall f r, rules f = Some r -> e!(taken r) = None.

Lemma add_all_in: forall l t x, mem x (add_all l t) = true <-> mem x t = true \/ In x l.
Proof.
  unfold add_all. induction l as [ | y l IH]; intros t x; simpl; [tauto | ].
  rewrite IH. unfold mem. rewrite PTree.gsspec. destruct (peq x y); intuition congruence.
Qed.

Lemma rule_in: forall f r, rules f = Some r -> ready all_rules (prog_defs p) = true /\ exists g, In (g, r) all_rules.
Proof.
  intros f r R. unfold rules_of, usable in R. destruct (ready _ _).
- split; auto. apply PTree_Properties.in_of_list in R. eauto.
- cbn in R. rewrite PTree.gempty in R. discriminate.
Qed.

Lemma taken_there: forall f r, rules f = Some r ->
  (forall y g, In (y, Gfun (Internal g)) (prog_defs p) -> ~ In (taken r) (var_names (fn_vars g)))
  /\ exists fd, (PTree_Properties.of_list (prog_defs p))!(taken r) = Some (Gfun fd) /\ is_taken (length (passed r)) fd = true.
Proof.
  intros f r R. apply rule_in in R. destruct R as (RD & g & I). unfold ready in RD. cbv zeta in RD. rewrite forallb_forall in RD.
  specialize (RD _ I). cbn [snd] in RD. apply andb_true_iff in RD. destruct RD as [V D]. split.
- intros y h J K. apply negb_true_iff in V. enough (mem (taken r) (variables_in (prog_defs p)) = true) by congruence.
  unfold variables_in. apply add_all_in. right. apply in_flat_map. eexists; split; [exact J | exact K].
- match type of D with match ?t with _ => _ end = _ => destruct t as [[fd | ] | ] eqn:E; try discriminate end. exists fd. auto.
Qed.

Definition fine_body (fd: fundef) : Prop :=
  match fd with Internal f => forall g r, rules g = Some r -> ~ In (taken r) (var_names (fn_vars f)) | _ => True end.

Lemma defined_fine: forall x fd, In (x, Gfun fd) (prog_defs p) -> fine_body fd.
Proof. intros x [f | ] I; simpl; auto. intros g r R. exact (proj1 (taken_there _ _ R) _ _ I). Qed.

Lemma alloc_free: forall e m vars e' m', alloc_variables ge e m vars e' m' ->
  forall x, e!x = None -> ~ In x (var_names vars) -> e'!x = None.
Proof.
  induction 1; intros x N I; auto. simpl in I. apply IHalloc_variables; [ | tauto].
  rewrite PTree.gso; auto.
Qed.

Lemma entry_free: forall f vargs m e le m1, function_entry2 ge f vargs m e le m1 -> fine_body (Internal f) -> free_of e.
Proof.
  intros * E F g r R. inv E. eapply alloc_free; eauto using PTree.gempty.
Qed.

Lemma entry_same: forall f vargs m e le m1, function_entry2 ge f vargs m e le m1 -> function_entry2 tge (new f) vargs m e le m1.
Proof.
  intros * E. destruct (same_function f) as (_ & _ & P & V & T). inv E. constructor; rewrite ?P, ?V, ?T; auto using same_alloc.
Qed.

(** *** Positions *)

Inductive follow : facts -> list statement -> cont -> cont -> Prop :=
  | follow_base: forall G k k', base G k k' -> follow G nil k k'
  | follow_seq: forall G G1 l1 l2 s1 k k', part_of G G1 = true -> covers G G1 l1 s1 -> follow G l2 k k' -> follow G1 (l1 ++ l2) k (Kseq s1 k')

(** Continuations that do not begin with a statement. *)

with base : facts -> cont -> cont -> Prop :=
  | base_call: forall G k k', called k k' -> base G k k'
  | base_loop1: forall G G1 s1 s2 s1' s2' l k k', part_of G G1 = true -> covers G1 G1 (flat s1 nil) s1' -> covers G1 G1 (flat s2 nil) s2' ->
      follow G (flats l) k k' -> base G1 (Kloop1 s1 s2 (app_cont l k)) (Kloop1 s1' s2' k')
  | base_loop2: forall G G1 s1 s2 s1' s2' l k k', part_of G G1 = true -> covers G1 G1 (flat s1 nil) s1' -> covers G1 G1 (flat s2 nil) s2' ->
      follow G (flats l) k k' -> base G1 (Kloop2 s1 s2 (app_cont l k)) (Kloop2 s1' s2' k')
  | base_switch: forall G G1 l k k', part_of G G1 = true -> follow G (flats l) k k' -> base G1 (Kswitch (app_cont l k)) (Kswitch k')

(** Waiting calls. If the calling function is changed, what counts is where it goes on for each result. *)

with called : cont -> cont -> Prop :=
  | called_stop: called Kstop Kstop
  | called_same: forall o f e le k k', new f = f -> same k k' -> called (Kcall o f e le k) (Kcall o f e le k')
  | called_new: forall o f f' e le l k k', free_of e -> fn_return f' = fn_return f ->
      (forall v m, exists G F l1 l2 s1 k1,
         star loose_step tge (State f' Sskip k' e (set_opttemp o v le) m) E0 (State f' s1 k1 e (set_opttemp o v le) m)
         /\ holds G (set_opttemp o v le) /\ holds F (set_opttemp o v le) /\ flats l = l1 ++ l2 /\ covers G F l1 s1 /\ follow G l2 k k1) ->
      called (Kcall o f e le (app_cont l k)) (Kcall o f' e le k')

(** In a function that is not changed. *)

with same : cont -> cont -> Prop :=
  | same_call: forall k k', called k k' -> same k k'
  | same_seq: forall s k k', same k k' -> same (Kseq s k) (Kseq s k')
  | same_loop1: forall s1 s2 k k', same k k' -> same (Kloop1 s1 s2 k) (Kloop1 s1 s2 k')
  | same_loop2: forall s1 s2 k k', same k k' -> same (Kloop2 s1 s2 k) (Kloop2 s1 s2 k')
  | same_switch: forall k k', same k k' -> same (Kswitch k) (Kswitch k').

(** Jumping out of a loop or a [switch]. *)

Definition jumps (s: statement) : Prop := s = Sbreak \/ s = Scontinue.

Inductive related : state -> state -> Prop :=
  | rel_at: forall f f' s l k G F l1 l2 s' k' e le m,
      free_of e -> fn_return f' = fn_return f -> holds G le -> holds F le -> flat s (flats l) = l1 ++ l2 -> covers G F l1 s' -> follow G l2 k k' ->
      related (State f s (app_cont l k) e le m) (State f' s' k' e le m)
  | rel_jump: forall f f' s l k k' G l2 e le m,
      free_of e -> fn_return f' = fn_return f -> jumps s -> holds G le -> follow G l2 k k' ->
      related (State f s (app_cont l k) e le m) (State f' s k' e le m)
  | rel_same: forall f s k k' e le m, same k k' -> new f = f ->
      related (State f s k e le m) (State f s k' e le m)
  | rel_call: forall fd args k k' m, fine_body fd -> called k k' ->
      related (Callstate fd args k m) (Callstate (fdef fd) args k' m)
  | rel_return: forall v k k' m, called k k' -> related (Returnstate v k m) (Returnstate v k' m).

Lemma silent: forall s t s', step2 tge s t s' -> star loose_step tge s t s'.
Proof. intros. apply star_one, step2_loose; auto. Qed.

Lemma base_no_seq: forall G k k', base G k k' -> forall s k1, k <> Kseq s k1.
Proof. intros * B. inv B; intros; try discriminate. match goal with X: called _ _ |- _ => inv X; discriminate end. Qed.

Lemma follow_calls: forall G l k k', follow G l k k' -> forall k1 k1', call_cont k = k1 -> call_cont k' = k1' -> called k1 k1'
with base_calls: forall G k k', base G k k' -> forall k1 k1', call_cont k = k1 -> call_cont k' = k1' -> called k1 k1'.
Proof.
- intros * H. destruct H; intros * E1 E2; [eapply base_calls; eauto | simpl in E2; eapply follow_calls; eauto].
- intros * H. destruct H; intros * E1 E2; simpl in *; rewrite ?call_app in E1; try (eapply follow_calls; eauto; fail).
  match goal with X: called _ _ |- _ => rename X into C end. subst. destruct C; simpl; econstructor; eauto.
Qed.

Lemma same_calls: forall k k', same k k' -> called (call_cont k) (call_cont k').
Proof. induction 1; simpl; auto. destruct H; simpl; econstructor; eauto. Qed.

(** The end of a list. *)

Lemma nil_star: forall G F l s', covers G F l s' -> l = nil -> forall f k e le m,
  star loose_step tge (State f s' k e le m) E0 (State f Sskip k e le m).
Proof.
  intros * C. induction C; intros N f k e le m; try discriminate; [constructor | ].
  apply app_eq_nil in N. destruct N as [-> ->].
  eapply star_left; [apply step2_loose; constructor | | reflexivity].
  eapply star_trans; [apply IHC1; auto | | reflexivity].
  eapply star_left; [apply step2_loose; constructor | apply IHC2; auto | reflexivity].
Qed.

Lemma follow_nil: forall G l k k', follow G l k k' -> l = nil -> forall f e le m, holds G le ->
  exists G1 k1, star loose_step tge (State f Sskip k' e le m) E0 (State f Sskip k1 e le m) /\ holds G1 le /\ base G1 k k1.
Proof.
  fix IH 5. intros * H. destruct H; intros N f e le m HO.
- exists G, k'. split; [constructor | auto].
- apply app_eq_nil in N. destruct N as [-> ->]. destruct (IH _ _ _ _ H1 eq_refl f e le m (part_holds _ _ _ H HO)) as (G2 & k1 & ST & B). exists G2, k1. split; auto.
  eapply star_left; [apply step2_loose; constructor | | reflexivity].
  eapply star_trans; [eapply nil_star; eauto | exact ST | reflexivity].
Qed.

Lemma jump_out: forall G l k k', follow G l k k' -> forall s f e le m, jumps s -> holds G le ->
  exists G1 k1, star loose_step tge (State f s k' e le m) E0 (State f s k1 e le m) /\ holds G1 le /\ base G1 k k1.
Proof.
  fix IH 5. intros * H. destruct H; intros s f e le m J HO.
- exists G, k'. split; [constructor | auto].
- destruct (IH _ _ _ _ H1 s f e le m J (part_holds _ _ _ H HO)) as (G2 & k1 & ST & B). exists G2, k1. split; auto.
  destruct J as [-> | ->]; (eapply star_left; [apply step2_loose; constructor | exact ST | reflexivity]).
Qed.

(** The next statement. *)

Lemma settle_in: forall G F l1 s', covers G F l1 s' -> forall a l, l1 = a :: l -> forall f k' e le m l2 k, holds G le -> holds F le -> follow G l2 k k' ->
  exists G' F' l1' s1 l2' k1, star loose_step tge (State f s' k' e le m) E0 (State f s1 k1 e le m)
    /\ holds G' le /\ holds F' le /\ starts G' F' a l1' s1 /\ l ++ l2 = l1' ++ l2' /\ follow G' l2' k k1.
Proof.
  intros G F l1 s' C. induction C; intros a0 l0 E f k' e le m l3 k H1 H2 FO; try discriminate.
- match goal with P: part_of G1 (F ++ G) = true |- _ => pose proof (holds_frame _ _ _ _ P H2 H1) as HG end. destruct l1 as [ | a l1].
  + simpl in E. subst l2. destruct (IHC2 _ _ eq_refl f k' e le m _ _ H1 HG FO) as (G' & F' & l1' & s3 & l2' & k1 & ST & Z).
    exists G', F', l1', s3, l2', k1. split; [ | exact Z].
    eapply star_left; [apply step2_loose; constructor | | reflexivity].
    eapply star_trans; [eapply nil_star; eauto | | reflexivity].
    eapply star_left; [apply step2_loose; constructor | exact ST | reflexivity].
  + inv E. match goal with P: part_of G G1 = true |- _ =>
      destruct (IHC1 _ _ eq_refl f (Kseq s2 k') e le m _ _ HG H2 (follow_seq _ _ _ _ _ _ _ P C2 FO)) as (G' & F' & l1' & s3 & l2' & k1 & ST & Z0 & Z1 & Z2 & Z3 & Z4) end.
    exists G', F', l1', s3, l2', k1. split; [ | rewrite <- app_assoc; auto 6].
    eapply star_left; [apply step2_loose; constructor | exact ST | reflexivity].
- inv E. do 6 eexists. split; [constructor | ]. eauto 7.
Qed.

Lemma settle_next: forall G l1 k k', follow G l1 k k' -> forall a l, l1 = a :: l -> forall f e le m, holds G le ->
  exists G' F' l1' s1 l2' k1, star loose_step tge (State f Sskip k' e le m) E0 (State f s1 k1 e le m)
    /\ holds G' le /\ holds F' le /\ starts G' F' a l1' s1 /\ l = l1' ++ l2' /\ follow G' l2' k k1.
Proof.
  fix IH 5. intros * FO. destruct FO; intros a l0 E f e le m HO; [discriminate | ].
  pose proof (part_holds _ _ _ H HO) as HG. destruct l1 as [ | b l1].
- simpl in E. destruct (IH _ _ _ _ FO _ _ E f e le m HG) as (G' & F' & l1' & s3 & l2' & k1 & ST & Z).
  exists G', F', l1', s3, l2', k1. split; [ | exact Z].
  eapply star_left; [apply step2_loose; constructor | | reflexivity].
  eapply star_trans; [eapply nil_star; eauto | exact ST | reflexivity].
- inv E. destruct (settle_in _ _ _ _ H0 _ _ eq_refl f k' e le m _ _ HG HO FO) as (G' & F' & l1' & s3 & l2' & k1 & ST & Z).
  exists G', F', l1', s3, l2', k1. split; [ | exact Z].
  eapply star_left; [apply step2_loose; constructor | exact ST | reflexivity].
Qed.

Lemma settle: forall G F l1 s' l2 k k' a l f e le m, covers G F l1 s' -> follow G l2 k k' -> holds G le -> holds F le -> l1 ++ l2 = a :: l ->
  exists G' F' l1' s1 l2' k1, star loose_step tge (State f s' k' e le m) E0 (State f s1 k1 e le m)
    /\ holds G' le /\ holds F' le /\ starts G' F' a l1' s1 /\ l = l1' ++ l2' /\ follow G' l2' k k1.
Proof.
  intros * C FO HG H E. destruct l1 as [ | b l1].
- simpl in E. destruct (settle_next _ _ _ _ FO _ _ E f e le m HG) as (G' & F' & l1' & s3 & l2' & k1 & ST & Z).
  exists G', F', l1', s3, l2', k1. split; [ | exact Z]. eapply star_trans; [eapply nil_star; eauto | exact ST | reflexivity].
- inv E. eapply settle_in; eauto.
Qed.

Lemma finish: forall G F l1 s' l2 k k' f e le m, covers G F l1 s' -> follow G l2 k k' -> holds G le -> l1 ++ l2 = nil ->
  exists G1 k1, star loose_step tge (State f s' k' e le m) E0 (State f Sskip k1 e le m) /\ holds G1 le /\ base G1 k k1.
Proof.
  intros * C FO HG E. apply app_eq_nil in E. destruct E as [-> ->]. destruct (follow_nil _ _ _ _ FO eq_refl f e le m HG) as (G1 & k1 & ST & B).
  exists G1, k1. split; auto. eapply star_trans; [eapply nil_star; eauto | exact ST | reflexivity].
Qed.

(** *** Calls of [taken] *)

Lemma stable_ptr: forall o a, stable o a = true -> is_ptr (typeof a) = true.
Proof.
  destruct a; simpl; intros E; try discriminate; try (apply andb_true_iff in E; tauto). destruct a; try discriminate. exact E.
Qed.

Lemma cast_ptr: forall v ty ty' m w m', is_ptr ty = true -> is_ptr ty' = true -> sem_cast v ty ty' m = Some w ->
  w = v /\ sem_cast v ty any_pointer m' = Some v.
Proof.
  intros * P P' C. destruct ty; try discriminate. destruct ty'; try discriminate.
  unfold sem_cast in *. cbn in *. destruct v; inv C; auto.
Qed.

Lemma stable_reads: forall o a e le m a', stable o a = true -> reads ge e le m a a' -> a' = a.
Proof.
  intros o a e le m. induction a; intros a' S R; simpl in S; try discriminate.
- inv R; auto.
- destruct a; try discriminate. inv R; auto. match goal with X: reads _ _ _ _ (Evar _ _) _ |- _ => inv X end; auto.
- apply andb_true_iff in S. destruct S as [_ S]. inv R; auto. f_equal; auto.
Qed.

Lemma stable_eval: forall o a e le m v w m', stable o a = true -> Clight.eval_expr ge e le m a v ->
  Clight.eval_expr tge e (set_opttemp o w le) m' a v.
Proof.
  intros o a e le m v w m' S. revert v. induction a; intros v E; simpl in S; try discriminate.
- apply andb_true_iff in S. destruct S as [_ S]. inv E; [ | match goal with X: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
  constructor. destruct o as [y | ]; simpl; auto. rewrite PTree.gso; auto. apply negb_true_iff, Pos.eqb_neq in S. auto.
- destruct a; try discriminate. inv E; [ | match goal with X: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
  constructor. match goal with X: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end;
  [apply eval_Evar_local; auto | apply eval_Evar_global; auto; rewrite same_symbols; auto].
- apply andb_true_iff in S. destruct S as [P S]. inv E; [ | match goal with X: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
  match goal with X: Clight.eval_expr _ _ _ _ a ?u, Y: sem_cast _ _ _ _ = _ |- _ =>
    pose proof (cast_ptr _ _ _ _ _ m' (stable_ptr _ _ S) P Y) as [-> _]; econstructor; [apply IHa; eauto | ];
    destruct (typeof a) eqn:TY; try (rewrite <- TY in Y; pose proof (stable_ptr _ _ S) as Z; rewrite TY in Z; discriminate Z);
    destruct t; try discriminate P; exact Y end.
Qed.

Definition passes (e: env) (le: temp_env) (m: Mem.mem) (a: expr) : Prop :=
  exists v, Clight.eval_expr tge e le m a v /\ sem_cast v (typeof a) any_pointer m = Some v.

Lemma stays_passes: forall o tys more al al' a e le m vl w m', stays o tys al a ->
  list_forall2 (reads ge e le m) al al' -> Clight.eval_exprlist ge e le m al' (tys ++ more) vl ->
  passes e (set_opttemp o w le) m' a.
Proof.
  intros * (i & ty & N1 & N2 & P & S) R E.
  assert (N3: nth_error (tys ++ more) i = Some ty) by (rewrite nth_error_app1; auto; apply nth_error_Some; congruence). clear N2.
  revert i vl al al' R E N1 N3. generalize (tys ++ more) as l. intros l i. revert l. induction i; intros l vl al al' R E N1 N3; inv R; try discriminate; inv E; try discriminate; simpl in *.
- inv N1. inv N3. match goal with X: reads _ _ _ _ _ _ |- _ => apply (stable_reads o) in X; auto; subst end.
  match goal with X: Clight.eval_expr _ _ _ _ _ ?v1, Y: sem_cast _ _ _ _ = _ |- _ =>
    exists v1; split; [eapply stable_eval; eauto | eapply (cast_ptr _ _ _ _ _ m' (stable_ptr _ _ S) P Y)] end.
- eapply IHi; eauto.
Qed.

Lemma passed_list: forall e le m l, (forall a, In a l -> passes e le m a) ->
  exists vl, Clight.eval_exprlist tge e le m l (repeat any_pointer (length l)) vl /\ length vl = length l.
Proof.
  induction l; intros H; [exists nil; split; [constructor | reflexivity] | ].
  destruct IHl as (vl & E & L); [intros; apply H; right; auto | ]. destruct (H a) as (v & E1 & C); [left; auto | ].
  exists (v :: vl). split; [econstructor; eauto | simpl; congruence].
Qed.

Lemma bound: forall params vl le, length params = length vl -> exists le', bind_parameter_temps params vl le = Some le'.
Proof. induction params as [ | [x t] l IH]; intros [ | v vl] le L; try discriminate; simpl; eauto. Qed.

Lemma run_taken: forall g r l f k e le m, rules g = Some r -> length l = length (passed r) -> free_of e ->
  (forall a, In a l -> passes e le m a) ->
  star loose_step tge (State f (call_taken r l) k e le m) E0 (State f Sskip k e le m).
Proof.
  intros * R L FR P. destruct (taken_there _ _ R) as (_ & fd & D & T).
  change ((prog_defmap (program_of_program p))!(taken r) = Some (Gfun fd)) in D. apply Genv.find_def_symbol in D.
  destruct D as (b & SY & DE). apply Genv.find_funct_ptr_iff in DE.
  assert (F1: Genv.find_funct_ptr tge b = Some (fdef fd)) by exact (Genv.find_funct_ptr_transf progmatch _ DE).
  assert (S1: Genv.find_symbol tge (taken r) = Some b) by (rewrite same_symbols; exact SY).
  unfold is_taken in T. destruct fd as [f0 | ]; try discriminate.
  destruct (fn_vars f0) eqn:FV; try discriminate. destruct (fn_temps f0) eqn:FT; try discriminate. destruct (fn_body f0) eqn:FB; try discriminate.
  apply andb_true_iff in T. destruct T as [TY NR]. apply proj_sumbool_true in TY, NR.
  assert (SA: fdef (Internal f0) = Internal f0).
  { cbn [try_fundef]. unfold try_function, changes. rewrite FB. reflexivity. }
  rewrite SA in F1. destruct (passed_list _ _ _ _ P) as (vl & EV & LV).
  assert (LP: length (fn_params f0) = length vl).
  { simpl in TY. unfold type_of_function, taken_type in TY. inv TY.
    match goal with X: type_of_params _ = _ |- _ => apply (f_equal (@length type)) in X; rewrite repeat_length in X; rename X into Z end.
    rewrite LV, L, <- Z. clear. induction (fn_params f0) as [ | [] ? IH]; simpl; auto. }
  destruct (bound _ _ (create_undef_temps (fn_temps f0)) LP) as (le1 & BP).
  eapply star_left; [apply step2_loose; eapply step_call with (vf := Vptr b Ptrofs.zero) (fd := Internal f0) (tyargs := repeat any_pointer (length l)) | | reflexivity].
  - reflexivity.
  - eapply eval_Elvalue; [apply eval_Evar_global; [eapply FR; eauto | exact S1] | apply deref_loc_reference; reflexivity].
  - exact EV.
  - simpl. rewrite dec_eq_true. exact F1.
  - rewrite TY, L. reflexivity.
  - eapply star_left; [apply step2_loose; constructor; econstructor; rewrite ?FV, ?FT | | reflexivity].
    + constructor.
    + exact NR.
    + intros x y I J. destruct J.
    + constructor.
    + rewrite FT in BP. exact BP.
    + rewrite FB. eapply star_left; [apply step2_loose; eapply step_skip_call; [exact I | reflexivity] | | reflexivity].
      apply star_one. apply step2_loose. constructor.
Qed.

(** After the call, [yes] or [no] goes on, as the result says. *)

Lemma choose: forall g r l yes no F o v f k e le m, rules g = Some r -> length l = length (passed r) -> free_of e ->
  (forall a, In a l -> passes e (set_opttemp o v le) m a) -> holds F le ->
  exists b, holds (learn o b (forget o F)) (set_opttemp o v le)
    /\ star loose_step tge
      (State f (Sifthenelse any_outcome (if when r then Ssequence (call_taken r l) yes else yes)
                                   (if when r then no else Ssequence (call_taken r l) no)) k e (set_opttemp o v le) m) E0
      (State f (if b then yes else no) k e (set_opttemp o v le) m).
Proof.
  intros * R L FR P H. exists (outcome_of v). split; [apply holds_learn; [auto | apply outcome_says] | ].
  set (le1 := set_opttemp o v le) in *. set (b := outcome_of v). clearbody le1 b.
  assert (GO: forall x, star loose_step tge (State f (Ssequence (call_taken r l) x) k e le1 m) E0 (State f x k e le1 m)).
  { intros x. eapply star_left; [apply step2_loose; constructor | | reflexivity].
    eapply star_trans; [eapply run_taken; eauto | | reflexivity]. apply star_one, step2_loose. constructor. }
  eapply star_left with (t1 := E0) (t2 := E0); [ | | reflexivity].
- set (n := if b then Int.one else Int.zero).
  eapply loose_state with (s1 := Sifthenelse (Econst_int n (Tint I32 Signed noattr)) _ _).
  + apply in_if. apply reads_number with (v := Vint n); [ | reflexivity].
    exists Mint32; split; reflexivity.
  + apply full_other; [reflexivity | ]. eapply step_ifthenelse with (b := b); [constructor | ].
    destruct b; reflexivity.
- destruct b; destruct (when r); auto; constructor.
Qed.

(** *** Steps *)

Lemma follow_based: forall G l k k', follow G l k k' -> exists G1 k1, base G1 k k1.
Proof. fix IH 5. intros * H. destruct H; eauto. Qed.

Lemma app_seq: forall G l k0 k1 s k, base G k0 k1 -> app_cont l k0 = Kseq s k -> exists l', l = s :: l' /\ k = app_cont l' k0.
Proof.
  intros * B E. destruct l as [ | a l]; simpl in E; [exfalso; eapply base_no_seq; eauto | ]. inv E. eauto.
Qed.

Lemma app_other: forall l k0 k, app_cont l k0 = k -> (forall s k1, k <> Kseq s k1) -> l = nil /\ k0 = k.
Proof. intros * E N. destruct l; simpl in E; [auto | exfalso; eapply N; eauto]. Qed.

Lemma cases_seq: forall G sl sl', cover_cases G sl sl' ->
  covers G G (flat (seq_of_labeled_statement sl) nil) (seq_of_labeled_statement sl').
Proof.
  fix IH 4. intros * C. destruct C; simpl; [constructor | ].
  replace (flat s (flat (seq_of_labeled_statement sl) nil)) with (flat s nil ++ flat (seq_of_labeled_statement sl) nil) by (rewrite <- flat_app; reflexivity).
  apply G_cut with (G1 := G); auto; apply part_of_in; auto using in_or_app.
Qed.

Lemma cases_select: forall G n sl sl', cover_cases G sl sl' -> cover_cases G (select_switch n sl) (select_switch n sl').
Proof.
  intros G n.
  assert (D: forall sl sl', cover_cases G sl sl' -> cover_cases G (select_switch_default sl) (select_switch_default sl')).
  { induction sl as [ | c s sl IH]; intros sl' C; inv C; simpl; [constructor | ]. destruct c; [auto | constructor; auto]. }
  assert (Q: forall sl sl', cover_cases G sl sl' -> match select_switch_case n sl, select_switch_case n sl' with
      | Some x, Some y => cover_cases G x y | None, None => True | _, _ => False end).
  { induction sl as [ | c s sl IH]; intros sl' C; inv C; cbn; [exact Logic.I | ]. destruct c as [z | ]; [destruct (zeq z n); [constructor; auto | apply IH; auto] | apply IH; auto]. }
  intros * C. unfold select_switch. specialize (Q _ _ C). destruct (select_switch_case n sl), (select_switch_case n sl'); try contradiction; auto.
Qed.

Lemma reads_in_to: forall e le m s s1, reads_in ge e le m s s1 -> reads_in tge e le m s s1.
Proof. induction 1; constructor; auto using reads_to, reads_list_to. Qed.

Lemma bool_says: forall v ty m b b', scalar ty = true -> says b v -> bool_val v ty m = Some b' -> b' = b.
Proof. intros * T S B. eapply says_tells; eauto. eapply bool_tells; eauto. Qed.

Lemma find_same: forall vf fd, Genv.find_funct ge vf = Some fd -> Genv.find_funct tge vf = Some (fdef fd) /\ fine_body fd.
Proof.
  intros * F. split; [exact (Genv.find_funct_transf progmatch _ F) | ].
  destruct (Genv.find_funct_inversion _ _ F) as (x & I). exact (defined_fine _ _ I).
Qed.

(** The part of a step that both programs do. *)

Lemma call_same: forall f' o a al a' al' k' e le m tyargs tyres cconv more vf vl fd,
  reads ge e le m a a' -> list_forall2 (reads ge e le m) al al' ->
  classify_fun (typeof a') = fun_case_f tyargs tyres cconv -> Clight.eval_expr ge e le m a' vf ->
  Clight.eval_exprlist ge e le m al' (tyargs ++ more) vl -> Genv.find_funct ge vf = Some fd ->
  type_of_fundef fd = Tfunction tyargs tyres cconv -> more = nil \/ cc_vararg cconv <> None ->
  loose_step tge (State f' (Scall o a al) k' e le m) E0 (Callstate (fdef fd) (received fd tyargs vl) (Kcall o f' e le k') m).
Proof.
  intros. eapply loose_state; [apply in_call; [apply reads_to; eauto | apply reads_list_to; eauto] | ].
  destruct (find_same _ _ H4) as [FF _].
  rewrite <- (same_received fd). eapply full_call with (vf := vf) (more := more); eauto; [apply same_eval; auto | apply same_evals; auto | rewrite same_type; auto].
Qed.

Lemma same_label: forall l s k k', same k k' ->
  match find_label l s k with
  | Some (s1, k1) => exists k1', find_label l s k' = Some (s1, k1') /\ same k1 k1'
  | None => find_label l s k' = None end
with same_label_cases: forall l sl k k', same k k' ->
  match find_label_ls l sl k with
  | Some (s1, k1) => exists k1', find_label_ls l sl k' = Some (s1, k1') /\ same k1 k1'
  | None => find_label_ls l sl k' = None end.
Proof.
- intros l. induction s; intros k k' C; simpl; auto.
  + pose proof (IHs1 _ _ (same_seq s2 _ _ C)) as Y. destruct (find_label l s1 (Kseq s2 k)) as [[] | ].
    * destruct Y as (K' & Z & Y). exists K'. rewrite Z. split; [reflexivity | exact Y].
    * rewrite Y. exact (IHs2 _ _ C).
  + pose proof (IHs1 _ _ C) as Y. destruct (find_label l s1 k) as [[] | ].
    * destruct Y as (K' & Z & Y). exists K'. rewrite Z. split; [reflexivity | exact Y].
    * rewrite Y. exact (IHs2 _ _ C).
  + pose proof (IHs1 _ _ (same_loop1 s1 s2 _ _ C)) as Y. destruct (find_label l s1 (Kloop1 s1 s2 k)) as [[] | ].
    * destruct Y as (K' & Z & Y). exists K'. rewrite Z. split; [reflexivity | exact Y].
    * rewrite Y. exact (IHs2 _ _ (same_loop2 s1 s2 _ _ C)).
  + exact (same_label_cases l l0 _ _ (same_switch _ _ C)).
  + destruct (ident_eq l l0); [eauto | exact (IHs _ _ C)].
- intros l. induction sl; intros k k' C; simpl; auto.
  pose proof (same_label l s _ _ (same_seq (seq_of_labeled_statement sl) _ _ C)) as Y. destruct (find_label l s (Kseq _ k)) as [[] | ].
  + destruct Y as (K' & Z & Y). exists K'. rewrite Z. split; [reflexivity | exact Y].
  + rewrite Y. exact (IHsl _ _ C).
Qed.

Lemma same_step: forall f s k e le m t s' k', loose_step ge (State f s k e le m) t s' -> same k k' -> new f = f ->
  exists q, star loose_step tge (State f s k' e le m) t q /\ related s' q.
Proof.
  intros * H SK U. inversion H as [? ? s1 ? ? ? ? ? ? R FS | | ]; subst; clear H.
  assert (ONE: forall q, full_step tge (State f s1 k' e le m) t q -> related s' q -> exists q, star loose_step tge (State f s k' e le m) t q /\ related s' q).
  { intros q X Y. exists q. split; auto. apply star_one. eapply loose_state; [apply reads_in_to; eauto | exact X]. }
  inversion FS as [ | ? ? ? NC ST]; subst; clear FS.
- apply reads_in_shape in R. destruct R as (a0 & al0 & -> & R1 & R2). eexists. split; [apply star_one; eapply call_same; eauto | ].
  apply rel_call; [eapply find_same; eauto | constructor; auto].
- assert (GO: forall s2, step2 tge (State f s1 k' e le m) t s2 -> related s' s2 -> exists q, star loose_step tge (State f s k' e le m) t q /\ related s' q).
  { intros s2 X Y. eapply ONE; [apply full_other; [exact NC | exact X] | exact Y]. }
  assert (CC: is_call_cont k -> called k k' /\ is_call_cont k').
  { intros I. destruct SK; try contradiction I. split; auto. destruct H; try contradiction I; exact Logic.I. }
  clear ONE R. unfold step2 in ST. inv ST; try discriminate NC;
  try (match goal with X: _ \/ _ |- _ => destruct X; subst end);
  try (match type of SK with same (_ _ _) _ => idtac | same (_ _) _ => idtac end; inversion SK; subst; clear SK;
       [match goal with X: called _ _ |- _ => inversion X end | ]);
  try (eapply GO; [solve [econstructor; eauto using same_assign; first [apply same_eval; eassumption | apply same_evals; eassumption]] | constructor; auto; constructor; auto]; fail).
  + eapply GO; [ | apply rel_same; eassumption]. econstructor; [apply same_evals; eassumption | ].
    eapply external_call_symbols_preserved; [exact (Genv.senv_transf progmatch) | eassumption].
  + eapply GO; [apply step_return_0; eassumption | constructor; apply same_calls; auto].
  + eapply GO; [eapply step_return_1; [apply same_eval; eassumption | eassumption | eassumption] | constructor; apply same_calls; auto].
  + destruct CC as [C1 C2]; [assumption | ]. eapply GO; [apply step_skip_call; eassumption | constructor; eassumption].
  + match goal with X: find_label ?l ?b (call_cont k) = _ |- _ =>
      pose proof (same_label l b _ _ (same_call _ _ (same_calls _ _ SK))) as Y; rewrite X in Y; destruct Y as (k1' & Y1 & Y2) end.
    eapply GO; [apply step_goto; exact Y1 | apply rel_same; auto].
Qed.

(** In a function that is changed. *)

Lemma jump_step: forall f f' s l k k' G l2 e le m t s', loose_step ge (State f s (app_cont l k) e le m) t s' ->
  free_of e -> fn_return f' = fn_return f -> jumps s -> holds G le -> follow G l2 k k' ->
  exists q, star loose_step tge (State f' s k' e le m) t q /\ related s' q.
Proof.
  intros * H FR RT J HG0 FO. destruct (jump_out _ _ _ _ FO s f' e le m J HG0) as (G1 & k1 & ST1 & HG & B).
  inversion H as [? ? s1 ? ? ? ? ? ? R FS | | ]; subst; clear H.
  assert (s1 = s) by (destruct J as [-> | ->]; inv R; auto). subst s1. clear R.
  inversion FS as [ | ? ? ? NC ST]; subst; clear FS; [destruct J; discriminate | ].
  assert (IN: forall G l3 k3 k3', holds G le -> follow G (flats l3) k3 k3' -> related (State f Sskip (app_cont l3 k3) e le m) (State f' Sskip k3' e le m)).
  { intros. eapply rel_at with (l1 := nil) (l2 := flats l3) (F := nil); eauto using holds_none. constructor. }
  assert (GO: forall s2, step2 tge (State f' s k1 e le m) t s2 -> related s' s2 -> exists q, star loose_step tge (State f' s k' e le m) t q /\ related s' q).
  { intros s2 X Y. exists s2. split; auto. eapply star_trans; [exact ST1 | apply star_one, step2_loose; exact X | reflexivity]. }
  unfold step2 in ST. inv ST; try (destruct J; discriminate);
  try (match goal with X: _ \/ _ |- _ => destruct X; subst; try (destruct J; discriminate) end);
  match goal with
  | X: Kseq _ _ = app_cont _ _ |- _ => symmetry in X; destruct (app_seq _ _ _ _ _ _ B X) as (l' & -> & ->);
      eexists; split; [apply star_refl | eapply rel_jump; [auto | auto | exact J | exact HG0 | exact FO]]
  | X: ?kk = app_cont _ _ |- _ => symmetry in X; apply app_other in X; [ | intros; discriminate]; destruct X as [-> ->];
      inv B; [match goal with Y: called _ _ |- _ => inversion Y end | ]
  end.
  + eapply GO; [apply step_skip_or_continue_loop1; auto | ].
    match goal with X: follow ?g (flats ?l0) ?k0 ?k0', Y: covers _ _ (flat ?x nil) ?y |- related (State _ ?x (Kloop2 ?a ?x _) _ _ _) _ =>
      apply (rel_at f f' x nil (Kloop2 a x (app_cont l0 k0)) G1 G1 (flat x nil) nil); auto; [rewrite app_nil_r; reflexivity | ];
      apply follow_base; eapply base_loop2; eauto end.
  + eapply GO; [apply step_break_loop1 | eapply IN; [ | eassumption]; eapply part_holds; eauto].
  + eapply GO; [apply step_break_loop2 | eapply IN; [ | eassumption]; eapply part_holds; eauto].
  + eapply GO; [apply step_skip_break_switch; auto | eapply IN; [ | eassumption]; eapply part_holds; eauto].
  + eapply GO; [apply step_continue_switch | eapply rel_jump; [auto | auto | right; reflexivity | | eassumption]; eapply part_holds; eauto].
Qed.

Lemma then_go: forall f s x k e le m t le2 m2, loose_step tge (State f s (Kseq x k) e le m) t (State f Sskip (Kseq x k) e le2 m2) ->
  star loose_step tge (State f (Ssequence s x) k e le m) t (State f x k e le2 m2).
Proof.
  intros * H. eapply star_left with (t1 := E0) (t2 := t); [apply step2_loose; constructor | | reflexivity].
  eapply star_left with (t1 := t) (t2 := E0); [exact H | | rewrite E0_right; reflexivity].
  apply star_one, step2_loose. constructor.
Qed.

Lemma at_step: forall f f' s l k G F l1 l2 s0 k' e le m t s', loose_step ge (State f s (app_cont l k) e le m) t s' ->
  free_of e -> fn_return f' = fn_return f -> holds G le -> holds F le -> flat s (flats l) = l1 ++ l2 -> covers G F l1 s0 -> follow G l2 k k' ->
  exists q, star loose_step tge (State f' s0 k' e le m) t q /\ related s' q.
Proof.
  intros * H FR RT HG HO FL CO FO. destruct (follow_based _ _ _ _ FO) as (Gb & kb & B).
  inversion H as [? ? s1 ? ? ? ? ? ? R FS | | ]; subst.
  (* settling at a statement that is not a sequence *)
  assert (AT: forall rest, l1 ++ l2 = s :: rest -> exists G' F' l1' x l2' k1,
     star loose_step tge (State f' s0 k' e le m) E0 (State f' x k1 e le m)
     /\ holds G' le /\ holds F' le /\ starts G' F' s l1' x /\ rest = l1' ++ l2' /\ follow G' l2' k k1) by (intros; eapply settle; eauto).
  assert (GOING: forall s3 l3 k3 k3' G3 F3 l4 l5 x le3 m3, holds G3 le3 -> holds F3 le3 -> flat s3 (flats l3) = l4 ++ l5 -> covers G3 F3 l4 x -> follow G3 l5 k3 k3' ->
     related (State f s3 (app_cont l3 k3) e le3 m3) (State f' x k3' e le3 m3)) by (intros; eapply (rel_at f f' s3 l3 k3 G3 F3 l4 l5); eauto).
  inversion FS as [? ? ? ? ? ? ? ? tyargs tyres cconv more vf vl fd CF EF EA FF TF MO | ? ? ? NC ST]; subst.
- (* a call *)
  apply reads_in_shape in R. destruct R as (a0 & al0 & -> & R1 & R2). simpl in FL.
  destruct (AT _ (eq_sym FL)) as (G' & F' & l1' & x & l2' & k1 & S1 & HG' & HF & SS & E & FO1).
  assert (CS: forall kk, exists q, star loose_step tge (State f' (Ssequence (Scall optid a0 al0) kk) k1 e le m) E0
      (Callstate (fdef fd) (received fd tyargs vl) (Kcall optid f' e le (Kseq kk k1)) m)
      /\ q = tt).
  { intros kk. exists tt. split; auto. eapply star_left; [apply step2_loose; constructor | apply star_one; eapply call_same; eauto | reflexivity]. }
  inv SS; try discriminate.
  + (* without a rule *)
    match goal with X: covers _ _ _ ?y |- _ => rename X into CV; destruct (CS y) as (_ & S2 & _) end.
    eexists. split; [eapply star_trans; [exact S1 | exact S2 | reflexivity] | ].
    apply rel_call; [eapply find_same; eauto | ]. apply called_new; auto.
    intros v m1. exists G', (forget optid F'). do 4 eexists. split; [apply star_one, step2_loose; constructor | ].
    split; [apply holds_spared; eassumption | ]. split; [apply holds_forget; exact HF | ]. split; [exact E | ]. split; [exact CV | exact FO1].
  + match type of S1 with star _ _ _ _ (State _ (Ssequence _ ?z) _ _ _ _) => destruct (CS z) as (_ & S2 & _) end.
    eexists. split; [eapply star_trans; [exact S1 | exact S2 | reflexivity] | ].
    apply rel_call; [eapply find_same; eauto | ]. apply called_new; auto.
    intros v m1.
    match goal with X: _ = Some ?r, L: length ?l0 = length (passed ?r) |- _ => rename X into RR; rename L into LL end.
    match goal with X: covers _ (learn _ true _) _ ?yes, Y: covers _ (learn _ false _) _ ?no |- _ =>
      destruct (choose _ _ _ yes no F' optid v f' k1 e le m1 RR LL FR) as (b & HB & S3);
        [ | exact HF | ] end.
    { intros ax Iax. match goal with P: forall a, In a _ -> stays _ _ _ _ |- _ => specialize (P _ Iax) end.
      pose proof (reads_type _ _ _ _ _ _ R1) as T. rewrite T in CF. simpl in CF. inv CF. eapply stays_passes; eauto. }
    exists G', (learn optid b (forget optid F')), l1', l2', (if b then yes else no), k1.
    split; [eapply star_left; [apply step2_loose; constructor | exact S3 | reflexivity] | ].
    split; [apply holds_spared; assumption | ]. split; [exact HB | ]. split; [exact E | ]. split; [destruct b; assumption | exact FO1].
- assert (GO: forall q0 q, star loose_step tge (State f' s0 k' e le m) E0 q0 -> star loose_step tge q0 t q -> related s' q ->
    exists q, star loose_step tge (State f' s0 k' e le m) t q /\ related s' q).
  { intros q0 q X Y Z. exists q. split; auto. eapply star_trans; eauto. }
  assert (FIN: flat s (flats l) = nil -> exists G1 k1, star loose_step tge (State f' s0 k' e le m) E0 (State f' Sskip k1 e le m) /\ holds G1 le /\ base G1 k k1).
  { intros N. rewrite FL in N. eapply finish; eauto. }
  unfold step2 in ST. inv ST; try discriminate NC;
  try (match goal with X: _ \/ _ |- _ => destruct X; subst end).
  all: try (apply reads_in_shape in R; cbn beta iota in R; subst s;
    match type of H with loose_step _ (State _ ?x _ _ _ _) _ _ => match x with Sbreak => idtac | Scontinue => idtac end end;
    destruct (AT _ (eq_sym FL)) as (G' & F' & l1' & x & l2' & k1 & S1 & HG' & HF & SS & E & FO1); inv SS; try discriminate;
    match type of S1 with star _ _ _ _ (State _ ?y _ _ _ _) =>
      destruct (jump_step f f' y l k k1 G' l2' e le m _ _ H FR RT) as (q & Q1 & Q2); [unfold jumps; auto | exact HG' | exact FO1 | eapply GO; eauto] end; fail).
  all: try (match type of FS with full_step _ (State _ (Slabel _ _) _ _ _ _) _ _ => idtac | full_step _ (State _ (Sgoto _) _ _ _ _) _ _ => idtac end;
    apply reads_in_shape in R; cbn beta iota in R; subst s; destruct (AT _ (eq_sym FL)) as (G' & F' & l1' & x & l2' & k1 & S1 & HG' & HF & SS & E & FO1); inv SS; discriminate).
  + (* assignment *)
    apply reads_in_shape in R. destruct R as (a3 & a4 & -> & R1 & R2).
    destruct (AT _ (eq_sym FL)) as (G' & F' & l1' & x & l2' & k1 & S1 & HG' & HF & SS & E & FO1). inv SS.
    eapply GO; [exact S1 | apply then_go | ].
    * eapply loose_state; [apply in_assign; apply reads_to; eassumption | apply full_other; [reflexivity | ]].
      unfold step2. eapply step_assign; [apply same_eval; eassumption | apply same_eval; eassumption | eassumption | apply same_assign; eassumption].
    * match goal with X: covers ?g ?ff l1' _ |- _ => apply GOING with (G3 := g) (F3 := ff) (l4 := l1') (l5 := l2') end; auto.
  + (* a variable *)
    apply reads_in_shape in R. destruct R as (a3 & -> & R1).
    destruct (AT _ (eq_sym FL)) as (G' & F' & l1' & x & l2' & k1 & S1 & HG' & HF & SS & E & FO1). inv SS.
    eapply GO; [exact S1 | apply then_go | ].
    * eapply loose_state; [apply in_set; apply reads_to; eassumption | apply full_other; [reflexivity | ]].
      unfold step2. eapply step_set. apply same_eval; eassumption.
    * match goal with X: covers ?g ?ff l1' _ |- _ => apply GOING with (G3 := g) (F3 := ff) (l4 := l1') (l5 := l2') end; auto; [match goal with X: spares (Some ?z) _ = true |- _ => apply (holds_spared _ _ (Some z)); assumption end | ].
      eapply holds_after; eauto. eapply reads_eval; eauto.
  + (* a builtin *)
    apply reads_in_shape in R. destruct R as (al3 & -> & R1).
    destruct (AT _ (eq_sym FL)) as (G' & F' & l1' & x & l2' & k1 & S1 & HG' & HF & SS & E & FO1). inv SS.
    eapply GO; [exact S1 | apply then_go | ].
    * eapply loose_state; [apply in_builtin; apply reads_list_to; eassumption | apply full_other; [reflexivity | ]].
      unfold step2. eapply step_builtin; [apply same_evals; eassumption | ].
      eapply external_call_symbols_preserved; [exact (Genv.senv_transf progmatch) | eassumption].
    * match goal with X: covers ?g ?ff l1' _ |- _ => apply GOING with (G3 := g) (F3 := ff) (l4 := l1') (l5 := l2') end; auto; [apply holds_spared; assumption | apply holds_forget; auto].
  + (* a sequence *)
    apply reads_in_shape in R. cbn beta iota in R. subst s. eapply GO; [apply star_refl | apply star_refl | ].
    apply (GOING s2 (s3 :: l) k k' G F l1 l2 s0 le m); auto.
  + apply reads_in_shape in R. cbn beta iota in R. subst s.
    match goal with X: Kseq _ _ = app_cont _ _ |- _ => symmetry in X; destruct (app_seq _ _ _ _ _ _ B X) as (l' & -> & ->) end.
    eapply GO; [apply star_refl | apply star_refl | ]. apply GOING with (G3 := G) (F3 := F) (l4 := l1) (l5 := l2); auto.
  + (* a condition *)
    apply reads_in_shape in R. destruct R as (a3 & -> & R1).
    destruct (AT _ (eq_sym FL)) as (G' & F' & l1' & x & l2' & k1 & S1 & HG' & HF & SS & E & FO1).
    pose proof (reads_type _ _ _ _ _ _ R1) as T. inv SS; try discriminate.
    * match goal with X: truth F' a3 = Some ?b1, I: scalar (typeof a3) = true |- _ =>
        assert (b = b1); [ | subst b];
        [eapply (bool_says _ (typeof a)); [rewrite T; exact I | eapply truth_right; [exact HF | exact X | eapply reads_eval; eauto] | eassumption] | ] end.
      eapply GO; [exact S1 | apply star_refl | ]. eapply GOING; [exact HG' | exact HF | | eassumption | exact FO1]. rewrite E. apply flat_app.
    * eapply GO; [exact S1 | apply star_one | ].
      -- eapply loose_state; [apply in_if; apply reads_to; eassumption | apply full_other; [reflexivity | ]].
         unfold step2. eapply step_ifthenelse; [apply same_eval; eassumption | eassumption].
      -- assert (KN: holds (knowing F' a3 b) le) by (eapply knowing_right; eauto; [eapply reads_eval; eauto | rewrite <- T; eassumption]).
         destruct b; (eapply GOING; [exact HG' | exact KN | rewrite E; apply flat_app | assumption | exact FO1]).
  + (* a loop *)
    apply reads_in_shape in R. cbn beta iota in R. subst s.
    destruct (AT _ (eq_sym FL)) as (G' & F' & l1' & x & l2' & k1 & S1 & HG' & HF & SS & E & FO1). inv SS; try discriminate. simpl in E.
    eapply GO; [exact S1 | apply star_one, step2_loose; constructor | ].
    match goal with P: part_of ?g (F' ++ _) = true |- _ => pose proof (holds_frame _ _ _ _ P HF HG') as HL;
      apply (GOING s2 nil _ _ g g (flat s2 nil) nil); auto; [rewrite app_nil_r; reflexivity | ] end.
    apply follow_base. eapply base_loop1; eauto. rewrite E. exact FO1.
  + apply reads_in_shape in R. cbn beta iota in R. subst s.
    match goal with X: _ = app_cont _ _ |- _ => symmetry in X; apply app_other in X; [ | intros; discriminate]; destruct X as [-> ->] end.
    destruct (FIN eq_refl) as (G1 & k1 & S1 & HG1 & B1). inv B1; [match goal with Y: called _ _ |- _ => inversion Y end | ].
    eapply GO; [exact S1 | apply star_one, step2_loose; apply step_skip_or_continue_loop1; auto | ].
    match goal with |- related (State _ ?z ?kk _ _ _) _ => apply (GOING z nil kk _ G1 G1 (flat z nil) nil) end; auto; [rewrite app_nil_r; reflexivity | ].
    apply follow_base. eapply base_loop2; eauto.
  + apply reads_in_shape in R. cbn beta iota in R. subst s.
    match goal with X: _ = app_cont _ _ |- _ => symmetry in X; apply app_other in X; [ | intros; discriminate]; destruct X as [-> ->] end.
    destruct (FIN eq_refl) as (G1 & k1 & S1 & HG1 & B1). inv B1; [match goal with Y: called _ _ |- _ => inversion Y end | ].
    eapply GO; [exact S1 | apply star_one, step2_loose; apply step_skip_loop2 | ].
    match goal with P: part_of ?g G1 = true |- _ => apply GOING with (G3 := g) (F3 := G1) (l4 := Sloop s2 s3 :: nil) (l5 := flats l) end;
      [eapply part_holds; eauto | exact HG1 | reflexivity | | assumption].
    apply G_one. eapply G_loop; eauto. apply part_of_in. auto using in_or_app.
  + apply reads_in_shape in R. cbn beta iota in R. subst s. rewrite call_app in GO |- *.
    destruct (AT _ (eq_sym FL)) as (G' & F' & l1' & x & l2' & k1 & S1 & HG' & HF & SS & E & FO1). inv SS; try discriminate.
    eapply GO; [exact S1 | apply star_one, step2_loose; apply step_return_0; eassumption | ].
    apply rel_return. eapply follow_calls; eauto.
  + apply reads_in_shape in R. cbn beta iota in R. destruct R as (a3 & -> & R1). rewrite call_app in GO |- *.
    destruct (AT _ (eq_sym FL)) as (G' & F' & l1' & x & l2' & k1 & S1 & HG' & HF & SS & E & FO1). inv SS; try discriminate.
    eapply GO; [exact S1 | apply star_one | apply rel_return; eapply follow_calls; eauto].
    eapply loose_state; [apply in_return; apply reads_to; eassumption | apply full_other; [reflexivity | ]].
    unfold step2. eapply step_return_1; [apply same_eval; eassumption | rewrite RT; eassumption | eassumption].
  + apply reads_in_shape in R. cbn beta iota in R. subst s.
    destruct l as [ | sx l]; [ | contradiction]. destruct (FIN eq_refl) as (G1 & k1 & S1 & HG1 & B1). simpl in *.
    assert (C: called k k1) by (inv B1; try contradiction; auto).
    eapply GO; [exact S1 | apply star_one, step2_loose; apply step_skip_call; [destruct C; try contradiction; exact Logic.I | eassumption] | ].
    apply rel_return. exact C.
  + (* a switch *)
    apply reads_in_shape in R. cbn beta iota in R. destruct R as (a3 & -> & R1).
    destruct (AT _ (eq_sym FL)) as (G' & F' & l1' & x & l2' & k1 & S1 & HG' & HF & SS & E & FO1). inv SS; try discriminate. simpl in E.
    eapply GO; [exact S1 | apply star_one | ].
    * eapply loose_state; [apply in_switch; apply reads_to; eassumption | apply full_other; [reflexivity | ]].
      unfold step2. eapply step_switch; [apply same_eval; eassumption | eassumption].
    * match goal with X: cover_cases _ _ _ |- _ => apply (cases_select _ n), cases_seq in X; rename X into CV end.
      match goal with P: part_of ?g (F' ++ _) = true |- _ => pose proof (holds_frame _ _ _ _ P HF HG') as HL end.
      match type of CV with covers ?g _ (flat ?z nil) _ => eapply (GOING z nil _ _ g g (flat z nil) nil) end; [exact HL | exact HL | rewrite app_nil_r; reflexivity | exact CV | ].
      apply follow_base. eapply base_switch; eauto. rewrite E. exact FO1.
  + apply reads_in_shape in R. cbn beta iota in R. subst s.
    match goal with X: _ = app_cont _ _ |- _ => symmetry in X; apply app_other in X; [ | intros; discriminate]; destruct X as [-> ->] end.
    destruct (FIN eq_refl) as (G1 & k1 & S1 & HG1 & B1). inv B1; [match goal with Y: called _ _ |- _ => inversion Y end | ].
    eapply GO; [exact S1 | apply star_one, step2_loose; apply step_skip_break_switch; auto | ].
    match goal with P: part_of ?g G1 = true |- _ => apply GOING with (G3 := g) (F3 := nil) (l4 := nil) (l5 := flats l) end;
      [eapply part_holds; eauto | apply holds_none | reflexivity | constructor | assumption].
Qed.

Lemma step_related: forall s t s', loose_step ge s t s' -> forall q, related s q ->
  exists q', star loose_step tge q t q' /\ related s' q'.
Proof.
  intros * H q R. inv R.
- match goal with C: covers ?g ?ff ?u _, X: follow ?g ?v _ _ |- _ => eapply at_step with (G := g) (F := ff) (l1 := u) (l2 := v); eauto end.
- match goal with X: follow ?g _ _ _ |- _ => eapply jump_step with (G := g); eauto end.
- eapply same_step; eauto.
- inversion H as [ | ? ? ? ? ? ? ST | ]; subst. unfold step2 in ST. inv ST.
  + destruct (same_function f) as (RT & _).
    match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => rename X into EN end.
    eexists. split; [apply star_one, step2_loose; apply step_internal_function; apply entry_same; exact EN | ].
    destruct (body_covers f) as [E | C].
    * rewrite E. apply rel_same; auto. constructor; auto.
    * apply (rel_at f (new f) (fn_body f) nil k nil nil (flat (fn_body f) nil) nil); auto using holds_none.
      -- eapply entry_free; eauto.
      -- rewrite app_nil_r. reflexivity.
      -- constructor. constructor. auto.
  + eexists. split; [apply star_one, step2_loose; apply step_external_function; eapply external_call_symbols_preserved; [exact (Genv.senv_transf progmatch) | eassumption] | ].
    constructor. auto.
- inversion H as [ | | ? ? ? ? ? ST]; subst. unfold step2 in ST. inv ST.
  match goal with X: called _ _ |- _ => inv X end.
  + eexists. split; [apply star_one, step2_loose; constructor | ]. apply rel_same; auto.
  + match goal with X: forall v m, exists _, _ |- _ => destruct (X v m) as (G & F & l1 & l2 & s1 & k1 & S1 & HG & HF & E & CV & FO) end.
    eexists. split; [eapply star_left; [apply step2_loose; constructor | exact S1 | reflexivity] | ].
    eapply rel_at with (G := G) (F := F) (l1 := l1) (l2 := l2); eauto.
Qed.

Lemma star_related: forall s t s', star loose_step ge s t s' -> forall q, related s q ->
  exists q', star loose_step tge q t q' /\ related s' q'.
Proof.
  induction 1; intros q R; [exists q; split; [constructor | auto] | ].
  destruct (step_related _ _ _ H _ R) as (q1 & S1 & R1). destruct (IHstar _ R1) as (q2 & S2 & R2).
  exists q2. split; auto. eapply star_trans; eauto.
Qed.

(** *** The same state

  The memory and the variables are the same, and so is the next thing to do. Only a condition may be left out, if it is known: what is known of [F] holds. *)

Definition begins (le: temp_env) (s s': statement) : Prop :=
  match s with
  | Sassign _ _ | Sset _ _ | Scall _ _ _ | Sbuiltin _ _ _ _ | Sreturn _ | Sbreak | Scontinue => s' = s
  | Sifthenelse a _ _ => (exists s1 s2, s' = Sifthenelse a s1 s2) \/ exists F b, holds F le /\ truth F a = Some b
  | Sswitch a _ => exists sl, s' = Sswitch a sl
  | _ => True
  end.

Inductive like : state -> state -> Prop :=
  | like_state: forall f f' s s' k k' e le m, begins le s s' -> like (State f s k e le m) (State f' s' k' e le m)
  | like_call: forall fd args k k' m, like (Callstate fd args k m) (Callstate (fdef fd) args k' m)
  | like_return: forall v k k' m, called k k' -> like (Returnstate v k m) (Returnstate v k' m).

Lemma related_like: forall s q, related s q -> exists q', star loose_step tge q E0 q' /\ like s q'.
Proof.
  intros * R. destruct R.
- assert (ANY: begins le s s' -> exists q', star loose_step tge (State f' s' k' e le m) E0 q' /\ like (State f s (app_cont l k) e le m) q').
  { intros X. eexists. split; [apply star_refl | constructor; exact X]. }
  assert (AT: flat s (flats l) = s :: flats l -> exists G' F' l1' x l2' k1,
     star loose_step tge (State f' s' k' e le m) E0 (State f' x k1 e le m)
     /\ holds G' le /\ holds F' le /\ starts G' F' s l1' x /\ flats l = l1' ++ l2' /\ follow G' l2' k k1)
    by (intros X; rewrite X in H3; eapply settle with (G := G) (F := F); eauto).
  destruct s; try (apply ANY; exact Logic.I);
  destruct (AT eq_refl) as (G' & F' & l1' & x & l2' & k1 & S1 & HG & HF & SS & _ & _); clear ANY AT; inv SS; try discriminate;
  try (eexists; split; [exact S1 | constructor; simpl; eauto 8]; fail);
  (eexists; split; [eapply star_trans; [exact S1 | apply star_one, step2_loose; constructor | reflexivity] | constructor; reflexivity]).
- eexists. split; [apply star_refl | ]. constructor. destruct H1 as [-> | ->]; reflexivity.
- eexists. split; [apply star_refl | ]. constructor. destruct s; simpl; eauto.
- eexists. split; [apply star_refl | ]. constructor.
- eexists. split; [apply star_refl | ]. constructor. auto.
Qed.

(** Each run of the program is one of the new one. *)

Theorem tried_covers: forall s0 t s, initial_state p s0 -> star loose_step ge s0 t s ->
  exists q0, initial_state (tried all_rules p) q0 /\ exists q, star loose_step tge q0 t q /\ like s q.
Proof.
  intros * I R. inv I. exists (Callstate (fdef f) nil Kstop m0). split.
- apply initial_state_intro with (b := b).
  + exact (Genv.init_mem_transf progmatch H).
  + change (Genv.find_symbol tge (prog_main p) = Some b). rewrite same_symbols. exact H0.
  + exact (Genv.find_funct_ptr_transf progmatch _ H1).
  + rewrite same_type. exact H2.
- destruct (star_related _ _ _ R (Callstate (fdef f) nil Kstop m0)) as (q & S1 & R1).
  + destruct (Genv.find_funct_ptr_inversion _ _ H1) as (x & J). constructor; [exact (defined_fine _ _ J) | constructor].
  + destruct (related_like _ _ R1) as (q' & S2 & L). exists q'. split; auto. eapply star_trans; [exact S1 | exact S2 | rewrite E0_right; reflexivity].
Qed.

End TRIED.
