# The functions of texts.c that allocate.
trust rest(out, borrow, untracked) -> owned
trust join(out, borrow, untracked) -> owned
trust word(borrow) -> owned
trust from_pool(borrow) -> owned
trust from_caller(out, untracked, borrow) -> owned
