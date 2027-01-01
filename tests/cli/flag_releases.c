/* Functions that release what a structure holds only if a number in it says that it is owned.
   No signature can say that. They have none, and are examined as a part of their callers. */

void *malloc(unsigned long);
void free(void *);

struct view { char *data; int owns; };

static void none(struct view *v) { v->data = 0; v->owns = 0; }
static void own(struct view *v) { v->data = malloc(4); v->owns = 1; }
static void borrow(struct view *v, char *p) { v->data = p; v->owns = 0; }
static void set(struct view *v, char *p, int owns) { v->data = p; v->owns = owns; }
static int is_owned(struct view *v) { return v->owns; }

static void drop(struct view *v) { if (v->owns) free(v->data); }
static void clear(struct view *v) { if (v->owns) free(v->data); v->data = 0; v->owns = 0; }
static void early(struct view *v) { if (!v->owns) return; free(v->data); v->data = 0; v->owns = 0; }
static void asks(struct view *v) { if (is_owned(v)) clear(v); }
static void replace(struct view *v, char *p) { clear(v); borrow(v, p); }

/* Mistakes. */
static void always(struct view *v) { free(v->data); }
static void keeps_flag(struct view *v) { if (v->owns) free(v->data); v->data = 0; }
static void wrong_way(struct view *v) { if (!v->owns) free(v->data); }

/* These two cannot be read as a part of their callers. */
static void calls_itself(struct view *v, int n) { if (n) calls_itself(v, n - 1); else if (v->owns) free(v->data); }
static void in_loop(struct view *v, int n) { while (n--) if (v->owns) { free(v->data); return; } }

void ok_own(void) { struct view v; own(&v); drop(&v); }
void ok_borrowed(void) { struct view v; char b[4]; borrow(&v, b); drop(&v); }
void ok_either(int n) { struct view v; char b[4]; if (n) own(&v); else borrow(&v, b); clear(&v); }
void ok_later(int n) { struct view v; none(&v); if (n > 2) { v.data = malloc(4); v.owns = 1; } early(&v); }
void ok_twice(int n) { struct view v; none(&v); if (n) own(&v); clear(&v); clear(&v); }
void ok_given(void) { struct view v; set(&v, malloc(4), 1); drop(&v); }
void ok_replaced(void) { struct view v; char b[4]; own(&v); replace(&v, b); drop(&v); }

void bad_twice(void) { struct view v; own(&v); drop(&v); drop(&v); }
void bad_flag(void) { struct view v; own(&v); drop(&v); if (v.owns) free(v.data); }
void bad_use(void) { struct view v; own(&v); drop(&v); *v.data = 1; }
void bad_always(void) { struct view v; own(&v); always(&v); clear(&v); }

/* These are right, but not accepted. */
void no_itself(int n) { struct view v; own(&v); calls_itself(&v, n); }
void no_loop(int n) { struct view v; own(&v); in_loop(&v, n > 0 ? n : 1); }

/* This is right, but reported: the number is tested in another variable. */
void no_leak(int n) { struct view v; none(&v); if (n) own(&v); asks(&v); }

void leaks_given(void) { struct view v; set(&v, malloc(4), 0); drop(&v); }
void leaks_wrong_way(void) { struct view v; own(&v); wrong_way(&v); }
void leaks_lost(int n) { struct view v; own(&v); if (n) none(&v); clear(&v); }
void leaks_kept(void) { struct view v; own(&v); own(&v); keeps_flag(&v); }

int main(void) { ok_own(); ok_borrowed(); ok_either(1); ok_later(3); ok_twice(1); no_leak(0); ok_given(); ok_replaced(); return 0; }
