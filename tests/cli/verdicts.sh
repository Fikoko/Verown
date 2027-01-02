#!/bin/sh
# Runs the tool on every test, and prints the verdicts to compare with verdicts.txt.
cd "$(dirname "$0")/../.."
verown=build/verown

run() { echo "\$ verown $*"; $verown "$@" 2>&1; echo "exit $?"; echo; }

# Canon-C's wrappers. The same tests as in CheckWrappers.v and CheckFunctions.v.
c=tests/canon-c
all="$c/wrappers.v signatures/libc.sig $c/canon-c.sig $c/wrappers.sig"
run $all
run --functions-only --verbose $all
for f in $(sed -n 's/^int \(ok_[a-z_]*\|bad_[a-z_]*\)(void)$/\1/p' $c/wrappers.c); do
  case $f in
    bad_claim_*) run --entry $f $all tests/cli/peek.sig ;;
    *) run --entry $f $all ;;
  esac
done

# Trusted functions that keep copies, which is reported.
run $c/leaks.v signatures/libc.sig $c/leaks.sig

# One function for each reason to reject.
r="tests/cli/reasons.v signatures/libc.sig"
for f in $(sed -n 's/^int \([a-z_]*\)(void).*/\1/p' tests/cli/reasons.c); do
  run --entry $f $r tests/cli/ignores.sig
done
run $r
run --functions-only $r tests/cli/reasons.sig

# Resources that are never released, which is reported but not rejected.
u="tests/cli/unfreed.v signatures/libc.sig tests/cli/unfreed.sig"
for f in $(sed -n 's/^int \(ok_[a-z_]*\|bad_[a-z_]*\)(void).*/\1/p' tests/cli/unfreed.c); do
  run --entry $f $u
done
run --functions-only $u tests/cli/unfreed-claims.sig
run --no-leaks --entry ok_loop $u
run --no-leaks --entry bad_ignored $u

# Reports of leaks that following memory shows to be wrong, and others that it must not remove.
u="tests/cli/cleared.v signatures/libc.sig tests/cli/cleared.sig"
for f in $(sed -n 's/^int \(\(ok\|wrong\|leak\)_[a-z_]*\)(void).*/\1/p' tests/cli/cleared.c); do
  run --guess --entry $f $u
done
run --guess --functions-only $u
run --guess --no-leaks --entry ok_all $u
run --guess --no-leaks --entry leak_part $u

# The same where it depends on numbers.
u="tests/cli/numbered.v signatures/libc.sig signatures/string.sig tests/cli/numbered.sig"
for f in $(sed -n 's/^int \(\(ok\|wrong\|leak\)_[a-z_]*\)(void).*/\1/p' tests/cli/numbered.c); do
  run --guess --entry $f $u
done
run --guess $u

# And where it depends on what is in a string literal.
u="tests/cli/texts.v signatures/libc.sig signatures/stdio.sig tests/cli/texts.sig"
for f in $(sed -n 's/^int \(\(ok\|wrong\|leak\)_[a-z_]*\)(void).*/\1/p' tests/cli/texts.c); do
  run --guess --entry $f $u
done
run --guess $u

# Containers that release their memory only if they are empty.
u="tests/cli/emptied.v signatures/libc.sig signatures/stdio.sig signatures/string.sig signatures/stdarg.sig tests/cli/emptied.sig"
for f in $(sed -n 's/^int \(\(ok\|wrong\|leak\)_[a-z_]*\)(void).*/\1/p' tests/cli/emptied.c); do
  run --guess --entry $f $u
done
run --guess $u

# Functions that are only accepted because of what happens when they run.
u="tests/cli/running.v signatures/libc.sig signatures/string.sig tests/cli/running.sig"
for f in $(sed -n 's/^int \(\(ok\|wrong\|bad\|leak\)_[a-z_]*\)(void).*/\1/p' tests/cli/running.c); do
  run --guess --entry $f $u
done
run --guess $u
run --functions-only $u tests/cli/running-claims.sig

