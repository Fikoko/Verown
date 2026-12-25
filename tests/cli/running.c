/* Functions that are accepted because of what happens when they run: see tests/cli/README.md. */
#include <stdlib.h>
#include <string.h>

/* Keeps its first four elements in the structure itself. */
typedef struct { int len, cap; int *heap; int own[4]; } small;

static small small_new(void) { small s; s.len = 0; s.cap = 4; s.heap = NULL; return s; }
static int *small_data(small *s) { return s->heap ? s->heap : s->own; }

static void small_push(small *s, int x) {
  if (s->len == s->cap) {
    int *p = malloc(16 * sizeof(int));
    if (s->cap == 16 || p == NULL) abort();
    memcpy(p, s->own, 4 * sizeof(int));
    s->heap = p; s->cap = 16;
  }
  small_data(s)[s->len++] = x;
}

static int small_get(small *s, int i) { return small_data(s)[i]; }
static void small_free(small *s) { free(s->heap); s->heap = NULL; s->len = 0; s->cap = 4; }

static small filled(int n) {
  small s = small_new();
  for (int i = 0; i < n; i++) small_push(&s, i);
  return s;
}

int input;
int *shared;

/* A copy is independent of the original as long as the elements are in the structure. */
static void copied(void) { small v = filled(3), c = v; small_push(&c, 9); if (small_get(&v, 0) != 0) abort(); }
static void copied_twice(void) { small v = filled(2), c = v; small_push(&c, 9); small d = v; small_push(&d, 8); small_push(&v, small_get(&d, 2) + small_get(&c, 2)); }
static int returned(void) { small v = filled(3), c = v; small_push(&c, 9); return small_get(&v, 0) + small_get(&c, 3); }

/* This is right, but the elements of the copy move to the heap, so malloc is called. */
static void full(void) { small v = filled(4), c = v; small_push(&c, 9); small_free(&c); small_get(&v, 0); }

/* The elements are on the heap, and both have the same. */
static void on_heap(void) { small v = filled(5), c = v; small_push(&c, 9); small_free(&c); small_get(&v, 0); small_free(&v); }
static void freed_twice(void) { small v = filled(5), c = v; small_free(&c); small_free(&v); }
static void used_late(void) { int *p = malloc(4); if (p) { *p = 1; free(p); *p = 2; } }

/* How many there are is not known. */
static void not_known(void) { small v = filled(input), c = v; small_push(&c, 9); small_get(&v, 0); }
static void with_number(int n) { small v = filled(n), c = v; small_push(&c, 9); small_get(&v, 0); }
static void too_long(void) { small v = filled(3), c = v; small_push(&c, 9); for (int i = 0; i < 100000; i++) small_get(&v, 0); }

/* The run does not know what is in shared. Reading there is fine, as for the check without a run: a pointer to memory that is released cannot get there. */
static int only_reads(void) { return *shared; }
static void other_memory(void) { small v = filled(3), c = v; small_push(&c, 9); int x = *shared; small_get(&v, x); }
static void other_release(void) { small v = filled(3), c = v; small_push(&c, 9); free(shared); small_get(&v, 0); }

int ok_copied(void) { copied(); return 0; }
int ok_copied_twice(void) { copied_twice(); copied(); return 0; }
int ok_returned(void) { return returned(); }
int ok_with_own(void) { small s = filled(5); copied(); small_push(&s, 1); small_free(&s); return 0; }
int leak_with_own(void) { small s = filled(5); copied(); small_push(&s, 1); return 0; }
int wrong_full(void) { full(); return 0; }
int bad_on_heap(void) { on_heap(); return 0; }
int bad_freed_twice(void) { freed_twice(); return 0; }
int bad_used_late(void) { used_late(); return 0; }
int bad_not_known(void) { not_known(); return 0; }
int wrong_with_number(void) { with_number(3); return 0; }
int wrong_too_long(void) { too_long(); return 0; }
int ok_only_reads(void) { shared = &input; return only_reads(); }
int ok_other_memory(void) { shared = &input; other_memory(); return 0; }
int bad_other_memory(void) { int *p = malloc(4); if (p == NULL) return 1; *p = 0; shared = p; free(p); other_memory(); return 0; }
int bad_other_release(void) { other_release(); return 0; }
/* The caller is checked as before. */
int bad_caller(void) { int *p = malloc(4); copied(); if (p) { free(p); *p = 1; } return 0; }

int main(void) { return ok_copied() + ok_copied_twice() + ok_returned() + ok_with_own(); }
