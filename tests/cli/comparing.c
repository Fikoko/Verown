/* Functions that compute with addresses. What the answers are depends on where the blocks are. */

#include <stdint.h>
#include <stdlib.h>
#include <string.h>

/* Copies if the two pieces of memory do not overlap. */
static void copy(char *to, const char *from, unsigned long n)
{
  uintptr_t a = (uintptr_t)to, b = (uintptr_t)from;
  if (a <= b ? b - a < n : a - b < n) return;
  memcpy(to, from, n);
}

int ok_copy(void)
{
  char *p = malloc(8), *q = malloc(8);
  if (p && q) { memset(q, 0, 8); copy(p, q, 8); }
  free(p);
  free(q);
  return 0;
}

/* Releases both if p has the lower address, but otherwise only p. */
int bad_order(void)
{
  char *p = malloc(8), *q = malloc(8);
  if ((uintptr_t)p < (uintptr_t)q) free(q);
  free(p);
  return 0;
}

/* Uses the memory after its release if the address is even. */
int bad_even(void)
{
  char *p = malloc(8);
  if (!p) return 1;
  if ((uintptr_t)p % 2 == 0) free(p);
  *p = 0;
  return 0;
}

/* Only null is no pointer. For another number, the memory may still have to be released. */
int bad_failed(void)
{
  char *p = malloc(8);
  if (p == (char *)-1) return 1;
  free(p);
  return 0;
}

int ok_failed(void)
{
  char *p = malloc(8);
  if (p == (char *)0) return 1;
  free(p);
  return 0;
}

int main(void) { return ok_copy() + ok_failed(); }
