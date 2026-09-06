"""No project identifier may collide with a Coq standard-library name unless the
collision is acknowledged on purpose.

WHY THIS EXISTS (added 2026-09-05). This is the one hazard that survived every
other guard built that day, and it is the worst of them.

`SymmetricPairsAlwaysRotate.v` used `disc`, defined in
`RotationRequiresOppositeSigns.v`, without importing it -- and
`Coq.Reals.Rtopology` also defines `disc`. `check.sh` inlines dependency source,
so it resolved to the project's definition; native `coqc` links `.vo` and does
not re-export, so it resolved to the STANDARD LIBRARY's. Same file, same proof
script, a different mathematical object depending on which checker ran.

That instance was caught only by luck: the stdlib's `disc` takes a `posreal`, so
the mismatch produced a type error. **A collision whose signature happens to
match would compile clean under both toolchains and silently prove a different
theorem, with no error anywhere.** `tests/test_coq_native_build.py` cannot see
that, and neither can anything else.

Since the dangerous case is undetectable after the fact, this guard attacks it
before the fact: enumerate every top-level project identifier, ask Coq to
`Locate` it with ONLY the standard library loaded, and treat anything that
resolves as a hazard that must be acknowledged in
`coq/known-stdlib-collisions.txt`. A new collision then arrives as a failing
test with a decision to make -- rename, or acknowledge and make sure the
defining module is imported after `Reals` so the project definition shadows --
instead of arriving unnoticed.

Also fails on a STALE registry entry, so the list cannot quietly rot into a
list of names nobody has checked in a year.
"""
import os
import re
import shutil
import subprocess
import tempfile
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parent.parent
THEORIES = ROOT / "coq" / "theories"
REGISTRY = ROOT / "coq" / "known-stdlib-collisions.txt"

_OPAM_BIN = Path.home() / ".opam" / "libertad-coq" / "bin"

# The stdlib modules the project actually imports; a name is only a hazard if it
# is reachable from these.
_STDLIB_IMPORTS = "Require Import Reals Lra Lia List.\n"

_DECL = re.compile(
    r"^(?:Definition|Lemma|Theorem|Corollary|Fixpoint|Record|Inductive)"
    r"\s+([A-Za-z_][A-Za-z0-9_']*)",
    re.M,
)


def _coqc() -> str | None:
    found = shutil.which("coqc")
    if found:
        return found
    candidate = _OPAM_BIN / "coqc"
    return str(candidate) if candidate.is_file() else None


_MISSING = _coqc() is None
_REQUIRED = os.environ.get("LIBERTAD_REQUIRE_COQ", "") not in ("", "0", "false")

if _MISSING and _REQUIRED:
    pytestmark = []  # nothing skipped: the missing toolchain IS the failure

    def test_toolchain_is_present_because_it_was_required():
        pytest.fail(
            "LIBERTAD_REQUIRE_COQ=1 but native coqc is unavailable, so this guard "
            "would have silently passed without checking anything."
        )
else:
    pytestmark = pytest.mark.skipif(
        _MISSING,
        reason="native coqc not available; set LIBERTAD_REQUIRE_COQ=1 to make this a failure",
    )


def _project_names() -> list[str]:
    names: set[str] = set()
    for path in sorted(THEORIES.glob("*.v")):
        names.update(_DECL.findall(path.read_text(encoding="utf-8")))
    return sorted(names)


def _acknowledged() -> set[str]:
    if not REGISTRY.is_file():
        return set()
    return {
        line.strip()
        for line in REGISTRY.read_text(encoding="utf-8").splitlines()
        if line.strip() and not line.lstrip().startswith("#")
    }


def _stdlib_collisions(names: list[str]) -> set[str]:
    """Ask Coq which of these names already exist with only the stdlib loaded."""
    with tempfile.TemporaryDirectory() as tmp:
        probe = Path(tmp) / "collide.v"
        probe.write_text(
            _STDLIB_IMPORTS + "".join(f"Locate {n}.\n" for n in names),
            encoding="utf-8",
        )
        env = dict(os.environ)
        env["PATH"] = f"{_OPAM_BIN}{os.pathsep}{env.get('PATH', '')}"
        result = subprocess.run(
            [_coqc(), "-q", str(probe)],
            capture_output=True,
            text=True,
            timeout=900,
            env=env,
            cwd=tmp,
        )
    output = result.stdout + result.stderr
    # `Locate` prints "No object of basename X" for a free name, and a
    # Constant/Inductive/Notation line for one that already resolves.
    return {
        n
        for n in names
        if re.search(
            rf"^(?:Constant|Inductive|Notation)\s+\S*\b{re.escape(n)}\b", output, re.M
        )
    }


def test_no_unacknowledged_stdlib_name_collisions():
    names = _project_names()
    assert names, "found no project identifiers; did the declaration regex break?"

    collisions = _stdlib_collisions(names)
    acknowledged = _acknowledged()

    new = sorted(collisions - acknowledged)
    assert not new, (
        f"{len(new)} project identifier(s) collide with the Coq standard library and "
        f"are NOT acknowledged in {REGISTRY.relative_to(ROOT)}:\n  "
        + "\n  ".join(new)
        + "\n\nThis is the hazard that produced a different mathematical object under "
        "check.sh than under coqc (`disc`, 2026-09-05). That one was caught only "
        "because the types differed; a signature that matches would compile clean and "
        "silently prove something else. Either rename the identifier, or acknowledge "
        "it in the registry AND ensure every file using it imports the defining "
        "module AFTER `Reals` so the project definition shadows."
    )


def test_registry_has_no_stale_entries():
    """A registry of names that no longer collide is a list nobody is reading."""
    names = _project_names()
    collisions = _stdlib_collisions(names)
    stale = sorted(_acknowledged() - collisions)
    assert not stale, (
        f"{len(stale)} name(s) acknowledged in {REGISTRY.relative_to(ROOT)} no longer "
        f"collide with the standard library (renamed, or removed from the project). "
        f"Delete them so the registry stays a live list rather than folklore:\n  "
        + "\n  ".join(stale)
    )
