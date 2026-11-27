"""Apéndice A says "un símbolo, un significado"; this keeps the paper to it.

The 2026-10-15 coherence audit found the rule broken in ways a reader would trip on:
A was the antisymmetric part of J and, fourteen lines later in the same section, the gauge
invariant W_qᵀW_k; μ was weight decay and, in Apéndice B, an eigenvalue of M; φ = ln Z was
called "energía libre" although Apéndice A defines 𝓕 = −ln Z; b_P and b^P, p^⋆ and p^*,
𝓕_μ and 𝓕^μ named one object twice; p^⋆ was both a goal state and a fixed point. Each was
renamed or declared. The retired spellings below must not come back, and every symbol whose
second meaning had to be declared keeps its row in Apéndice A. Later the same day J (state vs
slow-game Jacobian) and λ′/μ′ (self-distillation vs the Apéndice J instrument) were split the
same way: D_xF for the state Jacobian, λ_cult/μ_cult for the instrument.
"""

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PAPER = ROOT / "manuscript" / "paper.md"

RETIRED = {
    r"\$A\s*:?=\s*W_q\^\\top\s*W_k": "the gauge invariant is \\overline W; A is the antisymmetric part of J",
    r"\$\\mu\s*=\s*1-\\eta_s": "the eigenvalue of M is \\lambda_M; μ is weight decay",
    r"\$\\varphi\(p\):=\\ln Z\(W_qp/T\)\$ su energía libre": "φ is the log-partition, −𝓕/T",
    r"b_P\b": "the behavior of P is b^P",
    r"\\mathcal F_\\mu": "the penalized objective is 𝓕^μ",
    r"[pxu]\^\\star": "fixed points use * (p^*, x^*, u^*)",
    r"estado-meta \$p\^": "the goal state is p_meta, not a fixed point",
    r"\\chi\\mu": "the susceptibility is γ_max and the monotonicity constant m",
    r"la forma \$S/C\$ de la Definición 2": "R₀ is a ratio analogous to S/C, not Definición 2's S/C",
    r"\\rho\(J\)": "the state Jacobian is D_xF; J alone is the slow game's (J = S_J + A)",
    r"g\\lambda'": "the instrument's transmission gain is \\lambda_{\\mathrm{cult}}, not §2.2's λ′",
    r"Aviso de notación": "a notation that needs a warning gets its own symbol instead",
    r"\\circ\s*\\phi\b|codificador \$\\phi": "Proposición 1's encoder is \\mathrm{enc}; ϕ next to the rule φ read as one letter",
    # 2026-10-16: S/C is read as bits/atoms on Definición 2 (S sums what each region produces;
    # Z(C) only how well each region matches). These earlier glosses contradicted Definición 1:
    r"\*\*sustrato físico\*\* que la ejecuta": "C is the physical side because C_i = W_k e_i is a region; nothing in Def. 1 'executes'",
    r"\$S\$ es el \*\*modelo\*\* \(los\s+pesos\)": "the weights are readings in BOTH halves; S is what they make of the harness content",
    r"harness —el entorno de ejecución y su memoria \(§1\)": "§1 never defines the harness; the reading is in §2.1",
    r"(?<!_)E\\,p\s*=\s*(?:\\lambda|0)|\\\|E\^": "Definición 5's linear action is L_E; E is the environment's state (§2.2)",
    # the same operator in Apéndice B.4's matrix vocabulary, missed by the first pattern (2026-10-16)
    r"\$E\$ (?:defectuosa|no cuadrada|no normal|real, sin)|autovector (?:real )?de \$E\$|\$Ep_k|\$Ev=|\\rho\(E\)|\\\|E\\\|_2|\$EE\^": "Definición 5's linear action is L_E, also as a matrix in Apéndice B.4",
    r"a la vez condición y\s+virtud": "Proposición 22's virtues are the keys with NEGATIVE sign (descent on ln Z), not the keys",
    r"empuja\s+de\s+vuelta": "in Definición 3 the goal moves away (u is its effort); γ is how much it moves away per extra push",
    # the query–value loop was K, the same letter as the keys K of Observación 1 (2026-10-16)
    r"(?<![\w\\{])K\s*:?=\s*(?:W_k\^\\top\s*)?W_qW_v|(?<![\w\\{])K\+K\^\\top|(?<![\w\\{])Kg\b|(?<![\w\\{])K_[PE]\b": "the query–value loop is W_{qv}; K is the key matrix of Observación 1",
    # the same loop as a quadratic form or a product, missed by the pattern above until
    # Proposición 24(iii) was found still reading «u^\top Ku» (2026-10-24)
    r"\^\\top\s*K\s*u\b|(?<![\w\\{])KH\^\*": "the query–value loop is W_{qv}, also as a quadratic form u^T W_{qv} u",
    # «Observación 5bis/5ter/11bis» read as typos to a first-time reader; they are 17/18/19 now,
    # and a new result takes the next free number instead of a suffix (2026-10-16)
    # every KIND of result, not only Observaciones: «Corolario 2bis» survived the first version
    # of this pattern for two months (found 2026-10-24)
    r"(?:Observaci(?:ón|ones)|Obs\.|Proposici(?:ón|ones)|Corolarios?|Lemas?|Teoremas?|Definici(?:ón|ones))"
    r"\s+(?:\d+\s*(?:,|/|y)\s*)*\d+(?:bis|ter)\b|(?<=/)\d+(?:bis|ter)\b": "a result takes the next free number, not a bis/ter suffix",
    r"la Definición 1 la\s+sostiene": "bits/atoms is a READING of Definición 2 (V_i also reads a region), not a consequence of Definición 1",
    # 2026-11-06 notation pass: ρ had seven meanings and κ eight (see OWNED below)
    r"\\rho\s*\+\s*\\kappa": "the delay margin is r_S + r_A (numerical radii); ρ is the spectral radius, κ the Clifford coupling",
    r"bola de radio \$\\rho": "the admissibility radius is r_C (R_C bounds the keys from outside)",
    r"d_\\rho|\\rho_\{\\text\{tab\}\}|\\rho\(V_": "the codebook metric is d_V, its Kantorovich distance \\mathcal K, the table distance d_tab",
    r"\\rho_k\b|M_\\rho\b": "the Euler residual is \\Delta g_k",
    r"en este párrafo \$": "a notation that needs a warning gets its own symbol instead",
    r"\[0,T\]|C\(T\)|T_\{\\theta,\\eta\}": "K.14's horizon is t_f; T is the temperature",
    # 2026-11-06, A/B/t catalogue: A is the antisymmetric part of J, B a bivector (or Lewin's)
    r"(?<!mathsf )A\^\{2r\+1\}|\\delta_A\b|\|A\|\^": "the automaton's alphabet is \\mathsf A",
    r"V_i:=AC_i|(?<![\w{])A=cW_q": "Observación 10's transport matrix is W_{cv}",
    r"\\dot B\b|(?<![\w\\{])B\(t\)=B\(0\)": "the K.4 imbalance is \\Delta_{qk}, its band bound c_{qk}",
    r"(?<![\w\\])w_t\s*(?:=\\tfrac12|\\ge)": "the target region's weight is w_{i^\\star}",
    # 2026-11-06 committee read: the measured melting crossing was called a guarantee in §2.3,
    # and §4.5 counted «tres obstrucciones» and then named «la cuarta»
    r"temperatura de fusión[^.;]{0,60}garantiz": "the melting temperature is measured; the guarantee is T ln m ≤ Δ",
    r"(?s)\b(?:dos|tres) (?:obstrucciones|obstáculos)\b.{0,250}?\b[Ll]a\s+(?:tercera|cuarta)\b": "the slow game on F has four obstructions",
    # «margen» is 1−ρ (continuation) in the paper and the series; 1−γ is libertad-de-meta
    r"(?:es|como) (?:el|un) margen\s*\n?>?\s*\$\$?\\mathcal\{L\}|\\mathcal\{L\}[^.]{0,30}(?:es|como) (?:el|un) margen\b|1-\\gamma\$?,? (?:el|su) margen\b": "1−γ is libertad-de-meta; «margen» (unqualified) is 1−ρ",
}

