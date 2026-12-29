(** * Observing the ownership discipline on Clight programs

  Clight's state says nothing about ownership: after a move, both copies of a
  pointer are the same value and both work. This file pairs each Clight state
  with a _ghost state_ that records which handle each variable stands for, and
  derives ownership events from the statements being executed.

  The ghost state only observes. [monitor_erasure] and [monitor_lifting] show
  that it neither adds nor removes Clight executions.

  What each function does with ownership comes from a specification, because
  the annotations in C headers do not survive preprocessing. *)

From compcert Require Import Coqlib Maps AST Values Events Globalenvs Smallstep.
From compcert Require Import Ctypes Cop Clight.
From Verown Require Import Loose Numbers.
From Verown Require Import Ownership.

(** ** Ownership signatures *)

Inductive pmode : Type :=
  | PIgnore                (**r not a tracked resource *)
  | PBorrow                (**r used by the callee, still the caller's *)
  | POverlap               (**r the same, and it may be part of what another argument makes the callee release *)
  | PPrune                 (**r the same as [PBorrow], and the callee may release parts of it *)
  | PMove                  (**r ownership goes to the callee *)
  | PDrop.                 (**r released by the callee *)

Inductive rmode : Type :=
  | RNone
  | ROwned                 (**r a new resource, owned by the caller *)
  | RMoveOf (n: nat)       (**r the resource of argument [n], now owned by the result *)
  | RBorrowOf (n: nat).    (**r a borrow of the resource of argument [n] *)

(** CompCert turns a function that returns a structure into one that writes it
  through an extra first argument: [o = wrap(p)] becomes [wrap(&o, p)]. With
  [sig_out = Some n], the result goes to the local variable whose address is
  argument [n]; with [None], it is the function's return value.

  With [sig_echo], the returned pointer may point into an argument itself, even if that is the
  address of a variable, as those of [memcpy] and [strchr] do. The monitor does not look at this, but
  [Escape] needs to know.

  With [sig_into = Some n], what the function drops goes into the resource of argument [n], as in
  [cJSON_AddItemToArray(array, item)]. It is not a resource of its own any more, but may still be used while the other one is
  there: see [rehome]. *)

Record fsig : Type := mk_fsig_full {
  sig_params : list pmode;
  sig_result : rmode;
  sig_out : option nat;
  sig_echo : bool;
  sig_into : option nat
}.

Definition mk_fsig_out (params: list pmode) (res: rmode) (out: option nat) : fsig :=
  mk_fsig_full params res out false None.

Definition mk_fsig (params: list pmode) (res: rmode) : fsig :=
  mk_fsig_out params res None.

Definition fsig_eq (x y: fsig) : {x = y} + {x <> y}.
Proof.
  repeat decide equality.
Defined.

(** Functions with a signature are _primitives_: the signature is trusted and
  their bodies are not examined. All other functions are followed step by step. *)

Definition spec := PTree.t fsig.

(** ** The ledger: monitor state, history, and a supply of fresh names *)

Record ledger : Type := mk_ledger {
  own : ostate;
  history : list event;
  next : positive
}.

Definition ledger_init : ledger := mk_ledger ostate_init nil 1%positive.

(** Ghost operations read and update the ledger, or stop at a violation. *)

Definition M (A: Type) : Type := ledger -> outcome (A * ledger).

Definition ret {A} (a: A) : M A := fun L => Ok (a, L).

Definition bind {A B} (m: M A) (f: A -> M B) : M B := fun L =>
  match m L with Ok (a, L') => f a L' | Bad v => Bad v end.

Declare Scope ghost_scope.
Notation "'let*' x := m 'in' f" := (bind m (fun x => f))
  (at level 200, x name, m at level 100, f at level 200) : ghost_scope.
Local Open Scope ghost_scope.

Definition emit (ev: event) (nx: positive) (L: ledger) : outcome ledger :=
  match ostep (own L) ev with
  | Ok st => Ok (mk_ledger st (history L ++ ev :: nil) nx)
  | Bad v => Bad v
  end.

Definition with_unit (o: outcome ledger) : outcome (unit * ledger) :=
  match o with Ok L => Ok (tt, L) | Bad v => Bad v end.

(** A handle the ledger does not know is not tracked, and produces no event. *)

Definition use (oh: option handle) : M unit := fun L =>
  match oh with
  | None => Ok (tt, L)
  | Some h =>
      match (handles (own L))!h with
      | None => Ok (tt, L)
      | Some s => with_unit (emit (EUse h (status_resource s)) (next L) L)
      end
  end.

Definition drop (oh: option handle) : M unit := fun L =>
  match oh with
  | None => Ok (tt, L)
  | Some h =>
      match (handles (own L))!h with
      | None => Ok (tt, L)
      | Some s => with_unit (emit (EDrop h (status_resource s)) (next L) L)
      end
  end.

Definition prune (oh: option handle) : M unit := fun L =>
  match oh with
  | None => Ok (tt, L)
  | Some h =>
      match (handles (own L))!h with
      | None => Ok (tt, L)
      | Some s => with_unit (emit (EPrune h (status_resource s)) (next L) L)
      end
  end.

Definition derive (mk: handle -> handle -> resource -> event)
                  (oh: option handle) : M (option handle) := fun L =>
  match oh with
  | None => Ok (None, L)
  | Some h =>
      match (handles (own L))!h with
      | None => Ok (None, L)
      | Some s =>
          match emit (mk h (next L) (status_resource s)) (Pos.succ (next L)) L with
          | Ok L' => Ok (Some (next L), L')
          | Bad v => Bad v
          end
      end
  end.

Definition move : option handle -> M (option handle) := derive EMove.
Definition borrow : option handle -> M (option handle) := derive EBorrow.

Definition acquire : M (option handle) := fun L =>
  match emit (EAcquire (next L) (next L)) (Pos.succ (next L)) L with
  | Ok L' => Ok (Some (next L), L')
  | Bad v => Bad v
  end.

