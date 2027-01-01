/* Structures that are cleared with memset. All pointers in them are NULL then. */
void *malloc(unsigned long);
void free(void *);
void *memset(void *, int, unsigned long);

struct pair { char *a; int n; char *b; };
struct text { char *d; unsigned long n; char room[16]; };

/* ---- Right ---- */

int ok_first(unsigned long n) { struct pair h; memset(&h, 0, sizeof h); h.a = malloc(n); free(h.a); return 0; }
int ok_both(unsigned long n) { struct pair h; memset(&h, 0, sizeof h); h.a = malloc(n); if (h.a) h.b = malloc(n); free(h.b); free(h.a); return 0; }
int ok_some(unsigned long n) { struct pair h; memset(&h, 0, sizeof h); if (n > 2) h.a = malloc(n); free(h.a); free(h.b); return 0; }
int ok_error(unsigned long n) { struct pair h; int r = 1; memset(&h, 0, sizeof h); h.a = malloc(n); if (!h.a) goto out; h.b = malloc(n); if (!h.b) goto out; r = 0; out: free(h.a); free(h.b); return r; }
int ok_again(unsigned long n) { struct pair h; h.a = malloc(n); free(h.a); memset(&h, 0, sizeof(struct pair)); free(h.a); return 0; }
int ok_loop(int n) { struct pair h; int i; for (i = 0; i < n; i++) { memset(&h, 0, sizeof h); h.a = malloc(8); free(h.a); free(h.b); } return 0; }
int ok_room(unsigned long n) { struct text h; memset(&h, 0, sizeof h); h.d = h.room; if (n > 16) h.d = malloc(n); if (h.d != h.room) free(h.d); return 0; }
int ok_null(unsigned long n) { struct text h; memset(&h, 0, sizeof h); if (n > 16) h.d = malloc(n); else if (n > 2) h.d = h.room; if (h.d != h.room) free(h.d); return 0; }

/* ---- Leaks ---- */

int leak_never(unsigned long n) { struct pair h; memset(&h, 0, sizeof h); h.a = malloc(n); return 0; }
int leak_other(unsigned long n) { struct pair h; memset(&h, 0, sizeof h); h.a = malloc(n); h.b = malloc(n); free(h.a); return 0; }
/* What was in the structure is lost. */
int leak_over(unsigned long n) { struct pair h; h.a = malloc(n); memset(&h, 0, sizeof h); free(h.a); return 0; }
int leak_room(unsigned long n) { struct text h; h.d = h.room; if (n > 16) h.d = malloc(n); memset(&h, 0, sizeof h); if (h.d != h.room) free(h.d); return 0; }

/* ---- Wrong ---- */

int bad_twice(unsigned long n) { struct pair h; memset(&h, 0, sizeof h); h.a = malloc(n); free(h.a); free(h.a); return 0; }
int bad_after(unsigned long n) { struct pair h; h.a = malloc(n); free(h.a); free(h.a); memset(&h, 0, sizeof h); return 0; }
int bad_maybe(unsigned long n) { struct pair h; h.a = malloc(n); free(h.a); if (n > 2) memset(&h, 0, sizeof h); free(h.a); return 0; }
int bad_copy(unsigned long n) { struct pair h; memset(&h, 0, sizeof h); h.a = malloc(n); h.b = h.a; free(h.a); free(h.b); return 0; }
int bad_room(unsigned long n) { struct text h; memset(&h, 0, sizeof h); h.d = h.room; free(h.d); return 0; }

/* ---- Right, but not known ---- */

/* The size must be that of the structure, and the byte 0. */
int late_part(unsigned long n) { struct pair h; h.a = malloc(n); free(h.a); memset(&h, 0, sizeof h.a); free(h.a); return 0; }
/* This is only known for pointers, not for numbers. */
int late_flag(unsigned long n) { struct pair h; char *p; memset(&h, 0, sizeof h); if (n > 2) { p = malloc(n); h.n = 1; } if (h.n) free(p); return 0; }

/* ---- With --guess ---- */

static void init(struct text *s) { memset(s, 0, sizeof *s); s->d = s->room; }
static void drop(struct text *s) { if (s->d != s->room) free(s->d); memset(s, 0, sizeof *s); }
static void clear(struct pair *p) { free(p->a); free(p->b); memset(p, 0, sizeof *p); }
static void end(struct pair *p) { free(p->a); free(p->b); }

int ok_all(unsigned long n) { struct text h; init(&h); if (n > 16) h.d = malloc(n); drop(&h); return 0; }
int ok_two(unsigned long n) { struct text h; init(&h); if (n > 16) h.d = malloc(n); drop(&h); drop(&h); return 0; }
int ok_clear(unsigned long n) { struct pair h; memset(&h, 0, sizeof h); h.a = malloc(n); h.b = malloc(n); clear(&h); clear(&h); return 0; }
int ok_end(unsigned long n) { struct pair h; memset(&h, 0, sizeof h); if (n > 2) h.b = malloc(n); end(&h); return 0; }
int leak_init(unsigned long n) { struct text h; init(&h); if (n > 16) h.d = malloc(n); init(&h); drop(&h); return 0; }
int bad_end(unsigned long n) { struct pair h; memset(&h, 0, sizeof h); h.b = malloc(n); end(&h); end(&h); return 0; }
int bad_drop(unsigned long n) { struct text h; init(&h); if (n > 16) h.d = malloc(n); free(h.d); drop(&h); return 0; }

int main(void) { return ok_all(3) + ok_two(3) + ok_clear(3) + ok_end(3) + leak_init(3) + bad_end(3) + bad_drop(3); }
