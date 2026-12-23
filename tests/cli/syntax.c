/* Uses as many kinds of Clight constructs as possible, to test the reader.
   It does nothing useful. */

#include <stdarg.h>

struct bits { unsigned a : 3; int b : 5; unsigned : 2; _Bool c : 1; int d; };
union number { int i; double d; char bytes[8]; };
struct node { struct node *next; union number n; const char *name; int (*f)(int, ...); };
struct aligned { _Alignas(16) int x; volatile int y; };

extern int external_variable;
extern int external_function(const char *format, ...);
int old_style();

static const int table[] = { 1, -2, 2147483647, -2147483647 - 1 };
signed char small = -5;
short medium = -300;
long long big = -9223372036854775807LL - 1;
unsigned long long huge = 18446744073709551615ULL;
float f = -1.5f;
double d = 6.02214076e23, tiny = -0.0;
volatile int flag;
_Alignas(32) int wide;
struct node second = { 0, { 3 }, "say \"hi\"\n\\ (* (", 0 };
struct node first = { &second, { .d = 0.1 }, "", external_function };
const int *middle = &table[2];
int uninitialized[100];
int a$b;

static int variadic(int n, ...)
{
    va_list ap;
    va_start(ap, n);
    int r = va_arg(ap, int);
    double x = va_arg(ap, double);
    va_end(ap);
    return r + (int) x;
}

static struct bits by_value(struct bits b) { b.a = 5; b.b = -3; b.c = !b.c; b.d = ~b.d; return b; }

static int control(int x, unsigned u, long long l)
{
    int r = 0;
    switch (x) {
    case 0: r = 1; break;
    case -7: r = 2; /* fall through */
    case 100: r = 3; break;
    default: r = 4;
    }
    switch (l) { case -5000000000LL: r++; }
again:
    while (r < 10) { r += 2; if (r == 7) continue; if (r % 5 == 0) break; }
    do { r--; } while (r > 3 && x != 4 || u >= 3u);
    for (int i = 0; i <= 3; i++) for (;;) { r ^= i; r |= 1; r &= 255; break; }
    if (r < 0) goto again;
    return r << 2 >> 1;
}

static double floats(float a, double b)
{
    flag = flag + 1;
    __builtin_annot("a point %1", flag);
    __asm__("nop" ::: "memory");
    __builtin_membar();
    return __builtin_fabs(-a) * b / 3.0 - 1e-300 + 2.5f + __builtin_sqrt(b);
}

int main(void)
{
    struct bits b = { 1, 2, 1, 7 };
    struct aligned al = { 1, 2 };
    struct node n = first, *p = &n;
    union number nums[3];
    int (*fp)(int, unsigned, long long) = control;
    unsigned char c = (unsigned char) 300;
    _Bool yes = p != 0;
    b = by_value(b);
    nums[1].i = -1;
    n.next->n = nums[1];
    al.y = sizeof(struct node) + _Alignof(double);
    *(&n.n.i) = (*p).n.i + p->next->name[0];
    a$b = external_variable + old_style(1, 2.0);
    external_function("%d", fp(1, 2u, 3LL), (short) c);
    return variadic(2, 1, 2.0) + (int) floats(1.0f, 2.0) + yes + (int) -5000000000LL;
}
