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

# Every generator of a reader-facing page. build_embed.py is excluded: it belongs to a
# concurrent session's surface and cites no paper location.
PAGES = (
    "build_portada.py",
    "build_living_paper.py",
    "build_mapa.py",
    "build_tabla.py",
    "build_404.py",
)
BUILDERS = sorted((ROOT / "analysis").glob("build_*lab*.py")) + [
    ROOT / "analysis" / p for p in PAGES
]
LITERAL = re.compile(
    r"\b(?:Definici[oó]n|Definiciones|Proposici[oó]n|Proposiciones|Observaci[oó]n|Observaciones"
    r"|Corolario|Corolarios|Teorema|Lema)\s+\d+"
    r"|Ap[eé]ndice\s+[A-Z]\.\d+"
    # Found 2026-10-13: the portada was outside BUILDERS and sent the automata lab to "Ap. I"
    # (the glossary); "Ap. J.8", "Def. 1–2" and a bare "§5" passed because only the long
    # forms of numbered results were banned. Sections and whole appendices have ids too now
    # (`headings` in result-ids.json), so every hand-typed paper location is banned.
    r"|§\s*\d"
    r"|\b(?:Ap[eé]ndice|Appendix|Ap\.)\s*[A-Z]\b"
    r"|\b(?:Def|Obs|Prop|Cor|Thm)\.\s*\d"
    r"|(?<![\w.])[A-Z]\.\d+\b"
)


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


def test_detectors_are_not_vacuous():
    assert LITERAL.search("Apéndice I, Proposiciones 5 y 14")
    assert LITERAL.search("ver Apéndice J.8")
    assert LITERAL.search("[[ref:b4d563a4-f4b6-4e96-a42d-92019cee816d]] y Apéndice F")
    assert LITERAL.search("Ap. I, H, G")
    assert LITERAL.search("la instancia libre (§5)")
    assert LITERAL.search("(§2, Def. 1–2, Obs. 1)")
    assert LITERAL.search("no demuestran la tesis del J.8")
    assert not LITERAL.search(
        "[[ref:b4d563a4-f4b6-4e96-a42d-92019cee816d]] y [[ref:f70f4550-1d54-4342-88d8-60c0ed1937bd]]"
    )
    assert not LITERAL.search("Math.max(a, 2) and v4.0")
    assert LITERAL.search("ver Apéndice O") and LITERAL.search("la fila O.2")
    try:
        paper_refs.resolve("[[ref:00000000-0000-0000-0000-000000000000]]")
    except KeyError:
        pass
    else:
        raise AssertionError("an unknown id must raise")


# MAPA_CONCEPTUAL.md is the source the concept-map page renders, so it is page text too.
# Found 2026-10-13: it still numbered results from an older layout ("Proposición 8 (LQ)",
# now 9; "Proposición 5" for the automaton bridge, now 1) and cited "§4.5.4"/"§5 ítem 6"
# that no longer exist. Its own pointers into other files ("`NUCLEO.md` §6") are not paper
# locations, so only result numbers and appendix codes are banned here.
MAPA_LITERAL = re.compile(
    r"\b(?:Definici[oó]n|Definiciones|Proposici[oó]n|Proposiciones|Observaci[oó]n|Observaciones"
    r"|Corolario|Corolarios|Teorema|Lema|Prop\.|Obs\.|Cor\.|Def\.)\s*\d+"
    r"|\bAp[eé]ndice\s+[A-Z]\b|(?<![\w.])[A-Z]\.\d+\b"
)


def test_concept_map_source_cites_by_id():
    # A label inside [label](ref:<uuid>) is a cached copy kept current by doc_refs.py, not a
    # hand-typed citation, so it is masked before looking for literal numbers.
    text = (ROOT / "MAPA_CONCEPTUAL.md").read_text(encoding="utf-8")
    masked = paper_refs.LINK.sub(lambda m: " " * len(m.group(0)), text)
    masked = paper_refs.REFLINK.sub(lambda m: " " * len(m.group(0)), masked)
    bad = [
        f"MAPA_CONCEPTUAL.md:{n}: {m.group(0)}"
        for n, line in enumerate(masked.splitlines(), 1)
        for m in MAPA_LITERAL.finditer(line)
    ]
    assert not bad, "use [etiqueta][clave] (analysis/doc_refs.py):\n" + "\n".join(bad)
    paper_refs.resolve(text)  # raises on an unknown id
    assert MAPA_LITERAL.search("| Proposición 8 (LQ) |") and MAPA_LITERAL.search("Apéndice G.1")
