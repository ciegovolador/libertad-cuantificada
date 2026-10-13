"""Labs cite the paper by stable id, never by a number that renumbering can move.

Found 2026-10-13 (seventeenth pass): the README attributed the soft-CA lab to "Apéndice I",
copied from the lab itself, which cited "Apéndice I, Proposiciones 5 y 14" -- numbers from a
paper layout three renumberings old. Across the lab builders, "Apéndice J.8/J.9", "I.1-I.3",
"I.4", "§4.5.10" no longer existed, "Proposición 8" named the LQ game (now 9) and "Observación
7" the non-identifiability (now 6). `manuscript/result-ids.json` already gives every numbered
result and appendix subsection a UUID, so a page writes [[ref:<uuid>]] and
`analysis/paper_refs.resolve` renders the current number at build time.

This guard keeps it that way: no literal numbered result or appendix subsection in a lab
builder, every token resolves, and every "§N.n" names a heading the paper has.
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "analysis"))
import paper_refs  # noqa: E402

BUILDERS = sorted((ROOT / "analysis").glob("build_*lab*.py"))
LITERAL = re.compile(
    r"\b(?:Definici[oó]n|Definiciones|Proposici[oó]n|Proposiciones|Observaci[oó]n|Observaciones"
    r"|Corolario|Corolarios|Teorema|Lema)\s+\d+"
    r"|Ap[eé]ndice\s+[A-N]\.\d+"
)
SECTION = re.compile(r"§(\d+(?:\.\d+)*)")


def _paper_sections() -> set[str]:
    text = (ROOT / "manuscript" / "paper.md").read_text(encoding="utf-8")
    secs = set(re.findall(r"^##+ (\d+(?:\.\d+)*)\.? ", text, re.M))
    return secs | {s.rstrip(".") for s in secs}


def test_lab_builders_exist():
    assert len(BUILDERS) >= 10, BUILDERS


def test_no_literal_result_numbers_in_labs():
    bad = []
    for path in BUILDERS:
        for n, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
            for m in LITERAL.finditer(line):
                bad.append(f"{path.name}:{n}: {m.group(0)}")
    assert not bad, "use [[ref:<uuid>]] from manuscript/result-ids.json:\n" + "\n".join(bad)


def test_every_lab_reference_token_resolves():
    for path in BUILDERS:
        paper_refs.resolve(path.read_text(encoding="utf-8"))  # raises on an unknown id


def test_section_references_exist():
    secs = _paper_sections()
    bad = []
    for path in BUILDERS:
        for n, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
            for m in SECTION.finditer(line):
                if m.group(1) not in secs:
                    bad.append(f"{path.name}:{n}: §{m.group(1)}")
    assert not bad, "\n".join(bad)


def test_detectors_are_not_vacuous():
    assert LITERAL.search("Apéndice I, Proposiciones 5 y 14")
    assert LITERAL.search("ver Apéndice J.8")
    assert not LITERAL.search("[[ref:b4d563a4-f4b6-4e96-a42d-92019cee816d]] y Apéndice F")
    assert "4.5.10" not in _paper_sections()
    assert "2.3" in _paper_sections()
    try:
        paper_refs.resolve("[[ref:00000000-0000-0000-0000-000000000000]]")
    except KeyError:
        pass
    else:
        raise AssertionError("an unknown id must raise")
