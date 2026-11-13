"""Unit tests for analysis/build_web.py pure functions.

These tests cover the core HTML transformation pipeline:
- slugify()
- retag_headers()
- tag_theorem_blocks()
- link_demostracion_pointers()
- autolink_xrefs()
- inject_paper_lab_chips()
- build_sidebar()
"""

import re
import shutil
import sys
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "analysis"))

import build_sw  # noqa: E402
import build_web  # noqa: E402
import nav_map  # noqa: E402
import shared_utils  # noqa: E402


class TestSlugify:
    """Test the slugify function matches build_web.py's algorithm."""

    def test_basic(self):
        assert shared_utils.slugify("Hello World") == "hello-world"

    def test_unicode(self):
        assert shared_utils.slugify("2.1 El campo y la conducta") == "21-el-campo-y-la-conducta"

    def test_special_chars(self):
        # Unicode word chars are preserved; only punctuation stripped
        assert shared_utils.slugify("¿Qué pasa?") == "qué-pasa"

    def test_empty(self):
        assert shared_utils.slugify("") == "sec"
        assert shared_utils.slugify("   ") == "sec"

    def test_dashes(self):
        assert shared_utils.slugify("a---b  c") == "a-b-c"


class TestRetagHeaders:
    """Test retag_headers: math-safe ID assignment on final HTML."""

    def test_numbered_header(self):
        html = "<h2>2.1 El campo y la conducta</h2>"
        out, flat_toc, sec_map, apx_map = build_web.retag_headers(html)
        assert 'id="21-el-campo-y-la-conducta"' in out
        assert flat_toc == [(0, "21-el-campo-y-la-conducta", "2.1 El campo y la conducta")]
        assert sec_map == {"2.1": "21-el-campo-y-la-conducta"}

    def test_unnumbered_header(self):
        html = "<h2>Introducción</h2>"
        out, flat_toc, sec_map, apx_map = build_web.retag_headers(html)
        assert 'id="introducción"' in out
        assert flat_toc == [(0, "introducción", "Introducción")]
        # unnumbered headers don't get sec_map entries
        assert sec_map == {}

    def test_math_in_header(self):
        # KaTeX renders math with hidden MathML that should be stripped
        html = '<h2><span class="katex-mathml"><math>...</math></span><span class="katex-html">E=mc^2</span></h2>'
        out, _, _, _ = build_web.retag_headers(html)
        # Should not contain the MathML garbage in the ID
        assert 'id="emc2"' in out or 'id="e-mc2"' in out

    def test_apendice_f_special(self):
        # F.1 pattern is for proof entries in Apéndice F, gets f- slug
        # but apx_map is only populated for "Apéndice X" headers
        # num_match only matches digit-leading numbers, so F.1 gets no sec_map entry
        html = "<h2>F.1 Observación 1</h2>"
        out, _, sec_map, apx_map = build_web.retag_headers(html)
        assert 'id="f-f-1"' in out
        # This is a proof entry, not an Apéndice header, so no apx_map entry
        assert apx_map == {}
        # num_match only matches digit-leading numbers, so F.1 gets no sec_map entry
        assert sec_map == {}

    def test_apendice_general(self):
        html = "<h2>Apéndice H</h2>"
        out, _, _, apx_map = build_web.retag_headers(html)
        assert apx_map == {"H": "apéndice-h"}


class TestTagTheoremBlocks:
    """Test tag_theorem_blocks: anchors for Definición/Proposición/etc."""

    def test_proposicion(self):
        html = "<blockquote><p><strong>Proposición 8</strong> algo</p></blockquote>"
        out, label_ids = build_web.tag_theorem_blocks(html)
        assert 'id="prop-8"' in out
        assert label_ids["Proposición 8"] == "prop-8"

    def test_multiple(self):
        html = (
            "<blockquote><p><strong>Definición 1</strong></p></blockquote>"
            "<blockquote><p><strong>Lema 2</strong></p></blockquote>"
        )
        out, label_ids = build_web.tag_theorem_blocks(html)
        assert 'id="def-1"' in out
        assert 'id="lema-2"' in out
        assert len(label_ids) == 2


