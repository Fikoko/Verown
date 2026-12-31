/* Variables that were never set, given to functions that update or clear them. */

void *malloc(unsigned long);
void free(void *);

struct buffer { unsigned long size; char *data; };
struct person { char *name; char *email; int age; };

int text_make(char **s) { *s = malloc(8); return 1; }

int text_replace(char **s) { char *t = malloc(8); free(*s); *s = t; return 1; }

int text_replace_twice(char **s) { text_replace(s); return text_replace(s); }

void text_clear(char **s) { free(*s); *s = 0; }

int buffer_set(struct buffer *b, int n)
{
  char *t = malloc(n);
  if (!t) return 0;
  free(b->data);
  b->data = t;
  b->size = n;
  return 1;
}

int buffer_grow(struct buffer *b, int n)
{
  if (n > b->size) return buffer_set(b, n);
  return 1;
}

void buffer_clear(struct buffer *b) { free(b->data); b->data = 0; b->size = 0; }

/* It sets everything without reading what is there. */
int buffer_first(struct buffer *b) { b->data = 0; b->size = 0; return 1; }

void person_clear(struct person *p)
{
  free(p->name);
  p->name = 0;
  free(p->email);
  p->email = 0;
}

/* Right. */

int ok_null(void) { char *t = 0; text_replace(&t); free(t); return 0; }

int ok_ways(int n)
{
  char *t;
  if (n > 3) t = 0;
  else if (n > 1) t = malloc(8);
  else text_make(&t);
  text_replace(&t);
  text_clear(&t);
  return 0;
}

int ok_same_condition(int n)
{
  char *t;
  if (n > 3) text_make(&t);
  if (n > 3) text_clear(&t);
  return 0;
}

int ok_switch(int n)
{
  char *t;
  switch (n) {
  case 0: t = 0; break;
  case 1: text_make(&t); break;
  default: return 0;
  }
  text_clear(&t);
  return 0;
}

int ok_structure(void)
{
  struct buffer b;
  b.data = 0;
  buffer_set(&b, 8);
  buffer_clear(&b);
  return 0;
}

int ok_zero(void) { struct buffer b = { 0 }; buffer_grow(&b, 8); buffer_clear(&b); return 0; }

int ok_first(void) { struct buffer b; buffer_first(&b); buffer_set(&b, 8); buffer_clear(&b); return 0; }

int ok_person(void) { struct person p; p.name = malloc(8); p.email = 0; person_clear(&p); return 0; }

/* Wrong. */

int bad_replace(void) { char *t; text_replace(&t); free(t); return 0; }

int bad_through(void) { char *t; text_replace_twice(&t); free(t); return 0; }

int bad_clear(void) { char *t; text_clear(&t); return 0; }

int bad_one_way(int n) { char *t; if (n > 3) t = 0; text_clear(&t); return 0; }

int bad_loop(int n)
{
  char *t;
  int i;
  for (i = 0; i < n; i++) { t = 0; break; }
  text_clear(&t);
  return 0;
}

int bad_switch(int n)
{
  char *t;
  switch (n) {
  case 0: t = 0; break;
  case 1: text_make(&t); break;
  }
  text_clear(&t);
  return 0;
}

int bad_structure(void) { struct buffer b; buffer_set(&b, 8); buffer_clear(&b); return 0; }

int bad_size_only(void) { struct buffer b; b.size = 0; buffer_set(&b, 8); buffer_clear(&b); return 0; }

int bad_nothing_set(void) { struct buffer b; buffer_grow(&b, 8); buffer_clear(&b); return 0; }

int bad_person(void) { struct person p; p.name = 0; p.age = 40; person_clear(&p); return 0; }

/* Wrong, but not found: `buffer_grow` looks at the size first, and the tool does not know what it does then. */

int missed_size(void) { struct buffer b; b.size = 0; buffer_grow(&b, 8); buffer_clear(&b); return 0; }
