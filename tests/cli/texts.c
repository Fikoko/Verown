/* Functions that allocate memory, or do not, because of what is in a string literal. The tool must report the
   `leak_` ones, and not the `ok_` ones. The `wrong_` ones do not leak, but this is not found.
   texts.v is the output of: clightgen -fstruct-passing texts.c */

typedef unsigned long size_t;
void *malloc(size_t n);
void free(void *p);
int puts(const char *s);

#define NULL ((void *)0)

typedef struct { _Bool some; char *text; } option;

static size_t length(const char *s) { size_t n = 0; while (s[n] != '\0') n++; return n; }

/* The rest of a text from a position on, or nothing if there is none. */
option rest(const char *s, size_t start)
{
  option o; size_t i, n = length(s);
  o.some = 0; o.text = NULL;
  if (start >= n) return o;
  o.text = malloc(n - start + 1);
  if (!o.text) return o;
  for (i = start; i <= n; i++) o.text[i - start] = s[i];
  o.some = 1;
  return o;
}

/* All texts together, or nothing if one of them is null. */
option join(const char **parts, int count)
{
  option o; int i; size_t n = 1, at = 0, k;
  o.some = 0; o.text = NULL;
  for (i = 0; i < count; i++) {
    if (!parts[i]) return o;
    n += length(parts[i]);
  }
  o.text = malloc(n);
  if (!o.text) return o;
  for (i = 0; i < count; i++) for (k = 0; parts[i][k]; k++) o.text[at++] = parts[i][k];
  o.text[at] = '\0'; o.some = 1;
  return o;
}

/* A copy of a text that starts with a letter, and nothing otherwise. */
char *word(const char *s)
{
  char *p;
  if (s[0] < 'a' || s[0] > 'z') return NULL;
  p = malloc(2);
  if (p) { p[0] = s[0]; p[1] = '\0'; }
  return p;
}

static int calls;
static char changing[] = "9";
static const char constant[] = "9 lives";
static const char *volatile where = "9";

int ok_rest(void) { option o = rest("hello", 5); return o.some; }
int leak_rest(void) { option o = rest("hello", 4); return o.some; }
int ok_empty(void) { option o = rest("", 0); return o.some; }

/* The run stops at a function without a body, and it is not known that what comes then needs no memory. */
int wrong_puts(void) { puts("hello"); { option o = rest("hello", 9); return o.some; } }
int wrong_word(void) { char *p = word("hello"); free(p); p = word("9"); return p == NULL; }

/* Global variables may change. */
int ok_counted(void) { const char *parts[2]; option o; parts[0] = "a"; parts[1] = NULL; o = join(parts, 2); calls++; return o.some; }
int leak_counted(void) { calls = 1; if (calls == 1) { char *p = word("a"); return p == NULL; } return 0; }

/* From a pool of the program, or in the caller's variables. The signatures call this memory new. */
static char pool[8];
char *from_pool(const char *s) { return s[0] == 'a' ? &pool[0] : word("9"); }
option from_caller(char **places, const char *s) { option o; o.some = length(s) != 0; o.text = places[0]; return o; }
int leak_pool(void) { char *p = from_pool("a"); return p == NULL; }
int leak_caller(void) { char here[4]; char *places[1]; option o; places[0] = here; o = from_caller(places, "a"); return o.some; }

int ok_join(void) { const char *parts[2]; option o; parts[0] = "a"; parts[1] = NULL; o = join(parts, 2); return o.some; }
int leak_join(void) { const char *parts[2]; option o; parts[0] = "a"; parts[1] = "b"; o = join(parts, 2); return o.some; }

int ok_word(void) { char *p = word("9 lives"); return p == NULL; }
int leak_word(void) { char *p = word("lives"); return p == NULL; }
int ok_constant(void) { char *p = word(constant); return p == NULL; }

/* These texts can change. */
int leak_changing(void) { char *p = word(changing); return p == NULL; }
int leak_where(void) { char *p = word(where); return p == NULL; }

/* A copy of a literal in a variable, which the function then changes. */
int leak_copied(void) { char s[3]; s[0] = "9"[0]; s[1] = '\0'; s[0] = 'a'; { char *p = word(s); return p == NULL; } }
int ok_copied(void) { char s[3]; s[0] = "9"[0]; s[1] = '\0'; { char *p = word(s); return p == NULL; } }

/* Beyond the end of the text. */
int leak_beyond(void) { const char *s = "9"; char *p = word(s + 5); return p == NULL; }

int main(void)
{
  changing[0] = 'x';
  return ok_rest() + leak_rest() + ok_empty() + wrong_puts() + wrong_word() + ok_counted() + leak_counted() + leak_pool() + leak_caller() + ok_join() + leak_join() + ok_word() + leak_word()
    + ok_constant() + leak_changing() + leak_where() + leak_copied() + ok_copied() + leak_beyond();
}
