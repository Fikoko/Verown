# <time.h>. `borrow` also fits variables that are not tracked, as in `clock_gettime(CLOCK_MONOTONIC, &t)`.
# gmtime, localtime, asctime and ctime return memory of the library, which nobody releases.

trust time(borrow)
trust clock() readonly
trust difftime(untracked, untracked) readonly
trust mktime(borrow)
trust timespec_get(borrow, untracked)
trust strftime(borrow, untracked, borrow, borrow)
trust gmtime(borrow)
trust localtime(borrow)
trust asctime(borrow)
trust ctime(borrow)

# POSIX
trust gmtime_r(borrow, borrow result) -> borrow result
trust localtime_r(borrow, borrow result) -> borrow result
trust clock_gettime(untracked, borrow)
trust clock_getres(untracked, borrow)
trust nanosleep(borrow, borrow)
