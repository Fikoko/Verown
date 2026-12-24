# The functions of detached.c. The helpers grow and bad_grow have none.
trust text_init(out) -> owned
trust text_append(update t, borrow)
trust text_append_format(update t, borrow)
trust text_free(clear t)
trust text_copy(borrow t) -> owned
trust bad_append_shared(update t)
trust bad_append_dangling(update t)
trust bad_append_late(update t, borrow)
trust text_append_early(update t, borrow)
trust bad_append_wrong(update t, untracked)
trust bad_free(clear t)
trust bad_copy(borrow t) -> owned
