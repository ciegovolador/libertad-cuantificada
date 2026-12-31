"""The guards must themselves be guarded.

WHY THIS EXISTS (added 2026-09-05). Three separate defects were found in one
day, and none of them was in the mathematics -- all three were in the machinery
that is supposed to *catch* defects:

  1. `pytest tests/` aborted during COLLECTION on an unguarded `import torch`,
     so no test in the project ran at all under the normal invocation --
     including the Coq drift guard and the weight-family guard. Silent: the
     command exits, prints an error, and a reader skims past it.

  2. `test_coq_check.py` reported 38 spurious failures under full-suite
     contention, which trains a reader to ignore a red Coq check -- the only
     proof-regression detector the project has.

  3. 47 of 143 theory files were not self-contained, and `check.sh` is
     structurally incapable of noticing (it inlines dependency source).

The shared root cause is bookkeeping between the work and the things that check
the work. This module closes the three bookkeeping holes that recur:

  * a `.v` file that exists but is registered nowhere is checked by nothing --
    the project's own notes record rediscovering this failure mode three times
    (`SatiatedDelayLyapunovK2.v` sat unregistered while being cited in the
    verification table);
  * a `.v` file absent from `TEST_SUMMARY.md` is undocumented coverage -- 19
    such files were found on 2026-09-05;
  * a test module that cannot be imported takes the whole suite down with it.

These are cheap checks. That is the point: the expensive guards
(`test_coq_check.py`, `test_coq_native_build.py`) are worthless if a trivial
bookkeeping slip means they never execute or never see a file.
"""

import importlib.util
import re
import sys
from pathlib import Path

import pytest
from _pytest.outcomes import Skipped as _Skipped

ROOT = Path(__file__).resolve().parent.parent
COQ_DIR = ROOT / "coq"
THEORIES = COQ_DIR / "theories"
COQPROJECT = COQ_DIR / "_CoqProject"
TEST_SUMMARY = COQ_DIR / "TEST_SUMMARY.md"
TESTS_DIR = ROOT / "tests"


def _theory_files() -> set[str]:
    return {p.name for p in THEORIES.glob("*.v")}


def _registered() -> set[str]:
    lines = COQPROJECT.read_text(encoding="utf-8").splitlines()
    return {line[len("-theories/") :].strip() for line in lines if line.startswith("-theories/")}


def test_every_theory_is_registered_in_coqproject():
    """A theory absent from _CoqProject is checked by nothing at all."""
    on_disk, registered = _theory_files(), _registered()
    missing = sorted(on_disk - registered)
    assert not missing, (
        f"{len(missing)} theory file(s) exist but are NOT in coq/_CoqProject, so no "
        f"checker sees them (this project has rediscovered this failure mode three "
        f"times):\n  " + "\n  ".join(missing)
    )


def test_coqproject_has_no_phantom_entries():
    """A _CoqProject entry with no file makes every ordered build fail."""
    on_disk, registered = _theory_files(), _registered()
    phantom = sorted(registered - on_disk)
    assert not phantom, (
        f"{len(phantom)} entr(ies) in coq/_CoqProject have no corresponding file:\n  "
        + "\n  ".join(phantom)
    )


def _documented_files() -> set[str]:
    """Filenames that OWN a row, not filenames merely mentioned somewhere.

    A substring search over the whole file passes a theory whose name appears
    only inside ANOTHER file's prose cell. That is not documentation, and it was
    live: `HopfieldResidualInstability.v` and `PopoviciuVarianceBound.v` had no
    row of their own and the guard reported green, while the former backs an
    `⊢` mark in the paper. Same defect this module's own axiom-disclosure guard
    was already fixed for -- one twin repaired, the other left alone.
    """
    out = set()
    for line in TEST_SUMMARY.read_text(encoding="utf-8").splitlines():
        stripped = line.strip()
        if stripped.startswith("| `") and stripped.count("`") >= 2:
            out.add(stripped.split("`")[1])
    return out


