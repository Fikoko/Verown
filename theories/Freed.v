(** * Everything that [malloc] returns is freed

  [Leaks] follows the ledger, so it relies on signatures. This file follows memory, and relies
  on none. If [all_freed] accepts a program, then when [main] returns, [free] has taken back every
  block that [malloc] returned: see [everything_freed]. [call_frees] says the same for the calls of one function.

  The check reads every function on its own, and follows one block at a time, from the call that
  made it. It knows which variables hold the pointer, and which structures. Three things are known
  about the functions that are called:
  - what they do with the block, from [Promises];
  - what they cannot do, from [Reach]: a structure whose address they do not get stays as it is;
  - where they can leave a block that they make themselves: see [fate].
  About some functions it is known that they never call [malloc], from [Exact].

  Before the block is made, the check follows which variables are null. So it knows that a function that starts with
  [if (size == 0) return NULL;] makes nothing if [size] is 0. *)

From Stdlib Require Import Program.Equality Classical.
From compcert Require Import Coqlib Maps Errors AST Integers Values Memory Memdata Globalenvs Events.
From compcert Require Import Smallstep Ctypes Cop Clight.
From Verown Require Import Loose.
From Verown Require Import Ownership ClightMonitor Simulation Checker Provenance Frames Runs Primitives
  Inside Leaks Promises Reach.
From Verown Require Exact.

Notation calls_malloc := Exact.calls_malloc.

(** ** The check *)

(** What can become of a block that is made during a call. When the call returns, the block has been freed, or one of these holds:
  - it is what the function returns, if [one];
  - it is at the start of the structure that argument [into] points to.

  This is only known of calls in which the arguments [nulls] are null pointers or a [long] that is 0, and in which [into] is a pointer. *)

Record fate : Type := mk_fate { one: bool; into: option nat; nulls: list nat }.

(** Every block is freed, in every call. *)

Definition best : fate := mk_fate false None nil.

Definition is_best (ft: fate) : bool :=
  negb (one ft) && match into ft with None => true | Some _ => false end && match nulls ft with nil => true | _ => false end.

Lemma is_best_eq: forall ft, is_best ft = true -> ft = best.
Proof. intros [[] [n | ] [ | j l]] H; try discriminate; reflexivity. Qed.

Definition fates := ident -> list fate.

(** [Promises] knows a place that a pointer is stored to as part of a promise. *)

Definition target (ft: fate) : promise :=
  match into ft with Some n => mk_promise (Stores n 0) n (Boxed 0) nil | None => frees end.

Definition mentions (x: ident) (lv: bool) (a: expr) : bool := hot nobody (Pos.eqb x) lv a.

(** [st], and the variables in [old] for which [keep] holds. *)

Definition retain (old: list cell) (keep: ident -> bool) (st: know) : know :=
  mk_know (tmp st)
    (filter (fun c => match c with CVar x _ => keep x && negb (has_cell st c) | CArg _ _ => false end) old ++ cells st)
    (gone st).

(** What is known on the paths to a statement: [pre] if the block has not been made yet, and one of [made] otherwise. *)

Record flow : Type := at_flow { pre: option know; made: list know }.

Definition nowhere : flow := at_flow None nil.

Definition add (st: know) (l: list know) : list know :=
  if existsb (entails st) l then l
  else match l with
       | s :: l' => if Nat.leb 12 (length l) then meet st s :: l'
                    else st :: filter (fun s => negb (entails s st)) l
       | nil => st :: nil
       end.

Definition join (a b: flow) : flow := at_flow (omeet (pre a) (pre b)) (fold_right add (made b) (made a)).

(** All that is possible in [a] is possible in [b]. *)

Definition covers (a b: flow) : bool :=
  match pre a, pre b with None, _ => true | Some s, Some t => entails s t | Some _, None => false end
  && forallb (fun st => existsb (entails st) (made b)) (made a).

Record ways : Type := ways_out { wn: flow; wb: flow; wc: flow }.

Definition is_long (ty: type) : bool := match ty with Tlong _ _ => true | _ => false end.

Section CHECK.

Variable ce: composite_env.
Variable facts: ident -> list promise.
Variable left: fates.
Variable calm: type -> bool.     (**r all functions of this type free what they make *)
Variable ft: fate.               (**r the fate to check *)
Variable ret: type.
Variable local: ident -> bool.
Variable priv: ident -> bool.    (**r variables whose address nothing keeps *)

Local Notation see := (look ce (target ft) local).

(** A [long] that is 0. *)

Definition is_nought (st: know) (a: expr) : bool :=
  is_long (typeof a) && proj_sumbool (aval_eq (see st false a) Null).

(** What a condition is, if that is known. *)

Definition holds (st: know) (a: expr) : option bool :=
  match truth ce (target ft) local st a with
  | Some y => Some y
  | None =>
      match a with
      | Ebinop Oeq a1 a2 _ => if is_nought st a1 && is_zero a2 then Some true else None
      | Ebinop One a1 a2 _ => if is_nought st a1 && is_zero a2 then Some false else None
      | Eunop Onotbool a1 _ => if is_nought st a1 then Some true else None
      | _ => if is_nought st a then Some false else None
      end
  end.

(** The value of an expression. Here it can be a condition, as in [t = (n == 0);], which is how [||] and [&&] are compiled. *)

Definition test_value (st: know) (a: expr) : aval :=
  match a with
  | Ebinop (Oeq | One) _ _ ty | Eunop Onotbool _ ty =>
      if is_int ty then match holds st a with Some true => Yes | Some false => No | None => Unk end else Unk
  | _ => Unk
  end.

Definition value (st: know) (a: expr) : aval :=
  match see st false a with
  | Unk =>
      match a with
      | Ecast b ty => if is_int (typeof b) && is_int ty then test_value st b else Unk
      | _ => test_value st a end
  | w => w end.

Definition can_be (a: expr) (x: bool) (st: know) : bool :=
  match holds st a with Some y => eqb x y | None => true end.

Definition when (a: expr) (x: bool) (l: flow) : flow :=
  at_flow (match pre l with Some st => if can_be a x st then Some st else None | None => None end)
          (filter (can_be a x) (made l)).

(** If [a1] is a field that is not at the start of a structure, then assigning to it leaves the start as it was. *)

Definition aside (a1: expr) (st: know) : list cell :=
  match a1 with
  | Efield a f ty =>
      match typeof a, look ce (target ft) local st true a with
      | Tstruct id _, Addr c =>
          match ce!id with
          | Some co =>
              match field_offset ce f (co_members co) with
              | OK (d, Full) =>
                  if zle (size_chunk Mptr) d && zle (d + sizeof ce ty) Ptrofs.modulus && has_cell st c then c :: nil else nil
              | _ => nil end
          | None => nil end
      | _, _ => nil end
  | _ => nil
  end.

