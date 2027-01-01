/* A field holds new memory or the address of a buffer on the stack, and a comparison with the buffer tells which. */
void *malloc(unsigned long);
void free(void *);

struct text { char *data; int len; };
struct page { int number; struct text body; };
struct small { char *data; char room[8]; };

int ok_differs(int n) { struct text t; char b[4]; if (n > 4) t.data = malloc(n); else t.data = b; if (t.data != b) free(t.data); return 0; }
int ok_equal(int n) { struct text t; char b[4]; if (n > 4) t.data = malloc(n); else t.data = b; if (b == t.data) return 1; free(t.data); return 0; }
int ok_not(int n) { struct text t; char b[4]; t.data = b; if (n > 4) t.data = malloc(n); if (!(t.data == b)) { free(t.data); t.data = b; } return 0; }
int ok_inner(int n) { struct page p; char b[4]; if (n > 4) p.body.data = malloc(n); else p.body.data = b; if (p.body.data != b) free(p.body.data); return 0; }
int ok_copy(int n) { struct text t; struct text u; char b[4]; if (n > 4) t.data = malloc(n); else t.data = b; u = t; if (u.data != b) free(u.data); return 0; }
int ok_empty(void) { struct text t; char b[4]; t.data = malloc(0); if (t.data != b) free(t.data); return 0; }
/* The result of `malloc` is never the address of the buffer, so there is nothing to release on the other way. */
int ok_only(int n) { struct text t; char b[4]; t.data = malloc(n); if (t.data != b) free(t.data); return 0; }

/* ---- Leaks ---- */

int leak_differs(int n) { struct text t; char b[4]; if (n > 4) t.data = malloc(n); else t.data = b; if (t.data == b) return 1; return 0; }
int leak_lost(int n) { struct text t; char b[4]; if (n > 4) t.data = malloc(n); else t.data = b; if (t.data != b) t.data = b; return 0; }
int leak_other(int n) { struct text t; struct text u; char b[4]; t.data = malloc(n); u.data = b; if (u.data != b) free(t.data); return 0; }

/* ---- Wrong ---- */

int bad_equal(int n) { struct text t; char b[4]; if (n > 4) t.data = malloc(n); else t.data = b; if (t.data == b) free(t.data); return 0; }
int bad_buffer(int n) { struct text t; char b[4]; char c[4]; if (n > 4) t.data = malloc(n); else t.data = b; if (t.data != c) free(t.data); return 0; }
int bad_twice(int n) { struct text t; char b[4]; if (n > 4) t.data = malloc(n); else t.data = b; if (t.data != b) free(t.data); if (t.data != b) free(t.data); return 0; }

/* ---- Right, but not followed: the buffer is a field, too ---- */

int room_leak(int n) { struct small s; s.data = malloc(n); if (s.data != s.room) free(s.data); return 0; }
int room_rejected(int n) { struct small s; if (n > 8) s.data = malloc(n); else s.data = s.room; if (s.data != s.room) free(s.data); return 0; }
