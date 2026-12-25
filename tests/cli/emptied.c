/* Functions that release everything, or not, because of the numbers in them. The tool must report the `leak_` ones,
   and not the `ok_` ones. The `wrong_` ones do not leak, but this is not found.
   emptied.v is the output of: clightgen -fstruct-passing emptied.c */

typedef unsigned long size_t;
void *malloc(size_t n);
void *realloc(void *p, size_t n);
void free(void *p);
void *memcpy(void *to, const void *from, size_t n);
size_t strlen(const char *s);
int strcmp(const char *s, const char *t);
int puts(const char *s);
int rand(void);
void abort(void);

#define NULL ((void *)0)

typedef struct { int *data; size_t len, cap; } list;

list list_with(size_t n)
{
  list v;
  v.len = 0; v.cap = 0; v.data = malloc(n * sizeof(int));
  if (v.data) v.cap = n;
  return v;
}

_Bool list_push(list *v, int x)
{
  if (v->len == v->cap) {
    size_t cap = v->cap == 0 ? 2 : 2 * v->cap;
    int *data = realloc(v->data, cap * sizeof(int));
    if (!data) return 0;
    v->data = data; v->cap = cap;
  }
  v->data[v->len++] = x;
  return 1;
}

void list_clear(list *v) { v->len = 0; }

/* This releases the memory if the list is empty. */
_Bool list_fit(list *v)
{
  int *data;
  if (!v) return 1;
  if (v->len == v->cap) return 1;
  if (v->len == 0) { free(v->data); v->data = NULL; v->cap = 0; return 1; }
  data = realloc(v->data, v->len * sizeof(int));
  if (!data) return 0;
  v->data = data; v->cap = v->len;
  return 1;
}

int ok_emptied(void) { list v = list_with(8); list_push(&v, 1); list_fit(&v); list_clear(&v); return list_fit(&v); }
int leak_kept(void) { list v = list_with(8); list_push(&v, 1); return list_fit(&v); }
int ok_no_list(void) { list v = list_with(8); list_fit(&v); return list_fit(NULL); }
int leak_no_list(void) { list v = list_with(8); list_push(&v, 1); return list_fit(NULL); }
int ok_grown(void) { list v = list_with(1); int i; for (i = 0; i < 9; i++) list_push(&v, i); v.len = 0; return list_fit(&v); }
int leak_grown(void) { list v = list_with(1); int i; for (i = 0; i < 9; i++) list_push(&v, i); v.len -= 8; return list_fit(&v); }

/* If there is no memory for the list, it is empty, but the other one is not. */
int leak_if_none(void)
{
  list v = list_with(8), w = list_with(8);
  if (v.cap == 8) list_clear(&w); else list_push(&w, 1);
  list_fit(&v);
  return list_fit(&w);
}

/* A length that is not known, and one that is. */
int leak_unknown(void) { list v = list_with(8); if (strcmp("a", "b")) list_push(&v, 1); return list_fit(&v); }
int ok_known(void) { list v = list_with(8); v.len = strlen("four") - 4; return list_fit(&v); }
int leak_known(void) { list v = list_with(8); v.len = strlen("four") - 3; return list_fit(&v); }

/* The numbers were copied. */
int ok_copied(void) { list v = list_with(8); size_t n[2], len; n[0] = 0; n[1] = 3; memcpy(&len, &n[0], sizeof(size_t)); v.len = len; return list_fit(&v); }
int leak_copied(void) { list v = list_with(8); size_t n[2], len; n[0] = 0; n[1] = 3; memcpy(&len, &n[1], sizeof(size_t)); v.len = len; return list_fit(&v); }

/* The program ends, or goes on, if two places are not apart. Whether they are is not known here. */
static void on_failure(void) { puts("failed"); }
static void (*handler)(void) = on_failure;
static void fail(void) { handler(); abort(); }
static void complain(void) { puts("failed"); }

int ok_ends(void)
{
  list v = list_with(8); int x = 0;
  if (&x > v.data) { list_push(&v, 1); fail(); }
  return list_fit(&v);
}
int leak_goes_on(void)
{
  list v = list_with(8); int x = 0;
  if (&x > v.data) { list_push(&v, 1); complain(); }
  return list_fit(&v);
}

/* It is not known what this function does. */
int wrong_rand(void) { list v = list_with(8); rand(); return list_fit(&v); }

/* The memory is from a pool of the program, or from the variables of the function. The signature calls it new. */
static int pool[8];
list list_from_pool(size_t n) { list v; v.len = 0; v.cap = 0; v.data = &pool[0]; return v; }
list list_in(int **places, size_t n) { list v; v.len = 0; v.cap = 0; v.data = places[n]; return v; }
int leak_pool(void) { list v = list_with(8), w; list_fit(&v); w = list_from_pool(8); return list_fit(&w); }
int leak_place(void)
{
  list v = list_with(8), w; int here[2]; int *places[1];
  list_fit(&v); places[0] = here; w = list_in(places, 0); return list_fit(&w);
}

