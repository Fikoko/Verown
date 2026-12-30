(** * What is assumed of trusted functions

  [Escape] assumes that trusted functions are [honest], and [Bodies] can prove it from
  their bodies. This file finds out how much of it can be proved for a given program, and
  lists what is left: [trust_sound] says that nothing else is assumed. The search itself is
  not verified, and need not be: [ok_except] checks what it finds. *)

From compcert Require Import Coqlib Maps AST Globalenvs Ctypes Cop Clight.
From Verown Require Import Direct.
From Verown Require Import Loose.
From Verown Require Import ClightMonitor Checker Provenance Frames Primitives Bodies Filling Inside.

Definition ids : Type := PTree.t unit.
Definition is_in (id: ident) (s: ids) : bool := match s!id with Some _ => true | None => false end.
Definition ids_of (l: list ident) : ids := fold_left (fun s id => PTree.set id tt s) l (PTree.empty unit).

(** ** Functions that a trusted function may call *)

Fixpoint called (p: program) (s: statement) : list ident :=
  match s with
  | Scall _ a _ =>
      match a with
      | Evar id (Tfunction _ _ _) => id :: nil
      | _ => match classify_fun (typeof a) with
             | fun_case_f tys tres cc => functions_of p (Tfunction tys tres cc)
             | _ => nil end
      end
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 => called p s1 ++ called p s2
  | Sswitch _ sl => called_cases p sl
  | _ => nil
  end
with called_cases (p: program) (sl: labeled_statements) : list ident :=
  match sl with LSnil => nil | LScons _ s sl => called p s ++ called_cases p sl end.

Fixpoint reach (n: nat) (p: program) (todo: list ident) (seen: ids) : ids :=
  match n, todo with
  | S n, _ :: _ =>
      let new := ids_of (filter (fun id => negb (is_in id seen)) todo) in
      let next := flat_map (fun x => match snd x with
                                     | Gfun (Internal f) => if is_in (fst x) new then called p (fn_body f) else nil
                                     | _ => nil end) (prog_defs p) in
      reach n p next (fold_left (fun s x => PTree.set (fst x) tt s) (PTree.elements new) seen)
  | _, _ => seen
  end.

(** ** Signatures for them

  Several are tried for a helper, the ones that say most first. All but those from the claim on say nothing about
  the arguments, so callers may pass what they like: the helper uses pointers and neither keeps nor
  returns any, or it releases them, or its result comes from one of them. The next ones say that it may update a structure, and move the
  memory that the structure owns. The last one is that of a claim, or says that pointers are not kept
  or returned. Callers may then not pass pointers to variables that may hold tracked pointers.

  A claim's [PMove] lets the function release its argument, if it does not give it back.
  Whether a result is new does not matter to those who call a helper. *)

Fixpoint may_release (j: nat) (r: rmode) (l: list pmode) : list pmode :=
  match l with
  | nil => nil
  | m :: l =>
      (match m, source r with
       | PMove, Some n => if Nat.eqb n j then PMove else PDrop
       | PMove, None => PDrop
       | _, _ => m end) :: may_release (S j) r l
  end.

Definition is_address (ty: type) : bool :=
  match ty with Tpointer _ _ | Tarray _ _ _ | Tfunction _ _ _ | Tstruct _ _ | Tunion _ _ => true | _ => false end.

(** Whether the variable [id] occurs. A parameter that does not is not used. *)

Fixpoint occurs_in (id: ident) (a: expr) : bool :=
  match a with
  | Etempvar x _ | Evar x _ => Pos.eqb x id
  | Ederef a _ | Eaddrof a _ | Eunop _ a _ | Ecast a _ | Efield a _ _ => occurs_in id a
  | Ebinop _ a b _ => occurs_in id a || occurs_in id b
  | _ => false
  end.

Fixpoint occurs (id: ident) (s: statement) : bool :=
  match s with
  | Sset _ a | Sreturn (Some a) => occurs_in id a
  | Sassign a b => occurs_in id a || occurs_in id b
  | Scall _ a al => occurs_in id a || existsb (occurs_in id) al
  | Ssequence s1 s2 | Sloop s1 s2 => occurs id s1 || occurs id s2
  | Sifthenelse a s1 s2 => occurs_in id a || occurs id s1 || occurs id s2
  | Sskip | Sbreak | Scontinue | Sreturn None => false
  | Sswitch a sl => occurs_in id a || occurs_cases id sl
  | _ => true
  end
