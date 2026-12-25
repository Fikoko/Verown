(** * Resources that do not come from [malloc]

  [Freed], [Exact] and [Heap] follow memory, and what they prove is about blocks of [malloc]. A resource can also come from a function without a body like
  [fopen], or from a pool that the program has itself. Here it is decided that a function gets none of these. *)

From compcert Require Import Coqlib Maps AST Values Globalenvs Smallstep Ctypes Cop Clight.
From Verown Require Import Loose.
From Verown Require Import Ownership ClightMonitor.
From Verown Require Promises Exact Heap Freed.

(** A function without a body whose result is no resource. [realloc] can return a new one, although its signature says that it returns the one that it got. *)

Definition gives_nothing (sg: fsig) : bool :=
  match sig_result sg with RNone | RBorrowOf _ => true | ROwned | RMoveOf _ => false end.

Section NO_OTHER_POINTERS.

Variable p: program.
Variable sp: spec.
Variable local: ident -> bool.

Definition function_type (ty: type) : bool :=
  match ty with Tfunction _ _ _ | Tpointer (Tfunction _ _ _) _ => true | _ => false end.

Definition plain_type (ty: type) : bool :=
  match ty with Tvoid | Tint _ _ _ | Tlong _ _ | Tfloat _ _ => true | _ => function_type ty end.

(** Something in a local variable. *)

Fixpoint inside_local (a: expr) : bool :=
  match a with
  | Evar x _ => local x
  | Efield a _ _ => inside_local a
  | Ederef (Eaddrof a _) _ => inside_local a
  | _ => false
  end.

(** Like the text of a string literal. *)

Definition constant (x: ident) : bool :=
  negb (local x) && match (prog_defmap p)!x with Some (Gvar v) => gvar_readonly v | _ => false end.

(** The value is no pointer to an object, or it is null, or a variable of the function has it already,
  or it points to a variable of the function or to a constant. *)

Fixpoint nothing_new (a: expr) : bool :=
  match a with
  | Econst_int _ _ | Econst_long _ _ | Econst_float _ _ | Econst_single _ _ | Esizeof _ _ | Ealignof _ _ | Etempvar _ _ => true
  | Ecast a _ => nothing_new a
  | Eunop _ a _ => nothing_new a
  | Ebinop _ a1 a2 ty => negb (is_pointer ty) && nothing_new a1 && nothing_new a2
  | Eaddrof a _ => inside_local a
  | Evar x (Tarray _ _ _) => inside_local a || constant x
  | Evar _ ty | Efield _ _ ty | Ederef _ ty => inside_local a || plain_type ty
  end.

(** A function without a body returns no pointer, or its signature says that the pointer is not to a new resource. Those with a variable
  number of arguments are like [printf]: they do not store pointers. Neither do the others, except for those like [memcpy] with parameters
  of type [void *]: so only parameters like [FILE *] can get any pointer. *)

Fixpoint fine_arguments (al: list expr) (tys: list type) : bool :=
  match al, tys with
  | a :: al, ty :: tys =>
      (nothing_new a || match ty with Tpointer (Tstruct _ _) _ => true | _ => false end) && fine_arguments al tys
  | _, _ => forallb nothing_new al
  end.

Definition call_brings_nothing (a: expr) (al: list expr) : bool :=
  match classify_fun (typeof a) with
  | fun_case_f tys res cc =>
      let args := forallb nothing_new al in
      match a with
      | Evar g (Tfunction _ _ _) =>
          negb (local g) &&
          match (prog_defmap p)!g with
          | Some (Gfun (Internal _)) => args
          | Some (Gfun (External EF_malloc _ _ _)) => true
          | Some (Gfun (External _ _ _ _)) =>
              (plain_type res || match sp!g with Some sg => gives_nothing sg | None => false end)
              && (fine_arguments al tys || match cc_vararg cc with Some _ => true | None => false end)
          | _ => false end
      | _ => plain_type res && args end
  | _ => false
  end.

Fixpoint brings_nothing (s: statement) : bool :=
  match s with
  | Sskip | Sbreak | Scontinue | Sreturn None => true
  | Sassign _ a | Sset _ a | Sreturn (Some a) => nothing_new a
  | Scall _ a al => call_brings_nothing a al
  | Ssequence s1 s2 | Sloop s1 s2 => brings_nothing s1 && brings_nothing s2
  | Sifthenelse _ s1 s2 => brings_nothing s1 && brings_nothing s2
  | Sswitch _ sl => all_bring_nothing sl
  | _ => false
  end
