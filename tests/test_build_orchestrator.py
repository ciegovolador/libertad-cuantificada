"""Tests for build_orchestrator.py — phase structure and dependency resolution."""

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "analysis"))

import build_orchestrator  # noqa: E402 (sys.path must be set first)
import nav_map  # noqa: E402 (sys.path must be set first)


def test_all_six_phases_present():
    assert len(build_orchestrator.PHASES) == 6


def test_every_phase_has_builders():
    for i, phase in enumerate(build_orchestrator.PHASES, 1):
        assert phase["builders"], f"Phase {i} has no builders"


def test_phase_names_unique():
    names = [p["name"] for p in build_orchestrator.PHASES]
    assert len(names) == len(set(names))


def test_all_builder_files_exist():
    missing = []
    for phase in build_orchestrator.PHASES:
        for builder in phase["builders"]:
            path = build_orchestrator.ANALYSIS_DIR / builder
            if not path.exists():
                missing.append(builder)
    assert not missing, f"Missing builder files: {missing}"


def test_builders_unique_across_phases():
    seen = []
    for phase in build_orchestrator.PHASES:
        for builder in phase["builders"]:
            # build_portada.py appears in both Phase 1 and Phase 6 (intentionally:
            # Phase 1 generates initial portada, Phase 6 regenerates with ELI5)
            if builder == "build_portada.py":
                continue
            assert builder not in seen, f"{builder} appears in multiple phases"
            seen.append(builder)


def test_nav_map_all_lab_slugs_have_builders():
    """Every lab slug in nav_map should have a corresponding build_* script.

    Uses an explicit slug→builder mapping because naming conventions
    differ (e.g., 'tabla-periodica' → 'build_tabla.py', not 'build_tabla_periodica.py').
    """
    SLUG_TO_BUILDER = {  # noqa: N806 (mirrors the module constant under test)
        "campo-lab": "build_campo_lab",
        "sc-lab": "build_sc_lab",
        "meta-lab": "build_meta_lab",
        "continuacion-lab": "build_continuacion_lab",
        "reglas-lab": "build_reglas_lab",
        "ac-lab": "build_ac_lab",
        "ac-blando-lab": "build_ac_blando_lab",
        "levenshtein-lab": "build_levenshtein_lab",
        "attention-lab": "build_attention_lab",
        "lewin-lab": "build_lewin_lab",
        "shannon-lab": "build_shannon_lab",
        "tabla-periodica": "build_tabla",
        "mapa-conceptual": "build_mapa",
    }
    for slug in nav_map.ALL_LAB_SLUGS:
        expected = SLUG_TO_BUILDER.get(slug)
        assert expected, f"No builder mapping for slug '{slug}'"
        path = build_orchestrator.ANALYSIS_DIR / f"{expected}.py"
        assert path.exists(), f"Builder for '{slug}' not found: expected {expected}.py"


def test_check_dependencies_returns_true():
    """build_orchestrator.check_dependencies() should pass when all files exist."""
    assert build_orchestrator.check_dependencies() is True


def test_phase_order_paper_before_labs():
    """Phase 1 (paper/shared) must run before Phase 3 (labs)."""
    phase_names = [p["name"] for p in build_orchestrator.PHASES]
    p1 = next(i for i, n in enumerate(phase_names) if "Core Web" in n)
    p3 = next(i for i, n in enumerate(phase_names) if "Labs" in n)
    assert p1 < p3, "Phase 1 (Core) must come before Phase 3 (Labs)"


def test_phase_order_embed_after_labs():
    """Phase 4 (embed) must run after Phase 3 (labs)."""
    phase_names = [p["name"] for p in build_orchestrator.PHASES]
    p3 = next(i for i, n in enumerate(phase_names) if "Labs" in n)
    p4 = next(i for i, n in enumerate(phase_names) if "Sync + Embed" in n)
    assert p3 < p4, "Phase 3 (Labs) must come before Phase 4 (Embed)"
