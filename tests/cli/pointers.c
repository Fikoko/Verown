/* Calls through function pointers. Any function with the same type may be the one that is
   called, so all of them must have claims. See verdicts.sh. */

#include <stdlib.h>

struct node { int value; };

/* ---- Functions that own nothing ---- */

static int twice(int x) { return 2 * x; }
static int next(int x) { return x + 1; }
static int apply(int (*f)(int), int x) { return f(x) + (*f)(x); }
int ok_apply(void) { return apply(twice, 1) + apply(next, 1); }

/* No function has this type, so CompCert gives no meaning to such a call. */
static int never(int (*f)(int, int, int)) { return f == NULL ? 0 : f(1, 2, 3); }
int ok_never(void) { return never(NULL); }

/* ---- Borrowing ---- */

static int value(struct node *n) { return n->value; }
static int is_big(struct node *n) { return n->value > 100; }
static int ask(struct node *n, int (*f)(struct node *)) { return f(n); }

int ok_borrow(void)
{
    struct node *n = malloc(sizeof *n);
    int r;
    if (n == NULL) return 1;
    n->value = 1;
    r = ask(n, value) + ask(n, is_big);
    free(n);
    return r;
}

int bad_ask_after_free(void)
{
    struct node *n = malloc(sizeof *n);
    if (n == NULL) return 1;
    n->value = 1;
    free(n);
    return ask(n, value);
}

/* ---- Making and releasing, through a table of functions ---- */

struct ops { struct node *(*make)(int); void (*discard)(struct node *); };

static struct node *make(int value)
{
    struct node *n = malloc(sizeof *n);
    if (n != NULL) n->value = value;
    return n;
}
static void discard(struct node *n) { free(n); }
static const struct ops ops = { make, discard };

int ok_table(void)
{
    struct node *n = ops.make(1);
    ops.discard(n);
    return 0;
}

int bad_discard_twice(void)
{
    struct node *n = ops.make(1);
    ops.discard(n);
    ops.discard(n);
    return 0;
}

int bad_use_after_discard(void)
{
    struct node *n = ops.make(1);
    if (n == NULL) return 1;
    ops.discard(n);
    return n->value;
}

int bad_forgotten(void)
{
    struct node *n = ops.make(1);
    return n == NULL;
}

/* Nothing is known about who owns this one. */
static struct node *global;
int bad_discard_global(void) { ops.discard(global); return 0; }

/* ---- Two functions of one type that do different things ---- */

static int finish(struct node *n, long how) { free(n); return (int) how; }
static int look(struct node *n, long how) { return n->value + (int) how; }

static int use_twice(struct node *n, int (*f)(struct node *, long)) { return f(n, 1) + n->value; }
int bad_different(void)
{
    struct node *n = make(1);
    int r;
    if (n == NULL) return 1;
    r = use_twice(n, look);
    free(n);
    return r + finish(NULL, 0);
}

/* ---- Functions without a claim ---- */

/* `free` is only trusted, and it could release something here that nobody sees. */
int bad_free_by_pointer(void)
{
    void (*f)(void *) = free;
    int *p = malloc(4);
    f(p);
    f(p);
    return 0;
}

int main(void) { return 0; }
