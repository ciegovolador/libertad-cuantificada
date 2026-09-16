# Changelog

Todos los cambios notables sobre la rama por defecto, con fecha. Formato
basado en [Keep a Changelog](https://keepachangelog.com/es/1.1.0/); las
versiones son etiquetas `git tag` cuando existen (el proyecto todavía no
parte de versiones formales — hasta entonces, el encabezado es el `HEAD`).

El paper, los `.v` y los laboratorios viven en `manuscript/`, `coq/` y
`artifacts/`; las auditorías de rigor quedan registradas en `reviews/`.

## HEAD (sin versionar)

### Añadido
- **Aislamiento COOP/COEP solo en `/coq/`** (`analysis/server_handler.py`):
  esa ruta se sirve como origen aislado (`Cross-Origin-Opener-Policy:
  same-origin` + `Cross-Origin-Embedder-Policy: require-corp`) para que el
  worker WASM de jsCoq tenga `SharedArrayBuffer` — antes registraba "interrupts
  disabled" en consola. Acotado a `/coq/` a propósito: el resto de páginas carga
  Google Fonts cross-origin y `require-corp` las bloquearía. Guardas
  `test_coq_served_with_sharedarraybuffer_isolation` /
  `test_non_coq_pages_are_not_isolation_capped` (esta última no vacua: si el
  header se filtrara fuera de `/coq/`, la fuente externa se rompe sin error).
- **Canary de despliegue** (`.github/workflows/ci.yml`): tras
  `deploy-production`, el job `canary` sondea la URL pública y exige 404
  temático + 5 activos core en 200 (paper.html, paper.pdf, coq/index.html,
  site.webmanifest, build.json). Se saltea con nota mientras el sitio nunca se
  haya publicado — un "canary OK" contra un host 404 sería la guarda vacua que
  este repo penaliza en otros lados.
- **Guarda de higiene de build** (`tests/test_build_hygiene.py`): tres
  contratos entre lo trackeado y git. (1) El sha que `build.json` declara debe
  resolverse a un commit real y alcanzable desde HEAD — un sha inventado,
  truncado o huérfano sería una mentira que un lector copia en un issue (la
  igualdad exacta con HEAD NO se exige: tras un merge de PR el sha embebido es
  el head pre-merge, un ancestro válido). (2) `git ls-files` e `.gitignore` no
  pueden discrepar: un trackeado que el ignore matchea es un "stop tracking
  regenerables" a medio hacer — `git clean -fxd` lo borraría. (3) Cada
  regenerable trackeado (`build.json`, `site.webmanifest`) nombra su builder en
  `analysis/`. Nació del incidente 2026-09-16: `build.json` commitado decía
  `a12ecf5` con HEAD en `a5437c1`.
- **actionlint en CI**: el job `lint-and-test` valida la estructura YAML de los
  workflows (indentación, claves desconocidas, typos de expresión) en cada push
  — un bloque `if:`/`run:` anidado como el del canary no debe esperar a que un
  deploy falle para destaparse.
- **404 con tema propio**: `artifacts/web/404.html` generado por
  `analysis/build_404.py` (misma tematización/nav que el resto del sitio).
  `serve_web.sh` ahora sirve a través de `analysis/server_handler.py`, que
  responde esa página (con estado 404 real y enlaces de salida) a cualquier
  ruta inexistente — antes era el texto plano de `http.server`.
- **`CHANGELOG.md`, `CONTRIBUTING.md`, `LICENSE` (CC BY 4.0)** y plantilla de
  issue de bug (`.github/ISSUE_TEMPLATE/bug.yml`).
- CLIs: `--help` y `--version` en `build_all.sh`; `--version` en
  `publish_web.py`.
- Guarda `tests/test_web_error_page.py`: el servidor local responde el 404
  temático (estado **y** cuerpo) a rutas inexistentes, y nunca vuelve al texto
  plano de `http.server`; verifica también los enlaces de la portada.
- **`build.json`** (`analysis/build_buildinfo.py`): sha git + fecha de build en
  `artifacts/web/build.json`. La portada lo muestra en el pie ("revisión …";
  guard `test_portada_revision_matches_build_json`), `serve_web.sh version` lo
  imprime, y queda servido como archivo estático.
- **`site.webmanifest`** (`analysis/build_manifest.py`): metadatos de app
  instalable, linkeado desde el layout (`template_base`) y cacheado por el SW
  (`test_manifest_is_linked_and_installed`). De paso, `og:site_name` en las
  metas de todas las páginas.
- **`CITATION.cff`** y sección "Cómo citar" (con BiBTeX) en el README — GitHub
  muestra la cita en la esquina del repo.
- `serve_web.sh` gana subcomandos `version`/`help` (la revisión sale del
  `build.json`).

### Cambiado
- README: bloque **"Ver el sitio en 1 minuto"** (`--html-only --skip-coq-web` +
  `serve_web.sh start`), y árbol/contexto actualizados.
- `analysis/README.md` refrescado: tabla fase→builders del orquestador, entradas
  nuevas (`server_handler`, `build_sw/build_buildinfo/build_manifest/build_404`,
  `build_orchestrator`), fila `template_base` corregida (ya no es "(deferred)"), y
  el consejo de servidor pasa a `serve_web.sh` (el 404 temático ahora existe).
- Conteos de assets del changelog ajustados (SW: 24 → **26** assets).
- Conteo canónico de teorías en la documentación (177 en `coq/theories/` + 37
  en `coq/theories_native/`; el showroom web expone 25). README actualizado con
  tabla de requisitos e instalación (`uv`, `pandoc`, `typst`, `node`, Chromium).
- Hero de la portada: link de descarga de `paper.pdf` (lo que el README ya
  prometía).

### Corregido
- Favicon 404 en las páginas Coq del navegador (el template del generador
  había dejado de emitir el link; ahora apunta a `../favicon.svg`).
- `build_all.sh` fallaba con `uv: command not found` (rotura real de CI) sin
  mensaje de prerequisito; `coq/check.sh` fallaba cripticamente si faltaba
  jsCoq. Ambos ahora hacen preflight con mensaje claro y código de salida.

## 2026-09-15

### Corregido (CI, guardas)
- Entrega web: `deploy-production` usa `publish_web.py --skip-build` sobre el
  artefacto ya construido (el job no instalaba `uv` y re-correr `build_all.sh`
  redaba el job).
- Guardas Coq en Rocq 9.1.1 + mathcomp: imagen `rocq-prover`, opam por env-var
  (`OPAMROOT`/`OPAMSWITCH`), shim `coqc → rocq compile`, `coq/site.css`
  bootstrapeado antes de la guarda de espejo.
- `build_sw.py` corre último en el orquestador (su hash de contenido debe
  cubrir todos los assets cacheados antes de regenerar).

## 2026-09-12

### Paper (+ Coq mecánico)
- **(H1) local es teorema**: la norma correcta, Banach sobre la bola, una
  hipótesis monótono-cocoerciva, `β` acotada, EMA.
- Infraestructura/Russia: repertorio simétrico compartido rompe la simetría;
  `T_c = σ_min(C)`; (H1) global falsa / local teorema; Teorema 1 bajo (H1-loc);
  K.8/K.10 (EMA con bloques simétricos, Jury vía Rayleigh).
- "Las dos libertades se encuentran en el juego": `γ_max (1 − |λ|_lenta) = η`;
  Jacobiano por diferencias finitas; §5 1(b) al día.
- Instrumento v3 (cultura transversal decae): punto fijo aislado, monotono,
  13/13 lecturas de Ap. J; la Reina Roja rotacional cuesta libertad-de-meta.
- Retardo y eje de signo: el retardo nunca desestabiliza el mismo signo en
  ninguna dimensión, con margen.
- TFC vectorial mecanizado (`segment_average` desde la regla de la cadena).
- Plan de división en dos papers, diferido con detalle.

## 2026-09-10

### Paper + Coq
- §1.1 deja de ser la cuarta copia del estado de (H1).
- (H1) sobre el mapa acoplado y (H4) lenta refutada, con su precio.
- Retracción disciplinada: una corrección que llega a un solo documento no es
  una retracción (ver `reviews/`).

### Diseño web
- FINDING-005/006: fuente `font-body` en botón close-welcome de la portada;
  `.solo-tabs` con wrap (overflow a 375px).

## 2026-08-21

Auditoría de coherencia del repo: liculpeza de caminos internos tras la
renumeración del paper, 15 entradas bibliográficas nuevas, aplicación de la
Proposición 10(i-bis), arreglos de verdad documental, 12 tests reparados
(nav/theme/BDD) y un bug vivo en levenshtein-lab.

## 2026-07

Plataforma web completa sobre el borrador del paper: paper interactivo
(búsqueda, modo oscuro), portada única con nav rail transversal, seis primeros
laboratorios (campo, S/C, persecución, continuación, juego lento, AC), mapa
conceptual y tabla periódica, Coq en el navegador (jsCoq/WASM), y la primera
mecanización de resultados del paper.