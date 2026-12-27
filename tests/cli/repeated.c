/* Two `if`s with the same condition go the same way, if nothing changes its variables in between. */

#include <stdint.h>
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

/* A `size_t` or `long` could hold an address, but comparing the same ones again gives the same answer. */
void large_number(size_t n) {
  char *p;
  if (n > 5) p = malloc(10);
  if (n > 5) free(p);
}

void large_opposite(size_t len, size_t cap) {
  char *p = malloc(10);
  if (len < cap) free(p);
  use("between");
  if (len >= cap) free(p);
}

void large_and_small(size_t len, int i) {
  char *p;
  int fits = i >= 0 && (size_t) i < len;
  if (fits) p = malloc(10);
  if (fits) free(p);
}

void large_equal(size_t len, size_t cap) {
  char *p;
  if (len == cap) p = malloc(10);
  while (len != cap && use("smaller")) use("between");
  if (len == cap) free(p);
}

void below_zero(long n) {
  char *p;
  if (n < 0) p = malloc(10);
  if (n < 0) free(p);
}

/* Without a sign, `n > 0` says the same as `n != 0`. */
void more_than_none(size_t n) {
  char *p;
  if (n > 0) p = malloc(n);
  if (n) use(p);
  if (n != 0) free(p);
}

void large_zero(size_t n) {
  char *p;
  if (n != 0) p = malloc(n);
  if (n) free(p);
}

/* Calculations with them are followed, too. */
void large_sum(size_t len, size_t cap) {
  char *p;
  if (len + 1 > cap) p = malloc(10);
  if (len + 1 > cap) free(p);
}

void large_sum_kept(size_t len, size_t cap) {
  char *p;
  size_t need = len + 1;
  if (need > cap) p = malloc(10);
  if (need > cap) free(p);
}

void large_opposite_sum(size_t len, size_t more, size_t cap) {
  char *p = malloc(10);
  if (len + more <= cap) free(p);
  use("between");
  if (len + more > cap) free(p);
}

void large_product(size_t n, size_t size) {
  char *p;
  if (size && n > SIZE_MAX / size) return;
  if (n * size) p = malloc(n * size);
  if (n * size != 0) free(p);
}

void large_bits(size_t n) {
  char *p;
  if (n & (n - 1)) p = malloc(10);
  if ((n & (n - 1)) != 0) free(p);
}

void long_difference(long from, long to) {
  char *p;
  if (to - from > 5) p = malloc(10);
  if (to - from > 5) free(p);
}

void large_and_shifted(size_t n, int k) {
  char *p;
  int big = (n >> 3) + k > 9;
  if (big) p = malloc(10);
  if ((n >> 3) + k > 9) free(p);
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

void other_large(size_t n) {
  char *p = malloc(10);
  if (n > 5) free(p);
  if (n > 4) use(p);
  else free(p);
}

void large_changed(size_t n) {
  char *p = malloc(10);
  if (n > 5) free(p);
  n = n - 1;
  if (n <= 5) free(p);
}

void other_sum(size_t len, size_t cap) {
  char *p = malloc(10);
  if (len + 1 > cap) free(p);
  if (len + 2 > cap) use(p);
  else free(p);
}

void sum_changed(size_t len, size_t cap) {
  char *p = malloc(10);
  if (len + 1 > cap) free(p);
  len++;
  if (len + 1 <= cap) free(p);
}

/* `len + 1` can be 0 if `len` is the largest number. */
void sum_too_large(size_t len, size_t cap) {
  char *p = malloc(10);
  if (len + 1 > cap) free(p);
  if (len < cap) free(p);
}

/* With a sign, `n > 0` does not say the same as `n != 0`. */
void with_sign(long n) {
  char *p = malloc(10);
  if (n > 0) free(p);
  if (n != 0) use(p);
  else free(p);
}

/* Here `limit` is converted to a large number if it is negative. */
void mixed_signs(unsigned n, int limit) {
  char *p = malloc(10);
  if (n > limit) free(p);
  if ((int) n <= limit) free(p);
}

int main(void) {
  same_flag(1); same_number(7); opposite(3); both(1, 3); loop_between(1, 3); switch_between(-1, 2);
  remembers(5); copy_of_flag(1); other_pointer("x"); flag_bits(4); large_number(9); large_opposite(1, 2);
  large_and_small(3, 2); large_equal(2, 2); below_zero(-1); more_than_none(3); large_zero(9); leaks_if_off(0);
  large_sum(1, 1); large_sum_kept(1, 1); large_opposite_sum(1, 2, 3);
  large_product(2, 3); large_bits(6); long_difference(1, 9); large_and_shifted(80, 1);
  return 0;
}
