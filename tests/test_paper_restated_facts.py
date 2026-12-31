"""Facts the paper restates by hand must agree with the place they come from.

Found 2026-10-12 (tenth conceptual pass): a whole class of defects was the same mechanism —
a number or a status written once, copied to other surfaces, and then changed at the source
only. The regime count was "four" in §1.1 and K.10 and "three" in five other places; the T_c
amplitude count was right in §5 and stale in K.13 and §6.4; four native-file rows of the
verification table carried Qed counts from an older version of the file; README said 208 and
209 theories; two bold spans ran across paragraph boundaries; the E.3 census in §6.1 is
hand-counted from two tables. Each test below recomputes the fact from its source.
"""

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PAPER = ROOT / "manuscript" / "paper.md"
WORDS = {"dos": 2, "tres": 3, "cuatro": 4, "cinco": 5, "seis": 6}


def _paper() -> str:
    return PAPER.read_text(encoding="utf-8")


# --- one-player fast-stability regimes: K.10 is the single source -----------------------


def regime_counts(text: str):
    head = re.search(r"^### K\.10 (\w+) regímenes cierran", text, re.M)
    declared = WORDS[head.group(1).lower()]
    stated = [
        WORDS[m.group(1).lower()]
        for m in re.finditer(
            r"\b(dos|tres|cuatro|cinco)\s+regímenes\s+(?:la\s+)?cierran", text, re.I
        )
    ]
    return declared, stated


def test_regime_count_matches_k10():
    declared, stated = regime_counts(_paper())
    assert stated, "the detector must see at least the K.10 heading"
    assert all(n == declared for n in stated), (declared, stated)


def test_regime_detector_is_not_vacuous():
    t = "### K.10 Cuatro regímenes cierran X\nTexto: tres regímenes la cierran."
    declared, stated = regime_counts(t)
    assert declared == 4 and 3 in stated


# --- bold spans must close inside their paragraph -------------------------------------


def unbalanced_bold(text: str):
    return [p[:80] for p in text.split("\n\n") if p.count("**") % 2]


def test_bold_spans_close_within_paragraph():
    assert not unbalanced_bold(_paper())


def test_bold_detector_is_not_vacuous():
    assert unbalanced_bold("**abre\n\ncierra**")


# --- Qed counts cited next to a file name -----------------------------------------------

QED_CITE = re.compile(
    r"`?(?:coq/theories(?:_native)?/)?([A-Za-z0-9_]+)\.v`?((?:(?!\.v)[^|\n]){0,60}?)\b(\d+) `?Qed`?"
)
LIVING = (
    "manuscript/paper.md",
    "sources/coq-verification-table.md",
    "coq/TEST_SUMMARY.md",
)


def qed_counts():
    out = {}
    for d in ("coq/theories", "coq/theories_native"):
        for f in (ROOT / d).glob("*.v"):
            out[f.stem] = len(re.findall(r"\bQed\.", f.read_text(encoding="utf-8")))
    return out


def stale_qed_citations(text: str, counts: dict):
    bad = []
    for m in QED_CITE.finditer(text):
        name, n = m.group(1), int(m.group(3))
        if "→" in m.group(2):  # an explicit history ("11→15 Qed") cites the new value last
            continue
        if name in counts and counts[name] != n:
            bad.append(f"{name}: says {n}, has {counts[name]}")
    return bad


def test_cited_qed_counts_match_files():
    counts = qed_counts()
    bad = []
    for rel in LIVING:
        bad += [
            f"{rel}: {b}"
            for b in stale_qed_citations((ROOT / rel).read_text(encoding="utf-8"), counts)
        ]
    assert not bad, "\n".join(bad)


# A citation can sit far from the file name: the §6.4 K.1 row names the file ~1000 characters
# before its count, and a TEST_SUMMARY row ends with a total after several dated additions. The
# 60-character proximity rule above saw neither, and on 2026-10-13 the paper said 17 `Qed` for a
# 19-`Qed` file while fifteen TEST_SUMMARY rows carried stale totals. Two rules close that:
# - a TEST_SUMMARY row's LAST absolute count ("+N" is an increment, not a total) is its file's;
# - in the paper, a count after a file name on the same line, with no other file name in
#   between, is that file's.
ABS_QED = re.compile(r"(?<![+\d])(\d+) `Qed`")


