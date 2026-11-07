#!/usr/bin/env python3
"""The essence check: are the roots of the work still where a reader meets it, and does each part weigh
what it should?

The work began on 2026-07-02 with seven ideas, before any theorem (`reviews/division/la-esencia-2026-11-07.md`,
estrategia editorial §10). Four months later the proofs had kept them and the front door had lost them:
Lewin appeared zero times in the eight volumes, the experiment the project started from was buried in an
appendix, and the text that describes the text had grown to a third of the body. No guard saw it,
because every guard checked a piece against the layer below, and none checked the whole against its
origin.

This script measures three things, from the files, every time:

1. **The roots**: for each one, whether it appears at the door (the abstract and §1 of the paper), in the
   body, and in which volumes. Markers are regular expressions, validated by hand on 2026-11-07.
2. **The weight of the body**, by the class of each section: door, core, second thread, self-description.
   A new section must be classified here, or the guard fails, so nothing grows unseen.
3. **The weight of the series**, by what each volume carries: a root, or the second thread.

    python3 analysis/essence_check.py          # the report
    python3 analysis/essence_check.py --json   # the numbers, for the guard and for comparing over time

The guard is `tests/test_essence.py`: ceilings that only go down and floors that only go up.
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PAPER = ROOT / "manuscript" / "paper.md"
VOLUMES = sorted((ROOT / "manuscript").glob("volumen-*.md"))
ORIGIN = "af11d5a"  # the first draft, 2026-07-02: `git show af11d5a:manuscript/paper.md`

# The seven roots. A root is present in a text when every one of its `markers` matches there: a
# presence test, not a reading test. A root with two halves has two markers, so that a text carrying
# only the technical half (the door says «se mide», not «cambiar el juego») does not pass.
ROOTS = {
    "lewin": {
        "idea": "Lewin hecho preciso: la conducta es la persona leyendo su entorno, B = f(P, E); "
        "formalizado al mínimo, eso es la atención (Lewin es el sujeto)",
        "markers": [r"Lewin"],
    },
    "respuesta": {
        "idea": "el entorno es un segundo jugador, y la libertad es su respuesta: una derivada, 1 − γ",
        "markers": [r"acoplamiento|acoplad", r"respond|respuesta"],
    },
    "medir": {
        "idea": "no se siente, se mide, y medir cuesta; si el campo es cautivo, dejar de empujar y "
        "cambiar el juego",
        # two halves: the measuring (present at the door) and its practical consequence
        "markers": [r"se mide|perturb", r"cambiar el juego|dejar de empujar"],
    },
    "seguir-jugando": {
        "idea": "la vida es una secuencia entre nacimiento y muerte, y el fin no es ganar sino seguir jugando",
        # two halves: the second freedom, and the image of life that motivated it
        "markers": [r"seguir siendo uno mismo|continuaci", r"seguir jugando|nacimiento|muerte"],
    },
    "identidad-cultura": {
        "idea": "identidad y cultura son dos autodestilaciones; su competencia da socialización o "
        "liderazgo (R0); el ciclo de Lewin descongelar, mover, recongelar",
        "markers": [r"cultura|socializaci[oó]n|liderazgo"],
    },
    "patron-persona": {
        "idea": "el autómata es una persona en su tablero: un glider sigue siendo él mismo mientras se mueve",
        "markers": [r"\bglider\b|planeador"],
    },
    "cierre": {
        "idea": "libre no es quien no tiene barreras, sino aquel cuyo esfuerzo no es cancelado por el "
        "campo, y que puede seguir jugando",
        "markers": [r"esfuerzo no (?:es|queda) cancelado"],
    },
}

# Each section of the body (before Apéndice A), by heading prefix. «autodescripcion» is text whose
# subject is the text itself: what it shows, its scope, its contributions, its order, its coverage.
# Related work is about other people's work and is not counted there.
SECTION_CLASS = {
    "## Resumen": "puerta",
    "## 1. ": "puerta",
    "### 1.1 ": "autodescripcion",
    "## 2. ": "nucleo",
    "### 2.1 ": "nucleo",
    "### 2.2 ": "nucleo",
    "### 2.3 ": "segundo-hilo",
    "## 3. ": "nucleo",
    "### 3.1 ": "nucleo",
    "### 3.2 ": "nucleo",
    "## 4. ": "nucleo",
    "### 4.1 ": "nucleo",
    "### 4.2 ": "nucleo",
    "### 4.3 ": "nucleo",
    "### 4.4 ": "nucleo",
    "### 4.5 ": "segundo-hilo",
    "### 4.6 ": "nucleo",  # the Lewin-former, read: R0, identity over norm (root identidad-cultura)
    "## 5. ": "autodescripcion",
    "## 6. ": "autodescripcion",
    "### 6.1 ": "autodescripcion",
    "### 6.2 ": "trabajo-relacionado",
    "### 6.3 ": "autodescripcion",
    "### 6.4 ": "autodescripcion",
    "## 7. ": "nucleo",  # the closing line is a root
}

# What each volume carries, by its front-matter id prefix: the root it is the home of, or the second
# thread (rules, attention, automata as a question of their own). The map is in estrategia §10.
VOLUME_CARRIES = {
    "dee69cb0": ["respuesta", "medir"],  # 1, La libertad no se siente; se mide
    "5e21a45c": ["seguir-jugando"],  # 2, Seguir siendo uno mismo
    "90e04893": [],  # 3, La carrera de las reglas
    "ef502799": [],  # 4, La Reina Roja de las reglas
    "e4265d85": [],  # 5, La atención tiene energía libre
    "8b1b0f28": [],  # 6, Empujar una regla
    "46cbea25": [],  # 7, Reglas que sobreviven al calor
    "94a8b2bf": [],  # 8, El peso de la clave correcta
}


def root_present(name: str, text: str) -> bool:
    """Every marker of the root matches somewhere in `text`."""
    return all(re.search(m, text, re.I) for m in ROOTS[name]["markers"])


def _words(text: str) -> int:
    return len(text.split())


def body_sections(paper: str) -> list[tuple[str, str]]:
    """(heading, text) for each section of the body, up to Apéndice A."""
    body = paper[: paper.index("\n## Apéndice A.")]
    heads = list(re.finditer(r"^#{2,3} .*$", body, re.M))
    return [
        (m.group(0), body[m.start() : (heads[i + 1].start() if i + 1 < len(heads) else len(body))])
        for i, m in enumerate(heads)
    ]


def classify(heading: str) -> str | None:
    best = None
    for prefix, cls in SECTION_CLASS.items():
        if heading.startswith(prefix) and (best is None or len(prefix) > len(best[0])):
            best = (prefix, cls)
    return best[1] if best else None


def unclassified(paper: str) -> list[str]:
    return [h for h, _ in body_sections(paper) if classify(h) is None]


def body_weights(paper: str) -> dict[str, float]:
    counts: dict[str, int] = {}
    for h, text in body_sections(paper):
        cls = classify(h) or "sin-clase"
        counts[cls] = counts.get(cls, 0) + _words(text)
    total = sum(counts.values())
    return {k: round(100 * v / total, 1) for k, v in sorted(counts.items())} | {"palabras": total}


def door(paper: str) -> str:
    return paper[paper.index("## Resumen") : paper.index("\n### 1.1 ")]


def _volume_id(text: str) -> str:
    m = re.search(r"^id: ([0-9a-f]{8})", text, re.M)
    return m.group(1) if m else ""


def roots_report(paper: str) -> dict[str, dict]:
    body = paper[: paper.index("\n## Apéndice A.")]
    out = {}
    for name, r in ROOTS.items():
        pats = [re.compile(m, re.I) for m in r["markers"]]

        def present(text: str, pats=pats) -> bool:
            return all(p.search(text) for p in pats)

        vols = [
            p.name
            for p in VOLUMES
            if present(p.read_text(encoding="utf-8").split("<!-- Referencias")[0])
        ]
        out[name] = {
            "puerta": present(door(paper)),
            "cuerpo": len(pats[-1].findall(body)),
            "volumenes": vols,
            "hogar": [vid for vid, carried in VOLUME_CARRIES.items() if name in carried],
        }
    return out


def series_weights() -> dict[str, float]:
    words = {"raiz": 0, "segundo-hilo": 0}
    for p in VOLUMES:
        text = p.read_text(encoding="utf-8")
        key = "raiz" if VOLUME_CARRIES.get(_volume_id(text)) else "segundo-hilo"
        words[key] += _words(text)
    total = sum(words.values())
    return {k: round(100 * v / total, 1) for k, v in words.items()} | {"palabras": total}


def measure() -> dict:
    paper = PAPER.read_text(encoding="utf-8")
    roots = roots_report(paper)
    return {
        "raices": roots,
        "raices_en_la_puerta": sum(r["puerta"] for r in roots.values()),
        "raices_sin_volumen": sum(not r["volumenes"] for r in roots.values()),
        "raices_sin_hogar": sum(not r["hogar"] for r in roots.values()),
        "cuerpo": body_weights(paper),
        "serie": series_weights(),
        "sin_clase": unclassified(paper),
    }


def main() -> int:
    m = measure()
    if "--json" in sys.argv:
        print(json.dumps(m, ensure_ascii=False, indent=2))
        return 0
    print(f"Raíces (origen: git show {ORIGIN}:manuscript/paper.md)\n")
    for name, r in m["raices"].items():
        vols = ", ".join(v.split("-")[1] for v in r["volumenes"]) or "ninguno"
        print(
            f"  {name:18} puerta={'sí' if r['puerta'] else 'NO':2}  cuerpo={r['cuerpo']:3}  "
            f"volúmenes: {vols:12}  hogar: {len(r['hogar'])}"
        )
    print(
        f"\n  en la puerta: {m['raices_en_la_puerta']}/7   sin volumen: {m['raices_sin_volumen']}   "
        f"sin hogar: {m['raices_sin_hogar']}"
    )
    print(f"\nCuerpo ({m['cuerpo']['palabras']} palabras), % por clase:")
    for k, v in m["cuerpo"].items():
        if k != "palabras":
            print(f"  {k:20} {v:5}")
    print(
        f"\nSerie ({m['serie']['palabras']} palabras): raíz {m['serie']['raiz']} %, "
        f"segundo hilo {m['serie']['segundo-hilo']} %"
    )
    if m["sin_clase"]:
        print(
            "\nSecciones sin clase (clasificarlas en SECTION_CLASS):", *m["sin_clase"], sep="\n  "
        )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
