/* Functions that fill a variable of the caller with a new pointer, and
   replace it later: they read the old pointer, store another one, and
   release the old one. */

void *malloc(unsigned long);
void free(void *);
void *memcpy(void *, const void *, unsigned long);

struct buffer {
  int size;
  char *data;
};

struct pair {
  char *name;
  char *text;
};

char *kept;

/* Right. */

int from_null(char **s, int n)
{
  *s = 0;
  while (n > 0) {
    char *old = *s;
    *s = malloc(8);
    free(old);
    n--;
  }
  return 1;
}

int from_new(struct buffer *b, int n)
{
  int i;
  b->size = 8;
  b->data = malloc(8);
  for (i = 0; i < n; i++) {
    char *old = b->data;
    b->data = malloc(8);
    free(old);
  }
  return 1;
}

int only_twice(char **s)
{
  char *old;
  *s = malloc(8);
  old = *s;
  *s = malloc(16);
  free(old);
  return 1;
}

int grows(struct buffer *b, int n)
{
  b->size = 1;
  b->data = malloc(1);
  while (b->size < n) {
    char *old = b->data;
    b->data = malloc(2 * b->size);
    if (!b->data || !old) {
      free(old);
      return 1;
    }
    memcpy(b->data, old, b->size);
    free(old);
    b->size = 2 * b->size;
  }
  return 1;
}

int puts_back(char **s, int n)
{
  *s = malloc(8);
  while (n > 0) {
    char *old = *s;
    *s = malloc(8);
    if (!*s) {
      *s = old;
      return 1;
    }
    free(old);
    n--;
  }
  return 1;
}

int with_copy(struct buffer *b, int n)
{
  b->size = 0;
  b->data = 0;
  while (1) {
    char *old, *same;
    if (n-- <= 0) break;
    old = b->data;
    same = old;
    b->data = malloc(8);
    free(same);
  }
  return 1;
}

int only_name(struct pair *p, int n)
{
  p->name = malloc(8);
  if (n > 3) {
    char *old = p->name;
    p->name = malloc(16);
    free(old);
  }
  p->text = 0;
  return 1;
}

int gives_up(struct buffer *b, int n)
{
  char *t;
  b->size = 8;
  b->data = malloc(8);
  if (!b->data) return 0;
  t = b->data;
  if (n == 1) {
    free(t);
    b->data = 0;
    return 0;
  }
  t[0] = 0;
  return 1;
}

/* The pointer that is read first is not released. */

int looks_first(char **s, int n)
{
  char *old = *s;
  *s = malloc(8);
  if (old == *s) n = 0;
  while (n > 0) {
    old = *s;
    if (old) old[0] = 0;
    n--;
  }
  return 1;
}

int main(void)
{
  char *s;
  struct buffer b;
  from_null(&s, 3);
  free(s);
  from_new(&b, 3);
  free(b.data);
  puts_back(&s, 3);
  free(s);
  grows(&b, 100);
  free(b.data);
  return 0;
}

/* Wrong. */

/* In the first round, this releases whatever the caller had there. */
int never_filled(char **s, int n)
{
  while (n > 0) {
    char *old = *s;
    *s = malloc(8);
    free(old);
    n--;
  }
  return 1;
}

int filled_sometimes(struct buffer *b, int n)
{
  char *old;
  b->size = n;
  if (n > 3) b->data = 0;
  old = b->data;
  b->data = malloc(8);
  free(old);
  return 1;
}

int read_too_early(char **s)
{
  char *old = *s;
  *s = malloc(8);
  free(old);
  return 1;
}

int other_field(struct pair *p)
{
  char *old;
  p->name = malloc(8);
  old = p->text;
  p->text = malloc(8);
  free(old);
  return 1;
}

int twice_released(char **s, int n)
{
  *s = malloc(8);
  while (n > 0) {
    char *old = *s;
    *s = malloc(8);
    free(old);
    free(old);
    n--;
  }
  return 1;
}

int used_after(struct buffer *b, int n)
{
  b->size = 8;
  b->data = malloc(8);
  while (n > 0) {
    char *old = b->data;
    b->data = malloc(8);
    free(old);
    if (old) old[0] = 1;
    n--;
  }
  return 1;
}

int still_there(char **s, int n)
{
  *s = malloc(8);
  while (n > 0) {
    char *old = *s;
    free(old);
    n--;
  }
  return 1;
}

int put_back_late(char **s, int n)
{
  *s = malloc(8);
  if (n > 0) {
    char *old = *s;
    *s = malloc(8);
    free(old);
    if (!*s) *s = old;
  }
  return 1;
}

int not_released(struct buffer *b, int n)
{
  b->size = 8;
  b->data = malloc(8);
  while (n > 0) {
    char *old = b->data;
    b->data = malloc(8);
    if (n > 1) free(old);
    n--;
  }
  return 1;
}

int keeps_one(char **s)
{
  char *old;
  *s = malloc(8);
  old = *s;
  kept = old;
  *s = malloc(8);
  free(old);
  return 1;
}
