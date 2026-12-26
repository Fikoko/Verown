(** * Functions that release everything, because of their numbers

  A container can release its memory without a call that always does: [dynvec_int_shrink_to_fit(&v)] calls [free] if the container is empty.
  Whether it is depends on numbers. [Exact] runs a function on CompCert's own values and memory, but stops at [malloc]. Here the run goes on: it
  has the memory from [malloc] and [realloc] as well, and knows which blocks still have to be released.

  Such a call can fail, and some conditions are not known. Then the run goes both ways. [releases_all] is true if all these runs get to the end of the function,
  and nothing is left there.

  There can be too many. So the function can be cut into parts. If nothing is left to release at the start of a part, the runs that get there stop, and one new run
  starts there, which knows nothing about what happened before: see [stops_at] and [part].

  The size of a block may not be known either, for example if it depends on what [vsnprintf] returned. Then it is only known that the block is there.

  [realloc], [memcpy] and a few others have no body, and CompCert says nothing about them. That they do what C says is assumed: see [as_in_C]. *)

From compcert Require Import Coqlib Maps Errors AST Integers Values Memory Memdata Globalenvs Events.
From compcert Require Import Smallstep Ctypes Cop Clight.
From compcert Require Floats.
From Stdlib Require Import String Classical_Prop.
From Verown Require Import Loose.
From Verown Require Import Ownership ClightMonitor Checker Frames Runs Provenance Promises Reach Exact Texts.

Local Open Scope string_scope.
Local Open Scope Z_scope.

(** ** What the functions without a body do *)

Definition header : Z := size_chunk Mptr.

(** Like [malloc] in CompCert: the size is stored before the block. *)

Definition give (m: mem) (sz: ptrofs) : option (mem * block) :=
  let (m1, b) := Mem.alloc m (- header) (Ptrofs.unsigned sz) in
  match Mem.store Mptr m1 b (- header) (Vptrofs sz) with Some m2 => Some (m2, b) | None => None end.

Definition as_size (v: val) : option ptrofs :=
  match v with
  | Vlong n => if Archi.ptr64 then Some (Ptrofs.of_int64 n) else None
  | Vint n => if Archi.ptr64 then None else Some (Ptrofs.of_int n)
  | _ => None end.

Definition size_of (m: mem) (b: block) : option ptrofs :=
  match Mem.load Mptr m b (- header) with Some v => as_size v | None => None end.

Definition release (m: mem) (b: block) : option mem :=
  match size_of m b with Some sz => Mem.free m b (- header) (Ptrofs.unsigned sz) | None => None end.

(** [realloc]: a new block with the old contents, and the old block is released. *)

Definition renew (m: mem) (b: block) (sz: ptrofs) : option (mem * block) :=
  match size_of m b, give m sz with
  | Some old, Some (m1, b1) =>
      match Mem.loadbytes m b 0 (Z.min (Ptrofs.unsigned old) (Ptrofs.unsigned sz)) with
      | Some l =>
          match Mem.storebytes m1 b1 0 l with
          | Some m2 => match release m2 b with Some m3 => Some (m3, b1) | None => None end
          | None => None end
      | None => None end
  | _, _ => None end.

(** [memcpy] and [memmove]. *)

Definition copy (m: mem) (b: block) (o: ptrofs) (b1: block) (o1: ptrofs) (n: ptrofs) : option mem :=
  match Mem.loadbytes m b1 (Ptrofs.unsigned o1) (Ptrofs.unsigned n) with
  | Some l => Mem.storebytes m b (Ptrofs.unsigned o) l
  | None => None end.

(** A block of a size that is not known. It has a header, so that it is not [NULL], and nothing else. *)

Definition give_any (m: mem) : option (mem * block) :=
  let (m1, b) := Mem.alloc m (- header) 0 in
  match Mem.store Mptr m1 b (- header) Vundef with Some m2 => Some (m2, b) | None => None end.

(** [n] bytes that are no longer known. *)

Definition forget (m: mem) (b: block) (o: ptrofs) (n: Z) : option mem :=
  if zle n 65536 then Mem.storebytes m b (Ptrofs.unsigned o) (repeat Undef (Z.to_nat n)) else None.

(** [strlen]: the number of characters before the first zero, if it is less than [n]. *)

Fixpoint text_length (n: nat) (m: mem) (b: block) (i: Z) : option Z :=
  match n with
  | O => None
  | S n => match Mem.load Mint8unsigned m b i with
           | Some (Vint x) => if Int.eq x Int.zero then Some 0 else option_map Z.succ (text_length n m b (i + 1))
           | _ => None end
  end.

Definition longest : nat := 1024.

Definition is_name (s: string) (l: list string) : bool := existsb (String.eqb s) l.

(** These change nothing in the memory that is followed here. *)

Definition readers : list string :=
  "strcmp" :: "strncmp" :: "memcmp" :: "strlen" :: "printf" :: "fprintf" :: "puts" :: "fputs" :: "putchar" :: "fflush" :: nil.

Definition copiers : list string := "memcpy" :: "memmove" :: nil.

(** These do not return. *)

Definition enders : list string := "abort" :: "exit" :: nil.

(** [vsnprintf] gets its variable arguments from [va_start]. What they are is not followed here. *)

Definition starter : string := "__builtin_va_start".
Definition writer : string := "vsnprintf".
Definition list_size : Z := 24.       (**r of a [va_list] *)

Definition known_functions : list string := "realloc" :: starter :: writer :: enders ++ copiers ++ readers.

(** ** Equality of statements *)

Definition expr_dec: forall a b: expr, {a = b} + {a <> b}.
Proof. decide equality; auto using type_eq, ident_eq, Int.eq_dec, Int64.eq_dec, Floats.Float.eq_dec, Floats.Float32.eq_dec; decide equality. Defined.

Definition as_bool {A B: Prop} (x: {A} + {B}) : bool := if x then true else false.

Fixpoint same_statement (a b: statement) : bool :=
  match a, b with
  | Sskip, Sskip | Sbreak, Sbreak | Scontinue, Scontinue => true
  | Sassign a1 a2, Sassign b1 b2 => as_bool (expr_dec a1 b1) && as_bool (expr_dec a2 b2)
  | Sset x a, Sset y b => as_bool (ident_eq x y) && as_bool (expr_dec a b)
  | Scall o a l, Scall o1 b l1 => as_bool (option_eq ident_eq o o1) && as_bool (expr_dec a b) && as_bool (list_eq_dec expr_dec l l1)
  | Ssequence a1 a2, Ssequence b1 b2 | Sloop a1 a2, Sloop b1 b2 => same_statement a1 b1 && same_statement a2 b2
  | Sifthenelse a a1 a2, Sifthenelse b b1 b2 => as_bool (expr_dec a b) && same_statement a1 b1 && same_statement a2 b2
  | Sreturn o, Sreturn o1 => as_bool (option_eq expr_dec o o1)
  | Sswitch a l, Sswitch b l1 => as_bool (expr_dec a b) && same_cases l l1
  | Slabel x a, Slabel y b => as_bool (ident_eq x y) && same_statement a b
  | Sgoto x, Sgoto y => as_bool (ident_eq x y)
  | _, _ => false
  end

with same_cases (a b: labeled_statements) : bool :=
  match a, b with
  | LSnil, LSnil => true
  | LScons o s l, LScons o1 s1 l1 => as_bool (option_eq zeq o o1) && same_statement s s1 && same_cases l l1
  | _, _ => false
  end.

Scheme statement_both := Induction for statement Sort Prop with cases_both := Induction for labeled_statements Sort Prop.

Lemma same_statement_eq: forall a b, same_statement a b = true -> a = b.
Proof.
  apply (statement_both (fun a => forall b, same_statement a b = true -> a = b) (fun a => forall b, same_cases a b = true -> a = b)); intros;
  match goal with X: _ ?b = true |- _ = ?b => destruct b end; try discriminate; auto;
  match goal with X: _ = true |- _ => simpl in X; rewrite ?andb_true_iff in X; unfold as_bool in X end;
  repeat match goal with X: _ /\ _ |- _ => destruct X end;
  repeat match goal with X: (if ?x then true else false) = true |- _ => destruct x; [ | discriminate X] end; f_equal; auto.
Qed.

Definition variable_dec: forall a b: ident * type, {a = b} + {a <> b}.
Proof. decide equality; auto using type_eq, ident_eq. Defined.

Definition same_function (f g: function) : bool :=
  as_bool (type_eq (fn_return f) (fn_return g)) && as_bool (calling_convention_eq (fn_callconv f) (fn_callconv g))
  && as_bool (list_eq_dec variable_dec (fn_params f) (fn_params g))
  && as_bool (list_eq_dec variable_dec (fn_vars f) (fn_vars g))
  && as_bool (list_eq_dec variable_dec (fn_temps f) (fn_temps g))
  && same_statement (fn_body f) (fn_body g).

Lemma same_function_eq: forall f g, same_function f g = true -> f = g.
Proof.
  unfold same_function; intros * X. rewrite !andb_true_iff in X. unfold as_bool in X.
  repeat match goal with X: _ /\ _ |- _ => destruct X end;
  repeat match goal with X: (if ?x then true else false) = true |- _ => destruct x; [ | discriminate X] end.
  match goal with X: same_statement _ _ = true |- _ => apply same_statement_eq in X end. destruct f, g; simpl in *; congruence.
Qed.

(** ** Running it *)

Section RUN.

Variables (p: program) (texts: PTree.t block).

(** A state, the blocks that still have to be released, those of a size that is not known, the open calls: the functions and their arguments,
  and the blocks that were released. *)

Record node : Type := mk_node { at_state: state; live: list block; unsized: list block; calls: list (ident * list val); dead: list block }.

(** What must hold in every state. Only the last theorem needs it. *)

Variable check: node -> bool.

(** The run may stop at a call after which the program ends. Then nothing is known about what happens during that call. *)

Variable short: bool.

Definition without (b: block) (l: list block) : list block := remove eq_block b l.

(** Those of [l] that are not in [l1]. *)

Definition gone (l l1: list block) : list block := filter (fun b => if in_dec eq_block b l1 then false else true) l.

Definition outcomes (ef: external_function) (args: list val) (m: mem) (l: list block) : option (list (val * mem * list block)) :=
  let nothing := (Vnullptr, m, l) in
  match ef with
  | EF_malloc =>
      match args with
      | v :: _ => match as_size v with
                  | Some sz => match give m sz with
                               | Some (m1, b) => Some ((Vptr b Ptrofs.zero, m1, b :: l) :: nothing :: nil)
                               | None => None end
                  | None => None end
      | nil => None end
  | EF_free =>
      match args with
      | Vptr b o :: _ =>
          if Ptrofs.eq_dec o Ptrofs.zero then
            if in_dec eq_block b l then
            match release m b with Some m1 => Some ((Vundef, m1, without b l) :: nil) | None => None end
            else None else None
      | v :: _ => if Val.eq v Vnullptr then Some ((Vundef, m, l) :: nil) else None
      | nil => None end
  | EF_external name _ =>
      if String.eqb name "realloc" then
        match args with
        | v :: v1 :: _ =>
            match as_size v1 with
            | Some sz =>
                if Ptrofs.eq_dec sz Ptrofs.zero then None else
                match v with
                | Vptr b o =>
                    if Ptrofs.eq_dec o Ptrofs.zero then
                      if in_dec eq_block b l then
                      match renew m b sz with
                      | Some (m1, b1) => Some ((Vptr b1 Ptrofs.zero, m1, b1 :: without b l) :: nothing :: nil)
                      | None => None end
                      else None else None
                | _ => if Val.eq v Vnullptr then
                         match give m sz with
                         | Some (m1, b1) => Some ((Vptr b1 Ptrofs.zero, m1, b1 :: l) :: nothing :: nil)
                         | None => None end
                       else None
                end
            | None => None end
        | _ => None end
      else if is_name name copiers then
        match args with
        | Vptr b o :: Vptr b1 o1 :: v :: _ =>
            match as_size v with
            | Some n => match copy m b o b1 o1 n with Some m1 => Some ((Vptr b o, m1, l) :: nil) | None => None end
            | None => None end
        | _ => None end
      else if is_name name readers then
        let v := match args with
                 | Vptr b o :: _ => if String.eqb name "strlen" then
                                      match text_length longest m b (Ptrofs.unsigned o) with
                                      | Some n => Vptrofs (Ptrofs.repr n)
                                      | None => Vundef end
                                    else Vundef
                 | _ => Vundef end in
        Some ((v, m, l) :: nil)
      else if is_name name enders then Some nil
      else None
  | _ => None
  end.

(** The same, if the size of a block is not known, or what is written. *)

Definition more_outcomes (ef: external_function) (args: list val) (m: mem) (l u: list block) : option (list (val * mem * list block * list block)) :=
  match ef with
  | EF_malloc =>
      match give_any m with
      | Some (m1, b) => Some ((Vptr b Ptrofs.zero, m1, b :: l, b :: u) :: (Vnullptr, m, l, u) :: nil)
      | None => None end
  | EF_free =>
      match args with
      | Vptr b o :: _ =>
          if Ptrofs.eq_dec o Ptrofs.zero then
            if in_dec eq_block b l then
              if in_dec eq_block b u then
                match Mem.free m b (- header) 0 with Some m1 => Some ((Vundef, m1, without b l, u) :: nil) | None => None end
              else None else None else None
      | _ => None end
  | EF_external name _ =>
      if is_name name copiers then
        match args with
        | Vptr b o :: Vptr b1 o1 :: v :: _ =>
            match as_size v with
            | Some n =>
                if in_dec eq_block b u then Some ((Vptr b o, m, l, u) :: nil)
                else if in_dec eq_block b1 u then
                  match forget m b o (Ptrofs.unsigned n) with Some m1 => Some ((Vptr b o, m1, l, u) :: nil) | None => None end
                else None
            | None => None end
        | _ => None end
      else if String.eqb name writer then
        match args with
        | v :: v1 :: _ :: Vptr b1 o1 :: _ =>
            match (match v with
                   | Vptr b o => if in_dec eq_block b u then Some m
                                 else match as_size v1 with Some n => forget m b o (Ptrofs.unsigned n) | None => None end
                   | _ => if Val.eq v Vnullptr then Some m else None end) with
            | Some m1 => match forget m1 b1 o1 list_size with Some m2 => Some ((Vundef, m2, l, u) :: nil) | None => None end
            | None => None end
        | _ => None end
      else None
  | EF_builtin name _ =>
      if String.eqb name starter then
        match args with
        | Vptr b o :: _ => match forget m b o list_size with Some m1 => Some ((Vundef, m1, l, u) :: nil) | None => None end
        | _ => None end
      else None
  | _ => None
  end.

(** This begins with a call of a function that does not return. *)

Fixpoint ends_here (e: env) (s: statement) : bool :=
  match s with
  | Ssequence s _ => ends_here e s
  | Scall _ (Evar g (Tfunction _ _ _)) _ =>
      match e!g, (prog_defmap p)!g with
      | None, Some (Gfun (External (EF_external name _) _ _ _)) => is_name name enders
      | _, _ => false end
  | _ => false
  end.

Definition calls_after (s: state) (c: list (ident * list val)) : list (ident * list val) :=
  match s with
  | State _ (Scall _ (Evar g (Tfunction tys _ _)) al) _ e le m => (g, arguments p texts e le m al tys) :: c
  | Returnstate _ _ _ => tl c
  | _ => c
  end.

(** No pointer, so an assignment to this cannot go on. *)

Definition nowhere (e: env) (le: temp_env) (m: mem) (a: expr) : bool :=
  match a with
  | Ederef a _ => match value p texts e le m a with Vint _ | Vlong _ => true | _ => false end
  | _ => false end.

(** All states that can come next, or nothing if that is not known. At the end of the function nothing comes next, and nothing may be left.
  Nothing comes next, either, for a call after which the program ends: this run never gets to the end of the function, whatever is called. *)

