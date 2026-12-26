# For into.c
trust list_new() -> owned
trust list_free(drop)
trust item_new(untracked) -> owned
trust item_free(drop)
trust list_add(borrow l, into l)
trust list_add_two(borrow l, into l, into l)
