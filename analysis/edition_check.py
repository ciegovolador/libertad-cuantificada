#!/usr/bin/env python3
"""Is the tree ready to be tagged edicion-N? (author's question, 2026-11-13: «when to tag edicion-1»).

The answer is a list of blockers, not a date. The conditions come from ERRATA.md and the editorial-review
skill (§6c editions, §7 independent reads):
- HEAD is on main, and the tree is clean;
- CI is green on main (checked with `gh` when it is available);
- the front door agrees with itself: title, counts, what is new (tests/test_front_door_docs.py, test_counts.py);
- CITATION.cff carries the DOI that Zenodo assigns the release;
- ERRATA.md has the edition's section;
- each piece of the academic layer and the series passed a newcomer read and a hostile-referee read
  after its last structural change, recorded in ERRATA.md under the edition («Lecturas: …»).

    python3 analysis/edition_check.py        # prints the blockers; exit 0 only when there are none
"""

from __future__ import annotations

import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def _git(*args: str) -> str:
    return subprocess.run(["git", *args], cwd=ROOT, capture_output=True, text=True).stdout.strip()


def next_edition() -> int:
    tags = [int(t.split("-")[1]) for t in _git("tag", "-l", "edicion-*").split() if t.split("-")[1].isdigit()]
    return max(tags, default=0) + 1


def blockers(run_ci: bool = True) -> list[str]:
    out = []
    n = next_edition()
    branch = _git("branch", "--show-current")
    if branch != "main":
        out.append(f"HEAD está en «{branch}», no en main: una edición es una etiqueta sobre main")
    if _git("status", "--porcelain", "--untracked-files=no"):
        out.append("hay cambios sin commit: la etiqueta tiene que nombrar exactamente lo que se publica")
    if run_ci and shutil.which("gh"):
        r = subprocess.run(["gh", "run", "list", "--branch", "main", "--limit", "1", "--json", "conclusion"],
                           cwd=ROOT, capture_output=True, text=True)
        if r.returncode == 0 and '"success"' not in r.stdout:
            out.append(f"la última corrida de CI en main no está en verde ({r.stdout.strip() or 'sin corridas'})")
    cff = (ROOT / "CITATION.cff").read_text(encoding="utf-8")
    if not re.search(r"(?im)^\s*doi:\s*\S+", cff):
        out.append("CITATION.cff no tiene DOI: se publica el release en GitHub, Zenodo asigna el DOI, y se anota")
    errata = (ROOT / "ERRATA.md").read_text(encoding="utf-8")
    m = re.search(rf"(?ms)^## Edición {n}\b(.*?)(?=^## |\Z)", errata)
    if not m:
        out.append(f"ERRATA.md no tiene la sección «## Edición {n}»")
    elif not re.search(r"(?i)lecturas:", m.group(1)):
        out.append(f"ERRATA.md, Edición {n}: faltan «Lecturas:» (lectura de recién llegado y de árbitro "
                   "hostil de cada pieza, después de su último cambio de estructura)")
    return out


def main() -> int:
    b = blockers()
    if not b:
        print(f"lista para etiquetar edicion-{next_edition()}")
        return 0
    print(f"edicion-{next_edition()}: {len(b)} bloqueos")
    for x in b:
        print(f"  - {x}")
    return 1


if __name__ == "__main__":
    raise SystemExit(main())
