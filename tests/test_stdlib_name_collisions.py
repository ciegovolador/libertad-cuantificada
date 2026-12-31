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

# Was Definition|Lemma|Theorem|Corollary|Fixpoint|Record|Inductive, which left
# Notation/Class/Instance/Ltac/Let invisible to the collision scan -- and a
# NOTATION collision is among the nastiest, since it changes parsing silently.
_DECL = re.compile(
    r"^(?:Definition|Lemma|Theorem|Corollary|Fixpoint|Record|Inductive"
    r"|Class|Instance|Ltac|Let)"
    r"\s+([A-Za-z_][A-Za-z0-9_']*)",
    re.M,
)

DUPLICATES_REGISTRY = ROOT / "coq" / "known-duplicate-names.txt"

# A registry file that vanishes must not take its guard down with it. Deleting
# `known-stdlib-collisions.txt` used to leave the resolution check with an empty
# tracked list -- i.e. passing while checking nothing. Both registries are now
# required to exist.
# Was Definition|Fixpoint|Record|Inductive, which left 85 duplicated
# Lemma/Theorem names completely unguarded -- in the same commit that broadened
# the OTHER scanner. Two scanners that disagree is how a gap hides.
# 2026-11-06: Axiom (and the other assumption and theorem keywords) were missing too.
# `non_identifiability` is a Theorem in Pursuit.v and an Axiom in ZeroKnowledgeProofSystem.v,
# so a file importing both could silently prove from the axiom. The committee read found it.
_TOPLEVEL = re.compile(
    r"^(?:Definition|Fixpoint|Record|Inductive|Lemma|Theorem|Corollary"
    r"|Axiom|Parameter|Conjecture|Proposition|Fact|Remark|Example)"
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


def _project_names() -> list[str]:
    names: set[str] = set()
    for path in sorted(THEORIES.glob("*.v")):
        names.update(_DECL.findall(path.read_text(encoding="utf-8")))
    return sorted(names)


def _read_registry_lines(path: Path) -> list[str]:
    assert path.is_file(), (
        f"{path.name} is missing. It is not optional: without it the collision guards "
        f"have nothing to track and would pass while checking nothing."
    )
    return [
        line.strip()
        for line in path.read_text(encoding="utf-8").splitlines()
        if line.strip() and not line.lstrip().startswith("#")
    ]


def _read_registry(path: Path) -> set[str]:
    assert path.is_file(), (
        f"{path.name} is missing. It is not optional: without it the collision guards "
        f"have nothing to track and would pass while checking nothing."
    )
    return {
        line.strip()
        for line in path.read_text(encoding="utf-8").splitlines()
        if line.strip() and not line.lstrip().startswith("#")
    }


def _acknowledged() -> set[str]:
    assert REGISTRY.is_file(), (
        f"{REGISTRY.name} is missing; the guard would pass vacuously without it."
    )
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
        if re.search(rf"^(?:Constant|Inductive|Notation)\s+\S*\b{re.escape(n)}\b", output, re.M)
    }


def test_no_unacknowledged_stdlib_name_collisions():
    _require_toolchain()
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
    _require_toolchain()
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


# --- and the hazard the registry alone cannot close --------------------------
# Acknowledging a collision keeps it visible; it does not stop a file from
# silently picking the WRONG one. For names long enough to be real identifiers
# (rather than proof-local binders like V or F), we can settle it exactly: ask
# Coq what the name resolves to in that file's own environment, and demand the
# project's definition. That closes the type-compatible case -- the one that
# compiles clean under both toolchains and proves something else -- because the
# check looks at resolution, not at whether it typechecks.

_MIN_TRACKED_LEN = 3  # V/F/C1/E1 are overwhelmingly local binders; see docstring


def _strip_comments(text: str) -> str:
    out, depth, i = [], 0, 0
    while i < len(text):
        if text.startswith("(*", i):
            depth += 1
            i += 2
            continue
        if text.startswith("*)", i) and depth:
            depth -= 1
            i += 2
            continue
        if not depth:
            out.append(text[i])
        i += 1
    return "".join(out)


def _resolutions() -> list[tuple[str, str, str]]:
    """(file, name, what it resolves to) for real CODE uses of tracked names."""
    tracked = [n for n in sorted(_acknowledged()) if len(n) >= _MIN_TRACKED_LEN]
    env = dict(os.environ)
    env["PATH"] = f"{_OPAM_BIN}{os.pathsep}{env.get('PATH', '')}"
    coq_dir = ROOT / "coq"
    found: list[tuple[str, str, str]] = []
    for path in sorted(THEORIES.glob("*.v")):
        body = path.read_text(encoding="utf-8")
        code = _strip_comments(body)
        used = [
            n
            for n in tracked
            if re.search(r"(?<![A-Za-z0-9_'])" + re.escape(n) + r"(?![A-Za-z0-9_'])", code)
        ]
        if not used:
            continue
        probe = THEORIES / f"_probe_{path.name}"
        probe.write_text(body + "\n" + "".join(f"Locate {n}.\n" for n in used))
        try:
            result = subprocess.run(
                [
                    _coqc(),
                    "-q",
                    "-Q",
                    "theories",
                    "Libertad",
                    str(probe.relative_to(coq_dir)),
                ],
                capture_output=True,
                text=True,
                timeout=600,
                env=env,
                cwd=coq_dir,
            )
            out = result.stdout + result.stderr
            for name in used:
                m = re.search(
                    rf"^(?:Constant|Inductive|Notation)\s+(\S*\b{re.escape(name)})\b",
                    out,
                    re.M,
                )
                found.append((path.name, name, m.group(1) if m else "UNRESOLVED"))
        finally:
            for junk in THEORIES.glob(f"_probe_{path.stem}.*"):
                junk.unlink()
    return found


