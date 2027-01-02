(** * A structure that points to its own array

<<
    struct text { char *d; char room[16]; } h;
    h.d = h.room;
    if (n > 16) h.d = malloc(n);
    ...
    if (h.d != h.room) free(h.d);
>>

  Short texts are in the structure, and long ones somewhere else. But now [h] holds its own address, and a program that has the address of [h] could read and change [h.d] with it. So [Checker] lets
  such a variable own nothing.

  [roomy (h, d) p] is [p] with [h.d] in a variable of its own, in each function where that is possible:

<<
    d = h.room;
    if (n > 16) d = malloc(n);
    ...
    if (d != h.room) free(d);
>>

  Nobody can have the address of [d]. This is another program if something reads or changes [h.d] in another way, such as [h.room[-16] = 0], or [memcpy] with too many bytes. In C that is an error: a pointer to
  [h.room] may only be used for the bytes of this array. CompCert's semantics gives it a meaning, because the whole structure is one block of memory. So [roomy_covers] needs that it does not happen: see [only_named].

  [memset(&h, 0, sizeof h)] clears the structure. This is written as [d = NULL; memset(&h, 0, sizeof h)]. CompCert does not say what [memset] does, so [only_named] says that, too. *)

From Stdlib Require Import String.
From compcert Require Import Coqlib Maps Errors AST Integers Values Memory Globalenvs Events.
From compcert Require Import Smallstep Linking Ctypes Cop Clight.
From Verown Require Import Loose Plain.
From Verown Require Failures.
Import Plain Loose.
Local Open Scope list_scope.

(** ** The fields *)

Record room : Type := mk_room {
  room_var: ident; whole: type;      (**r the variable *)
  room_field: ident; kind: type;        (**r its field *)
  start: Z;                        (**r where this is *)
  instead: ident;                  (**r the new variable *)
  zeros: list ident                (**r the names of [memset] *)
}.

Definition it (r: option room) (a: expr) : bool :=
  match r, a with
  | Some r, Efield (Evar h th) d ty =>
      Pos.eqb h (room_var r) && Pos.eqb d (room_field r) && proj_sumbool (type_eq th (whole r)) && proj_sumbool (type_eq ty (kind r))
  | _, _ => false end.

Definition own (r: option room) (y: ident) : bool := match r with Some r => Pos.eqb y (instead r) | None => false end.

Definition name_of (r: option room) : ident := match r with Some r => instead r | None => 1%positive end.

(** *** Clearing the structure

  [memset(&h, 0, sizeof h)] leaves [NULL] in the field. So the new variable gets [NULL], too. *)

Fixpoint address_of_it (r: room) (a: expr) : bool :=
  match a with
  | Eaddrof (Evar h th) _ => Pos.eqb h (room_var r) && proj_sumbool (type_eq th (whole r))
  | Ecast b (Tpointer _ _) => address_of_it r b
  | _ => false end.

Definition memset_args : list type := Tpointer Tvoid noattr :: Tint I32 Signed noattr :: Tlong Unsigned noattr :: nil.

Definition clearing (r: option room) (s: statement) : bool :=
  match r, s with
  | Some r, Scall None (Evar y (Tfunction tys _ _)) (a :: Econst_int z (Tint I32 Signed _) :: Esizeof t (Tlong Unsigned _) :: nil) =>
      proj_sumbool (in_dec peq y (zeros r)) && proj_sumbool (list_eq_dec type_eq tys memset_args) && address_of_it r a && Int.eq z Int.zero && proj_sumbool (type_eq t (whole r))
  | _, _ => false end.

Definition null_of (r: option room) : expr := Ecast (Econst_int Int.zero (Tint I32 Signed noattr)) match r with Some r => kind r | None => Tvoid end.

Section REPLACE.

Variable r: option room.

Fixpoint sub (a: expr) : expr :=
  match a with
  | Efield b i ty => if it r a then Etempvar (name_of r) ty else Efield (sub b) i ty
  | Ederef b ty => Ederef (sub b) ty
  | Eaddrof b ty => Eaddrof (sub b) ty
  | Eunop op b ty => Eunop op (sub b) ty
  | Ebinop op b c ty => Ebinop op (sub b) (sub c) ty
  | Ecast b ty => Ecast (sub b) ty
  | _ => a end.

Fixpoint put (s: statement) : statement :=
  match s with
  | Sassign a b => if it r a then Sset (name_of r) (Ecast (sub b) (typeof a)) else Sassign (sub a) (sub b)
  | Sset y a => Sset y (sub a)
  | Scall o a al => if clearing r (Scall o a al) then Ssequence (Sset (name_of r) (null_of r)) (Scall o (sub a) (map sub al)) else Scall o (sub a) (map sub al)
  | Sbuiltin o ef tys al => Sbuiltin o ef tys (map sub al)
  | Ssequence s1 s2 => Ssequence (put s1) (put s2)
  | Sifthenelse a s1 s2 => Sifthenelse (sub a) (put s1) (put s2)
  | Sloop s1 s2 => Sloop (put s1) (put s2)
  | Sreturn (Some a) => Sreturn (Some (sub a))
  | Sswitch a sl => Sswitch (sub a) (put_cases sl)
  | Slabel l s => Slabel l (put s)
  | _ => s end
with put_cases (sl: labeled_statements) : labeled_statements :=
  match sl with LSnil => LSnil | LScons n s sl => LScons n (put s) (put_cases sl) end.

(** The new variable is not used, and the address of the field is not taken. *)

Fixpoint free_in (a: expr) : bool :=
  match a with
  | Etempvar y _ => negb (own r y)
  | Eaddrof b _ => negb (it r b) && free_in b
  | Efield b _ _ | Ederef b _ | Eunop _ b _ | Ecast b _ => free_in b
  | Ebinop _ b c _ => free_in b && free_in c
  | _ => true end.

Definition free_result (o: option ident) : bool := match o with Some y => negb (own r y) | None => true end.

Fixpoint clean (s: statement) : bool :=
  match s with
  | Sassign a b => free_in a && free_in b
  | Sset y a => negb (own r y) && free_in a
  | Scall o a al => free_result o && free_in a && forallb free_in al
  | Sbuiltin o _ _ al => free_result o && forallb free_in al
  | Ssequence s1 s2 | Sloop s1 s2 => clean s1 && clean s2
  | Sifthenelse a s1 s2 => free_in a && clean s1 && clean s2
  | Sreturn (Some a) => free_in a
  | Sswitch a sl => free_in a && clean_cases sl
  | Slabel _ s => clean s
  | _ => true end
with clean_cases (sl: labeled_statements) : bool :=
  match sl with LSnil => true | LScons _ s sl => clean s && clean_cases sl end.

End REPLACE.

Lemma free_none: forall a, free_in None a = true.
Proof. induction a; cbn [free_in]; rewrite ?IHa, ?IHa1, ?IHa2; try reflexivity. Qed.

Lemma free_nones: forall al, forallb (free_in None) al = true.
Proof. induction al; cbn; rewrite ?free_none; auto. Qed.

Lemma clean_none: forall s, clean None s = true
with clean_none_cases: forall sl, clean_cases None sl = true.
Proof.
- induction s; cbn [clean]; rewrite ?free_none, ?free_nones, ?IHs1, ?IHs2, ?clean_none_cases; auto; destruct o; rewrite ?free_none; reflexivity.
- induction sl; cbn [clean_cases]; rewrite ?clean_none; auto.
Qed.

(** ** Where this is done

  The address of [h] may only be used for its other fields. Nothing is proved about that: if it is used for more, [only_named] may not hold. *)

Section USES.

Variable clears_it: statement -> bool.
Variable h: ident.

Fixpoint whole_used (a: expr) : bool :=
  match a with
  | Evar y _ => Pos.eqb y h
  | Efield (Evar _ _) _ _ => false
  | Efield b _ _ | Ederef b _ | Eaddrof b _ | Eunop _ b _ | Ecast b _ => whole_used b
  | Ebinop _ b c _ => whole_used b || whole_used c
  | _ => false end.

Fixpoint whole_used_in (s: statement) : bool :=
  match s with
  | Sassign a b => whole_used a || whole_used b
  | Sset _ a | Sreturn (Some a) => whole_used a
  | Scall _ a al => negb (clears_it s) && (whole_used a || existsb whole_used al)
  | Sbuiltin _ _ _ al => existsb whole_used al
  | Ssequence s1 s2 | Sloop s1 s2 => whole_used_in s1 || whole_used_in s2
  | Sifthenelse a s1 s2 => whole_used a || whole_used_in s1 || whole_used_in s2
  | Sswitch a sl => whole_used a || whole_used_cases sl
  | Slabel _ s => whole_used_in s
  | _ => false end
with whole_used_cases (sl: labeled_statements) : bool :=
  match sl with LSnil => false | LScons _ s sl => whole_used_in s || whole_used_cases sl end.

Fixpoint cleared_in (s: statement) : bool :=
  match s with
  | Scall _ _ _ => clears_it s
  | Ssequence s1 s2 | Sloop s1 s2 | Sifthenelse _ s1 s2 => cleared_in s1 || cleared_in s2
  | Sswitch _ sl => cleared_cases sl
  | Slabel _ s => cleared_in s
  | _ => false end
with cleared_cases (sl: labeled_statements) : bool :=
  match sl with LSnil => false | LScons _ s sl => cleared_in s || cleared_cases sl end.

End USES.

(** *** The fields that hold such an address

  Nothing is proved about this choice. [flows] lists variables that can hold an address in [h]. *)

Section WANTED.

Variable h: ident.

Fixpoint is_room (T: list ident) (a: expr) : bool :=
  match a with
  | Etempvar y _ => proj_sumbool (in_dec peq y T)
  | Efield (Evar y _) _ (Tarray _ _ _) => Pos.eqb y h
  | Efield b _ (Tarray _ _ _) => is_room T b
  | Eaddrof (Efield (Evar y _) _ _) _ => Pos.eqb y h
  | Eaddrof (Ederef b _) _ | Ecast b _ => is_room T b
  | Ebinop (Oadd | Osub) b c _ => is_room T b || is_room T c
  | _ => false end.

Fixpoint flows (T: list ident) (s: statement) : list ident :=
  match s with
  | Sset y a => if is_room T a then y :: T else T
  | Ssequence s1 s2 | Sloop s1 s2 | Sifthenelse _ s1 s2 => flows (flows T s1) s2
  | Sswitch _ sl => flows_in T sl
  | Slabel _ s => flows T s
  | _ => T end
with flows_in (T: list ident) (sl: labeled_statements) : list ident :=
  match sl with LSnil => T | LScons _ s sl => flows_in (flows T s) sl end.

Fixpoint holds_room (T: list ident) (s: statement) : list ident :=
  match s with
  | Sassign (Efield (Evar y _) d _) a => if Pos.eqb y h && is_room T a then d :: nil else nil
  | Ssequence s1 s2 | Sloop s1 s2 | Sifthenelse _ s1 s2 => holds_room T s1 ++ holds_room T s2
  | Sswitch _ sl => holds_room_in T sl
  | Slabel _ s => holds_room T s
  | _ => nil end
with holds_room_in (T: list ident) (sl: labeled_statements) : list ident :=
  match sl with LSnil => nil | LScons _ s sl => holds_room T s ++ holds_room_in T sl end.

(** All fields of [h] that are used. *)

Fixpoint used (a: expr) : list ident :=
  match a with
  | Efield (Evar y _) d _ => if Pos.eqb y h then d :: nil else nil
  | Efield b _ _ | Ederef b _ | Eaddrof b _ | Eunop _ b _ | Ecast b _ => used b
  | Ebinop _ b c _ => used b ++ used c
  | _ => nil end.

Fixpoint used_in (s: statement) : list ident :=
  match s with
  | Sassign a b => used a ++ used b
  | Sset _ a | Sreturn (Some a) => used a
  | Scall _ a al => used a ++ flat_map used al
  | Sbuiltin _ _ _ al => flat_map used al
  | Ssequence s1 s2 | Sloop s1 s2 => used_in s1 ++ used_in s2
  | Sifthenelse a s1 s2 => used a ++ used_in s1 ++ used_in s2
  | Sswitch a sl => used a ++ used_cases sl
  | Slabel _ s => used_in s
  | _ => nil end
with used_cases (sl: labeled_statements) : list ident :=
  match sl with LSnil => nil | LScons _ s sl => used_in s ++ used_cases sl end.

