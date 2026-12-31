"""The devcontainer installs the Coq toolchain that coq/README.md documents.

On 2026-10-16 an audit found `.devcontainer/devcontainer.json` still on Coq 8.17 with
Coquelicot and a `dune build` nobody had run, while coq/README.md and the native guard use
Rocq 9.1.1 + MathComp 2.6.0 / analysis 1.16.0. A contributor opening the container got a
toolchain the project no longer builds with. The README's opam line is the source of truth;
this test makes the container follow it.
"""

import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def readme_versions(text: str) -> dict[str, str]:
    line = next(ln for ln in text.splitlines() if ln.startswith("opam install") and "coq." in ln)
    return dict(re.findall(r"\b((?:coq|rocq)(?:-[\w-]+)?)\.(\d[\w.]*)", line))


def container_versions(cfg: dict) -> dict[str, str]:
    out = dict(re.findall(r"\b((?:coq|rocq)-[\w-]+)\.(\d[\w.]*)", cfg["postCreateCommand"]))
    tag = re.search(r"rocq-prover:(\d[\w.]*)$", cfg["image"])
    if tag:
        out["coq"] = tag.group(1)
    return out


def drift(readme: dict[str, str], container: dict[str, str]) -> list[str]:
    return [
        f"{pkg}: README {v}, devcontainer {container.get(pkg)}"
        for pkg, v in readme.items()
        if container.get(pkg) != v
    ]


def test_devcontainer_matches_coq_readme():
    readme = readme_versions((ROOT / "coq" / "README.md").read_text(encoding="utf-8"))
    cfg = json.loads((ROOT / ".devcontainer" / "devcontainer.json").read_text(encoding="utf-8"))
    assert readme, "no opam install line found in coq/README.md"
    assert not drift(readme, container_versions(cfg)), drift(readme, container_versions(cfg))


def test_drift_detector_is_not_vacuous():
    old = {
        "image": "coqorg/coq:8.17",
        "postCreateCommand": "opam install -y coq-mathcomp-algebra coq-coquelicot dune && dune build",
    }
    readme = {"coq": "9.1.1", "coq-mathcomp-algebra": "2.6.0"}
    assert len(drift(readme, container_versions(old))) == 2


# 2026-10-16: the README line and the devcontainer agreed with each other and were BOTH
# incomplete: 35 native files import mathcomp.reals_stdlib and 10 import mathcomp.real_closed,
# and neither package was in the line (the author's switch had them as extra roots). Agreement
# between two copies is not correctness; this checks the line against what the proofs import.
def missing_for_imports(line: str, sources: list[str]) -> list[str]:
    namespaces = {m for s in sources for m in re.findall(r"From mathcomp\.(\w+) Require", s)}
    return sorted(ns for ns in namespaces if ns.replace("_", "-") not in line)


def test_install_line_covers_what_the_native_proofs_import():
    line = next(
        ln
        for ln in (ROOT / "coq" / "README.md").read_text(encoding="utf-8").splitlines()
        if ln.startswith("opam install") and "coq." in ln
    )
    sources = [
        p.read_text(encoding="utf-8")
        for p in sorted((ROOT / "coq" / "theories_native").glob("*.v"))
    ]
    assert sources
    assert not missing_for_imports(line, sources), missing_for_imports(line, sources)


def test_import_coverage_detector_is_not_vacuous():
    old = "opam install --switch libertad-coq coq.9.1.1 coq-mathcomp-algebra.2.6.0 coq-mathcomp-analysis.1.16.0"
    src = [
        "From mathcomp.reals_stdlib Require Import Rstruct.",
        "From mathcomp.real_closed Require Import complex.",
    ]
    assert missing_for_imports(old, src) == ["real_closed", "reals_stdlib"]


# 2026-10-30: the README line and the devcontainer agreed, and CI's coq-guards job installed
# its own shorter list without mathcomp-analysis. Four native files failed there with "Unable
# to locate library" while passing on every author machine. The CI job is a third copy.
def ci_versions(workflow: str) -> dict[str, str]:
    """Package -> version from the coq-guards install, with `rocq-` read as `coq-`."""
    job = workflow[workflow.index("  coq-guards:") :]
    pkgs = re.findall(r"\b(rocq-mathcomp-[\w-]+|coq-mathcomp-[\w-]+)\.(\d[\w.]*)", job)
    return {"coq-" + name.split("-", 1)[1]: v for name, v in pkgs}


def ci_drift(readme: dict[str, str], ci: dict[str, str]) -> list[str]:
    return [
        f"{pkg}: README {v}, CI {ci.get(pkg)}"
        for pkg, v in readme.items()
        if pkg.startswith("coq-mathcomp") and ci.get(pkg) != v
    ]


def test_ci_coq_job_installs_what_the_readme_documents():
    readme = readme_versions((ROOT / "coq" / "README.md").read_text(encoding="utf-8"))
    ci = ci_versions((ROOT / ".github" / "workflows" / "ci.yml").read_text(encoding="utf-8"))
    assert ci, "no mathcomp packages found in the coq-guards job of ci.yml"
    assert not ci_drift(readme, ci), ci_drift(readme, ci)


def test_ci_runs_wasm_coq_guard_with_jscoq_required():
    workflow = (ROOT / ".github" / "workflows" / "ci.yml").read_text(encoding="utf-8")
    lint_job = workflow[workflow.index("  lint-and-test:") : workflow.index("\n  build:")]
    build_job = workflow[workflow.index("  build:") : workflow.index("\n  deploy-production:")]

    for module in (
        "test_coq_check.py",
        "test_coq_native_build.py",
        "test_stdlib_name_collisions.py",
    ):
        assert f"--ignore=../tests/{module}" in lint_job
    assert build_job.index("Build all artifacts") < build_job.index("test_coq_check.py")
    assert 'LIBERTAD_REQUIRE_COQ: "1"' in build_job
    assert ".venv/bin/pytest -v ../tests/test_coq_check.py" in build_job
    coq_job = workflow[workflow.index("  coq-guards:") :]
    assert "tests/test_coq_native_build.py" in coq_job
    assert "tests/test_stdlib_name_collisions.py" in coq_job


def test_ci_drift_detector_is_not_vacuous():
    old = "  coq-guards:\n    rocq-mathcomp-field.2.6.0 rocq-mathcomp-real-closed.2.0.6"
    readme = {"coq-mathcomp-analysis": "1.16.0", "coq-mathcomp-real-closed": "2.0.6"}
    assert ci_drift(readme, ci_versions(old)) == ["coq-mathcomp-analysis: README 1.16.0, CI None"]
