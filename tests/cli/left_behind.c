/* A function with `update` may not leave a pointer to released memory behind, also if the pointer is not in a structure, or deep inside. */

void *malloc(unsigned long);
void free(void *);

struct s1 { char *p; };
struct s2 { int a; struct s1 x; };
struct s3 { int a; struct s2 x; };
struct s4 { int a; struct s3 x; };
struct s5 { int a; struct s4 x; };
struct s6 { int a; struct s5 x; };
struct s7 { int a; struct s6 x; };

int empty(char **s, int n) { free(*s); *s = 0; return n; }
int maybe(char **s, int n) { if (n == 1) { free(*s); *s = 0; } return n; }
int deep(struct s7 *s, int n) { free(s->x.x.x.x.x.x.p); s->x.x.x.x.x.x.p = malloc(n); return 1; }

int bad_left(char **s, int n) { free(*s); return n; }
int bad_copy(char **s, int n) { char *old = *s; free(old); return n; }
int bad_maybe(char **s, int n) { if (n == 1) free(*s); return n; }
int bad_deep(struct s7 *s, int n) { free(s->x.x.x.x.x.x.p); return n; }