class TestLinkDemostracionPointers:
    """Test link_demostracion_pointers: (Demostración: Apéndice F.9.) -> jump link."""

    # The target is the id retag_headers() gave the subsection's header, whatever scheme
    # produced it: F's headers are f-f-N, G's and K's are ordinary slugs.
    HEADERS = (
        '<h3 id="f-f-9">F.9 x</h3><h3 id="f-f-1">F.1 x</h3><h3 id="f-f-2">F.2 x</h3>'
        '<h3 id="g6-proposición-3">G.6 Proposición 3</h3>'
    )

    def test_basic(self):
        out = build_web.link_demostracion_pointers(self.HEADERS + "(Demostración: Apéndice F.9.)")
        assert '<a class="proof-jump" href="#f-f-9">Demostración: Apéndice F.9</a>' in out

    def test_verificacion(self):
        out = build_web.link_demostracion_pointers(self.HEADERS + "(Verificación: Apéndice F.1.)")
        assert 'href="#f-f-1"' in out
        assert "Verificación: Apéndice F.1</a>" in out

    def test_formalizacion(self):
        out = build_web.link_demostracion_pointers(self.HEADERS + "(Formalización: Apéndice F.2.)")
        assert 'href="#f-f-2"' in out

    def test_a_proof_outside_appendix_f_links_to_its_real_header(self):
        out = build_web.link_demostracion_pointers(self.HEADERS + "(Demostración: Apéndice G.6.)")
        assert 'href="#g6-proposición-3"' in out


class TestAutolinkXrefs:
    """Test autolink_xrefs: cross-references in prose."""

    def test_label_xref(self):
        label_ids = {"Proposición 8": "prop-8"}
        html = "Como dice la Proposición 8, ..."
        out = build_web.autolink_xrefs(html, label_ids, {}, {})
        assert '<a class="xref" href="#prop-8">Proposición 8</a>' in out

    def test_section_xref(self):
        sec_map = {"2.1": "sec-2-1"}
        html = "En la §2.1 vimos que..."
        out = build_web.autolink_xrefs(html, {}, sec_map, {})
        assert '<a class="xref" href="#sec-2-1">§2.1</a>' in out

    def test_apendice_xref(self):
        apx_map = {"H": "apendice-h"}
        html = "Ver Apéndice H para más detalles."
        out = build_web.autolink_xrefs(html, {}, {}, apx_map)
        assert '<a class="xref" href="#apendice-h">Apéndice H</a>' in out

    def test_skips_inside_blockquote(self):
        """Xrefs inside blockquotes (proofs/statements) should NOT be linked."""
        label_ids = {"Proposición 8": "prop-8"}
        html = "<blockquote><p>Ver Proposición 8</p></blockquote>Fuera Proposición 8"
        out = build_web.autolink_xrefs(html, label_ids, {}, {})
        # Inside blockquote: no link
        assert "Ver Proposición 8</p>" in out
        # Outside: linked
        assert '<a class="xref" href="#prop-8">Proposición 8</a>' in out


class TestInjectPaperLabChips:
    """Test inject_paper_lab_chips: paper→lab navigation chips."""

    def test_injects_chip(self):
        # The function uses nav_map.entry_for and nav_map.PAPER_LAB_CHIPS
        html = '<h2 id="21-el-campo-y-la-conducta">2.1 El campo y la conducta</h2>'
        out = build_web.inject_paper_lab_chips(html)
        assert "▶ probalo en el lab" in out
        assert 'href="campo-lab.html"' in out

    def test_chip_survives_a_renamed_heading(self):
        """The chip follows the heading's number, not its slug (2026-11-12, §4.5 renamed)."""
        html = '<h3 id="45-otro-titulo-cualquiera">4.5 Otro título cualquiera</h3>'
        assert 'href="reglas-lab.html"' in build_web.inject_paper_lab_chips(html)

    def test_no_chip_for_unknown(self):
        html = '<h2 id="unknown-section">Unknown</h2>'
        out = build_web.inject_paper_lab_chips(html)
        assert out == html  # unchanged


