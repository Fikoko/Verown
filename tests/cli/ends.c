// Functions that do not return, such as `exit` and `abort`.

#include <assert.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static int failed;

// ---- Accepted ----

int ok_freed_before(void) {
  char *p = malloc(4);
  if (failed) { free(p); exit(EXIT_FAILURE); }
  free(p);
  return 0;
}

// Not freeing before the end of the program is no leak.
int ok_not_freed(void) {
  char *p = malloc(4);
  if (!p) abort();
  if (failed) { fprintf(stderr, "failed\n"); exit(1); }
  p[0] = 'a';
  free(p);
  return 0;
}

int ok_assert(void) {
  char *p = malloc(4);
  assert(p != NULL);
  strcpy(p, "abc");
  free(p);
  return 0;
}

int ok_switch(void) {
  char *p = malloc(4);
  switch (failed) {
    case 0: free(p); break;
    case 1: abort();
    default: free(p); exit(2);
  }
  return 0;
}

int ok_loop(void) {
  char *p = malloc(4);
  for (int i = 0; i < 3; i++)
    if (failed == i + 1) { free(p); exit(i); }
  free(p);
  return 0;
}

int ok_goto(void) {
  char *p = malloc(4), *q = malloc(4);
  if (!q) goto fail;
  free(q);
  free(p);
  return 0;
fail:
  free(p);
  exit(1);
}

// Functions of the program that never return, because each way through them ends in a call of `exit`.
static void stop(char *p) { free(p); exit(1); }

static void die(const char *message) { fprintf(stderr, "%s\n", message); exit(1); }

static void die_two_ways(int n) {
  if (n == 1) die("one");
  switch (n) {
    case 2: exit(2);
    case 3: fprintf(stderr, "three\n");
    default: abort();
  }
}

static void die_in_loop(void) {
  for (;;) if (failed) exit(1);
}

// These can return.
static void maybe(int n) { if (n) die("maybe"); }

static void leaves(int n) {
  for (;;) if (n) break;
}

int ok_in_function(void) {
  char *p = malloc(4);
  if (failed) { stop(p); return 1; }
  free(p);
  return 0;
}

int ok_no_return(void) {
  char *p = malloc(4);
  if (failed) stop(p);
  free(p);
  return 0;
}

int ok_die(void) {
  char *p = malloc(4);
  if (failed) { free(p); die("failed"); }
  free(p);
  return 0;
}

int ok_die_not_freed(void) {
  char *p = malloc(4);
  if (!p) die("no memory");
  p[0] = 'a';
  free(p);
  return 0;
}

int ok_die_two_ways(void) {
  char *p = malloc(4);
  if (failed) { free(p); die_two_ways(failed); }
  free(p);
  return 0;
}

int ok_die_in_loop(void) {
  char *p = malloc(4);
  while (failed) { free(p); die_in_loop(); }
  free(p);
  return 0;
}

// ---- Rejected ----

int bad_used_before(void) {
  char *p = calloc(4, 1);
  if (!p) return 1;
  if (!failed) { free(p); exit(p[0]); }
  free(p);
  return 0;
}

int bad_other_way(void) {
  char *p = malloc(4);
  if (!failed) free(p);
  else exit(1);
  free(p);
  return 0;
}

int bad_freed_twice(void) {
  char *p = malloc(4);
  if (!failed) { free(p); free(p); exit(1); }
  free(p);
  return 0;
}

int bad_maybe(void) {
  char *p = malloc(4);
  if (!failed) { free(p); maybe(failed); }
  free(p);
  return 0;
}

int bad_leaves(void) {
  char *p = malloc(4);
  if (!failed) { free(p); leaves(1); }
  free(p);
  return 0;
}

int bad_die_after(void) {
  char *p = malloc(4);
  free(p);
  if (!failed) { free(p); die("too late"); }
  return 0;
}

// ---- Leaks ----

int leak_other_way(void) {
  char *p = malloc(4);
  if (failed) { free(p); exit(1); }
  return 0;
}

// ---- Correct, but rejected ----

// It never returns, but only because of the value of a variable.
static void stop_by_value(void) { int going = 1; while (going) if (failed) exit(1); }

int strict_by_value(void) {
  char *p = malloc(4);
  if (failed) { free(p); stop_by_value(); }
  free(p);
  return 0;
}

int strict_pointer(void) {
  void (*end)(int) = exit;
  char *p = malloc(4);
  if (failed) { free(p); end(1); }
  free(p);
  return 0;
}

int main(void) {
  return ok_freed_before() + ok_not_freed() + ok_assert() + ok_switch() + ok_loop() + ok_goto() + ok_in_function()
    + ok_no_return() + ok_die() + ok_die_not_freed() + ok_die_two_ways() + ok_die_in_loop()
    + strict_by_value() + strict_pointer();
}
