# Libertad cuantificada y reglas de autómatas

*Un marco con resultados locales y condicionales, y su instancia exacta en reglas de
autómatas celulares.*

**En tres frases.** Ser libre no es que nada te frene: es que tu esfuerzo cambie algo y que
puedas seguir siendo vos mientras lo hacés, y las dos cosas se pueden medir, nunca mirando hacia adentro: la
primera empujando y mirando cómo responde el mundo, la segunda perturbando una vez y
esperando a ver si uno vuelve. La regla con la que alguien
decide a qué prestar atención se modela con la misma fórmula de atención de los modelos de
lenguaje actuales. Un autómata celular como el Juego de la Vida de Conway es exactamente
esa regla llevada a "todo o nada", y eso permite demostrar que algunas reglas sobreviven
cuando la elección se suaviza y otras no.

## Por dónde empezar

1. **El paper** ([`manuscript/paper.md`](manuscript/paper.md), el texto fuente en Markdown):
   el Resumen y la Introducción se leen sin conocimientos previos; el resto es el desarrollo
   formal.
2. **El sitio**: la portada lleva por una ruta de laboratorios interactivos, cada uno con una
   idea del paper. No está en el repositorio —se genera—: con
   `./analysis/build_all.sh --html-only --skip-coq-web` y `analysis/serve_web.sh start 3000`
   queda en <http://localhost:3000> (requisitos más abajo). El PDF (`artifacts/paper.pdf`)
   también se genera, con `./analysis/build_all.sh`.
3. **La verificación** ([`coq/`](coq/README.md)): las demostraciones mecanizadas —Coq es un
   programa que revisa una demostración matemática paso a paso—, también ejecutables en el
   navegador una vez construido el sitio.

**Para orientarse en el paper**, que es largo: la
[guía de lectura](manuscript/GUIA_DE_LECTURA.md), una página con las cinco palabras que hay
que saber, tres caminos de lectura y qué significan las marcas ⊢, ◐ y ∅.

Los demás archivos de la raíz —planes, registros de sesión, revisiones viejas— son de trabajo
interno; la sección «Estructura del repositorio» dice qué es cada uno.

## Qué afirma, con un poco más de detalle

Un jugador está acoplado a su entorno, que puede ser inerte o, él mismo, otro jugador que
también reescribe sus reglas. Cada uno tiene su propia subjetividad `S` (lo que quiere y lo
que necesita) sobre sus condiciones materiales `C`. La libertad tiene dos componentes
medibles, cada una con su umbral:

- la **libertad-de-meta** `1-γ` (¿puedo cambiar el mundo?), donde `γ` es cuánto más se aleja
  la meta por cada empujón extra mío: no se ve a esfuerzo constante, sólo sondeando;
- la **libertad-de-continuación** (¿puedo seguir siendo yo mientras lo intento?): si mi
  estado se preserva, se disuelve o explota, con el umbral en el círculo unidad del radio
  espectral (la tasa a la que una perturbación crece o se apaga).

Lo nuevo es la definición operativa de punta a punta, con el estatus de cada pieza
—demostrado, condicional, conjetura o vacío— declarado donde se usa. Cuando además cambian
las reglas aparece un "juego lento" de reglas con su propio criterio local de estabilidad,
condicional a que la dinámica rápida —la de los estados, con las
reglas quietas— se estabilice cerca del equilibrio: es el aparato que mide las dos
libertades en ese régimen, no una tercera. El problema abierto que motivó el marco —esa
estabilidad rápida para la atención *softmax* sin restricciones, con los dos jugadores
acoplados— queda nombrado como tal.

Un segundo hilo instancia el marco en **reglas de autómatas celulares**: un autómata celular
clásico es exactamente la atención a temperatura cero (verificado en Coq para todo autómata, y
en particular para el Juego de la Vida sobre el plano infinito), y de ahí sale qué reglas sobreviven
el redondeo por temperatura —las lineales a toda temperatura; las separables por coordenada
cuyo factor restante no es balanceado ni constante fallan— vía el operador de ruido de
Boole, con claves en los vértices de un cubo. El puente no necesita que cada vecindario tenga
su propia dirección ortogonal: vale para toda regla exactamente cuando cada clave se parece más
a sí misma que a cualquier otra, y esa diferencia fija a qué velocidad la atención se endurece
en el autómata (verificado en Coq). La clasificación general sigue abierta.

