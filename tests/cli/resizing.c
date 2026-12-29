/* Functions of the program that call `realloc` themselves. */

#include <stdlib.h>
#include <string.h>

void use(void *p);

/* The usual pattern. */
void keep_old(size_t n) {
  char *p = malloc(8);
  if (!p) return;
  char *t = realloc(p, n);
  if (!t) { free(p); return; }
  use(t);
  free(t);
}

/* The same with `NULL` and a variable that is used again. */
void put_back(size_t n) {
  char *p = malloc(8);
  if (p == NULL) return;
  char *t = realloc(p, n);
  if (t != NULL) p = t;
  use(p);
  free(p);
}

/* It starts without memory. */
void from_nothing(int n) {
  int *a = NULL;
  for (int i = 1; i <= n; i++) {
    int *t = realloc(a, i * sizeof(int));
    if (!t) break;
    a = t;
    a[i - 1] = i;
  }
  free(a);
}

/* A function that returns the new memory, or `NULL`. */
char *resize_or_free(char *p, size_t n) {
  char *t = realloc(p, n);
  if (!t) free(p);
  return t;
}

/* One that never returns `NULL`. */
char *must_resize(char *p, size_t n) {
  char *t = realloc(p, n);
  if (!t) abort();
  return t;
}

void with_helpers(size_t n) {
  char *p = malloc(4);
  if (!p) return;
  p = must_resize(p, n);
  p = resize_or_free(p, 2 * n);
  if (p) use(p);
  free(p);
}

/* Two in a row. */
int twice(size_t n) {
  char *p = malloc(8), *t;
  if (!p) return -1;
  t = realloc(p, n);
  if (!t) goto fail;
  p = t;
  t = realloc(p, 2 * n);
  if (!t) goto fail;
  p = t;
  use(p);
  free(p);
  return 0;
fail:
  free(p);
  return -1;
}

/* The assignment is in the condition. */
void in_condition(size_t n) {
  char *p = malloc(8), *t;
  if (!p) return;
  if ((t = realloc(p, n)) == NULL) { free(p); return; }
  p = t;
  use(p);
  free(p);
}

/* `malloc` is not checked: `realloc(NULL, n)` is `malloc(n)`. */
void in_both(size_t n) {
  char *p = malloc(8), *t = realloc(p, n);
  if (t) { use(t); free(t); } else free(p);
}

/* A buffer that grows. */
void collect(int n) {
  char *p = NULL;
  size_t cap = 0, len = 0;
  while (n-- > 0) {
    if (len + 1 > cap) {
      size_t more = cap * 2 + 1;
      char *t = realloc(p, more);
      if (t == NULL) goto out;
      p = t;
      cap = more;
    }
    p[len++] = 'a';
  }
  use(p);
out:
  free(p);
}

/* The new memory is returned. */
char *doubled(const char *s) {
  size_t n = strlen(s);
  char *p = malloc(n + 1);
  if (!p) return NULL;
  memcpy(p, s, n + 1);
  char *t = realloc(p, 2 * n + 1);
  if (!t) { free(p); return NULL; }
  memcpy(t + n, s, n + 1);
  return t;
}

/* A field of a variable. */
struct buffer { char *data; size_t len, cap; };
int in_field(void) {
  struct buffer b = { NULL, 0, 0 };
  char *t = realloc(b.data, 8);
  if (!t) { free(b.data); return -1; }
  b.data = t;
  b.cap = 8;
  b.data[0] = 'x';
  free(b.data);
  return 0;
}

/* A trusted function, which is checked in another way: resizing.sig. */
int grow(struct buffer *b, size_t n) {
  char *t = realloc(b->data, n);
  if (!t) return 0;
  b->data = t;
  b->cap = n;
  return 1;
}

/* Not supported: nothing keeps the result. */
void no_result(size_t n) {
  char *p = malloc(8);
  if (!p) return;
  realloc(p, n);
  free(p);
}

/* Wrong: if `realloc` fails, nothing points to the old memory any more. */
void bad_overwrite(size_t n) {
  char *p = malloc(8);
  if (!p) return;
  p = realloc(p, n);
  if (!p) return;
  use(p);
  free(p);
}

/* Wrong: the old memory is not released if `realloc` fails. */
void bad_forget(size_t n) {
  char *p = malloc(8);
  if (!p) return;
  char *t = realloc(p, n);
  if (!t) return;
  free(t);
}

/* Wrong: the old memory is gone. */
void bad_use_old(size_t n) {
  char *p = malloc(8);
  if (!p) return;
  char *t = realloc(p, n);
  if (!t) { free(p); return; }
  use(p);
  free(t);
}

/* Wrong: both are released, but only one is still there. */
void bad_free_both(size_t n) {
  char *p = malloc(8);
  if (!p) return;
  char *t = realloc(p, n);
  free(p);
  free(t);
}

/* Wrong: a pointer into the old memory. */
void bad_inside(size_t n) {
  char *p = malloc(8);
  if (!p) return;
  char *q = p + 1;
  char *t = realloc(p, n);
  if (!t) { free(p); return; }
  use(q);
  free(t);
}

/* Wrong: `realloc` of what has been released. */
void bad_after_free(size_t n) {
  char *p = malloc(8);
  if (!p) return;
  free(p);
  char *t = realloc(p, n);
  free(t);
}

/* Wrong: the new memory is lost. */
void bad_lose_new(size_t n) {
  char *p = malloc(8);
  if (!p) return;
  char *t = realloc(p, n);
  if (!t) free(p);
}

int main(void) {
  keep_old(16);
  put_back(16);
  from_nothing(5);
  with_helpers(8);
  in_condition(9);
  in_both(9);
  collect(20);
  free(doubled("ab"));
  in_field();
  return twice(12);
}
