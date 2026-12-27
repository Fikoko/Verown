/* `if`s that compare the same number with different constants. */

#include <stdint.h>
#include <stdlib.h>

int use(char *p);

struct job { int state; char *name; };
enum mode { OFF, READ, WRITE };

/* ---- These are right. ---- */

void other_number(int n) {
  char *p = malloc(10);
  if (n == 0) free(p);
  if (n == 1) use("one");
  if (n != 0) free(p);
}

void states(int state) {
  char *p;
  if (state == 2) p = malloc(10);
  use("between");
  if (state == 1) use("one");
  if (state == 2) free(p);
}

/* Only 2 gets here with a pointer that has memory. */
void excluded(int n) {
  char *p = 0;
  if (n == 2) p = malloc(10);
  if (n == 3) return;
  if (n == 2) free(p);
}

void larger(int n) {
  char *p;
  if (n > 3) p = malloc(10);
  if (n > 5) use(p);
  if (n >= 4) free(p);
}

void from_range(int n) {
  char *p;
  if (n > 0) p = malloc(10);
  if (n == 7) use(p);
  if (n >= 1) free(p);
}

void chain(int n) {
  char *p = malloc(10);
  if (n == 0) free(p);
  else if (n == 1) { use(p); free(p); }
  else free(p);
}

/* Between 2 and 4, but not 2 and not 4. */
void squeezed(int n) {
  char *p = malloc(10);
  if (n < 2 || n > 4 || n == 2 || n == 4) { free(p); return; }
  if (n == 3) free(p);
}

void set_number(int c) {
  int n = 0;
  char *p;
  if (c) { p = malloc(10); n = 2; }
  if (n == 2) free(p);
}

void set_other(int c) {
  int n = 1;
  char *p = 0;
  if (c) { p = malloc(10); n = 2; }
  if (n == 1) return;
  free(p);
}

void modes(enum mode m) {
  char *p;
  if (m == WRITE) p = malloc(10);
  if (m == READ) use("read");
  if (m == WRITE) free(p);
}

void field(struct job *j) {
  char *p;
  if (j->state == 2) p = malloc(10);
  if (j->state == 2) free(p);
}

void two_values(struct job *j) {
  char *p = malloc(10);
  if (j->state == 1) free(p);
  if (j->state == 2) free(p);
  if (j->state != 1 && j->state != 2) free(p);
}

void lengths(size_t n) {
  char *p;
  if (n > 16) p = malloc(n);
  if (n > 100) use(p);
  if (n >= 17) free(p);
}

void with_unsigned(unsigned n) {
  char *p = malloc(10);
  if (n < 1) free(p);
  if (n != 0) free(p);
}

void small_type(unsigned char k) {
  char *p;
  if (k == 'a') p = malloc(10);
  if (k == 'b') use("b");
  if (k == 'a') free(p);
}

void negative(int n) {
  char *p;
  if (n == -1) p = malloc(10);
  if (n < 0) use("negative");
  if (n == -1) free(p);
}

void truth_too(int n) {
  char *p;
  if (n > 5) p = malloc(10);
  if (n) use("not 0");
  if (n > 5) free(p);
}

void truth_from(int n) {
  char *p;
  if (n == 5) p = malloc(10);
  if (!n) return;
  if (n == 5) free(p);
}

void copied_number(int n) {
  char *p;
  int m = n;
  if (n == 2) p = malloc(10);
  if (m == 3) return;
  if (m == 2) free(p);
}

/* 0x7f and 127 are the same number, and so are 'a' and 97. */
void written_differently(int n) {
  char *p;
  if (n == 0x7f) p = malloc(10);
  if (n == 100 + 27) free(p);
}

/* A constant on each way through a loop and an `if`. */
void result_code(int count) {
  int i, rc = -1;
  char *p = malloc(10);
  for (i = 0; i < count; i++) use(p);
  if (count > 3) { free(p); rc = 7; }
  if (rc == 7) return;
  if (rc < 0) free(p);
}

/* ---- These are wrong. ---- */

void bad_leaks(int n) {
  char *p;
  if (n > 3) p = malloc(10);
  if (n > 5) free(p);
}

void bad_unset(int n) {
  char *p;
  if (n > 5) p = malloc(10);
  if (n > 3) free(p);
}

void bad_twice(int n) {
  char *p = malloc(10);
  if (n == 2) free(p);
  if (n > 1) free(p);
}

void bad_changed(int n) {
  char *p = malloc(10);
  if (n == 0) free(p);
  n++;
  if (n == 1) free(p);
}

/* -1 is large without a sign. */
void bad_sign(int n) {
  char *p = malloc(10);
  if (n < 0) free(p);
  if ((unsigned) n > 5u) free(p);
}

/* 256 is 0 in one byte. */
void bad_cut(int n) {
  char *p = malloc(10);
  if (n == 256) free(p);
  if ((unsigned char) n == 0) free(p);
}

void bad_boundary(int n) {
  char *p = malloc(10);
  if (n >= 3) free(p);
  if (n <= 3) free(p);
}

void bad_forgotten(int state) {
  char *p = malloc(10);
  if (state == 0) free(p);
  if (state == 1) free(p);
}

/* No number is less than 3 and greater than 3, but 3 is neither. */
void bad_gap(int n) {
  char *p = malloc(10);
  if (n < 3) free(p);
  if (n > 3) free(p);
}

void bad_result_code(int count) {
  int rc = -1;
  char *p = malloc(10);
  if (count > 3) { free(p); rc = 7; }
  if (rc != 6) free(p);
}

int main(void) {
  struct job j = {2, 0};
  int n;
  for (n = -2; n < 9; n++) {
    other_number(n); states(n); excluded(n); larger(n); from_range(n); chain(n); squeezed(n); set_number(n); set_other(n);
    with_unsigned(n); negative(n); truth_too(n); truth_from(n); copied_number(n); result_code(n);
    j.state = n; field(&j); two_values(&j);
  }
  modes(OFF); modes(READ); modes(WRITE); lengths(16); lengths(17); lengths(200); small_type('a'); small_type('b'); written_differently(127);
  return 0;
}
