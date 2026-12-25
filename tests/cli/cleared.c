/* Functions that never release what a signature calls new. In the ones that start with ok_ there is
   nothing to release: the function returned NULL, or left nothing in the structure. In the ones that
   start with leak_ there is, or there can be. */

#include <stdlib.h>

typedef struct { int *items; long len, cap; } vec;

/* A vector that owns nothing. */
vec vec_empty(void)
{
  vec v;
  v.items = NULL; v.len = 0; v.cap = 0;
  return v;
}

/* Owns nothing if n is 0, or if malloc fails. */
int vec_make(vec *v, long n)
{
  v->items = NULL; v->len = 0; v->cap = 0;
  if (n == 0) return 1;
  v->items = malloc(n * sizeof(int));
  if (!v->items) return 0;
  v->cap = n;
  return 1;
}

void vec_free(vec *v)
{
  free(v->items);
  v->items = NULL; v->len = 0; v->cap = 0;
}

/* The pointer is not the first field, and there are two reasons to return early. */
typedef struct { _Bool some; int *value; } option;
option make_option(const int *from, long n)
{
  option o; int *p;
  o.some = 0; o.value = NULL;
  if (!from || n == 0) return o;
  p = malloc(n * sizeof(int));
  if (!p) return o;
  p[0] = 0; o.some = 1; o.value = p;
  return o;
}

int *numbers(const int *from, long n)
{
  int *p;
  if (!from || n == 0) return NULL;
  p = malloc(n * sizeof(int));
  if (p) p[0] = from[0];
  return p;
}

/* Memory of the program itself, which malloc knows nothing about. */
static int pool[4], taken;
int *pool_take(void) { return taken < 4 ? &pool[taken++] : NULL; }
void pool_give(int *p) { taken--; }

/* A pool that the caller has. */
typedef struct { int items[4]; int taken; } store;
int *store_take(store *s) { return s->taken < 4 ? &s->items[s->taken++] : NULL; }

/* From the pool of the program or from malloc. */
int *any_take(void) { return taken < 4 ? &pool[taken++] : malloc(sizeof(int)); }

int ok_empty(void) { vec v = vec_empty(); return v.len == 0; }

int ok_none(void) { vec v; vec_make(&v, 0); return v.len == 0; }

int ok_some(void) { vec v; vec_make(&v, 4); vec_free(&v); return 0; }

int ok_null(void) { int *p = numbers(NULL, 3); return p != NULL; }

int ok_zero(void) { int x = 7; int *p = numbers(&x, 0); return p != NULL; }

int ok_no_option(void) { option o = make_option(NULL, 3); return !o.some; }

int leak_option(void) { int x = 7; option o = make_option(&x, 3); return o.some != 0; }

/* Correct, but reported: that v is empty after the first test is not known. */
int wrong_failed(void)
{
  vec v;
  if (!vec_make(&v, 4)) return 1;
  if (!v.items) return 2;
  v.items[0] = 1;
  vec_free(&v);
  return 0;
}

/* A field that is not the pointer. */
int ok_length(void) { vec v; vec_make(&v, 2); v.len = 1; vec_free(&v); return 0; }

int leak_some(void) { vec v; vec_make(&v, 4); return v.len == 0; }

int leak_one(void) { int x = 7; int *p = numbers(&x, 1); return p != NULL; }

int leak_twice(void) { vec v; vec_make(&v, 4); vec_make(&v, 0); vec_free(&v); return 0; }

int leak_other(void) { vec v, w; vec_make(&v, 4); vec_make(&w, 0); vec_free(&w); return 0; }

int leak_unknown(long n) { vec v; vec_make(&v, n); return v.len == 0; }

int leak_pool(void) { int *p = pool_take(); return p != NULL; }

/* No leak with malloc, but one with the pool. */
int leak_pool_too(void) { vec v = vec_empty(); int *p = pool_take(); return p != NULL; }

int leak_store(void) { store s; int *p; s.taken = 0; p = store_take(&s); return p != NULL; }

int leak_any(void) { int *p = any_take(); return p != NULL; }

int leak_calloc(void) { vec v = vec_empty(); int *p = calloc(4, sizeof(int)); return p != NULL; }

int *fresh(void) { return realloc(NULL, sizeof(int)); }
int leak_realloc(void) { vec v = vec_empty(); int *p = fresh(); return p != NULL; }

int ok_all(void) { return ok_empty() + ok_none() + ok_null() + ok_zero() + ok_no_option(); }

/* Only some of the functions that it calls leak. */
int leak_part(void) { return ok_empty() + leak_some() + ok_null(); }

/* The first is called, the other is only mentioned. */
int leak_mentioned(void) { int (*f)(void) = leak_pool; return ok_empty() + f(); }

int main(void)
{
  return ok_all() + ok_some() + wrong_failed() + ok_length() + leak_twice() + leak_other() + leak_one()
    + leak_unknown(taken) + leak_pool_too() + leak_any() + leak_store() + leak_option() + leak_calloc() + leak_realloc() + leak_part() + leak_mentioned();
}
