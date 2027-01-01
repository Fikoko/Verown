/* Helpers that change a structure that owns memory. With `--guess`, their claims are only used if it is
   proved that they handle what the structure holds. Otherwise, they are read as a part of their callers. */
void *malloc(unsigned long);
void free(void *);

struct text { char *data; int len; };

static void make(struct text *t) { t->data = malloc(4); t->len = 0; }
static void clear(struct text *t) { free(t->data); t->data = 0; }
static void point_to(struct text *t, char *p) { t->data = p; }
static void pass_on(struct text *t, char *p) { point_to(t, p); }
static void set_len(struct text *t, int n) { t->len = n; }
static int get_len(struct text *t) { return t->len; }

void ok_len(void) { struct text t; make(&t); set_len(&t, 3); get_len(&t); clear(&t); }
void ok_cleared(void) { struct text t; char b[4]; make(&t); clear(&t); point_to(&t, b); }
void ok_borrowed(void) { struct text t; char b[4]; point_to(&t, b); set_len(&t, 4); }

/* What `make` allocated is lost. */
void leaks_replaced(void) { struct text t; char b[4]; make(&t); point_to(&t, b); }
void leaks_passed_on(void) { struct text t; char b[4]; make(&t); pass_on(&t, b); set_len(&t, 1); }
void leaks_null(void) { struct text t; make(&t); point_to(&t, 0); clear(&t); }

int main(void) {
  ok_len(); ok_cleared(); ok_borrowed();
  leaks_replaced(); leaks_passed_on(); leaks_null();
  return 0;
}
