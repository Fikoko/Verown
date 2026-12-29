/* What a function returns to be released must be something that can be. */

#include <stdlib.h>
#include <string.h>

struct person { char *name; int age; };
struct letter { char *text, *title; };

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

/* Through a structure of the function itself. */
char *ok_through(void) {
  struct person x;
  x.name = ok_copy("abc");
  return x.name;
}

/* Only `text` is returned, and what is in the other field does not matter. */
char *ok_copied(void) {
  struct letter x, y;
  x.text = ok_copy("abc");
  x.title = "hello";
  y = x;
  return y.text;
}

struct person make(const char *s) {
  struct person x;
  x.name = ok_copy(s);
  x.age = 1;
  return x;
}
char *name_of(struct person x) { return x.name; }
int age_of(const struct person *x) { return x->age; }

/* The structure is filled by one function, read by others, and gives its pointer to the last one. */
char *ok_unwrapped(void) {
  struct person x = make("abc");
  if (age_of(&x) > 5) { free(x.name); return NULL; }
  return name_of(x);
}

/* What renew leaves in the structure is to be released, as its claim says. */
void renew(struct person *x) { free(x->name); x->name = ok_copy("new"); }
char *ok_renewed(int n) {
  struct person x = make("abc");
  if (n) renew(&x);
  return x.name;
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

char *bad_through(size_t n) {
  struct person x;
  x.name = ok_copy("abc");
  if (x.name) x.name += n;
  return x.name;
}

/* The function that gets the address changes the pointer. */
void skip(struct person *x) { if (x->name) x->name++; }
char *bad_skipped(void) {
  struct person x = make("abc");
  skip(&x);
  return x.name;
}

char *bad_copied(size_t n) {
  struct person x, y;
  y = make("abc");
  if (y.name) y.name += n;
  x = y;
  return x.name;
}

/* ---- Wrong, and rejected ---- */

char *bad_literal(void) { return "abc"; }

char *bad_found(char c) {
  char *t = ok_copy("abc");
  return t ? strchr(t, c) : NULL;
}

char *bad_borrowed(struct person *p) { return p->name; }
