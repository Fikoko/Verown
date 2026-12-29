# The C standard library. calloc and free say nothing about NULL: it is never tracked.
# realloc releases its argument or gives it back. Your own functions may call it if they keep the result in a variable.

trust malloc(untracked) -> owned
trust calloc(untracked, untracked) -> owned
trust free(drop)
trust realloc(drop p, untracked) -> move p
