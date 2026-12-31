# Libertad cuantificada y reglas de autómatas

<!-- tesis: la fuente única; analysis/build_volumes_web.py la copia a serie.html -->
**La tesis.** La libertad es la derivada del vínculo entre una persona y su entorno, leída desde
ella. Esa derivada tiene dos partes: una es la forma de un paisaje, con pozos y lomas; la otra es la
semilla de un giro que ningún paisaje produce. Un autómata la muestra a escala: si una regla lee con
algo de duda, su lectura depende de cada celda según el promedio de cuánto cambia la regla al dar
vuelta esa celda.
<!-- /tesis -->

**Cómo se mide.** Las dos libertades son dos lecturas de esa derivada, no sus dos partes. Ser libre no es que nada lo frene a uno: es que el propio esfuerzo cambie
algo, y poder seguir siendo uno mismo mientras tanto. Las dos cosas se miden, y ninguna se lee
mirando hacia adentro: la primera se mide empujando y observando cómo responde el entorno; la
segunda, perturbando una vez y esperando a ver si uno vuelve. La manera en que alguien
reparte su atención se modela con la misma fórmula de atención de los modelos de lenguaje
actuales, y un autómata celular como el Juego de la Vida es esa misma fórmula llevada a «todo o
nada».

## Por dónde empezar

1. **La serie**: <!--#volumes_es-->nueve<!--/#--> volúmenes cortos, de una sentada cada uno, que se leen en orden. Cada uno
   agrega una sola idea a la del anterior y, a la vez, se lee solo: repite lo que usa.
   1. [volumen 1, *La libertad no se siente; se mide*][v:dee69cb0]: la primera libertad es una pendiente, y se mide empujando.
   2. [volumen 2, *Seguir siendo uno mismo*][v:5e21a45c]: la segunda es un factor, y se mide perturbando una vez y esperando.
   3. [volumen 3, *Identidad y cultura*][v:7c108629]: cuánto de una persona adopta su grupo, y cuánto dura.
   4. [volumen 4, *La carrera de las reglas*][v:90e04893]: dos jugadores corrigen sus reglas; en el límite de correcciones chicas, tres destinos posibles.
   5. [volumen 5, *La Reina Roja de las reglas*][v:ef502799]: el giro de esas reglas, su causa, su velocidad y su medida.
   6. [volumen 6, *La atención tiene energía libre*][v:e4265d85]: una persona cuya conducta es una atención, y cuándo llega.
   7. [volumen 7, *Empujar una regla*][v:8b1b0f28]: la atención leyendo la regla de un autómata, y su respuesta a un empujón.
   8. [volumen 8, *Reglas que sobreviven al calor*][v:46cbea25]: cuánta temperatura aguanta esa lectura redondeada.
   9. [volumen 9, *El peso de la clave correcta*][v:94a8b2bf]: el peso que pierde la clave correcta, al sortear y en una red entrenada.

   Falta un volumen, *Dos jugadores, una energía libre*: su resultado central está demostrado en el
   paper y espera a estar verificado en Coq entero; hoy lo está en parte. La [guía de lectura](manuscript/GUIA_DE_LECTURA.md) da la tabla que
   traduce los nombres de la serie a los del paper.
2. **El paper** ([`manuscript/paper.md`](manuscript/paper.md), el texto fuente en Markdown): la
   referencia completa, con todas las demostraciones, el registro de verificación resultado por
   resultado y los problemas abiertos. El Resumen y la Introducción se leen sin conocimientos
   previos; el resto es el desarrollo formal.
3. **El sitio**: la portada lleva por una ruta de laboratorios interactivos, cada uno con una
   idea del paper. No está en el repositorio —se genera—: con
   `./analysis/build_all.sh --html-only --skip-coq-web` y `analysis/serve_web.sh start 3000`
   queda en <http://localhost:3000> (requisitos más abajo). El PDF (`artifacts/paper.pdf`)
   también se genera, con `./analysis/build_all.sh`.
