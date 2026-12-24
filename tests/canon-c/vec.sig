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
trust vec_int_get_option(untracked, borrow v, untracked)
trust vec_int_get_unchecked(borrow v, untracked)
trust vec_int_at(borrow v, untracked) -> borrow v
trust vec_int_set(borrow v, untracked, untracked)
trust vec_int_first(borrow v) -> borrow v
trust vec_int_last(borrow v) -> borrow v
trust vec_int_data(borrow v) -> borrow v
trust vec_int_push(untracked, borrow v, untracked)
trust vec_int_try_push(borrow v, untracked)
trust vec_int_push_unchecked(borrow v, untracked)
trust vec_int_pop(untracked, borrow v, borrow)
trust vec_int_pop_option(untracked, borrow v)
trust vec_int_clear(borrow v)
trust vec_int_insert(untracked, borrow v, untracked, untracked)
trust vec_int_remove(untracked, borrow v, untracked, borrow)
trust vec_int_remove_option(untracked, borrow v, untracked)
trust vec_int_append_array(untracked, borrow v, borrow, untracked)
trust vec_int_extend(untracked, borrow v, borrow, untracked)
trust vec_int_fill(borrow v, untracked, untracked)
trust vec_int_extend_from_range(untracked, borrow v, untracked)
trust vec_int_free(clear v)
trust vec_Point_alloc(out, untracked) -> owned
trust vec_Point_len(borrow v)
trust vec_Point_capacity(borrow v)
trust vec_Point_remaining(borrow v)
trust vec_Point_is_empty(borrow v)
trust vec_Point_is_full(borrow v)
trust vec_Point_get(borrow v, untracked, borrow)
trust vec_Point_get_option(untracked, borrow v, untracked)
trust vec_Point_get_unchecked(untracked, borrow v, untracked)
trust vec_Point_at(borrow v, untracked) -> borrow v
trust vec_Point_set(borrow v, untracked, untracked)
trust vec_Point_first(borrow v) -> borrow v
trust vec_Point_last(borrow v) -> borrow v
trust vec_Point_data(borrow v) -> borrow v
trust vec_Point_push(untracked, borrow v, untracked)
trust vec_Point_try_push(borrow v, untracked)
trust vec_Point_push_unchecked(borrow v, untracked)
trust vec_Point_pop(untracked, borrow v, borrow)
trust vec_Point_pop_option(untracked, borrow v)
trust vec_Point_clear(borrow v)
trust vec_Point_insert(untracked, borrow v, untracked, untracked)
trust vec_Point_remove(untracked, borrow v, untracked, borrow)
trust vec_Point_remove_option(untracked, borrow v, untracked)
trust vec_Point_append_array(untracked, borrow v, borrow, untracked)
trust vec_Point_extend(untracked, borrow v, borrow, untracked)
trust vec_Point_fill(borrow v, untracked, untracked)
trust vec_Point_extend_from_range(untracked, borrow v, untracked)
trust vec_Point_free(clear v)
