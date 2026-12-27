# Canon-C's ownership wrappers

| File | |
|---|---|
| `wrappers.c` | Small functions that use `DEFINE_OWNED` and `DEFINE_BORROWED` |
| `wrappers.v` | Clight generated from it. Do not edit; see `generate.sh` |
| `CheckWrappers.v` | The checker's verdicts, with signatures trusted for every function that is called |
| `CheckFunctions.v` | The same with only `malloc`, `free` and the wrappers trusted, and the other functions checked. Also proves that the accepted ones leak nothing, except one that does |
| `CheckBodies.v` | Proof that the wrappers keep no copies of pointers, release only what their signatures say, and access a resource only while they may |
| `CheckPromises.v` | Proof that the wrappers release, return or store the pointer as they promise |
| `CheckFreed.v` | Proof that programs that use the wrappers free everything that `malloc` returned, without trusting a signature |
| `CheckLoose.v` | Proof that a run goes on after a test of addresses like the one in Canon-C's `mem_copy`, whatever the answer is, and after a call with more arguments than the function's type lists |
| `overlap.c`, `overlap.v` | That test, written again for this file, and the Clight generated from it |
| `str.c`, `str.v` | Functions that use Canon-C's owned strings, from `util/str`, and the Clight generated from them. They have no claims: `verown --guess` finds them |
| `str.sig` | Signatures for the strings |
| `vec.sig`, `dynvec.sig`, `dynstring.sig`, `smallvec.sig` | Signatures for the containers, as Canon-C's own tests use them: see [`canon-c.md`](../../docs/canon-c.md) |
| `leaks.c`, `leaks.v` | Bad wrappers, that let pointers escape or misuse memory, which that check must reject, and the Clight generated from them. They use no code of Canon-C |
| `leaks.sig` | Signatures for them, to test the command-line tool |

`wrappers.v` and `str.v` were generated with CompCert 3.18's `clightgen` for x86_64 Linux, from
Canon-C commit `6b1a8d4ee119e9be0159fbd64df3ce4dbd543c35`. They say version 3.17
because the 3.18 release does.

They contain code translated from Canon-C's headers, which are:

> Copyright (c) 2026 Eclipse Canon-C contributors.
> SPDX-License-Identifier: MIT AND CC0-1.0

The MIT terms are the same as those in this repository's [LICENSE](../../LICENSE).
