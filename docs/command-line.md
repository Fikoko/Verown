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
| `--guess` | [Find claims](#guessed-claims) for the functions without a signature, and check them |
| `--no-leaks` | Also reject programs that may leak |
| `--verbose` | Also list the guessed claims, and the functions that were not examined |

| Exit status | |
|---|---|
| 0 | Accepted |
| 1 | Rejected, or a leak was found and `--no-leaks` was given |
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
| `overlap` | the same as `borrow`, also if the resource is one that the call releases: see [below](#appending-a-container-to-itself) |
| `prune` | the same as `borrow`, but it may release parts of the resource, or take them out: see [below](#releasing-a-part-of-an-object) |
| `move` | takes the resource |
| `drop` | takes the resource, to release it |
| `into p` | puts the resource into the one of parameter `p`: see [below](#putting-something-into-another-object) |
| `into p if result` | the same, but only if the function succeeds: see [below](#if-that-may-fail). For functions that return 0 then: `into p if not result` |
| `untracked` | gets something that is not a tracked resource, such as a number |
| `out` | writes its result through this pointer |
| `update` | gets the address of a variable, and may replace what the variable owns |
| `clear` | gets the address of a variable, releases what it owns and leaves nothing there |

| Result | |
|---|---|
| nothing | no tracked resource |
| `-> owned` | a new resource, which the caller must release |
| `-> move p` | the resource of parameter `p`, given back or passed on |
| `-> borrow p` | a pointer that may be used while the resource of `p` lives and does not move |
| `-> borrow p or q` | one of these arguments, or `NULL`. Only for claims: see [below](#returning-one-of-several-arguments) |

Parameters need a name only if the result refers to them. The names need not be those in the
C code.

A function that returns a structure has one more parameter than in C, because CompCert makes
it write the result through a pointer. It comes first: `trust wrap(out, move p) -> move p`.

### Putting something into another object

After `list_add(list, item)`, the item belongs to the list. With `move` or `drop`, `item` may not be used any more. But
in C, this is common, and correct as long as the list is there. Then the signature can say `into`:

```
trust list_add(borrow list, into list)
```

```c
list_add(l, n);
n->value = 2;       /* accepted: `n` is now borrowed from `l` */
list_free(l);
n->value = 3;       /* rejected */
```

- All variables that stood for the item are borrowed from the list then, not only the one in the call.
- Freeing the item, or putting it into something a second time, is rejected.
- If the list is not a tracked resource, the variables are not tracked any more either.
- The function always takes the item, as with `move`. If it may fail, see the next section.
- A pointer that was read from the item before the call, as in `next = n->next`, is not covered. Using it afterwards is rejected.
- If a function releases only a part of the list, such as one item, its signature has to say so: see [below](#releasing-a-part-of-an-object).
- Only trusted functions can have `into`, and only for one other parameter, without `drop`, `out`, `update` or `clear`. A function that you wrote around `list_add` has `drop` or `move` in its claim, so
  for its callers, the item is given away.

### If that may fail

Many functions leave the item with the caller if they fail, for example because there is no memory. Their result says which one it was:

```
trust list_add(borrow list, into list if result)
trust list_put(borrow list, into list if not result)
```

The first one returns `true`, or another number that is not 0, if it has taken the item. The second one returns 0 then.

```c
if (!list_add(l, n)) { free(n); return -1; }    /* accepted, and needed: without `free(n)` this is a leak */
n->value = 2;                                   /* accepted: `n` is borrowed from `l` here */
```

Both ways are always checked. So if the program does not look at the result, the tool reports a leak, or rejects a `free(n)`.

- The result may be tested later, and more than once: `ok = list_add(l, n); ...; if (!ok) free(n);`. So may a variable that is computed from it with `!`, `-`, casts and comparisons with 0, or
  that is set to a constant on each way, as in `if (list_add(l, n)) rc = 0; else rc = -1;`. This also works with `goto fail`.
- What is known about the result is forgotten when a loop or a `switch` sets one of these variables. Of the result itself, only whether something is 0 is known, not its sign: for `list_put`, `if (rc < 0) free(n);` does not
  cover a result of `1`, and a leak is reported. This is also so for a function that never returns `1`. `if (rc < 0 || rc > 0) free(n);` covers all results that are not 0.
- The function has to return `int`, `bool` or an enumeration, and must be called by its name. The list and the items have to be variables, or `&v` of a local variable. `list_add(w->list, n)` is
  rejected: with `struct list *l = w->list;` before it, it is accepted.
- If a function has more than one item, it takes all or none.
- The code after such a call is checked twice, up to the last statement that depends on the result. This goes up to eight levels deep, and after that the tool forgets.
- That the function does what its signature says is trusted. The tool lists it: `list_add, to release argument 2 if it succeeds`.
- A function that you write around `list_add`, and that gives the item back if it fails, cannot have such a claim. It can be trusted, or free the item itself if `list_add` fails.

[`attempts.c`](../tests/cli/attempts.c) has examples. How this works is [described here](milestone-1.md#functions-that-may-fail-to-take-something).

### Repeated conditions

Often the same condition decides twice whether something is there:

```c
char *p;
if (n > 5) p = malloc(10);
...
if (n > 5) free(p);
```

The tool follows that both `if`s go the same way. No signature is needed for this, and it is proved, like the rest of the check.

- The second condition may also be the opposite, as `n <= 5` here, or a part of the first one, as `a` in `if (a && b)`. For `int`, `bool`, `char`, `short` and enumerations, it can contain any calculation with
  local variables and constants.
- A variable may remember the condition: `int have = 0; if (n > 5) { p = malloc(10); have = 1; } ... if (have) free(p);`, or `int saved = on;`.
- What is known about a variable is forgotten when it is set. A loop or a `switch` in between is no problem, unless something in it sets the variable.
- This includes `long` and `size_t`, as in `if (len < cap)` or `if (len + 1 > cap)`. The tool compares what is written: `if (len + 1 > cap)` and `if (len >= cap)` are two conditions to it. They are
  not the same if `len + 1` is too large for a `size_t`.
- For numbers without a sign, `n > 0` is the same as `n != 0`.
- For pointers, the tool follows whether they are `NULL`, as in `if (s)` or `if (s != NULL)`, and [comparisons of two pointers](#comparing-two-pointers), such as `if (p == q)`.
- Comparisons with constants are followed as numbers: after `if (n == 0)`, the tool knows that `n == 1` is false, and after `if (n > 5)` that `n > 4` and `n != 2` are true. This is for `==`, `!=`, `<`, `>`, `<=` and `>=`, for
  enumerations, for a field such as `s->state`, and for a variable that was set to a constant, as in `rc = 7;`. The constant can be written in any way, such as `100 + 27`, but it has to be on the right side.
  `(unsigned) n > 5` says nothing about `n > 5`, because these are two different calculations. [`constants.c`](../tests/cli/constants.c) has examples.
- A `switch` counts as conditions, too. In `case 2:` of `switch (state)`, the tool knows that `state == 2`, and in `default:` that it is none of the others. So this is right:

  ```c
  switch (state) {
    case 1: p = malloc(10); break;
    case 2: work(); break;
    default: return;
  }
  ...
  if (state == 1) free(p);      /* or another `switch (state)` */
  ```

  This also works if each case sets a variable that is tested later, as `owned = 1;`, and if a case goes on with the next one. It does not work if there is a label in the `switch`, if so many cases go on with the next one that the
  code would get more than about four times as large, or for a case with more than eight `if`s in a row that have a `break` in only some ways. Then a later `if` learns nothing from this `switch`. [`cases.c`](../tests/cli/cases.c) has examples.
- Other conclusions from one condition to a different one are not followed, such as from `a < b` and `b < c` to `a < c`.
- The code between the two `if`s is checked twice. This goes up to eight levels deep, or less if the function would get very large (20,000 statements), and after that the tool forgets. A `switch` with 3 cases counts as two levels, and one with 15 as four. Then a function may be rejected although it is right, or a leak reported that is not there.

A structure can also say in a field whether it owns its memory. The tool remembers constants that are assigned to such a field, so this is right:

```c
h.owns = 0;
if (n > 2) { h.data = malloc(4); h.owns = 1; }
...
if (h.owns) free(h.data);
```

This also works for more than two states, for a field that says which member of the structure is used, as in `v.kind = TEXT; ... switch (v.kind) { case TEXT: free(v.text); }`, for a field of an inner structure, `h.in.owns`,
for `s->owns`, where `s` is a variable, for global variables, and for bit-fields. There, the tool knows what is left of the constant: after `h.owns = 2` for `unsigned owns : 1`, `h.owns` is 0, and
after `h.owns = 1` for `int owns : 1`, it is -1. It does not work for elements of arrays. If a function with a signature sets the field from an argument, as in `set(&h, 1)`, a leak can be reported that is not there. [`owner_flags.c`](../tests/cli/owner_flags.c) and [`bit_flags.c`](../tests/cli/bit_flags.c) have examples.

The field may be read into a variable first, as in `t = h.owns; if (t) free(h.data);` or `switch (t)`, and a small function may do this: `if (is_owned(&h)) free(h.data);`. Give `is_owned` no signature, so that the tool reads
its body: see [small functions without a signature](#small-functions-without-a-signature). This also works for pointers, as in `int has = h.data != NULL;`. [`read_flags.c`](../tests/cli/read_flags.c) has examples.

The function that releases the memory often tests the field itself:

```c
static void drop(struct view *v) { if (v->owns) free(v->data); v->data = 0; v->owns = 0; }
```

No signature says this, because only the caller knows what `v->owns` is. So give `drop` no signature: see [small functions without a signature](#small-functions-without-a-signature).

Conditions can also read from memory: `if (s->ready)`, `if (list->len > 0)`, `if (s->name != NULL)`, `if (a[i])`, `if (*flag)`, or `if (on)` for a global variable. Then the question is what may change them in between:

- These change nothing: assignments to other fields of `s` and to other global variables, `malloc`, `free`, and functions of the program that only write to their own variables and to memory that they
  have got from `malloc` themselves.
- Functions without a body change nothing if their signature ends with [`readonly`](#functions-that-change-nothing), such as `printf` and `strlen`.
- Writing to memory that the function has got from `malloc` after the first condition is no problem either.
- Anything else may change the field: an assignment through another pointer, such as `*q = 1`, and a call of any other function.
- If the field is a pointer, the tool follows whether it is `NULL`, as for local variables: `if (s->name)`, `if (!s->name)` and `if (s->name == NULL)`. `if (s->next == t)` compares two pointers: see below.
- For an element of an array, as in `if (a[i])`, the index can be any calculation, also with a `size_t` or a field: `a[i + 1]`, `s->flags[s->n - 1]`. Setting `a` or `i` in between makes it a different
  element, and an assignment to any element, such as `a[j] = 0`, may change this one. For an array of structures, `a[i].name = NULL` does not change `a[i].ready` if `a` is a
  variable. If it is a field, as in `b->items[i].name = NULL`, the tool forgets, because this could change `b->items` itself.
- An assignment through a pointer in the same structure counts, too, as `h.data[0] = 1`: the tool does not know that `h.data` does not point to `h.owns`. After it, the tool has forgotten what is in `h.owns`.
- The proofs say less about bit-fields that are set one by one: see [the limits](milestone-1.md#bit-fields-in-new-memory).
- Setting a bit-field does not change the others next to it, if they are declared with types of the same size, as in `unsigned owns : 1; unsigned dirty : 1;`. If not, they count as changed if they can be in the same bytes.
  Members of a union always count as changed.
- If a condition is asked once in a loop and once after it, the tool does not follow that they agree.

#### Comparing two pointers

`if (p == q)` twice is followed, too, and so are `!=`, `<`, `>=`, `>` and `<=`. The pointers can be local variables, arrays, fields or elements: `if (p != buf)`, `if (s->first == s->last)`, `if (at < end)`. `if (p != q)` is the opposite of
`if (p == q)`, and `if (at >= end)` that of `if (at < end)`.

What such a comparison says could change if memory is released in between. In C, a pointer to released memory has no value that could be compared, and in the [runs](milestone-1.md#addresses) that the proofs are about, the answer can be another one then. So the tool forgets it:

- at each `free`, and at each call of a function of the program, because it does not look whether this function releases something;
- but not at `malloc`, and not at functions whose signature ends with `readonly`, such as `printf`.

Otherwise the rules are those above. `if (q == p)` is another condition than `if (p == q)`. If something is released in between, save the answer: `int same = p == q;`, and then `if (same)` twice.

#### If something may have changed

If the field may have changed, copy it before the first `if`: `int ready = s->ready;` or `char *name = s->name;`. A variable is always followed.

[`repeated.c`](../tests/cli/repeated.c), [`saved.c`](../tests/cli/saved.c), [`nulls.c`](../tests/cli/nulls.c), [`elements.c`](../tests/cli/elements.c) and [`same.c`](../tests/cli/same.c) have examples. How this works is [described here](milestone-1.md#conditions-that-are-tested-again).

### Functions that change nothing

A function without a body could change everything. If it does not, its signature can say `readonly` at the end:

```
trust strlen(borrow) readonly
trust strchr(borrow s, untracked) -> borrow s readonly
trust log_message(borrow) readonly
```

The files in [`signatures`](../signatures) already say this for `printf`, `puts`, `strlen`, `strcmp`, `isdigit` and others. It is only used for [conditions that are repeated](#repeated-conditions), and for functions that
[return one of several arguments](#returning-one-of-several-arguments).

- It means that the function changes nothing that the program can read, not even global variables. It may print, write to files, and return new memory. It must not call a function of the program that changes something.
- **It is trusted**, like the rest of the signature. If it was needed, the tool says so: `Assumed to change nothing that the program can read: printf.`
- For functions with a body in the file, it is not needed: the tool finds out itself, and `readonly` has no effect.
- `printf` and `fprintf` write something if the format has `%n`. If a call in the file may do this, `readonly` does not count for the function, and the tool says so. For formats that are not literals, it only looks for arguments
  that point to numbers.
- Two things are not noticed, because C hides them: files that write to memory of the program (`setvbuf`, `fmemopen`, `open_memstream`), and `errno`, if the program reads it twice through the same pointer. Do not use `readonly` for functions that
  can change such memory, if the program has conditions about it.
- `snprintf`, `memcpy`, `strcpy`, `scanf` and `fgets` write to their arguments, so they are not `readonly`. Neither are `vprintf` and its relatives, because the tool does not see their format.

[`readonly.c`](../tests/cli/readonly.c) and [`counting.c`](../tests/cli/counting.c) have examples.

### Returning one of several arguments

```c
char *longer(char *p, char *q) { return strlen(p) > strlen(q) ? p : q; }

char *c = longer(a, b);
free(a);
char x = c[0];       /* rejected: `c` may be `a` */
free(b);
```

The claim for such a function is `claim longer(borrow p, borrow q) -> borrow p or q`, and `--guess` finds it. The tool then checks the caller once for each argument that the function can return.

- The function must change nothing. It may read memory, use loops, and call functions without a body that are [`readonly`](#functions-that-change-nothing), but no functions with a body.
- It must return the argument itself, or `NULL`: `return p + 1;` does not count. Everything that it returns has to be a parameter, or a variable that is only set to parameters and `NULL`.
- If the function first asks something about its parameters, the tool uses this. `either(char *p, char *other) { return p ? p : other; }` returns `other` only if `p` is `NULL`. So this is accepted:

  ```c
  char *a = malloc(4);
  if (!a) return 1;
  char *c = either(a, "none");
  free(c);             /* `c` is `a` */
  ```

  This works for `if (p)`, `if (!p)`, comparisons with `NULL` or `0`, and comparisons of numbers, such as `n > 1`, if there are at most three of them in a row. Constant arguments count as well: `pick(1, a, b)`.
- For other conditions, such as `strlen(p) > strlen(q)`, `p->key < q->key` or `a && b`, the tool does not know which argument it is, and looks at all of them. This can cause a wrong report.
- What the caller learns from comparing the result, as in `if (c == a)`, is not used.
- The function has to be called by its name. For calls through a pointer, the tool needs another claim. The same goes for a call with an argument such as `!x` or `p == q` in place of one that can be returned.
- For a function without a body, use `borrow p`, if it is always the same one. `trust f(borrow p, borrow q) -> borrow p or q` is an error.

[`one-of.c`](../tests/cli/one-of.c) has examples. How this works is [described here](milestone-1.md#functions-that-return-one-of-several-arguments).

### Releasing a part of an object

After `list_remove(list, 1)`, the list is still there, but one of its items is not. Pointers to this item are dead. `prune` says so:

```
trust list_find(borrow list, untracked) -> borrow list
trust list_remove(prune list, untracked)
trust list_detach(prune list, borrow) -> owned
```

```c
struct item *n = list_find(l, 1);
list_remove(l, 1);
n->value = 2;                   /* rejected: `n` may point to a part that an earlier call has released */
n = list_find(l, 2);
n->value = 2;                   /* accepted */
```

- The tool does not know which part it was. So **all** pointers that were borrowed from the list before are dead then, also those to other items. This rejects some correct programs. Finding the
  item again, as above, helps.
- The owner of the list stays good, and so does the argument itself: after `item_rename(prune n, borrow)`, `n` may still be used, but nothing else that was found in the same list.
- Another argument of the call may be the part, as in `list_detach(l, n)`. It is used first.
- The result may be borrowed from the argument, and something may go into it: `trust list_replace(prune list, untracked, into list)`.
- **Without `prune`, the tool does not notice the mistake.** With `borrow`, a signature says that nothing is released.
- A function that you write around `list_remove` needs `prune` in its claim, too. With `borrow`, it is rejected. `--guess` finds this. Its callers must give it something that they own, or got as
  `prune`, and not another pointer to the same thing in the same call.

[`parts.c`](../tests/cli/parts.c) has examples. How this works is [described here](milestone-1.md#functions-that-release-a-part).

### Buffers in a local structure

A buffer that grows is often kept in a structure with its length. The tool follows this if the structure is a local variable:

```c
struct buffer { char *data; size_t len, cap; };

struct buffer b = { NULL, 0, 0 };
for (int i = 0; i < n; i++) {
    if (b.len == b.cap) {
        size_t cap = b.cap ? 2 * b.cap : 8;
        char *t = realloc(b.data, cap);
        if (!t) { free(b.data); return 1; }   /* without free, this is a leak */
        b.data = t;
        b.cap = cap;
    }
    b.data[b.len++] = 'x';
}
free(b.data);
```

- The structure must have **only one pointer**, and otherwise numbers. It can be inside another structure. Then `b.data = t` replaces what `b` owned, as
  an assignment to a variable does. If the old buffer still has to be released, this is reported as a leak.
- With two pointers, `b.data = t` is rejected if `b` has held a pointer to something else before: the other pointer may still point there.
  The same holds if there is a union, a bit-field or an array of pointers in the structure.
- The number fields say nothing about ownership. So `b.len` can be used after `free(b.data)`.
- `if (!b.data) return 1;` after `b.data = malloc(n);` is understood, wherever `data` is in the structure. This needs `b` to be a local variable
  whose address is only used to read, to write and in calls.

[`buffers.c`](../tests/cli/buffers.c) has examples, right and wrong. A structure that is reached through a pointer needs functions with signatures, as described next. The tool can [check these, too](#functions-that-change-the-container-themselves).

### Structures that own memory

A structure such as `struct { int *items; size_t len, cap; }` can own memory through a field. For the checker, the
variable owns it as a whole. The functions that change it say what they do:

```
trust vec_init(out) -> owned
trust vec_push(update v, untracked)
trust vec_at(borrow v, untracked) -> borrow v
trust vec_free(clear v)
```

- After an `update`, pointers that were borrowed before are not good any more, because `vec_push` may have moved the
  items. Using one is reported, as is freeing or changing a copy of the structure.
- After a `clear`, the variable is empty. It may be read, cleared again, or filled again.
- An empty structure counts as owned as well, so `vec_init` has `-> owned`. A vector that is never freed is reported
  as a leak, unless the tool [can prove](#wrong-reports) that it is always empty. Without `-> owned`, a vector that is filled in a loop is rejected.
- The argument must be the address of a local variable, such as `&v`, or `NULL`. It can also be a structure inside a variable, as in
  `vec_push(&d.items, x)`, if the whole variable has no other pointers, and the structure is not in a union. Then `d` stands for what `d.items` owns. A function that gets a `vec *` from
  its caller can pass it on: see [below](#functions-that-get-a-container), also only a structure
  inside, as in `vec_push(&d->items, x)`.
- An `update` cannot be given a pointer into the same structure, as in `vec_extend(&v, v.items, v.len)`, even if the
  function allows this.

These functions are trusted, and the tool tries to [prove that they handle the field correctly](#what-a-verdict-means). It can do
that for `vec_free`, `vec_at` and `vec_push`, for example. For a function with `update`, it proves that the variable holds
new memory afterwards, or memory that it held before, or that of another `drop` argument, and that the function kept no
other copy. The limits:

- Whether the function releases what it replaces is [proved separately](#updates), if the structure has one pointer, which can be in a structure inside,
  and otherwise only numbers. The tool lists the functions for which it is assumed.
- After an `update`, `report_no_access` and `report_live_not_released` cover the memory that the
  variable holds only if the function is [proved to leave no other pointer to it](#new-memory-in-structures).
- The function may leave the release of the old memory to its own caller, as in `if (!grow(v, n, &old)) return 0; ... free(old);`.
  But `old` must be a local variable, whose address is passed, and `grow` must not leave the old pointer in `v`.
- A function that uses the items after a call that may have moved them, as `vec_push` does, can be proved to use only
  live memory, also if it does so several times, as in `push(v, x) && push(v, y)` or in a loop.
- In `vec_extend(v, src, n)`, the function may use `src` after the items have moved. The first checker rejects a program that
  passes a pointer to the old items there, so the proof takes for granted that it is not one. This needs the `update` to come
  before the `borrow` in the list of parameters.

#### Elements inside the structure

Some containers keep their first elements in the structure itself, such as `struct { int *data; size_t len, cap; int inside; int room[4]; }`. A function that returns
`s->inside ? s->room : s->data` then returns a pointer into what the structure owns, or into the caller's variable. The signature is the usual one:

```
trust small_data(borrow s) -> borrow s
```

- The pointer is good until the next `update` or `clear`, in both cases. Using it later is reported.
- To copy the structure counts as handing over what it owns, even if the elements are inside. So changing the copy and then using the original is
  rejected.
- A tracked pointer cannot be stored through such a pointer.

The tool finds out by itself which functions may do this. It assumes it of functions without a body, such as `memcpy` and `strchr`, and of those that it cannot
prove not to. The proofs about memory do not follow variables that such a result may point into:

```
The proofs do not follow what these variables hold, because a trusted function may return a pointer into them: `s` in ok_elements.
          That it is never accessed after its release relies on the signatures.
```

The verdict does not depend on this: a use after a release, or a second one, is still rejected according to the signatures. But the theorems
that start from memory, such as `report_no_access`, say nothing about the memory that `s` owns.

#### Appending a container to itself

A call such as `vec_extend(&v, v.items, v.len)` is rejected if the parameter is `borrow`: the call may release the old items, and also uses them. Some functions
allow it. Then the signature can say `overlap`:

```
trust text_add(update t, overlap, untracked)
```

The argument must be live when the call begins. After the call, a pointer into the old memory is dead, as usual. Since it is easy to get such a function wrong, the tool tries to
prove that it uses the argument only while it is live, for these calls, too:

- A function that copies first and then releases the old memory can be proved.
- If one releases first, the tool says so, with the statement that uses the argument:
  ```
  Not proved, and so assumed: that this also holds for calls of these functions where an `overlap` argument points into what they release:
            text_add_late, because of: memcpy(bigger + t->len, more, n);
  ```
  **Look at these.** Either the function has a mistake, or it does something that the tool does not understand, such as finding the
  data again in the new memory. As with other trusted functions, the verdict stays the same. For all other calls of the function, the proof holds.
- A `claim` can have `overlap` next to `update` or `clear`. It is rejected if this cannot be proved.
- `borrow` is still the better choice for a function that does not allow such calls: then they are rejected.

#### Functions that get a container

The functions above are the container's own. Those of your program that only use them need no trust:

```c
bool fill(vec *v, int n) {
  for (int i = 0; i < n; i++) if (!vec_push(v, i)) return false;
  return true;
}
```

```
claim fill(update v, untracked)
claim sum(borrow v)
```

Such a claim counts only if everything that would otherwise be [assumed of a trusted function](#what-a-verdict-means) is proved for it, and if
the function also handles its own resources correctly, such as a buffer that it allocates for itself. If one of these fails, the claim
is **rejected**, with the reason. So nothing is added to trust, except what the proofs already take for granted: the signatures of
functions without a body, and that no other argument points to a variable that is updated.

- `claim` with `out`, `update` or `clear` is always checked this way. One with `borrow` is if the function is called with the
  address of a container, as in `sum(&v)`.
- `containers_proved` says that such functions are in none of the lists of assumptions. `check_own_sound` says that in every call, the
  monitor finds no violation with the resources that the function does not get from its caller. This second part is about the monitor's
  rules, as `report_sound` is, not about memory.
- Leaks of the function's own resources are looked for and reported, with a [proof](#leaks) that none are missed.
- A function can also store new memory in the container itself: see [the next section](#functions-that-change-the-container-themselves).
- `claim append(update to, borrow from)` may read `from` during and after the updates of `to`, as in `push(to, from->data[i])` in a loop, also through a pointer
  that it read before, as in `const int *d = from->data;`. This is safe because a call such as `append(&v, &v)` is rejected. The `update` must come
  before the `borrow` in the list of parameters, or else this cannot be proved.

#### Functions that change the container themselves

The container's own functions often need no trust, either:

```c
struct buffer { char *data; size_t len, cap; };

int buf_push(struct buffer *b, char c) {
  if (b->len == b->cap) {
    size_t cap = b->cap ? 2 * b->cap : 8;
    char *t = realloc(b->data, cap);
    if (!t) return 0;
    b->data = t;
    b->cap = cap;
  }
  b->data[b->len++] = c;
  return 1;
}
```

```
claim buf_init(out b) -> owned
claim buf_push(update b, untracked)
claim buf_free(clear b)
```

With `--guess`, the tool finds these claims itself. If it finds none, write one down: then it says what is wrong.

- What the function does with its caller's memory is proved as above: it uses only live memory, keeps no other copy, and releases what it replaces.
- To check what it does with its own memory, the tool reads the function as if `*b` was a local variable `b`, so that `b->data = t` is `b.data = t`, as in [buffers](#buffers-in-a-local-structure).
  At each `return`, what `b.data` holds must not have been released. `check_in_place_sound` says that a monitor that watches any call of the function in this way finds no violation.
- If the claim gives something back, as `update` or `out … -> owned` do, what is stored must be something that the caller can release. `containers_no_strays` says that no other pointer is missed: every pointer that the function assigns to memory
  is `NULL`, or was given to it to be released, or was in the container before, or was returned by a function whose signature or claim says that the result is to be released. A string literal, `t + n`, `strchr(t, c)` or `p->name` is rejected.
  So is a right pointer if this cannot be proved. It may [go through a local structure](#releasing-what-was-never-allocated) first. The theorem is about assignments, also through other pointers, but not about what a function like `memcpy` copies, or what is assigned as a number.
  It relies on what the claims of your other functions say. The tool also says for which of these it is [proved](#releasing-what-was-never-allocated) that they return no wrong pointer as `owned`.
- Leaks inside the function are found, too. `place_no_leaks` says that none is missed: when a call returns, everything that a trusted function returned to it as new,
  and what the container held, if the claim is `clear` and it was a pointer, has been released, or given to a trusted function that keeps it, or is in the container. The last is only allowed if the claim has `-> owned`. This has the same assumptions as
  [for other functions](#leaks), for example that a trusted function which promises to return its argument does not return `NULL` instead.
- This includes what other functions put into the container: `buf_fill(b, n); buf_fill(b, n);` loses the memory of the first call, and is reported (see [`fill_twice.c`](../tests/cli/fill_twice.c)). The same holds for a `char **`
  (see [`str_twice.c`](../tests/cli/str_twice.c)). If the tool cannot read `*b` as a variable, it cannot check this. Then it says so: `No leaks: …, unless one of these loses what another function left in its caller's variable, which is not checked: …`.
- If the claim is `update`, then what the container held is not part of this search. Another proof is about that: when a call returns, every pointer that the container held is still there, or `free` has taken back its memory. A function without this proof
  is rejected: "it could not be proved to release, return or store what its claim says". The proof follows the memory, so the old pointer can be copied first, as in `old = b->data; free(old); b->data = t;`, and `if (!b->data) b->data = malloc(8);` is fine, too
  (see [`replaced_old.c`](../tests/cli/replaced_old.c)). The function may also store the new pointer first,
  as in `b->data = t; free(old);` (see [`store_first.c`](../tests/cli/store_first.c)). It can also put the old pointer back when `malloc` fails, as in
  `if (!b->data) { b->data = old; return 0; }` (see [`put_back.c`](../tests/cli/put_back.c)). The test of the field has to come directly after the assignment, or after other such tests.
  A loop may do this in each round, and release what it stored in the round before (see [`replace_loops.c`](../tests/cli/replace_loops.c)). It may also do so in some rounds only,
  for example if `malloc` did not fail, or in a loop inside another one (see [`some_rounds.c`](../tests/cli/some_rounds.c)).
  All this also works for a `char **s`, with `*s` in place of `b->data` (see [`pointer_params.c`](../tests/cli/pointer_params.c)).
  A function with `out` can do this, too, but it has to store something first, on every path: `*s = 0; while (n > 0) { old = *s; *s = malloc(8); free(old); n--; }` is accepted, and without `*s = 0` it is rejected, because `old` could be anything in the first round
  (see [`make_loops.c`](../tests/cli/make_loops.c)). This only works if the function gets no other pointer that it could store there.
  A caller can pass the address of a variable, `&t`, or that of a field, as in `text_set(&b->data)` (see [`field_addresses.c`](../tests/cli/field_addresses.c)). The rest of that structure must have only numbers.
  A function with a `char **s` can only store a pointer that it gets from its caller, or a new one, in `*s` itself, not in `s[1]`: this could be a number in the structure.
- The variable must be set before such a call: `char *t; text_set(&t);` and `struct buffer b; buf_set(&b, n);` are rejected, because the function releases whatever is there. See [below](#releasing-what-was-never-allocated).
- When the function returns, the container must not have a pointer to released memory: after `free(b->data);`, something else has to be stored there, or `NULL`. The same holds for a `char **` parameter, and for structures inside structures
  (see [`left_behind.c`](../tests/cli/left_behind.c)).
- The structure must have one pointer, and otherwise only numbers. For more, see [below](#structures-with-several-pointers). The pointer can be anywhere in it, also in a structure inside, as in `free(d->body.data); d->body.data = malloc(n + 1);`. The function may give the structure inside to another function that updates or clears it, as in `buf_set(&d->body, n);`, if `d` is its own parameter. This works through several levels, too. It may also clear the structure and then fill or update it again, as in `buf_clear(&d->body); buf_set(&d->body, n);` (see [`clear_then_set.c`](../tests/cli/clear_then_set.c)). A function with `clear` may also update the structure first, or on some paths only, as in `if (n > 0) buf_set(b, n); buf_clear(b);` (see [`set_then_clear.c`](../tests/cli/set_then_clear.c)). It may not change `b` itself, and may not store or release anything through a copy of `b`, as in `c = b; free(c->data);`.
- The function may give a part that has only numbers to another function, as in `point_init(&d->at, 0, 0);` or `count_up(&d->pages);`. The tool proves that this function stays away from the pointer:
  one that casts its argument to reach `d->body.data`, and changes it, is found. This is not proved if the other function writes at a place that depends on a number, as in `for (i = 0; i < n; i++) m[i] = 0;`, or if it has no body, as `memset`.
  [`number_parts.c`](../tests/cli/number_parts.c) has examples, also for functions that fill or clear a structure.
- For `realloc`, this assumes that it returns `NULL` or its argument, or has released it. `b->data = realloc(b->data, n);` is rejected: if `realloc` fails, the old memory is lost.

[`pushing.c`](../tests/cli/pushing.c), [`storing.c`](../tests/cli/storing.c), [`nested_updates.c`](../tests/cli/nested_updates.c) and [`inner_updates.c`](../tests/cli/inner_updates.c) have examples, right and wrong.

#### Structures with several pointers

```c
struct person { char *name; int age; char *mail; };

void person_clear(struct person *p) {
    free(p->name);
    p->name = NULL;
    free(p->mail);
    p->mail = NULL;
}
```

`claim person_clear(clear p)` is proved. The tool shows that the function releases both, does not use one after its release, and leaves no old pointer behind. [`two_pointers.c`](../tests/cli/two_pointers.c),
[`two_main.c`](../tests/cli/two_main.c) and [`two_lost.c`](../tests/cli/two_lost.c) have examples, right and wrong. There are limits:

- **The pointers must be different.** If `name` and `mail` are the same, `person_clear` releases it twice. The proof is about calls where they differ. In functions with a claim about `p` that call `person_clear(p)`, this is checked. For other calls it is **not
  proved**. The tool searches the whole program for stores that could put the same pointer in both fields, and rejects `person_clear` if it finds some, with the statements. If it finds none, it still lists this as assumed, because the search is not a proof: it
  does not follow what functions without a body do, or a structure in a union.
- **A field that is not released.** In `struct view { char *buf; char *pos; }`, `pos` may point into `buf`, so a function that only releases `buf` is right. A signature cannot say which it is. If the program stores new memory in the field, the function is rejected. Otherwise the
  tool accepts it, and lists the field under `Not proved: that these functions release every pointer in the structure`.
- **The function must fill and replace field by field.** `p->name = malloc(n); p->mail = malloc(n);` in a function with `out`, and `free(p->mail); p->mail = t;` in one with `update`, are checked as if each field was a variable of its own. That only works if the function uses `p` in
  no other way than `p->name`, or to compare it with `NULL`. If it also passes `p` to another function, copies `*p` or stores `p` in a variable, then only one of the fields may get new memory. [`two_fill.c`](../tests/cli/two_fill.c) and [`two_update.c`](../tests/cli/two_update.c) have examples.
- **An `out` function must set every pointer**, on every path, to new memory or `NULL`. Otherwise the caller could release something that was never set.
- **If a later step fails**, an `out` function may release what it stored itself: `if (!p->mail) { free(p->name); p->name = NULL; return 0; }`. The tool shows that the field was assigned on every path to that `free`, so that it does not release what was in the variable
  before the call. It must then set the field to `NULL` or to new memory. This also works with one pointer, after `goto fail`, and in a loop, but not if the function has a parameter that it could store in the structure. [`failed_fill.c`](../tests/cli/failed_fill.c) has examples, right and wrong.
- **Writing to memory that was just stored** works, as in `b->data = malloc(n); if (!b->data) return 0; b->data[0] = 0;`, also in functions with `update`, in loops, with `strcpy(b->data, s)`, and if another function with `out` did the storing. The field must have been
  assigned on every path. [`stored_writes.c`](../tests/cli/stored_writes.c) has examples, right and wrong.
- **Copies of such a field** in a variable work too: `t = b->data; t[0] = 0;`, `*t++ = 1;`, a loop over `t[i]`, `strcpy(t, s)`, and a copy of `t`. After `free(b->data)`, or a call that may release it, `t` can no longer be used.
  [`field_copies.c`](../tests/cli/field_copies.c) has examples, right and wrong. The memory can be released through the copy, as in `free(t); b->data = 0;`.
  A right function is still rejected if a pointer into the middle, `t = b->data + 1`, is in the same variable that was stored in the field before.
- **Whether it succeeded.** A caller with `if (fill(&b, n)) free(b.data);` releases nothing if the result is 0. That is right if `fill` leaves `NULL` in `b.data` whenever it returns 0. For functions with a body, the tool
  proves this, and takes it into account at each call `fill(&b, n)` or `fill(&s.b, n)` of the function by its name, with a local structure. It understands `if (!p->data) return 0;`, `return p->data != 0;`, the same with a variable that
  was stored there, setting the field to `NULL` before `return 0`, `switch`, and passing on the result of another function of this kind. The result must have the type `int` or `_Bool`. If a function does this in a way that it does
  not understand, for example with a loop or another call between storing `NULL` and `return 0`, then its callers get a leak report that is wrong. [`fill_result.c`](../tests/cli/fill_result.c) has examples, right and wrong.
- **Swapping the fields**, as in `t = p->name; p->name = p->mail; p->mail = t;`, is rejected.
- **Local structures** may only hold one pointer to release that is stored directly, as in `p.name = malloc(n)`: see [buffers](#buffers-in-a-local-structure). With a function such as `person_fill(&p, n)`, both work.
- Between the assignments of the fields, there may be calls of `malloc` and `free`. After a call of another function, the tool forgets which fields were already assigned.

`realloc` itself returns either new memory or the old, so its signature is `trust realloc(drop p, untracked) -> move p`, in
`libc.sig`. This form, with `drop` and `move` for the same parameter, means **released or given back**.

Your own functions may call it, too. The tool follows both outcomes: either the result is new memory and `p` has been released, or the result is `NULL` and
`p` is as before:

```c
char *t = realloc(p, n);
if (!t) { free(p); return -1; }   /* without free(p), this is a leak */
p = t;
```

So `p = realloc(p, n);` is reported as a leak, because nothing points to the old memory if `realloc` fails. Using the old `p`, or a pointer into it, after `realloc` has succeeded is an error, also if the
memory did not move. [`resizing.c`](../tests/cli/resizing.c) has examples.

- The result must go into a variable, and the function must have no body. A function of your own that returns either its argument or new memory has to say what it does if it fails: with `-> owned` and `drop p`,
  it has to release `p` then, or never return.
- Trusted functions, and those that they call, are checked as described [below](#what-a-verdict-means), without this.
- `realloc(b->data, n)`, where `b` is a parameter, works in [functions that change a container](#functions-that-change-the-container-themselves), and `realloc(b.data, n)` with a local variable `b` in [buffers](#buffers-in-a-local-structure).

That `realloc` keeps to its signature is assumed, and listed. So is that it has changed nothing if
it returns `NULL`. **This is false for `realloc(p, 0)`** in some C libraries, such as glibc, which release `p` and return
`NULL`. The tool does not check that the size is not 0.

[`signatures/libc.sig`](../signatures/libc.sig) has `malloc`, `calloc`, `realloc` and `free`,
[`string.sig`](../signatures/string.sig) has `memcpy`, `strlen`, `strtol` and so on, [`time.sig`](../signatures/time.sig) has
`clock_gettime`, `strftime` and others of `<time.h>`, and
[`stdio.sig`](../signatures/stdio.sig) has files and `printf`, and [`stdarg.sig`](../signatures/stdarg.sig) has
`va_start`, `va_copy` and what `va_arg` needs. [`builtins.sig`](../signatures/builtins.sig) has the compiler's builtins that only compute with numbers, such as
`__builtin_clz` and `__builtin_fabs`. Nothing is trusted unless a file says so.

`clightgen` declares all these builtins in every file, so the last file adds many trusted signatures. The tool only prints how many, unless
it gets `--verbose`. Add the file only if the program uses them.

`strtol(s, &end, 10)` stores a pointer to a part of the text in `end`. Its signature says so: `trust strtol(borrow s, out end, untracked) -> borrow s`. So
`end` is good until the text is released, and using it later is reported. `end` must be a local variable, or the argument `NULL`:
`strtol(s, &p->end, 10)` is rejected, also if `s` is not tracked. The signature is right only if the base is one that C allows: 0, or 2 to 36. For others, some libraries, such as glibc,
leave `end` as it was. The tool does not check that.

If you write signatures for such functions yourself, do not call a pointer `untracked` that the function stores somewhere. The theorems assume that
no function without a body does this, whatever its arguments are.

For a function with a variable number of arguments, the signature lists the fixed ones. If it ends with `...`, as in
`trust printf(borrow, ...)`, a call can have more arguments, and the function borrows them. So `printf("%s", s)` is accepted while `s` is live, and rejected after
its release. This is for `trust` only. Without `...`, a call can have more arguments too, but they must not be tracked pointers.

With `overlap ...`, the additional arguments may also be part of [what the call releases](#appending-a-container-to-itself), as in
`trust text_format(update t, overlap, overlap ...)`.

If a function with a body has `...`, the tool proves what it can about its body, but nothing about the additional arguments. It says that this is
assumed: that the function only uses them, and keeps no copies. With `overlap ...`, also that it does so before it releases anything.
Without `...`, functions with a body can still get more arguments that are not tracked, such as a `report(FILE *out, const char *format, ...)` that calls `vfprintf`. They get a claim for their
fixed parameters, which `--guess` can find. What `va_arg` returns is not tracked, so the function can use it, but not release it. It is trusted
that `va_start`, `va_copy` and `va_arg` keep no copies of tracked pointers. A call *through a pointer* must have exactly the
arguments that the type lists. See [the design](milestone-1.md#variable-arguments).

#### Functions proved by their run

A copy of a structure is reported if the original is used after the copy was changed, because both may own the same memory. The signatures do not say that the elements are still in the
structure itself, where the copy has its own:

```c
static void copied(void) { small v = filled(3), c = v; small_push(&c, 9); small_get(&v, 0); }
```

If the check of a function fails and it has no parameters, the tool runs it, on CompCert's own values and memory, and goes into every function that it calls. If the run gets
to the end of the function without calling any function without a body, there was no `malloc` and no `free`. So there is no memory that the function could use after its release or
release twice, and it is accepted:

```
Accepted because of what happens when they run, not because of the signatures of what they call: copied.
          No call of them gets to a function without a body, so malloc and free are not called.
```

- This works for guessed claims, and for a written one like `claim copied()`. It does not work for the entry point itself.
- `run_stays_inside`, in [`Tool.v`](../theories/Tool.v), says that this holds for every call in every run of the program, not only for the run that was tried.
- The run only says that the function does nothing wrong with resources of its own. That it does nothing wrong with those of its callers has to be proved
  as for [functions that get a container](#functions-that-get-a-container), or it is rejected.
- The run stops at a condition or an address that is not known, for example because it depends on a global variable, and after 4096 steps. Then this way does not help.
- A resource can also come from a pool that the program has itself. The run does not show that such a pool is used well. So no function that is called may give a new resource, take one or replace one, by its signature,
  unless there is nothing there.

If the copy above gets more elements, they move to the heap. Then the function calls `malloc`, and if it does everything right, `free`. For such a function, the tool uses the run
of [wrong reports](#wrong-reports), which goes on through these functions, in both ways if `malloc` or `realloc` may fail, or if a condition is not known. It also looks at every address that is read, written, or given to a function without a
body: it must be known, and not in memory that was released before. If all these runs get to their end, with nothing left to release, the function is accepted:

```
Accepted because of what happens in memory when they run, not because of the signatures of what they call: moved.
          No call of them uses memory after its release, or releases memory that it did not get itself. When it returns, free has taken back everything that malloc and realloc returned during the call.
          This assumes that functions without a body leave string literals readable, and that these do what C says (abort, memcpy, realloc).
```

- `run_minds_memory`, in [`Tool.v`](../theories/Tool.v), says that this holds for every call in every run of the program, also if `malloc` fails, if the assumptions hold that the tool prints.
- What is not checked: if an address is inside its block, and if a pointer is `NULL` when it is used.
- The function stays rejected if it needs more than 16384 steps, for example because many calls of `malloc` may fail independently, if it uses an address from a global variable, or if a function that it calls uses a global variable with a
  pointer in it: that could be a pool.

Examples are in [`running.c`](../tests/cli/running.c) and [`memory.c`](../tests/cli/memory.c).

### Volatile variables

Accesses to `volatile` variables need no signature. The tool takes it that a read can give any number, and that a write can
be lost: see [the design](milestone-1.md#volatile-variables). A `volatile` access to a released resource is reported like any other.

These are not supported, and a reason to reject the function that uses them: `__builtin_memcpy_aligned`, inline assembly,
`__builtin_sel` and CompCert's annotations. A trusted function that uses them cannot be proved.

### exit

The tool takes it that these functions never return: `exit`, `abort`, `_Exit`, `_exit`, `quick_exit`, and `__assert_fail`, which `assert` calls with the GNU C library.
They need signatures like other functions, which are in [`stdio.sig`](../signatures/stdio.sig).

```c
if (failed) { free(p); exit(1); }
free(p);                             /* accepted: not reached after `exit` */
```

A resource that is still there when the program ends this way is not reported as a leak. The tool lists the functions that it assumes this of,
if the program calls them. [How it works](milestone-1.md#exit).

A function of the program that always ends in one of these calls does not return either. This needs no assumption, because the tool proves it from the body:

```c
static void die(const char *message) { fprintf(stderr, "%s\n", message); exit(1); }

if (failed) { free(p); die("failed"); }
free(p);                             /* accepted: not reached after `die` */
```

The tool lists such functions as "Proved never to return". It looks at every way through the body, but not at values: a function that stays in
`while (going)` because `going` never changes can return, as far as the tool knows. So can one that is called through a pointer. There, a `return` after
the call helps.

### setjmp

Give the tool [`setjmp.sig`](../signatures/setjmp.sig) for programs that use `<setjmp.h>`. `longjmp` needs no signature. The tool follows jumps
out of functions, loops and `switch`es, back to the `setjmp`:

```c
char *s = malloc(10);
if (setjmp(env) == 0) {
  parse(s);             /* may call longjmp(env, 1) */
  free(s);              /* wrong: not reached after a jump, and then s leaks */
}
```

The checker sees the code after a `setjmp` as a loop, that starts again at each jump. So if a pointer is released after `setjmp`, and a jump can come
later, the message is that it "may be in different states here, depending on how the program got here".

A variable that is set after `setjmp` has no value after the jump, unless it is `volatile`. This is a rule of C. So when a program does
`s = malloc(10)` after `setjmp` and `free(s)` after the jump, the tool rejects it.

`setjmp` in a loop is not supported, nor two buffers in one function. The tool then names the function and stops.
[How it works, and what it assumes](milestone-1.md#setjmp).

### Function pointers

A call through a function pointer, such as `cmp(a, b)`, needs no signature for `cmp`. In CompCert's
semantics it can only reach a function of the program that has exactly the pointer's type. So the tool
looks at **every** function with that type:

- Each must have a body and a claim. `--guess` finds these claims too.
- The rest of the caller must be right for each of these claims. If one of the functions
  releases its argument, then the argument may not be used after the call.

This is simple and safe, but strict. A function that is never used as a callback counts as well, if its
type fits.

**Functions without a body**, such as `free`, cannot have a claim. If the program only calls them by name, and never takes their
address, then no pointer to them is around. So the tool leaves them out, and says which:

```
Assumed not to be called through a pointer, because the program never takes their address: free.
```

This is an assumption: it would be wrong if a library gave the program such a pointer. If the program does take the address, as in
`void (*f)(void *) = free;`, or passes `free` to a function, then no call through a pointer of this type is accepted, and neither is one that could
reach a trusted function with a body:

```
a call through a pointer could reach `free`, which has the same type and no claim
```

The whole program has to be in the file. A callback that is defined elsewhere is not considered, and if no
function has the type, the tool takes it that there is no such call.

### Small functions without a signature

Some functions do what no signature can say. A common one releases what a structure holds only if a field says that the structure owns it:

```c
static void drop(struct view *v) { if (v->owns) free(v->data); }

void show(int n) {
  struct view v;
  char b[4];
  if (n) { v.data = malloc(4); v.owns = 1; } else { v.data = b; v.owns = 0; }
  drop(&v);
}
```

If `drop` has no signature, the tool reads its body as a part of `show`, as if `if (v.owns) free(v.data);` were there instead of the call. So `show` is accepted here, and two calls of `drop` in a row are not.
This adds nothing to trust: it is proved that it covers all runs of the program. The functions are listed in the output:

```
Without a signature, and so examined as a part of their callers: drop.
```

- This also works for small functions that set the fields, such as `init(&v)` or `set(&v, p, 1)`, and for functions that call other small ones.
- The function needs a body in the same file, with at most 40 statements. It cannot call itself, take the address of its own variables, have a `goto`, or have a `return` in a loop or a `switch`, and it cannot read a variable that is
  not set on every path before. Otherwise it needs a signature, as before.
- A function with a signature is examined on its own, and the caller only knows what the signature says. So leave it out for functions like `drop`, and for those like `set`, which set the field.
- The function may also return the field, as in `if (is_owned(&v)) free(v.data);`. With a signature for `is_owned`, such as `borrow`, a leak is reported that is not there.

[`flag_releases.c`](../tests/cli/flag_releases.c) has examples.

### Guessed claims

Every other function that is called needs a signature. With `--guess`, the tool looks for a claim for each
function that has a body and no signature. It tries claims, the likeliest first, until one passes the check:

```
$ verown --guess --verbose --entry ok_greeting tests/canon-c/str.v ...
guessed   5 claims
          claim count(borrow s, untracked c)
          claim cstr_free(drop s)
          claim discard(drop s)
          claim greeting(borrow name) -> owned
          claim mem_free(drop p)
```

This adds nothing to trust. The guesses are checked like claims that you write, and `report_sound`
holds for any claims: a wrong one can only cause a rejection.

If no claim fits, the reason is printed under `no claim`. That can be a mistake in the function, such as
a double free. Functions without a claim lead to a rejection only if the entry point needs them.

A search that takes too much work for one function is given up, usually after one or two seconds. The tool counts the memory that the
search uses for this, and not the time. So the result is the same on a slow or a busy computer.

A structure that is passed as a whole is treated like a pointer here: its parameter is `borrow`, if that fits.

Numbers are taken to be `untracked`. If that leads to a rejection, the tool tries again, and allows addresses in 64-bit numbers. So it finds
`claim align_up(borrow n, untracked align) -> borrow n` for a program that calls `align_up((uintptr_t)p, 16)`.

A function that gets the address of a structure that owns memory, such as `point_to(&t, p)` after `make(&t)`, is checked [like one with a written claim](#functions-that-get-a-container). So `borrow` does not fit if it stores something in `t->data`:
what `make` allocated would be lost, and nobody would notice. The same goes for claims that you write yourself, if the tool only finds out by guessing that `t` owns something.

No claim fits functions like `point_to`, or like `drop` above. If there is one, the tool also [reads it as a part of its callers](#small-functions-without-a-signature), with the other small functions for the same structure, and takes this
if fewer of the remaining functions fail or may leak then. So a leak is reported where it happens (see [`changed_by_helpers.c`](../tests/cli/changed_by_helpers.c)).
`drop` may also read the flag and the pointer into variables first, as in `char *q = v->data; int w = v->owns; v->owns = 0; if (w) free(q);` (see [`copied_flags.c`](../tests/cli/copied_flags.c)).

If a program is still rejected, it also tries claims with `update`, `clear` and `out` for
[functions that get a container](#functions-that-get-a-container), such as `claim fill(update v, untracked n)`.

## What a verdict means

**Accepted** means that `report_sound`, in [`Tool.v`](../theories/Tool.v), applies: no
execution of the Clight program breaks the discipline, as far as the trusted signatures are
right. [The design](milestone-1.md) explains what that covers. In particular:

- Only **tracked pointers** are covered: those that come from a function whose signature says
  so, or from a claimed parameter that is not `untracked`. A caller that passes a tracked pointer
  to an `untracked` parameter is rejected, also if the function is trusted.
- Pointers that are **read from memory** are not tracked. A program may use them, but not release them or
  give them away: nothing is known about who owns them. The same holds for pointers made from integers
  that are not computed from a tracked pointer, for `untracked` parameters, and for what a function returns if its signature does not say what it is.
- Pointers that are **read from inside a tracked object**, as in `node->next` or `item->name`, are borrowed from that object, so they may not be
  used after it was released:

  ```c
  for (struct node *e = list; e != NULL; e = e->next) puts(e->name);   // accepted
  list_free(list);
  puts(name);                     // rejected, if `name` was read from the list
  ```

  They cannot be released or given away, even where that would be right, as after `n->next = NULL`. The other way round, the tool does not see if `n->name` is
  released through another pointer, or by a trusted function that only borrows `n`. Such a pointer cannot be stored in a global variable, in memory, in a local structure, or in a
  local variable whose address is taken, since the tool would lose sight of it there.
- A **number that is computed from an address** is followed like the pointer, so `(char *)(((uintptr_t)p + 15) & ~(uintptr_t)15)` may not be used after
  `free(p)`. That holds for `+`, `-`, `&`, `|` and `^`. The results of `*`, `/`, `%`, `<<` and `>>` are not followed: the
  tool does not see a mistake that uses `(char *)((uintptr_t)p / 16 * 16)`.
- A **whole structure** can be copied from the memory of a tracked resource, as in `p = v.items[0]`, if it has no pointers or
  unions in it. That is a use of the resource, so it is rejected after the release, but the copy can be used for longer.
  The same holds for structures that are passed to a function. A structure with a pointer in it is rejected like the pointer.
- To release something that was **never allocated**, such as `free(buf)` for an array `buf`, is rejected where the tool sees it, but no theorem says that it always does: see [below](#releasing-what-was-never-allocated).
- Null pointers and array bounds are not checked. [Leaks](#leaks) are reported, but do not change
  the verdict.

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

- A function with `clear v` must overwrite the variable completely on every path, or test that `v` is null. Otherwise the
  tool says that the variable **may keep an old pointer**. If there is only one pointer in it, and otherwise numbers, it is enough to overwrite the pointer. Otherwise, unused bytes between or after the fields count as well. The same holds for `out v`: build the structure in a local variable `x`, and store it with `*v = x;`.
- In Clight, a 64-bit number can be a pointer. So that `return v->len` can be proved, no tracked pointer may be stored in a
  64-bit number field of a local structure, or be given to a trusted function as a number. The tool rejects a program
  with `v.len = (size_t) v.items`, and does not prove a trusted function that does this. Functions without a body are assumed not to.
- A structure is **copied** without questions if it has no pointers or unions in it, also inside of other structures and
  arrays. If it has some, a function that copies it from its arguments to other memory is not proved.
- A structure that is passed as a whole, as in `push(&v, point)`, is read by the function. So its parameter is
  `borrow`, not `untracked`. If it is called `untracked`, the function is not proved to use only live memory, and a program that passes a structure
  with a tracked pointer in it is rejected.

Nothing else is assumed, says `report_no_access_assuming`, except what the next section describes.

#### Releasing what was never allocated

`free` may only get what `malloc` returned. These are rejected:

```c
char buf[64];          free(buf);       // an array, or any other variable, also a global one
char *s = "abc";       free(s);         // a string literal
char *t = buf + 1;     free(t);         // a pointer into one of these, also the result of strchr(buf, 'x')
char *u;               free(u);         // a pointer that was never set
free((void *) 16);                      // a number
```

The same holds for every function that gets the pointer as `drop`, and for a function that returns such a pointer where its claim says `-> owned`.

The address may also go through a field of a structure, a copy of the structure, or a function of the program:

```c
struct view v;
v.data = buf;          free(v.data);            // and so is v.data = "abc", or v.data = buf + 1
point_to(&v, buf);     free(v.data);            // if point_to does v->data = p
v.data = buf;          view_clear(&v);          // if view_clear certainly releases v->data
```

`if (v.owns) free(v.data);` and `if (v.data != buf) free(v.data);` are right, and so is `view_clear(&v)` if this looks at `v->owns` first. [`stray_fields.c`](../tests/cli/stray_fields.c) has examples.

The same goes for a variable that a function updates or clears, if it was never set:

```c
char *t;               text_clear(&t);          // the function releases what is in t
struct buffer b;       buf_set(&b, n);          // also if only b.size was set. b.data = 0 before it is enough
```

For this, the tool looks at what the function does first with the pointer. It is rejected if the function may read it before it sets it. But if the function first looks at another field, as in `if (o->has_value) free(o->value);`,
then the caller may have said there that the pointer is not set. Such a call is only rejected if the caller has set nothing in the structure. A function without a body is taken at its word: if its signature says `update` or `clear`, it reads the pointer.
[`never_set.c`](../tests/cli/never_set.c) has examples.

A variable that was never set may not be used in any other way, either. This also goes for numbers:

```c
char *o;  if (n > 3) o = 0;  if (o) o[0] = 1;   // `o` is used here, but it may never have been set
int sum;  while (n > 0) sum += n--;             // the same for `sum`
int x;    return x;
```

A use is a condition, an access through a pointer, a calculation, an argument, a value that is stored in memory, or a `return`. A copy in another variable, `t = o`, is not a use yet, but then `t` was never set, either.
The same goes for a copy of a structure: after `u = t;`, what was never set in `t` was never set in `u`, as in [`unset_copies.c`](../tests/cli/unset_copies.c). Copies that `memcpy` makes are not followed.
A pointer that is read from a structure where only some ways have set it, as in `q = h.data`, counts as set if the function looks at a number in the structure after that, as in `if (h.owns) free(q);`.
[`unset_reads.c`](../tests/cli/unset_reads.c) has examples.

In a structure, each field that is a pointer or a number is followed on its own. The same goes for a variable whose address is taken. A call of a function with a body is checked, too, if it may read a field before anything else has set it:

```c
struct buffer b;  b.data = 0;
if (b.size > 5) return 1;       // `b.size` is used here, but it may never have been set
length(&b);                     // this call may read a part of `b` that was never set
```

Arrays, unions and `volatile` variables are not followed. [`unset_numbers.c`](../tests/cli/unset_numbers.c) has examples.

Each bit-field is followed on its own, also if several are in the same byte: after `h.dirty = 1;`, `h.owns` was still never set. [`unset_bits.c`](../tests/cli/unset_bits.c) has examples.

A function that gets the address of the structure may set some fields and leave the others:

```c
void set_size(struct buffer *b, int n) { b->size = n; }

struct buffer b;  set_size(&b, 3);  return b.used;    // `b.used` is used here, but it may never have been set
```

A field counts as set if the function, or one that it calls, may set it. So after `if (!read_size(&b)) return 0;`, `b.size` may be used. Every field counts as set if the function has no body, or if it does something else
with the address, such as storing, returning or copying it.

A field can say whether another one was set, as in `if (o.has) return o.value;`. For this, the tool remembers a number that a field was set to, if it does not need to calculate it:

```c
o.has = 0;
if (n > 1) { o.has = 1; o.value = n; }
if (o.has) return o.value;                // right
if (!o.has) return o.value;               // `o.value` is used here, but it may never have been set
```

It also remembers constants that a function of the program stores there, as `none(&h)` with `h->owns = 0;`, or `set(&h, 0)` with `h->owns = owns;`, if the function does so on every way and does nothing else with the pointer than
to use its fields and to call other functions like it. What a loop or a `switch` in this function sets is forgotten. [`init_calls.c`](../tests/cli/init_calls.c) has examples. It remembers nothing about a structure whose address was stored somewhere, or about unions and `volatile` variables. [`field_numbers.c`](../tests/cli/field_numbers.c) has examples.
Where something in `o` is read and the tool does not know the answer, `o.value` counts as set if some of the ways through the function have set it. This can miss a mistake. If no way has set it, it is still rejected.
[`unset_calls.c`](../tests/cli/unset_calls.c) has examples.

A right function can be rejected if a loop always has a first round, or a `switch` always finds its case, but the tool cannot see that. It can in `for (i = 0; i < 3; i++)`, but not in `for (i = 0; i < n; i++)`. Setting the variable at first helps.
After a jump to `setjmp`, a variable that was changed in between is only checked when it is released, not when it is read.

The tool follows each way through the function. So `if (p != buf) free(p)` is right, and so are `if (own) free(p)` with a variable `own` that was set together with `p`, and `if (n > 64)` before both
`malloc` and `free`. If it [cannot follow](#repeated-conditions) that two conditions agree, because `s->ready` may have changed in between, it rejects the function: `p` may still be what it was before.
Setting `p = NULL` at first helps, because `free(NULL)` is fine.

A pointer to memory from `malloc` must also be at its **start**:

```c
char *p = malloc(24);
free(p + 1);                            // rejected, and so is free(p - 1)
while (*p == ' ') p++;  free(p);        // rejected. Keep the start in another variable
free(&x->second);                       // rejected, if this is not the first field
char *q = p + 16; free(q - 16);         // accepted: this is the start again
```

This is about functions without a body, such as `free` and `realloc`. A function of the program may get a pointer that was moved, and may return one as `owned`: it may keep something before it, such as the size, and move
back before it calls `free`. So the tool does not know if `p - 16` is right for a pointer that such a function gets or returns, and accepts it. `p + 16` is rejected.

This is a search for mistakes, and **not proved** to find all of them. There are proofs for what is [stored in a container](#functions-that-change-the-container-themselves), and for what functions return: see below. The search says nothing if

- the address went through memory in another way, such as an element of an array, a union, or a structure behind a pointer, as in `v->data = buf; free(v->data);`, or through a variable or structure whose own address was stored somewhere;
- a function with a claim releases the field only after another condition, as in `if (v->owns) free(v->data);`;
- a variable was never set, but its address was given to something else before, or it is an array of pointers or has one, or a union;
- a function looks at a number in the structure first, as in `if (n > b->size) { free(b->data); ... }`, and the caller has set that number but not the pointer;
- a pointer into memory from `malloc` was moved by a number that is not a constant, as in `free(p + n)`, or comes from a function like `strchr`;
- a function gets the address of a structure with pointers in it, because it may be the pointer inside that is released, as in `owned_drop(&o)`. This goes by the type of the parameter, so `free(&o)` is rejected;
- a function of the program takes the pointer, and returns something to release. It may only give it back;
- the parameter is `move`: a list may keep an element that is a variable;
- there are more than 24 different ways to the same place, and they do not agree on what the variable holds.

**What functions return.** If a claim says `-> owned`, the tool also looks for a proof that no call returns a wrong pointer: what is returned must be `NULL`, or a pointer that was given to the function to be released, or that it got from another function
as `owned`. `results_right` says that this holds in every call of a run (`calls_calm`). The tool lists the functions with such a proof, and those without:

```
Proved: what these functions return is NULL, or was returned or given to them to be released: ok_copied, ok_copy, ok_last, ok_longer, ok_or_new, ok_renewed, ok_through, ok_unwrapped.
Not proved: that what these functions return can be released.
          bad_inside: return t + n;
          bad_skipped: return x.name;
          late_new: return p + 16;
```

A function without a proof is not rejected. It can be right: `late_new` keeps the size in front of the memory that it returns, and only `late_free`, which moves back, may release that.

The pointer may go through a structure that is a variable of the function, as in `x.name = t; y = x; return y.name;`. The same goes for what a call leaves in such a structure, if the signature says `out … -> owned` or `update`, and for a function like
`option_unwrap(move o) -> move o`, which returns the pointer of the structure that it gets. For this, the structure may only be reached by its name. Its address may be given to a function of the program that does not keep it, and that either only reads
from it, or fills it as its signature says. So `bad_skipped` has no proof: `skip(&x)` changes the pointer in `x`. Anything else that writes to that pointer also counts for the whole function, whatever the order of the statements is. Nor is there a proof if a function
without a body gets the address, or if the structure is filled by a function that promises nothing, such as one that returns an empty option.

So look at the ones in this list. If there are none, then every function of your program that hands such a pointer on is proved to hand on the right one. [`returning.c`](../tests/cli/returning.c) has examples.

The search can only reject more, so all theorems hold as before. It is in [`Strays.v`](../theories/Strays.v), and [`strays.c`](../tests/cli/strays.c) and [`moved.c`](../tests/cli/moved.c) have examples.

#### New memory in structures

A function like `vec_alloc` returns new memory inside a structure, and `vec_push` puts new memory in one. The proofs can follow
this memory if nothing else points to it. The tool tries to prove that:

```
Proved to leave new memory only where their signatures say, if the next ones do: vec_reserve, vec_two, vec_with.
Assumed to leave new memory only where their signatures say: realloc.
Could not be proved to leave new memory only where their signatures say, so the proofs do not follow this memory:
          bad_global, because of: last = v.data;
          bad_number, because of: v.len = v.data;
          That it is never accessed after its release relies on the signatures.
```

- For the functions in the first line, `report_no_access`, `report_live_not_released`, `report_touches_only_live` and `report_no_leaks`
  cover the memory that they leave in the structure, as they do for a pointer from `malloc`.
- The **assumed** functions have no body in the file. If they allocate memory, the program may get a pointer to it only as their
  signatures say. That includes `move`, since `realloc` may return new memory.
- Functions that **could not be proved** are listed with a statement, if one is to blame. The verdict stays the same. Look at them: a second pointer
  to the memory is one that the tool knows nothing about. Some are listed that do nothing wrong, such as
  those that link several new blocks together. [How it is proved](milestone-1.md#new-memory-in-structures).

#### How trusted functions use memory

That is about what trusted functions do to the rest of the program. The tool also looks at how
they use memory themselves:

```
Proved to access a resource only if it is given to them to use, and not after releasing it: borrowed_Widget_from, ...
```

`report_touches_only_live` says what this means. Here, too, functions that could not be proved are
listed with a statement, and the verdict stays the same. The list can contain functions that a
trusted function calls.

It is about calls in programs that the first checker accepts. There, a function that may release what one argument gives access to never
gets a pointer to the same resource in a later `borrow` argument. So a function with a `borrow` parameter is in this list even if it would go wrong in a call like `append(&t, t.data)`.
With [`overlap`](#appending-a-container-to-itself), the proof includes such calls, unless the tool says otherwise.

This proof relies on what called functions leave behind. The tool proves that too, except for functions without a
definition and those that it could not prove. It lists these:

```
Assumed to leave only valid pointers behind: realloc, ...
Assumed to release nothing if they return NULL: realloc.
```

The first line means that after the call, the variable of an `update` holds no pointers to released memory in its
pointer fields; that a pointer that is given back, as by `realloc`, was not released; and that the function
moves no tracked pointers around in variables that it was not given to use.

Last, it looks at whether they do what they promise:

```
Proved to release, return or store the resource as their signatures say: free, owned_Widget_drop, ...
          owned_Widget_drop, if the function that it is given releases its argument. Proved for widget_free
```

So a `drop` that forgets to release is found out, and so is a `move` that returns `NULL`. This is
`delivery_sound`, in [`Promises.v`](../theories/Promises.v), and it relies on no
other signature. It does rely on CompCert's
[axioms about functions without a body](milestone-1.md#promises). It holds for calls that return. For a function that calls another one that it gets as an
argument, the tool also looks at what the calls in the file pass to it. A signature that says
`move` without giving anything back promises nothing, so it is not in the list.

#### Updates

A function with `update`, such as `push`, may move the items to new memory. Then it must release the old memory, or
nothing ever will. The tool tries to prove that:

```
Proved to release what they replace in the variable that they update, if the next ones do as assumed: push, push_all, replace, reserve.
Assumed to return NULL or their argument, or to release it: realloc.
Assumed to release what they replace in the variable that they update: bad_push_leaks, bad_realloc, ...
```

When a call of a function in the first line returns, the pointer that was in the structure is still there, or its memory
has been released. This is `renewals_sound`, in [`Renewals.v`](../theories/Renewals.v). It finds, for example, that
`v->data = realloc(v->data, n)` loses the old memory if `realloc` fails.

- It relies on the functions without a body keeping no copies, as listed, and on what the second line says of `realloc`.
- It needs a call where no other argument points to the structure. The checker rejects the others that we tried, such as
  `append(&s, &s)`, but that it rejects all of them is not a theorem yet.
- It needs a variable that [the proofs follow](#elements-inside-the-structure).
- Functions that cannot be proved are not wrong for that reason.

### Leaks

A resource that is never released does not break the discipline, so a program that leaks is still
accepted. The tool says so next to the verdict:

```
ok        bad_early_return (entry point)
leak      bad_early_return (entry point)
          the resource from `box_new(1)` may never be released
          at: return 1;
```

Only the first leak found in each function is shown. With `--no-leaks`, a leak also makes the tool
exit with status 1.

If it finds none, the tool says so, and `report_no_leaks` applies: when the entry point returns, the
resource of every pointer that a trusted function returned as new has been released, or given to a
trusted function that keeps it. The last line names those. A function that returned `NULL` made
nothing, so `if (p == NULL) return 1;` is not a leak. In detail:

- _Released_ means given to a trusted function as `drop`. The tool says for which of these it could
  prove that they do release what they get.
- Where `p` is equal to the address of a variable, it is not what `malloc` returned, so nothing is owed for it: see [below](#buffers-on-the-stack).
- Trusted functions that promise `-> move p` are assumed to return that pointer, not `NULL`, if the
  tool could not prove it. It lists them.
- Trusted functions are assumed to keep no copies of pointers and to leave new memory only where their signatures say, where the tool
  could not prove it. It lists these, too. The test of a pointer in a structure needs this: see [below](#wrong-reports).
- Some get a structure with the pointer inside, like Canon-C's wrappers. That the structure still
  holds the pointer that was stored in it is assumed. The tool lists these, too.
- After `x.name = t;`, or if a function has left a new pointer in `x`, `return x.name;`, `t = x.name;` and `take(x.name);` hand on what `x` holds. `name` can be any field, also one of a structure or a union inside, as in `d.body.data`, and `x` can be a pointer variable that a function got the address of, as in `fill(&s); return s;`. A copy of the structure, or of a part of it, has the pointer, too. [`handing.c`](../tests/cli/handing.c) and [`other_fields.c`](../tests/cli/other_fields.c) have examples. The tool forgets this
  when something may change the field: an assignment to it, or a call that gets the address of `x`. Calls that do not get the address change nothing. What a function leaves in a structure is only known if the structure has no other pointer. That pointer can be in a structure inside, as in `struct doc d = make_doc(n); return d.body.data;`. [`nested.c`](../tests/cli/nested.c) has examples. Elements of arrays are not followed.
  It is assumed that a function stores the pointer that it leaves in `x` as a whole, and not byte by byte (`leaves_pointers`).
- These assumptions are not needed [if the next proof works](#leaks-without-trusting-signatures).
- A program that stops in another way, such as by calling `exit`, has promised nothing. Nor has one
  that runs forever.
- A resource that a trusted function writes through `out` and calls `owned` is followed too, but
  `report_no_leaks` mentions it only if the function is [proved to leave no other pointer to it](#new-memory-in-structures).
- `report_no_leaks` treats [functions that get a container](#functions-that-get-a-container) like trusted ones, and says nothing about what they
  get inside, such as a buffer from `malloc`. `container_no_leaks` does: when any call of such a function returns, the resource of every pointer that a trusted
  function returned to it as new has been released, or given to a trusted function that keeps it, or is what the function returns, if its claim
  has `-> owned`. This holds for any arguments and memory, if no function above it has a leak either, and with the same assumptions. What the function puts into the container belongs to the caller. `place_no_leaks` is the same for [functions that change the container themselves](#functions-that-change-the-container-themselves).
- With `--functions-only`, there is no theorem, as for the verdicts.

#### Buffers on the stack

A buffer is often a local variable, and comes from `malloc` only if it has to be larger:

```c
char buf[64];
char *p = buf;
if (n > sizeof buf) { p = malloc(n); if (!p) return -1; }
...
if (p != buf) free(p);      // no leak: where p is equal to buf, there is nothing to release
```

- The variable can also be global, or a structure, as in `if (x != &here) free(x)`. `if (p == buf)` and `if (buf != p)` say the same.
- The question can be asked on several ways out of the function, and in loops, as for an array that grows.
- The pointer can be in a field of a local structure, as in `if (v.data != buf) free(v.data)`. [`buffer_fields.c`](../tests/cli/buffer_fields.c) has examples.
- A condition can be about several buffers, `NULL` and numbers, as in `if (p && p != a && p != b) free(p);`, and its answer can be stored, as in `own = p != a; ... if (own) free(p);`. [`two_buffers.c`](../tests/cli/two_buffers.c) has examples.
- The comparison can be in a function without a signature, as in `void drop(struct text *s, char *b) { if (s->data != b) free(s->data); }` or `void free_if(char *p, char *b) { if (p != b) free(p); }`.
  Such a function is read as a part of its callers. [`buffer_helpers.c`](../tests/cli/buffer_helpers.c) has examples.
  With `--guess`, the tool does this if the program has fewer problems then, or if that shows that something is released that was never allocated.
- `p` must be the pointer that the function returned. After `p++` it is not.
- The buffer can be a field of a local structure, as in `char *p = s.room; if (n > sizeof s.room) p = malloc(n); ... if (p != s.room) free(p);`. [`inner_buffers.c`](../tests/cli/inner_buffers.c) has examples. It must have at least one byte.
- A local structure can hold the address of its own buffer, as in `s.data = s.room; if (n > sizeof s.room) s.data = malloc(n); ... if (s.data != s.room) free(s.data);`. Small functions that get its address, such as `drop(&s)`, work with `--guess`.
  [`own_buffers.c`](../tests/cli/own_buffers.c) has examples. The tool reads `s.data` as a variable of its own then, and this needs an assumption, which it prints: the field is only read and changed where the program names it.
  An access outside the array, such as `s.room[-16] = 0`, could break this. In C that is an error, but the tool does not look for it.
  If the function uses the address of the whole structure, as in `q = &s`, or copies the structure, this is not done and the function is rejected.
- A local structure can be cleared with `memset(&s, 0, sizeof s)`. All pointers in it are `NULL` then, so `free(s.a); free(s.b);` is right after it, and memory that `s` still owned is lost. This also works if `s` has no buffer,
  and with `--guess` in small functions such as `void clear(struct pair *p) { free(p->a); free(p->b); memset(p, 0, sizeof *p); }`, or without the `memset` there if the caller clears the structure. [`zeroed.c`](../tests/cli/zeroed.c) has examples.
  This needs the same assumption, and that `memset` leaves `NULL` in these fields, as it does on all usual machines. The tool prints both.
- The numbers in the structure are 0 then, so after `memset(&s, 0, sizeof s);` a flag says whether `s` owns memory, as in `s.data = b; if (n > 2) { s.data = malloc(n); s.owns = 1; } ... if (s.owns) free(s.data);`. This works for all integer types, for bit-fields
  and for fields of structures in `s`, if the function asks for them in a condition or a `switch`. The tool prints which numbers it assumes to be 0. [`zeroed.c`](../tests/cli/zeroed.c) has examples.
  The call must be to `memset`, with `0` and the size of the structure, and `s` must be a local variable: after `memset(&s, 0, 8)`, the tool does not know what is in `s`.
- `&s.room[0]` is not known to be the same address as `s.room`, so `if (p != &s.room[0]) free(p)` may be reported as a leak.
- The tool does not know this for a field of a global variable or of a parameter, as in `if (v->data != v->room)`, and not inside [functions that get a container](#functions-that-get-a-container).

`report_no_leaks` proves this. That memory from a trusted function is not one of the program's variables is part of the proof. It assumes that a variable does not have the same address as memory that
is there at the same time, also if this has no bytes, as after `malloc(0)`. C promises this. [`stack.c`](../tests/cli/stack.c) has examples.

#### Leaks without trusting signatures

The tool then tries to prove the same in another way, which follows memory and reads no signature:

```
Proved without trusting any signature: when main returns, free has taken back everything that malloc returned.
```

This is `everything_freed`, in [`Freed.v`](../theories/Freed.v). It covers the bodies of all functions
that are called, also trusted ones, and [what is in the structures](milestone-1.md#leaks-in-memory). If it applies,
nothing has to be assumed about functions that promise to return or release a pointer, so the tool does not
list them. An exception is a program with another function without a body that returns new
resources, such as `calloc`: the theorem is about `malloc` only.

If it does not apply, the tool says so:

```
This relies on the signatures. It could not be proved from what happens in memory.
```

Take that seriously: it can mean that a signature is wrong. In
[`leaks.c`](../tests/canon-c/leaks.c), `main` leaks because it gives a `drop` function another function that
does not release. The signatures do not show it. It can also mean that the program is too complicated for
this check. `--no-leaks` does not look at this line. It counts the reports that are printed.

#### Wrong reports

Some reports are wrong. The tool knows that a pointer is null only where a condition tests its local
variable directly: `p`, `!p`, `p == NULL` or `p != NULL`, alone or first in a chain of `&&` or `||`.
It would report a leak that is not there for `if (n > 0 && p == NULL) return 1;`, for a test whose result is
kept in a variable, and for a pointer whose address is taken. That two `if`s go the same way is known only [in some cases](#repeated-conditions).

It also knows three things about structures that start with the pointer they own, like `struct { char *data; size_t len, cap; }`,
if their other fields are numbers:

- After `if (s.data == NULL) return 1;`, nothing is owned on the way out. This holds from the call that filled `s` until something may have changed
  that pointer: an assignment to it or to all of `s`, or a call that gets the address of `s`, also from a function that only borrows it.
- A trusted function that always returns such a structure empty, like `vec v; v.data = NULL; v.len = 0; v.cap = 0; return v;`, returns nothing to
  release. Its body may only assign constants to the fields, copy the structure and call empty functions.
- A function that gets the address of the structure may also write its fields one by one, as in `v->len = 0; v->data = NULL; v->cap = n;`. The pointer has to
  get a constant, and the other fields may get anything. Then `vec_init(&v); if (n < 0) return 0;` is not reported. It may also
  call other functions like it for the structure or its parts, as in `doc_init(d)` with `vec_init(&d->items); d->pages = 0;`, up to eight levels deep. This is not known
  if one of these functions has a condition.

[`Untouched.v`](../theories/Untouched.v) proves all three. It uses what the tool lists as assumed about the trusted functions: that they keep no copies, and leave new
memory only where their signatures say. A test of the length instead, as in `if (s.len == 0) return 1;`, says nothing to the tool. Examples are in
[`starting.c`](../tests/cli/starting.c), [`init_fields.c`](../tests/cli/init_fields.c) and [`init_nested.c`](../tests/cli/init_nested.c).

Inside functions that get a container, none of them is used. If the program is only free of leaks because of them, the tool says that this is not proved for the
inside of those functions.

So before it prints a report, it asks the [check that follows memory](#leaks-without-trusting-signatures). That check knows,
for example, that `make(0)` allocates nothing if `make` starts with `if (n == 0) return NULL;`. If it proves that a call of
the function always frees everything that `malloc` returns during the call, the report is wrong, and is not printed. Instead, the last lines say what was proved:

```
Leaks: 1 of the functions above may leak.
Proved without trusting any signature, for each call of these functions: when it returns, free has taken back everything that malloc returned during the call: ok_empty, ok_null.
```

Sometimes it depends on numbers whether something is allocated. A container that keeps its first four elements in the structure itself calls
`malloc` only for the fifth. If the check above does not accept a function, the tool runs it, with CompCert's own definitions of C's values and memory. It follows every
call into its body, and counts. If the run ends without a call of `malloc`, no run of the function calls it: this is `exact_right`,
in [`Exact.v`](../theories/Exact.v). The run stops where something is not known: an argument, what a function without a body returned or changed, or a global variable, if the next step
depends on it. Then the function is accepted only if nothing that can still come calls `malloc`. It also stops after 4096 steps. Examples are in
[`numbered.c`](../tests/cli/numbered.c).

It can also depend on a text. `cstr_alloc_sub("hello", 5, 1)` allocates nothing, because "hello" has five letters. So if a report about a function
without parameters is still there, the tool runs the function again, with the program's string literals and other constant arrays of
bytes in memory. This is `memoryless_with_right`, in [`Texts.v`](../theories/Texts.v). It needs an assumption: functions without a body, like `printf`, leave
string literals readable. CompCert's semantics does not say so. The tool prints it if a report is dropped because of this:

```
What is proved for these assumes that functions without a body leave string literals readable: ok_rest.
```

Here the run must get to the end of the function, so it may not call any function without a body. What this finds is only used for reports about the function itself.
Examples are in [`texts.c`](../tests/cli/texts.c).

Whether memory is *released* can depend on numbers too. `dynvec_int_shrink_to_fit(&v)` calls `free` if the vector is empty. If a report about a function without parameters
is still there, the tool runs it a third time, now with the memory from `malloc` and `realloc`. Either of them may also fail. If this, or a condition that is not known,
leaves two ways to go on, the run takes both. The report is dropped if all these runs reach the end, with nothing left to release. This is `releases_all_right`, in [`Heap.v`](../theories/Heap.v).
It covers `realloc` as well. A run that gets to an assignment through a null pointer ends there: CompCert's semantics has no next step for it.

Three conditions in a row already give eight ways. So the run is cut after each call that releases something by its signature, if the call is not inside a loop or a condition. If nothing is left to release there, all ways end,
and a single new one starts, which knows nothing about what came before. If this does not work, the tool tries without cuts. Each run stops after about 65,000 steps, and then the report stays.

The size of new memory may be unknown too, for example the length of a text from `vsnprintf`. Then the run only knows that the memory is there and must be released. It does not know what is in it, and stops if it is given to `realloc`.

This run also passes some functions without a body, and CompCert's semantics says nothing about what those do. So it is assumed that they do what C says: `realloc`, `memcpy`, `memmove`,
`strlen`, `va_start` and `vsnprintf` (without `%n`), which write no more than they may, functions that only read what they get, like `strcmp` and `printf` (without `%n`), and `abort` and `exit`, which never return. The tool names those that the program has:

```
What is proved for these assumes that functions without a body leave string literals readable, and that these do what C says (abort, memcpy, puts, realloc, strcmp, strlen): ok_emptied.
```

At any other function without a body, the report stays. Examples are in [`emptied.c`](../tests/cli/emptied.c).

This is `cleared_frees`, in [`Tool.v`](../theories/Tool.v). If it holds for the entry point, no function has a leak, and the tool says:

```
No leaks. Proved without trusting any signature: when main returns, free has taken back everything that malloc returned.
```

A report is not dropped in these cases:

- The resource may not come from `malloc`. The proof says nothing about `calloc`, `fopen`, `realloc` (except in the third run above) or a pool in the program itself, like `pool_take` in
  [`cleared.c`](../tests/cli/cleared.c). The tool looks at the bodies of the functions that return new resources: each must
  return memory from `malloc`, or have no other pointers to return than those from `malloc` or from its caller. Or the function in the report has no parameters,
  and neither it nor anything it calls uses a global variable that could hold a pool, or a function without a body that gives resources, and each function that gives a new resource leaves it in a structure, and gets no other pointer (in the third run, it may leave one to memory from `malloc` or `realloc`). **That this test finds every pool is not proved.** It is careful, but a
  function that sometimes takes from a pool and sometimes from `malloc`, in a way that the test does not see, could hide a leak of the pool. So
  a function that uses a global variable which could be a pool never counts as one that returns memory from `malloc`. A
  leak of memory from `malloc` cannot be hidden.
- The function has a claim with a `drop` or `move` parameter. What it was given to release was not made during the call.
- `--functions-only`: the proof is about programs with an entry point.

Reports about functions that are too complicated for that check can still be wrong. An example is a function that returns early because
a call failed, when only the result of that call says that nothing was allocated.

**Rejected** does not mean that the program is wrong. The checker handles a small part of C:
no [`goto`](milestone-1.md#goto) back to an earlier label or into a loop, no [`setjmp`](#setjmp) in a loop, no tracked pointers in global variables or on the heap, and none in a
local variable whose address is stored or passed to a function with a claim. Calls through
[function pointers](#function-pointers) have limits too. [Running it on Canon-C](canon-c.md) shows what matters most in practice.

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
| That functions without a body do not jump out over their caller, except for `longjmp` | Trusted. This matters only for programs with `setjmp` |
| That `exit`, `abort` and [a few others](#exit) do not return | Trusted. The tool lists those that the program calls |
| That no library gives the program a pointer to a function without a body whose address the program never takes | Trusted. The tool lists these functions if it matters |
| That these functions keep no copies of tracked pointers, and release only what their signatures say | Proved for those that the tool says are proved, trusted for the others |
| That these functions do not access a resource after releasing it, or one not given to them to use | The same |
| That these functions release their `drop` parameters, and return the pointer that they promise | The same. This matters only for leaks |
| That these functions store a new pointer in a structure as a whole, and not byte by byte | Trusted. This matters only for leaks |

The reader accepts only what `clightgen` writes, and stops at anything else. The tests have
Rocq prove, for several files, that the tool and Rocq read the same program.

```bash
make test
```

To trust less, check the program inside Rocq, as
[`CheckFunctions.v`](../tests/canon-c/CheckFunctions.v) does. That needs neither the extraction
nor the readers.