# The same if they call malloc and free.
u="tests/cli/memory.v signatures/libc.sig signatures/string.sig tests/cli/memory.sig"
for f in $(sed -n 's/^int \(\(ok\|wrong\|bad\|leak\)_[a-z_]*\)(void).*/\1/p' tests/cli/memory.c); do
  run --guess --entry $f $u
done
run --guess $u

# Structures that own nothing, because the pointer that they start with is null.
u="tests/cli/starting.v signatures/libc.sig tests/cli/starting.sig"
for f in $(sed -n 's/^int \(\(ok\|leak\)_[a-z_]*\)(void).*/\1/p' tests/cli/starting.c); do
  run --entry $f $u
done
run --entry both $u tests/cli/starting-claims.sig

# Pointers read from memory. The claims are guessed.
std="signatures/libc.sig signatures/string.sig signatures/stdio.sig"
for f in $(sed -n 's/^int \(ok_[a-z_]*\|bad_[a-z_]*\)(void).*/\1/p' tests/cli/reads.c); do
  run --guess --verbose --entry $f tests/cli/reads.v $std
done
run --guess tests/cli/reasons.v signatures/libc.sig

# Pointers inside a tracked object.
for f in $(sed -n 's/^int \(\(ok\|bad\|strict\)_[a-z_]*\)(void).*/\1/p' tests/cli/inner.c); do
  run --entry $f tests/cli/inner.v $std tests/cli/inner.sig
done
run --guess --verbose --entry ok_walk tests/cli/inner.v $std tests/cli/inner.sig
for f in $(sed -n 's/^int \(\(ok\|bad\|leak\|strict\)_[a-z_]*\)(void).*/\1/p' tests/cli/into.c); do
  run --guess --entry $f tests/cli/into.v $std tests/cli/into.sig
done
for f in $(sed -n 's/^int \(\(ok\|bad\|strict\)_[a-z_]*\)(void).*/\1/p' tests/cli/parts.c); do
  run --guess --verbose --entry $f tests/cli/parts.v $std tests/cli/parts.sig
done
for line in 'claim helper(borrow)' 'claim helper(prune)' 'claim helper(untracked)' 'claim helper(drop)'; do
  mkdir -p build/bad-input; echo "$line" > build/bad-input/parts.sig
  echo "# $line"; run --entry ok_in_a_function tests/cli/parts.v $std tests/cli/parts.sig build/bad-input/parts.sig
