#!/usr/bin/env python3
"""Write artifacts/web/build.json with the build revision.

The site footer and the dev server print "revisión <git sha>" from this file,
so a reader can name exactly what they are looking at. Runs FIRST in Phase 1 so
build_portada.py can read it; build_sw.py does NOT cache it (it changes every
build; themed assets are network-first anyway).

Exit code 0 even when not a git checkout (build.json then carries "unknown").
"""

import json
import subprocess
import sys
from datetime import UTC, datetime
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "artifacts" / "web" / "build.json"


def _git(args: list[str]) -> str:
    try:
        return subprocess.check_output(
            ["git", *args], cwd=ROOT, text=True, stderr=subprocess.DEVNULL
        ).strip()
    except (subprocess.CalledProcessError, FileNotFoundError):
        return "unknown"


def main() -> int:
    info = {
        "git_sha": _git(["rev-parse", "--short", "HEAD"]),
        "git_date": _git(["log", "-1", "--format=%ad", "--date=short"]),
        "built_at": datetime.now(UTC).strftime("%Y-%m-%dT%H:%M:%SZ"),
    }
    OUT.write_text(json.dumps(info, indent=2) + "\n", encoding="utf-8")
    print(f"wrote {OUT}  (revision {info['git_sha']})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
