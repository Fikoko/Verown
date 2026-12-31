claim store_first(update s)
claim put_back(update s)
claim copy_text(update s, borrow)
claim replace_node(update n, untracked)
claim only_if_null(update s)
claim each_round(update s, untracked)
claim some_rounds(update s, untracked)
claim make(out s) -> owned
claim make_text(out s, borrow) -> owned
claim make_or_not(out s, untracked) -> owned
claim old_lost(update s)
claim old_leaks(update s, untracked)
claim new_leaks(update s, untracked)
claim used_after(update s)
claim put_back_late(update s)
claim new_released(update s, untracked)
claim round_leaks(update s, untracked)
claim text_stored(update s)
claim never_set(out s, untracked) -> owned
claim made_twice(out s) -> owned
claim made_and_released(out s, untracked) -> owned
