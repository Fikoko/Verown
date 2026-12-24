# <stdarg.h>, as CompCert compiles it. The arguments after the last named one must not be tracked pointers.
# In a file of its own, because clightgen declares this function in every program.

trust __builtin_va_start(untracked)
