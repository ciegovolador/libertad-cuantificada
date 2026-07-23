#!/usr/bin/env python3
"""Copy shared JS components to lab output directory.

Phase 2 in build_orchestrator.py — runs after core web pages, before labs.
Copies analysis/shared/components/*.js + analysis/shared/utils.js to
artifacts/web/shared/ so labs can reference them from stable served paths.

Usage:
    python analysis/build_lab_components.py
"""

import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "artifacts" / "web" / "shared"


def _copy_js_dir(src_dir: Path, rel_path: str) -> int:
    """Copy all .js files from src_dir to OUT/rel_path. Returns count."""
    dst = OUT / rel_path
    dst.mkdir(parents=True, exist_ok=True)
    count = 0
    for f in src_dir.iterdir():
        if f.suffix == ".js" and f.is_file():
            shutil.copy2(f, dst / f.name)
            count += 1
    return count


def build_lab_components():
    components_src = ROOT / "analysis" / "shared" / "components"
    sync_src = ROOT / "analysis" / "shared" / "sync"
    utils_src = ROOT / "analysis" / "shared" / "utils.js"

    c = _copy_js_dir(components_src, "components")
    print(f"  shared/components/ — {c} files copied")

    # utils.js is imported by components but lives at shared/ root
    if utils_src.exists():
        (OUT / "utils.js").parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(utils_src, OUT / "utils.js")
        print(f"  shared/utils.js — copied")

    print(f"  \u2713 lab components build complete")


if __name__ == "__main__":
    build_lab_components()
