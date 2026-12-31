"""Notes that last cite a volume of the series by its id, never by a hand-typed number.

2026-10-31: after two renumberings, the editorial skill, `coq/TEST_SUMMARY.md`, two test
docstrings and the project memory said «volume 2» for what had become volume 1, and «volume 1»
for what had become volume 4. Every number existed, with other content, so no check could see it.
Each volume now carries `id: <uuid>` in its front matter, and `analysis/volume_refs.py` regenerates
the label (number and title) and the link of every `[label][v:<8 hex>]` citation.
"""

import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "analysis"))

import volume_refs  # noqa: E402

TOOL = ROOT / "analysis" / "volume_refs.py"


def test_notes_cite_volumes_only_by_current_id():
    res = subprocess.run([sys.executable, str(TOOL), "--check"], capture_output=True, text=True)
    assert res.returncode == 0, res.stdout + res.stderr


def test_every_volume_has_its_own_id():
    table = volume_refs.volumes()
    assert sorted(n for n, _, _ in table.values()) == list(range(1, len(table) + 1))
    volume_refs.prefixes(table)  # raises on an ambiguous prefix


def test_sync_rewrites_a_stale_label_and_rejects_an_unknown_id():
    table = volume_refs.volumes()
    uid, (n, title, _) = next(iter(table.items()))
    fixed, errors = volume_refs.sync(
        f"ver [volumen 99, *Viejo*][v:{uid[:8]}] y el [9][v:{uid[:8]}]", table
    )
    assert fixed.startswith(f"ver [volumen {n}, *{title}*][v:{uid[:8]}] y el [{n}][v:{uid[:8]}]")
    assert not errors and f'"vol:{uid}"' in fixed
    _, errors = volume_refs.sync("[volumen 1][v:00000000]", table)
    assert errors


def test_detector_sees_a_hand_written_volume_and_nothing_else():
    assert volume_refs.hand_written("como dice el volumen 2, y la volume\n3")
    assert not volume_refs.hand_written("Evolutionary Computation, vol. 1, 128–135.")
    assert not volume_refs.hand_written("## Pasos por volumen\n\n1. Elegir")
    assert not volume_refs.hand_written("el [volumen 2][v:5e21a45c] y `volumen-2-x.md`")


def test_coq_comments_name_volumes_by_title():
    """2026-10-31: three .v files said «volumen 3», «volume 5», «volumen 2» after the series was
    renumbered. Since 2026-11-06 a .v names no volume at all, by number or title: Coq is two layers
    below the volumes (STYLE_GUIDE §XXV, tests/test_layers.py)."""
    bad = [
        f"{p.relative_to(ROOT)}: {m.group(0)!r}"
        for d in ("theories", "theories_native")
        for p in sorted((ROOT / "coq" / d).glob("*.v"))
        for m in volume_refs.BARE.finditer(p.read_text(encoding="utf-8"))
    ]
    assert not bad, bad


def test_claude_md_and_agents_md_are_the_same_file():
    """The project rule «Keep AGENTS.md == CLAUDE.md» had no check; both are instruction files
    that two different tools load, and a drift gives each tool different rules."""
    a = (ROOT / "CLAUDE.md").read_text(encoding="utf-8")
    b = (ROOT / "AGENTS.md").read_text(encoding="utf-8")
    assert a == b
