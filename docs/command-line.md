# The command-line tool

`verown` checks one C file against ownership signatures. It is the checker proved sound in
Rocq, extracted to OCaml, with a file reader and a printer around it.

## Build it

This needs Rocq, as for the proofs, and OCaml 4.14 or later (tested with 4.14.2).

```bash
make -j4 cli
```

The result is `build/verown`.

## Use it

First translate the C file with `clightgen`, from CompCert 3.17 or 3.18 for x86_64:

```bash
clightgen -fstruct-passing -o program.v program.c
```

Then check the result:

```bash
build/verown program.v signatures/libc.sig program.sig
```

`clightgen` is a separate program, which Verown neither contains nor runs. It is licensed for
**non-commercial use only**: see [dependencies](dependencies.md).

To try the tool without it, use a file that is already translated:

```bash
build/verown --entry bad_use_after_consume tests/canon-c/wrappers.v signatures/libc.sig tests/canon-c/canon-c.sig tests/canon-c/wrappers.sig
```

A rejection gives a reason and a statement:

```
rejected  bad_use_after_consume (entry point)
          `p` is used after it was released or given away
          at: return p->value;
```

Clight has no line numbers, so the statement is all there is to find the place. Names like
`t'1` are temporaries that `clightgen` added.

| Option | |
|---|---|
| `--entry NAME` | The function the program starts at. The default is `main` |
| `--functions-only` | Check the claims, for a file without an entry point |
| `--verbose` | Also list the functions that were not examined |

| Exit status | |
|---|---|
| 0 | Accepted |
| 1 | Rejected |
| 2 | The check could not be done, because of the options or the files |

## Signature files

One signature per line. `#` starts a comment.

```
trust malloc(untracked size) -> owned
trust free(drop p)

claim widget_new() -> owned
claim widget_name(borrow w) -> borrow w
claim widget_rename(move w, untracked name) -> move w
claim widget_free(drop w)
```

**`trust`** is for functions that cannot be checked, such as those of a library. The signature
is believed, so a wrong one makes the verdict worthless. The tool lists the ones it relied on.

**`claim`** is for functions in the file. Each is checked against its body. A wrong claim leads
to a rejection, never to a wrong acceptance.

| Parameter | The function |
|---|---|
| `borrow` | uses the resource, which stays with the caller |
| `move` | takes the resource |
| `drop` | takes the resource, to release it |
| `untracked` | gets something that is not a tracked resource, such as a number |
| `out` | writes its result through this pointer. Only with `trust` |

| Result | |
|---|---|
| nothing | no tracked resource |
| `-> owned` | a new resource, which the caller must release |
| `-> move p` | the resource of parameter `p`, given back or passed on |
| `-> borrow p` | a pointer that may be used while the resource of `p` lives and does not move |

Parameters need a name only if the result refers to them. The names need not be those in the
C code.

A function that returns a structure has one more parameter than in C, because CompCert makes
it write the result through a pointer. It comes first: `trust wrap(out, move p) -> move p`.

[`signatures/libc.sig`](../signatures/libc.sig) has `malloc`, `calloc` and `free`. Nothing is
trusted unless a file says so.

## What a verdict means

**Accepted** means that `report_sound`, in [`Tool.v`](../theories/Tool.v), applies: no
execution of the Clight program breaks the discipline, as far as the trusted signatures are
right. [The design](milestone-1.md) explains what that covers. In particular:

- Only **tracked pointers** are covered: those that come from a function whose signature says
  so, or from a claimed parameter that is not `untracked`. Freeing an `untracked` parameter
  twice is not noticed in the function. A caller that passes a tracked pointer there is
  rejected.
- Leaks, null pointers and array bounds are not checked.

`report_no_access` adds that no statement accesses the memory of a released resource, even
through a copy of the pointer that nobody tracked, and `report_live_not_released` that no function
releases a resource while the signatures say that it is live. This needs more from the functions marked
`trust`: they must not keep copies of tracked pointers, or hand back one that the signature does
not mention, or release anything but their `drop` parameters. The tool tries to [prove that from their bodies](milestone-1.md#trusted-bodies),
and says for which functions it could:

```
Trusted signatures: borrowed_Widget_from, ..., owned_Widget_wrap.
Proved to keep no copies of pointers and release only what their signatures say, if the next ones do: ...
Assumed to keep no copies of pointers and release only what their signatures say: abort, fflush, fprintf.
```

- The **assumed** functions have no body in the file: they are trusted, or called by trusted ones.
- Functions that **could not be proved** are listed with a statement, if one is to blame. That
  does not change the verdict, because `report_sound` does not need it. Look at them: either
  they break one of these rules, or their code is too complicated for this check.

Nothing else is assumed, says `report_no_access_assuming`.

That is about what trusted functions do to the rest of the program. The tool also looks at how
they use memory themselves:

```
Proved to access a resource only if it is given to them to use, and not after releasing it: borrowed_Widget_from, ...
```

`report_touches_only_live` says what this means. Here, too, functions that could not be proved are
listed with a statement, and the verdict stays the same. The list can contain functions that a
trusted function calls. A proved function can still be wrong in
[other ways](milestone-1.md#trusted-bodies): it could forget to release its `drop` parameter.

**Rejected** does not mean that the program is wrong. The checker handles a small part of C:
no `switch` or `goto`, no tracked pointers in global variables or on the heap, and none in a
local variable whose address is stored or passed to a function with a claim.

The entry point must be `int f(void)`, because CompCert gives no meaning to a program that
starts in any other way. The theorem would then hold for no reason, so the tool rejects it.

**`--functions-only` is weaker.** It says that each function fits its claim. The theorem is
about whole programs, and says nothing about functions on their own.

## What is trusted

| Part | |
|---|---|
| The checker | Proved sound in Rocq |
| Rocq's extraction to OCaml, and the OCaml compiler | Trusted |
| The reader of `clightgen` files, [`clight_file.ml`](../cli/clight_file.ml) | Trusted, and tested: see below |
| The reader of signature files, and the printer | Trusted |
| `clightgen`, and the C preprocessor | Trusted |
| Signatures marked `trust` | Trusted |
| That these functions keep no copies of tracked pointers, and release only what their signatures say | Proved for those that the tool says are proved, trusted for the others |
| That these functions do not access a resource after releasing it, or one not given to them to use | The same |

The reader accepts only what `clightgen` writes, and stops at anything else. The tests have
Rocq prove, for several files, that the tool and Rocq read the same program.

```bash
make test
```

To trust less, check the program inside Rocq, as
[`CheckFunctions.v`](../tests/canon-c/CheckFunctions.v) does. That needs neither the extraction
nor the readers.
