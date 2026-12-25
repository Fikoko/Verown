/* A vector that keeps its first three elements in the structure itself. Its signatures say that each of
   its functions leaves a resource in it. In the functions that start with ok_ it never gets a fourth
   element, so malloc is not called. This depends on the numbers. In the ones that start with leak_
   something is lost, or can be. The ones that start with wrong_ lose nothing, but this is not found. */

#include <stdlib.h>
#include <string.h>

typedef struct { int *items; long len, cap; int first[3]; } small;

void small_init(small *v)
{
  v->items = v->first; v->len = 0; v->cap = 3;
}

int small_push(small *v, int x)
{
  if (v->len == v->cap) {
    int *p = malloc(2 * v->cap * sizeof(int));
    if (!p) return 0;
    memcpy(p, v->items, v->len * sizeof(int));
    if (v->items != v->first) free(v->items);
    v->items = p; v->cap *= 2;
  }
  v->items[v->len++] = x;
  return 1;
}

void small_remove(small *v, long i)
{
  memmove(v->items + i, v->items + i + 1, (v->len - i - 1) * sizeof(int));
  v->len--;
}

void small_free(small *v)
{
  if (v->items != v->first) free(v->items);
  small_init(v);
}

/* The same, but the memory comes from the program itself. */
static int pool[2][6], taken;

int pool_push(small *v, int x)
{
  if (v->len == v->cap) {
    if (taken == 2) return 0;
    memcpy(pool[taken], v->items, v->len * sizeof(int));
    v->items = pool[taken++]; v->cap = 6;
  }
  v->items[v->len++] = x;
  return 1;
}

typedef struct { int free[6], used; } store;
static store shared;

int store_push(small *v, store *s, int x)
{
  if (v->len == v->cap && !s->used) { s->used = 1; v->items = s->free; v->cap = 6; }
  if (v->len == v->cap) return 0;
  v->items[v->len++] = x;
  return 1;
}

int ok_empty(void) { small v; small_init(&v); return 0; }

int ok_full(void)
{
  small v; small_init(&v);
  small_push(&v, 1); small_push(&v, 2); small_push(&v, 3);
  return v.items[0] + v.items[2];
}

int ok_loop(void)
{
  small v; small_init(&v);
  for (int i = 0; i < 3; i++) if (!small_push(&v, i)) return 1;
  return 0;
}

int ok_copied(void)
{
  small v, w; small_init(&v);
  small_push(&v, 1); w = v; w.items = w.first;
  small_push(&w, 2); small_push(&w, 3);
  return (int) w.len;
}

int ok_condition(void)
{
  small v; int r = 0; small_init(&v);
  small_push(&v, 5); small_push(&v, 6);
  switch (v.items[1]) {
    case 6: r = small_push(&v, 7); break;
    default: while (small_push(&v, 8)) r++;
  }
  return r;
}

/* What memmove does is not known. But nothing after it calls malloc. */
int ok_removed(void)
{
  small v; small_init(&v);
  small_push(&v, 1); small_push(&v, 2); small_remove(&v, 0);
  return v.items[0];
}

/* The store is in a variable of the function. */
int leak_own_store(void)
{
  small v; store s; small_init(&v); s.used = 0;
  for (int i = 0; i < 4; i++) store_push(&v, &s, i);
  return 0;
}

int leak_one_more(void)
{
  small v; small_init(&v);
  small_push(&v, 1); small_push(&v, 2); small_push(&v, 3); small_push(&v, 4);
  return 0;
}

int leak_loop(void)
{
  small v; small_init(&v);
  for (int i = 0; i <= 3; i++) small_push(&v, i);
  return 0;
}

/* The number is not known. */
int leak_unknown(void)
{
  small v; int n = rand(); small_init(&v);
  for (int i = 0; i < n; i++) small_push(&v, i);
  return 0;
}

/* The length is not known after memmove. */
int leak_after_remove(void)
{
  small v; small_init(&v);
  small_push(&v, 1); small_push(&v, 2); small_push(&v, 3); small_remove(&v, 0);
  small_push(&v, 4); small_push(&v, 5);
  return 0;
}

/* No call of malloc, but the pool loses memory. */
int leak_pool(void)
{
  small v; small_init(&v);
  for (int i = 0; i < 4; i++) pool_push(&v, i);
  return 0;
}

int leak_shared(void)
{
  small v; small_init(&v);
  for (int i = 0; i < 4; i++) store_push(&v, &shared, i);
  return 0;
}

/* Memory of realloc, which the proof says nothing about. */
int realloc_push(small *v, int x)
{
  if (v->len == v->cap) {
    int *p = realloc(v->items == v->first ? NULL : v->items, 2 * v->cap * sizeof(int));
    if (!p) return 0;
    v->items = p; v->cap *= 2;
  }
  v->items[v->len++] = x;
  return 1;
}

int leak_realloc(void)
{
  small v; small_init(&v);
  for (int i = 0; i < 4; i++) realloc_push(&v, i);
  return 0;
}

/* Too many steps. */
int wrong_long(void)
{
  small v; int s = 0; small_init(&v);
  for (int i = 0; i < 2000; i++) s += i & 1;
  small_push(&v, s);
  return 0;
}

/* CompCert says little about memcpy, so nothing is known about the memory after the fourth element. */
int wrong_moved_back(void)
{
  small v; small_init(&v);
  small_push(&v, 1); small_push(&v, 2); small_push(&v, 3); small_push(&v, 4);
  small_free(&v); small_push(&v, 5);
  return 0;
}

/* From a pool of the program or from malloc, depending on the number. The signature calls both new. */
static char bytes[8];
char *from_pool(int n) { return n == 0 ? &bytes[0] : malloc(n); }
int leak_from_pool(void) { char *p = from_pool(0); return p != NULL; }

int main(void) { return ok_empty(); }
