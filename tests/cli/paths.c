/* Functions with so many paths that checking each one would take forever.
   The branches have to be joined, without missing what differs between them. See verdicts.sh. */

#include <stdlib.h>

static int failures;

#define EXPECT(c) do { if (!(c)) failures++; } while (0)
#define TEN(x) x x x x x x x x x x

/* 2^40 paths. */
int ok_many_tests(void)
{
    int *p = malloc(sizeof *p);
    if (p == NULL) return 1;
    *p = 1;
    TEN(EXPECT(*p == 1); EXPECT(*p != 2 && *p != 3);)
    free(p);
    return failures;
}

int bad_after_many_tests(void)
{
    int *p = malloc(sizeof *p);
    if (p == NULL) return 1;
    *p = 1;
    TEN(EXPECT(*p == 1); EXPECT(*p != 2 && *p != 3);)
    free(p);
    return *p;
}

/* The mistake is on one path only. */
int bad_one_branch(void)
{
    int *p = malloc(sizeof *p);
    if (p == NULL) return 1;
    *p = 1;
    TEN(EXPECT(*p == 1);)
    if (failures == 7) free(p);
    TEN(EXPECT(failures != 1);)
    free(p);
    return 0;
}

int bad_other_branch(void)
{
    int *p = malloc(sizeof *p);
    if (p == NULL) return 1;
    TEN(EXPECT(failures != 1);)
    if (failures == 7) failures = 0; else free(p);
    TEN(EXPECT(failures != 1);)
    free(p);
    return 0;
}

int bad_leak_in_one_branch(void)
{
    int *p = malloc(sizeof *p);
    if (p == NULL) return 1;
    TEN(EXPECT(failures != 1);)
    if (failures != 7) free(p);
    TEN(EXPECT(failures != 1);)
    return 0;
}

/* The branches give `p` different resources, but what follows is right for both. */
int ok_same_in_both(void)
{
    int i, *p;
    if (failures) p = malloc(4); else p = malloc(8);
    TEN(EXPECT(failures != 1);)
    free(p);
    for (i = 0; i < 3; i++) { if (i == 1) p = malloc(4); else p = malloc(8); free(p); }
    return 0;
}

/* `p` is NULL after the first `if`, or released: either way there is nothing left to do. */
int ok_different(void)
{
    int *p = NULL, *q = malloc(4);
    if (failures) p = malloc(4);
    TEN(EXPECT(failures != 1);)
    if (p != NULL) free(p);
    TEN(EXPECT(failures != 1);)
    if (q != NULL) free(q);
    return 0;
}

/* Which one `p` borrows from depends on the path. */
int bad_borrow_of_released(void)
{
    int *a = malloc(4), *b = malloc(4), *p;
    if (a == NULL || b == NULL) abort();
    if (failures) p = a; else p = b;
    TEN(EXPECT(failures != 1);)
    free(a);
    failures = p == NULL ? 0 : *p;
    free(b);
    return 0;
}

/* Loops with several exits, one after another. */
int ok_exits(void)
{
    int i, *p = malloc(sizeof *p);
    if (p == NULL) return 1;
    *p = 1;
    TEN(for (i = 0; i < 9; i++) { if (*p == i) break; if (i > *p + 3) break; EXPECT(*p); })
    free(p);
    return 0;
}

int bad_exit(void)
{
    int i, *p = malloc(sizeof *p);
    if (p == NULL) return 1;
    *p = 1;
    for (i = 0; i < 9; i++) { if (i == 5) { free(p); break; } if (i > 7) break; }
    TEN(for (i = 0; i < 9; i++) { if (failures == i) break; if (i > 7) break; })
    free(p);
    return 0;
}

/* Conditions inside others. */
int ok_nested(void)
{
    int n = failures, *p = malloc(sizeof *p);
    if (p == NULL) return 1;
    if (n > 1) { if (n > 2) { if (n > 3) { if (n > 4) { if (n > 5) { if (n > 6) { if (n > 7) { if (n > 8)
        *p = 1; else *p = 2; } else *p = 3; } else *p = 4; } else *p = 5; } else *p = 6; } else *p = 7; }
        else *p = 8; } else *p = 9;
    if (n == 1) *p = 1; else if (n == 2) *p = 2; else if (n == 3) *p = 3; else if (n == 4) *p = 4;
    else if (n == 5) *p = 5; else if (n == 6) *p = 6; else if (n == 7) *p = 7; else if (n == 8) *p = 8;
    else if (n == 9) *p = 9; else if (n == 10) *p = 10; else if (n == 11) *p = 11; else *p = 12;
    free(p);
    return 0;
}

/* A long chain, where all branches but one return. */
int ok_chain(void)
{
    int n = failures, *p = malloc(sizeof *p);
    if (p == NULL) return 1;
    if (n == 0) { free(p); return 0; }
    else if (n == 1) { free(p); return 1; }
    else if (n == 2) { free(p); return 2; }
    else if (n == 3) { free(p); return 3; }
    else if (n == 4) { free(p); return 4; }
    else if (n == 5) { free(p); return 5; }
    else if (n == 6) { free(p); return 6; }
    else if (n == 7) { free(p); return 7; }
    else if (n == 8) { free(p); return 8; }
    else if (n == 9) { free(p); return 9; }
    else if (n == 10) { free(p); return 10; }
    else if (n == 11) { free(p); return 11; }
    else if (n == 12) { free(p); return 12; }
    else if (n == 13) { free(p); return 13; }
    else if (n == 14) { free(p); return 14; }
    else if (n == 15) { free(p); return 15; }
    else if (n == 16) { free(p); return 16; }
    else if (n == 17) { free(p); return 17; }
    else if (n == 18) { free(p); return 18; }
    else if (n == 19) { free(p); return 19; }
    else if (n == 20) { free(p); return 20; }
    else if (n == 21) { free(p); return 21; }
    else if (n == 22) { free(p); return 22; }
    else if (n == 23) { free(p); return 23; }
    else if (n == 24) { free(p); return 24; }
    else if (n == 25) { free(p); return 25; }
    else *p = 1;
    free(p);
    return 0;
}

int bad_chain(void)
{
    int n = failures, *p = malloc(sizeof *p);
    if (p == NULL) return 1;
    if (n == 0) { free(p); return 0; }
    else if (n == 1) { free(p); return 1; }
    else if (n == 2) { free(p); return 2; }
    else if (n == 3) { free(p); return 3; }
    else if (n == 4) { free(p); return 4; }
    else if (n == 5) { free(p); return 5; }
    else if (n == 6) { free(p); return 6; }
    else if (n == 7) { free(p); return 7; }
    else if (n == 8) { free(p); return 8; }
    else if (n == 9) { free(p); return 9; }
    else if (n == 10) { free(p); return 10; }
    else if (n == 11) { free(p); return 11; }
    else if (n == 12) { free(p); return 12; }
    else if (n == 13) { free(p); return 13; }
    else if (n == 14) { free(p); return 14; }
    else if (n == 15) { free(p); return 15; }
    else if (n == 16) { free(p); return 16; }
    else if (n == 17) { free(p); return 17; }
    else if (n == 18) { free(p); return 18; }
    else if (n == 19) { free(p); return 19; }
    else if (n == 20) free(p);
    else if (n == 21) { free(p); return 21; }
    else if (n == 22) { free(p); return 22; }
    else if (n == 23) { free(p); return 23; }
    else if (n == 24) { free(p); return 24; }
    else if (n == 25) { free(p); return 25; }
    else *p = 1;
    free(p);
    return 0;
}

int main(void) { return 0; }