DECLARED = [
    r"\lambda_{\mathrm{cult}}",
    r"\overline W",
    r"$\mu$",
    r"$R_E,\ R_C$",
    r"$\varphi$",
    r"\mathfrak{E}",
    r"$V(\cdot)$",
]


def _paper() -> str:
    return PAPER.read_text(encoding="utf-8")


def _appendix_a(text: str) -> str:
    start = text.index("## Apéndice A.")
    return text[start : text.index("## Apéndice B.", start)]


def retired_hits(text: str) -> list[str]:
    return [
        f"{why}: line {text.count(chr(10), 0, m.start()) + 1}"
        for pat, why in RETIRED.items()
        for m in re.finditer(pat, text)
    ]


def test_retired_notation_does_not_come_back():
    hits = retired_hits(_paper())
    assert not hits, "\n".join(hits)


def test_declared_overloads_keep_their_row_in_appendix_a():
    rows = [line for line in _appendix_a(_paper()).split("\n") if line.startswith("|")]
    missing = [
        sym
        for sym in DECLARED
        if not any(
            line.startswith(f"| {sym}") or f"| ${sym}" in line or sym in line.split("|")[1]
            for line in rows
        )
    ]
    assert not missing, missing


def test_retired_notation_detector_is_not_vacuous():
    for old in (
        "$A=W_q^\\top W_k$",
        "autovalor $\\mu=1-\\eta_s\\lambda$",
        "$g=\\|b_P\\|$",
        "$\\mathcal F_\\mu(c)$",
        "identidad $p^\\star\\neq0$",
        "$\\chi\\mu=1$",
        "frontera $\\rho(J)=1$",
        "$R_0=g\\lambda'/\\mu'$",
        "$G_{att}(T)\\circ\\phi$",
        "y $C$ el\n**sustrato físico** que la ejecuta",
        "$S$ es el **modelo** (los\npesos)",
        "$E\\,p = \\lambda\\,p$",
        "$\\|E^t p\\,\\|$",
        "**$E$ defectuosa** (menos autovectores",
        "un autovector real de $E$",
        "$\\|E\\|_2$, que puede superar $1$ con $\\rho(E)<1$",
        "cada $c_k$ es a la vez condición y\nvirtud",
        "cuánto más empuja de vuelta el mundo",
        "se lee como **bits y átomos**, y la Definición 1 la sostiene:",
        "el lazo consulta–valor $K=W_qW_v$ es disipativo",
        "Si $K+K^\\top\\prec0$",
        "es el de la Observación 5bis",
        "(Observación 10/11/11bis, Apéndice",
        "$x_i=(\\eta/T)\\langle Kg,C_i\\rangle$",
        "Si $u^\\top Ku>0$ para algún $u$",
        "semejante a $(1/T)KH^*$",
        "(Corolario 2bis, más abajo)",
        # 2026-11-06, verbatim from the paper before the notation pass
        "salvo dentro del margen $\\rho+\\kappa<1$",
        "una bola de radio $\\rho>0$ alrededor del origen",
        "$\\rho_{\\text{tab}}(c,c'):=",
        "Descomponiendo $g(x_k,\\theta_k)=\\bar g(\\theta_k)+\\rho_k$ con",
        "$b=-\\nabla\\varphi$; en este párrafo $\\rho$ es la ganancia escalar del",
        "contiene la trayectoria de la ecuación lenta\nen $[0,T]$ desde $\\theta_0$",
        "> $\\varphi: A^{2r+1} \\to A$ la regla local",
        "$A\\in\\mathbb{R}^{d\\times d}$ y $V_i:=AC_i$ para todo $i$",
        "el desbalance $B$ cumple $\\dot B=-2\\mu B$",
        "medidas como el cruce $w_t=\\tfrac12$ por bisección",
        "con su temperatura de fusión —hasta ella la atención pone, garantizado,",
        "aparecen tres obstrucciones\n—congelamiento, hoja conservada y silla—: la primera se esquiva y las otras dos se reparan. La\ncuarta, la dirección neutra",
        "en un punto de operación $v$, es el margen\n> $$\\mathcal{L}(v) := r'(v)",
        "definimos la **libertad-de-meta** como el margen $\\mathcal{L} = 1-\\gamma$ con",
    ):
        assert retired_hits(old), old


