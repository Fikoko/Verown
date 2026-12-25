(** * Programs with [setjmp]

  [setjmp] returns once when it is called, and again for each [longjmp] to its buffer, which can come from any function that is
  called afterwards. The checker knows nothing of this. [once p] is a program in which each function returns once, and that does
  what [p] does. A [longjmp] becomes several returns, and then a loop:

<<
    if (setjmp(env) == 0) {             t = setjmp(env);
      work();                           for (;;) {
    }                       becomes       if (t == 0) { work(); if (?) goto again; }
    end();                                end(); return;
                                        again: t = a number that is not 0;
                                        }
>>

  After each call that may jump there is a way out, written here [if (?)]: the program chooses whether to take it. In the function
  that called [setjmp] it leads back to the start of the loop, which has the rest of the function in it. In a function in between
  it leads to a [return]: the local variables end there, as they do in a jump, and the caller has a way out as well. The checker
  follows both choices, so it accepts [p] only if both are right.

  [longjmp] does nothing in [once p]. A variable that was set between [setjmp] and [longjmp] has no value after the jump, as in C
  for a variable that is not [volatile]. Those that were not set keep theirs.

  This works for a [setjmp] that is not in a loop or a [switch], if all those of a function have the same buffer, and the function
  has no [goto] that [once] would have to follow. [not_once] lists the functions for which it does not.

  A jump can only come from [longjmp] here: other functions without a body, and what they call, do not jump over their caller.

  The theorem [once_covers] says that every run of [p], with its jumps, is a run of [once p], through the same memory. *)

From Stdlib Require Import String.
From compcert Require Import Coqlib Maps AST Integers Values Memory Globalenvs Events.
From compcert Require Import Smallstep Linking Ctypes Cop Clight Clightdefs.
From Verown Require Import Loose Bodies Plain Jumps.
Local Open Scope list_scope.

(** ** The functions of [<setjmp.h>] *)

Definition is_named (names: list string) (fd: fundef) : bool :=
  match fd with External (EF_external n _) _ _ _ => proj_sumbool (in_dec string_dec n names) | _ => false end.

Definition is_setjmp := is_named ("setjmp" :: "_setjmp" :: "sigsetjmp" :: "__sigsetjmp" :: nil)%string.
Definition is_longjmp := is_named ("longjmp" :: "_longjmp" :: "siglongjmp" :: nil)%string.

(** ** Replacing them *)

Definition int_type : type := Tint I32 Signed noattr.

(** Two variables that the program does not have. [stale] is never set: a variable that gets its value has no value. *)

Definition stale : ident := ident_of_string "changed after setjmp".
Definition kept : ident := ident_of_string "result of a call".

Definition fresh (x: ident) : bool := negb (Pos.eqb x stale) && negb (Pos.eqb x kept).

Definition ids := PTree.t unit.
Definition mem (x: ident) (t: ids) : bool := match t!x with Some _ => true | None => false end.
Definition ids_of (l: list ident) : ids := fold_left (fun t x => PTree.set x tt t) l (PTree.empty _).

(** What to know about the program. [jumping] are functions that can call [longjmp], also through others. [exposed] are bodies
  that can run while a caller waits after a [setjmp]: see [print]. *)

Record facts : Type := mk_facts {
  defs : defs_t;
  table : PTree.t (globdef fundef type);
  setjmps : ids;
  jumping : ids;
  inner : ids;
  prints : list (list positive)
}.

Section TARGETS.

Variable ds: defs_t.

(** The functions that a call may reach. *)

Definition of_type (ty: type) : list ident :=
  match classify_fun ty with
  | fun_case_f tys t cc => flat_map (fun d => match snd d with
      | Gfun fd => if type_eq (type_of_fundef fd) (Tfunction tys t cc) then fst d :: nil else nil
      | _ => nil end) ds
  | _ => nil
  end.

Definition targets (vs: list ident) (a: expr) : list ident :=
  match a with
  | Evar x (Tfunction _ _ _) => if in_dec ident_eq x vs then of_type (typeof a) else x :: nil
  | _ => of_type (typeof a)
  end.

End TARGETS.

(** The functions that a statement calls. *)

Fixpoint calls (s: statement) : list expr :=
  match s with
  | Scall _ a _ => a :: nil
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => calls s1 ++ calls s2
  | Sswitch _ sl => calls_in sl
  | Slabel _ s => calls s
  | _ => nil
  end
with calls_in (sl: labeled_statements) : list expr :=
  match sl with LSnil => nil | LScons _ s sl => calls s ++ calls_in sl end.

Section WITH_FACTS.

Variable w: facts.

Definition may_jump (vs: list ident) (a: expr) : bool := existsb (fun x => mem x (jumping w)) (targets (defs w) vs a).

Definition quiet (vs: list ident) (s: statement) : bool := negb (existsb (may_jump vs) (calls s)).

Definition quiet_function (f: function) : bool := quiet (var_names (fn_vars f)) (fn_body f).

Definition quiet_fundef (fd: fundef) : bool :=
  match fd with Internal f => quiet_function f | External _ _ _ _ => negb (is_longjmp fd) end.

(** A call of [setjmp]. *)

Definition is_site (vs: list ident) (a: expr) : bool :=
  match a with
  | Evar x (Tfunction _ _ _) =>
      negb (proj_sumbool (in_dec ident_eq x vs)) && match (table w)!x with Some (Gfun fd) => is_setjmp fd | _ => false end
  | _ => false
  end.

End WITH_FACTS.

(** The variables that a statement sets. *)

Definition opt_list (o: option ident) : list ident := match o with Some x => x :: nil | None => nil end.

Fixpoint sets (s: statement) : list ident :=
  match s with
  | Sset x _ => x :: nil
  | Scall o _ _ | Sbuiltin o _ _ _ => opt_list o
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => sets s1 ++ sets s2
  | Sswitch _ sl => sets_in sl
  | Slabel _ s => sets s
  | _ => nil
  end
with sets_in (sl: labeled_statements) : list ident :=
  match sl with LSnil => nil | LScons _ s sl => sets s ++ sets_in sl end.

Fixpoint sets_after (k: cont) : list ident :=
  match k with
  | Kseq s k => sets s ++ sets_after k
  | Kloop1 s1 s2 k | Kloop2 s1 s2 k => sets s1 ++ sets s2 ++ sets_after k
  | Kswitch k => sets_after k
  | _ => nil
  end.

(** Whether a statement stays in the loop around it. *)

Fixpoint stays (s: statement) : bool :=
  match s with
  | Sbreak | Scontinue | Sswitch _ _ | Slabel _ _ | Sgoto _ => false
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 => stays s1 && stays s2
  | _ => true
  end.

(** Where the code is: in a function or a loop that nothing jumps out of; in one that has not called [setjmp]; after a call of
  [setjmp] with the argument [b], if that is an array, where the code sets the variables [d]; [inside] a loop or [switch] that began after it. *)

Inductive place : Type :=
  | Quiet
  | Before
  | After (d: ids) (b: option ident) (inside: bool)
  | Calm (d: ids) (b: option ident).

Section FUNCTION.

Variable w: facts.
Variable f: function.
Variable ex: bool.
Variable free: bool.

Local Notation vs := (var_names (fn_vars f)).

(** Ends the function. The caller does not use the result. *)

Definition give_up : statement :=
  match fn_return f with
  | Tint _ _ _ | Tlong _ _ | Tfloat _ _ | Tpointer _ _ => Sreturn (Some (Econst_int Int.zero int_type))
  | _ => Sreturn None
  end.

Definition leave (c: place) : statement :=
  match c with
  | After _ _ inside =>
      let s := if inside then Sbreak else Scontinue in
      if ex then maybe give_up s else s
  | _ => give_up
  end.

Definition way_out (c: place) : statement := maybe (leave c) Sskip.

Definition can_set (c: place) (o: option ident) : bool :=
  match o with
  | None => true
  | Some x => match c with Quiet => true | Before => fresh x | After d _ _ | Calm d _ => mem x d end
  end.

Definition put_back (o: option ident) (a: expr) : statement :=
  match o with
  | Some x => Sset x (Etempvar kept (match classify_fun (typeof a) with fun_case_f _ t _ => t | _ => Tvoid end))
  | None => Sskip
  end.

Definition once_call (c: place) (o: option ident) (a: expr) (al: list expr) : option statement :=
  let same := Some (Scall o a al) in
  let to := targets (defs w) vs a in
  match c with
  | Quiet => if may_jump w vs a then None else same
  | _ =>
      if can_set c o && negb (existsb (fun x => mem x (setjmps w)) to) then
        if may_jump w vs a then
          match c with
          | Before =>
              if ex then if forallb (fun x => mem x (inner w)) to then Some (Ssequence (Scall o a al) (way_out c)) else None
              else same
          | After _ _ _ =>
              if forallb (fun x => mem x (inner w)) to then
                Some (Ssequence (Scall (option_map (fun _ => kept) o) a al) (Ssequence (way_out c) (put_back o a)))
              else None
          | _ => None
          end
        else same
      else None
  end.

(** The place in a loop, and whether there is a [way_out] after it. *)

Definition enter (c: place) (s: statement) : place * bool :=
  match c with
  | After d b _ => if quiet w vs s then (Calm d b, false) else (After d b true, true)
  | _ => (c, false)
  end.

Definition looped (c: place) (out: bool) (s: statement) : statement := if out then Ssequence s (way_out c) else s.

(** Statements that end with a call of [setjmp], and what follows after them. *)

Fixpoint ends (s: statement) : bool :=
  match s with
  | Scall _ a _ => is_site w vs a
  | Ssequence s1 s2 => ends s1 || (stays s1 && ends s2)
  | Sloop s1 Sbreak => ends s1
  | _ => false
  end.

Definition ends_at (c: place) (s: statement) : bool := match c with Quiet | Calm _ _ => false | _ => ends s end.

Fixpoint closed (k: cont) : bool := match k with Kseq s k => ends s || closed k | _ => false end.
Fixpoint loop_around (k: cont) : bool :=
  match k with Kseq s k => if ends s then false else loop_around k | Kloop1 _ _ _ => true | _ => false end.

Definition option_seq (a b: option statement) : option statement :=
  match a, b with Some a, Some b => Some (Ssequence a b) | _, _ => None end.

(** The code that runs in [k], after [s], until the end of the function. *)

Fixpoint tail (tr: place -> statement -> cont -> option statement) (d: ids) (b: option ident) (s: statement) (k: cont)
    : option statement :=
  match k with
  | Kstop | Kcall _ _ _ _ _ => Some (Ssequence s (Sreturn None))
  | Kseq s1 k =>
      if ends s1 then match tr (After d b false) s1 k with Some c => Some (Ssequence s c) | None => None end
      else if closed k && negb (stays s1) then None
      else match tr (After d b (loop_around k)) s1 k with Some c => tail tr d b (Ssequence s c) k | None => None end
  | Kloop1 _ Sbreak k => tail tr d b (Ssequence (Sloop s Sbreak) (way_out (After d b (loop_around k)))) k
  | _ => None
  end.

(** The second return of [o = setjmp(b)]: the variables of [d] may have no value, and the result is not 0. *)

Fixpoint type_in (l: list (ident * type)) (x: ident) : type :=
  match l with nil => int_type | (y, ty) :: l => if Pos.eqb x y then ty else type_in l x end.

Definition forget (d: list ident) : statement :=
  fold_right (fun x s => Ssequence (maybe (Sset x (Etempvar stale (type_in (fn_params f ++ fn_temps f) x))) Sskip) s) Sskip d.

Definition result (o: option ident) : statement :=
  match o with
  | Some x => Ssequence (Sset x (unknown int_type)) (Sifthenelse (Etempvar x int_type) Sskip (Sset x (Econst_int Int.one int_type)))
  | None => Sskip
  end.

Definition again (d: ids) (o: option ident) : statement :=
  Ssequence (forget (filter (fun x => match o with Some y => negb (Pos.eqb x y) | None => true end) (map fst (PTree.elements d))))
    (result o).

(** The argument of [setjmp], if it is an array: the same name is the same address later. *)

Definition buffer (a: expr) (al: list expr) : option ident :=
  match typeof a, al with
  | Tfunction (Tpointer _ _ :: _) _ _, Evar x (Tarray _ _ _) :: _ => Some x
  | _, _ => None
  end.

(** If the function has called [setjmp] before, then the new call has to be for the same buffer. *)

Definition can_replace (c: place) (b: option ident) : bool :=
  match c with
  | After _ b' _ => match b', b with Some x, Some y => Pos.eqb x y | _, _ => false end
  | _ => true
  end.

(** [n] is how many calls of [setjmp] can follow one after the other. *)

