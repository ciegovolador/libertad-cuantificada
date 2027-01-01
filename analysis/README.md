# analysis/

Scripts que regeneran todo lo de `../artifacts/` a partir de `../manuscript/` y
`../sources/`. Convención del repo: cada figura/tabla/reporte es regenerable.

## Entorno (una vez)

```bash
uv venv --system-site-packages .venv          # torch del sistema sólo se ve si es la misma versión de Python
uv pip install -p .venv -e "analysis[dev]"     # desde la raíz; el mismo .venv que crea build_all.sh
```

El PDF (`artifacts/paper.pdf`) se genera con Pandoc + Typst (ver
`build_pdf_typst.py`), no con Chromium — instalá los binarios standalone (no
hace falta root ni TeXLive):

```bash
curl -sL https://github.com/jgm/pandoc/releases/download/3.10/pandoc-3.10-linux-amd64.tar.gz \
  | tar xz -C /tmp && cp /tmp/pandoc-*/bin/pandoc ~/.local/bin/
curl -sL https://github.com/typst/typst/releases/download/v0.12.0/typst-x86_64-unknown-linux-musl.tar.xz \
  | tar xJ -C /tmp && cp /tmp/typst-*/typst ~/.local/bin/
```

(Versiones fijas a propósito: typst v0.12.0 es la que usa la integración continua; un
`latest` rompe el build el día que sale otra versión.) El
HTML interactivo (`artifacts/web/paper.html`) usa Node/KaTeX; no hace falta un navegador
para construir nada.

## Regenerar todo: `build_all.sh`

```bash
analysis/build_all.sh              # figuras + paper.pdf + sitio web, en orden de dependencia
analysis/build_all.sh --html-only  # paper.html, sin el paso del PDF
analysis/build_all.sh --verify-coq # además, corre coq/check.sh sobre cada theories/*.v
analysis/build_all.sh --skip-coq-web  # salta la instalación/jsCoq (~140 MB, primera vez)
```

Crea `.venv`/instala Node deps si faltan, y corre las figuras antes que el PDF
(lo necesita embebido). Regenera **todo** lo de `artifacts/` — no queda nada mantenido
a mano.

**Para ver el sitio apenas terminés** (sin PDF ni jsCoq):

```bash
analysis/build_all.sh --html-only --skip-coq-web
analysis/serve_web.sh start      # http://localhost:3000 — responde 404 temático
```

También podés usar el orquestador directamente:

```bash
.venv/bin/python analysis/build_orchestrator.py   # construye solo artifacts/web/ (no PDF)
.venv/bin/python analysis/build_orchestrator.py --dry-run   # fase por fase, sin ejecutar
.venv/bin/python analysis/build_orchestrator.py --phase 1   # solo una fase (1-6)
```

Orquesta las 6 fases (core web → shared components → labs → sync/embed → páginas de referencia → portada + service worker) en secuencia, builder por builder
(sin paralelismo, aunque la fase de labs lo admitiría). El orden de fases y builders vive en `PHASES` al inicio del orquestador:

| Fase | Builders | Qué produce |
|---|---|---|
| 1. Core web | `build_buildinfo`, `build_manifest`, `build_web`, `build_portada`, `build_404` | `build.json` (revisión git), `site.webmanifest`, `paper.html`, `index.html` (1ª pasada), `404.html` |
| 2. Shared components | `build_lab_components` | `shared/components/` copiado a cada lab |
| 3. Labs (11) | `build_campo_lab`, `build_sc_lab`, `build_meta_lab`, `build_continuacion_lab`, `build_reglas_lab`, `build_ac_lab`, `build_ac_blando_lab`, `build_levenshtein_lab`, `build_attention_lab`, `build_lewin_lab`, `build_shannon_lab` | los `<lab>.html` interactivos |
| 4. Sync + embed | `build_sync_client`, `build_embed` | `SyncClient.js`, snippets `embed/` |
| 5. Reference | `build_tabla`, `build_mapa`, `build_coq_web` | tabla periódica, mapa conceptual, páginas Coq |
| 6. Portada + SW | `build_portada`, `build_sw` (**último** — su hash cubre todos los assets) | `index.html` final (con ELI5), `sw.js` |

