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
COQ_TABLE = ROOT / "sources" / "coq-verification-table.md"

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



RESULT_REF = re.compile(
    r"(Definición|Definiciones|Proposición|Proposiciones|Teorema|Lema|Lemas|"
    r"Corolario|Corolarios|Observación|Observaciones)\s+([0-9]+[a-z]*(?:\s*[–-]\s*[0-9]+)?"
    r"(?:\s*,\s*[0-9]+[a-z]*)*)")

SINGULAR = {"Definiciones": "Definición", "Proposiciones": "Proposición",
            "Lemas": "Lema", "Corolarios": "Corolario",
            "Observaciones": "Observación"}


def coq_files_by_display():
    """Mapea 'Proposición 21' -> ['Foo.v', ...] leyendo la tabla de verificación.

    La tabla es prosa curada: una fila puede nombrar varios resultados ("Definiciones
    1-4, Obs. 1, 9"). Se expanden rangos y listas para que el registro quede indexado por
    resultado individual, que es la unidad que tiene ID estable.
    """
    if not COQ_TABLE.exists():
        return {}
    out = {}
    for line in COQ_TABLE.read_text(encoding="utf-8").splitlines():
        if not line.startswith("| ") or line.startswith("|---"):
            continue
        # Split sólo en pipes NO escapados: las celdas contienen LaTeX como $\|B_A\|^2$,
        # y partir en esos `\|` desalinea las columnas (bug real: la fila de la
        # Proposición 14 quedaba con "B_A\" como columna Coq).
        cells = re.split(r"(?<!\\)\|", line)
        if len(cells) < 3:
            continue
        # Formato: | Resultado | Coq | Nota |. Sólo la columna "Coq" define el
        # respaldo del resultado; la columna "Nota" menciona otros archivos de pasada
        # (comparaciones, reutilizaciones) y atribuirlos invierte el mapeo.
        subject = cells[1]
        # Los nombres aparecen con y sin ruta (`Foo.v` y `coq/theories/Foo.v`).
        pat = r"`(?:coq/)?(?:theories/|theories_native/)?([A-Za-z0-9_]+\.v)`"
        # La tabla no es uniforme: la mayoría de las filas son
        # | Resultado | Coq | Nota |, pero algunas son | Resultado | Estado | Nota |
        # con los archivos en la nota. Se prefiere la columna 2; si ahí no hay ningún
        # `.v` (p. ej. sólo un glifo ⊢), se cae a las columnas siguientes. Preferir la
        # columna 2 es lo que evita el bug de mapeo invertido: cuando esa columna SÍ
        # tiene los archivos primarios, las menciones de paso de la nota se ignoran.
        files = sorted(set(re.findall(pat, cells[2])))
        if not files:
            files = sorted(set(re.findall(pat, "|".join(cells[3:]))))
        if not files:
            continue
        for kind, nums in RESULT_REF.findall(subject):
            kind = SINGULAR.get(kind, kind)
            for chunk in re.split(r"\s*,\s*", nums):
                rng = re.match(r"^([0-9]+)\s*[–-]\s*([0-9]+)$", chunk.strip())
                labels = ([str(i) for i in range(int(rng.group(1)), int(rng.group(2)) + 1)]
                          if rng else [chunk.strip()])
                for lab in labels:
                    if lab:
                        out.setdefault(f"{kind} {lab}", set()).update(files)
    return {k: sorted(v) for k, v in out.items()}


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
    coq = coq_files_by_display()
    for e in entries:
        e["coq"] = coq.get(e["display"], [])
    payload = {
        "_comment": ("ID estable por resultado. 'id' NUNCA cambia; 'display'/'number' sí. "
                     "Citar por 'id' desde sources/, coq/ y herramientas; el número es "
                     "sólo presentación. 'coq' se deriva de "
                     "sources/coq-verification-table.md. "
                     "Regenerar: analysis/build_result_registry.py"),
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
