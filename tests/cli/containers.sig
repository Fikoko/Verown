# The functions of containers.c.
trust vec_empty(out) -> owned
trust vec_four(out) -> owned
trust vec_at(borrow v, untracked) -> borrow v
trust vec_get(borrow v, untracked, borrow)
trust vec_push(borrow v, untracked)
trust vec_fill(borrow v, untracked)
trust vec_free(clear v)
trust vec_reset(clear v)
trust bad_free_forgets(clear v)
trust bad_free_sometimes(clear v)
trust bad_free_loop(clear v)
trust bad_free_next(clear v)
trust bad_free_padded(clear v)
trust bad_get_keeps(borrow v)
trust bad_get_frees(borrow v)
trust bad_free_reads(clear v)
