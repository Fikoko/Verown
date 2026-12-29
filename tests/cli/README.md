# Tests of the command-line tool

Run them with `make test`.

| File | |
|---|---|
| `run.sh` | Runs everything below |
| `syntax.c` | Uses as many constructs as possible. Rocq proves that the tool reads its Clight as Rocq does |
| `reasons.c` | One function for each reason to reject |
| `reads.c` | What may be done with pointers that are read from memory. `verown --guess` finds the claims |
| `inner.c` | Pointers inside a tracked object, as in `node->next`: programs that walk a list, print a name or release too much, right and wrong |
| `into.c` | Things that are put into another object, and used after that: accepted while the object is there |
| `attempts.c` | Functions that take something only if they succeed, and what a program does with their result |
| `parts.c` | Functions that release a part of a list, and what a program may still use after that, right and wrong |
| `repeated.c` | Two `if`s with the same condition, right and wrong, and some that are not followed |
| `work.c` | A function for which the search for a claim is given up |
| `cases.c` | What an `if` or a second `switch` learns from a `switch` |
| `resizing.c` | Functions that call `realloc` themselves |
| `buffers.c` | Buffers that grow, kept in a local structure |
| `pushing.c`, `pushing.sig` | Functions that store new memory in a structure of their caller |
| `constants.c` | `if`s that compare a number with different constants, such as `n == 0` and `n == 1` |
| `saved.c` | The same with conditions that read a field, a global variable or `*p`, and what may change them in between |
| `nulls.c` | The same with conditions that ask whether a pointer in memory is `NULL` |
| `elements.c` | The same with conditions that read an element of an array |
| `same.c` | The same with conditions that compare two pointers, right and wrong, and what may be released in between |
| `stack.c` | A buffer that is a variable, or comes from `malloc` if it has to be larger, released with `if (p != buf) free(p)`, right and wrong |
| `strays.c` | `free` of what was never allocated: arrays, string literals, structures and pointers that were never set |
| `moved.c` | `free` of a pointer that is not at the start of what was allocated, and right programs that move pointers |
| `one-of.c` | functions that return one of several arguments, and `-> borrow p or q` |
| `readonly.c` | The same with calls of functions without a body in between, which may change the field or not |
| `counting.c` | `printf` with `%n`, which writes something |
| `late.c` | Variables that are `NULL` at first and get something in a loop |
| `ends.c` | `exit`, `abort` and `assert`, which do not return, and functions like `die` that always call them |
| `pointers.c` | Calls through function pointers |
| `paths.c` | Functions with far too many paths to check each one |
| `fields.c` | A vector that owns its memory through a field, used well and badly |
| `containers.c` | The code of a vector, right and wrong: which functions are proved to do what their signatures say |
| `growing.c` | The code of a vector that grows, right and wrong, and programs that use it |
| `lengths.c` | Functions that return or store the length of a vector, and some that use a pointer as a number |
| `copies.c` | Functions and programs that copy structures, with and without pointers in them, some of them too late |
| `detached.c` | A text that grows with a helper that hands out the old memory, so that the caller frees it, right and wrong |
| `renewing.c` | Functions that replace the memory of a vector: some release the old memory, some lose it, always or only in some runs |
| `extending.c` | Functions that append items from a pointer to a vector that may move, right and wrong, and programs that use them |
| `comparing.c` | Functions that compute with addresses, so that what they do depends on where the blocks are |
| `filling.c` | Functions that leave new memory in a structure, and some that keep another pointer to it, so that the proofs cannot follow it |
| `helpers.c` | Functions of a program that get a container from their caller, right and wrong, whose claims are checked |
| `addresses.c` | Programs that compute a number from an address and turn it back into a pointer, to align it or to mark it |
| `switches.c` | Functions with `switch`, right and wrong |
| `jumps.c` | `goto` |
| `setjmp.c` | `setjmp` and `longjmp`, right and wrong. `setjmp-loops.c` has the uses that are not supported |
| `variadic.c` | Functions with a variable number of arguments, and calls of them, right and wrong |
| `numbers.c` | `strtol` and its relatives, whose result `end` borrows from the text, and functions for the time, right and wrong |
| `printing.c` | Tracked pointers as arguments of `printf` and its relatives, right and wrong |
| `overlapping.c` | Appending a container to itself, right and wrong, with the signatures in `overlapping.sig` and `overlapping-claims.sig` |
| `inside.c` | A container that keeps its first elements in the structure itself, and functions like `memcpy` that return a pointer into a variable, used well and badly |
| `named.c` | Calls through pointers that have the type of `free`. `taken.v` is the same program, but it takes the address of `free` |
| `volatiles.c` | `volatile` variables and compiler builtins, used well and badly |
| `unfreed.c` | Functions that release everything, and functions that leak |
| `cleared.c` | Functions that never release what a signature calls new: in some of them nothing was allocated, the others leak |
| `emptied.c` | Containers that release their memory only if they are empty, when they are and when they are not, and texts of an unknown length |
| `running.c` | Functions that copy a structure and use both, which are only accepted because their run never calls `malloc` or `free`, and others where that does not help |
| `memory.c` | The same for functions that call `malloc` and `free`: right ones, and others with a mistake, such as a second `free`, a read after it, or memory that is lost if `realloc` fails |
| `texts.c` | Functions that allocate memory, or do not, because of what is in a string literal |
| `starting.c` | Structures that start with the pointer they own, where a null test or an init function shows that they own nothing, and others that only look like it |
| `numbered.c` | A vector that keeps its first elements in the structure itself: whether something leaks depends on how many it gets |
| `*.sig` | Signatures, some of them wrong on purpose |
| `verdicts.sh` | Runs the tool on the tests here and in `../canon-c`, and on invalid input |
| `verdicts.txt` | What it must print. After an intended change, copy `build/verdicts.txt` over it |

