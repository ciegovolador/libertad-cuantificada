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
    (sin --check, también escribe en paper.md el ancla de toda sección que no la tenga)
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
    # [A-Z], not the [A-M] of when the paper ended at M: a subsection of Apéndice N or O
    # would otherwise be silently left out of the registry.
    r"^(?:### ([A-Z])\.([0-9]+)\s+(.*?)$|\*\*([A-Z])\.([0-9]+)\s*\(([\s\S]*?)\)\.?\*\*)",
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


HEADING = re.compile(
    r"(?:^<!-- id: ([0-9a-f-]{36}) -->\n)?"
    r"^(##|###) (?:([0-9]+(?:\.[0-9]+)?)\.? |Apéndice ([A-Z])\. )(.*)$",
    re.M)


def parse_headings(paper_text):
    """Secciones del cuerpo (`## 4.`, `### 4.6`) y apéndices enteros (`## Apéndice F.`).

    Mismo problema que las subsecciones, en las páginas generadas: la portada citaba
    «Ap. I» por el apéndice de autómatas (que es F) y «§5.4» (que no existe), porque un
    número escrito a mano no se entera de una renumeración. Con ID, la página cita
    `[[ref:<uuid>]]` y el número se resuelve al construir.
    """
    out = []
    for m in HEADING.finditer(paper_text):
        anchored, num, letter = m.group(1), m.group(3), m.group(4)
        display = f"§{num}" if num else f"Apéndice {letter}"
        out.append({
            "id": anchored or str(uuid.uuid4()),
            "kind": "sección" if num else "apéndice",
            "display": display,
            "number": num or letter,
            "title": re.sub(r"\s+", " ", m.group(5)).strip(),
        })
    return out


def insert_heading_anchors(paper_text, headings):
    """Escribe el ancla de cada sección que todavía no la tiene (idempotente).

    Antes había que correr el builder, copiar el UUID del JSON y pegarlo a mano encima del
    encabezado; un ancla inventada o mal copiada quedaba huérfana. Acá lo hace el builder.
    """
    ids = iter(h["id"] for h in headings)

    def sub(m):
        uid = next(ids)
        return m.group(0) if m.group(1) else f"<!-- id: {uid} -->\n{m.group(0)}"

    return HEADING.sub(sub, paper_text)


def insert_section_anchors(paper_text, sections):
    """Escribe el ancla de cada subsección de apéndice que todavía no la tiene (idempotente).

    2026-11-07: al mover §6.4 al Apéndice O nació «### O.2», y el builder le daba un uuid nuevo en
    cada corrida sin escribirlo, la misma falla que los resultados tenían hasta la ronda 3 del
    comité: los encabezados del cuerpo ya escribían su ancla, las subsecciones no.
    """
    ids = iter(x["id"] for x in sections)

    def sub(m):
        uid = next(ids)
        return m.group(0) if m.group(1) else f"<!-- id: {uid} -->\n{m.group(0)}"

    return SECTION.sub(sub, paper_text)


# Apéndices whose top-level numbered items are cited from outside the paper. Apéndice N is
# the list of open problems "en orden de importancia": reordering it is expected, and
# NUCLEO.md's "§5 ítem 9" pointers already broke once when the list moved out of §5.
# The anchor goes right after the list marker ("9. <!-- id: … -->**…"): rendered with the
# site's python-markdown extensions, the appendix is byte-identical once comments are
# removed, and the list structure is unchanged (verified 2026-10-15).
ITEM_APPENDICES = ("N",)
ITEM = re.compile(r"^(\d+)\. (?:<!-- id: ([0-9a-f-]{36}) -->)?\*\*([\s\S]*?)\*\*", re.M)


def _appendix_span(paper_text, letter):
    m = re.search(rf"^## Apéndice {letter}\. .*$", paper_text, re.M)
    if not m:
        return None
    nxt = re.search(r"^## ", paper_text[m.end():], re.M)
    return m.end(), (m.end() + nxt.start()) if nxt else len(paper_text)


def parse_items(paper_text):
    """Ítems numerados de los apéndices en ITEM_APPENDICES («Apéndice N, ítem 9»)."""
    out = []
    for letter in ITEM_APPENDICES:
        span = _appendix_span(paper_text, letter)
        if not span:
            continue
        for m in ITEM.finditer(paper_text, *span):
            out.append({
                "id": m.group(2) or str(uuid.uuid4()),
                "kind": "ítem",
                "display": f"Apéndice {letter}, ítem {m.group(1)}",
                "number": m.group(1),
                "title": re.sub(r"\s+", " ", m.group(3)).strip(),
                "_anchored": bool(m.group(2)),
                "_start": m.start(),
            })
    return out


def insert_item_anchors(paper_text, items):
    """Escribe el ancla de cada ítem que no la tiene, de atrás hacia adelante (idempotente)."""
    for it in sorted(items, key=lambda i: -i["_start"]):
        if it["_anchored"]:
            continue
        pos = it["_start"] + len(it["number"]) + 2  # after "9. "
        paper_text = paper_text[:pos] + f"<!-- id: {it['id']} -->" + paper_text[pos:]
    return paper_text


