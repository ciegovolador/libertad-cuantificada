#!/bin/bash
# Headless Coq checker using the jsCoq WASM engine (no system Coq/opam/sudo needed).
# Usage: ./check.sh theories/FieldTheory.v   (path relative to coq/, or absolute)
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

npx jscoq run \
  --load coq-base.coq-pkg \
  --load coq-arith.coq-pkg \
  --load coq-reals.coq-pkg \
  --load coq-collections.coq-pkg \
  -l "$ABS"
