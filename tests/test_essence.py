"""The essence does not drift: the roots stay where a reader meets the work, and the text that describes
the text only shrinks (author, 2026-11-07; estrategia editorial §10, `reviews/division/la-esencia-2026-11-07.md`).

Four months after the first draft, every guard of the project passed and the essence was gone from the
front: Lewin, the subject of the first sentence on 2026-07-02, appeared zero times in the eight volumes;
the experiment the project began with (identity against culture, R0) had no volume; and the text whose
subject is the text had grown from about 5 % of the body to a third. Each guard checked a piece against
the layer below it. None checked the whole against its origin.

The numbers come from `analysis/essence_check.py`. Ceilings only go down and floors only go up: when a
change improves a number, move the bound in the same change, as with the paper's cadence (STYLE_GUIDE
§XXIII).
"""

import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "analysis"))
import essence_check  # noqa: E402

# Measured 2026-11-07. Move each bound toward the goal when a change earns it, never away.
SELF_DESCRIPTION_CEILING = 33.2  # % of the body whose subject is the text (§1.1, §5, §6 minus 6.2)
ROOTS_AT_THE_DOOR_FLOOR = 1  # of 7, present in the abstract and §1 with every marker
ROOTS_WITHOUT_A_VOLUME_CEILING = 6  # of 7, carried with every marker by no volume
ROOTS_WITHOUT_A_HOME_CEILING = 4  # of 7, with no volume assigned in VOLUME_CARRIES
SERIES_ROOT_SHARE_FLOOR = 26.3  # % of the series' words in volumes that are home to a root

M = essence_check.measure()


def test_every_body_section_is_classified():
    """A new section of the body is door, core, second thread, related work or self-description."""
    assert not M["sin_clase"], "classify in essence_check.SECTION_CLASS: " + ", ".join(
        M["sin_clase"]
    )


def test_self_description_only_shrinks():
    share = M["cuerpo"].get("autodescripcion", 0)
    assert share <= SELF_DESCRIPTION_CEILING, (
        f"{share} % of the body describes the text (ceiling {SELF_DESCRIPTION_CEILING}); cut it "
        "with the self-description-cutter skill, do not add to it"
    )


def test_the_roots_do_not_leave_the_door():
    n = M["raices_en_la_puerta"]
    assert n >= ROOTS_AT_THE_DOOR_FLOOR, (
        f"only {n} roots at the door (floor {ROOTS_AT_THE_DOOR_FLOOR})"
    )


def test_the_series_does_not_lose_roots():
    assert M["raices_sin_volumen"] <= ROOTS_WITHOUT_A_VOLUME_CEILING
    assert M["raices_sin_hogar"] <= ROOTS_WITHOUT_A_HOME_CEILING
    assert M["serie"]["raiz"] >= SERIES_ROOT_SHARE_FLOOR


def test_every_volume_has_its_entry_in_the_map():
    ids = {
        line.split()[1][:8]
        for p in essence_check.VOLUMES
        for line in p.read_text(encoding="utf-8").splitlines()
        if line.startswith("id: ")
    }
    assert ids == set(essence_check.VOLUME_CARRIES), "update VOLUME_CARRIES (and estrategia §10)"
    assert all(r in essence_check.ROOTS for v in essence_check.VOLUME_CARRIES.values() for r in v)


def test_the_root_detector_is_not_vacuous():
    """On the first draft: five roots present, and the two it did not have yet absent."""
    try:
        draft = subprocess.run(
            ["git", "show", f"{essence_check.ORIGIN}:manuscript/paper.md"],
            cwd=ROOT,
            capture_output=True,
            text=True,
            check=True,
        ).stdout
    except (subprocess.CalledProcessError, FileNotFoundError):
        draft = ""
    if draft:  # a shallow clone has no history; the sentences below still run
        present = {k for k in essence_check.ROOTS if essence_check.root_present(k, draft)}
        assert present == {"lewin", "respuesta", "medir", "identidad-cultura", "cierre"}, present
    # a root with two halves needs both: the measuring alone is not the root
    assert not essence_check.root_present("medir", "la libertad se mide empujando")
    assert essence_check.root_present(
        "medir", "se mide empujando; si el campo es cautivo, conviene cambiar el juego"
    )