End WANTED.

(** Whether a function uses this field of [h], and clears [h] or stores the address of an array in [h] somewhere. *)

Definition concerned (clears_it: statement -> bool) (x: ident * ident) (s: statement) : bool :=
  proj_sumbool (in_dec peq (snd x) (used_in (fst x) s))
  && (cleared_in clears_it s || match flows (fst x) nil s, holds_room (fst x) nil s with nil, nil => false | _, _ => true end).

Definition names (l: list (ident * type)) : list ident := map fst l.

Fixpoint last_name (s: statement) : ident :=
  match s with
  | Sset y _ | Scall (Some y) _ _ | Sbuiltin (Some y) _ _ _ => y
  | Ssequence s1 s2 | Sloop s1 s2 | Sifthenelse _ s1 s2 => Pos.max (last_name s1) (last_name s2)
  | Sswitch _ sl => last_name_in sl
  | Slabel _ s => last_name s
  | _ => 1%positive end
with last_name_in (sl: labeled_statements) : ident :=
  match sl with LSnil => 1%positive | LScons _ s sl => Pos.max (last_name s) (last_name_in sl) end.

Definition new_name (f: function) : ident :=
  Pos.succ (fold_left (fun n y => Pos.max n (fst y)) (fn_params f ++ fn_vars f ++ fn_temps f) (last_name (fn_body f))).

Definition plain_pointer (ty: type) : bool := match ty with Tpointer _ a => negb (attr_volatile a) | _ => false end.

Definition room_of (zs: list ident) (ce: composite_env) (x: ident * ident) (f: function) : option room :=
  match find (fun y => Pos.eqb (fst y) (fst x)) (fn_vars f) with
  | Some (_, Tstruct id at1) =>
      match ce!id with
      | Some co =>
          match field_offset ce (snd x) (co_members co), field_type (snd x) (co_members co) with
          | OK (d, Full), OK ty =>
              let r := mk_room (fst x) (Tstruct id at1) (snd x) ty (Ptrofs.unsigned (Ptrofs.repr d)) (new_name f)
                (filter (fun y => negb (proj_sumbool (in_dec peq y (names (fn_vars f))))) zs) in
              if plain_pointer ty && clean (Some r) (fn_body f) && (negb (whole_used_in (clearing (Some r)) (fst x) (fn_body f)) && concerned (clearing (Some r)) x (fn_body f))
                 && negb (proj_sumbool (in_dec peq (new_name f) (names (fn_params f) ++ names (fn_temps f))))
              then Some r else None
          | _, _ => None end
      | None => None end
  | _ => None end.

Definition roomy_function (zs: list ident) (ce: composite_env) (x: ident * ident) (f: function) : function :=
  let r := room_of zs ce x f in
  {| fn_return := fn_return f; fn_callconv := fn_callconv f; fn_params := fn_params f; fn_vars := fn_vars f;
     fn_temps := match r with Some r => (instead r, kind r) :: nil | None => nil end ++ fn_temps f;
     fn_body := put r (fn_body f) |}.

Definition roomy_fundef (zs: list ident) (ce: composite_env) (x: ident * ident) (fd: fundef) : fundef :=
  match fd with Internal f => Internal (roomy_function zs ce x f) | External _ _ _ _ => fd end.

(** The names of [memset] in the program. *)

Definition setters (p: program) : list ident :=
  let t := PTree_Properties.of_list (prog_defs p) in
  map fst (filter (fun d => match t!(fst d) with Some (Gfun (External (EF_external n _) _ _ _)) => String.eqb n "memset" | _ => false end) (prog_defs p)).

Definition roomy (x: ident * ident) (p: program) : program :=
  {| prog_defs := (let f := roomy_fundef (setters p) (prog_comp_env p) x in map (transform_program_globdef f) (prog_defs p));
     prog_public := prog_public p; prog_main := prog_main p; prog_types := prog_types p;
     prog_comp_env := prog_comp_env p; prog_comp_env_eq := prog_comp_env_eq p |}.

(** The functions in which a field is replaced. *)

Definition found_in (zs: list ident) (ce: composite_env) (x: ident * ident) (d: ident * globdef fundef type) : list (ident * room) :=
  match snd d with Gfun (Internal f) => match room_of zs ce x f with Some r => (fst d, r) :: nil | None => nil end | _ => nil end.

Definition rooms_of (x: ident * ident) (p: program) : list (ident * room) := let zs := setters p in flat_map (found_in zs (prog_comp_env p) x) (prog_defs p).

Fixpoint roomy_all (l: list (ident * ident)) (p: program) : program :=
  match l with nil => p | x :: l => match rooms_of x p with nil => roomy_all l p | _ => roomy_all l (roomy x p) end end.

Fixpoint rooms_in (l: list (ident * ident)) (p: program) : list (ident * room) :=
  match l with nil => nil | x :: l => match rooms_of x p with nil => rooms_in l p | r => r ++ rooms_in l (roomy x p) end end.

(** If a structure is cleared or has such a field, then all its pointers get variables: [h.end = h.d] has to be followed as well. *)

Definition wanted_in (zs: list ident) (d: ident * globdef fundef type) : list (ident * ident) :=
  match snd d with
  | Gfun (Internal f) =>
      flat_map (fun y => match snd y with
        | Tstruct _ _ => let h := fst y in let T := flows h (flows h nil (fn_body f)) (fn_body f) in
            let fields := map (fun d => (h, d)) (used_in h (fn_body f)) in
            if cleared_in (clearing (Some (mk_room h (snd y) h Tvoid 0 h zs))) (fn_body f) then fields else match holds_room h T (fn_body f) with nil => nil | _ => fields end
        | _ => nil end) (fn_vars f)
  | _ => nil end.

Definition same_pair (x y: ident * ident) : {x = y} + {x <> y}.
Proof. decide equality; apply peq. Defined.

Definition wanted (p: program) : list (ident * ident) := let zs := setters p in nodup same_pair (flat_map (wanted_in zs) (prog_defs p)).

Definition same_variable (x y: ident * type) : {x = y} + {x <> y}.
Proof. decide equality; [apply type_eq | apply peq]. Defined.

(** What [Tool] does with a program, and what it has changed. *)

Definition roomed (p: program) : program := roomy_all (wanted p) p.

Definition changed (p: program) : list (ident * room) := rooms_in (wanted p) p.

(** ** The same memory, but without these fields *)

Definition field_size : Z := size_chunk Mptr.

Definition inside (L: list (block * Z)) (b: block) (x: Z) : Prop := exists o, In (b, o) L /\ o <= x < o + field_size.

Definition byte_at (m: mem) (b: block) (x: Z) : memval := ZMap.get x (PMap.get b (Mem.mem_contents m)).

(** [m2] is [m], but there can be something else in the fields [L]. *)

Record hollow (L: list (block * Z)) (m m2: mem) : Prop := {
  hollow_next: Mem.nextblock m2 = Mem.nextblock m;
  hollow_perm: forall b x k q, Mem.perm m2 b x k q <-> Mem.perm m b x k q;
  hollow_rest: forall b x, Mem.perm m b x Cur Readable -> ~ inside L b x -> byte_at m2 b x = byte_at m b x
}.

Definition with_mem (m: mem) (s: state) : state :=
  match s with
  | State f s k e le _ => State f s k e le m
  | Callstate fd vl k _ => Callstate fd vl k m
  | Returnstate v k _ => Returnstate v k m end.

Notation mem_of := Failures.mem_in.

Section ROOMS.

Variable x: ident * ident.
Variable p: program.

Local Notation ge := (globalenv p).
Local Notation tge := (globalenv (roomy x p)).
Local Notation rm := (room_of (setters p) (prog_comp_env p) x).
Local Notation fn := (roomy_function (setters p) (prog_comp_env p) x).
Local Notation fdef := (roomy_fundef (setters p) (prog_comp_env p) x).

(** The fields of all functions that are running. *)

Definition field_here (f: function) (e: env) : list (block * Z) :=
  match rm f with Some r => match e!(room_var r) with Some (b, _) => (b, start r) :: nil | None => nil end | None => nil end.

Fixpoint fields_in (k: cont) : list (block * Z) :=
  match k with
  | Kstop => nil
  | Kseq _ k | Kloop1 _ _ k | Kloop2 _ _ k | Kswitch k => fields_in k
  | Kcall _ f e _ k => field_here f e ++ fields_in k
  end.

Definition fields (s: state) : list (block * Z) :=
  match s with State f _ k e _ _ => field_here f e ++ fields_in k | Callstate _ _ k _ | Returnstate _ k _ => fields_in k end.

(** [q] is the same state of the new program. The new variable has the value of the field. *)

