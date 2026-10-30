# Project: libertad

Shared substrate between **Claude Code** (terminal/IDE) and **Claude Science**
(web). Both operate on these files; git is the source of truth.

## Layout
- manuscript/   paper source (Markdown)
- analysis/     analysis scripts (Python/R)
- data/         inputs (raw/ is gitignored; keep provenance notes)
- artifacts/    figures/tables/reports exported from Claude Science
- .claude/skills/  portable skills (SKILL.md), auto-loaded by Claude Code

## Conventions
- Work in the `.md` sources. Do **not** build or regenerate the PDF (or run
  `analysis/build_pdf.py`) unless explicitly asked — the PDF is an on-demand artifact.
- Every figure/table is regenerable from analysis/ + data/.
- Cite real identifiers (DOIs, accessions); never recalled values.
- Keep AGENTS.md == CLAUDE.md (same content, two filenames).
- Outside the paper, cite the paper **by stable id**, never by a hand-typed number:
  `[Proposición 6][187a887c]` (8-hex id prefix, definitions generated) in NUCLEO.md and
  MAPA_CONCEPTUAL.md (labels re-synced by
  `analysis/build_result_registry.py` / `analysis/doc_refs.py`), `[[ref:<uuid>]]` in generated
  pages. Ids are in `manuscript/result-ids.json` (results, subsections, sections, Apéndice N
  items). See STYLE_GUIDE §XVI.
- **When a review/audit finds a gap — a missing proof, an unverified hypothesis, an
  unclosed condition like fast stability (la estabilidad rápida) — default to fixing the root cause, not to stating the
  gap more clearly.** A scope caveat ("this doesn't cover case X yet") is a fallback for
  when the real fix is out of scope for the current pass, not the first move. Example
  that set this rule: the 2026-07-28 coherence review flagged la estabilidad rápida as unclosed for real
  softmax attention; the fast fix was a disclaimer sentence at the top of §4.5, and the
  user held that edit specifically to work on closing la estabilidad rápida itself instead. Ask before
  falling back to a disclaimer if closing the root cause looks reachable.

## Token efficiency
lean-ctx has been **uninstalled**. Use native tools with these habits:
- **Read narrow**: `Read` with `offset`/`limit` for the section you need, not whole files. After
  an `Edit`, trust the harness's file-state tracking — don't re-read to verify.
- **Search, don't dump**: `Grep` with `-l` (names) or `-c` (counts) to locate; add `-n` + a small
  `head` only when you need lines. Use `Glob` to find files.
- **Filter shell output**: `git diff --stat` / `--name-only` / `--oneline` / `-p <path>` (never
  bare `git diff`); pipe `| head` / `| wc -l`; `grep -c`; `jq '.field'`; `du -sh`. Prefer
  `--quiet`/`--short`; avoid commands that print megabytes.
- **Offload big reads to subagents**: for search/review across many files, spawn **Explore** or a
  general-purpose agent — it reads in its own context and returns only the conclusion; the bulk
  never enters the main window.
- **Prune the thread**: `/compact` when it grows; keep durable facts in `NUCLEO.md` so they aren't
  re-derived.
- If you want an auditable helper later, prefer scoped open-source tools that **don't wrap the
  shell or proxy API traffic** (e.g. Serena/LSP for code, ast-grep, repomix) — never a global
  shell interceptor.

## Connectors (MCP)
See .mcp.json — project-scoped MCP servers auto-load in Claude Code.
Add more with:  claude mcp add <name> --scope project -- <command>

## Design System
Always read DESIGN.md before making any visual or UI decisions in `artifacts/web/`.
Font choices, colors, and aesthetic direction for the labs and book are defined
there — the paper itself (`manuscript/paper.md`/`artifacts/paper.pdf`) is explicitly
out of scope for DESIGN.md and keeps its own existing typesetting. Do not deviate
from DESIGN.md without explicit user approval. In QA mode, flag any lab HTML that
still uses the old `-apple-system` font stack or a rust-only color scheme instead of
the 3-accent system.

