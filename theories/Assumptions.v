(** Prints every axiom the main theorems rely on. *)

From Verown Require Import Ownership ClightMonitor Checker Tool.

Print Assumptions no_use_after_move.
Print Assumptions nothing_after_drop.
Print Assumptions unique_owner.
Print Assumptions monitor_erasure.
Print Assumptions monitor_lifting.
Print Assumptions never_malformed.
Print Assumptions execution_drops_once.
Print Assumptions check_sound.
Print Assumptions report_sound.
