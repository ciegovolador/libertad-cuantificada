"""STYLE_GUIDE §XI, mechanized: every acronym in the paper is spelled out at its first use.

§XI ("Contra las Siglas Huérfanas") was written after (H2)-(H4), RR1/RR2 and TTT had piled up
unexplained. It stayed a written rule, and by 2026-10-13 twelve more had accumulated: EMA used
in §1.1 but expanded only in §2.2; GAN and RL in §5 before §6.2; MLP, KL, LTF, KKL, QK/OV,
LLM, PSD, SVD, IVT and "DE" (desviación estándar) never expanded at all.

The rule checked here:
- every acronym-like token in the paper body (outside math, code, links and comments) is
  either registered in ACRONYMS with the words that spell it out, or explicitly exempt;
- around its FIRST use (a window on both sides, since "(EMA, *Exponential Moving Average*)"
  and "media móvil exponencial (EMA)" both count) those words appear.
An unregistered acronym fails, so a new one arrives as a red test with a decision to make.
"""

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

ACRONYMS = {
    "WASM": r"WebAssembly",
    "GAN": r"generativa adversarial|Generative Adversarial",
    "SGA": r"Symplectic Gradient|Simpl[eé]ctico",
    "MLP": r"perceptr[oó]n multicapa",
    "KL": r"Kullback",
    "USP": r"uniform(ly)? self-predict",
    "DPO": r"Direct Preference",
    "LOLA": r"Opponent-Learning",
    "LTF": r"linear threshold|funci[oó]n umbral lineal",
    "NFL": r"No.Free.Lunch",
    "RSI": r"[Aa]uto-mejora recursiva|recursive self-improvement",
    "SPRT": r"Sequential Probability",
    "BERT": r"Bidirectional Encoder",
    "RL": r"aprendizaje por refuerzo",
    "SVD": r"valores singulares",
    "QK": r"consulta.clave",
    "OV": r"salida.valor",
    "LLM": r"modelo de lenguaje grande",
    "SOS": r"Stable Opponent",
    "ESS": r"evolutivamente estable",
    "SP": r"self-predicting",
    "TC": r"circuitos de umbral",
}
# Not acronyms of a concept: Roman numerals, a DOI fragment, an emphasised word, the halves of
# "AM-GM", a file format, table-row codes (F1-F8, named in their own table column, which §XI
# exempts), and Benaïm's hypothesis labels A1/A2 (glossed where used).
EXEMPT = {"II", "III", "IV", "XIX", "FALSA", "BF03007664", "AM", "GM", "JSON", "A1", "A2"} | {
    f"F{i}" for i in range(1, 9)
}

TOKEN = re.compile(r"(?<![A-Za-zÁÉÍÓÚáéíóúñ0-9])([A-Z][A-Z0-9]+)(?![A-Za-záéíóúñ0-9])")


def _clean(text: str) -> str:
    text = re.sub(r"<!--.*?-->", " ", text, flags=re.S)
    text = re.sub(r"\$\$.*?\$\$", " ", text, flags=re.S)
    text = re.sub(r"\$[^$]*\$", " ", text)
    text = re.sub(r"`[^`]*`", " ", text)
    text = re.sub(r"\]\([^)]*\)", "]", text)
    text = re.sub(r"https?://\S+", " ", text)
    text = re.sub(r"^\s*>+\s?", "", text, flags=re.M)
    text = text.replace("*", "")
    return re.sub(r"\s+", " ", text)


def _plain_body() -> str:
    text = (ROOT / "manuscript" / "paper.md").read_text(encoding="utf-8")
    return _clean(text[: text.index("## Referencias")])


def orphan_acronyms(text: str, window: int = 300) -> list[str]:
    bad = []
    seen = set()
    for m in TOKEN.finditer(text):
        tok = m.group(1)
        if tok in seen or tok in EXEMPT:
            continue
        seen.add(tok)
        if tok not in ACRONYMS:
            bad.append(f"{tok}: not registered (add its spelled-out form, or exempt it)")
            continue
        near = text[max(0, m.start() - window) : m.end() + window]
        if not re.search(ACRONYMS[tok], near, re.I):
            bad.append(
                f"{tok}: first use not spelled out: …{text[max(0, m.start() - 80) : m.end() + 80]}…"
            )
    return bad


