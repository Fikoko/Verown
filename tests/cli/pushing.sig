# What the functions of pushing.c say. Those with bad_ in their name do not do it.
claim ok_init(out b) -> owned
claim ok_init_with(out b, untracked) -> owned
claim ok_free(clear b)
claim ok_push(update b, untracked)
claim ok_push_copy(update b, untracked)
claim ok_append(update b, borrow)
claim ok_loop(update b, untracked)
claim ok_goto(update b)
claim ok_through_new(update b)
claim ok_free_new(update b)
claim bad_use_new(update b)
claim bad_dangling(update b)
claim bad_not_set(update b)
claim bad_twice(update b)
claim bad_old_new(update b)
claim bad_after_push(update b)
claim bad_same_again(update b, untracked)
claim bad_part(update b)
claim bad_literal(update b)
claim bad_realloc(update b)
claim leak_other(update b)
claim leak_replaced(out b) -> owned
claim leak_cleared(clear b)
