"""Three readings that the paper got wrong in the same way, and the classifier bug behind one.

Found 2026-10-12 (twelfth conceptual pass):

- The weight-decay floor was proved on the ray of ONE factor (W_q -> c W_q), where the valence has
  degree 1 and the penalty degree 2. The paper learns (W_q, W_k) jointly; on that ray both have
  degree 2 and the floor needs mu > ||p|| R_E / T. Ten surfaces said "weight decay restores the
  floor" with no threshold.
- "The rules diverge (observed with constant step)" cited a sweep of the FAST layer, and "decreasing
  steps rescue boundedness" came from a classifier that called any trajectory whose step had died
  a fixed point.
- "Inverse ligature, the sign flips" compared a multiplier |lambda| with a gain R_0 at the
  degenerate state; read with the continuation margin both instances agree.

Each test fails if the unqualified wording comes back, or if the classifier forgets that a fixed
point is b(p) = 0.

Thirteenth pass, same day: four more retracted claims join the list. The small-gain pair "lacked"
existence and ODE stability "because of the max norm" (a global contraction gives both: Banach and
the logarithmic norm); three tables still said the existence of u* needed the intermediate value
theorem after it was proved in closed form; K.12 said the ray saddle is repaired "syss m>k" (m>k is
necessary, not sufficient); K.14 called the LQ slow field a gradient. And "repara" joins the floor
detector, which only knew "restaura" and "devuelve".

Fourteenth pass (2026-10-13): four places said no stationary point of the factored game is Nash,
hyperbolic, or an instance of Theorem 1(i). The null rule with weight decay is all three (J = mu I at
every fixed point of F with W_v injective, WeightDecayOriginIsTheTrivialInstance.v). Proposition
23's own title says "no trivial"; the guard below keeps every such sentence saying it.

Fifteenth pass (2026-10-13): the fourteenth pass then called the null rule an instance of
Theorem 1(i) from J = mu I alone, without the theorem's own hypothesis. At theta = 0 attention is
uniform, each player answers only the other's state, and the null rule is fast-stable only with
an opposite-sign cross value loop (NullRuleFastStability.v; analysis/null_rule_fast_stability.py).
Also: "with the regions given ... iff dissipative" swaps a quantifier (Proposition 24's converse
ranges over region configurations), and two "no Nash / only instances" sentences escaped the
regex because they did not start with "ningún estacionario".
"""

import re
import sys
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
SURFACES = [
    ROOT / "manuscript" / "paper.md",
    ROOT / "coq" / "theories" / "WeightDecaySetsTheBasinRadius.v",
    ROOT / "coq" / "TEST_SUMMARY.md",
    ROOT / "sources" / "coq-verification-table.md",
    ROOT / "NUCLEO.md",
]

BANNED = [
    "rescatan la acotación",
    "rescata la acotación",
    "se observa que las reglas divergen",
    "con paso constante se observa",
    "se observa con paso constante",
    "la ligadura es **inversa**",
    "concavidad del caso lineal **no** generaliza",
    "existencia ∅; EDO ∅",
    "existencia ∅; ecuación diferencial ∅",
    "existencia ∅; ecuación lenta ∅",
    "no se deriva de la contracción del mapa",
    "pide valor intermedio",
    "reparada syss $m>k$",
    "donde $\\bar g$ es un gradiente",
    "**no se aplica nunca** con reglas factorizadas",
    "**no se aplica a ningún punto**,",
    "satisface cualquier parametrización",
    "ninguna regla que sea\n   producto de",
    "con las que el Teorema 1(i) tiene instancia (Proposición 23)",
    "con las regiones dadas, la estabilidad rápida global vale, también con la copia EMA viva, **syss**",
    "con las regiones dadas, la estabilidad rápida global vale, también con la copia lenta viva, **syss**",
    "atracción global syss el lazo es disipativo",
]


def test_banned_readings_do_not_return():
    hits = []
    for path in SURFACES:
        text = path.read_text(encoding="utf-8")
        for phrase in BANNED:
            if phrase in text:
                hits.append(f"{path.relative_to(ROOT)}: «{phrase}»")
    assert not hits, "\n".join(hits)


