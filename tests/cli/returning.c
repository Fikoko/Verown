/* What a function returns to be released must be something that can be. */

#include <stdlib.h>
#include <string.h>

struct person { char *name; int age; };

/* ---- Proved ---- */

char *ok_copy(const char *s) {
  char *t = malloc(strlen(s) + 1);
  if (!t) return NULL;
  strcpy(t, s);
  return t;
}

/* The caller gives `p` away. */
char *ok_or_new(char *p) { return p ? p : ok_copy("none"); }

char *ok_longer(char *p, size_t n) {
  char *t = realloc(p, n);
  if (!t) { free(p); return NULL; }
  return t;
}

char *ok_last(int n) {
  char *t = NULL;
  while (n--) { free(t); t = ok_copy("abc"); }
  return t;
}

/* ---- Right, but not proved ---- */

/* It keeps the size before what it returns. Only late_free may release this. */
char *late_new(size_t n) {
  size_t *p = malloc(n + 16);
  if (!p) return NULL;
  *p = n;
  return (char *) p + 16;
}
void late_free(char *p) { if (p) free(p - 16); }

/* The structure in between is not followed. */
char *late_through(void) {
  struct person x;
  x.name = ok_copy("abc");
  return x.name;
}

/* ---- Wrong, and not proved ---- */

char *bad_inside(size_t n) {
  char *t = malloc(8);
  if (!t) return NULL;
  return t + n;
}

char *bad_one_way(int n) {
  char *t = ok_copy("abc");
  if (t && n > 1) t += n;
  return t;
}

/* ---- Wrong, and rejected ---- */

char *bad_literal(void) { return "abc"; }

char *bad_found(char c) {
  char *t = ok_copy("abc");
  return t ? strchr(t, c) : NULL;
}

char *bad_borrowed(struct person *p) { return p->name; }