with all_bring_nothing (sl: labeled_statements) : bool :=
  match sl with LSnil => true | LScons _ s sl => brings_nothing s && all_bring_nothing sl end.

End NO_OTHER_POINTERS.

(** Everything that a function mentions, and what that mentions. *)

Fixpoint names_in (a: expr) : list ident :=
  match a with
  | Evar x _ => x :: nil
  | Ecast a _ | Eunop _ a _ | Eaddrof a _ | Ederef a _ | Efield a _ _ => names_in a
  | Ebinop _ a1 a2 _ => names_in a1 ++ names_in a2
  | _ => nil
  end.

Fixpoint names_of (s: statement) : list ident :=
  match s with
  | Sassign a1 a2 => names_in a1 ++ names_in a2
  | Sset _ a | Sreturn (Some a) => names_in a
  | Scall _ a al => names_in a ++ flat_map names_in al
  | Sbuiltin _ _ _ al => flat_map names_in al
  | Ssequence s1 s2 | Sloop s1 s2 => names_of s1 ++ names_of s2
  | Sifthenelse a s1 s2 => names_in a ++ names_of s1 ++ names_of s2
  | Sswitch a sl => names_in a ++ names_of_cases sl
  | Slabel _ s => names_of s
  | _ => nil
  end
with names_of_cases (sl: labeled_statements) : list ident :=
  match sl with LSnil => nil | LScons _ s sl => names_of s ++ names_of_cases sl end.

Definition addresses_in (l: list init_data) : list ident :=
  flat_map (fun x => match x with Init_addrof id _ => id :: nil | _ => nil end) l.

Definition mentioned (p: program) (id: ident) : list ident :=
  match (prog_defmap p)!id with
  | Some (Gfun (Internal f)) => names_of (fn_body f)
  | Some (Gvar v) => addresses_in (gvar_init v)
  | _ => nil
  end.

Fixpoint all_mentioned (n: nat) (p: program) (l: list ident) (seen: PTree.t unit) : PTree.t unit :=
  match n with
  | O => seen
  | S n =>
      let new := filter (fun id => match seen!id with Some _ => false | None => true end) (nodup peq l) in
      match new with
      | nil => seen
      | _ => all_mentioned n p (flat_map (mentioned p) new) (fold_left (fun t id => PTree.set id tt t) new seen)
      end
  end.

Definition no_other_pointers (sp: spec) (p: program) (id: ident) : bool :=
  forallb (fun x => match (prog_defmap p)!(fst x) with
                    | Some (Gfun (Internal f)) => brings_nothing p sp (Promises.declared f) (fn_body f)
                    | _ => true end)
    (PTree.elements (all_mentioned (S (length (prog_defs p))) p (id :: nil) (PTree.empty _))).

(** Or the function has no parameters, and nothing that it calls gets at a pool: such a pool would be in a global variable, or a function without a
  body would give a pointer to it. [no_pools] says that nothing in the list uses such a variable, except as the argument of a function without a body,
  like [stderr], that the functions without a body give no resources, and that functions called through a pointer return no pointer.
  The function can also have a pool in its own variables. So each function that gives a new resource must leave it in a structure, and get no other
  pointer than that to the structure. *)

Definition holds_pool (p: program) (x: ident) : bool :=
  match (prog_defmap p)!x with
  | Some (Gvar v) => negb (gvar_readonly v || plain_type (gvar_info v))
  | _ => false end.

Definition without_body (p: program) (a: expr) : bool :=
  match a with
  | Evar g _ => match (prog_defmap p)!g with Some (Gfun (External _ _ _ _)) => true | _ => false end
  | _ => false end.

Definition stream (a: expr) : bool := match a with Evar _ (Tpointer (Tstruct _ _) _) => true | _ => false end.

