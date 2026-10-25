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
    line = next(l for l in text.splitlines() if l.startswith("opam install") and "coq." in l)
    return dict(re.findall(r"\b((?:coq|rocq)(?:-[\w-]+)?)\.(\d[\w.]*)", line))


def container_versions(cfg: dict) -> dict[str, str]:
    out = dict(re.findall(r"\b((?:coq|rocq)-[\w-]+)\.(\d[\w.]*)", cfg["postCreateCommand"]))
    tag = re.search(r"rocq-prover:(\d[\w.]*)$", cfg["image"])
    if tag:
        out["coq"] = tag.group(1)
    return out


def drift(readme: dict[str, str], container: dict[str, str]) -> list[str]:
    return [f"{pkg}: README {v}, devcontainer {container.get(pkg)}" for pkg, v in readme.items()
            if container.get(pkg) != v]


def test_devcontainer_matches_coq_readme():
    readme = readme_versions((ROOT / "coq" / "README.md").read_text(encoding="utf-8"))
    cfg = json.loads((ROOT / ".devcontainer" / "devcontainer.json").read_text(encoding="utf-8"))
    assert readme, "no opam install line found in coq/README.md"
    assert not drift(readme, container_versions(cfg)), drift(readme, container_versions(cfg))


def test_drift_detector_is_not_vacuous():
    old = {"image": "coqorg/coq:8.17",
           "postCreateCommand": "opam install -y coq-mathcomp-algebra coq-coquelicot dune && dune build"}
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
    line = next(l for l in (ROOT / "coq" / "README.md").read_text(encoding="utf-8").splitlines()
                if l.startswith("opam install") and "coq." in l)
    sources = [p.read_text(encoding="utf-8") for p in sorted((ROOT / "coq" / "theories_native").glob("*.v"))]
    assert sources
    assert not missing_for_imports(line, sources), missing_for_imports(line, sources)


def test_import_coverage_detector_is_not_vacuous():
    old = "opam install --switch libertad-coq coq.9.1.1 coq-mathcomp-algebra.2.6.0 coq-mathcomp-analysis.1.16.0"
    src = ["From mathcomp.reals_stdlib Require Import Rstruct.", "From mathcomp.real_closed Require Import complex."]
    assert missing_for_imports(old, src) == ["real_closed", "reals_stdlib"]
