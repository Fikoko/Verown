/* Functions that read the flag and the pointer into variables before they release it. This is for `--guess`: no function shows by itself that a `struct view` owns memory. */
void *malloc(unsigned long);
void free(void *);

struct view { char *data; int owns; };

void set(struct view *v, char *p, int owns) { v->data = p; v->owns = owns; }

void drop(struct view *v) { char *q = v->data; int w = v->owns; v->owns = 0; v->data = 0; if (w) free(q); }
void drop_both(struct view *v) { if (v->data && v->owns) free(v->data); v->data = 0; v->owns = 0; }
void drop_return(struct view *v) { int w = v->owns != 0; int u = w; if (!u) return; free(v->data); v->owns = 0; }
/* This one leaves the flag as it was. */
void drop_keep(struct view *v) { char *q = v->data; int w = v->owns; if (w) free(q); }

/* ---- Right ---- */

void ok_own(void) { struct view v; set(&v, malloc(4), 1); drop(&v); }
void ok_either(int n) { struct view v; char b[4]; if (n > 2) set(&v, malloc(4), 1); else set(&v, b, 0); drop(&v); }
void ok_twice(int n) { struct view v; char b[4]; if (n > 2) set(&v, malloc(4), 1); else set(&v, b, 0); drop(&v); drop(&v); }
void ok_both(int n) { struct view v; char b[4]; if (n > 2) set(&v, malloc(4), 1); else set(&v, b, 0); drop_both(&v); }
void ok_return(int n) { struct view v; char b[4]; if (n > 2) set(&v, malloc(4), 1); else set(&v, b, 0); drop_return(&v); drop_return(&v); }
void ok_keep(int n) { struct view v; char b[4]; if (n > 2) set(&v, malloc(4), 1); else set(&v, b, 0); drop_keep(&v); }

/* ---- Wrong ---- */

void bad_keep(void) { struct view v; set(&v, malloc(4), 1); drop_keep(&v); drop_keep(&v); }
void bad_flag(void) { struct view v; char b[4]; set(&v, b, 0); v.owns = 1; drop(&v); }
void leak_flag(void) { struct view v; set(&v, malloc(4), 1); v.owns = 0; drop(&v); }
void leak_again(void) { struct view v; set(&v, malloc(4), 1); set(&v, malloc(4), 1); drop(&v); }

int main(void) { ok_own(); ok_either(3); ok_twice(3); ok_both(1); ok_return(3); ok_keep(3); return 0; }