done
run --verbose tests/cli/repeated.v signatures/libc.sig tests/cli/repeated.sig
mkdir -p build/bad-input; echo 'trust use(borrow p)' > build/bad-input/use.sig
run --guess --functions-only --verbose tests/cli/repeated.v signatures/libc.sig build/bad-input/use.sig
run --guess --functions-only --verbose tests/cli/constants.v signatures/libc.sig build/bad-input/use.sig
run --guess tests/cli/constants.v signatures/libc.sig build/bad-input/use.sig
run --guess --functions-only --verbose tests/cli/cases.v signatures/libc.sig build/bad-input/use.sig
run --guess tests/cli/cases.v signatures/libc.sig build/bad-input/use.sig
run --guess --functions-only --verbose tests/cli/resizing.v signatures/libc.sig signatures/string.sig signatures/stdio.sig build/bad-input/use.sig
run --guess tests/cli/resizing.v signatures/libc.sig signatures/string.sig signatures/stdio.sig build/bad-input/use.sig
run --functions-only tests/cli/resizing.v signatures/libc.sig tests/cli/resizing.sig
run --guess --functions-only tests/cli/buffers.v signatures/libc.sig signatures/string.sig
run --functions-only tests/cli/pushing.v signatures/libc.sig signatures/string.sig tests/cli/pushing.sig
run --guess --functions-only --verbose tests/cli/pushing.v signatures/libc.sig signatures/string.sig
run --functions-only tests/cli/storing.v signatures/libc.sig signatures/string.sig tests/cli/storing.sig
run --functions-only tests/cli/returning.v signatures/libc.sig signatures/string.sig tests/cli/returning.sig
run --functions-only tests/cli/handing.v signatures/libc.sig tests/cli/handing.sig
run --functions-only tests/cli/other_fields.v signatures/libc.sig tests/cli/other_fields.sig
run --functions-only tests/cli/nested.v signatures/libc.sig tests/cli/nested.sig
run --functions-only tests/cli/nested_updates.v signatures/libc.sig tests/cli/nested_updates.sig
run --functions-only tests/cli/inner_updates.v signatures/libc.sig tests/cli/inner_updates.sig
run --functions-only tests/cli/two_pointers.v signatures/libc.sig tests/cli/two_pointers.sig
run tests/cli/two_lost.v signatures/libc.sig tests/cli/two_lost.sig
run tests/cli/two_main.v signatures/libc.sig tests/cli/two_main.sig
run --functions-only tests/cli/two_fill.v signatures/libc.sig tests/cli/two_fill.sig
run tests/cli/failed_fill.v signatures/libc.sig tests/cli/failed_fill.sig
run --functions-only tests/cli/stored_writes.v signatures/libc.sig signatures/string.sig tests/cli/stored_writes.sig
run tests/cli/stored_main.v signatures/libc.sig tests/cli/stored_main.sig
run --functions-only tests/cli/field_copies.v signatures/libc.sig signatures/string.sig tests/cli/field_copies.sig
run --functions-only tests/cli/replaced_old.v signatures/libc.sig tests/cli/replaced_old.sig
run --functions-only tests/cli/store_first.v signatures/libc.sig tests/cli/store_first.sig
run --functions-only tests/cli/left_behind.v signatures/libc.sig tests/cli/left_behind.sig
run --functions-only tests/cli/put_back.v signatures/libc.sig tests/cli/put_back.sig
run --functions-only tests/cli/replace_loops.v signatures/libc.sig tests/cli/replace_loops.sig
run --functions-only tests/cli/some_rounds.v signatures/libc.sig tests/cli/some_rounds.sig
run --functions-only tests/cli/pointer_params.v signatures/libc.sig signatures/string.sig tests/cli/pointer_params.sig
run --functions-only tests/cli/field_addresses.v signatures/libc.sig tests/cli/field_addresses.sig
run --functions-only tests/cli/never_set.v signatures/libc.sig tests/cli/never_set.sig
run --functions-only tests/cli/unset_reads.v signatures/libc.sig tests/cli/unset_reads.sig
run --functions-only tests/cli/unset_numbers.v signatures/libc.sig tests/cli/unset_numbers.sig
run --functions-only tests/cli/unset_bits.v signatures/libc.sig signatures/string.sig tests/cli/unset_bits.sig
run --functions-only tests/cli/unset_calls.v signatures/libc.sig tests/cli/unset_calls.sig
run --functions-only tests/cli/field_numbers.v signatures/libc.sig tests/cli/field_numbers.sig
run --functions-only tests/cli/owner_flags.v signatures/libc.sig tests/cli/owner_flags.sig
run --functions-only tests/cli/bit_flags.v signatures/libc.sig tests/cli/bit_flags.sig
run --functions-only tests/cli/init_calls.v signatures/libc.sig tests/cli/init_calls.sig
run --functions-only tests/cli/flag_releases.v signatures/libc.sig tests/cli/flag_releases.sig
run --guess --verbose tests/cli/flag_releases.v signatures/libc.sig
run --functions-only tests/cli/read_flags.v signatures/libc.sig tests/cli/read_flags.sig
run --guess --functions-only --verbose tests/cli/read_flags.v signatures/libc.sig
run --guess --functions-only --verbose tests/cli/copied_flags.v signatures/libc.sig
run --guess --verbose tests/cli/changed_by_helpers.v signatures/libc.sig
run --guess --verbose tests/cli/changed_by_helpers.v signatures/libc.sig tests/cli/changed_by_helpers.sig
run --functions-only tests/cli/make_loops.v signatures/libc.sig signatures/string.sig tests/cli/make_loops.sig
run --functions-only tests/cli/fill_result.v signatures/libc.sig signatures/string.sig tests/cli/fill_result.sig
run tests/cli/two_update.v signatures/libc.sig signatures/stdio.sig tests/cli/two_update.sig
run --functions-only tests/cli/local_inner.v signatures/libc.sig tests/cli/local_inner.sig
run --functions-only tests/cli/init_fields.v signatures/libc.sig tests/cli/init_fields.sig
run --functions-only tests/cli/init_nested.v signatures/libc.sig tests/cli/init_nested.sig
run --functions-only tests/cli/number_parts.v signatures/libc.sig tests/cli/number_parts.sig
run --functions-only tests/cli/clear_then_set.v signatures/libc.sig tests/cli/clear_then_set.sig
run --functions-only tests/cli/set_then_clear.v signatures/libc.sig tests/cli/set_then_clear.sig
run tests/cli/fill_twice.v signatures/libc.sig tests/cli/fill_twice.sig
run tests/cli/str_twice.v signatures/libc.sig tests/cli/str_twice.sig
run --guess --functions-only --verbose tests/cli/storing.v signatures/libc.sig signatures/string.sig
run --guess --functions-only --verbose tests/cli/work.v signatures/libc.sig
run --guess --functions-only --verbose tests/cli/saved.v signatures/libc.sig tests/cli/saved.sig
run --guess --functions-only --verbose tests/cli/nulls.v $std
run --guess --functions-only --verbose tests/cli/elements.v $std
run --guess --functions-only --verbose tests/cli/same.v $std
run --guess --functions-only --verbose tests/cli/stack.v $std
run --guess tests/cli/stack.v $std
run --guess --functions-only --verbose tests/cli/strays.v $std
run --guess tests/cli/strays.v $std
run --functions-only tests/cli/stray_fields.v signatures/libc.sig tests/cli/stray_fields.sig
run --guess --functions-only --verbose tests/cli/stray_fields.v signatures/libc.sig
run --functions-only tests/cli/buffer_fields.v signatures/libc.sig tests/cli/buffer_fields.sig
run --functions-only tests/cli/inner_buffers.v signatures/libc.sig signatures/string.sig tests/cli/inner_buffers.sig
run --functions-only tests/cli/unset_copies.v signatures/libc.sig tests/cli/unset_copies.sig
run --functions-only tests/cli/buffer_helpers.v signatures/libc.sig tests/cli/buffer_helpers.sig
run --functions-only --guess --verbose tests/cli/buffer_helpers.v signatures/libc.sig
run --functions-only tests/cli/two_buffers.v signatures/libc.sig tests/cli/two_buffers.sig
run --functions-only --guess --verbose tests/cli/two_buffers.v signatures/libc.sig
run --functions-only tests/cli/own_buffers.v signatures/libc.sig signatures/string.sig tests/cli/own_buffers.sig
run --functions-only --guess --verbose tests/cli/own_buffers.v signatures/libc.sig signatures/string.sig
run --functions-only tests/cli/zeroed.v signatures/libc.sig signatures/string.sig tests/cli/zeroed.sig
run --functions-only --guess --verbose tests/cli/zeroed.v signatures/libc.sig signatures/string.sig
run --guess --functions-only --verbose tests/cli/moved.v $std
run --guess tests/cli/moved.v $std
run --guess --functions-only --verbose tests/cli/one-of.v $std
run --guess tests/cli/one-of.v $std
run --functions-only tests/cli/one-of.v tests/cli/one-of.sig
for line in 'claim longer(borrow p, borrow q) -> borrow p or' 'claim longer(borrow p, borrow q) -> borrow p or p' \
            'claim longer(borrow p, drop q) -> borrow p or q' 'trust longer(borrow p, borrow q) -> borrow p or q'; do
  mkdir -p build/bad-input; echo "$line" > build/bad-input/one-of.sig
  run --functions-only tests/cli/one-of.v build/bad-input/one-of.sig
