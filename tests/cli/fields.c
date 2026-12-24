/* A vector that owns its memory through a field. The functions named ok_ use it well, and the
   checker must accept them. Each one named bad_ contains a mistake. See fields.sig. */

#include <stdlib.h>

typedef struct { int *items; size_t len, cap; } vec;

vec vec_init(void) { vec v; v.items = NULL; v.len = 0; v.cap = 0; return v; }

vec vec_alloc(size_t n) {
  vec v;
  v.items = malloc(n * sizeof(int));
  v.len = 0;
  v.cap = v.items ? n : 0;
  return v;
}

/* May move the items to another place. */
int vec_push(vec *v, int x) {
  if (!v) return 0;
  if (v->len == v->cap) {
    size_t i, cap = v->cap ? 2 * v->cap : 4;
    int *items = malloc(cap * sizeof(int));
    if (!items) return 0;
    for (i = 0; i < v->len; i++) items[i] = v->items[i];
    free(v->items);
    v->items = items;
    v->cap = cap;
  }
  v->items[v->len++] = x;
  return 1;
}

int *vec_at(vec *v, size_t i) { return v->items + i; }

void vec_free(vec *v) {
  if (!v) return;
  free(v->items);
  v->items = NULL;
  v->len = v->cap = 0;
}

/* Its signature is wrong: it does not say that x is used. */
int first(int *x, size_t n) { return n ? *x : 0; }

int ok_use(void) {
  vec v = vec_alloc(4);
  int r;
  vec_push(&v, 1);
  r = *vec_at(&v, 0);
  vec_push(&v, r + 1);
  r = *vec_at(&v, 1);
  vec_free(&v);
  return r;
}

int ok_loop(void) {
  vec v = vec_init();
  int i;
  for (i = 0; i < 100; i++) if (!vec_push(&v, i)) break;
  vec_free(&v);
  return 0;
}

/* After vec_free, the vector is empty and may be looked at, freed again or filled again. */
int ok_after_free(void) {
  vec v = vec_alloc(4);
  size_t n;
  vec_free(&v);
  n = v.len;
  vec_free(&v);
  v = vec_alloc(3);
  vec_push(&v, 1);
  vec_free(&v);
  return n == 0;
}

int ok_null(void) {
  vec_free(NULL);
  return vec_push(NULL, 1);
}

int ok_moved(void) {
  vec v = vec_alloc(4), w = v;
  vec_push(&w, 1);
  vec_free(&w);
  return 0;
}

/* vec_push may have moved the items. */
int bad_stale(void) {
  vec v = vec_alloc(4);
  int *p, r;
  vec_push(&v, 1);
  p = vec_at(&v, 0);
  vec_push(&v, 2);
  r = *p;
  vec_free(&v);
  return r;
}

int bad_stale_in_loop(void) {
  vec v = vec_alloc(4);
  int i, *p;
  vec_push(&v, 1);
  p = vec_at(&v, 0);
  for (i = 0; i < 9; i++) vec_push(&v, *p);
  vec_free(&v);
  return 0;
}

int bad_stale_field(void) {
  vec v = vec_alloc(4);
  int *p, r;
  vec_push(&v, 1);
  p = v.items;
  vec_push(&v, 2);
  r = *p;
  vec_free(&v);
  return r;
}

int bad_after_free(void) {
  vec v = vec_alloc(4);
  int *p;
  vec_push(&v, 1);
  p = vec_at(&v, 0);
  vec_free(&v);
  return *p;
}

/* Reported because of the signature of first. Without the pointer, there is nothing wrong. */
int bad_untracked(void) {
  vec v = vec_alloc(4);
  int r;
  vec_push(&v, 1);
  r = first(v.items, v.len);
  vec_free(&v);
  return r;
}

int ok_untracked(void) {
  vec v = vec_alloc(4);
  int r = first(NULL, v.len);
  vec_free(&v);
  return r;
}

/* Two structures with the same items. */
int bad_copy(void) {
  vec v = vec_alloc(4), w = v;
  vec_push(&v, 1);
  vec_push(&w, 1);
  vec_free(&v);
  return 0;
}

int bad_double_free(void) {
  vec v = vec_alloc(4), w = v;
  vec_free(&v);
  vec_free(&w);
  return 0;
}

int bad_freed_items(void) {
  vec v = vec_alloc(4);
  free(v.items);
  vec_free(&v);
  return 0;
}

/* Reported as leaks. */
int bad_leak(void) {
  vec v = vec_alloc(4);
  vec_push(&v, 1);
  return 0;
}

int bad_lost(void) {
  vec v = vec_alloc(4);
  v = vec_alloc(8);
  vec_free(&v);
  return 0;
}

int main(void) { return 0; }