`build_sw.py` corre al final a propósito: su `SW_VERSION` es un hash del contenido de
los 26 assets que cachea — si un asset cambió después, el guard
`test_sw_version_matches_current_assets` de `tests/test_build_web.py` falla la suite.

## Regenerar una pieza a mano

```bash
# Figura 1 -> artifacts/fig1_tricotomia.{png,svg}
.venv/bin/python analysis/fig_tricotomia.py

# Figura 2 -> artifacts/fig2_ca_regimes.{png,svg}
.venv/bin/python analysis/fig_ca_regimes.py

# Paper -> artifacts/paper.pdf  (y paper.html intermedio, gitignored)
.venv/bin/python analysis/build_pdf.py
# solo el HTML, sin PDF:
.venv/bin/python analysis/build_pdf.py --html
```

## Piezas

| Archivo | Qué hace |
|---|---|
| `build_all.sh` | Orquestador: corre todo lo de abajo en el orden correcto, un solo comando. |
| `fig_tricotomia.py` | Figura 1: tricotomía del acoplamiento (Zenón / cinta / Reina Roja). Paleta divergente validada con el skill `/dataviz`. |
| `fig_ca_regimes.py` | Figura 2 del paper: los cuatro regímenes de Wolfram como diagramas espacio-tiempo (reglas 128/108/110/30), ordenados por el signo de Λ. Simulación exacta desde una condición inicial aleatoria fija. |
| `build_pdf.py` | Escribe `artifacts/paper.html` (usado por `build_web.py`) y delega el PDF a `build_pdf_typst.py`. |
| `build_pdf_typst.py` | El PDF real: `manuscript/paper.md` → Pandoc → Typst → `artifacts/paper.pdf` (+ copia automática a `artifacts/web/`). Reemplaza el pipeline anterior de Chromium/CSS Paged Media — ver el docstring del archivo para el porqué y los fixups conocidos (glue bugs de Pandoc→Typst, unwrap de `figure()` en tablas). |
| `check_pdf_layout.py` | Auditoría reusable del PDF: headings huérfanos, huecos en blanco grandes, drift entre `artifacts/paper.pdf` y `artifacts/web/paper.pdf`. `python analysis/check_pdf_layout.py --rebuild`. |
| `_render_pdf.mjs` | Sin uso actualmente (quedó del pipeline Chromium/PDF anterior); `render_katex_batch` en `build_pdf.py` sigue usando Node/KaTeX para el HTML. |
| `build_web.py` | Versión web interactiva de `manuscript/paper.md` — ver abajo. |
| `build_mapa.py` | Regenera `artifacts/web/mapa-conceptual.html` desde `MAPA_CONCEPTUAL.md` — ver abajo. |
| `build_tabla.py` | Regenera `artifacts/web/tabla-periodica.html` desde `sources/tabla-periodica-extensiva.md` — ver abajo. |
| `build_ac_lab.py` | Laboratorio interactivo de autómatas celulares (`artifacts/web/ac-lab.html`) — ver abajo. |
| `build_campo_lab.py` | Laboratorio del campo (`artifacts/web/campo-lab.html`) — ver abajo. |
| `build_meta_lab.py` | Laboratorio de persecución (`artifacts/web/meta-lab.html`) — ver abajo. |
| `build_continuacion_lab.py` | Laboratorio de continuación (`artifacts/web/continuacion-lab.html`) — ver abajo. |
| `build_reglas_lab.py` | Laboratorio del juego lento (`artifacts/web/reglas-lab.html`) — ver abajo. |
| `build_ac_blando_lab.py` | Laboratorio del AC blando (`artifacts/web/ac-blando-lab.html`) — ver abajo. |
| `build_coq_web.py` | Coq real corriendo en el navegador (`artifacts/web/coq/`) — ver abajo. |
| `build_coq_pkg.py` | Compila `.v` → `.vo` con `coqc` y los empaqueta en `libertad.coq-pkg` para que jsCoq resuelva `Require Import Libertad.*`. Necesita el `coqc` de la versión de jsCoq (Coq 8.17), no el Rocq 9.1 del switch nativo. |
| `build_sc_lab.py` | Laboratorio de S/C — tricotomía + puente al autómata (`artifacts/web/sc-lab.html`). |
| `build_portada.py` | Portada/entry point (`artifacts/web/index.html`) con hero, grilla de tarjetas, banner "continuar". |
| `shared_utils.py` | Utilidades compartidas: `slugify()`, validación de `paper_anchor` contra headings vivos del paper. |
| `template_base.py` | Template base real compartido (`render_page()`/`render_lab_page()`/`render_paper_page()`/`render_coq_page()`, tema+nav+metas de todos los builders de web). |
| `build_orchestrator.py` | Orquesta `build_sw`/labs/reference en 6 fases (ver tabla arriba); `--dry-run`/`--phase N`. |
| `build_sw.py` | Regenera `artifacts/web/sw.js` — **último siempre**: el `SW_VERSION` hashea los 26 assets cacheados. |
| `build_buildinfo.py` | Escribe `artifacts/web/build.json` (sha git, fecha, built_at) — primero en la fase 1 para que la portada muestre "revisión". |
| `build_manifest.py` | Escribe `artifacts/web/site.webmanifest` (instalable, colores del tema). |
| `build_404.py` | Escribe `artifacts/web/404.html` temático con enlaces de salida. |
| `server_handler.py` | Servidor dev de `artifacts/web/` (usa `serve_web.sh`): 404 temático con estado 404 real, el resto igual a `http.server`. |
| `simulation.js` | Lógica pura de simulación (AC 1D, Game of Life) extraída para testing. |
| `publish_web.py` | Publica solo `artifacts/web/` en la rama `pages`. |
| `nav_map.py` | Single source of truth para navegación cross-page (11 rutas, paper_anchors, rail). |
| `lab_theme.py` | Tema compartido (CSS vars, fuentes, nav rail) — DESIGN.md aplicado. |
| `_render_katex.mjs` | Helper Node: KaTeX batch render server-side. |
| `package.json` / `package-lock.json` | Node deps (KaTeX; jsCoq vive en `wasm/`). |

