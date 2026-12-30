/* Functions that copy a field to a variable, and use the memory through it. */

void *malloc(unsigned long);
void free(void *);
char *strcpy(char *, const char *);

struct buf { char *data; int len; };
struct two { char *a; int k; char *b; };
struct outer { int id; struct buf in; };

void clear(struct buf *b) { free(b->data); b->data = 0; }

/* Right. */
int empty(struct buf *b, int n) { char *t; b->data = malloc(n + 1); if (!b->data) return 0; t = b->data; t[0] = 0; return 1; }
int tested(struct buf *b, int n) { char *t; b->data = malloc(n + 1); t = b->data; if (!t) return 0; t[0] = 0; return 1; }
int zeros(struct buf *b, int n) { char *t; int i; b->data = malloc(n); if (!b->data) return 0; t = b->data; for (i = 0; i < n; i++) t[i] = 0; return 1; }
int moving(struct buf *b, int n) { char *t; b->data = malloc(n + 2); if (!b->data) return 0; t = b->data; *t++ = 1; *t = 0; return 1; }
int copied(struct buf *b, const char *s, int n) { char *t; b->data = malloc(n + 1); if (!b->data) return 0; t = b->data; strcpy(t, s); return 1; }
int nested(struct outer *o, int n) { char *t; o->in.data = malloc(n + 1); if (!o->in.data) return 0; t = o->in.data; t[0] = 0; return 1; }
int both(struct two *p) {
  char *t; char *q;
  p->a = malloc(8); p->b = malloc(8);
  if (!p->a || !p->b) { free(p->a); free(p->b); p->a = 0; p->b = 0; return 0; }
  t = p->a; q = p->b; t[0] = 1; q[0] = 2;
  return 1;
}
int renewed(struct buf *b, int n) { char *t; free(b->data); b->data = malloc(n + 1); if (!b->data) return 0; t = b->data; t[0] = 0; return 1; }
int grown(struct buf *b, int n) {
  char *t = malloc(n + 2);
  if (!t) return 0;
  t[0] = b->data[0];
  free(b->data);
  b->data = t;
  t = b->data;
  t[1] = 0;
  return 1;
}

/* Wrong. */
int stale(struct buf *b, int n) { char *t = b->data; free(b->data); b->data = malloc(n + 1); if (!b->data) return 0; t[0] = 0; return 1; }
int late(struct buf *b, int n) { char *t; b->data = malloc(n + 1); if (!b->data) return 0; t = b->data; free(b->data); b->data = 0; t[0] = 0; return 1; }
int cleared(struct buf *b, int n) { char *t; b->data = malloc(n + 1); if (!b->data) return 0; t = b->data; clear(b); t[0] = 0; return 1; }
int second_copy(struct buf *b, int n) {
  char *t = b->data;
  char *q = t;
  free(b->data);
  b->data = malloc(n + 1);
  if (!b->data) return 0;
  t = b->data;
  t[0] = 0;
  q[0] = 0;
  return 1;
}
int in_loop(struct buf *b, int n) {
  char *t; int i;
  b->data = malloc(8);
  if (!b->data) return 0;
  t = b->data;
  for (i = 0; i < n; i++) { t[0] = 0; free(b->data); b->data = malloc(8); if (!b->data) return 0; }
  return 1;
}

int main(void) { return 0; }
