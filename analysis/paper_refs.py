"""Resolve stable paper references in generated pages.

Result numbers and appendix subsection numbers move when the paper is renumbered; the labs
used to hard-code them ("Apéndice I, Proposiciones 5 y 14", "Apéndice J.8", "Proposición 8"),
and every renumbering left them pointing at the wrong object. `manuscript/result-ids.json`
already gives each numbered result and each appendix subsection a stable UUID ("citar por
'id' desde herramientas; el número es sólo presentación"). A page writes

    [[ref:<uuid>]]

and `resolve()` replaces it with the current display ("Proposición 9", "Apéndice H.6").
An unknown id raises, so a stale reference fails the build instead of shipping.
"""

from __future__ import annotations

import json
import re
from functools import lru_cache
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
REGISTRY = ROOT / "manuscript" / "result-ids.json"
TOKEN = re.compile(r"\[\[ref:([0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12})\]\]")


@lru_cache(maxsize=1)
def displays() -> dict[str, str]:
    data = json.loads(REGISTRY.read_text(encoding="utf-8"))
    out = {r["id"]: r["display"] for r in data["results"]}
    out.update({s["id"]: "Apéndice " + s["display"] for s in data.get("sections", [])})
    return out


def resolve(text: str) -> str:
    table = displays()

    def sub(m: re.Match) -> str:
        uid = m.group(1)
        if uid not in table:
            raise KeyError(f"unknown paper reference id {uid} (not in {REGISTRY.name})")
        return table[uid]

    return TOKEN.sub(sub, text)
