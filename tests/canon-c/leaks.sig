# Signatures for leaks.c. They say nothing of the copies that the leaks_ functions keep.

trust fine_wrap(out, move p) -> move p
trust fine_unwrap(move o) -> move o
trust leaks_wrap(out, move p) -> move p
trust leaks_borrow(borrow o, borrow other) -> borrow o
trust leaks_unwrap(move o, borrow other) -> move o
trust leaks_fill(untracked out, drop p)
trust leaks_number(drop p)
trust leaks_drop(drop o, untracked release)
