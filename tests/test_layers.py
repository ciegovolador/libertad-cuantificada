"""Each layer cites only the layer right below it, and never one above (author, 2026-11-06).

The work has four layers, as layered software does (README «Las capas», STYLE_GUIDE §XXV):

    1 divulgation (posts, to be written) -> 2 introductory (the volumes) -> 3 academic (the paper)
    -> 4 hard data (Coq and code)

Every page of the site has a `layer` in `analysis/nav_map.py`; labs are not a layer, each belongs to
one. On 2026-11-06 the tree broke the rule in five directions at once: the volumes named Coq theorems
and files (two layers down), the paper page linked the series and the introductory side, the labs
cited the volumes with `[[vol:]]` (up), `.v` comments named volumes (up two), and 211 `.v` files named
the paper or one of its results (up). This file checks each direction. The last one is a ceiling that only goes down, as
the paper's cadence is (STYLE_GUIDE §XXIII).
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "analysis"))
import build_web  # noqa: E402
import nav_map  # noqa: E402

VOLUMES = sorted((ROOT / "manuscript").glob("volumen-*.md"))
PAPER = ROOT / "manuscript" / "paper.md"
COQ = sorted((ROOT / "coq" / "theories").glob("*.v")) + sorted(
    (ROOT / "coq" / "theories_native").glob("*.v")
)

# What a citation of each layer looks like inside a page builder.
CITES = {
    2: re.compile(r"\[\[vol:[0-9a-f]{8}\]\]"),  # a volume
    3: re.compile(r"\[\[ref:[0-9a-f-]+\]\]"),  # a paper result
    4: re.compile(r"""href=["'](?:\./)?coq/"""),  # a Coq page
}
BUILDERS = {"tabla-periodica": "build_tabla.py", "mapa-conceptual": "build_mapa.py"}

# Text that names a volume or the series: a number, a file, or a volume's title. The titles come
# from the volumes' front matter, so a new volume is covered by itself. 2026-11-07 (comité, ronda
# 3): `EmpujarUnaRegla.v` carried volume 6's title in its name, header and theorems, and the number
# pattern alone never saw it.
import volume_refs  # noqa: E402

_TITLES = [title for _, (_, title, _) in volume_refs.volumes().items()]
VOLUME_REF = r"\bvolumen \d|volumen-\d|serie\.html|\bla serie de ocho|series-plan"
VOLUME_NAME = re.compile(VOLUME_REF, re.I)
# In coq/ a title is a citation. In the paper it is not: the volumes took their titles from the
# paper's own phrases (§3.2 «La libertad no se siente; se mide», the gloss «seguir siendo uno
# mismo»), so there only numbers and files count.
VOLUME_NAME_IN_COQ = re.compile(VOLUME_REF + "|" + "|".join(re.escape(t) for t in _TITLES), re.I)
# Text, in a .v comment, that names a paper result.
PAPER_RESULT = re.compile(
    # «Corolario 3.9» is another paper's numbering (arXiv:2506.06194 in BalanceContractsAlongTheSlowStep.v);
    # this paper's results never carry a dotted number (2026-11-26)
    r"(?:Proposici[oó]n|Observaci[oó]n|Definici[oó]n|Corolario|Lema|Teorema) \d+(?!\.\d)"
    r"|Ap[eé]ndice [A-O]\b|\bpaper\b"
    # identifiers and short labels name the paper too (comité, ronda 3): lema3_iota_iso, K.14
    r"|\b(?:lema|proposicion|definicion|observacion|corolario|teorema)\d+|\b[A-O]\.\d+\b"
)
# The .v files that still name a paper result. It only goes down: lower it when a file is cleaned.
COQ_NAMING_PAPER_CEILING = 217  # 211 by prose; re-measured 2026-11-07 with identifiers and K.n; 219 on 2026-11-25 (linear relay read); 217 on 2026-11-26


def _builder(slug: str) -> Path | None:
    name = BUILDERS.get(slug) or f"build_{slug.removesuffix('-lab').replace('-', '_')}_lab.py"
    p = ROOT / "analysis" / name
    return p if p.exists() else None


def citation_violations(layer: int, text: str) -> list[str]:
    """Citations a page of `layer` may not make: to a layer above, or two or more below."""
    return [
        f"cites layer {target}"
        for target, pat in CITES.items()
        if pat.search(text) and target not in (layer, layer + 1)
    ]


def test_every_page_has_a_layer():
    for e in nav_map.ROUTE:
        assert e["layer"] in (0, 1, 2, 3, 4), e["slug"]
        if e["slug"].endswith("-lab"):
            assert e["layer"] in (1, 2, 3, 4), (
                f"{e['slug']}: a lab belongs to one of the four layers"
            )


def test_labs_cite_only_their_layer_and_the_one_below():
    bad = []
    for e in nav_map.ROUTE:
        if e["layer"] == 0 or (b := _builder(e["slug"])) is None:
            continue
        for v in citation_violations(e["layer"], b.read_text(encoding="utf-8")):
            bad.append(f"{e['slug']} (layer {e['layer']}): {v}")
    assert not bad, "\n".join(bad)


