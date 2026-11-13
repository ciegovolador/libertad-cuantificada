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
CROSS_CEILING = {
    ("lecturas", "juego-lento"): 26,
    ("reglas-de-automatas", "juego-lento"): 19,
    ("juego-lento", "reglas-de-automatas"): 18,
    ("lecturas", "reglas-de-automatas"): 15,
    ("reglas-de-automatas", "lecturas"): 2,
    ("juego-lento", "instancia-medida"): 2,
    ("juego-lento", "lecturas"): 2,
    ("instancia-medida", "juego-lento"): 1,
}


def test_every_word_belongs_to_exactly_one_piece():
    assert sum(len(m.text_of(n, PAPER).split()) for n in m.PIECES) == len(PAPER.split())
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

