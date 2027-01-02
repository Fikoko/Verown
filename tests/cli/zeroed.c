/* Structures that are cleared with memset. All pointers in them are NULL then, and all numbers 0. */
void *malloc(unsigned long);
void free(void *);
void *memset(void *, int, unsigned long);

struct pair { char *a; int n; char *b; };
struct text { char *d; unsigned long n; char room[16]; };
struct view { char *d; int owns; _Bool own; unsigned mine : 1; int small : 3; unsigned long size; struct { char c; int o; } in; char room[8]; };

/* ---- Right ---- */

int ok_first(unsigned long n) { struct pair h; memset(&h, 0, sizeof h); h.a = malloc(n); free(h.a); return 0; }
int ok_both(unsigned long n) { struct pair h; memset(&h, 0, sizeof h); h.a = malloc(n); if (h.a) h.b = malloc(n); free(h.b); free(h.a); return 0; }
int ok_some(unsigned long n) { struct pair h; memset(&h, 0, sizeof h); if (n > 2) h.a = malloc(n); free(h.a); free(h.b); return 0; }
int ok_error(unsigned long n) { struct pair h; int r = 1; memset(&h, 0, sizeof h); h.a = malloc(n); if (!h.a) goto out; h.b = malloc(n); if (!h.b) goto out; r = 0; out: free(h.a); free(h.b); return r; }
int ok_again(unsigned long n) { struct pair h; h.a = malloc(n); free(h.a); memset(&h, 0, sizeof(struct pair)); free(h.a); return 0; }
int ok_loop(int n) { struct pair h; int i; for (i = 0; i < n; i++) { memset(&h, 0, sizeof h); h.a = malloc(8); free(h.a); free(h.b); } return 0; }
int ok_room(unsigned long n) { struct text h; memset(&h, 0, sizeof h); h.d = h.room; if (n > 16) h.d = malloc(n); if (h.d != h.room) free(h.d); return 0; }
int ok_null(unsigned long n) { struct text h; memset(&h, 0, sizeof h); if (n > 16) h.d = malloc(n); else if (n > 2) h.d = h.room; if (h.d != h.room) free(h.d); return 0; }
int ok_flag(unsigned long n) { struct pair h; char *p; memset(&h, 0, sizeof h); if (n > 2) { p = malloc(n); h.n = 1; } if (h.n) free(p); return 0; }
int ok_owns(unsigned long n, char *b) { struct view h; memset(&h, 0, sizeof h); h.d = b; if (n > 2) { h.d = malloc(n); h.owns = 1; } if (h.owns) free(h.d); return 0; }
int ok_bool(unsigned long n, char *b) { struct view h; memset(&h, 0, sizeof h); h.d = b; if (n > 2) { h.d = malloc(n); h.own = 1; } if (h.own) free(h.d); return 0; }
int ok_bit(unsigned long n, char *b) { struct view h; memset(&h, 0, sizeof h); h.d = b; if (n > 2) { h.d = malloc(n); h.mine = 1; } if (h.mine) free(h.d); return 0; }
int ok_small(unsigned long n, char *b) { struct view h; memset(&h, 0, sizeof h); h.d = b; if (n > 2) { h.d = malloc(n); h.small = -2; } if (h.small < 0) free(h.d); return 0; }
int ok_size(unsigned long n, char *b) { struct view h; memset(&h, 0, sizeof h); h.d = b; if (n > 2) { h.d = malloc(n); h.size = 8; } if (h.size != 0) free(h.d); return 0; }
int ok_inner(unsigned long n, char *b) { struct view h; memset(&h, 0, sizeof h); h.d = b; if (n > 2) { h.d = malloc(n); h.in.o = 1; } if (h.in.o) free(h.d); return 0; }
int ok_own_room(unsigned long n) { struct view h; memset(&h, 0, sizeof h); h.d = h.room; if (n > 8) { h.d = malloc(n); h.owns = 1; } if (h.owns) free(h.d); return 0; }
int ok_reset(unsigned long n) { struct view h; h.d = malloc(n); h.owns = 1; if (h.owns) free(h.d); memset(&h, 0, sizeof h); if (h.owns) free(h.d); return 0; }
int ok_switch(unsigned long n, char *b) { struct view h; memset(&h, 0, sizeof h); h.d = b; if (n > 2) { h.d = malloc(n); h.owns = 2; } switch (h.owns) { case 2: free(h.d); } return 0; }

/* ---- Leaks ---- */

int leak_never(unsigned long n) { struct pair h; memset(&h, 0, sizeof h); h.a = malloc(n); return 0; }
int leak_other(unsigned long n) { struct pair h; memset(&h, 0, sizeof h); h.a = malloc(n); h.b = malloc(n); free(h.a); return 0; }
/* What was in the structure is lost. */
int leak_over(unsigned long n) { struct pair h; h.a = malloc(n); memset(&h, 0, sizeof h); free(h.a); return 0; }
int leak_room(unsigned long n) { struct text h; h.d = h.room; if (n > 16) h.d = malloc(n); memset(&h, 0, sizeof h); if (h.d != h.room) free(h.d); return 0; }
/* The flag is 0 when it is asked. */
int leak_flag(unsigned long n) { struct view h; h.d = malloc(n); h.owns = 1; memset(&h, 0, sizeof h); if (h.owns) free(h.d); return 0; }

