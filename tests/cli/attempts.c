// Functions that take something only if they succeed. If not, it is still the caller's.
// `attempts.sig` says so: list_add(borrow l, into l if result).

#include <stdbool.h>
#include <stdlib.h>

struct item { int value; };
struct list { size_t len; struct item *items[4]; };

static int choice;

static struct list *list_new(void) {
  struct list *l = malloc(sizeof *l);
  if (!l) abort();
  l->len = 0;
  return l;
}

static struct item *item_new(int value) {
  struct item *n = malloc(sizeof *n);
  if (!n) abort();
  n->value = value;
  return n;
}

static void item_free(struct item *n) { free(n); }

static void list_free(struct list *l) {
  for (size_t i = 0; i < l->len; i++) free(l->items[i]);
  free(l);
}

// These fail if the list is full, or if `choice` is negative.
static bool list_add(struct list *l, struct item *n) {
  if (l->len == 4 || choice < 0) return false;
  l->items[l->len++] = n;
  return true;
}

// 0 is success here, as in many C libraries.
static int list_put(struct item *n, struct list *l) { return list_add(l, n) ? 0 : -1; }

static int list_add_two(struct list *l, struct item *a, struct item *b) {
  if (l->len > 2 || choice < 0) return 0;
  l->items[l->len++] = a;
  l->items[l->len++] = b;
  return 1;
}

// The same as list_add, but its address is taken.
static bool list_append(struct list *l, struct item *n) { return list_add(l, n); }

// ---- Accepted ----

int ok_free_if_not(void) {
  struct list *l = list_new();
  struct item *n = item_new(1);
  if (!list_add(l, n)) item_free(n);
  list_free(l);
  return 0;
}

int ok_use_after(void) {
  struct list *l = list_new();
  struct item *n = item_new(1);
  int v = 1;
  if (list_add(l, n)) { n->value = 2; v = n->value; } else { v = n->value; item_free(n); }
  list_free(l);
  return v;
}

int ok_zero(void) {
  struct list *l = list_new();
  struct item *n = item_new(1);
  if (list_put(n, l) != 0) { item_free(n); list_free(l); return 1; }
  n->value = 2;
  list_free(l);
  return 0;
}

// The result is tested later, and more than once.
int ok_later(void) {
  struct list *l = list_new();
  struct item *n = item_new(1);
  bool ok = list_add(l, n);
  choice++;
  if (!ok) choice--;
  if (ok == false) item_free(n);
  if (ok) n->value = 2;
  list_free(l);
  return ok;
}

// The result is computed in one branch and tested after it.
int ok_result(void) {
  struct list *l = list_new();
  struct item *n = item_new(1);
  int rc;
  if (choice > 5) rc = list_put(n, l);
  else { rc = list_add(l, n) ? 0 : 1; }
  if (rc) item_free(n);
  list_free(l);
  return rc;
}

int ok_loop(void) {
  struct list *l = list_new();
  for (int i = 0; i < 6; i++) {
    struct item *n = item_new(i);
    if (!list_add(l, n)) { item_free(n); break; }
    n->value++;
  }
  list_free(l);
  return 0;
}

// With a flag that is set before the call.
int ok_cleanup(void) {
  struct list *l = list_new();
  struct item *n = item_new(1);
  int rc = -1;
  if (list_put(n, l) != 0) goto fail;
  n = NULL;
  rc = 0;
fail:
  if (rc != 0) item_free(n);
  list_free(l);
  return rc;
}

int ok_two(void) {
  struct list *l = list_new();
  struct item *a = item_new(1), *b = item_new(2);
  if (!list_add_two(l, a, b)) { item_free(a); item_free(b); }
  else a->value = b->value;
  list_free(l);
  return 0;
}

int ok_try_again(void) {
  struct list *l = list_new(), *l2 = list_new();
  struct item *n = item_new(1);
  if (!list_add(l, n) && !list_add(l2, n)) item_free(n);
  list_free(l);
  list_free(l2);
  return 0;
}

static bool give(struct list *l, int value) {
  struct item *n = item_new(value);
  if (list_add(l, n)) return true;
  item_free(n);
  return false;
}

