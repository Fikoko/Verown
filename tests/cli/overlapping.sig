# For overlapping.c. An `overlap` argument may point into what the function releases.
trust text_add(update t, overlap, untracked)
trust text_add_late(update t, overlap, untracked)
trust text_add_apart(update t, borrow, untracked)
trust text_format(update t, overlap, overlap ...)
trust text_pass_late(update t, overlap, untracked)
trust text_clear(clear t)
