# The vector of fields.c. A vector owns its items, also when it has none.
trust vec_init(out) -> owned
trust vec_alloc(out, untracked) -> owned
trust vec_push(update v, untracked)
trust vec_at(borrow v, untracked) -> borrow v
trust vec_free(clear v)
trust first(untracked, untracked)