def summary_row_total_mismatches(text: str, counts: dict):
    bad = []
    for line in text.splitlines():
        m = re.match(r"\| `([A-Za-z0-9_]+)\.v` \|", line)
        if not m:
            continue
        claims = [int(x) for x in ABS_QED.findall(line)]
        if claims and m.group(1) in counts and claims[-1] != counts[m.group(1)]:
            bad.append(f"{m.group(1)}: row total {claims[-1]}, has {counts[m.group(1)]}")
    return bad


def same_line_qed_mismatches(text: str, counts: dict):
    bad = []
    for m in re.finditer(r"`([A-Za-z0-9_]+)\.v`", text):
        end = text.find("\n", m.end())
        window = text[m.end() : end if end != -1 else len(text)]
        nxt = re.search(r"`[A-Za-z0-9_]+\.v`", window)
        if nxt:
            window = window[: nxt.start()]
        c = ABS_QED.search(window)
        if c and m.group(1) in counts and int(c.group(1)) != counts[m.group(1)]:
            bad.append(f"{m.group(1)}: says {c.group(1)}, has {counts[m.group(1)]}")
    return bad


def test_test_summary_row_totals_match_files():
    text = (ROOT / "coq" / "TEST_SUMMARY.md").read_text(encoding="utf-8")
    bad = summary_row_total_mismatches(text, qed_counts())
    assert not bad, "\n".join(bad)


def test_paper_same_line_qed_counts_match_files():
    bad = same_line_qed_mismatches(_paper(), qed_counts())
    assert not bad, "\n".join(bad)


def test_far_citation_detectors_are_not_vacuous():
    counts = {"Foo": 4}
    assert summary_row_total_mismatches("| `Foo.v` | OK | 0 | x. 3 `Qed` |", counts)
    assert not summary_row_total_mismatches("| `Foo.v` | OK | 0 | x, +3 `Qed`. 4 `Qed` |", counts)
    far = "`Foo.v` " + "x" * 900 + " 3 `Qed`"
    assert same_line_qed_mismatches(far, counts)
    assert not same_line_qed_mismatches("`Foo.v` y `Bar.v`, 3 `Qed`", counts)


def test_qed_citation_detector_is_not_vacuous():
    assert stale_qed_citations("`Foo.v`, 3 `Qed`", {"Foo": 4})
    assert not stale_qed_citations("`Foo.v`, 4 `Qed`", {"Foo": 4})


# --- T_c amplitude counts against the artifact ------------------------------------------


def test_tc_amplitude_counts_match_artifact():
    art = json.loads((ROOT / "artifacts" / "delay_general_softmax.json").read_text())
    configs = len(art["universal_amplitude"])
    per = sum(1 for k in art["universal_amplitude"][0] if k.startswith("amplitude_at_"))
    t = _paper()
    measured = [
        int(m.group(1)) for m in re.finditer(r"(\d+) mediciones (?:de amplitud|no circulares)", t)
    ]
    assert measured, "the paper must cite the amplitude measurements"
    assert all(n == configs * per for n in measured), (measured, configs * per)
    assert f"{configs} configuraciones sintéticas" in t


# --- E.3 census restated in §6.1 --------------------------------------------------------


def e3_census(text: str):
    rows = re.findall(r"^\| \*\*F\d\*\*[^\n]*", text, re.M)
    cells = [c.strip() for r in rows for c in r.split("|")[2:-1]]
    rest = [c for c in cells if "✓" not in c and c not in ("∅", "—")]
    return {
        "cells": len(cells),
        "proved": sum("✓" in c for c in cells),
        "empty": sum(c == "∅" for c in cells),
        "impossible": sum(c == "—" for c in cells),
        "rest": len(rest),
        "conj_only": sum("~" in c and "≈" not in c for c in rest),
        "heur_only": sum("≈" in c and "~" not in c for c in rest),
        "both": sum("~" in c and "≈" in c for c in rest),
        "conj_marks": sum(c.count("~") for c in cells),
        "heur_marks": sum(c.count("≈") for c in cells),
    }


