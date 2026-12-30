/* A program that leaks if str_fill leaves new memory in `*s`. The tool does not find this, and says that it is not checked. */

extern void free(void *p);
extern void str_fill(char **s, int n);

void str_twice(char **s, int n) { str_fill(s, n); str_fill(s, n); }

int main(void) { char *t; str_twice(&t, 3); free(t); return 0; }
