/* A container that keeps its first elements in the structure itself. So `small_data` may return a pointer into memory
   that the structure owns, or into the variable of the caller. The signatures are in inside.sig. ok_* are accepted and
   bad_* are rejected. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct { int *data; size_t len, cap; int inside; int room[4]; } Small;

Small small_init(void)
{
    Small s = { NULL, 0, 4, 1, { 0 } };
    return s;
}

int *small_data(const Small *s)
{
    return s->inside ? (int *) s->room : s->data;
}

int *small_last(const Small *s)
{
    return s->len > 0 ? &small_data(s)[s->len - 1] : NULL;
}

int small_push(Small *s, int x)
{
    if (s->len == s->cap) {
        int *bigger = malloc(2 * s->cap * sizeof(int));
        if (!bigger) return 0;
        memcpy(bigger, small_data(s), s->len * sizeof(int));
        if (!s->inside) free(s->data);
        s->data = bigger;
        s->inside = 0;
        s->cap *= 2;
    }
    small_data(s)[s->len++] = x;
    return 1;
}

void small_free(Small *s)
{
    if (!s->inside) free(s->data);
    *s = small_init();
}

typedef struct { void *slot[2]; } Slots;

void **slots_at(Slots *s, int i)
{
    return &s->slot[i];
}

int ok_elements(void)
{
    Small s = small_init();
    int i, sum = 0;
    for (i = 0; i < 10; i++) small_push(&s, i);
    int *p = small_data(&s);
    for (i = 0; i < (int) s.len; i++) sum += p[i];
    small_free(&s);
    return sum;
}

/* Asks again after each call that may move the elements. */
int ok_again(void)
{
    Small s = small_init();
    small_push(&s, 1);
    int *p = small_last(&s);
    if (p) *p = 2;
    small_push(&s, 3);
    p = small_last(&s);
    if (p) *p = 4;
    small_free(&s);
    return 0;
}

int ok_handed_on(void)
{
    Small s = small_init();
    small_push(&s, 1);
    Small t = s;
    int *p = small_data(&t);
    printf("%d\n", p[0]);
    small_free(&t);
    return 0;
}

/* These return their first argument, or a pointer into it. */
int ok_texts(void)
{
    char text[8];
    char *p = memcpy(text, "a b", 4);
    char *q = strchr(text, 'b');
    if (q) *q = 'c';
    puts(p);
    return 0;
}

int bad_after_push(void)
{
    Small s = small_init();
    small_push(&s, 1);
    int *p = small_data(&s);
    small_push(&s, 2);
    *p = 3;
    small_free(&s);
    return 0;
}

int bad_after_free(void)
{
    Small s = small_init();
    small_push(&s, 1);
    int *p = small_last(&s);
    small_free(&s);
    return p ? *p : 0;
}

int bad_free_elements(void)
{
    Small s = small_init();
    small_push(&s, 1);
    free(small_data(&s));
    small_free(&s);
    return 0;
}

/* Both copies own the memory, if there is any. */
int bad_two_copies(void)
{
    Small s = small_init();
    small_push(&s, 1);
    Small t = s;
    small_push(&t, 2);
    printf("%d\n", small_data(&s)[0]);
    small_free(&t);
    return 0;
}

/* Through such a pointer, the variable could get something to own without being seen. */
int bad_stored(void)
{
    Slots s = { { NULL, NULL } };
    void **p = slots_at(&s, 0);
    *p = malloc(1);
    free(s.slot[0]);
    free(s.slot[0]);
    return 0;
}

int bad_copied(void)
{
    void *a = malloc(1);
    void *b = NULL;
    void **p = memcpy(&b, &a, sizeof a);
    free(a);
    free(*p);
    return 0;
}

int main(void)
{
    return ok_elements() + ok_again() + ok_handed_on() + ok_texts();
}
