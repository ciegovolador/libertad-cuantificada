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

# Verify the jsCoq install npx is about to use. If it is missing, `npx` silently
# tries to download jsCoq (~140MB) or dies with a cryptic
# ".nra.cache: No such file" unix_open error from the Coq plugin loader. Say so
# up front instead. (This is the real defect behind what looked like a cwd bug:
# check.sh depends on wasm/../analysis's npm install having run.)
if ! node -e "require.resolve('jscoq/package.json')" >/dev/null 2>&1; then
  echo "jsCoq no está instalado (no se resuelve desde wasm/)."
  echo "Instalalo una vez con:  python3 analysis/build_coq_web.py   (o: cd analysis && npm install)"
  echo "El bundle WASM sirve el mismo motor; sin él, check.sh no puede correr."
  exit 2
fi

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