4. **La verificación** ([`coq/`](coq/README.md)): las demostraciones mecanizadas —Coq es un
   programa que revisa una demostración matemática paso a paso—, también ejecutables en el
   navegador una vez construido el sitio.

**Para orientarse en el paper**, que es largo: la
[guía de lectura](manuscript/GUIA_DE_LECTURA.md), una página con las siete palabras que hay
que saber, tres caminos de lectura y qué significan las marcas ⊢, ◐ y ∅.

Los demás archivos de la raíz —planes, registros de sesión, revisiones viejas, `NUCLEO.md`—
son de trabajo interno; la sección «Estructura del repositorio» dice qué es cada uno.

## Las capas: la hoja de ruta

El trabajo se publica en cuatro capas, como un curso con niveles. Cada capa tiene sus textos y sus
laboratorios.

| Capa | Textos | Laboratorios | Estado |
|---|---|---|---|
| 1. Divulgación | notas para el público general | laboratorios de divulgación | por escribir |
| 2. Introductoria | los <!--#volumes_es-->nueve<!--/#--> volúmenes de la serie | laboratorios introductorios | textos escritos; laboratorios por escribir |
| 3. Académica | el paper | laboratorios académicos | escrita |
| 4. Datos duros | Coq y el código | demostraciones y software real | escrita |

La regla de dependencia sale de la arquitectura de software. Una capa cita sólo a la que tiene
inmediatamente debajo, y nunca a una de arriba. Así, la serie remite al paper, el paper a Coq y al
código, y ninguna capa inferior nombra a una superior: el paper no nombra la serie. Quien quiere
refutar una afirmación baja una capa por vez, hasta la demostración.

En la serie van primero los volúmenes de las dos libertades, que son las dos lecturas de esa derivada
que el paper mide, con el campo de Lewin del que nacen. Los que siguen son el segundo hilo: las reglas,
que dan las imágenes de la tesis (el paisaje y el giro), y los autómatas, que la muestran a escala. Qué volumen lleva cada idea de origen lo dice la estrategia editorial, en «Las raíces y el
peso».

Cada laboratorio pertenece a una capa (`layer` en `analysis/nav_map.py`). Los hechos hasta hoy son
académicos, y el Coq interactivo es de datos duros; los introductorios y los de divulgación están
por escribir.

## Qué afirma, con un poco más de detalle

Un jugador está acoplado a su entorno, que puede ser inerte o, él mismo, otro jugador que
también reescribe sus reglas. Cada uno tiene su propia subjetividad `S` (lo que quiere y lo
que necesita) sobre sus condiciones `C` (cómo reconoce cada región del entorno). La libertad tiene dos componentes
medibles, cada una con su umbral:

- la **libertad-de-meta** `1-γ` (¿puede el jugador cambiar el mundo?), donde `γ` es cuánto más
  se aleja la meta por cada empujón extra suyo: no se ve a esfuerzo constante, sólo sondeando;
- la **libertad-de-continuación** (¿puede seguir siendo uno mismo mientras lo intenta?): si su
  estado se preserva, se disuelve o explota. Alrededor de una identidad ya formada se decide con el
  radio espectral, la tasa a la que una perturbación crece o se apaga: por debajo de 1 la identidad
  resiste, y lo que le falta para llegar a 1 es su margen de continuación.

Cuando además cambian
las reglas aparece un "juego lento" de reglas con su propio criterio local de estabilidad,
condicional a que la dinámica rápida —la de los estados, con las
reglas quietas— se estabilice cerca del equilibrio: es el aparato que mide las dos
libertades en ese régimen, no una tercera. El problema abierto central —esa
estabilidad rápida para la atención *softmax* sin restricciones, con los dos jugadores
acoplados— queda nombrado como tal.

