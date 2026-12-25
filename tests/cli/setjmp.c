/* Programs with setjmp and longjmp. Each function is an entry point: ok_* are accepted, bad_* are rejected or leak. */

#include <setjmp.h>
#include <stdlib.h>

static jmp_buf env;
static jmp_buf other;
static void (*handler)(void);

static void fail(void) { longjmp(env, 1); }
static void check(int ok) { if (!ok) handler(); }
static int parse(const char *s) { check(s[0] != 0); return s[0]; }

/* Good. */

/* As in tests that expect a failure. */
int ok_expects_failures(void) {
  int failed = 0;
  handler = fail;
  if (setjmp(env) == 0) { check(0); } else { failed = 1; }
  if (setjmp(env) == 0) { check(1); } else { failed = 1; }
  return failed;
}

/* The memory is allocated before, and released once, whether there was a jump or not. */
int ok_releases_after(void) {
  char *s = malloc(10);
  handler = fail;
  if (!s) return 1;
  s[0] = 'a';
  if (setjmp(env) == 0) parse(s);
  free(s);
  return 0;
}

/* The same variable is allocated anew for the second test. */
int ok_twice(void) {
  char *s = malloc(10);
  handler = fail;
  if (!s) return 1;
  s[0] = 'a';
  if (setjmp(env) == 0) parse(s);
  free(s);
  char *t = malloc(10);
  if (!t) return 1;
  t[0] = 'a';
  if (setjmp(env) == 0) parse(t);
  free(t);
  return 0;
}

/* In a branch and in a loop that runs once. */
int ok_in_branches(void) {
  char *s = malloc(10);
  if (!s) return 1;
  s[0] = 0;
  int argc = 2;
  if (s[1] != 1) {
    do { if (setjmp(env) == 0) { while (argc--) parse(s); } } while (0);
  }
  free(s);
  return 0;
}

/* A jump out of loops and a switch. */
int ok_from_loops(void) {
  char *s = malloc(10);
  if (!s) return 1;
  s[0] = 1;
  if (setjmp(env) == 0) {
    for (int i = 0; i < 10; i++)
      switch (s[0]) { case 1: while (parse(s)) s[0]++; break; default: check(i); }
  }
  free(s);
  return 0;
}

/* The buffer is a local variable, which others find through a pointer. */
static jmp_buf *current;
static void fail_current(void) { longjmp(*current, 2); }
int ok_local_buffer(void) {
  jmp_buf b;
  char *s = malloc(10);
  if (!s) return 1;
  s[0] = 1;
  current = &b;
  if (setjmp(b) != 0) { free(s); return 1; }
  if (parse(s) == 2) fail_current();
  free(s);
  return 0;
}

/* The jump goes through a function that has a setjmp of its own. */
static int inner(const char *s) {
  if (setjmp(other) == 0) { if (parse(s) == 7) longjmp(other, 1); return 0; }
  return 1;
}
int ok_nested(void) {
  char *s = malloc(10);
  if (!s) return 1;
  s[0] = 1;
  if (setjmp(env) == 0) inner(s);
  free(s);
  return 0;
}

/* The variable is volatile, so its value after the jump is the last one. */
int ok_volatile_variable(void) {
  volatile int n = 0;
  if (setjmp(env) == 0) { n = 1; check(0); }
  return n;
}

/* Bad. */

/* A jump leaves the function that would release the memory. */
static void allocates(const char *s) {
  char *t = malloc(10);
  if (!t) return;
  parse(s);
  free(t);
}
int bad_leaks(void) {
  if (setjmp(env) == 0) allocates("a");
  return 0;
}

/* The same in one function. */
int bad_leaks_here(void) {
  if (setjmp(env) == 0) {
    char *s = malloc(10);
    if (!s) return 1;
    s[0] = 1;
    parse(s);
    free(s);
  }
  return 0;
}

/* The jump goes back to code that releases it again. */
int bad_releases_twice(void) {
  char *s = malloc(10);
  if (!s) return 1;
  if (setjmp(env) == 0) { free(s); check(0); }
  free(s);
  return 0;
}

/* The jump comes long after the setjmp. */
int bad_much_later(void) {
  char *s = malloc(10);
  if (!s) return 1;
  int again = setjmp(env);
  free(s);
  if (!again) check(0);
  return 0;
}

/* C gives `s` no value after the jump, because it was set after setjmp and is not volatile. */
int bad_changed(void) {
  char *s = NULL;
  if (setjmp(env) == 0) {
    s = malloc(10);
    if (!s) return 1;
    s[0] = 1;
    parse(s);
  }
  free(s);
  return 0;
}

int main(void) { return ok_expects_failures(); }