def test_e3_census_matches_tables():
    """The census lived in §6.1 until 2026-11-07 and moved to E.3, next to the tables it counts;
    the sentence is found wherever it is, and its numbers must still be the tables'."""
    t = re.sub(r"\s+", " ", _paper())
    c = e3_census(_paper())
    m = re.search(
        r"De las\s+(\d+) celdas(?: de las dos tablas \((?:Apéndice )?E\.3\))?[:,] (\d+) llevan al menos una marca \*\*✓\*\*, "
        r"(\d+) son \*\*∅\*\* puro y (\d+)\s+son \*\*—\*\*.*?Las \*\*(\d+)\*\* restantes se reparten en "
        r"(\d+) de sólo\s+\*\*~\*\*.*?(\d+) de sólo \*\*≈\*\*.*?y (\d+) que llevan ambas\.\s+"
        r"Contadas como marcas y no como celdas, \*\*~\*\* aparece (\d+) veces y \*\*≈\*\* (\d+)",
        t,
        re.S,
    )
    assert m, "census sentence not found"
    got = [int(x) for x in m.groups()]
    want = [
        c[k]
        for k in (
            "cells",
            "proved",
            "empty",
            "impossible",
            "rest",
            "conj_only",
            "heur_only",
            "both",
            "conj_marks",
            "heur_marks",
        )
    ]
    assert got == want, (got, want)


# --- theory counts in the repo's front-door documents -----------------------------------


def test_theory_counts_in_docs_match_coq():
    n = len(list((ROOT / "coq" / "theories").glob("*.v")))
    bad = []
    for rel in ("README.md", "CLAUDE.md", "AGENTS.md", "manuscript/paper.md"):
        t = (ROOT / rel).read_text(encoding="utf-8")
        for m in re.finditer(r"\b(\d{3})(?: \+ \d+)? teor[ií]as\b", t):
            if int(m.group(1)) != n:
                bad.append(f"{rel}: {m.group(0)} (hay {n})")
    assert not bad, "\n".join(bad)


# --- scoped claims: a claim that needs its scope must carry it in the same sentence ------
# Found 2026-10-12 (eleventh pass). Three claims were right in one place and unscoped in
# five others: "global fast stability is false" (Proposición 24 decides it with a linear
# channel), "reciprocity excludes rotation / the spectrum is real" (only with symmetric
# loops, Proposición 25(iv)), and continuation rated "más/menos/máxima" without saying
# which of the two readings of |λ| is meant (Definición 5 vs the margin of Proposición 4).
SCOPED = (
    "manuscript/paper.md",
    "sources/coq-verification-table.md",
    "coq/TEST_SUMMARY.md",
)


def sentences(text: str):
    for par in text.split("\n\n"):
        flat = " ".join(par.split())
        # table cells are separate claims: a row title is not scoped by a later cell
        yield from re.split(r"(?:(?<=[.;])|(?<=[.;]\*\*))\s+(?=[A-ZÁÉÍÓÚ*¿(«])|\s\|\s", flat)


def unscoped(text: str, trigger, scope):
    return [s[:160] for s in sentences(text) if re.search(trigger, s) and not re.search(scope, s)]


GLOBAL_FALSE = (
    r"(?i)estabilidad rápida global[^.;]{0,40}\bfalsa\b|\bglobal, falsa\b|falsa en los subsistemas"
)
GLOBAL_SCOPE = r"(?i)instancias concretas|unicidad|entorno abierto|R=2|Observaci[oó]n(?:es)? [78]|como están enunciadas|tal como están|según el subsistema|en su forma global"
ROTATION = r"(?i)excluye la rotaci[oó]n|(?:ni siquiera|no) pueden girar|rec[ií]proc[^.;]*espectro es real|espectro es real[^.;]*rec[ií]proc"
ROTATION_SCOPE = r"(?i)sim[eé]tric|saciad"
CONTINUATION = r"(?i)(?:m[aá]s|menos|cuesta) libertad-de-continuaci[oó]n|libertad-de-continuaci[oó]n (?:cae|es m[aá]xima)|S[oó]lo \$\|\\lambda\|=1\$\s+es vida"
CONTINUATION_SCOPE = (
    r"(?i)caso ideal|Definici[oó]n 5|margen|t[eé]rminos independientes|degenerado|ideal"
)


def test_global_fast_stability_claims_carry_their_scope():
    bad = []
    for rel in SCOPED:
        t = (ROOT / rel).read_text(encoding="utf-8")
        bad += [f"{rel}: {s}" for s in unscoped(t, GLOBAL_FALSE, GLOBAL_SCOPE)]
    assert not bad, "\n".join(bad)