def test_every_native_theory_is_registered():
    """The mathcomp block needs the same bookkeeping guard as the WASM one.

    `_CoqProject.native` is what makes `test_every_native_theory_compiles` see a
    file. A native theory missing from it is compiled by nothing -- which is the
    state the whole directory was in until 2026-09-06.
    """
    native_dir = COQ_DIR / "theories_native"
    project = COQ_DIR / "_CoqProject.native"
    on_disk = {p.name for p in native_dir.glob("*.v")}
    registered = {
        line[len("-theories_native/") :].strip()
        for line in project.read_text(encoding="utf-8").splitlines()
        if line.startswith("-theories_native/")
    }
    missing, phantom = sorted(on_disk - registered), sorted(registered - on_disk)
    assert not missing, (
        f"{len(missing)} native theory file(s) are NOT in coq/_CoqProject.native, so no "
        f"compiler sees them:\n  " + "\n  ".join(missing)
    )
    assert not phantom, (
        f"{len(phantom)} entr(ies) in coq/_CoqProject.native have no file:\n  "
        + "\n  ".join(phantom)
    )


def test_every_theory_is_documented_in_test_summary():
    """TEST_SUMMARY.md calls itself a per-file coverage report; hold it to that."""
    undocumented = sorted(_theory_files() - _documented_files())
    assert not undocumented, (
        f"{len(undocumented)} theory file(s) have no row in coq/TEST_SUMMARY.md, which "
        f"presents itself as a per-file coverage report:\n  " + "\n  ".join(undocumented)
    )


def test_every_test_module_is_importable():
    """An unimportable test module aborts COLLECTION and silences the whole suite.

    Import each test module in isolation. A module that legitimately needs an
    absent heavy dependency must guard it (`pytest.importorskip`), which makes
    it importable and therefore invisible to this check -- that is the correct
    way to depend on something optional.
    """
    broken = []
    for path in sorted(TESTS_DIR.glob("test_*.py")):
        if path.name == Path(__file__).name:
            continue
        spec = importlib.util.spec_from_file_location(f"_probe_{path.stem}", path)
        module = importlib.util.module_from_spec(spec)
        try:
            spec.loader.exec_module(module)
        except _Skipped:
            # `pytest.importorskip` raises Skipped, which derives from
            # BaseException -- so a bare `except Exception` would let it escape
            # and silently SKIP this guard instead of running it. A guarded
            # optional dependency is the correct pattern, so this is a pass.
            continue
        except BaseException as exc:  # noqa: BLE001 - anything here aborts collection
            broken.append(f"{path.name}: {type(exc).__name__}: {exc}")
    assert not broken, (
        f"{len(broken)} test module(s) fail to import. Pytest aborts COLLECTION on "
        f"these, so the ENTIRE suite silently stops running -- guard optional heavy "
        f"dependencies with `pytest.importorskip(...)` instead:\n  " + "\n  ".join(broken)
    )


# --- the counts in §6.4 must be DERIVED, not hand-maintained ------------------
# On 2026-09-05 these were edited by hand six times in one session, and the
# axiom count was written wrong and corrected the same day. Prose counters drift
# by construction; the only durable fix is to check them against the tree.

PAPER = ROOT / "manuscript" / "paper.md"
THEORIES_NATIVE = COQ_DIR / "theories_native"
_SPANISH_NUMBER = {0: "cero", 1: "un", 2: "dos", 3: "tres", 4: "cuatro", 5: "cinco"}


def _visible(text: str) -> str:
    import sys as _sys

    # the repository's analysis/, not ROOT's: the non-vacuity tests point ROOT at a small temp tree with no
    # counts.py, and the import only worked when an earlier test had already loaded the module (2026-11-13)
    _sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "analysis"))
    import counts

    return counts.strip(text)


def _count_lines(directory: Path) -> int:
    return sum(
        len(p.read_text(encoding="utf-8").splitlines()) for p in sorted(directory.glob("*.v"))
    )


