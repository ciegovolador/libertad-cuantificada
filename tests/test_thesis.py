"""The thesis uses each word of the lower layers in that word's own sense (2026-11-07).

The thesis (README, the `<!-- tesis -->` block; reviews/division/estrategia-editorial-2026-11-06.md
§9) is the bridge between the divulgation layer and the volumes, so a reader who steps down must
find each word meaning the same thing. Its first «es» version said «la derivada del acoplamiento»,
and an adversarial read found that «acoplamiento» is γ = u'(v) in Definición 3 and volumes 1–2. The
derivative of the coupling there is u''(v), a second derivative, and the thesis read wrong at its
first technical word. `TERMS` in tests/test_series_symbols.py already registered that sense; nothing
compared the thesis with it.

Rule: a word registered in `TERMS` may appear in the thesis only if `THESIS_SENSES` declares the
sense it is used in, and that sense is one of the registered ones.
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "analysis"))
sys.path.insert(0, str(ROOT / "tests"))
from test_series_symbols import TERMS  # noqa: E402

import build_volumes_web as bv  # noqa: E402

# word in the thesis -> the registered sense it is used in
THESIS_SENSES = {
    "regla": "tabla de un autómata: el valor de cada vecindario",
    "lectura": "b, lo que devuelve la atención",
}


def sense_problems(thesis: str) -> list[str]:
    low = thesis.lower()
    out = []
    for term, senses in TERMS.items():
        if not re.search(rf"\b{re.escape(term)}(?:s|es)?\b", low):
            continue
        used = THESIS_SENSES.get(term)
        if used is None:
            out.append(
                f"«{term}» is used in the thesis with no declared sense; registered: {set(senses.values())}"
            )
        elif used not in senses.values():
            out.append(
                f"«{term}»: the thesis uses it as «{used}», registered only as {set(senses.values())}"
            )
    return out


def test_the_thesis_uses_each_registered_word_in_its_own_sense():
    bad = sense_problems(bv.thesis())
    assert not bad, "\n".join(bad)


def test_the_sense_detector_is_not_vacuous():
    first = "La libertad es la derivada del acoplamiento entre la persona y su entorno."
    assert any("acoplamiento" in b for b in sense_problems(first))
    assert any("sensibilidad" in b for b in sense_problems("su sensibilidad a una celda"))
    assert not sense_problems("Las reglas de un autómata dan un ejemplo.")
