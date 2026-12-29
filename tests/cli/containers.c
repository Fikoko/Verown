/* The code of a container, instead of a program that uses one. Which of these functions do what
   containers.sig says? The first ones do, the ones that start with bad_ do not. */

#include <stdlib.h>

typedef struct { int *items; long len, cap; } vec;
typedef struct { int *items; int len; } padded;   /* 4 bytes at the end belong to no field */

int *kept;

/* Called with the vector, also after its release. */
static void trace(vec *v) { }

/* Called with parts of a vector or the addresses of variables. */
static int add(long a, long b, long *sum) { *sum = a + b; return a <= 1000 && b <= 1000; }

vec vec_empty(void)
{
  vec v;
  v.items = NULL; v.len = 0; v.cap = 0;
  trace(&v);
  return v;
}

vec vec_four(void)
{
  vec v;
  v.items = malloc(4 * sizeof(int));
  if (!v.items) return vec_empty();
  v.len = 0;
  v.cap = 4;
  return v;
}

int *vec_at(vec *v, long i) { return v && i < v->len ? v->items + i : NULL; }

int vec_get(const vec *v, long i, int *out)
{
  if (!v || i >= v->len) return 0;
  *out = v->items[i];
  return 1;
}

int vec_push(vec *v, int x)
{
  long next;
  if (!v || !add(v->len, 1, &next) || next > v->cap) return 0;
  v->items[v->len] = x;
  v->len++;
  return 1;
}

void vec_fill(vec *v, int x)
{
  long i;
  if (!v) return;
  for (i = 0; i < v->len; i++) v->items[i] = x;
}

/* One field at a time, after a test for a null pointer. */
void vec_free(vec *v)
{
  if (!v) return;
  if (v->items) free(v->items);
  v->items = NULL; v->len = 0; v->cap = 0;
  trace(v);
}

/* The same inside the test, and at once. */
void vec_reset(vec *v)
{
  if (v) { free(v->items); *v = vec_empty(); }
}

/* The structure still points to the released items. */
void bad_free_forgets(vec *v) { if (!v) return; free(v->items); v->len = 0; v->cap = 0; }

/* On one path only. */
void bad_free_sometimes(vec *v)
{
  if (!v) return;
  free(v->items);
  if (v->len > 0) v->items = NULL;
  v->len = 0; v->cap = 0;
}

/* Maybe never, if the loop stops early. */
void bad_free_loop(vec *v)
{
  int i;
  if (!v) return;
  free(v->items);
  for (i = 0; i < 2; i++) { if (i == 0) break; v->items = NULL; v->len = 0; v->cap = 0; }
}

/* Another vector than the one that it was given. */
void bad_free_next(vec *v)
{
  free(v->items);
  v = NULL;
  if (!v) return;
  v->items = NULL; v->len = 0; v->cap = 0;
}

/* Nothing is wrong here, despite the name. The bytes that belong to no field are not written, but no pointer fits there. */
void bad_free_padded(padded *v) { if (!v) return; free(v->items); v->items = NULL; v->len = 0; }

/* Keeps a copy. */
int bad_get_keeps(vec *v) { kept = v->items; return v->items[0]; }

/* Releases what was only lent to it. */
int bad_get_frees(vec *v) { int x = v->items[0]; free(v->items); return x; }

/* Reads the items after releasing them. */
void bad_free_reads(vec *v)
{
  int *p;
  if (!v) return;
  p = v->items;
  free(p);
  v->len = *p; v->items = NULL; v->cap = 0;
}

int main(void)
{
  vec v = vec_four();
  int x = 0;
  vec_push(&v, 5);
  vec_fill(&v, 6);
  vec_get(&v, 0, &x);
  vec_free(&v);
  return x;
}
