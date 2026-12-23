# Verown

**Verown** (*ver*ified *own*ership) is a planned static analyzer for C. It will
check that code respects ownership: who must release a resource, who is only
borrowing it, and when it may no longer be used. The analyzer itself will be
proved correct, in the [Rocq](https://rocq-prover.org/) proof assistant.

> **Status: early research.** There is no tool to run yet, and nothing has been
> proved. This repository currently holds the design.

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

It will not check array bounds, null pointers, arithmetic, leaks or data races.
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

The theorem is about the Clight program and is only as good as the ownership
specification it is given. The translation from C to Clight stays trusted.
[The design](docs/milestone-1.md) explains these limits, and what does and does
not carry over to compiled code.

## Roadmap

- [x] Draft design and dependency review
- [ ] Define ownership state and violations in Rocq
- [ ] Checker for one small API
- [ ] Soundness proof for that API
- [ ] Optional integration with a first user,
      [Canon-C](https://github.com/eclipse-canon-c/Canon-C)
- [ ] Larger subset of C and more APIs

This is expected to take years, not months.

## Documents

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