def _real_admitted() -> list[str]:
    import re as _re

    out = []
    for d in (THEORIES, THEORIES_NATIVE):
        for p in sorted(d.glob("*.v")):
            if _re.search(r"^\s*Admitted\.", p.read_text(encoding="utf-8"), _re.M):
                out.append(p.name)
    return out


def _real_axioms() -> list[str]:
    import re as _re

    out = []
    for d in (THEORIES, THEORIES_NATIVE):
        for p in sorted(d.glob("*.v")):
            # Anchored `^Axiom` was defeated by two spaces of indentation
            # (demonstrated 2026-09-05). Also catch attributes, plural vernacs,
            # and the other ways to assert something without proving it.
            text = p.read_text(encoding="utf-8")
            for m in _re.finditer(
                r"^[ \t]*(?:#\[[^\]]*\]\s*)?"
                r"(?:Axiom|Axioms|Conjecture|Parameter|Parameters)\s+(\w+)",
                text,
                _re.M,
            ):
                out.append(f"{p.name}:{m.group(1)}")
            # `Hypothesis` / `Variable` / `Context` at section depth 0 is an axiom
            # under another name -- and that is not hypothetical: `opial_convergence`
            # WAS written as a top-level `Hypothesis` and was found by hand, not by
            # this census. Rocq 9.1.1 makes it a hard error, but CI runs Coq 8.19
            # where it is only a warning, so the verdict would depend on which
            # machine ran it. Count section depth so the (legitimate, ubiquitous)
            # in-section declarations are not flagged.
            depth = 0
            for line in text.splitlines():
                stripped = line.strip()
                if _re.match(r"^(Section|Module)\s+\w+", stripped):
                    depth += 1
                elif _re.match(r"^End\s+\w+\s*\.", stripped):
                    depth = max(0, depth - 1)
                elif depth == 0:
                    m = _re.match(
                        r"^(?:#\[[^\]]*\]\s*)?"
                        r"(?:Hypothesis|Hypotheses|Variable|Variables|Context)\s+(\w+)",
                        stripped,
                    )
                    if m:
                        out.append(f"{p.name}:{m.group(1)} (top-level declaration)")
    return out


def test_paper_coq_counts_match_the_tree():
    import re as _re

    paper = _visible(PAPER.read_text(encoding="utf-8"))

    m = _re.search(r"Coq \(WASM\):\s*(\d+)\s*teorías,\s*([\d]+)\s*líneas", paper)
    assert m, "§6.4's WASM count sentence not found; did its wording change?"
    said_files, said_lines = int(m.group(1)), int(m.group(2))
    real_files, real_lines = len(list(THEORIES.glob("*.v"))), _count_lines(THEORIES)
    assert (said_files, said_lines) == (real_files, real_lines), (
        f"§6.4 says {said_files} teorías / {said_lines} líneas (WASM); the tree has "
        f"{real_files} / {real_lines}."
    )

    n = _re.search(r"mathcomp nativo \((\d+)\s*teorías,\s*([\d]+)\s*líneas", paper)
    assert n, "could not locate §6.4's native-block count sentence; fix the pattern."
    if THEORIES_NATIVE.is_dir():
        real_n, real_nl = (
            len(list(THEORIES_NATIVE.glob("*.v"))),
            _count_lines(THEORIES_NATIVE),
        )
        assert (int(n.group(1)), int(n.group(2))) == (real_n, real_nl), (
            f"§6.4 says {n.group(1)} teorías / {n.group(2)} líneas (nativo); the tree "
            f"has {real_n} / {real_nl}."
        )


def test_paper_admitted_claim_is_true():
    """Same shape as the axiom-count guard: an unparseable claim is a BROKEN
    guard, not a satisfied one.

    The previous version was `if "0 \u0060Admitted\u0060" in paper: assert ...`, so any
    reword ("cero `Admitted`") or a rewrap that indents the continuation line
    silenced it completely -- with a real `Admitted.` in the tree it passed.
    That is exactly the failure the axiom-count guard below was fixed for on
    2026-09-05; the lesson was applied there and not here.
    """
    import re as _re

    paper = PAPER.read_text(encoding="utf-8")
    m = _re.search(r"(0|cero)\s*`Admitted`", paper)
    assert m, (
        "could not locate the paper's `Admitted` claim. If the wording changed, update "
        "this pattern -- do NOT let the check vanish silently."
    )
    admitted = _real_admitted()
    assert not admitted, (
        "the paper claims 0 `Admitted`, but these files contain one:\n  " + "\n  ".join(admitted)
    )