done
run --guess --functions-only --verbose tests/cli/readonly.v $std tests/cli/readonly.sig
run --guess --functions-only tests/cli/counting.v $std
for line in 'claim length_of(borrow) readonly' 'trust free(drop) readonly' 'trust printf(borrow, ...) read'; do
  mkdir -p build/bad-input; echo "$line" > build/bad-input/readonly.sig
  echo "# $line"; run --functions-only tests/cli/counting.v build/bad-input/readonly.sig
done
for f in $(sed -n 's/^int \(\(ok\|bad\|leak\)_[a-z_]*\)(void).*/\1/p' tests/cli/late.c); do
  run --guess --entry $f tests/cli/late.v $std
done
for f in $(sed -n 's/^int \(\(ok\|bad\|leak\|strict\)_[a-z_]*\)(void).*/\1/p' tests/cli/ends.c); do
  run --guess --entry $f tests/cli/ends.v $std
done
for line in 'claim f(borrow l, into l)' 'trust f(borrow, into)' 'trust f(borrow, into l)' 'trust f(drop l, into l)' \
            'trust f(borrow a, borrow b, into a, into b)' 'trust f(borrow l, into l, drop)' 'trust f(borrow l, into l, ...)'; do
  mkdir -p build/bad-input; echo "$line" > build/bad-input/into.sig
  echo "# $line"; run tests/cli/into.v build/bad-input/into.sig
