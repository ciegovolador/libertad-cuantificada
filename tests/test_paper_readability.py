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
    # 2026-11-07 (committee, round 3): a volume said of the next one «Se escribe cuando su
    # resultado central esté demostrado entero». The guard read only the paper.
    "writing process": r"(?i)\bse escribe cuando|se escribir[áa]|\breubicad|\bse movi[óo]\b"
    r"|versi[óo]n (?:anterior|previa) del (?:texto|documento|volumen)|\bhasta aqu[íi],",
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


def test_volumes_never_refer_to_their_own_process():
    """The volumes are finished text too (STYLE_GUIDE §VIII); until 2026-11-07 only the paper was read."""
    hits = []
    for p in sorted((ROOT / "manuscript").glob("volumen-*.md")):
        body = p.read_text(encoding="utf-8").split("<!-- Referencias")[0]
        hits += [f"{p.name}: {h}" for h in self_references(body)]
    assert not hits, "\n".join(hits)


def test_writing_process_detector_is_not_vacuous():
    old = "por eso es otro volumen. Se escribe cuando su resultado central esté demostrado entero."
    assert self_references(old)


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


# ---- Cadence: no wall of text (STYLE_GUIDE §XXIII) -----------------------------------
# 2026-10-30: measured against the first draft (af11d5a), whose voice the series recovers.
# It never ran more than 3 prose paragraphs without a break, its median paragraph was 60
# words and its mean sentence 19. The body of paper.md that day: runs of up to 6 paragraphs,
# 25 paragraphs over 120 words, 78 sentences over 40, mean 31. A "break" is anything that
# lets the eye rest: a heading, a list, a displayed formula, a table or a stated result.
# Validated by hand: the first version merged a heading into the paragraph before it because
# a result anchor (<!-- id -->) sat on the line above, so anchors are stripped first. The
# whole-project review the same day found two more artifacts by reading the longest runs:
# fenced code counted as prose (coq/README.md, "run of 13"), and the glossary's
# «**Término.** definición» entries counted as a 27-paragraph wall. Both are breaks now.

WALL_WORDS = 120  # a paragraph longer than this is a wall
ABSTRACT_WORDS = 160  # an abstract is one paragraph by convention; the first draft's ran 155
LONG_SENTENCE = 40
MAX_RUN = 4  # prose paragraphs in a row before a break
DEFINITION_ITEM_WORDS = 80  # a short bold-labelled paragraph is a definition-list item


def _cadence_blocks(text: str) -> list[tuple[str, str]]:
    text = re.sub(r"(?s)^---\n.*?\n---\n", "", text, count=1)
    text = re.sub(r"(?s)\$\$.*?\$\$", "\n\n[DISPLAY]\n\n", text)
    text = re.sub(r"(?m)^<!--.*?-->\s*$\n?", "", text)
    text = re.sub(r"(?s)```.*?```", "\n\n[DISPLAY]\n\n", text)  # code is a break, not prose
    out = []
    for b in re.split(r"\n\s*\n|\n(?=- |\d+\. )", text):
        s = b.strip()
        if not s:
            continue
        if re.fullmatch(r"-{3,}|\*{3,}|_{3,}", s):
            kind = "break"  # a horizontal rule is a break, not a one-word paragraph (2026-11-12)
        elif s.startswith("#"):
            kind = "abstract-head" if re.match(r"#+\s*(Resumen|Abstract)\b", s) else "break"
        elif s.startswith(("[DISPLAY]", "|", ">")) or re.match(r"(- |\d+\. |\* )", s):
            kind = "break"
        elif re.match(r"\*\*[^*]{1,80}\*\*", s) and len(s.split()) <= DEFINITION_ITEM_WORDS:
            kind = "break"  # a glossary entry, «**Término.** definición»: a list item, not a wall
        else:
            kind = "abstract" if out and out[-1][0] == "abstract-head" else "prose"
        out.append((kind, " ".join(s.split())))
    return [("break", p) if k == "abstract-head" else (k, p) for k, p in out]


def cadence(text: str) -> dict[str, float]:
    blocks = _cadence_blocks(text)
    prose = [p for k, p in blocks if k in ("prose", "abstract")]
    sentences = [len(s.split()) for p in prose for s in _sentences(p) if s.strip()]
    runs, r = [], 0
    for k, _ in blocks + [("break", "")]:
        if k in ("prose", "abstract"):
            r += 1
        elif r:
            runs.append(r)
            r = 0
    return {
        "walls": sum(
            len(p.split()) > (ABSTRACT_WORDS if k == "abstract" else WALL_WORDS)
            for k, p in blocks
            if k in ("prose", "abstract")
        ),
        "long_sentences": sum(n > LONG_SENTENCE for n in sentences),
        "mean_sentence": sum(sentences) / max(len(sentences), 1),
        "longest_run": max(runs, default=0),
        "runs_over_max": sum(x > MAX_RUN for x in runs),
    }


