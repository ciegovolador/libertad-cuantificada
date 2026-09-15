#!/usr/bin/env python3
"""Generate artifacts/web/sw.js from analysis/sw_template.js.

The service worker caches static assets cache-first, so any change to a
cached file must invalidate the cache. SW_VERSION is a content hash over the
listed assets (not a literal number): when TourEngine.js, site.css, or any
lab page changes, the hash changes, the cache name changes, and the SW's
activate handler purges the stale cache. A hand-bumped literal here is the
exact failure mode that served stale TourEngine.js after a rebuild.

Usage:
    python analysis/build_sw.py
"""

import hashlib
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
WEB_DIR = ROOT / "artifacts" / "web"
TEMPLATE = ROOT / "analysis" / "sw_template.js"
OUT = WEB_DIR / "sw.js"

VERSION_PLACEHOLDER = "/*__SW_VERSION__*/"
VERSION_HOLDER = "const SW_VERSION = \""

_ASSET_RE = re.compile(r"^\s*'\./", re.MULTILINE)


def _listed_assets() -> list[str]:
    text = TEMPLATE.read_text(encoding="utf-8")
    # Pull the STATIC_ASSETS entries (lines starting with ' ./\'' ) from the
    # template so the hash covers exactly what the SW caches.
    return [
        line.strip().strip("'\",")
        for line in text.splitlines()
        if line.strip().startswith("'./")
    ]


def _content_hash(assets: list[str]) -> str:
    h = hashlib.sha256()
    for rel in assets:
        try:
            h.update(rel.encode("utf-8") + b"\0")
            h.update((WEB_DIR / rel).read_bytes())
        except OSError:
            # Missing file (e.g. favicon.ico absent in dev) still names the
            # entry; hash the bare path so the set of entries is covered.
            h.update(b"<missing>" + rel.encode("utf-8"))
    return h.hexdigest()[:10]


def build() -> Path:
    WEB_DIR.mkdir(parents=True, exist_ok=True)
    assets = _listed_assets()
    version = _content_hash(assets)
    source = TEMPLATE.read_text(encoding="utf-8")
    if VERSION_PLACEHOLDER not in source:
        raise RuntimeError(
            f"template {TEMPLATE.name} missing {VERSION_PLACEHOLDER!r}; "
            "edit the template, not the artifact"
        )
    source = source.replace(
        VERSION_PLACEHOLDER,
        f'{VERSION_HOLDER}{version}";',
        1,
    )
    OUT.write_text(source, encoding="utf-8")
    print(f"wrote {OUT}  (SW_VERSION={version}, {len(assets)} assets)")
    return OUT


if __name__ == "__main__":
    raise SystemExit(0 if build() else 1)