class TestBuildSidebar:
    """Test build_sidebar: TOC from flat_toc."""

    def test_depth_filtering(self):
        flat_toc = [
            (0, "sec-1", "Sección 1"),
            (1, "sec-1-1", "Subsección 1.1"),
            (2, "sec-1-1-1", "Sub-sub 1.1.1"),  # depth > 1, should be skipped
        ]
        out = build_web.build_sidebar(flat_toc)
        assert "toc-l1" in out
        assert "toc-l2" in out
        # depth 2 should not appear
        assert "sec-1-1-1" not in out


class TestNavMapIntegration:
    """Integration tests with nav_map.PAPER_LAB_CHIPS."""

    def test_all_paper_anchors_exist_in_nav_map(self):
        """Every PAPER_LAB_CHIPS key should have a corresponding entry in nav_map.ROUTE.

        Note: Multiple paper sections can map to the same lab (e.g., §4.1-4.4 all map
        to continuacion-lab). We verify the target lab exists in nav_map.
        """
        for _anchor, slug in nav_map.PAPER_LAB_CHIPS.items():
            entry = nav_map.entry_for(slug)
            # Verify the target lab exists and has a valid paper_anchor
            assert entry["paper_anchor"], f"{slug}: empty paper_anchor"

    @pytest.mark.after_build
    def test_every_chip_key_is_a_heading_of_the_built_paper(self):
        """A key with a dropped accent matched nothing and §4.3/§4.4 lost their chip silently."""
        html = (ROOT / "artifacts" / "web" / "paper.html").read_text(encoding="utf-8")
        assert build_web.stale_chip_keys(html) == []

    def test_anchor_drift_detection(self):
        """Reuse shared_utils validation logic."""
        from shared_utils import validate_paper_anchors

        errors = validate_paper_anchors(nav_map.ROUTE, ROOT / "manuscript" / "paper.md")
        assert not errors, "Anchor drift detected:\n" + "\n".join(errors)


class TestBuildWebPipeline:
    """Integration test for the full build_web.py pipeline."""

    def test_build_web_pipeline_integration(self):
        """Test the complete build_web.py pipeline from markdown to HTML."""

        # Sample markdown with various features
        md = """---
title: "Test Paper"
author: "Test"
date: "2026-01-01"
lang: es
---

## Resumen
Test abstract.

## 2.1 El campo y la conducta
Content with Proposición 1 reference.

> **Proposición 1** This is a test proposition.

## 2.2 Dos jugadores
See §2.1 for details. See Apéndice A for more.

(Demostración: Apéndice F.1.)

## Apéndice A
Appendix content.

### F.1 Observación 1
Proof content.
"""
        # Run the full pipeline
        meta, body_html = build_web.build_body_html(md)
        body_html, flat_toc, sec_map, apx_map = build_web.retag_headers(body_html)
        body_html, label_ids = build_web.tag_theorem_blocks(body_html)
        body_html = build_web.link_demostracion_pointers(body_html)
        body_html = build_web.autolink_xrefs(body_html, label_ids, sec_map, apx_map)
        body_html = build_web.inject_paper_lab_chips(body_html)
        sidebar = build_web.build_sidebar(flat_toc)

        # Verify key outputs
        assert 'id="21-el-campo-y-la-conducta"' in body_html
        assert 'id="22-dos-jugadores"' in body_html
        assert 'id="prop-1"' in body_html
        assert '<a class="xref" href="#prop-1">Proposición 1</a>' in body_html
        assert '<a class="xref" href="#21-el-campo-y-la-conducta">§2.1</a>' in body_html
        assert 'href="#apéndice-a"' in body_html  # Note: accented á
        assert 'href="#f-f-1"' in body_html
        assert "▶ probalo en el lab" in body_html
        assert 'href="campo-lab.html"' in body_html
        assert "toc-l1" in sidebar
        assert "21-el-campo-y-la-conducta" in sidebar

    def test_build_web_output_structure(self):
        """Verify the pipeline produces expected HTML structure."""
        md = """---
title: "Test"
author: "Test"
date: "2026-01-01"
lang: es
---

## 2.1 Sección 1
Content.
"""
        meta, body_html = build_web.build_body_html(md)
        body_html, flat_toc, sec_map, apx_map = build_web.retag_headers(body_html)

        # Should have proper heading IDs
        assert 'id="21-sección-1"' in body_html
        assert len(flat_toc) >= 1
        assert sec_map  # Should have section mappings