def test_paper_axiom_count_matches_the_tree():
    """§6.4 names how many substantive `Axiom`s the bundle carries. Hold it."""
    import re as _re

    paper = PAPER.read_text(encoding="utf-8")
    # A guard that returns when its pattern misses is a guard that disappears
    # the moment someone rewords the prose -- demonstrated 2026-09-05 by
    # changing "contiene" to "incluye" and watching this test pass. Fail loudly
    # instead: an unparseable claim is a broken guard, not a satisfied one.
    m = _re.search(
        r"[Ee]l bundle (?:contiene|incluye|tiene) \*\*(\w+)\*\*", paper
    )  # sentence-initial too (2026-11-13)
    assert m, (
        "could not locate §6.4's axiom-count sentence. If the wording changed, update "
        "this pattern -- do NOT let the check vanish silently, which is exactly how "
        "the count went stale before."
    )
    said = m.group(1)
    axioms = _real_axioms()
    expected = _SPANISH_NUMBER.get(len(axioms), str(len(axioms)))
    assert said == expected, (
        f"§6.4 says the bundle contains «{said}» Axiom(s); the tree has "
        f"{len(axioms)} ({expected}):\n  " + "\n  ".join(axioms)
    )


def test_axiom_bearing_files_disclose_it_in_test_summary():
    """A file carrying an `Axiom` must say so in its coverage row.

    The length of a row is not the point -- some files genuinely need one line.
    What matters is that a row never CONCEALS a material fact.
    `ZeroKnowledgeProofSystem.v`'s row read "Abstract ZKP proof system +
    instance": it passed a presence check while hiding the only substantive
    axiom in the tree. This checks the thing that actually went wrong.
    """
    summary = TEST_SUMMARY.read_text(encoding="utf-8")
    undisclosed = []
    for entry in _real_axioms():
        fname, axiom = entry.split(":", 1)
        row = next(
            (ln for ln in summary.splitlines() if ln.strip().startswith(f"| `{fname}`")),
            None,
        )
        if row is None:
            undisclosed.append(f"{fname} (no row at all; carries `{axiom}`)")
            continue
        # Search the CONTENT cell only. Searching the whole row let the FILENAME
        # satisfy the check -- a file called `WithAxiom.v` "disclosed" an axiom
        # by being named that. Found by tests/test_guards_are_nonvacuous.py,
        # after this guard had already been "verified by hand".
        cells = [c.strip() for c in row.strip().strip("|").split("|")]
        content = cells[-1] if cells else ""
        if "Axiom" not in content and axiom not in content:
            undisclosed.append(f"{fname} (row never mentions the `{axiom}` axiom)")
    assert not undisclosed, (
        f"{len(undisclosed)} file(s) declare an `Axiom` that their coq/TEST_SUMMARY.md "
        f'row does not disclose. "0 Admitted" is not the measure of trust; an '
        f"undisclosed axiom is:\n  " + "\n  ".join(undisclosed)
    )


_LIBRARY_AXIOM_IMPORT = re.compile(
    r"^\s*(?:From\s+\S+\s+)?Require\s+(?:Import\s+|Export\s+)?[^\n]*?\b"
    # 2026-11-06: `Classical` (excluded middle, `classic`) was missing; ten WASM files import it
    r"(ClassicalChoice|ChoiceFacts|ClassicalEpsilon|IndefiniteDescription|ClassicalDescription|"
    r"ClassicalUniqueChoice|RelationalChoice|Classical_Prop|Classical)\b",
    re.M,
)


