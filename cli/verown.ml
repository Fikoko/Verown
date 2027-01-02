(* The command-line tool. The verdicts come from [report] in theories/Tool.v. *)

open Core

let usage = {|Usage: verown [options] PROGRAM.v SIGNATURES...

Checks that a C program respects ownership. PROGRAM.v is written by CompCert's
clightgen. Each SIGNATURES file says what functions do with ownership.

Options:
  --entry NAME       the function the program starts at (default: main)
  --functions-only   check the claims, for a file without an entry point
  --guess            find claims for the functions without a signature, and check them
  --no-leaks         also reject programs that may leak
  --verbose          also list the guessed claims, and the functions that were not examined
  --help             show this text

Exit status: 0 accepted, 1 rejected, 2 the check could not be done.|}

let stop fmt = Printf.ksprintf (fun s -> prerr_endline ("verown: " ^ s); exit 2) fmt

let read_file name =
  try In_channel.with_open_bin name In_channel.input_all
  with Sys_error e -> stop "%s" e

type options = {
  mutable entry : string option;
  mutable functions_only : bool;
  mutable no_leaks : bool;
  mutable guess : bool;
  mutable verbose : bool;
  mutable dump : bool;
  mutable files : string list;
}

let parse_options () =
  let o = { entry = None; functions_only = false; no_leaks = false; guess = false; verbose = false;
            dump = false; files = [] } in
  let rec go = function
    | [] -> ()
    | "--entry" :: x :: r -> o.entry <- Some x; go r
    | "--functions-only" :: r -> o.functions_only <- true; go r
    | "--no-leaks" :: r -> o.no_leaks <- true; go r
    | "--guess" :: r -> o.guess <- true; go r
    | "--verbose" :: r -> o.verbose <- true; go r
    | "--dump-rocq" :: r -> o.dump <- true; go r     (* for tests/cli/run.sh *)
    | ("--help" | "-h") :: _ -> print_endline usage; exit 0
    | x :: _ when String.length x > 0 && x.[0] = '-' -> stop "unknown option %s, see --help" x
    | x :: r -> o.files <- o.files @ [x]; go r in
  go (List.tl (Array.to_list Sys.argv));
  if o.functions_only && o.entry <> None then stop "--entry and --functions-only exclude each other";
  o

let read_program name =
  try Clight_file.read (read_file name)
  with Clight_file.Error (l, m) -> stop "%s:%d: %s" name l m

let read_signatures files =
  let where = Hashtbl.create 17 in
  let read name =
    let entries =
      try Signature_file.read (read_file name)
      with Signature_file.Error (l, m) -> stop "%s:%d: %s" name l m in
    List.map (fun (e : Signature_file.entry) ->
      let here = Printf.sprintf "%s:%d" name e.line in
      (match Hashtbl.find_opt where e.name with
       | Some there -> stop "%s: %s already has a signature, at %s" here e.name there
       | None -> Hashtbl.add where e.name here);
      (here, e)) entries in
  List.concat_map read files

(* The number of parameters of a function of the program, unless it is variable. *)
let arity (d : (function0 fundef, type0) globdef) = match d with
  | Gfun (Internal f) when f.fn_callconv.cc_vararg = None -> Some (List.length f.fn_params)
  | Gfun (External (_, l, _, c)) when c.cc_vararg = None && not c.cc_unproto -> Some (List.length l)
  | _ -> None

let rec int_of_nat = function O -> 0 | S n -> 1 + int_of_nat n

(* Why the claim of a function that gets a container is not proved. *)
let not_proved show v =
  let because = function Some s -> ", because of: " ^ show s | None -> "" in
  match v with
  | KeepsCopy why ->
      "it could not be proved to keep no copies of pointers and release only what its claim says"
      ^ (match why with
          | Statement s -> because (Some s)
          | Unwritten -> ", because the variable that it writes to may keep an old pointer"
          | Unknown -> "")
  | UsesReleased s ->
      "it could not be proved to use only live memory that is given to it"
      ^ (if s <> None then because s
         else ", because its caller's variable may hold a pointer to released memory at the end")
  | LosesTrack s -> "it could not be proved to leave new memory only where its claim says" ^ because s
  | _ -> "it could not be proved to release, return or store what its claim says"

