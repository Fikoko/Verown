# The functions of emptied.c that allocate, and those that change a list.
trust list_with(out, untracked) -> owned
trust list_push(update v, untracked)
trust list_clear(borrow v)
trust list_fit(update v)
trust list_from_pool(out, untracked) -> owned
trust list_in(out, untracked, untracked) -> owned
trust rand()
