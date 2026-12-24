# The functions of extending.c. The helper grow has none.
trust vec_init(out) -> owned
trust vec_free(clear v)
trust extend(update v, borrow, untracked)
trust extend_loop(update v, borrow, untracked)
trust extend_some(update v, borrow, untracked)
trust extend_self(update v, borrow, untracked)
trust bad_extend_old(update v, untracked)
trust bad_extend_early(update v, borrow, untracked)
trust bad_extend_order(borrow, update v, untracked)
trust bad_extend_passes(update v, untracked)
