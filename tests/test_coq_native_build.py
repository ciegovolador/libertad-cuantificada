"""Every Coq theory must be SELF-CONTAINED: it must compile with native
`coqc` against only what it explicitly Requires.

WHY THIS EXISTS (added 2026-09-05, after the native build was found at 47
failures out of 143 files).

`coq/check.sh` — the canonical WASM checker, and until today the only checker
in the loop — **inlines the source of a file's `Require Import Libertad.*`
dependencies** instead of linking compiled modules. That makes it structurally
incapable of noticing a missing import: every symbol any ancestor ever defined
is in scope, so a file that never declares what it uses still verifies.

Native `coqc` links `.vo` files instead, and `Require Import Libertad.X` does
NOT re-export what X itself imported (that would need `Require Export`). So the
two checkers disagree exactly on self-containment, and 47 files had drifted.

The class of error this catches, which check.sh cannot:

  1. Missing stdlib import -- a file using `R` or `lia` without requiring
     `Reals` / `Lia`. Loud under coqc, invisible under check.sh.

  2. Missing project import -- a file using `mytanh`, `Vec`, `nsq`, `disc`
     from a module it never required, inheriting it transitively.

  3. THE DANGEROUS ONE: a missing project import that a **standard-library
     homonym silently fills**. `SymmetricPairsAlwaysRotate.v` used `disc` from
     `RotationRequiresOppositeSigns.v` without importing it -- and
     `Coq.Reals.Rtopology` also defines `disc`. Under check.sh it resolved to
     the project's; under coqc, to the stdlib's. Same file, same proof script,
     *different mathematical object depending on the toolchain*. Nothing was
     mis-proved, but only by luck: a missing import that says "not found" is
     loud, one that a homonym fills is not.

So this is not a duplicate of test_coq_check.py. That one asks "does it
prove?"; this one asks "does it prove *what it says*, from what it declares?".
Both are needed, and neither substitutes for the other.

Native coqc is author-time tooling (CLAUDE.md: the WASM bundle is the canonical
artifact), so this test skips when coqc is unavailable -- BUT a skip must never
be mistaken for a pass. Set `LIBERTAD_REQUIRE_COQ=1` and a missing toolchain
becomes a FAILURE instead, which is what any run you intend to trust should do.
"""

import os
import shutil
import subprocess
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parent.parent
COQ_DIR = ROOT / "coq"
COQPROJECT = COQ_DIR / "_CoqProject"
COQPROJECT_NATIVE = COQ_DIR / "_CoqProject.native"

# opam switches are not usually on PATH for a bare pytest run.
_OPAM_BIN = Path.home() / ".opam" / "libertad-coq" / "bin"


def _coqc() -> str | None:
    found = shutil.which("coqc")
    if found:
        return found
    candidate = _OPAM_BIN / "coqc"
    return str(candidate) if candidate.is_file() else None


def _ordered_theories() -> list[str]:
    """_CoqProject lists theories in dependency order; respect it."""
    if not COQPROJECT.is_file():
        return []
    return [
        line[1:].strip()
        for line in COQPROJECT.read_text(encoding="utf-8").splitlines()
        if line.startswith("-theories/")
    ]


def _ordered_native() -> list[str]:
    """The mathcomp block, in DEPENDENCY order, from coq/_CoqProject.native.

    These files require each other as `Libertad.X` -- the same logical prefix
    the WASM tree uses -- so they need `-Q theories_native Libertad` and a
    topological order, not an alphabetical one.
    """
    if not COQPROJECT_NATIVE.is_file():
        return []
    return [
        line[1:].strip()
        for line in COQPROJECT_NATIVE.read_text(encoding="utf-8").splitlines()
        if line.startswith("-theories_native/")
    ]


# A guard that skips is a guard that does not exist. These two skip when their
# toolchain is absent -- which is EVERY environment except an author laptop:
# CI installs pip/npm, not opam, so both evaluate to a screen of "s" and pytest
# still reports success. That is the "vacuous guard reads as safety" failure at
# suite scale. Set LIBERTAD_REQUIRE_COQ=1 for an authoritative run (release,
# pre-merge, any moment you intend to TRUST the result) and a missing toolchain
# becomes a FAILURE instead of a silent pass.
_MISSING = _coqc() is None
_REQUIRED = os.environ.get("LIBERTAD_REQUIRE_COQ", "") not in ("", "0", "false")


# Skip when the toolchain is absent, FAIL when it is absent and the run declared
# itself authoritative. One code path: no separate marker test, and no chance of
# the real tests running with `_coqc()` = None and burying the message under a
# TypeError (which is what CI showed on 2026-09-06).
pytestmark = pytest.mark.skipif(
    _MISSING and not _REQUIRED,
    reason="native coqc not available; set LIBERTAD_REQUIRE_COQ=1 to make this a failure",
)


