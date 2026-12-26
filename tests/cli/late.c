// Variables that are NULL at first, and get something in a loop.

#include <stdlib.h>
#include <string.h>

// ---- Accepted ----

int ok_replace(void) {
  char *buf = NULL;
  for (int i = 1; i < 4; i++) {
    free(buf);
    buf = malloc(i);
    if (buf) buf[0] = 'a';
  }
  free(buf);
  return 0;
}

int ok_last(void) {
  char *s = malloc(4), *last = NULL;
  if (!s) return 1;
  strcpy(s, "abc");
  for (char *p = s; *p; p++) last = p;
  if (last) *last = 'x';
  free(s);
  return 0;
}

int ok_two_at_once(void) {
  char *a = NULL, *b = NULL;
  for (int i = 1; i < 4; i++) {
    free(a);
    a = b;
    b = malloc(i);
  }
  free(a);
  free(b);
  return 0;
}

int ok_nested(void) {
  char *buf = NULL;
  for (int i = 1; i < 3; i++)
    for (int j = 1; j < 3; j++) {
      free(buf);
      buf = malloc(i + j);
    }
  free(buf);
  return 0;
}

// ---- Rejected ----

int bad_freed_in_loop(void) {
  char *buf = NULL;
  for (int i = 1; i < 4; i++) {
    if (buf) buf[0] = 'a';
    buf = malloc(i);
    free(buf);
  }
  return 0;
}

int bad_twice(void) {
  char *buf = NULL;
  for (int i = 1; i < 4; i++) {
    free(buf);
    buf = malloc(i);
  }
  free(buf);
  free(buf);
  return 0;
}

int bad_last(void) {
  char *last = NULL;
  for (int i = 1; i < 4; i++) {
    char *s = calloc(4, 1);
    last = s;
    free(s);
  }
  if (last) return last[0];
  return 0;
}

int bad_same(void) {
  char *a = NULL, *b = NULL;
  for (int i = 1; i < 4; i++) {
    free(a);
    a = malloc(i);
    b = a;
  }
  free(a);
  free(b);
  return 0;
}

// ---- Leaks ----

int leak_replace(void) {
  char *buf = NULL;
  for (int i = 1; i < 4; i++) buf = malloc(i);
  free(buf);
  return 0;
}

int leak_end(void) {
  char *buf = NULL;
  for (int i = 1; i < 4; i++) {
    free(buf);
    buf = malloc(i);
  }
  return 0;
}

int main(void) { return ok_replace() + ok_last() + ok_two_at_once() + ok_nested(); }
