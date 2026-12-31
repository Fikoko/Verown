/* Numbers that are known to be in a field, or in a variable whose address is taken. */

void *malloc(unsigned long);
void free(void *);

struct option { int has; int value; };
struct holder { char *data; int owns; int extra; };
union both { int i; unsigned u; };
struct tagged { union both u; int value; };

struct option *kept;

void none(struct option *o) { o->has = 0; }
int is_some(struct option *o) { return o->has; }
void raise_flag(int *flag) { *flag = 1; }
void keep(struct option *o) { kept = o; }
void set_kept(void) { kept->has = 1; kept->value = 5; }

/* Right. */

int flag(int n)
{
  struct option o;
  int before = 0;
  o.has = 0;
  if (n > 1) { o.has = 1; o.value = n; }
  if (o.has) before = o.value;
  if (o.has == 1) return o.value;
  return before;
}

int not_there(int n)
{
  struct option o;
  o.has = 0;
  if (o.has > 1) return o.value;
  if (n < 0 || !o.has) return 0;
  return o.value;
}

int learns(int n)
{
  struct option o;
  int copy;
  o.has = n;
  if (o.has) copy = n;
  if (n > 5) n = 1;
  if (!o.has) return 0;
  return n;
}

int owner(int n)
{
  struct holder h;
  h.owns = 0;
  if (n > 2) { h.data = malloc(4); h.owns = 1; }
  if (h.owns) free(h.data);
  return 0;
}

int empty(int n)
{
  struct holder h;
  h.data = 0;
  if (h.data) return h.extra;
  return n;
}

int through_call(void)
{
  struct option o;
  int flag = 0;
  o.has = 0;
  raise_flag(&flag);
  if (flag) o.value = 1;
  if (!flag) return 0;
  return o.value;
}

int first_round(void)
{
  int i, last;
  for (i = 0; i < 3; i++) last = i;
  return last;
}

int elsewhere(void)
{
  struct option o;
  int x;
  keep(&o);
  o.has = 0;
  set_kept();
  if (o.has) x = 1; else x = 2;
  return x + o.value;
}

/* Wrong. */

int wrong_flag(int n)
{
  struct option o;
  o.has = 1;
  if (n > 1) { o.has = 0; o.value = n; }
  if (o.has) return o.value;
  return 0;
}

int wrong_way(int n)
{
  struct option o;
  o.has = 0;
  if (n > 1) { o.has = 1; o.value = n; }
  if (!o.has) return o.value;
  return 0;
}

int changed_by_call(void)
{
  struct option o;
  int flag = 0;
  raise_flag(&flag);
  if (flag) return o.value;
  return 0;
}

int overwritten(int n)
{
  struct option o;
  o.has = 0;
  o.has = n;
  if (o.has) return o.value;
  return 0;
}

int wrong_owner(int n)
{
  struct holder h;
  h.owns = 1;
  if (n > 2) { h.data = malloc(4); h.owns = 1; }
  if (h.owns) free(h.data);
  return 0;
}

int in_union(int n)
{
  struct tagged t;
  t.u.i = 0;
  t.u.u = 1;
  if (t.u.i) return t.value;
  return n;
}

int still_reads(void)
{
  struct option o;
  o.has = 0;
  if (!is_some(&o)) return o.value;
  return 0;
}

int main(void)
{
  int i;
  for (i = -1; i < 5; i++) {
    flag(i); not_there(i); learns(i); owner(i); empty(i);
    through_call(); first_round(); elsewhere();
  }
  return 0;
}
