/* `printf` can write with `%n`. Then it is not `readonly`, in the whole program. */

#include <stdio.h>
#include <stdlib.h>

struct item { int ready; };

void length_of(struct item *s) {
  char *p;
  if (s->ready) p = malloc(10);
  printf("100%%n %2$n", 1, &s->ready);
  if (s->ready) free(p);
}

/* The format is not known, but no argument is a pointer to a number. */
void other_format(struct item *s, const char *format, char *name) {
  char *p;
  if (s->ready) p = malloc(10);
  fprintf(stderr, format, name, s->ready);
  if (s->ready) free(p);
}

int main(void) { return 0; }
