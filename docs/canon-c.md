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
| Programs accepted | 58 of 58 |
| Functions for which a claim was found and checked | 3168, one of them by [its run](command-line.md#functions-proved-by-their-run) |
| Functions for which none was found | 0, not counting 2 that only this one calls |

**Accepted:** `any_all`, `arena`, `array`, `bits`, `bitset`, `borrow`, `checked`, `compare`, `const_correctness`, `contract`, `crc`, `deque`, `diag`, `dynstring`, `dynvec`,
`error`, `file`, `filter`, `find`, `fold`, `hashmap`, `hashmap_multi`, `header_combination`, `impl_defined`, `intern`, `lifetime`, `log`, `map`, `memory`, `option`, `ownership`, `pool`,
`priority_queue`, `ptr`, `queue`, `random`, `range`, `region`, `result`, `reverse`, `saturating`, `scope`, `search`, `sizes`, `slice`, `smallvec`, `sort`, `stack`, `stopwatch`, `str`, `str_join`,
`str_split`, `str_view`, `stringbuf`, `types`, `unique`, `vec` and `vec_fmt`.

The first run accepted 13. [Calls through function pointers](command-line.md#function-pointers) made it 23, and
[joining paths](milestone-1.md#many-paths) made it 34. With signatures for
[structures that own memory](command-line.md#structures-that-own-memory) it was 35, and with
[`switch`](milestone-1.md#switch) it was 38. With [`volatile` variables](milestone-1.md#volatile-variables) it was 42. Since
functions like `free` [only count as targets](command-line.md#function-pointers) of calls through pointers if their address is taken, it was 44, and with
[`goto`](milestone-1.md#goto) it was 46. With functions that have
[variable arguments](milestone-1.md#variable-arguments) it was 50, and with
signatures for `strtoll` and the functions of `<time.h>` it was 52. Since `printf` and its relatives
can get tracked pointers, it was 53, and since [a container can be appended to itself](command-line.md#appending-a-container-to-itself), it was 55. With [`setjmp`](command-line.md#setjmp), it was 57, and with a function that is [proved by its run](command-line.md#functions-proved-by-their-run), it is 58. The number of functions is smaller than in the first run, because those of four containers are now trusted, not checked.

All 58 programs call functions like `printf` with more arguments than the type of the function lists. At first, the theorems covered a run only up to
[the first such call](milestone-1.md#variable-arguments). Now they cover what comes after it, too.

Most of these own nothing: they work on memory that the caller provides. For them, the verdict says little. The
ones that own something are more interesting.

**`file`** opens and closes files. The signatures of `fopen` and `fclose` are in
[`stdio.sig`](../signatures/stdio.sig). When a second `fclose` or a use after `fclose` is added to `open_error`, the
tool reports it. It also reports the leak when `fclose` is removed.

**`str` and `str_join`** allocate strings:

- 112 functions, checked in less than a second.
- Nine signatures were written by hand, for `option_charp` and the `cstr_alloc_` functions: see
  [`str.sig`](../tests/canon-c/str.sig). They are trusted, and the tool says which parts it could not prove.
- When a second `cstr_free`, a use after `cstr_free` or a second `option_charp_unwrap` is added to
  `alloc_copy_valid`, the tool reports it. It also reports the leak when `cstr_free` is removed.
- Some tests free nothing, because the function returns no string: an index is out of range, an element is null, or the only text is `NULL`. The tool
  [sees that nothing is allocated](command-line.md#wrong-reports), and reports nothing. For the first two it runs the test with its texts, and assumes that functions without a body leave string
  literals readable. If "hello" is changed to "hello!" there, or the `NULL` to a text, it reports the leak.

**`vec`, `dynvec` and `dynstring`** are containers that own memory through a field:

- Their functions are trusted, with signatures written by hand from Canon-C's headers:
  [`vec.sig`](../tests/canon-c/vec.sig), [`dynvec.sig`](../tests/canon-c/dynvec.sig) and
  [`dynstring.sig`](../tests/canon-c/dynstring.sig). What is checked is the code that uses them.
- All functions of the three test programs are accepted. Two of them, `test_extend_from_self` and `test_append_from_self`,
  append a container to itself, which Canon-C allows. The signatures say so with [`overlap`](command-line.md#appending-a-container-to-itself).
- The tool then tries to prove that the functions of the containers keep no copies of pointers, release only what their
  signatures say:

  | | Functions | Proved | Could not be proved |
  |---|---|---|---|
  | `vec`, for each of two element types | 28 | 28 | 0 |
  | `dynvec`, the same | 20 | 20 | 0 |
  | `dynstring` | 17 | 17 | 0 |

  `vec_int_free`, `dynvec_int_free` and `dynstring_free` are among the proved ones, and also proved to release the memory.
- Among the proved functions of `dynvec` are the ones that can move the items: `dynvec_int_push`, `dynvec_int_insert`,
  `dynvec_int_extend` and `dynvec_int_shrink_to_fit`. This relies on an assumption about `realloc`, which has no body: that it
  releases its argument or gives it back, and has released nothing if it returns `NULL`. All are
  also proved to use the items only while these are live. For `dynvec_int_extend`, which copies from a pointer that its caller
  gives it, this is proved only for calls where the pointer does not point to the vector's own items. **For the others, it is assumed.** Canon-C's function moves the
  items first, which can release the old ones, and then finds out by comparing addresses whether it must read from the new ones instead. That this
  is right depends on `v->cap` being the size of the memory, which the tool knows nothing about. It lists the function, with
  the call of `mem_copy` that it cannot prove.
- Functions that can move the memory of a container must also release the old memory. This is proved for all six such
  functions of `dynstring`, and for all 10 of `dynvec`. A `vec`
  never moves its items. For `realloc` it is assumed that, if the result is not `NULL`, it is the old pointer or the old memory has been released.
  [More about this](command-line.md#updates).
- New memory that a container function puts into the container is followed by the proofs if the function keeps no other pointer to it. This is
  proved for all of them that do so: 2 of `vec`, 14 of `dynvec` and 9 of `dynstring`. So for these containers, too, the theorems say that the items
  are never accessed after their memory was released. For `realloc`, `fprintf` and other functions without a body, it is assumed that they keep no pointer
  to new memory, either. [More about this](command-line.md#new-memory-in-structures).
- **Comparing pointers as numbers.** CompCert's semantics gives no meaning to
  `(uintptr_t)a <= (uintptr_t)b`, and its runs end there. Canon-C does this in `mem_regions_overlap`, which
  `mem_copy` calls to check its arguments, and in `dynvec_int_extend`. The theorems are about runs that go on, with
  every possible answer: see [_Addresses_](milestone-1.md#addresses). [`CheckLoose.v`](../tests/canon-c/CheckLoose.v) proves
  that a run gets past the test in `mem_regions_overlap`. A number that is computed from an address can be a pointer again, as in
  `(char *)(((uintptr_t)p + 15) & ~15)`. Only the results of `*`, `/`, `%`, `<<` and `>>` never are.
- The element types are `int` and `Point`, a structure of two numbers. An element with a pointer in it could not be
  copied like that: the check would refuse `v->items[i] = value`.
- All functions of `dynstring` are also proved to use the text only while it is live. `dynstring_append` can append a part of
  the text to itself. So when the text has to move, the function does not free the old memory before it has copied from it:
  a helper hands it out, and `dynstring_append` frees it in the end. The tool proves that
  this frees nothing that the string still holds. [More about this](milestone-1.md#trusted-bodies).
  So this is also proved for calls that append the string to itself, as in `dynstring_append(&s, dynstring_str(&s))`.
  `dynstring_append_fmt` relies on two more assumptions, about `va_start` and `vsnprintf`: these have no body. And for its variable arguments, as in
  `dynstring_append_fmt(&s, "[%s]", dynstring_str(&s))`, it is assumed that it uses them before it releases the old memory. The tool says so.
  The signature of the first is in [`stdarg.sig`](../signatures/stdarg.sig).
- Mistakes were added to `test_push_basic` of `dynvec_test.c`, without `test_extend_from_self`: a pointer to an
  element that is used after a push or after the vector is freed, freeing a copy, pushing to a copy, and leaving out the
  free. The tool reports each. In `vec_test.c`, it reports a use after free, freeing a copy, and a leak.
- For `dynstring_test.c`, it reports a leak in 1 of the 18 functions. It is real, but only happens when there is no memory left: when an append fails in
  `test_append_char_grows`, a check of the test returns without freeing the string. In the other test programs that were tried, it reports no leak, but it says nothing about the functions that it rejects.
- `test_append_from_self` returns early if the length is not 7, which only happens if nothing was allocated. The tool proves that nothing leaks there. It reports the test if one of its three frees is
  removed, if the length is compared with 6, or if the text is longer.
- In `test_shrink_to_fit`, of both tests, the last call frees the memory because the length is 0. The tool proves that nothing leaks there, by
  [running the function with its memory](command-line.md#wrong-reports). This relies on assumptions about functions without a body, like `realloc`, and the tool prints them. It reports both tests if the container is not
  cleared first, if something is added after that, or if the other container is not freed.
- `test_append` returns early if `s.data` is `NULL`, and `test_clear` never frees the string that `dynstring_init` returned. The tool
  [knows that nothing leaks there](command-line.md#wrong-reports). It still reports `test_append` if the free is removed or the test is turned round,
  and `test_clear` if something is appended to the second string, or if the first is overwritten instead of freed.
  Where a container is empty from the start, as after `dynvec_int_init()` or `vec_int_alloc(0)`, it reports nothing either.

**`smallvec`** keeps its first elements in the structure itself, and moves them to the heap or to an arena when there are more. So
`smallvec_int_data(&v)` may return a pointer into `v`. [How that works](command-line.md#elements-inside-the-structure).

- Its 21 functions are trusted, for each of two element types, with the signatures in [`smallvec.sig`](../tests/canon-c/smallvec.sig).
- 16 of the 17 functions of its test are accepted by their signatures. The other one, `test_by_value_and_copy`, copies a vector, adds to the copy and then uses the
  original. That works as long as the elements are in the structure. If they were on the heap, both copies would own the same memory. The signatures do not say
  which it is. So the tool [runs the function](command-line.md#functions-proved-by-their-run), and proves that it never calls `malloc` or `free`. It rejects the function if the
  vector gets more elements than fit into the structure, or if the function uses memory from `malloc` after freeing it.
- When a pointer to the elements is used after a `push` or a `free`, a copy is freed as well, or the elements are given to `free`, the tool reports it.
- In 7 of the functions the vector is not freed at the end. No memory is lost there, because the elements are still in the structure. The tool
  proves that, by running these functions with [the numbers in them](command-line.md#wrong-reports), and reports nothing.
- In `test_free`, the vector moves to the heap and is freed, and then gets another element, in the structure again. The tool proves in the same way that nothing leaks, if `memcpy`
  does what C says. If there are so many new elements that they move to the heap again, or if the vector is not freed, it reports a leak.
- To keep no copies of pointers and release only what their signatures say is proved for 19 of the 21 functions for `int`, and 15 for the other type. Among the
  others is `smallvec_int_spill`, which moves the elements, so it is assumed for that one. `push`, `insert` and `extend` call it. That these
  three only use live memory and release what they replace, and that `free` releases the memory, is assumed as well. The tool lists all of this.
- That an arena is not released before the vectors that use it is not checked.

**`contract` and `bitset`** test that a contract stops a program that breaks it. For that, they give Canon-C a handler that calls `longjmp`, and
call `setjmp` before each test. The tool follows these [jumps](milestone-1.md#setjmp). The two programs own nothing.

No mistake was found in Canon-C itself, only the leak in a test of `dynstring` described above.

## What stops it

Nothing in these programs any more. The last to be accepted was `test_by_value_and_copy`, described above. The two functions that only it calls,
`make_three_` and `smallvec_int_set_check_`, are not accepted by themselves, for any call: the tool only knows that they do nothing wrong in this test.

This looks good, but only because `vec`, `dynvec`, `dynstring` and `smallvec` are trusted here. Without their
signatures, reasons like these stop them, and releasing a pointer that was read from memory, as in `free(v->items)`. That is the first checker, which programs go through. The code of the
containers goes through the one for trusted functions, with the results above.

## Try it

With `clightgen`, whose license is [for non-commercial use](dependencies.md), and Canon-C in `$CANON_C`:

```bash
clightgen -fstruct-passing -I "$CANON_C" -I "$CANON_C/test" -o str_test.v "$CANON_C/test/util/str_test.c"
```

```bash
build/verown --guess str_test.v signatures/libc.sig signatures/string.sig signatures/stdio.sig signatures/stdarg.sig tests/canon-c/str.sig
```

[`str.c`](../tests/canon-c/str.c) is a smaller program that uses the same functions. It is already translated, and
part of the tests.
