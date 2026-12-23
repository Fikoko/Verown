# Verown

Towards a verified ownership analyzer for C, written in Rocq on top of
CompCert's Clight semantics.

> **Status: early research. Nothing is implemented or proved yet.**
> This repository holds a design and a list of dependencies.

## Goal

Some C libraries state ownership in their signatures: this pointer is owned,
this one is borrowed, this call consumes its argument. A C compiler checks none
of it. Verown aims to be an analyzer that

- reads those statements and checks the code against them,
- is written in Rocq and extracted to OCaml, and
- comes with a machine-checked proof that no execution of an accepted program
  uses a resource after moving it, drops it twice, or uses a borrow after its
  owner is gone.

The first user is meant to be
[Canon-C](https://github.com/eclipse-canon-c/Canon-C), through an optional
integration. The analyzer itself should not depend on Canon-C.

## Non-goals

- **Full memory safety.** Bounds, null pointers, arithmetic and uninitialized
  reads are other tools' work.
- **Leak freedom**, at least at first.
- **Concurrency.** Clight's semantics is sequential.
- **Accepting all correct C.** The analyzer will reject programs it cannot follow.

## Documents

- [Milestone 1 design](docs/milestone-1.md): the theorem, what CompCert carries
  to compiled code, and the first API to check.
- [Dependencies and licenses](docs/dependencies.md): every CompCert file and tool
  involved, and its license.

## License

Verown's own files are under the [MIT License](LICENSE). CompCert and Flocq keep
their own licenses, listed in [dependencies](docs/dependencies.md).

Verown is an independent project. It is not affiliated with or endorsed by
Inria, AbsInt or the CompCert developers.
