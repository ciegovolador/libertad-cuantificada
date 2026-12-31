"""The essence does not drift: the roots stay where a reader meets the work, and the text that describes
the text only shrinks (author, 2026-11-07; estrategia editorial §10, `reviews/division/la-esencia-2026-11-07.md`).

Four months after the first draft, every guard of the project passed and the essence was gone from the
front: Lewin, the subject of the first sentence on 2026-07-02, appeared zero times in the eight volumes;
the experiment the project began with (identity against culture, R0) had no volume; and the text whose
subject is the text had grown from about 5 % of the body to a third. Each guard checked a piece against
the layer below it. None checked the whole against its origin.

The numbers come from `analysis/essence_check.py`. Ceilings only go down and floors only go up: when a
change improves a number, move the bound in the same change, as with the paper's cadence (STYLE_GUIDE
§XXIII).
"""

import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "analysis"))
import essence_check  # noqa: E402

# Measured 2026-11-07. Move each bound toward the goal when a change earns it, never away.
SELF_DESCRIPTION_CEILING = 6.8  # 6.8 after the linear relay read (2026-11-26); % of the body whose subject is the text (§5.1, §6.1): 33.2 on
# 2026-11-07 morning, 18.3 after the first cut (8.8 points of it reclassifying §5), 8.8 after §5.1 and §6.1
ROOTS_AT_THE_DOOR_FLOOR = (
    7  # of 7 (1 before the essence plan), present in the abstract and §1 with every marker
)
ROOTS_WITHOUT_A_VOLUME_CEILING = 0  # of 7 (6 before the plan; volume 3 carries identidad-cultura)
ROOTS_WITHOUT_A_HOME_CEILING = 0  # of 7 (4 before the plan)
SERIES_ROOT_SHARE_FLOOR = 35.8  # % of the series' words in root volumes (26.4 before the plan; 35.8 after the octava cuts, 2026-11-25)

# The noise of the body's prose (2026-11-12, second pass; `prose_noise`); lowered the same day after the
# door was rewritten (34.5 / 27.3 / 14.4 / 4.0 / 583 before). Today against the first draft.
NOISE_CEILING = {
    "frase_media": 21.3,  # words per sentence (23.4 on 2026-07-02); 21.5 after the octava pass, 21.3 after the linear relay read (2026-11-26)
    "frases_largas_pct": 1.4,  # % of sentences over 40 words (7.9)
    "punteros_por_mil": 11.3,  # «§n» and «Apéndice X» per thousand words (3.9)
    "meta_por_mil": 2.4,  # Coq, marks, «el paper», «estatus» per thousand words (1.1)
    "resumen_palabras": 398,  # the abstract (156)
}

M = essence_check.measure()


def test_every_body_section_is_classified():
    """A new section of the body is door, core, second thread, related work or self-description."""
    assert not M["sin_clase"], "classify in essence_check.SECTION_CLASS: " + ", ".join(
        M["sin_clase"]
    )


def test_self_description_only_shrinks():
    share = M["cuerpo"].get("autodescripcion", 0)
    assert share <= SELF_DESCRIPTION_CEILING, (
        f"{share} % of the body describes the text (ceiling {SELF_DESCRIPTION_CEILING}); cut it "
        "with the self-description-cutter skill, do not add to it"
    )


def test_the_roots_do_not_leave_the_door():
    n = M["raices_en_la_puerta"]
    assert n >= ROOTS_AT_THE_DOOR_FLOOR, (
        f"only {n} roots at the door (floor {ROOTS_AT_THE_DOOR_FLOOR})"
    )


def test_the_series_does_not_lose_roots():
    assert M["raices_sin_volumen"] <= ROOTS_WITHOUT_A_VOLUME_CEILING
    assert M["raices_sin_hogar"] <= ROOTS_WITHOUT_A_HOME_CEILING
    assert M["serie"]["raiz"] >= SERIES_ROOT_SHARE_FLOOR


def test_every_volume_has_its_entry_in_the_map():
    ids = {
        line.split()[1][:8]
        for p in essence_check.VOLUMES
        for line in p.read_text(encoding="utf-8").splitlines()
        if line.startswith("id: ")
    }
    assert ids == set(essence_check.VOLUME_CARRIES), "update VOLUME_CARRIES (and estrategia §10)"
    assert all(r in essence_check.ROOTS for v in essence_check.VOLUME_CARRIES.values() for r in v)


