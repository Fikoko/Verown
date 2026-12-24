# <stdarg.h>, as CompCert compiles it. The arguments after the last named one must not be tracked pointers.
# In a file of its own, because clightgen declares these functions in every program.

trust __builtin_va_start(untracked)
trust __builtin_va_copy(untracked, borrow)

# va_arg. What it returns is not tracked, like the arguments themselves. The last one is for structures.
trust __compcert_va_int32(borrow)
trust __compcert_va_int64(borrow)
trust __compcert_va_float64(borrow)
trust __compcert_va_composite(borrow, untracked)
