# Canon-C's dynstring: what each function does with the memory that the container owns.
# `update`: the buffer may move, so what dynstring_str returned is not good any more.
# An empty container owns its (missing) buffer as well, and has to be released.

trust dynstring_init(out) -> owned
trust dynstring_with_capacity(out, untracked) -> owned
trust dynstring_from(out, borrow) -> owned
trust dynstring_len(borrow s)
trust dynstring_capacity(borrow s)
trust dynstring_is_empty(borrow s)
trust dynstring_str(borrow s) -> borrow s
trust dynstring_append(update s, borrow)
trust dynstring_append_char(update s, untracked)
trust dynstring_append_fmt(update s, borrow)
trust dynstring_append_n(update s, borrow, untracked)
trust dynstring_clear(borrow s)
trust dynstring_truncate(borrow s, untracked)
trust dynstring_reserve(update s, untracked)
trust dynstring_shrink_to_fit(update s)
trust dynstring_free(clear s)
trust dynstring_to_cstr(borrow s) -> owned
