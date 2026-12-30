/* Functions that clear a structure and then put something in it again, both with other functions. */

typedef unsigned long size_t;
extern void *malloc(size_t n);
extern void free(void *p);

struct buf { int len; char *data; };
struct doc { int pages; struct buf body; };

void buf_init(struct buf *b) { b->data = 0; b->len = 0; }
void buf_fill(struct buf *b, int n) { b->data = malloc(n); b->len = n; }
void buf_set(struct buf *b, int n) { free(b->data); b->data = malloc(n); b->len = n; }
void buf_clear(struct buf *b) { free(b->data); b->data = 0; b->len = 0; }

/* buf_set releases what is there, buf_fill does not. After buf_clear, both are right. */
void buf_again(struct buf *b, int n) { buf_clear(b); buf_set(b, n); }
void buf_refill(struct buf *b, int n) { buf_clear(b); buf_fill(b, n); }
void buf_store(struct buf *b, int n) { buf_clear(b); b->data = malloc(n); b->len = n; }
void buf_twice(struct buf *b, int n) { buf_clear(b); buf_set(b, n); buf_set(b, n + 1); }
void buf_some(struct buf *b, int n) { buf_clear(b); if (n > 0) buf_set(b, n); }

/* The same for a structure inside. */
void doc_again(struct doc *d, int n) { buf_clear(&d->body); buf_set(&d->body, n); d->pages = 1; }
void doc_refill(struct doc *d, int n) { buf_clear(&d->body); d->pages = 0; buf_fill(&d->body, n); }
void doc_clear(struct doc *d) { buf_clear(&d->body); buf_clear(&d->body); }

int ok_buf(int n) {
  struct buf b;
  buf_init(&b);
  buf_again(&b, n);
  buf_refill(&b, n);
  buf_store(&b, n);
  buf_twice(&b, n);
  buf_some(&b, n);
  buf_clear(&b);
  return n;
}
int ok_doc(int n) {
  struct doc d;
  buf_init(&d.body);
  doc_again(&d, n);
  doc_refill(&d, n);
  doc_clear(&d);
  return n;
}

/* The memory is lost: the first one does not clear, and the second one fills twice. */
void leak_refill(struct buf *b, int n) { buf_fill(b, n); }
void leak_twice(struct buf *b, int n) { buf_clear(b); buf_fill(b, n); buf_fill(b, n); }
/* It says that it clears, but the structure has new memory at the end. */
void leak_clear(struct doc *d, int n) { buf_clear(&d->body); buf_set(&d->body, n); }

/* Wrong: the pointer to released memory is still there when buf_clear or buf_set uses it. */
void wrong_free(struct buf *b, int n) { free(b->data); buf_set(b, n); }
void wrong_part(struct doc *d, int n) { free(d->body.data); buf_clear(&d->body); buf_set(&d->body, n); }
/* Wrong: it leaves that pointer there. */
void wrong_drop(struct buf *b) { free(b->data); }
void wrong_some(struct buf *b, int n) { free(b->data); if (n > 0) b->data = 0; b->len = 0; }
/* Wrong: a copy of the old pointer is used. */
int wrong_copy(struct buf *b, int n) { char *t = b->data; buf_clear(b); buf_set(b, n); return t[0]; }
/* Wrong: what buf_set has put there is released twice. */
void wrong_later(struct buf *b, int n) { buf_clear(b); buf_set(b, n); free(b->data); buf_clear(b); }