El texto completo está en `manuscript/paper.md` — todo lo demás en este repositorio
(`sources/`, `NUCLEO.md`, `MAPA_CONCEPTUAL.md`, `coq/`) es material de trabajo o
verificación que sostiene ese archivo.

## Construir y ver el sitio

### Requisitos

| Herramienta | Para qué | Instalación |
|---|---|---|
| `uv` | crear el `.venv` de Python (dependencias de `analysis/pyproject.toml`, con pytest) | `curl -LsSf https://astral.sh/uv/install.sh \| sh` — si falta, `build_all.sh` falla al primer paso |
| `python3` | scripts de análisis y builders | sistema |
| `node`/`npm` | KaTeX (fórmulas renderizadas del lado del servidor), jsCoq (páginas Coq interactivas) | sistema u `nvm` |
| `pandoc`, `typst` | pipeline del PDF (`paper.pdf`) | binarios standalone (ver `analysis/README.md`) / Homebrew |
| jsCoq (`cd wasm && npm install`) | **opcional**: `--verify-coq` (corre `coq/check.sh` en WASM) | ver `coq/README.md` |
| `coqc` (opam) | **opcional**: las 39 teorías nativas y la guarda de autocontención (`LIBERTAD_REQUIRE_COQ=1 pytest tests/test_coq_native_build.py`) | ver `coq/README.md` |

`analysis/build_all.sh` corta con un mensaje claro si falta `uv`, `pandoc` o `typst`;
la primera corrida descarga lo demás (jsCoq, ~140 MB, una sola vez, salvo con `--skip-coq-web`).

### Ver el sitio en 1 minuto

```bash
./analysis/build_all.sh --html-only --skip-coq-web   # sin PDF ni jsCoq; node sólo para KaTeX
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

La primera corrida crea un entorno Python (`uv venv` + `analysis/pyproject.toml`, pytest incluido),
instala las dependencias de Node (KaTeX) y, si no usás `--skip-coq-web`, instala jsCoq (~140 MB, una
sola vez); las corridas siguientes son casi instantáneas. Al terminar,
todo queda en `artifacts/`:

| Archivo | Qué es |
|---|---|
| `artifacts/paper.pdf` | El paper, listo para imprimir o leer sin conexión. |
| `artifacts/web/index.html` | Portada: el punto de entrada único del sitio, con la ruta de laboratorios. |
| `artifacts/web/paper.html` | El paper en la web: tabla de contenidos, referencias cruzadas clicables, búsqueda, modo oscuro. |
| `artifacts/web/campo-lab.html` | Laboratorio del campo: arrastrá la persona y las regiones, mirá los pesos de atención y la conducta *b* recalcularse en vivo. |
| `artifacts/web/sc-lab.html` | Laboratorio de S/C: las dos libertades contadas por escenas, y el puente al autómata (regla = `S`, forma = `C`). |
| `artifacts/web/meta-lab.html` | Laboratorio de persecución: los tres regímenes (Zenón, cinta, Reina Roja), con un botón "Sondear" que estima `γ` empujando. |
| `artifacts/web/continuacion-lab.html` | Laboratorio de continuación: iteración bajo una matriz de entorno editable, y el eje `γ` con signo. |
| `artifacts/web/reglas-lab.html` | Laboratorio del juego lento: el caso lineal-cuadrático resuelto en forma cerrada — plano de fases de las reglas, su umbral exacto, la Reina Roja de reglas. |
| `artifacts/web/ac-lab.html` | Laboratorio de autómatas celulares: los 256 autómatas elementales (con presets 30/90/108/110/128/150) y el Juego de la Vida de Conway — corré, pausá, dibujá a mano. |
| `artifacts/web/ac-blando-lab.html` | Laboratorio del autómata blando: el mismo autómata elemental a temperatura `T`, volviendo a la regla dura cuando `T` baja. |
| `artifacts/web/levenshtein-lab.html` | Laboratorio de Levenshtein y complejidad económica: distancia de edición entre secuencias y el índice de complejidad económica, como lecturas propuestas (no resultados). |
| `artifacts/web/attention-lab.html` | Laboratorio de atención: la arquitectura codificador-decodificador paso a paso; la conducta del paper es esta misma operación de atención. |
| `artifacts/web/lewin-lab.html` | Laboratorio de la instancia *softmax*: cómo la identidad de un jugador se transmite (o no) al entorno, con los puntos del barrido real. |
| `artifacts/web/shannon-lab.html` | Laboratorio de Shannon: capacidad de canal e información mutua, y su relación con la entropía de la atención. |
| `artifacts/web/tabla-periodica.html` | Tabla periódica: mapa regla × destino de sistemas guiados por reglas. |
| `artifacts/web/mapa-conceptual.html` | Mapa conceptual: grafo interactivo de los objetos del marco y sus relaciones (arrastrable, con filtros). |
| `artifacts/web/coq/` | Coq real, compilado a WebAssembly, corriendo en el navegador: elegís una demostración del paper y la evaluás paso a paso. Necesita servirse por http — ver abajo. |
| `artifacts/fig1_tricotomia.{png,svg}`, `artifacts/fig2_ca_regimes.{png,svg}` | Las dos figuras del paper, sueltas. |

**Para explorar** (portada, con acceso a todo) — abrí `index.html` directo, sin servidor:

```bash
xdg-open artifacts/web/index.html      # Linux
open artifacts/web/index.html          # macOS
```

La portada tiene links a descargar el PDF (si el build lo generó: sin `--html-only`), al paper interactivo, al mapa conceptual, a la
tabla periódica y a todos los laboratorios de la tabla de arriba — todos funcionan igual
abriendo el archivo directo o sirviéndolo.

**Para el Coq interactivo** — este necesita sí o sí un servidor (el navegador bloquea el
Web Worker que corre el kernel de Coq si la página se abrió con doble-click,
`file://`). El script del proyecto sirve `artifacts/web/` como raíz:

