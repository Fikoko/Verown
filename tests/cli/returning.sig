# What the functions of returning.c say. Those with bad_ in their name do not do it.
claim ok_copy(borrow s) -> owned
claim ok_or_new(drop p) -> owned
claim ok_longer(drop p, untracked) -> owned
claim ok_last(untracked) -> owned
claim late_new(untracked) -> owned
claim late_free(drop p)
claim late_through() -> owned
claim bad_inside(untracked) -> owned
claim bad_one_way(untracked) -> owned
claim bad_literal() -> owned
claim bad_found(untracked) -> owned
claim bad_borrowed(borrow p) -> owned
