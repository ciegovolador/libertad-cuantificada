"""The series on the site (estrategia editorial 2026-11-06, §2: one source, every format).

`analysis/build_volumes_web.py` renders each `manuscript/volumen-*.md` into the site with the paper's
own pipeline. Until 2026-11-06 the eight volumes, the series' foundational papers, reached no page.
"""

import re
import sys
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "analysis"))
import build_volumes_web as bv  # noqa: E402
import paper_refs  # noqa: E402

WEB = ROOT / "artifacts" / "web"


def _uid(display: str) -> str:
    return next(u for u, d in paper_refs.displays().items() if d == display)


def test_site_links_point_at_paper_statements_and_volume_pages():
    text = (
        f'[b207168f]: paper.md#32-x "ref:{_uid("Proposición 2")}"\n'
        f'[feebe5cc]: paper.md#31-x "ref:{_uid("§3.1")}"\n'
        '[v:e4265d85]: volumen-5-la-atencion-tiene-energia-libre.md "vol:e4265d85-4e17"\n'
    )
    out = bv.site_links(text, {"3.1": "31-persecucion"})
    assert "[b207168f]: paper.html#prop-2" in out
    assert "[feebe5cc]: paper.html#31-persecucion" in out
    assert "[v:e4265d85]: volumen-5-la-atencion-tiene-energia-libre.html" in out


def test_a_heading_missing_from_paper_html_fails_the_build():
    with pytest.raises(KeyError):
        bv.paper_anchor(_uid("§3.1"), {})


def test_every_volume_page_is_cached_by_the_service_worker():
    sw = (ROOT / "analysis" / "sw_template.js").read_text(encoding="utf-8")
    missing = [v.stem for v in bv.volumes() if f"'./{v.stem}.html'" not in sw]
    assert "'./serie.html'" in sw and not missing, missing


def test_the_orchestrator_builds_the_volumes_after_the_paper():
    src = (ROOT / "analysis" / "build_orchestrator.py").read_text(encoding="utf-8")
    assert src.index('"build_web.py"') < src.index('"build_volumes_web.py"')


@pytest.mark.after_build
def test_built_volume_pages_link_only_to_existing_paper_ids():
    if not (WEB / "serie.html").exists() or not (WEB / "paper.html").exists():
        pytest.skip("site not built")
    ids = set(re.findall(r'id="([^"]+)"', (WEB / "paper.html").read_text(encoding="utf-8")))
    bad = []
    for v in bv.volumes():
        page = WEB / f"{v.stem}.html"
        if not page.exists():
            bad.append(f"{page.name} not built")
            continue
        bad += [
            f"{page.name}: #{a}"
            for a in re.findall(r'href="paper\.html#([^"]+)"', page.read_text(encoding="utf-8"))
            if a not in ids
        ]
    assert not bad, bad


def test_every_volume_page_links_the_lab_that_runs_its_example():
    """Each volume's example can be run in a lab. The volumes are the introductory layer and the labs
    built so far the academic one, so the volume page links down to the lab and the lab does not
    name the volume (STYLE_GUIDE §XXV, 2026-11-06). Earlier that day the labs cited the volumes with
    `[[vol:]]`, a link upward."""
    import nav_map
    import volume_refs

    ids = {uid[:8]: n for uid, (n, _, _) in volume_refs.volumes().items()}
    assert set(bv.VOLUME_LABS) == set(ids), "every volume needs its lab, and only volumes"
    for vid, target in bv.VOLUME_LABS.items():
        slug, _, anchor = target.partition("#")
        assert nav_map.layer_of(slug) in (2, 3), (
            f"volumen {ids[vid]}: {slug} is not the volumes' layer or the one below"
        )
        # the link must reach the panel that runs the example (ronda 3: volume 6 pointed at a lab
        # with no cube keys, no push and no majority)
        builder = ROOT / "analysis" / f"build_{slug.removesuffix('-lab').replace('-', '_')}_lab.py"
        assert anchor, (
            f"volumen {ids[vid]}: {slug} without the anchor of the panel that runs its example"
        )
        assert f'id="{anchor}"' in builder.read_text(encoding="utf-8"), (
            f"volumen {ids[vid]}: no panel #{anchor} in {builder.name}"
        )