# The monograph's body may not get worse than it was on 2026-10-30; lower these as it
# improves, never raise them.
PAPER_CADENCE_CEILING = {"walls": 16, "long_sentences": 0, "longest_run": 5, "runs_over_max": 1}


def test_paper_body_cadence_does_not_get_worse():
    body = PAPER[PAPER.index("## Resumen") : PAPER.index("\n## Apéndice A.")]
    c = cadence(body)
    worse = {k: (c[k], v) for k, v in PAPER_CADENCE_CEILING.items() if c[k] > v}
    assert not worse, worse


# Every volume written for the series, and the reading guide, keeps the first draft's
# cadence: no wall, no run over MAX_RUN, sentences around twenty words.
def _series_texts() -> dict[str, str]:
    names = ["GUIA_DE_LECTURA.md"] + [p.name for p in (ROOT / "manuscript").glob("volumen-*.md")]
    return {n: (ROOT / "manuscript" / n).read_text(encoding="utf-8") for n in names}


def cadence_problems(text: str) -> list[str]:
    c = cadence(text)
    problems = []
    if c["walls"]:
        problems.append(f"{c['walls']} paragraph(s) over {WALL_WORDS} words")
    if c["longest_run"] > MAX_RUN:
        problems.append(f"{c['longest_run']} prose paragraphs in a row (max {MAX_RUN})")
    if c["mean_sentence"] > 25:
        problems.append(f"mean sentence {c['mean_sentence']:.1f} words (max 25)")
    return problems


def test_series_texts_keep_the_first_draft_cadence():
    bad = {n: p for n, t in _series_texts().items() if (p := cadence_problems(t))}
    assert not bad, bad


def test_cadence_detector_is_not_vacuous():
    wall = " ".join(["palabra"] * 130) + "."
    assert cadence_problems(wall)
    run = "\n\n".join(["Una oración corta y clara."] * 6)
    assert any("in a row" in p for p in cadence_problems(run))
    # an anchor above a heading must not hide the heading
    anchored = "Uno.\n\nDos.\n\nTres.\n\n<!-- id: x -->\n### Sección\n\nCuatro.\n\nCinco."
    assert cadence(anchored)["longest_run"] == 3
    # code and glossary entries are breaks, a long bold-led paragraph is still prose
    assert cadence("Uno.\n\n```\nx\n```\n\nDos.")["longest_run"] == 1
    assert cadence("Uno.\n\n---\n\nDos.")["longest_run"] == 1
    glossary = "\n\n".join(f"**Término {i}.** Una definición corta." for i in range(8))
    assert cadence(glossary)["longest_run"] == 0
    assert cadence("**Rótulo.** " + " ".join(["palabra"] * 130) + ".")["walls"] == 1
    # the voice the series recovers passes; the third draft, already sprawling, does not
    assert not cadence_problems(_draft("af11d5a"))
    third = cadence_problems(_draft("ae06e4f"))
    assert any("over 120 words" in p for p in third) and any("mean sentence" in p for p in third)


def _draft(commit: str) -> str:
    import subprocess

    return subprocess.run(
        ["git", "show", f"{commit}:manuscript/paper.md"],
        cwd=ROOT,
        capture_output=True,
        text=True,
        check=True,
    ).stdout


# --- forward citations inside the appendices (2026-11-06) -------------------------------
# Result numbers are stable ids shared with the series, the Coq files and the labs, so a
# result stated late keeps its number (STYLE_GUIDE §XIII). What a reader needs instead is a
# pointer where the result is first met: «más abajo», or the appendix that states it. The
# body is covered by the first-mention guard above; this covers results that the body never
# mentions and that an appendix cites before stating (Proposición 22 and Observación 19
# inside K.13, Observación 13 pointed at the wrong appendix from Apéndice A).
_KINDS = r"(Proposición|Observación|Corolario|Lema|Teorema|Definición)"
_POINTER = re.compile(r"más abajo|Apéndices? [A-N]\b|\b[A-N]\.\d|enunciad[ao] (?:en|más)")