def test_rotation_exclusion_claims_carry_their_scope():
    bad = []
    for rel in SCOPED:
        t = (ROOT / rel).read_text(encoding="utf-8")
        bad += [f"{rel}: {s}" for s in unscoped(t, ROTATION, ROTATION_SCOPE)]
    assert not bad, "\n".join(bad)


def test_continuation_ratings_name_their_reading():
    assert not unscoped(_paper(), CONTINUATION, CONTINUATION_SCOPE)


def test_scoped_claim_detectors_are_not_vacuous():
    # The exact sentences the eleventh pass found, as they were written.
    assert unscoped(
        "Sobre la estabilidad rápida: local, teorema; global, falsa en los subsistemas analizados.",
        GLOBAL_FALSE,
        GLOBAL_SCOPE,
    )
    assert unscoped(
        "Dos agentes que se atienden recíprocamente convergen y ni siquiera pueden girar.",
        ROTATION,
        ROTATION_SCOPE,
    )
    assert unscoped(
        "a medida que crece la libertad-de-meta, la libertad-de-continuación cae cada vez más rápido.",
        CONTINUATION,
        CONTINUATION_SCOPE,
    )
    assert unscoped("Sólo $|\\lambda|=1$ es vida.", CONTINUATION, CONTINUATION_SCOPE)
    assert not unscoped(
        "En el caso ideal sólo $|\\lambda|=1$ es vida.",
        CONTINUATION,
        CONTINUATION_SCOPE,
    )


