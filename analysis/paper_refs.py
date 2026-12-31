"""Resolve stable paper references in generated pages.

Result numbers and appendix subsection numbers move when the paper is renumbered; the labs
used to hard-code them ("Apéndice I, Proposiciones 5 y 14", "Apéndice J.8", "Proposición 8"),
and every renumbering left them pointing at the wrong object. `manuscript/result-ids.json`
already gives each numbered result and each appendix subsection a stable UUID ("citar por
'id' desde herramientas; el número es sólo presentación"). A page writes

    [[ref:<uuid>]]

and `resolve()` replaces it with the current display ("Proposición 9", "Apéndice H.6", "§4.6",
"Apéndice F", "Apéndice N, ítem 9").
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
    out.update({h["id"]: h["display"] for h in data.get("headings", [])})
    out.update({i["id"]: i["display"] for i in data.get("items", [])})
    return out


# The readable form the concept documents use (NUCLEO.md, MAPA_CONCEPTUAL.md): a markdown link
# whose text is a cached label and whose target is the id. The page always shows the current
# label, whatever the cached text says; analysis/doc_refs.py keeps the cache itself in sync.
REFLINK = re.compile(r"\[([^\]\n]+)\]\[([0-9a-f]{8})\]")
LINK = re.compile(r"\[([^\]\n]+)\]\(ref:([0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12})\)")


def resolve(text: str) -> str:
    table = displays()

    def lookup(uid: str) -> str:
        if uid not in table:
            raise KeyError(f"unknown paper reference id {uid} (not in {REGISTRY.name})")
        return table[uid]

    def link(m: re.Match) -> str:
        label, uid = m.group(1), m.group(2)
        full = lookup(uid)
        # a number-only label ("Proposiciones [3](ref:…)") keeps its short form
        return full if " " in label.strip() else full.split()[-1]

    text = LINK.sub(link, text)
    # reference-style form «[Proposición 6][187a887c]»: the key is the id's first 8 hex digits
    by_prefix = {uid[:8]: uid for uid in table}

    def reflink(m: re.Match) -> str:
        label, key = m.group(1), m.group(2)
        if key not in by_prefix:
            raise KeyError(f"unknown paper reference key {key} (not in {REGISTRY.name})")
        full = table[by_prefix[key]]
        return full if " " in label.strip() else full.split()[-1]

    text = REFLINK.sub(reflink, text)
    return TOKEN.sub(lambda m: lookup(m.group(1)), text)


@lru_cache(maxsize=1)
def front_matter() -> dict[str, str]:
    """`title`/`date`/… of manuscript/paper.md, the one place the title lives.

    The project had carried three subtitles at once (paper, CITATION.cff + README, living
    paper), each typed by hand; pages read it from here instead. Since 2026-10-30 the work
    has a title and nothing else: no subtitle and no author line (author's decision).
    """
    text = (ROOT / "manuscript" / "paper.md").read_text(encoding="utf-8")
    block = text.split("---", 2)[1]
    return {
        m.group(1): m.group(2)
        for m in re.finditer(r'^(\w+):\s*"?(.*?)"?\s*$', block, re.M)
    }
