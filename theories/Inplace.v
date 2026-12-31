(** * Functions that change the container of their caller

  A function such as [bool push(struct buffer *b, char c)] stores new memory in [b->data], and releases the old one. The monitor does not follow what is behind a pointer.
  So here the checker reads the function in another way: as if the structure was a local variable [b], that holds something when the function starts, and that is written [b.data] in place of
  [b->data]. If the structure has several pointers, then each of them can get a variable of its own: see [split]. Then the checker follows what the function stores there and releases, as for the buffers in a caller. Before each [return], what the variable holds is used once more. So it
  must not have been released.

  The function itself does not change. The monitor only looks at a statement, and never at memory: so it can watch a run through the statements that are written in the other way.
  [watched_in_place] says that in every run of the function, whatever its arguments are, it never sees a violation.

  What the function does with the memory of its caller is proved elsewhere, for the function as it is: see [Bodies], [Inside], [Filling] and [Renewals]. *)

From compcert Require Import Coqlib Maps AST Integers Values Memory Globalenvs Events.
From compcert Require Import Smallstep Ctypes Cop Clight.
From Verown Require Import Loose Outline Frames.
From Verown Require Import Ownership ClightMonitor Numbers Contract Simulation Checker.
From Verown Require Import Escape Leaks.
From Verown Require Strays.
Local Open Scope list_scope.

(** ** Writing it in the other way *)

Section REWRITE.

Variable b: ident.               (**r the parameter, and the name of the variable *)
Variable alone: list (ident * (ident * type)).    (**r the fields that get a variable of their own, with its name and type *)
Variable ending: statement.      (**r what is done before each [return] *)

(** The variable for the field [i] of [a], if that has its own. *)

Definition piece (a: expr) (i: ident) : option ident :=
  match a with
  | Ederef (Etempvar x _) _ => if peq x b then option_map (fun y => fst (snd y)) (find (fun y => Pos.eqb (fst y) i) alone) else None
  | _ => None end.

Fixpoint placed (a: expr) : expr :=
  match a with
  | Etempvar x t => if peq x b then match t with Tpointer ty _ => Eaddrof (Evar b ty) t | _ => a end else a
  | Ederef (Etempvar x t1 as a1) t => if peq x b then Evar b t else a
  | Ederef a1 t => Ederef (placed a1) t
  | Eaddrof a1 t => Eaddrof (placed a1) t
  | Eunop op a1 t => Eunop op (placed a1) t
  | Ebinop op a1 a2 t => Ebinop op (placed a1) (placed a2) t
  | Ecast a1 t => Ecast (placed a1) t
  | Efield a1 i t => match piece a1 i with Some v => Evar v t | None => Efield (placed a1) i t end
  | _ => a
  end.

Definition finish (oa: option expr) : statement := Ssequence ending (Sreturn (option_map placed oa)).

Fixpoint rewritten (s: statement) : statement :=
  match s with
  | Sassign a1 a2 => Sassign (placed a1) (placed a2)
  | Sset x a => Sset x (placed a)
  | Scall o a al => Scall o (placed a) (map placed al)
  | Sbuiltin o ef tys al => Sbuiltin o ef tys (map placed al)
  | Ssequence s1 s2 => Ssequence (rewritten s1) (rewritten s2)
  | Sifthenelse a s1 s2 => Sifthenelse (placed a) (rewritten s1) (rewritten s2)
  | Sloop s1 s2 => Sloop (rewritten s1) (rewritten s2)
  | Sreturn oa => finish oa
  | Sswitch a sl => Sswitch (placed a) (rewritten_cases sl)
  | Slabel l s => Slabel l (rewritten s)
  | _ => s
  end
with rewritten_cases (sl: labeled_statements) : labeled_statements :=
  match sl with LSnil => LSnil | LScons o s sl => LScons o (rewritten s) (rewritten_cases sl) end.

(** The other names in the function must not mean the variable, and the parameter must not change. *)

Fixpoint unnamed (a: expr) : bool :=
  match a with
  | Evar x _ => negb (Pos.eqb x b)
  | Ederef a _ | Eaddrof a _ | Eunop _ a _ | Ecast a _ | Efield a _ _ => unnamed a
  | Ebinop _ a1 a2 _ => unnamed a1 && unnamed a2
  | _ => true
  end.

Definition other (o: option ident) : bool := match o with Some x => negb (Pos.eqb x b) | None => true end.

Fixpoint unchanged (s: statement) : bool :=
  forallb unnamed (exprs_of s) &&
  match s with
  | Sset x _ => other (Some x)
  | Scall o _ _ => other o
  | Sbuiltin o _ _ al => other o && forallb unnamed al
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => unchanged s1 && unchanged s2
  | Sswitch _ sl => unchanged_cases sl
  | Slabel _ s => unchanged s
  | _ => true
  end
with unchanged_cases (sl: labeled_statements) : bool :=
  match sl with LSnil => true | LScons _ s sl => unchanged s && unchanged_cases sl end.

Variable ty: type.

Definition function_in_place (f: function) : function :=
  {| fn_return := fn_return f; fn_callconv := fn_callconv f; fn_params := fn_params f; fn_vars := fn_vars f ++ map snd alone ++ (b, ty) :: nil; fn_temps := fn_temps f;
     fn_body := Ssequence (rewritten (fn_body f)) (finish None) |}.

End REWRITE.

(** The structure [a], and its pointer. If it has none itself, this is one in a structure inside. *)

Fixpoint pointer_in (n: nat) (ce: composite_env) (a: expr) : option expr :=
  match n with
  | O => None
  | S n =>
      match typeof a with
      | Tstruct id _ => match ce!id with
          | Some co =>
              match filter (fun m => is_pointer (type_member m)) (co_members co) with
              | m :: _ => Some (Efield a (name_member m) (type_member m))
              | nil => fold_right (fun m o => match pointer_in n ce (Efield a (name_member m) (type_member m)) with Some x => Some x | None => o end) None (co_members co)
              end
          | None => None end
      | _ => None
      end
  end.

(** The parameter can also point to a pointer, as in [int set(char **s)]. Then this is the variable itself. *)

Definition own_pointer (ce: composite_env) (a: expr) : option expr := match typeof a with Tpointer _ _ => Some a | _ => pointer_in 20 ce a end.

(** [held] is the first pointer. [apart] has the fields with a variable of their own, and [also] the pointers in these variables. *)

Record place_of_caller : Type := mk_place { called: ident; struct: type; held: expr; apart: list (ident * (ident * type)); also: list (ident * expr) }.

Definition place_in (ce: composite_env) (f: function) (sg: fsig) : option place_of_caller :=
  match sig_out sg with
  | None => None
  | Some n => match nth_error (fn_params f) n with
      | Some (b, Tpointer ty _) =>
          match own_pointer ce (Evar b ty) with
          | Some h =>
              if unchanged b (fn_body f) && forallb (fun y => negb (Pos.eqb (fst y) b)) (fn_vars f)
              then Some (mk_place b ty h nil nil) else None
          | None => None end
      | _ => None end
  end.

(** *** Several pointers

  If the function only uses the structure field by field, then each field that is not a number can be a variable of its own. The function must not give the whole structure to
  another one or copy it: what happens to a field there would not be seen. *)

Section FIELDS.

Variable b: ident.

(** [b] itself may only be compared. *)

Definition compared (q: expr -> bool) (a: expr) : bool := match a with Etempvar _ _ => true | _ => q a end.

Fixpoint by_field (a: expr) : bool :=
  match a with
  | Etempvar x _ => negb (Pos.eqb x b)
  | Efield (Ederef (Etempvar _ _) _) _ _ => true
  | Eunop Onotbool a _ => compared by_field a
  | Ebinop (Oeq | One) a1 a2 _ => compared by_field a1 && compared by_field a2
  | Ederef a _ | Eaddrof a _ | Eunop _ a _ | Ecast a _ | Efield a _ _ => by_field a
  | Ebinop _ a1 a2 _ => by_field a1 && by_field a2
  | _ => true
  end.

Fixpoint all_by_field (s: statement) : bool :=
  match s with
  | Sifthenelse a s1 s2 => compared by_field a && all_by_field s1 && all_by_field s2
  | Sbuiltin _ _ _ al => forallb by_field al
  | Ssequence s1 s2 | Sloop s1 s2 => all_by_field s1 && all_by_field s2
  | Sswitch a sl => by_field a && cases_by_field sl
  | Slabel _ s => all_by_field s
  | s => forallb by_field (exprs_of s)
  end
with cases_by_field (sl: labeled_statements) : bool :=
  match sl with LSnil => true | LScons _ s sl => all_by_field s && cases_by_field sl end.

End FIELDS.

(** The names of the new variables. That nothing else has them is checked. *)

Fixpoint numbered (v: ident) (l: list (ident * type)) : list (ident * (ident * type)) :=
  match l with nil => nil | (x, ty) :: l => (x, (v, ty)) :: numbered (Pos.succ v) l end.

Definition first_name : ident := Pos.shiftl 1 60.

Definition split (ce: composite_env) (f: function) (w: place_of_caller) : option place_of_caller :=
  match struct w with
  | Tstruct id _ => match ce!id with
      | Some co =>
          let l := numbered first_name (map (fun m => (name_member m, type_member m))
                     (filter (fun m => negb (numbers_only ce 20 (type_member m))) (co_members co))) in
          let vs := map (fun y => fst (snd y)) l in
          match l with
          | _ :: _ :: _ =>
          if all_by_field (called w) (fn_body f)
             && forallb (fun v => negb (Pos.eqb v (called w)) && unchanged v (fn_body f) && forallb (fun y => negb (Pos.eqb (fst y) v)) (fn_params f ++ fn_vars f ++ fn_temps f)) vs
          then Some (mk_place (called w) (struct w) (held w) l
                 (flat_map (fun y => match own_pointer ce (Evar (fst (snd y)) (snd (snd y))) with Some h => (fst (snd y), h) :: nil | None => nil end) l))
          else None
          | _ => None end
      | None => None end
  | _ => None end.

Definition places_in (ce: composite_env) (f: function) (sg: fsig) : list place_of_caller :=
  match place_in ce f sg with
  | Some w => w :: match split ce f w with Some w' => w' :: nil | None => nil end
  | None => nil end.

(** Only for messages: each new variable, with the parameter and the field that it stands for. *)

Definition pieces_of (ce: composite_env) (f: function) (sg: fsig) : list (ident * (ident * ident)) :=
  flat_map (fun w => map (fun y => (fst (snd y), (called w, fst y))) (apart w)) (places_in ce f sg).

Definition byte : type := Tint I8 Signed noattr.

(** This uses what the variables hold. *)

Definition use_of (h: expr) : statement := Sifthenelse (Ederef h byte) Sskip Sskip.

Definition uses_too (s: statement) (l: list (ident * expr)) : statement := fold_left (fun s x => Ssequence s (use_of (snd x))) l s.

Definition still_there (w: place_of_caller) : statement := match also w with nil => use_of (held w) | x :: l => uses_too (use_of (snd x)) l end.

(** The variables that can hold something. *)

Definition holding (w: place_of_caller) : list ident := match also w with nil => called w :: nil | l => map fst l end.

Definition seen_function (w: place_of_caller) (f: function) : function := function_in_place (called w) (apart w) (still_there w) (struct w) f.

(** What the variables hold in the beginning, each something else. With [out], that is nothing. *)

Definition given (x: ident) (st: penv * ledger) : penv * ledger :=
  match acquire (snd st) with Ok (h, L) => (set_var x h (fst st), L) | Bad _ => st end.

Definition held_at_first (w: place_of_caller) (sg: fsig) : penv * ledger :=
  match sig_out sg with
  | Some n => match nth_error (sig_params sg) n with
      | Some PDrop => fold_right given (penv_empty, ledger_init) (holding w)
      | _ => (penv_empty, ledger_init) end
  | None => (penv_empty, ledger_init) end.

Definition check_at (n: nat) (sp cl: spec) (pt: outlook) (f: function) (sg: fsig) (w: place_of_caller) : answer :=
      let f' := seen_function w f in
      let e := locals (fn_vars f') empty_env in
      let start := held_at_first w sg in
      let R := returns RNone None in
      exec (mk_job n sp cl pt e (all_places f') (hidden_in sp e (fn_body f')) true
                   (marks_of sp cl e (fn_body f') (param_marks (fn_params f') nil)) None R)
           O true (fn_body f') (fun _ => R None) fail_cont fail_cont (fst start) (snd start).

(** The structure is one variable if that is enough. *)

Definition chosen (n: nat) (sp cl: spec) (pt: outlook) (f: function) (sg: fsig) : option place_of_caller :=
  match places_in (structures pt) f sg with
  | w :: w' :: _ => Some (if passes (check_at n sp cl pt f sg w) then w else w')
  | w :: nil => Some w
  | nil => None end.

