/* Pointers that are read from memory, and what may be done with them.
   See verdicts.sh. */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

struct list { struct list *next; int value; };

static struct list first, second;
static struct list *head = &first;

/* Reading them is fine, if they do not come from a tracked resource. */
static int sum(struct list *l) { int s = 0; for (; l != NULL; l = l->next) s += l->value; return s; }
static int sum_copy(struct list l) { return l.value + sum(l.next); }
int ok_walk(void) { first.next = &second; return sum(head) + sum_copy(first); }
int ok_print(void) { printf("%d %s\n", head->value, "x"); return 0; }

/* The rest of a list may go away with its first element. */
int bad_out_of_resource(void)
{
    struct list *p = malloc(sizeof(struct list)), *q;
    if (p == NULL) return 1;
    p->next = NULL;
    q = p->next;
    free(p);
    return q == NULL ? 0 : q->value;
}

/* Nothing is known about who owns these. */
int bad_free_loaded(void) { struct list *p = head->next; free(p); free(p); return 0; }
int bad_free_field(void) { free(head->next); return 0; }
int bad_free_integer(void) { long x = 16; free((void *) x); return 0; }
static struct list *get(void) { return head; }
int bad_free_returned(void) { free(get()); return 0; }

/* No claim fits a function that releases twice. */
static void twice(int *p) { free(p); free(p); }
int bad_free_in_function(void) { int *p = malloc(4); twice(p); return 0; }

/* A copy of the pointer in `o` that nobody would see. */
int bad_copy_bytes(void)
{
    struct list o, o2;
    o.next = malloc(sizeof(struct list));
    if (o.next == NULL) return 1;
    memcpy(&o2, &o, sizeof o);
    free(o.next);
    return o2.next->value;
}

/* The signature of printf says that it borrows all its arguments. */
int ok_print_tracked(void)
{
    char *s = malloc(2);
    if (s == NULL) return 1;
    s[0] = 0;
    printf("%s\n", s);
    free(s);
    return 0;
}

int main(void) { return 0; }