## Tests

```bash
# Python tests (pytest)
.venv/bin/pytest tests/ -v   # desde la raíz

# JS tests (Jest; no es dependencia del proyecto, npx lo descarga)
npx jest --config=jest.config.js
```

**Tests Python (`tests/`):** `test_nav.py` (nav/portada/labs), `test_lab_theme.py` (tema/fuentes), `test_build_web.py` (funciones puras de `build_web.py`).

**Tests JS (`tests/`):** `simulation.test.js` (22 tests AC 1D / Game of Life lógica pura).

## La versión web interactiva (`build_web.py`)

```bash
.venv/bin/python analysis/build_web.py   # -> artifacts/web/paper.html (autocontenido)
```

Reusa el mismo pipeline de math/figuras que `build_pdf.py` (mismo KaTeX server-side,
mismas figuras embebidas en base64) pero en vez de imprimir a PDF genera un HTML de
una sola página con:

*   **Sidebar con tabla de contenidos** (todas las secciones y subsecciones,
    `##`/`###`), con resaltado de la sección activa al hacer scroll.
*   **Referencias cruzadas clicables**: cada mención en prosa de "Proposición N",
    "Definición N", "§N.M" o "Apéndice X" es un link interno al enunciado exacto —
    computado automáticamente a partir del propio texto, no a mano.
*   **Punteros de demostración navegables**: cada `*(Demostración: Apéndice G.n.)*`
    salta directo a la prueba en el Apéndice G.
*   **Modo claro/oscuro** persistente (`localStorage`), con paleta separada de la
    del PDF (pensada para pantalla, no para imprimir).
*   **Búsqueda en el cliente** (`/` o `Cmd/Ctrl+K` para enfocar), con conteo de
    resultados y salto entre coincidencias.

Todo en un único archivo (~4 MB: KaTeX + fuentes + las dos figuras, todo en base64,
cero dependencias externas, funciona sin conexión y detrás de un CSP estricto) — el
mismo criterio de autocontención que ya usa `build_pdf.py` para el PDF.