Fixpoint uses_no_pools (p: program) (local: ident -> bool) (s: statement) : bool :=
  let fine a := forallb (fun x => local x || negb (holds_pool p x)) (names_in a) in
  match s with
  | Sassign a1 a2 => fine a1 && fine a2
  | Sset _ a | Sreturn (Some a) => fine a
  | Scall _ a al =>
      match a with
      | Evar _ (Tfunction _ _ _) => true
      | _ => match classify_fun (typeof a) with fun_case_f _ res _ => plain_type res | _ => false end end
      && fine a && forallb (fun a1 => fine a1 || without_body p a && stream a1) al
  | Sbuiltin _ _ _ al => forallb fine al
  | Ssequence s1 s2 | Sloop s1 s2 => uses_no_pools p local s1 && uses_no_pools p local s2
  | Sifthenelse a s1 s2 => fine a && uses_no_pools p local s1 && uses_no_pools p local s2
  | Sswitch a sl => fine a && cases_use_no_pools p local sl
  | Slabel _ s => uses_no_pools p local s
  | _ => true
  end
with cases_use_no_pools (p: program) (local: ident -> bool) (sl: labeled_statements) : bool :=
  match sl with LSnil => true | LScons _ s sl => uses_no_pools p local s && cases_use_no_pools p local sl end.

Definition fills_only (i: nat) (params: list (ident * type)) : bool :=
  forallb (fun j => Nat.eqb i j || match nth_error params j with Some (_, ty) => plain_type ty | None => true end) (seq 0 (length params)).

Definition no_pools (sp: spec) (p: program) (l: list ident) : bool :=
  forallb (fun g => match (prog_defmap p)!g with
    | Some (Gfun (Internal f)) =>
        uses_no_pools p (Promises.declared f) (fn_body f)
        && match sp!g with
           | Some sg => match sig_result sg, sig_out sg with
                        | ROwned, Some i => fills_only i (fn_params f)
                        | ROwned, None => false
                        | _, _ => true end
           | None => true end
    | Some (Gfun (External EF_malloc _ _ _)) => true
    | Some (Gfun (External _ _ res _)) =>
        match sp!g with
        | Some sg => gives_nothing sg
        | None => plain_type res end
    | _ => true end) l.

(** Nothing in the list gets at a pool of the program, or gets a pointer from a function without a body other than [malloc]. *)

Definition touches_no_pool (sp: spec) (p: program) (l: list ident) : bool :=
  forallb (fun g => match (prog_defmap p)!g with
    | Some (Gfun (Internal f)) => uses_no_pools p (Promises.declared f) (fn_body f)
    | Some (Gfun (External EF_malloc _ _ _)) => true
    | Some (Gfun (External _ _ res _)) => match sp!g with Some sg => gives_nothing sg | None => plain_type res end
    | _ => true end) l.

(** That [Freed] follows a block from [malloc] to the result does not say that the result is always such a block. So the function must not get at
  a pool, either. *)

Definition comes_from_malloc (sp: spec) (p: program) (t: Freed.fates) (id: ident) : bool :=
  let reached := all_mentioned (S (length (prog_defs p))) p (id :: nil) (PTree.empty _) in
  let l := map fst (PTree.elements reached) in
  let clean := touches_no_pool sp p l in
  match (prog_defmap p)!id with Some (Gfun (Internal f)) => Nat.eqb (length (fn_params f)) 0 && no_pools sp p l | _ => false end
  || forallb (fun g =>
    match sp!g, (prog_defmap p)!g with
    | Some sg, Some (Gfun fd) =>
        match sig_result sg, fd with
        | ROwned, External EF_malloc _ _ _ => true
        | ROwned, Internal _ =>
            (clean || touches_no_pool sp p (map fst (PTree.elements (all_mentioned (S (length (prog_defs p))) p (g :: nil) (PTree.empty _)))))
            && existsb (fun q => match Freed.nulls q with nil => true | _ => false end
                              && match sig_out sg with
                                 | Some i => match Freed.into q with Some j => Nat.eqb i j | None => false end
                                 | None => Freed.one q end) (t g)
            || no_other_pointers sp p g
        | ROwned, _ => false
        | _, _ => true end
    | _, _ => true end) l.

(** For a function without parameters, there is another way, if [Exact] runs it to its end. No function without a body is called then, so a pool could only
  be in a global variable, which [uses_no_pools] excludes, or in the function's own variables. A pointer to those is known in this run. So the functions
  whose signatures say that they give a new resource must leave no pointer where the resource would be, or only one to a block in [l], which comes from
  [malloc] or [realloc]. *)

Definition into_only (l: list block) (v: val) : bool :=
  match v with Vptr b o => existsb (Pos.eqb b) l && Integers.Ptrofs.eq o Integers.Ptrofs.zero | _ => true end.

