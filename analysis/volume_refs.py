#!/usr/bin/env python3
"""Citas a los volúmenes de la serie por ID estable, en las notas que duran.

Problema (2026-10-31): la serie se renumeró el 2026-10-30 (*La libertad no se siente; se mide*
pasó del 2 al 1, *Empujar una regla* del 1 al 4) y el 2026-10-31 (el 6 se partió en 6 y 7). Las
notas escritas antes seguían diciendo «volumen 2» o «volume 1» por el contenido de entonces: el
skill editorial, `coq/TEST_SUMMARY.md`, dos docstrings de tests, la memoria del proyecto. Cada
número existía, con otro contenido, y ningún test podía verlo. Es la misma clase que
`analysis/doc_refs.py` cerró para el paper.

Cada volumen lleva en su encabezado `id: <uuid>`. Una cita es un link markdown con clave `v:` y
los primeros 8 dígitos del ID:

    [volumen 4, *Empujar una regla*][v:8b1b0f28]
    [4][v:8b1b0f28]                       # sólo el número, cuando la prosa ya dice «volumen»

La etiqueta es una copia en caché que este script reescribe con el número y el título actuales, y
el bloque de definiciones al final apunta al archivo actual del volumen, así que el link se sigue
en cualquier visor. Una renumeración ya no deja una cita apuntando a otro volumen: el ID no
cambia, y la etiqueta y el archivo se regeneran. Un volumen borrado deja un ID desconocido, que
falla en vez de apuntar a otro lado.

    python3 analysis/volume_refs.py          # reescribe etiquetas y definiciones
    python3 analysis/volume_refs.py --check  # falla si algo no está al día, o si quedó
                                             # un «volumen N» escrito a mano en una nota cubierta

Los volúmenes mismos citan a sus vecinos por número a propósito: para el lector el número es el
orden de lectura, y `tests/test_series_volumes.py` exige que «De dónde viene» nombre al anterior.
"""

from __future__ import annotations

import os
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MANUSCRIPT = ROOT / "manuscript"

UUID = r"[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}"
REFLINK = re.compile(r"\[([^\]\n]+)\]\[v:([0-9a-f]{8})\]")
DEFS_HEAD = (
    "<!-- Referencias a los volúmenes: las genera analysis/volume_refs.py desde el `id:` de "
    "cada manuscript/volumen-*.md; no editar a mano. -->"
)
DEF_LINE = re.compile(rf'^\[v:([0-9a-f]{{8}})\]: \S+ "vol:({UUID})"[ \t]*\n?', re.M)
# A hand-written volume number: Spanish or English, singular, with or without «vol.».
# One line break may sit inside the phrase, a blank line may not («Pasos por volumen» then a list
# item «1.»), and «vol. 1, 128–135» is a journal's volume in a bibliography entry.
BARE = re.compile(r"\b(?:volumen|volume|vol\.)(?:[ \t]+|[ \t]*\n[ \t]*)\d\b(?!,\s*\d)", re.I)

# The notes that must cite volumes only by id. CHANGELOG and reviews/ are dated records and keep
# the numbering of their date; tests/ are code, and their docstrings name volumes by title.
DOCS = (
    [
        # 2026-10-31: CLAUDE.md/AGENTS.md carried «[volumen 4, *Empujar una regla*]» after the
        # renumbering made it 6; the example that teaches the rule was the one stale citation.
        ROOT / "CLAUDE.md",
        ROOT / "AGENTS.md",
        ROOT / "README.md",
        ROOT / "manuscript" / "GUIA_DE_LECTURA.md",
        # coq/TEST_SUMMARY.md left on 2026-11-06: Coq is below the volumes (STYLE_GUIDE §XXV)
        ROOT / "reviews" / "division" / "plan-volumenes-2026-10-30.md",
        ROOT / "reviews" / "division" / "estrategia-editorial-2026-11-06.md",
    ]
    + sorted((ROOT / "sources").glob("*.md"))
    + sorted((ROOT / ".claude" / "skills").glob("*/SKILL.md"))
)


LAB_TOKEN = re.compile(r"\[\[vol:([0-9a-f]{8})\]\]")


def resolve_tokens(html: str) -> str:
    """`[[vol:<8 hex>]]` in a generated page -> a link to that volume's page on the site, with its
    current number and title (2026-11-06: the labs, the middle layer, cite the volume they run).
    An unknown id raises, so a stale citation fails the build."""
    table = {uid[:8]: entry for uid, entry in volumes().items()}

    def link(m: re.Match) -> str:
        if m.group(1) not in table:
            raise KeyError(f"unknown volume id {m.group(1)}")
        n, title, path = table[m.group(1)]
        return f'<a href="{path.stem}.html">volumen {n}, <em>{title}</em></a>'

    return LAB_TOKEN.sub(link, html)


