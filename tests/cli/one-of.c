/* Functions that return one of several arguments. */
#include <stdlib.h>
#include <string.h>

struct node { int key; struct node *next; };

char *either(char *p, char *other) { return p ? p : other; }
char *longer(char *p, char *q) { return strlen(p) > strlen(q) ? p : q; }
char *pick(int which, char *a, char *b, char *c) { if (which == 0) return a; if (which == 1) return b; return c; }
char *checked(int n, char *p, char *q) { if (n < 0) return NULL; if (n > 0) return p; return q; }
struct node *smaller(struct node *a, struct node *b) { struct node *best = a; if (b->key < best->key) best = b; return best; }
/* The one that has the first smaller character. */
char *before(const char *a, const char *b, char *p, char *q) {
  size_t i = 0;
  while (a[i] && a[i] == b[i]) i++;
  if (a[i] < b[i]) return p;
  return q;
}

/* ---- Right ---- */

int with_default(char *name) { char *p = either(name, "none"); return p[0]; }

int longer_of_two(void) {
  char *a = malloc(8); if (!a) return 1;
  char *b = malloc(8); if (!b) { free(a); return 1; }
  strcpy(a, "one"); strcpy(b, "three");
  char *c = longer(a, b);
  int r = c[0];
  free(a); free(b);
  return r;
}

int one_is_not_new(void) {
  char *a = malloc(8); if (!a) return 1;
  a[0] = 0;
  char *c = either(a, "x");
  int r = c[0];
  free(a);
  return r;
}

int the_same_twice(void) { char *a = malloc(8); if (!a) return 1; a = either(a, a); free(a); return 0; }

int one_of_three(int n) {
  char *a = malloc(8); char buf[4] = "buf";
  if (!a) return 1;
  strcpy(a, "new");
  char *c = pick(n, a, buf, "text");
  int r = c[1];
  free(a);
  return r;
}

int or_nothing(int n) {
  char *a = malloc(8); if (!a) return 1;
  a[0] = 1;
  char *c = checked(n, a, "x");
  int r = c ? c[0] : 0;
  free(a);
  return r;
}

int nodes(void) {
  struct node *a = malloc(sizeof *a); if (!a) return 1;
  struct node *b = malloc(sizeof *b); if (!b) { free(a); return 1; }
  a->key = 1; b->key = 2; a->next = b->next = NULL;
  struct node *s = smaller(a, b);
  int r = s->key;
  free(b); free(a);
  return r;
}

int compared(void) {
  char *a = malloc(4); if (!a) return 1;
  a[0] = 0;
  char *c = before("abc", "abd", a, "x");
  int r = c[0];
  free(a);
  return r;
}

/* The result is not used. */
int unused(void) { char *a = malloc(4); either(a, "x"); free(a); return 0; }

/* The last one is replaced in each round. */
int in_a_loop(void) {
  static char start[8];
  char *last = NULL;
  for (int i = 0; i < 5; i++) {
    char *n = malloc(4);
    if (!n) break;
    n[0] = 1;
    char *c = either(last, start);
    n[1] = c[0];
    free(last);
    last = n;
  }
  free(last);
  return 0;
}

/* ---- Right, because of what the functions ask ---- */

char *when(int n, char *p, char *q) { if (n > 0) return p; return q; }

/* `a` is not NULL here, so it is what the function returns. */
int not_null(void) { char *a = malloc(4); if (!a) return 1; char *c = either(a, "x"); free(c); return 0; }

int first_null(void) { char *a = malloc(4); if (a == NULL) return 1; char *b = either(NULL, a); free(b); return 0; }

/* The caller asks the same. */
int asks_again(int n) {
  char *a = malloc(4); if (!a) return 1;
  char *c = when(n, a, "x");
  if (n > 0) free(c); else free(a);
  return 0;
}

int with_constants(void) {
  char *a = malloc(4); if (!a) return 1;
  char *b = malloc(4); if (!b) { free(a); return 1; }
  char *c = when(1, a, "x"), *d = when(0, "x", b);
  free(c); free(d);
  return 0;
}

int own_name(char *name) {
  char *own = NULL;
  if (!name) { own = malloc(4); if (!own) return 1; own[0] = 0; }
  char *c = either(name, own);
  int r = c[0];
  free(own);
  return r;
}

int three_ways(int n) {
  char *a = malloc(4); if (!a) return 1;
  char *c = pick(n, "x", a, "y");
  if (n == 0) free(a); else if (n == 1) free(c); else free(a);
  return 0;
}

/* The function asks for 0 first. This says something about 1, too. */
int another_order(int n) {
  char *a = malloc(4); if (!a) return 1;
  char *c = pick(n, "x", a, "y");
  if (n == 1) free(c); else free(a);
  return 0;
}

/* ---- Wrong ---- */

/* This is the text if there is no memory. */
int may_be_text(void) { char *a = malloc(4); char *c = either(a, "x"); free(c); return 0; }

int other_question(int n) {
  char *a = malloc(4); if (!a) return 1;
  char *c = when(n, a, "x");
  if (n < 0) free(c); else free(a);
  return 0;
}

/* `n` is another number when the caller asks. */
int changed_between(int n) {
  char *a = malloc(4); if (!a) return 1;
  char *c = when(n, a, "x");
  n = n + 1;
  if (n > 0) free(c); else free(a);
  return 0;
}

int lost_if_not(int n) {
  char *a = malloc(4); if (!a) return 1;
  char *c = when(n, a, "x");
  if (n > 0) free(c);
  return 0;
}

int used_after(void) {
  char *a = malloc(8); if (!a) return 1;
  char *b = malloc(8); if (!b) { free(a); return 1; }
  strcpy(a, "three"); strcpy(b, "one");
  char *c = longer(a, b);
  free(a);
  int r = c[0];
  free(b);
  return r;
}

int other_used_after(void) {
  char *a = malloc(8); if (!a) return 1;
  strcpy(a, "text");
  char *c = longer("x", a);
  free(a);
  return c[0];
}

int released_twice(int n) {
  char *a = malloc(4); char *b = malloc(4);
  char *c = checked(n, a, b);
  free(c); free(a); free(b);
  return 0;
}

int releases_text(int n) { char *a = malloc(4); if (!a) return 1; char *c = pick(n, a, a, "x"); free(c); return 0; }

int given_after(void) { char *a = malloc(8); if (!a) return 1; a[0] = 0; free(a); char *c = longer(a, "x"); return c == NULL; }

/* One of the two is lost. */
int one_is_lost(int n) {
  char *a = malloc(4); if (!a) return 1;
  char *b = malloc(4); if (!b) { free(a); return 1; }
  char *c = checked(1 + n, a, b);
  free(c);
  return 0;
}

/* ---- What the tool cannot follow ---- */

/* The result is inside of an argument. */
char *skipped(char *p, char *q) { if (*p == ' ') return p + 1; return q; }
/* This changes something. */
char *keeps(char **slot, char *p, char *q) { *slot = p; return p ? p : q; }

int main(void) {
  with_default(NULL); longer_of_two(); one_is_not_new(); the_same_twice(); one_of_three(2); or_nothing(0); nodes(); compared(); unused(); in_a_loop();
  not_null(); first_null(); asks_again(0); asks_again(1); with_constants(); own_name(NULL); own_name("me"); three_ways(0); three_ways(1);
  another_order(0); another_order(1); another_order(2);
  return 0;
}
