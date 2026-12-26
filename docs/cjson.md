# A first run on cJSON

[cJSON](https://github.com/DaveGamble/cJSON) is a widely used C library that reads and writes JSON. It builds trees of nodes that own each other,
in a style that Verown was not developed with. So this run shows more about its limits than [the one on Canon-C](canon-c.md). The commit is `6d9f2443ab071f86e5d9b43025a40929ec41c46c`.

## Results

`clightgen` translates cJSON without changes, with `-flongdouble`. The signatures in [`cjson.sig`](../signatures/cjson.sig) were written by hand, from its header and README. They cover 74 of the 78 public functions.

| | |
|---|---|
| Programs accepted | 7 of 19: `test`, which is cJSON's own demo, `cjson_add`, `minify_tests`, `parse_examples`, `parse_hex4`, `parse_with_opts` and `readme_examples` |
| Test functions accepted, in the 7 test programs that mostly use the public functions | 90 of 102 |
| Reports of leaks in them | 13, one of them a real leak |

AddressSanitizer finds no mistake when these tests run. So all rejections are Verown's limits, not mistakes that happen in the tests.

The tests of cJSON's internal functions are rejected, except for `parse_hex4`. They need claims for functions that work inside the tree, and Verown cannot check those. For the same reason, most signatures
of cJSON are trusted: the tool says for each one what it could not prove. The tests of `cJSON_Utils` were not tried.

## A real leak

This is from `create_monitor_with_helpers`, in `tests/readme_examples.c`. The README of cJSON has the same code:

```c
cJSON *resolution = cJSON_CreateObject();

if (cJSON_AddNumberToObject(resolution, "width", resolution_numbers[index][0]) == NULL)
{
    goto end;
}
```

`end` releases `monitor`, but `resolution` is not part of it yet. So if there is not enough memory for the number, `resolution` is lost. Verown reports it:

```
leak      create_monitor_with_helpers
          the resource from `cJSON_CreateObject()` may never be released
          at: return string;
```

A run in which one call of `malloc` fails confirms it: for 12 of the calls, between 1 and 3 blocks are lost.

The other example there, `create_monitor`, loses memory too, if `cJSON_AddItemToObject` fails: it does not take the item then, and its result is not looked at. Verown misses this with [`cjson.sig`](../signatures/cjson.sig), which says that the function always takes the item, because few programs test for this.
A signature can also say [what really happens](command-line.md#if-that-may-fail), `into o if result` instead of `into o`. Then Verown rejects `create_monitor`, at the first of these calls in the loop.

The other 12 reports are wrong. In 11 of them, the test checks that a function returns `NULL`, or fails: the signature only says that the result is new if it is not `NULL`. In the last one, the nodes are local variables of the test.

## Mistakes that it finds

In small programs that use cJSON, it reports a second `cJSON_Delete`, a node that is used after the object it is in was deleted, an object that is never deleted, and a node that was detached and then forgotten. It accepts the correct versions.

It also follows pointers that are read from inside an object, and things that were put into one, which it could not do in the first version of this page:

```c
puts(s->valuestring);                                  // accepted
cJSON_ArrayForEach(e, array) sum += e->valueint;       // accepted
cJSON_Delete(s);
puts(text);                                            // rejected, if `text` was `s->valuestring`

cJSON_AddItemToObject(root, "format", fmt = cJSON_CreateObject());
cJSON_AddStringToObject(fmt, "type", "rect");          // accepted: `root` is still there
cJSON_Delete(root);
cJSON_AddStringToObject(fmt, "type", "rect");          // rejected

a = cJSON_GetObjectItem(root, "a");
cJSON_DeleteItemFromObject(root, "a");
puts(a->valuestring);                                  // rejected
```

## What stops it

**Functions that release a part of an object.** After `cJSON_DeleteItemFromObject(root, "a")`, pointers to that item are dead. Verown finds this, since the signature [says `prune`](command-line.md#releasing-a-part-of-an-object).
But it does not know which part was released. So it also rejects a correct program that uses a pointer to `"b"` from before the call.
Three of cJSON's tests are rejected for this: they compare or read an old pointer on purpose, to see whether `cJSON_ReplaceItemViaPointer` or `cJSON_SetValuestring` moved something. Before Verown had `prune`,
it accepted them.

**Addresses of several fields.** This is not from cJSON, but from [`vec`](https://github.com/rxi/vec), another small library that was tried. Its macros pass `&v.data, &v.length, &v.capacity` to a function.
Verown rejects this, because `v.data` could be reached from the address of `v.length`. So no program that pushes to such a vector is accepted.

**Time.** The larger test programs take 20 seconds to a few minutes.

## Try it

`$CJSON` is a copy of cJSON:

```bash
printf '#include "%s"\n' "$CJSON/tests/parse_examples.c" "$CJSON/tests/unity/src/unity.c" "$CJSON/tests/unity_setup.c" > parse_examples.c
clightgen -fstruct-passing -flongdouble -DUNITY_EXCLUDE_SETJMP_H -I "$CJSON" -I "$CJSON/tests" -o parse_examples.v parse_examples.c
build/verown --guess parse_examples.v signatures/{libc,string,stdio,builtins,ctype,math,cjson}.sig
```

cJSON's test framework keeps its `setjmp` buffer in a global structure, which Verown does not support. `UNITY_EXCLUDE_SETJMP_H` is the framework's own option to do without it.
