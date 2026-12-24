/* Reading numbers from text, and the time. Each function without parameters is an entry point:
   ok_* are accepted, bad_* are rejected or leak. */
#define _POSIX_C_SOURCE 200809L
#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

/* `end` borrows from `text`. It is good until the text is released. */
int ok_end(void)
{
    char *text = strdup("12 34");
    if (!text) return 1;
    char *end;
    errno = 0;
    long a = strtol(text, &end, 10);
    int more = errno == 0 && *end == ' ';
    long b = more ? strtol(end, &end, 10) : 0;
    free(text);
    return a + b == 46;
}

int ok_no_end(void)
{
    char *text = strdup("7.5");
    if (!text) return 1;
    double x = strtod(text, NULL);
    free(text);
    return x > 7.0;
}

int ok_not_tracked(void)
{
    char buffer[8] = "0x1f", *end;
    unsigned long long a = strtoull(buffer, &end, 0);
    return end != buffer && *end == 0 && a == 31;
}

/* The numbers in a text. */
static int count(const char *text)
{
    int n = 0;
    for (;;) {
        char *end;
        strtoll(text, &end, 10);
        if (end == text) return n;
        n++;
        text = end;
    }
}

int ok_loop(void)
{
    char *text = strdup("1 2 3");
    if (!text) return 1;
    int n = count(text);
    free(text);
    return n;
}

int ok_time(void)
{
    struct timespec *start = malloc(sizeof *start), now, pause = { 0, 1000 };
    if (!start) return 1;
    clock_gettime(CLOCK_MONOTONIC, start);
    nanosleep(&pause, NULL);
    clock_gettime(CLOCK_MONOTONIC, &now);
    long long passed = (now.tv_sec - start->tv_sec) * 1000000000LL + now.tv_nsec - start->tv_nsec;
    free(start);
    return passed > 0;
}

int ok_date(void)
{
    time_t now = time(NULL);
    struct tm parts;
    char *text = malloc(64);
    if (!text) return 1;
    if (localtime_r(&now, &parts) && strftime(text, 64, "%Y-%m-%d", &parts)) puts(text);
    free(text);
    return 0;
}

int bad_end_after_free(void)
{
    char *text = strdup("12 34");
    if (!text) return 1;
    char *end;
    long a = strtol(text, &end, 10);
    free(text);
    return a == 12 && *end == ' ';
}

/* `end` does not own the text. */
int bad_free_end(void)
{
    char *text = strdup("x");
    if (!text) return 1;
    char *end;
    strtol(text, &end, 10);
    free(end);
    free(text);
    return 0;
}

int bad_leak(void)
{
    char *text = strdup("12"), *end;
    if (!text) return 1;
    long a = strtol(text, &end, 10);
    if (*end) return 1;
    free(text);
    return (int) a;
}

/* A pointer to the text would stay behind in a global variable. */
char *last;
int bad_global_end(void)
{
    char *text = strdup("12");
    if (!text) return 1;
    strtol(text, &last, 10);
    free(text);
    return 0;
}

int bad_time_after_free(void)
{
    struct timespec *start = malloc(sizeof *start);
    if (!start) return 1;
    free(start);
    return clock_gettime(CLOCK_MONOTONIC, start);
}

int main(void)
{
    return ok_end() + ok_no_end() + ok_not_tracked() + ok_loop() + ok_time() + ok_date() + bad_end_after_free()
        + bad_free_end() + bad_leak() + bad_global_end() + bad_time_after_free();
}
