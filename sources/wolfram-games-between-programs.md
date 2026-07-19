src: referencia externa (verificada por fetch directo, no sólo búsqueda)
title: "Games between Programs" de Stephen Wolfram — paralelo real para Lema 1, eco cualitativo (no formal) para el juego lento
o/: Claude Code (sesión 2026-07-17)

# Estatus

**Promovido (hallazgo 1 solamente).** El precedente de periodicidad-por-acotamiento
está en `manuscript/paper.md` Apéndice J.14 y como nota en `NUCLEO.md` (bullet
"escalera de memoria"). El hallazgo 2 (búsqueda ruliológica) no se promovió — es
sugerencia metodológica, no resultado citable por sí solo. El eco heurístico de
"evolución adaptativa de estrategias" (sección de abajo) tampoco se promovió, por la
misma cautela que ya aplicó la nota de KTC/giroscópico. Investigación disparada por una revisión del catálogo de
proyectos del Wolfram Summer Research Program for High School (2026,
https://education.wolfram.com/summer-research-high-school/projects/). Los proyectos de
estudiantes individuales ("Games between Programs: Determining the Best Strategy",
"Exploring the Effects of Payoffs on Games between Programs", "Exploring the Ability of
Simulated Annealing to Search in Cellular Automata Rule Spaces") tienen su contenido
matemático encerrado en notebooks `.nb` no accesibles por fetch — **no verificados,
no citados**. Lo que sí se pudo leer completo y verificar es el ensayo que
aparentemente motivó esos proyectos:

Wolfram, S. (2026). Games between Programs: The Ruliology of Competition.
https://writings.stephenwolfram.com/2026/06/games-between-programs-the-ruliology-of-competition/
(28 de junio de 2026; Wolfram ya está citado en este paper — Wolfram 1984, 2002 — así
que esto es el mismo autor, no una fuente nueva de estatus dudoso).

# Lo real (verificable, dos hilos)

**1. Periodicidad por acotamiento — el mismo mecanismo que el Lema 1, en otro dominio.**
El ensayo describe dos programas deterministas (autómatas de estados finitos, AC o
máquinas de Turing) jugando repetidamente, cada uno leyendo la historia de acciones del
otro para decidir su próxima jugada — acoplamiento determinista total. Cita textual:
*"the sequence of moves ultimately has to become periodic — with a period equal at most
to the product of the number of states in each machine."* Es, literalmente, el mismo
argumento de pigeonhole que `coq/theories/Bisimulation.v` formaliza para el Lema 1
(Apéndice F.15 del paper): estado finito + determinismo ⇒ eventualmente periódico, con
la cota de periodo dada por el tamaño del espacio de estados (acá, producto de los
tamaños de ambas máquinas — la versión de **dos** sistemas acoplados del mismo
argumento que el paper aplica a **uno**). No es una demostración nueva — es el mismo
lema, redescubierto/aplicado de forma independiente en un dominio distinto
(estrategias de juego vs. la conducta $b$ acotada de este paper), del mismo tipo que
los precedentes ya catalogados en Apéndice J (Theocharis para el umbral `m=2`/`m≥3`,
$R_0$ epidemiológico para `ρ(J)=1`).

**2. Búsqueda ruliológica exhaustiva sobre el espacio de reglas.** El ensayo enumera
*todas* las estrategias de una clase dada (22 FSM de 2 estados, 956 de 3 estados, 16
reglas de AC elemental, 4096 máquinas de Turing de 2 estados) y rankea por payoff medio
contra todas las demás — una búsqueda sistemática, no heurística, sobre un espacio de
reglas discreto y acotado. Esto es relevante para el ítem J.1 de este paper ("Falta
para ser resultado: correr SGA o *consensus optimization* sobre la Proposición 8 y
verificar si mueven el umbral $c_0-a_0=2$") y para la pregunta más general, abierta en
este proyecto, de cómo buscar sistemáticamente en `Θ` (el espacio de reglas de la
Definición 7) — acá con una estrategia distinta (enumeración exhaustiva vs. gradiente),
para un espacio finito y pequeño, no el `Θ` continuo de este paper, pero el patrón
"enumerar y rankear todo el espacio de reglas antes de buscar con gradiente" es un
candidato metodológico concreto para explorar el caso LQ (Proposición 8) a mano antes
de asumir que sólo el gradiente es viable ahí.

# Lo heurístico (eco cualitativo, NO una identificación formal — misma cautela que la
nota de KTC/giroscópico ya corregida en esta sesión)

**"Evolución adaptativa de estrategias"** — el ensayo también explora coevolución donde
ambas estrategias mutan simultáneamente (mutación aceptada si mantiene o mejora el
payoff), con el hallazgo: *"alternating periods of dominance and 'no obvious way to
describe the mechanism' of evolved strategies, reflecting computational
irreducibility"*. Esto **suena** al régimen Reina Roja de este paper (Definición 9,
`A≠0`, oscilación sin mecanismo simple) — pero la dinámica de Wolfram es **hill-climbing
por mutación discreta**, no el gradiente `θ̇=-ḡ(θ)` de la Definición 7. No hay
correspondencia término a término verificada; tratarlo como identificación formal sería
repetir exactamente el error ya corregido con Kelvin-Tait-Chetaev en
`sources/retracted-findings/gyroscopic-stabilization-named-theorem.md` (mismo fenómeno cualitativo,
mecanismo matemático distinto). Si se promueve, debe ir marcado `≈` (heurística), nunca
`⊢`.

**"La complejidad no predice quién gana"** — hallazgo del ensayo: *"no strong
correlation exists between winning and program complexity... it's detailed structure,
rather than overall features, that determines what machines will win."* Resuena con
`NUCLEO.md`'s "la entropía no es la complejidad" y con el No-Free-Lunch ya citado
(J.2, Wolpert y Macready 1997/2005: en coevolución el ganador lo fija el acoplamiento,
no una propiedad universal) — mismo principio, tercera instancia externa. Vale como
tercer precedente si J.2 se amplía alguna vez, no como entrada nueva.

# Qué falta para promover

1. **El hallazgo 1 (periodicidad) es el más fuerte y el más barato de promover** —
   candidato directo para una entrada nueva de Apéndice J (siguiente número libre,
   J.14 en la numeración actual tras la restauración de J.1–J.13) citando Wolfram
   (2026) junto al Lema 1 ya probado. Falta: decidir si vale la pena dado que Lema 1 ya
   está demostrado y esto es sólo un precedente de nombre, no un resultado nuevo — el
   mismo criterio que J.6/J.11 ya usan (patrón "el criterio ya tenía nombre y fecha en
   otro dominio").
2. El hallazgo 2 (búsqueda exhaustiva) es una sugerencia metodológica para J.1's "Falta
   para ser resultado", no un resultado citable por sí solo — no amerita entrada propia.
3. Los proyectos de estudiantes individuales quedan sin verificar (contenido en
   notebooks no accesibles) — si se quiere profundizar, hace falta abrir
   `DOWNLOAD-DESKTOP-NOTEBOOK.nb` de cada uno, no sólo el metadata de Wolfram Community.

# Referencias

- Wolfram, S. (2026). Games between Programs: The Ruliology of Competition.
  writings.stephenwolfram.com, 28 de junio de 2026.
  https://writings.stephenwolfram.com/2026/06/games-between-programs-the-ruliology-of-competition/
