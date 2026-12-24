# The C standard library. calloc and free say nothing about NULL: it is never tracked.
# realloc releases its argument or gives it back. Only trusted functions may call it.

trust malloc(untracked) -> owned
trust calloc(untracked, untracked) -> owned
trust free(drop)
trust realloc(drop p, untracked) -> move p
