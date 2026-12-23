# The functions in wrappers.c. The same claims as in CheckFunctions.v.

claim widget_new() -> owned
claim widget_free(drop w)
claim widget_make(untracked value) -> owned
claim widget_sum(borrow a, borrow b)
claim widget_same(borrow w) -> borrow w
claim widget_bump(move w) -> move w
claim widget_consume(drop w)
claim widget_countdown(borrow w, untracked n)
claim widget_replace(drop old, borrow new)
