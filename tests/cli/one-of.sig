# What functions return that return one of several arguments.
trust malloc(untracked) -> owned
trust free(drop)
trust strlen(borrow) readonly
trust strcpy(borrow to, borrow) -> borrow to
claim either(borrow p, borrow other) -> borrow p or other
claim longer(borrow p, borrow q) -> borrow q or p
claim pick(untracked, borrow a, borrow b, borrow c) -> borrow a or b or c
claim before(borrow, borrow, borrow p, borrow q) -> borrow p or q
claim one_is_not_new()
claim longer_of_two()
claim used_after()
# These are wrong, or cannot be shown.
claim checked(untracked, borrow p, borrow q) -> borrow p
claim skipped(borrow p, borrow q) -> borrow p or q
claim keeps(borrow slot, borrow p, borrow q) -> borrow p or q
