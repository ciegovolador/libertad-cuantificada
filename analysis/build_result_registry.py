#!/usr/bin/env python3
"""Genera/valida el registro de identificadores estables de resultados.

Problema que resuelve: hoy "Proposición 21" hace cuatro trabajos a la vez —etiqueta de
presentación, ancla interna de paper.md, clave de cita en sources/, y nombre de archivo
Coq—. Al estar conflacionados, no se puede renumerar por legibilidad sin romper todo lo
demás. Este registro separa el **ID estable** (slug derivado del contenido, nunca cambia)
de la **etiqueta de display** (el número, mutable).

El slug se deriva del título que el propio resultado ya lleva, así que no hay que
inventar nombres: "Proposición 21 (el kernel ... es el operador de ruido de Boole; ...)"
-> prop-el-kernel-de-la-proposicion-16-sobre-claves-de-cubo-es-el-operador-de-ruido

Uso:
    python3 analysis/build_result_registry.py            # escribe el registro
    python3 analysis/build_result_registry.py --check    # falla si está desactualizado
"""
import json, re, sys, unicodedata
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PAPER = ROOT / "manuscript" / "paper.md"
REGISTRY = ROOT / "manuscript" / "result-ids.json"

KINDS = {"Definición": "def", "Proposición": "prop", "Teorema": "teo",
         "Lema": "lema", "Corolario": "cor", "Observación": "obs"}

# Overrides curados. Un slug se deriva del título, pero tres títulos citan OTRO
# resultado por número ("...de la Observación 7...", "...de la Proposición 16..."). Dejar
# ese número dentro del ID estable reintroduce justo el acoplamiento que el registro
# existe para romper: si ese otro resultado se renumera, el ID queda engañoso. Se fijan a
# mano, por contenido.
OVERRIDES = {
    "Observación 8":  "obs-inestabilidad-abierta-no-punto-aislado",
    "Observación 11": "obs-rama-saciada-cierra-h1-un-jugador",
    "Proposición 21": "prop-kernel-cubo-es-operador-ruido-boole",
}

DECL = re.compile(
    r"^> \*\*(Definición|Proposición|Teorema|Lema|Corolario|Observación) "
    r"([0-9]+[a-z]*)\s*(?:\(([^)]*)\))?", re.M)


def slugify(text, maxlen=60):
    text = unicodedata.normalize("NFKD", text)
    text = "".join(c for c in text if not unicodedata.combining(c))
    text = re.sub(r"\$[^$]*\$", " ", text)          # drop inline math
    text = re.sub(r"[^A-Za-z0-9]+", "-", text).strip("-").lower()
    return text[:maxlen].rstrip("-")


def parse(paper_text):
    out = []
    for m in DECL.finditer(paper_text):
        kind, num, title = m.group(1), m.group(2), (m.group(3) or "").strip()
        prefix = KINDS[kind]
        display = f"{kind} {num}"
        if display in OVERRIDES:
            slug = OVERRIDES[display]
        else:
            slug = f"{prefix}-{slugify(title)}" if title else f"{prefix}-{num}"
        out.append({
            "id": slug,
            "kind": kind,
            "display": display,
            "number": num,
            "title": title,
        })
    return out


def dedupe(entries):
    seen, fixed = {}, []
    for e in entries:
        base = e["id"]
        if base in seen:
            seen[base] += 1
            e["id"] = f"{base}-{seen[base]}"
        else:
            seen[base] = 1
        fixed.append(e)
    return fixed


def main():
    entries = dedupe(parse(PAPER.read_text(encoding="utf-8")))
    payload = {
        "_comment": ("ID estable por resultado. 'id' NUNCA cambia; 'display'/'number' sí. "
                     "Citar por 'id' desde sources/, coq/ y herramientas; el número es "
                     "sólo presentación. Regenerar: analysis/build_result_registry.py"),
        "count": len(entries),
        "results": entries,
    }
    text = json.dumps(payload, ensure_ascii=False, indent=2) + "\n"
    if "--check" in sys.argv:
        if not REGISTRY.exists() or REGISTRY.read_text(encoding="utf-8") != text:
            print("result-ids.json desactualizado: correr analysis/build_result_registry.py")
            return 1
        print(f"registro al día: {len(entries)} resultados")
        return 0
    REGISTRY.write_text(text, encoding="utf-8")
    print(f"escrito {REGISTRY.relative_to(ROOT)}: {len(entries)} resultados")
    return 0


if __name__ == "__main__":
    sys.exit(main())
