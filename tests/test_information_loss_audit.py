"""`analysis/audit_information_loss.py` must actually find a deleted claim.

WHY THIS EXISTS. The tool exists because the obvious method -- a line-level `git diff`
-- measures reflow, not loss (95 false positives against 1 real loss, 2026-09-06). A tool
that replaces a broken method with a silently-broken one is worse than no tool, and this
project's own doctrine is that a check nobody has seen go red is not a check. So: delete a
sentence and demand it is reported; reflow the text without deleting anything and demand
silence.
"""

import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TOOL = ROOT / "analysis" / "audit_information_loss.py"

# Long enough to clear the tool's 8-word floor, and distinctive enough that no window of
# it appears anywhere else by chance.
CLAIM = (
    "El apendice L descansa sobre el juego lento porque su jacobiano es el que se "
    "descompone en parte simetrica y antisimetrica."
)
KEEP = (
    "La libertad de meta es el margen uno menos gamma, donde gamma mide cuanto empuja "
    "de vuelta el entorno cuando uno se esfuerza."
)


def _run(old: Path, new: Path) -> str:
    result = subprocess.run(
        [sys.executable, str(TOOL), str(new), "--old", str(old)],
        capture_output=True,
        text=True,
    )
    assert result.returncode == 0, result.stderr
    return result.stdout


def test_a_deleted_claim_is_reported(tmp_path):
    old = tmp_path / "old.md"
    new = tmp_path / "new.md"
    old.write_text(f"{KEEP}\n\n{CLAIM}\n", encoding="utf-8")
    new.write_text(f"{KEEP}\n", encoding="utf-8")

    out = _run(old, new)
    assert "sin rastro en el texto nuevo:          1" in out
    assert "descansa sobre el juego lento" in out


def test_pure_reflow_is_not_reported_as_loss(tmp_path):
    """The whole point: rewrapping must not look like deletion, which is exactly what a
    line-level diff gets wrong."""
    old = tmp_path / "old.md"
    new = tmp_path / "new.md"
    old.write_text(f"{KEEP}\n\n{CLAIM}\n", encoding="utf-8")
    # Same words, every line break moved.
    reflowed = " ".join(f"{KEEP} {CLAIM}".split())
    wrapped = "\n".join(
        " ".join(reflowed.split()[i : i + 5]) for i in range(0, len(reflowed.split()), 5)
    )
    new.write_text(wrapped + "\n", encoding="utf-8")

    out = _run(old, new)
    assert "sin rastro en el texto nuevo:          0" in out


def test_short_fragments_are_not_judged(tmp_path):
    """Under the word floor there is not enough text to tell loss from coincidence, so
    the tool must stay quiet rather than guess."""
    old = tmp_path / "old.md"
    new = tmp_path / "new.md"
    old.write_text("Muy corto.\n\nOtro corto.\n", encoding="utf-8")
    new.write_text("Nada.\n", encoding="utf-8")

    out = _run(old, new)
    assert "unidades de sentido en el texto viejo: 0" in out


def test_window_larger_than_a_unit_does_not_report_false_loss(tmp_path):
    """`--window` bigger than the sentence must not make every short unit "lost".

    `survives()` iterates `range(len(words) - window + 1)`, which is EMPTY when
    the window exceeds the unit -- so without a clamp every 8-19 word sentence
    reports as deleted no matter what the new text says. Safe only while
    MIN_WORDS == WINDOW, which is exactly the invariant a --window override
    breaks, and nothing exercised it.
    """
    old = tmp_path / "old.md"
    new = tmp_path / "new.md"
    old.write_text(f"{KEEP}\n", encoding="utf-8")
    new.write_text(f"{KEEP}\n", encoding="utf-8")

    result = subprocess.run(
        [sys.executable, str(TOOL), str(new), "--old", str(old), "--window", "50"],
        capture_output=True,
        text=True,
    )
    assert result.returncode == 0, result.stderr
    assert "sin rastro en el texto nuevo:          0" in result.stdout


def test_rev_mode_works_from_the_repo_root(tmp_path):
    """`--rev` is the tool's DEFAULT mode and was never exercised."""
    result = subprocess.run(
        [sys.executable, str(TOOL), "manuscript/paper.md", "--rev", "HEAD"],
        capture_output=True,
        text=True,
        cwd=ROOT,
    )
    assert result.returncode == 0, result.stderr
    assert "unidades de sentido en el texto viejo:" in result.stdout
