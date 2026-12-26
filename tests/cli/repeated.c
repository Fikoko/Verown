/* Two `if`s with the same condition go the same way, if nothing changes its variables in between. */

#include <stdlib.h>
#include <string.h>

int use(char *p);

/* ---- These are right. ---- */

void same_flag(int on) {
  char *p;
  if (on) p = malloc(10);
  use("between");
  if (on) free(p);
}

void same_number(int n) {
  char *p;
  if (n > 5) p = malloc(10);
  if (n > 5) free(p);
}

/* The second condition is the opposite of the first one. */
void opposite(int n) {
  char *p = malloc(10);
  if (n > 5) free(p);
  if (n <= 5) free(p);
}

void both(int a, int b) {
  char *p;
  if (a && b == 3) p = malloc(10);
  use("between");
  if (a && b == 3) free(p);
}

/* What is known stays known in a loop and after it, if the loop does not set the variable. */
void loop_between(int n, int count) {
  char *p;
  int i;
  if (n != 0) p = malloc(10);
  for (i = 0; i < count; i++) {
    if (n) use(p);
  }
  if (n) free(p);
}

void switch_between(int n, int kind) {
  char *p;
  if (n < 0) p = malloc(10);
  switch (kind) {
    case 1: use("one"); break;
    default: if (n < 0) use(p);
  }
  if (n < 0) free(p);
}

/* A variable that remembers which way it was. */
void remembers(int c) {
  char *p;
  int have = 0;
  if (c > 3) { p = malloc(10); have = 1; }
  if (c == 7) use("seven");
  c = 0;
  if (have) free(p);
}

void copy_of_flag(int on) {
  char *p;
  int saved = on;
  if (on) p = malloc(10);
  on = 0;
  if (saved) free(p);
}

void other_pointer(const char *name) {
  char *p;
  if (name != NULL) p = malloc(10);
  use("between");
  if (name) free(p);
}

void flag_bits(int flags) {
  char *p;
  if (flags & 4) p = malloc(10);
  if ((flags & 4) != 0) use(p);
  if (flags & 4) free(p);
}

/* ---- These are not. ---- */

void other_number(int n) {
  char *p = malloc(10);
  if (n > 5) free(p);
  if (n > 4) use(p);
  else free(p);
}

void changed(int on) {
  char *p = malloc(10);
  if (on) free(p);
  on = use("between");
  if (!on) free(p);
}

void changed_in_loop(int on, int count) {
  char *p = malloc(10);
  int i;
  if (on) free(p);
  for (i = 0; i < count; i++) on = !on;
  if (!on) free(p);
}

void twice(int on) {
  char *p = malloc(10);
  if (on) free(p);
  use("between");
  if (on) free(p);
}

void wrong_way(int on) {
  char *p = malloc(10);
  if (on) free(p);
  if (on) use(p);
}

void leaks_if_off(int on) {
  char *p = malloc(10);
  if (on) use(p);
  if (on) free(p);
}

/* ---- Not followed: a `size_t` could hold an address, and Verown does not say how those compare. ---- */

void large_number(size_t n) {
  char *p;
  if (n > 5) p = malloc(10);
  if (n > 5) free(p);
}

/* But whether it is 0 is followed. */
void large_zero(size_t n) {
  char *p;
  if (n != 0) p = malloc(n);
  if (n) free(p);
}

int main(void) {
  same_flag(1); same_number(7); opposite(3); both(1, 3); loop_between(1, 3); switch_between(-1, 2);
  remembers(5); copy_of_flag(1); other_pointer("x"); flag_bits(4); large_number(9); large_zero(9);
  return 0;
}
