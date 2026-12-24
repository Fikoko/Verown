/* Functions that leave new memory in a structure. The proofs follow it only if nothing else points to it:
   some functions here keep another pointer to it, which nothing says about them. */

#include <stdlib.h>
#include <stdbool.h>
#include <string.h>

typedef struct { int *data; size_t len, cap; } vec;
typedef struct node { int *data; struct node *next; } node;
typedef struct { node *first; size_t len; } list;

static int *last;

/* Right: through a local structure, and through a helper. */

static bool sized(size_t n, size_t *bytes) {
  if (n > 1000) return false;
  *bytes = n * sizeof(int);
  return true;
}

static void *grab(size_t n) { return n ? malloc(n) : NULL; }

vec vec_with(size_t cap) {
  vec v = { NULL, 0, 0 };
  size_t bytes;
  if (!sized(cap, &bytes)) return v;
  v.data = grab(bytes);
  if (v.data) v.cap = cap;
  return v;
}

vec vec_two(int x) {
  vec v = vec_with(2);
  if (v.data) { v.data[0] = x; v.len = 1; }
  return v;
}

bool vec_reserve(vec *v, size_t cap) {
  size_t bytes;
  if (cap <= v->cap) return true;
  if (!sized(cap, &bytes)) return false;
  int *p = realloc(v->data, bytes);
  if (!p) return false;
  v->data = p;
  v->cap = cap;
  return true;
}

void vec_free(vec *v) {
  free(v->data);
  v->data = NULL;
  v->len = v->cap = 0;
}

/* Wrong: a global variable points to the new memory as well. */

vec bad_global(size_t n) {
  vec v = { NULL, 0, 0 };
  v.data = malloc(n);
  last = v.data;
  return v;
}

bool bad_grow(vec *v, size_t cap) {
  int *p = malloc(cap);
  if (!p) return false;
  free(v->data);
  v->data = p;
  last = p;
  return true;
}

/* Wrong: the address is also in a number. */

vec bad_number(size_t n) {
  vec v = { NULL, 0, 0 };
  v.data = malloc(n);
  v.len = (size_t)v.data;
  return v;
}

/* Not covered: new memory that points to more new memory. */

list bad_nested(int x) {
  list l = { NULL, 0 };
  node *n = malloc(sizeof(node));
  if (!n) return l;
  n->next = NULL;
  n->data = malloc(sizeof(int));
  l.first = n;
  l.len = x;
  return l;
}

/* Programs */

int ok_main(void) {
  vec v = vec_two(3);
  int r = 0;
  if (vec_reserve(&v, 10) && v.data) { v.data[1] = 4; r = v.data[0]; }
  vec_free(&v);
  return r;
}

int bad_after_free(void) {
  vec v = vec_two(3);
  int *p = v.data;
  vec_free(&v);
  return p ? *p : 0;
}

int bad_after_reserve(void) {
  vec v = vec_two(3);
  int *p = v.data;
  vec_reserve(&v, 10);
  int r = p ? *p : 0;
  vec_free(&v);
  return r;
}