def test_every_acronym_is_spelled_out_at_first_use():
    bad = orphan_acronyms(_plain_body())
    assert not bad, "\n".join(bad)


def test_acronym_detector_is_not_vacuous():
    assert orphan_acronyms(
        "una GAN con pasos desbalanceados, " + "x " * 400 + "red generativa adversarial"
    )
    assert not orphan_acronyms("una red generativa adversarial (GAN) con pasos desbalanceados")
    assert orphan_acronyms("un ZZQ nuevo")


# --- project abbreviations are written out, not just spelled out once ----------------------
# Found 2026-10-13 (approachability audit): spelling an acronym out at its first use was not
# enough. "EDO" was expanded once at line 116 and then used bare 73 times, as far as line 6970;
# EMA 46 times, LQ 21, AC 34. A reader who meets "LQ" three thousand lines later cannot recover
# it. The rule is now: an acronym stays only if it is the name a reader would search for in
# the cited literature (GAN, BERT, SGA, LOLA, DPO, MLP, KL, SPRT, the USP of Weinberger and
# Shayevitz...), spelled out at first use; abbreviations this project coined, or of general
# mathematics, are written out every time.
WRITTEN_OUT = {
    "EDO": "ecuación diferencial / ecuación lenta",
    "EMA": "copia lenta / media móvil",
    "LQ": "lineal-cuadrático",
    "AC": "autómata (celular)",
    "RR1": "Reina Roja escalar",
    "RR2": "Reina Roja rotacional",
    "TVM": "teorema del valor medio",
    "TFC": "teorema fundamental del cálculo",
    "MRS": "Mazumdar, Ratliff y Sastry",
}


def _plain_body_and_supplement() -> str:
    text = (ROOT / "manuscript" / "paper.md").read_text(encoding="utf-8")
    return _plain_body() + " " + _clean(text[text.index("## Material suplementario") :])


def _strip_math(text: str) -> str:
    # Inline math only; a JS template placeholder `${...}` is not math and must stay visible.
    return re.sub(r"(?<!\$)\$(?!\{)[^$\n]*?\$(?!\{)", " ", text)


def written_out_violations(text: str) -> list[str]:
    return [
        f"{m.group(1)} -> escribir «{WRITTEN_OUT[m.group(1)]}»: …{text[max(0, m.start() - 60) : m.end() + 60]}…"
        for m in TOKEN.finditer(text)
        if m.group(1) in WRITTEN_OUT
    ]


def test_project_abbreviations_are_written_out():
    bad = written_out_violations(_plain_body_and_supplement())
    assert not bad, "\n".join(bad)


def test_written_out_detector_is_not_vacuous():
    assert written_out_violations("sobre la EDO lenta del caso LQ")
    assert not written_out_violations("sobre la ecuación lenta del caso lineal-cuadrático")
    assert not written_out_violations(_strip_math("el mapa $F_{AC}$ del autómata"))
    assert written_out_violations(_strip_math("`${n} AC fijos en ${t}`"))


# The same rule for the text readers see on the site. Found 2026-10-13 by the retraction sweep
# that followed the paper's write-out: the periodic-table page (rendered from
# sources/tabla-periodica-extensiva.md) still said "1 AC fijo", and the labs "AC blando",
# "Juego LQ". Code identifiers (AC1D, data-tab="ac1d") do not match the token boundary.
PAGE_SOURCES = (
    sorted((ROOT / "analysis").glob("build_*lab*.py"))
    + [
        ROOT / "analysis" / n
        for n in (
            "build_portada.py",
            "build_web.py",
            "build_mapa.py",
            "build_tabla.py",
            "nav_map.py",
        )
    ]
    + [ROOT / "MAPA_CONCEPTUAL.md", ROOT / "sources" / "tabla-periodica-extensiva.md"]
)


def test_page_sources_write_out_project_abbreviations():
    bad = []
    for path in PAGE_SOURCES:
        for n, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
            for m in TOKEN.finditer(_strip_math(line)):
                if m.group(1) in WRITTEN_OUT:
                    bad.append(f"{path.relative_to(ROOT)}:{n}: {m.group(1)}")
    assert not bad, "\n".join(bad)
