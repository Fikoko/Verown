/* Functions with a variable number of arguments. Each function without parameters is an entry point:
   ok_* are accepted, bad_* are rejected or leak. */
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* Writes as printf does into new memory of the right size. It goes through the arguments twice. */
static char *print_new(const char *format, ...)
{
    va_list args, again;
    va_start(args, format);
    va_copy(again, args);
    int n = vsnprintf(NULL, 0, format, args);
    va_end(args);
    char *text = n < 0 ? NULL : malloc((size_t) n + 1);
    if (text) vsnprintf(text, (size_t) n + 1, format, again);
    va_end(again);
    return text;
}

/* Hands its arguments on. */
static void report(FILE *out, const char *format, ...)
{
    va_list args;
    va_start(args, format);
    vfprintf(out, format, args);
    va_end(args);
}

static int sum(int n, ...)
{
    int total = 0;
    va_list args;
    va_start(args, n);
    while (n-- > 0) total += va_arg(args, int);
    va_end(args);
    return total;
}

/* Releases [p], which is not one of the variable arguments. */
static void free_and_report(char *p, const char *format, ...)
{
    va_list args;
    va_start(args, format);
    free(p);
    vprintf(format, args);
    va_end(args);
}

int ok_print(void)
{
    char *text = print_new("%d and %s", 1, "two");
    if (!text) return 1;
    report(stdout, "%d characters\n", (int) strlen(text));
    puts(text);
    free(text);
    return 0;
}

int ok_sum(void)
{
    int *p = malloc(sizeof *p);
    if (!p) return 1;
    *p = sum(3, 1, 2, 3) + sum(0);
    printf("%d %d\n", *p, 4);
    free(p);
    return 0;
}

struct size { long width, height; };

static double area(int n, ...)
{
    double all = 0;
    va_list args;
    va_start(args, n);
    for (int i = 0; i < n; i++) {
        struct size s = va_arg(args, struct size);
        all += (double) (s.width * s.height) * va_arg(args, double);
    }
    va_end(args);
    return all;
}

/* The arguments that are pointers can be used, just not released. */
static size_t longest(int n, ...)
{
    size_t most = 0;
    va_list args;
    va_start(args, n);
    for (int i = 0; i < n; i++) {
        const char *s = va_arg(args, const char *);
        if (strlen(s) > most) most = strlen(s);
    }
    va_end(args);
    return most;
}

int ok_arguments(void)
{
    struct size a = { 2, 3 };
    char *p = malloc(longest(2, "ab", "abc") + 1);
    if (!p) return 1;
    p[0] = area(2, a, 0.5, a, 1.5) > 9.0;
    free(p);
    return 0;
}

int ok_release(void)
{
    char *p = malloc(8);
    free_and_report(p, "%d %d\n", 1, 2);
    return 0;
}

int bad_leak(void)
{
    char *text = print_new("%d", 1);
    return text != NULL;
}

/* After a call with more arguments than the function's type lists. */
int bad_free_twice(void)
{
    char *p = malloc(8);
    free_and_report(p, "%d %d\n", 1, 2);
    free(p);
    return 0;
}

int bad_after_free(void)
{
    int *p = malloc(sizeof *p);
    if (!p) return 1;
    *p = 1;
    free(p);
    printf("%d %d\n", 1, *p);
    return 0;
}

/* Tracked pointers as variable arguments: nothing says what the function does with them. */
int bad_extra(void)
{
    char *p = malloc(8);
    if (!p) return 1;
    p[0] = 0;
    report(stdout, "%s\n", p);
    free(p);
    return 0;
}

/* A pointer from the variable arguments may not be released: nothing says whose it is. */
static int free_argument(int n, ...)
{
    va_list args;
    va_start(args, n);
    free(va_arg(args, void *));
    va_end(args);
    return n;
}

int bad_argument(void)
{
    return free_argument(1, NULL);
}

int main(void)
{
    return ok_print() + ok_sum() + ok_arguments() + ok_release() + bad_leak() + bad_free_twice() + bad_after_free()
        + bad_extra() + bad_argument();
}