FLOOR = re.compile(
    r"(restaura|devuelve|restaurando)[^.|]{0,40}\bpiso|\brepara\W+(?:\*\*)?\s*la acotación", re.I
)
QUALIFIER = re.compile(r"umbral|un factor|\\mu>|μ >|mu >", re.I)


def floor_claims_without_threshold(text: str) -> list[str]:
    """A 'weight decay restores the floor' claim must name its threshold (or the one-factor
    ray) within the same sentence-sized window."""
    bad = []
    for m in FLOOR.finditer(text):
        window = text[max(0, m.start() - 300) : m.end() + 300]
        if not QUALIFIER.search(window):
            bad.append(window[250:420].replace("\n", " "))
    return bad


def test_floor_claims_name_the_threshold():
    bad = []
    for path in SURFACES:
        for w in floor_claims_without_threshold(path.read_text(encoding="utf-8")):
            bad.append(f"{path.relative_to(ROOT)}: …{w}…")
    assert not bad, "\n".join(bad)


def test_floor_detector_is_not_vacuous():
    assert floor_claims_without_threshold("el *weight decay* restaura el piso, y listo.")
    assert floor_claims_without_threshold("lo que **repara** la acotación casi segura, y listo.")
    assert not floor_claims_without_threshold(
        "el *weight decay* restaura el piso por encima del umbral de K.4."
    )


def _field_that_always_escapes():
    sys.path.insert(0, str(ROOT / "analysis"))
    import h1_exploration as h1

    # R = 2, d = 1, both values positive: b(p) >= 1 everywhere, so no fixed point exists.
    one = np.array([[1.0]])
    E = np.array([[1.0], [2.0]])
    return h1, h1.Field(Wq=one, Wk=one, Wv=one, E=E, T=1.0)


def test_a_dying_step_is_not_a_fixed_point():
    h1, fld = _field_that_always_escapes()
    P0 = np.array([[0.0], [1.0], [-1.0]])
    # summable step: the iterate stops moving while b stays >= 1
    res = h1.classify_combo(fld, P0, 3000, h1.decreasing_eta(0.1, 2.0))
    assert res["summary"] not in ("unique_fixed_point", "multiple_fixed_points"), res
    assert res["n_fp"] == 0, res


def test_sweep_seeds_are_stable_across_processes():
    h1, _ = _field_that_always_escapes()
    assert h1.stable_seed(2, 1, "random", 0.2, 0.01, "sweep-v1") == h1.stable_seed(
        2, 1, "random", 0.2, 0.01, "sweep-v1"
    )
    src = (ROOT / "analysis" / "h1_exploration.py").read_text(encoding="utf-8")
    assert not re.search(r"\bhash\(\(", src), "salted hash() used as a seed"


NO_STATIONARY = re.compile(
    r"ning[uú]n (?:estacionario|equilibrio)(?! no trivial)(?! \*\*no trivial)[^.]{0,80}"
    r"(?:Nash|hiperb[oó]lico)"
)


def unqualified_no_stationary_claims(text: str) -> list[str]:
    """'ningún estacionario ... Nash/hiperbólico' must say 'no trivial': the null rule is one."""
    out = []
    for m in NO_STATIONARY.finditer(text):
        window = text[max(0, m.start() - 200) : m.end() + 200]
        if "no trivial" not in window and "sin regularizar" not in window:
            out.append(text[m.start() : m.end()].replace("\n", " "))
    return out


def test_no_stationary_claims_say_nontrivial():
    bad = unqualified_no_stationary_claims(
        (ROOT / "manuscript" / "paper.md").read_text(encoding="utf-8")
    )
    assert not bad, "\n".join(bad)


def test_no_stationary_detector_is_not_vacuous():
    assert unqualified_no_stationary_claims(
        "con reglas factorizadas ningún estacionario es Nash miope."
    )
    assert not unqualified_no_stationary_claims(
        "con reglas factorizadas ningún estacionario no trivial es Nash miope."
    )