def test_the_root_detector_is_not_vacuous():
    """On the first draft: five roots present, and the two it did not have yet absent."""
    try:
        draft = subprocess.run(
            ["git", "show", f"{essence_check.ORIGIN}:manuscript/paper.md"],
            cwd=ROOT,
            capture_output=True,
            text=True,
            check=True,
        ).stdout
    except (subprocess.CalledProcessError, FileNotFoundError):
        draft = ""
    if draft:  # a shallow clone has no history; the sentences below still run
        present = {k for k in essence_check.ROOTS if essence_check.root_present(k, draft)}
        assert present == {"lewin", "respuesta", "medir", "identidad-cultura", "cierre"}, present
    # a root with two halves needs both: the measuring alone is not the root
    assert not essence_check.root_present("medir", "la libertad se mide empujando")
    assert essence_check.root_present(
        "medir", "se mide empujando; si el campo es cautivo, conviene cambiar el juego"
    )


def test_the_prose_gets_no_noisier():
    """Each number only goes down; when a cut lowers one, lower its ceiling in the same change."""
    worse = {k: (v, NOISE_CEILING[k]) for k, v in M["ruido"].items() if v > NOISE_CEILING[k]}
    assert not worse, f"(today, ceiling): {worse}; see reviews/division/esencia-ruido-2026-11-12.md"


def test_the_noise_detector_is_not_vacuous():
    """The first draft is quieter than today on every measure, and a table row is not a sentence."""
    try:
        draft = subprocess.run(
            ["git", "show", f"{essence_check.ORIGIN}:manuscript/paper.md"],
            cwd=ROOT,
            capture_output=True,
            text=True,
            check=True,
        ).stdout
    except (subprocess.CalledProcessError, FileNotFoundError):
        draft = ""
    if draft:
        # pinned to the first draft's own numbers, not to «quieter than today»: on 2026-11-13 the body's
        # long sentences (7.7 %) went below the draft's (7.9 %), and the old premise failed by success
        origin = essence_check.prose_noise(draft)
        assert origin == {
            "frase_media": 23.4,
            "frases_largas_pct": 7.9,
            "punteros_por_mil": 3.9,
            "meta_por_mil": 1.1,
            "resumen_palabras": 156,
        }, origin
    table = (
        "## Resumen\nUna.\n\n## 1. X\n\n| " + "celda " * 60 + "|\n\nCorta frase de prueba aquí.\n"
    )
    assert essence_check.prose_noise(table)["frases_largas_pct"] == 0


# A proved fact whose only home is the open-problems list (2026-11-12, full relay read). Apéndice N,
# item 10 held the mechanized tie between the two freedoms («más libertad-de-meta va con más margen de
# continuación», γR0² = λ_cult/μ_cult), the one theorem that says why there are two; its only other
# home was its own Apéndice O row. A proved result gets a numbered statement in its section; then
# lower the ceiling.
PROVED_IN_OPEN_PROBLEMS_CEILING = 0  # items 7 and 10 became Observaciones 22 and 24 (2026-11-12)


def proved_open_problem_rows(paper: str) -> list[str]:
    import re

    return re.findall(r"(?m)^\| (Apéndice N, ítem \d+)[^|]*\| ⊢", paper)


def test_no_proved_result_lives_only_in_the_open_problems():
    rows = proved_open_problem_rows(essence_check.PAPER.read_text(encoding="utf-8"))
    assert len(rows) <= PROVED_IN_OPEN_PROBLEMS_CEILING, (
        f"{rows}: a ⊢ fact homed in Apéndice N; state it as a numbered result where it belongs"
    )
    assert proved_open_problem_rows("| Apéndice N, ítem 3, algo | ⊢ | x |") == [
        "Apéndice N, ítem 3"
    ]
    assert not proved_open_problem_rows("| Apéndice N, ítem 3, algo | ◐ | x |")


