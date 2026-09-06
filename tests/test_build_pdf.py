"""Smoke tests for the PDF pipeline and figure generators."""

import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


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


def test_build_pdf_pandoc_available():
    import shutil

    assert shutil.which("pandoc") is not None


def test_build_pdf_typst_available():
    import shutil

    assert shutil.which("typst") is not None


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
