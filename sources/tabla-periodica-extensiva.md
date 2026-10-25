src: síntesis (sesión de diseño) — versión extensiva por bloques
title: Tabla periódica extensiva — bloques discreto / continuo
o/: Claude Code

# Tabla periódica extensiva

Mapa de los casos "regla × destino", con el estado de conocimiento de cada uno. Extiende
`tabla-periodica-de-casos.md`. Es un mapa **general de sistemas dinámicos por reglas**
—autómatas, mapas acoplados, dinámicas de aprendizaje—, independiente de la teoría del
proyecto: la teoría entra recién al final, como capa de interpretación (§8). Está escrito
para leerse **sin renderizar**: tablas cortas (sólo la marca) y el detalle en las notas.

Marcas: **✓** demostrable · **~** conjetura · **≈** heurística / empírico · **∅** vacío (otro eje que el ⊢/◐/∅ de mecanización en Coq del Apéndice O del paper)
· **—** imposible por construcción.

**Convención de celda** (vale para los dos bloques): cada celda afirma *existe un ejemplar
de esta combinación, con este estatus epistémico*. Una marca por afirmación; si una celda
lleva dos marcas, son **dos afirmaciones distintas**, separadas en la nota.

## 1. Los dos ejes

**Filas — la estructura de la regla.** Tres preguntas binarias:

- ¿Discreta o continua? Regla dura (autómata) o blanda (mapa suave, pesos).
- ¿Estática o adaptativa? Regla fija o que cambia en el tiempo.
- ¿Homogénea o heterogénea? Una regla compartida o dos distintas.

Se agrupan en dos **bloques**: discreto y continuo.

**Columnas — el destino dinámico.** Qué le pasa a la trayectoria: seis **destinos
cualitativos**, de contraer a expandir.

- **vacío** — colapsa al estado degenerado/homogéneo. Muerte por disolución.
- **atractor-fijo** — converge a un punto fijo no trivial.
- **ciclo** — cae en una órbita periódica.
- **complejidad-marginal** — acotado, aperiódico, con estructuras localizadas que
  interactúan (transitorios largos, cómputo). Es la clase **peor definida** del eje; se
  anota como tal.
- **caos-acotado** — atractor acotado con sensibilidad exponencial.
- **escape-no-acotado** — la trayectoria se va a infinito. Muerte por explosión.

Las dos columnas extremas son muerte. La vida es la banda central.

**`Λ` y `|λ|` son guías, no definiciones.** El exponente de Lyapunov `Λ` (objeto correcto
para un sistema **no lineal**) y el radio espectral `|λ|` (válido sólo para un **operador
lineal** — el Jacobiano de una linealización) *ordenan* el eje, pero **no lo particionan**:

- vacío (`Λ→−∞`) es un **subcaso** de contracción (`Λ<0`): lo separa el atractor
  (degenerado vs no trivial), no `Λ`.
- un ciclo **atractor** de un mapa tiene `Λ<0`, no `Λ=0`; sólo la rotación neutra /
  cuasiperiódica da `Λ=0`. `Λ` no separa ciclo de atractor-fijo.
- ciclo neutro y complejidad-marginal comparten `Λ≈0`: tampoco los separa `Λ`.
- caos-acotado y escape tienen **ambos** `Λ>0`: los separa la **acotación** de la
  trayectoria, no `Λ`.

El discriminador real de cada columna es el **destino cualitativo** (qué atractor; si la
trayectoria queda acotada); `Λ` y `|λ|` son la brújula, no la frontera.

## 2. Bloque A — reglas discretas (autómatas)

Un autómata de alfabeto acotado no puede crecer en magnitud. **La columna escape es
imposible (—) en todo el bloque.** Se deja, en `—`, para hacer la imposibilidad explícita.
Por eso la regla 30 es **caos-acotado**, nunca escape.

| fila | vacío | atractor-fijo | ciclo | c-marginal | caos-acotado | escape |
|---|---|---|---|---|---|---|
| **F1** 1 autómata fijo | ✓ | ✓ | ✓ | ✓ ~ | ≈ ~ | — |
| **F2** 2 autómatas distintos | ∅ | ∅ | ≈ | ∅ | ≈ | — |
| **F3** barrido `λ_L` | ≈ | ≈ | ≈ | ≈ ~ | ≈ | — |
| **F4** adapt·hetero | ∅ | ∅ | ≈ | ≈ | ∅ | — |

