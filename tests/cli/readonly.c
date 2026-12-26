/* Functions without a body between two `if`s that read the same field. Their signatures say `readonly` if they change nothing. */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

char *strdup(const char *s);

struct item { int ready; char name[8]; struct item *next; };

int on;

/* These are in another file. The first one is `readonly`. */
int show(struct item *s);
int update(struct item *s);

/* ---- These are right. ---- */

void with_printf(struct item *s) {
  char *p;
  if (s->ready) p = malloc(10);
  printf("%s: 100%% %d\n", s->name, s->ready);
  if (s->ready) free(p);
}

void with_others(struct item *s) {
  char *p;
  if (s->ready) p = malloc(10);
  if (strlen(s->name) > 3 && strcmp(s->name, "none") != 0) puts(s->name);
  fprintf(stderr, "%s\n", strchr(s->name, 'a'));
  if (s->ready) free(p);
}

void with_global(void) {
  char *p;
  if (on) p = malloc(10);
  putchar('\n');
  if (on) free(p);
}

void in_other_file(struct item *s) {
  char *p;
  if (s->ready) p = malloc(10);
  show(s);
  if (s->ready) free(p);
}

/* This function only writes to its own memory, and so do those that it calls. */
char *copy(struct item *s) {
  char *q = strdup(s->name);
  if (!q) printf("no memory for %s\n", s->name);
  return q;
}

void with_copy(struct item *s) {
  char *p, *q;
  if (s->ready) p = malloc(10);
  q = copy(s);
  free(q);
  if (s->ready) free(p);
}

void in_loop(struct item *s, int n) {
  char *p;
  int i;
  if (s->ready) p = malloc(10);
  for (i = 0; i < n; i++) printf("%d\n", i);
  if (s->ready) free(p);
}

/* ---- These are reported. ---- */

void with_update(struct item *s) {
  char *p;
  if (s->ready) p = malloc(10);
  update(s);
  if (s->ready) free(p);
}

void set_and_print(struct item *s) {
  char *p;
  if (s->ready) p = malloc(10);
  s->ready = !s->ready;
  printf("%d\n", s->ready);
  if (s->ready) free(p);
}

/* This one is right, but `snprintf` writes something, and the tool does not know where. */
void writes_text(struct item *s, struct item *t) {
  char *p;
  if (s->ready) p = malloc(10);
  snprintf(t->name, 8, "%d", s->ready);
  if (s->ready) free(p);
}

int main(void) { return 0; }
