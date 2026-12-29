#!/bin/sh
# Tests build/verown. Run it with `make test`.
#
# 1. The reader: Rocq proves that what the tool reads from a file is what Rocq reads.
# 2. The verdicts: compared with verdicts.txt.
set -u
cd "$(dirname "$0")/../.."
rocq=${ROCQ:-rocq}
tmp=build/reader

# Compares one file: `run.sh --reader name:file`.
compare() { # name, file
  d=$tmp/$1; mkdir -p $d
  cp "$2" $d/original.v
  build/verown --dump-rocq "$2" > $d/read.v || return 1
  cat > $d/compare.v <<'V'
From compcert Require Import AST Ctypes Clight.
From Reader Require original read.
Goal prog_types original.prog = read.types. Proof. reflexivity. Qed.
Goal prog_defs original.prog = read.defs. Proof. reflexivity. Qed.
Goal prog_public original.prog = read.public. Proof. reflexivity. Qed.
Goal prog_main original.prog = read.main. Proof. reflexivity. Qed.
V
  r="$rocq c -q -w none $(cat _CoqProject) -R $d Reader"
  $r $d/original.v && $r $d/read.v || return 1
  if [ "$1" = canary ]; then
    # The comparison must notice one changed number.
    sed 's/Int.repr (7)%Z/Int.repr (8)%Z/' $d/read.v > $d/x && ! cmp -s $d/x $d/read.v || return 1
    mv $d/x $d/read.v; $r $d/read.v || return 1
    ! $r $d/compare.v 2> /dev/null
  else
    $r $d/compare.v
  fi
}

if [ "${1:-}" = --reader ]; then
  n=${2%%:*}
  if compare $n "${2#*:}"; then echo "ok      reader: $n"; exit 0; else echo "FAILED  reader: $n"; exit 1; fi
fi

rm -rf $tmp; mkdir -p $tmp
# Four at a time: each one can take more than 500 MB.
for x in canon-c:tests/canon-c/wrappers.v syntax:tests/cli/syntax.v reasons:tests/cli/reasons.v \
         leaks:tests/canon-c/leaks.v unfreed:tests/cli/unfreed.v starting:tests/cli/starting.v emptied:tests/cli/emptied.v running:tests/cli/running.v memory:tests/cli/memory.v texts:tests/cli/texts.v cleared:tests/cli/cleared.v numbered:tests/cli/numbered.v \
         reads:tests/cli/reads.v str:tests/canon-c/str.v inner:tests/cli/inner.v into:tests/cli/into.v attempts:tests/cli/attempts.v parts:tests/cli/parts.v late:tests/cli/late.v repeated:tests/cli/repeated.v constants:tests/cli/constants.v cases:tests/cli/cases.v resizing:tests/cli/resizing.v buffers:tests/cli/buffers.v pushing:tests/cli/pushing.v storing:tests/cli/storing.v returning:tests/cli/returning.v work:tests/cli/work.v saved:tests/cli/saved.v nulls:tests/cli/nulls.v elements:tests/cli/elements.v same:tests/cli/same.v stack:tests/cli/stack.v strays:tests/cli/strays.v moved:tests/cli/moved.v one-of:tests/cli/one-of.v readonly:tests/cli/readonly.v counting:tests/cli/counting.v ends:tests/cli/ends.v pointers:tests/cli/pointers.v paths:tests/cli/paths.v fields:tests/cli/fields.v containers:tests/cli/containers.v growing:tests/cli/growing.v lengths:tests/cli/lengths.v copies:tests/cli/copies.v detached:tests/cli/detached.v renewing:tests/cli/renewing.v extending:tests/cli/extending.v comparing:tests/cli/comparing.v volatiles:tests/cli/volatiles.v \
         canary:tests/cli/syntax.v; do
  echo $x
done | xargs -n 1 -P 4 sh tests/cli/run.sh --reader &
readers=$!
status=0
if sh tests/cli/verdicts.sh > build/verdicts.txt; diff -u tests/cli/verdicts.txt build/verdicts.txt
then echo "ok      verdicts"; else echo "FAILED  verdicts"; status=1; fi
wait $readers || status=1
exit $status
