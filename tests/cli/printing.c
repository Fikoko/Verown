/* Tracked pointers as arguments of printf and its relatives. Each function without parameters is an entry point:
   ok_* are accepted, bad_* are rejected or leak. */
#define _POSIX_C_SOURCE 200809L
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int ok_text(void)
{
    char *s = strdup("text");
    if (!s) return 1;
    printf("%s\n", s);
    fprintf(stderr, "%d %s %s %p\n", 1, s, s + 1, (void *) s);
    free(s);
    return 0;
}

int ok_formatted(void)
{
    char *a = strdup("a"), *b = malloc(16);
    if (a && b) {
        snprintf(b, 16, "%s and %s", a, a);
        a[0] = 'c';
        sprintf(b, "%s", a);
        puts(b);
    }
    free(b);
    free(a);
    return 0;
}

/* The parameter is only borrowed, too. */
static void show(const char *title, const char *s) { printf("%s: %s\n", title, s); }

int ok_through_function(void)
{
    char *s = strdup("text");
    if (!s) return 1;
    show("s", s);
    free(s);
    return 0;
}

int ok_numbers(void)
{
    int *p = malloc(2 * sizeof *p);
    if (!p) return 1;
    p[0] = p[1] = 1;
    printf("%d %d\n", p[0], p[1]);
    free(p);
    return printf("done\n");
}

int bad_after_free(void)
{
    char *s = strdup("text");
    if (!s) return 1;
    free(s);
    printf("%s\n", s);
    return 0;
}

/* The last of many arguments. */
int bad_last(void)
{
    char *s = strdup("text"), *t = strdup("more");
    if (s && t) {
        char *end = t + 1;
        free(t);
        printf("%d %d %d %s %s\n", 1, 2, 3, s, end);
        t = NULL;
    }
    free(s);
    free(t);
    return 0;
}

int bad_leak(void)
{
    char *s = strdup("text");
    if (!s) return 1;
    return printf("%s\n", s);
}

/* printf does not release it. */
int bad_twice(void)
{
    char *s = strdup("text");
    printf("%s\n", s ? s : "nothing");
    free(s);
    fprintf(stderr, "%s\n", "freed");
    free(s);
    return 0;
}

int main(void)
{
    return ok_text() + ok_formatted() + ok_through_function() + ok_numbers() + bad_after_free() + bad_last()
        + bad_leak() + bad_twice();
}
