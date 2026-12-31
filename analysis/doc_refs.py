#!/usr/bin/env python3
"""Citas al paper por ID estable en los documentos vivos del proyecto (hoy, NUCLEO.md §0–11).

Problema: NUCLEO.md citaba el paper por número escrito a mano ("Proposición 6/10", "D.9",
"§5 ítem 9"), y cada renumeración lo dejaba apuntando a otra cosa o a nada. Las páginas
generadas ya citan por `[[ref:<uuid>]]` (analysis/paper_refs.py); un documento que se lee
en crudo necesita además ver el número, así que acá una cita es un link markdown:

    [Proposición 6](ref:187a887c-180d-49e7-8fdb-640275124ece)(ii)
    Proposiciones [3](ref:…) y [4](ref:…)

El UUID es la referencia; el texto del link es una copia en caché de la etiqueta actual,
que este script reescribe desde `manuscript/result-ids.json`. El texto lleva la etiqueta
completa ("Proposición 6", "Apéndice K.4", "§4.5", "Apéndice N, ítem 9") o sólo su número
("6", "K.4", "9") cuando la prosa ya dice el tipo ("Proposiciones 3 y 4"). Un rango
("Definiciones 1–4") se escribe con cada número, porque una inserción en el medio lo cambiaría.

    python3 analysis/doc_refs.py           # reescribe las etiquetas desactualizadas
    python3 analysis/doc_refs.py --check   # falla si alguna etiqueta o ID no está al día,
                                           # o si quedó una cita al paper escrita a mano

Una renumeración del paper ya no puede dejar una cita apuntando al resultado equivocado:
el ID no cambia, y la etiqueta se regenera. Un resultado borrado deja un ID desconocido,
que falla en vez de apuntar a otro lado.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
REGISTRY = ROOT / "manuscript" / "result-ids.json"
NUCLEO = ROOT / "NUCLEO.md"
# NUCLEO §12 en adelante son entradas fechadas: conservan la numeración de su fecha.
LIVE_END = "\n## 12."

UUID = r"[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}"
# Long inline form, accepted on input and rewritten to the short one.
LINK = re.compile(rf"\[([^\]\n]+)\]\(ref:({UUID})\)")
# The form the documents keep: a markdown reference link keyed by the id's first 8 hex digits
# (unique across the registry; checked), with the full id in a definition block that this
# script generates at the end of the file. Raw text reads «[Proposición 6][187a887c]», not a
# 36-character UUID per citation.
REFLINK = re.compile(r"\[([^\]\n]+)\]\[([0-9a-f]{8})\]")
DEFS_HEAD = ("<!-- Referencias al paper: las genera analysis/doc_refs.py desde "
             "manuscript/result-ids.json; no editar a mano. -->")
# A definition line points at the paper section that holds the result, so the link opens in
# any Markdown viewer (GitHub included); the stable id rides in the link title. Until
# 2026-10-30 the target was the bare id, `ref:<uuid>`, which no viewer can follow: every link
# in the reading guide went nowhere outside the generated site. Both forms are read back.
DEF_LINE = re.compile(rf'^\[([0-9a-f]{{8}})\]: (?:ref:({UUID})|\S+ "ref:({UUID})")[ \t]*$', re.M)
PAPER = ROOT / "manuscript" / "paper.md"
HEADING = re.compile(r"^(#{1,6})\s+(.*?)\s*#*\s*$")
ID_COMMENT = re.compile(rf"<!-- id: ({UUID}) -->")


def gh_slug(heading: str) -> str:
    """GitHub's anchor for a heading: markup dropped, lowercase, letters/digits/spaces/hyphens
    kept (accented letters included), spaces to hyphens."""
    text = re.sub(r"\[([^\]]*)\]\([^)]*\)", r"\1", heading)
    text = re.sub(r"[*`$\\]", "", text).lower()
    return "".join(c for c in text if c.isalnum() or c in " -_").replace(" ", "-")


def paper_anchors() -> dict[str, str]:
    """uuid -> anchor of the heading that holds it: the heading right after its id comment
    (sections, appendices), else the nearest heading above (numbered results)."""
    lines = PAPER.read_text(encoding="utf-8").splitlines()
    seen: dict[str, int] = {}
    slug_at: list[str | None] = []
    current = None
    for line in lines:
        m = HEADING.match(line)
        if m:
            base = gh_slug(m.group(2))
            n = seen.get(base, 0)
            seen[base] = n + 1
            current = base if n == 0 else f"{base}-{n}"
        slug_at.append(current)
    out = {}
    for i, line in enumerate(lines):
        for m in ID_COMMENT.finditer(line):
            nxt = next((j for j in range(i + 1, min(i + 3, len(lines))) if lines[j].strip()), None)
            out[m.group(1)] = slug_at[nxt] if nxt is not None and HEADING.match(lines[nxt]) else slug_at[i]
    return out


def def_target(uid: str, doc: Path | None, anchors: dict[str, str]) -> str:
    if doc is None:
        return f"ref:{uid}"
    import os
    rel = os.path.relpath(PAPER, doc.parent).replace(os.sep, "/")
    slug = anchors.get(uid)
    return f'{rel}#{slug} "ref:{uid}"' if slug else f'{rel} "ref:{uid}"'

# Una cita al paper escrita a mano. Lo que no es cita al paper queda fuera a propósito:
# "§N" sin punto es una sección del propio NUCLEO; un "§" pegado a un nombre de archivo
# en `código` apunta dentro de ese archivo; "Hecho N" es un resultado importado, sin ID.
KINDS = (r"Definici[óo]n(?:es)?|Proposici[óo]n(?:es)?|Teoremas?|Lemas?|Corolarios?|"
         r"Observaci[óo]n(?:es)?|Prop\.|Def\.|Obs\.|Cor\.")
BARE = re.compile(
    rf"\b(?:{KINDS})\s+\d"                     # Proposición 6, Prop. 7
    r"|\b(?:Apéndices?|Ap\.)\s+[A-Z]\b"        # Apéndice K, Ap. J, Apéndice K.4
    r"|(?<![\w.§/\\-])[A-O]\.\d+\b"            # K.4
    r"|§\s*\d+\.\d+"                           # §4.5 (NUCLEO no tiene subsecciones)
    r"|\bpaper(?:\.md)?\s+§\s*\d+"             # paper §5
)


def entries() -> dict[str, tuple[str, str]]:
    """id -> (etiqueta completa, sólo el número)."""
    data = json.loads(REGISTRY.read_text(encoding="utf-8"))
    out = {r["id"]: (r["display"], r["number"]) for r in data["results"]}
    out.update({s["id"]: ("Apéndice " + s["display"], s["display"]) for s in data.get("sections", [])})
    # a body section has no shorter form than "§4.5"; an appendix is "Apéndice F" or "F"
    out.update({h["id"]: (h["display"], h["display"] if h["display"].startswith("§") else h["number"])
                for h in data.get("headings", [])})
    out.update({i["id"]: (i["display"], i["number"]) for i in data.get("items", [])})
    return out


def _is_short(label: str) -> bool:
    return " " not in label.strip()


def prefixes(table: dict[str, tuple[str, str]]) -> dict[str, str]:
    out: dict[str, str] = {}
    for uid in table:
        if uid[:8] in out:
            raise SystemExit(f"prefijo ambiguo {uid[:8]}: {out[uid[:8]]} y {uid}")
        out[uid[:8]] = uid
    return out


def sync(text: str, table: dict[str, tuple[str, str]], doc: Path | None = None) -> tuple[str, list[str]]:
    """Reescribe cada etiqueta desde el registro, pasa la forma larga a la corta y regenera el
    bloque de definiciones; devuelve (texto, errores)."""
    errors = []
    pre = prefixes(table)
    body = DEF_LINE.sub("", text).replace(DEFS_HEAD, "").rstrip("\n") + "\n"

    def label_for(label: str, uid: str) -> str:
        full, short = table[uid]
        return short if _is_short(label) else full

    def long_form(m: re.Match) -> str:
        label, uid = m.group(1), m.group(2)
        if uid not in table:
            errors.append(f"ID desconocido {uid} (etiqueta «{label}»): el resultado ya no existe")
            return m.group(0)
        return f"[{label_for(label, uid)}][{uid[:8]}]"

    def short_form(m: re.Match) -> str:
        label, key = m.group(1), m.group(2)
        if key not in pre:
            errors.append(f"clave desconocida [{key}] (etiqueta «{label}»): el resultado ya no existe")
            return m.group(0)
        return f"[{label_for(label, pre[key])}][{key}]"

    body = REFLINK.sub(short_form, LINK.sub(long_form, body))
    used = sorted({k for _, k in REFLINK.findall(body) if k in pre})
    if used:
        anchors = paper_anchors() if doc is not None else {}
        body += "\n" + DEFS_HEAD + "\n" + "".join(f"[{k}]: {def_target(pre[k], doc, anchors)}\n" for k in used)
    return body, errors


def _mask(text: str) -> str:
    """Borra (con espacios, para conservar posiciones) lo que no es cita a mano."""
    blank = lambda m: " " * len(m.group(0))  # noqa: E731
    # "`sources/x.md` §4.2" apunta dentro de ese archivo, no al paper
    text = re.sub(r"`[^`\n]*`\s*§\s*[\w.–-]+(?:\s*(?:,|y)\s*§\s*[\w.–-]+)*", blank, text)
    text = re.sub(r"`[^`\n]*`", blank, text)            # código: nombres de archivo, Coq
    text = LINK.sub(blank, text)                         # citas ya por ID
    text = REFLINK.sub(blank, text)
    text = DEF_LINE.sub(blank, text)
    text = re.sub(r"«[^»\n]*»", blank, text)             # texto citado: registro de lo que
    text = re.sub(r'"[^"\n]*"', blank, text)             # decía antes, no un puntero vivo
    text = re.sub(r"“[^”\n]*”", blank, text)
    return text


def hand_written(text: str) -> list[str]:
    masked = _mask(text)
    return [
        f"línea {text.count(chr(10), 0, m.start()) + 1}: «{text[m.start():m.end() + 12].splitlines()[0]}»"
        for m in BARE.finditer(masked)
    ]


# The canonical symbol table, at the end of NUCLEO, is live too (2026-11-25, linear relay read): it
# held «Observación 5ter» (now 18) and «Prop. 7» (now 9), hand-typed, because only §0–11 were read.
SYMBOLS = "\n## Tabla de símbolos"


def live_part(text: str) -> str:
    if LIVE_END not in text:
        raise SystemExit(f"NUCLEO.md ya no tiene '{LIVE_END.strip()}': actualizar LIVE_END")
    if SYMBOLS not in text:
        raise SystemExit(f"NUCLEO.md ya no tiene '{SYMBOLS.strip()}': actualizar SYMBOLS")
    table = text.split(SYMBOLS, 1)[1].split("\n## ", 1)[0]
    return text.split(LIVE_END)[0] + SYMBOLS + table


MAPA = ROOT / "MAPA_CONCEPTUAL.md"
GUIA = ROOT / "manuscript" / "GUIA_DE_LECTURA.md"
# Each document and the part of it that must cite the paper only by id. MAPA joined on
# 2026-10-15: it used bare [[ref:<uuid>]] tokens, unreadable raw and unchecked here. The
# reading guide joined on 2026-10-24: a map of the paper that cited by hand-typed number
# would be one more copy that rots on the next renumbering.
DOCS = {NUCLEO: live_part, MAPA: lambda text: text, GUIA: lambda text: text}


def _verification_part(text: str) -> str:
    """A volume cites the paper only in its last section, «En el paper» (refreshed by
    analysis/donde_refutarlo.py); the rest of the volume names other authors' results
    («Proposición 3.4» of Weinberger and Shayevitz), which are not paper citations."""
    m = re.search(r"\n## \d+\. En el paper\n", text)
    if not m:
        return ""
    end = text.find("\n## ", m.end())
    return text[m.end() : end if end != -1 else len(text)]


# 2026-11-06: the volumes joined (estrategia editorial, §3): the paper is where the series is refuted.
DOCS.update(dict.fromkeys(sorted((ROOT / "manuscript").glob("volumen-*.md")), _verification_part))


def sync_file(path: Path = NUCLEO) -> tuple[str, str, int, list[str]]:
    """(texto actual, texto sincronizado, etiquetas cambiadas, errores) de un documento."""
    text = path.read_text(encoding="utf-8")
    new, errors = sync(text, entries(), path)
    stale = sum(a != b for a, b in zip(REFLINK.findall(text), REFLINK.findall(new))) + len(LINK.findall(text))
    stale += int(new != text and stale == 0)  # definition block out of date
    return text, new, stale, errors


def main() -> int:
    check = "--check" in sys.argv
    status = 0
    for path, part in DOCS.items():
        text, new, stale, errors = sync_file(path)
        bare = hand_written(part(new))
        tokens = [f"token sin etiqueta [[ref:…]] (usar [etiqueta][clave]): {m.group(0)[:20]}…"
                  for m in re.finditer(r"\[\[ref:[0-9a-f-]{36}\]\]", new)]
        name = path.name
        if check:
            problems = errors + [f"etiquetas desactualizadas: {stale} (correr analysis/doc_refs.py)"] * bool(stale)
            problems += [f"cita al paper escrita a mano, {b}" for b in bare] + tokens
            print("\n".join(f"{name}: {p}" for p in problems) or f"{name}: {len(REFLINK.findall(text))} citas por ID, al día")
            status |= bool(problems)
            continue
        if new != text:
            path.write_text(new, encoding="utf-8")
        print(f"{name}: {stale} etiquetas actualizadas")
        for e in errors + bare + tokens:
            print(f"{name}: {e}")
        status |= bool(errors)
    return int(status)


if __name__ == "__main__":
    sys.exit(main())