(** The same for everything in the structure that the argument [i] points to. *)

Definition holds_only (l: list block) (p: program) (f: function) (args: list val) (m: Memory.Mem.mem) (i: nat) : bool :=
  match nth_error args i, nth_error (fn_params f) i with
  | Some (Vptr b ofs), Some (_, Tpointer ty _) =>
      match Memory.Mem.loadbytes m b (Integers.Ptrofs.unsigned ofs) (sizeof (prog_comp_env p) ty) with
      | Some bytes => forallb (fun x => match x with Memdata.Fragment w _ _ => into_only l w | _ => true end) bytes
      | None => false end
  | Some w, _ => if Val.eq w Vnullptr then true else false       (**r there is no structure *)
  | _, _ => false end.

Definition gave_only (l: list block) (sp: spec) (p: program) (g: ident) (args: list val) (v: val) (m: Memory.Mem.mem) : bool :=
  match sp!g, (prog_defmap p)!g with
  | Some sg, Some (Gfun (Internal f)) =>
      match sig_result sg, sig_out sg with
      | ROwned, None => match v with Vint n => Integers.Int.eq n Integers.Int.zero | Vlong n => Integers.Int64.eq n Integers.Int64.zero | Vptr _ _ => into_only l v | _ => false end
      | ROwned, Some i => holds_only l p f args m i
      | _, _ => true end
  | _, _ => true
  end.

(** Nor does the function give such a resource away, which it could get from a global variable. A structure that is updated or cleared holds none. *)

Definition takes_none (sp: spec) (p: program) (g: ident) (args: list val) (m: Memory.Mem.mem) : bool :=
  match sp!g, (prog_defmap p)!g with
  | Some sg, Some (Gfun (Internal f)) =>
      forallb (fun x => match snd x with
        | PDrop | PMove =>
            match nth_error args (fst x) with Some w => if Val.eq w Vnullptr then true else false | None => false end
            || match sig_out sg with Some i => Nat.eqb i (fst x) && holds_only nil p f args m i | None => false end
        | _ => true end) (combine (seq 0 (length (sig_params sg))) (sig_params sg))
  | _, _ => true
  end.

(** [calls] are the open calls: the functions and their arguments. *)

Fixpoint gives_none (n: nat) (sp: spec) (p: program) (texts: PTree.t block) (calls: list (ident * list val)) (s: state) : bool :=
  match n with
  | O => false
  | S n =>
      let here := match s, calls with
                  | Returnstate v _ m, (g, args) :: _ => gave_only nil sp p g args v m
                  | State _ (Scall _ (Evar g (Tfunction tys _ _)) al) _ e le m, _ => takes_none sp p g (Exact.arguments p texts e le m al tys) m
                  | _, _ => true end in
      let calls1 := match s with
                    | State _ (Scall _ (Evar g (Tfunction tys _ _)) al) _ e le m => (g, Exact.arguments p texts e le m al tys) :: calls
                    | Returnstate _ _ _ => tl calls
                    | _ => calls end in
      if here then
        match Exact.next p texts s with
        | Some s1 => gives_none n sp p texts calls1 s1
        | None => match s with Returnstate _ Kstop _ => true | _ => false end
        end
      else false
  end.

Definition names_no_pools (p: program) (id: ident) : bool :=
  forallb (fun x => match (prog_defmap p)!(fst x) with
                    | Some (Gfun (Internal f1)) => uses_no_pools p (Promises.declared f1) (fn_body f1)
                    | _ => true end)
    (PTree.elements (all_mentioned (S (length (prog_defs p))) p (id :: nil) (PTree.empty _))).

Definition runs_without_pools (sp: spec) (p: program) (tm: PTree.t block * Memory.Mem.mem) (id: ident) : bool :=
  match (prog_defmap p)!id with
  | Some (Gfun (Internal f)) =>
      Nat.eqb (length (fn_params f)) 0
      && gives_none Exact.most_steps sp p (fst tm) nil (Exact.start (snd tm) (Internal f))
      && names_no_pools p id
  | _ => false end.

(** The same for a function that [Heap] runs, up to [2^16] steps. *)

Definition only_from_malloc (sp: spec) (p: program) (x: Heap.node) : bool :=
  match Heap.at_state x, Heap.calls x with
  | Returnstate v _ m, (g, args) :: _ => gave_only (Heap.live x) sp p g args v m
  | _, _ => true end.
