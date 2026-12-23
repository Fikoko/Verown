# Canon-C's ownership wrappers for Widget. CheckBodies.v proves that they keep no
# copies of the pointers they get. That the signatures are right is still trusted.
# CompCert gives a function that returns a structure an extra first parameter: `out`.

trust owned_Widget_wrap(out, move w) -> move w
trust owned_Widget_unwrap(move o) -> move o
trust owned_Widget_borrow(borrow o) -> borrow o
trust owned_Widget_drop(drop o, untracked free_fn)
trust borrowed_Widget_from(out, borrow w) -> borrow w
trust borrowed_Widget_get(borrow b) -> borrow b

# Checked against their bodies.

claim mem_alloc(untracked size) -> owned
claim mem_free(drop)