def _library_axiom_imports() -> list[tuple[str, str]]:
    out = []
    for f in sorted((ROOT / "coq" / "theories").glob("*.v")) + sorted(
        (ROOT / "coq" / "theories_native").glob("*.v")
    ):
        for m in _LIBRARY_AXIOM_IMPORT.finditer(f.read_text(encoding="utf-8")):
            out.append((f.name, m.group(1)))
    return out


def test_library_axiom_imports_are_disclosed():
    """A stdlib axiom beyond those Coq.Reals already uses (choice, description) must be
    named in the file's TEST_SUMMARY row and in §6.4. Added 2026-10-25 with the first
    such import (ClassicalChoice, for the existence half of Proposición 23(vi)): until
    then «axiomas sólo del stdlib» was a sentence no test checked."""
    summary = TEST_SUMMARY.read_text(encoding="utf-8")
    paper = (ROOT / "manuscript" / "paper.md").read_text(encoding="utf-8")
    problems = []
    for fname, module in _library_axiom_imports():
        row = next(
            (ln for ln in summary.splitlines() if ln.strip().startswith(f"| `{fname}`")), None
        )
        content = [c.strip() for c in row.strip().strip("|").split("|")][-1] if row else ""
        if module not in content:
            problems.append(f"{fname}: imports {module}, its TEST_SUMMARY row does not say so")
        if module not in paper:
            problems.append(f"{fname}: imports {module}, §6.4 never names it")
    assert not problems, "\n".join(problems)


def test_library_axiom_detector_is_not_vacuous():
    sample = "Require Import Reals Lra.\nRequire Import Coq.Logic.ClassicalChoice Classical.\n"
    assert [m.group(1) for m in _LIBRARY_AXIOM_IMPORT.finditer(sample)] == ["ClassicalChoice"]
    assert not list(_LIBRARY_AXIOM_IMPORT.finditer("(* ClassicalChoice is not imported here *)\n"))


@pytest.mark.after_build
def test_service_worker_is_current_with_the_assets_it_caches():
    """`artifacts/web/sw.js` must match what `analysis/build_sw.py` would emit.

    WHY THIS EXISTS. The SW caches static assets cache-first, and its cache
    name is keyed by SW_VERSION. A hand-maintained literal version (the old
    `SW_VERSION = 4`) could not detect that TourEngine.js or site.css changed:
    the SW kept serving the stale cached copy to returning visitors even while
    the server had the fixed files. Found live on 2026-09-07: a fresh
    TourEngine.js on disk, but the browser ran the old one. The service worker
    is a *regenerated artifact* (gitignored, deployed by `publish_web.py`), and
    like every regenerated artifact it must be derivable from source: this
    guard runs `build_sw.py` and fails when the emitted SW differs from what
    was already on disk, no matter how long ago someone edited a cached asset.
    """
    sys.path.insert(0, str(ROOT / "analysis"))
    try:
        import build_sw
    except ImportError:  # pragma: no cover
        pytest.skip("analysis/build_sw.py not importable")
    finally:
        sys.path.pop(0)

    # Capture what is on disk BEFORE regenerating, then compare the regenerated
    # output against it. (Comparing after build_sw.build() writes would compare
    # the file to itself — vacuous, and caught exactly this way on 2026-09-07.)
    on_disk = build_sw.OUT.read_text(encoding="utf-8")
    build_sw.build()
    regenerated = build_sw.OUT.read_text(encoding="utf-8")
    assert on_disk == regenerated, (
        "artifacts/web/sw.js is stale. Run `python analysis/build_sw.py` (or "
        "`build_all.sh`), so SW_VERSION tracks the content of the cached "
        "assets. A stale SW serves the previous TourEngine.js / site.css to "
        "returning visitors while the server holds the fixed files."
    )


