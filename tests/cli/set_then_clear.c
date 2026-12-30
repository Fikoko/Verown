/* Functions that put something in a structure with another function, and clear it at the end. */

typedef unsigned long size_t;
extern void *malloc(size_t n);
extern void free(void *p);

struct buf { int len; char *data; };
struct doc { int pages; struct buf body; };

void buf_init(struct buf *b) { b->data = 0; b->len = 0; }
void buf_set(struct buf *b, int n) { free(b->data); b->data = malloc(n); b->len = n; }
void buf_fill(struct buf *b, int n) { b->data = malloc(n); b->len = n; }
void buf_clear(struct buf *b) { free(b->data); b->data = 0; b->len = 0; }
int buf_len(const struct buf *b) { return b->len; }

void set_clear(struct buf *b, int n) { buf_set(b, n); buf_clear(b); }
int use_clear(struct buf *b, int n) { int k; buf_set(b, n); k = buf_len(b); buf_clear(b); return k; }
void some_clear(struct buf *b, int n) { if (n > 0) buf_set(b, n); buf_clear(b); }
void loop_clear(struct buf *b, int n) { while (n > 0) { buf_set(b, n); n--; } buf_clear(b); }
void both_clear(struct buf *b, int n) { buf_clear(b); buf_set(b, n); buf_clear(b); }
void part_clear(struct doc *d, int n) { buf_set(&d->body, n); d->pages = 0; buf_clear(&d->body); }
void own_clear(struct buf *b, int n) { buf_set(b, n); free(b->data); b->data = 0; b->len = 0; }

int ok_all(int n) {
  struct buf b;
  struct doc d;
  buf_init(&b);
  buf_init(&d.body);
  set_clear(&b, n);
  buf_set(&b, n);
  use_clear(&b, n);
  some_clear(&b, n);
  loop_clear(&b, n);
  both_clear(&b, n);
  own_clear(&b, n);
  part_clear(&d, n);
  return n;
}

/* It says that it clears, but new memory is still there at the end. */
void leak_set(struct buf *b, int n) { buf_set(b, n); }
void leak_some(struct buf *b, int n) { buf_set(b, n); if (n > 0) buf_clear(b); }
void leak_after(struct buf *b, int n) { buf_set(b, n); buf_clear(b); buf_set(b, n); }
/* The memory of buf_set is lost. */
void leak_fill(struct buf *b, int n) { buf_set(b, n); buf_fill(b, n); buf_clear(b); }

/* Wrong: it keeps the pointer to released memory. */
void wrong_drop(struct buf *b, int n) { buf_set(b, n); free(b->data); }
/* Wrong: the memory is released twice. */
void wrong_twice(struct buf *b, int n) { buf_set(b, n); free(b->data); buf_clear(b); }
/* Wrong: buf_set and buf_clear have released what t points to. */
int wrong_old(struct buf *b, int n) { char *t = b->data; buf_set(b, n); buf_clear(b); return t[0]; }
int wrong_new(struct buf *b, int n) { char *t; buf_set(b, n); t = b->data; buf_clear(b); return t[0]; }
/* Wrong: it leaves the old pointer in another structure. */
void wrong_copy(struct buf *b, struct buf *c, int n) { c->data = b->data; buf_set(b, n); buf_clear(b); }
