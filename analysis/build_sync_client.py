#!/usr/bin/env python3
"""Bundle SyncClient.js for labs and copy SyncServer.py to web output.

SyncClient.js is the SSE-based real-time sync client used by labs that
need multi-tab coordination (e.g., shared state between paper reader and
lab). This builder copies it (and its server counterpart) to the web
artifacts directory so labs reference them from a stable path.

Phase 4 in build_orchestrator.py — runs after all labs are built.

Usage:
    python analysis/build_sync_client.py
"""

import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SYNC_SRC = ROOT / "analysis" / "shared" / "sync"
WEB_OUT = ROOT / "artifacts" / "web" / "sync"


def build_sync_client():
    WEB_OUT.mkdir(parents=True, exist_ok=True)

    files_copied = 0
    for fname in ["SyncClient.js", "SyncServer.py"]:
        src = SYNC_SRC / fname
        if src.exists():
            shutil.copy2(src, WEB_OUT / fname)
            files_copied += 1
            print(f"  sync/{fname} copied")
        else:
            print(f"  WARNING: {src} not found — skipping")

    print(f"  \u2713 sync client build complete ({files_copied} files)")


if __name__ == "__main__":
    build_sync_client()
