"""The access layers of STYLE_GUIDE §VII, checked: a newcomer can start reading.

Found 2026-10-13 (approachability audit): the abstract's first sentence already used $P$ and
$E$; three of the four "Ancla intuitiva" paragraphs -- the layer that must come *before*
the notation -- opened with formulas; §1.1 carried a 630-word paragraph citing appendix
propositions before §2 defined anything; and the ⊢/◐/∅ marks were used in §5 and defined
only in §6.4. Each check below fails on the paper as it was that day.
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PAPER = (ROOT / "manuscript" / "paper.md").read_text(encoding="utf-8")


def _section(start: str, end: str) -> str:
    a = PAPER.index(start)
    return PAPER[a : PAPER.index(end, a)]


def _paragraphs(text: str) -> list[str]:
    # A list item is its own block: markdown merges consecutive items, a detector must not.
    blocks = re.split(r"\n\s*\n|\n(?=- |\d+\. )", text)
    return [
        " ".join(b.split())
        for b in blocks
        if b.strip() and not b.lstrip().startswith(("<!--", "#", "|"))
    ]


def _sentences(par: str) -> list[str]:
    return re.split(r"(?<=[.?!])\s+(?=[¿A-ZÁÉÍÓÚ*])", par)


def test_abstract_opens_without_symbols():
    first = _paragraphs(_section("## Resumen", "\n---"))[0]
    assert "$" not in first, first[:200]


def test_intuitive_anchors_open_without_symbols():
    pars = [p for p in _paragraphs(PAPER) if p.startswith("**Ancla intuitiva.**")]
    assert len(pars) >= 4
    bad = [p[:120] for p in pars if "$" in " ".join(_sentences(p)[:2])]
    assert not bad, bad


def test_introduction_has_no_paragraph_walls():
    intro = _section("## 1. Introducción", "## 2. ")
    long = [(len(p.split()), p[:80]) for p in _paragraphs(intro) if len(p.split()) > 250]
    assert not long, long


def test_status_marks_are_defined_before_use():
    body = PAPER[PAPER.index("## Resumen") : PAPER.index("\n## Apéndice A.")]
    definition = body.index("Las marcas ⊢, ◐ y ∅ dicen")
    first_use = min(body.index(g) for g in "⊢◐∅")
    assert definition <= first_use, body[first_use - 100 : first_use + 20]


def test_paragraph_splitter_keeps_list_items_apart():
    assert len(_paragraphs("intro\n- uno\n- dos\n\notro")) == 4


# STYLE_GUIDE §XI: an appendix code carries "Apéndice" in front and a result its full kind.
# Eight short forms ("Ap. J", "Def. 10", "(L.3–L.4)") survived the 2026-10-13 sweep and
# were found by the independent review two days later. A literature locator such as
# "Benaïm (1999, Def. 1.1)" is not a project label and stays allowed.
# Inside an appendix a bare "(K.4)" points within the same lettered family and reads fine;
# in the body (Resumen through §7) it is a code the reader cannot place.
SHORT_LABEL = re.compile(
    r"\bAp\.\s*[A-Z]\b|\bDef\.\s*\d+\b(?!\.\d)|\((?:[A-Z]\.\d+)(?:–[A-Z]\.\d+)?\)"
)
SHORT_LABEL_ANYWHERE = re.compile(r"\bAp\.\s*[A-Z]\b|\bDef\.\s*\d+\b(?!\.\d)")


def test_paper_spells_out_appendix_and_result_labels():
    cut = PAPER.index("\n## Apéndice A.")
    hits, offset = [], 0
    for n, line in enumerate(PAPER.splitlines(keepends=True), 1):
        pattern = SHORT_LABEL if offset < cut else SHORT_LABEL_ANYWHERE
        hits += [(n, m.group(0)) for m in pattern.finditer(line)]
        offset += len(line)
    assert not hits, hits


def test_short_label_detector_catches_the_forms_it_was_written_for():
    for bad in ("(Ap. J)", "Apéndice L, Def. 10", "cadena (L.3–L.4)", "(K.4)"):
        assert SHORT_LABEL.search(bad), bad
    for ok in ("Benaïm (1999, Def. 1.1)", "Apéndice L.3–L.4", "Definición 10", "(Apéndice K.4)"):
        assert not SHORT_LABEL.search(ok), ok


# --- STYLE_GUIDE §VIII as a guard, added 2026-10-15 -------------------------------------
# §VIII forbids the finished text from citing internal files, session dates or agents, and
# its detectors lived only as prose. The audit then found a §5 cell that said of its own
# numbers "sin artefacto ni guion que lo regenere, y por eso sin cifras acá": a claim with no
# artifact, admitted instead of removed. Every figure must be regenerable (CLAUDE.md), so a
# confession of the repository's state is a defect in the claim, not in the wording.
SELF_REFERENCE = {
    "internal file": r"sources/|NUCLEO\.md|TODOS\.md|PLAN[\w-]*\.md|reviews?/|MAPA_CONCEPTUAL",
    "session date": r"\b20\d\d-\d\d-\d\d\b",
    "agent name": r"\bClaude\b|\bfable\b|\breferee\b|\bsesión de trabajo\b",
    "repository state": r"sin artefacto|sin guion|ajuste exploratorio|no está en el repositorio",
}


def self_references(text: str) -> list[str]:
    text = text.split("\n## Referencias")[0]
    return [
        f"{kind}: line {text.count(chr(10), 0, m.start()) + 1}: {text[m.start() : m.end() + 30]!r}"
        for kind, pat in SELF_REFERENCE.items()
        for m in re.finditer(pat, text)
    ]


def test_finished_text_never_refers_to_its_own_process():
    hits = self_references(PAPER)
    assert not hits, "\n".join(hits)


def test_self_reference_detector_is_not_vacuous():
    old = "ajuste exploratorio, sin artefacto ni guion que lo regenere, y por eso sin cifras acá"
    assert self_references(old)
    assert self_references("ver `sources/x.md` y la revisión del 2026-09-05")


# --- first body mention of an appendix result says where it lives (2026-10-15) ----------
# A newcomer met «Observación 5ter», «Hecho 5», «Teorema 1(i)» and 26 more in the body with
# no hint that their statements live in an appendix. Not every mention needs the pointer —
# that would bloat the text — but the FIRST one in the body (before Apéndice A) must name
# the appendix in the same sentence.
sys.path.insert(0, str(ROOT / "tests"))
from test_paper_restated_facts import sentences as _split_sentences  # noqa: E402

_KIND = r"(Definición|Proposición|Teorema|Lema|Corolario|Observación) (\d+\w*)"


def first_mention_gaps(text: str) -> list[str]:
    lines = text.split("\n")
    a = next(k for k, ln in enumerate(lines) if ln.startswith("## Apéndice A."))
    body = "\n".join(lines[:a])
    in_appendix = {}
    for m in re.finditer(r"^>*\s*>?\s*\*\*" + _KIND, text, re.M):
        if m.start() > len(body):
            # the subsection that holds the statement (K.13), or the appendix letter (F) when
            # the appendix has no numbered subsection before it
            before = text[: m.start()]
            letter = re.findall(r"^## Apéndice ([A-Z])\.", before, re.M)[-1]
            sub = [x for x in re.findall(r"^### ([A-Z]\.\d+)\b", before, re.M) if x[0] == letter]
            last_app = before.rfind(f"## Apéndice {letter}.")
            sub_ok = sub and before.rfind(f"### {sub[-1]}") > last_app
            in_appendix[f"{m.group(1)} {m.group(2)}"] = sub[-1] if sub_ok else letter
    seen, gaps = set(), []
    for s in _split_sentences(body):
        for m in re.finditer(r"\b" + _KIND, s):
            label = f"{m.group(1)} {m.group(2)}"
            if label not in in_appendix or label in seen:
                continue
            seen.add(label)
            # the sentence must name the appendix where THIS result lives, not just any
            # appendix: a pointer for a different result in another appendix does not count
            where = in_appendix[label]
            if "." in where:  # a subsection: name it exactly (K.13, not K.4)
                ok = re.search(rf"\b{re.escape(where)}\b", s) or re.search(
                    rf"Apéndice {where[0]}\b(?!\.)", s
                )
            else:
                ok = re.search(
                    rf"Apéndices?\s+(?:[A-O](?:\.\d+)?[,y\s–-]*)*{where}\b|\b{where}\.\d", s
                )
            if not ok:
                gaps.append(f"{label}: {s[:100]}")
    return gaps


def test_first_body_mention_of_an_appendix_result_names_the_appendix():
    gaps = first_mention_gaps(PAPER)
    assert not gaps, "\n".join(gaps)


def test_first_mention_detector_is_not_vacuous():
    # probe: the first body mention of Proposición 16 (the §1.1 aside that carried it was cut
    # on 2026-10-30; the sentence in §2.3 is the first one now)
    wrong = PAPER.replace("La Proposición 16 (Apéndice L.3)", "La Proposición 16 (Apéndice L.4)", 1)
    assert any(g.startswith("Proposición 16") for g in first_mention_gaps(wrong)), (
        "wrong subsection passed"
    )
    text = PAPER.replace("La Proposición 16 (Apéndice L.3)", "La Proposición 16", 1)
    assert text != PAPER, "the injection no longer matches the paper"
    assert any(g.startswith("Proposición 16") for g in first_mention_gaps(text))


# --- list continuation paragraphs (2026-10-16) ------------------------------------------
# §6.1 item 3 was split into sub-paragraphs indented 3 spaces. Pandoc (PDF) kept them in the
# list; Python-Markdown (the site, tab_length 4) closed the list and rendered them top-level.
# A paragraph that continues a list item after a blank line needs 4 spaces to stay in it.
def three_space_continuations(text: str) -> list[int]:
    lines = text.split("\n")
    return [
        i + 1
        for i in range(1, len(lines))
        if lines[i].startswith("   ")
        and not lines[i].startswith("    ")
        and lines[i - 1].strip() == ""
        and not lines[i].lstrip().startswith(("-", "*", "|", ">", "<!--", "$$"))
    ]


def test_list_continuation_paragraphs_use_four_spaces():
    text = (Path(__file__).resolve().parent.parent / "manuscript" / "paper.md").read_text(
        encoding="utf-8"
    )
    assert not three_space_continuations(text), three_space_continuations(text)


def test_continuation_detector_is_not_vacuous():
    assert three_space_continuations("3. **Item**\n   texto\n\n   La silla es una ley") == [4]
    assert not three_space_continuations("3. **Item**\n   texto\n\n    La silla es una ley")


# A nested list (4-space "- " / "1. ") followed by a top-level item with no blank line: Python-
# Markdown absorbs the top-level item into the nested list (found 2026-10-16 in §6.2, where
# «Medición formal…» became a fourth sub-item of «Lo que se añade»).
def nested_list_runs_into_top_level(text: str) -> list[int]:
    lines = text.split("\n")
    out, in_nested = [], False
    for i, line in enumerate(lines):
        if re.match(r"^ {4,}(?:[-*]|\d+\.) ", line):
            in_nested = True
        elif line.strip() == "":
            in_nested = False
        elif in_nested and re.match(r"^(?:[-*]|\d+\.) ", line):
            out.append(i + 1)
            in_nested = False
    return out


def test_nested_lists_end_with_a_blank_line():
    text = (Path(__file__).resolve().parent.parent / "manuscript" / "paper.md").read_text(
        encoding="utf-8"
    )
    assert not nested_list_runs_into_top_level(text), nested_list_runs_into_top_level(text)


def test_nested_list_detector_is_not_vacuous():
    bad = "*   item\n    - sub uno\n      sigue\n*   **Medición formal**"
    assert nested_list_runs_into_top_level(bad) == [4]
    assert not nested_list_runs_into_top_level(bad.replace("\n*   **M", "\n\n*   **M"))
