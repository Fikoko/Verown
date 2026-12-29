/* Functions that give a structure inside their own structure to another function, which updates or clears it. */
#include <stdlib.h>

struct buf { int len; char *data; };
struct doc { int id; struct buf body; int pages; };
struct shelf { long number; struct doc doc; };
struct pair { struct buf left; struct buf right; };

void buf_clear(struct buf *b) { free(b->data); b->data = 0; b->len = 0; }
void buf_set(struct buf *b, int n) { free(b->data); b->data = malloc(n + 1); b->len = n; }

/* The structure inside is updated by its own function. */
void ok_clear(struct doc *d) { buf_clear(&d->body); d->pages = 0; }
void ok_set(struct doc *d, int n) { buf_set(&d->body, n); d->pages = n; }
void ok_if(struct doc *d, int n) { if (n > d->body.len) buf_set(&d->body, n); d->id = n; }
void ok_then_free(struct doc *d, int n) {
  buf_set(&d->body, n);
  free(d->body.data);
  d->body.data = 0;
}
/* Two levels, one at a time or both at once. */
void ok_shelf_clear(struct shelf *s) { ok_clear(&s->doc); }
void ok_shelf(struct shelf *s, int n) { ok_set(&s->doc, n); s->number = n; }
void ok_deep(struct shelf *s, int n) { buf_set(&s->doc.body, n); }
/* A program that uses them. */
int ok_use(int n) {
  struct shelf s;
  s.doc.body.data = 0;
  s.doc.body.len = 0;
  s.doc.id = 0;
  s.doc.pages = 0;
  s.number = 0;
  ok_shelf(&s, n);
  ok_deep(&s, 2 * n);
  n = s.doc.body.len;
  ok_shelf_clear(&s);
  return n;
}

/* Right, but not proved. After it was cleared, the same structure is updated again. */
void late_again(struct doc *d, int n) { buf_clear(&d->body); buf_set(&d->body, n); }
/* The structure inside a variable is updated, not the whole variable. */
int late_direct(int n) {
  struct doc d;
  d.body.data = 0;
  d.body.len = 0;
  buf_set(&d.body, n);
  buf_clear(&d.body);
  return n;
}
/* A structure with two pointers. */
void late_pair(struct pair *p, int n) { buf_set(&p->right, n); }

/* Wrong. The memory is lost. */
void leak_lost(struct doc *d, int n) { d->body.data = 0; buf_set(&d->body, n); }
/* It says that it clears, but the structure has new memory at the end. */
void leak_clear(struct doc *d, int n) { buf_set(&d->body, n); }
/* Nothing is cleared for some numbers. */
void leak_some(struct doc *d) { if (d->pages > 0) buf_clear(&d->body); }
/* A program that does not clear it. */
int leak_use(int n) {
  struct shelf s;
  s.doc.body.data = 0;
  s.doc.body.len = 0;
  s.doc.id = 0;
  s.doc.pages = 0;
  s.number = 0;
  ok_deep(&s, n);
  return n;
}
/* The structure already has released memory when it is given to the function, which releases it again. */
void bad_before(struct doc *d, int n) { free(d->body.data); buf_set(&d->body, n); }
/* The memory is released after it was replaced, through an old copy. */
void bad_copy(struct doc *d, int n) { char *old = d->body.data; buf_set(&d->body, n); free(old); }
/* The memory is released, but the structure keeps the pointer. */
void bad_after(struct doc *d, int n) { buf_set(&d->body, n); free(d->body.data); }
/* The old memory is used after it was released. */
int bad_use(struct doc *d, int n) { char *old = d->body.data; buf_set(&d->body, n); return old[0]; }
/* The function gets an address that is not the start of the structure inside. */
void bad_shift(struct doc *d, int n) { buf_set((struct buf *)&d->body.len + 1, n); }
/* The claim says that it only looks. */
int bad_look(struct doc *d) { buf_clear(&d->body); return d->id; }
