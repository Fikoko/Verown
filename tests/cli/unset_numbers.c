/* Numbers in structures that may never have been set. */

void *malloc(unsigned long);
void free(void *);
void *memset(void *, int, unsigned long);

struct buffer {
  char *data;
  int size;
  int used;
};

struct point { int x, y; };
struct shape { struct point at; int kind; };

int ready(int);
void look(const int *);

/* Helpers. */

int length(struct buffer *b) { return b->size; }
void start(struct buffer *b) { b->data = 0; b->size = 0; b->used = 0; }
void add(struct buffer *b, int n) { b->used += n; }
int sum(struct point *p) { return p->x + p->y; }
void put(int *out, int n) { *out = n; }
int through(struct buffer *b) { return length(b) + 1; }
int read_or_set(struct buffer *b, int n)
{
  b->size = n;
  return b->size;
}
void grow(struct buffer *b, int n)
{
  if (n > b->size) {
    free(b->data);
    b->data = malloc(n);
    b->size = n;
  }
}

/* Right. */

int all_set(int n)
{
  struct buffer b;
  b.size = n;
  b.used = 0;
  b.used += b.size;
  return b.used;
}

int by_function(void)
{
  struct buffer b;
  start(&b);
  add(&b, 2);
  return b.used + length(&b);
}

int only_one_field(int n)
{
  struct buffer b;
  b.size = n;
  return length(&b);
}

int by_memset(void)
{
  struct buffer b;
  memset(&b, 0, sizeof b);
  return b.size;
}

int set_at_once(void)
{
  struct shape s = {{1, 2}, 3};
  return sum(&s.at) + s.kind;
}

int in_two_steps(int n)
{
  struct point p;
  if (n) { p.x = 1; p.y = 2; } else { p.y = 3; p.x = 4; }
  return sum(&p);
}

int out_number(void)
{
  int n;
  put(&n, 3);
  return n;
}

int set_there(int n)
{
  struct buffer b;
  return read_or_set(&b, n);
}

int copied_whole(int n)
{
  struct point p, q;
  p.x = n;
  q = p;
  return p.x;
}

int grows_right(int n)
{
  struct buffer b;
  b.data = 0;
  b.size = 0;
  grow(&b, n);
  free(b.data);
  return 0;
}

struct port { char *volatile data; volatile int status; int uses; };

int volatile_parts(void)
{
  struct port p;
  char *volatile q;
  p.data = 0;
  p.status = 1;
  p.uses = 2;
  q = 0;
  if (p.data || q) return 0;
  return p.status + p.uses;
}

/* Wrong. */

int forgets_size(void)
{
  struct buffer b;
  b.data = 0;
  return b.size;
}

int forgets_used(int n)
{
  struct buffer b;
  b.size = n;
  b.used += n;
  return n;
}

int one_way(int n)
{
  struct buffer b;
  if (n > 3) b.size = n;
  if (b.size > 5) return 1;
  return 0;
}

int inner_field(int n)
{
  struct shape s;
  s.at.x = n;
  s.kind = 1;
  return s.at.y;
}

int asks_length(void)
{
  struct buffer b;
  b.data = 0;
  return length(&b);
}

int asks_deeper(void)
{
  struct buffer b;
  b.used = 1;
  return through(&b);
}

int adds_first(void)
{
  struct buffer b;
  b.data = 0;
  b.size = 0;
  add(&b, 1);
  return 0;
}

int half_a_point(void)
{
  struct point p;
  p.x = 1;
  return sum(&p);
}

int grows_wrong(int n)
{
  struct buffer b;
  b.data = 0;
  grow(&b, n);
  free(b.data);
  return 0;
}

int as_argument(void)
{
  struct point p;
  p.x = 1;
  return ready(p.y);
}

int through_variable(int n)
{
  struct buffer b;
  int k = b.size;
  if (k > n) return 1;
  return 0;
}

int main(void)
{
  int i;
  for (i = 0; i < 3; i++) {
    all_set(i); by_function(); only_one_field(i); by_memset(); set_at_once(); in_two_steps(i); set_there(i);
    out_number(); volatile_parts(); copied_whole(i); grows_right(i);
  }
  return 0;
}

/* Wrong, but not found: arrays are not followed, and neither is what a function without a body does. */

int in_array(int n)
{
  int a[3];
  a[0] = n;
  return a[1];
}

int only_looked_at(void)
{
  int n;
  look(&n);
  return 0;
}
