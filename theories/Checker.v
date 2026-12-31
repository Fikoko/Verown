(** * The checker, and its soundness

  The checker gets two sets of signatures:
  - _trusted_ ones, for the primitives of the ownership discipline. Their bodies are
    not examined;
  - _claims_, each about a function of the program whose body is checked against it,
    on its own.

  [main] and the claimed functions may call only functions that have a signature of
  either kind. The checker runs the monitor of [ClightMonitor] on abstract states
  (see [Simulation]) along every path of each body, finds an invariant for each loop
  (see [Invariant]), and applies signatures at calls (see [Contract]). A call through a
  pointer may reach any function of the program that has the right type, so all of these
  need claims: see [pointed].

  [check_sound] proves Theorem A of the milestone 1 design. It is about a monitor
  that knows the trusted signatures only, and follows every other call into the
  function's body. So claims are not assumptions: a wrong one makes the checker
  reject the program.

  The checker also rejects code that the monitor cannot follow, such as pointers
  stored in memory. These restrictions are not needed by [check_sound], which is
  relative to what the monitor sees. [Escape] proves that they are sufficient: the
  monitor sees every pointer to a tracked resource. *)

From compcert Require Import Coqlib Maps AST Values Memory Globalenvs Smallstep.
From compcert Require Import Ctypes Cop Clight.
From Verown Require Import Loose Outline.
From Verown Require Import Ownership ClightMonitor Simulation Invariant Contract Numbers.

(** ** Code the monitor can follow *)

Definition holds_pointer (ty: type) : bool :=
  match ty with Tpointer _ _ | Tstruct _ _ | Tunion _ _ => true | _ => false end.

Definition is_local (e: env) (id: ident) : bool :=
  match e!id with Some _ => true | None => false end.

Definition local_base (e: env) (a: expr) : bool :=
  match var_base a with Some (PVar id) => is_local e id | _ => false end.

(** Converting [a] to type [ty] does not make a pointer out of an integer,
  constants excepted. *)

Definition converts (ty: type) (a: expr) : bool :=
  negb (is_pointer ty)
  || match typeof a with Tpointer _ _ | Tarray _ _ _ | Tfunction _ _ _ => true | _ => false end
  || match a with Econst_int _ _ | Econst_long _ _ => true | _ => false end.

(** Pointers in the memory of a tracked resource may lead to memory that goes away with it. What the monitor
  sees of them is the borrow that [fetch] makes. [plain ce E lv a]: the value of [a] has no such pointer that [fetch] misses, as in a
  structure that is loaded as a whole. [numbers_only] says that a structure has no pointers. What is only used to find [a], as [s->next] in
  [s->next->len], is part of what the monitor sees used, so it does not matter here. Pointers found in other
  memory do not point to a tracked resource: see [Provenance]. *)

Definition untracked (E: penv) (l: list place) : bool :=
  forallb (fun q => match lookup E q with Some _ => false | None => true end) l.

(** What [a] points to does not belong to a tracked resource. *)

Definition leads_outside (E: penv) (lv: bool) (a: expr) : bool :=
  untracked E (roots lv a) && match read_from lv a with Some b => untracked E (roots false b) | None => true end.

Fixpoint plain (ce: composite_env) (E: penv) (lv: bool) (a: expr) : bool :=
  match a with
  | Ederef a ty =>
      if lv || negb (loads ty) && negb (copied ty) then plain ce E false a
      else negb (holds_pointer ty) || numbers_only ce 20 ty || leads_outside E false a
  | Efield a _ ty =>
      match var_base a with
      | Some _ => true
      | None =>
          if lv || negb (loads ty) && negb (copied ty) then plain ce E true a
          else negb (holds_pointer ty) || numbers_only ce 20 ty || leads_outside E true a
      end
  | Eaddrof a _ => plain ce E true a
  | Ecast a _ => plain ce E false a
  | Ebinop op a b _ => forallb (fun x => x) (sources op (typeof a) (typeof b) (plain ce E false a) (plain ce E false b))
  | _ => true
  end.

(** For values that go through [fetch]. *)

Definition traced (ce: composite_env) (E: penv) (a: expr) : bool :=
  match read_from false a with Some _ => true | None => plain ce E false a end.

(** [a] is a pointer that was read from a tracked resource. *)

Definition found (E: penv) (a: expr) : bool :=
  match read_from false a with Some b => negb (untracked E (roots false b)) | None => false end.

(** The checker only needs to know which variables are local. *)

Fixpoint locals (vars: list (ident * type)) (e: env) : env :=
  match vars with
  | nil => e
  | (id, ty) :: vars' => locals vars' (PTree.set id (1%positive, ty) e)
  end.


(** ** Pointers of unknown origin

  A pointer that was found in memory, made from an integer, or returned by a function whose
  signature does not say what it is, has no handle. The monitor allows to release it, as it
  allows to release [NULL]. The checker does not. This is not needed by any proof: the theorems
  are about tracked resources only. It is there because it would be misleading to accept such a
  release.

  Variables are marked if they may hold such a pointer at any time. *)

Definition marks : Type := (PTree.t unit * PTree.t unit)%type.

Definition marked (F: marks) (q: place) : bool :=
  match q with
  | PTemp id => match (fst F)!id with Some _ => true | None => false end
  | PVar id => match (snd F)!id with Some _ => true | None => false end
  end.

Fixpoint unknown (e: env) (F: marks) (a: expr) : bool :=
  match a with
  | Etempvar id _ => marked F (PTemp id)
  | Evar id ty => if is_local e id then marked F (PVar id) else holds_pointer ty
  | Eaddrof a _ => match var_base a with Some q => marked F q | None => false end
  | Ederef _ ty => holds_pointer ty
  | Efield a _ ty =>
      match var_base a with
      | Some (PVar id) => if is_local e id then marked F (PVar id) else holds_pointer ty
      | _ => holds_pointer ty
      end
  | Ecast a ty => negb (converts ty a) || unknown e F a
  | Ebinop _ a b _ => unknown e F a || unknown e F b
  | _ => false
  end.

(** Whether the result of calling [a] is a pointer that its signature does not describe. *)

Definition undescribed (sp cl: spec) (e: env) (a: expr) : bool :=
  match typeof a with Tfunction _ ty _ | Tpointer (Tfunction _ ty _) _ => is_pointer ty | _ => true end
  && match callee sp e a, callee cl e a with
     | Some sg, _ | None, Some sg => match sig_result sg with RNone => true | _ => false end
     | None, None => true
     end.

Fixpoint mark_in (sp cl: spec) (e: env) (s: statement) (F: marks) : marks :=
  match s with
  | Sset id a => if unknown e F a then (PTree.set id tt (fst F), snd F) else F
  | Sassign a1 a2 =>
      match var_base a1 with
      | Some (PVar id) =>
          if is_local e id && holds_pointer (typeof a1) && unknown e F a2
          then (fst F, PTree.set id tt (snd F)) else F
      | _ => F
      end
  | Scall (Some id) a _ =>
      if undescribed sp cl e a then (PTree.set id tt (fst F), snd F) else F
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 =>
      mark_in sp cl e s2 (mark_in sp cl e s1 F)
  | Sswitch _ sl => mark_cases sp cl e sl F
  | _ => F
  end
with mark_cases (sp cl: spec) (e: env) (sl: labeled_statements) (F: marks) : marks :=
  match sl with LSnil => F | LScons _ s sl => mark_cases sp cl e sl (mark_in sp cl e s F) end.

(** Several rounds, for loops. *)

Definition marks_of (sp cl: spec) (e: env) (s: statement) (F: marks) : marks :=
  Nat.iter 4 (mark_in sp cl e s) F.

(** At the start, these are the pointers among the parameters that have no handle in [lp],
  because the claim calls them untracked. *)

Fixpoint param_marks (params: list (ident * type)) (lp: list (option handle)) : marks :=
  match params, lp with
  | (id, ty) :: params, oh :: lp =>
      let F := param_marks params lp in
      match oh with
      | None => if is_pointer ty then (PTree.set id tt (fst F), snd F) else F
      | Some _ => F
      end
  | _, _ => (PTree.empty _, PTree.empty _)
  end.

(** No pointer of unknown origin is given away. *)

Fixpoint gives_known (e: env) (F: marks) (E: penv) (ml: list pmode) (al: list expr) : bool :=
  match ml, al with
  | m :: ml, a :: al =>
      (negb (consumes m) || negb (unknown e F a)
       || match handle_of E a with Some _ => true | None => false end)
      && gives_known e F E ml al
  | _, _ => true
  end.

(** A function that promises a resource does not return a pointer of unknown origin: the first
  statement that might. *)

Fixpoint strange_return (e: env) (F: marks) (s: statement) : option statement :=
  match s with
  | Sreturn (Some a) => if unknown e F a then Some s else None
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 =>
      match strange_return e F s1 with Some s => Some s | None => strange_return e F s2 end
  | Sswitch _ sl => strange_case e F sl
  | _ => None
  end
with strange_case (e: env) (F: marks) (sl: labeled_statements) : option statement :=
  match sl with
  | LSnil => None
  | LScons _ s sl => match strange_return e F s with Some s => Some s | None => strange_case e F sl end
  end.

Definition strange_result (sp cl: spec) (f: function) (r: rmode) (lp: list (option handle))
    : option statement :=
  let e := locals (fn_vars f) empty_env in
  match r with
  | ROwned | RMoveOf _ => strange_return e (marks_of sp cl e (fn_body f) (param_marks (fn_params f) lp)) (fn_body f)
  | _ => None
  end.

(** A tracked pointer is stored only in a local variable, and not beside another
  tracked pointer in the same structure. If the structure has only one pointer, then the new one replaces it. *)

Definition store_ok (ce: composite_env) (E: penv) (e: env) (a1 a2: expr) : bool :=
  match stored_handle E a1 a2 with
  | None => true
  | oh =>
      local_base e a1 &&
      match var_base a1 with
      | Some p => overwrites ce a1 || match lookup E p with None => true | oh' => same_handle oh oh' end
      | None => false
      end
  end.

(** ** Variables whose address leaks

  A tracked pointer may be kept in a local variable, but then the variable's address
  must not get out of sight: a pointer to it would be another way to reach what it
  holds. [Escape] proves that the restrictions below are sufficient for that. *)

(** [addrs lv a]: the variables that the value of [a] may point to. With [lv = true],
  [a] is taken as an l-value, that is, its address. *)

Fixpoint addrs (lv: bool) (a: expr) : list ident :=
  match a with
  | Evar id ty => if lv || negb (loads ty) then id :: nil else nil
  | Ederef a ty => if lv || negb (loads ty) then addrs false a else nil
  | Efield a _ ty => if lv || negb (loads ty) then addrs true a else nil
  | Eaddrof a _ => addrs true a
  | Ecast a _ => addrs false a
  | Ebinop op a b _ => concat (sources op (typeof a) (typeof b) (addrs false a) (addrs false b))
  | _ => nil
  end.

(** [memcpy(&o2, &o, sizeof o)] would copy a tracked pointer from [o] out of sight. It breaks what
  is assumed of trusted functions, but that is easy to overlook. So the address of a variable
  that holds a tracked pointer is only given to parameters that point to pointers, or to
  structures, according to their type. The address of a field that has only numbers, such as [&d.pages], may also be given to a parameter that
  points to numbers, but not to [void] or [char], as these can stand for anything. This is not needed by any proof either. *)

Fixpoint number_part (ce: composite_env) (a: expr) : bool :=
  match a with
  | Ecast a _ => number_part ce a
  | Eaddrof (Efield _ _ ty) _ | Efield _ _ (Tarray _ _ _ as ty) => numbers_only ce 20 ty
  | _ => false
  end.

Definition plain_number (ty: type) : bool :=
  match ty with Tint I8 _ _ => false | Tint _ _ _ | Tlong _ _ | Tfloat _ _ => true | _ => false end.

Fixpoint shows_pointers (ce: composite_env) (E: penv) (targs: list type) (al: list expr) : bool :=
  match targs, al with
  | ty :: targs, a :: al =>
      match addrs false a, handle_of E a with
      | _ :: _, Some _ => match ty with Tpointer ty' _ => holds_pointer ty' || plain_number ty' && number_part ce a | _ => true end
      | _, _ => true
      end
      && shows_pointers ce E targs al
  | _, _ => true
  end.

Definition typed_addresses (ce: composite_env) (E: penv) (a: expr) (al: list expr) : bool :=
  match typeof a with Tfunction targs _ _ => shows_pointers ce E targs al | _ => true end.

(** The variables that [a] may access through a pointer to them, or in a way that does not fit their type. [fits] says of
  a field that it has the type that its structure gives it: a field that is taken for a number must be one. *)

Fixpoint derefs (fits: expr -> bool) (a: expr) : list ident :=
  match a with
  | Ederef a _ => addrs false a ++ derefs fits a
  | Efield b _ ty =>
      match var_base b with
      | Some (PVar id) => if is_long ty && in_structs b && negb (fits a) then id :: nil else nil
      | Some _ => nil
      | None => addrs true b end ++ derefs fits b
  | Eaddrof a _ | Eunop _ a _ | Ecast a _ => derefs fits a
  | Ebinop _ a b _ => derefs fits a ++ derefs fits b
  | _ => nil
  end.

(** Fields are selected from l-values only, as in the code that clightgen writes. *)

Definition is_lvalue (a: expr) : bool :=
  match a with Evar _ _ | Ederef _ _ | Efield _ _ _ => true | _ => false end.

Fixpoint regular (a: expr) : bool :=
  match a with
  | Efield a _ _ => is_lvalue a && regular a
  | Ederef a _ | Eaddrof a _ | Eunop _ a _ | Ecast a _ => regular a
  | Ebinop _ a b _ => regular a && regular b
  | _ => true
  end.

Definition exprs_of (s: statement) : list expr :=
  match s with
  | Sset _ a | Sreturn (Some a) | Sifthenelse a _ _ | Sswitch a _ => a :: nil
  | Sassign a1 a2 => a1 :: a2 :: nil
  | Scall _ a al => a :: al
  | _ => nil
  end.

(** The argument whose resource the result has. *)

Definition source (r: rmode) : option nat :=
  match r with RMoveOf n | RBorrowOf n => Some n | _ => None end.

(** The result of the call may point into the argument that it comes from. *)

Definition gives_back (sg: fsig) (optid: option ident) : bool :=
  match sig_out sg, optid with Some _, _ => true | None, Some _ => sig_echo sg | None, None => false end.

(** The variables whose address [s] may leak. Passing it to a primitive is no leak,
  unless the primitive stores that argument in the structure it returns, or returns it. *)

Definition shown (fits: expr -> bool) (sp: spec) (e: env) (s: statement) : list ident :=
  match s with
  | Sset _ a | Sreturn (Some a) => derefs fits a ++ addrs false a
  | Sassign a1 a2 =>
      derefs fits a1 ++ derefs fits a2 ++ (if copied (typeof a1) then nil else addrs false a2)
  | Scall optid a al =>
      derefs fits a ++ flat_map (derefs fits) al ++
      match callee sp e a with
      | Some sg =>
          match gives_back sg optid, source (sig_result sg) with
          | true, Some j =>
              match nth_error al j with Some a => addrs false a | None => nil end
          | _, _ => nil
          end
      | None => flat_map (addrs false) al
      end
  | Sifthenelse a _ _ | Sswitch a _ => derefs fits a
  | _ => nil
  end.

