/* Functions that replace a pointer only in some rounds of a loop. So where the
   loop starts again, the variable or field has either the old pointer or a new
   one, and either way it must be released once. */

void *malloc(unsigned long);
void free(void *);

struct buffer {
  char *data;
  int size;
};

/* Right: with a variable. */

int variable(int n)
{
  char *d = malloc(4);
  while (n > 0) {
    char *t = malloc(8);
    if (t) {
      free(d);
      d = t;
    }
    n--;
  }
  free(d);
  return 1;
}

int variable_continue(int n)
{
  char *d = malloc(4);
  while (n > 0) {
    char *t = malloc(8);
    n--;
    if (!t) continue;
    free(d);
    d = t;
  }
  free(d);
  return 1;
}

int local_structure(int n)
{
  struct buffer b;
  b.data = malloc(4);
  while (n > 0) {
    char *old = b.data;
    char *t = malloc(8);
    if (t) {
      b.data = t;
      free(old);
    }
    n--;
  }
  free(b.data);
  return 1;
}

/* Right: with a structure of the caller. */

int if_there_is_memory(struct buffer *b, int n)
{
  while (n > 0) {
    char *old = b->data;
    char *t = malloc(8);
    if (t) {
      b->data = t;
      b->data[0] = 0;
      free(old);
    }
    n--;
  }
  return 1;
}

int put_back_and_continue(struct buffer *b, int n)
{
  while (n > 0) {
    char *old = b->data;
    n--;
    b->data = malloc(8);
    if (!b->data) {
      b->data = old;
      continue;
    }
    free(old);
  }
  return 1;
}

int new_memory_first(struct buffer *b, int n)
{
  while (n > 0) {
    char *old;
    char *t = malloc(8);
    n--;
    if (!t) continue;
    old = b->data;
    b->data = t;
    free(old);
  }
  return 1;
}

int one_round(struct buffer *b, int n)
{
  while (n > 0) {
    if (n == 3) {
      char *old = b->data;
      b->data = malloc(8);
      free(old);
    }
    n--;
  }
  return 1;
}

int stops_without_memory(struct buffer *b, int n)
{
  while (n > 0) {
    char *old = b->data;
    char *t;
    if (!old) return 0;
    t = malloc(8);
    if (t) {
      b->data = t;
      free(old);
    }
    n--;
  }
  return 1;
}

int inner_loop(struct buffer *b, int n)
{
  int i, j;
  for (i = 0; i < n; i++)
    for (j = 0; j < i; j++) {
      char *t = malloc(8);
      if (t) {
        char *old = b->data;
        b->data = t;
        free(old);
      }
    }
  return 1;
}

int twice(struct buffer *b)
{
  char *old = b->data;
  char *t = malloc(8);
  if (t) {
    b->data = t;
    free(old);
  }
  old = b->data;
  t = malloc(16);
  if (t) {
    b->data = t;
    free(old);
  }
  return 1;
}

/* Wrong. */

int variable_released_always(int n)
{
  char *d = malloc(4);
  while (n > 0) {
    char *t = malloc(8);
    free(d);
    if (t) d = t;
    n--;
  }
  free(d);
  return 1;
}

int variable_leaks(int n)
{
  char *d = malloc(4);
  while (n > 0) {
    char *t = malloc(8);
    if (t) d = t;
    n--;
  }
  free(d);
  return 1;
}

int released_always(struct buffer *b, int n)
{
  while (n > 0) {
    char *old = b->data;
    char *t = malloc(8);
    if (t) b->data = t;
    free(old);
    n--;
  }
  return 1;
}

int released_and_kept(struct buffer *b, int n)
{
  while (n > 0) {
    char *old = b->data;
    char *t = malloc(8);
    if (t) {
      free(old);
      if (n != 3) b->data = t;
    }
    n--;
  }
  return 1;
}

int read_before_the_loop(struct buffer *b, int n)
{
  char *old = b->data;
  while (n > 0) {
    char *t = malloc(8);
    if (t) {
      b->data = t;
      free(old);
    }
    n--;
  }
  return 1;
}

int new_memory_lost(struct buffer *b, int n)
{
  while (n > 0) {
    char *t = malloc(8);
    if (n == 3) {
      char *old = b->data;
      b->data = t;
      free(old);
    }
    n--;
  }
  return 1;
}

int copy_is_lost(struct buffer *b)
{
  char *t = malloc(8);
  char *old = b->data;
  char *copy;
  b->data = t;
  copy = b->data;
  b->data = malloc(8);
  copy = 0;
  free(old);
  return 1;
}
