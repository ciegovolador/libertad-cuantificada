#!/usr/bin/env python3
"""Write artifacts/web/site.webmanifest — installable-app metadata + share card.

Shared by template_base on every page (<link rel="manifest">). Colors mirror
lab_theme tokens; regen alongside the theme. build_sw.py caches this file for
offline installability.
"""

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "artifacts" / "web" / "site.webmanifest"

MANIFEST = {
    "name": "Libertad cuantificada",
    "short_name": "Libertad",
    "description": "Libertad cuantificada y reglas de autómatas: el paper completo, laboratorios interactivos y una tabla periódica de sistemas.",
    "lang": "es",
    "start_url": "./",
    "display": "standalone",
    "background_color": "#ffffff",
    "theme_color": "#2f5d50",
    "icons": [
        {"src": "favicon.svg", "sizes": "any", "type": "image/svg+xml"},
        {"src": "favicon.ico", "sizes": "48x48", "type": "image/x-icon"},
    ],
}


def main() -> int:
    OUT.write_text(json.dumps(MANIFEST, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"wrote {OUT}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
