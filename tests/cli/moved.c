/* Releasing a pointer that does not point to the start of what `malloc` returned. */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

struct pair { int first; int second; int more[4]; };

/* ---- Right ---- */

/* The start is kept in another variable. */
int kept(void) {
  char *s = malloc(8); char *p;
  if (!s) return 1;
  strcpy(s, "  text");
  for (p = s; *p == ' '; p++) ;
  int r = *p;
  free(s);
  return r;
}

/* Forward and back. */
int there_and_back(void) {
  char *p = malloc(8);
  if (!p) return 1;
  p++; p[0] = 1; p--;
  free(p);
  return 0;
}

/* Set again. */
int again(void) {
  char *s = malloc(8); char *p = s;
  if (!s) return 1;
  p += 3; *p = 1; p = s;
  free(p);
  return 0;
}

/* Back to the start in a loop. */
int down(void) {
  char *s = malloc(8); char *p;
  if (!s) return 1;
  p = s + 7;
  while (p != s) *p-- = 1;
  free(p);
  return 0;
}

/* The first field is at the start. */
int first_field(void) {
  struct pair *x = malloc(sizeof *x); int *p;
  if (!x) return 1;
  p = &x->first;
  free(p);
  return 0;
}

/* The size is kept before what the caller gets. These two functions know of each other. */
char *sized_new(size_t n) {
  size_t *p = malloc(n + sizeof(size_t));
  if (!p) return NULL;
  *p = n;
  return (char *) (p + 1);
}
void sized_free(char *p) { if (p) free((size_t *) p - 1); }
int with_size(void) { char *p = sized_new(8); if (!p) return 1; p[0] = 1; sized_free(p); return 0; }

/* The same in one function. */
int in_place(void) {
  char *all = malloc(24), *p;
  if (!all) return 1;
  p = all + 16; p[0] = 1;
  free(p - 16);
  return 0;
}

/* It is given to a function that moves it back. */
int gives_moved(void) {
  size_t *p = malloc(16);
  if (!p) return 1;
  sized_free((char *) (p + 1));
  return 0;
}

/* ---- Wrong ---- */

int next_one(void) { char *p = malloc(8); if (!p) return 1; free(p + 1); return 0; }
int one_before(void) { int *p = malloc(8); if (!p) return 1; free(p - 1); return 0; }
int stepped(void) { char *p = malloc(8); if (!p) return 1; p++; free(p); return 0; }
int element(void) { int *p = malloc(8); if (!p) return 1; free(&p[1]); return 0; }
int field(void) { struct pair *x = malloc(sizeof *x); if (!x) return 1; free(&x->second); return 0; }
int array_field(void) { struct pair *x = malloc(sizeof *x); if (!x) return 1; free(x->more); return 0; }
int as_number(void) { char *p = malloc(8); if (!p) return 1; free((void *) ((uintptr_t) p + 4)); return 0; }

/* The classic one: skips the spaces, and releases what is left. */
int skipped(void) {
  char *s = malloc(8);
  if (!s) return 1;
  strcpy(s, "  text");
  while (*s == ' ') s++;
  free(s);
  return 0;
}

/* On one way only. */
int sometimes(int n) {
  char *p = malloc(8);
  if (!p) return 1;
  if (n) p += 2;
  free(p);
  return 0;
}

/* Not far enough back. */
int not_back(void) { char *p = malloc(24); if (!p) return 1; p += 16; free(p - 8); return 0; }

/* A parameter, and what a function of the program returns. */
void drops_next(char *p) { free(p + 1); }
char *make(void) { return malloc(8); }
int from_a_function(void) { char *p = make(); if (!p) return 1; free(p + 1); return 0; }

/* `realloc` needs the start, too. */
int grown(void) { char *p = malloc(8); if (!p) return 1; p = realloc(p + 1, 16); free(p); return 0; }

int main(void) {
  int r = kept() + there_and_back() + again() + down() + first_field() + with_size() + in_place() + gives_moved();
  printf("%d\n", r);
  return 0;
}