# --- one owner per letter (2026-11-06) --------------------------------------------------
# A relay read found ρ with seven meanings (spectral radius, the noise parameter of T_ρ, the
# admissibility radius, a delay margin, a scalar gain «en este párrafo», a codebook metric, an
# Euler residual) and κ with eight (Clifford coupling, a dissipation constant, Teorema 1's
# rate, a delay radius, contraction and cocoercivity constants, a tanh ratio). RETIRED can only
# stop a spelling that already happened; the next reuse is a NEW spelling. So each owned letter
# may appear bare only in a paragraph that names one of its declared owners (Apéndice A), and
# a third meaning arrives as a red test instead of as a reader's double take. ρ keeps two
# owners because both are the cited literature's notation (spectral radius; O'Donnell's T_ρ).
OWNED = {
    "rho": (
        r"\\rho(?![a-zA-Z_(]|\\big\(|\\bigl\()",
        r"radio espectral|\\rho\s*(?:\(|\\big|\\bigl)|T_\\rho|ruido|\\tanh|Proposici[oó]n (?:4|21)\b"
        r"|\bSP\b|USP|self-predicting|Weinberger|margen de\s+continuaci|Lyapunov|\\Lambda|filo|hiperb"
        r"|D_xF|D_pF|umbral \$\\rho=1|1-\\rho\^2\)\^\{-1/2\}|\\rho\^2=\\alpha_",
    ),
    "kappa": (
        r"\\kappa(?!_\d|_\{\d)",
        r"Clifford|\\kappa\(P,E\)|\\langle\\kappa\\rangle|Proposici[oó]n (?:19|20)\b|Observaci[oó]n 14\b"
        r"|Apéndice M|b\^Pb\^E|acoplamiento|B_\{\\text\{game\}\}",
    ),
}