Definition check_in_place (n: nat) (sp cl: spec) (pt: outlook) (f: function) (sg: fsig) : answer :=
  match places_in (structures pt) f sg with
  | w :: w' :: _ => let r := check_at n sp cl pt f sg w in if passes r then r else check_at n sp cl pt f sg w'
  | w :: nil => check_at n sp cl pt f sg w
  | nil => Fail (mk_error UnknownPointer None penv_empty ledger_init) end.

(** ** Another search

  Nothing is proved about this. It looks for one more mistake in the functions that [check_in_place] accepts, and has a good message for it. [Stores] has the check that misses nothing. *)

(** The only field that is not a number. It can be a structure. *)

Definition only_member (ce: composite_env) (ty: type) : option ident :=
  match ty with
  | Tstruct id _ => match ce!id with
      | Some co => match filter (fun m => negb (numbers_only ce 20 (type_member m))) (co_members co) with m :: nil => Some (name_member m) | _ => None end
      | None => None end
  | _ => None
  end.

(** The pointer in [a], if there is one: [a] itself, or the only pointer of a structure, which can be in a structure inside. *)

Fixpoint inner_at (ce: composite_env) (n: nat) (a: expr) : option expr :=
  match typeof a with
  | Tpointer _ _ => Some a
  | Tstruct id _ =>
      match n, only_member ce (typeof a), ce!id with
      | S n, Some x, Some co => match field_type x (co_members co) with
          | Errors.OK ty => inner_at ce n (Efield a x ty)
          | _ => None end
      | _, _, _ => None end
  | _ => None
  end.

(** Whether both are the same field, as in [b->x.y]. *)

Fixpoint same_field (a h: expr) : bool :=
  match a, h with
  | Etempvar x ty, Etempvar x' ty' => peq x x' && type_eq ty ty'
  | Ederef a ty, Ederef h ty' => same_field a h && type_eq ty ty'
  | Efield a x ty, Efield h x' ty' => same_field a h && peq x x' && type_eq ty ty'
  | _, _ => false end.

Lemma same_field_eq: forall a h, same_field a h = true -> a = h.
Proof.
  induction a; intros [] S; simpl in S; try discriminate S; rewrite ?andb_true_iff in S.
- destruct S as [S1 S2]. apply proj_sumbool_true in S1. apply proj_sumbool_true in S2. congruence.
- destruct S as [S1 S2]. apply IHa in S1. apply proj_sumbool_true in S2. congruence.
- destruct S as [[S1 S2] S3]. apply IHa in S1. apply proj_sumbool_true in S2. apply proj_sumbool_true in S3. congruence.
Qed.

(** The pointer in the structure that [b] points to, or the pointer that [b] points to itself. *)

Definition container_pointer (ce: composite_env) (b: ident) (ty: type) (at1: attr) : option expr :=
  match ty with Tstruct _ _ | Tpointer _ _ => inner_at ce 20 (Ederef (Etempvar b (Tpointer ty at1)) ty) | _ => None end.

Definition container_field (ce: composite_env) (f: function) (n: nat) : option expr :=
  match nth_error (fn_params f) n with
  | Some (b, Tpointer ty at1) => container_pointer ce b ty at1
  | _ => None end.

(** A name that nothing else has. *)

Definition fresh_name (sp cl: spec) (f: function) : ident :=
  let top := fold_left (fun m (x: ident) => Pos.max m x) in
  Pos.succ (top (map fst (PTree.elements sp)) (top (map fst (PTree.elements cl)) (top (map fst (fn_params f ++ fn_vars f ++ fn_temps f)) 1%positive))).

Definition taking (g: ident) (a: expr) : statement :=
  Scall None (Evar g (Tfunction (typeof a :: nil) Tvoid cc_default)) (a :: nil).

(** What is stored in the container is for the caller to release. So it must be possible to release it: not a string literal, or [t + 1].
  If [h] is the pointer in the container, then in place of [h = a] this says [taking g a], for [Strays]. *)

Fixpoint handed (h: expr) (g: ident) (s: statement) : statement :=
  match s with
  | Sassign a1 a => if same_field a1 h then taking g a else s
  | Ssequence s1 s2 => Ssequence (handed h g s1) (handed h g s2)
  | Sifthenelse a s1 s2 => Sifthenelse a (handed h g s1) (handed h g s2)
  | Sloop s1 s2 => Sloop (handed h g s1) (handed h g s2)
  | Sswitch a sl => Sswitch a (handed_cases h g sl)
  | Slabel l s => Slabel l (handed h g s)
  | _ => s
  end
with handed_cases (h: expr) (g: ident) (sl: labeled_statements) : labeled_statements :=
  match sl with LSnil => LSnil | LScons o s sl => LScons o (handed h g s) (handed_cases h g sl) end.

Definition with_body (f: function) (vars: list (ident * type)) (temps: list (ident * type)) (s: statement) : function :=
  {| fn_return := fn_return f; fn_callconv := fn_callconv f; fn_params := fn_params f; fn_vars := vars; fn_temps := temps; fn_body := s |}.

Definition gives_new (sg: fsig) : bool := match sig_result sg with ROwned => true | _ => false end.

Definition stores_stray (sp cl: spec) (p: program) (f: function) (sg: fsig) : option (reason * statement) :=
  match sig_out sg with
  | Some n => match container_field (prog_comp_env p) f n with
      | Some h =>
          if gives_new sg then
            let g := fresh_name sp cl f in
            Strays.releases_stray_to false (fun x => peq x g || Strays.no_body p x) (PTree.set g (mk_fsig (PDrop :: nil) RNone) sp) cl p
              (with_body f (fn_vars f) (fn_temps f) (handed h g (fn_body f))) sg
          else None
      | None => None end
  | None => None end.

(** ** Leaks

  What the function allocates, and does not release or leave in the container, is a leak. The same for what the container holds at first, if the function gets it and does not give
  anything back there. If its claim is [update], then [Renewals] has to prove that the function releases what it replaces, or the function is rejected. That proof follows the memory,
  so it also understands [old = b->data; free(old); b->data = t]. This search does not repeat it.
  For that, the structure must be one variable: see [held_before]. If the claim does not give it back, then nothing may stay in the container.
  Before the first assignment and the first call, the container still has the pointer that its caller left there. So [if (!b->data)] says that it held nothing then. [leaks_in_place_sound] says that this misses nothing. *)

Definition first_debts (ce: composite_env) (w: place_of_caller) (sg: fsig) : debts :=
  match apart w, renews sg, (pvars (fst (held_at_first w sg)))!(called w) with
  | nil, false, Some _ => mk_debt (PVar (called w) :: nil) nil (match slot_of ce (held w) with Some x => x :: nil | None => nil end) (Param (called w)) :: nil
  | _, _, _ => nil end.

(** What may stay in the container, by variable. *)

Definition may_stay (w: place_of_caller) (sg: fsig) : list ident := if gives_new sg then called w :: map (fun y => fst (snd y)) (apart w) else nil.