Definition frame (m: mem) (f: function) (e: env) (le le': temp_env) : Prop :=
  (forall y, own (rm f) y = false -> le'!y = le!y)
  /\ forall r, rm f = Some r -> exists b, e!(room_var r) = Some (b, whole r)
       /\ forall v, Mem.load Mptr m b (start r) = Some v -> le'!(instead r) = Some v.

(** [memset] is not the name of a variable. *)

Definition seen (f: function) (e: env) : Prop := forall r y, rm f = Some r -> In y (zeros r) -> e!y = None.

Inductive conts (m: mem) : option room -> cont -> cont -> Prop :=
  | conts_stop: forall r, conts m r Kstop Kstop
  | conts_call: forall r o f e le le' k k', conts m (rm f) k k' -> frame m f e le le' -> free_result (rm f) o = true -> seen f e ->
      conts m r (Kcall o f e le k) (Kcall o (fn f) e le' k')
  | conts_seq: forall r s k k', clean r s = true -> conts m r k k' -> conts m r (Kseq s k) (Kseq (put r s) k')
  | conts_loop1: forall r s1 s2 k k', clean r s1 = true -> clean r s2 = true -> conts m r k k' -> conts m r (Kloop1 s1 s2 k) (Kloop1 (put r s1) (put r s2) k')
  | conts_loop2: forall r s1 s2 k k', clean r s1 = true -> clean r s2 = true -> conts m r k k' -> conts m r (Kloop2 s1 s2 k) (Kloop2 (put r s1) (put r s2) k')
  | conts_switch: forall r k k', conts m r k k' -> conts m r (Kswitch k) (Kswitch k').

(** [s] is an assignment to the field at [o] in [b]. *)

Definition names_it (s: state) (b: block) (o: Z) : Prop :=
  match s with
  | State f (Sassign a _) _ e _ _ => it (rm f) a = true /\ In (b, o) (field_here f e)
  | _ => False end.

(** [s] is a call of [memset] that clears the structure with this field. *)

Definition clears (s: state) (b: block) (o: Z) : Prop :=
  match s with
  | Callstate (External (EF_external n _) _ _ _) vl (Kcall None f e _ _) _ =>
      n = "memset"%string /\ exists r, rm f = Some r /\ e!(room_var r) = Some (b, whole r) /\ o = start r
        /\ vl = Vptr b Ptrofs.zero :: Vint Int.zero :: Vptrofs (Ptrofs.repr (sizeof ge (whole r))) :: nil
  | _ => False end.

(** [s] is a statement that makes this call. *)

Definition asks (s: state) : Prop := match s with State f s0 _ _ _ _ => clearing (rm f) s0 = true | _ => False end.

(** Before this call, the new variable already has [NULL]. *)

Definition waits (f: function) (e: env) (le le': temp_env) : Prop :=
  (forall y, own (rm f) y = false -> le'!y = le!y)
  /\ exists r b, rm f = Some r /\ e!(room_var r) = Some (b, whole r) /\ le'!(instead r) = Some Vnullptr.

(** [m'] is the memory of the new program. *)

Inductive linked (m': mem) : state -> state -> Prop :=
  | linked_state: forall f s k k' e le le' m, clean (rm f) s = true -> conts m (rm f) k k' -> frame m f e le le' -> seen f e ->
      linked m' (State f s k e le m) (State (fn f) (put (rm f) s) k' e le' m')
  | linked_call: forall fd vl k k' m, (forall r, conts m r k k') -> (forall b o, ~ clears (Callstate fd vl k m) b o) -> linked m' (Callstate fd vl k m) (Callstate (fdef fd) vl k' m')
  | linked_clears: forall fd vl f k k' e le le' m b o, clears (Callstate fd vl (Kcall None f e le k) m) b o -> conts m (rm f) k k' -> waits f e le le' -> seen f e ->
      linked m' (Callstate fd vl (Kcall None f e le k) m) (Callstate (fdef fd) vl (Kcall None (fn f) e le' k') m')
  | linked_return: forall v k k' m, (forall r, conts m r k k') -> linked m' (Returnstate v k m) (Returnstate v k' m').

(** The same right before the call. *)

Inductive ready (m': mem) : state -> state -> Prop :=
  | ready_linked: forall s q, linked m' s q -> ready m' s q
  | ready_clears: forall f a al k k' e le le' m, clearing (rm f) (Scall None a al) = true -> clean (rm f) (Scall None a al) = true -> conts m (rm f) k k' -> waits f e le le' -> seen f e ->
      ready m' (State f (Scall None a al) k e le m) (State (fn f) (Scall None (sub (rm f) a) (map (sub (rm f)) al)) k' e le' m').

(** What is assumed of the program [p]. In each step of each run:

  - only an assignment that names such a field can change it, or a call of [memset] that clears the structure;
  - after this call, there is [NULL] in the field;
  - only a statement that names the structure makes this call;
  - the rest does not depend on what is in these fields. If the field is in its own variable, the same step is possible if there is something else in the structure. *)

Definition only_named : Prop := forall s0 t0 s t s',
  initial_state p s0 -> star loose_step ge s0 t0 s -> loose_step ge s t s' ->
  (forall b o, In (b, o) (fields s) -> In (b, o) (fields s') -> ~ names_it s b o -> ~ clears s b o -> Mem.load Mptr (mem_of s') b o = Mem.load Mptr (mem_of s) b o)
  /\ (forall b o, clears s' b o -> asks s)
  /\ (forall b o v, clears s b o -> Mem.load Mptr (mem_of s') b o = Some v -> v = Vnullptr)
  /\ forall q q' m2, ready (mem_of s) s q -> linked (mem_of q') s' q' -> loose_step tge q t q' -> hollow (fields s) (mem_of s) m2 ->
       exists m2', loose_step tge (with_mem m2 q) t (with_mem m2' q') /\ hollow (fields s') (mem_of q') m2'.

(** ** The proof *)

Lemma progmatch: match_program (fun _ f tf => tf = fdef f) eq (program_of_program p) (program_of_program (roomy x p)).
Proof. replace (program_of_program (roomy x p)) with (transform_program fdef (program_of_program p)) by reflexivity. apply match_transform_program. Qed.

Lemma same_symbols: forall y, Genv.find_symbol tge y = Genv.find_symbol ge y.
Proof. exact (Genv.find_symbol_transf progmatch). Qed.

Definition same_alloc := keep_alloc ge tge eq_refl.
Definition same_assign := keep_assign ge tge eq_refl.

Lemma same_type: forall fd, type_of_fundef (fdef fd) = type_of_fundef fd.
Proof. destruct fd; reflexivity. Qed.

Lemma same_received: forall fd tys vl, received (fdef fd) tys vl = received fd tys vl.
Proof. destruct fd; reflexivity. Qed.

Lemma find_same: forall vf fd, Genv.find_funct ge vf = Some fd -> Genv.find_funct tge vf = Some (fdef fd).
Proof. intros * F. exact (Genv.find_funct_transf progmatch _ F). Qed.

(** *** What is known of a field *)

Record right (f: function) (r: room) : Prop := {
  right_field: exists id at1 co d, whole r = Tstruct id at1 /\ (prog_comp_env p)!id = Some co
    /\ field_offset (prog_comp_env p) (room_field r) (co_members co) = OK (d, Full) /\ start r = Ptrofs.unsigned (Ptrofs.repr d);
  right_kind: exists ty at1, kind r = Tpointer ty at1;
  right_clean: clean (Some r) (fn_body f) = true;
  right_params: ~ In (instead r) (var_names (fn_params f));
  right_vars: In (room_var r, whole r) (fn_vars f);
  right_zeros: forall y, In y (zeros r) -> In y (setters p) /\ ~ In y (var_names (fn_vars f))
}.

Lemma rooms_right: forall f r, rm f = Some r -> right f r.
Proof.
  unfold room_of. intros * R. destruct (find _ _) as [[y ty] | ] eqn:F; [ | discriminate R].
  apply find_some in F. destruct F as [I E]. simpl in E. apply Pos.eqb_eq in E. subst y.
  destruct ty; try discriminate R. destruct (_ ! i) as [co | ] eqn:C; [ | discriminate R].
  destruct (field_offset _ _ _) as [[d [ | ]] | ] eqn:O; try discriminate R. destruct (field_type _ _) as [ty | ] eqn:T; [ | discriminate R].
  cbv zeta in R. destruct (_ && _) eqn:B in R; [ | discriminate R]. inv R. rewrite !andb_true_iff in B. destruct B as [[[P C1] _] N].
  destruct (in_dec _ _ _) as [ | N1]; [discriminate N | ].
  split; cbn [whole room_field kind start instead room_var zeros].
- eauto 10.
- destruct ty; try discriminate P. eauto.
- exact C1.
- intros J. apply N1, in_or_app. left. exact J.
- exact I.
- intros y J. apply filter_In in J. destruct J as [J1 J2]. split; auto. intros J3. destruct (in_dec peq y (names (fn_vars f))); [discriminate J2 | auto].
Qed.

Lemma it_shape: forall r a, it (Some r) a = true -> a = Efield (Evar (room_var r) (whole r)) (room_field r) (kind r).
Proof.
  intros * I. destruct a; try discriminate I. destruct a; try discriminate I. cbn in I. rewrite !andb_true_iff in I. destruct I as [[[A B] C] D].
  apply Pos.eqb_eq in A. apply Pos.eqb_eq in B. apply proj_sumbool_true in C. apply proj_sumbool_true in D. congruence.
Qed.

Lemma sub_type: forall r a, typeof (sub r a) = typeof a.
Proof. intros. destruct a; auto. cbn [sub]. destruct (it _ _); reflexivity. Qed.

Lemma free_shifted: forall r a n ty, free_in r (shifted a n ty) = free_in r a.
Proof. intros. unfold shifted. cbn [free_in]. replace (it r (Ederef a chars)) with false by (destruct r; reflexivity). rewrite andb_true_r. reflexivity. Qed.

(** *** Expressions *)

Section EXPRESSIONS.

Variables (f: function) (e: env) (le le': temp_env) (m: mem).
Hypothesis F: frame m f e le le'.

Local Notation r := (rm f).

Lemma place_of: forall r0 b o bf, r = Some r0 -> Clight.eval_lvalue ge e le m (Efield (Evar (room_var r0) (whole r0)) (room_field r0) (kind r0)) b o bf ->
  e!(room_var r0) = Some (b, whole r0) /\ Ptrofs.unsigned o = start r0 /\ bf = Full.
Proof.
  intros * R L. destruct (proj2 F _ R) as (b0 & E & _). destruct (rooms_right _ _ R) as [(id & at1 & co & d & W & C & O & ST) _ _ _ _ _].
  assert (V: forall b1 o1, Clight.eval_expr ge e le m (Evar (room_var r0) (whole r0)) (Vptr b1 o1) -> b1 = b0 /\ o1 = Ptrofs.zero).
  { intros * X. inv X. match goal with Y: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv Y; [ | congruence] end.
    match goal with Y: deref_loc _ _ _ _ _ _ |- _ => rewrite W in Y; inv Y; try discriminate end. split; congruence. }
  inv L; match goal with Y: typeof _ = _ |- _ => simpl in Y; rewrite W in Y; inv Y end.
  match goal with Y: Clight.eval_expr _ _ _ _ _ _ |- _ => destruct (V _ _ Y); subst end.
  change (genv_cenv ge) with (prog_comp_env p) in *. rewrite C in *. match goal with Y: Some _ = Some _ |- _ => inv Y end. rewrite O in *. match goal with Y: OK _ = OK _ |- _ => inv Y end.
  rewrite Ptrofs.add_zero_l, ST. auto.
Qed.

Lemma eval_sub:
  (forall a v, Clight.eval_expr ge e le m a v -> free_in r a = true -> Clight.eval_expr tge e le' m (sub r a) v)
  /\ (forall a b o bf, Clight.eval_lvalue ge e le m a b o bf -> free_in r a = true -> it r a = false -> Clight.eval_lvalue tge e le' m (sub r a) b o bf).
Proof.
  apply Clight.eval_expr_lvalue_ind; intros; cbn [free_in] in *;
    repeat match goal with Y: _ && _ = true |- _ => apply andb_true_iff in Y; destruct Y end; cbn [sub]; try (constructor; auto; fail).
- constructor. rewrite (proj1 F); auto. destruct (own r id); [discriminate | reflexivity].
- constructor. apply H0; auto. destruct (it r a); [discriminate | reflexivity].
- econstructor; [eauto | rewrite sub_type; eassumption].
- econstructor; [eauto | eauto | rewrite !sub_type; exact H3].
- econstructor; [eauto | rewrite sub_type; eassumption].
- exact (Clight.eval_Esizeof tge e le' m ty1 ty).
- exact (Clight.eval_Ealignof tge e le' m ty1 ty).
- destruct (it r a) eqn:I.
  + destruct r as [r0 | ] eqn:R; [ | discriminate I]. pose proof (it_shape _ _ I). subst a.
    destruct (place_of _ _ _ _ R H) as (E & O & ->). destruct (rooms_right _ _ R) as [_ (ty & at1 & K) _ _ _ _].
    replace (sub (Some r0) _) with (Etempvar (instead r0) (kind r0)) by (cbn [sub]; rewrite I; reflexivity). constructor.
    destruct (proj2 F _ R) as (b0 & E0 & L). apply L. cbn [typeof] in H1. rewrite K in H1. inv H1; try discriminate.
    match goal with Y: access_mode _ = By_value ?c |- _ => assert (c = Mptr) by (cbn in Y; congruence) end. assert (b0 = loc) by congruence. subst. rewrite <- O.
    match goal with Y: Mem.loadv _ _ _ = _ |- _ => simpl in Y; destruct (zle _ _); [exact Y | discriminate Y] end.
  + eapply Clight.eval_Elvalue; [eauto | rewrite sub_type; exact H1].
- apply Clight.eval_Evar_global; auto. rewrite same_symbols. auto.
- assert (I: it r (Efield a i ty) = false) by assumption. rewrite I. eapply Clight.eval_Efield_struct; [eauto | rewrite sub_type; eassumption | eassumption | eassumption].
- assert (I: it r (Efield a i ty) = false) by assumption. rewrite I. eapply Clight.eval_Efield_union; [eauto | rewrite sub_type; eassumption | eassumption | eassumption].
Qed.

Lemma evals_sub: forall al tys vl, Clight.eval_exprlist ge e le m al tys vl -> forallb (free_in r) al = true -> Clight.eval_exprlist tge e le' m (map (sub r) al) tys vl.
Proof.
  induction 1; intros Q; cbn [map]; [constructor | ]. cbn in Q. apply andb_true_iff in Q. destruct Q.
  econstructor; [apply eval_sub; eassumption | rewrite sub_type; eassumption | auto].
Qed.

Lemma reads_variable: forall a y ty, reads ge e le m a (Evar y ty) -> a = Evar y ty.
Proof.
  intros * R. inv R; auto.
- unfold constant in *. destruct v; discriminate.
- unfold literal in *. destruct v; discriminate.
Qed.

Lemma reads_it: forall a a', reads ge e le m a a' -> it r a' = it r a /\ (it r a = true -> a' = a).
Proof.
  intros * R. destruct r as [r0 | ]; [ | split; [destruct a; destruct a'; reflexivity | destruct a; discriminate]].
  assert (Z: forall y ty, it (Some r0) (Econst_int y ty) = false) by reflexivity.
  inv R; auto; try (split; [reflexivity | discriminate]);
    try (split; [ | discriminate]; unfold constant, literal in *; match goal with Y: match ?w with _ => _ end = _ |- _ => destruct w; try discriminate Y; inv Y; reflexivity end).
  assert (D: (exists y t, a'0 = Evar y t) \/ it (Some r0) (Efield a'0 i ty) = false) by (destruct a'0; eauto).
  assert (D1: (exists y t, a0 = Evar y t) \/ it (Some r0) (Efield a0 i ty) = false) by (destruct a0; eauto).
  destruct D as [(y & t & ->) | D]; [apply reads_variable in H; subst; auto | ].
  destruct D1 as [(y & t & ->) | D1]; [inv H; cbn in D |- *; rewrite D; split; [reflexivity | discriminate] | ].
  rewrite D, D1. split; [reflexivity | discriminate].
Qed.

Lemma reads_sub: forall a a', reads ge e le m a a' -> free_in r a = true -> reads tge e le' m (sub r a) (sub r a') /\ free_in r a' = true.
Proof.
  assert (EV: forall a v, Clight.eval_expr ge e le m a v -> free_in r a = true -> Clight.eval_expr tge e le' m (sub r a) v) by (apply eval_sub).
  induction 1; intros Q; cbn [free_in] in Q; repeat match goal with Y: _ && _ = true |- _ => apply andb_true_iff in Y; destruct Y end;
    repeat match goal with Y: free_in r ?a = true -> _, Z: free_in r ?a = true |- _ => destruct (Y Z); clear Y end.
- split; [constructor | auto].
- assert (X: sub r c = c /\ free_in r c = true) by (unfold constant in *; destruct v; try discriminate; match goal with Y: Some _ = Some _ |- _ => inv Y end; auto).
  destruct X as [-> X]. split; [ | exact X]. cbn [sub]. eapply reads_answer with (v1 := v1) (v2 := v2); rewrite ?sub_type; eauto.
- assert (X: free_in r a = true /\ In (sub r a) (sources op (typeof a1) (typeof a2) (sub r a1') (sub r a2'))).
  { split; [ | rewrite sources_map; apply in_map; assumption]. match goal with Y: In a _ |- _ => rename Y into J end. unfold sources in J.
    destruct op; try contradiction; try destruct (classify_add _ _); try destruct (classify_sub _ _); try contradiction; cbn in J; intuition (subst; auto). }
  destruct X as [X1 X2]. split; [ | rewrite free_shifted; exact X1].
  change (sub r (shifted a n ty)) with (shifted (sub r a) n ty). cbn [sub]. eapply reads_pointer with (v1 := v1) (v2 := v2) (v := v); rewrite ?sub_type; eauto.
  change (shifted (sub r a) n ty) with (sub r (shifted a n ty)). apply EV; auto. rewrite free_shifted. exact X1.
- assert (X: sub r c = c /\ free_in r c = true) by (unfold literal in *; destruct v; try discriminate; match goal with Y: Some _ = Some _ |- _ => inv Y end; auto).
  destruct X as [-> X]. split; [ | exact X]. eapply reads_number; eauto.
- split; [apply reads_address; auto | rewrite free_shifted; destruct r; reflexivity].
- split; [apply reads_binop; auto | cbn; rewrite andb_true_iff; auto].
- split; [apply reads_unop; auto | auto].
- split; [apply reads_cast; auto | auto].
- destruct (reads_it _ _ H) as [I _]. split; [apply reads_addrof; auto | cbn; rewrite I, andb_true_iff; auto].
- split; [apply reads_deref; auto | auto].
- split; [ | auto]. destruct (reads_it _ _ (reads_field _ _ _ _ _ i ty _ H)) as [I J]. cbn [sub]. rewrite I. destruct (it r (Efield a i ty)); [constructor | apply reads_field; auto].
Qed.

Lemma reads_list_sub: forall al al', list_forall2 (reads ge e le m) al al' -> forallb (free_in r) al = true ->
  list_forall2 (reads tge e le' m) (map (sub r) al) (map (sub r) al') /\ forallb (free_in r) al' = true.
Proof.
  induction 1; intros Q; cbn in *; [split; [constructor | auto] | ]. apply andb_true_iff in Q. destruct Q as [Q1 Q2].
  destruct (reads_sub _ _ H Q1). destruct (IHlist_forall2 Q2). rewrite andb_true_iff. split; [constructor; auto | auto].
Qed.

End EXPRESSIONS.

(** *** Statements *)

Lemma put_seq: forall r sl, put r (seq_of_labeled_statement sl) = seq_of_labeled_statement (put_cases r sl).
Proof. induction sl; simpl; congruence. Qed.

Lemma put_select: forall r n sl, select_switch n (put_cases r sl) = put_cases r (select_switch n sl).
Proof.
  intros.
  assert (D: forall sl, select_switch_default (put_cases r sl) = put_cases r (select_switch_default sl)).
  { induction sl0 as [ | [c | ] s sl0 IH]; simpl; auto. }
  assert (Q: forall sl, select_switch_case n (put_cases r sl) = option_map (put_cases r) (select_switch_case n sl)).
  { induction sl0 as [ | [c | ] s sl0 IH]; simpl; auto. destruct (zeq c n); auto. }
  unfold select_switch. rewrite Q, D. destruct (select_switch_case n sl); reflexivity.
Qed.

Lemma clean_seq: forall r sl, clean_cases r sl = true -> clean r (seq_of_labeled_statement sl) = true.
Proof. induction sl; simpl; auto. rewrite !andb_true_iff. tauto. Qed.

Lemma clean_select: forall r n sl, clean_cases r sl = true -> clean_cases r (select_switch n sl) = true.
Proof.
  intros r n sl S. unfold select_switch.
  assert (D: clean_cases r (select_switch_default sl) = true).
  { induction sl as [ | [k | ] s sl IH]; auto. cbn in S. apply andb_true_iff in S. exact (IH (proj2 S)). }
  assert (C: forall c, select_switch_case n sl = Some c -> clean_cases r c = true).
  { clear D. induction sl as [ | [k | ] s sl IH]; intros c E; [discriminate | | ];
      pose proof S as S'; cbn in S'; apply andb_true_iff in S'; cbn in E.
    - destruct (zeq k n); [inv E; exact S | exact (IH (proj2 S') _ E)].
    - exact (IH (proj2 S') _ E). }
  destruct (select_switch_case n sl); auto.
Qed.

Lemma label_fields: forall l s k s1 k1, find_label l s k = Some (s1, k1) -> fields_in k1 = fields_in k
with label_fields_cases: forall l sl k s1 k1, find_label_ls l sl k = Some (s1, k1) -> fields_in k1 = fields_in k.
Proof.
- intros l. induction s; intros k s' k' F; simpl in F; try discriminate.
  + destruct (find_label l s1 _) as [[] | ] eqn:Y; [inv F; apply IHs1 in Y; exact Y | eauto].
  + destruct (find_label l s1 _) as [[] | ] eqn:Y; [inv F; eauto | eauto].
  + destruct (find_label l s1 _) as [[] | ] eqn:Y; [inv F; apply IHs1 in Y; exact Y | apply IHs2 in F; exact F].
  + apply label_fields_cases in F. exact F.
  + destruct (ident_eq l l0); [inv F; auto | eauto].
- intros l. induction sl; intros k s' k' F; simpl in F; try discriminate.
  destruct (find_label l s _) as [[] | ] eqn:Y; [inv F; apply label_fields in Y; exact Y | eauto].
Qed.

Lemma label_at: forall m r l s k k', clean r s = true -> conts m r k k' ->
  match find_label l s k with
  | Some (s1, k1) => exists k1', find_label l (put r s) k' = Some (put r s1, k1') /\ clean r s1 = true /\ conts m r k1 k1'
  | None => find_label l (put r s) k' = None end
with cases_label_at: forall m r l sl k k', clean_cases r sl = true -> conts m r k k' ->
  match find_label_ls l sl k with
  | Some (s1, k1) => exists k1', find_label_ls l (put_cases r sl) k' = Some (put r s1, k1') /\ clean r s1 = true /\ conts m r k1 k1'
  | None => find_label_ls l (put_cases r sl) k' = None end.
Proof.
- intros m r l.
  assert (SEQ: forall s1 s2 k1 k1' k2 k2',
     (forall k k', conts m r k k' -> match find_label l s1 k with Some (s0, k0) => exists kx, find_label l (put r s1) k' = Some (put r s0, kx) /\ clean r s0 = true /\ conts m r k0 kx | None => find_label l (put r s1) k' = None end) ->
     (forall k k', conts m r k k' -> match find_label l s2 k with Some (s0, k0) => exists kx, find_label l (put r s2) k' = Some (put r s0, kx) /\ clean r s0 = true /\ conts m r k0 kx | None => find_label l (put r s2) k' = None end) ->
     conts m r k1 k1' -> conts m r k2 k2' ->
     match match find_label l s1 k1 with Some sk => Some sk | None => find_label l s2 k2 end with
     | Some (s0, k0) => exists kx, match find_label l (put r s1) k1' with Some sk => Some sk | None => find_label l (put r s2) k2' end = Some (put r s0, kx) /\ clean r s0 = true /\ conts m r k0 kx
     | None => match find_label l (put r s1) k1' with Some sk => Some sk | None => find_label l (put r s2) k2' end = None end).
  { intros * H1 H2 A1 A2. specialize (H1 _ _ A1). specialize (H2 _ _ A2). destruct (find_label l s1 k1) as [[] | ].
    - destruct H1 as (x0 & -> & Z). eauto.
    - rewrite H1. exact H2. }
  induction s; intros k k' C A; cbn [put clean] in *; cbn [find_label]; auto; repeat match goal with Y: _ && _ = true |- _ => apply andb_true_iff in Y; destruct Y end.
  + destruct (it r e); reflexivity.
  + destruct (clearing _ _); reflexivity.
  + apply SEQ; [intros; apply IHs1; auto | intros; apply IHs2; auto | constructor; auto | auto].
  + apply SEQ; [intros; apply IHs1; auto | intros; apply IHs2; auto | auto | auto].
  + apply SEQ; [intros; apply IHs1; auto | intros; apply IHs2; auto | constructor; auto | constructor; auto].
  + destruct o; reflexivity.
  + apply cases_label_at; auto. constructor. auto.
  + destruct (ident_eq l l0); [eauto | apply (IHs k k'); auto].
- intros m r l. induction sl; intros k k' C A; cbn [put_cases find_label_ls clean_cases] in *; auto. apply andb_true_iff in C. destruct C as [C1 C2].
  pose proof (label_at m r l s (Kseq (seq_of_labeled_statement sl) k) (Kseq (put r (seq_of_labeled_statement sl)) k') C1 (conts_seq _ _ _ _ _ (clean_seq _ _ C2) A)) as Y.
  rewrite put_seq in Y. destruct (find_label l s (Kseq _ k)) as [[] | ].
  + destruct Y as (x0 & -> & Z). eauto.
  + rewrite Y. apply IHsl; auto.
Qed.

Lemma conts_calls: forall m r k k', conts m r k k' -> forall r', conts m r' (call_cont k) (call_cont k').
Proof. induction 1; intros; simpl; auto; constructor; auto. Qed.

Lemma call_fields: forall k, fields_in (call_cont k) = fields_in k.
Proof. induction k; auto. Qed.

(** *** Two running functions have different fields *)

Definition apart (s: state) : Prop :=
  NoDup (map fst (fields s)) /\ forall b o, In (b, o) (fields s) -> Mem.valid_block (mem_of s) b.

Lemma keeps_name: forall g e m vars e' m' y v, alloc_variables g e m vars e' m' -> ~ In y (map fst vars) -> e!y = v -> e'!y = v.
Proof. induction 1; cbn; intros N X; auto. apply IHalloc_variables; [tauto | ]. rewrite PTree.gso; auto. Qed.

Lemma entered: forall f vl m e le m1, function_entry2 ge f vl m e le m1 ->
  (forall r, rm f = Some r -> exists b, e!(room_var r) = Some (b, whole r) /\ forall v o, Mem.load Mptr m1 b o = Some v -> v = Vundef)
  /\ forall y b ty, e!y = Some (b, ty) -> ~ Mem.valid_block m b /\ Mem.valid_block m1 b.
Proof.
  intros * EN. inv EN. split.
- intros r R. destruct (rooms_right _ _ R) as [_ _ _ _ I _]. revert H H2 I. clear - x. generalize (fn_vars f) empty_env.
  intros vars e0 ND AL. revert ND. induction AL; intros ND I; [destruct I | ].
  cbn in ND. inv ND. destruct I as [I | I]; [inv I | auto].
  assert (X: e2!(room_var r) = Some (b1, whole r))
    by (eapply keeps_name; [exact AL | assumption | apply PTree.gss]).
  exists b1. split; [exact X | ]. intros v o L.
  destruct (Reach.alloc_vars _ _ _ _ _ _ AL) as (_ & _ & _ & SM).
  eapply Mem.load_alloc_same; [exact H | ]. rewrite <- L. symmetry. eapply Mem.load_unchanged_on_1; [apply (SM (fun _ => true)) | eapply Mem.valid_new_block; exact H | reflexivity].
- intros y b ty E. destruct (proj1 (proj2 (proj2 (Reach.alloc_vars _ _ _ _ _ _ H2))) _ _ _ E) as [X | X]; [rewrite PTree.gempty in X; discriminate | exact X].
Qed.

Lemma entered_seen: forall f vl m e le m1, function_entry2 ge f vl m e le m1 -> seen f e.
Proof.
  intros * EN r y R I. destruct (rooms_right _ _ R) as [_ _ _ _ _ Z]. destruct (Z _ I) as [_ N]. inv EN.
  eapply keeps_name; [eassumption | exact N | apply PTree.gempty].
Qed.

Lemma apart_step: forall s t s', loose_step ge s t s' -> apart s -> apart s'.
Proof.
  intros * ST [N V].
  assert (V1: forall b o, In (b, o) (fields s) -> Mem.valid_block (mem_of s') b) by (intros; eapply Failures.valid_step; eauto).
  assert (SAME: fields s' = fields s -> apart s') by (intros E; split; rewrite E; auto).
  assert (LESS: forall l, fields s = l ++ fields s' -> apart s').
  { intros l E. rewrite E, map_app in N. split; [ | intros b o I; apply V1 with (o := o); rewrite E; apply in_or_app; auto].
    clear - N. induction l; cbn in N; auto. inv N. auto. }
  inv_loose ST; try (apply SAME; cbn [fields fields_in]; rewrite ?call_fields; reflexivity); try (eapply LESS; cbn [fields]; rewrite call_fields; reflexivity).
- eapply LESS. reflexivity.
- apply SAME. cbn [fields]. match goal with X: find_label _ _ _ = _ |- _ => apply label_fields in X; rewrite X, call_fields end. reflexivity.
- match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => destruct (entered _ _ _ _ _ _ X) as [_ NW] end.
  split; cbn [fields mem_of] in *; unfold field_here; destruct (rm f) as [r0 | ]; try (split; auto; fail); auto;
    (destruct (e!(room_var r0)) as [[b ty] | ] eqn:E; cbn [app map fst]; auto; destruct (NW _ _ _ E) as [N1 N2]).
  + constructor; auto. intros I. apply N1. apply in_map_iff in I. destruct I as ([b1 o1] & E1 & I). cbn in E1. subst b1. eapply V; eauto.
  + intros b1 o1 [I | I]; [inv I; exact N2 | eapply V1; eauto].
Qed.

(** *** Steps *)

Definition kept (s s': state) : Prop := forall b o, In (b, o) (fields s) -> In (b, o) (fields s') -> ~ names_it s b o ->
  Mem.load Mptr (mem_of s') b o = Mem.load Mptr (mem_of s) b o.

(** The new program does the same to the memory, but it does not write to the field. *)

Definition near (s s' q': state) : Prop :=
  mem_of q' = mem_of s' \/ exists b o v, In (b, o) (fields s') /\ Mem.store Mptr (mem_of q') b o v = Some (mem_of s').

Definition unchanged (L: list (block * Z)) (m m': mem) : Prop := forall b o, In (b, o) L -> Mem.load Mptr m' b o = Mem.load Mptr m b o.

Lemma frame_keeps: forall m m' f e le le', frame m f e le le' -> unchanged (field_here f e) m m' -> frame m' f e le le'.
Proof.
  intros * [A B] U. split; auto. intros r R. destruct (B _ R) as (b & E & L). exists b. split; auto. intros v LV. apply L. rewrite <- LV. symmetry. apply U.
  unfold field_here. rewrite R, E. left. reflexivity.
Qed.

Lemma conts_keeps: forall m m' r k k', conts m r k k' -> unchanged (fields_in k) m m' -> conts m' r k k'.
Proof.
  induction 1; intros U; constructor; auto.
- apply IHconts. intros b o0 I. apply U. cbn. apply in_or_app. auto.
- eapply frame_keeps; eauto. intros b o0 I. apply U. cbn. apply in_or_app. auto.
Qed.

Lemma frame_set: forall m f e le le' y v, frame m f e le le' -> own (rm f) y = false -> frame m f e (PTree.set y v le) (PTree.set y v le').
Proof.
  intros * [A B] N. split.
- intros z O. rewrite !PTree.gsspec. destruct (peq z y); auto.
- intros r R. destruct (B _ R) as (b & E & L). exists b. split; auto. intros w LV. rewrite PTree.gso; auto. intros <-. rewrite R in N. cbn in N. rewrite Pos.eqb_refl in N. discriminate.
Qed.

Lemma frame_result: forall m f e le le' o v, frame m f e le le' -> free_result (rm f) o = true -> frame m f e (set_opttemp o v le) (set_opttemp o v le').
Proof. intros * F O. destruct o; cbn in *; auto. apply frame_set; auto. destruct (own _ _); [discriminate | reflexivity]. Qed.

Lemma cast_fits: forall v ty ty1 at1 m w, sem_cast v ty (Tpointer ty1 at1) m = Some w -> Val.load_result Mptr w = w.
Proof.
  intros * C. unfold sem_cast in C.
  assert (K: match classify_cast ty (Tpointer ty1 at1) with cast_case_pointer | cast_case_i2l _ | cast_case_default => True | _ => False end)
    by (destruct ty as [ | [] [] | | [] | | | | | ]; exact Logic.I).
  destruct (classify_cast _ _); try contradiction; destruct v; try discriminate C; repeat match type of C with (if ?b then _ else _) = _ => destruct b; [ | discriminate C] end; inv C; reflexivity.
Qed.

Lemma at_step: forall f s k e le m t s', loose_step ge (State f s k e le m) t s' -> apart (State f s k e le m) -> kept (State f s k e le m) s' ->
  clearing (rm f) s = false -> (forall b o, ~ clears s' b o) -> seen f e -> forall k' le', clean (rm f) s = true -> conts m (rm f) k k' -> frame m f e le le' ->
  exists q', loose_step tge (State (fn f) (put (rm f) s) k' e le' m) t q' /\ linked (mem_of q') s' q' /\ near (State f s k e le m) s' q'.
Proof.
  intros * H AP KP NCL NCS SE k' le' CL CK FR.
  assert (RS: forall a a', reads ge e le m a a' -> free_in (rm f) a = true -> reads tge e le' m (sub (rm f) a) (sub (rm f) a') /\ free_in (rm f) a' = true) by (apply reads_sub; exact FR).
  assert (EV: forall a v, Clight.eval_expr ge e le m a v -> free_in (rm f) a = true -> Clight.eval_expr tge e le' m (sub (rm f) a) v) by (apply eval_sub; exact FR).
  inversion H as [? ? s1 ? ? ? ? ? ? R FS | | ]; subst.
  inversion FS as [? ? ? ? ? ? ? ? tyargs tyres cconv more vf vl fd CF EF EA FF TF MO | ? ? ? NC ST]; subst.
- apply reads_in_shape in R. destruct R as (a0 & al0 & -> & R1 & R2). cbn [clean] in CL. rewrite !andb_true_iff in CL. destruct CL as [[C0 C1] C2].
  destruct (RS _ _ R1 C1) as [R1' C1']. destruct (reads_list_sub _ _ _ _ _ FR _ _ R2 C2) as [R2' C2'].
  exists (Callstate (fdef fd) (received fd tyargs vl) (Kcall optid (fn f) e le' k') m). split; [ | split].
  + cbn [put]. rewrite NCL. eapply loose_state; [apply in_call; eassumption | ].
    rewrite <- (same_received fd). eapply full_call with (vf := vf) (more := more); eauto using find_same; [rewrite sub_type; exact CF | eapply evals_sub; eauto | rewrite same_type; auto].
  + apply linked_call; [intros; constructor; auto | exact NCS].
  + left. reflexivity.
- assert (TO: forall s0 s3 s2 k2 k2' m2, reads_in tge e le' m s0 s3 -> calling (State (fn f) s3 k' e le' m) = false ->
     step2 tge (State (fn f) s3 k' e le' m) t (State (fn f) (put (rm f) s2) k2' e le' m2) -> m2 = m -> clean (rm f) s2 = true -> conts m (rm f) k2 k2' ->
     exists q', loose_step tge (State (fn f) s0 k' e le' m) t q' /\ linked (mem_of q') (State f s2 k2 e le m2) q' /\ near (State f s k e le m) (State f s2 k2 e le m2) q').
  { intros * X Y Z -> C2 K2. eexists. split; [eapply loose_state; [exact X | apply full_other; [exact Y | exact Z]] | ]. split; [constructor; auto | left; reflexivity]. }
  assert (GO: forall s0 s2 k2 k2', calling (State (fn f) s0 k' e le' m) = false -> step2 tge (State (fn f) s0 k' e le' m) t (State (fn f) (put (rm f) s2) k2' e le' m) -> clean (rm f) s2 = true -> conts m (rm f) k2 k2' ->
     exists q', loose_step tge (State (fn f) s0 k' e le' m) t q' /\ linked (mem_of q') (State f s2 k2 e le m) q' /\ near (State f s k e le m) (State f s2 k2 e le m) q').
  { intros. eapply TO; eauto. apply in_same. }
  unfold step2 in ST. inv ST; try discriminate NC;
  apply reads_in_shape in R; cbn beta iota in R.
  + destruct R as (a3 & a4 & -> & R1 & R2). cbn [clean] in CL. apply andb_true_iff in CL. destruct CL as [C1 C2].
    destruct (RS _ _ R2 C2) as [R2' C2']. destruct (RS _ _ R1 C1) as [R1' C1']. destruct (reads_it f e le m _ _ R1) as [IT SAME].
    match goal with X: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => rename X into LV end. match goal with X: Clight.eval_expr _ _ _ _ _ _ |- _ => rename X into EX end.
    match goal with X: sem_cast _ _ _ _ = _ |- _ => rename X into SC end. match goal with X: assign_loc _ _ _ _ _ _ _ _ |- _ => rename X into AL end.
    cbn [put]. destruct (it (rm f) a3) eqn:I.
    * specialize (SAME eq_refl). subst a1. assert (RM: exists r0, rm f = Some r0) by (destruct (rm f); [eauto | discriminate I]). destruct RM as [r0 RM].
      pose proof I as I3. rewrite RM in I3. apply it_shape in I3. subst a3. destruct (place_of _ _ _ _ _ FR _ _ _ _ RM LV) as (E & O & ->). destruct (rooms_right _ _ RM) as [_ (ty & at1 & K) _ _ _ _].
      cbn [typeof] in *. rewrite K in SC, AL. inv AL; try discriminate.
      match goal with X: access_mode _ = By_value ?c |- _ => assert (c = Mptr) by (cbn in X; congruence) end. subst chunk.
      match goal with X: Mem.storev _ _ _ _ = _ |- _ => simpl in X; destruct (zle _ _); [rename X into SV | discriminate X] end. rewrite O in SV.
      assert (FH: field_here f e = (loc, start r0) :: nil) by (unfold field_here; rewrite RM, E; reflexivity).
      assert (UN: unchanged (fields_in k) m m').
      { intros b o I1. apply KP; cbn [fields]; try (apply in_or_app; right; exact I1). intros [_ I2]. rewrite FH in I2. destruct I2 as [I2 | []]. inv I2.
        destruct AP as [N _]. cbn [fields] in N. rewrite FH in N. inv N. match goal with X: ~ In _ _ |- _ => apply X end. apply in_map_iff. exists (b, start r0). auto. }
      exists (State (fn f) Sskip k' e (PTree.set (instead r0) v le') m). split; [ | split].
      -- replace (name_of (rm f)) with (instead r0) by (rewrite RM; reflexivity). eapply loose_state; [apply in_set, reads_cast; exact R2' | ]. apply full_other; [reflexivity | ]. apply step_set. rewrite K. econstructor; [apply EV; eauto | rewrite sub_type; exact SC].
      -- change Sskip with (put (rm f) Sskip) at 2. apply linked_state; [reflexivity | eapply conts_keeps; eauto | | exact SE]. destruct FR as [A B]. split.
         ++ intros y OW. rewrite PTree.gso; auto. intros ->. rewrite RM in OW. cbn in OW. rewrite Pos.eqb_refl in OW. discriminate.
         ++ intros r1 R3. rewrite RM in R3. inv R3. exists loc. split; auto. intros w LW. rewrite PTree.gss.
            rewrite (Mem.load_store_same _ _ _ _ _ _ SV), (cast_fits _ _ _ _ _ _ SC) in LW. exact LW.
      -- right. exists loc, (start r0), v. split; [cbn [fields]; rewrite FH; left; reflexivity | exact SV].
    * assert (UN: unchanged (fields (State f (Sassign a3 a4) k e le m)) m m').
      { intros b o I1. apply KP; auto. intros [I2 _]. congruence. }
      exists (State (fn f) Sskip k' e le' m'). split; [ | split].
      -- eapply loose_state; [apply in_assign; eassumption | ]. apply full_other; [reflexivity | ].
         eapply step_assign; [eapply eval_sub; eauto | apply EV; eauto | rewrite !sub_type; eassumption | rewrite sub_type; apply same_assign; eassumption].
      -- change Sskip with (put (rm f) Sskip) at 2. constructor; [reflexivity | eapply conts_keeps; eauto | eapply frame_keeps; eauto | exact SE]; intros b o I1; apply UN; apply in_or_app; auto.
      -- left. reflexivity.
  + destruct R as (a3 & -> & R1). cbn [clean] in CL. apply andb_true_iff in CL. destruct CL as [C1 C2]. destruct (RS _ _ R1 C2) as [R1' C2'].
    exists (State (fn f) Sskip k' e (PTree.set id v le') m). split; [ | split; [ | left; reflexivity]].
    * cbn [put]. eapply loose_state; [apply in_set; eassumption | apply full_other; [reflexivity | apply step_set; apply EV; eassumption]].
    * change Sskip with (put (rm f) Sskip) at 2. constructor; auto. apply frame_set; auto. destruct (own _ _); [discriminate | reflexivity].
  + destruct R as (al3 & -> & R1). cbn [clean] in CL. apply andb_true_iff in CL. destruct CL as [C1 C2]. destruct (reads_list_sub _ _ _ _ _ FR _ _ R1 C2) as [R1' C2'].
    assert (UN: unchanged (fields (State f (Sbuiltin optid ef tyargs al3) k e le m)) m m') by (intros b o I1; apply KP; auto).
    exists (State (fn f) Sskip k' e (set_opttemp optid vres le') m'). split; [ | split; [ | left; reflexivity]].
    * cbn [put]. eapply loose_state; [apply in_builtin; eassumption | apply full_other; [reflexivity | ]]. eapply step_builtin; [eapply evals_sub; eauto | ].
      eapply external_call_symbols_preserved; [exact (Genv.senv_transf progmatch) | eassumption].
    * change Sskip with (put (rm f) Sskip) at 2. constructor; auto; [eapply conts_keeps; eauto | apply frame_result; auto; eapply frame_keeps; eauto]; intros b o I1; apply UN; apply in_or_app; auto.
  + subst s. cbn [clean] in CL. apply andb_true_iff in CL. destruct CL. eapply GO; [reflexivity | constructor | auto | constructor; auto].
  + subst s. inv CK. eapply GO; [reflexivity | constructor | auto | auto].
  + subst s. inv CK. eapply (GO Scontinue Scontinue); [reflexivity | constructor | auto | auto].
  + subst s. inv CK. eapply (GO Sbreak Sbreak); [reflexivity | constructor | auto | auto].
  + destruct R as (a3 & -> & R1). pose proof (reads_type _ _ _ _ _ _ R1) as T. cbn [clean] in CL. rewrite !andb_true_iff in CL. destruct CL as [[C0 C1] C2]. destruct (RS _ _ R1 C0) as [R1' C0'].
    eapply (TO _ _ (if b then s0 else s2)); [cbn [put]; apply in_if; eassumption | reflexivity | | reflexivity | destruct b; auto | exact CK].
    replace (put (rm f) (if b then s0 else s2)) with (if b then put (rm f) s0 else put (rm f) s2) by (destruct b; reflexivity).
    eapply step_ifthenelse; [apply EV; eassumption | rewrite sub_type; eassumption].
  + subst s. cbn [clean] in CL. pose proof CL as CL'. apply andb_true_iff in CL'. destruct CL'. eapply GO; [reflexivity | constructor | auto | constructor; auto].
  + match goal with X: _ \/ _ |- _ => rename X into OR end.
    assert (s1 = s) by (destruct OR; subst; auto). subst s1. inv CK.
    destruct OR; subst; (eapply GO; [reflexivity | apply step_skip_or_continue_loop1; auto | auto | constructor; assumption]).
  + subst s. inv CK. eapply (GO Sbreak Sskip); [reflexivity | apply step_break_loop1 | auto | assumption].
  + subst s. inv CK. eapply (GO Sskip (Sloop s0 s2)); [reflexivity | apply step_skip_loop2 | cbn; rewrite andb_true_iff; auto | assumption].
  + subst s. inv CK. eapply (GO Sbreak Sskip); [reflexivity | apply step_break_loop2 | auto | assumption].
  + subst s.
    assert (UN: unchanged (fields_in (call_cont k)) m m') by (intros b o I1; apply KP; auto; cbn [fields]; rewrite call_fields in I1; apply in_or_app; auto).
    eexists. split; [apply step2_loose; apply step_return_0; eassumption | ]. split; [ | left; reflexivity]. apply linked_return. intros. eapply conts_keeps; [eapply conts_calls; eauto | exact UN].
  + destruct R as (a3 & -> & R1). cbn [clean] in CL. destruct (RS _ _ R1 CL) as [R1' C1'].
    assert (UN: unchanged (fields_in (call_cont k)) m m') by (intros b o I1; apply KP; auto; cbn [fields]; rewrite call_fields in I1; apply in_or_app; auto).
    exists (Returnstate v' (call_cont k') m'). split; [ | split; [ | left; reflexivity]].
    * cbn [put]. eapply loose_state; [apply in_return; eassumption | apply full_other; [reflexivity | eapply step_return_1; [apply EV; eassumption | rewrite sub_type; eassumption | eassumption]]].
    * apply linked_return. intros. eapply conts_keeps; [eapply conts_calls; eauto | exact UN].
  + subst s.
    assert (UN: unchanged (fields_in k) m m') by (intros b o I1; apply KP; auto; cbn [fields]; apply in_or_app; auto).
    assert (C: (forall r, conts m r k k') /\ is_call_cont k') by (inv CK; try contradiction; split; try exact Logic.I; intros; constructor; auto).
    destruct C. eexists. split; [apply step2_loose; apply step_skip_call; eassumption | ]. split; [ | left; reflexivity]. apply linked_return. intros. eapply conts_keeps; eauto.
  + destruct R as (a3 & -> & R1). cbn [clean] in CL. apply andb_true_iff in CL. destruct CL as [C0 C1]. destruct (RS _ _ R1 C0) as [R1' C0'].
    eapply (TO _ _ (seq_of_labeled_statement (select_switch n sl))); [cbn [put]; apply in_switch; eassumption | reflexivity | | reflexivity | apply clean_seq, clean_select; auto | apply conts_switch; exact CK].
    rewrite put_seq, <- put_select. eapply step_switch; [apply EV; eassumption | rewrite sub_type; eassumption].
  + match goal with X: _ \/ _ |- _ => rename X into OR end.
    assert (s1 = s) by (destruct OR; subst; auto). subst s1. inv CK.
    destruct OR; subst; (eapply (GO _ Sskip); [reflexivity | apply step_skip_break_switch; auto | auto | assumption]).
  + subst s. inv CK. eapply (GO Scontinue Scontinue); [reflexivity | apply step_continue_switch | auto | assumption].
  + subst s. eapply GO; [reflexivity | constructor | exact CL | exact CK].
  + subst s.
    assert (CB: clean (rm f) (fn_body f) = true).
    { destruct (rm f) as [r0 | ] eqn:RM; [apply (rooms_right _ _ RM) | ]. apply clean_none. }
    match goal with X: find_label ?l (fn_body f) (call_cont k) = _ |- _ =>
      pose proof (label_at m (rm f) l (fn_body f) _ _ CB (conts_calls _ _ _ _ CK _)) as Z; rewrite X in Z; destruct Z as (k1' & Z1 & Z2 & Z3) end.
    eapply GO; [reflexivity | apply step_goto; exact Z1 | exact Z2 | exact Z3].
Qed.

Lemma binds: forall l vl le le1, bind_parameter_temps l vl le = Some le1 -> forall N le', (forall y, N y = false -> le'!y = le!y) ->
  exists le1', bind_parameter_temps l vl le' = Some le1' /\ (forall y, N y = false -> le1'!y = le1!y) /\ forall y, ~ In y (var_names l) -> le1'!y = le'!y.
Proof.
  induction l as [ | [z t] l IH]; intros vl le le1 B N le' AG; destruct vl; simpl in *; try discriminate; [inv B; eauto | ].
  destruct (IH _ _ _ B N (PTree.set z v le')) as (le2 & B2 & AG2 & O2); [intros y NY; rewrite !PTree.gsspec; destruct (peq y z); auto | ].
  exists le2. split; [exact B2 | split; [exact AG2 | ]]. intros y NI. rewrite O2 by tauto. apply PTree.gso. intros ->. apply NI. auto.
Qed.

Lemma enter_same: forall f vl m e le m1, function_entry2 ge f vl m e le m1 -> exists le', function_entry2 tge (fn f) vl m e le' m1 /\ frame m1 f e le le'.
Proof.
  intros * EN. pose proof (proj1 (entered _ _ _ _ _ _ EN)) as FI. inv EN.
  destruct (binds _ _ _ _ ltac:(eassumption) (own (rm f)) (create_undef_temps (fn_temps (fn f)))) as (le' & B & AG & O).
  { intros y NY. cbn [fn_temps roomy_function]. destruct (rm f) as [r | ]; [ | reflexivity]. cbn. apply PTree.gso. intros ->. cbn in NY. rewrite Pos.eqb_refl in NY. discriminate. }
  exists le'. split.
- constructor; auto; [ | apply same_alloc; auto].
  cbn [fn_params fn_temps roomy_function]. destruct (rm f) as [r | ] eqn:R; [ | assumption]. cbn.
  apply list_disjoint_cons_r; auto. apply (rooms_right _ _ R).
- split; auto. intros r R. destruct (FI _ R) as (b & E & V). exists b. split; auto. intros v L. rewrite (V _ _ L).
  rewrite O by (apply (rooms_right _ _ R)). cbn [fn_temps roomy_function]. rewrite R. cbn. apply PTree.gss.
Qed.

(** *** Clearing *)

Lemma pointer_cast: forall b o ty ty1 at1 m w, sem_cast (Vptr b o) ty (Tpointer ty1 at1) m = Some w -> w = Vptr b o.
Proof.
  intros * C. unfold sem_cast in C.
  assert (K: match classify_cast ty (Tpointer ty1 at1) with cast_case_pointer | cast_case_i2l _ | cast_case_default => True | _ => False end)
    by (destruct ty as [ | [] [] | | [] | | | | | ]; exact Logic.I).
  destruct (classify_cast _ _); try contradiction; cbn in C; congruence.
Qed.

Lemma its_address: forall r0 a, address_of_it r0 a = true ->
  (forall r1, sub r1 a = a)
  /\ (forall g e le m a', reads g e le m a a' -> a' = a)
  /\ forall g e le m v b, e!(room_var r0) = Some (b, whole r0) -> Clight.eval_expr g e le m a v ->
       v = Vptr b Ptrofs.zero /\ forall g' le', Clight.eval_expr g' e le' m a v.
Proof.
  induction a; intros A; try discriminate A; cbn in A.
- destruct a; try discriminate A. apply andb_true_iff in A. destruct A as [A1 A2]. apply Pos.eqb_eq in A1. apply proj_sumbool_true in A2. subst.
  split; [reflexivity | split].
  + intros * R. inv R; auto. match goal with X: reads _ _ _ _ _ _ |- _ => inv X; auto end.
  + intros * E V. inv V; [ | match goal with X: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
    match goal with X: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X; [ | congruence] end.
    assert (b = loc) by congruence. subst. split; auto. intros. constructor. constructor. auto.
- destruct t; try discriminate A. destruct (IHa A) as (S1 & R1 & E1). split; [intros; cbn [sub]; rewrite S1; reflexivity | split].
  + intros * R. inv R; auto. match goal with X: reads _ _ _ _ _ _ |- _ => apply R1 in X; subst; auto end.
  + intros * E V. inv V; [ | match goal with X: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end].
    match goal with X: Clight.eval_expr _ _ _ _ _ _ |- _ => destruct (E1 _ _ _ _ _ _ E X) as [-> E2] end.
    match goal with X: sem_cast _ _ _ _ = _ |- _ => pose proof (pointer_cast _ _ _ _ _ _ _ X); subst; split; auto; intros; econstructor; [apply E2 | exact X] end.
Qed.

(** What such a call does first: [memset] gets the address of the structure, 0 and its size. *)

Definition clearing_args (r: room) (b: block) : list val := Vptr b Ptrofs.zero :: Vint Int.zero :: Vptrofs (Ptrofs.repr (sizeof ge (whole r))) :: nil.

Lemma clearing_call: forall f r0 o a al k e le m t s' b, clearing (Some r0) (Scall o a al) = true -> loose_step ge (State f (Scall o a al) k e le m) t s' ->
  (forall y, In y (zeros r0) -> In y (setters p) /\ e!y = None) -> e!(room_var r0) = Some (b, whole r0) ->
  o = None /\ t = E0 /\ exists y tyres cconv a1 at1 at2 vf sg tys1 res1 cc1, let fd := External (EF_external "memset" sg) tys1 res1 cc1 in
    a = Evar y (Tfunction memset_args tyres cconv) /\ al = a1 :: Econst_int Int.zero (Tint I32 Signed at1) :: Esizeof (whole r0) (Tlong Unsigned at2) :: nil
    /\ address_of_it r0 a1 = true /\ e!y = None /\ Clight.eval_expr ge e le m a vf /\ Genv.find_funct ge vf = Some fd /\ type_of_fundef fd = Tfunction memset_args tyres cconv
    /\ (forall g' le', Clight.eval_expr g' e le' m a1 (Vptr b Ptrofs.zero)) /\ sem_cast (Vptr b Ptrofs.zero) (typeof a1) (Tpointer Tvoid noattr) m = Some (Vptr b Ptrofs.zero)
    /\ s' = Callstate fd (clearing_args r0 b) (Kcall None f e le k) m.
Proof.
  intros * C ST SE E. unfold clearing in C. destruct o; [discriminate C | ]. destruct a as [ | | | | y ty | | | | | | | | | ]; try discriminate C. destruct ty as [ | | | | | | tys res cc | | ]; try discriminate C.
  destruct al as [ | a1 [ | a2 [ | a3 [ | ]]]]; try discriminate C; destruct a2; try discriminate C; destruct t0 as [ | [] [] | | | | | | | ]; try discriminate C; destruct a3; try discriminate C;
    destruct t1 as [ | | [] | | | | | | ]; try discriminate C.
  rewrite !andb_true_iff in C. destruct C as [[[[C1 C2] C3] C4] C5]. apply proj_sumbool_true in C1, C2, C5. subst. destruct (its_address _ _ C3) as (S1 & R1 & E1).
  pose proof (Int.eq_spec i Int.zero) as Z. rewrite C4 in Z. subst i.
  inversion ST as [? ? s1 ? ? ? ? ? ? R FS | | ]; subst. inversion FS as [? ? ? ? ? ? ? ? tyargs tyres cconv more vf vl fd CF EF EA FF TF MO | ? ? ? NC ST2]; subst.
  - apply reads_in_shape in R. destruct R as (a4 & al4 & R & R2 & R3). inv R.
    inv R2. inv R3. inv H3. inv H5. inv H6. apply R1 in H1. subst.
    repeat match goal with X: reads _ _ _ _ (Econst_int _ _) _ |- _ => inv X | X: reads _ _ _ _ (Esizeof _ _) _ |- _ => inv X end.
    cbn [typeof classify_fun] in CF. inv CF. cbn [app memset_args] in EA.
    inversion EA as [ | ? ? ? ? v1 w1 vl1 V1 K1 EA1]; subst. inversion EA1 as [ | ? ? ? ? v2 w2 vl2 V2 K2 EA2]; subst. inversion EA2 as [ | ? ? ? ? v3 w3 vl3 V3 K3 EA3]; subst.
    inversion EA3; subst. destruct (E1 _ _ _ _ _ _ E V1) as [-> E2]. pose proof (pointer_cast _ _ _ _ _ _ _ K1). subst w1.
    assert (v2 = Vint Int.zero) by (inv V2; [reflexivity | match goal with X: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end]). subst v2.
    assert (v3 = Vptrofs (Ptrofs.repr (sizeof ge (whole r0)))) by (inv V3; [reflexivity | match goal with X: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X end]). subst v3.
    assert (w2 = Vint Int.zero) by (change (Some (Vint Int.zero) = Some w2) in K2; congruence). subst w2.
    assert (w3 = Vptrofs (Ptrofs.repr (sizeof ge (whole r0)))) by (change (Some (Vptrofs (Ptrofs.repr (sizeof ge (whole r0)))) = Some w3) in K3; symmetry; injection K3; auto). subst w3.
    destruct (SE _ C1) as [Z1 NY].
    unfold setters in Z1. apply in_map_iff in Z1. destruct Z1 as ([y1 d1] & Y1 & Z1). cbn in Y1. subst y1. apply filter_In in Z1. destruct Z1 as [_ Z1]. cbn [fst] in Z1.
    assert (DF: (PTree_Properties.of_list (prog_defs p))!y = Some (Gfun fd)).
    { clear - EF FF NY. inv EF. match goal with X: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X; [rewrite NY in *; discriminate | ] end.
      match goal with X: deref_loc _ _ _ _ _ _ |- _ => inv X end; try discriminate. cbn in FF. rewrite dec_eq_true in FF.
      change ((prog_defmap (program_of_program p))!y = Some (Gfun fd)). apply Genv.find_def_symbol. exists loc; split; auto. apply Genv.find_funct_ptr_iff; auto. }
    rewrite DF in Z1. destruct fd as [ | ef tys1 res1 cc1]; [discriminate | ]. destruct ef; try discriminate. apply String.eqb_eq in Z1. subst name.
    split; [reflexivity | split; [reflexivity | ]]. do 11 eexists. cbv zeta. split; [reflexivity | split; [reflexivity | ]].
    split; [exact C3 | split; [exact NY | split; [exact EF | split; [exact FF | split; [exact TF | split; [exact E2 | split; [exact K1 | reflexivity]]]]]]].
  - inv R; discriminate NC.
Qed.

Lemma clearing_step: forall f r0 o a al k e le m t s' b, rm f = Some r0 -> clearing (Some r0) (Scall o a al) = true ->
  loose_step ge (State f (Scall o a al) k e le m) t s' -> seen f e -> e!(room_var r0) = Some (b, whole r0) ->
  o = None /\ t = E0 /\ exists fd vl, s' = Callstate fd vl (Kcall None f e le k) m /\ clears s' b (start r0)
    /\ forall k' le', loose_step tge (State (fn f) (Scall None (sub (Some r0) a) (map (sub (Some r0)) al)) k' e le' m) E0 (Callstate (fdef fd) vl (Kcall None (fn f) e le' k') m).
Proof.
  intros * RM C ST SE E.
  destruct (clearing_call _ _ _ _ _ _ _ _ _ _ _ _ C ST (fun y I => conj (proj1 (right_zeros _ _ (rooms_right _ _ RM) y I)) (SE _ _ RM I)) E)
    as (-> & -> & y & tyres & cconv & a1 & at1 & at2 & vf & sg & tys1 & res1 & cc1 & -> & -> & C3 & NY & EF & FF & TF & E2 & K1 & ->). destruct (its_address _ _ C3) as (S1 & _).
  split; [reflexivity | split; [reflexivity | ]]. eexists _, _. split; [reflexivity | split].
  - split; [reflexivity | ]. exists r0. auto.
  - intros. cbn [map]. rewrite S1. cbn [sub]. eapply loose_state; [apply in_same | ].
    pose proof (find_same _ _ FF) as FT. cbn [roomy_fundef] in FT.
    apply (full_call tge (fn f) None) with (more := nil) (vf := vf) (vl := clearing_args r0 b) (tyargs := memset_args) (tyres := tyres) (cconv := cconv);
      [reflexivity | | | exact FT | exact TF | left; reflexivity].
    + inv EF. match goal with X: Clight.eval_lvalue _ _ _ _ _ _ _ _ |- _ => inv X; [congruence | ] end.
      eapply Clight.eval_Elvalue; [apply Clight.eval_Evar_global; [exact NY | rewrite same_symbols; eassumption] | eassumption].
    + cbn [app]. econstructor; [apply E2 | exact K1 | ]. econstructor; [constructor | reflexivity | ]. econstructor; [exact (Clight.eval_Esizeof tge e le' m _ _) | reflexivity | constructor].
Qed.

(** The new variable gets [NULL], and then the new program is right before the same call. *)

Lemma null_first: forall f r0 o a al k e le m, rm f = Some r0 -> clearing (Some r0) (Scall o a al) = true ->
  star loose_step tge (State (fn f) (put (Some r0) (Scall o a al)) k e le m) E0
    (State (fn f) (Scall o (sub (Some r0) a) (map (sub (Some r0)) al)) k e (PTree.set (instead r0) Vnullptr le) m).
Proof.
  intros * RM C. cbn [put]. rewrite C. destruct (rooms_right _ _ RM) as [_ (ty & at1 & K) _ _ _ _].
  eapply star_step with (t1 := E0) (t2 := E0); [apply step2_loose; constructor | | reflexivity].
  eapply star_step with (t1 := E0) (t2 := E0); [apply step2_loose; apply step_set with (v := Vnullptr) | | reflexivity].
  - unfold null_of. rewrite K. econstructor; [constructor | reflexivity].
  - eapply star_step with (t1 := E0) (t2 := E0); [apply step2_loose; constructor | apply star_refl | reflexivity].
Qed.

Definition kept_else (s s': state) : Prop := forall b o, In (b, o) (fields s) -> In (b, o) (fields s') -> ~ names_it s b o -> ~ clears s b o ->
  Mem.load Mptr (mem_of s') b o = Mem.load Mptr (mem_of s) b o.

Lemma one_step: forall s t s' q, loose_step ge s t s' -> linked (mem_of s) s q -> apart s -> kept_else s s' ->
  (forall b o, clears s' b o -> asks s) -> (forall b o v, clears s b o -> Mem.load Mptr (mem_of s') b o = Some v -> v = Vnullptr) ->
  exists q1, (forall m2, star loose_step tge (with_mem m2 q) E0 (with_mem m2 q1)) /\ ready (mem_of s) s q1
    /\ exists q', loose_step tge q1 t q' /\ linked (mem_of q') s' q' /\ near s s' q'.
Proof.
  intros * H R AP KE AS NU.
  assert (ONE: (exists q', loose_step tge q t q' /\ linked (mem_of q') s' q' /\ near s s' q') ->
    exists q1, (forall m2, star loose_step tge (with_mem m2 q) E0 (with_mem m2 q1)) /\ ready (mem_of s) s q1 /\ exists q', loose_step tge q1 t q' /\ linked (mem_of q') s' q' /\ near s s' q').
  { intros X. exists q. split; [intros; apply star_refl | split; [apply ready_linked; exact R | exact X]]. }
  assert (KP: (forall b o, ~ clears s b o) -> kept s s') by (intros NC b o I1 I2 I3; apply KE; auto).
  inversion R; subst.
- destruct (clearing (rm f) s0) eqn:C.
  + destruct (rm f) as [r0 | ] eqn:RM; [ | discriminate C]. pose proof C as C'. destruct s0; try discriminate C'. clear C'.
    match goal with X: frame _ _ _ _ _ |- _ => rename X into FR end. pose proof (proj2 FR _ RM) as (b & E & _).
    destruct (clearing_step _ _ _ _ _ _ _ _ _ _ _ _ RM C H ltac:(assumption) E) as (-> & -> & fd & vl & -> & CS & GO).
    assert (W: waits f e le (PTree.set (instead r0) Vnullptr le')).
    { split; [ | exists r0, b; rewrite PTree.gss; auto]. intros y O. rewrite PTree.gso; [apply FR; exact O | ]. intros ->. rewrite RM in O. cbn in O. rewrite Pos.eqb_refl in O. discriminate. }
    match goal with |- context [put (Some r0) (Scall None ?a ?al)] =>
      exists (State (fn f) (Scall None (sub (Some r0) a) (map (sub (Some r0)) al)) k' e (PTree.set (instead r0) Vnullptr le') m) end.
    split; [intros m2; cbn [with_mem]; apply null_first; [exact RM | exact C] | ]. split.
    * cbn [with_mem mem_of]. rewrite <- RM. apply ready_clears; rewrite ?RM; auto.
    * eexists. split; [apply GO | split; [ | left; reflexivity]]. eapply linked_clears; [exact CS | rewrite RM; assumption | exact W | assumption].
  + apply ONE. assert (NC: forall b o, ~ clears s' b o) by (intros b o CS; apply AS in CS; cbn in CS; congruence). assert (K1: kept (State f s0 k e le m) s') by (apply KP; intros b o []).
    eapply at_step; eassumption.
- apply ONE. match goal with X: forall b o, ~ clears _ b o |- _ => rename X into NC end. specialize (KP NC).
  inversion H as [ | ? ? ? ? ? ? ST | ]; subst. unfold step2 in ST. inv ST.
  + match goal with X: function_entry2 _ _ _ _ _ _ _ |- _ => pose proof (entered_seen _ _ _ _ _ _ X); destruct (enter_same _ _ _ _ _ _ X) as (le' & EN & FR) end.
    exists (State (fn f) (fn_body (fn f)) k' e le' m1). split; [apply step2_loose, step_internal_function; exact EN | split; [ | left; reflexivity]].
    cbn [fn_body roomy_function]. constructor; auto.
    * destruct (rm f) as [r0 | ] eqn:RM; [apply (rooms_right _ _ RM) | apply clean_none].
    * eapply conts_keeps; [match goal with X: forall r, conts _ r _ _ |- _ => apply X end | ]. intros b o I. apply KP; auto. cbn [fields]. apply in_or_app. auto.
  + eexists. split; [apply step2_loose; apply step_external_function; eapply external_call_symbols_preserved; [exact (Genv.senv_transf progmatch) | eassumption] | ].
    split; [ | left; reflexivity]. constructor. intros. eapply conts_keeps; [match goal with X: forall r, conts _ r _ _ |- _ => apply X end | ]. intros b o I. apply KP; auto.
- apply ONE. match goal with X: clears _ _ _ |- _ => rename X into CS end.
  destruct fd as [ | ef tys1 res1 cc1]; [destruct CS | ]. destruct ef; try (destruct CS; fail). pose proof CS as (N & r0 & RM & E & O & VL).
  inversion H as [ | ? ? ? ? ? ? ST | ]; subst. unfold step2 in ST. inv ST.
  eexists. split; [apply step2_loose; apply step_external_function; eapply external_call_symbols_preserved; [exact (Genv.senv_transf progmatch) | eassumption] | ].
  split; [ | left; reflexivity]. constructor. intros r.
  assert (FH: field_here f e = (b, start r0) :: nil) by (unfold field_here; rewrite RM, E; reflexivity).
  match goal with X: waits _ _ _ _ |- _ => destruct X as [W1 (r1 & b1 & RM1 & E1 & W2)] end. assert (r1 = r0) by congruence. subst r1. assert (b1 = b) by congruence. subst b1.
  constructor; auto.
  + eapply conts_keeps; [eassumption | ]. intros b2 o2 I. apply KE; cbn [fields fields_in]; try (apply in_or_app; right; exact I); [intros [] | ].
    intros (_ & r2 & RM2 & E2 & O2 & _). assert (r2 = r0) by congruence. subst r2. assert (b2 = b) by congruence. subst b2. destruct AP as [ND _]. cbn [fields fields_in] in ND. rewrite FH in ND. inv ND.
    match goal with X: ~ In _ _ |- _ => apply X end. apply in_map_iff. exists (b, start r0). auto.
  + split; auto. intros r2 RM2. assert (r2 = r0) by congruence. subst r2. exists b. split; auto. intros v L. rewrite W2. f_equal. symmetry. eapply NU; [exact CS | exact L].
- apply ONE. inversion H as [ | | ? ? ? ? ? ST]; subst. unfold step2 in ST. inv ST.
  match goal with X: forall r, conts _ r _ _ |- _ => specialize (X None); inv X end.
  exists (State (fn f) Sskip k'0 e (set_opttemp optid v le') m). split; [apply step2_loose; constructor | split; [ | left; reflexivity]].
  change Sskip with (put (rm f) Sskip) at 2. constructor; auto. apply frame_result; auto.
Qed.

(** *** Each run *)

Lemma hollow_near: forall s s' q' m2, near s s' q' -> hollow (fields s') (mem_of q') m2 -> hollow (fields s') (mem_of s') m2.
Proof.
  intros * [<- | (b & o & v & I & SV)] H; auto. destruct H as [A B D]. constructor.
- rewrite (Mem.nextblock_store _ _ _ _ _ _ SV). exact A.
- intros b1 x1 k0 q. rewrite B. split; intros; [eapply Mem.perm_store_1 | eapply Mem.perm_store_2]; eauto.
- intros b1 x1 P1 N. rewrite D; [ | eapply Mem.perm_store_2; eauto | exact N]. unfold byte_at. rewrite (Mem.store_mem_contents _ _ _ _ _ _ SV), PMap.gsspec.
  destruct (peq b1 b); auto. subst b1. symmetry. apply Mem.setN_outside. rewrite encode_val_length, <- size_chunk_conv.
  destruct (zlt x1 o); [left; auto | right]. destruct (zle (o + size_chunk Mptr) x1); [lia | ]. exfalso. apply N. exists o. split; [exact I | unfold field_size; lia].
Qed.

Lemma with_same: forall m m1 s, with_mem m (with_mem m1 s) = with_mem m s.
Proof. destruct s; reflexivity. Qed.

Lemma linked_again: forall m' s q m, linked m' s q -> linked m s (with_mem m q).
Proof. intros * L. inv L; [constructor; auto | apply linked_call; auto | eapply linked_clears; eauto | constructor; auto]. Qed.

(** [q] does what [s] does. Its memory does not have the fields. *)

Definition goes_along (s q: state) : Prop :=
  exists q0 m2, q = with_mem m2 q0 /\ linked (mem_of s) s q0 /\ hollow (fields s) (mem_of s) m2.

Lemma linked_mem: forall m s q, linked m s q -> mem_of q = m.
Proof. intros * L. inv L; reflexivity. Qed.

Lemma star_along: only_named -> forall s0 t0 s, star loose_step ge s0 t0 s -> initial_state p s0 -> forall q0, goes_along s0 q0 -> apart s0 ->
  exists q, star loose_step tge q0 t0 q /\ goes_along s q /\ apart s.
Proof.
  intros ON s0 t0 s R I q0 G A. 
  assert (Z: forall s1 t1 s2, star loose_step ge s1 t1 s2 -> forall t2, star loose_step ge s0 t2 s1 -> forall q, goes_along s1 q -> apart s1 ->
     exists q', star loose_step tge q t1 q' /\ goes_along s2 q' /\ apart s2).
  { induction 1 as [s1 | s1 t1 s2 t2 s3 t ST R1 IH E]; intros t3 R0 q G1 A1; [exists q; repeat split; auto; try apply star_refl; apply A1 | ].
    destruct (ON _ _ _ _ _ I R0 ST) as (KP & AS & NU & HO). destruct G1 as (q5 & m2 & -> & L & H).
    destruct (one_step _ _ _ _ ST L A1 KP AS NU) as (q1 & S1 & RD & q2 & S2 & L2 & NE).
    destruct (HO _ _ _ RD L2 S2 H) as (m3 & S3 & H3).
    destruct (IH (t3 ** t1)) with (q := with_mem m3 q2) as (q3 & R3 & G3 & A3).
    - eapply star_trans; [exact R0 | apply star_one; exact ST | reflexivity].
    - exists (with_mem (mem_of s2) q2), m3. rewrite with_same. split; [reflexivity | split; [eapply linked_again; eauto | eapply hollow_near; eauto]].
    - eapply apart_step; eauto.
    - exists q3. split; auto. eapply star_trans; [apply S1 | eapply star_left; [exact S3 | exact R3 | exact E] | reflexivity]. }
  eapply Z; eauto. apply star_refl.
Qed.

(** The same statement is next, with the fields replaced. Only the memory and the new variables are different. *)

Inductive like : state -> state -> Prop :=
  | like_state: forall f s k k' e le le' m m', (forall y, own (rm f) y = false -> le'!y = le!y) -> hollow (field_here f e ++ fields_in k) m m' ->
      like (State f s k e le m) (State (fn f) (put (rm f) s) k' e le' m')
  | like_call: forall fd vl k k' m m', hollow (fields_in k) m m' -> like (Callstate fd vl k m) (Callstate (fdef fd) vl k' m')
  | like_return: forall v k k' m m', (k = Kstop -> k' = Kstop) -> hollow (fields_in k) m m' -> like (Returnstate v k m) (Returnstate v k' m').

Lemma along_like: forall s q, goes_along s q -> like s q.
Proof.
  intros * (q0 & m2 & -> & L & H). inv L; cbn [with_mem]; constructor; auto.
- match goal with X: frame _ _ _ _ _ |- _ => apply X end.
- intros ->. match goal with X: forall r, conts _ r _ _ |- _ => specialize (X None); inv X end. reflexivity.
Qed.

Lemma hollow_none: forall m, hollow nil m m.
Proof. intros. constructor; intros; tauto. Qed.

Theorem one_covers: only_named -> forall s0 t s, initial_state p s0 -> star loose_step ge s0 t s ->
  exists q0, initial_state (roomy x p) q0 /\ exists q, star loose_step tge q0 t q /\ like s q.
Proof.
  intros ON * I R. pose proof I as I0. inv I. exists (Callstate (fdef f) nil Kstop m0). split.
- apply initial_state_intro with (b := b).
  + exact (Genv.init_mem_transf progmatch H).
  + change (Genv.find_symbol tge (prog_main p) = Some b). rewrite same_symbols. exact H0.
  + exact (Genv.find_funct_ptr_transf progmatch _ H1).
  + rewrite same_type. exact H2.
- destruct (star_along ON _ _ _ R I0 (Callstate (fdef f) nil Kstop m0)) as (q & S1 & G & _).
  + exists (Callstate (fdef f) nil Kstop m0), m0. split; [reflexivity | split; [apply linked_call; [intros; constructor | ] | apply hollow_none]].
    intros b0 o C. cbn in C. destruct f; try destruct e; exact C.
  + split; [constructor | intros b0 o []].
  + exists q. split; auto. apply along_like; auto.
Qed.

End ROOMS.

(** ** All fields

  This needs nothing if no field is replaced. *)

Fixpoint all_named (l: list (ident * ident)) (p: program) : Prop :=
  match l with nil => True | x :: l => match rooms_of x p with nil => all_named l p | _ => only_named x p /\ all_named l (roomy x p) end end.

Fixpoint likes (l: list (ident * ident)) (p: program) (s q: state) : Prop :=
  match l with
  | nil => q = s
  | x :: l => match rooms_of x p with nil => likes l p s q | _ => exists w, like x p s w /\ likes l (roomy x p) w q end end.

Theorem rooms_covers: forall l p s0 t s, all_named l p -> initial_state p s0 -> star loose_step (globalenv p) s0 t s ->
  exists q0, initial_state (roomy_all l p) q0 /\ exists q, star loose_step (globalenv (roomy_all l p)) q0 t q /\ likes l p s q.
Proof.
  induction l as [ | x l IH]; intros * N I R; cbn [all_named roomy_all likes] in *; [eauto | ].
  destruct (rooms_of x p); [apply (IH _ _ _ _ N I R) | ]. destruct N as [N1 N2].
  destruct (one_covers x p N1 _ _ _ I R) as (w0 & I1 & w & R1 & L). destruct (IH _ _ _ _ N2 I1 R1) as (q0 & I2 & q & R2 & L2). eauto 8.
Qed.

Definition kept_apart (p: program) : Prop := all_named (wanted p) p.

Corollary roomed_covers: forall p s0 t s, kept_apart p -> initial_state p s0 -> star loose_step (globalenv p) s0 t s ->
  exists q0, initial_state (roomed p) q0 /\ exists q, star loose_step (globalenv (roomed p)) q0 t q /\ likes (wanted p) p s q.
Proof. intros * N I R. eapply rooms_covers; eauto. Qed.
