# The functions of two_fill.c.

claim person_fill(out p, untracked) -> owned
claim person_rename(update p, untracked)
claim person_first(update p, untracked)
claim leak_replaced(out p, untracked) -> owned
claim leak_null(out p, untracked) -> owned
claim leak_use(untracked)
claim wrong_half(out p, untracked) -> owned
claim wrong_literal(out p, untracked) -> owned
claim wrong_lost(update p, untracked)
claim wrong_other(update p, untracked)
claim wrong_released(update p, untracked)
claim wrong_twice(update p, untracked)
claim wrong_whole(out p, untracked) -> owned
