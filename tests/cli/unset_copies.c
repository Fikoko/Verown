/* What was never set in a structure was never set in a copy of it, either. */
void *malloc(unsigned long);
void free(void *);

struct text { char *data; int len; };
struct page { int number; struct text body; };

void take(struct text t);

int ok_set(int n) { struct text t; struct text u; t.data = malloc(4); t.len = n; u = t; n = u.len; free(u.data); return n; }
int ok_null(int n) { struct text t; struct text u; t.data = 0; if (n > 2) t.data = malloc(4); u = t; free(u.data); return 0; }
int ok_later(int n) { struct text t; struct text u; u = t; u.data = malloc(4); u.len = n; n = u.len; free(u.data); return n; }
/* Only `len` was never set, and nothing reads it. */
int ok_part(void) { struct text t; struct text u; t.data = malloc(4); u = t; free(u.data); return 0; }
int ok_over(int n) { struct text t; struct text u; struct text v; v.data = 0; v.len = n; u = t; u = v; free(u.data); return u.len; }
int ok_inner(int n) { struct page p; struct text t; p.number = n; t.data = malloc(4); p.body = t; free(p.body.data); return p.number; }
int ok_source(int n) { struct text t; struct text u; u.data = 0; t = u; t.data = malloc(4); u = t; t.data = 0; free(u.data); return n; }
/* `u` is only used where `t` was set. */
int ok_when(int n) { struct text t; struct text u; if (n > 2) t.data = malloc(4); u = t; if (n > 2) free(u.data); return 0; }

/* ---- Wrong ---- */

int bad_free(int n) { struct text t; struct text u; if (n > 2) t.data = malloc(4); u = t; free(u.data); return 0; }
int bad_twice(int n) { struct text t; struct text u; struct text v; if (n > 2) t.data = malloc(4); u = t; v = u; free(v.data); return 0; }
int bad_read(void) { struct text t; struct text u; t.len = 1; u = t; return u.data[0]; }
int bad_number(void) { struct text t; struct text u; t.data = 0; u = t; return u.len; }
int bad_into(int n) { struct page p; struct text t; if (n > 2) t.data = malloc(4); p.number = n; p.body = t; free(p.body.data); return 0; }
int bad_from(int n) { struct page p; struct text t; if (n > 2) p.body.data = malloc(4); t = p.body; free(t.data); return 0; }
int bad_page(int n) { struct page p; struct page q; if (n > 2) p.body.data = malloc(4); q = p; free(q.body.data); return 0; }
int bad_replaced(void) { struct text t; struct text u; u.data = 0; u = t; free(u.data); return 0; }
int bad_loop(int n) { struct text t; struct text u; while (n > 0) { u = t; n--; } u = t; free(u.data); return 0; }
int bad_source(void) { struct text t; struct text u; t.len = 1; u = t; u.data = 0; free(t.data); return u.len; }
int bad_taken(void) { struct text t; struct text u; u = t; take(u); return 0; }