Fixpoint shown_in (sp: spec) (e: env) (s: statement) (t: PTree.t unit) : PTree.t unit :=
  let t := fold_left (fun t id => PTree.set id tt t) (shown (fun _ => true) sp e s) t in
  match s with
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 =>
      shown_in sp e s1 (shown_in sp e s2 t)
  | Sswitch _ sl => shown_cases sp e sl t
  | _ => t
  end
with shown_cases (sp: spec) (e: env) (sl: labeled_statements) (t: PTree.t unit) : PTree.t unit :=
  match sl with LSnil => t | LScons _ s sl => shown_in sp e s (shown_cases sp e sl t) end.

(** The variables that may hold tracked pointers. Nothing is proved about this set, as
  the checker verifies at each statement that it is respected. What is copied into a variable that is
  shown must come from one that is, too. *)

Fixpoint copied_to_shown (s: statement) (t: PTree.t unit) : PTree.t unit :=
  match s with
  | Sassign a1 a2 =>
      match copied (typeof a1), var_base a1, var_base a2 with
      | true, Some (PVar x), Some (PVar y) => match t!x with Some _ => PTree.set y tt t | None => t end
      | _, _, _ => t end
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => copied_to_shown s1 (copied_to_shown s2 t)
  | Sswitch _ sl => cases_to_shown sl t
  | _ => t
  end
with cases_to_shown (sl: labeled_statements) (t: PTree.t unit) : PTree.t unit :=
  match sl with LSnil => t | LScons _ s sl => copied_to_shown s (cases_to_shown sl t) end.

(** Only for local variables: the others are never hidden. *)

Definition hidden_in (sp: spec) (e: env) (s: statement) : ident -> bool :=
  let t := Nat.iter 3 (copied_to_shown s) (shown_in sp e s (PTree.empty _)) in
  fun id => match e!id, t!id with Some _, None => true | _, _ => false end.

(** Two variables with the same abstract handle hold the same resource only if that
  handle is still usable. So a value that may come from both needs that. *)

Definition is_tracked (E: penv) (p: place) : bool :=
  match lookup E p with Some _ => true | None => false end.

Definition sure (E: penv) (L: ledger) (a: expr) : bool :=
  match filter (is_tracked E) (roots false a) with
  | nil => true
  | p :: l =>
      forallb (fun q => proj_sumbool (place_eq p q)) l
      || match lookup E p with Some h => usableb L h | None => false end
  end.

(** The result of a primitive has a handle if its signature says where it comes from. *)

Definition fits_result (sg: fsig) : bool :=
  match sig_result sg with
  | RMoveOf n => match nth_error (sig_params sg) n with Some PMove => true | _ => false end
  | RBorrowOf n =>
      match nth_error (sig_params sg) n with Some (PBorrow | PPrune | PMove) => true | _ => false end
  | ROwned => match sig_out sg with   (* not used for functions that a program calls *)
              | Some n => match nth_error (sig_params sg) n with Some PMove => false | _ => true end
              | None => true end
  | RNone => true
  end.

Definition none_hidden (hidden: ident -> bool) (l: list ident) : bool :=
  forallb (fun id => negb (hidden id)) l.

(** The address of a variable may be shown, for example because pointers into its own array are handed
  out. Then [Escape] does not follow what it holds: no block that it points to is known to be
  tracked. The monitor and the checker still treat the variable as the owner of what it holds.

  [a] gives access to pointers from such variables only, or to none with a handle. So it can be stored in
  such a variable. *)

Definition unfollowed (hidden: ident -> bool) (E: penv) (a: expr) : bool :=
  none_hidden hidden (addrs false a) &&
  forallb (fun q => negb (is_tracked E q) || match q with PVar id => negb (hidden id) | PTemp _ => false end)
          (roots false a).

(** Whether a tracked pointer stored by [a1 = a2] stays in sight. *)

Definition store_hidden (ce: composite_env) (hidden: ident -> bool) (E: penv) (L: ledger) (a1 a2: expr) : bool :=
  match stored_handle E a1 a2 with
  | None => true
  | Some h =>
      match var_base a1 with
      | Some (PVar id) =>
          (hidden id || unfollowed hidden E a2) &&
          (overwrites ce a1 || negb (is_tracked E (PVar id)) || usableb L h)
      | _ => false
      end
  end.

(** No tracked pointer is passed as an argument that the signature calls [untracked], except for
  the address of the variable for the result. The soundness proof does not need this, but such a
  signature is a mistake: the function would get a pointer that nobody checks. The same holds for a structure
  that is passed as a whole, because the function reads it. Numbers that were
  read from a tracked structure, such as a length, are fine. *)

Definition none_ignored (sg: fsig) (E: penv) (al: list expr) : bool :=
  forallb (fun j => match nth_error (sig_params sg) j, nth_error al j, sig_out sg with
                    | Some PIgnore, Some a, out =>
                        match out with Some n => Nat.eqb n j | None => false end
                        || match typeof a, handle_of E a with (Tpointer _ _ | Tstruct _ _ | Tunion _ _), Some _ => false | _, _ => true end
                    | _, _, _ => true
                    end) (seq 0 (length al)).

(** A call has as many arguments as the signature says. A function with a variable number of
  arguments, such as [printf], may have more. The monitor does not look at those, so they must
  not be tracked. *)

Definition enough_args (sg: fsig) (a: expr) (E: penv) (al: list expr) : bool :=
  Nat.eqb (length (sig_params sg)) (length al)
  || match typeof a with
     | Tfunction _ _ cc => match cc_vararg cc with Some _ => true | None => false end
     | _ => false
     end
     && Nat.leb (length (sig_params sg)) (length al)
     && forallb (fun a => match handle_of E a with None => true | Some _ => false end)
                (skipn (length (sig_params sg)) al).

(** The signature of a primitive with a variable number of arguments can list more parameters than the type does. A call can
  have fewer arguments than that. So [trust printf(borrow, ...)] is a signature that goes on with many [PBorrow]s, and the monitor
  looks at the arguments that are there. *)

Definition enough_for (sg: fsig) (a: expr) (E: penv) (al: list expr) : bool :=
  enough_args sg a E al
  || match typeof a with
     | Tfunction tys _ cc =>
         match cc_vararg cc with Some _ => true | None => false end
         && Nat.leb (length tys) (length al) && Nat.leb (length al) (length (sig_params sg))
         && forallb (fun m => match m with PBorrow | POverlap => true | _ => false end) (skipn (length tys) (sig_params sg))
     | _ => false
     end.

(** The same for pointers that were read from a tracked resource: nobody checks those that are passed as [untracked], or after the
  arguments that the signature lists. *)

Definition none_lost (sg: fsig) (E: penv) (al: list expr) : bool :=
  forallb (fun j => match nth_error al j with
                    | Some a => negb (found E a) || match nth_error (sig_params sg) j with Some PIgnore | None => false | Some _ => true end
                    | None => true end) (seq 0 (length al)).

Definition names_function (a: expr) : bool :=
  match typeof a with Tfunction _ _ _ => true | _ => false end.

(** The variable passed as argument [n], or the part of it, has the type that the callee [a] writes. *)

Definition out_fits (ce: composite_env) (a: expr) (al: list expr) (n: nat) : bool :=
  match typeof a, nth_error al n with
  | Tfunction targs _ _, Some (Eaddrof q _) =>
      match nth_error targs n with
      | Some (Tpointer ty' _) => proj_sumbool (type_eq (typeof q) ty') && fills_all ce q
      | _ => false
      end
  | _, _ => false
  end.

(** The call [a(al)] gives a constant such as [NULL] instead of a variable for the result, which
  the function must not write then. *)

Fixpoint constant (a: expr) : bool :=
  match a with
  | Econst_int _ _ | Econst_long _ _ => true
  | Ecast a _ => constant a
  | _ => false
  end.

Definition no_variable (al: list expr) (n: nat) : bool :=
  match nth_error al n with Some a => constant a | None => false end.

(** A structure is copied from a variable, or from an address that is not the one of a hidden
  variable. If the address belongs to a tracked resource, the structure must have no pointers in it, as
  they may not outlive the resource. The proofs do not need that. *)

Definition pointer_free (ce: composite_env) (ty: type) : bool := numbers_only ce 20 ty.

Definition copy_ok (ce: composite_env) (hidden: ident -> bool) (E: penv) (a: expr) : bool :=
  match var_base a with
  | Some _ => true
  | None =>
      none_hidden hidden (addrs false a)
      && match handle_of E a with None => true | Some _ => pointer_free ce (typeof a) end
  end.

(** The 64-bit integer fields of a local structure never hold a tracked pointer: see [Numbers].
  So [v.len + 1] is a number, even if another field of [v] holds one. *)

Fixpoint number_value (ce: composite_env) (hidden: ident -> bool) (E: penv) (a: expr) : bool :=
  match handle_of E a with None => none_hidden hidden (addrs false a) | Some _ => false end
  || match a with
     | Efield _ _ ty => is_small ty || is_long ty && number_place ce a
     | Ebinop _ a b _ => number_value ce hidden E a && number_value ce hidden E b
     | Ecast a _ => number_value ce hidden E a
     | Evar _ ty | Ederef _ ty => is_small ty
     | _ => false
     end.

(** No tracked pointer is stored there. *)

Fixpoint whole_type (a: expr) : type :=
  match a with Efield a _ _ => whole_type a | _ => typeof a end.

Definition spares_numbers (ce: composite_env) (a1 a2: expr) : bool :=
  negb (is_struct (whole_type a1)) ||
  match path ce a1 with
  | Some (_, _, false) => true
  | Some (_, _, true) =>
      if copied (typeof a1)
      then number_place ce a2 && alike (typeof a2) (typeof a1)
      else is_pointer (typeof a1) || is_small (typeof a1)
  | None => false
  end.

(** A primitive may rely on that. It gets the address of such a variable only as a pointer to
  the right type, or a copy of the variable, and no pointers as numbers. *)

Definition number_arg (ce: composite_env) (hidden: ident -> bool) (E: penv) (ty: type) (a: expr) : bool :=
  match ty with
  | Tlong _ _ => number_value ce hidden E a
  | Tpointer (Tstruct _ _ as t) _ =>
      none_hidden hidden (addrs false a)
      || match a with Eaddrof p _ => number_place ce p && alike t (typeof p) | _ => false end
  | Tstruct _ _ => none_hidden hidden (addrs false a) || number_place ce a && alike ty (typeof a)
  | _ => true
  end.

Definition number_args (ce: composite_env) (hidden: ident -> bool) (E: penv) (a: expr) (al: list expr) : bool :=
  match typeof a with
  | Tfunction targs _ _ => forallb (fun x => number_arg ce hidden E (fst x) (snd x)) (combine targs al)
  | _ => true
  end.

(** Argument [j] is a variable that the function updates: it takes what the variable owns, and
  gives it something new to own. *)

Definition updates (sg: fsig) (j: nat) : bool :=
  match sig_out sg, sig_result sg, nth_error (sig_params sg) j with
  | Some n, ROwned, Some PDrop => Nat.eqb n j
  | _, _, _ => false
  end.

Definition renews (sg: fsig) : bool :=
  match sig_out sg with Some n => updates sg n | None => false end.

(** The function moves pointers between variables that its arguments point to, and one of them is the
  variable for the result. It releases none of them. This is only used for helpers: a function that
  a program calls cannot have such a signature. *)

Definition moving (sg: fsig) : bool :=
  match sig_out sg, sig_result sg with
  | Some n, ROwned => match nth_error (sig_params sg) n with Some PMove => true | _ => false end
  | _, _ => false
  end.

(** The arguments that the result may come from. What an updated variable owns afterwards may be the
  same memory as before, or that of another argument that is dropped, or moved. *)

Definition hands_over (sg: fsig) (m: pmode) : bool :=
  match m with PDrop => renews sg | PMove => moving sg | _ => false end.

Definition comes_from (sg: fsig) (j: nat) : bool :=
  match source (sig_result sg) with
  | Some n => Nat.eqb n j
  | None => match nth_error (sig_params sg) j with Some m => hands_over sg m | None => false end
  end.

(** The same for all that a call may store in the variable for its result. *)

Definition sources_unfollowed (hidden: ident -> bool) (E: penv) (sg: fsig) (al: list expr) : bool :=
  forallb (fun j => negb (comes_from sg j) ||
                    match nth_error al j with Some a => unfollowed hidden E a | None => true end)
          (seq O (length al)).

(** What [exec] requires of every statement so that no tracked pointer escapes. *)

Definition contained (ce: composite_env) (sp: spec) (e: env) (hidden: ident -> bool) (E: penv) (L: ledger)
                     (s: statement) : bool :=
  none_hidden hidden (shown (number_place ce) sp e s) && forallb regular (exprs_of s) &&
  match s with
  | Sset _ a | Sreturn (Some a) => sure E L a
  | Sassign a1 a2 =>
      sure E L a2 && store_hidden ce hidden E L a1 a2 &&
      (negb (copied (typeof a1)) || copy_ok ce hidden E a2) &&
      match stored_handle E a1 a2 with None => true
      | Some _ => spares_numbers ce a1 a2 || negb (copied (typeof a1)) && number_value ce hidden E a2
                  || unfollowed hidden E a2 end
  | Scall _ a al =>
      forallb (sure E L) al &&
      match callee sp e a with
      | Some sg =>
          names_function a && fits_result sg && number_args ce hidden E a al &&
          match sig_out sg with
          | None => true
          | Some n =>
              no_variable al n
              || match out_var e al n with
                 | Some id => hidden id || sources_unfollowed hidden E sg al | None => false end
                 && out_fits ce a al n
          end
      | None => true
      end
  | _ => true
  end.

(** ** Calls through a pointer

  Clight gives a meaning to such a call only if the function that is called has exactly the type
  that the pointer has at the call. So it is one of the functions of the program with that type. *)

(** The type of the functions that [a] may point to, if it does not name one. *)

Definition through (a: expr) : option type :=
  match a, typeof a with
  | Evar _ (Tfunction _ _ _), _ => None
  | _, Tfunction tys ty cc | _, Tpointer (Tfunction tys ty cc) _ => Some (Tfunction tys ty cc)
  | _, _ => None
  end.

Inductive targets : Type :=
  | Reaches (l: list fsig)    (**r functions with these claims *)
  | MayReach (id: ident).     (**r among others this one, which has no claim *)

Fixpoint gather (cl: spec) (ty: type) (defs: list (ident * globdef fundef type)) : targets :=
  match defs with
  | nil => Reaches nil
  | (id, Gfun fd) :: defs =>
      if type_eq (type_of_fundef fd) ty then
        match fd, cl!id, gather cl ty defs with
        | Internal _, Some sg, Reaches l => Reaches (if in_dec fsig_eq sg l then l else sg :: l)
        | _, _, MayReach id' => MayReach id'   (* the last one: clightgen puts builtins first *)
        | _, _, _ => MayReach id
        end
      else gather cl ty defs
  | _ :: defs => gather cl ty defs
  end.

