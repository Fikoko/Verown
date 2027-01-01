/* Flags that are read into a variable first, or by a small function. */
void *malloc(unsigned long);
void free(void *);

struct t { char *d; int o; };

static int owns(struct t *s) { return s->o; }
static int owns_not_0(struct t *s) { return s->o != 0; }
static int owns_by_if(struct t *s) { if (s->o) return 1; return 0; }
static int has_data(struct t *s) { return s->d != 0; }
static _Bool owns_bool(struct t *s) { return s->o; }

/* ---- Right ---- */

int ok_var(int n) { struct t h; int t; h.o = 0; if (n > 2) { h.d = malloc(4); h.o = 1; } t = h.o; if (t) free(h.d); return 0; }
int ok_owns(int n) { struct t h; h.o = 0; if (n > 2) { h.d = malloc(4); h.o = 1; } if (owns(&h)) free(h.d); return 0; }
int ok_owns_not_0(int n) { struct t h; h.o = 0; if (n > 2) { h.d = malloc(4); h.o = 1; } if (owns_not_0(&h)) free(h.d); return 0; }
int ok_not(int n) { struct t h; h.o = 0; if (n > 2) { h.d = malloc(4); h.o = 1; } if (!owns(&h)) return 0; free(h.d); return 0; }
int ok_owns_by_if(int n) { struct t h; h.o = 0; if (n > 2) { h.d = malloc(4); h.o = 1; } if (owns_by_if(&h)) free(h.d); return 0; }
int ok_has_data(int n) { struct t h; h.d = 0; if (n > 2) { h.d = malloc(4); } if (has_data(&h)) free(h.d); return 0; }
int ok_owns_bool(int n) { struct t h; h.o = 0; if (n > 2) { h.d = malloc(4); h.o = 1; } if (owns_bool(&h)) free(h.d); return 0; }
int ok_twice(struct t *s, int n) { char *p = 0; if (owns(s)) p = malloc(4); if (owns(s)) free(p); return 0; }
int ok_switch(int n) { struct t h; int t; h.o = 0; if (n > 2) { h.d = malloc(4); h.o = 2; } t = h.o; switch (t) { case 2: free(h.d); } return 0; }
int ok_one(int n) { struct t h; h.d = malloc(4); h.o = 1; if (owns(&h)) free(h.d); return 0; }
int ok_switch_field(int n) { struct t h; h.o = 0; if (n > 2) { h.d = malloc(4); h.o = 2; } switch (h.o) { case 2: free(h.d); } return 0; }
int ok_number(int n) { struct t h; int t; h.o = 0; if (n > 2) { h.d = malloc(4); h.o = 2; } t = h.o; if (t == 2) free(h.d); return 0; }
int ok_switch_default(int n) { struct t h; int t; h.o = 0; if (n > 2) { h.d = malloc(4); h.o = 2; } t = h.o; switch (t) { case 2: free(h.d); break; default: break; } return 0; }
int ok_switch_variable(int n) { int o = 0; char *p; if (n > 2) { p = malloc(4); o = 2; } switch (o) { case 2: free(p); } return 0; }

/* ---- Wrong ---- */

int leak_owns(int n) { struct t h; h.o = 0; if (n > 2) { h.d = malloc(4); h.o = 1; } if (!owns(&h)) return 1; return 0; }
int leak_later(int n) { struct t h; int t; h.o = 0; t = h.o; if (n > 2) { h.d = malloc(4); h.o = 1; } if (t) free(h.d); return 0; }
int leak_zero(int n) { struct t h; h.d = malloc(4); h.o = 1; h.o = 0; if (owns(&h)) free(h.d); return 0; }
int bad_owns(int n) { struct t h; h.o = 0; h.d = malloc(4); if (n > 2) { free(h.d); h.o = 1; } if (owns(&h)) free(h.d); return 0; }
/* The flag says 2, and the `switch` only releases for 1. */
int leak_case(int n) { struct t h; int t; h.o = 0; if (n > 2) { h.d = malloc(4); h.o = 2; } t = h.o; switch (t) { case 1: free(h.d); } return 0; }
/* `h.d` was never set where the flag is 1. */
int bad_unset(int n) { struct t h; int t; h.o = 1; if (n > 2) { h.d = malloc(4); h.o = 2; } t = h.o; switch (t) { case 1: case 2: free(h.d); } return 0; }

int main(void) { return 0; }
