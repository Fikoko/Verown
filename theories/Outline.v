(** * What a step does, without the values

  The first checker never looks at values: at an [if], it follows both ways. So what is proved about it holds for every run that keeps to the
  control flow, whatever is computed on the way. [outline] says which steps these are. Every step of a real run is one of them ([loose_outline]).

  This is used by [Inplace], which looks at a run through other expressions than those that are in the function. *)

From compcert Require Import Coqlib Maps AST Integers Values Memory Globalenvs Events.
From compcert Require Import Smallstep Ctypes Cop Clight.
From Verown Require Import Loose.

(** If [a] is the name of a function, then [vf] is this function. *)

Definition names (ge: genv) (e: env) (a: expr) (vf: val) : Prop :=
  forall i l t c, a = Evar i (Tfunction l t c) -> e!i = None ->
  exists b, Genv.find_symbol ge i = Some b /\ vf = Vptr b Ptrofs.zero.

(** The cases have the order of [Clight.step]. *)

Inductive outline (ge: genv) : state -> state -> Prop :=
  | out_assign: forall f a1 a2 k e le m m',
      outline ge (State f (Sassign a1 a2) k e le m) (State f Sskip k e le m')
  | out_set: forall f id a k e le m le',
      outline ge (State f (Sset id a) k e le m) (State f Sskip k e le' m)
  | out_call: forall f optid a al k e le m tyargs tyres cconv vf vargs fd,
      classify_fun (typeof a) = fun_case_f tyargs tyres cconv ->
      names ge e a vf ->
      Genv.find_funct ge vf = Some fd ->
      type_of_fundef fd = Tfunction tyargs tyres cconv ->
      outline ge (State f (Scall optid a al) k e le m) (Callstate fd vargs (Kcall optid f e le k) m)
  | out_builtin: forall f optid ef tyargs al k e le m le' m',
      outline ge (State f (Sbuiltin optid ef tyargs al) k e le m) (State f Sskip k e le' m')
  | out_seq: forall f s1 s2 k e le m,
      outline ge (State f (Ssequence s1 s2) k e le m) (State f s1 (Kseq s2 k) e le m)
  | out_skip_seq: forall f s k e le m,
      outline ge (State f Sskip (Kseq s k) e le m) (State f s k e le m)
  | out_continue_seq: forall f s k e le m,
      outline ge (State f Scontinue (Kseq s k) e le m) (State f Scontinue k e le m)
  | out_break_seq: forall f s k e le m,
      outline ge (State f Sbreak (Kseq s k) e le m) (State f Sbreak k e le m)
  | out_if: forall f a s1 s2 k e le m (b: bool),
      outline ge (State f (Sifthenelse a s1 s2) k e le m) (State f (if b then s1 else s2) k e le m)
  | out_loop: forall f s1 s2 k e le m,
      outline ge (State f (Sloop s1 s2) k e le m) (State f s1 (Kloop1 s1 s2 k) e le m)
  | out_skip_or_continue_loop1: forall f s1 s2 k e le m x, x = Sskip \/ x = Scontinue ->
      outline ge (State f x (Kloop1 s1 s2 k) e le m) (State f s2 (Kloop2 s1 s2 k) e le m)
  | out_break_loop1: forall f s1 s2 k e le m,
      outline ge (State f Sbreak (Kloop1 s1 s2 k) e le m) (State f Sskip k e le m)
  | out_skip_loop2: forall f s1 s2 k e le m,
      outline ge (State f Sskip (Kloop2 s1 s2 k) e le m) (State f (Sloop s1 s2) k e le m)
  | out_break_loop2: forall f s1 s2 k e le m,
      outline ge (State f Sbreak (Kloop2 s1 s2 k) e le m) (State f Sskip k e le m)
  | out_return_0: forall f k e le m m',
      outline ge (State f (Sreturn None) k e le m) (Returnstate Vundef (call_cont k) m')
  | out_return_1: forall f a k e le m v m',
      outline ge (State f (Sreturn (Some a)) k e le m) (Returnstate v (call_cont k) m')
  | out_skip_call: forall f k e le m m', is_call_cont k ->
      outline ge (State f Sskip k e le m) (Returnstate Vundef k m')
  | out_switch: forall f a sl k e le m n,
      outline ge (State f (Sswitch a sl) k e le m) (State f (seq_of_labeled_statement (select_switch n sl)) (Kswitch k) e le m)
  | out_skip_break_switch: forall f x k e le m, x = Sskip \/ x = Sbreak ->
      outline ge (State f x (Kswitch k) e le m) (State f Sskip k e le m)
  | out_continue_switch: forall f k e le m,
      outline ge (State f Scontinue (Kswitch k) e le m) (State f Scontinue k e le m)
  | out_label: forall f lbl s k e le m,
      outline ge (State f (Slabel lbl s) k e le m) (State f s k e le m)
  | out_goto: forall f lbl k e le m s' k',
      find_label lbl (fn_body f) (call_cont k) = Some (s', k') ->
      outline ge (State f (Sgoto lbl) k e le m) (State f s' k' e le m)
  | out_internal_function: forall f vargs k m e le m1,
      function_entry2 ge f vargs m e le m1 ->
      outline ge (Callstate (Internal f) vargs k m) (State f (fn_body f) k e le m1)
  | out_external_function: forall ef targs tres cconv vargs k m vres m',
      outline ge (Callstate (External ef targs tres cconv) vargs k m) (Returnstate vres k m')
  | out_returnstate: forall v optid f e le k m,
      outline ge (Returnstate v (Kcall optid f e le k) m) (State f Sskip k e (set_opttemp optid v le) m).

Lemma eval_names: forall ge e le m a vf, eval_expr ge e le m a vf -> names ge e a vf.
Proof.
  intros * EV i l t c -> N. inv EV. match goal with X: eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end; [congruence | ].
  match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end; try discriminate. eauto.
Qed.

Theorem loose_outline: forall ge s t s', loose_step ge s t s' -> outline ge s s'.
Proof. intros * ST. inv_loose ST; econstructor; eauto using eval_names. Qed.