Fixpoint once_stmt (n: nat) : place -> statement -> cont -> option statement :=
  let site := fun (c: place) (o: option ident) (a: expr) (al: list expr) (k: cont) =>
    match n with
    | O => None
    | S n =>
        let d := ids_of (sets_after k) in
        let b := buffer a al in
        if can_replace c b && can_set c o && forallb (fun x => fresh (fst x)) (PTree.elements d) then
          match tail (once_stmt n) d b Sskip k with
          | Some s => Some (Ssequence (Scall o a al) (Sloop s (again d o)))
          | None => None
          end
        else None
    end in
  fix go (c: place) (s: statement) (k: cont) {struct s} : option statement :=
    match s with
    | Scall o a al => if ends_at c s then site c o a al k else once_call c o a al
    | Sset x _ => if can_set c (Some x) then Some s else None
    | Sbuiltin o _ _ _ => if can_set c o then Some s else None
    | Ssequence s1 s2 =>
        if ends_at c s1 then go c s1 (Kseq s2 k)
        else if ends_at c s2 && negb (stays s1) then None
        else option_seq (go c s1 (Kseq s2 k)) (go c s2 k)
    | Sifthenelse a s1 s2 =>
        match go c s1 k, go c s2 k with Some s1, Some s2 => Some (Sifthenelse a s1 s2) | _, _ => None end
    | Sloop s1 s2 =>
        if ends_at c s then go c s1 (Kloop1 s1 s2 k)
        else let (c', out) := enter c s in
          match go c' s1 (Kloop1 s1 s2 k), go c' s2 (Kloop2 s1 s2 k) with
          | Some s1, Some s2 => Some (looped c out (Sloop s1 s2)) | _, _ => None end
    | Sswitch a sl =>
        let (c', out) := enter c s in
        match go_cases c' sl (Kswitch k) with Some sl => Some (looped c out (Sswitch a sl)) | None => None end
    | Slabel l s =>
        if match c with Quiet => true | Before => free | _ => false end
        then match go c s k with Some s => Some (Slabel l s) | None => None end else None
    | Sgoto _ => if match c with Quiet => true | Before => free | _ => false end then Some s else None
    | _ => Some s
    end
  with go_cases (c: place) (sl: labeled_statements) (k: cont) {struct sl} : option labeled_statements :=
    match sl with
    | LSnil => Some LSnil
    | LScons n s sl =>
        if ends_at c s then None else
        match go c s (Kseq (seq_of_labeled_statement sl) k), go_cases c sl k with
        | Some s, Some sl => Some (LScons n s sl) | _, _ => None end
    end
  for go.

End FUNCTION.

(** Names and numbers in a function, to tell functions apart. That two functions may have the same is no problem. *)

Fixpoint words (a: expr) : list positive :=
  match a with
  | Evar x _ | Etempvar x _ => x :: nil
  | Econst_int n _ => Z.to_pos (Int.unsigned n) :: nil
  | Ederef a _ | Eaddrof a _ | Eunop _ a _ | Ecast a _ => words a
  | Efield a x _ => x :: words a
  | Ebinop _ a b _ => words a ++ words b
  | _ => nil
  end.

Fixpoint print (s: statement) : list positive :=
  match s with
  | Sassign a b => words a ++ words b
  | Sset x a => x :: words a
  | Scall o a al => opt_list o ++ words a ++ flat_map words al
  | Sbuiltin o _ _ al => opt_list o ++ flat_map words al
  | Ssequence s1 s2 | Sloop s1 s2 => print s1 ++ print s2
  | Sifthenelse a s1 s2 => words a ++ print s1 ++ print s2
  | Sreturn (Some a) => words a
  | Sswitch a sl => words a ++ print_cases sl
  | Slabel l s => l :: print s
  | Sgoto l => l :: nil
  | _ => nil
  end
with print_cases (sl: labeled_statements) : list positive :=
  match sl with LSnil => nil | LScons _ s sl => print s ++ print_cases sl end.

Definition print_function (f: function) : list positive :=
  map fst (fn_params f) ++ map fst (fn_vars f) ++ map fst (fn_temps f) ++ print (fn_body f).

Section PROGRAM.

Variable w: facts.

Definition exposed (f: function) : bool := existsb (fun l => proj_sumbool (list_eq_dec peq (print_function f) l)) (prints w).

Definition sites (f: function) : list expr := filter (is_site w (var_names (fn_vars f))) (calls (fn_body f)).

Definition once_body (f: function) : option statement :=
  let c := if quiet_function w f then Quiet else Before in
  let l := sites f in
  once_stmt w f (exposed f) (match l with nil => true | _ => false end) (S (length l)) c (fn_body f) Kstop.

Definition once_function (f: function) : function :=
  if quiet_function w f then f else
  {| fn_return := fn_return f; fn_callconv := fn_callconv f; fn_params := fn_params f; fn_vars := fn_vars f;
     fn_temps := (stale, int_type) :: (kept, int_type) :: fn_temps f;
     fn_body := match once_body f with Some s => s | None => fn_body f end |}.

(** [longjmp] itself becomes a function that does nothing: the way out comes after each of its calls. *)

Fixpoint numbered (n: positive) (tys: list type) : list (ident * type) :=
  match tys with nil => nil | ty :: tys => (n, ty) :: numbered (Pos.succ n) tys end.

Definition nothing (tys: list type) (ty: type) (cc: calling_convention) : function :=
  {| fn_return := ty; fn_callconv := cc; fn_params := numbered 1 tys; fn_vars := nil; fn_temps := nil; fn_body := Sskip |}.

Definition once_fundef (fd: fundef) : fundef :=
  match fd with
  | Internal f => Internal (once_function f)
  | External _ tys ty cc => if is_longjmp fd then Internal (nothing tys ty cc) else fd
  end.

Definition body_ok (f: function) : bool :=
  match once_body f with Some _ => true | None => false end
  && forallb (fun x => fresh (fst x)) (fn_params f ++ fn_temps f).

(** The sets of functions are large enough. *)

Definition fact_ok (d: ident * globdef fundef type) : bool :=
  match snd d with
  | Gfun fd =>
      (mem (fst d) (jumping w) || quiet_fundef w fd)
      && (negb (is_setjmp fd) || mem (fst d) (setjmps w))
      && match fd with
         | Internal f => body_ok f && (negb (mem (fst d) (inner w)) || exposed f)
         | External _ _ _ _ => true
         end
  | Gvar _ => true
  end.

End PROGRAM.

(** ** Finding the facts *)

Section FIND.

Variable ds: defs_t.
Variable t: PTree.t (globdef fundef type).

Definition functions : list (ident * function) :=
  flat_map (fun d => match snd d with Gfun (Internal f) => (fst d, f) :: nil | _ => nil end) ds.

Definition called (f: function) : list (list ident) := map (targets ds (var_names (fn_vars f))) (calls (fn_body f)).

Fixpoint grow (n: nat) (l: list (ident * list (list ident))) (t: ids) : ids :=
  match n with
  | O => t
  | S n =>
      let more := filter (fun x => negb (mem (fst x) t) && existsb (existsb (fun y => mem y t)) (snd x)) l in
      match more with nil => t | _ => grow n l (fold_left (fun t x => PTree.set (fst x) tt t) more t) end
  end.

(** The calls after a call of [setjmp]. *)

Fixpoint later (site: expr -> bool) (on: bool) (s: statement) : bool * list expr :=
  match s with
  | Scall _ a _ => (on || site a, if on then a :: nil else nil)
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 =>
      let (on1, l1) := later site on s1 in let (on2, l2) := later site on1 s2 in (on2, l1 ++ l2)
  | Sswitch _ sl => later_in site on sl
  | Slabel _ s => later site on s
  | _ => (on, nil)
  end
with later_in (site: expr -> bool) (on: bool) (sl: labeled_statements) : bool * list expr :=
  match sl with
  | LSnil => (on, nil)
  | LScons _ s sl => let (on1, l1) := later site on s in let (on2, l2) := later_in site on1 sl in (on2, l1 ++ l2)
  end.

(** All functions that these can call. *)

Fixpoint reach (n: nat) (l: list (ident * list (list ident))) (jump: ids) (new: list ident) (t: ids) : ids :=
  match n with
  | O => t
  | S n =>
      match filter (fun x => negb (mem x t)) new with
      | nil => t
      | new =>
          let t := fold_left (fun t x => PTree.set x tt t) new t in
          let next := flat_map (fun x => if in_dec ident_eq (fst x) new
            then flat_map (fun l => if existsb (fun y => mem y jump) l then l else nil) (snd x) else nil) l in
          reach n l jump next t
      end
  end.

Definition facts_of : facts :=
  let ids_with := fun (is: fundef -> bool) =>
    ids_of (flat_map (fun d => match snd d with Gfun fd => if is fd then fst d :: nil else nil | _ => nil end) ds) in
  let fs := functions in
  let cs := map (fun x => (fst x, called (snd x))) fs in
  let set := ids_with is_setjmp in
  let jump := grow (length ds) cs (ids_with is_longjmp) in
  let w0 := mk_facts ds t set jump (PTree.empty _) nil in
  let start := flat_map (fun x => let vs := var_names (fn_vars (snd x)) in
    flat_map (fun a => let l := targets ds vs a in if existsb (fun y => mem y jump) l then l else nil)
      (snd (later (is_site w0 vs) false (fn_body (snd x))))) fs in
  let inner := reach (length ds) cs jump start (PTree.empty _) in
  mk_facts ds t set jump inner
    (flat_map (fun x => if mem (fst x) inner then print_function (snd x) :: nil else nil) fs).

End FIND.

(** ** The program *)

Definition uses_setjmp (ds: defs_t) : bool := existsb (fun d => match snd d with Gfun fd => is_setjmp fd | _ => false end) ds.

Definition facts_in (ds: defs_t) : facts := facts_of ds (PTree_Properties.of_list ds).

Definition once_with (w: facts) (p: program) : program :=
  {| prog_defs := map (transform_program_globdef (once_fundef w)) (prog_defs p);
     prog_public := prog_public p; prog_main := prog_main p; prog_types := prog_types p;
     prog_comp_env := prog_comp_env p; prog_comp_env_eq := prog_comp_env_eq p |}.

Definition once (p: program) : program := if uses_setjmp (prog_defs p) then once_with (facts_in (prog_defs p)) p else p.

(** The functions for which this does not work. *)

Definition not_once (ds: defs_t) : list ident :=
  if uses_setjmp ds then let w := facts_in ds in map fst (filter (fun d => negb (fact_ok w d)) ds) else nil.

(** ** Runs with jumps

  [setjmp] leaves a mark: which buffer it was for, where its result goes, what comes after it, and the values of the
  variables. There is a list of marks for each function that is running, with the last one first. *)

Record mark : Type := mk_mark { m_buf : val; m_res : option ident; m_next : cont; m_temps : temp_env }.

Definition marks : Type := list (list mark).

Definition track (s s': state) (J: marks) : marks :=
  match s, s' with
  | State _ (Scall o _ _) k _ le _, Callstate fd vl _ _ =>
      if is_setjmp fd then match J with l :: J => (mk_mark (hd Vundef vl) o k le :: l) :: J | nil => J end else J
  | Callstate _ _ _ _, State _ _ _ _ _ _ => nil :: J
  | State _ _ _ _ _ _, Returnstate _ _ _ => tl J
  | _, _ => J
  end.

(** A jump goes to the last mark for its buffer, in a function that is still running. The functions in between end, and their
  local variables with them. *)

Inductive lands (ge: genv) (vb: val) : cont -> marks -> Memory.mem -> mark -> function -> env -> temp_env -> marks -> Memory.mem -> Prop :=
  | lands_here: forall o f e le k l1 mk l2 J m,
      (forall x, In x l1 -> m_buf x <> vb) -> m_buf mk = vb ->
      lands ge vb (Kcall o f e le k) ((l1 ++ mk :: l2) :: J) m mk f e le ((l1 ++ mk :: l2) :: J) m
  | lands_below: forall o f e le k l J m m1 mk f' e' le' J' m',
      (forall x, In x l -> m_buf x <> vb) ->
      Mem.free_list m (blocks_of_env ge e) = Some m1 ->
      lands ge vb (call_cont k) J m1 mk f' e' le' J' m' ->
      lands ge vb (Kcall o f e le k) (l :: J) m mk f' e' le' J' m'.

(** The variables after a jump, if they were [le0] when [setjmp] was called and [le] when [longjmp] was. C gives no value
  to those that have changed. This is about variables whose address is not taken. The others are in memory, and keep their value. *)

Definition after_jump (le0 le le': temp_env) : Prop :=
  forall x, (le0!x = le!x -> le'!x = le!x) /\ (le0!x <> le!x -> le'!x = Some Vundef).

Definition jump_result (n: int) : int := if Int.eq n Int.zero then Int.one else n.

Definition at_longjmp (s: state) : bool := match s with Callstate fd _ _ _ => is_longjmp fd | _ => false end.

Inductive jump_step (names: list external_function) (ge: genv) : state * marks -> trace -> state * marks -> Prop :=
  | jump_own: forall s t s' J, own_step names ge s t s' -> at_longjmp s = false ->
      jump_step names ge (s, J) t (s', track s s' J)
  | jump_back: forall fd vb n k J m mk f e le le' J' m', is_longjmp fd = true ->
      lands ge vb k J m mk f e le J' m' -> after_jump (m_temps mk) le le' ->
      jump_step names ge (Callstate fd (vb :: Vint n :: nil) k m, J) E0
        (State f Sskip (m_next mk) e (set_opttemp (m_res mk) (Vint (jump_result n)) le') m', J').

(** ** The proof *)

Lemma mem_ids: forall l x, mem x (ids_of l) = true <-> In x l.
Proof.
  intros l x. unfold ids_of.
  assert (G: forall l t, mem x (fold_left (fun t x => PTree.set x tt t) l t) = true <-> mem x t = true \/ In x l).
  { induction l0; simpl; intros t; [tauto | ]. rewrite IHl0. unfold mem. rewrite PTree.gsspec.
    destruct (peq x a); [split; auto | ]. split; intuition congruence. }
  rewrite G. unfold mem. rewrite PTree.gempty. split; [intros [X | X]; [discriminate | auto] | auto].
Qed.

Lemma mem_false: forall x l, existsb (fun y => mem y l) x = false -> forall y, In y x -> mem y l = false.
Proof.
  intros x l E y I. destruct (mem y l) eqn:M; auto. rewrite <- E. symmetry. apply existsb_exists. eauto.
Qed.

Definition no_site (w: facts) (vs: list ident) (s: statement) : Prop := forall a, In a (calls s) -> is_site w vs a = false.

Section BODY.

Variable w: facts.
Variable f: function.
Variable ex: bool.
Variable free: bool.
Local Notation vs := (var_names (fn_vars f)).
Local Notation T := (once_stmt w f ex free).
Local Notation ends := (ends w f).
Local Notation ends_at := (ends_at w f).
Local Notation enter := (enter w f).
Local Notation way_out := (way_out f ex).
Local Notation looped := (looped f ex).
Local Notation again := (again f).
Local Notation tail := (tail w f ex).

Definition code (c: place) (s: statement) (k: cont) (sc: statement) : Prop := exists n, T n c s k = Some sc.
Fixpoint once_cases (n: nat) (c: place) (sl: labeled_statements) (k: cont) : option labeled_statements :=
  match sl with
  | LSnil => Some LSnil
  | LScons m s sl =>
      if ends_at c s then None else
      match T n c s (Kseq (seq_of_labeled_statement sl) k), once_cases n c sl k with
      | Some s, Some sl => Some (LScons m s sl) | _, _ => None end
  end.

Definition cases (c: place) (sl: labeled_statements) (k: cont) (cl: labeled_statements) : Prop :=
  exists n, once_cases n c sl k = Some cl.

Definition site (c: place) (o: option ident) (a: expr) (al: list expr) (k: cont) (sc: statement) : Prop :=
  let d := ids_of (sets_after k) in let b := buffer a al in
  can_replace c b = true /\ can_set c o = true /\ (forall x, mem x d = true -> fresh x = true)
  /\ exists n s, tail (T n) d b Sskip k = Some s /\ sc = Ssequence (Scall o a al) (Sloop s (again d o)).

(** What [once_stmt] makes of each statement. *)

Lemma code_shape: forall c s k sc, code c s k sc ->
  match s with
  | Scall o a al => if ends_at c s then site c o a al k sc else once_call w f ex c o a al = Some sc
  | Sset x _ => sc = s /\ can_set c (Some x) = true
  | Sbuiltin o _ _ _ => sc = s /\ can_set c o = true
  | Ssequence s1 s2 =>
      if ends_at c s1 then code c s1 (Kseq s2 k) sc
      else exists c1 c2, sc = Ssequence c1 c2 /\ code c s1 (Kseq s2 k) c1 /\ code c s2 k c2
        /\ (ends_at c s2 = true -> stays s1 = true)
  | Sifthenelse a s1 s2 => exists c1 c2, sc = Sifthenelse a c1 c2 /\ code c s1 k c1 /\ code c s2 k c2
  | Sloop s1 s2 =>
      if ends_at c s then code c s1 (Kloop1 s1 s2 k) sc
      else exists c1 c2, sc = looped c (snd (enter c s)) (Sloop c1 c2)
        /\ code (fst (enter c s)) s1 (Kloop1 s1 s2 k) c1 /\ code (fst (enter c s)) s2 (Kloop2 s1 s2 k) c2
  | Sswitch a sl => exists cl, sc = looped c (snd (enter c s)) (Sswitch a cl) /\ cases (fst (enter c s)) sl (Kswitch k) cl
  | Slabel l s1 => exists c1, sc = Slabel l c1 /\ code c s1 k c1 /\ (c = Quiet \/ c = Before /\ free = true)
  | Sgoto _ => sc = s /\ (c = Quiet \/ c = Before /\ free = true)
  | _ => sc = s
  end.
Proof.
  intros c s k sc [n E]. destruct s; try (destruct n; simpl in E; inv E; reflexivity).
- (* a variable is set *) assert (X: (if can_set c (Some i) then Some (Sset i e) else None) = Some sc) by (rewrite <- E; destruct n; reflexivity).
  destruct (can_set c (Some i)); inv X; auto.
- (* a call *) destruct (ends_at c (Scall o e l)) eqn:Y.
  + unfold site. destruct n as [ | n].
    { assert (X: (if ends_at c (Scall o e l) then None else once_call w f ex c o e l) = Some sc) by (rewrite <- E; reflexivity).
      rewrite Y in X. discriminate. }
    assert (X: (if ends_at c (Scall o e l) then
        if can_replace c (buffer e l) && can_set c o && forallb (fun x => fresh (fst x)) (PTree.elements (ids_of (sets_after k))) then
          match tail (T n) (ids_of (sets_after k)) (buffer e l) Sskip k with
          | Some s => Some (Ssequence (Scall o e l) (Sloop s (again (ids_of (sets_after k)) o)))
          | None => None
          end
        else None else once_call w f ex c o e l) = Some sc) by (rewrite <- E; reflexivity).
    rewrite Y in X. destruct (can_replace _ _); [ | discriminate]. destruct (can_set _ _); [ | discriminate].
    simpl in X. destruct (forallb _ _) eqn:F; [ | discriminate].
    destruct (tail _ _ _ _ _) eqn:R; inv X. repeat split; eauto.
    intros x M. unfold mem in M. destruct ((ids_of (sets_after k))!x) as [u | ] eqn:G; [ | discriminate].
    apply PTree.elements_correct in G. rewrite forallb_forall in F. exact (F _ G).
  + rewrite <- E. assert (X: T n c (Scall o e l) k = (if ends_at c (Scall o e l) then T n c (Scall o e l) k else once_call w f ex c o e l)).
    { destruct n; cbn [once_stmt]; rewrite Y; reflexivity. }
    rewrite Y in X. auto.
- assert (X: (if can_set c o then Some (Sbuiltin o e l l0) else None) = Some sc) by (rewrite <- E; destruct n; reflexivity).
  destruct (can_set c o); inv X; auto.
- (* a sequence *) assert (X: (if ends_at c s1 then T n c s1 (Kseq s2 k)
      else if ends_at c s2 && negb (stays s1) then None else option_seq (T n c s1 (Kseq s2 k)) (T n c s2 k)) = Some sc)
    by (rewrite <- E; destruct n; reflexivity).
  destruct (ends_at c s1); [exists n; exact X | ]. destruct (ends_at c s2 && negb (stays s1)) eqn:Y; [discriminate | ].
  unfold option_seq in X. destruct (T n c s1 _) eqn:X1; [ | discriminate]. destruct (T n c s2 k) eqn:X2; inv X.
  do 2 eexists. split; [reflexivity | ]. split; [exists n; exact X1 | ]. split; [exists n; exact X2 | ].
  intros Z. rewrite Z in Y. destruct (stays s1); auto.
- assert (X: match T n c s1 k, T n c s2 k with Some s1, Some s2 => Some (Sifthenelse e s1 s2) | _, _ => None end = Some sc)
    by (rewrite <- E; destruct n; reflexivity).
  destruct (T n c s1 k) eqn:X1; [ | discriminate]. destruct (T n c s2 k) eqn:X2; inv X.
  do 2 eexists. split; [reflexivity | ]. split; exists n; assumption.
- (* a loop *) assert (X: (if ends_at c (Sloop s1 s2) then T n c s1 (Kloop1 s1 s2 k)
      else let (c', out) := enter c (Sloop s1 s2) in
        match T n c' s1 (Kloop1 s1 s2 k), T n c' s2 (Kloop2 s1 s2 k) with
        | Some s1, Some s2 => Some (looped c out (Sloop s1 s2)) | _, _ => None end) = Some sc) by (rewrite <- E; destruct n; reflexivity).
  destruct (ends_at c (Sloop s1 s2)); [exists n; exact X | ]. destruct (enter c (Sloop s1 s2)) as [c' out].
  destruct (T n c' s1 _) eqn:X1; [ | discriminate]. destruct (T n c' s2 _) eqn:X2; inv X.
  do 2 eexists. split; [reflexivity | ]. split; exists n; assumption.
- (* a switch *) assert (X: (let (c', out) := enter c (Sswitch e l) in
      match once_cases n c' l (Kswitch k) with Some sl => Some (looped c out (Sswitch e sl)) | None => None end) = Some sc).
  { rewrite <- E. destruct n; cbn [once_stmt]; destruct (enter c (Sswitch e l)) as [c' out]; clear;
      generalize (Kswitch k) as k0; intros k0;
      match goal with |- match ?x with _ => _ end = match ?y with _ => _ end => assert (G: x = y); [ | rewrite G; reflexivity] end;
      (induction l as [ | m s l IH]; [reflexivity | ]); cbn [once_cases]; rewrite IH; reflexivity. }
  destruct (enter c (Sswitch e l)) as [c' out]. destruct (once_cases n c' l (Kswitch k)) eqn:X1; inv X.
  eexists. split; [reflexivity | exists n; exact X1].
- assert (X: (if match c with Quiet => true | Before => free | _ => false end
      then match T n c s k with Some s => Some (Slabel l s) | None => None end else None) = Some sc) by (rewrite <- E; destruct n; reflexivity).
  destruct (match c with Quiet => true | Before => free | _ => false end) eqn:Y; [ | discriminate].
  destruct (T n c s k) eqn:X1; inv X. eexists. split; [reflexivity | ]. split; [exists n; exact X1 | ]. destruct c; auto; discriminate.
- assert (X: (if match c with Quiet => true | Before => free | _ => false end then Some (Sgoto l) else None) = Some sc)
    by (rewrite <- E; destruct n; reflexivity).
  destruct (match c with Quiet => true | Before => free | _ => false end) eqn:Y; inv X. split; auto. destruct c; auto; discriminate.
Qed.

Lemma call_shape: forall c o a al sc, once_call w f ex c o a al = Some sc ->
  can_set c o = true /\ (c <> Quiet -> forall x, In x (targets (defs w) vs a) -> mem x (setjmps w) = false)
  /\ ((may_jump w vs a = false /\ sc = Scall o a al)
      \/ (c = Before /\ ex = false /\ sc = Scall o a al)
      \/ ((forall x, In x (targets (defs w) vs a) -> mem x (inner w) = true)
          /\ ((c = Before /\ ex = true /\ sc = Ssequence (Scall o a al) (way_out c))
              \/ (exists d b i, c = After d b i) /\ sc = Ssequence (Scall (option_map (fun _ => kept) o) a al) (Ssequence (way_out c) (put_back o a))))).
Proof.
  intros c o a al sc E. unfold once_call in E. cbv zeta in E.
  assert (Q: c = Quiet \/ (can_set c o && negb (existsb (fun x => mem x (setjmps w)) (targets (defs w) vs a)) = true
    /\ (if may_jump w vs a then
          match c with
          | Before =>
              if ex then if forallb (fun x => mem x (inner w)) (targets (defs w) vs a) then Some (Ssequence (Scall o a al) (way_out c)) else None
              else Some (Scall o a al)
          | After _ _ _ =>
              if forallb (fun x => mem x (inner w)) (targets (defs w) vs a) then
                Some (Ssequence (Scall (option_map (fun _ => kept) o) a al) (Ssequence (way_out c) (put_back o a)))
              else None
          | _ => None
          end
        else Some (Scall o a al)) = Some sc)).
  { destruct c; auto; right; destruct (_ && _); auto; discriminate. }
  destruct Q as [-> | [Q X]].
- destruct (may_jump w vs a) eqn:J; inv E. split; [destruct o; reflexivity | ]. split; [congruence | auto].
- clear E. apply andb_true_iff in Q. destruct Q as [Q1 Q2]. split; auto. split.
  { intros _. apply mem_false. destruct (existsb _ _); [discriminate | reflexivity]. }
  destruct (may_jump w vs a); [ | inv X; auto]. right. destruct c; try discriminate.
  + destruct ex; [ | inv X; auto]. right. destruct (forallb _ _) eqn:F; inv X. rewrite forallb_forall in F. auto 6.
  + right. destruct (forallb _ _) eqn:F; inv X. rewrite forallb_forall in F. eauto 8.
Qed.

(** What a function does next, in both programs, if it is at the place [c]. After a call of [setjmp], the new program is in the loop
  [Sloop R S], and leaves the function from there: what comes after that loop, in [Kx], does not matter.

  [en] says that the code ends with another call of [setjmp], after which the new program does not return to [K]. *)

Section NEXT.

Variables (R S: statement) (Kx: cont).

Definition out_of (c: place) (out: bool) (K: cont) : cont := if out then Kseq (way_out c) K else K.

Definition loop_ok (c: place) (s1 s2: statement) (k: cont) (c1 c2: statement) (c': place) (out: bool) : Prop :=
  enter c (Sloop s1 s2) = (c', out) /\ code c' s1 (Kloop1 s1 s2 k) c1 /\ code c' s2 (Kloop2 s1 s2 k) c2.

Fixpoint strip (K: cont) : cont := match K with Kseq _ K => strip K | _ => K end.

Inductive at_place : place -> cont -> Prop :=
  | at_any: forall c K, (forall d b i, c <> After d b i) -> at_place c K
  | at_site: forall d b K, strip K = Kloop1 R S Kx -> at_place (After d b false) K
  | at_inside: forall d b i K K1, strip K = Kswitch (Kseq (way_out (After d b i)) K1)
        \/ (exists c1 c2, strip K = Kloop1 c1 c2 (Kseq (way_out (After d b i)) K1) \/ strip K = Kloop2 c1 c2 (Kseq (way_out (After d b i)) K1)) ->
      at_place (After d b i) K1 -> at_place (After d b true) K.

Inductive next : place -> bool -> cont -> cont -> Prop :=
  | next_call: forall c k K, c = Quiet \/ c = Before -> is_call_cont k -> is_call_cont K -> next c false k K
  | next_return: forall d b k, is_call_cont k -> next (After d b false) false k (Kseq (Sreturn None) (Kloop1 R S Kx))
  | next_seq: forall c en s k sc K, code c s k sc -> ends_at c s = false -> (en = true -> stays s = true) -> next c en k K ->
      next c en (Kseq s k) (Kseq sc K)
  | next_end: forall c s k sc K, code c s k sc -> ends_at c s = true -> at_place c K -> next c true (Kseq s k) (Kseq sc K)
  | next_loop1: forall c en s1 s2 k c1 c2 c' out K, loop_ok c s1 s2 k c1 c2 c' out -> next c en k K ->
      next c' false (Kloop1 s1 s2 k) (Kloop1 c1 c2 (out_of c out K))
  | next_loop2: forall c en s1 s2 k c1 c2 c' out K, loop_ok c s1 s2 k c1 c2 c' out -> next c en k K ->
      next c' false (Kloop2 s1 s2 k) (Kloop2 c1 c2 (out_of c out K))
  | next_switch: forall c s k c' out K, enter c s = (c', out) -> next c false k K ->
      next c' false (Kswitch k) (Kswitch (out_of c out K))
  | next_once: forall d b i en s1 k c1 K, next (After d b i) en k K ->
      next (After d b true) false (Kloop1 s1 Sbreak k) (Kloop1 c1 Sbreak (Kseq (way_out (After d b i)) K)).

(** The statement that runs, and what comes next. *)

Inductive runs : place -> statement -> cont -> statement -> cont -> Prop :=
  | runs_code: forall c en s k sc K, code c s k sc -> ends_at c s = false -> (en = true -> stays s = true) -> next c en k K ->
      runs c s k sc K
  | runs_end: forall c s k sc K, code c s k sc -> ends_at c s = true -> at_place c K -> runs c s k sc K
  | runs_loop: forall c en s1 s2 k c1 c2 c' out K, loop_ok c s1 s2 k c1 c2 c' out -> next c en k K ->
      runs c (Sloop s1 s2) k (Sloop c1 c2) (out_of c out K)
  | runs_once: forall d b i en s1 k c1 K, next (After d b i) en k K ->
      runs (After d b i) Sbreak (Kloop2 s1 Sbreak k) Sbreak (Kloop2 c1 Sbreak (Kseq (way_out (After d b i)) K)).

Lemma enter_out: forall c s c' out, enter c s = (c', out) ->
  (out = false /\ (forall d b i, c' <> After d b i)) \/ (out = true /\ exists d b i, c = After d b i /\ c' = After d b true).
Proof.
  intros c s c' out E. destruct c; simpl in E; try (inv E; left; split; [reflexivity | congruence]).
  destruct (quiet w vs s); inv E; [left; split; [reflexivity | congruence] | right; eauto 6].
Qed.

Lemma next_place: forall c en k K, next c en k K -> at_place c K.
Proof.
  assert (A: forall c K s, at_place c K -> at_place c (Kseq s K)).
  { intros * A. inv A; [apply at_any | apply at_site | eapply at_inside]; eauto. }
  induction 1; auto.
- apply at_any. destruct H as [-> | ->]; congruence.
- apply at_site. reflexivity.
- destruct (enter_out _ _ _ _ (proj1 H)) as [[-> N] | (-> & d & b & i & -> & ->)]; [apply at_any; auto | ].
  eapply at_inside; [right; do 2 eexists; left; reflexivity | assumption].
- destruct (enter_out _ _ _ _ (proj1 H)) as [[-> N] | (-> & d & b & i & -> & ->)]; [apply at_any; auto | ].
  eapply at_inside; [right; do 2 eexists; right; reflexivity | assumption].
- destruct (enter_out _ _ _ _ H) as [[-> N] | (-> & d & b & i & -> & ->)]; [apply at_any; auto | ].
  eapply at_inside; [left; reflexivity | assumption].
- eapply at_inside; [right; do 2 eexists; left; reflexivity | assumption].
Qed.

Lemma place_seq: forall c K s, at_place c K -> at_place c (Kseq s K).
Proof. intros * A. inv A; [apply at_any | apply at_site | eapply at_inside]; eauto. Qed.

Lemma run_code: forall c en s k sc K, code c s k sc -> (en = true -> stays s = true) -> next c en k K -> runs c s k sc K.
Proof.
  intros * C E N. destruct (ends_at c s) eqn:X; [apply runs_end; eauto using next_place | eapply runs_code; eauto].
Qed.

End NEXT.

Lemma strip_call: forall K, call_cont (strip K) = call_cont K.
Proof. induction K; simpl; auto. Qed.

Lemma place_call: forall R S Kx c K, at_place R S Kx c K -> forall d b i, c = After d b i -> call_cont K = call_cont Kx.
Proof.
  induction 1; intros d0 b0 i0 E; [exfalso; eapply H; exact E | | ].
- rewrite <- strip_call, H. reflexivity.
- rewrite <- (IHat_place _ _ _ eq_refl), <- strip_call.
  destruct H as [-> | (c1 & c2 & [-> | ->])]; reflexivity.
Qed.

(** The cases of a [switch]. *)

Lemma cases_seq: forall c sl k cl, cases c sl k cl ->
  code c (seq_of_labeled_statement sl) k (seq_of_labeled_statement cl) /\ ends_at c (seq_of_labeled_statement sl) = false.
Proof.
  intros c sl k cl [n E]. revert cl E. induction sl as [ | m s sl IH]; intros cl E; cbn [once_cases] in E.
- inv E. split; [exists O; reflexivity | destruct c; reflexivity].
- destruct (ends_at c s) eqn:X; [discriminate | ]. destruct (T n c s _) eqn:X1; [ | discriminate].
  destruct (once_cases n c sl k) eqn:X2; inv E. destruct (IH _ eq_refl) as [[n' Y] Z].
  assert (Y': T n c (seq_of_labeled_statement sl) k = Some (seq_of_labeled_statement l)).
  { clear - X2. revert l X2. induction sl as [ | m s sl IH]; intros l E; cbn [once_cases] in E.
    - inv E. destruct n; reflexivity.
    - destruct (ends_at c s) eqn:X; [discriminate | ]. destruct (T n c s _) eqn:X1; [ | discriminate].
      destruct (once_cases n c sl k) eqn:X2; inv E. specialize (IH _ eq_refl).
      assert (Z: ends_at c (seq_of_labeled_statement sl) = false).
      { clear - X2. revert l0 X2. induction sl as [ | m s sl IH]; intros l E; cbn [once_cases] in E; [destruct c; reflexivity | ].
        destruct (ends_at c s) eqn:X; [discriminate | ]. destruct (T n c s _); [ | discriminate].
        destruct (once_cases n c sl k); [ | discriminate]. specialize (IH _ eq_refl).
        destruct c; simpl in *; auto; rewrite X, IH; destruct (stays s); reflexivity. }
      cbn [seq_of_labeled_statement].
      transitivity (if ends_at c s then T n c s (Kseq (seq_of_labeled_statement sl) k)
        else if ends_at c (seq_of_labeled_statement sl) && negb (stays s) then None
        else option_seq (T n c s (Kseq (seq_of_labeled_statement sl) k)) (T n c (seq_of_labeled_statement sl) k));
        [destruct n; reflexivity | rewrite X, Z, X1, IH; reflexivity]. }
  split.
  + exists n. cbn [seq_of_labeled_statement].
    transitivity (if ends_at c s then T n c s (Kseq (seq_of_labeled_statement sl) k)
      else if ends_at c (seq_of_labeled_statement sl) && negb (stays s) then None
      else option_seq (T n c s (Kseq (seq_of_labeled_statement sl) k)) (T n c (seq_of_labeled_statement sl) k));
      [destruct n; reflexivity | rewrite X, Z, X1, Y'; reflexivity].
  + clear - X Z. cbn [seq_of_labeled_statement]. destruct c; simpl in *; auto; rewrite X, Z; destruct (stays s); reflexivity.
Qed.

Lemma cases_select: forall c m sl k cl, cases c sl k cl -> cases c (select_switch m sl) k (select_switch m cl).
Proof.
  intros c m sl k cl [n E]. exists n. unfold select_switch.
  assert (D: forall sl cl, once_cases n c sl k = Some cl ->
    once_cases n c (select_switch_default sl) k = Some (select_switch_default cl)).
  { clear. induction sl as [ | [v | ] s sl IH]; intros cl E; cbn [once_cases] in E; [inv E; reflexivity | | ];
      destruct (ends_at c s) eqn:X; try discriminate; destruct (T n c s _) eqn:X1; try discriminate;
      destruct (once_cases n c sl k) eqn:X2; inv E; [exact (IH _ eq_refl) | ].
    cbn [select_switch_default once_cases]. rewrite X, X1, X2. reflexivity. }
  assert (C: match select_switch_case m sl with
    | Some x => exists y, select_switch_case m cl = Some y /\ once_cases n c x k = Some y
    | None => select_switch_case m cl = None end).
  { clear D. revert cl E. induction sl as [ | [v | ] s sl IH]; intros cl E; cbn [once_cases] in E; [inv E; reflexivity | | ];
      destruct (ends_at c s) eqn:X; try discriminate; destruct (T n c s _) eqn:X1; try discriminate;
      destruct (once_cases n c sl k) eqn:X2; inv E; cbn [select_switch_case]; [ | exact (IH _ eq_refl)].
    destruct (zeq v m); [ | exact (IH _ eq_refl)].
    eexists. split; [reflexivity | ]. cbn [once_cases]. rewrite X, X1, X2. reflexivity. }
  destruct (select_switch_case m sl); [destruct C as (y & -> & C); exact C | rewrite C; auto].
Qed.

(** Nothing that is compared here is about the callers. *)

Lemma before_after: forall kk k, is_call_cont kk -> sets_after (before k kk) = sets_after k
  /\ closed w f (before k kk) = closed w f k /\ loop_around w f (before k kk) = loop_around w f k.
Proof.
  intros kk k C. induction k; simpl; try (destruct IHk as (E1 & E2 & E3); rewrite ?E1, ?E2, ?E3); auto. destruct kk; simpl in *; try contradiction; auto.
Qed.

Lemma tail_before: forall tr kk, is_call_cont kk -> (forall c s k, tr c s (before k kk) = tr c s k) ->
  forall d b k s, tail tr d b s (before k kk) = tail tr d b s k.
Proof.
  intros tr kk C E d b. induction k; intros s'; simpl; auto; try (destruct (before_after kk k C) as (E1 & E2 & E3); rewrite ?E2, ?E3).
- destruct kk; simpl in *; try contradiction; auto.
- rewrite !E. destruct (Once.ends w f s); [reflexivity | ]. destruct (_ && _); [reflexivity | ]. destruct (tr _ s k); auto.
- destruct s0; auto.
Qed.

Lemma once_switch: forall n c a sl k, T n c (Sswitch a sl) k =
  let (c', out) := enter c (Sswitch a sl) in
  match once_cases n c' sl (Kswitch k) with Some sl => Some (looped c out (Sswitch a sl)) | None => None end.
Proof.
  intros. destruct n; cbn [once_stmt]; destruct (enter c (Sswitch a sl)) as [c' out]; clear;
    generalize (Kswitch k) as k0; intros k0;
    match goal with |- match ?x with _ => _ end = match ?y with _ => _ end => assert (G: x = y); [ | rewrite G; reflexivity] end;
    (induction sl as [ | m s l IH]; [reflexivity | ]); cbn [once_cases]; rewrite IH; reflexivity.
Qed.

Scheme statement_both := Induction for statement Sort Prop
  with cases_both := Induction for labeled_statements Sort Prop.

Lemma once_before: forall kk, is_call_cont kk -> forall n c s k, T n c s (before k kk) = T n c s k.
Proof.
  intros kk C n. induction n as [n IH] using (well_founded_induction lt_wf). intros c s. revert c.
  apply (statement_both (fun s => forall c k, T n c s (before k kk) = T n c s k)
    (fun sl => forall c k, once_cases n c sl (before k kk) = once_cases n c sl k)); try (intros; destruct n; reflexivity).
- (* a call *) intros o a al c k. destruct n as [ | n]; [reflexivity | ]. cbn [once_stmt].
  destruct (ends_at c (Scall o a al)); [ | reflexivity]. destruct (before_after kk k C) as (-> & _).
  rewrite (tail_before _ kk C (IH n (Nat.lt_succ_diag_r n))). reflexivity.
- intros s1 H1 s2 H2 c k.
  transitivity (if ends_at c s1 then T n c s1 (before (Kseq s2 k) kk)
      else if ends_at c s2 && negb (stays s1) then None else option_seq (T n c s1 (before (Kseq s2 k) kk)) (T n c s2 (before k kk)));
    [destruct n; reflexivity | ].
  rewrite H1, H2. destruct n; reflexivity.
- intros a s1 H1 s2 H2 c k.
  transitivity (match T n c s1 (before k kk), T n c s2 (before k kk) with Some s1, Some s2 => Some (Sifthenelse a s1 s2) | _, _ => None end);
    [destruct n; reflexivity | ].
  rewrite H1, H2. destruct n; reflexivity.
- intros s1 H1 s2 H2 c k.
  transitivity (if ends_at c (Sloop s1 s2) then T n c s1 (before (Kloop1 s1 s2 k) kk)
      else let (c', out) := enter c (Sloop s1 s2) in
        match T n c' s1 (before (Kloop1 s1 s2 k) kk), T n c' s2 (before (Kloop2 s1 s2 k) kk) with
        | Some s1, Some s2 => Some (looped c out (Sloop s1 s2)) | _, _ => None end); [destruct n; reflexivity | ].
  rewrite H1. destruct (enter c (Sloop s1 s2)) as [c' out] eqn:X. rewrite H1, H2.
  destruct n; cbn [once_stmt]; rewrite X; reflexivity.
- intros a sl H c k. rewrite !once_switch. destruct (enter c (Sswitch a sl)) as [c' out].
  change (Kswitch (before k kk)) with (before (Kswitch k) kk). rewrite H. reflexivity.
- intros l s1 H1 c k.
  transitivity (if match c with Quiet => true | Before => free | _ => false end
      then match T n c s1 (before k kk) with Some s => Some (Slabel l s) | None => None end else None); [destruct n; reflexivity | ].
  rewrite H1. destruct n; reflexivity.
- intros m s1 H1 sl H2 c k. cbn [once_cases]. rewrite H2. change (Kseq (seq_of_labeled_statement sl) (before k kk))
    with (before (Kseq (seq_of_labeled_statement sl) k) kk). rewrite H1. reflexivity.
Qed.

Lemma body_code: forall kk sc c, is_call_cont kk -> code c (fn_body f) Kstop sc -> code c (fn_body f) kk sc.
Proof. intros kk sc c C [n E]. exists n. rewrite <- (once_before kk C) in E. exact E. Qed.

(** Where a [goto] goes, in a function that does not call [setjmp]. *)

Definition plain_place (c: place) (s: statement) : Prop := c = Quiet \/ c = Before /\ no_site w vs s.

Lemma no_site_ends: forall s, no_site w vs s -> ends s = false.
Proof.
  unfold no_site. induction s; simpl; intros N; auto.
- rewrite IHs1 by (intros; apply N, in_or_app; auto). rewrite IHs2 by (intros; apply N, in_or_app; auto). destruct (stays s1); reflexivity.
- destruct s2; auto. apply IHs1. intros. apply N, in_or_app; auto.
Qed.

Lemma plain_ends: forall c s, plain_place c s -> ends_at c s = false.
Proof. intros c s [-> | [-> N]]; [reflexivity | exact (no_site_ends _ N)]. Qed.

Lemma plain_enter: forall c s s', plain_place c s -> enter c s' = (c, false).
Proof. intros c s s' [-> | [-> N]]; reflexivity. Qed.

Lemma next_seq_plain: forall R S Kx c s k sc K, plain_place c s -> code c s k sc -> next R S Kx c false k K ->
  next R S Kx c false (Kseq s k) (Kseq sc K).
Proof. intros. apply next_seq; auto using plain_ends. discriminate. Qed.

Lemma label_code: forall R S Kx l s c k sc K, plain_place c s -> code c s k sc -> next R S Kx c false k K ->
  match find_label l s k with
  | Some (s', k') => exists sc' K', find_label l sc K = Some (sc', K') /\ code c s' k' sc' /\ plain_place c s' /\ next R S Kx c false k' K'
  | None => find_label l sc K = None
  end.
Proof.
  intros R S Kx l s c k sc K. revert s c k sc K.
  assert (PL: forall c s1 s2, (forall a, In a (calls s2) -> In a (calls s1)) -> plain_place c s1 -> plain_place c s2).
  { intros * I [-> | [-> N]]; [left; auto | right; split; auto]. intros a A. auto. }
  apply (statement_both
    (fun s => forall c k sc K, plain_place c s -> code c s k sc -> next R S Kx c false k K ->
      match find_label l s k with
      | Some (s', k') => exists sc' K', find_label l sc K = Some (sc', K') /\ code c s' k' sc' /\ plain_place c s' /\ next R S Kx c false k' K'
      | None => find_label l sc K = None
      end)
    (fun sl => forall c k cl K, plain_place c (seq_of_labeled_statement sl) -> cases c sl k cl -> next R S Kx c false k K ->
      match find_label_ls l sl k with
      | Some (s', k') => exists sc' K', find_label_ls l cl K = Some (sc', K') /\ code c s' k' sc' /\ plain_place c s' /\ next R S Kx c false k' K'
      | None => find_label_ls l cl K = None
      end)); intros;
  match goal with P: plain_place _ _ |- _ => rename P into P0 end;
  match goal with P: next _ _ _ _ _ _ _ |- _ => rename P into N0 end;
  try (match goal with C: code _ _ _ _ |- _ => rename C into C0; pose proof C0 as CC; apply code_shape in C0; cbn beta iota in C0 end;
       pose proof (plain_ends _ _ P0) as PE);
  try (subst sc; reflexivity); try (destruct C0; subst sc; reflexivity).
- (* a call *) rewrite PE in C0. apply call_shape in C0. destruct C0 as (_ & _ & X).
  destruct X as [(_ & ->) | [(_ & _ & ->) | (_ & [(_ & _ & ->) | ((d & b & i & ->) & _)])]]; try reflexivity.
  + destruct P0 as [-> | [-> _]]; cbn; unfold give_up; destruct (fn_return f); reflexivity.
  + destruct P0 as [X | [X _]]; discriminate.
- (* a sequence *)
  assert (P1: plain_place c s) by (eapply PL; [ | exact P0]; intros; simpl; apply in_or_app; auto).
  assert (P2: plain_place c s0) by (eapply PL; [ | exact P0]; intros; simpl; apply in_or_app; auto).
  rewrite (plain_ends _ _ P1) in C0. destruct C0 as (c1 & c2 & -> & C1 & C2 & _).
  specialize (H c _ _ (Kseq c2 K) P1 C1 (next_seq_plain _ _ _ _ _ _ _ _ P2 C2 N0)). cbn [find_label].
  destruct (find_label l s (Kseq s0 k)) as [[] | ].
  + destruct H as (sc' & K' & -> & H). eauto.
  + rewrite H. exact (H0 c _ _ _ P2 C2 N0).
- (* if *)
  assert (P1: plain_place c s) by (eapply PL; [ | exact P0]; intros; simpl; apply in_or_app; auto).
  assert (P2: plain_place c s0) by (eapply PL; [ | exact P0]; intros; simpl; apply in_or_app; auto).
  destruct C0 as (c1 & c2 & -> & C1 & C2). specialize (H c _ _ K P1 C1 N0). cbn [find_label].
  destruct (find_label l s k) as [[] | ].
  + destruct H as (sc' & K' & -> & H). eauto.
  + rewrite H. exact (H0 c _ _ _ P2 C2 N0).
- (* a loop *)
  assert (P1: plain_place c s) by (eapply PL; [ | exact P0]; intros; simpl; apply in_or_app; auto).
  assert (P2: plain_place c s0) by (eapply PL; [ | exact P0]; intros; simpl; apply in_or_app; auto).
  pose proof (plain_enter _ _ (Sloop s s0) P0) as EN.
  rewrite PE, EN in C0. destruct C0 as (c1 & c2 & -> & C1 & C2). cbn [fst snd] in *. unfold Once.looped. cbn [find_label].
  assert (L: loop_ok c s s0 k c1 c2 c false) by (split; auto).
  specialize (H c _ _ (Kloop1 c1 c2 K) P1 C1 (next_loop1 _ _ _ _ _ _ _ _ _ _ _ _ _ L N0)).
  destruct (find_label l s _) as [[] | ].
  + destruct H as (sc' & K' & -> & H). eauto.
  + rewrite H. exact (H0 c _ _ _ P2 C2 (next_loop2 _ _ _ _ _ _ _ _ _ _ _ _ _ L N0)).
- (* a switch *)
  pose proof (plain_enter _ _ (Sswitch e l0) P0) as EN.
  rewrite EN in C0. destruct C0 as (cl & -> & C1). cbn [fst snd] in *. unfold Once.looped. cbn [find_label].
  apply H; auto; [ | exact (next_switch _ _ _ _ _ _ _ _ _ EN N0)].
  eapply PL; [ | exact P0]. simpl. clear. induction l0; simpl; auto. intros a. rewrite !in_app_iff. intuition.
- (* a label *) destruct C0 as (c1 & -> & C1 & _). cbn [find_label]. destruct (ident_eq l l0).
  + do 2 eexists. split; [reflexivity | auto].
  + apply H; auto.
- destruct H0 as [n E]. inv E. reflexivity.
- (* cases *)
  assert (P1: plain_place c s) by (eapply PL; [ | exact P0]; intros; simpl; apply in_or_app; auto).
  assert (P2: plain_place c (seq_of_labeled_statement l0)) by (eapply PL; [ | exact P0]; intros; simpl; apply in_or_app; auto).
  destruct H2 as [n E]. cbn [once_cases] in E. destruct (ends_at c s); [discriminate | ].
  destruct (T n c s _) eqn:X1; [ | discriminate]. destruct (once_cases n c l0 k) eqn:X2; inv E.
  assert (C2: cases c l0 k l1) by (exists n; exact X2).
  specialize (H c _ _ (Kseq (seq_of_labeled_statement l1) K) P1 (ex_intro _ n X1)
    (next_seq_plain _ _ _ _ _ _ _ _ P2 (proj1 (cases_seq _ _ _ _ C2)) N0)). cbn [find_label_ls].
  destruct (find_label l s _) as [[] | ].
  + destruct H as (sc' & K' & -> & H). eauto.
  + rewrite H. exact (H0 c _ _ _ P2 C2 N0).
Qed.

End BODY.

Section PROOF.

Variable p: program.
Variable w: facts.
Variable names: list external_function.
Hypothesis DEFS: defs w = prog_defs p.
Hypothesis TABLE: table w = PTree_Properties.of_list (prog_defs p).
Hypothesis FINE: forall d, In d (prog_defs p) -> fact_ok w d = true.

Local Notation ge := (globalenv p).
Local Notation tge := (globalenv (once_with w p)).
Local Notation fn := (once_function w).
Local Notation fdef := (once_fundef w).
Local Notation vs f := (var_names (fn_vars f)).

Definition no_sites (f: function) : bool := match sites w f with nil => true | _ => false end.

Lemma progmatch: match_program (fun _ f tf => tf = fdef f) eq (program_of_program p) (program_of_program (once_with w p)).
Proof. exact (match_transform_program fdef (program_of_program p)). Qed.

Lemma same_symbols: forall x, Genv.find_symbol tge x = Genv.find_symbol ge x.
Proof. exact (Genv.find_symbol_transf progmatch). Qed.

Lemma numbered_types: forall tys n, type_of_params (numbered n tys) = tys.
Proof. induction tys; simpl; intros; congruence. Qed.

Lemma same_type: forall fd, type_of_fundef (fdef fd) = type_of_fundef fd.
Proof.
  destruct fd as [f | ef tys ty cc]; cbn [once_fundef].
- unfold once_function. destruct (quiet_function w f); reflexivity.
- destruct (is_longjmp (External ef tys ty cc)); [ | reflexivity]. simpl. unfold type_of_function. simpl. rewrite numbered_types. reflexivity.
Qed.

(** ** Expressions, with more variables *)

Definition less (le le': temp_env) : Prop := forall x v, le!x = Some v -> le'!x = Some v.

Lemma less_eval: forall e le le' m, less le le' ->
  (forall a v, Clight.eval_expr ge e le m a v -> Clight.eval_expr tge e le' m a v)
  /\ (forall a b o bf, Clight.eval_lvalue ge e le m a b o bf -> Clight.eval_lvalue tge e le' m a b o bf).
Proof.
  intros e le le' m L. apply Clight.eval_expr_lvalue_ind; intros; try (econstructor; eauto; fail).
- exact (Clight.eval_Esizeof tge e le' m ty1 ty).
- exact (Clight.eval_Ealignof tge e le' m ty1 ty).
- apply Clight.eval_Evar_global; auto. rewrite same_symbols; auto.
Qed.

Lemma less_evals: forall e le le' m al tys vl, less le le' -> Clight.eval_exprlist ge e le m al tys vl ->
  Clight.eval_exprlist tge e le' m al tys vl.
Proof. induction 2; econstructor; eauto. apply (proj1 (less_eval _ _ _ _ H)); auto. Qed.

(** ** Facts about calls *)

Definition known (f: function) : Prop := exists x, In (x, Gfun (Internal f)) (prog_defs p).

Lemma reached: forall f a e le m vf fd tys ty cc, declared f e ->
  classify_fun (typeof a) = fun_case_f tys ty cc -> Clight.eval_expr ge e le m a vf ->
  Genv.find_funct ge vf = Some fd -> type_of_fundef fd = Tfunction tys ty cc ->
  exists x, In x (targets (defs w) (vs f) a) /\ In (x, Gfun fd) (prog_defs p).
Proof.
  intros * D CF EV FF TF.
  assert (A: exists x, In x (of_type (defs w) (typeof a)) /\ In (x, Gfun fd) (prog_defs p)).
  { destruct (Genv.find_funct_inversion _ _ FF) as (x & I). exists x. split; [ | exact I].
    unfold of_type. rewrite CF, DEFS. apply in_flat_map. exists (x, Gfun fd). split; [exact I | ]. simpl.
    rewrite TF. destruct (type_eq _ _); [left; reflexivity | congruence]. }
  unfold targets. destruct a; auto. destruct t; auto. destruct (in_dec ident_eq i (vs f)); auto.
  exists i. split; [left; reflexivity | ]. apply PTree_Properties.in_of_list.
  exact (name_found p _ _ _ _ _ _ _ _ _ (proj2 (D i) n) EV FF).
Qed.

Lemma quiet_call: forall f a x fd, may_jump w (vs f) a = false -> In x (targets (defs w) (vs f) a) ->
  In (x, Gfun fd) (prog_defs p) -> quiet_fundef w fd = true.
Proof.
  intros * J I D. pose proof (mem_false _ _ J _ I) as M. pose proof (FINE _ D) as F. unfold fact_ok in F. cbn [fst snd] in F.
  rewrite M in F. simpl in F. rewrite !andb_true_iff in F. tauto.
Qed.

Lemma no_setjmp: forall f a x fd, (forall x, In x (targets (defs w) (vs f) a) -> mem x (setjmps w) = false) ->
  In x (targets (defs w) (vs f) a) -> In (x, Gfun fd) (prog_defs p) -> is_setjmp fd = false.
Proof.
  intros * J I D. pose proof (J _ I) as M. pose proof (FINE _ D) as F. unfold fact_ok in F. cbn [fst snd] in F.
  rewrite M in F. destruct (is_setjmp fd); auto. rewrite !andb_true_iff in F. simpl in F. destruct F as [[_ F] _]. discriminate.
Qed.

Lemma inner_exposed: forall f a x g, (forall x, In x (targets (defs w) (vs f) a) -> mem x (inner w) = true) ->
  In x (targets (defs w) (vs f) a) -> In (x, Gfun (Internal g)) (prog_defs p) -> exposed w g = true.
Proof.
  intros * J I D. pose proof (J _ I) as M. pose proof (FINE _ D) as F. unfold fact_ok in F. cbn [fst snd] in F.
  rewrite M in F. rewrite !andb_true_iff in F. simpl in F. tauto.
Qed.

Lemma site_found: forall f a e le m vf fd, declared f e -> is_site w (vs f) a = true ->
  Clight.eval_expr ge e le m a vf -> Genv.find_funct ge vf = Some fd -> is_setjmp fd = true.
Proof.
  intros * D ST EV FF. destruct a; try discriminate. destruct t; try discriminate. simpl in ST.
  apply andb_true_iff in ST. destruct ST as [N X].
  assert (N': e!i = None). { apply D. destruct (in_dec ident_eq i (vs f)); [discriminate | assumption]. }
  pose proof (name_found p _ _ _ _ _ _ _ _ _ N' EV FF) as G.
  change (definitions (Plain.facts_in p)) with (PTree_Properties.of_list (prog_defs p)) in G. rewrite TABLE, G in X. exact X.
Qed.

Lemma setjmp_not_longjmp: forall fd, is_setjmp fd = true -> is_longjmp fd = false.
Proof.
  intros fd E. destruct fd as [ | ef tys ty cc]; [discriminate | ]. destruct ef; try discriminate.
  unfold is_setjmp, is_longjmp, is_named in *. apply proj_sumbool_true in E.
  destruct (in_dec _ _ _) as [L | ]; [ | reflexivity]. exfalso. simpl in E, L.
  repeat destruct E as [E | E]; try contradiction; subst name; repeat destruct L as [L | L]; try contradiction; discriminate.
Qed.

(** ** How the states correspond *)

Inductive core : Type := CQuiet | CBefore | CAfter (d: ids) (b: option ident).

Definition core_of (c: place) : core :=
  match c with Quiet => CQuiet | Before => CBefore | After d b _ | Calm d b => CAfter d b end.

(** The variables. *)

Definition temps_ok (f: function) (le le': temp_env) : Prop :=
  less le le' /\ (quiet_function w f = false -> le!stale = None /\ le!kept = None /\ le'!stale = Some Vundef).

(** The marks of a function that is in the loop [Sloop R S] after its last [setjmp]. [k] and [K] are its callers. *)

Definition address (e: env) (x: ident) : option block :=
  match e!x with Some (b, _) => Some b | None => Genv.find_symbol ge x end.

Definition armed (f: function) (R S: statement) (Kx: cont) (z: core) (l: list mark) (e: env) (le: temp_env) (k K: cont) : Prop :=
  match z with
  | CQuiet => True
  | CBefore => l = nil
  | CAfter d b => exists mk l', l = mk :: l'
      /\ (forall x, mem x d = true -> fresh x = true)
      /\ (forall x, m_res mk = Some x -> fresh x = true)
      /\ (exists n, tail w f (exposed w f) (once_stmt w f (exposed w f) (no_sites f) n) d b Sskip (m_next mk) = Some R)
      /\ S = again f d (m_res mk)
      /\ (forall x, mem x d = false -> m_res mk <> Some x -> (m_temps mk)!x = le!x)
      /\ call_cont (m_next mk) = k /\ call_cont Kx = K
      /\ (forall mk', In mk' l' -> m_buf mk' = m_buf mk)
      /\ (forall x, b = Some x -> exists a, address e x = Some a /\ m_buf mk = Vptr a Ptrofs.zero)
  end.

(** [live] says that a jump may go through here. Then the functions in which it can end know it. *)

Definition clear (J: marks) : Prop := Forall (fun l => l = nil) J.

Definition outer (f: function) (z: core) (live: bool) (J: marks) : Prop :=
  match z with
  | CQuiet => quiet_function w f = true
  | _ => quiet_function w f = false /\ live = true /\ (exposed w f = false -> clear J)
  end.

Definition frame (f: function) (R S: statement) (Kx: cont) (z: core) (l: list mark) (e: env) (le le': temp_env)
    (k K: cont) (J: marks) (live: bool) : Prop :=
  known f /\ declared f e /\ temps_ok f le le' /\ armed f R S Kx z l e le k K /\ outer f z live J.

Local Notation nexts f := (next w f (exposed w f) (no_sites f)).
Local Notation way f := (way_out f (exposed w f)).

Inductive returning (f: function) (live: bool) (o: option ident) (K: cont) : place -> option ident -> cont -> Prop :=
  | returning_plain: forall c, live = false \/ (c = Before /\ exposed w f = false) -> returning f live o K c o K
  | returning_before: exposed w f = true -> returning f live o K Before o (Kseq (way f Before) K)
  | returning_after: forall d b i a, returning f live o K (After d b i) (option_map (fun _ => kept) o)
      (Kseq (Ssequence (way f (After d b i)) (put_back o a)) K).

Inductive callers : bool -> cont -> marks -> cont -> Prop :=
  | callers_none: forall live, callers live Kstop nil Kstop
  | callers_call: forall live live' f R S Kx c en k K o o' K1 e le le' l J,
      nexts f R S Kx c en k K -> frame f R S Kx (core_of c) l e le le' (call_cont k) (call_cont K) J live' ->
      callers live' (call_cont k) J (call_cont K) -> can_set c o = true -> returning f live o K c o' K1 ->
      callers live (Kcall o f e le k) (l :: J) (Kcall o' (fn f) e le' K1)
  | callers_site: forall live' f R S d b k K o e le le' l J,
      frame f R S K (CAfter d b) l e le le' (call_cont k) (call_cont K) J live' ->
      callers live' (call_cont k) J (call_cont K) -> option_map m_next (hd_error l) = Some k -> option_map m_res (hd_error l) = Some o ->
      callers false (Kcall o f e le k) (l :: J) (Kcall o (fn f) e le' (Kseq (Sloop R S) K)).

Inductive matches : state * marks -> state -> Prop :=
  | match_state: forall f R S Kx c s k sc K e le le' m l J live,
      runs w f (exposed w f) (no_sites f) R S Kx c s k sc K ->
      frame f R S Kx (core_of c) l e le le' (call_cont k) (call_cont K) J live ->
      callers live (call_cont k) J (call_cont K) ->
      matches (State f s k e le m, l :: J) (State (fn f) sc K e le' m)
  | match_call: forall fd vl vl' k m K J live x, is_call_cont k -> is_call_cont K -> callers live k J K ->
      In (x, Gfun fd) (prog_defs p) ->
      quiet_fundef w fd = true \/ (live = true /\ (forall f, fd = Internal f -> exposed w f = false -> clear J)) ->
      (if is_longjmp fd then forall ef tys ty cc, fd = External ef tys ty cc -> length vl' = length tys else vl' = vl) ->
      matches (Callstate fd vl k m, J) (Callstate (fdef fd) vl' K m)
  | match_return: forall v k m K J live, is_call_cont k -> is_call_cont K -> callers live k J K ->
      matches (Returnstate v k m, J) (Returnstate v K m).

(** ** Steps of the new program *)

Local Notation steps := (star (usual_step names) tge).

Lemma one: forall c t c', step2 tge c t c' -> proper t -> by_name names c c' -> steps c t c'.
Proof. intros. apply star_one. left. split; [apply step2_full; assumption | auto]. Qed.

Lemma one_full: forall c t c', full_step tge c t c' -> proper t -> by_name names c c' -> steps c t c'.
Proof. intros. apply star_one. left. split; auto. Qed.

Lemma silent: forall c c', step2 tge c E0 c' -> by_name names c c' -> steps c E0 c'.
Proof. intros. apply one; [assumption | constructor | assumption]. Qed.

Lemma then_: forall c1 c2 t c3, steps c1 E0 c2 -> steps c2 t c3 -> steps c1 t c3.
Proof. intros. eapply star_trans; eauto. Qed.

Lemma after_: forall c1 c2 t c3, steps c1 t c2 -> steps c2 E0 c3 -> steps c1 t c3.
Proof. intros. eapply star_trans; eauto. rewrite E0_right. reflexivity. Qed.

Lemma choose: forall f s1 s2 K e le m (b: bool), steps (State f (maybe s1 s2) K e le m) E0 (State f (if b then s1 else s2) K e le m).
Proof. intros. apply star_one. right. split; [reflexivity | constructor]. Qed.

Lemma skip_seq: forall f s K e le m, steps (State f Sskip (Kseq s K) e le m) E0 (State f s K e le m).
Proof. intros. apply silent; [constructor | exact I]. Qed.

Lemma seq: forall f s1 s2 K e le m, steps (State f (Ssequence s1 s2) K e le m) E0 (State f s1 (Kseq s2 K) e le m).
Proof. intros. apply silent; [constructor | exact I]. Qed.

Lemma no_way: forall f c K e le m, steps (State (fn f) (way f c) K e le m) E0 (State (fn f) Sskip K e le m).
Proof. intros. exact (choose (fn f) (leave f (exposed w f) c) Sskip K e le m false). Qed.

Lemma give_up_step: forall f K e le m m', Mem.free_list m (blocks_of_env ge e) = Some m' ->
  exists v, steps (State (fn f) (give_up f) K e le m) E0 (Returnstate v (call_cont K) m').
Proof.
  intros * F.
  assert (N: exists v, steps (State (fn f) (Sreturn None) K e le m) E0 (Returnstate v (call_cont K) m')).
  { exists Vundef. apply silent; [constructor; exact F | exact I]. }
  assert (V: (exists v, sem_cast (Vint Int.zero) int_type (fn_return f) m = Some v) ->
    exists v, steps (State (fn f) (Sreturn (Some (Econst_int Int.zero int_type))) K e le m) E0 (Returnstate v (call_cont K) m')).
  { intros [v C]. exists v. apply silent; [ | exact I]. eapply step_return_1; [constructor | | exact F].
    replace (fn_return (fn f)) with (fn_return f) by (unfold once_function; destruct (quiet_function w f); reflexivity). exact C. }
  unfold give_up. destruct (fn_return f); auto; apply V.
- destruct i, s; eexists; reflexivity.
- destruct s; eexists; reflexivity.
- destruct f0; eexists; reflexivity.
- eexists; reflexivity.
Qed.

(** ** Out of the loops, back to the [setjmp] *)

Lemma break_out: forall f K e le m, steps (State f Sbreak K e le m) E0 (State f Sbreak (strip K) e le m).
Proof.
  induction K; intros; try apply star_refl. simpl. eapply then_; [apply silent; [constructor | exact I] | apply IHK].
Qed.

Lemma continue_out: forall f K e le m, steps (State f Scontinue K e le m) E0 (State f Scontinue (strip K) e le m).
Proof.
  induction K; intros; try apply star_refl. simpl. eapply then_; [apply silent; [constructor | exact I] | apply IHK].
Qed.

Lemma leaves: forall f R S Kx c K, at_place f (exposed w f) R S Kx c K -> forall d b i, c = After d b i ->
  forall e le m, steps (State (fn f) (leave f (exposed w f) c) K e le m) E0 (State (fn f) S (Kloop2 R S Kx) e le m).
Proof.
  induction 1; intros d0 b0 i0 E e le m; [exfalso; eapply H; exact E | | ]; inv E.
- eapply then_ with (c2 := State (fn f) Scontinue K e le m).
  { unfold leave. destruct (exposed w f); [exact (choose (fn f) (give_up f) Scontinue K e le m false) | apply star_refl]. }
  eapply then_; [apply continue_out | ]. rewrite H. apply silent; [constructor; auto | exact I].
- eapply then_ with (c2 := State (fn f) Sbreak K e le m).
  { unfold leave. destruct (exposed w f); [exact (choose (fn f) (give_up f) Sbreak K e le m false) | apply star_refl]. }
  eapply then_; [apply break_out | ].
  eapply then_ with (c2 := State (fn f) Sskip (Kseq (way f (After d0 b0 i)) K1) e le m).
  { destruct H as [-> | (c1 & c2 & [-> | ->])]; (apply silent; [ | exact I]);
      [constructor; auto | apply step_break_loop1 | apply step_break_loop2]. }
  eapply then_; [apply skip_seq | ].
  eapply then_; [exact (choose (fn f) (leave f (exposed w f) (After d0 b0 i)) Sskip K1 e le m true) | ].
  eapply IHat_place; reflexivity.
Qed.

(** The copy of the rest of the function. *)

Lemma tail_runs: forall f R S Kx d b n k s c, tail w f (exposed w f) (once_stmt w f (exposed w f) (no_sites f) n) d b s k = Some c ->
  exists K, (forall e le m, steps (State (fn f) c (Kloop1 R S Kx) e le m) E0 (State (fn f) s K e le m))
    /\ nexts f R S Kx (After d b (loop_around w f k)) (closed w f k) k K.
Proof.
  intros f R S Kx d b n.
  assert (RET: forall k s c, is_call_cont k -> loop_around w f k = false -> closed w f k = false -> Some (Ssequence s (Sreturn None)) = Some c ->
    exists K, (forall e le m, steps (State (fn f) c (Kloop1 R S Kx) e le m) E0 (State (fn f) s K e le m))
      /\ nexts f R S Kx (After d b (loop_around w f k)) (closed w f k) k K).
  { intros * C L O E. inv E. rewrite L, O. eexists. split; [intros; apply seq | apply next_return; exact C]. }
  induction k; intros s' c E; cbn [tail] in E; try discriminate.
- apply RET; auto. exact I.
- cbn [loop_around closed]. destruct (ends w f s) eqn:X.
  + destruct (once_stmt _ _ _ _ _ _ s k) as [c1 | ] eqn:C1; inv E. eexists. split; [intros; apply seq | ].
    apply next_end; [exists n; exact C1 | exact X | apply at_site; reflexivity].
  + cbn [orb]. destruct (closed w f k && negb (stays s)) eqn:Y; [discriminate | ].
    destruct (once_stmt _ _ _ _ _ _ s k) as [c1 | ] eqn:C1; [ | discriminate].
    destruct (IHk _ _ E) as (K & A & N). eexists. split; [intros; eapply then_; [apply A | apply seq] | ].
    apply next_seq; [exists n; exact C1 | exact X | | exact N]. intros Z. rewrite Z in Y. destruct (stays s); auto.
- destruct s0; try discriminate. destruct (IHk _ _ E) as (K & A & N). eexists. split.
  + intros. eapply then_; [apply A | ]. eapply then_; [apply seq | ]. apply silent; [constructor | exact I].
  + cbn [loop_around closed]. eapply next_once. exact N.
- apply RET; auto. exact I.
Qed.

(** The variables after a jump. *)

Lemma forget_runs: forall f (P: ident -> bool) l K e le m, le!stale = Some Vundef -> (forall x, In x l -> x <> stale) ->
  exists le', steps (State (fn f) (forget f l) K e le m) E0 (State (fn f) Sskip K e le' m)
    /\ (forall x, In x l -> P x = true -> le'!x = Some Vundef) /\ (forall x, (In x l -> P x = false) -> le'!x = le!x).
Proof.
  intros f P. induction l as [ | y l IH]; intros K e le m V N.
- exists le. split; [apply star_refl | ]. split; [contradiction | auto].
- set (le1 := if P y then PTree.set y Vundef le else le).
  assert (V1: le1!stale = Some Vundef).
  { unfold le1. destruct (P y); auto. rewrite PTree.gso; auto. apply not_eq_sym, N. left; auto. }
  destruct (IH K e le1 m V1) as (le' & A & B & C); [intros; apply N; right; auto | ].
  exists le'. split.
  + cbn [forget fold_right]. eapply then_; [apply seq | ].
    eapply then_; [exact (choose (fn f) _ Sskip _ e le m (P y)) | ].
    eapply then_ with (c2 := State (fn f) Sskip (Kseq (forget f l) K) e le1 m).
    { unfold le1. destruct (P y); [ | apply star_refl]. apply silent; [ | exact I]. constructor. constructor. exact V. }
    eapply then_; [apply skip_seq | exact A].
  + split.
    * intros x [<- | I] Q; [ | auto]. destruct (in_dec ident_eq y l); [auto | ].
      rewrite C by contradiction. unfold le1. rewrite Q, PTree.gss. reflexivity.
    * intros x Q. rewrite C by (intros; apply Q; right; auto). unfold le1. destruct (P y) eqn:PY; auto.
      rewrite PTree.gso; auto. intros ->. rewrite Q in PY by (left; auto). discriminate.
Qed.

Lemma result_runs: forall f o n K e le m, n <> Int.zero ->
  steps (State (fn f) (result o) K e le m) E0 (State (fn f) Sskip K e (set_opttemp o (Vint n) le) m).
Proof.
  intros f [x | ] n K e le m N; [ | apply star_refl]. cbn [result set_opttemp].
  eapply then_; [apply seq | ].
  eapply then_; [apply star_one; right; split; [reflexivity | apply (choose_number (fn f) x n)] | ].
  eapply then_; [apply skip_seq | ]. apply silent; [ | exact I].
  apply step_ifthenelse with (v1 := Vint n) (b := true); [constructor; apply PTree.gss | ].
  change (Some (negb (Int.eq n Int.zero)) = Some true). rewrite Int.eq_false; auto.
Qed.

Lemma jump_result_nonzero: forall n, jump_result n <> Int.zero.
Proof.
  intros n. unfold jump_result. pose proof (Int.eq_spec n Int.zero) as X. destruct (Int.eq n Int.zero); auto. exact Int.one_not_zero.
Qed.

(** ** Frames *)

Lemma can_fresh: forall f R S Kx c l e le le' k K J live x, frame f R S Kx (core_of c) l e le le' k K J live ->
  quiet_function w f = false -> can_set c (Some x) = true -> fresh x = true.
Proof.
  intros * (_ & _ & _ & A & O) Q C. destruct c; simpl in *; auto; [congruence | | ];
    destruct A as (mk & l' & _ & F & _); auto.
Qed.

Lemma fresh_not: forall x, fresh x = true -> x <> stale /\ x <> kept.
Proof.
  unfold fresh; intros x F. apply andb_true_iff in F. destruct F as [A B]. rewrite negb_true_iff in A, B.
  split; intros ->; rewrite Pos.eqb_refl in *; discriminate.
Qed.

Lemma frame_set: forall f R S Kx c l e le le' k K J live x v, frame f R S Kx (core_of c) l e le le' k K J live ->
  can_set c (Some x) = true -> frame f R S Kx (core_of c) l e (PTree.set x v le) (PTree.set x v le') k K J live.
Proof.
  intros * F C. pose proof (fun Q => can_fresh _ _ _ _ _ _ _ _ _ _ _ _ _ _ F Q C) as FR. destruct F as (KN & D & [L T] & A & O).
  split; [exact KN | ]. split; [exact D | ]. split; [ | split; [ | exact O]].
- split.
  + intros y u. rewrite !PTree.gsspec. destruct (peq y x); auto.
  + intros Q. destruct (fresh_not _ (FR Q)). destruct (T Q) as (T1 & T2 & T3). rewrite !PTree.gso by auto. auto.
- destruct c; auto; cbn [core_of armed can_set] in *;
    destruct A as (mk & l' & A1 & A2 & A3 & A4 & A5 & A6 & A7); exists mk, l'; repeat (split; [assumption | ]);
    (split; [ | exact A7]); intros y M N; (rewrite PTree.gso; [auto | congruence]).
Qed.

Lemma frame_opt: forall f R S Kx c l e le le' k K J live o v, frame f R S Kx (core_of c) l e le le' k K J live ->
  can_set c o = true -> frame f R S Kx (core_of c) l e (set_opttemp o v le) (set_opttemp o v le') k K J live.
Proof. intros. destruct o; auto. apply frame_set; auto. Qed.

Lemma frame_kept: forall f R S Kx z l e le le' k K J live v, frame f R S Kx z l e le le' k K J live -> z <> CQuiet ->
  frame f R S Kx z l e le (PTree.set kept v le') k K J live.
Proof.
  intros * (KN & D & [L T] & A & O) N. assert (Q: quiet_function w f = false) by (destruct z; simpl in O; tauto).
  destruct (T Q) as (T1 & T2 & T3).
  split; [exact KN | ]. split; [exact D | ]. split; [ | split; [exact A | exact O]]. split.
- intros y u E. rewrite PTree.gso; auto. congruence.
- intros _. rewrite PTree.gso by discriminate. auto.
Qed.

Lemma frame_result: forall f R S Kx d b mk l e le le' k K J live v, frame f R S Kx (CAfter d b) (mk :: l) e le le' k K J live ->
  frame f R S Kx (CAfter d b) (mk :: l) e (set_opttemp (m_res mk) v le) (set_opttemp (m_res mk) v le') k K J live.
Proof.
  intros * F. pose proof F as (KN & D & [L T] & A & O). destruct (m_res mk) as [x | ] eqn:R1; [ | exact F]. cbn [set_opttemp].
  destruct A as (mk' & l' & E & A1 & A2 & A3 & A4 & A5 & A6). inv E.
  destruct (fresh_not _ (A2 _ R1)) as [N1 N2].
  split; [exact KN | ]. split; [exact D | ]. split; [split | split; [ | exact O]].
- intros y u. rewrite !PTree.gsspec. destruct (peq y x); auto.
- intros Q. destruct (T Q) as (T1 & T2 & T3). rewrite !PTree.gso by auto. auto.
- exists mk', l'. repeat (split; [solve [assumption | reflexivity] | ]). split; [ | exact A6].
  intros y M N. rewrite PTree.gso; auto. congruence.
Qed.

Lemma enter_core: forall f c s c' out, enter w f c s = (c', out) -> core_of c' = core_of c.
Proof. intros * E. destruct c; simpl in E; try (inv E; reflexivity). destruct (quiet _ _ _); inv E; reflexivity. Qed.

(** From the beginning of the loop to the first statement after the [setjmp]. *)

Lemma begins: forall f R S Kx d b mk l e le le' m k K J live,
  frame f R S Kx (CAfter d b) (mk :: l) e le le' k K J live -> callers live k J K ->
  exists c, steps (State (fn f) (Sloop R S) Kx e le' m) E0 c /\ matches (State f Sskip (m_next mk) e le m, (mk :: l) :: J) c.
Proof.
  intros * F C. pose proof F as (_ & _ & _ & A & _). destruct A as (mk' & l' & E & _ & _ & (n & T) & _ & _ & K1 & K2 & _).
  inv E. destruct (tail_runs f R S Kx _ _ _ _ _ _ T) as (K' & ST & N).
  assert (CC: call_cont K' = call_cont Kx).
  { eapply place_call; [eapply next_place; exact N | reflexivity]. }
  eexists. split; [eapply then_; [apply silent; [constructor | exact I] | apply ST] | ].
  eapply match_state with (R := R) (S := S) (Kx := Kx) (c := After d b (loop_around w f (m_next mk'))) (live := live).
  - eapply run_code; [exists O; reflexivity | reflexivity | exact N].
  - rewrite CC. exact F.
  - rewrite CC. exact C.
Qed.

(** ** Each step *)

(** Statements other than sequences, loops, and calls of [setjmp]. *)

Lemma runs_simple: forall f R S Kx c s k sc K, runs w f (exposed w f) (no_sites f) R S Kx c s k sc K ->
  ends w f s = false -> s <> Sbreak -> (forall s1 s2, s <> Sloop s1 s2) ->
  exists en, code w f (exposed w f) (no_sites f) c s k sc /\ (en = true -> stays s = true) /\ nexts f R S Kx c en k K.
Proof.
  intros * M E B L. inv M; eauto; try congruence. destruct c; simpl in H0; congruence.
Qed.

Lemma runs_skip: forall f R S Kx c en k K, nexts f R S Kx c en k K -> runs w f (exposed w f) (no_sites f) R S Kx c Sskip k Sskip K.
Proof. intros. eapply run_code; [exists O; reflexivity | reflexivity | eassumption]. Qed.

Lemma after_loop: forall f c out K e le m, steps (State (fn f) Sskip (out_of f (exposed w f) c out K) e le m) E0 (State (fn f) Sskip K e le m).
Proof. intros. destruct out; [ | apply star_refl]. eapply then_; [apply skip_seq | apply no_way]. Qed.

Lemma find_call: forall l s k s' k', find_label l s k = Some (s', k') -> call_cont k' = call_cont k
with find_call_in: forall l sl k s' k', find_label_ls l sl k = Some (s', k') -> call_cont k' = call_cont k.
Proof.
- intros l. induction s; intros k s' k' F; simpl in F; try discriminate.
  + destruct (find_label l s1 _) as [[] | ] eqn:X; [inv F; exact (IHs1 _ _ _ X) | eauto].
  + destruct (find_label l s1 _) as [[] | ] eqn:X; [inv F; exact (IHs1 _ _ _ X) | eauto].
  + destruct (find_label l s1 _) as [[] | ] eqn:X; [inv F; exact (IHs1 _ _ _ X) | exact (IHs2 _ _ _ F)].
  + exact (find_call_in _ _ _ _ _ F).
  + destruct (ident_eq l l0); [inv F; auto | eauto].
- intros l. induction sl; intros k s' k' F; simpl in F; try discriminate.
  destruct (find_label l s _) as [[] | ] eqn:X; [inv F; exact (find_call _ _ _ _ _ X) | eauto].
Qed.

(** The code of a function. *)

Lemma quiet_same: forall f ex free n s k sc, once_stmt w f ex free n Quiet s k = Some sc -> sc = s.
Proof.
  intros f ex free n s.
  apply (statement_both (fun s => forall k sc, once_stmt w f ex free n Quiet s k = Some sc -> sc = s)
    (fun sl => forall k cl, once_cases w f ex free n Quiet sl k = Some cl -> cl = sl)); intros;
  try (match goal with X: once_stmt _ _ _ _ _ _ _ _ = _ |- _ =>
    assert (C: code w f ex free Quiet _ k sc) by (exists n; exact X); apply code_shape in C; cbn [ends_at] in C; cbn beta iota in C end);
  try tauto.
- apply call_shape in C. destruct C as (_ & _ & [(_ & X) | [(X & _) | (_ & [(X & _) | ((d & b & i & X) & _)])]]); auto; discriminate.
- clear C. assert (X: option_seq (once_stmt w f ex free n Quiet s0 (Kseq s1 k)) (once_stmt w f ex free n Quiet s1 k) = Some sc)
    by (rewrite <- H1; destruct n; reflexivity).
  destruct (once_stmt w f ex free n Quiet s0 _) eqn:X1; [ | discriminate].
  destruct (once_stmt w f ex free n Quiet s1 _) eqn:X2; inv X. rewrite (H _ _ X1), (H0 _ _ X2). reflexivity.
- clear C. assert (X: match once_stmt w f ex free n Quiet s0 k, once_stmt w f ex free n Quiet s1 k with
      Some s1, Some s2 => Some (Sifthenelse e s1 s2) | _, _ => None end = Some sc) by (rewrite <- H1; destruct n; reflexivity).
  destruct (once_stmt w f ex free n Quiet s0 _) eqn:X1; [ | discriminate].
  destruct (once_stmt w f ex free n Quiet s1 _) eqn:X2; inv X. rewrite (H _ _ X1), (H0 _ _ X2). reflexivity.
- clear C. assert (X: match once_stmt w f ex free n Quiet s0 (Kloop1 s0 s1 k), once_stmt w f ex free n Quiet s1 (Kloop2 s0 s1 k) with
      Some s1, Some s2 => Some (Sloop s1 s2) | _, _ => None end = Some sc) by (rewrite <- H1; destruct n; reflexivity).
  destruct (once_stmt w f ex free n Quiet s0 _) eqn:X1; [ | discriminate].
  destruct (once_stmt w f ex free n Quiet s1 _) eqn:X2; inv X. rewrite (H _ _ X1), (H0 _ _ X2). reflexivity.
- clear C. rewrite once_switch in H0. cbn [enter] in H0. destruct (once_cases w f ex free n Quiet l _) eqn:X1; inv H0.
  rewrite (H _ _ X1). reflexivity.
- clear C. assert (X: match once_stmt w f ex free n Quiet s0 k with Some s => Some (Slabel l s) | None => None end = Some sc)
    by (rewrite <- H0; destruct n; reflexivity).
  destruct (once_stmt w f ex free n Quiet s0 _) eqn:X1; inv X. rewrite (H _ _ X1). reflexivity.
- inv H. reflexivity.
- cbn [once_cases ends_at] in H1. destruct (once_stmt w f ex free n Quiet s0 _) eqn:X1; [ | discriminate].
  destruct (once_cases w f ex free n Quiet l _) eqn:X2; inv H1. rewrite (H _ _ X1), (H0 _ _ X2). reflexivity.
Qed.

Definition start (f: function) : place := if quiet_function w f then Quiet else Before.

Lemma known_ok: forall f, known f -> body_ok w f = true.
Proof.
  intros f [x I]. pose proof (FINE _ I) as F. unfold fact_ok in F. cbn [fst snd] in F. rewrite !andb_true_iff in F. tauto.
Qed.

Lemma known_code: forall f k, known f -> is_call_cont k ->
  code w f (exposed w f) (no_sites f) (start f) (fn_body f) k (fn_body (fn f)).
Proof.
  intros f k KN C. pose proof (known_ok _ KN) as B. unfold body_ok in B. apply andb_true_iff in B. destruct B as [B _].
  unfold once_body in B. fold (start f) in B. fold (no_sites f) in B.
  destruct (once_stmt _ _ _ _ _ _ _ _) as [sc | ] eqn:E; [ | discriminate]. apply body_code; auto.
  replace (fn_body (fn f)) with sc; [eexists; exact E | ].
  unfold once_function, start in *. destruct (quiet_function w f) eqn:Q.
- eapply quiet_same; exact E.
- cbn [fn_body]. unfold once_body. rewrite Q. fold (no_sites f). rewrite E. reflexivity.
Qed.

Lemma start_plain: forall f, no_sites f = true -> plain_place w f (start f) (fn_body f).
Proof.
  intros f N. unfold start, plain_place. destruct (quiet_function w f); auto. right. split; auto.
  unfold no_sites, sites in N. destruct (filter _ _) eqn:X; [ | discriminate].
  intros a I. destruct (is_site w (vs f) a) eqn:Y; auto.
  assert (Z: In a nil) by (rewrite <- X; apply filter_In; auto). contradiction.
Qed.

(** The start of a function. *)

Lemma undefs: forall l x, (create_undef_temps l)!x = if in_dec ident_eq x (var_names l) then Some Vundef else None.
Proof.
  induction l as [ | [y ty] l IH]; intros x; [apply PTree.gempty | ]. simpl. rewrite PTree.gsspec, IH.
  destruct (peq x y); destruct (ident_eq y x); try congruence; destruct (in_dec _ _ _); reflexivity.
Qed.

Lemma bound: forall l vl le le1, bind_parameter_temps l vl le = Some le1 ->
  forall le', exists le1', bind_parameter_temps l vl le' = Some le1'
    /\ (forall x, In x (var_names l) -> le1'!x = le1!x) /\ (forall x, ~ In x (var_names l) -> le1!x = le!x /\ le1'!x = le'!x).
Proof.
  induction l as [ | [y ty] l IH]; intros vl le le1 B le'; destruct vl; try discriminate; simpl in B.
- inv B. exists le'. simpl. repeat split; tauto.
- destruct (IH _ _ _ B (PTree.set y v le')) as (le1' & B' & X & Y). exists le1'. split; [exact B' | ]. simpl. split.
  + intros x I. destruct (in_dec ident_eq x (var_names l)); [auto | ]. destruct (Y _ n) as [Y1 Y2]. rewrite Y1, Y2.
    destruct I as [<- | I]; [rewrite !PTree.gss; reflexivity | contradiction].
  + intros x N. destruct (Y x) as [Y1 Y2]; [tauto | ]. rewrite Y1, Y2, !PTree.gso by (intros ->; tauto). auto.
Qed.

Lemma entry: forall f vl m e le m1, known f -> function_entry2 ge f vl m e le m1 ->
  exists le', function_entry2 tge (fn f) vl m e le' m1 /\ declared f e /\ temps_ok f le le'.
Proof.
  intros * KN E. inv E.
  assert (D: declared f e).
  { intros x. match goal with A: alloc_variables _ _ _ _ _ _ |- _ => rewrite (alloc_names _ _ _ _ _ _ A x) end. split; [tauto | auto]. }
  assert (AL: alloc_variables tge empty_env m (fn_vars f) e m1).
  { match goal with A: alloc_variables _ _ _ _ _ _ |- _ => clear - A; induction A; econstructor; eauto end. }
  unfold once_function, temps_ok. destruct (quiet_function w f) eqn:Q.
- exists le. split; [constructor; auto | ]. split; [exact D | ]. split; [intros x v; auto | discriminate].
- pose proof (known_ok _ KN) as B. unfold body_ok in B. apply andb_true_iff in B. destruct B as [_ B]. rewrite forallb_forall in B.
  assert (FR: forall x, In x (var_names (fn_params f)) \/ In x (var_names (fn_temps f)) -> x <> stale /\ x <> kept).
  { intros x I. apply fresh_not. assert (J: In x (map fst (fn_params f ++ fn_temps f))) by (rewrite map_app; apply in_or_app; exact I).
    apply in_map_iff in J. destruct J as (y & <- & J). exact (B _ J). }
  destruct (bound _ _ _ _ H3 (create_undef_temps ((stale, int_type) :: (kept, int_type) :: fn_temps f))) as (le' & B' & X & Y).
  assert (NS: ~ In stale (var_names (fn_params f))) by (intros I; destruct (FR stale (or_introl I)); congruence).
  assert (NK: ~ In kept (var_names (fn_params f))) by (intros I; destruct (FR kept (or_introl I)); congruence).
  assert (NS': ~ In stale (var_names (fn_temps f))) by (intros I; destruct (FR stale (or_intror I)); congruence).
  assert (NK': ~ In kept (var_names (fn_temps f))) by (intros I; destruct (FR kept (or_intror I)); congruence).
  exists le'. split; [ | split; [exact D | split]].
  + constructor; auto. cbn [fn_params fn_temps]. intros x y I J. simpl in J.
    destruct J as [<- | [<- | J]]; [intros -> | intros -> | ]; auto.
  + intros x v V. destruct (in_dec ident_eq x (var_names (fn_params f))); [rewrite X; auto | ].
    destruct (Y _ n) as [Y1 Y2]. rewrite Y1 in V. rewrite Y2. rewrite undefs in V.
    destruct (in_dec ident_eq x (var_names (fn_temps f))) as [J | ]; inv V.
    destruct (FR x (or_intror J)). cbn [create_undef_temps]. rewrite !PTree.gso by auto. rewrite undefs. destruct (in_dec _ _ _); tauto.
  + intros _. destruct (Y _ NS) as [Y1 Y2]. destruct (Y _ NK) as [Y3 _]. rewrite Y1, Y2, Y3, !undefs.
    split; [destruct (in_dec _ _ _); tauto | ]. split; [destruct (in_dec _ _ _); tauto | ].
    destruct (in_dec _ _ _) as [ | N]; [reflexivity | exfalso; apply N; left; reflexivity].
Qed.

(** The argument of [setjmp]. *)

Lemma buffer_value: forall f a al e le m tys ty cc more vl x, declared f e ->
  classify_fun (typeof a) = fun_case_f tys ty cc -> Clight.eval_exprlist ge e le m al (tys ++ more) vl ->
  buffer a al = Some x -> exists b, address e x = Some b /\ hd Vundef vl = Vptr b Ptrofs.zero.
Proof.
  intros * D CF EV B. unfold buffer in B. destruct (typeof a) as [ | | | | | | l t c | | ] eqn:TA; try discriminate.
  destruct l as [ | [ | | | | t1 a1 | | | | ] l]; try discriminate. destruct al as [ | [ | | | | y [ | | | | | t2 z a2 | | | ] | | | | | | | | | ] al]; try discriminate.
  inv B. simpl in CF. inv CF. simpl in EV. inv EV.
  match goal with X: Clight.eval_expr _ _ _ _ _ _ |- _ => inv X end.
  match goal with X: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end;
    (match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end; try discriminate);
    (match goal with X: sem_cast _ _ _ _ = _ |- _ => cbn in X; inv X end); unfold address;
    match goal with X: e!x = _ |- _ => rewrite X end; eauto.
Qed.

(** What a call receives, in both programs. *)

Definition same_values (fd: fundef) (vl vl': list val) : Prop :=
  if is_longjmp fd then forall ef tys ty cc, fd = External ef tys ty cc -> length vl' = length tys else vl' = vl.

Lemma calls_same: forall f o o' a al k K e le le' m tys ty cc more vf vl fd, less le le' ->
  classify_fun (typeof a) = fun_case_f tys ty cc -> Clight.eval_expr ge e le m a vf ->
  Clight.eval_exprlist ge e le m al (tys ++ more) vl -> Genv.find_funct ge vf = Some fd ->
  type_of_fundef fd = Tfunction tys ty cc -> more = nil \/ cc_vararg cc <> None ->
  by_name names (State f (Scall o a al) k e le m) (Callstate fd (received fd tys vl) (Kcall o f e le k) m) ->
  exists vl', steps (State (fn f) (Scall o' a al) K e le' m) E0 (Callstate (fdef fd) vl' (Kcall o' (fn f) e le' K) m)
    /\ same_values fd (received fd tys vl) vl'.
Proof.
  intros * L CF EV EVL FF TF MO BN. exists (received (fdef fd) tys vl). split.
- apply one_full; [ | constructor | ].
  + eapply full_call; [exact CF | apply (proj1 (less_eval _ _ _ _ L)); exact EV | eapply less_evals; eassumption
      | exact (Genv.find_funct_transf progmatch _ FF) | rewrite same_type; exact TF | exact MO].
  + simpl in *. intros I. apply BN. destruct fd as [ | ef tys1 ty1 cc1]; [discriminate | ]. cbn [once_fundef] in I.
    destruct (is_longjmp _); [discriminate | exact I].
- unfold same_values. destruct (is_longjmp fd) eqn:LJ.
  + intros ef tys1 ty1 cc1 ->. cbn [once_fundef]. rewrite LJ. cbn [received]. simpl in TF. inv TF.
    apply firstn_length_le. rewrite (evals_length _ _ _ _ _ _ _ EVL), app_length. lia.
  + destruct fd as [ | ef tys1 ty1 cc1]; [reflexivity | ]. cbn [once_fundef]. rewrite LJ. reflexivity.
Qed.

Lemma call_case: forall f c en R S Kx o a al k sc K e le le' m l J live tys ty cc more vf vl fd,
  once_call w f (exposed w f) c o a al = Some sc -> nexts f R S Kx c en k K ->
  frame f R S Kx (core_of c) l e le le' (call_cont k) (call_cont K) J live -> callers live (call_cont k) J (call_cont K) ->
  classify_fun (typeof a) = fun_case_f tys ty cc -> Clight.eval_expr ge e le m a vf ->
  Clight.eval_exprlist ge e le m al (tys ++ more) vl -> Genv.find_funct ge vf = Some fd ->
  type_of_fundef fd = Tfunction tys ty cc -> more = nil \/ cc_vararg cc <> None ->
  let s := State f (Scall o a al) k e le m in
  let s' := Callstate fd (received fd tys vl) (Kcall o f e le k) m in
  by_name names s s' ->
  exists c', steps (State (fn f) sc K e le' m) E0 c' /\ matches (s', track s s' (l :: J)) c'.
Proof.
  intros * OC N F C CF EV EVL FF TF MO s s' BN. pose proof F as (KN & D & [L _] & A & O).
  destruct (reached _ _ _ _ _ _ _ _ _ _ D CF EV FF TF) as (x & T1 & T2).
  destruct (call_shape _ _ _ _ _ _ _ _ OC) as (CS & NS & X).
  assert (TR: exists l1, track s s' (l :: J) = l1 :: J /\ (c <> Quiet -> l1 = l)).
  { unfold s, s'. cbn [track]. destruct (is_setjmp fd) eqn:SJ; [ | eauto].
    eexists. split; [reflexivity | ]. intros Q. rewrite (no_setjmp _ _ _ _ (NS Q) T1 T2) in SJ. discriminate. }
  destruct TR as (l1 & -> & L1).
  assert (F1: frame f R S Kx (core_of c) l1 e le le' (call_cont k) (call_cont K) J live).
  { destruct (match c with Quiet => true | _ => false end) eqn:Q.
    - destruct c; try discriminate. destruct F as (F1 & F2 & F3 & _ & F5). exact (conj F1 (conj F2 (conj F3 (conj Logic.I F5)))).
    - rewrite L1; [exact F | destruct c; congruence]. }
  assert (GO: forall live1 o' K1, returning f live1 o K c o' K1 ->
      quiet_fundef w fd = true \/ (live1 = true /\ (forall g, fd = Internal g -> exposed w g = false -> clear (l1 :: J))) ->
      exists c', steps (State (fn f) (Scall o' a al) K1 e le' m) E0 c' /\ matches (s', l1 :: J) c').
  { intros live1 o' K1 RT QF. destruct (calls_same _ _ o' _ _ _ K1 _ _ _ _ _ _ _ _ _ _ _ L CF EV EVL FF TF MO BN) as (vl' & ST & SV).
    eexists. split; [exact ST | ]. eapply match_call with (live := live1); [exact I | exact I | | exact T2 | exact QF | exact SV].
    eapply callers_call; eauto. }
  destruct X as [(J1 & ->) | [(-> & EX & ->) | (IN & [(-> & EX & ->) | ((d & b & i & ->) & ->)])]].
- apply (GO false o K); [apply returning_plain; auto | left; eapply quiet_call; eassumption].
- apply (GO true o K); [apply returning_plain; auto | right; split; auto]. intros _ _ _.
  destruct F1 as (_ & _ & _ & A1 & O1). simpl in A1, O1. subst l1. constructor; [reflexivity | apply (proj2 (proj2 O1)); exact EX].
- destruct (GO true o (Kseq (way f Before) K)) as (c' & ST & M); [apply returning_before; exact EX | | ].
  + right. split; auto. intros g -> E1. rewrite (inner_exposed _ _ _ _ IN T1 T2) in E1. discriminate.
  + exists c'. split; [eapply then_; [apply seq | exact ST] | exact M].
- destruct (GO true (option_map (fun _ => kept) o) (Kseq (Ssequence (way f (After d b i)) (put_back o a)) K)) as (c' & ST & M).
  + apply returning_after.
  + right. split; auto. intros g -> E1. rewrite (inner_exposed _ _ _ _ IN T1 T2) in E1. discriminate.
  + exists c'. split; [eapply then_; [apply seq | exact ST] | exact M].
Qed.

Lemma site_case: forall f c R S Kx o a al k sc K e le le' m l J live tys ty cc more vf vl fd,
  site w f (exposed w f) (no_sites f) c o a al k sc -> ends_at w f c (Scall o a al) = true ->
  frame f R S Kx (core_of c) l e le le' (call_cont k) (call_cont K) J live -> callers live (call_cont k) J (call_cont K) ->
  classify_fun (typeof a) = fun_case_f tys ty cc -> Clight.eval_expr ge e le m a vf ->
  Clight.eval_exprlist ge e le m al (tys ++ more) vl -> Genv.find_funct ge vf = Some fd ->
  type_of_fundef fd = Tfunction tys ty cc -> more = nil \/ cc_vararg cc <> None ->
  let s := State f (Scall o a al) k e le m in
  let s' := Callstate fd (received fd tys vl) (Kcall o f e le k) m in
  by_name names s s' ->
  exists c', steps (State (fn f) sc K e le' m) E0 c' /\ matches (s', track s s' (l :: J)) c'.
Proof.
  intros * ST E F C CF EV EVL FF TF MO s s' BN. pose proof F as (KN & D & [L T] & A & O).
  destruct (reached _ _ _ _ _ _ _ _ _ _ D CF EV FF TF) as (x & T1 & T2).
  destruct ST as (CR & CS & FR & n & R1 & TL & ->).
  assert (IS: is_site w (vs f) a = true /\ (c = Before \/ exists d b i, c = After d b i)).
  { destruct c; try discriminate; split; eauto. }
  destruct IS as [IS PL]. pose proof (site_found _ _ _ _ _ _ _ D IS EV FF) as SJ.
  assert (Q: quiet_function w f = false) by (destruct PL as [-> | (d & b & i & ->)]; simpl in O; tauto).
  destruct (calls_same _ _ o _ _ _ (Kseq (Sloop R1 (again f (ids_of (sets_after k)) o)) K) _ _ _ _ _ _ _ _ _ _ _ L CF EV EVL FF TF MO BN)
    as (vl' & ST & SV).
  eexists. split; [eapply then_; [apply seq | exact ST] | ].
  unfold s, s'. cbn [track]. rewrite SJ.
  assert (RV: received fd tys vl = vl) by (destruct fd; [discriminate | reflexivity]).
  eapply match_call with (live := false); [exact I | exact I | | exact T2 | left; pose proof (setjmp_not_longjmp _ SJ) as NL;
    destruct fd; [discriminate | ]; unfold quiet_fundef; rewrite NL; reflexivity | exact SV].
  rewrite RV. eapply callers_site with (d := ids_of (sets_after k)) (b := buffer a al); [ | exact C | reflexivity | reflexivity].
  split; [exact KN | ]. split; [exact D | ]. split; [split; assumption | ]. split.
- do 2 eexists. split; [reflexivity | ]. cbn [m_res m_next m_temps m_buf]. split; [exact FR | ]. split.
  { intros y ->. eapply can_fresh; eauto. }
  split; [eauto | ]. split; [reflexivity | ]. split; [auto | ]. split; [reflexivity | ]. split; [reflexivity | ].
  split; [ | intros y B; eapply buffer_value; eauto].
  intros mk' I. destruct PL as [-> | (d & b & i & ->)]; simpl in A; [subst l; contradiction | ].
  destruct A as (mk0 & l' & -> & _ & _ & _ & _ & _ & _ & _ & A1 & A2).
  simpl in CR. destruct b as [y | ]; [ | discriminate]. destruct (buffer a al) as [y' | ] eqn:B; [ | discriminate].
  apply Pos.eqb_eq in CR. subst y'. destruct (A2 _ eq_refl) as (b1 & A3 & A4).
  destruct (buffer_value _ _ _ _ _ _ _ _ _ _ _ _ D CF EVL B) as (b2 & A5 & A6). rewrite A6.
  replace (m_buf mk') with (m_buf mk0) by (destruct I as [<- | I]; [reflexivity | symmetry; auto]). congruence.
- destruct PL as [-> | (d & b & i & ->)]; exact O.
Qed.

Local Notation run f := (runs w f (exposed w f) (no_sites f)).

(** Back in the caller, which goes on. *)

Lemma returns: forall f R S Kx c en k K o o' K1 e le le' l J live live' v m,
  nexts f R S Kx c en k K -> frame f R S Kx (core_of c) l e le le' (call_cont k) (call_cont K) J live' ->
  callers live' (call_cont k) J (call_cont K) -> can_set c o = true -> returning f live o K c o' K1 ->
  exists c', steps (State (fn f) Sskip K1 e (set_opttemp o' v le') m) E0 c'
    /\ matches (State f Sskip k e (set_opttemp o v le) m, l :: J) c'.
Proof.
  intros * N F C CS RT.
  assert (END: forall le1, frame f R S Kx (core_of c) l e (set_opttemp o v le) le1 (call_cont k) (call_cont K) J live' ->
    matches (State f Sskip k e (set_opttemp o v le) m, l :: J) (State (fn f) Sskip K e le1 m)).
  { intros le1 F1. eapply match_state; eauto using runs_skip. }
  inv RT.
- eexists. split; [apply star_refl | ]. apply END. apply frame_opt; auto.
- eexists. split; [eapply then_; [apply skip_seq | apply no_way] | ]. apply END. exact (frame_opt _ _ _ _ Before _ _ _ _ _ _ _ _ _ v F CS).
- assert (P: exists le1, steps (State (fn f) (put_back o a) K e (set_opttemp (option_map (fun _ => kept) o) v le') m) E0 (State (fn f) Sskip K e le1 m)
    /\ frame f R S Kx (core_of (After d b i)) l e (set_opttemp o v le) le1 (call_cont k) (call_cont K) J live').
  { destruct o as [x | ]; [ | exists le'; split; [apply star_refl | exact F]].
    exists (PTree.set x v (PTree.set kept v le')). split.
    - apply silent; [ | exact I]. constructor. constructor. apply PTree.gss.
    - apply (frame_set f R S Kx (After d b i)); [ | exact CS]. apply frame_kept; [exact F | discriminate]. }
  destruct P as (le1 & ST & F1). eexists. split; [ | apply END; exact F1].
  eapply then_; [apply skip_seq | ]. eapply then_; [apply seq | ]. eapply then_; [apply no_way | ].
  eapply then_; [apply skip_seq | exact ST].
Qed.

Lemma find_vals: forall ge0 v fd, Genv.find_funct (F := fundef) (V := type) ge0 v = Some fd -> exists b, v = Vptr b Ptrofs.zero.
Proof. intros * F. destruct v; try discriminate. simpl in F. destruct (Ptrofs.eq_dec i Ptrofs.zero); [subst; eauto | discriminate]. Qed.

Ltac simple_case RU :=
  destruct (runs_simple _ _ _ _ _ _ _ _ _ RU eq_refl ltac:(discriminate) ltac:(intros; discriminate)) as (en & CO & EN & N);
  apply code_shape in CO; cbn beta iota in CO.

Theorem once_step: forall s t s', own_step names ge s t s' -> at_longjmp s = false -> forall J c, matches (s, J) c ->
  exists c', steps c t c' /\ matches (s', track s s' J) c'.
Proof.
  assert (P0: proper E0) by constructor.
  assert (ENDS: forall w f c s, ends w f s = false -> ends_at w f c s = false) by (intros; destruct c; auto).
  intros s t s' (ST & PR & BN). inv_full ST; intros LJ J0 c0 M; inv M; cbn [track tl];
  try (match goal with X: runs _ _ _ _ _ _ _ _ _ _ _ _ |- _ => rename X into RU end;
       match goal with X: frame _ _ _ _ _ _ _ _ _ _ _ _ _ |- _ => rename X into FR end;
       match goal with X: callers _ _ _ _ |- _ => rename X into CA end;
       pose proof (proj1 (proj1 (proj2 (proj2 FR)))) as L).
- (* assignment *) simple_case RU. subst sc.
  eexists. split; [apply one; [ | assumption | exact I] | eapply match_state; eauto using runs_skip].
  econstructor; try (apply (less_eval _ _ _ _ L); eassumption); [eassumption | ].
  match goal with X: assign_loc _ _ _ _ _ _ _ _ |- _ => inv X end;
    [eapply assign_loc_value | eapply assign_loc_copy | eapply assign_loc_bitfield]; eauto.
- (* set *) simple_case RU. destruct CO as [-> CS].
  eexists. split; [apply one; [constructor; apply (less_eval _ _ _ _ L); eassumption | assumption | exact I] | ].
  eapply match_state; eauto using runs_skip, frame_set.
- (* a call *) inv RU.
  + match goal with X: code _ _ _ _ _ _ _ _ |- _ => apply code_shape in X; rename X into CO end.
    match goal with X: ends_at _ _ _ _ = false |- _ => rewrite X in CO end. eapply call_case; eauto.
  + match goal with X: code _ _ _ _ _ _ _ _ |- _ => apply code_shape in X; rename X into CO end.
    match goal with X: ends_at _ _ _ _ = true |- _ => pose proof X as EA; rewrite X in CO end. eapply site_case; eauto.
- (* a builtin *) simple_case RU. destruct CO as [-> CS].
  eexists. split; [apply one; [ | assumption | exact I] | eapply match_state; eauto using runs_skip, frame_opt].
  econstructor; [eapply less_evals; eassumption
    | eapply external_call_symbols_preserved; [exact (Genv.senv_transf progmatch) | eassumption]].
- (* a sequence *)
  assert (ST2: forall en c1 c2, code w f (exposed w f) (no_sites f) c s1 (Kseq s2 k) c1 -> code w f (exposed w f) (no_sites f) c s2 k c2 ->
      (ends_at w f c s2 = true -> stays s1 = true) -> (en = true -> stays s1 = true /\ stays s2 = true) ->
      (nexts f R S Kx c en k K \/ (ends_at w f c s2 = true /\ at_place f (exposed w f) R S Kx c K)) ->
      exists c', steps (State (fn f) (Ssequence c1 c2) K e le' m) E0 c' /\ matches (State f s1 (Kseq s2 k) e le m, l :: J) c').
  { intros en c1 c2 C1 C2 E1 E2 N. eexists. split; [apply seq | ].
    eapply match_state with (live := live); [ | exact FR | exact CA].
    destruct (ends_at w f c s2) eqn:X.
    - eapply run_code with (en := true); [exact C1 | auto | ]. apply next_end; auto. destruct N as [N | [_ N]]; [eapply next_place; eauto | exact N].
    - destruct N as [N | [N _]]; [ | discriminate]. eapply run_code with (en := en); [exact C1 | tauto | ]. apply next_seq; auto. tauto. }
  inv RU; match goal with X: code _ _ _ _ _ _ _ _ |- _ => apply code_shape in X; rename X into CO end.
  + match goal with X: ends_at _ _ _ _ = false |- _ => rename X into EA end.
    assert (E1: ends_at w f c s1 = false) by (destruct c; simpl in *; auto; destruct (ends w f s1); auto; discriminate).
    rewrite E1 in CO. destruct CO as (c1 & c2 & -> & C1 & C2 & E2). eapply (ST2 en); eauto.
    match goal with X: en = true -> _ |- _ => intros Z; apply X in Z; simpl in Z; apply andb_true_iff in Z; exact Z end.
  + match goal with X: ends_at _ _ _ _ = true |- _ => rename X into EA end.
    destruct (ends_at w f c s1) eqn:E1.
    * eexists. split; [apply star_refl | ]. eapply match_state with (live := live); [eapply runs_end; eauto using place_seq | exact FR | exact CA].
    * destruct CO as (c1 & c2 & -> & C1 & C2 & E2).
      assert (E3: ends_at w f c s2 = true) by (destruct c; simpl in *; try discriminate; rewrite E1 in EA; simpl in EA; destruct (stays s1); auto; discriminate).
      eapply (ST2 false); eauto. discriminate.
- (* skip in a sequence *) simple_case RU. subst sc. inv N; try contradiction;
    try (match goal with X: is_call_cont _ |- _ => simpl in X; contradiction end).
  + eexists. split; [apply skip_seq | ]. eapply match_state with (live := live); [eapply runs_code; eauto | exact FR | exact CA].
  + eexists. split; [apply skip_seq | ]. eapply match_state with (live := live); [eapply runs_end; eauto | exact FR | exact CA].
- (* continue in a sequence *) simple_case RU. subst sc. inv N; try contradiction;
    try (match goal with X: is_call_cont _ |- _ => simpl in X; contradiction end); [ | discriminate EN; reflexivity].
  eexists. split; [apply silent; [constructor | exact I] | ].
  eapply match_state with (live := live); [eapply run_code; [exists O; reflexivity | exact EN | eassumption] | exact FR | exact CA].
- (* break in a sequence *) inv RU;
    [ | match goal with X: ends_at _ _ _ _ = true |- _ => destruct c; discriminate X end].
  match goal with X: code _ _ _ _ _ _ _ _ |- _ => apply code_shape in X; cbn beta iota in X; subst sc end.
  match goal with X: next _ _ _ _ _ _ _ _ _ _ _ |- _ => rename X into N end.
  match goal with X: en = true -> _ |- _ => rename X into EN end.
  inv N; try contradiction; try (match goal with X: is_call_cont _ |- _ => simpl in X; contradiction end); [ | discriminate EN; reflexivity].
  eexists. split; [apply silent; [constructor | exact I] | ].
  eapply match_state with (live := live); [eapply run_code; [exists O; reflexivity | exact EN | eassumption] | exact FR | exact CA].
- (* if *) simple_case RU. destruct CO as (c1 & c2 & -> & C1 & C2).
  exists (State (fn f) (if b then c1 else c2) K e le' m). split.
  { apply silent; [ | exact I]. econstructor; [apply (less_eval _ _ _ _ L); eassumption | eassumption]. }
  eapply match_state with (live := live); [ | exact FR | exact CA].
  destruct b; (eapply run_code; [eassumption | | exact N]); intros Z; apply EN in Z; simpl in Z; apply andb_true_iff in Z; tauto.
- (* a loop *)
  assert (GO: forall en c1 c2 c' out K0, loop_ok w f (exposed w f) (no_sites f) c s1 s2 k c1 c2 c' out -> nexts f R S Kx c en k K0 ->
      call_cont K0 = call_cont K ->
      exists x, steps (State (fn f) (Sloop c1 c2) (out_of f (exposed w f) c out K0) e le' m) E0 x
        /\ matches (State f s1 (Kloop1 s1 s2 k) e le m, l :: J) x).
  { intros en c1 c2 c' out K0 LO N0 CC. eexists. split; [apply silent; [constructor | exact I] | ].
    assert (CK: call_cont (Kloop1 c1 c2 (out_of f (exposed w f) c out K0)) = call_cont K) by (destruct out; exact CC).
    eapply match_state with (live := live) (c := c').
    - eapply run_code with (en := false); [exact (proj1 (proj2 LO)) | discriminate | eapply next_loop1; eauto].
    - rewrite (enter_core _ _ _ _ _ (proj1 LO)), CK. exact FR.
    - rewrite CK. exact CA. }
  inv RU.
  + match goal with X: code _ _ _ _ _ _ _ _ |- _ => apply code_shape in X; rename X into CO end.
    match goal with X: ends_at _ _ _ _ = false |- _ => rewrite X in CO end.
    destruct CO as (c1 & c2 & -> & C1 & C2). destruct (enter w f c (Sloop s1 s2)) as [c' out] eqn:EN. cbn [fst snd] in *.
    assert (LO: loop_ok w f (exposed w f) (no_sites f) c s1 s2 k c1 c2 c' out) by (split; auto).
    destruct (GO en c1 c2 c' out K LO) as (x & ST & M); auto. exists x. split; [ | exact M].
    destruct out; [eapply then_; [apply seq | exact ST] | exact ST].
  + match goal with X: code _ _ _ _ _ _ _ _ |- _ => apply code_shape in X; rename X into CO end.
    match goal with X: ends_at _ _ _ _ = true |- _ => rewrite X in CO; rename X into EA end.
    eexists. split; [apply star_refl | ]. eapply match_state with (live := live); [ | exact FR | exact CA].
    eapply runs_end; eauto. destruct c; try discriminate; simpl in *; destruct s2; auto; discriminate.
  + eapply GO; eauto. destruct out; reflexivity.
- (* the end of the first part of a loop *)
  assert (SX: exists en, sc = x /\ nexts f R S Kx c en (Kloop1 s1 s2 k) K).
  { match goal with X: x = Sskip \/ x = Scontinue |- _ => destruct X as [-> | ->] end; simple_case RU; subst sc; eauto. }
  destruct SX as (en & -> & N).
  assert (GO: forall c1 c2 K0 c', K = Kloop1 c1 c2 K0 -> run f R S Kx c' s2 (Kloop2 s1 s2 k) c2 (Kloop2 c1 c2 K0) -> core_of c' = core_of c ->
    exists c', steps (State (fn f) x K e le' m) E0 c' /\ matches (State f s2 (Kloop2 s1 s2 k) e le m, l :: J) c').
  { intros c1 c2 K0 c' -> RU2 CC. eexists. split.
    - apply silent; [ | destruct H as [-> | ->]; exact I]. apply step_skip_or_continue_loop1. exact H.
    - eapply match_state with (live := live); [exact RU2 | rewrite CC; exact FR | exact CA]. }
  match goal with X: x = _ \/ x = _ |- exists c', steps ?a E0 c' /\ matches (?b, _) c' =>
    enough (GG: exists c', steps a E0 c' /\ matches (b, l :: J) c') by (destruct X as [-> | ->]; exact GG) end.
  inv N; try contradiction; try (match goal with X: is_call_cont _ |- _ => simpl in X; contradiction end).
  + eapply (GO _ _ _ c); [reflexivity | | reflexivity]. eapply run_code with (en := false); [ | discriminate | eapply next_loop2; eauto].
    match goal with X: loop_ok _ _ _ _ _ _ _ _ _ _ _ _ |- _ => exact (proj2 (proj2 X)) end.
  + eapply (GO _ _ _ (After d b i)); [reflexivity | eapply runs_once; eauto | reflexivity].
- (* break in the first part of a loop *) inv RU;
    [ | match goal with X: ends_at _ _ _ _ = true |- _ => destruct c; discriminate X end].
  match goal with X: code _ _ _ _ _ _ _ _ |- _ => apply code_shape in X; cbn beta iota in X; subst sc end.
  match goal with X: next _ _ _ _ _ _ _ _ _ _ _ |- _ => rename X into N end.
  inv N; try contradiction; try (match goal with X: is_call_cont _ |- _ => simpl in X; contradiction end).
  + match goal with X: loop_ok _ _ _ _ _ _ _ _ _ _ _ _ |- _ => pose proof (enter_core _ _ _ _ _ (proj1 X)) as CC end.
    eexists. split; [eapply then_; [apply silent; [apply step_break_loop1 | exact I] | apply after_loop] | ].
    rewrite CC in FR. destruct out; (eapply match_state with (live := live); [eapply runs_skip; eassumption | exact FR | exact CA]).
  + eexists. split; [eapply then_; [apply silent; [apply step_break_loop1 | exact I] | exact (after_loop f (After d b i) true _ _ _ _)] | ].
    eapply match_state with (live := live) (c := After d b i); [eapply runs_skip; eassumption | exact FR | exact CA].
- (* the end of the second part of a loop *) simple_case RU. subst sc.
  inv N; try contradiction; try (match goal with X: is_call_cont _ |- _ => simpl in X; contradiction end).
  match goal with X: loop_ok _ _ _ _ _ _ _ _ _ _ _ _ |- _ => pose proof (enter_core _ _ _ _ _ (proj1 X)) as CC end.
  eexists. split; [apply silent; [apply step_skip_loop2 | exact I] | ]. rewrite CC in FR.
  eapply match_state with (live := live); [eapply runs_loop; eassumption | exact FR | exact CA].
- (* break in the second part of a loop *) inv RU;
    [ | match goal with X: ends_at _ _ _ _ = true |- _ => destruct c; discriminate X end | ].
  + match goal with X: code _ _ _ _ _ _ _ _ |- _ => apply code_shape in X; cbn beta iota in X; subst sc end.
    match goal with X: next _ _ _ _ _ _ _ _ _ _ _ |- _ => rename X into N end.
    inv N; try contradiction; try (match goal with X: is_call_cont _ |- _ => simpl in X; contradiction end).
    match goal with X: loop_ok _ _ _ _ _ _ _ _ _ _ _ _ |- _ => pose proof (enter_core _ _ _ _ _ (proj1 X)) as CC end.
    eexists. split; [eapply then_; [apply silent; [apply step_break_loop2 | exact I] | apply after_loop] | ].
    rewrite CC in FR. destruct out; (eapply match_state with (live := live); [eapply runs_skip; eassumption | exact FR | exact CA]).
  + eexists. split; [eapply then_; [apply silent; [apply step_break_loop2 | exact I] | exact (after_loop f (After d b i) true _ _ _ _)] | ].
    eapply match_state with (live := live) (c := After d b i); [eapply runs_skip; eassumption | exact FR | exact CA].
- (* return *) simple_case RU. subst sc.
  eexists. split; [apply silent; [constructor; eassumption | exact I] | ].
  eapply match_return; [apply ends_in_call | apply ends_in_call | exact CA].
- simple_case RU. subst sc.
  eexists. split; [apply silent; [ | exact I] | eapply match_return; [apply ends_in_call | apply ends_in_call | exact CA]].
  econstructor; [apply (less_eval _ _ _ _ L); eassumption | | eassumption].
  replace (fn_return (fn f)) with (fn_return f) by (unfold once_function; destruct (quiet_function w f); reflexivity). assumption.
- (* the end of a function *) simple_case RU. subst sc.
  replace (call_cont k) with k in CA by (destruct k; simpl in *; tauto).
  inv N; try (simpl in *; contradiction).
  + replace (call_cont K) with K in CA by (destruct K; simpl in *; tauto).
    eexists. split; [apply silent; [constructor; eassumption | exact I] | eapply match_return; eauto].
  + eexists. split; [eapply then_; [apply skip_seq | apply silent; [constructor; eassumption | exact I]] | ].
    eapply match_return; [assumption | apply ends_in_call | exact CA].
- (* switch *) simple_case RU. destruct CO as (cl & -> & CL).
  destruct (enter w f c (Sswitch a sl)) as [c' out] eqn:EC. cbn [fst snd] in *.
  assert (en = false) by (destruct en; auto; discriminate EN; reflexivity). subst en.
  assert (CK: call_cont (Kswitch (out_of f (exposed w f) c out K)) = call_cont K) by (destruct out; reflexivity).
  exists (State (fn f) (seq_of_labeled_statement (select_switch n cl)) (Kswitch (out_of f (exposed w f) c out K)) e le' m). split.
  + assert (X: steps (State (fn f) (Sswitch a cl) (out_of f (exposed w f) c out K) e le' m) E0
        (State (fn f) (seq_of_labeled_statement (select_switch n cl)) (Kswitch (out_of f (exposed w f) c out K)) e le' m)).
    { apply silent; [ | exact I]. econstructor; [apply (less_eval _ _ _ _ L); eassumption | eassumption]. }
    destruct out; [eapply then_; [apply seq | exact X] | exact X].
  + destruct (cases_seq _ _ _ _ _ _ _ _ (cases_select _ _ _ _ _ n _ _ _ CL)) as [C1 C2].
    eapply match_state with (live := live) (c := c');
      [eapply runs_code with (en := false); [exact C1 | exact C2 | discriminate | eapply next_switch; eauto] | | ].
    * rewrite (enter_core _ _ _ _ _ EC), CK. exact FR.
    * rewrite CK. exact CA.
- (* the end of a switch *)
  assert (SX: exists en, sc = x /\ nexts f R S Kx c en (Kswitch k) K).
  { match goal with X: x = Sskip \/ x = Sbreak |- _ => destruct X as [-> | ->] end; [simple_case RU; subst sc; eauto | ].
    inv RU; [ | match goal with X: ends_at _ _ _ _ = true |- _ => destruct c; discriminate X end].
    match goal with X: code _ _ _ _ _ _ _ _ |- _ => apply code_shape in X; cbn beta iota in X; subst sc end. eauto. }
  destruct SX as (en & -> & N).
  match goal with X: x = _ \/ x = _ |- exists c', steps ?a E0 c' /\ matches (?b, _) c' =>
    enough (GG: exists c', steps a E0 c' /\ matches (b, l :: J) c') by (destruct X as [-> | ->]; exact GG) end.
  inv N; try contradiction; try (match goal with X: is_call_cont _ |- _ => simpl in X; contradiction end).
  match goal with X: enter _ _ _ _ = _ |- _ => pose proof (enter_core _ _ _ _ _ X) as CC end.
  eexists. split; [eapply then_; [apply silent; [apply step_skip_break_switch; eassumption | destruct H; subst; exact I] | apply after_loop] | ].
  rewrite CC in FR. destruct out; (eapply match_state with (live := live); [eapply runs_skip; eassumption | exact FR | exact CA]).
- (* continue in a switch *) simple_case RU. subst sc.
  inv N; try contradiction; try (match goal with X: is_call_cont _ |- _ => simpl in X; contradiction end).
  match goal with X: enter _ _ _ _ = _ |- _ => pose proof (enter_core _ _ _ _ _ X) as CC end. rewrite CC in FR.
  match goal with X: next _ _ _ _ _ _ _ ?c0 false k ?K0 |- _ => exists (State (fn f) Scontinue K0 e le' m) end. split.
  + eapply then_; [apply silent; [apply step_continue_switch | exact I] | ].
    destruct out; [apply silent; [constructor | exact I] | apply star_refl].
  + destruct out; (eapply match_state with (live := live); [ | exact FR | exact CA]);
      (eapply run_code with (en := false); [exists O; reflexivity | discriminate | eassumption]).
- (* a label *) simple_case RU. destruct CO as (c1 & -> & C1 & _).
  assert (en = false) by (destruct en; auto; discriminate EN; reflexivity). subst en.
  eexists. split; [apply silent; [constructor | exact I] | ].
  eapply match_state with (live := live); [eapply run_code with (en := false); [exact C1 | discriminate | exact N] | exact FR | exact CA].
- (* goto *) simple_case RU. destruct CO as [-> PL].
  destruct FR as (KN & D & TE & AR & OU). pose proof (known_code f (call_cont k) KN (ends_in_call k)) as KC.
  assert (CS: c = start f). { unfold start. destruct PL as [-> | [-> _]]; simpl in OU; [rewrite OU | rewrite (proj1 OU)]; reflexivity. }
  assert (PP: plain_place w f c (fn_body f)).
  { destruct PL as [PL | [PL F]]; [left; exact PL | rewrite CS; exact (start_plain _ F)]. }
  rewrite <- CS in KC.
  assert (N0: nexts f R S Kx c false (call_cont k) (call_cont K)) by (apply next_call; [tauto | apply ends_in_call | apply ends_in_call]).
  pose proof (label_code _ _ _ _ _ _ _ lbl _ _ _ _ _ PP KC N0) as X.
  match goal with Y: find_label _ _ _ = Some _ |- _ => rewrite Y in X; apply find_call in Y; rename Y into FC end.
  destruct X as (sc' & K' & F & C1 & P1 & N1).
  assert (FC': call_cont K' = call_cont K).
  { apply find_call in F. rewrite F. clear. induction K; simpl; auto. }
  assert (FC2: call_cont k' = call_cont k).
  { rewrite FC. clear. induction k; simpl; auto. }
  eexists. split; [apply silent; [constructor; exact F | exact I] | ].
  eapply match_state with (live := live) (c := c);
    [eapply runs_code with (en := false); [exact C1 | exact (plain_ends _ _ _ _ P1) | discriminate | exact N1] | | ]; rewrite FC', FC2; auto.
  repeat (split; [assumption | ]). exact OU.
- (* the start of a function *)
  match goal with X: if is_longjmp (Internal f) then _ else _ |- _ => cbn in X; subst vl' end.
  match goal with X: In _ _ |- _ => rename X into IX end.
  match goal with X: quiet_fundef _ _ = true \/ _ |- _ => rename X into QF end.
  match goal with X: callers _ _ _ _ |- _ => rename X into CA end.
  assert (KN: known f) by (exists x; exact IX).
  destruct (entry _ _ _ _ _ _ KN H) as (le' & E1 & E2 & E3).
  eexists. split; [apply silent; [constructor; exact E1 | exact I] | ].
  assert (KK: forall k, is_call_cont k -> call_cont k = k) by (intros k0; destruct k0; simpl; tauto).
  assert (PL: start f = Quiet \/ start f = Before) by (unfold start; destruct (quiet_function w f); auto).
  assert (N: nexts f Sskip Sskip Kstop (start f) false k K) by (apply next_call; assumption).
  eapply match_state with (R := Sskip) (S := Sskip) (Kx := Kstop) (c := start f) (live := live).
  + destruct (ends_at w f (start f) (fn_body f)) eqn:EA.
    * eapply runs_end; [apply known_code; assumption | exact EA | eapply next_place; exact N].
    * eapply runs_code with (en := false); [apply known_code; assumption | exact EA | discriminate | exact N].
  + rewrite !KK by assumption. split; [exact KN | ]. split; [exact E2 | ]. split; [exact E3 | ].
    unfold start. destruct (quiet_function w f) eqn:Q; [split; [exact Logic.I | exact Q] | ].
    split; [reflexivity | ]. split; [exact Q | ].
    destruct QF as [QF | [-> QF]]; [simpl in QF; congruence | ]. split; [reflexivity | ]. intros X. exact (QF f eq_refl X).
  + rewrite !KK by assumption. exact CA.
- (* a function without a body *)
  cbn [at_longjmp] in LJ. match goal with X: if is_longjmp _ then _ else _ |- _ => rewrite LJ in X; subst vl' end.
  cbn [once_fundef]. rewrite LJ. eexists. split.
  + apply one; [ | assumption | ].
    * constructor. eapply external_call_symbols_preserved; [exact (Genv.senv_transf progmatch) | eassumption].
    * exact BN.
  + eapply match_return; eassumption.
- (* the end of a call *)
  match goal with X: callers _ _ _ _ |- _ => inv X end.
  + match goal with X1: next _ _ _ _ _ _ _ _ _ _ _, X2: frame _ _ _ _ _ _ _ _ _ _ _ _ _, X3: callers _ _ _ _, X4: can_set _ _ = true, X5: returning _ _ _ _ _ _ _ |- _ =>
      destruct (returns _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ v m X1 X2 X3 X4 X5) as (c' & ST & M) end.
    exists c'. split; [ | exact M]. eapply then_; [apply silent; [constructor | exact I] | exact ST].
  + destruct l as [ | mk l]; [discriminate | ]. cbn in *.
    repeat match goal with X: Some _ = Some _ |- _ => inv X end.
    match goal with X2: frame _ _ _ _ _ _ _ _ _ _ _ _ _, X3: callers _ _ _ _ |- _ =>
      destruct (begins _ _ _ _ _ _ _ _ _ _ _ m _ _ _ _ (frame_result _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ v X2) X3) as (c' & ST & M) end.
    exists c'. split; [ | exact M].
    eapply then_; [apply silent; [constructor | exact I] | ]. eapply then_; [apply skip_seq | exact ST].
Qed.

(** ** The jump *)

Lemma lands_mark: forall vb k J m mk f e le J' m', lands ge vb k J m mk f e le J' m' -> ~ clear J.
Proof.
  induction 1; intros C; inv C; [destruct l1; discriminate | auto].
Qed.

Lemma back: forall f R S Kx d b mk l e le le' le2 m k K J live n,
  frame f R S Kx (CAfter d b) (mk :: l) e le le2 k K J live -> callers live k J K -> n <> Int.zero ->
  after_jump (m_temps mk) le le' ->
  exists c, steps (State (fn f) S (Kloop2 R S Kx) e le2 m) E0 c
    /\ matches (State f Sskip (m_next mk) e (set_opttemp (m_res mk) (Vint n) le') m, (mk :: l) :: J) c.
Proof.
  intros * F C N AJ. pose proof F as (KN & D & [L T] & A & O).
  assert (Q: quiet_function w f = false) by (simpl in O; tauto). destruct (T Q) as (T1 & T2 & T3).
  destruct A as (mk' & l' & E & A1 & A2 & A3 & A4 & A5 & A6 & A7 & A8 & A9). inv E.
  set (dl := filter (fun x => match m_res mk' with Some y => negb (Pos.eqb x y) | None => true end) (map fst (PTree.elements d))).
  assert (DL: forall x, In x dl <-> mem x d = true /\ m_res mk' <> Some x).
  { intros x. unfold dl. rewrite filter_In, in_map_iff. unfold mem. split.
    - intros [((y & u) & <- & I) X]. apply PTree.elements_complete in I. cbn [fst] in *. rewrite I. split; auto.
      intros R1. rewrite R1, Pos.eqb_refl in X. discriminate.
    - intros [M X]. destruct (d!x) as [u | ] eqn:DX; [ | discriminate]. split.
      + exists (x, u). split; [reflexivity | apply PTree.elements_correct; exact DX].
      + destruct (m_res mk') as [y | ] eqn:RR; auto. apply negb_true_iff, Pos.eqb_neq. intros ->. apply X. reflexivity. }
  assert (DE: forall u v: option val, {u = v} + {u <> v}) by (decide equality; apply Val.eq).
  set (P := fun x => if DE ((m_temps mk')!x) (le!x) then false else true).
  destruct (forget_runs f P dl (Kseq (result (m_res mk')) (Kloop2 R (again f d (m_res mk')) Kx)) e le2 m T3) as (le3 & ST & X1 & X2).
  { intros x I. apply DL in I. destruct I as [I _]. apply A1 in I. destruct (fresh_not _ I); auto. }
  assert (NF: forall x, fresh x = false -> le'!x = le!x).
  { intros x X. apply (proj1 (AJ x)), A5.
    - destruct (mem x d) eqn:M; auto. apply A1 in M. congruence.
    - intros R1. apply A2 in R1. congruence. }
  assert (NS: ~ In stale dl).
  { intros I. apply DL in I. destruct I as [I _]. apply A1 in I. destruct (fresh_not _ I); auto. }
  assert (F1: frame f R (again f d (m_res mk')) Kx (CAfter d b) (mk' :: l') e (set_opttemp (m_res mk') (Vint n) le') (set_opttemp (m_res mk') (Vint n) le3)
      (call_cont (m_next mk')) (call_cont Kx) J live).
  { assert (SO: forall x v t, m_res mk' <> Some x -> (set_opttemp (m_res mk') v t)!x = t!x).
    { intros. destruct (m_res mk'); auto. simpl. apply PTree.gso. congruence. }
    assert (RS: forall x, fresh x = false -> m_res mk' <> Some x) by (intros x X R1; apply A2 in R1; congruence).
    split; [exact KN | ]. split; [exact D | ]. split; [split | split; [ | exact O]].
    - intros x v V. destruct (option_eq ident_eq (m_res mk') (Some x)) as [R1 | R1].
      { rewrite R1 in *. simpl in *. rewrite PTree.gss in *. exact V. }
      rewrite SO in * by exact R1. destruct (P x) eqn:PX; unfold P in PX;
        destruct (DE ((m_temps mk')!x) (le!x)) as [EQ | NE]; try discriminate.
      + rewrite (proj2 (AJ x) NE) in V. rewrite <- V. apply X1; [ | unfold P; destruct (DE _ _); tauto].
        apply DL. split; auto. destruct (mem x d) eqn:M; auto.
      + rewrite (proj1 (AJ x) EQ) in V. rewrite X2; [apply L; exact V | ]. intros _. unfold P. destruct (DE _ _); tauto.
    - intros _. rewrite !SO by (apply RS; reflexivity). rewrite !NF by reflexivity. split; [exact T1 | ]. split; [exact T2 | ].
      rewrite X2; [exact T3 | contradiction].
    - exists mk', l'. repeat (split; [solve [assumption | reflexivity] | ]). split; [ | auto].
      intros x M R1. rewrite SO by exact R1. rewrite A5 by assumption. symmetry. apply (proj1 (AJ x)), A5; assumption. }
  destruct (begins _ _ _ _ _ _ _ _ _ _ _ m _ _ _ _ F1 C) as (c & ST2 & M). exists c. split; [ | exact M].
  eapply then_; [apply seq | ]. eapply then_; [exact ST | ]. eapply then_; [apply skip_seq | ].
  eapply then_; [apply result_runs; exact N | ]. eapply then_; [apply silent; [apply step_skip_loop2 | exact I] | exact ST2].
Qed.

Lemma jump_lands: forall vb k J m mk f e le J' m', lands ge vb k J m mk f e le J' m' ->
  forall K v n le', callers true k J K -> n <> Int.zero -> after_jump (m_temps mk) le le' ->
  exists c, steps (Returnstate v K m) E0 c
    /\ matches (State f Sskip (m_next mk) e (set_opttemp (m_res mk) (Vint n) le') m', J') c.
Proof.
  induction 1 as [o f e le k l1 mk l2 J m L1 BK | o f e le k l J m m1 mk f' e' le1 J' m' L1 FL LA IH]; intros K v n le' C N AJ.
- inversion C as [ | live live' f0 R S Kx c en k0 K0 o0 o' K1 e0 le0 le2 l J0 NX FR CA CS RT | ]; subst.
  inversion RT as [c0 X | X | d b i a]; subst; try (destruct X as [X | [-> X]]; [discriminate | ]);
    try (destruct FR as (_ & _ & _ & A & _); simpl in A; destruct l1; discriminate).
  assert (l1 = nil).
  { destruct FR as (_ & _ & _ & A & _). destruct A as (mk0 & l' & E & _ & _ & _ & _ & _ & _ & _ & A8 & _).
    destruct l1 as [ | mk1 l1]; [reflexivity | exfalso]. simpl in E. inv E.
    apply (L1 mk0); [left; reflexivity | ]. symmetry. apply A8. apply in_or_app. right. left. reflexivity. }
  subst l1. cbn [app] in *.
  assert (F1: frame f R S Kx (CAfter d b) (mk :: l2) e le (set_opttemp (option_map (fun _ => kept) o) v le2) (call_cont k) (call_cont K0) J live').
  { destruct o; [apply frame_kept; [exact FR | discriminate] | exact FR]. }
  destruct (back _ _ _ _ _ _ _ _ _ _ _ _ m _ _ _ _ n F1 CA N AJ) as (c & ST & M). exists c. split; [ | exact M].
  eapply then_; [apply silent; [constructor | exact I] | ]. eapply then_; [apply skip_seq | ]. eapply then_; [apply seq | ].
  eapply then_; [exact (choose (fn f) (leave f (exposed w f) (After d b i)) Sskip _ e _ m true) | ].
  eapply then_; [ | exact ST].
  eapply leaves; [ | reflexivity]. apply place_seq. eapply next_place. exact NX.
- inversion C as [ | live live' f0 R S Kx c en k0 K0 o0 o' K1 e0 le0 le2 l0 J0 NX FR CA CS RT | ]; subst.
  pose proof (lands_mark _ _ _ _ _ _ _ _ _ _ LA) as NC. pose proof FR as (_ & _ & _ & _ & O).
  assert (EX: exposed w f = true /\ (c <> Quiet -> core_of c <> CQuiet -> live' = true)).
  { inversion RT as [c0 X | X | d b i a]; subst; simpl in O.
    - destruct X as [X | [-> X]]; [discriminate | ]. simpl in O. exfalso. apply NC. tauto.
    - split; [exact X | tauto].
    - split; [ | tauto]. destruct (exposed w f); auto. exfalso. apply NC. tauto. }
  destruct EX as [EX LV].
  assert (GO: live' = true /\ exists v1, steps (State (fn f) Sskip K1 e (set_opttemp o' v le2) m) E0 (Returnstate v1 (call_cont K0) m1)).
  { inversion RT as [c0 X | X | d b i a]; subst.
    - destruct X as [X | [-> X]]; [discriminate | congruence].
    - split; [apply LV; discriminate | ].
      destruct (give_up_step f K0 e (set_opttemp o' v le2) m m1 FL) as (v1 & GU). exists v1.
      eapply then_; [apply skip_seq | ]. eapply then_; [exact (choose (fn f) (leave f (exposed w f) Before) Sskip _ e _ m true) | exact GU].
    - split; [apply LV; discriminate | ].
      destruct (give_up_step f (Kseq (put_back o a) K0) e (set_opttemp (option_map (fun _ => kept) o) v le2) m m1 FL) as (v1 & GU). exists v1.
      eapply then_; [apply skip_seq | ]. eapply then_; [apply seq | ].
      eapply then_; [exact (choose (fn f) (leave f (exposed w f) (After d b i)) Sskip _ e _ m true) | ].
      unfold leave. rewrite EX. eapply then_; [exact (choose (fn f) (give_up f) _ _ e _ m true) | exact GU]. }
  destruct GO as (-> & v1 & ST).
  destruct (IH _ v1 n le' CA N AJ) as (c1 & ST1 & M). exists c1. split; [ | exact M].
  eapply then_; [apply silent; [constructor | exact I] | ]. eapply then_; [exact ST | exact ST1].
Qed.

(** [longjmp] itself does nothing, and returns. *)

Lemma binds: forall tys n vl le, length vl = length tys -> exists le', bind_parameter_temps (numbered n tys) vl le = Some le'.
Proof. induction tys; intros n [ | v vl] le E; try discriminate; simpl; eauto. Qed.

Lemma numbered_names: forall tys n x, In x (var_names (numbered n tys)) -> Pos.le n x.
Proof. induction tys; simpl; intros n x I; [contradiction | ]. destruct I as [<- | I]; [lia | apply IHtys in I; lia]. Qed.

Lemma numbered_once: forall tys n, list_norepet (var_names (numbered n tys)).
Proof. induction tys; simpl; intros n; constructor; auto. intros I. apply numbered_names in I. lia. Qed.

Lemma does_nothing: forall ef tys ty cc vl K m, is_longjmp (External ef tys ty cc) = true -> length vl = length tys -> is_call_cont K ->
  steps (Callstate (fdef (External ef tys ty cc)) vl K m) E0 (Returnstate Vundef K m).
Proof.
  intros * LJ LE C. cbn [once_fundef]. rewrite LJ. destruct (binds tys 1%positive vl (create_undef_temps nil) LE) as (le & B).
  eapply then_ with (c2 := State (nothing tys ty cc) Sskip K empty_env le m).
- apply silent; [ | exact I]. apply step_internal_function. constructor; cbn; auto; try constructor.
  + apply numbered_once.
  + intros x y _ [].
- apply silent; [ | exact I]. apply step_skip_call; [exact C | reflexivity].
Qed.

Theorem once_jump: forall s t s' J J' c, jump_step names ge (s, J) t (s', J') -> matches (s, J) c ->
  exists c', steps c t c' /\ matches (s', J') c'.
Proof.
  intros * ST M. inv ST; [eapply once_step; eauto | ].
  inv M. match goal with X: is_longjmp fd = true |- _ => rename X into LJ end. rewrite LJ in *.
  destruct fd as [f0 | ef tys ty cc]; [discriminate | ].
  match goal with X: quiet_fundef _ _ = true \/ _ |- _ => destruct X as [X | [-> _]]; [unfold quiet_fundef in X; rewrite LJ in X; discriminate | ] end.
  match goal with X1: lands _ _ _ _ _ _ _ _ _ _ _, X2: callers _ _ _ _, X3: after_jump _ _ _ |- _ =>
    destruct (jump_lands _ _ _ _ _ _ _ _ _ _ X1 _ Vundef (jump_result n) _ X2 (jump_result_nonzero n) X3) as (c & ST & M) end.
  exists c. split; [ | exact M]. eapply then_; [apply does_nothing; eauto | exact ST].
Qed.

(** ** Each run *)

Theorem once_with_covers: forall s0 t s J, initial_state p s0 -> star (jump_step names) ge (s0, nil) t (s, J) ->
  exists s1, initial_state (once_with w p) s1 /\ exists s', steps s1 t s' /\ matches (s, J) s'.
Proof.
  intros * I0 R. inv I0. exists (Callstate (fdef f) nil Kstop m0). split.
- apply initial_state_intro with (b := b).
  + exact (Genv.init_mem_transf progmatch H).
  + change (Genv.find_symbol tge (prog_main p) = Some b). rewrite same_symbols. exact H0.
  + exact (Genv.find_funct_ptr_transf progmatch _ H1).
  + rewrite same_type. exact H2.
- assert (M: matches (Callstate f nil Kstop m0, nil) (Callstate (fdef f) nil Kstop m0)).
  { destruct (Genv.find_funct_ptr_inversion _ _ H1) as (x & IX).
    eapply match_call with (live := true) (x := x); [exact I | exact I | constructor | exact IX | right; split; [auto | intros; constructor] | ].
    destruct (is_longjmp f); auto. intros ef tys ty cc ->. cbn in H2. inv H2. reflexivity. }
  revert M. generalize (Callstate (fdef f) nil Kstop m0). clear - R DEFS TABLE FINE.
  remember (Callstate f nil Kstop m0, nil) as a. remember (s, J) as z. clear Heqa. revert s J Heqz.
  induction R; intros s4 J4 E c M; [subst; eexists; split; [apply star_refl | exact M] | ].
  destruct s1 as [s1 J1], s2 as [s2 J2].
  destruct (once_jump _ _ _ _ _ _ H M) as (c1 & A & M1). destruct (IHR _ _ E _ M1) as (c2 & B & M2).
  exists c2. split; auto. eapply star_trans; eauto.
Qed.

End PROOF.

(** Without a [setjmp] there are no marks, and nothing to jump to. *)

Lemma no_marks: forall names (p: program), uses_setjmp (prog_defs p) = false ->
  forall s J t s' J', jump_step names (globalenv p) (s, J) t (s', J') -> clear J ->
  clear J' /\ usual_step names (globalenv p) s t s'.
Proof.
  intros names p U s J t s' J' ST C. inv ST.
- match goal with X: own_step _ _ _ _ _ |- _ => rename X into O end. split; [ | left; exact O].
  destruct O as (FS & _ & _). unfold clear in *.
  assert (T: Forall (fun l : list mark => l = nil) (tl J)) by (destruct C; simpl; auto).
  destruct s as [f s k e le m | fd0 args0 k0 m0 | ]; destruct s' as [ | fd args' k' m' | ]; simpl; auto; try (destruct s; auto; fail).
  destruct s; auto. destruct (is_setjmp fd) eqn:SJ; auto. exfalso.
  inv FS; [ | match goal with X: step2 _ _ _ _ |- _ => inv X end; discriminate].
  match goal with X: Genv.find_funct _ _ = Some _ |- _ => destruct (Genv.find_funct_inversion _ _ X) as (x & I) end.
  assert (X: uses_setjmp (prog_defs p) = true) by (apply existsb_exists; eexists; split; [exact I | exact SJ]). congruence.
- exfalso. match goal with X: lands _ _ _ _ _ _ _ _ _ _ _ |- _ => exact (lands_mark _ _ _ _ _ _ _ _ _ _ _ X C) end.
Qed.

(** How the states of a run of [p] correspond to those of [once p]: the memory is the same. *)

Definition follows (p: program) (a: state * marks) (c: state) : Prop :=
  if uses_setjmp (prog_defs p) then matches p (facts_in (prog_defs p)) a c else c = fst a.

Theorem once_covers: forall names (p: program), not_once (prog_defs p) = nil ->
  forall s0 t s J, initial_state p s0 -> star (jump_step names) (globalenv p) (s0, nil) t (s, J) ->
  exists s1, initial_state (once p) s1 /\ exists s', star (usual_step names) (globalenv (once p)) s1 t s' /\ follows p (s, J) s'.
Proof.
  intros names p N s0 t s J I0 R. unfold once, follows, not_once in *. destruct (uses_setjmp (prog_defs p)) eqn:U.
- eapply once_with_covers; [reflexivity | reflexivity | | exact I0 | exact R].
  intros d I. destruct (fact_ok (facts_in (prog_defs p)) d) eqn:F; auto. cbv zeta in N. apply map_eq_nil in N.
  assert (X: In d (filter (fun d => negb (fact_ok (facts_in (prog_defs p)) d)) (prog_defs p))) by (apply filter_In; rewrite F; auto).
  rewrite N in X. contradiction.
- exists s0. split; [exact I0 | ]. exists s. split; [ | reflexivity].
  assert (C: clear nil) by constructor. revert C. clear I0 N. remember (s0, @nil (list mark)) as a. remember (s, J) as z.
  revert s J Heqz. replace s0 with (fst a) by (subst; reflexivity). replace (@nil (list mark)) with (snd a) by (subst; reflexivity). clear Heqa.
  induction R; intros s4 J4 E C; [subst; apply star_refl | ].
  destruct s1 as [s1 J1], s2 as [s2 J2]. destruct (no_marks _ _ U _ _ _ _ _ H C) as [C2 ST].
  econstructor; [exact ST | exact (IHR _ _ E C2) | assumption].
Qed.

Definition once_defs (ds: defs_t) : defs_t :=
  if uses_setjmp ds then map (transform_program_globdef (once_fundef (facts_in ds))) ds else ds.

Lemma same_defs: forall p, prog_defs (once p) = once_defs (prog_defs p).
Proof. intros p. unfold once, once_defs. destruct (uses_setjmp (prog_defs p)); reflexivity. Qed.
