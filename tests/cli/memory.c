/* Functions that call malloc and free, and are accepted because of what happens in memory when they run: see tests/cli/README.md. */
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* Keeps its first two elements in the structure itself. */
typedef struct { int len, cap; int *heap; int own[2]; } small;

static small small_new(void) { small s; s.len = 0; s.cap = 2; s.heap = NULL; return s; }
static int *small_data(small *s) { return s->heap ? s->heap : s->own; }

static bool small_push(small *s, int x) {
  if (s->len == s->cap) {
    int *p = realloc(s->heap, 2 * s->cap * sizeof(int));
    if (p == NULL) return false;
    if (s->heap == NULL) memcpy(p, s->own, 2 * sizeof(int));
    s->heap = p; s->cap = 2 * s->cap;
  }
  small_data(s)[s->len++] = x;
  return true;
}

static int small_get(small *s, int i) { return small_data(s)[i]; }
static void small_free(small *s) { free(s->heap); s->heap = NULL; s->len = 0; s->cap = 2; }

static small filled(int n) {
  small s = small_new();
  for (int i = 0; i < n; i++) if (!small_push(&s, i)) abort();
  return s;
}

int input;
int *shared;

/* In all of these, v is copied while its elements are in the structure, and both are used. The check of signatures rejects that. */
static void moved(void) { small v = filled(2), c = v; small_push(&c, 9); small_free(&c); if (small_get(&v, 0) != 0) abort(); }
static void grown(void) { small v = filled(2), c = v; for (int i = 0; i < 20; i++) if (!small_push(&c, i)) break; small_free(&c); small_get(&v, 1); }
static void both_grown(void) { small v = filled(2), c = v; small_push(&c, 9); small_push(&v, 8); small_get(&c, 2); small_free(&v); small_get(&c, 0); small_free(&c); }
static void or_abort(void) { small v = filled(2), c = v; if (!small_push(&c, 9)) abort(); printf("%d\n", small_get(&c, 2)); small_free(&c); small_get(&v, 1); }
static int sum(void) { small v = filled(2), c = v; small_push(&c, 9); int s = small_get(&c, 0) + small_get(&v, 1); small_free(&c); return s; }
static void with_block(void) {
  small v = filled(1), c = v; small_push(&c, 9); int *p = malloc(sizeof(int));
  if (p == NULL) return;
  *p = small_get(&v, 0); input = *p; free(p);
}

/* This is right, but each of the 20 calls may fail, whatever the others do. The run would have to look at too many cases. */
static void tried_again(void) { small v = filled(2), c = v; for (int i = 0; i < 20; i++) small_push(&c, i); small_free(&c); small_get(&v, 1); }

/* The same as before, with a mistake. */
static void freed_twice(void) { small v = filled(2), c = v; small_push(&c, 9); small d = c; small_free(&c); small_free(&d); small_get(&v, 0); }
static void read_late(void) { small v = filled(2), c = v; small_push(&c, 9); small d = c; small_free(&c); small_get(&d, 0); small_get(&v, 0); }
static void written_late(void) { small v = filled(2), c = v; small_push(&c, 9); small d = c; small_free(&c); small_data(&d)[1] = 1; small_get(&v, 0); }
static void old_element(void) { small v = filled(2), c = v; small_push(&c, 9); int *q = small_data(&c); small_push(&c, 8); small_push(&c, 7); input = *q; small_free(&c); small_get(&v, 0); }
static void given_late(void) { small v = filled(2), c = v; small_push(&c, 9); int *q = small_data(&c); small_free(&c); printf("%p\n", (void *) q); small_get(&v, 0); }
static void compared_late(void) { small v = filled(2), c = v; small_push(&c, 9); int *q = small_data(&c); small_free(&c); memcmp(q, v.own, 4); }
static void lost(void) { small v = filled(2), c = v; small_push(&c, 9); small_get(&v, 0); }
static void lost_if_full(void) { small v = filled(2), c = v; small_push(&c, 9); small_push(&c, 8); if (!small_push(&c, 7)) return; small_free(&c); small_get(&v, 0); }
static void freed_inside(void) { small v = filled(2), c = v; small_push(&c, 9); int *q = small_data(&c); if (c.heap) free(q + 1); small_get(&v, 0); }
static void freed_own(void) { small v = filled(2), c = v; small_push(&v, 9); free(small_data(&c)); small_free(&v); }
static void freed_shared(void) { small v = filled(2), c = v; small_push(&c, 9); small_free(&c); free(shared); small_get(&v, 0); }
static void kept(void) { small v = filled(2), c = v; small_push(&c, 9); shared = small_data(&c); small_get(&v, 0); }

/* A pool of the program itself. What it gives is not memory from malloc, so the run does not show that it is used well. */
typedef struct { int used; int cell; } pool;
static int *pool_get(pool *p) { if (p->used) return NULL; p->used = 1; return &p->cell; }
static void pool_put(pool *p, int *c) { p->used = 0; }
static void from_pool(void) { small v = filled(2), c = v; pool p = { 0, 0 }; int *x = pool_get(&p); small_push(&c, 9); small_free(&c); small_get(&v, 0); pool_put(&p, x); pool_put(&p, x); }
static void only_pool(void) { pool p = { 0, 0 }; int *x = pool_get(&p); pool_put(&p, x); pool_put(&p, x); }
static int *cell;
static void given_back(void) { small v = filled(2), c = v; pool p = { 1, 0 }; c.own[0] = 7; pool_put(&p, cell); small_get(&v, 0); }

int ok_moved(void) { moved(); return 0; }
int ok_grown(void) { grown(); return 0; }
int ok_both_grown(void) { both_grown(); moved(); return 0; }
int wrong_tried_again(void) { tried_again(); return 0; }
int ok_or_abort(void) { or_abort(); return 0; }
int ok_sum(void) { return sum(); }
int ok_with_block(void) { with_block(); return 0; }
int ok_with_own(void) { small s = filled(5); moved(); small_push(&s, 1); small_free(&s); return 0; }
int leak_with_own(void) { small s = filled(5); moved(); small_push(&s, 1); return 0; }
int bad_freed_twice(void) { freed_twice(); return 0; }
int bad_read_late(void) { read_late(); return 0; }
int bad_written_late(void) { written_late(); return 0; }
int bad_old_element(void) { old_element(); return 0; }
int bad_given_late(void) { given_late(); return 0; }
int bad_compared_late(void) { compared_late(); return 0; }
int bad_lost(void) { lost(); return 0; }
int bad_lost_if_full(void) { lost_if_full(); return 0; }
int bad_freed_inside(void) { freed_inside(); return 0; }
int bad_freed_own(void) { freed_own(); return 0; }
int bad_freed_shared(void) { freed_shared(); return 0; }
int bad_kept(void) { kept(); return 0; }
int bad_from_pool(void) { from_pool(); return 0; }
int bad_only_pool(void) { only_pool(); return 0; }
int bad_given_back(void) { given_back(); return 0; }
/* The caller is checked as before. */
int bad_caller(void) { int *p = malloc(4); moved(); if (p) { free(p); *p = 1; } return 0; }

int main(void) { return ok_moved() + ok_grown() + ok_both_grown() + ok_or_abort() + ok_sum() + ok_with_block() + ok_with_own(); }