with occurs_cases (id: ident) (sl: labeled_statements) : bool :=
  match sl with LSnil => false | LScons _ s sl => occurs id s || occurs_cases id sl end.

Definition uses (fd: fundef) (tys: list type) : list bool :=
  match fd with
  | Internal f => map (fun x => is_address (snd x) && occurs (fst x) (fn_body f)) (fn_params f)
  | _ => map is_address tys
  end.

Definition helper_sigs (cl: spec) (id: ident) (fd: fundef) : list entry :=
  match fd with
  | External EF_malloc _ _ _ => (malloc_sig, false) :: nil
  | External EF_free _ _ _ => (free_sig, false) :: nil
  | _ =>
      let tys := match type_of_fundef fd with Tfunction l _ _ => l | _ => nil end in
      let modes (m: pmode) := map (fun u: bool => if u then m else PIgnore) (uses fd tys) in
      let addresses := filter (fun j => nth j (uses fd tys) false) (seq 0 (length tys)) in
      let from := match type_of_fundef fd with
        | Tfunction _ res cc =>
            if cc_structret cc
            then map (fun j => mk_fsig_out (modes PBorrow) (RBorrowOf j) (Some O))
                     (filter (fun j => negb (Nat.eqb j O)) addresses)
            else if may_point res then map (fun j => mk_fsig (modes PBorrow) (RBorrowOf j)) addresses else nil
        | _ => nil end in
      (* It updates a structure. Numbers of 64 bits may come from there too. *)
      let points := filter (fun j => match nth_error tys j with Some (Tpointer (Tstruct _ _) _) => true | _ => false end)
                      addresses in
      let updating := map (fun j => mk_fsig_out (map (fun ty => if may_point ty then PDrop else PIgnore) tys)
                                      ROwned (Some j)) points in
      (* It moves a pointer out of a structure, to a variable that another argument points to. *)
      let moving := map (fun j => mk_fsig_out (map (fun ty => match ty with Tpointer _ _ => PMove | _ => PIgnore end) tys)
                                    ROwned (Some j))
                      (if match points with nil => true | _ => false end then nil else
                       filter (fun j => match nth_error tys j with Some (Tpointer (Tpointer _ _) _) => true | _ => false end)
                         addresses) in
      let last := match cl!id with
        | Some sg => if renews sg then sg else mk_fsig_out (may_release O (sig_result sg) (sig_params sg))
                       (match sig_result sg with ROwned => RNone | r => r end) (sig_out sg)
        | None => mk_fsig (map (fun _ => PIgnore) tys) RNone
        end in
      match fd with
      | Internal _ => 
          (mk_fsig (modes PBorrow) RNone, false) :: (mk_fsig (modes PDrop) RNone, false)
          :: map (fun sg => (sg, false)) from ++ map (fun sg => (sg, false)) moving ++ map (fun sg => (sg, true)) updating ++ (last, true) :: nil
      | External _ _ _ _ => (last, true) :: nil
      end
  end.

Definition candidates : Type := PTree.t (list entry).

Definition helpers_in (sp cl: spec) (p: program) (s: ids) : candidates :=
  fold_left (fun t x => match snd x with
      | Gfun fd => if is_in (fst x) s && negb (match sp!(fst x) with Some _ => true | None => false end)
                   then PTree.set (fst x) (helper_sigs cl (fst x) fd) t else t
      | _ => t end) (prog_defs p) (PTree.empty _).

Definition current (c: candidates) : PTree.t entry := PTree.map_filter1 (@hd_error entry) c.

(** ** Giving up on what fails

  A trusted function that fails is assumed to be honest: its signature is trusted anyway.
  A helper that fails gets its next signature. After the last one it has none, and then its
  callers fail. *)

