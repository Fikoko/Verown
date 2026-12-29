/* A pointer goes into a structure, and is read from there. Then the structure still has it, but whoever gets
   the copy releases it. The functions with leak_ in their name lose something. */
#include <stdlib.h>
#include <string.h>

struct person { char *name; int age; };
struct letter { char *text, *title; };
struct late { int age; char *name; };

char *new_text(int n) { return malloc(n + 1); }
void take(char *s) { free(s); }
struct person make(void) { struct person x; x.name = malloc(8); x.age = 0; return x; }
int count(int n) { return n + 1; }

char *ok_returned(int n) {
  struct person x;
  x.name = new_text(n);
  x.age = n;
  return x.name;
}
char *ok_read(int n) {
  struct person x;
  char *t;
  x.name = new_text(n);
  t = x.name;
  if (t) t[0] = 0;
  return t;
}
void ok_passed(int n) {
  struct person x;
  x.name = new_text(n);
  take(x.name);
}
char *ok_copied(int n) {
  struct letter x, y;
  x.text = new_text(n);
  x.title = "hello";
  y = x;
  return y.text;
}
char *ok_filled(void) {
  struct person x = make();
  return x.name;
}
char *ok_between(int n) {
  struct person x, z;
  x.name = new_text(n);
  x.age = count(n);
  z.name = new_text(n);
  take(z.name);
  return x.name;
}
char *ok_loop(int n) {
  struct person x;
  int i;
  x.name = new_text(n);
  for (i = 0; i < n; i++) x.age = i;
  return x.name;
}

/* Right, but reported: only the first field of a structure is followed. */
char *late_second(int n) {
  struct late x;
  x.name = new_text(n);
  return x.name;
}
char *leak_cleared(int n) {
  struct person x;
  x.name = new_text(n);
  if (n > 5) x.name = NULL;
  return x.name;
}
char *leak_replaced(int n) {
  struct person x;
  x.name = new_text(n);
  x.name = new_text(n);
  return x.name;
}
char *leak_other(int n) {
  struct person x, y;
  x.name = new_text(n);
  y.name = new_text(n);
  return y.name;
}
char *leak_early(int n) {
  struct person x;
  x.name = new_text(n);
  if (n > 5) return NULL;
  return x.name;
}
char *leak_moved(int n) {
  struct person x;
  x.name = new_text(n);
  x.name = x.name + 1;
  return x.name;
}
char *leak_overwritten(int n) {
  struct person x, y;
  x.name = new_text(n);
  y.name = NULL;
  x = y;
  return x.name;
}
int leak_kept(int n) {
  struct person x;
  char *t;
  x.name = new_text(n);
  t = x.name;
  return t != NULL;
}
char *leak_twice(int n) {
  struct person x = make();
  x.age = count(n);
  x = make();
  return x.name;
}
