# Libertad cuantificada y reglas de autómatas

Un marco que define, formaliza y **cuantifica** una noción de libertad para sistemas
dinámicos acoplados de dos jugadores — persona y entorno, cada uno con su propia
subjetividad `S` sobre sus condiciones `C`. Dos libertades medibles emergen:
**libertad-de-meta** (`1-γ`: ¿puedo cambiar el mundo?) y **libertad-de-continuación**
(el filo espectral `|λ|=1`: ¿puedo seguir siendo yo mientras lo intento?). El resultado
central es un criterio de estabilidad exacto y demostrado para el "juego lento" en que
ambos jugadores reescriben sus propias reglas con el tiempo.

Un segundo hilo, autocontenido, instancia el marco en **reglas de autómatas celulares**:
un autómata celular clásico es exactamente la atención a temperatura cero, y de ahí sale
una caracterización de qué reglas sobreviven el redondeo por temperatura —las lineales
siempre, las separables-por-coordenada-no-balanceadas nunca— vía el operador de ruido de
Boole (Apéndices E, F y L.3–L.4 del paper).

El texto completo está en `manuscript/paper.md` — todo lo demás en este repositorio
(`sources/`, `NUCLEO.md`, `MAPA_CONCEPTUAL.md`, `coq/`) es material de trabajo o
verificación que sostiene ese archivo.

## Empezar rápido

Un solo comando construye **todo** lo publicable — figuras, PDF, la versión web
interactiva, el mapa conceptual y la tabla periódica — en el orden correcto:

```bash
./analysis/build_all.sh
```

La primera corrida crea un entorno Python (`uv venv` + numpy/matplotlib/markdown),
instala las dependencias de Node (KaTeX) y descarga Chromium si hace falta (~180 MB, una
sola vez, vía Playwright); las corridas siguientes son casi instantáneas. Al terminar,
todo queda en `artifacts/`:

| Archivo | Qué es |
|---|---|
| `artifacts/paper.pdf` | El paper, listo para imprimir/leer offline. |
| `artifacts/web/index.html` | Portada: el punto de entrada único del sitio — hero, tres puertas, grilla con las siete paradas interactivas. |
| `artifacts/web/paper.html` | Versión interactiva del paper: tabla de contenidos, referencias cruzadas clicables, búsqueda, modo oscuro. |
| `artifacts/web/ac-lab.html` | Laboratorio de autómatas celulares: AC elemental 1D (256 reglas, con presets 30/90/108/110/128/150) y el Juego de la Vida de Conway — corré, pausá, dibujá a mano. |
| `artifacts/web/campo-lab.html` | Laboratorio del campo (§2): arrastrá la persona y las regiones, mirá los pesos softmax y la conducta *b* recalcularse en vivo. |
| `artifacts/web/sc-lab.html` | Laboratorio de S/C (§1–§2.2): scrollytelling de las dos libertades y el puente al autómata (regla=S, forma=C). |
| `artifacts/web/meta-lab.html` | Laboratorio de persecución (§3): la tricotomía Zenón/cinta/Reina Roja, con un botón "Sondear" que estima γ como en la Proposición 2. |
| `artifacts/web/continuacion-lab.html` | Laboratorio de continuación (§4.1–4.4): iteración vectorial bajo una matriz E editable, y el eje γ con signo del Corolario 1. |
| `artifacts/web/reglas-lab.html` | Laboratorio del juego lento (§4.5): el resultado central del paper en forma cerrada — plano de fases θ, el umbral exacto c₀−a₀=2, Reina Roja de reglas. |
| `artifacts/web/ac-blando-lab.html` | Laboratorio del AC blando (Apéndice I): el mismo AC elemental, ahora a temperatura T, mostrando el descongelamiento hacia la regla dura. |
| `artifacts/web/coq/` | Coq real, compilado a WASM, corriendo en el navegador: elegís una demostración del paper y la evaluás paso a paso, viendo cambiar el estado de la prueba. Necesita servirse por http — ver abajo. |
| `artifacts/mapa-conceptual.html` | Grafo interactivo de los 52 objetos del marco y sus 69 relaciones (arrastrable, con filtros). |
| `artifacts/tabla-periodica.html` | Mapa epistémico regla×destino de sistemas guiados por reglas. |
| `artifacts/fig1_tricotomia.{png,svg}`, `artifacts/fig2_ca_regimes.{png,svg}` | Las dos figuras del paper, sueltas. |

**Para explorar** (portada, con acceso a todo) — abrí `index.html` directo, sin servidor:

```bash
xdg-open artifacts/web/index.html      # Linux
open artifacts/web/index.html          # macOS
```

