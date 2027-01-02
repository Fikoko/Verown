# Verown

**Verown** (*ver*ified *own*ership) is a static analyzer for C, in development. It will
check that code respects ownership: who must release a resource, who is only
borrowing it, and when it may no longer be used. The analyzer itself will be
proved correct, in the [Rocq](https://rocq-prover.org/) proof assistant.

> **Status: early research.** There is a first checker, proved sound in Rocq, and a
> [command-line tool](docs/command-line.md) made from it. But it handles only a small part of C: functions,
> loops included, that keep tracked pointers in local variables. It accepts the 58 test programs of
> Canon-C that it was [tried on](docs/canon-c.md). Of the 19 programs of [cJSON](docs/cjson.md), a library that it was not developed with, it accepts 7.

## The problem

In C, ownership lives in comments and naming conventions. The compiler does not
check it, so mistakes like these compile:

```c
char *a = malloc(16);
if (a == NULL) return;

char *view = a;         /* view borrows from a */
queue_push(q, a);       /* ownership moves to the queue */
a[0] = 'x';             /* use after move: a no longer owns this */

queue_free(q);          /* the queue releases its elements */
putchar(view[0]);       /* use of a borrow after its owner is gone */
```

Rust rejects this kind of code at compile time. Verown aims to do the same for C
code that states its ownership rules.

## What it will check

| Error | Meaning |
|---|---|
| Use after move | Using a resource through a pointer that has given it away |
| Double drop | Releasing the same resource twice |
| Dead borrow | Using a borrowed pointer after its owner is gone |
| Wrong free | Releasing an array, a string literal or anything else that was never allocated, or a pointer that is not at the start of what was. Proved to find all of them for what a function stores in a container. For what functions return, the tool says for which ones this is proved |
| Leak | Never releasing a resource. This is reported, but not a reason to reject |

It will not check array bounds, null pointers, arithmetic or data races.
It is meant to be used alongside tools that do. It will also reject some correct
programs, when it cannot follow what they do.

## How it will work

```
C source ──clightgen──▶ Clight program ─┐
                                        ├─▶ Verown ─▶ accept / reject
ownership signatures ───────────────────┘
```

1. CompCert's `clightgen` tool translates the C code to **Clight**, a simplified
   form of C with a precise mathematical semantics.
2. A specification says what each function does with ownership: takes it, returns
   it, or borrows.
3. Verown checks the Clight program against that specification.

## What "verified" means here

Most analyzers ask you to trust that they have no bugs. Verown's goal is a
machine-checked theorem about the analyzer:

> If Verown accepts a program, no execution of that program uses a resource after
> moving it, drops it twice, or uses a borrow after its owner is gone.

The theorem is about the Clight program and is only as good as the part of the
ownership specification that it trusts. Signatures of primitives such as `free` are
trusted. For Canon-C's ownership wrappers, it is proved from their code that they keep no copies
of the pointers they get, release only what their signatures say, and do not access a resource
after releasing it, and that if they return, they have released, returned or stored the pointer as promised.
Signatures of other functions are checked against their bodies. The translation from C to Clight stays
trusted, and so do the parts of the command-line tool [around the checker](docs/command-line.md#what-is-trusted).
[The design](docs/milestone-1.md) explains these limits, and what does and does
not carry over to compiled code.

## Roadmap

- [x] Draft design and dependency review
- [x] Define ownership state and violations in Rocq
- [x] First checker, for loop-free code, with its soundness proof
- [x] Run it on Clight generated from uses of Canon-C's ownership wrappers
- [x] Loops, with inferred invariants
- [x] Functions checked one at a time against their signatures
- [x] Extraction to OCaml and a command-line tool
- [x] Proof that tracked pointers cannot escape the checker's view
- [x] Proof, from their code, that Canon-C's ownership wrappers keep no copies of pointers
- [x] Proof that they release only what their signatures say
- [x] Proof that they do not access a resource after releasing it
- [x] The same checks in the command-line tool, for any trusted function with a body
- [x] Leaks in checked functions, with a proof that none are missed if the trusted signatures are right
- [x] Proof that Canon-C's wrappers release, return and store what their signatures promise
- [x] Proof for whole programs, with no signature trusted, that `free` has taken back everything that `malloc` returned
- [x] Claims found by the tool, instead of written by hand
- [x] [A first run on real code](docs/canon-c.md): the tests of Canon-C
- [x] [A run on code that it was not developed with](docs/cjson.md): cJSON
- [x] Pointers inside a tracked object, as in `node->next`: they are borrowed from it
- [x] Using something after it was put into another object, as long as that object is there
- [x] The same if the function may fail, and then leaves it with its caller
- [x] Functions that release a part of an object: pointers found in it before that are not used any more
- [x] `exit` and `abort`, which do not return, and functions of the program that always end in one of them
- [x] Calls through function pointers
- [x] Programs that use containers, which own memory through a field
- [x] Proof that most of `vec`, a container that never moves its memory, handles the field correctly
- [x] The same for most of `dynvec`, a container that grows, if `realloc` does what is assumed about it
- [x] Proof that functions that move the memory of a container, such as `push`, use only live memory
- [x] Proof that functions that return or store a length never handle a pointer that way
- [x] The same for functions that copy structures, such as the elements of a vector
- [x] Programs that copy structures out of the memory they own, as in `p = v.items[0]`
- [x] Proof for all functions of `dynstring`, which hands its old memory to the caller to free it later
- [x] Proof that functions like `push` and `append` release the old memory of a container that they replace
- [x] The same for functions that append from a pointer, such as `dynvec_int_extend`
- [x] Proofs that cover code that compares pointers as numbers, which CompCert's semantics gives no meaning
- [x] Proofs that follow new memory that a function puts inside a structure, as constructors and `push` do
- [x] Proofs that cover code that turns a number that it computed from an address back into a pointer, as to align it
- [x] Checked claims, instead of trust, for functions that get a container from their caller and use it, such as one that calls `push` in a loop
- [x] The same for functions that append one container to another
- [x] Proof that no leak is missed in functions that get a container
- [x] `switch`, in checked and in trusted functions
- [x] `volatile` variables, and compiler builtins that compute with numbers
- [x] Calls through function pointers in programs that call functions like `free` by name only
- [x] `goto` to a later label, as for clean-up at the end of a function
- [x] `setjmp` outside of loops, and `longjmp` to it
- [x] Functions with a variable number of arguments, and proofs that cover what a program does after a call such as `printf("%d", x)`
- [x] Appending a container to itself, with a proof if the function copies before it releases the old memory
- [x] Functions that fail the check, but where a run on CompCert's memory proves that they never allocate or release anything
- [x] The same for functions that call `malloc` and `free`, with a proof that they use nothing after its release
- [x] Two `if`s with the same condition, which go the same way, also if they read a field or an element of an array, or ask whether it is `NULL`, with calls such as `printf` in between
- [x] `realloc` in any function, with both outcomes: new memory, or `NULL` and the old memory still there
- [x] Buffers that grow in a local structure, next to their length, as in `b.data = t; b.cap = cap;`
- [x] Checked claims, instead of trust, for a container's own functions, such as `buf_push(struct buffer *b, char c)` with `realloc`
- [ ] Optional integration with a first user,
      [Canon-C](https://github.com/eclipse-canon-c/Canon-C)
- [ ] Larger subset of C and more APIs

This is expected to take years, not months.

## The Rocq development

| File | Contents |
|---|---|
| [`Ownership.v`](theories/Ownership.v) | The discipline as a monitor on ownership events, with proofs that an accepted sequence has no use after move, double drop or dead borrow |
| [`Loose.v`](theories/Loose.v) | The runs that the theorems are about: those of CompCert's semantics, and those that go on after an operation on addresses that it gives no meaning, whatever the addresses are, after a call with more arguments than the function's type lists, or after the first assignment to a bit-field in new memory |
| [`Jumps.v`](theories/Jumps.v) | Replaces `goto`s before a program is checked, with the proof that this covers the runs of the program |
| [`Once.v`](theories/Once.v) | Says what `longjmp` does, and replaces it with returns and loops, with the same proof |
| [`Ends.v`](theories/Ends.v) | `exit` and `abort` do not return, nor do functions that always call them: a loop after each call, which covers all such runs |
| [`Switches.v`](theories/Switches.v) | Writes a `switch` as a chain of `if`s if a later condition can learn from it, with the same proof |
| [`Inlined.v`](theories/Inlined.v) | Small functions without a signature: writes their bodies into the functions that call them, with the proof that this covers the runs of the program |
| [`Rooms.v`](theories/Rooms.v) | A local structure that holds the address of its own array, or is cleared with `memset`: puts its pointers into variables of their own, with the proof that this covers the runs in which nothing else reaches the field |
| [`Failures.v`](theories/Failures.v) | Functions that leave a null pointer behind whenever they return 0: a check that is proved right for all their runs |
| [`Failed.v`](theories/Failed.v) | Writes that into the functions that call them, with the proof that this covers the runs of the program |
| [`Echoes.v`](theories/Echoes.v) | Writes into a function that `t` is null where a field is, if `t` was just stored there, with the proof that this covers the runs of the program |
| [`Stored.v`](theories/Stored.v) | Writes into a function which number is in a field, if a constant was just stored there or `memset` has cleared it, and what an answer about a buffer's address says, with the same proof |
| [`Resized.v`](theories/Resized.v) | `realloc` in functions of the program: writes both outcomes, new memory or `NULL` and nothing changed, with the proof that this covers its runs if `realloc` does one or the other |
| [`Outcomes.v`](theories/Outcomes.v) | Functions that take something only if they succeed, and conditions that are tested again: writes both ways into the program, with the proof that this covers its runs |
| [`Twins.v`](theories/Twins.v) | Functions that return one of several arguments: writes each possible result into the program where they are called, with the proof that this covers its runs |
| [`Fields.v`](theories/Fields.v) | Conditions that read a field or an element of an array twice: saves it in a variable, or only whether it is `NULL` if it is a pointer, and comparisons of two pointers, as long as nothing can have changed it, with the proof that this covers the runs of the program |
| [`Existing.v`](theories/Existing.v) | A program has no pointers to memory that it will only get later |
| [`Conditions.v`](theories/Conditions.v) | What one condition says about others |
| [`Copies.v`](theories/Copies.v) | Replaces `va_copy` with a call, with the same proof |
| [`Plain.v`](theories/Plain.v) | Rewrites a program before it is checked: accesses to `volatile` variables, and the types of functions that are only called by name. With the proof that this covers the runs of the program |
| [`ClightMonitor.v`](theories/ClightMonitor.v) | The monitor attached to Clight executions, proofs that it only observes them, and the statement of the soundness theorem |
| [`Simulation.v`](theories/Simulation.v) | Abstract ghost states, and the proof that what succeeds on them succeeds on the real ones |
| [`Invariant.v`](theories/Invariant.v) | Loop invariants: a check that is proved sound, and an unverified search |
| [`Contract.v`](theories/Contract.v) | What a function's signature means for the function and for its callers, and the proof that the two fit |
| [`Strays.v`](theories/Strays.v) | Looks for `free` of what was never allocated, such as an array, or of a pointer that was moved. Nothing is proved about this: it only rejects more |
| [`Checker.v`](theories/Checker.v) | The checker, and the proof that it is sound |
| [`Outline.v`](theories/Outline.v) | The steps of a run, looking only at the control flow |
| [`Stores.v`](theories/Stores.v) | What a function stores in a container, or returns as `owned`, can be released: a check, and the proof that it misses nothing |
| [`Inplace.v`](theories/Inplace.v) | Functions that store in a structure of their caller: checks them as if it, or each of its fields, was a local variable, and the proofs that this misses no violation and no leak |
| [`Numbers.v`](theories/Numbers.v) | Which bytes of a structure cannot belong to a pointer, and which expressions refer to them |
| [`Provenance.v`](theories/Provenance.v), [`Frames.v`](theories/Frames.v) | Where pointer values come from, and what is known about them in memory and in the running functions |
| [`Escape.v`](theories/Escape.v) | Proof that no pointer to a tracked resource escapes, so that no accepted program accesses the memory of a released one |
| [`Primitives.v`](theories/Primitives.v) | Proof that `malloc` and `free` meet the assumption that `Escape.v` makes |
| [`Runs.v`](theories/Runs.v), [`Bodies.v`](theories/Bodies.v) | A check of the bodies of trusted functions, and the proof that those it accepts keep no copies of tracked pointers and release only what their signatures say |
| [`Filling.v`](theories/Filling.v) | A check of the functions that leave new memory in a structure, and the proof that for those it accepts, nothing else points to it |
| [`Known.v`](theories/Known.v), [`Inside.v`](theories/Inside.v) | A second check of these bodies, that follows the order of statements, and the proof that those it accepts access a resource only if it is given to them to use, and not after releasing it |
| [`Direct.v`](theories/Direct.v) | Functions that only use memory that their arguments point to directly, and never follow a pointer that they read, with a proof. Such a function can get a part of a structure that is not ready yet |
| [`Promises.v`](theories/Promises.v) | A third check of these bodies, for what they must do, and the proof that those it accepts release, return or store the pointer they take, as promised |
| [`Reach.v`](theories/Reach.v) | Proof that a call does not change a variable whose address it was not given, or only to read |
| [`Untouched.v`](theories/Untouched.v) | Proof that a structure still has the pointer that a function left there, that some functions leave it empty, and that memory from `malloc` is not a variable. The leak check uses this |
| [`Exact.v`](theories/Exact.v) | Runs a function with the numbers in it, and the proof that if this run never calls `malloc`, no run does |
| [`Texts.v`](theories/Texts.v) | The same with the program's string literals in memory, and the proof that they stay there |
| [`Alive.v`](theories/Alive.v), [`Pools.v`](theories/Pools.v) | The check that such a run uses no memory after its release, and the proof that then no call of the function does. Which resources cannot come from a pool of the program |
| [`Heap.v`](theories/Heap.v) | The same through `malloc`, `realloc` and `free`, and the proof that if nothing is left at the end of every such run, a call of the function releases everything |
| [`Freed.v`](theories/Freed.v) | A check that follows memory instead of signatures, and the proof that when an accepted program returns, or a call of an accepted function, `free` has taken back everything that `malloc` returned |
| [`Updates.v`](theories/Updates.v), [`Renewals.v`](theories/Renewals.v) | A check of the functions that replace the memory of a structure, and the proof that those it accepts release the old memory or leave it in the structure |
| [`Trust.v`](theories/Trust.v) | Runs these checks for a whole program, and lists what is still assumed |
| [`Leaks.v`](theories/Leaks.v) | A separate check for resources that are never released, and the proof that an accepted program without a report has released everything when `main` returns |
| [`Tool.v`](theories/Tool.v) | What the command-line tool computes, including which reports of leaks are wrong, and the proof that its verdict is sound |
| [`cli/`](cli) | The extraction to OCaml, and the file readers and printer around the checker |
| [`Examples.v`](theories/Examples.v), [`CheckerExamples.v`](theories/CheckerExamples.v) | Small hand-written examples, for the monitor and for the checker |
| [`tests/canon-c/`](tests/canon-c) | C functions that use Canon-C's wrappers, the Clight generated from them, and the checker's verdict on each |
| [`Assumptions.v`](theories/Assumptions.v) | Prints the axioms the main theorems rely on |

To check it, install Rocq (tested with 9.1.1 and `rocq-stdlib` 9.2.0) and run the following. `clightgen` is not needed.

```bash
make -j4
```

The first run downloads the CompCert 3.18 files that define Clight. Only files with
an LGPL notice are used.

To build and test the command-line tool as well:

```bash
make -j4 cli
```

```bash
make test
```

## Documents

- [The command-line tool](docs/command-line.md): how to use it, the signature files, and
  what a verdict means
- [Milestone 1 design](docs/milestone-1.md): the theorems, the first API and the
  open questions
- [Dependencies and licenses](docs/dependencies.md): every planned CompCert file
  and tool, with its license

## Getting involved

Comments on the design are the most useful contribution now, especially from
people who know Rocq, CompCert or ownership type systems. Please
[open an issue](https://github.com/Fikoko/Verown/issues). The design lists its
[open questions](docs/milestone-1.md#6-open-questions).

## License

Verown's own files are under the [MIT License](LICENSE). CompCert and Flocq keep
their own licenses, listed in [dependencies](docs/dependencies.md). In particular,
`clightgen` relies on parts of CompCert that are licensed for non-commercial use
only.

Verown is an independent project. It is not affiliated with or endorsed by Inria,
AbsInt or the CompCert developers.
