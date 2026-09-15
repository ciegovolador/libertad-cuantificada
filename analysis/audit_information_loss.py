#!/usr/bin/env python3
"""¿Una reestructuración perdió información? Comparación por unidad de sentido.

POR QUÉ EXISTE (2026-09-06). El método obvio —`git diff` línea por línea— **no mide
pérdida de información**. Mover texto lo reflowea, así que casi toda línea cambia y la
lista de borrados es mayormente ruido: al disolver §6.3 de `manuscript/paper.md` y
reescribir el resumen, el chequeo por líneas marcó **95** de 200 borrados como "no
sobrevive", y casi todos eran artefactos de reflujo. El chequeo por frases sobre las mismas
2.512 unidades dio 51 candidatos, y la revisión a mano los redujo a **una** pérdida real.

EL MÉTODO:

  1. Partir el texto VIEJO en frases (no en líneas).
  2. Normalizar el texto NUEVO entero a un solo flujo de palabras.
  3. Para cada frase vieja, ¿aparece alguna ventana de N palabras suyas en el flujo nuevo?
     Si ninguna aparece, es CANDIDATA a pérdida.
  4. Revisar los candidatos a mano y clasificarlos.

El paso 4 no se automatiza y no debería: la herramienta acota el trabajo de 2.512 a ~50,
el criterio lo pone una persona. Las categorías que la práctica encontró útiles:

  * reformulado           -- el contenido está, con otras palabras
  * duplicado             -- estaba dos veces, ahora una
  * redundante            -- el destino que lo describía ya lo decía, y mejor
  * PÉRDIDA REAL          -- no está en ningún lado; hay que reubicarlo
  * afirmación falsa      -- se fue con la poda, y era un error (ganancia, no pérdida)

La cuarta categoría suele ser una afirmación de DEPENDENCIA escondida entre
justificaciones de orden ("X va antes que Y porque si cae se lleva puesto a Y"). Va al
sitio dependiente, nunca de vuelta al índice. Ver STYLE_GUIDE §XVIII.

USO:
    python analysis/audit_information_loss.py manuscript/paper.md
    python analysis/audit_information_loss.py manuscript/paper.md --rev HEAD~3
    python analysis/audit_information_loss.py nuevo.md --old viejo.md
"""

import argparse
import re
import subprocess
import sys
from pathlib import Path

# Ventana por defecto. Más corta da falsos negativos (una frase corta reaparece por
# casualidad); más larga da falsos positivos (una frase editada levemente no matchea
# ninguna ventana). 8 fue el valor que separó señal de ruido en el caso que originó esto.
WINDOW = 8
MIN_WORDS = 8


def normalize(text: str) -> str:
    return re.sub(r"\s+", " ", text)


def sentences(text: str) -> list[str]:
    """Frases, no líneas: la unidad que sobrevive a un reflujo."""
    # NB: normalize() has already collapsed newlines, so splitting on blank
    # lines here would be dead code -- sentences are the unit, by design.
    units = re.split(r"(?<=[.;:])\s+", normalize(text))
    return [u.strip() for u in units if len(u.split()) >= MIN_WORDS]


def survives(unit: str, haystack: str, window: int) -> bool:
    words = unit.split()
    # Clamp: with --window larger than the unit, `range(len - window + 1)` is
    # empty and EVERY short unit reports as lost, unconditionally. Safe only
    # while MIN_WORDS == WINDOW, which a --window override breaks.
    width = min(window, len(words))
    return any(
        " ".join(words[i : i + width]) in haystack for i in range(len(words) - width + 1)
    )


def old_text(path: Path, rev: str, old_file: Path | None) -> str:
    if old_file:
        return old_file.read_text(encoding="utf-8")
    result = subprocess.run(
        ["git", "show", f"{rev}:{path}"], capture_output=True, text=True
    )
    if result.returncode != 0:
        sys.exit(f"no se pudo leer {rev}:{path}\n{result.stderr.strip()}")
    return result.stdout


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("path", type=Path, help="archivo en su estado NUEVO")
    ap.add_argument("--rev", default="HEAD", help="revisión con el estado VIEJO (def: HEAD)")
    ap.add_argument("--old", type=Path, help="archivo viejo explícito, en vez de una revisión")
    ap.add_argument("--window", type=int, default=WINDOW, help=f"palabras (def: {WINDOW})")
    ap.add_argument("--chars", type=int, default=200, help="recorte al imprimir")
    args = ap.parse_args()

    new = normalize(args.path.read_text(encoding="utf-8"))
    units = sentences(old_text(args.path, args.rev, args.old))
    gone = [u for u in units if not survives(u, new, args.window)]

    origen = args.old if args.old else f"{args.rev}:{args.path}"
    print(f"viejo: {origen}")
    print(f"nuevo: {args.path}")
    print(f"unidades de sentido en el texto viejo: {len(units)}")
    print(f"sin rastro en el texto nuevo:          {len(gone)}\n")

    for u in gone:
        print(f"  • {u[: args.chars]}")

    if gone:
        print(
            f"\nEstos {len(gone)} son CANDIDATOS, no pérdidas. Clasificar a mano:\n"
            "  reformulado / duplicado / redundante con el destino / PÉRDIDA REAL /\n"
            "  afirmación falsa que se fue con la poda.\n"
            "Sólo 'PÉRDIDA REAL' exige acción; 'afirmación falsa' es ganancia.\n"
            "Una pérdida real suele ser una DEPENDENCIA escondida entre razones de orden:\n"
            "va al sitio dependiente, no de vuelta al índice (STYLE_GUIDE §XVIII)."
        )
    # Salida 0 siempre: esto informa, no juzga. Convertirlo en guarda de CI exigiría
    # decidir automáticamente la categoría, que es justo lo que no se automatiza.
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
