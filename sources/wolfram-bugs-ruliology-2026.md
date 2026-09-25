src: síntesis (disparada por relectura pedida por el usuario, 2026-07-28)
title: "Theory of Bugs" + ruliología — bug = brecha/valencia = sorpresa-KL; ruliología ⊃ dinámica de S
o/: Claude Code

# Tres piezas de Wolfram (2026), releídas como una sola cosa

Disparador: el usuario señaló que "Towards a Theory of Bugs" (jul-2026) y "Games between
Programs" (jun-2026, ya catalogado en `sources/wolfram-games-between-programs.md`) están
relacionadas — "bugs can be needs, and ruliology [es] la rama que estudia reglas
cambiantes, como la subjetividad $S$" — y pidió doblar la apuesta, buscar conexiones de
2º/3er orden, y una tabla de formas-AC por combinación de estados.

**Nota de acceso y de estatus de fuente.** `WebFetch` falló (error de certificado TLS en
este sandbox) contra `writings.stephenwolfram.com`; lo de abajo se apoya en citas
textuales recuperadas por `WebSearch` (Google-indexadas), no en el ensayo completo.
Marcado `[cita indirecta]` donde corresponde. **Sin DOI en ningún caso** —son *blog posts*
de Wolfram, no hay identificador formal que citar, no es una omisión propia—; entradas
nuevas agregadas a `sources/bibliografia.md §24` (2026-07-28) para "What Is Ruliology?" y
"Towards a Theory of Bugs" (ninguna de las dos tenía entrada, pese a que "Games between
Programs" sí la necesitaba y tampoco la tenía — los tres son ahora `[P]`/`[bg]`
consistentes con el resto del corpus, mismo estándar que Odrzywołek 2026).

## 1. "Un bug es una brecha relativa a una expectativa" — ya es un objeto de este paper

