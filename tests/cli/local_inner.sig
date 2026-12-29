# What the functions of local_inner.c say.
claim buf_init(out b) -> owned
claim buf_empty(out b) -> owned
claim buf_clear(clear b)
claim buf_set(update b, untracked)
claim buf_first(borrow b)
claim ok_program(untracked)
claim ok_deep(untracked)
claim ok_loop(untracked)
claim ok_early(untracked)
claim late_early(untracked)
claim ok_free(untracked)
claim ok_return(untracked) -> owned
claim ok_both(update out, untracked)
claim late_pair(untracked)
claim late_union(untracked)
claim leak_end(untracked)
claim leak_early(untracked)
claim buf_full(out b) -> owned
claim leak_full(untracked)
claim leak_again(untracked)
claim leak_field(untracked)
claim leak_other(untracked)
claim bad_use(untracked)
claim bad_old(untracked)
claim bad_twice(untracked)
claim bad_copy(untracked)
claim leak_pair(untracked)
claim bad_both(update out, untracked)
