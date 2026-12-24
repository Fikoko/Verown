# The functions of growing.c.
trust push(update v, untracked)
trust push_twice(update v, untracked)
trust push_copy(update v, untracked)
trust shrink(update v)
trust sum_of(untracked)
trust empty(out) -> owned
trust release(clear v)
trust bad_push_keeps(update v, untracked)
trust bad_push_keeps_new(update v, untracked)
trust bad_push_all(update v, borrow w)
trust bad_share(update v, borrow w)
trust bad_first(borrow v)
