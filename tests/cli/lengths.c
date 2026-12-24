/* A 64-bit number can be a pointer. The length of a vector never is one, if every function keeps
   pointers out of the number fields. The functions that start with bad_ do not, or return a pointer as a number. */

#include <stdlib.h>

typedef struct { int *items; unsigned long len, cap; } vec;
typedef struct { vec inner; unsigned long uses; } counted;      /* a structure in a structure */
typedef struct { long start, end; } range;
typedef union { int *pointer; unsigned long number; } either;

unsigned long vec_len(const vec *v) { return v ? v->len : 0; }
unsigned long vec_left(const vec *v) { return v->cap - v->len; }
unsigned long counted_len(const counted *c) { return c->inner.len + c->uses; }

vec vec_with(unsigned long cap)
{
  vec v;
  v.items = malloc(cap * sizeof(int));
  v.len = 0;
  v.cap = v.items ? cap : 0;
  return v;
}

/* Nothing to report: Clight does not define this sum, so no pointer is ever returned. */
unsigned long undefined_sum(const vec *v) { return v->len + (unsigned long) v->items; }

/* Structures as arguments: the function gets a copy. */
unsigned long vec_len_of(vec v) { return v.len; }
unsigned long vec_len_of_copy(const vec *v) { return vec_len_of(*v); }
long range_size(range r) { return r.end - r.start; }

void vec_set_len(vec *v, unsigned long n) { if (n <= v->cap) v->len = n; }
void vec_free(vec *v) { if (!v) return; free(v->items); v->items = NULL; v->len = 0; v->cap = 0; }

/* The pointer itself, as a number. */
unsigned long bad_len_pointer(const vec *v) { return (unsigned long) v->items; }

/* Hides it where the length should be, so that vec_len would return it. */
void bad_hide(vec *v) { v->len = (unsigned long) v->items; }
void bad_hide_cast(vec *v) { *(int **) &v->len = v->items; }
void bad_hide_call(vec *v) { vec_set_len(v, (unsigned long) v->items); }
vec bad_hide_result(const vec *v) { vec w; w.items = NULL; w.cap = 0; w.len = (unsigned long) v->items; return w; }

/* Reads it with another type. */
unsigned long bad_read_cast(const vec *v) { return *(const unsigned long *) v; }
unsigned long bad_read_struct(const vec *v) { return ((const range *) v)->start; }
unsigned long bad_read_union(const vec *v) { either e; e.pointer = v->items; return e.number; }

int ok_main(void)
{
  vec v = vec_with(4);
  range r;
  unsigned long n;
  r.start = 0; r.end = 3;
  vec_set_len(&v, v.cap - 1);
  n = vec_len(&v) + vec_len_of(v) + range_size(r);
  if (v.len > 0) v.items[v.len - 1] = 1;
  vec_free(&v);
  return n > 5;
}

/* The program must keep pointers out of these fields as well, */
int bad_store(void)
{
  vec v = vec_with(4);
  v.len = (unsigned long) v.items;
  vec_free(&v);
  return 0;
}

/* and not give them to functions as numbers. */
int bad_argument(void)
{
  vec v = vec_with(4);
  vec_set_len(&v, (unsigned long) v.items);
  vec_free(&v);
  return 0;
}

int main(void) { return ok_main(); }
