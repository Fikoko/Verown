/* The code of containers that grow. The tool tries to prove what growing.sig says about each function.
   It should succeed for all but the `bad_` ones.
   growing.v is the output of: clightgen -fstruct-passing growing.c */

typedef unsigned long size_t;
void *malloc(size_t n);
void *realloc(void *p, size_t n);
void free(void *p);

#define NULL ((void *)0)

typedef struct { int *items; size_t len, cap; } vec;

static int *kept;

/* When realloc fails, the vector is as it was. */
static _Bool grow(vec *v, size_t min_cap)
{
  size_t new_cap = v->cap * 2;
  int *p;
  if (new_cap < min_cap) new_cap = min_cap;
  p = realloc(v->items, new_cap * sizeof(int));
  if (!p) return 0;
  v->items = p; v->cap = new_cap;
  return 1;
}

_Bool push(vec *v, int x)
{
  if (!v) return 0;
  if (v->len >= v->cap && !grow(v, v->len + 1)) return 0;
  v->items[v->len++] = x;
  return 1;
}

/* Through another function that updates the vector. */
_Bool push_twice(vec *v, int x) { return push(v, x) && push(v, x); }

/* With malloc and free instead of realloc. */
_Bool push_copy(vec *v, int x)
{
  size_t i, cap = v->cap * 2 + 1;
  int *p = malloc(cap * sizeof(int));
  if (!p) return 0;
  for (i = 0; i < v->len; i++) p[i] = v->items[i];
  free(v->items);
  p[v->len] = x;
  v->items = p; v->len++; v->cap = cap;
  return 1;
}

void shrink(vec *v)
{
  int *p;
  if (v->len == 0) { free(v->items); v->items = NULL; v->cap = 0; return; }
  p = realloc(v->items, v->len * sizeof(int));
  if (p) { v->items = p; v->cap = v->len; }
}

/* A vector of its own, that it grows and releases. */
int sum_of(int n)
{
  vec v; int i, s = 0;
  v.items = NULL; v.len = 0; v.cap = 0;
  for (i = 0; i < n; i++) push(&v, i);
  for (i = 0; i < (int)v.len; i++) s += v.items[i];
  free(v.items);
  return s;
}

vec empty(void) { vec v; v.items = NULL; v.len = 0; v.cap = 0; return v; }

void release(vec *v) { free(v->items); v->items = NULL; v->len = 0; v->cap = 0; }

/* Keeps the old pointer. */
_Bool bad_push_keeps(vec *v, int x) { kept = v->items; return push(v, x); }

/* Keeps the new one. */
_Bool bad_push_keeps_new(vec *v, int x) { _Bool b = push(v, x); kept = v->items; return b; }

/* Releases what it only borrows. */
_Bool bad_push_all(vec *v, vec *w)
{
  size_t i;
  for (i = 0; i < w->len; i++) if (!push(v, w->items[i])) return 0;
  free(w->items);
  return 1;
}

/* The vector ends up with the items of another one. */
void bad_share(vec *v, vec *w) { free(v->items); v->items = w->items; v->len = w->len; v->cap = w->cap; }

/* Moves the items of a vector that it only borrows. */
int bad_first(vec *v) { push(v, 0); return v->items[0]; }

/* Writes to the items from before the vector grew. */
_Bool bad_push_old(vec *v, int x)
{
  int *old = v->items;
  if (v->len >= v->cap && !grow(v, v->len + 1)) return 0;
  old[v->len++] = x;
  return 1;
}

/* Reads the old items if realloc has moved them. */
int bad_shrink_reads(vec *v)
{
  int *old = v->items, *p = realloc(old, 4);
  if (p) { v->items = p; v->cap = 1; }
  return *old;
}

/* Forgets to store the new pointer, so the next use of the vector fails. */
void bad_shrink_forgets(vec *v)
{
  int *p = realloc(v->items, 4);
  if (p) v->cap = 1;
}

int ok_main(void)
{
  vec v = empty();
  int s;
  push(&v, 1); push_twice(&v, 2); push_copy(&v, 3); shrink(&v);
  s = v.items[0];
  release(&v);
  return s;
}

/* A pointer from before the vector grew. */
int bad_stale(void)
{
  vec v = empty();
  int *p, x;
  push(&v, 1);
  p = v.items;
  push(&v, 2);
  x = *p;
  release(&v);
  return x;
}

/* A program that calls realloc itself cannot be checked: p is released, or it is not. */
int bad_realloc(void)
{
  int *p = malloc(4), *q;
  if (!p) return 1;
  q = realloc(p, 8);
  if (!q) { free(p); return 1; }
  free(q);
  return 0;
}
