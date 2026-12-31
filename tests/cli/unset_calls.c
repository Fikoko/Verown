/* What a called function sets in a structure, and what it leaves as it was. */

void *malloc(unsigned long);
void free(void *);

struct buffer { char *data; int size; int used; };
struct option { int has; int value; };
struct pair { struct option a, b; };

int ready(int);

/* Helpers. */

struct buffer *kept;

void set_size(struct buffer *b, int n) { b->size = n; }
void set_size_there(struct buffer *b, int n) { set_size(b, n); }
void set_all(struct buffer *b) { b->data = 0; b->size = 0; b->used = 0; }
int length(struct buffer *b) { return b->size; }
int room(struct buffer *b) { return b->size - b->used; }
int read_size(struct buffer *b, int n)
{
  if (n < 0) return 0;
  b->size = n;
  return 1;
}
void set_number(int *out, int n) { *out = n; }
void set_two(struct buffer *b, int n) { set_number(&b->size, n); set_number(&b->used, 0); }
void set_by_copy(struct buffer *b) { struct buffer *c = b; c->used = 0; }
struct buffer *same(struct buffer *b) { return b; }
void keep(struct buffer *b) { kept = b; }
void set_kept(void) { kept->used = 1; }

void none(struct option *o) { o->has = 0; }
void some(struct option *o, int n) { o->has = 1; o->value = n; }
int is_some(struct option *o) { return o->has; }
int value_or(struct option *o, int n) { if (o->has) return o->value; return n; }

/* Right. */

int sets_the_rest(int n)
{
  struct buffer b;
  set_size(&b, n);
  b.used = 0;
  return room(&b);
}

int may_set(int n)
{
  struct buffer b;
  if (!read_size(&b, n)) return 0;
  return b.size;
}

int through_two(int n)
{
  struct buffer b;
  set_two(&b, n);
  return b.size + b.used;
}

int through_copy(void)
{
  struct buffer b;
  set_by_copy(&b);
  return b.used;
}

int through_result(void)
{
  struct buffer b;
  struct buffer *c = same(&b);
  c->used = 2;
  return b.used;
}

int through_kept(void)
{
  struct buffer b;
  keep(&b);
  set_kept();
  return b.used;
}

int looks_first(int n)
{
  struct option o;
  none(&o);
  if (n > 1) some(&o, n);
  if (o.has) return o.value;
  return 0;
}

int asks_first(int n)
{
  struct option o;
  none(&o);
  if (n > 1) some(&o, n);
  if (is_some(&o)) return o.value;
  return value_or(&o, 2);
}

int looks_in_loop(int n)
{
  struct option o;
  int i;
  none(&o);
  for (i = 0; i < n; i++) if (i == 2) some(&o, i);
  if (!o.has) return 0;
  return o.value;
}

int flag_here(int n)
{
  struct option o;
  o.has = 0;
  if (n > 1) { o.has = 1; o.value = n; }
  if (o.has) return o.value;
  return 0;
}

int both_parts(int n)
{
  struct pair p;
  some(&p.a, n);
  none(&p.b);
  return p.a.value + value_or(&p.b, 1);
}

int owns(int n)
{
  struct buffer b;
  b.data = 0;
  set_size(&b, n);
  free(b.data);
  return b.size;
}

/* Wrong. */

int only_size(int n)
{
  struct buffer b;
  set_size(&b, n);
  return b.used;
}

int only_size_deeper(int n)
{
  struct buffer b;
  set_size_there(&b, n);
  return b.used;
}

int only_reads(int n)
{
  struct buffer b;
  b.size = n;
  if (length(&b) > 3) return b.used;
  return 0;
}

int asks_room(int n)
{
  struct buffer b;
  set_size(&b, n);
  return room(&b);
}

int one_number(int n)
{
  struct buffer b;
  set_number(&b.size, n);
  return b.used;
}

int never_some(void)
{
  struct option o;
  none(&o);
  return o.value;
}

int other_part(int n)
{
  struct pair p;
  some(&p.a, n);
  p.b.has = 1;
  return p.b.value;
}

int one_way(int n)
{
  struct buffer b;
  if (n > 3) set_all(&b); else set_size(&b, n);
  return b.used;
}

int releases(int n)
{
  struct buffer b;
  set_size(&b, n);
  free(b.data);
  return 0;
}

int main(void)
{
  int i;
  for (i = 0; i < 4; i++) {
    sets_the_rest(i); may_set(i); through_two(i); through_copy(); through_result(); through_kept();
    looks_first(i); asks_first(i); looks_in_loop(i); flag_here(i); both_parts(i); owns(i);
  }
  return 0;
}

/* Wrong, but not found: only some of the ways set `used`, and something else in `b` is looked at before. */

int looks_at_size(int n)
{
  struct buffer b;
  b.size = n;
  if (n > 3) b.used = 1;
  if (b.size > 5) return 1;
  return b.used;
}
