/* Functions that copy the old pointer first, release it, and store a new one. */

void *malloc(unsigned long);
void free(void *);

struct buf { char *data; int len; };
struct outer { int id; struct buf in; };

void drop(char *p) { free(p); }

/* Right. */
int before(struct buf *b, int n) { char *old = b->data; char *t = malloc(n); if (!t) return 0; free(old); b->data = t; return 1; }
int first(struct buf *b, int n) { char *old = b->data; free(old); b->data = malloc(n); return b->data != 0; }
int nested(struct outer *b, int n) { char *old = b->in.data; free(old); b->in.data = malloc(n); return 1; }
int tested(struct buf *b, int n) { char *old = b->data; if (old) free(old); b->data = malloc(n); return 1; }
int later(struct buf *b, int n) { char *old, *t = malloc(n); if (!t) return 0; old = b->data; free(old); b->data = t; return 1; }
int helper(struct buf *b, int n) { char *old = b->data; drop(old); b->data = malloc(n); return 1; }

/* The old memory is lost. */
int bad_never(struct buf *b, int n) { char *old = b->data; b->data = malloc(n); return old != 0; }
int bad_sometimes(struct buf *b, int n) { char *old = b->data; if (n) free(old); b->data = malloc(n); return 1; }
int bad_cleared(struct buf *b, int n) { char *old = b->data; old = 0; free(old); b->data = malloc(n); return 1; }
int bad_tested(struct buf *b, int n) { char *old = b->data; if (!old) free(old); b->data = malloc(n); return 1; }

/* The new memory is lost. */
int leak_new(struct buf *b, int n) { char *old = b->data; char *t = malloc(n); if (!t) return 0; if (n == 1) return 0; free(old); b->data = t; return 1; }
int leak_twice(struct buf *b, int n) { char *old = b->data; free(old); b->data = malloc(n); b->data = malloc(n); return 1; }
