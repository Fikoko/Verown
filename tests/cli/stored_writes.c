/* Functions that write to memory that they have just stored in a structure. */

void *malloc(unsigned long);
void free(void *);
char *strcpy(char *, const char *);

struct buf { char *data; int len; };
struct cell { int *items; int n; };
struct outer { int id; struct buf in; };

int empty(struct buf *b, int n) {
  b->data = malloc(n + 1);
  if (!b->data) return 0;
  b->data[0] = 0;
  b->len = 0;
  return 1;
}

int zeros(struct cell *c, int n) {
  int i;
  c->n = n;
  c->items = malloc(n * sizeof(int));
  if (!c->items) return 0;
  for (i = 0; i < c->n; i++) c->items[i] = 0;
  return 1;
}

int copied(struct buf *b, const char *s, int n) {
  b->data = malloc(n + 1);
  if (!b->data) return 0;
  strcpy(b->data, s);
  return 1;
}

int nested(struct outer *o, int n) {
  if (!empty(&o->in, n)) return 0;
  o->in.data[0] = 'x';
  return 1;
}

void renewed(struct buf *b, int n) {
  free(b->data);
  b->data = malloc(n);
  if (b->data) b->data[0] = 0;
}

int released_later(struct buf *b, int n, int bad) {
  b->data = malloc(n);
  if (!b->data) return 0;
  b->data[0] = 0;
  if (bad) { free(b->data); b->data = 0; return 0; }
  return 1;
}

/* Wrong: */

int not_set(struct buf *b, int n) { b->data[0] = 0; b->data = malloc(n); return 1; }

int set_sometimes(struct buf *b, int n, int bad) {
  if (bad) b->data = malloc(n);
  b->data[0] = 0;
  return 1;
}

int after_release(struct buf *b, int n) {
  b->data = malloc(n);
  if (!b->data) return 0;
  free(b->data);
  b->data[0] = 0;
  b->data = 0;
  return 0;
}

int in_loop(struct buf *b, int n) {
  int i;
  b->data = malloc(n);
  if (!b->data) return 0;
  for (i = 0; i < n; i++) { b->data[i] = 0; if (i == 3) free(b->data); }
  return 1;
}

void old_memory(struct buf *b) { free(b->data); b->data[0] = 0; b->data = 0; }

/* Wrong, with memory that another function has stored: */

int nested_after(struct outer *o, int n) {
  if (!empty(&o->in, n)) return 0;
  free(o->in.data);
  o->in.data[0] = 0;
  o->in.data = 0;
  return 0;
}

int nested_twice(struct outer *o, int n) {
  if (!empty(&o->in, n)) return 0;
  free(o->in.data);
  free(o->in.data);
  o->in.data = 0;
  return 0;
}

int same_twice(struct buf *b, int n) {
  if (!empty(b, n)) return 0;
  free(b->data);
  free(b->data);
  b->data = 0;
  return 0;
}

int nested_left(struct outer *o, int n) {
  if (!empty(&o->in, n)) return 0;
  free(o->in.data);
  return 0;
}