Fixpoint use_all (l: list (option handle)) : M unit :=
  match l with
  | nil => ret tt
  | oh :: l' => let* _ := use oh in use_all l'
  end.

(** ** Which variables an expression goes through *)

Inductive place : Type :=
  | PTemp (id: ident)
  | PVar (id: ident).

(** Whether an l-value of type [ty], used as an r-value, reads memory. Arrays,
  functions and structures evaluate to an address instead. *)

Definition loads (ty: type) : bool :=
  match access_mode ty with By_value _ => true | _ => false end.

(** The variable an l-value is part of, if it is reached without a pointer. *)

Fixpoint var_base (a: expr) : option place :=
  match a with
  | Evar id _ => Some (PVar id)
  | Efield a _ _ => var_base a
  | _ => None
  end.

(** A field that holds a number: a small one, or a 64-bit integer that is not in a union. [b] is the structure. The second
  kind could hold a pointer, but [Escape] proves that it is never a tracked one. *)

Fixpoint in_structs (b: expr) : bool :=
  match b with
  | Evar _ ty => is_struct ty
  | Efield b _ ty => is_struct ty && in_structs b
  | _ => false
  end.

Definition counts (b: expr) (ty: type) : bool := is_small ty || is_long ty && in_structs b.

(** [roots lv a]: the variables whose pointer the value of [a] may be derived
  from. With [lv = true], [a] is taken as an l-value, that is, its address.
  A variable and its address are not distinguished: [&o] stands for the
  resource that [o] holds. But [o.len] does not. A pointer loaded through another one has no root, but an [read_from]. *)

Fixpoint roots (lv: bool) (a: expr) : list place :=
  match a with
  | Evar id _ => PVar id :: nil
  | Etempvar id _ => PTemp id :: nil
  | Ederef a ty => if lv || negb (loads ty) then roots false a else nil
  | Efield a _ ty =>
      match var_base a with
      | Some p => if negb lv && counts a ty then nil else p :: nil
      | None => if lv || negb (loads ty) then roots true a else nil
      end
  | Eaddrof a _ => roots true a
  | Ecast a _ => roots false a
  | Ebinop op a b _ => concat (sources op (typeof a) (typeof b) (roots false a) (roots false b))
  | _ => nil
  end.

(** The variables whose pointer is followed to access the l-value [a]. *)

Fixpoint accessed (a: expr) : list place :=
  match a with
  | Ederef a _ => roots false a
  | Efield a _ _ => accessed a
  | _ => nil
  end.

Definition is_pointer (ty: type) : bool :=
  match ty with Tpointer _ _ => true | _ => false end.

(** Testing a pointer compares it with [NULL], which requires it to be valid. *)

Definition tested (a: expr) : list place :=
  if is_pointer (typeof a) then roots false a else nil.

Definition is_comparison (op: binary_operation) : bool :=
  match op with Oeq | One | Olt | Ogt | Ole | Oge => true | _ => false end.

Definition is_bool (ty: type) : bool :=
  match ty with Tint IBool _ _ => true | _ => false end.

(** [uses lv a]: the variables whose resource is used when [a] is evaluated. *)

Fixpoint uses (lv: bool) (a: expr) : list place :=
  match a with
  | Ederef a ty =>
      (if lv || negb (loads ty) then nil else roots false a) ++ uses false a
  | Efield a _ ty =>
      (if lv || negb (loads ty) then nil else accessed a) ++ uses true a
  | Eaddrof a _ => uses true a
  | Eunop op a _ =>
      (match op with Onotbool => tested a | _ => nil end) ++ uses false a
  | Ebinop op a b _ =>
      (if is_comparison op then tested a ++ tested b else nil)
      ++ uses false a ++ uses false b
  | Ecast a ty => (if is_bool ty then tested a else nil) ++ uses false a
  | _ => nil
  end.

(** ** Ghost state *)

(** The handle each variable of the current function stands for. *)

Record penv : Type := mk_penv { ptemps : PTree.t handle; pvars : PTree.t handle }.

Definition penv_empty : penv := mk_penv (PTree.empty _) (PTree.empty _).

Definition lookup (E: penv) (p: place) : option handle :=
  match p with PTemp id => (ptemps E)!id | PVar id => (pvars E)!id end.

Definition update {A} (id: ident) (oa: option A) (t: PTree.t A) : PTree.t A :=
  match oa with Some a => PTree.set id a t | None => PTree.remove id t end.

