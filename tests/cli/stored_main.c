/* A complete program with a function that writes to the memory that it has just stored. */

void *malloc(unsigned long);
void free(void *);

struct buf { char *data; int len; };
struct outer { int id; struct buf in; };

int empty(struct buf *b, int n) {
  b->data = malloc(n + 1);
  if (!b->data) return 0;
  b->data[0] = 0;
  b->len = 0;
  return 1;
}

int nested(struct outer *o, int n) {
  if (!empty(&o->in, n)) return 0;
  o->in.data[0] = 'x';
  return 1;
}

int main(void) {
  struct buf b;
  struct outer o;
  if (empty(&b, 8)) free(b.data);
  if (nested(&o, 8)) free(o.in.data);
  return 0;
}
