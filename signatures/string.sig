# <string.h>, <strings.h> and a few functions of <stdlib.h> that work on strings.
# `borrow` also fits memory that is not tracked, such as arrays.
# strtol and its relatives are missing: they store a pointer to the string in *end.

trust memcpy(borrow dst, borrow, untracked) -> borrow dst
trust memmove(borrow dst, borrow, untracked) -> borrow dst
trust memset(borrow dst, untracked, untracked) -> borrow dst
trust memcmp(borrow, borrow, untracked)
trust memchr(borrow s, untracked, untracked) -> borrow s
trust strlen(borrow)
trust strcmp(borrow, borrow)
trust strncmp(borrow, borrow, untracked)
trust strcpy(borrow dst, borrow) -> borrow dst
trust strncpy(borrow dst, borrow, untracked) -> borrow dst
trust strcat(borrow dst, borrow) -> borrow dst
trust strncat(borrow dst, borrow, untracked) -> borrow dst
trust strchr(borrow s, untracked) -> borrow s
trust strrchr(borrow s, untracked) -> borrow s
trust strstr(borrow s, borrow) -> borrow s
trust strspn(borrow, borrow)
trust strcspn(borrow, borrow)
trust strdup(borrow) -> owned
trust atoi(borrow)
trust atol(borrow)
trust atoll(borrow)
