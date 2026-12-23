# Dependencies and licenses

**Status:** the core uses the 52 CompCert and Flocq files listed in
[`scripts/compcert-files.txt`](../scripts/compcert-files.txt), and builds from those
alone. They are downloaded at build time, not copied into this repository.
`clightgen` is used to generate test files, and the optional part is not used yet.
License terms were read from CompCert v3.18's `LICENSE` file and file headers. This is an
engineering record, not legal advice.

Verown's own files are under the MIT License. That does not change the terms of
anything listed here.

CompCert as a whole is under the INRIA Non-Commercial License. Some files are
dual-licensed under the LGPL, version 2.1 or later. Verown's core must import only
those.

## Core: definitions, checker, Theorems A and B

| Files | License |
|---|---|
| `cfrontend/Clight.v`, `Cop.v`, `Ctypes.v` | LGPL 2.1+ or INRIA Non-Commercial |
| `common/`, `lib/` | LGPL 2.1+ or INRIA Non-Commercial |
| `Archi.v`, `Builtins1.v` for the target | LGPL 2.1+ or INRIA Non-Commercial |
| `export/Clightdefs.v`, `Ctypesdefs.v`, to load `clightgen` output | LGPL 2.1+ or INRIA Non-Commercial |
| Flocq (bundled in `flocq/`), needed by `lib/Floats.v` | **LGPL 3+** |
| Rocq 9.0 to 9.2, the range CompCert 3.18 accepts, and its standard library | To be recorded |

`scripts/fetch-compcert.sh` extracts only the listed files and stops if one has no
LGPL notice in its header. The target is x86_64. Flocq is version **3** or later, so the
core's dependencies are not all "2.1 or later".

## The command-line tool

`build/core.ml` is OCaml code that Rocq generates from Verown's checker **and** from the
CompCert and Flocq definitions it uses, all from the files above. `build/verown` therefore
contains code derived from LGPL files (Flocq's under version 3 or later), and none from
non-commercial ones. Both are built locally. Neither is in this repository, and no binary
should be published before the open question below is settled.

## Optional: results about compiled code

| Files | License |
|---|---|
| `driver/Compiler.v`, `driver/Complements.v` | INRIA Non-Commercial **only** |
| `cfrontend/SimplExpr.v`, `SimplLocals.v` | INRIA Non-Commercial **only** |
| The remaining compiler passes and their proofs | Mostly INRIA Non-Commercial only |

This belongs in a separate directory with its own build target. The core must
build without it.

## External tool: `clightgen`

`clightgen` turns C source into a Clight program in Rocq syntax. Its own sources in
`export/` are dual-licensed, but it calls `SimplExpr` and `SimplLocals`, which are
not. The built tool should therefore be treated as **non-commercial**: run as a
separate program, never shipped with Verown.

Verown uses it for research: to generate Clight from Canon-C code and small test
programs. The generated files are kept in `tests/`, so checking them does not
require `clightgen`.

**What AbsInt said.** Asked in December 2026 about running `clightgen` for this
research, publishing the generated files here, and running it in public CI, AbsInt
replied by email that it had the impression this use is fine under the INRIA
license. It pointed out that it is not INRIA and that this is not legal advice, and
offered a free AbsInt license should INRIA object. This is an informal opinion about
this project's own use. It does not cover anyone else's, and commercial users in
particular need their own license.

An analyzer usable commercially would need another route from C to Clight, or a
CompCert license from AbsInt.

## Installing CompCert

The full opam package, `coq-compcert`, installs the non-commercial files too.
Depending on it does not by itself keep the core within the LGPL files.

## Rules

1. Core files never import from the optional part.
2. No CompCert file is copied in without its header and an entry here.
3. Every new dependency is added here in the same commit.

## Open questions

- [ ] Confirmation from the CompCert developers of the LGPL reading above
- [ ] What the LGPL requires of someone who distributes `build/verown`
