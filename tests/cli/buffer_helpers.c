/* Helpers that get a structure or a pointer, and a buffer that they must not release. They are read as a part of their callers. */
void *malloc(unsigned long);
void free(void *);

struct t { char *d; int o; };

void grow(struct t *s, int n, char *p) { if (n > 4) s->d = malloc(n); else s->d = p; }
void drop(struct t *s, char *p) { if (s->d != p) free(s->d); }
void dropn(struct t *s, char *p) { if (s->d != p) free(s->d); s->d = p; }
void rele(struct t *s, char *p) { char *q = s->d; if (q == p) return; free(q); s->d = 0; }
void freeif(char *q, char *p) { if (q != p) free(q); }
void fr(char *q) { free(q); }
void fl(char *q, int o) { if (o) free(q); }

int ok_if(int n) { struct t h; char b[4]; if (n > 2) h.d = malloc(4); else h.d = b; drop(&h, b); return 0; }
int ok_n(int n) { struct t h; char b[4]; if (n > 2) h.d = malloc(4); else h.d = b; dropn(&h, b); return 0; }
int ok_grow(int n) { struct t h; char b[4]; grow(&h, n, b); drop(&h, b); return 0; }
int ok_grow_in(int n) { struct t h; char b[4]; grow(&h, n, b); if (h.d != b) free(h.d); return 0; }
int ok_ptr(int n) { char *p; char b[4]; if (n > 2) p = malloc(4); else p = b; freeif(p, b); return 0; }
int ok_only(int n) { struct t h; char b[4]; h.d = malloc(4); drop(&h, b); return 0; }
int ok_field(int n) { struct t h; char b[4]; if (n > 2) h.d = malloc(4); else h.d = b; freeif(h.d, b); return 0; }
int leak(int n) { struct t h; char b[4]; if (n > 2) h.d = malloc(4); else h.d = b; if (n > 3) drop(&h, b); return 0; }
int bad_other(int n) { struct t h; char b[4]; char c[4]; if (n > 2) h.d = malloc(4); else h.d = b; drop(&h, c); return 0; }
int bad_twice(int n) { struct t h; char b[4]; if (n > 2) h.d = malloc(4); else h.d = b; drop(&h, b); drop(&h, b); return 0; }
int ok_rele(int n) { struct t h; char b[4]; grow(&h, n, b); rele(&h, b); return 0; }
int bad_rele(int n) { struct t h; char b[4]; char e[4]; h.d = e; rele(&h, b); return 0; }
int bad_unset(int n) { struct t h; char b[4]; if (n > 2) h.d = malloc(4); freeif(h.d, b); return 0; }
int bad_unset_copied(int n) { struct t h; struct t g; char b[4]; if (n > 2) h.d = malloc(4); g = h; freeif(g.d, b); return 0; }
int bad_unset_read(int n) { struct t h; char *q; if (n > 2) h.d = malloc(4); q = h.d; free(q); return 0; }
int bad_unset_plain(int n) { struct t h; struct t g; if (n > 2) h.d = malloc(4); g = h; fr(g.d); return 0; }
int ok_flag(int n) { struct t h; char *q; h.o = 0; if (n > 2) { h.d = malloc(4); h.o = 1; } q = h.d; if (h.o) free(q); return 0; }
int ok_flag_read(int n) { struct t h; char *q; int w; h.o = 0; if (n > 2) { h.d = malloc(4); h.o = 1; } q = h.d; w = h.o; if (w) free(q); return 0; }
int ok_flag_given(int n) { struct t h; h.o = 0; if (n > 2) { h.d = malloc(4); h.o = 1; } fl(h.d, h.o); return 0; }
int ok_flag_same(int n) { struct t h; h.o = n > 2; if (h.o) h.d = malloc(4); fl(h.d, h.o); return 0; }
int ok_same_if(int n) { struct t h; char *q; if (n > 2) h.d = malloc(4); q = h.d; if (n > 2) free(q); return 0; }
int ok_flag_first(int n) { struct t h; char *q; int w; h.o = 0; if (n > 2) { h.d = malloc(4); h.o = 1; } w = h.o; q = h.d; if (w) free(q); return 0; }
int bad_cast(int n) { struct t h; char *q; char *r; h.o = 0; if (n > 2) { h.d = malloc(4); h.o = 1; } q = h.d; r = (char *)q; free(r); return 0; }
int bad_null_test(int n) { struct t h; char *q; if (n > 2) h.d = malloc(4); q = h.d; if (q) free(q); return 0; }
