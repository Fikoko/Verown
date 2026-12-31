/* Flags in bit-fields. */

void *malloc(unsigned long);
void free(void *);

struct flags { char *data; unsigned owns : 1; unsigned dirty : 1; unsigned kind : 3; int sign : 1; _Bool on : 1; };
struct outer { int size; struct flags in; };

/* No leak in these. */

int bit(int n) {
  struct flags h;
  h.owns = 0;
  if (n > 2) { h.data = malloc(4); h.owns = 1; }
  if (h.owns) free(h.data);
  return 0;
}

int neighbours(int n) {
  struct flags h;
  h.owns = 0;
  h.dirty = 0;
  h.kind = 5;
  if (n > 2) { h.data = malloc(4); h.owns = 1; h.dirty = 1; }
  h.dirty = n;
  h.kind = 2;
  if (h.owns) free(h.data);
  return 0;
}

int bit_kind(int n) {
  struct flags h;
  h.kind = 0;
  if (n > 2) { h.data = malloc(4); h.kind = 3; }
  h.dirty = 1;
  switch (h.kind) {
    case 0: break;
    case 3: free(h.data); break;
    default: break;
  }
  return 0;
}

/* 1 in a bit-field with a sign and one bit is -1. */

int bit_sign(int n) {
  struct flags h;
  h.sign = 0;
  if (n > 2) { h.data = malloc(4); h.sign = 1; }
  if (h.sign) free(h.data);
  return 0;
}

int bit_bool(int n) {
  struct flags h;
  h.on = 0;
  if (n > 2) { h.data = malloc(4); h.on = 1; }
  if (h.on) free(h.data);
  return 0;
}

int bit_inner(int n) {
  struct outer o;
  o.in.owns = 0;
  if (n > 2) { o.in.data = malloc(4); o.in.owns = 1; }
  o.size = n;
  o.in.dirty = 1;
  if (o.in.owns) free(o.in.data);
  return 0;
}

int bit_pointer(struct flags *s, int n) {
  char *p;
  s->owns = 0;
  if (n > 2) { p = malloc(4); s->owns = 1; }
  s->kind = 1;
  if (s->owns) free(p);
  return 0;
}

int bit_asked(struct flags *s) {
  char *p;
  if (s->owns) p = malloc(4);
  s->dirty = 1;
  if (s->owns) free(p);
  return 0;
}

/* These leak. */

int leak_bit(int n) {
  struct flags h;
  h.owns = 0;
  if (n > 2) { h.data = malloc(4); h.dirty = 1; }
  if (h.owns) free(h.data);
  return 0;
}

/* 2 does not fit into one bit: it is 0 there. */

int leak_cut(int n) {
  struct flags h;
  h.owns = 0;
  if (n > 2) { h.data = malloc(4); h.owns = 2; }
  if (h.owns) free(h.data);
  return 0;
}

int leak_sign(int n) {
  struct flags h;
  h.sign = 0;
  if (n > 2) { h.data = malloc(4); h.sign = 1; }
  if (h.sign == 1) free(h.data);
  return 0;
}

int leak_other(struct flags *s, struct flags *t) {
  char *p = 0;
  if (s->owns) p = malloc(4);
  t->owns = 0;
  if (s->owns) free(p);
  return 0;
}
