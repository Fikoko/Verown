(** * Tests of a number that was just stored

  Whether a structure owns its memory is often written in one of its fields:

<<
    h.owns = 0;                            h.owns = 0;
                                           if (h.owns == 0) ; else for (;;) ;
    if (n > 2) {                           if (n > 2) {
      h.data = malloc(4);     becomes        h.data = malloc(4);
      h.owns = 1;                            h.owns = 1;
                                             if (h.owns == 1) ; else for (;;) ;
    }                                      }
    if (h.owns) free(h.data);              if (h.owns) free(h.data);
>>

  The new loops are never reached. [Fields] saves what conditions read from memory, but not what is stored there. Now the first condition about [h.owns] comes directly after the
  assignment, so [Outcomes] knows what the later ones say.

  This is only done for numbers that are written in the program, and for places that a condition or a [switch] of the same function reads: see [noted]. The place has to be a variable, a field of one, or a field of
  what a variable points to. It can be a bit-field.

  ** Answers that are stored

  Something similar is done for conditions about addresses. [p != a && p != b] is written with a variable for the answer:

<<
    if (p != a) t = (bool)(p != b);        if (p != a) { t = (bool)(p != b); if (p != b) t = 1; else t = 0; }
    else t = 0;                 becomes    else t = 0;
    if (t) free(p);                        if (t) free(p);
>>

  The new assignments change nothing, but now there is a way for each answer, so [Outcomes] can tell [if (t)] what was asked. This is only done in functions that compare a pointer
  with the address of a variable: see [about_address].

  ** Numbers that are cleared

  After [memset(&h, 0, sizeof h)], all numbers in [h] are 0. So the same tests follow such a call, for each number in [h] that the function asks for:

<<
    memset(&h, 0, sizeof h);    becomes    memset(&h, 0, sizeof h); if (h.owns == 0) ; else for (;;) ;
>>

  CompCert does not say what [memset] does. That it leaves 0 is an assumption: see [leaves_zero]. It is only needed if there is such a test: see [cleared_well].

  The theorem [stored_covers] says that each run of the program is one of the new one, with the same memory and variables. It assumes nothing else. *)

From Stdlib Require Import String.
From compcert Require Import Coqlib Maps Errors AST Integers Values Memory Globalenvs Events.
From compcert Require Import Smallstep Linking Ctypes Cop Clight.
From Verown Require Import Loose Plain Conditions.
From Verown Require Fields Echoes Inlined Rooms.
From Verown Require Import ClightMonitor Checker Provenance Frames Escape Runs Promises Reach Leaks Failures Failed.
Import Plain Promises Loose Failures.
Local Open Scope list_scope.

(** ** The new statements *)

Definition same_number (a c: expr) : expr := Ebinop Oeq a c (Tint I32 Signed noattr).

Definition check_number (a c: expr) : statement := Sifthenelse (same_number a c) Sskip (Sloop Sskip Sskip).

(** What the place [a] holds after [w] was stored there: a bit-field only keeps the bits that it has. *)

Definition held (ce: composite_env) (a: expr) (w: val) : option val :=
  match Fields.spot ce a, access_mode (typeof a), w with
  | Some (_, _, _, Full), By_value chunk, _ => Some (Val.load_result chunk w)
  | Some (_, _, _, Bits sz sg _ width), _, Vint n => Some (Vint (bitfield_normalize sz sg width n))
  | _, _, _ => None end.

(** The constant for [v], and whether a place of type [ty] that holds [w] is equal to it. *)

Definition constant_for (v: val) (ty: type) : option expr :=
  match v with Vint n => Some (Econst_int n ty) | Vlong n => Some (Econst_long n ty) | _ => None end.