done

# The same if the function may fail.
for f in $(sed -n 's/^int \(\(ok\|bad\|leak\|strict\)_[a-z_]*\)(void).*/\1/p' tests/cli/attempts.c); do
  run --guess --entry $f tests/cli/attempts.v $std tests/cli/attempts.sig
done
run --guess --verbose --entry ok_wrapper tests/cli/attempts.v $std tests/cli/attempts.sig
run --guess --entry strict_pointer tests/cli/attempts.v $std tests/cli/attempts.sig tests/cli/attempts-pointer.sig
run --functions-only tests/cli/attempts.v $std tests/cli/attempts.sig tests/cli/attempts-claims.sig
for line in 'trust f(borrow l, into l if)' 'trust f(borrow l, into l if not)' 'claim f(borrow l, into l if result)' \
            'trust f(borrow l, into l if result) -> owned' 'trust f(borrow l, into l, into l if result)' \
            'trust f(borrow l, into l if result, into l if not result)' 'trust list_add(borrow l, into l if result)'; do
  echo "$line" > build/bad-input/into.sig
  echo "# $line"; run tests/cli/into.v build/bad-input/into.sig
done

# Many paths.
for f in $(sed -n 's/^int \(ok_[a-z_]*\|bad_[a-z_]*\)(void).*/\1/p' tests/cli/paths.c); do
  run --entry $f tests/cli/paths.v signatures/libc.sig signatures/stdio.sig
done

# Memory that a structure owns through a field.
for f in $(sed -n 's/^int \(ok_[a-z_]*\|bad_[a-z_]*\)(void).*/\1/p' tests/cli/fields.c); do
  run --entry $f tests/cli/fields.v signatures/libc.sig tests/cli/fields.sig
done

# The code of a container.
run tests/cli/containers.v signatures/libc.sig tests/cli/containers.sig
for f in ok_main bad_stale ok_realloc; do
  run --entry $f tests/cli/growing.v signatures/libc.sig tests/cli/growing.sig
done
for f in ok_main bad_store bad_argument; do
  run --entry $f tests/cli/lengths.v signatures/libc.sig tests/cli/lengths.sig
done
for f in $(sed -n "s/^int \(ok_[a-z_]*\|bad_[a-z_]*\|strict_[a-z_]*\)(void)$/\1/p" tests/cli/copies.c); do
  run --entry $f tests/cli/copies.v signatures/libc.sig tests/cli/copies.sig
