/* Conditions about a pointer and several buffers, whose answers are stored before they are used. */
void *malloc(unsigned long);
void free(void *);

struct t { char *d; int o; };

void free2(char *q, char *a, char *b) { if (q != a && q != b) free(q); }
void drop2(struct t *s, char *a, char *b) { if (s->d != a && s->d != b) free(s->d); s->d = 0; }

int ok_and(int n) { char *p; char a[4]; char b[4]; if (n > 2) p = malloc(4); else p = a; if (p != a && p != b) free(p); return 0; }
int ok_or(int n) { char *p; char a[4]; char b[4]; if (n > 2) p = malloc(4); else p = b; if (p == a || p == b) return 0; free(p); return 0; }
int ok_not(int n) { char *p; char a[4]; char b[4]; if (n > 2) p = malloc(4); else p = b; if (!(p == a || p == b)) free(p); return 0; }
int ok_three(int n) { char *p; char a[4]; char b[4]; char c[4]; if (n > 2) p = malloc(4); else if (n) p = a; else p = c; if (p != a && p != b && p != c) free(p); return 0; }
int ok_null_first(int n) { char *p; char a[4]; if (n > 2) p = malloc(4); else p = a; if (p && p != a) free(p); return 0; }
int ok_null_last(int n) { char *p; char a[4]; if (n > 2) p = malloc(4); else p = a; if (p != a && p) free(p); return 0; }
int ok_stored(int n) { char *p; char a[4]; int own; if (n > 2) p = malloc(4); else p = a; own = p != a; if (own) free(p); return 0; }
int ok_field(int n) { struct t h; char a[4]; char b[4]; if (n > 2) h.d = malloc(4); else h.d = b; if (h.d != a && h.d != b) free(h.d); return 0; }
int ok_number(int n) { char *p; char a[4]; if (n > 2) p = malloc(4); else p = a; if (n > 2 && p != a) free(p); return 0; }
int ok_free2(int n) { char *p; char a[4]; char b[4]; if (n > 2) p = malloc(4); else p = b; free2(p, a, b); return 0; }
int ok_drop2(int n) { struct t h; char a[4]; char b[4]; if (n > 2) h.d = malloc(4); else h.d = b; drop2(&h, a, b); return 0; }
/* `h.d` is never `b` here. */
int ok_again(int n) { struct t h; char a[4]; char b[4]; if (n > 2) h.d = malloc(4); else h.d = a; if (h.d != a && h.d != b) { free(h.d); h.d = 0; } if (h.d != a) free(h.d); return 0; }

int leak_number(int n) { char *p; char a[4]; if (n > 2) p = malloc(4); else p = a; if (p != a && n > 5) free(p); return 0; }
int leak_either(int n) { char *p; char a[4]; char b[4]; if (n > 2) p = malloc(4); else p = a; if (p == a || p != b) return 0; free(p); return 0; }
int bad_other(int n) { char *p; char a[4]; char b[4]; char c[4]; if (n > 2) p = malloc(4); else p = c; if (p != a && p != b) free(p); return 0; }
int bad_or(int n) { char *p; char a[4]; char b[4]; if (n > 2) p = malloc(4); else p = a; if (p != a || p != b) free(p); return 0; }
int bad_drop2(int n) { struct t h; char a[4]; char b[4]; char c[4]; if (n > 2) h.d = malloc(4); else h.d = c; drop2(&h, a, b); return 0; }