NULL_RULE_INSTANCE = re.compile(
    r"(?:regla nula|en el origen)[^.]{0,160}?(?:Teorema 1\(i\)|s[ií] se aplica|la satisface|aplica —)"
)
FAST_QUALIFIER = re.compile(r"r[aá]pid|signos opuestos")


def null_rule_instance_claims_without_fast_stability(text: str) -> list[str]:
    """'the null rule is a Theorem 1(i) instance' must name its fast-stability condition."""
    bad = []
    for m in NULL_RULE_INSTANCE.finditer(text):
        window = text[max(0, m.start() - 250) : m.end() + 250]
        if not FAST_QUALIFIER.search(window):
            bad.append(text[m.start() : m.end()].replace("\n", " "))
    return bad


def test_null_rule_instance_claims_name_fast_stability():
    bad = null_rule_instance_claims_without_fast_stability(
        (ROOT / "manuscript" / "paper.md").read_text(encoding="utf-8")
    )
    assert not bad, "\n".join(bad)


def test_null_rule_detector_is_not_vacuous():
    assert null_rule_instance_claims_without_fast_stability(
        "en la regla nula, con weight decay, sí se aplica, y es la única instancia trivial."
    )
    assert not null_rule_instance_claims_without_fast_stability(
        "en la regla nula sí se aplica donde la capa rápida es estable en ella."
    )


def test_null_rule_census_matches_the_scalar_dichotomy():
    """A cross value loop with an eigenvalue of nonnegative real part is never fast-stable (the
    measured general-d claim; seed 7 once found a fast-stable LEFT-complex draw, which is why the
    claim is about the half-plane and not about a real spectrum), and the scalar characteristic
    polynomial the paper prints is the determinant."""
    sys.path.insert(0, str(ROOT / "analysis"))
    import null_rule_fast_stability as nr

    for seed in (3, 7):
        counts = nr.census(n_draws=1500, seed=seed)
        assert counts[("some Re>=0", True)] == 0, counts
        assert counts[("left, real", True)] > 0, counts

    rng = np.random.default_rng(11)
    for _ in range(200):
        lam, mu, bp, be = rng.uniform(0, 1, 4)
        cp, ce = rng.normal(size=2)
        z = complex(rng.normal(), rng.normal())
        M = np.array(
            [[1 - lam, lam, cp, 0], [bp, 1 - bp, 0, 0], [ce, 0, 1 - mu, mu], [0, 0, be, 1 - be]]
        )
        chi = (z - 1) ** 2 * (z - 1 + lam + bp) * (z - 1 + mu + be) - cp * ce * (z - 1 + bp) * (
            z - 1 + be
        )
        assert abs(np.linalg.det(z * np.eye(4) - M) - chi) < 1e-9


def test_cocoercivity_claim_has_its_composition():
    """Apéndice O marks Observaciones 11 and 19 ⊢ «sin hechos importados». That is true only
    while the composed theorems exist and use the PROVED cocoercivity and the DERIVED margin.

    Until 2026-10-29 this test was conditional on a phrase («ya no se importa») and silently
    passed once the phrase was reworded away. It now locates the row or fails loudly."""
    import re

    paper = (ROOT / "manuscript" / "paper.md").read_text(encoding="utf-8")
    row = re.search(r"^\| Observaciones 11, 19 \| (\S) \|", paper, re.M)
    assert row, "could not find the Apéndice O row «Observaciones 11, 19»; update this guard"
    if row.group(1) != "⊢":
        return
    th = ROOT / "coq" / "theories"
    fpe = _coq_code((th / "Observacion11FixedPointExists.v").read_text(encoding="utf-8"))
    mar = _coq_code((th / "Observacion19Margin.v").read_text(encoding="utf-8"))
    # Reachability through the proofs, comments stripped: a name in a header comment or a lemma
    # that is defined but never used does not count (2026-10-30, an independent check injected a
    # proof that assumed the fixed point and the margin, and the plain substring test passed).
    assert _reaches(fpe, "observacion11_a", "satiated_cocoercive"), (
        "Observación 11 must use the proved cocoercivity"
    )
    assert _reaches(mar, "observacion19", "observacion11_a"), "pstar must come from Observación 11"
    assert _reaches(mar, "observacion19", "o19_margin_derived"), "the margin must be derived"
    stmt = re.search(r"Theorem observacion19 (.*?)Proof\.", mar, re.S).group(1)
    head, _, concl = stmt.partition(" :\n")
    assert "exists ps" in concl and "(ps" not in head, "pstar must be produced, not given"
    assert "D < o19_r0 " in concl, "the margin must be the derived o19_r0, not a free r0"
    # The standing premises, pinned. A new one is a new hypothesis of Observación 11/19, to be
    # checked against the paper's statement before it is added here.
    expected = {
        "Observacion11FixedPointExists.v": (
            fpe,
            {"HT", "hq", "hRE", "bq0", "HLc", "HMi", "Hrho", "Hadm"},
        ),
        "Observacion19Margin.v": (mar, {"HT", "hq", "hRE", "bq0", "HMi", "Hrho", "Hadm", "Hc"}),
    }
    for name, (src, hyps) in expected.items():
        assert not re.search(r"^\s*(#\[local\]\s*)?(Axiom|Parameter|Conjecture)\s", src, re.M), name
        found = set(re.findall(r"^\s*Hypothesis\s+(\w+)", src, re.M))
        assert found == hyps, f"{name}: Section premises changed: {sorted(found ^ hyps)}"


