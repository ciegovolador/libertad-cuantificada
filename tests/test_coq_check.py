"""Smoke tests: every Coq theory file compiles cleanly under coq/check.sh
(jsCoq WASM engine, no native coqc required).

This is the same check that caught RecursiveSelfImprovement.v's fully-qualified
`Libertad.Pursuit.X` references breaking under the resolve_deps.py fallback path.

Flakiness (found 2026-09-04): the jsCoq WASM engine intermittently fails to
*load* a plugin or library rather than failing to *prove* anything — three
distinct signatures were observed on files that verify clean on a re-run:

    Cannot load Coq.Program.Basics: no physical path bound to Coq.Program
    Cannot find library Coq.Reals.SplitRmult in loadpath
    Anomaly "Uncaught exception ... DynLinkFailed(".../ring_plugin.cma")"

A full-suite run reported three such failures at once, all spurious. That noise
is dangerous: it trains the reader to ignore a red Coq check, which is the only
proof-regression detector this project has. So loader failures are retried, and
anything that is NOT a known loader signature fails immediately, on the first
attempt, exactly as before.
"""
import shutil
import subprocess
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parent.parent
COQ_DIR = ROOT / "coq"
THEORIES = sorted((COQ_DIR / "theories").glob("*.v"))

# Engine/loader failures, never proof failures. Retried, never ignored.
TRANSIENT_MARKERS = (
    "no physical path bound to",
    "Cannot find library",
    "DynLinkFailed",
    "Anomaly",
)
ATTEMPTS = 3

pytestmark = pytest.mark.skipif(
    shutil.which("npx") is None or not (ROOT / "wasm" / "node_modules").is_dir(),
    reason="jsCoq WASM toolchain (npx + wasm/node_modules) not available",
)


def _compile_errors(theory_file):
    result = subprocess.run(
        ["./check.sh", f"theories/{theory_file.name}"],
        cwd=COQ_DIR,
        capture_output=True,
        text=True,
        timeout=120,
    )
    return [
        line for line in result.stdout.splitlines() + result.stderr.splitlines()
        if "[Error]" in line or "error resolving dependencies" in line
    ]


@pytest.mark.parametrize("theory_file", THEORIES, ids=lambda p: p.name)
def test_theory_compiles(theory_file):
    errors = []
    for attempt in range(ATTEMPTS):
        try:
            errors = _compile_errors(theory_file)
        except subprocess.TimeoutExpired:
            if attempt == ATTEMPTS - 1:
                raise
            continue
        if not errors:
            return
        transient = all(
            any(marker in line for marker in TRANSIENT_MARKERS) for line in errors
        )
        if not transient:
            break
    assert not errors, (
        f"{theory_file.name} failed to compile after {ATTEMPTS} attempt(s):\n"
        + "\n".join(errors)
    )
