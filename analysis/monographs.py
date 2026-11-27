#!/usr/bin/env python3
"""The academic layer as an article and its companion monographs (author, 2026-11-13: «in a sense every
appendix is a companion monograph»). Editorial report: reviews/division/editorial-monografias-2026-11-13.md.

One source and one numbering stay: manuscript/paper.md, with every result number and appendix letter
where it is (STYLE_GUIDE §XIII). What changes is how the layer is read and shipped. Each piece has a
reader and a promise. A piece is a list of sections of the same file, so a monograph is cut from the
source and never copied (the HoTT book's rule). The fixed title splits along the same seam:
«Libertad cuantificada» is the article, «reglas de autómatas» is Monograph II.

    python3 analysis/monographs.py            # words per piece and citations between monographs
    python3 analysis/monographs.py --write    # artifacts/monografias/<slug>.md, input of the PDF build
"""

from __future__ import annotations

import re
import sys
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parent.parent
PAPER = ROOT / "manuscript" / "paper.md"
OUT = ROOT / "artifacts" / "monografias"

# Section keys: "CUERPO" (abstract to §7), an appendix letter ("K"), or an appendix subsection ("L.3").
PIECES: dict[str, dict[str, Any]] = {
    "articulo": {
        "title": "Libertad cuantificada",
        "sections": ["CUERPO", "B", "C", "D", "G"],
        "reader": "un investigador de otra disciplina que conoce cálculo y probabilidad",
        "promise": "la libertad como respuesta del entorno, en dos partes con umbral, y cómo se mide cada una",
    },
    "juego-lento": {
        "title": "El juego lento de las reglas",
        "sections": ["K", "L.1", "L.2"],
        # article subsections restated whole: §2.2 defines F, lambda', mu' and beta, which K uses on
        # every page and which no numbered statement carries (edition-1 read, 2026-11-19)
        "restates": ["2.2"],
        "reader": "un especialista en dinámica de aprendizaje y teoría de juegos",
        "promise": "el Teorema 1, enunciado en K.7 y mecanizado en parte, y qué hipótesis de su puente cumple la "
                   "atención real, cada una con su estado; lo que precede a K.7 arma sus piezas",
    },
    "reglas-de-automatas": {
        "title": "Reglas de autómatas que sobreviven al calor",
        "sections": ["E", "F", "L.3", "L.4"],
        "reader": "un investigador de autómatas celulares o de análisis de funciones booleanas",
        "promise": "qué reglas recupera la atención a temperatura positiva, y cuáles no, con el crédito previo",
    },
    "instancia-medida": {
        "title": "La instancia softmax, medida",
        "sections": ["J"],
        "reader": "un experimentalista que quiere reproducir la medición",
        "promise": "R0 medido sobre un par softmax entrenado, con su metodología, y el estimador de la "
                   "libertad-de-meta validado contra la forma cerrada del instrumento",
        # small pieces restate every article result they cite, not only those cited twice (read 09)
        "relies_min": 1,
    },
    "lecturas": {
        "title": "Lecturas y propuestas",
        "sections": ["H", "M"],
        "reader": "un investigador que busca puentes abiertos con otras literaturas",
        "promise": "identificaciones señaladas, cada una rotulada como propuesta, con lo que falta para ser resultado",
        "relies_min": 1,
    },
    "aparato": {
        "title": "Aparato: símbolos, glosario, problemas abiertos y verificación",
        "sections": ["A", "I", "N", "O", "REFERENCIAS"],
        "reader": "cualquier lector de las otras piezas",
        "promise": "los símbolos, los términos, lo abierto y la marca de verificación de cada resultado",
    },
}
MONOGRAPHS = ["juego-lento", "reglas-de-automatas", "instancia-medida", "lecturas"]


