"""Counts are template values, burned in by analysis/counts.py (2026-11-06).

The author asked for this after a day of hand-typed counts drifting: «46» native theories in seven
places for 45, «237» WASM theories in the README for 242. Every count in the documents
`analysis/counts.py` covers is now a marker whose number the script computes from the tree, and the
build runs it first. These checks make the template the only way to write such a number.
"""

import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "analysis"))
import counts  # noqa: E402

# the phrases that describe the Coq tree and the Apéndice O ledger (not, e.g., rows of a data table)
COUNT_PHRASE = re.compile(
    r"\b\d+\s+(?:teor[ií]as|l[ií]neas|nativas|en mathcomp nativo)\b|\*\*\d+ archivos\*\*|de las \d+ filas|curadur[ií]a de \d+"
    r"|\b(?:dos|tres|cuatro|cinco|seis|siete|ocho|nueve|diez|once|doce) volúmenes\b"
    # «problemas» only where it counts Apéndice N: «dos problemas de un jugador» is mathematics
    r"|\botros (?:dos|tres|cuatro|cinco|seis|siete|ocho|nueve|diez|once|doce) problemas\b"
    r"|\b(?:dos|tres|cuatro|cinco|seis|siete|ocho|nueve|diez|once|doce) problemas abiertos\b"
    r"|\b(?:two|three|four|five|six|seven|eight|nine|ten) volumes\b"
)


def hand_typed_counts(text: str) -> list[str]:
    """Count phrases outside markers and outside code."""
    visible = counts.MARKER.sub("", text)
    visible = re.sub(r"(?ms)^```.*?^```|`[^`\n]*`", "", visible)
    return [m.group(0) for m in COUNT_PHRASE.finditer(visible)]


def test_counts_are_current():
    r = subprocess.run(
        [sys.executable, str(ROOT / "analysis" / "counts.py"), "--check"],
        capture_output=True,
        text=True,
    )
    assert r.returncode == 0, r.stdout


def test_no_count_is_typed_by_hand():
    bad = {
        p.name: hand_typed_counts(p.read_text(encoding="utf-8")) for p in counts.DOCS if p.exists()
    }
    bad = {k: v for k, v in bad.items() if v}
    assert not bad, bad


def test_count_templates_are_not_vacuous():
    stale = "Coq (WASM): <!--#wasm_theories-->237<!--/#--> teorías"
    new, unknown = counts.render(stale, {"wasm_theories": 242})
    assert "242" in new and not unknown
    assert counts.render("<!--#no_such_value-->1<!--/#-->", {})[1] == ["no_such_value"]
    assert counts.in_code("```\nlas <!--#native_theories-->45<!--/#--> nativas\n```")
    assert hand_typed_counts("las 46 teorías nativas") and not hand_typed_counts(stale)
    assert hand_typed_counts("otros diez problemas") and not hand_typed_counts(
        "dos problemas de un jugador"
    )
    assert counts.strip(stale) == "Coq (WASM): 237 teorías"
