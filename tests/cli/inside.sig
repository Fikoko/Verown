# For inside.c. `borrow s` also holds if the pointer goes into the structure itself.
trust small_init(out) -> owned
trust small_data(borrow s) -> borrow s
trust small_last(borrow s) -> borrow s
trust small_push(update s, untracked)
trust small_free(clear s)
trust slots_at(borrow s, untracked) -> borrow s
