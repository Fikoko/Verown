(** Extraction of the checker to OCaml.

  Numbers are extracted as they are defined in Rocq. Mapping them to OCaml's would be
  faster, but one more thing to trust. *)

From Stdlib Require Extraction ExtrOcamlBasic ExtrOcamlString.
From compcert Require Import Coqlib Maps Integers Floats AST Ctypes Cop Clight Ctypesdefs.
From Verown Require Twins Resized.
From Verown Require Import Ownership ClightMonitor Checker Trust Leaks Promises Untouched Heap Freed Renewals Once Ends Outcomes Tool.

(* For reading numbers. *)
Definition add_digit (z d: Z) : Z := z * 10 + d.
Definition z_opp := Z.opp.
Definition z_to_n := Z.to_N.

(* So that nothing is checked after a failure. *)
Extraction Inline guard both check_after also held_after.

Set Extraction Output Directory "build".

Extraction "core.ml"
  (* the tool *)
  report judge_containers all_proved leaks_of_container judge_claims all_good accepted program_of before_parts roomy_fields zero_fields next_name Inlined.inlined Pos.succ new_names not_tried twins_of Twins.with_twins Twins.picks Resized.with_second with_taken rule_for left_out ended_defs stopping not_once stale kept all_assumptions Inside.need_different Numbers.pointer_slots only_spaced spaced_spec echoing not_followed explain_overlap assumptions explain careless_in explain_inside
  unsettled_in either_in followed_in fill_assumptions explain_filling
  find_leaks leak_free promising keepers delivery passed_in
  leaks_of_place others_fill gives_back_new Stores.stores_pointer tables_of owned_result Stores.not_returned Inplace.container_field Inplace.pieces_of from_memory known_functions other_sources updating renewed_in movers_in packing fits_result judge_claim is_good leaks_of_claim leaks_of_claims is_fine insight_of mk_fsig through
  (* constants *)
  Int.repr Int.signed Int64.repr Int64.signed Ptrofs.repr Ptrofs.signed
  Float.of_bits Float.to_bits Float32.of_bits Float32.to_bits
  add_digit z_opp z_to_n
  (* what clightgen's output refers to *)
  ident_of_string cc_default noattr Swhile
  tvoid tschar tuchar tshort tushort tint tuint tbool tlong tulong tfloat tdouble
  tptr tarray tvolatile talignas tvolatile_alignas.
