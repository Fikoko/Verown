# For attempts.c
trust list_new() -> owned
trust list_free(drop)
trust item_new(untracked) -> owned
trust item_free(drop)
trust list_add(borrow l, into l if result)
trust list_put(into l if not result, borrow l)
trust list_add_two(borrow l, into l if result, into l if result)
