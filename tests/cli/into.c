// What is put into another object belongs to it from then on, but may still be used
// while that object is there. `into.sig` says so: list_add(borrow list, into list).

#include <stdlib.h>

struct item { int value; struct item *next; };
struct list { struct item *first; };

static int choice;

static struct list *list_new(void) {
  struct list *l = malloc(sizeof *l);
  if (!l) abort();
  l->first = NULL;
  return l;
}

static struct item *item_new(int value) {
  struct item *n = malloc(sizeof *n);
  if (!n) abort();
  n->value = value;
  n->next = NULL;
  return n;
}

static void item_free(struct item *n) { free(n); }

static void list_free(struct list *l) {
  struct item *n = l->first;
  while (n) { struct item *next = n->next; free(n); n = next; }
  free(l);
}

static void list_add(struct list *l, struct item *n) { n->next = l->first; l->first = n; }

static int list_add_two(struct list *l, struct item *a, struct item *b) {
  list_add(l, a);
  list_add(l, b);
  return 0;
}

// ---- Accepted ----

int ok_use_after(void) {
  struct list *l = list_new();
  struct item *n = item_new(1);
  list_add(l, n);
  n->value = 2;
  int v = n->value;
  list_free(l);
  return v;
}

// Every name of the item changes, not only the one in the call.
int ok_other_name(void) {
  struct list *l = list_new();
  struct item *n = item_new(1), *m = n;
  list_add(l, n);
  m->value = 2;
  n->value = m->value;
  list_free(l);
  return 0;
}

int ok_assigned_in_call(void) {
  struct list *l = list_new();
  struct item *n;
  list_add(l, n = item_new(1));
  n->value = 2;
  list_free(l);
  return 0;
}

int ok_two(void) {
  struct list *l = list_new();
  struct item *a = item_new(1), *b = item_new(2);
  int r = list_add_two(l, a, b);
  a->value = b->value;
  list_free(l);
  return r;
}

int ok_loop(void) {
  struct list *l = list_new();
  struct item *last = NULL;
  for (int i = 0; i < 3; i++) {
    struct item *n = item_new(i);
    list_add(l, n);
    n->value = i;
    last = n;
  }
  if (last) last->value = 7;
  list_free(l);
  return 0;
}

int ok_maybe(void) {
  struct list *l = list_new();
  struct item *n = item_new(1);
  if (choice) list_add(l, n); else item_free(n);
  list_free(l);
  return 0;
}

// The list is itself only borrowed here.
static void fill(struct list *l) {
  struct item *n = item_new(1);
  list_add(l, n);
  n->value = 3;
}

int ok_borrowed_list(void) {
  struct list *l = list_new();
  fill(l);
  list_free(l);
  return 0;
}

// ---- Rejected ----

int bad_after_list(void) {
  struct list *l = list_new();
  struct item *n = item_new(1);
  list_add(l, n);
  list_free(l);
  return n->value;
}

int bad_other_name(void) {
  struct list *l = list_new();
  struct item *n = item_new(1), *m = n;
  list_add(l, n);
  list_free(l);
  return m->value;
}

int bad_free_after(void) {
  struct list *l = list_new();
  struct item *n = item_new(1);
  list_add(l, n);
  item_free(n);
  list_free(l);
  return 0;
}

int bad_add_twice(void) {
  struct list *l = list_new();
  struct item *n = item_new(1);
  list_add(l, n);
  list_add(l, n);
  list_free(l);
  return 0;
}

int bad_other_list(void) {
  struct list *l = list_new(), *k = list_new();
  struct item *n = item_new(1);
  list_add(l, n);
  list_free(l);
  n->value = 2;
  list_free(k);
  return 0;
}

int bad_add_two_same(void) {
  struct list *l = list_new();
  struct item *n = item_new(1);
  int r = list_add_two(l, n, n);
  list_free(l);
  return r;
}

int bad_add_freed(void) {
  struct list *l = list_new();
  struct item *n = item_new(1);
  item_free(n);
  list_add(l, n);
  list_free(l);
  return 0;
}

int bad_to_freed_list(void) {
  struct list *l = list_new();
  struct item *n = item_new(1);
  list_free(l);
  list_add(l, n);
  return 0;
}

int bad_loop(void) {
  struct item *n = NULL;
  for (int i = 0; i < 3; i++) {
    struct list *l = list_new();
    if (n) n->value = i;
    n = item_new(i);
    list_add(l, n);
    list_free(l);
  }
  return 0;
}

// ---- Leaks ----

int leak_list(void) {
  struct list *l = list_new();
  struct item *n = item_new(1);
  list_add(l, n);
  n->value = 2;
  return 0;
}

int leak_item(void) {
  struct list *l = list_new();
  struct item *n = item_new(1);
  if (choice) list_add(l, n);
  list_free(l);
  return 0;
}

// ---- Correct, but rejected ----

// A pointer that was read from the item before is not one of its names.
int strict_inner(void) {
  struct list *l = list_new();
  struct item *n = item_new(1), *next = n->next;
  list_add(l, n);
  if (next) next->value = 2;
  list_free(l);
  return 0;
}

int main(void) {
  choice = 1;
  return ok_use_after() + ok_other_name() + ok_assigned_in_call() + ok_two() + ok_loop() + ok_maybe() + ok_borrowed_list()
    + strict_inner() == 2 ? 0 : 1;
}
