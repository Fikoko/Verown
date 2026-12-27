/* A buffer that is a variable if it is small enough, and comes from malloc if not. */

#include <stdlib.h>
#include <string.h>
#include <stdio.h>

int plain(size_t n) {
    char buf[64];
    char *p = buf;
    if (n > sizeof buf) { p = malloc(n); if (!p) return -1; }
    memset(p, 0, n);
    int r = p[0];
    if (p != buf) free(p);
    return r;
}

int conditional(size_t n) {
    char buf[64];
    char *p = n > sizeof buf ? malloc(n) : buf;
    if (p == NULL) return -1;
    p[0] = 1;
    if (buf == p) return 0;
    free(p);
    return 0;
}

/* It is asked on each way out. */

int two_ways_out(size_t n) {
    char buf[64];
    char *p = buf;
    if (n > sizeof buf) { p = malloc(n); if (!p) return -1; }
    p[0] = (char) n;
    printf("%d\n", p[0]);
    if (p[0] == 0) {
        if (p != buf) free(p);
        return 1;
    }
    p[0] = 1;
    if (p != buf) free(p);
    return 0;
}

/* Two of them. */

int two_buffers(size_t n, size_t k) {
    char one[64], two[64];
    char *p = one, *q = two;
    if (n > 64) { p = malloc(n); if (!p) return -1; }
    if (k > 64) {
        q = malloc(k);
        if (!q) { if (p != one) free(p); return -1; }
    }
    p[0] = 0;
    q[0] = 0;
    if (p != one) free(p);
    if (q != two) free(q);
    return 0;
}

/* It grows. */

int growing(int n) {
    int first[4];
    int *data = first;
    int cap = 4, len = 0;
    for (int i = 0; i < n; i++) {
        if (len == cap) {
            int *more = malloc(2 * cap * sizeof(int));
            if (!more) { if (data != first) free(data); return -1; }
            memcpy(more, data, len * sizeof(int));
            if (data != first) free(data);
            data = more;
            cap = 2 * cap;
        }
        data[len] = i;
        len++;
    }
    int sum = 0;
    for (int i = 0; i < len; i++) sum += data[i];
    if (data != first) free(data);
    return sum;
}

/* One variable, and one that is global. */

struct node { int n; struct node *next; };

int one_node(int local) {
    struct node here;
    struct node *x = &here;
    if (!local) { x = malloc(sizeof *x); if (!x) return -1; }
    x->n = 1;
    x->next = NULL;
    if (x != &here) free(x);
    return 0;
}

static char shared[128];

int global_buffer(size_t n) {
    char *p = shared;
    if (n > sizeof shared) { p = malloc(n); if (!p) return -1; }
    p[0] = 0;
    if (p != shared) free(p);
    return 0;
}

/* Given to another function. */

static void release(char *p) { free(p); }

int by_a_function(size_t n) {
    char buf[64];
    char *p = buf;
    if (n > sizeof buf) { p = malloc(n); if (!p) return -1; }
    p[0] = 0;
    if (p != buf) release(p);
    return 0;
}

/* Not right: it is only released if there is nothing to release. */

int wrong_way(size_t n) {
    char buf[64];
    char *p = buf;
    if (n > sizeof buf) { p = malloc(n); if (!p) return -1; }
    p[0] = 0;
    if (p == buf) return 0;
    return 1;
}

/* Not right: it is compared with another variable. */

int other_buffer(size_t n) {
    char buf[64], other[64];
    char *p = buf;
    if (n > sizeof buf) { p = malloc(n); if (!p) return -1; }
    p[0] = 0;
    other[0] = 0;
    if (p == other) free(p);
    return other[0];
}

/* Not right: forgotten on one of the ways out. */

int one_way_out(size_t n) {
    char buf[64];
    char *p = buf;
    if (n > sizeof buf) { p = malloc(n); if (!p) return -1; }
    p[0] = (char) n;
    if (p[0] == 0) return 1;
    if (p != buf) free(p);
    return 0;
}

/* Not right: used after it. */

int used_later(size_t n) {
    char buf[64];
    char *p = buf;
    if (n > sizeof buf) { p = malloc(n); if (!p) return -1; }
    p[0] = 0;
    if (p != buf) free(p);
    return p[0];
}

/* Not right: p does not say any more whether there is something to release. */

int moved_on(size_t n) {
    char buf[64];
    char *p = buf;
    if (n > sizeof buf) { p = malloc(n); if (!p) return -1; }
    p[0] = 0;
    p = buf;
    if (p != buf) free(p);
    return 0;
}

int main(void) {
    return plain(3) + plain(100) + conditional(3) + conditional(100) + two_ways_out(3) + two_ways_out(256) + two_buffers(3, 100) + two_buffers(100, 3)
        + growing(20) + one_node(0) + one_node(1) + global_buffer(3) + global_buffer(200) + by_a_function(3) + by_a_function(100) < 0;
}