(** If there is no such function, then there is no such call. The check goes on after it all the
  same, as if it had a result without a handle. *)

Definition may_reach (cl: spec) (p: program) (ty: type) : targets :=
  match gather cl ty (prog_defs p) with
  | Reaches nil =>
      let tys := match ty with Tfunction tys _ _ => tys | _ => nil end in
      Reaches (mk_fsig (map (fun _ => PIgnore) tys) RNone :: nil)
  | t => t
  end.

(** What the checker needs to know about the rest of the program: this, and the structures. *)

Record outlook : Type := mk_outlook {
  reaches :> type -> targets;
  structures : composite_env
}.

Definition pointed (cl: spec) (p: program) : outlook := mk_outlook (may_reach cl p) (prog_comp_env p).

Arguments pointed : simpl never.
Arguments reaches : simpl never.

(** ** The checker *)

(** Why a check failed. The proofs do not look at this: it is only for messages. *)

Inductive reason : Type :=
  | Violation (v: violation)
  | LoadsPointer       (**r loads a pointer from the memory of a tracked resource *)
  | UnknownPointer     (**r releases or gives away a pointer of unknown origin *)
  | StrayPointer       (**r releases what never came from a primitive: see [Strays] *)
  | MovedPointer       (**r releases what does not point to the start of a resource: the same *)
  | NeverSet (a: expr)   (**r uses this variable, or a part of it, but may not have set it: the same *)
  | ReadsUnset (a: expr) (**r calls a function that reads a part of this, but may not have set that: the same *)
  | UnsureStore        (**r stores a pointer in a container that may not be one to release: see [Stores] *)
  | SeveralPointers    (**r an expression that could be one of several tracked pointers *)
  | StoresPointer      (**r stores a tracked pointer outside a local variable *)
  | Leaks              (**r a tracked pointer in a variable whose address leaks *)
  | WrongArguments     (**r a call that does not fit the signature *)
  | NoSignature        (**r a call to a function without one *)
  | MayCall (id: ident)  (**r a call through a pointer, maybe to this function without a claim *)
  | Unsupported        (**r a kind of statement the checker does not handle *)
  | NoInvariant        (**r no invariant found for a loop *)
  | StrayJump          (**r a [break] or [continue] in the wrong place *)
  | WrongResult.       (**r a return that does not fit the claim *)

Record error : Type := mk_error {
  why : reason;
  at_stmt : option statement;
  at_env : penv;
  at_ledger : ledger
}.

(** The outcome of checking the rest of the function from some point. [Weaken d ps]
  says that the invariant proposed for the loop at depth [d] does not hold, and
  would have to change for the variables [ps]. [Arrived E L] says that the end of a
  statement is reached in a state that has not been checked. *)

Inductive answer : Type :=
  | Pass
  | Fail (e: error)
  | Weaken (d: nat) (ps: list (place * proposal))
  | Arrived (E: penv) (L: ledger).   (**r see [join] *)

Definition both (a b: answer) : answer := match a with Pass => b | _ => a end.
(** All of them have to pass. *)

Fixpoint each {A} (f: A -> answer) (l: list A) : answer :=
  match l with nil => Pass | x :: l' => both (f x) (each f l') end.

Definition guard (b: bool) (e: error) (a: answer) : answer := if b then a else Fail e.

(** Say where a failure is, if it does not say so itself. *)

Definition located (s: statement) (a: answer) : answer :=
  match a with
  | Fail (mk_error w None E L) => Fail (mk_error w (Some s) E L)
  | _ => a
  end.

Definition check_cont : Type := penv -> ledger -> answer.

Definition fail_cont : check_cont := fun E L => Fail (mk_error StrayJump None E L).

Definition check_after {A} (r: outcome (A * ledger)) (s: statement) (E: penv) (L: ledger)
    (K: A -> ledger -> answer) : answer :=
  match r with
  | Ok (a, L') => K a L'
  | Bad v => Fail (mk_error (Violation v) (Some s) E L)
  end.

(** What a call to a primitive does to the ledger, the handle it returns, and what the variables stand for after it: in the
  monitor, and then in the checker. [ps] are the variables of the function. *)

Definition call_effect (E: penv) (sg: fsig) (a: expr) (al: list expr) : M (option handle) :=
  bind (use_places E (uses false a ++ flat_map (uses false) al)) (fun _ =>
  bind (fetch_all E al) (fun hl =>
  bind (pass (sig_params sg) hl) (fun hl =>
  produce (sig_result sg) hl))).

Definition whole_effect (ps: list place) (E: penv) (sg: fsig) (a: expr) (al: list expr) : M (option handle * penv) :=
  bind (use_places E (uses false a ++ flat_map (uses false) al)) (fun _ =>
  bind (fetch_all E al) (fun hl =>
  bind (pass (sig_params sg) hl) (fun hl' =>
  bind (produce (sig_result sg) hl') (fun res =>
  bind (keep_given ps sg E al hl) (fun E1 => ret (res, E1)))))).

Definition strict_effect (ps: list place) (E: penv) (sg: fsig) (a: expr) (al: list expr) : M (option handle * penv) :=
  bind (use_places E (uses false a ++ flat_map (uses false) al)) (fun _ =>
  bind (fetch_all E al) (fun hl =>
  bind (fun A => Ok (A, A)) (fun A0 =>
  bind (strict_pass (sig_params sg) hl) (fun hl' =>
  bind (produce (sig_result sg) hl') (fun res =>
  bind (strict_keep A0 ps sg E al hl) (fun E1 => ret (res, E1))))))).

(** The same for a function with a claim. *)

(** The arguments that the signature lists. A function with a variable number of them can get more: see [enough_args]. *)

Definition listed {A: Type} (sg: fsig) (l: list A) : list A := firstn (length (sig_params sg)) l.

Definition claim_effect (E: penv) (sg: fsig) (a: expr) (al: list expr) : M (option handle) :=
  bind (use_places E (uses false a ++ flat_map (uses false) al)) (fun _ =>
  bind (fetch_all E al) (fun hl =>
  bind (claim_call sg (listed sg hl)) (fun _ =>
  claim_result (sig_result sg) (listed sg hl)))).

(** [a] names a function, and is not a variable that points to one. *)

Definition is_function (a: expr) : bool :=
  match a with Evar _ (Tfunction _ _ _) => true | _ => false end.

(** Reaching the head of the loop at depth [d], whose invariant is [I]. *)

Definition back (pin: option resource) (d: nat) (I: penv * ledger) : check_cont := fun E L =>
  let m := match_states E L (fst I) (snd I) in
  match bad m with
  | nil => guard (instance pin (to_nothing m) (to_h m) (to_r m) E L (fst I) (snd I))
                 (mk_error NoInvariant None E L) Pass
  | _ => Weaken d (propose m E L (fst I) (snd I))
  end.

(** Look for an invariant. [body I] checks the loop body from [I]. *)

Fixpoint iterate (pin: option resource) (fuel: nat) (d: nat)
                 (body: penv * ledger -> answer)
                 (E: penv) (L: ledger) (I: penv * ledger) {struct fuel} : answer :=
  match fuel with
  | O => Fail (mk_error NoInvariant None E L)
  | S fuel' =>
      match both (back pin d I E L) (body I) with
      | Weaken d' ps =>
          if Nat.eqb d d' then iterate pin fuel' d body E L (forget ps (fst I) (snd I))
          else Weaken d' ps
      | a => a
      end
  end.

Definition max_iterations : nat := 50.

(** Statements such as [if] can end in several ways. Checking what follows each time would take
  time that is exponential in the number of these statements. So [join f K] first runs the
  statement, [f], without what follows, [K], to find a state in which it ends. If the others are
  instances of it, checking [K] once is enough. It has to pass from this state anyway, so
  nothing is lost. If they are not, another one is tried, and in the end [K] is checked each
  time.

  Trying takes time as well, which would add up for conditions inside others. [quick] says that
  [K] takes no time, so that there is nothing to gain. [f] is told the same about what it is
  given. *)

Definition into (pin: option resource) (I: penv * ledger) : check_cont := fun E L =>
  let m := match_states E L (fst I) (snd I) in
  match bad m with
  | nil => if instance pin (to_nothing m) (to_h m) (to_r m) E L (fst I) (snd I) then Pass else Arrived E L
  | _ => Arrived E L
  end.

Fixpoint join_at (pin: option resource) (tries: nat) (f: bool -> check_cont -> answer)
                 (K: check_cont) (I: penv * ledger) : answer :=
  match f true (into pin I) with
  | Pass => K (fst I) (snd I)
  | Arrived E L =>
      match tries with
      | O => f false K
      | S tries' => join_at pin tries' f K (E, trim E L)
      end
  | a => a
  end.

Definition join (pin: option resource) (quick: bool) (f: bool -> check_cont -> answer)
                (K: check_cont) : answer :=
  if quick then f true K else
  match f true Arrived with
  | Arrived E L => join_at pin 2 f K (E, trim E L)
  | a => a
  end.

(** Keep [simpl] from unrolling the search. *)

Arguments iterate : simpl never.
Arguments join : simpl never.
Arguments contained : simpl never.
Arguments guard : simpl never.

(** What stays the same while a function is checked. *)

Record job : Type := mk_job {
  fuel : nat;                  (**r how often to look for a loop invariant *)
  trusted : spec;
  claims : spec;
  by_pointer : outlook;        (**r what a call through a pointer may reach *)
  local_env : env;
  variables : list place;
  hidden : ident -> bool;      (**r the variables that may hold tracked pointers *)
  inner : bool;                (**r see [passes_place] *)
  strangers : marks;           (**r and those that may hold pointers of unknown origin *)
  pinned_res : option resource;
  on_return : option handle -> ledger -> answer
}.

(** *** The resources of a function that is given a container

  A function such as [bool fill(vec *v, int n)] gets the address of a variable of its caller. What it does to that
  variable is proved by looking at memory, in [Bodies] and [Inside]. But these proofs say nothing
  about what the function allocates for itself. For that, the checker looks at the body as well, with [inner]: nothing
  that comes from the parameters is tracked, and the function may pass such an address on, as in [push(v, i)]. *)

Definition untracked_address (hid: ident -> bool) (E: penv) (al: list expr) (n: nat) : bool :=
  match nth_error al n with
  | Some a => match handle_of E a with None => none_hidden hid (addrs false a) | Some _ => false end
  | None => false
  end.

(** For this call, the signature of the callee [a] says nothing about a variable for the result. *)

Definition without_out (sp: spec) (a: expr) : spec :=
  match a with
  | Evar id _ => match sp!id with Some sg => PTree.set id (mk_fsig (sig_params sg) RNone) sp | None => sp end
  | _ => sp
  end.

Definition passes_place (J: job) (E: penv) (L: ledger) (s: statement) : bool :=
  inner J &&
  match s with
  | Scall _ a al =>
      match callee (trusted J) (local_env J) a with
      | Some sg =>
          match sig_out sg with
          | Some n => untracked_address (hidden J) E al n && fits_result sg
                      && contained (structures (by_pointer J)) (without_out (trusted J) a) (local_env J) (hidden J) E L s
          | None => false
          end
      | None => false
      end
  | _ => false
  end.

Arguments passes_place : simpl never.

(** The reason why the conditions on an assignment or a call do not hold. *)

Definition why_not_expr (ce: composite_env) (E: penv) (a: expr) : reason :=
  if traced ce E a then SeveralPointers else LoadsPointer.

Definition why_not_assign (ce: composite_env) (E: penv) (a2: expr) : reason :=
  if plain ce E false a2 && negb (found E a2)
  then if single E a2 then StoresPointer else SeveralPointers
  else LoadsPointer.

Definition why_not_call (ce: composite_env) (E: penv) (sg: fsig) (al: list expr) : reason :=
  if negb (none_ignored sg E al && none_lost sg E al) then Violation Malformed else
  if Nat.leb (length (sig_params sg)) (length al)
  then if forallb (traced ce E) al
       then if forallb (single_fetch E) al then WrongArguments else SeveralPointers
       else LoadsPointer
  else WrongArguments.

Definition why_not_contained (ce: composite_env) (e: env) (E: penv) (L: ledger) (s: statement) : reason :=
  let several al := if forallb (sure E L) al then Leaks else SeveralPointers in
  match s with
  | Sset _ a | Sreturn (Some a) => several (a :: nil)
  | Sassign a1 a2 =>
      if by_address a1 a2 && match handle_of E a2 with None => false | Some _ => negb (pointer_free ce (typeof a2)) end
      then LoadsPointer else
      if match stored_handle E a1 a2 with None => copied (typeof a1) | Some _ => local_base e a1 end
      then several (a2 :: nil) else StoresPointer
  | Scall _ _ al => several al
  | _ => Leaks
  end.

(** [exec J d q s K Kb Kc] checks statement [s], at loop depth [d], where [K], [Kb]
  and [Kc] check what follows its normal end, [break] and [continue]. [q] says that [K] takes
  no time: see [join]. *)

Fixpoint exec (J: job) (d: nat) (q: bool) (s: statement) (K Kb Kc: check_cont) {struct s} : check_cont :=
  fun E L =>
  let e := local_env J in
  let ce := structures (by_pointer J) in
  let bad w := mk_error w (Some s) E L in
  guard (contained (structures (by_pointer J)) (trusted J) e (hidden J) E L s || passes_place J E L s) (bad (why_not_contained ce e E L s))
  match s with
  | Sskip => K E L
  | Sset id a =>
      guard (traced ce E a && single_fetch E a) (bad (why_not_expr ce E a))
      (check_after (bind (use_places E (uses false a)) (fun _ => fetch E a) L) s E L
                   (fun h => K (set_temp id h E)))
  | Sassign a1 a2 =>
      guard (plain ce E false a2 && negb (found E a2)
             && single E a2 && store_ok ce E e a1 a2) (bad (why_not_assign ce E a2))
      (check_after (use_places E (accessed a1 ++ uses true a1 ++ uses false a2 ++ copied_from a1 a2) L) s E L
                   (fun _ => K (assign_place ce E e a1 a2)))
  | Scall optid a al =>
      match callee (trusted J) e a with
      | Some sg =>
          guard (enough_for sg a E al && none_ignored sg E al && none_lost sg E al
                 && forallb (traced ce E) al && forallb (single_fetch E) al
                 && match sig_out sg with
                    | None => true
                    | Some i => no_variable al i
                                || match out_var e al i with Some _ => true | None => false end
                                || inner J
                    end) (bad (why_not_call ce E sg al))
          (guard (typed_addresses ce E a al) (bad Leaks)
          (guard (inner J || gives_known e (strangers J) E (sig_params sg) al) (bad UnknownPointer)
          (check_after (strict_effect (variables J) E sg a al L) s E L
                       (fun x => K (set_opt optid (snd (deliver sg (snd x) e al (fst x)))
                                            (fst (deliver sg (snd x) e al (fst x))))))))
      | None =>
      match callee (claims J) e a with
      | Some sg =>
          guard (is_function a
                 && enough_args sg a E al && none_lost sg E al
                 && forallb (traced ce E) al && forallb (single_fetch E) al)
                (bad (why_not_call ce E sg al))
          (guard (inner J || gives_known e (strangers J) E (sig_params sg) al) (bad UnknownPointer)
          (check_after (claim_effect E sg a al L) s E L (fun res => K (set_opt optid res E))))
      | None =>
      match through a with
      | None => Fail (bad NoSignature)
      | Some ty =>
      match by_pointer J ty with
      | MayReach id => Fail (bad (MayCall id))
      | Reaches l =>
          guard (forallb (fun sg => Nat.eqb (length (sig_params sg)) (length al)) l
                 && forallb (fun sg => none_lost sg E al) l
                 && forallb (traced ce E) al && forallb (single_fetch E) al)
                (bad (why_not_call ce E (hd (mk_fsig nil RNone) l) al))
          (guard (forallb (fun sg => gives_known e (strangers J) E (sig_params sg) al) l)
                 (bad UnknownPointer)
          (join (pinned_res J) q (fun _ K =>
             each (fun sg => check_after (claim_effect E sg a al L) s E L
                                         (fun res => K (set_opt optid res E))) l) K))
      end
      end
      end
      end
  | Ssequence s1 s2 => exec J d false s1 (exec J d q s2 K Kb Kc) Kb Kc E L
  | Sifthenelse a s1 s2 =>
      (check_after (use_places E (tested a ++ uses false a) L) s E L
                   (fun _ L' => join (pinned_res J) q (fun q' K =>
                      both (exec J d q' s1 K Kb Kc E L') (exec J d q' s2 K Kb Kc E L')) K))
  | Sloop s1 s2 =>
      join (pinned_res J) q (fun _ K =>
        iterate (pinned_res J) (fuel J) d (fun I =>
          let next := exec J (S d) true s2 (back (pinned_res J) d I) K fail_cont in
          exec J (S d) false s1 next K next (fst I) (snd I))
        E L (E, trim E L)) K
  | Sbreak => Kb E L
  | Scontinue => Kc E L
  | Sreturn None => located s (on_return J None L)
  | Sreturn (Some a) =>
      guard (traced ce E a && single_fetch E a) (bad (why_not_expr ce E a))
      (check_after (bind (use_places E (uses false a)) (fun _ => fetch E a) L) s E L
                   (fun h L' => located s (on_return J h L')))
  | Sswitch a sl =>
      (check_after (use_places E (uses false a) L) s E L
                   (fun _ L' => join (pinned_res J) q (fun q' K => exec_entries J d q' sl false K K Kc E L') K))
  | _ => Fail (bad Unsupported)
  end

