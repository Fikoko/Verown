/* As in handing.c, but the pointer is not at the start of the structure, or it is in a structure inside. */
#include <stdlib.h>

struct late { int age; char *name; };
struct buf { int len; char *data; };
struct doc { int id; struct buf body; int pages; };
struct pair { char *left; int n; char *right; };
union word { long number; char *text; };
struct tagged { int kind; union word w; };

char *new_text(int n) { return malloc(n + 1); }
void take(char *s) { free(s); }
struct late make(int n) { struct late x; x.age = n; x.name = malloc(n + 1); return x; }
int count(int n) { return n + 1; }
void fill(char **s);

int ok_test(int n) {
  struct late x;
  x.name = malloc(n + 1);
  if (!x.name) return 1;
  free(x.name);
  return 0;
}
char *ok_made(int n) {
  struct late x = make(n);
  return x.name;
}
void ok_passed(int n) {
  struct late x;
  x.name = new_text(n);
  x.age = count(n);
  take(x.name);
}
char *ok_inside(int n) {
  struct doc d;
  d.body.data = new_text(n);
  d.body.len = n;
  d.pages = 1;
  return d.body.data;
}
char *ok_part(int n) {
  struct doc d;
  struct buf b;
  b.data = new_text(n);
  b.len = n;
  d.body = b;
  d.id = 5;
  return d.body.data;
}
char *ok_taken_out(int n) {
  struct doc d;
  struct buf b;
  d.body.data = new_text(n);
  d.body.len = n;
  b = d.body;
  return b.data;
}
char *ok_right(int n) {
  struct pair p;
  p.left = "left";
  p.right = new_text(n);
  p.n = n;
  return p.right;
}
char *ok_union(int n) {
  struct tagged t;
  t.w.text = new_text(n);
  t.kind = 1;
  return t.w.text;
}
char *ok_variable(void) {
  char *s;
  fill(&s);
  return s;
}
int ok_variable_test(void) {
  char *s;
  fill(&s);
  if (!s) return 1;
  free(s);
  return 0;
}

int leak_test(int n) {
  struct late x;
  x.name = malloc(n + 1);
  if (x.name) return 1;
  free(x.name);
  return 0;
}
char *leak_made(int n) {
  struct late x = make(n), y = make(n);
  x.age = y.age;
  return x.name;
}
char *leak_inside(int n) {
  struct doc d;
  d.body.data = new_text(n);
  d.body.data = NULL;
  return d.body.data;
}
char *leak_part(int n) {
  struct doc d;
  struct buf b;
  d.body.data = new_text(n);
  b.data = NULL;
  b.len = 0;
  d.body = b;
  return d.body.data;
}
char *leak_other_field(int n) {
  struct pair p;
  p.left = "left";
  p.right = new_text(n);
  return p.left;
}
char *leak_union(int n) {
  struct tagged t;
  t.w.text = new_text(n);
  t.w.number = 0;
  return t.w.text;
}
char *leak_variable(void) {
  char *s;
  fill(&s);
  s = NULL;
  return s;
}
