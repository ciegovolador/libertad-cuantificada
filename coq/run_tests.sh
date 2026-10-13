#!/bin/bash
# Test runner for Coq formalization (without dune/opam)
# Assumes Coq is installed via system package manager

set -e

cd /home/m/Documents/lab/libertad/coq

echo "=== Coq Formalization: Libertad cuantificada y reglas de autómatas ==="
echo ""

# Check if coqc is available
if ! command -v coqc &> /dev/null; then
    echo "ERROR: coqc not found. Install Coq first:"
    echo "  Ubuntu/Debian: apt-get install coq"
    echo "  Or use opam: opam install coq"
    exit 1
fi

echo "Coq version:"
coqc -version
echo ""

# Build using coq_makefile (traditional)
echo "=== Generating Makefile ==="
coq_makefile -f _CoqProject -o Makefile

echo ""
echo "=== Building ==="
make -j$(nproc)

echo ""
echo "=== Build successful ==="
echo ""

# Run tests via coqc (type-check only for now)
echo "=== Type-checking test files ==="
for test in tests/*.v; do
    echo "Checking $test..."
    coqc -q -R theories Libertad "$test"
done

echo ""
echo "=== All tests type-check passed ==="