Definition assign (a1 a2: expr) (st: know) : know :=
  let st' := retain (cells st) (fun x => priv x && negb (mentions x true a1)) (store ce (target ft) local st a1 a2) in
  mk_know (tmp st') (aside a1 st ++ cells st') (gone st').

Definition after_call (optid: option ident) (a: expr) (al: list expr) (tys: list type) (st: know) : know :=
  retain (cells st) (fun x => priv x && negb (existsb (mentions x false) al))
    (call ce facts (target ft) local st optid a al tys).

Definition live (l: list know) : list know := filter (fun st => negb (gone st)) l.

(** What is known of the temporaries after a call that returns [v]. *)

Definition result (st: know) (optid: option ident) (v: aval) : PTree.t aval :=
  match optid with Some x => PTree.set x v (tmp st) | None => tmp st end.

(** The fates of blocks that a call makes. *)

Definition leaves (a: expr) : list fate :=
  match a with
  | Evar g (Tfunction _ _ _) => if local g then nil else left g
  | _ => match classify_fun (typeof a) with
         | fun_case_f tys res cc => if calm (Tfunction tys res cc) then best :: nil else nil
         | _ => nil end
  end.

Definition null_arg (st: know) (al: list expr) (tys: list type) (j: nat) : bool :=
  match nth_error al j, nth_error tys j with
  | Some a, Some ty =>
      (is_zero a && (is_pointer ty || is_long ty))
      || ((plain_cast (typeof a) ty || is_long (typeof a) && is_long ty) && aval_eq (see st false a) Null)
  | _, _ => false
  end.

Definition place (st: know) (al: list expr) (tys: list type) (n: nat) : option cell :=
  writable (target ft) (arg ce (target ft) local st al tys n).

Definition fits (st: know) (al: list expr) (tys: list type) (q: fate) : bool :=
  forallb (null_arg st al tys) (nulls q)
  && match into q with Some n => match place st al tys n with Some _ => true | None => false end | None => true end.

(** Where the block can be after a call with the fate [q]. *)

Definition born (st: know) (optid: option ident) (al: list expr) (tys: list type) (q: fate) : list know :=
  (if one q then mk_know (result st optid Item) nil false :: nil else nil)
  ++ match into q with
     | Some n => match place st al tys n with Some c => mk_know (result st optid Unk) (c :: nil) false :: nil | None => nil end
     | None => nil end.

Definition returned_item (a: expr) (st: know) : bool :=
  one ft && plain_cast (typeof a) ret && aval_eq (see st false a) Item.

(** The function may return without a value now. *)

Definition delivered (st: know) : bool :=
  match into ft with Some n => has_cell st (CArg n 0) | None => false end.

Fixpoint settle (n: nat) (turn: flow -> option (flow * flow)) (I: flow) : option ways :=
  match turn I with
  | None => None
  | Some (out, again) =>
      if covers again I then Some (ways_out out nowhere nowhere)
      else match n with O => None | S n => settle n turn (join again I) end
  end.

Definition joined (r1 r2: ways) : ways :=
  ways_out (join (wn r1) (wn r2)) (join (wb r1) (wb r2)) (join (wc r1) (wc r2)).

Fixpoint follow (s: statement) (l: flow) {struct s} : option ways :=
  let next l := Some (ways_out l nowhere nowhere) in
  match s with
  | Sskip => next l
  | Sbreak => Some (ways_out nowhere l nowhere)
  | Scontinue => Some (ways_out nowhere nowhere l)
  | Sreturn None => if forallb delivered (made l) then next nowhere else None
  | Sreturn (Some a) => if forallb (fun st => delivered st || returned_item a st) (made l) then next nowhere else None
  | Sset x a =>
      let set st := mk_know (PTree.set x (value st a) (tmp st)) (cells st) (gone st) in
      next (at_flow (option_map set (pre l)) (map set (made l)))
  | Sassign a1 a2 => next (at_flow (pre l) (map (assign a1 a2) (made l)))
  | Scall optid a al =>
      match classify_fun (typeof a) with
      | fun_case_f tys _ _ =>
          let rest := live (map (after_call optid a al tys) (made l)) in
          match pre l with
          | None => next (at_flow None rest)
          | Some st =>
              match find (fits st al tys) (leaves a) with
              | Some q => next (at_flow (Some (mk_know (result st optid Unk) nil false)) (born st optid al tys q ++ rest))
              | None => None end
          end
      | _ => None end
  | Ssequence s1 s2 =>
      match follow s1 l with
      | Some r1 => match follow s2 (wn r1) with
                   | Some r2 => Some (ways_out (wn r2) (join (wb r1) (wb r2)) (join (wc r1) (wc r2)))
                   | None => None end
      | None => None end
  | Sifthenelse a s1 s2 =>
      match follow s1 (when a true l), follow s2 (when a false l) with
      | Some r1, Some r2 => Some (ways_out (join (wn r1) (wn r2)) (join (wb r1) (wb r2)) (join (wc r1) (wc r2)))
      | _, _ => None end
  | Sloop s1 s2 =>
      settle 10 (fun I =>
        match follow s1 I with
        | Some r1 => match follow s2 (join (wn r1) (wc r1)) with
                     | Some r2 => Some (join (wb r1) (wb r2), wn r2)
                     | None => None end
        | None => None end) l
  | Sswitch _ sl =>
      match follow_entries sl false l with
      | Some r => Some (ways_out (join (wn r) (wb r)) nowhere (wc r)) | None => None end
  | _ => None
  end
(* like a sequence *)
with follow_cases (sl: labeled_statements) (l: flow) {struct sl} : option ways :=
  match sl with
  | LSnil => Some (ways_out l nowhere nowhere)
  | LScons _ s sl =>
      match follow s l with
      | Some r1 => match follow_cases sl (wn r1) with
                   | Some r2 => Some (ways_out (wn r2) (join (wb r1) (wb r2)) (join (wc r1) (wc r2)))
                   | None => None end
      | None => None end
  end
(* from each case on, and from the end if there is no [default] *)
with follow_entries (sl: labeled_statements) (dflt: bool) (l: flow) {struct sl} : option ways :=
  match sl with
  | LSnil => Some (ways_out (if dflt then nowhere else l) nowhere nowhere)
  | LScons o s sl =>
      match match follow s l with
            | Some r1 => match follow_cases sl (wn r1) with
                         | Some r2 => Some (ways_out (wn r2) (join (wb r1) (wb r2)) (join (wc r1) (wc r2)))
                         | None => None end
            | None => None end,
            follow_entries sl (match o with None => true | Some _ => dflt end) l with
      | Some a, Some b => Some (joined a b)
      | _, _ => None end
  end.

Lemma follow_cases_is: forall sl l, follow_cases sl l = follow (seq_of_labeled_statement sl) l.
Proof using. induction sl; simpl; intros; auto. destruct (follow s l) as [r | ]; auto. rewrite IHsl. auto. Qed.

Lemma follow_entries_ok: forall sl l r, follow_entries sl false l = Some r -> forall z,
  exists r1, follow (seq_of_labeled_statement (select_switch z sl)) l = Some r1 /\ part_of joined r1 r.
Proof using.
  intros sl l r E z.
  apply (chosen_entry _ (fun sl => follow (seq_of_labeled_statement sl) l) (fun d sl => follow_entries sl d l) joined); auto.
  intros. simpl. destruct (follow s l) as [r1 | ]; auto. rewrite follow_cases_is. auto.
Qed.

(** What is known of the parameters. *)

Fixpoint enter (i: nat) (l: list (ident * type)) (t: PTree.t aval) : PTree.t aval :=
  match l with
  | nil => t
  | (x, _) :: l => enter (S i) l (PTree.set x (if existsb (Nat.eqb i) (nulls ft) then Null else Addr (CArg i 0)) t)
  end.

End CHECK.

(** *** Functions *)

Definition private_vars (quiet: ident -> list nat) (f: function) : list ident :=
  filter (fun x => mind true quiet (declared f) nobody (Pos.eqb x) (fn_body f)) (map fst (fn_vars f)).

Definition among (l: list ident) (x: ident) : bool := existsb (Pos.eqb x) l.

Definition body_frees (ce: composite_env) (facts: ident -> list promise) (quiet: ident -> list nat)
    (left: fates) (calm: type -> bool) (f: function) (ft: fate) : bool :=
  let pv := private_vars quiet f in
  mind true quiet (declared f) nobody (among pv) (fn_body f)
  && match follow ce facts left calm ft (fn_return f) (declared f) (among pv) (fn_body f)
             (at_flow (Some (mk_know (enter ft O (fn_params f) (PTree.empty _)) nil false)) nil) with
     | Some r => forallb (delivered ft) (made (wn r))
     | None => false end.

(** *** Programs *)

Definition calm_in (p: program) (left: fates) (ty: type) : bool :=
  forallb (fun x => match snd x with
                    | Gfun fd => negb (type_eq (type_of_fundef fd) ty) || existsb is_best (left (fst x))
                    | _ => true end) (prog_defs p).

Definition fate_ok (p: program) (facts: ident -> list promise) (quiet: ident -> list nat)
    (left: fates) (fd: fundef) (ft: fate) : bool :=
  match fd with
  | Internal f => body_frees (prog_comp_env p) facts quiet left (calm_in p left) f ft
  | External EF_malloc _ _ _ => one ft
  | External _ _ _ _ => true
  end.

(** The first fate that fits a call is used. So nothing after [best] is ever used. *)

Fixpoint used (l: list fate) : list fate :=
  match l with nil => nil | q :: l => if is_best q then q :: nil else q :: used l end.

Definition fate_table := PTree.t (list fate).

Definition fates_in (t: fate_table) : fates := fun id => match t!id with Some l => used l | None => nil end.

(** The functions in [never] never call [malloc]: see [Exact]. *)

Definition fits_function (p: program) facts quiet (never: ident -> bool) (left: fates) (g: ident) (fd: fundef) (ft: fate) : bool :=
  (never g && is_best ft) || fate_ok p facts quiet left fd ft.

Definition fates_ok (p: program) facts quiet never (left: fates) : bool :=
  forallb (fun x => match snd x with
                    | Gfun fd => forallb (fits_function p facts quiet never left (fst x) fd) (left (fst x))
                    | _ => true end) (prog_defs p).

(** Start with all that could be true of every function, and take back what turns out to be wrong. *)

Fixpoint still_ok (ok: fate -> bool) (l: list fate) : list fate :=
  match l with nil => nil | q :: l => if ok q then (if is_best q then q :: l else q :: still_ok ok l) else still_ok ok l end.

Definition next_fates (p: program) facts quiet never (t: fate_table) : fate_table :=
  let left := fates_in t in
  fold_left (fun t' x =>
    match snd x, t!(fst x) with
    | Gfun fd, Some l => PTree.set (fst x) (still_ok (fits_function p facts quiet never left (fst x) fd) l) t'
    | _, _ => t' end) (prog_defs p) (PTree.empty _).

Fixpoint find_fates (n: nat) (p: program) facts quiet never (t: fate_table) : fate_table :=
  if fates_ok p facts quiet never (fates_in t) then t
  else match n with O => PTree.empty _ | S n => find_fates n p facts quiet never (next_fates p facts quiet never t) end.

Definition possible_fates (fd: fundef) : list fate :=
  match fd with
  | External EF_malloc _ _ _ => mk_fate true None nil :: nil
  | External _ _ _ _ => best :: nil
  | Internal f =>
      let params (test: type -> bool) := filter (fun j => match nth_error (fn_params f) j with Some (_, ty) => test ty | None => false end)
                                           (seq 0 (length (fn_params f))) in
      best :: map (fun j => mk_fate false None (j :: nil)) (params (fun ty => is_pointer ty || is_long ty))
      ++ (if is_pointer (fn_return f) then mk_fate true None nil :: nil else nil)
      ++ map (fun j => mk_fate false (Some j) nil) (params (fun ty => match ty with Tpointer (Tstruct _ _) _ => true | _ => false end))
  end.

Definition first_fates (p: program) : fate_table :=
  fold_left (fun t x => match snd x with Gfun fd => PTree.set (fst x) (possible_fates fd) t | _ => t end)
    (prog_defs p) (PTree.empty _).

(** The parameters that functions do not keep, or that they only read from. *)

Definition quiet_in (t: PTree.t (list nat)) (g: ident) : list nat :=
  match t!g with Some l => l | None => nil end.

Definition quiet_fine (writes: bool) (p: program) (t: PTree.t (list nat)) (g: ident) (js: list nat) : bool :=
  match js, (prog_defmap p)!g with
  | nil, _ => true
  | _, Some (Gfun (Internal f)) => keeps_quiet writes (quiet_in t) f js
  | _, _ => false end.

Definition quiets_ok (writes: bool) (p: program) (t: PTree.t (list nat)) : bool :=
  forallb (fun x => quiet_fine writes p t (fst x) (snd x)) (PTree.elements t).

Fixpoint prune_quiet (writes: bool) (n: nat) (p: program) (t: PTree.t (list nat)) : PTree.t (list nat) :=
  if quiets_ok writes p t then t
  else match n with
       | O => PTree.empty _
       | S n => prune_quiet writes n p (PTree.map (fun g js => filter (fun j => quiet_fine writes p t g (j :: nil)) js) t)
       end.

Definition quiets_with (sorts: type -> bool) (writes: bool) (p: program) : PTree.t (list nat) :=
  let t := fold_left (fun t x => match snd x with
             | Gfun (Internal f) =>
                 PTree.set (fst x) (filter (fun j => match nth_error (fn_params f) j with
                                                     | Some (_, ty) => sorts ty | None => false end)
                                      (seq 0 (length (fn_params f)))) t
             | _ => t end) (prog_defs p) (PTree.empty _) in
  prune_quiet writes (S (length (flat_map snd (PTree.elements t)))) p t.

Definition quiets : program -> PTree.t (list nat) := quiets_with is_pointer true.

Definition fates_with (never: ident -> bool) (p: program) : fate_table :=
  let t := first_fates p in
  find_fates (S (length (flat_map snd (PTree.elements t)))) p (facts_in (promises p)) (quiet_in (quiets p)) never t.

Definition fates_of (p: program) : fate_table := fates_with (fun _ => false) p.

(** The functions that free every block that is made during a call. *)

Definition freeing (never: ident -> bool) (p: program) : list ident :=
  let t := fates_with never p in map fst (filter (fun x => existsb is_best (fates_in t (fst x))) (PTree.elements t)).

Definition main_is_best (never: ident -> bool) (p: program) : bool := existsb is_best (fates_in (fates_with never p) (prog_main p)).

Definition all_freed (p: program) : bool := main_is_best (fun _ => false) p.

(** ** Runs in which [malloc] makes a block *)

Section MAKES.

Variable ge: genv.
Variables (b: block) (o: ptrofs).

(** As [runs], and one of the steps is a call of [malloc] that returns the block. *)

Inductive makes (k: cont) : nat -> state -> state -> Prop :=
  | makes_now: forall n s1 t k1 m1 s2, calls_malloc s1 -> ~ Frames.returned k s1 ->
      loose_step ge s1 t (Returnstate (Vptr b o) k1 m1) ->
      runs ge k n (Returnstate (Vptr b o) k1 m1) s2 -> makes k (S n) s1 s2
  | makes_later: forall n s1 t s2 s3,
      ~ Frames.returned k s1 -> loose_step ge s1 t s2 -> makes k n s2 s3 -> makes k (S n) s1 s3.

Lemma makes_returned: forall k n v m s, ~ makes k n (Returnstate v k m) s.
Proof. intros * M. inv M; apply H0 || apply H; exists v, m; auto. Qed.

Lemma makes_return: forall K0 n v1 o1 f e le k m1 s, makes K0 n (Returnstate v1 (Kcall o1 f e le k) m1) s ->
  exists n', n = S n' /\ makes K0 n' (State f Sskip k e (set_opttemp o1 v1 le) m1) s.
Proof.
  intros * M. inv M. contradiction.
  match goal with X: loose_step _ _ _ _ |- _ => inv_loose X end. eauto.
Qed.

Lemma makes_valid: forall k n s s', makes k n s s' -> Mem.valid_block (mem_of s') b.
Proof.
  induction 1; auto. pose proof (older_runs _ _ _ _ _ H2) as [V _]. apply V. simpl.
  destruct s1 as [ | [ | ef targs tres cc] args k0 m0 | ]; try contradiction. destruct ef; try contradiction.
  inv_loose H1. match goal with X: external_call _ _ _ _ _ _ _ |- _ => simpl in X; inv X end.
  eapply Mem.store_valid_block_1; eauto. eapply Mem.valid_new_block; eauto.
Qed.

Lemma makes_runs: forall k n s s', makes k n s s' -> exists n', runs ge k n' s s'.
Proof. induction 1; [ | destruct IHmakes as (n' & R)]; eexists; eapply runs_more; eauto. Qed.

(** The block is made in the inner call, or after it. *)

Lemma makes_split: forall K0 n s1 v m, makes K0 n s1 (Returnstate v K0 m) ->
  forall o1 f e le k, let K := Kcall o1 f e le k in
  over K0 k -> over K (cont_in s1) ->
  exists n1 n2 v1 m1, (n1 + n2 = n)%nat
    /\ ((makes K n1 s1 (Returnstate v1 K m1) /\ runs ge K0 n2 (Returnstate v1 K m1) (Returnstate v K0 m))
        \/ (runs ge K n1 s1 (Returnstate v1 K m1) /\ makes K0 n2 (Returnstate v1 K m1) (Returnstate v K0 m))).
Proof.
  intros * M. remember (Returnstate v K0 m) as s3. induction M; intros * OK OS.
- subst s2. assert (NR: ~ Frames.returned K s1) by (intros (v1 & m2 & ->); contradiction).
  destruct (runs_split ge K0 _ _ _ _ H2 o1 f e le k OK) as (n1 & n2 & v1 & m2 & A & B & C).
  { eapply step_over; eauto. }
  exists (S n1), n2, v1, m2. split; [lia | ]. left. split; auto. eapply makes_now; eauto.
- destruct (classic (Frames.returned K s1)) as [(v1 & m1 & ->) | NR].
  + exists O, (S n), v1, m1. split; auto. right. split; [constructor | eapply makes_later; eauto].
  + destruct (IHM Heqs3 o1 f e le k) as (n1 & n2 & v1 & m1 & A & B); auto.
    { eapply step_over; eauto. }
    exists (S n1), n2, v1, m1. split; [lia | ].
    destruct B as [[B C] | [B C]]; [left | right]; split; auto; [eapply makes_later | eapply runs_more]; eauto.
Qed.

End MAKES.

Definition none : block -> bool := fun _ => false.

(** What a fate means, for complete runs of at most [N] steps. *)

Definition expected (ft: fate) (args: list val) (m: mem) : Prop :=
  (forall j, In j (nulls ft) -> nth_error args j = Some Vnullptr)
  /\ (forall n, into ft = Some n -> exists b1 o1, nth_error args n = Some (Vptr b1 o1) /\ Mem.valid_block m b1).

Definition outcome (ft: fate) (args: list val) (v: val) (m': mem) (b: block) (o: ptrofs) : Prop :=
  freed m' b o \/ (one ft = true /\ v = Vptr b o)
  \/ exists n a, into ft = Some n /\ nth_error args n = Some a /\ Mem.loadv Mptr m' a = Some (Vptr b o).

Definition settled (ge: genv) (N: nat) (fd: fundef) (ft: fate) : Prop :=
  forall i k args m v m' J b o, (i <= N)%nat -> is_call_cont k ->
    makes ge b o k i (Callstate fd args k m) (Returnstate v k m') ->
    world ge none J m -> (forall a, In a args -> value_ok none J m false a) -> expected ft args m ->
    outcome ft args v m' b o.

(** ** One body *)

Section BODY.

Variables (p: program) (facts: ident -> list promise) (quiet: ident -> list nat).
Variables (left: fates) (ft: fate) (f: function) (pv: list ident).
Let ge := globalenv p.
Variables (vargs: list val) (e: env) (K: cont) (N: nat) (b: block) (o: ptrofs).

Hypothesis KC: is_call_cont K.
Hypothesis QUIET: quiet_ok true p quiet.
Hypothesis NAMES: names f e.
Hypothesis INJ: forall x y b1 t1 t2, e!x = Some (b1, t1) -> e!y = Some (b1, t2) -> x = y.
Hypothesis FACTS: forall g b1 q, In q (facts g) -> Genv.find_symbol ge g = Some b1 ->
  exists fd, Genv.find_funct_ptr ge b1 = Some fd /\ kept_for ge N fd q.
Hypothesis LEFT: forall g b1 fd q, In q (left g) -> Genv.find_symbol ge g = Some b1 ->
  Genv.find_funct_ptr ge b1 = Some fd -> settled ge N fd q.
Hypothesis CALM: forall vf fd, calm_in p left (type_of_fundef fd) = true ->
  Genv.find_funct ge vf = Some fd -> settled ge N fd best.
Hypothesis APART: forall n b1 o1 x b2 ty, into ft = Some n -> nth_error vargs n = Some (Vptr b1 o1) ->
  e!x = Some (b2, ty) -> b1 <> b2.

Local Notation priv := (among pv).
Local Notation see := (look (prog_comp_env p) (target ft) (declared f)).

(** The private variables. *)

Definition owned (b1: block) : bool :=
  existsb (fun x => among pv (fst x) && eq_block (fst (snd x)) b1) (PTree.elements e).

Lemma owned_iff: forall b1, owned b1 = true <-> exists x ty, e!x = Some (b1, ty) /\ priv x = true.
Proof.
  unfold owned; intros. rewrite existsb_exists. split.
- intros ([x [b2 ty]] & I & H). apply andb_true_iff in H. destruct H as [H1 H2].
  apply proj_sumbool_true in H2. simpl in *. subst. exists x, ty; split; auto. apply PTree.elements_complete; auto.
- intros (x & ty & E & P). exists (x, (b1, ty)). split; [apply PTree.elements_correct; auto | ]. simpl.
  rewrite P. simpl. destruct (eq_block b1 b1); auto.
Qed.

(** What always holds. *)

Definition given (m: mem) : Prop := forall i, known (target ft) i = true ->
  exists b1 o1, nth_error vargs i = Some (Vptr b1 o1) /\ Mem.valid_block m b1.

Record sane (J: block -> bool) (le: temp_env) (m: mem) : Prop := {
  s_world: world ge owned J m;
  s_env: env_ok owned J m priv e;
  s_temps: temps_ok owned J m nobody le;
  s_given: given m
}.

Lemma given_grows: forall m m', given m -> (forall b1, Mem.valid_block m b1 -> Mem.valid_block m' b1) -> given m'.
Proof. intros * G V i I. destruct (G _ I) as (b1 & o1 & A & B). eauto. Qed.

(** Before the block is made, and after it. *)

Definition early (st: know) (le: temp_env) (m: mem) : Prop :=
  (cells st = nil /\ softs st = nil) /\ gone st = false /\ true_in vargs m b o e st le m.

Definition knows (st: know) (le: temp_env) (m: mem) : Prop :=
  Mem.valid_block m b /\ true_in vargs m b o e st le m.

Lemma rebase: forall m0 st le m, true_in vargs m0 b o e st le m -> true_in vargs m b o e st le m.
Proof. intros * T. destruct T; constructor; auto. Qed.

Definition some (l: list know) (le: temp_env) (m: mem) : Prop := exists st, In st l /\ knows st le m.

Definition stands (seen: bool) (l: flow) (le: temp_env) (m: mem) : Prop :=
  if seen then some (made l) le m else exists st, pre l = Some st /\ early st le m.

Lemma add_some: forall st l le m, (knows st le m \/ some l le m) -> some (add st l) le m.
Proof.
  unfold add; intros * H. destruct (existsb (entails st) l) eqn:EX.
- destruct H as [[V H] | H]; auto. apply existsb_exists in EX. destruct EX as (s & I & E).
  exists s; split; auto. split; auto. eapply true_entails; eauto.
- destruct l as [ | s l].
  { destruct H as [H | (s & [] & _)]. exists st; split; auto. left; auto. }
  destruct (Nat.leb 12 (length (s :: l))).
  + destruct H as [[V H] | (s1 & [<- | I] & V & H)].
    * exists (meet st s); split; [left; auto | split; auto]. apply true_meet_l; auto.
    * exists (meet st s); split; [left; auto | split; auto]. apply true_meet_r; auto.
    * exists s1; split; [right; auto | split; auto].
  + destruct H as [H | (s1 & I & V & H)].
    * exists st; split; [left; auto | auto].
    * destruct (entails s1 st) eqn:E.
      { exists st; split; [left; auto | split; auto]. eapply true_entails; eauto. }
      { exists s1; split; [right | split; auto]. apply filter_In. rewrite E. auto. }
Qed.

Lemma join_r: forall seen a c le m, stands seen c le m -> stands seen (join a c) le m.
Proof.
  intros * H. destruct seen; simpl in *.
- induction (made a); simpl; intros; auto. apply add_some; auto.
- destruct H as (st & E & C & G & T). rewrite E. destruct (pre a) as [s | ]; simpl; [ | exists st; split; auto; split; auto].
  eexists; split; [reflexivity | ]. split; [ | split; [simpl; rewrite G; apply andb_false_r | apply true_meet_r; auto]].
  destruct C as [C C']. simpl. unfold can_have, has_cell. rewrite C, C'. split; [induction (cells s) | induction (cells s ++ softs s)]; auto.
Qed.

Lemma join_l: forall seen a c le m, stands seen a le m -> stands seen (join a c) le m.
Proof.
  intros * H. destruct seen; simpl in *.
- induction (made a) as [ | s l]; simpl; destruct H as (st & I & H); [contradiction | ]. apply add_some.
  destruct I as [<- | I]; auto. right. apply IHl. exists st; auto.
- destruct H as (st & E & C & G & T). rewrite E. destruct (pre c) as [s | ]; simpl; [ | exists st; split; auto; split; auto].
  eexists; split; [reflexivity | ]. split; [destruct C as [C C']; simpl; rewrite C, C'; auto | split; [simpl; rewrite G; auto | apply true_meet_l; auto]].
Qed.

Lemma covers_stands: forall seen a c le m, covers a c = true -> stands seen a le m -> stands seen c le m.
Proof.
  unfold covers; intros * C H. apply andb_true_iff in C. destruct C as [C1 C2]. destruct seen; simpl in *.
- destruct H as (st & I & V & T). rewrite forallb_forall in C2. specialize (C2 _ I).
  apply existsb_exists in C2. destruct C2 as (s & I1 & E). exists s; split; auto. split; auto. eapply true_entails; eauto.
- destruct H as (st & E & [C C'] & G & T). rewrite E in C1. destruct (pre c) as [s | ]; [ | discriminate].
  exists s; split; auto. split; [ | split; [ | eapply true_entails; eauto]];
  unfold entails in C1; rewrite !andb_true_iff in C1; destruct C1 as [[[_ C1] C4] C3].
  + split.
    * destruct (cells s) as [ | c0 l]; auto. simpl in C1. unfold has_cell in C1. rewrite C in C1. discriminate.
    * destruct (softs s) as [ | c0 l]; auto. simpl in C4. unfold can_have, has_cell in C4. rewrite C, C' in C4. discriminate.
  + rewrite G in C3. destruct (gone s); auto.
Qed.

(** The hypotheses of [Promises]. *)

Lemma no_needs: forall args, given_frees ge N (needs (target ft)) args.
Proof. intros args x I. unfold target in I. destruct (into ft); destruct I. Qed.

Lemma known_into: forall i, known (target ft) i = true <-> into ft = Some i.
Proof using.
  clear. intros i. unfold known, target. destruct (into ft) as [n | ]; simpl; [ | split; discriminate].
  rewrite orb_diag. rewrite Nat.eqb_eq. split; congruence.
Qed.

Section LOOK.

Variables (st: know) (le: temp_env) (m: mem).
Hypothesis G: given m.
Hypothesis T: true_in vargs m b o e st le m.

Lemma see_ok: forall a v, eval_expr ge e le m a v -> is_val vargs b o e (see st false a) v.
Proof. intros * EV. eapply (look_ok p (target ft) f vargs m b o e N NAMES G (no_needs _) _ _ _ T); eauto. Qed.

Lemma see_struct: forall a v id at1, eval_expr ge e le m a v -> typeof a = Tstruct id at1 ->
  is_val vargs b o e (see st true a) v.
Proof.
  intros * EV TY. destruct (proj1 (look_ok p (target ft) f vargs m b o e N NAMES G (no_needs _) _ _ _ T) _ _ EV) as [_ H].
  rewrite TY in H. exact H.
Qed.

Lemma nought_ok: forall a v, eval_expr ge e le m a v -> is_nought (prog_comp_env p) ft (declared f) st a = true ->
  is_long (typeof a) = true /\ v = Vlong Int64.zero.
Proof.
  unfold is_nought; intros * EV H. apply andb_true_iff in H. destruct H as [L H]. apply proj_sumbool_true in H.
  apply see_ok in EV. rewrite H in EV. auto.
Qed.

Lemma zero_ok: forall a v, eval_expr ge e le m a v -> is_zero a = true -> is_int (typeof a) = true /\ v = Vint Int.zero.
Proof.
  intros * EV Z. destruct a; try discriminate Z. simpl in Z. destruct t; try discriminate Z.
  apply Int.same_if_eq in Z. subst. inv EV. auto. match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end.
Qed.

Lemma long_bool: forall ty x, is_long ty = true -> bool_val (Vlong Int64.zero) ty m = Some x -> x = false.
Proof. intros * L B. destruct ty; try discriminate L. unfold bool_val in B. simpl in B. inv B. reflexivity. Qed.

Lemma same_nought: forall c t1 t2 v, is_long t1 = true -> is_int t2 = true ->
  sem_cmp c (Vlong Int64.zero) t1 (Vint Int.zero) t2 m = Some v -> v = Val.of_bool (Int64.cmpu c Int64.zero Int64.zero).
Proof.
  intros * L I C. destruct t1; try discriminate L. destruct t2; try discriminate I.
  unfold sem_cmp in C. destruct i, s0, s; simpl in C; unfold sem_binarith in C; simpl in C;
  unfold sem_cast in C; simpl in C; inv C; destruct c; reflexivity.
Qed.

Lemma holds_ok: forall a v x y, eval_expr ge e le m a v -> bool_val v (typeof a) m = Some x ->
  holds (prog_comp_env p) ft (declared f) st a = Some y -> x = y.
Proof.
  unfold holds; intros * EV BV H. destruct (truth _ _ _ st a) as [z | ] eqn:TR.
{ inv H. eapply (truth_ok p (target ft) f vargs m b o e N NAMES G (no_needs _) _ _ _ T); eauto. }
  assert (PLAIN: (if is_nought (prog_comp_env p) ft (declared f) st a then Some false else None) = Some y -> x = y).
  { intros H1. destruct (is_nought _ _ _ _ a) eqn:NO; inv H1. destruct (nought_ok _ _ EV NO) as [L ->].
    eapply long_bool; eauto. }
  destruct a; try (apply PLAIN; exact H).
- destruct u; try (apply PLAIN; exact H). destruct (is_nought _ _ _ _ a) eqn:NO; inv H.
  inv EV; [ | match goal with Z: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Z end].
  match goal with Z: eval_expr _ _ _ _ a _ |- _ => destruct (nought_ok _ _ Z NO) as [L ->] end.
  match goal with Z: sem_unary_operation _ _ _ _ = _ |- _ => simpl in Z; unfold sem_notbool in Z;
    destruct (bool_val _ (typeof a) m) eqn:BV1; inv Z end.
  apply bool_of_bool in BV. subst x. rewrite (long_bool _ _ L BV1). reflexivity.
- destruct b0; try (apply PLAIN; exact H);
  (destruct (is_nought _ _ _ _ a1) eqn:NO; [ | discriminate]; destruct (is_zero a2) eqn:Z2; inv H;
   inv EV; [ | match goal with Z: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Z end | ];
   match goal with Z: eval_expr _ _ _ _ a1 _ |- _ => destruct (nought_ok _ _ Z NO) as [L ->] end;
   match goal with Z: eval_expr _ _ _ _ a2 _ |- _ => destruct (zero_ok _ _ Z Z2) as [I2 ->] end;
   [ match goal with Z: sem_binary_operation _ _ _ _ _ _ _ = _ |- _ => simpl in Z;
       rewrite (same_nought _ _ _ _ L I2 Z) in BV; apply bool_of_bool in BV; exact BV end
   | match goal with Z: any_answer _ _ _ _ _ _ |- _ => destruct Z as [[[] | []] _] end ]).
Qed.

Lemma test_value_ok: forall a v, eval_expr ge e le m a v -> is_val vargs b o e (test_value (prog_comp_env p) ft (declared f) st a) v.
Proof.
  intros * EV.
  assert (KN: forall ty y, is_int ty = true -> v = Val.of_bool y -> typeof a = ty ->
    is_val vargs b o e (match holds (prog_comp_env p) ft (declared f) st a with Some true => Yes | Some false => No | None => Unk end) v).
  { intros ty y IT -> TY. destruct (holds _ _ _ st a) as [z | ] eqn:HO; [ | exact Logic.I].
    assert (y = z).
    { eapply holds_ok; [exact EV | | exact HO]. rewrite TY. destruct ty; try discriminate IT. unfold bool_val; simpl.
      destruct i, y; reflexivity. }
    subst y. destruct z; reflexivity. }
  assert (CMP: forall c v1 t1 v2 t2 m1 w, sem_cmp c v1 t1 v2 t2 m1 = Some w -> exists y, w = Val.of_bool y).
  { assert (OM: forall x w, option_map Val.of_bool x = Some w -> exists y, w = Val.of_bool y)
      by (intros [y | ] w0 H; inv H; eauto).
    unfold sem_cmp, cmp_ptr; intros * H. change Archi.ptr64 with true in H. cbv iota beta zeta in H.
    destruct (classify_cmp t1 t2);
    try (eapply OM; exact H);
    try (destruct v2; try discriminate; eapply OM; exact H);
    try (destruct v1; try discriminate; eapply OM; exact H).
    unfold sem_binarith in H. destruct (sem_cast v1 _ _ _); [ | discriminate]. destruct (sem_cast v2 _ _ _); [ | discriminate].
    destruct (classify_binarith _ _); destruct v0, v3; try discriminate; inv H; eauto. }
  destruct a; try exact Logic.I; simpl.
- destruct u; try exact Logic.I. destruct (is_int t) eqn:IT; [ | exact Logic.I].
  assert (X: exists y, v = Val.of_bool y).
  { inv EV; [ | match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
    match goal with X: sem_unary_operation _ _ _ _ = _ |- _ => simpl in X; unfold sem_notbool in X;
      destruct (bool_val _ _ _); inv X; eauto end. }
  destruct X as (y & X). exact (KN t y IT X eq_refl).
- assert (X: b0 = Oeq \/ b0 = One -> exists y, v = Val.of_bool y).
  { intros CC. inv EV; try (match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end).
    { destruct CC as [-> | ->]; match goal with X: sem_binary_operation _ _ _ _ _ _ _ = _ |- _ => simpl in X; eapply CMP; exact X end. }
    match goal with X: any_answer _ _ _ _ _ _ |- _ => destruct X as [_ [X _]]; destruct CC as [-> | ->];
      destruct X as [-> | (-> & _)]; [exists false | exists true | exists true | exists false]; reflexivity end. }
  destruct b0; try exact Logic.I; (destruct (is_int t) eqn:IT; [ | exact Logic.I]); destruct X as (y & X); auto;
  exact (KN t y IT X eq_refl).
Qed.

Lemma value_ok': forall a v, eval_expr ge e le m a v -> is_val vargs b o e (value (prog_comp_env p) ft (declared f) st a) v.
Proof.
  intros * EV. pose proof (see_ok _ _ EV) as V. unfold value. destruct (look _ _ _ st false a) eqn:SE; try exact V.
  destruct a; try (apply test_value_ok; exact EV).
  destruct (is_int (typeof a) && is_int t) eqn:IT; [ | exact Logic.I]. apply andb_true_iff in IT. destruct IT as [I1 I2].
  inv EV; [ | match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
  match goal with X: eval_expr _ _ _ _ a _ |- _ => pose proof (test_value_ok _ _ X) as W end.
  assert (Y: test_value (prog_comp_env p) ft (declared f) st a = Yes \/ test_value (prog_comp_env p) ft (declared f) st a = No
             \/ test_value (prog_comp_env p) ft (declared f) st a = Unk).
  { destruct a; simpl; auto; [destruct u | destruct b0]; auto; (destruct (is_int t0); [ | auto]); destruct (holds _ _ _ _ _) as [[] | ]; auto. }
  destruct Y as [Y | [Y | Y]]; rewrite Y in W |- *; [ | | exact Logic.I]; simpl in W; subst.
- simpl. match goal with X: sem_cast _ _ _ _ = Some _ |- _ => eapply cast_one in X; [exact X | exact I1 | exact I2] end.
- simpl. match goal with X: sem_cast _ _ _ _ = Some _ |- _ => eapply cast_no in X; [exact X | exact I1 | exact I2] end.
Qed.

End LOOK.

(** One private variable. *)

Lemma one_var: forall J le m x bx ty, sane J le m -> e!x = Some (bx, ty) -> priv x = true ->
  let B1 := fun b1 => proj_sumbool (eq_block b1 bx) in
  world ge B1 J m /\ env_ok B1 J m (Pos.eqb x) e /\ temps_ok B1 J m nobody le.
Proof.
  intros * [W E T _] X P B1.
  assert (SUB: forall b1, B1 b1 = true -> owned b1 = true).
  { unfold B1; intros b1 H. apply proj_sumbool_true in H. subst. apply owned_iff; eauto. }
  assert (OFF: forall b1, owned b1 = false -> B1 b1 = false).
  { intros b1 H. destruct (B1 b1) eqn:Z; auto. rewrite SUB in H by auto. discriminate. }
  split; [ | split].
- destruct W. constructor; auto.
  + intros b' b1 I. destruct (w_mem _ _ I) as [? | (? & ? & ?)]; auto.
  + intros id b1 F. destruct (w_globals _ _ F) as (? & ? & ?); auto.
- intros y b1 t Y. destruct (E _ _ _ Y) as (? & ? & _). split; auto. split; auto.
  unfold B1; intros H1. apply proj_sumbool_true in H1. subst b1. apply Pos.eqb_eq. eauto.
- intros y v Y b1 o1 V. destruct (T _ _ Y _ _ V) as (? & ? & H1). split; auto.
Qed.

(** Keeping what is known of variables that did not change. *)

Lemma retain_ok: forall st st' le le' m m' keep, true_in vargs m b o e st le m -> true_in vargs m b o e st' le' m' ->
  (forall x bx ty, keep x = true -> e!x = Some (bx, ty) ->
     forall c z w, Mem.load c m bx z = Some w -> Mem.load c m' bx z = Some w) ->
  true_in vargs m b o e (retain (cells st) keep st') le' m'.
Proof.
  intros * T T' H. destruct T'. constructor; auto; simpl; [ | intros c []]. intros c I. apply in_app_iff in I.
  destruct I as [I | I]; auto. apply filter_In in I. destruct I as [I KP].
  destruct c as [x d | ]; [ | discriminate]. apply andb_true_iff in KP. destruct KP as [KP _].
  destruct (Promises.t_cells _ _ _ _ _ _ _ _ T _ I) as (v & A & L). exists v; split; auto.
  destruct A as (bx & ty & X & ->). unfold Mem.loadv in *. destruct (zle _ _); [ | discriminate].
  eapply H; eauto.
Qed.

(** *** Assignment *)

Lemma assign_sane: forall J le m a1 a2 loc ofs bf v2 v m', sane J le m ->
  mind true quiet (declared f) nobody priv (Sassign a1 a2) = true ->
  eval_lvalue ge e le m a1 loc ofs bf -> eval_expr ge e le m a2 v2 ->
  sem_cast v2 (typeof a2) (typeof a1) m = Some v -> assign_loc ge (typeof a1) m loc ofs bf v m' ->
  sane J le m'.
Proof.
  intros * [W E T GI] M EL EV CA AS. destruct (eval_hot _ _ _ _ _ _ _ _ W T E) as [HE HL].
  destruct (HL _ _ _ _ EL) as [A _]. destruct (A _ _ eq_refl) as (_ & NJ & _).
  assert (VA: forall b1, Mem.valid_block m b1 -> Mem.valid_block m' b1).
  { unfold Mem.valid_block. rewrite (proj2 (Provenance.assign_perm _ _ _ _ _ _ _ _ AS)). auto. }
  assert (G: grows J m J m') by (apply grows_same; exact VA).
  constructor; [ | eapply grown_env; eauto | eapply grown_temps; eauto | eapply given_grows; eauto].
  eapply assign_world; eauto. eapply value_ok_cast; [ | eauto]. eapply value_ok_more; [eauto | ].
  intros H. simpl in M. rewrite H, orb_false_r, andb_true_r in M. exact M.
Qed.

(** An assignment that starts after the first eight bytes of a structure. *)

Lemma assign_aside: forall ty m loc ofs d v m' v0, assign_loc ge ty m loc (Ptrofs.add ofs (Ptrofs.repr d)) Full v m' ->
  size_chunk Mptr <= d -> d + sizeof ge ty <= Ptrofs.modulus ->
  Mem.loadv Mptr m (Vptr loc ofs) = Some v0 -> Mem.loadv Mptr m' (Vptr loc ofs) = Some v0.
Proof.
  intros * AS D1 D2 L. unfold Mem.loadv in *. destruct (zle _ _) as [FIT | ]; [ | discriminate].
  pose proof (sizeof_pos ge ty) as SP. pose proof (Ptrofs.unsigned_range ofs) as R.
  change (size_chunk Mptr) with 8 in *.
  assert (OFF: forall w, 0 < w <= sizeof ge ty ->
    Ptrofs.unsigned (Ptrofs.add ofs (Ptrofs.repr d)) + w <= Ptrofs.unsigned ofs
    \/ Ptrofs.unsigned ofs + 8 <= Ptrofs.unsigned (Ptrofs.add ofs (Ptrofs.repr d))).
  { intros w W. unfold Ptrofs.add. rewrite Ptrofs.unsigned_repr_eq.
    rewrite (Ptrofs.unsigned_repr_eq d), (Z.mod_small d) by lia.
    destruct (zlt (Ptrofs.unsigned ofs + d) Ptrofs.modulus).
    - right. rewrite Z.mod_small by lia. lia.
    - left. replace (Ptrofs.unsigned ofs + d) with ((Ptrofs.unsigned ofs + d - Ptrofs.modulus) + 1 * Ptrofs.modulus) by lia.
      rewrite Z_mod_plus_full, Z.mod_small by lia. lia. }
  inv AS.
- match goal with X: Mem.storev _ _ _ _ = _ |- _ => unfold Mem.storev in X;
    destruct (zle _ _); [ | discriminate X]; rename X into ST end.
  match goal with X: access_mode ty = By_value ?c |- _ => rename c into ch; pose proof (by_value_size ge _ _ X) as SZ end.
  rewrite <- L. eapply Mem.load_store_other; eauto. right. change (size_chunk Mptr) with 8.
  pose proof (size_chunk_pos ch). destruct (OFF (size_chunk ch)); [lia | right | left]; lia.
- match goal with X: Mem.storebytes _ _ _ _ = _ |- _ => rename X into ST end.
  match goal with X: Mem.loadbytes _ _ _ _ = _ |- _ => pose proof (Mem.loadbytes_length _ _ _ _ _ X) as LEN end.
  destruct (zeq (sizeof ge ty) 0) as [Z0 | NZ].
  + rewrite Z0 in LEN. destruct bytes; [ | discriminate LEN].
    rewrite <- L. eapply Mem.load_storebytes_other; eauto. right. simpl.
    change (size_chunk Mptr) with 8.
    destruct (zle (Ptrofs.unsigned (Ptrofs.add ofs (Ptrofs.repr d))) (Ptrofs.unsigned ofs)); [right; lia | left].
    unfold Ptrofs.add in *. rewrite Ptrofs.unsigned_repr_eq in *.
    rewrite (Ptrofs.unsigned_repr_eq d) in *. destruct (zeq d Ptrofs.modulus) as [-> | ].
    * exfalso. rewrite Z.mod_same, Z.add_0_r, Z.mod_small in * by lia. lia.
    * rewrite (Z.mod_small d) in * by lia. destruct (zlt (Ptrofs.unsigned ofs + d) Ptrofs.modulus).
      { rewrite Z.mod_small in * by lia. lia. }
      { exfalso. replace (Ptrofs.unsigned ofs + d) with ((Ptrofs.unsigned ofs + d - Ptrofs.modulus) + 1 * Ptrofs.modulus) in * by lia.
        rewrite Z_mod_plus_full, Z.mod_small in * by lia. lia. }
  + rewrite <- L. eapply Mem.load_storebytes_other; eauto. right. rewrite LEN, Z2Nat.id by lia.
    change (size_chunk Mptr) with 8. destruct (OFF (sizeof ge ty)); [lia | right | left]; lia.
Qed.

Lemma aside_ok: forall st le m a1 loc ofs bf v m' c, given m -> true_in vargs m b o e st le m ->
  eval_lvalue ge e le m a1 loc ofs bf -> assign_loc ge (typeof a1) m loc ofs bf v m' ->
  In c (aside (prog_comp_env p) ft (declared f) a1 st) ->
  exists a, at_cell vargs e c a /\ Mem.loadv Mptr m' a = Some (Vptr b o).
Proof.
  unfold aside; intros * G T EL AS I. destruct a1; try contradiction.
  destruct (typeof a1) eqn:TY; try contradiction.
  destruct (look _ _ _ st true a1) as [ | c1 | | | | ] eqn:LK; try contradiction.
  destruct ((prog_comp_env p)!i0) as [co | ] eqn:CO; [ | contradiction].
  destruct (field_offset _ i _) as [[d [ | ]] | ] eqn:FO; try contradiction.
  destruct (zle _ d) as [D1 | ]; [ | contradiction]. destruct (zle _ Ptrofs.modulus) as [D2 | ]; [ | contradiction].
  destruct (has_cell st c1) eqn:HC; [ | contradiction]. destruct I as [<- | []].
  apply has_cell_in in HC. destruct (Promises.t_cells _ _ _ _ _ _ _ _ T _ HC) as (v0 & A & L). exists v0; split; auto.
  inv EL; match goal with X: typeof a1 = _ |- _ => rewrite TY in X end; try discriminate.
  match goal with X: Tstruct _ _ = Tstruct _ _ |- _ => inv X end.
  match goal with X: eval_expr _ _ _ _ a1 _ |- _ => pose proof (see_struct _ _ _ G T _ _ _ _ X TY) as V end.
  rewrite LK in V. simpl in V. rewrite (at_cell_fun _ _ _ _ _ A V) in *.
  change (genv_cenv ge) with (prog_comp_env p) in *.
  match goal with X: (prog_comp_env p)!_ = Some ?c2 |- _ => assert (c2 = co) by congruence; subst c2 end.
  match goal with X: field_offset _ _ _ = OK (?d1, ?bf1) |- _ => assert (d1 = d /\ bf1 = Full) as [-> ->] by (split; congruence) end.
  eapply assign_aside; eauto.
Qed.

Lemma assign_knows: forall st J le m a1 a2 loc ofs bf v2 v m', sane J le m -> knows st le m ->
  eval_lvalue ge e le m a1 loc ofs bf -> eval_expr ge e le m a2 v2 ->
  sem_cast v2 (typeof a2) (typeof a1) m = Some v -> assign_loc ge (typeof a1) m loc ofs bf v m' ->
  knows (assign (prog_comp_env p) ft (declared f) priv a1 a2 st) le m'.
Proof.
  intros * SA [VB T] EL EV CA AS. pose proof (s_given _ _ _ SA) as G. split.
{ unfold Mem.valid_block. rewrite (proj2 (Provenance.assign_perm _ _ _ _ _ _ _ _ AS)). auto. }
  apply rebase with (m0 := m).
  assert (R: true_in vargs m b o e (retain (cells st) (fun x => priv x && negb (mentions x true a1))
                (store (prog_comp_env p) (target ft) (declared f) st a1 a2)) le m').
  { eapply retain_ok; [exact T | | ].
    - eapply store_ok with (N := N); eauto using no_needs.
    - intros x bx ty KP X c z w L. apply andb_true_iff in KP. destruct KP as [P NM].
      destruct (one_var _ _ _ _ _ _ SA X P) as (W1 & E1 & T1).
      destruct (eval_hot _ _ _ _ _ _ _ _ W1 T1 E1) as [_ HL].
      destruct (HL _ _ _ _ EL) as [A _]. destruct (A _ _ eq_refl) as (_ & _ & H).
      eapply same_load with (B := fun b1 => proj_sumbool (eq_block b1 bx)); [ | | exact L].
      1: { eapply assign_other; [exact AS | ]. apply not_true_iff_false. intros Z.
        unfold mentions in NM. rewrite (H Z) in NM. discriminate. }
      destruct (eq_block bx bx); auto. }
  destruct R as [R1 R2 R3 R4 R5]. constructor; auto. unfold assign. simpl cells.
  intros c I. apply in_app_iff in I. destruct I as [I | I]; [eapply aside_ok; eauto | apply R2; exact I].
Qed.

Lemma early_older: forall st le m m', early st le m -> older m m' -> early st le m'.
Proof.
  intros * ([C C'] & G & T) [O _]. split; auto. split; auto. destruct T. constructor; auto.
- rewrite C. contradiction.
- rewrite G. discriminate.
- eauto.
- rewrite C'. contradiction.
Qed.

(** *** Calls *)

Lemma set_opt_temps: forall B J m X le optid v, temps_ok B J m X le -> value_ok B J m false v ->
  temps_ok B J m X (set_opttemp optid v le).
Proof.
  intros. destruct optid; simpl; auto. apply set_temps; auto. eapply value_ok_more; eauto. discriminate.
Qed.

Section CALL.

Variables (J: block -> bool) (le: temp_env) (m: mem) (optid: option ident) (a: expr) (al: list expr).
Variables (tys tl: list type) (args: list val) (vf: val) (fd: fundef) (n: nat) (k: cont) (v: val) (m1: mem).
Hypothesis SA: sane J le m.
Hypothesis EF: eval_expr ge e le m a vf.
Hypothesis EL: eval_exprlist ge e le m al tl args.
Hypothesis TL: extends tys tl.
Hypothesis FF: Genv.find_funct ge vf = Some fd.
Hypothesis KK: is_call_cont k.
Hypothesis R: runs ge k n (Callstate fd args k m) (Returnstate v k m1).

Lemma call_sane: args_mind quiet (declared f) nobody priv a O al = true ->
  exists J', sane J' (set_opttemp optid v le) m1.
Proof.
  intros M. destruct SA as [W E T G].
  destruct (args_hot true p quiet QUIET owned true _ _ _ _ _ _ _ _ _ _ _ _ _ eq_refl W NAMES E T M EF EL FF) as (h & H1 & H2).
  destruct (call_reach true p quiet QUIET owned true k KK _ _ _ _ _ _ _ _ W H1 H2 R) as (J' & GR & W' & V' & _).
  exists J'. constructor; auto. eapply grown_env; eauto. apply set_opt_temps; auto. eapply grown_temps; eauto.
  eapply given_grows; eauto. exact (proj1 (older_runs _ _ _ _ _ R)).
Qed.

Lemma call_knows: forall st, knows st le m -> (n <= N)%nat ->
  knows (after_call (prog_comp_env p) facts ft (declared f) priv optid a al tys st) (set_opttemp optid v le) m1.
Proof.
  intros st [VB T] LN. pose proof (s_given _ _ _ SA) as G. pose proof (older_runs _ _ _ _ _ R) as [OV _]. simpl in OV. split; auto.
  apply rebase with (m0 := m). eapply retain_ok; [exact T | | ].
- eapply call_ok with (N := N); eauto using no_needs.
- intros x bx ty KP X c z w L. apply andb_true_iff in KP. destruct KP as [P NM].
  destruct (one_var _ _ _ _ _ _ SA X P) as (W1 & E1 & T1).
  pose proof (fun A H => call_reach true p quiet QUIET _ false k KK _ _ _ _ _ _ _ (fun _ => false) W1 A H R) as CR.
  destruct CR as (J' & _ & _ & _ & SM).
  + intros j w1 NA. destruct (args_ok p _ _ _ _ _ _ _ W1 E1 T1 _ _ _ EL _ _ NA) as (a1 & N1 & Z).
    eapply value_ok_more; [exact Z | ]. intros H. exfalso.
    assert (Y: existsb (mentions x false) al = true)
      by (apply existsb_exists; exists a1; split; [eapply nth_error_In; eauto | exact H]).
    rewrite Y in NM. discriminate.
  + left; auto.
  + eapply same_load with (B := fun b1 => proj_sumbool (eq_block b1 bx)); [apply SM; left; reflexivity | | exact L]. destruct (eq_block bx bx); auto.
Qed.

(** The temporaries when the call returns. *)

Lemma result_ok: forall st a0 c g, true_in vargs m b o e st le m -> is_val vargs b o e a0 v ->
  (forall c0, In c0 c -> exists w, at_cell vargs e c0 w /\ Mem.loadv Mptr m1 w = Some (Vptr b o)) ->
  (g = true -> freed m1 b o) ->
  true_in vargs m1 b o e (mk_know (result st optid a0) c g) (set_opttemp optid v le) m1.
Proof.
  intros * T V C G. pose proof (older_runs _ _ _ _ _ R) as [OV _]. simpl in OV. destruct T. constructor; auto.
- intros x w. unfold get, result; simpl. destruct optid as [y | ]; simpl; [ | apply t_tmp].
  rewrite !PTree.gsspec. destruct (peq x y); [intros X; inv X; exact V | apply t_tmp].
- intros. apply OV. eauto.
- intros c0 [].
Qed.

(** The callee gets what its fate is about. *)

Lemma fits_ok: forall st q, true_in vargs m b o e st le m -> fits (prog_comp_env p) ft (declared f) st al tys q = true ->
  expected q args m.
Proof.
  intros * T F. pose proof (s_given _ _ _ SA) as G. unfold fits in F. apply andb_true_iff in F. destruct F as [F1 F2]. split.
- intros j I. rewrite forallb_forall in F1. specialize (F1 _ I). unfold null_arg in F1.
  destruct (nth_error al j) as [a1 | ] eqn:A1; [ | discriminate]. destruct (nth_error tys j) as [ty | ] eqn:TY; [ | discriminate].
  destruct (nth_args p e _ _ _ _ _ EL _ _ _ A1 (TL _ _ TY)) as (w & w' & E1 & C & NA). rewrite NA. f_equal.
  apply orb_true_iff in F1. destruct F1 as [F1 | F1].
  + apply andb_true_iff in F1. destruct F1 as [Z F1]. destruct (zero_ok _ _ _ _ E1 Z) as [IT ->].
    destruct (typeof a1); try discriminate IT.
    destruct ty as [ | | [] | | | | | | ]; try discriminate F1; unfold sem_cast in C; simpl in C; change Archi.ptr64 with true in C;
    destruct i, s; simpl in C; inv C; reflexivity.
  + apply andb_true_iff in F1. destruct F1 as [F1 NU]. apply proj_sumbool_true in NU.
    pose proof (see_ok _ _ _ G T _ _ E1) as V. rewrite NU in V. simpl in V. subst w.
    apply orb_true_iff in F1. destruct F1 as [F1 | F1]; [exact (plain_cast_same _ _ _ _ _ F1 C) | ].
    apply andb_true_iff in F1. destruct F1 as [L1 L2]. destruct (typeof a1); try discriminate L1. destruct ty; try discriminate L2.
    unfold sem_cast in C; simpl in C; inv C; reflexivity.
- intros n0 I. rewrite I in F2. destruct (place _ _ _ st al tys n0) as [c | ] eqn:PL; [ | discriminate]. unfold place in PL.
  destruct (arg_ok p (target ft) f vargs m b o e N NAMES G (no_needs _) _ _ _ _ _ _ _ n0 T EL TL) as (w & NA & V).
  { intros X. rewrite X in PL. discriminate. }
  destruct (writable_ok _ _ _ _ _ _ G _ _ _ _ _ _ T PL V) as (_ & b1 & o1 & -> & VV). eauto.
Qed.

(** The block was made during the call. *)

Lemma born_ok: forall st q, true_in vargs m b o e st le m -> Mem.valid_block m1 b ->
  fits (prog_comp_env p) ft (declared f) st al tys q = true -> outcome q args v m1 b o ->
  freed m1 b o \/ some (born (prog_comp_env p) ft (declared f) st optid al tys q) (set_opttemp optid v le) m1.
Proof.
  intros * T VB F OC. pose proof (s_given _ _ _ SA) as G. destruct OC as [OC | [[O V] | (n0 & w & I & NA & L)]]; auto; right; unfold born.
- rewrite O. eexists; split; [left; reflexivity | ]. split; auto. apply result_ok; auto; try discriminate. contradiction.
- rewrite I. unfold fits in F. apply andb_true_iff in F. destruct F as [_ F]. rewrite I in F.
  destruct (place _ _ _ st al tys n0) as [c | ] eqn:PL; [ | discriminate]. unfold place in PL.
  eexists; split; [apply in_app_iff; right; left; reflexivity | ]. split; auto.
  destruct (arg_ok p (target ft) f vargs m b o e N NAMES G (no_needs _) _ _ _ _ _ _ _ n0 T EL TL) as (w1 & NA1 & V).
  { intros X. rewrite X in PL. discriminate. }
  destruct (writable_ok _ _ _ _ _ _ G _ _ _ _ _ _ T PL V) as (AE & _). rewrite AE in V.
  assert (w1 = w) by congruence. subst w1.
  apply result_ok; auto; try discriminate; [exact Logic.I | ]. intros c0 [<- | []]. exists w; auto.
Qed.

(** It was not. *)

Lemma early_call: forall st, early st le m -> early (mk_know (result st optid Unk) nil false) (set_opttemp optid v le) m1.
Proof. intros st (_ & _ & T). split; auto. split; auto. apply result_ok; auto; try discriminate; [exact Logic.I | contradiction]. Qed.

End CALL.

Lemma leaves_ok: forall le m a vf fd q tys res cc, In q (leaves left (calm_in p left) (declared f) a) ->
  eval_expr ge e le m a vf -> Genv.find_funct ge vf = Some fd ->
  classify_fun (typeof a) = fun_case_f tys res cc -> type_of_fundef fd = Tfunction tys res cc ->
  settled ge N fd q.
Proof.
  intros * LV EV FF CF TF.
  assert (OTHER: In q (match classify_fun (typeof a) with
         | fun_case_f tys res cc => if calm_in p left (Tfunction tys res cc) then best :: nil else nil
         | _ => nil end) -> settled ge N fd q).
  { rewrite CF, <- TF. destruct (calm_in _ _ _) eqn:C; intros H; [destruct H as [<- | []]; eauto | contradiction]. }
  destruct a; try (apply OTHER; exact LV). destruct t; try (apply OTHER; exact LV). simpl in LV.
  destruct (declared f i) eqn:D; [contradiction | ].
  inv EV. match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end.
- assert (declared f i = true) by (apply NAMES; congruence). congruence.
- match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end; try discriminate.
  simpl in FF. destruct (Ptrofs.eq_dec _ _); [ | discriminate]. eapply LEFT; eauto.
Qed.

(** *** When the function returns *)

Lemma delivered_ok: forall st le m m' v, given m -> true_in vargs m b o e st le m -> delivered ft st = true ->
  Mem.free_list m (blocks_of_env ge e) = Some m' -> outcome ft vargs v m' b o.
Proof.
  unfold delivered; intros * G T D FL. assert (I: exists n, into ft = Some n) by (destruct (into ft); [eauto | discriminate]).
  destruct I as (n & I). rewrite I in D. apply has_cell_in in D. destruct (Promises.t_cells _ _ _ _ _ _ _ _ T _ D) as (w & A & L). apply at_first in A.
  right; right. exists n, w. split; auto. split; auto.
  destruct (G n) as (b1 & o1 & NA & _); [apply known_into; auto | ].
  assert (w = Vptr b1 o1) by congruence. subst w. unfold Mem.loadv in *. destruct (zle _ _); [ | discriminate].
  eapply load_after_free_list; eauto. intros lo hi IN. unfold blocks_of_env in IN. apply in_map_iff in IN.
  destruct IN as ([x [b2 ty]] & E1 & IN). apply PTree.elements_complete in IN. unfold block_of_binding in E1. inv E1.
  eapply APART; eauto.
Qed.

(** *** Statements

  Before the block is made, [seen] is [false]; then it is followed. *)

Definition going (seen: bool) (n: nat) (s s': state) : Prop :=
  if seen then runs ge K n s s' else makes ge b o K n s s'.

Definition aim (v: val) (m': mem) : Prop := outcome ft vargs v m' b o.

Definition good (n: nat) (l: flow) (s: statement) (k: cont) : Prop :=
  forall seen i J le m v m', (i <= n)%nat -> sane J le m -> stands seen l le m ->
    going seen i (State f s k e le m) (Returnstate v K m') -> aim v m'.

Lemma going_step: forall seen n s k le m v m',
  going seen n (State f s k e le m) (Returnstate v K m') ->
  exists n' t s2, n = S n' /\ loose_step ge (State f s k e le m) t s2 /\ going seen n' s2 (Returnstate v K m').
Proof. intros * G. destruct seen; simpl in *; inv G; try contradiction; eauto 8. Qed.

Lemma going_returned: forall seen n v m v' m', going seen n (Returnstate v K m) (Returnstate v' K m') ->
  seen = true /\ v = v' /\ m = m'.
Proof.
  intros * G. destruct seen; simpl in G; [ | exfalso; eapply makes_returned; eauto].
  apply runs_returned in G. inv G. auto.
Qed.

Lemma good_some: forall n l l' s k, good n l s k -> (forall seen le m, stands seen l' le m -> stands seen l le m) -> good n l' s k.
Proof. intros * G H seen i J le m v m' LI SA M. eapply G; eauto. Qed.

Lemma settle_found: forall turn n I0 r, settle n turn I0 = Some r ->
  exists I out back, turn I = Some (out, back) /\ r = ways_out out nowhere nowhere
    /\ (forall seen le m, stands seen back le m -> stands seen I le m) /\ (forall seen le m, stands seen I0 le m -> stands seen I le m).
Proof.
  induction n; intros I0 r R; simpl in R; destruct (turn I0) as [[out again] | ] eqn:TU; try discriminate;
  destruct (covers again I0) eqn:CO; try discriminate;
  try (inv R; exists I0, out, again; split; [exact TU | split; [reflexivity | split; [ | auto]]];
       intros; eapply covers_stands; eauto; fail).
  destruct (IHn _ _ R) as (I & out1 & back & A & B & C & D). exists I, out1, back.
  split; [exact A | split; [exact B | split; [exact C | ]]]. intros. apply D. apply join_r; auto.
Qed.

Local Arguments settle : simpl never.

Local Notation follow := (follow (prog_comp_env p) facts left (calm_in p left) ft (fn_return f) (declared f) priv).
Local Notation careful := (mind true quiet (declared f) nobody priv).

Ltac first G :=
  apply going_step in G; destruct G as (?i & ?t & ?s & -> & ?ST & G);
  match goal with X: loose_step _ _ _ _ |- _ => inv_loose X end;
  try (exfalso; exact KC);
  try match goal with X: is_call_cont (_ _) |- _ => exact (False_ind _ X)
                 | X: is_call_cont (_ _ _) |- _ => exact (False_ind _ X)
                 | X: is_call_cont (_ _ _ _) |- _ => exact (False_ind _ X) end;
  try match goal with X: _ = Sskip \/ _ |- _ => destruct X; try discriminate end;
  try match goal with X: _ = Sbreak \/ _ |- _ => destruct X; try discriminate end.

Definition fine (s: statement) : Prop := forall n k l r, (n <= N)%nat -> follow s l = Some r -> careful s = true ->
  over K k -> call_cont k = K ->
  good n (wn r) Sskip k -> good n (wb r) Sbreak k -> good n (wc r) Scontinue k ->
  good n l s k.

Lemma fine_seq: forall s1 s2, fine s1 -> fine s2 -> fine (Ssequence s1 s2).
Proof.
  unfold fine; intros s1 s2 IHs1 IHs2 n k fl r LN EX CM OV CC G1 G2 G3; simpl in EX.
  simpl in CM. apply andb_true_iff in CM. destruct CM as [CM1 CM2].
  destruct (follow s1 fl) as [r1 | ] eqn:E1; [ | discriminate].
  destruct (follow s2 (wn r1)) as [r2 | ] eqn:E2; inv EX. simpl in *.
  intros seen j J le m v m' LJ SA M G. first G.
  eapply (IHs1 n) with (k := Kseq s2 k); [auto | exact E1 | exact CM1 | constructor; auto | auto | | | | | exact SA | exact M | exact G]; [ | | | lia].
  + intros seen1 j1 J1 le1 m1 v1 m2 L1 SA1 M1 H1. first H1.
    eapply (IHs2 n) with (k := k); [auto | exact E2 | exact CM2 | auto | auto | exact G1 | | | | exact SA1 | exact M1 | exact H1]; [ | | lia].
    eapply good_some; [exact G2 | intros; apply join_r; auto].
    eapply good_some; [exact G3 | intros; apply join_r; auto].
  + intros seen1 j1 J1 le1 m1 v1 m2 L1 SA1 M1 H1. first H1.
    eapply G2; [ | exact SA1 | apply join_l; exact M1 | exact H1]. lia.
  + intros seen1 j1 J1 le1 m1 v1 m2 L1 SA1 M1 H1. first H1.
    eapply G3; [ | exact SA1 | apply join_l; exact M1 | exact H1]. lia.
Qed.

Lemma fine_chosen: forall z sl, every fine sl -> fine (seq_of_labeled_statement (select_switch z sl)).
Proof.
  intros. apply select_switch_all; auto using fine_seq.
  unfold fine; intros n k fl r LN EX CM OV CC G1 G2 G3. inv EX. exact G1.
Qed.

Lemma stands_part: forall r1 r, part_of joined r1 r -> forall seen le m,
  (stands seen (wn r1) le m -> stands seen (wn r) le m) /\ (stands seen (wb r1) le m -> stands seen (wb r) le m)
  /\ (stands seen (wc r1) le m -> stands seen (wc r) le m).
Proof.
  induction 1; intros seen le m; [auto | | ]; destruct (IHpart_of seen le m) as (A & B & C); unfold joined; simpl;
  auto 6 using join_l, join_r.
Qed.

Lemma when_ok: forall seen l a v x le m, given m -> stands seen l le m -> eval_expr ge e le m a v ->
  bool_val v (typeof a) m = Some x -> stands seen (when (prog_comp_env p) ft (declared f) a x l) le m.
Proof.
  intros * G H EV BV.
  assert (C: forall st, true_in vargs m b o e st le m -> can_be (prog_comp_env p) ft (declared f) a x st = true).
  { intros st T. unfold can_be. destruct (holds _ _ _ st a) as [y | ] eqn:HO; auto.
    rewrite (holds_ok _ _ _ G T _ _ _ _ EV BV HO). destruct y; auto. }
  destruct seen; simpl in *.
- destruct H as (st & I & V & T). exists st. split; [apply filter_In; auto | split; auto].
- destruct H as (st & -> & E). exists st. rewrite C by apply E. auto.
Qed.

Theorem follow_ok: forall s, fine s.
Proof.
  induction s using statement_deep_ind;
  try (apply fine_seq; assumption); unfold fine in *; intros n k fl r LN EX CM OV CC G1 G2 G3; simpl in EX; try discriminate.
- (* skip *) inv EX. exact G1.
- (* assignment *)
  inv EX. intros seen j J le m v m' LJ SA M G. first G.
  eapply (G1 seen) with (J := J); [ | | | exact G]; [lia | eapply assign_sane; eauto | ].
  destruct seen; simpl in *.
  + destruct M as (st & I & KN). eexists. split; [apply in_map_iff; eauto | eapply assign_knows; eauto].
  + destruct M as (st & E & EA). exists st; split; auto. eapply early_older; eauto. eapply older_assign; eauto.
- (* set *)
  inv EX. intros seen j J le m v m' LJ SA M G. first G.
  match goal with X: eval_expr _ _ _ _ _ _ |- _ => rename X into EV end.
  assert (SET: forall st, true_in vargs m b o e st le m ->
    true_in vargs m b o e (mk_know (PTree.set i (value (prog_comp_env p) ft (declared f) st e0) (tmp st)) (cells st) (gone st)) (PTree.set i v0 le) m).
  { intros st T. pose proof (value_ok' _ _ _ (s_given _ _ _ SA) T _ _ EV) as V.
    destruct T. constructor; auto; [ | intros c []]. intros x w. unfold get; simpl. rewrite !PTree.gsspec.
    destruct (peq x i); [ | apply t_tmp]. intros X; inv X. exact V. }
  eapply (G1 seen) with (J := J); [ | | | exact G]; [lia | | ].
  + destruct SA as [W E T GI]. constructor; auto. apply set_temps; auto.
    eapply value_ok_more; [eapply eval_hot; eauto | ]. intros H. simpl in CM. rewrite H in CM. exact CM.
  + destruct seen; simpl in *.
    * destruct M as (st & I & VB & T). eexists. split; [apply in_map_iff; eexists; split; [reflexivity | exact I] | ].
      split; [exact VB | apply SET; exact T].
    * destruct M as (st & E & C & GO & T). rewrite E. eexists; split; [reflexivity | ]. split; [split; [apply C | reflexivity] | split; [exact GO | apply SET; exact T]].
- (* call *)
  destruct (classify_fun (typeof e0)) as [tys tres cc | ] eqn:CF; [ | discriminate].
  intros seen j J le m v m' LJ SA M G. first G.
  match goal with X: classify_fun _ = fun_case_f _ _ _ |- _ => rewrite CF in X; inv X end.
  match goal with X: eval_expr _ _ _ _ _ _ |- _ => rename X into EF end.
  match goal with X: eval_exprlist _ _ _ _ _ _ _ |- _ => rename X into EL end.
  match goal with X: Genv.find_funct _ _ = _ |- _ => rename X into FF end.
  match goal with X: type_of_fundef _ = _ |- _ => rename X into TF end.
  match goal with X: converted_to _ _ _ |- _ => pose proof (converted_extends _ _ _ X) as TLX end.
  match goal with X: runs _ _ _ (Callstate fd ?args _ _) _ |- _ => set (args0 := args) in *
                | X: going _ _ (Callstate fd ?args _ _) _ |- _ => set (args0 := args) in * end.
  set (K1 := Kcall o0 f e le k) in *. assert (KK: is_call_cont K1) by exact Logic.I.
  set (rest := live (map (after_call (prog_comp_env p) facts ft (declared f) priv o0 e0 l tyargs) (made fl))) in *.
  assert (REST: exists pr0 more, wn r = at_flow pr0 (more ++ rest)).
  { destruct (pre fl); [destruct (find _ _); [ | discriminate] | ]; inv EX; simpl; [eauto | exists None, nil; auto]. }
  destruct seen; simpl in G.
  + destruct (runs_split ge K _ _ _ _ G o0 f e le k OV) as (n1 & n2 & v1 & m1 & R1 & R2 & LEN); [constructor | ].
    fold K1 in R1, R2. destruct (call_sane _ _ _ o0 _ _ _ _ _ _ _ _ _ _ SA EF EL FF KK R1 CM) as (J' & SA').
    destruct M as (st & I & KN).
    pose proof (call_knows _ _ _ o0 _ _ _ _ _ _ _ _ _ _ _ SA EF EL TLX FF KK R1 _ KN ltac:(lia)) as KN'.
    destruct (runs_return _ _ _ _ _ _ _ _ _ _ _ _ R2 OV) as (n3 & -> & R3).
    destruct (gone (after_call (prog_comp_env p) facts ft (declared f) priv o0 e0 l tyargs st)) eqn:GO.
    { left. destruct KN' as [VB T]. pose proof (Promises.t_gone _ _ _ _ _ _ _ _ T GO) as FR.
      eapply older_freed; [exact (older_runs _ _ _ _ _ R3) | exact VB | exact FR]. }
    eapply (G1 true) with (J := J'); [ | exact SA' | | exact R3]; [lia | ].
    destruct REST as (pr0 & new0 & ->). eexists. split; [ | exact KN']. simpl. apply in_app_iff. right. apply filter_In. rewrite GO.
    split; auto. apply in_map_iff; eauto.
  + destruct M as (st & E & EA). rewrite E in EX.
    destruct (find _ _) as [q | ] eqn:FI; inv EX. simpl in G1. apply find_some in FI. destruct FI as [LV FT].
    pose proof EA as (_ & _ & T).
    destruct (makes_split ge b o K _ _ _ _ G o0 f e le k OV) as (n1 & n2 & v1 & m1 & LEN & [[R1 R2] | [R1 R2]]); [constructor | | ];
    fold K1 in R1, R2.
    * assert (R0: exists n0, runs ge K1 n0 (Callstate fd args0 K1 m) (Returnstate v1 K1 m1)) by (eapply makes_runs; eauto).
      destruct R0 as (n0 & R0).
      destruct (call_sane _ _ _ o0 _ _ _ _ _ _ _ _ _ _ SA EF EL FF KK R0 CM) as (J' & SA').
      pose proof (makes_valid _ _ _ _ _ _ _ R1) as VB. simpl in VB.
      destruct (runs_return _ _ _ _ _ _ _ _ _ _ _ _ R2 OV) as (n3 & -> & R3).
      assert (X: outcome q args0 v1 m1 b o).
      { eapply (leaves_ok _ _ _ _ _ _ _ _ _ LV EF FF CF TF n1 K1 args0 m v1 m1 J b o); [lia | exact KK | exact R1 | | | ].
        - destruct SA as [W _ _ _]. destruct W. constructor; auto.
          + intros b' b1 I. destruct (w_mem _ _ I) as [? | (? & ? & _)]; auto.
          + intros b1 H; discriminate.
          + intros id b1 F. destruct (w_globals _ _ F) as (? & ? & _); auto.
        - intros a I. apply In_nth_error in I. destruct I as (j1 & NA). destruct SA as [W E1 T1 _].
          destruct (args_ok p _ _ _ _ _ _ _ W E1 T1 _ _ _ EL _ _ NA) as (a1 & _ & Z).
          intros b1 o1 ->. destruct (Z _ _ eq_refl) as (? & ? & _). split; auto.
        - eapply fits_ok; eauto. }
      eapply born_ok with (optid := o0) (le := le) (m := m) in X; eauto. destruct X as [X | (st1 & I & KN)].
      { left. eapply older_freed; [exact (older_runs _ _ _ _ _ R3) | exact VB | exact X]. }
      eapply (G1 true) with (J := J'); [ | exact SA' | | exact R3]; [lia | ].
      exists st1. split; [simpl; apply in_app_iff; left; exact I | exact KN].
    * destruct (call_sane _ _ _ o0 _ _ _ _ _ _ _ _ _ _ SA EF EL FF KK R1 CM) as (J' & SA').
      destruct (makes_return _ _ _ _ _ _ _ _ _ _ _ _ _ R2) as (n3 & -> & R3).
      eapply (G1 false) with (J := J'); [ | exact SA' | | exact R3]; [lia | ].
      eexists. split; [reflexivity | eapply early_call; eauto].
- (* if *)
  simpl in CM. apply andb_true_iff in CM. destruct CM as [CM1 CM2].
  destruct (follow s1 _) as [r1 | ] eqn:E1; [ | discriminate].
  destruct (follow s2 _) as [r2 | ] eqn:E2; inv EX. simpl in *.
  intros seen j J le m v m' LJ SA M G. first G.
  assert (M1: stands seen (when (prog_comp_env p) ft (declared f) e0 b0 fl) le m)
    by (eapply when_ok; eauto; apply SA).
  destruct b0.
  + eapply (IHs1 n) with (k := k); [auto | exact E1 | exact CM1 | auto | auto | | | | | exact SA | exact M1 | exact G]; [ | | | lia];
    (eapply good_some; [eassumption | intros; apply join_l; auto]).
  + eapply (IHs2 n) with (k := k); [auto | exact E2 | exact CM2 | auto | auto | | | | | exact SA | exact M1 | exact G]; [ | | | lia];
    (eapply good_some; [eassumption | intros; apply join_r; auto]).
- (* loop *)
  simpl in CM. apply andb_true_iff in CM. destruct CM as [CM1 CM2].
  destruct (settle_found _ _ _ _ EX) as (I & out & back & TU & -> & BACK & INIT). simpl in *.
  clear EX G2 G3. eapply good_some with (l := I); [ | exact INIT]. clear INIT.
  destruct (follow s1 I) as [r1 | ] eqn:E1; [ | discriminate].
  destruct (follow s2 _) as [r2 | ] eqn:E2; inv TU.
  assert (LOOP: forall n', (n' <= n)%nat -> good n' I (Sloop s1 s2) k); [ | apply LOOP; auto].
  induction n' as [ | n' IHn]; intros LE seen j J le m v m' LJ SA M G; first G; [lia | ].
  assert (SECOND: good n' (join (wn r1) (wc r1)) s2 (Kloop2 s1 s2 k)).
  { eapply IHs2; [lia | exact E2 | exact CM2 | constructor; auto | auto | | | ].
    - intros seen1 j1 J1 le1 m1 v1 m2 L1 SA1 M1 H1. first H1.
      eapply IHn; [lia | | exact SA1 | apply BACK; exact M1 | exact H1]. lia.
    - intros seen1 j1 J1 le1 m1 v1 m2 L1 SA1 M1 H1. first H1.
      eapply G1; [ | exact SA1 | apply join_r; exact M1 | exact H1]. lia.
    - intros seen1 j1 J1 le1 m1 v1 m2 L1 SA1 M1 H1. first H1. }
  eapply (IHs1 n') with (k := Kloop1 s1 s2 k); [lia | exact E1 | exact CM1 | constructor; auto | auto | | | | | exact SA | exact M | exact G]; [ | | | lia].
  + intros seen1 j1 J1 le1 m1 v1 m2 L1 SA1 M1 H1. first H1.
    eapply SECOND; [ | exact SA1 | apply join_l; exact M1 | exact H1]. lia.
  + intros seen1 j1 J1 le1 m1 v1 m2 L1 SA1 M1 H1. first H1.
    eapply G1; [ | exact SA1 | apply join_l; exact M1 | exact H1]. lia.
  + intros seen1 j1 J1 le1 m1 v1 m2 L1 SA1 M1 H1. first H1.
    eapply SECOND; [ | exact SA1 | apply join_r; exact M1 | exact H1]. lia.
- (* break *) inv EX. exact G2.
- (* continue *) inv EX. exact G3.
- (* return *)
  destruct o0 as [a | ]; intros seen j J le m v m' LJ SA M G; first G; rewrite CC in G;
  apply going_returned in G; destruct G as (-> & <- & <-); destruct M as (st & I & VB & T).
  + destruct (forallb _ (made fl)) eqn:FA; [ | discriminate]. rewrite forallb_forall in FA. specialize (FA _ I).
    apply orb_true_iff in FA. destruct FA as [FA | FA]; [eapply delivered_ok; eauto; apply SA | ].
    unfold returned_item in FA. rewrite !andb_true_iff in FA. destruct FA as [[F1 F2] F3].
    apply proj_sumbool_true in F3. right; left. split; auto.
    match goal with X: sem_cast _ _ _ _ = _ |- _ => rewrite (plain_cast_same _ _ _ _ _ F2 X) end.
    match goal with X: eval_expr _ _ _ _ _ _ |- _ => pose proof (see_ok _ _ _ (s_given _ _ _ SA) T _ _ X) as V end.
    rewrite F3 in V. exact V.
  + destruct (forallb _ (made fl)) eqn:FA; [ | discriminate]. rewrite forallb_forall in FA. specialize (FA _ I).
    eapply delivered_ok; eauto. apply SA.
- (* switch *)
  destruct (follow_entries (prog_comp_env p) facts left (calm_in p left) ft (fn_return f) (declared f) priv sl false fl) as [r1 | ] eqn:EE; inv EX. simpl in *.
  intros seen j J le m v m' LJ SA M G. first G.
  match goal with X: sem_switch_arg _ _ = Some ?y |- _ => set (z := y) in *; clearbody z end.
  edestruct follow_entries_ok with (z := z) as (r2 & E2 & PO); [exact EE | ].
  pose proof (fine_chosen z _ H) as FS.
  assert (CM': careful (seq_of_labeled_statement (select_switch z sl)) = true) by (apply mind_chosen; exact CM).
  pose proof (stands_part _ _ PO) as MP.
  eapply (FS n) with (k := Kswitch k); [auto | exact E2 | exact CM' | constructor; auto | auto | | | | | exact SA | exact M | exact G]; [ | | | lia].
  + intros seen1 j1 J1 le1 m1 v1 m2 L1 SA1 M1 H1. first H1.
    eapply G1; [ | exact SA1 | apply join_l; apply (MP seen1 le1 m1); exact M1 | exact H1]. lia.
  + intros seen1 j1 J1 le1 m1 v1 m2 L1 SA1 M1 H1. first H1.
    eapply G1; [ | exact SA1 | apply join_r; apply (MP seen1 le1 m1); exact M1 | exact H1]. lia.
  + intros seen1 j1 J1 le1 m1 v1 m2 L1 SA1 M1 H1. first H1.
    eapply G3; [ | exact SA1 | apply (MP seen1 le1 m1); exact M1 | exact H1]. lia.
Qed.
End BODY.

(** ** One function *)

Lemma alloc_inj: forall ge e m vars e' m', alloc_variables ge e m vars e' m' ->
  (forall x b t, e!x = Some (b, t) -> Mem.valid_block m b) ->
  (forall x y b t1 t2, e!x = Some (b, t1) -> e!y = Some (b, t2) -> x = y) ->
  forall x y b t1 t2, e'!x = Some (b, t1) -> e'!y = Some (b, t2) -> x = y.
Proof.
  induction 1 as [ | e m id ty vars m1 b1 m2 e2 A R IH]; intros V I; auto. apply IH.
- intros x b t. rewrite PTree.gsspec. destruct (peq x id); intros X.
  + inv X. eapply Mem.valid_new_block; eauto.
  + eapply Mem.valid_block_alloc; eauto.
- pose proof (Mem.fresh_block_alloc _ _ _ _ _ A) as FR.
  intros x y b t1 t2. rewrite !PTree.gsspec. destruct (peq x id), (peq y id); intros X Y; subst; auto.
  + inv X. exfalso. eauto.
  + inv Y. exfalso. eauto.
  + eauto.
Qed.

Lemma param_temps_none: forall l i x, param_temps (fun _ => false) i l x = false.
Proof. induction l as [ | [y ty] l]; simpl; intros; auto. Qed.

Lemma enter_ok: forall ft vargs b o e, (forall j, In j (nulls ft) -> nth_error vargs j = Some Vnullptr) ->
  forall params i rest le0 le t, bind_parameter_temps params rest le0 = Some le ->
  (forall j, nth_error rest j = nth_error vargs (i + j)) ->
  (forall x v a, le0!x = Some v -> t!x = Some a -> is_val vargs b o e a v) ->
  (forall x v a, le!x = Some v -> (enter ft i params t)!x = Some a -> is_val vargs b o e a v).
Proof.
  intros * NU. induction params as [ | [x ty] params]; simpl; intros i rest le0 le t B N H.
- destruct rest; inv B. exact H.
- destruct rest as [ | v rest]; [discriminate | ].
  assert (A: nth_error vargs i = Some v) by (rewrite <- (Nat.add_0_r i), <- N; reflexivity).
  eapply IHparams; [exact B | | ].
  + intros j. replace (S i + j)%nat with (i + S j)%nat by lia. rewrite <- N. reflexivity.
  + intros y w a. rewrite !PTree.gsspec. destruct (peq y x); [ | apply H].
    intros X Y. inv X. inv Y. destruct (existsb _ _) eqn:EX; [ | apply at_first; exact A].
    apply existsb_exists in EX. destruct EX as (j & I & E). apply Nat.eqb_eq in E. subst j.
    apply NU in I. simpl. congruence.
Qed.

Theorem body_settles: forall p facts quiet left N f ft, quiet_ok true p quiet ->
  (forall g b1 q, In q (facts g) -> Genv.find_symbol (globalenv p) g = Some b1 ->
     exists fd, Genv.find_funct_ptr (globalenv p) b1 = Some fd /\ kept_for (globalenv p) N fd q) ->
  (forall g b1 fd q, In q (left g) -> Genv.find_symbol (globalenv p) g = Some b1 ->
     Genv.find_funct_ptr (globalenv p) b1 = Some fd -> settled (globalenv p) N fd q) ->
  (forall vf fd, calm_in p left (type_of_fundef fd) = true ->
     Genv.find_funct (globalenv p) vf = Some fd -> settled (globalenv p) N fd best) ->
  body_frees (prog_comp_env p) facts quiet left (calm_in p left) f ft = true ->
  settled (globalenv p) (S N) (Internal f) ft.
Proof.
  intros * Q FA LE CA BF i k args m v m' J b o LI KC M W AR XP. unfold body_frees in BF.
  set (pv := private_vars quiet f) in *. apply andb_true_iff in BF. destruct BF as [B1 B2].
  destruct (follow _ _ _ _ _ _ _ _ _ _) as [r | ] eqn:FO; [ | discriminate].
  inv M; [contradiction | ]. match goal with X: loose_step _ _ _ _ |- _ => inv_loose X end.
  match goal with X: makes _ _ _ _ _ _ _ |- _ => rename X into M end.
  match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end.
  match goal with X: alloc_variables _ _ _ _ _ _ |- _ => rename X into AL end.
  match goal with X: bind_parameter_temps _ _ _ = _ |- _ => rename X into BP end.
  destruct (alloc_vars _ _ _ _ _ _ AL) as (A1 & A2 & A3 & _).
  assert (FR: forall x b1 ty, e!x = Some (b1, ty) -> ~ Mem.valid_block m b1 /\ Mem.valid_block m1 b1).
  { intros x b1 ty X. destruct (A3 _ _ _ X) as [Y | Y]; auto. unfold empty_env in Y.
    rewrite PTree.gempty in Y. discriminate. }
  assert (INJ: forall x y b1 t1 t2, e!x = Some (b1, t1) -> e!y = Some (b1, t2) -> x = y).
  { eapply alloc_inj; eauto; unfold empty_env; intros *; rewrite PTree.gempty; discriminate. }
  assert (NEW: forall b1, Mem.valid_block m b1 -> owned pv e b1 = false).
  { intros b1 V. destruct (owned pv e b1) eqn:O; auto. apply owned_iff in O. destruct O as (x & ty & X & _).
    apply FR in X. tauto. }
  assert (G: grows J m J m1) by (apply grows_same; auto).
  assert (GI: given ft args m1).
  { intros i1 KN. apply known_into in KN. destruct (proj2 XP _ KN) as (b1 & o1 & X & V). exists b1, o1. auto. }
  assert (SA: sane p ft pv args e J le m1).
  { destruct W. constructor.
    - constructor.
      + intros b' b1 I. destruct (w_mem _ _ (A2 _ _ I)) as [? | (? & ? & _)]; auto.
      + auto.
      + intros b1 O. apply owned_iff in O. destruct O as (x & ty & X & _). apply FR in X. split; [tauto | ].
        destruct (J b1) eqn:JJ; auto. apply w_junk in JJ. tauto.
      + intros id b1 F. destruct (w_globals _ _ F) as (? & ? & _); auto.
    - intros x b1 ty X. pose proof (FR _ _ _ X) as [N1 N2]. split; auto. split.
      + destruct (J b1) eqn:JJ; auto. apply w_junk in JJ. tauto.
      + intros O. apply owned_iff in O. destruct O as (y & t & Y & P). replace x with y by eauto. auto.
    - eapply params_ok with (h := fun _ => false) (i := O); [exact BP | | | apply undef_temps].
      + intros x. rewrite param_temps_none. discriminate.
      + intros j w NA b1 o1 ->. apply nth_error_In in NA. destruct (AR _ NA _ _ eq_refl) as (V & JJ & _).
        split; auto. split; auto. rewrite NEW by auto. discriminate.
    - exact GI. }
  assert (APART: forall n b1 o1 x b2 ty, into ft = Some n -> nth_error args n = Some (Vptr b1 o1) ->
    e!x = Some (b2, ty) -> b1 <> b2).
  { intros n0 b1 o1 x b2 ty I1 I2 X <-. destruct (proj2 XP _ I1) as (b3 & o3 & Y & V). apply FR in X.
    assert (b3 = b1) by congruence. subst. tauto. }
  assert (END: forall s, s = Sskip \/ s = Sbreak \/ s = Scontinue -> forall l,
    (s = Sskip -> forallb (delivered ft) (made l) = true) -> good p ft f pv args e k b o N l s k).
  { intros s SK l L seen j J1 le1 m2 v1 m3 LJ SA1 M1 GO.
    apply going_step in GO. destruct GO as (n1 & t1 & s1 & -> & ST & GO).
    destruct SK as [-> | [-> | ->]]; inv_loose ST; try contradiction KC.
    apply going_returned in GO. destruct GO as (-> & <- & <-). destruct M1 as (st & I & V & T).
    specialize (L eq_refl). rewrite forallb_forall in L. eapply delivered_ok with (m := m2); eauto. apply SA1. }
  eapply (follow_ok p facts quiet left ft f pv args e k N b o Q) with (n := N) (k := k) (seen := false);
    [ | exact INJ | exact FA | exact LE | exact CA | exact APART | | exact FO | exact B1 | constructor | apply call_cont_id; auto
      | | | | | exact SA | | exact M]; auto; try lia.
- eapply names_alloc; eauto.
- apply END; auto. discriminate.
- apply END; auto. discriminate.
- eexists. split; [reflexivity | ]. split; auto. split; auto. constructor; simpl; try discriminate; try contradiction; auto.
  + intros x w LE1. unfold get; simpl. destruct ((enter ft O (fn_params f) (PTree.empty aval))!x) eqn:ST; [ | exact Logic.I].
    eapply (enter_ok ft args b o e (proj1 XP)) with (le0 := create_undef_temps (fn_temps f)) (i := O); eauto.
    intros y w0 a1 _ Y. rewrite PTree.gempty in Y. discriminate.
  + intros x b1 ty X. apply FR in X. tauto.
Qed.

(** ** All functions *)

Lemma external_settles: forall ge N ef targs tres cc ft,
  (match ef with EF_malloc => one ft | _ => true end = true) ->
  settled ge N (External ef targs tres cc) ft.
Proof.
  intros * O i k args m v m' J b o _ KC M _ _ _. inv M.
- destruct ef; try contradiction.
  match goal with X: loose_step _ _ _ _ |- _ => inv_loose X end.
  match goal with X: runs _ _ _ _ _ |- _ => apply runs_returned in X; inv X end. right; left. auto.
- match goal with X: loose_step _ _ _ _ |- _ => inv_loose X end.
  exfalso. eapply makes_returned; eauto.
Qed.

Section PROGRAM.

Variables (p: program) (t: PTree.t (list promise)) (quiet: ident -> list nat) (left: fates).
Hypothesis PROMISES: all_ok p t = true.
Hypothesis QUIET: quiet_ok true p quiet.
Variable never: ident -> bool.
Hypothesis NEVER: forall g, never g = true -> Exact.never_calls p g.
Hypothesis FATES: fates_ok p (facts_in t) quiet never left = true.

Lemma named: forall g b1 fd, Genv.find_symbol (globalenv p) g = Some b1 ->
  Genv.find_funct_ptr (globalenv p) b1 = Some fd -> In (g, Gfun fd) (prog_defs p).
Proof.
  intros * F P. change (In (g, Gfun fd) (AST.prog_defs (program_of_program p))).
  apply in_prog_defmap. apply Genv.find_def_symbol. exists b1. split; [exact F | ].
  apply Genv.find_funct_ptr_iff. exact P.
Qed.

Lemma never_makes: forall ge k b o n s s', (forall i r, runs ge k i s r -> ~ calls_malloc r) -> makes ge b o k n s s' -> False.
Proof using.
  intros * H M. induction M; [exact (H O s1 (runs_none _ _ _) H0) | ].
  apply IHM. intros i r R. apply (H (S i)). econstructor; eauto.
Qed.

Theorem all_settled: forall N g fd q, In (g, Gfun fd) (prog_defs p) -> In q (left g) ->
  settled (globalenv p) N fd q.
Proof.
  assert (EACH: forall g fd q, In (g, Gfun fd) (prog_defs p) -> In q (left g) ->
    (never g = true /\ q = best) \/ fate_ok p (facts_in t) quiet left fd q = true).
  { intros * I L. unfold fates_ok in FATES. rewrite forallb_forall in FATES. specialize (FATES _ I).
    simpl in FATES. rewrite forallb_forall in FATES. specialize (FATES _ L). unfold fits_function in FATES.
    apply orb_true_iff in FATES. destruct FATES as [X | X]; auto. apply andb_true_iff in X. destruct X as [X Y].
    apply is_best_eq in Y. auto. }
  induction N as [ | N IH]; intros * I L; destruct (EACH _ _ _ I L) as [[NV _] | OK];
  try (intros i k args m v m' J b o _ KK M W; destruct (never_makes _ _ _ _ _ _ _ (fun i r => NEVER _ NV _ I _ KK _ _ i r (fun x b1 F => proj1 (w_globals _ _ _ _ W _ _ F))) M); fail).
- intros i k args m v m' J b o LI _ M. replace i with O in M by lia. inv M.
- destruct fd as [f | ef targs tres cc]; simpl in OK.
  + eapply body_settles; eauto.
    * intros. eapply all_kept; eauto.
    * intros g1 b1 fd1 q1 L1 F1 P1. eapply IH; eauto. eapply named; eauto.
    * intros vf fd1 C F1. apply Genv.find_funct_inversion in F1. destruct F1 as (g1 & I1).
      unfold calm_in in C. rewrite forallb_forall in C. specialize (C _ I1). simpl in C.
      destruct (type_eq _ _); [simpl in C | congruence]. apply existsb_exists in C. destruct C as (q1 & L1 & B1).
      apply is_best_eq in B1. subst q1. eapply IH; eauto.
  + apply external_settles. destruct ef; auto.
Qed.

End PROGRAM.

(** ** What the tables contain is right *)

Lemma find_fates_ok: forall n p facts quiet never t0,
  fates_ok p facts quiet never (fates_in (find_fates n p facts quiet never t0)) = true.
Proof.
  assert (E: forall p facts quiet never, fates_ok p facts quiet never (fates_in (PTree.empty _)) = true).
  { intros. unfold fates_ok. apply forallb_forall. intros [id [fd | ]] _; simpl; auto. }
  induction n; intros; simpl; destruct (fates_ok p facts quiet never (fates_in t0)) eqn:OK; auto.
Qed.

Lemma prune_quiet_ok: forall writes n p t, quiets_ok writes p (prune_quiet writes n p t) = true.
Proof. induction n; intros; simpl; destruct (quiets_ok writes p t) eqn:OK; auto. Qed.

Lemma quiets_with_right: forall sorts writes p, quiet_ok writes p (quiet_in (quiets_with sorts writes p)).
Proof.
  intros sorts writes p. unfold quiets_with. set (n := S _). set (t0 := fold_left _ _ _). clearbody n t0.
  pose proof (prune_quiet_ok writes n p t0) as OK. set (t := prune_quiet writes n p t0) in *. clearbody t.
  intros g NE. unfold quiet_in in NE. destruct (t!g) as [js | ] eqn:G; [ | congruence].
  apply PTree.elements_correct in G as I. unfold quiets_ok in OK. rewrite forallb_forall in OK.
  specialize (OK _ I). unfold quiet_fine in OK. simpl in OK. destruct js as [ | j js]; [congruence | ].
  destruct ((prog_defmap p)!g) as [[[f | ] | ] | ]; try discriminate. exists f. split; auto.
  unfold quiet_in at 2. rewrite G. exact OK.
Qed.

Lemma quiets_right: forall p, quiet_ok true p (quiet_in (quiets p)).
Proof. exact (quiets_with_right is_pointer true). Qed.

Definition right (p: program) (never: ident -> bool) : Prop := forall g, never g = true -> Exact.never_calls p g.

Lemma fates_right: forall never p N g fd q, right p never -> In (g, Gfun fd) (prog_defs p) -> In q (fates_in (fates_with never p) g) ->
  settled (globalenv p) N fd q.
Proof.
  intros * NV. intros. eapply all_settled with (t := promises p) (quiet := quiet_in (quiets p)) (never := never); eauto.
- apply prune_ok.
- apply quiets_right.
- apply find_fates_ok.
Qed.

(** ** The whole program *)

Lemma star_runs: forall (ge: genv) s tr s', star loose_step ge s tr s' -> exists n, runs ge Kstop n s s'.
Proof.
  induction 1 as [s | s1 t1 s2 t2 s3 tr ST R (n & IH) E]; [exists O; constructor | ].
  exists (S n). econstructor; eauto. intros (v & m & ->). inv_loose ST.
Qed.

Lemma runs_makes: forall ge b o k n s s1, runs ge k n s s1 -> forall n1 s2, makes ge b o k n1 s1 s2 ->
  exists n2, makes ge b o k n2 s s2.
Proof.
  induction 1; intros n1 s4 M; eauto. destruct (IHruns _ _ M) as (n2 & M2). exists (S n2).
  eapply makes_later; eauto.
Qed.

(** What holds when the program starts. *)

Lemma start_world: forall (p: program) m0, Genv.init_mem p = Some m0 -> world (globalenv p) none none m0.
Proof.
  intros * IM. constructor; try discriminate.
- intros b' b1 I. right. split; auto. eapply Escape.init_mem_valid; eauto.
- intros id b1 F. split; auto. eapply Genv.find_symbol_not_fresh; eauto.
Qed.

(** When [main] returns, [free] has taken back every block that a call of [malloc] returned
  during the run. No signature is involved. *)

Theorem everything_freed_with: forall never p, right p never -> main_is_best never p = true ->
  forall s0 t1 targs tres cc args k1 m1 t2 b o k2 m2 t3 v m,
  initial_state p s0 ->
  star loose_step (globalenv p) s0 t1 (Callstate (External EF_malloc targs tres cc) args k1 m1) ->
  loose_step (globalenv p) (Callstate (External EF_malloc targs tres cc) args k1 m1) t2
    (Returnstate (Vptr b o) k2 m2) ->
  star loose_step (globalenv p) (Returnstate (Vptr b o) k2 m2) t3 (Returnstate v Kstop m) ->
  freed m b o.
Proof.
  intros never p NV AF * IS S1 ST S2. unfold main_is_best in AF. apply existsb_exists in AF. destruct AF as (q & L & Q).
  apply is_best_eq in Q. subst q.
  destruct (star_runs _ _ _ _ S1) as (n1 & R1). destruct (star_runs _ _ _ _ S2) as (n2 & R2).
  assert (M: exists n, makes (globalenv p) b o Kstop n s0 (Returnstate v Kstop m)).
  { eapply runs_makes; eauto. eapply makes_now; eauto. exact Logic.I. intros (v1 & m3 & X). discriminate. }
  destruct M as (n & M). inv IS.
  assert (SE: settled (globalenv p) n f best) by (eapply fates_right; eauto; eapply named; eauto).
  destruct (SE n Kstop nil m0 v m none b o) as [X | [[X _] | (n0 & a & X & _)]]; auto; try discriminate.
- exact Logic.I.
- apply start_world; auto.
- intros a [].
- split; [intros j [] | discriminate].
Qed.

Corollary everything_freed: forall p, all_freed p = true ->
  forall s0 t1 targs tres cc args k1 m1 t2 b o k2 m2 t3 v m,
  initial_state p s0 ->
  star loose_step (globalenv p) s0 t1 (Callstate (External EF_malloc targs tres cc) args k1 m1) ->
  loose_step (globalenv p) (Callstate (External EF_malloc targs tres cc) args k1 m1) t2
    (Returnstate (Vptr b o) k2 m2) ->
  star loose_step (globalenv p) (Returnstate (Vptr b o) k2 m2) t3 (Returnstate v Kstop m) ->
  freed m b o.
Proof. intros p. apply everything_freed_with. intros g X; discriminate. Qed.

(** ** Calls of one function

  The same for each call of a function in [freeing], whenever a run of the program gets there: when the call returns, [free]
  has taken back what [malloc] returned during the call. *)

Theorem call_frees: forall never p id fd, right p never -> In id (freeing never p) -> (prog_defmap p)!id = Some (Gfun fd) ->
  forall s0 t0 args k m, initial_state p s0 -> star loose_step (globalenv p) s0 t0 (Callstate fd args k m) ->
  forall n1 targs tres cc args1 k1 m1 t b o k2 m2 n2 v m',
  runs (globalenv p) k n1 (Callstate fd args k m) (Callstate (External EF_malloc targs tres cc) args1 k1 m1) ->
  loose_step (globalenv p) (Callstate (External EF_malloc targs tres cc) args1 k1 m1) t (Returnstate (Vptr b o) k2 m2) ->
  runs (globalenv p) k n2 (Returnstate (Vptr b o) k2 m2) (Returnstate v k m') ->
  freed m' b o.
Proof.
  intros * NV I D * IS S0 * R1 ST R2. unfold freeing in I. apply in_map_iff in I. destruct I as ([id1 l] & E & I).
  simpl in E. subst id1. apply filter_In in I. destruct I as [_ Q]. simpl in Q.
  apply existsb_exists in Q. destruct Q as (q & L & Q). apply is_best_eq in Q. subst q.
  assert (M: exists n, makes (globalenv p) b o k n (Callstate fd args k m) (Returnstate v k m')).
  { eapply runs_makes; eauto. eapply makes_now; eauto. exact Logic.I. intros (v1 & m3 & X). discriminate. }
  destruct M as (n & M). destruct (star_runs _ _ _ _ S0) as (n0 & R0).
  assert (F: exists J, Reach.fine true p (quiet_in (quiets p)) none false Kstop J (Callstate fd args k m)).
  { destruct (fine_runs true p (quiet_in (quiets p)) (quiets_right p) none false Kstop Logic.I _ _ _ R0 none) as (J & _ & F & _); eauto.
    inv IS. econstructor; [apply start_world; auto | | left; intros; reflexivity | exact Logic.I | constructor].
    intros j w NA. destruct j; discriminate NA. }
  destruct F as (J & F). inv F.
  assert (IP: In (id, Gfun fd) (prog_defs p)).
  { change (In (id, Gfun fd) (AST.prog_defs (program_of_program p))). apply in_prog_defmap. exact D. }
  pose proof (fates_right never p n _ _ _ NV IP L) as SE.
  destruct (SE n k args m v m' J b o) as [X | [[X _] | (n3 & a & X & _)]]; auto; try discriminate.
- intros a IA. apply In_nth_error in IA. destruct IA as (j & NA).
  match goal with X: forall j v, nth_error args j = Some v -> _ |- _ => pose proof (X _ _ NA) as Y end.
  intros b1 o1 V. destruct (Y _ _ V) as (? & ? & _). split; [assumption | split; [assumption | discriminate]].
- split; [intros j [] | discriminate].
Qed.
