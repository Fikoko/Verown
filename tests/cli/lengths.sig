# The functions of lengths.c.
trust vec_len(borrow v)
trust vec_left(borrow v)
trust counted_len(borrow c)
trust vec_with(out, untracked) -> owned
trust vec_len_of(borrow v)
trust vec_len_of_copy(borrow v)
trust range_size(untracked)
trust vec_set_len(borrow v, untracked)
trust vec_free(clear v)
trust bad_len_pointer(borrow v)
trust undefined_sum(borrow v)
trust bad_hide(borrow v)
trust bad_hide_cast(borrow v)
trust bad_hide_call(borrow v)
trust bad_hide_result(out, borrow v) -> owned
trust bad_read_cast(borrow v)
trust bad_read_struct(borrow v)
trust bad_read_union(borrow v)
