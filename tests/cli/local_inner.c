/* Programs with a local structure that give a structure inside it to a function, which fills, updates or clears it. */
#include <stdlib.h>

struct buf { int len; char *data; };
struct doc { int id; struct buf body; int pages; };
struct shelf { long number; struct doc doc; };
struct pair { struct buf left; struct buf right; };
union any { struct buf buf; long numbers[2]; };
struct box { int kind; union any any; };

void buf_init(struct buf *b) { b->data = 0; b->len = 0; }
void buf_empty(struct buf *b) { *b = (struct buf){0}; }
void buf_clear(struct buf *b) { free(b->data); b->data = 0; b->len = 0; }
void buf_set(struct buf *b, int n) { free(b->data); b->data = malloc(n + 1); b->len = n; }
int buf_first(const struct buf *b) { return b->data ? b->data[0] : 0; }

/* A structure inside a local variable. */
int ok_program(int n) {
  struct doc d;
  buf_init(&d.body);
  d.id = 1;
  buf_set(&d.body, n);
  n = buf_first(&d.body);
  buf_clear(&d.body);
  return n + d.id;
}
/* Two levels. */
int ok_deep(int n) {
  struct shelf s = {0};
  buf_set(&s.doc.body, n);
  buf_set(&s.doc.body, 2 * n);
  buf_clear(&s.doc.body);
  return s.doc.pages;
}
int ok_loop(int n) {
  struct doc d;
  int i;
  buf_init(&d.body);
  for (i = 0; i < n; i++) buf_set(&d.body, i);
  buf_clear(&d.body);
  return n;
}
/* Nothing is lost here: the structure inside is still empty. */
int ok_early(int n) {
  struct shelf s;
  buf_empty(&s.doc.body);
  if (n < 0) return 0;
  buf_set(&s.doc.body, n);
  buf_clear(&s.doc.body);
  return n;
}
/* What the structure inside holds is released, or returned. */
int ok_free(int n) {
  struct doc d;
  buf_init(&d.body);
  buf_set(&d.body, n);
  free(d.body.data);
  return n;
}
char *ok_return(int n) {
  struct doc d;
  buf_init(&d.body);
  buf_set(&d.body, n);
  return d.body.data;
}
/* The same in a function that has its own container. */
void ok_both(struct buf *out, int n) {
  struct doc d;
  buf_init(&d.body);
  buf_set(&d.body, n);
  buf_set(out, d.body.len);
  buf_clear(&d.body);
}

/* Right, but reported. This is only known for an empty structure that is written as a whole, as in [buf_empty]. */
int late_early(int n) {
  struct shelf s;
  buf_init(&s.doc.body);
  if (n < 0) return 0;
  buf_set(&s.doc.body, n);
  buf_clear(&s.doc.body);
  return n;
}
/* Right, but not supported. A structure with two pointers. */
int late_pair(int n) {
  struct pair p;
  buf_init(&p.left);
  buf_init(&p.right);
  buf_set(&p.right, n);
  buf_clear(&p.right);
  return n;
}
/* A structure in a union. */
int late_union(int n) {
  struct box b;
  buf_init(&b.any.buf);
  buf_set(&b.any.buf, n);
  buf_clear(&b.any.buf);
  return n;
}

/* Wrong. The memory is never released. */
int leak_end(int n) {
  struct doc d;
  buf_init(&d.body);
  buf_set(&d.body, n);
  return n;
}
int leak_early(int n) {
  struct doc d;
  buf_init(&d.body);
  buf_set(&d.body, n);
  if (n > 5) return 1;
  buf_clear(&d.body);
  return 0;
}
/* This function does not leave an empty structure. */
void buf_full(struct buf *b) { b->data = malloc(8); b->len = 7; }
int leak_full(int n) {
  struct doc d;
  buf_full(&d.body);
  if (n < 0) return 0;
  buf_clear(&d.body);
  return n;
}
/* The structure is made empty again, without releasing what it holds. */
int leak_again(int n) {
  struct doc d;
  buf_init(&d.body);
  buf_set(&d.body, n);
  buf_init(&d.body);
  buf_clear(&d.body);
  return n;
}
/* The field is overwritten. */
int leak_field(int n) {
  struct doc d;
  buf_init(&d.body);
  buf_set(&d.body, n);
  d.body.data = 0;
  buf_clear(&d.body);
  return n;
}
/* One structure is cleared, but not the other one. */
int leak_other(int n) {
  struct doc d, e;
  buf_init(&d.body);
  buf_init(&e.body);
  buf_set(&d.body, n);
  buf_set(&e.body, n);
  buf_clear(&d.body);
  return n;
}
/* The other structure of two is lost if the tool thinks that there is only one. */
void leak_pair(int n) {
  struct pair p;
  buf_init(&p.left);
  buf_init(&p.right);
  buf_set(&p.left, n);
  buf_set(&p.right, n);
  buf_clear(&p.right);
}
/* The memory is used or released after it was released. */
int bad_use(int n) {
  struct doc d;
  char *p;
  buf_init(&d.body);
  buf_set(&d.body, n);
  p = d.body.data;
  buf_clear(&d.body);
  return p[0];
}
int bad_old(int n) {
  struct doc d;
  char *p;
  buf_init(&d.body);
  buf_set(&d.body, n);
  p = d.body.data;
  buf_set(&d.body, 2 * n);
  n = p[0];
  buf_clear(&d.body);
  return n;
}
void bad_twice(int n) {
  struct doc d;
  buf_init(&d.body);
  buf_set(&d.body, n);
  free(d.body.data);
  buf_clear(&d.body);
}
/* A copy of the structure is cleared, too. */
void bad_copy(int n) {
  struct doc d, e;
  buf_init(&d.body);
  buf_set(&d.body, n);
  e = d;
  buf_clear(&e.body);
  buf_clear(&d.body);
}
/* The memory goes to the caller in a container, and is released. */
void bad_both(struct buf *out, int n) {
  struct doc d;
  buf_init(&d.body);
  buf_set(&d.body, n);
  free(out->data);
  out->data = d.body.data;
  buf_clear(&d.body);
}
