/* Two `if`s that ask the same about a field, or about another number in memory. They go the same way if nothing changes it in between. */

#include <stdlib.h>

struct inner { int deep; };
struct item { int ready; size_t len; struct inner in; struct item *next; unsigned first : 1, second : 1; };
union both { int number; char bytes[4]; };

int on, count;

void other(int n);

/* ---- Functions that are called in between. ---- */

int look(struct item *s) { return s->ready + 1; }
void change(struct item *s) { s->ready = 0; }

/* This one only writes to its own memory. */
char *make(int n) {
  char *q = malloc(1);
  if (!q) return 0;
  q[0] = (char) n;
  return q;
}

/* ---- These are right. ---- */

void same_field(struct item *s) {
  char *p;
  if (s->ready) p = malloc(10);
  if (s->ready) free(p);
}

void same_length(struct item *s) {
  char *p;
  if (s->len > 5) p = malloc(10);
  if (s->len <= 5) return;
  free(p);
}

void two_fields(struct item *s) {
  char *p;
  if (s->ready && s->len) p = malloc(10);
  if (s->ready && s->len) free(p);
}

void other_field(struct item *s) {
  char *p;
  if (s->ready) p = malloc(10);
  s->len = 1;
  s->in.deep = 3;
  if (s->ready) free(p);
}

void through_pointer(int *flag) {
  char *p;
  if (*flag) p = malloc(10);
  if (*flag) free(p);
}

void other_global(void) {
  char *p;
  if (on) p = malloc(10);
  count = 1;
  if (on) free(p);
}

/* `malloc` and `free` do not change the field, and neither do these functions. */
void calls_between(struct item *s) {
  char *p, *q;
  if (s->ready) p = make(3);
  look(s);
  q = malloc(10);
  free(q);
  if (s->ready) free(p);
}

/* The new memory cannot be where `s` points to, because the field was read before. */
void writes_to_new(struct item *s) {
  char *p;
  if (s->ready) {
    p = make(3);
    if (!p) return;
    p[0] = 2;
  }
  if (s->ready) free(p);
}

void loop_with_field(struct item *s, int n) {
  char *p;
  int i;
  for (i = 0; i < n; i++) {
    if (s->len > 3) p = malloc(10);
    look(s);
    if (s->len > 3) free(p);
    s->len++;
  }
}

void field_sum(struct item *s, size_t cap) {
  char *p;
  if (s->len + 1 > cap) p = malloc(10);
  if (s->len + 1 > cap) free(p);
}

/* The bits are in the same bytes, but they are different ones. */
void other_bit(struct item *s) {
  char *p;
  if (s->first) p = malloc(10);
  s->second = 1;
  if (s->first) free(p);
}

/* ---- These are wrong. ---- */

void field_sum_changed(struct item *s, size_t cap) {
  char *p;
  if (s->len + 1 > cap) p = malloc(10);
  s->len++;
  if (s->len + 1 > cap) free(p);
}

void set_between(struct item *s) {
  char *p;
  if (s->ready) p = malloc(10);
  s->ready = 1;
  if (s->ready) free(p);
}

void changed_by_call(struct item *s) {
  char *p;
  if (s->ready) p = malloc(10);
  change(s);
  if (s->ready) free(p);
}

/* `q` can point to the field. */
void set_by_pointer(struct item *s, int *q) {
  char *p;
  if (s->ready) p = malloc(10);
  *q = 1;
  if (s->ready) free(p);
}

void other_item(struct item *s) {
  char *p;
  if (s->ready) p = malloc(10);
  s = s->next;
  if (s->ready) free(p);
}

void other_next(struct item *s, struct item *t) {
  char *p;
  if (s->next->ready) p = malloc(10);
  s->next = t;
  if (s->next->ready) free(p);
}

/* `other` can change everything. */
void unknown_call(void) {
  char *p;
  if (on) p = malloc(10);
  other(1);
  if (on) free(p);
}

void opposite_field(struct item *s) {
  char *p;
  if (s->ready) p = malloc(10);
  if (!s->ready) free(p);
}

void same_bytes(union both *u) {
  char *p;
  if (u->number) p = malloc(10);
  u->bytes[0] = 1;
  if (u->number) free(p);
}

void only_first(struct item *s) {
  char *p;
  if (s->ready) p = malloc(10);
}

/* The field is not there any more. */
int after_free(void) {
  struct item *s = malloc(sizeof(struct item));
  int r = 0;
  if (!s) return 0;
  s->ready = count;
  if (s->ready) r = 1;
  free(s);
  if (s->ready) r = 2;
  return r;
}

/* ---- These are right, but they are reported too. ---- */

/* The memory was there before the field was read. */
void writes_to_old(struct item *s) {
  char *p, *q = malloc(10);
  if (!q) return;
  if (s->ready) p = malloc(10);
  q[0] = 1;
  if (s->ready) free(p);
  free(q);
}

int main(void) { return 0; }
