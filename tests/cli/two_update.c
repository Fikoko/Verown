/* A program that fills a structure with two pointers and replaces them. It is right. */

#include <stdlib.h>
#include <stdio.h>
struct person { char *name; int age; char *mail; };
void person_fill(struct person *p, int n) { p->name = malloc(n + 1); p->mail = malloc(n + 2); p->age = n; }
int person_try(struct person *p, int n) {
  char *a = malloc(n + 1), *b = malloc(n + 1);
  if (!a || !b) { free(a); free(b); p->name = NULL; p->mail = NULL; return 0; }
  p->name = a; p->mail = b; p->age = n; return 1; }
void person_rename(struct person *p, int n) { char *t = malloc(n + 1); free(p->name); p->name = t; }
void person_remail(struct person *p, int n) { free(p->mail); p->mail = malloc(n + 1); p->age++; }
int person_both(struct person *p, int n) {
  char *a = malloc(n + 1), *b = malloc(n + 1);
  if (!a || !b) { free(a); free(b); return 0; }
  free(p->name); free(p->mail); p->name = a; p->mail = b; return 1; }
int person_grow(struct person *p, int n) { char *t = realloc(p->mail, n); if (!t) return 0; p->mail = t; return 1; }
void person_first(struct person *p, int n) { if (!p->name) p->name = malloc(n); }
void person_set(struct person *p, int n) { if (!p) return; free(p->mail); p->mail = NULL; if (n > 3) p->mail = malloc(n); }
void person_clear(struct person *p) { free(p->name); free(p->mail); p->name = NULL; p->mail = NULL; }
int use(int n) {
  struct person p; person_fill(&p, n); person_rename(&p, n); person_remail(&p, n); person_both(&p, n); person_grow(&p, n); person_first(&p, n); person_set(&p, n);
  person_clear(&p); return 0; }
int use_try(int n) { struct person p; if (person_try(&p, n)) printf("%d\n", p.age); person_clear(&p); return 0; }
int after(int n) { struct person p; person_fill(&p, n); person_clear(&p); person_clear(&p); person_fill(&p, n); person_clear(&p); return 0; }
int main(void) { return use(3) + use_try(4) + after(2); }
