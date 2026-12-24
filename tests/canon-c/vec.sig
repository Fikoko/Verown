# Canon-C's vec: what each function does with the memory that the container owns.
# The capacity never changes, so a pointer to an element stays good until vec_int_free.
# An empty container owns its (missing) buffer as well, and has to be released.

trust vec_int_alloc(out, untracked) -> owned
trust vec_int_len(borrow v)
trust vec_int_capacity(borrow v)
trust vec_int_remaining(borrow v)
trust vec_int_is_empty(borrow v)
trust vec_int_is_full(borrow v)
trust vec_int_get(borrow v, untracked, borrow)
trust vec_int_get_option(borrow, borrow v, untracked)
trust vec_int_get_unchecked(borrow v, untracked)
trust vec_int_at(borrow v, untracked) -> borrow v
trust vec_int_set(borrow v, untracked, untracked)
trust vec_int_first(borrow v) -> borrow v
trust vec_int_last(borrow v) -> borrow v
trust vec_int_data(borrow v) -> borrow v
trust vec_int_push(borrow, borrow v, untracked)
trust vec_int_try_push(borrow v, untracked)
trust vec_int_push_unchecked(borrow v, untracked)
trust vec_int_pop(borrow, borrow v, borrow)
trust vec_int_pop_option(borrow, borrow v)
trust vec_int_clear(borrow v)
trust vec_int_insert(borrow, borrow v, untracked, untracked)
trust vec_int_remove(borrow, borrow v, untracked, borrow)
trust vec_int_remove_option(borrow, borrow v, untracked)
trust vec_int_append_array(borrow, borrow v, borrow, untracked)
trust vec_int_extend(borrow, borrow v, borrow, untracked)
trust vec_int_fill(borrow v, untracked, untracked)
trust vec_int_extend_from_range(borrow, borrow v, untracked)
trust vec_int_free(clear v)
trust vec_Point_alloc(out, untracked) -> owned
trust vec_Point_len(borrow v)
trust vec_Point_capacity(borrow v)
trust vec_Point_remaining(borrow v)
trust vec_Point_is_empty(borrow v)
trust vec_Point_is_full(borrow v)
trust vec_Point_get(borrow v, untracked, borrow)
trust vec_Point_get_option(borrow, borrow v, untracked)
trust vec_Point_get_unchecked(borrow, borrow v, untracked)
trust vec_Point_at(borrow v, untracked) -> borrow v
trust vec_Point_set(borrow v, untracked, untracked)
trust vec_Point_first(borrow v) -> borrow v
trust vec_Point_last(borrow v) -> borrow v
trust vec_Point_data(borrow v) -> borrow v
trust vec_Point_push(borrow, borrow v, untracked)
trust vec_Point_try_push(borrow v, untracked)
trust vec_Point_push_unchecked(borrow v, untracked)
trust vec_Point_pop(borrow, borrow v, borrow)
trust vec_Point_pop_option(borrow, borrow v)
trust vec_Point_clear(borrow v)
trust vec_Point_insert(borrow, borrow v, untracked, untracked)
trust vec_Point_remove(borrow, borrow v, untracked, borrow)
trust vec_Point_remove_option(borrow, borrow v, untracked)
trust vec_Point_append_array(borrow, borrow v, borrow, untracked)
trust vec_Point_extend(borrow, borrow v, borrow, untracked)
trust vec_Point_fill(borrow v, untracked, untracked)
trust vec_Point_extend_from_range(borrow, borrow v, untracked)
trust vec_Point_free(clear v)
