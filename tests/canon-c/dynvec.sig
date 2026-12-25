# Canon-C's dynvec: what each function does with the memory that the container owns.
# `update`: the buffer may move, so pointers to elements are not good any more.
# An empty container owns its (missing) buffer as well, and has to be released.
# `overlap`: the source may be part of the container that grows (VERIFY-053 C2).

trust dynvec_int_init(out) -> owned
trust dynvec_int_with_capacity(out, untracked) -> owned
trust dynvec_int_len(borrow v)
trust dynvec_int_capacity(borrow v)
trust dynvec_int_is_empty(borrow v)
trust dynvec_int_get(borrow v, untracked, borrow)
trust dynvec_int_get_unchecked(borrow v, untracked)
trust dynvec_int_set(borrow v, untracked, untracked)
trust dynvec_int_data(borrow v) -> borrow v
trust dynvec_int_first(borrow v) -> borrow v
trust dynvec_int_last(borrow v) -> borrow v
trust dynvec_int_push(update v, untracked)
trust dynvec_int_pop(borrow v, borrow)
trust dynvec_int_insert(update v, untracked, untracked)
trust dynvec_int_remove(borrow v, untracked, borrow)
trust dynvec_int_clear(borrow v)
trust dynvec_int_extend(update v, overlap, untracked)
trust dynvec_int_reserve(update v, untracked)
trust dynvec_int_shrink_to_fit(update v)
trust dynvec_int_free(clear v)
trust dynvec_Point_init(out) -> owned
trust dynvec_Point_with_capacity(out, untracked) -> owned
trust dynvec_Point_len(borrow v)
trust dynvec_Point_capacity(borrow v)
trust dynvec_Point_is_empty(borrow v)
trust dynvec_Point_get(borrow v, untracked, borrow)
trust dynvec_Point_get_unchecked(borrow, borrow v, untracked)
trust dynvec_Point_set(borrow v, untracked, borrow)
trust dynvec_Point_data(borrow v) -> borrow v
trust dynvec_Point_first(borrow v) -> borrow v
trust dynvec_Point_last(borrow v) -> borrow v
trust dynvec_Point_push(update v, borrow)
trust dynvec_Point_pop(borrow v, borrow)
trust dynvec_Point_insert(update v, untracked, borrow)
trust dynvec_Point_remove(borrow v, untracked, borrow)
trust dynvec_Point_clear(borrow v)
trust dynvec_Point_extend(update v, overlap, untracked)
trust dynvec_Point_reserve(update v, untracked)
trust dynvec_Point_shrink_to_fit(update v)
trust dynvec_Point_free(clear v)
