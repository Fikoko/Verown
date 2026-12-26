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

// The functions that call this one do not know that it never returns, but nothing is wrong here.
static void stop(char *p) { free(p); exit(1); }

int ok_in_function(void) {
  char *p = malloc(4);
  if (failed) { stop(p); return 1; }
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

// ---- Leaks ----

int leak_other_way(void) {
  char *p = malloc(4);
  if (failed) { free(p); exit(1); }
  return 0;
}

// ---- Correct, but rejected ----

int strict_in_function(void) {
  char *p = malloc(4);
  if (failed) stop(p);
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
    + strict_in_function() + strict_pointer();
}
