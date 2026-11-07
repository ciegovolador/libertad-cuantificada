"""The paper's voice (STYLE_GUIDE §XXIV): third person, describing, verbs and nouns.

2026-10-30, the author: the paper speaks in the third person, never the second; it describes
and does not persuade; it uses verbs and nouns and does not evaluate with adjectives. The labs
are a different use and may address the reader. These checks hold the paper and the texts that
present the work (README, reading guide, CITATION, every series volume) to the rule.

Validated by reading the matches: the paper's first "tu"/"ti" hits were inside formulas, and
the French titles of the bibliography end in "-és", so formulas, code and the reference list
are stripped before looking.
"""

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

SECOND = re.compile(
    r"\b(vos|sos|tú|te|tu|tus|ti|contigo|usted|ustedes|tuy[oa]s?|"
    r"podés|querés|tenés|sabés|hacés|usás|elegís|sentís|necesitás|"
    r"mirá|probá|arrastrá|copiá|corré|agregá|abrí|buscá|borrá|fijate|imaginá|"
    r"empezá|elegí|jugá|dibujá|hacé|citá|leé)\b",
    re.I,
)
FIRST = re.compile(r"\b(yo|me|mi|mis|mí|conmigo|puedo|soy|tengo|elijo|sigo)\b", re.I)
EVALUATIVE = re.compile(
    r"\b(crucial(?:es)?|profund[oa]s?|profundamente|notable(?:s|mente)?|sorprendente(?:s|mente)?|"
    r"elegante(?:s|mente)?|poderos[oa]s?|impresionante(?:s)?|extraordinari[oa]s?|"
    r"revolucionari[oa]s?|brillante(?:s)?|fascinante(?:s)?|interesante(?:s)?|increíble(?:s|mente)?|"
    r"maravillos[oa]s?|obviamente|claramente|evidentemente|realmente|verdaderamente|"
    r"genuinamente|importante(?:s)?|novedos[oa]s?|innovador(?:a|es|as)?|legendari[oa]s?|"
    r"espectacular(?:es)?|simplemente|perfectamente)\b",
    re.I,
)


def prose(text: str) -> str:
    """The text a reader reads as sentences: no formulas, code, comments or reference list."""
    for marker in ("\n## Referencias", "\n## Material suplementario"):
        if marker in text:
            text = text[: text.index(marker)]
    text = re.sub(r"(?s)\$\$.*?\$\$", " ", text)
    text = re.sub(r"\$[^$\n]*\$", " ", text)
    text = re.sub(r"(?s)```.*?```", " ", text)
    text = re.sub(r"`[^`\n]*`", " ", text)
    text = re.sub(r"(?s)<!--.*?-->", " ", text)
    text = re.sub(r"https?://\S+", " ", text)
    text = re.sub(r"(?m)^\[[0-9a-f]{8}\]:.*$", " ", text)  # generated link definitions
    # technical names, not evaluations: deep learning, deep equilibrium models
    text = re.sub(r"(?i)(aprendizaje|equilibrio) profundo", " ", text)
    return text


def person_hits(text: str) -> list[str]:
    t = prose(text)
    found = [m.group(0) for m in SECOND.finditer(t)] + [m.group(0) for m in FIRST.finditer(t)]
    return [w for w in found if not (len(w) > 1 and w.isupper())]  # SOS, TU: acronyms


def _presenting() -> dict[str, str]:
    paths = [ROOT / "README.md", ROOT / "manuscript" / "GUIA_DE_LECTURA.md", ROOT / "CITATION.cff"]
    paths += sorted((ROOT / "manuscript").glob("volumen-*.md"))
    return {p.name: p.read_text(encoding="utf-8") for p in paths}


PAPER = (ROOT / "manuscript" / "paper.md").read_text(encoding="utf-8")


def test_paper_speaks_in_the_third_person():
    hits = person_hits(PAPER)
    assert not hits, hits


def test_texts_presenting_the_work_speak_in_the_third_person():
    bad = {n: h for n, t in _presenting().items() if (h := person_hits(t))}
    assert not bad, bad


# The editorial pass of 2026-10-30 removed the paper's 17 evaluative words (8 «genuinamente»,
# 3 «perfectamente», 2 «realmente», 2 «simplemente», «la razón profunda», «el más importante»).
# The ceiling is zero; «aprendizaje profundo» and «equilibrio profundo» are names.
PAPER_EVALUATIVE_CEILING = 0


def test_paper_evaluative_words_do_not_grow():
    hits = EVALUATIVE.findall(prose(PAPER))
    assert len(hits) <= PAPER_EVALUATIVE_CEILING, (len(hits), hits)


def test_presenting_texts_do_not_evaluate():
    bad = {n: h for n, t in _presenting().items() if (h := EVALUATIVE.findall(prose(t)))}
    assert not bad, bad


def test_voice_detectors_are_not_vacuous():
    assert person_hits("Si querés comprobar algo vos, corré el script.")
    assert person_hits("¿puedo seguir siendo yo mientras lo intento?")
    assert not person_hits("¿puede el jugador seguir siendo uno mismo? La matriz $W_{tu}$ es $ti$.")
    assert not person_hits("la convergencia SOS (Stable Opponent Shaping)")
    assert EVALUATIVE.findall("un resultado profundo y realmente notable")
    assert not EVALUATIVE.findall("una regla lineal, balanceada y admisible")
