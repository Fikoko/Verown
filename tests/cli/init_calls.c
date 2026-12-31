/* Functions that say in a field of a new structure that it owns nothing. */

void *malloc(unsigned long);
void free(void *);

struct view { char *data; int owns; };
struct outer { int size; struct view in; };

void none(struct view *h) { h->owns = 0; }
void some(struct view *h) { h->owns = 1; }
void set(struct view *h, int owns) { h->owns = owns; }
void careful(struct view *h) { if (!h) return; h->owns = 0; }
void through(struct view *h) { none(h); }
void inner(struct outer *o) { o->size = 0; none(&o->in); }
void one_of(struct view *h, int n) { if (n > 5) h->owns = 1; else h->owns = 0; }
void either(struct view *h, int n) { if (n) { h->owns = 0; return; } h->owns = 0; }
void maybe(struct view *h, int n) { if (n > 5) h->owns = 0; }
void later(struct view *h, int n) { h->owns = 0; while (n-- > 0) h->owns = n; }
void twice(struct view *h) { h->owns = 0; some(h); }
void copy(struct view *to, struct view *from) { to->owns = 0; from->owns = 1; }

/* Right. */

int ok_none(int n) {
  struct view h;
  none(&h);
  if (n > 2) { h.data = malloc(4); h.owns = 1; }
  if (h.owns) free(h.data);
  return 0;
}

int ok_pointer(int n) {
  struct view h;
  char *p;
  none(&h);
  if (n > 2) { p = malloc(4); h.owns = 1; }
  if (h.owns) free(p);
  return 0;
}

int ok_set(int n) {
  struct view h;
  set(&h, 0);
  if (n > 2) { h.data = malloc(4); h.owns = 1; }
  if (h.owns) free(h.data);
  return 0;
}

int ok_careful(int n) {
  struct view h;
  careful(&h);
  if (n > 2) { h.data = malloc(4); h.owns = 1; }
  if (h.owns) free(h.data);
  return 0;
}

int ok_through(int n) {
  struct view h;
  through(&h);
  if (n > 2) { h.data = malloc(4); h.owns = 1; }
  if (h.owns) free(h.data);
  return 0;
}

int ok_inner(int n) {
  struct outer o;
  inner(&o);
  if (n > 2) { o.in.data = malloc(4); o.in.owns = 1; }
  if (o.in.owns) free(o.in.data);
  return 0;
}

int ok_part(int n) {
  struct outer o;
  none(&o.in);
  if (n > 2) { o.in.data = malloc(4); o.in.owns = 1; }
  if (o.in.owns) free(o.in.data);
  return 0;
}

int ok_either(int n) {
  struct view h;
  either(&h, n);
  if (n > 2) { h.data = malloc(4); h.owns = 1; }
  if (h.owns) free(h.data);
  return 0;
}

/* Right, but there is a report: the search for leaks does not know what set(&h, 1) stores. */

int ok_raised(int n) {
  struct view h;
  set(&h, 0);
  if (n > 2) { h.data = malloc(4); set(&h, 1); }
  if (h.owns) free(h.data);
  return 0;
}

/* Wrong: the pointer may never have been set. */

int bad_some(int n) {
  struct view h;
  some(&h);
  if (n > 2) h.data = malloc(4);
  if (h.owns) free(h.data);
  return 0;
}

int bad_set(int n) {
  struct view h;
  set(&h, 1);
  if (n > 2) h.data = malloc(4);
  if (h.owns) free(h.data);
  return 0;
}

int bad_one_of(int n) {
  struct view h;
  one_of(&h, n);
  if (h.owns) free(h.data);
  return 0;
}

int bad_maybe(int n) {
  struct view h;
  h.owns = 1;
  maybe(&h, n);
  if (h.owns) free(h.data);
  return 0;
}

int bad_later(int n) {
  struct view h;
  later(&h, n);
  if (h.owns) free(h.data);
  return 0;
}

int bad_twice(int n) {
  struct view h;
  twice(&h);
  if (h.owns) free(h.data);
  return 0;
}

int bad_copy(int n) {
  struct view h;
  copy(&h, &h);
  if (h.owns) free(h.data);
  return 0;
}