def test_an_unknown_volume_token_fails_the_build():
    import volume_refs

    assert "volumen 6" in volume_refs.resolve_tokens(
        "[[vol:e4265d85]]"
    )  # 5 until volume 3 was inserted
    with pytest.raises(KeyError):
        volume_refs.resolve_tokens("[[vol:00000000]]")


@pytest.mark.after_build  # render_index reads KaTeX from node_modules, which only the build job installs
def test_the_series_page_opens_with_the_thesis_from_its_one_source():
    """The thesis (estrategia editorial §9, 2026-11-07) lives once, in README.md; the series page
    copies it at build time instead of keeping a second copy that could drift."""
    text = bv.thesis()
    assert text.startswith("La libertad es la derivada del vínculo entre una persona y su entorno")
    assert "según el promedio de cuánto cambia la regla" in text
    assert bv.thesis() in bv.render_index(bv.volumes()) or "&" in text


@pytest.mark.after_build  # render_index reads KaTeX from node_modules, which only the build job installs
def test_the_series_page_counts_its_volumes_from_the_files():
    """«Los ocho volúmenes» stayed on the series page after the ninth was written (2026-11-12)."""
    import counts

    page = bv.render_index(bv.volumes())
    assert f"Los {counts.VALUES['volumes_es']()} volúmenes" in page
    for word in counts._ES:
        if word != counts.VALUES["volumes_es"]():
            assert f"Los {word} volúmenes" not in page, word


SERIES_LAYER = 2  # the volumes and serie.html are the introductory layer (STYLE_GUIDE §XXV)


def series_page_link_problems(html: str) -> list[str]:
    """Links in a series page's content that go anywhere but its own layer or the one below."""
    import nav_map

    body = html[html.find('id="contenido"') :]
    bad = []
    for href in re.findall(r'href="([^"#]*)', body):
        if not href or href.startswith(("http://", "https://", "volumenes/")):
            continue
        name = href.removesuffix(".html")
        if href in ("paper.html", "serie.html") or name.startswith("volumen-"):
            continue
        if any(e["slug"] == name for e in nav_map.ROUTE) and nav_map.layer_of(name) in (
            SERIES_LAYER,
            SERIES_LAYER + 1,
        ):
            continue
        bad.append(href)
    return bad


@pytest.mark.after_build
def test_series_pages_link_only_their_layer_and_the_one_below():
    """2026-11-07 (comité, ronda 3): serie.html and the volume pages were not in any layer registry,
    so tests/test_layers.py never judged their links."""
    pages = sorted(WEB.glob("volumen-*.html")) + [WEB / "serie.html"]
    if not all(p.exists() for p in pages):
        pytest.skip("the site is not built")
    bad = {p.name: series_page_link_problems(p.read_text(encoding="utf-8")) for p in pages}
    bad = {k: v for k, v in bad.items() if v}
    assert not bad, bad


def test_series_link_detector_is_not_vacuous():
    page = '<div id="contenido"><a href="paper.html#x">p</a><a href="coq/index.html">c</a></div>'
    assert series_page_link_problems(page) == ["coq/index.html"]


def test_stale_volume_pages_are_detected(tmp_path, monkeypatch):
    """A page whose volume was renamed is removed by the builder (2026-11-12, volume 3 inserted)."""
    import build_volumes_web as bvw

    monkeypatch.setattr(bvw, "WEB", tmp_path)
    (tmp_path / "volumen-3-viejo.html").write_text("x", encoding="utf-8")
    (tmp_path / "volumen-3-nuevo.html").write_text("x", encoding="utf-8")
    vols = [Path("manuscript/volumen-3-nuevo.md")]
    assert [p.name for p in bvw.stale_pages(vols)] == ["volumen-3-viejo.html"]
