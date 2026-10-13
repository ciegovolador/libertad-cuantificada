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
        if "→" in m.group(
            2
        ):  # an explicit history ("11→15 Qed") cites the new value last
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
            for b in stale_qed_citations(
                (ROOT / rel).read_text(encoding="utf-8"), counts
            )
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
        window = text[m.end(): end if end != -1 else len(text)]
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
        int(m.group(1))
        for m in re.finditer(r"(\d+) mediciones (?:de amplitud|no circulares)", t)
    ]
    assert measured, "the paper must cite the amplitude measurements"
    assert all(n == configs * per for n in measured), (measured, configs * per)
    assert f"{configs} configuraciones sintéticas" in t


# --- E.3 census restated in §6.1 --------------------------------------------------------


def e3_census(text: str):
    rows = re.findall(r"^\| \*\*F\d\*\*[^\n]*", text, re.M)
    cells = [c.strip() for r in rows for c in r.split("|")[2:-1]]
    rest = [c for c in cells if "⊢" not in c and c not in ("∅", "—")]
    return {
        "cells": len(cells),
        "proved": sum("⊢" in c for c in cells),
        "empty": sum(c == "∅" for c in cells),
        "impossible": sum(c == "—" for c in cells),
        "rest": len(rest),
        "conj_only": sum("~" in c and "≈" not in c for c in rest),
        "heur_only": sum("≈" in c and "~" not in c for c in rest),
        "both": sum("~" in c and "≈" in c for c in rest),
        "conj_marks": sum(c.count("~") for c in cells),
        "heur_marks": sum(c.count("≈") for c in cells),
    }


def test_e3_census_in_section_6_1_matches_tables():
    t = _paper()
    c = e3_census(t)
    m = re.search(
        r"De las\s+(\d+) celdas de las dos tablas \(E\.3\): (\d+) llevan al menos una marca \*\*⊢\*\*, "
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
        yield from re.split(
            r"(?:(?<=[.;])|(?<=[.;]\*\*))\s+(?=[A-ZÁÉÍÓÚ*¿(«])|\s\|\s", flat
        )


def unscoped(text: str, trigger, scope):
    return [
        s[:160]
        for s in sentences(text)
        if re.search(trigger, s) and not re.search(scope, s)
    ]


GLOBAL_FALSE = r"(?i)estabilidad rápida global[^.;]{0,40}\bfalsa\b|\bglobal, falsa\b|falsa en los subsistemas"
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


def test_coq_line_count_in_paper_matches_theories():
    # The §6.4 headline line count drifted twice in one session (2026-10-12) as proofs were
    # added; it is recomputed here from the files it describes.
    n = sum(
        len(f.read_text(encoding="utf-8").splitlines())
        for f in (ROOT / "coq" / "theories").glob("*.v")
    )
    m = re.search(r"\d{3} teorías, (\d+) líneas", _paper())
    assert m, "the §6.4 headline must state the line count"
    assert int(m.group(1)) == n, (int(m.group(1)), n)
