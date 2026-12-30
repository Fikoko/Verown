/* A program that leaks. fill_twice fills the same structure twice, with another function, so the first memory is lost.
   Nothing in main shows it. */

typedef unsigned long size_t;
extern void *malloc(size_t n);
extern void free(void *p);

struct buf { int len; char *data; };

void buf_fill(struct buf *b, int n) { b->data = malloc(n); b->len = n; }
void buf_clear(struct buf *b) { free(b->data); b->data = 0; b->len = 0; }
void fill_twice(struct buf *b, int n) { buf_fill(b, n); buf_fill(b, n); }

int main(void) {
  struct buf b;
  fill_twice(&b, 8);
  buf_clear(&b);
  return 0;
}
