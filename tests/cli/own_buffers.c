/* A structure that holds the address of its own array while a text is short, and new memory if it is longer. */
void *malloc(unsigned long);
void free(void *);
void *memcpy(void *, const void *, unsigned long);
void *memset(void *, int, unsigned long);

struct text { char *d; unsigned long n; char room[16]; char *end; };

/* ---- Right ---- */

int ok_first(const char *t, unsigned long n) { struct text h; h.d = h.room; if (n > 16) { h.d = malloc(n); if (!h.d) return 1; } memcpy(h.d, t, n); if (h.d != h.room) free(h.d); return 0; }
/* zeroed.c has more of these. */
int ok_cleared(unsigned long n) { struct text h; memset(&h, 0, sizeof h); h.d = h.room; if (n > 16) h.d = malloc(n); if (h.d != h.room) free(h.d); return 0; }
int ok_else(unsigned long n) { struct text h; if (n > 16) h.d = malloc(n); else h.d = h.room; if (h.d != h.room) free(h.d); return 0; }
int ok_choice(unsigned long n) { struct text h; h.n = n; h.d = n > 16 ? malloc(n) : h.room; if (h.d == h.room) return 0; free(h.d); return 0; }
int ok_grow(int k) { struct text h; char *p; h.d = h.room; while (k--) { p = malloc(64); if (!p) break; if (h.d != h.room) free(h.d); h.d = p; } if (h.d != h.room) free(h.d); return 0; }
int ok_flag(unsigned long n) { struct text h; int m; h.d = h.room; if (n > 16) h.d = malloc(n); m = h.d != h.room; if (m) free(h.d); return 0; }
int ok_reset(unsigned long n) { struct text h; h.d = malloc(n); if (h.d != h.room) { free(h.d); h.d = h.room; } h.d[0] = 1; if (h.d != h.room) free(h.d); return 0; }
int ok_end(unsigned long n) { struct text h; h.d = h.room; if (n > 16) { h.d = malloc(n); if (!h.d) return 1; } h.end = h.d; *h.end = 0; if (h.d != h.room) free(h.d); return 0; }
int ok_only(void) { struct text h; h.d = h.room; h.d[0] = 1; return h.room[0]; }

/* ---- Leaks ---- */

int leak_never(unsigned long n) { struct text h; h.d = h.room; if (n > 16) h.d = malloc(n); return 0; }
int leak_grow(int k) { struct text h; h.d = h.room; while (k--) h.d = malloc(64); if (h.d != h.room) free(h.d); return 0; }

/* ---- Wrong ---- */

int bad_free(unsigned long n) { struct text h; h.d = h.room; if (n > 16) h.d = malloc(n); free(h.d); return 0; }
int bad_twice(unsigned long n) { struct text h; h.d = h.room; if (n > 16) h.d = malloc(n); if (h.d != h.room) free(h.d); if (h.d != h.room) free(h.d); return 0; }
int bad_late(unsigned long n) { struct text h; h.d = h.room; if (n > 16) h.d = malloc(n); if (h.d != h.room) free(h.d); return h.d[0]; }
int bad_end(unsigned long n) { struct text h; h.d = h.room; if (n > 16) h.d = malloc(n); h.end = h.d; if (h.d != h.room) free(h.d); return *h.end; }
int bad_unset(void) { struct text h; h.d = h.room; h.d = h.end; free(h.d); return 0; }

/* ---- Right, but not known ---- */

/* Something has the address of the whole structure, so it could read and change `h.d`. Or the structure is copied. */
int late_copied(unsigned long n) { struct text h; struct text g; h.d = h.room; if (n > 16) h.d = malloc(n); g = h; if (h.d != h.room) free(h.d); return g.n == 0; }
int late_taken(unsigned long n) { struct text h; struct text *q = &h; h.d = h.room; if (n > 16) h.d = malloc(n); if (h.d != h.room) free(h.d); return q == 0; }
int late_first(unsigned long n) { struct text h; h.d = h.room; if (n > 16) h.d = malloc(n); if (h.d != &h.room[0]) free(h.d); return 0; }

/* ---- With small functions, for --guess ---- */

void init(struct text *s) { s->d = s->room; s->n = 0; }
int set(struct text *s, unsigned long n) { char *p; if (n > 16) { p = malloc(n); if (!p) return 0; if (s->d != s->room) free(s->d); s->d = p; } s->d[0] = 0; return 1; }
void drop(struct text *s) { if (s->d != s->room) free(s->d); }
int ok_all(unsigned long n) { struct text h; init(&h); if (!set(&h, n)) return 1; drop(&h); return 0; }
int ok_two(unsigned long n) { struct text h; init(&h); set(&h, n); set(&h, n + 1); drop(&h); return 0; }
int leak_all(unsigned long n) { struct text h; init(&h); set(&h, n); return 0; }
int bad_all(unsigned long n) { struct text h; init(&h); set(&h, n); drop(&h); drop(&h); return 0; }
int main(void) { return ok_all(20) + ok_two(3) + leak_all(20) + bad_all(20); }
