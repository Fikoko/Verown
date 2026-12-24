/* Volatile variables and compiler builtins. */
#include <stdarg.h>
#include <stdbool.h>
#include <stddef.h>
#include <stdlib.h>

volatile int stop;
volatile bool ready;
volatile double level;
int *volatile shared;
struct port { volatile unsigned status; volatile unsigned char data; };

/* Waits for something outside the program. */
int wait_for_stop(void) {
  int *p = malloc(sizeof *p);
  if (p == NULL) return 1;
  *p = 0;
  while (!stop && !ready) *p = *p + 1;
  free(p);
  return 0;
}

/* The status register of a device. */
unsigned send(struct port *port, const unsigned char *data, unsigned n) {
  for (unsigned i = 0; i < n; i++) {
    while ((port->status & 1u) == 0) { }
    port->data = data[i];
  }
  return port->status;
}

/* Overwrites memory so that the compiler does not leave it out. */
void wipe(void *data, size_t n) {
  volatile unsigned char *p = data;
  while (n--) *p++ = 0;
}

int wipe_then_free(void) {
  int *p = malloc(16);
  if (p == NULL) return 1;
  wipe(p, 16);
  free(p);
  return 0;
}

double loudest(double x) {
  level = x;
  return __builtin_fmax(__builtin_fabs(x), level);
}

unsigned first_bit(unsigned x) { return x ? (unsigned) __builtin_ctz(x) : 32u; }

/* Wrong: writes to memory after its release. */
int wipe_after_free(void) {
  int *p = malloc(16);
  if (p == NULL) return 1;
  volatile int *q = p;
  free(p);
  *q = 0;
  return 0;
}

/* Wrong: reads it. */
int read_after_free(void) {
  volatile int *p = malloc(sizeof *p);
  if (p == NULL) return 1;
  *p = 0;
  free((void *) p);
  return *p;
}

/* Wrong: released only if the flag is set. */
int free_when_stopped(void) {
  int *p = malloc(sizeof *p);
  if (p == NULL) return 1;
  if (stop) free(p);
  free(p);
  return 0;
}

/* Rejected: anything could release it from there. */
int share(void) {
  int *p = malloc(sizeof *p);
  if (p == NULL) return 1;
  shared = p;
  return 0;
}

/* Rejected: what comes from outside is not known to be memory from malloc. */
int free_shared(void) {
  int *p = shared;
  free(p);
  return 0;
}

/* As a trusted function: rejected, since it keeps the pointer. */
void keep(int *p) { shared = p; }

int use_keep(void) {
  int *p = malloc(16);
  if (p == NULL) return 1;
  wipe(p, 16);
  keep(p);
  free(p);
  return 0;
}

/* Not supported. */
int twice(int n, ...) {
  va_list a, b;
  va_start(a, n);
  va_copy(b, a);
  va_end(b);
  va_end(a);
  return n;
}

int main(void) {
  unsigned char bytes[2] = { 1, 2 };
  struct port port = { 1u, 0 };
  send(&port, bytes, 2);
  loudest(1.0);
  first_bit(4u);
  return wait_for_stop() + wipe_then_free();
}
