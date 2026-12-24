/* Calls through pointers of the type of `free`. The program calls `free` by its name only, so no pointer to it is
   around. With -DTAKEN it takes the address. This gives taken.v. */
#include <stdlib.h>

typedef void (*visitor)(void *);

struct task { visitor run; void *data; };

static void count(void *data) { *(int *) data += 1; }
static void reset(void *data) { *(int *) data = 0; }

#ifdef TAKEN
visitor visitors[3] = { count, reset, free };
#else
visitor visitors[2] = { count, reset };
#endif

void visit(int *p, visitor f) { f(p); }

void run(struct task *t) { t->run(t->data); }

int main(void) {
  int *p = malloc(sizeof *p);
  if (p == NULL) return 1;
  *p = 0;
  visit(p, count);
  visit(p, visitors[1]);
  int result = *p;
  free(p);
  struct task t = { count, &result };
  run(&t);
  return result;
}