```bash
analysis/serve_web.sh start 3000
# abrí http://localhost:3000/ (la portada) o http://localhost:3000/coq/ (Coq interactivo)
```

## Publicar en GitHub Pages

```bash
# Ensayo (reconstruye artifacts/web/ y muestra qué se publicaría, sin publicar;
# con --skip-build usa el artifacts/web/ que ya está)
.venv/bin/python analysis/publish_web.py --dry-run --allow-dirty

# Publicar en la rama gh-pages
.venv/bin/python analysis/publish_web.py --allow-dirty

# Con un mensaje de commit propio
.venv/bin/python analysis/publish_web.py --message "deploy: v1.0 release" --allow-dirty
```

Necesita: la rama `gh-pages` (se crea sola), el remoto `origin` y git.

### Opciones

| Opción | Qué hace |
|------|-------------|
| `--dry-run` | Muestra el resultado sin publicar (igual reconstruye, salvo con `--skip-build`) |
| `--allow-dirty` | Permite cambios sin commitear |
| `--message "msg"` | Mensaje de commit propio |
| `--skip-build` | No reconstruye: usa el `artifacts/web/` existente |

El script corre `build_all.sh --html-only`, copia `artifacts/web/` a un directorio temporal, inicializa git, commitea y hace *force-push* a `origin/gh-pages`. La primera publicación crea la rama `gh-pages`; después hay que activar GitHub Pages en la configuración del repositorio (fuente: rama `gh-pages`, raíz).

## Variantes útiles del build

```bash
./analysis/build_all.sh --html-only     # todo menos el PDF (salta pandoc/typst)
./analysis/build_all.sh --verify-coq    # además, verifica las 231 teorías de coq/theories/*.v en jsCoq (las 39 nativas piden coqc: ver coq/README.md)
./analysis/build_all.sh --skip-coq-web  # salta el Coq interactivo (evita el install de jsCoq, ~140MB, la primera vez)
```

Para regenerar una sola pieza a mano (por ejemplo mientras se edita `manuscript/paper.md`
y no hace falta rehacer todo), ver la tabla de scripts en `analysis/README.md`.

## Estructura del repositorio

