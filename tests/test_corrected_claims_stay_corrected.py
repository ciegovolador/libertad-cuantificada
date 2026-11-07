"""Claims the project corrected must not come back with the voice that carried them.

The 2026-10-30 split plan recovers the register of the first drafts (af11d5a, 92e370a,
ae06e4f): short sentences, the thesis in one line, aphorisms. Those drafts also carried claims
that later turned out false or overstated, and a tone recovered by imitation brings its
sentences back with it. The same day an editorial read found one such claim still live in
Apéndice F: «la conexión residual es la versión suave» of the automaton's replacement. Read
from Definición 1 they are two wirings of one read b(T), with different fixed points (b = p
and b = 0); the family that does contain replacement is K.3's damped p + α(b − p) at α = 1.

Each pattern below is the exact wording of a corrected claim. It is checked against the paper
and every extract written for the series (manuscript/*.md outside the review and plan files),
and each pattern is shown to fire on the text it was taken from.
"""

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

# pattern -> (why it is wrong now, a snippet of the text it was taken from)
CORRECTED = {
    r"conexión\s+residual\s+es\s+la\s+versión\s+suave": (
        "replacement and the residual update are two wirings of b(T) with different fixed points",
        "el autómata **reemplaza** el estado ($p_{t+1} = b$); la conexión residual es la\nversión suave",
    ),
    r"\*\*identidad\*\*\s+con\s+esta\s+computación,\s+no\s+una\s+analogía": (
        "reading the field as attention is a modelling decision (Observación 1), not an identity",
        "> **identidad** con esta computación, no una analogía: el producto",
    ),
    r"se\s+realiza\s+exactamente\s+como\s+un\s+mecanismo\s+de\s+atención": (
        "same as above: a modelling decision, stated once as a choice",
        "$(V\\cdot N)/C$, que se realiza exactamente como un mecanismo de atención: la persona",
    ),
    # 2026-10-30, the same claim as «versión suave» in other words (§2.3); found by an editorial
    # review after the verbatim sweep came back clean. Swept by meaning: freedoms + automaton.
    r"libertades\s+del\s+cuerpo\s+se\s+apliquen\s+al\s+autómata": (
        "the freedoms are defined on the additive update; the automaton replaces the state",
        "lo que hace que las dos\nlibertades del cuerpo se apliquen al autómata sin traducción intermedia.",
    ),
    r"(?:es|son)\s+exactamente\s+(?:la\s+computación\s+de\s+)?(?:la\s+)?atención\s+a\s+temperatura\s+cero": (
        "Proposición 1 is a limit T → 0⁺, not an equality at any temperature",
        "Vida* de Conway— es exactamente la computación de atención a temperatura cero cuando cada",
    ),
    r"reglas\s+separables\s+por\s+coordenada\s+fallan\s+necesariamente": (
        "Corolario 6 needs the rest g unbalanced and non-constant: s_i·s_j is separable and survives",
        "| Corolario 6 (Apéndice L.4) | las reglas separables por coordenada fallan necesariamente | ⊢ |",
    ),
    # 2026-10-30, a referee read of «La libertad se mide» (now volume 1): necessity claimed where only sufficiency is proved,
    # and a prior-art summary that inverted its source.
    r"exige\s*\n?>?\s*\$n\$\s+sondeos": (
        "n axis probes suffice (Principle, part b); that fewer never do is unproved and false for sparse Γ",
        "Reconstruir $\\Gamma$ completo (no sólo $\\bar\\Gamma\\delta$) exige\n> $n$ sondeos independientes",
    ),
    r"sólo\s+se\s+identifica\s+con\s+desplazamientos\s+exógenos": (
        "Bresnahan (1982) and Lau (1982): conduct is identified when demand rotates, not by shifts alone",
        "sólo se identifica con\n   desplazamientos exógenos de la demanda (Bresnahan, 1982).",
    ),
    r"contra-?adapta\s+sus\s+valencias": (
        "with injective W_v the slow field vanishes at every fixed point: the environment freezes",
        "el entorno —segundo jugador— contra-adapta sus valencias, y ese arrastre",
    ),
    r"descongelar\s*→\s*mover\s*→\s*recongelar\*?\s+es": (
        "Lewin's unfreeze-move-refreeze is not derived as lowering the coupling below 1",
        "El ciclo lewiniano de *descongelar → mover → recongelar* es, en esta lectura, bajar",
    ),
    r"cuatro\s+clases\*{0,2}\s+que\s+reproducen\s+nuestros\s+regímenes": (
        "Wolfram's classes align only heuristically, through Λ, not ρ",
        "en **cuatro clases** que reproducen\nnuestros regímenes: la Clase 1 se apaga",
    ),
    r"Es\s+exactamente\s+nuestra\s+\*\*no-introspección": (
        "computational irreducibility and non-introspection share a moral, not a theorem",
        "hay que *correrlo*. Es exactamente nuestra **no-introspección**: no se puede",
    ),
    r"autovalor\s+\$\\lambda\$\s+es\s+su\s+identidad": (
        "λ′ (self-distillation) has its own spectrum and is not Definición 5's λ",
        "y el **autovalor $\\lambda$ es su identidad $\\lambda'$** (aquí coinciden",
    ),
    r"región\s+cuyo\s+peso\s+\$w_i\$\s+se\s+anula": (
        "softmax weights are never zero; a barrier is w_i → 0",
        "una **barrera** es una región cuyo peso $w_i$ se anula —inaccesible",
    ),
    r"contrasta\s+\$H_0\s*:\s*\\(?:beta|gamma)\s*\\ge\s*1\$": (
        "Wald's sequential test is valid for simple hypotheses; γ ≥ 1 is composite",
        "Con ruido se contrasta $H_0:\\gamma\\ge1$ con un test secuencial (Wald, 1945).",
    ),
}

# Review, audit and plan files are historical records and may quote the old wording.
_HISTORICAL = re.compile(r"^(review|plan|rewrite)")


def _surfaces() -> dict[str, str]:
    out = {"manuscript/paper.md": (ROOT / "manuscript" / "paper.md").read_text(encoding="utf-8")}
    for name in ("README.md", "CITATION.cff", "sources/coq-verification-table.md"):
        out[name] = (ROOT / name).read_text(encoding="utf-8")
    for p in sorted((ROOT / "manuscript").glob("*.md")):
        if p.name != "paper.md" and not _HISTORICAL.match(p.name):
            out[f"manuscript/{p.name}"] = p.read_text(encoding="utf-8")
    return out


def corrected_hits(text: str) -> list[str]:
    return [why for pat, (why, _) in CORRECTED.items() if re.search(pat, text)]


def test_corrected_claims_do_not_come_back():
    hits = [f"{name}: {why}" for name, text in _surfaces().items() for why in corrected_hits(text)]
    assert not hits, "\n".join(hits)


def test_each_pattern_fires_on_the_text_it_came_from():
    silent = [pat for pat, (_, source) in CORRECTED.items() if not re.search(pat, source)]
    assert not silent, silent


def test_the_corrected_paper_states_the_two_wirings():
    paper = (ROOT / "manuscript" / "paper.md").read_text(encoding="utf-8")
    assert re.search(r"dos\s+cableados\s+de\s+la\s+\*\*misma\s+lectura\*\*\s+\$b\(T\)\$", paper)