## graphify

This project has a knowledge graph at graphify-out/ with god nodes, community structure, and cross-file relationships.

Rules:
- For codebase questions, first run `graphify query "<question>"` when graphify-out/graph.json exists. Use `graphify path "<A>" "<B>"` for relationships and `graphify explain "<concept>"` for focused concepts. These return a scoped subgraph, usually much smaller than GRAPH_REPORT.md or raw grep output.
- If graphify-out/wiki/index.md exists, use it for broad navigation instead of raw source browsing.
- Read graphify-out/GRAPH_REPORT.md only for broad architecture review or when query/path/explain do not surface enough context.
- After modifying code, run `graphify update .` to keep the graph current (AST-only, no API cost).

## Coq Interactive (WASM)

The `artifacts/web/coq/` directory contains an interactive Coq environment running in the browser via **jsCoq** (Coq compiled to WebAssembly).

### Dependency-free WASM path (recommended)

No native `coqc` or `opam` installation required. The WASM bundle is regenerable
via `./analysis/build_all.sh` (or the `build_coq_web.py` step alone) — it is
gitignored, not committed, so it must be built once before serving locally:

```bash
# Just serve the artifacts/web/coq/ directory
cd artifacts/web/coq && python3 -m http.server 8080
# Open http://localhost:8080
```

Or use the project's build script (which handles the jsCoq npm dependencies):

```bash
./analysis/build_all.sh --skip-coq-web  # skip Coq (faster)
./analysis/build_all.sh  # includes Coq (requires Node/npm for jsCoq)
```

The `build_coq_web.py` script:
1. Runs `npm install` in `wasm/` (installs jsCoq ~140MB) if it is not there yet
2. Compiles `.v` files from `coq/theories/` to jsCoq format
3. Outputs to `artifacts/web/coq/`

### Native Coq path (optional, for development)

If you want to verify proofs natively before browser testing:

```bash
# Requires opam + coq (Coq 8.17+)
cd coq && ./check.sh theories/MyTheorem.v
```

The WASM bundle in `artifacts/web/coq/` is the **canonical artifact** — it works offline, requires no native toolchain, and is what readers interact with. Native `coqc` is only for author-time proof development.

### Los archivos `.v` deben ser AUTOCONTENIDOS

`check.sh` **inlinea el codigo fuente** de las dependencias `Require Import Libertad.*`;
`coqc` nativo **enlaza `.vo`**, y `Require Import` **no re-exporta** lo que el modulo
importado a su vez importo (eso pediria `Require Export`). Por eso los dos checkers
discrepan exactamente en la autocontencion, y por eso un archivo puede verificar bajo
`check.sh` usando nombres que nunca declaro.

**Regla**: cada `.v` declara `Require Import` de **todo** lo que usa — `Reals`, `Lra`,
`Lia`, y cada modulo `Libertad.*` del que toma un simbolo — aunque "ya funcione".

**El peligro real no es el error ruidoso.** Un import faltante cuyo nombre **tambien
existe en la stdlib** no falla: resuelve al simbolo equivocado. `SymmetricPairsAlwaysRotate.v`
usaba `disc` de `RotationRequiresOppositeSigns.v` sin importarlo, y `Coq.Reals.Rtopology`
tambien define `disc` — bajo `check.sh` resolvia al del proyecto, bajo `coqc` al de la
stdlib: **el mismo archivo, el mismo script de prueba, otro objeto matematico segun el
toolchain**. Cuando un nombre puede colisionar, importar el modulo que lo define
**despues** de `Reals`, para que la definicion del proyecto sea la que sombrea.

