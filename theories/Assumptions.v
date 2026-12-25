(** Prints every axiom the main theorems rely on. *)

From Verown Require Import Loose Ownership ClightMonitor Checker Tool Escape Primitives Bodies Filling Inside Trust Leaks Promises Reach Untouched Texts Freed Updates Renewals Plain Jumps Copies Once.

Print Assumptions star_loose.
Print Assumptions no_use_after_move.
Print Assumptions nothing_after_drop.
Print Assumptions unique_owner.
Print Assumptions monitor_erasure.
Print Assumptions monitor_lifting.
Print Assumptions never_malformed.
Print Assumptions execution_drops_once.
Print Assumptions check_sound.
Print Assumptions report_sound.
Print Assumptions check_own_sound.
Print Assumptions containers_proved.
Print Assumptions nothing_escapes.
Print Assumptions no_access_after_release.
Print Assumptions report_no_access.
Print Assumptions only_malloc_free_honest.
Print Assumptions bodies_honest.
Print Assumptions trust_sound.
Print Assumptions fills_packs.
Print Assumptions followed_packs.
Print Assumptions report_no_access_assuming.
Print Assumptions live_not_released.
Print Assumptions report_live_not_released.
Print Assumptions touches_only_live.
Print Assumptions report_touches_only_live.
Print Assumptions nothing_leaks.
Print Assumptions report_no_leaks.
Print Assumptions container_no_leaks.
Print Assumptions promises_kept.
Print Assumptions delivery_sound.
Print Assumptions call_reach.
Print Assumptions insight_right.
Print Assumptions Exact.exact_right.
Print Assumptions memoryless_with_right.
Print Assumptions everything_freed.
Print Assumptions main_frees_all.
Print Assumptions cleared_frees.
Print Assumptions function_upholds.
Print Assumptions renewals_sound.
Print Assumptions plain_covers.
Print Assumptions jumpless_covers.
Print Assumptions copied_covers.
Print Assumptions once_covers.
Print Assumptions program_of_covers.
