#!/usr/bin/env python3
"""«En el paper»: the section that takes each result of a volume to its statement in the paper.

Two decisions shape it. The paper is where the series is refuted (estrategia editorial 2026-11-06,
§3). And each layer cites only the layer right below it (author, 2026-11-06; STYLE_GUIDE §XXV,
README «Las capas»). A volume is the introductory layer and the paper the academic one, so a volume
cites the paper and never Coq. The Coq theorem of each paper result is in the paper's Apéndice O,
one layer down.

So the last section of each volume, «## N. En el paper», holds a two-column table, «Resultado | En
el paper». The cited id is the source of truth, `[Proposición 2][b207168f]`, written once by the
volume's author. This script refreshes the label from `manuscript/result-ids.json` and the mark from
Apéndice O on every run. A row with no id, an unknown id, or an id with no Apéndice O row fails.

Before 2026-11-06 the table also had «Teorema» and «Archivo» columns with Coq names, and a registry
`THEOREM_TO_PAPER` mapped them to the paper. That skipped a layer. `render` still reads the old
four-column form and writes the new one, keeping the claim and the paper cell.

    python3 analysis/donde_refutarlo.py          # refresh labels and marks in every volume
    python3 analysis/donde_refutarlo.py --check  # fail if any is stale or broken
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PAPER = ROOT / "manuscript" / "paper.md"
REGISTRY = ROOT / "manuscript" / "result-ids.json"
SECTION = re.compile(r"\n## \d+\. (?:En el paper|Verificaci[^\n]*)\n")
HEADER = "| Resultado | En el paper |"
OLD_HEADERS = ("| Resultado | Teorema | Archivo | En el paper |", "| Resultado | Teorema | Archivo |")
CITE = re.compile(r"\[([^\]]+)\]\[([0-9a-f]{8})\]")

# Paper targets that are not numbered results: which Apéndice O row gives their mark
# (None: a measurement, not a theorem).
O_ROW_FOR = {"§3.1": "§3, ¿está bien definido el umbral", "F.6": None, "§4.6": None, "§2.3": None}

_KINDS = {"Definici": "Definición", "Proposici": "Proposición", "Observaci": "Observación",
          "Corolario": "Corolario", "Lema": "Lema", "Teorema": "Teorema"}
_LABELS = re.compile(r"(Definici[oó]n(?:es)?|Proposici[oó]n(?:es)?|Observaci[oó]n(?:es)?|Corolarios?|Lemas?|Teoremas?)"
                     r"\s+((?:\d+(?:\([ivx–\-, ]+\))?(?:\s*(?:,|y|–|-)\s*)?)+)")


def _kind(word: str) -> str:
    return next(v for k, v in _KINDS.items() if word.startswith(k))


def o_marks(paper: str) -> tuple[dict[str, str], dict[str, str]]:
    """(label -> mark, first column -> mark) for the rows of Apéndice O."""
    i = paper.index("\n## Apéndice O.")
    j = paper.index("\n## ", i + 5)
    by_label: dict[str, str] = {}
    by_row: dict[str, str] = {}
    for line in paper[i:j].split("\n"):
        cells = [c.strip() for c in line.split("|")]
        if len(cells) < 4 or cells[2] not in ("⊢", "◐", "∅"):
            continue
        by_row[cells[1]] = cells[2]
        for m in _LABELS.finditer(cells[1]):
            nums = re.sub(r"\([^)]*\)", "", m.group(2))
            spans = re.findall(r"(\d+)\s*[–-]\s*(\d+)", nums)
            found = {int(n) for n in re.findall(r"\d+", nums)}
            for a, b in spans:
                found |= set(range(int(a), int(b) + 1))
            for n in found:
                by_label.setdefault(f"{_kind(m.group(1))} {n}", cells[2])
    return by_label, by_row


def labels_by_id() -> dict[str, str]:
    """8-hex id prefix -> the paper's current display label."""
    data = json.loads(REGISTRY.read_text(encoding="utf-8"))
    out = {}
    for key in ("results", "sections", "headings"):
        for r in data.get(key, []):
            out[r["id"][:8]] = r["display"]
    return out


def cell(text: str, paper: str) -> tuple[str, list[str]]:
    """Rebuild one «En el paper» cell from the ids it cites."""
    by_label, by_row = o_marks(paper)
    table = labels_by_id()
    ids = list(dict.fromkeys(m.group(2) for m in CITE.finditer(text)))
    if not ids:
        return text, ["sin resultado del paper: la fila no cita ningún id"]
    parts, errors = [], []
    for uid in ids:
        if uid not in table:
            errors.append(f"[{uid}]: no está en manuscript/result-ids.json")
            continue
        label = table[uid]
        shown = label if label.startswith("§") or (label[0].isalpha() and " " in label) else "Apéndice " + label
        if label in O_ROW_FOR:
            row = O_ROW_FOR[label]
            mark = next((g for k, g in by_row.items() if k.startswith(row)), None) if row else "medición"
        else:
            mark = by_label.get(label)
        if mark is None:
            errors.append(f"{label}: sin fila en el Apéndice O")
            continue
        parts.append(f"[{shown}][{uid}] {mark}")
    return ", ".join(parts), errors


def render(volume: str, paper: str) -> tuple[str, list[str]]:
    m = SECTION.search(volume)
    if not m:
        return volume, ["sin sección «En el paper»"]
    end = volume.find("\n## ", m.end())
    head, body, tail = volume[: m.end()], volume[m.end() : end], volume[end:]
    errors, out = [], []
    for line in body.split("\n"):
        if line.startswith(OLD_HEADERS) or line.startswith(HEADER):
            out.append(HEADER)
        elif re.match(r"^\|-", line):
            out.append("|---|---|")
        elif line.startswith("| "):
            cells = [c.strip() for c in line.strip().strip("|").split("|")]
            claim, paper_cell = cells[0], cells[-1]
            text, errs = cell(paper_cell, paper)
            errors += [f"«{claim[:40]}»: {e}" for e in errs]
            out.append(f"| {claim} | {text} |")
        else:
            out.append(line)
    return head + "\n".join(out) + tail, errors


def main() -> int:
    check = "--check" in sys.argv
    paper = PAPER.read_text(encoding="utf-8")
    status = 0
    for path in sorted((ROOT / "manuscript").glob("volumen-*.md")):
        text = path.read_text(encoding="utf-8")
        new, errors = render(text, paper)
        for e in errors:
            print(f"{path.name}: {e}")
        status |= bool(errors)
        if new != text:
            if check:
                print(f"{path.name}: la sección «En el paper» está desactualizada (correr analysis/donde_refutarlo.py)")
                status = 1
            else:
                path.write_text(new, encoding="utf-8")
                print(f"{path.name}: sección «En el paper» regenerada")
    return status


if __name__ == "__main__":
    raise SystemExit(main())
