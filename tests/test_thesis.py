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
    "giro": "las reglas dan vueltas sin llegar: autovalores complejos de J",
    "paisaje": "la parte simétrica de J, con pozos y lomas",
    "duda": "la temperatura: cuánto reparte la atención entre lo que se parece",
}

# the thesis's image words: each must be declared above and land in a volume with that sense
IMAGE_WORDS = ("paisaje", "giro", "duda", "lectura", "regla")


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


def landing_problems(volumes: dict[int, str]) -> list[str]:
    out = []
    for word in IMAGE_WORDS:
        sense = THESIS_SENSES.get(word)
        if sense is None:
            out.append(f"«{word}» is an image word of the thesis with no declared sense")
            continue
        owners = [v for v, s in TERMS.get(word, {}).items() if s == sense]
        if not any(re.search(rf"\b{word}", volumes.get(v, "").lower()) for v in owners):
            out.append(f"«{word}» does not land: no volume among {owners} uses it")
    return out


def _volumes() -> dict[int, str]:
    vols = {}
    for p in sorted((ROOT / "manuscript").glob("volumen-*.md")):
        vols[int(re.match(r"volumen-(\d+)-", p.name).group(1))] = p.read_text(encoding="utf-8")
    return vols


def test_every_image_word_of_the_thesis_lands_in_its_volume():
    """2026-11-07: «paisaje», «duda» appeared in no volume, and «giro» meant another thing there,
    so a reader stepping down from the thesis found nowhere to land (comité, ronda 3)."""
    bad = landing_problems(_volumes())
    assert not bad, "\n".join(bad)


def test_the_landing_detector_is_not_vacuous():
    assert any("paisaje" in b for b in landing_problems({4: "sin la palabra"}))