done
run --guess --verbose --entry bad_argument tests/cli/copies.v signatures/libc.sig
for f in ok_main bad_leak bad_stale; do
  run --entry $f tests/cli/detached.v $std signatures/stdarg.sig tests/cli/detached.sig
done
run --entry ok_main tests/cli/renewing.v $std tests/cli/renewing.sig
for f in ok_main bad_main_self bad_main_freed; do
  run --entry $f tests/cli/extending.v $std tests/cli/extending.sig
done
for f in ok_copy bad_order bad_even bad_failed ok_failed; do
  run --entry $f tests/cli/comparing.v $std tests/cli/comparing.sig
done
for f in ok_main bad_after_free bad_after_reserve; do
  run --entry $f tests/cli/filling.v $std tests/cli/filling.sig
done
# Functions of the program that get a container.
h="tests/cli/helpers.v signatures/libc.sig tests/cli/helpers.sig"
run --entry ok_main $h tests/cli/helpers-claims.sig
run --functions-only $h tests/cli/helpers-bad.sig
for f in ok_main ok_append ok_copies ok_leaky bad_after_fill bad_after_done bad_append_self bad_after_append bad_no_done; do
  run --guess --verbose --entry $f $h
done
for f in $(sed -n 's/^int \([a-z]*_[a-z_]*\)(void)$/\1/p' tests/cli/addresses.c); do
  run --guess --verbose --entry $f tests/cli/addresses.v $std tests/cli/addresses.sig
done

# Calls through function pointers.
for f in $(sed -n 's/^int \(ok_[a-z_]*\|bad_[a-z_]*\)(void).*/\1/p' tests/cli/pointers.c); do
  run --guess --verbose --entry $f tests/cli/pointers.v signatures/libc.sig
done

run --guess --functions-only --verbose tests/cli/unfreed.v signatures/libc.sig tests/cli/unfreed.sig

# Canon-C's owned strings, also with guessed claims.
for f in $(sed -n 's/^int \(ok_[a-z_]*\|bad_[a-z_]*\)(void).*/\1/p' $c/str.c); do
  run --guess --verbose --entry $f $c/str.v $std $c/str.sig
done

# Functions with [switch].
w="tests/cli/switches.v signatures/libc.sig tests/cli/switches.sig"
for f in $(sed -n 's/^int \(\(ok\|bad\|leak\)_[a-z_]*\)(void).*/\1/p' tests/cli/switches.c); do
  case $f in
    ok_trusted) run --verbose --entry $f $w tests/cli/switches-trust.sig ;;
    bad_trusted) run --entry $f $w tests/cli/switches-wrong.sig ;;
    *) run --guess --entry $f $w ;;
  esac
done
run --guess --verbose --functions-only $w

# Volatile variables and compiler builtins.
w="tests/cli/volatiles.v signatures/libc.sig signatures/builtins.sig"
run $w tests/cli/volatiles.sig
run --functions-only --guess --verbose $w signatures/stdarg.sig
run --entry use_keep $w tests/cli/volatiles-trust.sig

# goto.
for f in $(sed -n 's/^int \(ok_[a-z_]*\|bad_[a-z_]*\)(void).*/\1/p' tests/cli/jumps.c); do
  run --guess --verbose --entry $f tests/cli/jumps.v signatures/libc.sig
done

# setjmp.
for f in $(sed -n 's/^int \(ok_[a-z_]*\|bad_[a-z_]*\)(void).*/\1/p' tests/cli/setjmp.c); do
  run --guess --verbose --entry $f tests/cli/setjmp.v signatures/libc.sig signatures/setjmp.sig
done
run --guess tests/cli/setjmp-loops.v signatures/libc.sig signatures/setjmp.sig