def sections(paper: str) -> dict[str, tuple[int, int]]:
    """Every section key with its [start, end) span in the paper."""
    out: dict[str, tuple[int, int]] = {}
    apps = [(m.start(), m.group(1)) for m in re.finditer(r"(?m)^## Apéndice ([A-Z])\.", paper)]
    refs = paper.index("\n## Referencias") + 1
    # the body starts after the paper's own front matter: copying it put a second title and an old date
    # in the middle of the article (edition-1 read 01, 2026-11-19)
    front = re.match(r"---\n.*?\n---\n", paper, re.S)
    out["CUERPO"] = (front.end() if front else 0, apps[0][0])
    bounds = apps + [(refs, "")]
    for (a, k), (b, _) in zip(bounds, bounds[1:], strict=False):
        subs = [(m.start() + a, m.group(1)) for m in re.finditer(rf"(?m)^### ({k}\.\d+)\b", paper[a:b])]
        if k == "L":  # L is split between two monographs: its preamble goes with L.1
            out[k] = (a, subs[0][0])
            sb = subs + [(b, "")]
            for (x, sk), (y, _) in zip(sb, sb[1:], strict=False):
                out[sk] = (x, y)
        else:
            out[k] = (a, b)
    out["REFERENCIAS"] = (refs, len(paper))
    return out


def piece_of(key: str) -> str:
    owner = "juego-lento" if key == "L" else None
    for name, p in PIECES.items():
        if key in p["sections"]:
            owner = name
    if owner is None:
        raise KeyError(f"section {key} belongs to no piece")
    return owner


def text_of(piece: str, paper: str) -> str:
    spans = sections(paper)
    # the article carries the reference list too: its author-year citations must resolve inside the
    # piece (edition-1 read 01, 2026-11-19); the list's home in the partition stays the apparatus
    keys = PIECES[piece]["sections"] + (["L"] if piece == "juego-lento" else [])
    keys += ["REFERENCIAS"] if piece == "articulo" else []
    order = sorted(keys, key=lambda k: spans[k][0])
    return "".join(paper[spans[k][0] : spans[k][1]] for k in order)


def cross_citations(paper: str) -> dict[tuple[str, str], int]:
    """Citations from one monograph to another, by appendix letter or by a numbered result's home."""
    spans = sections(paper)
    home: dict[str, str] = {}
    for m in re.finditer(r"\*\*((?:Proposición|Observación|Teorema|Corolario|Lema|Definición) \d+)\b", paper):
        for k, (a, b) in spans.items():
            if a <= m.start() < b:
                home.setdefault(m.group(1), piece_of(k))
    letter_owner = {k: piece_of(k) for k in spans if len(k) == 1}
    counts: dict[tuple[str, str], int] = {}
    for k, (a, b) in spans.items():
        src = piece_of(k)
        if src not in MONOGRAPHS:
            continue
        seg = paper[a:b]
        targets = [letter_owner.get(m.group(1)) for m in re.finditer(r"Apéndices? ([A-Z])\b", seg)]
        targets += [home.get(m.group(0)) for m in re.finditer(
            r"(?:Proposición|Observación|Teorema|Corolario|Lema|Definición) \d+", seg)]
        for t in targets:
            if t in MONOGRAPHS and t != src:
                counts[(src, t)] = counts.get((src, t), 0) + 1
    return counts


_LABEL = r"(?:Proposición|Observación|Teorema|Corolario|Lema|Definición) \d+"


def statement_block(label: str, paper: str) -> str | None:
    """The quoted statement of a numbered result, cut verbatim from the paper (its `>` lines)."""
    lines = paper.split("\n")
    for i, line in enumerate(lines):
        if re.match(rf"(?:>\s*)+\*\*{re.escape(label)}\b", line):  # nested quotes too (Observación 1)
            j = i
            while j + 1 < len(lines) and lines[j + 1].startswith(">"):
                j += 1
            return "\n".join(lines[i : j + 1])
    return None


def piece_of_label(label: str, paper: str) -> str | None:
    """The piece where a numbered statement is stated (its bold label), or None."""
    m = re.search(rf"\*\*{re.escape(label)}\b", paper)
    if not m:
        return None
    for k, (a, b) in sections(paper).items():
        if a <= m.start() < b:
            return piece_of(k)
    return None


