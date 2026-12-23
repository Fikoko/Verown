# Signatures for leaks.c. They say nothing of the copies that the leaks_ functions
# keep, and of what the frees_ functions release.

trust fine_wrap(out, move p) -> move p
trust fine_unwrap(move o) -> move o
trust leaks_wrap(out, move p) -> move p
trust leaks_borrow(borrow o, borrow other) -> borrow o
trust leaks_unwrap(move o, borrow other) -> move o
trust leaks_fill(untracked out, drop p)
trust leaks_number(drop p)
trust leaks_drop(drop o, untracked release)
trust fine_drop(drop o)
trust frees_borrowed(borrow o)
trust frees_moved(move o) -> move o
trust frees_other(drop o, borrow other)
trust frees_wrapped(out, move p) -> move p

# The misuses_ functions do nothing against their signatures, except inside.

trust fine_last(drop o)
trust fine_sum(borrow o, untracked n)
trust misuses_read(drop o)
trust misuses_write(drop o)
trust misuses_twice(drop o)
trust misuses_loop(drop o, untracked n)
trust misuses_untracked(untracked o)
trust misuses_call(drop o)

# The forgets_ functions do not do what these say.

trust forgets_drop(drop o)
trust forgets_sometimes(drop o, untracked n)
trust forgets_unwrap(move o) -> move o
trust forgets_wrap(out, move p) -> move p
