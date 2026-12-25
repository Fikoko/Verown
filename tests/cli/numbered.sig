# The functions of numbered.c.
trust rand()
trust small_init(out v) -> owned
trust small_push(update v, untracked)
trust small_remove(borrow v, untracked)
trust small_free(clear v)
trust realloc_push(update v, untracked)
trust pool_push(update v, untracked)
trust store_push(update v, untracked, untracked)
trust from_pool(untracked) -> owned
