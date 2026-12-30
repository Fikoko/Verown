/* Functions that make a structure empty, and use others for its parts.

   As in init_fields.c, a program that returns early loses nothing, because there is nothing in the structure yet. */

typedef unsigned long size_t;
extern void *malloc(size_t n);
extern void free(void *p);

struct point { int x, y; };
struct buf { int len; char *data; };
struct doc { struct point at; struct buf body; int pages; };
struct shelf { int id; struct doc doc; int count; };

void buf_init(struct buf *b) { b->len = 0; b->data = 0; }
void point_init(struct point *p, int x, int y) { p->x = x; p->y = y; }

/* A part of the structure is made empty by another function. */
void doc_init(struct doc *d) { buf_init(&d->body); d->pages = 0; }

/* Another part, that has no pointer, is given to a function too. */
void doc_place(struct doc *d, int x) { point_init(&d->at, x, x + 1); d->pages = 1; buf_init(&d->body); }

/* Two levels. */
void shelf_init(struct shelf *s, int id) { s->id = id; doc_init(&s->doc); s->count = 0; }

/* The whole structure goes on to another function. */
void doc_reset(struct doc *d) { doc_init(d); d->pages = 5; }

/* These leave memory in it, or may. */
void buf_full(struct buf *b) { b->len = 8; b->data = malloc(8); }
void doc_full(struct doc *d) { d->pages = 0; buf_full(&d->body); }

void buf_clear(struct buf *b) { free(b->data); b->data = 0; b->len = 0; }
void doc_clear(struct doc *d) { buf_clear(&d->body); d->pages = 0; }
void shelf_clear(struct shelf *s) { doc_clear(&s->doc); }

int ok_doc(int n) {
  struct doc d;
  doc_init(&d);
  if (n < 0) return 0;
  doc_clear(&d);
  return n;
}
int ok_place(int n) {
  struct doc d;
  doc_place(&d, n);
  if (n < 0) return 0;
  doc_clear(&d);
  return n;
}
int ok_shelf(int n) {
  struct shelf s;
  shelf_init(&s, 1);
  if (n < 0) return 0;
  shelf_clear(&s);
  return n;
}
int ok_reset(int n) {
  struct doc d;
  doc_reset(&d);
  if (n < 0) return 0;
  doc_clear(&d);
  return n;
}
/* The structure is inside a variable. */
int ok_inside(int n) {
  struct shelf s;
  doc_init(&s.doc);
  if (n < 0) return 0;
  doc_clear(&s.doc);
  return n;
}
/* Something is put in it later, and released. */
int ok_filled(int n) {
  struct shelf s;
  shelf_init(&s, 1);
  if (n < 0) return 0;
  buf_full(&s.doc.body);
  shelf_clear(&s);
  return n;
}

/* The function that is called for the part leaves memory there. */
int leak_full(int n) {
  struct doc d;
  doc_full(&d);
  if (n < 0) return 0;
  doc_clear(&d);
  return n;
}
/* The program returns after something was put in it. */
int leak_filled(int n) {
  struct shelf s;
  shelf_init(&s, 1);
  buf_full(&s.doc.body);
  if (n < 0) return 0;
  shelf_clear(&s);
  return n;
}
/* What was there is overwritten. */
int leak_again(int n) {
  struct doc d;
  doc_full(&d);
  doc_init(&d);
  return n;
}