(** The cases [sl], from the first one on: the same as for the sequence of their statements. *)

with exec_cases (J: job) (d: nat) (q: bool) (sl: labeled_statements) (K Kb Kc: check_cont) {struct sl} : check_cont :=
  match sl with
  | LSnil => fun E L =>
      guard (contained (structures (by_pointer J)) (trusted J) (local_env J) (hidden J) E L Sskip || passes_place J E L Sskip)
            (mk_error (why_not_contained (structures (by_pointer J)) (local_env J) E L Sskip) (Some Sskip) E L) (K E L)
  | LScons _ s sl => fun E L =>
      let s' := Ssequence s (seq_of_labeled_statement sl) in
      guard (contained (structures (by_pointer J)) (trusted J) (local_env J) (hidden J) E L s' || passes_place J E L s')
            (mk_error (why_not_contained (structures (by_pointer J)) (local_env J) E L s') (Some s') E L)
            (exec J d false s (exec_cases J d q sl K Kb Kc) Kb Kc E L)
  end

(** The same from every case on, as any of them may be chosen. Without a [default], which [dflt] tells, it may also be none.
  Nothing is lost by leaving out a case without statements, as in [case 1: case 2: ...], if another one follows. *)

with exec_entries (J: job) (d: nat) (q: bool) (sl: labeled_statements) (dflt: bool) (K Kb Kc: check_cont) {struct sl} : check_cont :=
  fun E L =>
  match sl with
  | LSnil => if dflt then Pass else K E L
  | LScons o s sl =>
      let dflt := match o with None => true | Some _ => dflt end in
      let rest := exec_entries J d q sl dflt K Kb Kc E L in
      match s, sl with
      | Sskip, LScons _ _ _ => rest
      | _, _ => both (exec J d false s (exec_cases J d q sl K Kb Kc) Kb Kc E L) rest
      end
  end.

(** Check a function's body, given its parameters [lp] and what must hold on
  return. *)

Definition check_body_in (inside: bool) (n: nat) (sp cl: spec) (pt: outlook) (f: function) (pin: option resource)
    (R: option handle -> ledger -> answer) (lp: list (option handle)) (A: ledger) : answer :=
  let e := locals (fn_vars f) empty_env in
  exec (mk_job n sp cl pt e (all_places f) (hidden_in sp e (fn_body f)) inside
               (marks_of sp cl e (fn_body f) (param_marks (fn_params f) lp)) pin R) O true (fn_body f)
       (fun _ => R None) fail_cont fail_cont
       (bind_params (fn_params f) lp penv_empty) A.

Definition check_body := check_body_in false.

Definition passes (a: answer) : bool := match a with Pass => true | _ => false end.

Definition check_function (sp cl: spec) (pt: outlook) (f: function) : bool :=
  passes (check_body max_iterations sp cl pt f None (fun _ _ => Pass) nil ledger_init).

(** Check a function against its claim. *)

Definition returns (r: rmode) (pin: option resource) (oh: option handle) (A: ledger) : answer :=
  guard (owes r pin oh A) (mk_error WrongResult None penv_empty A) Pass.

Definition check_claim (n: nat) (sp cl: spec) (pt: outlook) (f: function) (sg: fsig) : bool :=
  let ml := sig_params sg in
  let r := sig_result sg in
  let lp := fst (enter_params ml ledger_init) in
  match sig_out sg with None => true | Some _ => false end
  && Nat.eqb (length ml) (length (fn_params f)) && borrows_well ml r
  && match strange_result sp cl f r lp with None => true | Some _ => false end
  && passes (check_body n sp cl pt f (pinned r lp) (returns r (pinned r lp)) lp
                        (snd (enter_params ml ledger_init))).

(** Check what a function does with the resources that are not its caller's. It may only return
  one if its signature says that the result is new. *)

Definition own_result (sg: fsig) : rmode :=
  match sig_result sg, sig_out sg with ROwned, None => ROwned | _, _ => RNone end.

Definition check_own (n: nat) (sp cl: spec) (pt: outlook) (f: function) (sg: fsig) : answer :=
  check_body_in true n sp cl pt f None (returns (own_result sg) None) (map (fun _ => None) (fn_params f)) ledger_init.

(** No name is defined twice. *)

Fixpoint distinct (seen: PTree.t unit) (l: list ident) : bool :=
  match l with
  | nil => true
  | x :: l => match seen!x with Some _ => false | None => distinct (PTree.set x tt seen) l end
  end.

Lemma distinct_norepet: forall l seen, distinct seen l = true ->
  list_norepet l /\ forall x, In x l -> seen!x = None.
Proof.
  induction l as [ | x l]; simpl; intros seen D. split; [constructor | contradiction].
  destruct (seen!x) eqn:X; [discriminate | ]. apply IHl in D. destruct D as [N D]. split.
- constructor; auto. intros I. apply D in I. rewrite PTree.gss in I. discriminate.
- intros y [<- | I]; auto. apply D in I. rewrite PTree.gsspec in I. destruct (peq y x); [congruence | auto].
Qed.

Definition unique_names (p: program) : bool := distinct (PTree.empty _) (map fst (prog_defs p)).

Definition check_claims (n: nat) (sp cl: spec) (p: program) : bool :=
  unique_names p &&
  forallb (fun x => match (prog_defmap p)!(fst x) with
                    | Some (Gfun (Internal f)) => check_claim n sp cl (pointed cl p) f (snd x)
                    | _ => false
                    end) (PTree.elements cl).

Definition check (cl: spec) (sp: spec) (p: program) : bool :=
  check_claims max_iterations sp cl p
  && match (prog_defmap p)!(prog_main p) with
     | Some (Gfun (Internal f)) => check_function sp cl (pointed cl p) f
     | _ => false
     end.

Definition no_claims : spec := PTree.empty _.

(** ** Environments that agree on which variables are local *)

