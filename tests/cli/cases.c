/* `switch`, and what a later `if` or `switch` learns from it. */

#include <stdint.h>
#include <stdlib.h>

int use(char *p);

struct job { int state; char *name; };
enum mode { OFF, READ, WRITE };

/* ---- These are right. ---- */

void then_if(int state) {
  char *p;
  switch (state) {
    case 1: use("one"); break;
    case 2: p = malloc(10); break;
    default: use("other");
  }
  if (state == 2) free(p);
}

void twice(int state) {
  char *p;
  switch (state) {
    case 1: p = malloc(10); break;
    case 2: p = malloc(20); break;
    default: return;
  }
  use("between");
  switch (state) {
    case 1: use("one"); free(p); break;
    case 2: free(p); break;
  }
}

/* Inside a case. */
void inside(int state) {
  char *p = malloc(10);
  switch (state) {
    case 1:
      use("one");
      if (state == 1) free(p);
      break;
    default:
      if (state != 1) free(p);
  }
}

/* A variable that each case sets. */
void remembered(int kind) {
  char *p = "none";
  int owned = 0;
  switch (kind) {
    case 0: break;
    case 1: p = malloc(10); owned = 1; break;
    case 2: p = "two"; break;
    default: p = malloc(20); owned = 1; break;
  }
  use(p);
  if (owned) free(p);
}

/* 1 goes on with the code of 2. */
void goes_on(int n) {
  char *p = 0, *q = 0;
  switch (n) {
    case 1: p = malloc(10);
    case 2: q = malloc(10); break;
    default: break;
  }
  if (n == 1) free(p);
  if (n == 1 || n == 2) free(q);
}

/* A `break` in an `if`. */
void early(int n, int m) {
  char *p;
  switch (n) {
    case 5:
      if (m == 0) break;
      p = malloc(10);
      use("five");
      break;
    case 6: use("six");
  }
  if (n == 5 && m != 0) free(p);
}

void mode(enum mode m) {
  char *p;
  switch (m) {
    case OFF: return;
    case READ: use("read"); break;
    case WRITE: p = malloc(10); break;
  }
  if (m == WRITE) free(p);
}

void field(const struct job *j) {
  char *p;
  switch (j->state) {
    case 0: p = malloc(10); break;
    case 1: p = "one"; break;
    default: return;
  }
  if (j->state == 0) free(p);
}

void letter(char c) {
  char *p;
  switch (c) {
    case 'a': p = malloc(10); break;
    case 'b': use("b"); break;
    default: break;
  }
  if (c == 'a') free(p);
}

void size(size_t n) {
  char *p;
  switch (n) {
    case 0: return;
    case 1: p = malloc(10); break;
    default: use("many");
  }
  if (n == 1) free(p);
}

void negative(int result) {
  char *p;
  switch (result) {
    case -1: use("wrong"); break;
    case 0: p = malloc(10); break;
  }
  if (result == 0) free(p);
}

/* What a case knows about other numbers. */
void range(int n) {
  char *p;
  switch (n) {
    case 1: case 2: p = malloc(10); break;
    default: use("other");
  }
  if (n > 0 && n < 3) free(p);
}

void after_if(int n) {
  char *p;
  if (n == 3) p = malloc(10);
  switch (n) {
    case 2: use("two"); break;
    case 3: free(p); break;
    default: use("other");
  }
}

void in_loop(int n, int m) {
  int i;
  char *p;
  for (i = 0; i < n; i++) {
    switch (m) {
      case 0: continue;
      case 1: p = malloc(10); break;
      default: use("other");
    }
    if (m == 1) free(p);
  }
}

/* A loop in a case, with its own `break`. */
void loop_inside(int n) {
  int i;
  char *p;
  switch (n) {
    case 1:
      p = malloc(10);
      for (i = 0; i < 5; i++) if (use("one")) break;
      break;
    case 2: use("two");
  }
  if (n == 1) free(p);
}

void nested(int n, int m) {
  char *p;
  switch (n) {
    case 1:
      switch (m) {
        case 1: p = malloc(10); break;
        case 2: use("two"); break;
      }
      break;
    default: use("other");
  }
  if (n == 1 && m == 1) free(p);
}

void many(int n) {
  char *p;
  switch (n) {
    case 0: use("0"); break;
    case 1: use("1"); break;
    case 2: use("2"); break;
    case 3: use("3"); break;
    case 4: use("4"); break;
    case 5: use("5"); break;
    case 6: use("6"); break;
    case 7: use("7"); break;
    case 8: use("8"); break;
    case 9: use("9"); break;
    case 10: use("10"); break;
    case 11: p = malloc(10); break;
    default: use("other");
  }
  if (n == 11) free(p);
}

/* ---- These are wrong. ---- */

void bad_other(int state) {
  char *p;
  switch (state) {
    case 1: p = malloc(10); break;
    case 2: use("two"); break;
  }
  if (state == 2) free(p);
}

/* It is changed in between. */
void bad_changed(int state) {
  char *p;
  switch (state) {
    case 1: p = malloc(10); break;
    default: use("other");
  }
  state++;
  if (state == 1) free(p);
}

void bad_twice(int state) {
  char *p = malloc(10);
  switch (state) {
    case 1: free(p); break;
    default: use("other");
  }
  if (state != 2) free(p);
}

/* 1 goes on with the code of 2. */
void bad_goes_on(int n) {
  char *p = malloc(10);
  switch (n) {
    case 1: free(p);
    case 2: use(p); break;
  }
  if (n != 1) free(p);
}

void bad_forgotten(int kind) {
  char *p = "none";
  int owned = 0;
  switch (kind) {
    case 1: p = malloc(10); owned = 1; break;
    case 2: p = "two"; owned = 1; break;
  }
  if (owned) free(p);
}

/* Not released for 3. */
void bad_leak(int n) {
  char *p;
  switch (n) {
    case 1: case 2: case 3: p = malloc(10); break;
    default: return;
  }
  switch (n) {
    case 1: case 2: free(p); break;
  }
}

void bad_many(int n) {
  char *p;
  switch (n) {
    case 0: use("0"); break;
    case 1: use("1"); break;
    case 2: use("2"); break;
    case 3: use("3"); break;
    case 4: use("4"); break;
    case 5: use("5"); break;
    case 6: use("6"); break;
    case 7: use("7"); break;
    case 8: use("8"); break;
    case 9: use("9"); break;
    case 10: use("10"); break;
    case 11: p = malloc(10); break;
    default: use("other");
  }
  if (n >= 11) free(p);
}

/* The `switch` reads released memory. */
void bad_read(void) {
  char *p = malloc(10);
  if (!p) return;
  p[0] = 1;
  free(p);
  switch (p[0]) {
    case 1: use("one"); break;
    default: use("other");
  }
  if (p[0] == 1) use("one");
}

int main(void) { return 0; }
