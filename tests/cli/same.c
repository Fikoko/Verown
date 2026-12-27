/* Conditions that compare pointers, and are tested again. */

#include <stdlib.h>
#include <stdio.h>
#include <string.h>

struct pair { char *a; char *b; int n; };

/* The same comparison twice. */

int same_twice(char *p, char *q) {
    char *t = NULL;
    if (p == q) { t = malloc(8); if (!t) return -1; }
    if (p == q) free(t);
    return 0;
}

/* The opposite one. */

int opposite(char *p, char *q) {
    char *t = NULL;
    if (p != q) { t = malloc(8); if (!t) return -1; }
    if (p == q) return 0;
    free(t);
    return 0;
}

/* A buffer on the stack, or memory from malloc if this is too small. */

int buffer(size_t n) {
    char buf[64];
    char *p = buf;
    char *mine = NULL;
    if (n > 64) { p = malloc(n); if (!p) return -1; mine = p; }
    p[0] = 0;
    printf("%d\n", p[0]);
    if (mine) free(mine);
    return 0;
}

/* Pointers in memory. */

int fields(struct pair *s) {
    char *t = NULL;
    if (s->a != s->b) { t = malloc(8); if (!t) return -1; }
    printf("%d\n", s->n);
    if (s->a != s->b) free(t);
    return 0;
}

/* Whether a position is before the end, with printf and malloc between. */

int position(const char *at, const char *end) {
    char *t = NULL;
    if (at < end) { t = malloc(8); if (!t) return -1; }
    char *u = malloc(4);
    printf("%d\n", u != NULL);
    if (u) u[0] = 1;
    if (at >= end) { free(u); return 0; }
    free(t);
    free(u);
    return 0;
}

/* In a longer condition. */

int both(char *p, char *q, int k) {
    char *t = NULL;
    if (p == q && k > 0) { t = malloc(8); if (!t) return -1; }
    if (p == q && k > 0) free(t);
    return 0;
}

/* An array. */

int array(char *p) {
    char buf[16];
    char *t = NULL;
    buf[0] = 0;
    if (p == buf) { t = malloc(8); if (!t) return -1; }
    if (p == buf) free(t);
    return buf[0];
}

/* Not right: the pointer is another one the second time. */

int changed(char *p, char *q) {
    char *t = NULL;
    if (p == q) { t = malloc(8); if (!t) return -1; }
    p++;
    if (p == q) free(t);
    return 0;
}

/* Not right: another field is compared. */

int other(struct pair *s, char *q) {
    char *t = NULL;
    if (s->a == q) { t = malloc(8); if (!t) return -1; }
    if (s->b == q) free(t);
    return 0;
}

/* Not right: it is released where it was not taken. */

int wrong_way(char *p, char *q) {
    char *t = malloc(8);
    if (!t) return -1;
    if (p == q) free(t);
    if (p == q) free(t);
    return 0;
}

/* Right, but not followed: memory is released in between. What the comparison says could change. */

int released(char *p, char *q) {
    char *t = NULL;
    if (p == q) { t = malloc(8); if (!t) return -1; }
    char *u = malloc(4);
    free(u);
    if (p == q) free(t);
    return 0;
}

/* The same with a function of the program in between: it could release something. */

static int length(const char *s) { int n = 0; while (s[n]) n++; return n; }

int function_between(char *p, char *q) {
    char *t = NULL;
    if (p == q) { t = malloc(8); if (!t) return -1; }
    printf("%d\n", length(p));
    if (p == q) free(t);
    return 0;
}

/* Right: the answer is in a variable. */

int remembered(char *p, char *q) {
    char *t = NULL;
    int equal = p == q;
    if (equal) { t = malloc(8); if (!t) return -1; }
    char *u = malloc(4);
    free(u);
    if (equal) free(t);
    return 0;
}

/* Right: a loop in between, and an element of an array of pointers. */

int in_array(char **names, int i, char *q) {
    char *t = NULL;
    if (names[i] == q) { t = malloc(8); if (!t) return -1; }
    for (int k = 0; k < 3; k++) printf("%d\n", k);
    if (names[i] != q) return 1;
    free(t);
    return 0;
}

/* Not right: the array can be changed. */

int array_changed(char **names, int i, int j, char *q) {
    char *t = NULL;
    if (names[i] == q) { t = malloc(8); if (!t) return -1; }
    names[j] = NULL;
    if (names[i] == q) free(t);
    return 0;
}

/* Not right: it is another comparison. */

int order(char *p, char *q) {
    char *t = NULL;
    if (p < q) { t = malloc(8); if (!t) return -1; }
    if (p <= q) free(t);
    return 0;
}
