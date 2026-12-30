/* Functions that store the new pointer at once, and put the old one back if there is no memory. */

void *malloc(unsigned long);
void free(void *);

struct buf { char *data; int len; };
struct outer { int id; struct buf in; };

/* Right. */
int replace(struct buf *b, int n) { char *old = b->data; b->data = malloc(n); if (!b->data) { b->data = old; return 0; } free(old); return 1; }
int compared(struct buf *b, int n) { char *old = b->data; b->data = malloc(n); if (b->data == 0) { b->data = old; return 0; } free(old); return 1; }
int reversed(struct buf *b, int n) { char *old = b->data; b->data = malloc(n); if (0 == b->data) { b->data = old; return 0; } free(old); return 1; }
int other_way(struct buf *b, int n) { char *old = b->data; b->data = malloc(n); if (b->data) free(old); else b->data = old; return 1; }
int nested(struct outer *b, int n) { char *old = b->in.data; b->in.data = malloc(n); if (!b->in.data) { b->in.data = old; return 0; } free(old); return 1; }
int jumps(struct buf *b, int n) { char *old = b->data; b->data = malloc(n); if (!b->data) goto fail; free(old); return 1; fail: b->data = old; return 0; }
int both_ways(struct buf *b, int n) {
  char *old = b->data;
  b->data = malloc(n);
  if (n > 1) { if (!b->data) { b->data = old; return 0; } } else if (!b->data) { b->data = old; return 2; }
  free(old);
  return 1;
}

/* The new memory is lost. */
int bad_test(struct buf *b, int n) { char *old = b->data; b->data = malloc(n); if (n == 3) { b->data = old; return 0; } free(old); return 1; }
int bad_side(struct buf *b, int n) { char *old = b->data; b->data = malloc(n); if (b->data) { b->data = old; return 0; } free(old); return 1; }
int bad_or(struct buf *b, int n) { char *old = b->data; b->data = malloc(n); if (!b->data || n == 3) { b->data = old; return 0; } free(old); return 1; }
int bad_cleared(struct buf *b, int n) { char *old = b->data; char *t = malloc(n); b->data = t; b->data = 0; if (!b->data) { b->data = old; return 0; } free(old); return 1; }
int bad_label(struct buf *b, int n) { char *old = b->data; char *t = malloc(n); b->data = t; if (n == 3) goto test; b->data = 0; test: if (!b->data) { b->data = old; return 0; } free(old); return 1; }
int bad_again(struct buf *b, int n) { char *old = b->data; char *t = malloc(n); b->data = t; t = malloc(n); if (!b->data) { b->data = old; free(t); return 0; } free(old); return 1; }

/* The old memory is lost, or it is released and put back. */
int bad_old(struct buf *b, int n) { char *old = b->data; b->data = malloc(n); if (!b->data) { b->data = old; return 0; } return 1; }
int bad_released(struct buf *b, int n) { char *old = b->data; b->data = malloc(n); if (!b->data) { b->data = old; free(old); return 0; } free(old); return 1; }
