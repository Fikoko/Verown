/* Structures with two pointers. */

#include <stdlib.h>

struct person { char *name; int age; char *mail; };
struct view { char *buf; char *pos; };
struct letter { char *text; char *to; };

/* These are right. */

void person_init(struct person *p) { p->name = NULL; p->age = 0; p->mail = NULL; }

void person_clear(struct person *p) {
  free(p->name);
  free(p->mail);
  p->name = NULL;
  p->mail = NULL;
}

void person_drop(struct person *p) {
  free(p->name);
  p->name = NULL;
  free(p->mail);
  p->mail = NULL;
}

void person_named(struct person *p, int n) {
  p->name = malloc(n);
  p->age = n;
  p->mail = NULL;
}

int use(int n) {
  struct person p;
  person_named(&p, n);
  person_clear(&p);
  return 0;
}

int use_init(void) {
  struct person p;
  person_init(&p);
  person_drop(&p);
  return 0;
}

/* `pos` points into `buf`, so it must not be released. */
void view_clear(struct view *v) { free(v->buf); v->buf = NULL; v->pos = NULL; }

int use_view(int n) {
  struct view v;
  v.buf = malloc(n);
  v.pos = v.buf;
  view_clear(&v);
  return 0;
}

/* These are wrong. */

void wrong_twice(struct person *p) {
  free(p->name);
  free(p->name);
  p->name = NULL;
  p->mail = NULL;
}

void wrong_kept(struct person *p) { free(p->name); free(p->mail); p->name = NULL; }

/* The program stores the same pointer in both fields of a letter, and new memory in both. */
void letter_clear(struct letter *l) {
  free(l->text);
  free(l->to);
  l->text = NULL;
  l->to = NULL;
}

int wrong_same(int n) {
  struct letter l;
  char *t = malloc(n);
  l.text = t;
  l.to = t;
  letter_clear(&l);
  return 0;
}
