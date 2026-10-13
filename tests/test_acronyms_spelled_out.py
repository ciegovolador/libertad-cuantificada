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
    "EDO": r"ecuaci[oó]n diferencial ordinaria",
    "EMA": r"media m[oó]vil exponencial",
    "LQ": r"lineal-cuadr[aá]tic",
    "AC": r"aut[oó]mata celular",
    "WASM": r"WebAssembly",
    "RR1": r"Reina Roja escalar",
    "RR2": r"Reina Roja rotacional",
    "GAN": r"generativa adversarial|Generative Adversarial",
    "SGA": r"Symplectic Gradient|Simpl[eé]ctico",
    "MLP": r"perceptr[oó]n multicapa",
    "KL": r"Kullback",
    "USP": r"uniform(ly)? self-predict",
    "DPO": r"Direct Preference",
    "TVM": r"Teorema del Valor Medio",
    "LOLA": r"Opponent-Learning",
    "LTF": r"linear threshold|funci[oó]n umbral lineal",
    "NFL": r"No.Free.Lunch",
    "RSI": r"[Aa]uto-mejora recursiva|recursive self-improvement",
    "SPRT": r"Sequential Probability",
    "BERT": r"Bidirectional Encoder",
    "RL": r"aprendizaje por refuerzo",
    "MRS": r"Mazumdar",
    "SVD": r"valores singulares",
    "TFC": r"Teorema Fundamental del C[aá]lculo",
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


def _plain_body() -> str:
    text = (ROOT / "manuscript" / "paper.md").read_text(encoding="utf-8")
    body = text[: text.index("## Referencias")]
    body = re.sub(r"<!--.*?-->", " ", body, flags=re.S)
    body = re.sub(r"\$\$.*?\$\$", " ", body, flags=re.S)
    body = re.sub(r"\$[^$]*\$", " ", body)
    body = re.sub(r"`[^`]*`", " ", body)
    body = re.sub(r"\]\([^)]*\)", "]", body)
    body = re.sub(r"https?://\S+", " ", body)
    body = re.sub(r"^\s*>+\s?", "", body, flags=re.M)
    body = body.replace("*", "")
    return re.sub(r"\s+", " ", body)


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
        near = text[max(0, m.start() - window): m.end() + window]
        if not re.search(ACRONYMS[tok], near, re.I):
            bad.append(f"{tok}: first use not spelled out: …{text[max(0, m.start()-80): m.end()+80]}…")
    return bad


def test_every_acronym_is_spelled_out_at_first_use():
    bad = orphan_acronyms(_plain_body())
    assert not bad, "\n".join(bad)


def test_acronym_detector_is_not_vacuous():
    assert orphan_acronyms("con las copias EMA vivas sigue abierta, " + "x " * 400 + "media móvil exponencial")
    assert not orphan_acronyms("la media móvil exponencial (EMA) del jugador")
    assert orphan_acronyms("un ZZQ nuevo")