# Functions with a variable number of arguments.
for f in $(sed -n 's/^int \(ok_[a-z_]*\|bad_[a-z_]*\)(void).*/\1/p' tests/cli/variadic.c); do
  run --guess --verbose --entry $f tests/cli/variadic.v $std signatures/stdarg.sig
done

# Numbers in texts, and the time.
for f in $(sed -n 's/^int \(ok_[a-z_]*\|bad_[a-z_]*\)(void).*/\1/p' tests/cli/numbers.c); do
  run --guess --verbose --entry $f tests/cli/numbers.v $std signatures/time.sig
done

# Tracked pointers as arguments of printf.
for f in $(sed -n 's/^int \(ok_[a-z_]*\|bad_[a-z_]*\)(void).*/\1/p' tests/cli/printing.c); do
  run --guess --verbose --entry $f tests/cli/printing.v $std
done

# Containers that are appended to themselves.
for f in $(sed -n 's/^int \(ok_[a-z_]*\|unproved_[a-z_]*\|bad_[a-z_]*\)(void).*/\1/p' tests/cli/overlapping.c); do
  run --verbose --entry $f tests/cli/overlapping.v $std signatures/stdarg.sig tests/cli/overlapping.sig
done
run --verbose --functions-only tests/cli/overlapping.v $std signatures/stdarg.sig tests/cli/overlapping.sig tests/cli/overlapping-claims.sig

# Containers that keep elements in the structure itself.
i="tests/cli/inside.v signatures/libc.sig signatures/string.sig signatures/stdio.sig tests/cli/inside.sig"
for f in $(sed -n 's/^int \(ok_[a-z_]*\|bad_[a-z_]*\)(void).*/\1/p' tests/cli/inside.c); do
  run --entry $f $i
done
run --guess $i

# Calls through pointers of the type of [free], when its address is not taken and when it is.
run --guess --verbose tests/cli/named.v signatures/libc.sig
run --guess --verbose tests/cli/taken.v signatures/libc.sig

# Input that cannot be checked.
t=build/bad-input; rm -rf $t; mkdir -p $t
good=tests/cli/reasons.v
bad() { printf '%s\n' "$1" > $t/bad.sig; run $good $t/bad.sig; }
run
run --unknown
run missing.v
run $good missing.sig
run --functions-only $good
run --entry nothing $good
run --entry abs $good
run --entry main --functions-only $good
run README.md
run $good signatures/libc.sig signatures/libc.sig
bad 'trust free(release)'
bad 'trust free(drop) -> moved'
bad 'trust free(drop, drop)'
bad 'trust free(drop p, drop p)'
bad 'trust f(borrow p) -> move p'
bad 'trust f(borrow p) -> borrow q'
bad 'trust f(out)'
bad 'claim f(out) -> owned'
bad 'claim f(update p)'
bad 'trust f(update p) -> owned'
bad 'trust f(clear p, out) -> owned'
bad 'claim missing(untracked)'
bad 'claim abs(untracked)'
good=tests/cli/printing.v
bad 'trust puts(borrow, ...)'
bad 'trust show(borrow, borrow, ...)'
bad 'claim show(borrow, borrow, ...)'
bad 'trust printf(borrow, ..., borrow)'
bad 'trust printf(borrow, overlap ...)'
bad 'trust printf(borrow, overlap ..., borrow)'
bad 'claim show(overlap, borrow)'
good=tests/cli/reasons.v
bad 'free(drop)'
bad 'trust free drop'
bad 'trust free(drop) # fine
trust free;'
change() { sed "$1" $good > $t/bad.v; run $t/bad.v; }
change 's/arch := "x86"/arch := "arm"/'
change 's/model := "64"/model := "32sse2"/'
change 's/version := "3.17"/version := "2.0"/'
change 's/^Definition f_good/Axiom a : False.\nDefinition f_good/'
change 's/f_double_free := /f_good := /'
change 's/(Sreturn (Some (Etempvar _sum tint)))/(Sreturn (Some (Etempvar _nothing tint)))/'
change '$d;/mkprogram/d'
rm -rf $t
