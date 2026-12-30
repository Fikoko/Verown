/* Functions that fill a structure, and release what they stored if a later step fails. */

void *malloc(unsigned long);
void free(void *);

struct person { char *name; int age; char *mail; };
struct buf { char *data; int len; };
struct outer { int id; struct buf in; };

int one(struct buf *b, int n, int bad) {
  b->data = malloc(n);
  if (bad) { free(b->data); b->data = 0; return 0; }
  b->len = n;
  return 1;
}

int two(struct person *p, int n) {
  p->name = malloc(n);
  if (!p->name) { p->mail = 0; return 0; }
  p->mail = malloc(n);
  if (!p->mail) { free(p->name); p->name = 0; return 0; }
  return 1;
}

int two_goto(struct person *p, int n) {
  p->name = 0; p->mail = 0;
  p->name = malloc(n);
  if (!p->name) goto fail;
  p->mail = malloc(n);
  if (!p->mail) goto fail;
  return 1;
fail:
  free(p->name); free(p->mail);
  p->name = 0; p->mail = 0;
  return 0;
}

int by_temporary(struct person *p, int n) {
  char *t = malloc(n);
  if (!t) { p->name = 0; p->mail = 0; return 0; }
  p->name = t;
  p->mail = malloc(n);
  if (!p->mail) { free(p->name); p->name = 0; return 0; }
  return 1;
}

int nested(struct outer *o, int n, int bad) {
  o->in.data = malloc(n);
  if (bad) { free(o->in.data); o->in.data = 0; return 0; }
  return 1;
}

int again(struct buf *b, int n) {
  int i;
  b->data = 0;
  for (i = 0; i < n; i++) { free(b->data); b->data = malloc(i); }
  return 1;
}

/* Wrong: */

int not_set(struct buf *b, int n, int bad) {
  if (bad) { free(b->data); b->data = 0; return 0; }
  b->data = malloc(n);
  return 1;
}

int other_not_set(struct person *p, int n) {
  p->name = malloc(n);
  if (!p->name) { free(p->mail); p->mail = 0; return 0; }
  p->mail = malloc(n);
  return 1;
}

int set_sometimes(struct buf *b, int n, int bad) {
  if (bad) b->data = malloc(n);
  free(b->data);
  b->data = 0;
  return 1;
}

int still_there(struct buf *b, int n, int bad) {
  b->data = malloc(n);
  if (bad) { free(b->data); return 0; }
  return 1;
}

int twice(struct person *p, int n) {
  p->name = malloc(n);
  p->mail = malloc(n);
  if (!p->mail) { free(p->name); free(p->name); p->name = 0; return 0; }
  return 1;
}

int forgotten(struct person *p, int n) {
  p->name = malloc(n);
  p->mail = malloc(n);
  if (!p->mail) { p->name = 0; return 0; }
  return 1;
}

int from_caller(struct buf *b, char *s, int bad) {
  b->data = s;
  if (bad) { free(b->data); b->data = 0; return 0; }
  return 1;
}

int main(void) {
  struct buf b;
  struct outer o;
  if (one(&b, 8, 0)) free(b.data);
  again(&b, 3);
  free(b.data);
  if (nested(&o, 8, 1)) o.id = 1;
  free(o.in.data);
  return 0;
}
