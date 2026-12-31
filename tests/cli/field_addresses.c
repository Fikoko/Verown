/* Calls that pass the address of a field, such as `&b->data`, to a function
   with a parameter `char **`. */

void *malloc(unsigned long);
void free(void *);

struct buffer {
  int uses;
  char *data;
  unsigned long size;
};

struct document {
  int kind;
  struct buffer body;
};

/* The functions that get the address. */

int text_make(char **s)
{
  *s = malloc(8);
  return *s != 0;
}

int text_replace(char **s)
{
  char *old = *s;
  *s = malloc(8);
  if (!*s) { *s = old; return 0; }
  free(old);
  return 1;
}

void text_clear(char **s)
{
  free(*s);
  *s = 0;
}

void text_put(char **s, char *t) { *s = t; }

/* Right. */

int make_field(struct buffer *b)
{
  b->uses = 0;
  b->size = 8;
  return text_make(&b->data);
}

int replace_field(struct buffer *b)
{
  b->uses++;
  return text_replace(&b->data);
}

int replace_rounds(struct buffer *b, int n)
{
  while (n > 0) { text_replace(&b->data); n--; }
  return 1;
}

int clear_then_make(struct buffer *b, int n)
{
  text_clear(&b->data);
  if (n > 0) text_make(&b->data);
  return 1;
}

int replace_inner(struct document *d) { return text_replace(&d->body.data); }

void clear_field(struct buffer *b) { text_clear(&b->data); b->size = 0; }

int local_field(int n)
{
  struct buffer b;
  text_make(&b.data);
  while (n > 0) { text_replace(&b.data); n--; }
  text_clear(&b.data);
  return 0;
}

int local_inner(void)
{
  struct document d;
  d.kind = 1;
  text_make(&d.body.data);
  free(d.body.data);
  return 0;
}

int local_put(void)
{
  struct buffer b;
  char *t = malloc(8);
  text_put(&b.data, t);
  free(b.data);
  return 0;
}

/* Wrong. */

int made_twice(struct buffer *b)
{
  text_make(&b->data);
  return text_make(&b->data);
}

int old_lost(struct buffer *b) { return text_make(&b->data); }

int copy_used(struct buffer *b)
{
  char *t = b->data;
  text_replace(&b->data);
  if (t) t[0] = 1;
  return 1;
}

int released_after(struct buffer *b) { text_replace(&b->data); free(b->data); return 1; }

int local_leaks(void) { struct buffer b; text_make(&b.data); return 0; }

int local_released_twice(void)
{
  struct buffer b;
  text_make(&b.data);
  text_clear(&b.data);
  text_make(&b.data);
  free(b.data);
  text_clear(&b.data);
  return 0;
}

/* These write to what comes after the pointer: with `&b.data`, that is `b.size`. */

void put_next(char **s, char *t) { *s = 0; s[1] = t; }

void put_bytes_after(char **s, char *t) { *s = 0; *(char **)((char *)s + 8) = t; }

void put_at(char **s, char *t, int i) { *s = 0; s[i] = t; }

/* Wrong, but not found: the field was never set, and `text_replace` releases it. */

int local_never_set(void)
{
  struct buffer b;
  b.uses = 1;
  text_replace(&b.data);
  free(b.data);
  return 0;
}
