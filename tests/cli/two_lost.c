/* Structures with two pointers: one that is not released. */

#include <stdlib.h>

struct person { char *name; int age; char *mail; };

void lose_mail(struct person *p) { free(p->name); p->name = NULL; p->mail = NULL; }

void mail_only(struct person *p, int n) { p->name = NULL; p->age = 0; p->mail = malloc(n); }

int main(void) {
  struct person p;
  mail_only(&p, 4);
  lose_mail(&p);
  return 0;
}
