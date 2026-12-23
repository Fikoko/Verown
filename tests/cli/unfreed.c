/* Resources that are never released. All of these functions are accepted, since a leak is not
   a violation. In ok_ functions the tool finds no leak, in bad_ ones it does. */

#include <stdlib.h>

struct box { int value; };
struct owner { struct box *ptr; int size; };

/* Trusted. `keep` takes the box for good; `wrap` and `unwrap` pass it on. */
void keep(struct box *b);
struct owner wrap(struct box *b);
struct box *unwrap(struct owner *o);
void discard(struct owner *o);

/* ---- Functions with a claim ---- */

struct box *box_new(int value)
{
    struct box *b = malloc(sizeof(struct box));
    if (!b) return NULL;
    b->value = value;
    return b;
}

void box_free(struct box *b) { free(b); }
struct box *box_same(struct box *b) { return b; }

/* Fits its claim, as the ledger sees it, but does not always release what it takes. */
void box_free_some(struct box *b) { if (b->value > 0) free(b); }

/* Takes the box, and forgets it. */
int box_take(struct box *b) { return b->value; }

/* ---- No leaks ---- */

int ok_null_test(void)
{
    struct box *p = malloc(sizeof(struct box));
    if (p == NULL) return 1;
    free(p);
    return 0;
}

int ok_other_tests(void)
{
    struct box *p = malloc(sizeof(struct box)), *q;
    if (p) { free(p); }
    q = malloc(sizeof(struct box));
    if (NULL != q) { q->value = 1; free(q); }
    return 0;
}

int ok_two(void)
{
    struct box *p = box_new(1), *q;
    if (p == NULL) return 1;
    q = box_new(2);
    if (q == NULL) { box_free(p); return 1; }
    box_free(q);
    box_free(p);
    return 0;
}

int ok_loop(void)
{
    int sum = 0;
    for (int i = 0; i < 10; i++) {
        struct box *p = box_new(i);
        if (p == NULL) break;
        sum += p->value;
        if (i == 5) { box_free(p); continue; }
        free(box_same(p));
    }
    return sum;
}

int ok_held_across_loop(void)
{
    struct box *p = box_new(0);
    if (p == NULL) return 1;
    while (p->value < 10) p->value++;
    box_free(p);
    return 0;
}

int ok_structure(void)
{
    struct owner o = wrap(box_new(1));
    struct box *p = unwrap(&o);
    if (p == NULL) return 1;
    o = wrap(p);
    o.size = 3;
    discard(&o);
    return 0;
}

int ok_kept(void) { keep(box_new(1)); return 0; }

/* ---- Leaks ---- */

int bad_forgotten(void) { struct box *p = box_new(1); if (p) p->value = 2; return 0; }
int bad_ignored(void) { malloc(16); return 0; }
int bad_early_return(void)
{
    struct box *p = box_new(1), *q;
    if (p == NULL) return 1;
    q = box_new(2);
    if (q == NULL) return 1;                    /* p */
    box_free(q);
    box_free(p);
    return 0;
}
int bad_either(void)
{
    struct box *p = box_new(1), *q = box_new(2);
    if (p == NULL || q == NULL) return 1;       /* the other one */
    box_free(p);
    box_free(q);
    return 0;
}
int bad_overwritten(void)
{
    struct owner o = wrap(box_new(1));
    o = wrap(box_new(2));                       /* the first box */
    discard(&o);
    return 0;
}
int bad_in_loop(void)
{
    for (int i = 0; i < 3; i++) {
        struct box *p = box_new(i);             /* the one before is lost */
        if (p != NULL) p->value++;
    }
    return 0;
}
int bad_one_branch(void)
{
    struct box *p = box_new(1);
    if (p == NULL) return 1;
    if (p->value) return 0;
    free(p);
    return 0;
}
int bad_break(void)
{
    for (;;) {
        struct box *p = box_new(1);
        if (p == NULL) continue;
        if (p->value) break;
        free(p);
    }
    return 0;
}
int bad_unwrapped(void)
{
    struct owner o = wrap(box_new(1));
    struct box *p = unwrap(&o);
    return p != NULL;
}

int main(void) { return 0; }
