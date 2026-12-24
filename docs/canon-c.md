# A first run on Canon-C

[Canon-C](https://github.com/eclipse-canon-c/Canon-C) is a C library that states its ownership rules.
Its own tests are real programs that were not written for Verown. This page says how far Verown gets with them,
and what stops it. The commit is `6b1a8d4ee119e9be0159fbd64df3ce4dbd543c35`.

## Results

CompCert's `clightgen` translates 58 of the 59 test programs that were tried, without changes to the code. The
other one, `parse_test.c`, includes `<math.h>`, which uses `long double`. The tests of concurrency, separate
compilation and the ports to other systems were left out.

| | |
|---|---|
| Programs accepted | 13 of 58 |
| Functions for which a claim was found and checked | 2497 |
| Functions for which none was found | 673, most of them because they call another one |

**Accepted:** `bits`, `borrow`, `const_correctness`, `diag`, `hashmap_multi`, `header_combination`, `intern`,
`lifetime`, `range`, `sizes`, `slice`, `str` and `str_join`.

Most of these own nothing: they work on memory that the caller provides. For them, the verdict says little. The
ones that own memory are the more interesting ones, above all `str` and `str_join`:

- 112 functions, checked in less than a second.
- Nine signatures were written by hand, for `option_charp` and the `cstr_alloc_` functions: see
  [`str.sig`](../tests/canon-c/str.sig). They are trusted, and the tool says which parts it could not prove.
- When a second `cstr_free`, a use after `cstr_free` or a second `option_charp_unwrap` is added to
  `alloc_copy_valid`, the tool reports it. It also reports the leak when `cstr_free` is removed.
- It also reports three leaks that are not there. In these tests the function returns no string, and
  the tool does not understand `option_charp_is_none`.

No mistake was found in Canon-C.

## What stops it

The reasons for the functions that fail by themselves, not because of a function that they call:

| Functions | Reason |
|---|---|
| 85 | A call through a function pointer, such as a comparison or a callback |
| 58 | A function without a body that has no signature, such as `setjmp` or `va_start` |
| 31 | Too many paths. The number can double with each `if` |
| 16 | A compiler builtin, or a `volatile` access |
| 9 | Releasing a pointer that was read from memory, such as `free(v->items)` |
| 6 | Storing a tracked pointer on the heap or in a structure of the caller |
| 6 | `switch`, `goto` |
| 4 | Others |

So function pointers matter most. The rows about memory look small, but they are the ones that decide
whether `vec`, `dynvec`, `dynstring` and `smallvec` can be checked from the inside. These containers own
memory through a field, which the checker does not support. It can only trust them.

## Try it

With `clightgen`, whose license is [for non-commercial use](dependencies.md), and Canon-C in `$CANON_C`:

```bash
clightgen -fstruct-passing -I "$CANON_C" -I "$CANON_C/test" -o str_test.v "$CANON_C/test/util/str_test.c"
```

```bash
build/verown --guess str_test.v signatures/libc.sig signatures/string.sig signatures/stdio.sig tests/canon-c/str.sig
```

[`str.c`](../tests/canon-c/str.c) is a smaller program that uses the same functions. It is already translated, and
part of the tests.