Notas:

- **F1** (Conway/Wolfram). vacío: regla 128 se apaga. atractor-fijo: still-life. ciclo:
  blinker, pulsar. c-marginal: regla 110 y el Juego de la Vida — 110 es universal (✓, Cook 2004), pero
  "marginal ↔ cómputo" es conjetura (~, Langton; objetada). caos-acotado: regla 30 —
  `Λ>0` es **medición** empírica (≈), y su aperiodicidad es un problema abierto (~).
- **F2** (dos autómatas fijos distintos). La literatura de **autómatas no uniformes / híbridos** da
  ejemplares empíricos: ciclos largos en autómatas híbridos aditivos (p. ej. reglas 90/150,
  usados como generadores) → ciclo ≈; dinámica desordenada en mezclas de reglas →
  caos-acotado ≈. Lo genuinamente inexplorado (∅) es la **interfaz espacial** de dos
  reglas: qué borra, qué captura, qué cruza. La versión **escalar** de la interacción
  (la curva de reacción, `γ`) sí está probada: Prop. 2 (✓).
- **F3** (barrido de un parámetro). Recorre las columnas al mover una sola regla — el
  barrido de Wolfram/Langton. Sus fases son **empíricas/estadísticas** (≈), no teoremas.
  El borde (`λ_L≈λ_c`) suma la conjetura "borde ↔ cómputo" (~, objetada por
  Mitchell–Hraber–Crutchfield 1993).
- **F4** (reglas discretas que co-adaptan). **No** es imposible: la co-adaptación
  **evolutiva** de reglas discretas existe — autómatas evolucionados por algoritmo genético
  (Mitchell–Hraber–Crutchfield 1993) y la programación celular de Sipper (reglas
  heterogéneas por celda que co-adaptan). Tareas resueltas: sincronización (→ ciclo, ≈)
  y cómputo por partículas (→ c-marginal, ≈). Lo mal formado es sólo la vía por
  **gradiente** (no hay gradiente sobre reglas discretas): por eso el análogo continuo
  vive en F8. El resto de la fila queda ∅, no —.

## 3. Bloque B — reglas continuas (mapas suaves / atención)

El estado no está acotado: el escape sí aplica.

| fila | vacío | atractor-fijo | ciclo | c-marginal | caos-acotado | escape |
|---|---|---|---|---|---|---|
| **F5** 1 mapa fijo | ✓ | ✓ | ✓ | ✓ ≈ | ✓ | ✓ |
| **F6** 2 mapas fijos | ✓ | ✓ | ✓ | ∅ | ~ | ✓ |
| **F7** barrido / aprendizaje | ~ | ✓ | ✓ | ✓ ≈ | ✓ | ✓ |
| **F8** co-aprendizaje | ∅ | ✓ | ✓ | ∅ | ~ | ✓ |

Notas:

- **F5** (un mapa suave fijo). Punto fijo estable (✓) y escape (✓) son estándar. ciclo:
  ✓ — ciclos atractores son triviales de exhibir (logístico `r=3.2`, 2-ciclo estable).
  caos-acotado: ✓ — el caos en mapas suaves es **teorema**: Jakobson 1981 (conjunto de
  parámetros de medida positiva del logístico con medida invariante absolutamente
  continua, `Λ>0`); en dimensión 2, Benedicks–Carleson 1991 (atractor de Hénon).
  c-marginal: dos afirmaciones — el **inicio del caos** (punto de Feigenbaum, `Λ=0`)
  está rigurosamente establecido (✓, Lanford 1982, prueba asistida por computadora);
  leerlo como "complejidad tipo Clase 4" es heurística (≈).
- **F6** (dos mapas acoplados). El punto fijo acoplado, en el caso lineal, es Prop. 3
  (✓). escape: ✓ — la **misma** Prop. 3 que da estabilidad para `ac<1` da divergencia
  para `ac>1`. También están probados el vacío —sin términos independientes el punto fijo es
  el origen, y con `|ac|<1` toda órbita converge a él— y el ciclo —con `ac=−1` toda
  trayectoria es periódica de período 4, un ciclo **neutro**— (✓, como en el Apéndice E.3 del
  paper). El caos acoplado sigue siendo ~.
