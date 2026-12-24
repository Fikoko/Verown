/* Functions of a program that get a container from their caller. Their claims are checked. */
#include <stdlib.h>
#include <stdbool.h>

typedef struct { int *data; size_t len, cap; } vec;

/* The container. These are trusted. */

bool push(vec *v, int x) {
  if (v->len == v->cap) {
    size_t cap = v->cap ? 2 * v->cap : 4;
    if (cap > 1000) return false;
    int *p = realloc(v->data, cap * sizeof(int));
    if (!p) return false;
    v->data = p; v->cap = cap;
  }
  v->data[v->len++] = x;
  return true;
}
vec empty(void) { vec v = { NULL, 0, 0 }; return v; }
void vec_free(vec *v) { free(v->data); v->data = NULL; v->len = v->cap = 0; }

/* The program's own. */

bool fill(vec *v, int n) {
  for (int i = 0; i < n; i++) if (!push(v, i)) return false;
  return true;
}
int sum(const vec *v) {
  int s = 0;
  for (size_t i = 0; i < v->len; i++) s += v->data[i];
  return s;
}
void twice(vec *v) { if (fill(v, 3)) fill(v, sum(v)); }
void between(vec *v) {
  push(v, 1);
  int *p = v->data;
  if (p) *p = 2;
  push(v, 3);
  p = v->data;
  if (p) *p = 4;
}
void through_copy(vec *v, int n) {           /* with memory of its own */
  int *t = malloc(n * sizeof(int));
  if (!t) return;
  for (int i = 0; i < n; i++) t[i] = i;
  for (int i = 0; i < n; i++) if (!push(v, t[i])) break;
  free(t);
}
void done(vec *v) { vec_free(v); }

/* Right, but this cannot be proved: it reads a pointer from another container after a push. */
void append(vec *to, const vec *from) {
  for (size_t i = 0; i < from->len; i++) if (!push(to, from->data[i])) return;
}

/* Wrong ones. */

void bad_stale(vec *v) { int *p = v->data; push(v, 1); if (p) *p = 2; }
void bad_between(vec *v) {
  push(v, 1);
  int *p = v->data;
  push(v, 2);
  if (p) *p = 3;
}
void bad_loop(vec *v, int n) {
  int *p = v->data;
  for (int i = 0; i < n; i++) { if (p) *p = i; push(v, i); }
}
void bad_local(vec *v) {
  int *p = malloc(sizeof(int));
  if (!p) return;
  *p = 1;
  free(p);
  push(v, *p);
}
void bad_twice(vec *v) {
  int *p = malloc(sizeof(int));
  push(v, 1);
  free(p);
  free(p);
}
void bad_free(vec *v) { free(v->data); }
void bad_done(vec *v) { vec_free(v); v->data = malloc(4); }
int *kept;
void bad_keep(vec *v) { push(v, 1); kept = v->data; }
int bad_sum(const vec *v) { free(v->data); return 0; }
void leaky(vec *v) { int *p = malloc(sizeof(int)); push(v, 1); if (p) *p = 1; }

int ok_main(void) {
  vec v = empty();
  fill(&v, 10);
  twice(&v);
  between(&v);
  through_copy(&v, 5);
  int s = sum(&v);
  done(&v);
  return s;
}
int ok_leaky(void) { vec v = empty(); leaky(&v); vec_free(&v); return 0; }

/* The claims are right, but the caller is not. */
int bad_after_fill(void) {
  vec v = empty();
  push(&v, 1);
  int *p = v.data;
  fill(&v, 10);
  int x = p ? *p : 0;
  vec_free(&v);
  return x;
}
int bad_after_done(void) {
  vec v = empty();
  fill(&v, 3);
  int *p = v.data;
  done(&v);
  return p ? *p : 0;
}
int bad_no_done(void) { vec v = empty(); fill(&v, 3); return sum(&v); }
