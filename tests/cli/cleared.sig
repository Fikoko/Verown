# The functions of cleared.c. Each result is a new resource, also when it is empty or NULL.
trust vec_empty(out) -> owned
trust vec_make(out, untracked) -> owned
trust vec_free(clear v)
trust numbers(untracked, untracked) -> owned
trust pool_take() -> owned
trust pool_give(drop)
trust any_take() -> owned
trust make_option(out, untracked, untracked) -> owned
trust store_take(untracked) -> owned
trust fresh() -> owned
