# The functions of copies.c. A structure that is passed as a whole is read, so its parameter is borrowed.
trust vec_with(out, untracked) -> owned
trust vec_push(borrow v, borrow s)
trust vec_pop(borrow, borrow v)
trust shape_moved(borrow, borrow s, borrow by)
trust vec_free(clear v)
trust ignores(untracked)
trust bad_keep(borrow l)
trust bad_put(borrow to, borrow l)
trust bad_put_union(borrow to, borrow t)
trust bad_put_cast(borrow to, borrow l)
trust bad_hide_array(borrow s, borrow v)
# This one is checked, not trusted.
claim sum(borrow s, borrow p)