def insert_result_anchors(paper_text, entries):
    """Escribe el ancla de cada resultado numerado que todavía no la tiene (idempotente).

    2026-11-07 (comité, ronda 3): las secciones y los ítems del Apéndice N recibían su ancla, los
    resultados no. Un resultado nuevo sin ancla tomaba un uuid nuevo en cada corrida, y una cita a su
    id desde un volumen se rompía en la siguiente sin aviso. El ancla va en la línea anterior a la
    declaración, como las existentes.
    """
    ids = iter(e["id"] for e in entries)

    def sub(m):
        uid = next(ids)
        if m.group(1):
            return m.group(0)
        start = m.group(0)
        return f"<!-- id: {uid} -->\n{start}"

    return DECL.sub(sub, paper_text)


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
    # One read: the anchors are matched to headings by position, so parsing and writing must
    # see the same text (a concurrent edit between two reads would misattach ids).
    paper_text = PAPER.read_text(encoding="utf-8")
    entries = dedupe(parse(paper_text))
    unanchored = [e for e, m in zip(entries, DECL.finditer(paper_text), strict=True) if not m.group(1)]
    if unanchored:
        if "--check" in sys.argv:
            print("resultados sin ancla en paper.md: " + ", ".join(e["display"] for e in unanchored)
                  + " — correr analysis/build_result_registry.py (sin --check) para escribirlas")
            return 1
        # keep the id the registry already gave this result, so a citation made in between survives
        previous = {}
        if REGISTRY.exists():
            previous = {r["display"]: r["id"] for r in json.loads(REGISTRY.read_text(encoding="utf-8"))["results"]}
        anchored_ids = {e["id"] for e in entries if e not in unanchored}
        for e in unanchored:
            old = previous.get(e["display"])
            if old and old not in anchored_ids:
                e["id"] = old
        paper_text = insert_result_anchors(paper_text, entries)
        PAPER.write_text(paper_text, encoding="utf-8")
        print("anclas escritas en paper.md: " + ", ".join(e["display"] for e in unanchored))
    coq = coq_files_by_display()
    for e in entries:
        e["coq"] = coq.get(e["display"], [])
    sections = parse_sections(paper_text)
    unanchored_sections = [x for x, m in zip(sections, SECTION.finditer(paper_text), strict=True) if not m.group(1)]
    if unanchored_sections:
        if "--check" in sys.argv:
            print("subsecciones sin ancla en paper.md: " + ", ".join(x["display"] for x in unanchored_sections)
                  + " — correr analysis/build_result_registry.py (sin --check) para escribirlas")
            return 1
        previous = {}
        if REGISTRY.exists():
            previous = {x["display"]: x["id"] for x in json.loads(REGISTRY.read_text(encoding="utf-8"))["sections"]}
        anchored_ids = {x["id"] for x in sections if x not in unanchored_sections}
        for x in unanchored_sections:
            old = previous.get(x["display"])
            if old and old not in anchored_ids:
                x["id"] = old
        paper_text = insert_section_anchors(paper_text, sections)
        PAPER.write_text(paper_text, encoding="utf-8")
        print("anclas escritas en paper.md: " + ", ".join(x["display"] for x in unanchored_sections))
    headings = parse_headings(paper_text)
    missing = [h["display"] for h, m in zip(headings, HEADING.finditer(paper_text), strict=True) if not m.group(1)]
    if missing:
        if "--check" in sys.argv:
            print("secciones sin ancla en paper.md: " + ", ".join(missing)
                  + " — correr analysis/build_result_registry.py (sin --check) para escribirlas")
            return 1
        # A heading without an anchor would get a fresh uuid on every run that exists nowhere
        # in the paper; the builder writes the anchor instead of leaving it to be pasted by hand.
        paper_text = insert_heading_anchors(paper_text, headings)
        PAPER.write_text(paper_text, encoding="utf-8")
        print("anclas escritas en paper.md: " + ", ".join(missing))
    items = parse_items(paper_text)
    missing_items = [i["display"] for i in items if not i["_anchored"]]
    if missing_items:
        if "--check" in sys.argv:
            print("ítems sin ancla en paper.md: " + ", ".join(missing_items)
                  + " — correr analysis/build_result_registry.py (sin --check) para escribirlas")
            return 1
        PAPER.write_text(insert_item_anchors(paper_text, items), encoding="utf-8")
        print("anclas escritas en paper.md: " + ", ".join(missing_items))
    items = [{k: v for k, v in i.items() if not k.startswith("_")} for i in items]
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
        "headings_count": len(headings),
        "headings": headings,
        "items_count": len(items),
        "items": items,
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
    # NUCLEO.md cita por ID con la etiqueta en caché: una renumeración se propaga acá mismo,
    # en vez de depender de que alguien se acuerde de correr analysis/doc_refs.py.
    sys.path.insert(0, str(ROOT / "analysis"))
    import doc_refs
    failed = False
    for path in doc_refs.DOCS:
        old, new, stale, errors = doc_refs.sync_file(path)
        if new != old:
            path.write_text(new, encoding="utf-8")
            print(f"{path.name}: {stale} etiquetas actualizadas")
        for e in errors:
            print(f"{path.name}: {e}")
        failed |= bool(errors)
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
