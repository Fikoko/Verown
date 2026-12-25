# For inner.c
trust item_new(untracked, move next) -> owned
trust item_free(drop n)
claim item_name(borrow n) -> borrow n
claim item_last(borrow n) -> borrow n
claim item_value(borrow n)