def owner_hits(text: str) -> list[str]:
    out = []
    for name, (sym, owner) in OWNED.items():
        for para in re.split(r"\n\s*\n|\n(?=\|)|\n(?=#)", text):
            m = re.search(sym, para)
            if m and not re.search(owner, para):
                out.append(
                    f"{name} without its owner: …{para[max(0, m.start() - 60) : m.end() + 40]}"
                )
    return out


def test_owned_letters_appear_only_next_to_their_owner():
    hits = owner_hits(_paper())
    assert not hits, "\n".join(hits)


def test_owner_detector_is_not_vacuous():
    # verbatim paragraphs (shortened) from before the 2026-11-06 pass
    for old in (
        "y sea $\\rho$ **cualquier** métrica sobre el codebook",
        "$\\dot\\varphi\\le-(\\kappa/T)\\Vert\\langle C\\rangle_w\\Vert^2$, y con la cota del subnivel",
        "existen $\\delta, c, \\kappa > 0$ tales que",
        "i.e. $\\tanh(p^*/T)=\\kappa:=-(V_++V_-)/(V_+-V_-)$,",
    ):
        assert owner_hits(old), old


# --- one name per idea (2026-10-15) ---------------------------------------------------
# A newcomer met the slow copy p′ as «teacher», «copia lenta», «media móvil» and «ancla», and
# («media móvil» stays as the description of what the copy is, and «ancla» has legitimate other
# uses — DPO's reference policy —, so only «teacher» and the Game of Life names are checked),
# the Game of Life as four names. The names are now «copia lenta» and «Juego de la Vida»;
# the English term survives only as a gloss next to its definition.
def synonym_hits(text: str) -> list[str]:
    hits = []
    lines = text.split("\n")
    for n, line in enumerate(lines, 1):
        # the definition may wrap: «media» at the end of one line, «móvil» on the next
        window = " ".join(lines[n - 1 : n + 1]).replace("\n", " ")
        # exempt only the two glosses that define the term: «su *teacher* por media móvil» (§2.2)
        # and «*teacher* de media móvil (… aprendizaje profundo)» (Apéndice A)
        gloss = re.search(
            r"\*teacher\* por media\s+móvil|\*teacher\* de media móvil,? \(?(?:en )?aprendizaje profundo",
            window,
        )
        if re.search(r"\*teachers?\*", line) and not gloss:
            hits.append(f"line {n}: «teacher» outside its definition (use «copia lenta»)")
        if re.search(r"(?<!\()\*Game of Life\*", line):
            hits.append(f"line {n}: «Game of Life» outside its gloss (use «Juego de la Vida»)")
        if re.search(r"(?<![\w*])\*Life\*", line):
            hits.append(f"line {n}: «Life» (use «el Juego de la Vida»)")
    return hits


def test_one_name_per_idea():
    hits = synonym_hits(_paper())
    assert not hits, "\n".join(hits)


def test_synonym_detector_is_not_vacuous():
    assert synonym_hits("y los *teachers* están congelados")
    assert synonym_hits("En el *Game of Life* cada concepto")
    assert synonym_hits("En *Life*, la regla fija")
    assert synonym_hits("los *teachers* de media móvil están congelados")
    assert not synonym_hits("(su *teacher* por media móvil exponencial)")
    assert not synonym_hits("del Juego de la Vida (*Game of Life*) es")


