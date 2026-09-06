import shutil

import pytest

"""Smoke tests for the PDF pipeline and figure generators."""

import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

# These exercise the PDF toolchain: pandoc, typst, and the repo-local .venv
# interpreter. None exists in the lint-and-test CI job, so all five failed there
# on tooling absence rather than on anything about the build -- the same
# structural mismatch as the built-page tests. A missing external tool is a SKIP,
# not a failure; failing on it teaches readers to ignore red.
_VENV_PY = ROOT / ".venv" / "bin" / "python"

requires_pandoc = pytest.mark.skipif(
    shutil.which("pandoc") is None, reason="pandoc not installed here"
)
requires_typst = pytest.mark.skipif(
    shutil.which("typst") is None, reason="typst not installed here"
)
requires_venv = pytest.mark.skipif(
    not _VENV_PY.is_file(), reason="repo-local .venv interpreter not present here"
)


@requires_venv
def test_build_pdf_html_smoke():
    """build_pdf.build_html() returns non-empty HTML with known markers."""
    import sys

    sys.path.insert(0, str(ROOT / "analysis"))
    import build_pdf as pdf

    md = (ROOT / "manuscript" / "paper.md").read_text(encoding="utf-8")[:5000]
    html = pdf.build_html(md)
    assert isinstance(html, str)
    assert len(html) > 500
    assert "Libertad cuantificada" in html
    assert "Definición" in html


@requires_pandoc
def test_build_pdf_pandoc_available():
    import shutil

    assert shutil.which("pandoc") is not None


@requires_typst
def test_build_pdf_typst_available():
    import shutil

    assert shutil.which("typst") is not None


@requires_venv
def test_fig_tricotomia_generates_svg():
    """fig_tricotomia.py when run as script produces SVG output."""
    result = subprocess.run(
        [".venv/bin/python", "analysis/fig_tricotomia.py"],
        capture_output=True,
        text=True,
        cwd=ROOT,
    )
    assert result.returncode == 0
    svg = ROOT / "artifacts" / "fig1_tricotomia.svg"
    assert svg.exists()
    assert "<svg" in svg.read_text(encoding="utf-8")


@requires_venv
def test_fig_ca_regimes_generates_svg():
    result = subprocess.run(
        [".venv/bin/python", "analysis/fig_ca_regimes.py"],
        capture_output=True,
        text=True,
        cwd=ROOT,
    )
    assert result.returncode == 0
    svg = ROOT / "artifacts" / "fig2_ca_regimes.svg"
    assert svg.exists()
    assert "<svg" in svg.read_text(encoding="utf-8")