def test_volumes_cite_the_paper_and_not_coq_or_code():
    bad = []
    for p in VOLUMES:
        for i, line in enumerate(p.read_text(encoding="utf-8").splitlines(), 1):
            if line.startswith("<!--"):
                continue  # the generated-definitions banner names its generator
            if re.search(r"\bCoq\b|\.v\b|coq/|check\.sh|analysis/|\.py\b", line):
                bad.append(f"{p.name}:{i}: {line.strip()[:90]}")
        for target in re.findall(r"^\[[^\]]+\]: (\S+)", p.read_text(encoding="utf-8"), re.M):
            if not re.match(
                r"(?:\./)?(?:paper\.md|volumen-\d+-[a-z0-9-]+\.md)(?:#|$)|https?://", target
            ):
                bad.append(f"{p.name}: a link to {target}")
    assert not bad, "\n".join(bad)


def test_the_paper_does_not_name_the_series():
    hits = [
        f"paper.md:{i}: {line.strip()[:90]}"
        for i, line in enumerate(PAPER.read_text(encoding="utf-8").splitlines(), 1)
        if VOLUME_NAME.search(line)
    ]
    assert not hits, "\n".join(hits)


def test_the_paper_page_links_no_upper_page():
    links = build_web.toolbar_links()
    assert "serie.html" not in links and "volumen-" not in links
    for slug in re.findall(r'href="([a-z-]+)\.html"', links):
        if any(e["slug"] == slug for e in nav_map.ROUTE):
            assert nav_map.layer_of(slug) >= 3, f"the paper's toolbar links {slug}, above it"
    for slug in nav_map.PAPER_LAB_CHIPS.values():
        html = build_web.inject_paper_lab_chips(
            "".join(f'<h2 id="h">{k} x</h2>' for k, v in build_web.chip_labs().items() if v == slug)
        )
        if nav_map.layer_of(slug) < 3:
            assert f"{slug}.html" not in html, f"a chip of the paper links {slug}, above it"


def test_coq_docs_cite_no_volume():
    """`coq/TEST_SUMMARY.md` is the bridge from Coq to the paper; it named three volumes until
    2026-11-06, because `analysis/volume_refs.py` listed it among the files that cite volumes."""
    for p in sorted((ROOT / "coq").glob("*.md")):
        text = p.read_text(encoding="utf-8")
        assert "][v:" not in text and not VOLUME_NAME_IN_COQ.search(text), p.name


def test_coq_names_no_volume():
    hits = [
        f"{p.name}: {m.group(0)}"
        for p in COQ
        for m in VOLUME_NAME_IN_COQ.finditer(p.read_text(encoding="utf-8"))
    ]
    assert not hits, "\n".join(hits)


def coq_files_naming_the_paper() -> list[str]:
    return [p.name for p in COQ if PAPER_RESULT.search(p.read_text(encoding="utf-8"))]


def test_coq_naming_the_paper_only_goes_down():
    """A `.v` file is hard data and should not name a paper result; the link lives one layer up, in
    Apéndice O and the verification tables. 211 files did on 2026-11-06. A new file must not add one."""
    n = len(coq_files_naming_the_paper())
    assert n <= COQ_NAMING_PAPER_CEILING, (
        f"{n} .v files name a paper result (ceiling {COQ_NAMING_PAPER_CEILING}); name the "
        "mathematics in the comment, and the paper result in Apéndice O"
    )


def test_the_layer_detectors_are_not_vacuous():
    assert citation_violations(3, "<p>[[vol:8b1b0f28]]</p>")  # academic lab citing a volume
    assert citation_violations(2, '<a href="coq/x.html">')  # introductory lab skipping the paper
    assert not citation_violations(3, "[[ref:b207168f-0000]] and <a href='coq/x.html'>")
    assert not citation_violations(2, "[[vol:8b1b0f28]] [[ref:b207168f-0000]]")
    assert VOLUME_NAME.search("ver el volumen 6") and not VOLUME_NAME.search("contrae volumen")
    assert VOLUME_NAME_IN_COQ.search("(* EMPUJAR UNA REGLA: *)") and not VOLUME_NAME.search(
        "Empujar una regla"
    )
    assert PAPER_RESULT.search("(* Proposicion 24(ii) *)") and PAPER_RESULT.search(
        "(* as in the paper *)"
    )
    assert not PAPER_RESULT.search("(* lema *)")


def test_the_paper_naming_detector_skips_other_papers_numbering():
    """«Corolario 3.9» of an external paper is not a result of this one; «Proposicion 7(i)» is."""
    assert not PAPER_RESULT.search("y Peyre, arXiv:2506.06194, Corolario 3.9.")
    assert PAPER_RESULT.search("-- Proposicion 7(i) --")
    assert PAPER_RESULT.search("Observacion 25")