Definition set_temp (id: ident) (oh: option handle) (E: penv) : penv :=
  mk_penv (update id oh (ptemps E)) (pvars E).

Definition set_var (id: ident) (oh: option handle) (E: penv) : penv :=
  mk_penv (ptemps E) (update id oh (pvars E)).

Definition set_opt (optid: option ident) (oh: option handle) (E: penv) : penv :=
  match optid with Some id => set_temp id oh E | None => E end.

(** A function being executed is either followed, or inside a primitive whose
  result is already known from its signature. *)

Inductive frame : Type :=
  | Followed (E: penv)
  | Primitive (res: option handle).

Record ghost : Type := mk_ghost {
  current : frame;
  callers : list frame;
  args : list (option handle);     (**r arguments of the call in progress *)
  result : option handle           (**r result of the function returning *)
}.

Definition ghost_init : ghost := mk_ghost (Followed penv_empty) nil nil None.

Definition stay (g: ghost) (E: penv) : ghost :=
  mk_ghost (Followed E) (callers g) (args g) (result g).

Definition enter (g: ghost) (callee: frame) (al: list (option handle)) : ghost :=
  mk_ghost callee (current g :: callers g) al None.

Definition leave (g: ghost) (optid: option ident) : ghost :=
  let res := match current g with Followed _ => result g | Primitive r => r end in
  match callers g with
  | nil => g
  | Followed E :: fl => mk_ghost (Followed (set_opt optid res E)) fl nil None
  | Primitive r :: fl => mk_ghost (Primitive r) fl nil None
  end.

(** The handle of an expression: that of its first tracked root. *)

Fixpoint first_handle (E: penv) (l: list place) : option handle :=
  match l with
  | nil => None
  | p :: l' => match lookup E p with Some h => Some h | None => first_handle E l' end
  end.

Definition handle_of (E: penv) (a: expr) : option handle :=
  first_handle E (roots false a).

(** ** Pointers found in memory

  [t = s->next] reads a pointer from the memory of the resource that [s] stands for. It may lead to memory that
  goes away with that resource. So [t] stands for a borrow of it.

  [read_from lv a]: if the value of [a] is a pointer that was read through another one, the
  expression for that other one. For [s->next->next], this is [s]. *)

Fixpoint read_from (lv: bool) (a: expr) : option expr :=
  match a with
  | Ederef p ty =>
      if lv || negb (loads ty) then read_from false p
      else if is_pointer ty then Some (match read_from false p with Some q => q | None => p end) else None
  | Efield b _ ty =>
      match var_base b with
      | Some _ => None
      | None =>
          if lv || negb (loads ty) then read_from true b
          else if is_pointer ty then Some (match read_from true b with Some q => q | None => Eaddrof b (Tpointer Tvoid noattr) end)
          else None
      end
  | Eaddrof b _ => read_from true b
  | Ecast b _ => read_from false b
  | Ebinop op b c _ => match sources op (typeof b) (typeof c) (read_from false b) (read_from false c) with o :: nil => o | _ => None end
  | _ => None
  end.

(** Such a value has no other handle. *)

Lemma read_from_roots: forall a lv b, read_from lv a = Some b -> roots lv a = nil.
Proof.
  induction a; intros lv x O; cbn [read_from roots] in *; try discriminate.
- destruct (lv || negb (loads t)); eauto.
- eauto.
- unfold sources in *.
  destruct b; try discriminate; try (destruct (classify_add _ _)); try (destruct (classify_sub _ _)); try discriminate;
  simpl; rewrite app_nil_r; eauto.
- eauto.
- destruct (var_base a); [discriminate | ]. destruct (lv || negb (loads t)); eauto.
Qed.

(** The handle that a variable gets when the value of [a] is stored in it. *)

Definition fetch (E: penv) (a: expr) : M (option handle) :=
  match read_from false a with
  | Some b => borrow (handle_of E b)
  | None => ret (handle_of E a)
  end.

Fixpoint fetch_all (E: penv) (al: list expr) : M (list (option handle)) :=
  match al with
  | nil => ret nil
  | a :: al => let* h := fetch E a in let* hl := fetch_all E al in ret (h :: hl)
  end.

Definition use_places (E: penv) (l: list place) : M unit :=
  use_all (map (lookup E) l).

(** ** Copies of structures

  [a1 = a2] can copy a structure from a variable, or from an address, as in [p = v.items[0]]. In the
  second case the memory there is used, and the copy does not stand for the resource that
  this memory belongs to: such memory holds no tracked pointers, as [Escape] proves. *)

Definition copied (ty: type) : bool :=
  match access_mode ty with By_copy => true | _ => false end.

Definition by_address (a1 a2: expr) : bool :=
  copied (typeof a1) && match var_base a2 with Some _ => false | None => true end.

Definition copied_from (a1 a2: expr) : list place :=
  if by_address a1 a2 then roots false a2 else nil.

Definition stored_handle (E: penv) (a1 a2: expr) : option handle :=
  if by_address a1 a2 then None else handle_of E a2.

(** ** Calls to primitives *)

(** The arguments that may overlap with what the call releases. They are used when it begins. *)

