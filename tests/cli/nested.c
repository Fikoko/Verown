/* Functions that fill a structure with a pointer that is in a structure inside. */
#include <stdlib.h>

struct buf { int len; char *data; };
struct doc { int id; struct buf body; int pages; };
struct shelf { long number; struct doc doc; };
struct two { struct buf first; struct buf second; };

struct buf make_buf(int n) { struct buf b; b.data = malloc(n + 1); b.len = n; return b; }
struct doc make_doc(int n) {
  struct doc d;
  d.body.data = malloc(n + 1);
  d.body.len = n;
  d.id = 1;
  d.pages = 0;
  return d;
}
struct shelf make_shelf(int n) {
  struct shelf s;
  s.doc.body.data = malloc(n + 1);
  s.doc.id = n;
  return s;
}
void fill_doc(struct doc *d, int n);
struct two fill_two(int n);
int count(int n) { return n + 1; }

char *ok_doc(int n) {
  struct doc d = make_doc(n);
  return d.body.data;
}
char *ok_shelf(int n) {
  struct shelf s = make_shelf(n);
  s.number = count(n);
  return s.doc.body.data;
}
char *ok_filled(int n) {
  struct doc d;
  fill_doc(&d, n);
  d.pages = 3;
  return d.body.data;
}
int ok_test(int n) {
  struct doc d;
  fill_doc(&d, n);
  if (!d.body.data) return 1;
  free(d.body.data);
  return 0;
}
char *ok_part(int n) {
  struct doc d = make_doc(n);
  struct buf b = d.body;
  return b.data;
}
char *ok_assembled(int n) {
  struct doc d;
  d.body = make_buf(n);
  d.id = 2;
  return d.body.data;
}
char *ok_loop(int n) {
  struct doc d = make_doc(n);
  int i;
  for (i = 0; i < n; i++) d.pages = d.pages + 1;
  return d.body.data;
}

/* Right, but reported: with two pointers, it is not known which of them is new. */
char *late_two(int n) {
  struct two t = fill_two(n);
  return t.second.data;
}

int leak_doc(int n) {
  struct doc d = make_doc(n);
  return d.pages;
}
char *leak_shelf(int n) {
  struct shelf s = make_shelf(n);
  s.doc.body.data = NULL;
  return s.doc.body.data;
}
int leak_test(int n) {
  struct doc d;
  fill_doc(&d, n);
  if (d.body.data) return 1;
  free(d.body.data);
  return 0;
}
char *leak_part(int n) {
  struct doc d = make_doc(n);
  struct buf b;
  b.data = NULL;
  b.len = 0;
  d.body = b;
  return d.body.data;
}
char *leak_early(int n) {
  struct doc d = make_doc(n);
  if (n > 5) return NULL;
  return d.body.data;
}
char *leak_again(int n) {
  struct doc d = make_doc(n);
  d = make_doc(n);
  return d.body.data;
}

/* Functions that fill the structure of their caller. They must write all of it. */

void ok_start(struct doc *d, int n) {
  struct doc x;
  x.body.data = malloc(n + 1);
  *d = x;
  d->body.len = d->body.data ? n : 0;
}
void ok_moved(struct shelf *s, int n) {
  char *t = malloc(n + 1);
  struct shelf x;
  x.doc.body.data = NULL;
  *s = x;
  s->doc.body.data = t;
}
void leak_twice(struct doc *d, int n) {
  struct doc x;
  x.body.data = malloc(n + 1);
  *d = x;
  d->body.data = malloc(n + 2);
}
void leak_unused(struct shelf *s, int n) {
  char *t = malloc(n + 1);
  struct shelf x;
  x.doc.body.data = NULL;
  *s = x;
  if (n > 5) s->doc.body.data = t;
}

/* These leave a pointer that must not be released. */
void bad_dangling(struct doc *d, int n) {
  struct doc x;
  x.body.data = malloc(n + 1);
  *d = x;
  free(x.body.data);
}
void bad_literal(struct doc *d, int n) {
  struct doc x;
  x.body.data = "none";
  *d = x;
}
void bad_middle(struct shelf *s, int n) {
  char *t = malloc(n + 2);
  struct shelf x;
  x.doc.body.data = t + 1;
  *s = x;
}
struct doc bad_copy(int n) {
  struct doc d = make_doc(n);
  free(d.body.data);
  return d;
}