def test_colliding_names_resolve_to_the_project_not_the_stdlib():
    _require_toolchain()
    wrong = [
        f"{f}: `{n}` resolves to {r}" for f, n, r in _resolutions() if not r.startswith("Libertad.")
    ]
    assert not wrong, (
        f"{len(wrong)} use(s) of a colliding identifier resolve OUTSIDE the project:\n  "
        + "\n  ".join(wrong)
        + "\n\nThis is the `disc` failure exactly: the file means the project's "
        "definition and gets the standard library's. It was visible in 2026-09-05 only "
        "because the types differed; when they match it compiles clean and proves "
        "something else. Import the defining module AFTER `Reals` so the project "
        "definition shadows."
    )


# --- the OTHER collision: the project against itself -------------------------


def _strip_for_decls(text: str) -> str:
    return _strip_comments(text)


def _duplicate_definitions() -> dict[str, list[str]]:
    """Top-level names this project defines in more than one module."""
    from collections import defaultdict

    # theories_native/ (31 files) sat outside every guard until 2026-09-06. The
    # duplicate scan is pure text, so it covers both trees. The stdlib-collision
    # scan still does not -- but NOT for the reason previously written here
    # ("a mathcomp toolchain this project does not install"): mathcomp IS
    # installed, in the same opam switch `test_coq_native_build.py` already
    # finds. A real gap was being excused by a false premise. Compilation of the
    # native block is now covered by `test_every_native_theory_compiles`; what
    # remains genuinely open here is running `Locate` against a mathcomp-loaded
    # environment, which is a different job from compiling.
    native = ROOT / "coq" / "theories_native"
    sources = sorted(THEORIES.glob("*.v")) + sorted(native.glob("*.v"))
    owner: dict[str, set[str]] = defaultdict(set)
    for path in sources:
        code = _strip_for_decls(path.read_text(encoding="utf-8"))
        for name in _TOPLEVEL.findall(code):
            owner[name].add(path.stem)
    return {n: sorted(v) for n, v in owner.items() if len(v) > 1}


def _acknowledged_duplicates() -> dict[str, list[str]]:
    """name -> acknowledged owner modules (the owners are part of the record)."""
    out: dict[str, list[str]] = {}
    for line in _read_registry_lines(DUPLICATES_REGISTRY):
        name, _, owners = line.partition(":")
        out[name.strip()] = sorted(o.strip() for o in owners.split(",") if o.strip())
    return out


def test_no_unacknowledged_duplicate_definitions():
    """`C1` is 0 in one module, 1 in another and -1 in a third.

    A file importing two definers silently gets whichever was imported last.
    Same shape as the `disc` incident, except the wrong definition comes from
    INSIDE the project -- so the stdlib registry cannot see it, and native coqc
    stays quiet whenever the types happen to agree.
    """
    dupes = _duplicate_definitions()
    acknowledged = _acknowledged_duplicates()
    problems = []
    for name, owners in sorted(dupes.items()):
        if name not in acknowledged:
            problems.append(f"NEW duplicate {name}: {', '.join(owners)}")
        elif owners != acknowledged[name]:
            gained = sorted(set(owners) - set(acknowledged[name]))
            if gained:
                problems.append(
                    f"{name} gained definer(s) {', '.join(gained)} "
                    f"(acknowledged: {', '.join(acknowledged[name])})"
                )
            # Losing a definer is drift too: the registry would keep naming a module that
            # no longer defines the name (found 2026-10-25, when renaming
            # FluctuationDissipationGeneralDirection's helpers left five stale owners).
            lost = sorted(set(acknowledged[name]) - set(owners))
            if lost:
                problems.append(
                    f"{name} lost definer(s) {', '.join(lost)}: remove them from the registry"
                )
    assert not problems, (
        f"{len(problems)} duplicate-definition change(s) not acknowledged in "
        f"{DUPLICATES_REGISTRY.name}:\n  "
        + "\n  ".join(problems)
        + "\n\nRename it (right answer whenever the two meanings differ -- see C1), or "
        "acknowledge it after checking that no single file imports two definers."
    )


def test_duplicate_registry_has_no_stale_entries():
    dupes = _duplicate_definitions()
    stale = sorted(set(_acknowledged_duplicates()) - set(dupes))
    assert not stale, (
        f"{len(stale)} name(s) in {DUPLICATES_REGISTRY.name} no longer duplicate. "
        f"Remove them so the registry stays live rather than folklore:\n  " + "\n  ".join(stale)
    )
