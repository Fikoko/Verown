#!/bin/sh
# Regenerate wrappers.v, str.v and leaks.v from wrappers.c, str.c and leaks.c.
#
# Needs clightgen from CompCert 3.18, which is licensed for non-commercial use
# only (see docs/dependencies.md), and a checkout of Canon-C. Building Verown does
# not need this script.
#
#   CLIGHTGEN=/path/to/clightgen CANON_C=/path/to/Canon-C ./generate.sh
#
# Set CLIGHTGEN_FLAGS if clightgen is not installed, for example
#   "-stdlib DIR/runtime -I DIR/runtime/include"
set -eu
cd "$(dirname "$0")"
"${CLIGHTGEN:-clightgen}" -fstruct-passing ${CLIGHTGEN_FLAGS:-} \
  -I "${CANON_C:?set CANON_C to a checkout of Canon-C}" -o wrappers.v wrappers.c
"${CLIGHTGEN:-clightgen}" -fstruct-passing ${CLIGHTGEN_FLAGS:-} -o leaks.v leaks.c
"${CLIGHTGEN:-clightgen}" -fstruct-passing ${CLIGHTGEN_FLAGS:-} \
  -I "${CANON_C:?set CANON_C to a checkout of Canon-C}" -o str.v str.c