**Guarda mecanica**: `tests/test_coq_native_build.py` compila las 237 teorias de
`coq/theories/` con `coqc` nativo en el orden de `_CoqProject` (y las 46 de
`coq/theories_native/` por `_CoqProject.native`) y falla si alguna no es autocontenida. Se saltea sola
si `coqc` no esta disponible (es herramienta de tiempo de autor; el bundle WASM sigue
siendo el artefacto canonico). `test_coq_check.py` pregunta *"¿demuestra?"*; esta pregunta
*"¿demuestra lo que dice, con lo que declara?"* — no se sustituyen.

**Guarda de las guardas**: `tests/test_guards_are_healthy.py`. El 2026-09-05 se
encontraron **tres** defectos en un dia y **ninguno estaba en la matematica** — los tres
estaban en la maquinaria que deberia detectar defectos: la suite entera no corria (un
`import torch` sin guardar abortaba la COLECCION), el checker de Coq reportaba 38 fallos
espurios bajo contencion, y 47 archivos no eran autocontenidos. La causa comun es
**bookkeeping entre el trabajo y lo que revisa el trabajo**, asi que esa capa tambien se
verifica: todo `.v` esta en `_CoqProject` (fallo que este proyecto redescubrio tres
veces), `_CoqProject` no tiene entradas fantasma, todo `.v` **de `coq/theories/`** tiene fila en
`TEST_SUMMARY.md` —**el bloque nativo NO esta cubierto**: 30 de sus 46 archivos no tienen
fila, y la guarda mira solo `coq/theories/`, asi que la frase «todo `.v`» era falsa como
estaba escrita (encontrado en la revision independiente del 2026-09-25), y todo modulo de `tests/` es importable. Las cuatro comprobaciones se
verificaron **no vacuas** inyectando el defecto correspondiente. Son baratas a proposito:
las guardas caras (`test_coq_check.py`, `test_coq_native_build.py`) no valen nada si un
descuido de registro hace que no se ejecuten o que no vean un archivo.

**Corrida autoritativa**: `LIBERTAD_REQUIRE_COQ=1 .venv/bin/pytest tests/`, con `.venv` preparado como dice `CONTRIBUTING.md` («Cómo correr la suite»; extras `dev,models,web`). Las dos guardas caras de
Coq (`test_coq_check.py`, `test_coq_native_build.py`) se **saltean** si falta su toolchain
—`npx`/`wasm/node_modules` una, `coqc` de opam la otra—, y eso es **todo entorno salvo una
laptop de autor**: el job general de CI instala pip y npm, no opam (sólo el job
`coq-guards` instala opam y corre con la variable). Sin la variable, las dos se evaluan como
una pantalla de `s` y `pytest` igual dice que paso todo — que es exactamente el fallo
«una guarda vacia se lee como seguridad», a escala de suite. Con `LIBERTAD_REQUIRE_COQ=1`
la ausencia del toolchain pasa a ser **fallo**, no salteo. Usarla siempre que se vaya a
**confiar** en el resultado (release, pre-merge, cierre de sesion). Sin la variable el
comportamiento es el de antes.

**Y una segunda variable, por el mismo motivo**: `LIBERTAD_REQUIRE_LIFEGPT=1`.
`tests/test_lifegpt_probe.py` se saltea a **nivel de modulo** cuando falta el checkpoint de
LifeGPT (~51 MB, artefacto externo), y ese unico `s` esconde **diez** funciones de prueba —
las que re-derivan los numeros del Apendice F.6.1, que sin ellas se comparan solo contra el
JSON commiteado, que nada regenera. O sea: «4 salteados» en la corrida autoritativa son en
realidad **13 pruebas** que no corrieron. El modulo ya trae la variable; lo que faltaba era
decir cuando usarla. **Usarla siempre que se vaya a confiar en F.6.1**, igual que
`LIBERTAD_REQUIRE_COQ=1` para Coq. Sin el checkpoint en disco la corrida con la variable
**falla**, y eso es lo correcto: un numero del paper sin su re-derivacion es una afirmacion,
no una medicion.

