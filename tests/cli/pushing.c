/* A container's own functions: they store new memory in it, and release the old. */

#include <stdlib.h>
#include <string.h>

struct buffer { char *data; size_t len, cap; };

/* ---- Right ---- */

void ok_init(struct buffer *b) { b->data = NULL; b->len = 0; b->cap = 0; }

int ok_init_with(struct buffer *b, size_t n) {
  b->data = malloc(n);
  if (!b->data) return 0;
  b->len = 0;
  b->cap = n;
  return 1;
}

void ok_free(struct buffer *b) { free(b->data); b->data = NULL; b->len = 0; b->cap = 0; }

int ok_push(struct buffer *b, char c) {
  if (b->len == b->cap) {
    size_t cap = b->cap ? 2 * b->cap : 8;
    char *t = realloc(b->data, cap);
    if (!t) return 0;
    b->data = t;
    b->cap = cap;
  }
  b->data[b->len++] = c;
  return 1;
}

/* The same without realloc. */
int ok_push_copy(struct buffer *b, char c) {
  if (b->len == b->cap) {
    size_t cap = b->cap ? 2 * b->cap : 8;
    char *t = malloc(cap);
    if (!t) return 0;
    if (b->len) memcpy(t, b->data, b->len);
    free(b->data);
    b->data = t;
    b->cap = cap;
  }
  b->data[b->len++] = c;
  return 1;
}

int ok_append(struct buffer *b, const char *s) { while (*s) if (!ok_push(b, *s++)) return 0; return 1; }

int ok_loop(struct buffer *b, int n) {
  while (n--) {
    char *t = realloc(b->data, 9);
    if (!t) return 0;
    b->data = t;
  }
  return 1;
}

int ok_goto(struct buffer *b) {
  char *t = malloc(8), *u = NULL;
  if (!t) goto fail;
  u = malloc(9);
  if (!u) goto fail;
  free(t);
  free(b->data);
  b->data = u;
  return 1;
fail:
  free(t);
  return 0;
}

int ok_through_new(struct buffer *b) {
  char *t = malloc(8);
  if (!t) return 0;
  free(b->data);
  b->data = t;
  t[0] = 1;                                   /* the same memory, and it is live */
  return 1;
}

/* Only if there is nothing yet. */
int ok_lazy(struct buffer *b) {
  if (!b->data) {
    b->data = malloc(8);
    if (!b->data) return 0;
  }
  return 1;
}

int ok_early(struct buffer *b, int n) {
  if (n > 3) return 0;
  if (b->data != NULL) return 1;
  b->data = malloc(8);
  return 1;
}

int ok_free_new(struct buffer *b) {
  char *t = malloc(8);
  if (!t) return 0;
  free(b->data);
  b->data = t;
  free(t);
  b->data = NULL;
  return 1;
}

int ok_use(int n) {
  struct buffer b;
  ok_init(&b);
  for (int i = 0; i < n; i++) if (!ok_push(&b, 'x')) { ok_free(&b); return 1; }
  if (!ok_append(&b, "abc") || !ok_push_copy(&b, 'y')) { ok_free(&b); return 1; }
  ok_free(&b);
  return 0;
}

/* ---- Wrong ---- */

int bad_use_new(struct buffer *b) {
  char *t = malloc(8);
  if (!t) return 0;
  free(b->data);
  b->data = t;
  free(b->data);
  t[0] = 1;
  b->data = NULL;
  return 1;
}

int bad_dangling(struct buffer *b) {
  char *t = malloc(8);
  if (!t) return 0;
  free(b->data);
  b->data = t;
  free(t);
  return 1;
}

int bad_not_set(struct buffer *b) {
  char *t = malloc(8);
  if (!t) return 0;
  free(b->data);
  if (b->len) { free(t); return 0; }          /* b->data has been released */
  b->data = t;
  return 1;
}

int bad_twice(struct buffer *b) {
  char *t = malloc(8);
  if (!t) return 0;
  free(b->data);
  b->data = t;
  free(t);
  free(b->data);
  b->data = NULL;
  return 1;
}

int bad_old_new(struct buffer *b) {
  char *t = malloc(8);
  if (!t) return 0;
  free(b->data);
  b->data = t;
  char *o = t;
  t = malloc(9);
  if (!t) return 0;
  free(b->data);
  b->data = t;
  o[0] = 1;
  return 1;
}

int bad_after_push(struct buffer *b) {
  char *t = malloc(8);
  if (!t) return 0;
  free(b->data);
  b->data = t;
  if (!ok_push(b, 'x')) return 0;
  t[0] = 1;                                   /* ok_push may have moved it */
  return 1;
}

int bad_same_again(struct buffer *b, int n) {
  char *t = malloc(8);
  if (!t) return 0;
  while (n--) { free(b->data); b->data = t; }
  return 1;
}

int bad_part(struct buffer *b) {
  char *t = malloc(8);
  if (!t) return 0;
  free(b->data);
  b->data = t + 1;
  return 1;
}

int bad_literal(struct buffer *b) { free(b->data); b->data = "abc"; return 1; }

int bad_realloc(struct buffer *b) { b->data = realloc(b->data, 100); return b->data != NULL; }

int leak_other(struct buffer *b) {
  char *t = malloc(8);
  if (!t) return 0;
  free(b->data);
  b->data = NULL;
  return 1;
}

int leak_early(struct buffer *b, int n) {
  char *t = malloc(8);
  if (!t) return 0;
  if (n) return 0;
  free(b->data);
  b->data = t;
  return 1;
}

int leak_replaced(struct buffer *b) {
  b->data = malloc(8);
  if (!b->data) return 0;
  b->data = malloc(9);
  return 1;
}

int leak_cleared(struct buffer *b) { free(b->data); b->data = malloc(8); return 0; }

/* Not only once. */
int leak_lazy(struct buffer *b) {
  if (!b->data) { b->data = malloc(8); b->data = malloc(9); }
  return 1;
}

/* ---- Right, but reported as a leak ----
   After the first assignment, the search does not know that b->data is null here. */

int ok_late(struct buffer *b) {
  b->len = 0;
  if (!b->data) b->data = malloc(8);
  return 1;
}
