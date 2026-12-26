// Functions that release a part of a list. After such a call, pointers to that part are dead,
// and nobody can see which ones these are. `parts.sig` says so: list_remove(prune list, untracked).

#include <stdlib.h>
#include <string.h>

struct item { int value; char *name; struct item *next; };
struct list { struct item *first; };

static int choice;

static struct list *list_new(void) {
  struct list *l = malloc(sizeof *l);
  if (!l) abort();
  l->first = NULL;
  return l;
}

static void item_free(struct item *n) { free(n->name); free(n); }

static struct item *item_new(int value) {
  struct item *n = malloc(sizeof *n);
  if (!n) abort();
  n->value = value;
  n->name = malloc(8);
  if (!n->name) abort();
  strcpy(n->name, "item");
  n->next = NULL;
  return n;
}

static void list_free(struct list *l) {
  struct item *n = l->first;
  while (n) { struct item *next = n->next; item_free(n); n = next; }
  free(l);
}

static struct item *list_find(struct list *l, int value) {
  struct item *n = l->first;
  while (n && n->value != value) n = n->next;
  if (!n) abort();
  return n;
}

static void list_add(struct list *l, struct item *n) { n->next = l->first; l->first = n; }

static struct item *list_detach(struct list *l, struct item *n) {
  struct item **p = &l->first;
  while (*p != n) p = &(*p)->next;
  *p = n->next;
  n->next = NULL;
  return n;
}

static void list_remove(struct list *l, int value) {
  item_free(list_detach(l, list_find(l, value)));
}

static void list_replace(struct list *l, int value, struct item *n) {
  list_remove(l, value);
  list_add(l, n);
}

static char *item_rename(struct item *n, const char *name) {
  char *s = malloc(strlen(name) + 1);
  if (!s) abort();
  strcpy(s, name);
  free(n->name);
  n->name = s;
  return s;
}

// A list with the items 1, 2 and 3.
static struct list *list_three(void) {
  struct list *l = list_new();
  list_add(l, item_new(3));
  list_add(l, item_new(2));
  list_add(l, item_new(1));
  return l;
}

// ---- Accepted ----

int ok_before(void) {
  struct list *l = list_three();
  struct item *n = list_find(l, 1);
  int v = n->value;
  list_remove(l, 1);
  list_free(l);
  return v - 1;
}

int ok_found_again(void) {
  struct list *l = list_three();
  struct item *n = list_find(l, 2);
  list_remove(l, 1);
  n = list_find(l, 2);
  n->value = 5;
  list_free(l);
  return 0;
}

int ok_twice(void) {
  struct list *l = list_three();
  list_remove(l, 1);
  list_remove(l, 2);
  list_free(l);
  return 0;
}

int ok_in_a_loop(void) {
  struct list *l = list_three();
  for (int i = 1; i <= 3; i++) {
    struct item *n = list_find(l, i);
    n->value += 0;
    list_remove(l, i);
  }
  list_free(l);
  return 0;
}

// The item is an argument of the same call, and then it belongs to the result.
int ok_detach(void) {
  struct list *l = list_three();
  struct item *n = list_detach(l, list_find(l, 2));
  n->value = 7;
  item_free(n);
  list_free(l);
  return 0;
}

int ok_replace(void) {
  struct list *l = list_three();
  struct item *n = item_new(4);
  list_replace(l, 2, n);
  n->value = 5;
  list_free(l);
  return 0;
}

// The result comes after the release. The item itself is an argument, so it stays.
int ok_rename(void) {
  struct list *l = list_three();
  struct item *n = list_find(l, 2);
  char *s = item_rename(n, "other");
  s[0] = 'O';
  n->value = 5;
  list_free(l);
  return 0;
}

// Another list has nothing to do with it.
int ok_other_list(void) {
  struct list *l = list_three(), *k = list_three();
  struct item *n = list_find(k, 2);
  list_remove(l, 2);
  n->value = 5;
  list_free(l);
  list_free(k);
  return 0;
}

static void helper(struct list *l) {
  list_remove(l, 1);
  list_find(l, 2)->value = 5;
}

int ok_in_a_function(void) {
  struct list *l = list_three();
  helper(l);
  list_find(l, 3)->value = 6;
  list_free(l);
  return 0;
}

static struct item *helper_result(struct list *l) {
  list_remove(l, 1);
  return list_find(l, 2);
}

int ok_result_of_a_function(void) {
  struct list *l = list_three();
  struct item *n = helper_result(l);
  n->value = 5;
  list_free(l);
  return 0;
}

int ok_sometimes(void) {
  struct list *l = list_three();
  struct item *n = list_find(l, 2);
  if (choice) list_remove(l, 1);
  else n->value = 5;
  list_free(l);
  return 0;
}

// ---- Wrong ----

int bad_after(void) {
  struct list *l = list_three();
  struct item *n = list_find(l, 1);
  list_remove(l, 1);
  n->value = 2;
  list_free(l);
  return 0;
}

int bad_part_of_it(void) {
  struct list *l = list_three();
  struct item *n = list_find(l, 1);
  char *s = n->name;
  list_remove(l, 1);
  s[0] = 'I';
  list_free(l);
  return 0;
}

int bad_old_name(void) {
  struct list *l = list_three();
  struct item *n = list_find(l, 1);
  char *s = n->name;
  item_rename(n, "other");
  s[0] = 'I';
  list_free(l);
  return 0;
}

int bad_added_before(void) {
  struct list *l = list_new();
  struct item *n = item_new(1);
  list_add(l, n);
  list_remove(l, 1);
  n->value = 2;
  list_free(l);
  return 0;
}

int bad_second_time(void) {
  struct list *l = list_three();
  struct item *n = list_find(l, 1);
  for (int i = 1; i <= 2; i++) {
    n->value = i;
    list_remove(l, i);
  }
  list_free(l);
  return 0;
}

int bad_after_a_function(void) {
  struct list *l = list_three();
  struct item *n = list_find(l, 1);
  helper(l);
  n->value = 2;
  list_free(l);
  return 0;
}

int bad_only_sometimes(void) {
  struct list *l = list_three();
  struct item *n = list_find(l, 2);
  if (choice) list_remove(l, 2);
  n->value = 5;
  list_free(l);
  return 0;
}

static int helper_two(struct list *l, struct item *n) {
  list_remove(l, 1);
  return n->value;
}

int bad_two_arguments(void) {
  struct list *l = list_three();
  int v = helper_two(l, list_find(l, 1));
  list_free(l);
  return v;
}

static int helper_inside(void) {
  struct list *l = list_three();
  struct item *n = list_find(l, 1);
  list_remove(l, 1);
  int v = n->value;
  list_free(l);
  return v;
}

int bad_in_a_function(void) { return helper_inside(); }

int bad_released(void) {
  struct list *l = list_three();
  list_free(l);
  list_remove(l, 1);
  return 0;
}

// ---- Right, but nobody can see that the item is not the one that was removed ----

int strict_other_item(void) {
  struct list *l = list_three();
  struct item *n = list_find(l, 2);
  list_remove(l, 1);
  n->value = 5;
  list_free(l);
  return 0;
}

int main(void) {
  return ok_before();
}
