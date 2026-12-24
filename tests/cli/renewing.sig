# The functions of renewing.c. The helpers resize, detach and bad_detach have none.
trust vec_init(out) -> owned
trust vec_free(clear v)
trust push(update v, untracked)
trust push_all(update v, borrow, untracked)
trust reserve(update v, untracked)
trust replace(update v, untracked)
trust bad_push_leaks(update v, untracked)
trust bad_push_sometimes(update v)
trust bad_realloc(update v, untracked)
trust bad_replace_forgets(update v, untracked)
trust bad_replace_returns(update v, untracked)
trust bad_replace_misled(update v)
trust bad_loop(update v)