/* Text that is put at the end of a list of characters. How long it gets is not known. */
typedef __builtin_va_list va_list;
#define va_start(l, a) __builtin_va_start(l, a)
#define va_end(l) __builtin_va_end(l)
int vsnprintf(char *to, size_t n, const char *format, va_list args);

typedef struct { char *data; size_t len, cap; } text;

text text_new(void)
{
  text t;
  t.len = 0; t.cap = 0; t.data = malloc(8);
  if (t.data) { t.cap = 8; t.data[0] = 0; }
  return t;
}

void text_free(text *t) { free(t->data); t->data = NULL; t->len = 0; t->cap = 0; }

/* This keeps the text if there is no memory. */
_Bool text_print(text *t, const char *format, ...)
{
  va_list args; int n, m; char *old = NULL;
  va_start(args, format); n = vsnprintf(NULL, 0, format, args); va_end(args);
  if (n < 0) return 0;
  if (t->len + n + 1 > t->cap) {
    size_t cap = t->len + n + 1;
    char *data = malloc(cap);
    if (!data) return 0;
    if (t->len > 0) memcpy(data, t->data, t->len);
    old = t->data; t->data = data; t->cap = cap;
  }
  va_start(args, format); m = vsnprintf(t->data + t->len, t->cap - t->len, format, args); va_end(args);
  free(old);
  if (m != n) { t->data[t->len] = 0; return 0; }
  t->len += n;
  return 1;
}

/* This forgets to free the old memory. */
_Bool text_print_badly(text *t, const char *format, ...)
{
  va_list args; int n; char *data;
  va_start(args, format); n = vsnprintf(NULL, 0, format, args); va_end(args);
  if (n < 0) return 0;
  data = malloc(n + 1);
  if (!data) return 0;
  va_start(args, format); vsnprintf(data, n + 1, format, args); va_end(args);
  t->data = data; t->len = n; t->cap = n + 1;
  return 1;
}

/* This frees nothing if the text is empty. */
void text_drop(text *t) { if (t->len > 0) text_free(t); }

/* The length is only 0 if there was no memory. */
int ok_printed(void) 
{
  text t = text_new(); int n = 0;
  text_print(&t, "%d", 5); n = strcmp("a", "b"); text_free(&t);
  t = text_new();
  if (t.cap != 8) return n;
  text_print(&t, "%s", "x"); text_free(&t);
  return 0;
}
int leak_printed(void)
{
  text t = text_new();
  if (!text_print(&t, "%d", 5)) return 1;
  if (t.cap == 0) return 2;
  text_free(&t);
  return 0;
}
/* The length is not known, so it is not known if this frees anything. */
int leak_length(void) { text t = text_new(); if (t.cap == 0) return 1; text_print(&t, "%d", 5); text_drop(&t); return 0; }
int leak_other_text(void) { text t = text_new(), u = text_new(); if (t.cap == 0) { text_free(&u); return 1; } text_print(&u, "%d", 5); text_free(&t); if (u.cap == 0) text_free(&u); return 0; }
int leak_old(void) { text t = text_new(); if (t.cap == 0) return 1; text_print_badly(&t, "%d", 5); text_free(&t); return 0; }

/* Twice, so the text that is moved has an unknown length too. */
int ok_printed_twice(void) { text t = text_new(); text_print(&t, "%d", 5); text_print(&t, "%d", 6); text_free(&t); return 0; }

/* The run is cut after text_free if nothing is left to release. Here something is, or what was known before matters. */
int leak_at_cut(void) { text t = text_new(), u = text_new(); text_free(&t); return u.cap == 8; }
int leak_after_cut(void) { int n = 0; text t = text_new(); text_free(&t); { text u = text_new(); if (n) text_free(&u); } return 0; }
int ok_after_cut(void) { int n = 1; text t = text_new(); text_free(&t); { text u = text_new(); if (n) text_free(&u); } return 0; }
int leak_second(void) { text t = text_new(); text_print(&t, "%d", 5); text_free(&t); t = text_new(); text_print(&t, "%d", 6); return 0; }

int main(void)
{
  return ok_emptied() + ok_no_list() + leak_no_list() + leak_kept() + ok_grown() + leak_grown() + leak_if_none() + leak_unknown() + ok_known() + leak_known()
    + ok_copied() + leak_copied() + ok_ends() + leak_goes_on() + wrong_rand() + leak_pool() + leak_place()
    + ok_printed() + leak_printed() + leak_length() + leak_other_text() + leak_old()
    + ok_printed_twice() + leak_at_cut() + leak_after_cut() + ok_after_cut() + leak_second();
}