def relied_on(piece: str, paper: str) -> list[str]:
    """Article results a monograph relies on: every Definición it cites, and every result cited twice
    or more. The editorial rule (skill editorial-review §3): a piece restates what it relies on and may
    point only at what it merely mentions. Measured 2026-11-13: 10, 5, 1 and 4 results."""
    spans = sections(paper)
    home: dict[str, str] = {}
    for mm in re.finditer(rf"\*\*({_LABEL})\b", paper):
        for k, (a, b) in spans.items():
            if a <= mm.start() < b:
                home.setdefault(mm.group(1), piece_of(k))
    counts: dict[str, int] = {}
    for x in re.findall(_LABEL, text_of(piece, paper)):
        if home.get(x) == "articulo":
            counts[x] = counts.get(x, 0) + 1
    least = PIECES[piece].get("relies_min", 2)
    keep = {k for k, n in counts.items() if n >= least or k.startswith("Definición")}
    # a restated statement brings the definitions it cites: Definición 4 without Definición 3 left the
    # slow-game reader with an undefined term (edition-1 read 04, 2026-11-19)
    todo = list(keep)
    while todo:
        block = statement_block(todo.pop(), paper) or ""
        for d in re.findall(r"Definición \d+", block):
            if home.get(d) == "articulo" and d not in keep:
                keep.add(d)
                todo.append(d)
    return sorted(keep, key=lambda k: (k.split()[0], int(k.split()[1])))


def body_subsection(num: str, paper: str) -> str:
    """An article subsection copied whole, its heading demoted one level, for a monograph that relies
    on objects the subsection defines in prose (no numbered statement to cut)."""
    m = re.search(rf"(?m)^### {re.escape(num)} .*$", paper)
    if not m:
        raise ValueError(f"no article subsection {num}")
    end = re.compile(r"(?m)^#{2,3} ").search(paper, m.end())
    body = paper[m.end():end.start() if end else len(paper)].strip()
    body = re.sub(r"(?m)^<!-- id: [0-9a-f-]+ -->\n?", "", body)
    return "#" + m.group(0) + "\n\n" + body


def write_sources(paper: str) -> list[Path]:
    """One markdown per piece, with its front matter: the input of build_pdf_typst.py, never edited."""
    OUT.mkdir(parents=True, exist_ok=True)
    out = []
    for name in PIECES:
        path = OUT / f"{name}.md"
        path.write_text(source_text(name, paper), encoding="utf-8")
        out.append(path)
    return out


def source_text(name: str, paper: str) -> str:
    """The full markdown source of one piece, as write_sources writes it (also used to tell whether a
    built PDF is current)."""
    p = PIECES[name]
    head = (f'---\ntitle: "{p["title"]}"\nseries: "Libertad cuantificada y reglas de autómatas — '
            f'{"artículo" if name == "articulo" else "monografía compañera"}"\nlang: es\n---\n\n')
    door = (f"## Qué promete\n\nPara {p['reader']}. Promete {p['promise']}. "
            + ("Las monografías compañeras desarrollan sus apéndices largos. La marca de verificación de cada "
               "resultado (Apéndice O), los símbolos y el glosario están en el *Aparato*." if name == "articulo"
               else "Es compañera del artículo *Libertad cuantificada*, y cita por número los "
               "resultados de las demás piezas: la numeración es una sola.") + "\n\n")
    used = ""
    if name in MONOGRAPHS:
        blocks = [body_subsection(k, paper) for k in p.get("restates", [])]
        blocks += [b for b in (statement_block(k, paper) for k in relied_on(name, paper)) if b]
        if blocks:
            used = ("## Lo que usa del artículo\n\nLos enunciados del artículo de los que esta monografía "
                    "depende, copiados de la misma fuente al construirla:\n\n" + "\n\n".join(blocks) + "\n\n")
    return head + door + used + text_of(name, paper)


def main() -> int:
    paper = PAPER.read_text(encoding="utf-8")
    if "--write" in sys.argv:
        for p in write_sources(paper):
            print(f"wrote {p.relative_to(ROOT)}")
        return 0
    for name in PIECES:
        print(f"{len(text_of(name, paper).split()):7} {name:22} {PIECES[name]['title']}")
    print("\ncitations between monographs:")
    for (a, b), n in sorted(cross_citations(paper).items(), key=lambda x: -x[1]):
        print(f"  {a:22} -> {b:22} {n}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