# --- restatements that dropped a hypothesis (coherence audit, 2026-10-15) ---------------
# Four independent reviewers found the same mechanism seven times: a plain-language
# restatement of a formal result, written by hand in §1.1/§5/§6.1/the abstract, that
# silently lost a hypothesis the statement carries. Each pair below is (claim, the scope
# that must travel with it in the same sentence), and each was verified to fire on the
# paper as it stood before the fix (test_restatement_detectors_are_not_vacuous).
RESTATEMENTS = {
    # Teorema 1's bridge has two routes; "three more hypotheses" is only the imported one
    "bridge": (r"otras tres hipótesis", r"(?i)importad|K\.14"),
    # K.14's own bridge gives finite-horizon tracking, not long-time behavior
    "own_bridge": (
        r"(?i)v[ií]a propia|propia, a pasos|teorema propio a pasos constantes",
        r"(?i)horizonte finito",
    ),
    # the third obstruction needs the quotient AND the quadratic penalty (K.6)
    "reparam": (
        r"(?i)reparametriz\w+ (?:las )?reglas|parametrizadas por el invariante",
        r"(?i)penaliz",
    ),
    # Corolario 6 needs g neither balanced nor constant
    "cor6": (r"no balanceada", r"(?i)no constante"),
    # Proposición 24 is about admissible regions (origin inside the hull, affine span)
    "admissible": (
        r"(?i)(?:cualesquiera regiones|toda configuración)[^.;|]{0,160}"
        r"(?:lazo|disipativ|estabilidad rápida)|(?:lazo|disipativ|estabilidad rápida)"
        r"[^.;|]{0,160}(?:cualesquiera regiones|toda configuración)",
        r"(?i)admisible",
    ),
    # Proposición 24(iii)'s "iff" has a semidefinite edge
    "iff_edge": (
        r"(?i)syss[^.;|]{0,80}(?:lazo|disipativ)|(?:lazo|disipativ)[^.;|]{0,60}\bsyss\b",
        r"(?i)borde semidefinido",
    ),
    # A≠0 is necessary for rotation, not sufficient: the criterion is Definición 9
    "rotation": (r"(?i)se pierde girando", r"(?i)Definici[oó]n 9"),
    # Definición 6 partitions only because complejidad-marginal is the bounded remainder
    "partition": (r"parten las órbitas", r"por definición"),
    # Proposición 23 rules out only NON-TRIVIAL myopic Nash points (θ=0 is a candidate)
    "no_nash": (
        r"(?i)ningún (?:punto )?(?:de reposo|estacionario)[^.;]{0,60}(?:Nash|equilibrio)"
        r"|no hay ningún Nash miope",
        r"(?i)no trivial",
    ),
    # Apéndice O mechanizes the opposite pushes at the frontier, not that the loop oscillates
    "oscillation": (
        r"(?i)(?:el lazo|el bucle|la prescripci[oó]n)[^.;]{0,160}\boscil|\boscila\b[^.;]{0,40}(?:mecanizad|Apéndice O)",
        r"(?i)no está probad|∅|no se prueba|no está mecanizad",
    ),  # --- 2026-10-31, a sequential (relay) read of the whole paper: the same mechanism again ---
    # Observación 8's instability lives on the slice of centred virtues, sum_i V_i = 0
    "obs8_slice": (
        r"(?i)Observaci[oó]n 8[^.;|]{0,200}(?:un abierto|bola abierta|entorno abierto|codimensi)"
        r"|(?:un abierto de par[aá]metros|bola abierta|entorno abierto|bola de par[aá]metros)"
        r"[^.;|]{0,200}Observaci[oó]n 8",
        r"(?i)centrad|\\sum_i ?V_i ?= ?0|ΣV",
    ),
    # Proposición 25's global convergence needs BOTH loops dissipative
    "prop25_dissipative": (
        r"(?i)(?:convergencia global|converge globalmente)[^.;|]{0,220}(?:Proposici[oó]n 25|rec[ií]proc)"
        r"|(?:Proposici[oó]n 25|rec[ií]proc)[^.;|]{0,220}(?:convergencia global|converge globalmente)",
        r"(?i)disipativ|\\prec ?0|≺ ?0",
    ),
    # the slow flow leaves W_v untouched only without weight decay
    "obs5_decay": (
        r"(?i)(?:deja|dejan) \$?W_v\$? intact|\$?W_v\$? (?:queda|quedan) intact"
        # 2026-11-06: the same claim as «no toca / no mueve / no puede mover» escaped the first pattern
        r"|W_v[^.;]{0,60}(?:(?:no|nunca) (?:toca|mueve)|no puede mover)|(?:(?:no|nunca) (?:toca|mueve)|no puede mover)[^.;]{0,60}W_v",
        r"(?i)weight decay|sin penalizaci|\\mu ?= ?0|sorpresa|\\mathcal F|no aprende de",
    ),
    # Corolario 6's failure is at high temperature, in some neighbourhood
    "cor6_hot": (
        r"(?i)(?:Corolario 6|familia de reglas separables|separable por coordenada,? con el resto)"
        r"[^.;|]{0,200}\bfall",
        r"(?i)temperatura alta|alta temperatura|T suficientemente grande",
    ),
    # --- 2026-11-25, linear relay read: Observación 25's tie with the ASYMPTOTIC margin holds only
    # when the rotation spares a slow mode (M=[[1,3/2],[0,1]] breaks it); the abstract, §3.1, §6.1, N.10
    # and NUCLEO said «en todo juego monótono» because the .v took rho = 1 - eta mu as a hypothesis
    # and its header named that rho «the slowest multiplier».
    "obs25_asymptotic": (
        r"\(1-(?:\|\\lambda\||\\vert\\lambda\\vert)(?:_\{\\text\{lenta\}\})?\)\s*(?:\\le|=)\s*\\eta",
        r"(?i)modo (?:m[aá]s )?lento|rotaci[oó]n|un paso|A_G ?w ?= ?0",
    ),
    # --- 2026-11-06: «obstrucciones» counted four different lists (relay read, 2026-10-31) ---
    # The slow game has four named obstructions (congelamiento, hoja conservada, silla,
    # dirección neutra); each passage groups them differently, so a count must name its
    # members. «cabeza» is the unrelated cellular-automaton list (why a rule cannot live in
    # one head), which names its members by number.
    "obstruction_count": (
        r"(?i)\b(?:dos|tres|cuatro) (?:obstrucciones|obstáculos)\b",
        r"(?i)congela|hoja conservada|silla|direcci[oó]n neutra|\bcabeza\b",
    ),
    # --- 2026-11-07, committee round 3: the appendix tables restated Proposición 24 without
    # «W_q invertible». A dissipative W_qW_v only makes W_q surjective; the strict convexity of
    # φ(p)=ln Z(W_qp/T), hence the unique minimum, needs it injective. Proposición 25 has no
    # entry on purpose: «los dos lazos disipativos» already implies M, W_P, W_E invertible
    # (sym(MᵀW_P)≺0 makes the square product nonsingular), so its restatements lose nothing.
    "prop24_wq": (
        r"(?i)syss[^.;|]{0,80}(?:lazo|disipativ)|(?:lazo|disipativ)[^.;|]{0,60}\bsyss\b"
        r"|cualesquiera regiones admisibles[^.;|]{0,80}disipativ",
        r"W_q\$? invertible",
    ),
}