@pytest.mark.after_build
def test_sw_version_matches_current_assets():
    """artifacts/web/sw.js is a generated artifact whose SW_VERSION is a
    content hash over STATIC_ASSETS (analysis/build_sw.py). The SW serves
    site.css and other assets cache-first and only purges the stale cache on
    activation of a newer version — so a sw.js carried forward without
    regeneration pins every lab page to whatever site.css was cached the day
    it was last built (incident 2026-09-09: portada showed the new theme,
    every lab showed the old one, because sw.js held an outdated SW_VERSION).
    Run `python analysis/build_sw.py` after touching any cached asset.
    """
    import re as _re

    assets = build_sw._listed_assets()
    assert "./site.css" in assets, "site.css must be in STATIC_ASSETS for the theme to reach labs"
    current = build_sw._content_hash(assets)
    sw_js = (ROOT / "artifacts" / "web" / "sw.js").read_text(encoding="utf-8")
    match = _re.search(r'const SW_VERSION = "([0-9a-f]+)";', sw_js)
    assert match, "SW_VERSION not found in artifacts/web/sw.js"
    assert match.group(1) == current, (
        f"sw.js is stale: SW_VERSION={match.group(1)} but current asset hash "
        f"is {current}. The service worker serves site.css cache-first; "
        "regenerate it with `python analysis/build_sw.py` or every lab page "
        "keeps the old theme."
    )


@pytest.mark.after_build
def test_sw_js_is_valid_javascript():
    """A content hash of malformed shape slips past test_sw_version_matches
    _current_assets (which only compares the hex string), yet a ServiceWorker
    whose script fails to evaluate never installs — no cache, no offline, and
    no cache-bust invalidation, silently. This is the 2026-09-09 incident where
    build_sw.py emitted `const SW_VERSION = <hex>;` as a bare identifier: node
    --check is the cheap authoritative check that the worker can actually load.
    """
    import subprocess

    sw_js = ROOT / "artifacts" / "web" / "sw.js"
    # Captured from `const SW_VERSION = "<hex>";` so the unborn-identifier
    # form (this test's target) is caught by shape, not coincidence.
    head = sw_js.read_text(encoding="utf-8").splitlines()[:15]
    assert any(line.startswith('const SW_VERSION = "') for line in head), (
        "SW_VERSION must be injected as a quoted string (const SW_VERSION = "
        '"<hash>";)... unquoted, it is a bare identifier and the worker dies '
        "at evaluation time"
    )
    if not shutil.which("node"):
        return  # shape guard stands in when node is absent
    result = subprocess.run(["node", "--check", str(sw_js)], capture_output=True, text=True)
    assert result.returncode == 0, (
        f"artifacts/web/sw.js failed node --check (invalid JS, so the worker "
        f"can never install):\n{result.stderr}"
    )


if __name__ == "__main__":
    pytest.main([__file__, "-v"])


@pytest.mark.after_build
def test_every_in_page_link_of_the_built_paper_has_a_target():
    """22 "Demostración: Apéndice G.n" jump links pointed at `f-g-n`, an id scheme that only
    Apéndice F's headers ever had (found 2026-10-15). The builder now resolves the target from
    the real header ids and refuses an unknown one; this checks the shipped page as a whole."""
    html = (ROOT / "artifacts" / "web" / "paper.html").read_text(encoding="utf-8")
    ids = set(re.findall(r'\bid="([^"]+)"', html))
    dead = sorted({h for h in re.findall(r'href="#([^"]+)"', html) if h not in ids})
    assert not dead, dead


def test_proof_pointer_to_a_missing_subsection_fails_the_build():
    import pytest

    html = '<h3 id="g1-x">G.1 Observación 1</h3><p>(Demostración: Apéndice G.2.)</p>'
    with pytest.raises(SystemExit):
        build_web.link_demostracion_pointers(html)
    ok = build_web.link_demostracion_pointers(html.replace("G.2", "G.1"))
    assert 'href="#g1-x"' in ok