Corrida autoritativa completa, entonces:

```bash
LIBERTAD_REQUIRE_COQ=1 LIBERTAD_REQUIRE_LIFEGPT=1 .venv/bin/pytest tests/
```


**Colisiones con la stdlib**: `coq/known-stdlib-collisions.txt` +
`tests/test_stdlib_name_collisions.py`. Varios identificadores del proyecto tambien existen en
la stdlib de Coq (`C1`, `disc`, `sum`, …; la lista al dia es el registro, no esta linea). `disc` ya causo el
dano: bajo `check.sh` resolvia al del proyecto y bajo `coqc` al de la stdlib — **otro objeto
matematico segun el toolchain**. Ese se atrapo solo porque los tipos no coincidian; **una
colision con firma compatible compilaria limpio en las dos rutas y demostraria otra cosa, sin
error en ningun lado**. Como el caso peligroso es indetectable a posteriori, la guarda ataca
antes: enumera todo identificador de nivel superior, le pide a Coq `Locate` con **solo** la
stdlib cargada, y exige que toda colision este reconocida a proposito en el registro. Una
colision nueva llega como test rojo con una decision que tomar. **Y el caso peligroso ya no es indetectable**: `test_colliding_names_resolve_to_the_project_not_the_stdlib` le pregunta a Coq, para cada archivo y en **su propio entorno**, a que resuelve cada nombre en colision, y exige `Libertad.*`. Mira la **resolucion**, no si tipa — asi que atrapa el caso de firma compatible, que compila limpio y demostraria otra cosa. Verificado no vacuo con un archivo que **compila sin errores** usando el `disc` de la stdlib. Alcance: nombres de 3+ caracteres; `V`/`F`/`C1`/`E1` quedan fuera porque son binders locales y `Locate` al final del archivo no ve el scope de dentro de una prueba —renombrar, o reconocerla e
importar el modulo que la define **despues** de `Reals` para que sombree— en vez de llegar
sin que nadie la vea. Tambien falla si el registro tiene entradas obsoletas, para que no se
vuelva folklore.

**Build en frio**: en la corrida autoritativa (`LIBERTAD_REQUIRE_COQ=1`)
`test_coq_native_build.py` borra los `.vo` antes de compilar. `coqc` enlaza los `.vo` que
encuentra, asi que un archivo puede pasar contra una dependencia compilada **vieja** y fallar
desde un clon limpio — que es el estado en el que un lector empieza. Por defecto queda
incremental (rapido); en autoritativa se verifica el build desde cero.

**Colisiones dentro del proyecto**: `coq/known-duplicate-names.txt` — cientos de identificadores
de nivel superior estan definidos en mas de un modulo (la lista, con sus duenos, es el registro). `C1` vale **0** en un modulo, **1** en
otro y **-1** en un tercero; un archivo que importe dos se queda con el ultimo, en silencio.
Misma forma que el incidente `disc`, pero la definicion equivocada viene de **adentro**, asi
que el registro de la stdlib no la ve y `coqc` no protesta cuando los tipos coinciden. Buena
parte de la duplicacion es **deliberada** (los primitivos vectoriales `vadd`/`vsub`/`nsq`/…
se re-derivan localmente justo para no importar un modulo cuyo `Vec`/`dotp` colisionaria), asi
que la regla no es «nunca duplicar» sino **«nunca duplicar por accidente»**. El registro guarda
**nombre + duenos**: reconocer solo el nombre dejaba que un modulo nuevo empezara a definir un
nombre ya conocido sin que nadie se enterara (demostrado con `detJ`), asi que un cambio en el
conjunto de duenos falla hasta re-reconocerse.

### Dos hábitos de Coq que costaron horas

