/* [switch] in programs. Signatures: switches.sig */
#include <stddef.h>
void *malloc(size_t n);
void free(void *p);
void *realloc(void *p, size_t n);
int puts(const char *s);
int read_kind(void);

typedef struct { char *text; size_t kind; } node;

/* ---- Right ---- */
int ok_each(void) {                          /* every case releases it */
  char *p = malloc(8);
  if (!p) return 0;
  switch (read_kind()) {
    case 0: free(p); return 1;
    case 1: p[0] = 'a'; free(p); break;
    default: free(p);
  }
  return 0;
}
int ok_after(void) {                         /* no [default] */
  char *p = malloc(8);
  if (!p) return 0;
  switch (read_kind()) {
    case 0: p[0] = 'a'; break;
    case 1: case 2: case 3: p[0] = 'b';      /* falls through */
    case 4: p[1] = 'c'; break;
  }
  free(p);
  return 0;
}
int ok_loop(void) {                          /* [break] and [continue] in a loop */
  int n = read_kind();
  for (int i = 0; i < n; i++) {
    char *p = malloc(8);
    switch (read_kind()) {
      case 0: free(p); continue;
      case 1: { while (1) { if (i) break; i++; } break; }
      default: if (i > 5) { free(p); return i; }
    }
    free(p);
  }
  return 0;
}
int ok_nested(void) {
  char *p = malloc(8);
  switch (read_kind()) {
    case 0:
      switch (read_kind()) { case 7: free(p); return 1; default: break; }
      /* fallthrough */
    default: free(p); break;
  }
  return 0;
}
int ok_machine(void) {                       /* a state machine */
  char *p = NULL; int state = 0;
  while (state != 3) {
    switch (state) {
      case 0: state = read_kind() ? 1 : 3; break;
      case 1: { char *q = malloc(4); if (q) q[0] = 1; free(q); state = 2; break; }
      case 2: state = 0; break;
      default: return 1;
    }
  }
  free(p);
  return 0;
}
int ok_empty(void) { char *p = malloc(8); switch (read_kind()) { } switch (read_kind()) { default: ; } free(p); return 0; }

/* helpers with a [switch], for which claims are guessed */
char *make(int kind) {
  switch (kind) {
    case 0: return malloc(8);
    case 1: return malloc(16);
    default: return NULL;
  }
}
void clear(node *n) {
  switch (n->kind) { case 1: free(n->text); n->text = NULL; break; default: break; }
}
void drop(char *p, int kind) { switch (kind) { case 0: puts("0"); default: free(p); } }
int ok_helpers(void) {
  char *p = make(read_kind());
  if (p) p[0] = 'a';
  drop(p, read_kind());
  return 0;
}

/* Trusted: the signatures are in switches-trust.sig, and proved. */
char *t_make(int kind) {
  char *p;
  switch (kind) { case 0: p = malloc(8); break; case 1: return malloc(16); default: p = NULL; }
  return p;
}
void t_drop(char *p, int kind) {
  switch (kind) { case 0: free(p); return; case 1: puts("1"); default: free(p); }
}
void t_init(node *n, int kind) {             /* writes all of it in each case */
  switch (kind) {
    case 0: n->kind = 0; n->text = NULL; return;
    default: n->kind = 1; n->text = malloc(8); return;
  }
}
void t_init2(node *n, int kind) {            /* the same with [break] */
  switch (kind) { case 0: n->kind = 0; n->text = NULL; break; default: n->kind = 1; n->text = malloc(8); }
}
void t_clear(node *n) {
  switch (n->kind) { case 0: free(n->text); break; default: free(n->text); }
  n->kind = 0; n->text = NULL;
}
void t_grow(node *n, int kind) {
  char *q;
  switch (kind) {
    case 0: return;
    case 1: q = realloc(n->text, 32); if (q) n->text = q; break;
    default: break;
  }
}
int ok_trusted(void) {
  char *p = t_make(read_kind());
  if (p) p[0] = 'a';
  t_drop(p, read_kind());
  node n; t_init(&n, read_kind()); t_grow(&n, read_kind()); t_clear(&n);
  node l; t_init2(&l, read_kind()); t_clear(&l);
  return 0;
}
/* These do not do what the signatures say. */
void w_drop(char *p, int kind) { switch (kind) { case 0: free(p); break; case 1: break; default: free(p); } }
void w_clear(node *n) { switch (n->kind) { case 1: free(n->text); } }
char *kept;
void w_keep(char *p, int kind) { switch (kind) { case 0: puts(p); break; case 1: kept = p; } }
void w_init1(node *n, int kind) { switch (kind) { case 0: n->kind = 0; break; default: n->kind = 1; n->text = NULL; } }
void w_init2(node *n, int kind) { switch (kind) { case 0: n->kind = 0; n->text = NULL; break; case 1: n->kind = 1; n->text = NULL; } }
void w_init3(node *n, int kind) { switch (kind) { case 0: if (read_kind()) break; default: n->kind = 1; n->text = NULL; } }
char *w_after(char *p, int kind) { switch (kind) { case 1: free(p); default: p[0] = 1; } return p; }
int bad_trusted(void) {
  char *p = malloc(8);
  if (!p) return 0;
  w_keep(p, 1); w_drop(p, 1);
  node n; t_init(&n, 1); w_clear(&n);
  return 0;
}

/* ---- Wrong ---- */
int bad_fall(void) {                         /* the [break] is missing */
  char *p = malloc(8);
  switch (read_kind()) {
    case 0: free(p);
    case 1: free(p); break;
    default: free(p); break;
  }
  return 0;
}
int bad_after(void) {                        /* one case has released it */
  char *p = malloc(8);
  switch (read_kind()) { case 0: free(p); break; case 1: break; }
  free(p);
  return 0;
}
int bad_use(void) {
  char *p = malloc(8);
  if (!p) return 0;
  free(p);
  switch (p[0]) { default: ; }
  return 0;
}
int bad_loop(void) {                         /* released again in the next iteration */
  char *p = malloc(8); int n = read_kind();
  while (n--) switch (read_kind()) { case 0: free(p); continue; case 1: break; default: return 0; }
  return 0;
}
int bad_last(void) {                         /* only wrong if no case is chosen */
  char *p = malloc(8);
  free(p);
  switch (read_kind()) { case 0: return 0; case 1: return 1; }
  puts(p);
  return 0;
}
int bad_inner(void) {                        /* [break] only leaves the [switch] */
  char *p = malloc(8);
  for (;;) { switch (read_kind()) { case 0: free(p); break; default: free(p); return 0; } }
}

/* ---- Leaks ---- */
int leak_case(void) {
  char *p = malloc(8);
  if (!p) return 0;
  switch (read_kind()) { case 0: return 1; default: break; }
  free(p);
  return 0;
}
int leak_none(void) {                        /* no case for other values */
  char *p = malloc(8);
  switch (read_kind()) { case 0: free(p); break; case 1: free(p); break; }
  return 0;
}
int leak_fall(void) {
  char *p = NULL;
  switch (read_kind()) { case 0: p = malloc(8); case 1: p = malloc(16); break; default: return 0; }
  free(p);
  return 0;
}