def forward_citation_gaps(text: str) -> list[str]:
    body_end = text.index("\n## Apéndice A.")
    body = text[:body_end]
    stated = {}
    for m in re.finditer(r"^> \*\*" + _KINDS + r" (\d+)\b", text, re.M):
        stated.setdefault((m.group(1), m.group(2)), m.start())
    gaps = []
    for (kind, num), pos in stated.items():
        if pos < body_end or re.search(rf"{kind} {num}(?!\d)", body):
            continue
        first = re.search(rf"{kind} {num}(?!\d)", text[body_end:pos])
        if first:
            a = body_end + first.start()
            # the citation's own paragraph only: a heading nearby is not a pointer
            start = max(text.rfind("\n\n", 0, a) + 2, a - 120)
            stop = text.find("\n\n", a)
            stop = min(stop if stop != -1 else len(text), a + len(first.group()) + 90)
            window = text[start:stop]
            if not _POINTER.search(window):
                gaps.append(
                    f"{kind} {num}: first cited at line {text.count(chr(10), 0, a) + 1}, stated later"
                )
    return gaps


def test_appendix_forward_citations_carry_a_pointer():
    gaps = forward_citation_gaps(PAPER)
    assert not gaps, "\n".join(gaps)


def test_forward_citation_detector_is_not_vacuous():
    doc = (
        "Cuerpo.\n\n## Apéndice A. Notación\n\nla Observación 19 lo ensancha localmente, y la\n"
        "Proposición 24 globalmente."
        + " Texto de relleno sin punteros."
        * 8
        + "\n\n## Apéndice B. X\n\n"
        "> **Observación 19 (algo).** Enunciado.\n"
    )
    assert forward_citation_gaps(doc)
    assert not forward_citation_gaps(
        doc.replace("Observación 19 lo", "Observación 19 (más abajo) lo")
    )


# --- a result's home is never a summary (2026-11-06) ---------------------------------------
# §1.1 maps the paper, §5 holds scope and the open problem, §6.1 places each contribution
# against the literature. The editorial review of 2026-10-31 found them restating each other,
# and the mechanism underneath was worse: a mechanized result (the degeneracy of goal-freedom
# alone) was stated ONLY in §6.1, its Apéndice O row was labelled «§6.1», and two body
# sentences cited «§6.1, ítem N» instead of the result. A summary that is a claim's only home
# cannot be shortened without losing the claim, which is why the restatements never collapsed.
_SUMMARY_POINTER = re.compile(r"§6\.1,? ítem \d+|las recoge §6\.1|§1\.1,? (?:ítem|párrafo)")
_SUMMARY_ROW = re.compile(r"^\| (?:§1\.1|§5|§6\.1|§7|Resumen)\b", re.M)


def summary_homes(text: str) -> list[str]:
    i = text.index("\n## Apéndice O.")
    j = text.index("\n## ", i + 5)
    hits = [
        f"pointer «{m.group()}» at line {text.count(chr(10), 0, m.start()) + 1}"
        for m in _SUMMARY_POINTER.finditer(text)
    ]
    hits += [
        f"Apéndice O row labelled by a summary: {m.group()}"
        for m in _SUMMARY_ROW.finditer(text[i:j])
    ]
    return hits


def test_no_result_lives_only_in_a_summary_section():
    bad = summary_homes(PAPER)
    assert not bad, "\n".join(bad)


def test_summary_home_detector_is_not_vacuous():
    doc = (
        "nunca se alcanza (§6.1 ítem 9), y por no especificación (§6.1, ítem 2).\n\n"
        "## Apéndice O. Verificación\n\n| §6.1, la libertad-de-meta sola es **degenerada** | ⊢ | x |\n\n## Referencias\n"
    )
    assert len(summary_homes(doc)) == 3
    assert not summary_homes(
        doc.replace("§6.1 ítem 9", "Proposición 9(vi)")
        .replace("§6.1, ítem 2", "Observación 14")
        .replace("| §6.1, la", "| Apéndice J, la")
    )


# --- the skills' cadence block is one text, copied (2026-11-06) ------------------------------
# The editorial review of 2026-10-31 found the «Cadence: no wall of text» block copied into seven
# skills and the copies drifted apart. They were re-synced, but nothing kept them in sync.
def cadence_block_variants(skills: dict[str, str]) -> dict[str, list[str]]:
    variants: dict[str, list[str]] = {}
    for name, text in skills.items():
        i = text.find("\n## Cadence: no wall of text")
        if i == -1:
            continue
        j = text.find("\n## ", i + 5)
        variants.setdefault(text[i : j if j != -1 else len(text)].strip(), []).append(name)
    return variants


