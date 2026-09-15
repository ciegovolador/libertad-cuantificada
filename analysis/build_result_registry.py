#!/usr/bin/env python3
"""Genera/valida el registro de identificadores estables de resultados.

Problema que resuelve: hoy "Proposición 21" hace cuatro trabajos a la vez —etiqueta de
presentación, ancla interna de paper.md, clave de cita en sources/, y nombre de archivo
Coq—. Al estar conflacionados, no se puede renumerar por legibilidad sin romper todo lo
demás. Este registro separa el **ID estable** (slug derivado del contenido, nunca cambia)
de la **etiqueta de display** (el número, mutable).

El ID es un **UUID opaco**, anclado en `paper.md` como comentario HTML inmediatamente
antes de cada enunciado:

    <!-- id: 681b8a02-2594-4f0e-8d5b-c8ba59ca020c -->
    > **Corolario 6 (...).** ...

Opaco a propósito: un slug derivado del título cambia cuando el título cambia —probado:
editar sólo el título de Corolario 6 mutaba su ID—, así que no era estable. Un UUID no
puede envejecer porque no dice nada.

Invisible a propósito: el paper se imprime. Pandoc descarta el comentario al generar
typst/PDF (verificado), así que el ancla no llega a la página.

El generador **lee** las anclas; sólo acuña un UUID nuevo para un resultado que no tenga.
Nunca reasigna uno existente.

Uso:
    python3 analysis/build_result_registry.py            # escribe el registro
    python3 analysis/build_result_registry.py --check    # falla si está desactualizado
"""
import json, re, sys, uuid
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PAPER = ROOT / "manuscript" / "paper.md"
REGISTRY = ROOT / "manuscript" / "result-ids.json"
COQ_TABLE = ROOT / "sources" / "coq-verification-table.md"

# El ancla puede ir precedida por los mismos ">" del blockquote que contiene al
# enunciado (hay uno anidado: Observación 1 vive en "> > **").
ANCHOR = r"(?:^(?:>\s*)*<!-- id: ([0-9a-f-]{36}) -->\n)?"
DECL = re.compile(
    ANCHOR +
    r"^(?:>\s*)+\*\*(Definición|Proposición|Teorema|Lema|Corolario|Observación) "
    r"([0-9]+[a-z]*)\s*(?:\(([^)]*)\))?", re.M)



# "Obs." es la forma abreviada que la tabla usa en algunas filas ("Definiciones 1–4,
# Obs. 1, 9"); sin ella esos resultados quedaban sin respaldo Coq en el registro.
RESULT_REF = re.compile(
    r"(Definición|Definiciones|Proposición|Proposiciones|Teorema|Lema|Lemas|"
    r"Corolario|Corolarios|Observación|Observaciones|Obs\.)\s+([0-9]+[a-z]*(?:\s*[–-]\s*[0-9]+)?"
    r"(?:\s*,\s*[0-9]+[a-z]*)*)")

SINGULAR = {"Definiciones": "Definición", "Proposiciones": "Proposición",
            "Obs.": "Observación",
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
        if not files and cells[2].strip() not in {"—", "-", "–", ""}:
            # Sólo se cae a las columnas siguientes cuando la columna Coq está VACÍA
            # (fila con layout | Resultado | Estado | Nota-con-archivos |). Un "—"
            # explícito significa "sin respaldo Coq" y no debe recoger los archivos que
            # la nota mencione de pasada (p. ej. como trabajo futuro alcanzable).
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


SECTION = re.compile(
    r"(?:^(?:>\s*)*<!-- id: ([0-9a-f-]{36}) -->\n)?"
    r"^(?:### ([A-M])\.([0-9]+)\s+(.*?)$|\*\*([A-M])\.([0-9]+)\s*\(([\s\S]*?)\)\.?\*\*)",
    re.M)


def parse_sections(paper_text):
    """Subsecciones de apéndice (### K.4 ... y las entradas en negrita de Apéndice H).

    Mismo problema que los resultados: `K.3` tiene 114 citas externas y `H.9` 102, así
    que el número no se puede tocar sin romperlas. Con UUID el número vuelve a ser sólo
    presentación.
    """
    out = []
    for m in SECTION.finditer(paper_text):
        anchored = m.group(1)
        letter = m.group(2) or m.group(5)
        num = m.group(3) or m.group(6)
        title = (m.group(4) or m.group(7) or "").strip()
        out.append({
            "id": anchored or str(uuid.uuid4()),
            "kind": "subsección",
            "display": f"{letter}.{num}",
            "number": f"{letter}.{num}",
            "title": re.sub(r"\s+", " ", title),
        })
    return out


def parse(paper_text):
    out = []
    for m in DECL.finditer(paper_text):
        anchored, kind, num = m.group(1), m.group(2), m.group(3)
        # El título puede continuar en la línea siguiente del blockquote; limpiar los
        # ">" de continuación y colapsar espacios para que no entren al registro.
        title = re.sub(r"\s*\n>*\s*", " ", (m.group(4) or "")).strip()
        display = f"{kind} {num}"
        out.append({
            "id": anchored or str(uuid.uuid4()),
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
    sections = parse_sections(PAPER.read_text(encoding="utf-8"))
    payload = {
        "_comment": ("ID estable por resultado. 'id' NUNCA cambia; 'display'/'number' sí. "
                     "Citar por 'id' desde sources/, coq/ y herramientas; el número es "
                     "sólo presentación. 'coq' se deriva de "
                     "sources/coq-verification-table.md. "
                     "Regenerar: analysis/build_result_registry.py"),
        "count": len(entries),
        "results": entries,
        "sections_count": len(sections),
        "sections": sections,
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
