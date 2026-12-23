claim frees_borrow(borrow p)
claim returns_borrow(borrow p) -> owned
claim returns_freed(move p) -> move p
claim returns_other(borrow p, borrow q) -> borrow p
claim free_in_one_branch(untracked c)
claim from_integer(untracked x)
claim uses_switch(untracked x)
claim through_pointer(untracked f)