def volumes() -> dict[str, tuple[int, str, Path]]:
    """id -> (número, título, archivo)."""
    out = {}
    for p in MANUSCRIPT.glob("volumen-*.md"):
        text = p.read_text(encoding="utf-8")
        n = int(re.match(r"volumen-(\d+)-", p.name).group(1))
        uid = re.search(rf"^id: ({UUID})$", text, re.M)
        title = re.search(r'^title: "(.*)"$', text, re.M)
        if not uid or not title:
            raise SystemExit(f"{p.name}: falta `id:` o `title:` en el encabezado")
        if uid.group(1) in out:
            raise SystemExit(f"{p.name}: ID repetido {uid.group(1)}")
        out[uid.group(1)] = (n, title.group(1), p)
    return out


def prefixes(table: dict[str, tuple[int, str, Path]]) -> dict[str, str]:
    out: dict[str, str] = {}
    for uid in table:
        if uid[:8] in out:
            raise SystemExit(f"prefijo ambiguo {uid[:8]}")
        out[uid[:8]] = uid
    return out


def sync(text: str, table: dict, doc: Path | None = None) -> tuple[str, list[str]]:
    errors: list[str] = []
    pre = prefixes(table)
    body = DEF_LINE.sub("", text).replace(DEFS_HEAD + "\n", "").replace(DEFS_HEAD, "")

    def label(m: re.Match) -> str:
        old, key = m.group(1), m.group(2)
        if key not in pre:
            errors.append(
                f"clave desconocida [v:{key}] (etiqueta «{old}»): el volumen ya no existe"
            )
            return m.group(0)
        n, title, _ = table[pre[key]]
        new = str(n) if old.strip().isdigit() else f"volumen {n}, *{title}*"
        return f"[{new}][v:{key}]"

    body = REFLINK.sub(label, body).rstrip("\n") + "\n"
    used = sorted({k for _, k in REFLINK.findall(body) if k in pre})
    if used:
        lines = []
        for k in used:
            _, _, path = table[pre[k]]
            target = os.path.relpath(path, doc.parent).replace(os.sep, "/") if doc else path.name
            lines.append(f'[v:{k}]: {target} "vol:{pre[k]}"\n')
        block = DEFS_HEAD + "\n" + "".join(lines)
        # A file can also carry doc_refs.py's block of paper definitions, which that script always
        # moves to the end. Appending ours after it made the two scripts swap the blocks on every
        # run, so each one's --check failed whenever the other ran last (2026-10-31, the reading
        # guide). Ours goes just before theirs, an order both scripts leave as it is.
        paper_head = "<!-- Referencias al paper: las genera analysis/doc_refs.py"
        if paper_head in body:
            i = body.index(paper_head)
            body = body[:i].rstrip("\n") + "\n\n" + block + "\n" + body[i:]
        else:
            body += "\n" + block
    return body, errors


def hand_written(text: str) -> list[str]:
    masked = re.sub(r"`[^`\n]*`", lambda m: " " * len(m.group(0)), text)
    masked = REFLINK.sub(lambda m: " " * len(m.group(0)), masked)
    masked = re.sub(r"«[^»\n]*»", lambda m: " " * len(m.group(0)), masked)
    return [
        f"línea {text.count(chr(10), 0, m.start()) + 1}: «{text[m.start() : m.end() + 20].splitlines()[0]}»"
        for m in BARE.finditer(masked)
        if "OUTLEARN" not in text[max(0, m.start() - 80) : m.end() + 80]  # another series' volume
    ]


def main() -> int:
    check = "--check" in sys.argv
    table = volumes()
    status = 0
    for path in DOCS:
        text = path.read_text(encoding="utf-8")
        new, errors = sync(text, table, path) if REFLINK.search(text) else (text, [])
        problems = errors + [f"cita a un volumen escrita a mano, {b}" for b in hand_written(new)]
        if check:
            if new != text:
                problems.append(
                    "etiquetas o definiciones desactualizadas (correr analysis/volume_refs.py)"
                )
        elif new != text:
            path.write_text(new, encoding="utf-8")
        for p in problems:
            print(f"{path.relative_to(ROOT)}: {p}")
        status |= bool(problems)
    return int(status)


if __name__ == "__main__":
    sys.exit(main())
