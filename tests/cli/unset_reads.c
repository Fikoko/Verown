/* Reading variables that may never have been set. */

void *malloc(unsigned long);
void free(void *);

struct buffer {
  char *data;
  int size;
};

int ready(int);
void set_number(int *);

/* Right. */

int in_both(int n)
{
  int x;
  if (n > 3) x = 1; else x = 2;
  return x;
}

int same_condition(int n)
{
  char *p;
  if (n > 3) p = malloc(8);
  if (n > 3) {
    if (p) p[0] = 1;
    free(p);
  }
  return 0;
}

int only_if_set(int n)
{
  int x, found = 0;
  while (n > 0) {
    if (ready(n)) { x = n; found = 1; }
    n--;
  }
  if (found) return x;
  return 0;
}

int by_switch(int n)
{
  int x;
  switch (n) {
    case 0: x = 10; break;
    case 1: x = 20; break;
    default: return 0;
  }
  return x;
}

int by_address(void)
{
  int x;
  set_number(&x);
  return x;
}

int leaves_early(int n)
{
  char *p;
  if (n < 0) goto done;
  p = malloc(8);
  if (!p) goto done;
  p[0] = 0;
  free(p);
done:
  return n;
}

int in_first_round(int n)
{
  int i, last;
  for (i = 0; i == 0 || i < n; i++) last = i;
  return last;
}

int field_set(int n)
{
  struct buffer b;
  if (n > 0) b.data = malloc(8); else b.data = 0;
  if (b.data) b.data[0] = 1;
  free(b.data);
  return 0;
}

int only_copied(int n)
{
  int x, y;
  if (n) x = 1;
  y = x;
  if (n) return y;
  return 0;
}

/* Wrong. */

int never(void)
{
  int x;
  return x;
}

int one_way(int n)
{
  char *o;
  if (n > 3) o = 0;
  if (o) o[0] = 1;
  return 1;
}

int write_through(int n)
{
  char *p;
  p[n] = 0;
  return 1;
}

int as_argument(void)
{
  int n;
  return ready(n);
}

int counts(int n)
{
  int sum, i;
  for (i = 0; i < n; i++) sum += i;
  return i;
}

int no_default(int n)
{
  int x;
  switch (n) {
    case 0: x = 10; break;
    case 1: x = 20; break;
  }
  return x;
}

int empty_loop(int n)
{
  int i, last;
  for (i = 0; i < n; i++) last = i;
  return last;
}

int through_copy(int n)
{
  char *p, *q;
  if (n) p = malloc(8);
  q = p;
  if (q) return 1;
  return 0;
}

int field_never(int n)
{
  struct buffer b;
  b.size = n;
  if (b.data) return 1;
  return 0;
}

int stored(struct buffer *b)
{
  int n;
  b->size = n;
  return 1;
}

int chosen(int n)
{
  int x;
  switch (x) {
    case 0: return n;
    default: return 1;
  }
}

/* Wrong, but not found. */

int number_in_memory(int n)
{
  struct buffer b;
  b.data = 0;
  return b.size + n;
}

int main(void)
{
  return 0;
}
