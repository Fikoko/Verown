/* Releasing what never came from `malloc`. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

struct node { struct node *next; int n; };
static char room[64];

/* ---- Right ---- */

/* The array is released on no way, though `p` may point to it. */
int kept_apart(int n) {
  char buf[8]; char *p = buf; int own = 0;
  if (n > 8) { p = malloc(n); if (!p) return -1; own = 1; }
  p[0] = 1;
  if (own) free(p);
  return 0;
}

/* The same question twice. */
int asked_twice(int n) {
  char buf[8]; char *p = buf;
  if (n > 8) { p = malloc(n); if (!p) return -1; }
  p[0] = 1;
  if (n > 8) free(p);
  return 0;
}

/* A pointer that says what to release. */
int to_release(int n) {
  char buf[8]; char *more = NULL; char *p;
  if (n > 8) { more = malloc(n); if (!more) return -1; p = more; } else p = buf;
  p[0] = 1;
  free(more);
  return 0;
}

/* Set on each way before it is released, or after it was an array. */
int set_later(int n) {
  char *p;
  if (n > 0) p = malloc(1); else p = malloc(2);
  free(p);
  p = room;
  p[0] = 1;
  p = malloc(3);
  free(p);
  return 0;
}

/* In a loop: an array first, and then memory from `malloc`. */
int in_turn(int n) {
  char buf[8]; char *p = buf; int i;
  for (i = 0; i < n; i++) {
    char *q = malloc(8);
    if (!q) break;
    if (p != buf) free(p);
    p = q;
  }
  if (p != buf) free(p);
  return i;
}

/* The address of an array is never `NULL`. */
int by_name(int n) {
  char *p = n ? room : NULL;
  if (!p) { p = malloc(4); if (!p) return 1; free(p); return 0; }
  return p[0];
}

int by_case(int n) {
  char buf[8]; char *p = NULL;
  switch (n) {
    case 0: p = buf; break;
    case 1: p = malloc(4); if (p) free(p); break;
    default: free(p);
  }
  return 0;
}

/* This function only gives back one of its arguments. */
static char *either(char *p, char *other) { return p ? p : other; }
int with_default(char *name) { char *p = either(name, "none"); return p[0]; }

int nothing(void) { char *p = NULL; free(p); return 0; }

/* ---- Wrong ---- */

int an_array(void) { char buf[8]; buf[0] = 1; free(buf); return 0; }
int a_global_array(void) { free(room); return 0; }
int a_literal(void) { char *p = "abc"; free(p); return 0; }
int a_structure(void) { struct node here; here.n = 1; free(&here); return 0; }
int a_field(void) { struct node here; int *p = &here.n; free(p); return 0; }
int a_number(void) { free((void *) 16); return 0; }
int a_function(void) { free((void *) nothing); return 0; }
int never_set(int n) { char *p; if (n) p = malloc(4); free(p); return 0; }

/* On one way only. */
int not_asked(int n) {
  char buf[8]; char *p = buf;
  if (n > 8) { p = malloc(n); if (!p) return -1; }
  free(p);
  return 0;
}

/* It may be moved, and is part of the array all the same. */
int moved(int n) {
  char buf[8]; char *p = buf; int i;
  for (i = 0; i < n; i++) p++;
  free(p);
  return 0;
}

/* `strchr` returns a pointer into its argument. */
int found_in(void) { char *p = strchr("abc", 'b'); free(p); return 0; }

/* Through a function that releases it. */
void release(char *p) { if (p) free(p); }
int by_a_function(void) { char buf[8]; release(buf); return 0; }

/* The type says that the structure has no pointers in it. So it is released itself. */
struct point { int x, y; };
void drop_point(struct point *p) { free(p); }
int a_point(void) { struct point here; here.x = 1; drop_point(&here); return 0; }

/* In a loop, from the second time on. */
int second_time(int n) {
  char buf[8]; char *p = malloc(8);
  while (n-- > 0) { free(p); p = buf; }
  return 0;
}

int main(void) {
  int r = kept_apart(4) + kept_apart(20) + asked_twice(4) + asked_twice(20) + to_release(4) + to_release(20) + set_later(1);
  r += in_turn(3) + by_name(0) + by_name(1) + by_case(0) + by_case(1) + by_case(2) + nothing() + with_default(NULL);
  printf("%d\n", r);
  return 0;
}
