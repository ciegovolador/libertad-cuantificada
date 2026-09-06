"""Mutation test: every guard in `test_guards_are_healthy.py` must FAIL when the
defect it exists to catch is actually present.

WHY THIS EXISTS (added 2026-09-05). All day the phrase "verified non-vacuous"
appeared in commit messages and docstrings -- and it was true only because a
human injected each defect by hand, once, and never again. That is a claim in
prose, and prose is exactly the category of assurance this project spent the day
discovering it cannot trust:

  * a meta-guard whose `except Exception` let pytest's `Skipped` escape, so it
    silently SKIPPED instead of running, and reported "3 passed, 1 skipped";
  * a §6.4 count that went stale *while the anti-staleness guard was being
    written*;
  * an axiom-count check that passed when "contiene" was reworded to "incluye",
    because a regex miss did `return` instead of failing;
  * an axiom scan defeated by two spaces of indentation.

Each of those was a guard that PASSED while checking nothing. So the guards get
the same treatment they impose on everything else: mutate, and demand red.

Method: build a tiny synthetic tree in `tmp_path`, point the guard module's
module-level paths at it, and check that (a) the healthy tree is green and
(b) each single mutation turns exactly the corresponding guard red. Nothing
touches the real repository, so a crashed run cannot leave it damaged -- which
matters, because the hand-injection method used earlier mutated real files and
relied on the process surviving to restore them.
"""

import importlib.util
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parent.parent
GUARDS = ROOT / "tests" / "test_guards_are_healthy.py"


def _load_guards():
    spec = importlib.util.spec_from_file_location("_guards_under_test", GUARDS)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


@pytest.fixture
def tree(tmp_path, monkeypatch):
    """A minimal healthy repo: two theories (one carrying an Axiom), a
    _CoqProject, a coverage table, a paper with matching counts."""
    coq = tmp_path / "coq"
    theories = coq / "theories"
    native = coq / "theories_native"
    tests_dir = tmp_path / "tests"
    manuscript = tmp_path / "manuscript"
    for d in (theories, native, tests_dir, manuscript):
        d.mkdir(parents=True)

    (theories / "Plain.v").write_text("Lemma triv : True.\nProof. exact I. Qed.\n")
    (theories / "WithAxiom.v").write_text("Axiom assumed_fact : True.\n")
    (native / "Native.v").write_text("Lemma n : True.\nProof. exact I. Qed.\n")
    (tests_dir / "test_ok.py").write_text("def test_ok():\n    assert True\n")

    coqproject = coq / "_CoqProject"
    coqproject.write_text(
        "-Q theories Libertad\n-theories/Plain.v\n-theories/WithAxiom.v\n"
    )

    summary = coq / "TEST_SUMMARY.md"
    summary.write_text(
        "| File | Compiles | Admits | Content |\n|---|---|---|---|\n"
        "| `Plain.v` | OK | 0 | a trivial lemma |\n"
        "| `WithAxiom.v` | OK | 0 | carries an `Axiom` named assumed_fact |\n"
    )

    def _lines(d):
        return sum(len(p.read_text().splitlines()) for p in sorted(d.glob("*.v")))

    paper = manuscript / "paper.md"
    paper.write_text(
        f"Verificación formal en Coq (WASM): 2 teorías, {_lines(theories)} líneas, 0 "
        f"`Admitted`. Aparte, un segundo bloque en mathcomp nativo (1 teorías, "
        f"{_lines(native)} líneas, ...). Además el bundle contiene **un** `Axiom` con "
        f"contenido.\n"
    )

    guards = _load_guards()
    for name, value in {
        "ROOT": tmp_path,
        "COQ_DIR": coq,
        "THEORIES": theories,
        "THEORIES_NATIVE": native,
        "COQPROJECT": coqproject,
        "TEST_SUMMARY": summary,
        "TESTS_DIR": tests_dir,
        "PAPER": paper,
    }.items():
        monkeypatch.setattr(guards, name, value)
    return guards, {
        "coqproject": coqproject,
        "summary": summary,
        "paper": paper,
        "theories": theories,
        "tests_dir": tests_dir,
    }


ALL_GUARDS = [
    "test_every_theory_is_registered_in_coqproject",
    "test_coqproject_has_no_phantom_entries",
    "test_every_theory_is_documented_in_test_summary",
    "test_every_test_module_is_importable",
    "test_paper_coq_counts_match_the_tree",
    "test_paper_admitted_claim_is_true",
    "test_paper_axiom_count_matches_the_tree",
    "test_axiom_bearing_files_disclose_it_in_test_summary",
]


def test_healthy_tree_passes_every_guard(tree):
    """Baseline. Without this, a guard that always fails would look non-vacuous."""
    guards, _ = tree
    for name in ALL_GUARDS:
        getattr(guards, name)()


