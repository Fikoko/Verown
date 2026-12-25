# For running.c
trust small_new(out) -> owned
trust small_data(borrow s) -> borrow s
trust small_push(update s, untracked)
trust small_get(borrow s, untracked)
trust small_free(clear s)
trust filled(out, untracked) -> owned
