/* The test of Canon-C's mem_regions_overlap, written for this file. It compares addresses as numbers. */

#include <stdint.h>

int overlap(const void *a, const void *b, uint64_t size)
{
  uintptr_t ua, ub;
  if (!a || !b || size == 0) return 0;
  ua = (uintptr_t)a;
  ub = (uintptr_t)b;
  return ua <= ub ? ub - ua < size : ua - ub < size;
}
