/* What a function stores in a container must be something that can be released. */

#include <stdlib.h>
#include <string.h>

struct buffer { char *data; size_t len, cap; };
struct person { char *name; int age; };

char *copy(const char *s) {
  char *t = malloc(strlen(s) + 1);
  if (t) strcpy(t, s);
  return t;
}

/* ---- Proved ---- */

/* On each way, `u` is NULL, or new. */
int ok_ways(struct buffer *b, int n) {
  char *t = malloc(8), *u = NULL;
  if (n) u = t; else { free(t); u = copy("abc"); }
  free(b->data);
  b->data = u;
  return u != NULL;
}

int ok_grow(struct buffer *b, size_t n) {
  char *t = realloc(b->data, n);
  if (!t) return 0;
  b->data = t;
  b->cap = n;
  return 1;
}

/* It puts back what was there. */
void ok_back(struct buffer *b) { char *old = b->data; b->data = NULL; b->len = 0; b->data = old; }

/* What is stored was set in the round before. */
void ok_round(struct buffer *b, int n) {
  char *t = NULL;
  while (n--) { free(b->data); b->data = t; t = copy("abc"); }
  free(t);
}

/* Through structures of the function itself. */
int ok_through(struct buffer *b) {
  struct person x, y;
  x.name = copy("abc");
  x.age = 3;
  y = x;
  free(b->data);
  b->data = y.name;
  return y.age;
}

/* ---- Wrong ---- */

int bad_inside(struct buffer *b, size_t n) {
  char *t = malloc(8);
  if (!t) return 0;
  free(b->data);
  b->data = t + n;
  return 1;
}

int bad_found(struct buffer *b, char c) {
  char *t = copy("abc");
  if (!t) return 0;
  free(b->data);
  b->data = strchr(t, c);
  return 1;
}

void bad_other(struct buffer *b, struct person *p) { free(b->data); b->data = p->name; }

void bad_borrowed(struct buffer *b, char *p) { free(b->data); b->data = p; }

void bad_one_way(struct buffer *b, struct person *p) {
  char *t = p->age ? p->name : copy("abc");
  free(b->data);
  b->data = t;
}

int bad_through(struct buffer *b, size_t n) {
  struct person x;
  x.name = copy("abc");
  if (!x.name) return 0;
  x.name += n;
  free(b->data);
  b->data = x.name;
  return 1;
}

/* ---- Right, but rejected ---- */

/* The caller gives `p` away. What is stored is fine, but the tool takes this for a copy of `p` that is kept. */
void late_given(struct buffer *b, char *p) { free(b->data); b->data = p; b->len = 0; }
