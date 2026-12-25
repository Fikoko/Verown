# Canon-C's smallvec: a container that keeps its first elements in the structure itself.
# So data, first and last may return a pointer into the vector, and also borrow from it.
# `update`: the elements may move to the heap or to an arena. Pointers to them are not good any more.
# An arena is not tracked: nothing checks that it lives longer than the vector.

trust smallvec_int_init(out) -> owned
trust smallvec_int_init_arena(out, untracked) -> owned
trust smallvec_int_buf_(borrow v) -> borrow v
trust smallvec_int_spill(update v, untracked)
trust smallvec_int_len(borrow v)
trust smallvec_int_capacity(borrow v)
trust smallvec_int_is_empty(borrow v)
trust smallvec_int_using_inline(borrow v)
trust smallvec_int_get(borrow v, untracked, borrow)
trust smallvec_int_get_unchecked(borrow v, untracked)
trust smallvec_int_data(borrow v) -> borrow v
trust smallvec_int_first(borrow v) -> borrow v
trust smallvec_int_last(borrow v) -> borrow v
trust smallvec_int_push(update v, untracked)
trust smallvec_int_pop(borrow v, borrow)
trust smallvec_int_insert(update v, untracked, untracked)
trust smallvec_int_remove(borrow v, untracked, borrow)
trust smallvec_int_extend(update v, borrow, untracked)
trust smallvec_int_clear(borrow v)
trust smallvec_int_free(clear v)
trust smallvec_int_as_vec(out, borrow v) -> borrow v

trust smallvec_Point_init(out) -> owned
trust smallvec_Point_init_arena(out, untracked) -> owned
trust smallvec_Point_buf_(borrow v) -> borrow v
trust smallvec_Point_spill(update v, untracked)
trust smallvec_Point_len(borrow v)
trust smallvec_Point_capacity(borrow v)
trust smallvec_Point_is_empty(borrow v)
trust smallvec_Point_using_inline(borrow v)
trust smallvec_Point_get(borrow v, untracked, borrow)
trust smallvec_Point_get_unchecked(borrow, borrow v, untracked)
trust smallvec_Point_data(borrow v) -> borrow v
trust smallvec_Point_first(borrow v) -> borrow v
trust smallvec_Point_last(borrow v) -> borrow v
trust smallvec_Point_push(update v, borrow)
trust smallvec_Point_pop(borrow v, borrow)
trust smallvec_Point_insert(update v, untracked, borrow)
trust smallvec_Point_remove(borrow v, untracked, borrow)
trust smallvec_Point_extend(update v, borrow, untracked)
trust smallvec_Point_clear(borrow v)
trust smallvec_Point_free(clear v)
trust smallvec_Point_as_vec(out, borrow v) -> borrow v
