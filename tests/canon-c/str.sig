# Canon-C's owned strings: util/str/str.h, util/str/str_join.h and the option that holds one.
# In C, cstr_alloc_copy(s) returns the structure that is `out` here.

trust option_charp_some(out, move value) -> move value
trust option_charp_none(untracked)
trust option_charp_is_some(borrow o)
trust option_charp_is_none(borrow o)
trust option_charp_unwrap(move o) -> move o
trust cstr_alloc_copy(out, borrow s) -> owned
trust cstr_alloc_concat(out, borrow a, borrow b) -> owned
trust cstr_alloc_sub(out, borrow s, untracked start, untracked len) -> owned
trust cstr_alloc_join(out, untracked parts, untracked count, untracked sep) -> owned

# Calls the handler for broken contracts, which the program can choose. It does not return.
trust contract_fail_(untracked, untracked, untracked, untracked, untracked)
