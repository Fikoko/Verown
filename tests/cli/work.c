/* A search for a claim that takes too much work is given up. This must not depend on how fast or how busy the computer is. */

#include <stdlib.h>

#define NEW(i) void *p##i = malloc(4);
#define MAY_FREE(i) if (n & (1 << i)) { if (p##i) free(p##i); p##i = q; }

/* After each `if`, there are twice as many ways to get here, and none of them are alike. */
void many_ways(int n, void *q) {
  NEW(0) NEW(1) NEW(2) NEW(3) NEW(4) NEW(5) NEW(6) NEW(7) NEW(8) NEW(9) NEW(10) NEW(11) NEW(12) NEW(13) NEW(14) NEW(15)
  MAY_FREE(0) MAY_FREE(1) MAY_FREE(2) MAY_FREE(3) MAY_FREE(4) MAY_FREE(5) MAY_FREE(6) MAY_FREE(7)
  MAY_FREE(8) MAY_FREE(9) MAY_FREE(10) MAY_FREE(11) MAY_FREE(12) MAY_FREE(13) MAY_FREE(14) MAY_FREE(15)
}

/* The tool goes on with the next function. */
void next(void) {
  void *p = malloc(4);
  free(p);
}
