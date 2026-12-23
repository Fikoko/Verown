# The C standard library. calloc and free say nothing about NULL: it is never tracked.
# realloc is missing: whether it releases its argument depends on its result.

trust malloc(untracked) -> owned
trust calloc(untracked, untracked) -> owned
trust free(drop)
