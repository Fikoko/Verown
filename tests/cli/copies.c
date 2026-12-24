/* Structures that are copied: as elements of a vector, as arguments and as results. A copy of a structure
   without pointers brings none. The functions that start with bad_ copy more than that, or too late.
   Those that start with strict_ are correct, but rejected. */

#include <stdlib.h>

typedef struct { int x, y; } point;
typedef struct { char tag; double at; point corners[4]; char name[5]; long id; } shape;   /* with gaps */
typedef struct { _Bool some; shape value; } maybe;
typedef struct { shape *items; int len, cap; } vec;

typedef struct { point at; int *owner; } linked;          /* these contain pointers, or could */
typedef union { int *pointer; long number; } either;
typedef struct { char tag; either value; } tagged;

vec vec_with(int cap)
{
  vec v;
  v.items = malloc(cap * sizeof(shape));
  v.len = 0;
  v.cap = v.items ? cap : 0;
  return v;
}

int vec_push(vec *v, shape s)
{
  if (v->len >= v->cap) return 0;
  v->items[v->len++] = s;
  return 1;
}

maybe vec_pop(vec *v)
{
  maybe m;
  m.some = 0;
  if (v->len == 0) return m;
  m.some = 1;
  m.value = v->items[--v->len];
  return m;
}

shape shape_moved(shape s, point by)
{
  int i;
  shape r = s;
  for (i = 0; i < 4; i++) { r.corners[i].x += by.x; r.corners[i].y += by.y; }
  r.corners[0] = by;
  return r;
}

void vec_free(vec *v) { if (!v) return; free(v->items); v->items = NULL; v->len = 0; v->cap = 0; }

/* The copy contains the pointer. */
linked kept;
void bad_keep(linked l) { kept = l; }
void bad_put(linked *to, linked l) { *to = l; }

/* Nothing is known of a union, so this is not proved. */
void bad_put_union(tagged *to, tagged t) { *to = t; }

/* The variable has another type than the copy. */
void bad_put_cast(point *to, const linked *l) { *to = *(const point *) &l->owner; }

/* Stores the pointer in the gaps of the structure, or in its numbers. */
void bad_hide_array(shape *s, vec *v) { *(shape **) s->corners = v->items; }

int ok_main(void)
{
  vec v = vec_with(2);
  shape s = { 'a', 0.5, { { 1, 2 } }, "abc", 7 };
  point p = { 3, 4 };
  maybe m;
  if (v.cap > 0) { v.items[0] = s; v.len++; s.id = v.items[0].id; }
  s = shape_moved(s, p);
  vec_push(&v, s);
  m = vec_pop(&v);
  vec_free(&v);
  return m.some ? (int) m.value.id : 0;
}

/* Programs may copy a whole structure from memory that they own, or a part of one. */
int ok_copy(void)
{
  vec v = vec_with(2);
  shape s, *first;
  point p = { 0, 0 };
  if (v.cap > 1) {
    v.items[0].id = 1;
    s = v.items[0];
    v.items[1] = v.items[0];
    first = v.items;
    p = first->corners[2];
    s.corners[1] = v.items[1].corners[0];
  }
  vec_free(&v);
  return p.x;
}

/* The copy is still there when the memory is not. */
int ok_outlives(void)
{
  shape *s = malloc(sizeof(shape)), r;
  if (!s) return 1;
  s->id = 1;
  r = *s;
  free(s);
  return (int) r.id;
}

/* The same for arguments. This function has no signature. */
static long sum(shape s, point p) { s.id += p.x; return s.id + p.y; }
int ok_arguments(void)
{
  vec v = vec_with(2);
  long n = 0;
  if (v.cap > 1) {
    v.items[0].id = 1;
    v.len = 1;
    n = sum(v.items[0], v.items[0].corners[1]);
    vec_push(&v, v.items[0]);
  }
  vec_free(&v);
  return (int) n;
}

/* These copy too late: from memory that is released, or into it. */
int bad_copy(void)
{
  shape *s = malloc(sizeof(shape)), r;
  if (!s) return 1;
  s->id = 1;
  free(s);
  r = *s;
  return (int) r.id;
}

int bad_copy_field(void)
{
  vec v = vec_with(2);
  shape *first;
  point p;
  if (v.cap == 0) return 1;
  first = v.items;
  vec_free(&v);
  p = first->corners[2];
  return p.x;
}

int bad_copy_into(void)
{
  shape *s = malloc(sizeof(shape)), r;
  if (!s) return 1;
  r.id = 1;
  free(s);
  *s = r;
  return 0;
}

int bad_argument(void)
{
  shape *s = malloc(sizeof(shape));
  point p = { 3, 4 };
  if (!s) return 1;
  s->id = 1;
  free(s);
  return (int) sum(*s, p);
}

/* Nothing is wrong here, but the structure has a pointer in it, or could have one. Programs may not load
   pointers from memory that they own. */
int strict_copy_pointer(void)
{
  linked *l = malloc(sizeof(linked)), m;
  if (!l) return 1;
  l->owner = NULL;
  m = *l;
  free(l);
  return m.owner == NULL;
}

int strict_copy_union(void)
{
  tagged *t = malloc(sizeof(tagged)), u;
  if (!t) return 1;
  t->tag = 1;
  u = *t;
  free(t);
  return u.tag;
}

/* The structure is read when the function is called. That is too late here. */
int bad_released(void)
{
  shape *s = malloc(sizeof(shape)), r;
  point p = { 3, 4 };
  if (!s) return 1;
  s->id = 1;
  free(s);
  r = shape_moved(*s, p);
  return r.tag;
}

/* The signature of ignores calls its argument untracked, but the argument is a vector that owns something. */
void ignores(vec v) { }
int bad_untracked(void)
{
  vec v = vec_with(2);
  ignores(v);
  vec_free(&v);
  return 0;
}

int main(void) { return ok_main(); }
