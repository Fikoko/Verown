/* Functions that make a structure empty, field by field.

   A program that returns early, before it puts something in the structure, loses nothing. The tool has to know
   that such a function leaves no pointer there. */

typedef unsigned long size_t;
extern void *malloc(size_t n);
extern void free(void *p);

struct buf { int len; char *data; size_t cap; };
struct doc { int id; struct buf body; int pages; };

/* One by one. */
void one_init(struct buf *b) { b->len = 0; b->data = 0; b->cap = 0; }

/* All at once. The numbers go through a temporary. */
void chain_init(struct buf *b) { b->len = b->cap = 0; b->data = ((void *)0); }

/* The other fields may get anything. */
void cap_init(struct buf *b, int n) { b->cap = n * 2; b->data = 0; b->len = n; }

/* The pointer is in a structure inside. */
void doc_init(struct doc *d, int id) { d->id = id; d->body.data = 0; d->body.len = 0; d->body.cap = 0; d->pages = 1; }

/* First as a whole, and then one field again. */
void both_init(struct buf *b) { *b = (struct buf){0}; b->len = 1; }

/* These may leave memory there. */
void full_init(struct buf *b) { b->len = 7; b->data = malloc(8); b->cap = 8; }
void late_init(struct buf *b) { b->data = 0; b->len = 7; b->data = malloc(8); b->cap = 8; }

void buf_set(struct buf *b, int n) {
  free(b->data);
  b->data = malloc(n + 1);
  b->len = n;
}
void buf_clear(struct buf *b) { free(b->data); b->data = 0; b->len = 0; }
void doc_clear(struct doc *d) { free(d->body.data); d->body.data = 0; }

int ok_one(int n) {
  struct buf b;
  one_init(&b);
  if (n < 0) return 0;
  buf_set(&b, n);
  n = b.len;
  buf_clear(&b);
  return n;
}
int ok_chain(int n) {
  struct buf b;
  chain_init(&b);
  if (n < 0) return 0;
  buf_set(&b, n);
  buf_clear(&b);
  return n;
}
int ok_cap(int n) {
  struct buf b;
  cap_init(&b, n);
  if (n < 0) return 0;
  buf_set(&b, n);
  buf_clear(&b);
  return n;
}
int ok_doc(int n) {
  struct doc d;
  doc_init(&d, 4);
  if (n < 0) return 0;
  doc_clear(&d);
  return n;
}
int ok_both(int n) {
  struct buf b;
  both_init(&b);
  if (n < 0) return 0;
  buf_set(&b, n);
  buf_clear(&b);
  return n;
}
/* The structure is inside a variable. */
int ok_inside(int n) {
  struct doc d;
  one_init(&d.body);
  if (n < 0) return 0;
  buf_set(&d.body, n);
  buf_clear(&d.body);
  return n;
}
/* An empty structure is made empty again. */
int ok_again(int n) {
  struct buf b;
  one_init(&b);
  one_init(&b);
  return n;
}

/* The program returns early after it put something in the structure. */
int leak_set(int n) {
  struct buf b;
  one_init(&b);
  buf_set(&b, 5);
  if (n < 0) return 0;
  buf_clear(&b);
  return n;
}
/* What was there is overwritten. */
int leak_again(int n) {
  struct buf b;
  one_init(&b);
  buf_set(&b, 5);
  one_init(&b);
  return n;
}
/* These functions leave memory. */
int leak_full(int n) {
  struct buf b;
  full_init(&b);
  if (n < 0) return 0;
  buf_clear(&b);
  return n;
}
int leak_late(int n) {
  struct buf b;
  late_init(&b);
  if (n < 0) return 0;
  buf_clear(&b);
  return n;
}