# --- the same readings on the lab pages (2026-10-16) ------------------------------------
# The paper's S/C reading moved to bits and atoms (§2.1), but the S/C lab still glossed C as
# «capacidad material … ("sustrato")» and the Levenshtein lab as «sustrato C»: a reader of the
# site met the retired reading. Lab builders are prose too.
RETIRED_LAB = {
    r"capacidad material": "C is the conditions as recognized (§2.1), not a material capacity",
    r"sustrato\)?\s*C\b|C\s*\(sustrato\)|\(\"sustrato\"\)|subjetividad/sustrato": "C is not 'el sustrato'; it is the conditions",
}


def lab_hits(text: str) -> list[str]:
    return [why for pat, why in RETIRED_LAB.items() if re.search(pat, text)]


def test_labs_do_not_carry_retired_readings():
    labs = sorted((ROOT / "analysis").glob("build_*_lab.py"))
    assert len(labs) >= 11
    hits = [f"{p.name}: {why}" for p in labs for why in lab_hits(p.read_text(encoding="utf-8"))]
    assert not hits, "\n".join(hits)


def test_lab_detector_is_not_vacuous():
    assert lab_hits('C: cuánta capacidad material tenés para actuar ("sustrato").')
    assert lab_hits("anclaje empírico del sustrato C.")
    assert not lab_hits("C: lo que el mundo te presenta, tal como lo reconocés")


# --- the same retirements on the documents that restate the paper (2026-10-16) ---------
# An independent review found «empuja de vuelta» still in README and `E p = λ p` still in NUCLEO
# after both had been retired in the paper: every guard above read paper.md only. These
# documents restate the paper in plain text, so the plain-text forms are checked too.
RETIRED_DOCS = {
    r"empuja\s+de\s+vuelta": "γ is how much the goal moves away per extra push (Definición 3)",
    r"(?<![L_\w])`E p\s*[=≠]": "Definición 5's linear action is `L_E` in plain text too",
    # 2026-11-06: plain «teacher» escaped the italic-only pattern; backticked Coq names are fine
    r"(?<![`\w])\*?teachers?\*?(?![\w`])": "the slow copy is «copia lenta»",
    r"ρ\(J\)(?![^«]*»)": "the state Jacobian is D_xF",
    # 2026-11-06: the paper's renames reached the paper only; the committee read found them in the
    # supplementary table, TEST_SUMMARY and NUCLEO (STYLE_GUIDE §XIX: a change reaches every table)
    r"\\rho\+\\kappa<1|ρ\+κ<1": "the delay margin is r_S+r_A<1",
    r"\\delta_A\b|δ_A\b": "the alphabet is 𝖠, its gap δ_𝖠",
    r"M_\\rho\b|\\rho_k:=": "the Euler residual is Δg_k, its bound M_{Δg}",
    r"\\dot B=-2\\mu B": "the K.4 imbalance is Δ_{qk}",
    r"(?<![\w\\])w_t\s*(?:\\ge|≥|=\\tfrac12|=1\b)": "the target region's weight is w_{i⋆}",
    r"(?:ES|es) el margen \$?1-(?:\\gamma|γ)|margen[^|.$]{0,30}por unidad de esfuerzo": "1−γ is libertad-de-meta; «margen» is 1−ρ",
    r"e\^\{L ?T\}": "the K.14 horizon is t_f",
}


def _live_docs() -> dict[str, str]:
    import sys

    sys.path.insert(0, str(ROOT / "analysis"))
    import doc_refs

    nucleo = (ROOT / "NUCLEO.md").read_text(encoding="utf-8")
    table = nucleo[nucleo.index("## Tabla de símbolos (canónica)") :]
    table = table[: table.find("\n## ", 5) if table.find("\n## ", 5) > 0 else len(table)]
    out = {"NUCLEO.md §0–11": doc_refs.live_part(nucleo), "NUCLEO.md tabla de símbolos": table}
    for name in (
        "README.md",
        "CITATION.cff",
        "CONTRIBUTING.md",
        "MAPA_CONCEPTUAL.md",
        "sources/coq-verification-table.md",
        "coq/TEST_SUMMARY.md",
    ):
        out[name] = (ROOT / name).read_text(encoding="utf-8")
    return out


def doc_hits(text: str) -> list[str]:
    # quoted text («…») records what a document used to say; it is not a live claim
    live = re.sub(r"«[^»\n]*»", "", text)
    return [why for pat, why in RETIRED_DOCS.items() if re.search(pat, live)]


def test_restating_documents_follow_the_papers_retirements():
    hits = [f"{name}: {why}" for name, text in _live_docs().items() for why in doc_hits(text)]
    assert not hits, "\n".join(hits)