let () =
  let o = parse_options () in
  let (program, signatures) = match o.files with
    | p :: s -> (p, s)
    | [] -> prerr_endline usage; exit 2 in
  let file = read_program program in
  if o.dump then (Dump.print file; exit 0);
  let signatures = read_signatures signatures in
  let not_defined x = stop "%s does not define %s" program x in
  let name = Show.ident file.names in
  let definition id =
    List.fold_left (fun r (i, d) -> if i = id then Some d else r) None file.defs in
  let entry = match o.entry with
    | None -> file.main
    | Some x -> (match file.lookup x with Some id -> id | None -> not_defined x) in
  (* Only functions of the program reach the checker. A name that the file does not have
     must not: the number that stands for it may be used for something else. *)
  let signatures = List.filter_map (fun (here, (e : Signature_file.entry)) ->
      match file.lookup e.name with
      | Some id when definition id <> None -> Some (here, id, e)
      | _ ->
          if e.kind = Claim then stop "%s: %s does not define %s" here program e.name;
          None) signatures in
  let select kind =
    List.filter (fun (_, _, (e : Signature_file.entry)) -> e.kind = kind) signatures in
  let spec l = List.fold_left (fun t (_, id, (e : Signature_file.entry)) ->
      PTree.set id e.signature t) PTree.empty l in
  let trusted = select Trust and claimed = select Claim in
  List.iter (fun (here, id, (e : Signature_file.entry)) ->
      if e.more <> None then (match definition id with
        | Some (Gfun (External (_, _, _, { cc_vararg = Some _; _ })))
        | Some (Gfun (Internal { fn_callconv = { cc_vararg = Some _; _ }; _ })) -> ()
        | _ -> stop "%s: %s does not have a variable number of arguments in %s" here e.name program);
      match Option.bind (definition id) arity with
      | Some n when n <> List.length e.signature.sig_params ->
          stop "%s: %s takes %d argument(s) in %s. A function that returns a structure has one \
                more than in C, for the result: `out`, before the others" here e.name n program
      | _ -> ()) signatures;
  let sp = spec trusted in
  let containers = Containers.select sp (List.filter_map (fun (_, id, (e : Signature_file.entry)) ->
      if e.one_of = [] then Some (id, e.signature) else None) claimed)
      file.defs in
  (* For the monitor, a function that gets a container is a primitive, but its claim has to be proved. *)
  let sp = List.fold_left (fun t (id, sg) -> PTree.set id sg t) sp containers in
  let cl = spec (List.filter (fun (_, id, _) -> not (List.mem_assoc id containers)) claimed) in
  (* Functions that take something only if they succeed: another function takes it then. See Outcomes.v. *)
  let attempts = List.filter_map (fun (here, id, (e : Signature_file.entry)) ->
      Option.map (fun a -> (here, id, a)) e.attempt) trusted in
  let result_type id = match definition id with
    | Some (Gfun (Internal f)) -> Some f.fn_return
    | Some (Gfun (External (_, _, t, _))) -> Some t
    | _ -> None in
  List.iter (fun (here, id, _) -> match result_type id with
      | Some (Tint0 ((I32 | IBool), _, _)) -> ()
      | _ -> stop "%s: `if result` needs a function that returns `int`, `bool` or an enumeration" here) attempts;
  let rec unused id =
    if PTree.get id file.names = None && definition id = None && id <> stale && id <> kept then id else unused (XI id) in
  let rec nat k = if k = 0 then O else S (nat (k - 1)) in
  let takers = List.map (fun (_, id, a) -> (unused (XI id), (id, a))) attempts in
  let rules = List.map (fun (t, (id, (a : Signature_file.attempt))) -> (id, rule_for t (List.map nat a.given) a.nonzero)) takers in
  let is_taker id = List.mem_assoc id takers in
  Show.takers := List.map (fun (t, (id, _)) -> (t, name id)) takers;
  let sp = List.fold_left (fun t (id, (_, (a : Signature_file.attempt))) -> PTree.set id a.taking t) sp takers in
  let defs = with_taken rules file.defs in
  (* Functions that release their argument or give it back, such as `realloc`: both outcomes are written into the functions of the
     program, with a second name for the first. Trusted functions, and what they call, stay as they are. See Resized.v. *)
  let followed = Reading.reached file.defs
      (List.map (fun (_, id, _) -> id) trusted) in
  let own = List.filter_map (fun (id, d) -> match d with
      | Gfun (Internal _) when not (List.mem id followed) -> Some id | _ -> None) file.defs in
  let resizing = List.filter_map (fun (_, id, (e : Signature_file.entry)) ->
      match definition id, e.signature.sig_result with
      | Some (Gfun (External (EF_external (n, _), _, Tpointer _, _))), RMoveOf k
        when not (fits_result e.signature) && not (is_taker id)
          && List.nth_opt e.signature.sig_params (int_of_nat k) = Some PDrop
          && List.exists (fun i -> Reading.assigns file.defs i id) own -> Some (id, unused (XI id), n)
      | _ -> None) trusted in
  let seconds = List.map (fun (id, id', _) -> (id, id')) resizing in
  let resizers = List.sort_uniq compare (List.map (fun (_, _, n) -> n) resizing) in
  let sp = List.fold_left (fun t (id, id') -> match PTree.get id t with
      | Some sg -> PTree.set id' { sg with sig_result = ROwned } t | None -> t) sp seconds in
  (* Functions that return one of several arguments: a second function does the same without a result. See Twins.v. *)
  let claims_one = List.filter (fun (_, _, (e : Signature_file.entry)) -> e.one_of <> []) claimed in
  let pairs = List.filter_map (fun (id, d) -> match d with
      | Gfun (Internal { fn_return = Tpointer _; fn_params; _ })
        when List.length (List.filter (fun (_, ty) -> Guess.pointer ty) fn_params) > 1
          && (if List.exists (fun (_, i, _) -> i = id) signatures then List.exists (fun (_, i, _) -> i = id) claims_one else o.guess) ->
          Some (id, unused (XO id))
      | _ -> None) file.defs in
  (match not_once (ended_defs file.defs) with
   | [] -> ()
   | l -> stop "%s: `setjmp` is not supported as it is used here: %s" program (String.concat ", " (List.map name l)));
  (* Functions without a body that change nothing. See Fields.v. *)
  let (readers, writing) = Reading.select file.defs
      (List.filter_map (fun (_, id, (e : Signature_file.entry)) -> if e.readonly then Some id else None) trusted) in
  (* Functions without a signature that are small are read as a part of their callers. See Inlined.v.
     With [--guess], this is only done if a structure has a field that says what has to be released, a function clears one with [memset], or no claim can describe what a function does with one. Trusted functions, and what they call, stay as they are. *)
  let entry_or_signed id = (id = entry && not o.functions_only) || List.exists (fun (_, i, _) -> i = id) signatures in
  let parts_for ids pairs =
    let ids = List.filter (fun id -> not (entry_or_signed id || id = file.main || List.mem id followed)) ids in
    if ids = [] then ([], []) else
      match before_parts rules seconds pairs file.types file.defs file.public entry with
      | Some p -> Reading.rounds (fun id -> PTree.get id file.names <> None || id = stale || id = kept) ids p
      | None -> ([], []) in
  let names_before = file.names in
  let nothing = mk_fsig [] RNone in
  let prepare (parts, new_temps) =
  let file = { file with names = List.fold_left (fun t (x, x') -> match PTree.get x t with Some s -> PTree.set x' s t | None -> t) names_before (List.rev new_temps) } in
  let twins = if pairs = [] then [] else twins_of rules parts (List.map snd readers) resizers seconds own pairs file.types file.defs file.public entry in
  let twins = List.filter (fun (id, w) -> List.for_all (fun (_, i, (e : Signature_file.entry)) ->
      i <> id || List.for_all (fun k -> List.mem (Signature_file.int_of k) e.one_of) (picks w)) claims_one) twins in
  let pairs = List.filter (fun (id, _) -> List.mem_assoc id twins) pairs in
  let made readers = program_of rules parts readers resizers seconds own pairs file.types file.defs file.public entry in
  (* If they make no difference, nothing is assumed about them. *)
  let reader_names = List.map snd readers in
  let reader_names = if made reader_names = made [] then [] else reader_names in
  Show.rooms := List.map (fun (f, (r : room)) -> (f, (r.instead, Show.ident file.names r.room_var ^ "." ^ Show.ident file.names r.room_field)))
      (roomy_fields rules parts seconds pairs file.types file.defs file.public entry);
  Show.fields := List.map snd !Show.rooms;
  Show.zero := List.map (fun (f, a) -> (f, Show.expr file.names a)) (zero_fields rules parts seconds pairs file.types file.defs file.public entry);
  Show.saved := List.map (fun (id, a) -> (id, Show.expr file.names a)) (new_names rules parts reader_names resizers seconds own pairs file.types file.defs file.public entry);
  let p = match made reader_names with
    | Some p -> p
    | None -> stop "%s: the structure definitions are not well formed" program in
  (* From here on, the second functions have the names of the first. Those that are not called any more need no signature. *)
  let source = file in
  let file = { source with defs = with_twins pairs (with_second seconds source.defs);
                           names = List.fold_left (fun t (id, id') -> PTree.set id' (name id) t) source.names (seconds @ pairs) } in
  let name = Show.ident file.names and definition id = List.assoc_opt id file.defs in
  Show.one_of := List.map (fun (_, w) -> (w.other, List.sort compare (List.map Signature_file.int_of (picks w)))) twins;
  let replaced id = List.mem_assoc id pairs && not (Reading.mentions p.prog_defs0 id) in
  let (shown, not_shown) = List.partition (fun (_, id, _) -> replaced id) claims_one in
  let claimed = List.filter (fun (_, id, _) -> not (List.exists (fun (_, i, _) -> i = id) claims_one)) claimed
                @ List.map (fun (here, id, e) -> (here, List.assoc id pairs, e)) shown in
  let cl = List.fold_left (fun t (_, id, _) -> PTree.remove id t) cl claims_one in
  let cl = List.fold_left (fun t (_, id, (e : Signature_file.entry)) -> PTree.set (List.assoc id pairs) e.signature t) cl shown in
  if o.functions_only then begin
    if claimed = [] && not_shown = [] && not o.guess then stop "--functions-only needs at least one claim"
  end else begin
    match definition entry with
    | Some (Gfun (Internal _)) -> ()
    | _ when o.entry = None ->
        stop "%s does not define main. Use --entry for another entry point, or \
              --functions-only" program
    | _ -> not_defined (name entry)
  end;
  let untried = if attempts = [] then [] else not_tried rules parts reader_names resizers seconds own pairs file.types source.defs file.public entry in
  let sp = echoing sp cl p in
  let either f = match PTree.get f sp with Some sg -> not (fits_result sg) | None -> false in
  (* How to print a statement of the function [id]. *)
  let signatures = ref sp in   (* with the guessed claims, once they are known *)
  let about id =
    Show.fields := List.filter_map (fun (f, x) -> if f = id then Some x else None) !Show.rooms;
    Show.pieces := match PTree.get id !signatures, definition id with
      | Some sg, Some (Gfun (Internal f)) ->
          List.map (fun (v, (b, x)) -> (v, name b ^ "->" ^ name x)) (pieces_of p.prog_comp_env f sg)
      | _ -> [] in
  let show_stmt id s = about id; match PTree.get id !signatures, definition id with
    | Some { sig_out = Some n; _ }, Some (Gfun (Internal f)) ->
        (match List.nth_opt f.fn_params (Signature_file.int_of n) with
         | Some (b, _) when not (List.mem_assoc b f.fn_vars) -> Show.placed_stmt file.names b s
         | _ -> Show.stmt file.names s)
    | _ -> Show.stmt file.names s in
  let print_verdict what id v =
    about id;
    let reject m = Printf.printf "rejected  %s\n          %s\n" what m in
    match v with
    | _ when List.mem id untried -> reject "it calls a function with `if result` in a way that is not supported"
    | Good -> Printf.printf "ok        %s\n" what
    | NotDefined -> reject "this file does not define it, so the claim cannot be checked"
    | ReturnsStructure -> reject "claims about functions that return a structure are not supported"
    | WrongCount -> reject "the claim has another number of parameters"
    | IllFormed -> reject "the claimed result does not fit the claimed parameters"
    | SameName -> reject "two functions or variables of the program have the same name"
    | WrongType -> reject "the entry point must be `int f(void)`: CompCert gives no meaning to others"
    | Rejected err ->
        reject (Show.reason file.names either err);
        Printf.printf "          at: %s\n"
          (match err.at_stmt with
           | Some s -> show_stmt id s
           | None -> (match err.why with
               | WrongResult -> "the end of the function"
               | _ -> "a loop")) in
  let defined = List.filter_map (fun (i, d) -> match d with
      | Gfun (Internal _) when not (replaced i) -> Some i | _ -> None) file.defs in
  (* Guessed claims are checked below like the others: nothing is taken for granted. *)
  (* A function that fails may still be proved by its run. For the monitor it is a primitive then, like those that get a container.
     This may help its callers, so they are tried again. The first that fails calls no other that does. *)
  let by_run sp cl id = match judge_containers (PTree.set id nothing sp) cl p [id] with
    | [(_, (ProvedByRun | ProvedByMemory))] -> true | _ -> false in
  let rec guess sp ran =
    let ((sp1, cl1, given, guessed, unguessed), unproved) =
      if o.functions_only then Guess.guess sp cl p p.prog_defs0 ~only_called:false defined
      else Guess.guess sp cl p p.prog_defs0 ~only_called:true [entry] in
    match List.find_opt (fun (id, _) -> by_run sp1 cl1 id) unguessed with
    | Some (id, _) -> guess (PTree.set id nothing sp) (id :: ran)
    | None ->
        let more = List.filter_map (fun id -> match definition id with
            | Some (Gfun (Internal f)) -> Some (id, f, nothing) | _ -> None) ran in
        (sp1, cl1, given @ ran, guessed @ more, unguessed, unproved) in
  let (sp, cl, given, guessed, unguessed, unproved) = if o.guess then guess sp [] else (sp, cl, [], [], [], []) in
  let written = List.sort_uniq compare (List.concat_map (List.map fst) parts) in
  (pairs, reader_names, p, file, name, definition, not_shown, claimed, untried, either, about, show_stmt, print_verdict, signatures, defined, by_run, written, (sp, cl, given, guessed, unguessed, unproved)) in
  let bodies = List.filter_map (fun (id, d) -> match d with Gfun (Internal _) -> Some id | _ -> None) file.defs in
  let first = if o.guess then prepare ([], []) else prepare (parts_for bodies pairs) in
  let shown_first = (!Show.saved, !Show.one_of, !Show.rooms, !Show.zero) in
  let (pairs, reader_names, p, file, name, definition, not_shown, claimed, untried, either, about, show_stmt, print_verdict, signatures, defined, by_run, written, (sp, cl, given, guessed, unguessed, _)) =
    if not o.guess then first else
      let (pairs, _, p, _, _, _, _, _, _, _, _, _, _, _, _, _, _, (sp, cl, _, _, _, unproved)) = first in
      (* Where a number in a structure says what has to be released, the functions that set it are needed, too. *)
      let drops g = match PTree.get g sp with Some sg -> List.mem PDrop sg.sig_params | None -> false in
      (* The same if a function gets a structure that owns memory, and may change it in a way that no claim can describe. *)
      (* And if one that may leak asks another function for the number, as in `if (owns(h)) free(h->data);`. *)
      let leaking = List.filter_map (fun (id, l) -> if is_fine l then None else Some id) (leaks_of_claims None sp cl p) in
      let asked id = Reading.tells_flag file.defs id && List.exists (fun f -> Reading.mentions (List.filter (fun (i, _) -> i = f) file.defs) id) leaking in
      (* A function with a signature is not read as a part of its callers. *)
      let by_flag id = not (entry_or_signed id) && Reading.releases_by_flag file.defs drops id in
      let alone id = not (entry_or_signed id) && Reading.releases_by_flag ~params:true file.defs drops id in
      let helpers = List.filter alone bodies in
      let flagged = Reading.structures file.defs (Reading.small_functions file.defs (List.filter (fun id ->
          List.mem id unproved || by_flag id || asked id) bodies))
        (* So do they if a function does the same with a structure in a variable. *)
        @ Reading.local_structures file.defs (List.filter (fun id -> by_flag id ||
            List.exists (fun (i, d) -> i = id && List.exists (Reading.mentions [(i, d)]) helpers) file.defs) bodies) in
      (* And the small functions that get a structure that is cleared. *)
      let clearing = List.filter (fun id -> List.mem id bodies && not (entry_or_signed id)) (Reading.small_functions file.defs (Reading.helpers_of_cleared file.defs)) in
      let related = List.filter (fun id -> alone id || List.mem id clearing || List.exists (fun s -> List.mem s flagged) (Reading.structures file.defs [id])) bodies in
      match parts_for related pairs with
      | ([], _) -> first
      | parts ->
          let second = prepare parts in
          let (_, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, written, _) = second in
          let others l = List.filter (fun (id, _) -> not (List.mem id written)) l in
          (* How many of the others have no claim, or may leak. The entry point counts, too. *)
          let problems (_, _, p, _, _, _, _, _, _, _, _, _, _, _, _, _, _, (sp, cl, _, _, unguessed, _)) =
            let leaks = List.length (List.filter (fun (_, l) -> not (is_fine l)) (others (leaks_of_claims (Some (insight_of sp p)) sp cl p))) in
            List.length (others unguessed) + leaks
            + (if o.functions_only || (report sp cl p).on_entry = Good then 0 else 1) in
          (* What a helper leaks may depend on what its callers give it, as in `if (q != p) free(q);`. If all calls of it are
             replaced by what it does, then the callers show if something leaks, and a guessed claim for it says nothing. *)
          let leave_to_callers (pairs, reader_names, p, (file : Clight_file.file), name, definition, not_shown, claimed, untried, either, about, show_stmt, print_verdict, signatures, defined, by_run, written, (sp, cl, given, guessed, unguessed, unproved)) =
            let leaky = List.filter_map (fun (id, l) ->
                if not (is_fine l) && List.mem id written && List.exists (fun (i, _, _) -> i = id) guessed && not (Reading.mentions p.prog_defs0 id)
                   && List.exists (fun (j, d) -> j <> id && Reading.mentions [(j, d)] id) file.defs then Some id else None)
                (leaks_of_claims (Some (insight_of sp p)) sp cl p) in
            let cl = List.fold_left (fun t id -> PTree.remove id t) cl leaky in
            let guessed = List.filter (fun (i, _, _) -> not (List.mem i leaky)) guessed in
            (pairs, reader_names, p, file, name, definition, not_shown, claimed, untried, either, about, show_stmt, print_verdict, signatures, defined, by_run, written, (sp, cl, given, guessed, unguessed, unproved)) in
          let second = leave_to_callers second in
          (* If neither is better there, all the functions count. *)
          let all_problems (_, _, p, _, _, _, _, _, _, _, _, _, _, _, _, _, _, (sp, cl, _, _, unguessed, _)) =
            List.length unguessed + List.length (List.filter (fun (_, l) -> not (is_fine l)) (leaks_of_claims (Some (insight_of sp p)) sp cl p)) in
          let (n, n') = (problems first, problems second) in
          (* A pointer that is certainly wrong is a mistake, even if the other way to read the program does not find it. *)
          let wrong (_, _, p, _, _, _, _, _, _, _, _, _, _, _, _, _, _, (sp, cl, _, _, unguessed, _)) =
            let is_wrong = function { why = StrayPointer | MovedPointer | NeverSet _ | ReadsUnset _; _ } -> true | _ -> false in
            List.filter_map (function (id, Guess.Because e) when is_wrong e -> Some id | _ -> None) unguessed
            @ (match (if o.functions_only then Good else (report sp cl p).on_entry) with Rejected e when is_wrong e -> [entry] | _ -> []) in
          let (found, found') = (wrong first, wrong second) in
          let only l l' = List.exists (fun id -> not (List.mem id l')) l in
          if only found' found then second else
          if n' < n || n' = n && all_problems second < all_problems first then second else begin
            let (saved, one_of, rooms, zero) = shown_first in
            Show.saved := saved; Show.one_of := one_of; Show.rooms := rooms; Show.zero := zero;
            first
          end in
  (* The same for claims that are written down. *)
  let (sp, cl, ran) = List.fold_left (fun ((sp, cl, ran) as r) (id, sg) ->
      let without = PTree.remove id cl in
      if sg = nothing && not (is_good (judge_claim sp cl p (id, sg))) && by_run sp without id
      then (PTree.set id nothing sp, without, id :: ran) else r)
    (sp, cl, []) (List.filter_map (fun (_, id, (e : Signature_file.entry)) ->
        if List.mem_assoc id containers then None else Some (id, e.signature)) claimed) in
  let containers = List.map fst containers @ given @ ran in
  let not_given = List.filter (fun id -> not (List.mem id containers || is_taker id)) in
  let is_guessed id = List.exists (fun (i, _, _) -> i = id) guessed in
  let has_signature id = PTree.get id sp <> None || PTree.get id cl <> None in
  (* Only those that a function calls that is examined itself, or is a part of one that is. *)
  let inside =
    let gone = List.filter (fun i -> List.mem i written && not (has_signature i) && not (Reading.mentions p.prog_defs0 i)) defined in
    let rec go found =
      let next = List.filter (fun i -> not (List.mem i found) && List.exists (fun (j, d) ->
          j <> i && (List.mem j found || has_signature j || (j = entry && not o.functions_only)) && Reading.mentions [(j, d)] i) file.defs) gone in
      if next = [] then found else go (next @ found) in
    go [] in
  if o.guess then begin
    let failed id = List.mem_assoc id unguessed in
    (* Functions that fail only because of one that they call are not worth a message. *)
    let (indirect, direct) = List.partition (function
        | (_, Guess.Because { why = NoSignature; at_stmt = Some (Scall (_, Evar (f, _), _)); _ }) -> failed f
        | (_, Guess.Because { why = MayCall f; _ }) -> failed f
        | _ -> false) (List.filter (fun (id, _) -> not (List.mem id inside)) unguessed) in
    direct |> List.map (fun (id, e) -> (name id, e, id)) |> List.sort compare
    |> List.iter (fun (x, e, id) ->
        about id;
        Printf.printf "no claim  %s\n" x;
        match e with
        | Guess.Slow -> Printf.printf "          it has too many paths, or too many claims are possible\n"
        | Guess.Unproved (OwnFault err) | Guess.Because err ->
            Printf.printf "          %s\n" (Show.reason file.names either err);
            Option.iter (fun s -> Printf.printf "          at: %s\n" (Show.stmt file.names s)) err.at_stmt
        | Guess.Unproved v -> Printf.printf "          %s\n" (not_proved (Show.stmt file.names) v));
    if indirect <> [] then
      Printf.printf "no claim  %d functions that call these\n" (List.length indirect);
    Printf.printf "guessed   %d claim%s%s\n" (List.length guessed)
      (if List.length guessed = 1 then "" else "s")
      (if o.verbose || guessed = [] then "" else " (--verbose lists them)");
    if o.verbose then
      guessed |> List.map (fun (id, f, sg) -> Show.claim file.names id f sg) |> List.sort compare
      |> List.iter (fun x -> Printf.printf "          %s\n" x)
  end;
  (* One call for everything the verdict depends on. *)
  let (claims, main, all) =
    if o.functions_only then
      let l = judge_claims sp cl p in (l, None, all_good l)
    else
      let r = report sp cl p in (r.on_claims, Some r.on_entry, accepted r) in
  signatures := sp;
  let on_containers = judge_containers sp cl p containers in
  (* Structures with several pointers: which of them these functions release, or replace. *)
  let ce = p.prog_comp_env in
  let several = lazy (
    let promised = delivery sp p in
    List.filter_map (fun (id, v) -> match v, PTree.get id sp, definition id with
      | (Proved | ProvedInPlace), Some ({ sig_out = Some n; _ } as sg), Some (Gfun (Internal f)) ->
          (match List.nth_opt f.fn_params (Containers.int_of_nat n) with
           | Some (_, Tpointer (t, _)) when List.length (Slots.slots_of ce t) > 1 ->
               let slots = Slots.slots_of ce t in
               let l = List.concat_map snd (List.filter (fun (i, _) -> i = id) promised) in
               let released = List.filter_map (function
                   | ((Releases, m), Some { how = Boxed d; _ }) when m = n -> Some (Slots.int_of_z d) | _ -> None) l in
               if List.exists (function ((Releases, m), _) -> m = n | _ -> false) l
               then Some (id, t, List.filter (fun x -> List.mem x released) slots, List.filter (fun x -> not (List.mem x released)) slots)
               else if renews sg || List.mem id (need_different sp p) then Some (id, t, slots, []) else None
           | _ -> None)
      | _ -> None) on_containers) in
  let is_new g = List.exists (fun t -> match PTree.get g t with Some { sig_result = ROwned; sig_out = None; _ } -> true | _ -> false) [sp; cl] in
  let gives_back g = match PTree.get g sp with
    | Some { sig_result = RMoveOf n; sig_out = None; _ } -> Some (Containers.int_of_nat n) | _ -> None in
  let wrong_slots = if on_containers = [] then [] else
    let found = Hashtbl.create 7 in
    let stores t = match Hashtbl.find_opt found t with
      | Some l -> l | None -> let l = Slots.stores is_new gives_back ce file.defs t in Hashtbl.add found t l; l in
    List.filter_map (fun (id, t, released, others) ->
        let field x = "`" ^ Slots.field_name ce file.names t x ^ "`" in
        let at (s : Slots.store) = show_stmt (fst s.where) (snd s.where) ^ " (in " ^ name (fst s.where) ^ ")" in
        match Slots.same released (stores t) with
        | Some (a, b) -> Some (id, Printf.sprintf "it may release %s and %s, and the program could store the same pointer in both, because of: %s"
                                    (field a.slot) (field b.slot) (String.concat " and " (List.sort_uniq compare [at a; at b])))
        | None -> List.find_map (fun x -> Option.map (fun s ->
            (id, Printf.sprintf "it could not be proved to release %s, and the program stores new memory there: %s" (field x) (at s)))
            (Slots.lost released x (stores t))) others) (Lazy.force several) in
  let on_all_containers = on_containers in
  let on_containers = List.filter (fun (id, _) -> not (List.mem_assoc id wrong_slots)) on_containers in
  let all = all && wrong_slots = [] && all_proved on_containers && not_shown = []
            && not (List.exists (fun id -> List.exists (fun (_, i, _) -> i = id) attempts || List.mem_assoc id claims
                                           || List.mem id containers || (main <> None && id = entry)) untried) in
  (* Leaks are only looked for in functions that are accepted. *)
  let found = find_leaks sp cl p in
  (* What follows memory instead of signatures shows that some reports are wrong. *)
  let proof = lazy (from_memory sp cl p) in
  let leaking = ref 0 and dropped = ref [] and by_text = ref [] and by_numbers = ref [] in
  let print_leak ?container what id v finding = match v, finding with
    | Good, Leaky _ when main <> None && (Lazy.force proof).everything -> dropped := what :: !dropped
    | Good, Leaky _ when main <> None && List.mem id (Lazy.force proof).cleared ->
        dropped := what :: !dropped;
        if List.mem id (Lazy.force proof).by_texts then by_text := name id :: !by_text;
        if List.mem id (Lazy.force proof).by_numbers then by_numbers := name id :: !by_numbers
    | Good, Leaky l ->
        incr leaking;
        Printf.printf "leak      %s\n          %s\n          at: %s\n" what (Show.leak ?container file.names l)
          (match l.lost_at with
           | Some s -> show_stmt id s
           | None -> if l.kind = StillOwned then "the end of the function" else "a loop")
    | _ -> () in
  (* A guessed claim was found because it passes, so only a leak is news. *)
  claims |> List.map (fun (i, v) -> (name i, i, v, List.assoc i found.in_claims, is_guessed i))
  |> List.sort (fun (x, _, _, _, _) (y, _, _, _, _) -> compare x y)
  |> List.iter (fun (x, i, v, l, guessed) ->
      if not (guessed && v = Good) || List.mem i untried then print_verdict x i v;
      if not (List.mem i untried) then print_leak x i v l);
  not_shown |> List.iter (fun (_, id, _) ->
      Printf.printf "rejected  %s\n          %s\n" (name id)
        (if List.mem_assoc id pairs then "its result is only followed where it is called by its name, with arguments that are easy to follow"
         else "it could not be shown that it changes nothing, and returns one of these arguments, or NULL. Functions without a body that it calls need `readonly`"));
  on_all_containers |> List.map (fun (i, v) -> (name i, v, i)) |> List.sort (fun (x, _, _) (y, _, _) -> compare x y)
  |> List.iter (fun (x, v, i) ->
      let show s = Show.stmt file.names s in
      let reject m = Printf.printf "rejected  %s\n          %s\n" x m in
      match v with
      | _ when List.mem i untried -> print_verdict x i Good
      | _ when List.mem_assoc i wrong_slots -> reject (List.assoc i wrong_slots)
      | Proved ->
          if not (is_guessed i) then Printf.printf "ok        %s\n" x;
          print_leak x i Good (leaks_of_container sp cl p i)
      | ProvedInPlace ->
          if not (is_guessed i) then Printf.printf "ok        %s\n" x;
          print_leak ~container:true x i Good (leaks_of_place sp cl p i)
      | ProvedByRun | ProvedByMemory -> if not (is_guessed i) then Printf.printf "ok        %s\n" x
      | NoBody -> print_verdict x i NotDefined
      | OtherCount -> print_verdict x i WrongCount
      | OwnFault e -> print_verdict x i (Rejected e)
      | v -> reject (not_proved show v));
  main |> Option.iter (fun v ->
      let x = name entry ^ " (entry point)" in print_verdict x entry v;
      if not (List.mem entry untried) then print_leak x entry v found.in_entry);
  untried |> List.filter (fun id -> List.exists (fun (_, i, _) -> i = id) attempts) |> List.sort_uniq compare
  |> List.iter (fun id -> Printf.printf "rejected  %s\n          its address is taken, so calls through pointers may reach it, but what it does with `if result` is only \
                                         seen where it is called by its name\n" (name id));
  let skipped = List.filter (fun i -> not (List.mem i inside) &&
      not (has_signature i) && (o.functions_only || i <> entry)) defined in
  (* clightgen declares all of CompCert's builtins in every program. *)
  let list l =
    let is_builtin x = List.exists (fun prefix -> String.starts_with ~prefix x) ["__builtin_"; "__compcert_"] in
    let (builtins, l) = if o.verbose then ([], l) else List.partition is_builtin l in
    let n = List.length builtins in
    let (builtins, l) = if n > 3 then (["and " ^ string_of_int n ^ " compiler builtins (--verbose lists them)"], l)
      else ([], builtins @ l) in
    match List.sort_uniq compare l @ builtins with
    | [_] when n > 3 -> string_of_int n ^ " compiler builtins (--verbose lists them)"
    | l -> String.concat ", " l in
  (* Whether the trusted functions do what their signatures say. *)
  let print_bodies () =
    let what = "keep no copies of pointers and release only what their signatures say" in
    let updating = not_given (updating sp p) in
    let assumed = not_given (List.sort_uniq compare (List.map fst (all_assumptions sp cl p))) in
    let is_trusted id = PTree.get id sp <> None in
    let proved = List.filter_map (fun (_, id, _) ->
        if List.mem id assumed then None else Some (name id)) trusted in
    let has_body id = match definition id with Some (Gfun (Internal _)) -> true | _ -> false in
    let (unproved, unknown) = List.partition (fun id -> is_trusted id && has_body id) assumed in
    if proved <> [] then
      Printf.printf "Proved to %s%s: %s.\n" what
        (if assumed = [] then "" else ", if the next ones do") (list proved);
    if unknown <> [] then
      Printf.printf "Assumed to %s: %s.\n" what (list (List.map name unknown));
    if unproved <> [] then begin
      Printf.printf "Could not be proved to %s, so this is assumed too:\n" what;
      unproved |> List.map (fun id -> (name id, explain sp cl p id)) |> List.sort compare
      |> List.iter (fun (x, why) ->
          Printf.printf "          %s%s\n" x
            (match why with
             | Statement s -> ", because of: " ^ Show.stmt file.names s
             | Unwritten -> ", because the variable that it writes to may keep an old pointer"
             | Unknown -> ""))
    end;
    (* In the semantics, a function does not get the arguments that `...` stands for. *)
    let variable m = List.filter_map (fun (_, id, (e : Signature_file.entry)) ->
        if e.more = Some m && has_body id then Some (name id) else None) trusted in
    let what = "Assumed, and not checked in their bodies: with the arguments that `...` stands for," in
    if variable PBorrow <> [] then
      Printf.printf "%s these functions only use what they point to: %s.\n" what (list (variable PBorrow));
    if variable POverlap <> [] then
      Printf.printf "%s these functions only use what they point to, and before they release it: %s.\n" what
        (list (variable POverlap));
    (* Whether they use memory correctly inside. *)
    let what = "access a resource only if it is given to them to use, and not after releasing it" in
    let only_spaced = not_given (only_spaced sp cl p) in
    let spaced = spaced_spec sp cl p in
    let careless = not_given (careless_in spaced cl p) in
    let careful = List.filter_map (fun (_, id, _) ->
        if has_body id && not (List.mem id careless) then Some (name id) else None) trusted in
    if careful <> [] then
      Printf.printf "Proved to %s%s: %s.\n" what
        (if careless = [] then "" else ", if the next ones do") (list careful);
    if careless <> [] then begin
      Printf.printf "Could not be proved to %s, so this is assumed too:\n" what;
      let why id = match explain_inside spaced cl p id with
        | Some s -> ", because of: " ^ Show.stmt file.names s
        | None when List.mem id assumed -> ", not checked because of the failure above"
        | None when List.mem id (either_in spaced cl p) -> ", because it may release its argument or give it back"
        | None -> ", because the variable that it updates may hold a pointer to released memory at the end" in
      careless |> List.map (fun id -> (name id, why id)) |> List.sort compare
      |> List.iter (fun (x, why) ->
          Printf.printf "          %s%s\n" x why)
    end;
    if only_spaced <> [] then begin
      print_string "Not proved, and so assumed: that this also holds for calls of these functions where an `overlap` \
                    argument points into what they release:\n";
      only_spaced |> List.map (fun id -> (name id, explain_overlap sp cl p id)) |> List.sort compare
      |> List.iter (fun (x, why) -> Printf.printf "          %s%s\n" x
          (match why with Some s -> ", because of: " ^ Show.stmt file.names s | None -> ""))
    end;
    let different = not_given (need_different sp p) in
    if different <> [] then
      Printf.printf "Not proved, and so assumed: that no two pointers in the structure are the same when these functions are \
                     called, because they may release them: %s.\n" (list (List.sort compare (List.map name different)));
    if careful <> [] then begin
      let unsettled = not_given (unsettled_in spaced cl p) in
      if unsettled <> [] then
        Printf.printf "Assumed to leave only valid pointers behind: %s.\n" (list (List.map name unsettled));
      let either = either_in spaced cl p in
      if either <> [] then
        Printf.printf "Assumed to release nothing if they return NULL: %s.\n" (list (List.map name either))
    end;
    if updating <> [] then begin
      let what = "release what they replace in the variable that they update" in
      let renewed = renewed_in sp cl p in
      let (proved, assumed) = List.partition (fun id -> List.mem id renewed) updating in
      if proved <> [] then begin
        let movers = List.sort_uniq compare (List.map (fun (id, _) -> name id) (movers_in sp cl p)) in
        Printf.printf "Proved to %s%s: %s.\n" what
          (if movers = [] then "" else ", if the next ones do as assumed") (list (List.map name proved));
        if movers <> [] then
          Printf.printf "Assumed to return NULL or their argument, or to release it: %s.\n" (list movers)
      end;
      if assumed <> [] then
        Printf.printf "Assumed to %s: %s.\n" what (list (List.map name assumed))
    end;
    (* Whether the proofs above also follow what they leave in structures. *)
    let filling = not_given (packing sp p) in
    if filling <> [] then begin
      let what = "leave new memory only where their signatures say" in
      let assumed_to = not_given (fill_assumptions sp cl p) in
      let (followed, lost) = List.partition (followed_in sp cl p) filling in
      let proved = List.filter (fun id -> not (List.mem id assumed_to)) followed in
      if proved <> [] then
        Printf.printf "Proved to %s%s: %s.\n" what
          (if assumed_to = [] then "" else ", if the next ones do") (list (List.map name proved));
      if assumed_to <> [] then
        Printf.printf "Assumed to %s: %s.\n" what (list (List.map name assumed_to));
      if lost <> [] then begin
        Printf.printf "Could not be proved to %s, so the proofs do not follow this memory:\n" what;
        lost |> List.map (fun id -> (name id,
            if List.mem id assumed then ", not checked because of the failure above" else
            match explain_filling sp cl p id with
            | Some s -> ", because of: " ^ Show.stmt file.names s
            | None -> "")) |> List.sort compare
        |> List.iter (fun (x, why) -> Printf.printf "          %s%s\n" x why);
        print_endline "          That it is never accessed after its release relies on the signatures."
      end
    end in
  (* Whether they do what they promise. Some only do if a function that they are given
     releases its argument: [good] and [bad] are those that they are given in this file. *)
  let promised = delivery sp p |> List.filter (fun (id, _) -> not (List.mem id containers)) |> List.map (fun (id, l) ->
      let needs = List.sort_uniq compare (List.concat_map (function
          | (_, Some pr) -> pr.needs | (_, None) -> []) l) in
      let (good, bad) = List.partition snd (passed_in p id needs) in
      let names l = list (List.sort_uniq compare (List.map (function
          | (Some f, _) -> name f | (None, _) -> "one that the call does not name") l)) in
      (id, l, needs <> [], names good, names bad))
    |> List.sort (fun (i, _, _, _, _) (j, _, _, _, _) -> compare (name i) (name j)) in
  let is_kept (_, l, _, _, bad) = bad = "" && List.for_all (fun (_, pr) -> pr <> None) l in
  let print_promises () =
    let what = "release, return or store the resource as their signatures say" in
    let (kept, broken) = List.partition is_kept promised in
    (* What is assumed of the second names is said below. *)
    let broken = List.filter (fun (id, _, _, _, _) -> not (List.exists (fun (_, i) -> i = id) seconds)) broken in
    if kept <> [] then
      Printf.printf "Proved to %s: %s.\n" what (list (List.map (fun (id, _, _, _, _) -> name id) kept));
    kept |> List.iter (fun (id, _, conditional, good, _) ->
        if conditional then
          Printf.printf "          %s, if the function that it is given releases its argument%s\n"
            (name id) (if good = "" then "" else ". Proved for " ^ good));
    if broken <> [] then begin
      Printf.printf "Could not be proved to %s, so this is assumed:\n" what;
      broken |> List.iter (fun (id, l, _, _, bad) ->
          let duty = function
            | ((_, _), Some pr) when pr.needs = [] || bad = "" -> []
            | ((a, j), pr) ->
                let j = int_of_nat j in
                let which = Printf.sprintf "argument %d" (match List.assoc_opt id takers with
                    | Some (_, a) -> List.nth a.given j + 1 | None -> j + 1) in
                [(match a with
                  | Releases when is_taker id -> "release " ^ which ^ " if it succeeds"
                  | Releases -> "release " ^ which
                  | Returns -> "return " ^ which
                  | Stores _ -> "store " ^ which ^ " in its result"
                  | Keeps -> "keep " ^ which
                  | Leaves -> "change no memory")
                 ^ (if pr = None then "" else ", because it is given " ^ bad)] in
          Printf.printf "          %s, to %s\n" (name (match List.assoc_opt id takers with Some (f, _) -> f | None -> id))
            (String.concat ", and to " (List.sort_uniq compare (List.concat_map duty l))))
    end in
  (* What a variable holds is not followed if a trusted function may return a pointer into the variable itself. *)
  let print_not_followed () =
    let rec may_hold = function
      | Tpointer _ | Tlong0 _ -> true
      | Tarray (t, _, _) -> may_hold t
      | Tstruct (i, _) | Tunion (i, _) ->
          List.exists (fun (Composite (j, _, members, _)) -> i = j && List.exists (function
              | Member_plain (_, t) -> may_hold t | Member_bitfield _ -> false) members) file.types
      | _ -> false in
    let examined = List.map fst claims @ containers @ (if main = None then [] else [entry]) in
    let found = List.concat_map (fun id -> match definition id with
        | Some (Gfun (Internal f)) ->
            not_followed sp f
            (* `_res` is what clightgen calls the variable for a result, before it is copied to one of the others. *)
            |> List.filter (fun x -> name x <> "_res" && may_hold (List.assoc x f.fn_vars))
            |> List.map (fun x -> Printf.sprintf "`%s` in %s" (name x) (name id))
        | _ -> []) (List.sort_uniq compare examined) in
    if found <> [] then
      Printf.printf "The proofs do not follow what these variables hold, because a trusted function may return a pointer \
                     into them: %s.\n          That it is never accessed after its release relies on the signatures.\n"
        (list found) in
  let relied_on = List.map (fun (_, _, (e : Signature_file.entry)) -> e.name) trusted in
  print_newline ();
  if relied_on <> [] then
    Printf.printf "Trusted signatures: %s.\n" (list relied_on);
  if relied_on <> [] then (print_bodies (); print_not_followed (); print_promises ());
  (* What the proofs of these functions say of structures with several pointers. *)
  let several = List.filter (fun (id, _, _, _) -> List.mem_assoc id on_containers) (Lazy.force several) in
  let different = need_different sp p in
  let names_of l = list (List.sort compare (List.map (fun (id, _, _, _) -> name id) l)) in
  let (more, one) = List.partition (fun (_, _, released, _) -> List.length released > 1)
      (List.filter (fun (id, _, _, _) -> List.mem id different) several) in
  if more <> [] then
    Printf.printf "Not proved, and so assumed: that no two pointers in the structure are the same when these functions are called, because they may \
                   release them: %s.\n          A search of the program found no store that could make them the same.\n" (names_of more);
  if one <> [] then
    Printf.printf "Only proved to use live memory in calls where no two pointers in the structure are the same: %s.\n" (names_of one);
  let partly = List.filter (fun (_, _, _, others) -> others <> []) several in
  if partly <> [] then begin
    print_endline "Not proved: that these functions release every pointer in the structure, so what it holds here is assumed not to be owned:";
    partly |> List.map (fun (id, t, _, others) ->
        Printf.sprintf "%s, %s" (name id) (list (List.map (fun x -> "`" ^ Slots.field_name ce file.names t x ^ "`") others)))
    |> List.sort compare |> List.iter (Printf.printf "          %s\n")
  end;
  (* The functions without a body that [Heap] knows. *)
  let as_in_c () =
    let used = file.defs |> List.filter_map (fun (i, d) -> match d with
      | Gfun (External ((EF_external (n, _) | EF_builtin (n, _)), _, _, _)) when List.mem n known_functions -> Some (name i)
      | _ -> None) in
    if used = [] then "" else ", and that these do what C says (" ^ list (List.sort_uniq compare used) ^ ")" in
  let with_verdict v = List.filter_map (fun (i, v1) -> if v1 = v then Some (name i) else None) on_containers in
  let ran = with_verdict ProvedByRun and in_memory = with_verdict ProvedByMemory in
  if ran <> [] then
    Printf.printf "Accepted because of what happens when they run, not because of the signatures of what they call: %s.\n          \
                   No call of them gets to a function without a body, so malloc and free are not called.\n" (list ran);
  if in_memory <> [] then
    Printf.printf "Accepted because of what happens in memory when they run, not because of the signatures of what they call: %s.\n          \
                   No call of them uses memory after its release, or releases memory that it did not get itself. When it returns, free has taken back \
                   everything that malloc and realloc returned during the call.\n          \
                   This assumes that functions without a body leave string literals readable%s.\n" (list in_memory) (as_in_c ());
  let returning = List.filter_map (fun (i, v) -> if v = Good then Some i else None) claims
    @ List.filter_map (fun (i, v) -> match v with Proved | ProvedInPlace | ProvedByRun | ProvedByMemory -> Some i | _ -> None) on_containers in
  let tables = lazy (tables_of p) in
  let returning b = List.sort_uniq compare (List.filter (fun i -> owned_result (Lazy.force tables) sp cl p i = Some b) returning) in
  if returning true <> [] then
    Printf.printf "Proved: what these functions return is NULL, or was returned or given to them to be released: %s.\n" (list (List.map name (returning true)));
  if returning false <> [] then begin
    print_endline "Not proved: that what these functions return can be released.";
    List.iter (fun x -> Printf.printf "          %s\n" x) (List.sort compare (List.map (fun i ->
      let sg = match PTree.get i cl with Some sg -> Some sg | None -> PTree.get i sp in
      name i ^ (match List.assoc_opt i p.prog_defs0, sg with
        | Some (Gfun (Internal f)), Some sg ->
            (match not_returned (Lazy.force tables) sp cl p.prog_comp_env f sg with Some s -> ": " ^ show_stmt i s | None -> "")
        | _ -> "")) (returning false)))
  end;
  let storing = List.filter_map (fun (i, v) -> match v, PTree.get i sp, List.assoc_opt i p.prog_defs0 with
      | (Proved | ProvedInPlace | ProvedByRun), Some sg, Some (Gfun (Internal f)) when gives_back_new sg && stores_pointer p.prog_comp_env f -> Some (name i)
      | _ -> None) on_containers in
  if storing <> [] then
    Printf.printf "Proved: every pointer that these functions store in a container themselves is NULL, was returned or given to them to be released, or was there before: %s.\n" (list storing);
  let all_containers = on_containers in
  let on_containers = List.filter (fun (_, v) -> v <> ProvedByRun && v <> ProvedByMemory) on_containers in
  let left_out = left_out defs file.public entry in
  if left_out <> [] then
    Printf.printf "Assumed not to be called through a pointer, because the program never takes their address: %s.\n"
      (list (List.map name left_out));
  if !Show.saved <> [] || pairs <> [] then begin
    let names l = list (List.map (fun (id, _) -> name id) l) in
    if reader_names <> [] then
      Printf.printf "Assumed to change nothing that the program can read: %s.\n" (names readers);
    if writing <> [] then
      Printf.printf "`readonly` does not count for these, because a call may write something with `%%n`: %s.\n" (names writing)
  end;
  if !Show.zero <> [] then
    Printf.printf "Assumed: after `memset` has cleared a structure, these numbers in it are 0: %s.\n"
      (let numbers = List.sort_uniq compare (List.map snd !Show.zero) in
       String.concat "; " (List.map (fun x -> Printf.sprintf "`%s` in %s" x
         (list (List.sort_uniq compare (List.filter_map (fun (f, y) -> if y = x then Some (name f) else None) !Show.zero)))) numbers));
  if !Show.rooms <> [] then
    Printf.printf "Assumed: these fields are only read and changed where the program names them%s, and not by an access outside an array next to them: %s.\n"
      (if List.exists (fun (id, _) -> Reading.is_memset file.defs id) file.defs then " or clears the structure with `memset`, which leaves `NULL`" else "")
      (let fields = List.sort_uniq compare (List.map (fun (_, (_, x)) -> x) !Show.rooms) in
       String.concat "; " (List.map (fun x -> "`" ^ x ^ "` in "
         ^ list (List.sort_uniq compare (List.filter_map (fun (f, (_, y)) -> if y = x then Some (name f) else None) !Show.rooms))) fields));
  if seconds <> [] then
    Printf.printf "Assumed to change nothing if they return NULL, and otherwise to release what they are given and return new memory: %s.\n" (list (List.map (fun (id, _) -> name id) seconds));
  let (stopping, proved_to_stop) = stopping file.defs in
  let names_of l = list (List.sort_uniq compare (List.map name l)) in
  if stopping <> [] then
    Printf.printf "Assumed never to return: %s.\n" (names_of stopping);
  if proved_to_stop <> [] then
    Printf.printf "Proved never to return%s: %s.\n" (if stopping = [] then "" else ", if these do not") (names_of proved_to_stop);
  if inside <> [] then
    Printf.printf "Without a signature, and so examined as a part of their callers: %s.\n" (list (List.sort compare (List.map name inside)));
  if skipped <> [] then
    Printf.printf "Not examined: %d functions without a signature%s\n" (List.length skipped)
      (if o.verbose then ": " ^ String.concat ", " (List.sort compare (List.map name skipped)) ^ "."
       else " (--verbose lists them).");
  (match all, main with
   | true, Some _ ->
       print_endline "Accepted: the program respects ownership, if the trusted signatures are right."
   | true, None ->
       print_endline "The functions fit their claims. This says nothing about a program that uses them."
   | false, _ -> print_endline "Rejected.");
  if all then begin
    let kept id = List.exists (fun ((i, _, _, _, _) as x) -> i = id && is_kept x) promised in
    let promising = List.map name (List.filter (fun id -> not (kept id)) (not_given (promising sp p))) in
    let boxed = List.filter_map (fun (id, l, _, _, _) ->
        if List.exists (function (_, Some pr) -> pr.how <> Direct | _ -> false) l
        then Some (name id) else None) promised in
    let keepers = List.map (fun id -> name (match List.assoc_opt id takers with Some (f, _) -> f | None -> id)) (keepers sp) in
    let given = if keepers = [] then "" else
        ", except what is given to " ^ list keepers ^ " for good" in
    (* [container_no_leaks] is about what these functions get themselves. *)
    let passing = List.filter (fun (i, v) -> v = Proved && match PTree.get i sp, List.assoc_opt i p.prog_defs0 with
        | Some { sig_out = Some _; _ }, Some (Gfun (Internal f)) -> others_fill sp f | _ -> false) all_containers in
    let unless = if passing = [] then "" else
        ", unless one of these loses what another function left in its caller's variable, which is not checked: "
        ^ list (List.map (fun (i, _) -> name i) passing) in
    (match main with
     | _ when !leaking > 0 ->
         Printf.printf "Leaks: %d of the functions above may leak.\n" !leaking
     | Some _ when !dropped <> [] ->
         if not (Lazy.force proof).everything then print_endline "No leaks were found."
     | Some _ ->
         Printf.printf "No leaks: when %s returns, everything that a trusted function returned as \
                        new has been released%s%s.\n" (name entry) given unless;
         (* The proof for these functions says nothing about what claims owe to a test of a structure's pointer. *)
         let plain = List.for_all (fun (_, l) -> is_fine l) (leaks_of_claims None sp cl p) in
         if on_containers <> [] && not plain then
           Printf.printf "Not proved: that this also holds inside these functions, whenever one of them returns: %s.\n"
             (list (List.map (fun (i, _) -> name i) on_containers));
         let (in_place, on_containers) = List.partition (fun (_, v) -> v = ProvedInPlace) on_containers in
         if in_place <> [] && plain then
           Printf.printf "The same holds inside these functions, whenever one of them returns, except for what it leaves in a container for its caller: %s.\n"
             (list (List.map (fun (i, _) -> name i) in_place));
         if on_containers <> [] && plain then
           Printf.printf "The same holds inside these functions, whenever one of them returns%s: %s.\n"
             (if List.exists (fun (i, _) -> match PTree.get i sp with
                  | Some { sig_result = ROwned; sig_out = None; _ } -> true | _ -> false) on_containers
              then ", except for what it returns as new itself" else "")
             (list (List.map (fun (i, _) -> name i) on_containers))
     | None ->
         Printf.printf "No leaks: the functions release, give away or return what they own%s%s.\n"
           (if keepers = [] then "" else "; " ^ list keepers ^ " may keep it") unless;
         let in_place = with_verdict ProvedInPlace in
         if in_place <> [] then
           Printf.printf "There is no proof that this misses no leak in these functions, which change a container themselves: %s.\n" (list in_place));
    (* Following memory instead of signatures. This is about [malloc] only, so what other
       functions without a body return as new still depends on the signatures. *)
    let freed = main <> None && (Lazy.force proof).main_frees in
    let assuming = !leaking = 0 && (not freed || other_sources sp p)
                   && not (!dropped <> [] && (Lazy.force proof).everything) in
    if !dropped <> [] && not freed then
      Printf.printf "Proved without trusting any signature, for each call of these functions: when it returns, free has taken back \
                     everything that malloc returned during the call: %s.\n" (list (List.sort_uniq compare !dropped));
    if !by_text <> [] then
      Printf.printf "What is proved for these assumes that functions without a body leave string literals readable: %s.\n"
        (list (List.sort_uniq compare !by_text));
    if !by_numbers <> [] then
      Printf.printf "What is proved for these assumes that functions without a body leave string literals readable%s: %s.\n"
        (as_in_c ()) (list (List.sort_uniq compare !by_numbers));
    if freed then
      Printf.printf "%sProved without trusting any signature: when %s returns, free has taken back \
                     everything that malloc returned.\n"
        (if !dropped <> [] && !leaking = 0 then "No leaks. " else "") (name entry)
    else if main <> None && !leaking = 0 then
      print_endline "This relies on the signatures. It could not be proved from what happens in memory.";
    if promising <> [] && assuming then
      Printf.printf "For this, these are assumed to return the pointer that they promise: %s.\n"
        (list promising);
    if boxed <> [] && assuming then
      Printf.printf "For this, structures given to these are assumed to still hold the pointer \
                     that was stored there: %s.\n" (list boxed)
  end;
  if all && o.no_leaks && !leaking > 0 then print_endline "Rejected, because of --no-leaks.";
  exit (if all && not (o.no_leaks && !leaking > 0) then 0 else 1)
