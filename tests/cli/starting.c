/* Structures that start with the pointer they own. The leak check knows that they own nothing when that
   pointer is null, and which functions leave them empty. It must report the `leak_` ones, and only those.
   starting.v is the output of: clightgen -fstruct-passing starting.c */

typedef unsigned long size_t;
void *malloc(size_t n);
void *realloc(void *p, size_t n);
void free(void *p);

#define NULL ((void *)0)

typedef struct { int *data; size_t len, cap; } vec;

/* Here the pointer that the structure owns is not the first one. */
typedef struct { char *name; int *data; } named;

vec vec_init(void) { vec v; v.data = NULL; v.len = 0; v.cap = 0; return v; }

/* This looks empty, but it is not always. */
vec vec_first(int x)
{
  vec v; v.data = malloc(sizeof(int)); v.len = 0; v.cap = 0;
  if (v.data) { v.data[0] = x; v.len = 1; v.cap = 1; }
  return v;
}

_Bool vec_push(vec *v, int x)
{
  if (v->len == v->cap) {
    size_t cap = v->cap * 2 + 1;
    int *p = realloc(v->data, cap * sizeof(int));
    if (!p) return 0;
    v->data = p; v->cap = cap;
  }
  v->data[v->len++] = x;
  return 1;
}

size_t vec_len(const vec *v) { return v->len; }

/* Forgets the items without releasing them, although its signature says that it only uses the vector. */
void vec_forget(vec *v) { v->data = NULL; v->len = 0; v->cap = 0; }

void vec_free(vec *v) { free(v->data); v->data = NULL; v->len = 0; v->cap = 0; }

named named_make(void) { named n; n.name = NULL; n.data = malloc(sizeof(int)); return n; }
void named_free(named *n) { free(n->data); n->data = NULL; n->name = NULL; }

/* Never filled. */
int ok_empty(void) { vec v = vec_init(); return (int)v.len; }

/* The push failed, so there is nothing to release. */
int ok_test(void)
{
  vec v = vec_init();
  vec_push(&v, 1);
  if (v.data == NULL) return 1;
  vec_free(&v);
  return 0;
}

int ok_test_not(void)
{
  vec v = vec_first(1);
  if (!v.data) return 1;
  vec_free(&v);
  return 0;
}

int ok_test_then(void)
{
  vec v = vec_first(1);
  if (v.data) vec_free(&v);
  return 0;
}

/* Changes to the other fields do not matter, nor does another vector. */
int ok_other_fields(void)
{
  vec v = vec_first(1), w = vec_first(2);
  int n = 0;
  v.len = 0;
  vec_free(&w);
  if (v.data == NULL) return 1;
  n = v.data[0];
  vec_free(&v);
  return n;
}

/* The test is the wrong way round. */
int leak_test_wrong(void)
{
  vec v = vec_first(1);
  if (v.data != NULL) return 1;
  vec_free(&v);
  return 0;
}

/* The wrong field. */
int leak_test_length(void)
{
  vec v = vec_first(1);
  if (v.len == 1) return 1;
  vec_free(&v);
  return 0;
}

/* Here the length is 0 only if there was no memory. */
int ok_test_length(void)
{
  vec v = vec_first(1);
  if (v.len == 0) return 1;
  vec_free(&v);
  return 0;
}

/* The wrong vector. */
int leak_test_other(void)
{
  vec v = vec_first(1), w = vec_init();
  if (w.data == NULL) return 1;
  vec_free(&v);
  return 0;
}

/* The wrong pointer: that the name is null says nothing about the data. */
int leak_test_name(void)
{
  named n = named_make();
  if (n.name == NULL) return 1;
  named_free(&n);
  return 0;
}

/* The program itself clears the pointer before the test. */
int leak_cleared(void)
{
  vec v = vec_first(1);
  v.data = NULL;
  if (v.data == NULL) return 1;
  vec_free(&v);
  return 0;
}

/* As before, with the whole vector. */
int leak_overwritten(void)
{
  vec v = vec_first(1), w = vec_init();
  v = w;
  if (v.data == NULL) return 1;
  vec_free(&v);
  return 0;
}

/* Another function clears it. */
int leak_forgotten(void)
{
  vec v = vec_first(1);
  vec_forget(&v);
  if (v.data == NULL) return 1;
  vec_free(&v);
  return 0;
}

/* Through a pointer to the vector. */
int leak_through_pointer(void)
{
  vec v = vec_first(1); vec *p = &v;
  p->data = NULL;
  if (v.data == NULL) return 1;
  vec_free(&v);
  return 0;
}

/* It was empty, but then something was pushed. */
int leak_pushed(void)
{
  vec v = vec_init();
  vec_push(&v, 1);
  return 0;
}

/* The vector is not empty because an earlier one was. */
int leak_again(void)
{
  vec v = vec_first(1);
  if (v.data == NULL) return 1;
  vec_free(&v);
  v = vec_first(2);
  return 0;
}

/* Returns early after another check failed. */
int leak_early(void)
{
  vec v = vec_first(1);
  if (vec_len(&v) != 2) return 1;
  vec_free(&v);
  return 0;
}

/* This check only fails if there was no memory. */
int ok_early(void)
{
  vec v = vec_first(1);
  if (vec_len(&v) != 1) return 1;
  vec_free(&v);
  return 0;
}

/* A function that gets a vector, and one that tests the pointer of its own. For the first, the
   leak check does not use what the test says, so the tool does not say that it leaks nothing either. */
void fill(vec *v) { vec_push(v, 1); vec_push(v, 2); }

int tested(void)
{
  vec v = vec_first(1);
  if (!v.data) return 1;
  vec_free(&v);
  return 0;
}

int both(void)
{
  vec v = vec_first(1);
  fill(&v);
  vec_free(&v);
  return tested();
}
