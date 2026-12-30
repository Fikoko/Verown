/* Functions that fill a structure with two pointers, or replace one of them. */

#include <stdlib.h>

struct person { char *name; int age; char *mail; };
struct note { char *text; char *title; };

/* These are right. */

void person_fill(struct person *p, int n) {
  p->name = malloc(n + 1);
  p->mail = malloc(n + 2);
  p->age = n;
}

void person_rename(struct person *p, int n) {
  char *t = malloc(n + 1);
  free(p->name);
  p->name = t;
}

void person_first(struct person *p, int n) {
  if (!p->name) p->name = malloc(n);
}

/* These leak. */

void leak_replaced(struct person *p, int n) {
  p->name = malloc(n + 1);
  p->mail = malloc(n + 2);
  p->mail = malloc(n);
}

void leak_null(struct person *p, int n) {
  p->name = malloc(n + 1);
  p->mail = malloc(n + 2);
  p->mail = NULL;
}

int leak_use(int n) {
  struct person p;
  person_fill(&p, n);
  person_rename(&p, n);
  return 0;
}

/* These are wrong. */

void wrong_half(struct person *p, int n) { p->name = malloc(n + 1); p->age = n; }

void wrong_literal(struct note *p, int n) { p->text = malloc(n + 1); p->title = "none"; }

void wrong_lost(struct person *p, int n) { p->mail = malloc(n + 1); }

void wrong_other(struct person *p, int n) { free(p->name); p->mail = malloc(n + 1); }

void wrong_released(struct person *p, int n) {
  char *t = malloc(n);
  free(p->mail);
  p->mail = t;
  free(t);
}

void wrong_twice(struct person *p, int n) { free(p->mail); free(p->mail); p->mail = malloc(n + 1); }

/* The whole structure goes to another function, so its fields are not followed one by one. */
void wrong_whole(struct person *p, int n) { person_fill(p, n); p->mail = malloc(n); }
