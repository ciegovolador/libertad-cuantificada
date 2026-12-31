#!/usr/bin/env python3
"""Build orchestrator for the libertad interactive site.

Replaces the flat build_all.sh with a phased, dependency-aware build.
Enforces correct build order: web → components → labs → sync → embed → reference → portada.

Usage:
    python analysis/build_orchestrator.py           # full build
    python analysis/build_orchestrator.py --phase 2  # run specific phase
    python analysis/build_orchestrator.py --check    # verify deps without building
"""

import argparse
import subprocess
import sys
from pathlib import Path
from typing import Final

ROOT = Path(__file__).resolve().parent.parent
ANALYSIS_DIR = ROOT / "analysis"

# Build phases with explicit dependencies. Each phase runs sequentially;
# within a phase, builders can run in parallel (future optimization).
PHASES: Final = [
    {
        "name": "Phase 1: Core Web (paper + shared assets)",
        "builders": [
            "build_buildinfo.py",     # build.json revision — FIRST so portada can read it
            "build_manifest.py",      # site.webmanifest (installable-app metadata)
            "build_web.py",           # generates paper.html + paper_anchors
            "build_volumes_web.py",   # the series: serie.html + one page per volume (reads paper.html ids)
            "build_portada.py",       # generates index.html (needs nav_map)
            "build_404.py",           # themed error page for the dev server
        ],
        "description": "Paper HTML + entry hub. Must run first — other phases need paper_anchors.",
    },
    {
        "name": "Phase 2: Shared Components",
        "builders": [
            "build_lab_components.py",  # copies shared/components/ to each lab's output
        ],
        "description": "Copies shared JS components (SequenceEditor, Heatmap, etc.) to lab output dirs.",
    },
    {
        "name": "Phase 3: Labs",
        "builders": [
            "build_campo_lab.py",
            "build_sc_lab.py",
            "build_meta_lab.py",
            "build_continuacion_lab.py",
            "build_reglas_lab.py",
            "build_ac_lab.py",
            "build_ac_blando_lab.py",
            "build_levenshtein_lab.py",   # NEW
             "build_attention_lab.py",     # NEW
             "build_lewin_lab.py",         # NEW
             "build_shannon_lab.py",       # NEW
        ],
        "description": "All 11 lab HTML files. Can run in parallel (no inter-deps).",
    },
    {
        "name": "Phase 4: Sync + Embed",
        "builders": [
            "build_sync_client.py",   # bundles SyncClient.js for labs
            "build_embed.py",         # generates embed/ snippets for all labs
        ],
        "description": "Sync infrastructure + embed snippet generator.",
    },
    {
        "name": "Phase 5: Reference Pages",
        "builders": [
            "build_tabla.py",
            "build_mapa.py",
            "build_coq_web.py",       # Coq WASM pages
        ],
        "description": "Periodic table, concept map, Coq interactive. Need labs built first for cross-links.",
    },
    {
        "name": "Phase 6: Portada + Service Worker (both final)",
        "builders": [
            "build_portada.py",       # final index.html with ELI5 extraction from all labs
            "build_sw.py",            # MUST be last: its content-hash covers every asset it caches
        ],
        "description": "Entry hub. Runs last — needs all lab HTML for extract_eli5(). build_sw regenerates the service worker AFTER every hashed asset exists, or sw.js silently caches the pre-build state.",
    },
]

PHASE_MAP = {i + 1: phase for i, phase in enumerate(PHASES)}


def run_builder(builder: str) -> tuple[bool, str]:
    """Run a single builder script. Returns (success, output)."""
    try:
        result = subprocess.run(
            [sys.executable, str(ANALYSIS_DIR / builder)],
            capture_output=True,
            text=True,
            timeout=120,
            cwd=ROOT,
        )
        return result.returncode == 0, result.stdout + result.stderr
    except subprocess.TimeoutExpired:
        return False, f"{builder}: TIMEOUT after 120s"
    except Exception as e:
        return False, f"{builder}: {e}"


def run_phase(phase_num: int, dry_run: bool = False, skip: frozenset[str] = frozenset()) -> bool:
    """Run all builders in a phase, except those in `skip`. Returns True if all succeeded."""
    if phase_num not in PHASE_MAP:
        print(f"ERROR: Unknown phase {phase_num}")
        return False

    phase = PHASE_MAP[phase_num]
    print(f"\n{'='*60}")
    print(f"  {phase['name']}")
    print(f"  {phase['description']}")
    print(f"{'='*60}")

    all_ok = True
    for builder in phase["builders"]:
        if builder in skip:
            print(f"  - {builder} (skipped)")
            continue
        if dry_run:
            print(f"  [DRY-RUN] Would run: {builder}")
            continue

        print(f"  ▶ {builder} ... ", end="", flush=True)
        ok, output = run_builder(builder)
        if ok:
            print("OK")
        else:
            print("FAILED")
            print(f"    {output.strip()}")
            all_ok = False
            break  # fail-fast within phase

    if all_ok:
        print(f"  ✓ Phase {phase_num} complete")
    else:
        print(f"  ✗ Phase {phase_num} FAILED")

    return all_ok


def check_dependencies() -> bool:
    """Verify all builder files exist."""
    print("Checking builder dependencies...")
    missing = []
    for phase in PHASES:
        for builder in phase["builders"]:
            path = ANALYSIS_DIR / builder
            if not path.exists():
                missing.append(builder)

    if missing:
        print("MISSING builders:")
        for m in missing:
            print(f"  - {m}")
        return False

    print("All builders present ✓")
    return True


def main():
    parser = argparse.ArgumentParser(description="Libertad site build orchestrator")
    parser.add_argument("--phase", type=int, help="Run only a specific phase (1-6)")
    parser.add_argument("--check", action="store_true", help="Verify all builders exist")
    parser.add_argument("--dry-run", action="store_true", help="Show what would run without executing")
    # build_all.sh --skip-coq-web passes --skip build_coq_web.py: without it the flag only
    # skipped build_all's own step 6 while this orchestrator still built the Coq page.
    parser.add_argument("--skip", action="append", default=[], metavar="BUILDER",
                        help="Builder script to leave out (repeatable), e.g. build_coq_web.py")
    args = parser.parse_args()
    unknown = set(args.skip) - {b for ph in PHASES for b in ph["builders"]}
    if unknown:
        parser.error(f"--skip: unknown builder(s) {sorted(unknown)}")
    skip = frozenset(args.skip)

    if args.check:
        ok = check_dependencies()
        sys.exit(0 if ok else 1)

    if args.dry_run:
        print("DRY RUN — no builders will be executed")
        for i, phase in enumerate(PHASES, 1):
            print(f"\n{phase['name']}")
            for b in phase["builders"]:
                print(f"  - {b}" + (" (skipped)" if b in skip else ""))
        return

    if args.phase:
        if args.phase < 1 or args.phase > len(PHASES):
            print(f"ERROR: Phase must be 1-{len(PHASES)}")
            sys.exit(1)
        ok = run_phase(args.phase, dry_run=args.dry_run, skip=skip)
        sys.exit(0 if ok else 1)

    # Full build
    print("=" * 60)
    print("  LIBERTAD SITE — FULL BUILD")
    print("=" * 60)

    for i in range(1, len(PHASES) + 1):
        if not run_phase(i, skip=skip):
            print(f"\n✗ BUILD FAILED at phase {i}")
            sys.exit(1)

    print("\n" + "=" * 60)
    print("  ✓ ALL PHASES COMPLETE — artifacts/web/ ready")
    print("=" * 60)


if __name__ == "__main__":
    main()