def test_restatements_carry_their_hypotheses():
    text = _paper()
    bad = [
        f"{k}: {s}"
        for k, (trig, scope) in RESTATEMENTS.items()
        for s in unscoped(text, trig, scope)
    ]
    assert not bad, "\n".join(bad)


def test_restatement_detectors_are_not_vacuous():
    # The sentences as they stood before the 2026-10-15 fix.
    old = {
        "bridge": "Llevarlo a esa ecuación pide además la estabilidad rápida en todo el espacio y otras tres hipótesis.",
        "reparam": "la segunda se repara midiendo la estabilidad, y la tercera se quita reparametrizando las reglas.",
        "cor6": "las que se factorizan como una vecina por una función no balanceada de las demás fallan.",
        "admissible": "si el lazo es disipativo vale con cualesquiera regiones dadas, y pedirla exige que lo sea.",
        "iff_edge": "vale sobre toda configuración **syss** el lazo consulta–valor es disipativo.",
        "rotation": "con parte antisimétrica no removible, se pierde girando.",
        "partition": "con esa precedencia los seis destinos parten las órbitas.",
        "own_bridge": "la vía propia, a pasos constantes (Apéndice K.14), pide sólo la estabilidad rápida local.",
        "no_nash": "ningún punto de reposo es un equilibrio del que a ningún jugador le convenga apartarse.",
        "oscillation": "el lazo manda aumentar de un lado y reducirlo del otro, y oscila (mecanizado, Apéndice O).",
        "no_nash_old": "ningún punto estacionario no-cero es un equilibrio de Nash.",
        "oscillation_bucle": "el bucle de §3.2 oscila a través de la frontera (Apéndice O).",
        # 2026-10-31, verbatim from the paper before the relay-read fix
        "obs8_slice": "lo sigue siendo en toda una bola de parámetros (Observación 8, ⊢)",
        "prop25_dissipative": "la convergencia global la da una log-partición conjunta (Proposición 25, fila propia)",
        "obs5_decay": "prueba que el flujo de reglas del agente **deja $W_v$ intacta**.",
        "obs5_decay_nunca": "a escala lenta porque el flujo de reglas nunca toca $W_v$\n(Observación 5, Apéndice K)—: la tasa",
        "obs5_decay_toca": "no qué valoro,\n$W_v$, que su propio aprendizaje no toca—) o lo **tangible**",
        "cor6_hot": "una familia de reglas separables por coordenada falla necesariamente (Corolario 6, Apéndice L.4)",
        # 2026-11-06, verbatim from the paper before the naming pass
        "obstruction_count": "**Una sola convexidad detrás de dos obstrucciones.**",
        "obstruction_count_old": "cuadrática en $\\overline W$** quita las dos obstrucciones, y la parte de estabilidad del Teorema 1 pasa a tener una instancia",
        # 2026-11-25, verbatim from the abstract before the linear relay read
        "obs25_asymptotic": "En todo juego monótono, con paso chico, la pendiente de la reacción por el margen de continuación no pasa del paso, $\\gamma(1-|\\lambda|)\\le\\eta$.",
        # 2026-11-07, verbatim from the K.10 table before round 3
        "prop24_wq": "atracción global con cualesquiera regiones admisibles si el lazo es disipativo, y sobre toda configuración admisible syss lo es, salvo el borde semidefinido (Proposición 24)",
    }
    for k, sentence in old.items():
        trig, scope = RESTATEMENTS[
            k.removesuffix("_old")
            .removesuffix("_bucle")
            .removesuffix("_toca")
            .removesuffix("_nunca")
        ]
        assert unscoped(sentence, trig, scope), k


