/* Two `if`s that ask whether the same pointer in memory is NULL. */

#include <stdio.h>
#include <stdlib.h>

struct item { char *name; struct item *next; void (*done)(int); int count; };

struct item *first;

/* ---- These are right. ---- */

void same_name(struct item *s) {
  char *p;
  if (s->name) p = malloc(10);
  if (s->name) free(p);
}

/* All of these ask the same, or the opposite. */
void other_words(struct item *s) {
  char *p;
  if (s->name == NULL) p = malloc(10);
  s->count = 1;
  if (!s->name) p[0] = 1;
  if (s->name != 0) return;
  free(p);
}

void both(struct item *s, int n) {
  char *p;
  if (s->name && n > 2) p = malloc(10);
  printf("%d\n", n);
  if (n > 2 && s->name) free(p);
}

void either(struct item *s) {
  char *p;
  if (!s->name || s->next) p = malloc(10);
  if (!s->name || s->next) free(p);
}

void global_pointer(void) {
  char *p;
  if (first) p = malloc(10);
  if (first) free(p);
}

void in_two_steps(struct item *s) {
  char *p;
  if (s->next && s->next->name) p = malloc(10);
  if (s->next && s->next->name) free(p);
}

void function_pointer(struct item *s) {
  char *p;
  if (s->done) p = malloc(10);
  if (s->done) free(p);
}

void in_a_loop(struct item *s) {
  char *p;
  while (s) {
    if (s->name) p = malloc(10);
    if (s->name) { puts(s->name); free(p); }
    s = s->next;
  }
}

/* This owns the field. */
void own_field(void) {
  struct item *s = malloc(sizeof(struct item));
  if (!s) return;
  s->name = malloc(10);
  s->count = 3;
  if (s->name) s->name[0] = 0;
  if (s->name) puts(s->name);
  if (s->name) free(s->name);
  free(s);
}

/* ---- These are wrong. ---- */

void set_between(struct item *s) {
  char *p;
  if (s->name) p = malloc(10);
  s->name = NULL;
  if (s->name) free(p);
}

/* `t` can be `s`. */
void other_item(struct item *s, struct item *t) {
  char *p;
  if (s->name) p = malloc(10);
  t->name = NULL;
  if (s->name) free(p);
}

void moved_on(struct item *s) {
  char *p;
  if (s->name) p = malloc(10);
  s = s->next;
  if (s->name) free(p);
}

void opposite(struct item *s) {
  char *p;
  if (s->name) p = malloc(10);
  if (s->name == NULL) free(p);
}

void other_field(struct item *s) {
  char *p;
  if (s->name) p = malloc(10);
  if (s->next) free(p);
}

/* The field is not there any more. */
int after_free(void) {
  struct item *s = malloc(sizeof(struct item));
  int r = 0;
  if (!s) return 0;
  s->name = NULL;
  if (s->name) r = 1;
  free(s);
  if (s->name) r = 2;
  return r;
}

/* The field still has the same address, but the memory there is gone. */
void released_twice(void) {
  struct item *s = malloc(sizeof(struct item));
  if (!s) return;
  s->name = malloc(10);
  if (s->name) free(s->name);
  if (s->name) free(s->name);
  free(s);
}

/* ---- This is right, but it is reported too: which pointers are equal is not followed. ---- */

void same_pointers(struct item *s, struct item *t) {
  char *p;
  if (s->next == t) p = malloc(10);
  if (s->next == t) free(p);
}

int main(void) { return 0; }
