/* Functions that append items, which their caller passes with a pointer, to a vector that may have to grow.
   The functions that start with bad_ may use the old items after these were released, or could not be told from
   functions that do. The programs that start with bad_ call the right ones in a wrong way. */

#include <stdint.h>
#include <stdlib.h>
#include <string.h>

typedef struct { int *data; unsigned long len, cap; } vec;

static int grow(vec *v, unsigned long cap)
{
  int *data;
  if (cap <= v->cap) return 1;
  data = realloc(v->data, cap * sizeof(int));
  if (!data) return 0;
  v->data = data;
  v->cap = cap;
  return 1;
}

/* The items are the caller's, so they are still there after the vector has moved. */
int extend(vec *v, const int *src, unsigned long n)
{
  if (!grow(v, v->len + n)) return 0;
  memcpy(v->data + v->len, src, n * sizeof(int));
  v->len = v->len + n;
  return 1;
}

int extend_loop(vec *v, const int *src, unsigned long n)
{
  unsigned long i;
  if (!grow(v, v->len + n)) return 0;
  for (i = 0; i < n; i++) v->data[v->len + i] = *src++;
  v->len = v->len + n;
  return 1;
}

int extend_some(vec *v, const int *src, unsigned long n)
{
  return n == 0 || extend(v, src, n);
}

/* As in Canon-C: the items may be in the vector itself. */
int extend_self(vec *v, const int *src, unsigned long n)
{
  if (v->len + n > v->cap) {
    uintptr_t s = (uintptr_t)src, b = (uintptr_t)v->data;
    int inside = v->data != NULL && s >= b && s - b < v->cap * sizeof(int);
    unsigned long off = inside ? (s - b) / sizeof(int) : 0;
    if (!grow(v, v->len + n)) return 0;
    if (inside) src = v->data + off;
  }
  memmove(v->data + v->len, src, n * sizeof(int));
  v->len = v->len + n;
  return 1;
}

/* Copies from the old items. */
int bad_extend_old(vec *v, unsigned long n)
{
  int *old = v->data;
  if (!grow(v, v->len + n)) return 0;
  memcpy(v->data + v->len, old, n * sizeof(int));
  return 1;
}

/* Sets the pointer too early. */
int bad_extend_early(vec *v, const int *src, unsigned long n)
{
  if (!src) src = v->data;
  if (!grow(v, v->len + n)) return 0;
  memcpy(v->data + v->len, src, n * sizeof(int));
  return 1;
}

/* Right, but here the first checker would allow a pointer to the old items. */
int bad_extend_order(const int *src, vec *v, unsigned long n)
{
  if (!grow(v, v->len + n)) return 0;
  memcpy(v->data + v->len, src, n * sizeof(int));
  return 1;
}

/* Passes on a pointer to the old items. */
int bad_extend_passes(vec *v, unsigned long n)
{
  return extend(v, v->data, n);
}

int vec_init(vec *v) { v->data = malloc(4); v->len = 0; v->cap = 1; return v->data != NULL; }
void vec_free(vec *v) { free(v->data); v->data = NULL; v->len = 0; v->cap = 0; }

int ok_main(void)
{
  static const int items[] = { 1, 2, 3 };
  int *more = malloc(8);
  vec v;
  if (!more) return 1;
  more[0] = 4;
  more[1] = 5;
  vec_init(&v);
  extend(&v, items, 3);
  extend_loop(&v, more, 2);
  extend_self(&v, more, 2);
  extend_some(&v, more, 2);
  free(more);
  vec_free(&v);
  return 0;
}

int bad_main_self(void)
{
  vec v;
  vec_init(&v);
  extend(&v, v.data, v.len);
  vec_free(&v);
  return 0;
}

int bad_main_freed(void)
{
  int *more = malloc(8);
  vec v;
  vec_init(&v);
  free(more);
  extend(&v, more, 2);
  vec_free(&v);
  return 0;
}

int main(void) { return ok_main(); }
