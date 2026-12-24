# For filling.c. All signatures are right about ownership.

trust vec_with(out, untracked) -> owned
trust vec_two(out, untracked) -> owned
trust vec_reserve(update v, untracked)
trust vec_free(clear v)
trust bad_global(out, untracked) -> owned
trust bad_grow(update v, untracked)
trust bad_number(out, untracked) -> owned
trust bad_nested(out, untracked) -> owned