Un segundo hilo instancia el marco en **reglas de autómatas celulares**. Un autómata celular
clásico es el límite de temperatura cero de la atención, con el estado reemplazado por la
conducta (verificado en Coq para todo autómata, y en particular para el Juego de la Vida sobre
el plano infinito). El puente no necesita que cada vecindario tenga su propia dirección
ortogonal: vale para toda regla cuando cada clave se parece más a sí misma que a cualquier otra,
y esa diferencia fija a qué velocidad la atención se endurece. Lo que el autómata comparte con
el cuerpo es la lectura de la atención, no la actualización, así que lo que pasa de un lado al
otro es lo que depende sólo de esa lectura. Con claves en los vértices de un cubo, la
temperatura actúa como el operador de ruido de Boole. Con eso se leen desde la atención dos
resultados de Weinberger y Shayevitz (2018/19): las reglas que son un carácter con signo se
recuperan a toda temperatura, y las separables por coordenada, con el factor restante no
balanceado ni constante, fallan en algún vecindario a temperatura alta. Además, la respuesta de la
conducta a un empujón de la consulta es la derivada discreta de la regla, suavizada, que voltear
un bit determina (verificado en Coq). La clasificación general sigue abierta.

La serie es la capa introductoria; `manuscript/paper.md`, la académica, es la referencia completa de
la que sale; `coq/` y `analysis/` son los datos duros. `sources/`, `NUCLEO.md` y
`MAPA_CONCEPTUAL.md` son material de trabajo, fuera de las capas.

## Construir y ver el sitio

### Requisitos

| Herramienta | Para qué | Instalación |
|---|---|---|
| `uv` | crear el `.venv` de Python (dependencias de `analysis/pyproject.toml`, con pytest) | `curl -LsSf https://astral.sh/uv/install.sh \| sh` — si falta, `build_all.sh` falla al primer paso |
| `python3` | scripts de análisis y builders | sistema |
| `node`/`npm` | KaTeX (fórmulas renderizadas del lado del servidor), jsCoq (páginas Coq interactivas) | sistema u `nvm` |
| `pandoc`, `typst` | pipeline del PDF (`paper.pdf`) | binarios standalone (ver `analysis/README.md`) / Homebrew |
| jsCoq (`cd wasm && npm install`) | **opcional**: `--verify-coq` (corre `coq/check.sh` en WASM) | ver `coq/README.md` |
| `coqc` (opam) | **opcional**: las <!--#native_theories-->48<!--/#--> teorías nativas y la guarda de autocontención (`LIBERTAD_REQUIRE_COQ=1 pytest tests/test_coq_native_build.py`) | ver `coq/README.md` |

`analysis/build_all.sh` corta con un mensaje claro si falta `uv`, o `pandoc` o `typst` cuando se construye el PDF;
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

### El build completo

Un solo comando construye **todo** lo publicable — figuras, PDF, la versión web
interactiva, el mapa conceptual y la tabla periódica — en el orden correcto:

```bash
./analysis/build_all.sh
```

La primera corrida crea un entorno Python (`uv venv` + `analysis/pyproject.toml`, pytest incluido),
instala las dependencias de Node (KaTeX) y, sin `--skip-coq-web`, instala jsCoq (~140 MB, una
sola vez); las corridas siguientes son casi instantáneas. Al terminar,
todo queda en `artifacts/`:

