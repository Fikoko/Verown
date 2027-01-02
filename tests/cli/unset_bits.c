/* Bit-fields in structures that may never have been set. Each one is followed on its own, also if several are in the same byte. */
void *malloc(unsigned long);
void free(void *);
void *memset(void *, int, unsigned long);

struct view { char *d; unsigned owns : 1; unsigned dirty : 1; int w; _Bool b : 1; int small : 3; };
struct outer { int v; struct view in; unsigned : 3; int z : 3; };
union both { unsigned x : 3; int y; };

/* ---- Helpers ---- */

static void drop(struct view *v) { if (v->owns) free(v->d); }
static void mark(struct view *v) { v->owns = 1; }
static void take(struct view *v, char *d) { v->d = d; v->owns = 1; }
static void none(struct view *v) { v->owns = 0; }

/* ---- Right ---- */

int ok_set(unsigned long n) { struct view h; h.owns = 0; if (n > 2) { h.d = malloc(n); h.owns = 1; } if (h.owns) free(h.d); return 0; }
int ok_both(unsigned long n) { struct view h; h.dirty = 0; h.owns = 0; if (n > 2) { h.d = malloc(n); h.owns = 1; h.dirty = 1; } if (h.owns) free(h.d); return h.dirty; }
int ok_all(void) { struct view h; h.owns = 1; h.dirty = 0; h.b = 1; h.owns |= h.dirty; return h.b + h.owns; }
int ok_memset(void) { struct view h; memset(&h, 0, sizeof h); return h.owns; }
int ok_copy(void) { struct view h, g; h.owns = 1; h.w = 2; g = h; return g.owns + g.w; }
int ok_mark(void) { struct view h; mark(&h); return h.owns; }
int ok_drop(unsigned long n) { struct view h; h.owns = 0; if (n > 2) take(&h, malloc(n)); drop(&h); return 0; }
int ok_none(void) { struct view h; none(&h); drop(&h); return 0; }
int ok_union(void) { union both u; u.y = 2; return u.x; }
/* `owns` says whether `t` was set. Three bits hold 7 as -1. */
int ok_says(int n) { struct view h; int t; h.owns = 0; if (n > 2) { h.owns = 1; t = n; } if (h.owns) return t; return 0; }
int ok_small(int n) { struct view h; int t; h.small = 7; if (h.small == -1) t = n; return t; }

/* ---- Wrong ---- */

int bad_flag(void) { struct view h; if (h.owns) free(h.d); return 0; }
int bad_some(unsigned long n) { struct view h; if (n > 2) { h.d = malloc(n); h.owns = 1; } if (h.owns) free(h.d); return 0; }
int bad_next(void) { struct view h; h.dirty = 1; if (h.owns) return 1; return 0; }
int bad_bool(void) { struct view h; h.owns = 1; return h.b; }
int bad_plain(void) { struct view h; h.owns = 1; return h.w; }
int bad_or(void) { struct view h; h.owns |= 1; return 0; }
int bad_inner(void) { struct outer h; h.in.owns = 1; h.z = 2; return h.in.dirty; }
int bad_copy(void) { struct outer h, g; h.in.owns = 1; h.z = 2; g = h; return g.in.dirty; }
int bad_drop(void) { struct view h; h.d = 0; drop(&h); return 0; }
int bad_mark(void) { struct view h; mark(&h); return h.dirty; }
int bad_says(int n) { struct view h; int t; h.owns = 0; if (n > 2) { h.owns = 1; t = n; } if (!h.owns) return t; return 0; }
/* The pointer was never set. */
int bad_pointer(void) { struct view h; h.owns = 1; if (h.owns) free(h.d); return 0; }
int bad_take(unsigned long n) { struct view h; h.owns = n > 2; if (n > 3) h.d = malloc(n); free(h.d); return 0; }

int main(void) { return 0; }
