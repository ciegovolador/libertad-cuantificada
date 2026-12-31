"""The academic layer read as an article and companion monographs (author, 2026-11-13).

`analysis/monographs.py` declares the pieces; the paper stays one source and one numbering. These checks
keep the partition exact and the companions separable.
"""

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "analysis"))
import monographs as m  # noqa: E402

PAPER = m.PAPER.read_text(encoding="utf-8")

# Citations between monographs, measured 2026-11-13. Only go down: a monograph that leans more on
# another is less a companion of the article and more a chapter of the other.
# Three lowered on 2026-11-25, after the octava L–N cuts moved Apéndice N, ítem 11 into L.4.
CROSS_CEILING = {
    ("lecturas", "juego-lento"): 23,
    ("reglas-de-automatas", "juego-lento"): 19,
    ("juego-lento", "reglas-de-automatas"): 18,
    ("lecturas", "reglas-de-automatas"): 14,
    ("reglas-de-automatas", "lecturas"): 1,
    ("juego-lento", "instancia-medida"): 2,
    ("juego-lento", "lecturas"): 2,
    ("instancia-medida", "juego-lento"): 1,
}


def test_every_word_belongs_to_exactly_one_piece():
    """The partition, not the built text: the article also reprints the reference list, whose home is the
    apparatus, and the paper's own front matter belongs to no piece."""
    spans = m.sections(PAPER)
    start = min(a for a, _ in spans.values())
    assert sum(len(PAPER[a:b].split()) for a, b in spans.values()) == len(PAPER[start:].split())
    assert PAPER[:start].startswith("---\n") and PAPER[:start].count("\n---\n") == 1
    for key in m.sections(PAPER):
        m.piece_of(key)  # raises if a section (a new appendix) has no piece


def test_every_piece_has_a_reader_and_a_promise():
    for name, p in m.PIECES.items():
        assert p["reader"] and p["promise"] and p["title"], name


def test_monographs_do_not_lean_more_on_each_other():
    now = m.cross_citations(PAPER)
    worse = {k: (v, CROSS_CEILING.get(k, 0)) for k, v in now.items() if v > CROSS_CEILING.get(k, 0)}
    assert not worse, f"(today, ceiling): {worse}"


def test_a_new_appendix_without_a_piece_fails():
    fake = PAPER.replace("## Referencias", "## Apéndice P. Nuevo\n\nTexto.\n\n## Referencias", 1)
    try:
        [m.piece_of(k) for k in m.sections(fake)]
    except KeyError:
        return
    raise AssertionError("an appendix with no piece passed")


def test_each_monograph_restates_what_it_relies_on(tmp_path, monkeypatch):
    """Self-contained means it restates, it doesn't point (editorial-review §3; author's question,
    2026-11-13). Each statement the monograph relies on is cut from the paper into its source."""
    monkeypatch.setattr(m, "OUT", tmp_path)
    m.write_sources(PAPER)
    for name in m.MONOGRAPHS:
        built = (tmp_path / f"{name}.md").read_text(encoding="utf-8")
        for label in m.relied_on(name, PAPER):
            block = m.statement_block(label, PAPER)
            assert block, f"{label}: no statement block found in the paper"
            assert block in built, f"{name} relies on {label} and does not restate it"
    assert "Definición 1" in m.relied_on("juego-lento", PAPER)


def test_a_monograph_restates_the_prose_that_defines_its_objects():
    """Edition-1 read, 2026-11-19: juego-lento used F, lambda', mu' and beta on every page, and they are
    defined in §2.2 prose, which no numbered statement carries, so «Lo que usa» never restated them."""
    for name in m.MONOGRAPHS:
        built = m.source_text(name, PAPER)
        for num in m.PIECES[name].get("restates", []):
            assert m.body_subsection(num, PAPER) in built, f"{name} does not restate §{num}"
    used = m.source_text("juego-lento", PAPER).split("## Lo que usa del artículo", 1)[1]
    used = used.split("\n## ", 1)[0]
    for symbol in ("\\lambda'", "\\mu'", "\\beta_P", "$F$"):
        assert symbol in used, f"juego-lento uses {symbol} and its «Lo que usa» does not define it"


def test_the_article_has_one_front_matter_and_its_references():
    """Edition-1 read 01, 2026-11-19: the article copied the paper's own front matter after its door (two
    titles, one with an old date), and it shipped no reference list, so its author-year citations and its
    «Apéndice O» pointed outside the piece."""
    built = m.source_text("articulo", PAPER)
    assert built.count("title:") == 1
    assert "## Referencias" in built
    assert "Aparato" in built.split("## Qué promete", 1)[1].split("\n## ", 1)[0]


def test_a_restated_statement_brings_the_definitions_it_cites():
    """Edition-1 read 04, 2026-11-19: juego-lento restated Definición 4, which cites Definición 3, without it."""
    for name in m.MONOGRAPHS:
        used = set(m.relied_on(name, PAPER))
        for label in list(used):
            block = m.statement_block(label, PAPER) or ""
            for d in set(__import__("re").findall(r"Definición \d+", block)):
                if m.piece_of_label(d, PAPER) == "articulo":
                    assert d in used, f"{name}: {label} cites {d}, which it does not restate"
