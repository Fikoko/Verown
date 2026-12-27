/* Two `if`s that ask the same about an element of an array. */

#include <stddef.h>
#include <stdio.h>
#include <stdlib.h>

struct item { int ready; char *name; };
struct buffer { int used[8]; int n; struct item *items; int *flags; };

int marks[16];
char *names[16];

/* ---- These are right. ---- */

void same_element(int *a, int i) {
  char *p;
  if (a[i]) p = malloc(10);
  if (a[i]) free(p);
}

void size_index(int *a, size_t i) {
  char *p;
  if (a[i]) p = malloc(10);
  printf("%d\n", 1);
  if (a[i]) free(p);
}

void number_index(int *a) {
  char *p;
  if (a[3] == 2) p = malloc(10);
  if (a[3] == 2) free(p);
}

void next_element(int *a, int i) {
  char *p;
  if (a[i + 1] > 0) p = malloc(10);
  if (a[i + 1] > 0) free(p);
}

void array_field(struct buffer *b, int i) {
  char *p;
  if (b->used[i]) p = malloc(10);
  if (b->used[i]) free(p);
}

void last_element(struct buffer *b) {
  char *p;
  if (b->flags[b->n - 1]) p = malloc(10);
  if (b->flags[b->n - 1]) free(p);
}

void field_of_element(struct item *a, size_t i) {
  char *p;
  if (a[i].ready) p = malloc(10);
  a[i].name = NULL;
  if (a[i].ready) free(p);
}

void global_array(int i) {
  char *p;
  if (marks[i]) p = malloc(10);
  if (marks[i]) free(p);
}

void local_array(int i) {
  int a[4] = { 1, 0, 1, 0 };
  char *p;
  if (a[i]) p = malloc(10);
  if (a[i]) free(p);
}

void two_indexes(int (*a)[8], int i, int j) {
  char *p;
  if (a[i][j]) p = malloc(10);
  if (a[i][j]) free(p);
}

void pointer_element(int i) {
  char *p;
  if (names[i]) p = malloc(10);
  if (names[i] != NULL) free(p);
}

void each_element(int *a, int n) {
  char *p;
  for (int i = 0; i < n; i++) {
    if (a[i]) p = malloc(10);
    if (a[i]) free(p);
  }
}

void letter(const char *s, int i) {
  char *p;
  if (s[i] == 'a' || s[i] == 'b') p = malloc(10);
  if (s[i] == 'a' || s[i] == 'b') free(p);
}

void table(int *t, const unsigned char *s) {
  char *p;
  if (t[*s]) p = malloc(10);
  if (t[*s]) free(p);
}

/* This function owns the elements. */
void own_elements(void) {
  char **a = malloc(2 * sizeof(char *));
  if (!a) return;
  a[0] = malloc(10);
  a[1] = NULL;
  if (a[0]) a[0][0] = 0;
  if (a[0]) puts(a[0]);
  if (a[0]) free(a[0]);
  free(a);
}

/* ---- These are wrong. ---- */

void other_index(int *a, int i, int j) {
  char *p;
  if (a[i]) p = malloc(10);
  if (a[j]) free(p);
}

void index_changed(int *a, int i) {
  char *p;
  if (a[i]) p = malloc(10);
  i++;
  if (a[i]) free(p);
}

/* `j` can be `i`. */
void element_changed(int *a, int i, int j) {
  char *p;
  if (a[i]) p = malloc(10);
  a[j] = 0;
  if (a[i]) free(p);
}

void array_changed(int *a, int *b, int i) {
  char *p;
  if (a[i]) p = malloc(10);
  a = b;
  if (a[i]) free(p);
}

/* The index is in memory. */
void count_changed(struct buffer *b) {
  char *p;
  if (b->flags[b->n - 1]) p = malloc(10);
  b->n = b->n - 1;
  if (b->flags[b->n - 1]) free(p);
}

void opposite(int *a, int i) {
  char *p;
  if (a[i]) p = malloc(10);
  if (!a[i]) free(p);
}

int after_free(int i) {
  int *a = calloc(4, sizeof(int));
  int r = 0;
  if (!a) return 0;
  if (a[i]) r = 1;
  free(a);
  if (a[i]) r = 2;
  return r;
}

/* ---- This is right, but it is reported too: nothing says that `b->items` itself is not in the array. ---- */

void array_in_field(struct buffer *b, size_t i) {
  char *p;
  if (b->items[i].ready) p = malloc(10);
  b->items[i].name = NULL;
  if (b->items[i].ready) free(p);
}

int main(void) { return 0; }