def test_paper_coq_preamble_side_counts_match_the_tree():
    """§6.4's preamble carries more counts than theories/lines, and they rot too.

    2026-09-19: an independent review found "82 archivos que importan hechos externos
    como Hypothesis explícita" against 92 in the tree, and no guard produced either
    number. The Axiom count was right but equally unguarded. Both are cheap to pin, and
    the failure mode -- a number nobody recomputes -- is the one this file exists for.
    """
    import re
    from pathlib import Path

    root = Path(__file__).resolve().parent.parent
    theories = sorted((root / "coq" / "theories").glob("*.v"))
    text = _visible((root / "manuscript" / "paper.md").read_text(encoding="utf-8"))

    with_hypothesis = sum(
        1 for f in theories if re.search(r"^Hypothesis ", f.read_text(encoding="utf-8"), re.M)
    )
    m = re.search(r"Más \*\*(\d+) archivos\*\* que declaran premisas como `Hypothesis`", text)
    assert m, "§6.4 no longer states the Hypothesis-declaring file count in the guarded form"
    assert int(m.group(1)) == with_hypothesis, (
        f"§6.4 says {m.group(1)} files declare premises as Hypothesis; "
        f"the tree has {with_hypothesis}"
    )

    axioms = [
        (f.name, line)
        for f in theories
        for line in f.read_text(encoding="utf-8").splitlines()
        # `#[local] Axiom` too: Opial was written that way in BaillonHaddadSatiatedConvergence.v
        # until 2026-10-29, and a bare `^Axiom ` regex would miss the next scoped one
        if re.match(r"^(#\[local\]\s*)?Axiom ", line)
    ]
    # 2 -> 1 on 2026-10-29: Opial left the bundle when Observación 11's convergence was
    # proved without it (Observacion11FixedPointExists.v). Only non_identifiability remains.
    assert len(axioms) == 1, f"expected exactly one content Axiom, found {len(axioms)}: {axioms}"


_BUILTIN_MARKS = {"parametrize", "skip", "skipif", "xfail", "usefixtures", "filterwarnings"}


def test_every_marker_used_is_registered():
    """A custom mark used in tests/ must be in analysis/pyproject.toml's `markers`.

    An unregistered mark is only a warning, and CI splits the suite with `-m after_build` /
    `-m "not after_build"`: a typo'd or unregistered mark moves a test to the wrong job, or to
    none, without failing anything. From the repository root the pyproject is not read at all;
    `tests/conftest.py` registers its list there (2026-11-06, 32 unknown-mark warnings in the
    authoritative run).
    """
    sys.path.insert(0, str(TESTS_DIR))
    from conftest import registered_markers

    registered = {line.split(":", 1)[0].strip() for line in registered_markers()}
    assert registered, (
        "no markers parsed from analysis/pyproject.toml: the parser in conftest broke"
    )
    used = set()
    for path in TESTS_DIR.glob("*.py"):
        used |= set(re.findall(r"pytest\.mark\.([a-z_]+)", path.read_text(encoding="utf-8")))
    missing = sorted(used - _BUILTIN_MARKS - registered)
    assert not missing, (
        f"marks used in tests/ but not registered in analysis/pyproject.toml: {missing}"
    )


def test_every_registered_theory_is_tracked_by_git():
    """A theory in _CoqProject that git does not track passes here and fails from a clean clone
    (2026-11-26: twelve registered theories, three artifacts and two tests the suite reads were
    untracked; a reader starts from a clone). Staging is enough; committing is the author's call."""
    import subprocess

    try:
        tracked = set(
            subprocess.run(
                ["git", "ls-files", "coq"], cwd=ROOT, capture_output=True, text=True, check=True
            ).stdout.split()
        )
    except (subprocess.CalledProcessError, FileNotFoundError):
        return  # not a git checkout: nothing to compare
    missing = []
    for proj, prefix in (
        ("_CoqProject", "-theories/"),
        ("_CoqProject.native", "-theories_native/"),
    ):
        path = ROOT / "coq" / proj
        if not path.is_file():
            continue
        for line in path.read_text(encoding="utf-8").splitlines():
            if line.startswith(prefix) and f"coq/{line[1:].strip()}" not in tracked:
                missing.append(line[1:].strip())
    assert not missing, f"registered but untracked (git add them): {missing}"
