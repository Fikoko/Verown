/* Functions that replace the pointer in a field in a loop: each round
   releases what the round before has stored. */

void *malloc(unsigned long);
void free(void *);

struct buffer {
  char *data;
  int size;
  int uses;
};

struct outer {
  int kind;
  struct buffer in;
};

/* Right. */

int each_round(struct buffer *b, int n)
{
  int i;
  for (i = 0; i < n; i++) {
    char *old = b->data;
    b->data = malloc(8);
    free(old);
  }
  return 1;
}

int with_test(struct buffer *b, int n)
{
  int i;
  for (i = 0; i < n; i++) {
    char *old = b->data;
    char *t = malloc(8);
    if (!t) return 0;
    t[0] = 0;
    b->data = t;
    b->size = 8;
    b->uses++;
    free(old);
  }
  return 1;
}

int put_back_in_loop(struct buffer *b, int n)
{
  while (n > 0) {
    char *old = b->data;
    b->data = malloc(8);
    if (!b->data) {
      b->data = old;
      return 0;
    }
    free(old);
    n--;
  }
  return 1;
}

int at_least_once(struct outer *b, int n)
{
  do {
    char *old = b->in.data;
    b->in.data = malloc(8);
    b->kind = n;
    free(old);
    n--;
  } while (n > 0);
  return 1;
}

int two_times(struct buffer *b)
{
  char *old = b->data;
  b->data = malloc(8);
  free(old);
  old = b->data;
  b->data = malloc(16);
  free(old);
  return 1;
}

/* Also right, but there is a report: the program may not reach the inner loop,
   so the field has the old pointer or a new one. */
int loop_in_loop(struct buffer *b, int n)
{
  int i, j;
  for (i = 0; i < n; i++)
    for (j = 0; j < i; j++) {
      char *old = b->data;
      b->data = malloc(8);
      free(old);
    }
  return 1;
}

int skips_some(struct buffer *b, int n)
{
  int i;
  for (i = 0; i < n; i++) {
    char *old = b->data;
    b->data = malloc(8);
    free(old);
    if (i == 3) continue;
    b->uses = i;
  }
  return 1;
}

/* Wrong. */

int never_released(struct buffer *b, int n)
{
  int i;
  for (i = 0; i < n; i++) {
    char *old = b->data;
    b->data = malloc(8);
    if (n > 5) free(old);
  }
  return 1;
}

int first_only(struct buffer *b, int n)
{
  int i;
  for (i = 0; i < n; i++) {
    char *old = b->data;
    b->data = malloc(8);
    if (i == 0) free(old);
  }
  return 1;
}

int skipped(struct buffer *b, int n)
{
  int i;
  for (i = 0; i < n; i++) {
    char *old = b->data;
    b->data = malloc(8);
    if (i == 3) continue;
    free(old);
  }
  return 1;
}

int leaves_early(struct buffer *b, int n)
{
  int i;
  for (i = 0; i < n; i++) {
    char *old = b->data;
    b->data = malloc(8);
    if (i == 3) break;
    free(old);
  }
  return 1;
}

int old_again(struct buffer *b, int n)
{
  int i;
  for (i = 0; i < n; i++) {
    char *old = b->data;
    b->data = malloc(8);
    free(old);
    if (i == 3) b->data = old;
  }
  return 1;
}

int read_once(struct buffer *b, int n)
{
  int i;
  char *old = b->data;
  for (i = 0; i < n; i++) {
    b->data = malloc(8);
    free(old);
  }
  return 1;
}

int stored_twice(struct buffer *b, int n)
{
  int i;
  for (i = 0; i < n; i++) {
    char *old = b->data;
    b->data = malloc(8);
    b->data = malloc(8);
    free(old);
  }
  return 1;
}

int second_is_lost(struct buffer *b)
{
  char *old = b->data;
  b->data = malloc(8);
  free(old);
  old = b->data;
  b->data = malloc(16);
  return 1;
}
