#!/usr/bin/env python3
"""Genera sources/INDEX.md y reviews/INDEX.md: una línea por archivo, con su título.

sources/ tiene más de 160 notas y reviews/ unas 60 revisiones, y ninguno tenía índice: un
lector nuevo veía nombres de archivo con fecha y nada más (auditoría de accesibilidad,
2026-10-13). Un índice escrito a mano sería una segunda copia que se pudre (STYLE_GUIDE
§XVIII), así que éste se **genera**: el título sale del campo `title:` de la cabecera o, si
no hay, del primer encabezado `#`. Los archivos no se tocan ni se renombran —las revisiones
son registro histórico—.

Uso:
    python3 analysis/build_doc_indexes.py           # escribe los dos índices
    python3 analysis/build_doc_indexes.py --check   # falla si alguno está desactualizado
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

# (carpeta, encabezado del índice, criterio de grupo por nombre de archivo)
LOG_PREFIXES = ("accion-", "action-plan", "plan-", "SNAPSHOT", "estado-", "sesion-", "handoff")


def title_of(path: Path) -> str:
    text = path.read_text(encoding="utf-8", errors="replace")
    head = text[:2000]
    # The header is the leading block of `key: value` lines (with or without `---` fences);
    # `title:` further down -- in a code block, say -- is not the note's title.
    header = re.match(r"(?:---\n)?((?:[\w/]+:.*\n(?:[ \t]+.*\n)*)+)", head)
    m = re.search(r"^title:\s*(.*(?:\n[ \t]+.+)*)", header.group(1), re.M) if header else None
    if m:
        value = " ".join(m.group(1).split())
        value = re.sub(r"^[>|][-+]?\s*", "", value)  # YAML folded/literal block marker
        return value.strip().strip('"').strip("'") or "(sin título)"
    m = re.search(r"^#+\s+(.+)$", text, re.M)
    return m.group(1).strip() if m else "(sin título)"


def _line(path: Path, base: Path) -> str:
    title = title_of(path).replace("|", "\\|")
    if len(title) > 160:
        title = title[:157].rstrip() + "…"
    return f"- [`{path.relative_to(base)}`]({path.relative_to(base)}) — {title}"


def sources_index() -> str:
    base = ROOT / "sources"
    notes, logs = [], []
    for p in sorted(base.glob("*.md")):
        if p.name in ("INDEX.md", "README.md"):
            continue
        (logs if p.name.startswith(LOG_PREFIXES) else notes).append(_line(p, base))
    retracted = [_line(p, base) for p in sorted((base / "retracted-findings").glob("*.md"))]
    return "\n".join([
        "# Índice de `sources/`",
        "",
        "Generado por `analysis/build_doc_indexes.py`; no editar a mano. Las convenciones de la",
        "carpeta están en `README.md`. El paper (`manuscript/paper.md`) es la fuente de verdad:",
        "estas son las notas de trabajo que lo sostienen.",
        "",
        "Para orientarse antes de abrir una nota: `NUCLEO.md` (en la raíz) tiene una entrada por",
        "concepto y dice en qué nota vive cada uno, y `MAPA_CONCEPTUAL.md` muestra cómo se",
        "relacionan. La tabla `coq-verification-table.md`, más abajo, dice qué está verificado.",
        "",
        f"## Notas ({len(notes)})",
        "",
        *notes,
        "",
        f"## Planes de acción, estados y registros de sesión ({len(logs)})",
        "",
        *logs,
        "",
        f"## Hallazgos retractados ({len(retracted)})",
        "",
        *retracted,
        "",
    ])


def reviews_index() -> str:
    base = ROOT / "reviews"
    top = [_line(p, base) for p in sorted(base.glob("*.md")) if p.name != "INDEX.md"]
    out = [
        "# Índice de `reviews/`",
        "",
        "Generado por `analysis/build_doc_indexes.py`; no editar a mano. Cada revisión es un",
        "**registro histórico**: dice lo que se encontró en su fecha, con la numeración del paper",
        "de ese momento, y no se reescribe. Para el estado actual, el paper y su Apéndice O.",
        "",
        f"## Revisiones y auditorías ({len(top)})",
        "",
        *top,
        "",
    ]
    for sub in sorted(d for d in base.iterdir() if d.is_dir()):
        files = [_line(p, base) for p in sorted(sub.glob("*.md"))]
        if files:
            out += [f"## `{sub.name}/` ({len(files)})", "", *files, ""]
    # Three early reviews live next to the paper they reviewed; they are records too, and
    # without this section nothing pointed at them.
    early = sorted((ROOT / "manuscript").glob("review-*.md"))
    if early:
        lines = [f"- [`manuscript/{p.name}`](../manuscript/{p.name}) — "
                 + title_of(p).replace("|", "\\|") for p in early]
        out += [f"## También en `manuscript/` ({len(early)})", "", *lines, ""]
    return "\n".join(out)


TARGETS = {
    ROOT / "sources" / "INDEX.md": sources_index,
    ROOT / "reviews" / "INDEX.md": reviews_index,
}


def main() -> int:
    stale = []
    for path, build in TARGETS.items():
        text = build()
        if "--check" in sys.argv:
            if not path.exists() or path.read_text(encoding="utf-8") != text:
                stale.append(str(path.relative_to(ROOT)))
        else:
            path.write_text(text, encoding="utf-8")
            print(f"escrito {path.relative_to(ROOT)}")
    if stale:
        print("índices desactualizados (correr analysis/build_doc_indexes.py): " + ", ".join(stale))
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