`syntax.v`, `reasons.v`, `cases.v`, `resizing.v`, `buffers.v`, `pushing.v`, `unfreed.v`, `cleared.v`, `starting.v`, `texts.v`, `emptied.v`, `running.v`, `memory.v`, `numbered.v`, `reads.v`, `pointers.v`, `paths.v`, `fields.v`, `containers.v`, `growing.v`, `lengths.v`, `copies.v`, `detached.v`, `renewing.v`, `extending.v`, `comparing.v`, `filling.v`, `helpers.v`, `addresses.v`, `switches.v`, `volatiles.v`, `jumps.v`, `setjmp.v`, `setjmp-loops.v`, `variadic.v`, `numbers.v`, `printing.v`, `overlapping.v`, `inside.v`, `attempts.v`, `parts.v`, `repeated.v`, `constants.v`, `work.v`, `saved.v`, `nulls.v`, `elements.v`, `same.v`, `stack.v`, `strays.v`, `moved.v`, `one-of.v`, `readonly.v`, `counting.v`, `named.v` and `taken.v` were generated with CompCert 3.18's `clightgen` for x86_64 Linux:

```bash
clightgen -fstruct-passing -fall -o syntax.v syntax.c
```

```bash
clightgen -fstruct-passing -o reasons.v reasons.c
```

```bash
clightgen -fstruct-passing -o unfreed.v unfreed.c
```

```bash
clightgen -fstruct-passing -o reads.v reads.c
```

```bash
clightgen -fstruct-passing -o pointers.v pointers.c
```

```bash
clightgen -fstruct-passing -o paths.v paths.c
```

```bash
clightgen -fstruct-passing -o cleared.v cleared.c
clightgen -fstruct-passing -o starting.v starting.c
clightgen -fstruct-passing -o texts.v texts.c
clightgen -fstruct-passing -o emptied.v emptied.c
clightgen -fstruct-passing -o running.v running.c
clightgen -fstruct-passing -o memory.v memory.c
clightgen -fstruct-passing -o numbered.v numbered.c
clightgen -fstruct-passing -o fields.v fields.c
clightgen -fstruct-passing -o containers.v containers.c
clightgen -fstruct-passing -o growing.v growing.c
clightgen -fstruct-passing -o lengths.v lengths.c
clightgen -fstruct-passing -o copies.v copies.c
clightgen -fstruct-passing -o detached.v detached.c
clightgen -fstruct-passing -o renewing.v renewing.c
clightgen -fstruct-passing -o extending.v extending.c
clightgen -fstruct-passing -o comparing.v comparing.c
clightgen -fstruct-passing -o filling.v filling.c
clightgen -fstruct-passing -o helpers.v helpers.c
clightgen -fstruct-passing -o pushing.v pushing.c
clightgen -fstruct-passing -o addresses.v addresses.c
clightgen -fstruct-passing -o switches.v switches.c
clightgen -fstruct-passing -o volatiles.v volatiles.c
clightgen -fstruct-passing -o jumps.v jumps.c
clightgen -fstruct-passing -o setjmp.v setjmp.c
clightgen -fstruct-passing -o setjmp-loops.v setjmp-loops.c
clightgen -fstruct-passing -o variadic.v variadic.c
clightgen -fstruct-passing -o numbers.v numbers.c
clightgen -fstruct-passing -o printing.v printing.c
clightgen -fstruct-passing -o overlapping.v overlapping.c
clightgen -fstruct-passing -o inside.v inside.c
clightgen -fstruct-passing -o named.v named.c
clightgen -fstruct-passing -DTAKEN -o taken.v named.c
```
