# What the functions of storing.c say. Those with bad_ in their name do not do it.
claim copy(borrow s) -> owned
claim ok_ways(update b, untracked)
claim ok_grow(update b, untracked)
claim bad_inside(update b, untracked)
claim bad_found(update b, untracked)
claim bad_other(update b, borrow p)
claim bad_borrowed(update b, borrow p)
claim bad_one_way(update b, borrow p)
claim ok_back(update b)
claim ok_round(update b, untracked)
claim late_given(update b, drop p)
claim ok_through(update b)
claim bad_through(update b, untracked)
