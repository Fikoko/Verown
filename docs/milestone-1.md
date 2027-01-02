# Milestone 1 design

**Status: draft.** The ghost state and violations of section 2 are defined in
[`theories/`](../theories), and Theorem A is proved there for a first checker that
handles a small subset of Clight. Theorem B is not formalized. Facts about CompCert were read from the v3.18 sources; facts about Canon-C from commit
`6b1a8d4`.

Milestone 1 takes one small API and answers three questions about it: how its
ownership annotations reach Clight, what the checker proves, and what survives
compilation.

## Addresses

A theorem about all runs of a program says nothing about what comes after the point where a run stops. CompCert's semantics
stops at `(uintptr_t) p <= (uintptr_t) q`, since the answer depends on where the blocks are. Real code has such comparisons, for
example to test if two pieces of memory overlap.

It also stops at a call with more arguments than the type of the function lists, such as `printf("%d", x)`: see [_Variable arguments_](#variable-arguments).

So the theorems are not about the steps of `Clight.step2`, but about those of `loose_step`, in [`Loose.v`](../theories/Loose.v). There, an operation
on a pointer that has no meaning in CompCert has some answer, and nothing is known about it: a comparison is true or false, and any other operation gives some
64-bit number. All else is CompCert's own step, except for those calls and for [bit-fields in new memory](#bit-fields-in-new-memory). Every run of CompCert's semantics is one of these runs (`star_loose`),
so nothing is lost.

- *The same operation always answers the same.* What `p < q` says is given by [`answer`](../theories/Loose.v), a function of the operator, the types and the two values, and what `(uintptr_t) p + 15` is by `computed`. In Rocq they are `Parameter`s,
  without any assumption about them, so `Print Assumptions` lists them, and `number_at`, next to the axioms of CompCert. The theorems hold for all such functions, so also for those that belong to the real addresses, which do not change while the program runs.
  `p < q` and `q < p` can still both be true. No real computer does that, and the theorems hold for these runs as well. `>=`, `<=` and `!=` are the opposites of `<`, `>` and `==`.
- *An address is one number.* If an address is compared with a number, as in `(uintptr_t) p == 4`, the address stands for a number, too (`number_at`): nothing is known about it, except that it is always the same one and not 0. So `(uintptr_t) p == 4` and
  `(uintptr_t) p == 5` are not both true, and neither are `<` and `>`. This does not say how the numbers of two addresses are related.
- *Uninitialized numbers.* `p + i` also has some answer if `i` was never set, and the same one each time. In C, that is a mistake, and an actual compiler could make it another one the second time.
- *Null is special.* A pointer to a block is never equal to null, even after a release, and as a number without a sign it is greater than 0. It may be equal to another number, so
  after `if (p == (char *) -1) return;` the leak check still expects a release.
- *A computed number can be a pointer.* The results of `+`, `-`, `&`, `|` and `^` on an address can be a number, or a pointer to the block
  that the address is in, at any offset. So a run goes on after `(char *) (((uintptr_t) p + 15) & ~15)`, which aligns `p`, and after
  `(int *) (t & ~1)`, which takes a mark from it. `aligned_goes_on`, in [`CheckLoose.v`](../tests/canon-c/CheckLoose.v), proves it. If both operands are addresses, as
  in `(uintptr_t) p ^ (uintptr_t) q`, the result can point to either block. In pointer arithmetic, as in `p + i`, it stays in the block of `p`.
- *The monitor follows these numbers* like the pointer that they come from. That costs some precision:
  it does not know that `(uintptr_t) p & 15` is too small for an address, and it rejects code that keeps a number that could be one of two tracked pointers.
- *Other operations give only numbers:* `*`, `/`, `%`, `<<` and `>>`. After `(char *) ((uintptr_t) p / 16 * 16)`, a run
  stops where the program accesses memory with the result. The theorems do not cover what comes after, and the tool does not see that this is `p`.
  If they gave pointers, too, then every hash of an address would be followed.
- *Other places where a run stops* are the same as in CompCert, such as reading memory that is not there, `!p` for a released `p`,
  or a conversion of a pointer to a 32-bit number.

### Bit-fields in new memory

To set a bit-field, CompCert's semantics reads the whole number that it is a part of, and writes it back. If nothing has set that number yet, as in a new variable or in memory from `malloc`, it has no value, and a run of CompCert's semantics stops there:

```c
struct view h;
h.owns = 0;      // CompCert's semantics stops here
```

In C, this is right, and compiled programs go on. So do the runs that the theorems are about. Each byte of the number that has no value can have any value then, and the bytes that have one keep it (`carrier_in`, in [`Loose.v`](../theories/Loose.v)).
Nothing is known about the other bit-fields next to it after that. `new_bits_go_on`, in [`CheckLoose.v`](../tests/canon-c/CheckLoose.v), proves that there is such a step for every bit-field in new memory, and `new_bits_stuck` that CompCert has none.

A run still stops if a part of a pointer is in these bytes. That takes a union, or a pointer that was written over the structure.

## 1. Ownership errors are not all stuck states

A tempting shortcut is to say that every ownership error is a stuck state in
Clight, so that proving "accepted programs do not get stuck" is enough. That is
false:

| Error | Stuck in Clight? |
|---|---|
| Freeing a block twice | Yes. `extcall_free_sem` must load the block's size header, and that load fails after the first `free`. |
| Reading or writing freed memory | Yes. The block has no permissions left. |
| Comparing a dangling pointer, even with `NULL` | Yes. `Cop.v` requires the pointer to be (weakly) valid. In the runs described above, a comparison goes on. |
| Using a pointer after moving it, while the block is live | **No.** A move is an ordinary copy, and both copies work. |
| Holding or copying a dangling borrow | **No.** Only accessing it is stuck, and in CompCert also comparing it. |
| Using a resource after returning it to a pool or arena | **No, in general.** The underlying block is still allocated. |
| Dropping twice through an API that nulls its pointer | **No.** The second drop does nothing. |

So "moved" has to be a notion of its own, which Clight's state does not contain.

## 2. The theorems

### Ghost ownership state

Pair each Clight state with a ghost state recording, for each resource, whether
it is owned, moved or dropped, and for each borrow, which resource it came from.
The ghost state only observes: it never changes what the Clight program does. An
execution **violates** the discipline when it

- uses a resource through a pointer that has been moved from,
- drops a resource that is already moved or dropped, or
- uses a borrow whose resource has been dropped.

"Uses" means reads or writes through it, compares it, or passes it to a function
that expects a live pointer. Merely holding a stale pointer is not a violation.

Passing a borrow, or a pointer already moved from, to a function that takes
ownership is a violation as well.

Two choices made in the Rocq definition:

- **Ownership belongs to handles, not pointer values.** After a move, the old and
  new pointers are equal, so the ghost state records which handle each variable
  stands for. Copying a pointer gives a second name for the same handle.
- **Primitives are trusted.** For functions with a trusted signature, the monitor applies
  the signature and does not look at the body. All others are followed step by step.

**What the monitor does not see.** The monitor tracks local variables and temporaries. A pointer stored
through another pointer and loaded back is no longer tracked, so its misuse is not
seen (`escape_through_memory` in `Examples.v`). The same holds for global variables
and for calls to a primitive through a function pointer. Theorem A is therefore about
tracked pointers only. The checker rejects code that would create untracked copies, and calls
through a pointer that could reach a primitive. The next section says what is proved about that.

### Nothing escapes

[`Escape.v`](../theories/Escape.v) looks at memory, which the monitor does not. It relates each
resource to the block of memory that the primitive returned for it. For a program that `check`
accepts, at each statement of a function that is followed:

- **`nothing_escapes`:** every pointer to a tracked block, in memory or in a temporary of the
  running function, is in a variable whose handle is one of that resource. In memory, that is
  a local variable of a running function, never a global variable or the heap.
- **`no_access_after_release`:** the statement does not read or write the block of a resource
  that has been released, however it got the pointer. This statement mentions neither
  variables nor handles.
- **`live_not_released`:** while a resource is live according to the signatures, its block keeps
  all its permissions. So no function has released it, trusted or not.

They assume that primitives are **honest** ([`Frames.v`](../theories/Frames.v)): a primitive keeps
no copy of a tracked pointer, hands one back only where its signature says, and releases only
what it takes as `drop`. This is proved
for CompCert's `malloc` and `free` ([`Primitives.v`](../theories/Primitives.v)), so nothing is
assumed about a program that has no other primitives. For primitives with a body, the check
described next can prove it.

Limits:

- **A new resource that is delivered in a structure,** as `trust f(out) -> owned` says, is related to its block only if
  nothing else points to it: see [New memory in structures](#new-memory-in-structures). For other functions, the theorems do not cover
  its memory. Theorem A still does cover its handles.
- **After a function that changes what a variable owns,** such as `vec_push`, the same condition applies. For the ledger, the function releases
  the old resource and puts a new one into the variable. If the memory did not move, the new resource has the old memory. If the function
  meets the condition, the theorems follow the new resource in both cases. If not, they say nothing more about the memory
  that the variable held before or holds now. They still apply to all other resources, and
  the soundness theorem and the one about leaks apply as before.
- **A function may return the address of a variable,** or a pointer into it, as `memcpy` does, or a container that keeps elements in its structure. In a
  signature, `sig_echo` says so. The user does not write it: `echoing`, in `Tool.v`, sets it where the opposite is not proved. The program
  may then change the variable through this pointer, so it is not one of those that may hold tracked pointers (`hidden`, in `Checker.v`). A tracked pointer can only get into it by a call or by copying a
  structure from another variable. The theorems do not follow the resources that such variables hold (`unfollowed`). Theorem A covers them as before.
- **An allocator that hands out the same memory again is not honest,** because blocks of
  memory have to be new. This concerns pools and arenas.
- The first two are about accesses after a release. Accesses after a move are covered by Theorem A, not
  by these theorems. The memory is still valid then.

Working on this proof showed that the restrictions were not sufficient until then: a pointer
could be read back from a local variable as an integer, and released twice. The checker now
rejects that (`reject_load_as_integer` in `CheckerExamples.v`).

### Trusted bodies

[`Bodies.v`](../theories/Bodies.v) has a second checker, `bodies_ok`. It reads the bodies of
primitives, and gives every variable a class: which pointers it may hold, and whether it may
release them. `bodies_honest`
says that the primitives are honest if it accepts them. A call through a function pointer must
be fine for every function of the program that has the pointer's type.

[`CheckBodies.v`](../tests/canon-c/CheckBodies.v) applies it to Canon-C's six wrappers for one
type, unmodified. All are honest. One assumption is left: that `fprintf`, `fflush` and `abort`
are honest too, because the wrappers call them when a precondition fails. In the programs that the first checker accepts there, code outside the wrappers never accesses
released memory, and nothing releases a live resource.

So a signature that says `borrow` or `move` for a function that releases is found out. What this
check does **not** prove about a trusted function:

- **That it does what it should,** such as releasing what it takes as `drop`. A
  [third pass](#promises) does.
- **What it does with memory that its caller does not track.** It could release a block that it
  allocated itself, and then read it.
- **What functions of the C library do with pointers that their signatures call `untracked`.**

The class of a variable is the same for the whole body, so this check knows nothing of the order
of statements. [`Inside.v`](../theories/Inside.v) follows it, in a second pass that uses the same
classes. At each statement it knows how much may have been released: nothing, only what a
variable held whose address was passed as `drop`, or anything. It also knows some pointers that are
still valid; see _Moving the memory_ below. If it accepts the bodies, then in
every run of a trusted function, complete or not, the function and those that it calls only
access a tracked block, or hand it to a library function to use,

- if the caller gave it to them to use: its parameter is not `untracked`; and
- while the block still has every permission that it had when the call began.

So they do not read or write a resource after releasing it, and do not release it twice.
`touches_only_live` puts this together with the first checker: in a program that it accepts, a
trusted function touches a resource only if that was live when the call began and has not been
released since. Canon-C's six wrappers all pass. One thing is assumed here, of library functions such as `fprintf`:
that they do not move tracked pointers around in variables that they were not given to use. The `misuses_`
functions of [`leaks.c`](../tests/canon-c/leaks.c) do not.

This pass is strict. After a release it lets a function access only its own variables, global
ones, and the variable that held what was released, as in `free(o->ptr); o->ptr = NULL;`.

The check cannot prove a function that returns a pointer to a new resource: that has to be
a claim, checked by the first checker. It can prove that a constructor that returns a structure is honest. Whether the
theorems about memory follow the new resource is the subject of [New memory in structures](#new-memory-in-structures).

**Containers.** [`containers.c`](../tests/cli/containers.c) has the functions of a small vector, right and wrong. What they needed:

- *Types.* A number of 32 bits or fewer is never a pointer, and in `items + i` only `items` can be. A 64-bit number can be a
  pointer in Clight, because `(size_t) p` is `p` itself. So that `return v->len` can be accepted, there is an invariant: the 64-bit number
  fields of a local structure never hold a tracked pointer. [`Numbers.v`](../theories/Numbers.v) says which bytes these are.
  Both checkers refuse to store a tracked pointer there, or to pass one as a 64-bit number. Fields of structures inside structures are included.
  Nothing is known of arrays and unions, or if the structure is read with another type.
  The same is known of the unused bytes between fields, and of smaller numbers. So a structure without pointers brings none
  when it is copied: [`copies.c`](../tests/cli/copies.c).
  [`lengths.c`](../tests/cli/lengths.c) has functions that keep to this, and some that do not.
- *Emptying a structure field by field.* A function that writes to its argument must not leave an old pointer there. So
  `writes` follows which bytes of it have been overwritten, and requires all of them when the function returns. After
  `if (!v) return;` nothing is required, because there is no structure. A call or a loop forgets a part, but not the whole.
- *Helpers.* Functions that trusted ones call, and that have no signature, are tried with several signatures, in `Trust.v`. The first ones
  assume nothing about the arguments, so `&local` can be passed.

- *Moving the memory.* After a function with `update`, the variable may hold new memory, or what it held before if nothing had
  to move. Which one it is depends on the run, so this pass does not say: unless the function is
  [followed](#new-memory-in-structures), `Escape.v` _forgets_ the resource at the call. What is proved is that the old block is nowhere else. `realloc` has no body, so that it returns its
  argument or releases it is an assumption.

  The second pass must show that the function itself uses only the new items. After such a call, it remembers
  which pointers are valid: some temporaries, and some bytes of the variable. A pointer is valid if its block has not been
  released since the function was called. After `p = realloc(v->items, n)`, that is `p`, and nothing in `v`, until `v->items = p`. If
  `p` is null, nothing has been released. This is known in the branch after `if (!p)`. A function with `update` must return with
  valid pointers in all pointer fields, or without having released anything. Its callers rely on that. For a `char **`, the variable itself is the only such field (`slots`). If `slots` lacks a pointer of the type, the function fails (`own_all`).
  A field where the function has stored something new holds no pointer that is followed (`Fresh`). So it stays valid when the old memory is released later, as in `old = v->items; v->items = p; free(old);` (`untracked`). What a function
  leaves behind is `settles`, in `Known.v`. For functions without a definition it is assumed.
  After a function with `clear`, or one that fills the variable (`out`, `-> owned`), nothing more is needed: by the first pass, no tracked pointer is left there, as the signature names
  no argument that one could come from. So all pointer fields are valid (`refreshes`), and the variable can go to the next function.
  In the other order, a function with `clear` calls one that updates the variable. What that leaves there is new, or was in the same variable before, if the callee is given nothing else that it could keep (`only_itself`, in `Bodies.v`). So no pointer is
  copied. Whether an old pointer is still there at the end is checked as before: the last call must clear the variable.

- *A part with only numbers.* In `point_init(&d->at, x, y); buf_init(&d->body);`, the first call gets a pointer into a structure whose pointer field may still hold anything. The
  second pass normally asks that everything that the callee could reach from there is live, as a signature does not say which part it uses. [`Direct.v`](../theories/Direct.v)
  finds functions that dereference only their arguments and their own variables, never a pointer that they read from memory or got from a call, and that call only functions like that. By `direct_touches`,
  they access no block but those that their arguments point to, and global variables. So for these, it is enough that the arguments themselves are valid.
  That such a function leaves the pointer beside its part alone is proved by the third check: see `clear_of`, in `Promises.v`.

- *Appending from a pointer.* `extend(v, src, n)` copies from `src` after `v` may have moved. If `src` pointed to the old items, that
  would be a use after release. But the monitor looks at the arguments from left to right. It sees that the
  call may release what `v` holds, and then that `src` is used. So it stops if both are the same resource, and the first checker accepts no program in which
  that can happen. `pass_apart`, in `Inside.v`, proves it, and the second pass relies on it (`parted`). Calls between trusted functions are not seen by the
  monitor, so there the second pass checks it.

  Canon-C's version also works if `src` points into the vector: it then changes `src` to point to the new items. So one variable
  holds first the caller's pointer and then one into the structure. The class `Mixed`, in `Bodies.v`, stands for that.

- *Pointers into the argument itself.* If `sig_echo` holds, the result of a call may point into the argument's own block, also if that is a variable whose address was
  passed. `rp_result`, in `Frames.v`, then allows it, and the class `Echo` stands for such a pointer in the caller.
  [`inside.c`](../tests/cli/inside.c) has a container with elements in its structure, used well and badly.

- *Updating a structure inside.* The variable that a function updates may be a part of a larger structure, as in `buf_set(&d->body, n)`.
  `co_target`, in `Frames.v`, says what the function may then rely on: every other byte of that structure is known to hold a number
  (`holds_only`), so the only tracked pointer in the block is in the part that it gets. The caller has to show this for each such call (`to_inner`, in `Bodies.v`),
  from the type of the whole structure. All bytes in the passes are counted from the pointer that the function got, not from the start of the block.
  [`inner_updates.c`](../tests/cli/inner_updates.c) has such functions, right and wrong.

  The monitor does the same for `buf_set(&d.body, n)`, where `d` is a local variable: the handle of `d` is replaced, as if the call had filled all of `d`
  (`out_var`, in `ClightMonitor.v`). This is only right if there is no other pointer in `d`, and `fills_all`, in `Numbers.v`, checks it
  (`out_target`, in `Escape.v`). [`local_inner.c`](../tests/cli/local_inner.c) has examples.

  The part can also be a pointer field, as in `text_set(&d->body.data)` with a parameter `char **s`. Then there may be numbers right after `*s`, and the type of `s` does not tell the function so. If it did `s[1] = t`, a tracked pointer would be in a number.
  So `holds_only` only says that `*s` itself is no number, and a function may only store a tracked pointer exactly where `s` points (`spares`, in `Bodies.v`, and `spares_new`, in `Filling.v`).
  [`field_addresses.c`](../tests/cli/field_addresses.c) has examples.

- *Appending to itself.* A signature can allow such calls, with the mode `POverlap`. The monitor uses these arguments before it looks at the others, so they
  must be live when the call begins, but the same call may release them. `parted` says nothing about them. So the second pass has to
  show that the function uses them only while nothing that they may point to can have been released. This works if the function copies first.

  It does not work for Canon-C's `dynvec_extend`. To assume instead that this function is careful in every call would be wrong: called with a vector whose
  `cap` is too small, it reads released memory, and a theorem with a false assumption says nothing. So for functions like this (`only_spaced`, in
  `Tool.v`), the pass is run as if the signature said `PBorrow`, and `report_touches_only_live` covers only calls in which the arguments do not overlap
  (`spaced_out`, in `Inside.v`). The tool lists these functions. If another function passes its own `overlap` argument to one of them, it is one of them, too.
  [`extending.c`](../tests/cli/extending.c) has such functions, right and wrong.

- *Several pointers.* A function that clears a structure with two pointers releases both, which is only right if they differ. `singled` says so: no two fields of the variable hold the same tracked pointer. The second pass starts with this as the fact
  `Distinct`, keeps the other fields valid when one of them is released (`others_left`), and checks it for every call that it sees (`apart_ok`). `report_touches_only_live` has it as a hypothesis for the functions in `need_different`. For the callers that
  this pass does not check, nothing is proved. `cli/slots.ml` searches the program for stores that could make two fields the same. It is not verified, so the tool still lists the hypothesis as assumed.
  That both are released is proved (`delivery_covers`): after `free(p->name)`, a load of `p->mail` that succeeds gives what was there before (`softs` in `Promises.v`), because `free` writes nothing.
  In the same way, `malloc` and `free` keep what is known of the fields that were already assigned (`primitive_at`).
  A function that fills several fields, or replaces one, is read by `Inplace.v` in a third way: each field that is not a number is a variable of its own (`split`). This is only done if the function uses the structure field by field (`all_by_field`), because
  otherwise something could happen to a field that the reading does not show. The checker first tries with one variable, as before. The theorems `check_in_place_sound` and `leaks_in_place_sound` hold for both readings, but in the second one `held_before` says nothing about what the
  fields held at first. That this is released is proved by `renewed_in` and `delivery_covers`.
- *Releasing what was just stored.* A function with `out` may only release what its signature gives it, but if its second allocation fails, it has to release the first, and by then that is in `p->name`. `writes`, in `Bodies.v`, knows which bytes of
  the variable for the result were written on every path. If the function gets nothing that it could store there (`fills_new`), what a written field holds is new or `NULL`, never a pointer that is tracked for the caller, and it may be released (`releases_now`, `filled_right`).
  The second pass uses this, too: such a release does not change what it knows about the caller's memory (`self_stored`, in `Known.v`). That the function does not use the memory afterwards, release it twice or leave the pointer behind is checked by the reading of `Inplace.v`, as for its
  other resources. The first two passes only speak about memory of the caller, so they cannot see this. If another function did the storing, then `check_own` does not see it either: it takes what is in the caller's variable for the caller's. So a function that calls such a function, and reads
  a pointer from memory itself, has to pass the check of `Inplace.v` (`others_fill` and `fetches_in`, in `Tool.v`). This is a part of `containers_proved`.
- *Reading it into a variable first.* In `*s = 0; for (;;) { old = *s; *s = malloc(8); free(old); }`, what is released was read before the next pointer was stored. The class of a variable is the same everywhere in the function, and what `*s` holds when the function is called can be anything.
  So `old` may only be `Clean`, the class of variables without a pointer that is tracked for the caller, if `writes` finds at each assignment `old = *s` that `*s` was stored before (`reads_now`). `infer_function` tries this for one variable after the other, and does not do it where the check would fail.
  So a function that only looks at the first value is accepted as before. `written_set` proves that the class is right.
- *Using what was just stored.* After `b->data = malloc(n)`, `b->data[0] = 0` writes to memory that no signature mentions. The second pass has a fact for this, `Fresh`: these bytes of the variable for the result hold no pointer that is tracked for the caller. It holds after storing something new or `NULL`
  there, and after a call that leaves only new memory there (`refreshes`). It is lost when something else is stored through the variable, or if another function could change it. An access through such a field is not one to the caller's memory (`mine_ok`). A loop that does not keep
  these facts is checked again without them.
  After `t = b->data`, the same is known of the variable `t` (`Ours`), until it gets another value. `lasts_set` and `lasts_called` prove this. It is not lost when `b->data` changes, because it only says that `t` does not point to the caller's memory.
  That `t` is not used after `free(b->data)` is checked by the first checker, or by `Inplace.v`, as above.

- *Handing out the old memory.* A helper like `grow(t, n, &old)` releases nothing. It puts new memory into `t`, and the old pointer
  into `old`, which the caller frees later. If `grow` left the pointer in `t` as well, `free(old)` would release
  what `t` still holds. So `settles` has a clause for such helpers: when one returns, `t` or `old` holds no
  tracked pointer. The caller only knows that one of them is empty, not which one, and that is enough: `free(old)` either releases
  nothing, or `t` holds nothing that could be released. In the helper, the second pass shows it with two facts, that `old` is empty,
  as after `*old = NULL`, or that the fields of `t` have been overwritten by a new pointer. Memory from `malloc` that the function
  has just allocated is not tracked by its callers.
  [`detached.c`](../tests/cli/detached.c) has such functions, right and wrong.

#### New memory in structures

When `malloc` returns, `Escape.v` learns the block of the new resource from the returned pointer. A constructor like `vec_with(8)` returns
a structure instead, and `push` leaves new memory in one. `Escape.v` can then learn the block from the variable: whatever new block it
points to belongs to the new resource. That is right only if nothing else points to such a block. In

```c
vec bad(size_t n) { vec v = { 0 }; v.data = malloc(n); last = v.data; return v; }
```

the global variable `last` does, and that could be used after the vector was freed.

[`Filling.v`](../theories/Filling.v) proves the condition from the body, with a check that runs next to the first one. When the
function returns, memory that is new since it was called may be pointed to

- from the variables that its signature lets it fill, but not from a number in them;
- by the returned pointer, if the signature says `owned` or `move`, or says nothing about a pointer that is returned, as for helpers;
- from nowhere else.

For each variable of the function, the check says whether it may hold such a pointer, and refuses to store one anywhere else.
`fills_packs` puts this together with the first pass. `Escape.v`, `Leaks.v` and `Inside.v`
take the set of functions for which it holds as a parameter, and their theorems follow what these leave behind.
After `push`, the new resource gets the new blocks that the variable points to, and the block of the
old resource if the variable still points to that.

What limits it:

- *Functions without a body are assumed to do the same,* `realloc` for example. Here, `realloc` may return
  new memory or its argument. For `fprintf`, the assumption says that it leaves no pointer to new memory in the program's memory. A buffer that a C library allocates for
  a stream counts as part of the library, not of the memory of the program.
- *New memory that points to other new memory,* as in a linked list, is refused: storing a new pointer
  on the heap is one of the stores that the check does not allow.
- *A function that only a claim describes* needs none of this: the monitor sees what it allocates.

[`filling.c`](../tests/cli/filling.c) has functions that meet the condition, and some that do not.

#### Promises

[`Promises.v`](../theories/Promises.v) proves what a trusted function must do. If a call returns, then

- it has released the resource that it took as `drop`;
- it has returned the pointer that it announced as `move`, or stored it in its result.

This check follows one pointer through the body: the argument itself, or one in the
structure that the argument points to, at a known offset. It can be in a structure inside. A place is a variable, or what an argument points to, with an offset (`cell`). At each statement it knows which variables and structures
hold the pointer, and whether it has been released. It knows that the pointer is not null, so
it does not look at the branch where a precondition fails. The result of `t && t->data`, which Clight keeps in a number, is followed too. That is why no signature needs to be
trusted, not even for `abort`. The proof does use two axioms of CompCert that the other theorems do not
need, `external_functions_properties` and `inline_assembly_properties`. They say that functions without a body
respect CompCert's memory model, so that memory that was freed does not come back.

Once the resource has been released, the first promise is kept, whatever happens next. So where a path that has released it meets one that has not, only what is known on the second one matters (`merge`): after
`if (n > 0) buf_set(b, n);`, the old memory is gone, or still in `b`. Then `buf_clear(b)` completes the promise on both paths.

`owned_Widget_drop` calls a function that it is given. So its promise has a condition: that
function must release its argument. `drop_releases` in
[`CheckPromises.v`](../tests/canon-c/CheckPromises.v) states it for Canon-C's code, and
`drop_with_widget_free_releases` removes the condition for the function that the tests use.

_Released_ is about memory here, not about signatures: the header that C's `malloc` puts before the
resource does not exist any more. That is what `free` does in CompCert's semantics. Memory never comes
back there, so the resource cannot be released again.

These theorems speak of the pointer that is in the structure when the wrapper is called. That it is the
one that was wrapped is a matter of the whole program: see [Leaks in memory](#leaks-in-memory).

The check knows little about memory. After an assignment, it only remembers what was written there, and what is beside that place in the same structure, at
a known offset (`clear_of`). So a wrapper that first stores the pointer in its result and then changes another structure
cannot be proved. The place can also be outside of what the function was given: in `point_init(&d->at, 0, 0)`, the pointer `d->body.data` is 8 bytes after `d->at`, and
`distances` collects such numbers from all calls in the program, to know what to try. Nor can one with a `goto` that is [not replaced](#goto).

#### Updates

`push` promises nothing about the pointer in the structure: it may leave it there, or put a new one there and release the
old. Which one depends on the run. [`Updates.v`](../theories/Updates.v) proves that it is one of the two. Its check
follows the old pointer like the one for promises, but keeps a list of possible states. A call of `grow` gives two:
one where the pointer is still in the structure, and one where its memory has been released. A return must be right in
every state. It knows four kinds of helpers, for the structure `v`:

- those that leave the pointer in `v`;
- those that leave it there or release it, such as `push` itself;
- those that leave it there, or store it where another argument points and return 1, as in
  `if (!grow(v, n, &old)) return 0; ... free(old);`
- those that return `NULL` or the pointer that they were given, or have released it. For `realloc`, which has no body, this is
  assumed. For a function of the program it is proved.

To know that the pointer is still in `v`, the check must know that nothing overwrites it. An assignment or a call can only do so
if it has a pointer to `v`, and the [classes](#trusted-bodies) of the first pass say where pointers can come from. So
the file also proves, for each function, that it changes no variable of its callers that no argument points to. For functions
without a body, `external_framed` derives this from CompCert's `external_functions_properties`: a call does the
same if there is a block that it cannot reach, and does not change that block. Nothing new is assumed.

[`Renewals.v`](../theories/Renewals.v) checks all functions of a program together, trusted ones and helpers. It starts
with everything that they could do, from the types of their parameters, and drops what fails until the rest holds.
`renewals_sound` is the result. [`renewing.c`](../tests/cli/renewing.c) has functions that release the old memory, and
some that lose it, always or only in some runs.

[`Trust.v`](../theories/Trust.v) runs the first check for any program, as the
[command-line tool](command-line.md#what-a-verdict-means) does, and then the second pass. It finds the functions that the
primitives may call and gives them signatures, and gives up on what fails. `trust_sound` says that
only the functions it lists are assumed to be honest, and `trust_careful` says the same of the
second pass.

#### Functions that get a container

A function such as `bool fill(vec *v, int n)`, which calls `push(v, i)` in a loop, gets the address of a variable of its caller. The monitor cannot
follow this variable into the function, because it tracks variables and not addresses. So for the monitor such a function is a primitive, as
trusted ones are. But nothing is assumed of it. `judge_containers` in [`Tool.v`](../theories/Tool.v) accepts its claim only if two things hold:

- All the checks above succeed for it, so that it is in no list of assumptions.
- `check_own` succeeds. The checks above are about the caller's resources. They do not see a function that uses its own buffer after freeing
  it. So the first checker also goes through the body, and takes everything that comes from the parameters for untracked. It has a flag, `inner`, which allows
  the function to pass such an address on to be updated, and to give away what it got.

`check_own_sound` says that then no run of a call reaches a violation, whatever the arguments and the memory are. Its proof is that of `check_sound`, for runs that
start at any call instead of at `main`. `containers_proved` puts both together.

**Functions that store in the container themselves.** For `b->data = t`, `check_own` fails, because a tracked pointer leaves the variables that the monitor knows. So
`check_in_place`, in [`Inplace.v`](../theories/Inplace.v), checks another body: `*b` is written as a variable `b`, which owns something new at first if the function gets something in it, and before each `return` this is used once more.
The function itself is not changed. It is not proved that both bodies do the same with memory. That is not needed for what the theorem says, because the monitor decides what to do from the statements only, never from memory. So a run of the
function can be watched through the statements of the other body. [`Outline.v`](../theories/Outline.v) has the steps that a run can take if one only looks at the control flow, and `good_outline` in
[`Checker.v`](../theories/Checker.v) says that the first checker's invariant holds along all of them. `seen_step` matches each step of the real run with one or more of the other, and
`check_in_place_sound` puts this together: `watched_in_place` holds, in every call. `containers_proved` has it as another case of its second part. 

**Wrong pointers in a container.** `stores_stray` is only a search: it says nothing about a pointer that it does not know. [`Stores.v`](../theories/Stores.v) has a check in the other direction, which passes only if every pointer that the function assigns to
memory is one to release. It looks for a set of temporaries that only ever get such pointers. This does not depend on the order of the statements, so the proof needs no paths: the invariant is that each temporary in the set holds nothing yet, or such a pointer.
`to_release` lists what these are, and `stores_sound` says it for each assignment in each call. `containers_no_strays` has it for the functions that the tool accepts, together with the case that such a function calls itself. The same check, with `return a` in place of assignments, is for functions with
`-> owned`: `returns_sound` is about the value that the call returns, and `results_right` has it for the tool. It is only reported, because a function may return a pointer that another function of the program moves back.

Next to the temporaries, the set has places in local structures: a variable, and where in it the pointer is. Here the invariant is about memory (`kept`): only the function itself has the address of the variable, and what is in the place is such a pointer, or nothing yet.
An assignment stores such a pointer there, copies one from another such place, or is to other bytes (`kept_assign`). For calls (`kept_call`), [`Reach.v`](../theories/Reach.v) says that the variable stays as it is if the call did not get its address, or only
gave it to functions that do not write through it. Otherwise the signature must say that the call leaves something to release in it. This needs a memory in which no pointer is already to a block that does not exist yet (`calm`). `calls_calm` says that this is so in each call of a run.

Leaks need a little about values: a copy of a temporary has the same value, a tested temporary is not null, and what is passed or returned is what the temporary holds. `told`, in [`Leaks.v`](../theories/Leaks.v), is a step with
only that, and it is all that the invariant for leaks needs (`settled_step`). These facts are the same for both bodies, because `b` itself is never one of these temporaries (`seen_step`). So the search for leaks goes
through the other body. It owes what the container holds at first, if the claim is `clear`, and the variable may still hold something at a `return` if the claim has `-> owned`. For `update`, `renewals_sound` already says that every pointer in the container is still there at the end, or was released, and `keeps_word` rejects a function without this proof. `place_no_leaks` says both. `leaks_in_place_sound` says that this misses nothing: `nothing_lost` is
about the moment when the call is about to return. For `if (!b->data)`, memory matters after all: `still_held` says that the container still has the pointer that the caller left there. This is so until the first assignment or call, because the function does not change `b`
(`kept_step`), so the test cannot find null then (`way_kept`). `place_no_leaks` is the same for the tool.

If `check_own` fails for a function without parameters, there is one more way. `stays_inside`, in [`Exact.v`](../theories/Exact.v), runs it from an empty memory. If this run gets to its end, then
`run_stays_inside` says that no call of the function, in any run of the program, gets to a function without a body or to a compiler builtin. So nothing is allocated or released during the call, except variables. It does not say that the call never gets stuck,
for example at a null pointer: as elsewhere, that is not what Verown checks.
Nothing in this run is known about a pool that the program has itself. So `runs_inside`, in [`Tool.v`](../theories/Tool.v), also looks at every call in it that has a signature: nothing may be given, taken or
replaced there (`gives_none` in [`Pools.v`](../theories/Pools.v)).

If the run does call `malloc` or `free`, `runs_by_memory` uses the run of [`Heap.v`](../theories/Heap.v). In that run, a read that fails only gives an unknown value, so a use after `free` would not stop it. So
[`Alive.v`](../theories/Alive.v) checks every state: each address that is read or written, and each pointer in the arguments of a function without a body, must be known, and must not be in the list of blocks that were
released before. The proof relates the run to a real one by a memory injection, as before, and needs one more fact: only one block of the run is mapped to each new block of the real memory. Then a real access to released memory
would be one in the run, too. `run_minds_memory` says, under the assumptions `as_in_C` and `texts_stay`:

- what a call uses is new since the call began, or a global variable;
- what it releases is new since then, and not used later in the call. As `free` uses its argument, this includes a second `free`;
- when it returns, everything that it got from `malloc` and `realloc` was released.

What the memory checks needed for this: an update of the same variable after another one, also in loops; that freeing memory that the function allocated itself
leaves the container valid; that a function that passes its variable to `vec_free` leaves no old pointer in it; and in `Updates.v`, to merge only states that agree on
where the old memory is.

**Two containers.** `append(vec *to, const vec *from)` pushes to `to` and reads `from->data` in between. After the first push, the check only knows that what `to` held may be gone.
But `from->data` is not part of that: the monitor sees `to` released before `from` is used, so it rejects a call in which both give access to the same resource (`parted` in `Inside.v`).
What remains is that `from` could point to the same variable as `to`, and that the pointer in it is a new one. `was_there` shows that a resource of the caller
that is found there was in that variable when the call began, if what the function leaves in `to` can only come from `to` itself. So the function does not release it. The fact `Lasts x` keeps
this for a pointer in a local variable.

[`helpers.c`](../tests/cli/helpers.c) has examples.

### The first checker

`check` in [`Checker.v`](../theories/Checker.v) runs the monitor along every path of
each function, and finds an invariant for each loop. It can do so because the ghost state never
depends on memory.

- **Accepted:** assignments, `if`, [`switch`](#switch), most uses of [`goto`](#goto), [`setjmp`](#setjmp) outside of loops, loops with `break` and `continue`, `return`, and
  direct calls to functions that have a signature.
- **Rejected:** `goto` back to an earlier label or into a loop, and calls to functions without a signature, unless they are [small](#small-functions-without-a-signature).
- **Rejected because the monitor cannot follow it:** storing a tracked pointer
  anywhere but in a local variable, storing it in a local variable whose address leaks, and keeping two resources in one structure.
- **Pointers inside an object:** in `t = s->next`, the monitor makes `t` a borrow of the resource that `s` stands for (`fetch`, in `ClightMonitor.v`). So Theorem A
  says that `t` is not used after that resource is released, and `Accepted` covers a function that walks a list or returns `s->name` as a borrow of `s`. The same happens
  for arguments of calls and for returned values. What the pointer points to is another matter: `Escape.v` proves that it is not the block of any resource, as the memory of a resource
  never holds a tracked pointer. So nothing is known about who else may release it. Storing such a pointer in memory is rejected, also in a local variable whose address is taken, because the monitor would forget it.
- **Copies of structures:** in `r = *s` and `r = v.items[0]`, the monitor sees a use of the memory that is read. The copy does not
  stand for that resource, so it may be used for longer. That is right because the memory of a resource never holds a tracked
  pointer, as `Escape.v` proves. The checker also requires that the structure has no pointers, as the monitor would not know that they are borrowed.

### Switch

The checker does not look at the value that a `switch` tests, so any of its cases can be chosen. It checks the code from each
`case` on, through the ones after it until a `break`, as C does. If there is no `default`, it also checks what
happens when no case is chosen. Then it goes on after the `switch` from each state in which it can end,
[joined](#many-paths) where possible. A `continue` in a `switch` goes to the loop around it.
This is for a `switch` that is not [written as `if`s](#conditions-that-are-tested-again) before.

The other checks do the same: for [leaks](#leaks), and those for trusted functions. `exec_entries_pass` in
[`Checker.v`](../theories/Checker.v) proves that no case is missed, and all theorems cover `switch`.

There is one limit. A trusted function with an `out` parameter must write all of the variable, so that no old pointer is left in it. If a
`switch` does that, each way through it has to do so. If only some cases do, the function cannot be proved, unless
all of the variable was written before the `switch`, or is after it. [`switches.c`](../tests/cli/switches.c) has examples.

### Volatile variables

CompCert turns each access to a `volatile` variable into a call of a builtin. The checks do not know these builtins. Instead,
[`Plain.v`](../theories/Plain.v) rewrites the program before it is checked. With `?` for any value from outside:

| In C | What is checked |
|---|---|
| `t = x;` | `if (?) t = x; else t = ?;` |
| `x = v;` | `if (?) x = v;` |

The two ways are the two things that CompCert's builtin can do. If the variable is declared `volatile`, something outside the
program can change it: a read gives any number, or the address of a global variable that other files can see, and a write is not seen
again. If it is ordinary memory that is accessed through a pointer to `volatile`, as when memory is wiped before its
release, these are an ordinary read and write.

`plain_covers` proves that every run of the original program, in CompCert's semantics with [more arguments](#variable-arguments), is a run of the rewritten one, through the same
memory, up to two assumptions: one below, and one about [functions that are only called by name](#functions-that-are-only-called-by-name). So the theorems about the rewritten program hold for the original. If the original stops because it accesses
memory that is not there, then the rewritten one can go up to this access, and the theorems say that it is not
a released resource. `program_of_covers` says this for what the tool does with a file.

- *Reads of a `volatile bool`* are assumed to give 0 or 1. The theorem covers a run up to the first one that does not. C gives
  such a value no meaning either.
- *A value from outside is never tracked.* A tracked pointer cannot be stored in a `volatile` global variable, and what is read
  from any `volatile` variable cannot be released. So `int *volatile p = malloc(4); free(p);` is rejected, although it is right.
- *Names.* The proof needs that no local variable in memory has the name of a global one that other files can see. `clightgen` gives
  such variables other names. If a file has one anyway, reads of 64-bit `volatile` numbers and pointers are not rewritten there, and the function is rejected.

The other builtins that are statements in Clight stay as they are, and are reasons to reject: `__builtin_memcpy_aligned`, inline
assembly, `__builtin_sel` and CompCert's annotations. All others are ordinary calls, and need signatures. `va_copy` is
turned into one: see the next section.

### Variable arguments

`clightgen` writes the call `printf("%d", x)` with two arguments, and with a function type that lists only the first. CompCert's formal semantics
evaluates exactly as many arguments as the type lists, so it has no step here, and a run stops. (CompCert's compiler does translate such calls.)

**Until this was found, the theorems said nothing about what a program does after its first such call.** The tool did check that code,
but the proof did not cover it, and this page did not say so. The proof needed one more check, in the bodies of trusted functions. No program
in the tests that was accepted before is rejected now. Every test program of Canon-C has such calls.

`full_step`, in [`Loose.v`](../theories/Loose.v), adds the missing steps. If the function's type is variadic, a call can have more arguments, and each is
converted to some type. All theorems are now about runs with these steps. `more_arguments_stuck` and
`more_arguments_go_on`, in [`CheckLoose.v`](../tests/canon-c/CheckLoose.v), show the difference.

- *A function without a body* gets all the arguments. What is [assumed](#nothing-escapes) about `printf` and the others now includes calls with more arguments.
- *A function with a body* gets only those that it has names for. It finds the others with `va_start` and `va_arg`, which have no body. So in the theorems,
  `va_arg` can return anything that the assumptions about functions without a body allow. That it returns what the caller passed is not modeled.
- *Tracked pointers* can be among the additional arguments of a function without a body, if its signature ends with `...`, as that of `printf` does. For the
  monitor, this is a signature with 127 parameters, of which all but the first ones are `borrow`. A call can have fewer arguments, and the monitor looks at those that are
  there. So Theorem A covers `printf("%s", s)`: `s` is live. The assumption about `printf` is the same as for its first argument. 127 is the number of arguments that every C compiler must allow.
- *For a function with a body,* they can only be tracked if the function is trusted and its signature ends with `...`. Since the theorems do not say that `va_arg` returns what the caller passed, they would not notice if the function
  kept such a pointer. So the tool says that this is assumed. In a function with a claim, such a call is rejected.
- *Calls through pointers* are checked only if they have exactly the arguments that the type lists. Others are rejected.

`va_copy(b, a)` is a statement that copies 24 bytes in CompCert, which the checks do not know. [`Copies.v`](../theories/Copies.v) replaces it with a call of
`__builtin_va_copy`, a function that `clightgen` declares in every file and that nothing calls. In the rewritten program, this function does what the statement did,
and `copied_covers` proves that every run of the original is a run of the new program, with the same memory. So `va_copy` needs a signature, as
`va_start` does. That it keeps to it is trusted, not proved, although one could: it only copies those bytes.

### `goto`

The checks do not follow `goto`. Instead, [`Jumps.v`](../theories/Jumps.v) replaces each one with a copy of the code from its label to the end of
the function, before anything else is done with the program:

| In C | What is checked |
|---|---|
| `if (bad) goto done;`<br>`use(p);`<br>`done: free(p); return r;` | `if (bad) { free(p); return r; }`<br>`use(p);`<br>`free(p); return r;` |

This works if every `goto` of the function goes to a later label that is not in a loop or a `switch`. A `goto` can leave loops
and `switch`es, and copies can contain copies, as in clean-up code with several labels. Otherwise the function stays as it is, and is rejected.
So these are not supported: a `goto` back to an earlier label, as in `again: ... goto again;`, and one to a label in a loop, even from
the same loop. The copies are also limited in size, so that a function with many labels cannot make the program much too large.

`jumpless_covers` proves that every run of the original program is a run of the one with copies, with the same variables and the same memory.
It needs no assumption, except for those that the rewriting above and below makes.

### `exit`

For CompCert's semantics, `exit` is a function without a body that returns like any other, and no signature can say that it does not. So [`Ends.v`](../theories/Ends.v)
puts an endless loop after each call of `exit(...)`, `abort()` and a few others by their name, before anything else is done with the program:

| In C | What is checked |
|---|---|
| `if (bad) { free(p); exit(1); }`<br>`free(p);` | `if (bad) { free(p); exit(1); for (;;); }`<br>`free(p);` |

`ended_covers` proves that every run of the original program is a run of the one with loops, with the same variables and the same memory, **if these functions do not return**. The
assumption is part of what a run is: `ending_step` has no step from inside of one of them. A call through a pointer gets no loop, so for the checker it can return. If the program defines
a function with such a name itself, that one is treated like any other function of the program.

Calls of functions of the program that never return, such as a `die` that prints a message and calls `exit`, get a loop as well. Nothing is assumed about these. `ways_of` computes
how a body can end: by reaching its end, or with `break`, `continue`, `return` or `goto`. A call of a function that never returns ends in none of these ways. `never_returns` says that
a body can neither reach its end nor return. `found_ends` finds these functions, starting with those that call `exit` directly, and then checks the whole set once more. The proof
follows each running function: as long as it cannot return, neither can what is left of its body, so the call that it belongs to is never over.

### Functions that may fail to take something

A signature says what a call does, but it cannot depend on the result. So for a function with `into list if result`, [`Outcomes.v`](../theories/Outcomes.v) writes both outcomes into the program,
after all other changes:

| In C | What is checked |
|---|---|
| `if (!list_add(l, n)) {`<br>`  free(n); return -1;`<br>`}`<br>`n->value = 2;` | `ok = list_add(l, n);`<br>`if (`any number`) { taken(l, n); n->value = 2; }`<br>`else { free(n); return -1; }` |

`list_add` itself only borrows the item here. `taken` is a new function that does nothing. Its signature says `taken(borrow l, into l)`. So the checker does not need to know anything about results.

In the first branch, `ok` is not 0, and in the second one it is. The rewriting follows what this says about other variables (`truth`), and leaves out the branches that cannot
be reached. It writes the rest of the function twice, up to the last statement that depends on one of these variables (`region`).

`tried_covers` proves that every run of the original program is a run of the new one, with the same variables and the same memory: the one that goes to the first branch whenever the result is not 0. This needs
no assumption. `untried` lists the functions for which this does not work, because of how they call such a function, and the functions with such a signature whose address is taken. The tool rejects these.

What is trusted is the signature. For the theorems about memory, a function that keeps the item is not `honest`, as with [`into`](#things-that-are-put-into-others): the tool says that this could not be proved.

### Functions that return 0 if they stored nothing

A caller may only release what a function stored if the function says that it succeeded. If this is not known, each such caller looks as if it had a leak:

| In C | What is checked |
|---|---|
| `ok = fill(&b, n);`<br>`if (ok) free(b.data);` | `ok = fill(&b, n);`<br>`if (ok) ;`<br>`else if (b.data) for (;;) ;`<br>`if (ok) free(b.data);` |

The added test says that `b.data` is `NULL` if `ok` is 0. The rest is as for [conditions that are tested again](#conditions-that-are-tested-again), and a path that ends in the endless loop is never taken.

That is not assumed. [`Failures.v`](../theories/Failures.v) has a check for the function that is called: on each path to a `return`, either the result is not 0, or the field holds `NULL`. It goes through the body once and
keeps two facts: whether the field is known to be `NULL`, and which variables can only be 0 if it is. Both are forgotten in loops, and after calls and assignments that could write to the field. `enter_right` proves, for all runs of a
function that passes the check, that if it returns 0, there is a null pointer in the field. [`Failed.v`](../theories/Failed.v) adds the tests. `told_covers` proves that every run of the original is a run of the new
program, with the same variables and the same memory: when the call returns 0, the new program reads `NULL` and goes on.

### Tests of a field that was just stored

If there is no memory, a function may put the old pointer back:

| In C | What is checked |
|---|---|
| `b->data = malloc(n);`<br>`if (!b->data) {`<br>`  b->data = old;`<br>`  return 0;`<br>`}` | `t = malloc(n);`<br>`b->data = t;`<br>`if (!b->data) {`<br>`  if (t) for (;;) ;`<br>`  b->data = old;`<br>`  return 0;`<br>`}` |

The check for leaks follows variables, but not the memory of the caller. So it did not see that nothing is lost there. The added test says that `t` is `NULL`, too. [`Echoes.v`](../theories/Echoes.v) adds it to conditions that come directly
after the assignment, or after other conditions, in functions that read the field into a variable and store that variable there again. `echoed_covers` proves that every run of the original is a run of the new program, with the same variables and the same memory.

### Numbers that were just stored in a field

| In C | What is checked |
|---|---|
| `h.owns = 1;` | `h.owns = 1;`<br>`if (h.owns == 1) ; else for (;;) ;` |

A later `if (h.owns)` is followed as a [condition that reads memory](command-line.md#repeated-conditions), but only if there was a condition about the same field before. Now there is one, directly after the assignment. The new loop is never reached.
[`Stored.v`](../theories/Stored.v) adds this after assignments of constants, if a condition or a `switch` of the same function reads the field. `stored_covers` proves that every run of the original is a run of the new program, with the same variables and the same
memory. If the constant does not fit, the test is about what is left of it: after `c = 257;` for a `char`, or for a bit-field with eight bits, it is `c == 1`.

The same pass helps with conditions about several addresses. `if (p != a && p != b) free(p);` is written with a variable for the answer:

```c
if (p != a) t = (bool)(p != b); else t = 0;
if (t) free(p);
```

The leak proof does not know what `t` says about `p`. So the pass writes `if (p != b) t = 1; else t = 0;` after the first assignment. This changes nothing, but now there is one way for each answer, and `Outcomes` knows `t` on
each of them. This is only done in functions that compare a pointer with the address of a variable. `stored_covers` covers it, too.

After `memset(&h, 0, sizeof h);` the pass writes the same test for each number in `h` that the function asks for: `if (h.owns == 0) ; else for (;;) ;`. CompCert does not say what `memset` does, so here `stored_covers` needs a hypothesis about it, `leaves_zero`:
after a call with 0, each aligned integer in the cleared bytes is 0. The proof follows from the definition of the structure that the number lies in those bytes, also for bit-fields. The hypothesis is only needed if there is such a test, and the tool prints the numbers.

A structure can point to its own array:

```c
struct text { char *d; char room[16]; } h;
h.d = h.room;
if (n > 16) h.d = malloc(n);
...
if (h.d != h.room) free(h.d);
```

Now `h` holds its own address. `Checker` lets such a variable own nothing, because a program that has the address of `h` could read and change `h.d` with it. [`Rooms.v`](../theories/Rooms.v) puts `h.d` into a variable of its own, whose
address nobody can have. It does this if the function only names fields of `h`, and never uses the address of `h` or of `h.d`.

This is not true for every run in CompCert's semantics, where `h` is one block of memory and `h.room[-16]` can reach `h.d`. C does not allow that. So `roomed_covers` has a hypothesis about the program, `kept_apart`. In each step of each run:

- only an assignment that names the field can change it, or a call of `memset` that clears the structure;
- such a call leaves `NULL` in the field, and only a statement that names the structure makes it;
- if the field is in its own variable, then the step is also possible in a memory where something else is in the structure's field, and has the same result.

Nothing in the tool checks it. It is assumed for the listed fields, and the tool prints them. If no field is replaced, `kept_apart` is trivial, and the theorem is as strong as before.

`memset(&h, 0, sizeof h)` is written as `d = NULL; memset(&h, 0, sizeof h);`, with the variable `d` for `h.d`. So the checker knows what is in `d`, and if `d` owned memory, the leak checker finds that it is lost. CompCert says nothing about what
`memset` does: it is a function without a body. That is why the hypothesis has to say it. In the proof, `d` gets `NULL` before the call and `h.d` gets it after the call, so while `memset` runs, the two can be different.

In the proof, the new program first does the same steps in the same memory, except that it does not write to the field. Then the hypothesis moves these steps to the memory without the field. Two running functions have different fields,
because their variables are different blocks.

### Small functions without a signature

| In C | What is checked |
|---|---|
| `void drop(struct view *v) { if (v->owns) free(v->data); }`<br>`drop(&v);` | `if (v.owns) free(v.data);` |

[`Inlined.v`](../theories/Inlined.v) writes the body of a function into its callers. A parameter stands for its argument if the function does not change it and the argument's value cannot change, as for `&v`; then `*v` becomes `v`. Otherwise it is a new
variable of the caller, like the other variables of the function. `ren` and `flat` accept a body only if it sets each variable before it reads it: in the function, such a variable has no value, but in the caller, it could have one from an earlier call.
What comes after an `if` with a `return` is written into both branches.

`with_table_covers` proves that every run of the original is a run of the new program, with the same memory and the same variables of the caller. While the function runs, `inside` says where the values of its variables are. `inlined_all` repeats this with new names, for
functions that call others. The command-line tool chooses the functions and the names. The theorem holds for any choice: if a name is not new, nothing is replaced.

### Pointers that are replaced in a loop

```c
while (n > 0) {
  old = b->data;
  t = malloc(8);
  if (t) { b->data = t; free(old); }
  n--;
}
```

When the loop starts again, the field has either the old pointer or a new one, which this loop then releases in a later round. The program is not rewritten for this. Two things make it work.

The checker needs a loop invariant that covers both cases: the field owns some resource, whichever it is. In the first case, `t` is another name for this resource, and in the second one it is not. So `t` has to be given up, and not the field.
`match_states` in [`Invariant.v`](../theories/Invariant.v) compares the variables that own something first, beginning with the one that has done so for longest. Which invariant is proposed needs no proof: `instance` checks it.

The check for leaks follows the variables that hold the pointer of a resource. After `old = b->data` it does not know that, since it does not know what the memory of the caller holds. But the monitor says that `old` stands for the same
resource as the field. So each debt has a second list, `hands`, of variables of which only this is known. If one of them is released, so is the resource. If one of them is `NULL`, this says nothing. The theorems about leaks
in [`Leaks.v`](../theories/Leaks.v) are proved for this check.

### Parameters that point to a pointer

`int set(char **s)` is checked in the same way as `int set(struct buffer *b)`: `*s` becomes a local variable of the type `char *` (`own_pointer` in [`Inplace.v`](../theories/Inplace.v)). The two other checks that follow what is in a field also follow `*s`:
that what is stored there can be released (`certain` in [`Stores.v`](../theories/Stores.v)), and that it is still valid, for example at the start of a round of a loop (`alive` in [`Known.v`](../theories/Known.v)). The theorems are the same as for structures.

The second part also avoids wrong reports for functions that move a pointer and then move it back, as in `p = all + 16; free(p - 16);`.

### Functions that release their argument or give it back

After `t = realloc(p, n)`, it depends on `t` whether `p` still has to be released. No signature can say that to the monitor. [`Resized.v`](../theories/Resized.v) writes both cases into the functions of the program:

| In C | What is checked |
|---|---|
| `t = realloc(p, n);` | `if (`any number`) {`<br>`  t = realloc'(p, n);`<br>`  if (t == NULL) for (;;);`<br>`} else t = NULL;` |

`realloc'` is a second name for the same function. Its signature is `realloc'(drop p, untracked) -> owned`. In the first branch, `t` is not `NULL`, and in the second one it is, and nothing was called. An `if (t)` after this
is then a condition that is tested again, and the next section says what happens with it.

`resized_covers` proves that every run of the original is a run of the new program, with the same variables and the same memory. It assumes `resizes`: a call that returns `NULL` has changed no memory, and otherwise the result is a pointer.
C says this for `realloc`, except that `realloc(p, 0)` may release `p` and return `NULL`. While `realloc` runs, the new program is in the first branch, in the same call with the same arguments. So for the theorems about memory, the call uses `p` as before.
When it returns, the new program is in the branch that fits the result. The calls that the new program has made are then not the same: the second branch has none.

For the monitor, the result is new memory, and the old memory has been released. In C, that is so even if the address is the same. In the model, as for `malloc`, it means a new block.

Trusted functions, and those that they call, keep their calls of `realloc`: the proofs about them follow [what they renew](#updates) in their own way.

### Buffers in a structure

For the monitor, a structure in a local variable has one handle. That was too coarse for a buffer that grows, in two ways:

- *Numbers.* `n = b.len` gave `n` the handle of `b`. After `free(b.data)`, `n` was a name for released memory, and storing it was rejected. Now a number field has no handle (`roots`, in
  [`ClightMonitor.v`](../theories/ClightMonitor.v)). In Clight, a 64-bit number can be a pointer, so this needs the invariant about [number fields](#trusted-bodies). `eval_origin`
  uses it: a value that is read from such a field is not a tracked pointer. The field must have the type that the structure gives it. If the program reads it with another one, the checker does not let the variable hold
  tracked pointers (`derefs`). Fields in a union keep the handle.
- *Replacing the pointer.* `b.data = t` was only allowed if `b` had no handle, or that of `t`, because other fields may still have the old pointer. If all other bytes of the structure are numbers (`sole`, in
  [`Numbers.v`](../theories/Numbers.v)), there are no other pointers, and the assignment is like one to a whole variable (`overwrites`). `replaced`, in [`Escape.v`](../theories/Escape.v), proves
  that every tracked pointer in the structure is new afterwards. The monitor needs the types of the structures for this. For the leak check, the variable stops being a name for the old resource.

The leak check also knows places in variables, each with its offset (`slot`). After `b.data = t`, the place of `b.data` has what `t` holds (`arrived`), and an assignment to `b.len` does not change that (`beside`). So a test of `b.data` says whether `malloc` failed.

### Conditions that are tested again

The checker does not know what a condition says. So it would follow four paths through `if (on) p = malloc(10); ...; if (on) free(p);`, and two of them do not exist.
[`Outcomes.v`](../theories/Outcomes.v) uses the same rewriting here:

| In C | What is checked |
|---|---|
| `if (on) p = malloc(10);`<br>`work();`<br>`if (on) free(p);`<br>`end();` | `if (on) { p = malloc(10); work(); free(p); }`<br>`else work();`<br>`end();` |

What is known in a branch is a list of facts: that an expression is 0 or is not, or that a variable has the value of an expression. [`Conditions.v`](../theories/Conditions.v) says what follows from them
(`truth_right`, `learned_right`). A fact is dropped when one of its variables is set. Before a loop or a `switch`, those about variables that are set inside are dropped, and the others hold in it and after it.

For a `switch`, [`Switches.v`](../theories/Switches.v) comes first. It writes a chain of `if`s, and the rewriting above does the rest:

| In C | What is checked |
|---|---|
| `switch (n) {`<br>`  case 1: p = malloc(10); break;`<br>`  case 2: f();`<br>`  default: g();`<br>`}` | `if (n == 1) p = malloc(10);`<br>`else if (n == 2) { f(); g(); }`<br>`else g();` |

A case that goes on with the next one gets a copy of its code, and what comes after a `break` in an `if` is only written on the ways that get there. `chained_covers` proves that every run of the original is a run of the new program, with
the same variables and the same memory. It also says that a run that is about to test `n` for the `switch` is about to test it for the first `if`: reading `n` can be a mistake, if it is in released memory. So a `switch` with nothing but a `default` stays as it is.
Which ones are rewritten is a guess again: those with another condition in the function about the same variables, or about one that is set in the `switch`.

Comparisons with constants, such as `state == 2`, are different conditions, but about one number. `impossible` keeps a lower and an upper limit for it, and makes the range smaller with each comparison
that is known: `n > 1` and `n < 4` leave 2 and 3, and `n != 2` then leaves 3. If no number is left when `n == 5` is assumed, too, `n == 5` is false (`in_range_right`). If only 2 is excluded between 1 and 3, the range stays the same: then the tool knows less than
it could, but nothing wrong. A variable that is set to a constant counts as `==`. The comparison can be one of 32 or 64 bits, with a sign or not, and only those of the same kind are put together.

This needs that an expression gives the same answer again (`steady_one`). In the [runs](#addresses) that the theorems are about, that is so for all calculations and comparisons of integers. A `size_t` can hold an address, and
then CompCert's semantics may give `len + 1 > cap` no meaning, but it has the same unknown answer both times. If it is compared with constants, the address counts as [one unknown number](#addresses). Of pointers, only whether they are 0 is a fact of this kind:
in CompCert's semantics, comparing two pointers may have a meaning while both blocks are there, and none after a release. So `p == q` is treated like something that is read from memory, as described next.

How much of the code is written twice is a guess, which needs no proof: up to the last `if` that is decided by the first one. If there is none, the `if` stays as it is.
So most functions are not changed at all.

Conditions that read a field need one more step, because an assignment or a call can change memory. Before the rewriting above, [`Fields.v`](../theories/Fields.v) puts the field into a new variable `t`:

| In C | What is checked |
|---|---|
| `if (s->ready) p = malloc(10);`<br>`*q = 1;`<br>`if (s->ready) free(p);` | `if (h) u = s->ready; else { t = s->ready; h = 1; }`<br>`if (t) p = malloc(10);`<br>`h = 0; *q = 1;`<br>`if (h) u = s->ready; else { t = s->ready; h = 1; }`<br>`if (t) free(p);` |

While `h` is 1, `t` is what the field contains. So `h` is set to 0 before everything that could change it. `h` and `t` are local variables, and what follows from them is found as before: without `*q = 1`, both `if`s ask `t`, and here they do not agree.
Nothing uses `u`. The field is read again only because the program does so too, and that is a mistake if it has been released.

If the field is a pointer, as in `if (s->name)`, then `t` and `u` only say whether it is `NULL`:

| In C | What is checked |
|---|---|
| `if (s->name) p = malloc(10);` | `if (h) u = (s->name == NULL); else { if (s->name == NULL) t = 1; else t = 0; h = 1; }`<br>`if (!t) p = malloc(10);` |

So the rewriting makes no new copies of pointers, which the checker would have to follow. In CompCert's semantics, asking whether a pointer is `NULL` has no meaning after its block has been released, and in the [runs](#addresses) that the theorems are about,
the answer to `s->name == NULL` is then "no", as it was before. So `t` still agrees with it (`number_value`, `question_value`). For `t` there is an `if` instead of `t = (s->name == NULL)`, because other parts of the checker learn from an `if` that nothing is owned where the pointer is `NULL`.

An element of an array is saved in the same way: `if (a[i])` twice, or `if (s->flags[s->n - 1])`. This needs that `a + i` is the same place again. If `i` is a number, that is so in CompCert's semantics, and in all other cases because
`computed` always gives the same (`loose_one`). Setting `a` or `i` sets `h` to 0, and so does an assignment to any element of an array.

A comparison of two pointers, such as `if (p == q)` or `if (s->next != t)`, is saved like a number: `t = (p == q);`. The opposite comparison uses the same `t` (`compared_opposite`). In CompCert's semantics, `p == q` depends on the memory in one way: whether the
two blocks are there. If one of them is not, the comparison has no meaning, and in the [runs](#addresses) that the theorems are about, it then has an answer that nothing is known about. So `h` is set to 0 when something may be released (`releases`).
A block that starts to exist could change the answer, too, if `p` pointed there before. That does not happen, but CompCert's semantics does not say so. [`Existing.v`](../theories/Existing.v) proves it: `good_step` says that no step of a run gives the program a pointer
to a block that is not there yet. For functions without a body, this follows from CompCert's rule that they do the same if all blocks are moved.

If one side is the address of a variable, as in `if (p != buf)`, the check for [leaks](#leaks) learns from the comparison itself. So it is asked again where `h` is 1: `if (t) { if (p == buf) ; else for (;;) ; } else ...`. The answer
is the same as before, so the loops are never reached (`finishes_confirm`).

`saved_covers` proves that every run of the program is a run of the new one, with the same memory and the same variables, except for the new ones. Most of the proof is about what does *not* set `h` to 0:

- An assignment to another place: another field of the same structure (`misses_right`), or another global variable.
- An assignment to memory that is newer than `t`. Two more variables remember whether the function had got any memory when `t` was set (`mine_right`).
- A call of a function that only writes to its own memory. `calm_in` tests this for a set of functions that may call each other, and the proof follows all callers that are waiting.
- A call of a function without a body whose signature says `readonly`. `only_reads` says what is assumed: after the call, the memory that was there before is the same. The theorems need this only for
  the functions in this list, and only for the calls that the program makes. `printf("%n", &x)` would contradict it, so [`reading.ml`](../cli/reading.ml) looks for such calls. That it finds them all is not proved.

Fields are only followed where this is of use: if a function asks the same thing at least twice. All other functions stay as they are.

### Functions that return one of several arguments

A signature can say that the result is borrowed from one parameter, but not that it is one of two: which one can be different in each call. [`Twins.v`](../theories/Twins.v) does not need such a signature.
For a function that changes nothing, it adds a second one with the same body, but without a result, and replaces the calls:

| In C | What is checked |
|---|---|
| `r = longer(a, b);` | `longer'(a, b);`<br>`if (?) r = a; else r = b;` |

The checker follows both branches, as after any other condition. If the function may return `NULL`, there is one more.

If the function starts with a question about its parameters, the caller asks the same. For `char *either(char *p, char *other) { return p ? p : other; }`:

| In C | What is checked |
|---|---|
| `r = either(a, b);` | `either'(a, b);`<br>`if (a) r = a; else r = b;` |

`plan_of` finds these questions, up to three in a row, and what can be returned after each answer. `ask` puts the arguments in the place of the parameters. If it cannot do this, there is an `if (?)`. This comes before
the step that follows [conditions that are tested again](#conditions-that-are-tested-again). So if the caller has asked the same before, or asks it later, only the ways that fit together are checked.

The signature of `longer'` says what `longer` does with its arguments, and it is checked in the usual way.

`fits` decides for which functions this is done. `pure` tests the body: it has no assignments except to variables whose address is not taken, and only calls functions without a body that are `readonly`. It
also has a list of variables that get no values except from each other and `NULL`. What the function returns is in one of them, so it is what one of the parameters in this list was at the start.

`twinned_covers` proves that every run of the program is a run of the new one, with the same memory and variables. While the function runs, the new program is in the second one, at the same place. The two differ in what they return, and the branch
that is taken after the call makes up for this. The
condition gets the same answer as in the function, because `asks` only allows those that depend on numbers, or on whether a pointer is `NULL` (`answers_kept`). The proof also needs that the arguments still have the same value then. That is so because the memory that was there before is the same, except for expressions that compare addresses
(`steady`): calls with such an argument stay as they are.

### `setjmp`

`setjmp` returns once when it is called, and again after each `longjmp` to its buffer. No signature can say that, and CompCert's semantics
has no jumps either: for it, both are functions without a body, and `longjmp` returns. So [`Once.v`](../theories/Once.v) does two things.

**It says what a jump is.** In its runs, each call of `setjmp` leaves a mark: the buffer, the place where its result goes, what comes after it, and the
values of the variables. `longjmp` goes to the last mark for its buffer in a function that is still running. The functions in between end, and so do their
local variables. A variable whose address is not taken and that has changed since `setjmp` has no value after the jump, as in C for one that is
not `volatile`. If there is no such mark, the run ends there: C gives that no meaning.

**It replaces jumps**, before anything else is done with the program:

| In C | What is checked |
|---|---|
| `if (setjmp(env) == 0)`<br>`  work();`<br>`end();` | `t = setjmp(env);`<br>`for (;;) {`<br>`  if (t == 0) { work(); if (?) goto again; }`<br>`  end(); return;`<br>`again: t = a number that is not 0;`<br>`}` |

After each call that may jump there is a way out, written `if (?)` here, and the checks follow both choices. In the function with the `setjmp`, it goes back to the
start of the loop. In a function between the two, it is a `return`, and the caller has a way out as well. So memory that such a function would have released
is a leak, and what `work` has released cannot be released again in `end`.

`once_covers` proves that every run of the original program, with its jumps, is a run of the new one, through the same memory. It
needs that `not_once` finds nothing in the program. The tool tests this, and stops otherwise:

- A `setjmp` in a loop or a `switch` is not supported, except in `do { ... } while (0)`.
- All `setjmp`s of a function must have the same buffer, if there is more than one, and it must be an array variable, not `*p`.
- Nor is a `goto` in a function with a `setjmp`, unless none of its calls can jump.

What limits it:

- **Only `longjmp` jumps.** A function without a body that jumps, or that calls a function of the program which does, such as `qsort`, is assumed not to jump over its caller.
- A local variable whose address is taken keeps its last value. In C it has none if it has changed since `setjmp` and is not `volatile`. Verown does not report that.
- A variable that is set again to the value that it had counts as unchanged.
- The proofs about trusted functions, such as [promises](#promises), see a way out as a `return` like others. So a function that can be left by a jump
  before it has released its argument is not proved to release it.

### Functions that are only called by name

In CompCert's semantics, a call through a pointer can reach every function with the type of the pointer. If that includes `free`, the
checker cannot accept the call: `free` has no claim, and the monitor would not see what it releases. But most programs never take the address of `free`.

So `Plain.v` rewrites one more thing. A function without a body whose address the program never takes, neither in a function nor in
the initial value of a variable, gets a type of its own. Calls that name the function get the same type. No pointer
has it, so the checker no longer counts the function as a target.

The program cannot make such a pointer from numbers: CompCert gives that no meaning. But a function without a body, or
a `volatile` variable, could return one. That this does not happen is an assumption. `by_name` states it, `usual_step` combines it with the one about `volatile bool`,
and `plain_covers` is about runs with these steps. The tool lists the functions for which it matters (`left_out`). That this list is complete is not proved.

### Many paths

A function with 40 `if`s, one after another, has 2<sup>40</sup> paths. So the checker does not follow each to the
end. After an `if`, a `switch`, a loop, or a call through a function pointer:

1. It takes the first state in which the statement ends.
2. It checks that the other states in which it ends are instances of this one, as for [loops](#loops).
3. If so, it checks what follows only once, from this state. If not, it tries up to two of the others, and then
   follows each path separately.

A mistake that is on one path only is still found, since then the states differ. `join_pass` in
[`Checker.v`](../theories/Checker.v) proves that joining is safe, and Theorem A covers it. The check for
[leaks](#leaks) does the same.

The time can still grow exponentially when many statements in a row leave states that really differ. An
example is a function with 16 pointers, where each may or may not have been released by a different `if`. When it
guesses a claim for such a function, the tool gives up after one or two seconds of work and says so. The entry point has no such
limit, and checking it could take very long.

### Leaks

[`Leaks.v`](../theories/Leaks.v) looks for resources that are never released. It is separate from
the first checker, and changes nothing in what that accepts or in what is proved about it.

It follows every path of a function with a list of _debts_: one for each resource that the function
owns, with the variables that hold its pointer. A release or a move settles a debt. Nothing may be
left on return, except what the claim lets the function return, and no debt may lose its last
variable. Loops need an invariant here, too, which is easier to find: having more debts is always
safe to assume.

The monitor's ledger cannot say what a leak is, because there `malloc` always makes a
resource, also when it returns `NULL`. So a debt is about a real block of memory. On the
branch where a variable turns out to be null, the debt that it holds is gone, since the variable would point to the block.

`nothing_leaks` says that in an accepted program where this check finds nothing, when `main`
returns, the resource of every block that a primitive returned as new has been released, or given to
a primitive whose signature does not say that it comes back. It assumes `gives_back`: a primitive
that promises to return a resource returns its pointer. `runs_without_leaks` says the same of
the program's own executions, without the monitor.

A structure may own nothing after a primitive filled it, because the pointer in it is null. The check knows this from a test of that
pointer. For the proof, each open resource has a list of places in variables that still have the pointer to it. In memory, this says that reading the eight bytes
of the place gives the pointer that a primitive returned, or left there. So if the test finds null, the resource cannot be open, and `return x.name` hands on that pointer (`carried_value`). A place leaves the list when something may change
those bytes. While a function with a claim runs, its callers wait. What these places will still have when it returns is part of the invariant, too (`after`). The theorems take an `insight`, a record of facts about the program, and [`Untouched.v`](../theories/Untouched.v) proves
them (`insight_right`): what an assignment and a call leave as it is, that a filled variable has the new pointer where its type says, that a copy takes the pointers along (`copied_slots`), and that some functions leave the variable empty, or write its fields one by one so that no pointer is left (`field_assign`). These functions may call each other for parts of the structure. The invariant (`cleared`) has all those that wait (`stack`). They write to the same variable of the caller, so the place where the pointer would be is the same for all of them.
Like `Escape.v`, it assumes `honest` primitives. It also assumes `leaves_pointers`: a primitive stores the new pointer in a variable as a whole, and not byte by byte.

The same record says that a pointer with a debt is not the address of a variable (`in_apart`), so `if (p != buf) free(p)` settles the debt on both ways. This is used for pointers in variables and for the places in the list, as in `if (x.name != buf) free(x.name)`. The address can be the one of a field of a local structure. Its offset is then less than the size of the variable, so it is the address of a byte of the variable, and not the one after it. A debt is about a pointer that a primitive has returned or left in a variable, unchanged (`provided`).
`Escape.v` proves that its block is not a variable's. CompCert's semantics says then that the two pointers differ, if there is a byte at both addresses. After `malloc(0)` there is none, and in the [runs](#addresses) that the theorems are about, the comparison
has an answer that nothing is known about. So the theorem assumes `addresses_differ`: this answer is "not equal" while the program owns the memory, wherever the pointer is. The real addresses are like this, because C promises that `malloc(0)` returns `NULL` or a pointer that differs from those to other objects.

For the monitor, a call of a [function that gets a container](#functions-that-get-a-container) is one step of a primitive, so `nothing_leaks` does not see what the function
gets inside. The check goes through its body all the same, and owes nothing for the parameters. `own_nothing_leaks` proves this check for runs that
start at any call of the function, as `check_own_sound` does for violations. The invariant is the same: the proof now has a parameter for where a run begins, and whether what is there may be returned.
`call_without_leaks` says this of the program's own executions. It also assumes `gives_back`, for these runs.

"Released" is what the ledger says: the resource was passed as a `drop` parameter. For Canon-C's
wrappers, [Promises](#promises) proves that they do release what they find in the structure.

#### Leaks in memory

[`Freed.v`](../theories/Freed.v) proves the absence of leaks again, without the ledger and without any
signature. `everything_freed` says that if its check accepts a program, then when `main` returns,
`free` has taken back every block that a call of `malloc` returned during the run.
[`CheckFreed.v`](../tests/canon-c/CheckFreed.v) applies it to programs that use Canon-C's wrappers.

`call_frees` says the same about single functions: when any call of an accepted function returns, `free` has taken back every block
that `malloc` returned during that call. The tool uses this to [drop wrong reports](command-line.md#wrong-reports).

The check reads each function on its own and finds what can become of a block that is made during a call. It may be freed
always, or it may also be what the function returns, or be at the start of a structure that the function got the address of. This can depend
on the arguments: many functions allocate nothing if a pointer is null or a size is 0. `main` must always free everything. In
a body, the check first follows which variables are null, until a call makes a block. Then it follows one block at a time, from the call that made it, and must see it released or returned on every
path. The [promises](#promises) say what a call does with the block.

The check knows nothing about numbers. [`Exact.v`](../theories/Exact.v) adds that for functions that never call `malloc`. It runs a function, starting with an empty memory and
unknown arguments, and the unknown value is CompCert's `Vundef`. `next_same` says that every step of a real run does the same, up to a memory injection: whatever is known here
is true there. `exact_right` concludes that no run of the function calls `malloc`, if the one here ends without such a call, or stops where nothing that can follow
calls it. The value of a global variable is never known in this run, and what is assigned to it is lost. `Freed.v` then takes this as a fact about the function, so the functions that call it profit too. Rocq cannot run this check itself, because
CompCert's memory does not compute inside Rocq. Only the extracted tool uses it.

[`Texts.v`](../theories/Texts.v) starts the same run in a memory with the program's string literals. For a real run, `holds_step` says that a block which nobody can write to
keeps its contents, from the start of the program on. Functions without a body could take away the permission to read it, in CompCert's axioms, so `texts_stay` assumes that
they do not. This is only used for reports about a function itself, not for its callers.

[`Heap.v`](../theories/Heap.v) goes on through `malloc`, `realloc` and `free`, and keeps a list of the blocks that are still to be released. It is a search: a step can have several next steps,
because memory can run out, or because a condition is unknown. `node_step` says that each step of a real run is one of these, up to a memory injection. `releases_all_right` concludes that when the call returns,
everything that `malloc` and `realloc` returned during the call has been released. Here a call of `malloc` may also return `NULL`, which it never does in CompCert's semantics. What is assumed about
`realloc` and the other functions without a body is in `as_in_C`. If the size of a block is not known, only its header is in the memory here, and what is written to the block is lost: `more_same` says that a real
memory still fits, because no other block here stands for the same one (`alone`). `part_here` is about the cuts: if nothing is left to release, a real run also fits a state that knows nothing but the function's variables and the string literals. This too is only used for reports about a function itself.

A structure like `owned_Widget` is in memory, so any call could change it. That it does not is proved in
[`Reach.v`](../theories/Reach.v), for a variable whose address the program only gives to functions that
do not keep it:

- a call that is not given the address leaves the variable as it is, whatever it does and
  whatever it calls (`call_reach`);
- a call that is given the address, but only to functions that never write through it, also leaves the variable as it is;
- a call that is given the address has not stored it anywhere when it returns.

For functions without a body, such as `fprintf`, this follows from CompCert's axiom that they behave
in the same way if memory that nothing points to is taken away.

What limits it:

- Only `malloc` counts, and `realloc` for what `Heap.v` proves. What other functions without a body allocate does not.
- As before, it is about runs in which `main` returns, and about CompCert's semantics.
- The pointer must be in a local variable, or in a structure in one. A block that is stored on the heap or in an array is not followed.
- After an assignment to a field, the check only knows what is in it if a variable was assigned, as in `b.data = t`, or a structure was copied.
- A function that returns 0 to say that it allocated nothing is only understood in the [cases described above](#functions-that-return-0-if-they-stored-nothing), or if the reason is a null argument.
- `goto`s that are [not replaced](#goto), and the builtins that are [not supported](#volatile-variables), are reasons not to accept.

### Functions

The checker is given two sets of signatures. **Trusted** ones describe primitives, such as
`free` or Canon-C's wrappers. **Claims** describe functions of the program, and each is
checked against the function's body, on its own. Recursion needs nothing special.

`check_sound` does not mention the claims. It says that the program obeys the discipline
as seen by a monitor that knows the trusted signatures only, and that follows every other
call into the function's body. A wrong claim can only cause a rejection.

| In a claim | The function | Its caller |
|---|---|---|
| `PBorrow` | may use the parameter, but not move or release it | must pass something usable, and keeps it |
| `PMove`, `PDrop` | owns the parameter | must own it, and loses it |
| `ROwned`, `RMoveOf` | must return a resource it owns | owns the result |
| `RBorrowOf n` | must return a borrow of parameter `n`, or that parameter itself | gets a borrow |

Consequences of these rules:

- **`NULL` is allowed** wherever a resource is expected, as it is not tracked.
- **A leak is not a violation.** A function may own a parameter and never release it. A separate
  check [reports that](#leaks).
- **A resource cannot be both given and lent in one call**, as in `replace(p, p)`. Lending it
  twice is fine.
- **Moving a resource ends its borrows**, as in Rust, also for trusted functions. The
  monitor would allow such a borrow until the resource is dropped, but a function may return
  the very pointer it was lent, whose use after a move is a violation.
- **Tracked pointers cannot be returned in a structure by a function with a claim.** So the bodies of Canon-C's wrappers cannot be checked against claims
  yet, only for [some properties](#trusted-bodies).

The tool runs `report`, in [`Tool.v`](../theories/Tool.v): the same checks, with a verdict and a
reason for each function. It also requires the entry point to be `int f(void)`. For any other,
CompCert's semantics has no execution at all, and Theorem A would hold for no reason.

#### Things that are put into others

`sig_into` names the argument that keeps what the function takes, as in `list_add(borrow list, into list)`. For the ledger, the item is dropped: its resource ends, with all handles that were
borrowed from it. Then `keep_given` gives each variable that stood for the item a new handle, borrowed from the container. So the item is dead for a leak or a second release, and the
variables live exactly as long as the container does. If the item was itself what the container was borrowed from, there is nothing left to borrow from, and the call is a violation.

`Escape.v` does not follow the item's block any more after such a call, because it now belongs to a trusted function. So the theorem about memory says nothing about it from there on, like about any other
memory that was given away. It also means that nothing is claimed about the memory of a part that a container releases: the ledger has no resource for the part.

#### Functions that release a part

The ledger has no resource for a part of an object, so it cannot say that one of them is dead. With the mode `PPrune`, it says what is safe instead. The call uses its argument, like `PBorrow`. After that comes
the event `EPrune h r`: all handles that are borrowed from `r` are not usable any more, except for `h`. `no_use_after_prune`, in [`Ownership.v`](../theories/Ownership.v), says that no accepted run does anything through them later.

A function that is checked against a claim does not see the borrows of its caller. So it may only prune what it owns, or what it got as `prune`: such a parameter has a status of its own for the checker, `Lent`.
Its caller prunes the argument, too, before the checker relies on the claim, and must be able to do so. The checker also makes sure that no other argument comes from the same resource, since the function takes them for different ones.
`Lent` is only in the checker's ledger: there it stands for a real owner, and the simulation relates the two. The invariants `rel_owned` and `rel_shut` of `rel`, in [`Simulation.v`](../theories/Simulation.v), say that no borrow
of this resource is overlooked.

What `PPrune` means for memory is only trusted, like the rest of such a signature. The check of a function's body never proves that it releases just a part.

### Loops

A loop can acquire new resources on every iteration, so its ghost states never repeat
exactly. The checker therefore works on abstract states, each standing for all the ghost
states that are equal to it up to a renaming of handles and resources.

At a loop, it proposes the state on entry as the invariant. If some path returns to the
loop head in a state that does not fit, it changes what the invariant said about the
variables concerned, and tries again. A forgotten variable may be assigned, but not used.
But if the variable was another name for something, it first tries whether it is still a borrow of it: in `for (e = list; e; e = e->next)`, `e` starts as another
name for `list`, and is a borrow of it later.
A variable that is untracked at first, such as `NULL`, may get something later, as `buf` does in `while (...) { free(buf); buf = malloc(n); }`. Then the invariant gives it a
resource, which stands for nothing in the state on entry. It is the variable that stands for nothing there, so using or releasing it is no violation.
The search gives up, and the program is rejected, after 50 rounds.

The search itself is not verified, and does not need to be. What is proved is that the
final invariant covers the entry and every return to the loop head
(`instance_sound` in [`Invariant.v`](../theories/Invariant.v)).

**Correct loops that are rejected:** any whose correctness depends on the value of a
condition inside the loop. Examples are a loop that frees a pointer on its only iteration, and one that
frees it under a flag that it also sets, and that is tested again later.

### Theorem A: the discipline holds

> If `verown p = Accept`, no execution of `p` in Clight, observed with ghost
> state, reaches a violation.

This is the main theorem. It is about source programs, and it covers all three
errors, including those that are not stuck states.

### Theorem B: the memory-level consequence

> If `verown p = Accept`, and every drop in `p` ends in `free`, then no execution
> of `p` gets stuck by freeing or accessing a block that a tracked drop has
> already freed.

B should follow from A once the ghost state is related to CompCert's memory. It
does **not** say that `p` never gets stuck: an accepted program may still divide
by zero or run off the end of an array.

### What generated Clight taught us

`clightgen` was run on small functions that use Canon-C's wrappers
([`tests/canon-c/`](../tests/canon-c)). CompCert rewrites a function that returns a
structure into one that writes it through an extra first argument, so
`o = owned_T_wrap(p)` becomes `owned_T_wrap(&tmp, p); o = tmp`. A signature can
therefore say that the result goes into a given argument (`sig_out`). The argument
may also be a constant such as `NULL`. Then nothing is stored: the caller keeps what it knew about its variables.

The same field describes functions that work on a variable in place. `vec_push(&v, x)` drops what `v` owns and
returns a new resource into `v`, so pointers borrowed from the old one are dead. `vec_free(&v)` drops it and
returns nothing, so `v` is empty and may be used again.

This also means that signatures must be written for the function as CompCert compiles
it, not as the header declares it. A generator from headers will have to account for
that.

### What compilation preserves

CompCert's refinement theorem, `transf_c_program_is_refinement`, says that *if no
behavior of the source goes wrong*, every behavior of the compiled code is a
behavior of the source. Two consequences:

1. **It needs whole-program safety, not just B.** One unrelated undefined behavior
   voids the hypothesis. The honest statement is conditional:

   > If `verown p = Accept` **and** `p` is otherwise free of undefined behavior
   > (shown by another tool), the compiled program does not go wrong.

   Verown discharges part of that hypothesis; it does not replace it.
2. **Theorem A itself is not carried.** CompCert preserves observable events, and
   moves are not observable. A remains a fact about the source.

There is also a gap in levels. CompCert's published theorems start from CompCert
C, not Clight. A result about Clight needs either the later passes' proofs composed
from `Clight.semantics2`, or a link back through `SimplExpr` and `SimplLocals`.
Both rely on non-commercial files, so this part stays separate and optional (see
[dependencies](dependencies.md)).

## 3. The annotations do not reach Clight

In Canon-C, the annotations are macros that expand to their argument:

```c
#define owned(T) T
#define borrowed(T) T
#define moved(T) T
#define dropped(T) T
```

The preprocessor erases them, so the Clight program contains no trace of them.
Options:

1. **A specification file**, listing each function's ownership signature by name
   and given to the analyzer beside the Clight program. It is simple and needs no
   change to C code, but can drift from the headers.
2. **Alternative macro definitions** for analysis builds that leave something
   CompCert keeps. Whether anything usable survives in Clight is to be checked.
3. **Wrapper types** (`owned_T`, `borrowed_T`). These are real structs, so they do
   survive, but only code that uses them is covered.

**Proposal: option 1 for milestone 1**, using functions generated for wrapper
types. A generator from headers can come later. The specification is part of what
must be trusted: the theorem is relative to it.

## 4. The first API

**Proposal:** Canon-C's `DEFINE_OWNED(T)` and `DEFINE_BORROWED(T)` in
`core/ownership.h`, for one struct type, with `mem_alloc` and `mem_free`. It is
small, and has one function for each notion:

| Function | Meaning for the checker |
|---|---|
| `owned_T_wrap(ptr)` | The wrapper takes ownership; `ptr` is moved from |
| `owned_T_unwrap(o)` | Ownership moves to the result; `o` is moved from |
| `owned_T_borrow(o)` | The result borrows from `o` |
| `owned_T_drop(o, free_fn)` | The resource is dropped; earlier borrows die |
| `borrowed_T_from(ptr)`, `borrowed_T_get(b)` | The result borrows from the same resource |

Expected verdicts:

| Program | Verdict | Without the checker |
|---|---|---|
| wrap, borrow, read, drop | Accept | Runs correctly |
| wrap, unwrap, free the result | Accept | Runs correctly |
| wrap `p`, then write through `p` | Reject | Well defined in C, so other tools may say nothing |
| unwrap twice | Reject | Canon-C's run-time guard fires, if enabled |
| drop twice | Reject | Second drop does nothing, as the pointer was nulled |
| borrow, drop, read the borrow | Reject | Stuck: use after free |
| wrap `p`, drop, `mem_free(p)` | Reject | Stuck: double free |

Rows 3 and 5 are why Theorem A is needed: neither is a stuck state.

Deliberately left out: resources stored in other
structures, `realloc`, arenas and pools, and separate compilation.

## 5. Limits of the model

- **`malloc` never fails.** In CompCert's semantics it always returns a fresh
  block, so results say nothing about code reached only when it returns `NULL`.
  The checker should still require sound handling of that branch.
- **Only `malloc` and `free` are built in.** `realloc`, `calloc` and other external
  functions have unspecified semantics, so each needs an assumption.
- **`owned_T_drop` calls through a function pointer.** In a trusted function this is fine, see
  [Trusted bodies](#trusted-bodies). In a checked one, a call through a pointer may reach every
  function of the program with that type, because CompCert gives no meaning to a call with another
  type. All of them need claims, and the rest of the caller must be right for each claim
  (`pointed` and `reached` in [`Checker.v`](../theories/Checker.v)). Functions like `free` do not count if they are
  [only called by name](#functions-that-are-only-called-by-name). If the program takes the address of `free`, a pointer of type
  `void (*)(void *)` cannot be called there, since `free` is only trusted.
- **C to Clight is not covered.** The theorem is about the Clight program the
  checker is given. Preprocessing and parsing remain trusted.

## 6. Open questions

1. Is Clight the right level, or CompCert C? Clight has pure expressions, which
   makes analysis simpler, but adds distance from the source.
2. Is a separate monitor, as now defined, the right form for the ghost state, or
   would an instrumented copy of the semantics serve the soundness proof better?
3. Is dropping twice through a nulling API an error? The table says yes, but
   Canon-C documents some free functions as safe to call on an empty value.
4. Is a borrow invalidated by *moving* its owner, or only by dropping it? The
   definition above says only by dropping, which is more permissive than Rust. The
   checker is stricter, and says by moving too.

## 7. Done means

- [x] Ghost state and violations defined in Rocq over `Clight.semantics2`
- [x] Escaping pointers rejected by the checker, with a proof that nothing escapes
- [x] Canon-C's wrappers proved to keep no copies of pointers, and to release only what their signatures
      say, from their bodies
- [x] [Specification format](command-line.md#signature-files) defined
- [x] Checker gives the expected verdict on the table, for hand-written Clight
- [x] The same on Clight generated by `clightgen` from Canon-C's wrappers
- [x] Theorem A proved for the supported subset, with no `Admitted`
- [ ] Theorem B proved for the same subset
- [ ] `Print Assumptions` output recorded in the repository