def test_no_hand_typed_range_of_definitions_outside_table_labels():
    # "no consecuencia de las Definiciones 1–4" twice named a range where the reason was one
    # definition, and the range left out Definición 5. A range is a hand-typed list that a
    # renumbering silently changes; a table row may still group results by range.
    hits = [
        line[:120]
        for line in _paper().split("\n")
        if re.search(r"Definiciones \d+\s*[–-]\s*\d+", line)
        and not line.startswith("| Definiciones")
    ]
    assert not hits, "\n".join(hits)


def test_coq_line_count_in_paper_matches_theories():
    # The §6.4 headline line count drifted twice in one session (2026-10-12) as proofs were
    # added; it is recomputed here from the files it describes.
    n = sum(
        len(f.read_text(encoding="utf-8").splitlines())
        for f in (ROOT / "coq" / "theories").glob("*.v")
    )
    sys.path.insert(0, str(ROOT / "analysis"))
    import counts

    m = re.search(r"\d{3} teorías, (\d+) líneas", counts.strip(_paper()))
    assert m, "the §6.4 headline must state the line count"
    assert int(m.group(1)) == n, (int(m.group(1)), n)


# --- the site's periodic table shows the paper's E.3 (2026-10-16) -----------------------
# sources/tabla-periodica-extensiva.md feeds artifacts/web/tabla-periodica.html. Its F6 row had
# stayed at «~ ⊢ ~ ∅ ~ ⊢» after the paper proved F6's vacío and ciclo (Proposición 3): the site
# showed a weaker claim than the paper. Same rows, same marks, both directions.
def e3_rows(text: str) -> dict[str, list[str]]:
    return {
        m.group(1): [c.strip() for c in m.group(0).split("|")[2:-1]]
        for m in re.finditer(r"^\| \*\*(F\d)\*\*[^\n]*", text, re.M)
    }


def test_site_periodic_table_matches_appendix_e3():
    tabla = (ROOT / "sources" / "tabla-periodica-extensiva.md").read_text(encoding="utf-8")
    paper, site = e3_rows(_paper()), e3_rows(tabla)
    assert paper and paper.keys() == site.keys(), (sorted(paper), sorted(site))
    diff = {k: (paper[k], site[k]) for k in paper if paper[k] != site[k]}
    assert not diff, diff


def test_e3_rows_detector_is_not_vacuous():
    old = "| **F6** 2 mapas fijos | ~ | ✓ | ~ | ∅ | ~ | ✓ |"
    new = "| **F6** 2 mapas fijos | ✓ | ✓ | ✓ | ∅ | ~ | ✓ |"
    assert e3_rows(old)["F6"] != e3_rows(new)["F6"]


def test_web_showcase_count_in_readme_matches_build_list():
    # README.md said «curaduría de 27» while ALL_THEORIES held 29 (found 2026-10-25); nothing
    # tied the number to the list it names.
    import ast

    src = (ROOT / "analysis" / "build_coq_web.py").read_text(encoding="utf-8")
    m = re.search(r"ALL_THEORIES\s*=\s*(\[.*?\])", src, re.S)
    assert m, "ALL_THEORIES not found in analysis/build_coq_web.py"
    n = len(ast.literal_eval(m.group(1)))
    sys.path.insert(0, str(ROOT / "analysis"))
    import counts

    t = counts.strip((ROOT / "README.md").read_text(encoding="utf-8"))
    got = [int(x) for x in re.findall(r"curaduría de (\d+)", t)]
    assert got, "README.md no longer states the showcase size; update this guard"
    assert all(g == n for g in got), (got, n)


FRONT_DOCS = (
    "README.md",
    "NUCLEO.md",
    "manuscript/GUIA_DE_LECTURA.md",
    "sources/coq-verification-table.md",
    "coq/TEST_SUMMARY.md",
)


def test_the_asymptotic_tie_carries_its_condition_outside_the_paper_too():
    """The same restatement in the series, the doors and the tables (2026-11-25)."""
    trig, scope = RESTATEMENTS["obs25_asymptotic"]
    files = [ROOT / r for r in FRONT_DOCS] + sorted((ROOT / "manuscript").glob("volumen-*.md"))
    bad = [
        f"{p.relative_to(ROOT)}: {s}"
        for p in files
        for s in unscoped(p.read_text(encoding="utf-8"), trig, scope)
    ]
    assert not bad, "\n".join(bad)
