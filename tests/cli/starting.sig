# The functions of starting.c.
trust vec_init(out) -> owned
trust vec_first(out, untracked) -> owned
trust vec_push(update v, untracked)
trust vec_len(borrow v)
trust vec_forget(borrow v)
trust vec_free(clear v)
trust named_make(out) -> owned
trust named_free(clear n)
