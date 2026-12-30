/* Functions that update or clear a structure with a pointer that is in a structure inside, or not at its start. */
#include <stdlib.h>
#include <string.h>

struct buf { int len; char *data; };
struct doc { int id; struct buf body; int pages; };
struct shelf { long number; struct doc doc; };

/* The pointer is directly in the structure, after a number. */
void ok_flat_clear(struct buf *b) { free(b->data); b->data = 0; b->len = 0; }
void ok_flat_replace(struct buf *b, int n) { free(b->data); b->data = malloc(n + 1); b->len = n; }

/* The pointer is in a structure inside. */
void ok_clear(struct doc *d) {
  free(d->body.data);
  d->body.data = 0;
  d->body.len = 0;
}
void ok_replace(struct doc *d, int n) {
  free(d->body.data);
  d->body.data = malloc(n + 1);
  d->body.len = n;
}
void ok_grow(struct doc *d, int n) {
  char *t;
  if (n <= d->body.len) return;
  t = realloc(d->body.data, n + 1);
  if (!t) return;
  d->body.data = t;
  d->body.len = n;
}
void ok_count(struct doc *d, int n) { d->id = n; d->body.len = n; d->pages = n; }
void ok_shelf(struct shelf *s, int n) {
  free(s->doc.body.data);
  s->doc.body.data = 0;
  s->doc.body.data = malloc(n + 1);
  s->number = n;
}
/* Programs that use them. */
char *ok_use(int n) {
  struct doc d;
  d.body.data = malloc(n + 1);
  d.body.len = n;
  d.id = 0;
  d.pages = 0;
  ok_grow(&d, 2 * n);
  ok_replace(&d, 3 * n);
  return d.body.data;
}
void ok_use_clear(int n) {
  struct doc d;
  d.body.data = malloc(n + 1);
  d.body.len = n;
  d.id = 0;
  d.pages = 0;
  ok_count(&d, n);
  ok_clear(&d);
}

/* The structure inside is given to a function that updates it. */
void ok_inner(struct doc *d, int n) { ok_flat_replace(&d->body, n); d->pages = n; }

/* Right, but reported as a leak. The old pointer is kept in a variable, and put back if there is no memory. */
int late_put_back(struct doc *d, int n) {
  char *old = d->body.data;
  d->body.data = malloc(n + 1);
  if (!d->body.data) { d->body.data = old; return 0; }
  free(old);
  d->body.len = n;
  return 1;
}

/* Wrong. */
void leak_use(int n) {
  struct doc d;
  d.body.data = malloc(n + 1);
  d.body.len = n;
  d.id = 0;
  d.pages = 0;
  ok_replace(&d, n);
}
void leak_clear(struct doc *d) { d->body.data = 0; d->body.len = 0; }
void leak_replace(struct doc *d, int n) { d->body.data = malloc(n + 1); d->body.len = n; }
void bad_dangling(struct doc *d, int n) { free(d->body.data); d->body.len = n; }
void bad_literal(struct doc *d, int n) { free(d->body.data); d->body.data = "none"; d->body.len = n; }
void bad_middle(struct doc *d, int n) {
  char *t = malloc(n + 1);
  free(d->body.data);
  d->body.data = t + 1;
}
void bad_clear(struct doc *d) { free(d->body.data); d->body.len = 0; }
void bad_twice(struct doc *d, int n) {
  free(d->body.data);
  free(d->body.data);
  d->body.data = malloc(n + 1);
}
void bad_early(struct shelf *s, int n) {
  free(s->doc.body.data);
  if (n > 5) return;
  s->doc.body.data = 0;
}
