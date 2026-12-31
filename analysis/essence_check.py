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
from typing import Any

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
    # §5 is scope and what could refute the work: content, not a description of the text. Its
    # closing status list restates Apéndice N and K.13, so it got its own heading on 2026-11-07.
    "## 5. ": "alcance",
    "### 5.1 ": "autodescripcion",
    "## 6. ": "autodescripcion",
    "### 6.1 ": "autodescripcion",
    "### 6.2 ": "trabajo-relacionado",
    "## 7. ": "nucleo",  # the closing line is a root
}

# What each volume carries, by its front-matter id prefix: the root it is the home of, or the second
# thread (rules, attention, automata as a question of their own). The map is in estrategia §10.
VOLUME_CARRIES = {
    "dee69cb0": ["lewin", "respuesta", "medir"],  # 1, La libertad no se siente; se mide
    "5e21a45c": ["seguir-jugando", "patron-persona", "cierre"],  # 2, Seguir siendo uno mismo
    "7c108629": ["identidad-cultura"],  # 3, Identidad y cultura (2026-11-12)
    "90e04893": [],  # 4, La carrera de las reglas
    "ef502799": [],  # 5, La Reina Roja de las reglas
    "e4265d85": [],  # 6, La atención tiene energía libre
    "8b1b0f28": [],  # 7, Empujar una regla
    "46cbea25": [],  # 8, Reglas que sobreviven al calor
    "94a8b2bf": [],  # 9, El peso de la clave correcta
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
    return paper[paper.index("## Resumen") : paper.index("\n## 2. ")]


def _volume_id(text: str) -> str:
    m = re.search(r"^id: ([0-9a-f]{8})", text, re.M)
    return m.group(1) if m else ""


def roots_report(paper: str) -> dict[str, dict[str, Any]]:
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


# The noise of the prose (2026-11-12, second essence pass): the roots were back at the door, and the
# body's prose still read like the 07-09 drift. Against the first draft, sentences had grown from 23 to
# 34 words on average, sentences over 40 words from 8 % to 27 %, and pointers to another section from 4
# to 14 per thousand words; the abstract went from 156 words to 583. Tables and quoted statements are
# left out: their rows are not sentences. Validated on a hand-read sample (the longest «sentences» were
# tables until they were excluded).
POINTER = re.compile(r"§\d[\d.]*|Apéndices? [A-O](?:\.\d+)?")
META = re.compile(
    r"\bCoq\b|⊢|◐|∅|mecaniz|el paper\b|este trabajo|el texto\b|el cuerpo\b|Apéndice O|estatus|verificad",
    re.I,
)


def prose_noise(paper: str) -> dict[str, float]:
    """Sentence length, long sentences, pointers and meta-talk in the body's prose, and the abstract."""
    text = re.sub(r"<!--.*?-->", "", paper, flags=re.S)
    text = re.sub(r"\$\$.*?\$\$", " F ", text, flags=re.S)
    end = text.find("\n## Apéndice A.")
    if end < 0:
        end = text.find("\n## Referencias")
    lines = text[:end].splitlines()
    prose = "\n".join(line for line in lines if not line.lstrip().startswith(("|", ">")))
    flat = re.sub(r"\s+", " ", prose)
    sentences = [
        len(x.split())
        for x in re.split(r"(?<=[.!?])\s+(?=[A-ZÁÉÍÓÚ¿*])", flat)
        if len(x.split()) > 3
    ]
    n = _words(prose)
    a = text.find("## Resumen")
    abstract = text[a : text.find("\n## 1", a)]
    return {
        "frase_media": round(sum(sentences) / len(sentences), 1),
        "frases_largas_pct": round(100 * sum(x > 40 for x in sentences) / len(sentences), 1),
        "punteros_por_mil": round(1000 * len(POINTER.findall(prose)) / n, 1),
        "meta_por_mil": round(1000 * len(META.findall(prose)) / n, 1),
        "resumen_palabras": len(abstract.split()) - 2,
    }


# The origin's ideas, one by one (2026-11-13, fourth pass): 51 ideas of the first draft, the session it
# came from, the 07-03 synthesis and the 07-09 door, each with a pattern checked by hand. The roots say
# what the work is about; this list says what it said. An idea leaves the paper only with a reason.
ORIGIN_IDEAS: list[tuple[str, str]] = [
    ('O1 Lewin B=f(P,E), nociones cualitativas', r"cualitativ"),
    ('O2 vocabulario de Lewin (valencia/tensión/barrera/locomoción)', r"locomoci[oó]n"),
    ('O3 subjetividad del campo: mismo entorno, otra persona, otro campo', r"mismo entorno con distinta persona|distinta persona"),
    ('O4 contemporaneidad = normalización', r"contemporaneidad"),
    ('O5 la conducta es un desplazamiento, no una etiqueta', r"no es una etiqueta"),
    ('O6 tensión = distancia a la meta', r"[Tt]ensi[oó]n es"),
    ('O7 barrera = región con peso nulo', r"w_i\s*\\to\s*0|peso se anula"),
    ('O8 el entorno no es pasivo: segundo jugador', r"segundo jugador"),
    ('O9 rigidez de la persona = identidad', r"rigidez de la (?:\*\*)?identidad"),
    ('O10 rigidez del entorno = norma / cultura', r"la de la \*\*norma\*\*|rigidez del entorno"),
    ('O11 viaje con recurso agotable, consumo en U, v*', r"agotable|forma de U|máxima economía"),
    ('O12 brecha y curva de reacción', r"curva de reacci[oó]n"),
    ('O13 tasa de cierre r(v), dr/dv = 1−γ', r"tasa de cierre"),
    ('O14 alcanzabilidad: la curva cruza la diagonal', r"diagonal"),
    ('O15 ¿qué pasa al empujar más fuerte?', r"empuja[rn]? más|empujón extra"),
    ('O16 Zenón, Aquiles', r"Aquiles"),
    ('O17 cinta, escalera mecánica', r"escalera mec"),
    ('O18 Reina Roja de Carroll', r"Carroll|correr para quedarse"),
    ('O19 progreso neto que compra cada unidad de esfuerzo', r"compra cada|cada unidad (?:extra )?de esfuerzo"),
    ('O20 libres / de cinta / cautivos', r"cautiv"),
    ('O21 libertad negativa: el esfuerzo se vuelve en contra', r"se vuelve en contra"),
    ('O22 no se siente, se mide', r"no se siente"),
    ('O23 a esfuerzo constante sólo se ve el valor, no la pendiente', r"esfuerzo constante"),
    ('O24 ilusión de Zenón: sentirse atrapado siendo libre', r"atrapad[oa] siendo libre|Sentirse atrapado"),
    ('O25 test de dos niveles', r"dos niveles"),
    ('O26 excitación persistente', r"persistente"),
    ('O27 test secuencial de Wald', r"Wald"),
    ('O28 dejar de empujar y cambiar el juego', r"cambiar el juego"),
    ('O29 conocerse cuesta: control dual', r"control dual"),
    ('O30 barrera dinámica', r"barrera (?:es )?din[aá]mica|barrera sin muro"),
    ('O31 socialización / liderazgo', r"socializaci[oó]n"),
    ('O32 ciclo de Lewin (descongelar, mover, recongelar)', r"recongel"),
    ('O33 local y relativa', r"local y relativa|relativa a una meta"),
    ('O34 sin carga moral', r"carga moral"),
    ('O35 no toda situación humana es una brecha escalar', r"situaci[oó]n humana"),
    ('O36 línea de cierre', r"esfuerzo no es cancelado"),
    ('O37 saberlo exige perturbarse y mirar la respuesta', r"perturbarse y mirar"),
    ('O38 el león y el hombre (Besicovitch)', r"Besicovitch|le[oó]n y el hombre"),
    ('O39 carreras armamentistas, telaraña, Reina Roja biológica', r"Richardson"),
    # S1–S3 matched other text until 2026-11-25: «sus 96 cabezas» of LifeGPT, «diferenciación
    # automática», «enmascarado de tokens». The patterns now need the origin's own phrase.
    ('S1 varias cabezas = sistemas de tensión coexistentes', r"sistemas? de tensi[oó]n"),
    ('S2 capas = diferenciación del espacio vital', r"diferenciaci[oó]n (?:progresiva )?del espacio vital"),
    ('S3 máscaras de atención = barreras', r"\bm[aá]scara"),
    ('S4 equilibrio = cuasi-equilibrio estacionario de Lewin', r"cuasi.?equilibrio"),
    ('S5 copia lenta (teacher EMA) = identidad', r"copia lenta"),
    ('T1 vida como secuencia entre nacimiento y muerte', r"nacimiento"),
    ('T2 no ganar sino seguir jugando', r"seguir jugando"),
    ('T3 tablero = entorno, patrón = persona', r"\*\*tablero\*\*\s+es el entorno|tablero es el entorno"),
    ('T4 dos niveles: instantáneo y dinámico', r"instant[aá]ne"),
    ('N1 ¿puede cambiar el mundo? / ¿seguir siendo uno mismo?', r"cambiar el mundo"),
    ('N2 individuo ↔ estructura (vector / matriz)', r"individuo"),
    ('N3 agencia ↔ estructura', r"agencia"),
    # The 07-03 synthesis (`git show ae06e4f:manuscript/paper.md`), read whole on 2026-11-25.
    ('Y1 el entorno juega su propio juego: por eso la meta se mueve', r"juega su propio juego"),
    ('Y2 el entorno como el inconsciente, que también quiere y responde', r"inconscien"),
    ('Y3 la irreducibilidad es la no-introspección', r"exige correrlo|irreducibilidad"),
    ('Y4 insight del lado de S, tipping point del lado de C', r"tipping|insight"),
    ('Y5 la entropía no es la complejidad', r"entrop[ií]a no es"),
    ('Y6 el cañón de gliders posterga el fin: juego infinito', r"cañón de \*gliders\* (?:es la imagen de seguir jugando|posterga)"),
]
# Text that a loose pattern once matched instead of the idea. Each pattern must miss its decoys.
ORIGIN_IDEAS_DECOYS = {
    "S1 varias cabezas = sistemas de tensión coexistentes": ["alguna de sus 96 cabezas"],
    "S2 capas = diferenciación del espacio vital": ["jacobianos por diferenciación automática"],
    "S3 máscaras de atención = barreras": ["preentrenado con enmascarado de tokens"],
}
# Removed on purpose, with the commit that did it.
ORIGIN_IDEAS_REMOVED = {
    "O11 viaje con recurso agotable, consumo en U, v*": "f6d1951, 2026-07-05: reconstrucción desde primeros "
    "principios; era otro problema, y su lección (el óptimo no se calcula, se sondea) vive en «se mide»",
    "S1 varias cabezas = sistemas de tensión coexistentes": "nunca en el paper (2026-11-25, octava pasada): "
    "la Definición 1 es una cabeza, y varias cabezas no son objeto del marco",
    "S2 capas = diferenciación del espacio vital": "nunca en el paper (2026-11-25, octava pasada): el campo "
    "tiene una capa, y la profundidad no se modela",
    "Y4 insight del lado de S, tipping point del lado de C": "2026-11-25, octava pasada: los cruces del paper "
    "($R_0=1$, transcrítico) son continuos; ningún resultado modela un salto por percolación",
}


def origin_ideas_missing(paper: str) -> list[str]:
    """Ideas of the origin with no match in the paper and no recorded reason for leaving it."""
    return [n for n, p in ORIGIN_IDEAS if n not in ORIGIN_IDEAS_REMOVED and not re.search(p, paper)]


def layer_noise(text: str) -> dict[str, float]:
    """Words per sentence and % over 40 words in any text (tables and quoted statements left out).

    `prose_noise` measured only the body (2026-11-12). On 2026-11-13 the appendices, 80 % of the paper,
    still averaged 40.6 words per sentence with 425 sentences over 40, unseen by any ceiling.
    """
    text = re.sub(r"<!--.*?-->", "", text, flags=re.S)
    text = re.sub(r"\$\$.*?\$\$", " F ", text, flags=re.S)
    text = re.sub(r"(?m)^\[[0-9a-fv:]+\]:.*$", "", text)
    prose = "\n".join(line for line in text.splitlines() if not line.lstrip().startswith(("|", ">")))
    # paragraph by paragraph, so a heading, a list item or a caption is never glued to the next sentence,
    # and a sentence may start with «, $ or a digit (the volumes' reader found 28 false long sentences)
    sentences = []
    for block in re.split(r"\n\s*\n|\n(?=\s*(?:[-*] |\d+\. |#))", prose):
        block = block.strip()
        if not block or block.startswith("#") or block.startswith("---"):
            continue
        flat = re.sub(r"\s+", " ", re.sub(r"^(?:[-*]|\d+\.)\s+", "", block))
        for x in re.split(r"(?<=[.!?:])\s+(?=[A-ZÁÉÍÓÚ¿*«$\d(])", flat):
            if len(x.split()) > 3:
                sentences.append(len(x.split()))
    if not sentences:
        return {"frase_media": 0.0, "frases_largas_pct": 0.0}
    return {
        "frase_media": round(sum(sentences) / len(sentences), 1),
        "frases_largas_pct": round(100 * sum(x > 40 for x in sentences) / len(sentences), 1),
    }


def appendix_noise(paper: str) -> dict[str, float]:
    return layer_noise(paper[paper.index("\n## Apéndice A.") : paper.index("## Referencias")])


def series_noise() -> dict[str, float]:
    return layer_noise("\n\n".join(p.read_text(encoding="utf-8") for p in VOLUMES))


def measure() -> dict[str, Any]:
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
        "ruido": prose_noise(paper),
        "ruido_apendices": appendix_noise(paper),
        "ruido_serie": series_noise(),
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
    print("\nRuido de la prosa del cuerpo (07-02: 23,4 / 7,9 / 3,9 / 1,1 / 156):")
    for k, v in m["ruido"].items():
        print(f"  {k:20} {v:6}")
    if m["sin_clase"]:
        print(
            "\nSecciones sin clase (clasificarlas en SECTION_CLASS):", *m["sin_clase"], sep="\n  "
        )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