# (mutation description, guard it must break, mutator)
MUTATIONS = [
    (
        "a theory exists but is not in _CoqProject",
        "test_every_theory_is_registered_in_coqproject",
        lambda f: f["coqproject"].write_text(
            "-Q theories Libertad\n-theories/Plain.v\n"
        ),
    ),
    (
        "_CoqProject names a file that does not exist",
        "test_coqproject_has_no_phantom_entries",
        lambda f: f["coqproject"].write_text(
            f["coqproject"].read_text() + "-theories/Ghost.v\n"
        ),
    ),
    (
        "a theory has no row in TEST_SUMMARY",
        "test_every_theory_is_documented_in_test_summary",
        lambda f: f["summary"].write_text(
            f["summary"].read_text().replace("`WithAxiom.v`", "`Renamed.v`")
        ),
    ),
    (
        "a test module cannot be imported (aborts collection)",
        "test_every_test_module_is_importable",
        lambda f: (f["tests_dir"] / "test_broken.py").write_text(
            "import a_module_that_does_not_exist_xyz\n"
        ),
    ),
    (
        "the paper's line count drifts from the tree",
        "test_paper_coq_counts_match_the_tree",
        lambda f: f["paper"].write_text(
            f["paper"].read_text().replace("2 teorías", "7 teorías")
        ),
    ),
    (
        "a theory contains Admitted while the paper claims zero",
        "test_paper_admitted_claim_is_true",
        lambda f: (f["theories"] / "Plain.v").write_text(
            "Lemma triv : True.\nProof.\nAdmitted.\n"
        ),
    ),
    (
        "an Axiom is added but the paper's count is not updated",
        "test_paper_axiom_count_matches_the_tree",
        lambda f: (f["theories"] / "Plain.v").write_text(
            "Lemma triv : True.\nProof. exact I. Qed.\n  Axiom sneaky_indented : True.\n"
        ),
    ),
    (
        "the paper's axiom-count sentence is reworded past the pattern",
        "test_paper_axiom_count_matches_the_tree",
        lambda f: f["paper"].write_text(
            f["paper"].read_text().replace("el bundle contiene", "el bundle menciona")
        ),
    ),
    (
        "an axiom-bearing file's row stops disclosing the axiom",
        "test_axiom_bearing_files_disclose_it_in_test_summary",
        lambda f: f["summary"].write_text(
            f["summary"]
            .read_text()
            .replace("carries an `Axiom` named assumed_fact", "some ZKP thing")
        ),
    ),
]


@pytest.mark.parametrize(
    "description,guard_name,mutate",
    MUTATIONS,
    ids=[m[0] for m in MUTATIONS],
)
def test_guard_fails_when_its_defect_is_present(tree, description, guard_name, mutate):
    guards, files = tree
    mutate(files)
    with pytest.raises(AssertionError):
        getattr(guards, guard_name)()


# --- the collision guards get the same treatment ------------------------------
# Extending the mutation approach to the guards that matter, not just the cheap
# ones. The duplicate-name checks are pure Python, so they can be mutated here
# without a Coq toolchain; the resolution check needs coqc and is exercised in
# its own module.

COLLISIONS = ROOT / "tests" / "test_stdlib_name_collisions.py"


def _load_collisions():
    spec = importlib.util.spec_from_file_location("_collisions_under_test", COLLISIONS)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


@pytest.fixture
def dup_tree(tmp_path, monkeypatch):
    """Two modules that both define `shared`, duly acknowledged."""
    theories = tmp_path / "coq" / "theories"
    theories.mkdir(parents=True)
    # The duplicate scan also reads ROOT/coq/theories_native, so ROOT must be
    # redirected too -- otherwise the synthetic tree silently mixes with the real
    # one. Caught by this very test when the scan was widened (2026-09-06).
    (tmp_path / "coq" / "theories_native").mkdir(parents=True)
    (theories / "A.v").write_text("Definition shared : nat := 0.\n")
    (theories / "B.v").write_text("Definition shared : nat := 1.\n")
    registry = tmp_path / "coq" / "known-duplicate-names.txt"
    registry.write_text("# acknowledged\nshared: A, B\n")

    mod = _load_collisions()
    monkeypatch.setattr(mod, "ROOT", tmp_path)
    monkeypatch.setattr(mod, "THEORIES", theories)
    monkeypatch.setattr(mod, "DUPLICATES_REGISTRY", registry)
    return mod, theories, registry


def test_duplicate_guard_is_green_on_an_acknowledged_tree(dup_tree):
    mod, _, _ = dup_tree
    mod.test_no_unacknowledged_duplicate_definitions()
    mod.test_duplicate_registry_has_no_stale_entries()


def test_duplicate_guard_catches_a_brand_new_duplicate(dup_tree):
    mod, theories, _ = dup_tree
    (theories / "C.v").write_text("Definition fresh : nat := 0.\n")
    (theories / "D.v").write_text("Definition fresh : nat := 1.\n")
    with pytest.raises(AssertionError):
        mod.test_no_unacknowledged_duplicate_definitions()


def test_duplicate_guard_catches_a_new_owner_of_a_known_name(dup_tree):
    """The case that slipped through on the first attempt: the NAME was already
    acknowledged, so a third module defining it passed in silence."""
    mod, theories, _ = dup_tree
    (theories / "C.v").write_text("Definition shared : nat := 2.\n")
    with pytest.raises(AssertionError):
        mod.test_no_unacknowledged_duplicate_definitions()


def test_duplicate_guard_catches_a_stale_registry_entry(dup_tree):
    mod, _, registry = dup_tree
    registry.write_text(registry.read_text() + "gone_away: A, B\n")
    with pytest.raises(AssertionError):
        mod.test_duplicate_registry_has_no_stale_entries()


def test_registries_fail_closed_when_deleted(dup_tree):
    """A missing registry must not leave its guard with nothing to check."""
    mod, _, registry = dup_tree
    registry.unlink()
    with pytest.raises(AssertionError):
        mod.test_no_unacknowledged_duplicate_definitions()
