/* Functions with a parameter `char **`: they replace the pointer in their
   caller's variable, or set it for the first time. */

void *malloc(unsigned long);
void free(void *);
unsigned long strlen(const char *);
char *strcpy(char *, const char *);

struct node {
  struct node *next;
  int value;
};

/* Right. */

int store_first(char **s)
{
  char *old = *s;
  *s = malloc(8);
  free(old);
  return 1;
}

int put_back(char **s)
{
  char *old = *s;
  *s = malloc(8);
  if (!*s) { *s = old; return 0; }
  (*s)[0] = 0;
  free(old);
  return 1;
}

int copy_text(char **s, const char *from)
{
  char *t = malloc(strlen(from) + 1);
  if (!t) return 0;
  strcpy(t, from);
  free(*s);
  *s = t;
  return 1;
}

int replace_node(struct node **n, int value)
{
  struct node *old = *n;
  struct node *t = malloc(sizeof(struct node));
  if (!t) return 0;
  t->next = 0;
  t->value = value;
  *n = t;
  free(old);
  return 1;
}

int only_if_null(char **s)
{
  if (!*s) *s = malloc(8);
  return *s != 0;
}

int each_round(char **s, int n)
{
  while (n > 0) {
    char *old = *s;
    *s = malloc(8);
    if (!*s) { *s = old; return 0; }
    free(old);
    n--;
  }
  return 1;
}

int some_rounds(char **s, int n)
{
  while (n > 0) {
    char *old = *s;
    char *t = malloc(8);
    if (t) { *s = t; free(old); }
    n--;
  }
  return 1;
}

int make(char **s)
{
  *s = malloc(8);
  if (!*s) return 0;
  (*s)[0] = 0;
  return 1;
}

int make_text(char **s, const char *from)
{
  char *t = malloc(strlen(from) + 1);
  if (!t) { *s = 0; return 0; }
  strcpy(t, from);
  *s = t;
  return 1;
}

int make_or_not(char **s, int n)
{
  *s = malloc(8);
  if (n < 0) { free(*s); *s = 0; return 0; }
  return 1;
}

/* Wrong. */

int old_lost(char **s) { *s = malloc(8); return 1; }

int old_leaks(char **s, int n)
{
  char *old = *s;
  *s = malloc(8);
  if (n < 0) return 0;
  free(old);
  return 1;
}

int new_leaks(char **s, int n)
{
  char *old = *s;
  *s = malloc(8);
  if (n < 0) *s = malloc(9);
  free(old);
  return 1;
}

int used_after(char **s) { char *old = *s; *s = malloc(8); free(old); return old[0]; }

int put_back_late(char **s)
{
  char *old = *s;
  *s = malloc(8);
  free(old);
  if (!*s) *s = old;
  return 1;
}

int new_released(char **s, int n)
{
  char *old = *s;
  *s = malloc(8);
  free(old);
  if (n < 0) free(*s);
  return 1;
}

int round_leaks(char **s, int n)
{
  while (n > 0) {
    char *old = *s;
    *s = malloc(8);
    if (n != 3) free(old);
    n--;
  }
  return 1;
}

int text_stored(char **s) { free(*s); *s = "abc"; return 1; }

int never_set(char **s, int n) { if (n > 0) *s = malloc(8); return 1; }

int made_twice(char **s) { make(s); make(s); return 1; }

int made_and_released(char **s, int n) { *s = malloc(8); if (n < 0) free(*s); return 1; }
