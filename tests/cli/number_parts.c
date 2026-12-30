/* Functions that work on a structure with an owned pointer, and give a part of it that has only numbers to another function. */

typedef unsigned long size_t;
extern void *malloc(size_t n);
extern void free(void *p);

struct point { int x, y; };
struct buf { int len; char *data; };
struct doc { struct point at; struct buf body; int pages; int marks[4]; };
struct shelf { int id; struct doc doc; struct point end; };

void point_init(struct point *p, int x, int y) { p->x = x; p->y = y; }
int point_sum(const struct point *p) { return p->x + p->y; }
void count_up(int *n) { *n = *n + 1; }
void marks_loop(int *m, int n) { int i; for (i = 0; i < n; i++) m[i] = 0; }
/* It gives a part of its own part to another function. */
void point_next(struct point *p) { count_up(&p->x); }

/* The three kinds of functions: they make the structure empty, clear it, or replace what is in it. */
void doc_init(struct doc *d, int x) { point_init(&d->at, x, x + 1); d->pages = 1; d->body.len = 0; d->body.data = 0; }
void doc_clear(struct doc *d) { free(d->body.data); d->body.data = 0; point_init(&d->at, 0, 0); }
void doc_fill(struct doc *d, int n) { point_init(&d->at, 0, 0); free(d->body.data); d->body.data = malloc(n); d->body.len = n; }

/* The part is after the pointer, and is a plain number. */
void doc_page(struct doc *d, int n) { count_up(&d->pages); free(d->body.data); d->body.data = malloc(n); count_up(&d->pages); }
void doc_next(struct doc *d, int n) { point_next(&d->at); free(d->body.data); d->body.data = malloc(n); }
int doc_sum(struct doc *d) { return point_sum(&d->at); }

/* Two levels, with one part on each side of the pointer. */
void shelf_init(struct shelf *s, int x) { point_init(&s->end, x, 0); doc_init(&s->doc, x); point_init(&s->doc.at, 0, 0); s->id = x; }
void shelf_fill(struct shelf *s, int n) { point_init(&s->end, n, 0); point_init(&s->doc.at, n, 0); free(s->doc.body.data); s->doc.body.data = malloc(n); }
void shelf_clear(struct shelf *s) { point_init(&s->end, 0, 0); doc_clear(&s->doc); }

int ok_doc(int n) {
  struct doc d;
  doc_init(&d, n);
  if (n < 0) return 0;
  doc_fill(&d, n);
  doc_page(&d, n);
  doc_next(&d, n);
  n = doc_sum(&d);
  doc_clear(&d);
  return n;
}
int ok_shelf(int n) {
  struct shelf s;
  shelf_init(&s, n);
  if (n < 0) return 0;
  shelf_fill(&s, n);
  shelf_clear(&s);
  return n;
}
/* The structure is a variable of the program itself. */
int ok_direct(int n) {
  struct doc d;
  d.body.data = malloc(n);
  point_init(&d.at, n, 1);
  d.pages = 0;
  count_up(&d.pages);
  n = point_sum(&d.at);
  free(d.body.data);
  return n;
}

/* What was put in is lost. */
int leak_doc(int n) {
  struct doc d;
  doc_init(&d, n);
  doc_fill(&d, 8);
  if (n < 0) return 0;
  doc_clear(&d);
  return n;
}
int leak_again(int n) {
  struct doc d;
  doc_init(&d, n);
  doc_fill(&d, n);
  doc_init(&d, n);
  return n;
}

/* Wrong: they use what they have released. */
int peek_text(struct buf *b) { return b->data[0]; }
void wrong_clear(struct doc *d) { free(d->body.data); d->pages = peek_text(&d->body); d->body.data = 0; }
/* The same, but the function gets a part that has only numbers, and finds the pointer behind it. */
int point_peek(struct point *p) { return ((struct doc *)p)->body.data[0]; }
void wrong_peek(struct doc *d) { free(d->body.data); d->pages = point_peek(&d->at); d->body.data = 0; }
/* Wrong: the function overwrites the pointer behind its part, so the old memory is lost. */
void point_wide(struct point *p) { ((struct doc *)p)->body.data = 0; }
void wrong_fill(struct doc *d, int n) { point_wide(&d->at); free(d->body.data); d->body.data = malloc(n); }
/* Wrong: the old memory is not released. */
void wrong_lost(struct doc *d, int n) { point_init(&d->at, 0, 0); d->body.data = malloc(n); }
int wrong_direct(int n) {
  struct doc d;
  d.body.data = malloc(n);
  free(d.body.data);
  return point_peek(&d.at);
}

/* Right, but not proved. The first function writes at a place that depends on a number, so it could be anywhere in the structure. The second one
   uses a part of a structure after the release of what is in another part: the signature of point_sum does not say that it stays in its part. */
void late_marks(struct doc *d, int n) { marks_loop(d->marks, 4); free(d->body.data); d->body.data = malloc(n); }
int late_sum(int n) {
  struct doc d;
  d.body.data = malloc(n);
  point_init(&d.at, n, 1);
  free(d.body.data);
  return point_sum(&d.at);
}