Fixpoint prune (n: nat) (sp: spec) (p: program) (assumed: ids) (helpers: candidates) : ids * PTree.t entry :=
  match n with
  | O => (assumed, current helpers)
  | S n =>
      let tab := with_helpers sp (current helpers) in
      match filter (fun x => negb (is_in (fst x) assumed || definition_ok tab p x)) (prog_defs p) with
      | nil => (assumed, current helpers)
      | bad =>
          (* helpers first: a trusted function may only have failed because of the signature of one *)
          let is_helper (x: ident * globdef fundef type) := match sp!(fst x) with Some _ => false | None => true end in
          let bad := match filter is_helper bad with nil => bad | l => l end in
          let st := fold_left (fun st x =>
              match sp!(fst x) with
              | Some _ => (PTree.set (fst x) tt (fst st), snd st)
              | None => (fst st, match (snd st)!(fst x) with
                                 | Some (_ :: l) => PTree.set (fst x) l (snd st) | _ => snd st end)
              end) bad (assumed, helpers) in
          prune n sp p (fst st) (snd st)
      end
  end.

(** Each round makes at least one function fail. This is enough in practice; if it is not, [ok_except]
  notices. *)

Definition rounds (p: program) : nat := (14 * length (prog_defs p) + 1)%nat.

Definition keys (sp: spec) : list ident := map fst (PTree.elements sp).

Definition search (sp cl: spec) (p: program) : ids * PTree.t entry :=
  let n := S (length (prog_defs p)) in
  let helpers := helpers_in sp cl p (reach n p (keys sp) (PTree.empty unit)) in
  let st := prune (rounds p) sp p (PTree.empty unit) helpers in
  (* helpers of trusted functions that failed are not needed *)
  let needed := reach n p (filter (fun id => negb (is_in id (fst st))) (keys sp)) (PTree.empty unit) in
  (fst st, PTree_Properties.of_list
             (filter (fun x => is_in (fst x) needed) (PTree.elements (snd st)))).

(** ** The result *)

(** The functions assumed to be honest, and the table used for the others. *)

Definition trust (sp cl: spec) (p: program) : ids * PTree.t entry :=
  let st := search sp cl p in
  if ok_except (fun id => is_in id (fst st)) (with_helpers sp (snd st)) p then st
  else (ids_of (keys sp), PTree.empty entry).

Definition assumptions (sp cl: spec) (p: program) : list (ident * fsig) :=
  let (assumed, helpers) := trust sp cl p in
  flat_map (fun x => match snd x, with_helpers sp helpers (fst x) with
                     | Gfun fd, Some (sg, _) =>
                         if is_in (fst x) assumed || is_library fd then (fst x, sg) :: nil else nil
                     | _, _ => nil end) (prog_defs p).

