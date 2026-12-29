# What the functions of returning.c say. Those with bad_ in their name do not do it.
claim ok_copy(borrow s) -> owned
claim ok_or_new(drop p) -> owned
claim ok_longer(drop p, untracked) -> owned
claim ok_last(untracked) -> owned
claim late_new(untracked) -> owned
claim late_free(drop p)
claim ok_through() -> owned
claim ok_copied() -> owned
claim make(out, borrow s) -> owned
trust name_of(move x) -> move x
claim age_of(borrow x)
claim ok_unwrapped() -> owned
claim renew(update x)
claim ok_renewed(untracked) -> owned
claim bad_through(untracked) -> owned
claim skip(borrow x)
claim bad_skipped() -> owned
claim bad_copied(untracked) -> owned
claim bad_inside(untracked) -> owned
claim bad_one_way(untracked) -> owned
claim bad_literal() -> owned
claim bad_found(untracked) -> owned
claim bad_borrowed(borrow p) -> owned