La portada tiene links a descargar el PDF, al paper interactivo, al mapa conceptual, a la
tabla periódica y a los siete laboratorios interactivos (AC, campo, S/C, persecución,
continuación, juego lento, AC blando) — todos funcionan igual abriendo el archivo directo o
sirviéndolo.

**Para el Coq interactivo** — este necesita sí o sí un servidor (el navegador bloquea el
Web Worker que corre el kernel de Coq si la página se abrió con doble-click,
`file://`). Serví `artifacts/web/` como raíz (no `artifacts/`, para que los links
`paper.pdf`/`mapa-conceptual.html` no intenten escapar del directorio servido):

```bash
cd artifacts/web && python3 -m http.server 8000
# abrí http://localhost:8000/ (el paper) o http://localhost:8000/coq/ (Coq interactivo)
```

## Deploy to GitHub Pages

```bash
# Dry run (preview what would be deployed)
python analysis/publish_web.py --dry-run --allow-dirty

# Deploy to gh-pages branch
python analysis/publish_web.py --allow-dirty

# Custom commit message
python analysis/publish_web.py --message "deploy: v1.0 release" --allow-dirty
```

Requires: `gh-pages` branch (auto-created), `origin` remote, git.

### Useful options

| Flag | Description |
|------|-------------|
| `--dry-run` | Preview without pushing |
| `--allow-dirty` | Allow uncommitted changes |
| `--message "msg"` | Custom commit message |
| `--skip-build` | Skip rebuild, use existing `artifacts/web/` |

The script runs `build_all.sh --html-only`, copies `artifacts/web/` to a temp dir, initializes git, commits, and force-pushes to `origin/gh-pages`. First deploy creates the `gh-pages` branch; enable GitHub Pages in repo settings (source: `gh-pages` branch, root).

## Variantes útiles del build

```bash
./analysis/build_all.sh --html-only     # todo menos el PDF (salta el paso de Chromium)
./analysis/build_all.sh --verify-coq    # además, verifica las 63 teorías de coq/theories/*.v
./analysis/build_all.sh --skip-coq-web  # salta el Coq interactivo (evita el install de jsCoq, ~140MB, la primera vez)
```

Para regenerar una sola pieza a mano (por ejemplo mientras se edita `manuscript/paper.md`
y no hace falta rehacer todo), ver la tabla de scripts en `analysis/README.md`.

## Estructura del repositorio

```
manuscript/paper.md    el paper — fuente única de verdad
analysis/               scripts que construyen artifacts/ desde las fuentes (ver su README)
artifacts/               salidas regenerables: PDF, web, mapa, tabla, figuras
sources/                 notas de trabajo (una idea por archivo, material de apoyo)
coq/                     formalización parcial en Coq (63 teorías, 0 admits — ver coq/README.md)
reviews/                 auditorías de rigor matemático y de estilo, y sus planes de acción
NUCLEO.md                índice conceptual: cada término del marco en una línea
MAPA_CONCEPTUAL.md       fuente del grafo interactivo (nodos/aristas en tablas markdown)
STYLE_GUIDE.md           convenciones de escritura del proyecto
```

## Verificación matemática (Coq)

63 teorías en `Coq.Reals` puro (sin MathComp/Coquelicot), cero `Admitted`, verificadas
con un checker real vía jsCoq/WASM (más 6 teorías adicionales en mathcomp nativo, no
compilables bajo el bundle jsCoq/WASM):

```bash
./analysis/build_all.sh --verify-coq
# o, para una sola teoría:
cd coq && ./check.sh theories/SlowRuleGameLQ.v
```

Ver `coq/README.md` para qué está mecanizado y qué queda explícitamente fuera de alcance
(y por qué), y `sources/coq-verification-table.md` para el mapa completo paper↔Coq.

## Más contexto

- **`NUCLEO.md`** — el vocabulario del proyecto, cada concepto en una línea.
- **`STYLE_GUIDE.md`** — cómo se escribe en este repositorio (incluye una sección
  dedicada a no dejar que el texto final hable de su propio proceso de edición).
- **`reviews/`** — auditorías con fecha y correcciones ya aplicadas anotadas: rigor
  matemático (`reviews/math/MATH_AUDIT.md`), cumplimiento de estilo
  (`reviews/content/STYLE_GUIDE_AUDIT.md`, `reviews/content/MANUSCRIPT_REVIEW.md`), y una
  auditoría profunda periódica (la más reciente: `reviews/deep-audit-2026-08-21.md`). Para
  cobertura Coq↔paper actual usar `sources/coq-verification-table.md`, no
  `reviews/architecture/COQ_COVERAGE.md` (congelado en 2026-07-10, con nombres de archivo
  y numeración ya obsoletos).
