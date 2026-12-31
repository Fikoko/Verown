/* A structure that says in one of its fields whether it owns its memory. */

void *malloc(unsigned long);
void free(void *);

enum kind { NUMBER, TEXT, LIST };

struct view { char *data; int owns; };
struct strict { char *data; _Bool owns; };
struct small { char *data; signed char state; };
struct value { enum kind kind; char *text; int number; };
struct outer { int size; struct view in; };
struct bits { char *data; unsigned owns : 1; };

/* No leak in these. */

int flag(int n) {
  struct view h;
  h.owns = 0;
  if (n > 2) { h.data = malloc(4); h.owns = 1; }
  if (h.owns) free(h.data);
  return 0;
}

int flag_first(int n) {
  struct view h;
  h.owns = 0;
  if (n > 2) { h.owns = 1; h.data = malloc(4); }
  if (!h.owns) return 1;
  free(h.data);
  return 0;
}

int flag_failed(int n) {
  struct view h = {0, 0};
  if (n > 2) {
    h.data = malloc(4);
    if (!h.data) return 1;
    h.owns = 1;
  }
  if (h.owns == 1) free(h.data);
  return 0;
}

int flag_bool(int n) {
  struct strict h;
  h.owns = 0;
  if (n > 2) { h.data = malloc(4); h.owns = 1; }
  if (h.owns) free(h.data);
  return 0;
}

int flag_states(int n) {
  struct small h;
  h.state = -1;
  if (n > 2) { h.data = malloc(4); h.state = 3; }
  if (h.state > 0) free(h.data);
  return 0;
}

int flag_kind(int n) {
  struct value v;
  v.kind = NUMBER;
  if (n > 2) { v.kind = TEXT; v.text = malloc(4); }
  if (v.kind == TEXT) free(v.text);
  return 0;
}

int flag_switch(int n) {
  struct value v;
  v.kind = NUMBER;
  if (n > 2) { v.kind = TEXT; v.text = malloc(4); }
  switch (v.kind) {
    case NUMBER: break;
    case TEXT: free(v.text); break;
    default: break;
  }
  return 0;
}

int flag_inner(int n) {
  struct outer o;
  o.in.owns = 0;
  if (n > 2) { o.in.data = malloc(4); o.in.owns = 1; }
  o.size = n;
  if (o.in.owns) free(o.in.data);
  return 0;
}

int flag_pointer(struct view *s, int n) {
  char *p;
  s->owns = 0;
  if (n > 2) { p = malloc(4); s->owns = 1; }
  if (s->owns) free(p);
  return 0;
}

int flag_cleared(int n) {
  struct view h;
  h.data = malloc(4);
  h.owns = 1;
  if (n > 2) { free(h.data); h.owns = 0; }
  if (h.owns) free(h.data);
  return 0;
}

int flag_loop(int n) {
  struct view h;
  int i;
  for (i = 0; i < n; i++) {
    h.owns = 0;
    if (i > 2) { h.data = malloc(4); h.owns = 1; }
    if (h.owns) free(h.data);
  }
  return 0;
}

int flag_label(int n) {
  struct view h;
  h.owns = 0;
  if (n < 0) goto end;
  h.data = malloc(4);
  h.owns = 1;
end:
  if (h.owns) free(h.data);
  return 0;
}

/* No leak, but there is a report: the flag is a bit-field, or the assignment to h.data[0] could change it, as far as Verown knows. */

int flag_bit(int n) {
  struct bits h;
  h.owns = 0;
  if (n > 2) { h.data = malloc(4); h.owns = 1; }
  if (h.owns) free(h.data);
  return 0;
}

int flag_written(int n) {
  struct view h;
  char b[8];
  h.data = b;
  h.owns = 0;
  if (n > 8) {
    h.data = malloc(n);
    if (!h.data) return 1;
    h.owns = 1;
  }
  h.data[0] = 1;
  if (h.owns) free(h.data);
  return 0;
}

/* These leak. */

int leak_not_set(int n) {
  struct view h;
  h.owns = 0;
  if (n > 2) h.data = malloc(4);
  if (h.owns) free(h.data);
  return 0;
}

int leak_turned(int n) {
  struct view h = {0, 0};
  if (n > 2) { h.data = malloc(4); h.owns = 1; }
  if (!h.owns) free(h.data);
  return 0;
}

int leak_cleared(int n) {
  struct view h;
  h.owns = 0;
  if (n > 2) { h.data = malloc(4); h.owns = 1; }
  h.owns = 0;
  if (h.owns) free(h.data);
  return 0;
}

int leak_too_large(int n) {
  struct small h;
  h.state = 0;
  if (n > 2) { h.data = malloc(4); h.state = 256; }
  if (h.state) free(h.data);
  return 0;
}

int leak_other_kind(int n) {
  struct value v;
  v.kind = NUMBER;
  if (n > 2) { v.kind = TEXT; v.text = malloc(4); }
  if (v.kind == LIST) free(v.text);
  return 0;
}

int leak_twice(struct view *s, struct view *t, int n) {
  char *p = 0;
  s->owns = 0;
  if (n > 2) { p = malloc(4); s->owns = 1; }
  t->owns = 0;
  if (s->owns) free(p);
  return 0;
}
