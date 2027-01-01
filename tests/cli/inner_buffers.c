/* A pointer that holds new memory or the address of a buffer in a structure, and is then compared with the buffer. */
void *malloc(unsigned long);
void free(void *);
void *memcpy(void *, const void *, unsigned long);

struct small { char *data; char room[16]; };
struct deep { int n; struct small in; char last[]; };
struct node { struct node *next; int v; };
struct two { int k; struct node here; };
union u { char c[8]; long l; };
struct small shared;

int ok_ptr(const char *t, unsigned long n) { struct small h; char *p = h.room; if (n > 16) { p = malloc(n); if (!p) return 1; } memcpy(p, t, n); if (p != h.room) free(p); return 0; }
int ok_eq(unsigned long n) { struct small h; char *p = h.room; if (n > 16) p = malloc(n); if (h.room == p) return 1; free(p); return 0; }
int ok_field(unsigned long n) { struct small h; h.data = malloc(n); if (h.data != h.room) free(h.data); return 0; }
int ok_cross(unsigned long n) { struct small h; struct small g; if (n > 16) g.data = malloc(n); else g.data = h.room; if (g.data != h.room) free(g.data); return 0; }
int ok_inner(unsigned long n) { struct deep d; char *p = d.in.room; if (n > 16) p = malloc(n); if (p != d.in.room) free(p); return 0; }
int ok_amp(unsigned long n) { struct two d; struct node *p = &d.here; if (n > 16) p = malloc(sizeof *p); if (p != &d.here) free(p); return 0; }
int ok_union(unsigned long n) { union u d; char *p = d.c; if (n > 8) p = malloc(n); if (p != d.c) free(p); return 0; }

/* ---- Leaks ---- */

int leak_eq(unsigned long n) { struct small h; char *p = h.room; if (n > 16) p = malloc(n); if (p == h.room) return 1; return 0; }
int leak_other(unsigned long n) { struct small h; struct small g; char *p = malloc(n); char *q = g.room; if (q != g.room) free(p); return 0; }

/* ---- Wrong ---- */

int bad_eq(unsigned long n) { struct small h; char *p = h.room; if (n > 16) p = malloc(n); if (p == h.room) free(p); return 0; }
int bad_wrong(unsigned long n) { struct small h; struct small g; char *p = h.room; if (n > 16) p = malloc(n); if (p != g.room) free(p); return 0; }

/* ---- Right, but not known ---- */

/* `last` has no bytes, so the address of something else could be the same. */
int late_last(unsigned long n) { struct deep d; char *p = d.last; if (n > 8) p = malloc(n); if (p != d.last) free(p); return 0; }
/* This is only known for local variables. */
int late_global(unsigned long n) { char *p = shared.room; if (n > 8) p = malloc(n); if (p != shared.room) free(p); return 0; }
/* The structure holds its own address. Then other pointers could change what it holds, so the checker does not follow memory in it. */
int late_self(unsigned long n) { struct small h; if (n > 16) h.data = malloc(n); else h.data = h.room; if (h.data != h.room) free(h.data); return 0; }
