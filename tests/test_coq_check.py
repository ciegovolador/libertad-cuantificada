"""Smoke tests: every Coq theory file compiles cleanly under coq/check.sh
(jsCoq WASM engine, no native coqc required).

This is the same check that caught RecursiveSelfImprovement.v's fully-qualified
`Libertad.Pursuit.X` references breaking under the resolve_deps.py fallback path.
"""
import shutil
import subprocess
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parent.parent
COQ_DIR = ROOT / "coq"
THEORIES = sorted((COQ_DIR / "theories").glob("*.v"))

pytestmark = pytest.mark.skipif(
    shutil.which("npx") is None or not (ROOT / "wasm" / "node_modules").is_dir(),
    reason="jsCoq WASM toolchain (npx + wasm/node_modules) not available",
)


@pytest.mark.parametrize("theory_file", THEORIES, ids=lambda p: p.name)
def test_theory_compiles(theory_file):
    result = subprocess.run(
        ["./check.sh", f"theories/{theory_file.name}"],
        cwd=COQ_DIR,
        capture_output=True,
        text=True,
        timeout=120,
    )
    errors = [
        line for line in result.stdout.splitlines() + result.stderr.splitlines()
        if "[Error]" in line or "error resolving dependencies" in line
    ]
    assert not errors, f"{theory_file.name} failed to compile:\n" + "\n".join(errors)
