/* A text that grows, and may be asked to append a part of itself. So the helper that grows it does not free
   the old memory: it hands it out, and the caller frees it after the copy. The functions that start with bad_
   have one mistake each. */

#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct { char *data; unsigned long len, cap; } text;

static int grow(text *t, unsigned long cap, char **old)
{
  char *data;
  *old = NULL;
  if (cap <= t->cap) return 1;
  data = malloc(cap);
  if (!data) return 0;
  if (t->len) memcpy(data, t->data, t->len);
  *old = t->data;
  t->data = data;
  t->cap = cap;
  return 1;
}

int text_append(text *t, const char *s)
{
  unsigned long n = strlen(s);
  char *old = NULL;
  if (!grow(t, t->len + n + 1, &old)) return 0;
  memcpy(t->data + t->len, s, n);
  t->len += n;
  t->data[t->len] = 0;
  free(old);
  return 1;
}

/* Uses the new memory after the old one is freed, but not the format, which could be a part of the text. */
int text_append_format(text *t, const char *format, ...)
{
  va_list args;
  char *old = NULL;
  int n;
  va_start(args, format);
  n = vsnprintf(NULL, 0, format, args);
  va_end(args);
  if (n < 0 || !grow(t, t->len + (unsigned long) n + 1, &old)) return 0;
  va_start(args, format);
  vsnprintf(t->data + t->len, (unsigned long) n + 1, format, args);
  va_end(args);
  free(old);
  t->len += (unsigned long) n;
  t->data[t->len] = 0;
  return 1;
}

/* Clight keeps the result of && in a number. */
void text_free(text *t)
{
  if (t && t->data) { free(t->data); t->data = NULL; t->len = 0; t->cap = 0; }
}

char *text_copy(const text *t)
{
  char *s = malloc(t->len + 1);
  if (!s) return NULL;
  if (t->data) memcpy(s, t->data, t->len);
  s[t->len] = 0;
  return s;
}

/* Hands out the old memory, but leaves it in the text as well. */
static int bad_grow(text *t, char **old) { *old = t->data; return 1; }

int bad_append_shared(text *t)
{
  char *old = NULL;
  if (!bad_grow(t, &old)) return 0;
  free(old);
  t->data[0] = 0;
  return 1;
}

/* Leaves the freed memory in the text, but does not use it. */
int bad_append_dangling(text *t)
{
  char *old = NULL;
  if (!bad_grow(t, &old)) return 0;
  free(old);
  return 1;
}

/* Uses the old memory after it is freed. */
int bad_append_late(text *t, const char *s)
{
  unsigned long n = strlen(s);
  char *old = NULL;
  if (!grow(t, t->len + n + 1, &old)) return 0;
  free(old);
  if (old) t->data[0] = old[0];
  return 1;
}

/* Frees the old text first. This is right, since no accepted program appends a part of the text to itself. */
int text_append_early(text *t, const char *s)
{
  unsigned long n = strlen(s);
  char *old = NULL;
  if (!grow(t, t->len + n + 1, &old)) return 0;
  free(old);
  memcpy(t->data + t->len, s, n);
  t->len += n;
  t->data[t->len] = 0;
  return 1;
}

/* Frees the new memory. */
int bad_append_wrong(text *t, unsigned long n)
{
  char *old = NULL;
  if (!grow(t, n, &old)) return 0;
  free(t->data);
  return 1;
}

/* Frees only if the text is not empty. */
void bad_free(text *t)
{
  if (t && t->len) { free(t->data); t->data = NULL; t->len = 0; t->cap = 0; }
}

/* Returns the memory of the text, not a copy. */
char *bad_copy(const text *t)
{
  char *s = malloc(t->len + 1);
  return s ? s : t->data;
}

int text_init(text *t) { t->data = malloc(8); t->len = 0; t->cap = 8; return t->data != NULL; }

int ok_main(void)
{
  text t;
  char *s;
  text_init(&t);
  s = text_append(&t, "Hello, world") ? text_copy(&t) : NULL;
  text_free(&t);
  if (s) { s[0] = 'J'; free(s); }
  return 0;
}

/* The copy has to be freed as well, */
int bad_leak(void)
{
  text t;
  char *s;
  text_init(&t);
  s = text_copy(&t);
  text_free(&t);
  return s != NULL;
}

/* and the pointer into the text is not good any more after it grew. */
int bad_stale(void)
{
  text t;
  char *p;
  text_init(&t);
  p = t.data;
  text_append(&t, "Hello, world");
  p[0] = 'J';
  text_free(&t);
  return 0;
}

int main(void) { return ok_main(); }