Definition is_same (w: val) (ty: type) (v: val) (ty': type) : bool :=
  whole ty && whole ty' && match sem_binary_operation (PTree.empty _) Oeq w ty v ty' Mem.empty with Some (Vint n) => negb (Int.eq n Int.zero) | _ => false end.

(** The number that [a] holds after [a = b], as it is written in [b] if it is the same. It is another one if the constant is too large for the place, or for [1] in a bit-field with a sign and only one bit. *)

Definition told (ce: composite_env) (a b: expr) : option expr :=
  if Echoes.simple a && whole (typeof a) then
    match literal_of b with
    | Some v =>
        match sem_cast v (typeof b) (typeof a) Mem.empty with
        | Some w =>
            match held ce a w with
            | Some h => if is_same h (typeof a) v (typeof b) then constant_for v (typeof b) else if is_same h (typeof a) h (Tint I32 Signed noattr) then constant_for h (Tint I32 Signed noattr) else None
            | None => None end
        | None => None end
    | None => None end
  else None.

(** What is written after an assignment. *)

Inductive extra : Type :=
  | Number (a c: expr)          (**r it stored [c] in [a] *)
  | Answer (x: ident) (c: expr)  (**r it stored the answer of [c] in [x] *)
  | Zeros (l: list expr).        (**r it cleared the structure with these numbers *)

Definition truth_number (n: int) : expr := Econst_int n (Tint I32 Signed noattr).

Definition are_zero (l: list expr) : statement := fold_right (fun a s => Ssequence (check_number a (truth_number Int.zero)) s) Sskip l.

Definition written (w: extra) : statement :=
  match w with
  | Number a c => check_number a c
  | Answer x c => Sifthenelse c (Sset x (truth_number Int.one)) (Sset x (truth_number Int.zero))
  | Zeros l => are_zero l end.

Section TELL.

Variable W: statement -> option extra.

Fixpoint tell (s: statement) : statement :=
  match s with
  | Sassign _ _ | Sset _ _ | Scall _ _ _ => match W s with Some w => Ssequence s (written w) | None => s end
  | Ssequence s1 s2 => Ssequence (tell s1) (tell s2)
  | Sifthenelse a s1 s2 => Sifthenelse a (tell s1) (tell s2)
  | Sloop s1 s2 => Sloop (tell s1) (tell s2)
  | Sswitch a sl => Sswitch a (tell_cases sl)
  | Slabel l s => Slabel l (tell s)
  | _ => s end
with tell_cases (sl: labeled_statements) : labeled_statements :=
  match sl with LSnil => LSnil | LScons c s sl => LScons c (tell s) (tell_cases sl) end.

End TELL.

(** What the [switch]es read. *)

Fixpoint switched (s: statement) : list expr :=
  match s with
  | Ssequence s1 s2 | Sloop s1 s2 | Sifthenelse _ s1 s2 => switched s1 ++ switched s2
  | Sswitch a sl => Fields.read_by a ++ switched_in sl
  | Slabel _ s => switched s
  | _ => nil end
with switched_in (sl: labeled_statements) : list expr :=
  match sl with LSnil => nil | LScons _ s sl => switched s ++ switched_in sl end.

(** Whether a condition or a [switch] of the function reads this place. *)

Definition noted (ce: composite_env) (l: list expr) (a b: expr) : option expr := match told ce a b with Some c => if Fields.among a l then Some c else None | None => None end.

(** Comparisons of a pointer with the address of a variable, or of a part of one. *)

Fixpoint is_address (a: expr) : bool :=
  match a with
  | Evar _ (Tarray _ _ _) | Eaddrof (Evar _ _) _ | Efield _ _ (Tarray _ _ _) | Eaddrof (Efield _ _ _) _ => true
  | Ecast a (Tpointer _ _) => is_address a
  | _ => false end.

Definition points (a: expr) : bool := match typeof a with Tpointer _ _ | Tarray _ _ _ => true | _ => false end.

Fixpoint about_address (a: expr) : bool :=
  match a with
  | Ebinop (Oeq | One) a b _ => points a && points b && (is_address a || is_address b)
  | Eunop Onotbool a _ | Ecast a (Tint _ _ _) => about_address a
  | _ => false end.

(** Whether a pointer is [NULL]. *)

Fixpoint about_null (a: expr) : bool :=
  match a with
  | Ebinop (Oeq | One) a b _ => points a && is_null b || points b && is_null a
  | Eunop Onotbool a _ | Ecast a (Tint _ _ _) => about_null a
  | _ => points a end.

(** The condition whose answer [x = a] stores. *)

Definition answer (x: ident) (a: expr) : option expr :=
  let c := match a with
    | Ecast c (Tint IBool _ _) => Some c
    | Ebinop (Oeq | One) _ _ (Tint I32 Signed (mk_attr false None)) => Some a
    | _ => None end in
  match c with Some c => if Inlined.mentions (PTree.set x tt (PTree.empty _)) c then None else Some c | None => None end.

(** Whether the function asks for the address of a variable anywhere. *)

Fixpoint asks_address (s: statement) : bool :=
  match s with
  | Sset _ a => about_address a
  | Ssequence s1 s2 | Sloop s1 s2 => asks_address s1 || asks_address s2
  | Sifthenelse a s1 s2 => about_address a || asks_address s1 || asks_address s2
  | Sswitch _ sl => asks_address_in sl
  | Slabel _ s => asks_address s
  | _ => false end
with asks_address_in (sl: labeled_statements) : bool :=
  match sl with LSnil => false | LScons _ s sl => asks_address s || asks_address_in sl end.

(** *** What [memset] leaves *)

(** Where [a] is, if it is a part of the structure [h]. *)

Fixpoint part (ce: composite_env) (h: ident) (th: type) (a: expr) : option (Z * bitfield) :=
  match a with
  | Evar x ty => if Pos.eqb x h && proj_sumbool (type_eq ty th) then Some (0, Full) else None
  | Efield b i _ =>
      match part ce h th b, typeof b with
      | Some (d, Full), Tstruct id _ =>
          match ce!id with
          | Some co => match field_offset ce i (co_members co) with OK (d', bf) => Some (d + d', bf) | Error _ => None end
          | None => None end
      | _, _ => None end
  | _ => None end.

(** The bytes that are read for it. *)

Definition chunk_at (ty: type) (bf: bitfield) : option memory_chunk :=
  match bf with
  | Full => match access_mode ty with By_value c => Some c | _ => None end
  | Bits sz sg pos width =>
      match ty with
      | Tint sz' sg' _ =>
          if (0 <=? pos) && (0 <? width) && (width <=? bitsize_intsize sz) && (pos + width <=? bitsize_carrier sz)
             && proj_sumbool (intsize_eq sz' sz) && proj_sumbool (signedness_eq sg' (if zlt width (bitsize_intsize sz) then Signed else sg))
          then Some (chunk_for_carrier sz) else None
      | _ => None end end.

Definition integer_chunk (c: memory_chunk) : bool :=
  match c with Mbool | Mint8signed | Mint8unsigned | Mint16signed | Mint16unsigned | Mint32 | Mint64 => true | _ => false end.

Definition zero_in (c: memory_chunk) : val := match c with Mint64 => Vlong Int64.zero | _ => Vint Int.zero end.

(** What is assumed of [memset]: after a call with 0, all numbers in this memory are 0. *)

Definition leaves_zero : Prop := forall sg ge0 b o n m t v m',
  external_call (EF_external "memset" sg) ge0 (Vptr b o :: Vint Int.zero :: Vptrofs n :: nil) m t v m' ->
  forall c x, integer_chunk c = true -> Ptrofs.unsigned o <= x -> x + size_chunk c <= Ptrofs.unsigned o + Ptrofs.unsigned n -> (align_chunk c | x) ->
  Mem.load c m' b x = Some (zero_in c).

(** Whether [a] is a number in the structure [h]. *)

Definition number_of_it (ce: composite_env) (h: ident) (th: type) (a: expr) : bool :=
  match part ce h th a with
  | Some (d, bf) =>
      match chunk_at (typeof a) bf with
      | Some c => integer_chunk c && is_same (zero_in c) (typeof a) (Vint Int.zero) (Tint I32 Signed noattr) && (0 <=? d) && (d + size_chunk c <=? sizeof ce th) && (sizeof ce th <=? Ptrofs.max_unsigned)
          && (if Zdivide_dec (align_chunk c) d then true else false)
      | None => false end
  | None => false end.

Fixpoint its_name (a: expr) : option (ident * type) :=
  match a with Eaddrof (Evar h th) _ => Some (h, th) | Ecast a _ => its_name a | _ => None end.

(** [zs]: the names of [memset]. *)

Definition cleared_room (zs: list ident) (f: function) (h: ident) (th: type) : Rooms.room :=
  Rooms.mk_room h th h Tvoid 0 h (filter (fun y => negb (proj_sumbool (in_dec peq y (var_names (fn_vars f))))) zs).

Definition clears_now (zs: list ident) (ce: composite_env) (l: list expr) (f: function) (s: statement) : option extra :=
  match s with
  | Scall _ _ (a :: _) =>
      match its_name a with
      | Some (h, th) =>
          if Rooms.clearing (Some (cleared_room zs f h th)) s && (if in_dec Rooms.same_variable (h, th) (fn_vars f) then true else false) then
            match nodup expr_eq (filter (number_of_it ce h th) l) with nil => None | l => Some (Zeros l) end
          else None
      | None => None end
  | _ => None end.

Definition tests_in (zs: list ident) (ce: composite_env) (f: function) : statement -> option extra :=
  let l := Fields.asked_by f ++ switched (fn_body f) in let here := asks_address (fn_body f) in
  fun s => match s with
    | Sassign a b => option_map (Number a) (noted ce l a b)
    | Sset x a => if here then match answer x a with Some c => if about_address c || about_null c then Some (Answer x c) else None | None => None end else None
    | Scall _ _ _ => match zs with nil => None | _ => clears_now zs ce l f s end
    | _ => None end.

Definition tell_function (zs: list ident) (ce: composite_env) (f: function) : function :=
  {| fn_return := fn_return f; fn_callconv := fn_callconv f; fn_params := fn_params f; fn_vars := fn_vars f; fn_temps := fn_temps f; fn_body := tell (tests_in zs ce f) (fn_body f) |}.

Definition tell_fundef (zs: list ident) (ce: composite_env) (fd: fundef) : fundef := match fd with Internal f => Internal (tell_function zs ce f) | _ => fd end.

(** The numbers that get such a test, with the functions. *)

Fixpoint zeroed (W: statement -> option extra) (s: statement) : list expr :=
  match s with
  | Scall _ _ _ => match W s with Some (Zeros l) => l | _ => nil end
  | Ssequence s1 s2 | Sloop s1 s2 | Sifthenelse _ s1 s2 => zeroed W s1 ++ zeroed W s2
  | Sswitch _ sl => zeroed_in W sl
  | Slabel _ s => zeroed W s
  | _ => nil end
with zeroed_in (W: statement -> option extra) (sl: labeled_statements) : list expr :=
  match sl with LSnil => nil | LScons _ s sl => zeroed W s ++ zeroed_in W sl end.

Definition zeroed_with (zs: list ident) (p: program) : list (ident * expr) :=
  flat_map (fun d => match snd d with Gfun (Internal f) => map (fun a => (fst d, a)) (zeroed (tests_in zs (prog_comp_env p) f) (fn_body f)) | _ => nil end) (prog_defs p).

(** The names of [memset], if there is a test after any call of it. *)

Definition zeroing (p: program) : list ident :=
  match Rooms.setters p with
  | nil => nil
  | zs => match zeroed_with zs p with nil => nil | _ => zs end end.

Definition zeroed_numbers (p: program) : list (ident * expr) := match Rooms.setters p with nil => nil | zs => zeroed_with zs p end.

(** What the theorem below needs. *)

Definition cleared_well (p: program) : Prop := zeroing p = nil \/ leaves_zero.

Definition stored (p: program) : program :=
  {| prog_defs := (let F := tell_fundef (zeroing p) (prog_comp_env p) in map (transform_program_globdef F) (prog_defs p));
     prog_public := prog_public p; prog_main := prog_main p; prog_types := prog_types p;
     prog_comp_env := prog_comp_env p; prog_comp_env_eq := prog_comp_env_eq p |}.

(** ** Each run *)

Section STORED.

Variable p: program.

Local Notation ge := (globalenv p).
Local Notation tge := (globalenv (stored p)).
Local Notation fdef := (tell_fundef (zeroing p) (prog_comp_env p)).
Local Notation new := (tell_function (zeroing p) (prog_comp_env p)).
Local Notation asks_in := (tests_in (zeroing p) (prog_comp_env p)).

Hypothesis LZ: cleared_well p.

Lemma progmatch: match_program (fun _ f tf => tf = fdef f) eq (program_of_program p) (program_of_program (stored p)).
Proof. exact (match_transform_program fdef (program_of_program p)). Qed.

Lemma same_symbols: forall x, Genv.find_symbol tge x = Genv.find_symbol ge x.
Proof. exact (Genv.find_symbol_transf progmatch). Qed.

Definition same_eval := keep_eval ge tge eq_refl same_symbols.
Definition same_evals := keep_evals ge tge eq_refl same_symbols.
Definition same_alloc := keep_alloc ge tge eq_refl.
Definition same_assign := keep_assign ge tge eq_refl.

Lemma same_type: forall fd, type_of_fundef (fdef fd) = type_of_fundef fd.
Proof. destruct fd; reflexivity. Qed.

Lemma same_received: forall fd tys vl, received (fdef fd) tys vl = received fd tys vl.
Proof. destruct fd; reflexivity. Qed.

Lemma entry_same: forall f vargs m e le m1, function_entry2 ge f vargs m e le m1 -> function_entry2 tge (new f) vargs m e le m1.
Proof. intros * E. inv E. constructor; auto using same_alloc. Qed.

Lemma reads_to: forall e le m a a', reads ge e le m a a' -> reads tge e le m a a'.
Proof.
  induction 1; try (econstructor; eauto; fail).
- eapply reads_answer; eauto; apply same_eval; auto.
- eapply reads_pointer; eauto; apply same_eval; auto.
Qed.

Lemma reads_list_to: forall e le m al al', list_forall2 (reads ge e le m) al al' -> list_forall2 (reads tge e le m) al al'.
Proof. induction 1; constructor; auto using reads_to. Qed.

Lemma reads_in_to: forall e le m s s1, reads_in ge e le m s s1 -> reads_in tge e le m s s1.
Proof. induction 1; constructor; auto using reads_to, reads_list_to. Qed.

(** *** The number is there *)

Lemma simple_again: forall e le m1 m2 q, Echoes.simple q = true -> forall b o bf, Clight.eval_lvalue ge e le m1 q b o bf -> Clight.eval_lvalue ge e le m2 q b o bf.
Proof.
  intros e le m1 m2. induction q; intros SI * L; try discriminate SI; simpl in SI.
- inv L; [apply eval_Evar_local | apply eval_Evar_global]; auto.
- destruct q; try discriminate SI. inv L.
  match goal with X: Clight.eval_expr _ _ _ _ (Etempvar _ _) _ |- _ => inv X; [ | match goal with Y: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Y end] end.
  constructor. constructor. assumption.
- apply andb_true_iff in SI. destruct SI as [SI AM]. destruct (access_mode (typeof q)) eqn:A; try discriminate AM.
  assert (X: forall b o, Clight.eval_expr ge e le m1 q (Vptr b o) -> Clight.eval_expr ge e le m2 q (Vptr b o)).
  { intros * EV. inv EV; try discriminate SI. match goal with Z: deref_loc _ _ _ _ _ _ |- _ => inv Z; try congruence end.
    - eapply eval_Elvalue; [apply IHq; eassumption | apply deref_loc_copy; assumption].
    - match goal with Z: load_bitfield _ _ _ _ _ _ _ _ |- _ => inv Z end; simpl in *; congruence. }
  inv L; [eapply eval_Efield_struct | eapply eval_Efield_union]; eauto.
Qed.

Lemma simple_reads: forall e le m q q', Echoes.simple q = true -> reads ge e le m q q' -> q' = q.
Proof.
  intros e le m. induction q; intros q' SI R; try discriminate SI; simpl in SI.
- inv R; reflexivity.
- destruct q; try discriminate SI. inv R; auto. match goal with X: reads _ _ _ _ (Etempvar _ _) _ |- _ => inv X end. reflexivity.
- apply andb_true_iff in SI. destruct SI as [SI _]. inv R; auto. f_equal. auto.
Qed.

Lemma is_same_right: forall w ty v ty' c a, is_same w ty v ty' = true -> constant_for v ty' = Some c -> typeof a = ty -> forall e le m, Clight.eval_expr ge e le m a w ->
  exists x, Clight.eval_expr ge e le m (same_number a c) x /\ bool_val x (typeof (same_number a c)) m = Some true.
Proof.
  unfold is_same. intros * H C <- * EV. rewrite !andb_true_iff in H. destruct H as ((W1 & W2) & H).
  destruct (sem_binary_operation _ _ _ _ _ _ _) as [[ | n | | | | ] | ] eqn:OP in H; try discriminate H.
  assert (NU: Clight.eval_expr ge e le m c v /\ typeof c = ty') by (destruct v; inv C; split; constructor). destruct NU as [NU TN].
  exists (Vint n). split.
- eapply eval_Ebinop; [exact EV | exact NU | ]. rewrite TN, <- OP. apply whole_operation; auto.
- simpl. apply negb_true_iff in H. unfold bool_val; simpl. rewrite H. reflexivity.
Qed.

Lemma held_right: forall e le m a loc ofs bf w m' h, Echoes.simple a = true -> held (prog_comp_env p) a w = Some h -> whole (typeof a) = true -> Clight.eval_lvalue ge e le m a loc ofs bf ->
  assign_loc ge (typeof a) m loc ofs bf w m' -> Clight.eval_expr ge e le m' a h.
Proof.
  unfold held. intros * SI H WH LV AL. destruct (Fields.spot _ a) as [[[[? ?] ?] bf1] | ] eqn:SP; [ | discriminate H].
  destruct (Fields.spot_at ge e le m a _ _ _ _ SP _ _ _ (proj2 (eval_strict ge e le m) _ _ _ _ LV)) as [-> _].
  eapply eval_Elvalue; [eapply simple_again; eassumption | ]. destruct bf1 as [ | sz sg pos width].
- destruct (access_mode (typeof a)) as [chunk | | | ] eqn:AM; try discriminate H. inv H. inv AL; try congruence.
  match goal with X: Mem.storev _ _ _ _ = _ |- _ => rename X into SX end. assert (chunk0 = chunk) by congruence. subst chunk0.
  eapply deref_loc_value; [eassumption | ]. simpl in SX |- *. destruct (zle _ _); [exact (Mem.load_store_same _ _ _ _ _ _ SX) | discriminate SX].
- inv AL. match goal with X: store_bitfield _ _ _ _ _ _ _ _ _ _ |- _ => inv X end.
  assert (H': h = Vint (bitfield_normalize sz sg width n)) by congruence. subst h. apply deref_loc_bitfield.
  match goal with X: Mem.storev _ _ _ _ = _ |- _ => rename X into SX end.
  destruct (Fields.carrier_bits sz pos width c n) as (x & E & _); try lia. rewrite <- (Fields.extract_stored sz sg pos width c n x) by (auto; lia).
  econstructor; eauto. simpl in SX |- *. destruct (zle _ _); [ | discriminate SX]. rewrite <- E. exact (Mem.load_store_same _ _ _ _ _ _ SX).
Qed.

Lemma number_there: forall e le m a b b' c loc ofs bf v2 v m', told (prog_comp_env p) a b = Some c -> Clight.eval_lvalue ge e le m a loc ofs bf ->
  reads ge e le m b b' -> Clight.eval_expr ge e le m b' v2 -> sem_cast v2 (typeof b) (typeof a) m = Some v -> assign_loc ge (typeof a) m loc ofs bf v m' ->
  exists w, Clight.eval_expr ge e le m' (same_number a c) w /\ bool_val w (typeof (same_number a c)) m' = Some true.
Proof.
  unfold told. intros * H LV RB EV SC AL. destruct (Echoes.simple a && whole (typeof a)) eqn:SI; [ | discriminate H]. apply andb_true_iff in SI. destruct SI as [SI WH].
  destruct (literal_of b) as [v0 | ] eqn:LI; [ | discriminate H]. destruct (literal_right _ _ LI) as (ST & _ & _ & ON).
  assert (v2 = v0) by (eapply ON; eapply (proj1 (reads_eval _ _ _ _ _ _ RB)); exact EV). subst v2.
  destruct (sem_cast v0 (typeof b) (typeof a) Mem.empty) as [w0 | ] eqn:SC0; [ | discriminate H].
  assert (v = w0) by (pose proof (Conditions.whole_casts _ _ (Conditions.steady_whole _ ST) WH _ _ _ _ _ SC SC0); congruence). subst w0.
  destruct (held _ a v) as [h | ] eqn:HE; [ | discriminate H]. pose proof (held_right _ _ _ _ _ _ _ _ _ _ SI HE WH LV AL) as EH.
  destruct (is_same h (typeof a) v0 (typeof b)) eqn:S1; [eapply is_same_right; eauto | ].
  destruct (is_same h (typeof a) h _) eqn:S2; [eapply is_same_right; eauto | discriminate H].
Qed.

(** *** The number is 0 *)

Lemma part_at: forall e le m h th b, e!h = Some (b, th) -> forall a d bf, part (prog_comp_env p) h th a = Some (d, bf) -> Clight.eval_lvalue ge e le m a b (Ptrofs.repr d) bf.
Proof.
  intros * E. induction a; intros * P; try discriminate P; cbn [part] in P.
- destruct (_ && _) eqn:C in P; inv P. apply andb_true_iff in C. destruct C as [C1 C2]. apply Pos.eqb_eq in C1. apply proj_sumbool_true in C2. subst. apply eval_Evar_local. exact E.
- destruct (part _ h th a) as [[d0 [ | ]] | ]; try discriminate P. destruct (typeof a) as [ | | | | | | | id at1 | ] eqn:T; try discriminate P. destruct (_ ! id) as [co | ] eqn:C; [ | discriminate P].
  destruct (field_offset _ _ _) as [[d' bf'] | ] eqn:O; inv P.
  replace (Ptrofs.repr (d0 + d')) with (Ptrofs.add (Ptrofs.repr d0) (Ptrofs.repr d')) by (rewrite Ptrofs.add_unsigned; apply Ptrofs.eqm_samerepr; apply Ptrofs.eqm_add; apply Ptrofs.eqm_sym, Ptrofs.eqm_unsigned_repr).
  eapply eval_Efield_struct; [ | exact T | exact C | exact O]. eapply eval_Elvalue; [apply IHa; reflexivity | apply deref_loc_copy; rewrite T; reflexivity].
Qed.

Lemma no_bits: forall sz sg pos width, 0 < width -> bitfield_extract sz sg pos width Int.zero = Int.zero.
Proof.
  intros * W. unfold bitfield_extract, Int.unsigned_bitfield_extract, Int.signed_bitfield_extract.
  assert (Z: forall y, Int.shru Int.zero y = Int.zero).
  { intros. apply Int.same_bits_eq. intros i I. rewrite Int.bits_shru, !Int.bits_zero by auto. destruct (zlt _ _); reflexivity. }
  rewrite Z. destruct (_ || _); apply Int.same_bits_eq; intros i I; [rewrite Int.bits_zero_ext by lia; destruct (zlt _ _); auto; rewrite Int.bits_zero; reflexivity | rewrite Int.bits_sign_ext by lia; rewrite !Int.bits_zero; reflexivity].
Qed.

Lemma zero_there: forall sg vargs m0 t v m e le h th b a, leaves_zero -> external_call (EF_external "memset" sg) ge vargs m0 t v m ->
  vargs = Vptr b Ptrofs.zero :: Vint Int.zero :: Vptrofs (Ptrofs.repr (sizeof ge th)) :: nil -> e!h = Some (b, th) -> number_of_it (prog_comp_env p) h th a = true ->
  exists w, Clight.eval_expr ge e le m (same_number a (truth_number Int.zero)) w /\ bool_val w (typeof (same_number a (truth_number Int.zero))) m = Some true.
Proof.
  unfold number_of_it. intros * Z EC -> E N. destruct (part _ h th a) as [[d bf] | ] eqn:P; [ | discriminate N]. destruct (chunk_at _ bf) as [c | ] eqn:C; [ | discriminate N].
  rewrite !andb_true_iff in N. destruct N as [[[[[N1 N2] N3] N4] N5] N6]. apply Z.leb_le in N3, N4, N5. destruct (Zdivide_dec _ _) as [AL | ]; [ | discriminate N6].
  change (sizeof (prog_comp_env p) th) with (sizeof ge th) in *. pose proof (sizeof_pos ge th). pose proof (size_chunk_pos c).
  assert (L: Mem.load c m b d = Some (zero_in c)).
  { eapply Z; [exact EC | exact N1 | rewrite Ptrofs.unsigned_zero; lia | rewrite Ptrofs.unsigned_zero, Ptrofs.unsigned_repr; lia | exact AL]. }
  assert (LV: Mem.loadv c m (Vptr b (Ptrofs.repr d)) = Some (zero_in c)).
  { simpl. rewrite Ptrofs.unsigned_repr by lia. rewrite zle_true; [exact L | ]. unfold Ptrofs.max_unsigned in N5. lia. }
  eapply is_same_right; [exact N2 | reflexivity | reflexivity | ]. eapply eval_Elvalue; [eapply part_at; eauto | ].
  destruct bf as [ | sz sg1 pos width]; cbn [chunk_at] in C.
- destruct (access_mode (typeof a)) eqn:AM; inv C. eapply deref_loc_value; eauto.
- destruct (typeof a) as [ | sz' sg' at1 | | | | | | | ]; try discriminate C. destruct (_ && _) eqn:B in C; inv C. rewrite !andb_true_iff in B. destruct B as [[[[[B1 B2] B3] B4] B5] B6].
  apply Z.leb_le in B1, B3, B4. apply Z.ltb_lt in B2. apply proj_sumbool_true in B5, B6. subst sz' sg'.
  assert (Z0: zero_in (chunk_for_carrier sz) = Vint Int.zero) by (destruct sz; reflexivity). rewrite Z0 in *. apply deref_loc_bitfield.
  rewrite <- (no_bits sz sg1 pos width B2). econstructor; eauto.
Qed.

(** *** The variables of a function *)

Definition fits (f: function) (e: env) : Prop :=
  (forall x, ~ In x (var_names (fn_vars f)) -> e!x = None) /\ forall x ty, In (x, ty) (fn_vars f) -> exists b, e!x = Some (b, ty).

Lemma entry_fits: forall f vargs m e le m1, function_entry2 ge f vargs m e le m1 -> fits f e.
Proof.
  intros * EN. inv EN. split.
- intros x N. eapply (Rooms.keeps_name (1%positive, 1%positive)); [eassumption | exact N | apply PTree.gempty].
- intros x ty I. revert H H2 I. generalize (fn_vars f) empty_env. intros vars e0 ND AL. revert ND. induction AL; intros ND I; [destruct I | ].
  cbn in ND. inv ND. destruct I as [I | I]; [inv I | auto]. exists b1. eapply (Rooms.keeps_name (1%positive, 1%positive)); [exact AL | assumption | apply PTree.gss].
Qed.

(** *** The same answer again *)

Lemma equality_answers: forall op v1 ty1 v2 ty2 m v, is_equality op = true -> sem_binary_operation ge op v1 ty1 v2 ty2 m = Some v -> exists b, v = Val.of_bool b.
Proof.
  intros * OP U. assert (U': sem_cmp (equality op) v1 ty1 v2 ty2 m = Some v) by (destruct op; try discriminate OP; exact U). clear U OP.
  assert (P: forall c x y, cmp_ptr m c x y = Some v -> exists b, v = Val.of_bool b).
  { unfold cmp_ptr. intros * C. destruct Archi.ptr64; match type of C with option_map _ ?o = _ => destruct o end; inv C; eauto. }
  unfold sem_cmp in U'. destruct (classify_cmp ty1 ty2); eauto;
  try (destruct v2; try discriminate U'; try (destruct Archi.ptr64; try discriminate U'); eauto; fail); try (destruct v1; try discriminate U'; try (destruct Archi.ptr64; try discriminate U'); eauto; fail).
  unfold sem_binarith in U'. destruct (sem_cast v1 _ _ _) as [x | ]; [ | discriminate U']. destruct (sem_cast v2 _ _ _) as [y | ]; [ | discriminate U'].
  destruct (classify_binarith ty1 ty2); try discriminate U'; destruct x; try discriminate U'; destruct y; try discriminate U'; inv U'; eauto.
Qed.

Lemma equality_reads: forall e le m op a b ty a' v, is_equality op = true -> reads ge e le m (Ebinop op a b ty) a' -> Clight.eval_expr ge e le m a' v -> exists r, v = Val.of_bool r.
Proof.
  intros * OP R EV.
  assert (D: forall a b, Clight.eval_expr ge e le m (Ebinop op a b ty) v -> exists r, v = Val.of_bool r).
  { intros * E. inv E; [eapply equality_answers; eauto | match goal with X: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end]. }
  inv R; eauto.
- match goal with X: any_answer _ _ _ _ _ _ |- _ => destruct X as (_ & X & _); rename X into AA end. match goal with X: constant _ _ = _ |- _ => rename X into CO end.
  assert (X: exists r, v0 = Val.of_bool r) by (destruct op; try discriminate OP; destruct AA as [-> | [-> _]]; first [exists true; reflexivity | exists false; reflexivity]).
  destruct X as [r ->]. exists r. destruct r; inv CO; inv EV; try reflexivity; match goal with X: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end.
- match goal with X: In _ (sources _ _ _ _ _) |- _ => destruct op; try discriminate OP; destruct X end.
Qed.

Lemma cast_to_bool: forall v ty sg at1 m, sem_cast v ty (Tint IBool sg at1) m = sem_cast v ty (Tint IBool Signed noattr) m.
Proof. intros. destruct ty as [ | [] | | [] | | | | | ]; reflexivity. Qed.

Lemma same_answer: forall e le m x a a' v c, answer x a = Some c -> reads ge e le m a a' -> Clight.eval_expr ge e le m a' v ->
  exists c' w b, reads ge e (PTree.set x v le) m c c' /\ Clight.eval_expr ge e (PTree.set x v le) m c' w /\ bool_val w (typeof c) m = Some b /\ v = Val.of_bool b.
Proof.
  unfold answer. intros * AN R EV. set (N := PTree.set x tt (PTree.empty unit)) in *.
  assert (AG: Inlined.agree N le (PTree.set x v le)).
  { intros y NY. rewrite PTree.gso; auto. intros ->. unfold Inlined.is_new, N in NY. rewrite PTree.gss in NY. discriminate NY. }
  assert (K: forall c' w b, Inlined.mentions N c = false -> reads ge e le m c c' -> Clight.eval_expr ge e le m c' w -> bool_val w (typeof c) m = Some b -> v = Val.of_bool b ->
    exists c' w b, reads ge e (PTree.set x v le) m c c' /\ Clight.eval_expr ge e (PTree.set x v le) m c' w /\ bool_val w (typeof c) m = Some b /\ v = Val.of_bool b).
  { intros * MN RC EC BC VB. destruct (Inlined.old_reads ge ge N eq_refl (fun _ => eq_refl) _ _ _ _ _ _ AG RC MN) as [RC' MN'].
    exists c', w, b. repeat split; auto. eapply (proj1 (Inlined.old_eval ge ge N eq_refl (fun _ => eq_refl) _ _ _ _ AG)); eauto. }
  destruct a; try discriminate AN.
- destruct (match b with Oeq | One => _ | _ => None end) as [c1 | ] eqn:M in AN; [ | discriminate AN].
  assert (X: is_equality b = true /\ t = Tint I32 Signed noattr /\ c1 = Ebinop b a1 a2 t).
  { destruct b; try discriminate M; destruct t as [ | [] [] [[] []] | | | | | | | ]; inv M; repeat split. }
  destruct X as (OP & -> & ->). destruct (Inlined.mentions _ _) eqn:MN in AN; [discriminate AN | ]. inv AN.
  destruct (equality_reads _ _ _ _ _ _ _ _ _ OP R EV) as [r V]. eapply K; eauto. subst v. destruct r; reflexivity.
- destruct (match t with Tint _ _ _ => _ | _ => None end) as [c1 | ] eqn:M in AN; [ | discriminate AN].
  assert (X: (exists sg at1, t = Tint IBool sg at1) /\ c1 = a) by (destruct t as [ | [] | | | | | | | ]; inv M; split; eauto). destruct X as [(sg & at1 & ->) ->].
  destruct (Inlined.mentions _ _) eqn:MN in AN; [discriminate AN | ]. inv AN.
  assert (X: exists c', a' = Ecast c' (Tint IBool sg at1) /\ reads ge e le m c c') by (inv R; eexists; split; [reflexivity | constructor | reflexivity | assumption]). destruct X as (c' & -> & RC).
  inv EV; [ | match goal with X: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
  match goal with X: sem_cast _ _ _ _ = _ |- _ => rewrite cast_to_bool, cast_bool_bool_val, (reads_type _ _ _ _ _ _ RC) in X; destruct (bool_val _ _ _) as [r | ] eqn:B in X; inv X end.
  eapply K; eauto.
Qed.

(** *** Statements *)

Lemma cases_seq: forall W sl, tell W (seq_of_labeled_statement sl) = seq_of_labeled_statement (tell_cases W sl).
Proof. induction sl; simpl; congruence. Qed.

Lemma cases_select: forall W n sl, select_switch n (tell_cases W sl) = tell_cases W (select_switch n sl).
Proof.
  intros.
  assert (D: forall sl, select_switch_default (tell_cases W sl) = tell_cases W (select_switch_default sl)).
  { induction sl0 as [ | [c | ] s sl0 IH]; simpl; auto. }
  assert (Q: forall sl, select_switch_case n (tell_cases W sl) = option_map (tell_cases W) (select_switch_case n sl)).
  { induction sl0 as [ | [c | ] s sl0 IH]; simpl; auto. destruct (zeq c n); auto. }
  unfold select_switch. rewrite Q, D. destruct (select_switch_case n sl); reflexivity.
Qed.

(** [after W k k']: [k'] is written for [k]. *)

Inductive after : (statement -> option extra) -> cont -> cont -> Prop :=
  | after_stop: forall W, after W Kstop Kstop
  | after_call: forall W o f e le k k', after (asks_in f) k k' -> fits f e -> after W (Kcall o f e le k) (Kcall o (new f) e le k')
  | after_seq: forall W s k k', after W k k' -> after W (Kseq s k) (Kseq (tell W s) k')
  | after_loop1: forall W s1 s2 k k', after W k k' -> after W (Kloop1 s1 s2 k) (Kloop1 (tell W s1) (tell W s2) k')
  | after_loop2: forall W s1 s2 k k', after W k k' -> after W (Kloop2 s1 s2 k) (Kloop2 (tell W s1) (tell W s2) k')
  | after_switch: forall W k k', after W k k' -> after W (Kswitch k) (Kswitch k').

Lemma calls_after: forall W k k', after W k k' -> forall X, after X (call_cont k) (call_cont k').
Proof. induction 1; intros; simpl; auto; constructor; auto. Qed.

Lemma no_label: forall l es k, find_label l (are_zero es) k = None.
Proof. induction es; intros; cbn; auto. Qed.

Lemma label_at: forall W l s k k', after W k k' ->
  match find_label l s k with
  | Some (s1, k1) => exists k1', find_label l (tell W s) k' = Some (tell W s1, k1') /\ after W k1 k1'
  | None => find_label l (tell W s) k' = None end
with cases_label_at: forall W l sl k k', after W k k' ->
  match find_label_ls l sl k with
  | Some (s1, k1) => exists k1', find_label_ls l (tell_cases W sl) k' = Some (tell W s1, k1') /\ after W k1 k1'
  | None => find_label_ls l (tell_cases W sl) k' = None end.
Proof.
- intros W l.
  assert (SEQ: forall s1 s2 k1 k1' k2 k2',
     (forall k k', after W k k' -> match find_label l s1 k with Some (s0, k0) => exists kx, find_label l (tell W s1) k' = Some (tell W s0, kx) /\ after W k0 kx | None => find_label l (tell W s1) k' = None end) ->
     (forall k k', after W k k' -> match find_label l s2 k with Some (s0, k0) => exists kx, find_label l (tell W s2) k' = Some (tell W s0, kx) /\ after W k0 kx | None => find_label l (tell W s2) k' = None end) ->
     after W k1 k1' -> after W k2 k2' ->
     match match find_label l s1 k1 with Some sk => Some sk | None => find_label l s2 k2 end with
     | Some (s0, k0) => exists kx, match find_label l (tell W s1) k1' with Some sk => Some sk | None => find_label l (tell W s2) k2' end = Some (tell W s0, kx) /\ after W k0 kx
     | None => match find_label l (tell W s1) k1' with Some sk => Some sk | None => find_label l (tell W s2) k2' end = None end).
  { intros * H1 H2 A1 A2. specialize (H1 _ _ A1). specialize (H2 _ _ A2). destruct (find_label l s1 k1) as [[] | ].
    - destruct H1 as (x & -> & Z). eauto.
    - rewrite H1. exact H2. }
  induction s; intros k k' A; cbn [tell] in *; cbn [find_label]; auto.
  + destruct (W _) as [[] | ]; cbn [find_label written]; rewrite ?no_label; reflexivity.
  + destruct (W _) as [[] | ]; cbn [find_label written]; rewrite ?no_label; reflexivity.
  + destruct (W _) as [[] | ]; cbn [find_label written]; rewrite ?no_label; reflexivity.
  + apply (SEQ s1 s2 (Kseq s2 k) (Kseq (tell W s2) k') k k'); auto. constructor. auto.
  + apply (SEQ s1 s2 k k' k k'); auto.
  + apply (SEQ s1 s2 (Kloop1 s1 s2 k) (Kloop1 (tell W s1) (tell W s2) k') (Kloop2 s1 s2 k) (Kloop2 (tell W s1) (tell W s2) k')); auto; constructor; auto.
  + apply cases_label_at. constructor. auto.
  + destruct (ident_eq l l0); [eauto | apply (IHs k k'); auto].
- intros W l. induction sl; intros k k' A; cbn [tell_cases find_label_ls]; auto.
  pose proof (label_at W l s (Kseq (seq_of_labeled_statement sl) k) (Kseq (tell W (seq_of_labeled_statement sl)) k') (after_seq _ _ _ _ A)) as Y.
  rewrite cases_seq in Y. destruct (find_label l s (Kseq _ k)) as [[] | ].
  + destruct Y as (x & -> & Z). eauto.
  + rewrite Y. apply IHsl; auto.
Qed.

(** The state of the new program for [s]. If there is a test after [s], it is what comes next. *)

Definition opened (f: function) (s: statement) (k: cont) (e: env) (le: temp_env) (m: mem) : state :=
  match s with
  | Sassign _ _ | Sset _ _ | Scall _ _ _ => match asks_in f s with Some w => State (new f) s (Kseq (written w) k) e le m | None => State (new f) s k e le m end
  | _ => State (new f) (tell (asks_in f) s) k e le m end.

Inductive related : state -> state -> Prop :=
  | rel_at: forall f s k k' e le m, after (asks_in f) k k' -> fits f e -> related (State f s k e le m) (opened f s k' e le m)
  | rel_call: forall fd args k k' m, (forall W, after W k k') -> related (Callstate fd args k m) (Callstate (fdef fd) args k' m)
  | rel_clears: forall sg tys res cc f k k' e le m h th b l, e!h = Some (b, th) -> forallb (number_of_it (prog_comp_env p) h th) l = true -> leaves_zero -> after (asks_in f) k k' -> fits f e ->
      related (Callstate (External (EF_external "memset" sg) tys res cc) (Vptr b Ptrofs.zero :: Vint Int.zero :: Vptrofs (Ptrofs.repr (sizeof ge th)) :: nil) (Kcall None f e le k) m)
        (Callstate (External (EF_external "memset" sg) tys res cc) (Vptr b Ptrofs.zero :: Vint Int.zero :: Vptrofs (Ptrofs.repr (sizeof ge th)) :: nil) (Kcall None (new f) e le (Kseq (are_zero l) k')) m)
  | rel_cleared: forall v f k k' e le m l, (forall a, In a l -> exists w, Clight.eval_expr ge e le m (same_number a (truth_number Int.zero)) w
        /\ bool_val w (typeof (same_number a (truth_number Int.zero))) m = Some true) -> after (asks_in f) k k' -> fits f e ->
      related (Returnstate v (Kcall None f e le k) m) (Returnstate v (Kcall None (new f) e le (Kseq (are_zero l) k')) m)
  | rel_return: forall v k k' m, (forall W, after W k k') -> related (Returnstate v k m) (Returnstate v k' m).

Lemma opens: forall f s k e le m, star loose_step tge (State (new f) (tell (asks_in f) s) k e le m) E0 (opened f s k e le m).
Proof.
  intros. destruct s; try apply star_refl; cbn [opened tell]; (destruct (asks_in f _); [ | apply star_refl]); apply star_one, step2_loose; constructor.
Qed.

Lemma find_same: forall vf fd, Genv.find_funct ge vf = Some fd -> Genv.find_funct tge vf = Some (fdef fd).
Proof. intros * F. exact (Genv.find_funct_transf progmatch _ F). Qed.

(** *** Steps *)

Lemma at_step: forall f s k k' e le m t s', loose_step ge (State f s k e le m) t s' -> after (asks_in f) k k' -> fits f e ->
  exists t' q, star loose_step tge (opened f s k' e le m) t' q /\ related s' q.
Proof.
  intros * H AF FI.
  inversion H as [? ? s1 ? ? ? ? ? ? R FS | | ]; subst.
  inversion FS as [? ? ? ? ? ? ? ? tyargs tyres cconv more vf vl fd CF EF EA FF TF MO | ? ? ? NC ST]; subst.
- pose proof R as RR. apply reads_in_shape in R. destruct R as (a0 & al0 & -> & R1 & R2).
  assert (ONE: forall K, loose_step tge (State (new f) (Scall optid a0 al0) K e le m) E0 (Callstate (fdef fd) (received fd tyargs vl) (Kcall optid (new f) e le K) m)).
  { intros. eapply loose_state; [apply in_call; [apply reads_to; eauto | apply reads_list_to; eauto] | ].
    rewrite <- (same_received fd). eapply full_call with (vf := vf) (more := more); eauto using find_same; [apply same_eval; auto | apply same_evals; auto | rewrite same_type; auto]. }
  cbn [opened tell]. destruct (asks_in f (Scall optid a0 al0)) as [w | ] eqn:W.
  + unfold tests_in in W. destruct (zeroing p) as [ | z0 zs] eqn:ZP; [discriminate W | ]. destruct LZ as [NO | LZ']; [congruence | ]. rewrite <- ZP in *. clear z0 zs ZP.
    unfold clears_now in W. destruct al0 as [ | a1 al1]; [discriminate W | ]. destruct (its_name a1) as [[h th] | ]; [ | discriminate W]. destruct (_ && _) eqn:C in W; [ | discriminate W].
    apply andb_true_iff in C. destruct C as [C1 C2]. destruct (in_dec _ _ _) as [I | ]; [ | discriminate C2]. destruct (proj2 FI _ _ I) as [b E].
    assert (NZ: forall y, In y (Rooms.zeros (cleared_room (zeroing p) f h th)) -> In y (Rooms.setters p) /\ e!y = None).
    { intros y J. cbn in J. apply filter_In in J. destruct J as [J1 J2]. split.
      - unfold zeroing in J1. destruct (Rooms.setters p); [destruct J1 | ]. destruct (zeroed_with _ _); [destruct J1 | exact J1].
      - apply (proj1 FI). intros J3. destruct (in_dec peq y _); [discriminate J2 | auto]. }
    destruct (Rooms.clearing_call p _ _ _ _ _ _ _ _ _ _ _ b C1 H NZ E) as (-> & _ & y & tyres' & cconv' & a2 & at1 & at2 & vf' & sg & tys1 & res1 & cc1 & CC). cbv zeta in CC.
    destruct CC as (_ & _ & _ & _ & _ & _ & _ & _ & _ & SS). inv SS.
    destruct (nodup _ _) as [ | e0 l0] eqn:ND in W; [discriminate W | ]. inv W.
    do 2 eexists. split; [apply star_one, ONE | ]. cbn [written]. match goal with X: received _ _ _ = _ |- _ => rewrite X end. unfold Rooms.clearing_args. cbn [Rooms.whole cleared_room]. cbn [tell_fundef].
    eapply rel_clears; [exact E | | exact LZ' | exact AF | exact FI].
    apply forallb_forall. intros q J. rewrite <- ND in J. apply nodup_In, filter_In in J. apply J.
  +
    exists E0, (Callstate (fdef fd) (received fd tyargs vl) (Kcall optid (new f) e le k') m). split; [apply star_one, ONE | apply rel_call; intros; constructor; assumption].
- assert (TO: forall s0 s3 s2 k2 k2' le2 m2, reads_in ge e le m s0 s3 -> calling (State (new f) s3 k' e le m) = false ->
     step2 tge (State (new f) s3 k' e le m) t (State (new f) (tell (asks_in f) s2) k2' e le2 m2) -> after (asks_in f) k2 k2' ->
     exists t' q, star loose_step tge (State (new f) s0 k' e le m) t' q /\ related (State f s2 k2 e le2 m2) q).
  { intros * X Y Z W. exists (t ** E0), (opened f s2 k2' e le2 m2). split; [ | constructor; assumption].
    eapply star_left; [eapply loose_state; [apply reads_in_to; exact X | apply full_other; [exact Y | exact Z]] | apply opens | reflexivity]. }
  assert (GO: forall s0 s2 k2 k2' le2 m2, step2 tge (State (new f) s0 k' e le m) t (State (new f) (tell (asks_in f) s2) k2' e le2 m2) -> after (asks_in f) k2 k2' ->
     exists t' q, star loose_step tge (State (new f) s0 k' e le m) t' q /\ related (State f s2 k2 e le2 m2) q).
  { intros * Z W. exists (t ** E0), (opened f s2 k2' e le2 m2). split; [ | constructor; assumption]. eapply star_left; [apply step2_loose; exact Z | apply opens | reflexivity]. }
  unfold step2 in ST. inv ST; try discriminate NC;
  apply reads_in_shape in R; cbn beta iota in R.
  + destruct R as (a3 & a4 & -> & R1 & R2).
    match goal with X: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => rename X into LV end. match goal with X: Clight.eval_expr _ _ _ _ _ _ |- _ => rename X into EV end.
    match goal with X: sem_cast _ _ _ _ = _ |- _ => rename X into SC end. match goal with X: assign_loc _ _ _ _ _ _ _ _ |- _ => rename X into AL end.
    assert (ONE: forall K, loose_step tge (State (new f) (Sassign a3 a4) K e le m) E0 (State (new f) Sskip K e le m')).
    { intros. eapply loose_state; [apply reads_in_to; apply in_assign; eassumption | apply full_other; [reflexivity | ]].
      eapply step_assign; [apply same_eval; eassumption | apply same_eval; eassumption | eassumption | apply same_assign; eassumption]. }
    unfold opened. destruct (asks_in f (Sassign a3 a4)) as [a5 | ] eqn:W; [ | exists E0, (opened f Sskip k' e le m'); split; [apply star_one, ONE | constructor; assumption]].
    unfold tests_in, noted in W. destruct (told _ a3 a4) as [a6 | ] eqn:TO5; [ | discriminate W]. destruct (Fields.among _ _); [ | discriminate W]. cbn [option_map] in W. inv W. cbn [written].
    assert (SI: Echoes.simple a3 = true) by (unfold told in TO5; destruct (Echoes.simple a3); [reflexivity | discriminate TO5]). apply (simple_reads _ _ _ _ _ SI) in R1. subst.
    rewrite (reads_type _ _ _ _ _ _ R2) in *.
    destruct (number_there _ _ _ _ _ _ _ _ _ _ _ _ _ TO5 LV R2 EV SC AL) as (w & EW & BW).
    exists E0, (opened f Sskip k' e le m'). split; [ | constructor; assumption].
    eapply star_left; [apply ONE | | reflexivity]. eapply star_left; [apply step2_loose; constructor | | reflexivity].
    eapply star_left; [apply step2_loose; eapply step_ifthenelse; [apply same_eval; exact EW | exact BW] | apply star_refl | reflexivity].
  + destruct R as (a3 & -> & R1). match goal with X: Clight.eval_expr _ _ _ _ _ _ |- _ => rename X into EV end.
    match type of EV with Clight.eval_expr _ _ _ _ _ ?w => set (v0 := w) in * end.
    assert (ONE: forall K, loose_step tge (State (new f) (Sset id a3) K e le m) E0 (State (new f) Sskip K e (PTree.set id v0 le) m)).
    { intros. eapply loose_state; [apply reads_in_to; apply in_set; eassumption | apply full_other; [reflexivity | apply step_set; apply same_eval; eassumption]]. }
    unfold opened. destruct (asks_in f (Sset id a3)) as [w | ] eqn:W; [ | exists E0, (opened f Sskip k' e (PTree.set id v0 le) m); split; [apply star_one, ONE | constructor; assumption]].
    unfold tests_in in W. destruct (asks_address _); [ | discriminate W]. destruct (answer id a3) as [c | ] eqn:AN; [ | discriminate W]. destruct (_ || _) in W; inv W. cbn [written].
    destruct (same_answer _ _ _ _ _ _ _ _ AN R1 EV) as (c' & w & b & RC & EC & BC & VB).
    exists E0, (opened f Sskip k' e (PTree.set id v0 le) m). split; [ | constructor; assumption].
    eapply star_left; [apply ONE | | reflexivity]. eapply star_left; [apply step2_loose; constructor | | reflexivity].
    eapply star_left; [eapply loose_state; [apply reads_in_to; apply in_if; exact RC | apply full_other; [reflexivity | eapply step_ifthenelse; [apply same_eval; exact EC | rewrite (reads_type _ _ _ _ _ _ RC); exact BC]]] | | reflexivity].
    apply star_one, step2_loose. cbn [opened].
    assert (SET: PTree.set id v0 le = PTree.set id (Val.of_bool b) (PTree.set id v0 le)) by (rewrite PTree.set2, VB; reflexivity).
    assert (X: step2 tge (State (new f) (if b then Sset id (truth_number Int.one) else Sset id (truth_number Int.zero)) k' e (PTree.set id v0 le) m) E0
      (State (new f) Sskip k' e (PTree.set id (Val.of_bool b) (PTree.set id v0 le)) m)) by (destruct b; apply step_set; constructor).
    rewrite <- SET in X. exact X.
  + destruct R as (al3 & -> & R1). eapply (TO _ _ Sskip); [apply in_builtin; eassumption | reflexivity | | exact AF].
    eapply step_builtin; [apply same_evals; eassumption | ]. eapply external_call_symbols_preserved; [exact (Genv.senv_transf progmatch) | eassumption].
  + subst s. eapply GO; [constructor | constructor; assumption].
  + subst s. inv AF. eapply GO; [constructor | assumption].
  + subst s. inv AF. eapply (GO Scontinue Scontinue); [constructor | assumption].
  + subst s. inv AF. eapply (GO Sbreak Sbreak); [constructor | assumption].
  + destruct R as (a3 & -> & R1). pose proof (reads_type _ _ _ _ _ _ R1) as T.
    eapply (TO _ _ (if b then s0 else s2)); [apply in_if; eassumption | reflexivity | | exact AF].
    replace (tell (asks_in f) (if b then s0 else s2)) with (if b then tell (asks_in f) s0 else tell (asks_in f) s2) by (destruct b; reflexivity).
    eapply step_ifthenelse; [apply same_eval; eassumption | eassumption].
  + subst s. eapply GO; [constructor | constructor; assumption].
  + match goal with X: _ \/ _ |- _ => rename X into OR end.
    assert (s1 = s) by (destruct OR; subst; auto). subst s1. inv AF.
    destruct OR; subst; (eapply GO; [apply step_skip_or_continue_loop1; auto | constructor; assumption]).
  + subst s. inv AF. eapply (GO Sbreak Sskip); [apply step_break_loop1 | assumption].
  + subst s. inv AF. eapply (GO Sskip (Sloop s0 s2)); [apply step_skip_loop2 | assumption].
  + subst s. inv AF. eapply (GO Sbreak Sskip); [apply step_break_loop2 | assumption].
  + subst s. do 2 eexists. split; [apply star_one, step2_loose; apply step_return_0; eassumption | ]. apply rel_return. intros. eapply calls_after; eauto.
  + destruct R as (a3 & -> & R1). do 2 eexists. split.
    * apply star_one. eapply loose_state; [apply reads_in_to; apply in_return; eassumption | apply full_other; [reflexivity | eapply step_return_1; [apply same_eval; eassumption | eassumption | eassumption]]].
    * apply rel_return. intros. eapply calls_after; eauto.
  + subst s.
    assert (C: (forall X, after X k k') /\ is_call_cont k') by (inv AF; try contradiction; split; try exact Logic.I; intros; constructor; auto).
    destruct C. do 2 eexists. split; [apply star_one, step2_loose; apply step_skip_call; eassumption | ]. apply rel_return. assumption.
  + destruct R as (a3 & -> & R1).
    eapply (TO _ _ (seq_of_labeled_statement (select_switch n sl))); [apply in_switch; eassumption | reflexivity | | apply after_switch; exact AF].
    rewrite cases_seq, <- cases_select. eapply step_switch; [apply same_eval; eassumption | eassumption].
  + match goal with X: _ \/ _ |- _ => rename X into OR end.
    assert (s1 = s) by (destruct OR; subst; auto). subst s1. inv AF.
    destruct OR; subst; (eapply (GO _ Sskip); [apply step_skip_break_switch; auto | assumption]).
  + subst s. inv AF. eapply (GO Scontinue Scontinue); [apply step_continue_switch | assumption].
  + subst s. eapply GO; [constructor | exact AF].
  + subst s.
    match goal with X: find_label ?l (fn_body f) (call_cont k) = _ |- _ =>
      pose proof (label_at (asks_in f) l (fn_body f) _ _ (calls_after _ _ _ AF _)) as Z; rewrite X in Z; destruct Z as (k1' & Z1 & Z2) end.
    eapply GO; [apply step_goto; exact Z1 | exact Z2].
Qed.

Lemma step_related: forall s t s', loose_step ge s t s' -> forall q, related s q ->
  exists t' q', star loose_step tge q t' q' /\ related s' q'.
Proof.
  intros * H q R. inv R.
- eapply at_step; eauto.
- inversion H as [ | ? ? ? ? ? ? ST | ]; subst. unfold step2 in ST. inv ST.
  + exists (E0 ** E0), (opened f (fn_body f) k' e le m1). split; [ | constructor; [match goal with X: forall W, after W k k' |- _ => apply X end | eapply entry_fits; eassumption]].
    eapply star_left; [apply step2_loose; apply step_internal_function; eapply entry_same; eassumption | apply opens | reflexivity].
  + do 2 eexists. split; [apply star_one, step2_loose; apply step_external_function; eapply external_call_symbols_preserved; [exact (Genv.senv_transf progmatch) | eassumption] | ].
    constructor. auto.
- inversion H as [ | ? ? ? ? ? ? ST | ]; subst. unfold step2 in ST. inv ST.
  do 2 eexists. split; [apply star_one, step2_loose; apply step_external_function; eapply external_call_symbols_preserved; [exact (Genv.senv_transf progmatch) | eassumption] | ].
  apply rel_cleared; auto. intros a I. eapply zero_there; eauto. match goal with X: forallb _ _ = true |- _ => rewrite forallb_forall in X; apply X; exact I end.
- inversion H as [ | | ? ? ? ? ? ST]; subst. unfold step2 in ST. inv ST.
  match goal with X: forall a, In a _ -> _ |- _ => rename X into ZT end.
  assert (RUN: forall l, (forall a, In a l -> exists w, Clight.eval_expr ge e le m (same_number a (truth_number Int.zero)) w
      /\ bool_val w (typeof (same_number a (truth_number Int.zero))) m = Some true) -> star loose_step tge (State (new f) Sskip (Kseq (are_zero l) k') e le m) E0 (State (new f) Sskip k' e le m)).
  { clear - p. induction l as [ | a l IH]; intros ZT; cbn [are_zero fold_right]; [apply star_one, step2_loose; constructor | ]. destruct (ZT a (or_introl eq_refl)) as (w & EW & BW).
    eapply star_left; [apply step2_loose; constructor | | reflexivity]. eapply star_left; [apply step2_loose; constructor | | reflexivity].
    eapply star_left; [apply step2_loose; eapply step_ifthenelse; [apply same_eval; exact EW | exact BW] | | reflexivity]. apply IH. intros b I. apply ZT. right. exact I. }
  eexists E0, (opened f Sskip k' e le m). split; [ | constructor; assumption].
  eapply star_left; [apply step2_loose; constructor | | reflexivity]. apply RUN. exact ZT.
- inversion H as [ | | ? ? ? ? ? ST]; subst. unfold step2 in ST. inv ST.
  match goal with X: forall W, after W _ _ |- _ => specialize (X (fun _ => None)); inv X end.
  eexists E0, (opened f Sskip _ e _ m). split; [apply star_one, step2_loose; constructor | constructor; assumption].
Qed.

Lemma star_related: forall s t s', star loose_step ge s t s' -> forall q, related s q ->
  exists t' q', star loose_step tge q t' q' /\ related s' q'.
Proof.
  induction 1; intros q R; [exists E0, q; split; [constructor | auto] | ].
  destruct (step_related _ _ _ H _ R) as (t1' & q1 & S1 & R1). destruct (IHstar _ R1) as (t2' & q2 & S2 & R2).
  exists (t1' ** t2'), q2. split; auto. eapply star_trans; eauto.
Qed.

(** *** The same state

  The memory and the variables are the same, and so is the next thing to do. *)

Definition begins (s s': statement) : Prop :=
  match s with
  | Sassign _ _ | Sset _ _ | Scall _ _ _ | Sbuiltin _ _ _ _ | Sreturn _ => s' = s
  | Sifthenelse a _ _ => exists s1 s2, s' = Sifthenelse a s1 s2
  | Sswitch a _ => exists sl, s' = Sswitch a sl
  | _ => True
  end.

Inductive like : state -> state -> Prop :=
  | like_state: forall f f' s s' k k' e le m, begins s s' -> like (State f s k e le m) (State f' s' k' e le m)
  | like_call: forall fd args k k' m, like (Callstate fd args k m) (Callstate (fdef fd) args k' m)
  | like_return: forall v k k' m, (k = Kstop -> k' = Kstop) -> like (Returnstate v k m) (Returnstate v k' m).

Lemma related_like: forall s q, related s q -> like s q.
Proof.
  intros * R. inv R.
- destruct s0; try (constructor; simpl; eauto; fail). all: cbn [opened]; destruct (asks_in f _); constructor; reflexivity.
- constructor.
- apply like_call.
- constructor. discriminate.
- constructor. intros ->. match goal with X: forall W, after W _ _ |- _ => specialize (X (fun _ => None)); inv X end. reflexivity.
Qed.

(** Each run of the program is one of the new one. *)

Theorem stored_covers: forall s0 t s, initial_state p s0 -> star loose_step ge s0 t s ->
  exists q0, initial_state (stored p) q0 /\ exists t' q, star loose_step tge q0 t' q /\ like s q.
Proof.
  intros * I R. inv I. exists (Callstate (fdef f) nil Kstop m0). split.
- apply initial_state_intro with (b := b).
  + exact (Genv.init_mem_transf progmatch H).
  + change (Genv.find_symbol tge (prog_main p) = Some b). rewrite same_symbols. exact H0.
  + exact (Genv.find_funct_ptr_transf progmatch _ H1).
  + rewrite same_type. exact H2.
- destruct (star_related _ _ _ R (Callstate (fdef f) nil Kstop m0)) as (t' & q & S1 & R1); [constructor; intros; constructor | ].
  exists t', q. split; auto. apply related_like; auto.
Qed.

End STORED.
