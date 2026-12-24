/* `goto`. Each function is an entry point: ok_* are accepted, bad_* are rejected or leak. */
#include <stdlib.h>

/* The usual clean-up: each failure releases what is there so far. */
int ok_stages(void)
{
    int r = 1;
    int *a = malloc(sizeof *a);
    if (!a) goto out;
    int *b = malloc(sizeof *b);
    if (!b) goto free_a;
    *a = 1; *b = 2;
    r = *a + *b;
    free(b);
free_a:
    free(a);
out:
    return r;
}

int ok_out_of_loops(void)
{
    int n = 0;
    int *p = malloc(sizeof *p);
    if (!p) return 1;
    *p = 3;
    for (int i = 0; i < 9; i++)
        for (int j = 0; j < 9; j++) {
            n += *p;
            if (n > 20) goto done;
        }
    n = 0;
done:
    free(p);
    return n;
}

int ok_out_of_switch(void)
{
    int *p = malloc(sizeof *p);
    if (!p) return 1;
    *p = 1;
    switch (*p) {
    case 1: goto end;
    case 2: *p = 3; break;
    default: *p = 4;
    }
    *p = 5;
end:
    free(p);
    return 0;
}

/* The label is in one way of an `if`, and the code after the `if` runs too. */
int ok_into_if(void)
{
    int *p = malloc(sizeof *p);
    if (!p) return 1;
    *p = 1;
    if (*p > 0) goto inside;
    if (*p < -5) {
        *p = 2;
inside:
        *p = 3;
    }
    free(p);
    return 0;
}

static void clear(int *p)
{
    if (!p) goto end;
    *p = 0;
end:;
}

int ok_no_value(void) { int x = 1; clear(&x); return x; }

/* After the jump, `p` is released again. */
int bad_twice(void)
{
    int *p = malloc(sizeof *p);
    if (!p) return 1;
    *p = 1;
    if (*p > 0) { free(p); goto out; }
    *p = 2;
out:
    free(p);
    return 0;
}

int bad_use(void)
{
    int *p = malloc(sizeof *p);
    if (!p) return 1;
    *p = 1;
    int r = *p;
    free(p);
    if (r > 0) goto read;
    return 0;
read:
    r = *p;
    return r;
}

int bad_leak(void)
{
    int *p = malloc(sizeof *p);
    if (!p) return 1;
    *p = 1;
    if (*p > 0) goto out;
    free(p);
out:
    return 0;
}

/* Not supported: back to an earlier label, and a label in a loop. */
int bad_again(void)
{
    int n = 0;
again:
    n++;
    if (n < 5) goto again;
    return n;
}

int bad_next(void)
{
    int n = 0;
    for (int i = 0; i < 5; i++) {
        if (i == 3) goto next;
        n++;
next:;
    }
    return n;
}

int main(void) { return 0; }
