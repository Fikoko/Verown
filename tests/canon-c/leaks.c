/* Wrappers written badly on purpose, and two good ones. The check of trusted bodies must
 * reject each leaks_ function: it keeps a pointer that its signature does not mention, or
 * returns the wrong one. See CheckBodies.v. */

#include <stdlib.h>

typedef struct { int *ptr; } box;

static int *kept;

box fine_wrap(int *p) { box b; b.ptr = p; return b; }
int *fine_unwrap(box *o) { int *p = o->ptr; o->ptr = NULL; return p; }

/* Keeps a copy in a global variable. */
box leaks_wrap(int *p) { box b; b.ptr = p; kept = p; return b; }

/* Keeps a copy where another argument points. */
int *leaks_borrow(box *o, box *other) { other->ptr = o->ptr; return o->ptr; }

/* Returns a pointer from the wrong argument. */
int *leaks_unwrap(box *o, box *other) { return other->ptr; }

/* Does not always write its result, so that an old pointer can stay there. */
void leaks_fill(box *out, int *p) { if (p != NULL) { box b; b.ptr = p; *out = b; } }

/* Keeps the pointer as an integer. */
static long number;
void leaks_number(int *p) { number = (long) p; free(p); }

/* Fine by itself, but the program has a function of this type that keeps its argument. */
void leaks_drop(box *o, void (*release)(int *)) { release(o->ptr); o->ptr = NULL; }
static void keep(int *p) { kept = p; }

int main(void) { box b = fine_wrap(malloc(sizeof(int))); leaks_drop(&b, keep); return 0; }
