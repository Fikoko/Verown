/* Functions that replace the memory of a vector. Each may release the old memory in its own way. The
   functions that start with bad_ lose it, in some runs or in all, so nothing proves that they do not leak. */

#include <stdlib.h>
#include <string.h>

typedef struct { int *data; unsigned long len, cap; } vec;

/* With new memory, a copy and free. */
int push(vec *v, int x)
{
  if (v->len == v->cap) {
    int *data = malloc(2 * v->cap * sizeof(int));
    if (!data) return 0;
    memcpy(data, v->data, v->len * sizeof(int));
    free(v->data);
    v->data = data;
    v->cap = 2 * v->cap;
  }
  v->data[v->len] = x;
  v->len = v->len + 1;
  return 1;
}

int push_all(vec *v, const int *items, unsigned long n)
{
  unsigned long i;
  for (i = 0; i < n; i++)
    if (!push(v, items[i])) return 0;
  return 1;
}

/* A realloc of its own: the pointer that it returns replaces the one that it is given. */
static void *resize(void *old, unsigned long n, unsigned long size)
{
  void *data = malloc(size);
  if (!data) return NULL;
  if (old) memcpy(data, old, n);
  free(old);
  return data;
}

int reserve(vec *v, unsigned long cap)
{
  int *data = resize(v->data, v->len * sizeof(int), cap * sizeof(int));
  if (!data) return 0;
  v->data = data;
  v->cap = cap;
  return 1;
}

/* Hands the old memory to its caller. */
static int detach(vec *v, unsigned long cap, int **old)
{
  int *data;
  *old = NULL;
  data = malloc(cap * sizeof(int));
  if (!data) return 0;
  *old = v->data;
  v->data = data;
  v->cap = cap;
  return 1;
}

int replace(vec *v, unsigned long cap)
{
  int *old;
  if (!detach(v, cap, &old)) return 0;
  memcpy(v->data, old, v->len * sizeof(int));
  free(old);
  return 1;
}

/* Forgets to free it. */
int bad_push_leaks(vec *v, int x)
{
  if (v->len == v->cap) {
    int *data = malloc(2 * v->cap * sizeof(int));
    if (!data) return 0;
    memcpy(data, v->data, v->len * sizeof(int));
    v->data = data;
    v->cap = 2 * v->cap;
  }
  v->data[v->len] = x;
  v->len = v->len + 1;
  return 1;
}

/* Frees it only if there was something in it. */
int bad_push_sometimes(vec *v)
{
  int *data = malloc(8);
  if (!data) return 0;
  if (v->len) free(v->data);
  v->data = data;
  v->cap = 2;
  return 1;
}

/* If realloc fails, the old memory is still there, but nothing points to it. */
int bad_realloc(vec *v, unsigned long cap)
{
  v->data = realloc(v->data, cap * sizeof(int));
  if (!v->data) return 0;
  v->cap = cap;
  return 1;
}

/* Does not free what it is handed, */
int bad_replace_forgets(vec *v, unsigned long cap)
{
  int *old;
  if (!detach(v, cap, &old)) return 0;
  memcpy(v->data, old, v->len * sizeof(int));
  return 1;
}

/* or not always. */
int bad_replace_returns(vec *v, unsigned long cap)
{
  int *old;
  if (!detach(v, cap, &old)) return 0;
  if (v->len > cap) return 0;
  free(old);
  return 1;
}

/* Says that nothing changed, after it handed the memory out. */
static int bad_detach(vec *v, int **old)
{
  *old = v->data;
  v->data = NULL;
  return 0;
}

int bad_replace_misled(vec *v)
{
  int *old;
  if (!bad_detach(v, &old)) return 0;
  free(old);
  return 1;
}

/* Loses it in the second round. */
int bad_loop(vec *v)
{
  int i;
  for (i = 0; i < 2; i++) {
    int *data = malloc(8);
    if (!data) return 0;
    if (i == 0) free(v->data);
    v->data = data;
  }
  return 1;
}

int vec_init(vec *v) { v->data = malloc(4); v->len = 0; v->cap = 1; return v->data != NULL; }
void vec_free(vec *v) { free(v->data); v->data = NULL; v->len = 0; v->cap = 0; }

int ok_main(void)
{
  static const int items[] = { 1, 2, 3 };
  vec v;
  vec_init(&v);
  if (v.data) {
    push(&v, 1);
    push_all(&v, items, 3);
    reserve(&v, 8);
    replace(&v, 16);
  }
  vec_free(&v);
  return 0;
}

int main(void) { return ok_main(); }