**`Error: No such goal.` no es un lema que falta: es que la táctica anterior ya cerró el
objetivo.** Causas vistas todas en un mismo archivo (2026-09-10): `rewrite H1, H2.` reduce a
`x = x` y cierra por su reflexividad interna, dejando sin nada al `ring` que sigue; `field`
a veces descarga su propia condición lateral y a veces no, según el lema; y —la más
traicionera— **`lra`/`nra` usan hipótesis del contexto en silencio**, de modo que un objetivo
que parecía inalcanzable se cierra solo y rompe el paso siguiente.

*Hábito*: cerrar una rama con **una cadena** (`repeat split; try lra; try nra`) en vez de con
una secuencia de oraciones. Una cadena no puede dejar un paso colgado, y es robusta a que una
táctica resulte más fuerte de lo previsto, que es la variable real. *Cuando igual pasa*:
bisecar el archivo —escribir la primera mitad en un `.v` temporal **dentro de
`coq/theories/`** para que resuelva el `-Q`— y compilar; tres compilaciones lo localizan y
adivinar no, porque el error no nombra línea.

**Mecanizar una afirmación es una prueba de la afirmación, no sólo de la mecanización.** Si
una prueba no cierra, releer el enunciado antes de reescribir el script. El caso que fijó la
regla: el paper afirmaba «existe un cambio de unidades que simetriza $J$ **syss** $bc>0$» y
§6.4 lo marcaba ⊢; al ir a verificar la marca, **ningún archivo lo enunciaba**, y al
mecanizarlo no cerraba —porque es **falso** en $b=c=0$, donde $J$ ya es simétrica—. La
resistencia a mecanizar era evidencia sobre la matemática.

**Y cuando una cautela resulta necesaria, poner su contraejemplo DENTRO del archivo.** Una
disyunción que sólo vive en prosa se lee como cautela decorativa y una limpieza futura la
poda. `DiagonalGaugeSymmetrization.v` lleva `old_biconditional_is_false`, que exhibe el caso
que rompe la versión vieja: ahora podar la disyunción **rompe la compilación**. Hacerlo
siempre que una condición de alcance cargue peso y no sea obvia.

### Coq verification table

Two tables, two jobs. The paper's **per-result partition** (one row per numbered result,
with its ⊢/◐/∅ mark and the missing link where there is one) is **Apéndice O** of
`manuscript/paper.md`; §6.4 carries only the Coq counts and the per-glyph row counts, which
`tests/test_coq_table_drift.py::test_64_summary_counts_match_the_table` derives from Apéndice
O (moved out of the body on 2026-10-13, when it had grown to 29% of it). The **file-by-file**
detail lives in `sources/coq-verification-table.md`. Per STYLE_GUIDE.md §VIII (no internal file
paths in finished prose), the paper never names that file in its own text.

## Web preview server

Serving the site (`artifacts/web/`) is done with `analysis/serve_web.sh`, never
a hand-rolled one-liner:

```bash
analysis/serve_web.sh start [PORT]     # default 3000; kill-first, detached
analysis/serve_web.sh status [PORT]
analysis/serve_web.sh restart [PORT]   # stop + start
analysis/serve_web.sh stop [PORT]
```

`PORT` may also be given as an env var. Logs → `/tmp/libertad-web-<PORT>.log`,
pidfile → `/tmp/libertad-web-<PORT>.pid`.

Why it exists (incident 2026-09-07): the dev server was once started ad-hoc as
`setsid python3 -m http.server 3000 ... & echo $! > /tmp/opencode/http3000.pid`.
Two compounding bugs followed: `$!` records the PID of the `setsid` *wrapper*,
which exits immediately, so the pidfile pointed at a dead process while the real
listener kept the port; and swapping the one-liner later dropped the
`pkill`-first step that used to precede it. Result: a later
`python3 -m http.server 3000` failed with "Address already in use" by a server
whose PID nobody had recorded — and `kill $(cat pidfile)` couldn't find it.
`serve_web.sh` resolves the actual listening PID via `ss`, always resets before
start, and writes a pidfile that matches the listener. Never start the server
with bare `setsid`/`nohup` + `$!`; use the script.

