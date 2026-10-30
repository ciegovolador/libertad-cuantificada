"""Smoke tests for the PDF pipeline and figure generators."""

import shutil
import subprocess
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parent.parent


# These exercise the PDF toolchain: pandoc, typst, and an interpreter that can
# actually import matplotlib. A missing external tool is a SKIP, not a failure;
# failing on it teaches readers to ignore red.
#
# 2026-09-25: el gate miraba SOLO `ROOT/.venv`, y CI corre con
# `working-directory: analysis`, asi que su `uv venv .venv` crea
# **`analysis/.venv`** -- la condicion era permanentemente verdadera EN CI y los
# tres tests no corrian nunca ahi. Es el mismo modo de fallo que el de
# `wasm/node_modules` en `test_coq_check.py`: una guarda atada a una ruta que
# nada crea. Ahora se resuelve el interprete de las dos ubicaciones, y los
# subprocess usan el resuelto en vez de un `.venv/bin/python` hardcodeado que en
# CI no existe.
def _resolve_venv_python():
    for cand in (ROOT / ".venv" / "bin" / "python", ROOT / "analysis" / ".venv" / "bin" / "python"):
        if cand.is_file():
            return cand
    return None


_VENV_PY = _resolve_venv_python()

requires_pandoc = pytest.mark.skipif(
    shutil.which("pandoc") is None, reason="pandoc not installed here"
)
requires_typst = pytest.mark.skipif(
    shutil.which("typst") is None, reason="typst not installed here"
)
requires_venv = pytest.mark.skipif(
    _VENV_PY is None,
    reason="no .venv interpreter (looked in ./.venv and ./analysis/.venv)",
)


# Sin @requires_venv a proposito: importa `build_pdf` EN ESTE interprete y
# `build_html` no toca matplotlib, asi que no necesita el venv que lo gateaba.
@pytest.mark.after_build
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
        [str(_VENV_PY), "analysis/fig_tricotomia.py"],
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
        [str(_VENV_PY), "analysis/fig_ca_regimes.py"],
        capture_output=True,
        text=True,
        cwd=ROOT,
    )
    assert result.returncode == 0
    svg = ROOT / "artifacts" / "fig2_ca_regimes.svg"
    assert svg.exists()
    assert "<svg" in svg.read_text(encoding="utf-8")


# Pandoc's Typst writer glues a one-character script to the next token (`^t\,\|p\|` ->
# `^tparallel`). The pipeline used to patch each instance by a literal entry, so every new
# formula of that shape broke the PDF build (2026-10-13: `(D_xF)^tx`). `split_glued_scripts`
# asks Typst which names exist and splits only unknown ones.
@requires_typst
def test_glued_scripts_are_split_and_real_names_kept():
    import sys

    sys.path.insert(0, str(ROOT / "analysis"))
    import build_pdf_typst as b

    src = "x $a^tparallel p$ y $b_iarrow.r 0$ z $c^topdot.op v$ w $d_max e^tx$ tparallel"
    out = b.split_glued_scripts(src)
    assert "^t parallel" in out
    assert "_i arrow.r" in out
    assert "^top dot.op" in out
    assert "_max" in out and "_m ax" not in out  # a real multi-letter name stays
    assert "^t x" in out
    assert out.endswith(" tparallel")  # text outside math is never touched