Definition agree (e e': env) : Prop := forall id, e!id = None <-> e'!id = None.

Lemma agree_set: forall e e' id x y, agree e e' -> agree (PTree.set id x e) (PTree.set id y e').
Proof.
  intros e e' id x y A i. rewrite !PTree.gsspec. destruct peq; [ | apply A].
  split; discriminate.
Qed.

Lemma agree_alloc: forall ge vars e e' m e1 m1,
  alloc_variables ge e m vars e1 m1 -> agree e' e -> agree (locals vars e') e1.
Proof.
  intros ge vars e e' m e1 m1 H. revert e'.
  induction H; simpl; intros; auto using agree_set.
Qed.

Lemma agree_callee: forall sp e e' a, agree e e' -> callee sp e a = callee sp e' a.
Proof.
  intros sp e e' a A. destruct a; auto. simpl. specialize (A i).
  destruct (e!i), (e'!i); auto; exfalso; intuition discriminate.
Qed.

Lemma agree_assign_place: forall ce E e e' a1 a2,
  agree e e' -> assign_place ce E e a1 a2 = assign_place ce E e' a1 a2.
Proof.
  intros ce E e e' a1 a2 A. unfold assign_place.
  assert (X: forall id T (x y: T),
    match e!id with Some _ => x | None => y end = match e'!id with Some _ => x | None => y end).
  { intros. specialize (A id). destruct (e!id), (e'!id); auto; exfalso; intuition discriminate. }
  destruct a1; auto; destruct (var_base _) as [[] | ]; auto.
Qed.

Lemma agree_deliver: forall sg E e e' al res,
  agree e e' -> deliver sg E e al res = deliver sg E e' al res.
Proof.
  intros sg E e e' al res A. unfold deliver, out_var.
  destruct (sig_out sg); auto. destruct (nth_error al n) as [[] | ]; auto.
  destruct (var_base e0) as [[i | i] | ]; auto. specialize (A i).
  destruct (e!i), (e'!i); auto; exfalso; intuition discriminate.
Qed.

(** ** Continuations *)

Lemma find_label_call_cont: forall lbl s k s' k',
  find_label lbl s k = Some (s', k') -> call_cont k' = call_cont k
with find_label_ls_call_cont: forall lbl sl k s' k',
  find_label_ls lbl sl k = Some (s', k') -> call_cont k' = call_cont k.
Proof.
- induction s; simpl; intros k s' k' H; try discriminate;
  repeat match type of H with
  | match find_label ?l ?s ?k with _ => _ end = _ =>
      let F := fresh "F" in destruct (find_label l s k) as [[? ?] | ] eqn:F; [inv H | ]
  end;
  try (match goal with IH: forall k s' k', find_label _ ?s k = _ -> _,
         F: find_label _ ?s _ = Some _ |- _ => apply IH in F; exact F end).
  + apply find_label_ls_call_cont in H. exact H.
  + destruct ident_eq; [inv H; auto | eauto].
- induction sl; simpl; intros k s' k' H; try discriminate.
  destruct (find_label lbl s (Kseq (seq_of_labeled_statement sl) k)) as [[? ?] | ] eqn:F.
  + inv H. apply find_label_call_cont in F. exact F.
  + eauto.
Qed.

Lemma call_cont_idem: forall k, call_cont (call_cont k) = call_cont k.
Proof. induction k; simpl; auto. Qed.

Lemma call_cont_id: forall k, is_call_cont k -> call_cont k = k.
Proof. destruct k; simpl; intros; auto; contradiction. Qed.

(** ** The invariant of the soundness proof *)

Section SOUNDNESS.

(** The run starts with a call whose continuation is [Base]. [Inner] says that it may be that of a function
  checked with [inner]. *)

Variable Base: cont.
Variable Inner: bool.

Variable n: nat.
Variables (sp cl: spec).
Variable p: program.
Hypothesis CLAIMS: check_claims n sp cl p = true.

(** The function being executed runs in a context [C], and owes [R] on return. *)

Definition pin_of (C: context) : option resource := option_map fst (pin C).

Definition hidden_of (f: function) : ident -> bool :=
  hidden_in sp (locals (fn_vars f) empty_env) (fn_body f).

Definition job_of (i: bool) (f: function) (e0: env) (C: context) (R: option handle -> ledger -> answer)
                  (F: marks) : job :=
  mk_job n sp cl (pointed cl p) e0 (all_places f) (hidden_of f) (i && Inner) F (pin_of C) R.

(** What the checker verified about a loop: from the invariant [I], the body is
  accepted, where [K] is what follows the loop. *)

Definition loop_next (J: job) (d: nat) (s2: statement) (K: check_cont)
                     (I: penv * ledger) : check_cont :=
  exec J (S d) true s2 (back (pinned_res J) d I) K fail_cont.

Definition loop_accepted (J: job) (d: nat) (s1 s2: statement) (K: check_cont)
                         (I: penv * ledger) : Prop :=
  let next := loop_next J d s2 K I in
  exec J (S d) false s1 next K next (fst I) (snd I) = Pass.

(** The checker's state [(Ea, A)] stands for the real ghost state [(E, L)]. *)

Definition stands_for (C: context) (Ea: penv) (A: ledger) (E: penv) (L: ledger) : Prop :=
  exists rh rr, rel C rh rr A L /\ erel rh A Ea E.

(** Passing [K'] is enough for [K], maybe from another state that stands for the same. *)

Definition leads (J: job) (K' K: check_cont) : Prop :=
  forall C Ea A E L, pin_of C = pinned_res J -> stands_for C Ea A E L -> K' Ea A = Pass ->
  exists Ea' A', stands_for C Ea' A' E L /\ K Ea' A' = Pass.

(** [follows J k K Kb Kc]: the checks [K], [Kb] and [Kc] cover what continuation [k]
  does after a normal end, a [break] and a [continue]. *)

Inductive follows (J: job) : cont -> check_cont -> check_cont -> check_cont -> Prop :=
  | follows_end: forall k,
      is_call_cont k ->
      follows J k (fun _ => on_return J None) fail_cont fail_cont
  | follows_seq: forall d q s k K Kb Kc,
      follows J k K Kb Kc ->
      follows J (Kseq s k) (exec J d q s K Kb Kc) Kb Kc
  | follows_loop1: forall d s1 s2 k K Kb Kc I,
      follows J k K Kb Kc -> loop_accepted J d s1 s2 K I ->
      follows J (Kloop1 s1 s2 k) (loop_next J d s2 K I) K (loop_next J d s2 K I)
  | follows_loop2: forall d s1 s2 k K Kb Kc I,
      follows J k K Kb Kc -> loop_accepted J d s1 s2 K I ->
      follows J (Kloop2 s1 s2 k) (back (pinned_res J) d I) K fail_cont
  | follows_switch: forall k K Kb Kc,
      follows J k K Kb Kc ->
      follows J (Kswitch k) K K Kc
  | follows_join: forall k K' K Kb Kc,
      follows J k K Kb Kc -> leads J K' K -> follows J k K' Kb Kc.

(** The callers of the function being executed. Each one waits for a result, with an
  abstract state [A2] that the callee's context protects. *)

Inductive stack (L: ledger) :
    context -> (option handle -> ledger -> answer) -> cont -> list frame -> Prop :=
  | stack_main: forall R,
      stack L no_context R Base nil
  | stack_call: forall i C R Fm fl optid f e0 e le k E Ea A2 rh rr K Kb Kc r la pn oc A3,
      agree e0 e ->
      stack L C R (call_cont k) fl ->
      follows (job_of i f e0 C R Fm) k K Kb Kc ->
      rel C rh rr A2 L -> erel rh A2 Ea E ->
      Forall (fun oh => match oh with Some h => known A2 h | None => True end) la ->
      pin_means rh rr A2 la r pn ->
      claim_result r la A2 = Ok (oc, A3) ->
      K (set_opt optid oc Ea) A3 = Pass ->
      stack L (callee_context C rh rr A2 pn) (returns r (option_map fst pn))
            (Kcall optid f e le k) (Followed E :: fl).

(** While a primitive runs, the ghost frames mirror the pending Clight calls,
  down to the call made by a function that is being followed. *)

Inductive nested (L: ledger) : cont -> list frame -> Prop :=
  | nested_first: forall i optid f e0 e le k r E Ea A K Kb Kc C R Fm fl,
      agree e0 e ->
      stack L C R (call_cont k) fl ->
      follows (job_of i f e0 C R Fm) k K Kb Kc ->
      stands_for C Ea A (set_opt optid r E) L ->
      K Ea A = Pass ->
      nested L (Kcall optid f e le k) (Primitive r :: Followed E :: fl)
  | nested_call: forall optid f e le k r r' fl,
      nested L (call_cont k) (Primitive r' :: fl) ->
      nested L (Kcall optid f e le k) (Primitive r :: Primitive r' :: fl).

Definition cont_of (s: state) : cont :=
  match s with State _ _ k _ _ _ => k | Callstate _ _ k _ => k | Returnstate _ k _ => k end.

Inductive good_in : mstate -> Prop :=
  | good_body: forall i f s k e0 e le m E al L Ea A d q K Kb Kc C R Fm fl,
      agree e0 e ->
      stack L C R (call_cont k) fl ->
      follows (job_of i f e0 C R Fm) k K Kb Kc ->
      stands_for C Ea A E L ->
      exec (job_of i f e0 C R Fm) d q s K Kb Kc Ea A = Pass ->
      good_in (State f s k e le m, mk_ghost (Followed E) fl al None, L)
  | good_loop: forall i f s1 s2 k e0 e le m E al L d K Kb Kc I C R Fm fl,
      agree e0 e ->
      stack L C R (call_cont k) fl ->
      follows (job_of i f e0 C R Fm) k K Kb Kc ->
      stands_for C (fst I) (snd I) E L ->
      loop_accepted (job_of i f e0 C R Fm) d s1 s2 K I ->
      good_in (State f (Sloop s1 s2) k e le m, mk_ghost (Followed E) fl al None, L)
  | good_call_more: forall i f vargs k m al L A C R fl lp rh rr,
      is_call_cont k ->
      stack L C R k fl ->
      rel C rh rr A L -> Forall2 (vrel rh A) lp (firstn (length lp) al) ->
      (length (fn_params f) <= length lp \/ length al <= length lp)%nat ->
      check_body_in (i && Inner) n sp cl (pointed cl p) f (pin_of C) R lp A = Pass ->
      good_in (Callstate (Internal f) vargs k m, mk_ghost (Followed penv_empty) fl al None, L)
  | good_return: forall v k m E al res L A C R fl rh rr oa,
      stack L C R k fl ->
      rel C rh rr A L -> vrel rh A oa res ->
      R oa A = Pass ->
      good_in (Returnstate v k m, mk_ghost (Followed E) fl al res, L)
  | good_primitive: forall s r fl al res L,
      nested L (call_cont (cont_of s)) (Primitive r :: fl) ->
      good_in (s, mk_ghost (Primitive r) fl al res, L).

(** What the current function does leaves its callers' states as they were. *)

Lemma stack_respects: forall L L' C R k fl,
  stack L C R k fl -> inv L' -> respects C L L' -> stack L' C R k fl.
Proof.
  intros * S I. induction S; intros RS; econstructor;
  eauto using respects_caller, caller_kept.
Qed.

(** ** Reading the checker's answers *)

Lemma guard_pass: forall b e a, guard b e a = Pass -> b = true /\ a = Pass.
Proof. destruct b; simpl; intros; auto; discriminate. Qed.

Lemma located_pass: forall s a, located s a = Pass -> a = Pass.
Proof. destruct a as [ | [w [s' | ] E L] | | ]; simpl; intros; auto; discriminate. Qed.

Lemma both_pass: forall a b, both a b = Pass -> a = Pass /\ b = Pass.
Proof. destruct a; simpl; intros; auto; discriminate. Qed.

Lemma check_after_pass: forall A (r: outcome (A * ledger)) s E L0 K,
  check_after r s E L0 K = Pass -> exists a L, r = Ok (a, L) /\ K a L = Pass.
Proof.
  intros A [[a L] | v] s E L0 K H; simpl in H; [eauto | discriminate].
Qed.

Lemma passes_pass: forall a, passes a = true -> a = Pass.
Proof. destruct a; simpl; intros; auto; discriminate. Qed.

Lemma back_pass: forall C d I Ea A E L,
  back (pin_of C) d I Ea A = Pass -> stands_for C Ea A E L ->
  stands_for C (fst I) (snd I) E L.
Proof.
  unfold back; intros * B (rh & rr & R & X).
  destruct (bad _); try discriminate. apply guard_pass in B. destruct B as [B _].
  destruct (instance_sound _ _ _ _ _ _ _ _ _ _ _ _ B R X) as (rh' & rr' & R' & X').
  exists rh', rr'; auto.
Qed.

Lemma iterate_pass: forall pn d body E L fuel I, iterate pn fuel d body E L I = Pass ->
  exists I', back pn d I' E L = Pass /\ body I' = Pass.
Proof.
  induction fuel0; intros I H. discriminate H.
  unfold iterate in H; fold iterate in H.
  destruct (both (back pn d I E L) (body I)) as [ | | d' ps | ] eqn:B; try discriminate.
- apply both_pass in B. eauto.
- destruct (Nat.eqb d d'); try discriminate. eauto.
Qed.

Lemma leads_refl: forall J K, leads J K K.
Proof. intros J K C Ea A E L _ S P. eauto. Qed.

Lemma leads_trans: forall J K1 K2 K3, leads J K1 K2 -> leads J K2 K3 -> leads J K1 K3.
Proof.
  intros * X Y C Ea A E L PN S P. destruct (X _ _ _ _ _ PN S P) as (E1 & A1 & S1 & P1). eauto.
Qed.

Lemma join_pass: forall J q f K, join (pinned_res J) q f K = Pass ->
  exists q' K', f q' K' = Pass /\ leads J K' K.
Proof.
  assert (AT: forall J f K tries I, join_at (pinned_res J) tries f K I = Pass ->
            exists q' K', f q' K' = Pass /\ leads J K' K).
  { induction tries; intros I H; simpl in H;
    destruct (f true (into (pinned_res J) I)) eqn:F; try discriminate; eauto using leads_refl;
    (exists true, (into (pinned_res J) I); split; auto; intros C Ea A E L PN (rh & rr & R & X) P;
     exists (fst I), (snd I); split; auto; unfold into in P; destruct (bad _); [ | discriminate];
     destruct (instance _ _ _ _ _ _ _ _) eqn:IN; [ | discriminate]; rewrite <- PN in IN;
     destruct (instance_sound _ _ _ _ _ _ _ _ _ _ _ _ IN R X) as (rh' & rr' & R' & X');
     exists rh', rr'; auto). }
  intros J q f K H. unfold join in H. destruct q; [eauto using leads_refl | ].
  destruct (f true Arrived) eqn:F; try discriminate; eauto.
  exists true, Arrived; split; auto. intros C Ea A E L _ _ P. discriminate.
Qed.

(** What comes next, for each kind of continuation. *)

Lemma follows_seq_inv: forall J s k K Kb Kc, follows J (Kseq s k) K Kb Kc ->
  exists d q K', follows J k K' Kb Kc /\ leads J K (exec J d q s K' Kb Kc).
Proof.
  intros * F. remember (Kseq s k) as k0. revert s k Heqk0. induction F; intros s0 k0 EQ; inv EQ.
- contradiction.
- exists d, q, K. split; auto using leads_refl.
- destruct (IHF _ _ eq_refl) as (d & q & K1 & X & Y). exists d, q, K1. split; eauto using leads_trans.
Qed.

Lemma follows_loop1_inv: forall J s1 s2 k K Kb Kc, follows J (Kloop1 s1 s2 k) K Kb Kc ->
  exists d Kb' Kc' I, follows J k Kb Kb' Kc' /\ loop_accepted J d s1 s2 Kb I
    /\ leads J K (loop_next J d s2 Kb I) /\ Kc = loop_next J d s2 Kb I.
Proof.
  intros * F. remember (Kloop1 s1 s2 k) as k0. revert s1 s2 k Heqk0.
  induction F; intros s3 s4 k0 EQ; inv EQ.
- contradiction.
- exists d, Kb, Kc, I. auto using leads_refl.
- destruct (IHF _ _ _ eq_refl) as (d & Kb' & Kc' & I & X1 & X2 & X3 & X4).
  exists d, Kb', Kc', I. eauto 6 using leads_trans.
Qed.

Lemma follows_loop2_inv: forall J s1 s2 k K Kb Kc, follows J (Kloop2 s1 s2 k) K Kb Kc ->
  exists d Kb' Kc' I, follows J k Kb Kb' Kc' /\ loop_accepted J d s1 s2 Kb I
    /\ leads J K (back (pinned_res J) d I) /\ Kc = fail_cont.
Proof.
  intros * F. remember (Kloop2 s1 s2 k) as k0. revert s1 s2 k Heqk0.
  induction F; intros s3 s4 k0 EQ; inv EQ.
- contradiction.
- exists d, Kb, Kc, I. auto using leads_refl.
- destruct (IHF _ _ _ eq_refl) as (d & Kb' & Kc' & I & X1 & X2 & X3 & X4).
  exists d, Kb', Kc', I. eauto 6 using leads_trans.
Qed.

Lemma follows_switch_inv: forall J k K Kb Kc, follows J (Kswitch k) K Kb Kc ->
  exists Kb', follows J k Kb Kb' Kc /\ leads J K Kb.
Proof.
  intros * F. remember (Kswitch k) as k0. revert k Heqk0. induction F; intros k0 EQ; inv EQ.
- contradiction.
- exists Kb. auto using leads_refl.
- destruct (IHF _ eq_refl) as (Kb' & X & Y). exists Kb'. eauto using leads_trans.
Qed.

(** The cases are checked like the statement that [switch] continues with. *)

Lemma exec_cases_is: forall J d q sl K Kb Kc,
  exec_cases J d q sl K Kb Kc = exec J d q (seq_of_labeled_statement sl) K Kb Kc.
Proof. induction sl; intros; [reflexivity | ]. simpl. rewrite IHsl. reflexivity. Qed.

Lemma exec_seq_pass: forall J d q s sl K Kb Kc E L,
  exec J d false s (exec_cases J d q sl K Kb Kc) Kb Kc E L = Pass ->
  exec J d q (Ssequence s (seq_of_labeled_statement sl)) K Kb Kc E L = Pass.
Proof. intros * X. rewrite exec_cases_is in X. exact X. Qed.

Lemma exec_entries_first: forall J d q o s sl dflt K Kb Kc E L,
  exec_entries J d q (LScons o s sl) dflt K Kb Kc E L = Pass ->
  exec J d q (Ssequence s (seq_of_labeled_statement sl)) K Kb Kc E L = Pass
  /\ exec_entries J d q sl (match o with None => true | Some _ => dflt end) K Kb Kc E L = Pass.
Proof.
  intros J d q. assert (SK: forall sl K Kb Kc E L,
    exec J d q (seq_of_labeled_statement sl) K Kb Kc E L = Pass ->
    exec J d false Sskip (exec_cases J d q sl K Kb Kc) Kb Kc E L = Pass).
  { intros * X. rewrite exec_cases_is. exact X. }
  intros o s sl. revert o s. induction sl as [ | o1 s1 sl IH]; intros o s dflt K Kb Kc E L X.
- assert (Y: both (exec J d false s (exec_cases J d q LSnil K Kb Kc) Kb Kc E L)
                  (exec_entries J d q LSnil (match o with None => true | Some _ => dflt end) K Kb Kc E L) = Pass)
    by (destruct s; exact X).
  apply both_pass in Y. destruct Y. split; [apply exec_seq_pass | ]; auto.
- assert (Y: (s = Sskip /\ exec_entries J d q (LScons o1 s1 sl) (match o with None => true | Some _ => dflt end) K Kb Kc E L = Pass)
             \/ both (exec J d false s (exec_cases J d q (LScons o1 s1 sl) K Kb Kc) Kb Kc E L)
                  (exec_entries J d q (LScons o1 s1 sl) (match o with None => true | Some _ => dflt end) K Kb Kc E L) = Pass)
    by (destruct s; auto).
  destruct Y as [[-> Y] | Y].
  + split; [ | exact Y]. apply exec_seq_pass, SK. exact (proj1 (IH _ _ _ _ _ _ _ _ Y)).
  + apply both_pass in Y. destruct Y. split; [apply exec_seq_pass | ]; auto.
Qed.

Lemma exec_entries_pass: forall J d q sl K Kb Kc E L, exec_entries J d q sl false K Kb Kc E L = Pass ->
  forall z, exec J d q (seq_of_labeled_statement (select_switch z sl)) K Kb Kc E L = Pass.
Proof.
  intros * X z. unfold select_switch.
  assert (A: forall sl dflt sl', exec_entries J d q sl dflt K Kb Kc E L = Pass -> select_switch_case z sl = Some sl' ->
            exec J d q (seq_of_labeled_statement sl') K Kb Kc E L = Pass).
  { induction sl0 as [ | o s sl0 IH]; simpl select_switch_case; intros dflt sl' Y F; [discriminate | ].
    apply exec_entries_first in Y. destruct Y as [Y1 Y2].
    destruct o; [destruct (zeq _ _); [inv F; exact Y1 | ] | ]; eauto. }
  destruct (select_switch_case z sl) eqn:F; [eauto | ].
  clear A F. induction sl as [ | o s sl IH]; [exact X | ].
  apply exec_entries_first in X. destruct X as [Y1 Y2]. destruct o; simpl; auto.
Qed.

Lemma follows_end_inv: forall J k K Kb Kc, follows J k K Kb Kc -> is_call_cont k ->
  leads J K (fun _ => on_return J None) /\ Kb = fail_cont /\ Kc = fail_cont.
Proof.
  intros * F I. induction F; try contradiction; auto using leads_refl.
  destruct (IHF I) as (X & Y & Z). eauto using leads_trans.
Qed.

Ltac split_checks :=
  repeat match goal with
  | H: _ && _ = true |- _ => apply andb_true_iff in H; destruct H
  | H: guard _ _ _ = Pass |- _ => apply guard_pass in H; destruct H
  | H: located _ _ = Pass |- _ => apply located_pass in H
  | H: both _ _ = Pass |- _ => apply both_pass in H; destruct H
  | H: check_after _ _ _ _ _ = Pass |- _ =>
      apply check_after_pass in H; destruct H as (?x & ?A' & ?ABS & H)
  end.

(** ** Simulation of statements *)

Lemma sim_use_places: forall C rh rr A L Ea E l,
  rel C rh rr A L -> erel rh A Ea E ->
  simulates C rh rr A L any (use_places Ea l) (use_places E l).
Proof.
  intros. apply sim_use_all; auto. apply erel_lookups; auto.
Qed.

(** If the abstract uses succeed, so do the real ones. *)

Lemma uses_ok: forall C Ea A E L l x A',
  stands_for C Ea A E L -> use_places Ea l A = Ok (x, A') ->
  exists L' rh rr, use_places E l L = Ok (tt, L') /\ rel C rh rr A' L' /\ erel rh A' Ea E
    /\ respects C L L'.
Proof.
  intros * (rh & rr & R & X) U.
  destruct (sim_use_places _ _ _ _ _ _ _ l R X _ _ U)
    as (rh' & rr' & [] & L' & P & Q & LT & RS & _).
  exists L', rh', rr'; eauto using erel_later.
Qed.

(** The same followed by [fetch]. *)

Lemma fetch_ok: forall C Ea A E L l a x A',
  stands_for C Ea A E L -> single_fetch Ea a = true -> bind (use_places Ea l) (fun _ => fetch Ea a) A = Ok (x, A') ->
  exists y L' rh rr, bind (use_places E l) (fun _ => fetch E a) L = Ok (y, L') /\ rel C rh rr A' L' /\ erel rh A' Ea E
    /\ vrel rh A' x y /\ respects C L L'.
Proof.
  intros * (rh & rr & R & X) S U.
  assert (SIM: simulates C rh rr A L vrel (bind (use_places Ea l) (fun _ => fetch Ea a)) (bind (use_places E l) (fun _ => fetch E a))).
  { eapply sim_bind. eapply sim_use_places; eauto. intros. apply sim_fetch; eauto using erel_later. }
  destruct (SIM _ _ U) as (rh' & rr' & y & L' & P & Q & LT & RS & V).
  exists y, L', rh', rr'. eauto 8 using erel_later.
Qed.

Lemma fetch_all_ok: forall C Ea A E L l al x A',
  stands_for C Ea A E L -> forallb (single_fetch Ea) al = true -> bind (use_places Ea l) (fun _ => fetch_all Ea al) A = Ok (x, A') ->
  exists y L' rh rr, bind (use_places E l) (fun _ => fetch_all E al) L = Ok (y, L') /\ rel C rh rr A' L' /\ erel rh A' Ea E
    /\ Forall2 (vrel rh A') x y /\ respects C L L'.
Proof.
  intros * (rh & rr & R & X) S U.
  assert (SIM: simulates C rh rr A L vrel_list (bind (use_places Ea l) (fun _ => fetch_all Ea al)) (bind (use_places E l) (fun _ => fetch_all E al))).
  { eapply sim_bind. eapply sim_use_places; eauto. intros. apply sim_fetch_all; eauto using erel_later. }
  destruct (SIM _ _ U) as (rh' & rr' & y & L' & P & Q & LT & RS & V).
  exists y, L', rh', rr'. eauto 8 using erel_later.
Qed.

Lemma fetch_all_length: forall E al L hl L', fetch_all E al L = Ok (hl, L') -> length hl = length al.
Proof.
  induction al; simpl; unfold bind, ret; intros L hl L' H; [inv H; auto | ].
  destruct (fetch E a L) as [[h L1] | ]; [ | discriminate]. destruct (fetch_all E al L1) as [[hl1 L2] | ] eqn:F; [ | discriminate].
  inv H. simpl. f_equal. eauto.
Qed.

Lemma call_ok: forall ps C Ea A E L sg a al x A',
  stands_for C Ea A E L -> forallb (single_fetch Ea) al = true ->
  strict_effect ps Ea sg a al A = Ok (x, A') ->
  exists y L' rh rr, whole_effect ps E sg a al L = Ok (y, L')
    /\ rel C rh rr A' L' /\ erel rh A' (snd x) (snd y) /\ vrel rh A' (fst x) (fst y) /\ respects C L L'.
Proof.
  intros * (rh & rr & R & X) S CE.
  assert (SIM: simulates C rh rr A L (fun rh A x y => vrel rh A (fst x) (fst y) /\ erel rh A (snd x) (snd y))
                 (strict_effect ps Ea sg a al) (whole_effect ps E sg a al)).
  { unfold whole_effect. eapply sim_bind. eapply sim_use_places; eauto.
    intros rh1 rr1 A1 L1 _ _ R1 LT1 _. eapply sim_bind. eapply sim_fetch_all; eauto using erel_later.
    intros rh2 rr2 A2 L2 hla hl R2 LT2 V2. intros z A9 H. unfold bind at 1 in H. revert z A9 H.
    assert (X2: erel rh2 A2 Ea E) by eauto using erel_later.
    match goal with |- forall z A9, ?m A2 = _ -> _ => fold (simulates C rh2 rr2 A2 L2
      (fun rh A x y => vrel rh A (fst x) (fst y) /\ erel rh A (snd x) (snd y)) m
      (bind (pass (sig_params sg) hl) (fun hl' => bind (produce (sig_result sg) hl') (fun res =>
         bind (keep_given ps sg E al hl) (fun E1 => ret (res, E1)))))) end.
    eapply sim_bind. eapply sim_pass; eauto.
    intros rh3 rr3 A3 L3 x3 y3 R3 LT3 V3. eapply sim_bind. eapply sim_produce; eauto.
    intros rh4 rr4 A4 L4 x4 y4 R4 LT4 V4. eapply sim_bind.
    { eapply sim_keep with (rh0 := rh2) (rr0 := rr2) (L0 := L2); eauto using later_trans.
      - apply vrel_handles; auto. rewrite forallb_forall in *. auto using single_fetched.
      - eapply vrel_list_later; [exact V2 | eauto using later_trans]. }
    intros rh5 rr5 A5 L5 x5 y5 R5 LT5 V5. apply sim_ret; auto. simpl. split; auto. eapply vrel_later; eauto. }
  destruct (SIM _ _ CE) as (rh' & rr' & y & L' & P & Q & LT & RS & V1 & V2).
  exists y, L', rh', rr'; eauto 8.
Qed.

Lemma store_ok_fields: forall ce E e a1 a2 h id,
  store_ok ce E e a1 a2 = true -> stored_handle E a1 a2 = Some h -> var_base a1 = Some (PVar id) ->
  overwrites ce a1 = true \/ lookup E (PVar id) = None \/ lookup E (PVar id) = Some h.
Proof.
  unfold store_ok; intros * S H B. rewrite H in S. apply andb_true_iff in S. destruct S as [_ S].
  rewrite B in S. apply orb_true_iff in S. destruct S as [S | S]; auto. right.
  destruct (lookup E (PVar id)) as [h' | ]; auto. right.
  unfold same_handle in S. apply proj_sumbool_true in S. congruence.
Qed.

Lemma ghost_step_followed: forall E fl al res s,
  ghost_step (globalenv p) sp (mk_ghost (Followed E) fl al res) s
  = followed_step (globalenv p) sp (mk_ghost (Followed E) fl al res) E s.
Proof. reflexivity. Qed.

Lemma ghost_step_primitive: forall r fl al res s,
  ghost_step (globalenv p) sp (mk_ghost (Primitive r) fl al res) s
  = ret (primitive_step (mk_ghost (Primitive r) fl al res) s).
Proof. reflexivity. Qed.

Lemma ghost_call: forall g E f optid a al k e le m sg L y L',
  callee sp e a = Some sg ->
  whole_effect (all_places f) E sg a al L = Ok (y, L') ->
  followed_step (globalenv p) sp g E (State f (Scall optid a al) k e le m) L =
  Ok (enter (stay g (fst (deliver sg (snd y) e al (fst y)))) (Primitive (snd (deliver sg (snd y) e al (fst y)))) nil, L').
Proof.
  intros * CE P. simpl. rewrite CE. unfold whole_effect, bind, ret in *.
  destruct (use_places _ _ L) as [[? ?] | ]; try discriminate.
  destruct (fetch_all _ _ _) as [[? ?] | ]; try discriminate.
  destruct (pass _ _ _) as [[? ?] | ]; try discriminate.
  destruct (produce _ _ _) as [[? ?] | ]; try discriminate.
  destruct (keep_given _ _ _ _ _ _) as [[E1 ?] | ]; inv P. simpl.
  destruct (deliver sg E1 e al o); auto.
Qed.

Lemma ghost_follow: forall g E f optid a al k e le m L hl L',
  callee sp e a = None ->
  bind (use_places E (uses false a ++ flat_map (uses false) al)) (fun _ => fetch_all E al) L = Ok (hl, L') ->
  followed_step (globalenv p) sp g E (State f (Scall optid a al) k e le m) L =
  Ok (enter g (Followed penv_empty) hl, L').
Proof.
  intros * CE U. simpl. unfold bind in *. destruct (use_places _ _ L) as [[? ?] | ]; [ | discriminate]. rewrite U, CE. auto.
Qed.

(** ** Calling a function that has a claim *)

Lemma claim_found: forall e a vf fd sg,
  callee cl e a = Some sg -> is_function a = true ->
  names (globalenv p) e a vf -> Genv.find_funct (globalenv p) vf = Some fd ->
  exists f, fd = Internal f /\ check_claim n sp cl (pointed cl p) f sg = true.
Proof.
  intros * CE IF NM FF. destruct a; try discriminate. simpl in IF, CE.
  destruct t; try discriminate. destruct (e!i) eqn:EI; try discriminate.
  destruct (NM _ _ _ _ eq_refl EI) as (loc & FS & ->).
  assert (D: (prog_defmap p)!i = Some (Gfun fd)).
  { apply Genv.find_def_symbol. exists loc; split; auto.
    apply Genv.find_funct_ptr_iff. simpl in FF. rewrite dec_eq_true in FF. exact FF. }
  unfold check_claims in CLAIMS. apply andb_true_iff in CLAIMS. destruct CLAIMS as [_ CL].
  rewrite forallb_forall in CL.
  specialize (CL (i, sg) (PTree.elements_correct _ _ CE)). simpl in CL.
  rewrite D in CL. destruct fd as [f | ]; try discriminate. eauto.
Qed.

(** The same for a call through a pointer. *)

Lemma gathered: forall ty id fd defs l, gather cl ty defs = Reaches l ->
  In (id, Gfun fd) defs -> type_of_fundef fd = ty ->
  exists f sg, fd = Internal f /\ cl!id = Some sg /\ In sg l.
Proof.
  intros * G I T. revert l G I. induction defs as [ | [i [fi | v]] defs]; simpl; intros l G I;
    [contradiction | | destruct I as [I | I]; [discriminate | eauto]].
  destruct (type_eq (type_of_fundef fi) ty) as [TY | TY].
- destruct (gather cl ty defs) as [l' | ];
    [ | destruct fi; [destruct (cl!i) | ]; discriminate].
  destruct fi as [f | ]; [ | discriminate]. destruct (cl!i) as [sg | ] eqn:CI; [ | discriminate].
  inv G. destruct I as [I | I].
  + inv I. exists f, sg. split; auto. split; auto. destruct (in_dec _ _ _); simpl; auto.
  + destruct (IHdefs _ eq_refl I) as (f1 & sg1 & A & B & C). exists f1, sg1.
    split; auto. split; auto. destruct (in_dec _ _ _); simpl; auto.
- destruct I as [I | I]; [inv I; contradiction | eauto].
Qed.

Lemma reached: forall a ty l vf fd tys tres cc,
  through a = Some ty -> pointed cl p ty = Reaches l ->
  classify_fun (typeof a) = fun_case_f tys tres cc -> type_of_fundef fd = Tfunction tys tres cc ->
  Genv.find_funct (globalenv p) vf = Some fd ->
  exists id f sg, fd = Internal f /\ (prog_defmap p)!id = Some (Gfun (Internal f))
    /\ cl!id = Some sg /\ In sg l.
Proof.
  intros * TH PT CF TF FF.
  assert (TY: ty = Tfunction tys tres cc).
  { unfold through in TH. destruct a; simpl in *;
    match goal with X: classify_fun ?t = _ |- _ => destruct t; try discriminate end; simpl in CF;
    try match goal with X: match ?t with _ => _ end = fun_case_f _ _ _ |- _ =>
          destruct t; try discriminate end;
    congruence. }
  destruct (Genv.find_funct_inversion p _ FF) as (id & I).
  unfold pointed, reaches, may_reach in PT. destruct (gather cl ty (prog_defs p)) as [l' | ] eqn:G; [ | discriminate].
  destruct (gathered _ _ _ _ _ G I) as (f & sg & -> & C & IN); [congruence | ].
  destruct l' as [ | x l']; [contradiction | ]. inv PT.
  exists id, f, sg. split; auto. split; auto.
  apply andb_true_iff in CLAIMS. destruct CLAIMS as [U _].
  apply distinct_norepet in U. apply (prog_defmap_norepet (program_of_program p)); [apply U | exact I].
Qed.

Lemma reached_claim: forall a ty l vf fd tys tres cc,
  through a = Some ty -> pointed cl p ty = Reaches l ->
  classify_fun (typeof a) = fun_case_f tys tres cc -> type_of_fundef fd = Tfunction tys tres cc ->
  Genv.find_funct (globalenv p) vf = Some fd ->
  exists f sg, fd = Internal f /\ In sg l /\ check_claim n sp cl (pointed cl p) f sg = true.
Proof.
  intros * TH PT CF TF FF.
  destruct (reached _ _ _ _ _ _ _ _ TH PT CF TF FF) as (id & f & sg & -> & D & C & I).
  exists f, sg. split; auto. split; auto.
  unfold check_claims in CLAIMS. apply andb_true_iff in CLAIMS. destruct CLAIMS as [_ CL].
  rewrite forallb_forall in CL. specialize (CL (id, sg) (PTree.elements_correct _ _ C)). simpl in CL.
  rewrite D in CL. exact CL.
Qed.

Lemma pointed_some: forall ty l, pointed cl p ty = Reaches l -> exists sg, In sg l.
Proof.
  unfold pointed, reaches, may_reach; intros * P. destruct (gather _ _ _) as [[ | x l'] | ]; inv P; eexists; left; reflexivity.
Qed.

Lemma good_call: forall i f vargs k m al L A C R fl lp rh rr,
  is_call_cont k -> stack L C R k fl ->
  rel C rh rr A L -> Forall2 (vrel rh A) lp al ->
  check_body_in (i && Inner) n sp cl (pointed cl p) f (pin_of C) R lp A = Pass ->
  good_in (Callstate (Internal f) vargs k m, mk_ghost (Followed penv_empty) fl al None, L).
Proof.
  intros * A1 A2 A3 V A4. assert (N: length lp = length al) by (eapply Forall2_length; eauto).
  assert (V': Forall2 (vrel rh A) lp (firstn (length lp) al)) by (rewrite N, firstn_all; exact V).
  eapply good_call_more; [exact A1 | exact A2 | exact A3 | exact V' | right; lia | exact A4].
Qed.

Lemma each_pass: forall A (f: A -> answer) l, each f l = Pass -> forall x, In x l -> f x = Pass.
Proof.
  induction l; simpl; intros H x I; [contradiction | ]. apply both_pass in H. destruct H as [H1 H2].
  destruct I as [<- | I]; auto.
Qed.

Lemma known_handles: forall rh A la l, Forall2 (vrel rh A) la l ->
  Forall (fun oh => match oh with Some h => known A h | None => True end) la.
Proof. induction 1; constructor; auto. destruct x; auto. apply H. Qed.

(** ** In a good state, the next step is not a violation *)

Lemma good_no_violation: forall s g L v,
  good_in (s, g, L) -> ghost_step (globalenv p) sp g s L <> Bad v.
Proof.
  intros s g L v G. inv G;
    [ rewrite ghost_step_followed | rewrite ghost_step_followed; discriminate
    | rewrite ghost_step_followed; discriminate
    | rewrite ghost_step_followed; destruct k; discriminate
    | rewrite ghost_step_primitive; discriminate ].
  match goal with X: agree _ _ |- _ => rename X into AG end.
  match goal with X: stands_for _ _ _ _ _ |- _ => rename X into SF end.
  match goal with X: exec _ _ _ _ _ _ _ _ _ = Pass |- _ => rename X into CK end.
  destruct s0; simpl in CK; apply guard_pass in CK; destruct CK as [_ CK]; try discriminate.
- split_checks. destruct (uses_ok _ _ _ _ _ _ _ _ SF ABS) as (L' & rh & rr & U & _).
  simpl. unfold bind, ret. rewrite U. discriminate.
- split_checks. match goal with S: single_fetch _ _ = true |- _ => destruct (fetch_ok _ _ _ _ _ _ _ _ _ SF S ABS) as (y & L' & rh & rr & U & _) end.
  simpl. unfold bind, ret in *. destruct (use_places _ _ L) as [[? ?] | ]; [ | discriminate]. rewrite U. discriminate.
- destruct (callee sp e0 e1) as [sg | ] eqn:CE.
  + rewrite (agree_callee _ _ _ _ AG) in CE. split_checks.
    match goal with S: forallb (single_fetch _) _ = true |- _ =>
      destruct (call_ok _ _ _ _ _ _ _ _ _ _ _ SF S ABS) as (y & L' & rh & rr & U & _) end.
    rewrite (ghost_call _ _ _ _ _ _ _ _ _ _ _ _ _ _ CE U). discriminate.
  + rewrite (agree_callee _ _ _ _ AG) in CE.
    assert (EFF: forallb (single_fetch Ea) l = true /\ exists sg z, claim_effect Ea sg e1 l A = Ok z).
    { destruct (callee cl e0 e1) as [sg | ]; [split_checks; split; eauto | ].
      destruct (through e1); [ | discriminate].
      destruct (pointed cl p t) as [sgs | ] eqn:PT; [ | discriminate].
      destruct (pointed_some _ _ PT) as (sg & I). split_checks.
      match goal with X: join (pin_of C) _ _ _ = Pass |- _ =>
        change (pin_of C) with (pinned_res (job_of i f e0 C R Fm)) in X;
        apply join_pass in X; destruct X as (q' & K' & X & _) end.
      match goal with X: each _ _ = Pass |- _ => pose proof (each_pass _ _ _ X _ I) as Y end.
      simpl in Y. split_checks. split; eauto. }
    destruct EFF as (SG & sg & [y A2] & ABS). unfold claim_effect, bind in ABS.
    destruct (use_places _ _ A) as [[u A1] | ] eqn:UA; try discriminate.
    destruct (fetch_all _ _ A1) as [[hl A3] | ] eqn:FA; try discriminate.
    destruct (fetch_all_ok _ _ _ _ _ (uses false e1 ++ flat_map (uses false) l) _ hl A3 SF SG) as (hl' & L' & rh & rr & U & _);
      [unfold bind; rewrite UA; exact FA | ].
    rewrite (ghost_follow _ _ _ _ _ _ _ _ _ _ _ _ _ CE U). discriminate.
- split_checks. destruct (uses_ok _ _ _ _ _ _ _ _ SF ABS) as (L' & rh & rr & U & _).
  simpl. unfold bind, ret. rewrite U. discriminate.
- destruct o; simpl; [ | discriminate].
  split_checks. match goal with S: single_fetch _ _ = true |- _ => destruct (fetch_ok _ _ _ _ _ _ _ _ _ SF S ABS) as (y & L' & rh & rr & U & _) end.
  unfold bind, ret in *. destruct (use_places _ _ L) as [[? ?] | ]; [ | discriminate]. rewrite U. discriminate.
- split_checks. destruct (uses_ok _ _ _ _ _ _ _ _ SF ABS) as (L' & rh & rr & U & _).
  simpl. unfold bind, ret. rewrite U. discriminate.
Qed.

(** ** Good states are preserved *)

Lemma bind_params_erel: forall rh A params lp l, Forall2 (vrel rh A) lp l ->
  forall Ea E, erel rh A Ea E ->
  erel rh A (bind_params params lp Ea) (bind_params params l E).
Proof.
  induction params as [ | [id ty] params]; simpl; intros lp l F Ea E X; auto.
  inv F; auto. apply IHparams; auto. apply erel_set_temp; auto.
Qed.

Lemma bind_params_more: forall rh A params lp l, Forall2 (vrel rh A) lp (firstn (length lp) l) ->
  (length params <= length lp \/ length l <= length lp)%nat ->
  forall Ea E, erel rh A Ea E ->
  erel rh A (bind_params params lp Ea) (bind_params params l E).
Proof.
  induction params as [ | [id ty] params]; simpl; intros lp l F N Ea E X; auto.
  destruct lp as [ | h lp]; simpl in *.
- destruct l; simpl in *; [auto | exfalso; lia].
- destruct l; inv F. cbn [length] in N. apply IHparams; auto; [lia | ]. apply erel_set_temp; auto.
Qed.

Lemma erel_empty: forall rh A, erel rh A penv_empty penv_empty.
Proof. intros rh A [i | i]; simpl; rewrite PTree.gempty; reflexivity. Qed.

Lemma call_cont_is: forall k, is_call_cont (call_cont k).
Proof. induction k; simpl; auto. Qed.

(** The call itself: the callee starts in a good state. *)

Lemma Forall2_firstn: forall (A B: Type) (P: A -> B -> Prop) la lb i, Forall2 P la lb -> Forall2 P (firstn i la) (firstn i lb).
Proof. intros * F. revert i. induction F; intros [ | i]; simpl; constructor; auto. Qed.

Lemma enough_listed: forall sg a E al, enough_args sg a E al = true -> (length (sig_params sg) <= length al)%nat.
Proof.
  unfold enough_args; intros * H. apply orb_true_iff in H. destruct H as [H | H]; [apply Nat.eqb_eq in H; lia | ].
  rewrite !andb_true_iff in H. destruct H as [[_ H] _]. apply Nat.leb_le in H. exact H.
Qed.

Lemma good_claim_call: forall i C R Fm fl optid f0 e0 e le k E Ea A L K Kb Kc a al sg f res A' vargs m,
  agree e0 e -> stack L C R (call_cont k) fl -> follows (job_of i f0 e0 C R Fm) k K Kb Kc ->
  stands_for C Ea A E L ->
  (length (sig_params sg) <= length al)%nat -> forallb (single_fetch Ea) al = true ->
  check_claim n sp cl (pointed cl p) f sg = true ->
  claim_effect Ea sg a al A = Ok (res, A') -> K (set_opt optid res Ea) A' = Pass ->
  forall x L', bind (use_places E (uses false a ++ flat_map (uses false) al)) (fun _ => fetch_all E al) L = Ok (x, L') ->
  good_in (Callstate (Internal f) vargs (Kcall optid f0 e le k) m,
        mk_ghost (Followed penv_empty) (Followed E :: fl) x None, L').
Proof.
  intros * AG ST F SF LEN SG CC EFF NEXT x L' U'.
  unfold claim_effect, bind in EFF.
  destruct (use_places Ea _ A) as [[u A0] | ] eqn:UA; try discriminate.
  destruct (fetch_all Ea al A0) as [[hl A1] | ] eqn:FA; try discriminate.
  destruct (claim_call sg _ A1) as [[u' A2] | ] eqn:CA; try discriminate.
  destruct (fetch_all_ok _ _ _ _ _ (uses false a ++ flat_map (uses false) al) _ hl A1 SF SG) as (hl' & L1 & rh & rr & U & R1 & X & V0 & RS);
    [unfold bind; rewrite UA; exact FA | ].
  rewrite U in U'. inv U'. pose proof (fetch_all_length _ _ _ _ _ FA) as LH.
  pose proof (Forall2_firstn _ _ _ _ _ (length (sig_params sg)) V0) as V.
  assert (LEN': length (sig_params sg) = length (listed sg hl))
    by (unfold listed; rewrite firstn_length; lia).
  destruct (claim_call_inv _ _ _ _ _ _ _ _ _ _ R1 V LEN' CA) as (Ap & Rp & LTp & SO & R2 & LT & HS & ND & AP).
  unfold check_claim in CC. split_checks.
  set (lp := fst (enter_params (sig_params sg) ledger_init)) in *.
  destruct (enter_callee _ _ _ _ _ _ _ _ _ (sig_result sg) Rp R2 LT HS ND SO AP)
    as (rhk & rrk & RK & VK). fold lp in RK, VK.
  set (pn := pin_for (sig_result sg) lp (listed sg x) L') in *.
  assert (PN: option_map fst pn = pinned (sig_result sg) lp) by apply pin_for_pinned.
  assert (NP: length lp = length (sig_params sg)).
  { rewrite (Forall2_length VK). unfold listed. rewrite firstn_length, <- (Forall2_length V0). lia. }
  eapply good_call_more with (i := false) (lp := lp) (C := callee_context C rh rr A2 pn)
    (R := returns (sig_result sg) (option_map fst pn)); eauto.
- exact I.
- eapply stack_call with (Ea := Ea) (la := listed sg hl);
    try exact EFF; try exact NEXT; eauto using erel_later, later_trans.
  + eapply stack_respects; eauto. apply R1.
  + eapply known_handles. eapply vrel_list_later; [exact V | eapply later_trans; eauto].
  + eapply pin_for_means with (1 := Rp); eauto.
- rewrite NP. exact VK.
- left. match goal with X: Nat.eqb _ _ = true |- _ => apply Nat.eqb_eq in X; lia end.
- unfold pin_of. simpl pin. rewrite PN. apply passes_pass; auto.
Qed.

Lemma good_outline: forall s g L s' g' L',
  good_in (s, g, L) -> (forall v m, s <> Returnstate v Base m) -> outline (globalenv p) s s' ->
  ghost_step (globalenv p) sp g s L = Ok (g', L') -> good_in (s', g', L').
Proof.
  intros s g L s' g' L' G NB ST GS.
  inv G; [ rewrite ghost_step_followed in GS | rewrite ghost_step_followed in GS
         | rewrite ghost_step_followed in GS | rewrite ghost_step_followed in GS
         | rewrite ghost_step_primitive in GS ].
- (* in a function's body *)
  match goal with X: agree _ _ |- _ => rename X into AG end.
  match goal with X: stands_for _ _ _ _ _ |- _ => rename X into SF end.
  match goal with X: follows _ _ _ _ _ |- _ => rename X into F end.
  match goal with X: exec _ _ _ _ _ _ _ _ _ = Pass |- _ => rename X into CK end.
  match goal with X: stack _ _ _ _ _ |- _ => rename X into SK end.
  inv ST; try (match goal with X: _ \/ _ |- _ => destruct X; subst end);
  simpl in CK; apply guard_pass in CK; destruct CK as [_ CK]; try discriminate CK.
  + (* assign *)
    split_checks. destruct (uses_ok _ _ _ _ _ _ _ _ SF ABS) as (L1 & rh & rr & U & R1 & X & RS).
    simpl in GS. unfold bind, ret in GS. rewrite U in GS. inv GS.
    eapply good_body with (d := d); eauto. eapply stack_respects; eauto; apply R1.
    exists rh, rr; split; auto.
    rewrite <- (agree_assign_place _ _ _ _ _ _ AG). apply erel_assign_place; auto.
    intros; eapply store_ok_fields; eauto.
  + (* set *)
    split_checks. match goal with S: single_fetch _ _ = true |- _ => destruct (fetch_ok _ _ _ _ _ _ _ _ _ SF S ABS) as (y & L1 & rh & rr & U & R1 & X & V & RS) end.
    simpl in GS. unfold bind, ret in GS, U. destruct (use_places _ _ L) as [[? ?] | ]; [ | discriminate]. rewrite U in GS. inv GS.
    eapply good_body with (d := d); eauto. eapply stack_respects; eauto; apply R1.
    exists rh, rr; split; auto.
    apply erel_set_temp; auto.
  + (* call *)
    destruct (callee sp e0 a) as [sg | ] eqn:CE.
    * (* to a primitive *)
      rewrite (agree_callee _ _ _ _ AG) in CE. split_checks.
      match goal with S: forallb (single_fetch _) _ = true |- _ =>
        destruct (call_ok _ _ _ _ _ _ _ _ _ _ _ SF S ABS)
          as (y & L1 & rh & rr & U & R1 & X & V & RS) end.
      rewrite (ghost_call _ _ _ _ _ _ _ _ _ _ _ _ _ _ CE U) in GS. inv GS.
      unfold enter; simpl. apply good_primitive. simpl.
      destruct (erel_deliver _ _ sg _ _ e0 al0 _ _ X V) as [V1 V2].
      rewrite <- (agree_deliver _ _ _ _ _ _ AG).
      eapply nested_first; eauto. eapply stack_respects; eauto; apply R1.
      exists rh, rr; split; auto. apply erel_set_opt; eauto.
    * (* to a function with a claim *)
      rewrite (agree_callee _ _ _ _ AG) in CE.
      assert (CALL: exists f1 sg res A', fd = Internal f1
        /\ check_claim n sp cl (pointed cl p) f1 sg = true
        /\ (length (sig_params sg) <= length al0)%nat /\ forallb (single_fetch Ea) al0 = true
        /\ claim_effect Ea sg a al0 A = Ok (res, A')
        /\ exists K', follows (job_of i f e0 C R Fm) k K' Kb Kc /\ K' (set_opt optid res Ea) A' = Pass).
      { destruct (callee cl e0 a) as [sg | ] eqn:CC.
        - rewrite (agree_callee _ _ _ _ AG) in CC. split_checks.
          match goal with X: is_function _ = true, Y: names _ _ _ _,
                          Z: Genv.find_funct _ _ = _ |- _ =>
            destruct (claim_found _ _ _ _ _ CC X Y Z) as (fc & -> & CF) end.
          match goal with X: enough_args _ _ _ _ = true |- _ => apply enough_listed in X; rename X into LEN end.
          eauto 12.
        - destruct (through a) as [ty | ] eqn:TH; [ | discriminate CK].
          destruct (pointed cl p ty) as [sgs | ] eqn:PT; [ | discriminate CK]. split_checks.
          match goal with X: classify_fun _ = _, Y: type_of_fundef _ = _, Z: Genv.find_funct _ _ = _ |- _ =>
            destruct (reached_claim _ _ _ _ _ _ _ _ TH PT X Y Z) as (fc & sg & -> & I & CF) end.
          match goal with X: join _ _ _ _ = Pass |- _ =>
            change (pin_of C) with (pinned_res (job_of i f e0 C R Fm)) in X;
            apply join_pass in X; destruct X as (q' & K' & X & LD); pose proof (each_pass _ _ _ X _ I) as Y end.
          match goal with X: forallb (fun sg => Nat.eqb _ _) _ = true |- _ =>
            rewrite forallb_forall in X; specialize (X _ I); apply Nat.eqb_eq in X; apply Nat.eq_le_incl in X; rename X into LEN end.
          simpl in Y. split_checks. do 4 eexists. repeat (split; [eauto | ]).
          exists K'; split; auto. eapply follows_join; eauto. }
      destruct CALL as (fc & sg & res & A' & -> & CF & LEN & SG & ABS & K' & F' & NEXT).
      pose proof ABS as ABS'. unfold claim_effect, bind in ABS'.
      destruct (use_places _ _ A) as [[u A1] | ] eqn:UA; try discriminate.
      destruct (fetch_all _ _ A1) as [[hl A3] | ] eqn:FA; try discriminate.
      destruct (fetch_all_ok _ _ _ _ _ (uses false a ++ flat_map (uses false) al0) _ hl A3 SF SG) as (hl' & L1 & rh & rr & U & _);
        [unfold bind; rewrite UA; exact FA | ].
      rewrite (ghost_follow _ _ _ _ _ _ _ _ _ _ _ _ _ CE U) in GS. inv GS.
      unfold enter; simpl. eapply good_claim_call; eauto.
  + (* sequence *)
    inv GS. eapply good_body; eauto. constructor; eauto.
  + (* skip; next statement *)
    inv GS. apply follows_seq_inv in F. destruct F as (d1 & q1 & K' & F & LD).
    destruct (LD _ _ _ _ _ eq_refl SF CK) as (Ea' & A' & SF' & CK'). eapply good_body; eauto.
  + (* continue in a sequence *)
    inv GS. apply follows_seq_inv in F. destruct F as (d1 & q1 & K' & F & _).
    eapply good_body with (d := d); eauto.
  + (* break in a sequence *)
    inv GS. apply follows_seq_inv in F. destruct F as (d1 & q1 & K' & F & _).
    eapply good_body with (d := d); eauto.
  + (* if *)
    split_checks. destruct (uses_ok _ _ _ _ _ _ _ _ SF ABS) as (L1 & rh & rr & U & R1 & X & RS).
    simpl in GS. unfold bind, ret in GS. rewrite U in GS. inv GS.
    match goal with X: join _ _ _ _ = Pass |- _ => rename X into JP end.
    change (pin_of C) with (pinned_res (job_of i f e0 C R Fm)) in JP.
    apply join_pass in JP. destruct JP as (q' & K' & JP & LD). split_checks.
    assert (SK': stack L' C R (call_cont k) fl) by (eapply stack_respects; eauto; apply R1).
    destruct b; (eapply good_body with (d := d) (K := K'); eauto;
                 [eapply follows_join; eauto | exists rh, rr; auto]).
  + (* loop: enter the body from the invariant *)
    inv GS. change (pin_of C) with (pinned_res (job_of i f e0 C R Fm)) in CK.
    apply join_pass in CK. destruct CK as (q' & K' & CK & LD).
    apply iterate_pass in CK. destruct CK as (I & B & CK).
    eapply good_body with (d := S d) (Ea := fst I) (A := snd I); eauto.
    eapply follows_loop1; [eapply follows_join; eauto | exact CK]. eapply back_pass; eauto.
  + (* end of the body *)
    inv GS. apply follows_loop1_inv in F. destruct F as (d1 & Kb' & Kc' & I & F & LA & LD & ->).
    destruct (LD _ _ _ _ _ eq_refl SF CK) as (Ea' & A' & SF' & CK').
    eapply good_body with (d := S d1); eauto. econstructor; eauto.
  + (* continue *)
    inv GS. apply follows_loop1_inv in F. destruct F as (d1 & Kb' & Kc' & I & F & LA & LD & ->).
    eapply good_body with (d := S d1); eauto. econstructor; eauto.
  + (* break out of the body *)
    inv GS. apply follows_loop1_inv in F. destruct F as (d1 & Kb' & Kc' & I & F & _).
    eapply good_body with (d := d); eauto.
  + (* back to the loop head *)
    inv GS. apply follows_loop2_inv in F. destruct F as (d1 & Kb' & Kc' & I & F & LA & LD & ->).
    destruct (LD _ _ _ _ _ eq_refl SF CK) as (Ea' & A' & SF' & CK').
    eapply good_loop; eauto. eapply back_pass; eauto.
  + (* break out of the increment *)
    inv GS. apply follows_loop2_inv in F. destruct F as (d1 & Kb' & Kc' & I & F & _).
    eapply good_body with (d := d); eauto.
  + (* return without a value *)
    split_checks. inv GS. destruct SF as (rh & rr & R1 & X).
    eapply good_return with (oa := None); eauto. reflexivity.
  + (* return with a value *)
    split_checks. match goal with S: single_fetch _ _ = true |- _ => destruct (fetch_ok _ _ _ _ _ _ _ _ _ SF S ABS) as (y & L1 & rh & rr & U & R1 & X & V & RS) end.
    simpl in GS. unfold bind, ret in GS, U. destruct (use_places _ _ L) as [[? ?] | ]; [ | discriminate]. rewrite U in GS. inv GS.
    eapply good_return; eauto. eapply stack_respects; eauto; apply R1.
  + (* end of the function *)
    inv GS. match goal with X: is_call_cont _ |- _ => rename X into IC end.
    destruct (follows_end_inv _ _ _ _ _ F IC) as (LD & _).
    destruct (LD _ _ _ _ _ eq_refl SF CK) as (Ea' & A' & SF' & CK').
    rewrite (call_cont_id _ IC) in SK. destruct SF' as (rh & rr & R1 & X).
    eapply good_return with (oa := None); eauto. reflexivity.
  + (* switch *)
    split_checks. destruct (uses_ok _ _ _ _ _ _ _ _ SF ABS) as (L1 & rh & rr & U & R1 & X & RS).
    simpl in GS. unfold bind, ret in GS. rewrite U in GS. inv GS.
    match goal with X: join _ _ _ _ = Pass |- _ => rename X into JP end.
    change (pin_of C) with (pinned_res (job_of i f e0 C R Fm)) in JP.
    apply join_pass in JP. destruct JP as (q' & K' & JP & LD).
    eapply good_body with (d := d) (K := K') (Kb := K');
      [ .. | eapply exec_entries_pass; exact JP]; eauto.
    * eapply stack_respects; eauto; apply R1.
    * eapply follows_switch, follows_join; eauto.
    * exists rh, rr; auto.
  + (* end of the switch *)
    inv GS. apply follows_switch_inv in F. destruct F as (Kb' & F & LD).
    destruct (LD _ _ _ _ _ eq_refl SF CK) as (Ea' & A' & SF' & CK').
    eapply good_body with (d := d); eauto.
  + (* break out of the switch *)
    inv GS. apply follows_switch_inv in F. destruct F as (Kb' & F & LD).
    eapply good_body with (d := d); eauto.
  + (* continue in a switch *)
    inv GS. apply follows_switch_inv in F. destruct F as (Kb' & F & LD).
    eapply good_body with (d := d); eauto.
- (* at a loop head, in the invariant *)
  inv ST; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end).
  inv GS. eapply good_body with (Ea := fst I) (A := snd I); eauto.
  econstructor; eauto.
- (* entering a function *)
  inv ST. inv GS.
  match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => inv X end.
  match goal with X: is_call_cont _ |- _ => rename X into IC end.
  eapply good_body with (e0 := locals (fn_vars f) empty_env) (C := C) (R := R); eauto.
  + eapply agree_alloc; eauto. intro; tauto.
  + rewrite call_cont_id; auto.
  + apply follows_end; auto.
  + exists rh, rr; split; auto. apply bind_params_more; auto using erel_empty.
- (* returning from a function *)
  inv ST. inv GS. match goal with X: stack _ _ _ _ _ |- _ => inv X end.
  { exfalso. match goal with X: Base = _ |- _ => eapply NB; rewrite X; reflexivity | X: _ = Base |- _ => eapply NB; rewrite <- X; reflexivity end. }
  match goal with X: returns _ _ _ _ = Pass |- _ => apply guard_pass in X; destruct X as [OW _] end.
  match goal with
  | X1: rel C0 _ _ A2 _, X2: Forall _ la, X3: rel (callee_context _ _ _ _ _) _ _ _ _,
    X4: pin_means _ _ _ _ _ _, X5: vrel _ _ _ _, X6: claim_result _ _ _ = _ |- _ =>
      destruct (return_to_caller _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ X1 X2 X3 X4 X5 OW X6)
        as (rh' & rr' & Y1 & Y2 & Y3)
  end.
  unfold leave; simpl. eapply good_body with (d := O) (s := Sskip); eauto.
  exists rh', rr'; split; auto. apply erel_set_opt; auto. eapply erel_later; eauto.
- (* inside a primitive *)
  match goal with X: nested _ _ _ |- _ => rename X into N end.
  inv ST; try (match goal with X: _ \/ _ |- _ => destruct X; subst end);
  simpl in GS; inv GS; simpl in N;
  try (apply good_primitive; simpl; exact N).
  + (* call *)
    unfold enter; simpl. apply good_primitive. simpl. apply nested_call; auto.
  + (* return without a value *)
    apply good_primitive; simpl. rewrite call_cont_idem. exact N.
  + (* return with a value *)
    apply good_primitive; simpl. rewrite call_cont_idem. exact N.
  + (* goto *)
    apply good_primitive; simpl.
    match goal with X: find_label _ _ _ = _ |- _ => apply find_label_call_cont in X;
      rewrite X, call_cont_idem end. exact N.
  + (* return to the caller *)
    inv N; unfold leave; simpl.
    * eapply good_body with (d := O) (s := Sskip); eauto.
    * apply good_primitive; simpl. auto.
Unshelve. all: exact true.
Qed.

Lemma good_step_in: forall ms t ms',
  good_in ms -> (forall v m, fst (fst ms) <> Returnstate v Base m) -> mstep sp (globalenv p) ms t ms' -> good_in ms'.
Proof. intros ms t ms' G NB S. inv S. eapply good_outline; eauto using loose_outline. Qed.

End SOUNDNESS.

Definition good := good_in Kstop false.

Lemma good_step: forall n sp cl p, check_claims n sp cl p = true -> forall ms t ms',
  good n sp cl p ms -> mstep sp (globalenv p) ms t ms' -> good n sp cl p ms'.
Proof.
  intros n sp cl p CC ms t ms' G S. eapply good_step_in; eauto.
  intros v m E. inv S. simpl in E. subst.
  match goal with X: loose_step _ _ _ _ |- _ => inv_loose X end.
Qed.

Lemma good_star: forall n sp cl p, check_claims n sp cl p = true -> forall ms t ms',
  star (mstep sp) (globalenv p) ms t ms' -> good n sp cl p ms -> good n sp cl p ms'.
Proof. induction 2; intros; auto. eauto using good_step. Qed.

(** ** Soundness *)

Lemma rel_init: rel no_context (fun _ => None) (fun r => r) ledger_init ledger_init.
Proof.
  constructor; auto using inv_init, bounded_init;
  try (intros; exfalso; eapply tracks_init; eauto; fail).
  split; simpl; contradiction.
  simpl; discriminate.
Qed.

(** Theorem A for [check], whatever the claims: no execution of an accepted program,
  observed by a monitor that knows the trusted signatures [sp] only, reaches a
  violation. *)

Theorem check_sound: forall cl, sound (check cl).
Proof.
  intros cl sp p CK v (t & s & g & L & (s0 & I & S) & V).
  unfold check in CK. apply andb_true_iff in CK. destruct CK as [CL CM]. inv I.
  assert (D: (prog_defmap p)!(prog_main p) = Some (Gfun f)).
  { apply Genv.find_def_symbol. exists b; split; auto.
    apply Genv.find_funct_ptr_iff; auto. }
  rewrite D in CM. destruct f as [f | ]; try discriminate.
  unfold check_function in CM. apply passes_pass in CM.
  eapply good_star with (n := max_iterations) (cl := cl) in S; eauto.
- eapply good_no_violation; eauto.
- eapply good_call with (i := false) (C := no_context) (R := fun _ _ => Pass) (lp := nil); eauto.
  exact I. constructor. apply rel_init.
Qed.

(** The same for a call of a function that is checked with [inner]: whatever its arguments and
  the memory are, no run of this call reaches a violation. The monitor starts at the call, and knows nothing about
  the arguments. So this is about the resources that the function gets from others. *)

Inductive own_run (sp: spec) (ge: genv) (k: cont) (ms: mstate) : mstate -> Prop :=
  | own_start: own_run sp ge k ms ms
  | own_more: forall ms1 t ms2, own_run sp ge k ms ms1 ->
      (forall v m, fst (fst ms1) <> Returnstate v k m) -> mstep sp ge ms1 t ms2 -> own_run sp ge k ms ms2.

Definition minds_its_own (sp: spec) (p: program) (f: function) : Prop :=
  forall k vargs m s g L v, is_call_cont k ->
    own_run sp (globalenv p) k
      (Callstate (Internal f) vargs k m, mk_ghost (Followed penv_empty) nil (map (fun _ => None) (fn_params f)) None, ledger_init)
      (s, g, L) -> ghost_step (globalenv p) sp g s L <> Bad v.

Theorem check_own_sound: forall n sp cl p f sg, check_claims n sp cl p = true ->
  passes (check_own n sp cl (pointed cl p) f sg) = true -> minds_its_own sp p f.
Proof.
  intros n sp cl p f sg CC CK k vargs m s g L v KC R. apply passes_pass in CK.
  assert (G: good_in k true n sp cl p (s, g, L)); [ | eapply good_no_violation; eauto].
  remember (s, g, L) as ms. clear Heqms. induction R.
- eapply good_call with (i := true) (C := no_context); eauto.
  + constructor.
  + apply rel_init.
  + clear. induction (fn_params f); simpl; constructor; auto. reflexivity.
- eapply good_step_in; eauto.
Qed.