## Web theme & regeneration discipline

- **One theme source**: `analysis/lab_theme.py` (tokens in `CSS_THEME`, nav+tour,
  `REGISTER_CSS`, `STATION_CSS`). Pages never carry theme decisions — `template_base`
  injects `REGISTER_CSS` + `STATION_CSS` on every lab/reference page; `site.css`
  mirrors only the token/nav set (parity-guarded by `tests/test_lab_theme.py`;
  the nav rail section must also live VERBATIM in both mirror files —
  `test_site_css_nav_block_mirrors_nav_css`, added 2026-09-10 after the mirror
  drifted to a pre-Exposición 48px/round-dot rail that silently won the cascade
  on labs and reference pages alike).
- **If a lab "looks old"**, in order: (1) `sha256sum` the served `site.css` + page
  vs the files in `artifacts/web/` — both `http.3000`/`:3100` must match disk;
  (2) confirm the service worker actually **installs**: a dead SW (see the
  2026-09-07/09-10 incident note) serves nothing and looks identical to the right
  state on disk — `node --check artifacts/web/sw.js` + its guard cover this;
  otherwise close **all** `localhost:3000` tabs or DevTools → Application →
  Unregister (the SW self-heals within one reload, `self.skipWaiting()` +
  `clients.claim()` already in the template); (3) then fix the layer in
  `lab_theme.py`, **never** paste a per-page theme override into a lab build
  script. Past the guards: token **sets** in sync ≠ token **usage** — a design
  change that re-roles a color must be checked against the variables the lab
  chrome actually consumes (`--accent`, not the portada-only `--primary`); the
  recurring "labs look old" reports of 09-07→09-10 trace to both failure modes.
- **Regenerate the SW last**, after any change to a cached asset:
  `python3 analysis/build_sw.py`. `SW_VERSION` is a content hash of the
  `STATIC_ASSETS`; the guard `test_sw_version_matches_current_assets` fails the
  suite if the SW falls out of date. **Themed assets are network-first with
  offline cache fallback** (never cache-first): a stale SW cannot pin an old
  theme. `site.css` is linked as `site.css?v=<content-hash>` (`lab_theme`
  `site_css_href`), so even an inert SW cache key misses the new URL and the
  browser fetches the current css. And `test_sw_js_is_valid_javascript` asserts
  the built `sw.js` parses (`node --check` + quoted-`SW_VERSION` shape), so a
  malformed injection fails the suite instead of a silently dead worker.
- `STATION_CSS` is the Exposición skin for the shared lab component vocabulary
  (tabs/panels/readouts/tables/controls/chips/verdict/canvas). If a component
  still looks pre-register, add/override its selector **here**, not per-lab.
- 2026-09-09 (twice-reported "labs look old"): the real gaps were a stale `sw.js`
  pinning pre-migration `site.css` cache-first, and the register being portada-only.
  Both are structural now: SW hash guard + centralized register/station layers.
- 2026-09-10 (root cause of the recurring "labs look old"): two compounding
  failures, neither visible to the suites of the day. (a) `build_sw.py` injected
  the content hash **unquoted** since the hash-versioning landed 09-07 —
  `const SW_VERSION = 21c2d19622;` is invalid JS, so `register()` died with
  "script evaluation failed" and the SW never existed; the hash guard compared
  strings, never parseability. (b) The K3 dark lead (monte green on `--primary`)
  reached only the portada — lab chrome runs on `--accent`, which stayed barro in
  dark. Fixes: `build_sw.py` quotes the hash (+ `test_sw_js_is_valid_javascript`);
  dark `--accent` follows the K3 primary (`#a8b78c`/`#252e1e`/`#141c0e`) in
  `lab_theme.CSS_THEME` + mirrored `site.css`/`coq/site.css`.