**Cómo se resuelven los ids, en una frase:** el `id` de cada header y de cada bloque
de enunciado se calcula en una sola pasada, *después* de que el math ya está
renderizado por KaTeX — calcularlo antes (como hace por defecto la extensión `toc`
de `python-markdown`) hornea el placeholder del math dentro del atributo `id`, y la
sustitución global posterior lo corrompe con HTML crudo. Ver el comentario al inicio
de `retag_headers()` en `build_web.py` si se toca este archivo.

## El mapa conceptual (`build_mapa.py`)

```bash
.venv/bin/python analysis/build_mapa.py   # -> artifacts/web/mapa-conceptual.html
```

`MAPA_CONCEPTUAL.md` es la fuente de verdad (objetos y relaciones en tablas pipe,
agrupadas por `### racimo`). El grafo interactivo (canvas, force-directed, arrastrable,
tooltips, filtros por racimo/estatus — motor vanilla JS hecho a mano, sin librerías) se
reconstruye entero en cada corrida: el script **parsea las tablas** y arma la página con el
motor de `analysis/mapa_engine.js` y `analysis/mapa_engine.css`. Para agregar un nodo o
arista: editá `MAPA_CONCEPTUAL.md` y corré el script — nunca edites el `.html` a mano, se
pierde en la próxima corrida.

## La tabla periódica (`build_tabla.py`)

```bash
.venv/bin/python analysis/build_tabla.py   # -> artifacts/web/tabla-periodica.html
```

Fuente: `sources/tabla-periodica-extensiva.md` (tablas compactas fila×destino, marca por
celda, más una nota en prosa por fila bajo "Notas:"). **Alcance honesto**: la fuente sólo
estructura una marca por celda + una nota por fila entera (las seis columnas juntas), no
una anotación corta por celda — así que el HTML regenerado muestra los marcadores por
celda (idénticos a la fuente) y la nota completa de la fila en un `<details>` expandible
debajo del nombre de fila, en vez de las anotaciones cortas por celda que tenía la versión
anterior hecha a mano. Si en algún momento se quiere esa granularidad de vuelta, el lugar
para arreglarlo es la fuente (reestructurar las notas a formato por celda), no el HTML.

## El laboratorio de AC (`build_ac_lab.py`)

```bash
.venv/bin/python analysis/build_ac_lab.py   # -> artifacts/web/ac-lab.html
```

Contenido puramente estático (no hay markdown fuente que parsear — el script sólo
escribe el archivo), pero pasa igual por `analysis/` y por `build_all.sh` para no ser el
único rincón hecho a mano. Dos modos, un tab cada uno: **AC elemental 1D** (256 reglas,
canvas de diagrama espacio-tiempo, presets 30/90/108/110/128/150 — las reglas que el
paper nombra en el Apéndice F y en `fig_ca_regimes.py`) y **Juego de la Vida** de Conway
(2D, click para dibujar, presets glider/blinker/block/pulsar/sopa aleatoria — los
patrones que §2.3 y el Apéndice F nombran). Vanilla JS/canvas, sin dependencias, funciona
abriendo el archivo directo.

## Los cinco laboratorios de conceptos (`build_campo_lab.py`, `build_meta_lab.py`, `build_continuacion_lab.py`, `build_reglas_lab.py`, `build_ac_blando_lab.py`)

```bash
.venv/bin/python analysis/build_campo_lab.py         # -> artifacts/web/campo-lab.html
.venv/bin/python analysis/build_meta_lab.py           # -> artifacts/web/meta-lab.html
.venv/bin/python analysis/build_continuacion_lab.py   # -> artifacts/web/continuacion-lab.html
.venv/bin/python analysis/build_reglas_lab.py         # -> artifacts/web/reglas-lab.html
.venv/bin/python analysis/build_ac_blando_lab.py      # -> artifacts/web/ac-blando-lab.html
```

