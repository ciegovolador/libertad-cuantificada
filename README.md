# Libertad cuantificada y reglas de autómatas

Un marco que define, formaliza y **cuantifica** una noción de libertad para un jugador
acoplado a su entorno —que puede ser inerte o, él mismo, otro jugador que también reescribe
sus reglas—, cada uno con su propia subjetividad `S` sobre sus condiciones `C`. La libertad
tiene dos componentes medibles, cada una con su umbral: la **libertad-de-meta** `1-γ`
(¿puedo cambiar el mundo?), con `γ` la pendiente de la reacción del entorno al esfuerzo,
que no se ve a esfuerzo constante y sí sondeando; y la **libertad-de-continuación** (¿puedo
seguir siendo yo mientras lo intento?), cuyo umbral es el círculo unidad del radio espectral.
Lo nuevo es la definición operativa de punta a punta, con el estatus de cada pieza
—demostrado, condicional, conjetura o vacío— declarado donde se usa. Cuando además cambian
las reglas aparece un "juego lento" con su propio criterio local de estabilidad (Teorema 1,
condicional a la estabilidad rápida local): es el aparato que mide las dos libertades en ese
régimen, no una tercera. El problema abierto que motivó el marco —la estabilidad rápida para
el campo *softmax* libre sobre el mapa acoplado— queda nombrado como tal.

Un segundo hilo, autocontenido, instancia el marco en **reglas de autómatas celulares**:
un autómata celular clásico es exactamente la atención a temperatura cero, y de ahí sale
qué reglas sobreviven el redondeo por temperatura —las lineales a toda temperatura; las
separables por coordenada cuyo factor restante no es balanceado ni constante fallan— vía el
operador de ruido de Boole (Apéndices E, F y L.3–L.4 del paper).

El texto completo está en `manuscript/paper.md` — todo lo demás en este repositorio
(`sources/`, `NUCLEO.md`, `MAPA_CONCEPTUAL.md`, `coq/`) es material de trabajo o
verificación que sostiene ese archivo.

### Requisitos

| Herramienta | Para qué | Instalación |
|---|---|---|
| `uv` | crear el `.venv` de Python (numpy/matplotlib/markdown) | `curl -LsSf https://astral.sh/uv/install.sh \| sh` — si falta, `build_all.sh` falla al primer paso |
| `python3` | scripts de análisis y builders | sistema |
| `node`/`npm` | KaTeX (PDF de server-side), jsCoq (páginas Coq interactivas) | sistema u `nvm` |
| `pandoc`, `typst` | pipeline del PDF (`paper.pdf`) | `apt install pandoc typst` / Homebrew | 
| Chromium | render del PDF (auto-instalado vía Playwright, ~180 MB, una sola vez) | automático |
| `coqc` (opam) | **opcional**: `--verify-coq` y la guarda nativa de autocontención | ver `coq/README.md` |

`analysis/build_all.sh` corta con un mensaje claro si falta `uv`, `pandoc` o `typst`;
la primera corrida descarga lo demás (~320 MB en total: Chromium + jsCoq, una sola vez).

### Ver el sitio en 1 minuto

```bash
./analysis/build_all.sh --html-only --skip-coq-web   # sin PDF, sin jsCoq (sin node, sin Chromium)
analysis/serve_web.sh start 3000                    # http://localhost:3000
```

`--skip-coq-web` salta la instalación de jsCoq (~140 MB) y `--html-only` el
pipeline de PDF; el sitio completo — portada, paper.html, laboratorios, mapa,
tabla — queda bajo `artifacts/web/` y el servidor dev responde un 404 temático.
Después, una corrida completa (`./analysis/build_all.sh`) agrega el PDF y las
páginas Coq.

### Empezar rápido

Un solo comando construye **todo** lo publicable — figuras, PDF, la versión web
interactiva, el mapa conceptual y la tabla periódica — en el orden correcto:

