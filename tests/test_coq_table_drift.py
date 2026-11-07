"""Drift checks for stale cross-references between manuscript/paper.md and
the rest of the repo, both added 2026-08-19 after a deep-review pass found
several instances of the same root cause: paper.md's numbering (renumbered
2026-08-07) drifting out of sync with docs that cite it by number.

1. test_every_paper_result_has_a_coq_table_row — every numbered result
   (Definición N, Proposición N, Teorema N, Lema N, Corolario N) must appear
   in at least one row of sources/coq-verification-table.md's "Resultado"
   column. Found 12 paper.md results with no row at all, several genuinely
   proved but silently untracked.

2. test_every_cited_apendice_subsection_exists — every "Apéndice X.N"
   citation in NUCLEO.md or sources/*.md must be a subsection that actually
   exists in current paper.md. Found stale "Apéndice G.20"/"G.22" pointers
   (Apéndice G only goes up to G.19) surviving in 3 files.

Neither test verifies *semantic* correctness (a row's ⊢/◐/∅ status, or
whether a citation's number points at the right *topic*, not just an
existing one — e.g. "Observación 10" citing the wrong Observación 10-shaped
hole). That class isn't mechanizable and stays a periodic human/agent
reading pass.
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "analysis"))

from build_web import LABEL_RE  # noqa: E402

PAPER_MD = ROOT / "manuscript" / "paper.md"
TABLE_MD = ROOT / "sources" / "coq-verification-table.md"

# The table is hand-written prose, not machine-formatted: it groups results
# with plurals ("Proposiciones"), abbreviations ("Obs."), comma lists, and
# en-dash ranges ("10–13") in a way paper.md's own headings never do. LABEL_RE
# alone (paper.md's exact "Singular N" format) undercounts table coverage.
_CANON = {
    "Definición": "Definición",
    "Definiciones": "Definición",
    "Observación": "Observación",
    "Observaciones": "Observación",
    "Obs.": "Observación",
    "Obs": "Observación",
    "Proposición": "Proposición",
    "Proposiciones": "Proposición",
    "Teorema": "Teorema",
    "Teoremas": "Teorema",
    "Lema": "Lema",
    "Lemas": "Lema",
    "Corolario": "Corolario",
    "Corolarios": "Corolario",
    "Hecho": "Hecho",
    "Hechos": "Hecho",
}
# A trailing "." + digit means an EXTERNAL numbered result (e.g. Weinberger y
# Shayevitz's "Teorema 3.5", "Proposición 3.9"), not one of this paper's. Without the
# negative lookahead the guard read "Teorema 3.5" as a reference to a "Teorema 3" that
# this paper does not have, and demanded a verification-table row for it.
GROUP_RE = re.compile(
    r"\b(" + "|".join(re.escape(w) for w in _CANON) + r")\s+([\d,\s–-]*\d)(?!\.\d)"
)


def _labels_in_text(text: str) -> set[str]:
    return {f"{m.group(1)} {m.group(2)}" for m in LABEL_RE.finditer(text)}


def _expand_numbers(spec: str) -> list[int]:
    nums: list[int] = []
    for part in spec.split(","):
        part = part.strip()
        m_range = re.match(r"(\d+)\s*[–-]\s*(\d+)$", part)
        if m_range:
            lo, hi = int(m_range.group(1)), int(m_range.group(2))
            nums.extend(range(lo, hi + 1))
        elif re.match(r"\d+$", part):
            nums.append(int(part))
    return nums


def _table_row_subjects(table_text: str) -> set[str]:
    """Labels mentioned in a table row's first ('Resultado') column only —
    excludes the 'Coq' and 'Nota' columns, where a row's explanation often
    cites *other* already-tracked results in passing (e.g. 'cita Proposición
    5 verbatim'), which would otherwise mask a real missing-row gap."""
    labels: set[str] = set()
    for line in table_text.splitlines():
        line = line.strip()
        if not line.startswith("|") or "---" in line or "| Resultado " in line:
            continue
        cols = line.split("|")
        if len(cols) < 2:
            continue
        first_col = cols[1]
        for m in GROUP_RE.finditer(first_col):
            canon = _CANON[m.group(1)]
            for n in _expand_numbers(m.group(2)):
                labels.add(f"{canon} {n}")
    return labels


# Excluded categories: "Definición" entries are notation/setup, not checkable
# claims — nothing to formalize about a definition itself (the results that
# *use* a definition get their own rows). "Hecho" entries are facts imported
# from external literature (Turing, Cook, Culik & Yu, Borkar...), not the
# paper's own claims to verify — Hecho 5 has a row only because it's cited as
# a proof ingredient elsewhere (Apéndice K.5), not because every imported fact
# needs one.
_EXCLUDED_CATEGORIES = {"Definición", "Hecho"}


def test_every_paper_result_has_a_coq_table_row():
    paper_labels = _labels_in_text(PAPER_MD.read_text(encoding="utf-8"))
    paper_labels = {label for label in paper_labels if label.split()[0] not in _EXCLUDED_CATEGORIES}
    table_labels = _table_row_subjects(TABLE_MD.read_text(encoding="utf-8"))

    missing = sorted(
        paper_labels - table_labels,
        key=lambda s: (s.split()[0], int(s.split()[1])),
    )
    assert not missing, (
        f"{len(missing)} paper.md result(s) have no row in "
        f"sources/coq-verification-table.md: {', '.join(missing)}"
    )


# ---------------------------------------------------------- Apéndice X.N ---
# Added 2026-08-19 after a manual audit found "Apéndice G.20"/"G.22" cited in
# NUCLEO.md and two sources/*.md files, neither of which has existed since
# the 2026-08-07 renumbering (Apéndice G jumps 9→18→19; the content moved to
# K.23/K.13 in an earlier partial fix that the 2026-08-07 pass then silently
# obsoleted again). This is the mechanical half of that bug class — it
# catches "cites a subsection that doesn't exist at all," not "cites an
# existing subsection with the wrong content" (that's the Observación 10/13
# class found the same day — genuinely not mechanizable, needs a reading
# pass, see NUCLEO.md's own git history for that audit).
APX_SUBSECTION_RE = re.compile(r"Apéndice\s+([A-Z])\.(\d+)\b")

# A stale number written *with* a correction annotation right next to it
# ("Apéndice H.12 (§6.2)", "antes Apéndice H.13", "H.12, ahora §6.2") is a
# deliberate audit-trail entry, not a live bug — this project's own
# convention (coq-verification-table.md: "Xbis hasta la renumeración de
# 2026-08-07") keeps old numbers on purpose. Only a BARE citation, with none
# of these markers within a short window after it, counts as still-broken.
_ANNOTATION_MARKERS = (
    "corregid",
    "antes apéndice",
    "antes apendice",
    "§6.2",
    "ya no exist",
    "relocaliz",
    "movid",
    "renumera",
    "fusionad",
    "poda de apéndice",
    "poda de apendice",
    "ahora apéndice",
    "ahora apendice",
    "hoy apéndice",
    "hoy apendice",
    "no longer exist",
    "relocated",
    "merged into",
    "note added",
    "obsoleto tras",
    "obsoleta tras",
    "número obsoleto",
    "numero obsoleto",
)
_ANNOTATION_WINDOW = 120

NUCLEO_MD = ROOT / "NUCLEO.md"
SOURCES_DIR = ROOT / "sources"


def _valid_apx_subsections(paper_text: str) -> set[str]:
    # Two heading styles coexist: "### G.1 ..." (markdown headers, most
    # appendices) and "**H.1 (...)** " (bold-prose leads, Apéndice H) — a
    # subsection only counts nonexistent if it matches NEITHER.
    valid = {
        f"{m.group(1)}.{m.group(2)}"
        for m in re.finditer(r"^### ([A-Z])\.(\d+)\b", paper_text, re.MULTILINE)
    }
    valid |= {
        f"{m.group(1)}.{m.group(2)}"
        for m in re.finditer(r"^\*\*([A-Z])\.(\d+)[\s'(]", paper_text, re.MULTILINE)
    }
    return valid


def _cited_apx_subsections(text: str) -> set[str]:
    """Bare citations only — a match with a correction annotation nearby
    (either right after, or right before, e.g. "corregido 2026-08-19, decía
    Apéndice H.12") is a deliberate audit-trail entry, not a live bug."""
    lower = text.lower()
    cited = set()
    for m in APX_SUBSECTION_RE.finditer(text):
        window = lower[max(0, m.start() - _ANNOTATION_WINDOW) : m.end() + _ANNOTATION_WINDOW]
        if any(marker in window for marker in _ANNOTATION_MARKERS):
            continue
        cited.add(f"{m.group(1)}.{m.group(2)}")
    return cited


def _aliased_apx_subsections() -> set[str]:
    """Etiquetas viejas que la tabla de redirecciones sabe resolver.

    Desde 2026-09-03 el proyecto separa el ID estable (UUID anclado en el paper) de la
    etiqueta de display. Cuando una subsección se renumera, los documentos **fechados**
    de `sources/` no se reescriben —falsificaría un registro de un momento—: la cita
    vieja sigue siendo válida porque `manuscript/result-aliases.json` la resuelve. Este
    test acepta esas citas en vez de exigir una anotación manual al lado de cada una.
    """
    import json

    path = PAPER_MD.parent / "result-aliases.json"
    if not path.exists():
        return set()
    aliases = json.loads(path.read_text(encoding="utf-8"))["aliases"]
    return {w for a in aliases.values() for w in a["was"]}


def test_every_cited_apendice_subsection_exists():
    valid = _valid_apx_subsections(PAPER_MD.read_text(encoding="utf-8"))
    valid |= _aliased_apx_subsections()

    errors = []
    files = [NUCLEO_MD, *sorted(SOURCES_DIR.glob("*.md"))]
    for path in files:
        cited = _cited_apx_subsections(path.read_text(encoding="utf-8"))
        for bad in sorted(cited - valid):
            errors.append(f"{path.relative_to(ROOT)}: cites nonexistent Apéndice {bad}")

    assert not errors, (
        f"{len(errors)} reference(s) to Apéndice subsections that don't exist in "
        f"current manuscript/paper.md:\n" + "\n".join(errors)
    )


# --- NUCLEO.md citations, added 2026-10-15 --------------------------------------
# The test above only sees the long form "Apéndice X.N". A reading pass of NUCLEO found
# three more forms of the same drift that it let through: a bare "D.9" (the old Apéndice D
# became L, and D.9 no longer exists), "§5 ítem 9" (the open-problems list left §5 for
# Apéndice N, so the pointer resolved to nothing), and slash citations like "Definición
# 1/8" and "Proposición 6/10", which hedge between two numbers and had gone stale on one
# side (Definición 8 is "estacionario; Nash miope", not the coupled game).
# The whole file is checked, dated entries (§12 onward) included: they keep the
# numbering of their date, but a pointer that no longer resolves must say where the
# content lives today ("§5 ítem 9 —hoy Apéndice N, ítem 9—"), the same audit-trail
# convention the test above accepts. What stays unmechanizable is an existing number
# with the wrong content; naming the result next to its number is what makes that
# visible to a reader (STYLE_GUIDE §XVI).
_BARE_SUBSECTION_RE = re.compile(r"(?<![\w.§/\\-])([A-O])\.(\d+)(?![\d.]*\d)\b")
_ITEM_RE = re.compile(r"(§\s*(\d+)|Apéndice\s+([A-Z]))\s*,?\s*ítem\s+(\d+)")
_SLASH_LABEL_RE = re.compile(
    r"\b(?:Definición|Proposición|Teorema|Lema|Corolario|Observación|Prop\.|Def\.|Obs\.)"
    r"\s+\d+\w*\s*/\s*\d+"
)


def _annotated(lower: str, start: int, end: int) -> bool:
    window = lower[max(0, start - _ANNOTATION_WINDOW) : end + _ANNOTATION_WINDOW]
    return any(marker in window for marker in _ANNOTATION_MARKERS)


def _numbered_items(paper_text: str, heading_re: str) -> set[int]:
    """Top-level numbered list items ("7. **...") between a `## ` heading and the next."""
    m = re.search(heading_re, paper_text, re.MULTILINE)
    if not m:
        return set()
    rest = paper_text[m.end() :]
    nxt = re.search(r"^## ", rest, re.MULTILINE)
    body = rest[: nxt.start()] if nxt else rest
    return {int(n) for n in re.findall(r"^(\d+)\. ", body, re.MULTILINE)}


def _nucleo_citation_errors(text: str, paper_text: str) -> list[str]:
    # Citations by stable id ("[Apéndice N, ítem 9](ref:<uuid>)") are checked by
    # tests/test_doc_refs.py; here only their label is read, as prose, so that an
    # audit-trail note like "hoy [Apéndice N, ítem 10](ref:…)" still counts as annotated.
    text = re.sub(r"\[([^\]\n]+)\]\(ref:[0-9a-f-]{36}\)", r"\1", text)
    text = re.sub(r"\[([^\]\n]+)\]\[[0-9a-f]{8}\]", r"\1", text)
    text = re.sub(r"(?m)^\[[0-9a-f]{8}\]: ref:\S+$", "", text)
    valid = _valid_apx_subsections(paper_text) | _aliased_apx_subsections()
    lower = text.lower()
    line = lambda pos: text.count("\n", 0, pos) + 1  # noqa: E731
    errors = []
    for m in _BARE_SUBSECTION_RE.finditer(text):
        label = f"{m.group(1)}.{m.group(2)}"
        if label not in valid and not _annotated(lower, m.start(), m.end()):
            errors.append(
                f"NUCLEO.md:{line(m.start())}: '{label}' is not a subsection of the paper"
            )
    for m in _ITEM_RE.finditer(text):
        if _annotated(lower, m.start(), m.end()):
            continue
        if m.group(2):
            heading = rf"^## {m.group(2)}\. "
        else:
            heading = rf"^## Apéndice {m.group(3)}\. "
        if int(m.group(4)) not in _numbered_items(paper_text, heading):
            errors.append(
                f"NUCLEO.md:{line(m.start())}: '{m.group(0)}' has no such numbered item in the paper"
            )
    for m in _SLASH_LABEL_RE.finditer(text):
        # "decía «Obs. 11/5»" next to a correction is the record of the old text, not a citation
        if _annotated(lower, m.start(), m.end()):
            continue
        errors.append(
            f"NUCLEO.md:{line(m.start())}: '{m.group(0)}' hedges between two numbers; cite the "
            "one meant, by number and name, or write 'y' if both are meant"
        )
    return errors


def test_nucleo_citations_resolve():
    errors = _nucleo_citation_errors(
        NUCLEO_MD.read_text(encoding="utf-8"), PAPER_MD.read_text(encoding="utf-8")
    )
    assert not errors, (
        f"{len(errors)} citation(s) in NUCLEO.md that don't resolve in the current "
        "paper:\n" + "\n".join(errors)
    )


def test_nucleo_citation_detector_catches_each_form():
    paper = PAPER_MD.read_text(encoding="utf-8")
    for defect in ("ver D.9 y la prueba", "(paper §5 ítem 9)", "la atención (Definición 1/8)"):
        assert _nucleo_citation_errors(f"- **x** — {defect}.\n", paper), defect
    for fine in (
        "Apéndice N, ítem 9",
        "Apéndice L.2",
        "decía H.12, hoy Apéndice N ítem 9",
        "§5 ítem 9 —hoy Apéndice N, ítem 9—",
        'corregido, decía "Obs. 11/5"',
    ):
        assert not _nucleo_citation_errors(f"- **x** — {fine}.\n", paper), fine


# --- 3. §6.4's own table, added 2026-09-05 after the contrarian audit -----------
# §6.4 declares itself a *partition*: "cada Definición, Proposición, Lema,
# Corolario y Observación aparece en exactamente una fila de la tabla, o queda
# fuera de alcance de Coq.Reals por diseño (declarado como tal, no omitido)".
# Tests 1 and 2 audit sources/coq-verification-table.md, never §6.4's own table,
# and that blind spot is how Observación 16 sat in the paper with zero §6.4 rows
# until an adversarial pass looked. The "no omitido" half is mechanizable: every
# numbered result stated in the paper must appear in at least one §6.4 row.

_KIND_SINGULAR = {
    "Definiciones": "Definición",
    "Proposiciones": "Proposición",
    "Teoremas": "Teorema",
    "Lemas": "Lema",
    "Corolarios": "Corolario",
    "Observaciones": "Observación",
    "Hechos": "Hecho",
}
_KINDS = sorted({*_CANON, *_KIND_SINGULAR}, key=len, reverse=True)
# a number token may carry a suffix (5bis, 11bis, 2ter) and/or part specs ("3(i, iii–iv)")
_NUMS_RE = re.compile(
    r"\b(" + "|".join(re.escape(k) for k in _KINDS) + r")\s+"
    r"((?:\d+(?:bis|ter|quater)?(?:\([^)]*\))?)"
    r"(?:\s*(?:,|y|–|-)\s*\d+(?:bis|ter|quater)?(?:\([^)]*\))?)*)"
)
_TOKEN_RE = re.compile(r"(\d+)((?:bis|ter|quater)?)")

# Hechos are imported results, not among the kinds §6.4's own sentence enumerates.
_EXEMPT_KINDS = {"Hecho"}


def _paper_64_rows(text: str) -> list[str]:
    lines = text.splitlines()
    start = next(
        i for i, ln in enumerate(lines) if "partición sobre los resultados numerados" in ln
    )
    rows = []
    for line in lines[start:]:
        stripped = line.strip()
        if stripped.startswith("|") and "---" not in stripped:
            if not stripped.startswith("| Resultado"):
                rows.append(stripped)
        elif rows and not stripped.startswith("|"):
            break
    return rows


def _labels_in_64_table(text: str) -> set[str]:
    labels: set[str] = set()
    for row in _paper_64_rows(text):
        col1 = row.split("|")[1]
        for m in _NUMS_RE.finditer(col1):
            kind = _KIND_SINGULAR.get(m.group(1), _CANON.get(m.group(1), m.group(1)))
            for num, suffix in _TOKEN_RE.findall(m.group(2)):
                labels.add(f"{kind} {num}{suffix}")
            # "Definiciones 1–4" style ranges
            rng = re.match(r"^(\d+)\s*[–-]\s*(\d+)$", m.group(2).strip())
            if rng:
                for n in range(int(rng.group(1)), int(rng.group(2)) + 1):
                    labels.add(f"{kind} {n}")
    return labels


def _results_stated_in_paper(text: str) -> set[str]:
    kinds = "|".join(re.escape(k) for k in _CANON)
    pattern = re.compile(r"^>\s*\*\*(" + kinds + r")\s+(\d+(?:bis|ter|quater)?)", re.M)
    return {
        f"{_CANON[m.group(1)]} {m.group(2)}"
        for m in pattern.finditer(text)
        if _CANON[m.group(1)] not in _EXEMPT_KINDS
    }


def test_paper_64_table_lists_every_numbered_result():
    text = PAPER_MD.read_text(encoding="utf-8")
    stated = _results_stated_in_paper(text)
    covered = _labels_in_64_table(text)
    missing = sorted(stated - covered)
    assert not missing, (
        f"{len(missing)} result(s) stated in manuscript/paper.md with no row in the "
        f"§6.4 verification table, which declares itself a partition over exactly "
        f"these ('declarado como tal, no omitido'):\n  " + "\n  ".join(missing)
    )


def test_every_theory_cited_in_the_paper_has_a_detailed_row():
    """Un `.v` que el paper nombra debe tener fila en la tabla detallada.

    POR QUÉ ESTA GUARDA (2026-09-10). `sources/coq-verification-table.md` es
    per-RESULTADO, no per-archivo: de 149 teorías, 20 son infraestructura que
    legítimamente no aparece ahí, y exigir cobertura total daría 20 falsos
    positivos. Pero un archivo que el paper **cita por su nombre** es otra cosa:
    el lector que lo busque en la tabla detallada tiene que encontrarlo. Se
    encontró así el caso de `ZeroKnowledgeProofSystem.v`, que el paper nombra en
    §6.4 como portador del único `Axiom` de contenido del bundle y que no tenía
    fila.

    Es la misma forma que el hueco de cobertura de `TEST_SUMMARY.md` —un archivo
    citado por algo que nadie documenta— una capa más arriba.
    """
    table = TABLE_MD.read_text(encoding="utf-8")
    paper = PAPER_MD.read_text(encoding="utf-8")
    missing = sorted(
        p.stem
        for p in (ROOT / "coq" / "theories").glob("*.v")
        if f"{p.stem}.v" in paper and p.stem not in table
    )
    assert not missing, (
        f"{len(missing)} teoría(s) que el paper cita por nombre no tienen fila en "
        f"sources/coq-verification-table.md:\n  " + "\n  ".join(missing)
    )


# ---------------------------------------------------------------------------
# Cross-table verdict agreement (2026-09-10)
# ---------------------------------------------------------------------------
#
# POR QUÉ ESTA GUARDA. Una revisión independiente encontró dieciséis
# incoherencias en el proyecto y **seis de las ocho más importantes eran el
# mismo mecanismo**: una corrección de alcance se aplicaba a `manuscript/paper.md`
# —y a la cabecera del `.v`— y `sources/coq-verification-table.md` se quedaba
# con la versión vieja, más optimista. Casos reales de ese día: el Corolario 1
# marcado ⊢ en la tabla y ◐ en §6.4; la Proposición 14 anunciada en la tabla
# como «(i)-(v) todos, incluido (iv), cerrado en su totalidad» mientras §6.4 la
# marca ◐ —y mientras el propio cuerpo de esa fila decía más abajo qué le falta
# a (iv)—.
#
# La dirección importa. Que la tabla detallada sea **más conservadora** que el
# paper no es un defecto: la tabla es per-archivo y puede estar describiendo un
# archivo que cubre parte del resultado. Lo que nunca puede pasar es lo
# contrario: **la tabla declarando más que el paper**. Ese es el sobre-anuncio,
# y es exactamente lo que un lector usa la tabla para chequear. Así que la
# comprobación es asimétrica a propósito.
_VERDICT_RANK = {"∅": 0, "◐": 1, "⊢": 2}

# El sujeto de una fila es lo que su primera columna nombra **al principio**,
# no cualquier resultado que la prosa mencione de paso: la fila de la estabilidad rápida sobre el
# mapa acoplado cita la Definición 7 sin ser una fila sobre la Definición 7.
_SUBJECT_RUN_RE = re.compile(r"^\W*(?:" + "|".join(re.escape(k) for k in _KINDS) + r")\b[^:—|]*")


def _leading_verdict(cell: str) -> str | None:
    """El primer glifo de veredicto de una celda, o None si no declara ninguno."""
    for ch in cell:
        if ch in _VERDICT_RANK:
            return ch
    return None


def _subject_labels(col1: str) -> set[str]:
    """Etiquetas del sujeto de la fila, con su especificación de partes.

    La parte se conserva a propósito: §6.4 marca ∅ la «Proposición 3(ii)» y la
    tabla marca ⊢ la «Proposición 3(i,iii–iv)». Son incisos distintos del mismo
    enunciado y compararlos daría un falso positivo, no un sobre-anuncio.
    """
    run = _SUBJECT_RUN_RE.match(col1.strip())
    if not run:
        return set()
    labels: set[str] = set()
    for m in _NUMS_RE.finditer(run.group(0)):
        kind = _KIND_SINGULAR.get(m.group(1), _CANON.get(m.group(1), m.group(1)))
        for token in re.split(r"\s*(?:,|y|–|-)\s*", m.group(2)):
            tok = _TOKEN_RE.match(token.strip())
            if not tok:
                continue
            part = re.search(r"\([^)]*\)", token)
            labels.add(f"{kind} {tok.group(1)}{tok.group(2)}{part.group(0) if part else ''}")
    return labels


def _paper_64_verdicts(text: str) -> dict[str, str]:
    """label -> glifo, para las filas de §6.4 que nombran UN solo resultado.

    Las filas que agrupan varios ("Proposiciones 13, 16, 17, 18") se saltean: su
    glifo es del grupo, y atribuírselo a cada miembro inventaría veredictos que
    el paper no da.
    """
    out: dict[str, str] = {}
    for row in _paper_64_rows(text):
        cols = row.split("|")
        if len(cols) < 3:
            continue
        labels = _subject_labels(cols[1])
        verdict = _leading_verdict(cols[2])
        if verdict and len(labels) == 1:
            out[labels.pop()] = verdict
    return out


def _table_verdicts(table_text: str) -> dict[str, list[tuple[int, str]]]:
    """label -> [(nº de línea, glifo)] de las filas de la tabla detallada.

    El veredicto es el primer glifo de la **tercera** columna, que es donde esa
    tabla lo pone.
    """
    out: dict[str, list[tuple[int, str]]] = {}
    for lineno, line in enumerate(table_text.splitlines(), 1):
        stripped = line.strip()
        if not stripped.startswith("|") or "---" in stripped:
            continue
        cols = stripped.split("|")
        if len(cols) < 4:
            continue
        verdict = _leading_verdict(cols[3])
        if verdict is None:
            continue
        for label in _subject_labels(cols[1]):
            out.setdefault(label, []).append((lineno, verdict))
    return out


def test_detailed_table_never_claims_more_than_the_paper():
    paper_verdicts = _paper_64_verdicts(PAPER_MD.read_text(encoding="utf-8"))
    table_verdicts = _table_verdicts(TABLE_MD.read_text(encoding="utf-8"))

    overclaims = []
    for label, paper_glyph in sorted(paper_verdicts.items()):
        for lineno, table_glyph in table_verdicts.get(label, []):
            if _VERDICT_RANK[table_glyph] > _VERDICT_RANK[paper_glyph]:
                overclaims.append(
                    f"{label}: §6.4 dice {paper_glyph}, "
                    f"coq-verification-table.md:{lineno} dice {table_glyph}"
                )

    assert not overclaims, (
        f"{len(overclaims)} fila(s) de sources/coq-verification-table.md declaran MÁS "
        f"que §6.4 sobre el mismo resultado. Es el patrón que la revisión "
        f"independiente del 2026-09-10 encontró seis veces: la corrección de alcance "
        f"llegó al paper y no a la tabla. Si el paper es el conservador correcto, "
        f"bajá el glifo de la tabla; si la tabla tiene razón, subí el del paper y "
        f"decí por qué:\n  " + "\n  ".join(overclaims)
    )


# --- 4. the verification table lives in an appendix; §6.4 carries its counts ----------
# Found 2026-10-13 (approachability audit): the table had grown to ~7300 words inside §6.4
# -- 29% of the body, single cells of 680 words -- although the body is meant to carry
# conclusions and §6.4 only the compact summary. It moved to Apéndice O; §6.4 states the
# per-glyph counts, and this keeps them derived from the table instead of typed by hand.

_SUMMARY_RE = re.compile(
    r"de las (\d+) filas, (\d+) están mecanizadas por completo \(⊢\),\s+(\d+) en parte \(◐\) "
    r"y (\d+) no \(∅\)"
)


def test_64_summary_counts_match_the_table():
    sys.path.insert(0, str(ROOT / "analysis"))
    import counts

    text = counts.strip(PAPER_MD.read_text(encoding="utf-8"))
    rows = _paper_64_rows(text)
    glyphs = [row.split("|")[2].strip()[:1] for row in rows]
    m = _SUMMARY_RE.search(text)
    assert m, "§6.4 no longer states the per-glyph row counts in the guarded form"
    said = tuple(int(g) for g in m.groups())
    real = (len(rows), glyphs.count("⊢"), glyphs.count("◐"), glyphs.count("∅"))
    assert said == real, f"§6.4 says {said} (filas, ⊢, ◐, ∅); the table has {real}"


def _ledger_glyph(text: str, label: str) -> str | None:
    """The Apéndice O mark of one result: from its own row, or from a grouped row
    ("Observaciones 1, 2, …") that names it, or —for a result split into parts,
    "Proposición 3(i, iii–iv)" / "Proposición 3(ii)"— the weakest of its parts."""
    found: list[str] = []
    for row in _paper_64_rows(text):
        cols = row.split("|")
        if len(cols) < 3:
            continue
        verdict = _leading_verdict(cols[2])
        if not verdict:
            continue
        for lab in _subject_labels(cols[1]):
            if lab == label or lab.startswith(label + "("):
                found.append(verdict)
    if not found:
        return None
    return min(found, key=_VERDICT_RANK.__getitem__)


def _section_11_results_rows(text: str) -> list[list[str]]:
    sec = text[text.index("### 1.1 ") : text.index("\n## 2. ")]
    start = sec.index("| Resultado | Qué dice | Coq |")
    rows = []
    for line in sec[start:].splitlines()[2:]:
        if not line.startswith("|"):
            break
        rows.append([c.strip() for c in line.strip().strip("|").split("|")])
    return rows


def test_section_11_results_table_matches_apendice_o():
    """§1.1's short table of main results is a second copy of Apéndice O's marks
    (STYLE_GUIDE §XVIII), so it is checked against it, row by row (2026-10-24)."""
    text = PAPER_MD.read_text(encoding="utf-8")
    rows = _section_11_results_rows(text)
    assert len(rows) >= 8, rows
    bad = []
    for cell, _what, mark in rows:
        # the cell also says where the result lives, «Proposición 24 (Apéndice K.13)»
        label = re.match(r"\S+ \d+", cell).group(0)
        real = _ledger_glyph(text, label)
        if real != mark:
            bad.append(f"{label}: §1.1 says {mark}, Apéndice O says {real}")
    assert not bad, "\n".join(bad)


def _inline_mark_mismatches(text: str) -> list[str]:
    """Body parentheticals that give a result's mark, «(Proposición 5, Apéndice B.4, ⊢)»,
    against Apéndice O. Only whole results: a part spec, «Proposición 3(ii)», is skipped."""
    body = text[: text.index("## Apéndice O")]
    kind = r"(Proposición|Observación|Definición|Lema|Corolario|Teorema)"
    bad = []
    for par in re.finditer(r"\(([^()]*(?:\([^()]*\)[^()]*)*)\)", body):
        for seg in par.group(1).split(";"):
            gm = re.search(r",\s*(⊢|◐|∅)\s*$", seg)
            if not gm:
                continue
            for lm in re.finditer(kind + r" (\d+)(\(|[a-z])?", seg):
                if lm.group(3):
                    continue
                label = f"{lm.group(1)} {lm.group(2)}"
                try:
                    real = _ledger_glyph(text, label)
                except AssertionError:
                    continue
                if real is not None and real != gm.group(1):
                    line = body[: par.start()].count("\n") + 1
                    bad.append(
                        f"paper.md:{line}: {label} says {gm.group(1)}, Apéndice O says {real}"
                    )
    return bad


def test_inline_body_marks_match_apendice_o():
    """The body restates marks inline, «(Observación 15, Apéndice M.3, ◐)». On 2026-10-30 an
    independent audit found two that had stayed ◐ after their Apéndice O rows went ⊢: no guard
    compared the inline copies (STYLE_GUIDE §XVIII, a second copy rots)."""
    bad = _inline_mark_mismatches(PAPER_MD.read_text(encoding="utf-8"))
    assert not bad, "\n".join(bad)


def test_inline_mark_detector_is_not_vacuous():
    """Inject the exact defect the audit found and require the detector to see it."""
    text = PAPER_MD.read_text(encoding="utf-8")
    good = "(Observación 15, Apéndice M.3, ⊢)"
    assert good in text, "the probe sentence moved; pick another inline mark"
    injected = text.replace(good, "(Observación 15, Apéndice M.3, ◐)", 1)
    assert any("Observación 15" in b for b in _inline_mark_mismatches(injected))


def _ledger_cross_mark_mismatches(text: str) -> list[str]:
    """Apéndice O rows that quote another row's mark, «(K.14, ◐: …)», against that row."""
    i = text.index("\n## Apéndice O.")
    j = text.index("\n## ", i + 5)
    ledger = text[i:j]
    rows = {}
    for line in ledger.split("\n"):
        m = re.match(r"\| (Apéndice [A-N]\.\d+)[^|]*\| (⊢|◐|∅) \|", line)
        if m:
            rows[m.group(1)] = m.group(2)
    bad = []
    for line in ledger.split("\n"):
        if not line.startswith("|"):
            continue
        for m in re.finditer(r"\((?:Apéndice )?([A-N]\.\d+),\s*(⊢|◐|∅)", line):
            label = "Apéndice " + m.group(1)
            if label in rows and rows[label] != m.group(2):
                own = line.split("|")[1].strip()[:40]
                bad.append(
                    f"Apéndice O, row «{own}»: quotes {label} as {m.group(2)}, its row says {rows[label]}"
                )
    return bad


def test_ledger_rows_quote_each_other_correctly():
    """2026-11-06: K.14 went to ⊢ and Teorema 1's row still said «(K.14, ◐: mecanizada en alcance
    escalar)». The inline guard reads the body and numbered results only; this reads the ledger."""
    bad = _ledger_cross_mark_mismatches(PAPER_MD.read_text(encoding="utf-8"))
    assert not bad, "\n".join(bad)


def test_ledger_cross_mark_detector_is_not_vacuous():
    text = PAPER_MD.read_text(encoding="utf-8")
    good = "(K.14, ⊢ en $\\mathbb R^n$"
    assert good in text, "the probe moved; pick another cross-row mark"
    injected = text.replace(good, "(K.14, ◐ en $\\mathbb R^n$", 1)
    assert any("K.14" in b for b in _ledger_cross_mark_mismatches(injected))


def _coq_definers() -> dict[str, set[str]]:
    defs: dict[str, set[str]] = {}
    for d in ("theories", "theories_native"):
        for f in (ROOT / "coq" / d).glob("*.v"):
            src = f.read_text(encoding="utf-8")
            for m in re.finditer(
                r"^\s*(?:Theorem|Lemma|Corollary|Definition|Fixpoint|Proposition|Fact|Remark)\s+(\w+)",
                src,
                re.M,
            ):
                defs.setdefault(m.group(1), set()).add(f.name)
    return defs


def _rows_citing_a_lemma_without_its_file(text: str) -> list[str]:
    """Apéndice O rows that name a Coq theorem but not the file that holds it. A name defined
    in several files is skipped: the row's own file list has to disambiguate it."""
    defs, bad = _coq_definers(), []
    for row in _paper_64_rows(text):
        files = set(re.findall(r"(\w+\.v)\b", row))
        for name in re.findall(r"`(\w+)`", row):
            owners = defs.get(name, set())
            if len(owners) == 1 and not owners & files:
                bad.append(f"{row.split('|')[1].strip()[:40]}: `{name}` without `{min(owners)}`")
    return bad


def test_apendice_o_rows_name_the_file_of_each_theorem():
    """The reading guide promises that each Apéndice O row names the file and the theorem. On
    2026-10-30 a second independent audit found the Observaciones 11/19 row citing four lemmas
    with no file; a sweep then found 48 such citations in 16 rows. A reader with a theorem name
    and no file has to grep two directories to check a mark."""
    bad = _rows_citing_a_lemma_without_its_file(PAPER_MD.read_text(encoding="utf-8"))
    assert not bad, "\n".join(bad)


def test_row_file_detector_is_not_vacuous():
    text = PAPER_MD.read_text(encoding="utf-8")
    probe = "`proposicion1_bridge` de `AutomatonBridgeSampledChain.v`"
    assert probe in text, "the probe citation moved; pick another"
    injected = text.replace(probe, "`proposicion1_bridge`").replace(
        "AutomatonBridgeSampledChain.v", "OtherFile.v"
    )
    assert any("proposicion1_bridge" in b for b in _rows_citing_a_lemma_without_its_file(injected))


def test_verification_table_is_not_in_the_body():
    text = PAPER_MD.read_text(encoding="utf-8")
    table_at = text.index("partición sobre los resultados numerados")
    body_end = text.index("\n## Apéndice A.")
    assert table_at > body_end, (
        "the verification table is back in the body; it belongs in Apéndice O"
    )


# --- 5. NUCLEO's glyphs never claim more than Apéndice O (2026-11-06) ----------------------
# The committee read found «criterio local (⊢, [Teorema 1][…])» in NUCLEO while Apéndice O
# marks Teorema 1 ◐. The overclaim test above compares the supplementary table only, and
# test_doc_refs checks NUCLEO's labels, not its marks.
_NUCLEO_MARK_RE = re.compile(r"\(([⊢◐∅])[^()\[\]]{0,60}?\[([^\]]+)\]\[[0-9a-f]{8}\]")


def nucleo_overclaims(nucleo: str, paper_text: str) -> list[str]:
    paper_verdicts = _paper_64_verdicts(paper_text)
    out = []
    for m in _NUCLEO_MARK_RE.finditer(nucleo):
        glyph, label = m.group(1), m.group(2).strip()
        if label in paper_verdicts and _VERDICT_RANK[glyph] > _VERDICT_RANK[paper_verdicts[label]]:
            out.append(
                f"NUCLEO.md:{nucleo.count(chr(10), 0, m.start()) + 1}: {label} {glyph}, Apéndice O {paper_verdicts[label]}"
            )
    return out


def test_nucleo_marks_never_claim_more_than_the_paper():
    bad = nucleo_overclaims(
        (ROOT / "NUCLEO.md").read_text(encoding="utf-8"), PAPER_MD.read_text(encoding="utf-8")
    )
    assert not bad, "\n".join(bad)


def test_nucleo_mark_detector_is_not_vacuous():
    paper = PAPER_MD.read_text(encoding="utf-8")
    assert nucleo_overclaims("- **criterio local (⊢, [Teorema 1][d3eedbcc])**", paper)
    assert not nucleo_overclaims("- **criterio local (◐, [Teorema 1][d3eedbcc])**", paper)


_SECTION_SUBJECT = re.compile(r"\W*(Apéndice [A-N]\.\d+|§\d+\.\d+)(?!\d)")


def _section_overclaims(paper_text: str, table_text: str) -> list[str]:
    """Rows of the detailed table whose subject is «Apéndice X.n» or «§n.n» and whose glyph is
    stronger than that subject's Apéndice O row. A row about one mechanized piece of a ◐ subsection
    says «(pieza)» after the subject and is exempt."""
    i = paper_text.index("\n## Apéndice O.")
    j = paper_text.index("\n## ", i + 5)
    ledger = {}
    for line in paper_text[i:j].split("\n"):
        m = re.match(r"\| ((?:Apéndice [A-N]\.\d+|§\d+\.\d+)[^|]*?) \| (⊢|◐|∅) \|", line)
        if m:
            ledger.setdefault(_SECTION_SUBJECT.match(m.group(1)).group(1), m.group(2))
    bad = []
    for n, line in enumerate(table_text.split("\n"), 1):
        cols = line.split("|")
        if not line.startswith("|") or len(cols) < 4 or "(pieza)" in cols[1]:
            continue
        m = _SECTION_SUBJECT.match(cols[1])
        g = re.match(r"\s*(⊢|◐|∅)", cols[3])
        if m and g and m.group(1) in ledger:
            if _VERDICT_RANK[g.group(1)] > _VERDICT_RANK[ledger[m.group(1)]]:
                bad.append(
                    f"coq-verification-table.md:{n}: {m.group(1)} says {g.group(1)}, Apéndice O {ledger[m.group(1)]}"
                )
    return bad


def test_section_subject_rows_never_claim_more_than_the_ledger():
    """2026-11-07 (comité, ronda 3): rows about «Apéndice K.1», K.3, K.13 and §4.4 said ⊢ where
    Apéndice O says ◐. The guard above reads only numbered results, so it never compared them."""
    bad = _section_overclaims(
        PAPER_MD.read_text(encoding="utf-8"), TABLE_MD.read_text(encoding="utf-8")
    )
    assert not bad, "\n".join(bad)


def test_section_subject_detector_is_not_vacuous():
    table = TABLE_MD.read_text(encoding="utf-8")
    injected = table.replace("| ◐ (la mitad espectral ⊢)", "| ⊢ (la mitad espectral ⊢)", 1)
    assert injected != table
    assert any(
        "Apéndice K.1" in b
        for b in _section_overclaims(PAPER_MD.read_text(encoding="utf-8"), injected)
    )


def ledger_rows_without_a_file(text: str) -> list[str]:
    i = text.index("\n## Apéndice O.")
    j = text.index("\n## ", i + 5)
    out = []
    for line in text[i:j].split("\n"):
        cells = [c.strip() for c in line.split("|")]
        if (
            len(cells) >= 4
            and cells[2] in ("⊢", "◐")
            and not re.search(r"`[A-Za-z0-9_]+\.v`", line)
        ):
            out.append(cells[1][:60])
    return out


def test_every_mechanized_ledger_row_names_its_file():
    """The refutation goes down one layer at a time (STYLE_GUIDE §XXV): from a result to its
    Apéndice O row, and from the row to the Coq file. On 2026-11-07 (comité, ronda 3) 28 rows marked
    ⊢ or ◐ named no file, and the reader of the paper could not get from the row to the theorem."""
    bad = ledger_rows_without_a_file(PAPER_MD.read_text(encoding="utf-8"))
    assert not bad, "\n".join(bad)


def test_ledger_file_detector_is_not_vacuous():
    sample = "\n## Apéndice O. x\n| Resultado | Marca | Eslabón |\n|---|---|---|\n| Lema 9 | ⊢ | prosa |\n\n## Fin\n"
    assert ledger_rows_without_a_file(sample) == ["Lema 9"]
