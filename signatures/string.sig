# <string.h>, <strings.h> and a few functions of <stdlib.h> that work on strings.
# `borrow` also fits memory that is not tracked, such as arrays.

trust memcpy(borrow dst, borrow, untracked) -> borrow dst
trust memmove(borrow dst, borrow, untracked) -> borrow dst
trust memset(borrow dst, untracked, untracked) -> borrow dst
trust memcmp(borrow, borrow, untracked) readonly
trust memchr(borrow s, untracked, untracked) -> borrow s readonly
trust strlen(borrow) readonly
trust strcmp(borrow, borrow) readonly
trust strncmp(borrow, borrow, untracked) readonly
trust strcpy(borrow dst, borrow) -> borrow dst
trust strncpy(borrow dst, borrow, untracked) -> borrow dst
trust strcat(borrow dst, borrow) -> borrow dst
trust strncat(borrow dst, borrow, untracked) -> borrow dst
trust strchr(borrow s, untracked) -> borrow s readonly
trust strrchr(borrow s, untracked) -> borrow s readonly
trust strstr(borrow s, borrow) -> borrow s readonly
trust strspn(borrow, borrow) readonly
trust strcspn(borrow, borrow) readonly
trust strdup(borrow) -> owned readonly
trust atoi(borrow) readonly
trust atol(borrow) readonly
trust atoll(borrow) readonly

# These store a pointer into the string in *end, so `end` borrows from `s`. The argument must be the address of a local
# variable, or NULL. The base must be 0 or 2 to 36, as C requires: some libraries store nothing if it is not.
trust strtol(borrow s, out end, untracked) -> borrow s
trust strtoul(borrow s, out end, untracked) -> borrow s
trust strtoll(borrow s, out end, untracked) -> borrow s
trust strtoull(borrow s, out end, untracked) -> borrow s
trust strtod(borrow s, out end) -> borrow s
trust strtof(borrow s, out end) -> borrow s