```bash
./analysis/build_all.sh
```

La primera corrida crea un entorno Python (`uv venv` + numpy/matplotlib/markdown),
instala las dependencias de Node (KaTeX), descarga Chromium si hace falta (~180 MB, una
sola vez, vía Playwright) y, si no usás `--skip-coq-web`, instala jsCoq (~140 MB, una
sola vez); las corridas siguientes son casi instantáneas. Al terminar,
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
| `artifacts/web/reglas-lab.html` | Laboratorio del juego lento (§4.5): su instancia lineal-cuadrática en forma cerrada (Proposición 9) — plano de fases θ, el umbral exacto c₀−a₀=2 (β_fast−α_fast=2 en el paper), Reina Roja de reglas. |
| `artifacts/web/ac-blando-lab.html` | Laboratorio del AC blando (§2.3 y Apéndice L.3, Proposiciones 1 y 16): el mismo AC elemental, ahora a temperatura T, mostrando el descongelamiento hacia la regla dura. |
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
./analysis/build_all.sh --verify-coq    # además, verifica las 213 teorías de coq/theories/*.v (+ 39 nativas)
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
coq/                     formalización parcial en Coq (213 + 39 teorías, 0 admits — ver coq/README.md)
reviews/                 auditorías de rigor matemático y de estilo, y sus planes de acción
CHANGELOG.md             historial de cambios por fecha
CONTRIBUTING.md          cómo aportar (issues, teoremas nuevos, suite)
LICENSE                  CC BY 4.0
NUCLEO.md                índice conceptual: cada término del marco en una línea
MAPA_CONCEPTUAL.md       fuente del grafo interactivo (nodos/aristas en tablas markdown)
STYLE_GUIDE.md           convenciones de escritura del proyecto
```

## Verificación matemática (Coq)

213 teorías en `Coq.Reals` puro (sin MathComp/Coquelicot) + 39 en mathcomp nativo, cero
`Admitted`, verificadas con un checker real vía jsCoq/WASM (las 39 nativas requieren
`coqc` de opam y no compilan bajo el bundle jsCoq/WASM). El showroom web
(`artifacts/web/coq/`) expone hoy una curaduría de 27 (`ALL_THEORIES` en `analysis/build_coq_web.py`); todas las teorías son
autocontenidas y las que faltan se agregan a `ALL_THEORIES` al instante (ver `coq/README.md`):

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
- **`CHANGELOG.md`** — historial de cambios por fecha (integración/regresiones), y
  **`CONTRIBUTING.md`** — cómo reportar un bug o agregar una teoría.
- **`reviews/`** — auditorías con fecha y correcciones ya aplicadas anotadas: rigor
  matemático (`reviews/math/MATH_AUDIT.md`), cumplimiento de estilo
  (`reviews/content/STYLE_GUIDE_AUDIT.md`, `reviews/content/MANUSCRIPT_REVIEW.md`), y una
  auditoría profunda periódica (la más reciente: `reviews/deep-audit-2026-08-21.md`). Para
  cobertura Coq↔paper actual usar `sources/coq-verification-table.md`, no
  `reviews/architecture/COQ_COVERAGE.md` (congelado en 2026-07-10, con nombres de archivo
  y numeración ya obsoletos).

## Cómo citar

El paper completo es `artifacts/paper.pdf` (fuente: `manuscript/paper.md`, licencia
CC BY 4.0 — ver `LICENSE`). La cita canónica del repositorio vive en
`CITATION.cff` (GitHub la renderiza como "Cite this repository" en la esquina
del repo). BiBTeX:

```bibtex
@online{libertad,
  title  = {Libertad cuantificada y reglas de autómatas --- definición, formalización
            y medida de un acoplamiento dinámico de dos jugadores},
  author = {Proyecto libertad},
  year   = {2026},
  howpublished = {\url{https://github.com/ciegovolador/libertad}},
  note   = {CC BY 4.0}
}
```
