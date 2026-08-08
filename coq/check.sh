#!/bin/bash
# Headless Coq checker using the jsCoq WASM engine (no system Coq/opam/sudo needed).
#
# Loads the target .v file along with its Require Import Libertad.* dependencies
# (inlined automatically) so cross-file proofs verify end-to-end.
#
# When libertad.coq-pkg with .vo files is available (built by build_coq_pkg.py
# with native coqc), --load is used for faster startup.  Otherwise the script
# falls back to inlining dependencies as raw source — same result, slower.
#
# Usage: ./check.sh theories/SlowRuleGameLQ.v   (path relative to coq/, or absolute)
set -e
COQ_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$COQ_DIR/../wasm"

FILE="$1"
if [ -z "$FILE" ]; then
  echo "usage: $0 <path/to/file.v>"
  exit 1
fi
case "$FILE" in
  /*) ABS="$FILE" ;;
  *) ABS="$COQ_DIR/$FILE" ;;
esac

if [ ! -f "$ABS" ]; then
  echo "file not found: $ABS"
  exit 1
fi

# Resolve dependencies: inline Require Import Libertad.* as raw source.
RESOLVED=$(python3 "$COQ_DIR/resolve_deps.py" "$ABS" 2>/dev/null) || {
  echo "error resolving dependencies"
  exit 1
}
TMPFILE=$(mktemp /tmp/libertad-check-XXXXXX.v)
echo "$RESOLVED" > "$TMPFILE"
trap 'rm -f "$TMPFILE"' EXIT

# Pre-load the libertad package if it exists and has .vo files.
LIBERTAD_PKG="libertad.coq-pkg"
if [ -f "$LIBERTAD_PKG" ]; then
  # Check if the package has .vo files (compiled) or just .v (source-only).
  HAS_VO=$(unzip -l "$LIBERTAD_PKG" 2>/dev/null | grep -c '\.vo$' || true)
  if [ "$HAS_VO" -gt 0 ]; then
    LIBERTAD_LOAD="--load $LIBERTAD_PKG"
  else
    LIBERTAD_LOAD=""
  fi
else
  LIBERTAD_LOAD=""
fi

npx jscoq run \
  --load coq-base.coq-pkg \
  --load coq-arith.coq-pkg \
  --load coq-reals.coq-pkg \
  --load coq-collections.coq-pkg \
  $LIBERTAD_LOAD \
  -l "$TMPFILE"