Definition leaks_in_place (sp cl: spec) (p: program) (f: function) (sg: fsig) : finding :=
  match chosen max_iterations sp cl (pointed cl p) f sg with
  | None => Leaky (mk_leak NotFollowed None None)
  | Some w =>
      let f' := seen_function w f in
      walk (setting_of sp cl p None f' (locals (fn_vars f') empty_env) (false, may_stay w sg))
           O true (fn_body f') (nothing_owed None) stray stray (first_debts (prog_comp_env p) w sg)
  end.

(** ** Watching a run in this way *)

(** In the call that returns to [k], the place [y] in the container has a pointer to [c]. [le] has the parameters of the call. *)

Definition still_held (w: place_of_caller) (k: cont) (le: temp_env) : cont -> mem -> slot -> block -> Prop := fun K m y c =>
  K = k /\ fst y = called w /\ exists l i o, le!(called w) = Some (Vptr l i) /\ Mem.load AST.Mptr m l (Ptrofs.unsigned (Ptrofs.add i (Ptrofs.repr (snd y)))) = Some (Vptr c o).

(** Steps of the monitor, along the control flow, with the few values that [told] is about. *)

Inductive watched (kn: cont -> mem -> slot -> block -> Prop) (sp: spec) (ge: genv) : mstate -> mstate -> Prop :=
  | watched_refl: forall ms, watched kn sp ge ms ms
  | watched_step: forall s g L s1 g1 L1 ms, told False kn ge s s1 -> ghost_step ge sp g s L = Ok (g1, L1) ->
      watched kn sp ge (s1, g1, L1) ms -> watched kn sp ge (s, g, L) ms.

Lemma watched_trans: forall kn sp ge a b c, watched kn sp ge a b -> watched kn sp ge b c -> watched kn sp ge a c.
Proof. induction 1; auto. intros. econstructor; eauto. Qed.

Section SEEN.

Variable Base: cont.             (**r what comes after the call *)
Hypothesis BASE: is_call_cont Base.
Variable w: place_of_caller.
Variable f: function.
Variable le1: temp_env.          (**r the parameters *)
Hypothesis NEW: forall a i, piece (called w) (apart w) a i <> Some (called w).

Local Notation b := (called w).
Local Notation f' := (seen_function w f).
Local Notation put := (placed b (apart w)).
Local Notation re := (rewritten b (apart w) (still_there w)).
Local Notation last := (finish b (apart w) (still_there w) None).

Local Notation kn := (still_held w Base le1).

Definition with_place (e: env) : env := locals (map snd (apart w) ++ (b, struct w) :: nil) e.

(** What is left of the function itself, and what is left while it calls another one. *)

Inductive rest : cont -> cont -> Prop :=
  | rest_end: rest Base (Kseq last Base)
  | rest_seq: forall s k k', rest k k' -> rest (Kseq s k) (Kseq (re s) k')
  | rest_loop1: forall s1 s2 k k', rest k k' -> rest (Kloop1 s1 s2 k) (Kloop1 (re s1) (re s2) k')
  | rest_loop2: forall s1 s2 k k', rest k k' -> rest (Kloop2 s1 s2 k) (Kloop2 (re s1) (re s2) k')
  | rest_switch: forall k k', rest k k' -> rest (Kswitch k) (Kswitch k').

Inductive above : cont -> cont -> Prop :=
  | above_first: forall o e le k k', rest k k' -> above (Kcall o f e le k) (Kcall o f' (with_place e) le k')
  | above_call: forall o g e le k k', above k k' -> above (Kcall o g e le k) (Kcall o g e le k')
  | above_seq: forall s k k', above k k' -> above (Kseq s k) (Kseq s k')
  | above_loop1: forall s1 s2 k k', above k k' -> above (Kloop1 s1 s2 k) (Kloop1 s1 s2 k')
  | above_loop2: forall s1 s2 k k', above k k' -> above (Kloop2 s1 s2 k) (Kloop2 s1 s2 k')
  | above_switch: forall k k', above k k' -> above (Kswitch k) (Kswitch k').

Inductive seen_as : state -> state -> Prop :=
  | seen_here: forall s k k' e le m, rest k k' -> seen_as (State f s k e le m) (State f' (re s) k' (with_place e) le m)
  | seen_above: forall g s k k' e le m, above k k' -> seen_as (State g s k e le m) (State g s k' e le m)
  | seen_call: forall fd vl k k' m, above k k' -> seen_as (Callstate fd vl k m) (Callstate fd vl k' m)
  | seen_return: forall v k k' m, above k k' -> seen_as (Returnstate v k m) (Returnstate v k' m)
  | seen_done: forall v v' m, seen_as (Returnstate v Base m) (Returnstate v' Base m).

(** *** Continuations *)

Lemma rest_call_cont: forall k k', rest k k' -> call_cont k = Base /\ call_cont k' = Base.
Proof using BASE. induction 1; simpl; auto using call_cont_id. Qed.

Lemma above_call_cont: forall k k', above k k' -> above (call_cont k) (call_cont k').
Proof using. induction 1; simpl; auto; constructor; auto. Qed.

Lemma above_is_call: forall k k', above k k' -> is_call_cont k -> is_call_cont k'.
Proof using. destruct 1; simpl; auto. Qed.

Fixpoint depth (k: cont) : nat :=
  match k with Kstop => O | Kseq _ k | Kloop1 _ _ k | Kloop2 _ _ k | Kswitch k | Kcall _ _ _ _ k => S (depth k) end.

Lemma rest_deeper: forall k k', rest k k' -> (depth Base < depth k')%nat.
Proof using. induction 1; simpl; lia. Qed.

Lemma above_deeper: forall k k', above k k' -> (depth Base < depth k')%nat.
Proof using. induction 1; simpl; try lia. match goal with X: rest _ _ |- _ => apply rest_deeper in X end. lia. Qed.

Lemma above_not_base: forall k k', above k k' -> k' <> Base.
Proof using. intros * A E. apply above_deeper in A. rewrite E in A. lia. Qed.

Lemma above_real: forall k k', above k k' -> k <> Base.
Proof using.
  assert (R: forall k k', rest k k' -> (depth Base <= depth k)%nat) by (induction 1; simpl; lia).
  assert (A: forall k k', above k k' -> (depth Base < depth k)%nat).
  { induction 1; simpl; try lia. match goal with X: rest _ _ |- _ => apply R in X end. lia. }
  intros * X E. apply A in X. rewrite E in X. lia.
Qed.

(** The same label is found, or no label. *)

Definition both (R: statement -> statement) (S: cont -> cont -> Prop) (o o': option (statement * cont)) : Prop :=
  match o, o' with
  | Some (s, k), Some (s', k') => s' = R s /\ S k k'
  | None, None => True
  | _, _ => False end.

Lemma find_label_above: forall lbl s k k', above k k' ->
  both (fun s => s) above (find_label lbl s k) (find_label lbl s k')
with find_label_above_cases: forall lbl sl k k', above k k' ->
  both (fun s => s) above (find_label_ls lbl sl k) (find_label_ls lbl sl k').
Proof using.
- destruct s; intros k k' A; simpl; auto.
  + pose proof (find_label_above lbl s1 _ _ (above_seq s2 _ _ A)) as X. pose proof (find_label_above lbl s2 _ _ A).
    destruct (find_label lbl s1 (Kseq s2 k)) as [[? ?] | ], (find_label lbl s1 (Kseq s2 k')) as [[? ?] | ]; simpl in X; auto; contradiction.
  + pose proof (find_label_above lbl s1 _ _ A) as X. pose proof (find_label_above lbl s2 _ _ A).
    destruct (find_label lbl s1 k) as [[? ?] | ], (find_label lbl s1 k') as [[? ?] | ]; simpl in X; auto; contradiction.
  + pose proof (find_label_above lbl s1 _ _ (above_loop1 s1 s2 _ _ A)) as X.
    pose proof (find_label_above lbl s2 _ _ (above_loop2 s1 s2 _ _ A)).
    destruct (find_label lbl s1 (Kloop1 s1 s2 k)) as [[? ?] | ], (find_label lbl s1 (Kloop1 s1 s2 k')) as [[? ?] | ]; simpl in X; auto; contradiction.
  + apply find_label_above_cases. constructor. exact A.
  + destruct (ident_eq lbl l); [simpl; auto | apply find_label_above; exact A].
- destruct sl as [ | o s sl]; intros k k' A; simpl; auto.
  pose proof (find_label_above lbl s _ _ (above_seq (seq_of_labeled_statement sl) _ _ A)) as X.
  pose proof (find_label_above_cases lbl sl _ _ A).
  destruct (find_label lbl s (Kseq (seq_of_labeled_statement sl) k)) as [[? ?] | ],
           (find_label lbl s (Kseq (seq_of_labeled_statement sl) k')) as [[? ?] | ]; simpl in X; auto; contradiction.
Qed.

Lemma rewritten_seq: forall sl,
  seq_of_labeled_statement (rewritten_cases b (apart w) (still_there w) sl) = re (seq_of_labeled_statement sl).
Proof using. induction sl; simpl; congruence. Qed.

Lemma no_label: forall lbl k, find_label lbl (still_there w) k = None.
Proof using.
  intros lbl. unfold still_there. destruct (also w) as [ | x0 l0]; [reflexivity | ].
  assert (X: forall k, find_label lbl (use_of (snd x0)) k = None) by reflexivity.
  revert X. generalize (use_of (snd x0)). induction l0 as [ | x l IH]; intros s X k; [apply X | ].
  apply (IH (Ssequence s (use_of (snd x)))). intros k0. simpl. rewrite X. reflexivity.
Qed.

Lemma find_label_rest: forall lbl s k k', rest k k' ->
  both re rest (find_label lbl s k) (find_label lbl (re s) k')
with find_label_rest_cases: forall lbl sl k k', rest k k' ->
  both re rest (find_label_ls lbl sl k) (find_label_ls lbl (rewritten_cases b (apart w) (still_there w) sl) k').
Proof using.
- destruct s; intros k k' A; simpl; try (rewrite no_label); auto.
  + pose proof (find_label_rest lbl s1 _ _ (rest_seq s2 _ _ A)) as X. pose proof (find_label_rest lbl s2 _ _ A).
    destruct (find_label lbl s1 (Kseq s2 k)) as [[? ?] | ], (find_label lbl (re s1) (Kseq (re s2) k')) as [[? ?] | ]; simpl in X; auto; contradiction.
  + pose proof (find_label_rest lbl s1 _ _ A) as X. pose proof (find_label_rest lbl s2 _ _ A).
    destruct (find_label lbl s1 k) as [[? ?] | ], (find_label lbl (re s1) k') as [[? ?] | ]; simpl in X; auto; contradiction.
  + pose proof (find_label_rest lbl s1 _ _ (rest_loop1 s1 s2 _ _ A)) as X.
    pose proof (find_label_rest lbl s2 _ _ (rest_loop2 s1 s2 _ _ A)).
    destruct (find_label lbl s1 (Kloop1 s1 s2 k)) as [[? ?] | ], (find_label lbl (re s1) (Kloop1 (re s1) (re s2) k')) as [[? ?] | ]; simpl in X; auto; contradiction.
  + apply find_label_rest_cases. constructor. exact A.
  + destruct (ident_eq lbl l); [simpl; auto | apply find_label_rest; exact A].
- destruct sl as [ | o s sl]; intros k k' A; simpl; auto.
  pose proof (find_label_rest lbl s _ _ (rest_seq (seq_of_labeled_statement sl) _ _ A)) as X. rewrite <- rewritten_seq in X.
  pose proof (find_label_rest_cases lbl sl _ _ A).
  destruct (find_label lbl s (Kseq (seq_of_labeled_statement sl) k)) as [[? ?] | ],
           (find_label lbl (re s) (Kseq (seq_of_labeled_statement (rewritten_cases b (apart w) (still_there w) sl)) k')) as [[? ?] | ]; simpl in X; auto; contradiction.
Qed.

Lemma select_rewritten: forall z sl,
  select_switch z (rewritten_cases b (apart w) (still_there w) sl) = rewritten_cases b (apart w) (still_there w) (select_switch z sl).
Proof using.
  intros z sl. unfold select_switch.
  assert (C: select_switch_case z (rewritten_cases b (apart w) (still_there w) sl)
             = option_map (rewritten_cases b (apart w) (still_there w)) (select_switch_case z sl)).
  { induction sl as [ | [ | ] ? ? IH]; simpl; auto. destruct (zeq _ _); auto. }
  rewrite C. destruct (select_switch_case z sl); simpl; auto.
  induction sl as [ | [ | ] ? ? IH]; simpl; auto. apply IH. simpl in C. destruct (zeq _ _); [discriminate | exact C].
Qed.

Lemma put_field: forall a i t, put (Efield a i t) = match piece b (apart w) a i with Some v => Evar v t | None => Efield (put a) i t end.
Proof using. reflexivity. Qed.

Lemma typeof_placed: forall a, typeof (put a) = typeof a.
Proof using.
  destruct a; simpl; auto.
- destruct (peq i b); auto. destruct t; auto.
- destruct a; simpl; auto. destruct (peq i b); auto.
- destruct (piece _ _ _ _); auto.
Qed.

Lemma locals_other: forall l e i, (locals l e)!i = None -> e!i = None /\ ~ In i (map fst l).
Proof using.
  induction l as [ | [x t] l IH]; simpl; intros e i N; [auto | ]. apply IH in N. destruct N as [N1 N2]. rewrite PTree.gsspec in N1.
  destruct (peq i x) as [ | NE]; [discriminate N1 | ]. split; [exact N1 | ]. intros [E | E]; [congruence | auto].
Qed.

Lemma piece_in: forall a i v, piece b (apart w) a i = Some v -> In v (map fst (map snd (apart w))).
Proof using.
  unfold piece; intros a i v P. destruct a; try discriminate P. destruct a; try discriminate P. destruct (peq _ _); [ | discriminate P].
  destruct (find _ _) as [[x [v1 t1]] | ] eqn:F; [ | discriminate P]. inv P. apply find_some in F. destruct F as [F _].
  rewrite map_map. apply in_map_iff. exists (x, (v, t1)). auto.
Qed.

Lemma names_placed: forall ge e a vf, Outline.names ge e a vf -> Outline.names ge (with_place e) (put a) vf.
Proof using.
  intros * N i l t c E L. unfold with_place in L. apply locals_other in L. destruct L as [L NI]. rewrite map_app, in_app_iff in NI.
  apply (N i l t c); auto. destruct a; try rewrite put_field in E; simpl in E; try discriminate; auto.
- destruct (peq i0 b); [destruct t0 | ]; discriminate.
- destruct a; try discriminate. destruct (peq i0 b); [inv E; exfalso; apply NI; right; left; reflexivity | discriminate].
- destruct (piece _ _ _ _) eqn:P; [ | discriminate E]. inv E. apply piece_in in P. exfalso. apply NI. left. exact P.
Qed.

(** What a step says about values is the same for the other expression. *)

Lemma exact_placed: forall a q, exact (put a) = Some q -> exact a = Some q.
Proof using.
  induction a; simpl; intros q X; try discriminate; auto.
- destruct (peq i b); [destruct t; try discriminate; exact X | exact X].
- destruct a; try discriminate. destruct (peq i b); discriminate.
- destruct t; try discriminate. auto.
- destruct (piece _ _ _ _); discriminate.
Qed.

Lemma null_placed: forall a, is_null (put a) = is_null a.
Proof using.
  induction a; simpl; auto.
- destruct (peq i b); auto. destruct t; auto.
- destruct a; auto. destruct (peq i b); auto.
- destruct t; auto.
- destruct (piece _ _ _ _); auto.
Qed.

Lemma null_if_placed: forall a x q, null_if x (put a) = Some q -> null_if x a = Some q.
Proof using.
  assert (SIDE: forall a1 a2 q, null_side (put a1) (put a2) = Some q -> null_side a1 a2 = Some q).
  { unfold null_side; intros * X. rewrite typeof_placed, null_placed in X. destruct (_ && _); [apply exact_placed; exact X | discriminate]. }
  assert (NONE: forall a1 a2, null_side a1 a2 = None -> null_side (put a1) (put a2) = None).
  { intros a1 a2 X. destruct (null_side (put a1) (put a2)) as [q | ] eqn:Y; auto. apply SIDE in Y. congruence. }
  assert (EN: forall a q, exact a = Some q -> is_null a = false).
  { induction a; simpl; intros q X; try discriminate; auto. destruct t; try discriminate; eauto. }
  assert (TEST: forall a1 a2 q, null_test (put a1) (put a2) = Some q -> null_test a1 a2 = Some q).
  { unfold null_test; intros * X. destruct (null_side (put a1) (put a2)) as [q1 | ] eqn:Y; [inv X; rewrite (SIDE _ _ _ Y); reflexivity | ].
    apply SIDE in X. destruct (null_side a1 a2) as [q2 | ] eqn:Z; [ | exact X]. exfalso. clear - X Z EN. unfold null_side in *.
    destruct (is_pointer (typeof a1) && is_null a2) eqn:P1; [ | discriminate]. destruct (is_pointer (typeof a2) && is_null a1) eqn:P2; [ | discriminate].
    apply andb_true_iff in P2. destruct P2 as [_ P2]. rewrite (EN _ _ Z) in P2. discriminate. }
  clear NONE.
  assert (PLAIN: forall a (x: bool) q, (if x then None else exact (put a)) = Some q -> (if x then None else exact a) = Some q).
  { intros a x q X. destruct x; [discriminate | apply exact_placed; exact X]. }
  induction a; intros x q X; try (rewrite put_field in X; destruct (piece _ _ _ _) eqn:PI; [simpl in X; destruct x; discriminate X | ]; apply (PLAIN (Efield a i t) x q); rewrite put_field, PI; exact X);
    try (apply (PLAIN _ x q); exact X).
- simpl in X. apply (PLAIN (Etempvar i t) x q). simpl. destruct (peq i b); [ | exact X]. destruct t; exact X.
- simpl in X. apply (PLAIN (Ederef a t) x q). simpl. destruct a; try exact X. destruct (peq i b); exact X.
- destruct u; try (apply (PLAIN _ x q); exact X). simpl in *. auto.
- match goal with op: binary_operation |- _ => destruct op end; try (apply (PLAIN _ x q); exact X); simpl in *; destruct x; try discriminate; apply TEST; exact X.
Qed.

Lemma copies_placed: forall le a v, copies le a v -> copies le (put a) v.
Proof using. intros le a v C q x o X. apply C, exact_placed; exact X. Qed.

Lemma takes_placed: forall le al tys vl, takes (copies le) al tys vl -> takes (copies le) (map put al) tys vl.
Proof using. induction 1; simpl; constructor; auto using copies_placed. Qed.


(** *** Steps *)

(** One or more steps of the other run. *)

Inductive more (ge: genv) : state -> state -> Prop :=
  | more_one: forall s s1, told False kn ge s s1 -> more ge s s1
  | more_then: forall s s1 s2, told False kn ge s s1 -> (forall v m, s1 <> Returnstate v Base m) -> more ge s1 s2 -> more ge s s2.

Lemma more_trans: forall ge a s c, more ge a s -> (forall v m, s <> Returnstate v Base m) -> more ge s c -> more ge a c.
Proof using. induction 1; intros NB M; [eapply more_then; eauto | eapply more_then; [eassumption | assumption | auto]]. Qed.

Lemma just_told: forall ge s1 s2, outline ge s1 s2 -> told_values s1 s2 -> told_way False kn ge s1 s2 -> told False kn ge s1 s2.
Proof using. intros; split; [assumption | split; [assumption | split; [assumption | contradiction]]]. Qed.

Lemma uses_end: forall ge k e le m, call_cont k = Base ->
  more ge (State f' (still_there w) k e le m) (State f' Sskip k e le m).
Proof using.
  intros ge k e le m. unfold still_there.
  assert (ONE: forall h k, more ge (State f' (use_of h) k e le m) (State f' Sskip k e le m)).
  { intros h k0. apply more_one. apply just_told; [apply (out_if ge f' _ Sskip Sskip _ e le m false) | exact I | ].
    exists false. split; auto. split; [intros id b1 o X; discriminate X | split; [contradiction | intros y c X; discriminate X]]. }
  destruct (also w) as [ | x0 l0]; [intros; apply ONE | ].
  pose proof (ONE (snd x0)) as X. revert X k. generalize (use_of (snd x0)). induction l0 as [ | x l IH]; intros s X k CC; [apply X | ].
  apply (IH (Ssequence s (use_of (snd x)))); [ | exact CC]. intros k0.
  eapply more_then; [apply just_told; [apply out_seq | exact I | exact I] | discriminate | ].
  eapply more_trans; [apply X | discriminate | ].
  eapply more_then; [apply just_told; [apply out_skip_seq | exact I | exact I] | discriminate | ]. apply ONE.
Qed.

Lemma ending_steps: forall ge oa k' e le m v m', call_cont k' = Base ->
  match oa with None => v = Vundef | Some a => is_pointer (fn_return f) = true -> copies le a v end ->
  more ge (State f' (finish b (apart w) (still_there w) oa) k' e le m) (Returnstate v Base m').
Proof using.
  intros * CC V. unfold finish.
  eapply more_then; [apply just_told; [apply out_seq | exact I | exact I] | discriminate | ].
  eapply more_trans; [apply uses_end; exact CC | discriminate | ].
  eapply more_then; [apply just_told; [apply out_skip_seq | exact I | exact I] | discriminate | ].
  apply more_one. rewrite <- CC. destruct oa; simpl.
- apply just_told; [constructor | | exact I]. simpl. intros PT. apply copies_placed. auto.
- rewrite V. apply just_told; [constructor | exact I | exact I].
Qed.

Ltac left_of RS := inv RS;
  try (exfalso; pose proof BASE as NC; match goal with E: Base = _ |- _ => rewrite E in NC end; contradiction).

Ltac facts := solve [exact I | match goal with VAL: _ |- told_values _ _ => exact VAL end
  | match goal with X: _ \/ _ |- _ => destruct X; subst; exact I end
  | match goal with VAL: exists v, _ /\ copies _ _ _ |- _ => destruct VAL as (? & ? & ?); eexists; split; [eassumption | apply copies_placed; assumption] end
  | match goal with VAL: exists tys ty cc tl, _ |- _ =>
      destruct VAL as (? & ? & ? & ? & CF & CT & TK); simpl; rewrite ?typeof_placed; do 4 eexists; split; [exact CF | split; [exact CT | first [exact TK | apply takes_placed; exact TK]]] end
  | match goal with VAL: _ -> copies _ _ _ |- _ => simpl; intros; apply copies_placed; auto end
  ].

(** *** What the function does not change *)

(** The parameter stays the same during the call, see [unchanged]. *)

Inductive own_rest : cont -> Prop :=
  | own_end: own_rest Base
  | own_seq: forall s k, unchanged b s = true -> own_rest k -> own_rest (Kseq s k)
  | own_loop1: forall s1 s2 k, unchanged b s1 = true -> unchanged b s2 = true -> own_rest k -> own_rest (Kloop1 s1 s2 k)
  | own_loop2: forall s1 s2 k, unchanged b s1 = true -> unchanged b s2 = true -> own_rest k -> own_rest (Kloop2 s1 s2 k)
  | own_switch: forall k, own_rest k -> own_rest (Kswitch k).

Inductive own_above : cont -> Prop :=
  | own_first: forall o e le k, other b o = true -> le!b = le1!b -> own_rest k -> own_above (Kcall o f e le k)
  | own_call: forall o g e le k, own_above k -> own_above (Kcall o g e le k)
  | own_above_seq: forall s k, own_above k -> own_above (Kseq s k)
  | own_above_loop1: forall s1 s2 k, own_above k -> own_above (Kloop1 s1 s2 k)
  | own_above_loop2: forall s1 s2 k, own_above k -> own_above (Kloop2 s1 s2 k)
  | own_above_switch: forall k, own_above k -> own_above (Kswitch k).

Inductive kept : state -> Prop :=
  | kept_here: forall s k e le m, unchanged b s = true -> le!b = le1!b -> own_rest k -> kept (State f s k e le m)
  | kept_above: forall g s k e le m, own_above k -> kept (State g s k e le m)
  | kept_call: forall fd vl k m, own_above k -> kept (Callstate fd vl k m)
  | kept_return: forall v k m, own_above k -> kept (Returnstate v k m)
  | kept_done: forall v m, kept (Returnstate v Base m).

Lemma own_rest_end: forall k, own_rest k -> call_cont k = Base.
Proof using BASE. induction 1; simpl; auto using call_cont_id. Qed.

Lemma own_above_end: forall k, own_above k -> own_above (call_cont k) /\ call_cont k <> Base.
Proof using.
  assert (R: forall k, own_rest k -> (depth Base <= depth k)%nat) by (induction 1; simpl; lia).
  assert (A: forall k, own_above k -> (depth Base < depth k)%nat).
  { induction 1; simpl; try lia. match goal with X: own_rest _ |- _ => apply R in X end. lia. }
  assert (C: forall k, own_above k -> own_above (call_cont k)) by (induction 1; simpl; auto; constructor; auto).
  intros k X. split; auto. intros E. apply C, A in X. rewrite E in X. lia.
Qed.

Lemma unchanged_seq: forall sl, unchanged_cases b sl = true -> unchanged b (seq_of_labeled_statement sl) = true.
Proof using. induction sl; simpl; intros U; auto. apply andb_true_iff in U. destruct U as [U1 U2]. rewrite U1. simpl. auto. Qed.

Lemma unchanged_select: forall z sl, unchanged_cases b sl = true -> unchanged_cases b (select_switch z sl) = true.
Proof using.
  intros z sl U. unfold select_switch.
  assert (C: forall sl sl', unchanged_cases b sl = true -> select_switch_case z sl = Some sl' -> unchanged_cases b sl' = true).
  { induction sl0 as [ | [ | ] ? ? IH]; simpl; intros sl' U0 E; try discriminate; pose proof U0 as U1; apply andb_true_iff in U1; destruct U1 as [_ U1]; eauto.
    destruct (zeq _ _); [inv E; exact U0 | eauto]. }
  destruct (select_switch_case z sl) eqn:E; [eauto | ]. clear C E.
  induction sl as [ | [ | ] ? ? IH]; simpl in *; auto. apply andb_true_iff in U. tauto.
Qed.

Lemma find_label_own: forall lbl s k s' k', own_rest k -> unchanged b s = true -> find_label lbl s k = Some (s', k') -> unchanged b s' = true /\ own_rest k'
with find_label_own_cases: forall lbl sl k s' k', own_rest k -> unchanged_cases b sl = true -> find_label_ls lbl sl k = Some (s', k') -> unchanged b s' = true /\ own_rest k'.
Proof using.
- destruct s; intros k s' k' O U E; simpl in U, E; try discriminate.
  + apply andb_true_iff in U. destruct U as [U1 U2].
    destruct (find_label lbl s1 (Kseq s2 k)) as [[? ?] | ] eqn:F1; [inv E; eapply find_label_own; [ | exact U1 | exact F1]; constructor; auto | eauto].
  + apply andb_true_iff in U. destruct U as [_ U]. apply andb_true_iff in U. destruct U as [U1 U2].
    destruct (find_label lbl s1 k) as [[? ?] | ] eqn:F1; [inv E; eapply find_label_own; [exact O | exact U1 | exact F1] | eauto].
  + apply andb_true_iff in U. destruct U as [U1 U2].
    destruct (find_label lbl s1 (Kloop1 s1 s2 k)) as [[? ?] | ] eqn:F1; [inv E; eapply find_label_own; [ | exact U1 | exact F1]; constructor; auto | ].
    eapply find_label_own; [ | exact U2 | exact E]; constructor; auto.
  + apply andb_true_iff in U. destruct U as [_ U]. eapply find_label_own_cases; [ | exact U | exact E]. constructor; auto.
  + destruct (ident_eq lbl l); [inv E; auto | eauto].
- destruct sl as [ | o s sl]; intros k s' k' O U E; simpl in U, E; try discriminate.
  apply andb_true_iff in U. destruct U as [U1 U2].
  destruct (find_label lbl s (Kseq (seq_of_labeled_statement sl) k)) as [[? ?] | ] eqn:F1;
    [inv E; eapply find_label_own; [ | exact U1 | exact F1]; constructor; auto using unchanged_seq | eauto].
Qed.

Lemma find_label_over: forall lbl s k s' k', own_above k -> find_label lbl s k = Some (s', k') -> own_above k'
with find_label_over_cases: forall lbl sl k s' k', own_above k -> find_label_ls lbl sl k = Some (s', k') -> own_above k'.
Proof using.
- destruct s; intros k s' k' O E; simpl in E; try discriminate.
  + destruct (find_label lbl s1 (Kseq s2 k)) as [[? ?] | ] eqn:F1; [inv E; eapply find_label_over; [ | exact F1]; constructor; auto | eauto].
  + destruct (find_label lbl s1 k) as [[? ?] | ] eqn:F1; [inv E; eapply find_label_over; [exact O | exact F1] | eauto].
  + destruct (find_label lbl s1 (Kloop1 s1 s2 k)) as [[? ?] | ] eqn:F1; [inv E; eapply find_label_over; [ | exact F1]; constructor; auto | ].
    eapply find_label_over; [ | exact E]; constructor; auto.
  + eapply find_label_over_cases; [ | exact E]. constructor; auto.
  + destruct (ident_eq lbl l); [inv E; auto | eauto].
- destruct sl as [ | o s sl]; intros k s' k' O E; simpl in E; try discriminate.
  destruct (find_label lbl s (Kseq (seq_of_labeled_statement sl) k)) as [[? ?] | ] eqn:F1;
    [inv E; eapply find_label_over; [ | exact F1]; constructor; auto | eauto].
Qed.

Lemma set_other: forall o v le, other b o = true -> (set_opttemp o v le)!b = le!b.
Proof using. intros [x | ] v le O; simpl in *; auto. apply negb_true_iff, Pos.eqb_neq in O. apply PTree.gso. congruence. Qed.

Hypothesis UN: unchanged b (fn_body f) = true.

Lemma kept_step: forall ge s t s1, kept s -> loose_step ge s t s1 -> (forall v m, s <> Returnstate v Base m) -> kept s1.
Proof using BASE UN.
  intros * KE ST NB. inv KE.
- match goal with X: own_rest _ |- _ => rename X into OW end. match goal with X: unchanged _ _ = true |- _ => rename X into U end.
  inv_loose ST; simpl in U; rewrite ?andb_true_iff in U; repeat match goal with X: _ /\ _ |- _ => destruct X end;
  try (left_of OW; constructor; simpl; auto; constructor; auto; fail).
  + constructor; auto. change (PTree.set id v le) with (set_opttemp (Some id) v le). rewrite set_other; auto.
  + constructor. constructor; auto.
  + constructor; simpl; auto. rewrite set_other; auto.
  + constructor; auto. constructor; auto.
  + constructor; auto. match goal with |- context [if ?x then _ else _] => destruct x; auto end.
  + constructor; auto. constructor; auto.
  + left_of OW. constructor; auto. simpl. apply andb_true_iff. auto.
  + rewrite (own_rest_end _ OW). apply kept_done.
  + rewrite (own_rest_end _ OW). apply kept_done.
  + assert (k = Base) as -> by (inv OW; try contradiction; auto). apply kept_done.
  + constructor; auto; [ | constructor; auto]. apply unchanged_seq, unchanged_select. assumption.
  + rewrite (own_rest_end _ OW) in *. match goal with X: find_label _ _ _ = _ |- _ => apply find_label_own in X; [ | constructor | exact UN]; destruct X end. constructor; auto.
- match goal with X: own_above _ |- _ => rename X into OW end.
  inv_loose ST; try (constructor; auto; constructor; auto; fail); try (inv OW; constructor; auto; constructor; auto; fail).
  + constructor. apply own_above_end. exact OW.
  + constructor. apply own_above_end. exact OW.
  + match goal with X: find_label _ _ _ = _ |- _ => rename X into FL end. destruct (own_above_end _ OW) as [O1 _].
    apply kept_above. clear - FL O1. revert FL. generalize (fn_body g). intros s0 FL. eapply find_label_over; eauto.
- inv_loose ST; constructor; auto.
- match goal with X: own_above _ |- _ => rename X into OW end. inv_loose ST. inv OW; [constructor; auto; rewrite set_other; auto | apply kept_above; auto].
- exfalso. eapply NB; reflexivity.
Qed.

(** What [b->data] is, in the function itself. *)

Lemma put_variable: forall ce a t d ex, path ce (put a) = Some (Evar b t, d, ex) -> unnamed b a = true ->
  (exists t1 t2, a = Ederef (Etempvar b t1) t2 /\ d = 0) \/ exists a1 f ty, a = Efield a1 f ty.
Proof using.
  intros * P U. destruct a; try discriminate P; [ | | | eauto].
- simpl in P, U. destruct (root_ok _ _); inv P. rewrite Pos.eqb_refl in U. discriminate U.
- simpl in P. destruct (peq i b); [destruct t0 | ]; discriminate P.
- assert (X: put (Ederef a t0) = Ederef (put a) t0 \/ exists t1, a = Etempvar b t1 /\ put (Ederef a t0) = Evar b t0).
  { destruct a; simpl; auto. destruct (peq i b) as [-> | ]; eauto. }
  destruct X as [X | (t1 & -> & X)]; rewrite X in P; simpl in P; destruct (root_ok _ _); inv P. left. eauto.
Qed.

Lemma placed_evaluated: forall ge e le m l i, le!b = Some (Vptr l i) ->
  forall a loc ofs bf, eval_lvalue ge e le m a loc ofs bf ->
  forall t d ex, path (genv_cenv ge) (put a) = Some (Evar b t, d, ex) -> unnamed b a = true ->
  loc = l /\ bf = Full /\ ofs = Ptrofs.add i (Ptrofs.repr d).
Proof using NEW.
  intros * LE. induction a; intros loc ofs bf LV tb d ex P U; try (destruct (put_variable _ _ _ _ _ P U) as [(t1 & t2 & X & _) | (z1 & f1 & ty1 & X)]; discriminate X).
- destruct (put_variable _ _ _ _ _ P U) as [(t1 & t2 & X & ->) | (z1 & f1 & ty1 & X)]; [ | discriminate X]. inv X.
  inv LV. match goal with Z: eval_expr _ _ _ _ (Etempvar _ _) _ |- _ => inv Z; [ | match goal with Q: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Q end] end.
  match goal with Z: le!b = Some (Vptr ?l1 ?o1) |- _ => rewrite LE in Z; injection Z as <- <- end.
  split; [reflexivity | ]. split; [reflexivity | ]. symmetry. apply Ptrofs.add_zero.
- rewrite put_field in P. destruct (piece b (apart w) a i0) as [v0 | ] eqn:PI.
  { simpl in P. destruct (root_ok _ _); inv P. exfalso. eapply NEW; exact PI. }
  simpl in P, U. rewrite typeof_placed in P.
  destruct (path (genv_cenv ge) (put a)) as [[[r1 d1] ex1] | ] eqn:PA; [ | discriminate P].
  assert (AM: access_mode (typeof a) = By_copy) by (inv LV; match goal with Z: typeof a = _ |- _ => rewrite Z end; reflexivity).
  assert (ADD: forall d', Ptrofs.add (Ptrofs.add i (Ptrofs.repr d1)) (Ptrofs.repr d') = Ptrofs.add i (Ptrofs.repr (d1 + d'))).
  { intros. rewrite Ptrofs.add_assoc. f_equal. unfold Ptrofs.add. apply Ptrofs.eqm_samerepr. apply Ptrofs.eqm_add; apply Ptrofs.eqm_sym, Ptrofs.eqm_unsigned_repr. }
  assert (IN: forall l1 o1, eval_expr ge e le m a (Vptr l1 o1) -> r1 = Evar b tb -> l1 = l /\ o1 = Ptrofs.add i (Ptrofs.repr d1)).
  { intros l1 o1 EV ->. assert (NT: exists bf1, eval_lvalue ge e le m a l1 o1 bf1).
    { inv EV; try (destruct (put_variable _ _ _ _ _ PA U) as [(t1 & t2 & X & _) | (z1 & f1 & ty1 & X)]; discriminate X);
        try (match goal with Z: deref_loc _ _ _ _ _ _ |- _ => inv Z end; try congruence; try (match goal with Z: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv Z; simpl in *; congruence end); eauto). }
    destruct NT as (bf1 & LV1). destruct (IHa _ _ _ LV1 _ _ _ eq_refl U) as (-> & _ & ->). auto. }
  inv LV; match goal with Z: typeof a = _ |- _ => rewrite Z in P end;
    match goal with Z: _ ! _ = Some _ |- _ => rewrite Z in P end;
    match goal with Z: _ = Errors.OK _ |- _ => rewrite Z in P end; destruct bf; try discriminate P;
    [destruct (field_type _ _); try discriminate P | ]; destruct (_ && _); inv P;
    match goal with Z: eval_expr _ _ _ _ a _ |- _ => destruct (IN _ _ Z eq_refl) as (-> & ->) end; rewrite ADD; auto.
Qed.

Lemma first_kept: forall ge e le m l i c o d, le!b = Some (Vptr l i) -> Mem.load AST.Mptr m l (Ptrofs.unsigned (Ptrofs.add i (Ptrofs.repr d))) = Some (Vptr c o) ->
  forall a v, eval_expr ge e le m a v -> unnamed b a = true -> slot_of (genv_cenv ge) (put a) = Some (b, d) -> v = Vptr c o.
Proof using NEW.
  intros * LE LO.
  assert (PLAIN: forall a v, eval_expr ge e le m a v -> unnamed b a = true ->
    (if is_pointer (typeof (put a)) then place_in_variable (genv_cenv ge) (put a) else None) = Some (b, d) -> v = Vptr c o).
  { intros a v EV U F. rewrite typeof_placed in F. destruct (is_pointer (typeof a)) eqn:PT; [ | discriminate F]. unfold place_in_variable in F.
    destruct (path (genv_cenv ge) (put a)) as [[[r d1] ex] | ] eqn:PA; [ | discriminate F]. destruct r; try discriminate F. inv F.
    assert (X: exists loc ofs bf, eval_lvalue ge e le m a loc ofs bf /\ deref_loc (typeof a) m loc ofs bf v).
    { destruct (put_variable _ _ _ _ _ PA U) as [(t1 & t2 & -> & _) | (a1 & f1 & ty1 & ->)]; inv EV; try (do 3 eexists; split; eassumption). }
    destruct X as (loc & ofs & bf & LV & DL). destruct (placed_evaluated _ _ _ _ _ _ LE _ _ _ _ LV _ _ _ PA U) as (-> & -> & ->).
    destruct (typeof a); try discriminate PT. inv DL; try discriminate.
    match goal with Z: access_mode _ = _ |- _ => inv Z end.
    match goal with Z: Mem.loadv _ _ _ = _ |- _ => apply Provenance.loadv_load in Z; congruence end. }
  induction a; intros v EV U F;
    try (rewrite put_field in F; destruct (piece _ _ _ _) eqn:PI; (eapply PLAIN; [exact EV | exact U | rewrite put_field, PI; exact F]));
    try (eapply PLAIN; [exact EV | exact U | exact F]).
- simpl in F. destruct (peq i0 b) as [-> | ]; [ | eapply (PLAIN (Etempvar i0 t)); [exact EV | exact U | simpl; destruct (peq i0 b); [contradiction | exact F]]].
  destruct t; simpl in F; try discriminate F; unfold place_in_variable in F; discriminate F.
- eapply PLAIN; [exact EV | exact U | ]. simpl in F |- *. destruct a; try exact F. destruct (peq i0 b); exact F.
- destruct t; try (eapply PLAIN; [exact EV | exact U | exact F]).
  simpl in F, U. inv EV; [ | match goal with Z: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Z end].
  match goal with Z: eval_expr _ _ _ _ a _ |- _ => rewrite (IHa _ Z U F) in * end.
  match goal with Z: sem_cast _ _ _ _ = _ |- _ => eapply cast_pointer; exact Z end.
Qed.

Lemma null_slot_placed: forall first a x y, null_slot first x (put a) = Some y -> null_slot (fun a => first (put a)) x a = Some y.
Proof using.
  assert (TEST: forall first a1 a2, slot_test first (put a1) (put a2) = slot_test (fun a => first (put a)) a1 a2).
  { intros. unfold slot_test. rewrite !typeof_placed, !null_placed. reflexivity. }
  assert (PLAIN: forall (first: expr -> option slot) a (x: bool) y, (if x then None else first (put a)) = Some y -> (if x then None else (fun a => first (put a)) a) = Some y) by auto.
  intros first. induction a; intros x y X;
    try (rewrite put_field in X; destruct (piece _ _ _ _) eqn:PI; (apply (PLAIN first (Efield a i t) x y); rewrite put_field, PI; exact X));
    try (apply (PLAIN first _ x y); exact X).
- simpl in X |- *. destruct (peq i b); [destruct t | ]; exact X.
- simpl in X |- *. destruct a; try exact X. destruct (peq i b); exact X.
- destruct u; try (apply (PLAIN first _ x y); exact X). simpl in *. auto.
- match goal with op: binary_operation |- _ => destruct op end; try (apply (PLAIN first _ x y); exact X); simpl in *; destruct x; try discriminate; rewrite TEST in X; exact X.
Qed.

Lemma way_kept: forall ge g a s1 s2 k e le m t s0, kept (State g (Sifthenelse a s1 s2) k e le m) -> call_cont k = Base ->
  loose_step ge (State g (Sifthenelse a s1 s2) k e le m) t s0 ->
  exists x: bool, s0 = State g (if x then s1 else s2) k e le m /\ (forall id b0 o, null_if x a = Some id -> le!id <> Some (Vptr b0 o))
    /\ (forall y c, null_slot (slot_of (genv_cenv ge)) x (put a) = Some y -> ~ kn Base m y c).
Proof using BASE UN NEW.
  intros * KE CC ST.
  assert (K: unchanged b (Sifthenelse a s1 s2) = true /\ le!b = le1!b).
  { inv KE; auto. match goal with X: own_above _ |- _ => apply own_above_end in X; tauto end. }
  destruct K as [U LB]. simpl in U. rewrite !andb_true_iff in U. destruct U as ((U & _) & _).
  inv_loose ST; try (match goal with X: _ \/ _ |- _ => destruct X; discriminate end). eexists. split; [reflexivity | ]. split; [intros; eapply null_if_absent; eauto | ].
  intros [y d] c N (_ & YB & l & i & o & LE & LO). simpl in YB, LO. subst y. apply null_slot_placed in N. rewrite <- LB in LE.
  assert (UA: forall a0 x, null_slot (fun a => slot_of (genv_cenv ge) (put a)) x a0 = Some (called w, d) -> unnamed (called w) a0 = true ->
    null_slot (fun a => if unnamed (called w) a then slot_of (genv_cenv ge) (put a) else None) x a0 = Some (called w, d)).
  { induction a0; simpl; intros x0 X Y; rewrite ?Y; auto.
    - match goal with op: unary_operation |- _ => destruct op end; rewrite ?Y; auto.
    - match goal with op: binary_operation |- _ => destruct op end; rewrite ?Y; auto; destruct x0; auto; rewrite andb_true_iff in Y; destruct Y as [Y1 Y2];
      unfold slot_test in *; rewrite Y1, Y2; exact X. }
  eapply (null_slot_absent ge e le m (called w, d) (fun a => if unnamed (called w) a then slot_of (genv_cenv ge) (put a) else None)); [ | eassumption | eassumption | apply UA; eassumption].
  intros a0 v0 EV F. destruct (unnamed (called w) a0) eqn:UN0; [ | discriminate]. right. do 2 eexists. eapply first_kept; eauto.
Qed.

Lemma seen_step: forall ge s t s1 s', seen_as s s' -> kept s -> loose_step ge s t s1 -> (forall v m, s <> Returnstate v Base m) ->
  exists s1', more ge s' s1' /\ seen_as s1 s1'.
Proof using BASE UN NEW.
  assert (ONE: forall ge s s1 s1', outline ge s s1' -> told_values s s1' -> told_way False kn ge s s1' -> seen_as s1 s1' -> exists s1', more ge s s1' /\ seen_as s1 s1').
  { intros. eexists. split; [apply more_one; split; [eassumption | split; [assumption | split; [assumption | contradiction]]] | assumption]. }
  intros * SA KE LS NB. pose proof (loose_told False _ _ _ _ LS) as ST. destruct ST as (ST & VAL & WAY & _). inv SA.
- match goal with X: rest _ _ |- _ => rename X into RS end.
  inv ST; simpl in VAL, WAY; simpl; try (eapply ONE; [solve [econstructor; eauto] | solve [facts] | solve [facts] | solve [repeat constructor; auto]]; fail).
  + eapply ONE; [eapply out_call; eauto using names_placed; rewrite typeof_placed; eassumption | solve [facts] | solve [facts] | ].
    constructor. constructor. exact RS.
  + left_of RS. eapply ONE; [apply out_skip_seq | solve [facts] | solve [facts] | constructor; auto].
  + left_of RS. eapply ONE; [apply out_continue_seq | solve [facts] | solve [facts] | apply (seen_here Scontinue); auto].
  + left_of RS. eapply ONE; [apply out_break_seq | solve [facts] | solve [facts] | apply (seen_here Sbreak); auto].
  + destruct (way_kept _ _ _ _ _ _ _ _ _ _ _ KE (proj1 (rest_call_cont _ _ RS)) LS) as (y & EQ & NN & KP). injection EQ as EQ. rewrite EQ. eexists. split.
    * apply more_one. split; [apply (out_if ge f' _ _ _ _ _ _ _ y) | split; [exact I | split; [ | contradiction]]].
      exists y. split; [reflexivity | split; [ | split; [contradiction | ]]]; [intros id b1 o X; apply null_if_placed in X; eapply NN; eassumption | ].
      rewrite (proj2 (rest_call_cont _ _ RS)). exact KP.
    * destruct y; constructor; exact RS.
  + left_of RS. eapply ONE; [ | solve [facts] | solve [facts] | apply seen_here; constructor; eassumption].
    match goal with X: _ \/ _ |- _ => destruct X; subst end; simpl; apply out_skip_or_continue_loop1; auto.
  + left_of RS. eapply ONE; [apply out_break_loop1 | solve [facts] | solve [facts] | apply (seen_here Sskip); auto].
  + left_of RS. eapply ONE; [apply out_skip_loop2 | solve [facts] | solve [facts] | apply (seen_here (Sloop _ _)); auto].
  + left_of RS. eapply ONE; [apply out_break_loop2 | solve [facts] | solve [facts] | apply (seen_here Sskip); auto].
  + destruct (rest_call_cont _ _ RS) as [C1 C2]. rewrite C1.
    eexists; split; [apply (ending_steps ge None) with (v := Vundef); auto | apply seen_done].
  + destruct (rest_call_cont _ _ RS) as [C1 C2]. rewrite C1.
    eexists; split; [apply (ending_steps ge (Some a)) with (v := v); auto | apply seen_done].
  + assert (k = Base /\ k' = Kseq last Base) as [-> ->] by (inv RS; try contradiction; auto).
    eexists; split; [ | apply seen_done].
    eapply more_then; [split; [apply out_skip_seq | split; [exact I | split; [exact I | contradiction]]] | discriminate | ].
    apply (ending_steps ge None) with (v := Vundef); auto using call_cont_id.
  + eapply ONE; [apply out_switch | solve [facts] | solve [facts] | ]. rewrite select_rewritten, rewritten_seq. constructor. constructor. auto.
  + left_of RS. eapply ONE; [ | solve [facts] | solve [facts] | apply (seen_here Sskip); eassumption].
    match goal with X: _ \/ _ |- _ => destruct X; subst end; simpl; apply out_skip_break_switch; auto.
  + left_of RS. eapply ONE; [apply out_continue_switch | solve [facts] | solve [facts] | apply (seen_here Scontinue); auto].
  + destruct (rest_call_cont _ _ RS) as [C1 C2].
    match goal with X: find_label _ _ _ = _ |- _ => rename X into FL end. rewrite C1 in FL.
    pose proof (find_label_rest lbl (fn_body f) _ _ rest_end) as X. rewrite FL in X.
    destruct (find_label lbl (re (fn_body f)) (Kseq last Base)) as [[s2 k2] | ] eqn:F2; [ | contradiction].
    destruct X as [-> X]. eapply ONE; [ | solve [facts] | solve [facts] | apply seen_here; exact X]. apply out_goto. rewrite C2. simpl. rewrite F2. reflexivity.
- match goal with X: above _ _ |- _ => rename X into AB end.
  inv ST; simpl in VAL, WAY; try (eapply ONE; [solve [econstructor; eauto] | solve [facts] | solve [facts] | solve [apply seen_above; repeat constructor; auto]]; fail);
    try (inv AB; eapply ONE; [solve [econstructor; eauto] | solve [facts] | solve [facts] | solve [apply seen_above; repeat constructor; auto]]; fail).
  + eapply ONE; [eapply out_call; eauto | solve [facts] | solve [facts] | ]. constructor. constructor. exact AB.
  + destruct WAY as (y & -> & NN & _). eapply ONE; [apply out_if | exact I | | apply seen_above; exact AB].
    exists y. split; [reflexivity | split; [exact NN | split; [contradiction | ]]]. intros z c _ (E & _).
    exact (above_not_base _ _ (above_call_cont _ _ AB) E).
  + eapply ONE; [apply out_return_0 | solve [facts] | solve [facts] | ]. constructor. apply above_call_cont. exact AB.
  + eapply ONE; [apply out_return_1 | solve [facts] | solve [facts] | ]. constructor. apply above_call_cont. exact AB.
  + eapply ONE; [apply out_skip_call; eapply above_is_call; eauto | solve [facts] | solve [facts] | constructor; exact AB].
  + match goal with X: find_label _ _ _ = _ |- _ => rename X into FL end.
    pose proof (find_label_above lbl (fn_body g) _ _ (above_call_cont _ _ AB)) as X. rewrite FL in X.
    destruct (find_label lbl (fn_body g) (call_cont k')) as [[s2 k2] | ] eqn:F2; [ | contradiction].
    destruct X as [-> X]. eapply ONE; [apply out_goto; exact F2 | solve [facts] | solve [facts] | apply seen_above; exact X].
- match goal with X: above _ _ |- _ => rename X into AB end.
  inv ST; (eapply ONE; [solve [econstructor; eauto] | solve [facts] | solve [facts] | solve [constructor; auto]]).
- match goal with X: above _ _ |- _ => rename X into AB end.
  inv ST. inv AB; (eapply ONE; [apply out_returnstate | solve [facts] | solve [facts] | ]).
  + apply (seen_here Sskip). auto.
  + apply seen_above. auto.
- exfalso. eapply NB; reflexivity.
Qed.

End SEEN.

(** ** What was seen

  As [Leaks.own_giving]: [B] maps the blocks that primitives returned as new resources, and [G] collects what was given to a trusted function that keeps it. *)

Inductive seen_giving (kn: cont -> mem -> slot -> block -> Prop) (pk: ident -> bool) (sp: spec) (ge: genv) (k: cont) (start: mstate) : mstate -> seen -> (resource -> Prop) -> Prop :=
  | seen_giving_start: seen_giving kn pk sp ge k start start unseen (fun _ => False)
  | seen_giving_step: forall s g L B G s1 g1 L1,
      seen_giving kn pk sp ge k start (s, g, L) B G -> (forall v m, s <> Returnstate v k m) ->
      told False kn ge s s1 -> ghost_step ge sp g s L = Ok (g1, L1) ->
      seen_giving kn pk sp ge k start (s1, g1, L1) (learn pk sp (s, g, L) B) (fun r => G r \/ Leaks.handed sp (s, g, L) r).

Definition seen_with (kn: cont -> mem -> slot -> block -> Prop) (pk: ident -> bool) (sp: spec) (ge: genv) (k: cont) (start: mstate) (ms: mstate) (B: seen) : Prop :=
  exists G, seen_giving kn pk sp ge k start ms B G.

Lemma seen_watched: forall kn pk sp ge k start ms B G, seen_giving kn pk sp ge k start ms B G -> watched kn sp ge start ms.
Proof. induction 1; [constructor | ]. eapply watched_trans; [eassumption | ]. eapply watched_step; eauto. constructor. Qed.

(** ** No run is seen to go wrong *)

Definition first_ghost (sg: fsig) (w: place_of_caller) : ghost := mk_ghost (Followed (fst (held_at_first w sg))) nil nil None.

(** Every run of a call of [f] can be watched in this way, until the call returns: and then the next step is not a violation, either. *)

Definition watched_in_place (sp: spec) (p: program) (f: function) (sg: fsig) : Prop :=
  exists w, In w (places_in (prog_comp_env p) f sg) /\
  forall k vargs m s, is_call_cont k -> run_to (globalenv p) k (Callstate (Internal f) vargs k m) s ->
    s = Callstate (Internal f) vargs k m \/
    exists e le m1 s' g L, function_entry2 (globalenv p) f vargs m e le m1
      /\ watched (still_held w k le) sp (globalenv p)
           (State (seen_function w f) (fn_body (seen_function w f)) k (with_place w e) le m1, first_ghost sg w, snd (held_at_first w sg))
           (s', g, L)
      /\ seen_as k w f s s'
      /\ forall v, ghost_step (globalenv p) sp g s' L <> Bad v.

Lemma locals_app: forall l1 l2 e, locals (l1 ++ l2) e = locals l2 (locals l1 e).
Proof. induction l1 as [ | [x t] l1 IH]; simpl; auto. Qed.

Lemma held_at_first_ok: forall w sg, exists rh rr,
  rel no_context rh rr (snd (held_at_first w sg)) (snd (held_at_first w sg))
  /\ erel rh (snd (held_at_first w sg)) (fst (held_at_first w sg)) (fst (held_at_first w sg)).
Proof.
  assert (NONE: exists rh rr, rel no_context rh rr ledger_init ledger_init /\ erel rh ledger_init penv_empty penv_empty).
  { do 2 eexists. split; [apply rel_init | ]. intros [i | i]; simpl; rewrite PTree.gempty; reflexivity. }
  intros. unfold held_at_first. destruct (sig_out sg) as [j | ]; [ | exact NONE].
  destruct (nth_error (sig_params sg) j) as [[] | ]; try exact NONE.
  induction (holding w) as [ | x l IH]; [exact NONE | ]. simpl. destruct IH as (rh & rr & R & E). destruct (fold_right given _ l) as [E0 L0]. simpl in R, E.
  unfold given; simpl. destruct (acquire L0) as [[h L] | v] eqn:AC; [ | exists rh, rr; auto].
  destruct (sim_acquire _ _ _ _ _ R _ _ AC) as (rh' & rr' & y & L' & AC' & R' & LA & _ & V).
  assert (y = h /\ L' = L) as [-> ->] by (split; congruence). exists rh', rr'. split; [exact R' | ]. simpl.
  apply erel_set_var; auto. eapply erel_later; eauto.
Qed.

Section WATCH.

Variable Base: cont.
Hypothesis BASE: is_call_cont Base.
Variable n: nat.
Variables (sp cl: spec).
Variable p: program.
Hypothesis CLAIMS: check_claims n sp cl p = true.

Local Notation good := (good_in Base true n sp cl p).
Local Notation ge := (globalenv p).

Lemma more_seen: forall w le pk start s s1, more Base w le ge s s1 -> let kn := still_held w Base le in forall g L B G, good (s, g, L) -> (forall v m, s <> Returnstate v Base m) ->
  seen_giving kn pk sp ge Base start (s, g, L) B G ->
  exists g1 L1 B1 G1, seen_giving kn pk sp ge Base start (s1, g1, L1) B1 G1 /\ good (s1, g1, L1).
Proof using CLAIMS.
  intros w le. set (kn := still_held w Base le).
  assert (ONE: forall s s1 g L, told False kn ge s s1 -> good (s, g, L) -> (forall v m, s <> Returnstate v Base m) ->
            exists g1 L1, ghost_step ge sp g s L = Ok (g1, L1) /\ good (s1, g1, L1)).
  { intros * ST GD NB. destruct (ghost_step ge sp g s L) as [[g1 L1] | v] eqn:GS.
    - do 2 eexists. split; eauto. destruct ST as [ST _]. eapply good_outline; eauto.
    - exfalso. eapply good_no_violation; eauto. }
  induction 1; intros kn0 * GD NB SG; subst kn0.
- destruct (ONE _ _ _ _ H GD NB) as (g1 & L1 & GS & G1). do 4 eexists. split; [eapply seen_giving_step; eauto | exact G1].
- destruct (ONE _ _ _ _ H GD NB) as (g1 & L1 & GS & G1). eapply IHmore; [exact G1 | exact H0 | ]. eapply seen_giving_step; eauto.
Qed.

Lemma seen_not_done: forall w f s s', seen_as Base w f s s' -> (forall v m, s <> Returnstate v Base m) ->
  forall v m, s' <> Returnstate v Base m.
Proof using.
  intros * SA NB v m E. subst s'. inv SA.
- match goal with X: above _ _ _ _ _ |- _ => apply above_not_base in X end. congruence.
- eapply NB; reflexivity.
Qed.

End WATCH.

(** The run of [f'] starts with this. *)

Definition start_of (w: place_of_caller) (f: function) (sg: fsig) (k: cont) (e: env) (le: temp_env) (m: mem) : mstate :=
  (State (seen_function w f) (fn_body (seen_function w f)) k (with_place w e) le m, first_ghost sg w, snd (held_at_first w sg)).

Lemma start_agrees: forall w f ge vargs m e le m1, function_entry2 ge f vargs m e le m1 ->
  agree (locals (fn_vars (seen_function w f)) empty_env) (with_place w e).
Proof.
  intros * EN. simpl. rewrite locals_app. unfold with_place.
  assert (X: forall l e1 e2, agree e1 e2 -> agree (locals l e1) (locals l e2)) by (induction l as [ | [x t] l IH]; simpl; intros; auto using agree_set).
  apply X. inv EN. eapply agree_alloc; eauto. intro; tauto.
Qed.

Lemma places_from: forall ce f sg w, In w (places_in ce f sg) -> exists w0, place_in ce f sg = Some w0
  /\ called w = called w0 /\ struct w = struct w0 /\ held w = held w0 /\ forall a i, piece (called w) (apart w) a i <> Some (called w).
Proof.
  unfold places_in; intros * I. destruct (place_in ce f sg) as [w0 | ] eqn:PL; [ | contradiction]. exists w0. split; [reflexivity | ].
  destruct I as [<- | I].
- repeat (split; [reflexivity | ]). assert (N: apart w0 = nil).
  { unfold place_in in PL. repeat match type of PL with (match ?x with _ => _ end) = _ => destruct x; try discriminate PL end. inv PL. reflexivity. }
  rewrite N. intros a i P. destruct a; try discriminate P. destruct a; try discriminate P. simpl in P. destruct (peq _ _); discriminate P.
- destruct (split ce f w0) as [w1 | ] eqn:SP; [ | contradiction]. destruct I as [<- | []]. unfold split in SP.
  destruct (struct w0) eqn:ST; try discriminate SP. destruct (ce!_); [ | discriminate SP].
  cbv zeta in SP. set (l := numbered first_name _) in SP.
  assert (X: exists y1 y2 l2, l = y1 :: y2 :: l2) by (destruct l as [ | y1 [ | y2 l2]]; try discriminate SP; eauto).
  destruct X as (y1 & y2 & l2 & X). rewrite X in SP. rewrite <- X in SP. destruct (_ && _) eqn:C in SP; [ | discriminate SP]. inv SP. simpl.
  repeat (split; [reflexivity | ]). apply andb_true_iff in C. destruct C as [_ C]. rewrite forallb_forall in C. intros a1 i1 P.
  assert (Y: In (called w0) (map (fun y => fst (snd y)) l)).
  { unfold piece in P. destruct a1; try discriminate P. destruct a1; try discriminate P. destruct (peq _ _); [ | discriminate P].
    destruct (find _ _) as [y | ] eqn:F; [ | discriminate P]. injection P as P. apply find_some in F. destruct F as [F _]. rewrite <- P. apply (in_map (fun y => fst (snd y))). exact F. }
  apply C in Y. rewrite Pos.eqb_refl in Y. discriminate Y.
Qed.

Lemma chosen_right: forall n sp cl pt f sg, passes (check_in_place n sp cl pt f sg) = true ->
  exists w, chosen n sp cl pt f sg = Some w /\ In w (places_in (structures pt) f sg) /\ passes (check_at n sp cl pt f sg w) = true.
Proof.
  unfold check_in_place, chosen; intros * P. destruct (places_in _ _ _) as [ | w [ | w' l]]; [discriminate P | | ].
- exists w. simpl. auto.
- cbv zeta in P. destruct (passes (check_at n sp cl pt f sg w)) eqn:E; [exists w | exists w']; simpl; auto.
Qed.

Lemma place_unchanged: forall ce f sg w, place_in ce f sg = Some w -> unchanged (called w) (fn_body f) = true.
Proof.
  unfold place_in; intros * PL. destruct (sig_out sg); [ | discriminate]. destruct (nth_error _ _) as [[b [ | | | | ty a | | | | ]] | ]; try discriminate PL.
  destruct (own_pointer ce _) as [h | ]; [ | discriminate PL]. destruct (_ && _) eqn:U; inv PL. apply andb_true_iff in U. simpl. tauto.
Qed.

Lemma run_seen: forall n sp cl p f sg w, check_claims n sp cl p = true ->
  In w (places_in (prog_comp_env p) f sg) -> passes (check_at n sp cl (pointed cl p) f sg w) = true ->
  forall k vargs m s, is_call_cont k -> run_to (globalenv p) k (Callstate (Internal f) vargs k m) s ->
  s = Callstate (Internal f) vargs k m \/
  exists e le m1, function_entry2 (globalenv p) f vargs m e le m1
    /\ good_in k true n sp cl p (start_of w f sg k e le m1)
    /\ forall pk, exists s' g L B G, seen_giving (still_held w k le) pk sp (globalenv p) k (start_of w f sg k e le m1) (s', g, L) B G
         /\ seen_as k w f s s' /\ kept k w f le s /\ good_in k true n sp cl p (s', g, L).
Proof.
  intros * CC PL CK * KC R. apply passes_pass in CK. unfold check_at in CK.
  destruct (places_from _ _ _ _ PL) as (w0 & PL0 & CW & _ & _ & NEW).
  pose proof (place_unchanged _ _ _ _ PL0) as UN. rewrite <- CW in UN.
  remember (Callstate (Internal f) vargs k m) as s0 eqn:S0. induction R as [ | s1 s2 t s3 R IH NR ST]; auto.
  right.
  assert (NB: forall v m, s2 <> Returnstate v k m) by (intros v m0 E; apply NR; do 2 eexists; exact E).
  destruct (IH S0) as [-> | (e & le & m1 & EN & G0 & X)].
- subst s1. apply loose_outline in ST. inv ST. exists e, le, m1. split; [assumption | ].
  assert (G0: good_in k true n sp cl p (start_of w f sg k e le m1)).
  { destruct (held_at_first_ok w sg) as (rh & rr & RL & EL).
    eapply good_body with (i := true) (C := no_context) (R := returns RNone None) (d := O) (q := true)
      (e0 := locals (fn_vars (seen_function w f)) empty_env); [ | | | | exact CK].
    - eapply start_agrees; eauto.
    - rewrite call_cont_id by auto. constructor.
    - apply follows_end. auto.
    - exists rh, rr. split; auto. }
  split; [exact G0 | ]. intros pk.
  assert (M: more k w le (globalenv p)
    (State (seen_function w f) (fn_body (seen_function w f)) k (with_place w e) le m1)
    (State (seen_function w f) (rewritten (called w) (apart w) (still_there w) (fn_body f)) (Kseq (finish (called w) (apart w) (still_there w) None) k) (with_place w e) le m1)).
  { apply more_one. split; [apply out_seq | split; [exact I | split; [exact I | contradiction]]]. }
  destruct (more_seen k n sp cl p CC w le pk (start_of w f sg k e le m1) _ _ M _ _ _ _ G0 ltac:(discriminate) (seen_giving_start _ _ _ _ _ _)) as (g1 & L1 & B1 & G1 & W1 & GD1).
  do 5 eexists. split; [exact W1 | ]. split; [constructor; constructor | ]. split; [apply kept_here; auto; constructor | exact GD1].
- exists e, le, m1. split; [exact EN | ]. split; [exact G0 | ]. intros pk. destruct (X pk) as (s' & g & L & B & G & W & SA & KE & GD).
  destruct (seen_step k KC w f le NEW UN _ _ _ _ _ SA KE ST NB) as (s1' & M & SA').
  destruct (more_seen k n sp cl p CC w le pk _ _ _ M _ _ _ _ GD (seen_not_done _ _ _ _ _ SA NB) W) as (g1 & L1 & B1 & G1 & W1 & GD1).
  exists s1', g1, L1, B1, G1. split; [exact W1 | ]. split; [exact SA' | ]. split; [eapply kept_step; eauto | exact GD1].
Qed.

Theorem check_in_place_sound: forall n sp cl p f sg, check_claims n sp cl p = true ->
  passes (check_in_place n sp cl (pointed cl p) f sg) = true -> watched_in_place sp p f sg.
Proof.
  intros n sp cl p f sg CC CK. destruct (chosen_right _ _ _ _ _ _ CK) as (w & _ & PL & CW). change (structures (pointed cl p)) with (prog_comp_env p) in PL.
  exists w. split; auto. intros k vargs m s KC R.
  destruct (run_seen _ _ _ _ _ _ _ CC PL CW _ _ _ _ KC R) as [X | (e & le & m1 & EN & _ & X)]; [left; exact X | right].
  destruct (X (fun _ => false)) as (s' & g & L & B & G & W & SA & _ & GD). exists e, le, m1, s', g, L.
  split; [exact EN | ]. split; [exact (seen_watched _ _ _ _ _ _ _ _ _ W) | ]. split; [exact SA | ]. intros v. eapply good_no_violation; eauto.
Qed.

(** ** Nothing leaks *)

(** What the container holds at first, if the function gets it: the resource that its pointer to [c] stands for. If its fields are variables of their own, or the claim is [update], then this says
  nothing about what they hold at first. [Renewals] and [Promises] prove that the function releases what it replaces there. *)

Definition held_before (w: place_of_caller) (sg: fsig) (c: block) (b: block) (r: resource) : Prop :=
  b = c /\ apart w = nil /\ renews sg = false /\ exists h, lookup (fst (held_at_first w sg)) (PVar (called w)) = Some h /\ owner (snd (held_at_first w sg)) h r.

(** The pointer in the container, as the function has it. *)

Fixpoint through_parameter (b: ident) (ty: type) (h: expr) : expr :=
  match h with
  | Efield a x tx => Efield (through_parameter b ty a) x tx
  | _ => Ederef (Etempvar b (Tpointer ty noattr)) ty
  end.

Definition asked (w: place_of_caller) : expr := through_parameter (called w) (struct w) (held w).

(** [h] is [a], or a field of it, or a field of that, and so on. *)

Inductive inside (a: expr) : expr -> Prop :=
  | inside_all: inside a a
  | inside_field: forall h x t, inside a h -> inside a (Efield h x t).

Lemma inside_trans: forall a b c, inside a b -> inside b c -> inside a c.
Proof. induction 2; auto using inside_field. Qed.

Lemma pointer_in_inside: forall n ce a h, pointer_in n ce a = Some h -> inside a h.
Proof.
  induction n; intros * P; [discriminate P | ]. cbn [pointer_in] in P. destruct (typeof a); try discriminate P. destruct (ce!_) as [co | ]; [ | discriminate P].
  destruct (filter _ _) as [ | m l]; [ | inv P; repeat constructor]. induction (co_members co) as [ | m l IH]; [discriminate P | ]. simpl in P.
  destruct (pointer_in n ce _) as [h1 | ] eqn:E; [ | auto]. inv P. eapply inside_trans; [ | eapply IHn; exact E]. repeat constructor.
Qed.

Lemma inside_root: forall ce x ty h, inside (Evar x ty) h -> forall r d ex, path ce h = Some (r, d, ex) -> r = Evar x ty.
Proof.
  induction 1; intros * P; simpl in P; [destruct (root_ok _ _); inv P; auto | ].
  destruct (path ce h) as [[[r1 d1] ex1] | ]; [ | discriminate P]. enough (r1 = r) by (subst r1; eauto).
  destruct (typeof h); try discriminate P; destruct (ce!_); try discriminate P;
    [destruct (field_offset _ _ _) as [[d' [ | ]] | ]; try discriminate P; destruct (field_type _ _); try discriminate P | destruct (union_field_offset _ _ _) as [[d' [ | ]] | ]; try discriminate P];
    destruct (_ && _); inv P; reflexivity.
Qed.

Lemma through_back: forall b ty h, inside (Evar b ty) h -> placed b nil (through_parameter b ty h) = h /\ unnamed b (through_parameter b ty h) = true.
Proof.
  induction 1; simpl; [destruct (peq b b); [auto | contradiction] | ]. destruct IHinside as [-> X].
  replace (piece b nil (through_parameter b ty h) x) with (@None ident); [auto | ]. unfold piece. destruct (through_parameter b ty h) as [ | | | | | | [] | | | | | | | ]; auto. destruct (peq _ _); reflexivity.
Qed.

Lemma through_evaluated: forall ge e le m b ty h, inside (Evar b ty) h -> forall loc ofs bf, eval_lvalue ge e le m (through_parameter b ty h) loc ofs bf ->
  exists l i, le!b = Some (Vptr l i).
Proof.
  induction 1; simpl; intros * LV.
- inv LV. match goal with Z: eval_expr _ _ _ _ (Etempvar _ _) _ |- _ => inv Z; [eauto | match goal with Q: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Q end] end.
- assert (X: exists v, eval_expr ge e le m (through_parameter b ty h) v) by (inv LV; eauto). destruct X as (v & EV).
  destruct H; simpl in EV; inv EV; try (match goal with Z: eval_lvalue _ _ _ _ _ _ _ _ |- _ => eapply IHinside; exact Z end).
Qed.

Lemma own_pointer_inside: forall ce a h, own_pointer ce a = Some h -> inside a h.
Proof.
  unfold own_pointer; intros * P. destruct (typeof a); try (eapply pointer_in_inside; exact P). inv P. constructor.
Qed.

Lemma first_held: forall p f sg w e le m c o k x, place_in (prog_comp_env p) f sg = Some w ->
  eval_expr (globalenv p) e le m (asked w) (Vptr c o) -> slot_of (prog_comp_env p) (held w) = Some x -> still_held w k le k m x c.
Proof.
  unfold place_in; intros * PL EV F. destruct (sig_out sg); [ | discriminate]. destruct (nth_error _ _) as [[b [ | | | | ty a | | | | ]] | ]; try discriminate PL.
  destruct (own_pointer _ _) as [h | ] eqn:PI; [ | discriminate PL]. destruct (_ && _); inv PL. unfold asked in EV. simpl in EV, F |- *.
  apply own_pointer_inside in PI. destruct (through_back _ _ _ PI) as [PU UN].
  assert (TY: typeof (through_parameter b ty h) = typeof h) by (destruct PI; reflexivity).
  assert (X: exists loc ofs bf, eval_lvalue (globalenv p) e le m (through_parameter b ty h) loc ofs bf /\ deref_loc (typeof (through_parameter b ty h)) m loc ofs bf (Vptr c o)).
  { destruct PI; simpl in EV |- *; inv EV; do 3 eexists; split; eassumption. }
  destruct X as (loc & ofs & bf & LV & DL). destruct (through_evaluated _ _ _ _ _ _ _ PI _ _ _ LV) as (l & i & LE).
  revert PU UN TY LV DL. generalize (through_parameter b ty h). clear EV. intros a0 PU UN TY LV DL.
  assert (PV: place_in_variable (prog_comp_env p) h = Some x /\ is_pointer (typeof h) = true).
  { destruct PI; simpl in F |- *; destruct (is_pointer _); auto; discriminate F. }
  destruct PV as [PV PT]. unfold place_in_variable in PV.
  destruct (path (prog_comp_env p) h) as [[[r d] ex] | ] eqn:PA; [ | discriminate PV]. pose proof (inside_root _ _ _ _ PI _ _ _ PA) as ->. inv PV.
  split; [reflexivity | ]. split; [reflexivity | ]. simpl. exists l, i, o. split; [exact LE | ].
  destruct (placed_evaluated (mk_place b ty a0 nil nil) ltac:(intros a2 i1; unfold piece; destruct a2 as [ | | | | | | [] | | | | | | | ]; try discriminate; simpl; destruct (peq _ _); discriminate) (globalenv p) e le m l i LE a0 _ _ _ LV ty d ex) as (-> & -> & ->);
    [change (path (prog_comp_env p) (placed b nil a0) = Some (Evar b ty, d, ex)); exact PA | exact UN | ].
  rewrite TY in DL.
  match type of PT with is_pointer ?z = true => destruct z; try discriminate PT end. inv DL; try discriminate.
  match goal with Z: access_mode _ = _ |- _ => inv Z end.
  match goal with Z: Mem.loadv _ _ _ = _ |- _ => apply Provenance.loadv_load in Z; exact Z end.
Qed.

(** [r] is released, or given to a trusted function that keeps it. Or it is left in the container, and the claim says that this can be. *)

Definition accounted_for (w: place_of_caller) (sg: fsig) (g: ghost) (L: ledger) (G: resource -> Prop) (r: resource) : Prop :=
  released L r \/ G r
  \/ (gives_new sg = true /\ exists x E h, In x (called w :: map (fun y => fst (snd y)) (apart w)) /\ current g = Followed E /\ lookup E (PVar x) = Some h /\ owner L h r).

(** Every call of [f] that returns can be watched up to the end, and when it is about to return, everything is accounted for: the resource of every block that a primitive
  returned as a new one during the call, and what the container held, if it held a pointer. *)

Definition nothing_lost (sp: spec) (p: program) (f: function) (sg: fsig) : Prop :=
  exists w, In w (places_in (prog_comp_env p) f sg) /\
  forall pk k vargs m v m', is_call_cont k -> run_to (globalenv p) k (Callstate (Internal f) vargs k m) (Returnstate v k m') ->
    exists e le m1, function_entry2 (globalenv p) f vargs m e le m1 /\
    let start := start_of w f sg k e le m1 in
    exists s g L B G v1 m2, seen_giving (still_held w k le) pk sp (globalenv p) k start (s, g, L) B G
      /\ told False (still_held w k le) (globalenv p) s (Returnstate v1 k m2)
      /\ (keepers sp = nil -> forall r, ~ G r)
      /\ (gives_back_in (seen_with (still_held w k le) pk sp (globalenv p) k start) ->
          (forall b r, B b = Some r -> accounted_for w sg g L G r)
          /\ (forall c o r, held_before w sg c c r -> eval_expr (globalenv p) e le m1 (asked w) (Vptr c o) -> gives_back_old (seen_with (still_held w k le) pk sp (globalenv p) k start) (held_before w sg c) ->
                accounted_for w sg g L G r)).

Lemma nothing_kept: forall kn pk sp ge k start ms B G, seen_giving kn pk sp ge k start ms B G -> keepers sp = nil -> forall r, ~ G r.
Proof. induction 1; intros K r; auto. intros [X | X]; [eapply IHseen_giving; eauto | eapply handed_keeper; eauto]. Qed.

Theorem leaks_in_place_sound: forall sp cl p f sg, check_claims max_iterations sp cl p = true -> claims_fine None sp cl p = true ->
  passes (check_in_place max_iterations sp cl (pointed cl p) f sg) = true -> leaks_in_place sp cl p f sg = Fine ->
  nothing_lost sp p f sg.
Proof.
  intros * CC CF CK LK. unfold leaks_in_place in LK.
  destruct (chosen_right _ _ _ _ _ _ CK) as (w & CH & PL & CW). change (structures (pointed cl p)) with (prog_comp_env p) in PL. rewrite CH in LK. exists w. split; auto.
  destruct (places_from _ _ _ _ PL) as (w0 & PL0 & EC & ES & EH & _).
  intros * KC R. destruct (run_seen _ _ _ _ _ _ _ CC PL CW _ _ _ _ KC R) as [X | (e & le & m1 & EN & G0 & X)]; [discriminate | ].
  exists e, le, m1. split; [exact EN | ]. cbv zeta. set (start := start_of w f sg k e le m1) in *.
  destruct (X pk) as (s' & g1 & L1 & B1 & G1 & W & SA & _ & _). clear X.
  assert (Y: exists v1 m2, s' = Returnstate v1 k m2).
  { inversion SA; subst; [ | eauto]. exfalso. eapply above_real; [eassumption | reflexivity]. }
  destruct Y as (v1 & m2 & ->). inversion W as [E0 | s0 g0 L0 B0 G2 s2 g2 L2 W0 NB0 TO0 GS0]; subst; try discriminate E0. clear W; rename W0 into W.
  exists s0, g0, L0, B0, G2, v1, m2.
  split; [exact W | ]. split; [assumption | ]. split; [eapply nothing_kept; exact W | ]. intros GB.
  assert (ST: forall Old, gives_back_old (seen_with (still_held w k le) pk sp (globalenv p) k start) Old -> (forall b r, Old b r -> exists c o, held_before w sg c b r /\ eval_expr (globalenv p) e le m1 (asked w) (Vptr c o)) ->
    forall ms B G, seen_giving (still_held w k le) pk sp (globalenv p) k start ms B G ->
    good_in k true max_iterations sp cl p ms
    /\ ((exists v m, fst (fst ms) = Returnstate v k m) \/ settled k (false, may_stay w sg) sp cl p None (seen_with (still_held w k le) pk sp (globalenv p) k start) Old (still_held w k le) B G ms)).
  { intros Old GO OB. induction 1 as [ | sx gx Lx Bx Gx sy gy Ly Wx IH NBx TOx GSx].
    - split; [exact G0 | right]. eapply settled_body with (own := (false, may_stay w sg)) (W := nil).
      + eapply start_agrees; eauto.
      + rewrite call_cont_id by auto. constructor.
      + apply proceeds_end. auto.
      + exact LK.
      + intros b r [Z | Z]; [discriminate Z | ]. right; right. destruct (OB _ _ Z) as (c & o & (E9 & AN & RN & h & LH & OW) & EV). subst c. exists h. split; [exact OW | ].
        left. unfold first_debts. simpl in LH. rewrite AN, RN, LH. eexists. split; [left; reflexivity | ]. simpl. split; [intros q [<- | []]; split; [exact LH | exact I] | ].
        split; [ | intros ? []]. intros x X0. destruct (slot_of _ _) as [y | ] eqn:FO; [ | contradiction]. destruct X0 as [<- | []]. unfold begun. rewrite call_cont_id by auto. unfold still_held. rewrite EC. eapply first_held; [exact PL0 | | rewrite <- EH; exact FO]. unfold asked in *. rewrite <- EC, <- ES, <- EH. exact EV.
    - destruct IH as [GD [(v0 & m0 & E) | IH]]; [exfalso; eapply NBx; exact E | ]. split.
      + destruct TOx as [TOx _]. eapply good_outline; eauto.
      + assert (D: (exists v m, sy = Returnstate v k m) \/ (forall v m, sy <> Returnstate v k m)).
        { destruct sy as [ | | v0 k0 m0]; [right; discriminate | right; discriminate | ].
          destruct (Classical_Prop.classic (k0 = k)) as [-> | N]; [left; eauto | right; congruence]. }
        destruct D as [D | D]; [left; exact D | right].
        eapply settled_step with (sees := seen_with (still_held w k le) pk sp (globalenv p) k start); eauto; [discriminate | exists Gx; exact Wx | ].
        destruct TOx as (T1 & T2 & T3 & _). split; [exact T1 | split; [exact T2 | split; [ | congruence]]].
        clear - T3. destruct sx, sy; auto. destruct s; auto. destruct T3 as (x & Y1 & Y2 & _ & Y3). exists x. split; [exact Y1 | split; [exact Y2 | split; [congruence | exact Y3]]]. }
  assert (END: forall Old b r, gives_back_old (seen_with (still_held w k le) pk sp (globalenv p) k start) Old -> (forall b r, Old b r -> exists c o, held_before w sg c b r /\ eval_expr (globalenv p) e le m1 (asked w) (Vptr c o)) ->
    B0 b = Some r \/ Old b r -> accounted_for w sg g0 L0 G2 r).
  { intros * GO OB Z. destruct (ST Old GO OB _ _ _ W) as [_ [(v0 & m0 & E) | SE]].
    - exfalso. eapply NB0; exact E.
    - destruct TO0 as [TO0 _].
      destruct (settled_last _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ SE TO0 KC NB0 eq_refl Z) as [Y | [Y | (x & E & h & Y1 & Y2 & Y3 & Y4)]];
        [left; exact Y | right; left; exact Y | right; right].
      simpl in Y1. unfold may_stay in Y1. destruct (gives_new sg); [ | contradiction]. split; auto. exists x, E, h. auto. }
  split.
- intros b r Z. eapply (END (fun _ _ => False)); [apply no_old | contradiction | left; exact Z].
- intros c o r Z EV GO. eapply (END (held_before w sg c) c); [exact GO | intros b0 r0 Y; exists c, o; split; [exact Y | exact EV] | right; exact Z].
Qed.