- **F7** (una regla continua que cambia: barrido de parámetro, o aprendizaje
  compartido). El **barrido continuo de un parámetro** es el ejemplar canónico de
  continua·adaptativa·homogénea, y ahí casi todo es teorema: cascada de doblaje de
  periodo (✓, Feigenbaum 1978), inicio del caos con `Λ=0` (✓, Lanford 1982; la lectura
  "marginal = complejo" queda ≈), parámetros caóticos de medida positiva (✓, Jakobson
  1981). La lectura de **aprendizaje** aporta: convergencia en el caso convexo (✓),
  divergencia con paso grande (✓); sus ciclos y caos *de aprendizaje* siguen siendo
  conjetura (~, en la nota, no en la celda: la celda la sostiene el barrido).
- **F8** (co-aprendizaje: dos reglas continuas que co-adaptan — la frontera).
  La Proposición 8 del paper (§4.5, 2026-07-05) resuelve el caso **lineal-cuadrático** y
  puebla tres celdas con teorema: atractor-fijo (✓, `c₀−a₀<2`), ciclo (✓, órbitas
  cerradas **exactas** en `c₀−a₀=2`; ciclo neutro, no atractor) y escape (✓, `c₀−a₀>2`).
  El caos de aprendizaje lo **apoya** Sato–Crutchfield 2003 (~), no lo prueba para
  atención.

## 4. La relación `Λ ↔ λ`

`|λ|` es el objeto del **operador lineal** (el Jacobiano en un punto fijo); `Λ` es el del
flujo **no lineal**. `Λ = ln|λ|` vale **sólo en un punto fijo hiperbólico** (`|λ|≠1`).

| `\|λ\|` | linealización | `Λ` |
|---|---|---|
| `<1` | concluyente: contrae | `Λ = ln\|λ\| < 0` |
| `=1` | **inconcluyente** | deciden los términos no lineales; `Λ` puede quedar en `0` |
| `>1` | concluyente: expande | `Λ = ln\|λ\| > 0` |

En el filo `|λ|=1` la linealización **no decide** — y `Λ` tampoco es el árbitro: deciden
los **términos no lineales** (variedad central). Contraejemplo: `x_{t+1} = x − x³` tiene
`λ=1` en `x*=0` y es **estable**, pero converge polinomialmente, así que `Λ = 0` —
estabilidad con exponente nulo. Es el "`|λ|=1` necesaria, no suficiente" escrito como
correspondencia.

Y la corrección a "periódico = `Λ=0`": en un mapa, un ciclo-k **atractor** tiene `Λ<0`
(la órbita atrae exponencialmente); sólo la rotación **neutra** / cuasiperiódica da
`Λ=0`. Por eso la columna ciclo se define por el destino (órbita periódica), no por `Λ`.

## 5. El eje de interacción `γ`

Las columnas miden el **destino** (¿qué le pasa a la trayectoria?). La **interacción**
entre dos subsistemas tiene otro eje: el acoplamiento `γ = du/dv` — cómo reacciona uno
al esfuerzo del otro. Sólo vive en las filas heterogéneas (F2, F4, F6, F8).

Su relación con el destino, por Prop. 3 con `a=1`: los autovalores satisfacen `λ² = γ`,
de módulo `|λ| = √|γ|`. Para `γ<0` son **imaginarios** (`λ=±i·√|γ|` — escribir `√γ` ahí no
tiene sentido), pero el **módulo sigue decidiendo** el destino. La Prop. 3 del paper
(versión 2026-07-05) ya cubre `a,c ∈ ℝ` —autovalores `±√(ac)` si `ac≥0`, `±i·√|ac|` si
`ac<0`, módulo `√|ac|` siempre—, así que las filas `γ<0` son **✓** (Corolario 1 del paper,
`a=1`).

| `γ` | `\|λ\|=√\|γ\|` | destino | marca |
|---|---|---|---|
| `γ<−1` | `>1` | oscilación **creciente** → escape (muerte) | ✓ |
| `γ=−1` | `=1` | rotación neutra: oscila sin crecer ni decaer | ✓ |
| `−1<γ<0` | `<1` | oscilación **amortiguada** → contrae | ✓ |
| `0≤γ<1` | `<1` | contrae, monótono (`γ=0`: inerte, `\|λ\|=0`) | ✓ |
| `γ=1` | `=1` | filo | ✓ |
| `γ>1` | `>1` | expande (muerte) | ✓ |