Origen: `reviews/architecture/NETLOGO_MODELS_PLAN.md` — un Fable subagent decidió, tras investigar
NetLogo Web (no es WASM, exige Scala/sbt o un servicio externo de export) y agentscript
(módulos ES, mismo bloqueo `file://` que jsCoq), que ninguno de los dos vale su costo
para conceptos que son casi todos sistemas dinámicos de baja dimensión, no colectivos de
agentes. Los cinco son entonces vanilla JS/canvas puro, mismo patrón que
`build_ac_lab.py`: contenido estático, sin dependencias, doble-click y listo (sin el
banner `http://` de la página Coq).

Cada uno legibiliza un resultado del cuerpo, con los diales continuos donde el paper
tiene un umbral cualitativo:

*   **`campo-lab.html`** — §2.1–2.2, Definiciones 1–2, Observación 1. Arrastrá la persona
    *p* y las regiones *e_i* en el plano; la valencia α_i=⟨p,e_i⟩, los pesos softmax w_i y
    la conducta *b* se recalculan en vivo. El slider T muestra el softmax colapsando al
    argmax — el mismo mecanismo que reaparece en ac-blando-lab.html.
*   **`meta-lab.html`** — §3, Definiciones 3–4, Observación 2, Proposición 2. Corré una
    persecución 1D con esfuerzo *v* y curva de reacción u(v)=c+γv; a *v* fijo, Zenón,
    cinta y Reina Roja se ven idénticos. El botón "Sondear" implementa el estimador
    γ̂=1+Δṡ/Δv de la Proposición 2 exactamente.
*   **`continuacion-lab.html`** — §4.1–4.4, Definición 5, Proposiciones 3–4, Corolario 1.
    Dos pestañas: una matriz E 2×2 editable (nube de vectores iterada, autodirecciones
    superpuestas) y el caso bilateral con el eje γ con signo, incluida la oscilación
    creciente de γ<−1 ("más ayuda no es más libre").
*   **`reglas-lab.html`** — §4.5, Teorema 1, Proposiciones 7–8, Definición 9, Corolario 5
    — el resultado central del paper, en forma cerrada exacta. Sliders a₀, c₀; plano de
    fases θ animado bajo θ̇=−Jθ; lectura en vivo de D, tr J, det J, ‖A‖₂, ω, y el veredicto
    convergente/ciclo exacto/escape cruzando el umbral c₀−a₀=2. El botón "Sondear reglas"
    implementa el protocolo del Lema 2 (perturbar θ eje por eje, reequilibrar la capa
    rápida, reestimar Ĵ numéricamente).
*   **`ac-blando-lab.html`** — el autómata blando: el puente de §2.3 a temperatura positiva
    (Apéndice F). Reusa la regla 0-255 de
    ac-lab.html, pero cada celda es continua y su próximo valor es un softmax sobre los 8
    patrones de vecindario (misma mecánica de campo-lab.html, aplicada vecindario a
    vecindario); columna a columna compara el AC duro contra el blando y mide la
    divergencia media, el análogo empírico de la métrica de bisimulación a T>0 del
    problema abierto 2 (§5).

## Coq interactivo en el navegador (`build_coq_web.py`)

```bash
.venv/bin/python analysis/build_coq_web.py   # -> artifacts/web/coq/
```

Embebe **jsCoq** (el mismo motor Coq-a-WASM que ya usa `coq/check.sh` para verificar
headless) con un editor real: se puede evaluar cada demostración del paper línea por
línea y ver cambiar el estado de la prueba en vivo. Genera una página por cada teoría
que aparece en `ALL_THEORIES` (en el codigo fuente de `build_coq_web.py`), más un
`index.html` que apunta a `SlowRuleGameLQ.html`.

### Soporte para `Require Import Libertad.*`

SlowRuleGameLQ.v y LinearAttention.v comparten un preámbulo de ~200 líneas extraído en
`coq/theories/RouthHurwitzLQ.v`. El builder soporta dos modos:

1. **Con `libertad.coq-pkg`** (compilado por `analysis/build_coq_pkg.py`:
   `coqc -Q theories Libertad` → `.vo` → zip con manifiesto): las páginas HTML
   cargan el `.coq-pkg` y usan el fuente canónico (`Require Import Libertad.RouthHurwitzLQ`).
   `check.sh` también lo carga con `--load` si está presente.