/* ---- Wrong ---- */

int bad_twice(unsigned long n) { struct pair h; memset(&h, 0, sizeof h); h.a = malloc(n); free(h.a); free(h.a); return 0; }
int bad_after(unsigned long n) { struct pair h; h.a = malloc(n); free(h.a); free(h.a); memset(&h, 0, sizeof h); return 0; }
int bad_maybe(unsigned long n) { struct pair h; h.a = malloc(n); free(h.a); if (n > 2) memset(&h, 0, sizeof h); free(h.a); return 0; }
int bad_copy(unsigned long n) { struct pair h; memset(&h, 0, sizeof h); h.a = malloc(n); h.b = h.a; free(h.a); free(h.b); return 0; }
int bad_room(unsigned long n) { struct text h; memset(&h, 0, sizeof h); h.d = h.room; free(h.d); return 0; }
int bad_flag(unsigned long n, char *b) { struct view h; memset(&h, 0, sizeof h); h.d = b; if (n > 2) { h.d = malloc(n); h.owns = 1; } if (!h.owns) free(h.d); return 0; }
int bad_other(unsigned long n, char *b) { struct view h; memset(&h, 0, sizeof h); h.d = b; if (n > 2) { h.d = malloc(n); h.own = 1; } if (h.owns == 0) free(h.d); return 0; }
int bad_kept(unsigned long n) { struct view h; memset(&h, 0, sizeof h); h.d = malloc(n); h.owns = 1; free(h.d); if (h.owns) free(h.d); return 0; }

/* ---- Right, but not known ---- */

/* The size must be that of the structure, and the byte 0. */
int late_part(unsigned long n) { struct pair h; h.a = malloc(n); free(h.a); memset(&h, 0, sizeof h.a); free(h.a); return 0; }
/* The same for numbers. */
int late_eight(unsigned long n, char *b) { struct view h; memset(&h, 0, 16); h.d = b; if (n > 2) { h.d = malloc(n); h.owns = 1; } if (h.owns) free(h.d); return 0; }

/* ---- With --guess ---- */

static void init(struct text *s) { memset(s, 0, sizeof *s); s->d = s->room; }
static void drop(struct text *s) { if (s->d != s->room) free(s->d); memset(s, 0, sizeof *s); }
static void clear(struct pair *p) { free(p->a); free(p->b); memset(p, 0, sizeof *p); }
static void end(struct pair *p) { free(p->a); free(p->b); }
static void open_view(struct view *v) { memset(v, 0, sizeof *v); v->d = v->room; }
static void grow(struct view *v, unsigned long n) { char *q = malloc(n); if (!q) return; if (v->owns) free(v->d); v->d = q; v->owns = 1; }
static void close_view(struct view *v) { if (v->owns) free(v->d); memset(v, 0, sizeof *v); }

int ok_all(unsigned long n) { struct text h; init(&h); if (n > 16) h.d = malloc(n); drop(&h); return 0; }
int ok_two(unsigned long n) { struct text h; init(&h); if (n > 16) h.d = malloc(n); drop(&h); drop(&h); return 0; }
int ok_clear(unsigned long n) { struct pair h; memset(&h, 0, sizeof h); h.a = malloc(n); h.b = malloc(n); clear(&h); clear(&h); return 0; }
int ok_end(unsigned long n) { struct pair h; memset(&h, 0, sizeof h); if (n > 2) h.b = malloc(n); end(&h); return 0; }
int leak_init(unsigned long n) { struct text h; init(&h); if (n > 16) h.d = malloc(n); init(&h); drop(&h); return 0; }
int bad_end(unsigned long n) { struct pair h; memset(&h, 0, sizeof h); h.b = malloc(n); end(&h); end(&h); return 0; }
int bad_drop(unsigned long n) { struct text h; init(&h); if (n > 16) h.d = malloc(n); free(h.d); drop(&h); return 0; }
int ok_view(unsigned long n) { struct view h; open_view(&h); if (n > 8) grow(&h, n); close_view(&h); close_view(&h); return 0; }
int ok_grow(unsigned long n) { struct view h; open_view(&h); grow(&h, n); grow(&h, n + 8); close_view(&h); return 0; }
int leak_view(unsigned long n) { struct view h; open_view(&h); grow(&h, n); open_view(&h); close_view(&h); return 0; }
int bad_view(unsigned long n) { struct view h; open_view(&h); grow(&h, n); free(h.d); close_view(&h); return 0; }

int main(void) { return ok_view(3) + ok_grow(3) + leak_view(3) + bad_view(3) + ok_all(3) + ok_two(3) + ok_clear(3) + ok_end(3) + leak_init(3) + bad_end(3) + bad_drop(3); }