def _coq_code(src):
    """The source with (nested) comments removed."""
    out, depth, i = [], 0, 0
    while i < len(src):
        if src.startswith("(*", i):
            depth, i = depth + 1, i + 2
        elif depth and src.startswith("*)", i):
            depth, i = depth - 1, i + 2
        else:
            if not depth:
                out.append(src[i])
            i += 1
    return "".join(out)


def _reaches(code, start, target):
    """Whether the proof of `start` uses `target`, directly or through lemmas of the same file."""
    import re

    bodies = {
        m.group(1): m.group(2)
        for m in re.finditer(
            r"^(?:Theorem|Lemma|Corollary|Definition)\s+(\w+)(.*?)(?:Qed|Defined)\.",
            code,
            re.M | re.S,
        )
    }
    seen, todo = set(), [start]
    while todo:
        n = todo.pop()
        if n in seen or n not in bodies:
            continue
        seen.add(n)
        words = set(re.findall(r"\b\w+\b", bodies[n]))
        if target in words:
            return True
        todo.extend(words & bodies.keys())
    return False


# Sixteenth pass (2026-10-13). Each phrase was in the paper before the fix:
# - Proposition 21(iii)'s open link was glossed as "a mean cannot oppose all its values", a lemma
#   that is proved (MeanCannotOpposeEveryValue.v); the real step was over neighbourhoods and is
#   now proved too (MinorityNeighbourhoodFails.v), so no "combinatorial step" is open.
# - K.8 said the two Red Queens share the antisymmetric mechanism; RR1 (gamma > 1) has bc > 0,
#   whose antisymmetric part a change of units removes.
# - K.14 said Proposition 13 leaves the non-isolated case uncovered; it covers the conclusion.
# - Observation 11bis listed Baillon-Haddad as imported after it stopped being.
PAPER_BANNED_16 = [
    "paso combinatorio",
    "**combinatorio**",
    "tener signo opuesto a **todos** los valores",
    "comparten sólo el mecanismo",
    "declara explícitamente sin cubrir",
    "misma convención que Baillon",
]


def test_sixteenth_pass_readings_do_not_return():
    text = (ROOT / "manuscript" / "paper.md").read_text(encoding="utf-8")
    hits = [p for p in PAPER_BANNED_16 if p in text]
    assert not hits, hits


def test_proposition_21_existential_step_is_mechanized():
    """The paper marks Proposition 21 and Corollary 6 as fully mechanized; that is true only
    while the existential step and the general-n corollary exist in Coq."""
    coq = (ROOT / "coq" / "theories" / "MinorityNeighbourhoodFails.v").read_text(encoding="utf-8")
    for name in (
        "prop21iii_minority_neighbourhood_fails",
        "cor6_separable_rule_fails_general_n",
        "cor6_product_identity",
    ):
        assert f"Theorem {name}" in coq or f"Lemma {name}" in coq, name