Cita de Wolfram (2026), *Towards a Theory of Bugs*: **"To tell if a program has a bug we
have to know what the program is supposed to do—or is not supposed to do."** `[cita
indirecta, vía WebSearch]` Sin expectativa, no hay bug — sólo conducta. Esa es,
literalmente, la definición operativa de tres objetos que este paper ya tiene, en tres
registros distintos:

- **La valencia $\alpha_i=\langle N,C_i\rangle$** (Definición 1): el ajuste entre lo que
  el agente **necesita** ($N$) y lo que la condición **ofrece** ($C_i$). Un "bug" es una
  valencia baja o negativa — la condición no satisface la necesidad. Esto es lo más
  directo de "bugs can be needs": el bug vive en el desajuste $N$↔$C$, no en $N$ ni en
  $C$ por separado.
- **La brecha $\dot s = u(v)-v$** (§3, Observación 2): la instancia escalar,
  dinámica-en-el-tiempo, de la misma idea —lo que el esfuerzo **debería** devolver ($v$)
  contra lo que el entorno **realmente** devuelve ($u(v)$)—.
- **La sorpresa $-\ln p(y)$ / $\mathrm{KL}(q\Vert w)$** (Apéndice C): un "bug" es un
  evento de **alta sorpresa** bajo la distribución que el propio filtro $w$ predeciría —
  exactamente la lectura del usuario, "bugs as KL filter datapoints". La identidad ya
  probada $\mathcal{F}[q]-\mathcal{F}[w]=T\cdot\mathrm{KL}(q\Vert w)\ge0$
  (`GibbsVariationalKL.v`, `KL2_nonneg`, 0 admits, ya verificado — sin Coq nuevo acá) da,
  **gratis**, una medida cuantitativa de "cuán bug" es una desviación: la severidad de un
  bug es la $\mathrm{KL}$ entre la distribución que efectivamente ocurrió ($q$) y la que
  el filtro óptimo predice ($w$).

**Chequeo riguroso — no son la misma fórmula, son la misma familia.** Valencia (espacio
de regiones $i$, instantánea), brecha (espacio de esfuerzo $v$, dinámica en $t$) y
sorpresa-KL (espacio de probabilidad sobre regiones) viven en tres espacios matemáticos
distintos. No se afirma una identidad formal entre ellas — el mismo principio
("desajuste expectativa↔realidad"), tres registros, siguiendo exactamente la disciplina ya
usada para "el mismo instinto/principio" en §3.2/§4.5.8/Apéndice C (medición por
perturbación) y en `sources/disonancia-reglas.md` §7.3 (mismo patrón, distinta cantidad).
No repetir el error que ya se corrigió una vez con Kelvin-Tait-Chetaev
(`sources/retracted-findings/gyroscopic-stabilization-named-theorem.md`): parentesco
cualitativo, no isomorfismo, salvo que se demuestre.

## 2. "La irreducibilidad computacional limita qué puede saberse de un bug" — ya es la
misma cita que el paper usa en Apéndice F.5, en un cuarto dominio

Segunda cita relevante `[vía WebSearch]`: la irreducibilidad computacional implica que un
programa puede coincidir con su especificación en **toda entrada probada** y fallar en una
posterior — el testeo finito no puede establecer corrección en general. Esto **es**, sin
traducción libre, el mismo argumento que Apéndice F.5 ya nombra "predecir exige correr"
(Hechos 3–4: Turing 1936, Culik y Yu 1988) y que §3.2 ya bautizó **principio de medición
por perturbación** — con tres instancias ya etiquetadas (§4.5.8, Apéndice C, Apéndice F.5
mismo). El ensayo de Wolfram sobre bugs es, en este vocabulario, una **cuarta instancia
externa** del mismo principio: *ningún número de tests pasados certifica ausencia de bug*,
tal como *ninguna medición a esfuerzo constante certifica $\gamma<1$* (Observación 2) ni
*ninguna corrida finita certifica la clase de Wolfram de un AC* (Hecho 4). Candidato
concreto, no aplicado aquí: una cláusula en Apéndice F.5 citando Wolfram (2026) junto a
Turing/Culik-Yu, mismo patrón que H.14 ya usa para "Games between Programs".

**Tercera pieza, de refuerzo (no nueva):** *"si hay complejidad extra en el programa,
probablemente introduce lo que vas a considerar bugs"* `[vía WebSearch]` — resuena con
`NUCLEO.md`/Apéndice C "la entropía no es la complejidad" y con la complejidad-marginal
(Clase 4) como filo entre orden congelado (sin bugs, sin nada) y caos (todo es "bug",
nada es fiable) — tercera instancia externa del mismo aviso que ya tiene dos
(`complejidad-combinatoria.md §5`, Apéndice C). No amerita entrada propia; ya cubierto.

## 3. Ruliología ⊃ la dinámica de reglas de este paper — el paper es una instancia
angosta de un programa de investigación general

"What Is Ruliology?" (ene-2026) define ruliología como la ciencia de qué hacen las reglas,
sobre **todo** el espacio de reglas posibles. En el vocabulario de este paper (post-sesión,
tras la unificación $S/C$ de §2.1): $S$ es la regla; $\Theta$ (Definición 7) es el
espacio de reglas de **este** juego; Teorema 1 caracteriza, para una familia LQ concreta,
cuándo esa regla converge, cicla o escapa. **Ruliología es el programa general del que
Teorema 1 es una instancia angosta** —descenso de gradiente continuo, sólo el caso
lineal-cuadrático cerrado— y "Games between Programs" es una instancia **hermana**, con
otro método de búsqueda: mutación discreta + selección por payoff (*hill-climbing*) en vez
de $\dot\theta=-\bar g(\theta)$. Mismo objeto —una regla $S$ adaptándose para reducir un
desajuste—, dos métodos de búsqueda sobre el mismo $\Theta$.

**Esto no es sólo un eco —afila la nota metodológica que `wolfram-games-between-programs.md`
ya tenía (§"Búsqueda ruliológica exhaustiva").** Antes: "un patrón candidato para explorar
Θ a mano." Ahora, más preciso: la enumeración exhaustiva/mutación de ruliología y el
descenso de gradiente de este paper son **dos optimizadores distintos sobre el mismo
espacio $\Theta$** — comparables, en principio, sobre la Proposición 8 (espacio de
parámetros $a_0,c_0$ chico y explorable a mano): ¿el umbral $c_0-a_0=2$ que el gradiente
encuentra es también el que una búsqueda tipo Wolfram (enumerar/mutar $a_0,c_0$
discretizados, rankear por estabilidad) encontraría? No verificado; candidato concreto y
barato (espacio 2D, ya resuelto en forma cerrada) para una sesión futura, no ejecutado
aquí.

## 4. Tabla: forma-AC por combinación de estados (regla × brecha)

Pedido del usuario. Ejes elegidos para que **ninguna categoría sea inventada** — ambos ya
existen y están probados en el paper, evitando el error de la sesión pasada (forzar el
cañón de *gliders* a representar $|\lambda|>1$ cuando Apéndice F.3 dice explícitamente que
no es inestabilidad dinámica):

- **Filas: destino de la regla $S$** — la tricotomía ya cerrada de la Proposición 8
  (convergencia / ciclo exacto — Reina Roja de reglas — / escape), no una clasificación
  nueva.
- **Columnas: estado de la brecha** (§1 de esta nota) — $0$ (necesidad satisfecha) o
  $\neq0$ (bug).

Sólo se llena una celda con una forma-AC cuando Apéndice F.3 **ya** valida esa
correspondencia — si no, la celda queda `∅` con la razón, siguiendo la convención de
`sources/coq-verification-table.md` (⊢/◐/∅), en vez de forzar una imagen.

| Destino de $S$ (Prop. 8) \ Brecha | brecha $=0$ (necesidad satisfecha) | brecha $\neq0$ (bug) |
|---|---|---|
| **Convergencia** ($c_0-a_0<2$) | ⊢ ***still life*** — $b\to0$, punto fijo (F.3); regla y necesidad, ambas quietas | ∅ — sin forma-AC validada para "estable pero equivocado" (un punto fijo que no debería serlo no tiene patrón propio en F.3) |
| **Ciclo exacto / Reina Roja de reglas** ($c_0-a_0=2$) | ⊢ ***oscilador*** — órbita periódica (F.3); "vuelta de la victoria" idealizada, brecha nula en todo el ciclo | ∅ — sin forma-AC validada; candidato conceptual: un oscilador cuyo período nunca visita el objetivo — exactamente el blanco sin cerrar de `disonancia-reglas.md` §7, no una forma de *Life* nueva |
| **Escape** ($c_0-a_0>2$) | ∅ — transitorio, sin instancia limpia | ∅ — **a propósito vacío**: el cañón de *gliders* fue la tentación obvia acá y es exactamente el error que se corrigió esta sesión (F.3: crece en soporte, no en magnitud, "no es inestabilidad dinámica"); *Life* no tiene, en el vocabulario ya validado de este paper, un patrón limpio para $\|\lambda\|>1$/escape |

**Lectura del resultado, no decorativa:** el vocabulario visual de *Life* que el paper ya
valida (F.3) cubre bien la mitad "sin bug" de la tabla (still life, oscilador) y no cubre
ninguna celda "con bug" — que es, quizás, el punto: un *bug* es precisamente lo que el
vocabulario tranquilo de patrones estables no representa. Esto es consistente, no un
fallo de la tabla.

## 5. Doblando la apuesta (2026-07-28): la celda "convergencia × bug" de §4 no estaba
vacía — ya es Proposición 6/Definición 8, y separa dos tipos de bug que el paper ya
distingue

**Disparador.** "¿Qué habilita esto?" — verificar antes de escribir, no asumir: la celda
`Convergencia × brecha≠0` de la tabla §4 se marcó `∅` ("regla estable, necesidad
insatisfecha, sin objeto conocido"). Falso. Releída la §4.5.3 del paper: es exactamente
**Definición 8 / Proposición 6(ii)** — un punto **estacionario** ($\bar g(\theta^*)=0$,
"la regla dejó de moverse") puede ser una **silla** para un jugador, no un Nash local
miope. La regla "terminó" —para su propio criterio, $\dot\theta=0$— sin haber resuelto
nada. Ese es el bug más limpio posible en el vocabulario de este paper: **estable, y
sin embargo con una necesidad insatisfecha que la propia regla no detecta.**

### 6.1 Riguroso — el paper ya separa DOS tipos de bug; no mezclarlos

La "Precisión" que sigue a Proposición 6 en el paper (líneas 715–727) ya distingue,
explícitamente, dos fenómenos que **no** son el mismo:

- **Bug epistémico** (Observación 2, §3.2): a esfuerzo constante, el dato no alcanza —se
  remedia **sondeando** (variar el insumo, mirar la respuesta). Es la 1ª de las cuatro
  instancias ya etiquetadas del **principio de medición por perturbación**.
- **Bug algorítmico** (Proposición 6(iii)): el gradiente miope omite un término,
  $(\partial_{\theta_X}x^*)^{\top}\nabla_x\mathcal{F}_X$, que **podría conocerse
  perfectamente** — no es un problema de datos, es un defecto **en la regla de
  actualización misma**. El propio paper lo dice: "se remedia sólo cambiando el
  algoritmo, no con más datos."

**Esto es lo más literal que "bug" puede leerse en este marco.** Un bug de Wolfram
—"the program doesn't do what it's supposed to"— es, en el caso de Proposición 6(iii),
un defecto en $S$ (la regla) que **ningún sondeo arregla**, porque no es un problema de
información faltante: es la fórmula equivocada. Sondear (§3.2) no toca esto — es un bug
de **cuarto tipo** distinto de las cuatro instancias ya tagueadas del principio de
perturbación, no una quinta instancia de la misma cosa. **No conflacionar** con el
régimen ciclo/Reina Roja de reglas ($A\neq0$, no-estacionario, rotacional) — mecanismo
distinto (silla estacionaria vs. rotación sin punto fijo), aunque ambos sean "la regla
parece resuelta y no lo está" en prosa.

### 6.2 Tercer orden: esto le da un motivo preciso a la comparación de métodos de
búsqueda de §3 — no sólo curiosidad, un blanco concreto

§3 de esta nota ya proponía comparar descenso de gradiente vs. enumeración/mutación
(ruliología) sobre $\Theta$. Ahora hay una razón exacta para esperar una diferencia: el
gradiente miope **por construcción** ignora $(\partial_{\theta_X}x^*)^{\top}\nabla_x
\mathcal{F}_X$ (Proposición 6(iii)) — cualquier silla que ese término hubiera revelado es
estructuralmente invisible para él. Una búsqueda tipo Wolfram —mutar $\theta$, medir el
payoff/objetivo **real** en el punto mutado, aceptar si no empeora— no pasa por esa
fórmula en absoluto: evalúa el objetivo directamente, no su gradiente miope. **Hipótesis
concreta, no verificada:** sobre la Proposición 8 (espacio $(a_0,c_0)$ chico, ya resuelto
en forma cerrada), ¿hay instancias donde el flujo miope se estaciona en una silla
(Proposición 6(ii)) que una búsqueda por mutación —evaluando $\bar{\mathcal F}_X$
directamente, no $\bar g$— sí escapa? Es una pregunta empírica/computacional, no un
teorema por demostrar — candidato para un script en `analysis/`, no para Coq.

### 6.3 Conexión adicional, ya señalada pero ahora con tres hilos, no dos

La celda `Ciclo × brecha\neq0` (marcada `∅`, candidato conceptual en §4) es el mismo
blanco que `sources/disonancia-reglas.md §7` (dos frecuencias, $S_J\equiv0$,
$A_{PP},A_{EE}\neq0$) y ahora también el mismo tipo de pregunta que 6.2: una regla que
cicla sin resolver la necesidad es, otra vez, un caso donde el gradiente miope (que
supone que basta seguir $\bar g$) podría estar estructuralmente ciego a una salida que
un método de búsqueda distinto encontraría. Tres notas de esta sesión —bugs/ruliología,
disonancia, y esta— convergen en la misma pregunta de fondo: **¿el descenso de gradiente
mismo es la limitación, no el objetivo $S/C$?** No respondida aquí.

### 6.4 Corrección a la tabla de §4

La celda `Convergencia × brecha\neq0` deja de ser `∅` genérico: es **`◐` Definición
8/Proposición 6(ii)** — objeto probado, sin forma-AC en el vocabulario ya validado de
F.3 (no hay patrón de *Life* para "silla estacionaria"), pero **no** un hueco conceptual.
Las demás celdas `∅` (escape, ciclo×bug) siguen siendo huecos genuinos.

## 6. Chequeo adversarial sobre mi propia propuesta de §5.2 (2026-07-28): Proposición 8
no sirve como banco de pruebas — corrección, no descarte

Antes de dar la propuesta del §5.2 (comparar gradiente vs. mutación buscando sillas de
Proposición 6(ii) sobre la Proposición 8) por ejecutable, se verificó contra el propio
enunciado de Proposición 8. **No sirve, tal como está.** Proposición 8(iii) fija los
Hessianos congelados de ambos jugadores en $\equiv1>0$ **por construcción**
($\mathcal{F}_P=\tfrac12(x_P^+-x_E)^2$, $\mathcal{F}_E=\tfrac12(x_E^+ +x_P)^2$, ambas
estrictamente convexas) — el estacionario de Proposición 8 es **siempre** Nash miope
**estricto** (línea 852 del paper), nunca una silla. La Proposición 6(ii) exige "una
silla en un jugador": Proposición 8, tal como está definida, no puede darla en ningún
punto de su espacio de parámetros $(a_0,c_0)$.

**Lo que sí se necesita (no construido aquí):** una instancia LQ con al menos un
$\mathcal{F}_X$ **no convexo** en su propia regla —Hessiano congelado indefinido, no
$\equiv1$— para que Proposición 6(ii) tenga dónde activarse. Es un cambio real, no
cosmético: exige reelegir la forma cuadrática de al menos un jugador (p. ej.
$\mathcal{F}_P=\tfrac12(x_P^+-x_E)^2 - \kappa\,\theta_P^2$ con $\kappa>0$, que resta
curvatura propia sin tocar el acoplamiento $a_0,c_0$) y rehacer el álgebra de
Proposición 8 con esa forma —mismo tamaño de trabajo que generalizar a $m_P,m_E\ge2$
en `disonancia-reglas.md §7.4`, no un ajuste menor—. **Estatus del experimento de §5.2:
sigue siendo la pregunta correcta, pero necesita una instancia nueva, no la Proposición 8
existente.** No construida aquí.

## 7. Estatus (2026-07-28)

- **Hecho:** síntesis creativa (§1–§3) y la tabla (§4), con auto-chequeo riguroso
  (ningún objeto nuevo, ninguna categoría inventada, corrección explícita del error de
  la sesión pasada aplicada de nuevo aquí); §5 verificó contra el texto real de §4.5.3
  del paper y encontró que la celda `convergencia×bug` ya es Proposición 6(ii)/Definición
  8 — no un hueco —, y separó explícitamente el bug **epistémico** (Observación 2,
  sondeable) del **algorítmico** (Proposición 6(iii), no sondeable, defecto de la regla
  misma) usando la propia "Precisión" del paper (líneas 715–727) en vez de inventar la
  distinción.
- **No hecho:** chequeo adversarial independiente (agente separado); Coq (no hay
  afirmación matemática nueva que verificar — todo reusa `GibbsVariationalKL.v` y
  Proposición 6/Apéndice G.8, ya probados); la comparación empírica "gradiente vs.
  enumeración/mutación sobre Proposición 8" (§3, ahora motivada con precisión por §5.2:
  ¿escapa una búsqueda por mutación la silla estacionaria que el gradiente miope no
  puede ver por construcción?) — barata, concreta, no ejecutada, candidato para
  `analysis/`, no para Coq; lectura del ensayo completo de Wolfram (el *fetch* falló;
  sólo citas indirectas vía búsqueda).
- **No aplicado a `manuscript/paper.md`.** Candidato más fuerte para una futura pasada,
  si se autoriza: una cláusula en Apéndice F.5 citando Wolfram (2026, bugs) como cuarta
  instancia del principio de medición por perturbación — cambio de una frase, mismo
  patrón que H.14.

## 8. Aplicado (Claude Code, 2026-08-06)

El candidato de §7 —único ítem de esta nota marcado "listo, sólo falta autorización"—
se aplicó tal cual estaba propuesto: Apéndice F.5 ahora nombra **cuatro** anclas del
principio de medición por perturbación en vez de tres, con Wolfram (2026, *Towards a
Theory of Bugs*) como la cuarta, referencia 137 de `manuscript/paper.md`. Segundo
intento de `WebFetch` directo contra el ensayo (2026-08-06): mismo error de certificado
TLS que en 2026-07-28 — la cita sigue verificada sólo por `WebSearch`, marcado así
explícitamente en la referencia del paper.

**Deliberadamente no aplicado, con la misma disciplina que ya tenía esta nota:** la
tabla forma-AC × brecha de §4/§6.4 (organizativa, no un resultado nuevo por sí sola —
la única celda con contenido probado, `Convergencia × bug`, es Definición 8/Proposición
6(ii), que ya vive en el paper con su propio número, sin necesitar esta tabla como
vehículo); la comparación empírica gradiente-vs-mutación de §6.2/§6.3 (pregunta
computacional abierta, candidato para `analysis/`, no para el paper todavía); el eco
"evolución adaptativa de estrategias" de la sección "Lo heurístico" (explícitamente
`≈`, no listo). Todos siguen exactamente donde §7 los dejó.
