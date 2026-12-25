/* Appending a container to itself. The signatures are in overlapping.sig: `overlap` parameters may point into what
   the function releases. ok_* are accepted and bad_* are rejected. unproved_late is wrong as well, but the mistake is in
   the trusted function text_add_late: the program is accepted, and the tool says that this
   function is not proved for such calls. The claims in overlapping-claims.sig have to be proved: that of
   text_join is, and that of text_join_late is rejected. */
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct { char *text; size_t len; } Text;

/* Copies before it releases. */
int text_add(Text *t, const char *more, size_t n)
{
    char *bigger = malloc(t->len + n + 1);
    if (!bigger) return 0;
    if (t->text) memcpy(bigger, t->text, t->len);
    memcpy(bigger + t->len, more, n);
    bigger[t->len + n] = 0;
    free(t->text);
    t->text = bigger;
    t->len += n;
    return 1;
}

/* Releases before it copies: wrong if [more] is part of [t]. */
int text_add_late(Text *t, const char *more, size_t n)
{
    char *bigger = malloc(t->len + n + 1);
    if (!bigger) return 0;
    if (t->text) memcpy(bigger, t->text, t->len);
    free(t->text);
    t->text = NULL;
    memcpy(bigger + t->len, more, n);
    bigger[t->len + n] = 0;
    t->text = bigger;
    t->len += n;
    return 1;
}

/* The same as text_add_late, but the signature says `borrow`, so no caller can go wrong. */
int text_add_apart(Text *t, const char *more, size_t n)
{
    char *bigger = malloc(t->len + n + 1);
    if (!bigger) return 0;
    if (t->text) memcpy(bigger, t->text, t->len);
    free(t->text);
    t->text = NULL;
    memcpy(bigger + t->len, more, n);
    bigger[t->len + n] = 0;
    t->text = bigger;
    t->len += n;
    return 1;
}

/* Formats before it releases. */
int text_format(Text *t, const char *format, ...)
{
    va_list args;
    char *bigger = malloc(100);
    int n;
    if (!bigger) return 0;
    va_start(args, format);
    n = vsnprintf(bigger, 100, format, args);
    va_end(args);
    if (n < 0 || n >= 100) { free(bigger); return 0; }
    free(t->text);
    t->text = bigger;
    t->len = (size_t) n;
    return 1;
}

void text_join(Text *t, const char *more, size_t n)
{
    text_add(t, more, n);
}

void text_join_late(Text *t, const char *more, size_t n)
{
    text_add_late(t, more, n);
}

/* Passes the problem on. */
void text_pass_late(Text *t, const char *more, size_t n)
{
    text_add_late(t, more, n);
}

void text_clear(Text *t)
{
    free(t->text);
    t->text = NULL;
    t->len = 0;
}

int ok_itself(void)
{
    Text t = { NULL, 0 };
    text_add(&t, "ab", 2);
    if (t.text) text_add(&t, t.text, t.len);
    if (t.text) text_add(&t, t.text + 1, 1);
    text_clear(&t);
    return 0;
}

int ok_other(void)
{
    Text t = { NULL, 0 }, u = { NULL, 0 };
    text_add(&t, "ab", 2);
    if (t.text) text_add(&u, t.text, t.len);
    if (t.text) text_add_apart(&u, t.text, t.len);
    text_clear(&t);
    text_clear(&u);
    return 0;
}

int ok_formatted(void)
{
    Text t = { NULL, 0 };
    text_add(&t, "ab", 2);
    if (t.text) text_format(&t, "[%s %s]", t.text, t.text + 1);
    text_clear(&t);
    return 0;
}

int unproved_late(void)
{
    Text t = { NULL, 0 };
    text_add(&t, "ab", 2);
    if (t.text) text_add_late(&t, t.text, t.len);
    text_clear(&t);
    return 0;
}

int bad_apart(void)
{
    Text t = { NULL, 0 };
    text_add(&t, "ab", 2);
    if (t.text) text_add_apart(&t, t.text, t.len);
    text_clear(&t);
    return 0;
}

/* The argument was released by an earlier call. */
int bad_released(void)
{
    Text t = { NULL, 0 };
    const char *old;
    text_add(&t, "ab", 2);
    old = t.text;
    if (old) {
        text_add(&t, "cd", 2);
        text_add(&t, old, 2);
    }
    text_clear(&t);
    return 0;
}

/* And used after the call that released it. */
int bad_after(void)
{
    Text t = { NULL, 0 };
    const char *old;
    text_add(&t, "ab", 2);
    old = t.text;
    if (old) {
        text_add(&t, old, 2);
        puts(old);
    }
    text_clear(&t);
    return 0;
}

int bad_formatted(void)
{
    Text t = { NULL, 0 };
    char *s = malloc(2);
    if (s) {
        s[0] = 0;
        free(s);
        text_format(&t, "[%s]", s);
    }
    text_clear(&t);
    return 0;
}

int main(void)
{
    return ok_itself() + ok_other() + ok_formatted();
}
