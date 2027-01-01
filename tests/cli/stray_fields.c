/* Releasing an array, a string literal or another variable whose address went through a field. */
void *malloc(unsigned long);
void free(void *);

struct t { char *d; int o; };
struct in { int k; struct t i; };
static char g[4];

static void point(struct t *s, char *p) { s->d = p; s->o = 0; }
void clear(struct t *s) { free(s->d); s->d = 0; }
static void clear_owned(struct t *s) { if (s->o) free(s->d); s->d = 0; }

/* ---- Right ---- */

int ok_flag(int n) { struct t h; char b[4]; if (n) { h.d = malloc(4); h.o = 1; } else { h.d = b; h.o = 0; } if (h.o) free(h.d); return 0; }
int ok_later(void) { struct t h; char b[4]; h.d = b; h.d[0] = 1; h.d = malloc(4); free(h.d); return 0; }
int ok_point(void) { struct t h; char b[4]; point(&h, b); h.d = malloc(3); clear(&h); return 0; }
int ok_clear_owned(void) { struct t h; char b[4]; point(&h, b); clear_owned(&h); return 0; }

/* `h.d` is compared with the array. That `h.d` needs no release where they are equal is only known for variables, so a leak is reported. */
int no_leak(int n) { struct t h; char b[4]; if (n) h.d = malloc(4); else h.d = b; if (h.d != b) free(h.d); return 0; }

/* ---- Wrong ---- */

int bad_field(void) { struct t h; char b[4]; h.d = b; free(h.d); return 0; }
int bad_inside(void) { struct t h; char b[4]; h.d = b + 1; free(h.d); return 0; }
int bad_global(void) { struct t h; h.d = g; free(h.d); return 0; }
int bad_text(void) { struct t h; h.d = "abc"; free(h.d); return 0; }
int bad_copy(void) { struct t h, k; char b[4]; h.d = b; h.o = 0; k = h; free(k.d); return 0; }
int bad_nested(void) { struct in h; char b[4]; h.i.d = b; free(h.i.d); return 0; }
int bad_point(void) { struct t h; char b[4]; point(&h, b); free(h.d); return 0; }
int bad_clear(void) { struct t h; char b[4]; h.d = b; h.o = 0; clear(&h); return 0; }
int bad_point_clear(void) { struct t h; char b[4]; point(&h, b); clear(&h); return 0; }
int bad_way(int n) { struct t h; char b[4]; if (n) { h.d = malloc(4); } else h.d = b; free(h.d); return 0; }
char *bad_result(void) { struct t h; h.d = "abc"; return h.d; }

/* ---- Wrong, but not found: the address of `p` is taken. ---- */

int missed_taken(void) { char *p; char **q; char b[4]; p = b; q = &p; free(p); return q != 0; }
