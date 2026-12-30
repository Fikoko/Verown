/* Functions that store new memory, and return 0 if they did not.
   Their callers only release it if the result is not 0. */
void *malloc(unsigned long);
void free(void *);
char *strcpy(char *, const char *);
unsigned long strlen(const char *);

struct buf { char *data; int len; };
struct outer { int id; struct buf in; };

/* Right: NULL is stored whenever 0 is returned. */
int fill(struct buf *p, int n) { p->data = malloc(n); if (!p->data) return 0; p->len = n; return 1; }
int fill_text(struct buf *p, const char *s) { p->data = malloc(strlen(s) + 1); if (!p->data) return 0; strcpy(p->data, s); return 1; }
int fill_inner(struct outer *p, const char *s) { if (!fill_text(&p->in, s)) return 0; p->id = 1; return 1; }
int fill_compared(struct buf *p, int n) { p->data = malloc(n); return p->data != 0; }
int fill_first_null(struct buf *p, int n) { char *t; p->data = 0; t = malloc(n); if (!t) return 0; p->data = t; return 1; }
int fill_undone(struct buf *p, int n) { p->data = malloc(n); if (!p->data) return 0; if (n == 7) { free(p->data); p->data = 0; return 0; } return 1; }
int fill_cases(struct buf *p, int n) {
  p->data = 0;
  switch (n) { case 1: case 3: p->len = 0; return 0; default: p->data = malloc(8); if (!p->data) return 0; }
  return 1;
}

/* Wrong: these can return 0 although there is something to release. */
int fill_lost(struct buf *p, int n) { p->data = malloc(n); if (n == 3) return 0; return 1; }
int fill_number(struct buf *p, int n) { p->data = malloc(n); if (!p->data) return 0; return n; }
int fill_through(struct buf *p, int n) {
  p->data = 0;
  switch (n) { case 1: p->data = malloc(4); case 2: return 0; default: p->data = malloc(8); if (!p->data) return 0; }
  return 1;
}

void ok_fill(int n) { struct buf b; if (fill(&b, n)) free(b.data); }
void ok_text(const char *s) { struct buf b; if (fill_text(&b, s)) free(b.data); }
void ok_inner(const char *s) { struct outer b; if (!fill_inner(&b, s)) return; free(b.in.data); }
void ok_compared(int n) { struct buf b; int ok = fill_compared(&b, n); if (ok) free(b.data); }
void ok_first_null(int n) { struct buf b; if (fill_first_null(&b, n) == 0) return; free(b.data); }
void ok_undone(int n) { struct buf b; if (fill_undone(&b, n)) free(b.data); }
void ok_cases(int n) { struct buf b; if (fill_cases(&b, n)) free(b.data); }
void ok_two(int n) { struct buf b, c; if (!fill(&b, n)) return; if (!fill(&c, n)) { free(b.data); return; } free(b.data); free(c.data); }

void leak_lost(int n) { struct buf b; if (fill_lost(&b, n)) free(b.data); }
void leak_number(int n) { struct buf b; if (fill_number(&b, n)) free(b.data); }
void leak_through(int n) { struct buf b; if (fill_through(&b, n)) free(b.data); }
void leak_wrong_way(int n) { struct buf b; if (!fill(&b, n)) free(b.data); }
void leak_two(int n) { struct buf b, c; if (!fill(&b, n)) return; if (!fill(&c, n)) return; free(b.data); free(c.data); }
void leak_changed(int n) { struct buf b; int ok = fill(&b, n); ok = 0; if (ok) free(b.data); }

int main(void) { return 0; }
