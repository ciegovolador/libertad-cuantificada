# Changelog

Todos los cambios notables sobre la rama por defecto, con fecha. Formato
basado en [Keep a Changelog](https://keepachangelog.com/es/1.1.0/); las
versiones son etiquetas `git tag` cuando existen (el proyecto todavía no
parte de versiones formales — hasta entonces, el encabezado es el `HEAD`).

El paper, los `.v` y los laboratorios viven en `manuscript/`, `coq/` y
`artifacts/`; las auditorías de rigor quedan registradas en `reviews/`.

## HEAD (sin versionar)

### Añadido
- **El Teorema 1 tiene instancia sobre `F` mismo, y el delta con Mazumdar–Ratliff–Sastry es un enunciado**
  (2026-10-01). Tres obstrucciones estructurales, cada una con reparación exacta:
  (1) con `W_v` singular, `ℓ·(βp+λ'p')` se conserva para todo `ℓ ∈ ker W_vᵀ`, así que
  `ρ(D_xF)<1` es imposible en el espacio entero —junto con el congelamiento a `W_v`
  inyectiva, «ρ<1» y «J≠0» nunca valen a la vez— y la estabilidad rápida se enuncia
  **relativa a la hoja**, que no depende de θ; (2) **Proposición 23**: con reglas
  factorizadas `(W_q,W_k)` la valencia es de grado 2 y en todo estacionario
  `f''(1) = −4 Var_w(α)/T²` sobre el rayo de escala, luego **ningún estacionario no
  trivial es Nash miope**, en ningún estado; (3) aprender el invariante de gauge
  `A = W_qᵀW_k` (grado 1) quita la silla y el gauge, y con él el Teorema 1(i) tiene una
  instancia **medida** sobre `F` con EMA vivas y atención blanda. `ScaleRayNoMyopicNash.v`
  (27 `Qed`), `analysis/scale_ray_no_nash_probe.py`, `tests/test_scale_ray_no_nash_probe.py`,
  `sources/rayo-de-escala-sin-nash-miope-2026-10-01.md`.
- **El juego lento de reglas está congelado sobre el mapa acoplado `F`, y se sabe
  por qué** (2026-09-24/25). En todo punto fijo de `F` con `W_v` inyectiva el campo
  lento miope se anula —el *teacher* iguala al jugador, el término de
  auto-destilación se cancela para **todo** `λ'`, y la condición colapsa a `b=0`,
  que con `b = W_v⟨e⟩_w` mata a la vez los dos gradientes lentos—, luego `J=0` y el
  cruce de Hopf del Apéndice K.1 **no tiene instancia** ahí.
  `SlowRuleGameFrozenAtFastEquilibrium.v` (17 `Qed`).
  **La causa es el orden del momento** (`MomentOrderDecidesTheSlowField.v`, 8 `Qed`):
  muere exactamente el acoplamiento **lineal homogéneo** en `e` —clasificación
  completa por argumento de anulador—, y la parametrización de la atención acopla
  sólo a ese primer momento. Corolario del reparto: la **estabilidad** rápida la
  decide el **segundo** momento, así que las dos escalas leen momentos distintos de
  la misma distribución.
- **La cláusula de existencia de la estabilidad rápida, sobre `F` y en general**
  (`FastEquilibriumNeedsOriginInHull.v`, 16 `Qed`): un equilibrio rápido exhibe el
  origen en el casco convexo de las regiones, y una dirección separadora **certifica
  que no hay equilibrio** — un tercer modo de fallo, por **ausencia**. Además, el
  conjunto de equilibrios **no depende del canal de valor**, lo que reparte de nuevo
  las tres cláusulas: existencia y unicidad no dependen de `V`, sólo la estabilidad.
- **La librería de Fourier-Walsh finito, y con ella la Proposición 21 en general `n`**
  (`FourierWalshGeneralN.v`, 21 `Qed`): (i) la identidad del operador de ruido para
  todo `n`, `U` y vector de signos; (ii) las reglas lineales sobreviven sin umbral de
  temperatura; (iii) en forma **cuantitativa**, más fuerte que el «existe `T`
  suficientemente grande» del enunciado. **El Corolario 6 NO pasa a ⊢** —una primera versión de
  esta entrada lo afirmaba y era falso—: su demostración aplica 21(iii) directamente a $g$, y el
  paso combinatorio de (iii) sigue ∅, así que el corolario queda ◐ con la instancia Regla 30
  ⊢. Lo que se cerró es su insumo, 21(i)/(ii) en general $n$.
- **La Observación 16, cerrada** (`CharacterCovarianceUnderAttention.v`,
  `DiscreteDerivativeFromCovariance.v`, `Observacion16ClosedForm.v`): la covarianza
  de dos caracteres bajo la medida de atención, la instancia del *singleton* con sus
  dos mitades, y el ensamblaje por linealidad. **La derivada discreta no se postula:
  sale de una cancelación exacta.** La fila pasa de ∅ a ⊢.
- **Proposición 22** (la temperatura crítica de una identidad compartida): promovida
  de celda de tabla a resultado numerado, con ancla estable y las cuatro partes ⊢.
- `STYLE_GUIDE.md` **§IX-bis** (contra la auto-demolición): conservar toda oración
  que nombre lo que NO está probado; borrar toda oración que CALIFIQUE lo que sí.

### Corregido
- **Nueve tablas se renderizaban rotas**: dieciocho filas llevaban `|` sin escapar
  dentro de matemática (`$|\lambda|=1$` parsea como tres celdas), incluidas siete del
  ledger §6.4 y cinco de las tablas de falsabilidad de §5. Reescrito a
  `\vert`/`\Vert`; 28/28 tablas consistentes.
- **Un número del cuerpo falsado por su propia tabla**: el «desvío de tasa 2–11 %» de
  §4.6/Apéndice J excluía en silencio la fila de margen espectral más chico, que da
  **55 %**. Ahora se declara, con su mecanismo.
- **Cero referencias de conectoma** en la bibliografía pese a citar sus datos:
  añadidas con DOI (Winding 2023; Berg 2026 / MaleCNS v1.0; Cook 2019).
  Bibliografía 154→158 (la tercera tanda añade Wolfram 1983, *Statistical mechanics of
  cellular automata*, doi:10.1103/RevModPhys.55.601, verificado contra Crossref: la cita
  «(Wolfram, 1983)» del cuerpo no resolvía contra ninguna entrada). Y los guiones de conectoma, ausentes del Material
  suplementario, ahora listados —con el alcance honesto: el conectoma entra sólo
  como matriz de repertorio, no se predice ninguna observable del animal.
- **Tres cifras sin fuente regenerable** (margen de conservadurismo sobre las 256
  reglas elementales) borradas: ningún guión las produce y contradecían el cartel
  «todo número es regenerable» de su propia subsección.
- Dos concesiones del paper que su **propio ledger refuta** —el resumen llamando
  «aproximación estocástica importada» a un puente que K.12 declara autocontenido, y
  K.14 diciendo que un resultado suyo ⊢ «exige el teorema de Taylor»—, el signo
  invertido de la última oración de §7, y la obstrucción de gauge que no aparecía en
  ninguna de las ~2.000 líneas del Apéndice K. Detalle en
  `reviews/revision-multifrente-2026-09-24-25.md`.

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
- **la estabilidad rápida local es teorema**: la norma correcta, Banach sobre la bola, una
  hipótesis monótono-cocoerciva, `β` acotada, EMA.
- Infraestructura/Russia: repertorio simétrico compartido rompe la simetría;
  `T_c = σ_min(C)`; la estabilidad rápida global falsa / local teorema; Teorema 1 bajo la estabilidad rápida local;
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
- §1.1 deja de ser la cuarta copia del estado de la estabilidad rápida.
- la estabilidad rápida sobre el mapa acoplado y la acotación casi segura lenta refutada, con su precio.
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