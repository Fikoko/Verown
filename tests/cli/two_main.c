/* A program with a structure with two pointers. */

#include <stdlib.h>

struct person { char *name; int age; char *mail; };

void person_named(struct person *p, int n) { p->name = malloc(n); p->age = n; p->mail = NULL; }

void person_clear(struct person *p) {
  free(p->name);
  p->name = NULL;
  free(p->mail);
  p->mail = NULL;
}

int main(void) {
  struct person p;
  person_named(&p, 8);
  person_clear(&p);
  person_named(&p, 4);
  person_clear(&p);
  return 0;
}
