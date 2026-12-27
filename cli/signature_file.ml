(* Reads signature files. One signature per line:

     trust malloc(untracked) -> owned
     claim widget_name(borrow w) -> borrow w
     claim longer(borrow p, borrow q) -> borrow p or q
     trust vec_push(update v, untracked)
     trust list_add(borrow list, into list)
     trust list_push(borrow list, into list if result)
     trust strlen(borrow) readonly
     # a comment

   The grammar is described in docs/command-line.md. *)

open Core

exception Error of int * string

let fail line fmt = Printf.ksprintf (fun s -> raise (Error (line, s))) fmt

type kind = Trust | Claim

(* For a function that takes something only if it succeeds: whether the result is not 0 then, which arguments
   matter, and what it does with them. The signature of the function says that it borrows them. *)
type attempt = { nonzero : bool; given : int list; taking : fsig }

(* [more] says how the signature goes on if it ends with `...`. [readonly] says that a function without a body changes no
   memory that the program can read. [one_of] lists the parameters of `-> borrow p or q`: the signature itself has no result then. *)
type entry = { line : int; kind : kind; name : string; signature : fsig; more : pmode option; attempt : attempt option;
               readonly : bool; one_of : int list }

type token = Word of string | Sym of string

let is_word c =
  (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c = '_' || c = '$'

let tokens line s =
  let n = String.length s in
  let rec go i acc =
    if i >= n || s.[i] = '#' then List.rev acc
    else if s.[i] = ' ' || s.[i] = '\t' || s.[i] = '\r' then go (i + 1) acc
    else if is_word s.[i] then begin
      let j = ref i in
      while !j < n && is_word s.[!j] do incr j done;
      go !j (Word (String.sub s i (!j - i)) :: acc)
    end
    else if i + 1 < n && s.[i] = '-' && s.[i + 1] = '>' then go (i + 2) (Sym "->" :: acc)
    else if i + 2 < n && String.sub s i 3 = "..." then go (i + 3) (Sym "..." :: acc)
    else if String.contains "()," s.[i] then go (i + 1) (Sym (String.make 1 s.[i]) :: acc)
    else fail line "unexpected character %C" s.[i] in
  go 0 []

let rec nat k = if k = 0 then O else S (nat (k - 1))
let rec int_of = function O -> 0 | S n -> 1 + int_of n

(* The last three are for the address of a variable that the function writes to. [update] drops
   what the variable owned and leaves something new there, [clear] leaves nothing. *)
let modes = ["untracked", PIgnore; "borrow", PBorrow; "overlap", POverlap; "prune", PPrune; "move", PMove; "drop", PDrop;
             "out", PIgnore; "update", PDrop; "clear", PDrop]
let writes m = List.mem m ["out"; "update"; "clear"]

(* Parameters: the word for the mode, the mode, and the parameter's name if it has one. [into list] says that the
   argument goes into the one for the parameter [list], and has no name itself. It is added to [targets], with the condition
   if there is one. *)
let rec params line targets acc = function
  | Word "into" :: Word x :: rest ->
      let (condition, rest) = match rest with
        | Word "if" :: Word "result" :: rest -> (Some true, rest)
        | Word "if" :: Word "not" :: Word "result" :: rest -> (Some false, rest)
        | Word "if" :: _ -> fail line "expected `if result` or `if not result`"
        | _ -> (None, rest) in
      targets := (x, condition) :: !targets;
      let acc = ("into", PDrop, None) :: acc in
      (match rest with
       | Sym "," :: Sym "..." :: _ -> fail line "expected `)` or another parameter"
       | Sym "," :: rest -> params line targets acc rest
       | Sym ")" :: rest -> (List.rev acc, None, rest)
       | _ -> fail line "expected `,` or `)` after `into %s`" x)
  | Word "into" :: _ -> fail line "`into` needs the name of the parameter that it goes into, as in `into list`"
  | Word m :: rest when List.mem_assoc m modes ->
      let mode = List.assoc m modes in
      let (name, rest) = match rest with
        | Word x :: rest -> (Some x, rest)
        | _ -> (None, rest) in
      let acc = (m, mode, name) :: acc in
      (match rest with
       | Sym "," :: Sym "..." :: Sym ")" :: rest -> (List.rev acc, Some PBorrow, rest)
       | Sym "," :: Word "overlap" :: Sym "..." :: Sym ")" :: rest -> (List.rev acc, Some POverlap, rest)
       | Sym "," :: Sym "..." :: _ | Sym "," :: Word "overlap" :: Sym "..." :: _ -> fail line "expected `)` after `...`"
       | Sym "," :: rest -> params line targets acc rest
       | Sym ")" :: rest -> (List.rev acc, None, rest)
       | _ -> fail line "expected `,` or `)` after a parameter")
  | Word m :: _ ->
      fail line "unknown mode %s: use untracked, borrow, overlap, move, drop, into, out, update or clear" m
  | _ -> fail line "expected a parameter"

(* `...` stands for more arguments that are borrowed, and `overlap ...` for more that may overlap with
   what the call releases: enough of them for every call that C allows. *)
let most_arguments = 127
let with_more m l =
  l @ List.init (Stdlib.max 0 (most_arguments - List.length l)) (fun _ -> m)

let index p l =
  let rec go i = function [] -> None | x :: r -> if p x then Some i else go (i + 1) r in
  go 0 l

let parse_line line toks =
  match toks with
  | Word k :: Word name :: Sym "(" :: rest ->
      let kind = match k with
        | "trust" -> Trust | "claim" -> Claim
        | _ -> fail line "expected trust or claim, found %s" k in
      let targets = ref [] in
      let (pl, more, rest) = match rest with
        | Sym ")" :: rest -> ([], None, rest)
        | _ -> params line targets [] rest in
      let labels = List.filter_map (fun (_, _, x) -> x) pl in
      if List.length (List.sort_uniq compare labels) <> List.length labels then
        fail line "two parameters of %s have the same name" name;
      let param x modes word =
        match index (fun (_, _, y) -> y = Some x) pl with
        | None -> fail line "%s has no parameter named %s" name x
        | Some i ->
            let (_, m, _) = List.nth pl i in
            let modes = if List.mem PBorrow modes then PPrune :: modes else modes in
            if not (List.mem m modes) then
              fail line "the result is `%s %s`, so the parameter must be `%s %s` too" word x word x;
            nat i in
      let condition = match List.sort_uniq compare (List.map snd !targets) with
        | [] -> None
        | [c] -> c
        | _ -> fail line "everything must go into the other parameter under the same condition" in
      let into = match List.sort_uniq compare (List.map fst !targets) with
        | [] -> None
        | [x] ->
            if kind = Claim then fail line "`into` is only for trusted functions";
            (match index (fun (_, _, y) -> y = Some x) pl with
             | None -> fail line "%s has no parameter named %s" name x
             | Some i ->
                 let (_, m, _) = List.nth pl i in
                 if m <> PBorrow && m <> PPrune then
                   fail line "something goes into %s, so this parameter must be `borrow %s` or `prune %s`" x x x;
                 Some (nat i))
        | _ -> fail line "everything must go into the same parameter" in
      if into <> None && List.exists (fun (m, _, _) -> m = "drop" || writes m) pl then
        fail line "a function with `into` cannot have `drop`, `out`, `update` or `clear` as well";
      let (rest, readonly) = match rest with
        | [Word "readonly"] -> ([], true)
        | [Sym "->"; Word "owned" as r; Word "readonly"] -> ([Sym "->"; r], true)
        | [Sym "->"; r; x; Word "readonly"] -> ([Sym "->"; r; x], true)
        | _ -> (rest, false) in
      if readonly && kind = Claim then
        fail line "`readonly` is only for trusted functions: for a claim, the tool finds out itself";
      if readonly && (into <> None || condition <> None || List.exists (fun (m, _, _) -> m = "drop" || m = "move" || writes m) pl) then
        fail line "a `readonly` function cannot have `move`, `drop`, `into`, `out`, `update` or `clear`";
      let rec others = function
        | [] -> [] | Word "or" :: Word x :: rest -> x :: others rest
        | _ -> fail line "expected `or` and the name of a parameter" in
      let one_of = match rest with
        | Sym "->" :: Word "borrow" :: Word x :: (Word "or" :: _ as rest) ->
            if kind = Trust then fail line "`-> borrow x or y` is only for claims";
            let l = List.map (fun x -> int_of (param x [PBorrow] "borrow")) (x :: others rest) in
            if List.length (List.sort_uniq compare l) <> List.length l then fail line "the result names a parameter twice";
            l
        | _ -> [] in
      let result = match rest with
        | [] -> RNone
        | _ when one_of <> [] -> RNone
        | [Sym "->"; Word "owned"] -> ROwned
        | [Sym "->"; Word "move"; Word x] -> RMoveOf (param x (if kind = Trust then [PMove; PDrop] else [PMove]) "move")
        | [Sym "->"; Word "borrow"; Word x] -> RBorrowOf (param x [PBorrow] "borrow")
        | _ -> fail line "expected nothing, `-> owned`, `-> move x`, `-> borrow x` or `-> borrow x or y` after the parameters, and then `readonly` or nothing" in
      let is_out (m, _, _) = writes m in
      if one_of <> [] && List.exists (fun (_, m, _) -> m = PMove || m = PDrop) pl then
        fail line "a function that returns one of several parameters cannot release or give away anything";
      let (result, out) = match List.filter is_out pl with
        | [] -> (result, None)
        | [(m, _, _)] ->
            if m = "out" && result = RNone then
              fail line "`out` says where the result goes, but there is no result";
            if m <> "out" && result <> RNone then
              fail line "a function with `%s` cannot have a result as well" m;
            ((if m = "update" then ROwned else result), Option.map nat (index is_out pl))
        | _ -> fail line "only one parameter can be `out`, `update` or `clear`" in
      if more <> None && kind = Claim then
        fail line "`...` is only for trusted functions, such as printf";
      if kind = Claim && out = None && List.exists (fun (_, m, _) -> m = POverlap) pl then
        fail line "a claim can only have `overlap` if it has `update` or `clear` as well";
      if condition <> None && result <> RNone then
        fail line "a function with `into ... if` returns a number, so it cannot have a result here";
      (* With a condition, the call only uses what it may take. *)
      let modes = List.map (fun (w, m, _) -> if w = "into" && condition <> None then PBorrow else m) pl in
      let attempt = match condition, index (fun (_, _, y) -> List.exists (fun (x, _) -> y = Some x) !targets) pl with
        | Some nonzero, Some i ->
            let items = List.filter_map Fun.id (List.mapi (fun j (w, _, _) -> if w = "into" then Some j else None) pl) in
            Some { nonzero; given = i :: items;
                   taking = { sig_params = PBorrow :: List.map (fun _ -> PDrop) items; sig_result = RNone; sig_out = None;
                              sig_echo = false; sig_into = Some O } }
        | _ -> None in
      let into = if condition = None then into else None in
      Some { line; kind; name; more; attempt; readonly; one_of;
             signature = { sig_params = (match more with Some m -> with_more m modes | None -> modes);
                           sig_result = result; sig_out = out; sig_echo = false; sig_into = into } }
  | [] -> None
  | _ -> fail line "expected `trust name(...)` or `claim name(...)`"

let read (s : string) : entry list =
  String.split_on_char '\n' s
  |> List.mapi (fun i l -> parse_line (i + 1) (tokens (i + 1) l))
  |> List.filter_map Fun.id
