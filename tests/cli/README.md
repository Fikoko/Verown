# Tests of the command-line tool

Run them with `make test`.

| File | |
|---|---|
| `run.sh` | Runs everything below |
| `syntax.c` | Uses as many constructs as possible. Rocq proves that the tool reads its Clight as Rocq does |
| `reasons.c` | One function for each reason to reject |
| `unfreed.c` | Functions that release everything, and functions that leak |
| `*.sig` | Signatures, some of them wrong on purpose |
| `verdicts.sh` | Runs the tool on the tests here and in `../canon-c`, and on invalid input |
| `verdicts.txt` | What it must print. After an intended change, copy `build/verdicts.txt` over it |

`syntax.v`, `reasons.v` and `unfreed.v` were generated with CompCert 3.18's `clightgen` for x86_64 Linux:

```bash
clightgen -fstruct-passing -fall -o syntax.v syntax.c
```

```bash
clightgen -fstruct-passing -o reasons.v reasons.c
```

```bash
clightgen -fstruct-passing -o unfreed.v unfreed.c
```
