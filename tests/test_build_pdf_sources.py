"""One source, every PDF (estrategia editorial 2026-11-06, §2, the HoTT book's format).

`analysis/build_pdf_typst.py` built only `manuscript/paper.md`; the eight volumes, the series'
foundational papers, reached no PDF. It now takes any source, gives a volume its own output path,
and prints the git revision in the build fingerprint so a reader can say which version they refute.
These checks do not run pandoc or typst.
"""

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "analysis"))
import build_pdf_typst as b  # noqa: E402


def test_every_volume_has_its_own_pdf_path_and_the_paper_keeps_its_own():
    paths = {b.outputs_for(v)[1] for v in sorted((ROOT / "manuscript").glob("volumen-*.md"))}
    assert len(paths) == 8 and all(p.parent.name == "volumenes" for p in paths)
    assert b.outputs_for(b.SRC)[1] == b.OUT_PDF


def test_fingerprint_names_the_source_and_the_git_revision():
    vol = sorted((ROOT / "manuscript").glob("volumen-*.md"))[0]
    assert "· git " in b.build_fingerprint(vol)
    assert b.build_fingerprint(vol) != b.build_fingerprint(b.SRC)