Definition nexts (x: node) : option (list node) :=
  let s := at_state x in
  let to s1 := mk_node s1 (live x) (unsized x) (calls_after s (calls x)) (dead x) in
  if check x then
    match next p texts s with
    | Some s1 => Some (to s1 :: nil)
    | None =>
        match s with
        | State f (Sifthenelse a s1 s2) k e le m => Some (to (State f s1 k e le m) :: to (State f s2 k e le m) :: nil)
        | State f (Sassign a1 _) k e le m =>
            if nowhere e le m a1 then Some nil else
            match fst (both p texts e le m a1) with
            | Some (b, _, Full) => if in_dec eq_block b (unsized x) then Some (to (State f Sskip k e le m) :: nil) else None
            | _ => None end
        | State f (Scall optid a al) k e le m =>
            if short && match k with Kseq s _ => ends_here e s | _ => false end then Some nil else
            match a with
            | Evar g (Tfunction tys _ _) =>
                match e!g, (prog_defmap p)!g with
                | None, Some (Gfun (External _ _ _ _ as fd)) =>
                    Some (to (Callstate fd (arguments p texts e le m al tys) (Kcall optid f e le k) m) :: nil)
                | _, _ => None end
            | _ => None end
        | Callstate (External ef _ _ _) args k m =>
            match outcomes ef args m (live x) with
            | Some r => Some (map (fun o => match o with (v, m1, l) => mk_node (Returnstate v k m1) l (unsized x) (calls x) (gone (live x) l ++ dead x) end) r)
            | None => option_map (map (fun o => match o with (v, m1, l, u) => mk_node (Returnstate v k m1) l u (calls x) (gone (live x) l ++ dead x) end))
                        (more_outcomes ef args m (live x) (unsized x))
            end
        | Returnstate _ Kstop _ => match live x with nil => Some nil | _ => None end
        | _ => None
        end
    end
  else None.

(** *** Parts

  The function can be cut into parts. If there is nothing to release when the run gets to the start of a part, it stops there. Another run starts at
  each part, and that one knows nothing: neither what is in the variables, nor how the program got there. *)

Variables (whole: function) (parts: list statement).

(** The variables of the function are all there. *)

Definition fits (e: env) (m: mem) : bool :=
  let found := map (fun x => match e!(fst x) with Some (b, _) => b | None => xH end) (fn_vars whole) in
  forallb (fun x => match e!(fst x) with
                    | Some (b, ty) =>
                        as_bool (type_eq ty (snd x)) && as_bool (zlt 0 (sizeof (prog_comp_env p) ty))
                        && as_bool (Mem.range_perm_dec m b 0 (sizeof (prog_comp_env p) ty) Cur Freeable)
                        && forallb (fun y => negb (as_bool (eq_block (snd y) b))) (PTree.elements texts)
                    | None => false end) (fn_vars whole)
  && forallb (fun x => as_bool (in_dec ident_eq (fst x) (map fst (fn_vars whole)))) (PTree.elements e)
  && as_bool (list_norepet_dec ident_eq (map fst (fn_vars whole))) && as_bool (list_norepet_dec eq_block found).

Definition stops_at (x: node) : bool :=
  match at_state x, live x with
  | State f s Kstop e _ m, nil => existsb (same_statement s) parts && same_function f whole && fits e m
  | _, _ => false
  end.

(** The start of a part. *)

Definition part (m: mem) (s: statement) : option node :=
  match variables p (fn_vars whole) empty_env m with
  | Some (e, m1) => Some (mk_node (State whole s Kstop e (PTree.empty _) m1) nil nil nil nil)
  | None => None end.

(** [go n] takes up to [2^n] steps. *)

Definition one_step (w: list node) : option (list node) :=
  match w with
  | nil => Some nil
  | x :: w => if stops_at x then Some w else match nexts x with Some l => Some (app l w) | None => None end
  end.

Fixpoint go (n: nat) (w: list node) : option (list node) :=
  match n with
  | O => one_step w
  | S n => match go n w with
           | Some ((_ :: _) as w1) => go n w1
           | r => r end
  end.

Definition run (n: nat) (x: node) : bool :=
  match nexts x with
  | Some l => match go n l with Some nil => true | _ => false end
  | None => false end.

Definition releases_all (n: nat) (m: mem) : bool :=
  run n (mk_node (start m (Internal whole)) nil nil nil nil)
  && forallb (fun s => match part m s with Some x => run n x | None => false end) parts.

End RUN.

(** ** What is assumed

  The functions without a body that are followed here do what C says. In [readers], [printf] and its relatives are meant without [%n]. *)