| Archivo | Qué es |
|---|---|
| `artifacts/paper.pdf` | El paper, listo para imprimir o leer sin conexión (se genera; no está versionado). |
| `artifacts/web/index.html` | Portada: el punto de entrada único del sitio, con la ruta de laboratorios. |
| `artifacts/web/serie.html`, `artifacts/web/volumen-*.html` | La serie: la portada de los volúmenes y cada volumen en la web. |
| `artifacts/volumenes/*.pdf`, `artifacts/monografias/*.pdf` | Los volúmenes y las monografías cortadas del paper, en PDF (se generan; no están versionados). |
| `artifacts/web/paper.html` | El paper en la web: tabla de contenidos, referencias cruzadas clicables, búsqueda, modo oscuro. |
| `artifacts/web/campo-lab.html` | Laboratorio del campo: la persona y las regiones se arrastran, y los pesos de atención y la conducta *b* se recalculan en vivo. |
| `artifacts/web/sc-lab.html` | Laboratorio de S/C: las dos libertades contadas por escenas, y el puente al autómata (regla = `S`, forma = `C`). |
| `artifacts/web/meta-lab.html` | Laboratorio de persecución: los tres regímenes (Zenón, cinta, Reina Roja), con un botón "Sondear" que estima `γ` empujando. |
| `artifacts/web/continuacion-lab.html` | Laboratorio de continuación: iteración bajo una matriz de entorno editable, y el eje `γ` con signo. |
| `artifacts/web/reglas-lab.html` | Laboratorio del juego lento: el caso lineal-cuadrático resuelto en forma cerrada — plano de fases de las reglas, su umbral exacto, la Reina Roja de reglas. |
| `artifacts/web/ac-lab.html` | Laboratorio de autómatas celulares: los 256 autómatas elementales (con presets 30/90/108/110/128/150) y el Juego de la Vida de Conway, que se corre, se pausa y se dibuja a mano. |
| `artifacts/web/ac-blando-lab.html` | Laboratorio del autómata blando: el mismo autómata elemental a temperatura `T`, volviendo a la regla dura cuando `T` baja. |
| `artifacts/web/levenshtein-lab.html` | Laboratorio de Levenshtein y complejidad económica: distancia de edición entre secuencias y el índice de complejidad económica, como lecturas propuestas (no resultados). |
| `artifacts/web/attention-lab.html` | Laboratorio de atención: la arquitectura codificador-decodificador paso a paso; la conducta del paper es esta misma operación de atención. |
| `artifacts/web/lewin-lab.html` | Laboratorio de la instancia *softmax*: cómo la identidad de un jugador se transmite (o no) al entorno, con los puntos del barrido real. |
| `artifacts/web/shannon-lab.html` | Laboratorio de Shannon: capacidad de canal e información mutua, y su relación con la entropía de la atención. |
| `artifacts/web/tabla-periodica.html` | Tabla periódica: mapa regla × destino de sistemas guiados por reglas. |
| `artifacts/web/mapa-conceptual.html` | Mapa conceptual: grafo interactivo de los objetos del marco y sus relaciones (arrastrable, con filtros). |
| `artifacts/web/coq/` | Coq real, compilado a WebAssembly, corriendo en el navegador: una demostración del paper se evalúa paso a paso. Necesita servirse por http — ver abajo. |
| `artifacts/fig1_tricotomia.{png,svg}`, `artifacts/fig2_ca_regimes.{png,svg}` | Las dos figuras del paper, sueltas. |

**Variantes del build**:

```bash
./analysis/build_all.sh --html-only     # todo menos el PDF (salta pandoc/typst)
./analysis/build_all.sh --verify-coq    # además, verifica las teorías de coq/theories/*.v en jsCoq (las nativas piden coqc: ver coq/README.md)
./analysis/build_all.sh --skip-coq-web  # salta el Coq interactivo (evita el install de jsCoq, ~140MB, la primera vez)
```

Para regenerar una sola pieza a mano (por ejemplo mientras se edita `manuscript/paper.md`
y no hace falta rehacer todo), ver la tabla de scripts en `analysis/README.md`.

