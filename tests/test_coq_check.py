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

Contention (measured 2026-09-05, after `pytest tests/` was unblocked and could
reach this module for the first time):

    pytest tests/               ->  38 failed, 548 passed  (25 min)
    pytest tests/test_coq_check.py -> 136 passed, 0 failed (28 min)

Same tree, same commit, back to back. Every file that failed in the first run
passes alone and passes in a 29-file batch. So the failures are *contention*
with the rest of the suite (node/npx subprocesses from the lab and build tests
competing with the WASM engine), not flakiness in the abstract and certainly
not proof regressions.

Two things were wrong here and both are fixed below:

  1. The retry gate required *every* error line to match a known loader
     signature (`all`). One unrecognised line -- a cascade message emitted
     after the loader already failed -- disabled the retry entirely, which is
     exactly backwards: if the engine failed to load, the whole error list is
     suspect. It is now `any`, and a run that retries into a clean non-transient
     error still breaks out and fails, so no real regression is masked.
  2. A failure reported only the filtered `[Error]` lines, so the 38 failures
     above left nothing to diagnose -- a second 28-minute run was needed just to
     learn they were spurious. Failures now carry the tail of the raw output.
"""

import os
import shutil
import subprocess
import time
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
ATTEMPTS = 4
# Backoff for the TRANSIENT path only -- a healthy run never sleeps here, so the
# cost is paid exclusively by runs that were already failing.
#
# 2026-09-19: it used to be 2 with a LINEAR ramp (2+4+6 = 12s of total patience),
# and that was not enough. The authoritative run came back 15 failed / 164 passed
# in 49:40, and all fifteen passed when re-checked one at a time -- the loader
# signature ("Cannot find library Coq.Numbers.Natural.Abstract.NProperties", 7 of
# them) was already in TRANSIENT_MARKERS, so the retries fired and still lost:
# ~9 xdist workers each loading the ~140MB jsCoq bundle contend for far longer
# than 12s. An expensive guard that needs a human to re-run its reds serially is
# not a guard, so the ramp is now EXPONENTIAL: 5+15+45 = 65s of patience.
BACKOFF_SECONDS = 5
BACKOFF_FACTOR = 3


# A guard that skips is a guard that does not exist. These two skip when their
# toolchain is absent -- which is EVERY environment except an author laptop:
# CI installs pip/npm, not opam, so both evaluate to a screen of "s" and pytest
# still reports success. That is the "vacuous guard reads as safety" failure at
# suite scale. Set LIBERTAD_REQUIRE_COQ=1 for an authoritative run (release,
# pre-merge, any moment you intend to TRUST the result) and a missing toolchain
# becomes a FAILURE instead of a silent pass.
def _jscoq_is_resolvable():
    """La MISMA pregunta que hace coq/check.sh, hecha del mismo modo.

    Antes esto era `(ROOT / "wasm" / "node_modules").is_dir()`, un directorio que en este
    repo **no existe ni existió**: jsCoq se instala en `analysis/node_modules` (lo pone
    `analysis/build_coq_web.py`) y `check.sh` lo localiza con `require.resolve` **desde
    `wasm/`**, que es su cwd. La ruta fija daba `_MISSING = True` siempre, con dos caras y ninguna visible: sin
    `LIBERTAD_REQUIRE_COQ` se salteaban las 197 teorías —una pantalla de `s` que se lee
    como verde, que es exactamente el fallo que este archivo dice combatir— y con la
    variable la corrida autoritativa fallaba por «toolchain ausente» mientras las mismas
    197 teorías compilaban a su lado. Y preguntar hay que preguntarlo **desde el mismo cwd**: la
    resolucion de Node depende del directorio, y en la maquina de autor `wasm/` y
    `analysis/` resuelven a **instalaciones distintas** (una global fuera del repo, una
    dentro). Una primera version de este arreglo sondeaba desde `analysis/` y por eso
    seguia sin preguntar lo que pregunta `check.sh`: sobre la instalacion DOCUMENTADA
    —jsCoq solo en `analysis/node_modules`— daba presente, `check.sh` salia 2 en cada
    archivo, y con el bug de abajo las 197 pasaban. Una pantalla de `s` se cambio por una
    pantalla de `.`, que es peor. Se sondea desde `wasm/`.
    """
    if shutil.which("npx") is None or shutil.which("node") is None:
        return False
    try:
        return (
            subprocess.run(
                ["node", "-e", "require.resolve('jscoq/package.json')"],
                cwd=COQ_DIR.parent / "wasm",
                capture_output=True,
                timeout=30,
            ).returncode
            == 0
        )
    except (OSError, subprocess.SubprocessError):
        return False


_MISSING = not _jscoq_is_resolvable()
_REQUIRED = os.environ.get("LIBERTAD_REQUIRE_COQ", "") not in ("", "0", "false")

if _MISSING and _REQUIRED:
    pytestmark = []  # nothing skipped: the missing toolchain IS the failure

    def test_toolchain_is_present_because_it_was_required():
        pytest.fail(
            "LIBERTAD_REQUIRE_COQ=1 but jsCoq WASM toolchain (npx + wasm/node_modules) is unavailable, so this guard would "
            "have silently passed without checking anything. Install the toolchain or "
            "unset LIBERTAD_REQUIRE_COQ -- do not read a skip as a pass."
        )
else:
    pytestmark = pytest.mark.skipif(
        _MISSING,
        reason="jsCoq WASM toolchain (npx + wasm/node_modules) not available; set LIBERTAD_REQUIRE_COQ=1 to make this a failure",
    )


def _compile_errors(theory_file):
    result = subprocess.run(
        ["./check.sh", f"theories/{theory_file.name}"],
        cwd=COQ_DIR,
        capture_output=True,
        text=True,
        timeout=120,
    )
    raw = result.stdout.splitlines() + result.stderr.splitlines()
    errors = [line for line in raw if "[Error]" in line or "error resolving dependencies" in line]
    # Un codigo de salida no cero SIN linea `[Error]` es el caso peligroso: `check.sh`
    # sale 2 con «jsCoq no esta instalado (no se resuelve desde wasm/).», que no contiene
    # `[Error]`, asi que filtrar por texto daba `errors == []` y las 197 teorias PASABAN
    # vacuamente — la guarda no podia distinguir «compilo» de «no arranco». El gemelo
    # `test_coq_native_build.py` si exigia `returncode == 0`; se habia reparado uno solo.
    # Se sintetiza una linea de error para que el reporte diga que fue del proceso.
    if result.returncode != 0 and not errors:
        errors = [
            f"[Error] check.sh salio con codigo {result.returncode} sin emitir "
            f"ninguna linea `[Error]`: no compilo, no arranco."
        ]
    return errors, raw


@pytest.mark.parametrize("theory_file", THEORIES, ids=lambda p: p.name)
def test_theory_compiles(theory_file):
    errors, raw = [], []
    saw_transient = False
    for attempt in range(ATTEMPTS):
        try:
            errors, raw = _compile_errors(theory_file)
        except subprocess.TimeoutExpired:
            if attempt == ATTEMPTS - 1:
                raise
            time.sleep(BACKOFF_SECONDS * (BACKOFF_FACTOR**attempt))
            continue
        if not errors:
            return
        # ANY transient marker means the engine failed to load, which makes the
        # whole error list suspect -- including lines that look like proof
        # errors but are cascades of the load failure. Retry. A retry that comes
        # back with no transient marker breaks out and fails, so a genuine
        # regression is never retried away.
        transient = any(marker in line for line in errors for marker in TRANSIENT_MARKERS)
        saw_transient = saw_transient or transient
        if not transient:
            break
        if attempt < ATTEMPTS - 1:
            time.sleep(BACKOFF_SECONDS * (BACKOFF_FACTOR**attempt))
    assert not errors, (
        f"{theory_file.name} failed to compile after {ATTEMPTS} attempt(s)"
        + (
            " (loader signature seen at least once -- this is the contention mode, not a"
            " proof regression; re-check it alone with"
            f" `./coq/check.sh theories/{theory_file.name}` before believing it)"
            if saw_transient
            else ""
        )
        + ":\n"
        + "\n".join(errors)
        + "\n--- last raw output (tail) ---\n"
        + "\n".join(raw[-40:])
    )