```
manuscript/paper.md    el paper — fuente única de verdad
analysis/               scripts que construyen artifacts/ desde las fuentes (ver su README)
artifacts/               salidas regenerables: PDF, web, mapa, tabla, figuras
sources/                 notas de trabajo (una idea por archivo; índice en sources/INDEX.md)
coq/                     formalización parcial en Coq (231 + 39 teorías, 0 admits — ver coq/README.md)
reviews/                 auditorías y revisiones con fecha, registro histórico (índice en reviews/INDEX.md)
review/                  una auditoría de claridad de otra sesión de trabajo (registro histórico)
tests/                   la suite de pytest: guardas del paper, del sitio y de Coq
scripts/                 utilidades del puente con Claude Science (ver scripts/sync.md)
wasm/                    dependencias de Node de jsCoq (Coq en el navegador)
CHANGELOG.md             historial de cambios por fecha
CONTRIBUTING.md          cómo aportar (issues, teoremas nuevos, suite)
LICENSE                  CC BY 4.0
NUCLEO.md                notas conceptuales de trabajo, una entrada por concepto (el glosario corto está en el paper)
MAPA_CONCEPTUAL.md       fuente del grafo interactivo (nodos/aristas en tablas markdown)
STYLE_GUIDE.md           convenciones de escritura del proyecto
DESIGN.md                sistema de diseño del sitio (tipografías, colores)
CITATION.cff             cómo citar el trabajo
CLAUDE.md, AGENTS.md     instrucciones para los agentes de IA que trabajan en el repositorio (el mismo texto)
Makefile, run_tests.sh, jest.config.js, ci-budgets.json   atajos de prueba y techos de la integración continua
.mcp.json, .gitignore    configuración de herramientas
.github/, .githooks/     integración continua (ci.yml) y ganchos de git del repositorio
.devcontainer/           contenedor de desarrollo con Rocq 9.1.1 y MathComp (las versiones de coq/README.md)
.claude/                 skills y configuración de los agentes que trabajan en el repositorio
```

Archivos internos de trabajo, que un lector puede saltear: `TODOS.md` (registro de sesiones),
`PLAN.md`, `PLAN-FALSABILIDAD.md` y `PLAN_ENG_REVIEW.md` (planes de pasadas ya hechas),
`ideas_main.md` (notas sueltas), `fix_builders.py` (script de una sola vez que migró los
laboratorios a `site.css`), y `UX-REVIEW-SUMMARY.md` y `review-lab-table.md` (revisiones del
sitio, registro histórico).

## Verificación matemática (Coq)

231 teorías en `Coq.Reals` puro (sin MathComp/Coquelicot) + 39 en mathcomp nativo, cero
`Admitted`, verificadas con un checker real vía jsCoq/WASM (las 39 nativas requieren
`coqc` de opam y no compilan bajo el bundle jsCoq/WASM). El showroom web
(`artifacts/web/coq/`) expone hoy una curaduría de 30 (`ALL_THEORIES` en `analysis/build_coq_web.py`); todas las teorías son
autocontenidas y las que faltan se agregan a `ALL_THEORIES` al instante (ver `coq/README.md`):

```bash
./analysis/build_all.sh --verify-coq
# o, para una sola teoría:
cd coq && ./check.sh theories/SlowRuleGameLQ.v
```

Ver `coq/README.md` para qué está mecanizado y qué queda explícitamente fuera de alcance
(y por qué), y `sources/coq-verification-table.md` para el mapa completo paper↔Coq.

## Más contexto

- **`NUCLEO.md`** — las notas conceptuales del proyecto, una entrada por concepto; para un
  glosario corto, los apéndices de símbolos y de términos externos del paper.
- **`STYLE_GUIDE.md`** — cómo se escribe en este repositorio (incluye una sección
  dedicada a no dejar que el texto final hable de su propio proceso de edición).
- **`CHANGELOG.md`** — historial de cambios por fecha (integración/regresiones), y
  **`CONTRIBUTING.md`** — cómo reportar un bug o agregar una teoría.
- **`reviews/`** — auditorías con fecha y correcciones ya aplicadas anotadas, como registro
  histórico (índice generado: `reviews/INDEX.md`): rigor matemático
  (`reviews/math/MATH_AUDIT.md`), cumplimiento de estilo
  (`reviews/content/STYLE_GUIDE_AUDIT.md`, `reviews/content/MANUSCRIPT_REVIEW.md`), y las
  pasadas de revisión periódicas, cada una con su fecha en el nombre. Para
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
  title  = {Libertad cuantificada y reglas de autómatas --- Un marco con resultados
            locales y condicionales, y su instancia exacta en reglas de autómatas celulares},
  author = {Proyecto libertad},
  year   = {2026},
  howpublished = {\url{https://github.com/ciegovolador/libertad}},
  note   = {CC BY 4.0}
}
```
