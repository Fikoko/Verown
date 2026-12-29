/* Buffers that are kept in a local structure, and grow. */

#include <stdlib.h>
#include <string.h>

struct buffer { char *data; size_t len, cap; };
struct small { char *data; int len, cap; };
struct two { char *data, *old; size_t len; };
struct inner { struct buffer b; int id; };
struct word { size_t bits; size_t len; };
union either { char *p; size_t n; };
struct mixed { union either u; size_t len; };

/* The buffer grows in the loop. */
int ok_grow(int n) {
  struct buffer b = { NULL, 0, 0 };
  for (int i = 0; i < n; i++) {
    if (b.len == b.cap) {
      size_t cap = b.cap ? 2 * b.cap : 8;
      char *t = realloc(b.data, cap);
      if (!t) { free(b.data); return 1; }
      b.data = t;
      b.cap = cap;
    }
    b.data[b.len] = 'x';
    b.len = b.len + 1;
  }
  free(b.data);
  return 0;
}

int ok_grow_increment(int n) {
  struct buffer b = { NULL, 0, 0 };
  for (int i = 0; i < n; i++) {
    if (b.len == b.cap) {
      char *t = realloc(b.data, 2 * b.cap + 1);
      if (!t) { free(b.data); return 1; }
      b.data = t;
      b.cap = 2 * b.cap + 1;
    }
    b.data[b.len++] = 'x';
  }
  free(b.data);
  return 0;
}

int ok_grow_int(int n) {
  struct small b = { NULL, 0, 0 };
  for (int i = 0; i < n; i++) {
    if (b.len == b.cap) {
      char *t = realloc(b.data, 2 * b.cap + 1);
      if (!t) { free(b.data); return 1; }
      b.data = t;
      b.cap = 2 * b.cap + 1;
    }
    b.data[b.len++] = 'x';
  }
  free(b.data);
  return 0;
}

/* The same with malloc, a copy and free. */
int ok_grow_by_hand(int n) {
  struct buffer b;
  b.data = malloc(8);
  if (!b.data) return 1;
  b.len = 0;
  b.cap = 8;
  for (int i = 0; i < n; i++) {
    if (b.len == b.cap) {
      char *t = malloc(2 * b.cap);
      if (!t) { free(b.data); return 1; }
      memcpy(t, b.data, b.len);
      free(b.data);
      b.data = t;
      b.cap *= 2;
    }
    b.data[b.len++] = 'x';
  }
  free(b.data);
  return 0;
}

/* A new buffer in each round. */
int ok_again(int n) {
  struct buffer b;
  b.len = 0;
  for (int i = 0; i < n; i++) {
    b.data = malloc(8);
    if (!b.data) return 1;
    b.data[0] = 0;
    b.len = b.len + 1;
    free(b.data);
  }
  return 0;
}

int ok_nested(int n) {
  struct inner s;
  s.id = 1;
  s.b.data = NULL;
  s.b.len = s.b.cap = 0;
  for (int i = 0; i < n; i++) {
    if (s.b.len == s.b.cap) {
      char *t = realloc(s.b.data, 2 * s.b.cap + 1);
      if (!t) { free(s.b.data); return 1; }
      s.b.data = t;
      s.b.cap = 2 * s.b.cap + 1;
    }
    s.b.data[s.b.len++] = 'x';
  }
  free(s.b.data);
  return 0;
}

/* The buffer is empty again. */
int ok_reset(void) {
  struct buffer b;
  b.data = malloc(8);
  b.len = 3;
  free(b.data);
  b.data = NULL;
  b.len = 0;
  free(b.data);
  return 0;
}

/* The length is still known after the buffer has gone. */
size_t ok_length_after(void) {
  struct buffer b;
  b.data = malloc(8);
  b.len = 3;
  size_t n = b.len;
  free(b.data);
  return n + b.len;
}

/* The buffer is lost if there is no memory for the larger one. */
int bad_lost(int n) {
  struct buffer b = { NULL, 0, 0 };
  for (int i = 0; i < n; i++) {
    b.data = realloc(b.data, b.len + 1);
    if (!b.data) return 1;
    b.data[b.len++] = 'x';
  }
  free(b.data);
  return 0;
}

/* Nothing releases the buffer that was there before. */
int bad_replaced(void) {
  struct buffer b;
  b.data = malloc(8);
  b.len = 0;
  b.data = malloc(16);
  free(b.data);
  return 0;
}

int bad_null(void) {
  struct buffer b;
  b.data = malloc(8);
  b.data = NULL;
  free(b.data);
  return 0;
}

/* One buffer in each round, but only the last one is released. */
int bad_again(int n) {
  struct buffer b = { NULL, 0, 0 };
  for (int i = 0; i < n; i++) b.data = malloc(8);
  free(b.data);
  return 0;
}

int bad_early_exit(int n) {
  struct buffer b = { NULL, 0, 0 };
  for (int i = 0; i < n; i++) {
    char *t = realloc(b.data, b.len + 1);
    if (!t) return 1;
    b.data = t;
    b.data[b.len++] = 'x';
  }
  free(b.data);
  return 0;
}

/* The pointer to the start of the old buffer. */
int bad_old_pointer(void) {
  struct buffer b;
  b.data = malloc(8);
  if (!b.data) return 1;
  char *first = b.data;
  char *t = realloc(b.data, 16);
  if (!t) { free(b.data); return 1; }
  b.data = t;
  *first = 'x';
  free(b.data);
  return 0;
}

int bad_twice(void) {
  struct buffer b;
  b.data = malloc(8);
  free(b.data);
  free(b.data);
  return 0;
}

int bad_use(void) {
  struct buffer b;
  b.data = malloc(8);
  if (!b.data) return 1;
  b.len = 1;
  free(b.data);
  b.data[b.len] = 0;
  return 0;
}

/* The other pointer of the structure still points to the old buffer. */
int bad_other(void) {
  struct two b;
  b.data = malloc(8);
  if (!b.data) return 1;
  b.old = b.data;
  char *t = malloc(16);
  if (!t) { free(b.data); return 1; }
  free(b.data);
  b.data = t;
  *b.old = 'x';
  free(b.data);
  return 0;
}

/* A pointer where a number should be. */
int bad_number(void) {
  struct word w;
  char *p = malloc(8);
  if (!p) return 1;
  w.bits = (size_t) p;
  free(p);
  *(char *) w.bits = 'x';
  return 0;
}

int bad_union(void) {
  struct mixed m;
  m.u.p = malloc(8);
  if (!m.u.p) return 1;
  size_t n = m.u.n;
  free(m.u.p);
  *(char *) n = 'x';
  return 0;
}
