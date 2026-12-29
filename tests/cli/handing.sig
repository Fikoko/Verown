# What the functions of handing.c say.
claim new_text(untracked) -> owned
claim take(drop s)
claim make(out) -> owned
claim count(untracked)
claim ok_returned(untracked) -> owned
claim ok_read(untracked) -> owned
claim ok_passed(untracked)
claim ok_copied(untracked) -> owned
claim ok_filled() -> owned
claim ok_between(untracked) -> owned
claim ok_loop(untracked) -> owned
claim late_second(untracked) -> owned
claim leak_cleared(untracked) -> owned
claim leak_replaced(untracked) -> owned
claim leak_other(untracked) -> owned
claim leak_early(untracked) -> owned
claim leak_moved(untracked) -> owned
claim leak_overwritten(untracked) -> owned
claim leak_kept(untracked)
claim leak_twice(untracked) -> owned
