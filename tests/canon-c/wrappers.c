/* Uses of Canon-C's DEFINE_OWNED and DEFINE_BORROWED wrappers.
 *
 * Each function below is checked as if it were main. Its name says the verdict
 * expected of the checker: ok_ is accepted, bad_ is rejected. The headers are
 * Canon-C's own, unmodified. */

#define CANON_CONTRACT_IMPL
#include "core/memory.h"
#include "core/ownership.h"

typedef struct { int value; } Widget;

DEFINE_OWNED(Widget)
DEFINE_BORROWED(Widget)

static Widget *widget_new(void) { return (Widget *)mem_alloc(sizeof(Widget)); }
static void widget_free(Widget *w) { mem_free(w); }

/* ---- Accepted ---- */

int ok_wrap_borrow_drop(void)
{
    Widget *p = widget_new();
    if (p == NULL) { return 1; }
    p->value = 42;
    owned_Widget o = owned_Widget_wrap(p);
    const Widget *b = owned_Widget_borrow(&o);
    int v = b->value;
    owned_Widget_drop(&o, widget_free);
    return v;
}

int ok_wrap_unwrap_free(void)
{
    Widget *p = widget_new();
    owned_Widget o = owned_Widget_wrap(p);
    Widget *q = owned_Widget_unwrap(&o);
    widget_free(q);
    return 0;
}

int ok_borrowed_wrapper(void)
{
    Widget *p = widget_new();
    if (p == NULL) { return 1; }
    p->value = 7;
    borrowed_Widget b = borrowed_Widget_from(p);
    int v = borrowed_Widget_get(&b)->value;
    widget_free(p);
    return v;
}

int ok_write_in_loop(void)
{
    Widget *p = widget_new();
    if (p == NULL) { return 1; }
    for (int i = 0; i < 3; i++) { p->value = i; }
    widget_free(p);
    return 0;
}

/* A new widget on each iteration, with both ways out of the body. */
int ok_wrap_and_drop_in_loop(void)
{
    int sum = 0;
    for (int i = 0; i < 3; i++) {
        Widget *p = widget_new();
        if (p == NULL) { continue; }
        p->value = i;
        owned_Widget o = owned_Widget_wrap(p);
        sum += owned_Widget_borrow(&o)->value;
        owned_Widget_drop(&o, widget_free);
        if (sum > 100) { break; }
    }
    return sum;
}

/* ---- Rejected: ownership errors ---- */

int bad_write_after_wrap(void)
{
    Widget *p = widget_new();
    owned_Widget o = owned_Widget_wrap(p);
    p->value = 1;                               /* p was moved */
    owned_Widget_drop(&o, widget_free);
    return 0;
}

int bad_unwrap_twice(void)
{
    owned_Widget o = owned_Widget_wrap(widget_new());
    Widget *q = owned_Widget_unwrap(&o);
    Widget *r = owned_Widget_unwrap(&o);        /* o was moved */
    widget_free(q);
    widget_free(r);
    return 0;
}

int bad_drop_twice(void)
{
    owned_Widget o = owned_Widget_wrap(widget_new());
    owned_Widget_drop(&o, widget_free);
    owned_Widget_drop(&o, widget_free);         /* already dropped */
    return 0;
}

int bad_read_dead_borrow(void)
{
    owned_Widget o = owned_Widget_wrap(widget_new());
    const Widget *b = owned_Widget_borrow(&o);
    owned_Widget_drop(&o, widget_free);
    return b->value;                            /* its owner is gone */
}

int bad_dead_borrowed_wrapper(void)
{
    Widget *p = widget_new();
    borrowed_Widget b = borrowed_Widget_from(p);
    widget_free(p);
    return borrowed_Widget_get(&b)->value;      /* its owner is gone */
}

