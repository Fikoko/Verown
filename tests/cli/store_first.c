/* Functions that store the new pointer first, and then release the old memory. */

void *malloc(unsigned long);
void free(void *);

struct buf { char *data; int len; };
struct outer { int id; struct buf in; };

/* Right. */
int replace(struct buf *b, int n) { char *old = b->data; char *t = malloc(n); if (!t) return 0; b->data = t; free(old); return 1; }
int at_once(struct buf *b, int n) { char *old = b->data; b->data = malloc(n); free(old); return b->data != 0; }
int nested(struct outer *b, int n) { char *old = b->in.data; b->in.data = malloc(n); free(old); return 1; }
int emptied(struct buf *b, int n) { char *old = b->data; b->data = 0; free(old); b->len = n; return 1; }
int tested(struct buf *b, int n) { char *old = b->data; b->data = malloc(n); if (old) free(old); return 1; }
int uses_new(struct buf *b, int n) { char *old = b->data; char *t = malloc(n + 1); if (!t) return 0; b->data = t; free(old); t[0] = 0; return 1; }

/* The structure still has the old pointer when the function returns, or gets it back. */
int bad_not_set(struct buf *b, int n) { char *old = b->data; free(old); return n; }
int bad_back(struct buf *b, int n) { char *old = b->data; b->data = malloc(n); free(old); b->data = old; return 1; }
int bad_kept(struct buf *b, int n) { char *old = b->data; b->data = malloc(n); if (!b->data) b->data = old; free(old); return 1; }
int bad_same(struct buf *b, int n) { char *old = b->data; char *t = old; b->data = t; free(old); return n; }

/* The old memory is used later, or released twice, or never. */
int bad_use(struct buf *b, int n) { char *old = b->data; b->data = malloc(n); free(old); return old[0]; }
int bad_twice(struct buf *b, int n) { char *old = b->data; b->data = malloc(n); free(old); free(old); return 1; }
int bad_never(struct buf *b, int n) { char *old = b->data; b->data = malloc(n); if (n == 1) return 1; free(old); return 1; }
