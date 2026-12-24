/* Programs that turn a number that they computed from an address back into a pointer. */

#include <stdint.h>
#include <stdlib.h>

/* Aligning. The memory is larger than needed, so that an aligned part fits. */

static uintptr_t align_up(uintptr_t n, uintptr_t align) { return (n + align - 1) & ~(align - 1); }

int ok_align(void)
{
  char *p = malloc(64);
  if (!p) return 1;
  char *q = (char *)align_up((uintptr_t)p, 16);
  *q = 1;
  free(p);
  return 0;
}

int bad_align(void)
{
  char *p = malloc(64);
  if (!p) return 1;
  char *q = (char *)align_up((uintptr_t)p, 16);
  free(p);
  *q = 1;
  return 0;
}

int bad_align_here(void)
{
  char *p = malloc(64);
  if (!p) return 1;
  char *q = (char *)(((uintptr_t)p + 15) & ~(uintptr_t)15);
  free(p);
  *q = 1;
  return 0;
}

/* Marking a pointer in its lowest bit. */

int ok_mark(void)
{
  int *p = malloc(sizeof(int));
  if (!p) return 1;
  uintptr_t t = (uintptr_t)p | 1;
  int *q = (int *)(t & ~(uintptr_t)1);
  *q = 1;
  free(p);
  return 0;
}

int bad_mark(void)
{
  int *p = malloc(sizeof(int));
  if (!p) return 1;
  uintptr_t t = (uintptr_t)p | 1;
  free(p);
  return *(int *)(t & ~(uintptr_t)1);
}

int bad_mark_twice(void)
{
  int *p = malloc(sizeof(int));
  if (!p) return 1;
  uintptr_t t = (uintptr_t)p ^ 1;
  free(p);
  free((int *)(t ^ 1));
  return 0;
}

/* The low bits of an address are a number, but the tool does not know that. It only matters if they are used as an address. */

int ok_low_bits(void)
{
  char *p = malloc(64);
  if (!p) return 1;
  size_t skip = 16 - ((uintptr_t)p & 15);
  p[skip] = 1;
  free(p);
  return skip > 8;
}

/* Two addresses in one number: it could be either. */

int bad_both(void)
{
  int *p = malloc(sizeof(int)), *q = malloc(sizeof(int));
  if (p && q) {
    uintptr_t t = (uintptr_t)p ^ (uintptr_t)q;
    *(int *)(t ^ (uintptr_t)q) = 1;
  }
  free(p);
  free(q);
  return 0;
}

/* Not covered: the results of a division are never taken for pointers. This uses the memory after its release. */

int missed_divide(void)
{
  char *p = malloc(64);
  if (!p) return 1;
  char *q = (char *)(((uintptr_t)p + 15) / 16 * 16);
  free(p);
  *q = 1;
  return 0;
}

/* Trusted functions, with their signatures in addresses.sig. */

typedef struct { char *data; size_t size; } buffer;

buffer buffer_new(size_t size)
{
  buffer b = { malloc(size + 15), 0 };
  if (b.data) b.size = size;
  return b;
}

void buffer_free(buffer *b)
{
  free(b->data);
  b->data = NULL;
  b->size = 0;
}

/* The first place in it that is aligned. */
char *buffer_start(const buffer *b) { return (char *)(((uintptr_t)b->data + 15) & ~(uintptr_t)15); }

static char *last;

void bad_keeps(const buffer *b) { last = (char *)((uintptr_t)b->data & ~(uintptr_t)15); }

uintptr_t bad_returns(const buffer *b) { return ((uintptr_t)b->data + 15) & ~(uintptr_t)15; }

void bad_releases(const buffer *b) { free((char *)((uintptr_t)b->data ^ 0)); }

char bad_order(char *p)
{
  uintptr_t t = (uintptr_t)p + 1;
  free(p);
  return *(char *)(t - 1);
}

int ok_buffer(void)
{
  buffer b = buffer_new(64);
  if (b.data) *buffer_start(&b) = 1;
  buffer_free(&b);
  return 0;
}

int bad_buffer(void)
{
  buffer b = buffer_new(64);
  char *q = buffer_start(&b);
  buffer_free(&b);
  *q = 1;
  return 0;
}

int main(void) { return ok_align() + ok_mark() + ok_low_bits() + ok_buffer(); }
