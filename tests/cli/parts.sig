# For parts.c
trust list_new() -> owned
trust list_three() -> owned
trust list_free(drop)
trust item_new(untracked) -> owned
trust item_free(drop)
trust list_find(borrow l, untracked) -> borrow l
trust list_add(borrow l, into l)
trust list_detach(prune, borrow) -> owned
trust list_remove(prune, untracked)
trust list_replace(prune l, untracked, into l)
trust item_rename(prune n, borrow) -> borrow n
