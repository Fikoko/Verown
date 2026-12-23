/* One function for each reason the checker can give for a rejection. Not all of them
   are wrong: some are only beyond what the checker can follow. */

#include <stdlib.h>

struct list { int value; struct list *next; };

struct list *global;

int good(void)
{
    int sum = 0;
    for (int i = 0; i < 10; i++) {
        struct list *p = malloc(sizeof(struct list));
        if (p == NULL) return 1;
        p->value = i;
        sum += p->value;
        free(p);
    }
    return sum;
}

int use_after_free(void) { struct list *p = malloc(16); free(p); return p->value; }
int double_free(void) { struct list *p = malloc(16); struct list *q = p; free(p); free(q); return 0; }
int free_in_one_branch(int c) { struct list *p = malloc(16); if (c) free(p); return p->value; }
int free_in_loop(void) { struct list *p = malloc(16); for (int i = 0; i < 2; i++) free(p); return 0; }
int stores_in_global(void) { struct list *p = malloc(16); global = p; return 0; }
int stores_in_memory(void) { struct list *p = malloc(16), *q = malloc(16); p->next = q; return 0; }
int loads(void) { struct list *p = malloc(16); struct list *q = p->next; return q->value; }
int loads_as_integer(void)
{
    struct list *p; long x, *q = (long *) &p;
    p = malloc(16);
    x = *q;
    free(p); free(x);
    return 0;
}
int from_integer(long x) { struct list *p = (struct list *) x; return p->value; }
int no_signature(void) { return abs(-1); }
int through_pointer(int (*f)(void)) { return f(); }
int uses_switch(int x) { switch (x) { case 1: return 2; } return 3; }
int uses_goto(void) { goto end; end: return 0; }
int keeps_last(void)
{
    struct list *p = malloc(16);
    for (int i = 0; i < 2; i++) { free(p); p = NULL; }
    free(p);
    return 0;
}
int two_in_one(void) { long p = (long) malloc(16), q = (long) malloc(16); long s = p + q; return 0; }

void frees_borrow(struct list *p) { free(p); }
struct list *returns_borrow(struct list *p) { return p; }
struct list *returns_freed(struct list *p) { free(p); return p; }
struct list *returns_other(struct list *p, struct list *q) { return q; }
void ignores(struct list *p) { }
int passes_as_untracked(void) { struct list *p = malloc(16); ignores(p); return 0; }

int main(int argc, char **argv) { return 0; }