**Qué se conserva y qué se invierte en `γ<0`.** La relación de módulo `|λ|=√|γ|`
**persiste**, espejada — no se "rompe" nada del módulo; lo nuevo es la **fase**
(oscilación). Lo que sí se invierte es la **alineación monótona**: para `γ≥0`, menos
resistencia del campo (menor `γ`) ↔ menor `|λ|` (más contrae); para `γ<0`, más "ayuda"
(más negativo) ↔ **mayor** `|λ|`. El mínimo de `|λ|` está en `γ=0`. Y un campo que
sobre-reacciona a favor (`γ<−1`) no estabiliza: **sobre-corrige, oscila con amplitud
creciente y escapa** — dinámicamente es muerte, igual que `γ>1`.

## 6. Qué revela

- **Los bloques funcionan como bloques.** El discreto no llega al escape (`—` en toda la
  columna): estados acotados. El continuo cubre la fila entera. El nivel discreto/continuo
  decide qué destinos existen.
- La vida es la banda central; las columnas extremas son muerte.
- Lo demostrable se concentra en F1 (Conway), F5/F7 (mapas suaves: Jakobson,
  Benedicks–Carleson, Lanford, Feigenbaum) y los resultados lineales (Prop. 3, convexidad).
- Las fronteras son F2 (la **interfaz espacial** de dos reglas) y F8 (co-aprendizaje).
  F4 **no** es imposible — existe por vía evolutiva; sólo la vía por gradiente está mal
  formada.
- El acoplamiento `γ` tiene su mínimo dinámico en `γ=0`; a ambos lados (`γ<−1` y `γ>1`)
  se muere, por sobre-corrección o por escalada.

## 7. Refinamientos y faltantes (no como columnas)

Quedan como capa aparte, para no inflar la rejilla:

- **fase de `λ`** dentro del ciclo: fijo (`λ=1`), flip (`λ=−1`), rotación (`e^{iθ}`).
- **espectro de Lyapunov** completo: toro (dos ceros), hipercaos (dos positivos). Sólo el
  bloque continuo los alcanza.
- **regímenes marginales finos** que faltaban: atractores extraños no caóticos,
  intermitencia, caos transitorio.
- **estocástico vs determinista**: todo aquí es determinista.
- **número de agentes** y **dimensión del estado**.

## 8. Capa de interpretación (teoría del proyecto — separada del mapa)

Nada de lo anterior usa la teoría `(V·N)/C`; esta sección es **una lectura** sobre el mapa,
no el mapa:

- **libertad-de-continuación** ↔ el eje de columnas: máxima en la banda central, muerte en
  los extremos (paper §4).
- **libertad-de-meta** `1−γ` ↔ el eje de interacción (§5). El paper la marca **máxima en
  `γ=0`** y anota "con `γ<0` el campo ayuda" (paper §4); la corrección dinámica de §5
  acota esa lectura: la ayuda **oscila**, y con `γ<−1` **escapa**. "Más ayuda" no es un
  régimen mejor: el mínimo de `|λ|` está exactamente en `γ=0`.
- **etapa 4** del marco ↔ F8 (co-aprendizaje); su sombra discreta es F4 (vía evolutiva).
- **regla = `S=V·N`, forma = `C`**; el autómata es la computación a temperatura cero
  (`regla-forma-el-puente-ca.md`).

## Fuentes

`Λ` y espectro: Oseledets 1968. Ruta al caos (mapas suaves): Feigenbaum 1978; prueba de
las conjeturas de Feigenbaum: Lanford 1982. Caos con medida positiva (logístico):
Jakobson 1981. Atractor de Hénon: Benedicks–Carleson 1991. Clases de comportamiento:
Wolfram 1984, 2002. Regla 110 universal: Cook 2004. Borde del caos: Langton 1990,
objetado por Mitchell–Hraber–Crutchfield 1993 (también el ejemplar de co-adaptación
evolutiva de F4, junto a la programación celular de Sipper). Caos en aprendizaje:
Sato–Crutchfield 2003. Todas en `bibliografia.md §8`. `γ` y Prop. 2–3:
`manuscript/paper.md`.