# A mechanization claim inside the open-problems list must name what is mechanized (2026-11-13). N.10
# said «eso es lo mecanizado» of a proved inequality with no numbered result and no Apéndice O row, and
# N.11 placed «está mecanizada» after a textbook identity while the mechanized object was Observación 16.
# PROVED_IN_OPEN_PROBLEMS_CEILING could not see either: it reads only ledger rows.
_NAMED = r"(?:Observación|Proposición|Teorema|Corolario|Lema|Definición) \d+|Apéndice K\.\d+"


def unnamed_mechanization_claims(paper: str) -> list[str]:
    import re

    a, b = paper.find("## Apéndice N."), paper.find("## Apéndice O.")
    n = paper[a:b] if a != -1 and b != -1 else paper
    bad = []
    for m in re.finditer(r"mecaniz\w*", n):
        window = n[max(0, m.start() - 250) : m.end() + 250]
        if not re.search(_NAMED, window):
            bad.append(" ".join(n[max(0, m.start() - 80) : m.end() + 40].split()))
    return bad


def test_mechanization_claims_in_the_open_problems_name_their_result():
    bad = unnamed_mechanization_claims(essence_check.PAPER.read_text(encoding="utf-8"))
    assert not bad, bad
    assert unnamed_mechanization_claims(
        "el producto queda acotado por el paso —eso es lo mecanizado—"
    )
    assert not unnamed_mechanization_claims("acotado por el paso (Observación 25), mecanizado")


def test_no_idea_of_the_origin_leaves_the_paper_silently():
    """The ideas of the origin (51 on 2026-11-13, six more from the 07-03 synthesis on 2026-11-25): each is
    in the paper, or its removal is recorded."""
    paper = essence_check.PAPER.read_text(encoding="utf-8")
    assert not essence_check.origin_ideas_missing(paper), essence_check.origin_ideas_missing(paper)
    assert len(essence_check.ORIGIN_IDEAS) == 57
    # not vacuous: with the subjectivity of the field gone, the guard fails
    gone = paper.replace("distinta persona", "otra cosa")
    assert any(n.startswith("O3 ") for n in essence_check.origin_ideas_missing(gone))


def test_origin_idea_patterns_miss_their_decoys():
    """A pattern that matches other text says an idea is there when it is not (S1–S3, 2026-11-25)."""
    for name, decoys in essence_check.ORIGIN_IDEAS_DECOYS.items():
        pattern = dict(essence_check.ORIGIN_IDEAS)[name]
        for decoy in decoys:
            assert not re.search(pattern, decoy), (name, decoy)


# Every layer, not only the body (2026-11-13, fifth pass). The appendices, 80 % of the paper, were at
# 40.6 words per sentence and 41.6 % over 40 words while the body's ceilings held; the series at 24.6
# and 10.6 %. After the split: below the first draft (23.4 and 7.9 %) in all three layers.
APPENDIX_NOISE_CEILING = {
    "frase_media": 21.9,
    "frases_largas_pct": 3.4,
}  # 21.9 after the linear relay read (2026-11-26); 22.3 after the octava A–J cuts, 3.4 after K first half, 22.1 after K second half (2026-11-25)
SERIES_NOISE_CEILING = {
    "frase_media": 19.6,
    "frases_largas_pct": 0.0,
}  # 19.6 after the octava series cuts (2026-11-25)


def test_every_layer_gets_no_noisier():
    for name, now, ceiling in (
        ("apéndices", M["ruido_apendices"], APPENDIX_NOISE_CEILING),
        ("serie", M["ruido_serie"], SERIES_NOISE_CEILING),
    ):
        worse = {k: (now[k], v) for k, v in ceiling.items() if now[k] > v}
        assert not worse, f"{name} (today, ceiling): {worse}"


def test_the_layer_splitter_is_not_vacuous():
    """A heading or a list item is not glued to a sentence; «(ii)» and «$x$» may start one."""
    long = " ".join(["palabra"] * 45) + "."
    assert essence_check.layer_noise(long)["frases_largas_pct"] == 100.0
    glued = "## Un título largo de sección\n\nUna frase corta acá. (ii) Otra frase corta acá."
    assert essence_check.layer_noise(glued)["frases_largas_pct"] == 0.0