def test_doc_detector_is_not_vacuous():
    assert doc_hits("donde `γ` es cuánto empuja de\n  vuelta el entorno")
    assert doc_hits("— `E p = λ p` (`A v = λ v`)")
    assert doc_hits("el *teacher* iguala al jugador")
    assert doc_hits("pedía ρ(J)=1 para continuar")
    assert not doc_hits("— `L_E p = λ p`")
    assert not doc_hits("leía «ρ(J)<1, la perturbación muere»")


# --- one glyph, one axis (2026-10-16) ---------------------------------------------------
# ⊢ meant «demostrado» in Apéndice E's tables and on the site's map, and «mecanizado en Coq»
# in Apéndice O, §5, §6.1 and NUCLEO: a reader could not tell the axes apart. The epistemic
# «demostrado» is ✓ now; ⊢/◐/∅ is mechanization only.
def epistemic_turnstiles(appendix_e: str) -> list[str]:
    legend_free = [
        ln for ln in appendix_e.split("\n") if "mecanizado" not in ln and "Apéndice O" not in ln
    ]
    return [ln[:60] for ln in legend_free if "⊢" in ln]


def test_appendix_e_uses_check_not_turnstile():
    t = _paper()
    e = t[t.index("## Apéndice E.") : t.index("## Apéndice F.")]
    assert "✓" in e
    assert not epistemic_turnstiles(e), epistemic_turnstiles(e)


def test_map_status_column_uses_its_own_glyphs():
    mapa = (ROOT / "MAPA_CONCEPTUAL.md").read_text(encoding="utf-8")
    statuses = {
        c.strip()
        for ln in mapa.split("\n")
        if ln.startswith("| ") and ln.count("|") >= 5
        for c in [ln.split("|")[3]]
    }
    bad = {s for s in statuses if s in ("⊢", "◐")}
    assert not bad, bad


def test_glyph_detector_is_not_vacuous():
    assert epistemic_turnstiles("| **F1** 1 autómata fijo | ⊢ | ⊢ |")
    assert not epistemic_turnstiles("allí ⊢/◐/∅ dicen si un resultado está **mecanizado** en Coq")


# --- a rename is an edit to formulas: every command must exist (2026-11-06) --------------------
# The κ/ρ renames of 2026-11-06 replaced a command by a plain letter with no separator and left
# `\lec_G`, `\led_{\max}` (three times) and `\etac_{qv}`: undefined macros that the PDF build would
# reject and no test saw. The series had this guard (tests/test_series_symbols.py); the paper
# did not. The paper's extra commands are the registry below; a new one is added on purpose.
PAPER_EXTRA_COMMANDS = set(
    """
Bigl Bigr Gamma Lambda Leftrightarrow Longrightarrow Omega Phi Pi Psi Re Rightarrow Sigma Theta
Upsilon Vert Xi arg bigl bigr binom blacksquare boxed cap cdots circ cong cos cup dfrac dim ell
emptyset equiv gtrless iff inf infty int iota ker land ldots leftrightarrow lessgtr lim limsup ll
longmapsto lor mapsto mathfrak mid mp nabla ni not notin nu oplus otimes overline parallel perp
phi pi prec preceq quad setminus sim sin sinh square subset subseteq succ succeq sup supseteq
textstyle tilde times triangle underbrace upsilon uparrow varepsilon varsigma vartheta vec vert wedge
widehat xrightarrow zeta
""".split()
)


def unknown_paper_commands(text: str) -> set[str]:
    from test_series_symbols import KNOWN_COMMANDS

    src = re.sub(r"`[^`]*`", "", text.replace("\\\\", " "))
    math = " ".join(re.findall(r"\$\$.*?\$\$|\$[^$]*\$", src, re.S))
    return set(re.findall(r"\\([A-Za-z]+)", math)) - KNOWN_COMMANDS - PAPER_EXTRA_COMMANDS


def test_every_latex_command_in_the_paper_exists():
    bad = unknown_paper_commands(PAPER.read_text(encoding="utf-8"))
    assert not bad, sorted(bad)


def test_paper_glued_command_detector_is_not_vacuous():
    doc = r"$\Vert DG\,v\Vert^2\lec_G\langle v\rangle$ y $\etac_{qv}\Vert g\Vert^2$ y $0\led_{\text{tab}}\le N$"
    assert unknown_paper_commands(doc) == {"lec", "etac", "led"}
    assert not unknown_paper_commands(
        doc.replace(r"\lec_G", r"\le c_G").replace(r"\etac", r"\eta c").replace(r"\led", r"\le d")
    )