def test_skill_cadence_blocks_are_identical():
    skills = {
        p.parent.name: p.read_text(encoding="utf-8")
        for p in (ROOT / ".claude" / "skills").glob("*/SKILL.md")
    }
    variants = cadence_block_variants(skills)
    assert len(variants) <= 1, {k[:200]: v for k, v in variants.items()}


def test_cadence_block_detector_is_not_vacuous():
    block = "\n## Cadence: no wall of text (STYLE_GUIDE §XXIII)\n\n- one claim per sentence\n"
    same = {"a": "x" + block, "b": "y" + block + "\n## Other\n"}
    assert len(cadence_block_variants(same)) == 1
    assert len(cadence_block_variants({**same, "c": "z" + block.replace("one", "two")})) == 2


# --- a pointer names the right place (2026-11-19) ---------------------------------------------------------
# The forward-citation guard above checks that a pointer is THERE. On 2026-11-19 a fix wrote «Observación 13
# (Apéndice K.13)» for a result stated in L.3, and the guard passed; a sweep then found «Definición 2
# (Apéndice K.8)», where K.8 was the J of the sentence, not the definition. A pointer «Resultado N (Apéndice X.n)»
# must name where the result is stated, or a subsection whose heading names it (its proof).
_RESULT_LABEL = r"(Proposición|Observación|Corolario|Lema|Teorema|Definición) (\d+)"


def wrong_result_pointers(text: str) -> list[str]:
    heads = [
        (m.start(), m.group(1) or m.group(2) or "CUERPO")
        for m in re.finditer(r"(?m)^#{2,3} (?:Apéndice ([A-Z])\.|([A-Z]\.\d+) |\d|Resumen)", text)
    ]

    def home_of(pos: int) -> str:
        before = [h for p, h in heads if p <= pos]
        return before[-1] if before else "CUERPO"

    homes: dict[str, str] = {}
    for m in re.finditer(r"\*\*" + _RESULT_LABEL + r"\b", text):
        homes.setdefault(f"{m.group(1)} {m.group(2)}", home_of(m.start()))
    proofs: dict[str, set[str]] = {}
    for m in re.finditer(r"(?m)^#{3} ([A-Z]\.\d+) (.*)$", text):
        for r in re.finditer(_RESULT_LABEL, m.group(2)):
            proofs.setdefault(f"{r.group(1)} {r.group(2)}", set()).add(m.group(1))
    bad = []
    pat = (
        _RESULT_LABEL + r"(?:\([ivx]+(?:-bis)?\))?(?: \([^()]*\))? \(Apéndice ([A-Z])(?:\.(\d+))?\)"
    )
    # Two citation forms: «Observación 16 (Apéndice K.13)» and «(Observación 16, Apéndice K.13)».
    # Until 2026-11-25 only the first was read, and «(Observación 16, Apéndice L)» passed.
    inline = r"\(" + _RESULT_LABEL + r"(?:\([ivx]+(?:-bis)?\))?, Apéndice ([A-Z])(?:\.(\d+))?\)"
    for m in [*re.finditer(pat, text), *re.finditer(inline, text)]:
        label = f"{m.group(1)} {m.group(2)}"
        target = f"{m.group(3)}.{m.group(4)}" if m.group(4) else m.group(3)
        ok = {homes.get(label, "")} | proofs.get(label, set())
        if not any(o == target or (not m.group(4) and o.split(".")[0] == target) for o in ok):
            line = text.count("\n", 0, m.start()) + 1
            bad.append(
                f"line {line}: «{m.group(0)}», but {label} lives in {sorted(o for o in ok if o)}"
            )
    return bad


def test_result_pointers_name_where_the_result_lives():
    bad = wrong_result_pointers(PAPER)
    assert not bad, "\n".join(bad)


def test_result_pointer_detector_is_not_vacuous():
    doc = (
        "## Resumen\n\nla Observación 13 (Apéndice K.13) lo dice.\n\n## Apéndice K. X\n\n### K.13 Algo\n\n"
        "Texto.\n\n## Apéndice L. Y\n\n### L.3 Otra\n\n> **Observación 13 (algo).** Enunciado.\n"
    )
    assert wrong_result_pointers(doc)
    assert not wrong_result_pointers(doc.replace("(Apéndice K.13)", "(Apéndice L.3)"))
    inline = doc.replace("la Observación 13 (Apéndice K.13)", "(Observación 13, Apéndice K.13)")
    assert wrong_result_pointers(inline)
    assert not wrong_result_pointers(inline.replace("Apéndice K.13)", "Apéndice L.3)"))
