/* Uses of setjmp that are not supported. The tool names these functions and stops. */

#include <setjmp.h>

static jmp_buf env, other;
static void check(int ok) { if (!ok) longjmp(env, 1); }

int in_loop(int n) {
  while (n--) { if (setjmp(env) == 0) check(n); }
  return 0;
}

int two_buffers(void) {
  if (setjmp(env) == 0) { if (setjmp(other) == 0) check(0); }
  return 0;
}

int fine(void) {
  if (setjmp(env) == 0) check(0);
  return 0;
}

int main(void) { return in_loop(3) + two_buffers() + fine(); }