2. **Sin el paquete**: el builder concatena el contenido de la dependencia antes
   del fuente (auto-contenido, funciona en el navegador sin `coqc`).

El `.coq-pkg` se genera bajo `wasm/libertad.coq-pkg` y se copia a
`artifacts/web/coq/coq-pkgs/` para servir desde GitHub Pages como archivo
estático — sin backend, sin servidor, solo HTTP estático.

### Restricción de `file://`

El kernel de Coq corre en un Web Worker, y los navegadores no lo dejan arrancar
desde una página abierta con doble-click (`file://` no tiene un origen válido
para un Worker ni para el `import` de ES modules que usa jsCoq). Cada página
generada lo dice arriba con un banner. Hace falta un servidor —
`cd artifacts/web && python3 -m http.server` funciona, pero el recomendado es
`analysis/serve_web.sh start` (mismo árbol servido, y además responde un 404
temático en vez del texto de `http.server`) — y la raíz servida tiene que ser
`artifacts/web/`, no `artifacts/` (si no, `coq/vendor/...` no resuelve).

La primera corrida instala jsCoq en `wasm/node_modules/` (`npm install`, ~230
paquetes, gitignorado, igual que la instalación que ya usaba `coq/check.sh`) y
copia sólo lo que hace falta —el worker WASM, el editor, y los cuatro paquetes
Coq que `check.sh` carga (`init`, `coq-base`, `coq-arith`, `coq-reals`,
`coq-collections`; no `ltac2`, no ejemplos/docs de jsCoq)— a
`artifacts/web/coq/vendor/jscoq/` (~60MB, **gitignorado**, se regenera en cada
build, no se versiona — igual tratamiento que `wasm/node_modules/`).
`analysis/build_all.sh --skip-coq-web` salta este paso si no hace falta (evita
el install la primera vez).

## Por qué un builder propio y no `/make-pdf`

`make-pdf` (gstack) es una herramienta de memos: no renderiza LaTeX/math, no
parsea YAML front matter y no embebe imágenes locales. El paper es denso en
ecuaciones, así que `build_pdf.py` arma el HTML con KaTeX y `build_pdf_typst.py` hace el PDF
con Pandoc + Typst.

## Pendiente (fuera del alcance actual)

Implementación PyTorch del juego adversarial Persona–Ambiente (Lewin-former):
la checklist está en `../sources/lewin-former-session.md` §4.

## Publicar en GitHub Pages

`main` contiene el código y las fuentes; CI construye el sitio y publica **solo**
`artifacts/web/` en una rama huérfana `pages` al hacer push a `main` o al publicar una
etiqueta `edicion-*`. Esa rama contiene los archivos estáticos, `.nojekyll` y `CNAME`,
nunca el resto del proyecto. Los *pull requests* verifican el artefacto pero no lo
publican, y los pushes generados a `pages` no vuelven a ejecutar CI.

En **Settings → Pages → Build and deployment**, seleccionar **Deploy from a branch**,
rama `pages`, carpeta `/(root)`. La URL personalizada se configura en Settings como
`libertadcuantificada.com`; `CNAME` permite que GitHub la conserve en cada publicación.
El build no modifica DNS. El builder recibe el `base_url` de GitHub Pages como
`LIBERTAD_BASE_URL`, para que los snippets de inserción apunten al host configurado; los
enlaces internos siguen siendo relativos.

GitHub Pages no permite definir cabeceras HTTP por ruta. El Coq interactivo se carga y
verifica pruebas sin aislamiento de origen cruzado, pero el botón para interrumpir una
prueba larga queda deshabilitado: jsCoq requiere COOP/COEP para `SharedArrayBuffer`.

`publish_web.py` prepara un repositorio temporal con el contenido de `artifacts/web/` y
hace *force-push* a `pages`. CI lo ejecuta con `GITHUB_TOKEN`; manualmente requiere
`--allow-dirty` si hay cambios locales y `--skip-build` si el sitio ya se construyó.
