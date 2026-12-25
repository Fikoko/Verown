/* Pointers inside a tracked object, as in `node->next`. They are borrowed from the object. See verdicts.sh and inner.sig. */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

struct item { int value; char *name; struct item *next; };
struct pair { char *first, *second; };
struct holder { struct pair pair; struct item *items[4]; };

static struct item *item_new(int value, struct item *next)
{
    struct item *n = malloc(sizeof *n);
    if (n == NULL) abort();
    n->value = value; n->name = NULL; n->next = next;
    return n;
}

/* Releases the whole list. */
static void item_free(struct item *n)
{
    while (n != NULL) { struct item *next = n->next; free(n->name); free(n); n = next; }
}

static const char *item_name(const struct item *n) { return n->name; }
static struct item *item_last(struct item *n) { while (n->next != NULL) n = n->next; return n; }
static int item_value(const struct item *n) { return n->value; }

/* ---- What is right ---- */

int ok_print(void) { struct item *n = item_new(1, NULL); puts(n->name); printf("%d %s\n", n->value, n->name); item_free(n); return 0; }
int ok_null(void) { struct item *n = item_new(1, NULL); int r = n->next == NULL && !n->name; item_free(n); return r; }
int ok_deep(void) { struct item *n = item_new(1, item_new(2, NULL)); int r = n->next->value + n->next->next->value; item_free(n); return r; }
int ok_walk(void)
{
    struct item *n = item_new(1, item_new(2, NULL));
    int sum = 0;
    for (struct item *e = n; e != NULL; e = e->next) sum += e->value;
    item_free(n);
    return sum;
}
int ok_pass(void) { struct item *n = item_new(1, item_new(2, NULL)); int r = item_value(n->next); item_free(n); return r; }
int ok_named(void) { struct item *n = item_new(1, NULL); const char *s = item_name(n); int r = s != NULL && s[0] == 'a'; item_free(n); return r; }
int ok_last(void) { struct item *n = item_new(1, item_new(2, NULL)); item_last(n)->value = 3; item_free(n); return 0; }
int ok_write(void) { struct item *n = item_new(1, item_new(2, NULL)); n->next->value = 3; memset(&n->next->value, 0, sizeof(int)); item_free(n); return 0; }
int ok_array(void)
{
    struct holder *h = calloc(1, sizeof *h);
    int sum = 0;
    if (h == NULL) return 1;
    for (int i = 0; i < 4; i++) { struct item *e = h->items[i]; if (e != NULL) sum += e->value; }
    sum += h->pair.first != NULL;
    free(h);
    return sum;
}
/* The pointer is not used any more when the object is gone. */
int ok_order(void) { struct item *n = item_new(1, NULL); struct item *e = n->next; int r = e == NULL; item_free(n); return r; }

/* ---- What is wrong ---- */

int bad_after(void) { struct item *n = item_new(1, item_new(2, NULL)); struct item *e = n->next; item_free(n); return e->value; }
int bad_name(void) { struct item *n = item_new(1, NULL); const char *s = item_name(n); item_free(n); return s[0]; }
int bad_last(void) { struct item *n = item_new(1, NULL); struct item *e = item_last(n); item_free(n); return e->value; }
int bad_deep(void) { struct item *n = item_new(1, item_new(2, NULL)); struct item *e = n->next->next; item_free(n); return e->value; }
int bad_moved(void) { struct item *n = item_new(1, item_new(2, NULL)); int *q = &n->next->value + 0; item_free(n); return *q; }
int bad_print(void) { struct item *n = item_new(1, NULL); char *s = n->name; item_free(n); puts(s); return 0; }
int bad_walk(void)
{
    struct item *n = item_new(1, item_new(2, NULL));
    for (struct item *e = n; e != NULL; e = e->next) item_free(e);
    return 0;
}
/* The object still owns it, so it would be released twice. */
int bad_release(void) { struct item *n = item_new(1, item_new(2, NULL)); item_free(n->next); item_free(n); return 0; }
int bad_release_name(void) { struct item *n = item_new(1, NULL); char *s = n->name; free(s); item_free(n); return 0; }
int bad_read_released(void) { struct item *n = item_new(1, NULL); item_free(n); return n->next == NULL; }

/* ---- What the checker cannot follow ---- */

/* A pointer that is stored in memory or in a local structure is forgotten, so this is not accepted. */
static struct item *global;
int strict_global(void) { struct item *n = item_new(1, NULL); global = n->next; global = NULL; item_free(n); return 0; }
int strict_field(void) { struct item *n = item_new(1, NULL); struct pair p; p.first = n->name; item_free(n); return 0; }
int strict_pair(void) { struct holder *h = calloc(1, sizeof *h); struct pair p; if (h == NULL) return 1; p = h->pair; free(h); return p.first == NULL; }
/* It is not an owner, even if the object that it was in is changed. */
int strict_taken(void) { struct item *n = item_new(1, item_new(2, NULL)); struct item *e = n->next; n->next = NULL; item_free(e); item_free(n); return 0; }

int main(void) { return 0; }