Fixpoint overlapping (ml: list pmode) (hl: list (option handle)) : list (option handle) :=
  match ml, hl with
  | POverlap :: ml', h :: hl' => h :: overlapping ml' hl'
  | _ :: ml', _ :: hl' => overlapping ml' hl'
  | _, _ => nil
  end.

(** Apply the parameter modes. The result gives, for each argument, the handle
  that now stands for it: the new owner if it was moved. *)

Fixpoint pass_each (ml: list pmode) (hl: list (option handle)) : M (list (option handle)) :=
  match ml, hl with
  | m :: ml', h :: hl' =>
      let* h' :=
        match m with
        | PIgnore | POverlap => ret None
        | PBorrow | PPrune => let* _ := use h in ret h
        | PMove => move h
        | PDrop => let* _ := drop h in ret None
        end in
      let* rest := pass_each ml' hl' in
      ret (h' :: rest)
  | _, _ => ret nil
  end.

(** The arguments that may lose a part. This happens last: another argument may be such a part, as in
  [cJSON_DetachItemViaPointer(object, item)]. What was borrowed from them before is not good any more. *)

Fixpoint pruned (ml: list pmode) (hl: list (option handle)) : list (option handle) :=
  match ml, hl with
  | PPrune :: ml', h :: hl' => h :: pruned ml' hl'
  | _ :: ml', _ :: hl' => pruned ml' hl'
  | _, _ => nil
  end.

Fixpoint prune_all (l: list (option handle)) : M unit :=
  match l with
  | nil => ret tt
  | oh :: l' => let* _ := prune oh in prune_all l'
  end.

Definition pass (ml: list pmode) (hl: list (option handle)) : M (list (option handle)) :=
  let* _ := use_all (overlapping ml hl) in
  let* hl' := pass_each ml hl in
  let* _ := prune_all (pruned ml hl) in ret hl'.

Definition produce (r: rmode) (hl: list (option handle)) : M (option handle) :=
  match r with
  | RNone => ret None
  | ROwned => acquire
  | RMoveOf n => ret (nth n hl None)
  | RBorrowOf n => borrow (nth n hl None)
  end.

(** The primitive a call refers to, when it names a global function directly. *)

Definition callee (sp: spec) (e: env) (a: expr) : option fsig :=
  match a with
  | Evar id _ => match e!id with None => sp!id | Some _ => None end
  | _ => None
  end.

(** Where the result of a primitive goes: the caller's variables, updated if the
  result is written to one of them, and the handle of the returned value. As in [fill(&d.body)], it can be written to a
  structure in the variable. [Checker] asks then that there are no pointers in the rest of the variable. *)

Definition out_var (e: env) (al: list expr) (n: nat) : option ident :=
  match nth_error al n with
  | Some (Eaddrof q _) =>
      match var_base q with
      | Some (PVar id) => match e!id with Some _ => Some id | None => None end
      | _ => None
      end
  | _ => None
  end.

Definition deliver (sg: fsig) (E: penv) (e: env) (al: list expr)
                   (res: option handle) : penv * option handle :=
  match sig_out sg with
  | None => (E, res)
  | Some n =>
      (match out_var e al n with Some id => set_var id res E | None => E end, None)
  end.

(** *** Putting something into another object

  After [cJSON_AddItemToArray(array, item)], [array] releases what was the resource of [item]. So this resource ends here, as if
  it was dropped, and each variable that stood for it gets a borrow of [array]. This includes other names, such as the
  temporary variable [t] in [t = cJSON_CreateObject(); item = t; cJSON_AddItemToArray(array, t)]. *)

Definition all_places (f: function) : list place :=
  map (fun x => PTemp (fst x)) (fn_params f ++ fn_temps f) ++ map (fun x => PVar (fst x)) (fn_vars f).

Definition set_place (p: place) (oh: option handle) (E: penv) : penv :=
  match p with PTemp id => set_temp id oh E | PVar id => set_var id oh E end.

(** The argument that keeps what the others give, if there is one. This is not for functions that also fill a variable. *)

Definition keeper (sg: fsig) : option nat :=
  match sig_out sg with None => sig_into sg | Some _ => None end.

Fixpoint dropped_args (ml: list pmode) (hl: list (option handle)) : list handle :=
  match ml, hl with
  | PDrop :: ml', Some h :: hl' => h :: dropped_args ml' hl'
  | _ :: ml', _ :: hl' => dropped_args ml' hl'
  | _, _ => nil
  end.

Definition stands_in (l: list handle) (E: penv) (p: place) : bool :=
  match lookup E p with Some h => existsb (fun h' => peq h h') l | None => false end.

Fixpoint rehome (pl: place -> bool) (oh: option handle) (ps: list place) (E: penv) : M penv :=
  match ps with
  | nil => ret E
  | p :: ps' =>
      if pl p then let* h := borrow oh in rehome pl oh ps' (set_place p h E)
      else rehome pl oh ps' E
  end.

(** [hl] are the handles of the arguments, before the call. *)

Definition given_args (sg: fsig) (E: penv) (al: list expr) : list handle :=
  dropped_args (sig_params sg) (map (handle_of E) al).

Definition keep_given (ps: list place) (sg: fsig) (E: penv) (al: list expr) (hl: list (option handle)) : M penv :=
  match keeper sg with
  | None => ret E
  | Some n => rehome (stands_in (given_args sg E al) E) (nth n hl None) ps E
  end.

(** ** One ghost step

  [ghost_step ce sp g s] is the effect on the ghost state of the Clight step taken
  from [s]. It depends on the statement about to run, not on memory. *)

Fixpoint bind_params (params: list (ident * type)) (hl: list (option handle))
                     (E: penv) : penv :=
  match params, hl with
  | (id, _) :: params', h :: hl' => bind_params params' hl' (set_temp id h E)
  | _, _ => E
  end.

(** What is stored in a variable replaces what it held. This also holds for a field if there can be no other pointer in
  the structure. Other fields only add something. *)

Definition assign_place (ce: composite_env) (E: penv) (e: env) (a1 a2: expr) : penv :=
  match var_base a1 with
  | Some (PVar id) =>
      match e!id with
      | Some _ =>
          if overwrites ce a1 then set_var id (stored_handle E a1 a2) E
          else match stored_handle E a1 a2 with Some h => set_var id (Some h) E | None => E end
      | None => E
      end
  | _ => E
  end.

Definition followed_step (ce: composite_env) (sp: spec) (g: ghost) (E: penv) (s: state) : M ghost :=
  match s with
  | State f (Sset id a) k e le m =>
      let* _ := use_places E (uses false a) in
      let* h := fetch E a in
      ret (stay g (set_temp id h E))
  | State f (Sassign a1 a2) k e le m =>
      let* _ := use_places E (accessed a1 ++ uses true a1 ++ uses false a2 ++ copied_from a1 a2) in
      ret (stay g (assign_place ce E e a1 a2))
  | State f (Scall optid a al) k e le m =>
      let* _ := use_places E (uses false a ++ flat_map (uses false) al) in
      let* hl := fetch_all E al in
      match callee sp e a with
      | Some sg =>
          let* hl' := pass (sig_params sg) hl in
          let* res := produce (sig_result sg) hl' in
          let* E1 := keep_given (all_places f) sg E al hl in
          let (E', r) := deliver sg E1 e al res in
          ret (enter (stay g E') (Primitive r) nil)
      | None => ret (enter g (Followed penv_empty) hl)
      end
  | State f (Sbuiltin optid ef tyargs al) k e le m =>
      let* _ := use_places E (flat_map (uses false) al) in
      let* _ := use_all (map (handle_of E) al) in
      ret (stay g (set_opt optid None E))
  | State f (Sifthenelse a s1 s2) k e le m =>
      let* _ := use_places E (tested a ++ uses false a) in ret g
  | State f (Sswitch a sl) k e le m =>
      let* _ := use_places E (uses false a) in ret g
  | State f (Sreturn (Some a)) k e le m =>
      let* _ := use_places E (uses false a) in
      let* h := fetch E a in
      ret (mk_ghost (current g) (callers g) nil h)
  | State f _ k e le m => ret g
  | Callstate (Internal f) vargs k m =>
      ret (stay g (bind_params (fn_params f) (args g) E))
  | Callstate (External _ _ _ _) vargs k m =>
      (* An external function without a signature may use all its arguments. *)
      let* _ := use_all (args g) in ret g
  | Returnstate v (Kcall optid _ _ _ _) m => ret (leave g optid)
  | Returnstate v _ m => ret g
  end.

Definition primitive_step (g: ghost) (s: state) : ghost :=
  match s with
  | State f (Scall optid a al) k e le m => enter g (Primitive None) nil
  | Returnstate v (Kcall optid _ _ _ _) m => leave g optid
  | _ => g
  end.

Definition ghost_step (ce: composite_env) (sp: spec) (g: ghost) (s: state) : M ghost :=
  match current g with
  | Followed E => followed_step ce sp g E s
  | Primitive _ => ret (primitive_step g s)
  end.

(** ** Monitored executions *)

Definition mstate : Type := (state * ghost * ledger)%type.

Inductive mstep (sp: spec) (ge: genv) : mstate -> trace -> mstate -> Prop :=
  | mstep_intro: forall s g L t s' g' L',
      loose_step ge s t s' ->
      ghost_step ge sp g s L = Ok (g', L') ->
      mstep sp ge (s, g, L) t (s', g', L').

Definition reachable (sp: spec) (p: program) (t: trace) (ms: mstate) : Prop :=
  exists s0, initial_state p s0
          /\ star (mstep sp) (globalenv p) (s0, ghost_init, ledger_init) t ms.

(** A program violates the discipline if some execution reaches a state from
  which the next step is a violation. That step need not exist in Clight: a use
  after free is stuck there, and counts as a violation all the same. *)

Definition violates (sp: spec) (p: program) (v: violation) : Prop :=
  exists t s g L, reachable sp p t (s, g, L) /\ ghost_step (globalenv p) sp g s L = Bad v.

Definition obeys (sp: spec) (p: program) : Prop := forall v, ~ violates sp p v.

(** ** The goal

  Theorem A of the milestone 1 design, for a given checker. [Checker] defines a
  first one and proves this for it. *)

Definition sound (check: spec -> program -> bool) : Prop :=
  forall sp p, check sp p = true -> obeys sp p.

(** ** The monitor only observes *)

(** Forgetting the ghost state gives an execution of the program, as [Loose] defines it. *)

Theorem monitor_erasure: forall sp ge ms t ms',
  star (mstep sp) ge ms t ms' ->
  star loose_step ge (fst (fst ms)) t (fst (fst ms')).
Proof.
  induction 1. apply star_refl.
  inv H; simpl in *. eapply star_step; eauto.
Qed.

(** Every execution is monitored, also those of CompCert's semantics ([star_loose]), up to its first violation if any. *)

Theorem monitor_lifting: forall sp ge s t s',
  star loose_step ge s t s' -> forall g L,
  (exists g' L', star (mstep sp) ge (s, g, L) t (s', g', L'))
  \/ (exists t1 s1 g1 L1 v,
        star (mstep sp) ge (s, g, L) t1 (s1, g1, L1)
        /\ ghost_step ge sp g1 s1 L1 = Bad v).
Proof.
  induction 1; intros g L.
- left; exists g, L; apply star_refl.
- destruct (ghost_step ge sp g s1 L) as [[g2 L2] | v] eqn:G.
  + destruct (IHstar g2 L2) as [(g' & L' & S) | (t' & s' & g' & L' & v & S & V)].
    * left; exists g', L'. eapply star_step; eauto. constructor; auto.
    * right; exists (t1 ** t'), s', g', L', v; split; auto.
      eapply star_step; eauto. constructor; auto.
  + right; exists E0, s1, g, L, v; split; auto. apply star_refl.
Qed.

(** So, for a program that obeys the discipline, monitoring loses nothing. *)

Corollary obeys_all_monitored: forall sp p s0 t s,
  obeys sp p -> initial_state p s0 -> star loose_step (globalenv p) s0 t s ->
  exists g L, reachable sp p t (s, g, L).
Proof.
  intros sp p s0 t s O I S.
  destruct (monitor_lifting sp _ _ _ _ S ghost_init ledger_init)
    as [(g & L & R) | (t1 & s1 & g1 & L1 & v & R & V)].
- exists g, L, s0; auto.
- exfalso. apply (O v). exists t1, s1, g1, L1; split; auto. exists s0; auto.
Qed.

(** ** The ledger is well behaved *)

Definition inv (L: ledger) : Prop :=
  run ostate_init (history L) = Ok (own L)
  /\ (forall h, Ple (next L) h -> (handles (own L))!h = None)
  /\ (forall r, Ple (next L) r -> (live (own L))!r = None).

(** An operation is safe if it preserves the invariant and never stops because
  the monitor itself produced a malformed event. *)

Definition safe {A} (m: M A) : Prop := forall L, inv L ->
  match m L with Ok (_, L') => inv L' | Bad v => v <> Malformed end.

Lemma safe_ret: forall A (a: A), safe (ret a).
Proof. intros A a L I; exact I. Qed.

Lemma safe_bind: forall A B (m: M A) (f: A -> M B),
  safe m -> (forall a, safe (f a)) -> safe (bind m f).
Proof.
  intros A B m f S1 S2 L I. unfold bind. specialize (S1 L I).
  destruct (m L) as [[a L'] | v]; auto. apply S2; auto.
Qed.

Lemma run_snoc: forall tr ev st st',
  run ostate_init tr = Ok st -> ostep st ev = Ok st' ->
  run ostate_init (tr ++ ev :: nil) = Ok st'.
Proof.
  intros. rewrite run_app, H. simpl. rewrite H0. auto.
Qed.

Lemma known_below: forall L h s, inv L -> (handles (own L))!h = Some s -> Plt h (next L).
Proof.
  intros L h s (_ & F & _) H. destruct (plt h (next L)); auto.
  rewrite F in H. discriminate. unfold Ple, Plt in *; lia.
Qed.

Lemma known_live_below: forall L h s, inv L ->
  (handles (own L))!h = Some s -> Plt (status_resource s) (next L).
Proof.
  intros L h s I H. destruct (plt (status_resource s) (next L)); auto.
  destruct I as (R & _ & F). apply run_wf in R. destruct R as [K _].
  exfalso. eapply K; eauto. apply F. unfold Ple, Plt in *; lia.
  split; simpl; intros; rewrite PTree.gempty in *; discriminate.
Qed.

Lemma fresh_next: forall L, inv L -> is_fresh (own L) (next L) = true.
Proof.
  intros L (_ & F & _). unfold is_fresh. rewrite F; auto. apply Ple_refl.
Qed.

Lemma peq_same: forall x, proj_sumbool (peq x x) = true.
Proof. intros. destruct (peq x x); auto. Qed.

Ltac case_live S :=
  try match type of S with
  | context [is_live ?st ?r] => destruct (is_live st r)
  end.

Lemma safe_use: forall oh, safe (use oh).
Proof.
  intros [h | ] L I; simpl; auto.
  destruct ((handles (own L))!h) as [s | ] eqn:H; auto.
  pose proof I as (R & F1 & F2).
  unfold emit. destruct (ostep (own L) (EUse h (status_resource s))) eqn:S; simpl.
- assert (a = own L) by (simpl in S; rewrite H in S; destruct s; simpl in S;
    rewrite ?peq_same in S; simpl in S; case_live S; inv S; auto).
  subst a. split; [ eapply run_snoc; eauto | auto ].
- simpl in S; rewrite H in S; destruct s; simpl in S;
    rewrite ?peq_same in S; simpl in S; case_live S; inv S; discriminate.
Qed.

Lemma safe_drop: forall oh, safe (drop oh).
Proof.
  intros [h | ] L I; simpl; auto.
  destruct ((handles (own L))!h) as [s | ] eqn:H; auto.
  pose proof I as (R & F1 & F2). pose proof (known_live_below _ _ _ I H) as B.
  unfold emit. destruct (ostep (own L) (EDrop h (status_resource s))) eqn:S; simpl.
- split; [ eapply run_snoc; eauto | ].
  simpl in S; rewrite H in S; destruct s; simpl in S, B; try discriminate.
  rewrite peq_same in S; simpl in S. case_live S; inv S. simpl. split; auto.
  intros r0 P. rewrite PTree.gso; auto. unfold Ple, Plt in *. intro; subst; lia.
- simpl in S; rewrite H in S; destruct s; simpl in S;
    rewrite ?peq_same in S; simpl in S; case_live S; inv S; discriminate.
Qed.

Lemma prune_step: forall st h s, (handles st)!h = Some s ->
  match ostep st (EPrune h (status_resource s)) with
  | Ok st' => st' = prune_handles h (status_resource s) st
  | Bad v => v <> Malformed end.
Proof.
  intros st h s H. simpl. rewrite H. destruct s; simpl; try discriminate;
  rewrite peq_same; simpl; destruct (is_live _ _); auto; discriminate.
Qed.

Lemma safe_prune: forall oh, safe (prune oh).
Proof.
  intros [h | ] L I; simpl; auto.
  destruct ((handles (own L))!h) as [s | ] eqn:H; auto.
  pose proof I as (R & F1 & F2). pose proof (prune_step _ _ _ H) as P. unfold emit.
  destruct (ostep (own L) (EPrune h (status_resource s))) eqn:S; simpl; auto. subst a.
  split; [ eapply run_snoc; eauto | ]. simpl. split; auto. intros h0 Q. rewrite PTree.gmap, F1; auto.
Qed.

Lemma safe_prune_all: forall l, safe (prune_all l).
Proof. induction l; simpl; [apply safe_ret | ]. apply safe_bind; auto using safe_prune. Qed.

Lemma inv_add_handle: forall L st h' s tr,
  inv L -> run ostate_init tr = Ok st -> h' = next L ->
  (forall h, Ple (Pos.succ (next L)) h -> (handles st)!h = (PTree.set h' s (handles (own L)))!h) ->
  live st = live (own L) ->
  inv (mk_ledger st tr (Pos.succ (next L))).
Proof.
  intros L st h' s tr (R & F1 & F2) R' -> H V. split; [auto | split]; simpl.
- intros h P. rewrite H by auto. rewrite PTree.gso.
  apply F1. unfold Ple in *; lia. unfold Ple in *; intro; subst; lia.
- intros r P. rewrite V. apply F2. unfold Ple in *; lia.
Qed.

Lemma safe_move: forall oh, safe (move oh).
Proof.
  intros [h | ] L I; unfold move, derive; simpl; auto.
  destruct ((handles (own L))!h) as [s | ] eqn:H; auto.
  pose proof (known_below _ _ _ I H) as B. pose proof (fresh_next _ I) as N.
  unfold emit.
  destruct (ostep (own L) (EMove h (next L) (status_resource s))) eqn:S.
- eapply inv_add_handle with (s := Owner (status_resource s)); eauto.
  + eapply run_snoc; eauto. apply I.
  + simpl in S; rewrite H in S; destruct s; simpl in S; try discriminate.
    rewrite peq_same, N in S; simpl in S. case_live S; inv S. simpl.
    intros h0 P. unfold Ple, Plt in *. rewrite !PTree.gsspec.
    destruct peq; auto. rewrite peq_false; auto. intro; subst; lia.
  + simpl in S; rewrite H in S; destruct s; simpl in S; try discriminate.
    rewrite peq_same, N in S; simpl in S. case_live S; inv S. auto.
- simpl in S; rewrite H in S; destruct s; simpl in S; try (inv S; discriminate).
  rewrite peq_same, N in S; simpl in S. case_live S; inv S; discriminate.
Qed.

Lemma safe_borrow: forall oh, safe (borrow oh).
Proof.
  intros [h | ] L I; unfold borrow, derive; simpl; auto.
  destruct ((handles (own L))!h) as [s | ] eqn:H; auto.
  pose proof (fresh_next _ I) as N.
  unfold emit.
  destruct (ostep (own L) (EBorrow h (next L) (status_resource s))) eqn:S.
- assert (E: a = set_handle (next L) (Borrower (status_resource s)) (own L)).
  { simpl in S; rewrite H in S; destruct s; simpl in S; try discriminate;
    rewrite peq_same, N in S; simpl in S; case_live S; inv S; auto. }
  eapply inv_add_handle with (s := Borrower (status_resource s)); eauto.
  + eapply run_snoc; eauto. apply I.
  + rewrite E; auto.
  + rewrite E; auto.
- simpl in S; rewrite H in S; destruct s; simpl in S; try (inv S; discriminate);
  rewrite peq_same, N in S; simpl in S; case_live S; inv S; discriminate.
Qed.

Lemma safe_acquire: safe acquire.
Proof.
  intros L I. pose proof (fresh_next _ I) as N. destruct I as (R & F1 & F2).
  unfold acquire, emit.
  assert (S: ostep (own L) (EAcquire (next L) (next L)) =
             Ok (set_handle (next L) (Owner (next L)) (set_live (next L) true (own L)))).
  { simpl. rewrite F2 by apply Ple_refl. rewrite N. auto. }
  rewrite S. split; [ eapply run_snoc; eauto | ]. simpl.
  split; intros x P; unfold Ple in *;
  (rewrite PTree.gso; [ first [apply F1 | apply F2]; unfold Ple; lia | intro; subst; lia ]).
Qed.

Lemma safe_use_all: forall l, safe (use_all l).
Proof.
  induction l; simpl. apply safe_ret.
  apply safe_bind; auto using safe_use.
Qed.

Lemma safe_pass_each: forall ml hl, safe (pass_each ml hl).
Proof.
  induction ml; destruct hl; simpl; auto using safe_ret.
  apply safe_bind.
- destruct a; auto using safe_ret, safe_move;
  (apply safe_bind; auto using safe_use, safe_drop, safe_ret).
- intros. apply safe_bind; auto using safe_ret.
Qed.

Lemma safe_pass: forall ml hl, safe (pass ml hl).
Proof.
  intros. apply safe_bind; [apply safe_use_all | intros]. apply safe_bind; [apply safe_pass_each | intros].
  apply safe_bind; auto using safe_prune_all, safe_ret.
Qed.

Lemma safe_produce: forall r hl, safe (produce r hl).
Proof.
  destruct r; simpl; auto using safe_ret, safe_acquire, safe_borrow.
Qed.

Lemma safe_fetch: forall E a, safe (fetch E a).
Proof. intros. unfold fetch. destruct (read_from _ _); auto using safe_borrow, safe_ret. Qed.

Lemma safe_fetch_all: forall E al, safe (fetch_all E al).
Proof.
  induction al; simpl; [apply safe_ret | ].
  apply safe_bind; [apply safe_fetch | intros]. apply safe_bind; auto using safe_ret.
Qed.

Lemma safe_rehome: forall pl oh ps E, safe (rehome pl oh ps E).
Proof.
  induction ps; simpl; intros; [apply safe_ret | ].
  destruct (pl a); auto. apply safe_bind; auto using safe_borrow.
Qed.

Lemma safe_keep_given: forall ps sg E al hl, safe (keep_given ps sg E al hl).
Proof. intros. unfold keep_given. destruct (keeper sg); auto using safe_ret, safe_rehome. Qed.

Lemma safe_ghost_step: forall ce sp g s, safe (ghost_step ce sp g s).
Proof.
  intros. unfold ghost_step. destruct (current g); [ | apply safe_ret ].
  unfold followed_step, use_places.
  repeat first
    [ apply safe_ret | apply safe_use_all | apply safe_fetch | apply safe_fetch_all | apply safe_pass | apply safe_produce | apply safe_keep_given
    | apply safe_bind | progress intros
    | match goal with |- safe (match ?x with _ => _ end) => destruct x end ].
Qed.

Lemma inv_init: inv ledger_init.
Proof.
  split; [auto | split]; intros; apply PTree.gempty.
Qed.

Lemma star_inv: forall sp ge ms t ms',
  star (mstep sp) ge ms t ms' -> inv (snd ms) -> inv (snd ms').
Proof.
  induction 1; intros I; auto. apply IHstar. inv H; simpl in *.
  pose proof (safe_ghost_step ge sp g s L I) as S.
  match goal with G: ghost_step _ _ _ _ _ = Ok _ |- _ => rewrite G in S end. exact S.
Qed.

(** The history of any monitored execution is accepted by [run], so the
  theorems of [Ownership] apply to it. *)

Theorem history_accepted: forall sp p t s g L,
  reachable sp p t (s, g, L) -> run ostate_init (history L) = Ok (own L).
Proof.
  intros sp p t s g L (s0 & _ & S). apply star_inv in S. apply S. apply inv_init.
Qed.

(** Every reported violation is about the program, never about the monitor. *)

Theorem never_malformed: forall sp p, ~ violates sp p Malformed.
Proof.
  intros sp p (t & s & g & L & (s0 & _ & S) & V).
  apply star_inv in S; [ | apply inv_init ].
  pose proof (safe_ghost_step (globalenv p) sp g s L S) as X. rewrite V in X. auto.
Qed.

(** For example: in any execution of a program, up to a first violation, no
  resource is dropped twice. *)

Corollary execution_drops_once: forall sp p t s g L tr1 h r tr2 h',
  reachable sp p t (s, g, L) -> history L = tr1 ++ EDrop h r :: tr2 ->
  ~ In (EDrop h' r) tr2.
Proof.
  intros. apply history_accepted in H. rewrite H0 in H. eapply no_double_drop; eauto.
Qed.