int ok_wrapper(void) {
  struct list *l = list_new();
  int k = give(l, 1) + give(l, 2);
  list_free(l);
  return k;
}

// If it is neither less nor greater than 0, it is 0.
int ok_sign(void) {
  struct list *l = list_new();
  struct item *n = item_new(1);
  int rc = list_put(n, l);
  if (rc < 0 || rc > 0) item_free(n);
  if (rc >= 0) choice += 0;
  list_free(l);
  return 0;
}

// ---- Wrong ----

int bad_free_always(void) {
  struct list *l = list_new();
  struct item *n = item_new(1);
  list_add(l, n);
  item_free(n);
  list_free(l);
  return 0;
}

int bad_free_if_taken(void) {
  struct list *l = list_new();
  struct item *n = item_new(1);
  if (list_add(l, n)) item_free(n);
  list_free(l);
  return 0;
}

// 0 means that it was taken.
int bad_zero(void) {
  struct list *l = list_new();
  struct item *n = item_new(1);
  if (!list_put(n, l)) item_free(n);
  list_free(l);
  return 0;
}

int bad_after_list(void) {
  struct list *l = list_new();
  struct item *n = item_new(1);
  if (!list_add(l, n)) { item_free(n); list_free(l); return 1; }
  list_free(l);
  return n->value;
}

int bad_use_after_free(void) {
  struct list *l = list_new();
  struct item *n = item_new(1);
  if (!list_add(l, n)) item_free(n);
  n->value = 2;
  list_free(l);
  return 0;
}

int bad_other_name(void) {
  struct list *l = list_new();
  struct item *n = item_new(1), *m = n;
  if (list_add(l, n)) item_free(m);
  else item_free(n);
  list_free(l);
  return 0;
}

int bad_changed(void) {
  struct list *l = list_new();
  struct item *n = item_new(1);
  bool ok = list_add(l, n);
  ok = !ok;
  if (!ok) item_free(n);
  list_free(l);
  return 0;
}

int bad_loop(void) {
  struct list *l = list_new();
  struct item *n = item_new(0);
  for (int i = 0; i < 3; i++)
    if (!list_add(l, n)) break;
  list_free(l);
  return 0;
}

// ---- Leaks ----

int leak_ignored(void) {
  struct list *l = list_new();
  struct item *n = item_new(1);
  list_add(l, n);
  list_free(l);
  return 0;
}

int leak_early(void) {
  struct list *l = list_new();
  struct item *n = item_new(1);
  if (list_put(n, l) != 0) { list_free(l); return 1; }
  list_free(l);
  return 0;
}

int leak_wrong_test(void) {
  struct list *l = list_new();
  struct item *n = item_new(1);
  if (list_put(n, l) > 0) item_free(n);
  list_free(l);
  return 0;
}

// ---- Correct, but rejected ----

// The signature does not say that the result is negative then, so 1 would be a leak.
int strict_compare(void) {
  struct list *l = list_new();
  struct item *n = item_new(1);
  if (list_put(n, l) < 0) item_free(n);
  list_free(l);
  return 0;
}

// The list has to be a variable: this one could be another after the call.
struct holder { struct list *l; };
int strict_field(void) {
  struct holder h = { list_new() };
  struct item *n = item_new(1);
  if (!list_add(h.l, n)) item_free(n);
  list_free(h.l);
  return 0;
}

static bool (*adder)(struct list *, struct item *);
int strict_pointer(void) {
  struct list *l = list_new();
  struct item *n = item_new(1);
  adder = list_append;
  if (!adder(l, n)) item_free(n);
  list_free(l);
  return 0;
}

int main(void) {
  int r = 0;
  for (choice = -9; choice < 9; choice += 8)
    r += ok_free_if_not() + ok_use_after() + ok_zero() + ok_later() + ok_result() + ok_loop() + ok_cleanup() + ok_two()
      + ok_try_again() + ok_sign() + ok_wrapper() + strict_compare() + strict_field() + strict_pointer();
  return r == 0;
}