(** To explain a failure: the first statement that fails, if it is one statement's fault. *)

Fixpoint first_bad (ok: statement -> bool) (s: statement) : option statement :=
  match s with
  | Ssequence s1 s2 | Sifthenelse _ s1 s2 | Sloop s1 s2 =>
      match first_bad ok s1 with Some r => Some r | None => first_bad ok s2 end
  | Sswitch _ sl => bad_case ok sl
  | _ => if ok s then None else Some s
  end
with bad_case (ok: statement -> bool) (sl: labeled_statements) : option statement :=
  match sl with
  | LSnil => None
  | LScons _ s sl => match first_bad ok s with Some r => Some r | None => bad_case ok sl end
  end.

(** The first call that releases what a field held at first, or may hold on some path: see [releases_now]. *)

Section RELEASE.

Variables (sg: fsig) (parms: list type) (vars: locals) (temps: ident -> cls).
Variables (callees: expr -> option (list entry)) (ce: composite_env) (vp: option ident) (still: expr -> bool).

Fixpoint bad_release (s: statement) (w: written_part) : option statement :=
  match s with
  | Scall _ a al => if releases_now sg parms vars temps callees ce w a al then None else Some s
  | Ssequence s1 s2 =>
      match bad_release s1 w with
      | Some r => Some r
      | None => match writes sg parms vars temps callees ce vp still false s1 w with Some w1 => bad_release s2 w1 | None => None end end
  | Sifthenelse a s1 s2 =>
      match bad_release s1 (match tested vp a with Some false => All | _ => refine sg parms vars temps ce true a w end) with
      | Some r => Some r
      | None => bad_release s2 (match tested vp a with Some true => All | _ => refine sg parms vars temps ce false a w end) end
  | Sloop s1 s2 => match bad_release s1 (base w) with Some r => Some r | None => bad_release s2 (base w) end
  | Sswitch _ sl => bad_releases sl w
  | _ => None
  end
with bad_releases (sl: labeled_statements) (w: written_part) : option statement :=
  match sl with
  | LSnil => None
  | LScons _ s sl => match bad_release s w with Some r => Some r | None => bad_releases sl w end
  end.

End RELEASE.

(** The first statement that is not allowed. If there is none, whether the variable for the result
  may keep an old pointer. *)

Inductive reason : Type :=
  | Statement (s: statement)
  | Unwritten
  | Unknown.

Definition explain (sp cl: spec) (p: program) (id: ident) : reason :=
  match sp!id, (prog_defmap p)!id with
  | Some sg, Some (Gfun (Internal f)) =>
      let tab := with_helpers sp (snd (prune (rounds p) sp p (PTree.empty unit)
        (helpers_in sp cl p (reach (S (length (prog_defs p))) p (keys sp) (PTree.empty unit))))) in
      let st := infer_function sg false (prog_comp_env p) f (callees_in tab p) in
      let vars := known (prog_comp_env p) f st in
      match first_bad (body_ok sg (type_of_params (fn_params f)) vars (get_temp st) (callees_in tab p vars)) (fn_body f) with
      | Some s => Statement s
      | None =>
          if fully_written sg vars (get_temp st) (callees_in tab p vars) p f then Unknown
          else match bad_release sg (type_of_params (fn_params f)) vars (get_temp st) (callees_in tab p vars) (prog_comp_env p)
                       (out_param sg f) (plain_primitive p vars) (fn_body f) (Part nil None) with
               | Some s => Statement s
               | None => Unwritten end
      end
  | _, _ => Unknown
  end.

(** ** Inside trusted functions

  The functions of the table for which [Inside] proves nothing, trusted or helpers. *)

Definition trust_table (sp cl: spec) (p: program) : table := with_helpers sp (snd (trust sp cl p)).

Definition careless_in (sp cl: spec) (p: program) : list ident :=
  let (assumed, helpers) := trust sp cl p in
  careless (fun id => is_in id assumed) (with_helpers sp helpers) p.

(** The functions of the table that are assumed to leave behind what [settles] says: those above, and
  the primitives without a definition. *)

Definition unsettled (assumed: ident -> bool) (tab: table) (p: program) : list ident :=
  careless assumed tab p
  ++ flat_map (fun x => match snd x, tab (fst x) with
                        | Gfun (External ef targs tres cc), Some _ =>
                            if assumed (fst x) || is_library (External ef targs tres cc) then fst x :: nil else nil
                        | _, _ => nil end) (prog_defs p).

Definition unsettled_in (sp cl: spec) (p: program) : list ident :=
  let (assumed, helpers) := trust sp cl p in
  unsettled (fun id => is_in id assumed) (with_helpers sp helpers) p.

(** Those among them that release their argument or give it back, as [realloc] does. *)

Definition either_in (sp cl: spec) (p: program) : list ident :=
  filter (fun id => match trust_table sp cl p id with Some (sg, _) => either sg | None => false end)
    (unsettled_in sp cl p).

(** To explain a failure: a statement where the check fails. A condition is shown as an
  empty [if]. *)

Section BLAME.

Variable sg: fsig.
Variable parms: list type.
Variable vars: locals.
Variable temps: ident -> cls.
Variable ce: composite_env.
Variable callees: expr -> option (list entry).
Variable vp: option ident.
Variable direct: expr -> bool.

Fixpoint blame (s: statement) (M: know) : option statement :=
  match s with
  | Ssequence s1 s2 =>
      match flow sg parms vars temps ce callees vp direct s1 M with
      | None => blame s1 M
      | Some r => match nrm r with Some M1 => blame s2 M1 | None => None end
      end
  | Sifthenelse a s1 s2 =>
      if reads_ok sg parms vars temps ce M false a
      then match blame s1 (after_test true a M) with
           | Some r => Some r | None => blame s2 (after_test false a M) end
      else Some (Sifthenelse a Sskip Sskip)
  | Sloop s1 s2 =>
      let try (I: know) := match blame s1 I with
                           | Some r => Some r
                           | None => match flow sg parms vars temps ce callees vp direct s1 I with
                                     | Some r => blame s2 (middle r) | None => None end
                           end in
      match try M with Some r => Some r | None => try (mk_know Gone nil nil None nil) end
  | Sswitch a sl =>
      if reads_ok sg parms vars temps ce M false a
      then match blame_cases sl M with
           | Some r => Some r
           | None => match flow sg parms vars temps ce callees vp direct s M with Some _ => None | None => Some s end end
      else Some (Sswitch a LSnil)
  | _ => match flow sg parms vars temps ce callees vp direct s M with Some _ => None | None => Some s end
  end
with blame_cases (sl: labeled_statements) (M: know) : option statement :=
  match sl with
  | LSnil => None
  | LScons _ s sl => match blame s M with Some r => Some r | None => blame_cases sl M end
  end.

End BLAME.

Definition explain_inside (sp cl: spec) (p: program) (id: ident) : option statement :=
  let (assumed, helpers) := trust sp cl p in
  let tab := with_helpers sp helpers in
  match tab id, (prog_defmap p)!id with
  | Some (sg, h), Some (Gfun (Internal f)) =>
      if is_in id assumed then None else
      let st := infer_function sg h (prog_comp_env p) f (callees_in tab p) in
      let vars := known (prog_comp_env p) f st in
      blame sg (type_of_params (fn_params f)) vars (get_temp st) (prog_comp_env p)
        (callees_in tab p vars) (out_param sg f) (calls_direct (direct_set p) (shadows vars)) (fn_body f) (first_know sg (type_of_params (fn_params f)) (prog_comp_env p) (fn_params f))
  | _, _ => None
  end.

(** ** Soundness *)

Lemma ids_of_in: forall l s id, In id l \/ is_in id s = true ->
  is_in id (fold_left (fun s id => PTree.set id tt s) l s) = true.
Proof.
  induction l as [ | i l]; simpl; intros s id H.
- destruct H; auto; contradiction.
- apply IHl. unfold is_in in *. rewrite PTree.gsspec. destruct (peq id i); auto.
  destruct H as [[H | H] | H]; auto; congruence.
Qed.

Lemma keys_in: forall sp id sg, sp!id = Some sg -> is_in id (ids_of (keys sp)) = true.
Proof.
  intros. apply ids_of_in. left. unfold keys. apply PTree.elements_correct in H.
  apply (in_map fst) in H. exact H.
Qed.

Theorem trust_sound: forall sp cl p,
  (forall id fd sg, In (id, sg) (assumptions sp cl p) -> In (id, Gfun fd) (prog_defs p) ->
     honest_function (globalenv p) fd sg) ->
  honest sp p.
Proof.
  intros sp cl p A.
  assert (B: honest_except (fun id => is_in id (fst (trust sp cl p)))
               (with_helpers sp (snd (trust sp cl p))) p).
  { intros id fd [sg h] IN TB AS. apply (A id); auto. unfold assumptions.
    destruct (trust sp cl p) as [assumed helpers]. apply in_flat_map. exists (id, Gfun fd).
    split; auto. simpl in *. rewrite TB, AS. left; auto. }
  intros id sg b fd SP FS FP.
  assert (TB: forall hs, with_helpers sp hs id = Some (sg, false))
    by (intros; unfold with_helpers; rewrite SP; auto).
  clear A. unfold trust in B. cbv zeta in B.
  destruct (ok_except _ _ p) eqn:OK.
- eapply table_honest; [exact OK | exact B | apply TB | exact FS | exact FP].
- refine (B id fd _ _ (TB _) _).
  + apply (in_prog_defmap (program_of_program p)). apply Genv.find_def_symbol.
    exists b; split; auto. apply Genv.find_funct_ptr_iff; auto.
  + cbn [fst]. rewrite (keys_in _ _ _ SP). reflexivity.
Qed.

Lemma trust_library: forall sp cl p,
  (forall id fd sg, In (id, sg) (assumptions sp cl p) -> In (id, Gfun fd) (prog_defs p) ->
     honest_function (globalenv p) fd sg) ->
  honest_except (fun id => is_in id (fst (trust sp cl p))) (trust_table sp cl p) p.
Proof.
  intros sp cl p A id fd [sg h] IN TB AS. apply (A id); auto. unfold assumptions, trust_table in *.
  destruct (trust sp cl p) as [assumed helpers]. apply in_flat_map. exists (id, Gfun fd).
  split; auto. simpl in *. rewrite TB, AS. left; auto.
Qed.

Lemma unsettled_settled: forall assumed tab p,
  (forall id fd x, In id (unsettled assumed tab p) -> In (id, Gfun fd) (prog_defs p) -> tab id = Some x ->
     settled_function p fd x) ->
  settled_except assumed tab p.
Proof.
  intros assumed tab p S id fd x IN TB H. apply (S id); auto. unfold unsettled. apply in_app_iff.
  destruct H as [H | H]; auto. destruct fd as [f | ef targs tres cc].
- left. unfold careless. apply in_flat_map. exists (id, Gfun (Internal f)). split; auto. simpl in *.
  rewrite TB. rewrite orb_false_r in H. rewrite H. left; auto.
- right. apply in_flat_map. exists (id, Gfun (External ef targs tres cc)). split; auto. cbn [fst snd].
  rewrite TB, H. left; auto.
Qed.

(** If the functions of [careless_in] are careful, and those of [unsettled_in] leave behind what they
  should, all trusted functions are careful. *)

Theorem trust_careful: forall sp cl p,
  (forall id fd sg, In (id, sg) (assumptions sp cl p) -> In (id, Gfun fd) (prog_defs p) ->
     honest_function (globalenv p) fd sg) ->
  (forall id fd x, In id (careless_in sp cl p) -> In (id, Gfun fd) (prog_defs p) ->
     trust_table sp cl p id = Some x -> careful_function (trust_table sp cl p) p fd x) ->
  (forall id fd x, In id (unsettled_in sp cl p) -> In (id, Gfun fd) (prog_defs p) ->
     trust_table sp cl p id = Some x -> settled_function p fd x) ->
  forall id fd sg, sp!id = Some sg -> In (id, Gfun fd) (prog_defs p) ->
  careful_function (trust_table sp cl p) p fd (sg, false).
Proof.
  intros sp cl p A C SE id fd sg SP IN.
  assert (TB: trust_table sp cl p id = Some (sg, false)).
  { unfold trust_table, with_helpers. rewrite SP. auto. }
  pose proof (trust_library _ _ _ A) as LIB.
  assert (C': forall id fd x,
    In id (careless (fun id => is_in id (fst (trust sp cl p))) (trust_table sp cl p) p) ->
    In (id, Gfun fd) (prog_defs p) -> trust_table sp cl p id = Some x ->
    careful_function (trust_table sp cl p) p fd x).
  { intros id' fd' x I. apply C. unfold careless_in, trust_table in *.
    destruct (trust sp cl p). exact I. }
  assert (SE': settled_except (fun id => is_in id (fst (trust sp cl p))) (trust_table sp cl p) p).
  { apply unsettled_settled. intros id' fd' x I. apply SE. unfold unsettled_in, trust_table in *.
    destruct (trust sp cl p). exact I. }
  destruct (ok_except (fun id => is_in id (fst (trust sp cl p))) (trust_table sp cl p) p) eqn:OK.
- eapply table_careful; eauto.
- destruct fd as [f | ]; [ | intros n; eapply external_careful; eauto].
  apply (C' id); auto. unfold careless. apply in_flat_map. exists (id, Gfun (Internal f)).
  split; auto. simpl. rewrite TB.
  assert (K: is_in id (fst (trust sp cl p)) = true).
  { unfold trust, trust_table in *. cbv zeta in *. unfold trust in OK. cbv zeta in OK.
    destruct (ok_except (fun id0 => is_in id0 (fst (search sp cl p)))
                (with_helpers sp (snd (search sp cl p))) p) eqn:Q.
    - congruence.
    - simpl. eapply keys_in; eauto. }
  rewrite K. left; auto.
Qed.

(** ** New memory inside structures

  The functions for which [Filling] proves where new memory goes. Again the search is not verified, and
  [fills_ok] checks its result. It starts from all functions of the table and drops those that fail. Those
  that are assumed to be honest are not considered, unless they have no definition. *)

Fixpoint fill_prune (n: nat) (tab: table) (p: program) (fol: ids) : ids :=
  match n with
  | O => PTree.empty unit
  | S n =>
      let bad := filter (fun x => match snd x, tab (fst x) with
        | Gfun (Internal f), Some e => is_in (fst x) fol && negb (fill_statement (fun id => is_in id fol) tab p e f (fn_body f))
        | _, _ => false end) (prog_defs p) in
      match bad with
      | nil => fol
      | _ => fill_prune n tab p (fold_left (fun s x => PTree.remove (fst x) s) bad fol)
      end
  end.

Definition can_fill (sp cl: spec) (p: program) : ids :=
  let (assumed, helpers) := trust sp cl p in
  let tab := with_helpers sp helpers in
  let start := ids_of (flat_map (fun x => match snd x, tab (fst x) with
    | Gfun fd, Some _ => if is_in (fst x) assumed && negb (is_library fd) then nil else fst x :: nil
    | _, _ => nil end) (prog_defs p)) in
  fill_prune (S (length (prog_defs p))) tab p start.

(** Of those, the ones that the program calls to fill a variable, and what they call. *)

Definition filling (sp cl: spec) (p: program) : ids :=
  let all := can_fill sp cl p in
  let first := filter (followed (fun id => is_in id all) sp) (map fst (prog_defs p)) in
  let needed := reach (S (length (prog_defs p))) p first (PTree.empty unit) in
  let fol := ids_of (filter (fun id => is_in id needed) (map fst (PTree.elements all))) in
  if fills_ok (fun id => is_in id fol) (trust_table sp cl p) p then fol else PTree.empty unit.

(** The functions of the program whose new memory the theorems follow, and those that this assumes something of. *)

Definition followed_in (sp cl: spec) (p: program) : ident -> bool :=
  let fol := filling sp cl p in followed (fun id => is_in id fol) sp.

Definition fill_assumptions (sp cl: spec) (p: program) : list ident :=
  let fol := filling sp cl p in
  flat_map (fun x => match snd x with
                     | Gfun fd => if is_in (fst x) fol && is_library fd then fst x :: nil else nil
                     | _ => nil end) (prog_defs p).

(** To explain a failure: a statement of the function, or of one that it calls. *)

Definition explain_filling (sp cl: spec) (p: program) (id: ident) : option statement :=
  let all := can_fill sp cl p in
  match trust_table sp cl p id, (prog_defmap p)!id with
  | Some e, Some (Gfun (Internal f)) =>
      first_bad (fill_statement (fun id => is_in id all) (trust_table sp cl p) p e f) (fn_body f)
  | _, _ => None
  end.

Lemma trust_ok: forall sp cl p,
  ok_except (fun id => is_in id (fst (trust sp cl p))) (trust_table sp cl p) p = true.
Proof.
  intros. unfold trust_table, trust. cbv zeta.
  destruct (ok_except (fun id => is_in id (fst (search sp cl p))) (with_helpers sp (snd (search sp cl p))) p) eqn:OK;
    [exact OK | ].
  unfold ok_except. apply forallb_forall. intros [id d] _. cbn [fst snd].
  unfold definition_ok, with_helpers. cbn [fst snd]. destruct (sp!id) as [sg | ] eqn:SP.
- rewrite (keys_in _ _ _ SP). auto.
- rewrite PTree.gempty. destruct d; rewrite orb_true_r; auto.
Qed.

Lemma filling_ok: forall sp cl p, fills_ok (fun id => is_in id (filling sp cl p)) (trust_table sp cl p) p = true.
Proof.
  intros. unfold filling. cbv zeta. set (fol := ids_of (filter _ _)).
  destruct (fills_ok (fun id => is_in id fol) (trust_table sp cl p) p) eqn:OK; [exact OK | ].
  apply forallb_forall. intros. unfold is_in. rewrite PTree.gempty. auto.
Qed.

(** If the functions of [fill_assumptions] leave new memory only where their signatures say, those of
  [followed_in] do too. *)

Theorem followed_packs: forall sp cl p,
  (forall id fd sg, In (id, sg) (assumptions sp cl p) -> In (id, Gfun fd) (prog_defs p) ->
     honest_function (globalenv p) fd sg) ->
  (forall id fd x, In id (fill_assumptions sp cl p) -> In (id, Gfun fd) (prog_defs p) ->
     trust_table sp cl p id = Some x -> filling_function (globalenv p) fd x) ->
  packs (followed_in sp cl p) sp p.
Proof.
  intros sp cl p A F.
  eapply fills_packs with (helpers := snd (trust sp cl p)) (assumed := fun id => is_in id (fst (trust sp cl p))).
- apply trust_ok.
- apply trust_library. exact A.
- apply filling_ok.
- intros id fd x IN FO TB LB. apply (F id); auto. unfold fill_assumptions. apply in_flat_map.
  exists (id, Gfun fd). split; auto. cbn [fst snd]. rewrite FO, LB. left; auto.
Qed.