Definition nothing_else (p: program) (m m': mem) : Prop :=
  Mem.unchanged_on (fun b _ => forall x v, Genv.find_symbol (globalenv p) x = Some b -> (prog_defmap p)!x = Some (Gvar v) -> text v <> None) m m'.

(** This writes [n] bytes at most. *)

Definition wrote (m: mem) (v n: val) (m': mem) : Prop :=
  match v with
  | Vptr b o => exists l, (forall n1, n = Vptrofs n1 -> Z.of_nat (List.length l) <= Ptrofs.unsigned n1) /\ Mem.storebytes m b (Ptrofs.unsigned o) l = Some m'
  | _ => m' = m end.

Record as_in_C (p: program) : Prop := {
  ending: forall name sg args m t v m', is_name name enders = true -> ~ external_call (EF_external name sg) (globalenv p) args m t v m';
  reading: forall name sg args m t v m', is_name name readers = true ->
    external_call (EF_external name sg) (globalenv p) args m t v m' -> nothing_else p m m';
  measuring: forall sg b o more m t v m' n k, external_call (EF_external "strlen" sg) (globalenv p) (Vptr b o :: more) m t v m' ->
    text_length n m b (Ptrofs.unsigned o) = Some k -> v = Vptrofs (Ptrofs.repr k);
  copying: forall name sg b o b1 o1 n more m t v m', is_name name copiers = true ->
    external_call (EF_external name sg) (globalenv p) (Vptr b o :: Vptr b1 o1 :: Vptrofs n :: more) m t v m' ->
    copy m b o b1 o1 n = Some m' /\ v = Vptr b o;
  renewing: forall sg v sz more m t v' m', sz <> Ptrofs.zero ->
    external_call (EF_external "realloc" sg) (globalenv p) (v :: Vptrofs sz :: more) m t v' m' ->
    (v' = Vnullptr /\ m' = m) \/
    exists b1, v' = Vptr b1 Ptrofs.zero /\
      match v with Vptr b o => o = Ptrofs.zero /\ renew m b sz = Some (m', b1) | _ => give m sz = Some (m', b1) end;
  starting: forall sg b o more m t v m', external_call (EF_builtin starter sg) (globalenv p) (Vptr b o :: more) m t v m' ->
    wrote m (Vptr b o) (Vptrofs (Ptrofs.repr list_size)) m';
  writing: forall sg v n f b o more m t v' m', external_call (EF_external writer sg) (globalenv p) (v :: n :: f :: Vptr b o :: more) m t v' m' ->
    exists m1, wrote m v n m1 /\ wrote m1 (Vptr b o) (Vptrofs (Ptrofs.repr list_size)) m'
}.

(** In CompCert, [malloc] always finds memory. Here it may also return [NULL]. *)

Inductive may_step (ge: genv) : state -> state -> Prop :=
  | may_loose: forall s t s', loose_step ge s t s' -> may_step ge s s'
  | may_fail: forall targs tres cc args k m,
      may_step ge (Callstate (External EF_malloc targs tres cc) args k m) (Returnstate Vnullptr k m).

Inductive during (ge: genv) (K: cont) : state -> state -> Prop :=
  | during_none: forall s, during ge K s s
  | during_more: forall s1 s2 s3, ~ returned K s1 -> may_step ge s1 s2 -> during ge K s2 s3 -> during ge K s1 s3.

(** This step returns new memory. *)

Definition gives (s s': state) (b: block) : Prop :=
  match s, s' with
  | Callstate (External ef _ _ _) _ _ _, Returnstate (Vptr b1 _) _ _ =>
      b1 = b /\ (ef = EF_malloc \/ exists sg, ef = EF_external "realloc" sg)
  | _, _ => False end.

(** ** The proof *)

(** *** Memory operations here and in a real run *)

Lemma longest_more: longest = S (pred longest). Proof. reflexivity. Qed.

Local Opaque longest.

Lemma as_size_is: forall v sz, as_size v = Some sz -> v = Vptrofs sz.
Proof.
  unfold as_size, Vptrofs; intros. destruct v; try discriminate; destruct Archi.ptr64 eqn:A; inv H; f_equal; symmetry; first [apply Ptrofs.to_int64_of_int64; exact A | apply Ptrofs.to_int_of_int; exact A].
Qed.

Lemma size_as: forall sz, as_size (Vptrofs sz) = Some sz.
Proof.
  unfold as_size, Vptrofs; intros. destruct Archi.ptr64 eqn:A; f_equal; [apply Ptrofs.of_int64_to_int64 | apply Ptrofs.of_int_to_int]; auto.
Qed.

Lemma size_inject: forall j sz v, Val.inject j (Vptrofs sz) v -> v = Vptrofs sz.
Proof. unfold Vptrofs; intros. destruct Archi.ptr64; inv H; auto. Qed.

Lemma null_inject: forall j v, Val.inject j Vnullptr v -> v = Vnullptr.
Proof. unfold Vnullptr; intros. destruct Archi.ptr64; inv H; auto. Qed.

Lemma malloc_gives: forall ge args sz m t v m', extcall_malloc_sem ge args m t v m' -> hd_error args = Some (Vptrofs sz) ->
  exists b, give m sz = Some (m', b) /\ v = Vptr b Ptrofs.zero.
Proof.
  intros * EC H. destruct EC as [sz1 m ma b mc AL ST]. cbn [hd_error] in H.
  assert (X: as_size (Vptrofs sz1) = as_size (Vptrofs sz)) by congruence. rewrite !size_as in X. assert (sz1 = sz) by congruence. subst sz1.
  exists b. split; auto. unfold give, header. rewrite AL, ST. reflexivity.
Qed.

Lemma free_releases: forall ge args b m t v m', extcall_free_sem ge args m t v m' -> hd_error args = Some (Vptr b Ptrofs.zero) ->
  release m b = Some m' /\ v = Vundef.
Proof.
  intros * EC H. destruct EC as [b1 sz m m1 L F | m]; cbn [hd_error] in H.
- assert (b1 = b) by congruence. subst b1. split; auto. unfold release, size_of, header. rewrite L, size_as. exact F.
- unfold Vnullptr in H. destruct Archi.ptr64; discriminate.
Qed.

Lemma free_null: forall ge args m t v m', extcall_free_sem ge args m t v m' -> hd_error args = Some Vnullptr -> m' = m.
Proof.
  intros * EC H. destruct EC as [b1 sz m m1 L F | m]; cbn [hd_error] in H; auto.
  unfold Vnullptr in H. destruct Archi.ptr64; discriminate.
Qed.

Lemma give_same: forall j m m' sz m1 b m1' b', Mem.inject j m m' -> give m sz = Some (m1, b) -> give m' sz = Some (m1', b') ->
  exists j1, inject_incr j j1 /\ j1 b = Some (b', 0) /\ (forall x, x <> b -> j1 x = j x) /\ ~ Mem.valid_block m b /\ ~ Mem.valid_block m' b'
    /\ Mem.inject j1 m1 m1'.
Proof.
  unfold give; intros * I G G'. destruct (Mem.alloc m _ _) as [ma ba] eqn:A. destruct (Mem.alloc m' _ _) as [ma' ba'] eqn:A'.
  destruct (Mem.store _ ma _ _ _) as [m2 | ] eqn:ST; inv G. destruct (Mem.store _ ma' _ _ _) as [m2' | ] eqn:ST'; inv G'.
  destruct (Mem.alloc_parallel_inject _ _ _ _ _ _ _ _ _ I A (Z.le_refl _) (Z.le_refl _)) as (j1 & mb & bb & A2 & M2 & IN & J & OT).
  rewrite A' in A2. inv A2. exists j1. do 5 (split; [eauto using Mem.fresh_block_alloc | ]).
  edestruct Mem.store_mapped_inject with (v2 := Vptrofs sz) as (n & S2 & I2); [exact M2 | exact ST | exact J | | ].
  - unfold Vptrofs. destruct Archi.ptr64; constructor.
  - rewrite Z.add_0_r in S2. pose proof (eq_trans (eq_sym S2) ST') as X. inv X. exact I2.
Qed.

Lemma size_same: forall j m m' b b' sz sz', Mem.inject j m m' -> j b = Some (b', 0) -> size_of m b = Some sz -> size_of m' b' = Some sz' -> sz' = sz.
Proof.
  unfold size_of; intros * I J L L'. destruct (Mem.load _ m _ _) as [v | ] eqn:E; [ | discriminate].
  destruct (Mem.load_inject _ _ _ _ _ _ _ _ _ I E J) as (v2 & E2 & I2). rewrite Z.add_0_r in E2. rewrite E2 in L'.
  apply as_size_is in L. subst v. apply size_inject in I2. subst v2. rewrite size_as in L'. congruence.
Qed.

Lemma release_same: forall j m m' b b' m1 m1', Mem.inject j m m' -> j b = Some (b', 0) -> release m b = Some m1 -> release m' b' = Some m1' ->
  Mem.inject j m1 m1'.
Proof.
  unfold release; intros * I J R R'. destruct (size_of m b) as [sz | ] eqn:Z1; [ | discriminate]. destruct (size_of m' b') as [sz' | ] eqn:Z2; [ | discriminate].
  assert (sz' = sz) by (eapply size_same; eauto). subst sz'.
  destruct (Mem.free_parallel_inject _ _ _ _ _ _ _ _ _ I R J) as (n & F & I2). rewrite !Z.add_0_r in F. congruence.
Qed.

Lemma header_pos: 0 < header. Proof. unfold header. rewrite size_chunk_Mptr. destruct Archi.ptr64; lia. Qed.

Lemma release_freed: forall m b m1, release m b = Some m1 -> freed m1 b Ptrofs.zero.
Proof.
  unfold release, freed; intros * R. destruct (size_of m b) as [sz | ]; [ | discriminate]. change (Ptrofs.unsigned Ptrofs.zero) with 0.
  eapply Mem.perm_free_2; eauto. pose proof header_pos. unfold header in *. pose proof (Ptrofs.unsigned_range sz). lia.
Qed.

Lemma renew_freed: forall m b sz m1 b1, renew m b sz = Some (m1, b1) -> freed m1 b Ptrofs.zero.
Proof.
  unfold renew; intros * R. destruct (size_of m b); [ | discriminate]. destruct (give m sz) as [[ma ba] | ]; [ | discriminate].
  destruct (Mem.loadbytes _ _ _ _); [ | discriminate]. destruct (Mem.storebytes _ _ _ _) as [m2 | ]; [ | discriminate].
  destruct (release m2 b) eqn:F; inv R. eapply release_freed; eauto.
Qed.

Lemma renew_same: forall j m m' b b' sz m1 b1 m1' b1', Mem.inject j m m' -> j b = Some (b', 0) ->
  renew m b sz = Some (m1, b1) -> renew m' b' sz = Some (m1', b1') ->
  exists j1, inject_incr j j1 /\ j1 b1 = Some (b1', 0) /\ (forall x, x <> b1 -> j1 x = j x) /\ ~ Mem.valid_block m b1 /\ ~ Mem.valid_block m' b1'
    /\ Mem.inject j1 m1 m1'.
Proof.
  unfold renew; intros * I J R R'.
  destruct (size_of m b) as [old | ] eqn:Z1; [ | discriminate]. destruct (size_of m' b') as [old' | ] eqn:Z2; [ | discriminate].
  assert (old' = old) by (eapply size_same; eauto). subst old'.
  destruct (give m sz) as [[ma ba] | ] eqn:G; [ | discriminate]. destruct (give m' sz) as [[ma' ba'] | ] eqn:G'; [ | discriminate].
  destruct (Mem.loadbytes m _ _ _) as [l | ] eqn:L; [ | discriminate]. destruct (Mem.loadbytes m' _ _ _) as [l' | ] eqn:L'; [ | discriminate].
  destruct (Mem.storebytes ma _ _ _) as [m2 | ] eqn:W; [ | discriminate]. destruct (Mem.storebytes ma' _ _ _) as [m2' | ] eqn:W'; [ | discriminate].
  destruct (release m2 b) eqn:F; inv R. destruct (release m2' b') eqn:F'; inv R'.
  destruct (give_same _ _ _ _ _ _ _ _ I G G') as (j1 & IN & J1 & OT & N & N' & I1).
  destruct (Mem.loadbytes_inject _ _ _ _ _ _ _ _ _ I L J) as (l2 & L2 & V). rewrite Z.add_0_l in L2. rewrite L' in L2. inv L2.
  edestruct Mem.storebytes_mapped_inject as (n & W2 & I2); [exact I1 | exact W | exact J1 | | ].
  { eapply list_forall2_imply; [exact V | ]. intros. eapply memval_inject_incr; eauto. }
  rewrite Z.add_0_l in W2. rewrite W' in W2. inv W2.
  exists j1. do 5 (split; [auto | ]). exact (release_same _ _ _ _ _ _ _ I2 (IN _ _ _ J) F F').
Qed.

Lemma copy_same: forall j m m' b o b' o' b1 o1 b1' o1' n m1 m1', Mem.inject j m m' -> Val.inject j (Vptr b o) (Vptr b' o') ->
  Val.inject j (Vptr b1 o1) (Vptr b1' o1') -> copy m b o b1 o1 n = Some m1 -> copy m' b' o' b1' o1' n = Some m1' -> Mem.inject j m1 m1'.
Proof.
  unfold copy; intros * SM IP IV A A'.
  destruct (Mem.loadbytes m _ _ _) as [bytes1 | ] eqn:LB; [ | discriminate]. destruct (Mem.loadbytes m' _ _ _) as [bytes | ] eqn:LB'; [ | discriminate].
  destruct (zlt 0 (Ptrofs.unsigned n)) as [POS | ZERO].
- assert (R: Mem.perm m b1 (Ptrofs.unsigned o1) Cur Nonempty).
  { apply Mem.loadbytes_range_perm in LB. eapply Mem.perm_implies; [apply LB; lia | constructor]. }
  assert (LEN: Z.of_nat (List.length bytes1) = Ptrofs.unsigned n).
  { rewrite (Mem.loadbytes_length _ _ _ _ _ LB). apply Z2Nat.id. lia. }
  assert (R2: Mem.perm m b (Ptrofs.unsigned o) Cur Nonempty).
  { apply Mem.storebytes_range_perm in A. eapply Mem.perm_implies; [apply A; lia | constructor]. }
  inv IP. inv IV.
  assert (E1: Ptrofs.unsigned (Ptrofs.add o (Ptrofs.repr delta)) = Ptrofs.unsigned o + delta) by (eapply Mem.address_inject; eauto).
  assert (E2: Ptrofs.unsigned (Ptrofs.add o1 (Ptrofs.repr delta0)) = Ptrofs.unsigned o1 + delta0) by (eapply Mem.address_inject; eauto).
  edestruct Mem.loadbytes_inject as (bytes2 & L2 & I2); [exact SM | exact LB | eassumption | ].
  edestruct Mem.storebytes_mapped_inject as (m2 & S2 & I3); [exact SM | exact A | eassumption | exact I2 | ].
  rewrite E2 in LB'. rewrite E1 in A'. congruence.
- assert (NIL: forall m b ofs bytes, Mem.loadbytes m b ofs (Ptrofs.unsigned n) = Some bytes -> bytes = nil).
  { intros * L. apply Mem.loadbytes_length in L. rewrite Z_to_nat_neg in L by lia. destruct bytes0; auto; discriminate. }
  apply NIL in LB. apply NIL in LB'. subst. inv IP. eapply Mem.storebytes_empty_inject; eauto.
Qed.

Lemma text_length_same: forall j m m' b b' d, Mem.inject j m m' -> j b = Some (b', d) ->
  forall n i k, text_length n m b i = Some k -> text_length n m' b' (i + d) = Some k.
Proof.
  intros * I J. induction n; simpl; intros i k L; [discriminate | ].
  destruct (Mem.load _ m _ _) as [v | ] eqn:E; [ | discriminate].
  destruct (Mem.load_inject _ _ _ _ _ _ _ _ _ I E J) as (v2 & E2 & I2). rewrite E2. destruct v; try discriminate. inv I2.
  destruct (Int.eq i0 Int.zero); auto. destruct (text_length n m b (i + 1)) as [k1 | ] eqn:T; [ | discriminate].
  apply IHn in T. replace (i + d + 1) with (i + 1 + d) by lia. rewrite T. exact L.
Qed.

Lemma unchanged_inject: forall j P m1 m2 m2', Mem.inject j m1 m2 -> Mem.unchanged_on P m2 m2' ->
  (forall b b' d ofs, j b = Some (b', d) -> P b' ofs) -> Mem.inject j m1 m2'.
Proof.
  intros * I U H. destruct I as [[I1 I2 I3] F M N R PI]. destruct U as [UN UP UC].
  assert (V: forall b, Mem.valid_block m2 b -> Mem.valid_block m2' b) by (unfold Mem.valid_block; intros; extlia).
  constructor; auto.
- constructor; auto.
  + intros * J X. apply UP; eauto.
  + intros * J X. rewrite UC; eauto.
- eauto.
- intros * J X. eapply PI; eauto. apply UP; eauto.
Qed.

Lemma repeat_undef: forall n o c x, ZMap.get x (Mem.setN (repeat Undef n) o c) = Undef \/ ZMap.get x (Mem.setN (repeat Undef n) o c) = ZMap.get x c.
Proof.
  induction n; simpl; intros; auto. destruct (IHn (o + 1) (ZMap.set o Undef c) x) as [E | E]; auto. rewrite E, ZMap.gsspec. destruct (ZIndexed.eq x o); auto.
Qed.

Lemma repeat_inside: forall n o c x, o <= x < o + Z.of_nat n -> ZMap.get x (Mem.setN (repeat Undef n) o c) = Undef.
Proof.
  induction n; intros * R; [lia | ]. cbn [repeat Mem.setN]. destruct (zeq x o) as [-> | ]; [ | apply IHn; lia].
  rewrite Mem.setN_outside by lia. apply ZMap.gss.
Qed.

(** If less is known, a real memory still fits. *)

Lemma less_inject: forall j m m' m1, Mem.inject j m m' -> (forall b, Mem.valid_block m b -> Mem.valid_block m1 b) ->
  (forall b o k q, Mem.perm m b o k q <-> Mem.perm m1 b o k q) ->
  (forall b o, ZMap.get o (Mem.mem_contents m1)!!b = Undef \/ ZMap.get o (Mem.mem_contents m1)!!b = ZMap.get o (Mem.mem_contents m)!!b) ->
  Mem.inject j m1 m'.
Proof.
  intros * I V P CO. assert (P1: forall b o k q, Mem.perm m b o k q -> Mem.perm m1 b o k q) by apply P.
  assert (P2: forall b o k q, Mem.perm m1 b o k q -> Mem.perm m b o k q) by apply P.
  destruct I as [[I1 I2 I3] F M N R PI]. constructor.
- constructor.
  + intros. eapply I1; eauto.
  + intros * J SZ RP. eapply I2; eauto. intros z Z. apply P2. eapply RP; eauto.
  + intros * J X. destruct (CO b1 ofs) as [E | E]; rewrite E; [constructor | eauto].
- intros x X. apply F. intros Y. apply X, V, Y.
- exact M.
- intros b1 b1' d1 b2 b2' d2 o1 o2 NE J1 J2 X1 X2. eapply N; eauto.
- intros * J X. eapply R; eauto. destruct X; eauto.
- intros * J X. destruct (PI _ _ _ _ _ _ J X) as [Y | Y]; auto.
- eauto.
Qed.

Lemma forget_same: forall j m m' b o v' n w m1 m1', Mem.inject j m m' -> Val.inject j (Vptr b o) v' -> forget m b o (Ptrofs.unsigned n) = Some m1 ->
  wrote m' v' w m1' -> w = Vptrofs n -> Mem.inject j m1 m1'.
Proof.
  unfold forget, wrote; intros * I V W W' ->. destruct (zle _ _); [ | discriminate]. inv V. destruct W' as (l0 & LE & W').
  specialize (LE n eq_refl). set (nn := Z.to_nat (Ptrofs.unsigned n)) in *. set (z := Ptrofs.unsigned o) in *.
  assert (LN: Z.of_nat (List.length l0) <= Z.of_nat nn) by (unfold nn; pose proof (Ptrofs.unsigned_range n); lia).
  assert (IM: Mem.inject j m1 m').
  { eapply less_inject; [exact I | eapply Mem.storebytes_valid_block_1; eauto | | ].
    - split; [eapply Mem.perm_storebytes_1; eauto | eapply Mem.perm_storebytes_2; eauto].
    - intros b1 o1. rewrite (Mem.storebytes_mem_contents _ _ _ _ _ W). rewrite PMap.gsspec. destruct (peq b1 b) as [-> | ]; [apply repeat_undef | auto]. }
  (* the same bytes once more, but only as many as the real call wrote *)
  destruct (Mem.range_perm_storebytes m1 b z (repeat Undef (List.length l0))) as (m2 & W2).
  { intros i R. rewrite repeat_length in R. eapply Mem.perm_storebytes_1; [exact W | ]. apply Mem.storebytes_range_perm in W. apply W. rewrite repeat_length. lia. }
  assert (I2: Mem.inject j m2 m1').
  { destruct l0 as [ | y l0]; [exact (Mem.storebytes_empty_inject _ _ _ _ _ _ _ _ _ IM W2 W') | ].
    assert (A: Ptrofs.unsigned (Ptrofs.add o (Ptrofs.repr delta)) = z + delta).
    { eapply Mem.address_inject; [exact I | | eassumption]. apply Mem.storebytes_range_perm in W. eapply Mem.perm_implies; [apply W; rewrite repeat_length; cbn [List.length] in LN; lia | constructor]. }
    edestruct Mem.storebytes_mapped_inject with (bytes2 := y :: l0) as (n2 & S2 & I2); [exact IM | exact W2 | eassumption | | rewrite A in W'; congruence].
    clear. generalize (y :: l0) as l1. induction l1; simpl; constructor; auto. constructor. }
  eapply less_inject; [exact I2 | eapply Mem.storebytes_valid_block_2; eauto | | ].
- split; [eapply Mem.perm_storebytes_2; eauto | eapply Mem.perm_storebytes_1; eauto].
- intros b1 o1. rewrite (Mem.storebytes_mem_contents _ _ _ _ _ W2). rewrite PMap.gsspec. destruct (peq b1 b) as [-> | ]; [ | auto].
  destruct (zlt o1 z); [right; rewrite Mem.setN_outside by lia; auto | ].
  destruct (zlt o1 (z + Z.of_nat (List.length l0))); [ | right; rewrite Mem.setN_outside by (rewrite repeat_length; lia); auto].
  left. rewrite (Mem.storebytes_mem_contents _ _ _ _ _ W). rewrite PMap.gss. apply repeat_inside. lia.
Qed.

(** A block of unknown size. No other block here stands for the same one. *)

Definition alone (j: meminj) (m: mem) (b: block) : Prop :=
  (exists b', j b = Some (b', 0) /\ forall b1 d, j b1 = Some (b', d) -> b1 = b) /\ forall o k q, Mem.perm m b o k q -> - header <= o < 0.

Lemma alone_write: forall j m m' b o v' w m1', Mem.inject j m m' -> alone j m b -> Val.inject j (Vptr b o) v' -> wrote m' v' w m1' -> Mem.inject j m m1'.
Proof.
  unfold wrote; intros * I [(b' & J & O) P] V W. inv V. rewrite J in *. match goal with X: Some _ = Some _ |- _ => inv X end. destruct W as (l & _ & W).
  eapply Mem.storebytes_outside_inject; [exact I | | exact W]. intros b1 d ofs J1 P1 R. pose proof (O _ _ J1). subst b1. rewrite J in J1. inv J1.
  apply P in P1. rewrite Ptrofs.add_zero in R. pose proof (Ptrofs.unsigned_range o). lia.
Qed.

Lemma alone_store: forall j m m' b o b1 o1 c v m1', Mem.inject j m m' -> alone j m b -> Val.inject j (Vptr b o) (Vptr b1 o1) ->
  Mem.store c m' b1 (Ptrofs.unsigned o1) v = Some m1' -> Mem.inject j m m1'.
Proof.
  intros * I [(b' & J & O) P] V W. inv V. rewrite J in *. match goal with X: Some _ = Some _ |- _ => inv X end.
  eapply Mem.store_outside_inject; [exact I | | exact W]. intros b2 d ofs J1 P1 R. pose proof (O _ _ J1). subst b2. rewrite J in J1. inv J1.
  apply P in P1. rewrite Ptrofs.add_zero in R. pose proof (Ptrofs.unsigned_range o). lia.
Qed.

(** What may happen to the memory here: permissions of old blocks can only go. *)

Definition fewer (m m1: mem) : Prop :=
  (forall b, Mem.valid_block m b -> Mem.valid_block m1 b) /\ forall b o k q, Mem.valid_block m b -> Mem.perm m1 b o k q -> Mem.perm m b o k q.

Lemma fewer_refl: forall m, fewer m m. Proof. split; auto. Qed.

Lemma fewer_trans: forall m1 m2 m3, fewer m1 m2 -> fewer m2 m3 -> fewer m1 m3.
Proof. intros * [A B] [C D]. split; eauto. Qed.

Lemma fewer_store: forall c m b o v m1, Mem.store c m b o v = Some m1 -> fewer m m1.
Proof. intros * S. split; intros; [eapply Mem.store_valid_block_1; eauto | eapply Mem.perm_store_2; eauto]. Qed.

Lemma fewer_bytes: forall m b o l m1, Mem.storebytes m b o l = Some m1 -> fewer m m1.
Proof. intros * S. split; intros; [eapply Mem.storebytes_valid_block_1; eauto | eapply Mem.perm_storebytes_2; eauto]. Qed.

Lemma fewer_free: forall m b lo hi m1, Mem.free m b lo hi = Some m1 -> fewer m m1.
Proof. intros * S. split; intros; [eapply Mem.valid_block_free_1; eauto | eapply Mem.perm_free_3; eauto]. Qed.

Lemma fewer_alloc: forall m lo hi m1 b, Mem.alloc m lo hi = (m1, b) -> fewer m m1.
Proof. intros * A. split; intros; [eapply Mem.valid_block_alloc; eauto | eapply Mem.perm_alloc_4; eauto]. intros ->. eapply Mem.fresh_block_alloc; eauto. Qed.

Lemma fewer_give: forall m sz m1 b, give m sz = Some (m1, b) -> fewer m m1.
Proof.
  unfold give; intros * G. destruct (Mem.alloc _ _ _) as [ma ba] eqn:A. destruct (Mem.store _ _ _ _ _) eqn:ST; inv G.
  eauto using fewer_trans, fewer_alloc, fewer_store.
Qed.

Lemma fewer_release: forall m b m1, release m b = Some m1 -> fewer m m1.
Proof. unfold release; intros. destruct (size_of m b); [eauto using fewer_free | discriminate]. Qed.

Lemma fewer_forget: forall m b o n m1, forget m b o n = Some m1 -> fewer m m1.
Proof. unfold forget; intros. destruct (zle _ _); [eauto using fewer_bytes | discriminate]. Qed.

Lemma fewer_next: forall p texts s s1, next p texts s = Some s1 -> fewer (memory s) (memory s1).
Proof.
  assert (FL: forall l m m1, Mem.free_list m l = Some m1 -> fewer m m1).
  { induction l as [ | [[b lo] hi] l]; simpl; intros * F; [inv F; apply fewer_refl | ].
    destruct (Mem.free m b lo hi) eqn:E; [ | discriminate]. eauto using fewer_trans, fewer_free. }
  assert (R: forall p v k e m s1, return_ p v k e m = Some s1 -> fewer m (memory s1)).
  { unfold return_; intros * X. destruct (Mem.free_list _ _) eqn:F; inv X. simpl. eauto. }
  assert (V: forall p l e m e1 m1, variables p l e m = Some (e1, m1) -> fewer m m1).
  { intros p. induction l as [ | [x ty] l]; simpl; intros * X; [inv X; apply fewer_refl | ]. destruct (zle _ _); [ | discriminate].
    destruct (Mem.alloc _ _ _) eqn:A. eauto using fewer_trans, fewer_alloc. }
  assert (AS: forall p ty m b o v m1, assign p ty m b o v = Some m1 -> fewer m m1).
  { unfold assign; intros * X. destruct (access_mode ty); try discriminate; [unfold Mem.storev in X; destruct (zle _ _); [eauto using fewer_store | discriminate] | ].
    destruct v; try discriminate. destruct (Mem.loadbytes _ _ _ _); [eauto using fewer_bytes | discriminate]. }
  intros * N. destruct s as [f s k e le m | [f | ] args k m | v k m]; simpl in N; try discriminate.
- destruct s; try discriminate; try (inv N; apply fewer_refl); simpl.
  + destruct k; try (inv N; apply fewer_refl); eapply R; exact N.
  + destruct (fst (both _ _ _ _ _ _)) as [[[b o] [ | ]] | ];
      [destruct (assign _ _ _ _ _ _) eqn:A; inv N; eapply AS; exact A | destruct (elsewhere _ _ _); inv N; apply fewer_refl ..].
  + destruct e0; try discriminate. destruct t; try discriminate. destruct (e!i); [discriminate | ]. destruct ((prog_defmap p)!i) as [[[ | ] | ] | ]; inv N. apply fewer_refl.
  + destruct (bool_val _ _ _); inv N. apply fewer_refl.
  + destruct k; inv N; apply fewer_refl.
  + destruct k; inv N; apply fewer_refl.
  + destruct o; eapply R; exact N.
  + destruct (sem_switch_arg _ _); inv N. apply fewer_refl.
- destruct (variables _ _ _ _) as [[e m1] | ] eqn:E; [ | discriminate]. destruct (bind_parameter_temps _ _ _); inv N. simpl. eapply V; exact E.
- destruct k; inv N. apply fewer_refl.
Qed.

Lemma alone_more: forall j j1 m m1 m' b, Mem.inject j m m' -> inject_incr j j1 -> only_new j j1 m' -> fewer m m1 -> alone j m b -> alone j1 m1 b.
Proof.
  intros * I IN NW [_ FW] [(b' & J & O) P]. split; [exists b'; split; auto | ].
- intros b1 d J1. destruct (NW _ _ _ J1) as [X | [X _]]; [eauto | ]. destruct X. exact (Mem.valid_block_inject_2 _ _ _ _ _ _ J I).
- intros * X. eapply P, FW; [exact (Mem.valid_block_inject_1 _ _ _ _ _ _ J I) | exact X].
Qed.

Lemma fewer_outcomes: forall ef args m l r, outcomes ef args m l = Some r -> forall v m1 l1, In (v, m1, l1) r -> fewer m m1.
Proof.
  intros * O v m1 l1 I.
  assert (RN: forall b sz mb bn, renew m b sz = Some (mb, bn) -> fewer m mb).
  { unfold renew; intros * X. destruct (size_of m b); [ | discriminate]. destruct (give m sz) as [[ma ba] | ] eqn:G; [ | discriminate].
    destruct (Mem.loadbytes _ _ _ _); [ | discriminate]. destruct (Mem.storebytes _ _ _ _) eqn:W; [ | discriminate].
    destruct (release _ _) eqn:F; inv X.
    eapply fewer_trans; [eapply fewer_give; eauto | eapply fewer_trans; [eapply fewer_bytes; eauto | eapply fewer_release; eauto]]. }
  assert (CP: forall b o b1 o1 n mb, copy m b o b1 o1 n = Some mb -> fewer m mb).
  { unfold copy; intros * X. destruct (Mem.loadbytes _ _ _ _); [eauto using fewer_bytes | discriminate]. }
  unfold outcomes in O.
  repeat (first [discriminate O
    | match type of O with
      | Some _ = Some _ => inv O; simpl in I; intuition (try match goal with X: (_, _, _) = (_, _, _) |- _ => inv X end); eauto using fewer_refl, fewer_give, fewer_release
      | (if ?x then _ else _) = _ => destruct x eqn:?
      | match ?x with _ => _ end = _ => destruct x eqn:? end]).
Qed.

(** *** One step *)

Section PROOF.

Variables (p: program) (texts: PTree.t block) (check: node -> bool) (short: bool).
Let ge := globalenv p.
Hypothesis C: as_in_C p.
Hypothesis STAY: texts_stay p.
Hypothesis TG: forall x b, texts!x = Some b -> exists v, (prog_defmap p)!x = Some (Gvar v) /\ text v <> None.
Variable K: cont.
Hypothesis KK: is_call_cont K.

(** Such a call never returns. *)

Definition lost (r: state) : Prop :=
  (exists o f e le s k, ends_here p e s = true /\ (height K <= height k)%nat /\ over (Kcall o f e le (Kseq s k)) (cont_in r))
  \/ match r with
     | State _ s k e _ _ =>
         (ends_here p e s = true /\ (height K <= height k)%nat)
         \/ (s = Sskip /\ exists s1 k1, k = Kseq s1 k1 /\ ends_here p e s1 = true /\ (height K <= height k1)%nat)
     | Callstate (External (EF_external name _) _ _ _) _ _ _ => is_name name enders = true
     | _ => False end.

Lemma lost_returned: forall r, lost r -> ~ returned K r.
Proof.
  intros r L (v & m & ->). destruct L as [(o & f & e & le & s & k & _ & H & O) | []]. simpl in O. apply over_height in O. simpl in O. lia.
Qed.

Lemma callee_is: forall e le m g ty1 ty2 cc v fd fd1, e!g = None -> (prog_defmap p)!g = Some (Gfun fd1) ->
  eval_expr ge e le m (Evar g (Tfunction ty1 ty2 cc)) v -> Genv.find_funct ge v = Some fd -> fd = fd1.
Proof using.
  intros * E D V FF. inv V. match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end; [congruence | ].
  match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end; try discriminate.
  simpl in FF. destruct (Ptrofs.eq_dec _ _); [ | discriminate].
  apply Genv.find_def_symbol in D. destruct D as (b1 & D1 & D2).
  match goal with X: Genv.find_symbol _ g = Some ?b2 |- _ =>
    assert (b2 = b1) by (assert (Z: Genv.find_symbol ge g = Some b1) by exact D1; congruence); subst b2 end.
  apply Genv.find_funct_ptr_iff in FF.
  assert (Z: Genv.find_def (globalenv p) b1 = Some (Gfun fd1)) by exact D2.
  assert (Z1: Genv.find_def (globalenv p) b1 = Some (Gfun fd)) by exact FF. congruence.
Qed.

Lemma lost_step: forall r r1, lost r -> may_step ge r r1 -> lost r1.
Proof using C.
  intros r r1 L ST. destruct ST as [r t r1 ST | ].
- destruct L as [(o & f & e & le & s & k & E & H & O) | L].
  + destruct (classic (returned (Kcall o f e le (Kseq s k)) r)) as [(v & m & ->) | NR].
    * inv_loose ST. right. right. split; auto. exists s, k. auto.
    * left. exists o, f, e, le, s, k. split; [exact E | ]. split; [exact H | ]. eapply step_over; eauto.
  + destruct r as [f s k e le m | fd args k m | ]; [ | | contradiction].
    * destruct L as [[E H] | (-> & s1 & k1 & -> & E & H)].
      -- destruct s; try discriminate.
         2: { inv_loose ST; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end).
              right. left. split; [exact E | simpl; lia]. }
         simpl in E. destruct e0; try discriminate. destruct t0; try discriminate.
         destruct (e!i) eqn:EI; [discriminate | ]. destruct ((prog_defmap p)!i) as [[[ | ef t2 t3 c2] | ] | ] eqn:D; try discriminate.
         destruct ef; try discriminate.
         inv_loose ST; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end).
         match goal with X: eval_expr _ _ _ _ _ _ |- _ => eapply callee_is in X; eauto end. subst. right. exact E.
      -- inv_loose ST; try contradiction. right. left. auto.
    * destruct fd as [ | [ | | | | | | | | | | | ] ? ? ?]; try contradiction.
      inv_loose ST. exfalso. eapply (ending _ C); eauto.
- left. destruct L as [L | []]. exact L.
Qed.

(** The arguments of a call of a function without a body: a real call may have more. *)

Definition begins (j: meminj) (args args': list val) : Prop :=
  exists l more, args' = (l ++ more)%list /\ list_forall2 (Val.inject j) args l.

Definition covers (j: meminj) (s r: state) : Prop :=
  match s with
  | Callstate (External _ _ _ _ as fd) args k m =>
      match r with
      | Callstate fd' args' k' m' => fd' = fd /\ same_cont K j k k' /\ begins j args args' /\ Mem.inject j m m'
      | _ => False end
  | _ => same K j s r
  end.

Lemma arguments_begin: forall j e e' le le' m m', same_env j e e' -> same_temps j le le' -> Mem.inject j m m' -> seen p texts j ->
  forall al tl vl, eval_exprlist ge e' le' m' al tl vl -> forall tys, extends tys tl -> begins j (arguments p texts e le m al tys) vl.
Proof.
  intros * E T M TX. induction 1; intros tys1 X.
- destruct tys1 as [ | ty1 tys1]; [ | specialize (X O ty1 eq_refl); discriminate].
  exists nil, nil. split; auto. destruct al; constructor.
- destruct tys1 as [ | ty1 tys1]; [exists nil; eexists; split; [reflexivity | constructor] | ].
  pose proof (X O ty1 eq_refl) as Y. inv Y. destruct (IHeval_exprlist tys1) as (l & more & -> & L).
  { intros i ty2 Z. exact (X (S i) ty2 Z). }
  exists (v2 :: l), more. split; auto. simpl. constructor; auto. eapply converted_same; eauto.
Qed.

Lemma image: forall j b b' d, seen p texts j -> clear p texts j -> j b = Some (b', d) ->
  forall x v, Genv.find_symbol ge x = Some b' -> (prog_defmap p)!x = Some (Gvar v) -> text v <> None.
Proof using TG.
  intros * _ CL J x v F D. pose proof (CL _ _ _ _ J F) as T. destruct (TG _ _ T) as (v1 & D1 & N). congruence.
Qed.

Definition owned (j: meminj) (l: list block) : Prop := forall b, In b l -> exists b', j b = Some (b', 0).

(** What is known after a call of a function without a body. *)

Lemma outcome_same: forall ef tys res cc args args' j m m' k k' t v' m1' l r,
  outcomes ef args m l = Some r -> begins j args args' -> Mem.inject j m m' -> seen p texts j -> clear p texts j -> symbols_valid p m' -> owned j l ->
  external_call ef ge args' m' t v' m1' ->
  exists v m1 l1 j1, In (v, m1, l1) r /\ inject_incr j j1 /\ only_new j j1 m' /\ clear p texts j1 /\ Val.inject j1 v v' /\ Mem.inject j1 m1 m1' /\ owned j1 l1
    /\ (forall b b', In b l -> j b = Some (b', 0) -> In b l1 \/ freed m1' b' Ptrofs.zero)
    /\ (forall b', gives (Callstate (External ef tys res cc) args' k' m') (Returnstate v' k m1') b' -> exists b, In b l1 /\ j1 b = Some (b', 0)).
Proof using C TG.
  intros * O (a1 & more & -> & A) M TX CL UP OW EC.
  (* a new block *)
  assert (NEW: forall j1 b b' (l0: list block), inject_incr j j1 -> j1 b = Some (b', 0) -> (forall x, x <> b -> j1 x = j x) -> ~ Mem.valid_block m' b' ->
    (forall x, In x l0 -> In x l) -> clear p texts j1 /\ owned j1 (b :: l0)).
  { intros * IN J1 OT N SUB. split.
    - intros x x' d y J F. destruct (eq_block x b) as [-> | NE]; [ | rewrite OT in J by exact NE; eapply CL; eauto].
      exfalso. apply N. rewrite J1 in J. inv J. eapply UP; eauto.
    - intros x [<- | I]; [eauto | ]. destruct (OW x) as (x' & J); auto. exists x'. auto. }
  assert (NW0: only_new j j m') by (intros ? ? ? ?; left; assumption).
  assert (NW1: forall j1 b b', j1 b = Some (b', 0) -> (forall x, x <> b -> j1 x = j x) -> ~ Mem.valid_block m' b' -> only_new j j1 m').
  { intros * J1 OT N x x' d J. destruct (eq_block x b) as [-> | NE]; [right | left; rewrite <- OT; auto].
    rewrite J1 in J. inv J. split; [exact N | ]. intros x1 d1 J2. destruct (eq_block x1 b) as [ | NE]; [auto | ]. rewrite OT in J2 by exact NE.
    destruct N. eapply Mem.valid_block_inject_2; eauto. }
  assert (SAME: exists j1, j1 = j) by eauto. destruct SAME as (j0 & E0).
  assert (REMOVED: forall b b' m2, j b = Some (b', 0) -> freed m2 b' Ptrofs.zero ->
    forall x x', In x l -> j x = Some (x', 0) -> In x (without b l) \/ freed m2 x' Ptrofs.zero).
  { intros * J F x x' I J'. destruct (eq_block x b) as [-> | NE]; [right; congruence | left; apply in_in_remove; auto]. }
  assert (SUB: forall b x, In x (without b l) -> In x l) by (intros b x I; apply in_remove in I; apply I).
  assert (FAIL: v' = Vnullptr -> m1' = m' -> In (Vnullptr, m, l) r -> exists v m1 l1 j1, In (v, m1, l1) r /\ inject_incr j j1 /\ only_new j j1 m' /\ clear p texts j1 /\ Val.inject j1 v v' /\ Mem.inject j1 m1 m1' /\ owned j1 l1
    /\ (forall b b', In b l -> j b = Some (b', 0) -> In b l1 \/ freed m1' b' Ptrofs.zero)
    /\ (forall b', gives (Callstate (External ef tys res cc) (a1 ++ more) k' m') (Returnstate v' k m1') b' -> exists b, In b l1 /\ j1 b = Some (b', 0))).
  { intros -> -> I. exists Vnullptr, m, l, j. split; [exact I | ]. split; [apply inject_incr_refl | ]. split; [exact NW0 | ]. split; [exact CL | ].
    split; [unfold Vnullptr; destruct Archi.ptr64; constructor | ]. split; [exact M | ]. split; [exact OW | ]. split; [auto | ].
    intros b' G. unfold gives, Vnullptr in G. destruct Archi.ptr64; contradiction. }
  assert (GIVEN: forall sz mb b b', give m sz = Some (mb, b) -> give m' sz = Some (m1', b') -> v' = Vptr b' Ptrofs.zero -> In (Vptr b Ptrofs.zero, mb, b :: l) r ->
    exists v m1 l1 j1, In (v, m1, l1) r /\ inject_incr j j1 /\ only_new j j1 m' /\ clear p texts j1 /\ Val.inject j1 v v' /\ Mem.inject j1 m1 m1' /\ owned j1 l1
    /\ (forall b b', In b l -> j b = Some (b', 0) -> In b l1 \/ freed m1' b' Ptrofs.zero)
    /\ (forall b', gives (Callstate (External ef tys res cc) (a1 ++ more) k' m') (Returnstate v' k m1') b' -> exists b, In b l1 /\ j1 b = Some (b', 0))).
  { intros * G G' -> I. destruct (give_same _ _ _ _ _ _ _ _ M G G') as (j1 & IN & J1 & OT & _ & N & I1).
    destruct (NEW j1 b b' l IN J1 OT N (fun x H => H)) as [N1 N2].
    exists (Vptr b Ptrofs.zero), mb, (b :: l), j1. split; [exact I | ]. split; [exact IN | ]. split; [eauto | ]. split; [exact N1 | ].
    split; [econstructor; eauto | ]. split; [exact I1 | ]. split; [exact N2 | ]. split; [simpl; auto | ].
    intros b1 [-> _]. exists b. split; [left; auto | exact J1]. }
  assert (STAYS: forall v mb, r = (v, mb, l) :: nil -> Val.inject j v v' -> Mem.inject j mb m1' -> ef <> EF_malloc -> (forall sg, ef <> EF_external "realloc" sg) ->
    exists v m1 l1 j1, In (v, m1, l1) r /\ inject_incr j j1 /\ only_new j j1 m' /\ clear p texts j1 /\ Val.inject j1 v v' /\ Mem.inject j1 m1 m1' /\ owned j1 l1
    /\ (forall b b', In b l -> j b = Some (b', 0) -> In b l1 \/ freed m1' b' Ptrofs.zero)
    /\ (forall b', gives (Callstate (External ef tys res cc) (a1 ++ more) k' m') (Returnstate v' k m1') b' -> exists b, In b l1 /\ j1 b = Some (b', 0))).
  { intros * -> V MB N1 N2. exists v, mb, l, j. split; [left; auto | ]. split; [apply inject_incr_refl | ]. do 6 (split; [auto | ]).
    intros b' G. destruct v'; try contradiction. destruct G as [_ [G | (sg & G)]]; [contradiction | destruct (N2 _ G)]. }
  clear j0 E0.
  destruct ef; cbn [outcomes] in O; try discriminate O.
- (* a function of the C library *)
  destruct (String.eqb name "realloc") eqn:RE; [apply String.eqb_eq in RE; subst name | ].
  + inv A; [discriminate | ]. match goal with X: list_forall2 _ _ _ |- _ => inv X end; [discriminate | ].
    match goal with X: Val.inject j a1 b1 |- _ => rename X into V1 | X: Val.inject j a0 b1 |- _ => rename X into V1 end.
    match type of O with match as_size ?w with _ => _ end = _ => destruct (as_size w) as [sz | ] eqn:Z1; [ | discriminate]; apply as_size_is in Z1; subst w end.
    match goal with X: Val.inject j (Vptrofs sz) _ |- _ => apply size_inject in X; subst end.
    destruct (Ptrofs.eq_dec sz Ptrofs.zero) as [ | NZ]; [discriminate | ].
    destruct (renewing _ C _ _ _ _ _ _ _ _ NZ EC) as [[-> ->] | (b2 & -> & RN)].
    * apply FAIL; auto. destruct a0; repeat (match type of O with (if ?x then _ else _) = _ => destruct x; try discriminate | match ?x with _ => _ end = _ => destruct x as [[? ?] | ]; try discriminate end); inv O; simpl; auto.
    * assert (NUL: a0 = Vnullptr -> (match give m sz with Some (m1, b1) => Some ((Vptr b1 Ptrofs.zero, m1, b1 :: l) :: (Vnullptr, m, l) :: nil) | None => None end) = Some r -> 
        exists b mb, give m sz = Some (mb, b) /\ In (Vptr b Ptrofs.zero, mb, b :: l) r).
      { intros _ X. destruct (give m sz) as [[mb b] | ]; inv X. exists b, mb. simpl. auto. }
      destruct (Val.eq a0 Vnullptr) as [EN | NN].
      { assert (X: exists b mb, give m sz = Some (mb, b) /\ In (Vptr b Ptrofs.zero, mb, b :: l) r).
        { apply NUL; auto. subst a0. unfold Vnullptr in *. destruct Archi.ptr64; exact O. }
        destruct X as (b & mb & G & I). subst a0. apply null_inject in V1. subst b1.
        assert (G': give m' sz = Some (m1', b2)) by (unfold Vnullptr in RN; destruct Archi.ptr64; exact RN).
        eapply GIVEN; eauto. }
      destruct a0; try discriminate. destruct (Ptrofs.eq_dec i Ptrofs.zero) as [-> | ]; [ | discriminate].
      destruct (in_dec eq_block b l) as [IL | ]; [ | discriminate]. destruct (renew m b sz) as [[mb bn] | ] eqn:R; inv O.
      destruct (OW _ IL) as (b' & J). inv V1. rewrite J in *. match goal with X: Some _ = Some _ |- _ => inv X end.
      destruct RN as [_ RN]. destruct (renew_same _ _ _ _ _ _ _ _ _ _ M J R RN) as (j1 & IN & J1 & OT & _ & N & I1).
      destruct (NEW j1 bn b2 (without b l) IN J1 OT N (SUB b)) as [N1 N2].
      exists (Vptr bn Ptrofs.zero), mb, (bn :: without b l), j1. split; [left; auto | ]. split; [exact IN | ]. split; [eauto | ]. split; [exact N1 | ].
      split; [econstructor; eauto | ]. split; [exact I1 | ]. split; [exact N2 | ]. split.
      { intros x x' I J'. destruct (REMOVED _ _ _ J (renew_freed _ _ _ _ _ RN) _ _ I J'); simpl; auto. }
      intros b1 [-> _]. exists bn. split; [left; auto | exact J1].
  + assert (NR: forall sg0, EF_external name sg <> EF_external "realloc" sg0) by (intros sg0 X; inv X; discriminate RE).
    destruct (is_name name copiers) eqn:CO.
    * destruct args as [ | [ | | | | | b o] [ | [ | | | | | b2 o2] [ | w args]]]; try discriminate.
      destruct (as_size w) as [n | ] eqn:Z1; [ | discriminate]. apply as_size_is in Z1. subst w.
      destruct (copy m b o b2 o2 n) as [mb | ] eqn:CP; inv O.
      inv A. match goal with X: list_forall2 _ _ _ |- _ => inv X end. match goal with X: list_forall2 _ _ _ |- _ => inv X end.
      match goal with X: Val.inject j (Vptrofs n) _ |- _ => apply size_inject in X; subst end.
      match goal with X: Val.inject j (Vptr b o) ?w |- _ => rename X into V1; assert (P1: exists b' o', w = Vptr b' o') by (inv V1; eauto); destruct P1 as (b' & o' & ->) end.
      match goal with X: Val.inject j (Vptr b2 o2) ?w |- _ => rename X into V2; assert (P1: exists b' o', w = Vptr b' o') by (inv V2; eauto); destruct P1 as (b2' & o2' & ->) end.
      destruct (copying _ C _ _ _ _ _ _ _ _ _ _ _ _ CO EC) as [CP' ->].
      eapply STAYS; [reflexivity | exact V1 | exact (copy_same _ _ _ _ _ _ _ _ _ _ _ _ _ _ M V1 V2 CP CP') | discriminate | exact NR].
    * destruct (is_name name readers) eqn:RD.
      -- inv O. assert (MI: Mem.inject j m m1').
         { eapply unchanged_inject; [exact M | eapply reading; eauto | ]. simpl. intros * J x v. eapply image; eauto. }
         eapply STAYS; [reflexivity | | exact MI | discriminate | exact NR].
         destruct args as [ | [ | | | | | b o] args]; auto. destruct (String.eqb name "strlen") eqn:SL; auto.
         apply String.eqb_eq in SL. subst name. destruct (text_length longest m b (Ptrofs.unsigned o)) as [n | ] eqn:TL; auto.
         inv A. match goal with X: Val.inject j (Vptr b o) _ |- _ => inv X end.
         assert (AD: Ptrofs.unsigned (Ptrofs.add o (Ptrofs.repr delta)) = Ptrofs.unsigned o + delta).
         { eapply Mem.address_inject; [exact M | | eassumption]. rewrite longest_more in TL. cbn [text_length] in TL.
           destruct (Mem.load Mint8unsigned m b (Ptrofs.unsigned o)) eqn:LD; [ | discriminate].
           apply Mem.load_valid_access in LD. destruct LD as [LD _]. eapply Mem.perm_implies; [apply LD; simpl; lia | constructor]. }
         rewrite (measuring _ C _ _ _ _ _ _ _ _ longest n EC).
         { unfold Vptrofs. destruct Archi.ptr64; constructor. }
         rewrite AD. eapply text_length_same; eauto.
      -- destruct (is_name name enders) eqn:EN; [ | discriminate]. exfalso. eapply (ending _ C); eauto.
- (* malloc *)
  destruct args as [ | w args]; [discriminate | ]. destruct (as_size w) as [sz | ] eqn:Z1; [ | discriminate]. apply as_size_is in Z1. subst w.
  inv A. match goal with X: Val.inject j (Vptrofs sz) _ |- _ => apply size_inject in X; subst end.
  destruct (give m sz) as [[mb b] | ] eqn:G; inv O. destruct (malloc_gives _ _ _ _ _ _ _ EC eq_refl) as (b' & G' & ->).
  eapply GIVEN; [exact G | exact G' | reflexivity | left; reflexivity].
- (* free *)
  destruct args as [ | w args]; [discriminate | ]. inv A. match goal with X: Val.inject j w _ |- _ => rename X into V1 end.
  destruct (Val.eq w Vnullptr) as [EN | NN].
  { assert (r = (Vundef, m, l) :: nil) by (subst w; unfold Vnullptr in O; destruct Archi.ptr64; congruence). subst w r.
    apply null_inject in V1. subst. apply free_null in EC; [ | reflexivity]. subst m1'.
    eapply STAYS; [reflexivity | auto | exact M | discriminate | discriminate]. }
  destruct w; try discriminate. destruct (Ptrofs.eq_dec i Ptrofs.zero) as [-> | ]; [ | discriminate].
  destruct (in_dec eq_block b l) as [IL | ]; [ | discriminate]. destruct (release m b) as [mb | ] eqn:R; inv O.
  destruct (OW _ IL) as (b' & J). inv V1. rewrite J in *. match goal with X: Some _ = Some _ |- _ => inv X end.
  destruct (free_releases _ _ _ _ _ _ _ EC eq_refl) as [R' ->].
  exists Vundef, mb, (without b l), j. split; [left; auto | ]. split; [apply inject_incr_refl | ]. split; [exact NW0 | ]. split; [exact CL | ]. split; [auto | ].
  split; [eapply release_same; eauto | ]. split; [intros x I; apply OW; eauto | ]. split; [ | intros ? []].
  intros x x' I J'. eapply REMOVED; eauto. eapply release_freed; eauto.
Qed.

(** The same if the size of a block is not known, or what is written. *)

Lemma more_same: forall ef tys res cc args args' j m m' k k' t v' m1' l u r,
  more_outcomes ef args m l u = Some r -> begins j args args' -> Mem.inject j m m' -> clear p texts j -> symbols_valid p m' -> owned j l ->
  (forall b, In b u -> alone j m b) -> external_call ef ge args' m' t v' m1' ->
  exists v m1 l1 u1 j1, In (v, m1, l1, u1) r /\ inject_incr j j1 /\ only_new j j1 m' /\ clear p texts j1 /\ Val.inject j1 v v' /\ Mem.inject j1 m1 m1' /\ owned j1 l1
    /\ (forall b, In b u1 -> alone j1 m1 b)
    /\ (forall b b', In b l -> j b = Some (b', 0) -> In b l1 \/ freed m1' b' Ptrofs.zero)
    /\ (forall b', gives (Callstate (External ef tys res cc) args' k' m') (Returnstate v' k m1') b' -> exists b, In b l1 /\ j1 b = Some (b', 0)).
Proof using C.
  intros * O (a1 & more & -> & A) M CL UP OW AL EC.
  assert (NW0: only_new j j m') by (intros ? ? ? ?; left; assumption).
  assert (STAYS: forall v mb, r = (v, mb, l, u) :: nil -> Val.inject j v v' -> Mem.inject j mb m1' -> fewer m mb -> ef <> EF_malloc -> (forall sg, ef <> EF_external "realloc" sg) ->
    exists v m1 l1 u1 j1, In (v, m1, l1, u1) r /\ inject_incr j j1 /\ only_new j j1 m' /\ clear p texts j1 /\ Val.inject j1 v v' /\ Mem.inject j1 m1 m1' /\ owned j1 l1
    /\ (forall b, In b u1 -> alone j1 m1 b)
    /\ (forall b b', In b l -> j b = Some (b', 0) -> In b l1 \/ freed m1' b' Ptrofs.zero)
    /\ (forall b', gives (Callstate (External ef tys res cc) (a1 ++ more) k' m') (Returnstate v' k m1') b' -> exists b, In b l1 /\ j1 b = Some (b', 0))).
  { intros * -> V MB FW N1 N2. exists v, mb, l, u, j. split; [left; auto | ]. split; [apply inject_incr_refl | ]. do 5 (split; [auto | ]).
    split; [intros b B; exact (alone_more _ _ _ _ _ _ M (inject_incr_refl _) NW0 FW (AL _ B)) | ]. split; [auto | ].
    intros b' G. destruct v'; try contradiction. destruct G as [_ [G | (sg & G)]]; [contradiction | destruct (N2 _ G)]. }
  destruct ef; cbn [more_outcomes] in O; try discriminate O.
- (* a function of the C library *)
  destruct (is_name name copiers) eqn:CO.
  + assert (NR: forall sg0, EF_external name sg <> EF_external "realloc" sg0) by (intros sg0 X; inv X; discriminate CO).
    destruct args as [ | [ | | | | | b o] [ | [ | | | | | b2 o2] [ | w args]]]; try discriminate.
    destruct (as_size w) as [n | ] eqn:Z1; [ | discriminate]. apply as_size_is in Z1. subst w.
    inv A. match goal with X: list_forall2 _ _ _ |- _ => inv X end. match goal with X: list_forall2 _ _ _ |- _ => inv X end.
    match goal with X: Val.inject j (Vptrofs n) _ |- _ => apply size_inject in X; subst end.
    match goal with X: Val.inject j (Vptr b o) ?w |- _ => rename X into V1; assert (P1: exists b' o', w = Vptr b' o') by (inv V1; eauto); destruct P1 as (b' & o' & ->) end.
    match goal with X: Val.inject j (Vptr b2 o2) ?w |- _ => assert (P1: exists b' o', w = Vptr b' o') by (inv X; eauto); destruct P1 as (b2' & o2' & ->) end.
    destruct (copying _ C _ _ _ _ _ _ _ _ _ _ _ _ CO EC) as [CP ->].
    assert (W: wrote m' (Vptr b' o') (Vptrofs n) m1').
    { unfold copy in CP. destruct (Mem.loadbytes _ _ _ _) as [bytes0 | ] eqn:LB; [ | discriminate]. exists bytes0. split; [ | exact CP].
      intros n1 E. assert (n1 = n) by (apply (f_equal as_size) in E; rewrite !size_as in E; congruence). subst n1.
      rewrite (Mem.loadbytes_length _ _ _ _ _ LB). pose proof (Ptrofs.unsigned_range n). lia. }
    destruct (in_dec eq_block b u) as [IU | ].
    * inv O. eapply STAYS; [reflexivity | exact V1 | exact (alone_write _ _ _ _ _ _ _ _ M (AL _ IU) V1 W) | apply fewer_refl | discriminate | exact NR].
    * destruct (in_dec eq_block b2 u); [ | discriminate]. destruct (forget m b o _) as [mb | ] eqn:F; inv O.
      eapply STAYS; [reflexivity | exact V1 | exact (forget_same _ _ _ _ _ _ _ _ _ _ M V1 F W eq_refl) | eapply fewer_forget; eauto | discriminate | exact NR].
  + destruct (String.eqb name writer) eqn:WR; [ | discriminate]. apply String.eqb_eq in WR. subst name.
    destruct args as [ | v [ | v1 [ | v2 [ | [ | | | | | b1 o1] args]]]]; try discriminate.
    inv A. do 3 (match goal with X: list_forall2 _ _ _ |- _ => inv X end).
    match goal with X: Val.inject j (Vptr b1 o1) ?w |- _ => rename X into V4; assert (P1: exists b' o', w = Vptr b' o') by (inv V4; eauto); destruct P1 as (b1' & o1' & ->) end.
    match goal with X: Val.inject j v ?w, Y: Val.inject j v1 ?w1 |- _ => rename X into V1; rename Y into V2; set (dst := w) in *; set (len := w1) in * end.
    destruct (writing _ C _ _ _ _ _ _ _ _ _ _ _ EC) as (ma' & W1 & W2).
    match type of O with match ?x with _ => _ end = _ => destruct x as [ma | ] eqn:FA; [ | discriminate] end.
    destruct (forget ma b1 o1 list_size) as [mb | ] eqn:FB; inv O.
    assert (X: Mem.inject j ma ma' /\ fewer m ma).
    { assert (NUL: v = Vnullptr -> ma = m -> Mem.inject j ma ma' /\ fewer m ma).
      { intros -> ->. apply null_inject in V1. unfold wrote in W1. rewrite V1 in W1. unfold Vnullptr in W1. destruct Archi.ptr64; subst; auto using fewer_refl. }
      destruct (Val.eq v Vnullptr) as [EN | NN].
      { apply NUL; auto. subst v. unfold Vnullptr in FA. destruct Archi.ptr64; congruence. }
      destruct v as [ | | | | | b o]; try discriminate. destruct (in_dec eq_block b u) as [IU | ].
      - inv FA. split; [exact (alone_write _ _ _ _ _ _ _ _ M (AL _ IU) V1 W1) | apply fewer_refl].
      - destruct (as_size v1) as [n1 | ] eqn:Z1; [ | discriminate]. apply as_size_is in Z1. subst v1. apply size_inject in V2.
        split; [exact (forget_same _ _ _ _ _ _ _ _ _ _ M V1 FA W1 V2) | eapply fewer_forget; eauto]. }
    destruct X as [MA FW]. eapply STAYS; [reflexivity | auto | | eauto using fewer_trans, fewer_forget | discriminate | discriminate].
    exact (forget_same _ _ _ _ _ _ (Ptrofs.repr list_size) _ _ _ MA V4 FB W2 eq_refl).
- (* va_start *)
  destruct (String.eqb name starter) eqn:ST; [ | discriminate]. apply String.eqb_eq in ST. subst name.
  destruct args as [ | [ | | | | | b o] args]; try discriminate. destruct (forget m b o list_size) as [mb | ] eqn:F; inv O.
  inv A. match goal with X: Val.inject j (Vptr b o) ?w |- _ => rename X into V1; assert (P1: exists b' o', w = Vptr b' o') by (inv V1; eauto); destruct P1 as (b' & o' & ->) end.
  eapply STAYS; [reflexivity | auto | | eapply fewer_forget; eauto | discriminate | discriminate].
  exact (forget_same _ _ _ _ _ _ (Ptrofs.repr list_size) _ _ _ M V1 F (starting _ C _ _ _ _ _ _ _ _ EC) eq_refl).
- (* malloc *)
  destruct (give_any m) as [[mb b] | ] eqn:G; inv O. unfold give_any in G. destruct (Mem.alloc m _ _) as [ma ba] eqn:AM.
  destruct (Mem.store _ ma _ _ _) as [m2 | ] eqn:SA; inv G.
  simpl in EC. inversion EC as [sz m0 ma' b' m2' AR SR E1 E2]; subst.
  destruct (Mem.alloc_parallel_inject _ _ _ _ _ _ _ (- header) (Ptrofs.unsigned sz) M AM) as (j1 & mc & bc & A2 & M2 & IN & J1 & OT);
    [lia | pose proof (Ptrofs.unsigned_range sz); lia | ].
  assert (X: (mc, bc) = (ma', b')) by (rewrite <- A2; exact AR). inv X.
  assert (NV: ~ Mem.valid_block m' b') by (eapply Mem.fresh_block_alloc; eauto).
  edestruct Mem.store_mapped_inject with (v2 := Vptrofs sz) as (n & S2 & I2); [exact M2 | exact SA | exact J1 | constructor | ].
  rewrite Z.add_0_r in S2. pose proof (eq_trans (eq_sym S2) SR) as X. inv X.
  assert (NW: only_new j j1 m').
  { intros x x' d J. destruct (eq_block x b) as [-> | NE]; [right | left; rewrite <- OT; auto].
    rewrite J1 in J. inv J. split; [exact NV | ]. intros x1 d1 J2. destruct (eq_block x1 b) as [ | NE]; [auto | ]. rewrite OT in J2 by exact NE.
    destruct NV. eapply Mem.valid_block_inject_2; eauto. }
  exists (Vptr b Ptrofs.zero), mb, (b :: l), (b :: u), j1. split; [left; auto | ]. split; [exact IN | ]. split; [exact NW | ]. split; [ | split; [ | split; [exact I2 | split; [ | split; [ | split]]]]].
  + intros x x' d y J F. destruct (NW _ _ _ J) as [X | [X _]]; [eapply CL; eauto | ]. destruct X. eapply UP; eauto.
  + econstructor; eauto.
  + intros x [<- | I]; [eauto | ]. destruct (OW x I) as (x' & J). exists x'. auto.
  + intros x [<- | I].
    * split; [exists b'; split; [exact J1 | ] | ].
      -- intros x d J. destruct (eq_block x b) as [ | NE]; auto. rewrite OT in J by exact NE. exfalso. apply NV. eapply Mem.valid_block_inject_2; eauto.
      -- intros o k0 q X. eapply Mem.perm_alloc_3; [exact AM | ]. eapply Mem.perm_store_2; eauto.
    * exact (alone_more _ _ _ _ _ _ M IN NW (fewer_trans _ _ _ (fewer_alloc _ _ _ _ _ AM) (fewer_store _ _ _ _ _ _ SA)) (AL _ I)).
  + intros x x' I _. left. right. exact I.
  + intros x [-> _]. exists b. split; [left; auto | exact J1].
- (* free *)
  destruct args as [ | [ | | | | | b o] args]; try discriminate. destruct (Ptrofs.eq_dec o Ptrofs.zero) as [-> | ]; [ | discriminate].
  destruct (in_dec eq_block b l) as [IL | ]; [ | discriminate]. destruct (in_dec eq_block b u) as [IU | ]; [ | discriminate].
  destruct (Mem.free m b _ _) as [mb | ] eqn:F; inv O. pose proof (AL _ IU) as [(b' & J & O) P].
  inv A. match goal with X: Val.inject j (Vptr b _) _ |- _ => inv X end. rewrite J in *. match goal with X: Some _ = Some _ |- _ => inv X end.
  destruct (free_releases _ _ _ _ _ _ _ EC eq_refl) as [R' ->]. pose proof (release_freed _ _ _ R') as FR.
  unfold release in R'. destruct (size_of m' b2) as [sz | ]; [ | discriminate].
  exists Vundef, mb, (without b l), u, j. split; [left; auto | ]. split; [apply inject_incr_refl | ]. split; [exact NW0 | ]. split; [exact CL | ]. split; [auto | ].
  split; [ | split; [ | split; [ | split]]].
  + eapply Mem.free_right_inject; [eapply Mem.free_left_inject; eauto | exact R' | ]. intros b1 d o k0 q J1 P1 _. pose proof (O _ _ J1). subst b1.
    eapply Mem.perm_free_2; [exact F | | exact P1]. eapply P. eapply Mem.perm_free_3; eauto.
  + intros x I. apply in_remove in I. apply OW, I.
  + intros x I. exact (alone_more _ _ _ _ _ _ M (inject_incr_refl _) NW0 (fewer_free _ _ _ _ _ F) (AL _ I)).
  + intros x x' I J'. destruct (eq_block x b) as [-> | NE]; [right; congruence | left; apply in_in_remove; auto].
  + intros ? [].
Qed.

Lemma covers_same: forall j s r, same K j s r -> covers j s r.
Proof using.
  intros * SA. destruct s as [ | [f | ] args k m | ]; try exact SA. inv SA. simpl. do 2 (split; [auto | ]). split; auto.
  exists args', nil. rewrite app_nil_r. auto.
Qed.

Lemma covers_inside: forall j s r, covers j s r -> match s with Callstate (External _ _ _ _) _ _ _ => False | _ => True end -> same K j s r.
Proof using. intros * CV N. destruct s as [ | [f | ] args k m | ]; try exact CV. contradiction. Qed.

Lemma same_height: forall j k k', same_cont K j k k' -> (height K <= height k')%nat.
Proof using. induction 1; simpl; lia. Qed.

Lemma stops: forall j k, same_cont K j k K -> k = Kstop.
Proof using.
  assert (X: forall j k k', same_cont K j k k' -> k' = K -> k = Kstop); [ | eauto].
  destruct 1 as [ | s k k' S1 | s1 s2 k k' S1 | s1 s2 k k' S1 | k k' S1 | o f e e' le le' k k' _ _ S1]; intros E; auto;
  apply same_height in S1; rewrite <- E in S1; simpl in S1; lia.
Qed.

Lemma same_external: forall j s fd args k m, same K j s (Callstate fd args k m) -> exists args1 k1 m1, s = Callstate fd args1 k1 m1.
Proof using. intros * SA. inversion SA; subst; eauto. Qed.

Lemma ends_same: forall j e e' s, same_env j e e' -> ends_here p e s = true -> ends_here p e' s = true.
Proof using.
  intros * E H. induction s; try discriminate; [ | exact (IHs1 H)]. simpl in *. destruct e0; try discriminate. destruct t; try discriminate.
  specialize (E i). destruct (e!i) as [ | ]; [discriminate | ]. destruct (e'!i); [contradiction | exact H].
Qed.

(** The string literals are in a real memory. *)

Definition texts_in (m: mem) : Prop :=
  forall x v l b, (prog_defmap p)!x = Some (Gvar v) -> text v = Some l -> Genv.find_symbol ge x = Some b -> holds m b l.

Lemma texts_in_step: forall r r1, may_step ge r r1 -> texts_in (mem_of r) -> texts_in (mem_of r1).
Proof using STAY. intros * ST T. destruct ST as [r t r1 ST | ]; [ | exact T]. intros x v l b D X F. eapply holds_step; eauto. Qed.

(** Where a real run is, if it is not [lost]. *)

Record at_node (x: node) (j: meminj) (r: state) : Prop := {
  a_seen: seen p texts j;
  a_clear: clear p texts j;
  a_valid: symbols_valid p (memory r);
  a_covers: covers j (at_state x) r;
  a_owned: owned j (live x);
  a_texts: texts_in (mem_of r);
  a_alone: forall b, In b (unsized x) -> alone j (memory (at_state x)) b
}.

Lemma may_older: forall r r1, may_step ge r r1 -> older (memory r) (memory r1).
Proof using. intros * ST. destruct ST; [exact (older_step _ _ _ _ H) | apply older_refl]. Qed.

Lemma covers_inject: forall j s r, covers j s r -> Mem.inject j (memory s) (memory r).
Proof using.
  intros * CV. destruct s as [ | [ | ] | ]; simpl in CV; try (inversion CV; subst; assumption).
  destruct r; try contradiction. simpl. tauto.
Qed.

Lemma node_step: forall x l j r r1, nexts p texts check short x = Some l -> at_node x j r -> ~ returned K r -> may_step ge r r1 ->
  (short = true /\ lost r1) \/ exists x1 j1, In x1 l /\ inject_incr j j1 /\ only_new j j1 (memory r) /\ at_node x1 j1 r1
    /\ (forall b b', In b (live x) -> j b = Some (b', 0) -> In b (live x1) \/ freed (memory r1) b' Ptrofs.zero)
    /\ (forall b', gives r r1 b' -> exists b, In b (live x1) /\ j1 b = Some (b', 0)).
Proof using C TG KK STAY.
  intros * N [TX CL UP CV OW TI AL] NR ST. pose proof (texts_in_step _ _ ST TI) as TI1. pose proof (covers_inject _ _ _ CV) as MI.
  assert (UP1: symbols_valid p (memory r1)) by (intros y b F; exact (proj1 (may_older _ _ ST) _ (UP _ _ F))).
  unfold nexts in N. destruct (check x); [ | discriminate].
  assert (MOVE: forall s1 c j1, In (mk_node s1 (live x) (unsized x) c (dead x)) l -> inject_incr j j1 -> only_new j j1 (memory r) -> fewer (memory (at_state x)) (memory s1) -> clear p texts j1 -> covers j1 s1 r1 -> (forall b', ~ gives r r1 b') ->
    (short = true /\ lost r1) \/ exists x1 j1, In x1 l /\ inject_incr j j1 /\ only_new j j1 (memory r) /\ at_node x1 j1 r1
    /\ (forall b b', In b (live x) -> j b = Some (b', 0) -> In b (live x1) \/ freed (memory r1) b' Ptrofs.zero)
    /\ (forall b', gives r r1 b' -> exists b, In b (live x1) /\ j1 b = Some (b', 0))).
  { intros * I IN NW FW CL1 CV1 G. right. exists (mk_node s1 (live x) (unsized x) c (dead x)), j1. split; [exact I | ]. split; [exact IN | ]. split; [exact NW | ]. split; [ | split; [auto | intros b' X; destruct (G b' X)]].
    constructor; auto; [eapply seen_more; eauto | | intros b B; eapply alone_more; eauto]. intros b B. destruct (OW _ B) as (b' & J). exists b'. auto. }
  assert (NW0: only_new j j (memory r)) by (intros ? ? ? ?; left; assumption).
  destruct (next p texts (at_state x)) as [s1 | ] eqn:NX.
- inv N. assert (IS: match at_state x with Callstate (External _ _ _ _) _ _ _ => False | _ => True end).
  { destruct (at_state x) as [ | [ | ] | ]; auto. discriminate NX. }
  apply covers_inside in CV; [ | exact IS].
  assert (LS: exists t, loose_step ge r t r1).
  { destruct ST as [? t ? ST | ]; [eauto | ]. apply same_external in CV. destruct CV as (? & ? & ? & E). rewrite E in IS. contradiction. }
  destruct LS as (t & LS). destruct (next_same_new _ _ _ KK _ _ _ _ _ _ TX CL UP CV NX NR LS) as (j1 & IN & CL1 & SA1 & NW).
  eapply MOVE; [left; reflexivity | exact IN | exact NW | eapply fewer_next; eauto | exact CL1 | apply covers_same; exact SA1 | ].
  intros b' G. unfold gives in G. destruct r as [ | [ | ] | ]; try contradiction. apply same_external in CV. destruct CV as (? & ? & ? & E). rewrite E in IS. contradiction.
- destruct (at_state x) as [f s k e le m | fd args k m | v k m] eqn:AS; [ | | ].
  + inversion CV as [f0 s0 k0 k' e0 e' le0 le' m0 m' SC SE SL SM Q1 Q2 | | ]; subst; clear CV.
    assert (LS: exists t, loose_step ge (State f s k' e' le' m') t r1) by (inv ST; eauto). destruct LS as (t & LS).
    assert (NG: forall b', ~ gives (State f s k' e' le' m') r1 b') by (intros b' []).
    destruct s; try discriminate.
    * (* an assignment to a block of unknown size *)
      destruct (nowhere p texts e le m e0) eqn:NO.
      { exfalso. destruct e0; try discriminate. simpl in NO. inv_loose LS; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end).
        match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end.
        match goal with X: eval_expr _ _ _ _ _ _ |- _ => pose proof (value_same p texts _ _ _ _ _ _ _ SE SL SM TX _ _ X) as V end.
        destruct (value _ _ _ _ _ _); try discriminate; inv V. }
      destruct (fst (both _ _ _ _ _ _)) as [[[b o] [ | ]] | ] eqn:PL; try discriminate. destruct (in_dec eq_block b (unsized x)) as [IU | ]; inv N.
      inv_loose LS; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end).
      match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => pose proof (proj2 (both_ok p texts _ _ _ _ _ _ _ SE SL SM TX) _ _ _ _ X) as IP end.
      rewrite PL in IP. destruct IP as [IP <-].
      eapply MOVE; [left; reflexivity | apply inject_incr_refl | exact NW0 | apply fewer_refl | exact CL | | exact NG].
      constructor; auto. pose proof (AL _ IU) as AB.
      match goal with X: assign_loc _ _ _ _ _ _ _ _ |- _ => inv X end.
      -- match goal with X: Mem.storev _ _ _ _ = Some _ |- _ => unfold Mem.storev in X; destruct (zle _ _); [ | discriminate X]; exact (alone_store _ _ _ _ _ _ _ _ _ _ SM AB IP X) end.
      -- eapply alone_write with (w := Vundef); [exact SM | exact AB | exact IP | ]. eexists. split; [ | eassumption]. unfold Vptrofs. intros n1 E. destruct Archi.ptr64; discriminate.
    * (* a call *)
      destruct (short && match k with Kseq s _ => ends_here p e s | _ => false end) eqn:EH.
      { apply andb_true_iff in EH. destruct EH as [SH EH]. left. split; [exact SH | ]. destruct k; try discriminate. inv SC. 
        inv_loose LS; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end).
        left. eexists _, _, _, _, _, _. split; [eapply ends_same; eauto | ]. split; [eapply same_height; eauto | ]. apply over_same. }
      destruct e0; try discriminate. destruct t0; try discriminate.
      destruct (e!i) as [ | ] eqn:EI; [discriminate | ]. destruct ((prog_defmap p)!i) as [[[ | ef t2 t3 c2] | ] | ] eqn:D; inv N.
      inv_loose LS; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end).
      match goal with X: classify_fun _ = _ |- _ => simpl in X; inv X end.
      assert (E'I: e'!i = None) by (specialize (SE i); rewrite EI in SE; destruct (e'!i); [contradiction | auto]).
      match goal with X: eval_expr _ _ _ _ _ _ |- _ => eapply callee_is in X; [ | exact E'I | exact D | eassumption] end. subst.
      eapply MOVE; [left; reflexivity | apply inject_incr_refl | exact NW0 | apply fewer_refl | exact CL | | exact NG].
      simpl. split; [auto | ]. split; [constructor; auto | ]. split; [ | exact SM]. eapply arguments_begin; eauto.
    * (* a condition that is not known *)
      inv N. inv_loose LS; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end).
      match goal with |- context [State f (if ?b then _ else _)] => destruct b end;
      [eapply MOVE; [left; reflexivity | apply inject_incr_refl | exact NW0 | apply fewer_refl | exact CL | constructor; auto | exact NG]
      | eapply MOVE; [right; left; reflexivity | apply inject_incr_refl | exact NW0 | apply fewer_refl | exact CL | constructor; auto | exact NG]].
  + destruct fd as [ | ef tys res cc]; [discriminate | ].     destruct r as [ | fd' args' k' m' | ]; try contradiction. destruct CV as (-> & SC & A & SM).
    destruct (outcomes ef args m (live x)) as [rs | ] eqn:O.
    { inv N.
    assert (X: exists v m1 l1 j1 v' m1', r1 = Returnstate v' k' m1' /\ In (v, m1, l1) rs /\ inject_incr j j1 /\ only_new j j1 m' /\ clear p texts j1 /\ Val.inject j1 v v' /\ Mem.inject j1 m1 m1' /\ owned j1 l1
      /\ (forall b b', In b (live x) -> j b = Some (b', 0) -> In b l1 \/ freed m1' b' Ptrofs.zero)
      /\ (forall b', gives (Callstate (External ef tys res cc) args' k' m') (Returnstate v' k' m1') b' -> exists b, In b l1 /\ j1 b = Some (b', 0))).
    { inversion ST as [s t s' LS | ]; subst.
      - inv_loose LS. match goal with X: external_call _ _ _ _ _ _ _ |- _ => rename X into EC end.
        destruct (outcome_same _ tys res cc _ _ _ _ _ k' k' _ _ _ _ _ O A SM TX CL UP OW EC) as (v & m1 & l1 & j1 & X). exists v, m1, l1, j1. eauto.
      - cbn [outcomes] in O. destruct args as [ | w args]; [discriminate | ]. destruct (as_size w); [ | discriminate]. destruct (give m _) as [[mb b] | ]; inv O.
        exists Vnullptr, m, (live x), j, Vnullptr, m'. split; [auto | ]. split; [right; left; auto | ]. split; [apply inject_incr_refl | ]. split; [exact NW0 | ].
        split; [exact CL | ]. split; [unfold Vnullptr; destruct Archi.ptr64; constructor | ]. split; [exact SM | ]. split; [exact OW | ]. split; [auto | ].
        intros b' G. unfold gives, Vnullptr in G. destruct Archi.ptr64; contradiction. }
    destruct X as (v & m1 & l1 & j1 & v' & m1' & -> & I & IN & NW & CL1 & V & M1 & OW1 & R & G).
    right. exists (mk_node (Returnstate v k m1) l1 (unsized x) (calls x) (gone (live x) l1 ++ dead x)), j1. split; [apply in_map_iff; exists (v, m1, l1); auto | ]. split; [exact IN | ]. split; [exact NW | ].
    split; [ | split; [exact R | exact G]]. constructor; auto; [eapply seen_more; eauto | | intros b B; eapply alone_more; [exact MI | exact IN | exact NW | exact (fewer_outcomes _ _ _ _ _ O _ _ _ I) | apply AL, B]].
    simpl. constructor; auto. eapply same_cont_more; eauto. }
    destruct (more_outcomes ef args m (live x) (unsized x)) as [rs | ] eqn:O2; [ | discriminate]. inv N.
    assert (X: exists v m1 l1 u1 j1 v' m1', r1 = Returnstate v' k' m1' /\ In (v, m1, l1, u1) rs /\ inject_incr j j1 /\ only_new j j1 m' /\ clear p texts j1 /\ Val.inject j1 v v' /\ Mem.inject j1 m1 m1' /\ owned j1 l1
      /\ (forall b, In b u1 -> alone j1 m1 b)
      /\ (forall b b', In b (live x) -> j b = Some (b', 0) -> In b l1 \/ freed m1' b' Ptrofs.zero)
      /\ (forall b', gives (Callstate (External ef tys res cc) args' k' m') (Returnstate v' k' m1') b' -> exists b, In b l1 /\ j1 b = Some (b', 0))).
    { inversion ST as [s t s' LS | ]; subst.
      - inv_loose LS. match goal with X: external_call _ _ _ _ _ _ _ |- _ => rename X into EC end.
        destruct (more_same _ tys res cc _ _ _ _ _ k' k' _ _ _ _ _ _ O2 A SM CL UP OW AL EC) as (v & m1 & l1 & u1 & j1 & X). exists v, m1, l1, u1, j1. eauto.
      - cbn [more_outcomes] in O2. destruct (give_any m) as [[mb b] | ]; inv O2.
        exists Vnullptr, m, (live x), (unsized x), j, Vnullptr, m'. split; [auto | ]. split; [right; left; auto | ]. split; [apply inject_incr_refl | ]. split; [exact NW0 | ].
        split; [exact CL | ]. split; [unfold Vnullptr; destruct Archi.ptr64; constructor | ]. split; [exact SM | ]. split; [exact OW | ]. split; [exact AL | ]. split; [auto | ].
        intros b' G. unfold gives, Vnullptr in G. destruct Archi.ptr64; contradiction. }
    destruct X as (v & m1 & l1 & u1 & j1 & v' & m1' & -> & I & IN & NW & CL1 & V & M1 & OW1 & AL1 & R & G).
    right. exists (mk_node (Returnstate v k m1) l1 u1 (calls x) (gone (live x) l1 ++ dead x)), j1. split; [apply in_map_iff; exists (v, m1, l1, u1); auto | ]. split; [exact IN | ]. split; [exact NW | ].
    split; [ | split; [exact R | exact G]]. constructor; auto; [eapply seen_more; eauto | ]. simpl. constructor; auto. eapply same_cont_more; eauto.
  + exfalso. destruct k; try discriminate. inversion CV as [ | | v0 v' k0 k' m0 m' SC V M]; subst. inv SC. apply NR. eexists _, _. reflexivity.
Qed.

(** *** All steps *)

(** The start of a part: a real run is there too, if it can be anywhere where [stops_at] is true. *)

Variables (whole: function) (parts: list statement) (m0: mem).
Hypothesis START: forall m', texts_in m' -> exists j, seen p texts j /\ clear p texts j /\ (forall b b' d, j b = Some (b', d) -> exists x, Genv.find_symbol ge x = Some b')
  /\ Mem.inject j m0 m'.

Lemma variables_again: forall m' e' vars bs, list_forall2 (fun x b' => e'!(fst x) = Some (b', snd x) /\ Mem.valid_block m' b'
    /\ Mem.range_perm m' b' 0 (sizeof (prog_comp_env p) (snd x)) Cur Freeable) vars bs ->
  list_norepet bs -> list_norepet (map fst vars) -> forall j m e e1 m1, Mem.inject j m m' -> (forall b' b d, In b' bs -> j b <> Some (b', d)) ->
  variables p vars e m = Some (e1, m1) ->
  exists j1, inject_incr j j1 /\ Mem.inject j1 m1 m' /\ (forall b b' d, j1 b = Some (b', d) -> j b = Some (b', d) \/ In b' bs)
    /\ (forall x, ~ In x (map fst vars) -> e1!x = e!x)
    /\ (forall x ty, In (x, ty) vars -> exists b b', e1!x = Some (b, ty) /\ e'!x = Some (b', ty) /\ j1 b = Some (b', 0)).
Proof using.
  induction 1 as [ | [x ty] vars b' bs (E' & V & P) A IH]; simpl in *; intros N1 N2 * M NO VA.
- inv VA. exists j. split; [apply inject_incr_refl | ]. split; [exact M | ]. split; [auto | ]. split; [auto | contradiction].
- inv N1. inv N2. destruct (zle _ _); [ | discriminate]. destruct (Mem.alloc m 0 _) as [ma b] eqn:AL.
  destruct (Mem.alloc_left_mapped_inject _ _ _ _ _ _ _ b' 0 M AL V) as (j1 & M1 & IN & J & OT).
  + pose proof Ptrofs.modulus_pos. unfold Ptrofs.max_unsigned. lia.
  + auto.
  + auto.
  + intros o k0 q R. rewrite Z.add_0_r. eapply Mem.perm_cur. eapply Mem.perm_implies; [apply P; exact R | constructor].
  + apply Z.divide_0_r.
  + intros b1 d o k0 q J1 _ _. eapply NO; eauto.
  + assert (NO1: forall b' b d, In b' bs -> j1 b <> Some (b', d)).
    { intros b1' b1 d I J1. destruct (eq_block b1 b) as [-> | NE]; [rewrite J in J1; congruence | ]. rewrite OT in J1 by exact NE. eapply NO; eauto. }
    destruct (IH ltac:(assumption) ltac:(assumption) j1 _ _ _ _ M1 NO1 VA) as (j2 & I2 & M2 & O2 & X2 & Y2).
    exists j2. split; [eapply inject_incr_trans; eauto | ]. split; [exact M2 | ]. split; [ | split].
    * intros b1 b1' d J1. destruct (O2 _ _ _ J1) as [J2 | I]; [ | auto]. destruct (eq_block b1 b) as [-> | NE]; [right; left; congruence | left; rewrite <- OT; auto].
    * intros y NI. rewrite X2 by tauto. apply PTree.gso. intuition congruence.
    * intros y ty1 [Q | I]; [ | auto]. inv Q. exists b, b'. split; [rewrite X2 by assumption; apply PTree.gss | auto].
Qed.

Lemma part_here: forall x j r, stops_at p texts whole parts x = true -> at_node x j r ->
  live x = nil /\ exists s, In s parts /\ forall x1, part p whole m0 s = Some x1 -> exists j1, at_node x1 j1 r.
Proof using START KK.
  intros * ST [TX CL UP CV OW TI AL]. unfold stops_at in ST. destruct (at_state x) as [f s k e le m | | ] eqn:AS; try discriminate.
  destruct k; try discriminate. destruct (live x); [ | discriminate]. rewrite !andb_true_iff in ST. destruct ST as [[PA FU] FI]. split; auto.
  apply existsb_exists in PA. destruct PA as (s1 & IS & E). apply same_statement_eq in E. subst s1. apply same_function_eq in FU. subst f.
  exists s. split; auto. unfold part. intros x1 X. destruct (variables _ _ _ _) as [[e1 m1] | ] eqn:VA; inv X.
  simpl in CV. inversion CV as [f0 s0 k0 k' e0 e' le0 le' m2 m' SC SE SL SM Q1 Q2 | | ]; subst. inv SC. clear CV AL. simpl in *.
  unfold fits in FI. rewrite !andb_true_iff in FI. destruct FI as [[[F1 F2] F3] F4]. unfold as_bool in F3, F4.
  destruct (list_norepet_dec _ _) as [NN | ]; [ | discriminate]. destruct (list_norepet_dec eq_block _) as [NB | ]; [ | discriminate]. clear F3 F4.
  rewrite forallb_forall in F1, F2.
  destruct (START m' TI) as (j0 & S0 & C0 & SY & M0).
  assert (VARS: forall x ty, In (x, ty) (fn_vars whole) -> exists b b', e!x = Some (b, ty) /\ e'!x = Some (b', ty) /\ j b = Some (b', 0)
    /\ 0 < sizeof (prog_comp_env p) ty /\ Mem.range_perm m b 0 (sizeof (prog_comp_env p) ty) Cur Freeable /\ (forall y, texts!y <> Some b)).
  { intros y ty I. specialize (F1 _ I). simpl in F1. specialize (SE y). destruct (e!y) as [[b ty1] | ]; [ | discriminate].
    rewrite !andb_true_iff in F1. unfold as_bool in F1. destruct F1 as [[[T1 T2] T3] T4].
    destruct (type_eq _ _); [ | discriminate]. subst ty1. destruct (zlt _ _); [ | discriminate]. destruct (Mem.range_perm_dec _ _ _ _ _ _); [ | discriminate].
    destruct (e'!y) as [[b' ty1] | ]; [ | contradiction]. destruct SE as [<- J]. exists b, b'. do 5 (split; [auto | ]).
    intros z Z. rewrite forallb_forall in T4. apply PTree.elements_correct in Z. specialize (T4 _ Z). simpl in T4. destruct (eq_block b b); [discriminate | congruence]. }
  set (found' := map (fun x => match e'!(fst x) with Some (b, _) => b | None => xH end) (fn_vars whole)).
  assert (IF: forall b', In b' found' -> exists y ty b, In (y, ty) (fn_vars whole) /\ e'!y = Some (b', ty) /\ j b = Some (b', 0) /\ (forall y, texts!y <> Some b)).
  { intros b' I. apply in_map_iff in I. destruct I as ([y ty] & E & I). destruct (VARS _ _ I) as (b & b1 & _ & E' & J & _ & _ & NT). simpl in E. rewrite E' in E. subst b1. eauto 8. }
  assert (NS: forall b' z, In b' found' -> Genv.find_symbol ge z <> Some b').
  { intros b' z I F. destruct (IF _ I) as (_ & _ & b & _ & _ & J & NT). exact (NT z (CL _ _ _ _ J F)). }
  assert (NB': list_norepet found').
  { unfold found'. clear - NB NN VARS SM. induction (fn_vars whole) as [ | [y ty] l IH]; simpl in *; [constructor | ].
    inv NB. inv NN. constructor; [ | apply IH; auto]. intros I. apply in_map_iff in I. destruct I as ([z tz] & E & I). simpl in E.
    destruct (VARS y ty) as (b & b' & E1 & E1' & J1 & P1 & R1 & _); [auto | ]. destruct (VARS z tz) as (c & c' & E2 & E2' & J2 & P2 & R2 & _); [auto | ].
    rewrite E1', E2' in E. subst c'. destruct (eq_block b c) as [<- | NE].
    - match goal with X: ~ In _ (map (fun _ => _) l) |- _ => apply X end. apply in_map_iff. exists (z, tz). simpl. rewrite E1, E2. auto.
    - destruct (Mem.mi_no_overlap _ _ _ SM _ _ _ _ _ _ 0 0 NE J1 J2) as [X | X]; [ | | congruence | lia];
      (eapply Mem.perm_implies; [apply Mem.perm_cur_max; first [apply R1 | apply R2]; lia | constructor]). }
  assert (A1: list_forall2 (fun x b' => e'!(fst x) = Some (b', snd x) /\ Mem.valid_block m' b'
    /\ Mem.range_perm m' b' 0 (sizeof (prog_comp_env p) (snd x)) Cur Freeable) (fn_vars whole) found').
  { unfold found'. clear - VARS SM. induction (fn_vars whole) as [ | [y ty] l IH]; simpl; constructor; [ | apply IH; intros; apply VARS; right; auto].
    destruct (VARS y ty) as (b & b' & E1 & E1' & J1 & P1 & R1 & _); [left; auto | ]. simpl. rewrite E1'. split; [auto | ].
    split; [eapply Mem.valid_block_inject_2; eauto | ]. intros o O. replace o with (o + 0) by lia. eapply Mem.perm_inject; eauto. }
  assert (A2: forall b' b d, In b' found' -> j0 b <> Some (b', d)).
  { intros b' b d I J. destruct (SY _ _ _ J) as (z & F). exact (NS _ _ I F). }
  destruct (variables_again _ _ _ _ A1 NB' NN _ _ _ _ _ M0 A2 VA) as (j1 & IN & M1 & OLD & OUT & ALL).
  exists j1. constructor; simpl.
- eapply seen_more; eauto.
- intros b b' d z J F. destruct (OLD _ _ _ J) as [J0 | I]; [eapply C0; eauto | destruct (NS _ _ I F)].
- exact UP.
- constructor; auto; [constructor | | ].
  + intros y. destruct (in_dec ident_eq y (map fst (fn_vars whole))) as [I | NI].
    * apply in_map_iff in I. destruct I as ([z ty] & <- & I). destruct (ALL _ _ I) as (b & b' & X1 & X2 & J). simpl. rewrite X1, X2. auto.
    * rewrite OUT by exact NI. unfold empty_env. rewrite PTree.gempty. specialize (SE y). destruct (e!y) as [[b ty] | ] eqn:EY; [ | exact SE].
      exfalso. apply PTree.elements_correct in EY. specialize (F2 _ EY). unfold as_bool in F2. simpl in F2. destruct (in_dec _ _ _); [contradiction | discriminate].
  + intros y v _. rewrite PTree.gempty. constructor.
- intros b [].
- exact TI.
- intros b [].
Qed.

(** Everything that can come after [x] was looked at, up to the starts of parts. *)

Inductive looked_at : node -> Prop :=
  | looked: forall x l, nexts p texts check short x = Some l -> (forall y, In y l -> looked_at y) -> looked_at x
  | looked_part: forall x, stops_at p texts whole parts x = true -> looked_at x.

Hypothesis PARTS: forall s, In s parts -> exists x l, part p whole m0 s = Some x /\ nexts p texts check short x = Some l /\ (forall y, In y l -> looked_at y).

Lemma step_looked: forall w w1, one_step p texts check short whole parts w = Some w1 -> (forall y, In y w1 -> looked_at y) -> forall y, In y w -> looked_at y.
Proof using.
  intros [ | x w] w1 O H y I; [contradiction | ]. simpl in O. destruct (stops_at p texts whole parts x) eqn:SA.
  { inv O. destruct I as [<- | I]; [apply looked_part; exact SA | auto]. }
  destruct (nexts p texts check short x) as [l | ] eqn:N; inv O.
  destruct I as [<- | I]; [econstructor; eauto using in_or_app | ]. apply H. apply in_or_app. auto.
Qed.

Lemma go_looked: forall n w w1, go p texts check short whole parts n w = Some w1 -> (forall y, In y w1 -> looked_at y) -> forall y, In y w -> looked_at y.
Proof using.
  induction n; simpl; intros w w1 G H; [eapply step_looked; eauto | ].
  destruct (go p texts check short whole parts n w) as [[ | z w2] | ] eqn:G1; [inv G; exact (IHn _ _ G1 H) | | discriminate]. exact (IHn _ _ G1 (IHn _ _ G H)).
Qed.

Lemma run_looked: forall n x, run p texts check short whole parts n x = true -> exists l, nexts p texts check short x = Some l /\ forall y, In y l -> looked_at y.
Proof using.
  unfold run; intros * R. destruct (nexts _ _ _ _) as [l | ]; [ | discriminate]. exists l. split; auto.
  destruct (go _ _ _ _ _ _ _) as [[ | ] | ] eqn:GO; try discriminate. eapply go_looked; [exact GO | intros y []].
Qed.

(** One block that the run got. *)

Definition followed (x: node) (j: meminj) (r: state) (b': block) : Prop :=
  Mem.valid_block (memory r) b' /\ (freed (memory r) b' Ptrofs.zero \/ exists b, In b (live x) /\ j b = Some (b', 0)).

(** At the start of a part, the run goes on there. *)

Lemma looked_next: forall x j r, looked_at x -> at_node x j r -> exists x1 j1 l, at_node x1 j1 r /\ nexts p texts check short x1 = Some l /\ (forall y, In y l -> looked_at y)
  /\ (live x1 = nil -> live x = nil) /\ (forall b', followed x j r b' -> followed x1 j1 r b').
Proof using PARTS START KK.
  intros * L A. destruct L as [x l N H | x SA]; [exists x, j, l; auto | ].
  destruct (part_here _ _ _ SA A) as (LV & s & I & P). destruct (PARTS _ I) as (x1 & l & P1 & N & H). destruct (P _ P1) as (j1 & A1).
  exists x1, j1, l. do 3 (split; [auto | ]). split; [auto | ]. intros b' [V [F | (b & B & _)]]; [split; auto | rewrite LV in B; contradiction].
Qed.

Lemma during_looked: forall r r2, during ge K r r2 -> forall x j, looked_at x -> at_node x j r ->
  lost r2 \/ exists x2 j2, looked_at x2 /\ at_node x2 j2 r2 /\ (forall b', followed x j r b' -> followed x2 j2 r2 b').
Proof using C TG KK STAY PARTS START.
  assert (LO: forall r r2, during ge K r r2 -> lost r -> lost r2).
  { induction 1; auto. intros L. apply IHduring. eapply lost_step; eauto. }
  induction 1 as [r | r r1 r2 NR ST D IH]; intros x j L A; [right; eauto 6 | ].
  destruct (looked_next _ _ _ L A) as (x0 & j0 & l & A0 & N & H & _ & F0).
  destruct (node_step _ _ _ _ _ N A0 NR ST) as [[_ LR] | (x1 & j1 & I & IN & _ & A1 & R & _)]; [left; eauto | ].
  destruct (IH x1 j1 (H _ I) A1) as [LR | (x2 & j2 & L2 & A2 & F)]; [auto | ]. right. exists x2, j2. split; auto. split; auto.
  intros b' X0. destruct (F0 _ X0) as [V X]. apply F. split; [exact (proj1 (may_older _ _ ST) _ V) | ]. destruct X as [X | (b & B & J)].
- left. eapply older_freed; eauto using may_older.
- destruct (R _ _ B J); [right; exists b; auto | left; auto].
Qed.

Lemma at_the_end: forall x j r, looked_at x -> at_node x j r -> returned K r -> live x = nil.
Proof using KK PARTS START.
  intros * L A (v & m & ->). destruct (looked_next _ _ _ L A) as (x1 & j1 & l & A1 & N & _ & LV & _). apply LV. clear LV L A x j.
  rename x1 into x. destruct A1 as [_ _ _ CV _ _ _].
  assert (X: exists vz mz, at_state x = Returnstate vz Kstop mz).
  { destruct (at_state x) as [ | [ | ] | vz kz mz]; simpl in CV; try contradiction; inversion CV as [ | | ? ? ? ? ? ? SC]; subst.
    apply stops in SC. subst. eauto. }
  destruct X as (vz & mz & E). unfold nexts in N. rewrite E in N. simpl in N. destruct (check x); [ | discriminate]. destruct (live x); [auto | discriminate].
Qed.

End PROOF.

(** ** The start *)

Lemma starts_here: forall p f, texts_stay p -> list_norepet (map fst (prog_defs p)) ->
  forall s0 t0 args k m, initial_state p s0 -> star loose_step (globalenv p) s0 t0 (Callstate (Internal f) args k m) ->
  List.length args = List.length (fn_params f) ->
  at_node p (fst (texts_of p)) k (mk_node (start (snd (texts_of p)) (Internal f)) nil nil nil nil) (onto p (fst (texts_of p))) (Callstate (Internal f) args k m).
Proof.
  intros * STAY UNIQUE * IS S0 LEN.
  destruct (star_keeps _ STAY _ _ _ S0) as [KK HO]; [inv IS; exact Logic.I | ].
  pose proof (texts_good _ UNIQUE) as GOOD.
  assert (TI: texts_in p m).
  { intros x w l b1 D T F. apply (HO b1 l). inv IS. eapply starts_with; eauto. }
  constructor.
  - intros x b1 T. destruct (texts_of p) as [t m0]. eapply onto_is; eauto.
  - intros b1 b' d x O F. apply onto_inv in O. destruct O as (y & T & F1 & _). destruct (peq x y) as [-> | NE]; [exact T | ].
    exfalso. exact (Genv.global_addresses_distinct (globalenv p) NE F F1 eq_refl).
  - intros x b1 F. destruct (star_runs_older _ _ _ _ S0) as [V _]. apply V. inv IS. eapply Genv.find_symbol_not_fresh; eauto.
  - simpl. constructor; [constructor | | apply texts_inject; auto].
    + clear - LEN. revert LEN. generalize (fn_params f). induction args; destruct l; simpl; intros; try discriminate; constructor; auto.
  - intros b1 [].
  - exact TI.
  - intros b1 [].
Qed.

(** ** What this shows

  Whenever the program gets to a call of such a function: what [malloc] and [realloc] return during the call has been released when the call returns, even if
  they fail at other times. *)

Theorem releases_all_right: forall p check short n f parts, as_in_C p -> texts_stay p -> list_norepet (map fst (prog_defs p)) ->
  releases_all p (fst (texts_of p)) check short f parts n (snd (texts_of p)) = true ->
  forall s0 t0 args k m, initial_state p s0 -> star loose_step (globalenv p) s0 t0 (Callstate (Internal f) args k m) ->
  forall s1 s2 b v m', during (globalenv p) k (Callstate (Internal f) args k m) s1 -> ~ returned k s1 -> may_step (globalenv p) s1 s2 -> gives s1 s2 b ->
  during (globalenv p) k s2 (Returnstate v k m') -> freed m' b Ptrofs.zero.
Proof.
  intros * C STAY UNIQUE RA * IS S0 * D1 NR ST G D2.
  destruct (star_keeps _ STAY _ _ _ S0) as [KK HO]; [inv IS; exact Logic.I | ].
  pose proof (texts_good _ UNIQUE) as GOOD.
  assert (TG: forall x b, (fst (texts_of p))!x = Some b -> exists v, (prog_defmap p)!x = Some (Gvar v) /\ text v <> None).
  { intros x b1 T. destruct (proj1 GOOD _ _ T) as (v1 & l & D & T1 & _). exists v1. split; [exact D | congruence]. }
  assert (LEN: List.length args = List.length (fn_params f)).
  { inversion D1 as [ | a b1 c0 _ FS _]; subst; [contradiction | ]. inversion FS as [a t b2 LS | ]; subst. inv_loose LS.
    match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end. eapply bind_length; eauto. }
  assert (START: forall m', texts_in p m' -> exists j, seen p (fst (texts_of p)) j /\ clear p (fst (texts_of p)) j
    /\ (forall b b' d, j b = Some (b', d) -> exists x, Genv.find_symbol (globalenv p) x = Some b') /\ Mem.inject j (snd (texts_of p)) m').
  { intros m1 TI. exists (onto p (fst (texts_of p))). split; [ | split; [ | split; [ | apply texts_inject; auto]]].
    - intros x b1 T. destruct (texts_of p) as [t m2]. eapply onto_is; eauto.
    - intros b1 b' d x O F. apply onto_inv in O. destruct O as (y & T & F1 & _). destruct (peq x y) as [-> | NE]; [exact T | ].
      exfalso. exact (Genv.global_addresses_distinct (globalenv p) NE F F1 eq_refl).
    - intros b1 b' d O. apply onto_inv in O. destruct O as (y & _ & F1 & _). eauto. }
  unfold releases_all in RA. apply andb_true_iff in RA. destruct RA as [RA RP]. rewrite forallb_forall in RP.
  assert (PARTS: forall s, In s parts -> exists x l, part p f (snd (texts_of p)) s = Some x /\ nexts p (fst (texts_of p)) check short x = Some l
    /\ (forall y, In y l -> looked_at p (fst (texts_of p)) check short f parts y)).
  { intros s I. specialize (RP _ I). destruct (part _ _ _ _) as [x | ]; [ | discriminate]. destruct (run_looked _ _ _ _ _ _ _ _ RP) as (l & N & H). eauto. }
  assert (L: looked_at p (fst (texts_of p)) check short f parts (mk_node (start (snd (texts_of p)) (Internal f)) nil nil nil nil)).
  { destruct (run_looked _ _ _ _ _ _ _ _ RA) as (l & N & H). eapply looked; eauto. }
  pose proof (starts_here p f STAY UNIQUE _ _ _ _ _ IS S0 LEN) as A.
  destruct (during_looked _ _ _ _ C STAY TG _ KK _ _ _ START PARTS _ _ D1 _ _ L A) as [LR | (x1 & j1 & L1 & A1 & _)].
- exfalso. apply (lost_step _ C _ _ _ LR) in ST. clear - ST D2 C KK.
  assert (LO: forall r r2, during (globalenv p) k r r2 -> lost p k r -> lost p k r2).
  { induction 1; auto. intros L. apply IHduring. eapply lost_step; eauto. }
  eapply lost_returned; [eapply LO; [exact D2 | exact ST] | eexists _, _; reflexivity].
- destruct (looked_next _ _ _ _ _ KK _ _ _ START PARTS _ _ _ L1 A1) as (x0 & j0 & l & A0 & N & H & _ & _). clear L1 A1. rename A0 into A1.
  destruct (node_step _ _ _ _ C STAY TG _ KK _ _ _ _ _ N A1 NR ST) as [[_ LR] | (x2 & j2 & I & IN & _ & A2 & _ & GV)].
  + exfalso. clear - LR D2 C KK.
    assert (LO: forall r r2, during (globalenv p) k r r2 -> lost p k r -> lost p k r2).
    { induction 1; auto. intros L. apply IHduring. eapply lost_step; eauto. }
    eapply lost_returned; [eapply LO; [exact D2 | exact LR] | eexists _, _; reflexivity].
  + destruct (GV _ G) as (b0 & B & J).
    destruct (during_looked _ _ _ _ C STAY TG _ KK _ _ _ START PARTS _ _ D2 _ _ (H _ I) A2) as [LR | (x3 & j3 & L3 & A3 & F)].
    * exfalso. eapply lost_returned; [exact LR | eexists _, _; reflexivity].
    * assert (E: live x3 = nil) by (eapply at_the_end; eauto; eexists _, _; reflexivity).
      destruct (F b) as [_ [X | (b3 & B3 & _)]]; [ | exact X | rewrite E in B3; contradiction].
      split; [ | right; eauto]. pose proof (a_covers _ _ _ _ _ _ A2) as CV.
      assert (MI: exists m0, Mem.inject j2 m0 (memory s2)).
      { destruct (at_state x2) as [ | [ | ] | ]; simpl in CV; try (inversion CV; subst; simpl; eauto; fail).
        destruct s2; try contradiction. destruct CV as (_ & _ & _ & X). eauto. }
      destruct MI as (m0 & MI). eapply Mem.valid_block_inject_2; eauto.
Qed.