def _require_toolchain() -> None:
    if _MISSING:
        pytest.fail(
            "LIBERTAD_REQUIRE_COQ=1 but native coqc is unavailable, so this guard would "
            "have silently passed without checking anything. Install the toolchain or "
            "unset LIBERTAD_REQUIRE_COQ -- do not read a skip as a pass."
        )


def test_every_theory_is_self_contained():
    _require_toolchain()
    coqc = _coqc()
    env = dict(os.environ)
    env["PATH"] = f"{_OPAM_BIN}{os.pathsep}{env.get('PATH', '')}"

    # STALE .vo MASKING. coqc links dependencies' existing .vo files, so a file
    # can compile against an OUTDATED compiled dependency and pass here while
    # failing from a cold clone -- which is the state a reader actually starts
    # in. In the authoritative run, wipe the build artefacts first so what is
    # verified is a build from scratch. Left incremental by default because a
    # cold build is minutes, and the fast path still catches most drift.
    if _REQUIRED:
        for pattern in ("*.vo", "*.vok", "*.vos", "*.glob"):
            for stale in (COQ_DIR / "theories").glob(pattern):
                stale.unlink()

    failures: list[str] = []
    for theory in _ordered_theories():
        result = subprocess.run(
            [coqc, "-Q", "theories", "Libertad", theory],
            cwd=COQ_DIR,
            capture_output=True,
            text=True,
            timeout=600,
            env=env,
        )
        if result.returncode == 0:
            continue
        errors = [
            line
            for line in (result.stdout + result.stderr).splitlines()
            if line.startswith("Error")
        ]
        first = errors[0] if errors else "(no Error line; see output)"
        failures.append(f"{theory}: {first}")

    assert not failures, (
        f"{len(failures)} theory file(s) do not compile with native coqc, i.e. they "
        f"use names they never Require. `check.sh` cannot see this because it inlines "
        f"dependency source. Add the missing `Require Import` -- and note that a name "
        f"the standard library also defines (e.g. `disc`) will silently resolve to the "
        f"WRONG definition rather than erroring, so import the defining module AFTER "
        f"`Reals` so the project definition shadows:\n  " + "\n  ".join(failures)
    )


def test_every_native_theory_compiles():
    """The 31 mathcomp theories must compile too.

    WHY THIS EXISTS (added 2026-09-06, found by an independent audit). Until
    today NO compiler ran on `coq/theories_native/` in any guard: the directory
    appears nowhere in `_CoqProject`, so `_ordered_theories()` above never saw
    it, and `check.sh` cannot load mathcomp by construction. Only text scans
    (line counts, axiom census, duplicate names) touched it.

    That is not cosmetic. §6.4 cites this block in its headline sentence and
    several of its files carry `⊢` marks -- Proposición 14(iv), the mathcomp
    route for Observación 10 (`SymmetricRankOneSpan.v`), and Teorema 1's
    certificate (`SlowGameStability.v`). A `⊢` with no compiler behind it is
    exactly what this project says it does not tolerate, and 5 of the 31 files
    had no `.vo` at all when the hole was found.

    The justification previously written into the sibling guard -- that these
    files "need a mathcomp toolchain this project does not install" -- was
    FALSE: mathcomp lives in the same opam switch `_OPAM_BIN` already finds.
    A real gap was being excused by a wrong premise.
    """
    _require_toolchain()
    coqc = _coqc()
    env = dict(os.environ)
    env["PATH"] = f"{_OPAM_BIN}{os.pathsep}{env.get('PATH', '')}"

    native = _ordered_native()
    assert native, "coq/_CoqProject.native is missing or lists no theory."

    if _REQUIRED:
        for pattern in ("*.vo", "*.vok", "*.vos", "*.glob"):
            for stale in (COQ_DIR / "theories_native").glob(pattern):
                stale.unlink()

    failures: list[str] = []
    for theory in native:
        result = subprocess.run(
            [coqc, "-Q", "theories_native", "Libertad", theory],
            cwd=COQ_DIR,
            capture_output=True,
            text=True,
            timeout=900,
            env=env,
        )
        if result.returncode == 0:
            continue
        errors = [
            line
            for line in (result.stdout + result.stderr).splitlines()
            if line.startswith("Error")
        ]
        failures.append(f"{theory}: {errors[0] if errors else '(see output)'}")

    assert not failures, (
        f"{len(failures)} native mathcomp theory file(s) do not compile:\n  "
        + "\n  ".join(failures)
    )