**Para explorar** (portada, con acceso a todo): `index.html` se abre directo, sin servidor:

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
# en el navegador: http://localhost:3000/ (la portada) o http://localhost:3000/coq/ (Coq interactivo)
```

Publicar el sitio en GitHub Pages es una tarea de mantenimiento: ver «Publicar en GitHub
Pages» en `analysis/README.md`.

## Estructura del repositorio

```
manuscript/paper.md    el paper — fuente única de verdad
analysis/               scripts que construyen artifacts/ desde las fuentes (ver su README)
artifacts/               salidas regenerables: PDF, web, mapa, tabla, figuras
sources/                 notas de trabajo (una idea por archivo; índice en sources/INDEX.md)
coq/                     formalización parcial en Coq (0 admits — ver coq/README.md)
reviews/                 auditorías y revisiones con fecha, registro histórico (índice en reviews/INDEX.md)
review/                  una auditoría de claridad de otra sesión de trabajo (registro histórico)
tests/                   la suite de pytest: guardas del paper, del sitio y de Coq
scripts/                 utilidades del puente con Claude Science (ver scripts/sync.md)
wasm/                    dependencias de Node de jsCoq (Coq en el navegador)
CHANGELOG.md             historial de cambios por fecha
CONTRIBUTING.md          cómo aportar (issues, teoremas nuevos, suite)
LICENSE                  CC BY 4.0 (texto); LICENSE-CODE: MIT (código)
NUCLEO.md                notas conceptuales de trabajo, una entrada por concepto (el glosario corto está en el paper)
MAPA_CONCEPTUAL.md       fuente del grafo interactivo (nodos/aristas en tablas markdown)
STYLE_GUIDE.md           convenciones de escritura del proyecto
DESIGN.md                sistema de diseño del sitio (tipografías, colores)
CITATION.cff             cómo citar el trabajo
ERRATA.md                ediciones (etiqueta edicion-N, DOI) y erratas por edición
.zenodo.json             metadatos del archivo de Zenodo para el DOI de cada edición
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

<!--#wasm_theories-->259<!--/#--> teorías en `Coq.Reals` puro (sin MathComp/Coquelicot) + <!--#native_theories-->48<!--/#--> en mathcomp nativo, cero
`Admitted`, verificadas con un checker real vía jsCoq/WASM (las <!--#native_theories-->48<!--/#--> nativas requieren
`coqc` de opam y no compilan bajo el bundle jsCoq/WASM). El showroom web
(`artifacts/web/coq/`) expone hoy una curaduría de <!--#bundle_theories-->38<!--/#--> (`ALL_THEORIES` en `analysis/build_coq_web.py`); todas las teorías son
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

La fuente del paper es `manuscript/paper.md` (licencia CC BY 4.0, ver `LICENSE`; el código, MIT, ver `LICENSE-CODE`). El PDF,
`artifacts/paper.pdf`, se genera a pedido y no está en el repositorio. La cita canónica del repositorio vive en
`CITATION.cff` (GitHub la renderiza como "Cite this repository" en la esquina
del repo). BiBTeX:

```bibtex
@online{libertad,
  title  = {Libertad cuantificada y reglas de autómatas},
  year   = {2026},
  howpublished = {\url{https://github.com/ciegovolador/libertad}},
  note   = {CC BY 4.0}
}
```

<!-- Referencias a los volúmenes: las genera analysis/volume_refs.py desde el `id:` de cada manuscript/volumen-*.md; no editar a mano. -->
[v:46cbea25]: manuscript/volumen-8-reglas-que-sobreviven-al-calor.md "vol:46cbea25-a588-482f-a0d4-3013e5c1bd88"
[v:5e21a45c]: manuscript/volumen-2-seguir-siendo-uno-mismo.md "vol:5e21a45c-953d-4366-b592-3ab269b1ec3d"
[v:7c108629]: manuscript/volumen-3-identidad-y-cultura.md "vol:7c108629-60e3-4853-93d6-7c61ab4faedd"
[v:8b1b0f28]: manuscript/volumen-7-empujar-una-regla.md "vol:8b1b0f28-0d38-419a-ad40-24271dac97b1"
[v:90e04893]: manuscript/volumen-4-la-carrera-de-las-reglas.md "vol:90e04893-b645-40ee-9ce5-2c7215902e52"
[v:94a8b2bf]: manuscript/volumen-9-el-peso-de-la-clave-correcta.md "vol:94a8b2bf-80f7-40c4-8608-5332b817a790"
[v:dee69cb0]: manuscript/volumen-1-la-libertad-se-mide.md "vol:dee69cb0-b295-48ff-b3ad-7f90ab779f60"
[v:e4265d85]: manuscript/volumen-6-la-atencion-tiene-energia-libre.md "vol:e4265d85-4e17-4e2e-84b0-a7c0f9b881cb"
[v:ef502799]: manuscript/volumen-5-la-reina-roja-de-las-reglas.md "vol:ef502799-8b23-444f-9566-57348bad9485"