int bad_free_after_wrap_and_drop(void)
{
    Widget *p = widget_new();
    owned_Widget o = owned_Widget_wrap(p);
    owned_Widget_drop(&o, widget_free);
    widget_free(p);                             /* freed twice */
    return 0;
}

int bad_free_through_borrow(void)
{
    owned_Widget o = owned_Widget_wrap(widget_new());
    widget_free(owned_Widget_borrow(&o));       /* a borrow does not own */
    return 0;
}

/* The first iteration drops the widget, and the second one reads it. */
int bad_drop_in_loop(void)
{
    owned_Widget o = owned_Widget_wrap(widget_new());
    const Widget *b = owned_Widget_borrow(&o);
    int sum = 0;
    for (int i = 0; i < 3; i++) {
        sum += b->value;
        owned_Widget_drop(&o, widget_free);
    }
    return sum;
}

/* ---- Functions checked against a claim about them ---- */

/* Returns a new widget, or NULL. */
static Widget *widget_make(int value)
{
    Widget *w = widget_new();
    if (w == NULL) { return NULL; }
    w->value = value;
    return w;
}

/* Only reads its arguments, which may be the same widget. */
static int widget_sum(const Widget *a, const Widget *b) { return a->value + b->value; }

/* Returns a borrow: the pointer it was given. */
static const Widget *widget_same(const Widget *w) { return w; }

/* Takes the widget, and gives it back. */
static Widget *widget_bump(Widget *w) { w->value = w->value + 1; return w; }

/* Takes the widget, and releases it on every path. */
static void widget_consume(Widget *w)
{
    if (w->value > 10) { widget_free(w); return; }
    owned_Widget o = owned_Widget_wrap(w);
    owned_Widget_drop(&o, widget_free);
}

static int widget_countdown(const Widget *w, int n)
{
    if (n <= 0) { return w->value; }
    return widget_countdown(w, n - 1);
}

/* Releases the first widget, and then reads the second. */
static int widget_replace(Widget *old, const Widget *new)
{
    widget_free(old);
    return new->value;
}

/* These do not do what the tests claim. */
static int widget_peek(Widget *w) { int v = w->value; widget_free(w); return v; }
static Widget *widget_stale(Widget *w) { widget_free(w); return w; }

int ok_functions(void)
{
    int sum = 0;
    for (int i = 0; i < 3; i++) {
        Widget *p = widget_make(i);
        if (p == NULL) { return 1; }
        sum += widget_sum(p, p);
        Widget *q = widget_bump(p);
        const Widget *r = widget_same(q);
        sum += widget_countdown(r, 3);
        widget_consume(q);
    }
    return sum;
}

int ok_replace(void)
{
    Widget *p = widget_make(1);
    Widget *q = widget_make(2);
    if (p == NULL || q == NULL) { return 1; }
    int v = widget_replace(p, q);
    widget_free(q);
    return v;
}

int bad_use_after_consume(void)
{
    Widget *p = widget_make(1);
    if (p == NULL) { return 1; }
    widget_consume(p);
    return p->value;
}

int bad_dead_borrow_from_function(void)
{
    Widget *p = widget_make(1);
    if (p == NULL) { return 1; }
    const Widget *r = widget_same(p);
    widget_free(p);
    return r->value;
}

/* widget_replace is correct, but not when both arguments are the same. */
int bad_give_and_lend(void)
{
    Widget *p = widget_make(1);
    if (p == NULL) { return 1; }
    return widget_replace(p, p);
}

/* Correct, if widget_peek did only read, as claimed. */
int bad_claim_peek(void)
{
    Widget *p = widget_make(1);
    if (p == NULL) { return 1; }
    int v = widget_peek(p);
    widget_free(p);
    return v;
}

/* Correct, if widget_stale gave its argument back, as claimed. */
int bad_claim_stale(void)
{
    Widget *p = widget_make(1);
    if (p == NULL) { return 1; }
    p = widget_stale(p);
    widget_free(p);
    return 0;
}

int main(void) { return 0; }
