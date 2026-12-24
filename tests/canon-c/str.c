/* Uses of Canon-C's owned strings. The headers are Canon-C's own: only the functions below
   are written for this test. None of them has a signature: `verown --guess` finds claims.
   See README.md. */

#include <stdio.h>
#include "util/str/str.h"
#include "util/str/str_join.h"

/* Returns a new string, or NULL. */
static char *greeting(const char *name)
{
    option_charp r = cstr_alloc_concat("Hello, ", name);
    if (option_charp_is_none(r)) return NULL;
    return option_charp_unwrap(r);
}

static usize count(const char *s, char c)
{
    usize n = 0;
    for (; *s != '\0'; s++) if (*s == c) n++;
    return n;
}

static void discard(char *s) { cstr_free(s); }

int ok_greeting(void)
{
    char *s = greeting("world");
    if (s == NULL) return 1;
    printf("%d\n", (int) count(s, 'l'));
    discard(s);
    return 0;
}

int ok_copies_in_loop(void)
{
    int i;
    for (i = 0; i < 3; i++) {
        option_charp r = cstr_alloc_copy("again");
        if (option_charp_is_some(r)) cstr_free(option_charp_unwrap(r));
    }
    return 0;
}

int ok_join(void)
{
    const char *parts[2] = { "a", "b" };
    char *s;
    option_charp r = cstr_alloc_join(parts, 2, ", ");
    if (!option_charp_is_some(r)) return 1;
    s = option_charp_unwrap(r);
    if (!cstr_equal(s, "a, b")) puts("?");
    cstr_free(s);
    return 0;
}

int bad_free_twice(void)
{
    char *s = greeting("world");
    discard(s);
    cstr_free(s);
    return 0;
}

int bad_count_after_free(void)
{
    char *s = greeting("world");
    discard(s);
    return (int) count(s, 'l');
}

int bad_unwrap_twice(void)
{
    option_charp r = cstr_alloc_copy("x");
    cstr_free(option_charp_unwrap(r));
    cstr_free(option_charp_unwrap(r));
    return 0;
}

int bad_forgotten(void)
{
    char *s = greeting("world");
    return s == NULL;
}

int main(void) { return 0; }
